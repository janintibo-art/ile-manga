# V276 — La chasse sous-marine sur Maréa : le fusil harpon, les méduses, les murènes, les requins du large

Quatrième des cinq versions de la pêche de Maréa (V273 les fonds, V274 le magasin, V275 le bateau, **V276 le harpon et les dangers**, V277 les concours).

## Ce qui change pour le joueur

- **Chez Hameçon** : le fusil harpon (70 pièces : 75 cm, portée 5 m, poissons jusqu'à 8 kg), le fusil harpon long (160 : 110 cm, deux sandows, portée 7,5 m, jusqu'à 40 kg, plus long à réarmer), la combinaison néoprène (50 : dans le sac, les méduses glissent dessus trois fois sur quatre). Hameçon explique la chasse et ses dangers.
- **Les proies** : sous l'eau, autour du plongeur, sept poissons du coin, ceux que la ligne prendrait là (lagune, récif, tombant, large, Nord ; l'heure compte ; pas de sardines, trop petites, ni d'espadon ou de poisson-lune). Ils flânent ; si l'on fonce sur eux, ils filent ; si l'on reste immobile, ils viennent voir et tournent autour (l'agachon des chasseurs). Un tir, raté ou non, effraie les voisins.
- **Le tir** : fusil en main, sous l'eau, un clic (la gâchette au casque) : la flèche part où l'on vise (au PC : le centre de la vue ; au casque : la main droite), au bout de son fil. Touché : le poisson revient avec la flèche, dans le sac et le carnet de pêche (espèce, record, « nouvelle espèce »). Trop gros pour le fusil : il arrache la flèche et file. La flèche qui touche le fond revient. Il faut ensuite réarmer (1,6 s ; 2,4 s pour le long).
- **Les méduses** : dans la lagune et sur le récif, entre la surface et 3,5 m. Qui les frôle se fait piquer (un cœur). La combinaison protège le plus souvent.
- **Les murènes** : dans des trous de rochers, au fond du récif et du tombant ; la tête dehors, elles ouvrent et ferment la gueule pour respirer. Qui passe à moins d'un mètre et demi se fait mordre (un cœur). Un coup de harpon les renvoie au fond du trou pour un moment : on ne les tue pas.
- **Les requins du large** : seulement au large. Ils viennent après vingt secondes de chasse là-bas, et à deux, vite, quand un poisson saigne. Ils tournent, approchent, chargent, mordent (deux cœurs). Un requin qui charge arrache la prise qui revient au bout du fil. Un coup de harpon (ou de poing) le fait fuir ; au troisième, il renonce et file au large : on ne le tue pas. Hors de l'eau, ou loin du large, ils s'en vont.
- **Le sang** : en Public averti, un nuage rouge quand un poisson est touché ou qu'un requin mord ; en Tout public, des écailles et des bulles.
- **Le carnet** compte les prises au harpon et a une partie « Sous l'eau ».
- **Correction** : avec une des cannes de la V274 en main (ou le fusil), le clic au PC lançait aussi un coup d'épée (`hero_v28.attack` ne connaissait que la canne d'origine).

## Comment c'est fait

- `planete_v268/chasse_sous_marine.gd` (nouveau) : les proies (les modèles des poissons de `objets_peche.gd`, mis à la taille du poids tiré), le tir (la flèche, le fil, la collision sur le trajet), les méduses (le shader `meduse_v55`, sans lumière), les murènes (le trou en blocs de récif, la tête, la mâchoire), les requins (le maillage et le matériau des requins de chez nous, `vie_marine_v55`, avec une cible pour les coups), le nuage (sang ou écailles selon `Public`).
- `planete_v268/marea.gd` : la crée et l'anime (`tick`) ; rien ne se construit avant la plongée.
- `main.gd` : au casque, la gâchette passe au fusil (`chasse_sm.vr_tick`).
- `fishing_v32.gd` : `prise_externe(id, kg, mode)` (une prise hors de la ligne compte au carnet), `stats["harpon"]`.
- `hero_v28.gd` : `attack()` ne frappe pas avec une canne ou le fusil en main.
- `inventory_v28.gd`, `planete_v268/objets_peche.gd` : les deux fusils et la combinaison (« outil », sorte « Chasse sous-marine »), leurs modèles. `pnj/ondins_habitants_v270.gd` : Hameçon les vend.
- `planete_v268/peche_marea.gd` : le carnet (« Au harpon », « Sous l'eau »).

## Tests et photos

- Nouvelle série `96_marea_harpon`. `96_marea_peche` : Hameçon vend quatorze articles.
- `tests/outils/photos_pc.gd` : clés `harpon` (une murène, une méduse, un requin, trois poissons autour de la cible), `bancs` et `brume_vol` (cacher les bancs autour du plongeur, couper la brume volumétrique) pour trouver les taches blanches vues sous l'eau le 15 décembre. Liste `tests/memoire/outils/photos_harpon.json` (dossier `harpon276`).
