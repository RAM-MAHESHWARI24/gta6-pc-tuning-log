$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$verFile = Join-Path $root 'larp.version.txt'
$currentTag = if (Test-Path $verFile) { (Get-Content $verFile -TotalCount 1).Trim() } else { '' }

Write-Host 'Checking latest LARP (Windows NVIDIA) release on GitHub...' -ForegroundColor Cyan
$rels = Invoke-RestMethod -Uri 'https://api.github.com/repos/gamingwithhomie/larp/releases?per_page=10' -TimeoutSec 20
$rel = $rels | Where-Object { $_.assets | Where-Object { $_.name -like '*-windows-nvidia-UPDATE.zip' } } | Select-Object -First 1
if (-not $rel) {
    throw 'Could not find a Windows NVIDIA release on gamingwithhomie/larp.'
}

$latestTag = "$($rel.tag_name)".Trim()
if ($latestTag -eq $currentTag) {
    Write-Host "Already up to date ($latestTag)." -ForegroundColor Green
    exit 0
}

$asset = $rel.assets | Where-Object { $_.name -like '*-windows-nvidia-UPDATE.zip' } | Select-Object -First 1
Write-Host "Updating LARP: $currentTag -> $latestTag ($($asset.name))" -ForegroundColor Yellow

$tmpZip = Join-Path $root 'larp-update.zip'
$tmpDir = Join-Path $root '_update_tmp'
Remove-Item $tmpZip, $tmpDir -Recurse -Force -ErrorAction SilentlyContinue

& curl.exe -fL --retry 3 -o $tmpZip $asset.browser_download_url
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $tmpZip)) {
    throw "Download failed from $($asset.browser_download_url)"
}

Expand-Archive -Path $tmpZip -DestinationPath $tmpDir -Force
$src = if (Test-Path (Join-Path $tmpDir 'Larp')) { Join-Path $tmpDir 'Larp' } else { $tmpDir }

# Preserve user config, saves, and cache while updating binaries/scripts.
Get-ChildItem $src -Force | Where-Object { $_.Name -notin @('options.ini', 'controls.ini', 'game-dir.txt', 'data', 'cache', 'logs') } | ForEach-Object {
    Copy-Item -Path $_.FullName -Destination $root -Recurse -Force
}

Remove-Item $tmpZip, $tmpDir -Recurse -Force -ErrorAction SilentlyContinue
Set-Content -Path $verFile -Value $latestTag -Encoding UTF8
Write-Host "Updated LARP to $latestTag. Preserved options.ini, controls.ini, data\ and cache\." -ForegroundColor Green
