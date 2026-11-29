variable "name_prefix" {
  description = "Prefixe de nommage <projet>-<environnement>"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR du VPC"
  type        = string
  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr doit etre un CIDR valide."
  }
}

variable "azs" {
  description = "Zones de disponibilite (au moins 2)"
  type        = list(string)
  validation {
    condition     = length(var.azs) >= 2
    error_message = "Il faut au moins deux zones de disponibilite."
  }
}

variable "public_subnet_cidrs" {
  description = "CIDR des sous-reseaux publics (un par AZ)"
  type        = list(string)
}

variable "private_app_subnet_cidrs" {
  description = "CIDR des sous-reseaux prives applicatifs (un par AZ)"
  type        = list(string)
}

variable "private_db_subnet_cidrs" {
  description = "CIDR des sous-reseaux prives base de donnees (un par AZ)"
  type        = list(string)
}

variable "enable_nat_gateway" {
  description = "Cree une NAT Gateway (payante) pour la sortie des sous-reseaux prives"
  type        = bool
  default     = true
}
