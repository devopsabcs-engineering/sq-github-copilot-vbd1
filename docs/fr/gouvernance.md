---
title: Gouvernance, résidence des données et IA responsable
description: Politiques Copilot, budget, résidence des données, sensibilisation à la Loi 25 sans avis juridique et principes d'IA responsable appliqués pendant l'atelier
ms.date: 2026-12-03
ms.topic: concept
keywords:
  - gouvernance
  - résidence des données
  - IA responsable
estimated_reading_time: 6
---

## Données utilisées

L'atelier infrastructure ne manipule aucune donnée métier. Les seules valeurs saisies sont des noms de ressources, des balises et des paramètres générés pour la formation. Aucun renseignement personnel, aucune donnée de patient et aucun export de production n'entre dans un dépôt, une invite ou un artefact de pipeline.

## Résidence des données

GitHub Copilot offre la résidence des données uniquement aux États-Unis et dans l'Union européenne ; aucune région canadienne n'est proposée. Les invites, le code et les réponses de Copilot transitent donc hors du Canada.

Pendant l'atelier, ce traitement porte exclusivement sur du code et des données synthétiques, sans aucun renseignement personnel. Les ressources Azure de formation sont créées dans la région Canada Central, avec Canada East comme repli, après vérification de la disponibilité par l'administrateur.

## Sensibilisation à la Loi 25

La Loi 25 du Québec encadre la protection des renseignements personnels. L'atelier présente les réflexes qui en découlent pour l'usage d'un assistant de code : ne jamais saisir de renseignement personnel dans une invite, travailler avec des données générées et documenter les flux qui sortent du Canada.

!!! warning "Aucun avis juridique"

    Cette section sensibilise aux enjeux ; elle ne constitue pas un avis juridique. Le message de résidence et de sensibilisation est validé par écrit par le commanditaire avant l'atelier (point G5).

## Politiques Copilot

L'administrateur Copilot de l'organisation configure et capture sous forme assainie les politiques nommées dans la page [Points go/no-go](animation/go-no-go.md). Un plafond de crédits IA par participant et un modèle par défaut sont imposés ; aucune activité ne dépend d'un modèle non autorisé.

Les postes respectent aussi la politique VS Code sur les harnesses d'agent, la liste des extensions autorisées et la configuration du proxy compatible avec les registres et les serveurs MCP.

## Points à confirmer avant J-14

Les éléments suivants sont lus dans la documentation officielle à jour, cités, puis confirmés par écrit avant J-14 (point G5). Ils sont non vérifiés à la date de rédaction de ces supports.

* Rétention des invites et des suggestions pour Copilot Business ou Enterprise : à confirmer avant J-14 (G5)
* Engagement de non-entraînement des modèles sur le code et les invites : à confirmer avant J-14 (G5)
* Exclusion de contenu et son effet en mode agent : à confirmer avant J-14 (G5)
* Accès au journal d'audit Copilot de l'organisation : à confirmer avant J-14 (G5)

## IA responsable

* Copilot propose, une personne décide : chaque changement passe par une demande de tirage, des contrôles automatisés et une approbation humaine.
* Les versions de modules et de fournisseurs sont citées à partir d'une source vérifiable, jamais devinées.
* Les agents de revue fonctionnent en lecture seule et n'appliquent aucun changement.
* Un objectif atteint par un point de contrôle ou une démonstration est déclaré « non validé ».
* Les plans Terraform, fichiers d'état, jetons et journaux d'authentification ne sont jamais collés dans une invite ni publiés.
* Copilot peut se tromper avec assurance : relisez chaque proposition, exécutez les contrôles et conservez des preuves assainies.
