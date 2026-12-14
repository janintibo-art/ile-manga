# V269 — Maréa : les navettes et les bateaux qui naviguent

La deuxième étape de Maréa (voir `V268_MAREA.md`). L'auteur avait choisi « tout » pour les bateaux : piloter
le sien (V268), des navettes, et les bateaux des habitants qui naviguent (V269).

## Les navettes

Deux lignes, trois bateaux chacune, qui tournent de village en village :

| Ligne | Bateaux | Escales |
|---|---|---|
| **Le Levant** (bande rouge) | La Mouette, Le Cormoran, La Sterne | Grand-Ponton, Froidécume, Les Roselières, Mille-Lanternes, Cale-Sèche |
| **Le Couchant** (bande bleue) | L'Albatros, Le Goéland, Le Pétrel | Grand-Ponton, Les Filets-Bleus, Cordelune, Tourne-Phare, Lagon-Clair, Bois-Flotté |

- **La navette** (`bateaux.gd`, modèle « navette ») : 16 m, coque blanche, salon vitré à bande de la couleur
  de la ligne, timonerie sur le toit, mât, fanal et pavillon, deux rangs de bancs sur le pont arrière,
  rambarde, bouées, défenses ; son nom peint à l'arrière ; un sillage et un moteur quand elle avance.
- **L'escale** : au bout du ponton de chaque village, du côté opposé à celui où le héros amarre son bateau ;
  elle entre la proue vers le village, attend 22 secondes, recule, vire et repart. Un seul bateau à la fois
  à un poste : l'autre attend au large (Grand-Ponton sert les deux lignes).
- **Prendre la navette** : au bout du ponton, quand une navette est à quai : « E : prendre la navette du
  Levant » (ou du Couchant). Le matelot demande où l'on descend (les escales suivantes, avec le temps du
  trajet) ; la navette attend qu'on ait choisi. On est assis sur le premier banc du pont arrière, face à la
  proue (comme dans L'Hirondelle de Port-Azur : au casque, on garde son regard ; sur PC, le héros est
  assis). Aux escales intermédiaires, un message ; à la sienne, on se retrouve debout sur le ponton.
  **Gratuites** : « les Lumens y veillent ».
- **Sans navette à quai** : « E : quand passe la navette ? » donne l'attente de chaque ligne.
- Une sauvegarde à bord nous réveille sur le ponton où l'on descend ; envoyé ailleurs (réveil, mode
  testeur), on quitte la navette, qui continue sa route.

## Les bateaux des habitants

Vingt-quatre bateaux, pris dans les villages (les grands en ont plus), de leur style : barques, pirogues,
bateaux de pêche, voiliers (voiles hautes : un nouveau modèle, « voilier_voile », qui gîte), jonques,
caboteurs, barques de roseau. Chacun attend au large de son village, va à un autre village ou à un coin de
pêche, s'y arrête, puis rentre. Ils ne sont pas dessinés au-delà de 1 300 m. Pas encore d'équipage : le
peuple de la mer arrive dans les versions suivantes.

## Les routes (`routes.gd`)

Une ligne droite d'un point à un autre, qui contourne chaque village (un cercle de son rayon plus 38 m) et
l'Escale des Lumens ; un point de détour n'est jamais dans un autre cercle. Le pilote d'un bateau (`Coque`)
suit des étapes : aller à un point (en avant ou en marche arrière, en ralentissant à l'arrivée), virer sur
place, attendre. Comme L'Hirondelle : le bateau avance vers son but, son cap tourne vers lui à sa vitesse.

Les chenaux des navettes (du poste jusqu'à 30 m au-delà du bout du chenal) sont gardés libres : aucun bateau
ne mouille à moins de 12 m (plus sa demi-longueur) de l'axe d'un ponton, jusqu'à 160 m au large. Trois
bateaux à quai des Filets-Bleus, de Cale-Sèche et de Bois-Flotté ont été déplacés à l'ouest du ponton.

## La prudence

- Une navette s'arrête si le bateau du héros ou le héros à la nage est sur sa route (à 8 m, plus 2,5 s de
  sa vitesse), puis donne un coup de corne s'il y reste ; elle repart quand la voie est libre.
- Les bateaux des habitants s'arrêtent de même devant le héros et devant les navettes.
- Le bateau du héros bute contre les navettes et les bateaux des habitants (`lignes.bloque`) ; à pied ou à
  la nage, on bute contre une navette (une boîte de collision qui la suit).

## Où c'est branché

- `marea.gd` : une étape de construction de plus (« lignes », 13 en tout) ; `tick` fait avancer les lignes ;
  `bloque_bateau` regarde aussi les bateaux qui naviguent ; `_inscrire` ajoute les interactions des pontons.
- `planete.gd` : `en_navette()` (dans `nous_porte()`), `ride_tick`, `envoye_v229` (on quitte la navette).
- `main.gd` : la position sauvée à bord (le ponton d'arrivée).

## Tests

`96_marea_navettes` (voir `tests/LISEZMOI.md`).

## Ensuite

Le peuple de la mer, village par village (et les maisons où l'on entre) ; les boutiques et les quêtes. De
vraies photos sur le PC, et une balade au casque (la brume, la nuit, la mer ; et, cette fois, un trajet en
navette pour vérifier le confort).
