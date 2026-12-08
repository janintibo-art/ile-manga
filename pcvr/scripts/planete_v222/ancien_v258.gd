extends Node3D
## V258 : un Ancien, dans la salle secrète creusée sous le palais de Haute-Gelée (le croquis C, aimé par
## l'auteur : nacré, un seul grand œil qui voit tout ; il flotte au-dessus d'un halo, des anneaux de lumière
## tournent autour de lui, une lueur tourbillonne dedans). Ils sont cinq : quatre regardent chacun une ville
## d'en bas dans son miroir ; l'Aïeul, le plus vieux (trois lobes empilés, une couronne d'éclats qui flottent),
## veille près du Grand Œil. Ce ne sont pas des habitants comme les autres : ils ne vont nulle part, ils ne
## mangent pas, ils regardent. Quand on s'approche, ils se tournent vers nous ; on peut les écouter.

const Blob = preload("res://scripts/pnj/pnj_blob_v257.gd")
const LUEUR := Color(0.35, 0.95, 1.0)
const NACRE := Color(0.46, 0.4, 0.98)
const FLOTTE := 0.32                 # la hauteur où il flotte, au-dessus de son halo

static var _mats: Dictionary = {}

var id: String = ""
var nom: String = ""
var R: float = 0.6
var H: float = 1.2
var aieul: bool = false
var face := Vector3(0, 0, 1)        # au repos, il regarde par là (son miroir, ou l'escalier)
var corps: Node3D
var anneaux: Array = []             # [nœud, vitesse]
var eclats: Node3D                  # la couronne d'éclats de l'Aïeul
var _t: float = 0.0
var _phase: float = 0.0
var _cap: float = 0.0


static func _mat(c: Color, alpha: float = 1.0, rough: float = 0.3, emis: Color = Color(0, 0, 0), energie: float = 1.0, gelee: bool = false) -> StandardMaterial3D:
	var cle: String = "%s_%.2f_%.2f_%s_%.2f_%s" % [c.to_html(false), alpha, rough, emis.to_html(false), energie, str(gelee)]
	if _mats.has(cle):
		return _mats[cle]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c.r, c.g, c.b, alpha)
	m.roughness = rough
	if alpha < 0.999:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emis != Color(0, 0, 0):
		m.emission_enabled = true
		m.emission = emis
		m.emission_energy_multiplier = energie
	if gelee:
		m.metallic_specular = 0.9
		m.rim_enabled = true
		m.rim = 0.7
		m.rim_tint = 0.3
	_mats[cle] = m
	return m


func _boule(parent: Node3D, p: Vector3, s: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = Blob.boule()
	mi.material_override = m
	mi.position = p
	mi.scale = s
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _goutte(parent: Node3D, r: float, h: float, m: Material, y: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = Blob.goutte()
	mi.material_override = m
	mi.scale = Vector3(r, h, r)
	mi.position.y = y
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _anneau(parent: Node3D, p: Vector3, r: float, ep: float, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var to := TorusMesh.new()
	to.inner_radius = r - ep
	to.outer_radius = r + ep
	to.rings = 40
	to.ring_segments = 8
	mi.mesh = to
	mi.material_override = m
	mi.position = p
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


## d : {id, nom, rayon, haut, aieul}. « vers » : là où il regarde au repos.
func construire(d: Dictionary, vers: Vector3) -> void:
	id = str(d.get("id", ""))
	nom = str(d.get("nom", ""))
	R = float(d.get("rayon", 0.6))
	H = float(d.get("haut", 1.2))
	aieul = bool(d.get("aieul", false))
	name = "Ancien_" + id
	face = vers
	face.y = 0.0
	face = face.normalized() if face.length() > 0.01 else Vector3(0, 0, 1)
	_cap = atan2(face.x, face.z)
	rotation.y = _cap
	_phase = float(hash(id) % 628) / 100.0
	# le halo, sous lui
	var halo := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = R * 0.95
	cy.bottom_radius = R * 0.95
	cy.height = 0.01
	cy.radial_segments = 24
	halo.mesh = cy
	halo.material_override = _mat(LUEUR, 0.35, 0.5, LUEUR, 1.5)
	halo.position.y = 0.03
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(halo)
	corps = Node3D.new()
	corps.position.y = FLOTTE
	add_child(corps)
	if aieul:
		# trois lobes empilés, de plus en plus pâles
		_goutte(corps, R, H * 0.55, _mat(NACRE, 0.72, 0.06, Color(0, 0, 0), 1.0, true))
		_goutte(corps, R * 0.78, H * 0.45, _mat(NACRE.lightened(0.15), 0.72, 0.06, Color(0, 0, 0), 1.0, true), H * 0.42)
		_goutte(corps, R * 0.5, H * 0.3, _mat(NACRE.lightened(0.3), 0.72, 0.06, Color(0, 0, 0), 1.0, true), H * 0.78)
	else:
		_goutte(corps, R, H, _mat(NACRE, 0.72, 0.06, Color(0, 0, 0), 1.0, true))
	# la lueur qui tourbillonne dedans
	for k in range(4):
		var c: Color = LUEUR.lerp(Color(0.8, 0.5, 1.0), k / 3.0)
		_boule(corps, Vector3(sin(k * 1.7) * R * 0.25, H * (0.2 + 0.12 * k), cos(k * 1.7) * R * 0.2 - 0.05), Vector3.ONE * R * (0.5 - 0.07 * k), _mat(c, 0.45, 0.2, c, 1.2))
	# un seul grand œil (celui de l'Aïeul : sur le lobe du milieu)
	var tail: float = 0.34 * R / 0.55
	var po: Vector3 = Blob.surface(R, H, 0.55, 0.0, -tail * 0.25)
	if aieul:
		tail = 0.3 * R / 0.95
		po = Blob.surface(R * 0.78, H * 0.45, 0.45, 0.0, -tail * 0.25) + Vector3(0, H * 0.42, 0)
	_boule(corps, po, Vector3(1.0, 0.9, 0.6) * tail, _mat(Color(0.97, 0.97, 1.0), 1.0, 0.1))
	_boule(corps, po + Vector3(0, 0, tail * 0.26), Vector3(0.62, 0.62, 0.2) * tail, _mat(LUEUR, 1.0, 0.1, LUEUR, 2.2))
	_boule(corps, po + Vector3(0, 0, tail * 0.33), Vector3(0.26, 0.4, 0.12) * tail, _mat(Color(0.05, 0.04, 0.12), 1.0, 0.1))
	_boule(corps, po + Vector3(tail * 0.12, tail * 0.14, tail * 0.36), Vector3.ONE * tail * 0.1, _mat(Color(1, 1, 1), 1.0, 0.1, Color(1, 1, 1), 1.5))
	# les anneaux qui tournent autour (un, deux, trois pour l'Aïeul)
	var nb: int = 3 if aieul else (2 if R > 0.58 else 1)
	for k in range(nb):
		var pivot := Node3D.new()
		pivot.position = Vector3(0, H * (0.4 + 0.16 * k), 0)
		pivot.rotation_degrees = Vector3(18 + 22 * k, 30 * k, -12 + 15 * k)
		corps.add_child(pivot)
		var rr: float = R * (1.2 + 0.12 * k)
		_anneau(pivot, Vector3.ZERO, rr, 0.014, _mat(LUEUR, 0.9, 0.2, LUEUR, 1.6))
		var bille_a: float = 1.0 + k * 2.1
		_boule(pivot, Vector3(cos(bille_a), 0, sin(bille_a)) * rr, Vector3.ONE * 0.07, _mat(Color(1, 1, 1), 1.0, 0.1, LUEUR, 2.0))
		anneaux.append([pivot, (0.35 + 0.2 * k) * (1.0 if k % 2 == 0 else -1.0)])
	if aieul:
		# une couronne d'éclats qui flottent au-dessus de lui
		eclats = Node3D.new()
		eclats.position.y = H + 0.25
		corps.add_child(eclats)
		for k in range(9):
			var a3: float = TAU * k / 9.0
			var ec := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.0
			cm.bottom_radius = 0.07
			cm.height = 0.42
			cm.radial_segments = 6
			ec.mesh = cm
			ec.material_override = _mat(Color(0.9, 0.95, 1.0), 0.85, 0.05, LUEUR, 1.4)
			ec.position = Vector3(cos(a3) * 0.5, 0.1 * sin(a3 * 3.0), sin(a3) * 0.5)
			ec.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			eclats.add_child(ec)


## Il flotte, ses anneaux tournent ; si l'on s'approche, il se tourne vers nous (sinon : vers son miroir).
func tick(delta: float, joueur: Vector3) -> void:
	if corps == null:
		return
	_t += delta
	corps.position.y = FLOTTE + sin(_t * 0.9 + _phase) * 0.08
	for an in anneaux:
		(an[0] as Node3D).rotate_object_local(Vector3.UP, float(an[1]) * delta)
	if eclats != null:
		eclats.rotation.y += delta * 0.3
	var vers: Vector3 = joueur - global_position
	vers.y = 0.0
	var cible: float = _cap
	if vers.length() < 7.0 and vers.length() > 0.2:
		cible = atan2(vers.x, vers.z)
	rotation.y = lerp_angle(rotation.y, cible, clampf(delta * 2.0, 0.0, 1.0))


## Regarde-t-il le joueur (tourné vers lui à moins de 25°) ?
func regarde(joueur: Vector3) -> bool:
	var vers: Vector3 = joueur - global_position
	vers.y = 0.0
	if vers.length() < 0.01:
		return true
	return absf(wrapf(atan2(vers.x, vers.z) - rotation.y, -PI, PI)) < deg_to_rad(25.0)
