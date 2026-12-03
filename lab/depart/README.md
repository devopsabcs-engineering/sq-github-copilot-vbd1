# Code de départ de l'atelier 1

Ce dépôt est le point de départ de votre binôme. Il contient le besoin, les versions figées, les variables et un pipeline minimal de validation. Le code du socle reste à générer avec l'agent `iac-author` pendant le lab I1.

## Contenu

| Chemin                           | Rôle                                                                                              |
|----------------------------------|---------------------------------------------------------------------------------------------------|
| `besoin.md`                      | Besoin court à transmettre à l'agent `iac-author`                                                 |
| `terraform/versions.tf`          | Terraform 1.17.3, fournisseurs figés, backend `azurerm` partiel                                   |
| `terraform/variables.tf`         | Groupe précréé, région limitée à Canada Central ou Canada East, identifiant du binôme, étiquettes |
| `terraform/.terraform.lock.hcl`  | Verrou multiplateforme (Linux, Windows, macOS ARM) couvrant les fournisseurs des modules du socle |
| `pipelines/infra.yml`            | Pipeline minimal : validation seulement, remplacé en I2                                           |
| `pipelines/variables/binome.yml` | Noms propres à votre binôme, écrits par l'organisateur ; aucun secret                             |
| `.checkov.yaml`                  | Configuration Checkov, une seule exclusion justifiée (`CKV_TF_1`, modules du registre épinglés)   |

## Démarrer

1. Cloner le dépôt de votre binôme dans VS Code.
2. Vérifier les outils : `terraform version` doit afficher 1.17.3 ; `checkov --version` doit répondre.
3. Lire `besoin.md`, puis lancer l'invite `.github/prompts/i1-generer-socle.prompt.md` avec l'agent `iac-author`.
4. Après la génération, valider localement depuis `terraform/` :

   ```shell
   terraform fmt -check -recursive
   terraform init -backend=false -input=false -lockfile=readonly
   terraform validate
   checkov -d . --framework terraform --config-file ../.checkov.yaml
   ```

5. Si vous ajoutez un module ou un fournisseur, régénérer le verrou multiplateforme, puis relancer la validation :

   ```shell
   terraform providers lock -platform=linux_amd64 -platform=windows_amd64 -platform=darwin_arm64
   ```

## Règles du jour

* Ne jamais lancer `terraform apply` ni `terraform destroy` depuis votre poste : le pipeline applique uniquement le plan revu et approuvé.
* Ne jamais utiliser `terraform init -upgrade`, une version « latest » ni une branche principale de module.
* Ne jamais coller un plan, un état, un jeton ou une donnée réelle dans Copilot.
* Garder `enable_telemetry = false` sur chaque module AVM.
