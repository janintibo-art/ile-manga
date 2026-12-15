# V273 — les fonds de Maréa

L'auteur (15 décembre) : « enrichir la nouvelle planète : acheter divers équipements de pêche, un système de
pêche bien plus poussé, la pêche au harpon ; il va falloir aussi recréer un fond marin ». Ses choix : des récifs
et des grands fonds ; le harpon en apnée (fusil harpon) ; la pêche poussée sur tous les points (beaucoup
d'espèces, le bon matériel, la pêche en bateau, le carnet, les records, les ventes) ; quelques dangers légers et
de vrais requins au large (du sang seulement en Public averti).

Le plan, en plusieurs versions :
1. **V273 : le fond marin** (cette version) ;
2. le magasin de pêche, le matériel, les espèces de Maréa, le carnet, les records, les ventes ;
3. la pêche en bateau (la traîne, au large) ;
4. la chasse sous-marine au fusil harpon (en apnée), les méduses, les murènes, les requins du large ;
5. les concours de pêche avec les Ondins.

## Avant
Sous chaque village, une calotte de sable (un haut-fond) ; ailleurs, rien : le « fond » était une hauteur
(-38 m) sans rien de dessiné. La faune et les fonds de chez nous restaient endormis sur Maréa.

## Le relief (`planete_v268/villages.gd`)
- `fond_rel` : sous chaque village, son haut-fond (comme avant) ; autour, **le récif** : un plateau de 7 à 14 m,
  bosselé (les « patates » de corail) ; à 165 m environ du bord du village (le bord est irrégulier, ± 20 m),
  **le tombant** : une paroi d'une quarantaine de mètres ; au large, **les grands fonds** (`large_rel`) : une
  plaine de sable sombre vers 60 m, de longues ondulations (± 12 m), des dunes.
- `zone_rel` : lagune, récif, tombant, large (et le village le plus proche) — la pêche s'en servira.
- `bruit` : un bruit de valeur lisse, le même à chaque partie.
- La calotte de sable n'est plus bâtie (`_fond_sable` reste, pas appelée).

## Le dessin (`planete_v268/fonds.gd`)
- **Le grand fond** : un seul maillage de 25 m sur toute la mer, posé 1,2 m sous le plus bas des hauteurs
  voisines (le fond fin le cache tout à fait) ; bâti pendant le voyage, une bande de la grille des hauteurs par
  image (17 étapes, 40 ms au plus).
- **Le fond fin** : des carreaux de 64 m (maille de 2 m) autour du joueur, 5 × 5, bâtis à la demande, 3 ms par
  image au plus (5,5 ms mesurés) ; le même shader que le fond de chez nous (sable ridé, roche sur les pentes et
  les bosses du récif, caustiques qui s'effacent avec la profondeur).
- **Le décor** : un MultiMesh par sorte (20 sortes : coraux branchus de quatre couleurs, cerveaux, tables,
  gorgones, éponges, anémones, laminaires, herbiers, rochers, étoiles de mer, oursins, coquillages), pour les
  3 × 3 carreaux autour du joueur ; un point tous les 1,6 m, tiré avec la graine du carreau (le même décor à
  chaque passage) ; posé sur le maillage lui-même (rien ne flotte) ; sur une paroi raide, seulement gorgones,
  éponges et roche ; rien ne dépasse de l'eau (0,5 m de marge).
  - la lagune : sable clair, herbiers, coquillages ;
  - le récif : sur les bosses, les coraux ; dans les chenaux, les herbiers ; **au Nord** (Froidécume,
    Tourne-Phare : les styles « nord »), une forêt de laminaires, des rochers, des oursins, pas de coraux ;
  - le tombant : gorgones, éponges, roche ;
  - le large : de rares éponges, rochers, coquillages.
- **La vie** : les bancs et les crabes qui accompagnent le plongeur (`vie_ambiante_v202`, les mêmes que chez
  nous, avec les poissons de chez nous), à eux sur Maréa.

## Plonger profond (`mer_v55.gd`, `main.gd`)
Chez nous, la mer s'arrête à 40 m : plus bas, c'est « sous terre » (les donjons). Sur Maréa, `mer_v55.plancher()`
descend à 140 m et `main._in_dungeon_v35` ne compte plus un plongeur comme sous terre au-dessus de 140 m (les
maisons de Maréa, à 260 m sous la mer, restent des intérieurs).

## Outils
- `tests/outils/rendu_marea.sh` : les vues « fond_… » (sous l'eau, une brume bleu-vert d'atelier) et
  « recif_du_bateau » ; une approximation (l'eau d'atelier ne laisse pas voir le fond depuis le bateau).
- `tests/outils/photos_pc.gd` : « plonge »: true (avec « marea ») : le joueur nage à l'œil, avec un masque.
  La liste : `tests/memoire/outils/photos_fonds.json` (dix vues, dossier `fonds273`).

Série : `96_marea_fonds`.
