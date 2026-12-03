---
title: Glossaire
description: Vocabulaire français du Québec utilisé pendant l'atelier, avec l'équivalent anglais des termes techniques
ms.date: 2026-12-03
ms.topic: reference
keywords:
  - glossaire
  - terminologie
estimated_reading_time: 5
---

## Utilisation

Copilot répond en français du Québec dans ce dépôt. Les identifiants de code (variables, ressources, modules, étapes de pipeline) restent en anglais. L'équivalent anglais figure entre parenthèses pour faciliter la lecture de la documentation des produits.

## Termes

* Agent personnalisé (custom agent) : fichier `.agent.md` qui définit un rôle, des consignes et les outils que Copilot peut utiliser dans ce rôle.
* Application (apply) : étape qui crée, modifie ou supprime les ressources décrites par un plan Terraform.
* Approbation (approval) : contrôle d'un environnement Azure DevOps qui suspend le pipeline jusqu'à la décision d'une personne autorisée.
* Approbation croisée (cross-approval) : approbation donnée par le binôme pair ou le groupe des animateurs, jamais par l'auteur du changement.
* Bac à sable (sandbox) : abonnement ou groupe de ressources isolé, réservé à la formation.
* Binôme (pair) : équipe de deux participants qui partagent un dépôt et un groupe de ressources.
* Clavardage (chat) : conversation avec Copilot dans VS Code.
* Contrôle négatif (negative test) : vérification qui doit échouer pour prouver qu'un garde-fou fonctionne.
* Demande de tirage (pull request) : proposition de fusion d'une branche, soumise à revue et à des contrôles automatisés.
* Fédération d'identité de charge de travail (workload identity federation) : échange d'un jeton OIDC émis par Azure DevOps contre un jeton Entra ID de courte durée, sans secret stocké.
* Fichier d'état (state file) : fichier où Terraform enregistre les ressources qu'il gère ; il peut contenir des valeurs sensibles et ne se versionne jamais.
* Fichier d'invite (prompt file) : fichier `.prompt.md` qui décrit une tâche réutilisable lancée à la demande.
* Fichier de verrouillage (lock file) : fichier `.terraform.lock.hcl` qui fige les versions et les empreintes des fournisseurs.
* Fournisseur (provider) : extension Terraform qui traduit le code en appels d'API, par exemple AzureRM ou AzAPI.
* Instructions de dépôt (repository instructions) : fichier `.github/copilot-instructions.md` appliqué à toute demande Copilot dans le dépôt.
* Module vérifié Azure (Azure Verified Module, AVM) : module Terraform maintenu par Microsoft selon des règles communes de qualité et de versions.
* Plan (plan) : liste des changements que Terraform propose ; un plan sauvegardé est le seul que le pipeline applique.
* Point de contrôle (checkpoint) : état de référence qui permet de reprendre un lab ; il ne prouve pas la manipulation sautée.
* Point go/no-go (go/no-go gate) : contrôle daté dont le résultat décide de la tenue d'une activité ou de son plan B.
* Pipeline (pipeline) : suite automatisée d'étapes Azure DevOps : Validate, Plan, puis Apply.
* Serveur MCP (MCP server) : programme qui expose des outils à Copilot par le Model Context Protocol, par exemple la consultation du registre Terraform.
* Skill (skill) : dossier contenant un fichier `SKILL.md` et des ressources, que Copilot charge lorsque la tâche correspond à sa description.
* Suppression réversible (soft delete) : période pendant laquelle une ressource supprimée, comme un Key Vault, peut encore être récupérée.
* Télémétrie (telemetry) : données d'usage envoyées par un module ; désactivée dans l'atelier avec `enable_telemetry = false`.
