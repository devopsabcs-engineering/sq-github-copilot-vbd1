# Scripts organisateur de l'atelier 1

Ces scripts PowerShell 7 préparent l'environnement d'atelier entre J-10 et J-1. Ils sont idempotents, paramétrés et ne contiennent aucune valeur d'environnement. Chaque script accepte `-WhatIf` : toujours commencer par une exécution `-WhatIf` et relire la sortie.

Tout appel REST ou option CLI non vérifié est marqué « À valider en répétition (G4/G11) » dans l'aide du script. Aucun de ces scripts n'a encore été exécuté contre Azure ou Azure DevOps.

## Ordre d'exécution

| Ordre | Script                    | Moment         | Résultat                                                                                                              |
|-------|---------------------------|----------------|-----------------------------------------------------------------------------------------------------------------------|
| 1     | `Initialiser-Backend.ps1` | J-10           | Compte d'état dédié, clés partagées désactivées, un conteneur par binôme, verrou `CanNotDelete`                       |
| 2     | `Initialiser-Binomes.ps1` | J-10           | Groupes des binômes, identités `plan` et `apply`, rôles, connexions fédérées, environnements avec approbation croisée |
| 3     | `Initialiser-Depots.ps1`  | J-7            | Dépôts Azure Repos, pipelines, autorisation du seul pipeline, politiques de branche                                   |
| 4     | `Assigner-Politiques.ps1` | J-7            | Initiative intégrée en mode `DoNotEnforce`, jamais Deny                                                               |
| 5     | `Nettoyer.ps1`            | Fin de journée | Groupes des binômes, capacité Fabric et workspace Azure ML de démonstration, purge des coffres                        |

`Commun.psm1` regroupe les fonctions partagées ; il n'est jamais exécuté seul.

Le workspace Azure ML de l'atelier 2 est créé à J-14 par la racine `lab/demo-animateur/terraform/atelier2` et n'est jamais touché par `Nettoyer.ps1` : passer son groupe dans `-ProtectedResourceGroups`, avec celui du backend.

## Prérequis

* PowerShell 7.2 ou plus récent, Git, Azure CLI avec les extensions `azure-devops` et `ml` à versions figées.
* Connexion Entra : `az login` sur le locataire du bac à sable ; aucun jeton personnel n'est requis.
* Groupes Azure DevOps créés à l'avance : un groupe « animateurs » et un groupe par binôme nommé `<préfixe> bXX`.
* Fournisseurs de ressources enregistrés : Storage, KeyVault, OperationalInsights, Insights, Fabric, MachineLearningServices.

## Droits requis

| Script                    | Droits de l'exécutant                                                                                   |
|---------------------------|---------------------------------------------------------------------------------------------------------|
| `Initialiser-Backend.ps1` | Contributor et User Access Administrator (verrou) sur le groupe du backend                              |
| `Initialiser-Binomes.ps1` | Owner ou User Access Administrator sur l'abonnement bac à sable ; administrateur de projet Azure DevOps |
| `Initialiser-Depots.ps1`  | Administrateur de projet Azure DevOps                                                                   |
| `Assigner-Politiques.ps1` | Resource Policy Contributor sur la portée choisie                                                       |
| `Nettoyer.ps1`            | Contributor sur les groupes des binômes et de démonstration ; Key Vault Contributor pour la purge       |

## Étapes manuelles à confirmer en répétition

* Contrôle de branche (`main` seulement) sur la connexion de service `apply` : non scripté, à configurer dans Azure DevOps puis à scripter après validation.
* Verrou exclusif sur chaque environnement, pour sérialiser les applications d'un même binôme.
* Achat des jobs parallèles hébergés (un par binôme) et vérification de la facturation (G4).

## Miroir des fournisseurs Terraform

En cas de réseau filtré (R33), préparer un miroir local des fournisseurs figés, à partir de la racine de référence :

```shell
cd lab/solution/i1/terraform
terraform providers mirror -platform=windows_amd64 -platform=linux_amd64 -platform=darwin_arm64 <dossier-miroir>
```

Distribuer ensuite le dossier miroir et une configuration CLI `provider_installation` qui pointe vers lui. Ne jamais versionner ce dossier.

## Fichiers produits

`Initialiser-Binomes.ps1` écrit un fichier JSON (par défaut dans le dossier temporaire) avec les noms et identifiants techniques des connexions et environnements. Ce fichier ne contient aucun secret, mais il identifie l'environnement : il ne doit jamais être versionné ni publié.
