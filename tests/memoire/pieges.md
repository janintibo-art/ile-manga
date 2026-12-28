# Les pièges déjà rencontrés

Chaque ligne a coûté du temps une fois. La relire avant de toucher au même endroit.

## Le moteur
- **Lire le serveur de rendu depuis le jeu fait attendre le jeu** quand le rendu a son propre fil
  (`--render-thread separate`) : `MultiMeshInstance3D.get_aabb`, `get_instance_transform`,
  `multimesh.buffer`, `surface_get_arrays`, `mesh_get_surface`, les listes de paramètres de shader.
  - V228 : une lecture par instance = 8 384 attentes, cinq minutes de chargement. Remède : lire
    `mm.buffer` une seule fois.
  - V215 : `get_aabb` sur les nappes à chaque image = 100 000 attentes, 10 i/s en marchant. Remède :
    garder les boîtes en mémoire (V230), puis deux premières lectures par image au plus (V234).
- `not RenderingServer.is_on_render_thread()`, appelé depuis le jeu, sert à savoir si le rendu a son
  propre fil. Un audit extérieur conteste ce test : à confirmer avec la valeur que la sonde écrit
  dans le journal du casque.
- **Changer le lissage ou la carte des ombres en cours de partie dans le casque** : écran noir trente
  secondes plus tard. Remède : au lancement seulement.
- Un `print` qui convertit sans précaution un réglage du projet (`int(...get_setting_with_override)`)
  a fait échouer toute l'initialisation du casque (blocage à 60 i/s). Remède : toujours des
  affichages qui supportent une valeur vide.
- `SurfaceTool.generate_normals()` lisse les faces qui partagent un point : pour des facettes
  franches (cristaux, glace), `st.set_smooth_group(-1)` avant d'ajouter les points.
- Un fond de panneau transparent peut se dessiner par-dessus les textes placés loin de son centre
  (titre et aide ternis). Remède : fond plein, et `render_priority = -1` sur la barre de sélection.
- `surface_get_lod_count` n'existe pas : `RenderingServer.mesh_get_surface(...)["lods"]`.
- L'occlusion de Godot rapporte moins en Forward+ (il y a déjà une passe de profondeur) et en plein
  air ; son effet en réalité virtuelle n'est pas documenté.

## Le jeu
- `reveiller_terre` s'arrêtait sur un objet déjà libéré : vérifier `is_instance_valid` sur chaque
  entrée d'une liste gardée longtemps.
- Le menu des Paramètres avait 14 lignes pour 13 places dans le casque : « Retour » invisible. Les
  lignes se resserrent au-delà de 13 (V230) et les Paramètres sont rangés par rubrique (V235).
- Le dialogue demande « Continuer » avant les réponses dès que le texte dépasse 24 lettres : pour
  un menu (mode testeur), passer `direct = true` à `ask_v69` / `show_line`.
- Un panneau posé « devant le regard » à chaque page dérive du côté où l'on regarde pour viser : le
  poser une fois, et ne le reposer que s'il est dans le dos ou trop loin.
- Le rover : garder le cap de la vue à part du cap de la voiture, sinon on tourne sur son siège.
- En quittant Ysmara par le mode testeur, il faut rendormir Ysmara et réveiller la Terre
  (`planete.envoye_v229`), sinon les deux planètes se mélangent.
- Les teintes d'Astralys : une texture claire (moyenne vers 200 sur 255) avec une teinte blanche,
  un vernis et une lueur donne un blanc brûlé en plein soleil. Teinter à 0,55-0,7 (V235).

## Un peuple nouveau (V236)
- Emprunter un corps (clé « corps ») garde son apparence d'origine : pour un crâne nu il faut
  `cheveux_style` vide **et** `crane` à 0 (sinon un duvet peint reste), `cheveux` à la couleur de la
  peau ; les chapeaux sont des pièces de tenue `ch_…` à lister dans `sans`.
- Recolorer une tenue avec `habits` peint toutes les pièces de la même couleur : donner plutôt une
  `tenue` complète (liste de `{v, c, tissu}`) dans `look64`.
- `_attach(os, …, raw = true)` : la position est en mètres dans les axes du modèle, à partir de l'os.
  L'os « LeftShoulder » est près du cou ; pour la bosse de l'épaule, s'accrocher à « LeftArm ».
- Des détails collés au visage par ses repères (traits sous les yeux) tombent à côté sur certaines
  têtes : éviter, ou vérifier les quinze visages un par un.
- `brins.villes()` et son shader ont un nombre fixe de zones sans herbes (cinq depuis la V236) : une
  ville de plus demande de monter ce nombre aux deux endroits, et dans
  `tests/series/95_ysmara_details.gd` (nombre de villes et nombre d'étapes de construction).
- La lueur de nuit d'une ville (Fanal, cristaux) : une émission de jour multipliée par 1,6 la nuit
  brûle au blanc pur. Partir d'une émission basse (0,45 à 0,7) et vérifier un rendu de nuit.
- `_proche(p)` d'une ville renvoie le point lui-même s'il vient d'être créé : pour relier un nouveau
  point, nommer son voisin.
- Les intérieurs : le métier d'une boutique doit exister dans `boutiques_v170.gd` (« cafe », pas
  « taverne »). `tests/series/95_ysmara_dedans.gd` compte les maisons et boutiques d'Ysmara : à mettre à
  jour à chaque ville.
- Les textes : chaque réplique nouvelle doit entrer dans `en.json` et `es.json`. Méthode : extraire les
  chaînes françaises du script, écrire deux listes alignées, vérifier le même nombre et les mêmes
  variables `{…}`, puis fusionner.
- Un rendu d'atelier de la planète entière (toutes les villes) dépasse dix minutes pour sept vues : le
  lancer en arrière-plan avec `DELAI=1500`.

## La Guilde et la cordée (V237)
- `bool(n.get("x"))` plante quand la propriété n'existe pas (`get` rend `null`, et `bool(null)` n'existe
  pas) : écrire `n.get("x") == true`. Les araignées de cristal n'ont pas de `asleep`.
- `planete.hauteur()` rend 0 tant qu'Ysmara n'est pas finie (`construite`) : pendant la construction d'une
  ville, prendre `ville.sol.hauteur()`.
- Évanoui sur Ysmara, `monstres_v36.respawn_player` allait chercher le point de départ le plus proche… chez
  nous. Toute planète ou zone à monstres doit avoir sa branche (V237 : `planete.point_de_reveil()`).
- Un compagnon pris sur un habitant : enlever l'objet tenu de sa fiche (`demon.objet`), sinon il tient deux
  armes. Une copie de la matière des cristaux pour les armes (en bouquet, elles brûlaient au blanc).
- Les textes composés : un texte à trous (`%s`, `%d`) se traduit par un « motif » (`{}`, `{n}`) ; une
  phrase recollée morceau par morceau ne se traduit pas, sauf si les morceaux sont séparés par deux espaces
  (`langue_v104._decoupe`). Outils : `tests/outils/textes_neufs.py` puis `textes_fusion.py`.

## Le premier donjon d'Ysmara (V238)
- **Un nœud de notre monde endormi endort ses enfants** : `planete.endormir_terre` cachait et figeait
  `Monstres_v36`, donc tous les monstres de `spawn_extra`, même ceux d'Ysmara (le nid de la V237 était
  invisible et immobile ; la cordée frappait des monstres cachés, et la série passait quand même). Le
  gestionnaire est maintenant dans `EVEILLES`, ses monstres de chez nous s'endorment un par un. Une série
  doit vérifier qu'un monstre **bouge** et que `monstres_v36.active` est vrai, pas seulement qu'on le touche.
- Hors de `donjon_v35.inside`, un monstre ne bouge que si un gestionnaire dit l'endroit dangereux
  (`hostile_zone`, une branche par île dans `monstres_v36._process`).
- Un donjon sur Ysmara : `planete` doit le traiter comme une maison (pas de chute dans le vide sous y = −60,
  pas de ciel, ses deux soleils éteints), la sauvegarde doit le savoir (`main.gd`, save_pos), et
  `monstres_v36.respawn_player` aussi.
- Des cristaux trop lumineux (une lueur au-dessus de 0,5) ne montrent plus leurs facettes : une silhouette
  plate. Lueur 0,2, et laisser les lampes les éclairer.
- Les chauves-souris d'une salle peuvent mourir avant qu'on les compte (Fulgurite) : compter celles qui
  sont nées (`_room_monsters`), pas celles qui vivent.

## Les tests et l'atelier
- Un rendu d'atelier passe par OpenGL sous écran virtuel : ce n'est pas l'image du jeu (Forward+).
  Le dire à chaque aperçu.
- Le jeu entier ne tient pas en mémoire ici avec un écran : pour voir le vrai jeu, passer par les
  photos sur le PC de l'auteur.
- `tests/outils/analyser.sh` ne sait analyser que les scripts sous `pcvr/`.
- Une série qui lit le jeu une image trop tôt échoue au hasard : attendre `_images(3)` après un saut.
- Un calcul trop fin par point (25 sondages par sommet pour le relief) : sonder une grille une fois
  par dalle, ligne par ligne.

- (V240) Ce qui ne tourne que dans `hero_v28.physics()` ne tourne pas dans le casque : le casque passe par
  `hero_v28.vr_tick()` (appelé par `progression_v63.vr_tick`). La recharge du souffle n'y était pas : une fois
  à bout, on ne courait plus jamais. Chercher l'équivalent casque de chaque chose du héros.
- (V240) Le joueur de 35_vr est posé au-dessus de la mer : `is_on_floor()` y est faux. Pour un essai « au sol »,
  glisser une dalle (StaticBody3D) sous ses pieds le temps de l'essai.
- (V240) La copie de test (`/root/t38`) n'a que `pcvr` et `www` : un essai qui lit `tests/…` (la sonde) la
  cherche dans le dépôt.
- (V240) `_note` prend (condition, texte) : un mauvais appel fait une erreur d'analyse de main.gd et Godot
  reste bloqué jusqu'à la garde : l'arrêter par son numéro.
- (V240) 50_faune_iles « loin de tout » attendait 0,3 s : sous charge, une image dure plus et la faune n'était pas repassée. Attendre la condition (au plus 3 s), pas un temps fixe.
- (V241) De nouveaux fichiers (sons, images) ne sont pas connus de la copie de test tant qu'ils ne sont pas importés : `cd /root/t38 && flock /tmp/godot77.lock ~/gd/godot --headless --path pcvr --import` (30 s). Dans le jeu livré, la construction sur GitHub les importe.
- (V241, coûteux) Avant de refaire un son : lire `www/assets/sons/CREDITS.txt` et le script d'origine
  (`pcvr/tools/generate_*.py`). Beaucoup de bruitages (pas, coups, portes, coffres, objets ramassés, des chats et des
  chiens) sont de vrais enregistrements CC0 ; un spectre « qui sonne » (une pierre, une plaque) n'est pas forcément
  synthétique. J'avais remplacé 33 familles enregistrées par du calcul : rendues.
- (V242) `queue_free()` puis `add_child()` d'un nœud du même nom dans la même image : le nouveau est renommé
  (« @Node3D@… »), et un `get_node("Nom")` suivant ne le trouve plus. C'est ce qui empilait les armes dans la main
  du casque. Retirer l'ancien (`remove_child`) avant de le libérer, ou marquer les nœuds (`set_meta`).
- (V242) Plusieurs enfants ajoutés sous le même nom : Godot renomme tous sauf le premier ; un test qui compte
  par `name.begins_with(...)` en voit un. Donner des noms distincts (`"Nom_%d" % get_child_count()`).
- (V242) Une plainte « je n'ai pas pu faire X » au casque : suivre les positions de la sonde (`pos (…)` des
  lignes ECOUTE) pour voir où le joueur était et ce qu'il avait ; à Pile-ou-Face, il n'avait pas de parachute.
- (V243) Un habitant « debout » se tient sur le point du graphe de son lieu, pas sur `spot.pos` (qui ne sert
  qu'aux poses assises et à l'orientation). Chaque lieu doit avoir son propre point, relié à l'allée.
- (V243) Une fiche d'habitant sans clé « azur » reçoit les accessoires de Barnabé (son perroquet sur l'épaule) :
  mettre au moins `"azur": {}`.
- (V244) Un SkeletonModifier3D (Epaules64) pose ses rotations pendant l'image : `get_bone_pose_rotation`
  et `get_bone_global_pose` relus ensuite donnent la pose d'avant le modificateur. Dans un essai, appeler
  `_process_modification_with_delta(0.0)` à la main juste après avoir posé les os.
- (V244) Les maillages de corps_v64 sont liés aux os mi-bras (LeftArmDemi64, RightArmDemi64) : un maillage
  posé sur un autre squelette (cache de monstre_v121) demande `Corps.ajouter_demi(skel)` d'abord.

- V246 : une partie à un stand passe par `foraine_v209.riding()` / `ride_prompt()` / `ride_interact()` (E et la gâchette avant les habitants, sans toucher main) ; tout ce qui teste « riding » (compagnons, déblocage) croit qu'on est sur un manège pendant la partie : voulu.
- V246 : en essai, `_images(1)` peut durer bien moins d'1/60 s (on tourne vite) : pour attendre un vol de 0,34 s, `_att(0.05)` en boucle, pas un nombre d'images.
- V246 : un motif de `match` ne peut pas s'étendre sur deux lignes (« Expected expression for match pattern »).
- V247 : un objet « sous la mer » n'est pas forcément dans l'eau (l'Atlantide sous son dôme, à -30 m) : demander à `mer_v55.is_sea(p)`, pas à la hauteur.
- V247 : `String.capitalize()` met une majuscule à CHAQUE mot (« La Noix De Coco ») : écrire les phrases sans avoir à mettre la majuscule au nom.
- V247 : les messages avec le nom d'un objet (%s) : pas de pronom (« le poser ») : l'objet peut être féminin.
- V247 : dans `maisons_pieces_v81`, garder l'ordre des tirages au hasard quand on entoure une géométrie de `prise(...)` (sinon toutes les maisons changent) : tirer dans des variables, dans l'ordre d'avant.
- V247 : l'habitant d'à côté passait avant l'objet (la vaisselle d'une table entourée de gens n'était jamais prenable) : `prises_v247.avant_habitant()` dans main, et la note « distance + 1,2 × écart au regard ».
- V248 (coûteux à trouver) : un objet créé puis placé seulement « quand le joueur est près » (`if near: … global_position = …`) reste au point zéro du monde jusqu'à la première visite : sous le sol du village de départ, visible, dessiné. Toujours placer l'objet à sa création (ou faire le premier placement où que soit le joueur). La série `31_regles` le voit (« resté au point zéro »).
- V248 : `get_aabb()` d'un jeu de particules (CPUParticles3D, GPUParticles3D) rend une boîte vide : la règle de la portée ne les voyait pas. Leur étendue s'estime (`portee_v192.etendue_grains`) ; pour celles de la carte graphique, `visibility_aabb`.
- V248 : la boîte d'un maillage porté par un squelette (corps_v64) est prise au repos, dans le repère des os : deux centimètres pour un géant de 15 m. Sa vraie taille : `portee_v192.taille_squelette(sk)`.
- V248 : la portée de vue (`visibility_range_end`) se compte depuis le MILIEU de la boîte de l'objet. Un lot de petites choses étalé sur toute une ville (commit avec vis_end) disparaît quand on est loin du milieu, même le nez dessus : portée = demi-largeur du lot + la distance voulue.
- V248 : dans `maisons_pieces_v81`, `movable(fn)` met la géométrie dans un nœud qui bouge ; `prise()` appelée dedans la sortait dans un autre nœud (la pile de livres de la pièce en apesanteur restait par terre). `prise()` ne fait rien de spécial dans un meuble mobile (`_dans_mobile`). Ne pas comparer `kit.root` et `root` pour le savoir : ça ne marche pas.
- V248 : une boucle « tant qu'on n'en a pas trouvé N, essayer au hasard » qui reste sur le même essai impossible ne trouve rien du tout (les cinq fleurs de braise : la première pente était trop raide, aucune fleur posée, quête infaisable). Toujours élargir la recherche, et vérifier le compte (la série `40_tresors` vérifie que chaque endroit nommé par une quête existe).
- V248 : `digging_v33.ground_at` n'accepte que les sols nommés dans `SOLS` : une quête qui fait creuser sur une nouvelle île doit y ajouter son sol (la Râpe d'Or d'Al Dente était introuvable).
- V248 : un outil lancé avec un `timeout` trop court en tâche de fond est tué en route : vérifier ensuite qu'aucun Godot ne reste (`pgrep -af gd/godot`). Les audits prennent 7 à 8 minutes : timeout 2700000.
- V248 : dans un essai de maison, « le point d'interaction dont l'invite commence par… » : il peut y en avoir deux (un coffre dans la pièce, un autre dans la cave) ; prendre le plus proche du héros.
- V248 (les lampes) : ne pas juger où est une lampe à sa création seulement. Les bouquets du feu d'artifice de Larsen attendent au point zéro du monde (sous le sol du village), les souvenirs du château sont créés puis posés sur leur meuble : le critère « à plus de deux mètres sous le sol d'une île » ne rangeait parmi les lampes enfermées QUE des lampes de ce genre (mesuré : 10 sur 10), et leur donnait un fondu que l'auteur n'avait pas choisi. `portee_v192.lampe_enfermee` ne regarde que la profondeur (plus bas que -12 m, comme `cache_v215`), et chaque lampe est revue 3 s, 15 s et 60 s après son arrivée (elle change de cas si on l'a posée ailleurs). Les comptes écrits par le jeu pendant un essai comprennent les lampes de l'essai : pour un compte du monde, prendre celui de l'outil (`audit_regles.py`).
- V248 (important) : une série « seule ok, en groupe non » n'est pas forcément un caprice. Trois cas vrais dans la même base : `31_regles` (les ficelles des cerfs-volants de la Cité des Nuées, tracées par une série d'avant, sans portée : `portee_v192` ne revoyait un objet sans forme que pendant sa première minute), `31_relief_cache` (le donjon maya, bâti par une série d'avant, sous un relief qui cache plein : `occlusion_v232` ne trouait que pour ce qui existait à sa construction), `36_parachute` (depuis la V240 : `35_vr` laisse le corps du casque « au sol », `is_on_floor()` ne change qu'à un `move_and_slide()`, et le saut ne partait pas — là, c'était l'essai). Toujours lire l'échec du groupe.
- V249 : les boutiques de Néopolis ajoutent environ 35 Mo au jeu des essais (mesuré dans `stats["mo"]` de `neo/boutiques_v249.gd`, maillages compressés, tables de pose rendues après la construction). Le jeu des essais frôle les 6 Go en groupe : une série lourde qui « ne se termine pas » en groupe (72_tours l'a fait une fois) : `dmesg | tail` d'abord.
- V249 (shaders) : Godot lit le code des shaders même sans carte graphique : une erreur de langage (« SHADER ERROR: Redefinition of 'c' ») apparaît dans le journal d'une série qui charge le shader. Chercher « SHADER ERROR » dans les journaux après avoir touché un shader.
- V249 : un PackedVector3Array pris dans un Array puis complété n'est pas recopié à chaque ajout (mesuré : pas de différence de temps avec des Array ordinaires) ; ce qui coûtait, c'était une recherche dans tous les immeubles pour chaque pas (`_devant`) : une grille.
- V248 : « la série ne s'est pas terminée » en groupe et rien dans le journal : regarder `dmesg | tail` — le système a pu arrêter le jeu faute de mémoire (« Memory cgroup out of memory: Killed process … godot », vers 6 Go). En groupe, le jeu porte tout ce que les séries d'avant ont bâti (4,8 Go avant `41_chemins`) : une série ne garde pas de gros objets à elle jusqu'à la fin (`41_chemins` rend les triangles de chaque détour).
- V248 : dans un essai, un corps qu'on téléporte garde son `is_on_floor()` d'avant : faire `move_and_slide()` une fois (ou ne pas s'y fier).
- V248 : `occlusion_v232` : le cache est posé une fois, puis seulement rétréci (`_trouer` : un carré retiré est réduit à un point, les rangs des autres ne bougent pas ; `set_arrays` une demi-seconde après le dernier trou). Lire ses carrés : sauter ceux dont les quatre coins sont au même point. `a_jour()` dit si tout ce qui est arrivé a été regardé.
- V248 : avant de lancer `lancer.py`, vérifier qu'aucun autre ne tourne (`pgrep -af tests/lancer.py`) : après un groupe, le lanceur relance SEULES les séries qui ont échoué, et la tâche de fond n'est pas finie tant qu'il n'a pas écrit son BILAN. Deux lanceurs se marchent dessus (chacun écrit `main.gd` dans la copie de test avant d'attendre le verrou de Godot) : le second démarre un jeu sans série, qui reste au menu jusqu'à la fin du délai.
- V250 : une pièce bâtie « sur place » (derrière une vitrine, au rez-de-chaussée d'un immeuble) a son sol au niveau du sol de l'île : le sol de l'île transperce (le carrelage marbré du dehors dans la boutique). L'origine de la pièce est remontée de 3 cm.
- V250 (studio) : `maisons_v81._process` défait la pièce dès que le joueur est loin d'elle : dans `rendu_tours.gd`, placer la caméra dedans juste après `_build()` (sinon `M.R` devient nul à l'image suivante).
- V250 (textes) : un texte composé (« E : entrer " + Textes.chez(nom) ») n'est pas vu par `textes_neufs.py` : ajouter chaque composition comme texte exact (les 90 enseignes de Néopolis). Les enseignes elles-mêmes restent en français (ce sont des images), les noms des vendeurs sont traduits (« Monsieur Tanaka » → « Mr Tanaka »).
- V250 : un menu qui vend un objet inconnu d'`inventory_v28.ITEMS` (« pansement ») ne plante pas : la ligne est muette. La série `49_boutiques_dedans` vérifie que tout ce qui se vend et s'achète existe.
- V250 (poissons) : un étal en pente (`Basis(Vector3.RIGHT, 0.22)` dans le repère de la pièce) descend vers +Z de la pièce, c'est-à-dire vers la vitrine (le repère des boutiques retourne z) ; la hauteur des choses posées dessus se calcule avec le même signe que la pente (0,939 + 0,218 × (z − milieu)), sinon elles flottent devant et s'enfoncent derrière.
- V250 (ombres) : une pièce bâtie sous le vrai soleil (pas loin sous la mer) : ses murs n'ont qu'une face, tournée vers la pièce ; Godot ne fait ombre qu'avec les faces dessinées (`SHADOW_CASTING_SETTING_ON`), le soleil qui arrive de derrière l'immeuble traverse donc les murs et le plafond et allume ce qui regarde vers le fond (le mur au-dessus de la vitrine, blanc, de jour comme « de nuit » à 21 h 30). Les maillages de la pièce passent en `SHADOW_CASTING_SETTING_DOUBLE_SIDED` (`maisons_v81._build`, si `sur_place`). Il restait un filet de lumière le long des arêtes du plafond (le décalage des ombres) : `boutiques_meubles_v250.coque` ajoute autour de la boutique une dalle, un fond et des côtés épais, invisibles, qui ne font qu'ombre (`SHADOWS_ONLY`), le devant ouvert. Vérifié au studio : le mur au-dessus de la vitrine de la mode, du konbini, redevenu normal.
- V250 (base, premier morceau) : `31_regles` « seule ok, en groupe non » : les donjons de Montjoie (`mille_marches_v71`) et du Boucan (`usine_grise_v75`) sont bâtis quand une série d'avant passe près d'eux (`ensure_dungeon_at`), après le second recensement de l'allègement : leurs gros maillages n'avaient pas de paliers de loin. Leurs salles ne sont dessinées que quand on y est : `enigmes_v69._hide_all` les marque « vu, rien à gagner » (`vu_v211`) à la construction, pour tous les donjons qui en héritent.
- V251 : une série est collée à la fin de main.gd : on y écrit `place_player_v35(…)`, pas `main.place_player_v35(…)` (« Identifier main not declared ») ; une erreur de langage dans une série fait attendre le jeu jusqu'à la fin du délai (25 min) : couper le Godot par son numéro (`pgrep -af "gd/godot --headless"`, puis `kill PID`).
- V251 (essais, sans carte graphique) : `MultiMesh.get_instance_transform()` et `get_aabb()` rendent zéro en mode sans écran ; on ne peut pas y relire ce qu'on a posé. Vérifier par le calcul (circulation_v251.xf_de) ou au studio (rendu_tours.sh).
- V251 (circulation) : comparer deux voitures (des Dictionary) avec `==` compare leur contenu, champ par champ ; pour « est-ce la même ? », `is_same(a, b)`.
- V251 : la Station du Quai (monorail) : son escalier de verre mordait sur la voie intérieure du tour de ville (il datait d'avant les voitures) ; `circulation_v251.voies_genees()` le voit : toute voie barrée par une collision est notée (la série `49_circulation` exige zéro).
- V251 (rendu_tours) : une caméra posée DANS une tour (une vue « d'en haut » au-dessus d'un îlot) est ramenée dans la rue par tours_v153 (le filet « coincé dans une tour ») : la poser au-dessus d'un trottoir ou d'une rue.
- V251 (41_chemins) : un point du plan d'une ville pris dans une collision est poussé dehors au lancement (main._snap_spots_v77, d'1 m au moins) ; la table des détours (pnj/chemins_table_v184.gd) reconnaît le point à 1 m près : un décor neuf posé sur un trottoir (l'escalier de la Station du Quai) déplaçait st_456_-1753 et son détour n'était plus appliqué. Ne rien poser sur la ligne des passants (0,75 m du bord de la chaussée) ; pour voir où est un point : `neo_v94.ville.points`.
- V251 (58_corps, seule) : « les passants assis sur les bancs… le bassin 0,54 m au-dessus de l'assise » : un passant du Dôme d'Azur qui se lève ou s'assoit au moment de la mesure ; relancée seule, elle passe (rien à voir avec ce qu'on change).
- V252 (base, deuxième morceau) : `49_boutiques_dedans` « on entre vite (4032 ms au plus) » et `61_coups_spectacle` « elle se dessine, puis s'efface » ont manqué en groupe (la machine chargée), passent seules ; `49_circulation` « devant le joueur, la voiture s'arrête (à 10,1 m) » une fois aussi, en groupe. Lire le journal du groupe avant de chercher plus loin.
- V252 (Ysmara) : la banquise se relève en colline au sud-ouest de Pogo (jusqu'à 20 m, de x = -204 à -250 et z > 26, repère de la ville) : le quartier de la Glacière coupe ce coin (`glaciere.bord_sud`). Avant de bâtir sur Ysmara, lire la carte (`pcvr/data/planete_v222/hauteur.bin`, 1024², 4 m le point, float32 zlib).
- V252 (décor des villes) : `Decor._tige` fait 6 étages × n côtés (180 sommets pour un pic à cinq côtés) ; pour des pics et des glaçons par centaines, un simple cône (`glaciere._pic`, 15 sommets). Les tests de rendu dans `_initialize` (rendu_planete.gd) : les nœuds ne sont pas encore dans l'arbre (global_transform râle, sans conséquence).
- V253 (rendu_glaciere) : un donjon sur le socle `enigmes_v69` se bâtit avec des `global_transform` (lumières, portes, coffres) : dans un script d'atelier (SceneTree), le bâtir après les premières images (`_vues`), pas dans `_initialize` (les nœuds ne sont pas encore dans l'arbre : tout se pose à zéro). Le faux « main » doit avoir `game_started` (sinon `bool(null)` à chaque image dans `enigmes_v69._physics_process`).
- V253 (invites des donjons) : `donjon_v35._current` prend l'invite LA PLUS PROCHE dans son rayon. La cloche de la Glacière (tout remettre en place) était sur la case d'où l'on pousse une caisse : E sonnait la cloche au lieu de pousser. La cloche n'a plus qu'un rayon de 0,36 m, tout contre le mur. Une invite qui suit le joueur (« appeler les Grelottins ») gagne toujours : ne l'allumer que quand on est vraiment coincé.
- V253 (Sokoban) : le joueur saute et s'agrippe aux rebords (`hero_v28._try_mantle`) : une caisse d'1 m qu'on escalade ruine l'énigme. Sa collision monte à 3 m (invisible). Pour pousser en marchant, lire `get_slide_collision()` du corps du joueur (PC et casque : `move_and_slide` à chaque image, rien quand on ne bouge pas) ; la normale dit le sens ; exiger d'être bien en face (0,5 m).
- V253 (Ysmara) : `planete.en_gouffre(p)` veut dire maintenant « dans un donjon d'Ysmara » (le Palier, la Glacière : `donjon_de(p)`) ; `en_glaciere(p)` pour la Glacière seule. Le réveil, la sauvegarde, la lumière, la cordée passent par là.
- V253 (48_ombrelac, seule, avec le château v22) : « ils vont à pied jusqu'à la fontaine du cloître (6/8) » une fois : deux élèves restés « marche, reste 1 étape » tout près de la fontaine ; relancée seule, 8/8. Rien du château v22 n'y touche (la fontaine ne gagne qu'une invite : remplir le gobelet).
- V254 (Gros-Grelot) : un chef qui ne compte le temps avant sa prochaine attaque qu'en « chasse » ne saute jamais si le joueur reste collé à lui (il enchaîne les coups de ventre) : son compte à rebours court aussi pendant les coups et le souffle. Et un minuteur de réveil (`_reveil_t`) part de ZÉRO : parti à 3,5 avec un seuil à 3,5, il se réveillait dès l'entrée.
- V254 (Glacière) : bâtir les deux étages prend 60 à 400 ms (selon que les textures sont déjà chargées) : `glaciere_caves.enter` passe au noir AVANT `ensure_built` (au casque, une image figée d'un dixième de seconde se sent).
- V254 (base, deuxième morceau) : `49_boutiques_dedans` a manqué en groupe (« on entre vite ») puis, relancée seule, « leurs chemins ne traversent rien (1 point gêné) » : gêné par `Neo_circulation_v251/Voiture_corps_6`, une voiture qui passait sur le point d'un passant (au passage piéton). Relancée seule une deuxième fois : verte. Le hasard des voitures, rien de la V254.
- V255 (essais sans écran) : la carte graphique factice (`--headless`) ne retient pas les places d'un MultiMesh : `get_instance_transform` rend toujours l'identité. Pour vérifier qu'une aiguille est effacée, `decor` garde ce qu'il a donné (`a["cache"]`). Le rendu d'atelier (OpenGL) montre, lui, que ça marche.
- V255 (aiguilles) : les morceaux d'une aiguille brisée rejouent le dessin du massif (`decor._definir`, graine 2222) en tirant le hasard dans le même ordre ; si l'on touche au dessin de l'« aiguille », refaire `aiguilles_v255.dessins` (la série `95_ysmara_aiguilles` compare les deux boîtes).
- V257 (SurfaceTool) : « Condition "!first && !(format & ARRAY_FORMAT_NORMAL)" » : un outil partagé (`rover.gd` `boite`, `tube` ; `decor.gd` `_boule`) pose des normales, alors que les premiers sommets n'en avaient pas. Faire `st.set_normal(Vector3.UP)` juste après `begin` (comme `vertige.gd`).
- V257 (Godot) : les faces de devant tournent dans le sens des aiguilles d'une montre. Avec une matière qui cache l'envers (`CULL_BACK`), un maillage tourné à l'envers se voit de l'intérieur (on voit ce qui est derrière à travers le devant). Les matières de `decor._mat` montrent les deux faces : là, l'ordre ne change rien.
- V257 (le cercle de lumière) : pendant le fondu d'un saut, le joueur est déjà en bas alors que `sur_ile` dit encore « là-haut » : le rattrapage (« tombé de l'île ») le renvoyait en haut. Remettre `sur_ile` à faux avant le saut, et ne rien vérifier pendant (`_occupe`).
- V257 (base, quatrième morceau) : `95_ysmara` a manqué en groupe « notre monde s'éloigne », verte seule (Ysmara a deux étapes de plus à construire pendant le voyage). À surveiller. Les séries qui comptent les villes d'Ysmara (`95_ysmara_details` : les étapes ; `95_ysmara_dedans` : les maisons et les boutiques) changent à chaque nouvelle ville.
- V258 (atelier, `rendu_planete.gd`) : ce qu'on bâtit dans `_initialize()` d'un script SceneTree n'est pas encore « dans l'arbre » : `global_position` lu rend zéro (« !is_inside_tree »), `look_at` tourne depuis l'origine du monde (les miroirs de la salle des Anciens se voyaient de profil). Poser une orientation avec `basis = Basis.looking_at(dir, UP)` (le parent sans rotation) plutôt que `look_at`.
- V258 (brume coupée net) : les nuages de Haute-Gelée sont des panneaux qui se tournent vers la caméra, larges de 70 à 136 m : l'un traversait la salle des Anciens (creusée dans la roche) ; vu de dedans, une brume lavande coupée net au milieu de la salle. Un panneau qui se tourne balaie une boule : la garder loin de toute salle fermée (`ile_blobs._nuages`, série `95_ysmara_palais`).
- V258 (Blobs) : `blobs.tick` reçoit `planete._sur` (le dernier endroit sûr d'Ysmara, au sol) quand on est dans une maison ou un donjon : sans garde, l'île croyait qu'on était tombé et nous « repêchait » hors de la maison. Toute vérification de chute d'un chef de ville doit sauter `planete.dedans()` / `planete.en_gouffre()`.
- V258 (collisions) : des prismes (`ConvexPolygonShape3D`) posés bord à bord : un rayon pile dans le joint passait entre deux (le dôme « percé » à 220°). Les faire se chevaucher un peu (0,004 rad).
- V258 (dôme vu de dedans) : un petit dôme collé au grand perçait sa coque intérieure (une tache bleue sur le mur de la salle du trône) ; vérifier ce qui touche une coque qu'on peut voir des deux côtés.
- V258 (Ysmara, lumière) : dans une salle fermée sous le ciel d'Ysmara, cacher les soleils (`ciel.vespa/ilo.visible = false`) et baisser `ciel.env.ambient_light_energy` APRÈS `_ciel_tick` (`ciel.regler` les remet à chaque image) ; les caméras des miroirs prennent leur image avant (au palais, au soleil).
- V259 (Ysmara, construction) : pendant la construction, `planete.hauteur()` rend 0 (`construite` est encore faux) : les yeux de pierre se posaient à 0 m, sous le sol. Pendant `construire`, lire le relief avec `sol.hauteur` (`blobs._sol`).
- V259 (invites E) : deux interactions au même endroit : la plus proche gagne, à égalité la première. Quand une nouvelle remplace une ancienne (le miroir devient une porte), mettre dans le `when` de l'ancienne la condition contraire (`and not me.secret`), sinon l'ancienne invite reste.
- V259 (traductions) : un pluriel collé par un trou (« constellation%s », « sceau%s » avec « x ») ne se traduit pas en espagnol (constelaciones, sellos) : changer la phrase française (« Constellations dans ton carnet : %d sur %d ») plutôt que forcer. `textes_fusion.py` compare les trous triés : l'ordre peut changer, pas le nombre.
- V259 (traductions, motifs) : un trou de texte `{}` ne prenait pas de texte vide (`+?`) : « Tu prends %s. (Sceaux : %d sur 4%s)… » avec le troisième trou vide restait en français. `langue_v104._ajoute_motifs` accepte maintenant un trou vide (`*?`) ; deux trous collés (« {}{} ») : le premier prend le moins possible.
- V261 (Haute-Gelée, sol) : le sol de la grande île était un cylindre invisible un peu plus large que la balustrade : on pouvait marcher dans le vide au-delà. Pour une île au bord irrégulier, poser des secteurs prismatiques qui suivent le bord (`ile_blobs._sol_secteurs(centre, rayon_de, n, ep)`) ; les ponts ont leurs propres prismes sous le tablier.
- V261 (Haute-Gelée, maillages) : les clés des maillages de l'île sont « matière|quartier » (`cle.get_slice("|", 0)` donne la matière) : un maillage par quartier et par matière, chacun fait en une image, pour garder la construction par morceaux (< 60 ms).
- V261 (points de passage) : `_proche_*` ne trouve que les points déjà créés : dans un bâtiment, créer ses points (la Halle) avant ce qui s'y rattache (les étals), sinon le lien part vers le mauvais point ou vers rien.
- V261 (rendus) : pour les vues de la capitale, `rendu_planete.gd` pose chaque Blob neuf à sa place de 11 h (son emploi du temps), pour qu'on le voie là où il vit (à son étal, devant sa maison).
- V261 (Blobs, comptoirs) : un Blob d'1,1 m a le visage à 0,6 de sa hauteur (`face_height`, 0,66 m) : derrière un comptoir d'un mètre, on ne voyait que son chapeau. Les étals de la Halle ont un comptoir bas (0,78 m) et une estrade de 0,3 m pour le marchand ; son chemin passe par le bout de l'étal (sinon le rayon qui le pose au sol le fait passer par-dessus le comptoir).
- V261 (base, `95_ysmara`) : « notre monde s'éloigne » manquait même seule : le saut dure plus d'images quand Ysmara a plus à construire (200 images en V261), et la distance se prenait au sommet de la course, quand le vaisseau redescend déjà vers Ysmara. Elle se prend maintenant au saut. Suite de la note V257 ci-dessus.
- V262 (boucles de construction) : une boucle `while true` qui pose des bancs en arc doit s'arrêter sur l'angle et sur la profondeur, pas seulement sur la largeur : pour un petit rayon, la largeur n'est jamais atteinte, et l'île ne finissait jamais de se construire (le rendu s'est figé dans `_parterre` ; le jeu aurait gelé pendant le voyage vers Ysmara).
- V262 (rampes en spirale) : une terrasse au sommet ne doit pas couvrir l'anneau de la rampe (le dernier tour passe dessous : on s'y cognait la tête) ; la rampe arrive au niveau du haut de la tour et l'on entre par une ouverture du parapet. Pour un essai à pied, viser à chaque pas un point de la rampe un peu plus haut (la hauteur donne l'avancement) et finir par le bout de la rampe avant de tourner vers le milieu.
- V262 (rendus) : `HEURE_BLOBS=20.5` pose les habitants à leur place du soir (l'Opéra) ; un habitant « assis » est rehaussé de 0,44 m dans le rendu (en jeu, le rayon le pose sur le banc).
- V262 (lumières de monuments) : `_lumiere` des monuments (toujours allumées, effacées de 45 à 55 m) se place par `position` (le nœud des monuments est à l'origine) : `global_position` hors de l'arbre (le rendu, `_initialize`) ne marche pas.
- V262 (base) : « la capitale se construit par morceaux » (`95_ysmara_capitale`) a manqué deux fois de suite seule (159 ms, puis 117 ms, sur des morceaux qui font 35 ms d'habitude : toutes les villes étaient 1,3 fois plus lentes ce jour-là, la machine était chargée), puis est passée. Si ça recommence, regarder les autres temps de construction du journal avant de chercher un coupable.
- V262 (base, `95_ysmara`) : « notre monde s'éloigne » a encore manqué (seule) : mesurée au saut, la distance l'avait été trop tard (la machine était chargée, le saut avait duré plus longtemps : 13 572 m, puis 10 520 m). Elle se juge maintenant sur la course du vaisseau (`voyage.position_a` : le sommet plus loin que le saut) et sur la position réelle (loin du départ). Ne plus la mesurer entre deux instants du test.
- V263 (textes avec des nombres à virgule) : les traductions ne savent remplir que `%s` (un texte) et `%d` (un nombre) ; un `%.1f` ne se traduit jamais. Pour un temps « 14,2 s », écrire `%d,%d` avec `cour_v263.dixiemes(t)` (en anglais, le motif devient « {n}.{n} s »).
- V263 (arbres des maisons) : le pompon planté à côté de chaque maison de Haute-Gelée ne passait pas par `_libre` : il s'est retrouvé au milieu de l'allée du Jardin des Jeux. Il demande maintenant à la cour (`cour_v263.libre_ile`) ; le tirage au sort est fait avant, pour que les maisons et les arbres suivants ne bougent pas.
- V263 (séries) : `_note(cond, texte)` prend deux arguments ; pour imprimer dans une série jetable, `print("TMP ", …)`. Une erreur d'analyse fige Godot (tuer son PID).
- V263 (la relève) : elle se lit sur l'heure (`cour_v263.releve_t(h)` : 60 s par heure le jour), pas sur un minuteur : changer l'heure dans un essai la place tout de suite au bon endroit du trajet.
- V263 (annonces) : une annonce qui arrive d'elle-même (la fête à 22 h, la relève qui sort, la cérémonie) coupait le texte qu'on lisait : dans la base, celui de la grande lunette (`95_ysmara_monuments`, en groupe). Elles attendent maintenant que `main.message_clock_v28` soit retombé (plus rien à l'écran) ; et une partie chargée les remet à zéro (`blobs.load_data`), sinon une série d'avant dans le même groupe les avait « déjà dites ». Dans une série, attendre l'annonce (`_jusqua263`), ne pas la lire tout de suite.
- V264 (clés de maillage de l'île) : un module (port_v264, cour_v263…) qui passe une clé déjà complète (« toile|drapeaux_port ») à son propre `_tri` lui ajoutait son morceau une deuxième fois (« toile|drapeaux_port|port ») : le maillage ne s'appelait pas comme prévu, `get_node_or_null` ne le trouvait pas. `_tri` garde maintenant telle quelle une clé qui a déjà son « | ».
- V264 (porté en bulle) : pendant un voyage, `blobs.tick` s'arrête après la cour (sinon « un nuage t'a rattrapé » ramenait le joueur sur l'île dès qu'il passait 25 m sous elle) ; `sur_ile` passe à faux au départ ; la sauvegarde automatique attend l'arrivée (`autosave_clock` remis à zéro à chaque pas).
- V264 (traductions) : une phrase faite par concaténation (« … pour » + nom) ne se traduit pas ; l'écrire avec `%s` (motif « {} »). Avant d'inventer une traduction pour une invite courante (« E : lire le tableau des départs »), regarder si elle existe déjà dans `en.json` / `es.json`.
- V264 (Lunegarde, l'extension de l'auteur) : ses patchs (git format-patch, sur V261/V262) se posent avec `git am --3way` dans un dépôt de côté (`git worktree add`), puis le diff total s'applique d'un coup sur la copie de travail (`git apply --binary`) ; ses 470 textes ne sont pas dans les traductions (à faire à part).
- (V265) Les textures de Lunegarde (`www/assets/textures/ext_lunegarde/`) n'étaient pas importées dans la copie
  de test depuis la V264 : « Failed loading resource … ext_lunegarde/*.png » dans les journaux des séries
  d'Ysmara (sans échec). Importées (`stage_assets.py` puis `--import`). À refaire à chaque extension reçue.
- (V265) « Tout finir » du testeur passe par une sauvegarde et un rechargement (`_start_save_slot`) : c'est ce
  qui remet chaque île en place. Un état écrit à la main sans rechargement laisse les portes fermées.
  Le château d'Ombrelac a six fils de quêtes, chacun avec son état (`ombrelac.state` : « quetes »,
  « berceuse », « enigmes », « fondateurs », « creatures », « cours ») ; son `_sync` réécrit la mémoire des
  habitants à chaque chargement.
- (V267) Les portraits du catalogue (`photos_pc.gd`) : quand le joueur arrive, un habitant salue le bras levé et
  un géant s'agenouille devant lui (on ne photographie que son crâne) : figer « v28/idle » juste avant la
  photo. Un Givré a une tête énorme au-dessus de l'os « Head » (de plus loin) ; un Blob à grand chapeau est
  plus haut que large (toujours en entier, sinon le chapeau seul). Regarder chaque photo sur une planche
  avant de ranger. Après un redémarrage du serveur, la première copie des images dans la copie de test
  (`stage_assets.py`) peut se traîner plusieurs minutes : ce n'est pas bloqué.
- (V268) Le serveur de test peut repartir de zéro (le 13 décembre : plus de dépôt, plus de Godot). Le
  refaire : cloner `janintibo-art/ile-manga` dans `/root/ile-manga` ; Godot 4.7.2 officiel
  (`Godot_v4.7.2-stable_linux.x86_64`, sur github.com/godotengine/godot, version `4.7.2.stable.official`) dans
  `/root/gd/godot` ; la copie de travail `/root/t38` (une copie du dépôt, `python3 pcvr/stage_assets.py`, puis
  `godot --headless --path pcvr --import`). Un nouveau dossier de shaders ou de scripts se recopie dans la
  copie de travail la première fois (`analyser.sh` le fait pour les scripts qu'on lui donne).
- (V268, `planete_v268/kit.gd`) Un quad se donne dans le sens inverse des aiguilles d'une montre, vu de
  devant ; le kit retourne les indices pour Godot et calcule la normale (b−a)×(c−a). Donné dans l'autre sens,
  tout est noir (les normales vers l'intérieur) ou invisible. Deux planchers au même niveau qui se
  chevauchent scintillent : 4 mm d'écart de hauteur.
- (V268, Maréa) Maréa emprunte à notre monde l'océan, la nage et le bateau : `marea.montrer(false)` et
  `planete.reveiller_terre` doivent tout rendre (la couleur de la mer, `mer_v55.monde_v268`, `_env`, `_sun`,
  ses fonds endormis, `main.boat_v29`). Avant de charger une partie, `planete.avant_chargement_v268()` remet
  le bateau de chez nous à sa place (sinon la partie chargée écrirait dans celui de Maréa). `villages.bloque`
  ne regarde un village qu'à moins de `rayon + 30` de son milieu : rien de ce qui arrête le bateau ne doit
  être posé plus loin (les bateaux à l'ancre s'arrêtent à `rayon + 20`).
- (V268, séries) `Langue` n'est pas connu de `main.gd` : dans une série,
  `var lg = load("res://scripts/langue_v104.gd")` puis `lg.choisir(code, false)`, `lg.t(texte)`.
- (V268, rendus d'atelier) sans carte graphique, une image de 640×360 prend 45 s avec la mer animée : une mer
  de 2 400 m et 96 divisions suffit (6 000 m et 300 divisions : dix minutes pour quatre images) ; ne rendre
  que les vues utiles (`rendu_marea.sh DOSSIER mot,mot`). La nuit y est plus noire que dans le jeu et la mer
  n'a pas ses reflets : ne rien régler d'après ces images, seulement vérifier les formes.
- (V269, séries) `_att(t)` attend `t` secondes **de jeu** (un minuteur de l'arbre, qui suit
  `Engine.time_scale`) : à ×4, `_att(1.0)` dure un quart de seconde réelle mais une seconde de jeu. Compter
  le temps de jeu avec la même valeur qu'on donne à `_att` (pas « ×4 »).
- (V269, `routes.gd`) Un point de détour autour d'un village peut tomber dans le cercle d'un autre (l'Escale
  est tout entière dans celui de Grand-Ponton) : `chemin` le pousse hors de tous les cercles ; seuls les
  cercles qui contiennent le départ ou l'arrivée de la route sont laissés de côté.
- (V270, bancs) `bancs_v183.ajouter(xf, dessus, …)` : « dessus » est la hauteur de l'assise **dans le repère
  du banc** (0,45), pas dans le monde ; sinon les habitants s'assoient un mètre au-dessus du banc.
- (V270, `gens.gd`) Les lieux s'appellent « s_… » dans le plan de marche : un point ordinaire ne doit jamais
  commencer par « s_ » (l'allée du sud de Grand-Ponton : « sud_1… »), sinon il est pris pour un lieu et oublié.
- (V270, séries) Un rayon qui cherche un mur entre deux points du plan touche aussi les habitants debout à
  leur place (« Corps_collision », un StaticBody3D dans le groupe « pnj_v31 ») : les écarter. Et l'heure du
  jeu file à 30 s par heure la nuit : `temps_v56.frozen = true` pendant qu'on regarde une heure précise.
- (V271, maisons) Une maison bâtie loin sous la mer (maisons_v81.STAGE, y = -260) : `planete.envoye_v229`
  ne doit pas y voir un départ de Maréa (`at.y > -200`), et `marea.tick` ne doit ni suivre la mer, ni régler
  le ciel (son soleil et sa lune, des DirectionalLight3D à elle, éclaireraient la pièce) quand
  `planete.dedans()`.
- (V271, `stage_assets.py`) Un nouveau dossier de textures (`www/assets/textures/xxx`) n'arrive dans le jeu
  que s'il est dans la liste des dossiers copiés : sinon les tableaux sont blancs.
- (V271, habits des figurants) Une chemise écrue sur une peau gris perle, de loin, se voit à peine (on croit
  le torse nu) ; un haut et un bas de la même couleur font une combinaison : des couleurs franches, différentes.
- (V271, base, `95_ysmara`) « dans l'espace » manquait même seule (1 361 à 5 582 m au lieu de 7 000 après 6 s de
  jeu), en V270 comme en V271 : la montée prend plus d'images quand la machine est chargée. La série attend
  maintenant la condition (au plus 30 s de jeu). Pour comparer avec la version d'avant : `git worktree` à
  `origin/main` (faire `git fetch` AVANT : `origin/main` peut être en retard d'une version), y lancer
  `tests/lancer.py`, puis recopier dans `/root/t38` tout ce qui diffère du dépôt (le lanceur ne recopie que ce
  qui change par rapport à `origin/main`). Ne pas écrire `git show REF:f > /root/t38/f` pour un fichier absent
  de REF : la redirection vide le fichier de la copie (« Cannot find member »).
- (V272, cheveux) Des brins de 1 à 2 pixels découpés au seuil (alpha scissor) partent en lambeaux de loin : le mip
  moyenne les brins en un gris à moitié transparent, sous le seuil. Garder la couverture par niveau de mip
  (alpha × (1 + k × mip)), mais pas dès le premier niveau : de près, ça empâte les brins (essai 2 rejeté :
  cheveux en aplat). Juger les mèches sur les photos du PC, de près ET de loin : le rendu de studio ne montre pas
  l'anticrénelage par couverture (A2C).
- (V272, photos du PC) `vise_h` s'ajoute au point visé du portrait (déjà vers le bas du visage) : 0,22 vise
  au-dessus de la tête ; 0,05 avec `gros_plan` 0,5 cadre le visage.
- (V273, Maréa) Sans écran (les tests), un MultiMesh ne garde pas ses transformations : `get_instance_transform`
  rend l'identité. Lire ce qu'on y a mis ailleurs (les tampons de `fonds.decors`).
- (V273, Maréa) Une caméra d'atelier posée sous le plateau du récif voit tout « par en dessous » : le sol est
  coupé (faces arrière) et le décor semble flotter. Vérifier la hauteur du fond avant d'accuser le décor.
- (V273, Maréa) La mer de chez nous s'arrête à 40 m (`mer_v55`, `main._in_dungeon_v35` : sous terre) ; sur
  Maréa, `mer_v55.plancher()` descend à 140 m. Ne pas réécrire `-40.0` en dur dans un nouveau code de nage.
- (V274, pêche de Maréa) Une espèce de récif ou de lagune sans le drapeau `"chaud"` mord aussi au Nord
  (Froidécume, zone froide) : marquer `"chaud": true` les poissons des mers chaudes dans `peche_marea.ESPECES`.
- (V274, boutiques) Avec `"lots"`, le prix de `"vend"` est celui du lot entier (10 vers pour 8 pièces) ;
  le rachat (`"achete"`) reste à la pièce.
- (V274, pêche) L'appât s'use à la touche (`fishing_v32.appat = ""`), un leurre ne s'use pas mais se perd
  quand la ligne casse. Tester les deux cas si on touche à `_wait` (la touche) ou `_fight_tick` (la casse).
- (V274, tests) Une erreur d'analyse dans une série (deux `var` du même nom dans la même fonction, ex. `fr274`)
  ne fait pas échouer le groupe : Godot reste bloqué jusqu'à son délai (6800 s). Repasser la série SEULE après
  chaque retouche, et regarder `tests/sorties/_groupe_1.log` (« Parse Error ») si un groupe traîne.
- (V275) Sur un autre monde que le nôtre (Maréa, Ysmara), tout nœud 3D de `main` qui n'est pas dans
  `planete_v222/planete.gd` `EVEILLES` est ENDORMI (process désactivé). La pêche (`Peche_v32`) dormait sur Maréa :
  le flotteur restait en l'air, et la V274 ne l'a pas vu parce que son test appelait `_wait` à la main. Un système
  qui doit marcher ailleurs : l'ajouter à `EVEILLES`, et le tester par son `_process` (attendre l'état), pas à la main.
- (V275, tests) En série, `await _images(n)` passe très vite (le jeu sans écran tourne à des centaines d'images par
  seconde) : pour attendre un vol de flotteur ou un état, boucler avec `_att(0.1)`, pas avec `_images`.
- (V276) `hero_v28.attack()` ne savait que `weapon == "canne_peche"` : avec les cannes de la V274 en main, le clic au
  PC pêchait ET donnait un coup d'épée. Un nouvel objet tenu en main qui a son propre clic (canne, fusil harpon) :
  le faire ignorer par `attack()` (par sa sorte ou son genre), sinon il frappe aussi.
- (V276, tests) Au PC, un nageur posé en eau profonde remonte respirer tout seul : pour tester sous l'eau au large,
  tenir la touche de plongée (`_touche(KEY_CTRL, true)`, la relâcher après) et attendre que `mer_v55.under` vienne.
- (V277) Un texte composé (un modèle et des morceaux : le nom d'une épreuve, d'un poisson) ne se traduit pas
  tout seul à l'écran : traduire le modèle exact et chaque morceau, puis `Langue.marque()` (voir `_tf` dans
  `planete_v268/concours.gd`, comme `pnj_brain_v31._tf`). Un classement sur plusieurs lignes : `\n`, pas des espaces.
- (V277) Les noms des Ondins passent par la traduction comme le reste : « Mérou » devient « Grouper » et « Perle »
  « Pearl » en anglais. Décidé avec l'auteur (V278) : on TRADUIT les noms (Natte → Mat / Estera, Vieux Tortue → Old
  Turtle / Viejo Tortuga). Les prénoms d'un seul mot sans accent : `textes_neufs.py` les saute, les ajouter à la main.
- (V278) Peupler un village de Maréa : son plan de marche va dans `gens.gd` `PLANS[id]` (un village absent de
  PLANS n'est ni tracé ni peuplé) ; ses lieux se posent dans `villages.gd` APRÈS les tirages au sort du plan
  (`_rng`) : sinon les maisons et les bateaux de ce village, et de tous les suivants, changent de place. Une place
  assise sans banc (une natte, une caisse) : l'inscrire dans `bancs_v183` (`Bancs.ajouter`), sinon l'habitant
  s'assied dans le vide. Derrière un étal, le chemin du vendeur contourne la table par le côté (`lieux_par`).
  `96_marea_ondins` vérifie le plan de TOUS les villages peuplés (planchers, murs) : la lancer après chaque plan neuf.
- (V279) Dans un shader, jamais `sqrt()` ni `pow()` d'une valeur qui peut valoir 0 pile (COLOR, une donnée de
  sommet) : l'interpolation la rend parfois très légèrement négative, le résultat est NaN (un pixel noir) et le
  halo (glow, Forward+) l'étale en grande tache blanche. Toujours `sqrt(max(x, 0.0))`. Pour trouver ce genre de
  défaut au PC : la même vue avec et sans halo, sans brume, sans bancs (`photos_pc.gd`), puis agrandir.
- (V280) Un défaut de rendu du PC (Forward+) se reproduit ici : `apt-get install -y mesa-vulkan-drivers`
  (Vulkan logiciel), puis une petite scène SceneTree lancée avec `--rendering-method forward_plus
  --rendering-driver vulkan` sous xvfb (le jeu entier, lui, manque de mémoire). Le faire AVANT de corriger
  « à l'aveugle » : la V279 avait corrigé un suspect qui n'était pas le coupable.
- (V280) `61_coups_spectacle` échoue maintenant à chaque fois, seule aussi (« elle se dessine, puis s'efface » :
  l'entaille a déjà disparu après 4 images), Y COMPRIS avec le code de la V279 remis en place : ce n'est pas la
  V280, c'est la machine de test (le test dépend de la durée d'une image ; depuis l'installation du Vulkan
  logiciel ce jour-là ?). À revoir : attendre l'état avec `_att()` plutôt que `_images(4)`.
- (V282) Les messages de l'écran (`main._show_message_v28`) sont un CanvasLayer : **ils ne se voient pas dans le
  casque**. Pour la VR : des Label3D (les bulles de Mèche, la parole du robot) ou `combat_v28.float_text`
  devant les yeux (`histoire_v282._dire_vr`, comme `donjon_v35._say`).
- (V282) Une flamme en `blend_add` devient blanche, presque invisible, en plein jour sur le sable clair : Mèche
  a son propre shader en `blend_mix` (`meche_v282.gdshader`) ; ses yeux, opaques, se dessinent APRÈS la flamme
  (`render_priority` plus grand), sinon le feu les efface.
- (V282) Les flammes des flambeaux de la teuf sont des MeshInstance3D qui partagent `decor_v163.flamme_mat` : on
  les retrouve par leur matériau, pas par leur nom (Godot renomme les doubles). Les guirlandes : le MultiMesh
  « Ampoules_guinguette » et `ampoules_mat` (inscrit chez `temps_v56.register_glow` : il est remis à chaque
  allumage des lampes ; l'histoire le force à 0 deux fois par seconde pendant la panne).
- (V282) Pour un enchaînement daté (une scène), des méthodes et `Callable.bind` : une lambda de plusieurs lignes
  au milieu des arguments d'un appel (suivie d'autres arguments) est fragile à lire et à analyser.
- (V282) La musique de la teuf redémarrait toute seule (`not music.playing and d < 160` → `play()`) : pour la
  couper, `teuf_v57.silence_v282` (et `ralenti_v282` pour le disque qui freine : `pitch_scale`).
- (V282) Le robot de la poursuite ne s'arrête pas à chaque point si on le suit de près (moins de 13 m du point
  suivant quand il arrive) : c'est voulu ; la série compte seulement qu'on l'a rejoint plusieurs fois.
- (V283) Le vrai Port-Azur (l'île, la ville, le phare, ses lampes) se rend ici en Forward+ (Vulkan logiciel), avec
  un faux `main` et un faux `temps_v56` : `tests/outils/rendu_azur.sh`. Ça a montré trois vieux défauts que
  personne n'avait vus (les faisceaux du phare à l'envers, la porte et les fenêtres dans l'épaisseur du mur). La
  première image d'une vue coûte 20 s à 2 min (les shaders se compilent), les suivantes quelques secondes ;
  `RenderingServer.render_loop_enabled = false` pour simuler sans dessiner ; `--fixed-fps 10`.
- (V283) Un mur en cône (`kit.cyl`, rayon du bas plus grand) : un panneau vertical posé au rayon moyen disparaît
  dans le mur en bas. Prendre le rayon du mur à la hauteur du panneau, plus quelques centimètres.
- (V283) `kit.cyl` met une normale par facette : pour une tour qu'on voit de près, 40 à 48 côtés, pas 16 à 20.
- (V283) Toutes les lampes d'une ville partagent la matière « lampe » : pour en éteindre une seule, une coque
  sombre par-dessus le verre, et la lumière coupée deux fois par seconde (`temps_v56` la rallume au crépuscule).
- (V283) Un habitant de Port-Azur va à pied à son nouveau lieu quand l'heure saute (cent mètres : plus d'une
  minute). Dans une série : `npc._start_slot(npc._slot_now(), true)` le pose tout de suite.
- (V283) `smoothstep(a, b, x)` avec a > b n'est pas défini en GLSL : écrire `1.0 - smoothstep(b, a, x)`.
- (V283) Le menu F8 n'a que dix touches (1 à 0) : un onzième choix n'aurait pas la sienne ; ranger dans un
  sous-menu.
- (V283) `61_coups_spectacle`, relancée seule trois fois : un succès, deux échecs (« elle se dessine, puis s'efface »
  une fois, « un éclat et une vague au sol » avec elle ; l'autre fois un autre contrôle) sans que la V283 touche aux
  coups. Elle compte des images (`_images(4)`) : toujours à revoir avec `_att()`.
- (V284) Un objet du sac sans modèle (`make_model` ne trouve rien) ne donne aucune erreur : on ne voit que son éclat.
  Pareil pour un bruitage absent (`sfx_v50.play` se tait). La série `70_objets_modeles` les compte.
- (V284) `ENDORMIS_AUSSI` (planete.gd) : ce qui s'arrête avec notre monde s'arrête aussi pour Ysmara et Maréa.
- (V284) Dans une ville à deux hauteurs (Cliquetis : `T` la ville haute, `P` le port), `_spot` prend la haute :
  passer `PY - Y`. La série `58_lieux_sol` vérifie que chaque lieu des habitants a un sol.
- (V284) Un lieu d'un emploi du temps peut être une liste (au choix) : un outil qui fait `str(e[2])` les rate tous.
- (V284) La machine a 8 Go : le jeu en prend 4,7 au départ ; `audit_dehors` par lots de 25 habitants, pas plus, et
  rien de lourd à côté (sinon le noyau le tue, code 137).
- (V284) `--affiner` deux fois sur le même siège empile les corrections (chaque habitant a sa taille) : garder la
  première, puis vérifier avec `--lieux --noms`. Le château d'Ombrelac règle ses sièges lui-même.
- (V285) Un siège se règle par la hauteur de son dessus (`assises_dessus_v285.gd`), pas par un décalage de l'habitant :
  un décalage n'est juste que pour la taille de celui qu'on a mesuré.
