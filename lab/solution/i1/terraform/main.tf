# Point de contrôle I1 : socle de données gouverné (ADLS Gen2, Key Vault, Log Analytics, diagnostics).
# Versions des modules vérifiées dans les fichiers variables.tf et terraform.tf balisés du Registry Terraform.

data "azurerm_client_config" "current" {}

# Groupe précréé par l'organisateur ; le code ne le crée ni ne le détruit jamais.
data "azurerm_resource_group" "this" {
  name = var.resource_group_name
}

resource "random_string" "suffix" {
  length  = 6
  lower   = true
  numeric = true
  special = false
  upper   = false
}

locals {
  suffix = random_string.suffix.result

  tags = merge(
    {
      atelier       = "atelier-1"
      binome        = var.binome
      environnement = "bac-a-sable"
    },
    var.tags,
  )

  storage_account_name = "st${var.binome}${local.suffix}"
  key_vault_name       = "kv-${var.binome}-${local.suffix}"
  log_analytics_name   = "log-${var.binome}-${local.suffix}"
}

module "log_analytics" {
  source  = "Azure/avm-res-operationalinsights-workspace/azurerm"
  version = "0.7.0"

  name      = local.log_analytics_name
  location  = var.location
  parent_id = data.azurerm_resource_group.this.id

  log_analytics_workspace_sku                        = "PerGB2018"
  log_analytics_workspace_retention_in_days          = 30
  log_analytics_workspace_internet_query_enabled     = "true"
  log_analytics_workspace_internet_ingestion_enabled = "false"

  enable_telemetry = false
  tags             = local.tags
}

module "storage" {
  source  = "Azure/avm-res-storage-storageaccount/azurerm"
  version = "0.11.0"

  name      = local.storage_account_name
  location  = var.location
  parent_id = data.azurerm_resource_group.this.id

  account_kind     = "StorageV2"
  account_sku_name = "Standard_LRS"
  is_hns_enabled   = true

  shared_access_key_enabled       = false
  public_network_access_enabled   = false
  allow_nested_items_to_be_public = false
  https_traffic_only_enabled      = true
  min_tls_version                 = "TLS1_2"

  # Création des conteneurs par le plan de gestion ARM ; à valider en répétition avec l'accès public désactivé (DR-02).
  containers = {
    brut = {
      name          = "brut"
      public_access = "None"
    }
    conforme = {
      name          = "conforme"
      public_access = "None"
    }
  }

  # Le compte lui-même n'accepte que des métriques ; les journaux sont collectés au niveau du service blob.
  diagnostic_settings_storage_account = {
    law = {
      name                  = "diag-law"
      workspace_resource_id = module.log_analytics.resource_id
      metrics = [
        { category = "AllMetrics" },
      ]
    }
  }

  diagnostic_settings_blob = {
    law = {
      name                  = "diag-law"
      workspace_resource_id = module.log_analytics.resource_id
      logs = [
        { category_group = "allLogs" },
      ]
      metrics = [
        { category = "AllMetrics" },
      ]
    }
  }

  enable_telemetry = false
  tags             = local.tags
}

module "key_vault" {
  source  = "Azure/avm-res-keyvault-vault/azurerm"
  version = "0.13.2"

  name      = local.key_vault_name
  location  = var.location
  parent_id = data.azurerm_resource_group.this.id
  tenant_id = data.azurerm_client_config.current.tenant_id

  sku_name                      = "standard"
  purge_protection_enabled      = false
  soft_delete_retention_days    = 7
  public_network_access_enabled = false

  network_acls = {
    bypass         = "AzureServices"
    default_action = "Deny"
  }

  diagnostic_settings = {
    law = {
      name                  = "diag-law"
      workspace_resource_id = module.log_analytics.resource_id
    }
  }

  enable_telemetry = false
  tags             = local.tags
}
