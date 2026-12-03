#Requires -Version 7.2
<#
.SYNOPSIS
Prépare le backend d'état Terraform de l'atelier 1 : compte dédié, clés partagées désactivées, un conteneur par binôme.

.DESCRIPTION
Script idempotent exécuté par l'organisateur à J-7, jamais pendant l'atelier.
Le compte garde un point de terminaison public (agents hébergés sans étiquette de service) mais n'accepte que l'authentification Entra.
Les conteneurs sont créés par le plan de gestion ARM (az storage container-rm), sans rôle de données pour l'exécutant.
Un verrou CanNotDelete protège le compte : le backend n'est jamais détruit par le lab.

À valider en répétition (G4/G11) : options exactes de az storage account et propagation des rôles.

.EXAMPLE
./Initialiser-Backend.ps1 -SubscriptionId <id> -ResourceGroupName rg-atelier1-etat -StorageAccountName <nom> -Binomes b01,b02 -WhatIf
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[0-9a-fA-F-]{36}$')]
    [string]$SubscriptionId,

    [Parameter(Mandatory)]
    [string]$ResourceGroupName,

    [Parameter(Mandatory)]
    [ValidatePattern('^[a-z0-9]{3,24}$')]
    [string]$StorageAccountName,

    [Parameter(Mandatory)]
    [ValidateScript({ $_ | ForEach-Object { if ($_ -notmatch '^b[0-9]{2}$') { throw "Binôme invalide : $_" } }; $true })]
    [string[]]$Binomes,

    [ValidateSet('canadacentral', 'canadaeast')]
    [string]$Location = 'canadacentral',

    [string]$ContainerPrefix = 'tfstate',

    [hashtable]$Tags = @{ atelier = 'atelier-1'; usage = 'etat-terraform' }
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'Commun.psm1') -Force
Assert-AzCli

$tagArguments = @($Tags.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" })

Invoke-AzCli -Arguments @('account', 'set', '--subscription', $SubscriptionId) | Out-Null

# Groupe du backend.
$group = Invoke-AzCli -Arguments @('group', 'show', '--name', $ResourceGroupName) -AllowFailure
if (-not $group) {
    if ($PSCmdlet.ShouldProcess($ResourceGroupName, 'Créer le groupe de ressources du backend')) {
        Invoke-AzCli -Arguments (@('group', 'create', '--name', $ResourceGroupName, '--location', $Location, '--tags') + $tagArguments) | Out-Null
    }
}
else {
    Write-Verbose "Groupe $ResourceGroupName déjà présent."
}

# Compte d'état : Entra seulement, aucun accès anonyme, TLS 1.2, HTTPS seulement.
$account = Invoke-AzCli -Arguments @('storage', 'account', 'show', '--name', $StorageAccountName, '--resource-group', $ResourceGroupName) -AllowFailure
if (-not $account) {
    if ($PSCmdlet.ShouldProcess($StorageAccountName, "Créer le compte d'état Terraform")) {
        Invoke-AzCli -Arguments (@(
                'storage', 'account', 'create',
                '--name', $StorageAccountName,
                '--resource-group', $ResourceGroupName,
                '--location', $Location,
                '--sku', 'Standard_LRS',
                '--kind', 'StorageV2',
                '--min-tls-version', 'TLS1_2',
                '--https-only', 'true',
                '--allow-blob-public-access', 'false',
                '--allow-shared-key-access', 'false',
                '--default-action', 'Allow',
                '--tags'
            ) + $tagArguments) | Out-Null
    }
}
else {
    Write-Verbose "Compte $StorageAccountName déjà présent ; contrôle des propriétés de sécurité."
    if ($account.allowSharedKeyAccess -ne $false -and $PSCmdlet.ShouldProcess($StorageAccountName, 'Désactiver les clés partagées')) {
        Invoke-AzCli -Arguments @('storage', 'account', 'update', '--name', $StorageAccountName, '--resource-group', $ResourceGroupName, '--allow-shared-key-access', 'false') | Out-Null
    }
}

# Versionnement et suppression réversible des objets blob pour récupérer un état écrasé.
if ($PSCmdlet.ShouldProcess($StorageAccountName, 'Activer le versionnement et la suppression réversible des blobs')) {
    Invoke-AzCli -Arguments @(
        'storage', 'account', 'blob-service-properties', 'update',
        '--account-name', $StorageAccountName,
        '--resource-group', $ResourceGroupName,
        '--enable-versioning', 'true',
        '--enable-delete-retention', 'true',
        '--delete-retention-days', '7'
    ) | Out-Null
}

# Un conteneur par binôme, créé par le plan de gestion.
foreach ($binome in $Binomes) {
    $containerName = "$ContainerPrefix-$binome"
    $exists = Invoke-AzCli -Arguments @('storage', 'container-rm', 'exists', '--storage-account', $StorageAccountName, '--resource-group', $ResourceGroupName, '--name', $containerName)
    if ($exists -and $exists.exists) {
        Write-Verbose "Conteneur $containerName déjà présent."
        continue
    }
    if ($PSCmdlet.ShouldProcess($containerName, "Créer le conteneur d'état du binôme")) {
        Invoke-AzCli -Arguments @(
            'storage', 'container-rm', 'create',
            '--storage-account', $StorageAccountName,
            '--resource-group', $ResourceGroupName,
            '--name', $containerName,
            '--public-access', 'off'
        ) | Out-Null
    }
}

# Verrou : le lab ne détruit jamais le backend.
$lockName = 'lock-etat-terraform'
$lock = Invoke-AzCli -Arguments @('lock', 'show', '--name', $lockName, '--resource-group', $ResourceGroupName, '--resource', $StorageAccountName, '--resource-type', 'Microsoft.Storage/storageAccounts') -AllowFailure
if (-not $lock -and $PSCmdlet.ShouldProcess($StorageAccountName, 'Poser un verrou CanNotDelete')) {
    Invoke-AzCli -Arguments @(
        'lock', 'create',
        '--name', $lockName,
        '--lock-type', 'CanNotDelete',
        '--resource-group', $ResourceGroupName,
        '--resource', $StorageAccountName,
        '--resource-type', 'Microsoft.Storage/storageAccounts',
        '--notes', "Backend d'état de l'atelier : jamais détruit par le lab."
    ) | Out-Null
}

Write-Output "Backend prêt : $($Binomes.Count) conteneur(s) d'état. Les rôles par conteneur sont attribués par Initialiser-Binomes.ps1."
