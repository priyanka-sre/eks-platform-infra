output "cluster_name" {
  value = module.eks.cluster_name
}

output "ecr_repository_url" {
  value = module.ecr.repository_url
}

output "github_push_role_arn" {
  value = module.github_oidc.role_arn
}

output "name_servers" {
  value = try(aws_route53_zone.this[0].name_servers, [])
}
