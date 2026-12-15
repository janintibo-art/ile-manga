# V275 — La pêche en bateau sur Maréa : l'ancre, la traîne, les chasses du large

Troisième des cinq versions de la pêche de Maréa (V273 les fonds, V274 le magasin et le matériel, **V275 la pêche en bateau**, V276 le harpon en apnée et les dangers, V277 les concours).

## Ce qui change pour le joueur

- **L'ancre.** Au large (ni ponton ni plage à portée), presque arrêté : **E** jette l'ancre (dans le casque : la gâchette). On reste à bord, le bateau ne bouge plus, la chaîne plonge dans l'eau depuis l'étrave. **E** ou **Z** (le stick en avant) la lève. Le jour, avec une couchette à bord, E sert à l'ancre ; la nuit, à dormir.
- **Pêcher à l'ancre.** La canne en main, à l'ancre : on arme et on lance comme du quai, là où l'on regarde (au casque : là où pointe la main). Au-dessus des grands fonds, ce sont les poissons du large et du tombant qui mordent. Lever l'ancre fait remonter la ligne.
- **La traîne.** En avançant doucement (moins de la moitié de la vitesse), un leurre au bout de la ligne : un clic (la gâchette) laisse filer le leurre à 24 m derrière le bateau.
  - Trop vite, le leurre saute hors de l'eau : rien ne mord. Arrêté, il coule : la ligne remonte au bout de quelques secondes.
  - « Le moulinet crie : ça mord ! » : on ferre, les gaz se coupent tout seuls, et un gros poisson tire le bateau vers lui pendant le combat. Une fois le poisson pris (ou perdu), on reprend la barre.
- **La plume de traîne** (18 pièces chez Hameçon) : une tête de plomb nacrée et une jupe de plumes. À la traîne au large : bonites, thons, coryphènes, maquereaux.
- **Les chasses du large.** Le jour, au-dessus des grands fonds, un banc remonte : neuf oiseaux de mer tournent au-dessus, piquent dans l'eau, remontent en battant des ailes ; l'eau bouillonne, des bonites sautent, les oiseaux crient. On les voit de loin (la longue-vue aide). Une ligne dans la chasse : ça mord trois fois plus vite, et ce sont les chasseurs du large (quatre fois plus souvent ; presque plus de vieilles bottes). Après trois à cinq prises, le banc plonge et les oiseaux se dispersent ; une autre chasse se lève ailleurs. Deux chasses au plus autour du joueur, aucune la nuit.
- **Le carnet de pêche** compte les prises à la traîne et a une partie « En bateau » (l'ancre, la traîne, les chasses). Hameçon explique tout ça quand on lui parle de l'île.
- **Correction** : sur Maréa, la pêche dormait avec notre monde (le nœud `Peche_v32` n'était pas dans la liste des éveillés de `planete_v222/planete.gd`) : le flotteur lancé restait en l'air. Elle reste éveillée maintenant ; la V274 n'avait testé que les règles, pas le lancer.

## Comment c'est fait

- `boat_v29.gd` (le bateau du héros, chez nous comme sur Maréa) : `ancre`, `peut_ancrer()`, `jeter_ancre()`, `lever_ancre()`, `basculer_ancre()`, la chaîne (`_corde_ancre`), `frein_peche` (les gaz coupés pendant un combat), `remorquer()` (le poisson tire le bateau) ; l'ancre dans `drive()`, `prompt()`, la sauvegarde.
- `main.gd` : E au large (`_leave_boat_v29`) jette ou lève l'ancre ; à la barre, dans le casque, la gâchette va à la pêche quand on pêche (`fishing_v32.gachette_a_bord()`), au bateau sinon.
- `fishing_v32.gd` : `a_bord()`, l'état « traine », `_demarrer_traine()`, `_traine_point()`, `_traine_tick()`, la chasse (`_mult_chasse`, `chasse_ici`), les prises à la traîne (`stats["traine"]`), la visée à la caméra quand on est assis.
- `planete_v268/peche_marea.gd` : la plume de traîne, `TRAINE_MIN` / `TRAINE_MAX` / `TRAINE_LONG`, le drapeau `chasse` des chasseurs du large, `tirer(…, chasse)`, la partie « En bateau » du carnet.
- `planete_v268/chasses.gd` (nouveau) : les chasses (un MultiMesh de neuf oiseaux par chasse, les ailes battues par un petit shader, repliées dans le plongeon ; les gerbes, les sauteurs, les cris).
- `planete_v268/marea.gd` : crée et anime les chasses.
- `planete_v222/planete.gd` : `Peche_v32` reste éveillé hors de chez nous.
- `inventory_v28.gd`, `planete_v268/objets_peche.gd` : la plume de traîne et son modèle. `pnj/ondins_habitants_v270.gd` : Hameçon la vend, et explique la pêche en bateau.

## Tests

- Nouvelle série `96_marea_bateau_peche` (l'ancre, la pêche à l'ancre au-dessus des grands fonds en passant par le vrai lancer, la traîne, le remorquage, les chasses, la gâchette du casque, la sauvegarde, le carnet, les textes traduits).
- `96_marea_peche` : Hameçon vend onze articles.
- Vues studio : `rendu_marea.sh DIR chasse` (`chasse_loin`, `chasse_pres`).
