## V261 : la capitale des Blobs. Autour de Haute-Gelée, trois îles-quartiers (les Bulles, le Marché, les
## Artisans), chacune reliée par un pont : leur sol porte (et rien d'invisible au-delà du bord), leur balustrade
## arrête, les ponts portent et ont leurs garde-corps, on traverse un pont à pied ; dix-huit maisons où l'on
## entre, trois ateliers, la Halle et ses six étals ; dix-huit habitants de plus (leurs marchandises existent,
## les trois objets neufs ont leur image et leur modèle) ; qui tombe d'un quartier est rattrapé ; les nuages ne
## traversent ni un quartier ni un pont ; les bulles de la fontaine montent ; la construction reste par morceaux ;
## les textes neufs sont traduits en anglais et en espagnol.
const NOM := "95_ysmara_capitale"
const Q261 := preload("res://scripts/planete_v222/quartiers_v261.gd")
const Inv261 := preload("res://scripts/inventory_v28.gd")
const Langue261 := preload("res://scripts/langue_v104.gd")


func _pas261(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _rayon261(a: Vector3, b: Vector3) -> Dictionary:
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(a, b, 1)
	var sauf: Array = []
	if pc_body != null:
		sauf.append(pc_body.get_rid())
	if vr_body != null:
		sauf.append(vr_body.get_rid())
	q.exclude = sauf
	return space.intersect_ray(q)


func _entrer261(i: int) -> bool:
	maisons_v81.enter(i)
	await _att(0.3)
	for k in range(60):
		if not maisons_v81.busy:
			break
		await _att(0.1)
	return maisons_v81.inside and maisons_v81.room != null and is_instance_valid(maisons_v81.room)


func _sortir261() -> void:
	maisons_v81.leave()
	await _att(0.3)
	for k in range(60):
		if not maisons_v81.busy:
			break
		await _att(0.1)


func _serie() -> void:
	var ys261: Node3D = planete_v222
	ys261.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	temps_v56.set_hour(11.0)
	var bl261: Node3D = ys261.blobs
	bl261.load_data({"visite": true})
	bl261.tous_nes()
	await _att(0.5)
	var il261: Node3D = bl261.ville
	var qu261: Node3D = il261.quartiers_v261
	_ok(qu261 != null and qu261.centres.size() == 3 and qu261.ponts.size() == 3, "trois îles-quartiers, trois ponts")
	# le sol des quartiers porte ; au-delà du bord, rien ; la balustrade arrête
	var sols261: int = 0
	var vides261: int = 0
	var arrets261: int = 0
	var essais261: int = 0
	for qi261 in range(Q261.QUARTIERS.size()):
		var q261: Array = Q261.QUARTIERS[qi261]
		var id261: String = q261[0]
		var c261: Vector3 = qu261.centres[id261]
		var rp261: Vector3 = il261.points[id261 + "_rond_3"]
		var h261: Dictionary = _rayon261(rp261 + Vector3.UP * 3.0, rp261 - Vector3.UP * 3.0)
		if not h261.is_empty() and absf((h261.position as Vector3).y - c261.y) < 0.1:
			sols261 += 1
		var b0_261: float = float(q261[2]) + PI
		var dv261 := Vector3(cos(b0_261 + PI * 0.5), 0, sin(b0_261 + PI * 0.5))
		var pv261: Vector3 = c261 + dv261 * (Q261.bord_q(qi261, b0_261 + PI * 0.5) + 4.0)
		if _rayon261(pv261 + Vector3.UP * 3.0, pv261 - Vector3.UP * 40.0).is_empty():
			vides261 += 1
		for k261 in range(8):
			var b261: float = b0_261 + 0.6 + k261 * (TAU - 1.2) / 7.0
			var d261 := Vector3(cos(b261), 0, sin(b261))
			var r261: float = Q261.bord_q(qi261, b261)
			essais261 += 1
			if not _rayon261(c261 + d261 * (r261 - 7.0) + Vector3.UP, c261 + d261 * (r261 + 3.0) + Vector3.UP).is_empty():
				arrets261 += 1
	_ok(sols261 == 3, "le sol de chaque quartier porte, à sa hauteur (%d / 3)" % sols261)
	_ok(vides261 == 3, "au-delà du bord d'un quartier, rien ne porte (%d / 3)" % vides261)
	_ok(arrets261 == essais261, "la balustrade des quartiers fait le tour : %d / %d directions arrêtées avant le vide" % [arrets261, essais261])
	# les ponts : le tablier porte, les garde-corps arrêtent, rien d'invisible à côté
	var tabliers261: int = 0
	var gardes261: int = 0
	var cotes261: int = 0
	for id2_261 in qu261.ponts:
		var a261: Vector3 = qu261.ponts[id2_261][0]
		var e261: Vector3 = qu261.ponts[id2_261][1]
		var u261: Vector3 = Vector3(e261.x - a261.x, 0, e261.z - a261.z).normalized()
		var x261: Vector3 = u261.cross(Vector3.UP).normalized()
		for t261 in [0.1, 0.3, 0.5, 0.7, 0.9]:
			var tb261: Vector3 = qu261.tablier(id2_261, t261)
			var ht261: Dictionary = _rayon261(tb261 + Vector3.UP * 2.0, tb261 - Vector3.UP * 2.0)
			if not ht261.is_empty() and absf((ht261.position as Vector3).y - tb261.y) < 0.15:
				tabliers261 += 1
		var mid261: Vector3 = qu261.tablier(id2_261, 0.5) + Vector3.UP
		for s261 in [-1.0, 1.0]:
			if not _rayon261(mid261, mid261 + x261 * (Q261.PONT_L + 1.0) * s261).is_empty():
				gardes261 += 1
			var cote261: Vector3 = qu261.tablier(id2_261, 0.35) + x261 * 7.0 * s261
			if _rayon261(cote261 + Vector3.UP, cote261 - Vector3.UP * 40.0).is_empty():
				cotes261 += 1
	_ok(tabliers261 == 15, "le tablier des trois ponts porte, à la hauteur dessinée (%d / 15)" % tabliers261)
	_ok(gardes261 == 6, "les garde-corps arrêtent, des deux côtés de chaque pont (%d / 6)" % gardes261)
	_ok(cotes261 == 6, "à côté d'un pont, c'est le vide (rien d'invisible ne porte : %d / 6)" % cotes261)
	# on traverse le Pont du Marché à pied
	var qm261: Array = Q261.QUARTIERS[1]
	var am261: float = qm261[2]
	var cm261: Vector3 = qu261.centres["marche"]
	var um261 := Vector3(cos(am261), 0, sin(am261))
	place_player_v35(il261.A(am261, il261.bord(am261) - 9.0, 0.3), um261)
	await _att(0.6)
	var y_min261: float = INF
	var arrive261: bool = false
	for k2_261 in range(40):
		place_player_v35(_pos() + Vector3.UP * 0.05, (cm261 - _pos()).normalized() * Vector3(1, 0, 1))
		await _pas261(4)
		_touche(KEY_Z, true)
		_touche(KEY_W, true)
		await _pas261(45)
		_touche(KEY_Z, false)
		_touche(KEY_W, false)
		y_min261 = minf(y_min261, _pos().y)
		if Vector2(_pos().x - cm261.x, _pos().z - cm261.z).length() < Q261.bord_q(1, am261 + PI) - 6.0:
			arrive261 = true
			break
	await _pas261(20)
	_ok(arrive261 and absf(_pos().y - cm261.y) < 0.6 and y_min261 > cm261.y - 1.5, "on traverse le Pont du Marché à pied, sans tomber (arrivé : %s, à %.2f m de l'herbe du quartier)" % [str(arrive261), _pos().y - cm261.y])
	_ok(bool(bl261.sur_ile) and il261.contains(_pos()) and "Marché" in str(bl261.place_name(_pos())), "sur le quartier : « %s »" % str(bl261.place_name(_pos())))
	# qui tombe d'un quartier est rattrapé, et reposé sur un quartier ou un pont
	await _att(1.0)
	place_player_v35(cm261 + Vector3(0, -40.0, 0) + um261 * 70.0, um261)
	await _att(0.8)
	_ok(il261.contains(_pos()) and il261.sur_sol(_pos()) and "nuage" in str(message.text), "tombé d'un quartier : un nuage le rattrape (%s)" % str(bl261.place_name(_pos())))
	# les maisons, les ateliers, la Halle
	_ok(il261.maisons.size() == 30 and il261.portes_v257.size() == 7, "trente maisons, sept boutiques et ateliers sur l'île et ses quartiers")
	var portes261: int = 0
	for nom261 in Q261.MAISONS_BULLES + Q261.MAISONS_MARCHE + Q261.MAISONS_ARTISANS:
		if il261.points.has("porte_" + str(nom261)) and bl261.by_id.has(str(nom261)):
			portes261 += 1
	_ok(portes261 == 18, "dix-huit maisons dans les quartiers, chacune à son habitant (%d / 18)" % portes261)
	var etals261: int = 0
	for k3_261 in range(6):
		if il261.spots.has("marche_etal_%d" % (k3_261 + 1)):
			var sp261: Vector3 = (il261.spots["marche_etal_%d" % (k3_261 + 1)] as Dictionary)["pos"]
			var fa261: Vector3 = (il261.spots["marche_etal_%d" % (k3_261 + 1)] as Dictionary)["face"]
			var lo261: Vector3 = Vector3(fa261.z, 0.0, -fa261.x) * 1.0
			var es261: Dictionary = _rayon261(sp261 + lo261 + Vector3(0, 2.0, 0), sp261 + lo261 - Vector3(0, 2.0, 0))
			var co261: Dictionary = _rayon261(sp261 + fa261 * 1.3 + Vector3(0, 2.0, 0), sp261 + fa261 * 1.3 - Vector3(0, 2.0, 0))
			var h_es261: float = (float((es261["position"] as Vector3).y) - cm261.y) if not es261.is_empty() else -1.0
			var h_co261: float = (float((co261["position"] as Vector3).y) - cm261.y) if not co261.is_empty() else -1.0
			# l'estrade porte le marchand ; son visage (0,6 de sa hauteur, un Blob d'au moins 1,05 m) passe le comptoir
			if Vector2(sp261.x - cm261.x, sp261.z - cm261.z).length() < Q261.HALLE_L and h_es261 > 0.25 and h_es261 < 0.35 and h_co261 > 0.6 and h_es261 + 0.6 * 1.05 > h_co261:
				etals261 += 1
			else:
				print("NOTE étal %d : estrade %.2f m, comptoir %.2f m" % [k3_261 + 1, h_es261, h_co261])
	_ok(etals261 == 6, "les six étals de la Halle de la Gelée ont leur marchand, sur son estrade, le visage au-dessus du comptoir (%d / 6)" % etals261)
	maisons_v81.collect()
	var ip261: int = -1
	for i261 in range(maisons_v81.portes.size()):
		if (maisons_v81.portes[i261]["door"] as Vector3).distance_to(il261.points["porte_praline"]) < 0.6:
			ip261 = i261
	_ok(ip261 >= 0, "la porte de Dame Praline est notée")
	if ip261 >= 0:
		var dedans261: bool = await _entrer261(ip261)
		_ok(dedans261 and str(maisons_v81.scenario) == "chez", "on entre chez Dame Praline (histoire : %s)" % str(maisons_v81.scenario))
		await _sortir261()
		_ok(not maisons_v81.inside and il261.contains(_pos()), "on ressort devant sa porte, sur le Quartier des Bulles")
	var ia261: int = -1
	for i2_261 in range(maisons_v81.portes.size()):
		if str(maisons_v81.portes[i2_261].get("proprio", "")) == "gelatine":
			ia261 = i2_261
	_ok(ia261 >= 0 and str(maisons_v81.portes[ia261].get("metier", "")) == "fabrique", "la Gelière royale : on y entre (une fabrique)")
	# les habitants et ce qu'ils vendent
	# (V262 : et les quatre habitants des monuments)
	_ok(bl261.habitants.size() == 36, "trente-six Blobs dans la capitale (%d, V263 : le maître des jeux)" % bl261.habitants.size())
	var inconnus261: Array = []
	var Cap261 = load("res://scripts/pnj/blobs_capitale_v261.gd")
	for f261 in Cap261._all():
		var bq261: Dictionary = f261.get("boutique", {})
		for sens261 in ["vend", "achete"]:
			for o261 in bq261.get(sens261, {}):
				if not Inv261.ITEMS.has(str(o261)):
					inconnus261.append(str(o261))
	_ok(inconnus261.is_empty(), "tout ce que vendent et achètent les marchands existe %s" % str(inconnus261))
	var objets261: int = 0
	for o2_261 in ["gelee_royale", "bonbon_nuage", "bulle_souvenir"]:
		var md261: Node3D = inventory_v28.make_model(o2_261)
		if Inv261.ITEMS.has(o2_261) and inventory_v28._icons.has(o2_261) and md261 != null and md261.get_child_count() > 0:
			objets261 += 1
		if md261 != null:
			md261.queue_free()
	_ok(objets261 == 3, "la gelée royale, le bonbon de nuage, la bulle-souvenir : leur image et leur modèle (%d / 3)" % objets261)
	# les nuages ne traversent ni un quartier, ni un pont
	var traverse261: int = 0
	for n261 in il261.nuages:
		var mn261: MeshInstance3D = n261
		var pn261: Vector3 = mn261.global_position
		var s261: float = mn261.scale.y
		for q2_261 in Q261.QUARTIERS:
			var cq261: Vector3 = qu261.centres[q2_261[0]]
			if Vector2(pn261.x - cq261.x, pn261.z - cq261.z).length() < s261 * 0.8 + float(q2_261[4]) and pn261.y + s261 * 0.5 > cq261.y - 3.0:
				traverse261 += 1
	_ok(traverse261 == 0, "aucun nuage ne traverse un quartier (%d)" % traverse261)
	# les bulles de la fontaine montent
	place_player_v35(qu261.fontaine + Vector3(0, 0.3, 9.0), Vector3(0, 0, -1))
	await _att(0.5)
	var b261: MeshInstance3D = qu261._bulles[0][0]
	var p0_261: Vector3 = b261.position
	await _att(1.0)
	_ok(b261.position.distance_to(p0_261) > 0.2, "les bulles de la fontaine montent (%.2f m en une seconde)" % b261.position.distance_to(p0_261))
	# la construction : par morceaux
	var pire261: Array = ["", 0.0]
	for e261 in il261.etapes_ms:
		if float(e261[1]) > float(pire261[1]):
			pire261 = e261
	print("NOTE Haute-Gelée (avec les quartiers) : le plus long morceau %s, %.0f ms" % [str(pire261[0]), float(pire261[1])])
	_ok(float(pire261[1]) < 60.0, "la capitale se construit par morceaux (le plus long : %s, %.0f ms)" % [str(pire261[0]), float(pire261[1])])
	# en anglais et en espagnol
	Langue261.choisir("en", false)
	await _images(2)
	var en1_261: String = Langue261.t("Haute-Gelée, le Quartier du Marché")
	var en2_261: String = Langue261.t("Oh ! Un public ! Enfin. Dame Praline, première voix de la cour pendant quarante saisons. Vous avez peut-être entendu parler de mon contre-ut ? Non ? On l'entendait jusqu'au Dessous, pourtant.")
	_ok(en1_261 == "Haute-Gelée, the Market Quarter" and en2_261.begins_with("Oh! An audience!"), "en anglais : « %s » / « %s »" % [en1_261, en2_261.left(40)])
	Langue261.choisir("es", false)
	await _images(2)
	var es1_261: String = Langue261.t("Pot de gelée royale")
	var es2_261: String = Langue261.t("La Gelière royale")
	_ok(es1_261 == "Tarro de jalea real" and es2_261 == "La Fábrica Real de Jalea", "en espagnol : « %s » / « %s »" % [es1_261, es2_261])
	Langue261.choisir("fr", false)
	await _images(2)
	bl261.load_data({})
	ys261.load_data({})
	await _att(0.5)
