---
title: Labs de l'atelier infrastructure
description: Vue d'ensemble des cinq labs I1 à I5 et gabarit commun de rédaction des guides
ms.date: 2026-12-03
ms.topic: overview
keywords:
  - labs
  - gabarit
  - terraform
  - azure devops
estimated_reading_time: 5
---

## Vue d'ensemble

Les cinq labs suivent le fil de la journée : générer le socle, générer le pipeline, faire approuver puis appliquer le plan, faire revoir une demande de tirage piégée, puis détruire le socle. Chaque binôme travaille dans son propre dépôt Azure Repos, créé à partir du code de départ `lab/depart/` du dépôt de l'atelier.

| Lab | Créneau     | Durée  | Guide                                               | Preuve principale                                      |
|-----|-------------|--------|-----------------------------------------------------|--------------------------------------------------------|
| I1  | 09:30-10:45 | 75 min | [Générer le socle](01-generer-socle.md)             | fmt, validate et Checkov verts ; versions citées       |
| I2  | 11:00-12:00 | 60 min | [Générer le pipeline](02-generer-pipeline.md)       | Validate + Plan pédagogique ; contrôle négatif détecté |
| I3  | 13:20-14:15 | 55 min | [Approuver et appliquer](03-approuver-appliquer.md) | Même plan appliqué ; plan sans changement              |
| I4  | 14:30-15:00 | 30 min | [Revue par agent](04-revue-agent.md)                | Défaut relevé ; refus d'apply constaté                 |
| I5  | 15:40-16:10 | 30 min | [Nettoyage](05-nettoyage.md)                        | Destruction approuvée ; inventaire vide                |

La démonstration animateur de 15:00 est décrite dans [Fabric et Azure ML](../demo/fabric-azureml.md).

```mermaid
flowchart LR
    i1[I1 : socle généré] --> i2[I2 : pipeline et plan pédagogique]
    i2 --> i3[I3 : plan approuvé et appliqué]
    i3 --> i4[I4 : revue d'une demande piégée]
    i4 --> i5[I5 : destruction approuvée]
```

Description textuelle du schéma : les labs s'enchaînent de I1 à I5. Chaque lab part du résultat du précédent ou de son point de contrôle.

## Règles communes

* Copilot propose ; des contrôles déterministes et une personne autorisée décident.
* Aucun `terraform apply` ni `terraform destroy` depuis un poste : seul le pipeline applique un plan sauvegardé, revu et approuvé.
* Aucun plan, état, jeton ni donnée réelle dans une invite Copilot.
* Un point de contrôle permet de poursuivre ; il ne valide pas l'objectif sauté. Notez-le dans votre fiche de suivi.

## Points de contrôle

Chaque lab fournit un point de contrôle dans le dépôt de l'atelier, sous `lab/solution/`. L'animation le distribue si un binôme accuse plus de 15 minutes de retard.

| Lab | Point de contrôle                                  |
|-----|----------------------------------------------------|
| I1  | `lab/solution/i1/terraform/`                       |
| I2  | `lab/solution/i2/pipelines/`                       |
| I3  | Aucun fichier : l'objectif porte sur l'approbation |
| I4  | `lab/solution/i4/pr-piegee.patch`                  |
| I5  | `lab/solution/i5/pipelines/destroy.yml`            |

## Gabarit d'un guide

Chaque guide respecte la structure suivante, dans cet ordre. Les rédacteurs de nouveaux labs la reprennent telle quelle.

1. En-tête : durée, créneau, objectif formulé « le participant sait… ».
2. Prérequis : état attendu du dépôt et outils.
3. Permissions : droits Azure et Azure DevOps nécessaires.
4. Coûts : ressources facturées et durée de vie.
5. Étapes numérotées, avec l'invite Copilot citée par son chemin dans le dépôt (par exemple `.github/prompts/i1-generer-socle.prompt.md`) et les commandes complètes.
6. Résultat attendu, dans une admonition « Résultat attendu ».
7. Contrôle négatif : une action qui doit échouer ou être refusée.
8. Dépannage : symptômes fréquents et remèdes.
9. Point de contrôle : chemin sous `lab/solution/`, toujours en code en ligne.
10. Nettoyage : ce qu'il faut supprimer ou conserver à la fin du lab.

Tout élément qui n'a pas encore été exécuté dans le cloud porte la mention « À valider en répétition (G11) ».

!!! note "Chemins du dépôt"

    Les fichiers hors du site, comme les invites, le code Terraform et les pipelines, sont cités en code en ligne, jamais par un lien relatif. Ouvrez-les depuis VS Code.
