# Signalis Windows Rice · « Interface Replika »

Un bureau Windows 11 inspiré de l'interface de **SIGNALIS** : écran d'inventaire, carte d'identité de Replika, moniteur de statut. Léger, réversible, et reconnaissable sans être un simple thème rouge.

> Projet de fan, non affilié à rose-engine ni à Humble Games. Aucun asset du jeu n'est inclus dans ce dépôt.

## Aperçu

| Élément | Outil | Ce qu'il fait |
| --- | --- | --- |
| Fenêtres | [GlazeWM](https://github.com/glzr-io/glazewm) | Sans tuiles : angles vifs, bordure rouge sur la fenêtre active, suivi des fenêtres pour la barre |
| Barre | [Zebar](https://github.com/glzr-io/zebar) | Toujours au premier plan sauf en plein écran. Carte d'identité, fenêtres en cases d'inventaire, horloge CRT, tracé ECG du CPU, batterie, zone de notification |
| Lanceur | [Flow Launcher](https://www.flowlauncher.com/) | `alt + espace`, thème « INVENTAR » : écran d'inventaire, objet sélectionné marqué en rouge |
| Polices | Google Fonts (OFL) | VT323, Silkscreen, IBM Plex Mono, Noto Sans JP |
| Terminal | Windows Terminal | Jeu de couleurs « Replika », IBM Plex Mono, curseur bloc rouge, sans toucher à vos réglages |
| Système | Windows | Barre des tâches native en masquage automatique |
| Sons | Windows | Notifications, erreurs, USB et contrôle de compte avec des sons de SIGNALIS (à importer, voir plus bas) |

## Installation

Dans PowerShell, à la racine du dépôt :

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\install.ps1
```

| Option | Effet |
| --- | --- |
| `-Only glazewm,zebar` | N'installe que ces modules |
| `-Skip taskbar` | Ignore ces modules (ici : garde la barre des tâches Windows) |
| `-SkipApps` | Configs seulement, sans passer par winget |
| `-NoLaunch` | Ne lance pas les outils à la fin |

Vos configs actuelles sont d'abord sauvegardées dans `%USERPROFILE%\.signalis-rice-backup\<date>`.

### Sons

Les sons du jeu ne sont pas dans le dépôt. Si vous avez le pack audio de SIGNALIS en local, importez d'abord les sons choisis par le module, puis installez :

```powershell
.\scripts\import-assets.ps1 -Module sounds -From "C:\chemin\vers\SIGNALIS_Shared_Audio"
.\scripts\install.ps1 -SkipApps -Only sounds
```

Les fichiers vont dans `assets/private/sounds/`, ignoré par git. Le choix des sons est dans [`modules/sounds/module.json`](modules/sounds/module.json).

## Revenir en arrière

```powershell
.\scripts\restore.ps1               # remet configs et barre des tâches
.\scripts\restore.ps1 -RemoveApps   # et désinstalle les outils
```

## Personnaliser

- **Couleurs, polices, identité :** une seule source, [`theme/tokens.json`](theme/tokens.json). Voir [Modifier le thème](docs/workflow.md#modifier-le-thème).
- **Barre :** aperçu dans le navigateur avec `.\scripts\preview.ps1`, sans toucher à votre bureau. Voir [Modifier la barre](docs/workflow.md#modifier-la-barre).
- **Ajouter un outil :** un dossier dans `modules/`. Voir [Ajouter un module](docs/workflow.md#ajouter-un-module).

## Raccourcis

| Touches | Action |
| --- | --- |
| `alt + espace` | Lanceur |
| `alt + entrée` | Windows Terminal |
| `alt + flèches` / `alt + hjkl` | Changer de fenêtre |
| `alt + f` | Plein écran |
| `alt + m` | Réduire la fenêtre |
| `alt + shift + q` | Fermer la fenêtre |
| `alt + shift + p` | Mettre GlazeWM en pause |
| `alt + shift + r` | Recharger la config |

## Documentation

| Document | Contenu |
| --- | --- |
| [docs/architecture.md](docs/architecture.md) | Organisation du dépôt, jetons, modules, cycle build → install → restore |
| [docs/direction-artistique.md](docs/direction-artistique.md) | Palette, polices, motifs signature, ce qu'il faut éviter |
| [docs/workflow.md](docs/workflow.md) | Modifier le thème, la barre, ajouter un module, tester, publier |
| [docs/depannage.md](docs/depannage.md) | Problèmes connus et solutions |
| [CHANGELOG.md](CHANGELOG.md) | Historique des versions |
| [CLAUDE.md](CLAUDE.md) | Règles pour les assistants IA qui travaillent sur le dépôt |

## Feuille de route

- [x] Direction artistique
- [x] Base : fenêtres, barre, polices, installation réversible
- [ ] Habillage : fond Wallpaper Engine, lanceur avec portrait, écran de verrouillage, icônes, curseurs, Windows Terminal, sons
- [ ] Mesure des performances et réglages

## Licence

Configs et scripts sous licence MIT. Les polices gardent leur licence OFL.
