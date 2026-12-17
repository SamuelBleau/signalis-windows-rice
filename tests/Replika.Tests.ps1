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
}
