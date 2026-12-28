## V278 : Lagon-Clair se peuple (gens.gd PLANS["lagon_clair"], villages.gd _vie_lagon, ondins_habitants_v270.gd).
## Huit Ondins y naissent ; leurs lieux existent (les nattes du Grand Faré sont des bancs, les deux étals du
## marché, le bord du Faré, les pontons) ; à 10 h chacun est à son poste ; on parle à Natte et on lui achète un
## chapeau de palme ; les trois objets neufs ont leur modèle ; le journal dit « Maréa, Lagon-Clair » ; à 21 h,
## la Veillée sous le Faré ; à 2 h, ils dorment chez eux ; les textes sont traduits.
const NOM := "96_marea_lagon"
const IDS278 := ["anemone_ma", "pagaie_ma", "natte_ma", "corallie_ma", "tortue_ma", "ecaille_ma", "conque_ma", "huitre_ma"]


func _serie() -> void:
	var pl278: Node3D = planete_v222
	pl278.testeur_marea_v268(true)
	await _att(1.5)
	var ma278: Node3D = pl278.eau
	var ge278: Node3D = ma278.gens
	var t278: float = 0.0
	while ge278.en_attente() > 0 and t278 < 6.0:
		await _att(0.1)
		t278 += 0.1
	var V278 = load("res://scripts/planete_v268/villages.gd")
	var iv278: int = -1
	for i278 in range(V278.VILLAGES.size()):
		if str(V278.VILLAGES[i278]["id"]) == "lagon_clair":
			iv278 = i278
	_ok(iv278 >= 0, "Lagon-Clair est un village de Maréa")
	var xf278: Transform3D = (ma278.villages.noeuds[iv278] as Node3D).global_transform
	var lc278: Array = []
	for id278 in IDS278:
		if ge278.by_id.has(id278):
			lc278.append(ge278.by_id[id278])
	_ok(lc278.size() == 8, "huit Ondins vivent à Lagon-Clair (%d)" % lc278.size())
	_ok(ge278.habitants.size() == 21, "vingt et un Ondins sur Maréa : treize à Grand-Ponton, huit à Lagon-Clair (%d)" % ge278.habitants.size())

	# --- les lieux : les nattes du Faré (on s'y assied juste), les étals, les pontons
	var Bancs278 = load("res://scripts/pnj/bancs_v183.gd")
	var nattes278: int = 0
	for q278 in range(5):
		var sp278: Dictionary = ge278.spot("lagon_clair:fare_%d" % (q278 + 1))
		if not sp278.is_empty() and not Bancs278.sous(sp278["pos"]).is_empty():
			nattes278 += 1
	_ok(nattes278 == 5, "les cinq nattes du Grand Faré sont des places assises (%d)" % nattes278)
	var lieux278: Array = []
	for nom278 in ["etal_natte", "etal_ecaille", "bord_1", "bord_2", "chantier", "parc_perles", "nasses", "ponton_o", "ponton_e", "fare_chef", "veillee_1", "veillee_2", "veillee_3"]:
		if ge278.spot("lagon_clair:" + nom278).is_empty():
			lieux278.append(nom278)
	_ok(lieux278.is_empty(), "les étals, le bord du Faré, le chantier, le parc à perles, les nasses, la veillée %s" % str(lieux278))
	var portes278: Array = []
	for h0 in lc278:
		if not ge278.points.has(str(h0.profile.get("maison", ""))):
			portes278.append(str(h0.profile["id"]))
	_ok(portes278.is_empty(), "chacun a sa porte de bungalow %s" % str(portes278))
	# (le Grand Faré : le chemin vers la lampe ne traverse ni un poteau ni une natte)
	var space278 := get_world_3d().direct_space_state
	var c278: Vector3 = xf278 * Vector3(0.0, 1.0, 0.0)
	var bloque278: Array = []
	for k278 in ["fr_1", "fr_2", "fr_4", "fr_7", "fa_3", "ec_out", "na_out"]:
		var pk278: Vector3 = ge278.points.get("lagon_clair:" + k278, Vector3.ZERO)
		var q278 := PhysicsRayQueryParameters3D.create(pk278 + Vector3.UP * 0.3, pk278 + Vector3.DOWN * 0.6, 1)
		if space278.intersect_ray(q278).is_empty():
			bloque278.append(k278 + " (dans l'eau)")
	_ok(bloque278.is_empty(), "les points du Faré sont sur les planches %s" % str(bloque278))

	# --- 10 h : chacun à son poste
	place_player_v35(xf278 * Vector3(0.0, 1.1, -14.0), (c278 - xf278 * Vector3(0.0, 1.0, -14.0)).normalized())
	await _att(1.0)
	var heure278: float = float(temps_v56.hour)
	var gele278: bool = bool(temps_v56.frozen)
	temps_v56.frozen = true
	temps_v56.set_hour(10.0)
	for h1 in lc278:
		h1._start_slot(h1._slot_now(), true)
	Engine.time_scale = 4.0
	await _att(40.0)
	Engine.time_scale = 1.0
	var postes278: Dictionary = {"anemone_ma": "fare_chef", "pagaie_ma": "chantier", "natte_ma": "etal_natte", "corallie_ma": "bord_1", "tortue_ma": "nasses", "ecaille_ma": "etal_ecaille", "conque_ma": "bord_2", "huitre_ma": "parc_perles"}
	var loin278: Array = []
	for id2 in postes278:
		var hh278: Node3D = ge278.by_id.get(id2, null)
		var sp2: Dictionary = ge278.spot("lagon_clair:" + str(postes278[id2]))
		if hh278 == null or sp2.is_empty():
			loin278.append(id2)
			continue
		var d278: float = Vector2(hh278.global_position.x - (sp2["pos"] as Vector3).x, hh278.global_position.z - (sp2["pos"] as Vector3).z).length()
		if not (hh278.get("_flane") as Array).is_empty() and d278 < 14.0:
			continue                                      # (elle flâne à deux pas, elle revient)
		if d278 > 1.6 or absf(hh278.global_position.y - (sp2["pos"] as Vector3).y) > 0.7:
			loin278.append("%s à %.1f m (y %.2f)" % [id2, d278, hh278.global_position.y])
	_ok(loin278.is_empty(), "à 10 h, chacun à son poste (le Faré, les étals, le bord, le chantier, le parc à perles, les nasses) %s" % str(loin278))
	var tortue278: Node3D = ge278.by_id.get("tortue_ma", null)
	if tortue278 != null:
		_ok(str(tortue278.get("pose")) == "assis" or str(tortue278.current_anim).contains("sit"), "Vieux Tortue est assis sur sa caisse, près des nasses (%s)" % str(tortue278.current_anim))

	# --- on parle à Natte ; on lui achète un chapeau de palme
	var natte278: Node3D = ge278.by_id.get("natte_ma", null)
	if natte278 != null:
		var f278: Vector3 = -natte278.global_transform.basis.z
		f278.y = 0.0
		place_player_v35(natte278.global_position + f278.normalized() * 2.0 + Vector3.UP * 0.1, -f278)
		await _att(0.6)
		inventory_v28.add("piece", 60)
		var p0_278: int = int(inventory_v28.count("piece"))
		_talk_v31(natte278)
		await _att(0.5)
		_ok(dialogue_v31.opened and dialogue_v31._text.text.strip_edges() != "", "on parle à Natte, la tisserande")
		_on_dialogue_choice_v31("achat:chapeau_palme")
		await _att(0.4)
		_ok(int(inventory_v28.count("chapeau_palme")) == 1 and int(inventory_v28.count("piece")) < p0_278, "on lui achète un chapeau de palme")
		_close_dialogue_v31()
		await _att(0.3)
		_ok(journal_v56.place_name(natte278.global_position) == "Maréa, Lagon-Clair", "le journal dit « Maréa, Lagon-Clair » (%s)" % journal_v56.place_name(natte278.global_position))
	var boutiques278: Array = []
	var modeles278: Array = []
	for h2 in lc278:
		if (h2.profile as Dictionary).has("boutique"):
			boutiques278.append(str(h2.profile["id"]))
			for it278 in (h2.profile["boutique"]["vend"] as Dictionary):
				if not inventory_v28.ITEMS.has(str(it278)):
					modeles278.append(str(it278) + " (inconnu)")
	for it2 in ["chapeau_palme", "panier_palme", "bouillon_algues"]:
		var m278: Node3D = inventory_v28.make_model(it2)
		if m278 == null or m278.get_child_count() < 2:
			modeles278.append(it2)
		if m278 != null:
			m278.free()
	_ok(boutiques278.size() == 3, "trois boutiques : Natte, Écaille, Huître %s" % str(boutiques278))
	_ok(modeles278.is_empty(), "le chapeau, le panier de palme, le bouillon d'algues ont leur modèle %s" % str(modeles278))

	# --- 21 h : la Veillée sous le Faré
	place_player_v35(xf278 * Vector3(0.0, 1.1, -14.0), (c278 - xf278 * Vector3(0.0, 1.0, -14.0)).normalized())
	await _att(0.5)
	temps_v56.set_hour(21.0)
	for h3 in lc278:
		h3._start_slot(h3._slot_now(), true)
	Engine.time_scale = 4.0
	await _att(40.0)
	Engine.time_scale = 1.0
	var veillee278: int = 0
	for h4 in lc278:
		if not bool(h4.hidden_home) and Vector2(h4.global_position.x - c278.x, h4.global_position.z - c278.z).length() < 6.5:
			veillee278 += 1
	_ok(veillee278 >= 7, "à 21 h, la Veillée sous le Grand Faré : %d Ondins autour de la lampe" % veillee278)

	# --- 2 h : chez soi
	temps_v56.set_hour(2.0)
	for h5 in lc278:
		h5._start_slot(h5._slot_now(), true)
	Engine.time_scale = 4.0
	await _att(60.0)
	Engine.time_scale = 1.0
	var dorment278: int = 0
	for h6 in lc278:
		if bool(h6.hidden_home):
			dorment278 += 1
	_ok(dorment278 >= 7, "à 2 h, ils dorment dans leurs bungalows (%d)" % dorment278)
	temps_v56.set_hour(heure278)
	temps_v56.frozen = gele278

	# --- les textes sont traduits
	var lg278 = load("res://scripts/langue_v104.gd")
	var textes278: Array = []
	for h7 in lc278:
		textes278.append(str(h7.profile["titre"]))
		for cle278 in ["accueil", "humeur", "lui", "ile", "rumeur", "interpelle"]:
			for r278 in h7.profile["repliques"].get(cle278, []):
				textes278.append(str(r278["t"]))
	for it3 in ["chapeau_palme", "panier_palme", "bouillon_algues"]:
		textes278.append(str(inventory_v28.ITEMS[it3]["name"]))
		textes278.append(str(inventory_v28.ITEMS[it3]["desc"]))
	var manque278: Array = []
	for code278 in ["en", "es"]:
		lg278.choisir(code278, false)
		for tx278 in textes278:
			if lg278.t(tx278) == tx278:
				manque278.append("%s : %s" % [code278, str(tx278).left(40)])
	lg278.choisir("fr", false)
	_ok(manque278.is_empty(), "les répliques de Lagon-Clair et les objets neufs sont traduits %s" % str(manque278.slice(0, 6)))

	pl278.testeur_marea_v268(false)
	await _att(0.5)
	inventory_v28.remove("chapeau_palme", 1)
