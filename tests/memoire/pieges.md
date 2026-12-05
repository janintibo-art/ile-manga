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
