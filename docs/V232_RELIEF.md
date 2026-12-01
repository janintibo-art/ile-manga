# V232 — Le relief qui cache, et « priorité fluidité »

## Ce que disait la mesure au casque (V229, V230)

Sur l'aire d'Astralys, à l'arrêt : 36 images par seconde, alors que le cœur principal du processeur ne
travaille que 4 ms par image (il a droit à 14). Le processeur n'est pas le frein : c'est le rendu
(4 000 objets, 8 millions de triangles par image).

## Le relief qui cache (`occlusion_v232.gd`)

Estimation faite avant de construire (objets affichables entièrement cachés par le relief, tous sens
confondus) : 13 % au village, 4 % sur l'aire d'Astralys, 31 % à Port-Boucan, 54 % à Montjoie, 60 % à
Larsen. Le gain attendu est donc dans les villes et derrière les collines, pas en plein ciel.

- Après le début de la partie, le jeu taille une copie grossière du relief des îles (un point tous les
  10 m, environ 43 000 triangles), posée 75 cm sous le sol le plus bas alentour.
- Pas de cache dans la mer, ni là où le sol n'est pas plein (un rayon vertical doit toucher le sol), ni
  au-dessus de ce qui est sous terre (galeries, caves, puits).
- Le moteur s'en sert à chaque image, sur plusieurs cœurs, pour ne pas dessiner ce qui est entièrement
  masqué.
- Paramètres > « Relief qui cache : oui / non », sur PC comme dans le casque, pour comparer.

**Pas encore vérifié dans le jeu** : les essais contrôlent la forme du cache (sous le sol, pas de trou
oublié), pas son effet. Sans carte graphique, on ne peut ni voir ce qu'il cache ni mesurer le gain ; et
rien ne dit encore que le moteur s'en sert bien dans le casque. C'est le journal du casque (objets et
triangles par image, réglage sur oui puis sur non, au même endroit) qui le dira.

## « Priorité fluidité » (`vr_fluidite_v199.gd`, V231)

Troisième choix de « Fluidité VR » : tout ce que fait « optimisée », plus le lissage des bords ×2 au lieu
de ×4 et la carte des ombres du soleil à 2048 au lieu de 4096. Dans le casque seulement.
