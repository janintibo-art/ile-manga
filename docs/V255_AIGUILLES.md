# V255 — les aiguilles de glace se brisent

Demande (7 décembre 2026) : « sur la nouvelle planète, il y a des pics de glace ; pour l'instant on passe à
travers avec la voiture lunaire, j'aimerais qu'ils se brisent quand on fonce dessus. »

## Ce qui change

Les « aiguilles » de la banquise d'Ysmara (des massifs de lames de glace, 6 à 21 m de haut) étaient un simple
dessin répété (MultiMesh), sans rien pour arrêter le Bourlingueur.

- **Assez vite, il les brise.** La vitesse qu'il faut dépend de leur taille : 24 km/h pour une petite, 41 km/h
  pour la plus grande (`rover.seuil_aiguille` : 5 + 3,5 × la taille, en m/s). Toutes cèdent sans le turbo.
  - Leur dessin s'efface ; une **souche** reste : les pieds des lames brisés en biseau (une cassure blanche,
    dentelée), les blocs du pied.
  - **14 gros morceaux** volent : la grande lame en quatre tronçons, le haut des quatre lames moyennes, le
    haut des six éclats. Les plus bas partent vite, droit devant ; le haut de la grande lame bascule en
    arrière et tombe. Avec la faible pesanteur d'Ysmara (6,5 m/s²), ils retombent lentement, rebondissent,
    glissent sur la neige, se couchent.
  - **28 petits éclats** et une **poudre de givre** (48 flocons).
  - Le Bourlingueur qui rattrape un morceau le chasse devant lui (pas de morceau à travers le capot).
  - Au bout de 14 s, tout s'enfonce dans la neige en 2 s et disparaît.
  - Le 4x4 perd 14 à 24 % de sa vitesse, la carrosserie encaisse, la tête secoue un peu (selon les
    sensations), les manettes vibrent au casque. Un son neuf : `aiguille_brise` (le claquement, le coup sourd,
    la lame qui se fend, l'éclatement, la pluie d'éclats qui tintent) ; `aiguille_chute` quand un gros morceau
    retombe (trois fois au plus).
  - La première fois : « Craaac ! L'aiguille de glace vole en éclats. »
- **Trop lent, elles l'arrêtent** : il cogne (la glace craque, une petite secousse), s'arrête contre le cœur
  du massif ; « L'aiguille de glace tient bon : recule, prends de l'élan et fonce dessus ! ». On peut
  toujours s'en éloigner (un 4x4 laissé contre une aiguille ne reste pas coincé).
- **En plein saut**, au-dessus de la pointe, il passe.
- Une aiguille brisée **le reste toute la partie** (même quand sa tuile s'en va et revient) ; elle repousse
  au prochain chargement.

## Comment

- `decor.gd` : à la construction d'une tuile, chaque aiguille est notée (sa place, sa taille, son numéro
  dans le MultiMesh). `aiguille_touchee(p, r)` cherche celle que touche un disque (le cœur du massif :
  2,6 × sa taille), dans la tuile du 4x4 (et ses voisines seulement près du bord) : 4 µs. `briser_aiguille`
  rétrécit son exemplaire sous la neige, pose la souche, lance les morceaux.
- `aiguilles_v255.gd` : les dessins (une fois, au chargement de la planète) rejouent le massif avec le même
  hasard (graine 2222, tiré dans le même ordre que `decor._definir`) et le coupent ; la vie des morceaux.
- `rover.gd` : à chaque pas, le nez (ou l'arrière en marche arrière) et le milieu du 4x4.

## Les essais

`95_ysmara_aiguilles` (quatrième morceau de la base, après `95_ysmara_caves2`).
