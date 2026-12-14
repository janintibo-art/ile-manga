## V269 : la vie sur la mer de Maréa. Les navettes : deux lignes (le Levant, le Couchant), trois bateaux
## chacune ; un poste libre au ponton de chaque village desservi, un chenal libre pour y entrer ; des routes
## qui contournent les villages et restent dans la mer ; elles tournent ; on monte au ponton (E), on choisit
## où descendre, on est porté assis sur le pont, on descend sur le ponton choisi ; sans navette à quai, on
## sait quand elle passe ; elles s'arrêtent devant le bateau du héros puis repartent ; il bute contre elles ;
## une sauvegarde à bord nous réveille sur le ponton d'arrivée ; envoyé ailleurs, on la quitte. Les bateaux
## des habitants : une vingtaine, qui naviguent sans traverser les villages. Les textes sont traduits.
const NOM := "96_marea_navettes"


func _serie() -> void:
	var pl269: Node3D = planete_v222
	pl269.testeur_marea_v268(true)
	await _att(1.5)
	var ma269: Node3D = pl269.eau
	_ok(str(pl269.lieu) == "eau" and ma269.construite and ma269.montree, "sur Maréa (mode testeur)")
	var li269: Node3D = ma269.lignes
	_ok(li269 != null and li269.construit and li269.visible, "les lignes de Maréa sont là")
	if li269 == null:
		return
	var vi269: Node3D = ma269.villages
	_note(true, "construction : %s" % str(ma269.etapes_ms.back()))
	_ok(li269.navettes.size() == 6, "six navettes (trois par ligne)")
	_ok(li269.trafic.size() >= 20, "%d bateaux des habitants" % li269.trafic.size())

	# --- les postes et les chenaux des navettes
	var mauvais269: Array = []
	for l269 in range(li269.LIGNES.size()):
		for id269 in li269.LIGNES[l269]["arrets"]:
			var v269: int = li269.indice(str(id269))
			var P269: Dictionary = li269.postes[v269]
			if not bool(P269["libre"]) or not (P269["chenal_gene"] as Array).is_empty():
				mauvais269.append("%s %s %s" % [str(id269), str(P269["libre"]), str(P269["chenal_gene"])])
	_ok(mauvais269.is_empty(), "chaque escale a un poste libre le long du ponton et un chenal libre %s" % str(mauvais269))

	# --- les routes : dans la mer, sans traverser un village
	var c269 := Vector2(ma269.CENTRE.x, ma269.CENTRE.z)
	var hors269: Array = []
	var travers269: Array = []
	for n269 in range(li269.navettes.size()):
		var co269: RefCounted = li269.navettes[n269]["coque"]
		var prec269: Vector2 = Vector2.INF
		for e269 in co269.etapes:
			if str(e269["t"]) != "va":
				continue
			var to269: Vector2 = e269["to"]
			if (to269 - c269).length() > ma269.RAYON - 15.0:
				hors269.append("navette %d" % n269)
			# (le chenal, en entrant et en sortant, est vu plus haut ; ici, la pleine mer)
			if prec269 != Vector2.INF and not e269.has("accoste") and not e269.has("part") and not e269.has("libere"):
				var nb269: int = int(prec269.distance_to(to269) / 5.0)
				for k269 in range(nb269):
					var q269: Vector2 = prec269.lerp(to269, float(k269) / maxf(nb269, 1))
					if vi269.bloque(Vector3(q269.x, 0.0, q269.y), 3.0):
						travers269.append("navette %d à %s" % [n269, str(q269.round())])
						break
			prec269 = to269
	for t269 in li269.trafic:
		var ct269: RefCounted = t269["coque"]
		var prec2_269: Vector2 = (ct269.etapes.back()["to"] as Vector2) if str(ct269.etapes.back()["t"]) == "va" else ct269.pos
		for e2_269 in ct269.etapes:
			if str(e2_269["t"]) != "va":
				continue
			var to2_269: Vector2 = e2_269["to"]
			if (to2_269 - c269).length() > ma269.RAYON - 15.0:
				hors269.append(str(t269["modele"]))
			var nb2_269: int = int(prec2_269.distance_to(to2_269) / 5.0)
			for k2_269 in range(nb2_269):
				var q2_269: Vector2 = prec2_269.lerp(to2_269, float(k2_269) / maxf(nb2_269, 1))
				if vi269.bloque(Vector3(q2_269.x, 0.0, q2_269.y), float(ct269.B) * 0.5 + 1.0):
					travers269.append("%s à %s" % [str(t269["modele"]), str(q2_269.round())])
					break
			prec2_269 = to2_269
	_ok(hors269.is_empty(), "toutes les routes restent dans la mer de Maréa %s" % str(hors269))
	_ok(travers269.is_empty(), "aucune route ne traverse un village, ses pontons ou ses bateaux %s" % str(travers269))
	for l2_269 in range(2):
		var n0_269: int = l2_269 * 3
		var v0_269: int = li269.indice(str(li269.LIGNES[l2_269]["arrets"][0]))
		_note(true, "ligne %s : le tour dure environ %d min" % [str(li269.LIGNES[l2_269]["id"]), int(li269.attente(n0_269, v0_269) / 60.0)])

	# --- tout ça bouge
	var avant269: Array = []
	for t3_269 in li269.trafic:
		avant269.append((t3_269["coque"] as RefCounted).pos)
	var nav_avant269: Array = []
	for nv269 in li269.navettes:
		nav_avant269.append((nv269["coque"] as RefCounted).pos)
	place_player_v35(ma269.AIRE + Vector3(0, 0.2, -6.0), Vector3.FORWARD)
	Engine.time_scale = 4.0
	await _att(40.0)
	Engine.time_scale = 1.0
	var bouge269: int = 0
	for i269 in range(li269.trafic.size()):
		if ((li269.trafic[i269]["coque"] as RefCounted).pos - (avant269[i269] as Vector2)).length() > 3.0:
			bouge269 += 1
	var nav_bouge269: int = 0
	for i2_269 in range(li269.navettes.size()):
		if ((li269.navettes[i2_269]["coque"] as RefCounted).pos - (nav_avant269[i2_269] as Vector2)).length() > 3.0:
			nav_bouge269 += 1
	_ok(bouge269 >= li269.trafic.size() / 3, "les bateaux des habitants naviguent (%d sur %d ont bougé en 40 s)" % [bouge269, li269.trafic.size()])
	_ok(nav_bouge269 >= 4, "les navettes tournent (%d sur 6 ont bougé)" % nav_bouge269)

	# --- on prend la navette à Grand-Ponton
	var gp269: int = li269.indice("grand_ponton")
	var Pgp269: Dictionary = li269.postes[gp269]
	place_player_v35(Pgp269["passerelle"], Vector3(-(Pgp269["axe"] as Vector2).x, 0, -(Pgp269["axe"] as Vector2).y))
	await _att(1.0)
	_ok(_pos().distance_to(Pgp269["passerelle"]) < 1.5 and absf(_pos().y - 1.0) < 0.4, "au bout du ponton de Grand-Ponton, debout (%s)" % str(_pos()))
	if li269._aucune_a_quai(gp269):
		_ok(donjon_v35.prompt(_pos()).contains("quand passe"), "pas de navette à quai : « %s »" % donjon_v35.prompt(_pos()))
		var h269: String = li269.horaires(gp269)
		_ok(h269.contains("Levant") and h269.contains("Couchant") and h269.contains("min"), "elle dit quand passent les deux lignes : %s" % h269.replace("\n", " / "))
	var ligne269: int = -1
	var t4_269: float = 0.0
	Engine.time_scale = 4.0
	while ligne269 < 0 and t4_269 < 600.0:
		for l3_269 in range(2):
			if li269.a_quai(l3_269, gp269) >= 0:
				ligne269 = l3_269
		await _att(2.0)
		t4_269 += 2.0
		if _pos().distance_to(Pgp269["passerelle"]) > 2.0:
			place_player_v35(Pgp269["passerelle"], Vector3(-(Pgp269["axe"] as Vector2).x, 0, -(Pgp269["axe"] as Vector2).y))
	Engine.time_scale = 1.0
	_ok(ligne269 >= 0, "une navette arrive et se met à quai à Grand-Ponton (au bout de %d s)" % int(t4_269))
	if ligne269 < 0:
		return
	var n269: int = li269.a_quai(ligne269, gp269)
	var nav269: Dictionary = li269.navettes[n269]
	var co2_269: RefCounted = nav269["coque"]
	_ok(co2_269.pos.distance_to(Pgp269["centre"]) < 0.5, "%s est à son poste, le long du ponton" % str(nav269["nom"]))
	_ok(donjon_v35.prompt(_pos()).contains("prendre la navette"), "on peut monter : « %s »" % donjon_v35.prompt(_pos()))
	donjon_v35.interact(_pos())
	await _att(0.5)
	_ok(dialogue_v31.opened and bool(nav269["retenue"]), "le matelot demande où l'on descend (la navette attend)")
	var w269: int = li269.suivants(ligne269, gp269)[0]
	riddle_v69.call("d:%d" % w269)
	await _att(0.3)
	_ok(li269.porte() and pl269.nous_porte() and pl269.en_navette() and not dialogue_v31.opened, "on monte à bord, direction %s" % str(vi269.VILLAGES[w269]["nom"]))
	_ok(li269.point_sur() == li269.postes[w269]["passerelle"], "une sauvegarde à bord nous réveillerait sur le ponton d'arrivée")
	_ok(_save_slot(2), "la partie se sauve à bord")
	var tout269: Dictionary = SaveStore.read_slot(2)
	var ps269: Variant = tout269.get("player", tout269.get("pos", null))
	_note(true, "sauvée : %s" % str(ps269).left(120))
	# le voyage
	var t5_269: float = 0.0
	var loin269: float = 0.0
	var depart269: Vector2 = co2_269.pos
	Engine.time_scale = 4.0
	while li269.porte() and t5_269 < 600.0:
		await _att(1.0)
		t5_269 += 1.0
		if li269.porte():
			var noeud269: Node3D = nav269["noeud"]
			loin269 = maxf(loin269, _pos().distance_to(noeud269.global_position))
	Engine.time_scale = 1.0
	_ok(loin269 < 6.0, "pendant le trajet, on reste assis à bord (au plus %.1f m du milieu du bateau)" % loin269)
	_ok(not li269.porte() and not pl269.nous_porte(), "arrivé, on descend (après %d s de jeu)" % int(t5_269))
	await _att(1.0)
	var Pw269: Dictionary = li269.postes[w269]
	_ok(_pos().distance_to(Pw269["passerelle"]) < 2.0 and absf(_pos().y - 1.0) < 0.5, "sur le ponton de %s (%s)" % [str(vi269.VILLAGES[w269]["nom"]), str(_pos().round())])
	_ok(co2_269.pos.distance_to(depart269) > 300.0, "la navette a bien fait la traversée")

	# --- elle s'arrête devant notre bateau, puis repart ; notre bateau bute contre elle
	var b269: Node3D = ma269.bateau
	var cible269: int = -1
	var t6_269: float = 0.0
	Engine.time_scale = 4.0
	while cible269 < 0 and t6_269 < 300.0:
		for n2_269 in range(li269.navettes.size()):
			var c2_269: RefCounted = li269.navettes[n2_269]["coque"]
			var e3_269: Dictionary = c2_269.etape()
			if str(e3_269.get("t", "")) == "va" and float(e3_269["v"]) >= li269.CROISIERE and float(c2_269.vitesse) > 8.0 and (e3_269["to"] as Vector2).distance_to(c2_269.pos) > 150.0:
				cible269 = n2_269
				break
		await _att(1.0)
		t6_269 += 1.0
	Engine.time_scale = 1.0
	_ok(cible269 >= 0, "une navette file en pleine mer")
	if cible269 >= 0:
		var c3_269: RefCounted = li269.navettes[cible269]["coque"]
		var devant269: Vector2 = c3_269.pos + li269.Routes.avant(c3_269.cap) * (c3_269.L * 0.5 + 30.0)
		b269.hull.global_position = Vector3(devant269.x, b269.hull.global_position.y, devant269.y)
		var arret269: bool = false
		for k3_269 in range(40):
			await _att(0.25)
			if float(c3_269.vitesse) < 1.0 and c3_269.gene:
				arret269 = true
				break
		var ecart269: float = c3_269.pos.distance_to(Vector2(b269.hull.global_position.x, b269.hull.global_position.z))
		_ok(arret269 and ecart269 > c3_269.L * 0.5, "devant notre bateau, elle s'arrête (%.1f m/s, à %.0f m de lui)" % [float(c3_269.vitesse), ecart269])
		var bord269: Vector2 = c3_269.pos + Vector2(-li269.Routes.avant(c3_269.cap).y, li269.Routes.avant(c3_269.cap).x) * (c3_269.B * 0.5 - 0.3)
		_ok(ma269.bloque_bateau(Vector3(bord269.x, 0.0, bord269.y)) and li269.bloque(Vector3(bord269.x, 0.0, bord269.y)), "notre bateau bute contre sa coque")
		b269.moor(0)
		await _att(8.0)
		_ok(float(c3_269.vitesse) > 3.0 and not c3_269.gene, "la voie libre, elle repart (%.1f m/s)" % float(c3_269.vitesse))

	# --- envoyé ailleurs pendant qu'elle nous porte : on la quitte
	var n3_269: int = -1
	var v3_269: int = -1
	for n4_269 in range(li269.navettes.size()):
		var e4_269: Dictionary = (li269.navettes[n4_269]["coque"] as RefCounted).etape()
		if str(e4_269.get("t", "")) != "attend" and n4_269 != cible269:
			n3_269 = n4_269
			v3_269 = li269.indice(str(li269.LIGNES[int(li269.navettes[n4_269]["ligne"])]["arrets"][0]))
			break
	li269.monter(n3_269, v3_269)
	await _att(0.3)
	_ok(li269.porte(), "à bord d'une navette en route (mode testeur)")
	place_player_v35(ma269.AIRE + Vector3(0, 0.2, -6.0), Vector3.FORWARD)
	await _att(0.5)
	_ok(not li269.porte() and not pl269.nous_porte() and _pos().distance_to(ma269.AIRE) < 8.0, "envoyé à l'Escale : on a quitté la navette")

	# --- les textes sont traduits
	var manque269: Array = []
	var lg269 = load("res://scripts/langue_v104.gd")
	for code269 in ["en", "es"]:
		lg269.choisir(code269, false)
		for tx269 in ["E : prendre la navette du Levant", "Gâchette : prendre la navette du Couchant", "E : quand passe la navette ?",
				"Bienvenue à bord ! Les navettes de Maréa ne coûtent rien : les Lumens y veillent. Où descends-tu ?", "(Rester sur le ponton)",
				"La navette du Levant passe dans 3 min environ.", "Tu t'assois sur le pont de La Mouette. Tu descendras à Froidécume.", "Escale : Cordelune"]:
			if lg269.t(tx269) == tx269:
				manque269.append("%s : %s" % [code269, str(tx269).left(40)])
	lg269.choisir("fr", false)
	_ok(manque269.is_empty(), "les textes des navettes sont traduits (anglais, espagnol) %s" % str(manque269))

	# --- retour chez nous
	place_player_v35(Vector3(0.0, 3.0, 0.0), Vector3.FORWARD)
	await _att(1.0)
	_ok(str(pl269.lieu) == "terre", "de retour chez nous")
	pl269.load_data({})
