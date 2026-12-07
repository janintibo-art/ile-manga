# V253 — la Glacière, premier étage (sous Pogo-les-Glaces)

Suite de la demande du 7 décembre (« un donjon souterrain avec des monstres drôles et des énigmes genre
Sokoban ») : après le quartier de la Glacière (V252), on descend dans la cave des ancêtres. Les choix de
l'auteur : des monstres farceurs qu'on bat pour rire (ils tombent dans la neige, « pouf », et reviennent en
boudant ; pas de sang) ; des énigmes de plus en plus dures (ici : des caisses et des blocs qu'on pousse
d'une case ; en V254 : la glace qui glisse jusqu'au mur, et le chef des Grelottins).

## Ouvrir la grille (`planete_v222/givres.gd`, `glaciere.gd`, `pogo.gd`)
- La grille est maintenant à part (sa matière « grille », sa collision) : elle peut disparaître.
- Sans chocolat : « E : la grille de la Glacière » (on regarde, on écoute ; un indice de plus : « il faudrait
  quelque chose de bien plus chaud. Et de collant »). Grêlon le dit aussi (« un chocolat de chez Fondue :
  rien ne résiste à son chocolat »).
- Avec un chocolat chaud dans le sac : « E : verser un chocolat chaud sur la grille de la Glacière ». La
  glace fume, craque, coule en sirop ; la grille s'ouvre en grinçant ; le guetteur détale.
- Au fond de la salle noire, le haut de l'escalier des ancêtres : « E : descendre dans la Glacière ».

## La Glacière (`planete_v222/glaciere_caves.gd`, sur le socle des donjons `enigmes_v69.gd`)
Loin sous le quartier (y = −360 : « sous terre » pour le jeu : la pénombre, les monstres éveillés). Une
lumière à elle : un froid bleu et propre, une brume blanche légère. Bâtie à la première descente (quelques
dizaines de millisecondes, derrière le fondu au noir), on ne dessine que la salle où l'on est et ses
voisines. Sept salles :
1. **Le palier** : le pied de l'escalier des ancêtres (« E : remonter l'escalier des ancêtres »), une
   lanterne, des étagères de pains de glace, une luge, les traits gravés des ancêtres (un bloc par jour, par
   paquets de cinq ; tout en bas : « Grêlon, premier bloc »).
2. **La salle des sardines** : deux caisses de sardines, deux flocons gravés dans le givre du sol.
3. **Le couloir** : trois Grelottins.
4. **La salle des piliers** : trois caisses, trois flocons, des piliers de glace.
5. **Le nid des Grelottins** : quatre Grelottins (deux lanceurs de boules de neige), une couronne de neige,
   le tas des bonnets volés, des écharpes, des moufles… et le bonnet rayé de Glagla, qui scintille.
6. **La salle des blocs** : quatre blocs de glace de Grêlon (plus lourds, ils crissent), quatre flocons.
7. **Le fond** : le coffre des ancêtres (40 pièces, deux éclats de givre, deux beignets du Dégel ; un titre,
   « Dégeleur de la Glacière »), l'échelle des ancêtres qui remonte devant la grille, et l'escalier du
   deuxième étage, bouché par un énorme bouchon de glace où dort, gravée, une grosse tête de Grelottin
   (« E : écouter le bouchon de glace » : ça ronfle — V254).

Les murs des salles d'énigmes sont des blocs de glace taillés, empilés en trois rangs (chacun un peu en
saillie ou en retrait, des joints sombres), le sol des dalles de givre (on voit les cases), des glaçons au
bord du plafond.

## Les énigmes (des grilles de Sokoban, cases de 1,25 m)
- On pousse en marchant contre une caisse, bien en face (au bout d'un quart de seconde ; une demi-seconde pour
  un bloc de glace), ou avec E (la gâchette) : elle glisse d'une case, droit devant. Elle ne se tire jamais.
  Une caisse ne pousse pas une autre caisse. On ne grimpe pas dessus (sa collision est haute).
- Une caisse sur un flocon : le flocon s'allume, la caisse se givre. Toutes sur leurs flocons : la herse de
  glace de la sortie s'enfonce dans le sol.
- Une caisse coincée dans un coin : un Grelottin sort de la niche de la sortie et se moque (« Hi-hi !
  Coincée ! ») ; la chaînette de la cloche, contre le mur près de l'entrée, remet tout en place.
- Coincé entre les caisses (on ne peut plus rejoindre l'entrée) : « E : appeler les Grelottins », où qu'on
  soit.
- Les trois grilles sont vérifiées par `tests/outils/sokoban_v253.py` : solubles, pas en trois coups (10, 20
  et 30 poussées au mieux), toutes les cases libres atteignables au départ, la sortie atteignable à la fin.
- La partie retient où sont les caisses (et, une fois résolue, elles restent sur leurs flocons).

## Les Grelottins (`monstre_v253.gd`, modèle `planete_v222/grelottin.gd`)
Des boules de neige vivantes, hautes comme un genou, un bonnet volé sur la tête. Ils arrivent par petits
bonds, s'écrasent avant de bondir (on recule) ; les lanceurs gardent leurs distances et jettent des boules de
neige (une boule touche : un demi-cœur). Une tape : « ouille », il recule ; à bout : « pouf », il part en
neige… et à sa place, un Grelottin assis qui boude, les moufles croisées, un petit nuage gris au-dessus de
la tête. Quand une salle n'a plus que des boudeurs, sa herse s'ouvre.

## Le bonnet de Glagla
Glagla (le gardien de la patinoire) demande son troisième bonnet, celui de dessous, rayé bleu et blanc, un G
brodé dedans (sa rumeur). Il est dans le nid ; on le lui rapporte : trente pièces, deux beignets du Dégel.
Grêlon, Fondue et Sorbet parlent de la grille ouverte, puis du premier étage propre.

## Sons (calculés, `tests/outils/sons/`)
- `grelottins.py` : « ouille », « pouf », « hmpf » (il boude) ;
- `glaciere.py` : `caisse_pousse` (le bois qui accroche et lâche, le frottement sur le givre, le toc quand elle
  s'arrête), `bloc_pousse` (la glace qui crisse, un grondement, un petit chant de verre).

## Essais
`tests/series/95_ysmara_caves.gd` ; images d'atelier : `bash tests/outils/rendu_glaciere.sh DOSSIER`.
