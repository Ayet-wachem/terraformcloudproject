variable "name_prefix" {
  description = "Prefixe de nommage <projet>-<environnement>"
  type        = string
}

variable "private_db_subnet_ids" {
  description = "Sous-reseaux prives de la base de donnees"
  type        = list(string)
}

variable "db_security_group_id" {
  description = "Security Group de la base de donnees"
  type        = string
}

variable "engine_version" {
  description = "Version du moteur MySQL"
  type        = string
  default     = "8.4"
}

variable "parameter_group_family" {
  description = "Famille du parameter group (doit correspondre a engine_version)"
  type        = string
  default     = "mysql8.4"
}

variable "instance_class" {
  description = "Classe de l'instance RDS"
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage" {
  description = "Stockage alloue en Go"
  type        = number
  default     = 20
  validation {
    condition     = var.allocated_storage >= 20
    error_message = "allocated_storage doit etre superieur ou egal a 20 Go."
  }
}

variable "db_name" {
  description = "Nom de la base initiale"
  type        = string
  default     = "appdb"
}

variable "db_username" {
  description = "Utilisateur administrateur (le mot de passe est gere par AWS Secrets Manager)"
  type        = string
  default     = "dbadmin"
}

variable "multi_az" {
  description = "Active le Multi-AZ (plus cher)"
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Duree de retention des sauvegardes en jours"
  type        = number
  default     = 1
}

variable "skip_final_snapshot" {
  description = "Ignore le snapshot final a la destruction"
  type        = bool
  default     = true
}

variable "deletion_protection" {
  description = "Protection contre la suppression"
  type        = bool
  default     = false
}
