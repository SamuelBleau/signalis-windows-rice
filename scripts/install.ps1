#Requires -Version 5.1
<#
  Installe le rice « Interface Replika ».
  1. génère les configs (build)   2. sauvegarde l'existant   3. installe chaque module   4. lance les outils
  Options :
    -Only glazewm,yasb   n'installer que ces modules
    -Skip taskbar        ignorer ces modules (ex. garder la barre des tâches Windows)
    -SkipApps            ne pas passer par winget (configs seulement)
    -NoLaunch            ne pas lancer les outils à la fin
  Annuler : .\scripts\restore.ps1
#>
param([string[]]$Only, [string[]]$Skip, [switch]$SkipApps, [switch]$NoLaunch)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'lib\Replika.psm1') -Force

$modules = @(Get-ReplikaModules $Only $Skip)
Invoke-ReplikaBuild $modules
$backup = New-ReplikaBackup $modules
foreach ($m in $modules) { Install-ReplikaModule $m -SkipApps:$SkipApps }
if (-not $NoLaunch) { foreach ($m in $modules) { Start-ReplikaModule $m } }

Write-Replika "Terminé. Pour annuler : .\scripts\restore.ps1 (sauvegarde : $backup)"
