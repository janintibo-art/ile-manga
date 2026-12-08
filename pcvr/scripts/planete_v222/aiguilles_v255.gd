extends Node3D
## V255 : les aiguilles de glace de la banquise d'Ysmara se brisent quand le Bourlingueur fonce dessus.
##
## Les dessins (une fois, au chargement de la planète) : le massif d'aiguilles (decor.gd, « aiguille ») rejoué
## avec le même hasard (graine 2222, tiré dans le même ordre) et découpé net :
##  - la souche : les pieds des lames brisés en biseau (une cassure blanche, dentelée), les blocs du pied ;
##  - les morceaux qui volent : la grande lame en quatre tronçons, le haut des quatre lames moyennes, le haut
##    des six éclats du pied ;
##  - un petit éclat de glace (la grêle de débris), une poudre de givre.
## La vie (un nœud par massif brisé, posé dans sa tuile) : les morceaux partent avec l'élan du 4x4 (les plus
## bas vont le plus vite ; le haut de la grande lame bascule et tombe), retombent avec la faible pesanteur
## d'Ysmara, rebondissent, glissent, se couchent. Le 4x4 qui les rattrape les chasse devant lui. Quelques
## secondes plus tard, ils s'enfoncent dans la neige et le nœud s'en va.

const COUPES_GRANDE := [0.1, 0.3, 0.55, 0.8]    # la grande lame : la souche jusqu'à 0,1, puis quatre tronçons
const VIE := 14.0                               # s : les morceaux restent couchés tout ce temps…
const FONTE := 2.0                              # … puis s'enfoncent dans la neige
const GRAVITE := 6.5                            # m/s² (la pesanteur d'Ysmara)
const N_GRELE := 28
const CASSURE := Color(0.84, 0.95, 1.0)         # la glace fraîchement cassée

var sol: Node
var main: Node
var rover: Node3D
var pieces: Array = []          # [{n: MeshInstance3D, v, axe (dans le morceau), w (vecteur), r, ech, bonds, dort, grand, pose}]
var grele: Array = []           # [{p, v, b: Basis, w, s, bonds, dort}]
var _mm: MultiMeshInstance3D
var poudre: CPUParticles3D
var t: float = 0.0
var sons: int = 0               # combien de chutes ont sonné (au plus trois)
var chasses: int = 0            # combien de morceaux le 4x4 a chassés devant lui
var _rng := RandomNumberGenerator.new()


# =================================================================== les dessins

## Tout ce qu'il faut pour briser une aiguille : {"souche", "morceaux": [{mesh, centre, axe, r, long, grand}],
## "eclat", "poudre_mesh", "entier" (la boîte du massif rejoué, pour les essais)}.
## « D » : le script decor.gd (ses fonctions de dessin).
static func dessins(D: Script) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2222
	var rc := RandomNumberGenerator.new()
	rc.seed = 2255
	var souche := SurfaceTool.new()
	souche.begin(Mesh.PRIMITIVE_TRIANGLES)
	var morceaux: Array = []
	var boite: Array = [AABB()]
	# la grande lame (les mêmes tirages, dans le même ordre, que decor._definir)
	var ax0 := Vector3(rng.randf_range(-0.08, 0.08), 1.0, rng.randf_range(-0.08, 0.08))
	_lame(souche, morceaux, boite, rng, rc, Vector3(0, -0.6, 0), ax0, 1.25, 12.0, 5, COUPES_GRANDE, true)
	# les quatre lames moyennes
	for k in range(4):
		var a235: float = TAU * (float(k) + rng.randf_range(-0.25, 0.25)) / 4.0
		var d235: float = rng.randf_range(1.0, 1.7)
		var b1 := Vector3(cos(a235) * d235, -0.5, sin(a235) * d235)
		var x1: float = cos(a235) * rng.randf_range(0.18, 0.5)
		var z1: float = sin(a235) * rng.randf_range(0.18, 0.5)
		var r1: float = rng.randf_range(0.55, 0.95)
		var h1: float = rng.randf_range(4.5, 8.5)
		_lame(souche, morceaux, boite, rng, rc, b1, Vector3(x1, 1.0, z1), r1, h1, 5, [rc.randf_range(0.1, 0.18)], false)
	# les six éclats du pied
	for k in range(6):
		var b235: float = TAU * (float(k) + rng.randf_range(-0.3, 0.3)) / 6.0 + 0.5
		var e235: float = rng.randf_range(2.0, 3.1)
		var b2 := Vector3(cos(b235) * e235, -0.3, sin(b235) * e235)
		var x2: float = cos(b235) * rng.randf_range(0.4, 0.9)
		var z2: float = sin(b235) * rng.randf_range(0.4, 0.9)
		var r2: float = rng.randf_range(0.22, 0.42)
		var h2: float = rng.randf_range(1.2, 2.8)
		_lame(souche, morceaux, boite, rng, rc, b2, Vector3(x2, 1.0, z2), r2, h2, 4, [rc.randf_range(0.22, 0.4)], false)
	# les blocs sous la neige (ils restent)
	for k in range(4):
		var c235: float = TAU * float(k) / 4.0 + 1.1
		var f235: float = rng.randf_range(2.2, 3.4)
		var sx: float = rng.randf_range(0.8, 1.4)
		var sy: float = rng.randf_range(0.4, 0.7)
		var sz: float = rng.randf_range(0.7, 1.2)
		var cb := Vector3(cos(c235) * f235, 0.1, sin(c235) * f235)
		D._boule(souche, cb, Vector3(sx, sy, sz), 6, Color(0.93, 0.97, 1.0), -0.3)
		boite[0] = (boite[0] as AABB).merge(AABB(cb - Vector3(sx, sy * 0.3, sz), Vector3(sx, sy * 1.3, sz) * Vector3(2, 1, 2)))
	souche.generate_normals()
	return {"souche": souche.commit(), "morceaux": morceaux, "eclat": _eclat(), "poudre_mesh": _poudre(), "entier": boite[0]}


## Une lame rejouée (comme decor._eclat_v235 : mêmes tirages) et coupée aux hauteurs « coupes » (fractions
## de sa hauteur) : le pied va dans la souche, chaque tronçon au-dessus devient un morceau.
static func _lame(souche: SurfaceTool, morceaux: Array, boite: Array, rng: RandomNumberGenerator, rc: RandomNumberGenerator, base: Vector3, axe: Vector3, r: float, h: float, n: int, coupes: Array, grand: bool) -> void:
	var ax: Vector3 = axe.normalized()
	var b := Basis.looking_at(ax, Vector3.RIGHT if absf(ax.y) > 0.9 else Vector3.UP)
	var etages: Array = [[0.0, 0.9, Color(0.26, 0.5, 0.88)], [0.2, 1.0, Color(0.42, 0.7, 0.97)], [0.6, 0.8, Color(0.68, 0.87, 1.0)], [0.86, 0.5, Color(0.9, 0.97, 1.0)]]
	var anneaux: Array = []
	var tour: float = rng.randf_range(0.0, TAU)
	for e in etages:
		var pts: Array = []
		tour += rng.randf_range(-0.22, 0.22)
		for i in range(n):
			var a: float = tour + TAU * float(i) / n
			var rr: float = r * float(e[1]) * rng.randf_range(0.62, 1.25)
			pts.append(base + ax * (h * float(e[0])) + b * Vector3(cos(a) * rr, sin(a) * rr, 0.0))
		anneaux.append(pts)
	var pointe: Vector3 = base + ax * h + b * Vector3(rng.randf_range(-0.45, 0.45) * r, rng.randf_range(-0.45, 0.45) * r, 0.0)
	# le profil : les quatre anneaux, puis la pointe
	var pointes: Array = []
	for i in range(n):
		pointes.append(pointe)
	anneaux.append(pointes)
	var fr: Array = [0.0, 0.2, 0.6, 0.86, 1.0]
	var cl: Array = [etages[0][2], etages[1][2], etages[2][2], etages[3][2], Color(1, 1, 1)]
	for ann in anneaux:
		for q in ann:
			boite[0] = (boite[0] as AABB).expand(q)
	# les cassures : chaque sommet de l'anneau coupé monte ou descend un peu (une cassure dentelée)
	var dents: Array = []
	for _c in coupes:
		var d: Array = []
		for i in range(n):
			d.append(rc.randf_range(-0.035, 0.035) * h)
		dents.append(d)
	var bornes: Array = [0.0]
	bornes.append_array(coupes)
	bornes.append(1.0)
	for s in range(bornes.size() - 1):
		var f0: float = bornes[s]
		var f1: float = bornes[s + 1]
		var fs: Array = [f0]
		for f in fr:
			if float(f) > f0 + 0.001 and float(f) < f1 - 0.001:
				fs.append(f)
		fs.append(f1)
		var vs: Array = []
		var cs: Array = []
		var rings: Array = []
		for j in range(fs.size()):
			var f: float = fs[j]
			var ring: Array = _anneau(anneaux, fr, f)
			var col: Color = _couleur(cl, fr, f)
			# (le bas d'un tronçon, le haut de la souche : sur la cassure)
			var dc: int = -1
			if j == 0 and s > 0:
				dc = s - 1
			elif j == fs.size() - 1 and s < coupes.size():
				dc = s
			if dc >= 0:
				for i in range(n):
					ring[i] = (ring[i] as Vector3) + ax * float(dents[dc][i])
			rings.append([ring, col])
		for j in range(rings.size() - 1):
			var lo: Array = rings[j][0]
			var hi: Array = rings[j + 1][0]
			var c0: Color = rings[j][1]
			var c1: Color = rings[j + 1][1]
			var vers_pointe: bool = j == rings.size() - 2 and f1 >= 1.0
			for i in range(n):
				var p0: Vector3 = lo[i]
				var p1: Vector3 = lo[(i + 1) % n]
				var q0: Vector3 = hi[i]
				var q1: Vector3 = hi[(i + 1) % n]
				_tri(vs, cs, p0, c0, q0, c1, p1, c0)
				if not vers_pointe:
					_tri(vs, cs, p1, c0, q0, c1, q1, c1)
		# la cassure du haut (une pointe de glace brisée) et celle du bas
		if f1 < 1.0:
			var top: Array = rings[rings.size() - 1][0]
			var ct: Vector3 = base + ax * (h * f1 + rc.randf_range(0.02, 0.07) * h) + b * Vector3(rc.randf_range(-0.3, 0.3) * r, rc.randf_range(-0.3, 0.3) * r, 0.0)
			for i in range(n):
				_tri(vs, cs, top[i], CASSURE, ct, Color(0.95, 0.99, 1.0), top[(i + 1) % n], CASSURE)
		if f0 > 0.0:
			var bas: Array = rings[0][0]
			var cb: Vector3 = base + ax * (h * f0 - rc.randf_range(0.01, 0.05) * h) + b * Vector3(rc.randf_range(-0.3, 0.3) * r, rc.randf_range(-0.3, 0.3) * r, 0.0)
			for i in range(n):
				_tri(vs, cs, bas[(i + 1) % n], CASSURE, cb, Color(0.95, 0.99, 1.0), bas[i], CASSURE)
		if s == 0:
			souche.set_smooth_group(-1)
			for i in range(vs.size()):
				souche.set_color(cs[i])
				souche.add_vertex(vs[i])
			souche.set_smooth_group(0)
			continue
		# un morceau : ses sommets autour de son centre (il tourne sur lui-même)
		var centre := Vector3.ZERO
		for v in vs:
			centre += v
		centre /= float(maxi(vs.size(), 1))
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_smooth_group(-1)
		for i in range(vs.size()):
			st.set_color(cs[i])
			st.add_vertex(vs[i] - centre)
		st.generate_normals()
		var r_moy: float = r * lerpf(0.9, 0.5, clampf((f0 + f1) * 0.5, 0.0, 1.0))
		morceaux.append({"mesh": st.commit(), "centre": centre, "axe": ax, "r": r_moy, "long": h * (f1 - f0), "grand": grand})


static func _tri(vs: Array, cs: Array, a: Vector3, ca: Color, b: Vector3, cb: Color, c: Vector3, cc: Color) -> void:
	vs.append(a)
	cs.append(ca)
	vs.append(b)
	cs.append(cb)
	vs.append(c)
	cs.append(cc)


## L'anneau de la lame à la hauteur « f » (entre deux anneaux du profil : le mélange des deux).
static func _anneau(anneaux: Array, fr: Array, f: float) -> Array:
	for e in range(fr.size() - 1):
		if f <= float(fr[e + 1]) + 0.0001:
			var u: float = clampf((f - float(fr[e])) / (float(fr[e + 1]) - float(fr[e])), 0.0, 1.0)
			var out: Array = []
			for i in range((anneaux[e] as Array).size()):
				out.append((anneaux[e][i] as Vector3).lerp(anneaux[e + 1][i], u))
			return out
	return (anneaux[anneaux.size() - 1] as Array).duplicate()


static func _couleur(cl: Array, fr: Array, f: float) -> Color:
	for e in range(fr.size() - 1):
		if f <= float(fr[e + 1]) + 0.0001:
			return (cl[e] as Color).lerp(cl[e + 1], clampf((f - float(fr[e])) / (float(fr[e + 1]) - float(fr[e])), 0.0, 1.0))
	return cl[cl.size() - 1]


## Un petit éclat de glace (un caillou à facettes, d'un mètre : on le met à l'échelle).
static func _eclat() -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2256
	var p: Array = [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, -1, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]
	for i in range(p.size()):
		p[i] = (p[i] as Vector3) * rng.randf_range(0.45, 0.75) + Vector3(rng.randf_range(-0.12, 0.12), rng.randf_range(-0.12, 0.12), rng.randf_range(-0.12, 0.12))
	var faces: Array = [[0, 2, 4], [4, 2, 1], [1, 2, 5], [5, 2, 0], [4, 3, 0], [1, 3, 4], [5, 3, 1], [0, 3, 5]]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for f in faces:
		for idx in f:
			var q: Vector3 = p[idx]
			st.set_color(Color(0.62, 0.82, 1.0).lerp(Color(0.95, 0.99, 1.0), clampf(q.y + 0.5, 0.0, 1.0)))
			st.add_vertex(q)
	st.generate_normals()
	return st.commit()


## La poudre de givre : un rond flou, blanc bleuté.
static func _poudre() -> QuadMesh:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0.85))
	g.set_color(1, Color(1, 1, 1, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 64
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = tex
	m.albedo_color = Color(0.9, 0.96, 1.0)
	var q := QuadMesh.new()
	q.size = Vector2(0.7, 0.7)
	q.material = m
	return q


# =================================================================== la vie des morceaux

## Le massif « xf » (sa place, son tour, sa taille) vient d'être brisé par un 4x4 qui allait dans le sens
## « dir » à « vitesse » m/s : les morceaux partent.
func lancer(d: Dictionary, xf: Transform3D, dir: Vector3, vitesse: float, mat: Material, s: Node, m: Node = null, rv: Node3D = null) -> void:
	sol = s
	main = m
	rover = rv
	_rng.seed = hash(xf.origin)
	var ech: float = xf.basis.x.length()
	var avant: Vector3 = Vector3(dir.x, 0.0, dir.z).normalized()
	if avant.length() < 0.5:
		avant = Vector3.FORWARD
	var cote: Vector3 = avant.cross(Vector3.UP)
	var y_sol: float = _sol(xf.origin.x, xf.origin.z)
	var choc: float = 1.0 + 0.4 * ech                      # la hauteur du choc (le capot)
	for mo in d["morceaux"]:
		var n := MeshInstance3D.new()
		n.mesh = mo["mesh"]
		n.material_override = mat
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if bool(mo["grand"]) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
		var c: Vector3 = mo["centre"]
		n.transform = Transform3D(xf.basis, xf * c)
		# près du choc, ça part vite et droit devant ; le haut d'une grande lame part moins vite et bascule
		var hp: float = n.position.y - y_sol
		var k: float = clampf(1.0 - (hp - choc) / (7.0 * ech + 0.5), 0.15, 1.0)
		var dehors: Vector3 = Vector3(n.position.x - xf.origin.x, 0.0, n.position.z - xf.origin.z)
		dehors = dehors.normalized() if dehors.length() > 0.05 else cote * (1.0 if _rng.randf() < 0.5 else -1.0)
		var v: Vector3 = avant * vitesse * lerpf(0.3, 1.0, k) * _rng.randf_range(0.85, 1.12)
		v += dehors * _rng.randf_range(1.0, 3.5) + cote * _rng.randf_range(-1.5, 1.5)
		v += Vector3.UP * (_rng.randf_range(1.2, 4.0) * k + 0.4)
		var w: Vector3
		if bool(mo["grand"]) and k < 0.6:
			# (le pied est parti devant : le haut bascule en arrière)
			w = avant.cross(Vector3.UP) * _rng.randf_range(0.7, 1.6)
		else:
			w = Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1), _rng.randf_range(-1, 1)).normalized() * _rng.randf_range(2.0, 6.0) * k
		pieces.append({"n": n, "v": v, "axe": mo["axe"], "w": w, "r": float(mo["r"]) * ech, "ech": ech, "bonds": 0, "dort": false, "grand": bool(mo["grand"]), "pose": false})
	# la grêle de petits éclats
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = d["eclat"]
	mm.instance_count = N_GRELE
	_mm = MultiMeshInstance3D.new()
	_mm.multimesh = mm
	_mm.material_override = mat
	_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mm)
	for i in range(N_GRELE):
		var a: float = _rng.randf() * TAU
		var rr: float = sqrt(_rng.randf()) * 1.6 * ech
		var p: Vector3 = xf.origin + Vector3(cos(a) * rr, 0.0, sin(a) * rr)
		p.y = y_sol + _rng.randf_range(0.3, choc + 2.5 * ech)
		var v2: Vector3 = avant * vitesse * _rng.randf_range(0.25, 0.95)
		v2 += Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-0.2, 1), _rng.randf_range(-1, 1)).normalized() * _rng.randf_range(2.0, 6.5)
		v2.y += _rng.randf_range(0.5, 4.0)
		var sz: float = _rng.randf_range(0.12, 0.45) * (0.6 + 0.4 * ech)
		var b := Basis(Vector3(_rng.randf_range(-1, 1), 1, _rng.randf_range(-1, 1)).normalized(), _rng.randf() * TAU)
		grele.append({"p": p, "v": v2, "b": b, "w": Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1), _rng.randf_range(-1, 1)).normalized() * _rng.randf_range(3.0, 11.0), "s": sz, "bonds": 0, "dort": false})
		mm.set_instance_transform(i, Transform3D(b.scaled(Vector3.ONE * sz), p))
	# la poudre de givre
	poudre = CPUParticles3D.new()
	poudre.mesh = d["poudre_mesh"]
	poudre.amount = 48
	poudre.lifetime = 2.4
	poudre.one_shot = true
	poudre.explosiveness = 0.9
	poudre.local_coords = false
	poudre.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	poudre.emission_sphere_radius = 1.5 * ech
	poudre.direction = (avant + Vector3.UP * 0.6).normalized()
	poudre.spread = 60.0
	poudre.initial_velocity_min = 1.5 + vitesse * 0.12
	poudre.initial_velocity_max = 3.0 + vitesse * 0.4
	poudre.gravity = Vector3(0, -1.2, 0)
	poudre.damping_min = 1.5
	poudre.damping_max = 3.0
	poudre.scale_amount_min = 0.7 * (0.7 + 0.5 * ech)
	poudre.scale_amount_max = 2.0 * (0.7 + 0.5 * ech)
	var rampe := Gradient.new()
	rampe.set_color(0, Color(1, 1, 1, 0.9))
	rampe.set_color(1, Color(1, 1, 1, 0.0))
	poudre.color_ramp = rampe
	add_child(poudre)
	poudre.position = Vector3(xf.origin.x, y_sol + choc + 0.5 * ech, xf.origin.z)
	poudre.emitting = true


func _sol(x: float, z: float) -> float:
	if sol != null and sol.has_method("hauteur"):
		return float(sol.hauteur(x, z))
	return 0.0


func _process(delta: float) -> void:
	avancer_v255(delta)


## Un pas de temps (aussi pour les essais).
func avancer_v255(dt: float) -> void:
	if dt <= 0.0:
		return
	t += dt
	var fonte: float = clampf((t - VIE) / FONTE, 0.0, 1.0)
	if t > VIE + FONTE:
		queue_free()
		return
	# le 4x4 qui passe dessus chasse les morceaux devant lui
	var rv_p := Vector3.INF
	var rv_f := Vector3.ZERO
	var rv_v: float = 0.0
	if rover != null and is_instance_valid(rover) and rover.is_inside_tree():
		rv_p = rover.global_position
		rv_v = absf(float(rover.get("vitesse")))
		var cap: float = float(rover.get("cap"))
		rv_f = Vector3(-sin(cap), 0.0, -cos(cap)) * signf(float(rover.get("vitesse")))
	for pc in pieces:
		var n: MeshInstance3D = pc["n"]
		if not is_instance_valid(n):
			continue
		var r: float = pc["r"]
		if rv_v > 2.0 and rv_p != Vector3.INF:
			_chasser(pc, n.position, r, rv_p, rv_f, rv_v)
		if not bool(pc["dort"]):
			_bouger(pc, n, r, dt)
		if fonte > 0.0:
			n.position.y -= dt * (0.4 + r * 0.5)
			n.scale = Vector3.ONE * float(pc["ech"]) * maxf(0.02, 1.0 - fonte)
	if _mm != null:
		var mm: MultiMesh = _mm.multimesh
		for i in range(grele.size()):
			var g: Dictionary = grele[i]
			if rv_v > 2.0 and rv_p != Vector3.INF:
				_chasser(g, g["p"], float(g["s"]), rv_p, rv_f, rv_v)
			if bool(g["dort"]) and fonte <= 0.0:
				continue
			if not bool(g["dort"]):
				_bouger_grele(g, dt)
			var sc: float = float(g["s"]) * (1.0 - fonte)
			mm.set_instance_transform(i, Transform3D((g["b"] as Basis).scaled(Vector3.ONE * maxf(sc, 0.001)), g["p"]))


## Un morceau en vol, ou qui glisse.
func _bouger(pc: Dictionary, n: MeshInstance3D, r: float, dt: float) -> void:
	var v: Vector3 = pc["v"]
	var w: Vector3 = pc["w"]
	var y_sol: float = _sol(n.position.x, n.position.z)
	# couché, son centre est à une demi-épaisseur du sol
	var repos: float = r * 0.7
	if not bool(pc["pose"]):
		v.y -= GRAVITE * dt
		n.position += v * dt
		if w.length() > 0.001:
			n.basis = Basis(w.normalized(), w.length() * dt) * n.basis
		if n.position.y - repos <= y_sol and v.y < 0.0:
			n.position.y = y_sol + repos
			if v.y < -2.5 and int(pc["bonds"]) < 2:
				# il rebondit, perd de l'élan
				if int(pc["bonds"]) == 0 and bool(pc["grand"]) and sons < 3 and main != null and main.has_method("sfx"):
					sons += 1
					main.sfx("aiguille_chute", n.position, clampf(-14.0 + r * 4.0 - v.y * 0.6, -16.0, -2.0))
				v.y = -v.y * 0.3
				v.x *= 0.55
				v.z *= 0.55
				w *= 0.6
				pc["bonds"] = int(pc["bonds"]) + 1
			else:
				v.y = 0.0
				pc["pose"] = true
	else:
		# il glisse sur la neige, ralentit, se couche
		n.position += Vector3(v.x, 0.0, v.z) * dt
		n.position.y = lerpf(n.position.y, y_sol + repos, clampf(dt * 8.0, 0.0, 1.0))
		var frotte: float = exp(-3.5 * dt)
		v.x *= frotte
		v.z *= frotte
		w *= exp(-5.0 * dt)
		var ax: Vector3 = (n.basis * (pc["axe"] as Vector3)).normalized()
		if absf(ax.y) > 0.02:
			var pivot: Vector3 = ax.cross(Vector3.UP)
			if pivot.length() > 0.001:
				n.basis = Basis(pivot.normalized(), clampf(-asin(clampf(ax.y, -1.0, 1.0)), -2.5 * dt, 2.5 * dt)) * n.basis
		if Vector2(v.x, v.z).length() < 0.05 and absf(ax.y) <= 0.03:
			pc["dort"] = true
	pc["v"] = v
	pc["w"] = w


func _bouger_grele(g: Dictionary, dt: float) -> void:
	var v: Vector3 = g["v"]
	var p: Vector3 = g["p"]
	var s: float = g["s"]
	v.y -= GRAVITE * dt
	p += v * dt
	var w: Vector3 = g["w"]
	if w.length() > 0.001:
		g["b"] = Basis(w.normalized(), w.length() * dt) * (g["b"] as Basis)
	var y_sol: float = _sol(p.x, p.z) + s * 0.35
	if p.y <= y_sol and v.y < 0.0:
		p.y = y_sol
		if v.y < -2.0 and int(g["bonds"]) < 1:
			v = Vector3(v.x * 0.45, -v.y * 0.3, v.z * 0.45)
			g["w"] = w * 0.5
			g["bonds"] = 1
		else:
			v = Vector3.ZERO
			g["dort"] = true
	g["v"] = v
	g["p"] = p


## Le 4x4 rattrape un morceau (en l'air ou couché) : il le chasse devant lui (plus vite que lui, un peu de
## côté, un peu en l'air), plutôt que de passer au travers.
func _chasser(o: Dictionary, p: Vector3, r: float, rv_p: Vector3, rv_f: Vector3, rv_v: float) -> void:
	var rel: Vector3 = p - rv_p
	if rel.y > 2.6 or rel.y < -1.5:
		return
	var devant: float = rel.dot(rv_f)
	var cote: float = absf(rel.dot(rv_f.cross(Vector3.UP)))
	if devant < -2.2 or devant > 2.4 + r * 0.6 or cote > 1.45 + r * 0.6:
		return
	var v: Vector3 = o["v"]
	if v.dot(rv_f) >= rv_v + 0.5:
		return
	var lat: Vector3 = rv_f.cross(Vector3.UP) * (1.0 if rel.dot(rv_f.cross(Vector3.UP)) > 0.0 else -1.0)
	v = rv_f * (rv_v * 1.15 + 1.0) + lat * _rng.randf_range(1.0, 3.0) + Vector3.UP * _rng.randf_range(1.5, 3.0)
	o["v"] = v
	o["dort"] = false
	if o.has("pose"):
		o["pose"] = false
		o["bonds"] = 1
	else:
		o["bonds"] = 0
	if o.has("w"):
		o["w"] = Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1), _rng.randf_range(-1, 1)).normalized() * _rng.randf_range(2.0, 6.0)
	chasses += 1
	if chasses % 5 == 1 and main != null and main.has_method("sfx"):
		main.sfx("glace_craque", p, -12.0)
