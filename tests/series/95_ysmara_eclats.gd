## V236 : Vertige, la ville des Éclats (le peuple des aventuriers), dans les récifs du vide d'Ysmara, au bord
## du Grand Gouffre. La ville est construite avec Ysmara (le Fanal, la halle de la Guilde des Sondeurs, quinze
## maisons et leurs portes, la taverne, la forge, les deux étals, le Grand Treuil et sa nacelle, trois
## belvédères, la Porte des Cordées), au sec, à un pas du vide mais jamais dedans, sans cristal sauvage
## dedans ; ses quinze habitants (tous adultes) naissent, vivent sous le nœud d'Ysmara, ont un vrai corps
## emprunté et retouché (la peau de basalte, le crâne nu, la crête et les épaules de cristal), vont à leurs
## places selon l'heure ; trois tiennent boutique ; la quête d'Opale (cinq plaques à ramasser, la
## récompense) ; la sauvegarde ; de retour chez nous, la ville dort.
const NOM := "95_ysmara_eclats"


func _serie() -> void:
	var ys236: Node3D = planete_v222
	ys236.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	var ec236: Node3D = ys236.eclats
	_ok(str(ys236.lieu) == "ysmara" and ec236 != null and ec236.ville != null and ec236.ville.construite, "sur Ysmara, Vertige est construite")
	var v236: Node3D = ec236.ville
	var c236: Vector3 = v236.centre
	_ok(Vector2(c236.x - ys236.CENTRE.x, c236.z - ys236.CENTRE.z).distance_to(Vector2(904, 232)) < 1.0 and ys236.sol.nom_region(c236.x, c236.z) == "recifs", "dans les récifs du vide, à l'est du cratère (région : %s)" % ys236.sol.nom_region(c236.x, c236.z))
	_ok(absf(v236.e.dot(v236.g)) < 0.001 and v236.e.dot(v236.vers_cratere) > 0.9, "l'entrée regarde le cratère, le Treuil regarde le Gouffre, d'équerre")
	_ok(float(v236.bord_treuil) > 60.0 and float(v236.bord_treuil) < 100.0, "le Grand Gouffre s'ouvre à %.0f m du Fanal" % float(v236.bord_treuil))
	var hmin236: float = INF
	var hmax236: float = -INF
	var vide236: int = 0
	for k236 in range(24):
		var a236: float = TAU * k236 / 24.0
		for r236 in [20.0, 45.0, 62.0, 76.0]:
			var q236: Vector3 = c236 + v236.e * cos(a236) * r236 + v236.g * sin(a236) * minf(r236, float(v236.bord_treuil) - 8.0)
			var h236: float = ys236.hauteur(q236.x, q236.z)
			hmin236 = minf(hmin236, h236)
			hmax236 = maxf(hmax236, h236)
			if ys236.sol.dans_le_vide(q236.x, q236.z):
				vide236 += 1
	_ok(hmax236 - hmin236 < 14.0 and hmin236 > ys236.CENTRE.y + 2.0 and vide236 == 0, "son terrain est au sec, jamais dans le vide, en pente douce (de %.1f à %.1f m)" % [hmin236, hmax236])
	_ok(v236.doors.size() == 15 and v236.maisons.size() == 15, "quinze maisons, quinze portes")
	for nom236 in ["fanal", "guilde", "tableau", "taverne", "forge", "cartes", "equipement", "treuil", "belvedere_1", "belvedere_3", "entree"]:
		_ok(v236.objets.has(nom236), "la ville a : %s" % nom236)
	_ok(v236.nacelle != null and ys236.sol.dans_le_vide(v236.nacelle.global_position.x, v236.nacelle.global_position.z), "la nacelle du Treuil pend au-dessus du vide")
	var H236 = load("res://scripts/pnj/eclats_habitants_v236.gd")
	var manque236: Array = []
	for s236 in H236.SPOTS:
		if not v236.spots.has(s236):
			manque236.append(s236)
	_ok(manque236.is_empty(), "toutes les places que nomment les agendas existent (manque : %s)" % str(manque236))
	var inconnus236: Array = []
	var prises236: Dictionary = {}
	var doubles236: Array = []
	for d236 in H236.all_profiles():
		for e236 in d236.get("agenda", []):
			var lieux236: Array = e236[2] if e236[2] is Array else [e236[2]]
			for l236 in lieux236:
				if str(l236) != "maison" and not v236.spots.has(str(l236)):
					inconnus236.append(str(l236))
				if str(l236).begins_with("fanal_"):
					if prises236.has(l236):
						doubles236.append(str(l236))
					prises236[l236] = true
		if not v236.points.has(str(d236.get("maison", ""))):
			inconnus236.append(str(d236.get("maison", "")))
	_ok(inconnus236.is_empty(), "les agendas ne nomment que des lieux de la ville (inconnus : %s)" % str(inconnus236))
	_ok(doubles236.is_empty() and prises236.size() == 15, "à la Veillée des Retours, chacun a sa place autour du Fanal (%d places prises)" % prises236.size())
	var vus236: Dictionary = {"place_0": true}
	var pile236: Array = ["place_0"]
	while not pile236.is_empty():
		var n236: String = pile236.pop_back()
		for m236 in v236.graph.get(n236, []):
			if not vus236.has(m236):
				vus236[m236] = true
				pile236.append(m236)
	var seuls236: Array = []
	for k236c in v236.points:
		if not vus236.has(k236c):
			seuls236.append(str(k236c))
	_ok(seuls236.is_empty(), "tous les chemins se rejoignent (%d points sur %d ; à part : %s)" % [vus236.size(), v236.points.size(), str(seuls236.slice(0, 6))])
	var sous236: Array = []
	var au_vide236: Array = []
	for k236b in v236.points:
		var pp236: Vector3 = v236.points[k236b]
		# (la halle de la Guilde a sa dalle, une marche au-dessus du sol)
		if absf(pp236.y - ys236.hauteur(pp236.x, pp236.z)) > (1.2 if str(k236b).begins_with("guilde_") or str(k236b).begins_with("s_guilde_") else 0.4):
			sous236.append(str(k236b))
		if ys236.sol.dans_le_vide(pp236.x, pp236.z):
			au_vide236.append(str(k236b))
	_ok(sous236.is_empty(), "tous les points sont au sol (%s ne le sont pas)" % str(sous236.slice(0, 6)))
	_ok(au_vide236.is_empty(), "aucun chemin ne passe dans le vide (%s)" % str(au_vide236.slice(0, 6)))
	var libre236: bool = false
	for z236b in ys236.decor.zones_libres:
		if (z236b[0] as Vector2).distance_to(Vector2(c236.x, c236.z)) < 1.0 and float(z236b[1]) >= 100.0:
			libre236 = true
	_ok(libre236, "pas de cristal sauvage dans la ville")
	_ok(ys236.ETAPES.has("vertige_ville") and ys236.ETAPES.has("vertige_gens"), "elle se construit à son tour, une étape à elle")
	var ms236: float = 0.0
	var pire236: float = 0.0
	for e236b in ys236.etapes_ms:
		if str(e236b[0]) == "vertige_ville":
			ms236 = float(e236b[1])
			pire236 = float(e236b[2])
	print("NOTE Vertige construite en %.0f ms, sa plus longue image %.0f ms" % [ms236, pire236])

	# --- les habitants
	place_player_v35(v236.objets["entree"], Vector3.LEFT)
	await _att(2.0)
	_ok(ec236.habitants.size() == 15 and ec236.en_attente() == 0, "quinze Éclats (%d)" % ec236.habitants.size())
	var hors236: int = 0
	var noms236: Array = []
	for h236b in ec236.habitants:
		noms236.append(str(h236b.display_name))
		if h236b.get_parent() != ec236 or not (h236b in npcs_v31):
			hors236 += 1
	_ok(hors236 == 0, "ils vivent sous le nœud d'Ysmara, et le jeu les connaît (%s)" % ", ".join(noms236))
	place_player_v35(c236 + v236.e * 12.0 + Vector3(0, 0.3, 0), Vector3.LEFT)
	await _att(2.5)
	var sans_corps236: Array = []
	var clairs236: Array = []
	var chevelus236: Array = []
	var enfants236: Array = []
	var cretes236: int = 0
	var epaules236: int = 0
	var chapeaux236: Array = []
	for h236d in ec236.habitants:
		if not (h236d.profile as Dictionary).has("corps"):
			sans_corps236.append(str(h236d.display_name))
			continue
		var lk236: Dictionary = (h236d.profile as Dictionary).get("look64", {})
		var pe236: Array = lk236.get("peau", [1, 1, 1])
		if float(pe236[0]) + float(pe236[1]) + float(pe236[2]) > 0.75:
			clairs236.append(str(h236d.display_name))
		if str(lk236.get("cheveux_style", "x")) != "" or float(lk236.get("crane", 1.0)) > 0.0:
			chevelus236.append(str(h236d.display_name))
		for g236 in lk236.get("tenue", []):
			if str((g236 as Dictionary).get("v", "")).begins_with("ch_"):
				chapeaux236.append(str(h236d.display_name))
		if bool(((h236d.profile as Dictionary).get("azur", {}) as Dictionary).get("enfant", false)):
			enfants236.append(str(h236d.display_name))
		if h236d.skel != null and h236d.skel.find_child("Crete_eclat", true, false) != null:
			cretes236 += 1
		if h236d.skel != null and h236d.skel.find_child("Eclats_epaule", true, false) != null:
			epaules236 += 1
	_ok(sans_corps236.is_empty(), "chacun emprunte le corps d'un aventurier de Montjoie (sans : %s)" % str(sans_corps236))
	_ok(clairs236.is_empty(), "à la peau de basalte (trop clairs : %s)" % str(clairs236))
	_ok(chevelus236.is_empty() and chapeaux236.is_empty(), "le crâne nu, sans chapeau (chevelus : %s, chapeautés : %s)" % [str(chevelus236), str(chapeaux236)])
	_ok(enfants236.is_empty(), "tous sont des adultes (%s)" % str(enfants236))
	_ok(cretes236 == 15 and epaules236 == 15, "la crête de cristal (%d) et les éclats des épaules (%d)" % [cretes236, epaules236])
	var silex236: Node3D = ec236.by_id["silex"]
	var cm236: StandardMaterial3D = silex236._ec_mat
	_ok(cm236 != null and cm236.emission_enabled and cm236.emission.r > 0.9 and cm236.emission.b < 0.5, "les cristaux de Maître Silex sont dorés et luisent")
	var basalte236: Node3D = ec236.by_id["basalte"]
	var scorie236: Node3D = ec236.by_id["scorie"]
	_ok(basalte236.body_height() > scorie236.body_height() * 1.15, "Basalte dépasse Mamie Scorie d'une bonne tête (%.2f m et %.2f m)" % [basalte236.body_height(), scorie236.body_height()])
	temps_v56.set_hour(10.0)
	await _att(0.5)
	var pe236b: Vector3 = v236.spots["treuil"]["pos"]
	# (on se tient à l'écart : de près, il s'arrêterait pour nous saluer)
	place_player_v35(v236.points["gouffre_1"] + Vector3(0, 0.2, 0), Vector3.LEFT)
	var t236: float = 0.0
	while t236 < 90.0 and basalte236.global_position.distance_to(pe236b) > 2.5:
		await _att(0.5)
		t236 += 0.5
	_ok(basalte236.global_position.distance_to(pe236b) < 2.5, "à 10 h, Basalte garde le Grand Treuil (à %.1f m de sa place)" % basalte236.global_position.distance_to(pe236b))
	_ok(absf(basalte236.global_position.y - ys236.hauteur(basalte236.global_position.x, basalte236.global_position.z)) < 0.6, "debout sur le sol d'Ysmara")
	_ok(basalte236.visible and basalte236.is_visible_in_tree(), "on le voit")
	var p236: Dictionary = basalte236.profile
	_ok(str(p236.get("groupe", "")) == "vertige" and (p236.get("repliques", {}) as Dictionary).has("accueil") and (p236.get("repliques", {}) as Dictionary).has("au_revoir"), "il a de quoi parler (ses répliques, celles de son peuple)")
	var boutiques236: int = 0
	for h236c in ec236.habitants:
		if (h236c.profile as Dictionary).has("boutique"):
			boutiques236 += 1
			for sens236 in ["vend", "achete"]:
				for obj236 in ((h236c.profile["boutique"] as Dictionary).get(sens236, {}) as Dictionary):
					if not inventory_v28.ITEMS.has(obj236):
						_ok(false, "%s : objet inconnu en boutique : %s" % [str(h236c.display_name), str(obj236)])
		for sens236b in ["aime", "deteste"]:
			for obj236b in (h236c.profile.get(sens236b, {}) as Dictionary):
				if not inventory_v28.ITEMS.has(obj236b):
					_ok(false, "%s : objet inconnu (%s) : %s" % [str(h236c.display_name), sens236b, str(obj236b)])
	_ok(boutiques236 == 3, "trois tiennent boutique (le tavernier, la forgeronne, la marchande d'équipement)")
	_ok(ec236.place_name(c236).contains("Fanal") and ec236.place_name(v236.objets["guilde"]).contains("Guilde") and ec236.place_name(v236.objets["treuil"]).contains("Gouffre") and ec236.place_name(c236 + v236.e * 50.0).contains("Éclats"), "les lieux ont un nom")

	# --- la quête d'Opale
	_ok(v236.plaques_perdues.size() == 5 and ec236._plaques.size() == 5 and ec236.nb_ramassees() == 0, "cinq plaques de descente perdues autour de la ville")
	var mal236: Array = []
	for rp236 in v236.plaques_perdues:
		var d236b: float = Vector2((rp236 as Vector3).x - c236.x, (rp236 as Vector3).z - c236.z).length()
		if (rp236 as Vector3).y < ys236.CENTRE.y + 0.4 or d236b < 110.0 or d236b > 260.0 or ys236.sol.dans_le_vide((rp236 as Vector3).x, (rp236 as Vector3).z):
			mal236.append("%.0f m" % d236b)
	_ok(mal236.is_empty(), "dans les récifs, au sec, hors de la ville, de 110 à 260 m du Fanal (%s)" % str(mal236))
	var r0_236: Vector3 = v236.plaques_perdues[0]
	place_player_v35(r0_236 + Vector3(1.5, 0.3, 0.0), Vector3.LEFT)
	await _att(1.0)
	_ok(donjon_v35.prompt(_pos()).contains("plaque"), "près d'une plaque : « %s »" % donjon_v35.prompt(_pos()))
	var pieces236: int = inventory_v28.count("piece")
	ec236.ramasser(0)
	await _images(2)
	_ok(ec236.nb_ramassees() == 1 and not (ec236._plaques[0][0] as Node3D).visible, "la main dessus : elle est ramassée")
	_ok(not donjon_v35.prompt(_pos()).contains("plaque"), "une plaque ramassée ne se ramasse plus")
	ec236.ramasser(0)
	_ok(ec236.nb_ramassees() == 1 and not ec236.recompense, "deux fois la même : une seule compte")
	var sv236: Dictionary = ys236.serialize()
	_ok(((sv236.get("eclats", {}) as Dictionary).get("ramassees", []) as Array)[0] == true, "la partie retient les plaques ramassées")
	for i236 in range(1, 5):
		ec236.ramasser(i236)
	await _images(2)
	_ok(ec236.recompense and inventory_v28.count("piece") == pieces236 + 60 and inventory_v28.count("potion_seve") >= 1, "la cinquième : la Guilde remercie (60 pièces, des éclats, une potion)")
	_ok(int(_trouvailles_v218().get("plaques_vertige", 0)) == 1, "les habitants le sauront (leurs répliques en tiennent compte)")
	ys236.load_data(sv236)
	await _att(0.3)
	_ok(ec236.nb_ramassees() == 1 and not ec236.recompense and (ec236._plaques[3][0] as Node3D).visible, "recharger la partie d'avant : une seule plaque ramassée")

	# --- la première visite, le Gouffre, le soir, la nuit
	ec236.visite = false
	ec236.gouffre_vu = false
	place_player_v35(v236.points["allee_1"], Vector3.LEFT)
	await _att(1.5)
	_ok(ec236.visite and int(_trouvailles_v218().get("vertige", 0)) == 1, "entrer dans la ville : on la découvre")
	place_player_v35(v236.points["gouffre_3"] + Vector3(0, 0.3, 0), Vector3.LEFT)
	await _att(1.5)
	_ok(ec236.gouffre_vu, "au bord du Grand Gouffre : on le découvre")
	var nac236: Vector3 = v236.nacelle.rotation
	await _att(0.7)
	_ok(nac236.distance_to(v236.nacelle.rotation) > 0.001, "la nacelle se balance")
	temps_v56.set_hour(23.0)
	await _att(1.0)
	_ok(ec236.veillee_on(), "le soir, c'est la Veillée des Retours")
	_ok((v236._mats["fanal"] as StandardMaterial3D).emission_energy_multiplier > 0.9, "la nuit, le Fanal luit plus fort")
	_ok(v236._lampes.size() >= 12 and (v236._lampes[0] as OmniLight3D).visible and (v236._lampes[0] as OmniLight3D).light_energy > 1.0, "ses lampes éclairent le sol (%d lumières)" % v236._lampes.size())
	temps_v56.set_hour(10.0)

	# --- de retour chez nous, la ville dort
	ys236.load_data({"lieu": "terre", "voyages": 2})
	await _att(0.5)
	_ok(not ec236.visible and ec236.process_mode == Node.PROCESS_MODE_DISABLED and not basalte236.is_visible_in_tree(), "chez nous : Vertige et ses habitants dorment")
	ys236.load_data({})
