extends RefCounted
## V224 : le corps d'un Givré, le peuple du héros (la banquise d'Ysmara). Le même maillage, le même
## squelette et les mêmes gestes que le héros : une tête ronde et jaune, une crête, du cuir clouté. Ce qui
## change d'un Givré à l'autre : la teinte de la peau (des jaunes), la couleur du cuir et de la crête, la
## coiffe (bonnet, chapka, pics, banane, couettes, cache-oreilles… posés sur la tête, crâne nu dessous ou
## crête qui dépasse), l'écharpe, les lunettes, et surtout le visage : il est redessiné par la matière
## (shaders/givres_v224/givre.gdshader) — des yeux et une bouche de sourire propres à chacun, qui clignent,
## parlent et suivent l'humeur.
## Le maillage du héros est recopié une fois (deux variantes : avec la crête, le crâne nu) avec, dans
## CUSTOM0, la position au repos de chaque sommet : la matière en a besoin pour savoir où est le visage.

const SHADER := "res://shaders/givres_v224/givre.gdshader"
const TETE_C := Vector3(0.0, 1.3495, 0.0208)      # le centre de la tête ronde (m, personnage au repos)
const TETE_R := 0.199
const PEAUX := {"citron": Color(1.0, 0.86, 0.1), "soleil": Color(1.0, 0.78, 0.0), "or": Color(1.0, 0.7, 0.05),
	"ambre": Color(1.0, 0.6, 0.08), "paille": Color(1.0, 0.88, 0.35), "miel": Color(0.96, 0.68, 0.16)}
const YEUX := {"ovales": 0, "malins": 1, "rieurs": 2, "clin": 3, "ronds": 4, "endormis": 5}

static var _maillages: Dictionary = {}
static var _shader: Shader


static func _couleur(v: Variant, defaut: Color) -> Color:
	if v is Color:
		return v
	if v is Array and (v as Array).size() >= 3:
		return Color(float(v[0]), float(v[1]), float(v[2]))
	if v is String and PEAUX.has(v):
		return PEAUX[v]
	return defaut


## Vrai si ce sommet (au repos) appartient à la crête ou à la natte : ce qui dépasse de la boule de la tête.
static func _est_crete(p: Vector3) -> bool:
	var d: Vector3 = (p - TETE_C) / TETE_R
	var rr: float = d.length()
	if rr < 1.045 or rr > 2.3:
		return false
	return d.y > -0.25 or (d.z < -0.45 and d.y > -1.05 and absf(d.x) < 0.45)


## Le maillage du héros recopié, avec la position au repos dans CUSTOM0 ; « chauve » : la crête rentrée
## dans le crâne (pour porter autre chose sur la tête).
static func maillage(src: Mesh, chauve: bool) -> Mesh:
	if src == null or not (src is ArrayMesh):
		return src
	var cle: Array = [src, chauve]
	if _maillages.has(cle):
		return _maillages[cle]
	var out := ArrayMesh.new()
	for s in range(src.get_surface_count()):
		var arr: Array = src.surface_get_arrays(s)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		# le visage sculpté du héros (ses yeux, son sourire en creux) est lissé : la tête redevient une boule,
		# le visage de chacun y sera dessiné ; « chauve » : la crête rentre dans le crâne
		var nrm: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		for i in range(v.size()):
			var d: Vector3 = (v[i] - TETE_C) / TETE_R
			var rr: float = d.length()
			if (rr > 0.8 and rr < 1.045 and d.y > -0.8) or (chauve and _est_crete(v[i])):
				var dir: Vector3 = d / rr
				v[i] = TETE_C + dir * TETE_R * (1.0 if rr < 1.045 else 0.995)
				if i < nrm.size():
					nrm[i] = dir
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = nrm
		arr[Mesh.ARRAY_CUSTOM0] = v.to_byte_array().to_float32_array()
		var fmt: int = Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		if (src.surface_get_format(s) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS) != 0:
			fmt |= Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, fmt)
		out.surface_set_material(out.get_surface_count() - 1, src.surface_get_material(s))
	_maillages[cle] = out
	return out


## Les coiffes qui cachent la crête (crâne nu dessous).
static func coiffe_chauve(look: Dictionary) -> bool:
	return str(look.get("coiffe", "crete")) in ["bonnet", "chapka", "pics", "banane", "couettes", "chauve", "capuche"]


## Habille le modèle (celui du héros) : le maillage à CUSTOM0, la matière du Givré. Rend la matière.
static func habiller(model: Node3D, look: Dictionary) -> ShaderMaterial:
	if _shader == null:
		_shader = load(SHADER)
	var mat := ShaderMaterial.new()
	mat.shader = _shader
	var chauve: bool = coiffe_chauve(look)
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi
		if m.mesh == null or m.mesh.get_surface_count() == 0:
			continue
		var src: Material = m.mesh.surface_get_material(0)
		if src is StandardMaterial3D and (src as StandardMaterial3D).albedo_texture != null:
			mat.set_shader_parameter("tex", (src as StandardMaterial3D).albedo_texture)
		m.mesh = maillage(m.mesh, chauve)
		for s in range(m.mesh.get_surface_count()):
			m.set_surface_override_material(s, mat)
	mat.set_shader_parameter("tete_c", TETE_C)
	mat.set_shader_parameter("tete_r", TETE_R)
	mat.set_shader_parameter("chauve", 1.0 if chauve else 0.0)
	mat.set_shader_parameter("peau", _couleur(look.get("peau", "soleil"), PEAUX["soleil"]))
	if look.has("tenue"):
		mat.set_shader_parameter("tenue", _couleur(look["tenue"], Color(0.1, 0.1, 0.1)))
		mat.set_shader_parameter("tenue_force", 1.0)
	if look.has("crete"):
		mat.set_shader_parameter("crete", _couleur(look["crete"], Color(0.1, 0.1, 0.1)))
		mat.set_shader_parameter("crete_force", 1.0)
	mat.set_shader_parameter("yeux", int(YEUX.get(str(look.get("yeux", "ovales")), 0)))
	mat.set_shader_parameter("humeur", float(look.get("humeur", 0.7)))
	mat.set_shader_parameter("sourcils", float(look.get("sourcils", 0.0)))
	mat.set_shader_parameter("joues", float(look.get("joues", 0.0)))
	mat.set_shader_parameter("phase", float(look.get("phase", 0.0)))
	return mat


# =================================================================== ce qu'on porte sur la tête

static func _mat(c: Color, rugueux: float = 0.85, lueur: float = 0.35) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rugueux
	if lueur > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = lueur
	return m


static func _piece(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, ech: Vector3 = Vector3.ONE, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.scale = ech
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


static func _boule(r: float, demi: bool = false) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r if demi else r * 2.0
	s.is_hemisphere = demi
	s.radial_segments = 16
	s.rings = 8
	return s


static func _cone(bas: float, h: float, haut: float = 0.0) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = haut
	c.bottom_radius = bas
	c.height = h
	c.radial_segments = 8
	c.rings = 1
	return c


static func _disque(r: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = h
	c.radial_segments = 20
	c.rings = 1
	return c


static func _tore(r: float, e: float) -> TorusMesh:
	var t := TorusMesh.new()
	t.inner_radius = r - e
	t.outer_radius = r + e
	t.rings = 18
	t.ring_segments = 8
	return t


## Accroche « noeud » (fabriqué en mètres, repère du personnage au repos : Y haut, Z devant) à un os, de
## sorte que son origine tombe sur « pos » (m, personnage au repos).
static func attacher(skel: Skeleton3D, os: String, noeud: Node3D, pos: Vector3) -> void:
	var b: int = skel.find_bone(os)
	if b < 0:
		noeud.free()
		return
	var att := BoneAttachment3D.new()
	att.bone_name = os
	skel.add_child(att)
	var rest: Transform3D = skel.get_bone_global_rest(b)
	var base: Basis = rest.basis.orthonormalized()
	var porte := Node3D.new()
	porte.transform = Transform3D(base.inverse() * Basis.from_scale(Vector3.ONE * 100.0), base.inverse() * (pos * 100.0 - rest.origin))
	att.add_child(porte)
	porte.add_child(noeud)


## Pose la coiffe, l'écharpe et les lunettes de la fiche. Rend les nœuds posés.
static func coiffer(skel: Skeleton3D, look: Dictionary) -> Array:
	var poses: Array = []
	var R: float = TETE_R
	var coiffe: String = str(look.get("coiffe", "crete"))
	var cc: Color = _couleur(look.get("coiffe_couleur", [0.8, 0.15, 0.15]), Color(0.8, 0.15, 0.15))
	var poil: Color = _couleur(look.get("crete", [0.1, 0.1, 0.1]), Color(0.1, 0.1, 0.1))
	var t := Node3D.new()
	t.name = "Coiffe_givre"
	match coiffe:
		"bonnet", "bonnet_crete":
			var laine: StandardMaterial3D = _mat(cc, 0.95)
			_piece(t, _boule(R * 1.07, true), laine, Vector3(0, R * 0.3, -R * 0.03), Vector3(1, 1.0, 1), Vector3(-10, 0, 0))
			_piece(t, _tore(R * 1.04, 0.022), _mat(cc.lightened(0.35), 0.95), Vector3(0, R * 0.3, -R * 0.03), Vector3.ONE, Vector3(-10, 0, 0))
			if coiffe == "bonnet":
				_piece(t, _boule(0.055), _mat(Color(0.97, 0.97, 0.97), 1.0), Vector3(0, R * 1.36, -R * 0.2))
		"chapka":
			var fourrure: StandardMaterial3D = _mat(Color(0.95, 0.94, 0.9), 1.0)
			var peau_m: StandardMaterial3D = _mat(cc, 0.9)
			_piece(t, _boule(R * 1.08, true), peau_m, Vector3(0, R * 0.38, -R * 0.02))
			_piece(t, _tore(R * 1.06, 0.035), fourrure, Vector3(0, R * 0.4, -R * 0.02))
			for sx in [-1.0, 1.0]:
				_piece(t, _boule(0.075), fourrure, Vector3(sx * R * 1.0, -R * 0.05, -R * 0.05), Vector3(0.45, 1.5, 1.0))
			_piece(t, _boule(0.05), fourrure, Vector3(0, R * 0.62, R * 0.98), Vector3(1.6, 1.0, 0.6))
		"pics":
			var mp: StandardMaterial3D = _mat(poil, 0.5)
			var k: int = 0
			for lat in [0.35, 0.8, 1.25]:
				var n: int = 3 + k * 2
				for j in range(n):
					var a: float = TAU * j / n + lat
					var dir := Vector3(sin(lat) * cos(a), cos(lat), sin(lat) * sin(a) - 0.12).normalized()
					if dir.z > 0.45 and dir.y < 0.55:
						continue
					var cne: MeshInstance3D = _piece(t, _cone(0.035, 0.24), mp, dir * (R + 0.09))
					cne.basis = Basis(Quaternion(Vector3.UP, dir))
				k += 1
			var c0: MeshInstance3D = _piece(t, _cone(0.04, 0.28), mp, Vector3(0, R + 0.11, -0.01))
			c0.basis = Basis.IDENTITY
		"banane":
			var mb: StandardMaterial3D = _mat(poil, 0.35)
			_piece(t, _boule(0.1), mb, Vector3(0, R * 0.95, R * 0.42), Vector3(1.0, 0.75, 1.5), Vector3(-25, 0, 0))
			_piece(t, _boule(0.1), mb, Vector3(0, R * 0.88, -R * 0.2), Vector3(1.25, 0.5, 1.7))
			_piece(t, _boule(0.07), mb, Vector3(0, R * 0.35, -R * 0.9), Vector3(1.3, 1.2, 0.6))
		"couettes":
			var mc: StandardMaterial3D = _mat(poil, 0.5)
			_piece(t, _boule(R * 1.03, true), mc, Vector3(0, R * 0.42, -R * 0.08), Vector3(1, 0.85, 1), Vector3(-14, 0, 0))
			for sx2 in [-1.0, 1.0]:
				_piece(t, _tore(0.035, 0.014), _mat(cc, 0.7), Vector3(sx2 * R * 0.98, R * 0.5, -R * 0.1), Vector3.ONE, Vector3(0, 0, sx2 * 62))
				for j2 in range(3):
					var dir2 := Vector3(sx2 * 1.0, 0.45 - j2 * 0.35, -0.15 + (j2 % 2) * 0.2).normalized()
					var cq: MeshInstance3D = _piece(t, _cone(0.04, 0.22), mc, Vector3(sx2 * R * 0.98, R * 0.5, -R * 0.1) + dir2 * 0.12)
					cq.basis = Basis(Quaternion(Vector3.UP, dir2))
		"capuche":
			var mcap: StandardMaterial3D = _mat(cc, 0.95)
			var cap: MeshInstance3D = _piece(t, _boule(R * 1.2), mcap, Vector3(0, R * 0.06, -R * 0.3), Vector3(1.0, 1.03, 1.0))
			cap.name = "Capuche"
			_piece(t, _tore(R * 0.98, 0.045), _mat(Color(0.95, 0.94, 0.9), 1.0), Vector3(0, R * 0.1, R * 0.52), Vector3.ONE, Vector3(84, 0, 0))
		"cache_oreilles":
			var mo: StandardMaterial3D = _mat(cc, 1.0)
			for sx3 in [-1.0, 1.0]:
				_piece(t, _boule(0.065), mo, Vector3(sx3 * R * 1.0, 0, 0), Vector3(0.55, 1.0, 1.0))
		_:
			pass
	if t.get_child_count() > 0:
		attacher(skel, "Head", t, TETE_C)
		poses.append(t)
	else:
		t.free()
	# les lunettes noires
	if bool(look.get("lunettes", false)):
		var l := Node3D.new()
		l.name = "Lunettes_givre"
		var noir: StandardMaterial3D = _mat(Color(0.03, 0.03, 0.04), 0.15, 0.0)
		for sx4 in [-1.0, 1.0]:
			var dv := Vector3(sx4 * 0.3, 0.22, 0.0)
			dv.z = sqrt(1.0 - dv.x * dv.x - dv.y * dv.y)
			var verre: MeshInstance3D = _piece(l, _disque(0.058, 0.012), noir, dv * (R + 0.006), Vector3(1.15, 1.0, 0.85))
			verre.basis = Basis(Quaternion(Vector3.UP, dv.normalized())) * Basis.from_scale(Vector3(1.15, 1.0, 0.85))
		_piece(l, _cone(0.008, R * 0.3, 0.008), noir, Vector3(0, 0.24 * R, R * 0.975), Vector3.ONE, Vector3(0, 0, 90))
		for sx5 in [-1.0, 1.0]:
			_piece(l, _cone(0.007, R * 0.95, 0.007), noir, Vector3(sx5 * R * 0.83, 0.22 * R, R * 0.4), Vector3.ONE, Vector3(90, sx5 * -28.0, 0))
		attacher(skel, "Head", l, TETE_C)
		poses.append(l)
	# l'écharpe : un boudin autour du cou, un pan qui pend
	if look.has("echarpe"):
		var e := Node3D.new()
		e.name = "Echarpe_givre"
		var me: StandardMaterial3D = _mat(_couleur(look["echarpe"], Color(0.8, 0.2, 0.2)), 1.0)
		_piece(e, _tore(0.125, 0.042), me, Vector3.ZERO, Vector3(1.0, 1.25, 0.9))
		var pan := BoxMesh.new()
		pan.size = Vector3(0.085, 0.24, 0.03)
		_piece(e, pan, me, Vector3(0.07, -0.13, 0.125), Vector3.ONE, Vector3(8, 0, -6))
		attacher(skel, "Spine02", e, Vector3(0, TETE_C.y - TETE_R * 0.82, 0.02))
		poses.append(e)
	return poses
