extends Node3D
## V226 : la vie dans l'air d'Ysmara, autour du joueur. Quatre nuages de particules (un dessin chacun), dont
## chacun n'émet que dans sa région (sa force suit la part de la région là où est le joueur) :
##  - les spores de la jungle : elles montent lentement, turquoise et violettes, plus vives la nuit ;
##  - le sable du désert : le vent le chasse au ras du sol ;
##  - les flocons de la banquise ;
##  - les lucioles de cristal des récifs et du cratère : la nuit seulement.
## Rien de physique : c'est la carte graphique qui les anime.

var sol: Node3D
var nuages: Dictionary = {}         # nom -> [GPUParticles3D, région(s), la nuit seulement ?]
var forces: Dictionary = {}         # nom -> 0..1 (pour les essais)
var _nuit: float = 0.0
var _t: float = 0.0


func _init() -> void:
	name = "Airs_ysmara"


func _nuage(nom: String, nombre: int, vie: float, boite: Vector3, haut: float, couleur: Color, taille: float, direction: Vector3, vitesse: Vector2, pesanteur: Vector3, lueur: float) -> GPUParticles3D:
	var g := GPUParticles3D.new()
	g.name = nom
	g.amount = nombre
	g.lifetime = vie
	g.preprocess = vie
	g.local_coords = false
	g.position.y = haut
	g.visibility_aabb = AABB(-boite * 1.6 - Vector3(0, 10, 0), boite * 3.2 + Vector3(0, 20, 0))
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = boite
	pm.direction = direction
	pm.spread = 35.0
	pm.initial_velocity_min = vitesse.x
	pm.initial_velocity_max = vitesse.y
	pm.gravity = pesanteur
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.6
	pm.turbulence_noise_scale = 3.0
	pm.turbulence_influence_min = 0.05
	pm.turbulence_influence_max = 0.2
	pm.scale_min = 0.5
	pm.scale_max = 1.4
	var rampe := Gradient.new()
	rampe.set_color(0, Color(1, 1, 1, 0.0))
	rampe.add_point(0.2, Color(1, 1, 1, 1.0))
	rampe.add_point(0.8, Color(1, 1, 1, 1.0))
	rampe.set_color(rampe.get_point_count() - 1, Color(1, 1, 1, 0.0))
	var rt := GradientTexture1D.new()
	rt.gradient = rampe
	pm.color_ramp = rt
	g.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(taille, taille)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if lueur > 0.0 else BaseMaterial3D.BLEND_MODE_MIX
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.vertex_color_use_as_albedo = true
	m.albedo_color = couleur
	# (un point rond et doux)
	var gr := Gradient.new()
	gr.set_color(0, Color(1, 1, 1, 1))
	gr.set_color(1, Color(1, 1, 1, 0))
	var gt := GradientTexture2D.new()
	gt.gradient = gr
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(0.5, 0.0)
	gt.width = 32
	gt.height = 32
	m.albedo_texture = gt
	q.material = m
	g.draw_pass_1 = q
	g.emitting = false
	add_child(g)
	return g


func construire(s: Node3D) -> void:
	if not nuages.is_empty() or s == null:
		return
	sol = s
	nuages["Spores"] = [_nuage("Spores", 260, 9.0, Vector3(34, 5, 34), 4.0, Color(0.35, 1.0, 0.9, 0.55), 0.09, Vector3(0.2, 1, 0), Vector2(0.15, 0.5), Vector3(0, 0.04, 0), 1.0), ["jungle"], false]
	nuages["Sable"] = [_nuage("Sable", 220, 3.2, Vector3(38, 0.7, 38), 0.8, Color(1.0, 0.62, 0.4, 0.3), 0.16, Vector3(1, 0.06, 0.35), Vector2(5.0, 9.0), Vector3(0, -0.3, 0), 0.0), ["desert"], false]
	nuages["Flocons"] = [_nuage("Flocons", 320, 7.0, Vector3(34, 7, 34), 7.0, Color(1.0, 1.0, 1.0, 0.8), 0.07, Vector3(0.35, -1, 0.1), Vector2(0.8, 1.6), Vector3(0, -0.25, 0), 0.0), ["glace"], false]
	nuages["Lucioles"] = [_nuage("Lucioles", 110, 8.0, Vector3(34, 3.5, 34), 2.6, Color(0.4, 0.9, 1.0, 0.9), 0.12, Vector3(0, 1, 0), Vector2(0.1, 0.45), Vector3(0, 0, 0), 1.0), ["recifs", "centre"], true]


## Les nuages suivent le joueur ; chacun émet selon la région où l'on est.
func suivre(p: Vector3, delta: float) -> void:
	if nuages.is_empty():
		return
	global_position = p
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.5
	var r: Dictionary = sol.region(p.x, p.z)
	for nom in nuages:
		var e: Array = nuages[nom]
		var f: float = 0.0
		for reg in e[1]:
			f += float(r.get(str(reg), 0.0))
		if bool(e[2]):
			f *= _nuit
		f = clampf(f, 0.0, 1.0)
		forces[nom] = f
		var g: GPUParticles3D = e[0]
		g.emitting = f > 0.12
		g.amount_ratio = clampf(f, 0.15, 1.0)


func regler_nuit(n: float) -> void:
	_nuit = n
	if nuages.has("Spores"):
		var q: QuadMesh = (nuages["Spores"][0] as GPUParticles3D).draw_pass_1
		(q.material as StandardMaterial3D).albedo_color.a = lerpf(0.3, 0.9, n)
