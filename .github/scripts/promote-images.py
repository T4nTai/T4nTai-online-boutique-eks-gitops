import json
from pathlib import Path
import re
import subprocess
import sys
import time


VALUES = Path("helm/online-boutique/values-images.json")


def git(*args, check=True):
    return subprocess.run(["git", *args], check=check).returncode


def is_ancestor(older, newer):
    result = git("merge-base", "--is-ancestor", older, newer, check=False)
    if result not in (0, 1):
        raise subprocess.CalledProcessError(result, "git merge-base")
    return result == 0


def promote(artifact_dir, revision):
    digests = {
        artifact.stem: artifact.read_text(encoding="utf-8").strip()
        for artifact in artifact_dir.glob("*.digest")
    }
    if not digests or any(
        not re.fullmatch(r"sha256:[0-9a-f]{64}", digest) for digest in digests.values()
    ):
        raise ValueError("Expected at least one valid ECR image digest")
    if not re.fullmatch(r"[0-9a-f]{40}", revision):
        raise ValueError("Expected a full source commit SHA")

    git("config", "user.name", "github-actions[bot]")
    git("config", "user.email", "41898282+github-actions[bot]@users.noreply.github.com")
    for attempt in range(3):
        git("fetch", "origin", "main")
        if not is_ancestor(revision, "origin/main"):
            raise ValueError("The built commit is no longer on main")
        git("switch", "--detach", "origin/main")

        values = json.loads(VALUES.read_text(encoding="utf-8"))
        releases = values["imageReleases"]
        for service, digest in digests.items():
            if service not in releases:
                raise ValueError(f"Unknown GitOps service: {service}")
            if is_ancestor(releases[service]["revision"], revision):
                releases[service] = {"digest": digest, "revision": revision}
            else:
                print(f"Skipping {service}: Git already records a newer source revision")

        VALUES.write_text(json.dumps(values, indent=2) + "\n", encoding="utf-8", newline="\n")
        if git("diff", "--quiet", "--", VALUES.as_posix(), check=False) == 0:
            return
        git("add", "--", VALUES.as_posix())
        git("commit", "-m", f"chore(gitops): promote images from {revision[:12]}")
        if git("push", "origin", "HEAD:refs/heads/main", check=False) == 0:
            return
        time.sleep(attempt + 1)

    raise RuntimeError("Could not update main after three push attempts")


if __name__ == "__main__":
    promote(Path(sys.argv[1]), sys.argv[2])
