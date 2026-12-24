# V278 — Les habitants de Lagon-Clair

Première des versions qui peuplent les autres villages de Maréa (Grand-Ponton l'est depuis la V270). Lagon-Clair, le village en arc autour de son lagon, avait ses bungalows, son Grand Faré et ses pirogues, mais personne dedans.

## Ce qui change pour le joueur

- **Huit Ondins vivent à Lagon-Clair**, tous adultes, chacun dans un bungalow au bout de sa passerelle :
  - **Mère Anémone**, la doyenne, gardienne du Grand Faré (debout près de la lampe, le jour) ;
  - **Natte**, la tisserande de palmes, et **Écaille**, la guérisseuse aux algues : le marché du Faré, deux étals de bambou sous le bord du grand toit ;
  - **Corallie**, la jardinière du corail, et **Conque**, le sonneur de conque, au bord du Faré, côté lagon (Conque se tient sous le Faré de 18 h à 20 h, l'heure de son signal) ;
  - **Pagaie**, le bâtisseur de pirogues (son chantier et ses tréteaux au ponton de l'ouest), et **Huître**, l'éleveuse de perles (au bout du même ponton ; ses deux lignes de bouées blanches flottent au-delà) ;
  - **Vieux Tortue**, pêcheur aux nasses et conteur, assis sur sa caisse au ponton de l'est, à côté de ses nasses (le ponton où l'on amarre son bateau).
- **Leur journée** : chacun à son poste ; à midi, le repas sur les nattes du Faré ; **le soir (20 h – 23 h), leur propre Veillée sous le Grand Faré**, autour de la lampe (on ne pagaie pas jusqu'à Grand-Ponton chaque soir) ; la nuit, chez soi.
- **Trois boutiques** : Natte vend le **chapeau de palme** et le **panier de palme** (objets neufs ; elle reprend coquillages et noix de coco) ; Écaille vend le **bouillon d'algues** (objet neuf, rend trois cœurs), les galettes d'algues, la tisane de brume, les noix de coco (elle reprend le corail rouge) ; Huître vend les perles moins cher qu'à la criée et les reprend.
- On s'assied sur les nattes du Faré comme sur un banc. Les répliques (présentations, humeur, métier, l'île, rumeurs) relient le village au reste de Maréa (Hameçon achète le bambou de Pagaie, Huître est la cousine de Perle, Ressac veut jouer avec Conque, la tortue géante de Vieux Tortue…).
- Les noms des Ondins sont traduits comme ceux de Grand-Ponton (Natte → Mat / Estera, Vieux Tortue → Old Turtle / Viejo Tortuga…).

## Comment c'est fait

- `planete_v268/gens.gd` : `PLANS["lagon_clair"]`, le plan de marche (les treize coudes de l'arc, le milieu de chaque tronçon, le bout de chaque passerelle de bungalow, l'allée du Faré, un tour du Faré entre les nattes et les poteaux, le bord côté lagon, le passage derrière les étals, les deux pontons). Les portes des dix bungalows se relient seules aux passerelles.
- `planete_v268/villages.gd` : `_vie_lagon` (appelé à la fin de `_plan_arc`, après les tirages au sort : les maisons et les pirogues ne bougent pas) pose les lieux (`fare_1…5` assis sur les nattes, inscrites dans `bancs_v183` ; `veillee_1…3`, `fare_chef`, `etal_natte`, `etal_ecaille`, `bord_1`, `bord_2`, `chantier`, `ponton_o`, `parc_perles`, `nasses`, `ponton_e`), les tréteaux du chantier, les bouées du parc à perles, les nasses ; `_etal_lagon` bâtit un étal (table de bambou à nattes, auvent de palmes, la marchandise de Natte ou d'Écaille).
- `pnj/ondins_habitants_v270.gd` : les huit fiches (`LC`, `LC_FARE`, `LC_VEILLEE`), corps empruntés à des aventuriers de Montjoie qui n'étaient pas encore pris.
- `inventory_v28.gd` + `planete_v268/objets_lagon.gd` (nouveau) : les trois objets et leurs modèles.
- `data/langues/en.json`, `es.json` : 108 textes.

## Tests et images

- Nouvelle série `96_marea_lagon` : huit habitants, vingt et un sur Maréa ; les nattes sont des places assises ; tous les lieux existent ; chaque Ondin a sa porte ; à 10 h chacun à son poste, Vieux Tortue assis ; on parle à Natte et on lui achète un chapeau ; trois boutiques ; les modèles des objets neufs ; le journal dit « Maréa, Lagon-Clair » ; à 21 h la Veillée sous le Faré ; à 2 h tous dorment ; les textes traduits.
- `96_marea_ondins` compte maintenant vingt et un Ondins et sept boutiques ; son contrôle du plan (chaque point et chaque bout de chemin sur un plancher, aucun ne traverse un mur) couvre aussi Lagon-Clair.
- `tests/outils/rendu_marea.gd` : vues d'atelier `lagon_fare`, `lagon_etal_ecaille`, `lagon_etal_natte`, `lagon_perles`, `lagon_nasses` (rendu OpenGL, sans les habitants : une approximation).
