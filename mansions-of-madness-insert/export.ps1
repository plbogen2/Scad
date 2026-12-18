param(
    [switch]$RenderPng = $false,
    # Optionally limit to specific tray names, e.g. -Trays clues_solo,small_monsters_top
    [string[]]$Trays = @()
)

$ScriptRoot = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent -LiteralPath $MyInvocation.MyCommand.Path }
Set-Location -LiteralPath $ScriptRoot

# ---------------------------------------------------------------------------
# 1. FIND OPENSCAD
# ---------------------------------------------------------------------------
$possiblePaths = if ($IsWindows -or $env:OS -like "*Windows*") {
    @(
        "$env:LOCALAPPDATA\Programs\OpenSCAD (Nightly)",
        "C:\Program Files\OpenSCAD (Nightly)",
        "$env:LOCALAPPDATA\Programs\OpenSCAD",
        "$env:LOCALAPPDATA\OpenSCAD",
        "C:\Program Files\OpenSCAD",
        "C:\Program Files (x86)\OpenSCAD"
    )
} elseif ($IsMacOS) {
    @(
        "/Applications/OpenSCAD.app/Contents/MacOS",
        "/usr/local/bin",
        "/opt/homebrew/bin"
    )
} else {
    @("/usr/local/bin", "/usr/bin")
}

# CRITICAL: Use openscad.com on Windows so it runs synchronously
$exeName = if ($IsWindows -or $env:OS -like "*Windows*") { "openscad.com" } else { "openscad" }

$osPath = ""
foreach ($p in $possiblePaths) {
    $candidate = Join-Path $p $exeName
    if (Test-Path -LiteralPath $candidate) {
        $osPath = [System.IO.Path]::GetFullPath($candidate)
        break
    }
}

if ($osPath -eq "") {
    $cmd = Get-Command $exeName -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
    if ($cmd) { $osPath = [System.IO.Path]::GetFullPath($cmd) }
}

if (!$osPath) {
    Write-Host "ERROR: OpenSCAD not found. Install it from https://openscad.org/downloads.html" -ForegroundColor Red
    exit 1
}

$versionText = (& $osPath --version 2>&1) -join " "
$isNightly = $versionText -notmatch "2021\."
Write-Host "Using OpenSCAD: $osPath ($versionText)" -ForegroundColor Cyan

# ---------------------------------------------------------------------------
# 2. TARGET DEFINITIONS (14 INDX body+labels pairs + 1 honeycomb lid = 29 STLs)
# ---------------------------------------------------------------------------
$scadFile = Join-Path $ScriptRoot "mansions_of_madness_bit_v4.scad"
$stlDir   = Join-Path $ScriptRoot "STLs"
$pngDir   = Join-Path $ScriptRoot "PNGs"

if (!(Test-Path -LiteralPath $stlDir)) { New-Item -ItemType Directory -Path $stlDir -Force | Out-Null }
if ($RenderPng -and !(Test-Path -LiteralPath $pngDir)) { New-Item -ItemType Directory -Path $pngDir -Force | Out-Null }

$labeledTargets = @(
    @{ Name = "clues_solo";                Box = "clues_solo";            Extra = @() },
    @{ Name = "hazards_4lane";             Box = "hazards_4lane";         Extra = @() },
    @{ Name = "monster_tiles_az";          Box = "monster_tiles_az";      Extra = @() },
    @{ Name = "monster_tile_dividers";     Box = "monster_tile_dividers"; Extra = @() },
    @{ Name = "monster_bases_rack";        Box = "monster_bases_rack";    Extra = @() },
    @{ Name = "sheets_wall_id";            Box = "sheets_wall_id";        Extra = @() },
    @{ Name = "small_monsters_bot";        Box = "small_monsters_bot";    Extra = @() },
    @{ Name = "small_monsters_top";        Box = "small_monsters_top";    Extra = @() },
    @{ Name = "inv_1e_resin";              Box = "inv_1e_resin";          Extra = @() },
    @{ Name = "inv_1e_plastic";            Box = "inv_1e_plastic";        Extra = @() },
    @{ Name = "inv_2e_bot";                Box = "inv_2e_bot";            Extra = @() },
    @{ Name = "inv_2e_top";                Box = "inv_2e_top";            Extra = @() },
    @{ Name = "inv_overflow";              Box = "inv_overflow";          Extra = @() },
    @{ Name = "person_tokens_display_box"; Box = "person_tokens_display"; Extra = @("fn=24", "g_b_print_lid=false") }
)

if ($Trays.Count -gt 0) {
    $labeledTargets = @($labeledTargets | Where-Object { $Trays -contains $_.Name })
    if ($labeledTargets.Count -eq 0 -and -not ($Trays -contains "person_tokens_display_lid")) {
        Write-Host "ERROR: No matching trays found for -Trays $($Trays -join ', ')" -ForegroundColor Red
        exit 1
    }
}

function Invoke-StlExport {
    param(
        [string]$OutName,
        [string]$BoxName,
        [string]$PrintGroup,
        [string[]]$ExtraDefs
    )
    $stlFile = Join-Path $stlDir "$OutName.stl"
    if (Test-Path -LiteralPath $stlFile) { Remove-Item -LiteralPath $stlFile -Force }

    $argsList = @("-o", $stlFile)
    if ($isNightly) {
        $argsList += @("--export-format", "binstl", "--backend", "Manifold")
    }
    foreach ($d in $ExtraDefs) {
        $argsList += @("-D", $d)
    }
    $q = if ($PSVersionTable.PSVersion.Major -lt 7 -or ($PSVersionTable.PSVersion.Major -eq 7 -and $PSVersionTable.PSVersion.Minor -lt 3)) { '\"' } else { '"' }
    $argsList += @("-D", "g_isolated_print_box=$q$BoxName$q")
    $argsList += @("-D", "g_print_group=$q$PrintGroup$q")
    $argsList += @($scadFile)

    Write-Host "Exporting: $OutName" -ForegroundColor Yellow
    & $osPath @argsList

    if (($LASTEXITCODE -eq 0) -and (Test-Path -LiteralPath $stlFile) -and (Get-Item -LiteralPath $stlFile).Length -gt 0) {
        Write-Host "  [STL] OK -> $OutName.stl" -ForegroundColor Green
        return $true
    } else {
        Write-Host "  [STL] FAILED -> $OutName.stl (exit=$LASTEXITCODE)" -ForegroundColor Red
        return $false
    }
}

# ---------------------------------------------------------------------------
# 3. EXPORT LOOP
# ---------------------------------------------------------------------------
Write-Host "--- Starting BIT v4.18.1 INDX Export Loop ---" -ForegroundColor Cyan
$anyFailed = $false

foreach ($t in $labeledTargets) {
    if (-not (Invoke-StlExport -OutName "$($t.Name)_body"   -BoxName $t.Box -PrintGroup "body"   -ExtraDefs $t.Extra)) { $anyFailed = $true }
    if (-not (Invoke-StlExport -OutName "$($t.Name)_labels" -BoxName $t.Box -PrintGroup "labels" -ExtraDefs $t.Extra)) { $anyFailed = $true }
}

if ($Trays.Count -eq 0 -or ($Trays -contains "person_tokens_display_lid")) {
    if (-not (Invoke-StlExport -OutName "person_tokens_display_lid" -BoxName "person_tokens_display" -PrintGroup "body" -ExtraDefs @("fn=24", "g_b_print_box=false"))) {
        $anyFailed = $true
    }
}

# ---------------------------------------------------------------------------
# 4. OPTIONAL 2-COLOR SHOWCASE PNG RENDERS
# ---------------------------------------------------------------------------
if ($RenderPng -and -not $anyFailed -and $Trays.Count -eq 0) {
    $views = @(
        @{
            Png = "indx_small_monsters.png"
            Camera = "0,0,0,28,0,8,0"
            Body = @"
color([0.08, 0.36, 0.36]) import("STLs/small_monsters_bot_body.stl");
color([0.96, 0.93, 0.84]) import("STLs/small_monsters_bot_labels.stl");
translate([0, 125, 0]) {
    color([0.08, 0.36, 0.36]) import("STLs/small_monsters_top_body.stl");
    color([0.96, 0.93, 0.84]) import("STLs/small_monsters_top_labels.stl");
}
"@
        },
        @{
            Png = "indx_inv_1e.png"
            Camera = "0,0,0,26,0,8,0"
            Body = @"
color([0.28, 0.20, 0.48]) import("STLs/inv_1e_resin_body.stl");
color([0.96, 0.93, 0.84]) import("STLs/inv_1e_resin_labels.stl");
translate([0, 92, 0]) {
    color([0.28, 0.20, 0.48]) import("STLs/inv_1e_plastic_body.stl");
    color([0.96, 0.93, 0.84]) import("STLs/inv_1e_plastic_labels.stl");
}
"@
        },
        @{
            Png = "indx_inv_2e_overflow.png"
            Camera = "0,0,0,26,0,8,0"
            Body = @"
color([0.28, 0.20, 0.48]) import("STLs/inv_2e_bot_body.stl");
color([0.96, 0.93, 0.84]) import("STLs/inv_2e_bot_labels.stl");
translate([120, 0, 0]) {
    color([0.28, 0.20, 0.48]) import("STLs/inv_2e_top_body.stl");
    color([0.96, 0.93, 0.84]) import("STLs/inv_2e_top_labels.stl");
}
translate([55, 114, 0]) {
    color([0.28, 0.20, 0.48]) import("STLs/inv_overflow_body.stl");
    color([0.96, 0.93, 0.84]) import("STLs/inv_overflow_labels.stl");
}
"@
        },
        @{
            Png = "indx_scoops.png"
            Camera = "0,0,0,45,0,25,0"
            Body = @"
color([0.14, 0.42, 0.42]) import("STLs/clues_solo_body.stl");
color([0.96, 0.93, 0.84]) import("STLs/clues_solo_labels.stl");
translate([72, 0, 0]) {
    color([0.14, 0.42, 0.42]) import("STLs/hazards_4lane_body.stl");
    color([0.96, 0.93, 0.84]) import("STLs/hazards_4lane_labels.stl");
}
"@
        }
    )

    foreach ($v in $views) {
        $tmpScad = Join-Path $ScriptRoot "_tmp_render.scad"
        $pngFile = Join-Path $pngDir $v.Png
        Set-Content -LiteralPath $tmpScad -Value $v.Body -Encoding UTF8
        if (Test-Path -LiteralPath $pngFile) { Remove-Item -LiteralPath $pngFile -Force }

        & $osPath @(
            "-o", $pngFile,
            "--imgsize", "1600,1100",
            "--projection", "p",
            "--colorscheme", "Tomorrow",
            "--autocenter",
            "--viewall",
            "--camera", $v.Camera,
            $tmpScad
        )
        Remove-Item -LiteralPath $tmpScad -Force -ErrorAction SilentlyContinue

        if (($LASTEXITCODE -eq 0) -and (Test-Path -LiteralPath $pngFile) -and (Get-Item -LiteralPath $pngFile).Length -gt 0) {
            Write-Host "  [PNG] OK -> $($v.Png)" -ForegroundColor Green
        } else {
            Write-Host "  [PNG] FAILED -> $($v.Png) (exit=$LASTEXITCODE)" -ForegroundColor Red
            $anyFailed = $true
        }
    }
}

Write-Host "--- All Processes Complete ---" -ForegroundColor Cyan
if ($anyFailed) { exit 1 }
