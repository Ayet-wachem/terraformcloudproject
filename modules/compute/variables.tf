variable "name_prefix" {
  description = "Prefixe de nommage <projet>-<environnement>"
  type        = string
}

variable "private_app_subnet_ids" {
  description = "Sous-reseaux prives des instances applicatives"
  type        = list(string)
}

variable "app_security_group_id" {
  description = "Security Group des instances applicatives"
  type        = string
}

variable "instance_profile_name" {
  description = "Instance profile IAM des instances"
  type        = string
}

variable "target_group_arn" {
  description = "ARN du Target Group du Load Balancer"
  type        = string
}

variable "instance_type" {
  description = "Type d'instance EC2"
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Nombre minimal d'instances"
  type        = number
  default     = 2
  validation {
    condition     = var.min_size >= 1
    error_message = "min_size doit etre superieur ou egal a 1."
  }
}

variable "max_size" {
  description = "Nombre maximal d'instances"
  type        = number
  default     = 4
  validation {
    condition     = var.max_size >= 1
    error_message = "max_size doit etre superieur ou egal a 1."
  }
}

variable "desired_capacity" {
  description = "Nombre d'instances souhaite au demarrage"
  type        = number
  default     = 2
}

variable "tags" {
  description = "Tags communs appliques aux instances"
  type        = map(string)
  default     = {}
}
