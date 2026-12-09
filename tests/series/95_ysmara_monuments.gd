## V262 : les monuments de Haute-Gelée. L'avenue des Processions (quatorze rois d'or sur leurs socles, l'Arche
## des Quatorze, qu'on passe sans se cogner) ; l'Opéra de la Gelée (ses murs arrêtent, on y entre à pied, la
## scène et ses rampes portent, le parterre a ses places) ; le musée de la dynastie (on y entre, quatorze
## portraits, quatre vitrines, la Grande Toile) ; l'Académie royale (on y entre, on passe du vestibule à la
## bibliothèque) et son observatoire (la rampe en spirale porte, son garde-corps arrête, on la monte à pied
## jusqu'à la terrasse) ; les noms des lieux ; ce qui se lit (les plaques, les vitrines, la lunette, de jour et
## de nuit) ; les quatre habitants des monuments, leurs places et ce qu'ils vendent ; deux objets neufs ; pas
## d'arbre dans un monument ; la construction reste par morceaux ; les textes en anglais et en espagnol.
const NOM := "95_ysmara_monuments"
const Mon262 := preload("res://scripts/planete_v222/monuments_v262.gd")
const Inv262 := preload("res://scripts/inventory_v28.gd")
const Langue262 := preload("res://scripts/langue_v104.gd")


func _pas262(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _rayon262(a: Vector3, b: Vector3) -> Dictionary:
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(a, b, 1)
	var sauf: Array = []
	if pc_body != null:
		sauf.append(pc_body.get_rid())
	if vr_body != null:
		sauf.append(vr_body.get_rid())
	q.exclude = sauf
	return space.intersect_ray(q)


## Marcher vers « cible » (en se retournant vers elle à chaque pas) ; vrai si l'on y arrive (à « pres » m).
func _marcher262(cible: Vector3, pres: float, pas_max: int, images: int = 30) -> bool:
	for k in range(pas_max):
		var d: Vector3 = cible - _pos()
		d.y = 0.0
		if d.length() < pres:
			return true
		place_player_v35(_pos() + Vector3.UP * 0.05, d.normalized())
		await _pas262(3)
		_touche(KEY_Z, true)
		_touche(KEY_W, true)
		await _pas262(images)
		_touche(KEY_Z, false)
		_touche(KEY_W, false)
	var d2: Vector3 = cible - _pos()
	d2.y = 0.0
	return d2.length() < pres


func _serie() -> void:
	var ys262: Node3D = planete_v222
	ys262.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	temps_v56.set_hour(11.0)
	var bl262: Node3D = ys262.blobs
	bl262.load_data({"visite": true})
	bl262.tous_nes()
	await _att(0.5)
	var il262: Node3D = bl262.ville
	var mo262: Node3D = il262.monuments_v262
	_ok(mo262 != null and mo262.statues.size() == 15 and mo262.portraits.size() == 14 and mo262.vitrines.size() == 4 and mo262.toiles.size() == 2,
		"les monuments : 14 rois sur l'avenue et Gloup Ier au musée, 14 portraits, 4 vitrines, la Grande Toile en deux morceaux")
	# l'avenue : chaque socle arrête ; sous l'Arche, on passe ; les piliers de l'Arche arrêtent
	var socles262: int = 0
	for st262 in mo262.statues:
		if int(st262[1]) == 100:
			continue
		var lire262: Vector3 = st262[0]
		var vers262: Vector3 = Vector3(il262.centre.x, lire262.y, lire262.z) - lire262
		var pied262: Vector3 = lire262 - vers262.normalized() * 1.9
		if not _rayon262(lire262 + Vector3.UP * 1.0, pied262 + Vector3.UP * 1.0).is_empty():
			socles262 += 1
	_ok(socles262 == 14, "les quatorze socles des rois arrêtent (%d / 14)" % socles262)
	var ar262: Vector3 = mo262.arche
	var libre262: bool = _rayon262(ar262 + Vector3(0.5, 1.5, -8.0), ar262 + Vector3(0.5, 1.5, 4.0)).is_empty()
	var piliers262: int = 0
	for s262 in [-1.0, 1.0]:
		if not _rayon262(ar262 + Vector3(s262 * 4.0, 1.5, 0), ar262 + Vector3(s262 * 10.0, 1.5, 0)).is_empty():
			piliers262 += 1
	_ok(libre262 and piliers262 == 2, "sous l'Arche des Quatorze on passe (libre : %s), ses deux piliers arrêtent (%d / 2)" % [str(libre262), piliers262])
	place_player_v35(il262.W(0.5, 104.0, 0.3), Vector3(0, 0, 1))
	await _att(0.5)
	_ok("Processions" in str(bl262.place_name(_pos())), "sur l'avenue : « %s »" % str(bl262.place_name(_pos())))
	# l'Opéra : les murs arrêtent ; on entre à pied par la porte ; la scène et ses rampes portent
	var op262: Vector3 = mo262.opera
	var fop262: Vector3 = mo262.f_op
	var rop262 := Vector3(fop262.z, 0, -fop262.x)
	var murs262: int = 0
	for k262 in range(8):
		var phi262: float = PI * 0.25 + k262 * (PI * 1.5) / 7.0
		var d262: Vector3 = rop262 * sin(phi262) + fop262 * cos(phi262)
		var h262: Dictionary = _rayon262(op262 + Vector3.UP * 2.6 + d262 * 8.0, op262 + Vector3.UP * 2.6 + d262 * (Mon262.R_OP + 2.0))
		if not h262.is_empty():
			murs262 += 1
	_ok(murs262 == 8, "les murs de l'Opéra arrêtent (%d / 8 directions)" % murs262)
	place_player_v35(op262 + fop262 * (Mon262.R_OP + 7.0) + Vector3.UP * 0.3, -fop262)
	await _att(0.5)
	var entre_op262: bool = await _marcher262(op262 + fop262 * 6.0, 1.4, 14)
	await _pas262(20)
	_ok(entre_op262 and mo262.dans_opera(_pos()) and "Opéra" in str(bl262.place_name(_pos())), "on entre dans l'Opéra à pied : « %s »" % str(bl262.place_name(_pos())))
	var sc262: Dictionary = _rayon262(op262 - fop262 * 8.0 + Vector3.UP * 4.0, op262 - fop262 * 8.0 - Vector3.UP * 1.0)
	var rp262: Vector3 = op262 + rop262 * 10.3 + fop262 * ((-1.2 + Mon262.SCENE_Z) * 0.5)
	var ra262: Dictionary = _rayon262(rp262 + Vector3.UP * 3.0, rp262 - Vector3.UP * 1.0)
	var h_sc262: float = (float((sc262["position"] as Vector3).y) - op262.y) if not sc262.is_empty() else -9.0
	var h_ra262: float = (float((ra262["position"] as Vector3).y) - op262.y) if not ra262.is_empty() else -9.0
	_ok(absf(h_sc262 - Mon262.SCENE_H) < 0.08 and absf(h_ra262 - Mon262.SCENE_H * 0.5) < 0.2, "la scène porte (%.2f m), sa rampe aussi, à mi-hauteur (%.2f m)" % [h_sc262, h_ra262])
	place_player_v35(op262 - fop262 * 8.0 + Vector3.UP * (Mon262.SCENE_H + 0.3), fop262)
	await _att(0.8)
	_ok(absf(_pos().y - op262.y - Mon262.SCENE_H) < 0.3, "debout sur la scène (%.2f m)" % (_pos().y - op262.y))
	var places_op262: int = 0
	for k2_262 in range(6):
		if il262.spots.has("opera_fauteuil_%d" % (k2_262 + 1)):
			places_op262 += 1
	_ok(places_op262 == 6 and il262.spots.has("opera_scene") and il262.spots.has("opera_fosse"), "le parterre a ses six places, la scène et la fosse les leurs (%d)" % places_op262)
	# le musée : on y entre, ses murs arrêtent
	var mu262: Vector3 = mo262.musee
	var fmu262: Vector3 = mo262.f_mu
	place_player_v35(mu262 + fmu262 * (Mon262.D_MU + 6.0) + Vector3.UP * 0.3, -fmu262)
	await _att(0.5)
	var entre_mu262: bool = await _marcher262(mu262 + fmu262 * 2.0, 1.4, 12)
	await _pas262(20)
	_ok(entre_mu262 and mo262.dans_musee(_pos()) and "musée" in str(bl262.place_name(_pos())), "on entre au musée de la dynastie : « %s »" % str(bl262.place_name(_pos())))
	var dos262: Dictionary = _rayon262(mu262 + Vector3.UP * 2.0, mu262 - fmu262 * (Mon262.D_MU + 2.0) + Vector3.UP * 2.0)
	_ok(not dos262.is_empty(), "le mur du fond du musée arrête")
	# l'Académie : on y entre, on passe du vestibule à la bibliothèque
	var ac262: Vector3 = mo262.academie
	var fac262: Vector3 = mo262.f_ac
	var rac262 := Vector3(fac262.z, 0, -fac262.x)
	place_player_v35(ac262 + fac262 * (Mon262.D_AC + 6.0) + Vector3.UP * 0.3, -fac262)
	await _att(0.5)
	var entre_ac262: bool = await _marcher262(ac262 + fac262 * 0.5, 1.2, 12)
	var biblio262: bool = false
	if entre_ac262:
		biblio262 = await _marcher262(ac262 - rac262 * 5.0 - fac262 * 2.0, 1.2, 12)
	await _pas262(20)
	_ok(entre_ac262 and biblio262 and mo262.dans_academie(_pos()) and "Académie" in str(bl262.place_name(_pos())), "on entre à l'Académie royale, on passe à la bibliothèque : « %s »" % str(bl262.place_name(_pos())))
	# l'observatoire : la rampe porte, son garde-corps arrête ; on la monte à pied jusqu'à la terrasse
	var to262: Vector3 = mo262.tour
	var milieu262: float = (Mon262.RAMPE_IN + Mon262.RAMPE_OUT) * 0.5
	var portes262: int = 0
	var gardes262: int = 0
	for k3_262 in range(8):
		var u262: float = 0.08 + k3_262 * 0.12
		var pr262: Vector3 = mo262._rampe_point(u262, milieu262)
		var hr262: Dictionary = _rayon262(pr262 + Vector3.UP * 2.0, pr262 - Vector3.UP * 1.0)
		if not hr262.is_empty() and absf(float((hr262["position"] as Vector3).y) - pr262.y) < 0.25:
			portes262 += 1
		var dehors262: Vector3 = Vector3(pr262.x - to262.x, 0, pr262.z - to262.z).normalized()
		if not _rayon262(pr262 + Vector3.UP * 0.8, pr262 + Vector3.UP * 0.8 + dehors262 * 3.0).is_empty():
			gardes262 += 1
	_ok(portes262 == 8 and gardes262 == 8, "la rampe de l'observatoire porte (%d / 8), son garde-corps arrête (%d / 8)" % [portes262, gardes262])
	place_player_v35(mo262._rampe_point(0.0, milieu262) + fac262 * 2.5 + Vector3.UP * 0.3, -fac262)
	await _att(0.5)
	var u_haut262: float = 0.0
	for k4_262 in range(130):
		var u_ici262: float = clampf((_pos().y - to262.y) / Mon262.H_TOUR, 0.0, 1.0)
		u_haut262 = maxf(u_haut262, u_ici262)
		if u_ici262 > 0.97:
			break
		var cible262: Vector3 = mo262._rampe_point(minf(1.0, u_ici262 + 0.045), milieu262)
		var d4_262: Vector3 = cible262 - _pos()
		d4_262.y = 0.0
		place_player_v35(_pos() + Vector3.UP * 0.05, d4_262.normalized())
		await _pas262(3)
		_touche(KEY_Z, true)
		_touche(KEY_W, true)
		await _pas262(22)
		_touche(KEY_Z, false)
		_touche(KEY_W, false)
	# (le bout de la rampe, puis vers le milieu de la tour : la terrasse)
	var bout262: bool = await _marcher262(mo262.rampe_haut, 0.7, 8, 12)
	var en_haut262: bool = bout262 and _pos().y > to262.y + Mon262.H_TOUR - 0.4
	_ok(en_haut262, "on monte la rampe à pied jusqu'en haut (%.1f m sur %.0f)" % [_pos().y - to262.y, Mon262.H_TOUR])
	var terrasse262: Vector3 = il262.points["obs_terrasse"]
	var sur_t262: bool = await _marcher262(terrasse262, 0.9, 8, 12)
	await _pas262(20)
	_ok(sur_t262 and absf(_pos().y - to262.y - Mon262.H_TOUR) < 0.4 and "observatoire" in str(bl262.place_name(_pos())), "sur la terrasse de l'observatoire : « %s » (%.2f m)" % [str(bl262.place_name(_pos())), _pos().y - to262.y])
	# ce qui se lit
	var dj262: Node = donjon_v35
	var compte262: Dictionary = {}
	for it262 in dj262._interactions:
		var id262: String = str(it262.get("id", ""))
		for pre262 in ["blobs_statue_roi_", "blobs_cartel_", "blobs_vitrine_", "blobs_toile_", "blobs_livre_"]:
			if id262.begins_with(pre262):
				compte262[pre262] = int(compte262.get(pre262, 0)) + 1
		if id262 in ["blobs_scene_opera", "blobs_tableau", "blobs_carte_ysmara", "blobs_lunette", "blobs_arche"]:
			compte262[id262] = 1
	_ok(int(compte262.get("blobs_statue_roi_", 0)) == 15 and int(compte262.get("blobs_cartel_", 0)) == 14 and int(compte262.get("blobs_vitrine_", 0)) == 4
		and int(compte262.get("blobs_toile_", 0)) == 2 and int(compte262.get("blobs_livre_", 0)) == mo262.livres.size() and compte262.size() == 10,
		"tout se lit : les socles, les plaques, les vitrines, la Grande Toile, les livres, la scène, le tableau, la carte, la lunette, l'arche %s" % str(compte262))
	temps_v56.set_hour(22.0)
	bl262.grande_lunette()
	await _att(0.2)
	var nuit262: String = str(message.text)
	temps_v56.set_hour(11.0)
	bl262.grande_lunette()
	await _att(0.2)
	var jour262: String = str(message.text)
	_ok("point bleu" in nuit262 and "soleils" in jour262, "la grande lunette : la nuit, un petit point bleu ; le jour, les deux soleils")
	temps_v56.set_hour(20.5)
	bl262.scene_opera()
	await _att(0.2)
	_ok("Praline chante" in str(message.text), "le soir, à l'Opéra : « %s »" % str(message.text).left(50))
	temps_v56.set_hour(11.0)
	# les habitants des monuments
	_ok(bl262.habitants.size() == 35 and bl262.by_id.has("calisson") and bl262.by_id.has("bergamote") and bl262.by_id.has("nonnette") and bl262.by_id.has("anis"),
		"trente-cinq Blobs : le conservateur, la doyenne, le directeur de l'Opéra, la cartographe (%d)" % bl262.habitants.size())
	var soir262: Array = []
	for qui262 in [["praline", 21.0, "opera_scene"], ["guimauve", 21.0, "opera_scene_2"], ["dragee", 22.0, "observatoire"], ["fondant", 10.0, "musee_toile"], ["nonnette", 21.0, "opera_fosse"]]:
		var f262: Dictionary = (bl262.by_id[qui262[0]] as Node).profile
		for ag262 in f262["agenda"]:
			if float(ag262[0]) <= float(qui262[1]) and float(qui262[1]) < float(ag262[1]) and str(ag262[2]) == str(qui262[2]):
				soir262.append(qui262[0])
	_ok(soir262.size() == 5, "Dame Praline et Guimauve sur scène le soir, Dragée à la coupole, Fondant devant sa toile, Maître Nonnette à la fosse %s" % str(soir262))
	var inconnus262: Array = []
	var Mo262 = load("res://scripts/pnj/blobs_monuments_v262.gd")
	for fm262 in Mo262._all():
		var bq262: Dictionary = fm262.get("boutique", {})
		for sens262 in ["vend", "achete"]:
			for o262 in bq262.get(sens262, {}):
				if not Inv262.ITEMS.has(str(o262)):
					inconnus262.append(str(o262))
	_ok(inconnus262.is_empty(), "ce que vendent et achètent les habitants des monuments existe %s" % str(inconnus262))
	var objets262: int = 0
	for o2_262 in ["catalogue_dynastie", "carte_ciel"]:
		var md262: Node3D = inventory_v28.make_model(o2_262)
		if Inv262.ITEMS.has(o2_262) and inventory_v28._icons.has(o2_262) and md262 != null and md262.get_child_count() > 0:
			objets262 += 1
		if md262 != null:
			md262.queue_free()
	_ok(objets262 == 2, "le catalogue du musée, la carte du ciel : leur image et leur modèle (%d / 2)" % objets262)
	# pas d'arbre dans un monument ; la construction par morceaux
	var dedans262: int = 0
	for ar2_262 in il262._arbres:
		if not mo262.libre_ile(ar2_262[0], 0.0):
			dedans262 += 1
	_ok(dedans262 == 0, "aucun arbre dans un monument ni sur l'avenue (%d)" % dedans262)
	var pire262: Array = ["", 0.0]
	for e262 in il262.etapes_ms:
		if float(e262[1]) > float(pire262[1]):
			pire262 = e262
	_ok(float(pire262[1]) < 60.0, "Haute-Gelée se construit toujours par morceaux (le plus long : %s, %.0f ms)" % [str(pire262[0]), float(pire262[1])])
	# en anglais et en espagnol
	Langue262.choisir("en", false)
	await _images(2)
	var en1_262: String = Langue262.t("Haute-Gelée, l'Opéra de la Gelée")
	var en2_262: String = Langue262.t("Sur le socle : « Gloup IV, le Navigateur ». Son portrait est au musée de la dynastie, juste à côté.")
	_ok(en1_262 == "Haute-Gelée, the Jelly Opera" and en2_262.begins_with("On the plinth: “Gloup IV, the Navigator”"), "en anglais : « %s » / « %s »" % [en1_262, en2_262.left(44)])
	Langue262.choisir("es", false)
	await _images(2)
	var es1_262: String = Langue262.t("Carte du ciel d'Ysmara")
	var es2_262: String = Langue262.t("E : regarder dans la grande lunette")
	_ok(es1_262 == "Mapa del cielo de Ysmara" and es2_262 == "E: mirar por el gran anteojo", "en espagnol : « %s » / « %s »" % [es1_262, es2_262])
	Langue262.choisir("fr", false)
	await _images(2)
	bl262.load_data({})
