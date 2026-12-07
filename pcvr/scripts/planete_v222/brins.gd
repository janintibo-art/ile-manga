extends Node3D
## V226 : les petites choses du sol d'Ysmara, autour du joueur — « ça manque de détail ».
## Quatre sortes, un dessin chacune (un MultiMesh) : des cailloux partout (de la couleur de la région : mauves
## au cratère, rouges au désert, des mottes de neige sur la banquise, du basalte aux récifs), des touffes
## (l'herbe lunaire du cratère, les fougères qui luisent dans la jungle), des éclats de cristal (roses au
## désert, bleus sur la glace, turquoise aux récifs : ils brillent la nuit), de petits champignons dans la
## jungle. Les exemplaires sont semés une fois dans un carré de COTE mètres ; c'est le shader qui replie le
## carré autour du joueur, les pose sur le relief et les efface là où ils n'ont rien à faire
## (shaders/planete_v222/brins.gdshader). Rien n'est recalculé quand on marche : suivre() ne donne que la
## place du joueur. Pas d'ombres, pas de collisions.

const COTE := 96.0
const Outils = preload("res://scripts/planete_v222/rover.gd")       # (ses boîtes et ses tubes)

var sol: Node3D
var sortes: Dictionary = {}         # nom -> [MultiMeshInstance3D, ShaderMaterial, nombre]
var _mats: Array = []
var _shader: Shader


func _init() -> void:
	name = "Brins_ysmara"


func _st() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


## Un caillou : une boule basse, cabossée, aux normales lissées (6 x 4 facettes).
func _caillou() -> ArrayMesh:
	var st := _st()
	var n: int = 7
	var etages: int = 4
	var pts: Array = []
	for e in range(etages + 1):
		var v: float = PI * float(e) / etages
		var rang: Array = []
		for i in range(n):
			var u: float = TAU * float(i) / n
			# (cabossé : un hasard fixe par sommet)
			var bosse: float = 1.0 + 0.22 * sin(float(i) * 2.7 + float(e) * 1.9) + 0.12 * cos(float(i) * 5.1 - float(e) * 3.3)
			rang.append(Vector3(sin(v) * cos(u) * 0.5 * bosse, cos(v) * 0.3 * bosse + 0.12, sin(v) * sin(u) * 0.42 * bosse))
		pts.append(rang)
	for e2 in range(etages):
		for i2 in range(n):
			var a: Vector3 = pts[e2][i2]
			var b: Vector3 = pts[e2][(i2 + 1) % n]
			var c: Vector3 = pts[e2 + 1][i2]
			var d: Vector3 = pts[e2 + 1][(i2 + 1) % n]
			for v2 in [a, b, c, b, d, c]:
				var p: Vector3 = v2
				st.set_normal((p - Vector3(0, 0.12, 0)).normalized())
				st.set_color(Color(0.55 + 0.45 * clampf(p.y * 2.5, 0.0, 1.0), 0.0, 0.0))
				st.add_vertex(p)
	return st.commit()


## Une touffe : cinq brins courbes (deux triangles chacun), en éventail.
func _touffe() -> ArrayMesh:
	var st := _st()
	for i in range(5):
		var a: float = TAU * i / 5.0 + 0.4 * sin(i * 2.3)
		var dir := Vector3(cos(a), 0.0, sin(a))
		var cote: Vector3 = dir.cross(Vector3.UP) * 0.035
		var h: float = 0.34 + 0.12 * sin(i * 1.7)
		var pied: Vector3 = dir * 0.04
		var mi: Vector3 = dir * 0.12 + Vector3.UP * h * 0.6
		var bout: Vector3 = dir * 0.26 + Vector3.UP * h
		var n: Vector3 = (Vector3.UP * 0.6 - dir * 0.8).normalized()
		for tri in [[pied - cote, pied + cote, mi + cote * 0.7], [pied - cote, mi + cote * 0.7, mi - cote * 0.7], [mi - cote * 0.7, mi + cote * 0.7, bout]]:
			for v in tri:
				st.set_normal(n)
				var hh: float = clampf((v as Vector3).y / h, 0.0, 1.0)
				st.set_color(Color(0.45 + 0.55 * hh, hh * hh, 0.0))
				st.add_vertex(v)
	return st.commit()


## Un éclat de cristal : un prisme à cinq pans, pointu, penché, et un petit à côté.
func _eclat() -> ArrayMesh:
	var st := _st()
	for e in [[Vector3.ZERO, 0.42, 0.075, 0.22], [Vector3(0.1, 0.0, 0.06), 0.22, 0.05, -0.5]]:
		var b := Basis(Vector3(0.6, 0.0, 0.8).normalized(), float(e[3]))
		var o: Vector3 = e[0]
		var h: float = float(e[1])
		var r: float = float(e[2])
		for i in range(5):
			var a0: float = TAU * i / 5.0
			var a1: float = TAU * (i + 1) / 5.0
			var p0: Vector3 = o + b * Vector3(cos(a0) * r, 0.0, sin(a0) * r)
			var p1: Vector3 = o + b * Vector3(cos(a1) * r, 0.0, sin(a1) * r)
			var q0: Vector3 = o + b * Vector3(cos(a0) * r * 0.8, h * 0.75, sin(a0) * r * 0.8)
			var q1: Vector3 = o + b * Vector3(cos(a1) * r * 0.8, h * 0.75, sin(a1) * r * 0.8)
			var s: Vector3 = o + b * Vector3(0.0, h, 0.0)
			var n: Vector3 = b * Vector3(cos((a0 + a1) * 0.5), 0.15, sin((a0 + a1) * 0.5)).normalized()
			for qv in [[p0, 0.0], [q0, 0.7], [p1, 0.0], [p1, 0.0], [q0, 0.7], [q1, 0.7], [q0, 0.7], [s, 1.0], [q1, 0.7]]:
				st.set_normal(n)
				st.set_color(Color(0.7 + 0.3 * float(qv[1]), 0.35 + 0.65 * float(qv[1]), 0.0))
				st.add_vertex(qv[0])
	return st.commit()


## Un petit champignon : un pied, un chapeau en cône évasé (le chapeau luit).
func _champignon() -> ArrayMesh:
	var st := _st()
	var n: int = 6
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		var d0 := Vector3(cos(a0), 0.0, sin(a0))
		var d1 := Vector3(cos(a1), 0.0, sin(a1))
		var nm: Vector3 = (d0 + d1).normalized()
		# le pied
		for qv in [[d0 * 0.03, 0.0], [d0 * 0.022 + Vector3.UP * 0.16, 0.0], [d1 * 0.03, 0.0], [d1 * 0.03, 0.0], [d0 * 0.022 + Vector3.UP * 0.16, 0.0], [d1 * 0.022 + Vector3.UP * 0.16, 0.0]]:
			st.set_normal(nm)
			st.set_color(Color(0.9, 0.15, 0.0))
			st.add_vertex(qv[0])
		# le chapeau : le dessus, puis le dessous
		var bord0: Vector3 = d0 * 0.11 + Vector3.UP * 0.15
		var bord1: Vector3 = d1 * 0.11 + Vector3.UP * 0.15
		var haut: Vector3 = Vector3.UP * 0.235
		for v in [bord0, haut, bord1]:
			st.set_normal((nm * 0.6 + Vector3.UP * 0.8).normalized())
			st.set_color(Color(1.0, 1.0, 0.0))
			st.add_vertex(v)
		for v2 in [bord0, bord1, Vector3.UP * 0.16]:
			st.set_normal(Vector3.DOWN)
			st.set_color(Color(0.6, 0.5, 0.0))
			st.add_vertex(v2)
	return st.commit()


func _semer(nom: String, mesh: ArrayMesh, nombre: int, taille_min: float, taille_max: float, graine: int, reglages: Dictionary) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = nombre
	var rng := RandomNumberGenerator.new()
	rng.seed = graine
	for i in range(nombre):
		var s: float = lerpf(taille_min, taille_max, pow(rng.randf(), 2.2))
		var b: Basis = Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.75, 1.25), s))
		mm.set_instance_transform(i, Transform3D(b, Vector3(rng.randf() * COTE, 0.0, rng.randf() * COTE)))
		mm.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), 1.0))
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("hauteur", sol.tex_hauteur)
	m.set_shader_parameter("regions", sol.tex_regions)
	m.set_shader_parameter("origine", sol.centre)
	m.set_shader_parameter("taille", sol.TAILLE)
	m.set_shader_parameter("bas", sol.BAS)
	m.set_shader_parameter("cote", COTE)
	for cle in reglages:
		m.set_shader_parameter(cle, reglages[cle])
	var mi := MultiMeshInstance3D.new()
	mi.name = nom
	mi.multimesh = mm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# (le shader les déplace : la boîte couvre tout, on ne les élague jamais à tort)
	mi.custom_aabb = AABB(Vector3(-1.0e5, -2000.0, -1.0e5), Vector3(2.0e5, 4000.0, 2.0e5))
	add_child(mi)
	sortes[nom] = [mi, m, nombre]
	_mats.append(m)


func construire(s: Node3D) -> void:
	if not sortes.is_empty() or s == null or not bool(s.pret):
		return
	sol = s
	_shader = load("res://shaders/planete_v222/brins.gdshader")
	_semer("Cailloux", _caillou(), 2600, 0.12, 0.75, 2261, {
		"ou": Vector4(0.55, 1.0, 0.5, 1.0), "ou_centre": 0.9,
		"c_jungle": Color(0.2, 0.13, 0.26), "c_desert": Color(0.62, 0.3, 0.17), "c_glace": Color(0.86, 0.9, 0.96),
		"c_recifs": Color(0.09, 0.08, 0.12), "c_centre": Color(0.46, 0.41, 0.53), "rugueux": 0.85})
	_semer("Touffes", _touffe(), 7000, 0.55, 1.5, 2262, {
		"ou": Vector4(1.0, 0.0, 0.0, 0.0), "ou_centre": 0.5, "vent": 1.0,
		"c_jungle": Color(0.08, 0.5, 0.48), "c_centre": Color(0.62, 0.6, 0.78),
		"lueur": Vector4(0.9, 0.0, 0.0, 0.0), "lueur_centre": 0.12, "rugueux": 0.7})
	_semer("Eclats", _eclat(), 1500, 0.5, 2.2, 2263, {
		"ou": Vector4(0.0, 0.8, 0.75, 0.95), "ou_centre": 0.42,
		"c_desert": Color(1.0, 0.5, 0.8), "c_glace": Color(0.55, 0.85, 1.0), "c_recifs": Color(0.2, 0.9, 1.0),
		"c_centre": Color(0.75, 0.6, 1.0), "lueur": Vector4(0.0, 0.8, 0.5, 1.0), "lueur_centre": 0.6,
		"rugueux": 0.12, "metal": 0.3})
	_semer("Champignons", _champignon(), 2200, 0.6, 2.0, 2264, {
		"ou": Vector4(0.95, 0.0, 0.0, 0.0), "ou_centre": 0.0,
		"c_jungle": Color(0.75, 0.3, 1.0), "lueur": Vector4(1.0, 0.0, 0.0, 0.0), "rugueux": 0.6})


## Rien ne pousse sur les places : [x, z, rayon] (au plus quatre).
func villes(liste: Array) -> void:
	var v := PackedVector4Array()
	# (V252 : neuf ronds : les places des villes, et le quartier de la Glacière à Pogo)
	for i in range(9):
		v.append(liste[i] if i < liste.size() else Vector4(0.0, 0.0, 0.0, 0.0))
	for m in _mats:
		(m as ShaderMaterial).set_shader_parameter("villes", v)


func suivre(p: Vector3) -> void:
	for m in _mats:
		(m as ShaderMaterial).set_shader_parameter("joueur", p)


func regler_nuit(n: float) -> void:
	for m in _mats:
		(m as ShaderMaterial).set_shader_parameter("nuit", n)


## Combien d'exemplaires en tout (pour les essais).
func total() -> int:
	var n: int = 0
	for nom in sortes:
		n += int(sortes[nom][2])
	return n
