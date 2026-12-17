# Workflow

Toutes les commandes se lancent dans PowerShell, à la racine du dépôt, après `Set-ExecutionPolicy -Scope Process Bypass`.

## Modifier le thème

1. Changez la valeur dans [`theme/tokens.json`](../theme/tokens.json) (par exemple `color.rot` ou `identity.code`).
2. Appliquez seulement les configs, sans réinstaller les applications :

   ```powershell
   .\scripts\install.ps1 -SkipApps -NoLaunch -Only glazewm,zebar
   ```

3. Rechargez : `alt + shift + r` pour GlazeWM ; pour Zebar, clic droit sur son icône puis relancez le widget `bar`.

Pour ajouter un jeton : ajoutez la clé dans `tokens.json`, citez-la dans un modèle avec `{{groupe.cle}}`, puis documentez-la dans [direction-artistique.md](direction-artistique.md).

## Modifier la barre

1. Lancez l'aperçu, qui s'ouvre dans votre navigateur avec des données imitées :

   ```powershell
   .\scripts\preview.ps1            # sur secteur
   .\scripts\preview.ps1 -Battery   # mode économe
   ```

2. Modifiez `modules/zebar/pack/styles/bar.css` ou un fichier de `modules/zebar/pack/js/components/`.
3. Relancez `preview.ps1` (il régénère `dist\`) puis rechargez la page.
4. Une fois satisfait, appliquez : `.\scripts\install.ps1 -SkipApps -Only zebar`.

### Ajouter un composant à la barre

1. Créez `modules/zebar/pack/js/components/<nom>.js` qui exporte `function <nom>(root, outputs)`. Utilisez `render(root, cle, () => h(...))` pour ne redessiner que si la clé change.
2. Ajoutez un conteneur `<div id="<nom>"></div>` dans `bar.html`, dans la bonne section.
3. Importez-le et ajoutez la ligne `[<nom>, '<nom>']` dans `components` de `js/main.js`.
4. S'il a besoin d'un nouveau provider Zebar, déclarez-le dans `createProviderGroup` de `main.js` et ajoutez une fausse valeur dans `modules/zebar/dev/mock-zebar.js`.
5. Stylez-le dans `bar.css` avec les variables de `tokens.css`, jamais de couleur en dur.

## Ajouter un module

1. Créez `modules/<nom>/module.json` (clés : [architecture.md](architecture.md#manifeste-de-module)).
2. Placez les modèles de config à côté, avec des jetons à la place des valeurs de DA.
3. Ajoutez `<nom>` dans `modules.json`, à sa place dans l'ordre d'installation.
4. Vérifiez la génération : `.\scripts\build.ps1 -Only <nom>`, puis lisez `dist\<nom>\`.
5. Installez seulement ce module : `.\scripts\install.ps1 -Only <nom>`.
6. Testez le retour arrière : `.\scripts\restore.ps1 -Only <nom>`.
7. Mettez à jour le tableau du README et le CHANGELOG.

Un nouveau type de réglage système (comme `taskbar-autohide`) se code dans `scripts/lib/Replika.psm1`, dans `Install-ReplikaModule` et `Uninstall-ReplikaModule`, avec son retour arrière.

## Tester

Les tests Pester couvrent les jetons, le build et les manifestes de modules :

```powershell
Install-Module Pester -MinimumVersion 5.5 -Scope CurrentUser   # une seule fois
Invoke-Pester .\tests
```

À chaque push, la CI GitHub (`.github/workflows/ci.yml`) les relance sur Windows, avec PSScriptAnalyzer, le build, et la vérification des YAML et du JavaScript générés.

Avant de publier une modification :

- [ ] `Invoke-Pester .\tests` passe
- [ ] `.\scripts\build.ps1` passe sans « Jeton inconnu »
- [ ] l'aperçu de la barre s'affiche sur secteur et sur batterie, sans erreur dans la console du navigateur (F12)
- [ ] `install.ps1 -Only <modules touchés>` fonctionne sur le vrai bureau
- [ ] `restore.ps1 -Only <modules touchés>` remet l'état d'avant

## Publier

- Une modification = un commit, message en anglais au format `<type>: <short description>` avec le type `feat`, `wip`, `del`, `test` ou `chore` (détail dans [CLAUDE.md](../CLAUDE.md#commits)). Exemple : `feat: add wallpaper module`.
- Notez chaque changement visible dans `CHANGELOG.md`, section « Non publié ».
- Pour une version : déplacez la section « Non publié » sous un numéro (`0.2.0`), mettez à jour `version` dans `modules/zebar/pack/zpack.json`, puis créez un tag `v0.2.0` sur GitHub.
- Ne versionnez jamais d'images ou de sons tirés du jeu : ils vont dans `assets/private/` (ignoré par git).
