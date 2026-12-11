#Requires -Version 5.1
<#
.SYNOPSIS
    Calcula las metricas DORA del TP5 (Eje 3) desde el historial de GitHub Actions.

.DESCRIPTION
    Calcula:
      - Deployment Frequency (DF): deploys exitosos del workflow de despliegue por semana,
        sobre la ventana de observacion (primer despliegue -> hoy).
      - Change Lead Time (CLT): deploy exitoso - primer commit del PR, en horas. Mediana.
      - Mean Time To Restore (MTTR): siguiente run verde - run en rojo del mismo workflow.
        Se reporta separado para main (produccion) y para PRs, con el N de cada uno.
      - Change Failure Rate (CFR): deploys fallidos / deploys totales (metrica extra).

    Requiere gh autenticado con permiso de lectura sobre el repositorio.

.PARAMETER Repo
    Repositorio en formato owner/name.

.PARAMETER DeployWorkflow
    Archivo del workflow de despliegue.

.PARAMETER ProductionBranch
    Rama que representa produccion para el corte de MTTR.

.PARAMETER OutDir
    Carpeta donde se escribe el JSON con los resultados.

.EXAMPLE
    .\scripts\metrics\dora.ps1
#>
param(
    [string]$Repo = 'FT-Key/ICS_TPI2026',
    [string]$DeployWorkflow = 'deploy.yml',
    [string]$ProductionBranch = 'main',
    [string]$OutDir = 'docs/metrics'
)

$ErrorActionPreference = 'Stop'

function Get-GhJson {
    param([string[]]$Arguments)
    $raw = & gh @Arguments 2>$null
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($raw)) { return $null }
    return ($raw | ConvertFrom-Json)
}

function ConvertTo-DateTime {
    param($Value)
    if ($null -eq $Value) { return $null }
    return [datetime]::Parse($Value, [System.Globalization.CultureInfo]::InvariantCulture, [System.Globalization.DateTimeStyles]::AdjustToUniversal)
}

function Get-Median {
    param([double[]]$Values)
    if (-not $Values -or $Values.Count -eq 0) { return $null }
    $sorted = @($Values | Sort-Object)
    $mid = [int][math]::Floor($sorted.Count / 2)
    if ($sorted.Count % 2 -eq 1) { return [double]$sorted[$mid] }
    return [double](($sorted[$mid - 1] + $sorted[$mid]) / 2)
}

function Get-Mean {
    param([double[]]$Values)
    if (-not $Values -or $Values.Count -eq 0) { return $null }
    return [double](($Values | Measure-Object -Average).Average)
}

function Format-Hours {
    param($Hours)
    if ($null -eq $Hours) { return 'n/d' }
    if ($Hours -ge 48) { return ('{0:N1} dias' -f ($Hours / 24)) }
    if ($Hours -ge 1) { return ('{0:N1} h' -f $Hours) }
    return ('{0:N0} min' -f ($Hours * 60))
}

# Categorizacion segun la tabla de la guia TP5 (Acelerate/DORA).
function Get-DfCategory([double]$Value) {
    if ($Value -ge 7) { return 'Elite (varios por dia)' }
    if ($Value -ge 0.25) { return 'High (1/semana a 1/mes)' }
    if ($Value -ge 0.058) { return 'Medium (1/mes a 1/trimestre)' }
    return 'Low (< 1/mes)'
}

function Get-CltCategory($Hours) {
    if ($null -eq $Hours) { return 'n/d' }
    if ($Hours -lt 1) { return 'Elite (< 1 h)' }
    if ($Hours -lt 24) { return 'Elite/High (< 1 dia; la guia no cubre el intervalo 1 h - 1 dia)' }
    if ($Hours -lt 168) { return 'High (1 dia a 1 semana)' }
    if ($Hours -lt 720) { return 'Medium (1 semana a 1 mes)' }
    return 'Low (> 1 mes)'
}

function Get-MttrCategory($Hours) {
    if ($null -eq $Hours) { return 'n/d' }
    if ($Hours -lt 1) { return 'Elite (< 1 h)' }
    if ($Hours -lt 24) { return 'High (< 1 dia)' }
    if ($Hours -lt 168) { return 'Medium (< 1 semana)' }
    return 'Low (> 1 semana)'
}

Write-Host "Repositorio: $Repo | workflow: $DeployWorkflow" -ForegroundColor Cyan

# --- Runs de despliegue (todas las ramas: todas desplegaron al hosting) ------
$deployRuns = Get-GhJson @(
    'run', 'list', '--repo', $Repo, '--workflow', $DeployWorkflow, '--limit', '200',
    '--json', 'databaseId,displayTitle,conclusion,status,createdAt,updatedAt,headSha,headBranch,event'
)
if (-not $deployRuns) {
    Write-Host 'No se encontraron ejecuciones del workflow de despliegue.' -ForegroundColor Yellow
    exit 1
}

$deployRuns = @($deployRuns | Where-Object { $_.status -eq 'completed' } | Sort-Object { ConvertTo-DateTime $_.createdAt })
$ok = @($deployRuns | Where-Object { $_.conclusion -eq 'success' })
$ko = @($deployRuns | Where-Object { $_.conclusion -ne 'success' })

$firstAt = ConvertTo-DateTime $deployRuns[0].createdAt
$lastAt = ConvertTo-DateTime $deployRuns[$deployRuns.Count - 1].updatedAt
$now = (Get-Date).ToUniversalTime()

$observationDays = [math]::Max(($now - $firstAt).TotalDays, 1.0)
$activeDays = [math]::Max(($lastAt - $firstAt).TotalDays, 1.0)
$observationWeeks = $observationDays / 7.0
$activeWeeks = $activeDays / 7.0

$df = $ok.Count / $observationWeeks
$dfActive = $ok.Count / $activeWeeks
$cfr = if ($deployRuns.Count -gt 0) { ($ko.Count / [double]$deployRuns.Count) * 100 } else { 0 }

# --- Change Lead Time --------------------------------------------------------
$leadTimes = @()
foreach ($run in $ok) {
    $prs = Get-GhJson @('api', "repos/$Repo/commits/$($run.headSha)/pulls")
    if (-not $prs) { continue }
    $pr = @($prs)[0]
    $detail = Get-GhJson @('pr', 'view', "$($pr.number)", '--repo', $Repo, '--json', 'commits')
    if (-not $detail -or -not $detail.commits) { continue }

    $dates = @($detail.commits | ForEach-Object { ConvertTo-DateTime $_.committedDate } | Sort-Object)
    if ($dates.Count -eq 0) { continue }

    $deployedAt = ConvertTo-DateTime $run.updatedAt
    $leadTimes += [pscustomobject]@{
        Pr     = $pr.number
        Rama   = $run.headBranch
        Deploy = $deployedAt.ToString('yyyy-MM-dd HH:mm')
        Horas  = [math]::Round(($deployedAt - $dates[0]).TotalHours, 2)
    }
}

$cltValues = @($leadTimes | ForEach-Object { [double]$_.Horas })
$cltMedian = Get-Median $cltValues
$cltMean = Get-Mean $cltValues

# --- MTTR --------------------------------------------------------------------
# Un rojo se restablece con el primer run verde del mismo workflow y la misma rama.
$pipelineRuns = Get-GhJson @(
    'run', 'list', '--repo', $Repo, '--limit', '300',
    '--json', 'databaseId,workflowName,conclusion,status,updatedAt,headBranch,event'
)
$restores = @()
if ($pipelineRuns) {
    $completed = @($pipelineRuns | Where-Object { $_.status -eq 'completed' } |
        Sort-Object { ConvertTo-DateTime $_.updatedAt })

    $failures = @($completed | Where-Object { $_.conclusion -eq 'failure' })
    foreach ($failure in $failures) {
        $failedAt = ConvertTo-DateTime $failure.updatedAt
        $green = $completed | Where-Object {
            $_.workflowName -eq $failure.workflowName -and
            $_.headBranch -eq $failure.headBranch -and
            $_.conclusion -eq 'success' -and
            (ConvertTo-DateTime $_.updatedAt) -gt $failedAt
        } | Select-Object -First 1

        if (-not $green) { continue }
        $restoredAt = ConvertTo-DateTime $green.updatedAt
        $scope = if ($failure.headBranch -eq $ProductionBranch) { 'main' } else { 'pull-request' }
        $restores += [pscustomobject]@{
            Ambito   = $scope
            Workflow = $failure.workflowName
            Rama     = $failure.headBranch
            Fallo    = $failedAt.ToString('yyyy-MM-dd HH:mm')
            Verde    = $restoredAt.ToString('yyyy-MM-dd HH:mm')
            Horas    = [math]::Round(($restoredAt - $failedAt).TotalHours, 3)
        }
    }
}

function Get-MttrBlock {
    param([object[]]$Items)
    $values = @($Items | ForEach-Object { [double]$_.Horas })
    return [pscustomobject]@{
        muestra   = $values.Count
        medianaHs = Get-Median $values
        mediaHs   = Get-Mean $values
        categoria = Get-MttrCategory (Get-Median $values)
    }
}

$mttrMain = Get-MttrBlock @($restores | Where-Object { $_.Ambito -eq 'main' })
$mttrPr = Get-MttrBlock @($restores | Where-Object { $_.Ambito -eq 'pull-request' })
$mttrAll = Get-MttrBlock $restores

# --- Salida ------------------------------------------------------------------
$result = [pscustomobject]@{
    generadoEn  = $now.ToString('yyyy-MM-ddTHH:mm:ssZ')
    repositorio = $Repo
    deploymentFrequency = [pscustomobject]@{
        exitosos              = $ok.Count
        total                 = $deployRuns.Count
        primerDeploy          = $firstAt.ToString('yyyy-MM-dd')
        ultimoDeploy          = $lastAt.ToString('yyyy-MM-dd')
        ventanaObservacionDias = [math]::Round($observationDays, 1)
        porSemana             = [math]::Round($df, 2)
        porSemanaVentanaActiva = [math]::Round($dfActive, 2)
        categoria             = Get-DfCategory $df
    }
    changeLeadTime = [pscustomobject]@{
        muestra   = $cltValues.Count
        medianaHs = $cltMedian
        mediaHs   = $cltMean
        categoria = Get-CltCategory $cltMedian
        detalle   = $leadTimes
    }
    timeToRestore = [pscustomobject]@{
        main          = $mttrMain
        pullRequest   = $mttrPr
        global        = $mttrAll
        detalle       = $restores
    }
    changeFailureRate = [pscustomobject]@{
        fallidos   = $ko.Count
        total      = $deployRuns.Count
        porcentaje = [math]::Round($cfr, 1)
    }
}

if (-not (Test-Path $OutDir)) { New-Item -ItemType Directory -Path $OutDir -Force | Out-Null }
$jsonPath = Join-Path $OutDir 'dora.json'
$result | ConvertTo-Json -Depth 6 | Set-Content -Path $jsonPath -Encoding UTF8

Write-Host ''
Write-Host '=== Metricas DORA ===' -ForegroundColor Green
Write-Host ("Ventana de observacion : {0:N0} dias (primer deploy {1} -> hoy)" -f $observationDays, $firstAt.ToString('yyyy-MM-dd'))
Write-Host ("Deploys                : {0} exitosos de {1} (ultimo: {2})" -f $ok.Count, $deployRuns.Count, $lastAt.ToString('yyyy-MM-dd'))
Write-Host ''
Write-Host ("Deployment Frequency : {0:N2}/semana observada | {1:N2}/semana en ventana activa -> {2}" -f $df, $dfActive, $result.deploymentFrequency.categoria)
Write-Host ("Change Lead Time     : mediana {0} (media {1}, N={2}) -> {3}" -f (Format-Hours $cltMedian), (Format-Hours $cltMean), $cltValues.Count, $result.changeLeadTime.categoria)
Write-Host ("MTTR main            : mediana {0} (N={1}) -> {2}" -f (Format-Hours $mttrMain.medianaHs), $mttrMain.muestra, $mttrMain.categoria)
Write-Host ("MTTR pull requests   : mediana {0} (N={1}) -> {2}" -f (Format-Hours $mttrPr.medianaHs), $mttrPr.muestra, $mttrPr.categoria)
Write-Host ("MTTR global          : mediana {0} (N={1})" -f (Format-Hours $mttrAll.medianaHs), $mttrAll.muestra)
Write-Host ("Change Failure Rate  : {0:N1}% ({1}/{2})" -f $cfr, $ko.Count, $deployRuns.Count)
Write-Host ''
Write-Host "JSON escrito en: $jsonPath" -ForegroundColor DarkGray
