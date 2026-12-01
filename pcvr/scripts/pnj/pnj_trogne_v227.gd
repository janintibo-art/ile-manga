extends "res://scripts/pnj/pnj_braise_v70.gd"
## V227 : une Trogne de Grouillebourg (le désert de cristal d'Ysmara) : gobelin, ogre, troll, kobold ou
## cornu. Même vie réglée par l'heure que les autres habitants, et ce qui fait un démon de Pandémonia
## (fiche « demon » : cornes, queue, yeux qui luisent), dont ils empruntent le corps. En plus (fiche
## « monstre ») :
##  - taille, large : le gabarit (un gobelin est court et râblé, un ogre haut et large) ;
##  - oreilles : de longues oreilles pointues, de la couleur de la peau (0 : pas d'oreilles en plus) ;
##  - crocs : deux crocs qui dépassent de la lèvre du bas.
## Tous sont des adultes.

var _mo: Dictionary = {}
var _mo_k: float = 1.0


func setup_azur(manager: Node, data: Dictionary) -> void:
	_mo = data.get("monstre", {})
	_mo_k = clampf(float(_mo.get("taille", 1.0)), 0.7, 1.5)
	var large: float = clampf(float(_mo.get("large", 1.0)), 0.8, 1.4)
	if model != null:
		model.scale = model.scale * Vector3(_mo_k * large, _mo_k, _mo_k * large)
	super.setup_azur(manager, data)
	if skel != null:
		_oreilles()
		_crocs()


func body_height() -> float:
	return super.body_height() * _mo_k


func face_height() -> float:
	return super.face_height() * _mo_k


func _peau() -> Color:
	var t: Variant = profile.get("teinte", [0.4, 0.6, 0.25])
	if t is Array and (t as Array).size() >= 3:
		return Color(float(t[0]), float(t[1]), float(t[2]))
	return Color(0.4, 0.6, 0.25)


func _mat_peau() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color.WHITE
	m.roughness = 0.75
	return m


## De longues oreilles pointues : elles partent des tempes, vers le dehors et un peu vers le haut.
func _oreilles() -> void:
	var long: float = clampf(float(_mo.get("oreilles", 1.0)), 0.0, 2.0)
	if long < 0.05:
		return
	var hb: Dictionary = _head_box()
	var k: float = float(hb["k"])
	var ey: Array = _tete64.get("yeux", [0.0, 0.04, 0.07]) if not _tete64.is_empty() else [0.0, 0.1, 0.18]
	var c: Color = _peau()
	var c0: Color = c * 0.8
	c0.a = 1.0
	var holder := Node3D.new()
	holder.name = "Oreilles"
	var mat := _mat_peau()
	for sx in [1.0, -1.0]:
		var L: float = 0.105 * long * k
		var path: Array = [Vector3.ZERO, Vector3(sx * L * 0.45, L * 0.1, -L * 0.08), Vector3(sx * L, L * 0.38, -L * 0.3)]
		var mesh: ArrayMesh = _tube_cached("oreille_%s_%.2f_%.2f" % ["g" if sx > 0.0 else "d", long, k], path, 0.03 * k, 0.002 * k, 8, 10, 0.0, 0.0, c0, c)
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = mat
		mi.position = Vector3(sx * float(hb["cote"]) * 0.9, float(ey[1]) + 0.004 * k, float(hb["arriere"]) + (float(hb["avant"]) - float(hb["arriere"])) * 0.42)
		# (aplaties d'avant en arrière : une feuille, pas une corne)
		mi.scale = Vector3(1.0, 1.0, 0.4)
		holder.add_child(mi)
	_attach_raw_head(holder)


## Deux crocs qui dépassent de la lèvre du bas.
func _crocs() -> void:
	if not bool(_mo.get("crocs", false)):
		return
	var hb: Dictionary = _head_box()
	var k: float = float(hb["k"])
	var ey: Array = _tete64.get("yeux", [0.0, 0.04, 0.07]) if not _tete64.is_empty() else [0.0, 0.1, 0.18]
	var holder := Node3D.new()
	holder.name = "Crocs"
	var mat := _horn_mat(Color(0.95, 0.92, 0.82))
	var s: float = clampf(float(_mo.get("crocs_taille", 1.0)), 0.5, 2.0)
	for sx in [1.0, -1.0]:
		var path: Array = [Vector3.ZERO, Vector3(sx * 0.002, 0.012, 0.004) * s * k, Vector3(sx * 0.005, 0.026, 0.004) * s * k]
		var mesh: ArrayMesh = _tube_cached("croc_%s_%.2f_%.2f" % ["g" if sx > 0.0 else "d", s, k], path, 0.0062 * k, 0.0008 * k, 7, 6, 0.0, 0.0, Color(0.8, 0.76, 0.62), Color(0.98, 0.96, 0.9))
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = mat
		mi.position = Vector3(sx * 0.019 * k, float(ey[1]) - 0.074 * k, float(hb["avant"]) - 0.012 * k)
		holder.add_child(mi)
	_attach_raw_head(holder)
