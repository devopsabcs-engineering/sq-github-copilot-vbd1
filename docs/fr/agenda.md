---
title: Agenda de la journée
description: Horaire de l'atelier infrastructure, durées, ventilation entre théorie, démonstration et pratique, et règle de retard
ms.date: 2026-12-03
ms.topic: reference
keywords:
  - agenda
  - atelier
estimated_reading_time: 4
---

## Horaire

La journée se déroule de 08 h 30 à 16 h 30, soit 480 minutes de présence dont 390 minutes pédagogiques.

| Horaire     | Durée  | Format               | Séquence et preuve attendue                                                                              |
|-------------|--------|----------------------|----------------------------------------------------------------------------------------------------------|
| 08:30-08:50 | 20 min | Théorie              | Architecture générique, tranche déployable, confidentialité, IA responsable ; connexion Copilot vérifiée |
| 08:50-09:30 | 40 min | Théorie 20 + démo 20 | Instructions, fichiers d'invite, agent, skill, MCP, AVM et versions ; `iac-author` génère le stockage    |
| 09:30-10:45 | 75 min | Lab I1               | ADLS, Key Vault, Log Analytics et diagnostics générés ; versions citées ; fmt, validate et Checkov verts |
| 10:45-11:00 | 15 min | Pause                | Pause                                                                                                    |
| 11:00-12:00 | 60 min | Lab I2               | YAML généré avec la skill pipeline ; demande de tirage ; Validate + Plan pédagogique ; contrôle négatif  |
| 12:00-13:00 | 60 min | Dîner                | Dîner                                                                                                    |
| 13:00-13:20 | 20 min | Théorie              | Fédération d'identité, environnements, approbation croisée, Policy en Audit, sensibilité des plans       |
| 13:20-14:15 | 55 min | Lab I3               | Nouveau plan, approbation du binôme pair, application du même plan, vérification, plan sans changement   |
| 14:15-14:30 | 15 min | Pause                | Pause                                                                                                    |
| 14:30-15:00 | 30 min | Lab I4               | `iac-review` sur une demande de tirage piégée ; défaut détecté ; refus d'apply constaté                  |
| 15:00-15:40 | 40 min | Démo                 | Fabric F2 et workspace Azure ML par Terraform ; lien vers l'atelier données ; pause de la capacité       |
| 15:40-16:10 | 30 min | Lab I5               | Plan de destruction, approbation, suppression, inventaire ; Key Vault en suppression réversible          |
| 16:10-16:30 | 20 min | Synthèse             | Feuille de route production ; fiche « mon cas » ; quiz post et rétroaction                               |

Le plan produit au lab I2 sert à l'apprentissage et n'est jamais appliqué. Le lab I3 calcule un nouveau plan, le fait approuver, puis applique ce plan précis.

## Arithmétique

* Minutes pédagogiques : 20 + 40 + 75 + 60 + 20 + 55 + 30 + 40 + 30 + 20 = 390
* Pauses et dîner : 15 + 60 + 15 = 90
* Présence totale : 390 + 90 = 480

## Ventilation

| Format              | Calcul                 | Minutes |
|---------------------|------------------------|---------|
| Théorie et synthèse | 20 + 20 + 20 + 20      | 80      |
| Démonstration       | 20 + 40                | 60      |
| Pratique            | 75 + 60 + 55 + 30 + 30 | 250     |
| Total pédagogique   | 80 + 60 + 250          | 390     |

La pratique occupe près des deux tiers du temps pédagogique. Les diapositives expliquent les principes pendant les créneaux existants et n'ajoutent aucun temps.

## Règle de retard

* Réduire d'abord la démonstration de 15:00 à 20 minutes, Fabric seul
* Ne jamais raccourcir les labs I3, I4 ou I5 avant cette réduction
* Ne jamais déclarer validé un objectif sauté : un point de contrôle permet de poursuivre, il ne prouve pas la manipulation

## Option de journée prolongée

Si le commanditaire exige huit heures pédagogiques effectives, la journée peut aller de 08 h 00 à 17 h 30 avec les mêmes pauses. Cette option exige une décision écrite au point G1 : le contenu ci-dessus ne s'allonge pas implicitement, et aucune troisième formule n'est appliquée sans accord.
