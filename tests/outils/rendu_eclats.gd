extends SceneTree
## V236 : des images d'atelier des Éclats de Vertige (le peuple des aventuriers d'Ysmara) : tous les
## habitants en rang, puis des gros plans. Sans le reste du jeu : un faux « main », une fausse ville.
## Arguments : DOSSIER [jour | nuit].
## Le rendu passe par OpenGL (xvfb) : c'est une approximation du jeu (Forward+ sur le PC).

const FICHES := "res://scripts/pnj/eclats_habitants_v236.gd"
const PNJ := "res://scripts/pnj/pnj_eclat_v236.gd"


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
	var fiches: Array = load(FICHES).all_profiles()
	var P = load(PNJ)
	var i: int = 0
	for data in fiches:
		var pts: Dictionary = {"place_0": Vector3((i % 5) * 1.1 - 2.2, 0.0, (i / 5) * 2.4)}
		data["agenda"] = []
		data["maison"] = ""
		var npc: Node3D = P.new()
		ville.add_child(npc)
		npc.setup(fm, data, pts, {"place_0": []}, "place_0")
		npc.setup_azur(ville, data)
		npc.body64_build()
		npc.rotation.y = PI
		gens.append(npc)
		i += 1
	print("RENDU %d Éclats" % gens.size())
	for k2 in range(40):
		await process_frame
	for r in range(3):
		await _vue("0%d_rang" % (r + 1), Vector3(0.0, 1.25, r * 2.4 - 2.15), Vector3(0.0, 0.98, r * 2.4))
	for j in range(mini(gens.size(), 15)):
		var g: Node3D = gens[j]
		var h: float = float(g.face_height())
		var p: Vector3 = g.global_position
		await _vue("1%02d_%s" % [j, str(g.profile.get("id", "x"))], p + Vector3(-0.2, h + 0.03, -0.42), p + Vector3(0, h - 0.01, 0))
	quit()


func _vue(nom: String, oeil: Vector3, cible: Vector3) -> void:
	cam.global_position = oeil
	cam.look_at(cible, Vector3.UP)
	for k in range(4):
		await process_frame
	root.get_texture().get_image().save_png(out + "/" + nom + ".png")
	print("RENDU ", nom)
