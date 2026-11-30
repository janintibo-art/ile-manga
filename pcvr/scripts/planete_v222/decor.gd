extends Node3D
## V222 : les décors d'Ysmara, posés autour du joueur par carrés de 128 m (« tuiles ») et retirés quand il
## s'éloigne. Chaque sorte de chose est un seul maillage, répété par la carte graphique (MultiMesh) :
##  - la jungle lumineuse : des arbres-lanternes (tronc tordu, couronne violette), des champignons géants
##    (leurs lamelles luisent la nuit), des bulbes de lumière au ras du sol ;
##  - le désert de cristal : des amas de cristaux roses et bleus, des plantes en spirale, des blocs ;
##  - la banquise : des aiguilles de glace, des rochers sous la neige ;
##  - les récifs du vide : des flèches de cristal, des rochers qui flottent au-dessus du vide ;
##  - le cratère : des menhirs de lumière.
## Les places sont tirées d'un hasard fixe (la même tuile donne toujours les mêmes choses). Une tuile se
## construit en quelques millisecondes ; on n'en construit qu'une ou deux par image.

const TUILE := 128.0
const PORTEE := 700.0               # les tuiles à moins de cette distance existent
const LIBERE := 900.0               # au-delà, on les retire

var sol: Node                        # sol.gd (la hauteur, les régions)
var _tuiles: Dictionary = {}         # Vector2i -> Node3D
var _a_faire: Array = []
var _sortes: Dictionary = {}         # nom -> {mesh, region, densite, ...}
var _centre_vu := Vector2i(99999, 99999)
var construites: int = 0
var instances: int = 0
var zones_libres: Array = []         # [centre (Vector2), rayon] : là, pas de décor sauvage (les villes)


func setup(s: Node) -> void:
	sol = s
	_definir()


# =================================================================== les maillages

static func _mat(c: Color, rough: float = 0.8, em: Color = Color(0, 0, 0), em_force: float = 0.0, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.vertex_color_use_as_albedo = true
	m.roughness = rough
	m.metallic = metal
	# (les deux faces : un chapeau se voit de dessus comme de dessous)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if em_force > 0.0:
		m.emission_enabled = true
		m.emission = em
		m.emission_energy_multiplier = em_force
	return m


## Un cylindre (r0 en bas, r1 en haut), courbé : le haut part de « pli ».
static func _tige(st: SurfaceTool, r0: float, r1: float, h: float, pli: Vector3, n: int, col: Color, base: Vector3 = Vector3.ZERO) -> void:
	var etages: int = 6
	for e in range(etages):
		for i in range(n):
			var q: Array = []
			for k in [[i, e], [i + 1, e], [i, e + 1], [i + 1, e + 1]]:
				var a: float = TAU * float(k[0]) / n
				var f: float = float(k[1]) / etages
				var r: float = lerpf(r0, r1, f)
				q.append(base + Vector3(cos(a) * r, f * h, sin(a) * r) + pli * f * f)
			for idx in [0, 2, 1, 1, 2, 3]:
				st.set_color(col)
				st.add_vertex(q[idx])


## Une boule aplatie ou étirée (sx, sy, sz), à « c ».
static func _boule(st: SurfaceTool, c: Vector3, s: Vector3, n: int, col: Color, bas_coupe: float = -1.0) -> void:
	var anneaux: int = maxi(3, n / 2)
	for j in range(anneaux):
		var v0: float = PI * float(j) / anneaux
		var v1: float = PI * float(j + 1) / anneaux
		if cos(v1) < bas_coupe and cos(v0) < bas_coupe:
			continue
		for i in range(n):
			var u0: float = TAU * float(i) / n
			var u1: float = TAU * float(i + 1) / n
			var q: Array = []
			for uv in [[u0, v0], [u1, v0], [u0, v1], [u1, v1]]:
				var u: float = uv[0]
				var v: float = uv[1]
				q.append(c + Vector3(sin(v) * cos(u) * s.x, cos(v) * s.y, sin(v) * sin(u) * s.z))
			for idx in [0, 1, 2, 1, 3, 2]:
				st.set_color(col)
				st.add_vertex(q[idx])


## Un prisme (un cristal) : n faces, une pointe.
static func _prisme(st: SurfaceTool, base: Vector3, axe: Vector3, r: float, h: float, n: int, col: Color) -> void:
	var b := Basis.looking_at(axe.normalized(), Vector3.RIGHT if absf(axe.normalized().y) > 0.9 else Vector3.UP)
	var haut: float = h * 0.8
	for i in range(n):
		var a0: float = TAU * float(i) / n
		var a1: float = TAU * float(i + 1) / n
		var p0: Vector3 = base + b * Vector3(cos(a0) * r, sin(a0) * r, 0.0)
		var p1: Vector3 = base + b * Vector3(cos(a1) * r, sin(a1) * r, 0.0)
		var q0: Vector3 = p0 + axe.normalized() * haut
		var q1: Vector3 = p1 + axe.normalized() * haut
		var pointe: Vector3 = base + axe.normalized() * h
		for v in [p0, q0, p1, p1, q0, q1, q0, pointe, q1]:
			st.set_color(col)
			st.add_vertex(v)


func _fin(st: SurfaceTool) -> ArrayMesh:
	st.generate_normals()
	return st.commit()


func _definir() -> void:
	var st: SurfaceTool
	# --- la jungle : l'arbre-lanterne
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tige(st, 0.55, 0.28, 9.0, Vector3(1.4, 0, 0.6), 9, Color(0.24, 0.16, 0.22))
	for k in range(5):
		var a: float = TAU * k / 5.0
		_boule(st, Vector3(1.4 + cos(a) * 2.2, 9.5 + sin(a * 2.0) * 0.8, 0.6 + sin(a) * 2.2), Vector3(2.4, 1.6, 2.4), 10, Color(0.38, 0.12, 0.5))
	_boule(st, Vector3(1.4, 10.6, 0.6), Vector3(2.6, 1.8, 2.6), 10, Color(0.46, 0.16, 0.58))
	var arbre: ArrayMesh = _fin(st)
	# les lanternes (des fruits qui luisent sous la couronne)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in range(7):
		var a2: float = TAU * k / 7.0 + 0.4
		_boule(st, Vector3(1.4 + cos(a2) * 2.0, 8.2 + sin(a2 * 3.0) * 0.4, 0.6 + sin(a2) * 2.0), Vector3(0.32, 0.45, 0.32), 6, Color(1, 1, 1))
	var lanternes: ArrayMesh = _fin(st)
	# le champignon géant
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tige(st, 0.7, 0.45, 6.0, Vector3(0.3, 0, -0.2), 10, Color(0.85, 0.8, 0.9))
	_boule(st, Vector3(0.3, 6.2, -0.2), Vector3(3.6, 1.5, 3.6), 14, Color(0.18, 0.55, 0.65), -0.15)
	var champi: ArrayMesh = _fin(st)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_boule(st, Vector3(0.3, 6.0, -0.2), Vector3(3.3, 0.35, 3.3), 14, Color(1, 1, 1))
	var lamelles: ArrayMesh = _fin(st)
	# les bulbes
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tige(st, 0.05, 0.03, 0.7, Vector3(0.1, 0, 0), 5, Color(0.2, 0.5, 0.4))
	_boule(st, Vector3(0.1, 0.8, 0.0), Vector3(0.18, 0.24, 0.18), 6, Color(1, 1, 1))
	var bulbe: ArrayMesh = _fin(st)
	# --- le désert : un amas de cristaux
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2221
	for k in range(7):
		var ax := Vector3(rng.randf_range(-0.6, 0.6), 1.0, rng.randf_range(-0.6, 0.6))
		_prisme(st, Vector3(rng.randf_range(-0.5, 0.5), -0.2, rng.randf_range(-0.5, 0.5)), ax, rng.randf_range(0.18, 0.4), rng.randf_range(1.2, 3.2), 6, Color(1, 1, 1))
	var cristaux: ArrayMesh = _fin(st)
	# une plante en spirale
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in range(9):
		var a3: float = k * 0.7
		_tige(st, 0.12, 0.02, 1.4 + k * 0.12, Vector3(cos(a3) * 0.9, 0, sin(a3) * 0.9), 5, Color(0.65, 0.45, 0.2), Vector3(cos(a3) * 0.1, 0, sin(a3) * 0.1))
	var spirale: ArrayMesh = _fin(st)
	# un bloc de roche
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_boule(st, Vector3(0, 0.6, 0), Vector3(2.2, 1.6, 1.7), 7, Color(1, 1, 1))
	var bloc: ArrayMesh = _fin(st)
	# --- la banquise : l'aiguille de glace
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	rng.seed = 2222
	for k in range(4):
		_prisme(st, Vector3(rng.randf_range(-0.8, 0.8), -0.5, rng.randf_range(-0.8, 0.8)), Vector3(rng.randf_range(-0.25, 0.25), 1.0, rng.randf_range(-0.25, 0.25)), rng.randf_range(0.5, 1.1), rng.randf_range(4.0, 11.0), 5, Color(1, 1, 1))
	var aiguille: ArrayMesh = _fin(st)
	# --- les récifs : une flèche de cristal, un rocher flottant
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_prisme(st, Vector3(0, -1.0, 0), Vector3(0.1, 1.0, 0.05), 1.3, 22.0, 6, Color(1, 1, 1))
	_prisme(st, Vector3(1.6, -0.5, 0.4), Vector3(0.4, 1.0, 0.1), 0.6, 9.0, 6, Color(1, 1, 1))
	var fleche: ArrayMesh = _fin(st)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_boule(st, Vector3(0, 0, 0), Vector3(6.0, 2.2, 5.0), 9, Color(1, 1, 1), -2.0)
	_prisme(st, Vector3(0, -1.0, 0), Vector3(0, -1.0, 0), 4.0, 11.0, 7, Color(1, 1, 1))
	var flottant: ArrayMesh = _fin(st)
	# --- le cratère : un menhir de lumière
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_prisme(st, Vector3(0, -0.5, 0), Vector3(0, 1, 0), 0.7, 6.0, 4, Color(1, 1, 1))
	var menhir: ArrayMesh = _fin(st)

	# [maillage, matière, région, par tuile, échelle min-max, pente max, ombre, portée, flotte, couleurs]
	_sortes = {
		"arbre": {"mesh": arbre, "mat": _mat(Color(1, 1, 1), 0.85), "region": "jungle", "n": 26, "ech": [0.8, 1.5], "pente": 0.35, "ombre": true, "portee": 700.0},
		"lanternes": {"mesh": lanternes, "mat": _mat(Color(1.0, 0.75, 0.35), 0.4, Color(1.0, 0.6, 0.25), 2.5), "suit": "arbre", "portee": 450.0},
		"champi": {"mesh": champi, "mat": _mat(Color(1, 1, 1), 0.6), "region": "jungle", "n": 9, "ech": [0.7, 1.8], "pente": 0.3, "ombre": true, "portee": 650.0},
		"lamelles": {"mesh": lamelles, "mat": _mat(Color(0.3, 1.0, 0.9), 0.4, Color(0.2, 1.0, 0.85), 1.2), "suit": "champi", "portee": 400.0, "nuit": true},
		"bulbe": {"mesh": bulbe, "mat": _mat(Color(0.75, 0.4, 1.0), 0.4, Color(0.7, 0.3, 1.0), 1.5), "region": "jungle", "n": 140, "ech": [0.7, 1.6], "pente": 0.45, "ombre": false, "portee": 160.0, "nuit": true},
		"cristaux": {"mesh": cristaux, "mat": _mat(Color(1, 1, 1), 0.08, Color(1.0, 0.4, 0.8), 0.5, 0.1), "region": "desert", "n": 18, "ech": [0.6, 2.4], "pente": 0.5, "ombre": true, "portee": 600.0, "teintes": [Color(1.0, 0.45, 0.75), Color(0.5, 0.75, 1.0), Color(0.95, 0.85, 1.0)]},
		"spirale": {"mesh": spirale, "mat": _mat(Color(1, 1, 1), 0.85), "region": "desert", "n": 34, "ech": [0.7, 1.4], "pente": 0.3, "ombre": false, "portee": 220.0},
		"bloc": {"mesh": bloc, "mat": _mat(Color(0.62, 0.27, 0.16), 0.95), "region": "desert", "n": 14, "ech": [0.5, 2.6], "pente": 0.7, "ombre": true, "portee": 500.0},
		"aiguille": {"mesh": aiguille, "mat": _mat(Color(0.7, 0.88, 1.0), 0.1, Color(0.4, 0.7, 1.0), 0.25, 0.1), "region": "glace", "n": 16, "ech": [0.5, 1.8], "pente": 0.4, "ombre": true, "portee": 650.0},
		"neige": {"mesh": bloc, "mat": _mat(Color(0.9, 0.94, 1.0), 0.7), "region": "glace", "n": 12, "ech": [0.4, 1.6], "pente": 0.5, "ombre": true, "portee": 400.0},
		"fleche": {"mesh": fleche, "mat": _mat(Color(0.3, 0.85, 1.0), 0.1, Color(0.2, 0.8, 1.0), 0.9, 0.2), "region": "recifs", "n": 7, "ech": [0.5, 1.4], "pente": 0.5, "ombre": true, "portee": 900.0},
		"flottant": {"mesh": flottant, "mat": _mat(Color(0.12, 0.1, 0.15), 0.8), "region": "recifs", "n": 3, "ech": [0.8, 2.4], "pente": 2.0, "ombre": true, "portee": 1200.0, "flotte": true},
		"menhir": {"mesh": menhir, "mat": _mat(Color(0.85, 0.82, 0.95), 0.3, Color(0.4, 0.95, 1.0), 0.6), "region": "centre", "n": 5, "ech": [0.8, 1.5], "pente": 0.3, "ombre": true, "portee": 600.0},
	}


# =================================================================== les tuiles

## À chaque image : les tuiles qui manquent se construisent (une ou deux), les lointaines s'en vont.
func suivre(joueur: Vector3, budget_ms: float = 2.0) -> void:
	var ci := Vector2i(floori(joueur.x / TUILE), floori(joueur.z / TUILE))
	if ci != _centre_vu:
		_centre_vu = ci
		var r: int = ceili(PORTEE / TUILE)
		_a_faire.clear()
		for dz in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var k := Vector2i(ci.x + dx, ci.y + dz)
				var c := Vector2((k.x + 0.5) * TUILE, (k.y + 0.5) * TUILE)
				if c.distance_to(Vector2(joueur.x, joueur.z)) < PORTEE and not _tuiles.has(k):
					_a_faire.append(k)
		# les plus proches d'abord
		var j2 := Vector2(joueur.x, joueur.z)
		_a_faire.sort_custom(func(a, b): return Vector2((a.x + 0.5) * TUILE, (a.y + 0.5) * TUILE).distance_squared_to(j2) < Vector2((b.x + 0.5) * TUILE, (b.y + 0.5) * TUILE).distance_squared_to(j2))
		for k2 in _tuiles.keys():
			var c2 := Vector2((k2.x + 0.5) * TUILE, (k2.y + 0.5) * TUILE)
			if c2.distance_to(j2) > LIBERE:
				(_tuiles[k2] as Node).queue_free()
				_tuiles.erase(k2)
	var t0: int = Time.get_ticks_usec()
	while not _a_faire.is_empty() and Time.get_ticks_usec() - t0 < int(budget_ms * 1000.0):
		var k3: Vector2i = _a_faire.pop_front()
		if not _tuiles.has(k3):
			_tuiles[k3] = _tuile(k3)


## Tout ce qui reste à construire autour de « joueur » (au chargement d'une partie, à l'arrivée).
func tout_construire(joueur: Vector3) -> void:
	_centre_vu = Vector2i(99999, 99999)
	suivre(joueur, 0.0)
	while not _a_faire.is_empty():
		var k: Vector2i = _a_faire.pop_front()
		if not _tuiles.has(k):
			_tuiles[k] = _tuile(k)


func en_attente() -> int:
	return _a_faire.size()


func _tuile(k: Vector2i) -> Node3D:
	var n := Node3D.new()
	n.name = "Tuile_%d_%d" % [k.x, k.y]
	add_child(n)
	construites += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(k.x * 7919 + 13, k.y * 104729 + 7))
	var places: Dictionary = {}
	for nom in _sortes:
		var so: Dictionary = _sortes[nom]
		if so.has("suit"):
			continue
		var xf: Array = []
		var cols: Array = []
		var n_essais: int = int(so["n"])
		for i in range(n_essais):
			var x: float = (k.x + rng.randf()) * TUILE
			var z: float = (k.y + rng.randf()) * TUILE
			var tire: float = rng.randf()
			var ech: float = rng.randf_range(float(so["ech"][0]), float(so["ech"][1]))
			var rot: float = rng.randf() * TAU
			var teinte_i: int = rng.randi()
			var r: Dictionary = sol.region(x, z)
			if tire > float(r.get(str(so["region"]), 0.0)) * 1.3 - 0.15:
				continue
			var y: float = sol.hauteur(x, z)
			if sol.dans_le_vide(x, z) and not so.has("flotte"):
				continue
			if not so.has("flotte"):
				# (ni dans l'eau, ni sur une pente trop raide)
				if y < sol.centre.y + 0.2:
					continue
				var hx: float = sol.hauteur(x + 2.0, z) - sol.hauteur(x - 2.0, z)
				var hz: float = sol.hauteur(x, z + 2.0) - sol.hauteur(x, z - 2.0)
				if Vector2(hx, hz).length() / 4.0 > float(so["pente"]) * 2.0:
					continue
				# (pas sur l'aire d'atterrissage, ni dans une ville)
				if Vector2(x - sol.centre.x, z - sol.centre.z).length() < 70.0:
					continue
				var pris: bool = false
				for zl in zones_libres:
					if (zl[0] as Vector2).distance_to(Vector2(x, z)) < float(zl[1]):
						pris = true
						break
				if pris:
					continue
			else:
				# un rocher flotte au-dessus du vide (ou près du bord)
				if not sol.dans_le_vide(x, z):
					continue
				y = sol.centre.y + rng.randf_range(10.0, 70.0)
			var b := Basis(Vector3.UP, rot).scaled(Vector3.ONE * ech)
			xf.append(Transform3D(b, Vector3(x, y - 0.1, z)))
			if so.has("teintes"):
				var tt: Array = so["teintes"]
				cols.append(tt[teinte_i % tt.size()])
			else:
				cols.append(Color(1, 1, 1).darkened(float(teinte_i % 7) * 0.035))
		if xf.is_empty():
			continue
		places[nom] = [xf, cols]
		_multimesh(n, nom, so, xf, cols)
		for nom2 in _sortes:
			if str((_sortes[nom2] as Dictionary).get("suit", "")) == nom:
				_multimesh(n, nom2, _sortes[nom2], xf, cols)
	return n


func _multimesh(parent: Node3D, nom: String, so: Dictionary, xf: Array, cols: Array) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = so["mesh"]
	mm.instance_count = xf.size()
	for i in range(xf.size()):
		mm.set_instance_transform(i, xf[i])
		mm.set_instance_color(i, cols[i] if not so.has("suit") else Color(1, 1, 1))
	var mmi := MultiMeshInstance3D.new()
	mmi.name = nom
	mmi.multimesh = mm
	mmi.material_override = so["mat"]
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if bool(so.get("ombre", false)) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = float(so.get("portee", 500.0))
	mmi.visibility_range_end_margin = 40.0
	mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	parent.add_child(mmi)
	instances += xf.size()


## La nuit, ce qui luit luit plus fort.
func regler_nuit(n: float) -> void:
	for nom in _sortes:
		var so: Dictionary = _sortes[nom]
		if bool(so.get("nuit", false)):
			var m: StandardMaterial3D = so["mat"]
			if not so.has("em0"):
				so["em0"] = m.emission_energy_multiplier
			m.emission_energy_multiplier = float(so["em0"]) * lerpf(0.35, 2.2, n)


## Tout retirer (on quitte Ysmara).
func vider() -> void:
	for k in _tuiles:
		(_tuiles[k] as Node).queue_free()
	_tuiles.clear()
	_a_faire.clear()
	_centre_vu = Vector2i(99999, 99999)
