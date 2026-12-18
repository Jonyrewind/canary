Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Save-MapComparisonJson {
    param(
        $Data,
        [string]$Path
    )

    $Json = ConvertTo-Json -InputObject $Data -Depth 30

    [System.IO.File]::WriteAllText(
        $Path,
        $Json + "`n",
        [System.Text.UTF8Encoding]::new($false)
    )
}

function Get-MapSha256 {
    param([string]$Path)

    return (
        Get-FileHash -LiteralPath $Path -Algorithm SHA256
    ).Hash.ToLowerInvariant()
}

function Get-MapBaseline {
    param(
        [string]$Root,
        [string]$BaselineTag
    )

    $RevisionPath = ".github/map-revision.json"

    $Revision = Get-Content `
        -LiteralPath (Join-Path $Root $RevisionPath) `
        -Raw -Encoding UTF8 | ConvertFrom-Json

    if ($BaselineTag -and $Revision.tag -ne $BaselineTag) {
        $Revision = $null

        $Commits = @(
            git -C $Root log --format=%H -- $RevisionPath
        )

        if ($LASTEXITCODE -ne 0) {
            throw "Failed to inspect map revision history."
        }

        foreach ($Commit in $Commits) {
            $Content = git -C $Root show "${Commit}:$RevisionPath"

            if ($LASTEXITCODE -ne 0) {
                continue
            }

            $Candidate = ($Content -join "`n") | ConvertFrom-Json

            if ($Candidate.tag -eq $BaselineTag) {
                $Revision = $Candidate
                break
            }
        }
    }

    if ($null -eq $Revision) {
        throw "Requested baseline revision was not found."
    }

    if ($Revision.tag -notmatch '^map-\d{4}\.\d{2}\.\d{2}$') {
        throw "Invalid baseline map tag."
    }

    if ($Revision.sha256 -notmatch '^[a-fA-F0-9]{64}$') {
        throw "Invalid baseline SHA256."
    }

    $ExpectedUrl = "https://github.com/Jonyrewind/canary/releases/download/$($Revision.tag)/otservbr.otbm"

    if ($Revision.url -cne $ExpectedUrl) {
        throw "Unexpected baseline download URL."
    }

    return $Revision
}

function Get-CachedBaselineMap {
    param(
        [string]$Root,
        $Revision
    )

    $Cache = Join-Path $Root "artifacts/map-cache"

    New-Item -ItemType Directory -Force `
        -Path $Cache | Out-Null

    $Hash = $Revision.sha256.ToLowerInvariant()

    $Map = Join-Path $Cache "$($Revision.tag)-$Hash.otbm"

    if (Test-Path -LiteralPath $Map -PathType Leaf) {
        if ((Get-MapSha256 $Map) -eq $Hash) {
            Write-Host "[PASS] Verified cached baseline map" `
                -ForegroundColor Green

            return $Map
        }

        throw "Cached baseline checksum mismatch: $Map"
    }

    $Temporary = "$Map.$PID.download"

    try {
        Write-Host "[INFO] Downloading $($Revision.tag)..." `
            -ForegroundColor Cyan

        & curl.exe --fail --location --retry 3 `
            --output $Temporary $Revision.url

        if ($LASTEXITCODE -ne 0) {
            throw "Baseline map download failed."
        }

        if ((Get-MapSha256 $Temporary) -ne $Hash) {
            throw "Downloaded baseline checksum mismatch."
        }

        Move-Item -LiteralPath $Temporary `
            -Destination $Map -Force

        Write-Host "[PASS] Baseline map checksum verified" `
            -ForegroundColor Green

        return $Map
    }
    finally {
        if (Test-Path -LiteralPath $Temporary) {
            Remove-Item -LiteralPath $Temporary -Force
        }
    }
}

function Get-RawMapIdentifiers {
    param(
        [string]$WorldTool,
        [string]$Map,
        [string]$Items,
        [string]$ReportPath,
        [string]$CacheDirectory
    )

    $MapHash = Get-MapSha256 $Map
    $ItemsHash = Get-MapSha256 $Items
    $ToolHash = Get-MapSha256 $WorldTool
    New-Item -ItemType Directory -Force -Path $CacheDirectory | Out-Null
    $Hasher = [System.Security.Cryptography.SHA256]::Create()
    try { $CacheKey = ([BitConverter]::ToString($Hasher.ComputeHash([System.Text.Encoding]::UTF8.GetBytes("raw-v1|$MapHash|$ItemsHash|$ToolHash")))).Replace("-", "").ToLowerInvariant() } finally { $Hasher.Dispose() }
    $CachePath = Join-Path $CacheDirectory "raw-v1-$CacheKey.json"
    $Cached = $false
    if (Test-Path -LiteralPath $CachePath -PathType Leaf) {
        try {
            $Envelope = Get-Content -LiteralPath $CachePath -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($Envelope.mapSha256 -eq $MapHash -and $Envelope.itemsSha256 -eq $ItemsHash -and $Envelope.toolSha256 -eq $ToolHash -and $null -ne $Envelope.report.PSObject.Properties['identifiers']) {
                $Json = ConvertTo-Json -InputObject $Envelope.report -Depth 30
                $Cached = $true
                Write-Host "[PASS] Cached identifier inspection: $MapHash"
            }
        } catch { Write-Warning "Invalid inspection cache; rescanning." }
    }
    if (-not $Cached) {
        Write-Host "[INFO] Inspecting identifiers: $Map"
        $Output = & $WorldTool inspect-identifiers --map $Map --items $Items 2> "$ReportPath.stderr.log"
        if ($LASTEXITCODE -ne 0) { throw "Identifier inspection failed: $Map" }
        $Json = $Output -join "`n"
    }
    if ((Get-MapSha256 $Map) -ne $MapHash -or (Get-MapSha256 $Items) -ne $ItemsHash -or (Get-MapSha256 $WorldTool) -ne $ToolHash) { throw "Inspection inputs changed during scan." }
    [System.IO.File]::WriteAllText($ReportPath, $Json + "`n", [System.Text.UTF8Encoding]::new($false))
    $Report = $Json | ConvertFrom-Json

    if ($null -eq $Report.PSObject.Properties["identifiers"]) {
        throw "Invalid native identifier report."
    }

    if (-not $Cached) {
        $Temp = "$CachePath.$PID.tmp"
        try {
            Save-MapComparisonJson ([PSCustomObject]@{mapSha256=$MapHash; itemsSha256=$ItemsHash; toolSha256=$ToolHash; report=$Report}) $Temp
            Move-Item -LiteralPath $Temp -Destination $CachePath -Force
        } finally { if (Test-Path -LiteralPath $Temp) { Remove-Item -LiteralPath $Temp -Force } }
    }
    return $Report
}

function Get-IdentifierLocation {
    param($Item)

    $Position = "$($Item.position.x),$($Item.position.y),$($Item.position.z)"

    # Native container keys are specific to each map revision.
    # Only container depth is comparable across revisions.
    $ContainerDepth = @($Item.containers).Count

    return "$Position|$($Item.itemId)|depth:$ContainerDepth"
}

function ConvertTo-IdentifierOccurrences {
    param($Report)

    foreach ($Item in $Report.identifiers) {
        foreach ($Kind in @("uid", "aid")) {
            $Id = [int]$Item.$Kind

            if ($Id -eq 0) {
                continue
            }

            $Location = Get-IdentifierLocation $Item

            [PSCustomObject]@{
                uid        = [int]$Item.uid
                aid        = [int]$Item.aid
                key        = $Item.key
                kind       = $Kind
                id         = $Id
                itemId     = $Item.itemId
                position   = $Item.position
                part       = $Item.part
                containers = @($Item.containers)
                location   = $Location
                signature  = "$Kind|$Id|$Location|$($Item.part)"
            }
        }
    }
}

function Get-IdentifierBuckets {
    param([object[]]$Occurrences)

    $Buckets = @{}

    foreach ($Occurrence in $Occurrences) {
        $Key = $Occurrence.signature

        if (-not $Buckets.ContainsKey($Key)) {
            $Buckets[$Key] = New-Object `
                System.Collections.Generic.List[object]
        }

        $Buckets[$Key].Add($Occurrence)
    }

    return $Buckets
}

function Find-IdentifierReferences {
    param(
        [string]$Root,
        [int]$Id
    )

    $Pattern = "(^|[^0-9])$Id([^0-9]|$)"

    $MatchesFound = @(
        git -C $Root grep -n -I -E $Pattern `
            -- "*.lua"
    )

    $Code = $LASTEXITCODE

    if ($Code -gt 1) {
        throw "Lua reference search failed for identifier $Id."
    }

    $Likely = @($MatchesFound | Where-Object { $_ -match '(?i)(:(uid|aid|actionid|uniqueid)\s*\(|\b(uid|aid|actionid|uniqueid)\s*(==|=)|get(Action|Unique)Id\s*\()' })
    return [PSCustomObject]@{ id=$Id; total=$MatchesFound.Count; likelyCount=$Likely.Count; likely=@($Likely | Select-Object -First 40); samples=@($MatchesFound | Select-Object -First 10) }
}

function Compare-MapIdentifiers {
    param(
        $BaselineReport,
        $CurrentReport,
        $Validation,
        [string]$Root
    )

    $Before = @(ConvertTo-IdentifierOccurrences $BaselineReport)
    $After = @(ConvertTo-IdentifierOccurrences $CurrentReport)

    $BeforeBuckets = Get-IdentifierBuckets $Before
    $AfterBuckets = Get-IdentifierBuckets $After

    $Removed = New-Object System.Collections.Generic.List[object]
    $Added = New-Object System.Collections.Generic.List[object]
    $Changes = New-Object System.Collections.Generic.List[object]

    $Keys = @(
        @($BeforeBuckets.Keys) + @($AfterBuckets.Keys) |
            Sort-Object -Unique
    )

    # Compare occurrence counts, preserving repeated AIDs.

    foreach ($Key in $Keys) {
        $Old = @()
        $New = @()

        if ($BeforeBuckets.ContainsKey($Key)) {
            $Old = @($BeforeBuckets[$Key].ToArray())
        }

        if ($AfterBuckets.ContainsKey($Key)) {
            $New = @($AfterBuckets[$Key].ToArray())
        }

        $Shared = [Math]::Min($Old.Count, $New.Count)

        for ($i = 0; $i -lt $Shared; $i++) {
            if (@($Old[$i].containers).Count -gt 0) {
                $Changes.Add([PSCustomObject]@{kind=$Old[$i].kind; id=$Old[$i].id; classification="ProbableMatch"; before=$Old[$i]; after=$New[$i]; needsReview=($Old.Count -gt 1 -or $New.Count -gt 1)})
            }
        }
        for ($i = $Shared; $i -lt $Old.Count; $i++) {
            $Removed.Add($Old[$i])
        }

        for ($i = $Shared; $i -lt $New.Count; $i++) {
            $Added.Add($New[$i])
        }
    }

    # Pair unambiguous UID changes only.
    # Repeated AIDs are deliberately not paired.

    $PairedRemoved = @{}
    $PairedAdded = @{}

    foreach ($Old in $Removed) {
        if ($Old.kind -ne "uid") {
            continue
        }

        $OldMatches = @(
            $Before | Where-Object {
                $_.kind -eq "uid" -and $_.id -eq $Old.id
            }
        )

        $NewMatches = @(
            $After | Where-Object {
                $_.kind -eq "uid" -and $_.id -eq $Old.id
            }
        )

        if ($OldMatches.Count -ne 1 -or $NewMatches.Count -ne 1) {
            continue
        }

        $New = $NewMatches[0]

        $PositionChanged = (
            $Old.position.x -ne $New.position.x -or
            $Old.position.y -ne $New.position.y -or
            $Old.position.z -ne $New.position.z
        )

        $ItemChanged = $Old.itemId -ne $New.itemId

        $Classification = "Modified"

        if ($PositionChanged) {
            $Classification = "Relocated"
        }
        elseif ($ItemChanged) {
            $Classification = "ItemChanged"
        }

        $Changes.Add([PSCustomObject]@{
            kind           = "uid"
            id             = $Old.id
            classification = $Classification
            before         = $Old
            after          = $New
            positionChanged = $PositionChanged
            itemChanged     = $ItemChanged
            needsReview     = $true
        })

        $PairedRemoved[$Old.signature] = $true
        $PairedAdded[$New.signature] = $true
    }

    # Index proven current world-managed assignments.

    $WorldAssignments = @{}

    foreach ($Instance in $Validation.effective.instances) {
        foreach ($Kind in @("uid", "aid")) {
            $Attribute = $Instance.$Kind

            if (
                $Attribute.confidence -ne "proven" -or
                $Attribute.owner -ne "world" -or
                $null -eq $Attribute.effective -or
                [int]$Attribute.effective -eq 0
            ) {
                continue
            }

            $Location = Get-IdentifierLocation $Instance
            $Key = "$Kind|$($Attribute.effective)|$Location"

            if (-not $WorldAssignments.ContainsKey($Key)) {
                $WorldAssignments[$Key] = New-Object `
                    System.Collections.Generic.List[object]
            }

            $WorldAssignments[$Key].Add($Instance)
        }
    }

    foreach ($Old in $Removed) {
        if ($PairedRemoved.ContainsKey($Old.signature)) {
            continue
        }

        $Key = "$($Old.kind)|$($Old.id)|$($Old.location)"

        $Restored = $false
        $WorldObject = $null

        if (
            $WorldAssignments.ContainsKey($Key) -and
            $WorldAssignments[$Key].Count -eq 1 -and
            @($Old.containers).Count -eq 0 -and
            @($Removed | Where-Object { $_.kind -eq $Old.kind -and $_.id -eq $Old.id -and $_.location -eq $Old.location }).Count -eq 1 -and
            @($CurrentReport.identifiers | Where-Object { (Get-IdentifierLocation $_) -eq $Old.location }).Count -eq 0
        ) {
            $WorldObject = $WorldAssignments[$Key][0].object
            $WorldAssignments[$Key].RemoveAt(0)
            $Restored = $true
        }

        $Classification = "Unresolved"

        if ($Restored) {
            $Classification = "WorldRestored"
        }

        $Changes.Add([PSCustomObject]@{
            kind           = $Old.kind
            id             = $Old.id
            classification = $Classification
            before         = $Old
            after          = $null
            worldObject    = $WorldObject
            needsReview    = -not $Restored
        })
    }

    foreach ($New in $Added) {
        if ($PairedAdded.ContainsKey($New.signature)) {
            continue
        }

        $Changes.Add([PSCustomObject]@{
            kind           = $New.kind
            id             = $New.id
            classification = "Added"
            before         = $null
            after          = $New
            needsReview    = $false
        })
    }

    # Search each affected number only once.

    $ReferenceCache = @{}

    foreach ($Change in $Changes) {
        if (-not $Change.needsReview) {
            continue
        }

        $Ids = @(@($Change.id, $Change.before.uid, $Change.before.aid) | Where-Object { $_ -gt 0 } | Sort-Object -Unique)
        $References = @(foreach ($Id in $Ids) {
            if (-not $ReferenceCache.ContainsKey($Id)) {
                $ReferenceCache[$Id] = Find-IdentifierReferences -Root $Root -Id $Id
            }
            $ReferenceCache[$Id]
        })
        $Change | Add-Member -NotePropertyName potentialLuaReferences -NotePropertyValue $References

    }

    return [PSCustomObject]@{
        baselineOccurrences = $Before.Count
        currentOccurrences  = $After.Count
        rawRemoved          = $Removed.Count
        rawAdded            = $Added.Count
        changes             = @($Changes.ToArray())
    }
}

function Invoke-MapRevisionComparison {
    param(
        [string]$Root,
        [string]$WorldTool,
        [string]$MainMap,
        [string]$Items,
        [string]$ReportDirectory,
        [string]$BaselineTag,
        $Validation,
        [switch]$StrictComparison
    )

    Write-Host ""
    Write-Host "===== MAP REVISION COMPARISON ====="

    $Revision = Get-MapBaseline `
        -Root $Root -BaselineTag $BaselineTag

    $CurrentHash = Get-MapSha256 $MainMap
    $BaselineHash = $Revision.sha256.ToLowerInvariant()

    $ReportPath = Join-Path $ReportDirectory `
        "map-revision-comparison.json"

    Write-Host "[INFO] Baseline: $($Revision.tag)"
    Write-Host "[INFO] Current SHA256: $CurrentHash"

    if ($CurrentHash -eq $BaselineHash) {
        $Result = [PSCustomObject]@{
            schemaVersion = 2
            baseline      = $Revision
            currentSha256 = $CurrentHash
            identical     = $true
            scope         = "Raw main map comparison"
            changes       = @()
            reviewCount   = 0
        }

        Save-MapComparisonJson $Result $ReportPath

        Write-Host "[PASS] Main map matches pinned revision" `
            -ForegroundColor Green

        Write-Host "[INFO] Raw identifier comparison skipped."
        return
    }

    $BaselineMap = Get-CachedBaselineMap `
        -Root $Root -Revision $Revision

    $BaselineReport = Get-RawMapIdentifiers `
        -WorldTool $WorldTool `
        -Map $BaselineMap `
        -Items $Items `
        -ReportPath (Join-Path $ReportDirectory "baseline-identifiers.json") `
        -CacheDirectory (Join-Path $Root "artifacts/map-cache")

    $CurrentReport = Get-RawMapIdentifiers `
        -WorldTool $WorldTool `
        -Map $MainMap `
        -Items $Items `
        -ReportPath (Join-Path $ReportDirectory "current-identifiers.json") `
        -CacheDirectory (Join-Path $Root "artifacts/map-cache")

    $Comparison = Compare-MapIdentifiers `
        -BaselineReport $BaselineReport `
        -CurrentReport $CurrentReport `
        -Validation $Validation `
        -Root $Root

    $DecisionPath = Join-Path $Root "tools/map-identifier-decisions.json"
    if (Test-Path -LiteralPath $DecisionPath -PathType Leaf) {
        $Decisions = Get-Content -LiteralPath $DecisionPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($Decisions.schemaVersion -ne 1) { throw "Unsupported identifier decision schema." }
        foreach ($Decision in $Decisions.decisions) {
            if ($Decision.baselineSha256 -ne $BaselineHash -or $Decision.currentSha256 -ne $CurrentHash) { continue }
            $DecisionMatches = @($Comparison.changes | Where-Object { $_.classification -eq "Unresolved" -and $_.before.signature -eq $Decision.signature })
            if ($DecisionMatches.Count -ne 1) { continue }
            if ($Decision.classification -notin @("IntentionallyRetired", "WorldMigrated", "WorldRestored")) { throw "Invalid decision classification." }
            if (-not $Decision.reason) { throw "Decision requires a reason." }
            if ($Decision.classification -ne "IntentionallyRetired") {
                $Instances = @($Validation.effective.instances | Where-Object { $_.object -eq $Decision.worldObject -and $_.worldActive -eq $true -and $_.worldDisabled -eq $false })
                if ($Instances.Count -ne 1) { continue }
                $Instance = $Instances[0]
                $Attribute = $Instance.($Decision.expectedKind)
                if ($Attribute.owner -ne "world" -or $Attribute.confidence -ne "proven" -or $Attribute.effective -ne $Decision.expectedId -or (Get-IdentifierLocation $Instance) -ne $Decision.expectedLocation) { continue }
            }
            $DecisionMatches[0].classification = $Decision.classification
            $DecisionMatches[0].needsReview = $false
            $DecisionMatches[0].worldObject = $Decision.worldObject
            $DecisionMatches[0] | Add-Member -NotePropertyName decisionReason -NotePropertyValue $Decision.reason
        }
    }
    if ((Get-MapSha256 $MainMap) -ne $CurrentHash) { throw "Main map changed during comparison." }

    $Review = @(
        $Comparison.changes |
            Where-Object { $_.needsReview }
    )

    $Result = [PSCustomObject]@{
        schemaVersion = 2
        baseline      = $Revision
        currentSha256 = $CurrentHash
        identical     = $false
        scope         = "Historical raw main map versus current raw and effective world"
        comparison    = $Comparison
        reviewCount   = $Review.Count
    }

    Save-MapComparisonJson $Result $ReportPath

    Write-Host ""
    Write-Host "Raw identifier occurrences removed: $($Comparison.rawRemoved)"
    Write-Host "Raw identifier occurrences added:   $($Comparison.rawAdded)"

    foreach ($Kind in @("uid", "aid")) {
        Write-Host ""
        Write-Host "===== $($Kind.ToUpperInvariant()) CHANGES ====="

        $Group = @(
            $Comparison.changes |
                Where-Object { $_.kind -eq $Kind }
        )

        if ($Group.Count -eq 0) {
            Write-Host "[PASS] No changes" -ForegroundColor Green
            continue
        }

        $Group |
            Group-Object classification |
            ForEach-Object {
                Write-Host "$($_.Name): $($_.Count)"
            }

        foreach ($Change in $Group | Select-Object -First 30) {
            $Color = "Green"

            if ($Change.needsReview) {
                $Color = "Yellow"
            }

            Write-Host (
                "[{0}] {1} {2}" -f
                $Change.classification,
                $Kind.ToUpperInvariant(),
                $Change.id
            ) -ForegroundColor $Color
        }

        if ($Group.Count -gt 30) {
            Write-Host "[INFO] Additional changes are in the JSON report."
        }
    }

    Write-Host ""
    Write-Host "Comparison report: $ReportPath"

    if ($Review.Count -gt 0) {
        Write-Warning "$($Review.Count) identifier change(s) require review."

        if ($StrictComparison) {
            throw "Strict map revision comparison failed."
        }
    }
    else {
        Write-Host "[PASS] No unresolved identifier changes" `
            -ForegroundColor Green
    }
}

Export-ModuleMember -Function Invoke-MapRevisionComparison
