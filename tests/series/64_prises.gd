## V247 : prendre, porter, poser, lancer et casser les petits objets (prises_v247.gd).
## Dehors, sur l'île de départ : les vingt objets (le feu de camp, les caisses, la teuf) se calent sur ce qui
## est dessous ; devant un objet, l'invite « E : prendre… » ; E le met dans la main (l'arme se range), E tapé
## le pose devant soi (l'arme revient), E tenu le lance ; ce qui est déplacé est noté dans la sauvegarde ;
## une bouteille lancée se brise ; un objet lâché au-dessus d'un autre se pose dessus ; dans la mer, il est
## perdu jusqu'au lendemain ; au casque (gestes simulés), la main près de l'objet le trouve, la main qui
## s'ouvre le lance avec son élan ; à l'aube tout revient en place.
## Dans une maison (« La famille à table ») : la vaisselle de la table, les bocaux, les casseroles et le
## pain de la cuisine se prennent ; ce qu'on déplace reste là quand on ressort et qu'on revient ; la
## vaisselle cassée fait protester la famille, la popularité baisse, à la troisième casse on est mis dehors ;
## un objet qu'on emporte sort avec nous ; la partie chargée garde tout.
const NOM := "prises"
const Pop247 = preload("res://scripts/popularite_v120.gd")


func _obj247(k247: String) -> Dictionary:
	return prises_v247.par_id("dehors:" + k247)


func _noeud247(o247: Dictionary) -> Node3D:
	return o247["noeud"] as Node3D


func _attendre_pose247(o247: Dictionary, maxi247: float = 4.0) -> void:
	var t247: float = 0.0
	while t247 < maxi247 and str(o247.get("etat", "")) == "vol":
		await _att(0.1)
		t247 += 0.1


func _serie() -> void:
	var P247: Node3D = prises_v247
	if not _note(P247 != null, "le module des petits objets existe"):
		return
	_ranger()
	_ok(P247.de_lieu("dehors").size() == 20, "vingt objets sur l'île de départ (%d)" % P247.de_lieu("dehors").size())
	# ------------------------------------------------------------------ dehors : les caisses du village
	var pot247: Dictionary = _obj247("caisse_pot_1")
	_ok(not pot247.is_empty() and str(pot247["sorte"]) == "pot_fleurs", "un pot de fleurs sur une caisse du village")
	var sol247: float = _height_at(15.0, 13.0)
	await _poser(Vector3(15.0, sol247 + 0.2, 13.0), Vector3(0, 0, -1))
	await _att(0.6)
	var a_caler247: int = 0
	for o1_247 in P247.de_lieu("dehors"):
		if (o1_247 as Dictionary).has("a_poser"):
			a_caler247 += 1
	_ok(a_caler247 == 0, "tous les objets de l'île se sont calés sur ce qui est dessous (reste %d)" % a_caler247)
	var py247: float = _noeud247(pot247).global_position.y - _height_at(15.0, 12.2)
	_ok(py247 > 0.45 and py247 < 0.75, "le pot de fleurs est posé sur la caisse (%.2f m au-dessus du sol)" % py247)
	var ch247: Dictionary = _obj247("feu_chope_1")
	var cy247: float = _noeud247(ch247).global_position.y - _height_at(1.5, 2.9)
	_ok(absf(cy247) < 0.3, "la chope du feu de camp est par terre (%.2f)" % cy247)
	# l'invite, E : prendre
	if hero_v28 != null:
		hero_v28.facing = Vector3(0, 0, -1)
	await _att(0.3)
	_ok(not P247.courant.is_empty(), "devant la caisse, un objet à portée (%s)" % str(P247.courant.get("id", "")))
	_ok(str(donjon_v35.prompt(_pos())).begins_with("E : prendre"), "l'invite : %s" % str(donjon_v35.prompt(_pos())))
	inventory_v28.add("epee_bois", 1)
	inventory_v28.equip_item("epee_bois")
	var arme247: String = str(inventory_v28.equipped)
	var vise247: Dictionary = P247.courant
	await _appui(KEY_E)
	await _att(0.2)
	_ok(P247.tient() and is_same(P247.tenu, vise247), "E : l'objet est dans la main")
	_ok(_noeud247(vise247).get_parent() != P247 and _noeud247(vise247).global_position.distance_to(_pos() + Vector3(0, 1.0, 0)) < 1.2, "il suit la main du héros")
	_ok(arme247 != "" and str(inventory_v28.equipped) == "", "l'arme se range le temps qu'on le tient (%s)" % arme247)
	_ok(str(donjon_v35.prompt(_pos())).begins_with("E : poser"), "l'invite devient : %s" % str(donjon_v35.prompt(_pos())))
	# E tapé : posé devant soi
	if hero_v28 != null:
		hero_v28.facing = Vector3(0, 0, 1)
	await _att(0.15)
	await _appui(KEY_E)
	await _attendre_pose247(vise247)
	_ok(not P247.tient() and str(vise247["etat"]) == "pose", "E tapé : l'objet est posé")
	var dp247: Vector3 = _noeud247(vise247).global_position
	_ok(Vector2(dp247.x - _pos().x, dp247.z - _pos().z).length() < 1.3 and dp247.z > _pos().z and absf(dp247.y - _height_at(dp247.x, dp247.z)) < 0.25, "devant soi, par terre (à %.1f m)" % Vector2(dp247.x - _pos().x, dp247.z - _pos().z).length())
	_ok(str(inventory_v28.equipped) == arme247, "l'arme revient dans la main")
	_ok(str(vise247["etat"]) == "pose" and _noeud247(vise247).visible, "un pot posé doucement ne se casse pas")
	_ok(((P247.state["lieux"] as Dictionary).get("dehors", {}) as Dictionary).has(str(vise247["k"])), "sa nouvelle place est notée dans la sauvegarde")
	# E tenu : lancé
	var pomme247: Dictionary = _obj247("caisse_pomme_1")
	_ok(P247.prendre(pomme247), "on prend une pomme")
	if hero_v28 != null:
		hero_v28.facing = Vector3(0, 0, 1)
	_touche(KEY_E, true)
	await _att(0.9)
	_touche(KEY_E, false)
	await _images(3)
	_ok(not P247.tient() and str(pomme247["etat"]) == "vol", "E tenu puis lâché : la pomme est lancée")
	await _attendre_pose247(pomme247, 6.0)
	var lp247: Vector3 = _noeud247(pomme247).global_position
	_ok(str(pomme247["etat"]) == "pose" and Vector2(lp247.x - _pos().x, lp247.z - _pos().z).length() > 3.0, "elle retombe plus loin (à %.1f m)" % Vector2(lp247.x - _pos().x, lp247.z - _pos().z).length())
	_ok(absf(lp247.y - _height_at(lp247.x, lp247.z)) < 0.4, "sur le sol (%.2f)" % (lp247.y - _height_at(lp247.x, lp247.z)))
	# ------------------------------------------------------------------ la teuf : casser, empiler
	var bout247: Dictionary = _obj247("teuf_bouteille")
	var gob1_247: Dictionary = _obj247("teuf_gobelet_1")
	var gob2_247: Dictionary = _obj247("teuf_gobelet_2")
	await _poser(Vector3(-11.6, _height_at(-11.6, 53.0) + 0.2, 53.0), Vector3(0, 0, -1))
	await _att(0.5)
	var ty247: float = _noeud247(gob1_247).global_position.y - _height_at(-11.9, 51.4)
	_ok(ty247 > 0.25 and ty247 < 0.6, "les gobelets sont sur la table basse de la teuf (%.2f m)" % ty247)
	_ok(P247.prendre(bout247), "on prend la bouteille")
	var brises0_247: int = int((P247.state["comptes"] as Dictionary).get("brises", 0))
	if hero_v28 != null:
		hero_v28.facing = Vector3(1, 0, 0)
	P247.lancer(1.0)
	await _att(2.5)
	_ok(str(bout247["etat"]) == "casse" and not _noeud247(bout247).visible, "la bouteille lancée se brise")
	_ok(int((P247.state["comptes"] as Dictionary).get("brises", 0)) == brises0_247 + 1 and str(((P247.state["lieux"] as Dictionary)["dehors"] as Dictionary).get("teuf_bouteille", "")) == "c", "c'est noté (cassée)")
	# empiler : un gobelet lâché au-dessus de l'autre se pose dessus
	_ok(P247.prendre(gob1_247), "on prend un gobelet")
	var g2p247: Vector3 = _noeud247(gob2_247).global_position
	P247._decrocher(gob1_247)
	_noeud247(gob1_247).global_transform = Transform3D(Basis(), g2p247 + Vector3(0, 0.5, 0))
	P247._lacher(gob1_247, Vector3.ZERO, Vector3.ZERO)
	await _attendre_pose247(gob1_247)
	var g1p247: Vector3 = _noeud247(gob1_247).global_position
	_ok(str(gob1_247["etat"]) == "pose" and absf(g1p247.y - (g2p247.y + float(gob2_247["h"]))) < 0.03, "lâché au-dessus d'un autre, il se pose dessus (%.2f m plus haut)" % (g1p247.y - g2p247.y))
	# on prend celui du dessous : celui du dessus retombe sur la table
	_ok(P247.prendre(gob2_247), "on prend le gobelet du dessous")
	await _att(1.0)
	_ok(str(gob1_247["etat"]) == "pose" and absf(_noeud247(gob1_247).global_position.y - g2p247.y) < 0.03, "celui du dessus retombe sur la table")
	# le casque (gestes simulés) : la main près de l'objet, la main qui s'ouvre
	P247.poser()
	await _attendre_pose247(gob2_247)
	var coco247: Dictionary = _obj247("teuf_coco")
	var cp247: Vector3 = _noeud247(coco247).global_position
	_ok(is_same(P247.pres_de_la_main(cp247 + Vector3(0.05, 0.1, 0.0)), coco247) and P247.pres_de_la_main(cp247 + Vector3(0.0, 0.9, 0)).is_empty(), "casque : la main tout près de la noix de coco la trouve, à 90 cm non")
	P247.prendre(coco247)
	P247.lacher_vr(Vector3(0.5, 3.0, 0))
	_ok(str(coco247["etat"]) == "vol" and (coco247["v"] as Vector3).y > 3.0, "casque : la main s'ouvre, la noix de coco part avec son élan")
	await _attendre_pose247(coco247, 6.0)
	_ok(str(coco247["etat"]) == "pose", "elle retombe")
	# dans la mer : perdu
	var coq247: Dictionary = _obj247("plage_coquillage_1")
	P247.prendre(coq247)
	P247._decrocher(coq247)
	var mer247 := Vector3(-11.6, 3.0, 51.5)
	for dz247 in range(10, 400, 10):
		if _height_at(-11.6, 51.5 + dz247) < -2.5:
			mer247 = Vector3(-11.6, 2.0, 51.5 + dz247)
			break
	_noeud247(coq247).global_transform = Transform3D(Basis(), mer247)
	P247._lacher(coq247, Vector3.ZERO, Vector3.ZERO)
	await _att(2.0)
	_ok(str(coq247["etat"]) == "perdu" and not _noeud247(coq247).visible, "lâché au-dessus de la mer, le coquillage coule (perdu jusqu'à demain)")
	# la sauvegarde, puis l'aube
	var sv247: Dictionary = P247.serialize()
	P247.load_data({})
	_ok(str(bout247["etat"]) == "pose" and _noeud247(bout247).visible and ((P247.state["lieux"] as Dictionary)).is_empty(), "une nouvelle partie : tout est à sa place")
	P247.load_data(sv247)
	_ok(str(bout247["etat"]) == "casse" and str(coq247["etat"]) == "perdu" and _noeud247(vise247).global_position.distance_to(dp247) < 0.05, "la partie chargée : la bouteille cassée, le coquillage perdu, le pot là où on l'a posé")
	P247.aube()
	var loin247: int = 0
	for o2_247 in P247.de_lieu("dehors"):
		var n2_247: Node3D = (o2_247 as Dictionary)["noeud"]
		if not n2_247.visible or str((o2_247 as Dictionary)["etat"]) != "pose" or n2_247.global_position.distance_to(((o2_247 as Dictionary)["maison"] as Transform3D).origin) > 0.05:
			loin247 += 1
	_ok(loin247 == 0 and ((P247.state["lieux"] as Dictionary)).is_empty(), "à l'aube, tout est remis en place (%d objets pas à leur place)" % loin247)
	# ------------------------------------------------------------------ dans une maison : la famille à table
	await _maison247(P247)


func _entrer247(i247: int) -> void:
	var M247: Node3D = maisons_v81
	place_player_v35((M247.portes[i247]["door"] as Vector3) + Vector3.UP * 0.1, -(M247.portes[i247]["out"] as Vector3))
	await _att(0.2)
	M247.force_scenario = ""
	M247.enter(i247)
	await _att(0.4)
	for k247 in range(60):
		if not M247.busy:
			break
		await _att(0.1)


func _maison247(P247: Node3D) -> void:
	var M247: Node3D = maisons_v81
	_ranger()
	await _images(2)
	testeur_v78._visit("famille")
	await _att(0.4)
	for k247 in range(60):
		if not M247.busy:
			break
		await _att(0.1)
	if not _note(M247.inside and M247.R != null, "on entre chez la famille à table"):
		return
	var id247: String = str(M247.cur["id"])
	var porte247: int = -1
	for i247 in range(M247.portes.size()):
		if str(M247.portes[i247]["id"]) == id247:
			porte247 = i247
	var objets247: Array = P247.de_lieu(id247)
	var sortes247: Dictionary = {}
	for o247 in objets247:
		sortes247[str((o247 as Dictionary)["sorte"])] = int(sortes247.get(str((o247 as Dictionary)["sorte"]), 0)) + 1
	print("PRISES247 maison ", id247, " : ", sortes247)
	_ok(int(sortes247.get("assiette", 0)) >= 4 and int(sortes247.get("verre", 0)) >= 4 and int(sortes247.get("plat", 0)) >= 1, "la vaisselle de la table se prend (%d assiettes, %d verres, %d plat)" % [int(sortes247.get("assiette", 0)), int(sortes247.get("verre", 0)), int(sortes247.get("plat", 0))])
	_ok(objets247.size() == (M247.R.prises as Array).size() and objets247.size() >= 9, "tous les petits objets de la pièce sont inscrits (%d)" % objets247.size())
	var gens247: int = P247._gens_piece().size()
	_ok(gens247 >= 3, "la famille est là (%d)" % gens247)
	# chaque objet a bien son maillage, à sa place (rien n'a bougé à la construction)
	var vides247: int = 0
	for o3_247 in objets247:
		var n3_247: Node3D = (o3_247 as Dictionary)["noeud"]
		if n3_247.find_children("*", "MeshInstance3D", true, false).is_empty():
			vides247 += 1
	_ok(vides247 == 0, "chaque objet a son maillage (%d vides)" % vides247)
	# au coin de la table, tourné vers le plat : E prend la vaisselle, même avec la famille assise autour
	var milieu247 := Vector3.ZERO
	var na247: int = 0
	for o7_247 in objets247:
		if str((o7_247 as Dictionary)["sorte"]) == "assiette":
			milieu247 += ((o7_247 as Dictionary)["noeud"] as Node3D).global_position
			na247 += 1
	milieu247 /= maxf(1.0, float(na247))
	var sol_p247: float = M247.R.P(0, 0.05, 0).y
	var meilleur247: Dictionary = {}
	for coin0_247 in [Vector3(1.0, 0, 0.85), Vector3(-1.0, 0, 0.85), Vector3(1.0, 0, -0.85), Vector3(-1.0, 0, -0.85)]:
		var ou247 := Vector3(milieu247.x + (coin0_247 as Vector3).x, sol_p247, milieu247.z + (coin0_247 as Vector3).z)
		place_player_v35(ou247, Vector3(-(coin0_247 as Vector3).x, 0, -(coin0_247 as Vector3).z))
		await _att(0.25)
		if hero_v28 != null:
			hero_v28.facing = Vector3(-(coin0_247 as Vector3).x, 0, -(coin0_247 as Vector3).z).normalized()
		await _att(0.3)
		if not P247.courant.is_empty() and P247.avant_habitant():
			meilleur247 = P247.courant
			break
	_ok(not meilleur247.is_empty() and str(meilleur247["sorte"]) in ["assiette", "verre", "plat"], "à un coin de la table, tourné vers le plat, E prend la vaisselle (%s) et non « parler »" % str(meilleur247.get("sorte", "rien")))
	# on prend un verre, on le pose plus loin, on ressort, on revient : il est là où on l'a laissé
	var verre247: Dictionary = {}
	var assiettes247: Array = []
	for o4_247 in objets247:
		if str((o4_247 as Dictionary)["sorte"]) == "verre" and verre247.is_empty():
			verre247 = o4_247
		if str((o4_247 as Dictionary)["sorte"]) == "assiette":
			assiettes247.append(o4_247)
	var R247 = M247.R
	place_player_v35(R247.P(R247.door_x, 0.05, R247.D * 0.5 - 1.4), Vector3(0, 0, -1))
	await _att(0.3)
	_ok(P247.prendre(verre247), "on prend un verre sur la table")
	var coin247: Vector3 = R247.P(R247.door_x, 0.6, R247.D * 0.5 - 1.0)
	P247._decrocher(verre247)
	(verre247["noeud"] as Node3D).global_transform = Transform3D(Basis(), coin247)
	verre247["doux"] = true
	P247._lacher(verre247, Vector3.ZERO, Vector3.ZERO)
	await _attendre_pose247(verre247)
	var vp247: Vector3 = (verre247["noeud"] as Node3D).global_position
	_ok(str(verre247["etat"]) == "pose" and absf(vp247.y - R247.P(0, 0, 0).y) < 0.06, "posé par terre près de la porte")
	var vk247: String = str(verre247["k"])
	var local247: Vector3 = (R247.xf0 as Transform3D).affine_inverse() * vp247
	M247._teardown()
	await _att(0.3)
	_ok(P247.piece_lieu == "" and P247.de_lieu(id247).is_empty(), "on ressort : les objets de la maison partent avec elle")
	_ok(((P247.state["lieux"] as Dictionary).get(id247, {}) as Dictionary).has(vk247), "la place du verre est notée")
	await _entrer247(porte247)
	if not _note(M247.inside and str(M247.cur["id"]) == id247, "on revient dans la même maison"):
		return
	R247 = M247.R
	var verre2_247: Dictionary = P247.par_id(id247 + ":" + vk247)
	var vp2_247: Vector3 = (R247.xf0 as Transform3D).affine_inverse() * (verre2_247["noeud"] as Node3D).global_position
	_ok(not verre2_247.is_empty() and vp2_247.distance_to(local247) < 0.02, "le verre est là où on l'a laissé (à %.2f m près)" % vp2_247.distance_to(local247))
	# casser la vaisselle : la famille proteste, la popularité baisse, à la troisième on est dehors
	var region247: String = str(Pop247.region_maison(M247.cur))
	var pop0_247: float = float(Pop247.valeur(region247))
	var prot0_247: int = P247.protestes
	assiettes247 = []
	for o5_247 in P247.de_lieu(id247):
		if str((o5_247 as Dictionary)["sorte"]) == "assiette":
			assiettes247.append(o5_247)
	for c247 in range(2):
		var as247: Dictionary = assiettes247[c247]
		P247.prendre(as247)
		P247._decrocher(as247)
		(as247["noeud"] as Node3D).global_transform = Transform3D(Basis(), R247.P(R247.door_x, 1.6, R247.D * 0.5 - 1.6))
		P247._lacher(as247, Vector3(0, -6.0, 0), Vector3.ZERO)
		await _att(0.8)
	_ok(str((assiettes247[0] as Dictionary)["etat"]) == "casse" and str((assiettes247[1] as Dictionary)["etat"]) == "casse", "deux assiettes jetées par terre se brisent")
	_ok(P247.protestes >= prot0_247 + 2, "la famille proteste (%d fois)" % (P247.protestes - prot0_247))
	_ok(float(Pop247.valeur(region247)) < pop0_247 - 3.0, "la popularité baisse (%s : de %.0f à %.0f)" % [region247, pop0_247, float(Pop247.valeur(region247))])
	_ok(M247.inside, "après deux assiettes, on est encore dans la maison")
	var as3_247: Dictionary = assiettes247[2]
	P247.prendre(as3_247)
	P247._decrocher(as3_247)
	(as3_247["noeud"] as Node3D).global_transform = Transform3D(Basis(), R247.P(R247.door_x, 1.6, R247.D * 0.5 - 1.6))
	P247._lacher(as3_247, Vector3(0, -6.0, 0), Vector3.ZERO)
	await _att(1.0)
	for k2_247 in range(80):
		if not M247.inside and not M247.busy:
			break
		await _att(0.1)
	_ok(not M247.inside, "à la troisième assiette cassée, la famille nous met dehors")
	_ok(bool((M247.etat.get(id247, {}) as Dictionary).get("chasse", false)), "la maison s'en souvient")
	# le lendemain : tout est revenu
	P247.aube()
	_ok(((P247.state["lieux"] as Dictionary)).is_empty(), "à l'aube, plus rien de cassé nulle part")
	# une autre maison : on emporte un objet (il sort avec nous)
	(M247.etat[id247] as Dictionary).erase("chasse")
	Pop247.points[region247] = 0.0
	await _entrer247(porte247)
	if not _note(M247.inside, "on revient le lendemain"):
		return
	var tout247: Array = P247.de_lieu(id247)
	_ok(tout247.size() == objets247.size(), "toute la vaisselle est revenue (%d objets)" % tout247.size())
	var emp247: Dictionary = {}
	for o6_247 in tout247:
		if str((o6_247 as Dictionary)["sorte"]) == "pain" or (emp247.is_empty() and str((o6_247 as Dictionary)["sorte"]) == "assiette"):
			emp247 = o6_247
	P247.prendre(emp247)
	M247.leave()
	await _att(0.5)
	for k3_247 in range(80):
		if not M247.inside and not M247.busy:
			break
		await _att(0.1)
	await _att(0.3)
	_ok(not M247.inside and P247.tient() and str(emp247["lieu"]) == "monde" and is_instance_valid(emp247["noeud"]), "on sort avec l'objet dans la main : il nous suit dehors")
	_ok(str(message.text).contains("emportes"), "le jeu le dit : %s" % str(message.text))
	P247.poser()
	await _attendre_pose247(emp247)
	_ok(str(emp247["etat"]) == "pose" and (emp247["noeud"] as Node3D).global_position.distance_to(_pos()) < 2.0, "dehors, on peut le poser (%s)" % str(emp247["etat"]))
	P247.aube()
	_ok(not P247.liste.has(emp247), "à l'aube, il retourne chez lui")
	_ranger()
	await _mobiles248(P247)


## V248 : dans un meuble mobile, les objets restent des morceaux du meuble (ils bougent avec lui). En V247, la
## pile de livres et la plante de la pièce en apesanteur d'Astralys étaient restées par terre pendant que
## leur « meuble » flottait à vide ; les plantes qui poussent quand on chante ne poussaient plus.
func _mobiles248(P248: Node3D) -> void:
	var M248: Node3D = maisons_v81
	place_player_v35(Vector3(0.0, _height_at(0.0, 0.0) + 0.3, 0.0), Vector3.FORWARD)
	await _att(0.4)
	testeur_v78._visit("apesanteur")
	await _att(0.5)
	for k248 in range(80):
		if not M248.busy:
			break
		await _att(0.1)
	if not _ok(M248.inside and str(M248.scenario) == "apesanteur", "la pièce en apesanteur d'Astralys (%s)" % str(M248.scenario)):
		_ranger()
		return
	# (les meubles mobiles : des Node3D tout simples, enfants de la pièce, que l'histoire a soulevés ; le
	# moteur renomme ceux qui portent le même nom)
	var mobiles248: Array = []
	for c248 in M248.room.get_children():
		if c248.get_class() == "Node3D" and (str(c248.name).begins_with("Mobile") or str(c248.name).begins_with("@Node3D@")) and (c248 as Node3D).position.y > 0.2:
			mobiles248.append(c248)
	var vides248: int = 0
	var en_l_air248: int = 0
	for m248 in mobiles248:
		var formes248: Array = (m248 as Node).find_children("*", "MeshInstance3D", true, false)
		if formes248.is_empty():
			vides248 += 1
		if (m248 as Node3D).position.y > 0.2:
			en_l_air248 += 1
	_ok(mobiles248.size() >= 7 and vides248 == 0, "les sept meubles qui flottent portent bien leur forme (la table, les chaises, le fauteuil, la pile de livres, la plante, le lit) : %d meubles, %d vides" % [mobiles248.size(), vides248])
	_ok(en_l_air248 >= 7, "ils flottent (%d en l'air)" % en_l_air248)
	var par_terre248: int = 0
	for o248 in P248.de_lieu(str(M248.cur["id"])):
		var s248: String = str((o248 as Dictionary)["sorte"])
		var y248: float = ((o248 as Dictionary)["noeud"] as Node3D).global_position.y - M248.STAGE.y
		if s248 in ["livre", "pot_fleurs"] and y248 < 0.12:
			par_terre248 += 1
	_ok(par_terre248 == 0, "ni livre ni plante restés par terre sous les meubles qui flottent (%d)" % par_terre248)
	# et la règle elle-même : ce qu'on bâtit dans un meuble mobile ne devient pas un objet à prendre
	var avant248: int = M248.R.prises.size()
	var essai248: Node3D = M248.R.movable(func() -> void: M248.R.pile(0.0, 1.0, "livres", 4))
	_ok(M248.R.prises.size() == avant248 and not essai248.find_children("*", "MeshInstance3D", true, false).is_empty(), "une pile de livres bâtie dans un meuble mobile reste dans le meuble")
	essai248.queue_free()
	_ranger()
