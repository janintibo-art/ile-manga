# V222 — Ysmara, la planète plate des Lumens

Première étape de la nouvelle planète : le voyage et la planète elle-même (son sol, ses régions, son ciel,
ses décors). Les peuples, leurs villes et la faune viendront ensuite, région par région.

## Y aller

Au Spatioport d'Astralys (l'île flottante des Lumens), le **Vaisseau des Lumens** attend sur l'aire
d'envol. « E : partir pour Ysmara » (la gâchette dans le casque), deux fois pour confirmer. Au retour, le
même vaisseau attend au cratère des Arrivées.

## Le voyage (moins d'une minute)

Le vaisseau s'élève, monte dans notre ciel, puis file en grimpant. À 3 500 m, un éclair bleu : **le
saut**. Notre monde s'endort et son image prend sa place, un disque d'océan et d'îles qui rapetisse
derrière nous. Le vaisseau culmine à 14 km, dans l'espace (le ciel noir, les étoiles, une nébuleuse),
puis redescend vers Ysmara, traverse son ciel violet et se pose au cratère. Le passager reste debout
sous le dôme ; dans le casque, il regarde où il veut. Rien ne se commande pendant le trajet.

Ysmara se construit pendant le voyage, sans écran de chargement : sa carte est livrée avec le jeu
(`data/planete_v222/`, 2,6 Mo). Elle se charge en 40 ms et le sol se construit en 40 ms. Les décors autour
de l'aire d'atterrissage se posent pendant la descente.

## Le sommeil de notre monde

Pendant qu'on est sur Ysmara, notre monde dort : ses décors, ses villes, ses habitants, sa mer et sa faune
sont éteints. Plus rien n'y tourne, plus rien n'y est dessiné, ses collisions sont retirées. Restent
éveillés le héros, son sac, ses armes, sa magie, l'interface, l'horloge et les sons. Au retour, tout
reprend tel quel. Ysmara elle-même ne coûte rien tant qu'on n'y est pas allé.

Ysmara est posée à 8 km au sud de notre monde : aucune zone, aucun lieu de chez nous ne s'y déclenche.

## La planète

Un disque plat de 4 km (comme notre monde), qui finit par une falaise au-dessus du vide ; dessous, la
roche descend en pointe, veinée de cristaux.

| Région | Où | Comment |
|---|---|---|
| Le cratère des Arrivées | au centre | une cuvette de pierre mauve, l'aire d'atterrissage, un anneau d'eau, des menhirs de lumière |
| La banquise | au nord | une mer gelée et ses fissures, des plateaux de glace, une montagne de 430 m, des aiguilles de glace, les aurores la nuit |
| Les récifs du vide | à l'est | du basalte noir veiné de cristal qui luit ; des gouffres ouverts sur le vide ; le bord se défait en rochers qui flottent ; de grandes flèches de cristal |
| Le désert de cristal | au sud | du sable rouge, des mesas en strates, des canyons au lit sec, des amas de cristaux roses et bleus, des plantes en spirale |
| La jungle lumineuse | à l'ouest | des collines de mousse violette, des rivières et des lacs, des arbres-lanternes, des champignons géants, des bulbes de lumière ; la nuit, tout luit |

Le ciel : deux soleils (Vespa, grand et orange, porte les ombres ; Ilo, petit et blanc, le suit), une
grande lune à anneaux visible de jour comme de nuit, un ciel violet, des couchers roses et or, des nuits
étoilées. Une journée d'Ysmara suit l'horloge du jeu.

L'eau n'est jamais profonde : on marche dans les lacs et les rivières. Tomber dans le vide (au bord du
disque, dans les gouffres des récifs) ramène au dernier endroit sûr. Depuis Ysmara, le voyage rapide et
l'aéronef ne servent pas : ils sont restés chez nous.

## Comment c'est fait

- `pcvr/scripts/planete_v222/planete.gd` : le chef d'orchestre (le départ, le voyage, le sommeil de notre
  monde, la chute dans le vide, la sauvegarde).
- `sol.gd` : la carte (la hauteur partout, les régions), le terrain, l'eau, le dessous, les collisions.
  Le terrain est dessiné par la carte graphique en anneaux autour du joueur : 1 m entre deux points sous
  ses pieds, jusqu'à 128 m à l'horizon. Huit grilles de 65 × 65 points qu'on déplace : le coût est le même
  partout. Les collisions forment un carré de 128 m autour du joueur.
- `decor.gd` : les décors, par carrés de 128 m autour du joueur (une ou deux tuiles par image, environ
  1 ms chacune). Chaque sorte de chose est un seul maillage, répété par la carte graphique, avec une
  portée de vue.
- `ciel.gd` : l'environnement, copié sur celui de notre monde (les mêmes réglages de qualité et de
  fluidité, au PC comme dans le casque), les deux soleils, la lune, l'espace.
- `voyage.gd`, `vaisseau.gd` : le trajet, l'éclair du saut, notre monde vu de l'espace, le vaisseau.
- `tests/outils/planete_carte.py` : fabrique la carte (`hauteur.bin`, `regions.bin`, `carte.bin`).
- `tests/outils/rendu_planete.sh` : des images d'atelier (sol, ciel, décors, vaisseau, voyage).
- Les branchements : `main.gd` (la hauteur du sol, le voyage, la sauvegarde, le retour à la vie, l'appel
  de l'aéronef), `teleport_v58.gd` (pas de voyage rapide depuis Ysmara), `export_presets.cfg` (la carte
  est emportée).

## Les essais

`tests/series/95_ysmara.gd` fait tout le trajet : le départ, le saut, l'arrivée, la marche, les régions,
la chute dans le vide, la sauvegarde, le retour.
