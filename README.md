---
title: "Atelier GitHub Copilot : infrastructure Azure"
description: Supports d'un atelier d'une journée en français sur GitHub Copilot, Terraform AVM et les pipelines Azure DevOps, sous contrôle humain.
---

## Présentation

Ce dépôt contient les supports de l'atelier 1 destiné aux équipes infrastructure d'une organisation de santé. En une journée, les binômes font générer par GitHub Copilot le code Terraform basé sur les Azure Verified Modules (AVM) et le pipeline Azure DevOps d'un socle de données gouverné : stockage ADLS Gen2, Key Vault sans secret et espace Log Analytics.

Copilot est l'auteur principal, jamais le décideur. Le déploiement et le nettoyage passent par le pipeline, avec un plan sauvegardé, revu et approuvé par une autre personne. Aucune application ni destruction Terraform n'est exécutée depuis un poste local.

Toutes les données sont générées. Aucune donnée de patient, aucun renseignement personnel et aucun identifiant d'environnement réel ne doivent figurer dans les supports.

## Site de l'atelier

Le site est construit avec MkDocs et Material, en français. La page d'accueil se trouve dans [docs/fr/index.md](docs/fr/index.md).

Pour construire le site localement sous Windows, avec Python 3.13 :

```powershell
python -m venv .venv
.\.venv\Scripts\python -m pip install -r requirements.txt
.\.venv\Scripts\mkdocs build --strict
```

La publication sur GitHub Pages se déclenche manuellement. Elle exige le contrôle du paquet publiable, une inspection du dossier `site/` et une validation humaine. Consultez le [workflow de publication](.github/workflows/pages.yml).

## Contenu

* [docs/fr/](docs/fr/) : pages publiables du site, dont l'agenda, la préparation, les labs I1 à I5, la gouvernance et l'évaluation
* [animation/](animation/) : documents réservés à l'animation, hors du site publié
* [lab/](lab/) : points de départ, solutions et démonstration Terraform pour l'animation
* [.github/](.github/) : instructions Copilot, agents, skills, fichiers d'invite et workflows de validation et de publication
* [scripts/](scripts/) : outils de préparation des supports, d'organisation et de contrôle de publication
