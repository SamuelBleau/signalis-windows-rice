---
name: modifier-theme
description: Changer une couleur, une police, le code d'identité ou une taille du rice Signalis, ou ajouter un nouveau jeton de thème. À utiliser pour toute retouche visuelle globale.
---

# Modifier le thème

1. **Trouver le jeton** dans `theme/tokens.json`. Pour savoir où il sert : chercher `{{groupe.cle}}` dans `modules/`.
2. **Changer la valeur** dans `tokens.json` uniquement. Ne jamais écrire une couleur ou une police en dur dans un modèle.
3. **Nouveau jeton** : l'ajouter dans le bon groupe (`color`, `font`, `identity`, `layout`, `threshold`), en snake_case, puis :
   - le citer dans les modèles concernés ;
   - pour la barre, l'exposer en variable CSS dans `modules/zebar/pack/styles/tokens.css` (`--nom: {{groupe.cle}};`) ou dans `js/config.js` ;
   - l'ajouter au tableau de `docs/direction-artistique.md`.
4. **Contrôler la lisibilité** : texte sur fond ≥ 4,5:1 de contraste. Le rouge reste réservé à l'actif et aux alertes (dosage 80 % noir, 15 % beige, 5 % rouge).
5. **Vérifier** : `.\scripts\build.ps1` passe, puis `.\scripts\preview.ps1` pour voir la barre.
6. **Appliquer** : `.\scripts\install.ps1 -SkipApps -NoLaunch -Only glazewm,zebar`, puis `alt + shift + r` et relancer le widget Zebar.
7. **Noter** le changement dans `CHANGELOG.md`.
