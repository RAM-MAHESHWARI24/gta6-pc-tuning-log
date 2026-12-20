<#
.SYNOPSIS
    Converts the game's square logo PNG (e.g. xbs_logo_480.png) into a
    multi-resolution Windows .ico (16-256 px) and creates a Desktop shortcut.
.EXAMPLE
    .\Create-Desktop-Shortcut.ps1 `
        -LogoPng "D:\Games\Grand Theft Auto VI\Game\xbs_logo_480.png" `
        -TargetBat "D:\Games\Grand Theft Auto VI\_ All Launchers\Darner\Play-Darner-3070-8GB.bat"
#>
param(
    [Parameter(Mandatory)][string]$LogoPng,
    [Parameter(Mandatory)][string]$TargetBat,
    [string]$ShortcutName = 'Grand Theft Auto VI',
    [string]$IconOut = '',
    [string]$Arguments = ''
)
$ErrorActionPreference = 'Stop'

if (-not (Test-Path $LogoPng)) { throw "Logo PNG not found: $LogoPng" }
if (-not (Test-Path $TargetBat)) { throw "Target launcher not found: $TargetBat" }

$workDir = Split-Path -Parent $TargetBat
if (-not $IconOut) { $IconOut = Join-Path $workDir 'gta6.ico' }

Add-Type -AssemblyName System.Drawing
$src = [System.Drawing.Image]::FromFile((Resolve-Path $LogoPng).Path)
$sizes = @(16, 32, 48, 64, 128, 256)
$imgs = @()

try {
    foreach ($s in $sizes) {
        $bmp = New-Object System.Drawing.Bitmap($s, $s)
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
        $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        $g.DrawImage($src, 0, 0, $s, $s)
        $g.Dispose()

        $ms = New-Object System.IO.MemoryStream
        $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
        $bmp.Dispose()
        $imgs += , @($s, $ms.ToArray())
        $ms.Dispose()
    }
} finally {
    $src.Dispose()
}

$fs = [System.IO.File]::Create($IconOut)
$bw = New-Object System.IO.BinaryWriter($fs)
try {
    $bw.Write([uint16]0)             # Reserved
    $bw.Write([uint16]1)             # Type = ICO
    $bw.Write([uint16]$imgs.Count)   # Image count
    $offset = 6 + 16 * $imgs.Count
    foreach ($item in $imgs) {
        $sz = $item[0]; $bytes = $item[1]
        $w = if ($sz -ge 256) { [byte]0 } else { [byte]$sz }
        $bw.Write($w); $bw.Write($w)
        $bw.Write([byte]0); $bw.Write([byte]0)
        $bw.Write([uint16]1); $bw.Write([uint16]32)
        $bw.Write([uint32]$bytes.Length); $bw.Write([uint32]$offset)
        $offset += $bytes.Length
    }
    foreach ($item in $imgs) { $bw.Write([byte[]]$item[1]) }
} finally {
    $bw.Close(); $fs.Close()
}

$desktop = [Environment]::GetFolderPath('Desktop')
$lnkPath = Join-Path $desktop "$ShortcutName.lnk"
$ws = New-Object -ComObject WScript.Shell
$sc = $ws.CreateShortcut($lnkPath)
$sc.TargetPath = (Resolve-Path $TargetBat).Path
if ($Arguments) { $sc.Arguments = $Arguments }
$sc.WorkingDirectory = $workDir
$sc.IconLocation = "$IconOut,0"
$sc.Description = "Launch $ShortcutName"
$sc.Save()

Write-Host "Created icon:     $IconOut" -ForegroundColor Green
Write-Host "Created shortcut: $lnkPath" -ForegroundColor Green
