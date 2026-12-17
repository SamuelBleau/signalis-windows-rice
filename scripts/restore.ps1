#Requires -Version 5.1
<#
  Revient à l'état d'avant l'installation. Chaque fichier et chaque son reprend son état d'origine,
  cherché de la plus ancienne sauvegarde à la plus récente (ou seulement dans -Backup <dossier>).
  Options : -Only / -Skip comme install.ps1, -RemoveApps pour désinstaller aussi les applications.
  Les polices restent installées.
#>
param([string]$Backup, [string[]]$Only, [string[]]$Skip, [switch]$RemoveApps)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'lib\Replika.psm1') -Force

if ($Backup) {
    if (-not (Test-Path $Backup)) { throw "Sauvegarde introuvable : $Backup" }
    Write-Replika "Restauration depuis $Backup"
} else {
    if (-not (Get-OriginalBackup)) { throw 'Aucune sauvegarde trouvée.' }
    Write-Replika "Restauration de l'état d'origine depuis $(Join-Path $env:USERPROFILE '.signalis-rice-backup')"
}
$modules = @(Get-ReplikaModules $Only $Skip)
[array]::Reverse($modules)
foreach ($m in $modules) { Uninstall-ReplikaModule $m $Backup -RemoveApps:$RemoveApps }
Write-Replika 'Terminé.'
