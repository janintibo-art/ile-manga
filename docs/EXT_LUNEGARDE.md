# Extension « Lunegarde, la cité flottante de la Meute »

Une île flottante au-dessus d'**Ysmara** (la 2e planète), au sud-ouest du centre (à −620 m, +700 m),
300 m au-dessus du sol. Une ville fortifiée habitée par des **hommes-loups**, mélange de **médiéval**
(remparts, colombages, tours, donjon, enseignes de fer, lanternes) et de **cyberpunk** (néons, écrans,
câbles tendus entre les toits, climatiseurs, paraboles, conteneurs empilés, prothèses). Tout est original
(noms, architecture, textures dessinées par `pcvr/tools/ext_lunegarde_textures.py`).

## L'île

- La **roche** : une montagne renversée de 150 m sous un plateau de 118 m de rayon, avec ses sapins
  sur la **Lisière** (hors les murs, un sentier tout autour, des bancs, et les **filets de la Garde**
  sous le bord : qui tombe est rattrapé et reposé au dernier endroit sûr, sauf en parachute).
- Les **remparts** (chemin de ronde, tours d'angle, créneaux) et trois **portes** (sud, est, ouest) avec
  les bannières de la Meute ; l'enseigne « LUNEGARDE » au-dessus de la porte sud.
- La **Place de la Lune** et l'**Horloge-Lune** : sa lune holographique tourne, ses aiguilles donnent
  l'heure du jeu ; à son pied, le **Cor de la Lune** (on souffle : toute la Meute hurle). À minuit, la
  ville hurle d'elle-même.
- Le **Cercle** (la rue ronde) et quatre grandes rues, bordées de lampadaires et de bordures au néon.
- Le **donjon** de la Meute (fermé : on peut frapper à sa porte, quatre réponses).
- Le **Marché de la Pleine Lune** : six étals sous des auvents rayés, des lampions.
- **La Rampe** : le skatepark (quarter-pipes, kickers, rail, bowl), ses projecteurs et ses graffitis.
- La **gare de l'Ascenseur à chaînes**, au bord sud : un pylône d'acier de 300 m posé sur le sol
  d'Ysmara, une cabine qui monte et descend (18 s) ; on l'appelle d'en haut ou d'en bas.

## Les bâtisses (38) : on entre dans toutes

Sept genres, tirés au hasard (graine fixe : la ville est toujours la même) : maisons à **colombages**,
**hautes** maisons étroites, **tours** rondes, maisons de **pierre**, **conteneurs** empilés, **échoppes**
et **ateliers** (cyber). Fenêtres à volets, jardinières, barreaux ou néons ; climatiseurs, tuyaux,
antennes, paraboles, affiches et écrans.

- **Maisons** (28) : on y entre par `maisons_v81` (entrées `PORTES_V81`), avec un style d'intérieur selon
  le genre (montjoie, sombreval, arcanelle, perchée, nain, astralys, braise, strates, conteneur, cliquetis).
  Chaque habitant a la sienne (il y est la nuit).
- **Boutiques** (10) : par `boutiques_v170` : la taverne « Le Croc Électrique » (et sa terrasse), la
  Forge-Néon, « Pièces & Prothèses », « Trottis & Skates », « Herbes & Circuits », les Archives du Croc,
  les Rouages de Lune, le Fournil de la Lune, « Cuirs & Néons », le Toiletteur.

## Les hommes-loups (38)

`pcvr/scripts/pnj/lunegarde_habitants.gd` (profils, dialogues : les visiteurs sont des « Sans-Poil »,
l'argent des « croquettes »), `pcvr/scripts/pnj/pnj_loup_lunegarde.gd` (le corps : museau, truffe,
crocs, oreilles de loup, pelage, collerette, queue touffue qui remue, plus fort quand il parle ; options
cyber : visière, bras de métal, anneaux LED aux oreilles, collier clouté).

Hurlevent (Grand Loup), Griotte (tavernière), Tison (forgeron), Boulon (prothésiste), Ollie (loueur de
trottinettes), Sauge (apothicaire), Grimoire (archiviste), Tictac (horloger), Miche (boulangère),
Zip (couturière), Frange (toiletteur), Croc-d'Acier (capitaine de la Garde), Lanterne (veilleur de
nuit), Pelage (marchande), Vibra (violoniste), Manivelle (liftier), Mère-Grise (doyenne).
Chacun a son agenda (sa boutique, la terrasse, la place, les bancs, la garde, sa maison).

Et leurs **21 voisins** (une maison, un loup : chaque maison a son habitant, chez lui la nuit) : Cardabelle
(tisserande), Roquet (coursier), Perce-Neige, Bourrache (retraité de la Garde), Noisette (jardinière des
toits), Fumeron (ramoneur), Bergamote (conteuse), Octane (mécano), Clochette (sonneuse de l'Horloge),
Tancrède (ancien champion de skate), Aubépine (fleuriste), Anatole (cartographe des nuages), Berthe
(lavandière), Ferraille (veilleur), Clovis (apprenti forgeron), Fanchon (joueuse d'arcade), Aristide
(philosophe du banc), Prunelle (colleuse d'affiches), Galopin (facteur des toits), Clotaire (ancien
marchand de lanternes), Myrtille (louve des tuyaux). Chacun son poil, ses yeux, ses prothèses, deux
sorties par jour et ses répliques.

## Trottinettes et skates (24)

`engins_lunegarde.gd` : six stations (place, « Trottis & Skates », la Rampe, porte sud, gare, marché),
deux trottinettes et deux skates chacune.

- **PC** : E pour monter ; Z/S avancer, freiner ; Q/D tourner ; Maj vite ; Espace sauter ; en l'air
  Q/D tournent (180, 360, 540), Maj fait une figure (kickflip au skate, tailwhip à la trottinette) ;
  E pour descendre.
- **VR** : gâchette pour monter ; stick gauche avancer/tourner ; gâchette droite vite (et figure en
  l'air) ; B sauter ; A descendre.
- Pente, gravité, rebord des quarter-pipes (on décolle à la verticale et on retombe dedans), murs ;
  les figures sont nommées à l'atterrissage ; trois figures enchaînées : la ville hurle.
- Un engin laissé loin de sa station y revient seul après 3 minutes (quand on n'est pas à côté).

## Les objets et les interactions

`objets_lunegarde.gd` :
- des **objets à prendre** (`prises_v247`) : sur les étals (pommes, bocaux, pain, livres…), sur la
  terrasse (chopes, gobelets, bouteille), sur la place (livre, ballon), sur la Lisière (bûches, panier) ;
- deux **bornes holo** (le plan de la ville), un **distributeur** de soda néon (3 pièces), une **borne
  d'arcade** « Loup-Garou Rush » (meilleur score gardé), un **jukebox**, une **longue-vue** à la gare ;
- **s'asseoir** sur tous les bancs (PC) ;
- frapper à la porte du donjon, la cloche de l'Horloge à chaque heure.

## v2 : les Courses de la Rampe, les Livraisons Éclair, des loups plus loups

### Les Courses de la Rampe (`courses_lunegarde.gd`)

Trois circuits chronométrés, sous des arches de néon (sans collision : on passe dessous) :

| Circuit | Où | Arches | Tours | Or / argent / bronze |
|---|---|---|---|---|
| le Grand Cercle | la rue ronde (30 m) | 8 | 2 | 0:40 / 0:50 / 1:05 |
| la Ronde des Remparts | le chemin de ronde (88 m) | 12 | 1 | 1:02 / 1:18 / 1:38 |
| le Tour de la Lisière | le sentier hors les murs (106 m) | 14 | 1 | 1:14 / 1:32 / 1:58 |

On part en passant **sous l'arche rose** (le damier) sur une trottinette ou un skate. L'arche à passer brille
en cyan, les passées en vert ; le temps s'affiche à chaque arche. La course s'arrête si l'on descend de l'engin,
si l'on reste 40 s sans passer d'arche, ou si l'on quitte l'île. À l'arrivée : le record (et l'engin du record),
la médaille, et des pièces la première fois (bronze 3, argent 6, or 10 ; une médaille d'or d'emblée donne les
trois). Une médaille d'or : toute la ville hurle. À pied, la **borne** du départ donne le règlement, les temps
des médailles, le record. Ollie, Tancrède ou Roquet encouragent au départ s'ils sont là.

### Les Livraisons Éclair (`livraisons_lunegarde.gd`)

Le comptoir de Roquet, sur la Place de la Lune (au nord-est, entre la rue de l'Est et la rue du Nord ; Roquet
y est le matin). À pied, E : un colis pour un habitant (sa maison, à plus de 25 m) ; une **colonne de lumière**
marque la porte ; le temps est compté (la distance / 5 m/s + 22 s : à pied c'est juste, une trottinette aide).
Devant la porte : livré, 2 pièces (4 si l'on a gardé 40 % du temps), une prime de 5 pièces toutes les 5
livraisons de suite ; l'habitant remercie s'il est chez lui. Trop tard : le colis repart, la série recommence.

### Des loups plus loups (`pnj_loup_lunegarde.gd`)

Les babines et le menton couverts de poil clair (on ne voit plus la bouche du corps emprunté), les joues,
l'arcade et le front en poil ; des pattes à quatre griffes sur les mains ; les coiffes du corps emprunté
(toque, chapeaux…) s'en vont : un loup a ses oreilles.

### La construction

La fin de la construction se fait maintenant en six morceaux (une image chacun : maisons et portes, engins,
objets, courses, livraisons, habitants), et la ville par petits morceaux de 4 ms au plus par image : la plus
longue image mesurée est de 35 ms.

## v3 : les intérieurs des loups (`interieurs_lunegarde.gd`)

Les maisons gardent la coque et les meubles du jeu (`maisons_pieces_v81`, l'histoire « chez l'habitant »,
l'habillage `maisons_deco_v86`) ; deux appels en plus pour une porte de Lunegarde :

- **La palette du quartier** (juste après `R.setup`) : chaque genre de bâtisse (colombage, haute, tour,
  pierre, conteneur) a trois palettes (murs, soubassement, sol, parfois plafond) : papier peint aux
  croissants d'argent, papier peint aux pattes d'or, enduit bleuté, pierre de donjon bleue, brique,
  tôle rivetée, bardage, béton… soit 15 intérieurs différents (12 au moins servent dans la ville).
  Les tableaux sont ceux de Lunegarde (la Lune sur la ville, la Meute qui hurle, le portrait de
  Grand-Père Croc-d'Argent, le plan de la ville, l'affiche des Courses, une nature morte à l'os), et
  les tapis aussi (la lune, les pattes, le tapis néon). Les boutiques gardent leur palette.
- **L'habillage des loups** (après l'habillage ordinaire) :
  - un filet de néon sous le plafond, d'une couleur par maison ; l'interrupteur près de la porte
    l'allume ou l'éteint, et la maison s'en souvient (`state()["lg_neons"]`) ;
  - au sol, contre les murs, 2 à 4 objets parmi 7 : le panier-lit (et sa balle, à prendre et à lancer),
    la gamelle et son os, le terminal (les nouvelles de Lunegarde : qui habite là, l'heure, les records
    des Courses, les Livraisons ; et une bouteille de lait de lune à prendre), le griffoir, la lampe-lune
    (allumer, éteindre, retenu), la radio Croc FM (six annonces à la suite), le râtelier à skates ;
    chacun a son interaction ;
  - aux murs, 2 ou 3 parmi 6 : le croissant en néon, la patte en néon, des griffures, l'écran (les
    nouvelles), la bannière de la Meute, l'étagère à trophées (à lire) ; les néons et l'écran peuvent
    monter au-dessus des tableaux s'il n'y a plus de place à hauteur d'yeux ;
  - dans une boutique : seulement le filet de néon.
  Toujours les mêmes objets pour une maison donnée (graine : l'id de la porte).

Les nouvelles images (six tableaux, trois tapis, deux papiers peints) sont faites par
`pcvr/tools/ext_lunegarde_textures.py`.

### De vraies têtes de loups (`pnj_loup_lunegarde.gd`)

La tête du corps emprunté ne se voit plus : un modificateur du squelette (`CacheTete`) réduit l'os
`Head` à 1 % après chaque pose de l'animation (ses yeux, ses cheveux, sa barbe, son chapeau disparaissent
avec ; la barbe et les cheveux sont aussi retirés de la fiche). À sa place, sur le même os (elle tourne et
s'incline avec lui), une tête de loup entière : le crâne un peu long, le dessus plus sombre, le front qui
descend vers un long museau (l'arête sombre, la truffe, la mâchoire claire, les babines, deux crocs), des
yeux d'ambre en amande qui luisent un peu sous des arcades marquées, les joues et leurs touffes rabattues
vers l'arrière, la gorge claire ; les oreilles, les mèches, la visière, les anneaux s'y posent.

### Des fenêtres plus détaillées (`batisses_lunegarde.gd`, `_fen`)

Toutes les fenêtres de la ville : des petits-bois (des carreaux), une traverse, un reflet clair sur le
haut des vitres, des rideaux tirés de chaque côté avec leurs embrasses, un linteau et sa clef, l'appui sur
deux consoles ; les volets ont leurs planches, leurs barres et leur écharpe en Z, leurs pentures. (La
couleur des rideaux ne tire pas au sort : la ville reste exactement la même.)

## Les fichiers

Nouveaux :
- `pcvr/scripts/ext_lunegarde/` : `lunegarde.gd` (le chef : construction, habitants, portes, Ascenseur,
  Cor, filets, sauvegarde), `ile_lunegarde.gd` (l'île, les rues, les lieux), `batisses_lunegarde.gd`
  (les 7 genres de bâtisses), `kit_lunegarde.gd` (matériaux, maillages), `engins_lunegarde.gd`,
  `objets_lunegarde.gd`, `porteur_lunegarde.gd` (porter le héros PC et VR : cabine, engins),
  `courses_lunegarde.gd` et `livraisons_lunegarde.gd` (v2), `interieurs_lunegarde.gd` (v3)
- `pcvr/scripts/pnj/lunegarde_habitants.gd`, `pcvr/scripts/pnj/pnj_loup_lunegarde.gd`
- `pcvr/tools/ext_lunegarde_textures.py` et `www/assets/textures/ext_lunegarde/*.png` (4 textures ; 15 depuis la v3)
- `tests/series/96_lunegarde.gd`

Modifiés (seulement des lignes ajoutées, ou une ligne retouchée) :
- `pcvr/scripts/planete_v222/planete.gd` : le preload, deux étapes de construction
  (`lunegarde_ville`, `lunegarde_gens`), les appels tick / nuit / naissances / trouvailles / sauvegarde,
  `nous_porte` et `ride_tick` (cabine, engins), `Prises_v247` ajouté aux EVEILLES (pour poser les
  objets à prendre sur Ysmara).
- `pcvr/scripts/main.gd` : 4 lignes dans `_interact_v28` (E descend de l'engin).
- `pcvr/scripts/maisons_v81.gd` : une ligne (la liste des chefs inclut `lunegarde`, pour trouver
  l'habitant d'une maison) ; (v3) 6 lignes : après `R.setup`, la palette des loups ; après
  l'habillage, celui des loups (seulement si la porte est de Lunegarde).
- `pcvr/scripts/pnj/figurant_v81.gd` : 4 lignes (un profil « loup » prend le corps d'homme-loup).
- `pcvr/stage_assets.py` : la copie des textures `ext_lunegarde`.
