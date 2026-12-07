# V252 — le quartier de la Glacière, à Pogo-les-Glaces

Demande de l'auteur (7 décembre) : « agrandir la ville du héros et mettre un donjon souterrain avec des
monstres drôles et des énigmes genre Sokoban ». Ses choix : Pogo-les-Glaces (la ville des Givrés, le peuple
du héros, sur Ysmara) ; un nouveau quartier ; des monstres farceurs qu'on bat pour rire ; d'abord des caisses
qu'on pousse d'une case, puis des blocs de glace qui glissent jusqu'au mur.

Le plan : **V252** le quartier (et l'entrée de la Glacière, fermée) ; **V253** la Glacière, premier étage
(les caisses, les Grelottins) ; **V254** le second étage (la glace qui glisse, le chef des Grelottins).

## Le quartier (`pcvr/scripts/planete_v222/glaciere.gd`, bâti par `pogo.gd`)
La ville a grandi hors de son rempart, à l'ouest, sur la mer gelée (de 100 à 246 m du Petit Soleil).
- **La Porte des Tailleurs** : une arche de blocs de glace dans le vieux rempart (une brèche de 19 m), son
  linteau, ses glaçons de toutes les couleurs, un petit soleil. Un chemin y mène depuis le marché, entre les
  igloos de Stalac et de Frimas (au large du décor de la vieille ville, qui reste où il était).
- **La Rue des Tailleurs** : cent mètres de dalles de glace claire, des bordures de neige, cinq réverbères de
  glace, huit guirlandes de lampions en zigzag d'une façade à l'autre.
- **Quinze maisons de briques de glace** : chaque brique en relief, sa teinte ; des piliers d'angle, un toit
  à deux pans sous la neige, sa crête de glaçons à la couleur de l'habitant, des glaçons sous l'avant-toit,
  une porte de planches cloutée (on aime les clous, ici), des fenêtres qui luisent et leurs volets, une
  cheminée, des congères. Trois ont un étage. On entre partout : huit maisons (chez les nouveaux
  habitants), quatre boutiques (le Four du Dégel, la Boîte à Chansons, le Salon des Crêtes, la Taillerie de
  Glace : leurs enseignes, un pain, une note, une crête, un bloc et sa scie) et trois réserves (le grenier à
  luges, la réserve de bois, celle de poisson séché).
- **La Patinoire du Dégel** : une piste de glace bleue en ovale (rayée par les patins), une barrière de
  blocs de neige ouverte sur la rue, six mâts de lampions, deux bancs, la cabane à patins de Glagla. Les
  Givrés y patinent : ils glissent sur l'ovale (la posture du skate, sans planche), s'arrêtent pour parler.
- **La Place de la Glacière** : des dalles en rond, deux bancs, deux braseros ; les trois sculptures de
  Névé (la tête d'un Givré qui sourit, la guitare de Riff, un bonhomme qui saute) ; la cour de la Taillerie
  (des piles de blocs de glace, un bloc à moitié scié, un chevalet à poulie qui soulève un bloc, des
  traîneaux).
- **La Glacière** : la vieille cave des ancêtres, sous une butte de neige. Un perron de trois marches, une
  arche de gros blocs, la clé de voûte au petit soleil, un escalier qui descend vers la grille de glaçons,
  prise dans la glace (« E : la grille de la Glacière » : elle ne s'ouvre pas encore ; Grêlon la dégèle un
  peu chaque matin). Un panneau cloué : une tête de Grelottin barrée. Une lanterne bleue.
- Derrière les maisons : des cours de neige (bonshommes, luges, tas de bûches, séchoirs à poissons).
- Un mur de blocs de neige et de pics de glace autour du quartier (avec de vraies collisions) ; au sud-ouest,
  la banquise se relève en colline : le mur coupe le coin, rien n'est bâti au-delà.
- Rien de sauvage n'y pousse (ni glaçons, ni pierres, ni brins : `pogo.zones_glaciere()`, et le shader des
  brins prend maintenant neuf ronds au lieu de cinq).
- Une étincelle de la quête de Mémé Verglas tombait là : elle est un peu plus au nord.
- Toute la ville (la vieille et le quartier) reste en sept maillages (un par matière) ; les pics et les
  glaçons sont de petits cônes (15 sommets pour cinq côtés, au lieu de 180).

## Les Grelottins (`planete_v222/grelottin.gd`)
Des boules de neige vivantes, hautes comme un genou : deux grands yeux qui luisent dans le noir, un sourire
trop large et deux petits crocs de glace, des moufles bleues, trois pointes de givre sur la tête (ils imitent
les crêtes des Givrés) et un bonnet volé, de travers. Ils vivent dans la Glacière et ils y ont tout
chamboulé (les caisses, les blocs : de là viendront les énigmes). Pour l'instant, l'un d'eux guette derrière
la grille : il se cache derrière le gros glaçon, sort la tête (de côté ou par-dessus) quand on approche, nous
regarde, glousse et se recache ; trop près, il ne sort plus. Son rire : `tests/outils/sons/grelottins.py`
(`grelottin_rire`).

## Les huit Givrés du quartier (`pcvr/scripts/pnj/glaciere_habitants_v252.gd`)
| Qui | Rôle | Où le trouver |
|---|---|---|
| Grêlon | vieux maître tailleur de glace, gardien de la Glacière | devant la Glacière |
| Banquise | tailleuse de glace, son apprentie (la Taillerie : éclats de givre, flocons, cristaux) | dans la cour de la Taillerie |
| Fondue | boulangère (le Four du Dégel : beignets, pain au miel, croissants, gâteau, chocolat) | à son comptoir dehors |
| Givrette | coiffeuse de crêtes (le Salon des Crêtes : gel à crête, huile, flocons) | devant son salon |
| Crécelle | chansonnière des Engelures (la Boîte à Chansons : disques de glace, partitions) | assise devant sa boutique, la guitare |
| Névé | sculpteur de glace | à ses sculptures, sur la place |
| Glagla | gardien de la patinoire, le seul Givré qui a toujours froid | sur la piste, à la cabane |
| Sorbet | crieur du quartier | partout dans la rue (et près de la Porte des Tailleurs) |

Le soir, ils sautent au concert : sept places de plus dans la fosse. Leurs répliques glissent déjà ce qu'il
faudra savoir en bas : « un bloc, ça se pousse, ça ne se tire jamais », « un bloc dans un coin, c'est fichu ».

## Trois objets neufs
Le beignet du Dégel (à manger), le gel à crête et le disque de glace gravé (des curiosités de Pogo) : leurs
images (`pcvr/tools/icones_v252.py`, CC0) et leurs modèles (`planete_v222/objets_glaciere_v252.gd`).

## Essais
- `tests/series/95_ysmara_glaciere.gd` : le quartier bâti, le sol plat, rien de sauvage, les noms, les
  chemins (tous reliés, au large de tout ce qui est construit), la rue libre, les quinze portes et leurs
  habitants, entrer au Four du Dégel, les huit habitants et ce qu'ils vendent, les objets neufs, Fondue à son
  comptoir, patiner sur l'ovale, sculpter, la grille, le Grelottin (il sort la tête, se cache tout près, reste
  dans la cave), la première visite, la sauvegarde, la fosse, ce que ça coûte à dessiner.
- `95_ysmara_givres` et `95_ysmara_dedans` comptent maintenant les portes et les habitants du quartier.
- Images d'atelier : `bash tests/outils/rendu_planete.sh DOSSIER glaciere_haut,glaciere_rue,glaciere_place,glaciere_patinoire,glaciere_maisons,glaciere_nuit,glaciere_grille`.
