extends Node3D
## V263 : la cour et les fêtes de Haute-Gelée (le chantier « un royaume digne d'un grand peuple » : V261 la
## capitale, V262 les monuments, V263 la cour et les fêtes). Ce script bâtit, et fait vivre :
##  - le Corps de garde, au bout de l'avenue des Processions (à côté de l'Arche des Quatorze) : un pavillon blanc
##    au toit bleu, deux guérites ; deux fois par jour (10 h et 16 h), LA RELÈVE DE LA GARDE : un détachement
##    (le capitaine, le porte-drapeau, deux tambours, huit gardes à bonnet à poil) en sort, remonte l'avenue au
##    pas, fait le tour de la fontaine, va jusqu'à la grille du palais (roulement de tambours, salut), puis
##    redescend et rentre. Sa place se calcule d'après l'heure : on peut arriver au milieu du défilé ;
##  - la fête, chaque soir (de 22 h à 3 h) sur la place de la Grande Gelée : des guirlandes de lampions entre les
##    réverbères, le kiosque à musique (sa fanfare de Blobs joue ce soir-là), les habitants qui dansent le Grand
##    Tremblement autour de la fontaine (leurs agendas), et les feux dans le ciel au-dessus de l'île (on les voit
##    d'en bas) ;
##  - le Jardin des Jeux (à l'est, vers le bord) : le trampoline de gelée (encastré dans l'herbe : on y rebondit
##    à 3 m) et la course de rebonds (sept colonnes coiffées de gelée, de plus en plus hautes, jusqu'au podium :
##    un chronomètre, un record, des prix ; qui touche l'herbe entre deux colonnes recommence).
## La géométrie va dans les maillages de l'île (ile_blobs.gd : clés « matière|cour », « matière|jeux ») ; les
## figurants (le détachement, la fanfare) sont des corps de Blobs (pnj_blob_v257.gd) sans cerveau.

const Outils = preload("res://scripts/planete_v222/rover.gd")
const Blob = preload("res://scripts/pnj/pnj_blob_v257.gd")
const Monuments = preload("res://scripts/planete_v222/monuments_v262.gd")

const BLANC := Color(0.97, 0.95, 1.0)
const CREME := Color(0.97, 0.92, 0.84)
const OR := Color(1.0, 0.8, 0.3)
const BLEU := Color(0.16, 0.22, 0.68)
const ROUGE := Color(0.72, 0.12, 0.2)
const PIERRE := Color(0.9, 0.88, 0.95)
const LAMPIONS := [Color(1.0, 0.55, 0.75), Color(1.0, 0.86, 0.4), Color(0.55, 0.75, 1.0), Color(0.6, 1.0, 0.7), Color(1.0, 0.7, 0.4)]

const CG_XZ := Vector2(-15.0, 113.7)  # le Corps de garde (x vers l'est, z vers le sud, depuis le milieu de la place)
const KIOSQUE_A := 2.36               # le kiosque, sur la place
const KIOSQUE_R := 20.0
const R_KIOSQUE := 3.6
const JARDIN_A := 0.44                # le Jardin des Jeux
const JARDIN_R := 104.0
const R_TRAMPO := 3.0
const SAUT_TRAMPO := 11.0             # m/s : on monte d'environ 3,4 m
const SAUT_PLOT := 9.5                # m/s : 2,5 m au-dessus de la colonne
const R_PLOT := 1.05
## La course de rebonds : les colonnes (x à droite, z devant, dans le repère du jardin ; la hauteur du dessus).
const PLOTS := [Vector3(5.0, 0.05, 8.0), Vector3(7.6, 1.0, 6.4), Vector3(9.8, 1.7, 4.4), Vector3(11.2, 2.4, 1.8),
	Vector3(11.6, 2.0, -1.2), Vector3(10.6, 2.8, -4.0), Vector3(8.4, 3.3, -6.0)]
const PODIUM := Vector3(5.6, 2.6, -7.6)
const R_PODIUM := 1.8
## La relève : les heures, le pas (m/s), la cérémonie (s), le détachement (rôle, rang, côté).
const RELEVES := [10.0, 16.0]
const PAS := 2.0
const CEREMONIE := 14.0
const DETACHEMENT := [["capitaine", 0, 0.0], ["drapeau", 1, 0.0], ["tambour", 2, -0.65], ["tambour", 2, 0.65],
	["garde", 3, -0.65], ["garde", 3, 0.65], ["garde", 4, -0.65], ["garde", 4, 0.65], ["garde", 5, -0.65], ["garde", 5, 0.65],
	["garde", 6, -0.65], ["garde", 6, 0.65]]
const ECART_RANG := 1.6
const FETE_DEBUT := 22.0
const FETE_FIN := 3.0

var ile: Node3D
var blobs: Node                       # blobs.gd (main, planete, l'heure)
var corps_garde := Vector3.ZERO       # le milieu du Corps de garde (au sol)
var porte_cg := Vector3.ZERO          # sa porte
var kiosque := Vector3.ZERO
var jardin := Vector3.ZERO
var f_jardin := Vector3.ZERO          # vers où regarde le jardin (vers le milieu de l'île)
var trampoline := Vector3.ZERO        # le dessus de la gelée
var plots: Array = []                 # le dessus de chaque colonne (monde)
var podium := Vector3.ZERO            # le dessus du podium
var tableau := Vector3.ZERO           # le tableau des records (où l'on se tient pour le lire)
var chemin: Array = []                # le trajet de la relève (lissé), de la porte du Corps de garde à la grille
var longueur: float = 0.0
## La course : « » (rien), « en_cours » ; le dernier plot touché ; le départ (s, temps du jeu) ; le record (s).
var course: String = ""
var plot_touche: int = -1
var depart: float = 0.0
var record: float = 0.0
var courses_finies: int = 0
var dernier_temps: float = 0.0
var rebonds: int = 0                  # combien de rebonds (le trampoline et les colonnes), pour les essais
var _rebond_t: float = 0.0
var _defile: Array = []               # [nœud, rôle, rang, côté]
var _fanfare: Array = []              # les musiciens du kiosque : [nœud, instrument]
var _feux: Array = []                 # la réserve de bouquets
var _feu_i: int = 0
var _feu_t: float = 0.0
var feux_tires: int = 0
var _tambour_t: float = 0.0
var _gelees: Array = []               # [nœud, base] : la gelée du trampoline et des colonnes (elle tremble)
var _t: float = 0.0
var _cle: String = ""
var _o := Vector3.ZERO
var _f := Vector3(0, 0, 1)
var _r := Vector3(1, 0, 0)
var _rng := RandomNumberGenerator.new()


# =================================================================== la géométrie (connue dès le début)

func preparer(i: Node3D) -> void:
	ile = i
	name = "Cour_v263"
	_rng.seed = 2630
	corps_garde = ile.W(CG_XZ.x, CG_XZ.y)
	porte_cg = corps_garde + Vector3(2.6, 0, 0)
	kiosque = ile.A(KIOSQUE_A, KIOSQUE_R)
	jardin = ile.A(JARDIN_A, JARDIN_R)
	f_jardin = -Vector3(cos(JARDIN_A), 0, sin(JARDIN_A))
	_cadre(jardin, f_jardin)
	trampoline = M(-8.0, 0.05, 3.0)
	plots.clear()
	for p in PLOTS:
		plots.append(M((p as Vector3).x, (p as Vector3).y, (p as Vector3).z))
	podium = M(PODIUM.x, PODIUM.y, PODIUM.z)
	tableau = M(1.6, 0, 11.4)


static func _local(p: Vector3, o: Vector3, f: Vector3) -> Vector2:
	var r := Vector3(f.z, 0.0, -f.x)
	var d: Vector3 = p - o
	return Vector2(d.dot(r), d.dot(f))


## Hors du Corps de garde, du kiosque et du Jardin des Jeux (pour les arbres, les fleurs, les mares) ?
func libre_ile(p: Vector3, marge: float) -> bool:
	if Vector2(p.x - corps_garde.x, p.z - corps_garde.z).length() < 6.5 + marge:
		return false
	if Vector2(p.x - kiosque.x, p.z - kiosque.z).length() < R_KIOSQUE + 1.0 + marge:
		return false
	if Vector2(p.x - jardin.x, p.z - jardin.z).length() < 19.0 + marge:
		return false
	# le chemin du jardin (depuis le rond)
	var lj: Vector2 = _local(p, jardin, f_jardin)
	return not (absf(lj.x) < 2.2 + marge and lj.y > 0.0 and lj.y < JARDIN_R - 46.0)


func dans_jardin(p: Vector3) -> bool:
	return Vector2(p.x - jardin.x, p.z - jardin.z).length() < 18.0 and absf(p.y - jardin.y) < 12.0


func zone_at(p: Vector3) -> String:
	if dans_jardin(p):
		return "hg_jeux"
	if Vector2(p.x - corps_garde.x, p.z - corps_garde.z).length() < 6.0 and absf(p.y - corps_garde.y) < 8.0:
		return "hg_corps_garde"
	return ""


# =================================================================== les petits outils

func _cadre(o: Vector3, f: Vector3) -> void:
	_o = o
	_f = Vector3(f.x, 0.0, f.z).normalized()
	_r = Vector3(_f.z, 0.0, -_f.x)


func M(x: float, y: float, z: float) -> Vector3:
	return _o + _r * x + Vector3.UP * y + _f * z


func _tour_f() -> float:
	return atan2(_f.x, _f.z)


func _k(cle: String) -> String:
	return cle + "|" + _cle


func _bl(cle: String, x: float, y: float, z: float, sx: float, sy: float, sz: float, col: Color) -> void:
	ile._boite(_k(cle), M(x, y, z), Vector3(sx, sy, sz), col, _tour_f())


func _bl_col(x: float, y: float, z: float, sx: float, sy: float, sz: float) -> void:
	ile._collision_boite(M(x, y, z), Vector3(sx, sy, sz), _tour_f())


func _tube(cle: String, a: Vector3, b: Vector3, r0: float, r1: float, col: Color, n: int = 8) -> void:
	ile._tube(_k(cle), a, b, r0, r1, col, n)


func _boule(cle: String, c: Vector3, s: Vector3, col: Color, n: int = 8) -> void:
	ile._boule(_k(cle), c, s, col, n)


func _tri(cle: String, a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	var st: SurfaceTool = ile._outil(_k(cle))
	st.set_color(col)
	for v in [a, b, c]:
		st.add_vertex(v)


func _revolution(cle: String, c: Vector3, profil: Array, col: Color, n: int = 20) -> void:
	var st: SurfaceTool = ile._outil(_k(cle))
	st.set_color(col)
	for i in range(profil.size() - 1):
		var p0: Vector2 = profil[i]
		var p1: Vector2 = profil[i + 1]
		for j in range(n):
			var a0: float = TAU * j / n
			var a1: float = TAU * (j + 1) / n
			var q00: Vector3 = c + Vector3(cos(a0) * p0.x, p0.y, sin(a0) * p0.x)
			var q01: Vector3 = c + Vector3(cos(a1) * p0.x, p0.y, sin(a1) * p0.x)
			var q10: Vector3 = c + Vector3(cos(a0) * p1.x, p1.y, sin(a0) * p1.x)
			var q11: Vector3 = c + Vector3(cos(a1) * p1.x, p1.y, sin(a1) * p1.x)
			if p1.x < 0.001:
				for v in [q00, q10, q01]:
					st.add_vertex(v)
			else:
				for v2 in [q00, q10, q01, q01, q10, q11]:
					st.add_vertex(v2)


func _cercle(cle: String, c: Vector3, r: float, ep: float, col: Color, n: int = 24) -> void:
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		_tube(cle, c + Vector3(cos(a0) * r, 0, sin(a0) * r), c + Vector3(cos(a1) * r, 0, sin(a1) * r), ep, ep, col, 5)


func _pt(nom: String, p: Vector3) -> String:
	return ile._pt(nom, Vector3(p.x, p.y + 0.05, p.z))


func _spot(nom: String, pos: Vector3, face: Vector3, pose: String, noeud: String) -> void:
	face.y = 0.0
	var ici: String = ile._pt("s_" + nom, Vector3(pos.x, pos.y + 0.05, pos.z))
	ile._link(ici, noeud)
	ile.spots[nom] = {"pos": pos, "face": face.normalized() if face.length() > 0.01 else Vector3(0, 0, 1), "pose": pose, "node": ici}


## Une rangée de fanions entre deux points (une ficelle qui pend, des triangles de couleur).
func _fanions(a: Vector3, b: Vector3, n: int) -> void:
	var prec: Vector3 = a
	for i in range(1, n + 1):
		var t: float = float(i) / n
		var p: Vector3 = a.lerp(b, t) - Vector3(0, sin(t * PI) * 0.5, 0)
		_tube("or", prec, p, 0.015, 0.015, Color(0.95, 0.92, 0.85), 3)
		if i < n:
			var d: Vector3 = (b - a).normalized()
			var col: Color = LAMPIONS[i % LAMPIONS.size()]
			_tri("toile", p - d * 0.2, p + d * 0.2, p - Vector3(0, 0.45, 0), col)
		prec = p


# =================================================================== le Corps de garde, le kiosque, les lampions

func etape_cour() -> void:
	_cle = "cour"
	_corps_de_garde()
	_kiosque()
	_lampions()
	_chemin_releve()


## Le Corps de garde : un pavillon blanc (sa porte vers l'avenue, sombre), un toit bleu en pointe, la goutte d'or ;
## deux guérites rayées bleu et blanc ; deux drapeaux.
func _corps_de_garde() -> void:
	_cadre(corps_garde, Vector3(1, 0, 0))
	var d: float = 2.5
	var l: float = 3.5
	var h: float = 4.4
	var w: float = 0.4
	for m in [[0.0, -d + w * 0.5, l * 2.0, w], [-l + w * 0.5, 0.0, w, d * 2.0], [l - w * 0.5, 0.0, w, d * 2.0],
		[-(l + 0.8) * 0.5, d - w * 0.5, l - 0.8, w], [(l + 0.8) * 0.5, d - w * 0.5, l - 0.8, w]]:
		_bl("marbre", m[0], h * 0.5, m[1], m[2], h, m[3], BLANC)
		_bl_col(m[0], h * 0.5, m[1], m[2], h, m[3])
	_bl("marbre", 0, (2.7 + h) * 0.5, d - w * 0.5, 1.6, h - 2.7, w, BLANC)
	# la porte : un cadre d'or, l'ombre du dedans (on n'y entre pas)
	_bl("noir", 0, 1.35, d - w - 0.05, 1.6, 2.7, 0.05, Color(0.04, 0.04, 0.08))
	_bl_col(0, 1.35, d - w - 0.1, 1.6, 2.7, 0.1)
	for s in [-1.0, 1.0]:
		_bl("or", s * 0.9, 1.4, d + 0.02, 0.18, 2.8, 0.1, OR)
	_bl("or", 0, 2.82, d + 0.02, 2.0, 0.18, 0.1, OR)
	# la frise, la corniche, le toit en pointe, la goutte d'or
	_bl("marbre", 0, h - 0.6, 0, l * 2.0 + 0.16, 0.5, d * 2.0 + 0.16, BLEU)
	_bl("or", 0, h - 0.15, 0, l * 2.0 + 0.4, 0.3, d * 2.0 + 0.4, OR)
	var sommet: Vector3 = M(0, h + 2.2, 0)
	var coins: Array = [M(-l - 0.2, h, -d - 0.2), M(l + 0.2, h, -d - 0.2), M(l + 0.2, h, d + 0.2), M(-l - 0.2, h, d + 0.2)]
	for i in range(4):
		_tri("marbre", coins[i], coins[(i + 1) % 4], sommet, BLEU)
	_revolution("or", sommet - Vector3(0, 0.1, 0), _goutte(0.32, 0.8), OR, 12)
	# les guérites (rayées), les drapeaux
	for s2 in [-1.0, 1.0]:
		var g: Vector3 = M(s2 * 2.7, 0, d + 0.75)
		for j in range(5):
			ile._boite(_k("marbre"), g + Vector3(0, 0.25 + j * 0.5, 0), Vector3(0.95, 0.5, 0.95), BLEU if j % 2 == 0 else BLANC, _tour_f())
		ile._boite(_k("or"), g + Vector3(0, 2.6, 0), Vector3(1.15, 0.12, 1.15), OR, _tour_f())
		_revolution("marbre", g + Vector3(0, 2.66, 0), [Vector2(0.62, 0.0), Vector2(0.0, 0.7)], BLEU, 4)
		ile._boite(_k("noir"), g + _f * 0.48 + Vector3(0, 1.1, 0), Vector3(0.6, 1.6, 0.02), Color(0.05, 0.05, 0.1), _tour_f())
		ile._collision_boite(g + Vector3(0, 1.3, 0), Vector3(0.95, 2.6, 0.95), _tour_f())
		var mat: Vector3 = M(s2 * 3.2, 0, -d + 0.3)
		_tube("or", mat + Vector3(0, h, 0), mat + Vector3(0, h + 3.0, 0), 0.05, 0.04, OR, 6)
		ile._boite(_k("toile"), mat + Vector3(0, h + 2.5, 0) + _r * s2 * 0.55, Vector3(1.0, 0.7, 0.03), BLEU, _tour_f() + PI * 0.5)
	porte_cg = M(0, 0, d + 1.6)
	var p: String = _pt("cg_porte", porte_cg)
	ile._link(p, _proche_avenue(porte_cg))
	ile._bande(_k("pave"), M(0, 0, d), ile.W(-2.6, CG_XZ.y), 2.4, Color(0.93, 0.88, 0.92), 0.032)


func _proche_avenue(p: Vector3) -> String:
	var best: String = "rond_4"
	var bd: float = INF
	for k in ile.points:
		if not str(k).begins_with("av_s_"):
			continue
		var d: float = (ile.points[k] as Vector3).distance_to(p)
		if d < bd:
			bd = d
			best = str(k)
	return best


static func _goutte(R: float, H: float) -> Array:
	var pr: Array = []
	for i in range(11):
		var t: float = float(i) / 10.0
		pr.append(Vector2(Blob.rayon_goutte(t) * R, t * H))
	return pr


## Le kiosque à musique : un plancher octogonal, huit colonnettes d'or, une balustrade (ouverte vers la
## fontaine), un toit bleu à pans et sa goutte d'or ; des fanions jusqu'aux réverbères voisins.
func _kiosque() -> void:
	var c: Vector3 = kiosque
	var vers: Vector3 = Vector3(ile.centre.x - c.x, 0, ile.centre.z - c.z).normalized()
	_cadre(c, vers)
	var hp: float = 0.55
	var poly: Array = []
	for k in range(8):
		var a: float = TAU * (k + 0.5) / 8.0
		poly.append(Vector2(cos(a), sin(a)) * R_KIOSQUE)
	var pts := PackedVector3Array()
	for v in poly:
		pts.append(M((v as Vector2).x, 0.0, (v as Vector2).y))
		pts.append(M((v as Vector2).x, hp, (v as Vector2).y))
	var cs := CollisionShape3D.new()
	var sh := ConvexPolygonShape3D.new()
	sh.points = pts
	cs.shape = sh
	ile._corps.add_child(cs)
	for k2 in range(8):
		var a0: Vector2 = poly[k2]
		var a1: Vector2 = poly[(k2 + 1) % 8]
		_tri("bois", M(0, hp, 0), M(a0.x, hp, a0.y), M(a1.x, hp, a1.y), Color(0.6, 0.42, 0.28))
		var st: SurfaceTool = ile._outil(_k("marbre"))
		st.set_color(BLANC)
		for v2 in [M(a0.x, 0, a0.y), M(a1.x, 0, a1.y), M(a0.x, hp, a0.y), M(a1.x, 0, a1.y), M(a1.x, hp, a1.y), M(a0.x, hp, a0.y)]:
			st.add_vertex(v2)
		# la colonnette, la balustrade (sauf devant : on y monte du côté de la fontaine), le bord du toit
		var cp: Vector3 = M(a0.x * 0.95, hp, a0.y * 0.95)
		_tube("or", cp, cp + Vector3(0, 3.1, 0), 0.09, 0.07, OR, 6)
		var milieu: Vector2 = (a0 + a1) * 0.5
		if milieu.y < R_KIOSQUE * 0.8:
			_tube("or", M(a0.x * 0.95, hp + 0.85, a0.y * 0.95), M(a1.x * 0.95, hp + 0.85, a1.y * 0.95), 0.04, 0.04, OR, 5)
			for t in [0.25, 0.5, 0.75]:
				var q: Vector2 = a0.lerp(a1, t) * 0.95
				_tube("marbre", M(q.x, hp, q.y), M(q.x, hp + 0.85, q.y), 0.04, 0.035, BLANC, 5)
		var b0: Vector3 = M(a0.x * 1.12, hp + 3.1, a0.y * 1.12)
		var b1: Vector3 = M(a1.x * 1.12, hp + 3.1, a1.y * 1.12)
		_tri("marbre", b0, b1, M(0, hp + 4.7, 0), BLEU)
		_tube("or", b0, b1, 0.06, 0.06, OR, 5)
		_fanions(b0 - Vector3(0, 0.05, 0), b1 - Vector3(0, 0.05, 0), 4)
	_revolution("or", M(0, hp + 4.6, 0), _goutte(0.3, 0.75), OR, 12)
	_spot("kiosque_chef", M(0, hp, 1.6), -_f, "debout", "place_3" if ile.points.has("place_3") else "")
	ile._lampe(M(0, hp + 2.6, 0), Color(1.0, 0.86, 0.6), 10.0)


## Les lampions de la fête : une guirlande d'un réverbère de la place à l'autre (ils luisent le soir).
func _lampions() -> void:
	_cle = "cour"
	# les places des danseurs du Grand Tremblement (la fête, le soir), en deux cercles autour de la fontaine
	for k3 in range(18):
		var a3: float = TAU * k3 / 18.0
		var r3: float = 10.8 if k3 % 2 == 0 else 12.3
		var p3: Vector3 = ile.A(a3, r3)
		var proche: String = "place_%d" % (int(roundf(a3 / (TAU / 8.0))) % 8)
		_spot("fete_%d" % (k3 + 1), p3, Vector3(-sin(a3), 0, cos(a3)), "danse", proche if ile.points.has(proche) else "")
	for k in range(8):
		var a0: float = TAU * k / 8.0 + 0.2
		var a1: float = TAU * (k + 1) / 8.0 + 0.2
		var p0: Vector3 = ile.A(a0, 25.0, 3.0)
		var p1: Vector3 = ile.A(a1, 25.0, 3.0)
		var n: int = 9
		var prec: Vector3 = p0
		for i in range(1, n + 1):
			var t: float = float(i) / n
			var p: Vector3 = p0.lerp(p1, t) - Vector3(0, sin(t * PI) * 0.6, 0)
			ile._tube(_k("pierre"), prec, p, 0.012, 0.012, Color(0.25, 0.22, 0.3), 3)
			if i < n:
				var col: Color = LAMPIONS[(i + k) % LAMPIONS.size()]
				ile._boule(_k("ampoule"), p - Vector3(0, 0.28, 0), Vector3(0.17, 0.22, 0.17), col, 8)
				ile._tube(_k("or"), p, p - Vector3(0, 0.08, 0), 0.05, 0.05, OR, 5)
			prec = p


## Le trajet de la relève : la porte du Corps de garde, l'avenue, le tour de la fontaine (par l'ouest), la rue
## du palais, jusque devant la grille ; lissé (deux passes de Chaikin).
func _chemin_releve() -> void:
	var pts: Array = [porte_cg, ile.W(0, CG_XZ.y), ile.W(0, 96.0), ile.W(0, 70.0), ile.W(0, 46.0)]
	for k in [2, 3, 4, 5, 6]:
		pts.append(ile.A(TAU * k / 8.0, 13.5))
	pts.append(ile.W(0, -46.0))
	var g: Vector3 = ile.grille
	pts.append(Vector3(g.x, ile.centre.y, g.z) + Vector3(0, 0, 7.0))
	for passe in range(2):
		var lisse: Array = [pts[0]]
		for i in range(pts.size() - 1):
			var a: Vector3 = pts[i]
			var b: Vector3 = pts[i + 1]
			lisse.append(a.lerp(b, 0.25))
			lisse.append(a.lerp(b, 0.75))
		lisse.append(pts[pts.size() - 1])
		pts = lisse
	chemin = []
	for p in pts:
		chemin.append(Vector3((p as Vector3).x, ile.centre.y, (p as Vector3).z))
	longueur = 0.0
	for i2 in range(chemin.size() - 1):
		longueur += (chemin[i2] as Vector3).distance_to(chemin[i2 + 1])


## Le point du trajet à « s » mètres de la porte (et la direction).
func point_chemin(s: float) -> Array:
	s = clampf(s, 0.0, longueur)
	var acc: float = 0.0
	for i in range(chemin.size() - 1):
		var a: Vector3 = chemin[i]
		var b: Vector3 = chemin[i + 1]
		var l: float = a.distance_to(b)
		if acc + l >= s or i == chemin.size() - 2:
			var t: float = clampf((s - acc) / maxf(l, 0.001), 0.0, 1.0)
			return [a.lerp(b, t), (b - a).normalized()]
		acc += l
	return [chemin[0], Vector3(1, 0, 0)]


# =================================================================== le Jardin des Jeux

func etape_jeux() -> void:
	_cle = "jeux"
	_cadre(jardin, f_jardin)
	# l'allée du rond au jardin, l'allée qui fait le tour, l'entrée (deux mâts, des fanions)
	ile._bande(_k("pave"), M(0, 0, 16.0), M(0, 0, JARDIN_R - 47.0), 3.0, Color(0.93, 0.88, 0.92), 0.032)
	ile._anneau(_k("pave"), M(0, 0.03, 0), 15.0, 17.0, Color(0.95, 0.9, 0.94), 48)
	for s in [-1.0, 1.0]:
		var m: Vector3 = M(s * 2.2, 0, 16.5)
		_tube("or", m, m + Vector3(0, 4.5, 0), 0.08, 0.06, OR, 6)
		_boule("ampoule", m + Vector3(0, 4.65, 0), Vector3.ONE * 0.2, Color(1.0, 0.8, 0.5), 8)
		ile._collision_cylindre(m, 0.1, 4.5)
	_fanions(M(-2.2, 4.3, 16.5), M(2.2, 4.3, 16.5), 6)
	for k in range(10):
		var a0: float = TAU * k / 10.0
		var a1: float = TAU * (k + 1) / 10.0
		var p0: Vector3 = M(cos(a0) * 17.5, 0, sin(a0) * 17.5)
		var p1: Vector3 = M(cos(a1) * 17.5, 0, sin(a1) * 17.5)
		if k % 2 == 0:
			_tube("or", p0, p0 + Vector3(0, 3.0, 0), 0.05, 0.04, OR, 5)
		_fanions(p0 + Vector3(0, 2.9, 0), p1 + Vector3(0, 2.9, 0), 5)
	# le trampoline de gelée, encastré dans l'herbe : un cerceau d'or, la gelée rose qui tremble
	_cercle("or", trampoline + Vector3(0, 0.05, 0), R_TRAMPO + 0.1, 0.12, OR, 32)
	ile._anneau(_k("marbre"), trampoline + Vector3(0, -0.01, 0), R_TRAMPO + 0.2, R_TRAMPO + 0.9, BLANC, 40)
	_gelee_vivante(trampoline, R_TRAMPO, Color(1.0, 0.55, 0.78, 0.8))
	# la course de rebonds : le bassin de gelée dessous, les colonnes coiffées de gelée, le podium
	for i in range(plots.size()):
		var p: Vector3 = plots[i]
		var h: float = p.y - jardin.y
		var bas: Vector3 = Vector3(p.x, jardin.y, p.z)
		if h > 0.3:
			_tube("marbre", bas, bas + Vector3(0, h - 0.25, 0), 0.8, 0.72, BLANC, 16)
			_cercle("or", bas + Vector3(0, h - 0.6, 0), 0.75, 0.05, OR, 16)
			_tube("or", bas + Vector3(0, h - 0.28, 0), bas + Vector3(0, h - 0.18, 0), R_PLOT + 0.08, R_PLOT + 0.08, OR, 20)
			ile._collision_cylindre(bas, R_PLOT, h)
		else:
			_cercle("or", p + Vector3(0, 0.02, 0), R_PLOT + 0.08, 0.08, OR, 20)
		var col: Color = Color.from_hsv(0.55 + 0.06 * i, 0.45, 1.0, 0.82)
		_gelee_vivante(p, R_PLOT, col)
	var bp: Vector3 = Vector3(podium.x, jardin.y, podium.z)
	_tube("marbre", bp, bp + Vector3(0, podium.y - jardin.y - 0.1, 0), R_PODIUM, R_PODIUM - 0.1, BLANC, 24)
	_tube("or", bp + Vector3(0, podium.y - jardin.y - 0.12, 0), bp + Vector3(0, podium.y - jardin.y, 0), R_PODIUM + 0.08, R_PODIUM + 0.08, OR, 24)
	ile._collision_cylindre(bp, R_PODIUM, podium.y - jardin.y)
	_tube("or", podium + Vector3(R_PODIUM * 0.6, 0, 0), podium + Vector3(R_PODIUM * 0.6, 2.4, 0), 0.04, 0.03, OR, 5)
	ile._boite(_k("toile"), podium + Vector3(R_PODIUM * 0.6 + 0.4, 2.1, 0), Vector3(0.8, 0.5, 0.03), ROUGE, 0.0)
	var b_min := Vector2(INF, INF)
	var b_max := Vector2(-INF, -INF)
	for pp in PLOTS + [PODIUM]:
		b_min = Vector2(minf(b_min.x, (pp as Vector3).x), minf(b_min.y, (pp as Vector3).z))
		b_max = Vector2(maxf(b_max.x, (pp as Vector3).x), maxf(b_max.y, (pp as Vector3).z))
	# le bassin : une gelée bleue, juste au-dessus de l'herbe, sous les colonnes
	for i2 in range(plots.size()):
		var c2: Vector3 = Vector3((plots[i2] as Vector3).x, jardin.y, (plots[i2] as Vector3).z)
		ile._disque(_k("gelee"), c2 + Vector3(0, 0.04, 0), 2.3, Color(0.3, 0.5, 1.0, 0.85), Color(0.4, 0.6, 1.0, 0.45), 20)
	# le tableau des records, deux bancs, le chemin des habitants, leurs places
	_bl("bois", 1.6, 1.3, 12.6, 1.8, 1.4, 0.12, Color(0.45, 0.28, 0.16))
	_bl("noir", 1.6, 1.35, 12.53, 1.6, 1.2, 0.02, Color(0.08, 0.14, 0.1))
	for s2 in [-1.0, 1.0]:
		_tube("bois", M(1.6 + s2 * 0.8, 0, 12.6), M(1.6 + s2 * 0.8, 0.7, 12.6), 0.05, 0.05, Color(0.45, 0.28, 0.16), 5)
	_bl("or", 1.6, 2.06, 12.6, 1.9, 0.1, 0.16, OR)
	_bl_col(1.6, 1.0, 12.6, 1.8, 2.0, 0.2)
	for s3 in [-1.0, 1.0]:
		var bb: Vector3 = M(-8.0 + s3 * 5.2, 0, 3.0)
		ile._boite(_k("pierre"), bb + Vector3(0, 0.45, 0), Vector3(0.55, 0.12, 1.9), BLANC, _tour_f())
		ile._collision_boite(bb + Vector3(0, 0.3, 0), Vector3(0.55, 0.6, 1.9), _tour_f())
	var entree: String = _pt("jeux_entree", M(0, 0, 15.0))
	ile._link(entree, ile._proche_rond(M(0, 0, JARDIN_R - 46.0)))
	var milieu: String = _pt("jeux_milieu", M(0, 0, 9.0))
	ile._link(entree, milieu)
	_spot("jeux_depart", M(2.6, 0, 9.6), -_r, "debout", milieu)
	_spot("jeux_banc", M(-13.2, 0, 3.0), _r, "assis", milieu)
	_spot("jeux_trampoline", M(-8.0, 0, 7.2), -_f, "debout", milieu)
	tableau = M(1.6, 0, 11.4)
	ile._lampe(M(0, 4.0, 0), Color(1.0, 0.86, 0.6), 18.0)


## Une gelée qui tremble (un nœud à part : elle s'écrase quand on rebondit dessus, puis se remet).
func _gelee_vivante(c: Vector3, r: float, col: Color) -> void:
	var mi := MeshInstance3D.new()
	var sp := SphereMesh.new()
	sp.radius = r
	sp.height = r * 2.0
	sp.radial_segments = 24
	sp.rings = 8
	mi.mesh = sp
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.06
	m.metallic_specular = 0.9
	m.rim_enabled = true
	m.rim = 0.5
	m.emission_enabled = true
	m.emission = Color(col.r, col.g, col.b)
	m.emission_energy_multiplier = 0.15
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.position = c - Vector3(0, r * 0.04, 0)
	mi.scale = Vector3(1.0, 0.12, 1.0)
	_gelees.append([mi, c, 0.0])


# =================================================================== la vie : la relève, la fête, les rebonds

## Où en est la relève (en secondes depuis son départ ; -1 : pas de relève maintenant). Elle se lit sur l'heure
## (60 s par heure de jeu, le jour).
func releve_t(h: float) -> float:
	var total: float = 2.0 * longueur / PAS + CEREMONIE
	for h0 in RELEVES:
		var s: float = (h - float(h0)) * 60.0
		if s >= 0.0 and s <= total:
			return s
	return -1.0


func fete_active(h: float) -> bool:
	return h >= FETE_DEBUT or h < FETE_FIN


func tick(delta: float, joueur: Vector3, h: float) -> void:
	_t += delta
	_rebond_t = maxf(_rebond_t - delta, 0.0)
	var pres: bool = Vector2(joueur.x - ile.centre.x, joueur.z - ile.centre.z).length() < 900.0
	_tick_releve(delta, h, joueur, pres)
	_tick_fete(delta, h, joueur, pres)
	for g in _gelees:
		var e: float = float(g[2])
		if e > 0.0:
			g[2] = maxf(e - delta * 1.6, 0.0)
			var w: float = sin(_t * 18.0) * e
			(g[0] as MeshInstance3D).scale = Vector3(1.0 + w * 0.08, 0.12 * (1.0 - w * 0.5), 1.0 + w * 0.08)


func _tick_releve(delta: float, h: float, joueur: Vector3, pres: bool) -> void:
	var s: float = releve_t(h)
	if s < 0.0 or not pres:
		_releve_fin()
		return
	if _defile.is_empty():
		_releve_debut()
	var aller: float = longueur / PAS
	var tete: float
	var ceremonie: bool = false
	var retour: bool = false
	if s < aller:
		tete = s * PAS
	elif s < aller + CEREMONIE:
		tete = longueur
		ceremonie = true
	else:
		tete = longueur - (s - aller - CEREMONIE) * PAS
		retour = true
	var marche: bool = not ceremonie
	for d in _defile:
		var n: Node3D = d[0]
		var rang: int = d[2]
		var cote: float = d[3]
		# à l'aller, le capitaine en tête ; au retour, il repasse en tête (le détachement a fait demi-tour)
		var s_d: float = (tete - rang * ECART_RANG) if not retour else (tete + rang * ECART_RANG)
		var pc: Array = point_chemin(s_d)
		var dir: Vector3 = pc[1]
		if retour:
			dir = -dir
		var lat: Vector3 = dir.cross(Vector3.UP).normalized()
		n.global_position = (pc[0] as Vector3) + lat * cote
		n.rotation.y = atan2(dir.x, dir.z)
		var anc: Node3D = n.get("_ancre")
		if anc != null:
			if marche:
				var ph: float = fmod(_t * 2.0 + (0.5 if cote > 0.0 else 0.0), 1.0)
				anc.position.y = sin(ph * PI) * 0.12
				anc.scale = Vector3(1.0, 1.0 - 0.06 * (1.0 - sin(ph * PI)), 1.0)
			else:
				# la cérémonie : trois sauts ensemble, puis l'immobilité
				var c: float = s - aller
				var saut: float = maxf(0.0, sin(c * PI / 1.6)) if c < 4.8 else 0.0
				anc.position.y = saut * 0.35
				anc.scale = Vector3.ONE
	# les tambours : un coup par pas ; pendant la cérémonie, un roulement
	_tambour_t -= delta
	if _tambour_t <= 0.0 and _defile.size() > 2:
		var tb: Node3D = _defile[2][0]
		if joueur.distance_to(tb.global_position) < 70.0 and blobs != null and blobs.main != null and blobs.main.has_method("sfx"):
			blobs.main.sfx("tambour", tb.global_position + Vector3.UP, -6.0 if not ceremonie else -3.0)
		_tambour_t = 0.5 if not ceremonie else 0.14


func _releve_debut() -> void:
	var Pb = load("res://scripts/pnj/pnj_blob_v257.gd")
	for d in DETACHEMENT:
		var role: String = d[0]
		var bl: Dictionary = {"couleur": [0.2, 0.25, 0.75], "rayon": 0.5, "haut": 1.1, "chapeau": "bonnet_poil", "paupieres": 0.5,
			"hallebarde": role == "garde", "accent": [0.72, 0.12, 0.2]}
		match role:
			"capitaine":
				bl["couleur"] = [0.72, 0.12, 0.2]
				bl["medaille"] = true
				bl["cape"] = true
				bl["accent"] = [1.0, 0.8, 0.3]
			"drapeau":
				bl["couleur"] = [0.95, 0.92, 0.85]
			"tambour":
				bl["couleur"] = [0.72, 0.12, 0.2]
		var b: Node3D = Pb.new()
		b.profile = {"id": "releve_%s" % role, "nom": "", "blob": bl}
		b.set_process(false)
		b.set_physics_process(false)
		b._build_body()
		add_child(b)
		b.set_process(false)
		if b.get("bubble") != null:
			(b.bubble as Node3D).visible = false
		# ce qu'ils portent en plus : le drapeau, le tambour
		var anc: Node3D = b.get("_ancre")
		if role == "drapeau" and anc != null:
			var hampe := MeshInstance3D.new()
			var cy := CylinderMesh.new()
			cy.top_radius = 0.03
			cy.bottom_radius = 0.03
			cy.height = 2.6
			hampe.mesh = cy
			hampe.material_override = Blob.mat257(Color(1.0, 0.8, 0.3), 0.3, 0.0, 0.8)
			anc.add_child(hampe)
			hampe.position = Vector3(0.45, 1.3, 0.2)
			var dr := MeshInstance3D.new()
			var bx := BoxMesh.new()
			bx.size = Vector3(0.9, 0.6, 0.03)
			dr.mesh = bx
			dr.material_override = Blob.mat257(Color(0.16, 0.22, 0.68), 0.6)
			anc.add_child(dr)
			dr.position = Vector3(0.92, 2.25, 0.2)
		elif role == "tambour" and anc != null:
			var tb := MeshInstance3D.new()
			var cy2 := CylinderMesh.new()
			cy2.top_radius = 0.26
			cy2.bottom_radius = 0.26
			cy2.height = 0.3
			tb.mesh = cy2
			tb.material_override = Blob.mat257(Color(0.95, 0.92, 0.85), 0.4)
			anc.add_child(tb)
			tb.position = Vector3(0, 0.45, 0.55)
			tb.rotation_degrees = Vector3(70, 0, 0)
		_defile.append([b, role, int(d[1]), float(d[2])])


func _releve_fin() -> void:
	for d in _defile:
		if is_instance_valid(d[0]):
			(d[0] as Node).queue_free()
	_defile.clear()


func releve_en_cours() -> bool:
	return not _defile.is_empty()


## La fête : la fanfare sur le kiosque, les feux dans le ciel.
func _tick_fete(delta: float, h: float, joueur: Vector3, pres: bool) -> void:
	var on: bool = fete_active(h) and pres
	if on and _fanfare.is_empty():
		_fanfare_debut()
	elif not on and not _fanfare.is_empty():
		for f in _fanfare:
			if is_instance_valid(f[0]):
				(f[0] as Node).queue_free()
		_fanfare.clear()
	for f2 in _fanfare:
		var anc: Node3D = (f2[0] as Node3D).get("_ancre")
		if anc != null:
			var ph: float = fmod(_t * 2.2 + float(f2[2]), 1.0)
			anc.position.y = sin(ph * PI) * 0.06
			anc.rotation.z = sin(_t * 2.2 * PI + float(f2[2])) * 0.08
	if not on:
		for b in _feux:
			((b as Node).get_child(0) as OmniLight3D).light_energy = 0.0
		return
	if _feux.is_empty():
		_feux_preparer()
	_feu_t -= delta
	if _feu_t <= 0.0:
		_feu_t = _rng.randf_range(0.7, 1.8)
		_bouquet(joueur)
	for b2 in _feux:
		var l: OmniLight3D = (b2 as Node).get_child(0)
		l.light_energy = maxf(l.light_energy - delta * 3.0, 0.0)


func _fanfare_debut() -> void:
	var Pb = load("res://scripts/pnj/pnj_blob_v257.gd")
	var vers: Vector3 = Vector3(ile.centre.x - kiosque.x, 0, ile.centre.z - kiosque.z).normalized()
	var x: Vector3 = vers.cross(Vector3.UP).normalized()
	var places: Array = [[-1.3, -0.4, "trompette"], [0.0, -1.2, "tuba"], [1.3, -0.4, "tambour"], [0.0, 0.6, "cymbales"]]
	for i in range(places.size()):
		var pl: Array = places[i]
		var b: Node3D = Pb.new()
		b.profile = {"id": "fanfare_%d" % i, "nom": "", "blob": {"couleur": [[0.95, 0.55, 0.75], [0.45, 0.7, 1.0], [0.98, 0.7, 0.2], [0.4, 0.86, 0.66]][i],
			"rayon": 0.5, "haut": 1.05, "chapeau": "casquette", "paupieres": 0.55, "noeud": true, "accent": [0.16, 0.22, 0.68]}}
		b.set_process(false)
		b.set_physics_process(false)
		b._build_body()
		add_child(b)
		b.set_process(false)
		if b.get("bubble") != null:
			(b.bubble as Node3D).visible = false
		b.global_position = kiosque + Vector3(0, 0.55, 0) + x * float(pl[0]) - vers * float(pl[1])
		b.rotation.y = atan2(vers.x, vers.z)
		var anc: Node3D = b.get("_ancre")
		if anc != null:
			var ins := MeshInstance3D.new()
			var or_m: Material = Blob.mat257(Color(1.0, 0.8, 0.3), 0.25, 0.0, 0.85)
			match str(pl[2]):
				"trompette":
					var cy := CylinderMesh.new()
					cy.top_radius = 0.1
					cy.bottom_radius = 0.02
					cy.height = 0.55
					ins.mesh = cy
					ins.position = Vector3(0, 0.75, 0.6)
					ins.rotation_degrees = Vector3(80, 0, 0)
				"tuba":
					var to := TorusMesh.new()
					to.inner_radius = 0.18
					to.outer_radius = 0.3
					ins.mesh = to
					ins.position = Vector3(0, 0.6, 0.5)
					ins.rotation_degrees = Vector3(0, 0, 90)
				"tambour":
					var cy2 := CylinderMesh.new()
					cy2.top_radius = 0.28
					cy2.bottom_radius = 0.28
					cy2.height = 0.32
					ins.mesh = cy2
					or_m = Blob.mat257(Color(0.72, 0.12, 0.2), 0.4)
					ins.position = Vector3(0, 0.45, 0.55)
					ins.rotation_degrees = Vector3(70, 0, 0)
				_:
					var cy3 := CylinderMesh.new()
					cy3.top_radius = 0.22
					cy3.bottom_radius = 0.22
					cy3.height = 0.02
					ins.mesh = cy3
					ins.position = Vector3(0.0, 0.7, 0.55)
					ins.rotation_degrees = Vector3(90, 0, 0)
			ins.material_override = or_m
			anc.add_child(ins)
		_fanfare.append([b, str(pl[2]), float(i) * 0.25])


func _feux_preparer() -> void:
	for k in range(6):
		var b := CPUParticles3D.new()
		b.emitting = false
		b.one_shot = true
		b.amount = 110
		b.lifetime = 2.6
		b.explosiveness = 0.95
		b.direction = Vector3.UP
		b.spread = 180.0
		b.initial_velocity_min = 18.0
		b.initial_velocity_max = 24.0
		b.gravity = Vector3(0, -5.0, 0)
		b.damping_min = 1.6
		b.damping_max = 2.2
		b.scale_amount_min = 0.8
		b.scale_amount_max = 1.4
		var bq := QuadMesh.new()
		bq.size = Vector2(1.6, 1.6)
		var bm := StandardMaterial3D.new()
		bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		bm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		bm.vertex_color_use_as_albedo = true
		bm.albedo_texture = _point_doux()
		bq.material = bm
		b.mesh = bq
		b.visibility_aabb = AABB(Vector3(-40, -40, -40), Vector3(80, 80, 80))
		var l := OmniLight3D.new()
		l.omni_range = 70.0
		l.light_energy = 0.0
		l.shadow_enabled = false
		b.add_child(l)
		add_child(b)
		_feux.append(b)


## Un point doux (le cœur blanc, le bord transparent) pour les étincelles : celui du jeu s'il est là.
func _point_doux() -> Texture2D:
	if blobs != null and blobs.main != null and blobs.main.has_method("_soft_dot_v24"):
		return blobs.main._soft_dot_v24()
	var gt := GradientTexture2D.new()
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 32
	gt.height = 32
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	gt.gradient = g
	return gt


func _bouquet(joueur: Vector3) -> void:
	var b: CPUParticles3D = _feux[_feu_i % _feux.size()]
	_feu_i += 1
	feux_tires += 1
	var c: Color = LAMPIONS[_rng.randi() % LAMPIONS.size()].lightened(0.15)
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 1, 1, 1))
	grad.add_point(0.15, c)
	grad.set_color(1, Color(c.r, c.g, c.b, 0.0))
	b.color_ramp = grad
	b.position = ile.centre + Vector3(_rng.randf_range(-45, 45), _rng.randf_range(45, 75), _rng.randf_range(-45, 45))
	var l: OmniLight3D = b.get_child(0)
	l.light_color = c
	l.light_energy = 5.0
	b.restart()
	b.emitting = true
	if blobs != null and blobs.main != null and blobs.main.has_method("sfx") and joueur.distance_to(b.position) < 220.0:
		if _rng.randf() < 0.5:
			blobs.main.sfx("artifice_depart", ile.centre + Vector3(_rng.randf_range(-12, 12), 1.0, _rng.randf_range(-12, 12)))
		blobs.main.sfx("artifice_eclat", b.position)


# =================================================================== les rebonds, la course

## Le joueur (son corps) est-il posé sur la gelée de « c » (rayon r) ?
static func _pose_sur(corps: CharacterBody3D, c: Vector3, r: float) -> bool:
	var p: Vector3 = corps.global_position
	return corps.is_on_floor() and Vector2(p.x - c.x, p.z - c.z).length() < r and absf(p.y - c.y) < 0.4


## Les rebonds, la course : rend un message à dire (ou "").
func rebondir(corps: CharacterBody3D) -> String:
	var temps: float = _t
	if corps == null or _rebond_t > 0.0:
		return ""
	var p: Vector3 = corps.global_position
	if Vector2(p.x - jardin.x, p.z - jardin.z).length() > 22.0:
		if course != "":
			course = ""
			plot_touche = -1
			return "Tu as quitté le Jardin des Jeux : la course est annulée."
		return ""
	var msg: String = ""
	if _pose_sur(corps, trampoline, R_TRAMPO):
		_saut(corps, SAUT_TRAMPO, 0)
		return ""
	for i in range(plots.size()):
		if _pose_sur(corps, plots[i], R_PLOT):
			_saut(corps, SAUT_PLOT, i + 1)
			if i == 0:
				if course == "" or plot_touche > 0:
					course = "en_cours"
					depart = temps
					plot_touche = 0
					return "Course de rebonds : partez ! De colonne en colonne, jusqu'au podium."
			elif course == "en_cours" and i == plot_touche + 1:
				plot_touche = i
				_sfx("anneau_passe", plots[i], -6.0)
			return msg
	if course == "en_cours" and corps.is_on_floor():
		if Vector2(p.x - podium.x, p.z - podium.z).length() < R_PODIUM and absf(p.y - podium.y) < 0.4:
			if plot_touche == plots.size() - 1:
				return _arrivee(temps)
		elif plot_touche >= 0 and absf(p.y - jardin.y) < 0.4:
			course = ""
			plot_touche = -1
			_sfx("plouf", p, -3.0)
			return "Plouf ! Dans le bassin de gelée. On recommence : à la première colonne."
	return ""


func _saut(corps: CharacterBody3D, v: float, quoi: int) -> void:
	corps.velocity.y = v
	rebonds += 1
	_rebond_t = 0.25
	var g: Array = _gelees[quoi] if quoi < _gelees.size() else []
	if not g.is_empty():
		g[2] = 1.0
	_sfx("slime_saut", corps.global_position, -4.0)


func _arrivee(temps: float) -> String:
	var t: float = temps - depart
	course = ""
	plot_touche = -1
	courses_finies += 1
	dernier_temps = t
	var premier: bool = courses_finies == 1
	var bat: bool = record <= 0.0 or t < record
	var ancien: float = record
	if bat:
		record = t
	var inv: Node = blobs.main.get("inventory_v28") if blobs != null and blobs.main != null else null
	var txt: String
	if premier:
		if inv != null:
			inv.add("piece", 15)
			inv.add("coupe_rebonds", 1)
		txt = "Sur le podium ! %d,%d s. Berlingot souffle dans son sifflet : « Première course, premier record ! » Il te remet la Coupe des Rebonds et 15 pièces." % dixiemes(t)
	elif bat:
		if inv != null:
			inv.add("piece", 5)
		txt = "Sur le podium ! %d,%d s : nouveau record (l'ancien : %d,%d s). Berlingot te donne 5 pièces." % (dixiemes(t) + dixiemes(ancien))
	else:
		txt = "Sur le podium ! %d,%d s. Le record tient toujours : %d,%d s." % (dixiemes(t) + dixiemes(record))
	if blobs != null and blobs.main != null and blobs.main.has_method("jingle"):
		blobs.main.jingle("victoire")
	return txt


## Un temps en secondes et dixièmes ([14, 2] pour 14,2 s) : les textes l'écrivent « %d,%d » (en anglais, « %d.%d »).
static func dixiemes(t: float) -> Array:
	var d: int = int(roundf(maxf(t, 0.0) * 10.0))
	return [int(floorf(d / 10.0)), d % 10]


func _sfx(nom: String, p: Vector3, db: float = 0.0) -> void:
	if blobs != null and blobs.main != null and blobs.main.has_method("sfx"):
		blobs.main.sfx(nom, p, db)


func serialize() -> Dictionary:
	return {"record": record, "courses": courses_finies}


func load_data(d: Dictionary) -> void:
	record = float(d.get("record", 0.0))
	courses_finies = int(d.get("courses", 0))
	course = ""
	plot_touche = -1
