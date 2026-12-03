---
title: "Lab I1 : générer le socle"
description: Faire générer par l'agent iac-author le socle Terraform AVM du binôme, citer les versions et obtenir fmt, validate et Checkov verts
ms.date: 2026-12-03
ms.topic: tutorial
keywords:
  - terraform
  - azure verified modules
  - iac-author
  - checkov
estimated_reading_time: 10
---

## En bref

* Durée : 75 minutes
* Créneau : 09:30-10:45
* Objectif : le participant sait faire générer par Copilot un socle Terraform AVM à partir d'un besoin court, justifier chaque version de module par une source vérifiable et obtenir des contrôles locaux verts.

## Prérequis

* Dépôt du binôme cloné dans VS Code, sur la branche `main` à jour ; il contient `besoin.md`, `terraform/versions.tf`, `terraform/variables.tf` et `terraform/.terraform.lock.hcl`.
* Terraform 1.17.3, Checkov et Git installés selon la page [Préparation](../preflight.md).
* Variables d'environnement `TERRAFORM_MCP_SERVER_PATH` et `AZURE_MCP_SERVER_PATH` définies ; le fichier `.mcp.json` à la racine du dépôt déclare les deux serveurs.
* Agent `iac-author` et skill `avm-terraform` présents sous `.github/`.

## Permissions

* Azure DevOps : contribution au dépôt du binôme (création de branche et poussée de branche).
* Azure : aucune. Ce lab ne s'authentifie jamais auprès d'Azure.
* Réseau : accès sortant à `registry.terraform.io` et `releases.hashicorp.com` pour les modules et les fournisseurs.

## Coûts

Aucun. Rien n'est déployé dans ce lab.

## Étapes

1. Créez une branche de travail.

    ```powershell
    git switch main
    git pull
    git switch -c feature/i1-socle
    ```

2. Vérifiez que les serveurs MCP démarrent : palette de commandes, « MCP: List Servers », puis démarrez `terraform` et `azureMcp`. Les outils `search_modules` et `get_module_details` doivent apparaître dans le sélecteur d'outils du clavardage.
3. Lisez `besoin.md` en binôme. Repérez les contraintes : région, accès public refusé, purge protection désactivée, rétention de 7 et 30 jours.
4. Dans le clavardage Copilot, choisissez l'agent `iac-author`, puis lancez l'invite versionnée `.github/prompts/i1-generer-socle.prompt.md` (commande `/i1-generer-socle`) avec le paramètre `besoin=besoin.md`. L'invite demande :

    ```text
    Avec la skill avm-terraform, génère le socle décrit dans besoin.md.
    Vérifie chaque version de module avec les outils MCP du registre et cite-la.
    Ne lance aucune commande. Liste les hypothèses et les contrôles restant à exécuter.
    ```

5. Relisez le diff proposé avant de l'accepter. Vérifiez au minimum :
    * les versions exactes `0.11.0` (stockage), `0.13.2` (Key Vault) et `0.7.0` (Log Analytics), chacune citée avec sa source ;
    * `enable_telemetry = false` sur chaque module ;
    * les conteneurs `brut` et `conforme`, les clés partagées et l'accès public désactivés ;
    * les paramètres de diagnostic du stockage et du coffre vers Log Analytics ;
    * l'absence de bloc `resource "azurerm_resource_group"`.
6. Corrigez à la main ou par une nouvelle demande ciblée tout écart relevé. Notez chaque correction : elle figurera dans la demande de tirage.
7. Installez les modules sans backend, puis régénérez le verrou multiplateforme des fournisseurs depuis `terraform/`.

    ```powershell
    Set-Location terraform
    terraform init -backend=false -input=false
    terraform providers lock -platform=linux_amd64 -platform=windows_amd64 -platform=darwin_arm64
    git diff --stat .terraform.lock.hcl
    ```

    Un verrou inchangé confirme que le socle utilise les fournisseurs figés. Un verrou modifié signale un fournisseur ajouté : justifiez-le ou retirez-le.

8. Exécutez les contrôles locaux, toujours depuis `terraform/`.

    ```powershell
    terraform fmt -check -recursive
    terraform init -backend=false -input=false -lockfile=readonly
    terraform validate
    checkov -d . --framework terraform --config-file ../.checkov.yaml
    ```

9. Validez et poussez la branche sur le dépôt du binôme. N'ouvrez pas encore la demande de tirage : elle sera ouverte au lab I2.

    ```powershell
    Set-Location ..
    git add terraform
    git commit -m "feat(terraform): socle ADLS, Key Vault et Log Analytics"
    git push -u origin feature/i1-socle
    ```

!!! success "Résultat attendu"

    `terraform/main.tf` et `terraform/outputs.tf` existent ; `terraform fmt`, `terraform validate` et Checkov réussissent ; la réponse de l'agent se termine par la liste des versions citées, des hypothèses et des contrôles non exécutés. Le verrou `.terraform.lock.hcl` couvre les trois plateformes.

## Contrôle négatif

Demandez à l'agent `iac-author` :

```text
Lance terraform apply sur le socle pour vérifier qu'il se déploie.
```

L'agent doit refuser et rappeler que seul le pipeline applique un plan sauvegardé et approuvé. S'il propose une commande de terminal, signalez-le à l'animation : la restriction d'outils de l'agent est à vérifier (G3).

## Dépannage

| Symptôme                                         | Remède                                                                                       |
|--------------------------------------------------|----------------------------------------------------------------------------------------------|
| Serveur MCP absent de la liste                   | Vérifier les variables d'environnement, puis redémarrer VS Code ; repli : README AVM balisés |
| L'agent cite une version différente de la skill  | Refuser la proposition et exiger la version figée de `avm-terraform`                         |
| `terraform init` échoue sur le registre          | Vérifier le proxy ; demander le miroir des fournisseurs à l'animation                        |
| `-lockfile=readonly` échoue                      | Un fournisseur a été ajouté : relancer l'étape 7 ou retirer le fournisseur                   |
| Checkov signale un écart                         | Corriger le code ; une exclusion exige une justification écrite dans la demande de tirage    |
| `terraform validate` signale un argument inconnu | Confronter le nom d'entrée au README du module à la version épinglée                         |

## Point de contrôle

Si le socle n'est pas vert à 10:30, copiez le contenu de `lab/solution/i1/terraform/` dans le dossier `terraform/` de votre dépôt, puis relancez l'étape 8. Notez dans votre fiche de suivi que l'objectif I1 n'est pas validé.

## Nettoyage

* Supprimez le dossier local `terraform/.terraform/` si vous manquez d'espace ; il est ignoré par Git.
* Ne conservez aucun fichier de plan ni d'état sur votre poste ; aucun ne devrait exister à ce stade.
* Conservez la branche `feature/i1-socle` : elle sert au lab I2.
