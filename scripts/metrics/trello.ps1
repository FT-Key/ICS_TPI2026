#Requires -Version 5.1
<#
.SYNOPSIS
    Extrae las metricas de proceso del tablero de Trello para el TP5 (Eje 2).

.DESCRIPTION
    A partir del historial de acciones de cada tarjeta (seccion "Actividad") calcula:
      - Velocity por sprint: SP comprometidos (todas las tarjetas del sprint) vs SP en Done,
        con el ratio de cumplimiento. Los SP se toman de la estimacion de Scrum for Trello
        (pluginData "estimation"); si la tarjeta no tiene pluginData, se usa la etiqueta "SP N".
      - Lead Time del tablero: fecha de entrada a Done - fecha de creacion. Media y mediana.
      - Tiempo en columnas de calidad: permanencia en "In Code Review" e "In QA" y su
        ratio sobre el cycle time (creacion -> Done).

    Los sprints se derivan de las etiquetas de TP del tablero:
      TP 2 -> Sprint 1, TP3 -> Sprint 2, TP4 -> Sprint 3, TP5 -> Sprint 4.

    Nota sobre la fecha de creacion: el tablero se creo copiando una plantilla, por lo que
    varias tarjetas no tienen accion createCard. En esos casos se decodifica el ObjectId
    de Trello (primeros 8 hex = segundos Unix), que es la fecha real de creacion del objeto.

    Requiere las variables de entorno TRELLO_API_KEY y TRELLO_TOKEN.

.PARAMETER BoardId
    Id del tablero.

.PARAMETER OutDir
    Carpeta donde se escribe el JSON con los resultados.

.EXAMPLE
    .\scripts\metrics\trello.ps1
#>
param(
    [string]$BoardId = '6a909599b5821284f96bb232',
    [string]$OutDir = 'docs/metrics',
    [string[]]$ReviewLists = @('In Code Review', 'In QA')
)

$ErrorActionPreference = 'Stop'

$key = $env:TRELLO_API_KEY
$token = $env:TRELLO_TOKEN
if ([string]::IsNullOrWhiteSpace($key) -or [string]::IsNullOrWhiteSpace($token)) {
    Write-Host 'Faltan TRELLO_API_KEY y/o TRELLO_TOKEN en el entorno.' -ForegroundColor Red
    exit 1
}

$base = 'https://api.trello.com/1'
$auth = "key=$key&token=$token"

function Get-Trello {
    param([string]$Path)
    $sep = if ($Path.Contains('?')) { '&' } else { '?' }
    $response = Invoke-WebRequest -Uri "$base/$Path$sep$auth" -UseBasicParsing
    $text = [System.Text.Encoding]::UTF8.GetString($response.RawContentStream.ToArray()).Trim()

    # Trello agrega a veces texto extra despues del JSON: se corta en el cierre del array.
    if ($text.StartsWith('[')) {
        $end = $text.LastIndexOf(']')
        if ($end -ge 0) { $text = $text.Substring(0, $end + 1) }
    }
    return ($text | ConvertFrom-Json)
}

function Get-CreatedFromId {
    # ObjectId de Trello/Mongo: los primeros 4 bytes son los segundos desde epoch.
    param([string]$Id)
    if ($Id.Length -lt 8) { return $null }
    try {
        $seconds = [Convert]::ToInt64($Id.Substring(0, 8), 16)
        $epoch = [datetime]::new(1970, 1, 1, 0, 0, 0, [System.DateTimeKind]::Utc)
        return $epoch.AddSeconds($seconds)
    } catch { return $null }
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

Write-Host "Tablero: $BoardId" -ForegroundColor Cyan

$lists = @(Get-Trello "boards/$BoardId/lists?fields=id,name")
$listName = @{}
foreach ($l in $lists) { $listName[$l.id] = $l.name }

$doneList = $lists | Where-Object { $_.name -match '^(Done|DONE|Hecho)$' } | Select-Object -First 1
if (-not $doneList) {
    Write-Host 'No se encontro la lista Done en el tablero.' -ForegroundColor Red
    exit 1
}

$cards = @(Get-Trello "boards/$BoardId/cards?filter=all&fields=id,name,idList,closed,labels,shortUrl&pluginData=true")
Write-Host ("Tarjetas: {0} | Listas: {1} | Done: {2}" -f $cards.Count, $lists.Count, $doneList.name) -ForegroundColor DarkGray

$reviewIds = @{}
foreach ($l in $lists) {
    if ($ReviewLists -contains $l.name) { $reviewIds[$l.id] = $l.name }
}

$sprintByLabel = @{
    'TP2' = 'Sprint 1'
    'TP3' = 'Sprint 2'
    'TP4' = 'Sprint 3'
    'TP5' = 'Sprint 4'
}

$rows = @()
$i = 0
$sinCreateCard = 0
foreach ($card in $cards) {
    $i++
    Write-Progress -Activity 'Leyendo historial de tarjetas' -Status $card.name -PercentComplete (($i / $cards.Count) * 100)

    $actions = @(Get-Trello "cards/$($card.id)/actions?filter=createCard,updateCard&limit=1000" | Sort-Object { [datetime]$_.date })

    $createdAt = $null
    foreach ($a in $actions) {
        if ($a.type -eq 'createCard') { $createdAt = [datetime]$a.date; break }
    }
    if ($null -eq $createdAt) {
        $createdAt = Get-CreatedFromId $card.id
        if ($createdAt) { $sinCreateCard++ }
    }
    if ($null -eq $createdAt) { continue }

    $doneAt = $null
    $qualityHours = 0.0
    $enteredAt = @{}

    foreach ($a in $actions) {
        if ($a.type -ne 'updateCard' -or -not $a.data.listBefore -or -not $a.data.listAfter) { continue }
        $from = $a.data.listBefore.id
        $to = $a.data.listAfter.id
        $when = [datetime]$a.date

        if ($enteredAt.ContainsKey($from)) {
            if ($reviewIds.ContainsKey($from)) {
                $qualityHours += ($when - $enteredAt[$from]).TotalHours
            }
            $enteredAt.Remove($from)
        }
        if (-not $enteredAt.ContainsKey($to)) { $enteredAt[$to] = $when }

        if ($to -eq $doneList.id -and $null -eq $doneAt) { $doneAt = $when }
    }

    foreach ($openList in @($enteredAt.Keys)) {
        if ($reviewIds.ContainsKey($openList)) {
            $qualityHours += ((Get-Date) - $enteredAt[$openList]).TotalHours
        }
    }

    $labels = @($card.labels | ForEach-Object { $_.name })
    $sprint = $null
    foreach ($label in $labels) {
        $norm = ($label -replace '\s+', '').ToUpperInvariant()
        if ($sprintByLabel.ContainsKey($norm)) { $sprint = $sprintByLabel[$norm]; break }
    }

    # Estimacion Scrum-for-Trello (pluginData) con fallback a la etiqueta "SP N".
    $sp = $null
    if ($card.pluginData) {
        $pd = $card.pluginData | Where-Object { $_.idPlugin -eq '6149d0e943dc0e6daef7e28f' } | Select-Object -First 1
        if ($pd) {
            try {
                $est = ($pd.value | ConvertFrom-Json).estimation
                if ($null -ne $est -and "$est" -ne '') { $sp = [double]$est }
            } catch { }
        }
    }
    if ($null -eq $sp) {
        $labelSp = 0
        foreach ($label in $labels) {
            if ($label -match '^SP\s*(\d+)') { $labelSp += [int]$Matches[1] }
        }
        if ($labelSp -gt 0) { $sp = [double]$labelSp }
    }
    if ($null -eq $sp) { $sp = 0 }

    $leadHours = $null
    if ($doneAt) {
        $cycle = ($doneAt - $createdAt).TotalHours
        if ($cycle -ge 0) { $leadHours = $cycle }
    }

    $rows += [pscustomobject]@{
        id           = $card.id
        tarjeta      = $card.name
        sprint       = $sprint
        sp           = $sp
        listaActual  = $listName[$card.idList]
        enDone       = ($card.idList -eq $doneList.id)
        creada       = $createdAt.ToString('yyyy-MM-dd HH:mm')
        done         = if ($doneAt) { $doneAt.ToString('yyyy-MM-dd HH:mm') } else { $null }
        leadHoras    = if ($leadHours) { [math]::Round($leadHours, 2) } else { $null }
        calidadHoras = [math]::Round($qualityHours, 2)
        ratioCalidad = if ($leadHours -and $leadHours -gt 0) { [math]::Round(($qualityHours / $leadHours) * 100, 1) } else { $null }
    }
}
Write-Progress -Activity 'Leyendo historial de tarjetas' -Completed

# Las metricas se calculan sobre las tarjetas del equipo (con etiqueta de sprint).
$delEquipo = @($rows | Where-Object { $_.sprint })

# --- Velocity por sprint -----------------------------------------------------
$sprintBlocks = @()
foreach ($sprintName in @('Sprint 1', 'Sprint 2', 'Sprint 3', 'Sprint 4')) {
    $items = @($delEquipo | Where-Object { $_.sprint -eq $sprintName })
    if ($items.Count -eq 0) { continue }
    $spTotal = ($items | Measure-Object -Property sp -Sum).Sum
    $spDone = ($items | Where-Object { $_.enDone } | Measure-Object -Property sp -Sum).Sum
    $sinSp = @($items | Where-Object { $_.sp -eq 0 }).Count
    $sprintBlocks += [pscustomobject]@{
        sprint            = $sprintName
        tarjetas          = $items.Count
        tarjetasSinSp     = $sinSp
        spComprometidos   = [math]::Round([double]$spTotal, 1)
        spCompletados     = [math]::Round([double]$spDone, 1)
        velocity          = [math]::Round([double]$spDone, 1)
        ratioCumplimiento = if ($spTotal -gt 0) { [math]::Round(($spDone / [double]$spTotal) * 100, 1) } else { $null }
    }
}

# --- Lead time y tiempos de calidad -----------------------------------------
$conDone = @($delEquipo | Where-Object { $null -ne $_.leadHoras })
$leadValues = @($conDone | ForEach-Object { [double]$_.leadHoras })
$qualityHoursValues = @($conDone | ForEach-Object { [double]$_.calidadHoras })
$qualityValues = @($conDone | Where-Object { $null -ne $_.ratioCalidad } | ForEach-Object { [double]$_.ratioCalidad })

$leadBlock = [pscustomobject]@{
    muestra     = $leadValues.Count
    mediaHs     = Get-Mean $leadValues
    medianaHs   = Get-Median $leadValues
    mediaDias   = if ($leadValues.Count) { [math]::Round((Get-Mean $leadValues) / 24, 2) } else { $null }
    medianaDias = if ($leadValues.Count) { [math]::Round((Get-Median $leadValues) / 24, 2) } else { $null }
}

$qualityBlock = [pscustomobject]@{
    muestra        = $qualityValues.Count
    mediaHoras     = Get-Mean $qualityHoursValues
    medianaHoras   = Get-Median $qualityHoursValues
    ratioMedio     = Get-Mean $qualityValues
    ratioMediana   = Get-Median $qualityValues
    superaUmbral40 = @($qualityValues | Where-Object { $_ -gt 40 }).Count
}

# Subconjunto que efectivamente uso las columnas de calidad: varias tarjetas
# pasan de la lista de sprint a Done sin recorrer "In Code Review" / "In QA",
# y esas filas con 0 h arrastran la mediana del tablero a practicamente 0.
$conRevision = @($conDone | Where-Object { [double]$_.calidadHoras -gt 0 })
$revisionHoursValues = @($conRevision | ForEach-Object { [double]$_.calidadHoras })
$revisionRatioValues = @($conRevision | Where-Object { $null -ne $_.ratioCalidad } | ForEach-Object { [double]$_.ratioCalidad })

$reviewBlock = [pscustomobject]@{
    muestra      = $conRevision.Count
    mediaHoras   = Get-Mean $revisionHoursValues
    medianaHoras = Get-Median $revisionHoursValues
    ratioMedio   = Get-Mean $revisionRatioValues
    ratioMediana = Get-Median $revisionRatioValues
}

# El Sprint 4 se cerro en bloque: sus 9 tarjetas comparten el timestamp de Done y
# por lo tanto el mismo Lead Time, y no registran paso por Review/QA. Ese cierre
# administrativo mueve los agregados del tablero, asi que se mide tambien el
# proceso sin el, que es la lectura representativa de los sprints cerrados.
$sinCierre = @($conDone | Where-Object { $_.sprint -ne 'Sprint 4' })
$sinCierreLead = @($sinCierre | ForEach-Object { [double]$_.leadHoras })
$sinCierreQualityHours = @($sinCierre | ForEach-Object { [double]$_.calidadHoras })
$sinCierreQualityRatio = @($sinCierre | Where-Object { $null -ne $_.ratioCalidad } | ForEach-Object { [double]$_.ratioCalidad })

$sinCierreBlock = [pscustomobject]@{
    muestra             = $sinCierre.Count
    leadMediaHs         = Get-Mean $sinCierreLead
    leadMedianaHs       = Get-Median $sinCierreLead
    leadMediaDias       = if ($sinCierreLead.Count) { [math]::Round((Get-Mean $sinCierreLead) / 24, 2) } else { $null }
    leadMedianaDias     = if ($sinCierreLead.Count) { [math]::Round((Get-Median $sinCierreLead) / 24, 2) } else { $null }
    calidadMediaHoras   = Get-Mean $sinCierreQualityHours
    calidadMedianaHoras = Get-Median $sinCierreQualityHours
    ratioMedio          = Get-Mean $sinCierreQualityRatio
    ratioMediana        = Get-Median $sinCierreQualityRatio
    superaUmbral40      = @($sinCierreQualityRatio | Where-Object { $_ -gt 40 }).Count
}

$result = [pscustomobject]@{
    generadoEn                  = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
    tablero                     = $BoardId
    tarjetasTotales             = $rows.Count
    tarjetasDelEquipo           = $delEquipo.Count
    tarjetasSinAccionCreateCard = $sinCreateCard
    velocity                    = $sprintBlocks
    leadTime                    = $leadBlock
    calidad                     = $qualityBlock
    calidadConRevision          = $reviewBlock
    sinCierreEnBloque           = $sinCierreBlock
    tarjetas                    = $rows
}

if (-not (Test-Path $OutDir)) { New-Item -ItemType Directory -Path $OutDir -Force | Out-Null }
$jsonPath = Join-Path $OutDir 'trello.json'
$result | ConvertTo-Json -Depth 6 | Set-Content -Path $jsonPath -Encoding UTF8

Write-Host ''
Write-Host '=== Velocity por sprint ===' -ForegroundColor Green
$sprintBlocks | ForEach-Object {
    Write-Host ("{0}: {1} tarjetas | SP comprometidos {2} | SP en Done {3} | ratio {4}% | sin SP: {5}" -f `
            $_.sprint, $_.tarjetas, $_.spComprometidos, $_.spCompletados, $_.ratioCumplimiento, $_.tarjetasSinSp)
}

Write-Host ''
Write-Host '=== Lead time del tablero (creacion -> Done) ===' -ForegroundColor Green
Write-Host ("N={0} | media {1:N2} dias | mediana {2:N2} dias" -f $leadBlock.muestra, $leadBlock.mediaDias, $leadBlock.medianaDias)

Write-Host ''
Write-Host '=== Tiempo en Review + QA ===' -ForegroundColor Green
Write-Host ("N={0} | media {1:N1} h | mediana {2:N1} h | ratio medio {3:N1}% | tarjetas > 40%: {4}" -f `
        $qualityBlock.muestra, $qualityBlock.mediaHoras, $qualityBlock.medianaHoras, $qualityBlock.ratioMedio, $qualityBlock.superaUmbral40)
Write-Host ("  Solo tarjetas que pasaron por Review/QA: N={0} | media {1:N1} h | mediana {2:N2} h | ratio medio {3:N1}% | ratio mediana {4:N1}%" -f `
        $reviewBlock.muestra, $reviewBlock.mediaHoras, $reviewBlock.medianaHoras, $reviewBlock.ratioMedio, $reviewBlock.ratioMediana)

Write-Host ''
Write-Host '=== Proceso sin el cierre en bloque del Sprint 4 ===' -ForegroundColor Green
Write-Host ("N={0} | Lead Time media {1:N2} dias | mediana {2:N2} dias | Review+QA media {3:N1} h | mediana {4:N2} h | ratio medio {5:N1}% | tarjetas > 40%: {6}" -f `
        $sinCierreBlock.muestra, $sinCierreBlock.leadMediaDias, $sinCierreBlock.leadMedianaDias, $sinCierreBlock.calidadMediaHoras, $sinCierreBlock.calidadMedianaHoras, $sinCierreBlock.ratioMedio, $sinCierreBlock.superaUmbral40)

Write-Host ''
Write-Host ("Tarjetas sin accion createCard (fecha derivada del id): {0}" -f $sinCreateCard) -ForegroundColor DarkGray
Write-Host "JSON escrito en: $jsonPath" -ForegroundColor DarkGray
