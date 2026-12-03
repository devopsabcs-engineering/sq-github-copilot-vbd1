output "fabric_capacity_id" {
  description = "Identifiant ARM de la capacité Fabric de démonstration."
  value       = azurerm_fabric_capacity.demo.id
}

output "fabric_capacity_name" {
  description = "Nom de la capacité Fabric, utilisé pour la pause et la suppression."
  value       = azurerm_fabric_capacity.demo.name
}

output "ml_workspace_name" {
  description = "Nom du workspace Azure ML de démonstration."
  value       = module.ml_workspace.workspace_name
}

output "ml_key_vault_name" {
  description = "Nom du coffre du workspace de démonstration."
  value       = module.ml_workspace.key_vault_name
}
