## V224 : Pogo-les-Glaces, la ville des Givrés — le peuple du héros — sur la banquise d'Ysmara. La ville est
## construite avec Ysmara (le Petit Soleil, la place, la Scène et sa fosse, le bar, le marché, neuf igloos et
## leurs portes, les trous de pêche, l'allée et la porte) sur la mer gelée ; ses neuf habitants ont le corps
## du héros (son maillage, sa texture) à leurs couleurs, un visage dessiné par la matière qui suit leur
## humeur, une coiffe ; ils vivent selon l'heure ; le soir, le concert (le groupe sur la Scène, la ville dans
## la fosse, la musique) ; la quête de Mémé Verglas (cinq étincelles à ramasser, la récompense, le Petit
## Soleil plus fort) ; la sauvegarde ; de retour chez nous, la ville dort.
const NOM := "95_ysmara_givres"


func _serie() -> void:
	var ys224: Node3D = planete_v222
	ys224.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	var gv224: Node3D = ys224.givres
	_ok(str(ys224.lieu) == "ysmara" and gv224 != null and gv224.ville != null and gv224.ville.construite, "sur Ysmara, Pogo-les-Glaces est construite")
	var v224: Node3D = gv224.ville
	var c224: Vector3 = v224.centre
	_ok(Vector2(c224.x - ys224.CENTRE.x, c224.z - ys224.CENTRE.z).distance_to(Vector2(-120, -820)) < 1.0 and ys224.sol.nom_region(c224.x, c224.z) == "glace", "sur la banquise, à 830 m au nord du cratère (région : %s)" % ys224.sol.nom_region(c224.x, c224.z))
	var hmin224: float = INF
	var hmax224: float = -INF
	for k224 in range(24):
		var a224: float = TAU * k224 / 24.0
		for r224 in [20.0, 50.0, 70.0, 100.0]:
			var h224: float = ys224.hauteur(c224.x + cos(a224) * r224, c224.z + sin(a224) * r224)
			hmin224 = minf(hmin224, h224)
			hmax224 = maxf(hmax224, h224)
	_ok(hmax224 - hmin224 < 0.6 and hmin224 > ys224.CENTRE.y + 0.8, "la mer gelée est plate sous la ville (de %.1f à %.1f m)" % [hmin224, hmax224])
	# (V252 : et les huit maisons du quartier de la Glacière, à l'ouest)
	_ok(v224.doors.size() == 17 and v224.maisons.size() == 17, "neuf igloos et huit maisons de briques, dix-sept portes (%d)" % v224.doors.size())
	for nom224 in ["petit_soleil", "scene", "bar", "bar_comptoir", "marche", "etal_1", "etal_3", "trou_1", "trou_2", "entree"]:
		_ok(v224.objets.has(nom224), "la ville a : %s" % nom224)
	var H224 = load("res://scripts/pnj/givres_habitants_v224.gd")
	var manque224: Array = []
	for s224 in H224.SPOTS + load("res://scripts/pnj/glaciere_habitants_v252.gd").SPOTS:
		if not v224.spots.has(s224):
			manque224.append(s224)
	_ok(manque224.is_empty(), "toutes les places que nomment les agendas existent (manque : %s)" % str(manque224))
	var inconnus224: Array = []
	for p224 in H224.all_profiles():
		for cr224 in (p224["agenda"] as Array):
			var lieux224: Array = cr224[2] if cr224[2] is Array else [cr224[2]]
			for l224 in lieux224:
				if str(l224) != "maison" and not v224.spots.has(str(l224)):
					inconnus224.append(str(l224))
		if not v224.doors.has(str(p224["maison"])):
			inconnus224.append(str(p224["maison"]))
		for sorte224 in ["aime", "deteste"]:
			for obj224 in (p224.get(sorte224, {}) as Dictionary):
				if not inventory_v28.ITEMS.has(obj224):
					inconnus224.append(str(obj224))
	_ok(inconnus224.is_empty(), "les agendas, les maisons et les goûts des fiches sont connus (inconnus : %s)" % str(inconnus224))
	var vus224: Dictionary = {"place_0": true}
	var pile224: Array = ["place_0"]
	while not pile224.is_empty():
		var n224: String = pile224.pop_back()
		for m224 in v224.graph.get(n224, []):
			if not vus224.has(m224):
				vus224[m224] = true
				pile224.append(m224)
	_ok(vus224.size() == v224.points.size(), "tous les chemins se rejoignent (%d points sur %d)" % [vus224.size(), v224.points.size()])

	# --- les habitants : le corps du héros, à leurs couleurs
	place_player_v35(v224.objets["entree"], Vector3.FORWARD)
	await _att(2.0)
	_ok(gv224.habitants.size() == 17 and gv224.en_attente() == 0 and ys224.nyctals.habitants.size() == 9, "dix-sept Givrés (%d : neuf, et huit au quartier de la Glacière), et les neuf Nyctals sont toujours là" % gv224.habitants.size())
	var hors224: int = 0
	var noms224: Array = []
	for hb224 in gv224.habitants:
		noms224.append(str(hb224.display_name))
		if hb224.get_parent() != gv224 or not (hb224 in npcs_v31):
			hors224 += 1
	_ok(hors224 == 0, "ils vivent sous le nœud d'Ysmara, et le jeu les connaît (%s)" % ", ".join(noms224))
	var meme224: Node3D = gv224.by_id["verglas"]
	var mi224: Array = meme224.model.find_children("*", "MeshInstance3D", true, false)
	var corps224: MeshInstance3D = null
	for m224b in mi224:
		if (m224b as MeshInstance3D).mesh is ArrayMesh and (m224b as MeshInstance3D).skin != null:
			corps224 = m224b
	_ok(corps224 != null and meme224.v64.is_empty(), "Mémé Verglas a le corps du héros (son maillage, sur son squelette)")
	if corps224 != null:
		var heros224: MeshInstance3D = null
		for m224c in pc_hero.find_children("*", "MeshInstance3D", true, false):
			if (m224c as MeshInstance3D).mesh != null and heros224 == null:
				heros224 = m224c
		var fmt224: int = corps224.mesh.surface_get_format(0)
		_ok(heros224 != null and corps224.mesh.surface_get_array_len(0) == heros224.mesh.surface_get_array_len(0) and (fmt224 & Mesh.ARRAY_FORMAT_CUSTOM0) != 0, "autant de sommets que le héros (%d), avec leur place au repos pour la matière" % corps224.mesh.surface_get_array_len(0))
		var mat224: ShaderMaterial = corps224.get_surface_override_material(0) as ShaderMaterial
		_ok(mat224 != null and mat224 == meme224.givre_mat and mat224.get_shader_parameter("tex") != null, "sa matière : celle des Givrés, avec la texture du héros")
		var hm224: Material = heros224.get_surface_override_material(0) if heros224.get_surface_override_material(0) != null else heros224.mesh.surface_get_material(0)
		_ok(hm224 is StandardMaterial3D and (hm224 as StandardMaterial3D).albedo_texture == mat224.get_shader_parameter("tex"), "la même texture que le héros")
		_ok(int(mat224.get_shader_parameter("yeux")) == 1 and float(mat224.get_shader_parameter("crete_force")) > 0.5, "les yeux malins du héros, la crête blanchie par l'âge")
	var autres224: Array = []
	for hb224d in gv224.habitants:
		if not hb224d.v64.is_empty() or hb224d.givre_mat == null:
			autres224.append(str(hb224d.display_name))
	_ok(autres224.is_empty(), "tous ont le corps du héros (aucun nom déjà pris par un habitant d'un autre monde : %s)" % str(autres224))
	var chauves224: int = 0
	var coiffes224: int = 0
	var mats224: Dictionary = {}
	for hb224b in gv224.habitants:
		mats224[hb224b.givre_mat] = true
		if not hb224b.skel.find_children("Coiffe_givre", "Node3D", true, false).is_empty():
			coiffes224 += 1
		if float((hb224b.givre_mat as ShaderMaterial).get_shader_parameter("chauve")) > 0.5:
			chauves224 += 1
	_ok(mats224.size() == 17 and coiffes224 >= 10 and chauves224 >= 5, "chacun sa matière (%d), %d coiffes, %d crânes nus sous la coiffe" % [mats224.size(), coiffes224, chauves224])
	_ok(load("res://scripts/givres_v224/corps.gd")._maillages.size() <= 2, "deux maillages partagés par toute la ville (avec la crête, sans)")
	var ecart224: float = absf(meme224.global_position.y - ys224.hauteur(meme224.global_position.x, meme224.global_position.z))
	_ok(ecart224 < 0.6 and meme224.visible and meme224.is_visible_in_tree(), "debout sur la glace, on la voit (à %.2f m du sol)" % ecart224)
	_ok(absf(meme224.model.scale.y - 0.92) < 0.01 and absf((gv224.by_id["riff"] as Node3D).model.scale.y - 1.0) < 0.01, "les tailles des fiches (Mémé Verglas est plus petite)")

	# --- le visage suit l'humeur (on s'approche : de loin, les habitants sont en veille)
	place_player_v35(meme224.global_position + Vector3(9.0, 0.2, 0.0), Vector3.LEFT)
	await _att(1.0)
	for tenir224 in range(8):
		meme224.brain.humeur = 0.8
		await _att(0.15)
	var b_haut224: float = float(meme224.givre_mat.get_shader_parameter("humeur"))
	for tenir224b in range(10):
		meme224.brain.humeur = -0.8
		await _att(0.15)
	var b_bas224: float = float(meme224.givre_mat.get_shader_parameter("humeur"))
	_ok(b_haut224 > 0.6 and b_bas224 < -0.4, "sa bouche suit son humeur (%.2f contente, %.2f fâchée)" % [b_haut224, b_bas224])
	meme224.brain.humeur = 0.7
	meme224.say_bubble("Essai.", 1.5)
	await _att(0.5)
	_ok(float(meme224.givre_mat.get_shader_parameter("parle")) > 0.5, "sa bouche remue quand elle parle")
	var tp224: float = 0.0
	while tp224 < 15.0 and float(meme224.givre_mat.get_shader_parameter("parle")) > 0.5:
		await _att(0.25)
		tp224 += 0.25
	_ok(float(meme224.givre_mat.get_shader_parameter("parle")) < 0.5, "et se referme (après %.1f s ; bulle visible : %s, état : %s)" % [tp224, str(meme224.bubble.visible), str(meme224.state)])
	var rep224: Dictionary = meme224.profile.get("repliques", {})
	_ok(str(meme224.profile.get("groupe", "")) == "givres" and rep224.has("accueil") and rep224.has("au_revoir") and str(rep224["accueil"][0]["t"]).contains("mémé"), "elle reconnaît le héros : elle est sa mémé")
	var boutiques224: int = 0
	for hb224c in gv224.habitants:
		if (hb224c.profile as Dictionary).has("boutique"):
			boutiques224 += 1
			var bq224: Dictionary = hb224c.profile["boutique"]
			for obj224b in (bq224.get("vend", {}) as Dictionary).keys() + (bq224.get("achete", {}) as Dictionary).keys():
				if not inventory_v28.ITEMS.has(obj224b):
					_ok(false, "%s vend ou achète un objet inconnu : %s" % [str(hb224c.display_name), str(obj224b)])
	_ok(boutiques224 == 7, "sept tiennent boutique (le bar, la cloutière, le pêcheur ; au quartier de la Glacière : le four, le salon, les chansons, la taillerie) : %d" % boutiques224)

	# --- la journée : chacun à sa place
	temps_v56.set_hour(10.0)
	await _att(0.5)
	var stalac224: Node3D = gv224.by_id["stalac"]
	place_player_v35((v224.spots["entree"]["pos"] as Vector3) + Vector3(0.0, 0.2, 24.0), Vector3.FORWARD)
	var t224: float = 0.0
	while t224 < 60.0 and stalac224.global_position.distance_to(v224.spots["entree"]["pos"]) > 2.5:
		await _att(0.5)
		t224 += 0.5
	_ok(stalac224.global_position.distance_to(v224.spots["entree"]["pos"]) < 2.5, "à 10 h, Stalac garde la porte (à %.1f m de sa place)" % stalac224.global_position.distance_to(v224.spots["entree"]["pos"]))

	# --- le soir : le concert
	_ok(not gv224.concert_on(), "le jour, pas de concert")
	temps_v56.set_hour(21.2)
	await _att(0.5)
	_ok(gv224.concert_on(), "à 21 h, le concert commence")
	place_player_v35((v224.objets["scene"] as Vector3) + Vector3(9.0, -0.6, 22.0), Vector3.FORWARD)
	var riff224: Node3D = gv224.by_id["riff"]
	var tonn224: Node3D = gv224.by_id["tonnerre"]
	t224 = 0.0
	while t224 < 150.0 and (str(riff224.pose) != "guitare" or str(riff224.current_anim) != "bo/guitare" or str(tonn224.current_anim) != "bo/batterie" or str(meme224.current_anim) != "bo/pogo"):
		await _att(0.5)
		t224 += 0.5
		temps_v56.set_hour(21.2)         # (l'heure tourne : on la retient, le temps que chacun arrive)
	_ok(str(riff224.current_anim) == "bo/guitare" and riff224.global_position.distance_to(v224.spots["halle_scene_2"]["pos"]) < 0.6, "Riff joue sur la Scène (%s, à %.1f m de sa place)" % [str(riff224.current_anim), riff224.global_position.distance_to(v224.spots["halle_scene_2"]["pos"])])
	_ok(riff224.global_position.y > ys224.hauteur(riff224.global_position.x, riff224.global_position.z) + 0.6, "debout sur l'estrade, pas dedans")
	_ok(str(tonn224.current_anim) == "bo/batterie", "Tonnerre est à la batterie (%s)" % str(tonn224.current_anim))
	_ok(str(meme224.current_anim) == "bo/pogo", "Mémé Verglas saute dans la fosse (%s)" % str(meme224.current_anim))
	_ok(gv224.concert_entendu() and ys224.musique("astralys") == "concert_1", "près de la Scène, on entend le concert")
	place_player_v35(v224.objets["entree"], Vector3.FORWARD)
	await _att(0.3)
	_ok(not gv224.concert_entendu() and ys224.musique("astralys") == "astralys", "à la porte de la ville, on ne l'entend plus")
	_ok((v224._lampes[0][0] as OmniLight3D).visible and v224._lampes.size() >= 15, "la nuit, les braseros, les seuils et la Scène sont éclairés (%d lumières)" % v224._lampes.size())
	temps_v56.set_hour(10.0)

	# --- la quête de Mémé Verglas : les cinq étincelles
	_ok(v224.cordes.size() == 5 and gv224._etincelles.size() == 5 and gv224.nb_ramassees() == 0, "cinq étincelles autour de la ville")
	var loin224: int = 0
	for ep224 in v224.cordes:
		var d224: float = Vector2((ep224 as Vector3).x - c224.x, (ep224 as Vector3).z - c224.z).length()
		if d224 < 120.0 or d224 > 200.0 or ys224.sol.dans_le_vide((ep224 as Vector3).x, (ep224 as Vector3).z):
			loin224 += 1
	_ok(loin224 == 0, "sur la banquise, de 120 à 200 m du Petit Soleil")
	var e0_224: Vector3 = v224.cordes[0]
	place_player_v35(e0_224 + Vector3(1.5, 0.3, 0.0), Vector3.LEFT)
	await _att(1.0)
	_ok(donjon_v35.prompt(_pos()).contains("étincelle"), "près d'une étincelle : « %s »" % donjon_v35.prompt(_pos()))
	var pieces224: int = inventory_v28.count("piece")
	gv224.ramasser(0)
	await _images(2)
	_ok(gv224.nb_ramassees() == 1 and not (gv224._etincelles[0][0] as Node3D).visible, "la main dessus : elle rentre au Petit Soleil")
	_ok(not donjon_v35.prompt(_pos()).contains("étincelle"), "une étincelle ramassée ne se ramasse plus")
	gv224.ramasser(0)
	_ok(gv224.nb_ramassees() == 1 and not gv224.recompense, "deux fois la même : une seule compte")
	var sv224: Dictionary = ys224.serialize()
	_ok(((sv224.get("givres", {}) as Dictionary).get("ramassees", []) as Array)[0] == true, "la partie retient les étincelles ramassées")
	var em0_224: float = 0.0
	for e224 in v224._nuit_mats:
		if e224[0] == v224._mats["soleil"]:
			em0_224 = float(e224[1])
	for i224 in range(1, 5):
		gv224.ramasser(i224)
	await _images(2)
	_ok(gv224.recompense and inventory_v28.count("piece") == pieces224 + 50 and inventory_v28.count("flocon_givre") >= 3, "la cinquième : Mémé Verglas remercie (50 pièces, des flocons de givre, du chocolat)")
	var em1_224: float = 0.0
	for e224b in v224._nuit_mats:
		if e224b[0] == v224._mats["soleil"]:
			em1_224 = float(e224b[1])
	_ok(em1_224 > em0_224 + 0.5, "le Petit Soleil brille plus fort (%.1f → %.1f)" % [em0_224, em1_224])
	_ok(int(_trouvailles_v218().get("etincelles_pogo", 0)) == 1, "les habitants le sauront (leurs répliques en tiennent compte)")
	ys224.load_data(sv224)
	await _att(0.3)
	_ok(gv224.nb_ramassees() == 1 and not gv224.recompense and (gv224._etincelles[3][0] as Node3D).visible, "recharger la partie d'avant : quatre étincelles attendent encore")

	# --- la première visite
	gv224.visite = false
	place_player_v35(v224.points["allee_2"], Vector3.FORWARD)
	await _att(1.5)
	_ok(gv224.visite and int(_trouvailles_v218().get("pogo", 0)) == 1, "entrer dans la ville : on la découvre")

	# --- de retour chez nous, la ville dort
	ys224.load_data({"lieu": "terre", "voyages": 2})
	await _att(0.5)
	_ok(not gv224.visible and gv224.process_mode == Node.PROCESS_MODE_DISABLED and not meme224.is_visible_in_tree(), "chez nous : Pogo-les-Glaces et ses habitants dorment")
	ys224.load_data({})
