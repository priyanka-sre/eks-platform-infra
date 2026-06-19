# eks-platform-infra

Production-grade AWS EKS platform with Terraform, ECR, IAM, and GitHub Actions.

## Structure

- bootstrap/ -> Terraform remote state resources
- modules/vpc/ -> VPC module
- modules/eks/ -> EKS module
- environments/dev/ -> Development environment
- .github/workflows/ -> CI workflows
