variable "name_prefix" {
  description = "Prefixe de nommage <projet>-<environnement>"
  type        = string
}

variable "vpc_id" {
  description = "ID du VPC"
  type        = string
}

variable "public_subnet_ids" {
  description = "Sous-reseaux publics du Load Balancer"
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "Security Group du Load Balancer"
  type        = string
}

variable "health_check_path" {
  description = "Chemin du health check"
  type        = string
  default     = "/"
}
