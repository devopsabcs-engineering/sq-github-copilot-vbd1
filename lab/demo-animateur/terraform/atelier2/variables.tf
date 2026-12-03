variable "resource_group_name" {
  type        = string
  description = "Groupe de ressources précréé réservé au workspace de l'atelier 2."
  nullable    = false
}

variable "location" {
  type        = string
  description = "Région Azure ; canadacentral par défaut, canadaeast en repli."
  default     = "canadacentral"
  nullable    = false

  validation {
    condition     = contains(["canadacentral", "canadaeast"], var.location)
    error_message = "La région doit être canadacentral ou canadaeast."
  }
}

variable "log_analytics_workspace_id" {
  type        = string
  description = "Espace Log Analytics de destination des diagnostics ; null pour aucun."
  default     = null
}

variable "tags" {
  type        = map(string)
  description = "Étiquettes supplémentaires."
  default     = {}
}
