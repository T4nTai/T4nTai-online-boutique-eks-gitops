variable "aws_region" {
  description = "AWS region triển khai cụm EKS"
  type        = string
  default     = "ap-southeast-1"
}

variable "project_name" {
  description = "Tên dự án dùng làm prefix đặt tên VPC và EKS cluster"
  type        = string
  default     = "online-boutique"
}

variable "cluster_version" {
  description = "Phiên bản Kubernetes trên Amazon EKS"
  type        = string
  default     = "1.35"
}

variable "vpc_cidr" {
  description = "Dải IP CIDR cho VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "node_instance_types" {
  description = "Danh sách instance type cho Spot Node Group (dùng nhiều loại giúp Spot ổn định hơn)"
  type        = list(string)
  default     = ["t3.medium", "t3a.medium"]
}

variable "node_desired_size" {
  description = "Số lượng worker nodes mong muốn (3 node t3.medium = tối đa ~51 pods cho 11 services + ArgoCD + Monitoring)"
  type        = number
  default     = 3
}
