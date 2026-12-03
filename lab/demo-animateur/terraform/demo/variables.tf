variable "resource_group_name" {
  type        = string
  description = "Groupe de ressources précréé réservé à la démonstration animateur."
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

variable "fabric_sku" {
  type        = string
  description = "SKU de la capacité Fabric de démonstration."
  default     = "F2"
  nullable    = false

  validation {
    condition     = contains(["F2", "F4"], var.fabric_sku)
    error_message = "La démonstration se limite aux SKU F2 ou F4."
  }
}

variable "fabric_administration_members" {
  type        = list(string)
  description = "Administrateurs de la capacité : UPN d'utilisateurs Entra ou identifiants d'objet de principaux de service, fournis hors dépôt."
  nullable    = false

  validation {
    condition     = length(var.fabric_administration_members) > 0
    error_message = "Au moins un administrateur de capacité est requis."
  }
}

variable "log_analytics_workspace_id" {
  type        = string
  description = "Espace Log Analytics de destination des diagnostics du workspace Azure ML ; null pour aucun."
  default     = null
}

variable "tags" {
  type        = map(string)
  description = "Étiquettes supplémentaires."
  default     = {}
}
