## L'Île Foraine, V209 : l'île existe (le relief, le ponton, le Grand Portail, le quai) ; on y arrive par
## le mode testeur et par la téléportation, debout ; sans billet la barrière est fermée et le grand huit
## refuse ; le billet s'achète en pièces (pas assez : refusé ; assez : la bourse baisse, la barrière
## s'ouvre, il vaut pour la journée) ; la voie du Grand Frisson (sa longueur, sa hauteur, le sol toujours
## sous les rails, les poteaux) ; on monte au premier rang, on peut redescendre avant le départ ; un tour
## entier : le sommet, la vitesse, la tête en bas dans la boucle, le retour à quai, le héros reposé sur le
## quai, la caméra rendue ; « en douceur » : l'horizon reste droit jusque dans la boucle ; en réalité
## virtuelle, la tête est bien au siège ; la sauvegarde garde le billet et les tours ; la quête du carnet.
const NOM := "39_foraine"
const Ile209 := preload("res://scripts/ile_foraine_v209.gd")
const Trace209 := preload("res://scripts/grand_huit_trace_v209.gd")


func _plat209(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _serie() -> void:
	var fo209: Node3D = foraine_v209
	_ok(fo209 != null and fo209.ile != null and fo209.huit != null, "l'Île Foraine et son grand huit sont construits")
	if fo209 == null or fo209.ile == null or fo209.huit == null:
		return
	var hu209: Node3D = fo209.huit
	var c209: Vector3 = Ile209.CENTER
	_ok(_height_at(c209.x - 20.0, c209.z + 20.0) > 2.0 and _height_at(c209.x - 20.0, c209.z + 20.0) < 4.5, "la Place du Mât est sur l'esplanade, à 3 m au-dessus de la mer")
	_ok(_height_at(c209.x + 18.0, c209.z - 116.0) > 15.0, "la Butte aux Frissons s'élève au nord")
	_ok(_height_at(c209.x + 280.0, c209.z) < -10.0, "la mer est profonde au large")
	var dock209: Array = fo209.dock()
	_ok(_height_at((dock209[0] as Vector3).x, (dock209[0] as Vector3).z) > -1.5 and _height_at((dock209[1] as Vector3).x, (dock209[1] as Vector3).z) < -1.0, "le ponton part de la grève et finit dans l'eau")
	_ok(teleport_v58.place_name("foraine") != "foraine" and not teleport_v58.spot("foraine").is_empty() and not teleport_v58.spot("foraine_quai").is_empty(), "l'île est dans la téléportation (le portail, le quai)")
	_ok(testeur_v78.RECENTES_V206.has("foraine") and testeur_v78.RECENTES_V206.has("foraine_quai"), "l'île est en tête du mode testeur")
	# on arrive devant le Grand Portail
	_ranger()
	var sp209: Array = teleport_v58.spot("foraine")
	await _poser(sp209[0], sp209[1])
	_ok(await _debout("devant le Grand Portail"), "on tient debout devant le Grand Portail")
	await _att(0.6)
	_ok(str(journal_v56.place_name(_pos())).begins_with("Île Foraine"), "le lieu s'appelle l'Île Foraine (%s)" % str(journal_v56.place_name(_pos())))
	_ok(teleport_v58.current_place() == "foraine", "on est bien à « foraine » (%s)" % teleport_v58.current_place())
	_ok(bool(fo209.state["visite"]), "l'île est notée visitée")
	# sans billet
	fo209.state["billet_jour"] = -1
	await _images(3)
	_ok(not fo209.billet_valide() and not fo209._barriere.disabled, "sans billet, la barrière du tourniquet est fermée")
	_ok(not fo209.monter() and not fo209.riding(), "sans billet, le Grand Frisson refuse")
	var bourse209: int = int(inventory_v28.count("piece"))
	if bourse209 > 0:
		inventory_v28.remove("piece", bourse209)
	_ok(not fo209.acheter_billet() and not fo209.billet_valide(), "sans pièces, pas de billet")
	inventory_v28.add("piece", 40)
	_ok(fo209.acheter_billet() and fo209.billet_valide(), "avec 40 pièces, on achète le billet")
	_ok(int(inventory_v28.count("piece")) == 40 - fo209.PRIX, "le billet coûte %d pièces (reste %d)" % [fo209.PRIX, int(inventory_v28.count("piece"))])
	_ok(not fo209.acheter_billet() and int(inventory_v28.count("piece")) == 40 - fo209.PRIX, "on ne paie pas deux fois le même jour")
	await _images(3)
	_ok(fo209._barriere.disabled, "avec le billet, la barrière est ouverte")
	var jour209: int = int(temps_v56.day_count)
	temps_v56.day_count = jour209 + 1
	_ok(not fo209.billet_valide(), "le lendemain, il faut un nouveau billet")
	temps_v56.day_count = jour209
	# on passe le tourniquet à pied
	var avant209: Vector3 = _pos()
	_touche(KEY_Z, true)
	for k209 in range(60):
		pc_root.rotation.y = atan2(-1.0, 0.0)
		await _att(0.1)
		if _pos().x > fo209.portail_pos.x + 3.0:
			break
	_touche(KEY_Z, false)
	_ok(_pos().x > fo209.portail_pos.x + 1.0, "on passe le tourniquet à pied (de x %.1f à x %.1f, le portail à %.1f)" % [avant209.x, _pos().x, fo209.portail_pos.x])
	# la voie
	var d209: Dictionary = hu209.d
	var pts209: PackedVector3Array = d209["pts"]
	var hauts209: PackedVector3Array = d209["haut"]
	_ok(int(d209["n"]) > 1500 and float(d209["longueur"]) < 2200.0, "la voie fait %d m" % int(d209["longueur"]))
	_ok(pts209[int(d209["sommet"])].y > 50.0, "le sommet est à %.0f m" % pts209[int(d209["sommet"])].y)
	var pire209: float = 99.0
	var tete_bas209: int = 0
	for i209 in range(pts209.size()):
		var p209: Vector3 = pts209[i209]
		pire209 = minf(pire209, p209.y - float(fo209.ile.height_l(p209.x, p209.z)))
		if hauts209[i209].y < -0.5:
			tete_bas209 += 1
	_ok(pire209 > 1.6, "le sol reste partout sous les rails (au plus près : %.1f m)" % pire209)
	# V213 : l'île volcanique
	var il213: Node3D = fo209.ile
	_ok(float(il213.height_l(18.0 + 34.0, -116.0)) > 45.0 and float(il213.height_l(18.0, -116.0 - 34.0)) > 45.0, "V213 : la crête du volcan dépasse 45 m (%.0f m à l'est)" % float(il213.height_l(52.0, -116.0)))
	_ok(absf(float(il213.height_l(18.0, -116.0)) - 21.0) < 0.6 and float(il213.height_l(18.0 - 18.0, -116.0)) < 20.5, "V213 : au fond du cratère, l'îlot de la Chute et la croûte de lave autour")
	_ok(float(il213.height_l(18.0, -90.0)) < 26.0 and float(il213.height_l(18.0 + 14.0, -84.0)) > 34.0, "V213 : la Brèche entaille le flanc jusqu'au cratère (le sentier à %.0f m, la paroi à %.0f m)" % [float(il213.height_l(18.0, -90.0)), float(il213.height_l(32.0, -84.0))])
	_ok(float(il213.height_l(121.5, -30.0)) < 6.0 and float(il213.height_l(121.5 + 11.0, -30.0)) > 11.0 and float(il213.height_l(121.5 - 11.0, -30.0)) > 11.0, "V213 : la Faille : la voie passe entre deux parois de basalte (le fond à %.1f m, les bords à %.0f et %.0f m)" % [float(il213.height_l(121.5, -30.0)), float(il213.height_l(110.5, -30.0)), float(il213.height_l(132.5, -30.0))])
	var vo213: Node3D = fo209.volcan
	_ok(vo213 != null and int(vo213.colonnes) > 600 and int(vo213.bouquets) > 30, "V213 : %d colonnes de basalte en %d bouquets le long de la voie" % [int(vo213.colonnes), int(vo213.bouquets)])
	_ok(int(vo213.arches) == 4 and float(vo213.au_plus_pres) > 3.0, "V213 : quatre arches de roche ; rien à moins de %.1f m de l'axe de la voie" % float(vo213.au_plus_pres))
	_ok(vo213.lueurs.size() == 2 and vo213.get_node_or_null("Panache_v213") != null, "V213 : le panache du cratère, la lueur de la lave")

	# V214 : les bornes « monter ici », les invites pendant que ça tourne, les lampions
	var fo214: Node3D = foraine_v209
	_ok(fo214.bornes.size() == 4, "V214 : une borne « monter ici » par attraction (%d)" % fo214.bornes.size())
	var pres214: bool = true
	for bk214 in range(fo214.bornes.size()):
		var bo214: Dictionary = fo214.bornes[bk214]
		var ma214: Node3D = bo214["manege"]
		pres214 = pres214 and (bo214["disque"] as Node3D).global_position.distance_to(ma214.quai_pos) < 0.3
	_ok(pres214, "V214 : chaque disque est à l'endroit exact où l'on monte")
	fo214.state["billet_jour"] = -5
	fo214._bornes(0.0, true)
	var eb214: String = fo214.etat_borne(0)
	_ok(eb214 == "billet" or eb214 == "marche", "V214 : sans billet, la borne le dit (%s)" % eb214)
	fo214.offrir_billet()
	fo214._bornes(0.0, true)
	var ep214: String = fo214.etat_borne(0)
	_ok(ep214 == "pret" or ep214 == "marche", "V214 : avec le billet, la borne passe au vert (%s)" % ep214)
	var ids214: Array = []
	for in214 in fo214._interactions:
		ids214.append(str(in214["id"]))
	_ok(ids214.has("fo_attendre") and ids214.has("fo_attendre_marteau"), "V214 : une invite aussi pendant que l'attraction tourne")
	_ok(int(fo214.lampions["portiques"]) > 20 and int(fo214.lampions["lampions"]) > 160 and fo214.get_node_or_null("Guirlandes_v214") != null, "V214 : les portiques de lampions le long des allées (%d portiques, %d lampions)" % [int(fo214.lampions["portiques"]), int(fo214.lampions["lampions"])])
	# V214 : la barque — la bôme au-dessus de la tête, la voile ouverte sur le côté
	var gr214: Node3D = boat_v29.hull.find_child("Greement_v214", true, false) as Node3D
	if gr214 != null:
		var vo214: Node3D = gr214.get_node("Voile") as Node3D
		var bas214: float = (vo214 as MeshInstance3D).get_aabb().position.y
		_ok(bas214 > 2.0 and absf(gr214.rotation.y) > 0.3, "V214 : la voile de la barque passe au-dessus de la tête (bas à %.2f m) et s'ouvre sur le côté" % bas214)
	else:
		_ok(float(boat_v29.BOME_Y) > 2.0, "V214 : la bôme de la barque au-dessus de la tête (autre coque à l'essai)")
	_ok(tete_bas209 > 20 and tete_bas209 < 120, "on a la tête en bas sur %d m (la boucle, la vrille)" % tete_bas209)
	_ok(int(hu209.supports) > 120, "%d poteaux portent la voie" % int(hu209.supports))
	_ok(hu209.wagons.size() == 3, "le train a trois wagons")
	# le quai
	_ranger()
	var sq209: Array = teleport_v58.spot("foraine_quai")
	await _poser(sq209[0], sq209[1])
	_ok(await _debout("sur le quai"), "on tient debout sur le quai")
	_ok(absf(_pos().y - fo209.QUAI_Y) < 0.6, "le quai est à %.1f m (on est à %.1f)" % [fo209.QUAI_Y, _pos().y])
	_ok(teleport_v58.current_place() == "foraine_quai", "on est bien à « foraine_quai » (%s)" % teleport_v58.current_place())
	# le train tourne tout seul : s'il est en route, on attend son retour
	for w209 in range(400):
		if hu209.a_quai():
			break
		await _att(0.5)
	_ok(_plat209(hu209.quai_pos, (hu209.wagons[0] as Node3D).global_position) < 5.0, "le premier wagon attend devant l'embarquement")
	# monter, redescendre avant le départ
	hu209.etat = "quai"
	hu209.attente = 30.0
	hu209.pos = float(int(d209["arret"])) * float(d209["pas"])
	_ok(fo209.monter() and fo209.riding(), "avec le billet, on monte au premier rang")
	await _images(3)
	_ok(hu209._cam.current, "la vue est celle du wagon")
	_ok(_plat209(hu209._cam.global_position, (hu209.wagons[0] as Node3D).global_position) < 1.5, "les yeux sont dans le premier wagon")
	_ok(str(fo209.ride_prompt()).contains("descendre"), "à quai, on peut encore descendre (%s)" % str(fo209.ride_prompt()))
	fo209.ride_interact()
	await _images(3)
	_ok(not fo209.riding() and pc_camera.current and _plat209(_pos(), hu209.quai_pos) < 1.5, "on redescend sur le quai avant le départ")
	# un tour entier, toutes les sensations
	fo209.state["doux"] = false
	hu209.attente = 30.0
	_ok(fo209.monter(), "on remonte")
	hu209.attente = 0.2
	var haut_max209: float = 0.0
	var bas209: float = 1.0
	var pas209: int = 0
	var tours0_209: int = int(hu209.tours)
	while hu209.a_bord and pas209 < 40000:
		hu209.avancer(0.02)
		pas209 += 1
		var w209: Transform3D = (hu209.wagons[0] as Node3D).global_transform
		haut_max209 = maxf(haut_max209, w209.origin.y)
		bas209 = minf(bas209, w209.basis.y.y)
		if pas209 % 400 == 0:
			hu209._porter(0.02)
			await _images(1)
	_ok(not hu209.a_bord and int(hu209.tours) == tours0_209 + 1, "le tour se termine à quai (%.0f s de manège)" % (pas209 * 0.02))
	_ok(pas209 * 0.02 > 90.0 and pas209 * 0.02 < 200.0, "le tour dure entre une minute et demie et trois minutes")
	_ok(haut_max209 > 50.0, "le train monte à %.0f m" % haut_max209)
	_ok(float(hu209.vmax_tour) > 28.0 and float(hu209.vmax_tour) < 36.0, "il atteint %d km/h" % int(float(hu209.vmax_tour) * 3.6))
	_ok(bas209 < -0.8, "il passe la tête en bas")
	await _images(3)
	_ok(pc_camera.current and not hu209._cam.current, "la caméra du héros est rendue")
	_ok(_plat209(_pos(), hu209.quai_pos) < 1.5 and await _debout("après le tour"), "le héros est reposé sur le quai, debout")
	_ok(hero_v28.hero == null or (hero_v28.hero as Node3D).visible, "le héros est de nouveau visible")
	await _att(0.3)
	_ok(int(fo209.trouvailles().get("fo_tour", 0)) == 1 and int(fo209.trouvailles().get("fo_billet", 0)) == 1, "le carnet note le billet et le tour")
	# en douceur : l'horizon reste droit dans la boucle
	fo209.changer_sensations()
	_ok(bool(fo209.state["doux"]), "le panneau règle les sensations « en douceur »")
	hu209.etat = "quai"
	hu209.attente = 30.0
	_ok(fo209.monter(), "on remonte, en douceur")
	hu209.attente = 0.2
	var penche209: float = 1.0
	var pas2_209: int = 0
	while hu209.a_bord and pas2_209 < 40000:
		hu209.avancer(0.02)
		pas2_209 += 1
		if pas2_209 % 5 == 0:
			hu209._porter(0.1)
			penche209 = minf(penche209, hu209._cam.global_transform.basis.y.y)
		if pas2_209 % 800 == 0:
			await _images(1)
	_ok(penche209 > 0.99, "en douceur, la vue reste droite tout le tour (au pire %.3f)" % penche209)
	fo209.changer_sensations()
	# en réalité virtuelle : la tête au siège, le monde penché avec le wagon
	if xr_origin != null and xr_camera != null and vr_body != null:
		var garde209: Transform3D = xr_origin.global_transform
		hu209.pos = float(int(d209["boucle0"]) + 55) * float(d209["pas"])
		hu209._placer_wagons()
		hu209.a_bord = true
		hu209.doux = false
		hu209._tete0 = xr_camera.position
		hu209._lacet0 = 0.0
		xr_active = true
		hu209._porter(0.0)
		xr_active = false
		hu209.a_bord = false
		var tete209: Vector3 = xr_origin.global_transform * xr_camera.position
		_ok(tete209.distance_to(hu209.siege().origin) < 0.05, "en VR, la tête est au siège du premier rang (écart %.3f m)" % tete209.distance_to(hu209.siege().origin))
		_ok(xr_origin.global_transform.basis.y.y < 0.0, "en VR, dans la boucle, le monde est retourné avec le wagon")
		xr_origin.global_transform = garde209
		hu209.pos = float(int(d209["arret"])) * float(d209["pas"])
		hu209._placer_wagons()
		_ok(absf(xr_origin.global_transform.basis.y.y - 1.0) < 0.001, "en VR, tout est remis droit après")
	# la sauvegarde
	var sauve209: Dictionary = fo209.serialize()
	fo209.load_data({})
	_ok(not fo209.billet_valide() and int(fo209.state["tours"]) == 0, "une nouvelle partie n'a ni billet ni tour")
	fo209.load_data(JSON.parse_string(JSON.stringify(sauve209)))
	_ok(fo209.billet_valide() and int(fo209.state["tours"]) >= 1, "la sauvegarde garde le billet du jour et les tours")
	var quete209: bool = false
	for q209 in journal_v56.AVENTURES:
		if str((q209 as Dictionary).get("id", "")) == "foraine":
			quete209 = true
	_ok(quete209, "le carnet a la quête « La fête foraine »")
	# ------------------------------------------------------------------ V243 : trois trains, moins d'attente
	_ok(hu209.rames.size() == 3, "trois trains sur la voie du Grand Frisson (%d)" % hu209.rames.size())
	var long243: float = float(d209["longueur"])
	var lt243: float = hu209.longueur_train()
	var pire243: float = INF
	var vide243: float = 0.0
	var vide_max243: float = 0.0
	var arrivees243: Dictionary = {}
	var etats0_243: Array = []
	for r243 in hu209.rames:
		etats0_243.append(r243.etat)
	var t243: float = 0.0
	while t243 < 900.0:
		hu209.avancer(0.05)
		t243 += 0.05
		var aquai243: bool = false
		for k243 in range(hu209.rames.size()):
			var ra243 = hu209.rames[k243]
			if ra243.etat == "quai":
				aquai243 = true
				arrivees243[k243] = true
			for rb243 in hu209.rames:
				if rb243 != ra243:
					pire243 = minf(pire243, fposmod(rb243.pos - ra243.pos, long243) - lt243)
		vide243 = 0.0 if aquai243 else vide243 + 0.05
		vide_max243 = maxf(vide_max243, vide243)
	_ok(pire243 > 0.0, "en quinze minutes, jamais deux trains l'un dans l'autre (au plus près : %.1f m)" % pire243)
	_ok(arrivees243.size() == 3, "les trois trains passent au quai")
	_ok(vide_max243 < 75.0, "au plus %.0f s sans train à quai (un seul train : plus de deux minutes)" % vide_max243)
	var vus243: int = 0
	for r2_243 in hu209.rames:
		for w243 in r2_243.wagons:
			if (w243 as Node3D).is_inside_tree():
				vus243 += 1
	_ok(vus243 == 9, "neuf wagons en tout (%d)" % vus243)
	await _images(2)
	# ------------------------------------------------------------------ V243 : les forains
	var F243: Node3D = fo209.forains
	_ok(F243 != null and F243.habitants.size() == 15, "quinze forains au Parc du Volcan, dont les six des stands (%d)" % (F243.habitants.size() if F243 != null else -1))
	if F243 != null and not F243.habitants.is_empty():
		# le réseau d'allées : tout se tient, du ponton jusqu'au sommet du volcan
		var vus243b: Dictionary = {"ponton": true}
		var file243: Array = ["ponton"]
		while not file243.is_empty():
			var n243: String = str(file243.pop_back())
			for v243 in F243.graph.get(n243, []):
				if not vus243b.has(v243):
					vus243b[v243] = true
					file243.append(v243)
		_ok(vus243b.size() == F243.points.size(), "les allées des forains se tiennent toutes : %d nœuds sur %d" % [vus243b.size(), F243.points.size()])
		# chaque lieu de chaque agenda existe, et il est sur le sol, près d'une allée
		var manque243: PackedStringArray = PackedStringArray()
		for h243 in F243.habitants:
			for a243 in h243.profile.get("agenda", []):
				var lieux243: Array = a243[2] if a243[2] is Array else [a243[2]]
				for l243 in lieux243:
					if str(l243) != "maison" and not F243.spots.has(str(l243)):
						manque243.append(str(l243))
		_ok(manque243.is_empty(), "chaque lieu des agendas existe (%s)" % ", ".join(manque243))
		var loin243: PackedStringArray = PackedStringArray()
		for s243 in F243.spots:
			var sp243: Dictionary = F243.spots[s243]
			var pos243: Vector3 = sp243["pos"]
			var nd243: Vector3 = F243.points[str((F243.graph[str(sp243["node"])] as Array)[0])]
			if Vector2(pos243.x - nd243.x, pos243.z - nd243.z).length() > 16.0 or absf(pos243.y - _height_at(pos243.x, pos243.z)) > 0.3:
				loin243.append(str(s243))
		_ok(loin243.is_empty(), "chaque lieu est sur le sol, à moins de 16 m d'une allée (%s)" % ", ".join(loin243))
		# des adultes, chacun son corps retouché (la peau, la tenue de gens des cavernes)
		var MH243 = load("res://scripts/pnj/maisons_habitants_v81.gd")
		var C64_243 = load("res://scripts/pnj/corps_v64.gd")
		var adultes243: int = 0
		var corps243: int = 0
		var repl243: int = 0
		for h2_243 in F243.habitants:
			var cid243: String = str(h2_243.profile.get("corps", ""))
			var role243: String = MH243.role_de(int(cid243.get_slice("_", 2)))
			if not role243 in ["garcon", "fille"]:
				adultes243 += 1
			if C64_243.has_body(cid243) and h2_243.profile.has("look64") and ((h2_243.profile["look64"] as Dictionary).get("tenue", []) as Array).size() >= 3:
				corps243 += 1
			var rp243: Dictionary = h2_243.profile.get("repliques", {})
			var ok243: bool = true
			for cle243 in ["accueil", "humeur", "lui", "ile", "rumeur", "interpelle"]:
				ok243 = ok243 and (rp243.get(cle243, []) as Array).size() >= 2
			if ok243:
				repl243 += 1
		_ok(adultes243 == 15, "tous les forains sont des adultes (%d)" % adultes243)
		_ok(corps243 == 15, "chacun a un corps et un costume (%d)" % corps243)
		_ok(repl243 == 15, "chacun a de quoi parler (accueil, humeur, lui, l'île, les potins, interpeller) (%d)" % repl243)
		# à 10 h, chacun à son poste ; à minuit, tout le monde est reparti
		temps_v56.set_hour(10.5)
		for h3_243 in F243.habitants:
			h3_243._start_slot(h3_243._slot_now(), true)
		await _att(1.5)
		var ida243: Node3D = F243.by_id.get("ida_fo")
		var bru243: Node3D = F243.by_id.get("brutus_fo")
		_ok(ida243 != null and not bool(ida243.hidden_home) and ida243.global_position.distance_to(F243.spots["guichet"]["pos"]) < 2.5, "à 10 h 30, Ida est au guichet")
		_ok(bru243 != null and bru243.global_position.distance_to(F243.spots["rampe_frisson"]["pos"]) < 3.0, "Brutus est au pied de la rampe du Grand Frisson")
		var postes243: int = 0
		for h4_243 in F243.habitants:
			if not bool(h4_243.hidden_home):
				postes243 += 1
		_ok(postes243 == 15, "les quinze forains sont dans le parc (%d)" % postes243)
		place_player_v35(fo209.guichet_pos + Vector3(0, 0.3, 0), Vector3(0, 0, -1))
		await _att(1.0)
		_ok(_nearest_npc_v31() == ida243, "on peut parler à Ida, au guichet")
		_talk_v31(ida243)
		await _att(1.0)
		_ok(dialogue_v31.opened, "le dialogue avec Ida s'ouvre")
		_close_dialogue_v31()
		await _att(0.3)
		await _stands246(fo209, F243)
		temps_v56.set_hour(23.6)
		for h5_243 in F243.habitants:
			h5_243._start_slot(h5_243._slot_now(), true)
		await _att(1.5)
		var partis243: int = 0
		for h6_243 in F243.habitants:
			if bool(h6_243.hidden_home):
				partis243 += 1
		_ok(partis243 == 15, "à minuit, les forains sont repartis par le ponton (%d)" % partis243)
		await _att(1.2)
		var fermes246: int = 0
		for sf246 in fo209.stands.stands:
			if (sf246["rideau"] as Node3D).visible and not bool(sf246["ouvert"]):
				fermes246 += 1
		_ok(fermes246 == 6, "la nuit, les six stands baissent leur rideau (%d)" % fermes246)
		temps_v56.set_hour(11.0)


## V246 : les six stands de l'allée. À 10 h 30, chacun ouvert, son forain derrière le comptoir ; on parle au forain
## pour jouer (3 pièces) ; pendant la partie, E (ride_interact) lance et passe avant le reste ; les tickets
## tombent dans le sac ; on s'éloigne : la partie s'arrête ; Gaston échange les tickets contre un lot ; Bruno vend
## une brochette ; tout est gardé dans la sauvegarde.
func _stands246(fo: Node3D, F: Node3D) -> void:
	var S: Node3D = fo.stands
	if not _note(S != null and S.stands.size() == 6, "les six stands de l'allée sont construits"):
		return
	await _att(1.5)
	var ouverts246: int = 0
	for s246 in S.stands:
		if bool(s246["ouvert"]) and not (s246["rideau"] as Node3D).visible and S.gardien(s246) != null:
			ouverts246 += 1
	_ok(ouverts246 == 6, "à 10 h 30, les six stands sont ouverts, chacun avec son forain derrière le comptoir (%d)" % ouverts246)
	var ugo246: Node3D = F.by_id.get("ugo_fo")
	var sid246: String = "q56:service:ugo_fo:"
	var sujets246: Array = journal_v56.topics_for(ugo246)
	var a_jouer246: bool = false
	for t246 in sujets246:
		if str(t246.get("id", "")) == sid246 + "jouer":
			a_jouer246 = true
	_ok(a_jouer246, "Ugo propose de jouer au Lancer de Sagaies")
	# sans pièces : non
	var bourse246: int = int(inventory_v28.count("piece"))
	if bourse246 > 0:
		inventory_v28.remove("piece", bourse246)
	inventory_v28.add("piece", 2)
	_talk_v31(ugo246)
	await _att(0.4)
	_on_dialogue_choice_v31(sid246 + "jouer")
	await _att(0.4)
	_ok(not fo.riding() and int(inventory_v28.count("piece")) == 2, "avec deux pièces, pas de partie")
	_close_dialogue_v31()
	await _att(0.3)
	inventory_v28.add("piece", 38)
	var tickets0_246: int = int(inventory_v28.count("ticket_volcan"))
	# on se tient devant le comptoir des sagaies
	var sa246: Dictionary = S.stand("sagaies")
	place_player_v35(sa246["devant"] + Vector3(0, 0.3, 0), -((sa246["xf"] as Transform3D).basis * Vector3(0, 0, 1)))
	await _att(0.6)
	_talk_v31(ugo246)
	await _att(0.4)
	_on_dialogue_choice_v31(sid246 + "jouer")
	await _att(0.6)
	_ok(fo.riding() and str(S.jeu.get("cle", "")) == "sagaies", "on paie, la partie commence (le dialogue se ferme)")
	_ok(int(inventory_v28.count("piece")) == 37, "la partie coûte 3 pièces (reste %d)" % int(inventory_v28.count("piece")))
	_ok(not dialogue_v31.opened, "le dialogue s'est fermé")
	_ok(str(fo.ride_prompt()).begins_with("E : lancer la sagaie"), "l'invite : %s" % str(fo.ride_prompt()))
	# cinq sagaies, chacune lancée pour arriver quand l'œil passe au milieu
	for k246 in range(5):
		var w246: float = 1.5 + 0.3 * k246
		var t_oeil246: float = (TAU + asin(-0.66 / 1.95)) / w246
		S.jeu["t"] = t_oeil246 - 0.34
		fo.ride_interact()
		for f246 in range(60):
			await _att(0.05)
			if (S.jeu.get("vol", {}) as Dictionary).is_empty():
				break
	var score246: int = int(S.jeu.get("score", -1))
	_ok(score246 >= 7, "cinq sagaies lancées au bon moment : %d points" % score246)
	await _att(2.0)
	_ok(not fo.riding(), "la partie est finie")
	var gagnes246: int = int(inventory_v28.count("ticket_volcan")) - tickets0_246
	_ok(gagnes246 == S.tickets("sagaies", score246), "les tickets tombent dans le sac (%d pour %d points)" % [gagnes246, score246])
	_ok(S.tickets("sagaies", 10) == 3 and S.tickets("sagaies", 8) == 2 and S.tickets("sagaies", 5) == 0, "le barème des sagaies")
	_ok(S.tickets("oeufs", 6, true) == 3 and S.tickets("oeufs", 6) == 2 and S.tickets("oeufs", 3) == 0, "le barème des œufs")
	# le Chamboule-Œufs : on s'éloigne, la partie s'arrête
	_ok(S.commencer("oeufs"), "une partie de Chamboule-Œufs")
	var oe246: Dictionary = S.stand("oeufs")
	place_player_v35(oe246["devant"] + Vector3(0, 0.3, 0), Vector3(0, 0, 1))
	await _att(0.3)
	S.jeu["t"] = 0.48
	fo.ride_interact()
	await _att(1.0)
	var tombes246: int = 0
	for o246 in oe246["oeufs"]:
		if bool((o246 as Node3D).get_meta("tombe", false)):
			tombes246 += 1
	_ok(tombes246 >= 2 and tombes246 <= 4 and fo.riding(), "un galet lancé l'os dans le jaune fait tomber une partie des œufs (%d), la partie continue" % tombes246)
	var restants246: int = 0
	for o2_246 in oe246["oeufs"]:
		if not bool((o2_246 as Node3D).get_meta("tombe", false)) and (o2_246 as Node3D).position.y > 1.5:
			restants246 += 1
	_ok(restants246 == 0, "ceux qui restent debout sont en bas de la pyramide (aucun ne flotte en l'air)")
	place_player_v35(oe246["devant"] + Vector3(6, 0.3, 0), Vector3(0, 0, 1))
	await _att(0.6)
	_ok(not fo.riding(), "on s'éloigne du stand : la partie s'arrête")
	# la Pêche aux Ammonites : l'ammonite d'or sous l'hameçon
	var pe246: Dictionary = S.stand("peche")
	place_player_v35(pe246["devant"] + Vector3(0, 0.3, 0), Vector3(0, 0, 1))
	await _att(0.3)
	_ok(S.commencer("peche"), "une partie de Pêche aux Ammonites")
	var t1_246: int = int(inventory_v28.count("ticket_volcan"))
	var or246: Node3D = null
	var i_or246: int = 0
	for i246 in range(8):
		if int((pe246["ammonites"][i246] as Node3D).get_meta("rang", 0)) == 2:
			or246 = pe246["ammonites"][i246]
			i_or246 = i246
	_ok(or246 != null, "une ammonite d'or dans le bassin")
	pe246["angle"] = S.A_HAMECON - TAU * i_or246 / 8.0
	fo.ride_interact()
	await _att(0.4)
	pe246["angle"] = S.A_HAMECON - TAU * i_or246 / 8.0
	await _att(1.4)
	_ok(int(S.jeu.get("score", 0)) == 3, "l'ammonite d'or pêchée : trois tickets (%d)" % int(S.jeu.get("score", 0)))
	S.jeu["coups"] = 3
	await _att(1.8)
	_ok(not fo.riding() and int(inventory_v28.count("ticket_volcan")) - t1_246 == 3, "la partie finie, les trois tickets dans le sac")
	# Gaston : la peluche contre cinq tickets
	var n_t246: int = int(inventory_v28.count("ticket_volcan"))
	if n_t246 < 5:
		inventory_v28.add("ticket_volcan", 5 - n_t246)
	n_t246 = int(inventory_v28.count("ticket_volcan"))
	var gaston246: Node3D = F.by_id.get("gaston_fo")
	_talk_v31(gaston246)
	await _att(0.4)
	_on_dialogue_choice_v31("q56:service:gaston_fo:lots")
	await _att(0.3)
	_on_dialogue_choice_v31("q56:service:gaston_fo:lot:peluche_mammouth")
	await _att(0.4)
	_ok(int(inventory_v28.count("peluche_mammouth")) == 1 and int(inventory_v28.count("ticket_volcan")) == n_t246 - 5, "Gaston donne la peluche de mammouth contre cinq tickets")
	_close_dialogue_v31()
	await _att(0.3)
	# Bruno : une brochette
	var bruno246: Node3D = F.by_id.get("bruno_fo")
	var p0_246: int = int(inventory_v28.count("piece"))
	_talk_v31(bruno246)
	await _att(0.4)
	_on_dialogue_choice_v31("q56:service:bruno_fo:carte")
	await _att(0.3)
	_on_dialogue_choice_v31("q56:service:bruno_fo:achat:brochette_mammouth")
	await _att(0.4)
	_ok(int(inventory_v28.count("brochette_mammouth")) >= 1 and int(inventory_v28.count("piece")) == p0_246 - 5, "Bruno vend une brochette du Mammouth (5 pièces)")
	_close_dialogue_v31()
	await _att(0.3)
	# le carnet, la sauvegarde
	var tr246: Dictionary = fo.trouvailles()
	_ok(int(tr246.get("fo_stands", 0)) == 1 and int(tr246.get("fo_lot", 0)) == 1, "le carnet : un stand joué, un lot gagné")
	var sv246: Dictionary = fo.serialize()
	fo.load_data({})
	_ok((fo.state["stands"] as Dictionary).is_empty(), "une nouvelle partie : rien de joué")
	fo.load_data(sv246)
	_ok(int(((fo.state["stands"] as Dictionary).get("parties", {}) as Dictionary).get("sagaies", 0)) >= 1 and int((fo.state["stands"] as Dictionary).get("lots", 0)) == 1, "la sauvegarde garde les parties et les lots")
	_ok(not fo.riding(), "après un chargement, aucune partie en cours")
