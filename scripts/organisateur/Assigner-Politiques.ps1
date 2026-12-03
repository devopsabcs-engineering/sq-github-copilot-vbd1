#Requires -Version 7.2
<#
.SYNOPSIS
Assigne une initiative Azure Policy intégrée au bac à sable en mode non appliqué (évaluation et conformité seulement).

.DESCRIPTION
L'initiative est retrouvée par son nom d'affichage parmi les définitions intégrées (az policy set-definition list),
jamais par un identifiant codé en dur. L'assignation utilise --enforcement-mode DoNotEnforce :
la conformité est évaluée et consultable en I4, mais aucun effet Deny n'est jamais appliqué,
ce qui éviterait des conflits avec les choix pédagogiques du socle.

À valider en répétition (G4/G11) : nom d'affichage de l'initiative retenue et délai de la première évaluation.

.EXAMPLE
./Assigner-Politiques.ps1 -SubscriptionId <id> -Scope /subscriptions/<id> -WhatIf
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[0-9a-fA-F-]{36}$')]
    [string]$SubscriptionId,

    # Abonnement ou groupe de ressources du bac à sable.
    [Parameter(Mandatory)]
    [ValidatePattern('^/subscriptions/')]
    [string]$Scope,

    [string]$InitiativeDisplayName = 'Microsoft cloud security benchmark',

    [string]$AssignmentName = 'pa-atelier1-audit'
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'Commun.psm1') -Force
Assert-AzCli

Invoke-AzCli -Arguments @('account', 'set', '--subscription', $SubscriptionId) | Out-Null

$initiatives = @(Invoke-AzCli -Arguments @(
        'policy', 'set-definition', 'list',
        '--query', "[?policyType=='BuiltIn' && displayName=='$InitiativeDisplayName'].{name:name, displayName:displayName, version:metadata.version}"
    ))
if ($initiatives.Count -ne 1) {
    throw "Initiative intégrée introuvable ou ambiguë : « $InitiativeDisplayName » ($($initiatives.Count) résultat(s))."
}
$initiative = $initiatives[0]
Write-Output "Initiative retenue : $($initiative.displayName) ($($initiative.name)), version $($initiative.version)."

$existing = Invoke-AzCli -Arguments @('policy', 'assignment', 'show', '--name', $AssignmentName, '--scope', $Scope) -AllowFailure
if ($existing) {
    if ($existing.enforcementMode -ne 'DoNotEnforce') {
        throw "L'assignation $AssignmentName existe avec le mode $($existing.enforcementMode) ; corriger manuellement, jamais Deny en atelier."
    }
    Write-Output "Assignation $AssignmentName déjà présente en mode DoNotEnforce."
    return
}

if ($PSCmdlet.ShouldProcess($Scope, "Assigner « $($initiative.displayName) » en mode DoNotEnforce")) {
    Invoke-AzCli -Arguments @(
        'policy', 'assignment', 'create',
        '--name', $AssignmentName,
        '--display-name', 'Atelier 1 - conformité en audit seulement',
        '--policy-set-definition', $initiative.name,
        '--scope', $Scope,
        '--enforcement-mode', 'DoNotEnforce'
    ) | Out-Null
    Write-Output 'Assignation créée. La première évaluation peut prendre du temps : lancer « az policy state trigger-scan » à J-1.'
}
