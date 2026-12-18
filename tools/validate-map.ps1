[CmdletBinding()]
param(
    [string]$WorldTool,
    [string]$CustomMapDirectory,
    [string[]]$CustomMaps,
    [string]$ReportDirectory,
    [string]$BaselineTag,
    [switch]$SkipComparison,
    [switch]$StrictComparison
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot

$Project = Join-Path $Root "data-otservbr-global/world/otservbr.world.json"
$MainMap = Join-Path $Root "data-otservbr-global/world/otservbr.otbm"
$Items = Join-Path $Root "data/items/items.xml"

if (-not $CustomMapDirectory) {
    $CustomMapDirectory = Join-Path $Root "data-otservbr-global/world/custom"
}

if (-not $ReportDirectory) {
    $ReportDirectory = Join-Path $Root "artifacts/world-validation"
}

if (-not $WorldTool) {
    $WorldTool = Join-Path $Root "artifacts/tools/world-tool.exe"

    if (-not (Test-Path -LiteralPath $WorldTool)) {
        $WorldTool = $env:WORLD_TOOL_PATH
    }
}

function Write-Pass {
    param([string]$Message)
    Write-Host "[PASS] $Message" -ForegroundColor Green
}

function Write-Fail {
    param([string]$Message)
    Write-Host "[FAIL] $Message" -ForegroundColor Red
}

function Write-Info {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor Cyan
}

function Format-Position {
    param($Position)
    return "$($Position.x), $($Position.y), $($Position.z)"
}

function Invoke-WorldTool {
    param(
        [string[]]$Arguments,
        [string]$ReportName
    )

    $ReportFile = Join-Path $ReportDirectory "$ReportName.json"
    $ErrorFile = Join-Path $ReportDirectory "$ReportName.stderr.log"

    $Output = & $WorldTool @Arguments 2> $ErrorFile
    $ExitCode = $LASTEXITCODE

    $Json = $Output -join "`n"

    [System.IO.File]::WriteAllText(
        $ReportFile,
        $Json,
        [System.Text.UTF8Encoding]::new($false)
    )

    if ($ExitCode -ne 0) {
        throw "world-tool failed (exit $ExitCode). See $ReportFile and $ErrorFile"
    }

    return ($Json | ConvertFrom-Json)
}

$Timer = [System.Diagnostics.Stopwatch]::StartNew()
$Owners = @{}
$Conflicts = New-Object System.Collections.Generic.List[object]

function Add-UidOwner {
    param(
        [int]$Uid,
        [string]$Source,
        [string]$Identity,
        [string]$Position,
        [int]$ItemId
    )

    if ($Uid -eq 0) {
        return
    }

    $Owner = [PSCustomObject]@{
        uid      = $Uid
        source   = $Source
        identity = $Identity
        position = $Position
        itemId   = $ItemId
    }

    if ($Owners.ContainsKey($Uid)) {
        $Conflicts.Add([PSCustomObject]@{
            uid    = $Uid
            first  = $Owners[$Uid]
            second = $Owner
        })
    }
    else {
        $Owners[$Uid] = $Owner
    }
}

Push-Location $Root

try {
    Write-Host ""
    Write-Host "========================================"
    Write-Host " CANARY WORLD MAP VALIDATION"
    Write-Host "========================================"
    Write-Host ""

    if (-not $WorldTool -or
        -not (Test-Path -LiteralPath $WorldTool -PathType Leaf)) {
        throw "world-tool.exe not found."
    }

    $WorldTool = (Resolve-Path -LiteralPath $WorldTool).Path

    foreach ($File in @($Project, $MainMap, $Items)) {
        if (-not (Test-Path -LiteralPath $File -PathType Leaf)) {
            throw "Required file not found: $File"
        }
    }

    New-Item -ItemType Directory -Force `
        -Path $ReportDirectory | Out-Null

    $ReportDirectory = (
        Resolve-Path -LiteralPath $ReportDirectory
    ).Path

    foreach ($Name in @("map-revision-comparison.json", "baseline-identifiers.json", "current-identifiers.json")) {
        $OldReport = Join-Path $ReportDirectory $Name
        if (Test-Path -LiteralPath $OldReport) { Remove-Item -LiteralPath $OldReport -Force }
    }
    $InitialMapHash = (Get-FileHash -LiteralPath $MainMap -Algorithm SHA256).Hash
    Write-Pass "Required files and world-tool available"

    # Validate the main map and resolve world-layer identifiers.

    Write-Info "Validating main map and world layers..."

    $Validation = Invoke-WorldTool `
        -Arguments @(
            "validate",
            $Project,
            "--map", $MainMap,
            "--items", $Items
        ) `
        -ReportName "main-world-validation"

    if ($Validation.valid -ne $true) {
        throw "Native world validation did not pass."
    }

    if ($Validation.effective.mode -ne "world") {
        throw "Unexpected effective world mode."
    }

    if ($Validation.effective.uidComplete -ne $true) {
        throw "Native effective UID resolution is incomplete."
    }

    Write-Pass "Main map and world selectors"
    Write-Pass "World objects: $($Validation.objects)"
    Write-Pass "Tiles scanned: $($Validation.tilesScanned)"
    Write-Pass "Items scanned: $($Validation.itemsScanned)"

    $MainUidCount = 0

    foreach ($Instance in $Validation.effective.instances) {
        $Uid = $Instance.uid.effective

        if ($null -eq $Uid) {
            if ($Instance.uid.confidence -ne "proven") {
                throw "Unresolved effective UID encountered."
            }
            continue
        }

        if ([int]$Uid -eq 0) {
            continue
        }

        if ($Instance.uid.confidence -ne "proven") {
            throw "Unproven effective UID: $Uid"
        }

        $Identity = $Instance.object

        if (-not $Identity) {
            $Identity = "Base item $($Instance.key)"
        }

        Add-UidOwner `
            -Uid ([int]$Uid) `
            -Source "Main map / World" `
            -Identity $Identity `
            -Position (Format-Position $Instance.position) `
            -ItemId $Instance.itemId

        $MainUidCount++
    }

    Write-Pass "Effective main/world UIDs: $MainUidCount"

    # Discover custom overlays using Canary's directory rules.

    if ($PSBoundParameters.ContainsKey("CustomMaps")) {
        $Maps = @(
            foreach ($Path in $CustomMaps) {
                Get-Item -LiteralPath $Path
            }
        )

        Write-Info "Using explicit custom map selection"
    }
    else {
        if (-not (Test-Path -LiteralPath $CustomMapDirectory -PathType Container)) {
            throw "Custom map directory not found."
        }

        $Maps = @(
            Get-ChildItem `
                -LiteralPath $CustomMapDirectory `
                -File |
                Where-Object {
                    $_.Extension -ceq ".otbm" -and
                    -not $_.Name.StartsWith("#")
                } |
                Sort-Object Name
        )
    }

    if ($Maps.Count -gt 50) {
        throw "More than 50 custom maps found. Runtime selection cannot be guaranteed."
    }

    Write-Info "Custom overlays: $($Maps.Count)"

    $OverlayIndex = 0
    $CustomUidCount = 0

    foreach ($Map in $Maps) {
        $OverlayIndex++

        if ($Map.PSIsContainer -or $Map.Extension -cne ".otbm") {
            throw "Invalid custom map: $($Map.FullName)"
        }

        if ($Map.FullName -eq $MainMap) {
            throw "Main map selected as a custom overlay."
        }

        Write-Info "Inspecting $($Map.Name)..."

        $Inspection = Invoke-WorldTool `
            -Arguments @(
                "inspect-identifiers",
                "--map", $Map.FullName,
                "--items", $Items
            ) `
            -ReportName "overlay-$OverlayIndex-identifiers"

        if ($null -eq $Inspection.PSObject.Properties["identifiers"]) {
            throw "Invalid identifier report for $($Map.Name)"
        }

        $MapUidCount = 0

        foreach ($Item in $Inspection.identifiers) {
            if ([int]$Item.uid -eq 0) {
                continue
            }

            Add-UidOwner `
                -Uid ([int]$Item.uid) `
                -Source $Map.FullName `
                -Identity "Base item $($Item.key)" `
                -Position (Format-Position $Item.position) `
                -ItemId $Item.itemId

            $MapUidCount++
            $CustomUidCount++
        }

        Write-Pass "$($Map.Name): $MapUidCount UIDs"
    }

    # Save the complete UID ownership and conflict reports.

    $OwnerReport = Join-Path $ReportDirectory "uid-owners.json"
    $ConflictReport = Join-Path $ReportDirectory "uid-conflicts.json"

    $OwnerList = @(
        $Owners.Values | Sort-Object uid
    )

    ConvertTo-Json -InputObject $OwnerList -Depth 10 |
        Set-Content -LiteralPath $OwnerReport -Encoding UTF8

    ConvertTo-Json -InputObject ($Conflicts.ToArray()) -Depth 10 |
        Set-Content -LiteralPath $ConflictReport -Encoding UTF8

    Write-Host ""
    Write-Host "===== EFFECTIVE UID COLLISIONS ====="

    if ($Conflicts.Count -gt 0) {
        foreach ($Conflict in $Conflicts) {
            Write-Fail "Duplicate effective UID $($Conflict.uid)"

            Write-Host "  First owner:"
            Write-Host "    Source: $($Conflict.first.source)"
            Write-Host "    Object: $($Conflict.first.identity)"
            Write-Host "    Position: $($Conflict.first.position)"
            Write-Host "    Item ID: $($Conflict.first.itemId)"

            Write-Host "  Second owner:"
            Write-Host "    Source: $($Conflict.second.source)"
            Write-Host "    Object: $($Conflict.second.identity)"
            Write-Host "    Position: $($Conflict.second.position)"
            Write-Host "    Item ID: $($Conflict.second.itemId)"
            Write-Host ""
        }

        throw "$($Conflicts.Count) potential effective UID collision(s) detected."
    }

    if ($SkipComparison -and ($StrictComparison -or $BaselineTag)) {
        throw "SkipComparison cannot be combined with BaselineTag or StrictComparison."
    }

    if ((Get-FileHash -LiteralPath $MainMap -Algorithm SHA256).Hash -ne $InitialMapHash) { throw "Main map changed during validation." }
    Write-Pass "No cross-map UID collisions detected"
    if (-not $SkipComparison) {
        Import-Module `
            (Join-Path $PSScriptRoot "map-comparison.psm1") `
            -Force -ErrorAction Stop

        Invoke-MapRevisionComparison `
            -Root $Root `
            -WorldTool $WorldTool `
            -MainMap $MainMap `
            -Items $Items `
            -ReportDirectory $ReportDirectory `
            -BaselineTag $BaselineTag `
            -Validation $Validation `
            -StrictComparison:$StrictComparison
    }
    else {
        Write-Info "Map revision comparison skipped"
    }
    Write-Host ""
    Write-Host "===== VALIDATION SUMMARY ====="

    Write-Pass "World objects: $($Validation.objects)"
    Write-Pass "Main/world UIDs: $MainUidCount"
    Write-Pass "Custom map UIDs: $CustomUidCount"
    Write-Pass "Custom maps inspected: $($Maps.Count)"
    Write-Pass "UID collisions: 0"

    Write-Host ""
    Write-Host "OFFLINE WORLD VALIDATION PASSED" -ForegroundColor Green
    Write-Host "Reports: $ReportDirectory"
    Write-Host "Elapsed: $([math]::Round($Timer.Elapsed.TotalSeconds, 2)) seconds"
    Write-Host ""

    exit 0
}
catch {
    Write-Host ""
    Write-Fail $_.Exception.Message

    Write-Host ""
    Write-Host "OFFLINE WORLD VALIDATION FAILED" -ForegroundColor Red
    Write-Host "Reports: $ReportDirectory"
    Write-Host "Elapsed: $([math]::Round($Timer.Elapsed.TotalSeconds, 2)) seconds"

    exit 1
}
finally {
    $Timer.Stop()
    Pop-Location
}
