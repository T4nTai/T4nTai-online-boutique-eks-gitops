# Amazon EKS Cluster + Managed Spot Node Group
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.31"

  cluster_name    = local.cluster_name
  cluster_version = var.cluster_version

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  # Mở public endpoint để chạy kubectl trực tiếp từ máy cá nhân
  cluster_endpoint_public_access  = true
  cluster_endpoint_private_access = true

  # Tự động cấp quyền cluster-admin cho IAM User chạy terraform apply (EKS Access Entries)
  enable_cluster_creator_admin_permissions = true

  # Bật OIDC Provider nội bộ của EKS để dùng IRSA (IAM Roles for Service Accounts)
  enable_irsa = true

  # Kubernetes API server gọi Metrics Server trên cổng 10251 của EKS add-on.
  cluster_security_group_additional_rules = {
    egress_metrics_server = {
      description                = "Cluster API to Metrics Server"
      protocol                   = "tcp"
      from_port                  = 10251
      to_port                    = 10251
      type                       = "egress"
      source_node_security_group = true
    }
  }

  node_security_group_additional_rules = {
    ingress_metrics_server = {
      description                   = "Cluster API to Metrics Server"
      protocol                      = "tcp"
      from_port                     = 10251
      to_port                       = 10251
      type                          = "ingress"
      source_cluster_security_group = true
    }
  }

  # Các EKS Add-ons cốt lõi
  cluster_addons = {
    coredns = {
      most_recent = true
    }
    kube-proxy = {
      most_recent = true
    }
    vpc-cni = {
      before_compute = true
      most_recent    = true
    }
    metrics-server = {
      most_recent = true
    }
  }

  # Managed Node Group dùng EC2 Spot Instances để tiết kiệm ~60-70% chi phí
  eks_managed_node_groups = {
    spot_workers = {
      name           = "spot-workers"
      capacity_type  = "SPOT"
      ami_type       = "AL2023_x86_64_STANDARD"
      instance_types = var.node_instance_types

      min_size     = 2
      max_size     = 4
      desired_size = var.node_desired_size

      labels = {
        workload = "general"
      }
    }
  }
}
