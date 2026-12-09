## V264 : le royaume qui rayonne. Le Port des Nuages (au bord ouest de Haute-Gelée) et l'allée des Ambassades :
## les places et leurs noms ; fermé, il dort sous les ronces (elles ferment les passerelles, le tableau et le
## registre le disent) ; la quête du pot sans étiquette (Chantilly le confie, l'Aïeul Agaragar le reçoit et donne
## la page arrachée, le roi la lit à l'audience et rouvre le port) ; rouvert : les ronces s'en vont, six bulles à
## quai, trois dans le ciel, les drapeaux des peuples, les quatre ambassadeurs (chacun de son peuple, leur
## boutique), l'Amiral Nougat à la capitainerie, Pistache à son étal ; les trajets des bulles (au large de l'île,
## des quartiers, de Lunegarde, assez haut au-dessus du sol) ; un voyage pour Pogo-les-Glaces (on est porté, on se
## pose à côté de l'œil), pour Lunegarde (à côté de la gare de l'Ascenseur), le Grand Tour (retour au quai) ;
## ce qui se garde ; une autre partie referme le port ; deux objets neufs ; pas d'arbre sur le port ; la
## construction reste par morceaux ; l'anglais et l'espagnol.
const NOM := "95_ysmara_port"
const Port264 := preload("res://scripts/planete_v222/port_v264.gd")
const Amb264 := preload("res://scripts/pnj/blobs_port_v264.gd")
const Inv264 := preload("res://scripts/inventory_v28.gd")
const Langue264 := preload("res://scripts/langue_v104.gd")


func _jusqua264(cond: Callable, s: float) -> bool:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(s * 1000.0):
		if bool(cond.call()):
			return true
		await get_tree().physics_frame
	return bool(cond.call())


func _ecran_libre264() -> void:
	await _jusqua264(func(): return float(message_clock_v28) <= 0.3, 15.0)
	await _att(0.2)


func _rayon264(a: Vector3, b: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(a, b, 1)
	var sauf: Array = []
	if pc_body != null:
		sauf.append(pc_body.get_rid())
	if vr_body != null:
		sauf.append(vr_body.get_rid())
	q.exclude = sauf
	return get_world_3d().direct_space_state.intersect_ray(q)


static func _a_l_heure264(agenda: Array, h: float) -> String:
	for ag in agenda:
		var h0: float = float(ag[0])
		var h1: float = float(ag[1])
		if (h >= h0 and h < h1) if h0 < h1 else (h >= h0 or h < h1):
			return str(ag[2]) if not (ag[2] is Array) else str((ag[2] as Array)[0])
	return ""


func _serie() -> void:
	var ys264: Node3D = planete_v222
	ys264.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	temps_v56.set_hour(10.0)
	var bl264: Node3D = ys264.blobs
	bl264.load_data({"visite": true, "palais": true, "passage": true, "audiences": 1})
	bl264.tous_nes()
	await _att(0.8)
	var il264: Node3D = bl264.ville
	var pt264: Node3D = il264.port_v264
	_ok(pt264 != null and pt264.postes.size() == 6 and pt264.ambassades.size() == 4 and bl264.habitants.size() == 36 and not bl264.port_ouvert,
		"le Port des Nuages : six passerelles, quatre ambassades ; fermé ; 36 Blobs (pas encore d'ambassadeurs)")
	var manquent264: Array = []
	for n264 in Amb264.SPOTS:
		if not il264.spots.has(n264) or not il264.points.has(str((il264.spots[n264] as Dictionary).get("node", ""))) or (il264.graph.get(str(il264.spots[n264]["node"]), []) as Array).is_empty():
			manquent264.append(n264)
	_ok(manquent264.is_empty(), "les places du port et des ambassades existent et sont reliées %s" % str(manquent264))
	var dj264: Node = donjon_v35
	var ids264: Array = []
	for it264 in dj264._interactions:
		ids264.append(str(it264.get("id", "")))
	var attendus264: Array = ["blobs_pot", "blobs_port_tableau", "blobs_capitainerie", "blobs_ronces", "blobs_ambassade_givres", "blobs_ambassade_eclats"]
	for p264 in pt264.postes:
		attendus264.append("blobs_bulle_" + str(p264["id"]))
	var absents264: Array = []
	for a264 in attendus264:
		if not a264 in ids264:
			absents264.append(a264)
	_ok(absents264.is_empty(), "le pot, les six bulles, le tableau, le registre, les ronces, les plaques %s" % str(absents264))
	# les noms des lieux
	place_player_v35(pt264.M(0, 0.3, 2.0), pt264.f)
	await _att(0.5)
	var nom_p264: String = str(bl264.place_name(_pos()))
	place_player_v35(pt264.M(0, 0.3, -60.0), pt264.f)
	await _att(0.5)
	var nom_a264: String = str(bl264.place_name(_pos()))
	var g264: Dictionary = pt264.ambassades["givres"]
	place_player_v35((g264["porte"] as Vector3) + (g264["face"] as Vector3) * 2.5 + Vector3(0, 0.3, 0), -(g264["face"] as Vector3))
	await _att(0.5)
	var nom_g264: String = str(bl264.place_name(_pos()))
	_ok("Port des Nuages" in nom_p264 and "Ambassades" in nom_a264 and "Givrés" in nom_g264, "« %s » ; « %s » ; « %s »" % [nom_p264, nom_a264, nom_g264])
	# fermé : les ronces ferment les passerelles ; le tableau, le registre
	var x0_264: float = float(pt264.postes[0]["x"])
	var ferme264: bool = not _rayon264(pt264.M(x0_264, 1.0, Port264.QUAI_Z - 1.5), pt264.M(x0_264, 1.0, Port264.QUAI_Z + 1.5)).is_empty()
	bl264.tableau_departs()
	await _att(0.2)
	var tab264: String = str(message.text)
	bl264.registre()
	await _att(0.2)
	var reg264: String = str(message.text)
	_ok(ferme264 and "fermé" in tab264 and "arrachée" in reg264 and pt264.bulles_ciel.is_empty(), "fermé : les ronces barrent les passerelles ; « %s » ; « %s »" % [tab264.left(40), reg264.left(40)])
	# la quête : le pot de Chantilly, l'Aïeul, la page
	await _ecran_libre264()
	bl264.prendre_pot()
	await _att(0.3)
	_ok(bl264.pot == "porte" and int(inventory_v28.count("pot_sans_etiquette")) == 1 and "Chantilly" in str(message.text), "Chantilly confie le pot sans étiquette : « %s »" % str(message.text).left(40))
	bl264.ancien("agaragar")
	var page264: bool = await _jusqua264(func(): return int(inventory_v28.count("page_arrachee")) == 1, 16.0)
	await _att(0.3)
	_ok(page264 and bl264.pot == "page" and int(inventory_v28.count("pot_sans_etiquette")) == 0 and "page jaunie" in str(message.text) and int(bl264.trouvailles().get("pot_anciens", 0)) == 1,
		"l'Aïeul Agaragar reçoit le pot, donne la page arrachée : « %s »" % str(message.text).left(50))
	# l'audience : le roi lit la page, rouvre le port
	temps_v56.set_hour(15.5)
	await _att(0.3)
	bl264.audience()
	var ouvert264: bool = await _jusqua264(func(): return bool(bl264.port_ouvert), 25.0)
	await _att(0.5)
	_ok(ouvert264 and bl264.pot == "fait" and int(inventory_v28.count("page_arrachee")) == 0 and "Gloup !" in str(message.text), "à l'audience, la page : le roi rouvre le Port des Nuages : « %s »" % str(message.text).left(50))
	var nes264: bool = await _jusqua264(func(): return bl264.by_id.has("gresil") and bl264.by_id.has("fongine") and bl264.by_id.has("machefer") and bl264.by_id.has("bornite"), 10.0)
	await _att(0.5)
	var bulles264: int = 0
	for p2_264 in pt264.postes:
		if p2_264["bulle"] != null and (p2_264["bulle"] as Node3D).visible:
			bulles264 += 1
	var libre264: bool = _rayon264(pt264.M(x0_264, 1.0, Port264.QUAI_Z - 1.5), pt264.M(x0_264, 1.0, Port264.QUAI_Z + 1.5)).is_empty()
	var ronces264: bool = true
	for rn264 in pt264._ronces:
		if (rn264 as Node3D).visible:
			ronces264 = false
	_ok(bulles264 == 6 and pt264.bulles_ciel.size() == 3 and libre264 and ronces264 and not pt264._ronces.is_empty() and not pt264._drapeaux.is_empty() and (pt264._drapeaux[0] as Node3D).visible,
		"rouvert : les ronces s'en vont, six bulles à quai (%d), trois dans le ciel (%d), les drapeaux des peuples (%d), les passerelles s'ouvrent (%s, %s)" % [bulles264, pt264.bulles_ciel.size(), pt264._drapeaux.size(), str(libre264), str(ronces264)])
	var classes264: Array = []
	for c264 in [["gresil", "pnj_givre_v224"], ["fongine", "pnj_lumen_v76"], ["machefer", "pnj_trogne_v227"], ["bornite", "pnj_eclat_v236"]]:
		var n2_264: Node = bl264.by_id.get(c264[0], null)
		if n2_264 != null and str((n2_264.get_script() as Script).resource_path).contains(str(c264[1])) and (n2_264.profile as Dictionary).has("boutique"):
			classes264.append(c264[0])
	_ok(nes264 and classes264.size() == 4 and bl264.habitants.size() == 40, "les quatre ambassadeurs, chacun de son peuple, avec sa boutique %s (%d habitants)" % [str(classes264), bl264.habitants.size()])
	var inconnus264: Array = []
	for fa264 in Amb264.all_profiles():
		for sens264 in ["vend", "achete"]:
			for o264 in (fa264.get("boutique", {}) as Dictionary).get(sens264, {}):
				if not Inv264.ITEMS.has(str(o264)):
					inconnus264.append(str(o264))
	_ok(inconnus264.is_empty(), "ce que vendent et achètent les ambassadeurs existe %s" % str(inconnus264))
	var ng264: String = _a_l_heure264((bl264.by_id["nougat"] as Node).profile["agenda"], 10.0)
	var pi264: String = _a_l_heure264((bl264.by_id["pistache"] as Node).profile["agenda"], 10.0)
	_ok(ng264 == "port_capitainerie" and pi264 == "port_etal", "l'Amiral Nougat à la capitainerie (%s), Pistache à son étal du port (%s)" % [ng264, pi264])
	# les trajets : au large de l'île et des quartiers, loin de Lunegarde, assez haut
	var Q264 = load("res://scripts/planete_v222/quartiers_v261.gd")
	var lg264: Node3D = ys264.get("lunegarde")
	var defauts264: Array = []
	for d264 in ["pogo", "mycelia", "lunegarde", "grouillebourg", "vertige", "tour"]:
		var but264: Vector3 = bl264._but_bulle(d264)
		var pts264: Array = pt264.trajet(d264, but264)
		var parcouru264: float = 0.0
		for i264 in range(1, pts264.size()):
			var q264: Vector3 = pts264[i264]
			parcouru264 += q264.distance_to(pts264[i264 - 1])
			if parcouru264 < 60.0:
				continue
			if Vector2(q264.x - il264.centre.x, q264.z - il264.centre.z).length() < 170.0 and d264 != "tour":
				defauts264.append([d264, "île"])
				break
			for qq264 in Q264.QUARTIERS:
				var cq264: Vector3 = il264.quartiers_v261.centres[qq264[0]]
				if Vector2(q264.x - cq264.x, q264.z - cq264.z).length() < float(qq264[4]) + 15.0 and absf(q264.y - cq264.y) < 80.0:
					defauts264.append([d264, qq264[0]])
			if lg264 != null and lg264.get("ville") != null and d264 != "lunegarde":
				var cl264: Vector3 = lg264.ville.centre
				if Vector2(q264.x - cl264.x, q264.z - cl264.z).length() < 140.0:
					defauts264.append([d264, "lunegarde"])
			if q264.y < ys264.hauteur(q264.x, q264.z) + 35.0:
				defauts264.append([d264, "sol", int(q264.y - ys264.hauteur(q264.x, q264.z))])
				break
	_ok(defauts264.is_empty(), "les six trajets passent au large de l'île, des quartiers, de Lunegarde, à plus de 35 m du sol %s" % str(defauts264.slice(0, 4)))
	# un voyage : Pogo-les-Glaces
	await _ecran_libre264()
	temps_v56.set_hour(11.0)
	var quai264: Vector3 = pt264.poste("pogo")["quai"]
	place_player_v35(quai264 + Vector3(0, 0.2, 0), pt264.f)
	await _att(0.6)
	bl264.partir_bulle("pogo")
	await _att(0.3)
	var parti264: bool = bl264.en_bulle() and ys264.nous_porte() and not bl264.sur_ile
	var depart264: String = str(message.text)
	await _att(4.0)
	var b264: Node3D = pt264.poste("pogo")["bulle"]
	var porte264: bool = _pos().distance_to(b264.global_position) < 2.5 and quai264.distance_to(b264.global_position) > 40.0
	var arrive264: bool = await _jusqua264(func(): return not bl264.en_bulle(), 60.0)
	await _att(1.2)
	var oeil264: Vector3 = bl264.yeux_pos.get("pogo", Vector3.ZERO)
	_ok(parti264 and porte264 and arrive264 and _pos().distance_to(oeil264) < 5.0 and "Pogo" in str(message.text) and int(pt264.vols.get("pogo", 0)) == 1 and b264.global_position.distance_to(pt264.poste("pogo")["nacelle"]) < 0.5,
		"la bulle pour Pogo : on part (« %s »), on est porté, on se pose à %.1f m de l'œil ; la bulle est rentrée" % [depart264.left(30), _pos().distance_to(oeil264)])
	# Lunegarde : à côté de la gare de l'Ascenseur
	await _ecran_libre264()
	place_player_v35(pt264.poste("lunegarde")["quai"] + Vector3(0, 0.2, 0), pt264.f)
	await _att(0.6)
	bl264.partir_bulle("lunegarde")
	var lune264: bool = await _jusqua264(func(): return not bl264.en_bulle(), 80.0)
	await _att(1.2)
	var gare264: Vector3 = (lg264.ville.objets["gare"] as Vector3) if lg264 != null and lg264.get("ville") != null else Vector3.INF
	_ok(lune264 and _pos().distance_to(gare264) < 8.0 and "Lunegarde" in str(message.text), "la bulle pour Lunegarde : on se pose à %.1f m de la gare de l'Ascenseur" % _pos().distance_to(gare264))
	# le Grand Tour : retour au quai
	await _ecran_libre264()
	place_player_v35(pt264.poste("tour")["quai"] + Vector3(0, 0.2, 0), pt264.f)
	await _att(0.6)
	bl264.partir_bulle("tour")
	await _att(20.0)
	var loin264: float = Vector2(_pos().x - il264.centre.x, _pos().z - il264.centre.z).length()
	var tour264: bool = await _jusqua264(func(): return not bl264.en_bulle(), 110.0)
	await _att(1.2)
	_ok(loin264 > 250.0 and tour264 and _pos().distance_to(pt264.poste("tour")["quai"]) < 3.0 and bl264.sur_ile and "tampon" in str(message.text),
		"le Grand Tour : au large (%.0f m du milieu), puis retour au quai (à %.1f m)" % [loin264, _pos().distance_to(pt264.poste("tour")["quai"])])
	var sv264: Dictionary = bl264.serialize()
	_ok(bool(sv264.get("port", false)) and str(sv264.get("pot", "")) == "fait" and int((sv264.get("port_data", {}) as Dictionary).get("vols", {}).get("tour", 0)) == 1
		and int(bl264.trouvailles().get("port_nuages", 0)) == 1 and int(bl264.trouvailles().get("bulle_volante", 0)) == 1, "ce qui se garde : le port, le pot, les voyages")
	# les objets neufs ; pas d'arbre sur le port ; la construction par morceaux
	var objets264: int = 0
	for o2_264 in ["pot_sans_etiquette", "page_arrachee"]:
		var md264: Node3D = inventory_v28.make_model(o2_264)
		if Inv264.ITEMS.has(o2_264) and inventory_v28._icons.has(o2_264) and md264 != null and md264.get_child_count() > 0:
			objets264 += 1
		if md264 != null:
			md264.queue_free()
	_ok(objets264 == 2, "le pot sans étiquette, la page arrachée : leur image et leur modèle (%d / 2)" % objets264)
	var dedans264: int = 0
	for ar264 in il264._arbres:
		if not pt264.libre_ile(ar264[0], 0.0):
			dedans264 += 1
	_ok(dedans264 == 0, "aucun arbre sur le port, l'allée, les ambassades (%d)" % dedans264)
	var pire264: Array = ["", 0.0]
	for e264 in il264.etapes_ms:
		if float(e264[1]) > float(pire264[1]):
			pire264 = e264
	_ok(float(pire264[1]) < 60.0, "Haute-Gelée se construit toujours par morceaux (le plus long : %s, %.0f ms)" % [str(pire264[0]), float(pire264[1])])
	# une autre partie : le port refermé, les ambassadeurs repartis
	bl264.load_data({"visite": true})
	await _att(0.6)
	var ronces2_264: bool = not pt264._ronces.is_empty() and (pt264._ronces[0] as Node3D).visible
	_ok(not bl264.port_ouvert and not bl264.by_id.has("gresil") and bl264.habitants.size() == 36 and ronces2_264 and _a_l_heure264((bl264.by_id["nougat"] as Node).profile["agenda"], 10.0) != "port_capitainerie",
		"une autre partie : le port refermé, plus d'ambassadeurs (%d habitants), l'Amiral à sa place d'avant" % bl264.habitants.size())
	# en anglais et en espagnol
	Langue264.choisir("en", false)
	await _images(2)
	var en1_264: String = Langue264.t("Haute-Gelée, le Port des Nuages")
	var en2_264: String = Langue264.t("E : monter dans la bulle pour Pogo-les-Glaces")
	_ok(en1_264 == "Haute-Gelée, the Cloud Port" and en2_264 == "E: board the bubble to Pogo-les-Glaces", "en anglais : « %s » / « %s »" % [en1_264, en2_264])
	Langue264.choisir("es", false)
	await _images(2)
	var es1_264: String = Langue264.t("La page arrachée")
	var es2_264: String = Langue264.t("E : lire le tableau des départs")
	_ok(es1_264 == "La página arrancada" and es2_264 == "E: leer el panel de salidas", "en espagnol : « %s » / « %s »" % [es1_264, es2_264])
	Langue264.choisir("fr", false)
	await _images(2)
	temps_v56.set_hour(11.0)
	bl264.load_data({})
