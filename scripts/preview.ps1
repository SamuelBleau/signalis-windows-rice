#Requires -Version 5.1
<#
  Aperçu de la barre dans le navigateur, avec des données imitées (pas besoin de Zebar).
  Génère dist\, lance un petit serveur local puis ouvre la page.
  Exemple : .\scripts\preview.ps1            (sur secteur)
            .\scripts\preview.ps1 -Battery   (mode économe)
  Ctrl+C pour arrêter.
#>
param([int]$Port = 8765, [switch]$Battery)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'lib\Replika.psm1') -Force
Invoke-ReplikaBuild (Get-ReplikaModules -Only zebar)

$root = Get-RepoRoot
$types = @{ '.html' = 'text/html'; '.css' = 'text/css'; '.js' = 'text/javascript'; '.json' = 'application/json'; '.svg' = 'image/svg+xml'; '.png' = 'image/png' }
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")
$listener.Start()
$url = "http://localhost:$Port/modules/zebar/dev/preview.html"
if ($Battery) { $url += '?battery' }
Write-Replika "Aperçu : $url (Ctrl+C pour arrêter)"
Start-Process $url
try {
    while ($listener.IsListening) {
        $ctx = $listener.GetContext()
        $rel = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath.TrimStart('/')) -replace '/', '\'
        $path = [IO.Path]::GetFullPath((Join-Path $root $rel))
        if ($path.StartsWith($root) -and (Test-Path $path -PathType Leaf)) {
            $bytes = [IO.File]::ReadAllBytes($path)
            $ext = [IO.Path]::GetExtension($path)
            if ($types.ContainsKey($ext)) { $ctx.Response.ContentType = $types[$ext] }
            $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
        } else { $ctx.Response.StatusCode = 404 }
        $ctx.Response.Close()
    }
} finally { $listener.Stop() }
