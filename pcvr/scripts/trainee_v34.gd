extends Node3D
## V34 : traînée lumineuse derrière la lame (épée, hache) quand on frappe vite.
## Elle suit le repère « Pointe » de l'arme tenue : au PC dans la main du héros, en VR dans
## la main droite.
## V129 : la traînée prend la couleur de l'âme de l'arme (armes_v129.gd) : un voile coloré et
## un fil de lumière vive au bord, lissés en courbe ; elle couvre tout le fil (pas seulement le
## bout) ; toutes les armes en ont une, même le bâton et la Lame du Cœur.
## V221 : avec coups_v221, la traînée est une matière vivante (son « ruban » : un coup de pinceau de lumière,
## un fil vif au bord de la lame, un corps de la couleur de l'arme que le bruit déchire en filets) ; elle dure
## un peu plus, et la lame sème derrière elle une poussière de lumière que l'air emporte. Sans ce module : le
## voile d'avant.

const Armes := preload("res://scripts/armes_v129.gd")
const LIFE: float = 0.24
const LIFE_V221: float = 0.36
const MIN_SPEED: float = 3.2

var main: Node
var _mesh: ImmediateMesh
var _points: Array = []          # [pointe, base, âge]
var _prev_tip: Vector3 = Vector3.INF
var _mat: StandardMaterial3D
var _mi: MeshInstance3D
var _mat221: ShaderMaterial
var _teinte221: String = "?"
var _jet: GPUParticles3D                # V221 : la poussière que sème la lame
var _jet_genre: String = ""
var _jet_fin: int = 0                    # V221 : quand le jet s'est tu (on le libère peu après)
var semees: int = 0                     # (pour les essais : combien d'images la lame a semé)


func setup(main_node: Node) -> void:
	main = main_node
	_mesh = ImmediateMesh.new()
	var mi := MeshInstance3D.new()
	mi.name = "Trainee_lame"
	mi.mesh = _mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mat = StandardMaterial3D.new()
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.vertex_color_use_as_albedo = true
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat.no_depth_test = false
	mi.material_override = _mat
	add_child(mi)
	_mi = mi


func _item() -> String:
	return str(main.inventory_v28.equipped) if main.inventory_v28 != null else ""


func _holder() -> Node3D:
	if main.inventory_v28 == null or not Armes.has(_item()):
		return null
	if main.xr_active:
		return main.right_hand.get_node_or_null("Arme_VR_v28") as Node3D
	return main.hero_v28.sword_holder if main.hero_v28 != null else null


## V221 : le module des coups est-il là (et la magie de la V219, dont il se sert) ?
func _neuf() -> Node:
	var cp: Node = main.get("coups_v221") if main != null else null
	return cp if cp != null and is_instance_valid(cp) and cp.has_method("pret") and bool(cp.pret()) else null


func _vie() -> float:
	return LIFE_V221 if _neuf() != null else LIFE


## V221 : la poussière de la lame — fine, nombreuse, éparpillée autour du fil (jamais un chapelet de points).
func _regles(mg: Node, genre: String, c: Color, c2: Color) -> ParticleProcessMaterial:
	return mg._proc("trainee_poussiere:" + genre, {"v0": 0.2, "v1": 1.4, "frein": 1.6, "poids": Vector3(0, -0.5, 0), "s0": 0.02, "s1": 0.065,
		"rayon": 0.17, "hasard": 0.6, "tourbillon": 3.2, "grain": 0.9, "emprise": 0.55,
		"couleurs": [Color(c2.r, c2.g, c2.b, 1), Color(c.r, c.g, c.b, 1), Color(c.r, c.g, c.b, 0)]})


## V221 : la lame sème une poussière de lumière pendant qu'elle frappe (un seul jet, qui la suit).
func _semer(oui: bool, at: Vector3) -> void:
	var cp: Node = _neuf()
	if not oui or cp == null:
		if _jet != null and is_instance_valid(_jet):
			if _jet.emitting:
				_jet.emitting = false
				_jet_fin = Time.get_ticks_msec()
			elif Time.get_ticks_msec() - _jet_fin > 1500:
				# (ses dernières poussières ont fini leur vie : il ne reste rien derrière la lame)
				_jet.queue_free()
				_jet = null
		return
	var mg: Node = main.get("magie_v219")
	var a: Dictionary = Armes.ame(_item())
	var c: Color = a["c"]
	var c2: Color = a["c2"]
	var genre: String = str(a["genre"]) + ":" + _item()
	if _jet == null or not is_instance_valid(_jet):
		_jet_genre = genre
		_jet = mg._gerbe(at, {"n": 110, "vie": 0.55, "continu": true, "portee": 6.0,
			"proc": _regles(mg, genre, c, c2), "mat": mg._mat_braise()})
		_jet.name = "Poussiere_de_lame"
	elif genre != _jet_genre:
		_jet_genre = genre
		_jet.process_material = _regles(mg, genre, c, c2)
	_jet.global_position = at
	_jet.emitting = true
	semees += 1


func _process(delta: float) -> void:
	if main == null:
		return
	var vie: float = _vie()
	for p in _points:
		p[2] = float(p[2]) + delta
	while not _points.is_empty() and float(_points[0][2]) > vie:
		_points.pop_front()
	var seme: bool = false
	var holder: Node3D = _holder()
	if holder != null and is_instance_valid(holder):
		var tip_node: Node3D = holder.find_child("Pointe", true, false) as Node3D
		if tip_node != null:
			var tip: Vector3 = tip_node.global_position
			var model: Node3D = tip_node.get_parent() as Node3D
			var fil: Array = Armes.FILS.get(_item(), [0.1, 0.8, 0.0])
			var base: Vector3 = model.to_global(Vector3(float(fil[2]) * 0.1, float(fil[0]), 0.0)) if model != null else holder.global_position.lerp(tip, 0.35)
			var speed: float = 0.0 if _prev_tip == Vector3.INF else tip.distance_to(_prev_tip) / maxf(delta, 0.001)
			_prev_tip = tip
			var striking: bool = speed > MIN_SPEED and (main.xr_active or main.hero_v28.state == "attaque")
			if striking:
				_points.append([tip, base, 0.0])
				seme = true
				_semer(true, tip.lerp(base, 0.3))
	else:
		_prev_tip = Vector3.INF
	if not seme:
		_semer(false, Vector3.ZERO)
	_draw()


## Points lissés (Catmull-Rom) entre les échantillons : la traînée suit un bel arc.
func _smooth() -> Array:
	var out: Array = []
	var n: int = _points.size()
	for i in range(n - 1):
		var p0: Array = _points[maxi(i - 1, 0)]
		var p1: Array = _points[i]
		var p2: Array = _points[i + 1]
		var p3: Array = _points[mini(i + 2, n - 1)]
		for k in range(3):
			var t: float = k / 3.0
			var tip: Vector3 = _cr(p0[0], p1[0], p2[0], p3[0], t)
			var base: Vector3 = _cr(p0[1], p1[1], p2[1], p3[1], t)
			out.append([tip, base, lerpf(float(p1[2]), float(p2[2]), t)])
	out.append(_points[n - 1])
	return out


func _cr(a: Vector3, b: Vector3, c: Vector3, d: Vector3, t: float) -> Vector3:
	var t2: float = t * t
	var t3: float = t2 * t
	return 0.5 * ((2.0 * b) + (-a + c) * t + (2.0 * a - 5.0 * b + 4.0 * c - d) * t2 + (-a + 3.0 * b - 3.0 * c + d) * t3)


func _draw() -> void:
	_mesh.clear_surfaces()
	if _points.size() < 2:
		return
	var a: Dictionary = Armes.ame(_item())
	var col: Color = a["c"]
	var core: Color = a["c2"]
	var pts: Array = _smooth()
	var cp: Node = _neuf()
	if cp != null:
		# V221 : la matière vivante ; l'âge et la largeur passent par les UV
		if _mat221 == null:
			# (2 : la forme « traînée » du ruban ; elle reste légère, surtout dans le casque où elle passe
			# devant les yeux : on voit l'ennemi au travers)
			_mat221 = cp.matiere(2, col, core, {"force": 0.6 if main.xr_active else 0.8})
			_teinte221 = _item()
		elif _teinte221 != _item():
			_teinte221 = _item()
			cp.teinter(_mat221, col, core)
		_mi.material_override = _mat221
		_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for p in pts:
			var age: float = clampf(float(p[2]) / LIFE_V221, 0.0, 1.0)
			_mesh.surface_set_uv(Vector2(age, 0.0))
			_mesh.surface_add_vertex(p[0])
			_mesh.surface_set_uv(Vector2(age, 1.0))
			_mesh.surface_add_vertex(p[1])
		_mesh.surface_end()
		return
	_mi.material_override = _mat
	# le voile coloré, de la base au bout
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for p in pts:
		var f: float = clampf(1.0 - float(p[2]) / LIFE, 0.0, 1.0)
		_mesh.surface_set_color(Color(col.r, col.g, col.b, f * f * 0.6))
		_mesh.surface_add_vertex(p[0])
		_mesh.surface_set_color(Color(col.r, col.g, col.b, 0.0))
		_mesh.surface_add_vertex(p[1])
	_mesh.surface_end()
	# le fil de lumière vive, tout au bord
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for p in pts:
		var f2: float = clampf(1.0 - float(p[2]) / LIFE, 0.0, 1.0)
		var tip: Vector3 = p[0]
		var base: Vector3 = p[1]
		_mesh.surface_set_color(Color(core.r, core.g, core.b, f2 * f2 * 0.95))
		_mesh.surface_add_vertex(tip)
		_mesh.surface_set_color(Color(core.r, core.g, core.b, 0.0))
		_mesh.surface_add_vertex(tip.lerp(base, 0.16))
	_mesh.surface_end()
