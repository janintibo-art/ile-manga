## V227 : sur Ysmara, on entre partout. Les trois villes notent leurs portes pour maisons_v81 : les 27
## maisons (on entre chez leur habitant), l'auberge de Mycélia, le bar et les quatre boutiques de Pogo, la
## taverne et les trois boutiques de Grouillebourg, les réserves et les remises. On entre (la pièce est
## bâtie ailleurs, loin sous le sol : Ysmara attend, on n'est pas « tombé dans le vide »), on tient debout,
## on ressort devant la porte, sous le ciel d'Ysmara. Dans une boutique, le marchand est la vraie personne
## de la ville, avec son corps à elle (un Givré, une Trogne). La nuit, l'habitant est chez lui.
const NOM := "95_ysmara_dedans"


## Entre par la porte « i » ; vrai si l'on est dedans.
func _entrer227(i227: int) -> bool:
	maisons_v81.enter(i227)
	await _att(0.3)
	for k227 in range(60):
		if not maisons_v81.busy:
			break
		await _att(0.1)
	return maisons_v81.inside and maisons_v81.room != null and is_instance_valid(maisons_v81.room)


func _sortir227() -> void:
	maisons_v81.leave()
	await _att(0.3)
	for k227 in range(60):
		if not maisons_v81.busy:
			break
		await _att(0.1)


## La porte notée à moins de 0,6 m de « p » (-1 : aucune).
func _porte227(p227: Vector3) -> int:
	for i227 in range(maisons_v81.portes.size()):
		if (maisons_v81.portes[i227]["door"] as Vector3).distance_to(p227) < 0.6:
			return i227
	return -1


func _serie() -> void:
	var ys227: Node3D = planete_v222
	ys227.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	maisons_v81.collect()
	var nb227: int = 0
	var chez227: int = 0
	var boutiques227: int = 0
	var remises227: int = 0
	var sans227: Array = []
	for e227 in maisons_v81.portes:
		if not bool((e227 as Dictionary).get("ysmara", false)):
			continue
		nb227 += 1
		if str(e227.get("histoire", "")) == "vide":
			remises227 += 1
		elif str(e227.get("metier", "")) != "":
			boutiques227 += 1
			if e227.get("owner_node", null) == null:
				sans227.append(str(e227.get("nom170", "")))
		else:
			chez227 += 1
			if e227.get("owner_node", null) == null:
				sans227.append(str(e227.get("owner", "")))
	# (V252 : et le quartier de la Glacière, à Pogo : huit maisons, quatre boutiques, trois réserves)
	# (V257 : et Haute-Gelée, l'île des Blobs : douze maisons, quatre boutiques)
	# (V261 : et ses trois quartiers : dix-huit maisons, trois ateliers)
	# (Extension Lunegarde : et la cité de la Meute : vingt-huit maisons, dix boutiques et ateliers)
	_ok(chez227 == 108, "les 108 maisons des six villes ont leur porte (%d)" % chez227)
	_ok(boutiques227 == 32, "trente-deux boutiques, ateliers, auberges et tavernes (%d)" % boutiques227)
	_ok(remises227 == 13, "treize réserves et remises (%d)" % remises227)
	_ok(sans227.is_empty(), "chaque maison, chaque boutique a son habitant (sans : %s)" % str(sans227))
	_ok(not ys227.dedans(), "dehors : Ysmara vit")

	# --- chez un habitant de chaque ville, de jour
	temps_v56.set_hour(11.0)
	await _att(0.5)
	var villes227: Array = [[ys227.nyctals, "sorgho", "Mycélia"], [ys227.givres, "verglas", "Pogo-les-Glaces"], [ys227.trognes, "trogne", "Grouillebourg"], [ys227.eclats, "silex", "Vertige"]]
	for v227 in villes227:
		var chef227: Node3D = v227[0]
		var seuil227: Vector3 = chef227.ville.points["porte_" + str(v227[1])]
		place_player_v35(seuil227 + Vector3(0, 0.2, 0), Vector3.FORWARD)
		await _att(0.8)
		var i227: int = _porte227(seuil227)
		_ok(i227 >= 0 and donjon_v35.prompt(_pos()).contains("entrer"), "%s : devant la porte de %s : « %s »" % [str(v227[2]), str(v227[1]), donjon_v35.prompt(_pos())])
		if i227 < 0:
			continue
		var ok227: bool = await _entrer227(i227)
		_ok(ok227 and str(maisons_v81.scenario) == "chez", "%s : on entre chez l'habitant (histoire : %s)" % [str(v227[2]), str(maisons_v81.scenario)])
		await _att(1.6)
		_ok(ys227.dedans() and maisons_v81.inside and _pos().distance_to(maisons_v81.STAGE) < 40.0, "%s : on reste dans la pièce (Ysmara ne nous « repêche » pas)" % str(v227[2]))
		await _sortir227()
		_ok(not maisons_v81.inside and not ys227.dedans() and _pos().distance_to(seuil227) < 3.0, "%s : on ressort devant la porte (à %.1f m)" % [str(v227[2]), _pos().distance_to(seuil227)])
		await _att(0.8)
		_ok(ys227._we == null or ys227._we.environment == ys227.ciel.env, "%s : dehors, le ciel d'Ysmara" % str(v227[2]))
		_ok(absf(_pos().y - ys227.hauteur(_pos().x, _pos().z)) < 2.5, "%s : les pieds sur le sol d'Ysmara" % str(v227[2]))

	# --- les boutiques : le marchand est la vraie personne, avec son corps
	var bout227: Array = [[ys227.nyctals.ville.objets["auberge"], "lueur", ""], [ys227.givres.ville.objets["bar"], "blizzard", "givre"],
		[ys227.givres.ville.objets["bonnets"], "bise", "givre"], [ys227.trognes.ville.objets["taverne"], "glouton", "trogne"],
		[ys227.trognes.ville.objets["bazar"], "chipote", "trogne"]]
	for b227 in bout227:
		var d227: Vector3 = b227[0]
		var j227: int = _porte227(d227)
		_ok(j227 >= 0, "la boutique de %s a sa porte" % str(b227[1]))
		if j227 < 0:
			continue
		place_player_v35(d227 + Vector3(0, 0.2, 0), Vector3.FORWARD)
		await _att(0.5)
		var ok227b: bool = await _entrer227(j227)
		var m227: Variant = maisons_v81.ctx.get("marchand", null)
		var bon227: bool = ok227b and m227 != null and is_instance_valid(m227) and m227.get("npc") != null
		_ok(bon227, "chez %s : la boutique est bâtie, le marchand est derrière son comptoir (%s)" % [str(b227[1]), str(maisons_v81.scenario)])
		if bon227:
			var npc227: Node = m227.npc
			print("NOTE chez %s : le marchand est %s (%s), %d personne(s) dans la boutique" % [str(b227[1]), str(npc227.display_name), str((npc227.profile as Dictionary).get("id", "")), maisons_v81.people.size()])
			var humains227: int = 0
			for f227b in maisons_v81.people:
				if not (str((f227b.npc.profile as Dictionary).get("groupe", "")) in ["mycelia", "givres", "pogo", "grouillebourg"]):
					humains227 += 1
			_ok(humains227 == 0 or str((npc227.profile as Dictionary).get("id", "")) != str(b227[1]), "chez %s : les clients sont des gens de la ville (%d d'ailleurs)" % [str(b227[1]), humains227])
			var scr227: String = str((npc227.get_script() as Script).resource_path)
			_ok(str((npc227.profile as Dictionary).get("id", "")) == str(b227[1]) and (str(b227[2]) == "" or scr227.contains(str(b227[2]))), "c'est bien %s, avec son corps à lui (%s)" % [str(b227[1]), scr227.get_file()])
		await _att(0.8)
		_ok(ys227.dedans(), "on reste dans la boutique")
		await _sortir227()
		await _att(0.3)

	# --- une remise : personne
	var rm227: Vector3 = ys227.trognes.ville.objets["remise"]
	var k227b: int = _porte227(rm227)
	place_player_v35(rm227 + Vector3(0, 0.2, 0), Vector3.FORWARD)
	await _att(0.6)
	_ok(k227b >= 0 and donjon_v35.prompt(_pos()).contains("remise"), "devant une remise : « %s »" % donjon_v35.prompt(_pos()))
	if k227b >= 0:
		var ok227c: bool = await _entrer227(k227b)
		_ok(ok227c and str(maisons_v81.scenario) == "vide" and maisons_v81.people.is_empty(), "dans la remise : personne (%s)" % str(maisons_v81.scenario))
		await _sortir227()
		await _att(0.3)

	# --- la nuit, l'habitant est chez lui
	temps_v56.set_hour(3.0)
	var chef227b: Node3D = ys227.trognes.by_id["trogne"]
	var seuil227b: Vector3 = ys227.trognes.ville.points["porte_trogne"]
	place_player_v35(seuil227b + Vector3(6.0, 0.2, 0), Vector3.FORWARD)
	var t227: float = 0.0
	while t227 < 90.0 and not bool(chef227b.get("hidden_home")):
		await _att(0.5)
		t227 += 0.5
	_ok(bool(chef227b.get("hidden_home")), "à 3 h, le Grand Chef est rentré chez lui (en %.0f s)" % t227)
	var n227: int = _porte227(seuil227b)
	if n227 >= 0 and bool(chef227b.get("hidden_home")):
		var ok227d: bool = await _entrer227(n227)
		_ok(ok227d and maisons_v81.people.size() == 1, "on entre : il est là (%d personne)" % maisons_v81.people.size())
		if maisons_v81.people.size() == 1:
			var f227: Node = maisons_v81.people[0]
			var s227: String = str((f227.npc.get_script() as Script).resource_path)
			_ok(s227.contains("trogne") and f227.npc.skel.find_child("Oreilles", true, false) != null, "c'est une Trogne, avec ses oreilles (%s)" % s227.get_file())
		await _sortir227()
	temps_v56.set_hour(10.0)

	# --- de retour chez nous : les maisons de notre monde marchent toujours
	ys227.load_data({"lieu": "terre", "voyages": 2})
	await _att(0.5)
	_ok(not maisons_v81.inside and get_node_or_null("Maisons_v81") != null and maisons_v81.process_mode != Node.PROCESS_MODE_DISABLED, "chez nous : les maisons sont éveillées")
	ys227.load_data({})
