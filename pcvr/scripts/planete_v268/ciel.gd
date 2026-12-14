extends Node3D
## V268 : le ciel de Maréa — son environnement (copié sur celui de notre monde : les mêmes réglages de qualité
## et de fluidité, au PC comme dans le casque), son soleil, ses deux lunes (Flux et Reflux), ses nuages, ses
## nuits, la brume de mer qui efface le lointain, et l'espace pendant le voyage (« espace » : 0 sous le ciel
## de Maréa, 1 dans l'espace). Une journée de Maréa suit l'horloge du jeu (temps_v56).

var env: Environment
var sky_mat: ShaderMaterial
var soleil: DirectionalLight3D
var lune: DirectionalLight3D           # la lumière de Flux, la nuit (sans ombre)
var espace: float = 0.0
var altitude: float = 0.0              # la hauteur de l'œil : de haut (le vaisseau qui arrive), la brume se lève
var jour: float = 1.0
var heure: float = 10.0
var _clock: float = 0.0
const DIR_FLUX := Vector3(0.5, 0.42, -0.75)
const DIR_REFLUX := Vector3(-0.6, 0.3, 0.4)
const BRUME := Color(0.6, 0.78, 0.86)
const BRUME_DENSE: float = 0.0008


## « modele_env » et « modele_soleil » : ceux de notre monde (on reprend leurs réglages de qualité).
func construire(modele_env: Environment, modele_soleil: DirectionalLight3D) -> void:
	sky_mat = ShaderMaterial.new()
	sky_mat.shader = load("res://shaders/planete_v268/ciel.gdshader")
	var bruit := NoiseTexture2D.new()
	bruit.width = 256
	bruit.height = 256
	bruit.seamless = true
	var fn := FastNoiseLite.new()
	fn.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	fn.frequency = 0.012
	fn.fractal_octaves = 4
	fn.seed = 268
	bruit.noise = fn
	sky_mat.set_shader_parameter("bruit", bruit)
	sky_mat.set_shader_parameter("dir_flux", DIR_FLUX.normalized())
	sky_mat.set_shader_parameter("dir_reflux", DIR_REFLUX.normalized())
	var sky := Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env = modele_env.duplicate() if modele_env != null else Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.8
	env.ambient_light_color = Color(0.4, 0.52, 0.8)
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_density = BRUME_DENSE
	env.fog_light_color = BRUME
	env.fog_light_energy = 1.0
	env.fog_sky_affect = 0.0
	env.fog_aerial_perspective = 0.6
	env.volumetric_fog_enabled = false
	soleil = DirectionalLight3D.new()
	soleil.name = "Soleil_marea"
	if modele_soleil != null:
		soleil.shadow_enabled = modele_soleil.shadow_enabled
		soleil.directional_shadow_mode = modele_soleil.directional_shadow_mode
		soleil.directional_shadow_max_distance = modele_soleil.directional_shadow_max_distance
		soleil.shadow_blur = modele_soleil.shadow_blur
		soleil.shadow_bias = modele_soleil.shadow_bias
		soleil.shadow_normal_bias = modele_soleil.shadow_normal_bias
		soleil.directional_shadow_split_1 = modele_soleil.directional_shadow_split_1
		soleil.directional_shadow_split_2 = modele_soleil.directional_shadow_split_2
		soleil.directional_shadow_split_3 = modele_soleil.directional_shadow_split_3
	else:
		soleil.shadow_enabled = true
	soleil.light_color = Color(1.0, 0.95, 0.84)
	add_child(soleil)
	lune = DirectionalLight3D.new()
	lune.name = "Flux_marea"
	lune.shadow_enabled = false
	lune.light_color = Color(0.62, 0.76, 1.0)
	lune.light_specular = 0.5
	add_child(lune)
	lune.look_at_from_position(Vector3.ZERO, -DIR_FLUX.normalized(), Vector3.UP)
	regler(heure)


static func _direction(h: float, hauteur_max: float, azimut: float) -> Vector3:
	var a: float = (h - 6.0) / 24.0 * TAU               # 6 h : il se lève ; 18 h : il se couche
	var el: float = sin(a) * hauteur_max
	var az: float = azimut + a
	return Vector3(cos(az) * cos(el), sin(el), sin(az) * cos(el)).normalized()


## L'heure du jeu (0 à 24) : le soleil, le jour, la nuit.
func regler(h: float) -> void:
	heure = h
	var d1: Vector3 = _direction(h, 1.2, -0.5)
	jour = clampf(smoothstep(-0.12, 0.25, d1.y), 0.0, 1.0)
	var j: float = jour * (1.0 - espace)
	soleil.look_at_from_position(Vector3.ZERO, -d1, Vector3.UP if absf(d1.y) < 0.99 else Vector3.FORWARD)
	var couchant: float = clampf(1.0 - absf(d1.y) * 3.2, 0.0, 1.0)
	soleil.light_color = Color(1.0, 0.95, 0.84).lerp(Color(1.0, 0.62, 0.36), couchant)
	soleil.light_energy = maxf(0.0, smoothstep(-0.05, 0.2, d1.y)) * 1.15 + espace * 1.0
	soleil.visible = soleil.light_energy > 0.01
	lune.light_energy = (1.0 - jour) * 0.4 * (1.0 - espace)
	lune.visible = lune.light_energy > 0.01
	sky_mat.set_shader_parameter("dir_soleil", d1)
	sky_mat.set_shader_parameter("jour", jour)
	sky_mat.set_shader_parameter("espace", espace)
	# la nuit de Maréa n'est pas noire : les deux lunes, les étoiles, les fanaux des villages
	env.ambient_light_energy = lerpf(1.5, 0.8, j)
	env.fog_light_color = BRUME.lerp(Color(1.0, 0.7, 0.5), couchant * 0.6 * jour).lerp(Color(0.03, 0.05, 0.1), 1.0 - jour)
	env.fog_density = BRUME_DENSE * lerpf(1.0, 0.1, smoothstep(40.0, 900.0, altitude)) * (1.0 - espace)


func avancer(delta: float) -> void:
	_clock += delta
	sky_mat.set_shader_parameter("temps", _clock)
