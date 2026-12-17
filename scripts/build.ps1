#Requires -Version 5.1
<#
  Génère les configs finales dans dist\ à partir de theme\tokens.json et des modèles de modules\.
  Exemple : .\scripts\build.ps1            (tous les modules actifs)
            .\scripts\build.ps1 -Only zebar
#>
param([string[]]$Only, [string[]]$Skip)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'lib\Replika.psm1') -Force
Invoke-ReplikaBuild (Get-ReplikaModules $Only $Skip)
