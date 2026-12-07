extends RefCounted
## V251 : les voitures flottantes de Néopolis — leurs maillages. Pas de roues : un coussin d'air les porte
## à HOVER au-dessus de la chaussée (quatre patins lumineux dessous, et leur lueur sur le sol).
## Chaque caisse est « tirée » le long de la voiture : à chaque tranche, une section en super-ellipse (le
## bas, le haut des flancs, la largeur suivent le profil du modèle) ; la cabine vitrée est une seconde
## coque posée dessus (le pare-brise, les vitres, la lunette ; le pavillon et le montant milieu sont de la
## couleur de la caisse). Puis les phares, les feux, les plaques, les rétroviseurs-caméras, le lanternon du
## taxi et des Néo-Auto, l'aileron de la sportive.
## Repère : x à droite, y en haut (0 : le sol), l'avant vers -z (comme les nœuds de Godot).
## Un maillage par modèle, six surfaces (SURF) : la caisse (blanche, teinte par la couleur de chaque voiture ;
## le bas de caisse sombre, les bandes des livrées), les vitres, les phares, les feux, les patins, la lueur
## au sol. Les voitures de la circulation sont dessinées ensemble (MultiMesh, circulation_v251).

const HOVER := 0.24
const SURF := ["carrosserie", "vitres", "phares", "feux", "lueur", "coussin", "faisceau"]
const NA := 24                       # points autour d'une section de caisse
const NL := 30                       # tranches le long de la caisse

## Les modèles. w : la demi-largeur (fraction de W/2) ; yb : le dessous ; ys : le haut des flancs (le capot,
## le coffre) ; cab : la cabine (de u0 à u1, le profil du pavillon yr) ; toit : la partie du pavillon peinte ;
## montant : le montant milieu ; n : la rondeur des sections (plus grand : plus carré).
const MODELES := {
	"citadine": {"L": 3.72, "W": 1.74, "n": 4.2, "cn": 4.6, "ct": 0.8,
		"w": [[0.0, 0.64], [0.05, 0.86], [0.15, 0.95], [0.5, 1.0], [0.86, 0.97], [0.95, 0.89], [1.0, 0.68]],
		"yb": [[0.0, 0.26], [0.07, 0.12], [0.5, 0.08], [0.93, 0.12], [1.0, 0.26]],
		"ys": [[0.0, 0.42], [0.05, 0.55], [0.2, 0.66], [0.3, 0.74], [0.6, 0.80], [0.9, 0.79], [0.97, 0.72], [1.0, 0.56]],
		"cab": [0.25, 0.95], "yr": [[0.25, 0.0], [0.42, 1.36], [0.55, 1.44], [0.8, 1.43], [0.9, 1.33], [0.95, 0.0]],
		"toit": [0.46, 0.88], "montant": 0.63, "verre": 2.0},
	"berline": {"L": 4.85, "W": 1.9, "n": 4.2, "cn": 4.6, "ct": 0.78,
		"w": [[0.0, 0.62], [0.05, 0.86], [0.15, 0.96], [0.5, 1.0], [0.85, 0.97], [0.95, 0.88], [1.0, 0.64]],
		"yb": [[0.0, 0.24], [0.07, 0.11], [0.5, 0.07], [0.93, 0.11], [1.0, 0.26]],
		"ys": [[0.0, 0.38], [0.05, 0.52], [0.2, 0.62], [0.33, 0.68], [0.65, 0.76], [0.85, 0.76], [0.95, 0.72], [1.0, 0.56]],
		"cab": [0.30, 0.87], "yr": [[0.30, 0.0], [0.45, 1.22], [0.57, 1.30], [0.69, 1.27], [0.8, 1.04], [0.87, 0.0]],
		"toit": [0.47, 0.71], "montant": 0.58, "verre": 2.0},
	"sportive": {"L": 4.55, "W": 1.96, "n": 4.0, "cn": 4.2, "ct": 0.74,
		"w": [[0.0, 0.58], [0.05, 0.88], [0.2, 0.97], [0.55, 1.0], [0.85, 0.98], [0.96, 0.87], [1.0, 0.62]],
		"yb": [[0.0, 0.18], [0.06, 0.09], [0.5, 0.06], [0.94, 0.09], [1.0, 0.22]],
		"ys": [[0.0, 0.28], [0.06, 0.40], [0.3, 0.53], [0.6, 0.64], [0.88, 0.68], [0.97, 0.65], [1.0, 0.48]],
		"cab": [0.36, 0.81], "yr": [[0.36, 0.0], [0.5, 1.0], [0.6, 1.07], [0.7, 0.98], [0.81, 0.0]],
		"toit": [0.52, 0.66], "montant": -1.0, "aileron": true, "verre": 2.0},
	"utilitaire": {"L": 5.2, "W": 2.0, "n": 7.0, "cn": 8.0, "ct": 0.96,
		"w": [[0.0, 0.72], [0.04, 0.9], [0.12, 0.97], [0.5, 1.0], [0.95, 1.0], [1.0, 0.96]],
		"yb": [[0.0, 0.30], [0.06, 0.14], [0.5, 0.11], [0.97, 0.14], [1.0, 0.2]],
		"ys": [[0.0, 0.48], [0.05, 0.70], [0.15, 0.92], [0.24, 1.0], [1.0, 1.0]],
		"cab": [0.18, 1.0], "yr": [[0.18, 0.0], [0.26, 1.98], [0.31, 2.16], [0.6, 2.2], [0.99, 2.2], [1.0, 0.0]],
		"toit": [0.27, 1.0], "montant": -1.0, "verre": 0.37, "bande": Color(0.12, 0.62, 0.9)},
	"taxi": {"base": "berline", "taxi": true},
	"neoauto": {"base": "citadine", "neo": true},
}

## Les couleurs de la circulation (le blanc, le noir, le gris l'emportent, comme dans la vie)
const COULEURS := [Color(0.93, 0.93, 0.95), Color(0.93, 0.93, 0.95), Color(0.05, 0.05, 0.06), Color(0.05, 0.05, 0.06),
	Color(0.62, 0.64, 0.67), Color(0.62, 0.64, 0.67), Color(0.3, 0.31, 0.33), Color(0.08, 0.16, 0.38), Color(0.55, 0.06, 0.08),
	Color(0.85, 0.86, 0.82), Color(0.42, 0.08, 0.45), Color(0.05, 0.42, 0.5), Color(0.75, 0.55, 0.12)]

const SOMBRE := Color(0.11, 0.11, 0.12)
const NOIR_BRILLANT := Color(0.025, 0.025, 0.03)
const JAUNE_TAXI := Color(0.98, 0.76, 0.08)
const CYAN := Color(0.15, 0.8, 1.0)

static var _cache: Dictionary = {}
static var _mats: Dictionary = {}


## Les paramètres d'un modèle (le taxi et la Néo-Auto prennent ceux de leur base)
static func params(nom: String) -> Dictionary:
	var m: Dictionary = MODELES[nom]
	if m.has("base"):
		var b: Dictionary = (MODELES[str(m["base"])] as Dictionary).duplicate()
		for k in m:
			b[k] = m[k]
		return b
	return m


static func longueur(nom: String) -> float:
	return float(params(nom)["L"])


static func largeur(nom: String) -> float:
	return float(params(nom)["W"])


## Un profil : interpolation douce et sans dépassement (Hermite monotone, Fritsch-Carlson) entre ses points
## [u, valeur]
static func _prof(pts: Array, u: float) -> float:
	var n: int = pts.size()
	if u <= float(pts[0][0]):
		return float(pts[0][1])
	if u >= float(pts[n - 1][0]):
		return float(pts[n - 1][1])
	var i: int = 0
	while i < n - 2 and u > float(pts[i + 1][0]):
		i += 1
	var u0: float = pts[i][0]
	var u1: float = pts[i + 1][0]
	var v0: float = pts[i][1]
	var v1: float = pts[i + 1][1]
	var d: float = (v1 - v0) / (u1 - u0)
	var m0: float = _pente(pts, i)
	var m1: float = _pente(pts, i + 1)
	if d == 0.0:
		m0 = 0.0
		m1 = 0.0
	else:
		var a: float = m0 / d
		var b: float = m1 / d
		var r: float = a * a + b * b
		if r > 9.0:
			var t0: float = 3.0 / sqrt(r)
			m0 = t0 * a * d
			m1 = t0 * b * d
	var h: float = u1 - u0
	var t: float = (u - u0) / h
	var t2: float = t * t
	var t3: float = t2 * t
	return (2.0 * t3 - 3.0 * t2 + 1.0) * v0 + (t3 - 2.0 * t2 + t) * h * m0 + (-2.0 * t3 + 3.0 * t2) * v1 + (t3 - t2) * h * m1


## La pente d'un profil en son point k (nulle s'il change de sens là)
static func _pente(pts: Array, k: int) -> float:
	var n: int = pts.size()
	var dg: float = (float(pts[k][1]) - float(pts[k - 1][1])) / (float(pts[k][0]) - float(pts[k - 1][0])) if k > 0 else NAN
	var dd: float = (float(pts[k + 1][1]) - float(pts[k][1])) / (float(pts[k + 1][0]) - float(pts[k][0])) if k < n - 1 else NAN
	if is_nan(dg):
		return dd
	if is_nan(dd):
		return dg
	if dg * dd <= 0.0:
		return 0.0
	return (dg + dd) * 0.5


static func _se(c: float, n: float) -> float:
	return signf(c) * pow(absf(c), 2.0 / n)


## Le maillage d'un modèle (mis en cache) ; « dedans » : la Néo-Auto qu'on conduit (vitres teintées qu'on voit
## des deux côtés, et l'intérieur : sièges, tableau de bord, volant)
static func maillage(nom: String, dedans: bool = false) -> ArrayMesh:
	var cle: String = nom + ("_dedans" if dedans else "")
	if _cache.has(cle):
		return _cache[cle]
	var p: Dictionary = params(nom)
	var sts: Dictionary = {}
	for s in SURF:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		sts[s] = st
	_caisse(sts, p)
	_cabine(sts, p)
	_details(sts, p)
	if dedans:
		_interieur(sts, p)
	var am := ArrayMesh.new()
	for s in SURF:
		var st: SurfaceTool = sts[s]
		st.generate_tangents()
		st.commit(am)
		am.surface_set_name(am.get_surface_count() - 1, s)
	_cache[cle] = am
	return am


## Un quadrilatère (a b c d dans l'ordre du tour), normales par sommet, une couleur
static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, na: Vector3, nb: Vector3, nc: Vector3, nd: Vector3, col: Color, uv: Rect2 = Rect2(0, 0, 1, 1)) -> void:
	var n: Vector3 = (b - a).cross(c - a)
	var vs: Array = [[a, na, uv.position], [b, nb, Vector2(uv.end.x, uv.position.y)], [c, nc, uv.end], [d, nd, Vector2(uv.position.x, uv.end.y)]]
	# l'ordre des sommets selon la normale moyenne (Godot : face avant dans le sens des aiguilles d'une montre)
	if n.dot(na + nb + nc + nd) > 0.0:
		vs = [vs[0], vs[3], vs[2], vs[1]]
	for k in [0, 1, 2, 0, 2, 3]:
		st.set_color(col)
		st.set_normal(vs[k][1])
		st.set_uv(vs[k][2])
		st.add_vertex(vs[k][0])


## Une boîte (centre, taille, base), une couleur
static func _boite(st: SurfaceTool, c: Vector3, t: Vector3, b: Basis, col: Color) -> void:
	var h: Vector3 = t * 0.5
	for f in [[Vector3.RIGHT, Vector3.BACK, Vector3.UP], [Vector3.LEFT, Vector3.FORWARD, Vector3.UP], [Vector3.UP, Vector3.RIGHT, Vector3.BACK],
			[Vector3.DOWN, Vector3.RIGHT, Vector3.FORWARD], [Vector3.BACK, Vector3.LEFT, Vector3.UP], [Vector3.FORWARD, Vector3.RIGHT, Vector3.UP]]:
		var n: Vector3 = f[0]
		var u: Vector3 = f[1]
		var v: Vector3 = f[2]
		var o: Vector3 = Vector3(n.x * h.x, n.y * h.y, n.z * h.z)
		var hu: Vector3 = Vector3(u.x * h.x, u.y * h.y, u.z * h.z)
		var hv: Vector3 = Vector3(v.x * h.x, v.y * h.y, v.z * h.z)
		var nw: Vector3 = (b * n).normalized()
		_quad(st, c + b * (o - hu - hv), c + b * (o + hu - hv), c + b * (o + hu + hv), c + b * (o - hu + hv), nw, nw, nw, nw, col)


## Un disque à plat (vers « haut »)
static func _disque(st: SurfaceTool, c: Vector3, r: float, haut: Vector3, col: Color, seg: int = 12) -> void:
	var a: Vector3 = haut.cross(Vector3.FORWARD if absf(haut.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT).normalized()
	var b: Vector3 = haut.cross(a).normalized()
	for i in range(seg):
		var t0: float = TAU * i / seg
		var t1: float = TAU * (i + 1) / seg
		var p0: Vector3 = c + (a * cos(t0) + b * sin(t0)) * r
		var p1: Vector3 = c + (a * cos(t1) + b * sin(t1)) * r
		_quad(st, c, p0, p1, c, haut, haut, haut, haut, col)


## La couleur de la caisse en un point (le bas de caisse sombre, les livrées)
static func _teinte(p: Dictionary, x: float, y: float, u: float, cote: float) -> Color:
	if y < HOVER + 0.27:
		return SOMBRE
	# le « visage » : une bande noire brillante derrière les phares, une autre derrière les feux
	if u < 0.07 or u > 0.93:
		var yb: float = _prof(p["yb"], u) + HOVER
		var ys: float = _prof(p["ys"], u) + HOVER
		var yl: float = yb + (ys - yb) * (0.66 if u < 0.5 else 0.72)
		if absf(y - yl) < 0.065:
			return NOIR_BRILLANT
	if bool(p.get("neo", false)) and y > HOVER + 0.46 and y < HOVER + 0.58 and absf(cote) > 0.5:
		return CYAN
	if p.has("bande") and y > HOVER + 1.2 and y < HOVER + 1.62 and u > 0.42 and u < 0.95 and absf(cote) > 0.6:
		return p["bande"]
	return Color.WHITE


## La caisse : NL tranches, NA points autour ; les deux bouts fermés
static func _caisse(sts: Dictionary, p: Dictionary) -> void:
	var st: SurfaceTool = sts["carrosserie"]
	var L: float = p["L"]
	var W: float = p["W"]
	var n: float = p["n"]
	var g: Array = []
	var nrm: Array = []
	for i in range(NL + 1):
		var u: float = float(i) / NL
		u = u * u * (3.0 - 2.0 * u) * 0.35 + u * 0.65          # plus de tranches aux deux bouts
		var w: float = _prof(p["w"], u) * W * 0.5
		var yb: float = _prof(p["yb"], u) + HOVER
		var ys: float = _prof(p["ys"], u) + HOVER
		var z: float = -L * 0.5 + u * L
		var anneau: Array = []
		for j in range(NA + 1):
			var t: float = TAU * float(j) / NA
			var x: float = w * _se(cos(t), n)
			var y: float = (yb + ys) * 0.5 + (ys - yb) * 0.5 * _se(sin(t), n + 2.2)
			anneau.append(Vector3(x, y, z))
		g.append(anneau)
	for i in range(NL + 1):
		var ln: Array = []
		for j in range(NA + 1):
			var a: Vector3 = g[mini(i + 1, NL)][j] - g[maxi(i - 1, 0)][j]
			var b: Vector3 = g[i][(j + 1) % NA] - g[i][(j - 1 + NA) % NA]
			var nv: Vector3 = a.cross(b).normalized()
			var c: Vector3 = g[i][j]
			var mid: Vector3 = Vector3(0.0, (float(g[i][NA >> 2].y) + float(g[i][(3 * NA) >> 2].y)) * 0.5, c.z)
			if nv.dot(c - mid) < 0.0:
				nv = -nv
			# aux deux bouts, la normale penche vers l'avant (ou l'arrière)
			if i == 0 or i == NL:
				nv = (nv + Vector3(0, 0, -1.0 if i == 0 else 1.0) * 0.6).normalized()
			ln.append(nv)
		nrm.append(ln)
	for i in range(NL):
		var u: float = (float(i) + 0.5) / NL
		for j in range(NA):
			var a: Vector3 = g[i][j]
			var b: Vector3 = g[i][j + 1]
			var c: Vector3 = g[i + 1][j + 1]
			var d: Vector3 = g[i + 1][j]
			var m: Vector3 = (a + b + c + d) * 0.25
			var col: Color = _teinte(p, m.x, m.y, u, cos(TAU * (float(j) + 0.5) / NA))
			_quad(st, a, b, c, d, nrm[i][j], nrm[i][j + 1], nrm[i + 1][j + 1], nrm[i + 1][j], col)
	# les bouts : un éventail vers le milieu
	for i in [0, NL]:
		var cz: float = float(g[i][0].z)
		var cy: float = (float(g[i][NA >> 2].y) + float(g[i][(3 * NA) >> 2].y)) * 0.5
		var cc := Vector3(0.0, cy, cz + (0.03 if i == 0 else -0.03))
		var nb: Vector3 = Vector3(0, 0, -1.0 if i == 0 else 1.0)
		for j in range(NA):
			var a2: Vector3 = g[i][j]
			var b2: Vector3 = g[i][j + 1]
			var col2: Color = _teinte(p, 0.0, (a2.y + b2.y + cc.y) / 3.0, 0.0 if i == 0 else 1.0, 0.0)
			_quad(st, cc, a2, b2, cc, nb, (nrm[i][j] as Vector3).lerp(nb, 0.5).normalized(), (nrm[i][j + 1] as Vector3).lerp(nb, 0.5).normalized(), nb, col2)


## La cabine : le pare-brise, les vitres, la lunette ; le pavillon et le montant milieu peints
static func _cabine(sts: Dictionary, p: Dictionary) -> void:
	var L: float = p["L"]
	var W: float = p["W"]
	var u0: float = p["cab"][0]
	var u1: float = p["cab"][1]
	var nc: int = 22
	var na: int = 14
	var g: Array = []
	for i in range(nc + 1):
		var u: float = lerpf(u0, u1, float(i) / nc)
		var w: float = _prof(p["w"], u) * W * 0.5
		var ys: float = _prof(p["ys"], u) + HOVER - 0.03
		var yr: float = ys + 0.03
		if i > 0 and i < nc:
			yr = maxf(_prof(p["yr"], u) + HOVER, ys + 0.03)
		var z: float = -L * 0.5 + u * L
		var wb: float = w * 0.96
		var wt: float = w * float(p.get("ct", 0.78))
		var cn: float = float(p.get("cn", 4.0))
		var anneau: Array = []
		for j in range(na + 1):
			var t: float = PI * float(j) / na
			var s: float = _se(sin(t), cn)
			var x: float = lerpf(wb, wt, s) * _se(cos(t), cn)
			anneau.append(Vector3(x, ys + (yr - ys) * s, z))
		g.append(anneau)
	var nrm: Array = []
	for i in range(nc + 1):
		var ln: Array = []
		for j in range(na + 1):
			var a: Vector3 = g[mini(i + 1, nc)][j] - g[maxi(i - 1, 0)][j]
			var b: Vector3 = g[i][mini(j + 1, na)] - g[i][maxi(j - 1, 0)]
			var nv: Vector3 = a.cross(b).normalized()
			var c: Vector3 = g[i][j]
			if nv.dot(c - Vector3(0.0, float(g[i][0].y), c.z)) < 0.0:
				nv = -nv
			ln.append(nv)
		nrm.append(ln)
	var toit: Array = p["toit"]
	var mt: float = float(p.get("montant", -1.0))
	for i in range(nc):
		var u: float = lerpf(u0, u1, (float(i) + 0.5) / nc)
		for j in range(na):
			var t: float = PI * (float(j) + 0.5) / na
			var dessus: bool = absf(t - PI * 0.5) < 0.62
			var peint: bool = (dessus and u > float(toit[0]) and u < float(toit[1])) or (mt > 0.0 and absf(u - mt) < 0.018 and not dessus) or u > float(p.get("verre", 2.0))
			var st: SurfaceTool = sts["carrosserie"] if peint else sts["vitres"]
			var mq: Vector3 = (g[i][j] + g[i][j + 1] + g[i + 1][j + 1] + g[i + 1][j]) * 0.25
			var col: Color = _teinte(p, mq.x, mq.y, u, cos(t)) if peint else Color.WHITE
			_quad(st, g[i][j], g[i][j + 1], g[i + 1][j + 1], g[i + 1][j], nrm[i][j], nrm[i][j + 1], nrm[i + 1][j + 1], nrm[i + 1][j], col)


## Le bord de la caisse à la hauteur y (tranche u) : la super-ellipse de la section, résolue en x
static func _bord(p: Dictionary, u: float, y: float) -> float:
	var w: float = _prof(p["w"], u) * float(p["W"]) * 0.5
	var yb: float = _prof(p["yb"], u) + HOVER
	var ys: float = _prof(p["ys"], u) + HOVER
	var n: float = p["n"]
	var yy: float = clampf(absf((y - (yb + ys) * 0.5) / maxf((ys - yb) * 0.5, 0.01)), 0.0, 1.0)
	return w * pow(maxf(1.0 - pow(yy, n + 2.2), 0.0), 1.0 / n)


## Un ruban posé sur le flanc (côté s), de u0 à u1, entre les hauteurs y0 et y1 (au-dessus du sol) ; « pas » :
## des carreaux de cette longueur, une fois sur deux (le damier du taxi)
static func _ruban(st: SurfaceTool, p: Dictionary, s: float, u0: float, u1: float, y0: float, y1: float, col: Color, pas: float = 0.0, decale: bool = false) -> void:
	var L: float = p["L"]
	var k: int = maxi(2, int(ceil((u1 - u0) * L / 0.12)))
	if pas > 0.0:
		k = int(floor((u1 - u0) * L / pas))
	for i in range(k):
		if pas > 0.0 and (i + (1 if decale else 0)) % 2 == 1:
			continue
		var ua: float = lerpf(u0, u1, float(i) / k)
		var ub: float = lerpf(u0, u1, float(i + 1) / k)
		var ym: float = (y0 + y1) * 0.5
		var xa: float = s * (_bord(p, ua, ym) + 0.005)
		var xb: float = s * (_bord(p, ub, ym) + 0.005)
		var za: float = -L * 0.5 + ua * L
		var zb: float = -L * 0.5 + ub * L
		var nrm: Vector3 = Vector3(s, 0.0, (xa - xb) * s / maxf(zb - za, 0.001)).normalized()
		_quad(st, Vector3(xa, y0, za), Vector3(xb, y0, zb), Vector3(xb, y1, zb), Vector3(xa, y1, za), nrm, nrm, nrm, nrm, col)


## Les phares, les feux, les plaques, les patins, les rétroviseurs, le lanternon, l'aileron, la lueur au sol
static func _details(sts: Dictionary, p: Dictionary) -> void:
	var L: float = p["L"]
	var W: float = p["W"]
	var car: SurfaceTool = sts["carrosserie"]
	var ph: SurfaceTool = sts["phares"]
	var fx: SurfaceTool = sts["feux"]
	var lu: SurfaceTool = sts["lueur"]
	var blanc := Color(0.85, 0.93, 1.0)
	var rouge := Color(1.0, 0.07, 0.05)
	for bout in [0.0, 1.0]:
		var avant: bool = bout < 0.5
		var u: float = 0.012 if avant else 0.988
		var w: float = _prof(p["w"], u) * W * 0.5
		var yb: float = _prof(p["yb"], u) + HOVER
		var ys: float = _prof(p["ys"], u) + HOVER
		var z: float = -L * 0.5 + u * L + (-0.012 if avant else 0.012)
		var y: float = yb + (ys - yb) * (0.66 if avant else 0.72)
		var st: SurfaceTool = ph if avant else fx
		# la barre lumineuse d'un bord à l'autre
		_boite(st, Vector3(0.0, y, z), Vector3(w * 1.7, 0.034, 0.04), Basis(), blanc if avant else rouge)
		# les blocs des coins
		var u2: float = 0.04 if avant else 0.962
		var w2: float = _prof(p["w"], u2) * W * 0.5
		var z2: float = -L * 0.5 + u2 * L
		var y2: float = _prof(p["yb"], u2) + HOVER + (_prof(p["ys"], u2) - _prof(p["yb"], u2)) * (0.66 if avant else 0.72)
		for s in [-1.0, 1.0]:
			var b2 := Basis(Vector3.UP, s * (0.32 if avant else -0.32))
			_boite(st, Vector3(s * w2 * 0.72, y2, z2 + (-0.035 if avant else 0.035)), Vector3(0.42, 0.045, 0.06), b2, blanc if avant else rouge)
		# la plaque (bord sombre, fond clair) sous la barre
		var yp: float = yb + (ys - yb) * 0.32
		_boite(car, Vector3(0.0, yp, z + (-0.004 if avant else 0.004)), Vector3(0.46, 0.13, 0.03), Basis(), SOMBRE)
		_boite(car, Vector3(0.0, yp, z + (-0.02 if avant else 0.02)), Vector3(0.42, 0.1, 0.006), Basis(), Color(0.9, 0.9, 0.86))
	# les patins du coussin d'air (quatre disques sous la caisse, leur anneau lumineux)
	var ybm: float = _prof(p["yb"], 0.5) + HOVER
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var c := Vector3(sx * W * 0.3, ybm - 0.012, sz * L * 0.3)
			_disque(car, c + Vector3.DOWN * 0.004, 0.2, Vector3.DOWN, SOMBRE, 14)
			_disque(lu, c + Vector3.DOWN * 0.012, 0.13, Vector3.DOWN, CYAN, 14)
	# le liseré lumineux le long du bas de caisse ; la baguette noire sous les vitres ; le damier du taxi
	for s in [-1.0, 1.0]:
		_ruban(lu, p, s, 0.18, 0.84, HOVER + 0.19, HOVER + 0.205, CYAN)
		var uc0: float = float(p["cab"][0]) + 0.04
		var uc1: float = minf(float(p["cab"][1]), float(p.get("verre", 2.0))) - 0.03
		var yc: float = _prof(p["ys"], (uc0 + uc1) * 0.5) + HOVER
		_ruban(car, p, s, uc0, uc1, yc - 0.075, yc - 0.045, NOIR_BRILLANT)
		if bool(p.get("taxi", false)):
			_ruban(car, p, s, 0.33, 0.83, HOVER + 0.47, HOVER + 0.52, SOMBRE, 0.05, false)
			_ruban(car, p, s, 0.33, 0.83, HOVER + 0.52, HOVER + 0.57, SOMBRE, 0.05, true)
	# les rétroviseurs-caméras, au pied du pare-brise
	var ua: float = float(p["cab"][0]) + 0.045
	var wa: float = _prof(p["w"], ua) * W * 0.5
	var ya: float = _prof(p["ys"], ua) + HOVER
	for s2 in [-1.0, 1.0]:
		# (une petite caméra sur un bras court, au pied du montant)
		_boite(car, Vector3(s2 * (wa * 0.97), ya + 0.03, -L * 0.5 + ua * L + 0.03), Vector3(0.1, 0.025, 0.04), Basis(), SOMBRE)
		_boite(car, Vector3(s2 * (wa * 0.97 + 0.07), ya + 0.045, -L * 0.5 + ua * L + 0.03), Vector3(0.09, 0.05, 0.1), Basis(Vector3.UP, s2 * 0.15), Color.WHITE)
	# le lanternon (taxi : jaune ; Néo-Auto : cyan, plus long)
	var yr_max: float = 0.0
	for k in range(21):
		yr_max = maxf(yr_max, _prof(p["yr"], lerpf(float(p["cab"][0]), float(p["cab"][1]), float(k) / 20.0)))
	var ut: float = (float(p["toit"][0]) + float(p["toit"][1])) * 0.5
	var yt: float = _prof(p["yr"], ut) + HOVER
	if bool(p.get("taxi", false)):
		_boite(car, Vector3(0.0, yt + 0.02, -L * 0.5 + ut * L), Vector3(0.56, 0.03, 0.24), Basis(), SOMBRE)
		_boite(ph, Vector3(0.0, yt + 0.1, -L * 0.5 + ut * L), Vector3(0.52, 0.13, 0.2), Basis(), JAUNE_TAXI)
	if bool(p.get("neo", false)):
		_boite(car, Vector3(0.0, yt + 0.015, -L * 0.5 + ut * L), Vector3(0.95, 0.025, 0.26), Basis(), SOMBRE)
		_boite(lu, Vector3(0.0, yt + 0.06, -L * 0.5 + ut * L), Vector3(0.9, 0.06, 0.2), Basis(), CYAN)
	# l'aileron de la sportive
	if bool(p.get("aileron", false)):
		var uq: float = 0.95
		var yq: float = _prof(p["ys"], uq) + HOVER
		var zq: float = -L * 0.5 + uq * L
		_boite(car, Vector3(0.0, yq + 0.16, zq), Vector3(W * 0.82, 0.03, 0.22), Basis(Vector3.RIGHT, -0.08), Color.WHITE)
		for s3 in [-1.0, 1.0]:
			_boite(car, Vector3(s3 * W * 0.3, yq + 0.08, zq), Vector3(0.03, 0.15, 0.1), Basis(), SOMBRE)
		_boite(fx, Vector3(0.0, yq + 0.178, zq + 0.11), Vector3(W * 0.6, 0.012, 0.012), Basis(), rouge)
	# la lueur du coussin d'air, sur le sol
	var co: SurfaceTool = sts["coussin"]
	var hx: float = W * 0.75
	var hz: float = L * 0.62
	var y0: float = 0.04
	_quad(co, Vector3(-hx, y0, -hz), Vector3(hx, y0, -hz), Vector3(hx, y0, hz), Vector3(-hx, y0, hz), Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP, Color.WHITE)
	# la nuit, la tache des phares devant (un trapèze de 9 m)
	var fa: SurfaceTool = sts["faisceau"]
	var z0: float = -L * 0.5 - 0.3
	_quad(fa, Vector3(-W * 0.45, 0.045, z0), Vector3(W * 0.45, 0.045, z0), Vector3(W * 1.1, 0.045, z0 - 9.0), Vector3(-W * 1.1, 0.045, z0 - 9.0),
		Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP, Color.WHITE, Rect2(0, 0, 1, 1))


## L'intérieur (la Néo-Auto qu'on conduit) : deux sièges, le tableau de bord et son écran, le volant
static func _interieur(sts: Dictionary, p: Dictionary) -> void:
	var L: float = p["L"]
	var car: SurfaceTool = sts["carrosserie"]
	var lu: SurfaceTool = sts["lueur"]
	var ys: float = _prof(p["ys"], 0.55) + HOVER
	var zs: float = -L * 0.5 + 0.55 * L
	var tissu := Color(0.16, 0.17, 0.19)
	for s in [-1.0, 1.0]:
		_boite(car, Vector3(s * 0.38, ys - 0.28, zs), Vector3(0.5, 0.12, 0.5), Basis(), tissu)
		_boite(car, Vector3(s * 0.38, ys + 0.08, zs + 0.27), Vector3(0.5, 0.62, 0.1), Basis(Vector3.RIGHT, -0.18), tissu)
	# le tableau de bord, sous le pare-brise
	var ud: float = float(p["cab"][0]) + 0.08
	var yd: float = _prof(p["ys"], ud) + HOVER
	var zd: float = -L * 0.5 + ud * L
	_boite(car, Vector3(0.0, yd - 0.1, zd + 0.1), Vector3(1.4, 0.2, 0.4), Basis(), Color(0.08, 0.08, 0.09))
	_boite(lu, Vector3(0.12, yd + 0.02, zd + 0.22), Vector3(0.5, 0.16, 0.012), Basis(Vector3.RIGHT, -0.5), Color(0.15, 0.55, 0.8))
	# le volant (un arceau), devant la place de gauche
	_boite(car, Vector3(-0.38, yd + 0.02, zd + 0.42), Vector3(0.36, 0.05, 0.05), Basis(Vector3.RIGHT, -0.4), Color(0.06, 0.06, 0.07))
	for s2 in [-1.0, 1.0]:
		_boite(car, Vector3(-0.38 + s2 * 0.17, yd - 0.06, zd + 0.39), Vector3(0.04, 0.18, 0.04), Basis(Vector3.RIGHT, -0.4), Color(0.06, 0.06, 0.07))


# =================================================================== les matières

## Les matières des six surfaces ; « dedans » : la voiture qu'on conduit (vitres teintées, des deux côtés)
static func materiaux(dedans: bool = false) -> Dictionary:
	var cle: String = "dedans" if dedans else "dehors"
	if _mats.has(cle):
		return _mats[cle]
	var m := {}
	var caisse := StandardMaterial3D.new()
	caisse.vertex_color_use_as_albedo = true
	caisse.metallic = 0.45
	caisse.roughness = 0.24
	caisse.clearcoat_enabled = true
	caisse.clearcoat = 0.9
	caisse.clearcoat_roughness = 0.08
	if dedans:
		caisse.cull_mode = BaseMaterial3D.CULL_DISABLED
	m["carrosserie"] = caisse
	var vitre := StandardMaterial3D.new()
	vitre.albedo_color = Color(0.04, 0.05, 0.065)
	vitre.metallic = 0.85
	vitre.roughness = 0.04
	if dedans:
		vitre.albedo_color = Color(0.06, 0.09, 0.12, 0.32)
		vitre.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		vitre.cull_mode = BaseMaterial3D.CULL_DISABLED
		vitre.metallic = 0.6
	m["vitres"] = vitre
	var sh: Shader = load("res://shaders/phares_v251.gdshader")
	for s in ["phares", "feux", "lueur"]:
		var sm := ShaderMaterial.new()
		sm.shader = sh
		sm.set_shader_parameter("force", 1.0 if s != "lueur" else 0.8)
		m[s] = sm
	var co := ShaderMaterial.new()
	co.shader = load("res://shaders/coussin_v251.gdshader")
	m["coussin"] = co
	var fs := ShaderMaterial.new()
	fs.shader = load("res://shaders/faisceau_v251.gdshader")
	m["faisceau"] = fs
	_mats[cle] = m
	return m


## Le soir tombe : les lumières des voitures (toutes) brillent plus fort
static func nuit(n: float) -> void:
	for cle in _mats:
		var m: Dictionary = _mats[cle]
		for s in ["phares", "feux", "lueur", "coussin", "faisceau"]:
			(m[s] as ShaderMaterial).set_shader_parameter("nuit", n)


## Un nœud qui porte une voiture (les matières posées surface par surface)
static func noeud(nom: String, dedans: bool = false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "Voiture_" + nom
	mi.mesh = maillage(nom, dedans)
	var mats: Dictionary = materiaux(dedans)
	for i in range(SURF.size()):
		mi.set_surface_override_material(i, mats[SURF[i]])
	return mi
