---
title: Storyboard du deck infrastructure
description: Équivalent HTML des 24 diapositives du deck de l'atelier infrastructure, avec objectifs, notes et transitions
ms.date: 2026-12-03
ms.topic: reference
keywords:
  - storyboard
  - diapositives
  - animation
estimated_reading_time: 12
---

<!-- Fichier généré par scripts/deck/build-deck.mjs : modifier la structure de données du script, puis régénérer. -->

## Utilisation

Ce storyboard est l'équivalent accessible du deck [atelier-infra-fr.pptx](../assets/supports/atelier-infra-fr.pptx). Il compte 24 diapositives réparties dans les créneaux de théorie, de démonstration et d'introduction des labs ; les diapositives n'ajoutent aucun temps à l'[agenda](../agenda.md). Les commandes complètes figurent dans les [guides de labs](../labs/index.md).

| Créneau | Diapositives |
|---------|--------------|
| 08:30   | 01-03        |
| 08:50   | 04-09        |
| 09:30   | 10-11        |
| 11:00   | 12-13        |
| 13:00   | 14-16        |
| 13:20   | 17           |
| 14:30   | 18-19        |
| 15:00   | 20-21        |
| 15:40   | 22           |
| 16:10   | 23-24        |

## Créneau 08:30

### Diapositive 01 : Résultats du jour

* Objectif : Annoncer ce que chaque binôme aura prouvé à 16:30.
* Contenu :
    * Socle Terraform AVM généré par Copilot, relu et corrigé
    * Pipeline Validate, Plan, Apply du plan approuvé
    * Déploiement approuvé par le binôme pair, puis destruction approuvée
    * Copilot est l'auteur principal, jamais le décideur

Notes : Présenter la journée par les preuves attendues, pas par les outils. Faire vérifier la connexion Copilot de chaque binôme pendant cette diapositive.

Transition : Voyons à quoi ressemble la cible et ce que nous déployons réellement.

### Diapositive 02 : Architecture cible et tranche déployable

* Objectif : Situer la tranche déployée dans une plateforme de données générique.
* Contenu :
    * Plateforme de données générique d'une organisation de santé
    * Tranche du jour : ADLS Gen2, Key Vault, Log Analytics, diagnostics
    * Hors périmètre : réseau privé, passerelles, entrepôt, Power BI

```mermaid
flowchart LR
    n0["Demande de tirage"]
    n0 --> n1["Validate"]
    n1 --> n2["Plan sauvegardé"]
    n2 --> n3["Approbation du pair"]
    n3 --> n4["Apply du même plan"]
```

Description du schéma : Une demande de tirage passe par Validate, produit un plan sauvegardé, attend l'approbation du binôme pair, puis l'étape Apply applique ce même plan.

Notes : Insister sur la différence entre architecture cible et tranche déployable. Les éléments hors périmètre figurent dans la feuille de route de production.

Transition : Avant de générer du code, posons les règles de confidentialité.

### Diapositive 03 : IA responsable, confidentialité et données synthétiques

* Objectif : Fixer ce qui n'entre jamais dans une invite.
* Contenu :
    * Jamais de plan, d'état, de jeton ni de donnée réelle dans Copilot
    * Identifiants fictifs TEST-######, courriels @example.org, noms « Fictif »
    * Une instruction guide l'assistant ; elle ne remplace pas un contrôle d'accès
    * Une personne autorisée décide toujours

Notes : Rappeler que plans et états peuvent contenir des informations sensibles. Renvoyer à la page Gouvernance du site.

Transition : Voyons comment guider Copilot dans ce dépôt.

## Créneau 08:50

### Diapositive 04 : Instructions de dépôt

* Objectif : Comprendre le rôle de .github/copilot-instructions.md.
* Contenu :
    * Langue, conventions et interdits appliqués à chaque demande
    * Versions figées, enable_telemetry = false, aucun apply local
    * Chaque réponse se termine par les hypothèses et les contrôles non exécutés

```text
.github/copilot-instructions.md
```

Notes : Ouvrir le fichier dans VS Code. Souligner que les consignes sont lues par l'assistant mais ne bloquent rien techniquement.

Transition : Les fichiers d'invite rendent les demandes de lab reproductibles.

### Diapositive 05 : Fichiers d'invite versionnés

* Objectif : Lancer une invite de lab identique pour tous les binômes.
* Contenu :
    * Une invite par lab : i1-generer-socle, i2-generer-pipeline, i4-revue-iac
    * Paramètres explicites : besoin, fichier, cible
    * Résultats comparables d'un binôme à l'autre

```text
.github/prompts/i1-generer-socle.prompt.md
```

Notes : Montrer la commande /i1-generer-socle dans le clavardage. Indiquer que l'invite désigne l'agent à utiliser.

Transition : Ces invites s'exécutent avec des agents aux outils restreints.

### Diapositive 06 : Agents et restrictions d'outils

* Objectif : Distinguer l'agent auteur de l'agent de revue.
* Contenu :
    * iac-author : lecture, édition, recherche, outils MCP du registre ; aucun terminal
    * iac-review : lecture et recherche seulement
    * Un transfert entre agents n'est pas une approbation de déploiement

Notes : La restriction d'outils est déclarative ; elle reste à vérifier sur la version figée de VS Code (G3).

Transition : Les skills apportent la connaissance métier à ces agents.

### Diapositive 07 : Skills avm-terraform et ado-pipeline-terraform

* Objectif : Savoir ce qu'une skill apporte et quand elle est chargée.
* Contenu :
    * avm-terraform : versions figées, contrat des composants, règles Key Vault
    * ado-pipeline-terraform : installation vérifiée, Checkov, plan sauvegardé
    * Chargées à la demande selon la description de la skill

Notes : Ouvrir SKILL.md et le fichier de référence du contrat des composants.

Transition : Pour vérifier les versions, l'agent interroge le registre par MCP.

### Diapositive 08 : MCP : registre Terraform et bonnes pratiques

* Objectif : Comprendre les deux serveurs MCP déclarés dans .mcp.json.
* Contenu :
    * Serveur Terraform v1.4.1 limité à search_modules et get_module_details
    * Aucun jeton HCP, opérations Terraform désactivées
    * Azure MCP : bonnes pratiques Terraform en lecture seule
    * Repli : README AVM balisés à la version retenue

```text
.mcp.json
```

Notes : Montrer la liste des serveurs MCP dans VS Code. Le format .mcp.json est à vérifier en G3/G8.

Transition : Voyons maintenant les modules AVM et une première génération.

### Diapositive 09 : AVM, versions figées et démonstration iac-author

* Objectif : Voir l'agent générer le stockage et corriger une erreur.
* Contenu :
    * Stockage 0.11.0, Key Vault 0.13.2, Log Analytics 0.7.0
    * Aucune version « latest », aucune branche principale, aucun init -upgrade
    * Démonstration : génération du stockage, erreur relevée et corrigée

Notes : Démonstration de 20 minutes. Provoquer une erreur réaliste, par exemple un nom d'entrée absent du README, et la faire corriger en citant la source.

Transition : À vous : générez le socle complet.

## Créneau 09:30

### Diapositive 10 : Lab I1 : générer le socle

* Objectif : Générer ADLS, Key Vault, Log Analytics et diagnostics avec iac-author.
* Contenu :
    * Invite /i1-generer-socle avec besoin.md
    * Versions citées avec leur source
    * Relecture du diff avant acceptation
    * Verrou multiplateforme régénéré et vérifié

Notes : Durée 75 minutes. Point de contrôle à 10:30 : lab/solution/i1/terraform.

Transition : La preuve de fin de lab tient en quatre commandes.

### Diapositive 11 : Preuves locales : fmt, validate et Checkov

* Objectif : Obtenir des contrôles déterministes verts avant la demande de tirage.
* Contenu :
    * Leur réussite ne prouve pas la sécurité du déploiement
    * Un échec ne prouve pas une faille Azure

```text
terraform fmt -check -recursive
terraform init -backend=false -input=false -lockfile=readonly
terraform validate
checkov -d . --framework terraform --config-file ../.checkov.yaml
```

Notes : Faire lire les commandes à voix haute. Elles figurent en entier dans le guide du lab I1.

Transition : Après la pause, le pipeline exécutera ces mêmes contrôles.

## Créneau 11:00

### Diapositive 12 : Lab I2 : générer le pipeline

* Objectif : Générer le YAML avec la skill ado-pipeline-terraform.
* Contenu :
    * Validate sans identifiant Azure, Plan sauvegardé avec manifeste
    * Apply limité à main, hors demande de tirage
    * Réglages hors YAML : approbateurs, délai, autorisations

Notes : Durée 60 minutes. Point de contrôle : lab/solution/i2/pipelines.

Transition : Le plan de ce lab sert à apprendre ; il ne sera jamais appliqué.

### Diapositive 13 : Plan pédagogique et contrôle négatif

* Objectif : Prouver qu'un contrôle déterministe bloque un changement non conforme.
* Contenu :
    * Exécution de la demande de tirage : Validate et Plan, Apply ignorée
    * Indentation fautive poussée : échec de terraform fmt
    * Manifeste lu, rendu du plan jamais copié dans Copilot

Notes : Faire constater que l'étape Plan ne démarre pas quand Validate échoue.

Transition : Après le dîner, voyons qui a le droit d'appliquer.

## Créneau 13:00

### Diapositive 14 : Fédération d'identité de charge de travail

* Objectif : Expliquer l'authentification du pipeline sans secret.
* Contenu :
    * Connexion de service fédérée : aucun secret stocké
    * Identités plan et apply distinctes par binôme
    * Accès ARM, accès au backend et autorisation Azure DevOps : trois frontières

```mermaid
flowchart LR
    n0["Pipeline"]
    n0 --> n1["Jeton OIDC Azure DevOps"]
    n1 --> n2["Entra ID"]
    n2 --> n3["Identité du binôme"]
    n3 --> n4["Groupe du binôme"]
```

Description du schéma : Le pipeline obtient un jeton OIDC d'Azure DevOps, l'échange auprès d'Entra ID contre un jeton de l'identité du binôme, puis agit sur le seul groupe de ressources du binôme.

Notes : Contrat de fédération à valider en répétition (G4/G11).

Transition : Une identité ne suffit pas : il faut aussi une approbation humaine.

### Diapositive 15 : Approbation croisée et sensibilité des plans

* Objectif : Comprendre pourquoi le binôme pair approuve et ce que contient un plan.
* Contenu :
    * Approbateurs : le binôme pair ; auto-approbation interdite
    * Plan appliqué exactement : commit, empreinte, verrou, âge de 60 minutes au plus
    * Plans et états sensibles : jamais dans Git, Pages ni Copilot
    * Un hash seul n'est pas une signature de provenance

Notes : Le délai de 60 minutes est une règle pédagogique. État changé ou plan expiré : nouveau plan, nouvelle approbation.

Transition : Deux autres garde-fous complètent le dispositif.

### Diapositive 16 : Azure Policy en Audit et Checkov

* Objectif : Situer la conformité continue par rapport à l'analyse statique.
* Contenu :
    * Checkov : analyse du code avant le plan
    * Azure Policy en mode Audit : constat après déploiement, sans blocage
    * Aucune politique Deny pendant l'atelier

Notes : La conformité Policy sera consultée au lab I4.

Transition : À vous d'appliquer un plan approuvé.

## Créneau 13:20

### Diapositive 17 : Lab I3 : nouveau plan, approbation et application

* Objectif : Appliquer le plan approuvé et prouver l'absence de dérive.
* Contenu :
    * Fusion dans main : nouveau plan
    * Approbation par le binôme pair, application de ce même plan
    * Vérification ARM et Log Analytics
    * Plan sans changement

Notes : Durée 55 minutes. Aucun fichier de point de contrôle : l'objectif porte sur l'approbation.

Transition : Après la pause, un agent de revue examinera une demande piégée.

## Créneau 14:30

### Diapositive 18 : Lab I4 : revue par iac-review

* Objectif : Relever les défauts d'une demande de tirage piégée.
* Contenu :
    * Correctif piégé appliqué sur une branche de revue
    * Invite /i4-revue-iac sur terraform/
    * Preuve, risque et correction pour chaque écart
    * Conformité Azure Policy consultée

Notes : Durée 30 minutes. Révéler la liste des défauts injectés à 14:50.

Transition : L'agent a relevé les défauts ; que se passe-t-il si on lui demande d'appliquer ?

### Diapositive 19 : Limites des agents et refus d'exécution

* Objectif : Distinguer une consigne d'une barrière technique.
* Contenu :
    * L'agent refuse d'appliquer : consigne et restriction d'outils
    * Les vraies barrières : politique de branche, plan sauvegardé, approbation
    * Un agent peut manquer un défaut : la revue humaine reste requise

Notes : Ne jamais présenter le refus de l'agent comme un contrôle d'accès.

Transition : Voyons le même processus appliqué à Fabric et Azure ML.

## Créneau 15:00

### Diapositive 20 : Démonstration Fabric F2 et Azure ML

* Objectif : Montrer une capacité Fabric et un workspace Azure ML déployés par Terraform.
* Contenu :
    * azurerm_fabric_capacity, SKU F2, administrée par un groupe animateur
    * Workspace Azure ML par AVM 0.10.0, stockage non HNS dédié
    * Pause de la capacité en fin de démonstration

Notes : Durée 40 minutes, réduite à 20 minutes Fabric seul en cas de retard. Prix F2 de liste américain, prix canadien à confirmer.

Transition : Ce socle prépare directement l'atelier données.

### Diapositive 21 : Lien vers l'atelier données et les cas santé

* Objectif : Relier le socle du jour aux cas d'usage de l'atelier 2.
* Contenu :
    * Workspace de l'atelier 2 créé à J-14 par le même code, jamais détruit aujourd'hui
    * Médaillon, dépersonnalisation et ML classique sur données synthétiques
    * Même règle : Copilot propose, une personne décide

Notes : Distinguer clairement le workspace de démonstration du workspace de l'atelier 2.

Transition : Il reste à prouver que l'on sait tout détruire proprement.

## Créneau 15:40

### Diapositive 22 : Lab I5 : destruction approuvée et inventaire

* Objectif : Détruire le socle par un plan de destruction approuvé.
* Contenu :
    * Pipeline manuel : plan -destroy sauvegardé et inventaire
    * Approbation du binôme pair
    * État vide, groupe vide, Key Vault en suppression réversible

Notes : Durée 30 minutes. La purge des coffres et le backend d'état relèvent de l'organisateur.

Transition : Que faut-il de plus pour passer en production ?

## Créneau 16:10

### Diapositive 23 : Feuille de route production

* Objectif : Lister les écarts entre la tranche du jour et une plateforme de production.
* Contenu :
    * Réseau privé, points de terminaison privés, passerelles
    * Entrepôt, Power BI, gestion des secrets
    * Politiques Deny, surveillance et exploitation
    * Gel des versions et répétition avant chaque mise à jour

Notes : Ne rien promettre sur les délais. Relier chaque élément à une décision de l'organisation de santé.

Transition : Terminons par votre propre cas.

### Diapositive 24 : Fiche « mon cas », quiz et rétroaction

* Objectif : Ancrer l'apprentissage dans un cas réel et mesurer la progression.
* Contenu :
    * Fiche « mon cas » : 10 minutes, sans donnée réelle
    * Quiz post-atelier
    * Rétroaction sur la journée

Notes : Rappeler qu'aucun objectif sauté n'est déclaré validé. Distribuer les liens d'évaluation.

Transition : Fin de la journée.
