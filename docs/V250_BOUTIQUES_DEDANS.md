# V250 — on entre dans les boutiques de Néopolis

Demande de l'auteur (6 décembre) : « Ce serait bien qu'on puisse rentrer dans les boutiques, qu'il y ait des
vendeurs et des allées et venues de clients. » Ses choix : un fondu pour entrer, comme ailleurs ; toutes les
boutiques ; dedans : parler au vendeur, acheter, manger, boire, s'asseoir, les services, vendre ; les
boutiques d'abord, les voitures ensuite (V251).

## Avant
Les 887 boutiques de la V249 avaient leur devanture en relief et, derrière la vitre, une pièce calculée par
le shader (`vitrine_v249`) : on la voyait, on ne pouvait pas y entrer.

## Maintenant (`pcvr/scripts/neo/boutiques_dedans_v250.gd` et ses modules)
- **On entre partout.** Devant chaque porte : « E : entrer au Konbini 24 » (gâchette au casque), un fondu,
  et l'on est dedans. La boutique est bâtie **à sa vraie place**, derrière sa vitrine (comme les étages des
  tours) : par la vitre, on voit la vraie rue, les passants, les voitures volantes, la nuit qui tombe. Les
  murs de l'immeuble ne bloquent plus pendant la visite (ses collisions sont coupées) ; ce sont ceux de la
  boutique qui tiennent. On ressort par la porte (« E : sortir »), dehors devant elle.
- **La pièce est celle qu'on voyait par la vitrine** (`boutiques_meubles_v250`, `boutiques_metiers_v250`) :
  les mêmes meubles aux mêmes places (le shader de la vitrine a été accordé aux vraies pièces). 26 métiers :
  les rayons du konbini, ses frigos et sa machine à café ; les machines de la laverie (le linge tourne) et son
  banc ; le comptoir des nouilles, ses tabourets et sa cuisine ; le tapis roulant des sushis où passent les
  assiettes ; l'étal de glace pilée de la poissonnerie (dorades, maquereaux, sardines, rougets, bars, pavés
  de saumon, crevettes, citrons et persil, une ardoise à la craie par espèce) ; les portants et les mannequins de la mode ; les rayonnages de la
  librairie et son fauteuil ; le fauteuil du coiffeur et ses miroirs ; les bornes de la salle de jeux ; la
  cabine du karaoké ; les écrans du cybercafé ; les vitrines du bijoutier… Les étiquettes des rayons et les
  affiches sont de vraies images (`www/assets/textures/neo250/`, dessinées par
  `pcvr/tools/neo_dedans_v250.py`), les sols et les murs ont leur relief (carreaux, faïence de métro, lattes,
  terrazzo).
- **Le vendeur** (ou la cuisinière, la pharmacienne, le coiffeur…), derrière son comptoir. Ceux dont la
  boutique porte le nom sont là en personne (Mama Li, Monsieur Tanaka, Maître Kaze, Papi Kumo…) ; dans
  l'électronique et le cybercafé, c'est parfois un androïde. On lui parle (ce qu'il raconte de son métier,
  de la ville), on achète ce que vend son métier, on lui vend ce qu'il achète (le poissonnier nos poissons,
  le bijoutier nos trésors, l'épicier nos fruits, le réparateur nos boulons, le libraire nos vieux livres),
  ses services : une lessive, une coupe, la tension et les égratignures à la pharmacie, le casque virtuel à
  l'électronique, l'essayage, feuilleter un livre, un tatouage éphémère, une partie de borne (un record),
  une chanson au karaoké, un poste au cybercafé (les nouvelles de la ville), les petites annonces, le bouquet
  qui dit quelque chose, le journal du jour, goûter le pain, la pêche du jour, visiter le local à louer…
- **Manger, boire, s'asseoir.** Au comptoir des nouilles, au tapis des sushis, à la table du café, au
  comptoir du bubble tea ou des jus, à la vitrine du konbini : on commande, on va s'asseoir, on est servi (le
  bol fume, les assiettes arrivent), on mange, et l'on reprend des forces. Partout où il y a un siège, on
  peut s'asseoir (« E : s'asseoir »).
- **Des objets neufs** à emporter : onigiri, bento, pain au melon, thé vert, café latte, gâteau au thé vert,
  thé aux perles, jus de mangue, gyozas, plateau de sushis, sirop et pastilles au miel (ils se mangent et se
  boivent), et des curiosités de Néopolis : le manga « Les Mondes de Travers » (tome 1 : un voyageur qui
  vous ressemble un peu), un bouquet, un robot de poche, une bague de jade, un foulard de soie. Chacun son
  image (`pcvr/tools/icones_v250.py`) et son modèle quand on le pose ou le tient (`objets_neo_v250`).
  Pas d'alcool : on est en famille.
- **Les clients** (`boutiques_gens_v250`). Certains sont déjà là : ils lisent, mangent, regardent, attendent
  leur linge. D'autres entrent par la porte (elle s'ouvre sur ses gonds), font leur tour, passent à la
  caisse et repartent dans la rue.
- **Dehors aussi, les allées et venues** (`chalands_v250`) : près du joueur, des passants sortent des
  boutiques ouvertes et longent le trottoir, d'autres arrivent et entrent ; ils apparaissent et s'effacent
  doucement à la porte.
- **Les heures.** Chaque boutique a celles de sa vitrine. Fermée, on n'entre pas : on lit l'écriteau
  (« ouvert de 7 h à 22 h », « fermé pour inventaire », le local à louer et ses heures de visite).

## La fluidité
- Une seule boutique bâtie à la fois, quand on y entre (de 30 à 600 ms derrière le fondu), défaite quand on
  sort. Ses meubles sont fondus en quelques maillages ; deux à quatre lampes, sans ombre au casque.
- Le vendeur et les clients sont des gens de la pièce (comme dans les maisons) : défaits avec elle.
- Sous le vrai soleil : les murs, le plafond et les meubles de la boutique font ombre des deux côtés
  (`maisons_v81._build`), sinon le soleil passait au travers des murs.
- Dehors, au plus quelques passants de plus, seulement entre 8 et 45 m du joueur.

## Les fichiers
- `pcvr/scripts/neo/boutiques_dedans_v250.gd` : les portes, entrer, sortir, les heures.
- `pcvr/scripts/neo/boutiques_meubles_v250.gd` : le repère de la boutique, la devanture vue de dedans, la
  porte, le plafond et ses lumières, les meubles communs (comptoirs, caisses, étagères, sièges, poissons).
- `pcvr/scripts/neo/boutiques_metiers_v250.gd` : les 26 métiers, leurs meubles.
- `pcvr/scripts/neo/boutiques_gens_v250.gd` : le vendeur, les clients, les menus, les repas, s'asseoir.
- `pcvr/scripts/neo/boutiques_textes_v250.gd` : ce qu'on dit et ce qu'on lit (traduit en anglais et en
  espagnol).
- `pcvr/scripts/neo/chalands_v250.gd` : les passants qui entrent et sortent, dehors.
- `pcvr/scripts/neo/objets_neo_v250.gd` : les modèles des objets neufs ; `inventory_v28.gd` : leurs fiches.
- `pcvr/tools/neo_dedans_v250.py`, `pcvr/tools/icones_v250.py` : les images (CC0).
- `pcvr/shaders/vitrine_v249.gdshader` : accordé aux vraies pièces.
- `tests/series/49_boutiques_dedans.gd` ; `tests/outils/rendu_tours.sh DOSSIER dedans[:konbini,ramen][,nuit]`
  (des images de dedans, studio OpenGL).
