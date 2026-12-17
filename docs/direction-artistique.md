# Direction artistique · « Interface Replika »

Le bureau est le terminal personnel d'une Replika : écran d'inventaire, carte d'identité, moniteur de statut. On doit reconnaître SIGNALIS, pas un thème sombre générique recoloré en rouge.

Planches de référence (palette, typographie, motifs, maquette, moments personnages) : <https://claude.ai/artifact/2Ndma8P71Yq81BLTv7D4Pf>

## Palette

| Jeton | Nom | Valeur | Usage |
| --- | --- | --- | --- |
| `color.schwarz` | SCHWARZ | `#0E0B0B` | Fond |
| `color.konsole` | KONSOLE | `#1C1818` | Surfaces, survol |
| `color.rahmen_dunkel` | RAHMEN DUNKEL | `#3A3030` | Bordures discrètes, fenêtres inactives |
| `color.rahmen` | RAHMEN | `#6B6052` | Bordures des cases |
| `color.rot` | ROT | `#C41E24` | Élément actif, focus, alerte |
| `color.blut` | BLUT | `#6E1014` | Sélection |
| `color.blut_tief` | BLUT TIEF | `#2A0E10` | Fond de la case active |
| `color.papier` | PAPIER | `#E8DCC4` | Texte principal, carte d'identité |
| `color.staub` | STAUB | `#A89C86` | Texte secondaire |
| `color.tinte` | TINTE | `#1A1414` | Texte sur fond papier |
| `color.stempel` | STEMPEL | `#8E1418` | Tampon rouge sur la carte |
| `color.amber` | AMBER | `#E0A526` | Statut (CPU, RAM, batterie) |

Règle de dosage : 80 % noir, 15 % beige, 5 % rouge. Le rouge est réservé à ce qui est actif ou en alerte.

## Typographie

| Jeton | Police | Usage |
| --- | --- | --- |
| `font.display` | VT323 | Horloge, titres, chiffres : l'écran CRT |
| `font.label` | Silkscreen | Libellés courts en capitales |
| `font.body` | IBM Plex Mono | Texte courant, terminal |
| `font.kanji` | Noto Sans JP | Accents en japonais |

## Motifs signature

1. **Inventaire à cases :** les fenêtres ouvertes sont des cases d'objet. Case active : cadre rouge épais. Cases libres : pointillés.
2. **Carte d'identité :** seul élément sur fond beige, coin coupé, kanji en rouge tampon.
3. **Moniteur de statut :** le CPU est un tracé ECG ambre, rouge au-delà du seuil (`threshold.warn`).
4. **Cadres à coins coupés :** aucun arrondi nulle part.
5. **Bilingue allemand · japonais :** libellés en allemand en capitales, kanji en accent, jamais seul.
6. **Trame CRT :** scanlines statiques, jamais sur le texte des fenêtres.

## Personnages

Inspiration menus dynamiques de JRPG (portraits coupés en diagonale, bandes rouges inclinées), avec la retenue de SIGNALIS : un seul personnage à la fois, et seulement sur l'écran de verrouillage et dans le lanceur. Les images ne sont pas versionnées dans le dépôt (droits) : déposez-les dans `assets/private/`, ignoré par git.

## À bannir

- Coins arrondis, effet verre ou Mica de Windows 11
- Dégradés néon, lueurs, esthétique « cyberpunk » générique
- Emoji et icônes colorées
- Rouge en grands aplats
- Animations en boucle continue
