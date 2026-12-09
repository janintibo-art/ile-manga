extends "res://scripts/pnj/pnj_trogne_v227.gd"
## Extension « Lunegarde » : un homme-loup de la Meute (la cité flottante d'Ysmara). Même vie réglée par
## l'heure que les autres habitants ; le corps d'un habitant emprunté (clé « corps »), au poil de la fiche
## (« teinte ») et au gabarit de la fiche (« monstre » : taille, large ; pas d'oreilles d'elfe), les yeux qui
## luisent (« demon » : lueur, objet). Ce qui fait un loup (fiche « loup ») :
##  - museau : la longueur du museau (1 : un loup ; 0,7 : un museau court) ; truffe noire, babines, crocs ;
##  - oreilles : deux grandes oreilles droites, pointues, l'intérieur clair (« oreille_c ») ;
##  - criniere : des touffes de poil sur le crâne, les joues et autour du cou (« poil2 » : leur couleur) ;
##  - queue : une queue touffue qui remue (plus vite quand on lui parle) ;
##  - cyber : des pièces de la ville (« visiere » : une visière de néon ; « bras » : un bras de métal à
##    tubes lumineux ; « anneaux » : des anneaux lumineux aux oreilles ; « collier » : un collier de cuir
##    clouté de néons) ; « neon » : leur couleur.
## Tous sont des adultes.
## (v3) Une vraie tête de loup : la tête du corps emprunté est réduite à rien (un modificateur du squelette
## met l'os « Head » à l'échelle TETE_S ; ce qui y est accroché disparaît avec) et une tête de loup entière
## la remplace, sur le même os (elle tourne avec lui) : le crâne, le front, un long museau et sa mâchoire,
## la truffe, les babines sombres et les crocs, des yeux d'ambre qui luisent un peu, les arcades, les
## joues en touffes, la gorge claire ; les oreilles, la crinière, la visière s'y posent.

const Portee = preload("res://scripts/portee_v192.gd")
const TETE_S: float = 0.01                # (v3) l'échelle de la tête du corps emprunté (cachée)

var _lp: Dictionary = {}
var _queue_loup: Node3D
var _queue_t: float = 0.0


## (v3) Après l'animation, l'os de la tête (et tout ce qui en dépend : yeux, cheveux, chapeau) à l'échelle
## TETE_S : la tête du corps emprunté ne se voit plus.
class CacheTete extends SkeletonModifier3D:
	var os_tete: int = -1
	func _process_modification() -> void:
		var sk: Skeleton3D = get_skeleton()
		if sk != null and os_tete >= 0:
			sk.set_bone_pose_scale(os_tete, Vector3.ONE * 0.01)


## (v2) Les coiffes du corps emprunté s'en vont : un loup a ses oreilles et sa calotte de poil, pas de toque.
func setup(main_node: Node, profile_data: Dictionary, spots: Dictionary, graph: Dictionary, start: String) -> void:
	super.setup(main_node, profile_data, spots, graph, start)
	if not v64.is_empty() and (v64.get("look") is Dictionary):
		var lk: Dictionary = v64["look"]
		var tenue: Array = []
		for g in lk.get("tenue", []):
			if not str((g as Dictionary).get("v", "")).begins_with("ch_"):
				tenue.append(g)
		lk["tenue"] = tenue
		# (v3) ni barbe ni cheveux : la tête de loup a son poil (une barbe pend sous le menton, hors de la tête)
		lk["barbe_style"] = ""
		lk["cheveux_style"] = ""


func setup_azur(manager: Node, data: Dictionary) -> void:
	_lp = data.get("loup", {})
	super.setup_azur(manager, data)
	if skel != null:
		_cacher_tete()
		_tete_loup()
		_museau()
		_oreilles_loup()
		_criniere()
		_pattes()
		_queue()
		_cyber()
		_portees_tete()


func _poil() -> Color:
	return _peau()


func _poil2() -> Color:
	var t: Variant = _lp.get("poil2", null)
	if t is Array and (t as Array).size() >= 3:
		return Color(float(t[0]), float(t[1]), float(t[2]))
	return _peau().lightened(0.25)


func _neon() -> Color:
	var t: Variant = _lp.get("neon", [0.2, 0.9, 1.0])
	if t is Array and (t as Array).size() >= 3:
		return Color(float(t[0]), float(t[1]), float(t[2]))
	return Color(0.2, 0.9, 1.0)


func _mat_neon() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = _neon()
	m.emission_enabled = true
	m.emission = _neon()
	m.emission_energy_multiplier = 2.6
	m.roughness = 0.3
	return m


func _mat_uni(c: Color, rough: float = 0.8, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


func _yeux() -> Array:
	return _tete64.get("yeux", [0.0, 0.04, 0.07]) if not _tete64.is_empty() else [0.0, 0.1, 0.18]


## (v3) La tête du corps emprunté : réduite à rien, après chaque pose de l'animation.
func _cacher_tete() -> void:
	var b: int = skel.find_bone("Head")
	if b < 0:
		return
	var m := CacheTete.new()
	m.name = "CacheTete_loup"
	m.os_tete = b
	skel.add_child(m)


## (v3) Accroche à l'os de la tête (réduit à TETE_S) : on agrandit d'autant, la pièce garde sa taille.
func _sur_tete(node: Node3D) -> void:
	var w := Node3D.new()
	w.name = node.name + "_tete"
	w.scale = Vector3.ONE / TETE_S
	w.add_child(node)
	# la portée de vue de chaque pièce, d'après sa vraie taille (portee_v192 la mesurerait au moment où l'os
	# n'est pas encore réduit : cent fois trop grande, sans portée)
	var pile: Array = [node]
	while not pile.is_empty():
		var n: Node = pile.pop_back()
		pile.append_array(n.get_children())
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			var mi: MeshInstance3D = n
			mi.visibility_range_end = Portee.portee(maxf((mi.mesh.get_aabb().size * mi.scale.abs()).length(), 0.02))
	_attach_raw_head(w)


## (V264, à l'intégration) La portée de vue des pièces posées sur la tête après coup (les oreilles, la visière,
## les anneaux…) : mesurée entre la pièce et son accroche « _tete », comme dans _sur_tete. Arrivées pendant que
## l'os de la tête n'était pas encore réduit, portee_v192 les voyait cent fois trop grandes : sans portée
## (31_regles : « pnj_loup_lunegarde : 37 »).
func _portees_tete() -> void:
	if skel == null:
		return
	var pile: Array = [skel]
	while not pile.is_empty():
		var n: Node = pile.pop_back()
		if n is Node3D and str(n.name).ends_with("_tete"):
			_portees_sous(n as Node3D)
			continue
		pile.append_array(n.get_children())


func _portees_sous(w: Node3D) -> void:
	var pile: Array = []
	for c in w.get_children():
		pile.append([c, Basis.IDENTITY])
	while not pile.is_empty():
		var e: Array = pile.pop_back()
		var n: Node = e[0]
		var b: Basis = e[1]
		if n is Node3D:
			b = b * (n as Node3D).transform.basis
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null and (n as MeshInstance3D).visibility_range_end <= 0.0:
			var mi: MeshInstance3D = n
			mi.visibility_range_end = Portee.portee(maxf((mi.mesh.get_aabb().size * b.get_scale().abs()).length(), 0.02))
		for c2 in n.get_children():
			pile.append([c2, b])


## (v3) Le repère de la tête de loup : le centre du crâne et son rayon (d'après la tête du corps emprunté).
func _crane() -> Dictionary:
	var hb: Dictionary = _head_box()
	var k: float = float(hb["k"])
	var ey: Array = _yeux()
	var av: float = float(hb["avant"])
	var arr: float = float(hb["arriere"])
	var rc: float = maxf(float(hb["cote"]) * 1.05, (av - arr) * 0.46)
	return {"c": Vector3(0, float(ey[1]) + 0.012 * k, (av + arr) * 0.5 - 0.01 * k), "r": rc, "k": k}


## Un point de la surface du crâne (un ellipsoïde), dans la direction d, poussé de « sort » vers le dehors.
func _sur_crane(cr: Dictionary, d: Vector3, sort: float = 0.0) -> Vector3:
	var u: Vector3 = d.normalized()
	var r: float = float(cr["r"])
	return (cr["c"] as Vector3) + Vector3(u.x * r, u.y * r * 0.92, u.z * r * 1.12) + u * sort


## (v3) La tête de loup : le crâne (un peu long), le dessus plus sombre, le front qui descend vers le
## museau (le « stop »), les yeux d'ambre en amande sous des arcades marquées, les joues en touffes
## claires, la gorge.
func _tete_loup() -> void:
	var cr: Dictionary = _crane()
	var hc: Vector3 = cr["c"]
	var rc: float = float(cr["r"])
	var c: Color = _poil()
	var c2: Color = _poil2()
	var holder := Node3D.new()
	holder.name = "Tete_loup"
	var mat := _mat_uni(c, 0.95)
	var mat2 := _mat_uni(c2, 0.95)
	var fonce := _mat_uni(c.darkened(0.3), 0.95)
	# le crâne, la nuque, la « selle » sombre du front à la nuque
	_part(holder, _sphere(rc), mat, hc, Vector3(0.95, 0.9, 1.12))
	_part(holder, _sphere(rc * 0.85), mat, hc + Vector3(0, -rc * 0.4, -rc * 0.3), Vector3(1.05, 1.0, 1.0))
	_part(holder, _sphere(rc * 0.7), fonce, hc + Vector3(0, rc * 0.42, -rc * 0.05), Vector3(0.95, 0.6, 1.45))
	# le front qui descend vers le museau
	_part(holder, _sphere(rc * 0.55), mat, hc + Vector3(0, rc * 0.02, rc * 0.78), Vector3(1.05, 0.8, 1.2))
	# les yeux, les arcades
	var oeil := StandardMaterial3D.new()
	oeil.albedo_color = Color(0.95, 0.66, 0.12)
	oeil.emission_enabled = true
	oeil.emission = Color(1.0, 0.62, 0.1)
	oeil.emission_energy_multiplier = 0.7
	oeil.roughness = 0.15
	var noir := _mat_uni(Color(0.03, 0.03, 0.03), 0.3)
	for sx in [1.0, -1.0]:
		var d := Vector3(sx * 0.5, 0.12, 0.86)
		var pe: Vector3 = _sur_crane(cr, d, rc * 0.04)
		var yaw: float = sx * 30.0
		_part(holder, _sphere(rc * 0.15), noir, pe, Vector3(1.55, 0.85, 0.5), Vector3(0, yaw, sx * -14.0))
		_part(holder, _sphere(rc * 0.13), oeil, pe + d.normalized() * rc * 0.03, Vector3(1.4, 0.72, 0.5), Vector3(0, yaw, sx * -14.0))
		_part(holder, _sphere(rc * 0.065), noir, pe + d.normalized() * rc * 0.075, Vector3(0.7, 1.15, 0.4), Vector3(0, yaw, 0))
		_part(holder, _sphere(rc * 0.2), fonce, _sur_crane(cr, Vector3(sx * 0.45, 0.42, 0.8), 0.0), Vector3(1.4, 0.45, 0.7), Vector3(0, yaw, sx * -20.0))
		# les joues claires et leurs touffes, vers l'arrière et le dehors
		_part(holder, _sphere(rc * 0.32), mat2, hc + Vector3(sx * rc * 0.72, -rc * 0.42, rc * 0.22), Vector3(0.8, 0.95, 1.1))
		for j in range(3):
			_part(holder, _cyl(0.0, rc * 0.2, rc * 0.75), mat2, hc + Vector3(sx * rc * 0.95, -rc * (0.3 + j * 0.2), rc * (0.15 - j * 0.08)),
				Vector3.ONE, Vector3(-35.0, sx * -20.0, sx * -(140.0 + j * 12.0)))
	# la gorge, claire, sous la mâchoire
	_part(holder, _sphere(rc * 0.62), mat2, hc + Vector3(0, -rc * 0.78, rc * 0.28), Vector3(1.0, 0.9, 1.15))
	_sur_tete(holder)


## Le museau (v3 : posé sur le crâne de loup) : un long cône qui descend un peu vers la truffe, la mâchoire
## du bas plus claire, la truffe, l'arête du nez, la bouche et les babines sombres, deux crocs.
func _museau() -> void:
	var L: float = clampf(float(_lp.get("museau", 1.0)), 0.85, 1.4)
	var cr: Dictionary = _crane()
	var hc: Vector3 = cr["c"]
	var rc: float = float(cr["r"])
	var c: Color = _poil()
	var c2: Color = _poil2()
	var holder := Node3D.new()
	holder.name = "Museau_loup"
	var mat := _mat_peau()
	var z0: float = hc.z + rc * 0.62
	var y0: float = hc.y - rc * 0.3
	var long: float = rc * 1.45 * L
	var path: Array = [Vector3(0, 0, 0), Vector3(0, -rc * 0.06, long * 0.5), Vector3(0, -rc * 0.16, long)]
	var mi := MeshInstance3D.new()
	mi.mesh = _tube_cached("museau3_%.2f_%.3f" % [L, rc], path, rc * 0.55, rc * 0.27, 14, 10, 0.0, 0.0, c, c.lerp(c2, 0.35))
	mi.material_override = mat
	mi.position = Vector3(0, y0, z0)
	mi.scale = Vector3(0.82, 0.95, 1.0)
	holder.add_child(mi)
	# la mâchoire du bas, plus claire
	var pj: Array = [Vector3(0, 0, 0), Vector3(0, -rc * 0.03, long * 0.45), Vector3(0, -rc * 0.02, long * 0.82)]
	var mj := MeshInstance3D.new()
	mj.mesh = _tube_cached("machoire3_%.2f_%.3f" % [L, rc], pj, rc * 0.34, rc * 0.15, 12, 8, 0.0, 0.0, c2, c2.lightened(0.1))
	mj.material_override = mat
	mj.position = Vector3(0, y0 - rc * 0.3, z0 - rc * 0.05)
	mj.scale = Vector3(0.95, 0.7, 1.0)
	holder.add_child(mj)
	# la truffe
	var truffe := _mat_uni(Color(0.05, 0.04, 0.05), 0.25)
	_part(holder, _sphere(rc * 0.2), truffe, Vector3(0, y0 - rc * 0.07, z0 + long + rc * 0.02), Vector3(1.25, 0.9, 0.9))
	# l'arête du nez, plus sombre
	_part(holder, _box_mesh_np(Vector3(rc * 0.16, rc * 0.04, long * 0.75)), _mat_uni(c.darkened(0.25), 0.95), Vector3(0, y0 + rc * 0.36, z0 + long * 0.45), Vector3.ONE, Vector3(7, 0, 0))
	# la bouche et les babines (des traits sombres de chaque côté), les crocs
	for sx in [-1.0, 1.0]:
		_part(holder, _box_mesh_np(Vector3(rc * 0.04, rc * 0.06, long * 0.95)), truffe, Vector3(sx * rc * 0.3, y0 - rc * 0.27, z0 + long * 0.45), Vector3.ONE, Vector3(-5, sx * 8.0, 0))
	var croc := _horn_mat(Color(0.96, 0.94, 0.86))
	for sx2 in [-1.0, 1.0]:
		_part(holder, _cyl(0.0, rc * 0.045, rc * 0.18), croc, Vector3(sx2 * rc * 0.2, y0 - rc * 0.33, z0 + long * 0.75), Vector3.ONE, Vector3(180, 0, 0))
	_sur_tete(holder)


## Deux grandes oreilles droites et pointues sur le haut du crâne ; l'intérieur clair ; des anneaux de néon.
func _oreilles_loup() -> void:
	var hb: Dictionary = _head_box()
	var k: float = float(hb["k"])
	var c: Color = _poil()
	var ci: Variant = _lp.get("oreille_c", [0.85, 0.65, 0.6])
	var c_in := Color(float(ci[0]), float(ci[1]), float(ci[2]))
	var holder := Node3D.new()
	holder.name = "Oreilles_loup"
	var mat := _mat_peau()
	var g: float = clampf(float(_lp.get("oreilles", 1.0)), 0.6, 1.4)
	var cyber: Array = _lp.get("cyber", [])
	for sx in [1.0, -1.0]:
		var L: float = 0.085 * g * k
		var path: Array = [Vector3.ZERO, Vector3(sx * L * 0.12, L * 0.55, -L * 0.05), Vector3(sx * L * 0.22, L, -L * 0.12)]
		var base := Vector3(sx * float(hb["cote"]) * 0.62, float(hb["haut"]) - 0.025 * k, float(hb["arriere"]) + (float(hb["avant"]) - float(hb["arriere"])) * 0.4)
		var mi := MeshInstance3D.new()
		mi.mesh = _tube_cached("oreille_loup_%s_%.2f_%.2f" % ["g" if sx > 0.0 else "d", g, k], path, 0.034 * k, 0.002 * k, 4, 8, 0.0, 0.0, c * 0.85, c)
		mi.material_override = mat
		mi.position = base
		mi.scale = Vector3(1.0, 1.0, 0.42)
		holder.add_child(mi)
		var mi2 := MeshInstance3D.new()
		mi2.mesh = _tube_cached("oreille_loup_in_%s_%.2f_%.2f" % ["g" if sx > 0.0 else "d", g, k], path, 0.024 * k, 0.001 * k, 4, 8, 0.0, 0.0, c_in, c_in)
		mi2.material_override = mat
		mi2.position = base + Vector3(0, 0.004 * k, 0.008 * k)
		mi2.scale = Vector3(0.85, 0.9, 0.3)
		holder.add_child(mi2)
		if "anneaux" in cyber:
			for kk in range(2):
				_part(holder, _sphere(0.0045 * k), _mat_neon(), base + Vector3(sx * (0.012 + kk * 0.006) * k, (0.02 + kk * 0.016) * k, -0.004 * k))
	_sur_tete(holder)


## Des touffes de poil : sur le crâne (vers l'arrière), sur les joues, et une collerette autour du cou.
func _criniere() -> void:
	var hb: Dictionary = _head_box()
	var k: float = float(hb["k"])
	var ey: Array = _yeux()
	var c: Color = _poil()
	var c2: Color = _poil2()
	var holder := Node3D.new()
	holder.name = "Criniere_loup"
	var mat := _mat_uni(c, 0.95)
	var mat2 := _mat_uni(c2, 0.95)
	var haut: float = float(hb["haut"])
	var arr: float = float(hb["arriere"])
	var av: float = float(hb["avant"])
	# des mèches vers l'arrière (v3 : le crâne est celui de la tête de loup)
	for i in range(5):
		var x: float = (i - 2) * 0.022 * k
		_part(holder, _cyl(0.0, 0.016 * k, 0.07 * k), mat, Vector3(x, haut - 0.03 * k - absf(x) * 0.4, arr + 0.01 * k), Vector3.ONE, Vector3(-115 + absf(i - 2) * 6.0, 0, (i - 2) * -9.0))
	# (v3 : les joues sont à la tête de loup)
	_sur_tete(holder)
	# la collerette du cou (au cou, sous la tête : des touffes tout autour)
	if bool(_lp.get("criniere", true)):
		var col := Node3D.new()
		col.name = "Collerette_loup"
		for i2 in range(10):
			var a: float = TAU * i2 / 10.0
			var d := Vector3(sin(a), 0, cos(a))
			_part(col, _cyl(0.0, 0.022, 0.08), mat2 if i2 % 2 == 0 else mat, d * 0.055 + Vector3(0, -0.02, 0), Vector3.ONE,
				Vector3(rad_to_deg(atan2(d.z, 1.0)) * 0.0 + 70.0 * d.z, 0, -70.0 * d.x))
		_attach("Neck", Vector3.ZERO, col, Vector3.ZERO, true)


## (v2) Des pattes : une moufle de poil sur chaque main, quatre griffes sombres.
func _pattes() -> void:
	var mat := _mat_uni(_poil(), 0.95)
	var griffe := _horn_mat(Color(0.12, 0.1, 0.1))
	for cote in [["LeftHand", 1.0], ["RightHand", -1.0]]:
		var h := Node3D.new()
		h.name = "Patte_loup"
		_part(h, _sphere(0.042), mat, Vector3.ZERO, Vector3(1.0, 0.9, 1.15))
		for i in range(4):
			var x: float = (i - 1.5) * 0.016
			_part(h, _cyl(0.0, 0.005, 0.022), griffe, Vector3(x, -0.03, 0.035), Vector3.ONE, Vector3(120, 0, 0))
		_attach(str(cote[0]), Vector3(float(cote[1]) * 2.5, -3.0, 0.5), h, Vector3.ZERO, true)


## La queue touffue, attachée aux hanches : trois segments qui épaississent puis s'affinent, le bout clair.
func _queue() -> void:
	if not bool(_lp.get("queue", true)):
		return
	var c: Color = _poil()
	var c2: Color = _poil2()
	var L: float = clampf(float(_lp.get("queue_long", 1.0)), 0.6, 1.4)
	var ctrl := [Vector3(0, 0, 0), Vector3(0, -0.06, -0.1), Vector3(0, -0.2, -0.2), Vector3(0, -0.36, -0.24), Vector3(0, -0.5, -0.24)]
	var pts: Array = []
	for p in ctrl:
		pts.append((p as Vector3) * L)
	var path: PackedVector3Array = smooth_path(pts, 16)
	var radii := PackedFloat32Array()
	for i in range(path.size()):
		var t: float = float(i) / float(path.size() - 1)
		radii.append((0.03 + 0.05 * sin(t * PI * 0.9)) * sqrt(L))
	var mi := MeshInstance3D.new()
	mi.mesh = tube_mesh(path, radii, 10, 0.0, 0.0, c, c2)
	mi.material_override = _mat_peau()
	_queue_loup = Node3D.new()
	_queue_loup.name = "Queue_loup"
	_queue_loup.add_child(mi)
	_attach("Hips", Vector3(0, 2.0, -11.0), _queue_loup)


## Les pièces de la ville : la visière, le bras de métal, le collier clouté.
func _cyber() -> void:
	var cy: Array = _lp.get("cyber", [])
	var hb: Dictionary = _head_box()
	var k: float = float(hb["k"])
	var ey: Array = _yeux()
	if "visiere" in cy:
		var v := Node3D.new()
		v.name = "Visiere_loup"
		var m := _mat_neon()
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(_neon().r, _neon().g, _neon().b, 0.55)
		_part(v, _box_mesh_np(Vector3(float(hb["cote"]) * 2.15, 0.022 * k, 0.012 * k)), m, Vector3(0, float(ey[1]) + 0.002 * k, float(ey[2]) + 0.022 * k))
		_part(v, _box_mesh_np(Vector3(float(hb["cote"]) * 2.2, 0.006 * k, 0.03 * k)), _mat_uni(Color(0.15, 0.15, 0.17), 0.3, 0.8), Vector3(0, float(ey[1]) + 0.016 * k, float(ey[2]) + 0.012 * k))
		_sur_tete(v)
	if "bras" in cy:
		var b := Node3D.new()
		b.name = "Bras_loup"
		var metal := _mat_uni(Color(0.55, 0.57, 0.62), 0.3, 0.85)
		_part(b, _cyl(0.042, 0.036, 0.24), metal, Vector3(0, -0.12, 0))
		for kk in range(3):
			_part(b, _cyl(0.046, 0.046, 0.012), _mat_neon(), Vector3(0, -0.04 - kk * 0.07, 0))
		_attach("RightForeArm", Vector3.ZERO, b, Vector3.ZERO, true)
	if "collier" in cy:
		var co := Node3D.new()
		co.name = "Collier_loup"
		var cuir := _mat_uni(Color(0.12, 0.08, 0.06), 0.6)
		var tor := TorusMesh.new()
		tor.inner_radius = 0.052
		tor.outer_radius = 0.066
		_part(co, tor, cuir, Vector3(0, 0.02, 0.005))
		for kk2 in range(7):
			var a: float = TAU * kk2 / 7.0
			_part(co, _sphere(0.0065), _mat_neon(), Vector3(sin(a) * 0.066, 0.02, cos(a) * 0.066 + 0.005))
		_attach("Neck", Vector3.ZERO, co, Vector3.ZERO, true)


func _process(delta: float) -> void:
	super._process(delta)
	if _queue_loup == null or hidden_home or _asleep:
		return
	# la queue remue : doucement d'habitude, fort quand on lui parle (ou qu'il danse)
	var vite: float = 1.6
	var amp: float = 0.18
	if state == "parle":
		vite = 6.0
		amp = 0.38
	elif state == "marche":
		vite = 2.6
		amp = 0.12
	_queue_t += delta * vite
	_queue_loup.rotation = Vector3(sin(_queue_t * 0.5) * 0.06, sin(_queue_t) * amp, 0.0)
