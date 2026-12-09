extends "res://scripts/pnj/pnj_azur_v56.gd"
## V257 : un Dignitaire, le peuple des Blobs de Haute-Gelée, l'île qui flotte haut dans le ciel d'Ysmara (le
## croquis B, choisi par l'auteur). Même vie réglée par l'heure que les autres habitants (pnj_azur_v56), mais
## pas de squelette : un corps en goutte, brillant comme un bonbon, de grands yeux à demi fermés (l'air
## entendu), un petit sourire en coin, et ce qu'il porte (fiche « blob ») :
##  - couleur [r, v, b] ; rayon, haut (m) : le gabarit ;
##  - chapeau : « melon », « haut_de_forme », « bonnet_poil » (les gardes), « perruque » (poudrée), « toque »,
##    « casquette », « beret », « tiare », « couronne » (V258 : le roi Gloup XIV), « aucun » ;
##  - paupieres : de 0 (grands ouverts) à 0,7 (l'air très entendu) ;
##  - monocle, noeud (un nœud papillon), fraise (une collerette en boules), medaille (une écharpe et sa
##    médaille), cape, hermine (le col de la cape), hallebarde, lunettes, tablier, sceptre (V258) : vrai ou
##    faux ; accent [r, v, b] : la couleur du nœud, du chapeau ou de la cape ; court : le nom qu'on lui donne
##    pour lui parler (« Sa Majesté »), sinon le titre et le nom.
## Ils ne marchent pas : ils glissent en ondulant, et sautillent quand ils sont pressés. Debout, ils respirent
## (le corps se gonfle un peu) ; quand ils parlent, ils se dandinent. Tous sont des adultes.

const PROFIL := [[0.0, 0.66], [0.04, 0.88], [0.12, 0.98], [0.26, 1.0], [0.42, 0.95], [0.58, 0.84], [0.72, 0.68], [0.84, 0.5], [0.93, 0.3], [0.98, 0.13], [1.0, 0.0]]

static var _goutte: ArrayMesh
static var _boule: SphereMesh
static var _demi: SphereMesh
static var _mats_v257: Dictionary = {}

var _bl: Dictionary = {}
var _R: float = 0.55
var _H: float = 1.1
var _corps_mi: MeshInstance3D
var _peau: StandardMaterial3D
var _t257: float = 0.0
var _ancre: Node3D            # tout le corps et ce qu'il porte : c'est lui qui ondule
var _derniere_pos := Vector3.INF
var _vitesse257: float = 0.0


# =================================================================== les formes

## Le rayon relatif de la goutte à la hauteur t (0 en bas, 1 en haut).
static func rayon_goutte(t: float) -> float:
	for i in range(PROFIL.size() - 1):
		if t <= float(PROFIL[i + 1][0]):
			var u: float = (t - float(PROFIL[i][0])) / (float(PROFIL[i + 1][0]) - float(PROFIL[i][0]))
			return lerpf(float(PROFIL[i][1]), float(PROFIL[i + 1][1]), clampf(u, 0.0, 1.0))
	return 0.0


## Un point de la surface d'une goutte de rayon R, de hauteur H, à la hauteur t, de l'angle a (0 : devant).
static func surface(R: float, H: float, t: float, a: float, dehors: float = 0.0) -> Vector3:
	var r: float = rayon_goutte(t) * R + dehors
	return Vector3(sin(a) * r, t * H, cos(a) * r)


## La goutte (1 m de rayon, 1 m de haut : on l'étire à la pose), lisse, le dessous plat.
static func goutte() -> ArrayMesh:
	if _goutte != null:
		return _goutte
	_goutte = goutte_maille(1.0, 1.0, Color(1, 1, 1), 36, 22)
	return _goutte


## Une goutte dans un maillage à part, ou ajoutée à « st » (déplacée de « o »), d'une couleur.
static func goutte_maille(R: float, H: float, col: Color, n: int = 36, pas: int = 22, st: SurfaceTool = null, o: Vector3 = Vector3.ZERO) -> ArrayMesh:
	var seul: bool = st == null
	if seul:
		st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var anneaux: Array = []
	for j in range(pas + 1):
		var t: float = float(j) / pas
		var ring: Array = []
		for i in range(n + 1):
			var a: float = TAU * float(i) / n
			ring.append(o + Vector3(sin(a) * rayon_goutte(t) * R, t * H, cos(a) * rayon_goutte(t) * R))
		anneaux.append(ring)
	st.set_color(col)
	for j in range(pas):
		for i in range(n):
			var p0: Vector3 = anneaux[j][i]
			var p1: Vector3 = anneaux[j][i + 1]
			var q0: Vector3 = anneaux[j + 1][i]
			var q1: Vector3 = anneaux[j + 1][i + 1]
			# (Godot : les faces de devant tournent dans le sens des aiguilles d'une montre)
			for v in [p0, q0, p1, p1, q0, q1]:
				st.add_vertex(v)
	for i in range(n):
		for v2 in [o, anneaux[0][i], anneaux[0][i + 1]]:
			st.add_vertex(v2)
	if not seul:
		return null
	st.generate_normals()
	return st.commit()


static func boule() -> SphereMesh:
	if _boule == null:
		_boule = SphereMesh.new()
		_boule.radius = 0.5
		_boule.height = 1.0
		_boule.radial_segments = 20
		_boule.rings = 10
	return _boule


static func demi_boule() -> SphereMesh:
	if _demi == null:
		_demi = SphereMesh.new()
		_demi.radius = 0.5
		_demi.height = 0.5
		_demi.is_hemisphere = true
		_demi.radial_segments = 20
		_demi.rings = 6
	return _demi


## Une matière partagée (une par couleur et sorte).
static func mat257(c: Color, rough: float = 0.3, emis: float = 0.0, metal: float = 0.0, verni: bool = false) -> StandardMaterial3D:
	var cle: String = "%s_%.2f_%.2f_%.2f_%s" % [c.to_html(false), rough, emis, metal, str(verni)]
	if _mats_v257.has(cle):
		return _mats_v257[cle]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	if emis > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emis
	if verni:
		m.metallic_specular = 0.8
		m.clearcoat_enabled = true
		m.clearcoat = 1.0
		m.clearcoat_roughness = 0.15
	_mats_v257[cle] = m
	return m


func _c3(v: Variant, defaut: Color) -> Color:
	if v is Array and (v as Array).size() >= 3:
		return Color(float(v[0]), float(v[1]), float(v[2]))
	return defaut


func _piece(parent: Node3D, mesh: Mesh, m: Material, p: Vector3, s: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = p
	mi.scale = s
	mi.rotation_degrees = rot_deg
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _cylindre(parent: Node3D, p: Vector3, haut: float, r_haut: float, r_bas: float, m: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var cy := CylinderMesh.new()
	cy.top_radius = r_haut
	cy.bottom_radius = r_bas
	cy.height = haut
	cy.radial_segments = 16
	cy.rings = 1
	return _piece(parent, cy, m, p, Vector3.ONE, rot_deg)


# =================================================================== le corps

func _build_body() -> void:
	_bl = profile.get("blob", {})
	_R = clampf(float(_bl.get("rayon", 0.55)), 0.35, 1.2)
	_H = clampf(float(_bl.get("haut", 1.1)), 0.7, 2.6)
	model = Node3D.new()
	model.name = "Blob"
	add_child(model)
	anim = null
	skel = null
	_ancre = Node3D.new()
	model.add_child(_ancre)
	var c: Color = _c3(_bl.get("couleur"), Color(0.45, 0.7, 1.0))
	var acc: Color = _c3(_bl.get("accent"), Color(0.12, 0.1, 0.16))
	_peau = StandardMaterial3D.new()
	_peau.albedo_color = c
	_peau.roughness = 0.12
	_peau.metallic_specular = 0.8
	_peau.clearcoat_enabled = true
	_peau.clearcoat = 1.0
	_peau.clearcoat_roughness = 0.15
	_peau.rim_enabled = true
	_peau.rim = 0.25
	_corps_mi = MeshInstance3D.new()
	_corps_mi.mesh = goutte()
	_corps_mi.material_override = _peau
	_corps_mi.scale = Vector3(_R, _H, _R)
	_ancre.add_child(_corps_mi)
	_visage(c)
	_tenue257(c, acc)
	floor_offset = 0.0
	_body = AnimatableBody3D.new()
	_body.name = "Corps_collision"
	_body.collision_layer = 1
	_body.collision_mask = 0
	_body.sync_to_physics = false
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = _R * 0.85
	cap.height = maxf(_H, _R * 2.0)
	cs.shape = cap
	cs.position.y = cap.height * 0.5
	_body.add_child(cs)
	add_child(_body)
	_npc_bodies.append(_body.get_rid())
	bubble = Label3D.new()
	bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bubble.font_size = 38
	bubble.pixel_size = 0.0028
	bubble.outline_size = 12
	bubble.width = 620
	bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble.position = Vector3(0, _H + 0.75, 0)
	bubble.no_depth_test = true
	bubble.visible = false
	add_child(bubble)
	vr_label = Label3D.new()
	vr_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	vr_label.font_size = 40
	vr_label.pixel_size = 0.0024
	vr_label.outline_size = 10
	vr_label.position = Vector3(0, _H + 0.4, 0)
	vr_label.no_depth_test = true
	vr_label.text = "Gâchette droite : parler à " + nom_court257()
	vr_label.visible = false
	add_child(vr_label)


## V258 : « Sa Majesté », « Dame Pectine », « Gélon » : pas seulement le premier mot du nom (avant : « parler
## à Son », « parler à Le »).
func nom_court257() -> String:
	if profile.has("court"):
		return str(profile["court"])
	var mots: PackedStringArray = display_name.split(" ", false)
	if mots.is_empty():
		return "?"
	if mots[0] in ["Le", "La", "Les", "L'"]:
		return mots[mots.size() - 1]
	if mots.size() >= 2 and mots[0] in ["Dame", "Maître", "Capitaine", "Professeur", "Lady", "Son", "Sa"]:
		return mots[0] + " " + mots[1]
	return mots[0]


## Les yeux (blanc, pupille, reflet), les paupières (l'air entendu), le sourire en coin.
func _visage(c: Color) -> void:
	var taille: float = 0.19 * _R / 0.55
	var pau: float = clampf(float(_bl.get("paupieres", 0.4)), 0.0, 0.75)
	var blanc := mat257(Color(0.98, 0.98, 1.0), 0.15)
	var noir := mat257(Color(0.08, 0.06, 0.14), 0.1)
	var reflet := mat257(Color(1, 1, 1), 0.1, 1.5)
	var paup := mat257(c.darkened(0.12), 0.2)
	for s in [-1.0, 1.0]:
		var a: float = s * 0.3
		var p: Vector3 = surface(_R, _H, 0.6, a, -taille * 0.25)
		_piece(_ancre, boule(), blanc, p, Vector3(1, 1.15, 0.7) * taille)
		var pp: Vector3 = p + Vector3(sin(a) * 0.05, -0.1, cos(a)) * taille * 0.42
		_piece(_ancre, boule(), noir, pp, Vector3(0.56, 0.66, 0.4) * taille)
		_piece(_ancre, boule(), reflet, pp + Vector3(0.12, 0.16, 0.2) * taille, Vector3.ONE * taille * 0.18)
		if pau > 0.02:
			_piece(_ancre, demi_boule(), paup, p + Vector3(0, taille * 0.12, taille * 0.04), Vector3(1.1, 1.2, 0.8) * taille, Vector3(-90.0 * (1.0 - pau) + 8.0, rad_to_deg(a), 0))
		if bool(_bl.get("lunettes", false)):
			var verre := mat257(Color(0.85, 0.95, 1.0), 0.05)
			_cylindre(_ancre, p + Vector3(0, 0, taille * 0.55), 0.01, taille * 0.75, taille * 0.75, verre, Vector3(90, rad_to_deg(a), 0))
	var bouche := mat257(Color(0.18, 0.06, 0.12), 0.2)
	for k in range(6):
		var u: float = float(k) / 5.0 * 2.0 - 1.0
		var pb: Vector3 = surface(_R, _H, 0.44 - 0.02 * (1.0 - u * u) + u * 0.012, u * 0.16, 0.0)
		_piece(_ancre, boule(), bouche, pb, Vector3.ONE * 0.04 * _R / 0.55)


## Ce qu'il porte.
func _tenue257(c: Color, acc: Color) -> void:
	var or_m := mat257(Color(1.0, 0.8, 0.3), 0.25, 0.25, 0.9)
	var noir := mat257(Color(0.08, 0.07, 0.1), 0.35)
	var blanc := mat257(Color(0.97, 0.96, 0.94), 0.7)
	var accm := mat257(acc, 0.45)
	var sommet: float = _H * 0.94
	match str(_bl.get("chapeau", "aucun")):
		"melon":
			_cylindre(_ancre, Vector3(0, sommet, 0), 0.03, _R * 0.62, _R * 0.62, accm)
			_piece(_ancre, demi_boule(), accm, Vector3(0, sommet + 0.01, 0), Vector3(_R * 0.72, _R * 0.6, _R * 0.72))
		"haut_de_forme":
			_cylindre(_ancre, Vector3(0, sommet, 0), 0.03, _R * 0.66, _R * 0.66, accm)
			_cylindre(_ancre, Vector3(0, sommet + _R * 0.36, 0), _R * 0.72, _R * 0.36, _R * 0.32, accm)
			_cylindre(_ancre, Vector3(0, sommet + _R * 0.12, 0), _R * 0.1, _R * 0.335, _R * 0.335, mat257(Color(0.7, 0.15, 0.2), 0.5))
		"bonnet_poil":
			var poil := mat257(Color(0.06, 0.05, 0.07), 0.95)
			for k in range(5):
				_piece(_ancre, boule(), poil, Vector3(0.02 * (k % 2), sommet - 0.06 + k * 0.15, -0.01 * k), Vector3(_R * 0.85 - k * 0.04, 0.34, _R * 0.85 - k * 0.04))
		"perruque":
			for k in range(9):
				var a: float = PI * 0.5 + (float(k) / 8.0 - 0.5) * 3.6
				_piece(_ancre, boule(), blanc, Vector3(cos(a) * _R * 0.55, _H * 0.84 - absf(float(k) / 8.0 - 0.5) * 0.4 * _H, sin(a) * _R * 0.55 - 0.08), Vector3.ONE * 0.2 * _R / 0.55)
			_piece(_ancre, boule(), blanc, Vector3(0, _H * 0.98, -0.04), Vector3(_R * 0.85, 0.3, _R * 0.85))
		"toque":
			_cylindre(_ancre, Vector3(0, sommet + 0.08, 0), 0.2, _R * 0.4, _R * 0.38, blanc)
			_piece(_ancre, boule(), blanc, Vector3(0, sommet + 0.25, 0), Vector3(_R * 0.95, 0.3, _R * 0.95))
		"casquette":
			_piece(_ancre, demi_boule(), accm, Vector3(0, sommet - 0.02, 0), Vector3(_R * 0.7, _R * 0.42, _R * 0.7))
			_cylindre(_ancre, surface(_R, _H, 0.93, 0.0, 0.05) + Vector3(0, 0.02, 0.06), 0.015, _R * 0.32, _R * 0.32, accm, Vector3(8, 0, 0))
		"beret":
			_piece(_ancre, boule(), accm, Vector3(0.05, sommet + 0.02, 0), Vector3(_R * 0.95, 0.12, _R * 0.9), Vector3(0, 0, -10))
			_piece(_ancre, boule(), accm, Vector3(0.05, sommet + 0.09, 0), Vector3.ONE * 0.05)
		"couronne":
			# V258 : la couronne du roi (un bandeau d'or, six pointes, des pierres rouges et bleues, du velours)
			var rubis := mat257(Color(0.85, 0.08, 0.2), 0.1, 0.6)
			var saphir := mat257(Color(0.2, 0.4, 0.95), 0.1, 0.6)
			var r: float = _R * 0.42
			var y0: float = _H * 0.9
			_piece(_ancre, demi_boule(), mat257(Color(0.62, 0.06, 0.14), 0.8), Vector3(0, y0, 0), Vector3(r * 1.8, r * 1.3, r * 1.8))
			_cylindre(_ancre, Vector3(0, y0 + r * 0.15, 0), r * 0.32, r * 1.02, r * 0.98, or_m)
			for k in range(6):
				var ac: float = TAU * k / 6.0
				var pc := Vector3(cos(ac) * r, y0 + r * 0.3, sin(ac) * r)
				_cylindre(_ancre, pc + Vector3(0, r * 0.38, 0), r * 0.76, 0.0, r * 0.2, or_m)
				_piece(_ancre, boule(), rubis if k % 2 == 0 else saphir, pc + Vector3(0, r * 0.82, 0), Vector3.ONE * r * 0.24)
			_piece(_ancre, boule(), rubis, Vector3(0, y0 + r * 0.16, r * 1.0), Vector3.ONE * r * 0.3)
			_piece(_ancre, boule(), or_m, Vector3(0, y0 + r * 1.25, 0), Vector3.ONE * r * 0.3)
		"tiare":
			var pierre := mat257(acc, 0.1, 0.4)
			_cylindre(_ancre, Vector3(0, sommet - 0.02, 0), 0.06, _R * 0.42, _R * 0.44, or_m)
			for k in range(5):
				var a2: float = PI * 0.5 + (k - 2) * 0.32
				_piece(_ancre, boule(), pierre, Vector3(cos(a2) * _R * 0.43, sommet + 0.03 + 0.03 * (2 - absi(k - 2)), sin(a2) * _R * 0.43), Vector3.ONE * 0.05)
	if bool(_bl.get("monocle", false)):
		var p3: Vector3 = surface(_R, _H, 0.6, -0.3, 0.02)
		var to := TorusMesh.new()
		to.inner_radius = 0.085 * _R / 0.55
		to.outer_radius = 0.105 * _R / 0.55
		to.rings = 20
		to.ring_segments = 6
		_piece(_ancre, to, or_m, p3, Vector3.ONE, Vector3(90, -17, 0))
		for k in range(4):
			_piece(_ancre, boule(), or_m, p3 + Vector3(-0.03 - 0.02 * k, -0.08 - 0.07 * k, -0.01 * k), Vector3.ONE * 0.018)
	if bool(_bl.get("fraise", false)):
		for k in range(22):
			var af: float = TAU * k / 22.0
			_piece(_ancre, boule(), blanc, Vector3(sin(af) * _R * 0.97, _H * 0.3, cos(af) * _R * 0.97), Vector3(0.13, 0.09, 0.13) * _R / 0.55)
	if bool(_bl.get("noeud", false)):
		var pn: Vector3 = surface(_R, _H, 0.32, 0.0, 0.03)
		for s2 in [-1.0, 1.0]:
			_piece(_ancre, boule(), accm, pn + Vector3(s2 * 0.075, 0, 0), Vector3(0.12, 0.08, 0.05) * _R / 0.55, Vector3(0, 0, s2 * 12))
		_piece(_ancre, boule(), accm, pn, Vector3.ONE * 0.045 * _R / 0.55)
	if bool(_bl.get("tablier", false)):
		var tab := mat257(Color(0.96, 0.94, 0.9), 0.8)
		var pt: Vector3 = surface(_R, _H, 0.18, 0.0, 0.01)
		_piece(_ancre, boule(), tab, pt, Vector3(_R * 1.2, _H * 0.32, 0.06))
	if bool(_bl.get("medaille", false)):
		var ech := mat257(Color(0.95, 0.75, 0.2), 0.4)
		for k in range(12):
			var u2: float = float(k) / 11.0
			_piece(_ancre, boule(), ech, surface(_R, _H, lerpf(0.42, 0.12, u2), lerpf(-0.75, 0.75, u2), 0.0), Vector3(0.13, 0.13, 0.06) * _R / 0.55)
		_cylindre(_ancre, surface(_R, _H, 0.3, -0.12, 0.04), 0.03, 0.12 * _R / 0.55, 0.12 * _R / 0.55, or_m, Vector3(90, 0, 0))
	if bool(_bl.get("cape", false)):
		_cape257(accm)
	if bool(_bl.get("sceptre", false)):
		# V258 : le sceptre du roi (une boule de lumière au bout), tenu par un petit bras de gelée
		_cylindre(_ancre, Vector3(_R * 1.0, _H * 0.62, 0.35), 1.5, 0.035, 0.035, or_m)
		_piece(_ancre, boule(), mat257(Color(0.6, 0.9, 1.0), 0.05, 2.0), Vector3(_R * 1.0, _H * 0.62 + 0.82, 0.35), Vector3.ONE * 0.22)
		_piece(_ancre, boule(), _peau, Vector3(_R * 0.92, _H * 0.4, 0.3), Vector3(0.22, 0.32, 0.22) * _R / 0.55)
	if bool(_bl.get("hallebarde", false)):
		var manche := mat257(Color(0.35, 0.25, 0.2), 0.7)
		_cylindre(_ancre, Vector3(_R * 1.02, _H * 0.75, 0.1), 2.3, 0.02, 0.02, manche)
		_piece(_ancre, demi_boule(), or_m, Vector3(_R * 1.02, _H * 0.75 + 1.05, 0.1), Vector3(0.36, 0.3, 0.05), Vector3(90, 90, 0))
		# (un petit bras de gelée qui la tient)
		_piece(_ancre, boule(), _peau, Vector3(_R * 0.92, _H * 0.38, 0.1), Vector3(0.2, 0.28, 0.2) * _R / 0.55)


## La cape : la moitié arrière d'un cône, des épaules au sol (des boules blanches tachées de noir au col :
## l'hermine, quand la fiche le dit).
func _cape257(m: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n: int = 18
	var haut: float = _H * 0.72
	for i in range(n):
		var a0: float = PI * 0.55 + PI * 0.9 * float(i) / n
		var a1: float = PI * 0.55 + PI * 0.9 * float(i + 1) / n
		var r0: float = rayon_goutte(0.72) * _R + 0.06
		var r1: float = _R * 1.12
		var h0 := Vector3(sin(a0) * r0, haut, cos(a0) * r0)
		var h1 := Vector3(sin(a1) * r0, haut, cos(a1) * r0)
		var b0 := Vector3(sin(a0) * r1, 0.02, cos(a0) * r1)
		var b1 := Vector3(sin(a1) * r1, 0.02, cos(a1) * r1)
		for v in [h0, b0, h1, h1, b0, b1]:
			st.add_vertex(v)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var mc: StandardMaterial3D = (m as StandardMaterial3D).duplicate()
	mc.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = mc
	_ancre.add_child(mi)
	if bool(_bl.get("hermine", false)):
		var blanc := mat257(Color(0.97, 0.96, 0.94), 0.7)
		var noir := mat257(Color(0.08, 0.07, 0.1), 0.35)
		for k in range(13):
			var a2: float = PI * 0.62 + PI * 0.76 * k / 12.0
			var pc: Vector3 = surface(_R, _H, 0.7, a2, 0.1)
			_piece(_ancre, boule(), blanc, pc, Vector3(0.2, 0.17, 0.2) * _R / 0.9)
			if k % 2 == 0:
				_piece(_ancre, boule(), noir, pc + Vector3(0, 0.04, 0) + (pc * Vector3(1, 0, 1)).normalized() * 0.08, Vector3(0.035, 0.07, 0.035))


func _accessories() -> void:
	pass


func _make_prop(_kind: String) -> void:
	pass


func body_height() -> float:
	return _H


## V263 : un Blob « assis » se pose sur le siège (le banc, le fauteuil de l'Opéra), pas dans l'herbe dessous.
func _arrive() -> void:
	super._arrive()
	if pose == "assis" and is_inside_tree():
		_snap_to_floor()


func face_height() -> float:
	return _H * 0.6


func _play(name_anim: String, _blend: float = 0.25, _speed: float = 1.0, _from: float = -1.0) -> void:
	current_anim = name_anim


# =================================================================== la vie du corps

## Il ondule : en glissant, il se tasse et s'étire ; pressé, il sautille ; debout, il respire ; en parlant,
## il se dandine. (Loin du joueur, rien : il dort.)
func _process(delta: float) -> void:
	super._process(delta)
	if _ancre == null or _asleep or not model.visible:
		_derniere_pos = global_position
		return
	_t257 += delta
	var v: float = 0.0
	if _derniere_pos != Vector3.INF and delta > 0.0:
		v = Vector2(global_position.x - _derniere_pos.x, global_position.z - _derniere_pos.z).length() / delta
	_derniere_pos = global_position
	_vitesse257 = lerpf(_vitesse257, minf(v, 6.0), clampf(delta * 8.0, 0.0, 1.0))
	var sx: float = 1.0
	var sy: float = 1.0
	var dy: float = 0.0
	var penche: float = 0.0
	if _vitesse257 > 0.3:
		if _vitesse257 > 2.4:
			# pressé : il sautille
			var ph: float = fmod(_t257 * 3.2, 1.0)
			dy = sin(ph * PI) * 0.22 * _H
			var ecrase: float = 1.0 - smoothstep(0.0, 0.12, ph) + smoothstep(0.88, 1.0, ph)
			sy = 1.0 - 0.18 * ecrase + 0.08 * sin(ph * PI)
		else:
			# il glisse en ondulant
			sy = 1.0 + sin(_t257 * 7.0) * 0.06
			penche = 0.06
	elif state == "parle":
		sy = 1.0 + sin(_t257 * 5.0) * 0.04
		penche = sin(_t257 * 2.6) * 0.07
	elif pose == "danse":
		# V263 : le Grand Tremblement (la fête) : on tremble en mesure, on se balance, on tourne doucement
		sy = 1.0 + sin(_t257 * 6.4) * 0.09
		penche = sin(_t257 * 3.2) * 0.14
		dy = absf(sin(_t257 * 3.2)) * 0.06 * _H
	elif pose == "chanter":
		# V263 : Dame Praline chante (l'Opéra) : elle se gonfle, se balance lentement
		sy = 1.0 + sin(_t257 * 1.9) * 0.07
		penche = sin(_t257 * 1.1) * 0.07
	else:
		sy = 1.0 + sin(_t257 * 1.7 + float(hash(name) % 7)) * 0.025
	sx = 1.0 / sqrt(maxf(sy, 0.5))
	_ancre.scale = Vector3(sx, sy, sx)
	_ancre.position.y = dy
	_ancre.rotation.x = -penche if _vitesse257 > 0.3 else 0.0
	_ancre.rotation.z = penche if (state == "parle" or (_vitesse257 <= 0.3 and pose in ["danse", "chanter"])) else 0.0
	_ancre.rotation.y = fmod(_t257 * 1.3, TAU) if (pose == "danse" and _vitesse257 <= 0.3 and state != "parle") else 0.0
