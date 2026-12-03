# Racine « atelier2 » : workspace Azure ML pérenne utilisé par l'atelier 2.
# Créé à J-14 par le pipeline animateur ; jamais détruit par l'atelier 1 ni par Nettoyer.ps1.

data "azurerm_client_config" "current" {}

data "azurerm_resource_group" "this" {
  name = var.resource_group_name
}

locals {
  tags = merge(
    {
      atelier       = "atelier-2"
      usage         = "workspace-perenne"
      environnement = "bac-a-sable"
    },
    var.tags,
  )
}

module "ml_workspace" {
  source = "../modules/ml-workspace"

  resource_group_name = data.azurerm_resource_group.this.name
  resource_group_id   = data.azurerm_resource_group.this.id
  location            = var.location
  tenant_id           = data.azurerm_client_config.current.tenant_id

  name_prefix   = "at2"
  friendly_name = "Atelier 2 - ML classique"
  description   = "Workspace de l'atelier 2, données entièrement générées."

  log_analytics_workspace_id = var.log_analytics_workspace_id
  tags                       = local.tags
}
