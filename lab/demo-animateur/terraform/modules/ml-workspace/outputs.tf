output "workspace_id" {
  description = "Identifiant ARM du workspace Azure ML."
  value       = module.workspace.resource_id
}

output "workspace_name" {
  description = "Nom du workspace Azure ML, utilisé par le script de suppression permanente."
  value       = local.workspace_name
}

output "storage_account_id" {
  description = "Identifiant ARM du stockage non HNS du workspace."
  value       = module.storage.resource_id
}

output "key_vault_id" {
  description = "Identifiant ARM du coffre du workspace."
  value       = module.key_vault.resource_id
}

output "key_vault_name" {
  description = "Nom du coffre du workspace, utilisé par le script de purge."
  value       = module.key_vault.name
}
