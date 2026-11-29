variable "name_prefix" {
  description = "Prefixe de nommage <projet>-<environnement>"
  type        = string
}

variable "force_destroy" {
  description = "Autorise la suppression du bucket meme s'il contient des objets"
  type        = bool
  default     = false
}
