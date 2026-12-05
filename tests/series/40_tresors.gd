## Les trésors à trouver, V248 (le grand check-up). Rien de ce qu'on ajoute au jeu ne doit empêcher de trouver
## ce qui est caché. Les trésors enterrés de l'île de départ et de la jungle (une croix de bois, un coup de
## pelle, un coffret) ; le coffre de paie de la Mouette Têtue ; un trou ordinaire, qu'on ne recreuse pas ; la
## sauvegarde ; les trappes enterrées du Temple englouti ; les objets de quête : chaque endroit nommé par une
## quête existe, et là où une quête fait creuser, la pelle creuse vraiment (la Râpe d'Or d'Al Dente). Dans
## les maisons : la trappe sous le tapis, la cave et son coffre ; la bibliothèque qui pivote, la pièce secrète
## et son coffre ; les objets de la cave se prennent comme ceux de la pièce. Et E choisit bien : entre
## prendre (V247), ramasser (le sac) et la porte, c'est le plus proche qui gagne.
const NOM := "40_tresors"


## Le héros devant « ou248 » (à 75 cm, tourné vers lui) : là où sa pelle se plante
func _devant248(ou248: Vector3) -> void:
	var sol248: Dictionary = digging_v33.ground_at(ou248 + Vector3(0.0, 0.5, 0.75))
	var y248: float = float((sol248["pos"] as Vector3).y) if not sol248.is_empty() else ou248.y
	place_player_v35(Vector3(ou248.x, y248 + 0.1, ou248.z + 0.75), Vector3(0, 0, -1))
	await _att(0.5)
	if hero_v28 != null:
		hero_v28.facing = Vector3(0, 0, -1)
	await _images(3)


func _coup_de_pelle248() -> void:
	digging_v33._busy = 0.0
	digging_v33.dig_hero()
	await _att(1.3)


## Le point d'interaction dont l'invite commence par « debut248 », s'il est proposé en ce moment (le plus
## proche du héros : une maison peut avoir un coffre dans la pièce et un autre dans la cave)
func _point248(debut248: String) -> Dictionary:
	var best248: Dictionary = {}
	var bd248: float = INF
	for it248 in donjon_v35._interactions:
		var d248: Dictionary = it248
		if not str(d248.get("text", "")).begins_with(debut248):
			continue
		var quand248: Variant = d248.get("when")
		if quand248 is Callable and (quand248 as Callable).is_valid() and not bool((quand248 as Callable).call()):
			continue
		var loin248: float = (d248["pos"] as Vector3).distance_to(_pos())
		if loin248 < bd248:
			bd248 = loin248
			best248 = d248
	return best248


## Aller à ce point et faire E
func _faire248(debut248: String) -> bool:
	var it248: Dictionary = _point248(debut248)
	if it248.is_empty():
		return false
	var p248: Vector3 = it248["pos"]
	place_player_v35(p248 + Vector3(0.0, 0.1, 0.0), Vector3(0, 0, -1))
	await _att(0.4)
	var dit248: String = str(donjon_v35.prompt(_pos()))
	var ok248: bool = dit248.begins_with(debut248)
	if not ok248:
		print("NOTE on attendait « %s », l'invite est « %s »" % [debut248, dit248])
	(it248["call"] as Callable).call()
	await _att(1.6)
	return ok248


func _retirer_pose248(uid248: String) -> void:
	for i248 in range(inventory_v28.pickups.size() - 1, -1, -1):
		if str(inventory_v28.pickups[i248]["uid"]) == uid248:
			var n248: Variant = inventory_v28.pickups[i248]["node"]
			if n248 is Node and is_instance_valid(n248):
				(n248 as Node).queue_free()
			inventory_v28.pickups.remove_at(i248)


func _serie() -> void:
	var D248: Node3D = digging_v33
	if not _note(D248 != null and inventory_v28 != null and donjon_v35 != null, "la pelle, le sac et les fouilles existent"):
		return
	_ranger()
	inventory_v28.add("pelle", 1)

	# ------------------------------------------------------------------ les trésors enterrés
	var n248: int = D248.treasure_spots.size()
	_ok(n248 >= 10, "les cachettes de trésor sont là (%d, sur l'île de départ et dans la jungle)" % n248)
	var bouchees248: Array = []
	for i248 in range(n248):
		var s248: Vector3 = D248.treasure_spots[i248]
		if D248.ground_at(s248 + Vector3(0, 0.5, 0)).is_empty():
			bouchees248.append(str(s248.snapped(Vector3.ONE)))
	_ok(bouchees248.is_empty(), "on peut creuser à chaque cachette : rien n'a été posé dessus %s" % str(bouchees248))
	var actifs248: Array = D248.active_treasures()
	_ok(actifs248.size() == mini(5, n248), "cinq trésors à la fois sont signalés (%d)" % actifs248.size())
	var croix248: int = 0
	var vues248: int = 0
	for a248 in actifs248:
		var m248: Variant = D248._markers.get(a248)
		if m248 is Node3D and is_instance_valid(m248) and (m248 as Node3D).is_visible_in_tree() and (m248 as Node3D).global_position.distance_to(D248.treasure_spots[a248]) < 0.6:
			croix248 += 1
			# une croix se voit d'assez loin : au moins un de ses morceaux est dessiné à 100 m
			for g248 in (m248 as Node3D).find_children("*", "GeometryInstance3D", true, false):
				var vr248: float = (g248 as GeometryInstance3D).visibility_range_end
				if vr248 <= 0.0 or vr248 >= 100.0:
					vues248 += 1
					break
	_ok(croix248 == actifs248.size(), "chacun a sa croix de bois, à sa place (%d)" % croix248)
	_ok(vues248 == actifs248.size(), "et la croix se voit à cent mètres (%d sur %d)" % [vues248, actifs248.size()])
	# rien de ce qu'on a ajouté depuis n'est posé sur une cachette (les petits objets de la V247)
	var genes248: Array = []
	var caches248: Array = D248.treasure_spots.duplicate()
	if D248.mouette_spot != Vector3.INF:
		caches248.append(D248.mouette_spot)
	if prises_v247 != null:
		for o248 in prises_v247.liste:
			var q248: Vector3 = ((o248 as Dictionary)["noeud"] as Node3D).global_position
			for c248 in caches248:
				if Vector2(q248.x - (c248 as Vector3).x, q248.z - (c248 as Vector3).z).length() < 1.5:
					genes248.append(str((o248 as Dictionary)["id"]))
	_ok(genes248.is_empty(), "aucun petit objet à prendre n'est posé sur une cachette %s" % str(genes248))

	# un coup de pelle sur la première
	inventory_v28.equip_item("pelle")
	var t248: int = int(actifs248[0])
	var ou248: Vector3 = D248.treasure_spots[t248]
	var pieces248: int = inventory_v28.count("piece")
	var total248: int = D248.treasures_total
	await _devant248(ou248)
	_ok(str(inventory_v28.equipped) == "pelle" and D248.prompt(_pos()) == "Clic : creuser ici !", "pelle en main près de la croix : « %s »" % D248.prompt(_pos()))
	_ok(door_prompt_v27.text == "Clic : creuser ici !", "c'est ce que dit l'écran (« %s »)" % door_prompt_v27.text)
	await _coup_de_pelle248()
	_ok(D248.treasures_total == total248 + 1 and inventory_v28.count("piece") >= pieces248 + 6, "un coup de pelle : le coffret sort de terre (%d pièces de plus ; « %s »)" % [inventory_v28.count("piece") - pieces248, message.text.left(60)])
	await _images(3)
	_ok(not D248._markers.has(t248) and D248.active_treasures().size() == mini(5, n248 - 1) and not D248.active_treasures().has(t248), "sa croix disparaît, une autre cachette est signalée")

	# le coffre de paie de la Mouette Têtue
	if _ok(D248.mouette_spot != Vector3.INF, "le coffre de paie de la Mouette Têtue a sa cachette %s" % str(D248.mouette_spot.snapped(Vector3.ONE))):
		_ok(not D248.ground_at(D248.mouette_spot + Vector3(0, 0.5, 0)).is_empty(), "on peut y creuser")
		_ok(D248._mouette_marker != null and is_instance_valid(D248._mouette_marker) and D248._mouette_marker.is_visible_in_tree(), "trois pierres plates la signalent")
		var p2_248: int = inventory_v28.count("piece")
		await _devant248(D248.mouette_spot)
		await _coup_de_pelle248()
		_ok(D248.mouette_found and inventory_v28.count("piece") >= p2_248 + 50, "un coup de pelle : le coffre de paie (%d pièces)" % (inventory_v28.count("piece") - p2_248))

	# un trou ordinaire
	var libre248 := Vector3.INF
	for k248 in range(1, 9):
		var e248: Vector3 = ou248 + Vector3(cos(k248 * 0.8) * 4.0, 0.0, sin(k248 * 0.8) * 4.0)
		var g2_248: Dictionary = D248.ground_at(Vector3(e248.x, _height_at(e248.x, e248.z) + 0.5, e248.z))
		if not g2_248.is_empty() and D248._treasure_near(g2_248["pos"]) == -1 and not D248.holes.has(D248._key(g2_248["pos"])) and D248._free(g2_248["pos"]):
			libre248 = g2_248["pos"]
			break
	if _ok(libre248 != Vector3.INF, "du sol nu à côté"):
		var trous248: int = D248.holes.size()
		await _devant248(libre248)
		await _coup_de_pelle248()
		_ok(D248.holes.size() == trous248 + 1, "ailleurs, la pelle fait un trou, et il reste (%d trous)" % D248.holes.size())
		D248._busy = 0.0
		D248.dig_hero()
		await _att(0.3)
		_ok(message.text.contains("déjà creusé"), "on ne creuse pas deux fois au même endroit (« %s »)" % message.text.left(50))

	# la sauvegarde
	var sv248: Dictionary = D248.serialize()
	_ok((sv248["trous"] as Dictionary).size() == D248.holes.size() and int(sv248["tresors_total"]) == D248.treasures_total and bool(sv248["mouette"]) == D248.mouette_found, "la sauvegarde note les trous, les trésors trouvés, le coffre de paie")
	var trouves248: int = D248.treasures_total
	D248.load_data({})
	await _images(3)
	_ok(D248.treasures_total == 0 and D248._markers.has(t248), "une partie neuve : tout est de nouveau enterré")
	D248.load_data(sv248)
	await _images(3)
	_ok(D248.treasures_total == trouves248 and D248.treasures_found.has(t248) and not D248._markers.has(t248) and D248._hole_nodes.size() >= 1, "au chargement, tout est comme on l'a laissé (%d trous redessinés)" % D248._hole_nodes.size())
	D248.load_data({})
	await _images(3)

	# ------------------------------------------------------------------ les trappes du Temple englouti
	var trappes248: Dictionary = donjon_v35._traps
	_ok(trappes248.size() >= 1, "le Temple englouti a ses trappes enterrées (%d)" % trappes248.size())
	var une248: String = ""
	for id248 in trappes248:
		var tp248: Vector3 = trappes248[id248]["pos"]
		var enterree248: bool = int(donjon_v35.state["trappe_" + str(id248)]) == 0
		if enterree248:
			_ok(not D248.ground_at(tp248 + Vector3(0, 0.5, 0)).is_empty(), "la trappe « %s » peut être déterrée %s" % [str(id248), str(tp248.snapped(Vector3.ONE))])
			if une248 == "":
				une248 = str(id248)
	if une248 != "":
		await _devant248(trappes248[une248]["pos"])
		await _coup_de_pelle248()
		_ok(int(donjon_v35.state["trappe_" + une248]) == 1, "un coup de pelle : la trappe apparaît (« %s »)" % message.text.left(50))
		donjon_v35.state["trappe_" + une248] = 0
		donjon_v35._apply_state()
		D248.load_data({})
		await _images(3)

	# ------------------------------------------------------------------ les objets de quête à trouver
	var manquants248: Array = []
	var endroits248: int = 0
	var a_creuser248: Array = []
	for q2_248 in journal_v56.QUETES:
		var etapes248: Array = (q2_248 as Dictionary).get("etapes", [])
		for j248 in range(etapes248.size()):
			var et248: Dictionary = etapes248[j248]
			var noms248: Array = []
			noms248.append_array(et248.get("lieux", []))
			noms248.append_array(et248.get("apparait", []))
			if str(et248.get("type", "")) == "creuser":
				noms248.append(et248["lieu"])
				a_creuser248.append([str(q2_248["id"]), j248, str(et248["lieu"]), str(et248["objet"])])
			for nm248 in noms248:
				endroits248 += 1
				if not journal_v56.lieux.has(str(nm248)):
					manquants248.append("%s : %s" % [str(q2_248["id"]), str(nm248)])
	_ok(endroits248 >= 40 and manquants248.is_empty(), "chaque endroit où une quête cache un objet existe (%d endroits) %s" % [endroits248, str(manquants248)])
	_ok(a_creuser248.size() >= 2, "des quêtes font creuser (%d)" % a_creuser248.size())
	for c2_248 in a_creuser248:
		var qid248: String = c2_248[0]
		var w248: Vector3 = journal_v56.lieux.get(str(c2_248[2]), Vector3.INF)
		if not _ok(w248 != Vector3.INF, "quête « %s » : l'endroit où creuser existe" % qid248):
			continue
		var gq248: Dictionary = D248.ground_at(Vector3(w248.x, w248.y + 0.5, w248.z))
		if gq248.is_empty():
			# (l'endroit est donné à plat : on prend la hauteur du sol)
			var hq248: Dictionary = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(w248.x, w248.y + 30.0, w248.z), Vector3(w248.x, w248.y - 30.0, w248.z), 1))
			if not hq248.is_empty():
				w248 = hq248["position"]
				gq248 = D248.ground_at(w248 + Vector3(0, 0.5, 0))
		if not _ok(not gq248.is_empty(), "quête « %s » : la pelle peut creuser à l'endroit dit %s" % [qid248, str(w248.snapped(Vector3.ONE))]):
			continue
		# la quête en est à cette étape : un coup de pelle, l'objet est dans le sac
		var avant248: Variant = journal_v56.states.get(qid248)
		var sac248: int = inventory_v28.count(str(c2_248[3]))
		journal_v56.states[qid248] = {"etat": "en_cours", "etape": int(c2_248[1])}
		inventory_v28.equip_item("pelle")
		await _devant248(gq248["pos"])
		await _coup_de_pelle248()
		_ok(inventory_v28.count(str(c2_248[3])) == sac248 + 1, "quête « %s » : un coup de pelle, et l'objet est dans le sac (« %s »)" % [qid248, message.text.left(50)])
		if avant248 == null:
			journal_v56.states.erase(qid248)
		else:
			journal_v56.states[qid248] = avant248
		# (ce que l'étape suivante a pu poser dans le monde)
		for i3_248 in range(inventory_v28.pickups.size() - 1, -1, -1):
			if str(inventory_v28.pickups[i3_248]["uid"]).begins_with("q56_%s_" % qid248):
				_retirer_pose248(str(inventory_v28.pickups[i3_248]["uid"]))
		D248.load_data({})
		await _images(3)
	_ranger()
	inventory_v28.equip_item("")

	# ------------------------------------------------------------------ dans les maisons
	await _cave248()
	await _secret248()

	# ------------------------------------------------------------------ E : le plus proche gagne
	await _priorites248()
	_ranger()


func _attendre_maison248() -> void:
	await _att(0.5)
	for k248 in range(80):
		if not maisons_v81.busy:
			break
		await _att(0.1)


## Entre dans la maison la plus proche avec cette histoire, comme si on n'y était jamais venu
func _visiter248(histoire248: String) -> String:
	var M248: Node3D = maisons_v81
	_ranger()
	place_player_v35(Vector3(0.0, _height_at(0.0, 0.0) + 0.3, 0.0), Vector3.FORWARD)
	await _att(0.5)
	testeur_v78._visit(histoire248)
	await _attendre_maison248()
	if not M248.inside:
		return ""
	var ici248: String = str(M248.cur["id"])
	var porte248: int = -1
	for i248 in range(M248.portes.size()):
		if str(M248.portes[i248]["id"]) == ici248:
			porte248 = i248
	# on oublie ce qu'une autre série y a peut-être fait (le tapis soulevé, le coffre ouvert, un objet déplacé)
	M248._teardown()
	M248.etat.erase(ici248)
	if prises_v247 != null and prises_v247.state.get("lieux") is Dictionary:
		(prises_v247.state["lieux"] as Dictionary).erase(ici248)
	place_player_v35((M248.portes[porte248]["door"] as Vector3) + Vector3.UP * 0.1, -(M248.portes[porte248]["out"] as Vector3))
	await _att(0.2)
	M248.force_scenario = histoire248
	M248.enter(porte248)
	await _attendre_maison248()
	return ici248 if M248.inside else ""


## Les objets à prendre de cette maison dont la clé commence par ce préfixe (« cave: », « secret: »)
func _objets248(ici248: String, prefixe248: String) -> Array:
	var out248: Array = []
	for o248 in prises_v247.de_lieu(ici248):
		if str((o248 as Dictionary)["k"]).begins_with(prefixe248):
			out248.append(o248)
	return out248


## Se mettre devant un objet et le prendre (E), puis le remettre
func _prendre248(o248: Dictionary, quoi248: String) -> void:
	var q248: Vector3 = (o248["noeud"] as Node3D).global_position
	# du côté où il y a de la place : on essaie les quatre côtés
	for d248 in [Vector3(0, 0, 0.7), Vector3(0.7, 0, 0), Vector3(-0.7, 0, 0), Vector3(0, 0, -0.7)]:
		var p248: Vector3 = Vector3(q248.x, _pos().y, q248.z) + d248
		place_player_v35(p248 + Vector3(0, 0.1, 0), -(d248 as Vector3))
		await _att(0.5)
		if hero_v28 != null:
			hero_v28.facing = -(d248 as Vector3).normalized()
		await _att(0.3)
		if is_same(prises_v247.courant, o248) or (not prises_v247.courant.is_empty() and str(prises_v247.courant["lieu"]) == str(o248["lieu"])):
			break
	var vise248: Dictionary = prises_v247.courant
	if not _ok(not vise248.is_empty() and str(donjon_v35.prompt(_pos())).begins_with("E : prendre"), "%s : l'invite « %s »" % [quoi248, str(donjon_v35.prompt(_pos()))]):
		return
	await _appui(KEY_E)
	await _att(0.3)
	_ok(prises_v247.tient() and is_same(prises_v247.tenu, vise248), "%s : E, et il est dans la main (%s)" % [quoi248, prises_v247.nom(vise248)])
	prises_v247.remettre(vise248)
	await _att(0.2)


func _cave248() -> void:
	var M248: Node3D = maisons_v81
	var ici248: String = await _visiter248("cave")
	if not _ok(ici248 != "" and M248.annexes.size() >= 1, "une maison à cave (%s)" % ici248):
		return
	_ok(not _point248("E : soulever le tapis").is_empty() and _point248("E : descendre à la cave").is_empty(), "un tapis au milieu de la pièce ; la trappe ne se voit pas encore")
	await _faire248("E : soulever le tapis")
	_ok(bool(M248.state().get("tapis", false)) and not _point248("E : descendre à la cave").is_empty(), "sous le tapis, la trappe")
	await _faire248("E : descendre à la cave")
	_ok(prises_v247.piece_de(_pos()) == 1, "on descend dans la cave %s" % str((_pos() - M248.STAGE).snapped(Vector3.ONE)))
	var or248: int = inventory_v28.count("piece")
	var vu248: bool = await _faire248("E : ouvrir le coffre")
	_ok(vu248 and bool(M248.state().get("coffre_cave", false)), "au fond, le coffre s'ouvre (%d pièces de plus)" % (inventory_v28.count("piece") - or248))
	var encore248: Dictionary = _point248("E : ouvrir le coffre")
	_ok(encore248.is_empty() or prises_v247.piece_de(encore248["pos"]) != 1, "une fois pour toutes")
	await _faire248("E : remonter l'échelle")
	_ok(prises_v247.piece_de(_pos()) == 0, "l'échelle remonte dans la pièce")
	_ranger()
	# V248 : les objets d'une cave se prennent comme ceux de la pièce : on cherche une cave à confitures
	# (« Réserve de Mamie. 412 pots. Prends-en un, va. »)
	var pots248: Array = []
	var chez248: String = ""
	var essais248: int = 0
	for i248 in range(M248.portes.size()):
		if essais248 >= 14 or str(M248.portes[i248].get("owner", "")) != "" or str(M248.portes[i248].get("histoire", "")) != "":
			continue
		essais248 += 1
		place_player_v35((M248.portes[i248]["door"] as Vector3) + Vector3.UP * 0.1, -(M248.portes[i248]["out"] as Vector3))
		await _att(0.2)
		M248.force_scenario = "cave"
		M248.enter(i248)
		await _attendre_maison248()
		if M248.inside:
			chez248 = str(M248.cur["id"])
			pots248 = _objets248(chez248, "cave:")
			if pots248.size() >= 20:
				break
			M248._teardown()
			await _att(0.1)
	M248.force_scenario = ""
	if _ok(pots248.size() >= 20, "une cave à confitures : ses pots sont inscrits avec les objets de la maison (%d pots, %s, %d maisons essayées)" % [pots248.size(), chez248, essais248]):
		# un pot du rang du bas, au milieu
		var pot248: Dictionary = pots248[0]
		for o248 in pots248:
			var q248: Vector3 = ((o248 as Dictionary)["noeud"] as Node3D).global_position
			if q248.y < ((pot248["noeud"] as Node3D).global_position.y) - 0.01:
				pot248 = o248
		_ok(prises_v247.piece_de((pot248["noeud"] as Node3D).global_position) == 1, "ils sont bien dans la cave")
		if not bool(M248.state().get("tapis", false)):
			await _faire248("E : soulever le tapis")
		await _faire248("E : descendre à la cave")
		await _prendre248(pot248, "dans la cave")
		# posé ailleurs, on le retrouve en revenant
		if prises_v247.courant.is_empty():
			await _att(0.3)
		var vise248: Dictionary = prises_v247.courant
		if not vise248.is_empty():
			prises_v247.prendre(vise248)
			await _att(0.2)
			place_player_v35(M248.STAGE + Vector3(0.0, M248.CAVE_DY + 0.1, 0.5), Vector3(0, 0, 1))
			await _att(0.4)
			prises_v247.poser()
			var t248: float = 0.0
			while t248 < 4.0 and str(vise248.get("etat", "")) == "vol":
				await _att(0.1)
				t248 += 0.1
			var la248: Vector3 = (vise248["noeud"] as Node3D).global_position
			var cle248: String = str(vise248["k"])
			_ok(cle248.begins_with("cave:") and prises_v247._lu(chez248).has(cle248), "un pot posé ailleurs dans la cave est noté (%s)" % cle248)
			var porte2_248: int = -1
			for j248 in range(M248.portes.size()):
				if str(M248.portes[j248]["id"]) == chez248:
					porte2_248 = j248
			M248._teardown()
			place_player_v35((M248.portes[porte2_248]["door"] as Vector3) + Vector3.UP * 0.1, -(M248.portes[porte2_248]["out"] as Vector3))
			await _att(0.2)
			M248.force_scenario = "cave"
			M248.enter(porte2_248)
			await _attendre_maison248()
			M248.force_scenario = ""
			var revenu248: Dictionary = prises_v247.par_id(chez248 + ":" + cle248)
			_ok(not revenu248.is_empty() and (revenu248["noeud"] as Node3D).global_position.distance_to(la248) < 0.1, "en revenant dans la maison, il est là où on l'a laissé")
			if prises_v247.state.get("lieux") is Dictionary:
				(prises_v247.state["lieux"] as Dictionary).erase(chez248)
	_ranger()


func _secret248() -> void:
	var M248: Node3D = maisons_v81
	var ici248: String = await _visiter248("biblio")
	if not _ok(ici248 != "" and M248.annexes.size() >= 1, "une maison à bibliothèque (%s)" % ici248):
		return
	_ok(not _point248("E : tirer le livre rouge").is_empty() and _point248("E : entrer dans le passage secret").is_empty(), "un livre rouge qui dépasse ; le passage ne se voit pas encore")
	await _faire248("E : tirer le livre rouge")
	await _att(2.2)
	_ok(bool(M248.state().get("passage", false)) and not _point248("E : entrer dans le passage secret").is_empty(), "la bibliothèque pivote : un passage")
	await _faire248("E : entrer dans le passage secret")
	_ok(prises_v247.piece_de(_pos()) == 2, "on entre dans la pièce secrète %s" % str((_pos() - M248.STAGE).snapped(Vector3.ONE)))
	var or248: int = inventory_v28.count("piece") + inventory_v28.count("piece_or")
	var vu248: bool = await _faire248("E : ouvrir le coffre")
	_ok(vu248 and bool(M248.state().get("coffre_secret", false)), "son coffre s'ouvre (%d pièces de plus)" % (inventory_v28.count("piece") + inventory_v28.count("piece_or") - or248))
	var au_secret248: Array = _objets248(ici248, "secret:")
	print("NOTE la pièce secrète de %s : %d objets à prendre" % [ici248, au_secret248.size()])
	if not au_secret248.is_empty():
		await _prendre248(au_secret248[0], "dans la pièce secrète")
	# dans la pièce : les livres empilés se prennent ; ceux de la bibliothèque qui pivote restent avec elle
	await _faire248("E : repasser par la bibliothèque")
	_ok(prises_v247.piece_de(_pos()) == 0, "on repasse par la bibliothèque")
	var livres248: int = 0
	for o248 in _objets248(ici248, ""):
		if str((o248 as Dictionary)["sorte"]) == "livre" and not str((o248 as Dictionary)["k"]).contains(":"):
			livres248 += 1
	_ok(livres248 >= 4, "les livres empilés de la pièce se prennent (%d)" % livres248)
	_ranger()


func _priorites248() -> void:
	var P248: Node3D = prises_v247
	_ranger()
	inventory_v28.equip_item("")
	await _poser(Vector3(15.0, _height_at(15.0, 13.0) + 0.2, 13.0), Vector3(0, 0, -1))
	if hero_v28 != null:
		hero_v28.facing = Vector3(0, 0, -1)
	await _att(0.7)
	if not _ok(not P248.courant.is_empty() and door_prompt_v27.text.begins_with("E : prendre"), "devant la caisse du village, seul : « %s »" % door_prompt_v27.text):
		return
	var objet248: Dictionary = P248.courant
	var q248: Vector3 = (objet248["noeud"] as Node3D).global_position
	var d248: float = Vector2(q248.x - _pos().x, q248.z - _pos().z).length()
	# un objet à ramasser (pour le sac) plus près que le pot : E le ramasse
	var pres248: Vector3 = _pos() + Vector3(0.0, 0.0, -0.3)
	pres248.y = _height_at(pres248.x, pres248.z) + 0.05
	inventory_v28.spawn_pickup("essai248_pres", "coquillage", 1, pres248)
	await _att(0.5)
	var coq248: int = inventory_v28.count("coquillage")
	_ok(P248.courant.is_empty() and door_prompt_v27.text.begins_with("E : ramasser"), "un coquillage à 30 cm, le pot à %d cm : « %s »" % [int(d248 * 100.0), door_prompt_v27.text])
	await _appui(KEY_E)
	await _att(0.7)
	_ok(inventory_v28.count("coquillage") == coq248 + 1 and not P248.tient(), "E ramasse le coquillage, pas le pot")
	_retirer_pose248("essai248_pres")
	await _att(0.4)
	_ok(not P248.courant.is_empty() and door_prompt_v27.text.begins_with("E : prendre"), "le coquillage ramassé, l'invite revient au pot : « %s »" % door_prompt_v27.text)
	# un objet à ramasser plus loin que le pot : E prend le pot
	var loin248: Vector3 = _pos() + Vector3(0.0, 0.0, 1.3)
	loin248.y = _height_at(loin248.x, loin248.z) + 0.05
	inventory_v28.spawn_pickup("essai248_loin", "coquillage", 1, loin248)
	await _att(0.5)
	_ok(not P248.courant.is_empty() and door_prompt_v27.text.begins_with("E : prendre"), "un coquillage à 1,30 m, le pot à %d cm : « %s »" % [int(d248 * 100.0), door_prompt_v27.text])
	await _appui(KEY_E)
	await _att(0.4)
	_ok(P248.tient(), "E prend le pot")
	if P248.tient():
		P248.remettre(P248.tenu)
	_retirer_pose248("essai248_loin")
	await _att(0.3)

	# la porte d'une maison du village : plus près que la chope, E ouvre la porte ; plus loin, E prend la chope
	var fait248: bool = false
	for porte248 in houses_v27.doors:
		var c248: Vector3 = (porte248 as Dictionary)["center"]
		for dir248 in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
			var h248: Vector3 = c248 + (dir248 as Vector3) * 0.8
			var k248: Vector3 = h248 + (dir248 as Vector3) * 1.0
			h248.y = _height_at(h248.x, h248.z)
			k248.y = _height_at(k248.x, k248.z)
			if absf(h248.y - c248.y) > 1.2 or absf(k248.y - h248.y) > 0.4 or not _voie_libre(c248 + (dir248 as Vector3) * 0.4 + Vector3(0, h248.y - c248.y, 0), k248):
				continue
			await _poser(h248 + Vector3(0, 0.15, 0), dir248)
			if _pos().distance_to(h248) > 0.5 or houses_v27.nearest(_pos()) < 0:
				continue
			var chope248: Dictionary = P248.dehors("essai248", "chope", k248 + Vector3(0, 0.02, 0))
			if hero_v28 != null:
				hero_v28.facing = dir248
			await _att(0.7)
			var a_la_porte248: String = door_prompt_v27.text
			_ok(P248.courant.is_empty() and a_la_porte248.contains("la porte"), "une chope à 1 m, la porte à 80 cm : « %s »" % a_la_porte248)
			await _poser(k248 - (dir248 as Vector3) * 0.4 + Vector3(0, 0.15, 0), dir248)
			if hero_v28 != null:
				hero_v28.facing = dir248
			await _att(0.7)
			_ok(is_same(P248.courant, chope248) and door_prompt_v27.text.begins_with("E : prendre"), "un pas vers la chope (40 cm ; la porte à 1,40 m) : « %s »" % door_prompt_v27.text)
			P248.liste.erase(chope248)
			(chope248["noeud"] as Node3D).queue_free()
			P248.courant = {}
			fait248 = true
			break
		if fait248:
			break
	_ok(fait248, "une porte du village où faire l'essai")
