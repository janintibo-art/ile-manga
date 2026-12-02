# V236 — Vertige, la ville des Éclats : le peuple des aventuriers

Première étape d'un chantier en trois temps demandé par l'auteur : **un peuple d'aventuriers sur Ysmara,
avec une guilde où l'on monte une petite équipe, et des donjons à explorer**.

1. **V236 (cette version)** : le peuple et sa ville.
2. **V237** : la Guilde — l'inscription, les recrues, l'équipe de deux ou trois qui suit et se bat.
3. **V238 et suivantes** : les donjons, un par version, faits main (salles, pièges, boss, butin).

Les choix de l'auteur : les récifs du vide, un peuple nouveau (« les Éclats », choisi sur trois croquis),
des donjons faits main, une équipe choisie parmi des recrues.

## Les Éclats (`pnj/pnj_eclat_v236.gd`, `pnj/eclats_habitants_v236.gd`)
Une peau de basalte, le crâne nu, des cristaux qui poussent sur la tête et les épaules, des yeux qui
luisent de la couleur de leur cristal. Les cristaux luisent plus fort la nuit : dans le noir, un Éclat
s'éclaire tout seul. On ne naît pas chez eux, on « se détache » de la paroi. Ils appellent les visiteurs
« Peau-tendre » et se saluent d'un « Corde tendue ».

Leur corps : chacun emprunte celui d'un aventurier de Montjoie (clé « corps »), retouché par `complete()` :
la peau de la fiche, le crâne nu (`cheveux_style` vide, `crane` à 0), plus de chapeau (`sans`), une tenue
de Sondeur recomposée pièce par pièce (`_tenue` : le cuir reste du cuir, la toile prend la couleur
« haut », ce qui flotte prend « accent »). Par-dessus, la fiche « eclat » : la couleur du cristal, la forme
de la crête (crête, couronne, touffe, pics, court), la taille des éclats d'épaule et d'avant-bras, le
gabarit. Les yeux luisants viennent de la fiche « demon » (la lueur seule).

Quinze habitants, tous adultes :
- **la Guilde des Sondeurs** : Maître Silex (le maître), Opale (la greffière) ;
- **la ville** : Gabbro (la taverne « Le Dernier Piton »), Mamie Scorie (la gardienne du Fanal), Pyrite (la
  forge aux pitons), Quartz (le cartographe), Mica (l'équipement), Basalte (le Grand Treuil) ;
- **les Sondeurs**, les futures recrues de la V237 : Onyx (le bouclier), Druse (la soigneuse), Fulgurite
  (la mage), Jais (l'éclaireuse), Grenat (le bretteur), Tuf (le porteur), Géode (le barde).

Trois tiennent boutique (Gabbro, Pyrite, Mica). Chaque soir, de 20 h à 1 h, la **Veillée des Retours**
réunit toute la ville autour du Fanal. Leurs répliques annoncent la suite : la Guilde « n'inscrit pas
encore les étrangers », le Treuil « ne descend pas encore les Peaux-tendres ».

## Vertige (`planete_v222/vertige.gd`)
À 930 m à l'est du cratère des Arrivées (local 904, 232), sur un replat des récifs, à 81 m du bord du
**Grand Gouffre** (une faille de 24 m de large, ouverte sur le vide).
- **La place du Fanal** : un grand cristal sur son socle d'orgues de basalte, dans sa cage de laiton.
- **La halle de la Guilde des Sondeurs** : un toit sur des piliers, ouverte sur la place (pas de
  chargement d'intérieur) — le comptoir, le pupitre du maître, le tableau des descentes, trois tables.
- **Quinze maisons** en orgues de basalte, coiffées d'un cristal de la couleur de leur habitant.
- **« Le Dernier Piton »** (on y entre) et sa terrasse, **la forge aux pitons**, **la table du
  cartographe** (une maquette du Gouffre), **l'étal d'équipement**.
- **Le bord** : le Grand Treuil et sa nacelle qui se balance au-dessus du vide, une rambarde de cordes,
  trois belvédères à longue-vue.
- **La Porte des Cordées**, côté cratère : deux bouquets d'orgues, une corde à fanions entre eux.

La ville a son repère : `e` (vers l'entrée) et `g` (vers le Gouffre), d'équerre ; `W(ve, vg)` et
`A(angle, rayon)` posent un point au sol. `bord(ve)` dit où commence le vide. Neuf matières, donc neuf
maillages ; dix-huit lampes sans ombre, allumées la nuit seulement, plus le Fanal.

## La quête d'Opale (`planete_v222/eclats.gd`)
Cinq plaques de descente perdues dans les récifs, à 190–245 m de la ville (jamais dans le vide ni à moins
de 9 m du bord). La cinquième ramassée : 60 pièces, trois éclats de cristal, une potion de sève ; Opale
ferme ses cinq lignes ouvertes. Deux découvertes en plus : la ville, puis le bord du Gouffre.

## Les branchements
- `planete.gd` : deux étapes de plus (`vertige_ville`, `vertige_gens`), la naissance des habitants, le
  sommeil, la nuit, la sauvegarde (`eclats`), les trouvailles (`plaques_vertige`, `vertige`).
- `brins.gd` et `brins.gdshader` : cinq zones sans herbes au lieu de quatre.
- `maisons_v81.gd` : les habitants de Vertige sont chez eux la nuit.
- Les textes : 229 lignes de plus en anglais et en espagnol.

## Les outils
- `tests/outils/rendu_eclats.sh DOSSIER [jour | nuit]` : les quinze Éclats en rang et leurs visages.
- `tests/outils/rendu_planete.sh DOSSIER vertige_haut,vertige_place,vertige_guilde,vertige_gouffre,vertige_entree,vertige_maisons,vertige_nuit`.
- `tests/series/95_ysmara_eclats.gd` : la ville, les habitants, la quête, la nuit, le sommeil.

## Ce qui n'est pas vu
Les images viennent de l'atelier (OpenGL), pas du moteur du jeu : les Éclats et Vertige n'ont pas encore
été regardés sur le PC de l'auteur ni dans le casque. À vérifier : la tenue des cristaux sur les têtes en
mouvement, la lisibilité des visages sombres la nuit, le coût de la ville dans le casque.
