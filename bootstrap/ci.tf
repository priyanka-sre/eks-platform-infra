# Roles that GitHub Actions uses to plan and apply. Created by hand, once,
# because a pipeline cannot create its own permissions.
variable "github_repository" {
  type    = string
  default = "priyanka-sre/eks-platform-infra"
}

resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

locals {
  ci_roles = {
    plan = {
      subjects = ["repo:${var.github_repository}:pull_request", "repo:${var.github_repository}:ref:refs/heads/main"]
      policy   = "arn:aws:iam::aws:policy/ReadOnlyAccess"
    }
    # Apply needs broad rights to create IAM roles and networks. Only jobs that
    # passed a GitHub environment approval can assume it.
    apply = {
      subjects = ["repo:${var.github_repository}:environment:dev", "repo:${var.github_repository}:environment:staging"]
      policy   = "arn:aws:iam::aws:policy/AdministratorAccess"
    }
  }
}

resource "aws_iam_role" "ci" {
  #checkov:skip=CKV_AWS_274:The apply role is limited to approved GitHub environments
  for_each = local.ci_roles
  name     = "eks-platform-ci-${each.key}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRoleWithWebIdentity"
      Principal = { Federated = aws_iam_openid_connect_provider.github.arn }
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          "token.actions.githubusercontent.com:sub" = each.value.subjects
        }
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ci" {
  #checkov:skip=CKV_AWS_274:The apply role is limited to approved GitHub environments
  for_each   = local.ci_roles
  role       = aws_iam_role.ci[each.key].name
  policy_arn = each.value.policy
}

output "ci_role_arns" {
  value = { for name, role in aws_iam_role.ci : name => role.arn }
}
