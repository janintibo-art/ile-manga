extends SceneTree
## V272 : les visages des habitants en gros plan (lancé par tests/outils/rendu_visages.sh) : cheveux et barbes,
## de face, de trois quarts et de profil, sur un fond de ciel, pour juger les mèches de près.
##     args : DOSSIER  ids
##     ids : « hilaire,crochet » : les corps (assets/models/pnj64/<id>.bin) ; « f81_montjoie_2 » marche aussi
##     RENDU_POILS=avant : les cheveux et les barbes comme avant la V272 (corps_v64.poils_v272 = false)
##     RENDU_LOIN=1 : en buste (comme les portraits du catalogue), pas en gros plan

const Figurant = preload("res://scripts/pnj/figurant_v81.gd")
const Corps64 = preload("res://scripts/pnj/corps_v64.gd")


class FakeMain:
	extends Node3D
	var xr_active: bool = false
	var cam: Camera3D
	var npcs_v31: Array = []
	var pending_pnj_v31: Dictionary = {}
	var game_started: bool = true
	var temps_v56: Node
	var inventory_v28: Node = null
	var dialogue_v31: Node = null
	var donjon_v35: Node = null

	func _player_pos_v27() -> Vector3:
		return cam.global_position - Vector3.UP * 1.6 if cam != null else Vector3.ZERO

	func _height_at(_x: float, _z: float) -> float:
		return 0.0

	func _npc_ctx_v31() -> Dictionary:
		return {"now": 0.0, "objets": {}, "vr": false}

	func sfx(_n: String, _at: Variant = null, _db: float = 0.0) -> void:
		pass

	func jingle(_n: String) -> void:
		pass

	func _show_message_v28(t: String) -> void:
		print("MESSAGE ", t)

	func ask_v69(_a, _b, _c, _d, _e, _f) -> void:
		pass

	func _close_dialogue_v31() -> void:
		pass


class FakeTemps:
	extends Node
	var hour: float = 15.0
	var day_count: int = 3
	var lamps_on: bool = false

	func register_glow(_m: Variant, _a: Variant = null, _b: Variant = null) -> void:
		pass

	func register_lamp(_l: Variant, _e: Variant = null) -> void:
		pass


var out: String = ""
var cam: Camera3D
var vp: SubViewport


func _attendre(n: int) -> void:
	for k in range(n):
		await process_frame


func _photo(nom: String) -> void:
	await _attendre(2)
	var img: Image = vp.get_texture().get_image()
	img.save_png("%s/%s.png" % [out, nom])


func _initialize() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	out = str(a[0])
	var ids: Array = Array(a[1].split(",")) if a.size() > 1 else ["hilaire"]
	Corps64.poils_v272 = OS.get_environment("RENDU_POILS") != "avant"
	var loin: bool = OS.get_environment("RENDU_LOIN") == "1"
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.5, 0.64, 0.82)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.8, 0.85, 0.95)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	we.environment = env
	root.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 25, 0)
	sun.shadow_enabled = true
	root.add_child(sun)
	var fm := FakeMain.new()
	root.add_child(fm)
	var tp := FakeTemps.new()
	fm.add_child(tp)
	fm.temps_v56 = tp
	vp = SubViewport.new()
	vp.size = Vector2i(480, 480)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.msaa_3d = Viewport.MSAA_4X
	root.add_child(vp)
	cam = Camera3D.new()
	cam.fov = 30.0
	cam.near = 0.02
	cam.far = 200.0
	vp.add_child(cam)
	cam.current = true
	fm.cam = cam
	await _attendre(3)
	var gens: Array = []
	for k in ids.size():
		var id: String = str(ids[k])
		var p: Dictionary = {"id": id, "nom": id, "corps": id}
		var x0 := Vector3(k * 4.0, 0, 0)
		var f: Node = Figurant.spawn(fm, fm, p, x0, Vector3(0, 0, 1), "debout")
		f.follow = false
		if f.npc.has_method("body64_build"):
			f.npc.call("body64_build")
		gens.append([f, id, x0])
	await _attendre(40)
	for g in gens:
		g[0].npc.visible = false
	var vues: Array = [["face", 0.0], ["trois_quarts", -40.0], ["profil", -90.0]]
	for g in gens:
		var n: Node3D = g[0].npc
		n.visible = true
		var sk: Skeleton3D = n.get("skel")
		var tete: Vector3 = g[2] + Vector3(0, 1.6, 0)
		if sk != null and sk.find_bone("Head") >= 0:
			tete = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head")).origin
		var cible: Vector3 = tete + (Vector3(0, -0.12, 0) if loin else Vector3(0, 0.06, 0))
		var d: float = 1.5 if loin else 0.85
		for v in vues:
			var ang: float = deg_to_rad(float(v[1]))
			cam.global_position = cible + Vector3(sin(ang) * d, 0.08, cos(ang) * d)
			cam.look_at(cible, Vector3.UP)
			await _photo("%s__%s" % [g[1], v[0]])
		# le dessus de la tête (la raie, le crâne entre les mèches)
		cam.global_position = cible + Vector3(0.0, d * 0.95, d * 0.3)
		cam.look_at(cible, Vector3.UP)
		await _photo("%s__dessus" % g[1])
		n.visible = false
		print("RENDU ", g[1])
	quit()
