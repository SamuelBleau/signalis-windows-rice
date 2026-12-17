#Requires -Version 5.1
<#
  Copie dans assets/private/<dossier>/ les fichiers qu'un module choisit dans un pack
  local (clé « import » de son module.json). Ces fichiers ne sont jamais versionnés.
  Exemple : .\scripts\import-assets.ps1 -Module sounds -From "C:\...\SIGNALIS_Shared_Audio"
#>
param(
    [Parameter(Mandatory)][string]$Module,
    [Parameter(Mandatory)][string]$From,
    [string]$Into
)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'lib\Replika.psm1') -Force

$m = @(Get-ReplikaModules -Only $Module)
if (-not $m) { throw "Module inconnu : $Module" }
if (-not $m[0].Spec.PSObject.Properties['import']) { throw "Le module $Module n'a pas de clé « import »." }
if (-not $Into) { $Into = $Module }
$dest = Join-Path (Get-RepoRoot) "assets\private\$Into"
New-Item -ItemType Directory -Force -Path $dest | Out-Null

$missing = 0
foreach ($p in $m[0].Spec.import.PSObject.Properties) {
    if ($p.Name.StartsWith('$')) { continue }
    $src = Join-Path $From $p.Value
    if (Test-Path -LiteralPath $src) {
        Copy-Item -LiteralPath $src (Join-Path $dest $p.Name) -Force
        Write-Replika "Importé : $($p.Name)  <-  $($p.Value)"
    } else {
        Write-Warning "Introuvable : $src"
        $missing++
    }
}
Write-Replika "Terminé ($missing manquant(s)). Fichiers dans $dest"
