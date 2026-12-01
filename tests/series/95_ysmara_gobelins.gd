## V227 : Grouillebourg, la ville des Trognes (gobelins, ogre, trolle, orc, kobold, cornu), dans le désert de
## cristal d'Ysmara. La ville est construite avec Ysmara (le Grand Chaudron, neuf cabanes et leurs portes, la
## taverne, le marché, la Grande Bricole, le Tas, le bain de boue, le jardin, la palissade, la Gueule), au
## sec, sans cristal sauvage dedans ; ses neuf habitants (tous adultes) naissent, vivent sous le nœud
## d'Ysmara, ont un vrai corps emprunté et retouché (la peau, le gabarit, les oreilles, les crocs), vont à
## leurs places selon l'heure ; trois tiennent boutique ; la quête de Bidouille (cinq rouages à ramasser, la
## grande roue qui retourne, la récompense) ; la sauvegarde ; de retour chez nous, la ville dort.
const NOM := "95_ysmara_gobelins"


func _serie() -> void:
	var ys227: Node3D = planete_v222
	ys227.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	var tr227: Node3D = ys227.trognes
	_ok(str(ys227.lieu) == "ysmara" and tr227 != null and tr227.ville != null and tr227.ville.construite, "sur Ysmara, Grouillebourg est construite")
	var v227: Node3D = tr227.ville
	var c227: Vector3 = v227.centre
	_ok(Vector2(c227.x - ys227.CENTRE.x, c227.z - ys227.CENTRE.z).distance_to(Vector2(550, 750)) < 1.0 and ys227.sol.nom_region(c227.x, c227.z) == "desert", "dans le désert de cristal, au sud-est du cratère (région : %s)" % ys227.sol.nom_region(c227.x, c227.z))
	var hmin227: float = INF
	var hmax227: float = -INF
	var vide227: int = 0
	for k227 in range(24):
		var a227: float = TAU * k227 / 24.0
		for r227 in [20.0, 50.0, 70.0, 92.0]:
			var x227: float = c227.x + cos(a227) * r227
			var z227: float = c227.z + sin(a227) * r227
			var h227: float = ys227.hauteur(x227, z227)
			hmin227 = minf(hmin227, h227)
			hmax227 = maxf(hmax227, h227)
			if ys227.sol.dans_le_vide(x227, z227):
				vide227 += 1
	_ok(hmax227 - hmin227 < 8.0 and hmin227 > ys227.CENTRE.y + 2.0 and vide227 == 0, "son terrain est au sec, loin du vide, en pente douce (de %.1f à %.1f m)" % [hmin227, hmax227])
	_ok(v227.doors.size() == 9 and v227.maisons.size() == 9, "neuf cabanes, neuf portes")
	for nom227 in ["chaudron", "taverne", "taverne_comptoir", "marche", "etal_1", "etal_3", "bricole", "tas", "boue", "jardin", "entree"]:
		_ok(v227.objets.has(nom227), "la ville a : %s" % nom227)
	var H227 = load("res://scripts/pnj/grouillebourg_habitants_v227.gd")
	var manque227: Array = []
	for s227 in H227.SPOTS:
		if not v227.spots.has(s227):
			manque227.append(s227)
	_ok(manque227.is_empty(), "toutes les places que nomment les agendas existent (manque : %s)" % str(manque227))
	var inconnus227: Array = []
	var prises227: Dictionary = {}
	var doubles227: Array = []
	for d227 in H227.all_profiles():
		for e227 in d227.get("agenda", []):
			var lieux227: Array = e227[2] if e227[2] is Array else [e227[2]]
			for l227 in lieux227:
				if str(l227) != "maison" and not v227.spots.has(str(l227)):
					inconnus227.append(str(l227))
				if str(l227).begins_with("soupe_"):
					if prises227.has(l227):
						doubles227.append(str(l227))
					prises227[l227] = true
		if not v227.points.has(str(d227.get("maison", ""))):
			inconnus227.append(str(d227.get("maison", "")))
	_ok(inconnus227.is_empty(), "les agendas ne nomment que des lieux de la ville (inconnus : %s)" % str(inconnus227))
	_ok(doubles227.is_empty() and prises227.size() == 9, "à la Grande Soupe, chacun a sa place autour du chaudron (%d places prises)" % prises227.size())
	var vus227: Dictionary = {"place_0": true}
	var pile227: Array = ["place_0"]
	while not pile227.is_empty():
		var n227: String = pile227.pop_back()
		for m227 in v227.graph.get(n227, []):
			if not vus227.has(m227):
				vus227[m227] = true
				pile227.append(m227)
	_ok(vus227.size() == v227.points.size(), "tous les chemins se rejoignent (%d points sur %d)" % [vus227.size(), v227.points.size()])
	var sous227: int = 0
	for k227b in v227.points:
		var pp227: Vector3 = v227.points[k227b]
		if absf(pp227.y - ys227.hauteur(pp227.x, pp227.z)) > 0.4:
			sous227 += 1
	_ok(sous227 == 0, "tous les points sont au sol (%d ne le sont pas)" % sous227)
	var libre227: bool = false
	for z227b in ys227.decor.zones_libres:
		if (z227b[0] as Vector2).distance_to(Vector2(c227.x, c227.z)) < 1.0 and float(z227b[1]) >= 82.0:
			libre227 = true
	_ok(libre227, "pas de cristal sauvage dans la ville")
	_ok(ys227.ETAPES.has("grouille_ville") and ys227.ETAPES.has("grouille_gens"), "elle se construit à son tour, une étape à elle")
	var ms227: float = 0.0
	var pire227: float = 0.0
	for e227b in ys227.etapes_ms:
		if str(e227b[0]) == "grouille_ville":
			ms227 = float(e227b[1])
			pire227 = float(e227b[2])
	print("NOTE Grouillebourg construite en %.0f ms, sa plus longue image %.0f ms" % [ms227, pire227])

	# --- les habitants
	place_player_v35(v227.objets["entree"], Vector3.LEFT)
	await _att(1.5)
	_ok(tr227.habitants.size() == 9 and tr227.en_attente() == 0, "neuf Trognes (%d)" % tr227.habitants.size())
	var hors227: int = 0
	var noms227: Array = []
	for h227b in tr227.habitants:
		noms227.append(str(h227b.display_name))
		if h227b.get_parent() != tr227 or not (h227b in npcs_v31):
			hors227 += 1
	_ok(hors227 == 0, "ils vivent sous le nœud d'Ysmara, et le jeu les connaît (%s)" % ", ".join(noms227))
	var sans_corps227: Array = []
	var roses227: int = 0
	var enfants227: Array = []
	var oreilles227: int = 0
	var crocs227: int = 0
	for h227d in tr227.habitants:
		if h227d.v64.is_empty() or not (h227d.profile as Dictionary).has("corps"):
			sans_corps227.append(str(h227d.display_name))
			continue
		var lk227: Dictionary = h227d.v64["look"]
		var pe227: Array = lk227.get("peau", [1, 1, 1])
		if float(pe227[0]) > float(pe227[1]) + 0.3:
			roses227 += 1
		if str((h227d.profile.get("demon", {}) as Dictionary).get("tenue", "")) == "enfant" or float(lk227.get("age", 0.5)) < 0.0 or bool((h227d.profile.get("azur", {}) as Dictionary).get("enfant", false)):
			enfants227.append(str(h227d.display_name))
		if h227d.skel.find_child("Oreilles", true, false) != null:
			oreilles227 += 1
		if h227d.skel.find_child("Crocs", true, false) != null:
			crocs227 += 1
	_ok(sans_corps227.is_empty(), "chacun a un vrai corps, emprunté à un démon de Pandémonia (sans : %s)" % str(sans_corps227))
	_ok(roses227 == 0, "à la peau des Trognes (verte, olive, grise, ocre, brune)")
	_ok(enfants227.is_empty(), "tous sont des adultes (%s)" % str(enfants227))
	_ok(oreilles227 == 9 and crocs227 == 6, "les oreilles en pointe (%d), les crocs de ceux qui en ont (%d)" % [oreilles227, crocs227])
	var ogre227: Node3D = tr227.by_id["glouton"]
	var chef227: Node3D = tr227.by_id["trogne"]
	_ok(ogre227.body_height() > chef227.body_height() * 1.35 and chef227.body_height() > 1.3, "l'ogre dépasse le gobelin d'une bonne tête (%.2f m et %.2f m)" % [ogre227.body_height(), chef227.body_height()])
	_ok(chef227.skel.find_child("Cornes", true, false) != null, "le Grand Chef porte sa couronne de cornes")
	temps_v56.set_hour(10.0)
	await _att(0.5)
	var verrue227: Node3D = tr227.by_id["verrue"]
	var pe227b: Vector3 = v227.spots["entree"]["pos"]
	# (on se tient à l'écart : de près, elle s'arrêterait pour nous saluer)
	place_player_v35(pe227b + v227.vers_cratere * 24.0 + Vector3(0, 0.2, 0), Vector3.LEFT)
	var t227: float = 0.0
	while t227 < 60.0 and verrue227.global_position.distance_to(pe227b) > 2.5:
		await _att(0.5)
		t227 += 0.5
	_ok(verrue227.global_position.distance_to(pe227b) < 2.5, "à 10 h, Verrue garde la Gueule (à %.1f m de sa place)" % verrue227.global_position.distance_to(pe227b))
	_ok(absf(verrue227.global_position.y - ys227.hauteur(verrue227.global_position.x, verrue227.global_position.z)) < 0.6, "debout sur le sol d'Ysmara")
	_ok(verrue227.visible and verrue227.is_visible_in_tree(), "on la voit")
	var p227: Dictionary = verrue227.profile
	_ok(str(p227.get("groupe", "")) == "grouillebourg" and (p227.get("repliques", {}) as Dictionary).has("accueil") and (p227.get("repliques", {}) as Dictionary).has("au_revoir"), "elle a de quoi parler (ses répliques, celles de son peuple)")
	var boutiques227: int = 0
	for h227c in tr227.habitants:
		if (h227c.profile as Dictionary).has("boutique"):
			boutiques227 += 1
			for sens227 in ["vend", "achete"]:
				for obj227 in ((h227c.profile["boutique"] as Dictionary).get(sens227, {}) as Dictionary):
					if not inventory_v28.ITEMS.has(obj227):
						_ok(false, "%s : objet inconnu en boutique : %s" % [str(h227c.display_name), str(obj227)])
		for sens227b in ["aime", "deteste"]:
			for obj227b in (h227c.profile.get(sens227b, {}) as Dictionary):
				if not inventory_v28.ITEMS.has(obj227b):
					_ok(false, "%s : objet inconnu (%s) : %s" % [str(h227c.display_name), sens227b, str(obj227b)])
	_ok(boutiques227 == 3, "trois tiennent boutique (l'ogre de la taverne, la marchande de bric-à-brac, l'apothicaire)")
	_ok(tr227.place_name(c227).contains("Grand Chaudron") and tr227.place_name(c227 + Vector3(40, 0, 0)).contains("Trognes"), "les lieux ont un nom")

	# --- la quête de Bidouille
	_ok(v227.rouages_perdus.size() == 5 and tr227._rouages.size() == 5 and tr227.nb_ramasses() == 0, "cinq rouages perdus autour de la ville")
	var mal227: int = 0
	for rp227 in v227.rouages_perdus:
		var d227b: float = Vector2((rp227 as Vector3).x - c227.x, (rp227 as Vector3).z - c227.z).length()
		if (rp227 as Vector3).y < ys227.CENTRE.y + 0.4 or d227b < 110.0 or d227b > 260.0 or ys227.sol.dans_le_vide((rp227 as Vector3).x, (rp227 as Vector3).z):
			mal227 += 1
	_ok(mal227 == 0, "dans le désert, au sec, hors de la palissade, de 110 à 260 m du chaudron")
	var r0_227: Vector3 = v227.rouages_perdus[0]
	place_player_v35(r0_227 + Vector3(1.5, 0.3, 0.0), Vector3.LEFT)
	await _att(1.0)
	_ok(donjon_v35.prompt(_pos()).contains("rouage"), "près d'un rouage : « %s »" % donjon_v35.prompt(_pos()))
	var pieces227: int = inventory_v28.count("piece")
	var tour227: Basis = v227.roue.basis
	await _att(0.6)
	tr227.ramasser(0)
	await _images(2)
	_ok(tr227.nb_ramasses() == 1 and not (tr227._rouages[0][0] as Node3D).visible, "la main dessus : il est ramassé")
	_ok(not donjon_v35.prompt(_pos()).contains("rouage"), "un rouage ramassé ne se ramasse plus")
	tr227.ramasser(0)
	_ok(tr227.nb_ramasses() == 1 and not tr227.recompense, "deux fois le même : un seul compte")
	var sv227: Dictionary = ys227.serialize()
	_ok(((sv227.get("trognes", {}) as Dictionary).get("ramasses", []) as Array)[0] == true, "la partie retient les rouages ramassés")
	for i227 in range(1, 5):
		tr227.ramasser(i227)
	await _images(2)
	_ok(tr227.recompense and inventory_v28.count("piece") == pieces227 + 60 and inventory_v28.count("potion_seve") >= 1, "le cinquième : Bidouille remercie (60 pièces, des éclats, une potion)")
	tour227 = v227.roue.basis
	await _att(1.0)
	_ok(tour227.x.angle_to(v227.roue.basis.x) > 0.4, "la grande roue de la Bricole retourne (%.2f rad en une seconde)" % tour227.x.angle_to(v227.roue.basis.x))
	_ok(int(_trouvailles_v218().get("rouages_grouillebourg", 0)) == 1, "les habitants le sauront (leurs répliques en tiennent compte)")
	ys227.load_data(sv227)
	await _att(0.3)
	_ok(tr227.nb_ramasses() == 1 and not tr227.recompense and (tr227._rouages[3][0] as Node3D).visible, "recharger la partie d'avant : un seul rouage ramassé")

	# --- la première visite, le soir, la nuit
	tr227.visite = false
	place_player_v35(v227.points["allee_1"], Vector3.LEFT)
	await _att(1.5)
	_ok(tr227.visite and int(_trouvailles_v218().get("grouillebourg", 0)) == 1, "entrer dans la ville : on la découvre")
	temps_v56.set_hour(23.0)
	await _att(1.0)
	_ok(tr227.soupe_on(), "le soir, c'est la Grande Soupe")
	_ok((v227._mats["feu"] as StandardMaterial3D).emission_energy_multiplier > 2.4, "la nuit, les feux verts luisent plus fort")
	_ok(v227._lampes.size() >= 15 and (v227._lampes[0] as OmniLight3D).visible and (v227._lampes[0] as OmniLight3D).light_energy > 1.0, "ses lanternes éclairent le sol (%d lumières)" % v227._lampes.size())
	temps_v56.set_hour(10.0)

	# --- de retour chez nous, la ville dort
	ys227.load_data({"lieu": "terre", "voyages": 2})
	await _att(0.5)
	_ok(not tr227.visible and tr227.process_mode == Node.PROCESS_MODE_DISABLED and not verrue227.is_visible_in_tree(), "chez nous : Grouillebourg et ses habitants dorment")
	ys227.load_data({})
