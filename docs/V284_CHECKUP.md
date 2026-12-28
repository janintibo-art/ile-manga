# V284 — Le grand check-up

Demandé par l'auteur : les bugs et les quêtes bloquées, la fluidité, les images et décors, les textes et
traductions. Règle : ce qui est sûrement un défaut est réparé ; ce qui change le jeu ou l'image est listé.

## Réparé
- **176 objets du sac n'avaient pas de modèle 3D** (la guitare de Clou, l'ampli, les champignons des fées, le chapeau
  du Baron, la Corne d'or…) : jetés, posés pour une quête ou tenus, on ne voyait que leur éclat. Ils ont chacun le leur
  (`objets_modeles_v284.gd`, fondus par matière et gardés en mémoire). Planches : `tests/outils/rendu_objets.sh`.
- **Six bruitages demandés n'existaient pas**, et le jeu se taisait : « porte » (la capsule des Nuées, les cabines, les
  kiosques, Ombrelac), « enclume » (Hautefond), « page », « pop », « clic », « installe ». `sfx_v50.gd`, `ALIAS`.
- **Ysmara et Maréa** : la veille (V218, ce qui est loin ne travaille plus à chaque image) s'endormait avec notre monde ;
  là-bas, tous les habitants étaient calculés 72 fois par seconde, même à un kilomètre. Elle reste éveillée.
- **Le port de Cliquetis** : le grutier et les flâneurs du quai se tenaient dans le ciel, 28 m au-dessus de l'eau.
- **Ferraille** admirait son dragon… de l'intérieur ; il est devant.
- **58 places assises** où des habitants s'asseyaient à côté du siège, ou dans le vide (le café et chez Paulo à
  Port-Azur, les bancs du cercle de Ramure, les gradins de l'arène, l'Académie Infernale…). L'outil qui règle les
  sièges (`audit_dehors.py --affiner`) ignorait les lieux donnés au choix (une liste) dans un emploi du temps ; il
  les lit maintenant. Chaque siège a été revérifié avec tous ceux qui s'y assoient (`--lieux --noms`).
- **1 810 textes traduits** en anglais et en espagnol (les boutiques, Lunegarde, les grands lieux, les tours de
  Néopolis, les bus, les monstres, l'usine). Les noms de marques et les prénoms restent.

## Contrôlé, rien à réparer
- Les 121 quêtes : donneurs, habitants, objets, lieux, récompenses.
- Le français : 18 814 mots différents relus.
- La mémoire : stable (48 habitants visités deux fois).
- Les règles de fluidité (`audit_regles.py`) : à zéro dans notre monde.
- Aucune image, aucun modèle, aucune police manquants.
- Les habitants dehors, un par un, à 14 h (559), et les 639 lieux de leurs journées : tous ont un sol.

## Pour l'auteur (rien n'est changé)
- Quelques petits ou très grands habitants (Pixel, Vibrato, Gorgoth, Gédéon…) sont encore 25 à 40 cm au-dessus d'un
  siège fait pour une autre taille. Il faudrait un siège par taille.
- Les personnages **dans** les maisons n'ont pas été repassés un par un cette fois.
- « Lampes lointaines » : la nuit, 364 lampes comptent (165 quand le réglage est éteint).

## Séries
`70_objets_modeles` et `58_lieux_sol` (nouvelles) ; `95_ysmara_rover` (la veille sur Ysmara).
