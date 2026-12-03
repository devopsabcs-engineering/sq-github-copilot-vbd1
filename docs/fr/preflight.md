---
title: Préparation des participants
description: Prérequis, outils, autoévaluation, prélecture et liste de vérification du poste avant l'atelier infrastructure
ms.date: 2026-12-03
ms.topic: how-to
keywords:
  - préparation
  - prérequis
  - poste de travail
estimated_reading_time: 6
---

## Connaissances attendues

* Commandes Git courantes : cloner, créer une branche, valider, pousser, ouvrir une demande de tirage
* Notions Azure : abonnement, groupe de ressources, contrôle d'accès basé sur les rôles
* Lecture et écriture de YAML

Terraform, les Azure Verified Modules et Azure DevOps Pipelines sont présentés pendant la journée. Vous n'avez pas à les maîtriser, mais la prélecture vous fera gagner du temps.

## Outils à installer

Les versions exactes de VS Code, des extensions et de Checkov sont gelées par l'animation à J-14 et communiquées avec la convocation. Installez uniquement les versions annoncées.

| Outil                    | Version                    | Usage pendant l'atelier                         |
|--------------------------|----------------------------|-------------------------------------------------|
| Git                      | Version courante approuvée | Branches, validations et demandes de tirage     |
| VS Code                  | Gelée à J-14               | Éditeur et clavardage Copilot                   |
| Extension GitHub Copilot | Gelée à J-14               | Agents, skills, fichiers d'invite et outils MCP |
| Azure CLI                | Gelée à J-14               | Connexion et vérification des ressources        |
| Terraform                | 1.17.3                     | Format, validation et plan locaux               |
| Checkov                  | Gelée à J-14               | Analyse de sécurité de l'IaC                    |
| Serveur MCP Terraform    | v1.4.1                     | Consultation du registre Terraform par Copilot  |

Le binaire du serveur MCP Terraform est fourni par l'animation avec son empreinte SHA-256. Vérifiez l'empreinte avant toute utilisation.

!!! warning "Aucune application locale"

    Vous n'exécutez jamais `terraform apply` ni `terraform destroy` depuis votre poste. Seul le pipeline applique un plan sauvegardé, revu et approuvé.

## Autoévaluation à J-10

Répondez au formulaire transmis par l'animation. Pour chaque énoncé, indiquez « à l'aise », « notions » ou « jamais pratiqué ».

1. Je crée une branche, je valide un changement et j'ouvre une demande de tirage.
2. J'explique la différence entre un abonnement et un groupe de ressources Azure.
3. Je lis un fichier YAML et je repère une erreur d'indentation.
4. J'ai déjà exécuté `terraform plan`.
5. J'ai déjà utilisé le clavardage GitHub Copilot dans VS Code.
6. J'ai déjà créé ou modifié un pipeline Azure DevOps.

L'animation utilise les réponses pour composer des binômes équilibrés.

## Prélecture de 30 minutes

* Présentation des Azure Verified Modules et de leur politique de versions
* Cycle `init`, `plan` et `apply` de Terraform, et rôle du fichier d'état
* Structure d'un pipeline YAML Azure DevOps : étapes, travaux et environnements
* Personnalisation de Copilot : instructions de dépôt, fichiers d'invite, agents et skills

Les liens de prélecture sont transmis avec la convocation.

## Liste de vérification du poste

Effectuez ces vérifications au moins sept jours avant l'atelier (point G8). Ne copiez aucune valeur d'environnement, aucun jeton et aucun identifiant dans vos réponses à l'animation : indiquez seulement « réussi » ou le message d'erreur assaini.

1. Vérifiez les versions installées.

    ```powershell
    git --version
    terraform version
    checkov --version
    (az version -o json | ConvertFrom-Json).'azure-cli'
    ```

2. Vérifiez l'empreinte du binaire MCP Terraform et comparez-la à la valeur fournie.

    ```powershell
    Get-FileHash -Algorithm SHA256 .\terraform-mcp-server.exe
    ```

    Le fichier `.mcp.json` à la racine du dépôt déclare les serveurs MCP (clé `mcpServers`) et lit leur chemin dans deux variables d'environnement utilisateur : `TERRAFORM_MCP_SERVER_PATH` et `AZURE_MCP_SERVER_PATH`. Définissez-les avec le chemin local des binaires fournis, sans jeton ni identifiant. Ce format de configuration reste à vérifier (G3/G8) sur la version figée de VS Code.

    ```powershell
    [Environment]::SetEnvironmentVariable('TERRAFORM_MCP_SERVER_PATH', '<chemin>\terraform-mcp-server.exe', 'User')
    [Environment]::SetEnvironmentVariable('AZURE_MCP_SERVER_PATH', '<chemin>\azmcp.exe', 'User')
    ```

3. Ouvrez VS Code, connectez-vous à GitHub et envoyez une question au clavardage Copilot. Une réponse en français confirme la connexion.
4. Vérifiez que le mode agent est disponible dans le clavardage Copilot.
5. Vérifiez l'accès réseau aux services suivants depuis le réseau de l'organisation, sans erreur TLS.

    ```powershell
    $endpoints = 'registry.terraform.io', 'releases.hashicorp.com', 'pypi.org', 'dev.azure.com', 'management.azure.com'
    $endpoints | ForEach-Object { Test-NetConnection -ComputerName $_ -Port 443 -InformationLevel Quiet }
    ```

6. Connectez-vous à Azure DevOps dans un navigateur et ouvrez le projet de formation indiqué par l'animation.

!!! note "À valider en répétition"

    Ces commandes sont à valider en répétition (G11) sur un poste type de l'organisation.

Si une vérification échoue, signalez-la à l'animation avant J-7. Un poste de secours ou un environnement hébergé validé par la sécurité peut être prévu.
