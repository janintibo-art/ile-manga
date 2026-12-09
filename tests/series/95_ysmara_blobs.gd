## V257 : Haute-Gelée, l'île du royaume des Blobs, qui flotte à 430 m au-dessus du cratère des Arrivées
## d'Ysmara. Elle se construit avec Ysmara (l'herbe, la montagne renversée, la place et sa fontaine, les trois
## rigoles et leurs cascades, douze maisons en goutte, quatre boutiques, le palais fermé, le cercle de lumière,
## trois belvédères, la balustrade) ; ses douze Dignitaires (tous adultes, sans squelette : un corps en goutte)
## naissent et vivent sur l'île ; leurs agendas ne nomment que des places qui existent, tout se rejoint par les
## chemins ; le cercle du cratère monte à l'île, son jumeau redescend ; on tient debout là-haut ; la
## balustrade arrête ; qui tombe est rattrapé ; on remarque l'île d'en bas ; la sauvegarde.
const NOM := "95_ysmara_blobs"


func _serie() -> void:
	var ys257: Node3D = planete_v222
	ys257.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	var bl257: Node3D = ys257.blobs
	_ok(str(ys257.lieu) == "ysmara" and bl257 != null and bl257.ville != null and bl257.ville.construite, "sur Ysmara, Haute-Gelée est construite")
	var il257: Node3D = bl257.ville
	var c257: Vector3 = il257.centre
	_ok(absf(c257.y - (ys257.CENTRE.y + 430.0)) < 0.01 and Vector2(c257.x - ys257.CENTRE.x, c257.z - ys257.CENTRE.z).distance_to(Vector2(-70, -150)) < 0.5, "elle flotte à 430 m au-dessus du cratère des Arrivées")
	# rien de l'île ne touche le sol d'Ysmara (elle flotte : la pointe de la montagne renversée reste en l'air)
	var sol_max257: float = -INF
	for k257 in range(48):
		var a257: float = TAU * k257 / 48.0
		for r257 in [0.0, 40.0, 90.0, 150.0]:
			sol_max257 = maxf(sol_max257, ys257.hauteur(c257.x + cos(a257) * r257, c257.z + sin(a257) * r257))
	_ok(c257.y - il257.FOND - sol_max257 > 150.0, "elle flotte : %.0f m entre la pointe de la roche et le plus haut du sol dessous" % (c257.y - il257.FOND - sol_max257))
	# (V261 : plus les trois quartiers : dix-huit maisons, trois ateliers ; trois îlots ont laissé leur place)
	_ok(il257.maisons.size() == 30 and il257.portes_v257.size() == 7 and il257.cascades.size() == 3 and il257.ilots.size() == 3, "trente maisons, quatre boutiques et trois ateliers, trois cascades, trois îlots autour")
	# les chemins : tout se rejoint depuis la place
	var vu257: Dictionary = {"place_0": true}
	var file257: Array = ["place_0"]
	while not file257.is_empty():
		var n257: String = file257.pop_front()
		for v257 in il257.graph.get(n257, []):
			if not vu257.has(v257):
				vu257[v257] = true
				file257.append(v257)
	_ok(vu257.size() == il257.points.size(), "tous les points de la ville se rejoignent par les chemins (%d / %d)" % [vu257.size(), il257.points.size()])
	# les Dignitaires : nés, sur l'île, des places qui existent
	bl257.tous_nes()
	var H257 = load("res://scripts/pnj/blobs_habitants_v257.gd")
	var fiches257: Array = H257.all_profiles()
	var manquantes257: Array = []
	for f257 in fiches257:
		for ag257 in f257["agenda"]:
			var lieux257: Array = ag257[2] if ag257[2] is Array else [ag257[2]]
			for l257 in lieux257:
				if str(l257) == "maison":
					if not il257.points.has(str(f257["maison"])):
						manquantes257.append(str(f257["maison"]))
				elif not il257.spots.has(str(l257)):
					manquantes257.append(str(l257))
	_ok(manquantes257.is_empty(), "les agendas ne nomment que des places de l'île %s" % str(manquantes257))
	# (V258 : et le roi Gloup XIV, sur son trône)
	# (V261 : et les dix-huit habitants des trois quartiers ; V262 : et les quatre des monuments)
	_ok(bl257.habitants.size() == 35 and bl257.by_id.has("gelon") and bl257.by_id.has("pectine") and bl257.by_id.has("glucose") and bl257.by_id.has("gloup") and bl257.by_id.has("cassonade"), "trente Dignitaires et le roi à Haute-Gelée (le Grand Chambellan, la confiseuse, le ministre, la marchande de fruits…)")
	var pe257: Node3D = bl257.by_id.get("pectine")
	_ok(pe257 != null and pe257.skel == null and pe257.anim == null and pe257.get("_corps_mi") != null and (pe257._corps_mi as MeshInstance3D).mesh != null, "un Dignitaire : un corps en goutte, sans squelette")
	# le cercle du cratère, l'interaction
	var dj257: Node = donjon_v35
	var ids257: Array = []
	for it257 in dj257._interactions:
		ids257.append(str(it257.get("id", "")))
	_ok("blobs_monter" in ids257 and "blobs_descendre" in ids257 and "blobs_grille" in ids257 and "blobs_longue_vue_0" in ids257, "le cercle de lumière (en bas, en haut), la grille du palais, les longues-vues")
	_ok(absf(bl257.cercle.y - ys257.hauteur(bl257.cercle.x, bl257.cercle.z)) < 0.05 and Vector2(bl257.cercle.x - ys257.CENTRE.x, bl257.cercle.z - ys257.CENTRE.z).length() < 45.0, "le cercle de lumière est posé au sol, dans le cratère, près du vaisseau")
	# on remarque l'île d'en bas
	place_player_v35(bl257.cercle + Vector3(0, 0.3, 8.0), Vector3(0, 0, -1))
	await _att(0.8)
	_ok(bool(bl257.vue) and "île flotte" in str(message.text), "d'en bas, on remarque l'île : « %s »" % str(message.text).left(60))
	# on monte
	await bl257.monter()
	await _att(1.5)
	var p257: Vector3 = _pos()
	_ok(p257.distance_to(il257.arrivee) < 1.6 and bool(bl257.visite) and bool(bl257.sur_ile), "le cercle de lumière monte à l'île : on arrive au cercle jumeau (à %.1f m)" % p257.distance_to(il257.arrivee))
	_ok(absf(p257.y - il257.arrivee.y) < 0.8, "on tient debout là-haut (%.2f m au-dessus de l'herbe)" % (p257.y - c257.y))
	_ok("Haute-Gelée" in str(message.text), "la première visite : « %s »" % str(message.text).left(60))
	# un Dignitaire vit sur l'île (pas 430 m plus bas)
	place_player_v35(il257.W(0, 30), Vector3(0, 0, -1))
	await _att(2.0)
	var sur257: int = 0
	for h257 in bl257.habitants:
		# (V261 : sur la grande île ou sur un quartier, plus bas de quelques mètres)
		if il257.contains((h257 as Node3D).global_position):
			sur257 += 1
	_ok(sur257 == 35, "les Dignitaires vivent sur l'île ou ses quartiers : %d / 35 (le roi, sur son trône)" % sur257)
	# la balustrade arrête (un rayon tiré vers le vide la rencontre)
	var esp257 := get_world_3d().direct_space_state
	var bloque257: int = 0
	for k2_257 in range(12):
		var a2_257: float = TAU * k2_257 / 12.0 + 0.13
		var r_b257: float = il257.bord(a2_257)
		var q257 := PhysicsRayQueryParameters3D.create(il257.A(a2_257, r_b257 - 6.0, 1.0), il257.A(a2_257, r_b257 + 3.0, 1.0))
		if not esp257.intersect_ray(q257).is_empty():
			bloque257 += 1
	_ok(bloque257 == 12, "la balustrade fait tout le tour : %d / 12 directions arrêtées avant le vide" % bloque257)
	# qui tombe est rattrapé
	place_player_v35(il257.W(0, 30), Vector3(0, 0, -1))
	await _att(0.6)
	place_player_v35(il257.A(0.3, il257.bord(0.3) + 25.0, -40.0), Vector3(0, 0, -1))
	await _att(0.8)
	var p2_257: Vector3 = _pos()
	_ok(il257.contains(p2_257) and absf(p2_257.y - c257.y) < 2.0 and "nuage" in str(message.text), "tombé de l'île : un nuage le rattrape et le repose sur l'herbe")
	# la grille, la statue, une longue-vue
	place_player_v35(il257.grille + Vector3(0, 0.1, 3.0), Vector3(0, 0, -1))
	await _att(0.4)
	bl257.grille()
	_ok("grille" in str(message.text), "la grille du palais est fermée : « %s »" % str(message.text).left(50))
	# on redescend
	place_player_v35(il257.arrivee, Vector3(0, 0, -1))
	await _att(0.4)
	await bl257.descendre()
	await _att(1.0)
	var p3_257: Vector3 = _pos()
	_ok(p3_257.distance_to(bl257.cercle) < 10.0 and not bool(bl257.sur_ile) and absf(p3_257.y - ys257.hauteur(p3_257.x, p3_257.z)) < 1.0, "le cercle jumeau redescend au cratère")
	# la construction : derrière l'éclair du saut, une étape à la fois
	var pire257: float = 0.0
	for e257 in ys257.etapes_ms:
		if str(e257[0]) in ["blobs_ville", "blobs_gens"]:
			pire257 = maxf(pire257, float(e257[2]))
	print("NOTE Haute-Gelée : la plus longue image de sa construction %.0f ms" % pire257)
	_ok(pire257 < 120.0, "sa construction se fait par morceaux (la plus longue image : %.0f ms)" % pire257)
	# la sauvegarde
	var sv257: Dictionary = ys257.serialize()
	_ok(bool((sv257.get("blobs", {}) as Dictionary).get("visite", false)) and bool((sv257.get("blobs", {}) as Dictionary).get("vue", false)), "la sauvegarde garde la visite et le premier regard")
	bl257.load_data({})
	_ok(not bool(bl257.visite) and int(bl257.montees) == 0, "une nouvelle partie : tout est à découvrir")
	bl257.load_data(sv257["blobs"])
	ys257.load_data({})
	await _att(0.5)
