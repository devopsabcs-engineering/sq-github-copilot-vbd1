#Requires -Version 7.2
<#
.SYNOPSIS
Prépare, pour chaque binôme, le groupe de ressources, les identités plan et apply, les rôles, la fédération,
les connexions de service et l'environnement avec approbation croisée.

.DESCRIPTION
Script idempotent exécuté par l'organisateur entre J-10 et J-7.
Par binôme :
* groupe de ressources précréé (le code Terraform ne le crée jamais) ;
* identités managées « plan » (Reader + Storage Blob Data Contributor sur son conteneur d'état)
  et « apply » (Contributor sur son groupe + Storage Blob Data Contributor sur son conteneur d'état) ;
* connexions de service ARM par fédération d'identité, créées SANS autorisation de pipeline :
  Initialiser-Depots.ps1 autorise ensuite le seul pipeline du binôme ;
* informations d'identification fédérées construites avec l'émetteur et le sujet renvoyés par la connexion ;
* environnement avec approbation par le binôme pair et le groupe animateurs, auto-approbation interdite, délai de 60 min.

Les identités vivent dans un groupe distinct de celui du binôme, pour que l'identité apply ne puisse pas les supprimer.
Le fichier de sortie contient des noms et identifiants techniques, jamais de secret ; il reste hors dépôt.

À valider en répétition (G4/G11) : corps JSON des connexions de service, zones REST des environnements et des vérifications,
identifiant du type de vérification d'approbation, résolution des groupes Azure DevOps.

.EXAMPLE
./Initialiser-Binomes.ps1 -SubscriptionId <id> -Organization https://dev.azure.com/<org> -Project <projet> `
    -Binomes b01,b02 -BackendResourceGroup rg-atelier1-etat -BackendStorageAccount <nom> `
    -IdentityResourceGroup rg-atelier1-identites -AnimateursGroupName 'Animateurs atelier' -WhatIf
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[0-9a-fA-F-]{36}$')]
    [string]$SubscriptionId,

    [Parameter(Mandatory)]
    [ValidatePattern('^https://')]
    [string]$Organization,

    [Parameter(Mandatory)]
    [string]$Project,

    [Parameter(Mandatory)]
    [ValidateScript({ $_ | ForEach-Object { if ($_ -notmatch '^b[0-9]{2}$') { throw "Binôme invalide : $_" } }; $true })]
    [string[]]$Binomes,

    [Parameter(Mandatory)]
    [string]$BackendResourceGroup,

    [Parameter(Mandatory)]
    [string]$BackendStorageAccount,

    [Parameter(Mandatory)]
    [string]$IdentityResourceGroup,

    [Parameter(Mandatory)]
    [string]$AnimateursGroupName,

    # Groupe Azure DevOps de chaque binôme : "<préfixe> bXX", créé au préalable par l'organisateur.
    [string]$BinomeGroupPrefix = 'Binome atelier',

    [ValidateSet('canadacentral', 'canadaeast')]
    [string]$Location = 'canadacentral',

    [string]$ResourceGroupPrefix = 'rg-atelier1',
    [string]$NamePrefix = 'atelier1',
    [string]$ContainerPrefix = 'tfstate',

    [ValidateRange(5, 1440)]
    [int]$ApprovalTimeoutMinutes = 60,

    [string]$OutputPath = (Join-Path ([System.IO.Path]::GetTempPath()) 'atelier1-binomes.json')
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'Commun.psm1') -Force
Assert-AzCli

# Identifiant du type de vérification « Approval » d'Azure Pipelines : à valider en répétition (G4/G11).
$approvalCheckTypeId = '8c6f20a7-a545-4486-9777-f762fafe0d4d'

if ($Binomes.Count -lt 2) {
    throw "L'approbation croisée exige au moins deux binômes."
}

Invoke-AzCli -Arguments @('account', 'set', '--subscription', $SubscriptionId) | Out-Null
$account = Invoke-AzCli -Arguments @('account', 'show')
$tenantId = $account.tenantId
$subscriptionName = $account.name

Invoke-AzCli -Arguments @('devops', 'configure', '--defaults', "organization=$Organization", "project=$Project") | Out-Null
$projectInfo = Invoke-AzCli -Arguments @('devops', 'project', 'show', '--project', $Project, '--organization', $Organization)

$backendAccountId = (Invoke-AzCli -Arguments @('storage', 'account', 'show', '--name', $BackendStorageAccount, '--resource-group', $BackendResourceGroup)).id

function Set-RoleAssignment {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)][string]$PrincipalId,
        [Parameter(Mandatory)][string]$Role,
        [Parameter(Mandatory)][string]$Scope
    )

    $existing = Invoke-AzCli -Arguments @('role', 'assignment', 'list', '--assignee', $PrincipalId, '--role', $Role, '--scope', $Scope)
    if ($existing -and @($existing).Count -gt 0) {
        Write-Verbose "Rôle $Role déjà attribué sur $Scope."
        return
    }
    if ($PSCmdlet.ShouldProcess($Scope, "Attribuer le rôle $Role")) {
        Invoke-AzCli -Arguments @(
            'role', 'assignment', 'create',
            '--assignee-object-id', $PrincipalId,
            '--assignee-principal-type', 'ServicePrincipal',
            '--role', $Role,
            '--scope', $Scope
        ) | Out-Null
    }
}

function Get-OrCreateIdentity {
    [CmdletBinding(SupportsShouldProcess)]
    param([Parameter(Mandatory)][string]$Name)

    $identity = Invoke-AzCli -Arguments @('identity', 'show', '--name', $Name, '--resource-group', $IdentityResourceGroup) -AllowFailure
    if (-not $identity -and $PSCmdlet.ShouldProcess($Name, "Créer l'identité managée")) {
        $identity = Invoke-AzCli -Arguments @('identity', 'create', '--name', $Name, '--resource-group', $IdentityResourceGroup, '--location', $Location)
    }
    return $identity
}

function Get-OrCreateServiceConnection {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][string]$ClientId
    )

    $existing = Invoke-AzCli -Arguments @('devops', 'service-endpoint', 'list', '--organization', $Organization, '--project', $Project, '--query', "[?name=='$Name']")
    if ($existing -and @($existing).Count -gt 0) {
        return @($existing)[0]
    }
    if (-not $PSCmdlet.ShouldProcess($Name, 'Créer la connexion de service ARM fédérée (sans autorisation de pipeline)')) {
        return $null
    }

    # Corps de connexion par fédération d'identité, mode manuel : à valider en répétition (G4/G11).
    $body = @{
        name                             = $Name
        type                             = 'azurerm'
        url                              = 'https://management.azure.com/'
        owner                            = 'library'
        description                      = "Connexion du binôme pour l'atelier 1."
        authorization                    = @{
            scheme     = 'WorkloadIdentityFederation'
            parameters = @{
                tenantid           = $tenantId
                serviceprincipalid = $ClientId
            }
        }
        data                             = @{
            environment      = 'AzureCloud'
            scopeLevel       = 'Subscription'
            subscriptionId   = $SubscriptionId
            subscriptionName = $subscriptionName
            creationMode     = 'Manual'
        }
        serviceEndpointProjectReferences = @(
            @{
                name             = $Name
                projectReference = @{ id = $projectInfo.id; name = $projectInfo.name }
            }
        )
    }

    $file = New-TemporaryFile
    try {
        $body | ConvertTo-Json -Depth 8 | Set-Content -Path $file -Encoding utf8NoBOM
        return Invoke-AzCli -Arguments @('devops', 'service-endpoint', 'create', '--service-endpoint-configuration', $file.FullName, '--organization', $Organization, '--project', $Project)
    }
    finally {
        Remove-Item -Path $file -Force -ErrorAction SilentlyContinue
    }
}

function Set-FederatedCredential {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)][string]$IdentityName,
        [Parameter(Mandatory)][object]$ServiceConnection
    )

    # Émetteur et sujet relus depuis la connexion ; jamais de motif sc:// codé en dur.
    $endpoint = Invoke-AzCli -Arguments @('devops', 'service-endpoint', 'show', '--id', $ServiceConnection.id, '--organization', $Organization, '--project', $Project)
    $issuer = $endpoint.authorization.parameters.workloadIdentityFederationIssuer
    $subject = $endpoint.authorization.parameters.workloadIdentityFederationSubject
    if ([string]::IsNullOrWhiteSpace($issuer) -or [string]::IsNullOrWhiteSpace($subject)) {
        throw "Émetteur ou sujet absent de la connexion $($ServiceConnection.name)."
    }

    $existing = Invoke-AzCli -Arguments @('identity', 'federated-credential', 'list', '--identity-name', $IdentityName, '--resource-group', $IdentityResourceGroup, '--query', "[?subject=='$subject']")
    if ($existing -and @($existing).Count -gt 0) {
        Write-Verbose "Fédération déjà présente pour $IdentityName."
        return
    }
    if ($PSCmdlet.ShouldProcess($IdentityName, "Créer l'information d'identification fédérée")) {
        Invoke-AzCli -Arguments @(
            'identity', 'federated-credential', 'create',
            '--name', 'fc-azure-devops',
            '--identity-name', $IdentityName,
            '--resource-group', $IdentityResourceGroup,
            '--issuer', $issuer,
            '--subject', $subject,
            '--audiences', 'api://AzureADTokenExchange'
        ) | Out-Null
    }
}

function Get-GroupOriginId {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$DisplayName)

    $groups = Invoke-AzCli -Arguments @('devops', 'security', 'group', 'list', '--organization', $Organization, '--project', $Project, '--scope', 'project')
    $match = @($groups.graphGroups | Where-Object { $_.displayName -eq $DisplayName })
    if ($match.Count -ne 1) {
        throw "Groupe Azure DevOps introuvable ou ambigu : $DisplayName."
    }
    return [pscustomobject]@{ id = $match[0].originId; displayName = $match[0].displayName }
}

function Get-OrCreateEnvironment {
    [CmdletBinding(SupportsShouldProcess)]
    param([Parameter(Mandatory)][string]$Name)

    $environments = Invoke-AzDevOpsRest -Organization $Organization -Area 'distributedtask' -Resource 'environments' `
        -RouteParameters @("project=$Project") -Method GET -QueryParameters @("name=$Name")
    $match = @($environments.value | Where-Object { $_.name -eq $Name })
    if ($match.Count -gt 0) {
        return $match[0]
    }
    if ($PSCmdlet.ShouldProcess($Name, "Créer l'environnement protégé")) {
        return Invoke-AzDevOpsRest -Organization $Organization -Area 'distributedtask' -Resource 'environments' `
            -RouteParameters @("project=$Project") -Method POST `
            -Body @{ name = $Name; description = "Environnement protégé du binôme pour l'atelier 1." }
    }
    return $null
}

function Set-ApprovalCheck {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)][object]$Environment,
        [Parameter(Mandatory)][object[]]$Approvers
    )

    $existing = Invoke-AzDevOpsRest -Organization $Organization -Area 'PipelinesChecks' -Resource 'configurations' `
        -RouteParameters @("project=$Project") -Method GET -ApiVersion '7.1-preview.1' `
        -QueryParameters @('resourceType=environment', "resourceId=$($Environment.id)")
    if (@($existing.value | Where-Object { $_.type.id -eq $approvalCheckTypeId }).Count -gt 0) {
        Write-Verbose "Vérification d'approbation déjà présente sur $($Environment.name)."
        return
    }
    if (-not $PSCmdlet.ShouldProcess($Environment.name, "Ajouter l'approbation croisée (auto-approbation interdite, délai $ApprovalTimeoutMinutes min)")) {
        return
    }

    $body = @{
        type     = @{ id = $approvalCheckTypeId; name = 'Approval' }
        settings = @{
            approvers                 = @($Approvers | ForEach-Object { @{ id = $_.id; displayName = $_.displayName } })
            executionOrder            = 'anyOrder'
            minRequiredApprovers      = 1
            requesterCannotBeApprover = $true
            instructions              = "Comparer le rendu du plan et l'empreinte du manifeste avant d'approuver. Refuser toute suppression ou ressource hors périmètre."
        }
        resource = @{ type = 'environment'; id = "$($Environment.id)"; name = $Environment.name }
        timeout  = $ApprovalTimeoutMinutes
    }
    Invoke-AzDevOpsRest -Organization $Organization -Area 'PipelinesChecks' -Resource 'configurations' `
        -RouteParameters @("project=$Project") -Method POST -ApiVersion '7.1-preview.1' -Body $body | Out-Null
}

# Groupe des identités, distinct des groupes de binômes.
if (-not (Invoke-AzCli -Arguments @('group', 'show', '--name', $IdentityResourceGroup) -AllowFailure)) {
    if ($PSCmdlet.ShouldProcess($IdentityResourceGroup, 'Créer le groupe des identités')) {
        Invoke-AzCli -Arguments @('group', 'create', '--name', $IdentityResourceGroup, '--location', $Location, '--tags', 'atelier=atelier-1', 'usage=identites') | Out-Null
    }
}

$animateurs = Get-GroupOriginId -DisplayName $AnimateursGroupName
$results = [System.Collections.Generic.List[object]]::new()

foreach ($binome in ($Binomes | Sort-Object)) {
    Write-Output "Préparation du binôme $binome."

    $resourceGroupName = Get-BinomeResourceGroupName -Prefix $ResourceGroupPrefix -Binome $binome
    $group = Invoke-AzCli -Arguments @('group', 'show', '--name', $resourceGroupName) -AllowFailure
    if (-not $group -and $PSCmdlet.ShouldProcess($resourceGroupName, 'Créer le groupe de ressources du binôme')) {
        $group = Invoke-AzCli -Arguments @('group', 'create', '--name', $resourceGroupName, '--location', $Location, '--tags', 'atelier=atelier-1', "binome=$binome", 'environnement=bac-a-sable')
    }

    $planIdentity = Get-OrCreateIdentity -Name "id-$NamePrefix-$binome-plan"
    $applyIdentity = Get-OrCreateIdentity -Name "id-$NamePrefix-$binome-apply"
    $containerScope = "$backendAccountId/blobServices/default/containers/$ContainerPrefix-$binome"

    if ($group -and $planIdentity -and $applyIdentity) {
        Set-RoleAssignment -PrincipalId $planIdentity.principalId -Role 'Reader' -Scope $group.id
        Set-RoleAssignment -PrincipalId $planIdentity.principalId -Role 'Storage Blob Data Contributor' -Scope $containerScope
        Set-RoleAssignment -PrincipalId $applyIdentity.principalId -Role 'Contributor' -Scope $group.id
        Set-RoleAssignment -PrincipalId $applyIdentity.principalId -Role 'Storage Blob Data Contributor' -Scope $containerScope
    }

    $planConnection = $null
    $applyConnection = $null
    if ($planIdentity -and $applyIdentity) {
        $planConnection = Get-OrCreateServiceConnection -Name "sc-$NamePrefix-$binome-plan" -ClientId $planIdentity.clientId
        $applyConnection = Get-OrCreateServiceConnection -Name "sc-$NamePrefix-$binome-apply" -ClientId $applyIdentity.clientId
    }
    if ($planConnection) {
        Set-FederatedCredential -IdentityName $planIdentity.name -ServiceConnection $planConnection
    }
    if ($applyConnection) {
        Set-FederatedCredential -IdentityName $applyIdentity.name -ServiceConnection $applyConnection
    }

    $environmentName = "env-$NamePrefix-$binome"
    $environment = Get-OrCreateEnvironment -Name $environmentName
    $peer = Get-PeerBinome -Binome $binome -AllBinomes $Binomes
    if ($environment) {
        $peerGroup = Get-GroupOriginId -DisplayName "$BinomeGroupPrefix $peer"
        Set-ApprovalCheck -Environment $environment -Approvers @($peerGroup, $animateurs)
    }

    $results.Add([pscustomobject]@{
            binome                   = $binome
            resourceGroupName        = $resourceGroupName
            serviceConnectionPlan    = "sc-$NamePrefix-$binome-plan"
            serviceConnectionPlanId  = if ($planConnection) { $planConnection.id } else { $null }
            serviceConnectionApply   = "sc-$NamePrefix-$binome-apply"
            serviceConnectionApplyId = if ($applyConnection) { $applyConnection.id } else { $null }
            environmentName          = $environmentName
            environmentId            = if ($environment) { $environment.id } else { $null }
            approverBinome           = $peer
            backendContainer         = "$ContainerPrefix-$binome"
        })
}

if ($PSCmdlet.ShouldProcess($OutputPath, 'Écrire la configuration des binômes (hors dépôt, sans secret)')) {
    $results | ConvertTo-Json -Depth 4 | Set-Content -Path $OutputPath -Encoding utf8NoBOM
    Write-Output "Configuration écrite dans $OutputPath. Ne pas versionner ce fichier."
}

Write-Output 'Étape suivante : Initialiser-Depots.ps1 (dépôts, pipelines, autorisation de la seule définition, politiques de branche).'
