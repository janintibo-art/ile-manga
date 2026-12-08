extends SceneTree
## V257 (croquis) : trois allures possibles pour les Blobs, le peuple de l'île flottante d'Ysmara, qui
## gouverne le monde en secret. Pour que l'auteur choisisse (comme les Éclats : trois croquis).
##   A « les Gelées »      : mignons, gélatineux, translucides, un cœur qui luit, ils rebondissent ;
##   B « les Dignitaires » : brillants comme des bonbons, l'air entendu, chapeaux, perruques, fraises, hermine ;
##   C « les Anciens »     : nacrés, un seul grand œil qui voit tout, ils flottent, des anneaux tournent autour.
## Chacune : un habitant, un garde, un ministre, le souverain (le plus grand), au bord de leur île.
## Arguments : DOSSIER. Le rendu passe par OpenGL (xvfb) : une approximation du jeu.

var out: String = ""
var cam: Camera3D
var monde: Node3D
var _rng := RandomNumberGenerator.new()

# le profil d'une goutte (de bas en haut : hauteur relative, rayon relatif)
const PROFIL := [[0.0, 0.66], [0.04, 0.88], [0.12, 0.98], [0.26, 1.0], [0.42, 0.95], [0.58, 0.84], [0.72, 0.68], [0.84, 0.5], [0.93, 0.3], [0.98, 0.13], [1.0, 0.0]]


func _initialize() -> void:
	out = str(OS.get_cmdline_user_args()[0])
	DirAccess.make_dir_recursive_absolute(out)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	var ciel := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.36, 0.25, 0.62)
	sm.sky_horizon_color = Color(0.86, 0.66, 0.86)
	sm.ground_bottom_color = Color(0.5, 0.42, 0.7)
	sm.ground_horizon_color = Color(0.86, 0.66, 0.86)
	ciel.sky_material = sm
	e.background_mode = Environment.BG_SKY
	e.sky = ciel
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 0.42
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_exposure = 0.85
	env.environment = e
	root.add_child(env)
	var soleil := DirectionalLight3D.new()
	soleil.rotation_degrees = Vector3(-38, 32, 0)
	soleil.light_color = Color(1.0, 0.9, 0.8)
	soleil.light_energy = 1.0
	soleil.shadow_enabled = true
	root.add_child(soleil)
	var contre := DirectionalLight3D.new()
	contre.rotation_degrees = Vector3(-20, 200, 0)
	contre.light_color = Color(0.7, 0.75, 1.0)
	contre.light_energy = 0.3
	root.add_child(contre)
	cam = Camera3D.new()
	cam.fov = 42.0
	root.add_child(cam)
	_rng.seed = 257
	_tourner.call_deferred()


func _tourner() -> void:
	for sorte in ["A", "B", "C"]:
		if monde != null:
			monde.queue_free()
		monde = Node3D.new()
		root.add_child(monde)
		_ile()
		match sorte:
			"A":
				_gelees()
			"B":
				_dignitaires()
			"C":
				_anciens()
		cam.position = Vector3(0.2, 1.35, 6.3)
		cam.look_at(Vector3(0.2, 1.12, 0.0), Vector3.UP)
		for k in 6:
			await process_frame
		_photo("%s_rang" % sorte)
		cam.position = Vector3(-2.15, 1.05, 2.0)
		cam.look_at(Vector3(-2.35, 0.62, 0.0), Vector3.UP)
		for k in 4:
			await process_frame
		_photo("%s_habitant" % sorte)
		cam.position = Vector3(2.0, 2.3, 4.4)
		cam.look_at(Vector3(2.75, 1.65, 0.0), Vector3.UP)
		for k in 4:
			await process_frame
		_photo("%s_souverain" % sorte)
	quit()


func _photo(nom: String) -> void:
	var img: Image = root.get_texture().get_image()
	img.save_png("%s/%s.png" % [out, nom])
	print("RENDU ", nom)


# =================================================================== l'île

func _ile() -> void:
	var sol := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = 11.0
	cy.bottom_radius = 10.4
	cy.height = 0.6
	cy.radial_segments = 64
	sol.mesh = cy
	sol.material_override = _mat(Color(0.36, 0.62, 0.42), 1.0, 0.9)
	sol.position = Vector3(0, -0.3, -3.0)
	monde.add_child(sol)
	var dessous := MeshInstance3D.new()
	var co := CylinderMesh.new()
	co.top_radius = 10.4
	co.bottom_radius = 1.5
	co.height = 9.0
	co.radial_segments = 48
	dessous.mesh = co
	dessous.material_override = _mat(Color(0.5, 0.42, 0.62), 1.0, 0.9)
	dessous.position = Vector3(0, -5.1, -3.0)
	monde.add_child(dessous)
	# des arbres-pompons, des fleurs, des nuages
	for t in [[-6.0, -7.0, Color(1.0, 0.72, 0.85)], [-1.5, -9.5, Color(0.75, 0.85, 1.0)], [4.5, -8.0, Color(1.0, 0.86, 0.6)], [7.5, -5.0, Color(0.8, 1.0, 0.85)], [-8.5, -3.0, Color(0.9, 0.78, 1.0)]]:
		var tr := MeshInstance3D.new()
		var tc := CylinderMesh.new()
		tc.top_radius = 0.12
		tc.bottom_radius = 0.18
		tc.height = 2.6
		tr.mesh = tc
		tr.material_override = _mat(Color(0.55, 0.42, 0.5), 1.0, 0.9)
		tr.position = Vector3(t[0], 1.3, t[1])
		monde.add_child(tr)
		for k in 3:
			_boule(monde, Vector3(t[0] + _rng.randf_range(-0.6, 0.6), 2.9 + k * 0.45, t[1] + _rng.randf_range(-0.4, 0.4)), Vector3.ONE * _rng.randf_range(1.3, 1.9), _mat(t[2], 1.0, 0.7))
	for k in 40:
		var a: float = _rng.randf() * TAU
		var r: float = _rng.randf_range(2.0, 10.0)
		var p := Vector3(cos(a) * r, 0.05, sin(a) * r - 3.0)
		if p.z > 1.5 and absf(p.x) < 4.0:
			continue
		_boule(monde, p, Vector3(0.18, 0.12, 0.18), _mat([Color(1, 0.6, 0.8), Color(1, 0.95, 0.6), Color(0.7, 0.8, 1)][k % 3], 1.0, 0.6, Color(0, 0, 0)))
	for k in 9:
		var a2: float = _rng.randf() * TAU
		var pn := Vector3(cos(a2) * _rng.randf_range(14.0, 22.0), _rng.randf_range(-6.0, -1.5), sin(a2) * _rng.randf_range(10.0, 18.0) - 8.0)
		for j in 4:
			_boule(monde, pn + Vector3(j * 1.6 - 2.4, _rng.randf_range(0, 0.6), _rng.randf_range(-0.6, 0.6)), Vector3(_rng.randf_range(2.0, 3.2), _rng.randf_range(1.0, 1.6), _rng.randf_range(1.6, 2.4)), _mat(Color(1, 0.96, 1), 0.92, 1.0))


# =================================================================== les outils

func _mat(c: Color, alpha: float = 1.0, rough: float = 0.3, emis: Color = Color(0, 0, 0), energie: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c.r, c.g, c.b, alpha)
	m.roughness = rough
	if alpha < 0.999:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emis != Color(0, 0, 0):
		m.emission_enabled = true
		m.emission = emis
		m.emission_energy_multiplier = energie
	return m


func _gelee(c: Color, alpha: float, rough: float = 0.06) -> StandardMaterial3D:
	var m := _mat(c, alpha, rough)
	m.metallic_specular = 0.9
	m.rim_enabled = true
	m.rim = 0.7
	m.rim_tint = 0.3
	return m


func _boule(parent: Node3D, p: Vector3, s: Vector3, m: Material, demi: bool = false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sp := SphereMesh.new()
	sp.radius = 0.5
	sp.height = 0.5 if demi else 1.0
	sp.is_hemisphere = demi
	sp.radial_segments = 32
	sp.rings = 16
	mi.mesh = sp
	mi.material_override = m
	mi.position = p
	mi.scale = s
	parent.add_child(mi)
	return mi


func _cyl(parent: Node3D, p: Vector3, haut: float, r_haut: float, r_bas: float, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = r_haut
	cy.bottom_radius = r_bas
	cy.height = haut
	cy.radial_segments = 24
	mi.mesh = cy
	mi.material_override = m
	mi.position = p
	parent.add_child(mi)
	return mi


func _anneau(parent: Node3D, p: Vector3, r: float, ep: float, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var to := TorusMesh.new()
	to.inner_radius = r - ep
	to.outer_radius = r + ep
	to.rings = 48
	to.ring_segments = 12
	mi.mesh = to
	mi.material_override = m
	mi.position = p
	parent.add_child(mi)
	return mi


## Le rayon relatif de la goutte à la hauteur t (0 en bas, 1 en haut).
func _rayon(t: float) -> float:
	for i in range(PROFIL.size() - 1):
		if t <= float(PROFIL[i + 1][0]):
			var u: float = (t - float(PROFIL[i][0])) / (float(PROFIL[i + 1][0]) - float(PROFIL[i][0]))
			return lerpf(float(PROFIL[i][1]), float(PROFIL[i + 1][1]), clampf(u, 0.0, 1.0))
	return 0.0


## Un point de la surface de la goutte (rayon R, hauteur H) à la hauteur t, de l'angle a (0 : devant).
func _surface(R: float, H: float, t: float, a: float, dehors: float = 0.0) -> Vector3:
	var r: float = _rayon(t) * R + dehors
	return Vector3(sin(a) * r, t * H, cos(a) * r)


## Le corps : une goutte tournée (le bas un peu aplati, posé), lisse.
func _corps(parent: Node3D, R: float, H: float, m: Material) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n: int = 40
	var anneaux: Array = []
	var pas: int = 28
	for j in range(pas + 1):
		var t: float = float(j) / pas
		var ring: Array = []
		for i in range(n + 1):
			var a: float = TAU * float(i) / n
			ring.append(Vector3(sin(a) * _rayon(t) * R, t * H, cos(a) * _rayon(t) * R))
		anneaux.append(ring)
	for j in range(pas):
		for i in range(n):
			var p0: Vector3 = anneaux[j][i]
			var p1: Vector3 = anneaux[j][i + 1]
			var q0: Vector3 = anneaux[j + 1][i]
			var q1: Vector3 = anneaux[j + 1][i + 1]
			# (Godot : les faces de devant tournent dans le sens des aiguilles d'une montre)
			for v in [p0, q0, p1, p1, q0, q1]:
				st.add_vertex(v)
	# le dessous (plat)
	for i in range(n):
		st.add_vertex(Vector3.ZERO)
		st.add_vertex(anneaux[0][i])
		st.add_vertex(anneaux[0][i + 1])
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	parent.add_child(mi)
	return mi


## Deux yeux (blanc, pupille, un reflet) à la hauteur t, écartés de l'angle « ecart ».
func _yeux(parent: Node3D, R: float, H: float, t: float, ecart: float, taille: float, mi_clos: float = 0.0, paupiere: Material = null) -> void:
	for s in [-1.0, 1.0]:
		var p: Vector3 = _surface(R, H, t, s * ecart, -taille * 0.25)
		_boule(parent, p, Vector3(1, 1.15, 0.7) * taille, _mat(Color(0.98, 0.98, 1.0), 1.0, 0.15))
		var pp: Vector3 = p + Vector3(sin(s * ecart) * 0.05, -0.1, cos(s * ecart)) * taille * 0.42
		_boule(parent, pp, Vector3(0.56, 0.66, 0.4) * taille, _mat(Color(0.08, 0.06, 0.14), 1.0, 0.1))
		_boule(parent, pp + Vector3(0.12, 0.16, 0.2) * taille, Vector3.ONE * taille * 0.18, _mat(Color(1, 1, 1), 1.0, 0.1, Color(1, 1, 1), 1.5))
		if mi_clos > 0.0 and paupiere != null:
			# (la paupière : le haut de l'œil couvert, l'air entendu)
			var pa := _boule(parent, p + Vector3(0, taille * 0.12, taille * 0.04), Vector3(1.1, 1.2, 0.8) * taille, paupiere, true)
			pa.rotation_degrees = Vector3(-90.0 * (1.0 - mi_clos) + 8.0, rad_to_deg(s * ecart), 0)


## Un sourire : de petites billes en arc.
func _sourire(parent: Node3D, R: float, H: float, t: float, large: float, m: Material, creux: float = 0.05, n: int = 7) -> void:
	for k in range(n):
		var u: float = float(k) / (n - 1) * 2.0 - 1.0
		var p: Vector3 = _surface(R, H, t - creux * (1.0 - u * u), u * large, 0.0)
		_boule(parent, p, Vector3.ONE * 0.045 * R / 0.55, m)


func _couronne(parent: Node3D, p: Vector3, r: float, or_m: Material, pierre: Material) -> void:
	_anneau(parent, p, r, r * 0.12, or_m)
	for k in 6:
		var a: float = TAU * k / 6.0
		var c := _cyl(parent, p + Vector3(cos(a) * r, r * 0.45, sin(a) * r), r * 0.9, 0.0, r * 0.2, or_m)
		c.rotation = Vector3.ZERO
		_boule(parent, p + Vector3(cos(a) * r, r * 0.95, sin(a) * r), Vector3.ONE * r * 0.2, pierre)
	_boule(parent, p + Vector3(0, r * 0.05, r * 1.02), Vector3.ONE * r * 0.3, pierre)


## La cape (B, le souverain) : la moitié arrière d'un cône, des épaules au sol.
func _cape(parent: Node3D, R: float, H: float, m: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n: int = 24
	var haut: float = H * 0.72
	for i in range(n):
		var a0: float = PI * 0.55 + PI * 0.9 * float(i) / n
		var a1: float = PI * 0.55 + PI * 0.9 * float(i + 1) / n
		var r0: float = _rayon(0.72) * R + 0.06
		var r1: float = R * 1.12
		var h0 := Vector3(sin(a0) * r0, haut, cos(a0) * r0)
		var h1 := Vector3(sin(a1) * r0, haut, cos(a1) * r0)
		var b0 := Vector3(sin(a0) * r1, 0.02, cos(a0) * r1)
		var b1 := Vector3(sin(a1) * r1, 0.02, cos(a1) * r1)
		for v in [h0, b0, h1, h1, b0, b1]:
			st.add_vertex(v)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	(m as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	parent.add_child(mi)


func _blob(x: float, rot: float = 0.0) -> Node3D:
	var n := Node3D.new()
	n.position = Vector3(x, 0, 0)
	n.rotation.y = rot
	monde.add_child(n)
	return n


# =================================================================== A : les Gelées

func _gelees() -> void:
	var or_m := _mat(Color(1.0, 0.8, 0.3), 1.0, 0.25, Color(0.3, 0.2, 0.0), 0.6)
	or_m.metallic = 0.9
	var rubis := _mat(Color(1.0, 0.2, 0.4), 1.0, 0.1, Color(0.6, 0.05, 0.15), 1.0)
	var bouche := _mat(Color(0.15, 0.08, 0.2), 1.0, 0.2)
	var fig: Array = [
		[-2.35, 0.55, 1.05, Color(0.3, 0.9, 0.85), "habitant"],
		[-0.85, 0.6, 1.3, Color(0.55, 0.92, 0.32), "garde"],
		[0.65, 0.58, 1.2, Color(1.0, 0.48, 0.72), "ministre"],
		[2.75, 1.05, 2.4, Color(0.62, 0.38, 1.0), "souverain"],
	]
	for f in fig:
		var b := _blob(float(f[0]), -0.12 * float(f[0]))
		var R: float = f[1]
		var H: float = f[2]
		var c: Color = f[3]
		_corps(b, R, H, _gelee(c, 0.62))
		# le cœur qui luit, des bulles dedans
		_boule(b, Vector3(0.05, H * 0.36, -0.05), Vector3.ONE * R * 0.62, _mat(c.lightened(0.4), 0.85, 0.2, c.lightened(0.2), 0.9))
		for k in 5:
			_boule(b, Vector3(_rng.randf_range(-0.5, 0.5) * R, _rng.randf_range(0.15, 0.7) * H, _rng.randf_range(-0.4, 0.3) * R), Vector3.ONE * _rng.randf_range(0.05, 0.11) * R / 0.55, _mat(Color(1, 1, 1), 0.5, 0.05))
		_yeux(b, R, H, 0.6, 0.3, 0.2 * R / 0.55)
		_sourire(b, R, H, 0.43, 0.2, bouche)
		match str(f[4]):
			"garde":
				var cas := _boule(b, Vector3(0, H * 0.86, 0), Vector3(R * 1.15, R * 0.95, R * 1.15), _mat(Color(0.78, 0.8, 0.88), 1.0, 0.2), true)
				(cas.material_override as StandardMaterial3D).metallic = 0.8
				for k in 4:
					_boule(b, Vector3(0, H * 1.18 + k * 0.07, -0.05 - k * 0.08), Vector3(0.12, 0.2, 0.22), _mat(Color(1.0, 0.25, 0.3), 1.0, 0.6))
				_cyl(b, Vector3(R * 1.05, H * 0.75, 0.15), 2.2, 0.025, 0.025, _mat(Color(0.5, 0.35, 0.25), 1.0, 0.7))
				_cyl(b, Vector3(R * 1.05, H * 0.75 + 1.2, 0.15), 0.28, 0.0, 0.07, or_m)
				_boule(b, Vector3(R * 0.95, H * 0.4, 0.15), Vector3(0.22, 0.32, 0.22), _gelee(c, 0.62))
			"ministre":
				_anneau(b, _surface(R, H, 0.6, 0.3, 0.02) + Vector3(0, 0, 0.02), 0.11, 0.012, or_m).rotation_degrees = Vector3(90, 0, 0)
				_cyl(b, Vector3(-R * 0.95, H * 0.45, 0.25), 0.42, 0.06, 0.06, _mat(Color(0.98, 0.94, 0.85), 1.0, 0.8)).rotation_degrees = Vector3(0, 0, 70)
				_boule(b, Vector3(-R * 0.85, H * 0.4, 0.15), Vector3(0.2, 0.3, 0.2), _gelee(c, 0.62))
				_cyl(b, Vector3(0, H * 0.97, 0), 0.08, R * 0.25, R * 0.3, _mat(Color(0.2, 0.15, 0.3), 1.0, 0.4))
			"souverain":
				_couronne(b, Vector3(0, H + 0.35, 0), 0.32, or_m, rubis)
				_cyl(b, Vector3(R * 1.0, H * 0.7, 0.35), 1.6, 0.04, 0.04, or_m)
				_boule(b, Vector3(R * 1.0, H * 0.7 + 0.85, 0.35), Vector3.ONE * 0.2, _mat(Color(0.6, 0.9, 1.0), 0.8, 0.05, Color(0.3, 0.6, 1.0), 2.0))
				_boule(b, Vector3(R * 0.9, H * 0.42, 0.3), Vector3(0.35, 0.5, 0.35), _gelee(c, 0.62))


# =================================================================== B : les Dignitaires

func _dignitaires() -> void:
	var or_m := _mat(Color(1.0, 0.8, 0.3), 1.0, 0.25, Color(0.3, 0.2, 0.0), 0.5)
	or_m.metallic = 0.9
	var noir := _mat(Color(0.08, 0.07, 0.1), 1.0, 0.35)
	var blanc := _mat(Color(0.97, 0.96, 0.94), 1.0, 0.7)
	var bouche := _mat(Color(0.18, 0.06, 0.12), 1.0, 0.2)
	var fig: Array = [
		[-2.35, 0.55, 1.0, Color(0.45, 0.7, 1.0), "habitant"],
		[-0.85, 0.58, 1.25, Color(0.72, 0.12, 0.2), "garde"],
		[0.65, 0.57, 1.15, Color(0.1, 0.6, 0.42), "ministre"],
		[2.75, 1.05, 2.3, Color(0.2, 0.22, 0.72), "souverain"],
	]
	for f in fig:
		var b := _blob(float(f[0]), -0.12 * float(f[0]))
		var R: float = f[1]
		var H: float = f[2]
		var c: Color = f[3]
		var peau := _mat(c, 1.0, 0.12)
		peau.metallic_specular = 0.8
		peau.clearcoat_enabled = true
		peau.clearcoat = 1.0
		_corps(b, R, H, peau)
		var paup := _mat(c.darkened(0.12), 1.0, 0.2)
		_yeux(b, R, H, 0.6, 0.3, 0.19 * R / 0.55, 0.55 if str(f[4]) != "habitant" else 0.25, paup)
		# un petit sourire en coin
		_sourire(b, R, H, 0.44, 0.16, bouche, 0.02, 6)
		match str(f[4]):
			"habitant":
				_cyl(b, Vector3(0, H * 0.95, 0), 0.04, R * 0.62, R * 0.62, noir)
				_boule(b, Vector3(0, H * 0.97, 0), Vector3(R * 0.7, R * 0.55, R * 0.7), noir, true)
			"garde":
				for k in 5:
					_boule(b, Vector3(_rng.randf_range(-0.06, 0.06), H * 0.9 + k * 0.15, _rng.randf_range(-0.05, 0.05)), Vector3(R * 0.85 - k * 0.04, 0.34, R * 0.85 - k * 0.04), _mat(Color(0.06, 0.05, 0.07), 1.0, 0.95))
				_cyl(b, Vector3(R * 1.02, H * 0.75, 0.1), 2.3, 0.02, 0.02, _mat(Color(0.35, 0.25, 0.2), 1.0, 0.7))
				var hache := _boule(b, Vector3(R * 1.02, H * 0.75 + 1.05, 0.1), Vector3(0.36, 0.3, 0.05), or_m, true)
				hache.rotation_degrees = Vector3(90, 90, 0)
			"ministre":
				# la perruque poudrée, la fraise, le monocle
				for k in 9:
					var a: float = PI * 0.5 + (float(k) / 8.0 - 0.5) * 3.6
					_boule(b, Vector3(cos(a) * R * 0.55, H * 0.86 - absf(float(k) / 8.0 - 0.5) * 0.45, sin(a) * R * 0.55 - 0.08), Vector3.ONE * 0.2, blanc)
				_boule(b, Vector3(0, H * 0.98, -0.04), Vector3(R * 0.85, 0.3, R * 0.85), blanc)
				for k in 22:
					var af: float = TAU * k / 22.0
					_boule(b, Vector3(sin(af) * R * 0.97, H * 0.3, cos(af) * R * 0.97), Vector3(0.13, 0.09, 0.13), blanc)
				var mono := _anneau(b, _surface(R, H, 0.6, -0.3, 0.02), 0.1, 0.012, or_m)
				mono.rotation_degrees = Vector3(90, 0, 0)
				_boule(b, _surface(R, H, 0.6, -0.3, 0.0), Vector3(0.18, 0.18, 0.02), _mat(Color(0.85, 0.95, 1.0), 0.35, 0.05))
			"souverain":
				_couronne(b, Vector3(0, H * 0.97, 0), 0.34, or_m, _mat(Color(0.3, 0.9, 0.5), 1.0, 0.1, Color(0.05, 0.3, 0.1), 0.8))
				# la cape d'hermine, l'écharpe et sa médaille
				_cape(b, R, H, _mat(Color(0.62, 0.05, 0.14), 1.0, 0.6))
				for k in 15:
					var a2: float = PI * 0.62 + PI * 0.76 * k / 14.0
					var pc: Vector3 = _surface(R, H, 0.7, a2, 0.1)
					_boule(b, pc, Vector3(0.2, 0.17, 0.2), blanc)
					if k % 2 == 0:
						_boule(b, pc + Vector3(0, 0.04, 0) + (pc * Vector3(1, 0, 1)).normalized() * 0.09, Vector3(0.035, 0.07, 0.035), noir)
				for k in 12:
					var u2: float = float(k) / 11.0
					_boule(b, _surface(R, H, lerpf(0.42, 0.12, u2), lerpf(-0.75, 0.75, u2), 0.0), Vector3(0.13, 0.13, 0.06), _mat(Color(0.95, 0.75, 0.2), 1.0, 0.4))
				_cyl(b, _surface(R, H, 0.3, -0.12, 0.04), 0.03, 0.12, 0.12, or_m).rotation_degrees = Vector3(90, 0, 0)


# =================================================================== C : les Anciens

func _anciens() -> void:
	var lueur := Color(0.35, 0.95, 1.0)
	var nacre := Color(0.46, 0.4, 0.98)
	var fig: Array = [
		[-2.35, 0.55, 1.0, "habitant"],
		[-0.85, 0.58, 1.2, "garde"],
		[0.65, 0.57, 1.15, "ministre"],
		[2.75, 0.95, 2.5, "souverain"],
	]
	for f in fig:
		var b := _blob(float(f[0]), -0.12 * float(f[0]))
		var R: float = f[1]
		var H: float = f[2]
		# ils flottent : un halo sous eux
		var haut: float = 0.32
		var corps := Node3D.new()
		corps.position.y = haut
		b.add_child(corps)
		var halo := MeshInstance3D.new()
		var cy := CylinderMesh.new()
		cy.top_radius = R * 0.9
		cy.bottom_radius = R * 0.9
		cy.height = 0.01
		halo.mesh = cy
		halo.material_override = _mat(lueur, 0.35, 0.5, lueur, 1.5)
		halo.position = Vector3(0, 0.02, 0)
		b.add_child(halo)
		if str(f[3]) == "souverain":
			# trois lobes empilés
			_corps(corps, R, H * 0.55, _gelee(nacre, 0.72))
			var l2 := Node3D.new()
			l2.position.y = H * 0.42
			corps.add_child(l2)
			_corps(l2, R * 0.78, H * 0.45, _gelee(nacre.lightened(0.15), 0.72))
			var l3 := Node3D.new()
			l3.position.y = H * 0.78
			corps.add_child(l3)
			_corps(l3, R * 0.5, H * 0.3, _gelee(nacre.lightened(0.3), 0.72))
		else:
			_corps(corps, R, H, _gelee(nacre, 0.72))
		# le tourbillon dedans
		for k in 4:
			_boule(corps, Vector3(sin(k * 1.7) * R * 0.25, H * (0.2 + 0.12 * k), cos(k * 1.7) * R * 0.2 - 0.05), Vector3.ONE * R * (0.5 - 0.07 * k), _mat(lueur.lerp(Color(0.8, 0.5, 1.0), k / 3.0), 0.45, 0.2, lueur.lerp(Color(0.8, 0.5, 1.0), k / 3.0), 1.2))
		# un seul grand œil
		var tail: float = 0.34 * R / 0.55
		var po: Vector3 = _surface(R, H, 0.55, 0.0, -tail * 0.25)
		if str(f[3]) == "souverain":
			# (l'œil du souverain : sur le lobe du milieu)
			tail = 0.3
			po = _surface(R * 0.78, H * 0.45, 0.45, 0.0, -tail * 0.25) + Vector3(0, H * 0.42, 0)
		_boule(corps, po, Vector3(1.0, 0.9, 0.6) * tail, _mat(Color(0.97, 0.97, 1.0), 1.0, 0.1))
		_boule(corps, po + Vector3(0, 0, tail * 0.26), Vector3(0.62, 0.62, 0.2) * tail, _mat(lueur, 1.0, 0.1, lueur, 2.2))
		_boule(corps, po + Vector3(0, 0, tail * 0.33), Vector3(0.26, 0.4, 0.12) * tail, _mat(Color(0.05, 0.04, 0.12), 1.0, 0.1))
		# les anneaux qui tournent autour
		var nb: int = {"habitant": 1, "garde": 1, "ministre": 2, "souverain": 3}[str(f[3])]
		for k in range(nb):
			var an := _anneau(corps, Vector3(0, H * (0.4 + 0.16 * k), 0), R * (1.2 + 0.12 * k), 0.014, _mat(lueur, 0.9, 0.2, lueur, 1.6))
			an.rotation_degrees = Vector3(18 + 22 * k, 30 * k, -12 + 15 * k)
			var bille_a: float = 1.0 + k * 2.1
			_boule(an, Vector3(cos(bille_a), 0, sin(bille_a)) * R * (1.2 + 0.12 * k), Vector3.ONE * 0.07, _mat(Color(1, 1, 1), 1.0, 0.1, lueur, 2.0))
		match str(f[3]):
			"garde":
				var bouclier := _cyl(b, Vector3(R * 1.25, haut + H * 0.5, 0.25), 0.03, 0.34, 0.34, _mat(lueur, 0.4, 0.1, lueur, 1.2))
				bouclier.rotation_degrees = Vector3(90, -35, 0)
				_anneau(b, Vector3(R * 1.25, haut + H * 0.5, 0.25), 0.34, 0.02, _mat(Color(0.95, 0.9, 1.0), 1.0, 0.2)).rotation_degrees = Vector3(90, -35, 0)
			"ministre":
				var livre := _cyl(b, Vector3(-R * 1.3, haut + H * 0.65, 0.2), 0.08, 0.22, 0.22, _mat(Color(0.35, 0.2, 0.55), 1.0, 0.6))
				livre.scale = Vector3(1.2, 1, 0.8)
				livre.rotation_degrees = Vector3(20, 0, 15)
				_boule(b, Vector3(-R * 1.3, haut + H * 0.65 + 0.08, 0.2), Vector3(0.36, 0.02, 0.28), _mat(Color(1, 0.98, 0.9), 1.0, 0.8, lueur * 0.3, 1.0))
			"souverain":
				# une couronne d'éclats qui flottent
				for k in 9:
					var a3: float = TAU * k / 9.0
					var ec := _cyl(b, Vector3(cos(a3) * 0.5, haut + H + 0.25 + 0.1 * sin(a3 * 3.0), sin(a3) * 0.5), 0.42, 0.0, 0.07, _mat(Color(0.9, 0.95, 1.0), 0.85, 0.05, lueur, 1.4))
					ec.rotation_degrees = Vector3(0, 0, 0)
