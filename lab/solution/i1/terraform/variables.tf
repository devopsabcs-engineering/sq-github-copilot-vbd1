variable "resource_group_name" {
  type        = string
  description = "Nom du groupe de ressources précréé par l'organisateur pour le binôme."
  nullable    = false

  validation {
    condition     = length(trimspace(var.resource_group_name)) > 0
    error_message = "Le nom du groupe de ressources est obligatoire."
  }
}

variable "location" {
  type        = string
  description = "Région Azure du socle. Seules canadacentral et canadaeast sont autorisées."
  default     = "canadacentral"
  nullable    = false

  validation {
    condition     = contains(["canadacentral", "canadaeast"], var.location)
    error_message = "La région doit être canadacentral ou canadaeast."
  }
}

variable "binome" {
  type        = string
  description = "Identifiant du binôme, par exemple b01."
  nullable    = false

  validation {
    condition     = can(regex("^b[0-9]{2}$", var.binome))
    error_message = "L'identifiant du binôme doit respecter le format b00 (lettre b suivie de deux chiffres)."
  }
}

variable "tags" {
  type        = map(string)
  description = "Étiquettes supplémentaires appliquées à toutes les ressources."
  default     = {}
}
