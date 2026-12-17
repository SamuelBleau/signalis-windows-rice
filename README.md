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

## Ce qui est installé

| Outil | Rôle | Config |
| --- | --- | --- |
| [GlazeWM](https://github.com/glzr-io/glazewm) | Fenêtres en tuiles, angles vifs, bordure rouge sur la fenêtre active | `glazewm/config.yaml` |
| [YASB](https://github.com/amnweb/yasb) 2.0.x | Barre du haut : carte ID, fenêtres ouvertes en cases d'inventaire, horloge, CPU/RAM, zone de notification | `yasb/config.yaml`, `yasb/styles.css` |
| [Flow Launcher](https://www.flowlauncher.com/) | Lanceur « INVENTAR » (thème à venir) | — |

La barre des tâches Windows passe en masquage automatique (elle reste accessible en touchant le bas de l'écran).

## Installation

Dans PowerShell, à la racine du dépôt :

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\install.ps1
```

Options : `-KeepTaskbar` (ne pas masquer la barre Windows), `-SkipApps`, `-SkipFonts`.

Le script sauvegarde d'abord vos configs actuelles dans `%USERPROFILE%\.signalis-rice-backup\<date>`.

## Revenir en arrière

```powershell
.\scripts\restore.ps1              # remet configs et barre des tâches
.\scripts\restore.ps1 -Uninstall   # et désinstalle les outils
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
