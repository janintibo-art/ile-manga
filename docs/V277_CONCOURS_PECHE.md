# V277 — Les concours de pêche de Grand-Ponton

Cinquième et dernière des versions de la pêche de Maréa (V273 les fonds, V274 le magasin, V275 le bateau, V276 le harpon et les dangers, **V277 les concours**).

## Ce qui change pour le joueur

- **Hameçon organise un concours par jour**, de 7 h à 18 h. Dans son dialogue, un sujet de plus : « Le concours de pêche ? ». Elle présente l'épreuve du jour, ses règles et ses prix, et propose l'inscription (10 pièces). Un seul concours par jour.
- **Quatre épreuves**, une par jour à tour de rôle :
  - le plus gros poisson (un seul compte : le plus lourd) ;
  - le plus beau panier (tout s'additionne, au poids) ;
  - le plus d'espèces (un point par espèce ; à égalité, le poids départage) ;
  - la chasse sous-marine (au fusil harpon seulement, au poids).
  Les trois premières se jouent à la ligne ou à la traîne ; ce jour-là, une prise au harpon ne compte pas, et l'inverse le jour de la chasse sous-marine. Les vieilles bottes ne comptent jamais.
- **Le déroulement** : inscrit, quinze secondes pour gagner son coin ; la cloche sonne : cinq minutes. Trois Ondins concourent : Mérou, Bigorneau et Amarre (Perle, Bigorneau et Amarre à la chasse sous-marine). Leurs prises sont tirées comme les nôtres, selon leur coin, leur appât et leur adresse ; on entend parler d'eux quand l'un prend la tête ou sort une belle pièce (et quand l'un remonte une botte). Chaque minute, le temps qui reste et notre place.
- **Le tableau du concours**, deux poteaux et un panneau, à côté de l'étal d'Hameçon : l'épreuve, le temps, le classement ; hors concours, les heures d'inscription et les résultats du dernier. Au PC, pendant l'épreuve, le même classement dans un petit cadre en haut à droite ; au casque, le tableau et les messages.
- **La fin** : la cloche, le classement, les prix : 100 pièces au premier, 40 au deuxième, 15 au troisième ; au premier concours gagné, la coupe du concours de Grand-Ponton (laiton martelé, anses en nageoires, poisson d'argent sur le couvercle). Le carnet de pêche compte les concours joués, gagnés, et les podiums. Hameçon donne les résultats du dernier concours.
- Quitter Maréa pendant l'épreuve l'abandonne (l'inscription n'est pas rendue).

## Comment c'est fait

- `planete_v268/concours.gd` (nouveau) : l'épreuve du jour (`epreuve_du_jour`, d'après `temps_v56.day_count`), le dialogue (`choose`, les choix « c277:… »), le déroulement (`inscrire`, `tick`, `finir`, `abandonner`), les concurrents (`Peche.tirer`, `Peche.poids_especes`), les scores, le tableau (Label3D), le cadre du PC ; les textes traduits morceau par morceau (`_tf`, comme les répliques des habitants).
- `fishing_v32.gd` : le signal `prise(id, kg, mode)` (« ligne », « traine », « harpon ») ; `stats["concours"]` sauvé avec la pêche.
- `main.gd` : les choix « c277:… » du dialogue vont au concours.
- `pnj/ondins_habitants_v270.gd` : le sujet spécial d'Hameçon.
- `planete_v268/marea.gd` : crée le concours et son tableau, le fait avancer même quand on est dans une maison, l'abandonne quand on quitte Maréa.
- `inventory_v28.gd`, `planete_v268/objets_peche.gd` : la coupe et son modèle. `planete_v268/peche_marea.gd` : la ligne « Concours » du carnet.

## Tests et photos

- Nouvelle série `96_marea_concours`.
- Photos du PC : `concours_tableau` ajoutée à la liste du soir (`tests/memoire/outils/photos_harpon.json`, dossier `soir277`).
