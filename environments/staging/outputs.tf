output "cluster_name" {
  value = module.platform.cluster_name
}

output "kubeconfig_command" {
  value = "aws eks update-kubeconfig --region ${var.region} --name ${module.platform.cluster_name}"
}

output "ecr_repository_url" {
  value = module.platform.ecr_repository_url
}

output "github_push_role_arn" {
  value = module.platform.github_push_role_arn
}

output "name_servers" {
  value = module.platform.name_servers
}
