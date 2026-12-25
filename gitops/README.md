# Triển khai Online Boutique trên EKS

Kiểm tra kế hoạch từ thư mục gốc bằng backend S3 đã dùng cho stack `shared` và key riêng cho stack `eks`.

```sh
terraform -chdir=infra/terraform/eks init \
  -backend-config=../shared/backend.hcl \
  -backend-config=key=eks/terraform.tfstate
terraform -chdir=infra/terraform/eks plan
```

## Thiết lập sau khi tạo cụm

Sau khi áp dụng kế hoạch đã được duyệt, chạy các lệnh dưới đây bằng Bash. Script cài AWS Load Balancer Controller với IAM role từ Terraform và xác minh Metrics Server do EKS quản lý.

```sh
bash gitops/bootstrap-eks.sh

helm upgrade --install argocd argo-cd --repo https://argoproj.github.io/argo-helm \
  --namespace argocd --create-namespace --wait --timeout 10m
kubectl apply -f gitops/argocd/online-boutique-app.yaml
```

Argo CD đọc `main`. Đưa cấu hình Helm và GitOps lên nhánh này trước khi đồng bộ. Workflow build ghi digest đã phát hành vào `helm/online-boutique/values-images.json` trên `main`. Repository cần cho phép `GITHUB_TOKEN` của job `update-gitops` ghi vào nhánh này.

## Monitoring

Tạo Secret `grafana-admin` trong namespace `monitoring` từ thông tin đăng nhập lưu ngoài Git. Ví dụ dưới đây đọc mật khẩu từ terminal và chuyển trực tiếp vào `kubectl`.

```sh
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -
read -r -s -p 'Grafana admin password: ' grafana_password
printf '\n'
grafana_password_b64=$(printf '%s' "$grafana_password" | base64 | tr -d '\r\n')
kubectl apply --server-side -f - <<EOF
apiVersion: v1
kind: Secret
metadata:
  name: grafana-admin
  namespace: monitoring
type: Opaque
data:
  admin-user: YWRtaW4=
  admin-password: $grafana_password_b64
EOF
unset grafana_password grafana_password_b64

helm upgrade --install monitoring kube-prometheus-stack \
  --repo https://prometheus-community.github.io/helm-charts \
  --namespace monitoring -f gitops/monitoring/values-prometheus.yaml --wait --timeout 10m
```

Sau khi đồng bộ, kiểm tra trạng thái ứng dụng, địa chỉ ALB và metrics của HPA.

```sh
kubectl -n argocd get application online-boutique
kubectl -n online-boutique get pods,ingress,hpa
kubectl -n online-boutique top pods
```
