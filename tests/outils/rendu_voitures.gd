extends SceneTree
## V251 : les voitures flottantes de Néopolis, seules, au studio (sans charger le monde) : une rangée de
## modèles sur un asphalte, de trois quarts avant, de trois quarts arrière, de profil, puis la nuit.
## (lancé par tests/outils/rendu_voitures.sh DOSSIER)

const V = preload("res://scripts/neo/voitures_v251.gd")

var out: String = ""
var cam: Camera3D
var soleil: DirectionalLight3D
var env: Environment
var n_img: int = 0


func _photo(nom: String) -> void:
	for k in range(6):
		await process_frame
	var img: Image = root.get_viewport().get_texture().get_image()
	n_img += 1
	img.save_png("%s/%02d_%s.png" % [out, n_img, nom])
	print("RENDU ", nom)


func _vue(from: Vector3, to: Vector3) -> void:
	cam.global_position = from
	cam.look_at(to, Vector3.UP)


func _initialize() -> void:
	out = str(OS.get_cmdline_user_args()[0])
	var we := WorldEnvironment.new()
	env = Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	we.environment = env
	root.add_child(we)
	soleil = DirectionalLight3D.new()
	soleil.rotation_degrees = Vector3(-38, 35, 0)
	soleil.shadow_enabled = true
	root.add_child(soleil)
	var sol := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(80, 40)
	sol.mesh = pm
	var sm2 := StandardMaterial3D.new()
	sm2.albedo_color = Color(0.2, 0.2, 0.22)
	sm2.roughness = 0.7
	sol.material_override = sm2
	root.add_child(sol)
	cam = Camera3D.new()
	cam.fov = 50.0
	root.add_child(cam)
	cam.current = true
	var noms: Array = ["citadine", "berline", "sportive", "utilitaire", "taxi", "neoauto"]
	var teintes: Array = [Color(0.55, 0.06, 0.08), Color(0.05, 0.05, 0.06), Color(0.93, 0.93, 0.95), Color(0.62, 0.64, 0.67), V.JAUNE_TAXI, Color.WHITE]
	for i in range(noms.size()):
		var mi: MeshInstance3D = V.noeud(str(noms[i]))
		# (au studio : une couleur par voiture, comme la circulation la donne à chacune)
		var m: StandardMaterial3D = (V.materiaux()["carrosserie"] as StandardMaterial3D).duplicate()
		m.albedo_color = teintes[i]
		mi.set_surface_override_material(0, m)
		root.add_child(mi)
		mi.position = Vector3(-12.5 + i * 5.0, 0.0, 0.0)
	# (comme la circulation : un MultiMesh, une couleur et un frein par voiture)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = V.maillage("berline")
	mm.instance_count = 6
	mm.visible_instance_count = 0
	var mats: Dictionary = V.materiaux()
	for i3 in range(V.SURF.size()):
		mm.mesh.surface_set_material(i3, mats[V.SURF[i3]])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	root.add_child(mmi)
	for i4 in range(3):
		mm.set_instance_transform(i4, Transform3D(Basis(Vector3.UP, 0.4 * i4), Vector3(-10.0 + i4 * 6.0, 0.0, 8.0)))
		mm.set_instance_color(i4, [Color(0.1, 0.3, 0.8), Color(0.9, 0.2, 0.1), Color(0.2, 0.7, 0.3)][i4])
		mm.set_instance_custom_data(i4, Color(float(i4) * 0.5, 0, 0, 0))
	mm.visible_instance_count = 3
	await process_frame
	_vue(Vector3(-4.0, 6.0, 20.0), Vector3(-4.0, 0.6, 6.0))
	await _photo("multimesh")
	_vue(Vector3(-16.0, 3.2, -9.0), Vector3(-6.0, 0.6, 0.0))
	await _photo("avant_gauche")
	_vue(Vector3(16.0, 3.0, 9.0), Vector3(6.0, 0.6, 0.0))
	await _photo("arriere_droite")
	_vue(Vector3(0.0, 1.6, -16.0), Vector3(0.0, 0.8, 0.0))
	await _photo("profil")
	for i2 in range(noms.size()):
		_vue(Vector3(-12.5 + i2 * 5.0 - 3.6, 1.7, -4.4), Vector3(-12.5 + i2 * 5.0, 0.75, 0.0))
		await _photo("pres_" + str(noms[i2]))
	# la nuit
	soleil.light_energy = 0.05
	env.background_energy_multiplier = 0.05
	env.ambient_light_energy = 0.15
	V.nuit(1.0)
	_vue(Vector3(-16.0, 3.2, -9.0), Vector3(-6.0, 0.6, 0.0))
	await _photo("nuit_avant")
	_vue(Vector3(16.0, 3.0, 9.0), Vector3(6.0, 0.6, 0.0))
	await _photo("nuit_arriere")
	quit()
