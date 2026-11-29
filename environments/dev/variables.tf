variable "aws_region" {
  description = "Region AWS"
  type        = string
  default     = "eu-west-3"
}

variable "project_name" {
  description = "Prefixe de nommage"
  type        = string
  default     = "cloud5"
}

variable "environment" {
  description = "Nom de l'environnement (dev, test ou prod)"
  type        = string
  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment doit valoir dev, test ou prod."
  }
}

variable "owner" {
  description = "Proprietaire des ressources (tag Owner)"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR du VPC"
  type        = string
  default     = "10.20.0.0/16"
}

variable "enable_nat_gateway" {
  description = "Active la NAT Gateway (payante)"
  type        = bool
  default     = true
}
