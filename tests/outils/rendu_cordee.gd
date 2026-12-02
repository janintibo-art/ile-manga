extends SceneTree
## V237 : des images d'atelier de la cordée : les sept Sondeurs de Vertige en compagnons (allie_eclat_v237),
## chacun avec son arme de cristal, en rang puis de plus près. Sans le reste du jeu : un faux « main », une
## fausse ville. Arguments : DOSSIER [jour | nuit].
## Le rendu passe par OpenGL (xvfb) : c'est une approximation du jeu (Forward+ sur le PC).

const FICHES := "res://scripts/pnj/eclats_habitants_v236.gd"
const ALLIE := "res://scripts/allie_eclat_v237.gd"
const RECRUES := ["onyx", "druse", "fulgurite", "jais", "grenat", "tuf", "geode"]


class FakeMain:
	extends Node3D
	var xr_active: bool = false
	var cam: Camera3D
	var npcs_v31: Array = []
	var pending_pnj_v31: Dictionary = {}
	var game_started: bool = false
	var temps_v56: Node

	func _player_pos_v27() -> Vector3:
		return cam.global_position if cam != null else Vector3.ZERO

	func _height_at(_x: float, _z: float) -> float:
		return 0.0

	func _npc_ctx_v31() -> Dictionary:
		return {"now": 0.0, "objets": {}, "vr": false}

	func sfx(_n: String, _at: Variant = null, _db: float = 0.0) -> void:
		pass

	func _show_message_v28(_t: String) -> void:
		pass


class FakeMgr:
	extends Node
	var island: Node

	func can_speak() -> bool:
		return true

	func note_spoke() -> void:
		pass


class FakeTemps:
	extends Node
	var hour: float = 10.0


class FausseVille:
	extends Node3D
	var heure: float = 10.0

	func spot(_n: String) -> Dictionary:
		return {}

	func spot_free(_n: String, _w: Node) -> bool:
		return true

	func claim_spot(_n: String, _w: Node) -> void:
		pass

	func release_spot(_n: String, _w: Node) -> void:
		pass

	func concert_on() -> bool:
		return false

	func hour() -> float:
		return heure

	func contains(_p: Vector3) -> bool:
		return true


var out: String = ""
var nuit: bool = false
var cam: Camera3D
var fm: FakeMain
var gens: Array = []


func _initialize() -> void:
	out = str(OS.get_cmdline_user_args()[0])
	nuit = OS.get_cmdline_user_args().size() > 1 and str(OS.get_cmdline_user_args()[1]) == "nuit"
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.05, 0.04, 0.1) if nuit else Color(0.42, 0.34, 0.6)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.3, 0.32, 0.5) if nuit else Color(0.8, 0.78, 0.95)
	e.ambient_light_energy = 0.35 if nuit else 0.7
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 155, 0)
	sun.light_color = Color(1.0, 0.92, 0.82)
	sun.light_energy = 0.12 if nuit else 1.1
	root.add_child(sun)
	var sol := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(60, 60)
	sol.mesh = pm
	var ms := StandardMaterial3D.new()
	ms.albedo_color = Color(0.12, 0.12, 0.16)
	sol.material_override = ms
	root.add_child(sol)
	fm = FakeMain.new()
	root.add_child(fm)
	var tp := FakeTemps.new()
	tp.hour = 23.0 if nuit else 10.0
	fm.add_child(tp)
	fm.temps_v56 = tp
	cam = Camera3D.new()
	cam.fov = 75.0
	root.add_child(cam)
	cam.current = true
	fm.cam = cam
	var ville := FausseVille.new()
	ville.heure = tp.hour
	fm.add_child(ville)
	for k in range(3):
		await process_frame
	var fiches: Dictionary = {}
	for f in load(FICHES).all_profiles():
		fiches[str(f["id"])] = f
	var mgr := FakeMgr.new()
	mgr.island = ville
	fm.add_child(mgr)
	var A = load(ALLIE)
	var i: int = 0
	for id in RECRUES:
		var data: Dictionary = fiches[id]
		data["agenda"] = []
		data["maison"] = ""
		var a: Node3D = A.new()
		fm.add_child(a)
		a.setup(fm, mgr, id, data, 0)
		a.global_position = Vector3(i * 1.25 - 3.75, 0.0, 0.0)
		a.rotation.y = PI
		gens.append(a)
		i += 1
	print("RENDU %d Sondeurs" % gens.size())
	for k2 in range(40):
		await process_frame
	await _vue("01_cordee", Vector3(0.0, 1.35, -5.2), Vector3(0.0, 1.0, 0.0))
	await _vue("02_gauche", Vector3(-2.4, 1.3, -2.6), Vector3(-2.4, 1.0, 0.0))
	await _vue("03_droite", Vector3(1.8, 1.3, -2.6), Vector3(1.8, 1.0, 0.0))
	for j in range(gens.size()):
		var g: Node3D = gens[j]
		var p: Vector3 = g.global_position
		await _vue("1%02d_%s" % [j, RECRUES[j]], p + Vector3(0.35, 1.15, -1.7), p + Vector3(0, 0.95, 0))
	# en garde (un coup d'épée figé) : la tenue des armes pendant un coup
	for g2 in gens:
		g2.call("_play", "v28/slash1", 0.0, 1.0)
	for k3 in range(9):
		await process_frame
	await _vue("04_coup", Vector3(0.0, 1.35, -5.2), Vector3(0.0, 1.0, 0.0))
	quit()


func _vue(nom: String, oeil: Vector3, cible: Vector3) -> void:
	cam.global_position = oeil
	cam.look_at(cible, Vector3.UP)
	for k in range(4):
		await process_frame
	root.get_texture().get_image().save_png(out + "/" + nom + ".png")
	print("RENDU ", nom)
