# Le catalogue des Mondes de Travers

`Catalogue_des_Mondes_de_Travers.html` : un seul fichier, images comprises, qui s'ouvre sans Internet (sur le
téléphone ou le PC : le télécharger, puis l'ouvrir avec le navigateur). Il sert à l'auteur à s'y retrouver et à
savoir quoi modifier : les mondes et leurs îles, les habitants, les quêtes, les lieux et boutiques, les
monstres, les donjons, les objets, les sorts ; sous chaque fiche, en petit, le fichier du jeu où elle vit et la
version où elle est arrivée. **Il n'est pas sur le site du jeu** (il donne toutes les réponses).

## Le refaire (à chaque version)
    python3 tests/outils/catalogue/faire_catalogue.py              relit le code (Godot sans écran), écrit le HTML
    python3 tests/outils/catalogue/faire_catalogue.py --sans-godot  reprend la dernière lecture du code

## Ce qu'il assemble
- `donnees/auteur.json` : le catalogue de départ fait par l'auteur (décembre 2026) ; ses textes restent.
- `donnees/extrait.json` : ce que le code dit de lui-même (`tests/outils/catalogue/extraire.gd`) : toutes les
  fiches d'habitants et leur fichier, les quêtes du carnet, les grandes aventures, les objets. Les nouveaux
  habitants, quêtes et objets entrent tout seuls ; leur île vient du fichier (`iles_par_fichier`, ou l'île des
  autres habitants du même fichier).
- `donnees/complements.json` : ce qu'on écrit à la main : les îles neuves (Lunegarde), les quartiers de
  Haute-Gelée, les quêtes d'Ysmara et d'Ombrelac que le carnet ne liste pas, les descriptions des monstres,
  les fichiers de chaque île, les fichiers à ne pas lire (`fichiers_ignores` : les habitants des maisons).
- `images/` : `p/` les portraits de l'auteur, `l/` ses images de lieux, `items.webp` l'atlas des icônes,
  `r/` les rendus d'atelier (une approximation : lumière et matières simplifiées ; marqués comme tels dans le
  catalogue), `pc/` les vraies photos du jeu prises sur le PC (elles passent devant tout le reste). Le nom
  d'une image : `ile_<île>`, `ville_<quartier>`, `planete_<planète>`, ou l'identifiant d'un habitant.
- `tests/outils/catalogue/gabarit.html` : la page (couleurs du carnet du jeu, clair ou sombre, recherche,
  liens entre les fiches ; les images ne se chargent que lorsqu'on les voit).

## Les vraies photos (prises sur le PC de l'auteur)
Le serveur n'a pas de carte graphique : ses rendus d'atelier sont des approximations. Les vraies photos se
prennent avec le vrai jeu, sur le PC (`tests/outils/photos_pc.gd`, mode « portraits » depuis la V266 : chaque
habitant posé sur un plateau nu en plein ciel, au-dessus de chez lui, cadré par l'os de sa tête).
1. `python3 tests/outils/catalogue/photos_catalogue.py liste LISTE.json` : les habitants sans portrait et
   les îles sans photo.
2. `python3 tests/memoire/outils/faire_photos.py LISTE.json maj.zip VR.zip` (VR.zip : le paquet du casque de
   la version, `faire_vr.py`) ; déposer `maj.zip` dans le dossier de contrôle ; l'auteur double-clique
   `3_photos.bat` (la séance de la V266 : 293 photos en 9 minutes).
3. Rapatrier `photos\catalogue266\*.jpg`, puis
   `python3 tests/outils/catalogue/photos_catalogue.py ranger DOSSIER` (les portraits en carré de 192 px,
   les îles en 1100 px, dans `images/pc/`) et refaire le catalogue.
4. Regarder chaque photo (une planche de contact). V267 : la reprise
   (`photos_catalogue.py reprise LISTE.json`, dossier `catalogue267`) refait les ratées de la première
   séance (`RATEES`, pas rangées en attendant), les Givrés (leur grosse tête coupée) et ceux qui saluaient
   le bras levé : depuis la V267, chacun est figé au repos (« v28/idle »), les Givrés sont pris de plus
   loin, les Blobs toujours en entier. Ranger ensuite `catalogue267`, qui passe par-dessus. `ranger` ravive
   chaque photo (le contraste étiré sur la luminosité, les teintes gardées : le choix de l'auteur, les photos
   du jeu étant voilées par la brume) et recadre les Givrés et les géants (sans la bulle de ces derniers).
5. Redéposer le paquet du casque (un seul `maj.zip` à la fois sur le PC).
