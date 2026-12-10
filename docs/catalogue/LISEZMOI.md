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
