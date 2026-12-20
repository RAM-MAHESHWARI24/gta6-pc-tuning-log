<#
.SYNOPSIS
    Activates Windows High Performance power plan and forces game/launcher
    executables to use the dedicated High Performance GPU (GpuPreference=2).
.EXAMPLE
    .\Setup-Power-And-GPU.ps1 -GameRoot "D:\Games\Grand Theft Auto VI"
#>
param(
    [string]$GameRoot = "D:\Games\Grand Theft Auto VI"
)
$ErrorActionPreference = 'Stop'

Write-Host '1. Enabling Windows High Performance power plan...' -ForegroundColor Cyan
$hpGuid = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'
$list = powercfg /list | Out-String
if ($list -notmatch 'High performance') {
    $dup = powercfg -duplicatescheme $hpGuid 2>&1 | Out-String
    if ($dup -match '([0-9a-fA-F-]{36})') { $hpGuid = $Matches[1] }
} elseif ($list -match '([0-9a-fA-F-]{36})\s+\(High performance\)') {
    $hpGuid = $Matches[1]
}
powercfg /setactive $hpGuid
powercfg /getactivescheme

Write-Host '2. Locking game and launcher executables to High Performance GPU...' -ForegroundColor Cyan
$reg = 'HKCU:\Software\Microsoft\DirectX\UserGpuPreferences'
if (-not (Test-Path $reg)) { New-Item -Path $reg -Force | Out-Null }

$relPaths = @(
    'Game\game_scarlett_master.exe',
    'Game\victory.exe',
    '_ All Launchers\Portheon Leonida Edition\Portheon Leonida Edition.exe',
    '_ All Launchers\Portheon Leonida Edition\engine\portheon.exe',
    '_ All Launchers\Darner\target\release\darner.exe',
    '_ All Launchers\Larp\bin\larp.exe',
    '_ All Launchers\Vodka\vodka.exe',
    '_ All Launchers\KLBF\target\diag\victory.exe',
    '_ All Launchers\KLBF\target\diag\victory_sm.exe'
)

foreach ($rel in $relPaths) {
    $full = Join-Path $GameRoot $rel
    if (Test-Path $full) {
        Set-ItemProperty -Path $reg -Name $full -Value 'GpuPreference=2;'
        Write-Host "  [GPU=HighPerf] $full" -ForegroundColor Green
    }
}
