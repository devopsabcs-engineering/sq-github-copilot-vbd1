---
title: "Démonstration : Fabric F2 et Azure ML par Terraform"
description: Déroulé minuté de la démonstration animateur de 15:00, capacité Fabric F2 et workspace Azure Machine Learning déployés par Terraform, avec pause de la capacité
ms.date: 2026-12-03
ms.topic: how-to
keywords:
  - fabric
  - azure machine learning
  - terraform
  - démonstration
estimated_reading_time: 7
---

## En bref

* Durée : 40 minutes, réduites à 20 minutes selon la règle de retard
* Créneau : 15:00-15:40
* Animée par : l'animateur ; les participants observent
* Objectif : le participant sait expliquer comment le même processus Terraform gouverné déploie une capacité Fabric et un workspace Azure ML, et comment ce socle prépare l'atelier données.

## Code présenté

| Chemin du dépôt                                      | Rôle                                                                              |
|------------------------------------------------------|-----------------------------------------------------------------------------------|
| `lab/demo-animateur/terraform/demo/`                 | Racine de la démonstration : capacité Fabric F2 et workspace Azure ML distinct    |
| `lab/demo-animateur/terraform/modules/ml-workspace/` | Module local : workspace Azure ML AVM, stockage non HNS dédié, coffre             |
| `lab/demo-animateur/terraform/atelier2/`             | Racine du workspace de l'atelier 2, créé à J-14 et jamais détruit par l'atelier 1 |
| `scripts/organisateur/Nettoyer.ps1`                  | Suppression permanente du workspace de démonstration et de la capacité, à 16:30   |

## Préparation par l'organisateur

* La capacité et le workspace de démonstration sont déployés avant la séance par un plan sauvegardé et approuvé, dans le groupe réservé à la démonstration. Aucune application n'a lieu depuis un poste.
* Les administrateurs de la capacité sont un groupe animateur, fournis hors dépôt par la variable `fabric_administration_members`.
* La capacité est reprise 15 minutes avant la démonstration, puis mise en pause à la fin.

!!! note "À valider en répétition (G11)"

    Le déploiement de la racine `demo`, la reprise et la pause de la capacité, ainsi que les commandes de l'extension `az fabric`, restent à valider en répétition. Le prix d'environ 0,36 USD par heure pour F2 est un prix de liste américain ; le prix canadien est à confirmer.

## Déroulé minuté

| Minutes | Séquence                                                                                                                            |
|---------|-------------------------------------------------------------------------------------------------------------------------------------|
| 0-5     | Rappel du socle des binômes ; place de Fabric et d'Azure ML dans la plateforme de données de l'organisation de santé                |
| 5-15    | Lecture de `demo/main.tf` : `azurerm_fabric_capacity`, SKU limité à F2 ou F4, nom sans tiret, étiquettes `usage = demonstration`    |
| 15-25   | Lecture du module `ml-workspace` : AVM épinglé, stockage non HNS dédié, `enable_telemetry = false`, suppression permanente scriptée |
| 25-32   | Portail : capacité active, workspace Azure ML ; exécution Verify avec plan sans changement                                          |
| 32-37   | Lien vers l'atelier 2 : même code pour le workspace de l'atelier données, jamais détruit aujourd'hui                                |
| 37-40   | Mise en pause de la capacité devant le groupe ; rappel de la suppression à 16:30                                                    |

Version réduite à 20 minutes : 0-5 rappel, 5-15 capacité Fabric seule, 15-20 pause de la capacité. Le workspace Azure ML est alors seulement mentionné.

## Points d'attention

* Ne jamais afficher un plan, un état, un identifiant d'abonnement ni un nom de locataire à l'écran ; utiliser un groupe et un abonnement de démonstration aux noms génériques.
* Distinguer le workspace de démonstration, supprimé le jour même, du workspace de l'atelier 2, protégé par `-ProtectedResourceGroups`.
* Rappeler que réseau privé, passerelles, entrepôt et Power BI sont hors périmètre et figurent dans la feuille de route de production.

## Repli

| Panne                           | Repli                                                                                  |
|---------------------------------|----------------------------------------------------------------------------------------|
| Capacité impossible à reprendre | Captures préparées en répétition, étiquetées « préenregistrées »                       |
| Portail Azure inaccessible      | Lecture du code et des sorties Terraform `fabric_capacity_name` et `ml_workspace_name` |
| Retard accumulé avant 15:00     | Version réduite à 20 minutes, Fabric seul                                              |

## Nettoyage

À 16:30, l'organisateur exécute `scripts/organisateur/Nettoyer.ps1`, d'abord avec `-WhatIf`. Le script supprime définitivement le workspace Azure ML de démonstration, supprime la capacité Fabric et purge les coffres en suppression réversible. Le backend d'état et le workspace de l'atelier 2 sont conservés.
