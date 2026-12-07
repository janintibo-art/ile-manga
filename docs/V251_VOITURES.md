# V251 — les voitures flottantes de Néopolis

Demande de l'auteur (6 décembre) : « des voitures futuristes qu'on puisse conduire sur les routes ». Ses choix :
flottantes, au ras du sol ; une vraie circulation (feux rouges, piétons, freiner devant le joueur). Pour la V251
(7 décembre) : des bornes en libre-service pour prendre une voiture ; un bout de rue piétonne autour de la
piste de danse de Kira.

## Les voitures (`pcvr/scripts/neo/voitures_v251.gd`)
Pas de roues : un coussin d'air les porte à 24 cm de la chaussée (quatre patins lumineux dessous, leur lueur
cyan sur le sol, le soir). Six modèles, faits par calcul : la citadine, la berline, la sportive (son
aileron), l'utilitaire (sa bande de livrée), le taxi (jaune, son damier, son lanternon) et la Néo-Auto
(blanche, sa bande cyan, son lanternon). La caisse est tirée le long de la voiture, tranche par tranche ; la
cabine vitrée est posée dessus (le pare-brise, les vitres, la lunette ; le pavillon et le montant de la
couleur de la caisse). Puis la bande noire du « visage » et la barre de phares, les feux arrière (plus vifs au
freinage), les plaques, la baguette noire sous les vitres, les rétroviseurs-caméras, le liseré lumineux du bas
de caisse. Le soir, la tache des phares sur la chaussée devant elles.

## La circulation (`pcvr/scripts/neo/circulation_v251.gd`)
- **Les rues.** Toutes les rues du quadrillage, à double sens, à droite (166 voies, 49 carrefours) ; une voie
  va de la ligne d'arrêt d'un carrefour (juste avant le passage piéton) à celle du suivant.
- **Les feux comptent.** Les voitures s'arrêtent au rouge — le même que celui qu'on voit : les lentilles des
  feux (`shaders/feux_v161`) suivent maintenant l'horloge tenue par la circulation (vert 12 s, orange 3 s,
  rouge 15 s ; quand une rue passe au vert, l'autre est au rouge). À l'orange, on ne passe que si l'on ne
  peut plus s'arrêter.
- **Conduire prudemment.** Elles gardent leurs distances (elles accélèrent, suivent, freinent en douceur),
  ralentissent pour tourner, tournent à droite, à gauche ou vont tout droit ; à gauche, elles laissent passer
  ceux d'en face ; elles n'entrent pas dans un carrefour si la rue d'en face est bouchée.
- **Les piétons d'abord.** Elles freinent devant un piéton qui traverse, devant le joueur (et, s'il reste
  planté sur la chaussée, elles klaxonnent : deux notes polies), devant la Néo-Auto qu'il conduit ou qu'il
  a laissée là.
- **Autour du joueur.** 40 voitures (26 au casque) dans les 115 m ; une qui s'éloigne trop s'efface, une autre
  apparaît plus loin, hors de la vue. Le souffle d'une voiture qui passe tout près.
- **Le Boulevard piéton.** Entre les carrefours z = 60 et z = 120, autour de la piste de Kira, le Boulevard
  des Néons est piéton : des pavés de granit en arcs, un liseré de diodes le soir, deux rangées de bornes ;
  les voitures tournent avant.
- **Le tour de ville.** L'escalier de la Station du Quai (monorail) mordait sur la chaussée et sur le chemin
  des passants : plus mince, il est adossé à la Tour Vertex.
- Les voitures volantes restent dans le ciel, sur leurs couloirs.

## Les Néo-Auto (`pcvr/scripts/neo/neo_auto_v251.gd`)
- **Cinq stations** : le Quai (près du ponton d'arrivée), la Place (des Hologrammes), les Ruelles, le Quai
  Sud, le Quai Est. Trois places marquées au sol, trois voitures, une borne (« E : la borne Néo-Auto » : ce
  qu'il reste de voitures). Chaque station a été posée là où ses places sont libres, où aucun passant ne
  passe, et où l'on rejoint la chaussée tout droit sans rien heurter.
- **Prendre, conduire.** « E : prendre la Néo-Auto » : on s'assoit à la place du conducteur. Au PC : Z, S, Q,
  D, Maj pour filer (sur le tour de ville), E pour descendre ; la caméra suit derrière. Au casque : on est
  assis dedans (les yeux à leur hauteur, comme dans le Bourlingueur d'Ysmara), stick gauche, gâchette droite
  pour filer, bouton A pour descendre. 68 km/h sur la chaussée (94 en filant), au pas sur les trottoirs et
  les places ; elle penche dans les virages, pique du nez au freinage ; son ronron monte avec la vitesse ; la
  nuit, ses phares éclairent la rue.
- **Elle ne fait de mal à personne.** Son champ de sécurité freine tout seul devant un piéton ; un mur, un
  pilier, une voiture l'arrêtent (un petit choc) ; elle ne quitte pas la dalle de la ville (pas sur l'eau).
- **On la laisse où l'on veut.** « E : descendre » : on sort à côté. Quand on s'en est éloigné (40 m, une
  demi-minute), elle rentre seule à sa station ; d'ici là, « E : reprendre la Néo-Auto ». Envoyé ailleurs
  au volant (téléportation, évanouissement), on la lâche là.
- C'est la ville qui l'offre : rien à payer.

## Les sons (`tests/outils/sons/glisseurs.py`)
Le souffle d'une voiture qui passe (effet Doppler), le ronron du coussin d'air (une boucle), le klaxon, la
portière (un souffle pneumatique, un clac doux). Calculés, comme les autres (V241).

## La fluidité
- Toutes les voitures de la circulation sont dessinées en cinq fois (un MultiMesh par modèle) ; les faire
  avancer coûte moins d'1 ms par image (mesuré : 0,9 ms pour 39 voitures, à 72 images par seconde).
- Chacune a sa boîte de collision (on ne les traverse pas), sans physique (elles sont posées).
- Pas de lampe pour elles : leurs lumières sont dans leurs matières ; seule la Néo-Auto qu'on conduit a ses
  phares, la nuit.

## Les fichiers
- `pcvr/scripts/neo/voitures_v251.gd`, `circulation_v251.gd`, `neo_auto_v251.gd` ; `pcvr/shaders/phares_v251`,
  `coussin_v251`, `faisceau_v251` ; `shaders/feux_v161` (l'horloge) ; `shaders/neo_sol_v94` (le Boulevard
  piéton) ; `neo_kit_v94.gd` (feux_horloge, feu) ; `neo_v94.gd` (la construction ; l'escalier de la Station
  du Quai) ; `main.gd` (au volant, E, téléporté) ; `sfx_v50.gd` (un son neuf lu directement s'il n'est pas
  importé).
- `tests/series/49_circulation.gd` ; `tests/outils/rendu_voitures.sh DOSSIER` (les modèles au studio) ;
  `tests/outils/rendu_tours.sh DOSSIER circulation[:nuit]` (des rues, la station, au volant).
