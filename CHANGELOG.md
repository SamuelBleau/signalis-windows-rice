# Changelog

Format inspiré de [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/). Versions selon [SemVer](https://semver.org/lang/fr/).

## Non publié

### Ajouté

- Module « terminal » : jeu de couleurs Replika et police IBM Plex Mono pour Windows Terminal, par un fragment (les réglages de l'utilisateur ne sont pas modifiés). Jetons `terminal.*`.
- Module « sons » : notifications, erreurs, USB et contrôle de compte avec des sons de SIGNALIS, importés depuis un pack local par `scripts/import-assets.ps1`.
- Restauration fichier par fichier : chaque sauvegarde a un manifeste, et un module ajouté après la première installation retrouve aussi son état d'origine.
- Thème Flow Launcher « INVENTAR » (bandeau d'en-tête, angles vifs, sélection rouge, polices Replika).
- Fusion de réglages JSON dans les modules (`"merge": true`), avec retour arrière.
- Hook Claude Code et contrôle CI : aucun commit signé ou co-signé par un assistant.
- Tests Pester (jetons, build, manifestes) et CI GitHub sur Windows.

### Modifié

- GlazeWM sans tuiles : toutes les fenêtres flottent, raccourcis de tuiles retirés.
- La barre reste au premier plan, et se cache quand la fenêtre active est en plein écran.
- Convention de commits en anglais (`feat`, `wip`, `del`, `test`, `chore`) et historique réécrit pour la suivre.

### Corrigé

- Les sons SIGNALIS sont joués : le jeu de sons Windows passe en « modifié » (`.Current`), comme le fait le panneau Sons.
- `install.ps1` recharge la config de GlazeWM et redémarre Zebar s'ils tournent déjà ; un processus impossible à arrêter ne bloque plus le script.
- Les fenêtres GlazeWM ne recouvrent plus la barre Zebar (jeton `layout.gap_top`).
- L'aperçu de la barre s'adapte à la largeur de la fenêtre du navigateur.
- Téléchargement de Noto Sans JP (crochets dans le nom de fichier) ; toute erreur arrête désormais l'installation.
- Les outils fraîchement installés sont lancés sans rouvrir PowerShell (PATH rechargé après winget).
- `restore.ps1` revient à l'état d'origine même après plusieurs installations (plus ancienne sauvegarde).

## 0.1.0 · 2026-12-17

### Ajouté

- Direction artistique « Interface Replika » : palette, polices, motifs, planches de référence.
- Jetons de thème centralisés (`theme/tokens.json`) et génération des configs (`build.ps1`).
- Module `glazewm` : tuiles, angles vifs, bordure rouge sur la fenêtre active, un seul bureau.
- Module `zebar` : barre avec carte d'identité, fenêtres en cases d'inventaire, horloge CRT, tracé ECG du CPU, RAM, batterie, zone de notification, mode économe sur batterie.
- Module `fonts` : VT323, Silkscreen, IBM Plex Mono, Noto Sans JP.
- Module `flowlauncher` : installation du lanceur.
- Module `taskbar` : barre des tâches Windows en masquage automatique.
- Scripts `install.ps1` (avec sauvegarde), `restore.ps1`, `preview.ps1`.
- Documentation : architecture, DA, workflow, dépannage, règles pour assistants IA.
