# Dépannage

## « L'exécution de scripts est désactivée sur ce système »

Lancez d'abord `Set-ExecutionPolicy -Scope Process Bypass` dans la même fenêtre PowerShell. Le réglage ne vaut que pour cette fenêtre.

## Le build s'arrête sur « Jeton inconnu »

Un modèle cite un jeton absent de `theme/tokens.json`. Le message donne le nom du jeton et le fichier : corrigez la faute ou ajoutez la clé.

## La barre n'apparaît pas

- Vérifiez que Zebar tourne (icône dans la zone de notification). Sinon : `zebar.exe startup`.
- Clic droit sur l'icône Zebar, `Widget packs` › `signalis-replika` › `bar` : lancez-le, et cochez « Run on startup ».
- Le premier lancement télécharge le client Zebar depuis esm.sh, puis le garde en cache un mois. Sans connexion au tout premier lancement, la barre reste vide.
- Les erreurs s'affichent dans la console du widget (clic droit sur l'icône Zebar › ouvrir les outils de développement) et dans `%USERPROFILE%\.glzr\zebar\errors.log`.

## Les polices ne s'affichent pas

Les polices sont installées pour l'utilisateur courant. Fermez et relancez Zebar et GlazeWM, ou déconnectez-vous puis reconnectez-vous.

## Une application se comporte mal avec GlazeWM

GlazeWM ne range rien en tuiles : toutes les fenêtres flottent. Si une application réagit mal malgré tout, demandez à GlazeWM de l'ignorer dans `modules/glazewm/config.yaml`, section `window_rules`, règle `ignore` :

```yaml
      - window_process: { equals: 'NomDuProcessus' }
```

Puis `.\scripts\install.ps1 -SkipApps -NoLaunch -Only glazewm` et `alt + shift + r`.

## La barre reste visible par-dessus un jeu ou une vidéo

La barre se cache quand GlazeWM voit la fenêtre active en plein écran. Si un jeu n'est pas reconnu, `alt + f` le passe en plein écran pour GlazeWM et la barre disparaît.

## Un jeu en plein écran est gêné

`alt + shift + p` met GlazeWM en pause le temps de la partie, et le même raccourci le relance.

## Je veux retrouver la barre des tâches Windows

Pour la retrouver tout de suite : `.\scripts\restore.ps1 -Only taskbar`. Pour ne plus jamais la masquer : retirez `taskbar` de `modules.json`.

## Tout remettre comme avant

`.\scripts\restore.ps1 -RemoveApps`. Les sauvegardes restent dans `%USERPROFILE%\.signalis-rice-backup\`.
