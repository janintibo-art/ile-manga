# V264 — Le royaume qui rayonne (et Lunegarde)

Quatrième et dernier morceau du chantier « le royaume des Blobs, digne d'un grand peuple » (V261 la capitale,
V262 les monuments, V263 la cour et les fêtes). Et l'arrivée dans le jeu de **Lunegarde**, l'île des
hommes-loups faite à part par l'auteur (v1 à v3, `docs/EXT_LUNEGARDE.md`).

## Le Port des Nuages (`pcvr/scripts/planete_v222/port_v264.gd`)

Au bord ouest de Haute-Gelée, entre la rigole de l'ouest et l'avenue du Quartier des Artisans :
- **l'esplanade** de marbre et sa rose des vents ; le quai, sa bordure et sa balustrade d'or (la balustrade de
  l'île s'y ouvre) ; **six passerelles** au-dessus du vide, chacune avec son mât d'amarrage et sa bulle :
  Pogo-les-Glaces, Mycélia, **Lunegarde**, le Grand Tour, Grouillebourg, Vertige ;
- **la capitainerie** : une tour blanche à bandes bleues, sa galerie, la lanterne du phare (son registre se lit) ;
- **l'entrepôt** (caisses, tonneaux) et **la grue** dont la flèche passe au-dessus du vide ;
- **le tableau des départs**, l'étal de Pistache (« Vous êtes monté ! »), deux bancs face au vide, les drapeaux
  des cinq peuples.

**Fermé**, il dort sous les **ronces de nuage** (des nuages gris pris sur les passerelles, des tiges sombres) :
elles ferment le passage ; le tableau dit « fermé par ordre de Gloup XII », le registre s'arrête sur une page
arrachée.

## La quête du pot sans étiquette (le mystère de la V261 se dénoue)

1. Quand on connaît le chemin sous le palais (la trappe de la V258), **Chantilly** confie à son étal de la Halle
   (de 7 h à 17 h) le pot sans étiquette de son client des premiers du mois.
2. On le porte à **l'Aïeul Agaragar**, dans la salle des Anciens : le pot, c'était pour eux (un par mois depuis
   trois cents ans) ; **les perles à l'œil** sont leurs larmes (ils regardent trop) ; **la loge vide de l'Opéra**
   a un vieux tube d'écoute (ils écoutent Dame Praline) ; et **la page arrachée** du livre de la Flotte, c'est
   lui qui l'a gardée.
3. On la porte **au roi, à l'audience** (15 h – 17 h) : Gloup XII avait fermé le port à la demande des Anciens,
   « jusqu'à ce que quelqu'un d'en bas monte de lui-même ». Le roi **rouvre le Port des Nuages**.

Rouvert : les ronces s'en vont, six bulles à quai, **trois bulles volent autour de l'île**, les drapeaux des
peuples flottent ; l'Amiral Nougat devient capitaine du port, Pistache ouvre son étal ; les répliques qui
attendaient le port, les ambassades ou le pot parlent du présent ; dans la Grande Toile, le quinzième cadre
montre un portrait au fusain : quelqu'un qui a des pieds, dans une bulle.

## Les bulles volantes

On monte au bout d'une passerelle (E / Gâchette). La bulle part tout droit au large, fait le tour de l'île à
330 m (jamais à travers l'île ni les quartiers), puis file vers sa ville en descendant ; au-dessus du bord de la
ville, un fondu : on descend par l'échelle de corde **à côté de l'œil de pierre** (Pogo, Mycélia, Grouillebourg,
Vertige) ou **à côté de la gare de l'Ascenseur** (Lunegarde). **Le Grand Tour** fait le tour complet (il passe
sous l'île, au niveau des cascades) et revient au quai. On est porté comme dans le 4x4 : au casque, l'horizon
reste droit et le cap ne tourne pas (la tête garde ses mouvements) ; sur PC, assis sur la banquette. Les
voyages sont offerts par Sa Majesté. Pas de sauvegarde automatique en vol.

## Les ambassades (l'allée des Ambassades) et le commerce

Une allée pavée du rond jusqu'au port, une arche d'entrée, des réverbères ; quatre ambassades, chacune dans le
style de son peuple : **l'igloo des Givrés**, **le champignon des Nyctals**, **la maison de pierre de
Grouillebourg** (son chaudron), **le pavillon d'ardoise de Vertige** (sa couronne de cristaux). Une plaque à
chaque porte.

Les **quatre ambassadeurs** arrivent à la réouverture, chacun **de son peuple** (son corps, ses manières, sa
façon de parler) : **Grésil** le Givré (il reconnaît le petit-fils de Mémé Verglas), **Fongine** la Nyctal (elle
vit la nuit), **Mâchefer** la Trogne (et sa soupe), **Bornite** l'Éclat (la Guilde des Sondeurs). Tous des
adultes. Chacun **vend** ce que sa ville fait de mieux et **achète** ce que fait Haute-Gelée (gelée royale,
bonbons de nuage, bulles-souvenirs, cartes du ciel, gâteaux de lune). Une autre partie, port fermé : ils
n'existent pas.

## Lunegarde (l'extension de l'auteur)

Les patchs v1, v2 et v3 (`docs/EXT_LUNEGARDE.md`) s'appliquent sans conflit sur la V263. Une retouche à
l'intégration : `pnj_loup_lunegarde.gd` donne une portée de vue aux pièces posées sur la tête après coup
(oreilles, visière, anneaux : `31_regles` le demandait, « pnj_loup_lunegarde : 37 »). Ses textes ne sont pas
encore traduits (à faire quand l'île sera finie de l'autre côté). Sa série : `96_lunegarde`.

## Deux objets

- **Pot sans étiquette** (de Chantilly à l'Aïeul) et **la page arrachée** (de l'Aïeul au roi) : objets de quête.

## Traductions

121 textes neufs en anglais et en espagnol : *the Cloud Port / el Puerto de las Nubes*, *the Avenue of Embassies
/ la Avenida de las Embajadas*, *the Grand Tour / la Gran Vuelta*, *the cloud brambles / las zarzas de nube*,
*the harbour master's log / el registro de la capitanía*, *the torn page / la página arrancada*.

## Tests

Série `95_ysmara_port` (nouvelle) : les places, les noms ; fermé (les ronces barrent, le tableau, le registre) ;
la quête entière ; rouvert (bulles, ciel, drapeaux, ambassadeurs de leur peuple et leurs boutiques, agendas) ;
les six trajets (au large de l'île, des quartiers, de Lunegarde, à plus de 35 m du sol) ; trois voyages (Pogo,
Lunegarde, le Grand Tour) ; la sauvegarde ; une autre partie referme le port ; les objets ; pas d'arbre ; la
construction par morceaux ; les langues. Et `96_lunegarde` (l'extension).

## Ensuite

Le chantier des Blobs est fini. Pistes : traduire Lunegarde, une ambassade de la Meute (Lunegarde) au port.
