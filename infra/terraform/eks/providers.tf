terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.80"
    }
  }

  # Partial S3 backend: truyền tên bucket qua backend.hcl (đã nằm trong .gitignore)
  backend "s3" {}
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project   = var.project_name
      Stack     = "eks"
      ManagedBy = "Terraform"
    }
  }
}
