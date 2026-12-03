#Requires -Version 7.2
<#
.SYNOPSIS
Crée, pour chaque binôme, le dépôt Azure Repos importé de lab/depart, la définition de pipeline,
l'autorisation des connexions et de l'environnement pour ce seul pipeline, puis les politiques de branche.

.DESCRIPTION
Ordre imposé :
1. dépôt Azure Repos créé et alimenté à partir d'une copie temporaire de lab/depart et des personnalisations Copilot
   (.github et .mcp.json), avec pipelines/variables/binome.yml réécrit pour le binôme (noms et identifiants techniques, aucun secret) ;
2. définition de pipeline enregistrée sur pipelines/infra.yml, sans première exécution ;
3. autorisation des deux connexions de service et de l'environnement pour ce seul pipeline ;
4. politiques de branche sur main : un relecteur requis (l'auteur ne compte pas) et validation du build.

Le jeton Azure DevOps est obtenu par Entra (az account get-access-token) et transmis à git par variables
d'environnement GIT_CONFIG_*, jamais affiché ni écrit sur disque.

À valider en répétition (G4/G11) : toutes les zones REST (pipelinePermissions), les options de
az pipelines create et az repos policy, et le comportement de git avec l'en-tête d'autorisation.

.EXAMPLE
./Initialiser-Depots.ps1 -Organization https://dev.azure.com/<org> -Project <projet> -Binomes b01,b02 `
    -BackendResourceGroup rg-atelier1-etat -BackendStorageAccount <nom> -WhatIf
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
param(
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

    [ValidateSet('canadacentral', 'canadaeast')]
    [string]$Location = 'canadacentral',

    [string]$ConfigurationPath = (Join-Path ([System.IO.Path]::GetTempPath()) 'atelier1-binomes.json'),

    [string]$DepartPath = (Join-Path $PSScriptRoot '..' '..' 'lab' 'depart'),

    # Personnalisations Copilot copiées depuis le dépôt de l'atelier, relatives à sa racine.
    [string[]]$CustomizationPaths = @(
        '.github/copilot-instructions.md',
        '.github/agents',
        '.github/skills',
        '.github/prompts',
        '.mcp.json'
    ),

    [string]$NamePrefix = 'atelier1',
    [string]$BackendKey = 'socle.tfstate',
    [string]$Branch = 'main'
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'Commun.psm1') -Force
Assert-AzCli

if (-not (Get-Command -Name 'git' -ErrorAction SilentlyContinue)) {
    throw 'git est introuvable.'
}
if (-not (Test-Path -Path $ConfigurationPath)) {
    throw "Configuration des binômes introuvable : $ConfigurationPath. Exécuter d'abord Initialiser-Binomes.ps1."
}
$DepartPath = (Resolve-Path -Path $DepartPath).Path
$workshopRoot = (Resolve-Path -Path (Join-Path $PSScriptRoot '..' '..')).Path
$configuration = Get-Content -Path $ConfigurationPath -Raw | ConvertFrom-Json

# Ressource Entra d'Azure DevOps (identifiant public de l'application Azure DevOps).
$azureDevOpsResource = '499b84ac-1321-427f-aa17-267ca6975798'

function Write-BinomeVariablesFile {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][object]$Entry,
        [Parameter(Mandatory)][string]$Path
    )

    $lines = @(
        '# Variables du binôme, générées par Initialiser-Depots.ps1. Aucun secret.'
        'variables:'
    )
    $values = [ordered]@{
        binome                   = $Entry.binome
        location                 = $Location
        resourceGroupName        = $Entry.resourceGroupName
        serviceConnectionPlan    = $Entry.serviceConnectionPlan
        serviceConnectionPlanId  = $Entry.serviceConnectionPlanId
        serviceConnectionApply   = $Entry.serviceConnectionApply
        serviceConnectionApplyId = $Entry.serviceConnectionApplyId
        environmentName          = $Entry.environmentName
        backendResourceGroup     = $BackendResourceGroup
        backendStorageAccount    = $BackendStorageAccount
        backendContainer         = $Entry.backendContainer
        backendKey               = $BackendKey
    }
    foreach ($item in $values.GetEnumerator()) {
        $lines += "  - name: $($item.Key)"
        $lines += "    value: '$($item.Value)'"
    }
    $lines | Set-Content -Path $Path -Encoding utf8NoBOM
}

function Publish-Repository {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)][object]$Entry,
        [Parameter(Mandatory)][string]$RemoteUrl
    )

    $workDir = Join-Path ([System.IO.Path]::GetTempPath()) "atelier1-depot-$($Entry.binome)-$([guid]::NewGuid().ToString('N'))"
    Copy-Item -Path $DepartPath -Destination $workDir -Recurse
    foreach ($relative in $CustomizationPaths) {
        $source = Join-Path $workshopRoot $relative
        if (-not (Test-Path -Path $source)) {
            Write-Warning "Personnalisation absente, non copiée : $relative"
            continue
        }
        $destination = Join-Path $workDir $relative
        New-Item -ItemType Directory -Path (Split-Path -Path $destination -Parent) -Force | Out-Null
        Copy-Item -Path $source -Destination $destination -Recurse -Force
    }
    Write-BinomeVariablesFile -Entry $Entry -Path (Join-Path $workDir 'pipelines' 'variables' 'binome.yml')

    if (-not $PSCmdlet.ShouldProcess($RemoteUrl, "Pousser le contenu de départ sur la branche $Branch")) {
        Remove-Item -Path $workDir -Recurse -Force
        return
    }

    $token = Invoke-AzCli -Arguments @('account', 'get-access-token', '--resource', $azureDevOpsResource, '--query', 'accessToken')
    $env:GIT_CONFIG_COUNT = '1'
    $env:GIT_CONFIG_KEY_0 = 'http.extraheader'
    $env:GIT_CONFIG_VALUE_0 = "AUTHORIZATION: bearer $token"
    Push-Location -Path $workDir
    try {
        git init --quiet --initial-branch $Branch
        git add --all
        git -c user.name='Organisateur atelier' -c user.email='organisateur@example.org' commit --quiet --message 'Code de départ de l''atelier 1'
        git push --quiet $RemoteUrl "HEAD:refs/heads/$Branch"
        if ($LASTEXITCODE -ne 0) {
            throw "Échec du push vers le dépôt du binôme $($Entry.binome)."
        }
    }
    finally {
        Pop-Location
        Remove-Item Env:GIT_CONFIG_COUNT, Env:GIT_CONFIG_KEY_0, Env:GIT_CONFIG_VALUE_0 -ErrorAction SilentlyContinue
        $token = $null
        Remove-Item -Path $workDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}

function Grant-PipelinePermission {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)][ValidateSet('endpoint', 'environment')][string]$ResourceType,
        [Parameter(Mandatory)][string]$ResourceId,
        [Parameter(Mandatory)][int]$PipelineId
    )

    if ($PSCmdlet.ShouldProcess("$ResourceType $ResourceId", "Autoriser le seul pipeline $PipelineId")) {
        Invoke-AzDevOpsRest -Organization $Organization -Area 'pipelinePermissions' -Resource 'pipelinePermissions' `
            -RouteParameters @("project=$Project", "resourceType=$ResourceType", "resourceId=$ResourceId") `
            -Method PATCH -ApiVersion '7.1-preview.1' `
            -Body @{ pipelines = @(@{ id = $PipelineId; authorized = $true }) } | Out-Null
    }
}

foreach ($binome in ($Binomes | Sort-Object)) {
    $entry = $configuration | Where-Object { $_.binome -eq $binome }
    if (-not $entry) {
        throw "Binôme $binome absent de $ConfigurationPath."
    }
    foreach ($required in @('serviceConnectionPlanId', 'serviceConnectionApplyId', 'environmentId')) {
        if ([string]::IsNullOrWhiteSpace($entry.$required)) {
            throw "Valeur $required manquante pour $binome : relancer Initialiser-Binomes.ps1 sans -WhatIf."
        }
    }

    $repositoryName = "$NamePrefix-$binome"
    $pipelineName = "$NamePrefix-$binome-infra"
    Write-Output "Dépôt et pipeline du binôme $binome."

    # 1. Dépôt.
    $repository = Invoke-AzCli -Arguments @('repos', 'show', '--repository', $repositoryName, '--organization', $Organization, '--project', $Project) -AllowFailure
    if (-not $repository -and $PSCmdlet.ShouldProcess($repositoryName, 'Créer le dépôt Azure Repos')) {
        $repository = Invoke-AzCli -Arguments @('repos', 'create', '--name', $repositoryName, '--organization', $Organization, '--project', $Project)
    }
    if ($repository -and -not $repository.defaultBranch) {
        Publish-Repository -Entry $entry -RemoteUrl $repository.remoteUrl
    }
    elseif ($repository) {
        Write-Verbose "Dépôt $repositoryName déjà alimenté ; contenu inchangé."
    }

    # 2. Définition de pipeline, sans première exécution.
    $pipeline = @(Invoke-AzCli -Arguments @('pipelines', 'list', '--name', $pipelineName, '--organization', $Organization, '--project', $Project)) | Select-Object -First 1
    if (-not $pipeline -and $repository -and $PSCmdlet.ShouldProcess($pipelineName, 'Enregistrer le pipeline sur pipelines/infra.yml')) {
        $pipeline = Invoke-AzCli -Arguments @(
            'pipelines', 'create',
            '--name', $pipelineName,
            '--repository', $repositoryName,
            '--repository-type', 'tfsgit',
            '--branch', $Branch,
            '--yml-path', 'pipelines/infra.yml',
            '--skip-first-run', 'true',
            '--organization', $Organization,
            '--project', $Project
        )
    }

    # 3. Autorisation limitée au seul pipeline du binôme.
    if ($pipeline) {
        Grant-PipelinePermission -ResourceType endpoint -ResourceId $entry.serviceConnectionPlanId -PipelineId $pipeline.id
        Grant-PipelinePermission -ResourceType endpoint -ResourceId $entry.serviceConnectionApplyId -PipelineId $pipeline.id
        Grant-PipelinePermission -ResourceType environment -ResourceId "$($entry.environmentId)" -PipelineId $pipeline.id
    }

    # 4. Politiques de branche : relecteur requis et validation du build.
    if ($repository -and $pipeline) {
        $policies = Invoke-AzCli -Arguments @('repos', 'policy', 'list', '--repository-id', $repository.id, '--branch', $Branch, '--organization', $Organization, '--project', $Project)
        $hasReviewer = @($policies | Where-Object { $_.type.displayName -eq 'Minimum number of reviewers' }).Count -gt 0
        $hasBuild = @($policies | Where-Object { $_.type.displayName -eq 'Build' }).Count -gt 0

        if (-not $hasReviewer -and $PSCmdlet.ShouldProcess("$repositoryName/$Branch", 'Exiger un relecteur (vote de l''auteur exclu)')) {
            Invoke-AzCli -Arguments @(
                'repos', 'policy', 'approver-count', 'create',
                '--repository-id', $repository.id,
                '--branch', $Branch,
                '--minimum-approver-count', '1',
                '--creator-vote-counts', 'false',
                '--allow-downvotes', 'false',
                '--reset-on-source-push', 'true',
                '--blocking', 'true',
                '--enabled', 'true',
                '--organization', $Organization,
                '--project', $Project
            ) | Out-Null
        }
        if (-not $hasBuild -and $PSCmdlet.ShouldProcess("$repositoryName/$Branch", 'Exiger la validation du build')) {
            Invoke-AzCli -Arguments @(
                'repos', 'policy', 'build', 'create',
                '--repository-id', $repository.id,
                '--branch', $Branch,
                '--build-definition-id', "$($pipeline.id)",
                '--display-name', 'Validation Terraform',
                '--manual-queue-only', 'false',
                '--queue-on-source-update-only', 'true',
                '--valid-duration', '720',
                '--blocking', 'true',
                '--enabled', 'true',
                '--organization', $Organization,
                '--project', $Project
            ) | Out-Null
        }
    }
}

Write-Output 'Dépôts prêts. Vérifier manuellement le contrôle de branche sur la connexion apply (voir README).'
