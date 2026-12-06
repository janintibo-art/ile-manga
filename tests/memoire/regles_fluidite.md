# Les règles de fluidité : ce que tout ajout au jeu doit respecter

Écrit pour le grand check-up (V248, demandé le 4 décembre : « que tout soit impeccable pour ne pas détruire
le travail qu'on a fait au fur et à mesure »). Chaque règle a été posée après une mesure ; ce fichier les met
au même endroit, dit qui les applique, comment un ajout peut y échapper sans le vouloir, et comment on le
vérifie. Les mesures sont dans `fluidite.md` ; les pièges dans `pieges.md` ; le compte rendu du check-up dans
`docs/V248_CHECKUP.md`.

## Le principe
Dans le casque, c'est la carte graphique qui limite (voir `fluidite.md`). Donc : ne pas lui envoyer ce qu'on
ne peut pas voir, ne pas calculer ce qui est loin, et ne jamais faire tout cela « à la main » dans chaque
nouveau script : ce sont des gardiens communs qui s'en chargent, et un ajout n'a qu'à ne pas leur échapper.

## Les règles et leurs gardiens

| N° | Règle | Gardien | Depuis |
|---|---|---|---|
| 1 | Un objet de moins de 30 m n'est plus dessiné au-delà d'une distance qui dépend de sa taille (250 m + 40 m par mètre, 1 200 m au plus) | `portee_v192.gd` | V192, nappes V228 |
| 1b | Un objet sans forme à sa création (étiquette vide, signe sans image, maillage donné après) est revu à 3 s, 15 s, 60 s, puis une fois par minute tant qu'il vit | `portee_v192.gd` | V248 |
| 1c | Un grand corps (4 m et plus : un géant) a la portée de la taille de son squelette, pas celle de sa boîte | `portee_v192.gd` | V248 |
| 2 | Une lampe enfermée (sous terre, sous la mer : plus bas que -12 m) sans fondu à elle s'efface entre 300 m (ou 25 fois sa portée) et un quart plus loin ; à l'air libre, c'est le réglage « Lampes lointaines » (Paramètres > Image), « allumées » par défaut. Une lampe est revue 3 s, 15 s et 60 s après son arrivée (posée ailleurs, elle change de cas) | `portee_v192.gd` | V248 (les villes le faisaient à la main depuis la V70) |
| 3 | Un jeu de particules a la portée d'un objet de son étendue ; au-delà, celles du processeur ne sont plus calculées | `portee_v192.gd` (portée), `veille_v218.gd` (calcul) | V218, V248 |
| 4 | Ce qui est loin du joueur ne travaille pas à chaque image (habitants, décors animés) | `veille_v218.gd` (habitants, `decor_lointain`) | V218 |
| 5 | Un gros maillage (1 500 triangles et plus) a ses versions allégées de loin, même posé après le chargement (second recensement 3 s après le début de la partie) | `allege_loin_v211.gd` | V211, V248 |
| 6 | Ce qu'on ne peut pas voir n'est pas dessiné : les lieux fermés sous terre (le Temple, les Racines, Forgefer), le dessus des îles aériennes vu d'en bas | `donjon_v35.gd`, `cache_v215.gd` | V207, V215, V248 (Forgefer) |
| 7 | Ce que le relief cache n'est pas dessiné ; le cache est troué au-dessus de tout ce qui est sous terre, même arrivé après sa pose (un lieu bâti à la première visite) | `occlusion_v232.gd` | V232, V248 |

Une marque `portee_libre` (set_meta) dispense un objet, une lampe ou des particules des règles 1 à 3 : à
réserver à ce qui doit se voir de partout.

Et une règle de méthode : une tâche lourde s'étale sur plusieurs images et note son temps
(`lourd_v240.gd`) ; on ne construit rien tant qu'on n'en a pas besoin (les intérieurs, Ysmara, le Palier).

## Comment un ajout échappait à une règle (ce que le check-up a trouvé)
1. **Les lampes n'avaient pas de gardien** : 924 lampes sur 1 725 (notre monde), 149 de plus sur Ysmara,
   sans aucune limite de distance. 325 sont enfermées (sous terre, sous la mer) : elles ont maintenant leur
   fondu, sans rien changer à l'image. 599 sont à l'air libre : leur fondu est un réglage d'image, laissé au
   choix de l'auteur (« Lampes lointaines : allumées / éteintes », allumées par défaut). Du village de départ,
   398 lampes comptaient pour le moteur ; 312 maintenant, 129 si l'auteur choisit « éteintes ».
2. **Les particules n'ont pas de boîte** pour le moteur (`get_aabb()` rend une boîte vide) : la règle 1 ne
   les voyait pas. 396 jeux du processeur et 58 de la carte graphique étaient dessinés de partout.
3. **Ce qui est posé après le chargement** (le Temple, les Racines, les lieux des quêtes : « une fois les
   habitants installés » ; la teuf) échappait au recensement des paliers : 41 gros maillages, dont les Racines
   (153 000 triangles d'un seul tenant).
4. **Créé au point zéro, placé plus tard** : les papillons du Bois-Doré, les mouettes et les barques de
   Tazira, le monorail de Cliquetis, les carpes de Néopolis, les chauves-souris de Sombreval ne prenaient leur
   place qu'à la première visite de leur île. D'ici là, 115 objets visibles attendaient au point zéro du
   monde : sous le sol du village de départ, dessinés pour rien.
5. **Un lieu fermé sous terre resté dessiné** : Forgefer (857 objets, à 70 m sous la mer, où l'on est
   transporté par la Grande Porte) était préparé et envoyé à la carte dès qu'on marchait sur l'île des nains.
6. **Une boîte qui ment** : un maillage porté par un squelette a une boîte de deux centimètres, géant ou
   enfant. Les géants (15 m) disparaissaient donc à 250 m alors que leur veille les fait vivre jusqu'à 520 m.
7. **Une portée comptée depuis le milieu d'un lot** : les traces sur les murs de Sombreval (un lot large de
   550 m, portée 120 m) n'étaient jamais dessinées au bord de la ville.
8. **Un objet sans forme à sa création** (une étiquette vide, un signe sans image) n'avait jamais de portée ;
   et celui qui ne prend forme que bien plus tard (la ficelle d'un cerf-volant, tracée quand on s'approche)
   non plus, tant qu'on ne le revoyait que pendant la première minute.
9. **Bâti après la pose du relief qui cache** : le cache n'était troué qu'au-dessus de ce qui existait
   pendant sa construction. Le donjon maya (bâti à la première visite) restait sous un cache plein — sans
   effet tant que le lieu est clos et profond, mais un lieu près de la surface y aurait perdu ses objets.
10. **Une lampe jugée là où elle est créée** : voir `pieges.md` (les bouquets du feu d'artifice, les
   souvenirs du château).

## Comment on vérifie
- `python3 tests/outils/audit_regles.py` : tout le jeu passé en revue (notre monde de jour, dans une maison,
  de nuit, à Néopolis la nuit, puis Ysmara), ce qui échappe à chaque règle rangé par famille (le script qui a
  fabriqué l'objet) ; relevé dans `tests/sorties/audit_regles.txt`. `--lieux "@geants;@nains"` ajoute des
  lieux du voyage rapide.
- La série `31_regles` (dans la base) : le même recensement (`tests/series/_regles.gd`, partagé par une
  ligne `## INCLURE: _regles.gd`), et rien n'échappe à une règle sans être nommé dans la série avec sa
  raison. Un ajout qui échappe à une règle la fait échouer : on corrige l'ajout, ou l'on écrit pourquoi il
  a le droit. Elle essaie aussi les gardiens (une lampe, des particules, un objet sans forme ajoutés au monde
  reçoivent leur portée) et repasse les règles 1 à 3 sur Ysmara.
- Les séries d'origine restent : `31_allege_loin` (et le second recensement), `31_cache` (et Forgefer),
  `31_relief_cache` (et les trous d'après la pose), `31_veille`.
- Avant chaque recensement, l'outil et la série attendent que les gardiens soient à jour (`_rg_a_jour` : les
  objets restés sans forme revus tout de suite, le relief qui cache retaillé).
- **Lancer la base en groupe compte** : deux des manques (9 et la ficelle du 8) n'apparaissent que si une
  série d'avant a bâti le lieu ou lancé l'activité. Une série « sauvée seule » n'est pas une série qui passe :
  lire pourquoi elle a échoué en groupe.

## Ce qui reste permis, et pourquoi
- **Les boutiques de Néopolis (V249)** : de grands lots (un par îlot, 45 m) que la règle des petites choses ne
  règle pas ; chacun reçoit sa portée de son script (`neo/boutiques_v249.gd` : 150 m + la moitié de l'îlot +
  20 m), et le shader des tours reprend le pied des immeubles au-delà de 150 m. Des boîtes : marquées
  `vu_v211` (rien à gagner aux paliers). Aucune lampe : la lumière est dans leurs matières.
- **Les lampes à l'air libre sans fondu** tant que l'auteur garde « Lampes lointaines : allumées » : c'est
  un réglage d'image, il se décide avec lui (montrer avec et sans, mesurer, puis demander).
- **Ysmara n'a pas de paliers de loin** (29 gros maillages : les anneaux du sol, qui sont déjà des paliers
  faits à la main, et les lots des villes) : la planète est bâtie pendant le voyage, l'auteur la trouve assez
  fluide, et calculer des paliers à l'arrivée risquerait des à-coups pour un gain faible.
- **Une trentaine de nœuds travaillent encore à plus de 600 m** (31 vus du village : les fées, les habitants
  de la caverne, les petits moaïs, les navires à l'ancre) : chacun ne fait presque rien ; la série empêche
  leur nombre de grandir (elle se tient au village : 60 au plus, chaque famille a son compte). Vu d'ailleurs,
  une vingtaine de nœuds du village s'y ajoutent (`target_v28` : les mannequins et les jarres ; les
  compagnons ; les âmes des armes ; deux nacelles) — et l'outil compte aussi, à tort, les « chefs
  d'orchestre » posés au point zéro (un nœud par système du jeu : 130 environ) : ce compte ne se lit bien
  que depuis le village.
- **90 grands jeux de particules** (30 m et plus : les panaches des volcans, les pluies, les brumes, les
  feux d'artifice, les récifs de feu) restent dessinés de partout, comme toute grande masse ; la veille les
  calcule moins souvent de loin. Mesuré dans le jeu pour les autres : une torche, 350 m ; le feu de camp du
  village, 700 m ; une fumée de cheminée, 900 à 1 100 m.
- **Les étiquettes et les signes des habitants** reçoivent leur forme quand ils parlent : ils suivent leur
  habitant, qui n'est plus montré de loin.
- **120 nappes d'objets sans portée** : sans carte graphique (les essais), on ne sait pas où sont leurs
  pièces. Sur le PC, la règle des nappes (V228) s'applique ; non vérifié ici.

## Les relevés (4 décembre, sans carte graphique : ce sont des comptes, pas des temps)
| Ce qui échappe | Avant | Après |
|---|---|---|
| Lampes enfermées sans fondu | 325 | 0 |
| Lampes à l'air libre sans fondu (le réglage de l'auteur) | 599 | 599 (« allumées »), 0 (« éteintes ») |
| Lampes qui comptent, du village, de jour (dont à plus de 400 m) | 398 (255) | 312 (197) ; « éteintes » : 129 (27) |
| Lampes qui comptent, du village, la nuit | 452 (277) | 363 (216) ; « éteintes » : 164 (30) |
| Lampes qui comptent, de Néopolis, la nuit | 465 (450) | 321 (306) ; « éteintes » : 25 (10) |
| Particules du processeur sans portée | 396 | 0 |
| Particules de la carte graphique sans portée | 58 | 0 |
| Gros maillages inconnus de l'allègement (notre monde) | 41 | 0 |
| Objets oubliés au point zéro, sous le village | 115 | 0 |
| Objets de Forgefer dessinés du dehors | 857 | 0 |
| Maillages de géants à portée trop courte | 63 | 0 |
| Objets sans portée | 11 | 0 |
| Lots qui disparaissent de près | 1 | 0 |
| Objets sous terre que le relief qui cache ignorait (bâtis après sa pose ; tour des îles) | 86 | 0 |
| Objets sans portée parce qu'ils prennent forme après la première minute (les ficelles) | 2 | 0 |
