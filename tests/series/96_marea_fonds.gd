## V273 : les fonds de Maréa. Sous chaque village, sa lagune ; autour, le récif (un plateau de 7 à 14 m) ; à
## 165 m environ du bord, le tombant ; au large, les grands fonds vers 60 m. Le grand fond (un maillage grossier)
## bâti pendant le voyage ; autour du joueur, le fond fin (5 × 5 carreaux) et le décor (3 × 3) bâtis à la demande,
## quelques millisecondes par image ; des coraux au récif, des laminaires au Nord, rien hors de l'eau ; la vie
## autour du plongeur ; l'Escale et les haut-fonds des villages comme avant.
const NOM := "96_marea_fonds"
const VIL273 = preload("res://scripts/planete_v268/villages.gd")


func _serie() -> void:
	var pl273: Node3D = planete_v222
	pl273.testeur_marea_v268(true)
	await _att(1.5)
	var ma273: Node3D = pl273.eau
	_ok(str(pl273.lieu) == "eau" and ma273.construite and ma273.montree, "sur Maréa (mode testeur)")
	var fo273: Node3D = ma273.fonds
	_ok(fo273 != null and fo273.construit and fo273.visible, "les fonds de Maréa sont là")
	if fo273 == null:
		return
	_note(true, "construction : %s" % str(ma273.etapes_ms.slice(-4)))
	var pire273: float = 0.0
	for e273 in ma273.etapes_ms:
		if str(e273[0]).begins_with("fonds"):
			pire273 = maxf(pire273, float(e273[1]))
	_ok(pire273 < 400.0, "chaque étape des fonds, pendant le voyage : au plus %d ms" % int(pire273))
	_ok(fo273.gros != null and fo273.gros.mesh != null, "le grand fond : un maillage sur toute la mer")

	# --- le relief
	var gp273: Vector2 = VIL273.VILLAGES[0]["pos"]
	_ok(absf(VIL273.fond_rel(gp273.x, gp273.y) + 4.2) < 0.3, "sous Grand-Ponton, son haut-fond (4,2 m)")
	var recif273: Array = []
	var large273: Array = []
	for k273 in range(12):
		var a273: float = TAU * k273 / 12.0
		var dir273 := Vector2(cos(a273), sin(a273))
		var q273: Vector2 = gp273 + dir273 * (95.0 + 90.0)
		recif273.append(VIL273.fond_rel(q273.x, q273.y))
		var q2_273: Vector2 = gp273 + dir273 * (95.0 + 320.0)
		large273.append(VIL273.fond_rel(q2_273.x, q2_273.y))
	_ok(recif273.max() < -2.5 and recif273.min() > -16.0, "le récif autour de Grand-Ponton : de %.1f à %.1f m" % [recif273.min(), recif273.max()])
	_ok(large273.max() < -40.0 and large273.min() > -80.0, "au large : les grands fonds, de %.1f à %.1f m" % [large273.min(), large273.max()])
	var mur273: float = 0.0
	for d273 in range(200, 320, 2):
		var hA273: float = VIL273.fond_rel(gp273.x, gp273.y + d273)
		var hB273: float = VIL273.fond_rel(gp273.x, gp273.y + d273 + 2.0)
		mur273 = maxf(mur273, hA273 - hB273)
	_ok(mur273 > 4.0, "le tombant : une paroi (jusqu'à %.1f m de chute sur 2 m)" % mur273)
	_ok(str(VIL273.zone_rel(gp273.x, gp273.y)[0]) == "lagune" and str(VIL273.zone_rel(gp273.x, gp273.y + 185.0)[0]) == "recif" and str(VIL273.zone_rel(gp273.x, gp273.y + 420.0)[0]) == "large", "les zones : lagune, récif, large")
	_ok(absf(_height_at(ma273.CENTRE.x + gp273.x, ma273.CENTRE.z + gp273.y + 185.0) - (ma273.CENTRE.y + VIL273.fond_rel(gp273.x, gp273.y + 185.0))) < 0.01, "le jeu (la nage) suit ce fond")

	# --- autour du joueur : sur le récif de Grand-Ponton, en bateau au-dessus
	var ici273: Vector3 = ma273.CENTRE + Vector3(gp273.x + 20.0, 0.0, gp273.y + 180.0)
	var t0_273: int = Time.get_ticks_msec()
	var max_us273: int = 0
	for i273 in range(400):
		var u273: int = Time.get_ticks_usec()
		fo273.tick(0.016, ici273)
		max_us273 = maxi(max_us273, Time.get_ticks_usec() - u273)
		if fo273.sols.size() >= 25 and fo273._tous_decors() and fo273.chantier.is_empty():
			break
	_ok(fo273.sols.size() >= 25 and fo273._tous_decors(), "autour du joueur : 5 × 5 carreaux de fond, 3 × 3 de décor (%d, en %d ms)" % [fo273.sols.size(), Time.get_ticks_msec() - t0_273])
	_ok(max_us273 < 9000, "par image, la construction prend au plus %.1f ms" % (max_us273 / 1000.0))
	fo273._poser_decor()
	var coraux273: int = 0
	for n273 in ["branchu_violet", "branchu_orange", "branchu_bleu", "branchu_rose", "cerveau_ocre", "cerveau_vert", "table", "gorgone_rouge"]:
		coraux273 += fo273.combien(n273)
	_ok(coraux273 > 150, "des coraux sur le récif de Grand-Ponton (%d)" % coraux273)
	_ok(fo273.combien("herbier") > 150, "des herbiers dans les chenaux de sable (%d)" % fo273.combien("herbier"))
	_ok(fo273.combien("laminaire") == 0, "pas de laminaires dans les eaux chaudes")
	# rien ne dépasse de l'eau
	# (les transformations lues dans les tampons du décor : sans écran, un MultiMesh ne les garde pas)
	var haut273: float = -999.0
	var quoi273: String = ""
	for c273 in fo273.decors:
		for k273 in range(fo273.sortes.size()):
			var b273: PackedFloat32Array = fo273.decors[c273][k273]
			var aabb_k273: AABB = fo273.sortes[k273]["aabb"]
			for q273 in range(0, b273.size(), 16):
				var bas273 := Basis(Vector3(b273[q273], b273[q273 + 4], b273[q273 + 8]), Vector3(b273[q273 + 1], b273[q273 + 5], b273[q273 + 9]), Vector3(b273[q273 + 2], b273[q273 + 6], b273[q273 + 10]))
				var xf273 := Transform3D(bas273, Vector3(b273[q273 + 3], b273[q273 + 7], b273[q273 + 11]))
				var y273: float = (xf273 * aabb_k273).end.y
				if y273 > haut273:
					haut273 = y273
					quoi273 = "%s à %s" % [str(fo273.sortes[k273]["nom"]), str(xf273.origin.round())]
	_ok(haut273 < VIL273.MER - 0.3, "rien ne dépasse de l'eau (le plus haut : %.2f m, %s)" % [haut273, quoi273])
	# le même décor à chaque fois (la graine du carreau)
	var avant273: int = fo273.objets
	fo273.decors.clear()
	fo273.tout_autour(ici273)
	_ok(fo273.objets == avant273, "le même décor, rebâti (%d objets)" % fo273.objets)

	# --- au Nord : Froidécume, une forêt de laminaires
	var fr273: Vector2 = VIL273.VILLAGES[2]["pos"]
	fo273.tout_autour(ma273.CENTRE + Vector3(fr273.x, 0.0, fr273.y + 150.0))
	_ok(fo273.combien("laminaire") > 100, "à Froidécume, une forêt de laminaires (%d)" % fo273.combien("laminaire"))
	_ok(fo273.combien("branchu_violet") + fo273.combien("cerveau_ocre") == 0, "et pas de coraux (les eaux froides)")
	_ok(fo273.sols.size() <= 49, "le fond lointain est oublié (%d carreaux gardés)" % fo273.sols.size())

	# --- plonger jusqu'aux grands fonds (chez nous, la mer s'arrête à 40 m : plus bas, c'est sous terre)
	var me273: Node = mer_v55
	var grand273: Vector3 = ma273.CENTRE + Vector3(gp273.x, 0.0, gp273.y + 420.0)
	var pieds273: Vector3 = Vector3(grand273.x, _height_at(grand273.x, grand273.z) + 6.0, grand273.z)
	_ok(me273.plancher() < -100.0 and pieds273.y < -40.0, "sur Maréa, la mer descend sous 40 m (le fond ici : %.1f m)" % _height_at(grand273.x, grand273.z))
	_ok(me273.should_swim(pieds273) and me273.is_sea(pieds273), "à %.0f m, on nage encore" % pieds273.y)
	_ok(not _in_dungeon_v35(pieds273), "un plongeur des grands fonds n'est pas « sous terre »")
	_ok(_in_dungeon_v35(Vector3(ma273.CENTRE.x, -260.0, ma273.CENTRE.z)), "les maisons de Maréa (à 260 m) restent des intérieurs")

	# --- la vie autour du plongeur
	var vie273: Node3D = fo273.vie
	_ok(vie273 != null, "la vie autour du plongeur (bancs, crabes)")
	if vie273 != null:
		vie273.essai = true
		var oeil273: Vector3 = ma273.CENTRE + Vector3(gp273.x + 20.0, -6.0, gp273.y + 180.0)
		for i2_273 in range(30):
			vie273.pas(0.05, oeil273, Vector3.FORWARD, true)
		_ok(vie273.bancs_pres(oeil273, 45.0) >= 4, "en plongeant sur le récif : des bancs autour (%d)" % vie273.bancs_pres(oeil273, 45.0))
		vie273.pas(0.05, oeil273, Vector3.FORWARD, false)
		vie273.essai = false
	pl273.testeur_marea_v268(false)
	await _att(0.5)
	_ok(mer_v55.plancher() == -40.0 and _in_dungeon_v35(Vector3(0, -45, 0)), "de retour chez nous : la mer s'arrête de nouveau à 40 m")
	# V279 : les taches blanches sous l'eau : le shader du fond ne prend plus la racine d'un nombre négatif
	# (sqrt(COLOR.r) sur le sable plat de Maréa, COLOR.r = 0 : NaN le long des arêtes, étalé par le halo)
	var sh279: String = FileAccess.get_file_as_string("res://shaders/fond_marin_v55.gdshader")
	_ok(sh279.contains("sqrt(max(COLOR.r, 0.0))") and not sh279.contains("sqrt(COLOR.r)"), "le fond de la mer ne fabrique plus de NaN (les taches blanches)")
	# V280 : la vraie cause des taches : les rayons de soleil sous l'eau prenaient pow() d'un nombre négatif au
	# bord de leur quad (NaN au bas du rayon, au-dessus du sable de Maréa) ; reproduit et vérifié hors du jeu
	var ry280: String = FileAccess.get_file_as_string("res://shaders/rayons_v55.gdshader")
	_ok(ry280.contains("pow(max(sin(UV.x * 3.14159), 0.0), 2.0)") and ry280.contains("pow(clamp(1.0 - down, 0.0, 1.0), 1.6)"), "les rayons de soleil sous l'eau ne fabriquent plus de NaN (les taches blanches)")
