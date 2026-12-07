## V253 : la Glacière de Pogo-les-Glaces, premier étage (planete_v222/glaciere_caves.gd). La grille prise dans la
## glace s'ouvre avec un chocolat chaud (Grêlon le souffle) ; on descend l'escalier des ancêtres ; trois salles
## de caisses (des grilles de Sokoban : on pousse en marchant contre une caisse, ou avec E ; une caisse coincée
## fait rire un Grelottin ; la cloche remet tout en place ; coincé, on appelle les Grelottins) ; deux salles de
## Grelottins (monstre_v253.gd : « ouille », « pouf », ils boudent ; les lanceurs jettent des boules de neige) ;
## le bonnet de Glagla (sa quête) ; le coffre des ancêtres, le bouchon du deuxième étage ; évanoui en bas ; la
## sauvegarde ; on remonte par l'échelle.
const NOM := "95_ysmara_caves"

const SOL253 := {
	"sardines": [[3, 4, -1, 0], [2, 4, 0, -1], [2, 3, 0, -1], [2, 2, 1, 0], [4, 3, 0, 1], [4, 4, -1, 0], [3, 4, -1, 0], [2, 4, -1, 0], [1, 4, 0, -1], [1, 3, 0, -1]],
	"glaces": [[4, 3, 0, -1], [4, 5, 0, -1], [3, 5, -1, 0], [2, 5, 0, -1], [2, 4, 0, -1], [4, 4, 0, 1], [2, 3, 0, -1], [4, 5, -1, 0], [3, 5, -1, 0], [2, 5, 0, -1],
		[2, 4, 0, -1], [2, 3, 1, 0], [4, 2, 0, 1], [4, 3, 0, 1], [4, 4, 0, 1], [4, 5, -1, 0], [3, 5, -1, 0], [2, 5, 0, -1], [2, 2, 0, -1], [2, 4, 0, -1]],
	"grande": [[6, 4, -1, 0], [5, 4, -1, 0], [3, 4, 0, 1], [4, 4, -1, 0], [5, 5, 0, -1], [3, 4, -1, 0], [5, 4, -1, 0], [4, 4, -1, 0], [2, 4, 0, -1], [2, 3, 0, -1],
		[2, 2, 0, -1], [2, 1, 1, 0], [3, 1, 1, 0], [4, 1, 1, 0], [3, 4, -1, 0], [2, 4, 0, -1], [2, 3, 0, -1], [3, 5, -1, 0], [5, 2, 1, 0], [6, 2, 1, 0],
		[2, 5, -1, 0], [7, 2, 0, 1], [5, 1, 1, 0], [7, 3, 0, 1], [2, 2, 0, -1], [2, 1, 1, 0], [3, 1, 1, 0], [4, 1, 1, 0], [7, 4, 0, 1], [7, 5, 0, 1]],
}


## Toute une énigme, poussée par poussée (sans attendre les glissades) : vrai si chaque poussée a marché.
func _resoudre253(cv: Node3D, n: String) -> bool:
	var ok: bool = true
	for m in SOL253[n]:
		var i: int = cv.bloc_en(n, Vector2i(int(m[0]), int(m[1])))
		if i < 0 or not bool(cv.pousser(n, i, Vector2i(int(m[2]), int(m[3])), true)):
			ok = false
	return ok


func _tuer253(cv: Node3D, salle: String) -> void:
	for m in cv._room_monsters.get(salle, []):
		if is_instance_valid(m) and str(m.get("state")) != "mort":
			m.take_hit(99, (m as Node3D).global_position + Vector3(0.5, 0, 0))


func _serie() -> void:
	var ys: Node3D = planete_v222
	ys.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	var gv: Node3D = ys.givres
	var v: Node3D = gv.ville
	var cv: Node3D = gv.caves
	_ok(cv != null and not bool(cv.built), "la Glacière existe sous sa grille, pas encore construite (rien ne coûte tant qu'on n'y descend pas)")
	var gmi: Variant = v.glaciere.get("grille_mi", null)
	var gcorps: Variant = v.glaciere.get("grille_corps", null)
	_ok(gmi is MeshInstance3D and gcorps is StaticBody3D and (gmi as MeshInstance3D).visible, "la grille à part : son maillage, sa collision")

	# --- la grille : prise dans la glace ; Grêlon parle d'un chocolat ; un chocolat chaud fait fondre le verrou
	inventory_v28.remove("chocolat_chaud", inventory_v28.count("chocolat_chaud"))
	var gr: Vector3 = v.objets["glaciere_grille"]
	place_player_v35(gr + Vector3(2.6, 1.0, 0.0), Vector3.LEFT)
	await _att(1.0)
	_ok(donjon_v35.prompt(_pos()) == "E : la grille de la Glacière", "sans chocolat : « %s »" % donjon_v35.prompt(_pos()))
	var grelon: Node = gv.by_id.get("grelon")
	var indice: bool = false
	for k in range(5):
		if grelon != null and str(grelon.brain.choose("rumeur", _npc_ctx_v31()).get("texte", "")).contains("chocolat"):
			indice = true
	_ok(indice, "Grêlon : l'eau tiède regèle, il faudrait un chocolat de chez Fondue")
	inventory_v28.add("chocolat_chaud", 1)
	await _att(0.5)
	_ok(donjon_v35.prompt(_pos()).contains("verser un chocolat chaud"), "avec un chocolat : « %s »" % donjon_v35.prompt(_pos()))
	gv.degeler()
	await _att(2.4)
	_ok(gv.grille_ouverte and inventory_v28.count("chocolat_chaud") == 0, "le chocolat versé : la grille s'ouvre (le chocolat est parti)")
	_ok(not (gmi as MeshInstance3D).visible and (gcorps as StaticBody3D).collision_layer == 0 and not gv.grelottin.visible, "plus de barreaux, on passe ; le guetteur a détalé")
	_ok(int(_trouvailles_v218().get("glaciere_ouverte", 0)) == 1, "Pogo le sait")
	# on passe vraiment la grille, à pied
	var xf: Transform3D = v.glaciere["glaciere_xf"]
	var dev: Vector3 = xf * Vector3(0.0, 0.0, -2.6)
	dev.y = maxf(dev.y, ys.hauteur(dev.x, dev.z)) + 0.2
	place_player_v35(dev, -xf.basis.z)
	await _att(0.4)
	_touche(KEY_Z, true)
	_touche(KEY_W, true)
	await _att(1.2)
	_touche(KEY_Z, false)
	_touche(KEY_W, false)
	var lz: float = (xf.affine_inverse() * _pos()).z
	_ok(lz < -4.1, "on passe la grille ouverte, dans la salle noire (z local %.2f, la grille est à -3,75)" % lz)
	place_player_v35(v.objets["glaciere_trou"] + Vector3(0, 0.3, 0), -xf.basis.z)
	await _att(0.6)
	_ok(donjon_v35.prompt(_pos()).contains("descendre dans la Glacière"), "au bord de l'escalier noir : « %s »" % donjon_v35.prompt(_pos()))

	# --- on descend
	gv.descendre()
	await _att(3.0)
	_ok(bool(cv.built) and ys.en_gouffre() and ys.en_glaciere() and str(cv.room) == "palier", "en bas : le palier de la Glacière (salle « %s »)" % str(cv.room))
	_note(int(cv.construit_ms) < 400, "la Glacière se construit en %d ms (derrière le fondu au noir)" % int(cv.construit_ms))
	_ok(str(ys.lieu) == "ysmara" and bool(donjon_v35.inside), "toujours sur Ysmara, « sous terre » pour le jeu")
	var env: Environment = ys.ciel.env
	_ok(env.background_mode == Environment.BG_COLOR and env.ambient_light_color.is_equal_approx(Color(0.5, 0.64, 0.85)), "la lumière de la Glacière : un froid bleu")
	await _att(0.5)
	_ok(not ys.ciel.vespa.visible and not ys.ciel.ilo.visible, "les soleils d'Ysmara n'éclairent pas la Glacière")
	# ce que ça coûte : les salles, leurs maillages, leurs lumières
	var sommets: int = 0
	var mailles: int = 0
	var pire_lum: int = 0
	for n in cv.rooms:
		var root: Node3D = cv.rooms[n]["root"]
		var lum: int = root.find_children("*", "OmniLight3D", true, false).size()
		pire_lum = maxi(pire_lum, lum)
		for mi in root.find_children("*", "MeshInstance3D", true, false):
			var me: Mesh = (mi as MeshInstance3D).mesh
			if me is ArrayMesh:
				mailles += 1
				for s in range(me.get_surface_count()):
					sommets += (me as ArrayMesh).surface_get_array_len(s)
	print("NOTE la Glacière : %d salles, %d maillages, %d sommets, %d lumières au plus par salle" % [cv.rooms.size(), mailles, sommets, pire_lum])
	_ok(cv.rooms.size() == 12 and sommets < 800000 and pire_lum <= 7, "douze salles (sept au premier étage, cinq au deuxième) ; légère à dessiner (%d sommets, %d lumières au plus par salle)" % [sommets, pire_lum])
	var vis: int = 0
	for n2 in cv.rooms:
		if (cv.rooms[n2]["root"] as Node3D).visible:
			vis += 1
	_ok(vis == 2, "on ne dessine que la salle où l'on est et ses voisines (%d)" % vis)
	place_player_v35(cv.W(Vector3(0.0, 0.2, 1.1)), Vector3(0, 0, -1))
	await _att(0.6)
	_ok(donjon_v35.prompt(_pos()).contains("remonter l'escalier"), "au pied de l'escalier : « %s »" % donjon_v35.prompt(_pos()))
	place_player_v35(cv.W(Vector3(3.5, 0.2, 3.2)), Vector3(1, 0, 0))
	await _att(0.6)
	_ok(donjon_v35.prompt(_pos()).contains("traits gravés"), "le mur des ancêtres : « %s »" % donjon_v35.prompt(_pos()))

	# --- la salle des sardines
	var N: Dictionary = cv._niv["sardines"]
	place_player_v35(cv.W(cv.rooms["sardines"]["cp"] + Vector3(0, 0.1, 0)), Vector3(0, 0, 1))
	await _att(1.2)
	_ok(str(cv.room) == "sardines" and (N["blocs"] as Array).size() == 2 and (N["decals"] as Array).size() == 2 and not cv.gate_open("sardines"), "la salle des sardines : deux caisses, deux flocons, la herse fermée")
	# on marche contre une caisse (bien en face) : elle glisse d'une case
	place_player_v35(cv.W(cv._centre(N, Vector2i(4, 4)) + Vector3(0, 0.15, 0)), Vector3(-1, 0, 0))
	await _att(0.5)
	_touche(KEY_Z, true)
	_touche(KEY_W, true)
	var tw: float = 0.0
	while tw < 3.0 and cv.bloc_en("sardines", Vector2i(2, 4)) < 0:
		await get_tree().physics_frame
		tw += get_physics_process_delta_time()
	_touche(KEY_Z, false)
	_touche(KEY_W, false)
	await _att(0.6)
	_ok(cv.bloc_en("sardines", Vector2i(2, 4)) >= 0 and cv.bloc_en("sardines", Vector2i(3, 4)) < 0, "on marche contre la caisse : elle glisse d'une case (en %.2f s)" % tw)
	# avec E, droit devant soi
	place_player_v35(cv.W(cv._centre(N, Vector2i(2, 5)) + Vector3(0, 0.15, 0)), Vector3(0, 0, 1))
	await _att(0.5)
	_ok(donjon_v35.prompt(_pos()) == "E : pousser la caisse", "derrière une caisse : « %s »" % donjon_v35.prompt(_pos()))
	donjon_v35.interact(_pos())
	await _att(0.6)
	_ok(cv.bloc_en("sardines", Vector2i(2, 3)) >= 0, "E : elle avance d'une case, droit devant")
	# ça coince : une caisse contre un mur ne bouge pas
	var i0: int = cv.bloc_en("sardines", Vector2i(4, 3))
	_ok(not bool(cv.pousser("sardines", i0, Vector2i(-1, 0), true)) and cv.bloc_en("sardines", Vector2i(4, 3)) == i0, "contre un pilier, la caisse ne bouge pas")
	# dans un coin : un Grelottin se moque ; la cloche remet tout en place
	_ok(bool(cv.pousser("sardines", i0, Vector2i(1, 0), true)) and int(cv.state["rires"]) == 1 and cv._rieur != null and cv._rieur.visible, "une caisse dans un coin : un Grelottin sort et se moque")
	await _att(0.4)
	place_player_v35(cv.W(Vector3(-1.25, 0.15, 11.0 + 1.25 + 0.34)), Vector3(0, 0, -1))
	await _att(0.5)
	_ok(donjon_v35.prompt(_pos()).contains("chaînette de la cloche"), "près de l'entrée, la cloche : « %s »" % donjon_v35.prompt(_pos()))
	donjon_v35.interact(_pos())
	await _att(0.4)
	_ok(cv.bloc_en("sardines", Vector2i(4, 3)) >= 0 and cv.bloc_en("sardines", Vector2i(3, 4)) >= 0 and not (cv.state["blocs"] as Dictionary).has("sardines"), "la chaînette : tout est remis en place")
	await _att(3.5)
	_ok(cv._rieur != null and not cv._rieur.visible, "le moqueur est reparti")
	# coincé entre les caisses : on appelle les Grelottins, où qu'on soit
	cv.state["blocs"]["sardines"] = [[2, 1], [1, 2]]
	cv._placer_blocs("sardines")
	place_player_v35(cv.W(cv._centre(N, Vector2i(1, 1)) + Vector3(0, 0.15, 0)), Vector3(0, 0, 1))
	await _att(0.8)
	_ok(bool(cv._enferme) and donjon_v35.prompt(_pos()).contains("appeler les Grelottins"), "coincé dans un coin par deux caisses : « %s »" % donjon_v35.prompt(_pos()))
	donjon_v35.interact(_pos())
	await _att(0.6)
	_ok(not bool(cv._enferme) and cv.bloc_en("sardines", Vector2i(4, 3)) >= 0, "les Grelottins remettent tout en place")
	# la solution
	_ok(_resoudre253(cv, "sardines"), "dix poussées, comme l'a trouvé tests/outils/sokoban_v253.py")
	await _att(2.6)
	var allumes: int = 0
	for d in N["decals"]:
		if (d as MeshInstance3D).material_override == cv._mat_cible_ok:
			allumes += 1
	_ok(cv.resolu("sardines") and cv.gate_open("sardines") and allumes == 2, "les deux caisses sur les flocons : ils s'allument, la herse s'enfonce")
	_ok(not bool(cv.pousser("sardines", 0, Vector2i(0, 1), true)), "résolue : les caisses ne bougent plus")

	# --- le couloir : trois Grelottins
	place_player_v35(cv.W(Vector3(0.0, 0.2, 21.0)), Vector3(0, 0, 1))
	await _att(1.5)
	_ok(str(cv.room) == "couloir" and cv.room_alive("couloir") == 3 and not cv.gate_open("couloir"), "le couloir : trois Grelottins (%d), la herse fermée" % cv.room_alive("couloir"))
	var m0: Node3D = null
	for m in cv._room_monsters.get("couloir", []):
		if is_instance_valid(m):
			m0 = m
	_ok(m0 != null and str(m0.kind) == "grelottin" and int(m0.hp) == 4 and bool(monstres_v36.active), "des Grelottins, réveillés (4 points de vie)")
	if m0 != null:
		m0.take_hit(1, m0.global_position + Vector3(0.6, 0.3, 0))
		_ok(int(m0.hp) == 3 and str(m0.state) != "mort", "une tape : « ouille », il recule")
	_tuer253(cv, "couloir")
	await _att(2.8)
	hero_v28.hp = hero_v28.HP_MAX
	_ok(cv.gate_open("couloir"), "les trois font « pouf » : la herse s'ouvre")
	_ok(m0 != null and is_instance_valid(m0) and m0._boudeur253 != null and is_instance_valid(m0._boudeur253), "à sa place, un Grelottin qui boude")

	# --- la salle des piliers
	place_player_v35(cv.W(cv.rooms["glaces"]["cp"] + Vector3(0, 0.1, 0)), Vector3(0, 0, 1))
	await _att(1.0)
	_ok(str(cv.room) == "glaces" and (cv._niv["glaces"]["blocs"] as Array).size() == 3, "la salle des piliers : trois caisses")
	_ok(_resoudre253(cv, "glaces"), "vingt poussées")
	await _att(2.6)
	_ok(cv.gate_open("glaces"), "la herse s'enfonce")

	# --- le nid : quatre Grelottins (deux lanceurs), le bonnet de Glagla
	place_player_v35(cv.W(Vector3(0.0, 0.2, 43.0)), Vector3(0, 0, 1))
	await _att(1.5)
	var lanceurs: Array = []
	for m2 in cv._room_monsters.get("nid", []):
		if is_instance_valid(m2) and str(m2.kind) == "grelottin_lanceur":
			lanceurs.append(m2)
	_ok(str(cv.room) == "nid" and cv.room_alive("nid") == 4 and lanceurs.size() == 2, "le nid : quatre Grelottins, dont deux lanceurs (%d)" % cv.room_alive("nid"))
	_ok(donjon_v35.prompt(_pos()) == "" or not donjon_v35.prompt(_pos()).contains("bonnet"), "le bonnet : pas tant qu'ils gardent le nid")
	var boules: int = 0
	var tb: float = 0.0
	while tb < 10.0 and boules == 0:
		await _att(0.5)
		tb += 0.5
		hero_v28.hp = hero_v28.HP_MAX
		for l in lanceurs:
			if is_instance_valid(l):
				boules += int(l.boules_lancees)
	_ok(boules > 0, "les lanceurs jettent des boules de neige (en %.1f s)" % tb)
	_tuer253(cv, "nid")
	await _att(2.8)
	hero_v28.hp = hero_v28.HP_MAX
	_ok(cv.gate_open("nid"), "le nid est calme : la herse s'ouvre")
	place_player_v35(cv.W(Vector3(-2.1, 0.2, 51.0)), Vector3(-1, 0, 0))
	await _att(0.6)
	_ok(donjon_v35.prompt(_pos()).contains("bonnet rayé"), "sur le tas : « %s »" % donjon_v35.prompt(_pos()))
	inventory_v28.remove("bonnet_glagla", inventory_v28.count("bonnet_glagla"))
	donjon_v35.interact(_pos())
	await _att(0.3)
	_ok(inventory_v28.count("bonnet_glagla") == 1 and bool(cv.state["bonnet"]) and not cv._bonnet.visible, "le bonnet de Glagla, dans le sac")

	# --- la salle des blocs de glace
	place_player_v35(cv.W(cv.rooms["grande"]["cp"] + Vector3(0, 0.1, 0)), Vector3(0, 0, 1))
	await _att(1.0)
	_ok(str(cv.room) == "grande" and (cv._niv["grande"]["blocs"] as Array).size() == 4 and str(cv._niv["grande"]["sorte"]) == "bloc", "la salle des blocs : quatre blocs de glace")
	place_player_v35(cv.W(cv._centre(cv._niv["grande"], Vector2i(7, 4)) + Vector3(0, 0.15, 0)), Vector3(-1, 0, 0))
	await _att(0.5)
	_ok(donjon_v35.prompt(_pos()) == "E : pousser le bloc de glace", "derrière un bloc : « %s »" % donjon_v35.prompt(_pos()))
	_ok(_resoudre253(cv, "grande"), "trente poussées")
	await _att(2.6)
	_ok(cv.gate_open("grande"), "la dernière herse s'enfonce")

	# --- le fond : le coffre, le bouchon, l'échelle
	place_player_v35(cv.W(Vector3(0.0, 0.2, 67.0)), Vector3(0, 0, 1))
	await _att(1.0)
	_ok(str(cv.room) == "fond", "le fond du premier étage")
	var coffre: Dictionary = {}
	for it in donjon_v35._interactions:
		if str(it.get("id", "")) == "glaciere1_coffre_tresor":
			coffre = it
	var pieces: int = inventory_v28.count("piece")
	if not coffre.is_empty():
		(coffre["call"] as Callable).call()
	await _att(1.0)
	_ok(inventory_v28.count("piece") >= pieces + 40 and cv.fini() and (journal_v56.titres as Array).has("Dégeleur de la Glacière"), "le coffre des ancêtres : des pièces, un titre ; le premier étage est fini")
	_ok(int(_trouvailles_v218().get("glaciere_etage1", 0)) == 1, "Pogo le sait")
	place_player_v35(cv.W(Vector3(0.0, -2.4, 74.4)), Vector3(0, 0, 1))
	await _att(1.0)
	_ok(absf(cv.L(_pos()).y + 2.6) < 0.4 and donjon_v35.prompt(_pos()).contains("bouchon de glace"), "en bas de l'escalier bouché : « %s »" % donjon_v35.prompt(_pos()))
	# évanoui en bas : on se réveille dans la Glacière ; sauvé en bas : devant la grille
	monstres_v36.respawn_player()
	await _att(1.0)
	_ok(ys.en_glaciere() and str(cv.room) == "fond", "évanoui dans la Glacière : on se réveille dans la salle (%s)" % str(cv.room))
	_ok(ys.sortie_gouffre().distance_to(gr) < 4.0, "sauvé en bas : on se réveillera devant la grille")
	var sv: Dictionary = ys.serialize()
	var svc: Dictionary = ((sv.get("givres", {}) as Dictionary).get("caves", {}) as Dictionary)
	_ok(bool((sv.get("givres", {}) as Dictionary).get("grille_ouverte", false)) and bool(svc.get("fini", false)) and bool(svc.get("bonnet", false)) and bool((svc.get("resolu", {}) as Dictionary).get("grande", false)), "la partie retient la grille, les énigmes, le bonnet, le fond")
	place_player_v35(cv.W(Vector3(-3.7, 0.2, 68.0)), Vector3(-1, 0, 0))
	await _att(0.6)
	_ok(donjon_v35.prompt(_pos()).contains("échelle des ancêtres"), "l'échelle : « %s »" % donjon_v35.prompt(_pos()))
	donjon_v35.interact(_pos())
	await _att(3.0)
	_ok(not ys.en_gouffre() and _pos().distance_to(gr) < 4.0 and not bool(donjon_v35.inside), "on remonte : devant la grille de la Glacière, au jour")

	# --- Glagla : son bonnet
	var glagla: Node3D = gv.by_id.get("glagla")
	var dem: bool = false
	for k2 in range(8):
		if glagla != null and not dem:
			glagla.brain.choose("rumeur", _npc_ctx_v31())
			dem = str(glagla.brain.memoire["quete"]) == "demandee"
	_ok(dem, "Glagla : « tu me le rapportes ? »")
	var beignets: int = inventory_v28.count("beignet_degel")
	if glagla != null:
		place_player_v35(glagla.global_position + Vector3(1.4, 0.1, 0), Vector3(-1, 0, 0))
		await _images(2)
		_talk_v31(glagla)
		await _images(3)
		_on_dialogue_choice_v31("quete")
		await _images(2)
		_close_dialogue_v31()
	_ok(glagla != null and str(glagla.brain.memoire["quete"]) == "finie" and inventory_v28.count("bonnet_glagla") == 0 and inventory_v28.count("beignet_degel") >= beignets + 2, "le bonnet rendu : Glagla a chaud aux oreilles, deux beignets du Dégel")
	var gl_fin: bool = false
	for k3 in range(6):
		if grelon != null and str(grelon.brain.choose("rumeur", _npc_ctx_v31()).get("texte", "")).contains("premier étage est propre"):
			gl_fin = true
	_ok(gl_fin, "Grêlon : « le premier étage est propre ! »")

	# --- un objet neuf : la fiche, l'image, le modèle
	var mdl: Node3D = inventory_v28.make_model("bonnet_glagla")
	var nmi: int = mdl.find_children("*", "MeshInstance3D", true, false).size() if mdl != null else 0
	_ok(inventory_v28.ITEMS.has("bonnet_glagla") and FileAccess.file_exists("res://assets/textures/items/bonnet_glagla.png") and nmi >= 5, "le bonnet de Glagla : la fiche, l'image, le modèle (%d pièces)" % nmi)
	if mdl != null:
		mdl.free()

	# --- la partie rechargée : les caisses sont sur leurs flocons, la grille ouverte
	ys.load_data({"lieu": "ysmara", "voyages": 1, "givres": sv.get("givres", {})})
	await _att(0.6)
	var sur: int = 0
	for n3 in ["sardines", "glaces", "grande"]:
		var N3: Dictionary = cv._niv[n3]
		for b in N3["blocs"]:
			if (N3["cibles"] as Array).has(b["case"]):
				sur += 1
	_ok(gv.grille_ouverte and cv.fini() and sur == 9 and cv.gate_open("nid"), "rechargée : la grille ouverte, les neuf caisses et blocs sur leurs flocons, les herses ouvertes (%d)" % sur)
	ys.load_data({})
	await _att(0.3)
	_ok(not gv.grille_ouverte and not cv.fini() and cv.bloc_en("sardines", Vector2i(4, 3)) >= 0, "une partie neuve : la grille prise dans la glace, les caisses au départ")
