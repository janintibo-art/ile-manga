extends Node3D
## V222 : le Vaisseau des Lumens — la grande soucoupe qui relie notre monde à Ysmara. Une coque de nacre
## (13 m de large), un dôme de verre où l'on se tient debout (ou assis dans le casque), sur un plancher de
## verre : on voit le monde défiler sous ses pieds. Une couronne de feux, un anneau de lumière dessous. Pas
## de collision : le voyage porte le joueur.

const RAYON := 6.5
const SOL := 1.0                    # le plancher sous le dôme (par rapport au bas de la soucoupe)

var feux: Array = []
var lentille: MeshInstance3D
var lumiere: OmniLight3D
var _t: float = 0.0
var puissance: float = 0.3          # 0 éteint, 1 plein vol : les feux, la lentille


func _init() -> void:
	name = "Vaisseau_des_Lumens"


func _ready() -> void:
	_construire()


static func _nacre() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.86, 0.88, 0.95)
	m.metallic = 0.75
	m.roughness = 0.22
	m.rim_enabled = true
	m.rim = 0.6
	m.rim_tint = 0.7
	m.clearcoat_enabled = true
	m.clearcoat = 0.6
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


static func _lumineux(c: Color, force: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = force
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


## Un tour (lathe) : le profil [rayon, hauteur] tourne autour de l'axe vertical.
static func tour(profil: Array, n: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		for k in range(profil.size() - 1):
			var p0: Vector2 = profil[k]
			var p1: Vector2 = profil[k + 1]
			var q := [Vector3(cos(a0) * p0.x, p0.y, sin(a0) * p0.x), Vector3(cos(a1) * p0.x, p0.y, sin(a1) * p0.x),
				Vector3(cos(a0) * p1.x, p1.y, sin(a0) * p1.x), Vector3(cos(a1) * p1.x, p1.y, sin(a1) * p1.x)]
			for idx in [0, 2, 1, 1, 2, 3]:
				st.set_uv(Vector2(float(i) / n, float(k) / profil.size()))
				st.add_vertex(q[idx])
	st.generate_normals()
	return st.commit()


func _construire() -> void:
	var nacre: StandardMaterial3D = _nacre()
	# la coque : dessous bombé, un rebord fin, le dessus qui monte vers le dôme
	var coque := MeshInstance3D.new()
	coque.name = "Coque"
	# (le milieu est évidé : sous le plancher de verre, le vide et le monde)
	coque.mesh = tour([Vector2(2.1, 1.6), Vector2(2.1, 0.05), Vector2(3.6, 0.25), Vector2(5.6, 0.62), Vector2(6.5, 0.95),
		Vector2(6.35, 1.08), Vector2(5.2, 1.35), Vector2(3.6, 1.62), Vector2(2.75, 1.7), Vector2(2.7, 1.72), Vector2(2.1, 1.72)], 48)
	coque.material_override = nacre
	add_child(coque)
	# le plancher sous le dôme (un disque clair, des cercles de lumière)
	var plancher := MeshInstance3D.new()
	plancher.name = "Plancher"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 2.65
	cyl.bottom_radius = 2.65
	cyl.height = 0.06
	cyl.radial_segments = 40
	plancher.mesh = cyl
	var mp := StandardMaterial3D.new()
	mp.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mp.albedo_color = Color(0.75, 0.9, 1.0, 0.14)
	mp.roughness = 0.08
	mp.metallic = 0.1
	mp.cull_mode = BaseMaterial3D.CULL_DISABLED
	plancher.material_override = mp
	plancher.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plancher.position = Vector3(0, SOL + 0.72, 0)
	add_child(plancher)
	for r in [1.1, 2.2]:
		var anneau := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = r - 0.035
		tm.outer_radius = r + 0.035
		tm.rings = 48
		anneau.mesh = tm
		anneau.material_override = _lumineux(Color(0.35, 1.0, 0.95), 3.0)
		anneau.position = Vector3(0, SOL + 0.76, 0)
		anneau.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(anneau)
	# le pupitre (une colonne, un plateau de lumière) devant le pilote
	var pied := MeshInstance3D.new()
	var pc := CylinderMesh.new()
	pc.top_radius = 0.12
	pc.bottom_radius = 0.22
	pc.height = 1.0
	pied.mesh = pc
	pied.material_override = nacre
	pied.position = Vector3(0, SOL + 1.25, -1.6)
	add_child(pied)
	var plateau := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.1, 0.04, 0.5)
	plateau.mesh = bm
	plateau.material_override = _lumineux(Color(0.55, 0.85, 1.0), 2.0)
	plateau.position = Vector3(0, SOL + 1.78, -1.55)
	plateau.rotation.x = 0.45
	add_child(plateau)
	# le dôme de verre
	var dome := MeshInstance3D.new()
	dome.name = "Dome"
	var profil: Array = []
	for k in range(13):
		var a: float = PI * 0.5 * k / 12.0
		profil.append(Vector2(cos(a) * 2.72, 1.72 + sin(a) * 2.45))
	dome.mesh = tour(profil, 40)
	var verre := StandardMaterial3D.new()
	verre.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	verre.albedo_color = Color(0.7, 0.85, 1.0, 0.12)
	verre.roughness = 0.05
	verre.metallic = 0.2
	verre.rim_enabled = true
	verre.rim = 0.4
	verre.cull_mode = BaseMaterial3D.CULL_DISABLED
	dome.material_override = verre
	dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dome)
	# la couronne de feux, sur le rebord
	for i in range(24):
		var a2: float = TAU * i / 24.0
		var f := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.13
		sm.height = 0.26
		sm.radial_segments = 8
		sm.rings = 4
		f.mesh = sm
		f.material_override = _lumineux(Color(0.4, 1.0, 0.95) if i % 2 == 0 else Color(1.0, 0.55, 0.9), 3.0)
		f.position = Vector3(cos(a2) * 6.42, 1.0, sin(a2) * 6.42)
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(f)
		feux.append(f)
	# la lentille, dessous
	lentille = MeshInstance3D.new()
	var lm := TorusMesh.new()
	lm.inner_radius = 1.95
	lm.outer_radius = 2.25
	lm.rings = 48
	lentille.mesh = lm
	lentille.material_override = _lumineux(Color(0.4, 0.95, 1.0), 2.0)
	lentille.position = Vector3(0, -0.02, 0)
	lentille.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(lentille)
	# trois pieds
	for k in range(3):
		var a3: float = TAU * k / 3.0 + 0.5
		var p := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.1
		pm.bottom_radius = 0.28
		pm.height = 0.7
		p.mesh = pm
		p.material_override = nacre
		p.position = Vector3(cos(a3) * 3.6, -0.3, sin(a3) * 3.6)
		add_child(p)
	lumiere = OmniLight3D.new()
	lumiere.light_color = Color(0.6, 0.9, 1.0)
	lumiere.omni_range = 6.0
	lumiere.light_energy = 0.6
	lumiere.shadow_enabled = false
	lumiere.position = Vector3(0, SOL + 3.2, 0)
	add_child(lumiere)


## Les feux tournent et respirent ; « puissance » (0 à 1) les rend plus vifs.
func animer(delta: float) -> void:
	_t += delta
	for i in range(feux.size()):
		var f: MeshInstance3D = feux[i]
		var v: float = 0.5 + 0.5 * sin(_t * (2.0 + puissance * 6.0) - i * 0.52)
		(f.material_override as StandardMaterial3D).emission_energy_multiplier = 0.6 + v * (1.5 + puissance * 4.0)
	(lentille.material_override as StandardMaterial3D).emission_energy_multiplier = 0.8 + puissance * 5.0 + sin(_t * 9.0) * 0.3 * puissance


## Là où se tient le passager (monde) : debout au milieu du plancher, un peu en arrière du pupitre.
func place_passager() -> Vector3:
	return global_transform * Vector3(0, SOL + 0.76, 0.4)
