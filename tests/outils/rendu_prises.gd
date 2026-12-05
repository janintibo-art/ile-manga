extends SceneTree
## V247 : une image d'atelier des petits objets de dehors (prises_v247._fabriquer) : alignés sur une table,
## de près. Rendu OpenGL (xvfb) : une approximation du jeu. Argument : DOSSIER.

const Prises = preload("res://scripts/prises_v247.gd")
const SORTES := ["buche", "poelon", "chope", "seau", "pot_fleurs", "pomme", "livre", "gobelet", "bouteille", "noix_coco", "ballon", "coquillage"]


func _initialize() -> void:
	var out: String = str(OS.get_cmdline_user_args()[0])
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.55, 0.62, 0.7)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.9, 0.9, 0.95)
	e.ambient_light_energy = 0.7
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 150, 0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	root.add_child(sun)
	var sol := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(6.0, 0.1, 2.0)
	sol.mesh = bm
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.62, 0.48, 0.34)
	sol.material_override = sm
	sol.position = Vector3(0, -0.05, 0)
	root.add_child(sol)
	var cam := Camera3D.new()
	cam.fov = 32.0
	root.add_child(cam)
	cam.current = true
	var P: Node3D = Prises.new()
	root.add_child(P)
	for k in range(3):
		await process_frame
	var noeuds: Array = []
	for i in range(SORTES.size()):
		var f: Array = P._fabriquer(str(SORTES[i]), Color(0, 0, 0, 0))
		var n: Node3D = f[0]
		root.add_child(n)
		n.position = Vector3(-2.2 + (i % 6) * 0.88, 0.0, -0.35 + (i / 6) * 0.7)
		n.rotation.y = 0.5
		noeuds.append([n, f[1], f[2]])
	for k2 in range(6):
		await process_frame
	cam.position = Vector3(0, 1.9, 3.6)
	cam.look_at(Vector3(0, 0.1, 0.0), Vector3.UP)
	for k3 in range(4):
		await process_frame
	root.get_texture().get_image().save_png(out + "/00_tous.png")
	for i2 in range(noeuds.size()):
		var n2: Node3D = noeuds[i2][0]
		var h: float = float(noeuds[i2][2])
		var r: float = maxf(float(noeuds[i2][1]), h)
		cam.position = n2.position + Vector3(0.35, 0.3 + h * 0.6, 0.9).normalized() * (0.45 + r * 3.2)
		cam.look_at(n2.position + Vector3(0, h * 0.5, 0), Vector3.UP)
		for k4 in range(3):
			await process_frame
		root.get_texture().get_image().save_png(out + "/%02d_%s.png" % [i2 + 1, str(SORTES[i2])])
	print("RENDU ", noeuds.size(), " objets")
	# le héros, un objet dans la main droite (comme dans le jeu : prises_v247._accrocher)
	var hero: Node3D = (load("res://assets/models/characters/hero.glb") as PackedScene).instantiate()
	root.add_child(hero)
	hero.position = Vector3(0, 0, -3.0)
	var sk: Skeleton3D = hero.find_children("*", "Skeleton3D", true, false)[0]
	var fh := FakeHero.new()
	fh.skel = sk
	var fm := FakeMain.new()
	fm.hero_v28 = fh
	root.add_child(fm)
	P.main = fm
	var num: int = 20
	for sorte in ["chope", "pomme", "pot_fleurs", "seau", "livre", "ballon", "bouteille", "buche"]:
		var f2: Array = P._fabriquer(str(sorte), Color(0, 0, 0, 0))
		var n3: Node3D = f2[0]
		P.add_child(n3)
		var o: Dictionary = {"sorte": sorte, "noeud": n3, "r": f2[1], "h": f2[2]}
		P.tenu = o
		P._accrocher(o, false)
		for k5 in range(8):
			await process_frame
		var main_pos: Vector3 = n3.global_position
		cam.position = main_pos + Vector3(0.5, 0.25, 1.3)
		cam.look_at(main_pos + Vector3(-0.1, 0.05, 0), Vector3.UP)
		for k6 in range(3):
			await process_frame
		root.get_texture().get_image().save_png(out + "/%02d_main_%s.png" % [num, str(sorte)])
		num += 1
		P._decrocher(o)
		P.tenu = {}
		n3.queue_free()
		await process_frame
	quit()


class FakeHero:
	extends Node
	var skel: Skeleton3D
	var facing: Vector3 = Vector3.FORWARD
	var body: Node = null


class FakeMain:
	extends Node3D
	var hero_v28: Node
	var xr_active: bool = false
