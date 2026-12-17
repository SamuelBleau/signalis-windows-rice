#Requires -Version 5.1
<#
  Signalis « Interface Replika » · installation
  - sauvegarde les configs existantes
  - installe GlazeWM, YASB et Flow Launcher via winget
  - installe les polices (utilisateur courant, sans droits admin)
  - copie les configs du dépôt
  - masque automatiquement la barre des tâches Windows (option -KeepTaskbar pour l'éviter)
  Annuler : scripts\restore.ps1
#>
param(
    [switch]$KeepTaskbar,
    [switch]$SkipApps,
    [switch]$SkipFonts
)
$ErrorActionPreference = 'Stop'
$Repo   = Split-Path -Parent $PSScriptRoot
$Stamp  = Get-Date -Format 'yyyyMMdd-HHmmss'
$Backup = Join-Path $env:USERPROFILE ".signalis-rice-backup\$Stamp"

function Say($t) { Write-Host "[REPLIKA] $t" -ForegroundColor Red }

$Targets = @{
    'glazewm\config.yaml' = Join-Path $env:USERPROFILE '.glzr\glazewm\config.yaml'
    'yasb\config.yaml'    = Join-Path $env:USERPROFILE '.config\yasb\config.yaml'
    'yasb\styles.css'     = Join-Path $env:USERPROFILE '.config\yasb\styles.css'
}

# 1. Sauvegarde
Say "Sauvegarde dans $Backup"
New-Item -ItemType Directory -Force -Path $Backup | Out-Null
foreach ($src in $Targets.Keys) {
    $dst = $Targets[$src]
    if (Test-Path $dst) {
        $to = Join-Path $Backup $src
        New-Item -ItemType Directory -Force -Path (Split-Path $to) | Out-Null
        Copy-Item $dst $to -Force
    }
}
$tb = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StuckRects3'
if (Test-Path $tb) {
    [IO.File]::WriteAllBytes((Join-Path $Backup 'StuckRects3.bin'), (Get-ItemProperty $tb).Settings)
}

# 2. Applications
if (-not $SkipApps) {
    foreach ($id in 'glzr-io.glazewm', 'AmN.yasb', 'Flow-Launcher.Flow-Launcher') {
        Say "winget : $id"
        winget install --id $id -e --accept-source-agreements --accept-package-agreements --silent
    }
}

# 3. Polices (Google Fonts, licence OFL)
if (-not $SkipFonts) {
    $fontDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
    $reg     = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
    New-Item -ItemType Directory -Force -Path $fontDir | Out-Null
    $base = 'https://raw.githubusercontent.com/google/fonts/main/ofl'
    $fonts = @{
        'VT323 (TrueType)'                 = "$base/vt323/VT323-Regular.ttf"
        'Silkscreen (TrueType)'            = "$base/silkscreen/Silkscreen-Regular.ttf"
        'IBM Plex Mono (TrueType)'         = "$base/ibmplexmono/IBMPlexMono-Regular.ttf"
        'IBM Plex Mono SemiBold (TrueType)' = "$base/ibmplexmono/IBMPlexMono-SemiBold.ttf"
        'Noto Sans JP (TrueType)'          = "$base/notosansjp/NotoSansJP%5Bwght%5D.ttf"
    }
    foreach ($name in $fonts.Keys) {
        $file = Join-Path $fontDir ([Uri]::UnescapeDataString(($fonts[$name] -split '/')[-1]))
        if (-not (Test-Path $file)) {
            Say "Police : $name"
            Invoke-WebRequest -Uri $fonts[$name] -OutFile $file -UseBasicParsing
        }
        New-ItemProperty -Path $reg -Name $name -Value $file -PropertyType String -Force | Out-Null
    }
}

# 4. Configs
foreach ($src in $Targets.Keys) {
    $dst = $Targets[$src]
    New-Item -ItemType Directory -Force -Path (Split-Path $dst) | Out-Null
    Copy-Item (Join-Path $Repo $src) $dst -Force
    Say "Config : $dst"
}

# 5. Démarrage automatique
$startup = [Environment]::GetFolderPath('Startup')
$glaze = (Get-Command glazewm.exe -ErrorAction SilentlyContinue).Source
if (-not $glaze) { $glaze = Join-Path $env:ProgramFiles 'glzr.io\GlazeWM\glazewm.exe' }
if (Test-Path $glaze) {
    $ws = New-Object -ComObject WScript.Shell
    $lnk = $ws.CreateShortcut((Join-Path $startup 'GlazeWM.lnk'))
    $lnk.TargetPath = $glaze; $lnk.Arguments = 'start'; $lnk.Save()
    Say 'GlazeWM démarrera avec Windows'
}
$yasbc = (Get-Command yasbc.exe -ErrorAction SilentlyContinue).Source
if ($yasbc) { & $yasbc enable-autostart | Out-Null; Say 'YASB démarrera avec Windows' }

# 6. Barre des tâches Windows en masquage automatique
if (-not $KeepTaskbar -and (Test-Path $tb)) {
    $v = (Get-ItemProperty $tb).Settings
    $v[8] = 3
    Set-ItemProperty -Path $tb -Name Settings -Value $v
    Stop-Process -Name explorer -Force
    Say 'Barre des tâches Windows masquée automatiquement'
}

# 7. Lancement
if (Test-Path $glaze) { Start-Process $glaze -ArgumentList 'start' }
if ($yasbc) { & $yasbc start 2>$null }
Say "Terminé. Sauvegarde : $Backup"
Say 'Raccourcis : alt+entrée terminal · alt+espace lanceur · alt+flèches focus · alt+shift+r recharger'
