variable "resource_group_name" {
  type        = string
  description = "Nom du groupe de ressources précréé (exigé par le module Azure ML)."
  nullable    = false
}

variable "resource_group_id" {
  type        = string
  description = "Identifiant ARM du groupe de ressources précréé (exigé par les modules stockage et coffre)."
  nullable    = false
}

variable "location" {
  type        = string
  description = "Région Azure du workspace."
  nullable    = false
}

variable "tenant_id" {
  type        = string
  description = "Locataire Entra du coffre, lu par la racine appelante."
  nullable    = false
}

variable "name_prefix" {
  type        = string
  description = "Préfixe court en minuscules et chiffres, par exemple demo ou at2."
  nullable    = false

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{1,5}$", var.name_prefix))
    error_message = "Le préfixe doit contenir de 2 à 6 caractères minuscules ou chiffres et commencer par une lettre."
  }
}

variable "friendly_name" {
  type        = string
  description = "Nom convivial affiché dans le studio Azure ML."
  default     = "Workspace atelier"
}

variable "description" {
  type        = string
  description = "Description du workspace."
  default     = "Workspace d'atelier, données entièrement générées."
}

variable "public_network_access_enabled" {
  type        = bool
  description = "Accès réseau public du workspace et de son stockage ; vrai par défaut faute de réseau privé dans le périmètre."
  default     = true
}

variable "log_analytics_workspace_id" {
  type        = string
  description = "Espace Log Analytics de destination des diagnostics ; null pour ne pas en créer."
  default     = null
}

variable "tags" {
  type        = map(string)
  description = "Étiquettes appliquées aux ressources."
  default     = {}
}
