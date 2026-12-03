---
description: "Lab I2 : générer le pipeline Azure DevOps plan/apply du socle Terraform"
agent: iac-author
argument-hint: "[fichier=pipelines/infra.yml]"
---

# I2 : Générer le pipeline

## Inputs

* ${input:fichier:pipelines/infra.yml}: (Optionnel, par défaut `pipelines/infra.yml`) Fichier de pipeline à créer ou à compléter.

## Consigne

Avec la skill ado-pipeline-terraform, génère le pipeline ${input:fichier:pipelines/infra.yml} pour le socle du dossier `terraform/`.
Ne lance aucune commande. Liste les hypothèses, les réglages à faire hors YAML et les contrôles restant à exécuter.

## Exigences

* Suivre le parcours imposé de la skill : Validate, Plan, approbation hors YAML, Apply du plan sauvegardé, vérification et plan sans changement.
* Installer Terraform 1.17.3 avec vérification SHA256SUMS dans chaque job, sur l'image `ubuntu-24.04`.
* Utiliser `AzureCLI@2` et les variables de fédération décrites dans la skill, sans aucune valeur d'abonnement, de locataire ni de connexion codée.
* N'ajouter aucun `set -x` et n'afficher aucune variable d'authentification.
