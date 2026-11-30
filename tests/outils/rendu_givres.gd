extends SceneTree
## V224 : des images d'atelier des Givrés (le peuple du héros) : une rangée de personnages, puis des gros
## plans de leurs visages. Sans le reste du jeu. Les fiches viennent de pnj/givres_habitants_v224.gd quand
## il existe, sinon d'une liste d'essai.

const Corps = preload("res://scripts/givres_v224/corps.gd")
const FICHES := "res://scripts/pnj/givres_habitants_v224.gd"

var n: int = 0
var monde: Node3D
var cam: Camera3D
var out: String = ""
var looks: Array = []
var mats: Array = []
var vues: Array = []
var pas: float = 0.95


func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	monde = Node3D.new()
	root.add_child(monde)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.62, 0.74, 0.86)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.8, 0.88, 1.0)
	e.ambient_light_energy = 0.6
	env.environment = e
	monde.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, 28, 0)
	monde.add_child(sun)
	var sol := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(40, 40)
	sol.mesh = pm
	var ms := StandardMaterial3D.new()
	ms.albedo_color = Color(0.9, 0.94, 0.98)
	sol.material_override = ms
	monde.add_child(sol)
	if ResourceLoader.exists(FICHES):
		for p in load(FICHES).all_profiles():
			var l: Dictionary = (p.get("givre", {}) as Dictionary).duplicate()
			l["nom"] = str(p.get("nom", ""))
			looks.append(l)
	if looks.is_empty():
		looks = [
			{"nom": "héros"},
			{"peau": "citron", "tenue": [0.55, 0.08, 0.1], "crete": [0.9, 0.15, 0.2], "yeux": "ovales", "echarpe": [0.2, 0.5, 0.9]},
			{"peau": "or", "coiffe": "bonnet", "coiffe_couleur": [0.15, 0.45, 0.8], "yeux": "rieurs", "joues": 1.0, "tenue": [0.1, 0.2, 0.45]},
			{"peau": "ambre", "coiffe": "chapka", "coiffe_couleur": [0.45, 0.25, 0.12], "yeux": "ronds", "sourcils": 0.6, "echarpe": [0.9, 0.9, 0.9]},
			{"peau": "paille", "coiffe": "pics", "crete": [0.2, 0.85, 0.4], "yeux": "malins", "tenue": [0.3, 0.1, 0.4]},
			{"peau": "soleil", "coiffe": "banane", "crete": [0.12, 0.1, 0.3], "yeux": "clin", "lunettes": false, "humeur": 1.0},
			{"peau": "miel", "coiffe": "couettes", "crete": [0.95, 0.35, 0.7], "coiffe_couleur": [0.2, 0.8, 0.9], "yeux": "ronds", "joues": 1.0, "tenue": [0.5, 0.1, 0.35]},
			{"peau": "citron", "coiffe": "bonnet_crete", "coiffe_couleur": [0.8, 0.2, 0.15], "crete": [0.2, 0.5, 1.0], "yeux": "endormis", "humeur": 0.2},
			{"peau": "or", "coiffe": "cache_oreilles", "coiffe_couleur": [0.95, 0.4, 0.6], "crete": [0.95, 0.9, 0.9], "lunettes": true, "tenue": [0.85, 0.85, 0.9]},
			{"peau": "soleil", "coiffe": "capuche", "coiffe_couleur": [0.2, 0.55, 0.35], "yeux": "ovales", "humeur": -0.6, "sourcils": -0.8},
		]
	var packed: PackedScene = load("res://assets/models/characters/hero.glb")
	for i in range(looks.size()):
		var h: Node3D = packed.instantiate()
		monde.add_child(h)
		h.position = Vector3((i - (looks.size() - 1) * 0.5) * pas, 0, 0)
		var look: Dictionary = looks[i]
		look["phase"] = float(i) * 0.37
		if i > 0 or look.size() > 2:
			mats.append(Corps.habiller(h, look))
			var sk: Array = h.find_children("*", "Skeleton3D", true, false)
			if not sk.is_empty():
				Corps.coiffer(sk[0], look)
		var ap: AnimationPlayer = h.find_child("AnimationPlayer", true, false)
		if ap != null and i % 3 == 2 and ap.has_animation("Talk_with_Right_Hand_Open"):
			ap.play("Talk_with_Right_Hand_Open")
			ap.seek(0.6 + i * 0.2, true)
	cam = Camera3D.new()
	cam.fov = 34
	monde.add_child(cam)
	cam.current = true
	var demi: float = (looks.size() - 1) * 0.5 * pas
	vues.append([Vector3(0, 1.25, 4.2 + demi * 1.9), Vector3(0, 0.9, 0), "rang"])
	vues.append([Vector3(demi + 2.5, 1.5, 3.2), Vector3(0, 0.95, 0), "biais"])
	vues.append([Vector3(0, 1.4, -(4.2 + demi * 1.9)), Vector3(0, 0.9, 0), "dos"])
	for i in range(looks.size()):
		var x: float = (i - (looks.size() - 1) * 0.5) * pas
		vues.append([Vector3(x + 0.25, 1.42, 1.15), Vector3(x, 1.36, 0), "visage_%02d" % i])
	print("RENDU givres : %d personnages" % looks.size())


func _process(_d: float) -> bool:
	n += 1
	var k: int = n / 6
	if k >= vues.size():
		return true
	if n % 6 == 1:
		cam.position = vues[k][0]
		cam.look_at(vues[k][1])
		for m in mats:
			(m as ShaderMaterial).set_shader_parameter("parle", 1.0 if (k % 4 == 3) else 0.0)
	if n % 6 == 5:
		root.get_texture().get_image().save_png(out + "/%02d_%s.png" % [k, str(vues[k][2])])
	return false
