---
name: nouveau-module
description: Ajouter un outil (lanceur, terminal, curseurs, fond d'écran…) au rice Signalis sous forme de module réversible. À utiliser dès qu'on intègre un nouveau logiciel ou une nouvelle config Windows.
---

# Ajouter un module au rice

1. **Vérifier l'outil.** Chercher sa version actuelle, son identifiant winget exact et l'emplacement de sa config (ne pas se fier à la mémoire : ces outils changent vite). Noter si sa config se recharge à chaud.
2. **Créer `modules/<nom>/module.json`** avec au minimum `description`. Ajouter selon le besoin :
   - `winget` : identifiant exact du paquet
   - `files` : `{ "template", "target" }` par fichier, ou `{ "dir", "target" }` pour un dossier entier, ou `"merge": true` pour ne changer que quelques clés d'un fichier de réglages JSON existant ; `target` avec variables d'environnement (`%USERPROFILE%`, `%APPDATA%`)
   - `sounds` / `import` : sons Windows depuis `assets/private/` et leur source dans un pack local
   - `autostart` : `shortcut` + `exe` (+ `fallback`, `args`, `reload`, `exit`) ou `command` + `enable`/`disable`/`start`
   - `stop` : processus à arrêter avant restauration
   - `tweak` : seulement pour un réglage système, codé dans `scripts/lib/Replika.psm1` (installation ET retour arrière)
3. **Écrire les modèles** à côté du manifeste. Partir de la config d'exemple officielle de l'outil quand elle existe. Remplacer chaque valeur de DA par un jeton `{{color.…}}`, `{{font.…}}`, `{{layout.…}}`. S'il manque un jeton, l'ajouter dans `theme/tokens.json` et le documenter dans `docs/direction-artistique.md`.
4. **Respecter la DA** (`docs/direction-artistique.md`) : angles vifs, rouge réservé à l'actif, libellés allemand + kanji quand l'outil affiche du texte.
5. **Activer** : ajouter `<nom>` dans `modules.json` à la bonne place (les polices avant ce qui les utilise).
6. **Vérifier** : `.\scripts\build.ps1 -Only <nom>` passe, et le contenu de `dist\<nom>\` est valide (YAML/JSON lisibles).
7. **Tester sur le PC** : `.\scripts\install.ps1 -Only <nom>` puis `.\scripts\restore.ps1 -Only <nom>`, et constater que l'état d'avant revient.
8. **Documenter** : ligne dans le tableau « Aperçu » du README, entrée dans `CHANGELOG.md` (« Non publié »), raccourcis éventuels dans le README.
