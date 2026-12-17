# Architecture

## Principe

Une seule source pour la direction artistique, un dossier par outil, et des scripts qui assemblent le tout. Changer le rouge, une police ou le code d'identité se fait à un seul endroit ; ajouter ou retirer un outil revient à ajouter ou retirer un dossier.

```text
theme/tokens.json         jetons de DA : couleurs, polices, identité, tailles, seuils
modules.json              modules actifs, dans l'ordre d'installation
modules/<module>/
  module.json             manifeste : paquet winget, fichiers, démarrage auto, réglages
  <modèles>               configs avec des jetons {{color.rot}}, {{font.display}}…
  dev/                    outils de développement du module (jamais installés)
scripts/
  build.ps1               modèles + jetons → dist\
  install.ps1             build → sauvegarde → installation module par module → lancement
  restore.ps1             retour à la sauvegarde, module par module, en ordre inverse
  preview.ps1             aperçu de la barre dans le navigateur
  lib/Replika.psm1        toutes les fonctions partagées
tests/                    tests Pester de la bibliothèque et du build
.github/workflows/ci.yml  vérification automatique sur Windows à chaque push
dist/                     configs générées (ignoré par git)
docs/                     documentation
.claude/skills/           procédures pas à pas pour les assistants IA
```

## Jetons

`theme/tokens.json` est un objet JSON imbriqué. Un modèle y fait référence avec le chemin pointé entre doubles accolades : `{{color.rot}}`, `{{layout.bar_height}}`. Les clés qui commencent par `$` sont des commentaires et sont ignorées.

Le build échoue si un modèle cite un jeton qui n'existe pas : une faute de frappe ne passe jamais en silence.

Tout fichier d'un module passe par le build, quel que soit son format (YAML, JSON, CSS, JS, HTML). Un fichier sans jeton est copié tel quel.

## Manifeste de module

| Clé | Type | Rôle |
| --- | --- | --- |
| `description` | texte | Affiché pendant l'installation |
| `winget` | texte | Identifiant du paquet winget |
| `files` | liste | `{ "template": "fichier", "target": "chemin" }` pour un fichier, `{ "dir": "dossier", "target": "chemin" }` pour un dossier entier. Avec `"merge": true`, un modèle JSON est fusionné dans le fichier de réglages cible au lieu de le remplacer : seules ses clés changent (les clés `$…` sont ignorées), et l'outil est arrêté avant pour qu'il n'écrase pas la fusion en quittant |
| `fonts` | liste | `{ "name": "...", "url": "...", "file": "..." }`, installées pour l'utilisateur courant ; `file` (nom local) est obligatoire si le nom dans l'URL contient `[ ] * ?` |
| `autostart` | objet | Raccourci de démarrage (`shortcut`, `exe`, `fallback`, `args`, et en option `reload` / `exit` : arguments pour recharger la config ou quitter proprement un outil déjà lancé) ou commande (`command`, `enable`, `disable`, `start`) |
| `sounds` | objet | Événement Windows → fichier WAV de `assets/private/sounds/` (ex. `"Notification.Default": "notification.wav"`). Le WAV est copié dans `%LOCALAPPDATA%\SignalisRice\sounds` et l'événement pointe dessus |
| `import` | objet | Fichier de `assets/private/<module>/` → chemin dans un pack local, pour `scripts/import-assets.ps1` |
| `stop` | liste | Processus à arrêter avant une restauration |
| `tweak` | texte | Réglage système nommé, géré dans `Replika.psm1` (aujourd'hui : `taskbar-autohide`) |

Les chemins `target` acceptent les variables d'environnement Windows (`%USERPROFILE%`, `%APPDATA%`, `%ProgramFiles%`…).

## Cycle de vie

```text
install.ps1
  ├─ Invoke-ReplikaBuild      modèles + jetons → dist\<module>\…
  ├─ New-ReplikaBackup        copie des fichiers cibles existants, sons actuels, réglage de la barre des tâches
  ├─ Install-ReplikaModule    pour chaque module : winget, polices, sons, fichiers, démarrage auto, réglage
  └─ Start-ReplikaModule      lance les outils

restore.ps1
  └─ Uninstall-ReplikaModule  en ordre inverse : arrête, remet la sauvegarde ou supprime, retire le démarrage auto
```

Les sauvegardes vivent dans `%USERPROFILE%\.signalis-rice-backup\<date>`. Chaque `install.ps1` en crée une, avec pour chaque module un manifeste `_backup.json` : quels fichiers existaient, lesquels venaient déjà du rice (identiques à `dist\`), et les sons en place. `restore.ps1` remet chaque fichier et chaque son dans son état d'origine, cherché de la plus ancienne sauvegarde à la plus récente : un module ajouté après la première installation retrouve donc lui aussi l'état d'avant le rice. `-Backup <dossier>` limite la recherche à une sauvegarde.

## La barre (module `zebar`)

Zebar affiche une page web dans une fenêtre fixée en haut de l'écran. Le module est écrit en JavaScript sans framework ni étape de compilation :

```text
modules/zebar/pack/
  zpack.json              déclaration du widget pour Zebar (taille, position, cache)
  bar.html                squelette : un conteneur par composant
  styles/tokens.css       variables CSS générées depuis les jetons
  styles/bar.css          tout le style de la barre
  js/main.js              branche les providers Zebar aux composants
  js/config.js            réglages générés depuis les jetons
  js/dom.js               utilitaires h(), svg(), render()
  js/components/*.js      un fichier par élément de la barre
modules/zebar/dev/
  preview.html            page d'aperçu (charge dist\ et remplace Zebar par l'imitation)
  mock-zebar.js           fausses données pour l'aperçu
```

Chaque composant est une fonction `composant(conteneur, sorties)` appelée à chaque mise à jour des providers. `render()` ne reconstruit le DOM que si la clé calculée a changé : rien ne se redessine quand rien ne bouge.

Le mode économe s'active seul quand le PC passe sur batterie (`body.on-battery`) : les effets animés sont coupés. Sur secteur, ils restent courts et ne se déclenchent qu'à un changement d'état, jamais en boucle.
