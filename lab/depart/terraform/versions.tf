# Versions figées pour l'atelier : ne jamais utiliser init -upgrade en séance.
terraform {
  required_version = "= 1.17.3"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.81, < 5.0"
    }
    azapi = {
      source  = "Azure/azapi"
      version = "~> 2.12.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    # Fournisseur transitif exigé par les modules Key Vault et Log Analytics.
    time = {
      source  = "hashicorp/time"
      version = "~> 0.13"
    }
  }

  # Configuration partielle : compte, conteneur et clé d'état fournis par le pipeline (-backend-config).
  backend "azurerm" {}
}

provider "azurerm" {
  features {}
  resource_provider_registrations = "none"
  storage_use_azuread             = true
}

provider "azapi" {}
