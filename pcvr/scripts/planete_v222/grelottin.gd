extends Node3D
## V252 : un Grelottin. Une boule de neige vivante, haute comme un genou : deux grands yeux qui luisent dans
## le noir, un sourire trop large et deux petits crocs de glace, des moufles bleues, trois pointes de givre
## sur la tête (ils imitent les crêtes des Givrés) et, de travers, un bonnet volé. Les Grelottins vivent dans
## la Glacière, sous Pogo-les-Glaces : ils ont tout chamboulé là-dessous (les caisses, les blocs de glace)
## et ils gloussent.
## Ici, le guetteur : derrière la grille prise dans la glace, il se cache derrière le gros glaçon ; quand on
## approche, il sort la tête (de côté ou par-dessus), nous regarde, glousse et se recache. Trop près, il ne
## sort plus.

const BLANC := Color(0.93, 0.96, 1.0)
const MOUFLE := Color(0.35, 0.62, 0.95)

var corps: Node3D                 # ce qui bouge (penché, écrasé, étiré)
var _yeux: Array = []             # les pupilles (elles suivent le joueur)
var _moufles: Array = []          # V253 : les deux moufles (on les croise pour bouder)
var _sourcils: Array = []
var _bouche: MeshInstance3D
var _bonnet: Node3D
var _xf: Transform3D              # le repère de la Glacière (u : de côté, n : vers la place)
var _g: float = 0.0               # la grille (b)
var _etat: String = "cache"       # cache, sort, regarde, rentre
var _t: float = 0.0
var _attente: float = 2.0
var _par_dessus: bool = false
var _horloge: float = 0.0
var _rires: int = 0
var vu: int = 0                   # combien de fois il s'est montré (pour les essais)
var main: Node


func construire(bonnet: Color) -> void:
	name = "Grelottin"
	corps = Node3D.new()
	add_child(corps)
	var neige: StandardMaterial3D = _mat(BLANC, 0.95)
	# le corps : une boule de neige un peu écrasée, quelques mottes collées
	_piece(_sphere(0.32), neige, Vector3(0, 0.3, 0), Vector3(1.0, 0.92, 1.0))
	for i in range(5):
		var a: float = TAU * i / 5.0 + 0.4
		_piece(_sphere(0.1), neige, Vector3(cos(a) * 0.27, 0.18 + 0.05 * (i % 2), sin(a) * 0.27), Vector3.ONE)
	# les yeux : grands, blancs, des pupilles noires avec un reflet ; ils luisent un peu dans le noir
	var blanc_oeil: StandardMaterial3D = _mat(Color(1, 1, 1), 0.3, Color(0.75, 0.9, 1.0), 0.7)
	var noir: StandardMaterial3D = _mat(Color(0.03, 0.03, 0.05), 0.2)
	var reflet: StandardMaterial3D = _mat(Color(1, 1, 1), 0.1, Color(1, 1, 1), 1.5)
	for s in [-1.0, 1.0]:
		var o: Vector3 = Vector3(s * 0.11, 0.4, 0.25)
		_piece(_sphere(0.095), blanc_oeil, o, Vector3(1.0, 1.15, 0.7))
		var p: MeshInstance3D = _piece(_sphere(0.05), noir, o + Vector3(0, -0.01, 0.055), Vector3(1.0, 1.15, 0.6))
		_yeux.append([p, o + Vector3(0, -0.01, 0.055)])
		_piece(_sphere(0.016), reflet, o + Vector3(s * -0.02, 0.03, 0.085), Vector3.ONE)
		# un sourcil de travers : il prépare un mauvais coup
		var sc: MeshInstance3D = _piece(_boite(Vector3(0.11, 0.022, 0.03)), _mat(Color(0.2, 0.32, 0.55), 0.8), o + Vector3(0, 0.13, 0.03), Vector3.ONE)
		sc.rotation.z = s * -0.35
		_sourcils.append(sc)
	# le sourire, trop large ; deux crocs de glace ; des joues roses
	_bouche = _piece(_sphere(0.13), noir, Vector3(0, 0.22, 0.27), Vector3(1.0, 0.32, 0.3))
	var croc: StandardMaterial3D = _mat(Color(0.88, 0.96, 1.0), 0.15, Color(0.6, 0.85, 1.0), 0.4)
	for s2 in [-1.0, 1.0]:
		var c: MeshInstance3D = _piece(_cone(0.022, 0.06), croc, Vector3(s2 * 0.055, 0.2, 0.3), Vector3.ONE)
		c.rotation.x = PI
		_piece(_sphere(0.045), _mat(Color(1.0, 0.6, 0.68), 0.9), Vector3(s2 * 0.2, 0.27, 0.22), Vector3(1.0, 0.6, 0.4))
	# les moufles, les pieds
	var bleu: StandardMaterial3D = _mat(MOUFLE, 0.9)
	for s3 in [-1.0, 1.0]:
		_moufles.append(_piece(_sphere(0.08), bleu, Vector3(s3 * 0.33, 0.26, 0.06), Vector3(0.9, 1.1, 0.9)))
		_piece(_sphere(0.03), bleu, Vector3(s3 * 0.37, 0.32, 0.1), Vector3.ONE)
		_piece(_sphere(0.09), bleu, Vector3(s3 * 0.13, 0.03, 0.06), Vector3(1.0, 0.45, 1.4))
	# trois pointes de givre sur la tête, et le bonnet volé, de travers
	var givre: StandardMaterial3D = _mat(Color(0.7, 0.88, 1.0), 0.15, Color(0.5, 0.8, 1.0), 0.5)
	for k in range(3):
		var g: MeshInstance3D = _piece(_cone(0.04, 0.16 - absf(k - 1) * 0.04), givre, Vector3(0.06 * (k - 1) - 0.05, 0.6, -0.06 + 0.04 * (k - 1)), Vector3.ONE)
		g.rotation.z = (k - 1) * -0.3
	var b := Node3D.new()
	corps.add_child(b)
	_bonnet = b
	b.position = Vector3(0.1, 0.55, 0.02)
	b.rotation = Vector3(0.15, 0, -0.45)
	var laine: StandardMaterial3D = _mat(bonnet, 0.95)
	var cap := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.17
	sm.height = 0.34
	sm.is_hemisphere = true
	sm.radial_segments = 12
	sm.rings = 4
	cap.mesh = sm
	cap.material_override = laine
	b.add_child(cap)
	var bord := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.15
	tm.outer_radius = 0.2
	tm.rings = 12
	tm.ring_segments = 5
	bord.mesh = tm
	bord.material_override = _mat(bonnet.lightened(0.45), 0.95)
	b.add_child(bord)
	var pompon := MeshInstance3D.new()
	pompon.mesh = _sphere(0.06)
	pompon.material_override = _mat(Color(0.97, 0.97, 0.97), 1.0)
	pompon.position = Vector3(0, 0.19, 0)
	b.add_child(pompon)
	for mi in find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## V253 : il boude (après le « pouf ») : assis, les moufles croisées devant lui, les sourcils froncés, la
## bouche en cul-de-poule, un petit nuage gris au-dessus de la tête.
func bouder() -> void:
	if corps == null:
		return
	corps.scale = Vector3(1.05, 0.86, 1.05)
	for i in range(_moufles.size()):
		var m: MeshInstance3D = _moufles[i]
		m.position = Vector3(-0.07 + i * 0.14, 0.17, 0.29)
	for k in range(_sourcils.size()):
		(_sourcils[k] as MeshInstance3D).rotation.z = (-1.0 if k == 0 else 1.0) * -0.7
		(_sourcils[k] as MeshInstance3D).position.y -= 0.02
	if _bouche != null:
		_bouche.scale = Vector3(0.32, 0.3, 0.3)
		_bouche.position = Vector3(0, 0.2, 0.3)
	var gris: StandardMaterial3D = _mat(Color(0.45, 0.47, 0.52), 1.0)
	for k2 in range(4):
		var nu := MeshInstance3D.new()
		nu.mesh = _sphere(0.07 + 0.02 * (k2 % 2))
		nu.material_override = gris
		nu.position = Vector3(-0.1 + k2 * 0.07, 0.98 + 0.03 * (k2 % 2), -0.02)
		nu.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		nu.name = "Nuage_bouderie"
		corps.add_child(nu)


## V254 : Gros-Grelot, le chef des Grelottins : pas de bonnet volé (il a mieux) ; une couronne de cuillères
## tordues, une écharpe rouge, et au cou, sur un ruban, un gros grelot d'or qui tinte quand il bouge.
func parer_chef() -> void:
	if corps == null:
		return
	if _bonnet != null:
		_bonnet.visible = false
	var argent: StandardMaterial3D = _mat(Color(0.82, 0.84, 0.88), 0.25)
	argent.metallic = 0.85
	for k in range(9):
		var a: float = TAU * k / 9.0
		var cu: MeshInstance3D = _piece(_boite(Vector3(0.025, 0.13, 0.012)), argent, Vector3(cos(a) * 0.15, 0.68, sin(a) * 0.15), Vector3.ONE)
		cu.rotation = Vector3(0.0, -a, 0.2 * sin(k * 1.7))
		_piece(_sphere(0.024), argent, Vector3(cos(a) * 0.15, 0.76, sin(a) * 0.15), Vector3(1.0, 1.4, 0.5))
	var anneau := TorusMesh.new()
	anneau.inner_radius = 0.13
	anneau.outer_radius = 0.17
	anneau.rings = 16
	anneau.ring_segments = 5
	_piece(anneau, argent, Vector3(0, 0.62, 0), Vector3(1.0, 0.5, 1.0))
	var rouge: StandardMaterial3D = _mat(Color(0.78, 0.1, 0.12), 0.9)
	var echarpe := TorusMesh.new()
	echarpe.inner_radius = 0.26
	echarpe.outer_radius = 0.33
	echarpe.rings = 18
	echarpe.ring_segments = 6
	_piece(echarpe, rouge, Vector3(0, 0.14, 0), Vector3(1.0, 0.7, 1.0))
	var pan: MeshInstance3D = _piece(_boite(Vector3(0.08, 0.2, 0.025)), rouge, Vector3(0.16, 0.04, 0.28), Vector3.ONE)
	pan.rotation.z = 0.25
	var or_: StandardMaterial3D = _mat(Color(1.0, 0.78, 0.25), 0.25, Color(1.0, 0.7, 0.2), 0.25)
	or_.metallic = 0.9
	_piece(_sphere(0.075), or_, Vector3(0, 0.07, 0.34), Vector3.ONE)
	_piece(_boite(Vector3(0.08, 0.012, 0.02)), _mat(Color(0.1, 0.07, 0.03), 0.6), Vector3(0, 0.05, 0.41), Vector3.ONE)
	_piece(_sphere(0.012), or_, Vector3(0, 0.15, 0.33), Vector3.ONE)


## V254 : endormi (sur son trône, avant qu'on arrive) : les yeux fermés, deux petits traits.
func endormir() -> void:
	for e in _yeux:
		(e[0] as MeshInstance3D).visible = false
	for mi in corps.get_children():
		if mi is MeshInstance3D and (mi as MeshInstance3D).mesh is SphereMesh and absf((mi as MeshInstance3D).position.z - 0.25) < 0.01 and (mi as MeshInstance3D).position.y > 0.35:
			(mi as MeshInstance3D).scale = Vector3(1.0, 0.18, 0.7)
	if _bouche != null:
		_bouche.scale = Vector3(0.5, 0.18, 0.3)


func _mat(c: Color, rough: float, em: Color = Color(0, 0, 0), force: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	if force > 0.0:
		m.emission_enabled = true
		m.emission = em
		m.emission_energy_multiplier = force
	return m


func _sphere(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 12
	s.rings = 6
	return s


func _cone(r: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = 0.0
	c.bottom_radius = r
	c.height = h
	c.radial_segments = 6
	c.rings = 1
	return c


func _boite(t: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = t
	return b


func _piece(m: Mesh, mat: Material, at: Vector3, sc: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	mi.position = at
	mi.scale = sc
	corps.add_child(mi)
	return mi


# =================================================================== le guetteur de la grille

## Derrière la grille (xf : le repère de la Glacière, g : où est la grille), une petite lumière bleue
## (sans elle, on ne le verrait pas dans le noir).
func guetter(m: Node, xf: Transform3D, g: float) -> void:
	main = m
	_xf = xf
	_g = g
	global_transform = Transform3D(xf.basis, _ou(0.95, 0.0))
	var l := OmniLight3D.new()
	l.light_color = Color(0.5, 0.75, 1.0)
	l.omni_range = 4.5
	l.light_energy = 0.7
	l.shadow_enabled = false
	l.name = "Lueur_glaciere"
	get_parent().add_child.call_deferred(l)
	l.set_deferred("global_position", xf * Vector3(0, 2.4, g - 0.9))


## Où il est, dans le repère de la Glacière : « a » de côté, « dy » en hauteur (à 60 cm derrière la grille).
func _ou(a: float, dy: float) -> Vector3:
	var p: Vector3 = _xf * Vector3(a, 0.0, _g - 0.6)
	return p + Vector3(0, dy, 0)


func tick(delta: float, joueur: Vector3) -> void:
	_horloge += delta
	var grille: Vector3 = _xf * Vector3(0, 0, _g)
	var d: float = Vector2(joueur.x - grille.x, joueur.z - grille.z).length()
	var devant: bool = (_xf.basis.inverse() * (joueur - grille)).z > 0.0
	var proche: bool = devant and d < 15.0
	_t += delta
	var a: float = 0.95
	var dy: float = 0.0
	match _etat:
		"cache":
			if proche and d > 3.2:
				_attente -= delta
				if _attente <= 0.0:
					_etat = "sort"
					_t = 0.0
					_par_dessus = randf() < 0.4
		"sort":
			var f: float = clampf(_t / 0.35, 0.0, 1.0)
			if _par_dessus:
				dy = f * 1.45
			else:
				a = lerpf(0.95, -0.35, f)
			if f >= 1.0:
				_etat = "regarde"
				_t = 0.0
				vu += 1
				_glousser()
		"regarde":
			if _par_dessus:
				dy = 1.45 + sin(_horloge * 9.0) * 0.04
			else:
				a = -0.35
			if _t > 2.2 or not proche or d < 3.0:
				_etat = "rentre"
				_t = 0.0
		"rentre":
			var f2: float = clampf(_t / 0.25, 0.0, 1.0)
			if _par_dessus:
				dy = (1.0 - f2) * 1.45
			else:
				a = lerpf(-0.35, 0.95, f2)
			if f2 >= 1.0:
				_etat = "cache"
				_attente = randf_range(2.5, 6.0)
	global_transform = Transform3D(_xf.basis, _ou(a, dy))
	# il se dandine, s'écrase et s'étire, se penche pour regarder
	var en_vue: bool = _etat != "cache"
	var rebond: float = absf(sin(_horloge * (7.0 if en_vue else 2.5)))
	corps.scale = Vector3(1.0 + 0.06 * (1.0 - rebond), 1.0 - 0.06 * (1.0 - rebond) + 0.04 * rebond, 1.0 + 0.06 * (1.0 - rebond))
	corps.rotation.z = (sin(_horloge * 3.1) * 0.12) if en_vue else 0.0
	corps.position.y = rebond * (0.05 if en_vue else 0.015)
	# les pupilles suivent le joueur
	var vers: Vector3 = global_transform.basis.inverse() * (joueur - global_position)
	vers.y = 0.0
	var dx: float = clampf(vers.x * 0.02, -0.03, 0.03)
	for e in _yeux:
		(e[0] as MeshInstance3D).position = (e[1] as Vector3) + Vector3(dx, 0, 0)


func _glousser() -> void:
	_rires += 1
	if main != null and main.has_method("sfx"):
		main.sfx("grelottin_rire", global_position + Vector3(0, 0.4, 0))
