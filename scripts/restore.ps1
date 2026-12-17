#Requires -Version 5.1
<#
  Signalis « Interface Replika » · retour en arrière
  Remet les configs et la barre des tâches de la dernière sauvegarde (ou de -Backup <dossier>).
  -Uninstall désinstalle aussi GlazeWM, YASB et Flow Launcher.
#>
param([string]$Backup, [switch]$Uninstall)
$ErrorActionPreference = 'Stop'
function Say($t) { Write-Host "[REPLIKA] $t" -ForegroundColor Red }

$root = Join-Path $env:USERPROFILE '.signalis-rice-backup'
if (-not $Backup) { $Backup = (Get-ChildItem $root -Directory | Sort-Object Name | Select-Object -Last 1).FullName }
if (-not $Backup -or -not (Test-Path $Backup)) { throw "Aucune sauvegarde trouvée dans $root" }
Say "Restauration depuis $Backup"

Get-Process glazewm, yasb -ErrorAction SilentlyContinue | Stop-Process -Force

$Targets = @{
    'glazewm\config.yaml' = Join-Path $env:USERPROFILE '.glzr\glazewm\config.yaml'
    'yasb\config.yaml'    = Join-Path $env:USERPROFILE '.config\yasb\config.yaml'
    'yasb\styles.css'     = Join-Path $env:USERPROFILE '.config\yasb\styles.css'
}
foreach ($src in $Targets.Keys) {
    $saved = Join-Path $Backup $src
    $dst = $Targets[$src]
    if (Test-Path $saved) { Copy-Item $saved $dst -Force; Say "Remis : $dst" }
    elseif (Test-Path $dst) { Remove-Item $dst -Force; Say "Retiré : $dst" }
}

$startupLnk = Join-Path ([Environment]::GetFolderPath('Startup')) 'GlazeWM.lnk'
if (Test-Path $startupLnk) { Remove-Item $startupLnk -Force }
$yasbc = (Get-Command yasbc.exe -ErrorAction SilentlyContinue).Source
if ($yasbc) { & $yasbc disable-autostart | Out-Null }

$bin = Join-Path $Backup 'StuckRects3.bin'
$tb = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StuckRects3'
if (Test-Path $bin) {
    Set-ItemProperty -Path $tb -Name Settings -Value ([IO.File]::ReadAllBytes($bin))
    Stop-Process -Name explorer -Force
    Say 'Barre des tâches Windows restaurée'
}

if ($Uninstall) {
    foreach ($id in 'glzr-io.glazewm', 'AmN.yasb', 'Flow-Launcher.Flow-Launcher') {
        winget uninstall --id $id -e --silent
    }
}
Say 'Terminé. Les polices restent installées (inoffensives).'
