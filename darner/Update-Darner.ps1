$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$releaseDir = Join-Path $root 'target\release'
$exePath = Join-Path $releaseDir 'darner.exe'
$verFile = Join-Path $releaseDir 'darner.version.txt'
New-Item -ItemType Directory -Force $releaseDir | Out-Null

Write-Host '1. Updating Darner repository scripts from git.gtahub.st...' -ForegroundColor Cyan
Push-Location $root
try {
    if (Get-Command git -ErrorAction SilentlyContinue) {
        $headLine = (git ls-remote --symref origin HEAD 2>$null | Select-Object -First 1)
        $branch = if ($headLine -match 'refs/heads/(\S+)') { $Matches[1] } else { 'Main' }
        git fetch --depth 1 origin $branch
        if ($LASTEXITCODE -eq 0) {
            git merge --ff-only FETCH_HEAD
            if ($LASTEXITCODE -ne 0) {
                git reset --hard FETCH_HEAD
            }
        }
    }
} finally {
    Pop-Location
}

Write-Host '2. Checking latest Darner release (git.gtahub.st primary, GitHub mirror fallback)...' -ForegroundColor Cyan
$sources = @(
    @{ Name = 'git.gtahub.st'; Api = 'https://git.gtahub.st/api/v1/repos/TrustNo1/Darner/releases?limit=1' },
    @{ Name = 'github.com/tyr0nsur/Darner'; Api = 'https://api.github.com/repos/tyr0nsur/Darner/releases/latest' }
)

$candidates = @()
foreach ($s in $sources) {
    try {
        $r = Invoke-RestMethod -Uri $s.Api -TimeoutSec 20
        if ($r -is [array]) { $r = $r | Select-Object -First 1 }
        $asset = $r.assets | Where-Object { $_.name -eq 'darner.exe' } | Select-Object -First 1
        if ($r.tag_name -and $asset) {
            $candidates += [pscustomobject]@{ Source = $s.Name; Tag = "$($r.tag_name)".Trim(); Url = $asset.browser_download_url }
        }
    } catch {
        Write-Host "Could not query $($s.Name): $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

if (-not $candidates.Count) {
    throw 'Could not fetch release metadata from any Darner source.'
}

$target = $candidates | Sort-Object Tag -Descending | Select-Object -First 1
$latestTag = $target.Tag
$currentTag = if (Test-Path $verFile) { (Get-Content $verFile -TotalCount 1).Trim() } else { '' }

if ($latestTag -eq $currentTag -and (Test-Path $exePath)) {
    Write-Host "Already up to date ($latestTag, checked via $($target.Source))." -ForegroundColor Green
    exit 0
}

Write-Host "Updating darner.exe: $currentTag -> $latestTag" -ForegroundColor Yellow
$tmpExe = "$exePath.new"
$downloaded = $false
foreach ($c in ($candidates | Where-Object { $_.Tag -eq $latestTag })) {
    Write-Host "Downloading from $($c.Source)..." -ForegroundColor Cyan
    & curl.exe -fL --retry 3 -o $tmpExe $c.Url
    if ($LASTEXITCODE -eq 0 -and (Test-Path $tmpExe)) {
        $downloaded = $true
        break
    }
    Remove-Item $tmpExe -ErrorAction SilentlyContinue
}

if (-not $downloaded) {
    throw "Download failed for $latestTag from all mirrors."
}

if (Test-Path $exePath) {
    Copy-Item $exePath "$exePath.bak" -Force
}
Move-Item $tmpExe $exePath -Force
Set-Content -Path $verFile -Value $latestTag -Encoding UTF8
Write-Host "Updated darner.exe to $latestTag. Next launch will prompt to refresh shader preload." -ForegroundColor Green
