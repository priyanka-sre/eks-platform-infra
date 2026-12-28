terraform {
  required_version = ">= 1.10"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Values come from backend.hcl: terraform init -backend-config=backend.hcl
  backend "s3" {}
}

provider "aws" {
  region = var.region
  default_tags {
    tags = {
      Project     = "eks-platform"
      Environment = "staging"
      ManagedBy   = "terraform"
    }
  }
}

module "platform" {
  source               = "../../modules/platform"
  name                 = var.name
  vpc_cidr             = var.vpc_cidr
  kubernetes_version   = var.kubernetes_version
  public_access_cidrs  = var.public_access_cidrs
  node_max             = var.node_max
  github_repository    = var.github_repository
  admin_principal_arns = var.admin_principal_arns
  domain_name          = var.domain_name
}
module "platform" {
  source               = "../../modules/platform"
  name                 = var.name
  vpc_cidr             = var.vpc_cidr
  kubernetes_version   = var.kubernetes_version
  public_access_cidrs  = var.public_access_cidrs
  node_max             = var.node_max
  github_repository    = var.github_repository
  admin_principal_arns = var.admin_principal_arns
  domain_name          = var.domain_name
}
