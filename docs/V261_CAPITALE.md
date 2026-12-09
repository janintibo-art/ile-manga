# V261 — La capitale des Blobs : trois quartiers, trois ponts, la Halle de la Gelée

Premier morceau du chantier « le royaume des Blobs, digne d'un grand peuple » (demandé le 8 décembre au soir,
après la V260). L'auteur a choisi les quatre directions proposées (une vraie capitale, des monuments, la cour et
les fêtes, un royaume qui rayonne) et une allure **mélangée** : les monuments en marbre blanc, or et bleu roi ;
les quartiers en gelée colorée. La V261 fait **la vraie capitale**.

## Trois îles-quartiers autour de Haute-Gelée (`planete_v222/quartiers_v261.gd`)

Elles flottent un peu plus bas que la grande île (2 à 5 m), à 214–230 m de son milieu. Chacune a son herbe, sa
roche taillée en goutte renversée, ses cristaux, sa balustrade de marbre et d'or (ouverte au bout du pont).

| Quartier | Où | Ce qu'on y trouve |
|---|---|---|
| **le Quartier des Bulles** | nord-est | une place en mosaïque, la **fontaine à bulles** (trois gouttes de gelée ; quatorze bulles montent, grossissent et éclatent), quatre bancs, huit maisons (gouttes, maisons à deux bulles, tours) : les artistes de la cour |
| **le Quartier du Marché** | sud-ouest | la **Halle de la Gelée** : un damier de marbre, dix-huit colonnes blanches, une voûte de gelée dorée sur des arcs d'or, une horloge à chaque pignon, une goutte d'or au faîte ; **six étals** (un comptoir bas ; le marchand se tient sur une estrade derrière, il y monte par le bout de l'étal) ; quatre maisons |
| **le Quartier des Artisans** | nord-ouest | la **Grande Louche** d'or au milieu de la place ; trois ateliers où l'on entre : **la Gelière royale** (une fabrique, ses cuves), **l'Atelier des Bulles**, **les Capes de Velours** (couture) ; six maisons |

## Trois ponts

Le Pont des Bulles, le Pont du Marché, le Pont des Artisans. Un tablier en arc (il monte de 2,4 m au milieu),
un chemin de gelée au milieu, des parapets à panneaux de gelée et à main courante d'or, deux réverbères et une
lanterne, une **arche de marbre et d'or à chaque bout** (ses murets rejoignent la balustrade), et sur la grande
île une **avenue** bordée de réverbères qui part du rond de la ville. Les ponts portent (des prismes qui suivent
le tablier) et leurs garde-corps arrêtent ; le dessous reste vide.

## Le sol suit le bord

Le sol de la grande île était un cylindre invisible : il portait un peu au-delà de la balustrade. Il est
remplacé par **des secteurs** (`ile_blobs._sol_secteurs`) qui suivent le bord de chaque île, la grande comme les
quartiers. Qui passe par-dessus une balustrade tombe vraiment, et un nuage le rattrape (25 m plus bas, comme
avant).

## Dix-huit habitants de plus (`pnj/blobs_capitale_v261.gd`)

Tous adultes. Chacun a sa maison (on y entre), son emploi du temps, une dizaine de répliques qui annoncent la
suite du chantier (l'opéra, l'académie, la grande fête, le port des nuages, les ambassades) et un mystère : un
pot de gelée sans étiquette, chaque premier du mois, payé en perles « qui ont un petit œil dedans ».

- **Les Bulles** : Dame Praline (ancienne cantatrice), Maître Caramel (l'allumeur de réverbères), Meringue
  (poétesse), l'Amiral Nougat (la Flotte des Nuages, à la retraite), Fondant (peintre : les quatre portraits du
  palais), Guimauve (maître à danser : le Grand Tremblement), Dragée (astronome), Sirop (le fontainier).
- **Le Marché** : Dame Cassonade (fruits), Pistache (confiseur), Chantilly (gelées), Tapioca (souvenirs).
- **Les Artisans** : Maître Gélatine (la Gelière), Sucre-d'Orge (souffleuse de bulles), Dame Velours (capes),
  Réglisse (bijoutière, à la Halle), Muscade (épices d'en bas, à la Halle), Grenadine (la porteuse).

Haute-Gelée compte maintenant **31 Blobs**, **30 maisons** et **7 boutiques et ateliers**.

## Trois objets neufs (`inventory_v28.gd`, `planete_v222/objets_capitale_v261.gd`, `pcvr/tools/icones_v261.py`)

- **Pot de gelée royale** (Chantilly, 14 pièces) : rend quatre cœurs.
- **Bonbon de nuage** (Pistache, 3 pièces) : rend un cœur.
- **Bulle-souvenir** (Tapioca, 25 pièces) : une curiosité ; on la secoue, des paillettes de gelée retombent sur
  le petit palais.

Pas d'alcool sur les étals : jus, sirops, tisanes.

## Traductions

262 textes neufs en anglais et en espagnol. Les quartiers : *the Bubble / Market / Artisans' Quarter*, *el Barrio
de las Burbujas / del Mercado / de los Artesanos* ; la Halle : *the Jelly Hall*, *el Mercado de la Jalea* ; la
Gelière royale : *the Royal Jelly Works*, *la Fábrica Real de Jalea*. Les Blobs vouvoient (espagnol : usted).

## Ce qui vient ensuite

V262 les monuments (l'opéra de la Gelée, l'académie et son observatoire, l'avenue des processions, le musée de la
dynastie), V263 la cour et les fêtes, V264 le royaume qui rayonne (le port des nuages, les ambassades).

## Tests

Série `95_ysmara_capitale` (nouvelle) ; `95_ysmara_blobs` (30 maisons, 7 portes, 31 habitants) et
`95_ysmara_dedans` (80 maisons, 22 boutiques) mises à jour.
