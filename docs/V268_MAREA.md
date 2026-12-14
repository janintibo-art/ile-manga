# V268 — Maréa, la planète-océan

Une nouvelle planète, demandée par l'auteur : « remplie d'eau, avec des villages portuaires sur pilotis et
beaucoup de bateaux, une dizaine de villages plus ou moins grands ». Ses choix (13 décembre 2026) : on y va par
**le Vaisseau des Lumens** (deux destinations à Astralys) ; elle aura **un nouveau peuple marin** ; les bateaux,
c'est **tout** (piloter le sien, des navettes, les bateaux des habitants qui naviguent) ; l'ambiance, **un
mélange par village**.

Le chantier est découpé. **La V268 pose la planète** : le voyage, la mer, le ciel, les dix villages, les bateaux
à quai, le bateau du héros. Viendront ensuite : les navettes et les bateaux qui naviguent ; le peuple de la mer,
village par village ; les boutiques et les quêtes.

## Le voyage

Au Spatioport d'Astralys, le Vaisseau des Lumens demande maintenant où l'on va (`planete.choisir_destination`) :
**Ysmara**, **Maréa**, ou rester. Le voyage vers Maréa est celui d'Ysmara, vers le nord : le vaisseau s'élève,
l'éclair du saut (pendant lequel notre monde s'endort), puis il descend sur **l'Escale des Lumens**, une
plate-forme ronde à côté de Grand-Ponton. Maréa se construit pendant la montée, **une étape par image**
(le ciel, puis un village à la fois, puis le bateau et les poteaux : 12 étapes) ; rien n'est construit tant
qu'on n'y est jamais allé. Le retour : E (ou la gâchette) deux fois sur l'Escale.

Maréa est posée **à 8 km au nord** de notre monde (`marea.CENTRE`) : aucun lieu de chez nous ne s'y déclenche.
`planete.lieu` vaut `aller_eau`, `eau`, `retour_eau`.

## La mer

- Elle se parcourt sur **1 750 m** autour de l'Escale (`marea.RAYON`). Au-delà, la brume du large : le bateau
  vire de bord (un message), le nageur est arrêté.
- Le fond est à 38 m ; **un haut-fond de sable** monte sous chaque village (jusqu'à 1,9 m sous l'eau à
  Lagon-Clair, d'où son eau turquoise) ; **une seule terre**, le rocher de Tourne-Phare.
- **La mer, la nage et le bateau sont ceux de chez nous**, prêtés à Maréa : l'océan animé de `main.gd` (réveillé,
  teinté, il suit le joueur), `mer_v55` (la nage, la plongée ; ses fonds, l'Atlantide et sa faune restent
  endormis), et le bateau du héros (`bateau_joueur.gd` hérite de `boat_v29.gd` et prend la place de
  `main.boat_v29` tant qu'on est là : tout ce qui conduit le bateau, au clavier comme au casque, marche sans
  rien changer). Au retour, tout est rendu comme avant.
- **Le ciel** (`ciel.gd`, `shaders/planete_v268/ciel.gdshader`) : un soleil, **deux lunes, Flux et Reflux**,
  des nuages, des étoiles ; l'heure est celle du jeu. La brume de mer efface le lointain (on voit un village à
  600 m, on le devine à 1 300 m) ; de haut, dans le vaisseau, elle se lève.

## Les dix villages (`villages.gd`)

| Village | Où (m, depuis l'Escale) | Ce qu'on y voit |
|---|---|---|
| **Grand-Ponton** | au pied de l'Escale | le grand port : une place en croix, la halle, le phare, le quai |
| **Lagon-Clair** | 730 m au sud-ouest | une promenade en arc sur l'eau turquoise, des farés de bambou coiffés de palmes, des pirogues |
| **Froidécume** | 890 m au nord-est | les cabanes peintes des pêcheurs du Nord, toits d'ardoise, séchoirs à morue, un phare |
| **Mille-Lanternes** | 780 m à l'est | un quadrillage de ruelles, toits retroussés, pagode, portiques laqués, lampions, jonques |
| **Les Filets-Bleus** | 670 m au nord-ouest | le village des pêcheurs : les filets qui sèchent, la halle à marée |
| **Cale-Sèche** | 780 m au sud-est | le chantier naval : une coque sur ses bers, des toits de tôle, les caboteurs |
| **Cordelune** | 1 000 m à l'ouest | huit plates-formes sur de hauts pieux (5,6 m), des ponts de corde, une rampe |
| **Bois-Flotté** | 910 m au sud | des cabanes de bric et de broc |
| **Les Roselières** | 1 200 m à l'est-nord-est | des îles de roseaux tressés qui flottent en anneau, des barques de roseau |
| **Tourne-Phare** | 1 370 m au sud-ouest | le rocher, le grand phare (son faisceau tourne la nuit), trois cabanes |

Chaque village a : ses planchers sur pilotis (on y marche partout, on tient dessus), ses maisons (six formes de
toit, neuf styles de murs), **ses échelles** qui descendent à l'eau (on remonte en nageant), **son ponton** où
amarrer le bateau du héros, **un poteau indicateur** au départ du ponton (une flèche par autre village, tournée
vers lui, avec sa distance), ses fanaux (la nuit : les vitres, les lampions, les fanaux s'allument ; de vraies
lampes, peu nombreuses, qui s'éteignent de loin). La première visite de chaque village est annoncée et gardée
dans la sauvegarde.

**Sans habitants encore** : le peuple de la mer arrive dans les versions suivantes. Les maisons ne s'ouvrent
pas encore.

### Comment c'est fait (pour la fluidité)

- `kit.gd` : toute la géométrie d'un village est rangée **par matière** dans des tableaux, puis posée en **un
  seul maillage par matière** et **une seule boîte à collisions** par village. Dix villages : environ 79 000
  triangles en tout, bâtis en un quart de seconde (un village par image pendant le voyage).
- `bateaux.gd` : **sept modèles** de bateaux (barque, bateau de pêche, pirogue, jonque, voilier, caboteur,
  barque de roseau), chacun fait une fois ; à quai, **un MultiMesh par modèle et par village**, avec la couleur
  de chaque coque ; ils dansent sur l'eau dans le village où l'on est.
- Les villages se voient de loin (2 400 m : on navigue à vue) ; les bateaux à quai jusqu'à 1 100 m.

## Le bateau du héros

Il attend au **premier ponton de Grand-Ponton** (« les Lumens l'ont fait suivre ») : le même que chez nous, avec
ses améliorations. Dix pontons où amarrer, un par village. Il ne traverse ni les pilotis ni les planchers
(`villages.bloque`), s'échoue sur les hauts-fonds, vire de bord dans la brume du large. Sa place sur Maréa est
gardée dans la sauvegarde, à part de celle de chez nous (le bateau de chez nous ne bouge pas).

Sur Maréa : pas d'aéronef (« sur Maréa, on va en bateau »), pas de voyage rapide ; si l'on tombe à bout de
forces, on se réveille sur l'Escale.

## Le mode testeur

Voyages : « Maréa, la planète-océan : l'Escale des Lumens (sans le voyage) », « Maréa : choisir un village »
(on est posé sur son ponton), « Rentrer de Maréa (à Astralys) ».

## Traductions

Tous les textes neufs en anglais et en espagnol. Les noms des villages restent les mêmes dans les trois langues
(comme Port-Azur).

## L'atelier

`bash tests/outils/rendu_marea.sh DOSSIER [tout | mots]` : des vues d'atelier de chaque village (une
approximation : sans carte graphique, lumière et matières simplifiées), et leurs planches de contact.

## Tests

`96_marea` (voir `tests/LISEZMOI.md`).

## Ensuite

1. Les navettes entre villages et les bateaux des habitants qui naviguent.
2. Le peuple de la mer, village par village ; les maisons où l'on entre.
3. Les boutiques, les quêtes.
4. De vraies photos sur le PC de l'auteur (le rendu d'atelier ne montre ni la vraie mer ni la vraie lumière),
   et une balade au casque pour régler la brume, la nuit et la mer avec lui.
