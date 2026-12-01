# V226 : les détails d'Ysmara

« C'est très beau mais ça manque de détail. » Le sol n'était fait que de couleurs et de bruit, et il n'y
avait qu'une douzaine de sortes de choses pour toute la planète.

## Le sol (`shaders/planete_v222/sol.gdshader`, `sol.gd` : `MATIERES`)
Treize textures du jeu (Astralys, terrain) : sable stellaire (désert), mousse astrale (jungle), roche
astrale et ses veines de lumière (récifs), herbe lunaire en givre (banquise), pierre craquelée (cratère),
roche (toutes les pentes, par les trois axes). La texture ne remplace pas la couleur : elle la module (son
clair-obscur) et bosselle la normale — la palette d'Ysmara ne change pas. Deux échelles (carreau de 3 m de
près, de 22 m au loin), le grain s'éteint après 700 m. Chaque pixel ne lit que les matières des régions
qui le touchent (`textureGrad` : pas de couture aux lisières). `details = 0` : comme avant.

## Les petites choses (`brins.gd`, `shaders/planete_v222/brins.gdshader`)
Cailloux, touffes, éclats de cristal, petits champignons : 13 300 exemplaires, quatre dessins. Semés une
fois dans un carré de 96 m ; le shader replie le carré autour du joueur, pose chaque exemplaire sur le
relief (la carte des hauteurs du sol), le teinte selon la région, l'efface hors de sa région, sur les
pentes, dans l'eau, sur les places des villes et au loin. Rien n'est recalculé quand on marche.

## Dix sortes de décors de plus (`decor.gd`, `_ajouts_v226`)
Fougères, troncs tombés, fleurs-clochettes (jungle) ; arches, grands squelettes (rares : clé `rare`),
buissons secs (désert) ; congères, bulles gelées (banquise) ; coraux de cristal (récifs) ; cercles de
pierres (cratère). Ajoutées à la suite : le hasard des premières sortes ne change pas.

## La vie dans l'air (`airs.gd`)
Quatre nuages de particules qui suivent le joueur : spores (jungle), sable dans le vent (désert), flocons
(banquise), lucioles la nuit (récifs, cratère). Chacun n'émet que dans sa région.

## Le vaisseau
La coque porte enfin la texture `astralys/coque_soucoupe` (plaques, relief, voyants), par les trois axes.

## À vérifier dans le casque
Les images par seconde (le sol lit plus de textures), et l'allure : l'atelier (OpenGL) n'est pas le moteur
du jeu.

## Le saut sans gel, et la fluidité

Dans le casque, l'arrivée sur Ysmara figeait l'image plus d'une seconde (1035 ms puis 476 ms au journal).

- **L'éclair tient le temps qu'il faut** (`voyage.gd` : `tenir_eclair`) : il monte jusqu'à être tout blanc, et
  seulement alors le monde change derrière lui. Il ne s'efface que lorsque tout est prêt.
- **Ysmara se construit par étapes** (`planete.gd` : `ETAPES`, `construire_une_etape()`, `etapes_ms`) : onze
  étapes, une par image, puis la Terre s'endort, Ysmara se montre, et les habitants naissent un par image.
  `saut_ms` garde la durée totale, `saut_en_cours()` dit si l'on y est encore.
- **Les tuiles de décor** se remplissent une sorte à la fois (`decor.gd` : `_tuile_debut`, `_tuile_sorte`),
  et leurs instances partent d'un seul bloc vers la carte graphique.
- **Les collisions du sol** se recalculent sur cinq images (`sol.gd` : `_collisions_suite`), sauf à la
  première construction et après une téléportation, où elles sont faites d'un coup.
- **Le journal** note chaque changement du réglage « Fluidité VR » fait dans le menu (`vr_fluidite_v199.gd`).

Ce que cela ne règle pas : les saccades sur la Terre en VR (trop de triangles et d'appels de dessin au
village). Elles restent à mesurer dans le casque avant de toucher à quoi que ce soit.
