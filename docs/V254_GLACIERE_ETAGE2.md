# V254 — la Glacière, deuxième étage (la glace qui glisse, Gros-Grelot)

Fin de la demande du 7 décembre (« un donjon souterrain avec des monstres drôles et des énigmes genre
Sokoban ») : après le quartier (V252) et le premier étage (V253), le deuxième étage de la Glacière, sous
Pogo-les-Glaces. Les énigmes deviennent plus dures (les blocs glissent jusqu'à ce qu'ils butent), et l'on
rencontre le chef des Grelottins.

## Faire fondre le bouchon
- Au fond du premier étage, l'escalier du deuxième est bouché par un gros bouchon de glace où dort une tête
  gravée (« E : écouter le bouchon de glace » : ça ronfle).
- Grêlon (une fois le premier étage fini) : « il faut une braise du Four du Dégel : Fondue en garde toujours
  une qui couve, dans un pot de fer ». Fondue la vend : **pot de braise du Dégel**, 12 pièces.
- Avec le pot dans le sac : « E : poser le pot de braise contre le bouchon ». La glace fume, siffle, ruisselle,
  la tête gravée fond en grimaçant (trois secondes) ; derrière, l'escalier continue dans le noir :
  « E : descendre au deuxième étage » (fondu au noir). En bas, « E : remonter au premier étage ».

## Le deuxième étage (`planete_v222/glaciere_etage2.gd`, avec `glaciere_caves.gd`)
Seize mètres plus bas, à côté du premier (X2 = 40, Y2 = −16 dans le repère de la Glacière). Cinq salles :
1. **L'arrivée** : le pied de l'escalier, la cascade gelée (l'eau du bouchon fondu, qui a regelé en coulant
   du plafond), des cristaux, une lanterne.
2. **Le Lac Gelé** : la première énigme de glace qui glisse (deux blocs, huit poussées au mieux).
3. **La galerie** : un couloir de glace polie, quatre Grelottins (dont un lanceur) ; la herse s'ouvre quand
   ils boudent tous.
4. **La Salle des Miroirs** : trois blocs, des piliers, de la neige (vingt et une poussées au mieux).
5. **La salle du trône** : sept mètres sous plafond, de grands glaçons ; le trône fait des blocs volés de
   Grêlon (son premier bloc tout en haut, gravé d'un G, qui luit doré), deux luges retournées pour
   accoudoirs, des tas de bonnets volés, des cuillères ; un grand rond de glace polie au milieu ; quatre tas
   de neige. Et Gros-Grelot qui dort sur son trône.

## La glace qui glisse
- Le sol est de la glace sombre et polie ; un bloc qu'on pousse (en marchant contre, ou E) **file** jusqu'à ce
  qu'il bute (un mur, un autre bloc), ou qu'il entre dans un **tas de neige** : il s'y arrête. Les flocons
  gravés sont sur des tas de neige ; d'autres tas, sans flocon, servent d'arrêt.
- Tout le reste comme au premier étage : la cloche remet tout en place ; une caisse coincée dans un coin fait
  rire un Grelottin ; coincé, on appelle les Grelottins ; la partie retient où sont les blocs.
- Les deux grilles sont vérifiées par `tests/outils/sokoban_v254.py` (le solveur et le générateur de la glace
  qui glisse) : solubles, toutes les cases libres atteintes au départ, la sortie atteignable à la fin.

## Gros-Grelot, le chef des Grelottins (`monstre_v254.gd`)
Un Grelottin grand comme une armoire (le même modèle, `grelottin.gd` : `parer_chef()` lui met une couronne
de neuf cuillères tordues, une écharpe rouge, un gros grelot d'or au cou ; `endormir()` lui ferme les yeux).
On entre : il dort et ronfle ; trois secondes plus tard, il se réveille (« QUI… VIENT… DANS MON TRÔNE ? ») et
saute de son trône. 24 points de vie, une barre en haut de l'écran.
- Il lance **trois grosses boules de neige** en éventail (un demi-cœur chacune).
- Il s'écrase en tremblant, son grelot sonne : il va **sauter**. Il retombe là où l'on était ; la neige gicle
  tout autour (un cœur si l'on est trop près). Ensuite il reste **étourdi** un moment : c'est le moment de
  taper. De près, il saute sur place.
- De près, un coup de ventre.
- À deux tiers puis à un tiers de ses forces, il secoue son grelot : **deux Grelottins** jaillissent des tas
  de neige.
- À bout : « POUF », un gros tas de neige… et il boude, assis, les moufles croisées, un nuage gris au-dessus
  de la tête (ses renforts aussi). Puis il marmonne : « On rend tout. Les bonnets, les blocs de Grêlon, les
  cuillères… Mais on garde le rire. » Il te donne sa **couronne de cuillères** (un objet), **un cœur de plus**,
  le titre « **Ami des Grelottins** », 80 pièces ; la herse du **passage des Grelottins** se lève (à l'est) :
  un petit escalier tordu qui ressort… derrière la grille de la Glacière.
- Évanoui en bas : on se réveille à l'entrée de la salle ; s'il n'est pas vaincu, il retourne dormir sur son
  trône. Vaincu, il reste à bouder au pied de son trône.
- Grêlon a retrouvé son premier bloc ; Glagla, Banquise et Sorbet en parlent.

## Sons (calculés, `tests/outils/sons/`)
`bloc_glisse` (un bloc qui file sur la glace polie), `grelot` (le gros grelot d'or), `gros_grelot_rire`,
`gros_grelot_ouille`, `gros_grelot_boude` (le chef : la voix des Grelottins, une octave et demie plus bas).
Un son déjà écrit n'est plus réécrit par ces scripts (effacer le fichier pour le refaire).

## Essais
`tests/series/95_ysmara_caves2.gd` ; images d'atelier : `bash tests/outils/rendu_glaciere.sh DOSSIER
caves2_arrivee,caves2_lac,…` (les vues `caves2_…`).
