extends Node3D
## V222 : le ciel d'Ysmara — son environnement (copié sur celui de notre monde : les mêmes réglages de
## qualité et de fluidité, au PC comme dans le casque), ses deux soleils, sa lune à anneaux, ses nuits
## étoilées, et l'espace pendant le voyage (« espace » : 0 sous le ciel d'Ysmara, 1 dans l'espace).
##
## Une journée d'Ysmara suit l'horloge du jeu (temps_v56) : midi à midi. Vespa, le grand soleil orange,
## porte les ombres ; Ilo, le petit soleil blanc, le suit à deux heures, plus bas, et éclaire sans ombre.

var env: Environment
var sky_mat: ShaderMaterial
var vespa: DirectionalLight3D
var ilo: DirectionalLight3D
var espace: float = 0.0
var jour: float = 1.0
var heure: float = 10.0
var _clock: float = 0.0
const DIR_LUNE := Vector3(-0.35, 0.45, -0.82)


## « modele_env » et « modele_soleil » : ceux de notre monde (on reprend leurs réglages de qualité).
func construire(modele_env: Environment, modele_soleil: DirectionalLight3D, bruit: Texture2D) -> void:
	sky_mat = ShaderMaterial.new()
	sky_mat.shader = load("res://shaders/planete_v222/ciel.gdshader")
	sky_mat.set_shader_parameter("bruit", bruit)
	sky_mat.set_shader_parameter("dir_lune", DIR_LUNE.normalized())
	var sky := Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env = modele_env.duplicate() if modele_env != null else Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.85
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_density = 0.00022
	env.fog_light_color = Color(0.55, 0.42, 0.72)
	env.fog_light_energy = 1.0
	env.fog_sky_affect = 0.25
	env.fog_aerial_perspective = 0.4
	env.volumetric_fog_enabled = false
	vespa = DirectionalLight3D.new()
	vespa.name = "Vespa_ysmara"
	if modele_soleil != null:
		vespa.shadow_enabled = modele_soleil.shadow_enabled
		vespa.directional_shadow_mode = modele_soleil.directional_shadow_mode
		vespa.directional_shadow_max_distance = modele_soleil.directional_shadow_max_distance
		vespa.shadow_blur = modele_soleil.shadow_blur
		vespa.shadow_bias = modele_soleil.shadow_bias
		vespa.shadow_normal_bias = modele_soleil.shadow_normal_bias
		vespa.directional_shadow_split_1 = modele_soleil.directional_shadow_split_1
		vespa.directional_shadow_split_2 = modele_soleil.directional_shadow_split_2
		vespa.directional_shadow_split_3 = modele_soleil.directional_shadow_split_3
	else:
		vespa.shadow_enabled = true
	vespa.light_color = Color(1.0, 0.78, 0.58)
	add_child(vespa)
	ilo = DirectionalLight3D.new()
	ilo.name = "Ilo_ysmara"
	ilo.shadow_enabled = false
	ilo.light_color = Color(0.75, 0.85, 1.0)
	ilo.light_specular = 0.4
	add_child(ilo)
	regler(heure)


static func _direction(h: float, decalage: float, hauteur_max: float, azimut: float) -> Vector3:
	var a: float = (h - 6.0 - decalage) / 24.0 * TAU        # 6 h : il se lève ; 18 h : il se couche
	var el: float = sin(a) * hauteur_max
	var az: float = azimut + a
	return Vector3(cos(az) * cos(el), sin(el), sin(az) * cos(el)).normalized()


## L'heure du jeu (0 à 24) : les soleils, le jour, la nuit.
func regler(h: float) -> void:
	heure = h
	var d1: Vector3 = _direction(h, 0.0, 1.15, 0.4)
	var d2: Vector3 = _direction(h, 2.0, 0.75, 1.6)
	jour = clampf(smoothstep(-0.12, 0.25, d1.y) + smoothstep(-0.1, 0.3, d2.y) * 0.35, 0.0, 1.0)
	var j: float = jour * (1.0 - espace)
	vespa.look_at_from_position(Vector3.ZERO, -d1, Vector3.UP if absf(d1.y) < 0.99 else Vector3.FORWARD)
	ilo.look_at_from_position(Vector3.ZERO, -d2, Vector3.UP if absf(d2.y) < 0.99 else Vector3.FORWARD)
	vespa.light_energy = maxf(0.0, smoothstep(-0.05, 0.2, d1.y)) * 1.0 + espace * 1.0
	ilo.light_energy = maxf(0.0, smoothstep(-0.05, 0.2, d2.y)) * 0.26
	vespa.visible = vespa.light_energy > 0.01
	ilo.visible = ilo.light_energy > 0.01
	sky_mat.set_shader_parameter("dir_soleil", d1)
	sky_mat.set_shader_parameter("dir_soleil2", d2)
	sky_mat.set_shader_parameter("jour", jour)
	sky_mat.set_shader_parameter("espace", espace)
	# la nuit d'Ysmara n'est pas noire : la lune, les étoiles, les plantes qui luisent
	env.ambient_light_energy = lerpf(0.45, 0.74, j)        # V225 : le jour d'Ysmara était trop clair, les couleurs fades
	env.fog_light_color = Color(0.55, 0.42, 0.72).lerp(Color(0.08, 0.06, 0.16), 1.0 - jour)
	env.fog_density = lerpf(0.00022, 0.0, espace)


func avancer(delta: float) -> void:
	_clock += delta
	sky_mat.set_shader_parameter("temps", _clock)
