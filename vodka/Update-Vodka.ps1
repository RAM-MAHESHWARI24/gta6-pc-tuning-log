$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$root = $PSScriptRoot
$verFile = Join-Path $root 'vodka.version.txt'
$vodkaExe = Join-Path $root 'vodka.exe'
$launcherExe = Join-Path $root 'vodka-launcher.exe'

function Get-CurrentTag {
    if (Test-Path -LiteralPath $launcherExe) {
        $pv = (Get-Item -LiteralPath $launcherExe).VersionInfo.ProductVersion
        if ($pv) {
            $pv = $pv.Trim()
            return $(if ($pv.StartsWith('v')) { $pv } else { "v$pv" })
        }
    }
    if (Test-Path -LiteralPath $verFile) {
        $v = (Get-Content -LiteralPath $verFile -TotalCount 1 -ErrorAction SilentlyContinue | Out-String).Trim()
        if ($v) { return $v }
    }
    return ''
}

function Get-SemVerSortKey {
    param([string]$Tag)
    if ($Tag -match '^v?(\d+)\.(\d+)\.(\d+)(?:-(.+))?$') {
        $pre = if ($Matches[4]) { 0 } else { 1 }
        $preStr = if ($Matches[4]) { $Matches[4] } else { '' }
        return ('{0:D6}.{1:D6}.{2:D6}.{3}.{4}' -f [int]$Matches[1], [int]$Matches[2], [int]$Matches[3], $pre, $preStr)
    }
    return "000000.000000.000000.0.$Tag"
}

$currentTag = Get-CurrentTag

Write-Host 'Checking latest VODKA (Windows x64) release (git.gtahub.st primary, GitHub mirror fallback)...' -ForegroundColor Cyan
$sources = @(
    @{ Name = 'git.gtahub.st'; Api = 'https://git.gtahub.st/api/v1/repos/skuza/vodka/releases?limit=10' },
    @{ Name = 'github.com/skuza-oss/vodka'; Api = 'https://api.github.com/repos/skuza-oss/vodka/releases/latest' }
)

$candidates = @()
foreach ($s in $sources) {
    try {
        $resp = Invoke-RestMethod -Uri $s.Api -TimeoutSec 20
        $list = if ($resp -is [array]) { $resp } else { @($resp) }
        $rel = $list | Where-Object {
            (-not $_.draft) -and (-not $_.prerelease) -and ($_.tag_name) -and ($_.assets | Where-Object { $_.name -eq 'vodka-win64.zip' })
        } | ForEach-Object {
            [pscustomobject]@{
                Release = $_
                SortKey = Get-SemVerSortKey "$($_.tag_name)".Trim()
            }
        } | Sort-Object SortKey -Descending | Select-Object -First 1 -ExpandProperty Release
        if ($rel) {
            $zipAsset = $rel.assets | Where-Object { $_.name -eq 'vodka-win64.zip' } | Select-Object -First 1
            $sumAsset = $rel.assets | Where-Object { $_.name -eq 'SHA256SUMS.txt' } | Select-Object -First 1
            $tag = "$($rel.tag_name)".Trim()
            $candidates += [pscustomobject]@{
                Source  = $s.Name
                Tag     = $tag
                SortKey = Get-SemVerSortKey $tag
                ZipUrl  = $zipAsset.browser_download_url
                SumsUrl = if ($sumAsset) { $sumAsset.browser_download_url } else { $null }
            }
        }
    } catch {
        Write-Host "Could not query $($s.Name): $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

if (-not $candidates.Count) {
    throw 'Could not fetch release metadata from any VODKA source.'
}

$target = $candidates | Sort-Object SortKey -Descending | Select-Object -First 1
$latestTag = $target.Tag

if ($latestTag -eq $currentTag -and (Test-Path -LiteralPath $vodkaExe) -and (Test-Path -LiteralPath $launcherExe)) {
    $recorded = if (Test-Path -LiteralPath $verFile) { (Get-Content -LiteralPath $verFile -TotalCount 1 -ErrorAction SilentlyContinue | Out-String).Trim() } else { '' }
    if ($recorded -ne $latestTag) {
        Set-Content -Path $verFile -Value $latestTag -Encoding UTF8
    }
    Write-Host "Already up to date ($latestTag, checked via $($target.Source))." -ForegroundColor Green
    exit 0
}

$running = Get-Process -Name 'vodka', 'vodka-launcher' -ErrorAction SilentlyContinue | Where-Object {
    try { $_.Path -and $_.Path.StartsWith($root, [StringComparison]::OrdinalIgnoreCase) } catch { $false }
}
if ($running) {
    throw 'VODKA or VODKA Launcher is currently running from this folder. Close it before updating.'
}

Write-Host "Updating VODKA: $currentTag -> $latestTag" -ForegroundColor Yellow

$tmpZip = Join-Path $root 'vodka-update.zip'
$tmpSums = Join-Path $root 'vodka-SHA256SUMS.txt'
$tmpDir = Join-Path $root '_update_tmp'
Remove-Item -LiteralPath $tmpZip, $tmpSums, $tmpDir -Recurse -Force -ErrorAction SilentlyContinue

$downloaded = $false
foreach ($c in ($candidates | Where-Object { $_.Tag -eq $latestTag })) {
    Write-Host "Downloading vodka-win64.zip from $($c.Source)..." -ForegroundColor Cyan
    & curl.exe -fL --retry 3 -o $tmpZip $c.ZipUrl
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $tmpZip)) {
        Remove-Item -LiteralPath $tmpZip -Force -ErrorAction SilentlyContinue
        continue
    }

    if ($c.SumsUrl) {
        & curl.exe -fL --retry 3 -o $tmpSums $c.SumsUrl
        if ($LASTEXITCODE -eq 0 -and (Test-Path -LiteralPath $tmpSums)) {
            $sumLine = Get-Content -LiteralPath $tmpSums | Where-Object { $_ -match '^\s*([0-9a-fA-F]{64})\s+\*?vodka-win64\.zip\s*$' } | Select-Object -First 1
            if ($sumLine -match '^\s*([0-9a-fA-F]{64})\s+') {
                $expectedHash = $Matches[1].ToLowerInvariant()
                $actualHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $tmpZip).Hash.ToLowerInvariant()
                if ($actualHash -ne $expectedHash) {
                    Write-Host "SHA-256 mismatch from $($c.Source) (expected $expectedHash, got $actualHash)." -ForegroundColor Yellow
                    Remove-Item -LiteralPath $tmpZip, $tmpSums -Force -ErrorAction SilentlyContinue
                    continue
                }
                Write-Host "Verified SHA-256 ($actualHash)." -ForegroundColor DarkGray
            }
        }
    }

    $downloaded = $true
    break
}

if (-not $downloaded) {
    Remove-Item -LiteralPath $tmpZip, $tmpSums, $tmpDir -Recurse -Force -ErrorAction SilentlyContinue
    throw "Download or checksum verification failed for $latestTag from all mirrors."
}

try {
    Expand-Archive -Path $tmpZip -DestinationPath $tmpDir -Force
    $src = $tmpDir
    if (-not (Test-Path -LiteralPath (Join-Path $src 'vodka.exe'))) {
        $sub = Get-ChildItem -LiteralPath $tmpDir -Directory | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'vodka.exe') } | Select-Object -First 1
        if ($sub) { $src = $sub.FullName }
    }
    if (-not (Test-Path -LiteralPath (Join-Path $src 'vodka.exe')) -or -not (Test-Path -LiteralPath (Join-Path $src 'vodka-launcher.exe'))) {
        throw 'Downloaded archive does not contain vodka.exe and vodka-launcher.exe.'
    }

    if (Test-Path -LiteralPath $vodkaExe) { Copy-Item -LiteralPath $vodkaExe -Destination "$vodkaExe.bak" -Force }
    if (Test-Path -LiteralPath $launcherExe) { Copy-Item -LiteralPath $launcherExe -Destination "$launcherExe.bak" -Force }

    # Preserve user config, saves, shader/pipeline cache, downloaded runtimes, and custom scripts/icon.
    $preserve = @(
        'data', 'cache', 'logs', 'webview',
        'D3D12', 'dlss', 'dlss-int8', 'streamline', 'mfg', 'fsr', 'xess', 'ultrawide', 'mods',
        'SDL3.dll', 'sdl3-license.txt', 'vodka-portable.txt', '.vodka-install.lock',
        'launcher-config.json', 'launcher-window.json', 'vodka.version.txt',
        'gta6.ico', 'Update-Vodka.ps1', 'Update-Vodka.bat'
    )

    $newShaders = Join-Path $src 'shader-replace'
    if (Test-Path -LiteralPath $newShaders) {
        $dstShaders = Join-Path $root 'shader-replace'
        $stageShaders = Join-Path $root 'shader-replace.new'
        Remove-Item -LiteralPath $stageShaders -Recurse -Force -ErrorAction SilentlyContinue
        Copy-Item -LiteralPath $newShaders -Destination $stageShaders -Recurse -Force
        if (Test-Path -LiteralPath $dstShaders) {
            Remove-Item -LiteralPath $dstShaders -Recurse -Force
        }
        Move-Item -LiteralPath $stageShaders -Destination $dstShaders -Force
    }

    Get-ChildItem -LiteralPath $src -Force | Where-Object {
        $_.Name -notin $preserve -and $_.Name -ne 'shader-replace' -and $_.Name -notlike 'RTX*'
    } | ForEach-Object {
        Copy-Item -Path $_.FullName -Destination $root -Recurse -Force
    }
} finally {
    Remove-Item -LiteralPath $tmpZip, $tmpSums, $tmpDir -Recurse -Force -ErrorAction SilentlyContinue
}

Set-Content -Path $verFile -Value $latestTag -Encoding UTF8
Write-Host "Updated VODKA to $latestTag. Preserved launcher-config.json, data\, cache\, runtimes, and gta6.ico." -ForegroundColor Green
