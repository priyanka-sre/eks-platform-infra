variable "region" {
  type    = string
  default = "eu-west-1"
}

variable "name" {
  type    = string
  default = "platform-staging"
}

variable "vpc_cidr" {
  type    = string
  default = "10.1.0.0/16"
}

variable "node_max" {
  type    = number
  default = 5
}

variable "kubernetes_version" {
  type    = string
  default = "1.36"
}

variable "public_access_cidrs" {
  type        = list(string)
  description = "Your public IP as CIDR, for example [\"203.0.113.10/32\"]."
  validation {
    condition     = !contains(var.public_access_cidrs, "0.0.0.0/0")
    error_message = "The API endpoint must not be open to 0.0.0.0/0."
  }
}

variable "github_repository" {
  type    = string
  default = "priyanka-sre/eks-platform-infra"
}

variable "admin_principal_arns" {
  type        = list(string)
  description = "IAM roles or users given cluster admin, besides whoever created the cluster."
  default     = []
}

variable "domain_name" {
  type        = string
  description = "Domain for a Route 53 zone. Empty means no DNS."
  default     = ""
}
