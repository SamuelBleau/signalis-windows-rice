# CLAUDE.md

Règles pour les assistants IA qui travaillent sur ce dépôt. La personne qui le maintient écrit en français : répondez en français.

## Le projet

Rice Windows 11 inspiré de SIGNALIS (« Interface Replika »). Stack : GlazeWM (sans tuiles : bordure, angles, suivi des fenêtres), Zebar (barre en HTML/CSS/JS sans build), Flow Launcher, polices Google Fonts. Installation et retour arrière par scripts PowerShell. Lire [docs/architecture.md](docs/architecture.md) avant toute modification.

## Règles

- **Aucune valeur de DA en dur.** Couleurs, polices, identité, tailles et seuils viennent de `theme/tokens.json` via `{{groupe.cle}}`. Nouvelle valeur = nouveau jeton.
- **Un outil = un module** dans `modules/<nom>/` avec son `module.json`. Pas de logique propre à un outil dans les scripts, sauf un réglage système nommé (`tweak`) dans `scripts/lib/Replika.psm1`.
- **Tout doit être réversible.** Ce qu'`install.ps1` change, `restore.ps1` doit savoir le défaire. Un nouveau `tweak` vient avec son retour arrière.
- **PowerShell 5.1 compatible** : pas d'opérateur `??`, `?:` ni `&&`. Fichiers `.ps1`/`.psm1` en UTF-8 avec BOM et fins de ligne CRLF (sinon les accents cassent sous Windows PowerShell).
- **Barre Zebar** : JavaScript natif en modules ES, pas de framework ni d'étape de build. Un composant par fichier dans `js/components/`, signature `composant(root, outputs)`, rendu via `render()` pour ne redessiner que ce qui change. Pas d'animation en boucle ; effets coupés quand `body.on-battery`.
- **DA** : respecter [docs/direction-artistique.md](docs/direction-artistique.md) (pas d'arrondi, rouge réservé à l'actif, libellés allemand + kanji, rien de « cyberpunk » générique).
- **Pas d'asset du jeu dans git.** Images et sons tirés de SIGNALIS vont dans `assets/private/` (ignoré).
- `dist/` est généré : ne jamais l'éditer à la main ni le versionner.

## Commits

Messages en anglais, sur une ligne : `<type>: <short description>`, en minuscules, à l'impératif, sans point final. Aucune ligne `Co-Authored-By` ni autre mention d'assistant.

**Auteur obligatoire : `SamuelBleau <145371498+SamuelBleau@users.noreply.github.com>`.** Dans un nouveau clone, avant le premier commit :

```sh
git config user.name "SamuelBleau"
git config user.email "145371498+SamuelBleau@users.noreply.github.com"
```

Le hook `.claude/hooks/check-git-identity.sh` refuse tout commit ou push qui ne respecte pas ces règles, et la CI échoue si un commit poussé est signé ou co-signé par un assistant.

| Type | Usage |
| --- | --- |
| `feat` | Nouvelle fonctionnalité ou évolution visible (module, composant, jeton…) |
| `wip` | Travail en cours, pas encore terminé |
| `del` | Suppression de code, de fichiers ou d'un module |
| `test` | Ajout ou modification de tests ou de la CI |
| `chore` | Maintenance : docs, corrections mineures, réglages, outillage |

Exemples : `feat: add wallpaper module`, `chore: fix clock date format`, `del: remove yasb module`.

## Commandes

| But | Commande |
| --- | --- |
| Tests | `Invoke-Pester .\tests` (relancés par la CI à chaque push) |
| Générer les configs | `.\scripts\build.ps1 [-Only <modules>]` |
| Aperçu de la barre | `.\scripts\preview.ps1 [-Battery]` |
| Appliquer sans réinstaller | `.\scripts\install.ps1 -SkipApps -NoLaunch -Only <modules>` |
| Importer des fichiers locaux (sons…) | `.\scripts\import-assets.ps1 -Module <module> -From <dossier>` |
| Installer | `.\scripts\install.ps1` |
| Revenir en arrière | `.\scripts\restore.ps1 [-Only <modules>] [-RemoveApps]` |

## Procédures

Les procédures pas à pas sont dans `.claude/skills/` :

- `nouveau-module` : ajouter un outil au rice
- `modifier-theme` : changer une couleur, une police ou ajouter un jeton
- `composant-barre` : ajouter ou modifier un élément de la barre Zebar

## Avant de terminer une modification

1. `Invoke-Pester .\tests` et `build.ps1` passent.
2. Pour la barre : l'aperçu s'affiche sans erreur console, sur secteur et sur batterie.
3. `CHANGELOG.md` est à jour (section « Non publié »).
4. La documentation touchée est à jour (README, docs/).
