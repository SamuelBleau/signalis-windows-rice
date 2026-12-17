---
name: composant-barre
description: Ajouter ou modifier un élément de la barre Zebar du rice Signalis (horloge, statut, fenêtres, média, réseau…). À utiliser pour tout travail dans modules/zebar.
---

# Ajouter ou modifier un composant de la barre

Contexte : `docs/architecture.md`, section « La barre ». JavaScript natif, modules ES, aucun framework, aucun build.

1. **Données** : vérifier dans la doc des providers Zebar (README du dépôt glzr-io/zebar, version 3.x) le provider et les champs exacts. S'il est nouveau, le déclarer dans `createProviderGroup` de `js/main.js` avec un `refreshInterval` raisonnable (≥ 1 s ; 30 s et plus pour ce qui change peu).
2. **Imitation** : ajouter une fausse valeur réaliste dans `modules/zebar/dev/mock-zebar.js` pour que l'aperçu fonctionne.
3. **Composant** : `js/components/<nom>.js` exporte `function <nom>(root, outputs)`.
   - Sortir tôt si la donnée manque (`if (!outputs.x) return;`).
   - Construire avec `h()` / `svg()` de `js/dom.js`.
   - Toujours passer par `render(root, cle, () => …)` avec une clé qui ne change que si l'affichage change.
   - Les réglages (seuils, nombres d'éléments) vont dans `js/config.js`, ceux qui relèvent de la DA dans `theme/tokens.json`.
4. **Brancher** : conteneur `<div id="<nom>">` dans `bar.html` (section gauche, centre ou droite), import + ligne `[<nom>, '<nom>']` dans `components` de `main.js`.
5. **Style** : classes BEM (`.nom`, `.nom__partie`, `.nom--etat`) dans `styles/bar.css`, uniquement avec les variables CSS de `tokens.css`. Angles vifs ou coins coupés (`clip-path`), jamais de `border-radius`.
6. **Perf** : pas d'animation infinie ni de `setInterval` dans un composant. Un effet ne se déclenche qu'à un changement d'état, et il est coupé sous `body.on-battery` et `prefers-reduced-motion`.
7. **Vérifier** : `.\scripts\preview.ps1` puis `.\scripts\preview.ps1 -Battery`, console du navigateur sans erreur (F12).
8. **Appliquer** : `.\scripts\install.ps1 -SkipApps -Only zebar`, relancer le widget, et noter le changement dans `CHANGELOG.md`.
