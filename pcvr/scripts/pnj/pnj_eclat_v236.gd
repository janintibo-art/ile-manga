extends "res://scripts/pnj/pnj_braise_v70.gd"
## V236 : un Éclat de Vertige, le peuple des aventuriers des récifs du vide (Ysmara). Même vie réglée par
## l'heure que les autres habitants. Leur corps : celui d'un aventurier de Montjoie (clé « corps »), à la
## peau de basalte (fiche « teinte »), aux yeux qui luisent (fiche « demon », la lueur : la couleur de leur
## cristal). Et ce qui fait un Éclat (fiche « eclat ») :
##  - cristal : la couleur de ses cristaux [r, v, b] ;
##  - crete : la forme de ce qui pousse sur son crâne à la place des cheveux : « crete » (une rangée du
##    front à la nuque), « couronne » (un cercle), « touffe » (un bouquet vers l'arrière), « pics » (trois
##    grands), « court » (ras) ;
##  - epaules : la taille des éclats qui sortent des épaules (0 : aucun) ;
##  - bras : la taille de ceux des avant-bras (0 : aucun) ;
##  - veines : des traits de lumière sous les yeux (faux au départ : ils tombent mal sur certains visages) ;
##  - taille : le gabarit.
## Les cristaux luisent, plus fort la nuit (comme leurs yeux) : dans un donjon, un Éclat s'éclaire tout seul.
## Tous sont des adultes.

static var _cristal_maille: ArrayMesh

var _ec: Dictionary = {}
var _ec_k: float = 1.0
var _ec_mat: StandardMaterial3D
var _ec_couleur := Color(0.3, 0.9, 1.0)
var _ec_lueur: float = -1.0


func setup_azur(manager: Node, data: Dictionary) -> void:
	_ec = data.get("eclat", {})
	_ec_k = clampf(float(_ec.get("taille", 1.0)), 0.85, 1.2)
	_ec_couleur = _c(_ec.get("cristal"), Color(0.3, 0.9, 1.0))
	if model != null:
		model.scale = model.scale * _ec_k
	super.setup_azur(manager, data)
	if skel != null:
		_crete()
		_epaules()
		_veines()


func body_height() -> float:
	return super.body_height() * _ec_k


func face_height() -> float:
	return super.face_height() * _ec_k


## Un cristal : cinq pans, un ventre, une pointe ; 1 m de haut, 1 m de rayon (on l'étire à la pose). Du
## sombre au pied au clair à la pointe.
static func cristal_maille() -> ArrayMesh:
	if _cristal_maille != null:
		return _cristal_maille
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var etages: Array = [[0.0, 0.78, 0.35], [0.28, 1.0, 0.6], [0.74, 0.72, 0.85]]
	var n: int = 5
	for e in range(etages.size() - 1):
		for i in range(n):
			var a0: float = TAU * float(i) / n + e * 0.2
			var a1: float = TAU * float(i + 1) / n + e * 0.2
			var b0: float = a0 + 0.2
			var b1: float = a1 + 0.2
			var r0: float = float(etages[e][1])
			var r1: float = float(etages[e + 1][1])
			var y0: float = float(etages[e][0])
			var y1: float = float(etages[e + 1][0])
			var c0 := Color(float(etages[e][2]), float(etages[e][2]), float(etages[e][2]))
			var c1 := Color(float(etages[e + 1][2]), float(etages[e + 1][2]), float(etages[e + 1][2]))
			var p0 := Vector3(cos(a0) * r0, y0, sin(a0) * r0)
			var p1 := Vector3(cos(a1) * r0, y0, sin(a1) * r0)
			var q0 := Vector3(cos(b0) * r1, y1, sin(b0) * r1)
			var q1 := Vector3(cos(b1) * r1, y1, sin(b1) * r1)
			for vc in [[p0, c0], [q0, c1], [p1, c0], [p1, c0], [q0, c1], [q1, c1]]:
				st.set_color(vc[1])
				st.add_vertex(vc[0])
	for i in range(n):
		var a0b: float = TAU * float(i) / n + 0.4
		var a1b: float = TAU * float(i + 1) / n + 0.4
		for vc in [[Vector3(cos(a0b) * 0.72, 0.74, sin(a0b) * 0.72), Color(0.85, 0.85, 0.85)], [Vector3(0.12, 1.0, 0.06), Color(1, 1, 1)], [Vector3(cos(a1b) * 0.72, 0.74, sin(a1b) * 0.72), Color(0.85, 0.85, 0.85)]]:
			st.set_color(vc[1])
			st.add_vertex(vc[0])
	st.generate_normals()
	_cristal_maille = st.commit()
	return _cristal_maille


## La matière des cristaux de cet Éclat (une seule pour tout son corps : elle luit plus fort la nuit).
func _mat_cristal() -> StandardMaterial3D:
	if _ec_mat == null:
		_ec_mat = StandardMaterial3D.new()
		_ec_mat.vertex_color_use_as_albedo = true
		_ec_mat.albedo_color = _ec_couleur
		_ec_mat.roughness = 0.12
		_ec_mat.metallic_specular = 0.9
		_ec_mat.emission_enabled = true
		_ec_mat.emission = _ec_couleur
		_ec_mat.emission_energy_multiplier = 0.9
		_ec_mat.rim_enabled = true
		_ec_mat.rim = 0.5
	return _ec_mat


## Pose un cristal dans « parent » : son pied en « pied », pointé vers « vers », rayon et hauteur en mètres.
func _cristal(parent: Node3D, pied: Vector3, vers: Vector3, rayon: float, haut: float) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = cristal_maille()
	mi.material_override = _mat_cristal()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var d: Vector3 = vers.normalized() if vers.length() > 0.001 else Vector3.UP
	mi.transform = Transform3D(Basis(Quaternion(Vector3.UP, d)) * Basis.from_scale(Vector3(rayon, haut, rayon)), pied)
	parent.add_child(mi)


## Ce qui pousse sur le crâne à la place des cheveux.
func _crete() -> void:
	var forme: String = str(_ec.get("crete", "crete"))
	var hb: Dictionary = _head_box()
	var k: float = float(hb["k"])
	var haut: float = float(hb["haut"])
	var av: float = float(hb["avant"])
	var ar: float = float(hb["arriere"])
	var cote: float = float(hb["cote"])
	var holder := Node3D.new()
	holder.name = "Crete_eclat"
	var s: float = clampf(float(_ec.get("crete_taille", 1.0)), 0.5, 1.6) * k
	# le sommet du crâne : un dôme entre le front et la nuque ; « t » de 0 (front) à 1 (nuque)
	var milieu: float = (av + ar) * 0.5
	var demi: float = (av - ar) * 0.5
	match forme:
		"couronne":
			for i in range(8):
				var a: float = TAU * float(i) / 8.0
				var p := Vector3(cos(a) * cote * 0.78, haut - 0.022 * k, milieu + sin(a) * demi * 0.72)
				_cristal(holder, p, Vector3(cos(a) * 0.35, 1.0, sin(a) * 0.35), 0.013 * s, (0.05 + 0.02 * (i % 2)) * s)
		"touffe":
			for i in range(6):
				var a2: float = -0.9 + 0.36 * i
				var p2 := Vector3(sin(a2) * cote * 0.55, haut - 0.012 * k - absf(a2) * 0.012 * k, milieu - demi * 0.35)
				_cristal(holder, p2, Vector3(sin(a2) * 0.5, 0.75, -0.75), 0.017 * s, (0.11 - absf(a2) * 0.035) * s)
			_cristal(holder, Vector3(0, haut - 0.004 * k, milieu + demi * 0.1), Vector3(0, 1.0, -0.4), 0.019 * s, 0.085 * s)
		"pics":
			for i in range(3):
				var x3: float = (i - 1) * cote * 0.62
				_cristal(holder, Vector3(x3, haut - 0.01 * k - absf(x3) * 0.25, milieu + demi * 0.05), Vector3((i - 1) * 0.42, 1.0, -0.12), 0.024 * s, (0.15 if i == 1 else 0.11) * s)
		"court":
			for i in range(10):
				var a4: float = TAU * float(i) / 10.0 + 0.3
				var r4: float = 0.3 + 0.35 * float(i % 2)
				var p4 := Vector3(cos(a4) * cote * r4, haut - 0.008 * k - r4 * 0.02 * k, milieu + sin(a4) * demi * r4)
				_cristal(holder, p4, Vector3(cos(a4) * 0.3, 1.0, sin(a4) * 0.3), 0.014 * s, 0.032 * s)
		_:
			# la crête : une rangée du front à la nuque, les plus hauts au milieu
			for i in range(6):
				var t: float = float(i) / 5.0
				var z: float = lerpf(av * 0.55, ar * 0.9, t)
				var y: float = haut - 0.004 * k - pow(absf(t - 0.42) * 1.6, 2.0) * 0.05 * k
				_cristal(holder, Vector3(0, y, z), Vector3(0.0, 1.0, lerpf(0.35, -0.75, t)), 0.019 * s, (0.075 + 0.06 * sin(t * PI)) * s)
				if i % 2 == 1:
					for sx in [1.0, -1.0]:
						_cristal(holder, Vector3(sx * 0.022 * k, y - 0.008 * k, z), Vector3(sx * 0.45, 1.0, lerpf(0.3, -0.7, t)), 0.012 * s, 0.045 * s)
	_attach_raw_head(holder)


## Les éclats qui sortent des épaules (posés sur le haut du bras : là où l'épaule fait sa bosse) et des
## avant-bras.
func _epaules() -> void:
	var e: float = clampf(float(_ec.get("epaules", 1.0)), 0.0, 1.8) * 1.3
	if e > 0.05:
		for cote in [["LeftArm", 1.0], ["RightArm", -1.0]]:
			var sx: float = cote[1]
			var h := Node3D.new()
			h.name = "Eclats_epaule"
			_cristal(h, Vector3(sx * 0.0, 0.035, -0.005), Vector3(sx * 0.35, 1.0, -0.1), 0.013 * e, 0.06 * e)
			_cristal(h, Vector3(sx * 0.03, 0.025, 0.0), Vector3(sx * 0.9, 0.8, 0.0), 0.011 * e, 0.045 * e)
			_cristal(h, Vector3(sx * -0.02, 0.04, -0.015), Vector3(sx * -0.1, 1.0, -0.4), 0.01 * e, 0.04 * e)
			_attach(str(cote[0]), Vector3.ZERO, h, Vector3.ZERO, true)
	var b: float = clampf(float(_ec.get("bras", 0.0)), 0.0, 1.6)
	if b > 0.05:
		for cote2 in [["LeftForeArm", 1.0], ["RightForeArm", -1.0]]:
			var sx2: float = cote2[1]
			var h2 := Node3D.new()
			h2.name = "Eclats_bras"
			for i in range(3):
				_cristal(h2, Vector3(sx2 * 0.03, -0.04 - 0.045 * i, -0.01), Vector3(sx2 * 1.0, 0.25, -0.35), 0.008 * b, (0.034 - 0.006 * i) * b)
			_attach(str(cote2[0]), Vector3.ZERO, h2, Vector3.ZERO, true)


## Deux traits de lumière sous les yeux, comme une larme de cristal.
func _veines() -> void:
	if not bool(_ec.get("veines", false)):
		return
	var hb: Dictionary = _head_box()
	var k: float = float(hb["k"])
	var ey: Array = _tete64.get("yeux", [0.0, 0.04, 0.07]) if not _tete64.is_empty() else [0.0, 0.1, 0.18]
	var dx: float = float(_tete64.get("yeux_dx", 0.03)) if not _tete64.is_empty() else 0.08
	var holder := Node3D.new()
	holder.name = "Veines_eclat"
	for sx in [1.0, -1.0]:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.0045, 0.03, 0.004) * k
		mi.mesh = bm
		mi.material_override = _mat_cristal()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = Vector3(sx * (dx + 0.008 * k), float(ey[1]) - 0.03 * k, float(ey[2]) + 0.001 * k)
		mi.rotation_degrees = Vector3(-8, 0, sx * -14)
		holder.add_child(mi)
	_attach_raw_head(holder)


func _process(delta: float) -> void:
	super._process(delta)
	# les cristaux suivent la lueur des yeux (plus forte la nuit)
	if _ec_mat != null and absf(_eye_glow - _ec_lueur) > 0.02:
		_ec_lueur = _eye_glow
		_ec_mat.emission_energy_multiplier = 0.5 + _eye_glow * 0.45
