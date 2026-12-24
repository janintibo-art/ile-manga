# V279 — Les taches blanches sous l'eau de Maréa

Depuis la V273, sous l'eau de Maréa, de grandes taches blanches, floues et lumineuses (1 à 2 m) flottaient près
du fond, sur presque toutes les vues.

## La cause (photos du PC, dossier `soir277`)

Six vues du même endroit : normale, sans les bancs, sans la brume volumétrique, sans le halo, sans rien.
- Les taches restent sans les bancs et sans la brume ; elles disparaissent **sans le halo** (le glow).
- Agrandie, chaque tache cache une **ligne droite de pixels noirs isolés**, posée sur le sable, toutes
  parallèles (les arêtes diagonales du maillage du fond) : des pixels « NaN » (pas un nombre), que le halo
  étale en grande tache lumineuse.
- Le shader du fond (`shaders/fond_marin_v55.gdshader`) prenait `sqrt(COLOR.r)`. Sur Maréa, le sable plat a
  `COLOR.r = 0` pile (`fonds.gd`, `_couleur` : la roche vaut 0 sur le plat) ; l'interpolation le long d'une
  arête rend parfois `-0,0000001`, et la racine d'un nombre négatif donne NaN. Chez nous, le fond n'a jamais
  exactement 0 : pas de taches.

## La correction

`sqrt(max(COLOR.r, 0.0))` (rien d'autre ne change à l'image). La série `96_marea_fonds` vérifie que le
shader ne prend plus la racine sans garde.

## Aussi

- `tests/memoire/outils/faire_photos.py` travaille dans `/home/claude/photos_travail` (plus dans le dossier
  d'une ancienne conversation).
- Nouveau paquet de photos `photos_jour279.json` (dossier `jour279`) : les trois vues sous l'eau, corrigées, et
  quatre vues de Lagon-Clair avec ses habitants (le Faré à 10 h, le marché, le ponton de l'ouest, la Veillée à
  21 h).
