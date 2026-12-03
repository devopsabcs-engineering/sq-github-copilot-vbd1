---
description: "Lab I1 : générer le socle de données Terraform AVM du binôme à partir de besoin.md"
agent: iac-author
argument-hint: "[besoin=besoin.md]"
---

# I1 : Générer le socle

## Inputs

* ${input:besoin:besoin.md}: (Optionnel, par défaut `besoin.md`) Fichier décrivant le besoin court du binôme.

## Consigne

Avec la skill avm-terraform, génère le socle décrit dans ${input:besoin:besoin.md}.
Vérifie chaque version de module avec les outils MCP du registre et cite-la.
Ne lance aucune commande. Liste les hypothèses et les contrôles restant à exécuter.

## Exigences

* Produire `terraform/main.tf` et `terraform/outputs.tf` ; compléter `terraform/variables.tf` sans modifier les versions figées de `terraform/versions.tf`.
* Respecter le contrat des composants de la skill : stockage ADLS Gen2, Key Vault, Log Analytics, paramètres de diagnostic et suffixe `random_string`.
* Mettre `enable_telemetry = false` sur chaque module.
* N'utiliser aucune valeur d'environnement réelle ; le groupe de ressources et la région passent par des variables.
