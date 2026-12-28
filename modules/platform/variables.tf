variable "name" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "kubernetes_version" {
  type = string
}

variable "public_access_cidrs" {
  type = list(string)
}

variable "node_max" {
  type = number
}

variable "github_repository" {
  type = string
}

variable "admin_principal_arns" {
  type = list(string)
}

variable "domain_name" {
  type = string
}
