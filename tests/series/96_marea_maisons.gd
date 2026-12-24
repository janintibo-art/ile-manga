## V271 : on entre dans toutes les maisons de Maréa (planete_v268/maisons_marea.gd). Une fois les Ondins nés,
## chaque maison des dix villages et chacun des trois phares a sa porte au registre des maisons (posée sur un
## plancher, devant un mur) ; les douze Ondins de Grand-Ponton y retrouvent la leur ; devant une porte,
## « E : entrer » ; chez Varech, la nuit, c'est lui qui nous reçoit (un Ondin, ses nageoires) ; dedans, on
## reste sur Maréa, son soleil n'éclaire pas la pièce, le journal dit le village ; la trappe à la mer (et son
## coquillage) ; on ressort devant sa porte. Dans chaque village, une maison : les murs du village, les gens
## sont des Ondins, tous adultes ; un phare aussi. Les textes sont traduits.
const NOM := "96_marea_maisons"


func _serie() -> void:
	var pl271: Node3D = planete_v222
	pl271.testeur_marea_v268(true)
	await _att(1.5)
	var ma271: Node3D = pl271.eau
	_ok(str(pl271.lieu) == "eau" and ma271.construite, "sur Maréa (mode testeur)")
	var ge271: Node3D = ma271.gens
	var t271: float = 0.0
	while (ge271.en_attente() > 0 or int(ma271.portes_notees) == 0) and t271 < 6.0:
		await _att(0.1)
		t271 += 0.1
	var vi271: Node3D = ma271.villages
	var attendu271: int = 0
	for inf271 in vi271.infos:
		attendu271 += (inf271.get("maisons", []) as Array).size() + (inf271.get("phares", []) as Array).size()
	var kit271 = load("res://scripts/azur_kit_v56.gd")
	var marea271: Array = []
	for e271 in kit271.PORTES_V81:
		if bool((e271 as Dictionary).get("marea", false)):
			marea271.append(e271)
	_ok(attendu271 > 100 and int(ma271.portes_notees) == attendu271 and marea271.size() == attendu271,
		"chaque maison et chaque phare de Maréa a sa porte (%d / %d)" % [marea271.size(), attendu271])
	var villages_vus271: Dictionary = {}
	for e2_271 in marea271:
		villages_vus271[str(e2_271["village"])] = true
	_ok(villages_vus271.size() == 10, "dans les dix villages (%d)" % villages_vus271.size())
	maisons_v81.collect()

	# --- chaque porte : sur un plancher, devant un mur
	var space271 := get_world_3d().direct_space_state
	var dans_leau271: Array = []
	var sans_mur271: Array = []
	for e3_271 in marea271:
		var d271: Vector3 = e3_271["door"]
		var o271: Vector3 = e3_271["out"]
		var q271 := PhysicsRayQueryParameters3D.create(d271 + Vector3.UP * 1.0, d271 + Vector3.DOWN * 1.5, 1)
		var h271: Dictionary = space271.intersect_ray(q271)
		if h271.is_empty() or absf((h271["position"] as Vector3).y - d271.y) > 0.4:
			dans_leau271.append("%s %s" % [str(e3_271["village"]), str(d271.round())])
		var q2_271 := PhysicsRayQueryParameters3D.create(d271 + Vector3.UP * 1.2, d271 + Vector3.UP * 1.2 - o271 * 2.2, 1)
		var h2_271: Dictionary = space271.intersect_ray(q2_271)
		if h2_271.is_empty():
			sans_mur271.append("%s %s" % [str(e3_271["village"]), str(d271.round())])
	_ok(dans_leau271.is_empty(), "chaque porte est posée sur un plancher %s" % str(dans_leau271.slice(0, 5)))
	_ok(sans_mur271.is_empty(), "et devant le mur de sa maison %s" % str(sans_mur271.slice(0, 5)))

	# --- les Ondins de Grand-Ponton et de Lagon-Clair ont chacun la leur
	var chez271: Dictionary = {}
	for p271 in maisons_v81.portes:
		if bool(p271.get("marea", false)) and str(p271.get("owner", "")) != "":
			chez271[str(p271["owner"])] = p271
	_ok(chez271.size() == 21, "les vingt et un Ondins (treize à Grand-Ponton, huit à Lagon-Clair depuis la V278) ont chacun leur maison (%d)" % chez271.size())
	_ok(chez271.has("balise_ma") and str((chez271["balise_ma"] as Dictionary).get("genre", "")) == "phare", "Vieux Balise habite son phare")

	# --- la nuit, chez Varech
	var heure271: float = float(temps_v56.hour)
	var gele271: bool = bool(temps_v56.frozen)
	temps_v56.frozen = true
	temps_v56.set_hour(2.0)
	for h3_271 in ge271.habitants:
		h3_271._start_slot(h3_271._slot_now(), true)
	var varech271: Node3D = ge271.by_id.get("varech_ma", null)
	Engine.time_scale = 4.0
	var t2_271: float = 0.0
	while varech271 != null and not bool(varech271.hidden_home) and t2_271 < 90.0:
		await _att(1.0)
		t2_271 += 1.0
	Engine.time_scale = 1.0
	_ok(varech271 != null and bool(varech271.hidden_home), "à 2 h, Varech dort chez lui")
	var pv271: Dictionary = chez271.get("varech_ma", {})
	if not pv271.is_empty():
		place_player_v35((pv271["door"] as Vector3) + (pv271["out"] as Vector3) * 0.6 + Vector3.UP * 0.1, -(pv271["out"] as Vector3))
		await _att(0.8)
		_ok((maisons_v81._it_door["pos"] as Vector3).distance_to(pv271["door"]) < 0.01 and str(maisons_v81._it_door["text"]).contains("Varech"),
			"devant sa porte : « %s »" % str(maisons_v81._it_door["text"]))
		var coq271: int = inventory_v28.count("coquillage")
		maisons_v81.enter_nearest()
		await _att(2.0)
		_ok(maisons_v81.inside and str(maisons_v81.scenario) == "chez", "on entre chez Varech (%s)" % str(maisons_v81.scenario))
		_ok(str(pl271.lieu) == "eau", "on est toujours sur Maréa")
		_ok(str(maisons_v81.R.style) == "marea", "une maison de Maréa (%s)" % str(maisons_v81.R.style))
		var lui271: Node = null
		for f271 in maisons_v81.people:
			if is_instance_valid(f271) and str((f271.npc.profile as Dictionary).get("id", "")) == "varech_ma":
				lui271 = f271
		_ok(lui271 != null, "Varech est là, chez lui")
		await _att(1.5)
		if lui271 != null:
			_ok(lui271.npc.find_child("Nageoires_ondin", true, false) != null, "avec ses nageoires (un Ondin, pas un homme de chez nous)")
		_ok(not ma271.ciel.soleil.visible and not ma271.ciel.lune.visible, "le soleil et la lune de Maréa n'éclairent pas la pièce")
		_ok(journal_v56.place_name(_pos()) == "Maréa, Grand-Ponton", "le journal dit « %s »" % journal_v56.place_name(_pos()))
		var trappe271: Dictionary = {}
		for it271 in maisons_v81._its:
			if str(it271["text"]) == "E : regarder par la trappe":
				trappe271 = it271
		_ok(not trappe271.is_empty(), "la trappe à la mer, dans le plancher")
		if not trappe271.is_empty():
			(trappe271["call"] as Callable).call()
			await _att(1.5)
			_ok(inventory_v28.count("coquillage") == coq271 + 1, "et sur un barreau de l'échelle, un coquillage")
			_ok(_pos().y < -200.0 and pied_ok_v176(_pos()), "on a le droit d'être là")
		maisons_v81.leave()
		await _att(2.0)
		_ok(not maisons_v81.inside and str(pl271.lieu) == "eau", "on ressort, toujours sur Maréa")
		_ok(_pos().distance_to(pv271["door"]) < 1.2, "devant la porte de Varech (%.1f m)" % _pos().distance_to(pv271["door"]))
		await _att(0.5)
		_ok(ma271.ciel.soleil.visible or ma271.ciel.lune.visible, "dehors, le ciel de Maréa éclaire de nouveau")
	temps_v56.set_hour(11.0)

	# --- dans chaque village, une maison (et un phare)
	var histoires271: Array = ["famille", "bouteille", "aquarium", "fou_rire", "mamie", "musicien", "famille", "dispute", "chats", "famille"]
	var mauvais271: Array = []
	var pas_ondins271: Array = []
	var enfants271: Array = []
	var murs271: Dictionary = {}
	var gens271: int = 0
	var ordre271: Array = []
	for iv271 in range(10):
		var id271: String = str(load("res://scripts/planete_v268/villages.gd").VILLAGES[iv271]["id"])
		for p2_271 in maisons_v81.portes:
			if str(p2_271.get("village", "")) == id271 and str(p2_271.get("owner", "")) == "" and str(p2_271.get("genre", "")) != "phare":
				ordre271.append(p2_271)
				break
	for p3_271 in maisons_v81.portes:
		if str(p3_271.get("village", "")) == "tourne_phare" and str(p3_271.get("genre", "")) == "phare":
			ordre271.append(p3_271)
	for k271 in range(ordre271.size()):
		var e4_271: Dictionary = ordre271[k271]
		place_player_v35((e4_271["door"] as Vector3) + (e4_271["out"] as Vector3) * 0.6 + Vector3.UP * 0.1, -(e4_271["out"] as Vector3))
		await _att(0.6)
		maisons_v81.force_scenario = histoires271[k271 % histoires271.size()]
		maisons_v81.enter(maisons_v81.portes.find(e4_271))
		await _att(2.2)
		if not maisons_v81.inside or maisons_v81.R == null:
			mauvais271.append(str(e4_271["village"]))
			continue
		murs271[str(e4_271["genre"])] = str((maisons_v81.R.pal["mur"] as Array)[0])
		for f2_271 in maisons_v81.people:
			if not is_instance_valid(f2_271):
				continue
			gens271 += 1
			var pr271: Dictionary = f2_271.npc.profile
			if not pr271.has("ondin"):
				pas_ondins271.append("%s : %s" % [str(e4_271["village"]), str(pr271.get("id", ""))])
			var nom271: String = str(f2_271.npc.display_name)
			var corps271: String = str(pr271.get("corps", ""))
			var i271: int = int(corps271.get_slice("_", corps271.get_slice_count("_") - 1)) if corps271.begins_with("f81_") else 0
			if nom271.begins_with("Petit") or nom271.begins_with("P'tit") or (corps271.begins_with("f81_") and load("res://scripts/pnj/maisons_habitants_v81.gd").role_de(i271) in ["garcon", "fille"]):
				enfants271.append("%s : %s" % [str(e4_271["village"]), nom271])
		maisons_v81.leave()
		await _att(2.0)
	maisons_v81.force_scenario = ""
	_ok(mauvais271.is_empty() and ordre271.size() == 11, "on entre dans une maison de chaque village, et dans le phare de Tourne-Phare (%d) %s" % [ordre271.size(), str(mauvais271)])
	_ok(gens271 >= 8 and pas_ondins271.is_empty(), "les gens dans les maisons sont des Ondins (%d) %s" % [gens271, str(pas_ondins271.slice(0, 4))])
	_ok(enfants271.is_empty(), "tous adultes %s" % str(enfants271.slice(0, 4)))
	_ok(str(murs271.get("lagon", "")).contains("bambou") or str(murs271.get("lagon", "")).contains("natte"), "à Lagon-Clair, des murs de bambou ou de natte (%s)" % str(murs271.get("lagon", "")))
	_ok(str(murs271.get("roseaux", "")).contains("paille"), "aux Roselières, de la paille tressée")
	_ok(murs271.has("phare"), "dans le phare : la chaux (%s)" % str(murs271.get("phare", "")))
	_ok(str(pl271.lieu) == "eau", "toujours sur Maréa")
	temps_v56.set_hour(heure271)
	temps_v56.frozen = gele271

	# --- les textes sont traduits
	var M271 = load("res://scripts/planete_v268/maisons_marea.gd")
	var Sc271 = load("res://scripts/maisons_scenes_v81.gd")
	var textes271: Array = M271.TRAPPE + ["E : regarder par la trappe", "Sur un barreau de l'échelle, un coquillage :", Sc271.plat("marea")]
	var manque271: Array = []
	var lg271 = load("res://scripts/langue_v104.gd")
	for code271 in ["en", "es"]:
		lg271.choisir(code271, false)
		for tx271 in textes271:
			if lg271.t(str(tx271)) == str(tx271):
				manque271.append("%s : %s" % [code271, str(tx271).left(40)])
	lg271.choisir("fr", false)
	_ok(manque271.is_empty(), "les textes des maisons de Maréa sont traduits %s" % str(manque271.slice(0, 6)))

	# --- retour chez nous
	place_player_v35(Vector3(0.0, 3.0, 0.0), Vector3.FORWARD)
	await _att(1.0)
	_ok(str(pl271.lieu) == "terre", "de retour chez nous")
	pl271.load_data({})
