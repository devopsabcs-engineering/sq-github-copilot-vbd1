---
title: "Lab I2 : générer le pipeline"
description: Faire générer le pipeline Azure DevOps Validate, Plan et Apply avec la skill ado-pipeline-terraform, ouvrir une demande de tirage et observer un plan pédagogique jamais appliqué
ms.date: 2026-12-03
ms.topic: tutorial
keywords:
  - azure devops
  - pipeline
  - terraform plan
  - ado-pipeline-terraform
estimated_reading_time: 10
---

## En bref

* Durée : 60 minutes
* Créneau : 11:00-12:00
* Objectif : le participant sait faire générer un pipeline qui valide, planifie et n'applique que le plan sauvegardé, puis prouver qu'un contrôle déterministe bloque un changement non conforme.

!!! warning "Plan pédagogique"

    Le plan produit dans ce lab sert à l'apprentissage. Il n'est jamais appliqué : l'étape Apply ne s'exécute pas pour une demande de tirage. Le lab I3 calcule un nouveau plan.

## Prérequis

* Branche `feature/i1-socle` poussée, avec un socle vert (lab I1 ou son point de contrôle).
* Définition de pipeline déjà enregistrée par l'animation sur `pipelines/infra.yml`, avec la validation de build comme politique de branche sur `main`.
* Fichier `pipelines/variables/binome.yml` écrit par l'animation ; ne le modifiez pas.
* Skill `ado-pipeline-terraform` présente sous `.github/skills/`.

## Permissions

* Azure DevOps : contribution au dépôt du binôme, création de demande de tirage, lecture des exécutions du pipeline.
* Azure : aucune permission personnelle. Le pipeline utilise la connexion de service `plan` du binôme, en lecture, par fédération d'identité.

## Coûts

* Minutes d'agent hébergé Microsoft pour deux ou trois exécutions.
* Aucune ressource Azure créée.

## Étapes

1. Sur la branche `feature/i1-socle`, ouvrez le clavardage, choisissez l'agent `iac-author` et lancez l'invite `.github/prompts/i2-generer-pipeline.prompt.md` (commande `/i2-generer-pipeline`) avec le paramètre `fichier=pipelines/infra.yml`.
2. Relisez le YAML proposé. Vérifiez au minimum :
    * l'image `ubuntu-24.04` et l'installation de Terraform 1.17.3 avec vérification SHA256SUMS dans chaque job ;
    * l'étape Validate sans identifiant Azure : `fmt`, `init -backend=false`, `validate`, Checkov ;
    * `terraform plan -out=tfplan` publié en artefact avec un manifeste d'empreintes ;
    * l'étape Apply limitée à `main`, hors demande de tirage, liée à l'environnement du binôme, qui applique `tfplan` et rien d'autre ;
    * l'absence de `set -x`, de valeur d'abonnement, de locataire ou de connexion codée.
3. Demandez à l'agent la liste des réglages hors YAML. Comparez-la avec la section « Réglages hors YAML » ci-dessous.
4. Si l'agent a créé un gabarit d'installation, vérifiez qu'il existe sous `pipelines/templates/`. Sinon, copiez le gabarit du point de contrôle `lab/solution/i2/pipelines/templates/installer-terraform.yml`.
5. Validez et poussez, puis ouvrez la demande de tirage vers `main`.

    ```powershell
    git add pipelines
    git commit -m "ci(pipelines): Validate, Plan et Apply du plan sauvegardé"
    git push
    ```

    Dans la description de la demande de tirage, indiquez les versions citées, les corrections humaines faites en I1 et les contrôles exécutés localement.

6. Observez l'exécution déclenchée par la politique de branche : Validate puis Plan s'exécutent ; Apply est ignorée.
7. Ouvrez l'artefact `plan-bXX` de l'exécution. Lisez `manifest.json` (commit, empreinte du plan, empreinte du verrou, date). Ne copiez jamais le contenu de `plan-revue.txt` dans Copilot ni dans un canal de discussion.

!!! success "Résultat attendu"

    La demande de tirage est ouverte ; l'exécution affiche Validate et Plan réussis, Apply ignorée ; l'artefact contient `tfplan`, `plan-revue.txt`, `.terraform.lock.hcl` et `manifest.json`.

!!! note "À valider en répétition (G11)"

    Le contrat de fédération (`ARM_USE_OIDC`, `ARM_ADO_PIPELINE_SERVICE_CONNECTION_ID`) et l'accès au backend d'état restent à valider en répétition (G4/G11).

## Réglages hors YAML

Ces réglages sont faits par l'animation et ne peuvent pas être imposés par le YAML :

* approbateurs de l'environnement : le binôme pair, sans auto-approbation ;
* délai d'expiration de l'approbation ;
* autorisation des connexions de service et de l'environnement pour ce seul pipeline ;
* contrôle de branche `main` sur la connexion `apply`.

## Contrôle négatif

1. Ajoutez volontairement une indentation fautive dans `terraform/main.tf`, par exemple trois espaces devant un argument.
2. Validez et poussez sur la même branche.
3. Constatez l'échec de l'étape Validate sur `terraform fmt -check -recursive` ; l'étape Plan ne démarre pas.
4. Corrigez avec `terraform fmt -recursive` depuis `terraform/`, validez et poussez. L'exécution suivante redevient verte.

## Dépannage

| Symptôme                                                | Remède                                                                        |
|---------------------------------------------------------|-------------------------------------------------------------------------------|
| Gabarit `templates/installer-terraform.yml` introuvable | Copier le gabarit du point de contrôle (étape 4)                              |
| Échec du téléchargement de Terraform                    | Vérifier l'accès de l'agent à `releases.hashicorp.com` ; prévenir l'animation |
| Échec d'authentification à l'étape Plan                 | Ne rien modifier dans le YAML ; prévenir l'animation (connexion fédérée)      |
| Pipeline en attente d'autorisation de ressource         | L'animation autorise la connexion pour ce seul pipeline                       |
| Apply démarre sur la demande de tirage                  | Arrêter l'exécution : la condition de l'étape Apply est incorrecte            |

## Point de contrôle

Si le pipeline n'est pas vert à 11:50, remplacez le contenu de `pipelines/` par `lab/solution/i2/pipelines/` (sans toucher à `pipelines/variables/binome.yml`), puis poussez. Notez que l'objectif I2 n'est pas validé.

## Nettoyage

* Laissez la demande de tirage ouverte : elle est fusionnée au début du lab I3.
* Supprimez de votre poste tout artefact téléchargé ; un plan peut contenir des informations sensibles.
