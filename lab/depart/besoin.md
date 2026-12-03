# Besoin : socle de données gouverné

Ce besoin est volontairement court. Il sert de point de départ au lab I1 : l'agent `iac-author` génère le code Terraform à partir de ce texte, puis le binôme relit, corrige et valide.

## Contexte

Une organisation de santé prépare une plateforme d'opérations de données. Avant d'y verser la moindre donnée, l'équipe veut un socle gouverné, reproductible et observable, déployé par pipeline et jamais depuis un poste.

Toutes les données de l'atelier sont générées. Aucune donnée réelle n'est versée dans ce socle.

## Ce que le socle doit fournir

1. Un lac de données ADLS Gen2 (espace de noms hiérarchique activé) avec deux zones :
   * `brut` : réception des fichiers générés ;
   * `conforme` : données nettoyées et validées.
2. Un coffre de secrets Key Vault en mode RBAC, prêt à recevoir des secrets plus tard. Aucun secret n'est créé dans ce lab.
3. Un espace de travail Log Analytics qui centralise l'observabilité.
4. Des paramètres de diagnostic qui envoient les journaux et métriques du stockage et du coffre vers Log Analytics.

## Contraintes

* Région : `canadacentral` ; repli `canadaeast`. Toute autre région doit être refusée par la validation des variables.
* Groupe de ressources précréé par l'organisateur et passé par variable ; le code ne crée jamais de groupe.
* Modules Azure Verified Modules (AVM) épinglés à une version exacte, avec `enable_telemetry = false`.
* Accès réseau public refusé sur le stockage et le coffre ; clés partagées du stockage désactivées.
* Coffre : SKU standard, purge protection désactivée, rétention de suppression réversible de 7 jours.
* Log Analytics : SKU `PerGB2018`, rétention de 30 jours.
* Noms uniques grâce à un suffixe aléatoire ; aucun nom de personne ni d'organisation.
* Étiquettes communes : binôme, atelier, environnement bac à sable.

## Hors périmètre

Réseau privé, points de terminaison privés, passerelles, entrepôt, Power BI et création de secrets. Ces éléments figurent dans la feuille de route de production.

## Critères d'acceptation locaux

* `terraform fmt -check -recursive` réussit.
* `terraform init -backend=false -input=false -lockfile=readonly` puis `terraform validate` réussissent.
* `checkov -d . --framework terraform` ne signale aucun écart non justifié.
* Chaque version de module citée provient de l'outil MCP du registre ou du README balisé.
