# Module local : workspace Azure ML avec stockage non HNS et coffre dédiés (AVM).
# Azure ML refuse un compte HNS comme stockage par défaut ; le compte ADLS du socle n'est donc pas réutilisé.

resource "random_string" "suffix" {
  length  = 5
  lower   = true
  numeric = true
  special = false
  upper   = false
}

locals {
  suffix               = random_string.suffix.result
  storage_account_name = "st${var.name_prefix}ml${local.suffix}"
  key_vault_name       = "kv-${var.name_prefix}-ml-${local.suffix}"
  workspace_name       = "mlw-${var.name_prefix}-${local.suffix}"

  diagnostics_enabled = var.log_analytics_workspace_id != null
}

module "storage" {
  source  = "Azure/avm-res-storage-storageaccount/azurerm"
  version = "0.11.0"

  name      = local.storage_account_name
  location  = var.location
  parent_id = var.resource_group_id

  account_kind     = "StorageV2"
  account_sku_name = "Standard_LRS"
  is_hns_enabled   = false

  shared_access_key_enabled       = false
  public_network_access_enabled   = var.public_network_access_enabled
  allow_nested_items_to_be_public = false
  https_traffic_only_enabled      = true
  min_tls_version                 = "TLS1_2"

  # Sans réseau privé dans le périmètre, le studio Azure ML exige un accès réseau au stockage. À valider en répétition (G7).
  network_rules = var.public_network_access_enabled ? null : {}

  diagnostic_settings_blob = {
    for key, setting in {
      law = {
        name                  = "diag-law"
        workspace_resource_id = var.log_analytics_workspace_id
        logs                  = [{ category_group = "allLogs" }]
        metrics               = [{ category = "AllMetrics" }]
      }
    } : key => setting if local.diagnostics_enabled
  }

  enable_telemetry = false
  tags             = var.tags
}

module "key_vault" {
  source  = "Azure/avm-res-keyvault-vault/azurerm"
  version = "0.13.2"

  name      = local.key_vault_name
  location  = var.location
  parent_id = var.resource_group_id
  tenant_id = var.tenant_id

  sku_name                      = "standard"
  purge_protection_enabled      = false
  soft_delete_retention_days    = 7
  public_network_access_enabled = true

  # L'identité du workspace accède au coffre comme service Azure approuvé ; tout autre accès réseau est refusé.
  network_acls = {
    bypass         = "AzureServices"
    default_action = "Deny"
  }

  diagnostic_settings = {
    for key, setting in {
      law = {
        name                  = "diag-law"
        workspace_resource_id = var.log_analytics_workspace_id
      }
    } : key => setting if local.diagnostics_enabled
  }

  enable_telemetry = false
  tags             = var.tags
}

module "workspace" {
  source  = "Azure/avm-res-machinelearningservices-workspace/azurerm"
  version = "0.10.0"

  name                = local.workspace_name
  location            = var.location
  resource_group_name = var.resource_group_name
  kind                = "Default"

  storage_account = {
    resource_id = module.storage.resource_id
  }
  key_vault = {
    resource_id = module.key_vault.resource_id
  }

  managed_identities = {
    system_assigned = true
  }

  public_network_access_enabled = var.public_network_access_enabled
  workspace_friendly_name       = var.friendly_name
  workspace_description         = var.description

  diagnostic_settings = {
    for key, setting in {
      law = {
        name                  = "diag-law"
        workspace_resource_id = var.log_analytics_workspace_id
      }
    } : key => setting if local.diagnostics_enabled
  }

  enable_telemetry = false
  tags             = var.tags
}
