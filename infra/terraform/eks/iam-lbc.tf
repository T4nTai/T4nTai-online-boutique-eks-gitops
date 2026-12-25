# Tạo IAM Role qua IRSA (IAM Roles for Service Accounts) cho AWS Load Balancer Controller.
# Nhờ IRSA, chỉ duy nhất ServiceAccount "aws-load-balancer-controller" trong namespace "kube-system"
# mới có quyền gọi AWS API tạo/xóa ALB — an toàn hơn nhiều so với gắn quyền vào toàn bộ EC2 Node.
module "lb_controller_irsa" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts-eks"
  version = "~> 5.52"

  role_name                              = "${var.project_name}-aws-lb-controller"
  attach_load_balancer_controller_policy = true

  oidc_providers = {
    eks = {
      provider_arn               = module.eks.oidc_provider_arn
      namespace_service_accounts = ["kube-system:aws-load-balancer-controller"]
    }
  }
}
