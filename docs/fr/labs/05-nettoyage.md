---
title: "Lab I5 : nettoyage"
description: Détruire le socle du binôme par un plan de destruction approuvé, dresser l'inventaire et constater le Key Vault en suppression réversible
ms.date: 2026-12-03
ms.topic: tutorial
keywords:
  - terraform destroy
  - nettoyage
  - key vault
  - inventaire
estimated_reading_time: 8
---

## En bref

* Durée : 30 minutes
* Créneau : 15:40-16:10
* Objectif : le participant sait détruire des ressources par un plan de destruction sauvegardé et approuvé, en dresser l'inventaire et expliquer la suppression réversible d'un Key Vault.

## Prérequis

* Socle déployé au lab I3 ; branche `main` à jour.
* Gabarit `pipelines/templates/installer-terraform.yml` présent depuis le lab I2.
* Binôme pair disponible pour approuver la destruction.

## Permissions

* Azure DevOps : contribution au dépôt du binôme ; approbation de l'environnement du binôme pair.
* Azure : lecture sur le groupe du binôme pour l'inventaire. Le pipeline détruit avec la connexion `apply` du binôme.
* Purge des coffres : réservée à l'organisateur, en fin de journée, par `scripts/organisateur/Nettoyer.ps1`.

## Coûts

La destruction met fin à la facturation du socle. Le coffre supprimé de façon réversible n'est pas facturé, mais son nom reste réservé jusqu'à la purge.

## Étapes

1. Créez une branche et copiez le pipeline de destruction du point de contrôle `lab/solution/i5/pipelines/destroy.yml` dans `pipelines/destroy.yml`. Vous pouvez aussi demander à l'agent `iac-author` de le générer avec la skill `ado-pipeline-terraform`, puis comparer avec le point de contrôle.

    ```powershell
    git switch main
    git pull
    git switch -c chore/i5-destruction
    git add pipelines/destroy.yml
    git commit -m "ci(pipelines): destruction approuvée du socle"
    git push -u origin chore/i5-destruction
    ```

2. Relisez `pipelines/destroy.yml` : déclenchement manuel seulement, `terraform plan -destroy -out=tfdestroy`, inventaire avant, contrôle de l'empreinte et de l'âge, puis `terraform apply tfdestroy`. Le backend d'état n'est jamais détruit.
3. Ouvrez la demande de tirage, faites-la approuver par le binôme pair et fusionnez.
4. L'animation enregistre la définition de pipeline sur `pipelines/destroy.yml` et l'autorise pour la connexion et l'environnement du binôme.
5. Lancez manuellement le pipeline de destruction sur `main`.
6. Lisez l'inventaire produit par l'étape PlanDestroy (`inventaire-avant.txt`) : stockage, coffre, espace Log Analytics, paramètres de diagnostic et suffixe aléatoire.
7. Faites approuver l'étape ApplyDestroy par le binôme pair ; approuvez la sienne après lecture.
8. Lisez la fin du journal de l'étape ApplyDestroy : état vide, groupe sans ressource, coffre listé en suppression réversible avec sa date de purge planifiée.

!!! success "Résultat attendu"

    `terraform state list` ne retourne rien ; `az resource list` sur le groupe du binôme retourne une liste vide ; `az keyvault list-deleted` affiche le coffre du binôme avec une date de purge à 7 jours. Le groupe de ressources lui-même existe toujours : il appartient à l'organisateur.

!!! note "À valider en répétition (G11)"

    L'enregistrement de la seconde définition de pipeline, son autorisation et le délai d'apparition du coffre dans la liste des coffres supprimés restent à valider en répétition.

## Contrôle négatif

1. Quand l'étape ApplyDestroy de votre binôme attend l'approbation, tentez de l'approuver vous-même.
2. Azure DevOps doit refuser : l'auto-approbation est interdite sur l'environnement, y compris pour une destruction.
3. Constatez aussi que le pipeline de destruction ne démarre jamais seul (`trigger: none`) et qu'aucune commande `terraform destroy` n'est lancée depuis un poste.

## Dépannage

| Symptôme                                        | Remède                                                                           |
|-------------------------------------------------|----------------------------------------------------------------------------------|
| Pipeline de destruction introuvable             | L'animation n'a pas encore enregistré la définition (étape 4)                    |
| « plan expiré » à l'étape ApplyDestroy          | Relancer le pipeline complet : nouveau plan de destruction, nouvelle approbation |
| Ressource restante dans le groupe               | Noter son nom et son type ; l'organisateur la traite avec `Nettoyer.ps1`         |
| Coffre absent de la liste des coffres supprimés | Attendre quelques minutes, puis relancer la commande `az keyvault list-deleted`  |

## Point de contrôle

Le point de contrôle est `lab/solution/i5/pipelines/destroy.yml`. Si la destruction échoue à 16:05, l'organisateur détruit le socle avec `scripts/organisateur/Nettoyer.ps1` en fin de journée ; l'objectif I5 reste alors non validé.

## Nettoyage

* Supprimez les branches de travail locales et distantes.
* Supprimez de votre poste tout artefact de pipeline téléchargé.
* Le groupe de ressources, le backend d'état et la purge des coffres relèvent de l'organisateur.

    ```powershell
    git switch main
    git pull
    git branch -d chore/i5-destruction
    ```
