#Requires -Version 7.2
<#
.SYNOPSIS
Nettoie l'atelier 1 : groupes des binômes, coffres en suppression réversible, capacité Fabric et workspace Azure ML
de la racine de démonstration.

.DESCRIPTION
Ne touche jamais :
* au backend d'état (groupe passé dans -ProtectedResourceGroups, verrouillé par Initialiser-Backend.ps1) ;
* au workspace Azure ML de l'atelier 2 (groupe passé dans -ProtectedResourceGroups) ;
* au groupe des identités, sauf demande explicite.

Ordre :
1. suppression permanente des workspaces Azure ML du groupe de démonstration (az ml workspace delete --permanently-delete),
   sinon la suppression réversible de 14 jours bloque le nom ;
2. suppression de la capacité Fabric de démonstration ;
3. suppression des groupes de ressources des binômes, puis, en option, du groupe de démonstration ;
4. purge des coffres supprimés de façon réversible dont le nom contient un identifiant de binôme ou le préfixe de démonstration.

Chaque action destructive passe par ShouldProcess (ConfirmImpact High) : utiliser -WhatIf pour une revue préalable.
À valider en répétition (G4/G11) : options de l'extension az ml et délai de propagation avant la purge des coffres.

.EXAMPLE
./Nettoyer.ps1 -SubscriptionId <id> -Binomes b01,b02 -DemoResourceGroupName rg-atelier1-demo `
    -ProtectedResourceGroups rg-atelier1-etat,rg-atelier2-ml -WhatIf
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[0-9a-fA-F-]{36}$')]
    [string]$SubscriptionId,

    [Parameter(Mandatory)]
    [ValidateScript({ $_ | ForEach-Object { if ($_ -notmatch '^b[0-9]{2}$') { throw "Binôme invalide : $_" } }; $true })]
    [string[]]$Binomes,

    [Parameter(Mandatory)]
    [string]$DemoResourceGroupName,

    [Parameter(Mandatory)]
    [string[]]$ProtectedResourceGroups,

    [string]$ResourceGroupPrefix = 'rg-atelier1',

    [string]$DemoKeyVaultPrefix = 'kv-demo-',

    [switch]$DeleteDemoResourceGroup
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'Commun.psm1') -Force
Assert-AzCli

function Assert-NotProtected {
    param([Parameter(Mandatory)][string]$Name)

    if ($ProtectedResourceGroups -contains $Name) {
        throw "Refus : le groupe $Name est protégé (backend d'état ou atelier 2)."
    }
}

Assert-NotProtected -Name $DemoResourceGroupName
Invoke-AzCli -Arguments @('account', 'set', '--subscription', $SubscriptionId) | Out-Null

$mlExtension = Invoke-AzCli -Arguments @('extension', 'show', '--name', 'ml') -AllowFailure
if (-not $mlExtension) {
    throw "Extension az ml absente : az extension add --name ml (version figée en répétition)."
}

# 1. Workspaces Azure ML de démonstration : suppression permanente.
$demoGroup = Invoke-AzCli -Arguments @('group', 'show', '--name', $DemoResourceGroupName) -AllowFailure
if ($demoGroup) {
    $workspaces = @(Invoke-AzCli -Arguments @('ml', 'workspace', 'list', '--resource-group', $DemoResourceGroupName))
    foreach ($workspace in $workspaces) {
        if ($PSCmdlet.ShouldProcess($workspace.name, 'Supprimer définitivement le workspace Azure ML de démonstration')) {
            Invoke-AzCli -Arguments @('ml', 'workspace', 'delete', '--name', $workspace.name, '--resource-group', $DemoResourceGroupName, '--permanently-delete', '--yes') | Out-Null
        }
    }

    # 2. Capacité Fabric de démonstration.
    $capacities = @(Invoke-AzCli -Arguments @('resource', 'list', '--resource-group', $DemoResourceGroupName, '--resource-type', 'Microsoft.Fabric/capacities'))
    foreach ($capacity in $capacities) {
        if ($PSCmdlet.ShouldProcess($capacity.name, 'Supprimer la capacité Fabric de démonstration')) {
            Invoke-AzCli -Arguments @('resource', 'delete', '--ids', $capacity.id) | Out-Null
        }
    }
}
else {
    Write-Verbose "Groupe de démonstration $DemoResourceGroupName absent."
}

# 3. Groupes des binômes, puis groupe de démonstration en option.
$groupsToDelete = @($Binomes | ForEach-Object { Get-BinomeResourceGroupName -Prefix $ResourceGroupPrefix -Binome $_ })
if ($DeleteDemoResourceGroup) {
    $groupsToDelete += $DemoResourceGroupName
}

foreach ($groupName in $groupsToDelete) {
    Assert-NotProtected -Name $groupName
    if (-not (Invoke-AzCli -Arguments @('group', 'show', '--name', $groupName) -AllowFailure)) {
        Write-Verbose "Groupe $groupName déjà absent."
        continue
    }
    if ($PSCmdlet.ShouldProcess($groupName, 'Supprimer le groupe de ressources et tout son contenu')) {
        Invoke-AzCli -Arguments @('group', 'delete', '--name', $groupName, '--yes') | Out-Null
    }
}

# 4. Purge des coffres supprimés de façon réversible (purge protection désactivée par le code du lab).
$patterns = @($Binomes | ForEach-Object { "-$_-" }) + @($DemoKeyVaultPrefix)
$deletedVaults = @(Invoke-AzCli -Arguments @('keyvault', 'list-deleted', '--resource-type', 'vault'))
foreach ($vault in $deletedVaults) {
    $matchesLab = @($patterns | Where-Object { $vault.name -like "*$_*" }).Count -gt 0
    if (-not $matchesLab) {
        continue
    }
    if ($PSCmdlet.ShouldProcess($vault.name, 'Purger le coffre supprimé de façon réversible')) {
        Invoke-AzCli -Arguments @('keyvault', 'purge', '--name', $vault.name, '--location', $vault.properties.location) | Out-Null
    }
}

Write-Output "Nettoyage terminé. Backend d'état et workspace de l'atelier 2 conservés."
