#Requires -Version 5.1
<#
  Revient à l'état d'avant l'installation, depuis la plus ancienne sauvegarde, c'est-à-dire l'état d'origine (ou -Backup <dossier>).
  Options : -Only / -Skip comme install.ps1, -RemoveApps pour désinstaller aussi les applications.
  Les polices restent installées.
#>
param([string]$Backup, [string[]]$Only, [string[]]$Skip, [switch]$RemoveApps)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'lib\Replika.psm1') -Force

if (-not $Backup) { $Backup = Get-OriginalBackup }
if (-not $Backup -or -not (Test-Path $Backup)) { throw 'Aucune sauvegarde trouvée.' }
Write-Replika "Restauration depuis $Backup"
$modules = @(Get-ReplikaModules $Only $Skip)
[array]::Reverse($modules)
foreach ($m in $modules) { Uninstall-ReplikaModule $m $Backup -RemoveApps:$RemoveApps }
Write-Replika 'Terminé.'
