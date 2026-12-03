---
title: Atelier GitHub Copilot pour l'infrastructure Azure
description: Une journée pour faire générer par GitHub Copilot l'IaC Terraform AVM et le pipeline Azure DevOps d'un socle de données gouverné, sous contrôle humain
ms.date: 2026-12-03
ms.topic: overview
keywords:
  - github copilot
  - terraform
  - azure verified modules
  - azure devops
estimated_reading_time: 5
---

## En bref

Cet atelier d'une journée s'adresse aux équipes infrastructure d'une organisation de santé. À partir d'un besoin court, vous faites générer par GitHub Copilot le code Terraform basé sur les Azure Verified Modules (AVM) et le pipeline Azure DevOps. Vous relisez, corrigez et faites approuver ce code, puis vous déployez un socle de données gouverné et prouvez son nettoyage.

Copilot est l'auteur principal, jamais le décideur. Chaque changement passe par une demande de tirage, des contrôles automatisés, un plan sauvegardé et l'approbation d'une autre personne.

## Objectifs

À la fin de la journée, le participant sait :

* configurer des instructions de dépôt, un agent, des skills et des fichiers d'invite pour guider Copilot;
* faire générer un socle Terraform AVM et justifier chaque version de module par une source vérifiable;
* faire générer un pipeline Validate, Plan et Apply qui applique uniquement le plan sauvegardé et approuvé;
* expliquer la fédération d'identité de charge de travail et l'approbation croisée;
* détecter un défaut dans une demande de tirage piégée avec un agent de revue en lecture seule;
* détruire les ressources par un plan approuvé et en dresser l'inventaire.

## Public visé

* Personnes qui maîtrisent les bases de Git, d'Azure et de YAML
* Groupe de 16 participants au maximum, en 8 binômes
* Un animateur et un assistant technique par tranche de 8 personnes

Terraform, AVM et Azure DevOps Pipelines ne sont pas enseignés depuis zéro : une autoévaluation et une prélecture de 30 minutes précèdent la journée. Consultez la page [Préparation](preflight.md).

## Résultat final

Chaque binôme déploie dans son propre groupe de ressources un stockage ADLS Gen2 à deux zones (`brut` et `conforme`), un Key Vault sans secret et un espace Log Analytics qui reçoit les journaux de diagnostic. Le déploiement passe par un pipeline Azure DevOps avec approbation par le binôme pair, puis le socle est détruit de la même façon.

L'animation montre en complément une capacité Fabric F2 et un workspace Azure Machine Learning déployés par Terraform, pour faire le lien avec l'atelier données.

## Tranche déployable

```mermaid
flowchart LR
    pair[Binôme et Copilot] --> pr[Demande de tirage]
    pr --> validate[Validate : fmt, validate, Checkov]
    validate --> plan[Plan sauvegardé]
    plan --> approval{Approbation du binôme pair}
    approval --> apply[Apply du même plan]
    apply --> rg
    subgraph rg [Groupe de ressources du binôme]
        adls[ADLS Gen2 : brut et conforme]
        kv[Key Vault]
        law[Log Analytics]
    end
    adls -. diagnostics .-> law
    kv -. diagnostics .-> law
```

Description textuelle du schéma : le binôme et Copilot produisent une demande de tirage. Le pipeline exécute les contrôles de format, de validation et de sécurité, puis enregistre un plan. Après l'approbation du binôme pair, l'étape Apply applique ce même plan dans le groupe de ressources du binôme. Le stockage et le Key Vault envoient leurs journaux de diagnostic à Log Analytics.

## Hors périmètre

* Lakehouse, Warehouse, Power BI et passerelles de données
* Réseau privé et points de terminaison privés
* Déploiement complet d'une plateforme de données

Ces exclusions sont confirmées par écrit avant la journée (point G9). Le socle déployé reste une tranche simplifiée, pas une architecture de production.

## Parcours de la journée

* [Agenda](agenda.md) : horaire, durées et règle de retard
* [Préparation](preflight.md) : prérequis, autoévaluation et vérification du poste
* [Gouvernance](gouvernance.md) : politiques Copilot, résidence des données et IA responsable
* [Glossaire](glossaire.md) : vocabulaire français utilisé pendant la journée
* [Labs I1 à I5](labs/index.md) : guides pas à pas et points de contrôle
* [Démonstration Fabric et Azure ML](demo/fabric-azureml.md) : déroulé de 15:00
* [Storyboard du deck](cours/storyboard.md) : équivalent accessible des 24 diapositives, avec le [deck PPTX](assets/supports/atelier-infra-fr.pptx)
* [Notes d'animation](animation/notes.md) : minutage, règles de retard et bascules
* Évaluation : [quiz](evaluation/quiz.md), [fiche « mon cas »](evaluation/mon-cas.md) et [suivi](evaluation/suivi.md)

## Confidentialité

Toutes les données sont générées pour l'atelier. Aucun renseignement personnel, aucune donnée de patient et aucun identifiant d'environnement réel n'apparaît dans les supports. Les identifiants fictifs suivent le format `TEST-######`, les courriels utilisent le domaine `example.org` et les noms commencent par « Fictif ».
