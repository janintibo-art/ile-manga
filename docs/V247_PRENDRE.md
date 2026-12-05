# V247 — prendre, porter, poser, lancer, casser

Demande de l'auteur (4 décembre au soir) : « l'interaction avec les objets sera la priorité : pouvoir prendre,
casser ou brûler des choses, ouvrir les placards, s'asseoir sur une chaise, déplacer une échelle, un peu tout ce
qu'on peut faire dans la vraie vie ». Le chantier est découpé en quatre versions (voir `tests/memoire/en_cours.md`) ;
celle-ci est la première : les petits objets, dans tout le jeu.

## Les gestes (les mêmes qu'au château d'Ombrelac)
- **PC** : devant un objet, « E : prendre l'assiette ». Il passe dans la main droite du héros : le bras se plie
  pour le porter devant soi, l'objet reste droit (un seau pend sous la main, par son anse), l'arme se range.
  **E tapé** : on le pose devant soi (sur la table s'il y en a une). **E tenu puis lâché** : on le lance,
  d'autant plus loin qu'on a tenu longtemps. L'arme revient dans la main.
- **Casque** : la main droite près de l'objet, **la poignée serrée** : on le prend (il suit la main, on le
  tourne comme on veut). Poignée relâchée : il tombe, ou il part avec l'élan de la main. La gâchette devant un
  objet le prend aussi. La roue des armes ne s'ouvre pas tant qu'on tient quelque chose.
- L'objet qu'on regarde passe avant l'habitant d'à côté (la vaisselle d'une table où des gens sont assis) ; un
  habitant qu'on regarde passe avant l'objet. Tant qu'on tient quelque chose, E le pose.

## Ce qui se passe
- Ce qu'on lâche tombe, rebondit, s'arrête sur ce qui est dessous : le sol, une table, **un autre objet** (on
  empile ; on prend celui du dessous, ceux du dessus retombent). Il ne se pose pas sur la tête des gens.
- **Fragile** (assiettes, verres, plats, pots, bocaux, fioles, bouteilles, pots de fleurs) : au-dessus de
  5 m/s au choc, il se brise (des éclats, le bruit de sa matière). Posé doucement, jamais.
- Dans la mer : plouf, perdu jusqu'au lendemain.
- **Les habitants réagissent** : un objet lancé qui les frôle ou les touche (une bulle) ; de la vaisselle cassée
  chez eux (ils protestent, la popularité de l'île baisse de 2, deux fois au plus par maison) ; à la
  **troisième casse**, on est mis dehors ; on sort avec un de leurs objets (ils protestent, -1).
  Dehors, près de quelqu'un : une bulle, -2 une fois par minute au plus. Maison vide : personne ne dit rien.
- **À l'aube** (nouveau jour, passé 5 h), tout revient en place. D'ici là, ce qu'on a déplacé reste où on l'a
  laissé, même si l'on quitte la maison ou le jeu (`prises` dans la sauvegarde : par lieu, la place de chaque
  objet déplacé, « c » cassé, « p » perdu ou emporté).

## Où
- **Toutes les maisons et boutiques** (elles sont meublées par `maisons_pieces_v81`) : la vaisselle des tables
  (`couverts`), les pots et bocaux des étagères murales, les livres et les papiers en pile, les bougies (leur
  lumière les suit), les pots de fleurs, les casseroles, les bocaux et le pain de la cuisine ; et l'habillage
  (`maisons_deco_v86`) : le panier à linge, le seau, les paires de bottes, les bûches, les casseroles et les
  assiettes accrochées au mur (posées, elles sont à plat), les fioles, les chopes.
- **L'île de départ**, dehors : vingt objets, autour du feu de camp (trois bûches, un poêlon, deux chopes, un
  seau), sur les caisses derrière les maisons (deux pots de fleurs, deux pommes, un livre), à la teuf de la
  plage (trois gobelets, une bouteille et une noix de coco sur la table basse, un ballon, deux coquillages).

## Comment c'est fait
- `prises_v247.gd` : la liste des objets vivants, les gestes, le vol (rayons contre le décor, calque 1), la
  casse, les réactions, l'aube, la sauvegarde ; les objets de dehors y sont fabriqués (`_fabriquer`).
- `maisons_pieces_v81.prise(sorte, base, r, h, fn)` : ce que `fn` construit part dans un nœud à lui (la même
  géométrie, les mêmes matières qu'avant ; l'ordre des tirages au hasard n'a pas changé : les maisons sont
  les mêmes). `maisons_v81` appelle `ouvrir_piece` après la construction, `fermer_piece` en sortant.
- Le héros : un modificateur de squelette (`Porter`) plie le bras droit par-dessus l'animation ; l'objet est
  tenu droit à chaque image (`_tenir_droit`).
- `main` : le module, sa sauvegarde, et l'invite « parler » qui cède à l'objet qu'on regarde.
- Ajouter un objet qu'on prend : entourer sa géométrie de `R.prise(...)` (dans une pièce) ou une ligne dans
  `DEPART` (dehors).

## Essais
`64_prises` (nouvelle série, à lancer avec la base) : dehors (les vingt objets calés ; l'invite ; E prend,
l'arme se range ; E tapé pose devant soi, l'arme revient ; E tenu lance ; la bouteille se brise ; empiler ;
le dessus retombe ; le casque ; la mer ; la sauvegarde ; l'aube) et dans une maison (la vaisselle inscrite ;
au coin de la table E prend la vaisselle ; l'objet déplacé retrouvé en revenant ; la famille proteste, la
popularité baisse, dehors à la troisième assiette ; l'objet emporté).
Images d'atelier : `bash tests/outils/rendu_prises.sh DOSSIER` (les objets, le héros qui les porte).

## Ensuite
V248 : le grand check-up demandé par l'auteur (ce qui n'est pas dessiné, la création des objets, les trésors à
trouver ; la règle doit valoir pour tout ce qu'on ajoute). V249 : ouvrir et fouiller (placards, armoires,
tiroirs), s'asseoir, se coucher. V250 : le feu et la casse (les sorts, la torche, l'épée). V251 : déplacer les
gros objets (l'échelle, les caisses, les chaises).
