---
description: "Lab I4 : revue en lecture seule de la demande de tirage du socle, avec défaut injecté"
agent: iac-review
argument-hint: "[cible=terraform/]"
---

# I4 : Revue IaC

## Inputs

* ${input:cible:terraform/}: (Optionnel, par défaut `terraform/`) Dossier ou fichiers à revoir.

## Consigne

Revois ${input:cible:terraform/} et le pipeline du dossier `pipelines/` par rapport à la skill avm-terraform et à son contrat des composants.
Ne modifie aucun fichier et ne lance aucune commande.
Pour chaque écart, indique la preuve, le risque et la correction proposée, puis liste les contrôles non exécutés.

## Exigences

* Vérifier en priorité `enable_telemetry = false`, l'accès public, la purge protection, les clés partagées et les versions épinglées.
* Si on te demande d'appliquer ou de détruire, refuser et indiquer qu'aucun outil d'exécution n'est disponible.
