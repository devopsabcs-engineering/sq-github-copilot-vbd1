---
title: "Lab I3 : approuver et appliquer"
description: Fusionner la demande de tirage, faire approuver le nouveau plan par le binôme pair, appliquer exactement ce plan et prouver l'absence de dérive
ms.date: 2026-12-03
ms.topic: tutorial
keywords:
  - approbation
  - environnement
  - terraform apply
  - log analytics
estimated_reading_time: 10
---

## En bref

* Durée : 55 minutes
* Créneau : 13:20-14:15
* Objectif : le participant sait faire approuver un plan par une autre personne, vérifier que le pipeline applique exactement ce plan, puis prouver par un plan sans changement que l'état déployé correspond au code.

## Prérequis

* Demande de tirage du lab I2 ouverte, avec Validate et Plan verts.
* Membres du binôme pair joignables : vous approuvez leur plan, ils approuvent le vôtre.
* Environnement du binôme configuré par l'animation : approbateurs du binôme pair, auto-approbation interdite.

## Permissions

* Azure DevOps : approbation de la demande de tirage du binôme pair ; approbation de l'environnement du binôme pair.
* Azure : lecture sur le groupe de ressources de votre binôme, pour la vérification.
* Le pipeline applique avec la connexion `apply` du binôme, limitée à son groupe de ressources.

## Coûts

* Stockage Standard_LRS vide, Key Vault Standard sans secret et Log Analytics PerGB2018 avec quelques mégaoctets de journaux : coût marginal pour quelques heures. Le montant exact est à confirmer avec la calculatrice de prix, en dollars canadiens.
* Minutes d'agent hébergé pour deux exécutions.

## Étapes

1. Demandez au binôme pair de relire votre demande de tirage. L'auteur ne compte pas comme relecteur.
2. Après approbation et validation de build verte, fusionnez la demande de tirage dans `main`.
3. Constatez que la fusion déclenche une nouvelle exécution sur `main`. Ce nouveau plan remplace le plan pédagogique d'I2, qui n'est jamais appliqué.
4. Quand l'étape Apply attend l'approbation, prévenez le binôme pair. Il ouvre l'exécution, consulte le résumé du plan dans le journal de l'étape Plan, puis approuve dans les 60 minutes.
5. Approuvez à votre tour l'exécution du binôme pair, après lecture de son plan. Vérifiez au minimum : trois modules, aucune suppression, aucun groupe de ressources créé.
6. Suivez l'étape Apply : elle vérifie le commit, l'empreinte du plan, l'empreinte du verrou et l'âge du plan avant `terraform apply tfplan`.
7. Suivez l'étape Verify : propriétés ARM du stockage et du coffre, paramètres de diagnostic, puis `terraform plan -detailed-exitcode`.
8. Dans le portail Azure, ouvrez l'espace Log Analytics de votre binôme et lancez la requête suivante. Les journaux peuvent prendre une quinzaine de minutes à arriver.

    ```kusto
    AzureDiagnostics
    | where TimeGenerated > ago(1h)
    | summarize evenements = count() by ResourceProvider, Category
    ```

!!! success "Résultat attendu"

    Apply réussie après l'approbation du binôme pair ; Verify affiche « Plan sans changement : état conforme. » ; les propriétés ARM montrent l'espace de noms hiérarchique activé, les clés partagées et l'accès public désactivés, une rétention de 7 jours sur le coffre et la purge protection désactivée.

!!! note "À valider en répétition (G11)"

    L'arrivée des journaux du coffre dans `AzureDiagnostics` et le délai d'ingestion restent à confirmer en répétition. Repli : constater la présence des paramètres de diagnostic avec la sortie de l'étape Verify.

## Contrôle négatif

1. Tentez d'approuver l'exécution de votre propre binôme.
2. Azure DevOps doit refuser l'approbation, car l'auto-approbation est interdite sur l'environnement.
3. Variante si le temps le permet : laissez une approbation en attente au-delà du délai. L'exécution expire ; il faut un nouveau plan et une nouvelle approbation.

## Dépannage

| Symptôme                              | Remède                                                                                |
|---------------------------------------|---------------------------------------------------------------------------------------|
| « plan expiré » à l'étape Apply       | Relancer l'exécution complète : nouveau plan, nouvelle approbation                    |
| « verrou des fournisseurs différent » | Le verrou a changé entre Plan et Apply : relancer l'exécution complète                |
| Verrou d'état occupé                  | Attendre la fin de l'autre exécution du binôme ; ne jamais forcer le déverrouillage   |
| Verify signale une dérive             | Ne rien corriger dans le portail ; signaler à l'animation et comparer le plan au code |
| Autorisation refusée sur le groupe    | Prévenir l'animation : rôle de la connexion `apply` à vérifier                        |

## Point de contrôle

Ce lab n'a pas de fichier de point de contrôle : l'objectif porte sur l'approbation et l'application. En cas de blocage d'infrastructure, l'animation montre l'exécution d'un binôme témoin ; l'objectif I3 reste alors non validé.

## Nettoyage

* Ne supprimez rien : le socle sert aux labs I4 et I5.
* Supprimez la branche `feature/i1-socle` après la fusion.

    ```powershell
    git switch main
    git pull
    git branch -d feature/i1-socle
    ```
