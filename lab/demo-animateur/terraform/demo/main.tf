# Racine « demo » : démonstration animateur de 15:00, supprimée le jour même par Nettoyer.ps1.
# Capacité Fabric F2 partagée et workspace Azure ML distinct de celui de l'atelier 2.

data "azurerm_client_config" "current" {}

data "azurerm_resource_group" "this" {
  name = var.resource_group_name
}

resource "random_string" "suffix" {
  length  = 5
  lower   = true
  numeric = true
  special = false
  upper   = false
}

locals {
  tags = merge(
    {
      atelier       = "atelier-1"
      usage         = "demonstration"
      environnement = "bac-a-sable"
    },
    var.tags,
  )
}

# Le nom d'une capacité Fabric n'accepte que des minuscules et des chiffres.
resource "azurerm_fabric_capacity" "demo" {
  name                = "fcdemo${random_string.suffix.result}"
  resource_group_name = data.azurerm_resource_group.this.name
  location            = var.location

  administration_members = var.fabric_administration_members

  sku {
    name = var.fabric_sku
    tier = "Fabric"
  }

  tags = local.tags
}

module "ml_workspace" {
  source = "../modules/ml-workspace"

  resource_group_name = data.azurerm_resource_group.this.name
  resource_group_id   = data.azurerm_resource_group.this.id
  location            = var.location
  tenant_id           = data.azurerm_client_config.current.tenant_id

  name_prefix   = "demo"
  friendly_name = "Démonstration atelier 1"
  description   = "Workspace de démonstration, supprimé de façon permanente en fin de journée."

  log_analytics_workspace_id = var.log_analytics_workspace_id
  tags                       = local.tags
}
