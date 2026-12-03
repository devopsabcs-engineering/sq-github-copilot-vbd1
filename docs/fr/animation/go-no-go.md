---
title: Points go/no-go
description: Liste datée des contrôles G1 à G11 avec responsable, critère de décision et plan B, et politiques Copilot à capturer avant l'atelier
ms.date: 2026-12-03
ms.topic: reference
keywords:
  - go/no-go
  - préparation
  - animation
estimated_reading_time: 6
---

## Principe

Chaque lacune connue est soit corrigée dans les supports, soit convertie en point go/no-go daté avec un critère vérifiable et un plan B. Un objectif atteint seulement par un plan B est déclaré « non validé », jamais simulé.

Les échéances sont relatives à la date de l'atelier (J). Les responsables marqués « (C) » sont des personnes nommées par l'organisation de santé.

## Tableau des contrôles

| Point | Échéance   | Responsable                                     | Contrôle                                                                                                   | Critère go                                           | Plan B si no-go                                                       |
|-------|------------|-------------------------------------------------|------------------------------------------------------------------------------------------------------------|------------------------------------------------------|-----------------------------------------------------------------------|
| G1    | J-30       | Commanditaire (C) et animation                  | Sens des huit heures, date, taille du groupe, binômes                                                      | Décision écrite                                      | Report de la production des supports                                  |
| G2    | J-14       | Administrateur Copilot (C)                      | Licences Copilot Business ou Enterprise, politiques nommées, budget de crédits IA, modèle par défaut       | 100 % des comptes testés ; captures assainies        | Participant retiré ou fonction concernée en démonstration             |
| G3    | J-14       | Animation et administrateur des postes (C)      | Harness imposé et restrictions d'outils des agents personnalisés                                           | Fonctionnent sur un poste participant                | Démonstration par l'animation ; objectifs d'agent marqués non validés |
| G4    | J-14       | Animation et administrateur Azure DevOps (C)    | Facturation, 8 jobs parallèles, Azure Repos par binôme, identités et contrôles posés par script            | 8 exécutions simultanées démarrées en moins de 5 min | Managed DevOps Pools ; à défaut, lab I3 en démonstration              |
| G5    | J-14       | Commanditaire (C)                               | Résidence des données, rétention, exclusion de contenu, journal d'audit                                    | Accord écrit                                         | Pas d'atelier avec Copilot                                            |
| G6    | J-14       | Administrateur Fabric (C) et animation données  | Capacité Fabric, Private Link du locataire, bursting désactivé, principaux de service                      | Sessions simultanées sans erreur 430                 | Capacité supérieure ou binômes regroupés                              |
| G7    | J-14       | Administrateur Azure (C) et animation           | Workspace Azure ML, rôles, quota serverless, environnement, exécution de secours                           | Job témoin à l'état Completed                        | Exécution préparée examinée ; objectif marqué non validé              |
| G8    | J-7        | Administrateur réseau et postes (C)             | Registres Terraform et HashiCorp, PyPI, Azure DevOps, Azure, Copilot ; droits d'installation et extensions | Lab I1 réussi par une identité participante          | Postes de secours ou environnement hébergé validé par la sécurité     |
| G9    | J-14       | Commanditaire (C)                               | Périmètre : exclusions remplacées par le socle ADLS, Key Vault, Log Analytics et la démonstration          | Accord écrit                                         | Exclusions maintenues et justifiées en ouverture                      |
| G10   | J-14       | Responsable de la protection des renseignements | Catalogue de motifs fictifs                                                                                | Validation écrite                                    | Fuites limitées aux noms préfixés « Fictif »                          |
| G11   | J-7 et J-1 | Animation                                       | Répétition chronométrée avec au moins 3 binômes simultanés, puis mini-rejeu et expiration des jetons       | Chaque lab tient dans son créneau                    | Extensions retirées, points de contrôle activés                       |

Les points G6, G7 et G10 portent surtout sur l'atelier données. Ils figurent ici parce que la démonstration de 15:00 et la planification commune en dépendent.

## Gel des versions à J-14

L'animation fige et publie dans un fichier de versions les éléments suivants : VS Code, extension GitHub Copilot, Azure CLI, Terraform 1.17.3, fournisseurs AzureRM et AzAPI, versions des modules AVM, Checkov et serveur MCP Terraform v1.4.1. Aucune mise à jour n'est appliquée après le gel sans nouvelle répétition.

## Politiques Copilot à capturer

L'administrateur Copilot capture la valeur de chaque politique, sous forme assainie, pour l'organisation GitHub utilisée pendant l'atelier. Une politique d'entreprise prime sur celle de l'organisation : vérifiez qu'aucune politique d'entreprise ne la contredit.

* Copilot Chat in the IDE
* Copilot Agent Mode in IDE Chat
* Editor preview features
* MCP servers in Copilot
* Onglet Models : modèles autorisés et modèle par défaut
* Opt in to preview features

Le budget de crédits IA par participant et le modèle par défaut sont configurés avant J-14. Aucune activité ne dépend d'un modèle non autorisé.

## Ouverture de la journée

Pendant les 20 premières minutes, l'animation vérifie la connexion Copilot de chaque binôme. Un binôme sans connexion travaille sur un poste de l'animation et son objectif « génération par Copilot » est noté selon le résultat réel.
