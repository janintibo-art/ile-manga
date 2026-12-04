extends SceneTree
## V244 : des images d'atelier des épaules : des habitants de plusieurs îles, au repos, les bras levés (la
## danse de DJ Mistral), un poing en l'air, les bras à l'horizontale sur les côtés. De face et de trois
## quarts, au plus près de l'épaule. Rendu OpenGL (xvfb) : une approximation du jeu.
## Arguments : DOSSIER [liste "fichier:id,fichier:id"] [sans : sans le modificateur Epaules64, pour comparer]

const PNJ := "res://scripts/pnj/pnj_v31.gd"
const GENS := [["teufeurs_v57", "mistral"], ["teufeurs_v57", "zoe"], ["perchee_habitants_v146", "bartholome_pp"],
	["perchee_habitants_v146", "veuve_clou_pp"], ["eclats_habitants_v236", "maitre_silex"], ["montjoie_habitants_v71", "hugues"]]
const POSES := {
	"repos": {},
	"bras_leves": {"RightArm": Vector3(-172, 0, 6), "LeftArm": Vector3(-172, 0, -6), "RightForeArm": Vector3(-6, 0, 0), "LeftForeArm": Vector3(-6, 0, 0)},
	"poing": {"RightArm": Vector3(-155, 0, 10), "RightForeArm": Vector3(-30, 0, 0), "LeftArm": Vector3(-30, 0, -14), "LeftForeArm": Vector3(-95, 0, 0)},
	"devant": {"RightArm": Vector3(-90, 0, 4), "LeftArm": Vector3(-90, 0, -4)},
	"bras_haut_cote": {"RightArm": Vector3(-150, 0, 40), "LeftArm": Vector3(-150, 0, -40)},
}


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


var out: String = ""
var cam: Camera3D
var fm: FakeMain
var gens: Array = []


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	out = str(args[0])
	var liste: Array = GENS
	if args.size() > 1 and str(args[1]) != "":
		liste = []
		for e in str(args[1]).split(","):
			var p: PackedStringArray = e.split(":")
			liste.append([p[0], p[1]])
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.5, 0.52, 0.56)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.85, 0.85, 0.9)
	e.ambient_light_energy = 0.75
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 160, 0)
	sun.light_energy = 1.1
	root.add_child(sun)
	fm = FakeMain.new()
	root.add_child(fm)
	var tp := FakeTemps.new()
	fm.add_child(tp)
	fm.temps_v56 = tp
	cam = Camera3D.new()
	cam.fov = 40.0
	root.add_child(cam)
	cam.current = true
	fm.cam = cam
	for k in range(3):
		await process_frame
	var P = load(PNJ)
	var i: int = 0
	for g in liste:
		var data: Dictionary = {}
		for d in load("res://scripts/pnj/%s.gd" % str(g[0])).all_profiles():
			if str(d.get("id", "")) == str(g[1]):
				data = d
		if data.is_empty():
			print("RENDU absent ", g)
			continue
		data["agenda"] = []
		var pts: Dictionary = {"p": Vector3(i * 3.0, 0.0, 0.0)}
		var npc: Node3D = P.new()
		fm.add_child(npc)
		npc.setup(fm, data, pts, {"p": []}, "p")
		npc.body64_build()
		npc.set_process(false)
		npc.set_physics_process(false)
		if args.size() > 2 and str(args[2]) == "sans":
			var ep: Node = (npc.get("skel") as Skeleton3D).get_node_or_null("Epaules64")
			if ep != null:
				ep.get_parent().remove_child(ep)
				ep.free()
		gens.append(npc)
		i += 1
	for k2 in range(20):
		await process_frame
	print("RENDU %d personnages" % gens.size())
	for j in range(gens.size()):
		var g2: Node3D = gens[j]
		var sk: Skeleton3D = g2.get("skel")
		if sk == null:
			print("RENDU sans squelette ", j)
			continue
		var an: AnimationPlayer = g2.get("anim")
		if an != null:
			an.stop()
			an.active = false
		for nom in POSES:
			_poser(sk, POSES[nom])
			await process_frame
			var cou: Vector3 = sk.global_transform * sk.get_bone_global_pose(maxi(sk.find_bone("neck"), sk.find_bone("Neck"))).origin
			var avant: Vector3 = g2.global_transform.basis.z
			var cote: Vector3 = g2.global_transform.basis.x
			var nm: String = "%02d_%s_%s" % [j, str(g2.profile.get("id", "")), nom]
			await _vue(nm + "_face", cou + avant * 1.25 - Vector3.UP * 0.05, cou - Vector3.UP * 0.12)
			await _vue(nm + "_epaule", cou + avant * 0.55 - cote * 0.75 + Vector3.UP * 0.05, cou - cote * 0.2 - Vector3.UP * 0.1)
	quit()


func _poser(sk: Skeleton3D, pose: Dictionary) -> void:
	for b in sk.get_bone_count():
		sk.set_bone_pose_rotation(b, sk.get_bone_rest(b).basis.get_rotation_quaternion())
		sk.set_bone_pose_position(b, sk.get_bone_rest(b).origin)
	for nom in pose:
		var b2: int = sk.find_bone(str(nom))
		if b2 < 0:
			continue
		var rest: Quaternion = sk.get_bone_rest(b2).basis.orthonormalized().get_rotation_quaternion()
		var par: int = sk.get_bone_parent(b2)
		var gp := Quaternion.IDENTITY
		if par >= 0:
			gp = sk.get_bone_global_rest(par).basis.orthonormalized().get_rotation_quaternion()
		var r := Quaternion.from_euler((pose[nom] as Vector3) * (PI / 180.0))
		sk.set_bone_pose_rotation(b2, (gp.inverse() * r * gp * rest).normalized())


func _vue(nom: String, oeil: Vector3, cible: Vector3) -> void:
	cam.global_position = oeil
	cam.look_at(cible, Vector3.UP)
	for k in range(3):
		await process_frame
	root.get_texture().get_image().save_png(out + "/" + nom + ".png")
	print("RENDU ", nom)
