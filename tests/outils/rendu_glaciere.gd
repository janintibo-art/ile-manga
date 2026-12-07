extends SceneTree
## V253 : des images d'atelier de la Glacière de Pogo-les-Glaces, premier étage (planete_v222/glaciere_caves.gd),
## sans le reste du jeu : chaque salle, ses caisses, ses Grelottins (posés, immobiles), la lumière bleue de la glace.
## Arguments : DOSSIER [tout | le nom d'une vue, ou plusieurs séparés par des virgules].
## Le rendu passe par OpenGL (xvfb) : c'est une approximation du jeu (Forward+ sur le PC).

const Caves = preload("res://scripts/planete_v222/glaciere_caves.gd")
const Modele = preload("res://scripts/planete_v222/grelottin.gd")

var out: String = ""
var quoi: String = "tout"
var cam: Camera3D
var cv: Node3D
var monde: Node3D
var fm: Node

## [nom, œil (local), cible (local), énigmes résolues ?]
var VUES: Array = [
	["caves_palier", Vector3(-1.2, 1.65, 1.2), Vector3(0.6, 1.2, 11.0), false],
	["caves_escalier", Vector3(1.6, 1.6, 6.0), Vector3(0.0, 2.0, -3.0), false],
	["caves_sardines", Vector3(0.0, 1.7, 11.4), Vector3(0.6, 0.4, 17.5), false],
	["caves_sardines_haut", Vector3(3.6, 4.1, 12.3), Vector3(-1.2, 0.0, 16.6), false],
	["caves_sardines_resolu", Vector3(3.6, 4.1, 12.3), Vector3(-1.2, 0.0, 16.6), true],
	["caves_couloir", Vector3(0.4, 1.6, 20.4), Vector3(-0.2, 0.9, 30.0), false],
	["caves_glaces", Vector3(0.0, 1.7, 32.4), Vector3(0.3, 0.4, 38.0), false],
	["caves_nid", Vector3(3.8, 1.75, 43.2), Vector3(-2.8, 0.6, 51.8), false],
	["caves_bonnets", Vector3(-1.0, 1.4, 49.6), Vector3(-3.6, 0.5, 52.8), false],
	["caves_grande", Vector3(0.0, 1.7, 56.4), Vector3(-0.4, 0.5, 62.0), false],
	["caves_fond", Vector3(2.8, 1.7, 66.9), Vector3(-0.4, -0.4, 74.0), false],
	["caves_bouchon", Vector3(0.6, -0.2, 73.4), Vector3(0.0, -1.1, 75.3), false],
	# V254 : le deuxième étage (X2 = 40, Y2 = -16)
	["caves2_arrivee", Vector3(38.5, -14.35, 1.5), Vector3(43.0, -14.5, 6.0), false],
	["caves2_lac", Vector3(40.0, -14.3, 11.4), Vector3(40.4, -15.7, 17.0), false],
	["caves2_lac_haut", Vector3(43.3, -11.9, 12.2), Vector3(39.0, -16.0, 16.5), false],
	["caves2_galerie", Vector3(40.4, -14.4, 21.6), Vector3(39.8, -15.1, 31.0), false],
	["caves2_miroirs", Vector3(40.0, -14.3, 33.4), Vector3(40.3, -15.7, 39.5), false],
	["caves2_trone", Vector3(40.0, -14.2, 45.2), Vector3(40.0, -14.0, 59.0), false],
	["caves2_trone_haut", Vector3(46.5, -10.5, 46.0), Vector3(39.0, -15.5, 56.0), false],
]


## Un faux « main » : la Glacière ne lui demande rien pour se construire (pas de donjon, pas de sac).
class FauxMain:
	extends Node
	var xr_active: bool = false
	var game_started: bool = false


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	out = args[0] if args.size() > 0 else "/tmp/rendu_glaciere"
	quoi = args[1] if args.size() > 1 else "tout"
	monde = Node3D.new()
	root.add_child(monde)
	fm = FauxMain.new()
	monde.add_child(fm)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.5, 0.64, 0.85)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.35
	env.fog_enabled = true
	env.fog_light_color = Color(0.03, 0.05, 0.08)
	env.fog_density = 0.007
	env.glow_enabled = true
	env.glow_intensity = 0.35
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.15
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.05
	env.adjustment_saturation = 1.06
	we.environment = env
	monde.add_child(we)
	cam = Camera3D.new()
	cam.fov = 70.0
	cam.near = 0.05
	monde.add_child(cam)
	cam.current = true
	_vues.call_deferred()


## (la Glacière se bâtit dans l'arbre : après les premières images)
func _construire() -> void:
	cv = Caves.new()
	monde.add_child(cv)
	cv.setup(fm, null)
	cv.placer(Transform3D(Basis(), Vector3(0, 0, 0)))
	var t0: int = Time.get_ticks_msec()
	cv.ensure_built()
	print("RENDU la Glacière construite en %d ms" % (Time.get_ticks_msec() - t0))
	cv._hide_all(true)
	cv.set_physics_process(false)
	# des Grelottins posés : trois dans le couloir, quatre au nid (deux boudent déjà)
	var poses: Array = [[Vector3(-1.1, 0.0, 24.6), Color(0.9, 0.15, 0.2), false], [Vector3(1.3, 0.0, 26.8), Color(0.2, 0.45, 0.95), false],
		[Vector3(0.1, 0.0, 29.0), Color(0.95, 0.8, 0.1), false], [Vector3(-1.8, 0.0, 47.5), Color(0.2, 0.7, 0.35), false],
		[Vector3(1.6, 0.0, 49.0), Color(0.95, 0.4, 0.75), true], [Vector3(-2.2, 0.0, 50.4), Color(0.6, 0.3, 0.9), true], [Vector3(2.8, 0.0, 52.6), Color(1.0, 0.5, 0.1), false],
		[Vector3(38.7, -16.0, 25.4), Color(0.2, 0.45, 0.95), false], [Vector3(41.5, -16.0, 27.6), Color(0.95, 0.8, 0.1), false], [Vector3(40.6, -16.0, 30.0), Color(0.2, 0.7, 0.35), true]]
	for p in poses:
		var g: Node3D = Modele.new()
		monde.add_child(g)
		g.construire(p[1])
		var at: Vector3 = cv.W(p[0])
		g.global_transform = Transform3D(Basis(Vector3.UP, PI + randf_range(-0.5, 0.5)), at)
		if bool(p[2]):
			g.bouder()


func _vues() -> void:
	for i in 5:
		await process_frame
	_construire()
	for i3 in 3:
		await process_frame
	DirAccess.make_dir_recursive_absolute(out)
	var n: int = 0
	for v in VUES:
		if quoi != "tout" and not (str(v[0]) in quoi.split(",")):
			continue
		if bool(v[3]):
			for s in ["sardines"]:
				var N: Dictionary = cv._niv[s]
				for k in range((N["blocs"] as Array).size()):
					N["blocs"][k]["case"] = N["cibles"][k]
					(N["blocs"][k]["noeud"] as Node3D).global_position = cv.W(cv._centre(N, N["cibles"][k]))
				cv._rafraichir(s)
		var oeil: Vector3 = cv.W(v[1])
		cam.global_transform = Transform3D(Basis(), oeil).looking_at(cv.W(v[2]), Vector3.UP)
		for i2 in 4:
			await process_frame
		var img: Image = root.get_viewport().get_texture().get_image()
		n += 1
		img.save_png("%s/%02d_%s.png" % [out, n, str(v[0])])
		print("RENDU %s" % str(v[0]))
	quit()
