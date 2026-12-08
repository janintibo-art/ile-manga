## V259 : la quête du secret des Blobs. Le cercle de lumière du cratère est caché sous terre (une nouvelle
## partie ; une partie d'avant où l'on est déjà monté le garde) ; quatre yeux de pierre, un par ville (posés
## au sol, loin des places des habitants, tournés vers l'île), des habitants en parlent ; on les touche : le
## compte, le rayon, et le quatrième fait sortir le cercle ; là-haut, l'Aïeul Agaragar compte les yeux, dit le
## secret (200 pièces, trois perles) ; les miroirs deviennent des portes vers les villes, les yeux des chemins
## vers l'île ; la sauvegarde.
const NOM := "95_ysmara_yeux"
const Langue259 := preload("res://scripts/langue_v104.gd")


func _serie() -> void:
	var ys259: Node3D = planete_v222
	ys259.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	temps_v56.set_hour(11.0)
	var bl259: Node3D = ys259.blobs
	bl259.load_data({})
	bl259.tous_nes()
	await _att(0.5)
	# une nouvelle partie : le cercle est sous terre, on ne peut pas monter
	_ok(not bool(bl259.cercle_ouvert) and (not bl259._cercle_n.visible or bl259._cercle_n.global_position.y < bl259.cercle.y - 2.0), "une nouvelle partie : le cercle de lumière du cratère est caché sous terre")
	place_player_v35(bl259.cercle + Vector3(0, 0.3, 1.0), Vector3(0, 0, -1))
	await _att(0.5)
	_ok(not ("cercle de lumière" in donjon_v35.prompt(_pos())), "au cratère, rien à faire pour l'instant : « %s »" % donjon_v35.prompt(_pos()))
	# une vieille partie (déjà monté) garde son cercle
	bl259.load_data({"visite": true})
	_ok(bool(bl259.cercle_ouvert), "une partie où l'on est déjà monté garde le cercle ouvert")
	bl259.load_data({})
	# les quatre yeux
	var chefs259: Dictionary = {"mycelia": ys259.nyctals, "pogo": ys259.givres, "grouillebourg": ys259.trognes, "vertige": ys259.eclats}
	_ok(bl259.yeux_n.size() == 4 and bl259.yeux_pos.size() == 4, "quatre yeux de pierre, un par ville")
	var bons259: int = 0
	for v259 in chefs259:
		var p259: Vector3 = bl259.yeux_pos[v259]
		var ville259: Node3D = chefs259[v259].ville
		var loin259: float = INF
		for s259 in ville259.spots:
			var q259: Vector3 = (ville259.spots[s259] as Dictionary)["pos"]
			loin259 = minf(loin259, Vector2(q259.x - p259.x, q259.z - p259.z).length())
		var d259: float = Vector2(p259.x - ville259.centre.x, p259.z - ville259.centre.z).length()
		var sol259: bool = absf(p259.y - ys259.hauteur(p259.x, p259.z)) < 0.05
		print("NOTE œil de %s : à %.1f m du cœur de la ville, à %.1f m de la place d'habitant la plus proche" % [v259, d259, loin259])
		if sol259 and loin259 > 2.9 and d259 < 10.0:
			bons259 += 1
	_ok(bons259 == 4, "chaque œil est au sol, près du cœur de sa ville, loin des places des habitants (%d / 4)" % bons259)
	# des habitants en parlent
	var indices259: int = 0
	for f259 in ["res://scripts/pnj/mycelia_habitants_v223.gd", "res://scripts/pnj/givres_habitants_v224.gd", "res://scripts/pnj/grouillebourg_habitants_v227.gd", "res://scripts/pnj/eclats_habitants_v236.gd"]:
		var src259: String = FileAccess.get_file_as_string(f259)
		if "\"pas_trouve\": \"oeil_" in src259:
			indices259 += 1
	_ok(indices259 == 4, "dans chaque ville, un habitant parle de son œil de pierre (%d / 4)" % indices259)
	# on les touche, un par un
	var ordre259: Array = ["mycelia", "pogo", "grouillebourg", "vertige"]
	for i259 in range(4):
		var v2_259: String = ordre259[i259]
		var p2_259: Vector3 = bl259.yeux_pos[v2_259]
		place_player_v35(p2_259 + Vector3(0, 0.3, 0), Vector3(0, 0, -1))
		await _att(0.8)
		var invite259: String = donjon_v35.prompt(_pos())
		_ok("œil de pierre" in invite259, "à %s, sur la dalle : « %s »" % [v2_259, invite259])
		bl259.toucher_oeil(v2_259)
		await _att(0.3)
		_ok(bool(bl259.yeux[v2_259]) and bl259.nb_yeux() == i259 + 1 and bool(bl259.yeux_n[v2_259].ouvert), "l'œil de %s s'ouvre (%d / 4) : « %s »" % [v2_259, bl259.nb_yeux(), str(message.text).left(50)])
		if i259 == 0:
			_ok(bl259.yeux_n[v2_259]._rayon.visible, "un rayon de lumière file vers l'île")
			_ok("Un œil sur quatre" in str(message.text), "le compte : un sur quatre")
	_ok(bool(bl259.cercle_ouvert) and "cercle" in str(message.text), "le quatrième : le cercle du cratère s'ouvre : « %s »" % str(message.text).right(60))
	_ok(int(ys259.trouvailles().get("yeux_anciens", 0)) == 1 and int(ys259.trouvailles().get("oeil_vertige", 0)) == 1, "trouvailles : les quatre yeux")
	await _att(5.5)
	_ok(bl259._cercle_n.visible and absf(bl259._cercle_n.global_position.y - bl259.cercle.y) < 0.05, "le cercle est sorti de terre")
	place_player_v35(bl259.cercle + Vector3(0, 0.3, 1.0), Vector3(0, 0, -1))
	await _att(0.5)
	_ok("cercle de lumière" in donjon_v35.prompt(_pos()), "au cratère : « %s »" % donjon_v35.prompt(_pos()))
	# là-haut : l'Aïeul dit le secret
	await bl259.monter()
	await _att(1.0)
	var pa259: Node3D = bl259.ville.palais_v258
	bl259.passage = true
	pa259.appliquer(true, true, "livre")
	await bl259.descendre_salle()
	await _att(1.0)
	_ok(bl259.dans_salle(_pos()), "dans la salle des Anciens")
	bl259.ancien("carraghene")
	_ok("Pogo" in str(message.text) and "œil" in str(message.text), "Carraghène salue l'œil de Pogo : « %s »" % str(message.text).left(60))
	var pieces259: int = inventory_v28.count("piece")
	var perles259: int = inventory_v28.count("perle")
	bl259.ancien("agaragar")
	await _att(0.5)
	_ok(bool(bl259.secret) and "secret" in str(message.text), "l'Aïeul dit le secret : « %s »" % str(message.text).left(60))
	await _att(13.5)
	_ok("Lumens" in str(message.text) and inventory_v28.count("piece") == pieces259 + 200 and inventory_v28.count("perle") == perles259 + 3, "puis le cadeau : 200 pièces, trois perles")
	_ok(int(ys259.trouvailles().get("secret_blobs", 0)) == 1, "trouvaille : secret_blobs")
	# les miroirs sont des portes
	var mp259: Dictionary = {}
	for m259 in pa259.miroirs:
		if str(m259["id"]) == "pogo":
			mp259 = m259
	place_player_v35((mp259["devant"] as Vector3) + Vector3(0, 0.2, 0), mp259["dir"])
	await _att(0.6)
	_ok("traverser le miroir vers Pogo" in donjon_v35.prompt(_pos()), "devant le miroir de Pogo : « %s »" % donjon_v35.prompt(_pos()))
	await bl259.traverser("pogo")
	await _att(1.2)
	var po259: Vector3 = bl259.yeux_pos["pogo"]
	_ok(_pos().distance_to(po259) < 3.0 and not bool(bl259.sur_ile) and absf(_pos().y - ys259.hauteur(_pos().x, _pos().z)) < 1.0, "on traverse le miroir : à Pogo, à côté de l'œil (à %.1f m), les pieds sur la banquise" % _pos().distance_to(po259))
	# les yeux sont des chemins vers l'île
	place_player_v35(po259 + Vector3(0, 0.3, 0), Vector3(0, 0, -1))
	await _att(0.6)
	_ok("monter à Haute-Gelée" in donjon_v35.prompt(_pos()), "sur l'œil : « %s »" % donjon_v35.prompt(_pos()))
	await bl259.monter()
	await _att(1.0)
	_ok(bool(bl259.sur_ile) and _pos().distance_to(bl259.ville.arrivee) < 2.0, "l'œil fait monter à Haute-Gelée")
	await bl259.descendre()
	await _att(1.0)
	# la sauvegarde
	var sv259: Dictionary = (ys259.serialize() as Dictionary).get("blobs", {})
	_ok((sv259.get("yeux", {}) as Dictionary).size() == 4 and bool(sv259.get("cercle", false)) and bool(sv259.get("secret", false)), "la sauvegarde garde les yeux, le cercle, le secret")
	bl259.load_data({})
	_ok(not bool(bl259.yeux_n["pogo"].ouvert) and not bool(bl259.cercle_ouvert) and not bool(bl259.secret), "une nouvelle partie : les yeux fermés, le cercle caché")
	bl259.load_data(sv259)
	_ok(bool(bl259.yeux_n["vertige"].ouvert) and bool(bl259.cercle_ouvert) and bl259._cercle_n.visible, "on recharge : les yeux ouverts, le cercle sorti")
	# en anglais et en espagnol (et les textes du château d'Ombrelac, traduits en V259)
	Langue259.choisir("en", false)
	await _images(2)
	var en1_259: String = Langue259.t("E : toucher l'œil de pierre")
	var en2_259: String = Langue259.t(str(bl259.OUVRIR_DIT["pogo"]) + "\n" + "Deux yeux sur quatre sont ouverts.")
	var en3_259: String = Langue259.t("Tu prends %s. (Sceaux : %d sur 4%s) Deux pièces d'or l'accompagnent.%s" % ["le sceau d'Aubin (une lentille de cristal)", 2, "", ""])
	var en4_259: String = Langue259.t("Bienvenue à l'Académie d'Ombrelac. Je suis Aldegonde Vespérine, sa Rectrice. Vous êtes ici chez vous, tant que vous respectez trois choses : le silence de la Bibliothèque, le sommeil des élèves et le jardin de Firmin.")
	_ok(en1_259 == "E: touch the stone eye" and "frost off the slab" in en2_259 and "Two eyes" in en2_259 and "Seals: 2 of 4" in en3_259 and "Aubin's seal" in en3_259 and en4_259.begins_with("Welcome to the Ombrelac Academy"), "en anglais : « %s » / « %s » / « %s » / « %s »" % [en1_259, en2_259.right(34), en3_259.left(50), en4_259.left(40)])
	Langue259.choisir("es", false)
	await _images(2)
	var es1_259: String = Langue259.t("Quête accomplie : %s%s" % ["Le repos de Séraphine", ""])
	var es2_259: String = Langue259.t("L'Aïeul Agaragar : « Va, regarde, reviens. Un monde, ça se regarde comme une soupe sur le feu : souvent, et sans se presser. »")
	_ok(es1_259 == "Misión cumplida: El descanso de Séraphine" and es2_259.begins_with("El Ancestro Agaragar"), "en espagnol : « %s » / « %s »" % [es1_259, es2_259.left(40)])
	Langue259.choisir("fr", false)
	await _images(2)
	bl259.load_data({})
	ys259.load_data({})
	await _att(0.5)
