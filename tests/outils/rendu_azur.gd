extends SceneTree
## Des images d'atelier du vrai Port-Azur, la nuit (V283) : l'île, la ville, le phare et sa galerie, la vraie garde
## du phare (histoire/garde_phare_v283.gd), avec un faux « main » et un faux « temps_v56 ». Forward+, sur le Vulkan
## logiciel : une approximation (le ciel, la mer et la lune sont d'atelier). Lancé par rendu_azur.sh.

class FakeTemps:
	extends Node
	var hour: float = 22.0
	var w_night: float = 1.0
	var w_dusk: float = 0.0
	var lamps_on: bool = true
	var frozen: bool = true
	func outdoor() -> bool:
		return true
	func register_lamp(l: Light3D, e: float) -> void:
		l.light_energy = e
		l.visible = true
	func register_glow(m: Material, on: float, _off: float = 0.0) -> void:
		if m is StandardMaterial3D:
			(m as StandardMaterial3D).emission_energy_multiplier = on
		elif m is ShaderMaterial:
			(m as ShaderMaterial).set_shader_parameter("glow", on)

class FakeH:
	extends Node
	var meche: Node3D
	func _occupe() -> bool:
		return false

class FakeMain:
	extends Node3D
	var xr_active: bool = false
	var temps_v56: Node
	var mer_v55: Node = null
	var hero_v28: Node = null
	var maisons_v81: Node = null
	var boat_v29: Node = null
	var inventory_v28: Node = null
	var ile: Node3D
	var game_started: bool = true
	var joueur := Vector3.ZERO
	func _player_pos_v27() -> Vector3:
		return joueur
	func _height_at(x: float, z: float) -> float:
		return ile.height(x, z)
	func sfx(_n: String, _a: Variant = null, _d: float = 0.0) -> void:
		pass

var out: String = "/tmp/rendu_azur"
var fm: FakeMain
var H: FakeH
var port: Node3D
var garde: Node
var cam: Camera3D
var env: Environment
var f: int = 0
var scene: String = "tout"
var plan: Array = []
var _k: int = 0
var _attente: int = 0
var _t0: int = 0

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scene="):
			scene = a.substr(8)
		elif a.begins_with("--out="):
			out = a.substr(6)
	DirAccess.make_dir_recursive_absolute(out)
	_t0 = Time.get_ticks_msec()

func _process(d: float) -> bool:
	f += 1
	if f % 25 == 0:
		print("image ", f, " a ", Time.get_ticks_msec() - _t0, " ms")
	if f == 2:
		_monde()
		print("MONDE ", Time.get_ticks_msec() - _t0, " ms")
	elif f > 3:
		if garde != null:
			garde.image(d)
		_suite()
	return false

func _monde() -> void:
	fm = FakeMain.new()
	root.add_child(fm)
	var t := FakeTemps.new()
	fm.add_child(t)
	fm.temps_v56 = t
	var ile: Node3D = load("res://scripts/ile_azur_v56.gd").new()
	fm.add_child(ile)
	ile.build(true)
	fm.ile = ile
	port = load("res://scripts/port_azur_v56.gd").new()
	fm.add_child(port)
	port.build(fm, ile, true)
	var we := WorldEnvironment.new()
	env = Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.012, 0.022, 0.06)
	sm.sky_horizon_color = Color(0.06, 0.09, 0.17)
	sm.ground_bottom_color = Color(0.01, 0.015, 0.03)
	sm.ground_horizon_color = Color(0.05, 0.08, 0.15)
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.3, 0.36, 0.55)
	env.ambient_light_energy = 0.32
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.7
	we.environment = env
	fm.add_child(we)
	var lune := DirectionalLight3D.new()
	lune.rotation_degrees = Vector3(-38, 150, 0)
	lune.light_color = Color(0.62, 0.72, 1.0)
	lune.light_energy = 0.28
	fm.add_child(lune)
	var mer := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(1600, 1600)
	mer.mesh = pm
	var mm := StandardMaterial3D.new()
	mm.albedo_color = Color(0.02, 0.06, 0.1)
	mm.roughness = 0.12
	mm.metallic = 0.25
	mer.material_override = mm
	mer.position = Vector3(port.phare_pied.x, -0.42, port.phare_pied.z)
	fm.add_child(mer)
	cam = Camera3D.new()
	cam.fov = 70.0
	cam.far = 900.0
	fm.add_child(cam)
	cam.current = true
	H = FakeH.new()
	fm.add_child(H)
	var meche: Node3D = load("res://scripts/histoire/meche_v282.gd").new()
	fm.add_child(meche)
	meche.setup(fm)
	meche.bavarde = false
	H.meche = meche
	garde = load("res://scripts/histoire/garde_phare_v283.gd").new()
	fm.add_child(garde)
	garde.setup(fm, H, port)
	_preparer()

func _oeil(angle: float, vers: Vector3, r: float = 2.2, h: float = 1.62) -> void:
	fm.joueur = port.galerie(angle, r, 0.0)
	cam.global_position = port.galerie(angle, r, h)
	cam.look_at(vers)

func _preparer() -> void:
	match scene:
		"phare":
			plan = [["simule", 2], ["cam_loin", 0], ["photo", "p1_phare_de_loin"], ["cam_pied", 0], ["photo", "p2_pied_du_phare"], ["cam_galerie", 0], ["photo", "p3_galerie"], ["cam_ville", 0], ["photo", "p4_vue_sur_la_ville"], ["fin", 0]]
		"monocle":
			plan = [["simule", 2], ["voler", 0], ["monocle", 0], ["simule", 6], ["photo", "m1_monocle"], ["fin", 0]]
		"loin":
			plan = [["simule", 14], ["cam_loin", 0], ["photo", "p1_phare_de_loin"], ["fin", 0]]
		"grand":
			plan = [["simule", 2], ["voler", 0], ["commence", 0], ["grand", 0], ["plein", 0], ["cam_grand", 0], ["simule", 2], ["photo", "g2_grand_collecteur"], ["fin", 0]]
		"eclat":
			plan = [["simule", 2], ["voler", 0], ["commence", 0], ["grand", 0], ["plein", 0], ["eclat", 0], ["simule", 17], ["cam_eclat", 0], ["photo", "g3_eclat"], ["fin", 0]]
		"boire":
			plan = [["simule", 2], ["voler", 0], ["commence", 0], ["boivent", 0], ["cam_robot", 0], ["simule", 3], ["photo", "g1_ramasseurs"], ["fin", 0]]
		"garde":
			plan = [["simule", 2], ["voler", 0], ["commence", 0], ["boivent", 0], ["cam_robot", 0], ["simule", 3], ["photo", "g1_ramasseurs"],
				["grand", 0], ["plein", 0], ["cam_grand", 0], ["simule", 2], ["photo", "g2_grand_collecteur"], ["eclat", 0], ["simule", 17], ["cam_eclat", 0], ["photo", "g3_eclat"], ["fin", 0]]
	_k = 0

func _photo(nom: String) -> void:
	var img: Image = root.get_texture().get_image()
	img.save_png(out + "/" + nom + ".png")
	print("PHOTO ", nom, " ", Time.get_ticks_msec() - _t0, " ms")

func _suite() -> void:
	if _k >= plan.size():
		return
	var e: Array = plan[_k]
	match str(e[0]):
		"simule":
			RenderingServer.render_loop_enabled = false
			_attente += 1
			if _attente >= int(e[1]):
				_attente = 0
				_k += 1
		"photo":
			RenderingServer.render_loop_enabled = true
			_attente += 1
			if _attente >= 2:
				_photo(str(e[1]))
				_attente = 0
				_k += 1
		"commence":
			garde.commencer()
			_oeil(PI, port.galerie(PI, 20.0, 1.0))
			_k += 1
		"voler":
			for x in [-72.0, -56.0, -40.0, -24.0, -8.0, 8.0, 24.0, 40.0]:
				var q: Vector3 = port.T(x, 8.6, 3.5)
				for c in port.get_children():
					if c is OmniLight3D and (c as Node3D).position.distance_to(q) < 0.3:
						(c as OmniLight3D).visible = false
				garde.lampes.append([q, Callable()])
			_k += 1
		"boivent":
			RenderingServer.render_loop_enabled = false
			_attente += 1
			var nb: int = 0
			for r0 in garde.robots:
				if str(r0["etat"]) == "boit":
					nb += 1
			if nb >= 2 or _attente > 260:
				print("BOIVENT ", nb, " apres ", _attente, " images, etats ", garde.robots.map(func(z): return z["etat"]))
				_attente = 0
				_k += 1
		"grand":
			RenderingServer.render_loop_enabled = false
			for r1 in garde.robots:
				(r1["n"] as Node3D).queue_free()
			garde.robots.clear()
			fm.joueur = port.galerie(0.75, 2.2, 0.0)
			garde._appeler_grand()
			_k += 1
		"plein":
			RenderingServer.render_loop_enabled = false
			_attente += 1
			if garde.remplissage > 0.93 or _attente > 400:
				print("GRAND ", garde.grand_etat, " ", garde.remplissage, " apres ", _attente)
				_attente = 0
				_k += 1
		"cam_grand":
			_oeil(garde._grand_angle + 0.42, garde.grand.global_position + Vector3.DOWN * 0.5)
			_k += 1
		"eclat":
			RenderingServer.render_loop_enabled = false
			garde._eclater()
			_k += 1
		"cam_eclat":
			_oeil(0.5, port.T(-20.0, 4.0, 16.0))
			_k += 1
		"monocle":
			var me: Node3D = H.meche
			me.monocle(true)
			fm.joueur = port.galerie(0.3, 2.0, 0.0)
			me.poser(port.galerie(0.42, 2.86, 1.02))
			me.global_position = port.galerie(0.42, 2.86, 1.02)
			me.dire("Un monocle ! J'ai un MONOCLE ! … Oui… Je vois TOUT.", 60.0)
			cam.fov = 46.0
			cam.global_position = port.galerie(0.12, 1.75, 1.42)
			cam.look_at(me.global_position + Vector3.UP * 0.2)
			_k += 1
		"cam_loin":
			var c: Vector3 = port.phare_pied + port.phare_dir * 26.0 + Vector3.UP * 6.0
			cam.global_position = c + (port.phare_dir as Vector3).cross(Vector3.UP) * 14.0
			cam.look_at(port.phare_pied + Vector3.UP * 10.5)
			_k += 1
		"cam_pied":
			cam.global_position = port.phare_pied + port.phare_dir * 9.5 + (port.phare_dir as Vector3).cross(Vector3.UP) * 2.6 + Vector3.UP * 1.9
			cam.look_at(port.phare_pied + port.phare_dir * 2.0 + Vector3.UP * 2.6)
			_k += 1
		"cam_galerie":
			cam.global_position = port.galerie(0.9, 2.55, 1.65)
			cam.look_at(port.galerie(-0.75, 1.1, 0.75))
			_k += 1
		"cam_ville":
			_oeil(0.35, port.T(-60.0, 10.0, 2.0))
			_k += 1
		"cam_robot":
			var b: Vector3 = port.galerie(PI, 5.5, 1.6)
			for r in garde.robots:
				if str(r["etat"]) == "boit":
					b = (r["n"] as Node3D).global_position
			var rel: Vector3 = b - port.phare_pied
			rel.y = 0.0
			var a: float = (port.phare_dir as Vector3).signed_angle_to(rel.normalized(), Vector3.UP)
			_oeil(a + 0.5, b + Vector3.DOWN * 0.3)
			_k += 1
		"fin":
			quit()
