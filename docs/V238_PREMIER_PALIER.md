# V238 — Le Premier Palier du Grand Gouffre

Troisième étape du chantier des aventuriers d'Ysmara (V236 : le peuple et la ville ; V237 : la Guilde et
la cordée ; V238 : le premier donjon). Fichier : `pcvr/scripts/planete_v222/palier1.gd` (il hérite de
`enigmes_v69.gd`, le socle des donjons : salles, portes de pierre, coffres, monstres par salle, gardien,
chutes, évanouissement, sauvegarde).

## Y descendre
- Maître Silex, une fois l'épreuve du nid rendue : « ★ Et le premier palier du Gouffre ? ». Il l'ouvre.
- Basalte : « ★ Descends-nous au premier palier », ou E au pied du Grand Treuil. La nacelle descend
  (trois cents tours de manivelle), la cordée suit.
- Pour remonter : la corde d'appel (près du ponton, et au fond, sous le puits). On revient au pied du
  Treuil. On peut redescendre quand on veut : les monstres reviennent, la Sentinelle reste vaincue.

## Les six salles
| Salle | Ce qu'on y trouve |
|---|---|
| La Corniche | une vire de basalte au-dessus du vide, le ponton et la nacelle, la corde qui monte dans le noir ; en face, très loin, l'autre paroi du Gouffre et ses veines de cristal ; le campement des Sondeurs (la pierre plate de Géode) ; une rambarde de cordes (on ne tombe pas) |
| La Galerie des Lampes | quatre araignées de cristal ; trois lampes de cristal éteintes (E : les réveiller) ; la porte au soleil gravé s'ouvre quand les trois brillent |
| La Salle des Échos | un golem, deux araignées ; la Porte des Échos, une bouche de pierre qui répète tout : elle s'ouvre quand on ne dit rien (« … (Ne rien dire.) ») ; Fulgurite, si elle est là, avoue qu'elle lui a parlé une heure |
| Le Pont | une arche de pierre au-dessus d'une crevasse, une rambarde de cordes ; trois chauves-souris. Si l'on glisse, on revient à l'entrée de la salle |
| La salle de la Sentinelle | un tas de basalte et de cristal se déplie : la Sentinelle du Premier Palier (un golem des hauteurs grandi, 120 points de vie, des cristaux sur le dos). Vaincue, la porte du fond s'ouvre |
| La Plaque | la plaque du palier (E : graver son nom) : 70 points de Sondeur (la Troisième Corde avec ceux du nid), 60 pièces, un cœur de plus, le titre « Sondeur du Premier Palier » ; un coffre (trois éclats de cristal, deux potions de sève, 30 pièces) ; la seconde corde d'appel |

Silex, ensuite : « ★ Mon nom est sur la plaque du premier palier » ; il annonce le deuxième palier (six
cents tours : la V239). Le tableau des descentes suit l'état du palier.

## Ce qui a changé ailleurs
- **Les monstres d'Ysmara étaient invisibles et figés** (V237) : le gestionnaire des monstres (`monstres_v36`)
  s'endormait avec notre monde quand on partait pour Ysmara, et ses monstres avec lui, même ceux du nid de
  Vertige. Il reste maintenant éveillé ; ce sont les monstres de chez nous qui s'endorment, un par un
  (`planete.endormir_terre`). Le nid est une zone dangereuse (`planete.hostile_zone`) : ses araignées
  attaquent. En rentrant chez nous, les monstres d'Ysmara sont rangés.
- Sur Ysmara, entrer sous terre (une maison, le palier) ne fait plus naître les monstres du Temple englouti.
- `planete.en_gouffre()` : dans le palier, Ysmara attend dehors comme pour une maison (ni sol, ni ciel, ni
  chute dans le vide) et ses deux soleils n'éclairent pas le fond du Gouffre.
- `donjon_v35.update_inside` : la lumière du Gouffre (pénombre bleue, brume légère).
- Évanoui dans le palier : au point de reprise de la salle (`monstres_v36.respawn_player`). Sauvé dans le
  palier : on se réveillera au pied du Grand Treuil (`main.gd`). Une partie chargée sous Ysmara (y < −60)
  repart du cratère des Arrivées.

## Les outils
- `tests/series/95_ysmara_palier.gd` : tout ce qui précède, et les textes en anglais.
- `tests/outils/rendu_palier.sh DOSSIER` : huit vues du palier, en atelier.

## Ce qui n'est pas vu
Les images viennent de l'atelier (OpenGL). Dans le casque : la clarté (le palier est volontairement sombre),
le vide de la Corniche (le vertige), la Sentinelle grandie (sa tenue, ses coups), le coût des lumières.
