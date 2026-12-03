---
title: Quiz pré et post
description: Huit questions à choix multiples sur la personnalisation de Copilot, AVM, le cycle plan et apply et la fédération d'identité
ms.date: 2026-12-03
ms.topic: reference
keywords:
  - quiz
  - évaluation
estimated_reading_time: 8
---

## Consignes

Répondez au même quiz avant l'atelier (avec la prélecture) puis à la fin de la journée. Une seule réponse est correcte par question. La progression entre les deux passages sert d'indicateur pour l'animation ; elle n'évalue pas les personnes.

## Questions

### Question 1 : consignes de dépôt

Où placer les consignes qui s'appliquent à toute demande faite à Copilot dans un dépôt ?

1. Dans un commentaire en tête de chaque fichier
2. Dans le fichier `.github/copilot-instructions.md`
3. Dans le fichier `README.md`
4. Dans les paramètres utilisateur de VS Code

### Question 2 : agent et fichier d'invite

Qu'est-ce qui distingue un agent personnalisé (`.agent.md`) d'un fichier d'invite (`.prompt.md`) ?

1. L'agent s'exécute dans le pipeline, le fichier d'invite dans VS Code
2. Aucune différence : les deux formats sont interchangeables
3. L'agent définit un rôle, ses consignes et ses outils autorisés ; le fichier d'invite décrit une tâche réutilisable lancée à la demande
4. Le fichier d'invite peut appliquer un plan Terraform, pas l'agent

### Question 3 : skill

Qu'est-ce qu'une skill pour Copilot ?

1. Un dossier contenant un fichier `SKILL.md` et des ressources, chargé lorsque la tâche correspond à sa description
2. Un serveur qui expose des outils par le protocole MCP
3. Un modèle de langage spécialisé en Terraform
4. Une extension VS Code installée depuis la place de marché

### Question 4 : serveur MCP Terraform

À quoi sert le serveur MCP Terraform pendant l'atelier ?

1. Appliquer le plan à la place du pipeline
2. Stocker le fichier d'état Terraform
3. Remplacer l'approbation du binôme pair
4. Consulter le registre Terraform pour citer les versions et les entrées des modules au lieu de les deviner

### Question 5 : télémétrie AVM

Pourquoi chaque module AVM de l'atelier déclare-t-il `enable_telemetry = false` ?

1. La valeur par défaut exige des droits à l'échelle de l'abonnement et fait échouer l'application avec des droits limités au groupe de ressources
2. La télémétrie ralentit `terraform validate`
3. Terraform 1.17.3 refuse les modules qui envoient de la télémétrie
4. La télémétrie expose les secrets du Key Vault

### Question 6 : plan et apply

Dans le pipeline, que doit appliquer l'étape Apply ?

1. Un nouveau plan calculé juste avant l'application
2. Le plan sauvegardé par l'étape Plan, revu et approuvé
3. Le code de la branche principale avec `-auto-approve`
4. Le plan produit sur le poste du participant

### Question 7 : fédération d'identité

Comment le pipeline s'authentifie-t-il auprès d'Azure avec la fédération d'identité de charge de travail ?

1. Avec un secret client stocké dans une variable du pipeline
2. Avec la clé d'accès du compte de stockage
3. Avec un jeton OIDC émis par Azure DevOps, échangé contre un jeton Entra ID de courte durée, sans secret stocké
4. Avec le compte personnel de l'animateur

### Question 8 : approbation croisée

Qui approuve l'application du plan d'un binôme ?

1. L'auteur de la demande de tirage
2. L'agent `iac-review`
3. Personne : l'application est automatique après Validate
4. Le binôme pair ou le groupe des animateurs, jamais l'auteur
