# V225 : le Bourlingueur, la soucoupe refaite, la lumière, les étoiles

Retours du joueur après un tour dans le casque (30 novembre 2026).

## Les étoiles d'Ysmara
`shaders/planete_v222/ciel.gdshader` : le champ d'étoiles passe sur une grille en volume (comme le ciel de
chez nous) : trois couches, des étoiles de plusieurs points d'écran, bleutées ou dorées, qui scintillent.
Avant : un seul point d'écran chacune, six fois moins nombreuses — on ne les voyait presque pas.

## La lumière trop forte
- Astralys (`temps_v56.gd`, `eclat`) : le jour, à moins de 300 m de la cité et au-dessus de 330 m, le soleil
  baisse de 34 % et le ciel de 38 % (fondu jusqu'à 480 m). Vu sur les photos du PC : sol et dômes brûlés.
- Ysmara (`planete_v222/ciel.gd`) : Vespa 1,25 → 1,0 ; Ilo 0,35 → 0,26 ; ciel 1,0 → 0,74 le jour ; brume
  aérienne 0,55 → 0,4.
- À juger dans le casque ou sur des photos du PC : l'atelier (OpenGL) ne rend pas ces réglages.

## Le Vaisseau des Lumens (`planete_v222/vaisseau.gd`, `_details`)
Nervures, joints, hublots, tuyères (elles s'embrasent en vol), pieds à patins, passerelle (rentrée en vol) ;
sous le dôme : arceaux, banquette, fauteuil, pupitre en arc, écrans, Ysmara en hologramme. Huit dessins de
plus, un par matière.

## Le Bourlingueur (`planete_v222/rover.gd`)
Le 4x4 lunaire, garé au cratère (`planete.GARAGE`). Pas de moteur physique : une place, un cap, et la
hauteur du sol sous chaque roue. `monter()`, `quitter()`, `lacher()`, `avancer(delta)`, `obstacle(x, z)`
(vide, eau, pente, mur). `planete.nous_porte()` : main appelle `ride_tick` à la place de la marche.
E / bouton A : descendre. Une borne au cratère le fait revenir. Sauvegardé (`rover`).
Reste à faire : un bruit de moteur.

## Les habitants figés au deuxième voyage
`planete.endormir_terre()` appelle `veille_v218.tout_reveiller()` avant d'endormir la veille : sinon les
habitants d'Ysmara mis au ralenti pendant qu'on était chez nous n'étaient plus jamais réveillés.

## Les sauts, la vitesse, les sensations (le même soir)
- `rover.gd` : 72 km/h, turbo (Maj / gâchette droite) jusqu'à 108 km/h. Une vitesse verticale (`vy`) : au
  sol il suit le terrain ; si le sol s'enfuit sous lui plus vite que la pesanteur ne le ramène, il décolle
  (`_vertical`), vole sans volant ni frein, retombe (`_atterrir` : ressorts écrasés, bruit, vibration des
  manettes). Mesuré : rien au cratère (plat), des vols de 2 à 4,7 s dans les dunes du désert, au sud.
- `sensations_v225.gd` : douces / normales / fortes / extrêmes, demandé au début d'une nouvelle partie
  (après la version) et dans les Paramètres. Règle la pesanteur des sauts, le turbo, l'inclinaison de la
  vue au casque (0 : l'horizon reste droit ; 1 : la vue penche comme le 4x4), la secousse à l'atterrissage,
  combien la tête suit les bosses, la force des vibrations. Pour l'instant : le Bourlingueur seulement.
