output "cluster_name" {
  description = "Tên cụm Amazon EKS"
  value       = module.eks.cluster_name
}

output "aws_region" {
  description = "AWS region của cụm EKS"
  value       = var.aws_region
}

output "cluster_endpoint" {
  description = "API Server Endpoint của cụm EKS"
  value       = module.eks.cluster_endpoint
}

output "vpc_id" {
  description = "VPC ID của cụm EKS"
  value       = module.vpc.vpc_id
}

output "lb_controller_role_arn" {
  description = "IAM Role ARN (IRSA) dùng khi cài AWS Load Balancer Controller bằng Helm"
  value       = module.lb_controller_irsa.iam_role_arn
}

output "configure_kubectl_command" {
  description = "Lệnh cập nhật kubeconfig trên máy local sau khi terraform apply xong"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${module.eks.cluster_name}"
}
