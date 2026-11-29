variable "name_prefix" {
  description = "Prefixe de nommage <projet>-<environnement>"
  type        = string
}

variable "vpc_id" {
  description = "ID du VPC"
  type        = string
}

variable "db_port" {
  description = "Port de la base de donnees (3306 MySQL, 5432 PostgreSQL)"
  type        = number
  default     = 3306
  validation {
    condition     = var.db_port > 0 && var.db_port < 65536
    error_message = "db_port doit etre un port valide."
  }
}
