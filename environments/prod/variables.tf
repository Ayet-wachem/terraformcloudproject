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
  default     = "10.40.0.0/16"
}

variable "enable_nat_gateway" {
  description = "Active la NAT Gateway (payante)"
  type        = bool
  default     = true
}

variable "instance_type" {
  description = "Type d'instance EC2"
  type        = string
  default     = "t3.small"
}

variable "min_size" {
  description = "Nombre minimal d'instances"
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Nombre maximal d'instances"
  type        = number
  default     = 6
}




variable "db_instance_class" {
  description = "Classe de l'instance RDS"
  type        = string
  default     = "db.t3.small"
}

variable "db_multi_az" {
  description = "Active le Multi-AZ de la base"
  type        = bool
  default     = true
}

variable "db_backup_retention_days" {
  description = "Retention des sauvegardes en jours"
  type        = number
  default     = 7
}

variable "db_skip_final_snapshot" {
  description = "Ignore le snapshot final a la destruction"
  type        = bool
  default     = false
}
