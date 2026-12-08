# V258 — Le palais du roi Gloup XIV et la salle des Anciens

Deuxième morceau du chantier des Blobs (`docs/V257_HAUTE_GELEE.md`) : « c'est parti pour la V258 ». Le palais
royal de Haute-Gelée s'ouvre, et sous lui, creusée dans la roche de l'île, la salle secrète des Anciens.
La V259 fera la quête du secret (les indices des quatre villes ; le cercle du cratère deviendra caché).

## Comment on entre : la quête du plateau

1. **Dame Pectine** (la confiserie « À la Gelée Royale ») : le porteur du palais « s'est fondu de trac ». Le
   plateau du roi attend sur une **petite table ronde devant sa porte** : la gelée de lune, sous une cloche
   d'argent. « E : prendre le plateau du roi ». (Si elle n'est pas là, un mot sur la table : « Pour le palais.
   Porteur, ne traînez pas ! — P. »)
2. **La grille d'or** : sans le plateau, un garde : « Le palais n'est pas ouvert aux visiteurs… Sauf le plateau
   du roi, évidemment. Le plateau passe toujours. » Avec le plateau, le garde ouvre ; la nuit (pas de garde),
   le sceau royal de la cloche brille et la grille s'ouvre toute seule. **La grille et la grande porte
   rouge** s'ouvrent (leurs battants tournent sur leurs gonds), et restent ouvertes.
3. **La salle du trône** : en s'approchant du trône (à 5,5 m), on pose le plateau : le roi l'engloutit d'un seul
   « gloup » ; 40 pièces et deux gâteaux de lune. Le plateau vide revient sur le guéridon.

## Le palais (`planete_v222/palais_v258.gd`, appelé par `ile_blobs.gd`)

- **Dehors** : la terrasse, le grand dôme (désormais **troué** là où passe le couloir ; le trou est caché dans le
  **pavillon d'entrée** : un bloc blanc, deux pilastres d'or, une imposte qui luit, une couronne au fronton,
  un balcon sur le toit), la **grande porte** à deux battants cloutés d'or, la **grille à deux battants**.
  Les deux petits dômes sont un peu plus petits et plus loin (ils perçaient le grand, vu de dedans).
- **La salle du trône**, une rotonde : seize colonnes blanches et or, l'entablement, une balustrade (on
  s'arrête là ; derrière, le déambulatoire sous la voûte), un sol de marbre (cercles, filets d'or, une rose au
  milieu), le tapis rouge, la voûte bleue étoilée (les étoiles luisent), le lustre (seize ampoules), deux
  candélabres, l'estrade (trois marches rondes), **le trône d'or et de velours**, le guéridon ; à l'est,
  **le portemanteau du roi : douze chapeaux** (melon, haut-de-forme, bonnet à poil, perruque, toque, casquette
  de la Poste, béret, tiare de cristal, bicorne, **le vieux chapeau de pierre**, chapeau à plume, couronne de
  voyage) ; à l'ouest, **quatre portraits** des rois d'avant (Gloup Ier, VII, XI, XIII ; sur chacun, un petit
  œil peint en haut à gauche) ; des bannières bleu roi brodées d'une couronne.
- **Ce qui arrête** : le dôme est une couronne de secteurs (de 11,75 m à 18,6 m du milieu, ils se chevauchent un
  peu), coupée là où passe le couloir (le pavillon a ses murs) ; la grille et la porte ont chacune leur boîte,
  qui s'efface quand elles s'ouvrent (`_mobiles`).

## Le roi Gloup XIV (`pnj/blobs_habitants_v257.gd`, fiche « gloup »)

Un grand Dignitaire violet (1 m de rayon, 2,1 m), **couronne** (nouveau chapeau de `pnj_blob_v257.gd`), cape
et col d'hermine, écharpe et médaille, **sceptre** (nouveau). Il vit sur son trône (`agenda` : toujours
« trone ») et ne le quitte jamais. Il dit « nous » ; il signe des décisions qu'il n'écrit pas ; il ne porte
jamais le chapeau de pierre (« il était là avant le palais »). Ses lignes changent après le plateau, le
passage, la salle des Anciens.

Les Dignitaires ont de nouvelles lignes une fois le palais ouvert (`palais_blobs`) ou la salle trouvée
(`salle_anciens`) ; Maître Agar donne l'indice du chapeau (« le douzième, je ne l'ai jamais fait : il est en
pierre… et il a un œil »).

## Les chapeaux et la trappe

« E : soulever le chapeau » : chacun a sa surprise (un bonbon à la menthe, un lapin en gelée, une recette, une
vieille carte d'Ysmara où quatre villes sont marquées d'un œil — l'annonce de la V259…). **Le vieux chapeau de
pierre** : un œil gravé s'ouvre, **la dalle grise derrière le trône glisse**, une petite barrière d'or sort du
sol autour du trou (« Pas celui-là !… Oh. Trop tard », dit le roi). Avant : « E : regarder la dalle » (un œil
gravé, « du même gris que quelque chose que tu as déjà vu »).

## La salle des Anciens (sous le palais, 30 m plus bas, dans la roche)

« E : descendre l'escalier secret » : un fondu ; dans le noir (encore au palais, au soleil), **les quatre
miroirs prennent leur image** ; on arrive au pied de l'escalier en colimaçon.

- Une salle ronde de 13 m (un mur droit, une voûte), sombre : des cercles de runes au sol, un filet de runes au
  mur, des points de lumière dans la voûte, des yeux peints sur les murs.
- **Le Grand Œil** flotte au-dessus d'une vasque de lumière : il **suit du regard**, cligne parfois, un anneau
  de lumière tourne autour.
- **Quatre miroirs** ovales, chacun tourné vers sa ville (dans la vraie direction) : **chacun montre sa ville
  vue d'en haut** (une caméra par miroir, `SubViewport` rendu une fois quand on descend : rien ne coûte pendant
  qu'on est dans la salle).
- **Cinq Anciens** (`planete_v222/ancien_v258.gd`, le croquis C) : **l'Aïeul Agaragar** (trois lobes, une
  couronne d'éclats) près de l'Œil ; **Carraghène** (Pogo), **Alginate** (Mycélia), **Xanthane** (Vertige),
  **Guar** (Grouillebourg) devant leur miroir. Ils flottent, leurs anneaux tournent, ils se tournent vers nous
  quand on s'approche. « E : écouter … » : des phrases énigmatiques (l'Aïeul : « Dans chaque ville d'en bas, nous
  avons laissé un œil… Si tu les trouves tous les quatre, reviens. » — la V259).
- La salle compte comme **sur l'île** (pas de « nuage qui rattrape ») ; **les soleils d'Ysmara ne l'éclairent
  pas**, la lumière du ciel n'y descend presque pas (`planete.gd`).
- « E : remonter l'escalier » : on se retrouve dans la salle du trône, derrière le trône.

## Corrigé en passant

- Entrer chez un Dignitaire : on se faisait « repêcher » hors de la maison (l'île croyait qu'on était tombé :
  `blobs.tick` reçoit le dernier endroit sûr d'Ysmara quand on est dans une maison). Corrigé.
- Un millier d'erreurs « ARRAY_FORMAT_COLOR » au chargement (le cercle de lumière du cratère). Corrigé.
- « parler à Son », « parler à Le », « parler à Capitaine » : `main.talk_label_v126` et l'étiquette des Blobs
  gardent le titre (« parler au Capitaine Gelbert », « parler à Sa Majesté »).
- Un nuage de l'île (qui se tourne toujours vers nous) traversait la salle des Anciens : il est poussé plus bas.

## La sauvegarde (`blobs.gd`)

`plateau` ("", "porte", "livre"), `palais`, `passage`, `salle`, `chapeaux` ; au chargement, la grille, la porte,
la trappe et le plateau sont remis comme il faut. Trouvailles : `plateau_pris`, `plateau_roi`, `palais_blobs`,
`passage_anciens`, `salle_anciens`.

## Essais

- Série `95_ysmara_palais` (nouvelle) ; `95_ysmara_blobs` (treize habitants : le roi).
- Vues d'atelier : `bash tests/outils/rendu_planete.sh DOSSIER hg_portail,hg_trone,hg_roi,hg_chapeaux,hg_salle,hg_miroir,hg_salle_haut`
  (rendu OpenGL, une approximation du jeu).
