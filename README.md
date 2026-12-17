# Signalis Windows Rice · « Interface Replika »

Un bureau Windows 11 inspiré de l'interface de **SIGNALIS** : écran d'inventaire, carte d'identité de Replika, moniteur de statut. Léger, réversible, et reconnaissable sans être un simple thème rouge.

> Projet de fan, non affilié à rose-engine ni à Humble Games. Aucun asset du jeu n'est inclus dans ce dépôt.

## Direction artistique

| Rôle | Nom | Couleur |
| --- | --- | --- |
| Fond | SCHWARZ | `#0E0B0B` |
| Surfaces | KONSOLE | `#1C1818` |
| Actif, focus | ROT | `#C41E24` |
| Sélection | BLUT | `#6E1014` |
| Texte, carte ID | PAPIER | `#E8DCC4` |
| Texte secondaire | STAUB | `#A89C86` |
| Statut (CPU, RAM) | AMBER | `#E0A526` |

Règle : 80 % noir, 15 % beige, 5 % rouge. Aucun arrondi, libellés en allemand + kanji, trame CRT discrète.

Polices (Google Fonts, licence OFL) : **VT323** (horloge, titres), **Silkscreen** (libellés), **IBM Plex Mono** (texte), **Noto Sans JP** (kanji).

## Organisation du dépôt

```text
theme/tokens.json        source unique de la DA : couleurs, polices, identité, tailles
modules.json             modules installés, dans l'ordre (retirez une ligne pour en désactiver un)
modules/<outil>/
  module.json            ce que fait le module : paquet winget, fichiers, démarrage auto
  *.yaml, *.css          modèles de config, avec des jetons {{color.rot}}, {{font.display}}…
scripts/
  build.ps1              génère dist\ à partir des modèles et des jetons
  install.ps1            build + sauvegarde + installation de chaque module
  restore.ps1            retour à l'état d'avant
  lib/Replika.psm1       fonctions communes
dist/                    configs générées (ignoré par git, ne pas éditer)
```

### Modifier le thème

Changez une valeur dans `theme/tokens.json` (par exemple `color.rot`), puis :

```powershell
.\scripts\install.ps1 -SkipApps -NoLaunch -Only glazewm,yasb
```

GlazeWM (`alt+shift+r`) et YASB rechargent leur config automatiquement.

### Ajouter un outil

Créez `modules/<nom>/module.json` et ses modèles, puis ajoutez `<nom>` à `modules.json`. Clés reconnues dans `module.json` :

| Clé | Rôle |
| --- | --- |
| `description` | Texte affiché pendant l'installation |
| `winget` | Identifiant du paquet à installer |
| `files` | Liste de `{ "template": "...", "target": "%USERPROFILE%\\..." }` |
| `fonts` | Liste de `{ "name": "...", "url": "..." }` |
| `autostart` | Raccourci de démarrage (`shortcut`, `exe`, `args`) ou commande (`command`, `enable`, `disable`, `start`) |
| `stop` | Processus à arrêter avant une restauration |
| `tweak` | Réglage système nommé (`taskbar-autohide`) |

## Modules actuels

| Module | Outil | Rôle |
| --- | --- | --- |
| `fonts` | Google Fonts | VT323, Silkscreen, IBM Plex Mono, Noto Sans JP |
| `glazewm` | [GlazeWM](https://github.com/glzr-io/glazewm) | Tuiles, angles vifs, bordure rouge sur la fenêtre active |
| `yasb` | [YASB](https://github.com/amnweb/yasb) 2.0.x | Barre : carte ID, fenêtres en cases d'inventaire, horloge, CPU/RAM, notifications |
| `flowlauncher` | [Flow Launcher](https://www.flowlauncher.com/) | Lanceur (thème à venir) |
| `taskbar` | Windows | Barre des tâches native en masquage automatique |

## Installation

Dans PowerShell, à la racine du dépôt :

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\install.ps1
```

Options : `-Only <modules>`, `-Skip <modules>` (ex. `-Skip taskbar` pour garder la barre Windows), `-SkipApps`, `-NoLaunch`.
Vos configs actuelles sont d'abord sauvegardées dans `%USERPROFILE%\.signalis-rice-backup\<date>`.

## Revenir en arrière

```powershell
.\scripts\restore.ps1               # remet configs et barre des tâches
.\scripts\restore.ps1 -RemoveApps   # et désinstalle les outils
```

## Raccourcis

| Touches | Action |
| --- | --- |
| `alt + espace` | Lanceur |
| `alt + entrée` | Windows Terminal |
| `alt + flèches` / `alt + hjkl` | Changer de fenêtre |
| `alt + shift + flèches` | Déplacer la fenêtre |
| `alt + r` | Mode redimensionnement |
| `alt + f` | Plein écran |
| `alt + shift + espace` | Fenêtre flottante |
| `alt + shift + q` | Fermer la fenêtre |
| `alt + shift + p` | Mettre GlazeWM en pause |
| `alt + shift + r` | Recharger la config |

## Feuille de route

- [x] Direction artistique
- [x] Base légère : tuiles, barre, polices
- [ ] Habillage : fond Wallpaper Engine, thème Flow Launcher avec portrait, écran de verrouillage, icônes, curseurs, Windows Terminal, sons
- [ ] Mesure des performances et réglages

## Licence

Configs et scripts sous licence MIT. Les polices gardent leur licence OFL.
