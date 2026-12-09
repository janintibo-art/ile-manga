## V263 : la cour et les fêtes de Haute-Gelée. Le Corps de garde, le kiosque, le Jardin des Jeux (leurs places,
## leurs noms) ; le trampoline de gelée (on y rebondit haut) ; la course de rebonds (de colonne en colonne
## jusqu'au podium : le temps, le record, la coupe ; le plouf dans le bassin) ; la relève de la garde (à 10 h, le
## détachement sort du Corps de garde, remonte l'avenue, la cérémonie devant la grille, le retour, puis plus
## personne ; les tambours couvrent la musique) ; la fête (à 22 h : la fanfare au kiosque, les feux dans le ciel,
## la musique de la fête près de la place, les danseurs à leurs places ; à 4 h, plus rien) ; l'audience du roi
## (seulement de 15 h à 17 h ; la première : l'Ordre de la Goutte ; la cour devant la grille ou dans la salle
## du trône) ; Berlingot, le maître des jeux ; deux objets neufs ; ce qui se garde ; pas d'arbre dans le jardin ;
## la construction reste par morceaux ; les textes en anglais et en espagnol.
const NOM := "95_ysmara_cour"
const Cour263 := preload("res://scripts/planete_v222/cour_v263.gd")
const Inv263 := preload("res://scripts/inventory_v28.gd")
const Langue263 := preload("res://scripts/langue_v104.gd")


func _pas263(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


## Attendre (au plus « s » secondes) que cond() soit vrai.
func _jusqua263(cond: Callable, s: float) -> bool:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(s * 1000.0):
		if bool(cond.call()):
			return true
		await get_tree().physics_frame
	return bool(cond.call())


## Attendre que plus rien ne soit écrit à l'écran (les annonces de la cour attendent ce moment).
func _ecran_libre263() -> void:
	await _jusqua263(func(): return float(message_clock_v28) <= 0.3, 15.0)
	await _att(0.2)


## Le spot « nom » est-il dans l'agenda d'un habitant à l'heure h (les tranches qui passent minuit comprises) ?
static func _a_l_heure263(agenda: Array, h: float) -> String:
	for ag in agenda:
		var h0: float = float(ag[0])
		var h1: float = float(ag[1])
		var dedans: bool = (h >= h0 and h < h1) if h0 < h1 else (h >= h0 or h < h1)
		if dedans:
			return str(ag[2]) if not (ag[2] is Array) else str((ag[2] as Array)[0])
	return ""


func _serie() -> void:
	var ys263: Node3D = planete_v222
	ys263.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	temps_v56.set_hour(11.0)
	var bl263: Node3D = ys263.blobs
	bl263.load_data({"visite": true})
	bl263.tous_nes()
	await _att(0.5)
	var il263: Node3D = bl263.ville
	var cr263: Node3D = il263.cour_v263
	_ok(cr263 != null and cr263.chemin.size() > 20 and cr263.longueur > 100.0 and cr263.plots.size() == 7 and cr263._gelees.size() == 8,
		"la cour : le trajet de la relève (%.0f m), sept colonnes, le trampoline et ses gelées" % (float(cr263.longueur) if cr263 != null else 0.0))
	var manquent263: Array = []
	var noms263: Array = ["jeux_depart", "jeux_banc", "jeux_trampoline", "kiosque_chef"]
	for k263 in range(1, 6):
		noms263.append("cour_%d" % k263)
	for k2_263 in range(1, 19):
		noms263.append("fete_%d" % k2_263)
	for n263 in noms263:
		if not il263.spots.has(n263) or str((il263.spots[n263] as Dictionary).get("node", "")) == "":
			manquent263.append(n263)
	_ok(manquent263.is_empty(), "les places de la cour, du kiosque, du jardin et des dix-huit danseurs existent et sont reliées %s" % str(manquent263))
	var dj263: Node = donjon_v35
	var ids263: Array = []
	for it263 in dj263._interactions:
		ids263.append(str(it263.get("id", "")))
	_ok("blobs_audience" in ids263 and "blobs_danse" in ids263 and "blobs_records" in ids263, "l'audience, la danse, le tableau des records")
	# les noms des lieux
	place_player_v35(cr263.jardin + Vector3(0, 0.3, 0), cr263.f_jardin)
	await _att(0.5)
	var nom_j263: String = str(bl263.place_name(_pos()))
	place_player_v35(cr263.porte_cg + Vector3(0, 0.3, 0), Vector3(1, 0, 0))
	await _att(0.5)
	var nom_c263: String = str(bl263.place_name(_pos()))
	_ok("Jardin des Jeux" in nom_j263 and "Corps de garde" in nom_c263, "« %s » ; « %s »" % [nom_j263, nom_c263])
	# le trampoline : on y rebondit haut
	var r0_263: int = int(cr263.rebonds)
	place_player_v35(cr263.trampoline + Vector3(0, 0.2, 0), cr263.f_jardin)
	var haut263: float = 0.0
	for i263 in range(90):
		await get_tree().physics_frame
		haut263 = maxf(haut263, _pos().y - cr263.trampoline.y)
	_ok(int(cr263.rebonds) > r0_263 and haut263 > 2.5, "le trampoline de gelée : %d rebond(s), jusqu'à %.1f m" % [int(cr263.rebonds) - r0_263, haut263])
	await _jusqua263(func(): return pc_body.is_on_floor() and _pos().y - cr263.jardin.y < 0.5, 4.0)
	place_player_v35(cr263.jardin + Vector3(0, 0.3, 0) + cr263.f_jardin * 12.0, -cr263.f_jardin)
	await _att(1.0)
	# la course de rebonds : de colonne en colonne jusqu'au podium
	var pieces0_263: int = int(inventory_v28.count("piece"))
	var coupes0_263: int = int(inventory_v28.count("coupe_rebonds"))
	place_player_v35(cr263.plots[0] + Vector3(0, 0.15, 0), cr263.f_jardin)
	var parti263: bool = await _jusqua263(func(): return cr263.course == "en_cours", 3.0)
	await _att(0.3)
	var depart_msg263: String = str(message.text)
	var suite263: int = 0
	for i2_263 in range(1, 7):
		var p263: Vector3 = cr263.plots[i2_263]
		place_player_v35(p263 + Vector3(0, 0.15, 0), cr263.f_jardin)
		var vu263: bool = await _jusqua263(func(): return int(cr263.plot_touche) == i2_263, 3.0)
		if vu263:
			suite263 += 1
	_ok(parti263 and "partez" in depart_msg263 and suite263 == 6, "la course : le départ (« %s »), six colonnes de suite (%d / 6)" % [depart_msg263.left(30), suite263])
	place_player_v35(cr263.podium + Vector3(0, 0.15, 0), cr263.f_jardin)
	var fini263: bool = await _jusqua263(func(): return int(cr263.courses_finies) == 1, 4.0)
	await _att(0.3)
	var arrivee263: String = str(message.text)
	_ok(fini263 and float(cr263.record) > 0.5 and float(cr263.record) < 40.0 and "podium" in arrivee263 and int(inventory_v28.count("coupe_rebonds")) == mini(coupes0_263 + 1, 1)
		and int(inventory_v28.count("piece")) >= pieces0_263 + 15,
		"sur le podium : %.1f s, la coupe des rebonds et 15 pièces (« %s »)" % [float(cr263.record), arrivee263.left(40)])
	# le plouf : on repart, on tombe dans le bassin
	place_player_v35(cr263.plots[0] + Vector3(0, 0.15, 0), cr263.f_jardin)
	await _jusqua263(func(): return cr263.course == "en_cours", 3.0)
	var bassin263: Vector3 = ((cr263.plots[2] as Vector3) + (cr263.plots[3] as Vector3)) * 0.5
	bassin263.y = cr263.jardin.y + 0.3
	place_player_v35(bassin263, cr263.f_jardin)
	var plouf263: bool = await _jusqua263(func(): return cr263.course == "", 3.0)
	await _att(0.3)
	_ok(plouf263 and "Plouf" in str(message.text), "dans le bassin : « %s »" % str(message.text).left(40))
	# le tableau des records
	bl263.tableau_records()
	await _att(0.2)
	_ok("ton nom" in str(message.text) and "Guimauve" in str(message.text), "le tableau des records : « %s »" % str(message.text).left(60))
	var sv263: Dictionary = bl263.serialize()
	_ok(sv263.has("cour") and int((sv263["cour"] as Dictionary).get("courses", 0)) == 1 and float((sv263["cour"] as Dictionary).get("record", 0.0)) > 0.0,
		"ce qui se garde : %s" % str(sv263.get("cour", {})))
	# la relève de la garde : à 10 h, le détachement sort du Corps de garde
	place_player_v35(il263.W(-3.0, 112.0), Vector3(-1, 0, 0))
	await _att(0.5)
	await _ecran_libre263()
	temps_v56.set_hour(10.02)
	await _att(1.0)
	var det263: Array = cr263._defile
	var cap263: Vector3 = (det263[0][0] as Node3D).global_position if not det263.is_empty() else Vector3.INF
	var p1_263: Vector3 = cap263
	await _att(2.0)
	var p2_263: Vector3 = (det263[0][0] as Node3D).global_position if not cr263._defile.is_empty() else Vector3.INF
	# (l'annonce attend que le texte d'avant, le tableau des records, ait quitté l'écran)
	var tamb263: bool = await _jusqua263(func(): return "Tambours" in str(message.text), 12.0)
	_ok(det263.size() == 12 and cap263.distance_to(cr263.porte_cg) < 6.0 and tamb263,
		"10 h : douze gardes sortent du Corps de garde (le capitaine à %.1f m de la porte) ; « %s »" % [cap263.distance_to(cr263.porte_cg), str(message.text).left(30)])
	_ok(p1_263.distance_to(p2_263) > 2.0 and p1_263.distance_to(p2_263) < 8.0, "ils marchent au pas (%.1f m en 2 s)" % p1_263.distance_to(p2_263))
	# la cérémonie devant la grille
	var aller263: float = float(cr263.longueur) / Cour263.PAS
	var fin263: Vector3 = cr263.chemin[cr263.chemin.size() - 1]
	place_player_v35(fin263 + Vector3(0, 0.3, 8.0), Vector3(0, 0, -1))
	await _att(0.5)
	await _ecran_libre263()
	temps_v56.set_hour(10.0 + (aller263 + 2.0) / 60.0)
	await _att(1.0)
	var cap2_263: Vector3 = (cr263._defile[0][0] as Node3D).global_position if not cr263._defile.is_empty() else Vector3.INF
	var mus_r263: String = str(bl263.musique("prevue"))
	var cer263: bool = await _jusqua263(func(): return "relève de la garde" in str(message.text), 10.0)
	_ok(cap2_263.distance_to(fin263) < 2.5 and cer263 and mus_r263 == "",
		"la cérémonie devant la grille (le capitaine à %.1f m) ; les tambours couvrent la musique (« %s ») ; « %s »" % [cap2_263.distance_to(fin263), mus_r263, str(message.text).left(30)])
	temps_v56.set_hour(10.0 + (2.0 * aller263 + Cour263.CEREMONIE + 10.0) / 60.0)
	await _att(0.6)
	_ok(cr263._defile.is_empty() and str(bl263.musique("prevue")) == "prevue", "la relève finie, plus personne ; la musique revient")
	# la fête : à 22 h, la fanfare, les feux, la musique de la fête
	place_player_v35(il263.W(0.0, 24.0), Vector3(0, 0, -1))
	await _att(0.5)
	await _ecran_libre263()
	temps_v56.set_hour(22.2)
	await _att(1.0)
	var fan263: int = 0
	for f263 in cr263._fanfare:
		var pf263: Vector3 = (f263[0] as Node3D).global_position
		if Vector2(pf263.x - cr263.kiosque.x, pf263.z - cr263.kiosque.z).length() < Cour263.R_KIOSQUE and absf(pf263.y - cr263.kiosque.y - 0.55) < 0.2:
			fan263 += 1
	var feux0_263: int = int(cr263.feux_tires)
	var t_f263: int = Time.get_ticks_msec()
	await _jusqua263(func(): return "fanfare" in str(message.text), 12.0)
	var annonce263: String = str(message.text)
	if Time.get_ticks_msec() - t_f263 < 4000:
		await _att((4000 - (Time.get_ticks_msec() - t_f263)) / 1000.0)
	_ok(fan263 == 4 and int(cr263.feux_tires) >= feux0_263 + 2 and "fanfare" in annonce263 and str(bl263.musique("prevue")) == "fete_lanternes",
		"22 h : quatre musiciens au kiosque (%d), %d bouquets en 4 s, la musique de la fête ; « %s »" % [fan263, int(cr263.feux_tires) - feux0_263, annonce263.left(30)])
	var danseurs263: Dictionary = {}
	for h263 in bl263.habitants:
		var sp263: String = _a_l_heure263((h263 as Node).profile.get("agenda", []), 23.0)
		if sp263.begins_with("fete_") or sp263 == "kiosque_chef":
			danseurs263[sp263] = int(danseurs263.get(sp263, 0)) + 1
	var poses263: int = 0
	for k3_263 in range(1, 19):
		if str((il263.spots.get("fete_%d" % k3_263, {}) as Dictionary).get("pose", "")) == "danse":
			poses263 += 1
	_ok(danseurs263.size() == 19 and poses263 == 18, "à 23 h, dix-huit danseurs à dix-huit places (pose « danse » : %d) et le chef au kiosque (%d places prises)" % [poses263, danseurs263.size()])
	bl263.danser()
	await _att(0.2)
	_ok("ondules" in str(message.text) and "Guimauve" in str(message.text), "danser : « %s »" % str(message.text).left(40))
	temps_v56.set_hour(4.0)
	await _att(0.6)
	_ok(cr263._fanfare.is_empty() and not cr263.fete_active(4.0) and str(bl263.musique("prevue")) == "prevue", "4 h : la fête est finie")
	# l'audience du roi : seulement de 15 h à 17 h
	temps_v56.set_hour(12.0)
	bl263.audience()
	await _att(0.2)
	_ok(int(bl263.audiences) == 0 and "15 h à 17 h" in str(message.text), "à midi, pas d'audience : « %s »" % str(message.text).left(40))
	# la cour : devant la grille quand le palais est fermé, dans la salle du trône quand il est ouvert
	temps_v56.set_hour(15.5)
	await _att(0.8)
	var g263: Vector3 = il263.grille
	var devant263: int = 0
	for k4_263 in range(1, 6):
		if ((il263.spots["cour_%d" % k4_263] as Dictionary)["pos"] as Vector3).distance_to(g263) < 12.0:
			devant263 += 1
	bl263.palais_ouvert = true
	await _att(0.8)
	var pal263: Node3D = il263.palais_v258
	var salle263: int = 0
	for k5_263 in range(1, 6):
		if ((il263.spots["cour_%d" % k5_263] as Dictionary)["pos"] as Vector3).distance_to(pal263.trone) < 12.0:
			salle263 += 1
	var gelon263: String = _a_l_heure263((bl263.by_id["gelon"] as Node).profile.get("agenda", []), 15.5)
	_ok(devant263 == 5 and salle263 == 5 and gelon263 == "cour_1", "la cour : devant la grille (%d), puis dans la salle du trône (%d) ; Gélon à %s" % [devant263, salle263, gelon263])
	var med0_263: int = int(inventory_v28.count("medaille_goutte"))
	bl263.audience()
	await _att(15.5)
	_ok(int(bl263.audiences) == 1 and int(inventory_v28.count("medaille_goutte")) == 1 and "Ordre de la Goutte" in str(message.text),
		"la première audience : l'Ordre de la Goutte (%d → %d) ; « %s »" % [med0_263, int(inventory_v28.count("medaille_goutte")), str(message.text).left(40)])
	bl263.audience()
	await _att(7.0)
	_ok(int(bl263.audiences) == 2 and "Flotte des Nuages" in str(message.text) and int(inventory_v28.count("medaille_goutte")) == 1, "la deuxième : le roi parle de la Flotte des Nuages")
	bl263.palais_ouvert = false
	_ok(int(bl263.trouvailles().get("audience_roi", 0)) == 1 and int(bl263.trouvailles().get("course_rebonds", 0)) == 1, "les trouvailles : l'audience, la course")
	# Berlingot, le maître des jeux ; les objets neufs
	var be263: Node = bl263.by_id.get("berlingot", null)
	_ok(be263 != null and _a_l_heure263(be263.profile.get("agenda", []), 11.0) == "jeux_depart" and _a_l_heure263(be263.profile.get("agenda", []), 23.0) == "fete_18",
		"Berlingot : au départ de la course le jour, à la fête le soir")
	var objets263: int = 0
	for o263 in ["medaille_goutte", "coupe_rebonds"]:
		var md263: Node3D = inventory_v28.make_model(o263)
		if Inv263.ITEMS.has(o263) and inventory_v28._icons.has(o263) and md263 != null and md263.get_child_count() > 0:
			objets263 += 1
		if md263 != null:
			md263.queue_free()
	_ok(objets263 == 2, "l'Ordre de la Goutte, la coupe des rebonds : leur image et leur modèle (%d / 2)" % objets263)
	# pas d'arbre dans le jardin ni au kiosque ; la construction par morceaux
	var dedans263: int = 0
	for ar263 in il263._arbres:
		if not cr263.libre_ile(ar263[0], 0.0):
			dedans263 += 1
	_ok(dedans263 == 0, "aucun arbre dans le Jardin des Jeux, au kiosque, au Corps de garde (%d)" % dedans263)
	var pire263: Array = ["", 0.0]
	for e263 in il263.etapes_ms:
		if float(e263[1]) > float(pire263[1]):
			pire263 = e263
	_ok(float(pire263[1]) < 60.0, "Haute-Gelée se construit toujours par morceaux (le plus long : %s, %.0f ms)" % [str(pire263[0]), float(pire263[1])])
	# en anglais et en espagnol
	Langue263.choisir("en", false)
	await _images(2)
	var en1_263: String = Langue263.t("Haute-Gelée, le Jardin des Jeux")
	var en2_263: String = Langue263.t("E : demander audience au roi")
	_ok(en1_263 == "Haute-Gelée, the Games Garden" and en2_263 == "E: ask the king for an audience", "en anglais : « %s » / « %s »" % [en1_263, en2_263])
	Langue263.choisir("es", false)
	await _images(2)
	var es1_263: String = Langue263.t("Ordre de la Goutte")
	var es2_263: String = Langue263.t("Course de rebonds : partez ! De colonne en colonne, jusqu'au podium.")
	_ok(es1_263 == "Orden de la Gota" and es2_263.begins_with("Carrera de rebotes"), "en espagnol : « %s » / « %s »" % [es1_263, es2_263.left(30)])
	Langue263.choisir("fr", false)
	await _images(2)
	temps_v56.set_hour(11.0)
	bl263.load_data({})
