---
name: avm-terraform
description: "Versions figées, contrat des composants et règles AVM pour générer le socle de données Terraform de l'atelier 1. Use when: Terraform, module AVM, avm-res-storage-storageaccount, avm-res-keyvault-vault, avm-res-operationalinsights-workspace, enable_telemetry, versions.tf, diagnostic_settings, random_string."
---

<!-- à vérifier (G3) : chargement automatique de la skill par l'agent iac-author et affichage comme commande « / » dans la version figée de VS Code. -->

# AVM Terraform

Contrat de génération du socle de données gouverné déployé par chaque binôme dans son groupe de ressources précréé, en Canada Central (repli Canada East). Copilot propose le code ; les contrôles du pipeline et une personne autorisée décident.

## Quand l'utiliser

* Générer ou modifier `versions.tf`, `main.tf`, `variables.tf` ou `outputs.tf` du dossier `terraform/`.
* Ajouter, retirer ou configurer un module AVM du socle.
* Vérifier qu'une proposition respecte les versions et les paramètres décidés.

## Versions figées

| Élément | Contrainte | Remarque |
| --- | --- | --- |
| Terraform CLI | `1.17.3` exact | Installé par le pipeline avec vérification SHA256SUMS |
| `hashicorp/azurerm` | `>= 4.81, < 5` | Exigé par le module Key Vault 0.13.2 |
| `azure/azapi` | `~> 2.12` | Série 2.12.x |
| `hashicorp/random` | Version de la série courante fixée par le verrou | Suffixe de nommage |
| `Azure/avm-res-storage-storageaccount/azurerm` | `0.11.0` exact | ADLS Gen2 |
| `Azure/avm-res-keyvault-vault/azurerm` | `0.13.2` exact | Key Vault |
| `Azure/avm-res-operationalinsights-workspace/azurerm` | `0.7.0` exact | Exige Terraform `>= 1.16` |

* Épingler chaque module avec `version = "x.y.z"`, jamais avec une plage ni une branche.
* Ne jamais utiliser « latest », une branche principale ni `terraform init -upgrade`.
* Régénérer le verrou `.terraform.lock.hcl` multiplateforme après tout ajout de module ou de fournisseur, par l'animation ou le pipeline, jamais en séance improvisée.

## Contrat des composants

Le détail des paramètres décidés figure dans [contrat-composants.md](./references/contrat-composants.md). Résumé :

* ADLS Gen2 : espace de noms hiérarchique, `Standard_LRS`, conteneurs `brut` et `conforme`, clés partagées et accès public désactivés.
* Key Vault : SKU `standard`, RBAC, purge protection désactivée, rétention de suppression réversible de 7 jours, accès public refusé, aucun secret créé.
* Log Analytics : `PerGB2018`, rétention de 30 jours, requête Internet activée pour la vérification.
* Diagnostics : interface `diagnostic_settings` des modules, du stockage et du Key Vault vers Log Analytics.
* Nommage : suffixe `random_string`, aucun nom personnel ; groupe de ressources précréé reçu par variable, jamais créé par le code.

## Règles obligatoires

* Mettre `enable_telemetry = false` sur chaque module et sous-module AVM. La télémétrie par défaut crée des déploiements au niveau de l'abonnement, refusés à une identité limitée au groupe.
* Garder `purge_protection_enabled = false` et `soft_delete_retention_days = 7` sur le Key Vault, sinon le nom reste bloqué pendant la rétention.
* Ne créer aucune ressource hors du contrat : pas de réseau privé, de passerelle, de Fabric ni d'Azure ML dans le dossier du binôme.
* Ne placer aucune valeur d'environnement dans le code : abonnement, locataire, groupe et région passent par des variables.
* Ajouter une validation de variable sur la région, limitée à `canadacentral` et `canadaeast`.

## Procédure

1. Pour chaque module, appeler `search_modules` puis `get_module_details` avec la version épinglée et citer la version retournée.
2. Ouvrir le README balisé de cette version et vérifier le nom exact de chaque entrée avant de l'écrire ; les noms du contrat sont indicatifs.
3. Écrire `versions.tf` avec `required_version = "1.17.3"` et les fournisseurs du tableau.
4. Écrire `main.tf` avec le `random_string`, les trois modules et leurs `diagnostic_settings`.
5. Écrire `variables.tf` (groupe, région validée, préfixe) et `outputs.tf` (identifiants de ressources seulement, aucune clé).
6. Terminer par les versions citées, les hypothèses et les contrôles non exécutés.
