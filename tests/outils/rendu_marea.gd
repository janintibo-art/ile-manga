extends SceneTree
## V268 : des images d'atelier de Maréa, la planète-océan, sans le reste du jeu : ses villages sur pilotis
## (planete_v268/villages.gd), ses bateaux, son ciel (ciel.gd), une mer (le shader de la mer de chez nous).
## Arguments : DOSSIER [tout | des mots des noms des vues, séparés par des virgules].
## Le rendu passe par OpenGL (xvfb) : c'est une approximation du jeu (Forward+ sur le PC).

const Villages = preload("res://scripts/planete_v268/villages.gd")
const Lignes = preload("res://scripts/planete_v268/lignes.gd")
const Marea = preload("res://scripts/planete_v268/marea.gd")
const Ciel = preload("res://scripts/planete_v268/ciel.gd")
const Fonds = preload("res://scripts/planete_v268/fonds.gd")
const Chasses = preload("res://scripts/planete_v268/chasses.gd")
const CHASSE := Vector3(320, -0.42, 320)   # V275 : une chasse au large (repère de la planète)
const CENTRE := Vector3(0, 0, -8000)

var out: String = ""
var quoi: String = "tout"
var n_img: int = 0
var villages: Node3D
var ciel: Node3D
var cam: Camera3D
var mer: MeshInstance3D
var lignes: Node3D
var fonds: Node3D                     # V273 : les fonds de Maréa
var dessous: MeshInstance3D
var chasses: Node3D                   # V275 : les chasses du large

## [nom, village (indice, -1 : le centre de la planète ; V269 : -2 : la première navette ; -3 : le premier
## voilier des habitants), œil et cible (dans le repère du village ou du bateau), heure]
var VUES: Array = [
	["grand_ponton_haut", 0, Vector3(70, 75, 150), Vector3(0, 0, 10), 10.5],
	["grand_ponton_place", 0, Vector3(11, 2.7, 9), Vector3(-6, 3.0, -6), 11.0],
	["grand_ponton_quai", 0, Vector3(27, 2.7, 26), Vector3(40, 2.0, 2), 16.5],
	["grand_ponton_escale", 0, Vector3(14, 6.5, 84), Vector3(0, 2.5, 30), 9.5],
	["grand_ponton_nuit", 0, Vector3(40, 14, 60), Vector3(0, 3, 0), 22.0],
	["lagon_haut", 1, Vector3(40, 50, 110), Vector3(0, 0, 0), 11.0],
	["lagon_pres", 1, Vector3(-6, 2.7, -34), Vector3(20, 3.5, -52), 15.0],
	# V278 : la vie de Lagon-Clair (le Grand Faré, ses nattes et ses deux étals ; le parc à perles ; les nasses)
	["lagon_fare", 1, Vector3(15, 4.0, 14), Vector3(0, 1.6, 0), 10.5],
	["lagon_etal_ecaille", 1, Vector3(5.2, 2.5, 1.2), Vector3(10.0, 1.6, 4.3), 11.0],
	["lagon_etal_natte", 1, Vector3(-5.2, 2.5, 1.2), Vector3(-10.0, 1.6, 4.3), 15.5],
	["lagon_perles", 1, Vector3(-48, 3.2, 14), Vector3(-60, 0.2, 29), 16.5],
	["lagon_nasses", 1, Vector3(52, 2.6, 15), Vector3(46.5, 1.0, 19.5), 9.5],
	["froidecume_haut", 2, Vector3(50, 40, 80), Vector3(0, 0, -5), 10.0],
	["froidecume_quai", 2, Vector3(-22, 2.7, 6), Vector3(10, 3.0, -8), 17.5],
	["lanternes_haut", 3, Vector3(60, 48, 95), Vector3(0, 0, 0), 10.0],
	["lanternes_rue", 3, Vector3(-30, 2.7, -15.5), Vector3(10, 4.0, -17), 18.05],
	["lanternes_nuit", 3, Vector3(14, 4.5, 40), Vector3(0, 5, 0), 22.5],
	["filets_haut", 4, Vector3(40, 38, 75), Vector3(0, 0, 0), 9.0],
	["cale_seche_haut", 5, Vector3(-50, 36, 60), Vector3(-8, 0, -6), 15.5],
	["cale_seche_chantier", 5, Vector3(-36, 9.0, 16), Vector3(-12, 2.0, -10), 10.0],
	["cordelune_haut", 6, Vector3(50, 34, 70), Vector3(0, 3, 0), 10.0],
	["cordelune_pont", 6, Vector3(22, 7.4, 20), Vector3(-10, 6.5, 25), 17.0],
	["bois_flotte_haut", 7, Vector3(36, 30, 62), Vector3(0, 0, 0), 12.0],
	["roselieres_haut", 8, Vector3(30, 28, 55), Vector3(0, 0, 0), 9.5],
	["roselieres_pres", 8, Vector3(3, 2.0, 12), Vector3(-3, 1.6, -3), 16.0],
	["tourne_phare_haut", 9, Vector3(45, 30, 70), Vector3(0, 8, 0), 17.4],
	["tourne_phare_nuit", 9, Vector3(-40, 6, 60), Vector3(0, 16, 0), 23.0],
	["planete_haut", -1, Vector3(0, 1700, 2300), Vector3(0, 0, 0), 11.0],
	["large", -1, Vector3(200, 3.0, 160), Vector3(0, 6, -40), 17.8],
	["affiche", 0, Vector3(70, 7, 44), Vector3(-10, 6, 0), 16.6],
	["gp_terrasse", 0, Vector3(15.5, 3.2, 13.5), Vector3(-3, 1.4, 1), 16.8],
	["gp_guichet", 0, Vector3(21.5, 2.7, -4.5), Vector3(25.4, 1.8, 4.6), 11.0],
	["gp_criee", 0, Vector3(-2.0, 2.6, 5.5), Vector3(-6.0, 1.6, -3.0), 10.5],
	["gp_veillee", 0, Vector3(3.5, 3.0, 13.0), Vector3(-5.0, 2.0, 6.5), 21.3],
	["gp_peche_etal", 0, Vector3(13.5, 2.7, -2.2), Vector3(15.9, 1.7, 4.3), 10.5],
	["gp_peche_haut", 0, Vector3(24.0, 9.0, -8.0), Vector3(15.5, 1.0, 4.0), 15.0],
	["navette_quai", -2, Vector3(16, 4.5, 14), Vector3(0, 1.5, -1), 10.5],
	["navette_bord", -2, Vector3(-1.05, 4.45, -0.6), Vector3(-2.5, 3.2, -30.0), 11.5],
	["navette_cote", -2, Vector3(-26, 3.0, -8), Vector3(0, 2.0, 0), 16.8],
	["voilier_large", -3, Vector3(22, 3.5, -18), Vector3(0, 4.0, 0), 15.5],
	# V273 : les fonds (sous l'eau : une brume bleu-vert, comme mer_v55 dans le jeu)
	["fond_lagune", 0, Vector3(24, -2.2, 40), Vector3(4, -4.0, 18), 11.0],
	["fond_recif", 0, Vector3(6, -5.5, 150), Vector3(16, -10.0, 172), 11.0],
	["fond_recif_lagon", 1, Vector3(0, -4.5, 128), Vector3(14, -9.0, 150), 12.0],
	["fond_froid", 2, Vector3(0, -5.0, 120), Vector3(12, -10.0, 142), 11.0],
	["fond_tombant", 0, Vector3(0, -5.0, 240), Vector3(0, -30.0, 285), 11.0],
	["fond_tombant_cote", 0, Vector3(40, -22.0, 275), Vector3(0, -24.0, 250), 11.0],
	["fond_large", -1, Vector3(300, -44, 300), Vector3(325, -56, 330), 11.0],
	["recif_du_bateau", 1, Vector3(0, 3.5, 115), Vector3(6, -8.0, 140), 12.0],
	# V275 : une chasse du large (-4 : repère de la chasse)
	["chasse_loin", -4, Vector3(38, 3.0, 46), Vector3(0, 5.0, 0), 10.0],
	["chasse_pres", -4, Vector3(12, 2.2, 15), Vector3(0, 5.5, 0), 16.5],
	["chasse_dessus", -4, Vector3(10, 24.0, 12), Vector3(0, 6.0, 0), 11.0],
]


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	out = args[0] if args.size() > 0 else "/tmp/rendu_marea"
	quoi = args[1] if args.size() > 1 else "tout"
	DirAccess.make_dir_recursive_absolute(out)
	var racine := Node3D.new()
	root.add_child(racine)
	ciel = Ciel.new()
	racine.add_child(ciel)
	ciel.construire(null, null)
	var we := WorldEnvironment.new()
	we.environment = ciel.env
	# (les réglages de notre monde, que le jeu recopie : main.gd)
	ciel.env.tonemap_mode = Environment.TONE_MAPPER_AGX
	ciel.env.tonemap_exposure = 1.0
	ciel.env.adjustment_enabled = true
	ciel.env.adjustment_contrast = 1.05
	ciel.env.adjustment_saturation = 1.06
	racine.add_child(we)
	villages = Villages.new()
	racine.add_child(villages)
	villages.centre = CENTRE
	var t0: int = Time.get_ticks_msec()
	while villages.construire_un():
		pass
	print("RENDU : %d villages en %d ms, %d triangles" % [villages.faits, Time.get_ticks_msec() - t0, villages.triangles])
	# V269 : les navettes et les bateaux des habitants (à leur place de départ)
	var ma: Node3D = Marea.new()
	racine.add_child(ma)
	lignes = Lignes.new()
	racine.add_child(lignes)
	var t1: int = Time.get_ticks_msec()
	lignes.construire(null, ma, villages)
	print("RENDU : lignes en %d ms, %d navettes, %d bateaux des habitants" % [Time.get_ticks_msec() - t1, lignes.navettes.size(), lignes.trafic.size()])
	# la mer : le même shader que chez nous
	mer = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(2400, 2400)
	pm.subdivide_width = 96
	pm.subdivide_depth = 96
	mer.mesh = pm
	var mm := ShaderMaterial.new()
	mm.shader = load("res://shaders/water_hd.gdshader")
	mm.set_shader_parameter("ripple_n", load("res://assets/textures/water/water_n.png"))
	mer.material_override = mm
	racine.add_child(mer)
	# (au-delà : une grande nappe de la même eau, presque sans sommets)
	var loin := MeshInstance3D.new()
	var pl := PlaneMesh.new()
	pl.size = Vector2(24000, 24000)
	pl.subdivide_width = 8
	pl.subdivide_depth = 8
	loin.mesh = pl
	loin.material_override = mm
	loin.position.y = -0.6
	mer.add_child(loin)
	# V273 : les fonds (tout bâti d'un coup)
	fonds = Fonds.new()
	fonds.setup(null, ma, CENTRE)
	racine.add_child(fonds)
	var t2: int = Time.get_ticks_msec()
	while fonds.construire_un():
		pass
	print("RENDU : fonds en %d ms" % (Time.get_ticks_msec() - t2))
	# V275 : une chasse du large
	chasses = Chasses.new()
	racine.add_child(chasses)
	chasses.setup(null, null, CENTRE)
	chasses.forcer(CENTRE + CHASSE)
	# (sous l'eau : la surface vue d'en dessous, une nappe bleu-vert ; le jeu a la sienne, mer_v55)
	dessous = MeshInstance3D.new()
	var pd := PlaneMesh.new()
	pd.size = Vector2(4000, 4000)
	pd.flip_faces = true
	dessous.mesh = pd
	var md := StandardMaterial3D.new()
	md.albedo_color = Color(0.25, 0.6, 0.62)
	md.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dessous.material_override = md
	dessous.visible = false
	racine.add_child(dessous)
	cam = Camera3D.new()
	cam.far = 9000.0
	cam.fov = 62.0
	racine.add_child(cam)
	cam.make_current()
	for i in range(6):
		await process_frame
	for v in VUES:
		var voulu: bool = quoi == "tout"
		for mot in quoi.split(","):
			if str(v[0]).contains(mot):
				voulu = true
		if not voulu:
			continue
		var iv: int = int(v[1])
		var xf := Transform3D(Basis.IDENTITY, CENTRE)
		if iv >= 0 and iv < villages.noeuds.size():
			xf = (villages.noeuds[iv] as Node3D).global_transform
		elif iv == -2:
			xf = (lignes.navettes[0]["noeud"] as Node3D).global_transform
			xf.basis = Basis(Vector3.UP, (lignes.navettes[0]["coque"] as RefCounted).cap)
		elif iv == -4:
			xf = Transform3D(Basis.IDENTITY, CENTRE + Vector3(CHASSE.x, 0.0, CHASSE.z))
		elif iv == -3:
			for t in lignes.trafic:
				if str(t["modele"]) == "voilier_voile":
					var c: RefCounted = t["coque"]
					xf = Transform3D(Basis(Vector3.UP, c.cap), Vector3(c.pos.x, 0.0, c.pos.y))
					break
		var oeil: Vector3 = xf * (v[2] as Vector3)
		var cible: Vector3 = xf * (v[3] as Vector3)
		cam.look_at_from_position(oeil, cible, Vector3.UP)
		mer.global_position = Vector3(snappedf(oeil.x, 20.0), -0.42, snappedf(oeil.z, 20.0))
		dessous.global_position = Vector3(oeil.x, -0.45, oeil.z)
		ciel.espace = 0.0
		ciel.altitude = oeil.y
		ciel.regler(float(v[4]))
		villages.regler_nuit(1.0 - ciel.jour)
		fonds.tout_autour(oeil)
		var sous: bool = oeil.y < -0.42
		dessous.visible = sous
		for i2 in range(4):
			ciel.avancer(0.033)
			ciel.env.fog_enabled = sous
			if sous:
				ciel.env.fog_light_color = Color(0.04, 0.3, 0.36)
				ciel.env.fog_light_energy = 1.0
				ciel.env.fog_density = 0.045
				ciel.env.fog_sky_affect = 1.0
				ciel.env.fog_height_density = 0.0
			villages.tick(0.033, oeil)
			lignes._poser_trafic(oeil)
			chasses.tick(0.033, oeil)
			await process_frame
		await _shot(str(v[0]))
	quit()


func _shot(nom: String) -> void:
	await process_frame
	n_img += 1
	var img: Image = root.get_texture().get_image()
	img.save_png("%s/%02d_%s.png" % [out, n_img, nom])
	print("RENDU ", nom)
