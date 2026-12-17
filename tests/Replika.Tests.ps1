# Tests Pester 5 de la bibliothèque commune et des modules.
# Lancer : Invoke-Pester .\tests

BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '..\scripts\lib\Replika.psm1') -Force
    $script:Root = Get-RepoRoot
}

Describe 'Jetons' {
    It 'aplatit tokens.json en clés pointées' {
        $t = Get-Tokens
        $t['color.rot'] | Should -Match '^#[0-9A-Fa-f]{6}$'
        $t['font.display'] | Should -Not -BeNullOrEmpty
        $t['layout.bar_height'] | Should -Match '^\d+$'
    }
    It 'garde la place de la barre au-dessus des fenêtres' {
        $t = Get-Tokens
        [int]$t['layout.gap_top'] | Should -BeGreaterOrEqual ([int]$t['layout.bar_height'])
    }
    It 'ignore les clés de commentaire' {
        (Get-Tokens).Keys | Where-Object { $_ -like '*$*' } | Should -BeNullOrEmpty
    }
}

Describe 'Expand-Template' {
    It 'remplace les jetons connus' {
        Expand-Template 'a {{ x.y }} b {{x.y}}' @{ 'x.y' = '1' } 'test' | Should -Be 'a 1 b 1'
    }
    It 'refuse un jeton inconnu' {
        { Expand-Template '{{nope.nope}}' @{} 'test' } | Should -Throw '*nope.nope*'
    }
    It 'laisse intact un texte sans jeton' {
        Expand-Template 'body { color: red; }' @{} 'test' | Should -Be 'body { color: red; }'
    }
}

Describe 'Modules' {
    It 'trouve tous les modules actifs' {
        $names = (Get-ReplikaModules).Name
        $names | Should -Contain 'glazewm'
        $names | Should -Contain 'zebar'
    }
    It 'filtre avec -Only et -Skip' {
        (Get-ReplikaModules -Only zebar).Name | Should -Be @('zebar')
        (Get-ReplikaModules -Skip zebar).Name | Should -Not -Contain 'zebar'
    }
    It 'donne aux polices un nom de fichier local sans caractère générique' {
        foreach ($f in (Get-ReplikaModules -Only fonts).Spec.fonts) {
            $name = if ($f.PSObject.Properties['file']) { $f.file } else { [Uri]::UnescapeDataString(($f.url -split '/')[-1]) }
            $name | Should -Not -Match '[\[\]\*\?]' -Because $f.name
        }
    }
    It 'a un manifeste avec une description pour chaque module' {
        foreach ($m in Get-ReplikaModules) { $m.Spec.description | Should -Not -BeNullOrEmpty -Because $m.Name }
    }
}

Describe 'Build' {
    BeforeAll { Invoke-ReplikaBuild (Get-ReplikaModules) 6>$null }

    It 'ne laisse aucun jeton dans dist' {
        Get-ChildItem (Join-Path $script:Root 'dist') -Recurse -File |
            Select-String -Pattern '\{\{\s*[\w\.]+\s*\}\}' |
            Should -BeNullOrEmpty
    }
    It 'produit des JSON valides' {
        foreach ($f in Get-ChildItem (Join-Path $script:Root 'dist') -Recurse -Filter *.json) {
            { Get-Content $f.FullName -Raw | ConvertFrom-Json } | Should -Not -Throw -Because $f.Name
        }
    }
    It 'produit des XAML bien formés' {
        foreach ($f in Get-ChildItem (Join-Path $script:Root 'dist') -Recurse -Filter *.xaml) {
            { [xml](Get-Content $f.FullName -Raw -Encoding UTF8) } | Should -Not -Throw -Because $f.Name
        }
    }
}

Describe 'Merge-JsonSettings' {
    It 'change seulement les clés fournies et ignore les commentaires' {
        InModuleScope Replika {
            $from = Join-Path $TestDrive 'from.json'
            $into = Join-Path $TestDrive 'into.json'
            Set-Content $from '{ "$comment": "x", "Theme": "SignalisInventar", "WindowSize": 640 }' -Encoding UTF8
            Set-Content $into '{ "Theme": "Darker", "Hotkey": "Alt + Space", "PluginSettings": { "a": { "b": 1 } } }' -Encoding UTF8
            Merge-JsonSettings $from $into
            $r = Get-Content $into -Raw | ConvertFrom-Json
            $r.Theme | Should -Be 'SignalisInventar'
            $r.WindowSize | Should -Be 640
            $r.Hotkey | Should -Be 'Alt + Space'
            $r.PluginSettings.a.b | Should -Be 1
            $r.PSObject.Properties.Name | Should -Not -Contain '$comment'
        }
    }
    It 'crée le fichier s''il n''existe pas' {
        InModuleScope Replika {
            $from = Join-Path $TestDrive 'from2.json'
            $into = Join-Path $TestDrive 'absent\Settings.json'
            Set-Content $from '{ "Theme": "SignalisInventar" }' -Encoding UTF8
            New-Item -ItemType Directory -Force (Split-Path $into) | Out-Null
            Merge-JsonSettings $from $into
            (Get-Content $into -Raw | ConvertFrom-Json).Theme | Should -Be 'SignalisInventar'
        }
    }
}

Describe 'Sons' {
    It 'chaque son utilisé a sa source dans import' {
        $spec = (Get-ReplikaModules -Only sounds).Spec
        foreach ($p in $spec.sounds.PSObject.Properties) {
            if ($p.Name.StartsWith('$')) { continue }
            $p.Value | Should -Match '\.wav$' -Because $p.Name
            $spec.import.PSObject.Properties.Name | Should -Contain $p.Value -Because $p.Name
        }
    }
}

Describe 'Restauration' {
    It 'retrouve l''état d''origine d''un fichier dans les sauvegardes' {
        InModuleScope Replika {
            $old = Join-Path $TestDrive '20260101-000000'      # ancienne sauvegarde, sans manifeste
            $mid = Join-Path $TestDrive '20260102-000000'      # le fichier venait déjà du rice
            $new = Join-Path $TestDrive '20260103-000000'      # le fichier n'existait pas
            foreach ($d in $old, $mid, $new) { New-Item -ItemType Directory -Force (Join-Path $d 'm') | Out-Null }
            Set-Content (Join-Path $old 'm\a.txt') 'origine'
            '{ "files": [ { "template": "b.txt", "existed": true, "rice": true } ], "sounds": {} }' | Set-Content (Join-Path $mid 'm\_backup.json')
            '{ "files": [ { "template": "b.txt", "existed": false, "rice": false } ], "sounds": {} }' | Set-Content (Join-Path $new 'm\_backup.json')
            $all = @($old, $mid, $new)
            Find-OriginalFile 'm' 'a.txt' $all | Should -Be (Join-Path $old 'm\a.txt')
            Find-OriginalFile 'm' 'b.txt' $all | Should -Be ''
            Find-OriginalFile 'm' 'c.txt' $all | Should -BeNullOrEmpty
        }
    }
    It 'ignore un son qui venait déjà du rice' {
        InModuleScope Replika {
            $a = Join-Path $TestDrive 's1'; $b = Join-Path $TestDrive 's2'
            foreach ($d in $a, $b) { New-Item -ItemType Directory -Force (Join-Path $d 'sounds') | Out-Null }
            $ours = (Join-Path $script:SoundsDir 'bip.wav') -replace '\\', '\\'   # JSON : chaque \ doublé (le remplacement n'échappe pas)
            ('{ "files": [], "sounds": { ".Default": "' + $ours + '" } }') | Set-Content (Join-Path $a 'sounds\_backup.json')
            '{ "files": [], "sounds": { ".Default": "C:\\Windows\\Media\\ding.wav" } }' | Set-Content (Join-Path $b 'sounds\_backup.json')
            Find-OriginalSound 'sounds' '.Default' @($a, $b) | Should -Be 'C:\Windows\Media\ding.wav'
        }
    }
}

