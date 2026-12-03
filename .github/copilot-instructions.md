# Instructions du dépôt

Ces consignes s'appliquent à toute demande faite à Copilot dans ce dépôt d'atelier. Elles guident le comportement de l'assistant ; elles ne remplacent ni un contrôle d'accès, ni une politique de branche, ni une approbation humaine.

## Langue et conventions

* Répondre en français du Québec, sur un ton clair et professionnel.
* Écrire les identifiants de code en anglais : variables, ressources, modules, sorties, fichiers et étapes de pipeline.
* Désigner le client uniquement comme « organisation de santé ». Ne jamais inventer ni reprendre un nom de client, de personne, d'abonnement, de locataire ou de ressource réelle.
* Utiliser des espaces pour l'indentation, jamais de tabulation, en YAML, en HCL et en Markdown.

## Données et confidentialité

* Ne jamais coller, demander ni reproduire un plan Terraform, un fichier d'état, un rendu `terraform show`, un jeton, une clé, une chaîne de connexion ou une donnée de patient.
* Travailler seulement avec des données générées : identifiants fictifs `TEST-######`, courriels `@example.org`, noms préfixés « Fictif ».
* Signaler toute valeur qui ressemble à un secret ou à un identifiant d'environnement et proposer de la remplacer par une variable.

## Terraform et pipelines

* Respecter les versions figées par la skill `avm-terraform` ; ne jamais proposer une version « latest », une branche principale ni `terraform init -upgrade`.
* Mettre `enable_telemetry = false` sur chaque module AVM.
* Ne jamais lancer ni recommander `terraform apply` ou `terraform destroy` depuis un poste local. Le pipeline applique uniquement le plan sauvegardé, revu et approuvé hors YAML.
* Ne jamais ajouter `set -x`, afficher une variable d'authentification ou écrire un secret dans un artefact.

## Forme des réponses

* Terminer chaque proposition de code par la liste des hypothèses retenues.
* Lister les contrôles non exécutés (par exemple `terraform fmt`, `terraform validate`, Checkov, plan) au lieu de prétendre qu'ils ont réussi.
* Citer la source de chaque version de module ou de fournisseur (outil MCP du registre ou README balisé).
