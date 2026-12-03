output "ml_workspace_id" {
  description = "Identifiant ARM du workspace Azure ML de l'atelier 2."
  value       = module.ml_workspace.workspace_id
}

output "ml_workspace_name" {
  description = "Nom du workspace Azure ML de l'atelier 2."
  value       = module.ml_workspace.workspace_name
}
