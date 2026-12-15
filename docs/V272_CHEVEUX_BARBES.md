# V272 — les cheveux et les barbes des habitants

L'auteur (14 décembre, sur les portraits du catalogue) : « certaines barbes et certains cheveux ne font pas du
tout naturel, ça fait un peu brouillon ». C'était le cas de tous les habitants qui ont un vrai corps (corps_v64).

## Ce qui n'allait pas
- Les mèches sont des cartes (des bandes de polygones) peintes de brins très fins (`textures/pnj64/meches.png`,
  1 à 2 pixels par brin) et découpées au seuil (alpha 0,42). Dès qu'on s'éloigne un peu, la carte graphique prend
  une version réduite de l'image (mip) où les brins se moyennent en un gris à moitié transparent : le seuil le
  découpait en lambeaux, « papier déchiré », avec des trous jusqu'à la peau.
- Entre les mèches, on voyait la peau : la raie de Hilaire, le dessus du crâne de Crochet, d'Octave, de Colette,
  le menton sous les barbes. La peau peinte sous les cheveux (le « crâne ») était trop claire.
- La couleur des brins venait de l'image : entre les brins, elle a des taches grises qui, de loin, faisaient
  des écailles (surtout sur les cheveux clairs et gris).

## Ce qui change (l'« essai 3 », choisi par l'auteur)
- `shaders/cheveux_v64.gdshader` (« v272 », vrai pour tous) :
  - de près (mip < 1), les brins de l'atlas restent tels quels, avec leurs couleurs ;
  - au-delà, la couverture est gardée d'un niveau de mip à l'autre (alpha × (1 + 0,25 × (mip − 1))) : plus de
    lambeaux, les barbes restent des barbes de loin (avant, celle de Hilaire disparaissait presque) ;
  - de mip 1 à 3, la teinte passe des couleurs de l'atlas à un fil à fil calculé le long de la mèche (une teinte
    par brin, qui s'efface avec la distance, et l'épaisseur des brins) : plus d'écailles.
- `shaders/peau_v64.gdshader` : « sous_cheveux » (la peau du crâne à la teinte sombre des racines) et
  « sous_barbe » (moustache, menton, joues, à la couleur de la barbe).
- `pnj/corps_v64.gd` :
  - `_sous_poils(look, opts)` les donne selon la coiffure et la barbe (une copie de « look ») ; rien sous une
    crête, une couronne ou un crâne chauve, ni sous une barbe ôtée ; une moustache : la lèvre seulement ;
  - `poils_v272` (vrai) : faux, tout est comme en V271 ;
  - `poils_appliquer(v64, on)` remet un habitant déjà construit comme avant ou retouché (les photos de
    comparaison sur le PC) ; « look_v271 » garde l'apparence d'avant.

## Comment on a choisi
Trois séances de photos sur le PC de l'auteur (RTX 4070, Forward+), le même habitant pris deux fois de suite dans
la même partie, avant puis après (`photos_pc.gd`, clé « poils ») :
1. le premier essai (fil à fil partout, couverture gardée dès le premier mip) : cadrage raté (trop haut) ;
2. de près : plus de trous, mais les brins fins perdus (les cheveux de Mireille en aplat, ceux de Hilaire en
   plaques) ;
3. l'essai 3, de près et de loin (16 habitants) : les brins de près, plus de trous, des barbes pleines de loin.

## Outils
- `tests/outils/rendu_visages.sh DOSSIER "hilaire,crochet"` : les visages en gros plan (studio, une
  approximation) : de face, de trois quarts, de profil, de dessus ; `RENDU_POILS=avant` pour comparer.
- `tests/outils/photos_pc.gd` : avec « portraits », « gros_plan » (la distance × ce nombre), « vise_h » (m),
  « poils » (« avant » / « apres »), « suffixe » ; la liste `tests/memoire/outils/photos_poils.json`.

## Reste à faire
- Les portraits du catalogue (`docs/catalogue/images/p` et `pc`) montrent encore les anciennes mèches : les
  refaire lors d'une prochaine séance de photos du catalogue sur le PC.
- Les cartes de cheveux elles-mêmes (leur forme, leur nombre) n'ont pas changé : une coiffure plus dense
  demanderait de les refaire (Blender, sur le PC).

Série : `58_poils`.
