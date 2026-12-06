param(
    [switch]$FrameGen,
    [string]$GameExe = ''
)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$defaultExe = 'D:\Games\Grand Theft Auto VI\Game\game_scarlett_master.exe'
$pathFile = Join-Path $root 'game-path.txt'

$game = if ($GameExe) { $GameExe } elseif (Test-Path $pathFile) { (Get-Content $pathFile -TotalCount 1).Trim() } else { '' }
if (-not $game -or -not (Test-Path $game)) {
    if (Test-Path $defaultExe) {
        $game = $defaultExe
    } else {
        $game = (Read-Host 'Full path to game_scarlett_master.exe').Trim('" ')
    }
    if (-not (Test-Path $game)) { throw "Could not find $game" }
    Set-Content -Path $pathFile -Value $game -Encoding UTF8
}

$env:VICTORY_CACHE_DIR = Join-Path $root 'cache'
$env:VICTORY_DATA_DIR = Join-Path $root 'data'

# Series S 1080p output with DLSS (720p internal -> 1080p) and 6 GB VRAM eviction for 8 GB GPUs.
$more = @{
    DLSS = '1'
    OUTPUT = '1080'
    VICTORY_FULLSCREEN = '1'
    VICTORY_EVICT = '1'
    VICTORY_EVICT_MB = '6144'
    VICTORY_CARD_BUFFERS_MB = '1536'
}
if ($FrameGen) {
    $more.VICTORY_FRAMEGEN = '1'
}

$play = Join-Path $root 'scripts\play-nvidia.ps1'
$exe = Join-Path $root 'target\diag\victory.exe'
$stampFile = Join-Path $root 'prepared-1080p.txt'
$stamp = "$((Get-Item $exe).LastWriteTimeUtc.Ticks) $game"

if (-not (Test-Path $stampFile) -or (Get-Content $stampFile -TotalCount 1) -ne $stamp) {
    Write-Host 'Preparing shaders for KLBF 1080p preset (first run takes several minutes)...'
    & $play -Exe $game -More $more -Prepare
    if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) {
        Write-Host "Prepare failed (exit code $LASTEXITCODE)."
        exit 1
    }
    Set-Content -Path $stampFile -Value $stamp -Encoding UTF8
}

& $play -Exe $game -More $more
