output "storage_account_id" {
  description = "Identifiant ARM du compte ADLS Gen2."
  value       = module.storage.resource_id
}

output "storage_account_name" {
  description = "Nom du compte ADLS Gen2."
  value       = module.storage.name
}

output "container_names" {
  description = "Noms des conteneurs des zones du lac."
  value       = [for container in values(module.storage.containers) : container.name]
}

output "key_vault_id" {
  description = "Identifiant ARM du coffre Key Vault."
  value       = module.key_vault.resource_id
}

output "key_vault_name" {
  description = "Nom du coffre Key Vault."
  value       = module.key_vault.name
}

output "log_analytics_workspace_id" {
  description = "Identifiant ARM de l'espace de travail Log Analytics."
  value       = module.log_analytics.resource_id
}
