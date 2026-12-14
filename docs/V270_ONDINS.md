# V270 — Maréa : les Ondins, le peuple de la mer (Grand-Ponton)

La troisième étape de Maréa (voir `V268_MAREA.md`, `V269_NAVETTES.md`). L'auteur avait choisi « un nouveau
peuple marin » ; les villages se peuplent un par un, Grand-Ponton d'abord.

Aussi dans cette version : **un plancher de fond dans les barques et les pirogues** (l'auteur avait vu l'eau
de la mer dedans, sur l'aperçu de la V269) : `bateaux.gd`, `_fond`.

## Le peuple

Les **Ondins** : tous des adultes. Une peau aux teintes de la mer (gris perle, bleu ardoise, vert d'eau,
abysse), de fines **nageoires** derrière les oreilles (en éventail ou en pointe, de la couleur de la fiche),
trois **ouïes** de chaque côté du cou, des cheveux couleur d'algue, d'écume, de sable ou de nuit, des yeux
clairs ; des tenues de marins et de pêcheurs (cirés, bonnets, vestes de laine, tabliers).

Ils naissent sur l'eau et ne touchent la terre qu'une fois dans leur vie, à Tourne-Phare. Ils se saluent par
« Belle eau ! », se quittent par « Bon vent ! », appellent les visiteurs « Pieds-Secs ». Ils ne se battent
pas : ils se poussent à l'eau. On ne boit pas d'alcool chez eux (« la tête, on en a besoin sur l'eau »).
Leurs mystères (pour plus tard) : le Grand Fond, la cloche qu'on entend sous l'eau les nuits de double pleine
lune, la troisième lune que Vieux Balise a vue, ce que cherchent les Lumens.

**La Veillée des Deux Lunes** : chaque soir de 20 h à 23 h, sur la grand-place de Grand-Ponton, autour d'une
lanterne : on regarde Flux et Reflux se lever, on se dit les nouvelles, Ressac joue sa chanson pas finie.

## Grand-Ponton

| Ondin | Rôle | Où (le jour) |
|---|---|---|
| Capitaine Nacre | capitaine du port | la capitainerie, les quais |
| Brume | cartographe des courants | son banc devant la capitainerie, le phare |
| Varech | poissonnier (**boutique** : sardine, maquereau, dorade, bar) | la criée |
| Perle | perles et coquillages (**boutique**) | la criée |
| Mère Écume | la gargote « La Bouée Tiède » (**boutique** : soupe de salicorne, galettes d'algues, sardines grillées, brochettes, tisane de brume, thé vert) | son comptoir sur la place |
| Corail | guichetière des navettes | le guichet, à la racine du ponton des navettes |
| Vieux Balise | gardien du phare (il dort le matin, veille la nuit) | le phare |
| Mérou, Bigorneau | pêcheurs | au bout des pontons de pêche, sur une caisse |
| Amarre | docker du grand quai | les quais |
| Ressac | musicien | son banc près de la lanterne (la guitare) |
| Grand-mère Lagune | conteuse | son banc sur la place |

Le midi, la terrasse de la gargote (deux tables) ; le soir, la Veillée ; la nuit, chacun chez soi (une porte
devant chaque maison : on y rentre, on disparaît). Chacun a ses répliques (l'accueil, lui, l'île, une rumeur,
un appel) et ce qu'il aime ou déteste qu'on lui offre.

## Comment c'est fait

- `pnj/ondins_habitants_v270.gd` : les fiches (comme les Éclats, les forains) : le corps d'un aventurier de
  Montjoie (clé « corps » : jamais un enfant), la peau, les cheveux, la tenue (« costume »), la fiche
  « ondin », l'agenda, les répliques, les boutiques.
- `pnj/pnj_ondin_v270.gd` : le corps d'un Ondin (hérite de `pnj_braise_v70.gd`) : les nageoires (un maillage
  en éventail, fait une fois par forme), les ouïes (sur l'os « neck »).
- `planete_v268/gens.gd` : le chef d'orchestre : le plan de marche de chaque village peuplé (`PLANS` : des
  points sur les planches, leurs liens), les lieux (posés par `villages.gd`), une porte devant chaque maison
  (reliée à l'allée par le pied de la perpendiculaire) ; un habitant naît à chaque image ; les places, l'heure,
  la Veillée, le nom du lieu (le journal dit « Maréa, Grand-Ponton »).
- `villages.gd` : les maisons et les lieux de chaque village sont notés (`_info["maisons"]`, `_info["lieux"]`) ;
  de nouvelles pièces : `_banc_m`, `_table_m`, `_comptoir`, `_guichet`, `_caisse` (les bancs s'inscrivent dans
  `bancs_v183` : on s'y assoit juste) ; Grand-Ponton reçoit les étals de la criée, la gargote et sa terrasse,
  le guichet des navettes, trois bancs, la lanterne de la Veillée, deux caisses au bout des pontons de pêche.
- `marea.gd` : une étape de construction de plus (« gens », 14 en tout).

## Photos

`tests/memoire/outils/photos_marea.json` : les portraits des douze Ondins et quatre vues de Grand-Ponton
habité (la criée, la gargote, le guichet, la Veillée), à prendre sur le PC de l'auteur (le serveur ne dessine
pas les habitants). À regarder avec lui : la taille et la couleur des nageoires, les teintes de peau.

## Tests

`96_marea_ondins` (voir `tests/LISEZMOI.md`).

## Ensuite

Les autres villages, un par un (chacun son ambiance) ; les maisons où l'on entre ; des quêtes (la cloche du
Grand Fond, la troisième lune…).
