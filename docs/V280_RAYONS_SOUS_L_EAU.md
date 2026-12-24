# V280 — Les taches blanches sous l'eau : la vraie cause (les rayons de soleil)

La V279 avait protégé le shader du fond (`sqrt(max(COLOR.r, 0.0))`), mais les photos du PC (dossier
`jour279`) montraient encore les taches. La cause était ailleurs.

## La cause

Les rayons de soleil sous l'eau (`shaders/rayons_v55.gdshader`, posés par `mer_v55.gd` autour de la caméra) :
- `pow(sin(UV.x * 3.14159), 2.0)` et `pow(1.0 - down, 1.6)` : au bord du quad, UV sort d'un rien de 0..1,
  `sin()` et `1 - down` passent sous zéro, et `pow()` d'un nombre négatif rend NaN.
- Au bas du rayon, cela fait une ligne de pixels noirs ; le halo (glow, Forward+) l'étale en grande tache
  blanche. Chez nous, le bas du rayon est sous le fond (caché) ; sur Maréa, la hauteur du fond analytique
  passe un peu au-dessus du maillage dessiné (maille de 2 m) : le bas des rayons se voit.

**Reproduit hors du jeu** (Forward+ sur Vulkan logiciel, halo 0,55) : une scène d'un plan et de deux rayons,
l'ancien shader à gauche, le nouveau à droite (`docs/V280_rayons_avant_apres.png`) : à gauche la ligne
pointillée et sa tache blanche, à droite rien.

## La correction

- `rayons_v55.gdshader` : `pow(max(sin(…), 0.0), 2.0)` et `pow(clamp(1.0 - down, 0.0, 1.0), 1.6)`.
- `mer_v55.gd` : le rayon descend 0,8 m plus bas (son bas toujours sous le sable).
- `96_marea_fonds` vérifie le shader.
- Vérification au PC : `photos_jour280.json` (dossier `jour280`, les trois vues sous l'eau).
