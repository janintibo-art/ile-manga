## V254 : la Glacière de Pogo-les-Glaces, deuxième étage (planete_v222/glaciere_caves.gd, glaciere_etage2.gd,
## monstre_v254.gd). Grêlon parle d'une braise ; Fondue en vend une ; posée contre le bouchon de glace, il fond ;
## on descend ; le Lac Gelé et la Salle des Miroirs (des blocs qui GLISSENT jusqu'à ce qu'ils butent ou entrent
## dans un tas de neige) ; la galerie (quatre Grelottins) ; Gros-Grelot, leur chef (il lance, il saute, il
## appelle des renforts ; vaincu, il boude et rend tout : un cœur, un titre, sa couronne) ; le passage des
## Grelottins ; la sauvegarde ; ce qu'en disent les Givrés.
const NOM := "95_ysmara_caves2"

const SOL254 := {
	"lac": [[2, 2, 1, 0], [2, 3, 0, -1], [4, 2, 1, 0], [5, 2, 0, 1], [5, 3, 0, 1], [2, 2, 1, 0], [4, 2, 1, 0], [5, 2, 0, 1]],
	"miroirs": [[5, 5, 0, 1], [5, 6, -1, 0], [2, 6, 0, -1], [2, 5, 1, 0], [6, 4, 0, -1], [3, 5, 0, -1], [3, 3, 1, 0], [6, 3, 0, -1], [6, 2, -1, 0], [4, 2, 0, 1],
		[4, 4, -1, 0], [3, 4, 0, -1], [3, 3, 1, 0], [5, 3, 0, 1], [4, 5, 0, -1], [4, 4, -1, 0], [5, 6, -1, 0], [4, 3, 1, 0], [3, 4, 0, -1], [3, 3, 1, 0], [5, 3, 0, 1]],
}


func _resoudre254(cv: Node3D, n: String) -> bool:
	var ok: bool = true
	for m in SOL254[n]:
		var i: int = cv.bloc_en(n, Vector2i(int(m[0]), int(m[1])))
		if i < 0 or not bool(cv.pousser(n, i, Vector2i(int(m[2]), int(m[3])), true)):
			ok = false
	return ok


func _rumeur254(pnj: Node, mot: String) -> bool:
	for k in range(8):
		if pnj != null and str(pnj.brain.choose("rumeur", _npc_ctx_v31()).get("texte", "")).contains(mot):
			return true
	return false


func _serie() -> void:
	var ys: Node3D = planete_v222
	ys.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	var gv: Node3D = ys.givres
	var v: Node3D = gv.ville
	var cv: Node3D = gv.caves
	# --- le premier étage, fait (la grille ouverte, les énigmes résolues, le coffre ouvert)
	gv.grille_ouverte = true
	gv._appliquer_grille()
	gv.descendre()
	await _att(3.0)
	_ok(bool(cv.built) and ys.en_glaciere(), "dans la Glacière")
	for n in ["sardines", "glaces", "grande"]:
		cv.state["resolu"][n] = true
	for g in ["sardines", "glaces", "grande", "couloir", "nid"]:
		cv.state["portes"][g] = true
	cv.state["fini"] = true
	cv.state["coffres"]["tresor"] = true
	cv._apply_state()
	var grelon: Node = gv.by_id.get("grelon")
	var fondue: Node = gv.by_id.get("fondue")
	_ok(_rumeur254(grelon, "braise du Four du Dégel"), "Grêlon : une braise du Four du Dégel fera fondre le bouchon")
	_ok(_rumeur254(fondue, "Douze pièces"), "Fondue : elle en garde toujours une qui couve")
	var H = load("res://scripts/pnj/glaciere_habitants_v252.gd")
	var vend: Dictionary = {}
	for f in H.fiches():
		if str(f["id"]) == "fondue":
			vend = (f.get("boutique", {}) as Dictionary).get("vend", {})
	_ok(int(vend.get("braise_degel", 0)) == 12, "au Four du Dégel : le pot de braise, 12 pièces")

	# --- le bouchon de glace fond
	inventory_v28.remove("braise_degel", inventory_v28.count("braise_degel"))
	place_player_v35(cv.W(Vector3(0.0, -2.4, 74.3)), Vector3(0, 0, 1))
	await _att(1.0)
	_ok(donjon_v35.prompt(_pos()).contains("écouter le bouchon"), "sans braise : « %s »" % donjon_v35.prompt(_pos()))
	inventory_v28.add("braise_degel", 1)
	await _att(0.4)
	_ok(donjon_v35.prompt(_pos()).contains("poser le pot de braise"), "avec la braise : « %s »" % donjon_v35.prompt(_pos()))
	donjon_v35.interact(_pos())
	await _att(4.0)
	var cache: bool = true
	for mi in cv._bouchon_mi:
		if (mi as MeshInstance3D).visible:
			cache = false
	_ok(bool(cv.state["bouchon"]) and inventory_v28.count("braise_degel") == 0 and cv._bouchon_mi.size() == 2 and cache and cv._bouchon_corps.collision_layer == 0, "le bouchon fond (la braise est partie, la glace aussi)")
	_ok(int(_trouvailles_v218().get("glaciere_bouchon", 0)) == 1, "Pogo le sait")
	_ok(donjon_v35.prompt(_pos()).contains("descendre au deuxième étage"), "derrière : « %s »" % donjon_v35.prompt(_pos()))
	donjon_v35.interact(_pos())
	await _att(3.0)
	_ok(str(cv.room) == "e2_arrivee" and ys.en_glaciere() and bool(cv.state["visite2"]) and bool(donjon_v35.inside), "le deuxième étage : l'arrivée (salle « %s »)" % str(cv.room))
	var env: Environment = ys.ciel.env
	_ok(env.ambient_light_color.is_equal_approx(Color(0.5, 0.64, 0.85)), "la même lumière bleue")
	var sommets: int = 0
	var pire_lum: int = 0
	for n2 in cv.rooms:
		var root: Node3D = cv.rooms[n2]["root"]
		pire_lum = maxi(pire_lum, root.find_children("*", "OmniLight3D", true, false).size())
		for mi2 in root.find_children("*", "MeshInstance3D", true, false):
			var me: Mesh = (mi2 as MeshInstance3D).mesh
			if me is ArrayMesh:
				for s in range(me.get_surface_count()):
					sommets += (me as ArrayMesh).surface_get_array_len(s)
	print("NOTE la Glacière, deux étages : %d salles, %d sommets, %d lumières au plus par salle ; bâtie en %d ms" % [cv.rooms.size(), sommets, pire_lum, int(cv.construit_ms)])
	_ok(cv.rooms.size() == 12 and sommets < 800000 and pire_lum <= 7, "douze salles, légère à dessiner (%d sommets, %d lumières au plus)" % [sommets, pire_lum])
	place_player_v35(cv.W(Vector3(cv.X2, cv.Y2 + 0.2, 1.1)), Vector3(0, 0, -1))
	await _att(0.6)
	_ok(donjon_v35.prompt(_pos()).contains("remonter au premier étage"), "au pied de l'escalier : « %s »" % donjon_v35.prompt(_pos()))

	# --- le Lac Gelé : un bloc poussé glisse jusqu'à ce qu'il bute, ou qu'il entre dans la neige
	var N: Dictionary = cv._niv["lac"]
	place_player_v35(cv.W(cv.rooms["lac"]["cp"] + Vector3(0, 0.1, 0)), Vector3(0, 0, 1))
	await _att(1.2)
	_ok(str(cv.room) == "lac" and str(N["sorte"]) == "glisse" and (N["blocs"] as Array).size() == 2 and (N["neiges"] as Array).size() == 3, "le Lac Gelé : deux blocs, trois tas de neige (dont deux flocons)")
	place_player_v35(cv.W(cv._centre(N, Vector2i(1, 2)) + Vector3(0, 0.15, 0)), Vector3(1, 0, 0))
	await _att(0.5)
	_touche(KEY_Z, true)
	_touche(KEY_W, true)
	var tw: float = 0.0
	while tw < 3.0 and cv.bloc_en("lac", Vector2i(4, 2)) < 0:
		await get_tree().physics_frame
		tw += get_physics_process_delta_time()
	_touche(KEY_Z, false)
	_touche(KEY_W, false)
	await _att(0.8)
	_ok(cv.bloc_en("lac", Vector2i(4, 2)) >= 0 and cv.bloc_en("lac", Vector2i(2, 2)) < 0 and cv.bloc_en("lac", Vector2i(3, 2)) < 0, "on le pousse en marchant : il file, deux cases, et s'arrête dans le tas de neige")
	place_player_v35(cv.W(cv._centre(N, Vector2i(2, 4)) + Vector3(0, 0.15, 0)), Vector3(0, 0, 1))
	await _att(0.5)
	_ok(donjon_v35.prompt(_pos()) == "E : pousser le bloc de glace", "derrière un bloc : « %s »" % donjon_v35.prompt(_pos()))
	donjon_v35.interact(_pos())
	await _att(0.8)
	_ok(cv.bloc_en("lac", Vector2i(2, 2)) >= 0, "E : il glisse jusqu'au mur (une case : le mur est là)")
	var i2: int = cv.bloc_en("lac", Vector2i(2, 2))
	_ok(not bool(cv.pousser("lac", i2, Vector2i(0, -1), true)), "contre le mur, il ne bouge pas")
	cv.remettre("lac")
	_ok(cv.bloc_en("lac", Vector2i(2, 2)) >= 0 and cv.bloc_en("lac", Vector2i(2, 3)) >= 0, "la chaînette : tout est remis en place")
	_ok(_resoudre254(cv, "lac"), "huit poussées, comme l'a trouvé tests/outils/sokoban_v254.py")
	await _att(2.6)
	_ok(cv.resolu("lac") and cv.gate_open("lac"), "les deux blocs sur leurs flocons : la herse s'enfonce")

	# --- la galerie : quatre Grelottins
	place_player_v35(cv.W(Vector3(cv.X2, cv.Y2 + 0.2, 22.2)), Vector3(0, 0, 1))
	await _att(1.5)
	_ok(str(cv.room) == "e2_galerie" and cv.room_alive("e2_galerie") == 4, "la galerie : quatre Grelottins (%d)" % cv.room_alive("e2_galerie"))
	for m in cv._room_monsters.get("e2_galerie", []):
		if is_instance_valid(m):
			m.take_hit(99, (m as Node3D).global_position + Vector3(0.5, 0, 0))
	await _att(2.8)
	hero_v28.hp = hero_v28.HP_MAX
	_ok(cv.gate_open("e2_galerie"), "quatre boudeurs : la herse s'ouvre")

	# --- la Salle des Miroirs
	place_player_v35(cv.W(cv.rooms["miroirs"]["cp"] + Vector3(0, 0.1, 0)), Vector3(0, 0, 1))
	await _att(1.0)
	_ok(str(cv.room) == "miroirs" and (cv._niv["miroirs"]["blocs"] as Array).size() == 3, "la Salle des Miroirs : trois blocs")
	_ok(_resoudre254(cv, "miroirs"), "vingt et une poussées")
	await _att(2.6)
	_ok(cv.gate_open("miroirs"), "la herse s'enfonce")

	# --- Gros-Grelot
	place_player_v35(cv.W(Vector3(cv.X2, cv.Y2 + 0.2, 46.0)), Vector3(0, 0, 1))
	await _att(1.0)
	_ok(str(cv.room) == "trone" and cv._chef_decor != null and cv._chef_decor.visible and not bool(cv.fight), "la salle du trône : il dort sur son trône")
	await _att(4.0)
	var chef: Node3D = cv._chef
	_ok(chef != null and bool(cv.fight) and str(chef.kind) == "grelot_chef" and int(chef.hp) == 24 and not cv._chef_decor.visible, "il se réveille et saute de son trône : Gros-Grelot, 24 points de vie")
	var t_c: float = 0.0
	while t_c < 16.0 and chef != null and is_instance_valid(chef) and (int(chef.sauts) == 0 or int(chef.gros_lancers) == 0):
		await _att(0.5)
		t_c += 0.5
		hero_v28.hp = hero_v28.HP_MAX
	_ok(chef != null and int(chef.gros_lancers) >= 3 and int(chef.sauts) >= 1, "il lance de grosses boules de neige (%d) et saute (%d), en %.1f s" % [int(chef.gros_lancers), int(chef.sauts), t_c])
	chef.take_hit(9, chef.global_position + Vector3(1.0, 1.0, 0))
	await _att(1.0)
	hero_v28.hp = hero_v28.HP_MAX
	_ok(int(cv._appels) == 1 and cv.room_alive("trone") >= 2, "aux deux tiers : il sonne son grelot, deux Grelottins accourent (%d)" % cv.room_alive("trone"))
	chef.take_hit(8, chef.global_position + Vector3(1.0, 1.0, 0))
	await _att(1.0)
	hero_v28.hp = hero_v28.HP_MAX
	_ok(int(cv._appels) == 2, "au tiers : encore deux")
	var coeurs: int = int(journal_v56.bonus.get("coeur", 0))
	inventory_v28.remove("couronne_grelot", inventory_v28.count("couronne_grelot"))
	chef.take_hit(99, chef.global_position + Vector3(1.0, 1.0, 0))
	await _att(5.0)
	hero_v28.hp = hero_v28.HP_MAX
	_ok(bool(cv.state["boss"]) and not bool(cv.fight), "« POUF » : Gros-Grelot vaincu (combat : %s)" % str(cv.fight))
	_ok(cv.room_alive("trone") == 0, "ses renforts aussi (%d debout)" % cv.room_alive("trone"))
	_ok(chef.boude(), "il boude, assis dans la neige")
	_ok(int(journal_v56.bonus.get("coeur", 0)) == coeurs + 1 and (journal_v56.titres as Array).has("Ami des Grelottins") and inventory_v28.count("couronne_grelot") == 1, "il rend tout : un cœur de plus, un titre, sa couronne de cuillères")
	_ok(cv.gate_open("passage") and int(_trouvailles_v218().get("glaciere_chef", 0)) == 1, "le passage des Grelottins s'ouvre ; Pogo le sait")
	# évanoui en bas ; sauvé en bas
	monstres_v36.respawn_player()
	await _att(1.0)
	_ok(ys.en_glaciere() and str(cv.room) == "trone" and not bool(cv.fight), "évanoui : on se réveille dans la salle, il ne recommence pas (salle « %s », combat : %s)" % [str(cv.room), str(cv.fight)])
	_ok(cv._chef_decor != null and cv._chef_decor.visible and bool(cv._chef_decor_boude), "il boude toujours, au pied de son trône")
	var sv: Dictionary = ys.serialize()
	var svc: Dictionary = ((sv.get("givres", {}) as Dictionary).get("caves", {}) as Dictionary)
	_ok(bool(svc.get("bouchon", false)) and bool(svc.get("boss", false)) and bool((svc.get("resolu", {}) as Dictionary).get("miroirs", false)), "la partie retient le bouchon, les énigmes, Gros-Grelot")
	place_player_v35(cv.W(Vector3(cv.X2 + 9.4, cv.Y2 + 0.2, 52.0)), Vector3(1, 0, 0))
	await _att(0.6)
	_ok(donjon_v35.prompt(_pos()).contains("passage des Grelottins"), "le passage : « %s »" % donjon_v35.prompt(_pos()))
	donjon_v35.interact(_pos())
	await _att(3.0)
	_ok(not ys.en_gouffre() and _pos().distance_to(v.objets["glaciere_grille"]) < 4.0, "on remonte : devant la grille de la Glacière")

	# --- ce qu'en disent les Givrés ; les objets neufs
	_ok(_rumeur254(grelon, "premier bloc"), "Grêlon : son premier bloc rendu")
	_ok(_rumeur254(gv.by_id.get("sorbet"), "Gros-Grelot a rendu les bonnets"), "Sorbet le crie")
	for o in ["braise_degel", "couronne_grelot"]:
		var mdl: Node3D = inventory_v28.make_model(o)
		var nmi: int = mdl.find_children("*", "MeshInstance3D", true, false).size() if mdl != null else 0
		_ok(inventory_v28.ITEMS.has(o) and FileAccess.file_exists("res://assets/textures/items/%s.png" % o) and nmi >= 4, "%s : la fiche, l'image, le modèle (%d pièces)" % [o, nmi])
		if mdl != null:
			mdl.free()

	# --- la partie rechargée ; une partie neuve
	ys.load_data({"lieu": "ysmara", "voyages": 1, "givres": sv.get("givres", {})})
	await _att(0.6)
	var sur: int = 0
	for n3 in ["lac", "miroirs"]:
		var N3: Dictionary = cv._niv[n3]
		for b in N3["blocs"]:
			if (N3["cibles"] as Array).has(b["case"]):
				sur += 1
	_ok(sur == 5 and bool(cv.state["bouchon"]) and not (cv._bouchon_mi[0] as MeshInstance3D).visible and bool(cv._chef_decor_boude), "rechargée : les cinq blocs sur leurs flocons, le bouchon fondu, Gros-Grelot qui boude")
	ys.load_data({})
	await _att(0.3)
	_ok(not bool(cv.state["bouchon"]) and (cv._bouchon_mi[0] as MeshInstance3D).visible and not bool(cv._chef_decor_boude) and cv.bloc_en("lac", Vector2i(2, 2)) >= 0, "une partie neuve : le bouchon, Gros-Grelot qui dort, les blocs au départ")
