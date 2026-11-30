## V221 : les coups spectaculaires. Les coups d'arme passent par coups_v221 : l'entaille de lumière là où le
## coup porte (dans le sens du coup, face au regard ; deux en croix et une vague au sol pour un coup
## critique ; aucune pour les poings), les éclats et la signature de l'âme de chaque arme ; la lame d'énergie
## du coup chargé et son sillage ; les deux anneaux de l'attaque tournoyante ; le sol frappé, le coup final et
## la chute d'un ennemi sans cercle parfait ; l'ennemi vaincu qui se consume puis s'en va en poussière (en
## charbon s'il brûlait, en glace s'il était gelé) ; la traînée de la lame,
## matière vivante ; le ménage (rien ne reste) ; le processeur n'anime rien image par image ; et sans le
## module (ou sans la magie de la V219), les effets d'avant servent encore.
const NOM := "61_coups_spectacle"


func _vider221() -> void:
	for b221 in faune_v132.betes.duplicate():
		if is_instance_valid(b221):
			b221.queue_free()
	faune_v132.betes.clear()
	elements_v143.reset()


## Une bête immobile devant le héros.
func _bete221(kind221: String, avant221: float = 2.5) -> Node3D:
	var q221: Vector3 = _pos() + hero_v28.facing * avant221
	q221.y = _height_at(q221.x, q221.z) + 0.1
	var b221: Node3D = faune_v132.spawn(kind221, q221)
	b221.set_physics_process(false)
	return b221


func _sol221() -> void:
	for k221 in range(60):
		if str(hero_v28.state) == "sol":
			return
		await _att(0.05)


func _lances221(cle221: String) -> int:
	return int(coups_v221.lances.get(cle221, 0))


## Les enfants de ce nom sous le module (sans ceux qui sont en train de disparaître).
func _nommes221(debut221: String) -> Array:
	var liste221: Array = []
	for c221 in coups_v221.get_children():
		if not c221.is_queued_for_deletion() and str(c221.name).contains(debut221):
			liste221.append(c221)
	return liste221


func _vivants221(racine221: Node) -> int:
	var n221: int = 0
	for c221 in racine221.get_children():
		if not c221.is_queued_for_deletion():
			n221 += 1
	return n221


## La forme du ruban que porte cet objet (-1 : ce n'est pas un ruban).
func _forme221(objet221: Variant) -> int:
	var mi221: MeshInstance3D = objet221 as MeshInstance3D
	if mi221 == null or not (mi221.material_override is ShaderMaterial):
		return -1
	var m221: ShaderMaterial = mi221.material_override
	if m221.shader != coups_v221._shader("ruban"):
		return -1
	return int(m221.get_shader_parameter("forme"))


## Les jets de particules en cours sous la magie de la V219.
func _jets221() -> int:
	var n221: int = 0
	for c221 in magie_v219.get_children():
		if c221 is GPUParticles3D and not c221.is_queued_for_deletion():
			n221 += 1
	return n221


## Les vagues au sol en cours (celles de la magie de la V219).
func _vagues221() -> int:
	var n221: int = 0
	for c221 in magie_v219.get_children():
		if c221 is MeshInstance3D and not c221.is_queued_for_deletion() and (c221 as MeshInstance3D).material_override is ShaderMaterial:
			if ((c221 as MeshInstance3D).material_override as ShaderMaterial).shader == magie_v219._shader("onde"):
				n221 += 1
	return n221


## Parmi les effets d'avant ajoutés depuis « depuis221 », combien de cercles parfaits ?
func _cercles221(depuis221: int) -> int:
	var n221: int = 0
	var liste221: Array = combat_fx_v129._fx
	for i221 in range(depuis221, liste221.size()):
		var noeud221: Variant = (liste221[i221] as Dictionary).get("node")
		if is_instance_valid(noeud221) and noeud221 is MeshInstance3D and (noeud221 as MeshInstance3D).has_meta("mat"):
			var mat221: StandardMaterial3D = (noeud221 as MeshInstance3D).get_meta("mat") as StandardMaterial3D
			if mat221 != null and mat221.albedo_texture == combat_fx_v129.ring_tex():
				n221 += 1
	return n221


func _serie() -> void:
	testeur_v78._faune_v132("elfes")
	await _att(0.5)
	faune_v132.enabled = false
	_vider221()
	testeur_v78._pick("h_tout")
	await _att(0.3)
	_close_dialogue_v31()
	await _att(0.2)
	inventory_v28.equip_item("epee")
	await _att(0.3)
	await _sol221()
	testeur_v78.invincible = true
	var cp221: Node3D = coups_v221
	var mg221: Node3D = magie_v219
	var fx221: Node = combat_fx_v129

	var jets0_221: int = _jets221()

	# --- le module
	_ok(cp221 != null and cp221.is_inside_tree(), "le module des coups existe")
	var manque221: Array = []
	for nom221 in cp221.MATIERES:
		if cp221._shader(str(nom221)) == null:
			manque221.append(nom221)
	_ok(cp221.MATIERES.size() == 3 and manque221.is_empty(), "ses trois matières se chargent : le ruban, le corps qui se consume, la cendre (manque : %s)" % str(manque221))
	_ok(bool(cp221.pret()), "il est prêt (la magie de la V219 lui prête sa boîte à outils)")
	_ok(bool(cp221.prechauffe), "ses matières ont été préparées au chargement")
	_ok(not cp221.is_processing() and not cp221.is_physics_processing(), "il ne calcule rien image par image (la carte graphique anime tout)")
	var pale221 := Color(0.66, 0.86, 1.0)
	var prof221: Color = cp221.profond(pale221)
	_ok(prof221.s > pale221.s + 0.2 and prof221.v < pale221.v, "la queue des rubans : la couleur de l'arme, plus saturée et plus sombre (%.2f → %.2f)" % [pale221.s, prof221.s])
	_ok(_vivants221(cp221) == 0, "après la préparation, rien ne traîne sous le module (%d)" % _vivants221(cp221))

	# --- le coup qui porte : par le chemin du jeu
	var cam221: Camera3D = get_viewport().get_camera_3d()
	var f221: Vector3 = hero_v28.facing
	var at221: Vector3 = _pos() + f221 * 1.6 + Vector3.UP * 1.0
	var from221: Vector3 = _pos() + Vector3.UP * 1.0
	var i0_221: int = _lances221("impact")
	var n0_221: int = int(fx221.count.get("impact", 0))
	var enfants_fx221: int = _vivants221(fx221)
	var vieux221: int = fx221._fx.size()
	fx221.impact(at221, false, "epee", from221)
	await _images(2)
	_ok(_lances221("impact") == i0_221 + 1 and int(fx221.count.get("impact", 0)) == n0_221 + 1, "un coup d'épée : le jeu passe par le module")
	_ok(_vivants221(fx221) <= enfants_fx221 and fx221._fx.size() <= vieux221, "plus d'anneau parfait ni d'étincelles en traits droits (%d objets d'avant)" % (_vivants221(fx221) - enfants_fx221))
	var ent221: Array = _nommes221("Entaille_coups")
	_ok(ent221.size() == 1 and _forme221(ent221[0] if ent221.size() > 0 else null) == 1, "une entaille de lumière (%d)" % ent221.size())
	if ent221.size() == 1:
		var e221: MeshInstance3D = ent221[0]
		var vers_oeil221: Vector3 = (cam221.global_position - e221.global_position).normalized()
		_ok(vers_oeil221.dot(e221.global_basis.z.normalized()) > 0.9, "elle fait face au regard (%.2f)" % vers_oeil221.dot(e221.global_basis.z.normalized()))
		_ok(cam221.global_position.distance_to(e221.global_position) < cam221.global_position.distance_to(at221) - 0.1, "elle est devant le corps touché, pas dedans")
		var em221: ShaderMaterial = e221.material_override
		var t0_221: float = float(em221.get_shader_parameter("t"))
		await _images(4)
		_ok(is_instance_valid(e221) and float(em221.get_shader_parameter("t")) > t0_221, "elle se dessine, puis s'efface (%.2f → %.2f)" % [t0_221, float(em221.get_shader_parameter("t"))])
	var obj221: Array = cp221.dernier.get("impact", [])
	var jets221: int = 0
	for objet221 in obj221:
		if is_instance_valid(objet221) and objet221 is GPUParticles3D and (objet221 as GPUParticles3D).get_parent() == mg221:
			jets221 += 1
	_ok(jets221 >= 1, "les éclats sont des particules de la carte graphique (%d jet)" % jets221)
	await _att(0.7)
	_ok(_nommes221("Entaille_coups").is_empty(), "l'entaille a disparu")

	# --- un coup critique : deux entailles en croix, une vague au sol
	var c0_221: int = _lances221("critique")
	var sol0_221: int = 0
	var avant221: Dictionary = {}
	for c221 in mg221.get_children():
		if c221 is MeshInstance3D and not c221.is_queued_for_deletion():
			avant221[c221.get_instance_id()] = true
	var bas221: Vector3 = _pos() + f221 * 1.6
	bas221.y = _height_at(bas221.x, bas221.z) + 0.9
	fx221.impact(bas221, true, "epee_naine", from221)
	await _att(0.12)
	var croix221: Array = _nommes221("Entaille_coups")
	_ok(_lances221("critique") == c0_221 + 1 and croix221.size() == 2, "un coup critique : deux entailles (%d)" % croix221.size())
	if croix221.size() == 2:
		var x1_221: Vector3 = (croix221[0] as Node3D).global_basis.x.normalized()
		var x2_221: Vector3 = (croix221[1] as Node3D).global_basis.x.normalized()
		_ok(absf(x1_221.dot(x2_221)) < 0.6, "elles se croisent (%.0f°)" % rad_to_deg(acos(clampf(absf(x1_221.dot(x2_221)), 0.0, 1.0))))
	var sol1_221: int = 0
	for c221 in mg221.get_children():
		if c221 is MeshInstance3D and not c221.is_queued_for_deletion() and not avant221.has(c221.get_instance_id()):
			sol1_221 += 1
	_ok(sol1_221 >= sol0_221 + 2, "un éclat et une vague au sol (%d objets de plus)" % (sol1_221 - sol0_221))
	await _att(0.8)

	# --- les poings : un choc sourd, pas d'entaille
	fx221.impact(at221, false, "", from221)
	await _images(3)
	_ok(_nommes221("Entaille_coups").is_empty(), "les poings ne laissent pas d'entaille")
	_ok((cp221.dernier.get("impact", []) as Array).size() >= 3, "mais un éclat, des éclats et une bouffée de poussière")
	await _att(0.8)

	# --- l'âme de chaque arme
	var acier221: int = 0
	fx221.impact(at221, false, "epee", from221)
	await _images(2)
	acier221 = (cp221.dernier.get("impact", []) as Array).size()
	await _att(0.5)
	for arme221 in ["epee_naine", "trident_marees", "sabre_corsaire", "lame_coeur", "baton_sorcier", "epee_bois"]:
		fx221.impact(at221, false, arme221, from221)
		await _images(2)
		var n221: int = (cp221.dernier.get("impact", []) as Array).size()
		_ok(n221 == acier221 + 1, "%s : la signature de son âme en plus de l'acier (%d objets, %d pour l'acier)" % [arme221, n221, acier221])
		await _att(0.4)
	var arcs0_221: int = int(mg221.lances.get("arcs", 0))
	fx221.impact(at221, false, "epee_nuees", from221)
	await _images(2)
	_ok(int(mg221.lances.get("arcs", 0)) == arcs0_221 + 1, "la Lame des Nuées : de petits arcs électriques")
	await _att(1.6)

	# --- le coup chargé : la lame d'énergie et son sillage
	var l0_221: int = _lances221("lame")
	var o221: Vector3 = _pos() + Vector3.UP * 1.1
	enfants_fx221 = _vivants221(fx221)
	fx221.slash_wave(o221, f221, "epee")
	await _images(2)
	var lames221: Array = _nommes221("Lame_coups")
	_ok(_lances221("lame") == l0_221 + 1 and lames221.size() == 2, "le coup chargé : deux croissants d'énergie (%d)" % lames221.size())
	_ok(_vivants221(fx221) <= enfants_fx221, "plus le croissant uni d'avant")
	if lames221.size() == 2:
		var grand221: MeshInstance3D = lames221[0]
		_ok(_forme221(grand221) == 0 and float((grand221.material_override as ShaderMaterial).get_shader_parameter("bras")) < 0.5, "leur matière : le ruban, en croissant")
		var d0_221: float = (grand221.global_position - o221).dot(f221)
		var s0_221: float = grand221.scale.x
		var sillage221: GPUParticles3D = null
		for ob221 in cp221.dernier.get("lame", []):
			if is_instance_valid(ob221) and ob221 is GPUParticles3D and not (ob221 as GPUParticles3D).one_shot:
				sillage221 = ob221
		_ok(sillage221 != null and sillage221.emitting and grand221.has_node("Attache_magie"), "un jet de poussière de lumière la suit : son sillage")
		await _att(0.2)
		if is_instance_valid(grand221):
			var d1_221: float = (grand221.global_position - o221).dot(f221)
			_ok(d1_221 > d0_221 + 1.0 and grand221.scale.x > s0_221 * 1.2, "elle file droit devant en grandissant (%.1f m → %.1f m)" % [d0_221, d1_221])
			_ok(sillage221 != null and sillage221.global_position.distance_to(grand221.global_position) < 0.3, "et le sillage la suit")
		await _att(0.45)
		_ok(_nommes221("Lame_coups").is_empty(), "la lame d'énergie se défait et disparaît")
		_ok(sillage221 == null or not is_instance_valid(sillage221) or not sillage221.emitting, "son sillage cesse d'émettre (ses dernières poussières finissent leur vie)")
	await _att(1.6)

	# --- l'attaque tournoyante : deux anneaux de deux bras
	var w0_221: int = _lances221("tourbillon")
	enfants_fx221 = _vivants221(fx221)
	fx221.whirl(_pos(), "epee_naine")
	await _images(2)
	var anneaux221: Array = _nommes221("Anneau_coups")
	_ok(_lances221("tourbillon") == w0_221 + 1 and anneaux221.size() == 2, "la tournoyante : deux anneaux d'énergie (%d)" % anneaux221.size())
	_ok(_vivants221(fx221) <= enfants_fx221, "plus les disques unis ni le cercle parfait d'avant")
	if anneaux221.size() == 2:
		var an221: MeshInstance3D = anneaux221[0]
		_ok(_forme221(an221) == 0 and is_equal_approx(float((an221.material_override as ShaderMaterial).get_shader_parameter("bras")), 2.0), "chacun fait de deux bras qui se poursuivent en spirale")
		var r0_221: float = an221.rotation.y
		var e0_221: float = an221.scale.x
		await _att(0.15)
		if is_instance_valid(an221):
			_ok(absf(an221.rotation.y - r0_221) > 1.0 and an221.scale.x > e0_221, "ils tournent en s'élargissant (%.1f rad)" % absf(an221.rotation.y - r0_221))
		_ok(absf((anneaux221[0] as Node3D).global_position.y - (anneaux221[1] as Node3D).global_position.y) > 0.15 if is_instance_valid(anneaux221[1]) else true, "à deux hauteurs")
	await _att(0.6)
	_ok(_nommes221("Anneau_coups").is_empty(), "les anneaux ont disparu")
	await _att(1.5)

	# --- le sol frappé de toute sa force, le coup final, la chute d'un ennemi : plus de cercles parfaits
	var os0_221: int = _lances221("onde_sol")
	var on0_221: int = int(coups_v141.count.get("onde", 0))
	var vagues0_221: int = _vagues221()
	var avant141_221: int = fx221._fx.size()
	coups_v141.onde_sol(_pos() + f221 * 2.5, 2.4)
	await _images(2)
	_ok(_lances221("onde_sol") == os0_221 + 1 and int(coups_v141.count.get("onde", 0)) == on0_221 + 1, "le coup plongeant : l'onde de choc passe par le module")
	_ok(_vagues221() == vagues0_221 + 2, "deux vagues irrégulières au sol (%d)" % (_vagues221() - vagues0_221))
	_ok(_cercles221(avant141_221) == 0, "plus de cercle parfait (%d)" % _cercles221(avant141_221))
	var pous_sol221: Array = cp221.dernier.get("onde_sol", [])
	_ok(pous_sol221.size() == 2 and pous_sol221[0] is GPUParticles3D, "la poussière roule vers l'extérieur : des bouffées de la carte graphique")
	await _att(1.2)
	var fi0_221: int = _lances221("final")
	vagues0_221 = _vagues221()
	avant141_221 = fx221._fx.size()
	coups_v141.coup_final(_pos() + f221 * 1.5 + Vector3.UP * 1.0, f221, false)
	await _images(2)
	_ok(_lances221("final") == fi0_221 + 1 and _vagues221() == vagues0_221 + 1 and _cercles221(avant141_221) == 0, "le coup final d'un enchaînement : une vague rasante, plus de cercle")
	await _att(1.0)
	var ch0_221: int = _lances221("chute")
	var tombe221: Node3D = _bete221("sanglier")
	await _att(0.2)
	avant141_221 = fx221._fx.size()
	coups_v141._tombe(tombe221, {"dir": f221})
	await _images(2)
	_ok(_lances221("chute") == ch0_221 + 1 and fx221._fx.size() <= avant141_221, "un ennemi qui tombe à terre : un nuage de poussière que l'air roule, plus de pastilles")
	_vider221()
	await _att(1.6)

	# --- l'ennemi vaincu se consume, puis s'en va en poussière
	var m0_221: int = _lances221("mort")
	var bete221: Node3D = _bete221("sanglier")
	await _att(0.3)
	var maillages221: Array = bete221.find_children("*", "MeshInstance3D", true, false)
	bete221.set_physics_process(true)
	bete221.call("_die")
	await _images(2)
	_ok(_lances221("mort") == m0_221 + 1, "un sanglier vaincu : le module s'occupe de son corps")
	var mort221: Array = cp221.dernier.get("mort", [])
	if _ok(mort221.size() == 4 and maillages221.size() > 0, "son corps est fait de %d pièces" % maillages221.size()):
		var voile221: ShaderMaterial = mort221[0]
		var cendre221: ShaderMaterial = mort221[3]
		var voiles221: int = 0
		for mi221 in maillages221:
			if is_instance_valid(mi221) and (mi221 as MeshInstance3D).material_overlay == voile221:
				voiles221 += 1
		_ok(voiles221 == maillages221.size() and voile221.shader == cp221._shader("consume"), "premier temps : un front de braise par-dessus chaque pièce (%d sur %d)" % [voiles221, maillages221.size()])
		_ok(str(mort221[2]) == "", "une mort ordinaire : il devient une forme de lumière")
		await _att(0.8)
		_ok(float(voile221.get_shader_parameter("t")) > 0.2, "le front avance (%.2f)" % float(voile221.get_shader_parameter("t")))
		await _att(0.45)
		var changes221: int = 0
		for mi221 in maillages221:
			if is_instance_valid(mi221) and (mi221 as MeshInstance3D).material_override == cendre221 and (mi221 as MeshInstance3D).material_overlay == null:
				changes221 += 1
		_ok(is_instance_valid(bete221) and changes221 == maillages221.size() and cendre221.shader == cp221._shader("cendre"), "second temps : le corps changé est rongé pour de bon (%d pièces sur %d)" % [changes221, maillages221.size()])
		var pous221: Array = cp221.dernier.get("poussiere", [])
		var jet_p221: GPUParticles3D = pous221[0] as GPUParticles3D if pous221.size() > 0 else null
		_ok(pous221.size() == 2 and jet_p221 != null and jet_p221.amount >= 40, "sa poussière de lumière s'envole (%d objets)" % pous221.size())
		var souffle221: Vector3 = cendre221.get_shader_parameter("souffle")
		_ok(souffle221.length() > 0.9 and souffle221.y > 0.2 and jet_p221 != null and (-jet_p221.global_basis.z).dot(souffle221) > 0.9, "dans le sens du souffle, qui ronge le corps d'un côté d'abord")
		await _att(0.5)
		_ok(float(cendre221.get_shader_parameter("t")) > 0.3, "il s'en va (%.2f)" % float(cendre221.get_shader_parameter("t")))
	await _att(1.4)
	_ok(not is_instance_valid(bete221), "le jeu enlève le corps, comme avant")
	await _att(2.4)

	# --- s'il brûlait : du charbon veiné de braise, de la fumée ; gelé : de la glace, qui se brise vite
	var feu221: Node3D = _bete221("sanglier")
	await _att(0.3)
	elements_v143.enflammer(feu221)
	await _att(0.3)
	feu221.set_physics_process(true)
	feu221.call("_die")
	await _images(2)
	var mf221: Array = cp221.dernier.get("mort", [])
	_ok(mf221.size() == 4 and str(mf221[2]) == "feu", "un ennemi qui brûlait meurt en feu")
	if mf221.size() == 4:
		var reste_f221: Vector3 = (mf221[0] as ShaderMaterial).get_shader_parameter("reste")
		_ok(reste_f221.length() < 0.3 and float((mf221[0] as ShaderMaterial).get_shader_parameter("veines")) > 0.9, "il devient du charbon veiné de braise")
	await _att(1.3)
	_ok((cp221.dernier.get("poussiere", []) as Array).size() == 3, "des braises, et de la fumée en plus (%d objets)" % (cp221.dernier.get("poussiere", []) as Array).size())
	await _att(1.6)
	_vider221()
	await _att(0.3)
	var gel221: Node3D = _bete221("sanglier")
	await _att(0.3)
	elements_v143.geler(gel221, 6.0)
	await _att(0.3)
	var ec0_221: int = int(mg221.lances.get("eclats", 0))
	gel221.set_physics_process(true)
	gel221.call("_die")
	await _images(2)
	var mgel221: Array = cp221.dernier.get("mort", [])
	_ok(mgel221.size() == 4 and str(mgel221[2]) == "gel", "un ennemi gelé meurt gelé")
	await _att(0.6)
	_ok(int(mg221.lances.get("eclats", 0)) == ec0_221 + 1, "il se brise en éclats de glace, presque tout de suite")
	await _att(2.6)
	_vider221()
	await _att(2.6)

	# --- le ménage
	_ok(_vivants221(cp221) == 0, "rien ne reste sous le module (%d)" % _vivants221(cp221))
	_ok(_jets221() <= jets0_221, "plus aucun jet de particules en trop (%d, %d au début)" % [_jets221(), jets0_221])
	for nom_script221 in ["faune_v132", "monstres_v36", "sombreval_v121"]:
		var source221: String = (load("res://scripts/%s.gd" % nom_script221) as GDScript).source_code
		_note(source221.contains("coups_v221.mort("), "%s prévient le module quand un ennemi meurt" % nom_script221)

	# --- la traînée de la lame : une matière vivante, une poussière semée
	var tr221: Node = trainee_v34
	_ok(tr221._neuf() == cp221 and is_equal_approx(float(tr221._vie()), float(tr221.LIFE_V221)), "la traînée de la lame dure un peu plus (%.2f s)" % float(tr221._vie()))
	var sem0_221: int = int(tr221.semees)
	hero_v28.stamina = hero_v28.STAMINA_MAX
	hero_v28.attack()
	var vue221: bool = false
	var jet_vu221: bool = false
	for k221 in range(40):
		await _att(0.02)
		if tr221._points.size() >= 2 and _forme221(tr221._mi) == 2:
			vue221 = true
		if tr221._jet != null and is_instance_valid(tr221._jet) and (tr221._jet as GPUParticles3D).emitting:
			jet_vu221 = true
	_ok(vue221, "un coup d'épée : la traînée est un ruban vivant")
	_ok(int(tr221.semees) > sem0_221 and jet_vu221, "la lame sème une poussière de lumière (%d images)" % (int(tr221.semees) - sem0_221))
	_ok(tr221._jet != null and is_instance_valid(tr221._jet) and (tr221._jet as Node).get_parent() == mg221 and str((tr221._jet as Node).name).begins_with("Poussiere_de_lame"), "par un seul jet, qui suit la lame")
	await _att(1.0)
	await _sol221()
	_ok(tr221._points.is_empty() and (tr221._jet == null or not is_instance_valid(tr221._jet) or not (tr221._jet as GPUParticles3D).emitting), "le coup fini, la traînée s'éteint et le jet se tait")
	await _att(2.0)
	_ok(tr221._jet == null, "puis il s'en va : rien ne reste derrière la lame")

	# --- sans le module, ou sans la magie : les effets d'avant
	var i_sans221: int = int(cp221.lances.get("impact", 0))
	coups_v221 = null
	enfants_fx221 = _vivants221(fx221)
	fx221.impact(at221, false, "epee", from221)
	await _images(2)
	_ok(_vivants221(fx221) > enfants_fx221 and int(cp221.lances.get("impact", 0)) == i_sans221, "sans le module, les effets d'avant servent encore")
	_ok(tr221._neuf() == null and is_equal_approx(float(tr221._vie()), float(tr221.LIFE)), "et la traînée d'avant aussi")
	coups_v221 = cp221
	await _att(0.8)
	magie_v219 = null
	_ok(not bool(cp221.pret()), "sans la magie de la V219, le module n'est pas prêt")
	enfants_fx221 = _vivants221(fx221)
	var i1_221: int = _lances221("impact")
	fx221.impact(at221, false, "epee", from221)
	fx221.slash_wave(o221, f221, "epee")
	fx221.whirl(_pos(), "epee")
	await _images(2)
	_ok(_vivants221(fx221) > enfants_fx221 + 2 and _lances221("impact") == i1_221, "et le jeu se sert des effets d'avant")
	magie_v219 = mg221
	_ok(bool(cp221.pret()), "la magie revenue, il est prêt de nouveau")
	await _att(1.0)
	_vider221()
