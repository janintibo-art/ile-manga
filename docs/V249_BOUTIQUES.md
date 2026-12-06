# V249 — les boutiques de Néopolis, en relief

Demande de l'auteur (6 décembre) : « beaucoup d'immeubles ont des vitrines trop similaires en bas ». Ses choix :
des boutiques en relief (pas seulement l'intérieur des vitrines), les vitrines d'abord, les voitures ensuite
(V250 : des voitures flottantes au ras de la route, qu'on conduit, et une vraie circulation).

## Avant
Le pied de chaque immeuble était peint par le shader des tours (`gratte_ciel_v94`) : une travée de 4 m sur
trois était une vitrine sombre, sinon une porte ou un rideau de fer ; derrière chaque vitre, la même boutique
d'étagères. De près, toutes les rues se ressemblaient (`tests/outils/rendu_tours.sh DOSSIER facades`).

## Maintenant (`pcvr/scripts/neo/boutiques_v249.gd`)
Chaque façade qui donne sur une rue (ou sur une ruelle, dans les Ruelles) a ses boutiques : **887 boutiques
sur 360 façades**, 26 métiers, 90 enseignes.

- **Les métiers, par quartier.** Les Ruelles : nouilles, raviolis, réparateurs de robots, tatoueurs,
  laveries, électronique, épiceries, rideaux baissés et boutiques à louer ; dans leurs ruelles (3,5 m), de
  petites boutiques une fois sur deux, le mur nu sinon. Les Arcades : salles de jeux, karaokés, bubble tea,
  mangas, cybercafés. Les Résidences : konbini, laveries, boulangeries, pharmacies, fleuristes, coiffeurs,
  cafés. Le Quai : poissonneries, sushis, cafés. Les Hauts et le centre : mode, agences, bijoutiers, cafés,
  électronique. Jamais deux fois le même métier côte à côte, ni à moins de 13 m ; un même nom rarement deux
  fois dans la même rue.
- **La devanture, en relief.** Les piliers et la corniche (granit, béton clair ou métal noir, selon
  l'immeuble), l'allège, la vitrine et ses montants, la porte (son cadre, sa vitre, sa barre, son seuil,
  l'imposte), la traverse, le bandeau et son enseigne : au néon (certains néons fatigués clignotent), en
  lettres peintes éclairées par deux lampes col-de-cygne, en lettres dorées, en caisson lumineux. Le
  pictogramme du métier collé en vinyle sur la porte. Parfois une enseigne en drapeau, un store (uni ou rayé,
  son lambrequin festonné, ses bras), raccourci ou retiré s'il toucherait un réverbère ou un arbre.
- **Ce qui dit le métier, dehors.** Les lanternes rouges et le noren des restaurants de nouilles et de
  sushis, les seaux du fleuriste sur leur étagère, les cageots du primeur, la croix verte de la pharmacie,
  l'enseigne tournante du barbier, le chevalet à la craie du café et de la boulangerie, l'étal de glace de la
  poissonnerie, le comptoir dehors du bubble tea, les bacs de buis des boutiques de mode, le porte-parapluies
  et le congélateur du konbini, les caisses du réparateur, le chariot de livres.
- **Derrière la vitre, la boutique** (`pcvr/shaders/vitrine_v249.gdshader`). Elle n'existe pas en vrai : pour
  chaque point de la vitre, le regard entre dans la pièce et l'on peint ce qu'il touche (un mur, le sol, le
  plafond, un meuble : boîtes, cylindres, boules). Chaque œil la voit sous son angle : au casque, elle a sa
  profondeur. Les rayons du konbini et ses frigos lumineux, les hublots de la laverie où le linge tourne, le
  comptoir et les tabourets ronds du restaurant (la cuisine, la vapeur, les menus de bois, les lanternes), le
  mur d'écrans de la boutique d'électronique, les mannequins et les photos encadrées de la mode, le mur de
  verdure du fleuriste, les machines qui clignotent de la salle de jeux, le tapis roulant des sushis où passent
  les assiettes, les miroirs du coiffeur, la boule à facettes du karaoké…
- **Les heures.** Chaque métier a les siennes (le jour, jusque tard, toujours, la nuit, tôt le matin).
  Ouverte, la boutique brille le soir, son petit « OUVERT » allumé près de la porte, et elle éclaire le
  trottoir devant elle ; fermée, elle s'éteint, ou baisse son rideau de fer (des tags, parfois).

## Ce qui est respecté
- Les portes des tours (on y entre, `tours_v153`) : aucune boutique devant (111 tours vérifiées). Les
  immeubles faits à la main (Kumo, Vertex, Hikari, Orion) et la façade de l'Arcade du Dragon-Pixel gardent
  les leurs.
- Ce qui est déjà contre les murs (les distributeurs, les bornes) : pas de devanture à cet endroit.
- Les passants (`neo_ville_v95`) : rien n'est posé sur le trottoir à moins de 0,55 m de leurs chemins, ni à
  moins de 0,9 m de là où quelqu'un s'arrête ; devant chaque porte de boutique, la place est libre.
- On ne marche pas dans les devantures (une collision de 14 cm devant le mur du rez-de-chaussée) ; on longe
  les trottoirs entre ce que posent les boutiques et les réverbères.

## La fluidité
- 317 000 triangles en tout, en 96 maillages (trois par îlot : le relief qui fait ombre, les vitres et les
  enseignes, les flaques de lumière). Aucune lampe de plus : la lumière des boutiques est dans leurs matières.
- Chaque îlot a sa portée : au-delà d'environ 190 m, ses boutiques ne sont plus dessinées, et le shader des
  tours peint le pied des immeubles comme avant (au-delà de 150 m ; en deçà, un socle de pierre sombre, caché
  derrière les boutiques).
- Construites au chargement, en 1,1 s (notées par `lourd_v240` : « boutiques_v249 ») ; 35 Mo de mémoire (les
  maillages sont compressés, les tables qui servent à poser sont rendues ensuite).
- Ce sont des boîtes : rien à gagner à leur calculer des paliers de loin (`vu_v211`).
- Le coût des vitrines (le shader qui calcule les pièces) reste à mesurer au casque : une balade dans les
  Ruelles, le journal de `8_vr.bat` le dira.

## Les fichiers
- `pcvr/scripts/neo/boutiques_v249.gd` : les métiers, les quartiers, les façades, les boutiques.
- `pcvr/scripts/neo/boutiques_atlas_v249.gd` et `www/assets/textures/neo/boutiques_v249.png` : les 90
  enseignes et les 26 pictogrammes, dessinés par `pcvr/tools/neo_boutiques_v249.py` (CC0 ; polices Inter,
  Lora, DejaVu, libres : seule l'image est livrée).
- `pcvr/shaders/vitrine_v249.gdshader` (les pièces), `toile_v249` (les stores, le noren, l'enseigne du
  barbier), `lettres_v249` (les lettres peintes, dorées, les vinyles), `neon_v249`, `flaque_v249` (la lumière
  sur le trottoir).
- `pcvr/shaders/gratte_ciel_v94.gdshader` : `boutiques_pres` (le socle de près).
- `pcvr/scripts/neo_v94.gd` : la construction, la nuit et l'heure.
- `tests/series/49_boutiques.gd` ; `tests/outils/rendu_tours.sh DOSSIER facades | boutiques`.

Les enseignes sont en français, comme les autres enseignes de la ville (ce sont des images).
