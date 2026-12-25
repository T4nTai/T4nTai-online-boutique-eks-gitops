{{- define "online-boutique.labels" -}}
app.kubernetes.io/part-of: {{ .Chart.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" }}
{{- end -}}

{{- define "online-boutique.image" -}}
{{- $release := index .root.Values.imageReleases .name | default dict -}}
{{- if $release.digest -}}
{{- printf "%s/%s@%s" .root.Values.global.imageRegistry .name $release.digest -}}
{{- else -}}
{{- printf "%s/%s:%s" .root.Values.global.imageRegistry .name (.tag | default .root.Values.global.imageTag) -}}
{{- end -}}
{{- end -}}
