## V225 : le Bourlingueur, le 4x4 lunaire d'Ysmara, garé au cratère des Arrivées : il existe avec la planète,
## posé sur ses quatre roues ; on y monte (E), on le conduit (il suit le terrain, tourne, ne dépasse pas sa
## vitesse), il s'arrête devant le vide ; on en descend à côté ; une téléportation le lâche ; on peut le faire
## revenir au cratère ; la sauvegarde garde sa place. Le Vaisseau des Lumens a reçu son décor (passerelle,
## hologramme, pupitre). Le jour d'Ysmara est moins cru. Et la veille (V218) rend ses habitants avant de
## s'endormir avec notre monde (sinon, au deuxième voyage, ceux d'Ysmara restaient figés).
const NOM := "95_ysmara_rover"


func _serie() -> void:
	var ys225: Node3D = planete_v222
	var S225 = load("res://scripts/sensations_v225.gd")
	var niveau_avant225: String = str(S225.niveau)
	var choisi_avant225: bool = bool(S225.choisi)
	S225.choisir("normales", false)
	ys225.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	var rv225: Node3D = ys225.rover
	_ok(str(ys225.lieu) == "ysmara" and rv225 != null and rv225.is_inside_tree() and rv225.is_visible_in_tree(), "sur Ysmara, le Bourlingueur existe, on le voit")
	var g225: Vector3 = ys225.garage()
	_ok(rv225.global_position.distance_to(g225) < 1.0, "il attend au cratère, à %.0f m du vaisseau" % g225.distance_to(ys225.AIRE))
	_ok(rv225.roues.size() == 4, "quatre roues")
	var pire225: float = 0.0
	for r225 in rv225.roues:
		var w225: Vector3 = (r225[0] as Node3D).global_position
		pire225 = maxf(pire225, absf(w225.y - rv225.ROUE_R - ys225.hauteur(w225.x, w225.z)))
	_ok(pire225 < 0.35, "ses roues touchent le sol (au pire à %.2f m)" % pire225)
	var dessins225: int = rv225.find_children("*", "MeshInstance3D", true, false).size()
	_ok(dessins225 <= 16, "peu de dessins (%d : un par matière, un par roue)" % dessins225)
	var ids225: Array = []
	for it225 in donjon_v35._interactions:
		ids225.append(str(it225.get("id", "")))
	_ok("ysmara_rover" in ids225 and "ysmara_rover_appel" in ids225, "on peut y monter, et le faire revenir")

	# --- près de lui : l'invite
	place_player_v35(rv225.descente(), rv225.avant())
	await _att(1.2)
	_ok(donjon_v35.prompt(_pos()).contains("Bourlingueur"), "à côté : « %s »" % donjon_v35.prompt(_pos()))

	# --- il roule (sans conducteur, pour l'essai : on lui donne les gaz)
	var d0_225: Vector3 = rv225.global_position
	var vmax225: float = 0.0
	var ecart225: float = 0.0
	for i225 in range(240):
		rv225.gaz = 1.0
		rv225.volant = 0.0
		rv225.avancer(1.0 / 60.0)
		vmax225 = maxf(vmax225, absf(float(rv225.vitesse)))
		if not rv225.en_l_air:
			ecart225 = maxf(ecart225, absf(rv225.global_position.y - ys225.hauteur(rv225.global_position.x, rv225.global_position.z)))
	var fait225: float = Vector2(rv225.global_position.x - d0_225.x, rv225.global_position.z - d0_225.z).length()
	_ok(fait225 > 12.0 and str(rv225.bloque) == "", "plein gaz pendant 4 s : %.0f m (bloqué : « %s »)" % [fait225, str(rv225.bloque)])
	_ok(vmax225 <= float(rv225.V_MAX) + 0.01 and vmax225 > 10.0, "sans turbo, il ne dépasse pas sa vitesse (%.1f m/s, %.0f km/h)" % [vmax225, vmax225 * 3.6])
	_ok(ecart225 < 0.9, "au sol, il suit le terrain (au plus à %.2f m du sol)" % ecart225)
	# --- le turbo
	ys225.rappeler_rover()
	var vt225: float = 0.0
	for i225t in range(420):
		rv225.gaz = 1.0
		rv225.turbo = true
		rv225.avancer(1.0 / 60.0)
		vt225 = maxf(vt225, absf(float(rv225.vitesse)))
		if str(rv225.bloque) != "":
			break
	rv225.turbo = false
	_ok(vt225 > float(rv225.V_MAX) + 2.0 and vt225 <= float(S225.p("turbo")) + 0.01, "turbo : %.0f km/h (sans : %.0f)" % [vt225 * 3.6, float(rv225.V_MAX) * 3.6])
	print("NOTE vol le plus long pendant le turbo : %.2f s, %d saut(s)" % [float(rv225.vol_max), int(rv225.sauts)])
	# --- un saut : lancé vers le haut à pleine vitesse (comme au sommet d'une bosse), il vole et retombe
	ys225.rappeler_rover()
	var s0_225: int = int(rv225.sauts)
	rv225.vitesse = 18.0
	rv225.vy = 7.0
	var vol225: float = 0.0
	var haut225: float = 0.0
	var a_vole225: bool = false
	for i225s in range(600):
		rv225.gaz = 1.0
		rv225.avancer(1.0 / 60.0)
		if rv225.en_l_air:
			a_vole225 = true
			vol225 += 1.0 / 60.0
			haut225 = maxf(haut225, rv225.global_position.y - ys225.hauteur(rv225.global_position.x, rv225.global_position.z))
		elif a_vole225:
			break
	_ok(a_vole225 and vol225 > 1.2 and haut225 > 2.0, "une bosse prise vite : il décolle (%.1f s en l'air, jusqu'à %.1f m)" % [vol225, haut225])
	_ok(not rv225.en_l_air and int(rv225.sauts) == s0_225 + 1 and float(rv225.impact) > 4.0, "et retombe sur ses roues (à %.1f m/s : les ressorts s'écrasent)" % float(rv225.impact))
	var pire225b: float = 0.0
	for i225w in range(30):
		rv225.gaz = 0.0
		rv225.avancer(1.0 / 60.0)
	for r225b in rv225.roues:
		var w225b: Vector3 = (r225b[0] as Node3D).global_position
		pire225b = maxf(pire225b, absf(w225b.y - rv225.ROUE_R - ys225.hauteur(w225b.x, w225b.z)))
	_ok(pire225b < 0.4, "après l'atterrissage, les roues reposent au sol (au pire à %.2f m)" % pire225b)
	# --- les sensations : le même saut, plus court en « douces », plus long en « extrêmes »
	var vols225: Dictionary = {}
	for niv225 in ["douces", "extremes"]:
		S225.choisir(niv225, false)
		ys225.rappeler_rover()
		rv225.vitesse = 18.0
		rv225.vy = 7.0
		var t225s: float = 0.0
		var vu225: bool = false
		for i225v in range(900):
			rv225.gaz = 1.0
			rv225.avancer(1.0 / 60.0)
			if rv225.en_l_air:
				vu225 = true
				t225s += 1.0 / 60.0
			elif vu225:
				break
		vols225[niv225] = t225s
	_ok(float(vols225["extremes"]) > float(vols225["douces"]) * 1.5, "sensations : le même saut dure %.1f s en « douces », %.1f s en « extrêmes »" % [float(vols225["douces"]), float(vols225["extremes"])])
	_ok(S225.p("inclinaison") == 1.0 and S225.p("secousse") > 0.1, "en « extrêmes » : la vue penche avec le 4x4, l'atterrissage secoue")
	S225.choisir("douces", false)
	_ok(S225.p("inclinaison") == 0.0 and S225.p("suivi") < 0.5, "en « douces » : l'horizon reste droit, la tête ne sautille presque pas")
	S225.choisir("normales", false)
	# --- le menu : la question au début d'une partie, la ligne des Paramètres
	game_menu._apres_public = []
	game_menu._show_view("sensations")
	_ok(game_menu.options.size() == 5 and str(game_menu.options[3]).contains("extrêmes") and game_menu.selection == 1, "le menu demande : douces, normales, fortes, extrêmes (normales choisies)")
	game_menu._activate(2)
	_ok(str(S225.niveau) == "fortes" and S225.choisi and game_menu.view == "home", "on choisit « fortes » : c'est retenu")
	game_menu._show_view("set_jeu")
	var ligne225: int = -1
	for k225o in range(game_menu.options.size()):
		if str(game_menu.options[k225o]).begins_with("Sensations : "):
			ligne225 = k225o
	_ok(ligne225 >= 0 and str(game_menu.options[ligne225]) == "Sensations : fortes", "dans les Paramètres : « %s »" % (str(game_menu.options[ligne225]) if ligne225 >= 0 else "?"))
	game_menu._activate(ligne225)
	_ok(str(S225.niveau) == "extremes", "un clic : extrêmes")
	game_menu._show_view("home")
	S225.choisir("normales", false)
	_ok(float(rv225.parcouru) > 10.0 and absf(float(rv225._tour)) > 5.0, "le compteur tourne, les roues aussi")
	var cap0_225: float = float(rv225.cap)
	for i225b in range(90):
		rv225.gaz = 0.6
		rv225.volant = 1.0
		rv225.avancer(1.0 / 60.0)
	var vire225: float = angle_difference(cap0_225, float(rv225.cap))
	_ok(vire225 < -0.4, "volant à droite : il vire à droite (%.0f°)" % rad_to_deg(vire225))
	for i225c in range(120):
		rv225.gaz = 0.0
		rv225.volant = 0.0
		rv225.avancer(1.0 / 60.0)
	_ok(absf(float(rv225.vitesse)) < 0.05, "on lâche tout : il s'arrête")
	for i225d in range(90):
		rv225.gaz = -1.0
		rv225.avancer(1.0 / 60.0)
	_ok(float(rv225.vitesse) < -1.0 and float(rv225.vitesse) >= -float(rv225.V_ARRIERE) - 0.01, "la marche arrière (%.1f m/s)" % float(rv225.vitesse))
	rv225.vitesse = 0.0

	# --- devant le vide, il s'arrête
	var bord225: float = 0.0
	for k225 in range(100, 2300, 10):
		if ys225.sol.dans_le_vide(ys225.CENTRE.x + k225, ys225.CENTRE.z):
			bord225 = float(k225)
			break
	_ok(bord225 > 500.0, "le bord du monde, à l'est : %.0f m" % bord225)
	rv225.poser(ys225.CENTRE.x + bord225 - 40.0, ys225.CENTRE.z, -PI * 0.5)
	for i225e in range(600):
		rv225.gaz = 1.0
		rv225.volant = 0.0
		rv225.avancer(1.0 / 60.0)
	var rp225: Vector3 = rv225.global_position
	_ok(not ys225.sol.dans_le_vide(rp225.x, rp225.z) and absf(float(rv225.vitesse)) < 0.01 and str(rv225.bloque) in ["vide", "pente", "eau"], "plein gaz vers le vide : il s'arrête avant (« %s », à %.0f m du bord)" % [str(rv225.bloque), ys225.CENTRE.x + bord225 - rp225.x])

	# --- monter, conduire, descendre
	ys225.rappeler_rover()
	_ok(rv225.global_position.distance_to(ys225.garage()) < 1.0, "on le fait revenir au cratère")
	place_player_v35(rv225.descente(), rv225.avant())
	await _att(0.5)
	ys225.monter_rover()
	await _att(0.6)
	var sg225: Vector3 = rv225.siege().origin
	_ok(ys225.en_rover() and ys225.nous_porte() and bool(rv225.conduit), "on monte : on est au volant")
	_ok(Vector2(_pos().x - sg225.x, _pos().z - sg225.z).length() < 1.2, "le joueur est assis à sa place (à %.2f m du siège)" % Vector2(_pos().x - sg225.x, _pos().z - sg225.z).length())
	if not xr_active and hero_v28 != null:
		_ok(str(hero_v28.state) == "bateau", "le héros est assis (il ne marche pas)")
	var touche225 := InputEventKey.new()
	touche225.keycode = KEY_Z
	touche225.physical_keycode = KEY_W
	touche225.pressed = true
	Input.parse_input_event(touche225)
	await _att(2.0)
	var roule225: float = rv225.global_position.distance_to(ys225.garage())
	var touche225b := InputEventKey.new()
	touche225b.keycode = KEY_Z
	touche225b.physical_keycode = KEY_W
	touche225b.pressed = false
	Input.parse_input_event(touche225b)
	await _att(0.3)
	_ok(roule225 > 3.0 or xr_active, "la touche Z : il avance avec nous (%.1f m)" % roule225)
	sg225 = rv225.siege().origin
	_ok(Vector2(_pos().x - sg225.x, _pos().z - sg225.z).length() < 1.2, "et le joueur avec lui")
	# V242 : dans le casque, les yeux au-dessus du volant, que l'on soit grand, petit, debout ou assis dans sa pièce
	var xr242: bool = xr_active
	var orig242: Transform3D = xr_origin.global_transform
	var cam242: Vector3 = xr_camera.position
	xr_active = true
	var hauteurs242: PackedFloat32Array = PackedFloat32Array()
	for h242 in [1.15, 1.75]:
		xr_camera.position = Vector3(0.0, float(h242), 0.0)
		rv225._redresser()
		rv225._cam_y0_v242 = rv225._hauteur_casque_v242()
		rv225._placer_conducteur()
		hauteurs242.append(xr_camera.global_position.y - rv225.siege().origin.y)
	xr_active = xr242
	rv225._redresser()
	xr_origin.global_transform = orig242
	xr_camera.position = cam242
	_ok(absf(hauteurs242[0] - rv225.YEUX_SIEGE) < 0.12 and absf(hauteurs242[1] - rv225.YEUX_SIEGE) < 0.12, "dans le casque, les yeux à %.2f m et %.2f m au-dessus du siège (assis ou debout dans sa pièce)" % [hauteurs242[0], hauteurs242[1]])
	_interact_v28()
	await _att(0.5)
	var cote225: float = _pos().distance_to(rv225.global_position)
	_ok(not ys225.en_rover() and cote225 > 1.5 and cote225 < 5.0 and absf(_pos().y - ys225.hauteur(_pos().x, _pos().z)) < 1.6, "E : on descend à côté (à %.1f m), les pieds au sol" % cote225)
	if not xr_active and hero_v28 != null:
		_ok(str(hero_v28.state) != "bateau", "le héros remarche")

	# --- envoyé ailleurs pendant qu'on conduit : il reste là, on n'est pas ramené à son siège
	ys225.monter_rover()
	await _att(0.3)
	var loin225: Vector3 = ys225.AIRE + Vector3(-30.0, 0.3, 20.0)
	loin225.y = ys225.hauteur(loin225.x, loin225.z) + 0.2
	place_player_v35(loin225, Vector3.FORWARD)
	await _att(0.6)
	_ok(not ys225.en_rover() and _pos().distance_to(loin225) < 3.0, "une téléportation : on quitte le volant, on reste où l'on est envoyé")

	# --- la sauvegarde garde sa place
	rv225.poser(ys225.CENTRE.x + 120.0, ys225.CENTRE.z - 60.0, 1.2)
	var sv225: Dictionary = ys225.serialize()
	_ok(sv225.has("rover") and absf(float((sv225["rover"] as Dictionary)["x"]) - (ys225.CENTRE.x + 120.0)) < 0.1, "la sauvegarde note où il est")
	ys225.rappeler_rover()
	ys225.load_data(sv225)
	await _att(0.4)
	_ok(Vector2(rv225.global_position.x - ys225.CENTRE.x - 120.0, rv225.global_position.z - ys225.CENTRE.z + 60.0).length() < 0.5 and absf(float(rv225.cap) - 1.2) < 0.01, "recharger : il est là où on l'avait laissé")
	ys225.rappeler_rover()

	# --- le Vaisseau des Lumens : son décor
	var vs225: Node3D = ys225.voyage.vaisseau
	await _att(0.3)
	_ok(vs225.rampe != null and vs225.rampe.visible, "posé : la passerelle est sortie")
	_ok(vs225.hologramme != null and vs225.find_child("Coussins", true, false) != null and vs225.ecrans.size() == 3, "sous le dôme : une banquette, un pupitre et ses écrans, Ysmara en hologramme")
	vs225.puissance = 0.8
	vs225.animer(0.1)
	_ok(not vs225.rampe.visible and float((vs225.tuyeres[0] as StandardMaterial3D).emission_energy_multiplier) > 4.0, "en vol : la passerelle rentre, les tuyères s'embrasent")
	vs225.puissance = 0.2
	vs225.animer(0.1)
	var dv225: int = vs225.find_children("*", "MeshInstance3D", true, false).size()
	_ok(dv225 <= 50, "le vaisseau reste léger (%d dessins)" % dv225)

	# --- le jour d'Ysmara est moins cru
	var h225: float = float(temps_v56.hour)
	ys225.ciel.espace = 0.0
	ys225.ciel.regler(12.0)
	_ok(ys225.ciel.env.ambient_light_energy < 0.8 and ys225.ciel.vespa.light_energy < 1.05, "à midi : le ciel éclaire %.2f, Vespa %.2f (avant : 1,00 et 1,25)" % [ys225.ciel.env.ambient_light_energy, ys225.ciel.vespa.light_energy])
	ys225.ciel.regler(h225)

	# --- de retour chez nous il dort ; la veille rend ses habitants avant le voyage
	var meme225: Node3D = ys225.givres.by_id.get("verglas") if ys225.givres != null else null
	ys225.givres.tous_nes()
	meme225 = ys225.givres.by_id.get("verglas")
	ys225.load_data({"lieu": "terre", "voyages": 2})
	await _att(0.5)
	_ok(not rv225.is_visible_in_tree(), "chez nous : le Bourlingueur n'est plus là")
	_ok(temps_v56.get("eclat") != null, "le soleil d'Astralys se règle (éclat : %.2f ici)" % float(temps_v56.eclat))
	if meme225 != null and veille_v218 != null:
		veille_v218._ralentir(meme225, 9000.0)
		_ok(meme225.process_mode == Node.PROCESS_MODE_DISABLED and veille_v218.lents.has(meme225.get_instance_id()), "chez nous, la veille met Mémé Verglas au ralenti (elle est à 8 km)")
		ys225.load_data({"lieu": "ysmara", "voyages": 2})
		await _att(0.6)
		# V284 : la veille reste éveillée sur Ysmara : on va la voir, elle vit ; ceux qui sont loin sont au ralenti
		place_player_v35(meme225.global_position + Vector3(3.0, 0.3, 0.0), Vector3.LEFT)
		await _att(1.6)
		_ok(meme225.process_mode != Node.PROCESS_MODE_DISABLED and not veille_v218.lents.has(meme225.get_instance_id()), "au deuxième voyage : près du joueur, elle vit (elle n'est pas figée)")
		var lents284: int = 0
		var eveil284: int = 0
		for np284 in npcs_v31:
			if not is_instance_valid(np284) or not (np284 as Node).is_inside_tree() or not (np284.get_parent() as Node).can_process():
				continue
			if veille_v218.lents.has(np284.get_instance_id()):
				lents284 += 1
			elif np284.can_process() and np284.is_processing() and np284.global_position.distance_to(_player_pos_v27()) > 340.0:
				eveil284 += 1
		_ok(lents284 >= 40 and eveil284 <= 4, "sur Ysmara, les habitants lointains sont au ralenti (%d ; encore à chaque image : %d)" % [lents284, eveil284])
		ys225.load_data({"lieu": "terre", "voyages": 2})
		await _att(0.4)
		var chez284: Node3D = null
		for np285 in npcs_v31:
			if is_instance_valid(np285) and str(np285.profile.get("id", "")) == "leon":
				chez284 = np285
		if chez284 == null:
			for np286 in npcs_v31:
				if is_instance_valid(np286) and (np286 as Node3D).global_position.z < 4000.0 and np286.get("hidden_home") != true and float(np286.get("sleep_far")) > 0.0:
					chez284 = np286
					break
		if _note(chez284 != null, "un habitant de chez nous"):
			place_player_v35(chez284.global_position + Vector3(3.0, 0.3, 0.0), Vector3.LEFT)
			await _att(1.6)
			_ok(chez284.can_process() and not veille_v218.lents.has(chez284.get_instance_id()), "de retour chez nous, un habitant près du joueur vit (%s)" % str(chez284.get("display_name")))
	# --- V229 : envoyé chez nous d'un coup depuis Ysmara (le mode testeur) : les deux mondes ne se mélangent pas
	ys225.load_data({"lieu": "ysmara", "voyages": 2})
	await _att(0.6)
	ys225.monter_rover()
	await _att(0.3)
	_ok(ys225.lieu == "ysmara" and ys225.terre_endormie() and ys225.en_rover(), "sur Ysmara, au volant : notre monde dort")
	place_player_v35(Vector3(2.0, _height_at(2.0, 8.0) + 0.3, 8.0), Vector3(0, 0, -1))
	await _att(0.5)
	_ok(ys225.lieu == "terre" and not ys225.terre_endormie(), "téléporté au village depuis Ysmara : on est chez nous, notre monde est réveillé")
	_ok(not ys225.sol.visible and not ys225.ciel.visible and not rv225.is_visible_in_tree() and not ys225.en_rover(), "et Ysmara est rangée (le sol, le ciel, le Bourlingueur), on a lâché le volant")
	_ok(_pos().distance_to(Vector3(2.0, _pos().y, 8.0)) < 3.0, "on est bien au village")
	ys225.load_data({})
	# (le réglage d'avant l'essai, et le fichier tel qu'il était)
	if choisi_avant225:
		S225.choisir(niveau_avant225)
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(S225.FICHIER))
		S225.niveau = "normales"
		S225.choisi = false
