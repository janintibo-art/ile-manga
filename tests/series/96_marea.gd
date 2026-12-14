## V268 : Maréa, la planète-océan. Le Vaisseau des Lumens propose deux destinations (Ysmara, Maréa) ; le
## voyage vers Maréa : elle se construit pendant qu'on monte (le ciel, dix villages, le bateau), notre monde
## s'endort au saut, mais la mer de chez nous reste éveillée (l'océan animé, la nage ; ses fonds, l'Atlantide
## et sa faune dorment) ; on se pose sur l'Escale des Lumens ; le fond de la mer (les hauts-fonds, le rocher) ;
## les dix villages (leurs planchers où l'on marche, leurs pontons, leurs échelles, leurs bateaux à quai) ; un
## village se présente à la première visite ; on nage, on ne quitte pas la mer de Maréa ; le bateau du héros
## (le sien : main.boat_v29 est celui d'ici) : il s'amarre, on monte, il avance, il bute sur les pilotis et sur
## la brume du large, on débarque ; la nuit (fenêtres, lampes, phares) ; ni voyage rapide ni aéronef ; la
## sauvegarde (on reste sur Maréa, le bateau de chez nous est gardé à part) ; le retour : notre monde, notre
## mer et notre bateau tels qu'ils étaient ; le mode testeur y va sans le voyage ; les textes sont traduits.
const NOM := "96_marea"


func _attendre_lieu268(l268: String, max268: float) -> bool:
	var t268: float = 0.0
	while t268 < max268:
		if str(planete_v222.lieu) == l268:
			return true
		await _att(0.25)
		t268 += 0.25
	return str(planete_v222.lieu) == l268


func _serie() -> void:
	var pl268: Node3D = planete_v222
	# (dans un groupe de séries, une série d'avant a pu aller sur Ysmara : on ne regarde que ce voyage-ci)
	var ysmara_avant268: bool = bool(pl268.construite)
	var ma268: Node3D = pl268.eau
	_ok(ma268 != null and ma268.is_inside_tree() and not ma268.construite, "Maréa existe, et n'est pas construite (elle ne coûte rien tant qu'on n'y va pas)")
	var aire268: Vector3 = pl268.aire_terre()
	var bateau_terre268: Node3D = boat_v29
	var eau_avant268: Variant = ocean_material.get_shader_parameter("shallow_color")
	var we268: WorldEnvironment = pl268._we
	var env_terre268: Environment = we268.environment
	place_player_v35(aire268 + Vector3(6.0, 0.2, 0.0), Vector3.LEFT)
	await _att(1.0)
	_ok(donjon_v35.prompt(_pos()).contains("Maréa") and donjon_v35.prompt(_pos()).contains("Ysmara"), "près du vaisseau : « %s »" % donjon_v35.prompt(_pos()))
	# --- le choix de la destination
	pl268.choisir_destination()
	await _images(2)
	_ok(dialogue_v31.opened, "en montant, Ionie demande où l'on va")
	pl268._destination_choisie("rester")
	_ok(str(pl268.lieu) == "terre" and not dialogue_v31.opened, "« rester ici » : on ne part pas")
	pl268.choisir_destination()
	await _images(2)
	pl268._destination_choisie("marea")
	_ok(str(pl268.lieu) == "aller_eau" and pl268.voyage.en_cours and pl268.en_voyage() and not pl268.sur_terre(), "« Maréa » : le vaisseau décolle")
	Engine.time_scale = 3.0
	var t268: float = 0.0
	while not ma268.construite and t268 < 20.0:
		await _att(0.25)
		t268 += 0.25
	_ok(ma268.construite and not pl268.terre_endormie(), "Maréa se construit pendant qu'on monte, avant le saut (%d étapes)" % ma268.etapes_ms.size())
	var pire268: Array = ["", 0.0]
	for e268 in ma268.etapes_ms:
		if float(e268[1]) > float(pire268[1]):
			pire268 = e268
	_note(true, "l'étape la plus longue : %s, %d ms" % [str(pire268[0]), int(pire268[1])])
	while not pl268.terre_endormie() and t268 < 40.0:
		await _att(0.25)
		t268 += 0.25
	Engine.time_scale = 1.0
	await _images(4)
	_ok(pl268.terre_endormie() and ma268.montree, "au saut, notre monde s'endort et Maréa paraît")
	_ok(we268.environment == ma268.ciel.env, "son ciel a pris la place du nôtre")
	_ok(ocean.visible and ocean.process_mode != Node.PROCESS_MODE_DISABLED, "la mer de chez nous reste là : l'océan animé est éveillé")
	_ok(mer_v55.process_mode != Node.PROCESS_MODE_DISABLED and mer_v55.monde_v268 == ma268, "la nage aussi (mer_v55 est éveillée, elle demande à Maréa où est la mer)")
	_ok(mer_v55.fond.process_mode == Node.PROCESS_MODE_DISABLED and not mer_v55.fond.visible and not mer_v55.atl.visible and not mer_v55.vie.visible, "mais nos fonds marins, l'Atlantide et sa faune dorment")
	_ok(boat_v29 == ma268.bateau and ma268.bateau_terre() == bateau_terre268, "« le bateau » du jeu est celui de Maréa ; celui de chez nous est mis de côté")
	_ok(ysmara_avant268 or not pl268.construite, "Ysmara n'a pas été construite pour autant (déjà faite avant : %s)" % str(ysmara_avant268))
	Engine.time_scale = 3.0
	var arrive268: bool = await _attendre_lieu268("eau", 70.0)
	Engine.time_scale = 1.0
	_ok(arrive268, "arrivé sur Maréa")
	await _att(1.5)
	_ok(_pos().distance_to(ma268.AIRE) < 14.0 and absf(_pos().y - ma268.AIRE.y) < 0.7, "posé sur l'Escale des Lumens, on tient debout sur la plate-forme (%s)" % str((_pos() - ma268.AIRE).snapped(Vector3.ONE * 0.1)))
	_ok(int(ma268.voyages) == 1 and int(pl268.voyages) == 0, "un voyage vers Maréa (et aucun vers Ysmara)")

	# --- le fond de la mer
	var c268: Vector3 = ma268.CENTRE
	_ok(absf(_height_at(c268.x, c268.z - 62.0) + 4.2) < 0.3, "sous Grand-Ponton, un haut-fond (%.1f m)" % _height_at(c268.x, c268.z - 62.0))
	_ok(_height_at(c268.x + 300.0, c268.z + 300.0) < -30.0, "au large, le grand fond (%.0f m)" % _height_at(c268.x + 300.0, c268.z + 300.0))
	_ok(_height_at(c268.x - 1100.0, c268.z + 820.0) > 6.5, "le rocher de Tourne-Phare sort de l'eau (%.1f m)" % _height_at(c268.x - 1100.0, c268.z + 820.0))

	# --- les villages
	var vi268: Node3D = ma268.villages
	_ok(vi268.noeuds.size() == 10 and vi268.pontons.size() == 10, "dix villages, un ponton pour le bateau dans chacun")
	_ok(vi268.echelles.size() >= 20, "%d échelles pour remonter de l'eau" % vi268.echelles.size())
	var sans268: Array = []
	var bateaux268: int = 0
	var lampes268: int = 0
	for i268 in range(vi268.noeuds.size()):
		var n268: Node3D = vi268.noeuds[i268]
		var corps268: Node = n268.get_node_or_null("Planchers_%s" % str(vi268.infos[i268]["id"]))
		if corps268 == null or corps268.get_child_count() < 10:
			sans268.append(str(vi268.infos[i268]["nom"]))
		for mod268 in vi268.infos[i268]["lots"]:
			bateaux268 += (vi268.infos[i268]["lots"][mod268] as Array).size()
		lampes268 += (vi268.infos[i268]["lampes"] as Array).size()
	_ok(sans268.is_empty(), "chaque village a ses planchers où l'on marche %s" % str(sans268))
	_ok(bateaux268 >= 130, "%d bateaux à quai et à l'ancre (beaucoup : la demande de l'auteur)" % bateaux268)
	# aucun bateau à l'ancre dans le chenal du ponton où le héros amène le sien
	var genes268: Array = []
	for i268b in range(vi268.pontons.size()):
		var pt268: Dictionary = vi268.pontons[i268b]
		for pas268 in range(1, 8):
			var pc268: Vector3 = (pt268["end"] as Vector3) + (pt268["axis"] as Vector3) * (pas268 * 8.0)
			pc268.y = 0.0
			if vi268.bloque(pc268, 1.5):
				genes268.append("%s à %d m" % [str(pt268["name"]), pas268 * 8])
	_ok(genes268.is_empty(), "le chenal de chaque ponton est libre jusqu'à 56 m au large %s" % str(genes268))
	_ok(lampes268 <= 30, "%d lampes en tout (deux ou trois par village)" % lampes268)
	_note(true, "%d triangles pour les dix villages" % vi268.triangles)
	# on marche sur la place de Grand-Ponton
	place_player_v35(c268 + Vector3(6.0, 1.3, -62.0 + 8.0), Vector3.FORWARD)
	await _att(1.5)
	_ok(absf(_pos().y - 1.0) < 0.25, "sur la place de Grand-Ponton, on tient sur les planches (y = %.2f)" % _pos().y)
	_ok(ma268.visites.has("grand_ponton"), "Grand-Ponton s'est présenté")
	_ok(pied_ok_v176(_pos()) and pied_ok_v176(c268 + Vector3(900, 0, 0)) and not pied_ok_v176(c268 + Vector3(1900, 0, 0)), "on a le droit d'être partout sur Maréa, jusqu'à la brume du large")
	# un autre village : il se présente
	var pt268: Dictionary = vi268.pontons[1]
	place_player_v35((pt268["start"] as Vector3) + Vector3.UP * 0.3, -(pt268["axis"] as Vector3))
	await _att(1.5)
	_ok(ma268.visites.has("lagon_clair") and absf(_pos().y - 1.0) < 0.25, "à Lagon-Clair : le village se présente, on tient sur son ponton")
	# Cordelune : en haut, sur une plate-forme perchée
	var n6_268: Node3D = vi268.noeuds[6]
	place_player_v35(n6_268.global_transform * Vector3(cos(0.2) * 28.5, 6.0, sin(0.2) * 28.5 + 3.4), Vector3.FORWARD)
	await _att(1.5)
	_ok(absf(_pos().y - 5.6) < 0.3, "à Cordelune, on tient sur une plate-forme perchée (y = %.2f)" % _pos().y)

	# --- la nage
	var pt0_268: Dictionary = vi268.pontons[0]
	# (V269 : au large du bout du ponton, côté bateau du héros : de l'autre côté, une navette peut être à quai)
	place_player_v35((pt0_268["end"] as Vector3) + (pt0_268["axis"] as Vector3) * 8.0 + (pt0_268["side"] as Vector3) * 9.0 + Vector3(0, -1.4, 0), Vector3.FORWARD)
	await _att(2.0)
	_ok(str(hero_v28.state) == "nage" and mer_v55.swimming, "dans l'eau, on nage (%s)" % str(hero_v28.state))
	_ok(mer_v55.in_world(_pos()) and not mer_v55.in_world(c268 + Vector3(2500, 0, 0)), "la mer de Maréa a ses limites")

	# --- le bateau du héros
	var b268: Node3D = ma268.bateau
	_ok(b268.docks.size() == 10 and b268._docked_at() == 0, "le bateau du héros est amarré au premier ponton de Grand-Ponton")
	_ok(int(b268.coque) == int(bateau_terre268.coque) and int(b268.propulsion) == int(bateau_terre268.propulsion), "c'est le sien : la même coque, la même propulsion que chez nous")
	place_player_v35((pt0_268["end"] as Vector3) - (pt0_268["axis"] as Vector3) * 2.6 + Vector3.UP * 0.2, pt0_268["side"])
	await _att(1.0)
	_ok(b268.can_board(_pos()) and boat_v29.prompt(_pos()).contains("monter"), "du ponton : « %s »" % boat_v29.prompt(_pos()))
	_board_boat_v29()
	await _att(0.5)
	_ok(b268.driving, "on monte à bord")
	var depart268: Vector3 = b268.hull.global_position
	var t2_268: float = 0.0
	while t2_268 < 6.0:
		b268.drive(0.05, 1.0, 0.0)
		await _images(1)
		t2_268 += 0.05
	var parcouru268: float = b268.hull.global_position.distance_to(depart268)
	_ok(parcouru268 > 8.0, "il avance vers le large (%.0f m en six secondes)" % parcouru268)
	_ok(_pos().distance_to(b268.hull.global_position) < 4.0, "et nous emmène")
	# il bute sur les pilotis
	var allee268: Vector3 = c268 + Vector3(34.0, 0.0, -62.0 + 12.0)
	b268.hull.global_position = Vector3(allee268.x - 9.0, b268.hull.global_position.y, allee268.z)
	b268.yaw = -PI * 0.5
	b268.speed = 0.0
	var bute268: bool = false
	for k268 in range(200):
		b268.drive(0.05, 1.0, 0.0)
		if b268._blocked_clock > 0.0:
			bute268 = true
			break
	_ok(bute268 and b268.hull.global_position.x < allee268.x - 1.0, "il bute sur un ponton (arrêté à %.1f m)" % (allee268.x - b268.hull.global_position.x))
	# la brume du large
	b268.hull.global_position = Vector3(c268.x + ma268.RAYON - 6.0, b268.hull.global_position.y, c268.z)
	b268.yaw = -PI * 0.5
	b268.speed = 0.0
	bute268 = false
	for k2_268 in range(200):
		b268.drive(0.05, 1.0, 0.0)
		if b268._blocked_clock > 0.0:
			bute268 = true
			break
	_ok(bute268 and b268.hull.global_position.x < c268.x + ma268.RAYON + 1.0, "il ne passe pas la brume du large")
	# on rentre s'amarrer à Lagon-Clair et on débarque
	b268.moor(1)
	await _att(0.3)
	_ok(b268.landing_spot() != null, "amarré à Lagon-Clair : on peut débarquer")
	_leave_boat_v29()
	await _att(1.0)
	_ok(not b268.driving and absf(_pos().y - 1.0) < 0.3 and _pos().distance_to(pt268["end"]) < 4.0, "débarqué sur le ponton de Lagon-Clair")

	# --- la nuit
	var heure268: float = float(temps_v56.hour)
	temps_v56.set_hour(23.0)
	await _att(0.6)
	var vitre268: StandardMaterial3D = vi268.matieres()["vitre"]
	var allumees268: int = 0
	for l268 in vi268.infos[1]["lampes"]:
		if (l268 as OmniLight3D).visible:
			allumees268 += 1
	_ok(vitre268.emission_energy_multiplier > 1.0 and allumees268 > 0 and ma268.ciel.jour < 0.1, "la nuit : les fenêtres s'éclairent, les lampes s'allument")
	_ok((vi268.infos[0]["faisceaux"][0] as MeshInstance3D).visible, "le phare de Grand-Ponton tourne")
	temps_v56.set_hour(11.0)
	await _att(0.6)
	_ok(vitre268.emission_energy_multiplier < 0.1 and ma268.ciel.jour > 0.9, "le jour : tout s'éteint")
	temps_v56.set_hour(heure268)

	# --- ni voyage rapide, ni aéronef ; la musique ; la sauvegarde
	_ok(not teleport_v58.go("village"), "pas de voyage rapide vers nos lieux depuis Maréa")
	_ok(pl268.dit_aeronef().contains("Maréa") and str(pl268.musique("village")) == "large", "l'aéronef est resté chez nous ; la musique est celle du large")
	var sv268: Dictionary = pl268.serialize()
	_ok(str(sv268.get("lieu", "")) == "eau" and (sv268["eau"]["visites"] as Array).size() >= 2, "la partie sait qu'on est sur Maréa et ce qu'on y a vu")
	_ok(_save_slot(2), "la partie se sauve sur Maréa")
	var tout268: Dictionary = SaveStore.read_slot(2)
	_ok(str((tout268.get("ysmara", {}) as Dictionary).get("lieu", "")) == "eau" and absf(float((tout268.get("bateau", {}) as Dictionary).get("z", -9999.0))) < 3000.0, "relue : on y est sur Maréa, et le bateau de chez nous est gardé à sa place (pas celui d'ici)")
	pl268.avant_chargement_v268()
	_ok(boat_v29 == bateau_terre268, "avant un chargement, le bateau de chez nous reprend sa place")
	pl268.load_data(sv268)
	await _att(0.5)
	_ok(str(pl268.lieu) == "eau" and pl268.terre_endormie() and boat_v29 == ma268.bateau and ma268.bateau._docked_at() == 1, "recharger la partie : on reste sur Maréa, le bateau où on l'a laissé")

	# --- le retour
	place_player_v35(ma268.AIRE + Vector3(6.0, 0.2, 0.0), Vector3.LEFT)
	await _att(1.0)
	_ok(donjon_v35.prompt(_pos()).contains("rentrer"), "à l'Escale : « %s »" % donjon_v35.prompt(_pos()))
	pl268.demander_retour_eau()
	_ok(str(pl268.lieu) == "eau", "une première fois : on ne part pas encore")
	pl268.demander_retour_eau()
	_ok(str(pl268.lieu) == "retour_eau", "une seconde fois : le vaisseau repart vers chez nous")
	Engine.time_scale = 3.0
	var revenu268: bool = await _attendre_lieu268("terre", 70.0)
	Engine.time_scale = 1.0
	_ok(revenu268, "de retour")
	await _att(1.0)
	_ok(not pl268.terre_endormie() and not ma268.montree, "notre monde s'est réveillé, Maréa est cachée")
	_ok(we268.environment == env_terre268, "notre ciel est revenu")
	_ok(boat_v29 == bateau_terre268 and mer_v55.monde_v268 == null and mer_v55.fond.visible and mer_v55.fond.process_mode != Node.PROCESS_MODE_DISABLED, "notre bateau, notre mer et ses fonds aussi")
	_ok(ocean_material.get_shader_parameter("shallow_color") == eau_avant268, "la mer a repris sa couleur")
	_ok(_pos().distance_to(aire268) < 16.0, "posé à Astralys, près du vaisseau")
	_ok(absf(_height_at(10.0, 20.0) - _hauteur_terre268(10.0, 20.0)) < 0.01, "le jeu reprend la hauteur de notre monde")

	# --- le mode testeur : sans le voyage, et retour
	pl268.testeur_marea_v268(true)
	await _att(1.0)
	_ok(str(pl268.lieu) == "eau" and ma268.montree and pl268.terre_endormie() and _pos().distance_to(ma268.AIRE) < 14.0, "le mode testeur va sur Maréa sans le voyage")
	place_player_v35(Vector3(0.0, 3.0, 0.0), Vector3.FORWARD)
	pl268.envoye_v229(Vector3(0.0, 3.0, 0.0))
	await _att(1.0)
	_ok(str(pl268.lieu) == "terre" and not pl268.terre_endormie() and boat_v29 == bateau_terre268, "envoyé chez nous depuis Maréa (voyage du testeur) : notre monde se réveille")
	pl268.load_data({})
	_ok(str(pl268.lieu) == "terre", "une nouvelle partie commence chez nous")

	# --- les textes sont traduits
	var manque268: Array = []
	var lg268 = load("res://scripts/langue_v104.gd")
	for code268 in ["en", "es"]:
		lg268.choisir(code268, false)
		for tx268 in ["Maréa, la planète-océan et ses villages sur pilotis", "E : monter dans le Vaisseau des Lumens (Ysmara ou Maréa)", ma268.DECOUVERTES["lagon_clair"],
				"Au large, la brume se referme : plus un village en vue. Tu vires de bord.", "Maréa : choisir un village"]:
			if lg268.t(tx268) == tx268:
				manque268.append("%s : %s" % [code268, str(tx268).left(40)])
	lg268.choisir("fr", false)
	_ok(manque268.is_empty(), "les textes de Maréa sont traduits (anglais, espagnol) %s" % str(manque268))


func _hauteur_terre268(x268: float, z268: float) -> float:
	return maxf(_height_land_v55(x268, z268), mer_v55.seabed(x268, z268)) if mer_v55 != null else _height_land_v55(x268, z268)
