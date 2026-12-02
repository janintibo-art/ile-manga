extends SceneTree
## V238 : des images d'atelier du Premier Palier du Gouffre (planete_v222/palier1.gd), sans le reste du jeu :
## un faux « main », la lumière du Gouffre (celle de donjon_v35.update_inside). Deux lampes de la galerie
## allumées, la troisième éteinte. Argument : DOSSIER.
## Le rendu passe par OpenGL (xvfb) : c'est une approximation du jeu (Forward+ sur le PC).

const PALIER := "res://scripts/planete_v222/palier1.gd"


class FakeMain:
	extends Node3D
	var xr_active: bool = false
	var game_started: bool = false

	func sfx(_n: String, _at: Variant = null, _db: float = 0.0) -> void:
		pass


var out: String = ""
var cam: Camera3D


func _initialize() -> void:
	out = str(OS.get_cmdline_user_args()[0])
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0, 0, 0)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.46, 0.5, 0.66)
	e.ambient_light_energy = 0.85
	e.fog_enabled = true
	e.fog_light_color = Color(0.015, 0.02, 0.04)
	e.fog_density = 0.006
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_exposure = 1.3
	e.glow_enabled = true
	env.environment = e
	root.add_child(env)
	var fm := FakeMain.new()
	root.add_child(fm)
	cam = Camera3D.new()
	cam.fov = 75.0
	cam.far = 800.0
	root.add_child(cam)
	cam.current = true
	for k in range(3):
		await process_frame
	var pa: Node3D = load(PALIER).new()
	fm.add_child(pa)
	pa.setup(fm, null)
	pa.state["lampes"] = [true, true, false]
	pa.ensure_built()
	pa._hide_all(true)
	print("RENDU palier construit")
	for k2 in range(10):
		await process_frame
	await _vue(pa, "01_corniche", Vector3(8.6, 1.7, 2.0), Vector3(-1.0, 1.6, 30.0))
	await _vue(pa, "02_le_vide", Vector3(-5.0, 1.7, 12.0), Vector3(40.0, -2.0, 6.0))
	await _vue(pa, "03_campement", Vector3(2.0, 1.6, 10.0), Vector3(-4.5, 0.6, 19.0))
	await _vue(pa, "04_galerie", Vector3(0.0, 1.6, 36.5), Vector3(0.0, 1.5, 68.0))
	await _vue(pa, "05_echos", Vector3(0.0, 1.7, 77.0), Vector3(0.0, 4.2, 95.0))
	await _vue(pa, "06_pont", Vector3(0.0, 1.7, 97.5), Vector3(0.0, 0.2, 127.0))
	await _vue(pa, "07_sentinelle", Vector3(0.0, 2.0, 130.5), Vector3(0.0, 2.0, 158.0))
	await _vue(pa, "08_plaque", Vector3(0.0, 1.6, 163.6), Vector3(0.0, 2.0, 171.4))
	quit()


func _vue(pa: Node3D, nom: String, oeil: Vector3, cible: Vector3) -> void:
	cam.global_position = pa.W(oeil)
	cam.look_at(pa.W(cible), Vector3.UP)
	for k in range(4):
		await process_frame
	root.get_texture().get_image().save_png(out + "/" + nom + ".png")
	print("RENDU ", nom)
