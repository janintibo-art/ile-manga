# V271 — Maréa : on entre dans toutes les maisons

La quatrième étape de Maréa (voir `V268_MAREA.md`, `V269_NAVETTES.md`, `V270_ONDINS.md`). L'auteur : « j'aimerais
qu'on puisse entrer dans toutes les maisons ».

## Ce qui change dans le jeu

- **Toutes les maisons des dix villages** de Maréa s'ouvrent : devant la porte, « E : entrer » (« E : entrer chez
  Varech » quand on sait qui habite là). **Les trois phares** aussi (Grand-Ponton, Les Filets-Bleus,
  Tourne-Phare).
- **Les douze Ondins de Grand-Ponton** ont chacun leur maison : la nuit, ils y dorment, et c'est eux qui nous
  reçoivent ; le jour, un mot sur la table. Vieux Balise habite son phare (sa porte est maintenant la vraie
  porte du phare, au sud de la tour ; il y va en la contournant).
- **Dedans, chaque village a ses murs** (deux à quatre variantes par village, toujours les mêmes pour une maison) :

| Village | Les murs, le sol, le plafond |
|---|---|
| Grand-Ponton | lambris blanc, papier rayé bleu, chaux bleue sur carreaux de ciment, lambris jaune ; planches de pont |
| Lagon-Clair | bambou et natte, plafond de palmes, un brasero |
| Froidécume | lambris peints (blanc, bleu pâle, jaune, vert d'eau), plafond de lambris |
| Mille-Lanternes | chaux ocre ou pierre fine sur soubassement laqué, nattes au sol, fenêtres rondes, lanterne de papier, un foyer creusé dans le plancher |
| Les Filets-Bleus | planches de cabane, papier rayé, lambris bleu |
| Cale-Sèche | bordage de bateau, plus haut de plafond |
| Cordelune | bambou, bois flotté, plafond de chaume |
| Bois-Flotté | bois flotté et tôle rouillée |
| Les Roselières | paille tressée partout |
| Les phares | pierre claire sur un soubassement de moellons, des hublots |

- **Ce qui dit qu'on est chez des Ondins** : au plafond une **lanterne de bateau** (un fanal de cuivre), des
  **poissons qui sèchent** sur une perche ; aux murs la bouée, les rames, le filet, les coquillages, la barre, le
  baromètre ; au sol le casier à homards, le corail ; **cinq tableaux de Maréa** (les Deux Lunes, la carte des
  courants et des dix villages, le voilier au couchant, le village sur pilotis au matin, la planche des
  poissons) et un **tapis de corde tressée** ; et **la trappe à la mer** : dans un coin du plancher, un panneau
  ouvert sur l'eau et une échelle (« E : regarder par la trappe » ; la première fois, un coquillage sur un
  barreau).
- **Les gens dans les maisons sont des Ondins**, tous adultes (un rôle d'enfant d'une histoire devient un jeune
  adulte) : à Grand-Ponton des voisins (jamais un voisin qu'on vient de croiser dehors) ; ailleurs, des gens du
  village, toujours les mêmes pour une maison : un corps, une peau aux teintes de la mer, des nageoires, des
  habits de couleurs franches, un nom de la mer (Galet, Embrun, Goémon, Ondine, Sterne, Salicorne… ; Vieux,
  Père, Mère, Grand-mère pour les anciens).
- Les histoires des maisons sont celles de partout (la famille à table, le fou rire, le dormeur…), plus deux
  qui vont bien aux Ondins : **le bateau en bouteille** et **la maison-aquarium**.
- **Sans alcool** : on y mange de la soupe de salicorne, des galettes d'algue, des sardines grillées, de la
  tisane de brume ; les coffres ont des coquillages, du corail, des galettes.
- Dans une maison, on reste sur Maréa (avant, on serait reparti chez nous !) ; le soleil et la lune de Maréa
  n'éclairent pas la pièce ; le journal dit le village de la porte ; on ressort devant la porte.
- Les huttes des Roselières ont maintenant une collision à la hauteur de leur voûte.

## Comment c'est fait

- `planete_v268/villages.gd` : `_maison` note dans `_info["maisons"]` la place de la porte sur la façade, le
  mur, la forme et la hauteur ; `devant_porte(fiche)` donne le point devant la vraie porte (gens.gd s'en sert
  aussi pour les portes des habitants) ; `_phare` note `_info["phares"]`.
- `planete_v268/maisons_marea.gd` (nouveau) : `noter` (les portes, style « marea », une fois les Ondins nés :
  `marea.portes_notees`), `palette` (les murs du village), `person` (les Ondins), `inconnu` (un Ondin du
  village), `habiller` (la trappe à la mer).
- `maisons_v81.gd` : trois appels pour une porte de Maréa (`palette`, `person`, `habiller`).
- `pnj/figurant_v81.gd` : une fiche « ondin » prend le corps des Ondins (nageoires, ouïes).
- `maisons_pieces_v81.gd` : le style « marea » et son fanal ; `maisons_deco_v86.gd` : les objets de Maréa et
  les poissons qui sèchent ; `maisons_scenes_v81.gd` : la cuisine ; `objets_v66.gd` : les coffres ;
  `maisons_iles_v82.gd` : la bouteille et l'aquarium chez les Ondins.
- `marea.gd` : dans une maison, Maréa attend dehors (pas de mer, pas de ciel, le soleil éteint ; les navettes
  continuent) ; `planete.gd` : entrer dans une maison n'est plus un départ de Maréa.
- `www/assets/textures/marea/` (nouveau) : les tableaux et le tapis, peints par un petit programme (sans texte
  écrit dans une langue, sauf les noms des villages sur la carte) ; `stage_assets.py` les copie.
- Série `96_marea_maisons`. Outil : `rendu_maisons.sh DOSSIER histoires "famille:marea:lagon,…"` (le troisième
  mot : le village).

## Vérifié

- `96_marea_maisons` : toutes les portes (maisons et phares des dix villages) sur un plancher, devant un mur ;
  les douze de Grand-Ponton chez eux ; chez Varech la nuit ; une maison par village et le phare de Tourne-Phare ;
  textes traduits.
- L'aperçu est un rendu d'atelier (sans carte graphique, sans le vrai ciel) : les pièces, les meubles, les gens.
