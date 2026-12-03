---
title: Contingence
description: Matrice de panne de l'atelier infrastructure et préparation d'un miroir de fournisseurs Terraform et de paquets Python préchargés
ms.date: 2026-12-03
ms.topic: how-to
keywords:
  - contingence
  - plan B
  - miroir
estimated_reading_time: 5
---

## Matrice de panne

Une réponse de contingence permet de poursuivre la journée. Elle ne valide pas l'objectif touché : l'animation note l'objectif « non validé » dans le suivi des preuves.

| Panne                                  | Réponse                                                                         | Objectif touché                    |
|----------------------------------------|---------------------------------------------------------------------------------|------------------------------------|
| Copilot indisponible ou modèle bloqué  | Code généré de référence et démonstration enregistrée                           | Génération par Copilot non validée |
| Registre Terraform ou HashiCorp bloqué | Miroir de fournisseurs préchargé et binaire Terraform fourni avec son empreinte | Aucun si le miroir fonctionne      |
| PyPI bloqué                            | Miroir approuvé ou paquets préchargés                                           | Aucun si les paquets s'installent  |
| Serveur MCP bloqué                     | README des modules AVM balisés à la version retenue                             | Consultation MCP non validée       |
| File d'attente des jobs Azure DevOps   | Managed DevOps Pools, sinon lab I3 en démonstration par l'animation             | Application par binôme non validée |
| Fabric indisponible en démonstration   | Démonstration enregistrée                                                       | Aucun : démonstration seulement    |
| Portail Azure indisponible             | Vérification des ressources par Azure CLI                                       | Aucun                              |

## Démonstrations enregistrées

L'animation enregistre avant J-1 chaque démonstration de la journée : génération du stockage par `iac-author`, démonstration Fabric F2 et Azure ML, refus d'apply par `iac-review`. Les enregistrements ne montrent aucun identifiant d'environnement, aucun jeton et aucun nom réel.

## Miroir de fournisseurs Terraform

Préparez le miroir sur un poste qui a accès au registre, à partir du code de référence qui fige les versions des fournisseurs.

1. Placez-vous dans le dossier du code de référence et produisez le miroir pour les plateformes utilisées.

    ```powershell
    terraform providers mirror -platform=windows_amd64 -platform=linux_amd64 .\provider-mirror
    ```

2. Copiez le dossier `provider-mirror` sur un partage approuvé par l'organisation ou dans le conteneur de développement.
3. Sur le poste participant, créez un fichier de configuration CLI qui pointe vers le miroir.

    ```hcl
    provider_installation {
      filesystem_mirror {
        path    = "C:/formation/provider-mirror"
        include = ["registry.terraform.io/*/*"]
      }
    }
    ```

4. Déclarez ce fichier pour la session, puis initialisez sans mise à niveau.

    ```powershell
    $env:TF_CLI_CONFIG_FILE = 'C:\formation\terraform-mirror.tfrc'
    terraform init
    ```

Le fichier de verrouillage versionné garantit que le miroir sert exactement les versions attendues. N'utilisez jamais `terraform init -upgrade`.

## Paquets Python préchargés

Checkov et les autres outils Python s'installent depuis un dossier local si PyPI est bloqué.

1. Sur un poste connecté, téléchargez Checkov à la version gelée et les dépendances du site. Remplacez `<version-gelee>` par la version publiée à J-14.

    ```powershell
    python -m pip download "checkov==<version-gelee>" -r requirements.txt -d .\wheelhouse
    ```

2. Copiez le dossier `wheelhouse` sur le partage approuvé.
3. Sur le poste participant, installez sans accès à l'index.

    ```powershell
    python -m pip install --no-index --find-links .\wheelhouse "checkov==<version-gelee>" -r requirements.txt
    ```

!!! note "À valider en répétition"

    Le miroir de fournisseurs et l'installation hors ligne sont à valider en répétition (G11) depuis le réseau de l'organisation de santé.
