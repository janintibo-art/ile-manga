extends "res://scripts/pnj/pnj_braise_v70.gd"
## V270 : un Ondin de Maréa, le peuple de la mer. Même vie réglée par l'heure que les autres habitants. Leur
## corps : celui d'un aventurier de Montjoie (clé « corps »), à la peau de la fiche (« teinte » : des teintes
## de la mer, gris perle, bleu ardoise, vert d'eau) et aux cheveux de la fiche (couleur d'algue ou d'écume).
## Et ce qui fait un Ondin (fiche « ondin ») :
##  - nageoires : la couleur des nageoires qui sortent derrière les oreilles [r, v, b] ;
##  - forme : « eventail » (un demi-cercle de rayons), « pointe » (deux longs rayons vers l'arrière) ;
##  - taille_nageoires : leur taille (1 : un empan de main) ;
##  - ouies : les trois fentes de chaque côté du cou (vrai au départ) ;
##  - taille : le gabarit.
## Tous sont des adultes.

static var _maillages: Dictionary = {}

var _on: Dictionary = {}
var _on_k: float = 1.0
var _on_mat: StandardMaterial3D


func setup_azur(manager: Node, data: Dictionary) -> void:
	_on = data.get("ondin", {})
	_on_k = clampf(float(_on.get("taille", 1.0)), 0.9, 1.12)
	if model != null:
		model.scale = model.scale * _on_k
	super.setup_azur(manager, data)
	if skel != null:
		_nageoires()
		_ouies()


func body_height() -> float:
	return super.body_height() * _on_k


func face_height() -> float:
	return super.face_height() * _on_k


## Une nageoire : une membrane en éventail, tendue entre des rayons ; son pied à l'origine, elle part vers
## l'arrière (-z) et vers le haut (+y), dans le plan x = 0 ; 1 m de rayon (on la réduit à la pose). Du sombre
## au pied au clair au bord (les couleurs de sommet) ; les rayons, en relief, plus sombres.
static func nageoire(forme: String) -> ArrayMesh:
	if _maillages.has(forme):
		return _maillages[forme]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n: int = 6
	var a0: float = -0.15
	var a1: float = 1.35 if forme == "eventail" else 0.75
	var bord: Array = []
	for i in range(n * 2 + 1):
		var t: float = float(i) / (n * 2)
		var a: float = lerpf(a0, a1, t)
		# les rayons (i pair) vont jusqu'au bord ; la membrane, entre deux, se creuse un peu
		var r: float = 1.0 if i % 2 == 0 else 0.84
		if forme == "pointe":
			r *= lerpf(1.25, 0.7, t)
		bord.append(Vector3(0.0, sin(a) * r, -cos(a) * r))
	var pied := Vector3.ZERO
	var c_pied := Color(0.55, 0.55, 0.55)
	for i2 in range(bord.size() - 1):
		var p0: Vector3 = bord[i2]
		var p1: Vector3 = bord[i2 + 1]
		var c0 := Color(1.0, 1.0, 1.0) if i2 % 2 == 1 else Color(0.82, 0.82, 0.82)
		var c1 := Color(1.0, 1.0, 1.0) if (i2 + 1) % 2 == 1 else Color(0.82, 0.82, 0.82)
		# une légère courbure : le milieu de la membrane bombe vers l'extérieur (+x)
		var m0: Vector3 = p0 * 0.55 + Vector3(0.08, 0, 0)
		var m1: Vector3 = p1 * 0.55 + Vector3(0.08, 0, 0)
		var cm := Color(0.75, 0.75, 0.75)
		for tri in [[pied, c_pied, m0, cm, m1, cm], [m0, cm, p0, c0, p1, c1], [m0, cm, p1, c1, m1, cm]]:
			st.set_color(tri[1])
			st.add_vertex(tri[0])
			st.set_color(tri[3])
			st.add_vertex(tri[2])
			st.set_color(tri[5])
			st.add_vertex(tri[4])
	# les rayons : un petit relief sur chaque rayon (une arête de chaque côté)
	for i3 in range(0, bord.size(), 2):
		var q: Vector3 = bord[i3]
		var e := Vector3(0.025, 0, 0)
		var cr := Color(0.4, 0.4, 0.4)
		for tri2 in [[pied + e, q * 0.98 + e * 0.4, q * 0.98 - e * 0.4], [pied - e, q * 0.98 - e * 0.4, q * 0.98 + e * 0.4]]:
			for v in tri2:
				st.set_color(cr)
				st.add_vertex(v)
	st.generate_normals()
	var am: ArrayMesh = st.commit()
	_maillages[forme] = am
	return am


func _mat_nageoire() -> StandardMaterial3D:
	if _on_mat == null:
		_on_mat = StandardMaterial3D.new()
		_on_mat.vertex_color_use_as_albedo = true
		_on_mat.albedo_color = _c(_on.get("nageoires"), Color(0.45, 0.62, 0.66))
		_on_mat.roughness = 0.35
		_on_mat.metallic_specular = 0.7
		_on_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_on_mat.rim_enabled = true
		_on_mat.rim = 0.35
		_on_mat.rim_tint = 0.6
	return _on_mat


## Les nageoires, derrière les oreilles, un peu écartées de la tête.
func _nageoires() -> void:
	var hb: Dictionary = _head_box()
	var k: float = float(hb["k"])
	var cote: float = float(hb["cote"])
	var av: float = float(hb["avant"])
	var ar: float = float(hb["arriere"])
	var ey: Array = _tete64.get("yeux", [0.0, 0.04, 0.07]) if not _tete64.is_empty() else [0.0, 0.1, 0.18]
	var forme: String = str(_on.get("forme", "eventail"))
	var s: float = clampf(float(_on.get("taille_nageoires", 1.0)), 0.6, 1.5) * 0.062 * k
	var holder := Node3D.new()
	holder.name = "Nageoires_ondin"
	for sx in [1.0, -1.0]:
		var mi := MeshInstance3D.new()
		mi.mesh = nageoire(forme)
		mi.material_override = _mat_nageoire()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# le pied : sur le côté du crâne, à hauteur des yeux, un peu en arrière du milieu de la tête
		var pied := Vector3(sx * cote * 0.97, float(ey[1]) - 0.005 * k, lerpf(av, ar, 0.55))
		# écartée de la tête (tournée vers l'extérieur), un peu couchée vers l'arrière
		var b := Basis(Vector3.UP, sx * 0.32) * Basis(Vector3.FORWARD, sx * -0.2)
		mi.transform = Transform3D(b.scaled(Vector3(s * sx, s, s)), pied)
		holder.add_child(mi)
	_attach_raw_head(holder)


## Les ouïes : trois fentes de chaque côté du cou, un peu plus sombres que la peau.
func _ouies() -> void:
	if not bool(_on.get("ouies", true)):
		return
	if skel == null or skel.find_bone("neck") < 0:
		return
	var look: Dictionary = profile.get("look64", {}) if profile.get("look64") is Dictionary else {}
	var peau: Color = _c(look.get("peau"), Color(0.6, 0.66, 0.7))
	var m := StandardMaterial3D.new()
	m.albedo_color = peau.darkened(0.45)
	m.roughness = 0.6
	var holder := Node3D.new()
	holder.name = "Ouies_ondin"
	var hb: Dictionary = _head_box()
	var k: float = float(hb["k"])
	var r: float = float(hb["cote"]) * 0.62
	for sx in [1.0, -1.0]:
		for i in range(3):
			var mi := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.003, 0.004, 0.028) * k
			mi.mesh = bm
			mi.material_override = m
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.position = Vector3(sx * r, (0.035 + 0.012 * i) * k, -0.004 * k)
			mi.rotation = Vector3(0.0, 0.0, sx * 0.25)
			holder.add_child(mi)
	_attach("neck", Vector3.ZERO, holder, Vector3.ZERO, true)
