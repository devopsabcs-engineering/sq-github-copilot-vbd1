# Contrat des composants du socle

Paramètres décidés pour le tronc commun de chaque binôme. Les noms d'entrées sont indicatifs : les confirmer dans le README balisé de la version épinglée avant de générer le code.

<!-- à vérifier (G3) : noms d'entrées exacts des modules AVM 0.11.0, 0.13.2 et 0.7.0 ; création des conteneurs par le plan de gestion avec l'accès public désactivé (cas de répétition). -->

## Compte de stockage ADLS Gen2

Module `Azure/avm-res-storage-storageaccount/azurerm`, version `0.11.0`.

| Paramètre décidé | Entrée indicative | Valeur |
| --- | --- | --- |
| Espace de noms hiérarchique | `is_hns_enabled` | `true` |
| Réplication | `account_replication_type` | `"LRS"` (Standard_LRS) |
| Clés partagées | `shared_access_key_enabled` | `false` |
| Accès réseau public | `public_network_access_enabled` | `false` |
| Conteneurs | `containers` | `brut` et `conforme`, accès anonyme interdit |
| Télémétrie | `enable_telemetry` | `false` |
| Diagnostics | `diagnostic_settings` | Vers l'espace Log Analytics |

## Key Vault

Module `Azure/avm-res-keyvault-vault/azurerm`, version `0.13.2`.

| Paramètre décidé | Entrée indicative | Valeur |
| --- | --- | --- |
| SKU | `sku_name` | `"standard"` (défaut du module : premium) |
| Modèle d'autorisation | RBAC, politiques d'accès héritées désactivées | RBAC |
| Purge protection | `purge_protection_enabled` | `false` (défaut du module : true) |
| Rétention de suppression réversible | `soft_delete_retention_days` | `7` |
| Accès réseau public | `public_network_access_enabled` | `false` |
| ACL réseau | `network_acls` | Action par défaut `Deny` |
| Secrets | Aucun | Aucun secret créé, aucun chemin de plan de données |
| Télémétrie | `enable_telemetry` | `false` |
| Diagnostics | `diagnostic_settings` | Vers l'espace Log Analytics |

## Espace Log Analytics

Module `Azure/avm-res-operationalinsights-workspace/azurerm`, version `0.7.0`.

| Paramètre décidé | Entrée indicative | Valeur |
| --- | --- | --- |
| SKU | `log_analytics_workspace_sku` | `"PerGB2018"` |
| Rétention | `log_analytics_workspace_retention_in_days` | `30` |
| Requête Internet | `log_analytics_workspace_internet_query_enabled` | Activée pour la vérification ; type à confirmer dans le README |
| Ingestion Internet | `log_analytics_workspace_internet_ingestion_enabled` | Valeur par défaut du module (désactivée) |
| Télémétrie | `enable_telemetry` | `false` |

## Nommage et portée

| Élément | Règle |
| --- | --- |
| Suffixe | `random_string` minuscule, sans caractère spécial, réutilisé par les trois ressources |
| Groupe de ressources | Précréé par l'animation, reçu par la variable `resource_group_name` |
| Région | Variable `location` validée : `canadacentral` ou `canadaeast` |
| Noms | Préfixe court en anglais plus suffixe ; aucun nom personnel ni identifiant d'environnement |
| Sorties | Identifiants de ressources seulement ; aucune clé ni chaîne de connexion |
