# V259 — Les quatre yeux de pierre et le secret des Blobs (et le château traduit)

Troisième et dernier morceau du chantier des Blobs (`docs/V257_HAUTE_GELEE.md`, `docs/V258_PALAIS_ANCIENS.md`) :
« C'est parti pour la V259 et les traductions ». On ne monte plus à Haute-Gelée dès le début : il faut
réveiller quatre yeux de pierre, un dans chaque ville d'en bas, puis écouter le secret des Anciens.

## Le cercle du cratère est caché

- Une nouvelle partie : le cercle de lumière du cratère des Arrivées est **sous terre** (2,9 m plus bas,
  invisible), et on ne peut pas monter. En regardant l'île (« E : regarder l'île »), la phrase dit maintenant :
  « Les conteurs parlent de quatre yeux de pierre, cachés dans les quatre villes. »
- Une partie d'avant où l'on est **déjà monté** garde son cercle (`load_data` : `cercle` absent → visite faite
  ou quatre yeux ouverts).
- Quand le quatrième œil s'ouvre, le cercle **sort de terre** (0,22 m par seconde), ses runes s'allument.

## Les quatre yeux (`planete_v222/oeil_ancien_v259.gd`, posés par `blobs.gd` `_yeux_construire`)

Une dalle ronde de pierre (teintée par la ville), un œil fermé gravé dessus, son « haut » tourné vers l'île.
On le touche (« E : toucher l'œil de pierre ») : la paupière glisse, l'iris s'allume, **un rayon de lumière
file jusqu'à l'île** (il s'efface en huit secondes), puis l'œil luit doucement.

| Ville | Où | Qui en parle |
|---|---|---|
| Mycélia | à 5,6 m du cœur, entre deux racines de l'Arbre-Mère, du côté de l'île | Sorgho ; Tamis (la vieille histoire des quatre yeux) |
| Pogo-les-Glaces | à 3,6 m, derrière le Petit Soleil | Verglas ; Pogo (« Mémé Verglas dit… ») |
| Grouillebourg | à 8,5 m, sur la place du Grand Chaudron | Farfouille ; Crapaude (le dicton de sa grand-mère) |
| Vertige | à 3,3 m, au pied du Fanal | Scorie ; Quartz (sa vieille carte montre les quatre) |

`Oeil.placer` cherche, autour de la direction voulue, une place à plus de 3,4 m de toute place d'habitant (sans
quoi l'habitant « vole » l'invite E) et, à Mycélia, hors des sept racines (±13°).

Le message dit le compte (« Un œil sur quatre est ouvert. », …) ; au quatrième : « Les quatre yeux sont
ouverts ! Au cratère des Arrivées… le chemin de l'île est ouvert. »

## Le secret (la salle des Anciens)

- Chaque Ancien dont on a ouvert l'œil de la ville le salue (Carraghène : Pogo ; Alginate : Mycélia ;
  Xanthane : Vertige ; Guar : Grouillebourg).
- **L'Aïeul Agaragar** compte les yeux (« Encore trois », …). Avec les quatre, il dit **le secret** : les
  Anciens ne gouvernent pas Ysmara pour la posséder, ils la regardent pour qu'elle ne s'efface pas ; ils sont
  fatigués ; ce sont eux qui ont demandé aux Lumens d'amener le voyageur, pour un regard venu d'ailleurs.
  Puis le cadeau : **200 pièces et trois perles**.
- Ensuite : **les quatre miroirs sont des portes** (« E : traverser le miroir vers Pogo-les-Glaces » : on
  arrive à côté de l'œil de la ville), et **chaque œil est un chemin** vers l'île (« E : monter à Haute-Gelée
  par l'œil »).
- Les Dignitaires (Colloïde, le roi, Glucose, Gélon) et Glycérine ont des lignes nouvelles.

Trouvailles : `oeil_mycelia`, `oeil_pogo`, `oeil_grouillebourg`, `oeil_vertige`, `yeux_anciens`,
`cercle_cratere`, `secret_blobs`. Sauvegarde (`blobs`) : `yeux`, `cercle`, `secret`, `agaragar_compte`.

## Les traductions du château d'Ombrelac

Toute l'extension du château (les cours, les quêtes de la Minuit, du Secret des Fondateurs, de Séraphine,
des sept énigmes, de la Herse, les habitants, les livres, les portraits, les objets) n'avait jamais été
traduite : **1 454 textes** en anglais et en espagnol, plus les 58 de la V259. Choix : la Maison de Minuit →
the House of Midnight / la Casa de la Medianoche ; l'Aube, le Crépuscule → Dawn, Twilight / el Alba, el
Crepúsculo ; Dame → Lady / Doña ; Maître, Maîtresse → Master, Mistress / Maestro, Maestra ; la Rectrice →
the Rector / la Rectora ; les noms propres gardés (Vespérine, Sortelame, Reliure, Hortense, Mistigri…).
En espagnol, les maîtres parlent à la classe en « vosotros » et au joueur en « usted » ; les élèves tutoient.
Les mots anciens de la leçon de calligraphie (« icelle », « moult », « oncques ») restent en français, expliqués.

Le traducteur (`langue_v104.gd`) accepte maintenant un trou de texte vide : « Quête accomplie : %s%s », « Tu
prends un livre : « %s ». %s%s »… restaient en français quand un des trous était vide.

Deux phrases du jeu changées pour se traduire (un « s » ou un « x » collé au mot ne marche pas en espagnol) :
« (Constellations dans ton carnet : %d sur %d.) » et « Tu prends %s. (Sceaux : %d sur 4%s) … ».

## Série

`95_ysmara_yeux` (quatrième morceau, après `95_ysmara_palais`) : le cercle caché, une vieille partie le garde,
quatre yeux au sol près du cœur de leur ville et loin des habitants, les indices, l'ouverture et le compte,
le rayon, le cercle qui sort, le secret et le cadeau, le miroir de Pogo, l'œil qui fait monter, la sauvegarde,
et quelques textes en anglais et en espagnol (dont le château).

Vues d'atelier : `oeil_mycelia`, `oeil_mycelia_nuit`, `oeil_mycelia_rayon`, `oeil_vertige`.
