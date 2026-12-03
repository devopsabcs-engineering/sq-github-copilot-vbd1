---
name: ado-pipeline-terraform
description: "Contrat du pipeline Azure DevOps Terraform de l'atelier 1 : installation vérifiée, fmt, validate, Checkov, plan sauvegardé, approbation hors YAML, apply du plan exact, fédération d'identité. Use when: pipeline, azure-pipelines.yml, AzureCLI@2, OIDC, ARM_USE_OIDC, plan apply, Checkov, artefact de plan."
---

<!-- à vérifier (G3) : chargement de la skill par l'agent iac-author dans la version figée de VS Code. -->
<!-- À valider en répétition (G11) : contrat de fédération, téléchargement de l'artefact courant et contrôle d'âge du plan, aucun pipeline n'ayant été exécuté dans le cloud. -->

# Pipeline Azure DevOps pour Terraform

Contrat du pipeline qui valide, planifie puis applique le socle d'un binôme. Le pipeline applique le plan sauvegardé et approuvé, jamais une nouvelle proposition de Copilot.

## Quand l'utiliser

* Générer ou modifier le fichier de pipeline du dossier `pipelines/`.
* Ajouter une étape de validation, de plan, d'application ou de vérification.
* Vérifier qu'une proposition respecte les règles de fédération et de confidentialité.

## Parcours imposé

Validate, puis Plan, puis approbation configurée hors YAML, puis Apply du plan sauvegardé, puis vérification et plan sans changement.

1. Utiliser `vmImage: ubuntu-24.04`, jamais `ubuntu-latest`.
2. Dans chaque job, installer Terraform `1.17.3` depuis le site de publication HashiCorp et vérifier l'archive avec `SHA256SUMS` avant de l'utiliser ; échouer si l'empreinte diffère. Terraform n'est pas préinstallé sur l'image.
3. Validate, sans identifiants Azure : `terraform fmt -check -recursive`, `terraform init -backend=false -input=false -lockfile=readonly`, `terraform validate`, puis `checkov -d terraform --framework terraform`.
4. Plan, avec identifiants fédérés : initialiser le backend, puis `terraform plan -input=false -out=tfplan`, sans `-target` ni `-refresh=false`.
5. Produire un rendu privé `terraform show -no-color tfplan` pour la revue, dans l'artefact restreint seulement.
6. Écrire un manifeste : SHA du commit, ID d'exécution, versions de la CLI et des fournisseurs, horodatage du plan et SHA-256 du fichier `tfplan`. Un hash détecte une divergence ; il ne prouve pas la provenance.
7. Publier un artefact nommé contenant seulement `tfplan`, le rendu et le manifeste ; jamais `.terraform/`, un état ou un fichier d'authentification.
8. Apply dans un job de déploiement lié à un environnement protégé ; l'approbation et l'interdiction d'auto-approbation sont configurées hors YAML par les propriétaires de l'environnement.
9. Télécharger l'artefact avec `download: current` et son nom explicite, jamais la dernière exécution réussie.
10. Avant l'application, vérifier le SHA-256 du plan et refuser un plan de plus de 60 minutes (règle pédagogique) : plan expiré ou état changé, nouveau plan et nouvelle approbation.
11. Appliquer avec `terraform apply -input=false tfplan`, sans nouvelle variable ni nouveau plan implicite.
12. Vérifier les propriétés ARM, puis refaire un plan avec `-detailed-exitcode` : 0 aucun changement, 1 erreur, 2 changements ; traiter 1 et 2 comme des échecs explicites.

## Fédération d'identité

* Utiliser la tâche `AzureCLI@2` avec une connexion de service fédérée et `addSpnToEnvironment: true`.
* Exporter explicitement `ARM_CLIENT_ID`, `ARM_TENANT_ID` et `ARM_SUBSCRIPTION_ID` à partir de la tâche, sans valeur codée.
* Définir `ARM_USE_OIDC=true` et `ARM_USE_AZUREAD=true` pour le fournisseur et le backend.
* Fournir `ARM_ADO_PIPELINE_SERVICE_CONNECTION_ID` et `SYSTEM_ACCESSTOKEN: $(System.AccessToken)` pour le renouvellement du jeton Azure DevOps.
* Ne jamais réutiliser dans Apply un jeton obtenu pendant Plan ; ne jamais le placer dans le manifeste ni dans l'artefact.
* Échouer explicitement si une variable requise manque.

## Règles de confidentialité

* Aucun secret, aucune clé, aucun identifiant d'abonnement ou de locataire dans le YAML ; utiliser les variables de la connexion de service.
* Aucun `set -x`, aucun `echo` ou `env` qui afficherait une variable d'authentification ; masquer la sortie de connexion.
* Plans, rendus et états peuvent contenir des valeurs sensibles : jamais dans Git, dans le site publié ni dans le contexte de Copilot.
* Proposer une rétention minimale des exécutions et des artefacts.

## Sortie attendue

Terminer par les hypothèses retenues, les réglages à faire hors YAML (environnement, approbateurs, verrou exclusif, autorisation de la connexion) et les contrôles non exécutés.
