---
title: Notes d'animation
description: Minutage détaillé, points d'attention, règles de retard et bascules de l'atelier infrastructure
ms.date: 2026-12-03
ms.topic: how-to
keywords:
  - animation
  - minutage
  - contingence
estimated_reading_time: 8
---

## Rôles

* Animateur : théorie, démonstrations, gestion du temps et décisions de bascule.
* Assistant technique : un pour huit personnes ; dépannage des postes et des exécutions de pipeline, sans jamais prendre le clavier d'un binôme plus de deux minutes.
* Organisateur : environnement Azure et Azure DevOps, scripts de `scripts/organisateur/`, nettoyage de fin de journée.

## Minutage détaillé

Le minutage reprend l'[agenda](../agenda.md) ; les numéros de diapositives renvoient au [storyboard](../cours/storyboard.md).

| Horaire     | Durée  | Séquence                                    | Diapositives | Points d'attention                                                          |
|-------------|--------|---------------------------------------------|--------------|-----------------------------------------------------------------------------|
| 08:30-08:50 | 20 min | Théorie d'ouverture                         | 01-03        | Connexion Copilot vérifiée pour chaque binôme avant 08:50                   |
| 08:50-09:30 | 40 min | Théorie 20 + démo 20                        | 04-09        | Démonstration `iac-author` sur le stockage, avec une erreur corrigée        |
| 09:30-10:45 | 75 min | [Lab I1](../labs/01-generer-socle.md)       | 10-11        | Tour des binômes à 10:00 ; point de contrôle à 10:30                        |
| 10:45-11:00 | 15 min | Pause                                       |              | Repérer les binômes en retard                                               |
| 11:00-12:00 | 60 min | [Lab I2](../labs/02-generer-pipeline.md)    | 12-13        | Rappeler que le plan d'I2 n'est jamais appliqué ; point de contrôle à 11:50 |
| 12:00-13:00 | 60 min | Dîner                                       |              | Vérifier les exécutions restées en file d'attente                           |
| 13:00-13:20 | 20 min | Théorie                                     | 14-16        | Fédération, approbation croisée, sensibilité des plans, Policy en Audit     |
| 13:20-14:15 | 55 min | [Lab I3](../labs/03-approuver-appliquer.md) | 17           | Former les paires de binômes approbateurs avant 13:20                       |
| 14:15-14:30 | 15 min | Pause                                       |              | Préparer le correctif piégé pour la distribution                            |
| 14:30-15:00 | 30 min | [Lab I4](../labs/04-revue-agent.md)         | 18-19        | Révéler la liste des défauts injectés à 14:50                               |
| 15:00-15:40 | 40 min | [Démonstration](../demo/fabric-azureml.md)  | 20-21        | Capacité reprise à 14:45 ; pause devant le groupe                           |
| 15:40-16:10 | 30 min | [Lab I5](../labs/05-nettoyage.md)           | 22           | Définitions de pipeline de destruction enregistrées avant 15:40             |
| 16:10-16:30 | 20 min | Synthèse                                    | 23-24        | Fiche « mon cas » 10 min ; quiz post et rétroaction                         |

## Règles de retard

1. Réduire d'abord la démonstration de 15:00 à 20 minutes, Fabric seul.
2. Ne jamais raccourcir les labs I3, I4 ou I5 avant cette réduction.
3. Distribuer un point de contrôle à tout binôme qui accuse plus de 15 minutes de retard sur un lab.
4. Ne jamais déclarer validé un objectif sauté : consigner le point de contrôle utilisé dans le [suivi](../evaluation/suivi.md).

## Bascules

| Situation                              | Bascule                                                                 | Objectif touché                   |
|----------------------------------------|-------------------------------------------------------------------------|-----------------------------------|
| Serveur MCP indisponible               | README AVM balisés à la version retenue                                 | Citation MCP non validée          |
| Agent ou skill interdit par politique  | Guide manuel et point de contrôle                                       | Objectif correspondant non validé |
| Agents hébergés indisponibles          | Démonstration sur un binôme témoin                                      | I2, I3 ou I5 non validé           |
| Fédération ou backend en échec         | Arrêt de l'étape ; aucun contournement par secret ou application locale | I3 ou I5 non validé               |
| Capacité Fabric impossible à reprendre | Captures préenregistrées étiquetées comme telles                        | Démonstration seulement           |

La page [Contingence](contingence.md) détaille les autres scénarios.

## Points d'attention permanents

* Ne jamais projeter un plan, un état, un identifiant d'abonnement ni un nom de locataire.
* Ne jamais appliquer ni détruire depuis un poste, y compris pour « débloquer » un binôme.
* Rappeler à chaque lab que Copilot propose et qu'une personne décide.
* Noter les écarts des agents et des outils pour la [rétroaction](../evaluation/suivi.md) et la répétition suivante.

!!! note "À valider en répétition (G11)"

    Les heures de préparation (reprise de la capacité à 14:45, enregistrement des pipelines de destruction) restent à confirmer en répétition.
