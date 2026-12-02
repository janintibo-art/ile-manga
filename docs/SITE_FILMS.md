# Le site du jeu : ses photos et ses films

## Pourquoi sur le PC de l'auteur

Le serveur des tests n'a pas de carte graphique : ses images passent par un moteur de rendu simplifié, et le
jeu entier n'y tient pas en mémoire avec un écran. Les anciennes images du site venaient de là. Les nouvelles
sont prises avec le vrai jeu (Forward+, une RTX 4070), sur le PC de l'auteur, dans la copie de contrôle
(`Mondes_de_Travers_controle`, ses sauvegardes à part).

## La chaîne

1. `tests/outils/films_pc.py LISTE.json [SORTIE]` fabrique `site.zip` (les scripts et les shaders du dépôt, un
   `main.gd` qui finit par l'outil `films_pc.gd`, un `project.godot` à la fenêtre sans bord, la liste) et
   `9_site.bat`.
2. Sur le PC, `9_site.bat` lance le jeu une fois pour les photos, puis une fois par film. Pour un film, c'est
   Godot qui écrit (`--write-movie`, `--fixed-fps 60`) : chaque image compte pour un soixantième de seconde,
   quelle que soit la vitesse du PC — aucun à-coup, même quand le jeu construit une ville — et le son du jeu
   est pris avec. L'image est calculée une fois et demie plus grande que l'écran, puis réduite (« finesse »).
3. Pendant qu'on attend (le monde se construit autour du joueur caché), l'écran est noir : ces images ne
   pèsent rien dans le film, et le montage retrouve le plan entre deux noirs.
4. `tests/outils/monter_site.py FILM.avi SORTIE` découpe le plan et en tire un mp4 1080p à 30 images par
   seconde (chaque image est la moyenne de deux images du film : le flou de mouvement d'une vraie caméra),
   avec le son et un fondu, et une version 720p muette.

## La liste

Voir l'en-tête de `tests/outils/films_pc.gd` : des photos (un œil, une cible), des films (un trajet par
étapes, ou une orbite autour d'un point), dans le repère du monde, d'un lieu du voyage rapide, de Néopolis,
d'un lieu d'Ombrelac, ou du héros (pour la magie : il lance ses sorts sur des bêtes).

## Garde-fous

- Le joueur est caché, sur un plancher invisible près de la caméra (jamais dans l'eau : on entendrait la nage).
- Si l'outil se bloque, le jeu se ferme de lui-même (une heure pour les photos, quatre minutes de film).
- `9_site.bat` ne touche pas au paquet du casque en attente (`maj.zip`) ; à la fin, la copie du jeu redevient
  ce qu'elle était.

## La mise à jour du 2 décembre (après la V238)

- Les photos du 30 novembre (`films\site1.zip`, 364 vues de 60 lieux) : 26 retenues pour la galerie
  (`site/img/v2/`, 1600×900 et 640×360). Les anciennes images du site (prises sur le serveur des tests)
  sont retirées ; l'affiche reste.
- Les cinq films (`archipel`, `ombrelac`, `neopolis_avenue`, `neopolis_tours`, `magie`) : Godot plante en se
  fermant après la dernière image, l'AVI n'a pas d'index. `monter_site.py` le recopie alors dans un mkv
  (sans réencoder) avant de monter. Qualité 27 pour le 1080p (2,5 à 6,5 Mo), le 720p muet réencodé en
  qualité 29 (0,5 à 1,6 Mo). La magie commence une seconde plus tard (un tronc d'arbre devant la caméra).
- La liste qui a servi : `tests/outils/films_liste_site1.json`.
- Les textes : jusqu'à la V238 (Ysmara et ses villes, le Gouffre, l'Île Foraine, le Parc du Volcan, Ombrelac,
  la VR debout ou assis, les sensations).
- Il manque : un film d'Ysmara ; un film de la magie mieux cadré (un lampadaire passe devant).

## Ysmara (V239)

`photos_pc.gd` sait aller sur Ysmara (clé `ysmara` : une ville ; `oeil` et `cible` en [x, hauteur au-dessus du
sol, z] autour d'elle). Séance du 2 décembre (`tests/memoire/outils/photos_ysmara.json`) : 14 vues, surtout de
nuit (aurores, lune à anneau). Quatre entrent dans la galerie ; Mycélia la nuit devient l'image du saut vers
Ysmara (`www/assets/textures/ui/saut_ysmara.jpg`, montrée dans l'éclair par `voyage.gd`).
