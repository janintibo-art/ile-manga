## V275 : la pêche en bateau sur Maréa. L'ancre (au large, E la jette : on reste à bord, le bateau ne bouge plus ;
## Z la lève), la pêche à l'ancre (on lance comme du quai, au-dessus des grands fonds ; l'ancre levée, la ligne
## remonte), la traîne (un leurre derrière le bateau qui avance doucement ; trop vite, ça ne mord pas ; ferré : les
## gaz se coupent, le poisson tire le bateau), la plume de traîne, les chasses du large (les oiseaux, le banc : ça mord
## plus vite, et ce sont les chasseurs du large) ; la gâchette du casque à la barre ; la sauvegarde ; le carnet.
const NOM := "96_marea_bateau_peche"
const PE275 = preload("res://scripts/planete_v268/peche_marea.gd")


func _compte275(appat: String, chasse: bool) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2751
	var out: Dictionary = {}
	for i in range(500):
		var r: Array = PE275.tirer(rng, "large", false, "grand_ponton", 11.0, appat, 1.0, chasse)
		out[r[0]] = int(out.get(r[0], 0)) + 1
	return out


func _chasseurs275(d: Dictionary) -> int:
	return int(d.get("bonite", 0)) + int(d.get("maquereau", 0)) + int(d.get("coryphene", 0)) + int(d.get("thon_rouge", 0))


func _serie() -> void:
	# --- les données
	_ok(inventory_v28.ITEMS.has("plume_traine") and PE275.est_leurre("plume_traine"), "la plume de traîne : un leurre")
	var m275: Node3D = inventory_v28.make_model("plume_traine")
	_ok(m275 != null and m275.get_child_count() >= 5, "elle a son modèle (tête nacrée, jupe de plumes)")
	if m275 != null:
		m275.free()
	var hors275: Dictionary = _compte275("plume_traine", false)
	var dans275: Dictionary = _compte275("plume_traine", true)
	_ok(int(hors275.get("bonite", 0)) > 150, "au large, à la plume de traîne : des bonites (%s)" % str(hors275))
	_ok(_chasseurs275(dans275) > _chasseurs275(hors275) and int(dans275.get("vieille_botte", 0)) <= int(hors275.get("vieille_botte", 0)), "dans une chasse : encore plus de chasseurs du large, moins de bottes (%d contre %d)" % [_chasseurs275(dans275), _chasseurs275(hors275)])

	# --- sur Maréa, à bord
	var pl275: Node3D = planete_v222
	pl275.testeur_marea_v268(true)
	await _att(1.5)
	temps_v56.set_hour(11.0)
	var ma275: Node3D = pl275.eau
	var b275: Node3D = ma275.bateau
	var c275: Vector3 = ma275.CENTRE
	var pt275: Dictionary = ma275.villages.pontons[0]
	place_player_v35((pt275["end"] as Vector3) - (pt275["axis"] as Vector3) * 2.6 + Vector3.UP * 0.2, pt275["side"])
	await _att(1.0)
	_board_boat_v29()
	await _att(0.5)
	_ok(b275.driving and not b275.ancre, "à bord, l'ancre remontée")
	_ok(not b275.peut_ancrer(), "au ponton, pas d'ancre (on débarque)")
	# au large de Grand-Ponton, au-dessus des grands fonds
	var large275: Vector3 = Vector3.INF
	for d275 in [320.0, 380.0, 440.0, 500.0]:
		for k275 in range(48):
			var a275: float = TAU * k275 / 48.0
			var q275: Vector3 = c275 + Vector3(cos(a275) * d275, 0.0, -62.0 + sin(a275) * d275)
			if large275 == Vector3.INF and str(PE275.ou(c275, q275)[0]) == "large" and ma275.navigable(q275) and not ma275.bloque_bateau(q275):
				large275 = q275
	_ok(large275 != Vector3.INF, "un coin de large au-delà du récif de Grand-Ponton (%.0f m)" % Vector2(large275.x - c275.x, large275.z - c275.z + 62.0).length())
	b275.hull.global_position = Vector3(large275.x, b275.hull.global_position.y, large275.z)
	b275.speed = 0.0
	await _att(0.5)
	_ok(b275.landing_spot() == null and b275.peut_ancrer() and boat_v29.prompt(_pos()).contains("jeter l'ancre"), "au large, arrêté : « %s »" % boat_v29.prompt(_pos()))

	# --- l'ancre
	_leave_boat_v29()
	await _att(0.3)
	_ok(b275.ancre and b275.driving and b275._amarre_ancre != null and b275._amarre_ancre.visible, "E au large : on jette l'ancre, on reste à bord, la chaîne plonge dans l'eau")
	var p0_275: Vector3 = b275.hull.global_position
	for k2_275 in range(40):
		b275.drive(0.05, 0.0, 1.0)
	_ok(b275.hull.global_position.distance_to(p0_275) < 0.3 and absf(b275.speed) < 0.01, "à l'ancre, le bateau ne bouge plus (%.2f m)" % b275.hull.global_position.distance_to(p0_275))

	# --- pêcher à l'ancre
	var f275: Node = fishing_v32
	inventory_v28.add("canne_gros", 1)
	inventory_v28.equip_item("canne_gros")
	inventory_v28.add("calamar_appat", 5)
	if str(f275.appat) != "calamar_appat":
		f275.choisir_appat("calamar_appat")
	await _att(0.2)
	_ok(f275._can_fish() and f275.gachette_a_bord(), "à l'ancre, la canne en main : on pêche (et la gâchette du casque pêche)")
	f275.press(true)
	_ok(str(f275.state) == "charge", "on arme, assis dans le bateau")
	f275.power = 1.0
	f275.press(false)
	_ok(str(f275.state) == "vol", "on lance")
	for k3_275 in range(40):
		if str(f275.state) == "attente":
			break
		await _att(0.1)
	_ok(str(f275.state) == "attente" and not f275.marea_ici.is_empty() and str(f275.marea_ici[0]) in ["large", "tombant"], "le flotteur est à l'eau, au-dessus des grands fonds (%s ; %s ; « %s »)" % [str(f275.marea_ici), str(f275.state), str(f275._say_text)])
	var total0_275: int = int(f275.stats["total"])
	f275.wait_clock = 0.0
	f275.nibble_clock = 5.0
	await _images(2)
	_ok(str(f275.state) == "touche", "ça mord (%s)" % str(f275.fish_id))
	f275.press(true)
	_ok(str(f275.state) == "combat", "ferré")
	f275.progress = 0.999
	f275.tension = 0.45
	f275.pull = 0.0
	f275.pull_clock = 5.0
	await _images(3)
	f275.press(false)
	_ok(str(f275.state) == "repos" and int(f275.stats["total"]) == total0_275 + 1, "pris, du bateau à l'ancre : %s" % str(f275.fish_id))
	# l'ancre levée : la ligne remonte
	f275.press(true)
	f275.power = 0.6
	f275.press(false)
	for k4_275 in range(40):
		if str(f275.state) == "attente":
			break
		await _att(0.1)
	b275.drive(0.05, 1.0, 0.0)
	await _images(3)
	_ok(not b275.ancre and str(f275.state) == "repos", "la barre en avant lève l'ancre ; la ligne lancée remonte")

	# --- la traîne
	inventory_v28.add("plume_traine", 2)
	f275.choisir_appat("plume_traine")
	b275.speed = 0.0
	f275.press(true)
	f275.press(false)
	_ok(str(f275.state) == "repos", "arrêté, sans ancre : pas de traîne (« %s »)" % str(f275._say_text))
	b275.speed = 2.5
	_ok(f275.gachette_a_bord(), "à l'allure de la traîne, la gâchette du casque pêche")
	f275.press(true)
	f275.press(false)
	_ok(str(f275.state) == "traine" and f275.en_traine, "en avançant doucement, un leurre au bout : la traîne")
	var t275: float = 0.0
	while t275 < 4.5:
		b275.speed = 2.5
		f275.wait_clock = 60.0
		await _images(1)
		t275 += get_process_delta_time()
	var derriere275: float = (b275.hull.global_position - f275.target).dot(b275.forward())
	_ok(derriere275 > 18.0 and str(f275.state) == "traine", "le leurre file à %.0f m derrière le bateau" % derriere275)
	# trop vite : rien ne mord
	f275.wait_clock = 0.4
	var t2_275: float = 0.0
	while t2_275 < 1.2:
		b275.speed = 7.5
		await _images(1)
		t2_275 += get_process_delta_time()
	_ok(str(f275.state) == "traine" and f275.wait_clock > 0.35, "trop vite, le leurre saute : ça ne mord pas")
	# la touche, le combat : les gaz coupés, le poisson tire le bateau
	f275.wait_clock = 0.0
	for k5_275 in range(30):
		b275.speed = 2.5
		await _images(1)
		if str(f275.state) == "touche":
			break
	_ok(str(f275.state) == "touche" and PE275.ESPECES.has(str(f275.fish_id)), "le moulinet crie : %s" % str(f275.fish_id))
	f275.press(true)
	f275.press(false)
	_ok(str(f275.state) == "combat" and b275.frein_peche, "ferré : les gaz sont coupés")
	var v0_275: float = b275.speed
	for k6_275 in range(10):
		b275.drive(0.05, 1.0, 0.0)
	_ok(b275.speed < v0_275, "pendant le combat, la barre ne relance pas le bateau (%.1f → %.1f m/s)" % [v0_275, b275.speed])
	b275.speed = 0.0
	var h0_275: Vector3 = b275.hull.global_position
	var pas275: float = 0.0
	for k7_275 in range(40):
		pas275 += b275.remorquer(f275._bobber.global_position, 1.5, 0.05)
	_ok(pas275 > 1.0 and b275.hull.global_position.distance_to(h0_275) > 1.0, "un gros poisson tire le bateau (%.1f m)" % b275.hull.global_position.distance_to(h0_275))
	var tr0_275: int = int(f275.stats.get("traine", 0))
	f275.progress = 0.999
	f275.tension = 0.45
	f275.pull = 0.0
	f275.pull_clock = 5.0
	f275.held = true
	await _images(3)
	f275.held = false
	_ok(str(f275.state) == "repos" and int(f275.stats.get("traine", 0)) == tr0_275 + 1 and not f275.en_traine and not b275.frein_peche, "pris à la traîne ; les gaz reviennent")

	# --- les chasses du large
	var ch275: Node3D = ma275.chasses
	_ok(ch275 != null and ch275.visible, "les chasses du large existent")
	var ici275: Vector3 = b275.hull.global_position + b275.forward() * 80.0
	ch275.forcer(ici275)
	var c0_275: Dictionary = ch275.chasses[ch275.chasses.size() - 1]
	await _att(1.0)
	var o0_275: Vector3 = (c0_275["oiseaux"][0] as Dictionary)["p"]
	await _att(0.6)
	var o1_275: Vector3 = (c0_275["oiseaux"][0] as Dictionary)["p"]
	var hauts275: int = 0
	for o275 in c0_275["oiseaux"]:
		if float((o275 as Dictionary)["p"].y) > ma275.MER + 2.0:
			hauts275 += 1
	_ok((c0_275["oiseaux"] as Array).size() == 9 and o0_275.distance_to(o1_275) > 0.5 and hauts275 >= 5, "neuf oiseaux tournent au-dessus du banc (%d en l'air)" % hauts275)
	_ok(ch275.dans(c0_275["pos"]) and not ch275.dans((c0_275["pos"] as Vector3) + Vector3(60, 0, 0)), "une ligne dans la chasse, ou à côté")
	_ok(f275._mult_chasse(c0_275["pos"]) > 2.0, "dans la chasse, ça mord trois fois plus vite")
	for k8_275 in range(6):
		ch275.prise(c0_275["pos"])
	_ok(float(c0_275["vie"]) <= 10.0, "après quelques prises, le banc plonge")
	temps_v56.set_hour(23.0)
	_ok(not ch275._de_jour(), "pas de chasse la nuit")
	temps_v56.set_hour(11.0)

	# --- la sauvegarde, le carnet
	b275.speed = 0.0
	_ok(b275.jeter_ancre(), "on rejette l'ancre")
	var sv275: Dictionary = b275.serialize()
	b275.lever_ancre()
	b275.load_data(sv275)
	_ok(bool(sv275.get("ancre", false)) and b275.ancre, "la sauvegarde garde le bateau à l'ancre")
	var fs275: Dictionary = f275.serialize()
	f275.load_data({})
	f275.load_data(fs275)
	_ok(int(f275.stats.get("traine", 0)) == tr0_275 + 1, "et les prises à la traîne")
	var txt275: String = PE275.texte_carnet(self)
	_ok(txt275.contains("En bateau") and txt275.contains("À la traîne") and txt275.contains("chasse"), "le carnet de pêche : en bateau, la traîne, les chasses")

	# --- les textes sont traduits
	var lg275 = load("res://scripts/langue_v104.gd")
	var sans275: Array = []
	for code275 in ["en", "es"]:
		lg275.choisir(code275, false)
		for t275b in [str(inventory_v28.ITEMS["plume_traine"]["name"]), str(inventory_v28.ITEMS["plume_traine"]["desc"]), "En bateau", "Tu lèves l'ancre.",
				"Tu laisses filer le leurre derrière le bateau. Garde une allure douce…", "Trop vite pour la traîne : ralentis.",
				"Des oiseaux plongent au large : une chasse ! Le banc est dessous : ça va mordre."]:
			if lg275.t(t275b) == t275b:
				sans275.append("%s:%s" % [code275, t275b.left(30)])
	lg275.choisir("fr", false)
	_ok(sans275.is_empty(), "les textes de la pêche en bateau sont traduits %s" % str(sans275.slice(0, 6)))

	# --- retour au ponton
	b275.lever_ancre()
	b275.moor(0)
	await _att(0.3)
	_leave_boat_v29()
	await _att(0.5)
	inventory_v28.equip_item("")
	pl275.testeur_marea_v268(false)
	await _att(0.5)
