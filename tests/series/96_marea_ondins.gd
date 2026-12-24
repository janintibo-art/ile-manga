## V270 : les Ondins, le peuple de la mer de Maréa (gens.gd, pnj_ondin_v270.gd, ondins_habitants_v270.gd). À
## Grand-Ponton : douze habitants naissent un par image (V278 : vingt et un, avec Lagon-Clair) ; leur plan de marche est sur les planches (sous chaque
## point et chaque bout de chemin, un plancher ; aucun chemin ne traverse une maison, un pilier ou un
## comptoir) ; chacun a sa porte et ses lieux ; ils ont leurs nageoires et leurs ouïes ; à 10 h chacun est à son
## poste (la criée, la gargote, le guichet des navettes, le phare…) ; à 21 h, la Veillée des Deux Lunes autour de
## la lanterne ; à 2 h, presque tous dorment chez eux ; on leur parle ; les boutiques ; le journal dit le
## village ; les textes sont traduits.
const NOM := "96_marea_ondins"


func _serie() -> void:
	var pl270: Node3D = planete_v222
	pl270.testeur_marea_v268(true)
	await _att(1.5)
	var ma270: Node3D = pl270.eau
	_ok(str(pl270.lieu) == "eau" and ma270.construite and ma270.gens != null, "sur Maréa (mode testeur)")
	var ge270: Node3D = ma270.gens
	var t270: float = 0.0
	while ge270.en_attente() > 0 and t270 < 5.0:
		await _att(0.1)
		t270 += 0.1
	_ok(ge270.habitants.size() == 21, "vingt et un Ondins sur Maréa : treize à Grand-Ponton (V274 : avec Hameçon), huit à Lagon-Clair (V278) (%d)" % ge270.habitants.size())
	var dans270: int = 0
	for h270 in ge270.habitants:
		if npcs_v31.has(h270):
			dans270 += 1
	_ok(dans270 == 21, "ils sont parmi les habitants du jeu (on leur parle, on les sauve)")

	# --- le plan de marche : sur les planches, sans traverser un mur
	var space270 := get_world_3d().direct_space_state
	var dans_leau270: Array = []
	for k270 in ge270.points:
		var p270: Vector3 = ge270.points[k270]
		var q270 := PhysicsRayQueryParameters3D.create(p270 + Vector3.UP * 1.5, p270 + Vector3.DOWN * 2.0, 1)
		var hit270: Dictionary = space270.intersect_ray(q270)
		if hit270.is_empty() or absf((hit270["position"] as Vector3).y - p270.y) > 0.45:
			dans_leau270.append(str(k270))
	_ok(dans_leau270.is_empty(), "chaque point du plan est posé sur un plancher %s" % str(dans_leau270.slice(0, 6)))
	var trous270: Array = []
	var murs270: Array = []
	for a270 in ge270.graph:
		for b270 in ge270.graph[a270]:
			if str(b270) < str(a270):
				continue
			var pa270: Vector3 = ge270.points[a270]
			var pb270: Vector3 = ge270.points[b270]
			var n270: int = maxi(1, int(pa270.distance_to(pb270) / 0.5))
			for i270 in range(1, n270):
				var m270: Vector3 = pa270.lerp(pb270, float(i270) / n270)
				var q2_270 := PhysicsRayQueryParameters3D.create(m270 + Vector3.UP * 1.5, m270 + Vector3.DOWN * 2.0, 1)
				var h2_270: Dictionary = space270.intersect_ray(q2_270)
				if h2_270.is_empty() or absf((h2_270["position"] as Vector3).y - m270.y) > 0.45:
					trous270.append("%s-%s" % [str(a270).get_slice(":", 1), str(b270).get_slice(":", 1)])
					break
			var q3_270 := PhysicsRayQueryParameters3D.create(pa270 + Vector3.UP * 1.2, pb270 + Vector3.UP * 1.2, 1)
			var h3_270: Dictionary = space270.intersect_ray(q3_270)
			# (les habitants eux-mêmes, debout à leur place, ne comptent pas)
			if not h3_270.is_empty() and h3_270["collider"] is StaticBody3D and not _est_habitant270(h3_270["collider"]):
				murs270.append("%s-%s" % [str(a270).get_slice(":", 1), str(b270).get_slice(":", 1)])
	_ok(trous270.is_empty(), "aucun bout de chemin ne passe au-dessus de l'eau %s" % str(trous270.slice(0, 8)))
	_ok(murs270.is_empty(), "aucun bout de chemin ne traverse une maison, un pilier, un comptoir %s" % str(murs270.slice(0, 8)))

	# --- chacun a sa porte et ses lieux
	var manque270: Array = []
	for h3 in ge270.habitants:
		var pr270: Dictionary = h3.profile
		if not ge270.points.has(str(pr270.get("maison", ""))):
			manque270.append("%s : maison %s" % [str(pr270["id"]), str(pr270.get("maison", ""))])
		for c270 in pr270.get("agenda", []):
			var ou270: Variant = c270[2]
			var liste270: Array = ou270 if ou270 is Array else [ou270]
			for s270 in liste270:
				if str(s270) != "maison" and ge270.spot(str(s270)).is_empty():
					manque270.append("%s : %s" % [str(pr270["id"]), str(s270)])
	_ok(manque270.is_empty(), "chaque Ondin a sa porte, et chaque lieu de son agenda existe %s" % str(manque270))

	# --- ce qui fait un Ondin
	var sans270: Array = []
	for h4 in ge270.habitants:
		if (h4 as Node).find_child("Nageoires_ondin", true, false) == null:
			sans270.append(str(h4.profile["id"]))
	_ok(sans270.is_empty(), "chacun a ses nageoires %s" % str(sans270))
	var ouies270: int = 0
	for h5 in ge270.habitants:
		if (h5 as Node).find_child("Ouies_ondin", true, false) != null:
			ouies270 += 1
	_ok(ouies270 == 21, "et ses ouïes (%d)" % ouies270)

	# --- la journée : chacun à son poste
	var heure270: float = float(temps_v56.hour)
	# (l'heure ne bouge pas pendant qu'on regarde : sinon, la nuit passe en trente secondes l'heure)
	var gele270: bool = bool(temps_v56.frozen)
	temps_v56.frozen = true
	temps_v56.set_hour(10.0)
	for h6 in ge270.habitants:
		h6._start_slot(h6._slot_now(), true)
	Engine.time_scale = 4.0
	await _att(60.0)
	Engine.time_scale = 1.0
	var postes270: Dictionary = {"varech_ma": "criee_1", "ecume_ma": "gargote", "corail_ma": "guichet", "nacre_ma": "capitainerie", "perle_ma": "criee_3", "lagune_ma": "banc_1", "merou_ma": "peche_1", "bigorneau_ma": "peche_2", "hamecon_ma": "peche_etal"}
	var loin270: Array = []
	for id270 in postes270:
		var hh270: Node3D = ge270.by_id.get(id270, null)
		var sp270: Dictionary = ge270.spot("grand_ponton:" + str(postes270[id270]))
		if hh270 == null or sp270.is_empty():
			loin270.append(id270)
			continue
		var d270: float = Vector2(hh270.global_position.x - (sp270["pos"] as Vector3).x, hh270.global_position.z - (sp270["pos"] as Vector3).z).length()
		if d270 > 1.6:
			loin270.append("%s à %.1f m" % [id270, d270])
	_ok(loin270.is_empty(), "à 10 h, chacun est à son poste (criée, gargote, guichet, capitainerie, banc, pontons, étal de pêche) %s" % str(loin270))
	var lagune270: Node3D = ge270.by_id.get("lagune_ma", null)
	if lagune270 != null:
		_ok(str(lagune270.get("pose")) == "assis" or str(lagune270.current_anim).contains("sit"), "Grand-mère Lagune est assise sur son banc (%s)" % str(lagune270.current_anim))
		_ok(absf(lagune270.global_position.y - 1.0) < 0.6, "et pas dans l'eau (y = %.2f)" % lagune270.global_position.y)

	# --- on leur parle ; les boutiques
	var varech270: Node3D = ge270.by_id.get("varech_ma", null)
	if varech270 != null:
		var f270: Vector3 = -varech270.global_transform.basis.z
		f270.y = 0.0
		place_player_v35(varech270.global_position + f270.normalized() * 1.5 + Vector3.UP * 0.1, -f270)
		await _att(0.6)
		_talk_v31(varech270)
		await _att(0.5)
		_ok(dialogue_v31.opened and dialogue_v31._text != null and dialogue_v31._text.text.strip_edges() != "", "on parle à Varech, le poissonnier")
		_ok(not varech270.brain.topics(_npc_ctx_v31()).is_empty(), "il a des sujets de conversation")
		_close_dialogue_v31()
		await _att(0.3)
	var boutiques270: Array = []
	for h7 in ge270.habitants:
		if (h7.profile as Dictionary).has("boutique"):
			boutiques270.append(str(h7.profile["id"]))
			for it270 in (h7.profile["boutique"]["vend"] as Dictionary):
				_ok(inventory_v28.ITEMS.has(str(it270)) and str(it270) != "hydromel", "%s vend %s (un objet du jeu, sans alcool)" % [str(h7.profile["id"]), str(it270)])
	_ok(boutiques270.size() == 7, "sept boutiques : la criée, la gargote, les perles, les articles de pêche (V274) ; à Lagon-Clair, Natte, Écaille, Huître (V278) %s" % str(boutiques270))
	_ok(journal_v56.place_name(varech270.global_position if varech270 != null else Vector3.ZERO) == "Maréa, Grand-Ponton", "le journal dit « Maréa, Grand-Ponton »")

	# --- le soir : la Veillée des Deux Lunes
	temps_v56.set_hour(21.0)
	for h8 in ge270.habitants:
		h8._start_slot(h8._slot_now(), true)
	Engine.time_scale = 4.0
	await _att(60.0)
	Engine.time_scale = 1.0
	var vl270: Vector3 = (ma270.villages.noeuds[0] as Node3D).global_transform * Vector3(-5.0, 1.0, 7.0)
	var veillee270: int = 0
	for h9 in ge270.habitants:
		if not bool(h9.hidden_home) and Vector2(h9.global_position.x - vl270.x, h9.global_position.z - vl270.z).length() < 8.0:
			veillee270 += 1
	_ok(ge270.veillee_on() and veillee270 >= 7, "à 21 h, la Veillée des Deux Lunes : %d Ondins autour de la lanterne" % veillee270)

	# --- la nuit : chez soi
	temps_v56.set_hour(2.0)
	for h10 in ge270.habitants:
		h10._start_slot(h10._slot_now(), true)
	Engine.time_scale = 4.0
	await _att(80.0)
	Engine.time_scale = 1.0
	var dorment270: int = 0
	for h11 in ge270.habitants:
		if bool(h11.hidden_home):
			dorment270 += 1
	_ok(dorment270 >= 17, "à 2 h, presque tous dorment chez eux (%d ; Vieux Balise veille au phare)" % dorment270)
	var balise270: Node3D = ge270.by_id.get("balise_ma", null)
	_ok(balise270 != null and not bool(balise270.hidden_home), "Vieux Balise veille au phare")
	temps_v56.set_hour(heure270)
	temps_v56.frozen = gele270

	# --- les textes sont traduits
	var manque2_270: Array = []
	var lg270 = load("res://scripts/langue_v104.gd")
	var exemples270: Array = []
	for h12 in ge270.habitants:
		var rep270: Dictionary = h12.profile["repliques"]
		exemples270.append(str(rep270["accueil"][0]["t"]))
		exemples270.append(str(rep270["ile"][0]["t"]))
	exemples270.append("Belle eau !")
	exemples270.append("Bon vent, Pied-Sec !")
	for code270 in ["en", "es"]:
		lg270.choisir(code270, false)
		for tx270 in exemples270:
			if lg270.t(tx270) == tx270:
				manque2_270.append("%s : %s" % [code270, str(tx270).left(40)])
	lg270.choisir("fr", false)
	_ok(manque2_270.is_empty(), "les répliques des Ondins sont traduites (anglais, espagnol) %s" % str(manque2_270.slice(0, 6)))

	# --- retour chez nous
	place_player_v35(Vector3(0.0, 3.0, 0.0), Vector3.FORWARD)
	await _att(1.0)
	_ok(str(pl270.lieu) == "terre", "de retour chez nous")
	pl270.load_data({})


func _est_habitant270(n270: Object) -> bool:
	var x270: Node = n270 as Node
	while x270 != null:
		if x270.is_in_group("pnj_v31"):
			return true
		x270 = x270.get_parent()
	return false
