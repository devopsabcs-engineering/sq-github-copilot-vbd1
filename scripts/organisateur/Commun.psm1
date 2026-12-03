# Fonctions communes aux scripts organisateur de l'atelier 1.
# Aucune valeur d'environnement en dur : tout passe par paramètre.

Set-StrictMode -Version Latest

function Assert-AzCli {
    [CmdletBinding()]
    param()

    if (-not (Get-Command -Name 'az' -ErrorAction SilentlyContinue)) {
        throw "Azure CLI (az) est introuvable. Installez-la avant d'exécuter ce script."
    }
}

function Invoke-AzCli {
    <#
    .SYNOPSIS
    Exécute une commande Azure CLI et retourne la sortie JSON désérialisée.
    .DESCRIPTION
    Les arguments ne sont jamais affichés, car certains peuvent contenir des chemins de fichiers temporaires.
    Retourne $null quand la commande ne produit aucune sortie.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string[]]$Arguments,

        [switch]$AllowFailure
    )

    $output = & az @Arguments --only-show-errors --output json 2>&1
    $exitCode = $LASTEXITCODE

    if ($exitCode -ne 0) {
        if ($AllowFailure) {
            return $null
        }
        $message = ($output | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] } | ForEach-Object { $_.ToString() }) -join ' '
        throw "Échec de la commande az $($Arguments[0]) $($Arguments[1]) (code $exitCode). $message"
    }

    $text = ($output | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] }) -join [Environment]::NewLine
    if ([string]::IsNullOrWhiteSpace($text)) {
        return $null
    }
    return $text | ConvertFrom-Json -Depth 32
}

function Invoke-AzDevOpsRest {
    <#
    .SYNOPSIS
    Appelle l'API REST Azure DevOps via az devops invoke, avec un corps JSON écrit dans un fichier temporaire.
    .NOTES
    Zones, ressources et versions d'API : à valider en répétition (G4/G11).
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Organization,
        [Parameter(Mandatory)][string]$Area,
        [Parameter(Mandatory)][string]$Resource,
        [Parameter(Mandatory)][string[]]$RouteParameters,
        [Parameter(Mandatory)][ValidateSet('GET', 'POST', 'PATCH', 'PUT', 'DELETE')][string]$Method,
        [string]$ApiVersion = '7.1',
        [string[]]$QueryParameters,
        [object]$Body
    )

    $arguments = @(
        'devops', 'invoke',
        '--organization', $Organization,
        '--area', $Area,
        '--resource', $Resource,
        '--http-method', $Method,
        '--api-version', $ApiVersion,
        '--route-parameters'
    ) + $RouteParameters

    if ($QueryParameters) {
        $arguments += @('--query-parameters') + $QueryParameters
    }

    $bodyFile = $null
    try {
        if ($null -ne $Body) {
            $bodyFile = New-TemporaryFile
            $Body | ConvertTo-Json -Depth 16 | Set-Content -Path $bodyFile -Encoding utf8NoBOM
            $arguments += @('--in-file', $bodyFile.FullName)
        }
        return Invoke-AzCli -Arguments $arguments
    }
    finally {
        if ($bodyFile) {
            Remove-Item -Path $bodyFile -Force -ErrorAction SilentlyContinue
        }
    }
}

function Test-BinomeId {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Binome)

    return $Binome -match '^b[0-9]{2}$'
}

function Get-BinomeResourceGroupName {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Prefix,
        [Parameter(Mandatory)][string]$Binome
    )

    return "$Prefix-$Binome"
}

function Get-PeerBinome {
    <#
    .SYNOPSIS
    Retourne le binôme pair chargé d'approuver : liste circulaire (b01 -> b02, ..., dernier -> b01).
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Binome,
        [Parameter(Mandatory)][string[]]$AllBinomes
    )

    $sorted = @($AllBinomes | Sort-Object)
    if ($sorted.Count -lt 2) {
        throw "L'approbation croisée exige au moins deux binômes."
    }
    $index = [Array]::IndexOf($sorted, $Binome)
    return $sorted[($index + 1) % $sorted.Count]
}

Export-ModuleMember -Function Assert-AzCli, Invoke-AzCli, Invoke-AzDevOpsRest, Test-BinomeId, Get-BinomeResourceGroupName, Get-PeerBinome
