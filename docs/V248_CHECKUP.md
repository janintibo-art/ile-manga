# V248 — le grand check-up

Demande de l'auteur (4 décembre, 21 h 39) : « un grand check-up au niveau des objets cachés et de leur
création ; j'aimerais que tout soit impeccable pour ne pas détruire le travail qu'on a fait au fur et à mesure
de l'évolution du jeu ». Précisé : ce qui n'est pas dessiné, les nouveaux objets de la V247, les trésors à
trouver, « un peu tout, et voir si la règle s'applique bien à tout ce qu'on fait de nouveau ».

Le check-up a trois parties : un outil qui passe tout le jeu en revue ; ce qu'il a trouvé, corrigé ; une série
d'essais qui garde les règles pour la suite. Les règles elles-mêmes sont dans `tests/memoire/regles_fluidite.md`.

## 1. L'outil : `tests/outils/audit_regles.py`
Chaque nœud du jeu (84 000 sur notre monde) est regardé une fois, et ce qui échappe à une règle est rangé
par famille (le script qui l'a fabriqué), avec des exemples. Le jeu est passé en revue depuis le village de
départ, depuis l'Île Foraine, dans une maison, la nuit, à Néopolis la nuit, puis sur Ysmara.
Ce sont des comptes, pas des temps : l'outil tourne sans carte graphique.

## 2. Ce qui échappait aux règles

### Les lampes (c'est le plus gros)
1 725 lampes dans notre monde, dont **924 sans aucune limite de distance** (Néopolis 268, le Temple 141, le
Royaume des Racines 105, Port-Azur 35, Forgefer 29, les intérieurs du château…), et 149 de plus sur Ysmara.
Les villes neuves donnent un fondu à leurs lampes depuis la V70 ; rien ne le faisait pour les autres. Une
lanterne à trois kilomètres ne couvre plus un point de l'écran, mais le moteur la range quand même à chaque
image — et au-delà de 512 lampes dans le champ, il en laisse tomber.

`portee_v192.gd` s'en charge maintenant, en deux cas :

- **Les lampes enfermées** (sous terre ou sous la mer, plus bas que 12 m sous le niveau de la mer : les
  Racines, Forgefer, le Temple, l'Atlantide, les mines, les souterrains — 325 lampes) : on ne peut pas voir
  du dehors ce qu'elles éclairent, et aucun de ces lieux n'est plus grand que le fondu (le plus long, le
  Temple : 290 m). Elles s'effacent entre 300 m (ou 25 fois leur portée, si c'est plus) et un quart plus
  loin. **Rien ne change à l'image.**
- **Les lampes à l'air libre** (599 : les lanternes de Port-Azur, du Bois-Doré, de Carène, les fenêtres du
  château…) : de loin, la tache qu'elles éclairent fait partie de la nuit. C'est un réglage d'image, donc
  le choix de l'auteur : **Paramètres > Image et fluidité > « Lampes lointaines : allumées / éteintes »**.
  « Allumées » (comme avant) tant qu'il n'a pas choisi ; « éteintes », elles suivent la même règle. Les
  ampoules, les fenêtres, les néons, qui brillent d'eux-mêmes, ne changent dans aucun des deux cas.

| Lampes dont le moteur s'occupe | Avant | V248, « allumées » | V248, « éteintes » |
|---|---|---|---|
| du village, de jour | 398 (dont 255 à plus de 400 m) | 312 (197) | 129 (27) |
| du village, la nuit | 452 (277) | 363 (216) | 164 (30) |
| du quai de Néopolis, la nuit | 465 (450) | 321 (306) | 25 (10) |

Ce sont des comptes (pas de carte graphique ici) : ce que « éteintes » rapporte en temps d'image reste à
mesurer au casque, la nuit ; c'est à l'auteur de voir si la nuit y perd.

Une lampe est rangée à son arrivée, puis revue 3 s, 15 s et 60 s plus tard : créée à un endroit et posée
ensuite à un autre, elle change de cas. (Un premier critère, « à plus de deux mètres sous le sol d'une île »,
a été retiré avant la livraison : mesuré, il ne rangeait parmi les lampes enfermées que des lampes en
attente de leur place — les huit bouquets du feu d'artifice de Larsen, deux souvenirs du château — et leur
donnait un fondu que l'auteur n'avait pas choisi.)

### Les particules
Le moteur ne donne pas de boîte à un jeu de particules : la règle des petites choses ne les voyait pas.
396 jeux du processeur (feux, fumées, fontaines) et 58 de la carte graphique (lucioles, sillages, brumes)
étaient dessinés de partout, et ceux du processeur encore calculés douze fois par seconde, aussi loin qu'on
soit. On estime maintenant leur étendue (d'où partent les grains, jusqu'où ils vont pendant leur vie) et
on leur donne la portée d'un objet de cette taille. Mesuré dans le jeu : une torche, 350 m ; le feu de camp
du village, 700 m ; une fumée de cheminée, 900 à 1 100 m. Les 90 grands jeux (30 m et plus : les panaches des
volcans, les pluies, les brumes, les feux d'artifice) restent dessinés de partout, comme toute grande masse.
Au-delà de sa portée, la veille ne calcule plus un jeu du processeur.

### Les paliers de loin
Le Temple englouti, le Royaume des Racines, les lieux des quêtes et la teuf sont posés « une fois les
habitants installés », après le recensement de la fin du chargement. 41 gros maillages n'avaient donc jamais
eu leurs versions allégées, dont les Racines (153 000 triangles d'un seul tenant). `allege_loin_v211.gd` fait
un second recensement trois secondes après le début de la partie, étalé (une milliseconde par image).

### Forgefer
La cité des nains est à 70 m sous la mer ; on y est transporté par la Grande Porte, on ne la voit jamais du
dehors. Ses 857 objets étaient pourtant préparés et envoyés à la carte graphique dès qu'on se promenait sur
l'île des nains (141 depuis le village de départ). Elle suit maintenant la règle du Royaume des Racines
(`cache_v215.gd`) : dessinée seulement si l'on est sous terre, près d'elle.

### Les objets oubliés au point zéro du monde
Les papillons du Bois-Doré, les mouettes et les six barques de pêche de Tazira, les trois voitures du
monorail de Cliquetis, les carpes de lumière de Néopolis, les chauves-souris de Sombreval ne prenaient leur
place qu'à la première visite de leur île. D'ici là, **115 objets visibles (57 000 triangles) attendaient au
point zéro du monde : sous le sol du village de départ**, dessinés pour rien dès la première image du jeu.
Ils prennent place à leur création.

### Les géants
La boîte d'un maillage porté par un squelette est prise au repos, dans le repère des os : deux centimètres,
pour un géant comme pour un enfant. Les géants (15 m) n'étaient donc plus dessinés au-delà de 250 m, alors que
leur vie continue jusqu'à 520 m : en arrivant sur l'île, on ne les voyait pas, puis ils apparaissaient d'un
coup. Un grand corps (4 m et plus) reçoit la portée de la taille de son squelette : 850 m pour un géant.
Les habitants ordinaires gardent la leur.

### Trois petites choses
- Un objet sans forme à sa création (une étiquette au texte vide, un signe sans image, un maillage donné
  après) n'avait jamais de portée : il est revu à 3 s, 15 s et 60 s, puis une fois par minute tant qu'il vit
  (la ficelle des cerfs-volants de la Cité des Nuées n'est tracée que quand on s'approche du parc : c'est la
  base des essais, en groupe, qui l'a montré).
- Un vêtement porté (boîte d'un centimètre) n'avait pas de portée : de loin, le corps s'effaçait, pas l'habit.
- Les traces sur les murs de Sombreval : un seul lot pour toute la ville (550 m), avec une portée de 120 m
  comptée depuis son milieu. Au bord de la ville, elles n'étaient jamais dessinées.

### Le relief qui cache, et ce qui arrive après lui
Le cache taillé dans le relief (V232) est troué au-dessus de tout ce qui est sous terre — mais il ne
connaissait que ce qui existait pendant sa construction, une minute après le début de la partie. Un lieu bâti
plus tard (le donjon maya de l'Île des Trois Soleils, bâti à la première visite) restait sous un cache plein.
Sans conséquence aujourd'hui : ces lieux sont clos et profonds, on y est transporté, le cache est alors
au-dessus de tout. Mais un lieu creusé près de la surface, qu'on regarderait par son entrée, aurait vu ses
objets disparaître. `occlusion_v232.gd` regarde maintenant chaque maillage qui arrive (0,6 s puis 20 s plus
tard) : s'il est sous terre, les carrés du cache au-dessus de lui et à 15 m autour sont retirés. Le cache ne
peut que rétrécir : rien de ce qui se voyait ne peut disparaître à cause de cela. Mesuré en faisant le tour
des îles : 86 objets (les donjons aztèque et maya de l'Île des Trois Soleils) retirent 375 carrés sur 21 777 ;
au démarrage, rien.

### Ce qui n'a pas été touché, et pourquoi
- **Ysmara n'a pas de paliers de loin** (29 gros maillages) : la planète est bâtie pendant le voyage, l'auteur
  la trouve assez fluide, et calculer des paliers à l'arrivée risquerait des à-coups.
- **Une trentaine de nœuds travaillent encore à plus de 600 m du joueur** (31 vus du village : les fées, la
  caverne, les petits moaïs, les navires à l'ancre) : chacun ne fait presque rien. La série empêche leur
  nombre de grandir (elle se tient au village : 60 au plus, et chaque famille a son compte). Quand on est
  ailleurs, une vingtaine de nœuds du village s'y ajoutent (les mannequins et les jarres d'entraînement, les
  compagnons, les âmes des armes, deux nacelles) : même remarque. Les « chefs d'orchestre » (un nœud par
  système du jeu, posé au point zéro) ne comptent pas : ils n'ont pas de place.
- **90 grands jeux de particules** (30 m et plus) restent dessinés de partout : ce sont des masses du
  paysage (un panache, une pluie, une brume). La veille les calcule moins souvent de loin.
- **Les tout petits objets** : l'idée de raccourcir la portée de ce qui fait moins de 36 cm a été mesurée et
  abandonnée (2 % des objets dessinés depuis le village, souvent une erreur de mesure sur des habits).

## 3. Les trésors à trouver (`tests/series/40_tresors.gd`)
Aucun essai ne couvrait les trésors enterrés, le coffre de la Mouette Têtue, les trappes du Temple, les coffres
des caves ni les passages secrets des maisons. La série les passe en revue, et elle a trouvé deux quêtes
qu'on ne pouvait pas finir :

- **La Râpe d'Or (Al Dente, « Le Grand Spaghetti boude »)** : la pelle n'acceptait que le sol de l'île du
  village, de la jungle et de Port-Azur. Sur le sable d'Al Dente : « Impossible de creuser ici ». Le sol d'Al
  Dente est ajouté (`digging_v33.SOLS`).
- **Les cinq fleurs de braise (Braise, « Les Jardins de Cendre »)** : depuis que le relief du volcan a changé,
  la première pente où chercher (à 70°) est partout trop raide ; la boucle y restait jusqu'au bout, et aucune
  fleur n'était posée. Celles qui manquent sont cherchées tout autour du volcan, avec les mêmes règles.

La série vérifie maintenant que chaque endroit nommé par une quête existe (109 endroits) et que la pelle
creuse là où une quête le demande.

## 4. Les nouveaux objets de la V247
- **Les meubles mobiles** : dans la pièce en apesanteur d'Astralys, la pile de livres et la plante restaient
  par terre pendant que leur « meuble » flottait à vide ; les plantes qui poussent quand on chante ne
  poussaient plus. Ce qu'on bâtit dans un meuble mobile reste un morceau du meuble, comme avant la V247.
- **Les caves et les pièces secrètes** : leurs objets sont inscrits avec ceux de la maison. Les pots de
  confiture de la cave de Mamie se prennent (« Prends-en un, va. »). La famille, en haut, ne voit pas ce qu'on
  casse dans la cave.
- **Le plus proche gagne** : un objet à ramasser pour le sac, ou la porte d'une maison du village, plus près
  que l'objet à prendre : E est pour lui. (Les coffres, les leviers, les autres portes étaient déjà départagés.)
- Les vingt objets de l'île de départ avaient déjà leur portée (90 m) ; aucun n'est posé sur une cachette.

## 5. La série qui garde les règles (`tests/series/31_regles.gd`)
Le même recensement que l'outil (`tests/series/_regles.gd`, inclus par une ligne `## INCLURE: _regles.gd`),
dans la base des essais. Rien n'échappe à une règle sans être nommé dans la série, avec sa raison : un ajout
au jeu qui oublie la portée d'un objet, le fondu d'une lampe, les paliers d'un gros maillage, ou qui laisse
un objet au point zéro, fait échouer la série. Elle essaie aussi les gardiens (une lampe, un phare, un feu,
un panache, des lucioles, un objet sans forme ajoutés au monde reçoivent leur portée) et repasse les règles
sur Ysmara.

Quatre séries échouaient en groupe et passaient seules ; chacune avait une vraie raison :
- `31_relief_cache` : le donjon maya, bâti par une série d'avant, était sous un cache plein (corrigé dans le
  jeu, ci-dessus) ; et « sous le cache » veut dire avoir le cache au-dessus de soi (la cabine du téléphérique
  de Cliquetis, au pied de la falaise, n'y est pas) ; un habitant rentré chez lui, rangé sous terre, n'est
  pas un décor.
- `31_regles` : les ficelles des cerfs-volants, tracées par une série d'avant, n'avaient pas de portée
  (corrigé dans le jeu : la liste lente).
- `36_parachute` : depuis la V240, le corps du casque se croyait « au sol » après `35_vr` et ne sautait
  pas. C'était l'essai, pas le jeu (en jeu, le corps est déplacé à chaque image) : l'essai fait un pas dans
  le vide avant le saut.
- `41_chemins` : la série gardait jusqu'à la fin les triangles de ses soixante détours ; en groupe, ajoutés
  à tout ce que les séries d'avant avaient bâti, ils faisaient arrêter le jeu par le système, faute de
  mémoire (6 Go, dans le conteneur des essais — pas sur le PC). L'essai encore : il rend ses triangles après
  chaque détour.

Toute la base (95 séries) passe maintenant en groupe.

## Les fichiers
- `pcvr/scripts/portee_v192.gd` : les lampes, les particules, les objets sans forme, les grands corps.
- `pcvr/scripts/menu_v8.gd`, `pcvr/data/langues/en.json`, `es.json` : le réglage « Lampes lointaines ».
- `pcvr/scripts/allege_loin_v211.gd` : le second recensement ; un maillage vu sans rien à gagner est marqué.
- `pcvr/scripts/cache_v215.gd` : Forgefer (la liste `SOUTERRAINS`).
- `pcvr/scripts/occlusion_v232.gd` : le relief qui cache troué aussi par ce qui arrive sous terre après sa pose.
- `pcvr/scripts/village_elfe_v42.gd`, `tazira_v60.gd`, `cliquetis_v61.gd`, `neo_v94.gd`, `sombreval_v121.gd` :
  les bêtes, les barques, le monorail, les carpes placés dès leur création ; les traces de Sombreval.
- `pcvr/scripts/digging_v33.gd` : le sol d'Al Dente. `pcvr/scripts/braise_dehors_v70.gd` : les fleurs.
- `pcvr/scripts/maisons_pieces_v81.gd`, `maisons_scenes_v81.gd`, `maisons_v81.gd`, `prises_v247.gd` : les
  meubles mobiles, les annexes, les pots de confiture, le plus proche gagne.
- `tests/outils/audit_regles.py` et `.gd`, `tests/series/_regles.gd`, `31_regles.gd`, `40_tresors.gd` ;
  `31_allege_loin`, `31_cache`, `31_relief_cache`, `64_prises` complétées ; `36_parachute` (le pas dans le
  vide), `41_chemins` (la mémoire) ; `tests/lancer.py` (INCLURE).

## Ce qui reste à mesurer sur le PC
Les comptes ci-dessus sont faits sans carte graphique. Le gain en temps d'image (surtout la nuit, et sur
l'île des nains) reste à mesurer au casque : le journal de `8_vr.bat` le dira à la prochaine balade. Pour le
réglage des lampes : une balade de nuit avec « allumées », une autre avec « éteintes », et l'on compare.
À regarder aussi : l'Île des Trois Soleils, où le relief qui cache est maintenant troué au-dessus des deux
donjons (un peu moins de choses cachées par le relief à cet endroit, une fois l'île visitée).
