#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
stack="$root/infra/terraform/eks"
cluster=$(terraform -chdir="$stack" output -raw cluster_name)
region=$(terraform -chdir="$stack" output -raw aws_region)
vpc=$(terraform -chdir="$stack" output -raw vpc_id)
role=$(terraform -chdir="$stack" output -raw lb_controller_role_arn)

context=$(aws eks describe-cluster --region "$region" --name "$cluster" --query cluster.arn --output text)
aws eks update-kubeconfig --region "$region" --name "$cluster"

helm upgrade --install aws-load-balancer-controller aws-load-balancer-controller \
  --repo https://aws.github.io/eks-charts --version 1.14.1 \
  --kube-context "$context" --namespace kube-system --wait --timeout 5m \
  --set-string clusterName="$cluster" \
  --set-string region="$region" \
  --set-string vpcId="$vpc" \
  --set-string serviceAccount.name=aws-load-balancer-controller \
  --set-string "serviceAccount.annotations.eks\.amazonaws\.com/role-arn=$role"

kubectl --context "$context" get ingressclass alb
kubectl --context "$context" wait --for=condition=Available apiservice/v1beta1.metrics.k8s.io --timeout=5m
