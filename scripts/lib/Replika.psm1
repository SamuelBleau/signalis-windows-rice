# Replika.psm1 · fonctions partagées par build, install et restore.
# Compatible Windows PowerShell 5.1 et PowerShell 7.

# Toute erreur arrête l'installation (un module a sa propre préférence, indépendante du script appelant).
$ErrorActionPreference = 'Stop'

$script:Root    = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$script:Utf8    = New-Object System.Text.UTF8Encoding $false
$script:Backups = Join-Path $env:USERPROFILE '.signalis-rice-backup'
$script:TaskbarKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StuckRects3'
$script:SoundsKey  = 'HKCU:\AppEvents\Schemes\Apps\.Default'
$script:SchemeKey  = 'HKCU:\AppEvents\Schemes'
$script:SoundsDir  = Join-Path $env:LOCALAPPDATA 'SignalisRice\sounds'

function Write-Replika([string]$Text) { Write-Host "[REPLIKA] $Text" -ForegroundColor Red }

function Get-RepoRoot { $script:Root }

function Read-Json([string]$Path) {
    Get-Content -LiteralPath $Path -Raw -Encoding UTF8 | ConvertFrom-Json
}

# Aplati tokens.json en table « color.rot » -> « #C41E24 ».
function Get-Tokens {
    $table = @{}
    function Add-Node($Node, [string]$Prefix) {
        foreach ($p in $Node.PSObject.Properties) {
            if ($p.Name.StartsWith('$')) { continue }
            $key = if ($Prefix) { "$Prefix.$($p.Name)" } else { $p.Name }
            if ($p.Value -is [System.Management.Automation.PSCustomObject]) { Add-Node $p.Value $key }
            else { $table[$key] = [string]$p.Value }
        }
    }
    Add-Node (Read-Json (Join-Path $script:Root 'theme\tokens.json')) ''
    $table
}

function Expand-Template([string]$Text, [hashtable]$Tokens, [string]$Source) {
    $out = [regex]::Replace($Text, '\{\{\s*([\w\.]+)\s*\}\}', {
        param($m)
        $k = $m.Groups[1].Value
        if (-not $Tokens.ContainsKey($k)) { throw "Jeton inconnu '{{$k}}' dans $Source" }
        $Tokens[$k]
    })
    $out
}

function Expand-TargetPath([string]$Path) { [Environment]::ExpandEnvironmentVariables($Path) }

# Liste des modules actifs (modules.json), filtrée par -Only / -Skip.
function Get-ReplikaModules([string[]]$Only, [string[]]$Skip) {
    $names = (Read-Json (Join-Path $script:Root 'modules.json')).enabled
    if ($Only) { $names = $names | Where-Object { $Only -contains $_ } }
    if ($Skip) { $names = $names | Where-Object { $Skip -notcontains $_ } }
    foreach ($n in $names) {
        $dir = Join-Path $script:Root "modules\$n"
        $manifest = Join-Path $dir 'module.json'
        if (-not (Test-Path $manifest)) { throw "Module introuvable : $n" }
        [pscustomobject]@{ Name = $n; Dir = $dir; Spec = (Read-Json $manifest) }
    }
}

# Fichiers d'un module. Une entrée { "dir": "x", "target": "..." } couvre tout le dossier x.
function Get-ModuleFiles($Module) {
    if (-not $Module.Spec.PSObject.Properties['files']) { return @() }
    foreach ($entry in @($Module.Spec.files)) {
        if ($entry.PSObject.Properties['dir']) {
            $base = Join-Path $Module.Dir $entry.dir
            foreach ($file in Get-ChildItem -LiteralPath $base -Recurse -File) {
                $rel = $file.FullName.Substring($base.Length).TrimStart('\', '/')
                [pscustomobject]@{ template = (Join-Path $entry.dir $rel); target = (Join-Path $entry.target $rel) }
            }
        } else { $entry }
    }
}

# Génère dist\<module>\<fichier> à partir des modèles.
function Invoke-ReplikaBuild($Modules) {
    $tokens = Get-Tokens
    $dist = Join-Path $script:Root 'dist'
    foreach ($m in $Modules) {
        foreach ($f in (Get-ModuleFiles $m)) {
            $src = Join-Path $m.Dir $f.template
            $dst = Join-Path $dist "$($m.Name)\$($f.template)"
            New-Item -ItemType Directory -Force -Path (Split-Path $dst) | Out-Null
            $text = Expand-Template ([IO.File]::ReadAllText($src, [Text.Encoding]::UTF8)) $tokens $src
            [IO.File]::WriteAllText($dst, $text, $script:Utf8)
            Write-Replika "Généré : dist\$($m.Name)\$($f.template)"
        }
    }
}

# Sauvegarde l'existant avant installation. Pour chaque module, un manifeste
# (_backup.json) note si chaque fichier existait et s'il venait déjà du rice :
# la restauration peut ainsi retrouver l'état d'origine même pour un module ajouté plus tard.
function New-ReplikaBackup($Modules) {
    $dir = Join-Path $script:Backups (Get-Date -Format 'yyyyMMdd-HHmmss')
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    foreach ($m in $Modules) {
        $entries = @()
        foreach ($f in (Get-ModuleFiles $m)) {
            $target = Expand-TargetPath $f.target
            $built = Join-Path $script:Root "dist\$($m.Name)\$($f.template)"
            $existed = Test-Path -LiteralPath $target
            $rice = $existed -and (Test-Path -LiteralPath $built) -and
                ((Get-FileHash -LiteralPath $target).Hash -eq (Get-FileHash -LiteralPath $built).Hash)
            if ($existed -and -not $rice) {
                $to = Join-Path $dir "$($m.Name)\$($f.template)"
                New-Item -ItemType Directory -Force -Path (Split-Path $to) | Out-Null
                Copy-Item -LiteralPath $target $to -Force
            }
            $entries += [pscustomobject]@{ template = $f.template; existed = $existed; rice = $rice }
        }
        $sounds = @{}
        foreach ($e in (Get-ModuleSounds $m)) { $sounds[$e.event] = Get-SoundValue $e.event }
        if ($sounds.Count) { $sounds['$scheme'] = Get-SoundScheme }
        $manifest = Join-Path $dir "$($m.Name)\_backup.json"
        New-Item -ItemType Directory -Force -Path (Split-Path $manifest) | Out-Null
        [IO.File]::WriteAllText($manifest, ([pscustomobject]@{ files = $entries; sounds = $sounds } | ConvertTo-Json -Depth 5), $script:Utf8)
    }
    if (Test-Path $script:TaskbarKey) {
        [IO.File]::WriteAllBytes((Join-Path $dir 'taskbar.bin'), (Get-ItemProperty $script:TaskbarKey).Settings)
    }
    Write-Replika "Sauvegarde : $dir"
    $dir
}

# Sauvegardes de la plus ancienne à la plus récente.
function Get-ReplikaBackups {
    if (-not (Test-Path $script:Backups)) { return @() }
    @(Get-ChildItem $script:Backups -Directory | Sort-Object Name | ForEach-Object { $_.FullName })
}

# La plus ancienne sauvegarde = l'état d'origine, avant toute installation du rice.
# (Relancer install.ps1 crée de nouvelles sauvegardes qui contiennent déjà le rice.)
function Get-OriginalBackup {
    $all = @(Get-ReplikaBackups)
    if ($all.Count) { $all[0] } else { $null }
}

# Retrouve l'état d'origine d'un fichier : la plus ancienne sauvegarde qui le connaît
# et où il ne venait pas déjà du rice. Renvoie le chemin de la copie, '' si le fichier
# n'existait pas, $null si aucune sauvegarde n'en parle.
function Find-OriginalFile([string]$Module, [string]$Template, [string[]]$Backups) {
    foreach ($b in $Backups) {
        $copy = Join-Path $b "$Module\$Template"
        $manifest = Join-Path $b "$Module\_backup.json"
        if (Test-Path -LiteralPath $manifest) {
            $entry = @((Read-Json $manifest).files) | Where-Object { $_.template -eq $Template } | Select-Object -First 1
            if (-not $entry -or $entry.rice) { continue }
            if ($entry.existed) { return $copy } else { return '' }
        }
        if (Test-Path -LiteralPath $copy) { return $copy }   # ancienne sauvegarde, sans manifeste
    }
    $null
}

# Même chose pour le son d'un événement Windows. $null si aucune sauvegarde n'en parle.
function Find-OriginalSound([string]$Module, [string]$EventName, [string[]]$Backups) {
    foreach ($b in $Backups) {
        $manifest = Join-Path $b "$Module\_backup.json"
        if (-not (Test-Path -LiteralPath $manifest)) { continue }
        $sounds = (Read-Json $manifest).sounds
        if (-not $sounds -or -not $sounds.PSObject.Properties[$EventName]) { continue }
        $value = [string]$sounds.$EventName
        if ($EventName -eq '$scheme') { return $value }
        if ($value.StartsWith($script:SoundsDir, [StringComparison]::OrdinalIgnoreCase)) { continue }
        return $value
    }
    $null
}

# ── Sons Windows ────────────────────────────────────────────────────────────
# module.json : "sounds": { "Notification.Default": "notification.wav", … }
# Les WAV viennent de assets/private/sounds/ (jamais versionnés).
function Get-ModuleSounds($Module) {
    if (-not $Module.Spec.PSObject.Properties['sounds']) { return @() }
    foreach ($p in $Module.Spec.sounds.PSObject.Properties) {
        if ($p.Name.StartsWith('$')) { continue }
        [pscustomobject]@{ event = $p.Name; file = [string]$p.Value }
    }
}

function Get-SoundValue([string]$EventName) {
    $key = Join-Path $script:SoundsKey "$EventName\.Current"
    if (-not (Test-Path -LiteralPath $key)) { return '' }
    $v = (Get-Item -LiteralPath $key).GetValue('')
    if ($v) { [string]$v } else { '' }
}

function Set-SoundValue([string]$EventName, [string]$Value) {
    $key = Join-Path $script:SoundsKey "$EventName\.Current"
    if (-not (Test-Path -LiteralPath $key)) { New-Item -Path $key -Force | Out-Null }
    Set-Item -LiteralPath $key -Value $Value
}

# Jeu de sons actif. Windows ignore les sons modifiés tant que le jeu actif
# n'est pas « .Current » (ce que fait le panneau Sons quand on change un son).
function Get-SoundScheme {
    if (-not (Test-Path $script:SchemeKey)) { return '' }
    $v = (Get-Item $script:SchemeKey).GetValue('')
    if ($v) { [string]$v } else { '' }
}

function Set-SoundScheme([string]$Value) {
    if (-not (Test-Path $script:SchemeKey)) { New-Item -Path $script:SchemeKey -Force | Out-Null }
    Set-Item -Path $script:SchemeKey -Value $Value
}

function Install-Sounds($Module) {
    Set-SoundScheme '.Current'
    $src = Join-Path $script:Root 'assets\private\sounds'
    New-Item -ItemType Directory -Force -Path $script:SoundsDir | Out-Null
    foreach ($e in (Get-ModuleSounds $Module)) {
        $wav = Join-Path $src $e.file
        if (-not (Test-Path -LiteralPath $wav)) { Write-Warning "Son absent : $wav (voir scripts\import-sounds.ps1)"; continue }
        $to = Join-Path $script:SoundsDir $e.file
        # Windows garde les sons en cours d'usage ouverts : on ne recopie que si le fichier a changé.
        $same = (Test-Path -LiteralPath $to) -and ((Get-FileHash -LiteralPath $to).Hash -eq (Get-FileHash -LiteralPath $wav).Hash)
        if (-not $same) {
            try { Copy-Item -LiteralPath $wav $to -Force -ErrorAction Stop }
            catch { Write-Warning "Son en cours d'utilisation, non remplacé : $to (relancez après redémarrage)"; continue }
        }
        Set-SoundValue $e.event $to
        Write-Replika "Son : $($e.event) -> $($e.file)"
    }
}

# Recharge le PATH après une installation winget, pour trouver les nouveaux exécutables sans rouvrir PowerShell.
function Update-SessionPath {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
}

function Resolve-Exe([string]$Name, [string]$Fallback) {
    $cmd = Get-Command $Name -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    if ($Fallback) { $p = Expand-TargetPath $Fallback; if (Test-Path $p) { return $p } }
    $null
}

function Set-TaskbarAutoHide([bool]$On) {
    if (-not (Test-Path $script:TaskbarKey)) { return }
    $v = (Get-ItemProperty $script:TaskbarKey).Settings
    $v[8] = if ($On) { 3 } else { 2 }
    Set-ItemProperty -Path $script:TaskbarKey -Name Settings -Value $v
    Stop-Process -Name explorer -Force
}

function Install-Fonts($Spec) {
    $dir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
    $reg = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    foreach ($font in $Spec.fonts) {
        $name = if ($font.PSObject.Properties['file']) { $font.file } else { [Uri]::UnescapeDataString(($font.url -split '/')[-1]) }
        if ($name -match '[\[\]\*\?]') { throw "Nom de police invalide '$name' : ajoutez une clé 'file' dans module.json" }
        $file = Join-Path $dir $name
        if (-not (Test-Path -LiteralPath $file)) { Invoke-WebRequest -Uri $font.url -OutFile $file -UseBasicParsing }
        New-ItemProperty -Path $reg -Name "$($font.name) (TrueType)" -Value $file -PropertyType String -Force | Out-Null
        Write-Replika "Police : $($font.name)"
    }
}

# Installe un module : application, polices, fichiers, démarrage auto, réglage système.
# Fusionne les clés d'un fichier JSON (sauf les clés « $… ») dans un fichier de réglages
# existant, sans toucher aux autres clés. Crée le fichier s'il n'existe pas encore.
function Merge-JsonSettings([string]$From, [string]$Into) {
    $values = [IO.File]::ReadAllText($From, [Text.Encoding]::UTF8) | ConvertFrom-Json
    $current = New-Object psobject
    if (Test-Path -LiteralPath $Into) {
        $raw = [IO.File]::ReadAllText($Into, [Text.Encoding]::UTF8)
        if ($raw.Trim()) { $current = $raw | ConvertFrom-Json }
    }
    foreach ($p in $values.PSObject.Properties) {
        if ($p.Name.StartsWith('$')) { continue }
        $current | Add-Member -NotePropertyName $p.Name -NotePropertyValue $p.Value -Force
    }
    [IO.File]::WriteAllText($Into, ($current | ConvertTo-Json -Depth 50), $script:Utf8)
}

function Install-ReplikaModule($Module, [switch]$SkipApps) {
    $s = $Module.Spec
    Write-Replika "── $($Module.Name) : $($s.description)"
    if ($s.PSObject.Properties['winget'] -and -not $SkipApps) {
        winget install --id $s.winget -e --silent --accept-source-agreements --accept-package-agreements
        Update-SessionPath
    }
    if ($s.PSObject.Properties['fonts']) { Install-Fonts $s }
    if ($s.PSObject.Properties['sounds']) { Install-Sounds $Module }
    $files = @(Get-ModuleFiles $Module)
    # Un outil réécrit ses réglages en quittant : on l'arrête avant de les fusionner.
    if ($files | Where-Object { $_.PSObject.Properties['merge'] -and $_.merge }) { Stop-ReplikaProcess $Module }
    foreach ($f in $files) {
        $target = Expand-TargetPath $f.target
        $built = Join-Path $script:Root "dist\$($Module.Name)\$($f.template)"
        New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
        if ($f.PSObject.Properties['merge'] -and $f.merge) {
            Merge-JsonSettings $built $target
            Write-Replika "Réglages fusionnés : $target"
        } else {
            Copy-Item $built $target -Force
            Write-Replika "Copié : $target"
        }
    }
    if ($s.PSObject.Properties['autostart']) {
        $a = $s.autostart
        if ($a.PSObject.Properties['shortcut']) {
            $exe = Resolve-Exe $a.exe $a.fallback
            if ($exe) {
                $lnk = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path ([Environment]::GetFolderPath('Startup')) "$($a.shortcut).lnk"))
                $lnk.TargetPath = $exe
                if ($a.PSObject.Properties['args']) { $lnk.Arguments = $a.args }
                $lnk.Save()
            }
        }
        if ($a.PSObject.Properties['command']) {
            $exe = Resolve-Exe $a.command
            if ($exe) { & $exe $a.enable | Out-Null }
        }
    }
    if ($s.PSObject.Properties['tweak'] -and $s.tweak -eq 'taskbar-autohide') { Set-TaskbarAutoHide $true }
}

# Arrête un outil : sa commande de sortie propre (autostart.exit) si elle existe,
# sinon Stop-Process. Un refus (processus lancé en admin) ne bloque pas le script.
function Stop-ReplikaProcess($Module) {
    $s = $Module.Spec
    if (-not $s.PSObject.Properties['stop']) { return }
    $a = $null
    if ($s.PSObject.Properties['autostart']) { $a = $s.autostart }
    if ($a -and $a.PSObject.Properties['exit']) {
        $exe = Resolve-Exe $a.exe $a.fallback
        if ($exe) { Start-Process $exe -ArgumentList $a.exit -WindowStyle Hidden -Wait }
    }
    $running = Get-Process $s.stop -ErrorAction SilentlyContinue
    if ($running) {
        try { $running | Stop-Process -Force -ErrorAction Stop }
        catch { Write-Warning "Impossible d'arrêter $($s.stop -join ', ') : fermez-le à la main, puis relancez." }
    }
    Start-Sleep -Milliseconds 800
}

function Start-ReplikaModule($Module) {
    $s = $Module.Spec
    if (-not $s.PSObject.Properties['autostart']) { return }
    $a = $s.autostart
    if ($a.PSObject.Properties['shortcut']) {
        $exe = Resolve-Exe $a.exe $a.fallback
        if (-not $exe) { return }
        # Déjà lancé : on recharge la config (reload) ou on arrête pour relancer,
        # sinon l'outil garderait l'ancienne config.
        if ($s.PSObject.Properties['stop'] -and (Get-Process $s.stop -ErrorAction SilentlyContinue)) {
            if ($a.PSObject.Properties['reload']) {
                Start-Process $exe -ArgumentList $a.reload -WindowStyle Hidden
                Write-Replika "Config rechargée : $($Module.Name)"
                return
            }
            Stop-ReplikaProcess $Module
        }
        if ($a.PSObject.Properties['args']) { Start-Process $exe -ArgumentList $a.args } else { Start-Process $exe }
    }
    if ($a.PSObject.Properties['command']) {
        $exe = Resolve-Exe $a.command
        if ($exe) { & $exe $a.start 2>$null }
    }
}

# -Backup force une sauvegarde précise ; sinon chaque fichier et chaque son reprend
# son état d'origine, cherché de la plus ancienne sauvegarde à la plus récente.
function Uninstall-ReplikaModule($Module, [string]$Backup, [switch]$RemoveApps) {
    $s = $Module.Spec
    Write-Replika "── $($Module.Name)"
    Stop-ReplikaProcess $Module
    $backups = if ($Backup) { @($Backup) } else { @(Get-ReplikaBackups) }
    foreach ($f in (Get-ModuleFiles $Module)) {
        $target = Expand-TargetPath $f.target
        $saved = Find-OriginalFile $Module.Name $f.template $backups
        if ($saved) { Copy-Item -LiteralPath $saved $target -Force; Write-Replika "Remis : $target" }
        elseif (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target -Force; Write-Replika "Retiré : $target" }
    }
    foreach ($e in (Get-ModuleSounds $Module)) {
        $value = Find-OriginalSound $Module.Name $e.event $backups
        if ($null -eq $value) { $value = '' }
        Set-SoundValue $e.event $value
        Write-Replika "Son remis : $($e.event)"
    }
    if (@(Get-ModuleSounds $Module).Count) {
        $scheme = Find-OriginalSound $Module.Name '$scheme' $backups
        if ($scheme) { Set-SoundScheme $scheme }
    }
    if ($s.PSObject.Properties['autostart']) {
        $a = $s.autostart
        if ($a.PSObject.Properties['shortcut']) {
            $lnk = Join-Path ([Environment]::GetFolderPath('Startup')) "$($a.shortcut).lnk"
            if (Test-Path $lnk) { Remove-Item $lnk -Force }
        }
        if ($a.PSObject.Properties['command']) {
            $exe = Resolve-Exe $a.command
            if ($exe) { & $exe $a.disable | Out-Null }
        }
    }
    if ($s.PSObject.Properties['tweak'] -and $s.tweak -eq 'taskbar-autohide') {
        $bin = Join-Path $backups[0] 'taskbar.bin'
        if (Test-Path $bin) {
            Set-ItemProperty -Path $script:TaskbarKey -Name Settings -Value ([IO.File]::ReadAllBytes($bin))
            Stop-Process -Name explorer -Force
        } else { Set-TaskbarAutoHide $false }
    }
    if ($RemoveApps -and $s.PSObject.Properties['winget']) { winget uninstall --id $s.winget -e --silent }
}

Export-ModuleMember -Function *-Replika*, Get-RepoRoot, Get-Tokens, Expand-Template, Get-OriginalBackup, Get-ReplikaModules, Get-ReplikaBackups
