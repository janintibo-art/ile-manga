extends Node3D
## V261 : la capitale des Blobs (demandée le 8 décembre au soir : « il faut que ce soit digne d'un grand peuple »).
## Autour de Haute-Gelée, trois îles-quartiers flottent à peine plus bas que la grande île ; chacune lui est
## reliée par un pont (un tablier en arc, des parapets de gelée, une arche de marbre et d'or à chaque bout, une
## avenue bordée de réverbères qui part du rond de la ville) :
##  - le Quartier des Bulles (au nord-est) : huit maisons (des gouttes, des maisons à deux bulles, des tours),
##    une place, sa fontaine à bulles (des bulles de savon montent de trois gouttes de gelée et éclatent) ;
##  - le Quartier du Marché (au sud-ouest) : la Halle de la Gelée (dix-huit colonnes de marbre blanc, une voûte
##    de gelée dorée sur des arcs d'or, une horloge à chaque pignon), ses six étals et leurs marchands, quatre
##    maisons ;
##  - le Quartier des Artisans (au nord-ouest) : la Gelière royale, l'Atelier des Bulles, les Capes de Velours
##    (on y entre, comme dans les boutiques de la ville), la Grande Louche d'or au milieu de la place, six
##    maisons.
## Ce qui ne bouge pas va dans les maillages de l'île (ile_blobs.gd ; une clé « matière|quartier » : un maillage
## par quartier et par matière, chacun fait en une image) ; les bulles de la fontaine ont leurs nœuds.
## Les habitants : pnj/blobs_capitale_v261.gd. Le sol : des secteurs (ile_blobs._sol_secteurs) qui suivent le
## bord de chaque île, pour que rien d'invisible ne porte au-delà (le dessous des ponts reste vide).

const Blob = preload("res://scripts/pnj/pnj_blob_v257.gd")
const Outils = preload("res://scripts/planete_v222/rover.gd")
const Decor = preload("res://scripts/planete_v222/decor.gd")

## Les trois îles-quartiers : id, nom, angle (0 : l'est, PI/2 : le sud), distance de leur milieu à celui de la
## grande île (m), rayon (m), hauteur de leur herbe (m, par rapport à celle de la grande île).
const QUARTIERS := [
	["bulles", "le Quartier des Bulles", -0.55, 214.0, 48.0, -3.0],
	["marche", "le Quartier du Marché", 2.12, 230.0, 52.0, -2.0],
	["artisans", "le Quartier des Artisans", -2.35, 224.0, 46.0, -5.0],
]
const PONTS_NOMS := {"bulles": "le Pont des Bulles", "marche": "le Pont du Marché", "artisans": "le Pont des Artisans"}
const PONT_L := 2.6                  # la demi-largeur du tablier
const PONT_ARC := 2.4                # de combien le milieu d'un pont monte au-dessus de la pente
const PONT_N := 24                   # les tronçons d'un pont
const OUVERTURE := 3.4               # la demi-largeur de l'ouverture des balustrades, au bout des ponts
const PASTELS := [Color(1.0, 0.72, 0.82), Color(0.72, 0.85, 1.0), Color(0.78, 1.0, 0.82), Color(1.0, 0.9, 0.62), Color(0.86, 0.76, 1.0),
	Color(1.0, 0.8, 0.66), Color(0.7, 0.95, 0.95), Color(1.0, 0.86, 0.95)]
## Qui habite où (les maisons des quartiers ; « porte_<id> »).
const MAISONS_BULLES := ["praline", "caramel", "meringue", "nougat", "fondant", "guimauve", "dragee", "sirop"]
const MAISONS_MARCHE := ["cassonade", "pistache", "chantilly", "tapioca"]
const MAISONS_ARTISANS := ["gelatine", "sucre_orge", "velours", "reglisse", "muscade", "grenadine"]
## Les six étals de la Halle : le marchand, ce qu'on voit sur son comptoir, la couleur de son auvent.
const ETALS := [["cassonade", "fruits", Color(1.0, 0.55, 0.3)], ["pistache", "bonbons", Color(0.45, 0.85, 0.5)],
	["chantilly", "gelees", Color(1.0, 0.6, 0.8)], ["tapioca", "souvenirs", Color(0.5, 0.7, 1.0)],
	["reglisse", "bijoux", Color(0.42, 0.22, 0.58)], ["muscade", "epices", Color(0.95, 0.75, 0.3)]]
const HALLE_L := 15.0                # la demi-longueur de la Halle (le long de l'axe du pont)
const HALLE_W := 9.0                 # sa demi-largeur
const HALLE_H := 7.2                 # la hauteur des colonnes

var ile: Node3D
var centres: Dictionary = {}         # id -> le milieu du quartier (monde, sur l'herbe)
var ponts: Dictionary = {}           # id -> [départ (sur la grande île), arrivée (sur le quartier)] (monde, sur l'herbe)
var halle := Vector3.ZERO            # le milieu de la Halle de la Gelée
var louche := Vector3.ZERO           # la Grande Louche d'or
var fontaine := Vector3.ZERO         # la fontaine à bulles
var _q: Array = []                   # le quartier qu'on construit
var _qi: int = 0
var _obstacles: Array = []           # [centre, rayon] : ce qu'il faut laisser libre sur le quartier qu'on construit
var _bulles: Array = []              # [nœud, hauteur, vitesse, phase, taille, plafond]
var _rng := RandomNumberGenerator.new()
var _t: float = 0.0


# =================================================================== la géométrie (connue dès le début)

func preparer(i: Node3D) -> void:
	ile = i
	name = "Quartiers_v261"
	_rng.seed = 2610
	for qi in range(QUARTIERS.size()):
		var q: Array = QUARTIERS[qi]
		var a: float = q[2]
		var c: Vector3 = ile.A(a, float(q[3]), float(q[5]))
		centres[q[0]] = c
		var u := Vector3(cos(a), 0, sin(a))
		var dep: Vector3 = ile.A(a, ile.bord(a) - 3.0, 0.0)
		var arr: Vector3 = c - u * (bord_q(qi, a + PI) - 3.0)
		ponts[q[0]] = [dep, arr]


## Le bord du quartier n° « qi » à l'angle « b » (m de son milieu).
static func bord_q(qi: int, b: float) -> float:
	var q: Array = QUARTIERS[qi]
	return float(q[4]) + 2.0 * sin(3.0 * b + 1.7 * qi) + 1.2 * sin(5.0 * b + 2.3 * qi)


func _ligne(id: String) -> Array:
	for q in QUARTIERS:
		if str(q[0]) == id:
			return q
	return []


func _index(id: String) -> int:
	for qi in range(QUARTIERS.size()):
		if str(QUARTIERS[qi][0]) == id:
			return qi
	return 0


## Le dessus du tablier du pont « id », à « t » (0 : sur la grande île, 1 : sur le quartier).
func tablier(id: String, t: float) -> Vector3:
	var a: Vector3 = ponts[id][0]
	var b: Vector3 = ponts[id][1]
	var p: Vector3 = a.lerp(b, t)
	p.y = lerpf(a.y, b.y, t) + PONT_ARC * sin(PI * clampf(t, 0.0, 1.0))
	return p


## Où est « p » par rapport au pont « id » : x, à quelle fraction du pont ; y, à quelle distance de son axe.
func _sur_pont(p: Vector3, id: String) -> Vector2:
	var a: Vector3 = ponts[id][0]
	var b: Vector3 = ponts[id][1]
	var ab := Vector2(b.x - a.x, b.z - a.z)
	var ap := Vector2(p.x - a.x, p.z - a.z)
	return Vector2(ap.dot(ab) / ab.length_squared(), absf(ab.normalized().cross(ap)))


## Ce point d'une balustrade est-il dans l'ouverture d'un pont ?
func ouverture(p: Vector3) -> bool:
	for id in ponts:
		var tl: Vector2 = _sur_pont(p, id)
		if tl.x > -0.25 and tl.x < 1.25 and tl.y < OUVERTURE:
			return true
	return false


## Ce point de la grande île est-il hors des avenues qui mènent aux ponts (pour les arbres, les mares) ?
func libre_ile(p: Vector3, marge: float) -> bool:
	var d := Vector2(p.x - ile.centre.x, p.z - ile.centre.z)
	var r: float = d.length()
	if r < 40.0:
		return true
	for q in QUARTIERS:
		if absf(wrapf(atan2(d.y, d.x) - float(q[2]), -PI, PI)) * r < 4.5 + marge:
			return false
	return true


## Sur un quartier ou un pont (au-dessus de l'herbe ou du tablier, pas en dessous) ?
func contains(p: Vector3) -> bool:
	for qi in range(QUARTIERS.size()):
		var id: String = QUARTIERS[qi][0]
		var c: Vector3 = centres[id]
		var q := Vector2(p.x - c.x, p.z - c.z)
		if q.length() < bord_q(qi, atan2(q.y, q.x)) + 4.0 and p.y > c.y - 8.0 and p.y < c.y + 60.0:
			return true
		var tl: Vector2 = _sur_pont(p, id)
		if tl.x > -0.05 and tl.x < 1.05 and tl.y < PONT_L + 1.5:
			var y: float = tablier(id, tl.x).y
			if p.y > y - 6.0 and p.y < y + 12.0:
				return true
	return false


## Un endroit sûr (où reposer quelqu'un qui est tombé) : bien sur l'herbe d'un quartier, ou au milieu d'un pont.
func sur_sol(p: Vector3) -> bool:
	for qi in range(QUARTIERS.size()):
		var id: String = QUARTIERS[qi][0]
		var c: Vector3 = centres[id]
		var q := Vector2(p.x - c.x, p.z - c.z)
		if absf(p.y - c.y) < 1.6 and q.length() < bord_q(qi, atan2(q.y, q.x)) - 5.0:
			return true
		var tl: Vector2 = _sur_pont(p, id)
		if tl.x > 0.05 and tl.x < 0.95 and tl.y < PONT_L - 0.6 and absf(p.y - tablier(id, tl.x).y) < 1.6:
			return true
	return false


## « hg_bulles », « hg_marche », « hg_artisans », « hg_pont_<id> », ou "".
func zone_at(p: Vector3) -> String:
	for qi in range(QUARTIERS.size()):
		var id: String = QUARTIERS[qi][0]
		var c: Vector3 = centres[id]
		if Vector2(p.x - c.x, p.z - c.z).length() < bord_q(qi, atan2(p.z - c.z, p.x - c.x)) + 4.0 and absf(p.y - c.y) < 30.0:
			return "hg_" + id
		var tl: Vector2 = _sur_pont(p, id)
		if tl.x > 0.0 and tl.x < 1.0 and tl.y < PONT_L + 1.5:
			return "hg_pont_" + id
	return ""


# =================================================================== les petits outils

## La clé d'un maillage : la matière et le quartier (un maillage par quartier : chacun se fait en une image).
func _k(cle: String) -> String:
	return cle + "|" + str(_q[0])


func _qp(b: float, r: float, dy: float = 0.0) -> Vector3:
	var c: Vector3 = centres[str(_q[0])]
	return c + Vector3(cos(b) * r, dy, sin(b) * r)


## L'angle (autour du quartier) qui regarde vers la grande île.
func _b0() -> float:
	return float(_q[2]) + PI


func _niv() -> float:
	return (centres[str(_q[0])] as Vector3).y


func _boite(cle: String, c: Vector3, t: Vector3, col: Color, tour: float = 0.0) -> void:
	ile._boite(_k(cle), c, t, col, tour)


func _tube(cle: String, a: Vector3, b: Vector3, r0: float, r1: float, col: Color, n: int = 8) -> void:
	ile._tube(_k(cle), a, b, r0, r1, col, n)


func _boule(cle: String, c: Vector3, s: Vector3, col: Color, n: int = 8) -> void:
	ile._boule(_k(cle), c, s, col, n)


## Un quadrilatère (a, b en bas ; c, d en haut, du même côté), les deux faces.
func _quad(cle: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	var st: SurfaceTool = ile._outil(_k(cle))
	st.set_color(col)
	for v in [a, c, b, b, c, d]:
		st.add_vertex(v)


func _tri(cle: String, a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	var st: SurfaceTool = ile._outil(_k(cle))
	st.set_color(col)
	for v in [a, b, c]:
		st.add_vertex(v)


## Un point du graphe (le chemin des habitants), sur le quartier qu'on construit.
func _pt(nom: String, p: Vector3) -> String:
	return ile._pt(nom, Vector3(p.x, p.y + 0.05, p.z))


## Une place d'habitant (sa hauteur : celle du quartier, pas celle de la grande île).
func _spot(nom: String, pos: Vector3, face: Vector3, pose: String, noeud: String) -> void:
	face.y = 0.0
	var ici: String = ile._pt("s_" + nom, Vector3(pos.x, pos.y + 0.05, pos.z))
	ile._link(ici, noeud)
	ile.spots[nom] = {"pos": Vector3(pos.x, pos.y, pos.z), "face": face.normalized() if face.length() > 0.01 else Vector3(0, 0, 1), "pose": pose, "node": ici}


## Le point du rond du quartier le plus proche.
func _proche_rond(p: Vector3) -> String:
	var best: String = ""
	var bd: float = INF
	for k in ile.points:
		if not str(k).begins_with(str(_q[0]) + "_rond_"):
			continue
		var d: float = (ile.points[k] as Vector3).distance_to(p)
		if d < bd:
			bd = d
			best = str(k)
	return best


func _libre_q(p: Vector3, marge: float, rond_r: float, place_r: float) -> bool:
	var c: Vector3 = centres[str(_q[0])]
	var q := Vector2(p.x - c.x, p.z - c.z)
	var r: float = q.length()
	var b: float = atan2(q.y, q.x)
	if r < place_r + marge or absf(r - rond_r) < 2.6 + marge or r > bord_q(_qi, b) - 4.0:
		return false
	# le chemin du pont (de l'entrée à la place)
	if absf(wrapf(b - _b0(), -PI, PI)) * r < 3.0 + marge:
		return false
	for o in _obstacles:
		if Vector2(p.x - (o[0] as Vector3).x, p.z - (o[0] as Vector3).z).length() < float(o[1]) + marge:
			return false
	return true


## Des arbres-pompons et des fleurs sur les pelouses du quartier (dessinés avec ceux de la grande île).
func _verdure(arbres: int, fleurs: int, rond_r: float, place_r: float) -> void:
	var c: Vector3 = centres[str(_q[0])]
	var R: float = _q[4]
	var poses: int = 0
	var essais: int = 0
	while poses < arbres and essais < 900:
		essais += 1
		var b: float = _rng.randf() * TAU
		var p: Vector3 = c + Vector3(cos(b), 0, sin(b)) * _rng.randf_range(place_r + 3.0, R - 5.0)
		if not _libre_q(p, 2.5, rond_r, place_r):
			continue
		ile._pompon(p, _rng.randf_range(0.75, 1.25), PASTELS[_rng.randi() % PASTELS.size()])
		_obstacles.append([p, 1.6])
		poses += 1
	var cols: Array = [Color(1.0, 0.55, 0.75), Color(1.0, 0.92, 0.5), Color(0.7, 0.8, 1.0), Color(1.0, 1.0, 1.0), Color(0.75, 1.0, 0.8)]
	for k in range(fleurs):
		var b2: float = _rng.randf() * TAU
		var p2: Vector3 = c + Vector3(cos(b2), 0, sin(b2)) * _rng.randf_range(place_r + 1.0, R - 3.5)
		if _libre_q(p2, 0.8, rond_r, place_r):
			ile._fleur(p2, cols[k % cols.size()])


func _banc(c: Vector3, face: Vector3) -> void:
	var t: float = atan2(face.x, face.z)
	_boite("pierre", c + Vector3(0, 0.45, 0), Vector3(1.9, 0.12, 0.55), Color(0.96, 0.94, 0.98), t)
	_boite("pierre", c + Vector3(0, 0.2, 0) + Basis(Vector3.UP, t) * Vector3(0.75, 0, 0), Vector3(0.18, 0.4, 0.45), Color(0.9, 0.88, 0.94), t)
	_boite("pierre", c + Vector3(0, 0.2, 0) + Basis(Vector3.UP, t) * Vector3(-0.75, 0, 0), Vector3(0.18, 0.4, 0.45), Color(0.9, 0.88, 0.94), t)
	ile._collision_boite(c + Vector3(0, 0.3, 0), Vector3(1.9, 0.6, 0.55), t)


func _reverbere(p: Vector3) -> void:
	_tube("pierre", p, p + Vector3(0, 3.2, 0), 0.07, 0.05, Color(0.22, 0.2, 0.3), 6)
	_tube("pierre", p + Vector3(0, 3.2, 0), p + Vector3(0.0, 3.5, 0.0), 0.05, 0.03, Color(0.22, 0.2, 0.3), 6)
	_boule("ampoule", p + Vector3(0, 3.75, 0), Vector3(0.32, 0.36, 0.32), Color(1.0, 0.95, 0.82))
	_boule("or", p + Vector3(0, 4.07, 0), Vector3(0.08, 0.08, 0.08), Color(1.0, 0.8, 0.3))
	ile._collision_cylindre(p, 0.1, 3.4)


## Une bande de chemin (à plat, un peu au-dessus de l'herbe).
func _chemin(a: Vector3, b: Vector3, l: float, col: Color) -> void:
	ile._bande(_k("pave"), a, b, l, col)


# =================================================================== les îles (l'herbe, la montagne renversée, la balustrade)

func etape_iles() -> void:
	for qi in range(QUARTIERS.size()):
		_q = QUARTIERS[qi]
		_qi = qi
		_ile_q()


func _ile_q() -> void:
	var id: String = _q[0]
	var c: Vector3 = centres[id]
	var R: float = _q[4]
	var fond: float = R * 1.55
	var n: int = 56
	var teinte: Color = [Color(0.46, 0.74, 0.62), Color(0.6, 0.78, 0.48), Color(0.5, 0.68, 0.5)][_qi]
	var rs: Array = [0.0, 0.1, 0.22, 0.36, 0.5, 0.64, 0.76, 0.86, 0.94, 1.0]
	var herbe: SurfaceTool = ile._outil(_k("herbe"))
	for j in range(rs.size() - 1):
		for i in range(n):
			var a0: float = TAU * i / n
			var a1: float = TAU * (i + 1) / n
			var quad: Array = []
			for pr in [[a0, rs[j]], [a1, rs[j]], [a0, rs[j + 1]], [a1, rs[j + 1]]]:
				var a: float = pr[0]
				var r: float = float(pr[1]) * (bord_q(_qi, a) - 0.5)
				var v: float = sin(a * 7.0 + r * 0.09 + _qi) * 0.5 + 0.5
				var col: Color = Color(0.36, 0.64, 0.44).lerp(teinte, v).lerp(Color(0.62, 0.8, 0.62), float(pr[1]) * 0.2)
				quad.append([c + Vector3(cos(a) * r, 0.0, sin(a) * r), col])
			for k in [0, 2, 1, 1, 2, 3]:
				herbe.set_color(quad[k][1])
				herbe.add_vertex(quad[k][0])
	var roche: SurfaceTool = ile._outil(_k("roche"))
	var prof: Array = [0.0, 0.03, 0.1, 0.22, 0.38, 0.55, 0.7, 0.83, 0.93, 1.0]
	var anneaux: Array = []
	for j in range(prof.size()):
		var d: float = float(prof[j])
		var ring: Array = []
		for i in range(n + 1):
			var a2: float = TAU * float(i % n) / n
			var f: float = pow(1.0 - d, 1.3) if d > 0.0 else 1.0
			if j == 1:
				f = 0.99
			var bosse: float = 1.0 + (sin(a2 * 9.0 + d * 7.0 + _qi) * 0.07 + sin(a2 * 19.0 - d * 13.0) * 0.04) * clampf(d * 4.0, 0.0, 1.0)
			var r2: float = bord_q(_qi, a2) * f * bosse
			var tord := Vector3(sin(d * 3.0 + _qi) * 4.0, 0, cos(d * 2.0 + _qi) * 3.0) * d
			ring.append(c + Vector3(cos(a2) * r2, -d * fond - (1.2 if j == 1 else 0.0), sin(a2) * r2) + tord)
		anneaux.append(ring)
	for j in range(prof.size() - 1):
		for i in range(n):
			var cols: Array = []
			for jj in [j, j + 1]:
				var d2: float = float(prof[jj])
				var strate: float = sin(d2 * 34.0 + float(i) * 0.07 + _qi) * 0.5 + 0.5
				var cc := Color(0.5, 0.36, 0.5).lerp(Color(0.68, 0.52, 0.66), strate).lerp(Color(0.32, 0.26, 0.42), d2 * 0.6)
				if jj <= 1:
					cc = Color(0.45, 0.32, 0.26)
				cols.append(cc)
			for vc in [[anneaux[j][i], cols[0]], [anneaux[j][i + 1], cols[0]], [anneaux[j + 1][i], cols[1]], [anneaux[j + 1][i], cols[1]], [anneaux[j][i + 1], cols[0]], [anneaux[j + 1][i + 1], cols[1]]]:
				roche.set_color(vc[1])
				roche.add_vertex(vc[0])
	# des cristaux qui sortent de la roche (ils luisent la nuit)
	var cristaux: SurfaceTool = ile._outil(_k("cristal"))
	for k in range(5):
		var a3: float = _rng.randf() * TAU
		var d3: float = _rng.randf_range(0.15, 0.7)
		var pied: Vector3 = c + Vector3(cos(a3), 0, sin(a3)) * bord_q(_qi, a3) * pow(1.0 - d3, 1.3) * 0.97 + Vector3(0, -d3 * fond, 0)
		var dehors := Vector3(cos(a3), -0.6, sin(a3)).normalized()
		var colc: Color = [Color(1.0, 0.5, 0.8), Color(0.4, 0.9, 1.0), Color(0.8, 0.6, 1.0)][(k + _qi) % 3]
		var tmp := SurfaceTool.new()
		tmp.begin(Mesh.PRIMITIVE_TRIANGLES)
		var taille: float = _rng.randf_range(4.0, 9.0)
		Decor._eclat_v235(tmp, _rng, Vector3.ZERO, dehors, 0.22 * taille, taille, 5)
		var arr: Array = tmp.commit_to_arrays()
		var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var cs: PackedColorArray = arr[Mesh.ARRAY_COLOR]
		for i2 in range(vs.size()):
			var lum: float = (cs[i2].r + cs[i2].g + cs[i2].b) / 3.0
			cristaux.set_color(Color(colc.r * (0.45 + lum * 0.7), colc.g * (0.45 + lum * 0.7), colc.b * (0.45 + lum * 0.7)))
			cristaux.add_vertex(pied + vs[i2])
	# le sol où l'on marche : il suit le bord (rien ne porte au-delà de la balustrade)
	var qi2: int = _qi
	ile._sol_secteurs(c, func(b: float) -> float: return bord_q(qi2, b) + 1.0, 48, 6.0)
	# la balustrade blanche tout autour, ouverte au bout du pont
	var nb: int = int(TAU * float(_q[4]) / 3.6)
	var prec: Vector3 = Vector3.INF
	var prec_ouv: bool = true
	for i3 in range(nb + 1):
		var b3: float = TAU * float(i3 % nb) / nb
		var p: Vector3 = c + Vector3(cos(b3), 0, sin(b3)) * (bord_q(_qi, b3) - 2.0)
		var ouv: bool = ouverture(p)
		if not ouv:
			_tube("pierre", p, p + Vector3(0, 1.0, 0), 0.09, 0.07, Color(0.97, 0.96, 1.0), 6)
		if prec != Vector3.INF and not ouv and not prec_ouv and not ouverture((prec + p) * 0.5):
			_tube("pierre", prec + Vector3(0, 1.05, 0), p + Vector3(0, 1.05, 0), 0.08, 0.08, Color(0.99, 0.98, 1.0), 6)
			_tube("pierre", prec + Vector3(0, 0.15, 0), p + Vector3(0, 0.15, 0), 0.06, 0.06, Color(0.95, 0.94, 0.98), 5)
			var m: Vector3 = (prec + p) * 0.5
			var dd: Vector3 = p - prec
			ile._collision_boite(m + Vector3(0, 1.1, 0), Vector3(0.4, 2.2, dd.length() + 0.3), atan2(dd.x, dd.z))
		prec = p
		prec_ouv = ouv


# =================================================================== les ponts et leurs avenues

func etape_ponts() -> void:
	for qi in range(QUARTIERS.size()):
		_q = QUARTIERS[qi]
		_qi = qi
		_pont()


func _pont() -> void:
	var id: String = _q[0]
	var a: Vector3 = ponts[id][0]
	var b: Vector3 = ponts[id][1]
	var u: Vector3 = Vector3(b.x - a.x, 0, b.z - a.z).normalized()
	var x: Vector3 = u.cross(Vector3.UP).normalized()
	var gel: Color = [Color(0.5, 0.88, 1.0, 0.6), Color(1.0, 0.72, 0.42, 0.6), Color(0.95, 0.5, 0.78, 0.6)][_qi]
	var dessus := Color(0.95, 0.9, 0.93)
	var blanc := Color(0.97, 0.95, 1.0)
	var orc := Color(1.0, 0.8, 0.3)
	var prec: Array = []
	for k in range(PONT_N + 1):
		var t: float = float(k) / PONT_N
		var p: Vector3 = tablier(id, t)
		# (sous le tablier, une voûte : épaisse aux bouts, là où elle s'appuie sur la roche, fine au milieu)
		var dessous: float = 0.55 + 5.0 * pow(1.0 - sin(PI * t), 1.6)
		var cur: Array = [p, p.y - dessous]
		if not prec.is_empty():
			var p0: Vector3 = prec[0]
			var p1: Vector3 = p
			# le dessus (le pavé), la bande de gelée au milieu
			_quad("pave", p0 + x * PONT_L, p1 + x * PONT_L, p0 - x * PONT_L, p1 - x * PONT_L, dessus)
			_quad("gelee", p0 + x * 0.6 + Vector3.UP * 0.02, p1 + x * 0.6 + Vector3.UP * 0.02, p0 - x * 0.6 + Vector3.UP * 0.02, p1 - x * 0.6 + Vector3.UP * 0.02, gel)
			# les flancs (jusqu'à la voûte) et le dessous
			for s in [-1.0, 1.0]:
				var o: Vector3 = x * PONT_L * s
				_quad("pierre", Vector3(p0.x, float(prec[1]), p0.z) + o, Vector3(p1.x, float(cur[1]), p1.z) + o, p0 + o, p1 + o, blanc)
			_quad("pierre", Vector3(p0.x, float(prec[1]), p0.z) - x * PONT_L, Vector3(p1.x, float(cur[1]), p1.z) - x * PONT_L,
				Vector3(p0.x, float(prec[1]), p0.z) + x * PONT_L, Vector3(p1.x, float(cur[1]), p1.z) + x * PONT_L, Color(0.9, 0.88, 0.95))
			# une bande d'or le long des flancs
			for s2 in [-1.0, 1.0]:
				var o2: Vector3 = x * (PONT_L + 0.02) * s2
				_quad("or", p0 + o2 - Vector3.UP * 0.32, p1 + o2 - Vector3.UP * 0.32, p0 + o2 - Vector3.UP * 0.2, p1 + o2 - Vector3.UP * 0.2, orc)
			# le sol (une rampe qui suit le tablier) et les garde-corps (on ne tombe pas)
			_rampe(p0, p1, PONT_L + 0.2, 0.7)
			for s3 in [-1.0, 1.0]:
				var m: Vector3 = (p0 + p1) * 0.5 + x * (PONT_L + 0.1) * s3
				ile._collision_boite(m + Vector3(0, 0.9, 0), Vector3(0.3, 2.2, p0.distance_to(p1) + 0.15), atan2(u.x, u.z))
		prec = cur
	# les parapets : des piliers de marbre, une main courante d'or, des panneaux de gelée entre les deux
	var pas: int = 2
	for k2 in range(0, PONT_N + 1, pas):
		var t0: float = float(k2) / PONT_N
		var q0: Vector3 = tablier(id, t0)
		for s4 in [-1.0, 1.0]:
			var o4: Vector3 = x * (PONT_L - 0.12) * s4
			_tube("pierre", q0 + o4, q0 + o4 + Vector3.UP * 1.05, 0.11, 0.09, blanc, 6)
			_boule("or", q0 + o4 + Vector3.UP * 1.12, Vector3.ONE * 0.16, orc, 6)
			if k2 + pas <= PONT_N:
				var q1: Vector3 = tablier(id, float(k2 + pas) / PONT_N)
				_tube("or", q0 + o4 + Vector3.UP * 1.02, q1 + o4 + Vector3.UP * 1.02, 0.05, 0.05, orc, 5)
				_quad("gelee", q0 + o4 + Vector3.UP * 0.12, q1 + o4 + Vector3.UP * 0.12, q0 + o4 + Vector3.UP * 0.95, q1 + o4 + Vector3.UP * 0.95, Color(gel.r, gel.g, gel.b, 0.45))
	# deux réverbères, une lampe au milieu
	_reverbere(tablier(id, 0.3) - x * (PONT_L - 0.35))
	_reverbere(tablier(id, 0.7) + x * (PONT_L - 0.35))
	ile._lampe(tablier(id, 0.5) + Vector3(0, 4.0, 0), Color(1.0, 0.86, 0.6), 16.0)
	# une arche à chaque bout, et de chaque côté un bout de mur qui ferme la balustrade
	_arche(a + u * 1.0, x, u)
	_arche(b - u * 1.0, x, -u)
	# l'avenue, du rond de la ville au pont (pavée, bordée de réverbères)
	var ang: float = _q[2]
	var r_dep: float = 47.0
	var r_fin: float = ile.bord(ang) - 3.0
	_chemin(ile.A(ang, r_dep, 0.0), a, 4.2, Color(0.93, 0.88, 0.92))
	var rr: float = 58.0
	while rr < r_fin - 6.0:
		for s5 in [-1.0, 1.0]:
			_reverbere(ile.A(ang, rr, 0.0) + Vector3(cos(ang), 0, sin(ang)).cross(Vector3.UP) * 3.6 * s5)
		rr += 15.0
	# le chemin des habitants : le rond de la ville, l'avenue, le pont, l'entrée du quartier
	var prec_n: String = ile._proche_rond(ile.A(ang, 46.0, 0.0))
	var nav: int = int((r_fin - r_dep) / 10.0)
	for k3 in range(nav):
		var nom: String = ile._pt("av_%s_%d" % [id, k3], ile.A(ang, lerpf(r_dep + 4.0, r_fin - 2.0, float(k3) / maxf(1.0, float(nav - 1))), 0.05))
		ile._link(prec_n, nom)
		prec_n = nom
	for k4 in range(7):
		var nom2: String = ile._pt("pont_%s_%d" % [id, k4], tablier(id, float(k4) / 6.0) + Vector3(0, 0.05, 0))
		ile._link(prec_n, nom2)
		prec_n = nom2
	_spot("pont_" + id, tablier(id, 0.5) + x * (PONT_L - 0.7), x, "debout", "pont_%s_3" % id)
	ile.objets["pont_" + id] = tablier(id, 0.5)


## Une rampe (le sol d'un tronçon de pont) : un prisme qui suit la pente, épais de « ep ».
func _rampe(p0: Vector3, p1: Vector3, l: float, ep: float) -> void:
	var d := Vector3(p1.x - p0.x, 0, p1.z - p0.z).normalized()
	var x: Vector3 = d.cross(Vector3.UP).normalized() * l
	var e: Vector3 = d * 0.05
	var pts := PackedVector3Array()
	for p in [p0 - e + x, p0 - e - x, p1 + e + x, p1 + e - x]:
		pts.append(p)
		pts.append(p - Vector3(0, ep, 0))
	var cs := CollisionShape3D.new()
	var sh := ConvexPolygonShape3D.new()
	sh.points = pts
	cs.shape = sh
	ile._corps.add_child(cs)


## Une arche au bout d'un pont (« dehors » : vers le pont) : deux piliers de marbre, un arc d'or, l'emblème du
## quartier au sommet ; et, de chaque côté, un bout de mur bas qui rejoint la balustrade.
func _arche(c: Vector3, x: Vector3, dehors: Vector3) -> void:
	var blanc := Color(0.97, 0.95, 1.0)
	var orc := Color(1.0, 0.8, 0.3)
	var e: float = PONT_L + 0.5
	var h: float = 5.6
	for s in [-1.0, 1.0]:
		var p: Vector3 = c + x * e * s
		_boite("pierre", p + Vector3(0, 0.3, 0), Vector3(1.1, 0.6, 1.1), Color(0.92, 0.9, 0.96), atan2(x.x, x.z))
		_tube("marbre", p + Vector3(0, 0.6, 0), p + Vector3(0, h, 0), 0.42, 0.36, blanc, 12)
		_boite("or", p + Vector3(0, h + 0.12, 0), Vector3(0.95, 0.24, 0.95), orc, atan2(x.x, x.z))
		_boule("or", p + Vector3(0, h + 0.5, 0), Vector3(0.5, 0.45, 0.5), orc, 8)
		ile._collision_cylindre(p, 0.55, h)
		# le mur bas, jusqu'à la balustrade
		var m0: Vector3 = p + x * s * 0.55
		var m1: Vector3 = p + x * s * 6.2
		_boite("pierre", (m0 + m1) * 0.5 + Vector3(0, 0.5, 0), Vector3(0.36, 1.0, m0.distance_to(m1)), blanc, atan2(x.x, x.z))
		_boite("or", (m0 + m1) * 0.5 + Vector3(0, 1.04, 0), Vector3(0.42, 0.08, m0.distance_to(m1)), orc, atan2(x.x, x.z))
		ile._collision_boite((m0 + m1) * 0.5 + Vector3(0, 1.1, 0), Vector3(0.45, 2.2, m0.distance_to(m1)), atan2(x.x, x.z))
	# l'arc : un demi-cercle d'or d'un pilier à l'autre
	var prec := Vector3.INF
	for k in range(13):
		var an: float = PI * k / 12.0
		var p2: Vector3 = c + x * cos(an) * e + Vector3(0, h + 0.5 + sin(an) * e * 0.8, 0)
		if prec != Vector3.INF:
			_tube("or", prec, p2, 0.17, 0.17, orc, 6)
		prec = p2
	var haut: Vector3 = c + Vector3(0, h + 0.5 + e * 0.8, 0)
	match str(_q[0]):
		"bulles":
			for k2 in range(3):
				_boule("gelee", haut + Vector3(0, 0.55 + k2 * 0.05, 0) + x * ((k2 - 1) * 0.55), Vector3.ONE * (0.55 - 0.1 * absf(k2 - 1)), Color(0.55, 0.9, 1.0, 0.7), 10)
		"marche":
			ile._rond(_k("or"), haut + Vector3(0, 0.75, 0), dehors, 0.62, orc)
			ile._rond(_k("pierre"), haut + Vector3(0, 0.75, 0) + dehors * 0.03, dehors, 0.5, Color(0.98, 0.96, 0.9))
			ile._rond(_k("pierre"), haut + Vector3(0, 0.75, 0) - dehors * 0.03, -dehors, 0.5, Color(0.98, 0.96, 0.9))
		"artisans":
			_boule("or", haut + Vector3(0, 0.45, 0), Vector3(0.7, 0.35, 0.7), orc, 10)
			_tube("or", haut + Vector3(0, 0.55, 0), haut + Vector3(0, 1.5, 0) + x * 0.35, 0.07, 0.06, orc, 6)


# =================================================================== les maisons des quartiers

## Une maison : « goutte » (comme en ville), « deux_bulles » (une goutte et sa petite sœur), « tour » (une goutte
## haute et fine, un balcon, un fanion). Rend le point devant la porte.
func _maison(p: Vector3, face: Vector3, R: float, H: float, col: Color, genre: String) -> Vector3:
	face = face.normalized()
	var x: Vector3 = face.cross(Vector3.UP).normalized()
	var orc := Color(1.0, 0.8, 0.3)
	if genre == "tour":
		R *= 0.78
		H *= 1.45
	var st: SurfaceTool = ile._outil(_k("maison"))
	Blob.goutte_maille(R, H, col, 32, 16, st, p)
	_boule("or", p + Vector3(0, H + 0.25, 0), Vector3(0.6, 0.6, 0.6), orc)
	var ent: Vector3 = p + face * (Blob.rayon_goutte(0.12) * R + 0.02)
	ile._rond(_k("bois"), ent + Vector3(0, 1.15, 0), face, 0.8, Color(0.42, 0.26, 0.3), 1.4)
	_boule("or", ent + face * 0.06 + x * 0.45 + Vector3(0, 1.05, 0), Vector3.ONE * 0.12, orc)
	for s in [-1.0, 1.0]:
		var dirw: Vector3 = face.rotated(Vector3.UP, s * 0.55)
		var t: float = 0.42
		ile._rond(_k("vitre"), p + dirw * (Blob.rayon_goutte(t) * R + 0.03) + Vector3(0, t * H, 0), dirw, 0.55, Color(1.0, 0.92, 0.7))
		ile._rond(_k("or"), p + dirw * (Blob.rayon_goutte(t) * R + 0.015) + Vector3(0, t * H, 0), dirw, 0.66, orc)
	_boite("toile", ent + face * 0.7 + Vector3(0, 0.02, 0), Vector3(1.4, 0.03, 0.8), col.darkened(0.25), atan2(face.x, face.z))
	ile._collision_cylindre(p, R * 0.95, H * 0.7)
	match genre:
		"deux_bulles":
			# la petite sœur, derrière, sur le côté, reliée par un anneau d'or
			var p2: Vector3 = p - face * R * 0.55 + x * R * 0.95
			Blob.goutte_maille(R * 0.62, H * 0.72, PASTELS[(PASTELS.find(col) + 3) % PASTELS.size()] if PASTELS.has(col) else col.lightened(0.2), 28, 14, st, p2)
			_boule("or", p2 + Vector3(0, H * 0.72 + 0.2, 0), Vector3(0.42, 0.42, 0.42), orc)
			_tube("or", p + Vector3(0, H * 0.48, 0) + x * R * 0.55, p2 + Vector3(0, H * 0.4, 0) - x * R * 0.3, 0.12, 0.12, orc, 6)
			ile._rond(_k("vitre"), p2 + face.rotated(Vector3.UP, -0.4) * (Blob.rayon_goutte(0.45) * R * 0.62 + 0.03) + Vector3(0, H * 0.72 * 0.45, 0), face.rotated(Vector3.UP, -0.4), 0.4, Color(1.0, 0.92, 0.7))
			ile._collision_cylindre(p2, R * 0.6, H * 0.5)
		"tour":
			# un balcon tout autour, un fanion en haut
			var hb: float = H * 0.62
			var rb: float = Blob.rayon_goutte(0.62) * R
			ile._anneau(_k("pierre"), p + Vector3(0, hb, 0), rb - 0.1, rb + 0.9, Color(0.97, 0.95, 1.0), 28)
			for k in range(14):
				var an: float = TAU * k / 14.0
				var q: Vector3 = p + Vector3(cos(an), 0, sin(an)) * (rb + 0.8) + Vector3(0, hb, 0)
				_tube("pierre", q, q + Vector3(0, 0.8, 0), 0.05, 0.05, Color(0.97, 0.95, 1.0), 5)
			ile._anneau(_k("or"), p + Vector3(0, hb + 0.82, 0), rb + 0.74, rb + 0.86, orc, 28)
			_tube("pierre", p + Vector3(0, H + 0.4, 0), p + Vector3(0, H + 2.6, 0), 0.05, 0.04, Color(0.3, 0.26, 0.36), 5)
			_boite("toile", p + Vector3(0, H + 2.3, 0) + x * 0.55, Vector3(1.0, 0.5, 0.04), col.darkened(0.35), atan2(x.x, x.z) + PI * 0.5)
	# la cheminée
	var dirc: Vector3 = face.rotated(Vector3.UP, 2.4)
	var pc: Vector3 = p + dirc * Blob.rayon_goutte(0.6) * R * 0.85 + Vector3(0, H * 0.6, 0)
	_tube("pierre", pc, pc + Vector3(0, H * 0.33, 0), 0.32, 0.28, Color(0.9, 0.86, 0.94), 8)
	return ent + face * 1.4


## Pose la maison de « proprio » : la porte, son chemin jusqu'au rond, la place dans le graphe.
func _poser_maison(proprio: String, b: float, r: float, R: float, H: float, col: Color, genre: String) -> void:
	var p: Vector3 = _qp(b, r)
	var face: Vector3 = (centres[str(_q[0])] - p)
	face.y = 0.0
	var porte: Vector3 = _maison(p, face, R, H, col, genre)
	var nom: String = "porte_" + proprio
	_pt(nom, Vector3(porte.x, _niv(), porte.z))
	var rond: String = _proche_rond(porte)
	ile._link(nom, rond)
	_chemin(Vector3(porte.x, _niv(), porte.z), ile.points[rond], 1.8, Color(0.9, 0.85, 0.9))
	ile.maisons.append({"nom": nom, "pos": p, "face": face.normalized()})
	ile.doors[nom] = porte
	_obstacles.append([p, R + 3.5])


## Le réseau d'un quartier : la place au milieu, un rond, l'entrée (le bout du pont), les chemins pavés.
func _reseau(rond_r: float, n: int) -> void:
	var id: String = _q[0]
	var c: Vector3 = centres[id]
	var pave := Color(0.93, 0.88, 0.92)
	_pt(id + "_place", c)
	for k in range(n):
		_pt(id + "_rond_%d" % k, _qp(_b0() + TAU * k / n, rond_r))
	for k in range(n):
		ile._link(id + "_rond_%d" % k, id + "_rond_%d" % ((k + 1) % n))
		_chemin(_qp(_b0() + TAU * k / n, rond_r), _qp(_b0() + TAU * (k + 1) / n, rond_r), 3.4, pave)
	ile._link(id + "_place", id + "_rond_0")
	ile._link(id + "_place", id + "_rond_%d" % int(n * 0.5))
	_pt(id + "_entree", ponts[id][1])
	ile._link(id + "_entree", "pont_%s_6" % id)
	ile._link(id + "_entree", id + "_rond_0")
	_chemin(ponts[id][1], _qp(_b0(), rond_r), 4.2, pave)
	_obstacles.append([ponts[id][1], 5.0])


# =================================================================== le Quartier des Bulles

func etape_bulles() -> void:
	_q = QUARTIERS[0]
	_qi = 0
	_obstacles = []
	var c: Vector3 = centres["bulles"]
	fontaine = c
	_reseau(19.0, 10)
	# la place : une mosaïque de cercles bleus, roses et blancs, et des bulles dessinées
	ile._disque(_k("pave"), c + Vector3(0, 0.02, 0), 11.5, Color(0.9, 0.94, 1.0), Color(0.78, 0.86, 0.98), 40)
	var bandes: Array = [[4.0, 4.6, Color(0.62, 0.8, 1.0)], [6.4, 6.9, Color(1.0, 0.78, 0.88)], [8.6, 9.4, Color(0.62, 0.8, 1.0)], [10.8, 11.5, Color(0.98, 0.97, 1.0)]]
	for bd in bandes:
		ile._anneau(_k("pave"), c + Vector3(0, 0.03, 0), float(bd[0]), float(bd[1]), bd[2], 40)
	for k in range(12):
		var bk: float = TAU * k / 12.0
		var rk: float = 7.7
		ile._anneau(_k("pave"), c + Vector3(cos(bk) * rk, 0.035, sin(bk) * rk), 0.35 + 0.18 * (k % 3), 0.5 + 0.18 * (k % 3), Color(0.55, 0.75, 1.0) if k % 2 == 0 else Color(1.0, 0.7, 0.85), 16)
	_chemin(_qp(_b0(), 11.0), _qp(_b0(), 19.0), 3.4, Color(0.93, 0.88, 0.92))
	_chemin(_qp(_b0() + PI, 11.0), _qp(_b0() + PI, 19.0), 3.4, Color(0.93, 0.88, 0.92))
	# la fontaine à bulles : un bassin, trois gouttes de gelée l'une sur l'autre, des bulles qui montent
	var st: SurfaceTool = ile._outil(_k("pierre"))
	st.set_color(Color(0.97, 0.95, 1.0))
	Outils.tube(st, c, c + Vector3(0, 0.6, 0), 3.6, 3.4, 32)
	ile._anneau(_k("pierre"), c + Vector3(0, 0.61, 0), 3.0, 3.6, Color(0.99, 0.98, 1.0), 32)
	ile._disque(_k("gelee"), c + Vector3(0, 0.45, 0), 3.0, Color(0.45, 0.8, 1.0, 0.7), Color(0.6, 0.9, 1.0, 0.6), 32)
	var gs: SurfaceTool = ile._outil(_k("gelee"))
	Blob.goutte_maille(1.1, 1.5, Color(0.45, 0.85, 0.95, 0.75), 24, 12, gs, c + Vector3(0, 0.5, 0))
	Blob.goutte_maille(0.8, 1.1, Color(0.75, 0.6, 1.0, 0.75), 24, 12, gs, c + Vector3(0, 1.85, 0))
	Blob.goutte_maille(0.55, 0.8, Color(1.0, 0.6, 0.8, 0.75), 24, 12, gs, c + Vector3(0, 2.85, 0))
	_boule("or", c + Vector3(0, 3.75, 0), Vector3.ONE * 0.3, Color(1.0, 0.8, 0.3))
	ile._collision_cylindre(c, 3.6, 0.65)
	ile._collision_cylindre(c, 1.0, 3.6)
	ile.objets["fontaine_bulles"] = c + Vector3(0, 1.0, 0)
	_bulles_creer(c + Vector3(0, 3.6, 0))
	_obstacles.append([c, 12.0])
	# les huit maisons autour (des gouttes, des maisons à deux bulles, des tours)
	var genres: Array = ["goutte", "deux_bulles", "tour", "goutte", "deux_bulles", "goutte", "tour", "deux_bulles"]
	for i in range(MAISONS_BULLES.size()):
		var b: float = _b0() + 0.85 + float(i) * (TAU - 1.7) / 7.0
		_poser_maison(MAISONS_BULLES[i], b, 31.0 + 1.5 * sin(i * 2.1), _rng.randf_range(5.0, 5.8), _rng.randf_range(7.4, 8.6), PASTELS[(i + 2) % PASTELS.size()], genres[i])
	# quatre bancs, quatre places autour de la fontaine, trois au bord du rond
	for k2 in range(4):
		var b2: float = _b0() + PI * 0.25 + PI * 0.5 * k2
		var pb: Vector3 = _qp(b2, 13.5)
		var dirb := Vector3(cos(b2), 0, sin(b2))
		_banc(pb, -dirb)
		_spot("bulles_banc_%d" % (k2 + 1), pb + dirb * 0.2, -dirb, "assis", _proche_place(pb))
	for k3 in range(4):
		var b3: float = _b0() + PI * 0.5 * k3
		var dirf := Vector3(cos(b3), 0, sin(b3))
		_spot("bulles_fontaine_%d" % (k3 + 1), _qp(b3, 5.2), -dirf, "debout", "bulles_place")
	for k4 in range(3):
		var b4: float = _b0() + 1.4 + k4 * 1.75
		_spot("bulles_rue_%d" % (k4 + 1), _qp(b4, 21.5), Vector3(cos(b4), 0, sin(b4)), "debout", _proche_rond(_qp(b4, 19.0)))
	# les réverbères, les lampes
	for k5 in range(8):
		_reverbere(_qp(_b0() + TAU * (k5 + 0.5) / 8.0, 15.5))
	for k6 in range(3):
		ile._lampe(_qp(_b0() + TAU * k6 / 3.0 + 0.5, 15.5, 3.8), Color(0.75, 0.9, 1.0), 16.0)
	_verdure(26, 160, 19.0, 12.0)


func _proche_place(p: Vector3) -> String:
	return str(_q[0]) + "_place" if (p - centres[str(_q[0])]).length() < 15.0 else _proche_rond(p)


func _bulles_creer(depuis: Vector3) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.85, 0.95, 1.0, 0.22)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.02
	m.metallic_specular = 1.0
	m.rim_enabled = true
	m.rim = 1.0
	m.rim_tint = 0.3
	m.emission_enabled = true
	m.emission = Color(0.6, 0.7, 1.0)
	m.emission_energy_multiplier = 0.15
	var sp := SphereMesh.new()
	sp.radius = 0.5
	sp.height = 1.0
	sp.radial_segments = 14
	sp.rings = 7
	for k in range(14):
		var mi := MeshInstance3D.new()
		mi.mesh = sp
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.name = "Bulle_%d" % k
		add_child(mi)
		var b: Array = [mi, _rng.randf_range(0.0, 9.0), _rng.randf_range(0.6, 1.3), _rng.randf() * TAU, _rng.randf_range(0.18, 0.5), _rng.randf_range(6.0, 12.0)]
		_bulles.append(b)
		_bulle_poser(b, depuis)
	set_meta("bulles_depuis", depuis)


func _bulle_poser(b: Array, depuis: Vector3) -> void:
	var mi: MeshInstance3D = b[0]
	var h: float = b[1]
	var ph: float = b[3]
	var f: float = h / float(b[5])
	var s: float = float(b[4]) * (0.4 + 0.6 * clampf(f * 4.0, 0.0, 1.0)) * (1.0 - smoothstep(0.88, 1.0, f) * 0.9)
	mi.position = depuis + Vector3(sin(ph + h * 0.6) * h * 0.18, h, cos(ph * 1.3 + h * 0.45) * h * 0.18) - (global_position if is_inside_tree() else Vector3.ZERO)
	mi.scale = Vector3.ONE * s


## Les bulles montent (seulement quand on est assez près pour les voir).
func tick(delta: float) -> void:
	_t += delta
	if _bulles.is_empty() or not is_inside_tree():
		return
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null or cam.global_position.distance_to(fontaine) > 170.0:
		return
	var depuis: Vector3 = get_meta("bulles_depuis", fontaine)
	for b in _bulles:
		b[1] = float(b[1]) + delta * float(b[2])
		if float(b[1]) > float(b[5]):
			b[1] = 0.0
			b[3] = _rng.randf() * TAU
			b[5] = _rng.randf_range(6.0, 12.0)
		_bulle_poser(b, depuis)


# =================================================================== le Quartier du Marché

func etape_marche() -> void:
	_q = QUARTIERS[1]
	_qi = 1
	_obstacles = []
	var c: Vector3 = centres["marche"]
	halle = c
	_reseau(24.5, 12)
	var u := Vector3(cos(_b0()), 0, sin(_b0()))      # l'axe de la Halle : vers le pont
	var v: Vector3 = u.cross(Vector3.UP).normalized()
	var tour: float = atan2(u.x, u.z)
	var blanc := Color(0.97, 0.96, 1.0)
	var orc := Color(1.0, 0.8, 0.3)
	# le sol : un damier de marbre
	var ms: SurfaceTool = ile._outil(_k("marbre"))
	var nu: int = 16
	var nv: int = 10
	for i in range(nu):
		for j in range(nv):
			var u0: float = -HALLE_L - 0.6 + (2.0 * HALLE_L + 1.2) * i / nu
			var u1: float = -HALLE_L - 0.6 + (2.0 * HALLE_L + 1.2) * (i + 1) / nu
			var v0: float = -HALLE_W - 0.6 + (2.0 * HALLE_W + 1.2) * j / nv
			var v1: float = -HALLE_W - 0.6 + (2.0 * HALLE_W + 1.2) * (j + 1) / nv
			var col: Color = Color(0.98, 0.96, 0.95) if (i + j) % 2 == 0 else Color(0.86, 0.76, 0.84)
			ms.set_color(col)
			for w in [[u0, v0], [u1, v0], [u0, v1], [u0, v1], [u1, v0], [u1, v1]]:
				ms.add_vertex(c + u * float(w[0]) + v * float(w[1]) + Vector3(0, 0.035, 0))
	# les colonnes : sept de chaque long côté, deux de chaque pignon (l'entrée au milieu)
	var cols: Array = []
	for k in range(7):
		for s in [-1.0, 1.0]:
			cols.append(u * (-HALLE_L + 5.0 * k) + v * HALLE_W * s)
	for s2 in [-1.0, 1.0]:
		for s3 in [-1.0, 1.0]:
			cols.append(u * HALLE_L * s2 + v * 4.5 * s3)
	for o in cols:
		var p: Vector3 = c + o
		_boite("pierre", p + Vector3(0, 0.25, 0), Vector3(1.1, 0.5, 1.1), Color(0.92, 0.9, 0.96), tour)
		_tube("marbre", p + Vector3(0, 0.5, 0), p + Vector3(0, HALLE_H - 0.3, 0), 0.42, 0.37, blanc, 12)
		_boite("or", p + Vector3(0, HALLE_H - 0.15, 0), Vector3(1.0, 0.3, 1.0), orc, tour)
		ile._collision_cylindre(p, 0.48, HALLE_H)
	# l'entablement, sa bande d'or
	for s4 in [-1.0, 1.0]:
		_boite("pierre", c + v * HALLE_W * s4 + Vector3(0, HALLE_H + 0.4, 0), Vector3(0.9, 0.8, 2.0 * HALLE_L + 0.9), blanc, tour)
		_boite("pierre", c + u * HALLE_L * s4 + Vector3(0, HALLE_H + 0.4, 0), Vector3(2.0 * HALLE_W + 0.9, 0.8, 0.9), blanc, tour)
		_boite("or", c + v * (HALLE_W + 0.46) * s4 + Vector3(0, HALLE_H + 0.12, 0), Vector3(0.04, 0.14, 2.0 * HALLE_L + 0.9), orc, tour)
	# la voûte de gelée dorée (des bandes miel et rose), sur sept arcs d'or ; les pignons
	var y0: float = HALLE_H + 0.8
	var hv: float = 4.4
	var na: int = 14
	for i2 in range(6):
		var ua: float = -HALLE_L - 0.4 + (2.0 * HALLE_L + 0.8) * i2 / 6.0
		var ub: float = -HALLE_L - 0.4 + (2.0 * HALLE_L + 0.8) * (i2 + 1) / 6.0
		var gc: Color = Color(1.0, 0.72, 0.3, 0.78) if i2 % 2 == 0 else Color(1.0, 0.6, 0.62, 0.78)
		for j2 in range(na):
			var t0: float = PI * j2 / na
			var t1: float = PI * (j2 + 1) / na
			var a0: Vector3 = v * cos(t0) * (HALLE_W + 0.4) + Vector3(0, y0 + sin(t0) * hv, 0)
			var a1: Vector3 = v * cos(t1) * (HALLE_W + 0.4) + Vector3(0, y0 + sin(t1) * hv, 0)
			_quad("gelee", c + u * ua + a0, c + u * ub + a0, c + u * ua + a1, c + u * ub + a1, gc)
	for k2 in range(7):
		var ur: float = -HALLE_L + 5.0 * k2
		var prec := Vector3.INF
		for j3 in range(na + 1):
			var t2: float = PI * j3 / na
			var p2: Vector3 = c + u * ur + v * cos(t2) * (HALLE_W + 0.45) + Vector3(0, y0 + sin(t2) * (hv + 0.05), 0)
			if prec != Vector3.INF:
				_tube("or", prec, p2, 0.13, 0.13, orc, 6)
			prec = p2
	for s5 in [-1.0, 1.0]:
		var cg: Vector3 = c + u * (HALLE_L + 0.42) * s5
		for j4 in range(na):
			var t3: float = PI * j4 / na
			var t4: float = PI * (j4 + 1) / na
			_tri("gelee", cg + Vector3(0, y0, 0), cg + v * cos(t3) * (HALLE_W + 0.4) + Vector3(0, y0 + sin(t3) * hv, 0),
				cg + v * cos(t4) * (HALLE_W + 0.4) + Vector3(0, y0 + sin(t4) * hv, 0), Color(1.0, 0.85, 0.55, 0.7))
		# l'horloge du marché, au pignon
		var ch: Vector3 = cg + u * s5 * 0.08 + Vector3(0, y0 + 1.7, 0)
		var n_out: Vector3 = u * s5
		ile._rond(_k("or"), ch, n_out, 1.55, orc)
		ile._rond(_k("pierre"), ch + n_out * 0.04, n_out, 1.3, Color(0.99, 0.97, 0.92))
		for k3 in range(12):
			var an: float = TAU * k3 / 12.0
			_boite("or", ch + n_out * 0.07 + v * cos(an) * 1.08 + Vector3(0, sin(an) * 1.08, 0), Vector3(0.12, 0.12, 0.04), orc, tour)
		_boite("noir", ch + n_out * 0.09 + Vector3(0, 0.38, 0), Vector3(0.08, 0.8, 0.03), Color(0.05, 0.05, 0.08), tour)
		_boite("noir", ch + n_out * 0.1 + v * 0.3 * s5 + Vector3(0, 0.1, 0), Vector3(0.62, 0.07, 0.03), Color(0.05, 0.05, 0.08), tour)
		_boule("or", ch + n_out * 0.12, Vector3.ONE * 0.14, orc)
		_boule("or", cg + Vector3(0, y0 + hv + 0.35, 0), Vector3.ONE * 0.4, orc)
	# au faîte, une goutte d'or
	var fo: SurfaceTool = ile._outil(_k("or"))
	Blob.goutte_maille(0.7, 1.4, orc, 20, 10, fo, c + Vector3(0, y0 + hv - 0.1, 0))
	# l'allée : le chemin des habitants et des passants (avant les étals : leurs places s'y raccrochent)
	for k5 in range(3):
		_pt("marche_halle_%d" % k5, c + u * (12.0 - 12.0 * k5))
	ile._link("marche_halle_0", "marche_halle_1")
	ile._link("marche_halle_1", "marche_halle_2")
	ile._link("marche_halle_0", "marche_rond_0")
	ile._link("marche_halle_2", "marche_rond_6")
	# les six étals (trois de chaque côté de l'allée)
	var pos_etals: Array = []
	for s6 in [-1.0, 1.0]:
		for k4 in range(3):
			pos_etals.append([u * (-9.0 + 9.0 * k4), s6])
	for i3 in range(ETALS.size()):
		var e: Array = ETALS[i3]
		_etal(c + pos_etals[i3][0] + v * 5.2 * float(pos_etals[i3][1]), -v * float(pos_etals[i3][1]), u, str(e[1]), e[2], i3 + 1)
	_chemin(c + u * (HALLE_L + 0.6), _qp(_b0(), 24.5), 4.0, Color(0.93, 0.88, 0.92))
	_chemin(c - u * (HALLE_L + 0.6), _qp(_b0() + PI, 24.5), 4.0, Color(0.93, 0.88, 0.92))
	for k6 in range(4):
		var uu: float = [-12.5, -4.5, 4.5, 12.5][k6]
		_spot("marche_allee_%d" % (k6 + 1), c + u * uu + v * (1.2 if k6 % 2 == 0 else -1.2), v * (-1.0 if k6 % 2 == 0 else 1.0), "debout", "marche_halle_%d" % (2 if uu < -6.0 else (1 if uu < 6.0 else 0)))
	for s7 in [-1.0, 1.0]:
		var pp: Vector3 = c + u * (HALLE_L + 3.5) * s7 + v * 2.6
		_spot("marche_parvis_%d" % (1 if s7 > 0.0 else 2), pp, -u * s7, "debout", "marche_halle_0" if s7 > 0.0 else "marche_halle_2")
	# la lumière : deux lampes sous la voûte, des réverbères aux coins
	for s8 in [-1.0, 1.0]:
		ile._lampe(c + u * 7.5 * s8 + Vector3(0, 6.0, 0), Color(1.0, 0.85, 0.55), 18.0)
		for s9 in [-1.0, 1.0]:
			_reverbere(c + u * (HALLE_L + 2.2) * s8 + v * (HALLE_W + 2.2) * s9)
	_obstacles.append([c, sqrt(HALLE_L * HALLE_L + HALLE_W * HALLE_W) + 3.0])
	ile.objets["halle"] = c + Vector3(0, 1.0, 0)
	# quatre maisons, sur les côtés
	var rel: Array = [PI * 0.5 - 0.42, PI * 0.5 + 0.42, -PI * 0.5 - 0.42, -PI * 0.5 + 0.42]
	var genres: Array = ["deux_bulles", "goutte", "tour", "goutte"]
	for i4 in range(MAISONS_MARCHE.size()):
		_poser_maison(MAISONS_MARCHE[i4], _b0() + float(rel[i4]), 39.0, _rng.randf_range(5.0, 5.7), _rng.randf_range(7.4, 8.4), PASTELS[(i4 + 5) % PASTELS.size()], genres[i4])
	_verdure(22, 140, 24.5, 19.0)


## Un étal de la Halle : le comptoir peint, l'auvent rayé sur quatre perches d'or, ce qu'il vend en vitrine ;
## le marchand derrière (« marche_etal_<n> »).
func _etal(p: Vector3, vers_allee: Vector3, long: Vector3, genre: String, col: Color, n: int) -> void:
	var tour: float = atan2(long.x, long.z)
	var orc := Color(1.0, 0.8, 0.3)
	# un comptoir bas et, derrière, une estrade : le marchand (un Blob d'un mètre) voit ses clients par-dessus
	_boite("bois", p + Vector3(0, 0.36, 0), Vector3(0.95, 0.72, 3.2), col.lerp(Color(1, 1, 1), 0.35), tour)
	_boite("bois", p + Vector3(0, 0.75, 0), Vector3(1.1, 0.06, 3.35), Color(0.96, 0.92, 0.86), tour)
	ile._collision_boite(p + Vector3(0, 0.4, 0), Vector3(1.0, 0.8, 3.25), tour)
	_boite("bois", p - vers_allee * 1.32 + Vector3(0, 0.15, 0), Vector3(1.5, 0.3, 3.3), Color(0.62, 0.45, 0.32), tour)
	ile._collision_boite(p - vers_allee * 1.32 + Vector3(0, 0.15, 0), Vector3(1.5, 0.3, 3.3), tour)
	for s in [-1.0, 1.0]:
		for s2 in [-1.0, 1.0]:
			var q: Vector3 = p + long * 1.65 * s + vers_allee * 0.55 * s2 - vers_allee * 0.4
			_tube("or", q, q + Vector3(0, 2.55, 0), 0.04, 0.04, orc, 5)
	for k in range(7):
		var o: float = (k - 3.0) * 0.5
		_boite("toile", p + long * o + Vector3(0, 2.62, 0) - vers_allee * 0.4, Vector3(1.6, 0.06, 0.5), col if k % 2 == 0 else Color(0.98, 0.97, 0.95), tour)
	var dessus: Vector3 = p + Vector3(0, 0.79, 0)
	match genre:
		"fruits":
			for k2 in range(3):
				var cq: Vector3 = dessus + long * ((k2 - 1) * 1.0) + Vector3(0, 0.12, 0)
				_boite("bois", cq, Vector3(0.7, 0.24, 0.8), Color(0.62, 0.45, 0.32), tour)
				var fc: Color = [Color(1.0, 0.55, 0.15), Color(0.85, 0.12, 0.15), Color(1.0, 0.85, 0.95)][k2]
				for k3 in range(6):
					_boule("pompon", cq + long * ((k3 % 3) - 1) * 0.22 + vers_allee * (floorf(k3 / 3.0) - 0.5) * 0.25 + Vector3(0, 0.2, 0), Vector3.ONE * 0.2, fc, 6)
		"bonbons":
			for k2 in range(4):
				var cj: Vector3 = dessus + long * ((k2 - 1.5) * 0.7)
				_tube("gelee", cj, cj + Vector3(0, 0.45, 0), 0.18, 0.18, Color(0.9, 0.95, 1.0, 0.45), 10)
				_tube("toile", cj + Vector3(0, 0.45, 0), cj + Vector3(0, 0.52, 0), 0.2, 0.2, PASTELS[k2 % PASTELS.size()].darkened(0.2), 10)
				for k3 in range(4):
					_boule("pompon", cj + Vector3((k3 % 2) * 0.1 - 0.05, 0.08 + k3 * 0.08, (floorf(k3 / 2.0) - 0.5) * 0.1), Vector3.ONE * 0.09, PASTELS[(k2 + k3) % PASTELS.size()], 5)
		"gelees":
			var gs: SurfaceTool = ile._outil(_k("gelee"))
			for k2 in range(5):
				var cg: Vector3 = dessus + long * ((k2 - 2.0) * 0.6)
				ile._disque(_k("pierre"), cg + Vector3(0, 0.01, 0), 0.28, Color(0.98, 0.98, 1.0), Color(0.9, 0.9, 0.95), 14)
				var gc: Color = [Color(1.0, 0.35, 0.5, 0.8), Color(0.4, 0.9, 0.6, 0.8), Color(1.0, 0.85, 0.3, 0.8), Color(0.65, 0.5, 1.0, 0.8), Color(1.0, 0.55, 0.3, 0.8)][k2]
				Blob.goutte_maille(0.22, 0.32, gc, 14, 7, gs, cg + Vector3(0, 0.02, 0))
		"souvenirs":
			for k2 in range(4):
				var cb: Vector3 = dessus + long * ((k2 - 1.5) * 0.7)
				_tube("or", cb, cb + Vector3(0, 0.1, 0), 0.1, 0.08, orc, 8)
				_boule("cristal", cb + Vector3(0, 0.28, 0), Vector3.ONE * 0.36, PASTELS[(k2 + 1) % PASTELS.size()].lerp(Color(1, 1, 1), 0.4), 10)
			for k3 in range(5):
				_boite("toile", dessus + long * 1.35 + vers_allee * 0.1 + Vector3(0, 0.25 + k3 * 0.01, 0) + long * (k3 - 2) * 0.04, Vector3(0.05, 0.5, 0.35), PASTELS[k3 % PASTELS.size()], tour + 0.3)
		"bijoux":
			for k2 in range(3):
				var cc: Vector3 = dessus + long * ((k2 - 1) * 0.95) + Vector3(0, 0.05, 0)
				_boite("toile", cc, Vector3(0.6, 0.1, 0.7), Color(0.3, 0.12, 0.35), tour)
				for k3 in range(5):
					_boule("pierre", cc + long * (k3 - 2) * 0.1 + Vector3(0, 0.09, 0), Vector3.ONE * 0.07, Color(0.98, 0.97, 0.95), 6)
				ile._rond(_k("or"), cc + Vector3(0, 0.2, 0) + vers_allee * 0.15, vers_allee, 0.08, orc)
		"epices":
			for k2 in range(3):
				var cs: Vector3 = dessus + long * ((k2 - 1) * 0.95)
				_boule("toile", cs + Vector3(0, 0.2, 0), Vector3(0.6, 0.45, 0.55), Color(0.86, 0.76, 0.58), 8)
				_boule("pompon", cs + Vector3(0, 0.42, 0), Vector3(0.42, 0.12, 0.38), [Color(0.85, 0.35, 0.15), Color(0.95, 0.8, 0.2), Color(0.45, 0.6, 0.3)][k2], 8)
			_boule("cristal", dessus + long * 1.45 + Vector3(0, 0.25, 0), Vector3(0.18, 0.5, 0.18), Color(0.6, 0.9, 1.0), 6)
			_tube("bois", dessus - long * 1.45, dessus - long * 1.45 + Vector3(0, 0.18, 0), 0.04, 0.04, Color(0.9, 0.85, 0.8), 5)
			_boule("pompon", dessus - long * 1.45 + Vector3(0, 0.22, 0), Vector3(0.24, 0.12, 0.24), Color(0.4, 0.3, 0.55), 8)
	# le marchand passe par le bout de l'étal (pas par-dessus le comptoir) pour monter sur son estrade
	var halle_n: String = _proche_halle(p)
	var sg: float = 1.0 if ((ile.points[halle_n] as Vector3) - p).dot(long) >= 0.0 else -1.0
	var bout1: String = _pt("marche_etal_%d_bout" % n, p + long * sg * 2.4)
	var bout2: String = _pt("marche_etal_%d_dos" % n, p + long * sg * 2.4 - vers_allee * 1.3)
	ile._link(halle_n, bout1)
	ile._link(bout1, bout2)
	var sp: Vector3 = p - vers_allee * 1.3 + Vector3(0, 0.3, 0)
	_spot("marche_etal_%d" % n, sp, vers_allee, "comptoir", bout2)


func _proche_halle(p: Vector3) -> String:
	var best: String = "marche_halle_1"
	var bd: float = INF
	for k in range(3):
		var d: float = (ile.points["marche_halle_%d" % k] as Vector3).distance_to(p)
		if d < bd:
			bd = d
			best = "marche_halle_%d" % k
	return best


# =================================================================== le Quartier des Artisans

func etape_artisans() -> void:
	_q = QUARTIERS[2]
	_qi = 2
	_obstacles = []
	var c: Vector3 = centres["artisans"]
	louche = c
	_reseau(15.0, 8)
	var orc := Color(1.0, 0.8, 0.3)
	# la place pavée, la Grande Louche d'or (l'outil des Géliers, depuis toujours)
	ile._disque(_k("pave"), c + Vector3(0, 0.02, 0), 10.0, Color(0.92, 0.86, 0.82), Color(0.84, 0.76, 0.74), 36)
	ile._anneau(_k("pave"), c + Vector3(0, 0.03, 0), 6.2, 6.6, Color(0.98, 0.96, 0.95), 36)
	_boite("pierre", c + Vector3(0, 0.7, 0), Vector3(2.4, 1.4, 2.4), Color(0.94, 0.92, 0.97))
	_boite("or", c + Vector3(0, 1.45, 0), Vector3(2.6, 0.12, 2.6), orc)
	var bol: Vector3 = c + Vector3(0, 2.25, 0)
	_boule("or", bol, Vector3(2.0, 1.1, 2.0), orc, 14)
	ile._disque(_k("gelee"), bol + Vector3(0, 0.42, 0), 0.82, Color(1.0, 0.45, 0.65, 0.8), Color(1.0, 0.6, 0.75, 0.7), 20)
	var d := Vector3(cos(_b0() + 0.6), 0, sin(_b0() + 0.6))
	var prec: Vector3 = bol + d * 0.85 + Vector3(0, 0.35, 0)
	for k in range(1, 9):
		var t: float = float(k) / 8.0
		var p: Vector3 = bol + d * (0.85 + t * 2.6) + Vector3(0, 0.35 + t * 4.6 + sin(t * PI) * 0.4, 0)
		_tube("or", prec, p, 0.16, 0.15, orc, 8)
		prec = p
	_boule("or", prec + Vector3(0, 0.15, 0) - d * 0.2, Vector3(0.5, 0.5, 0.5), orc, 8)
	ile._collision_boite(c + Vector3(0, 1.3, 0), Vector3(2.4, 2.6, 2.4), 0.0)
	ile.objets["louche"] = c + Vector3(0, 2.0, 0)
	_obstacles.append([c, 11.0])
	for k2 in range(3):
		var b2: float = _b0() + 0.9 + k2 * 2.1
		var dirp := Vector3(cos(b2), 0, sin(b2))
		_spot("artisans_place_%d" % (k2 + 1), _qp(b2, 5.0), -dirp, "debout", "artisans_place")
	# les trois ateliers : la Gelière royale (en face du pont), l'Atelier des Bulles, les Capes de Velours
	_atelier("geliere", _b0() + PI, 25.5, 8.0, 11.0, Color(1.0, 0.62, 0.7), Color(0.85, 0.2, 0.35), "fabrique", "gelatine", "à la Gelière royale", "La Gelière royale")
	_atelier("atelier_bulles", _b0() + PI - 1.3, 25.5, 6.6, 9.4, Color(0.7, 0.9, 1.0), Color(0.2, 0.45, 0.85), "atelier", "sucre_orge", "à l'Atelier des Bulles", "L'Atelier des Bulles")
	_atelier("capes", _b0() + PI + 1.3, 25.5, 6.6, 9.4, Color(0.86, 0.72, 1.0), Color(0.45, 0.15, 0.55), "couture", "velours", "aux Capes de Velours", "Les Capes de Velours")
	# six maisons entre les ateliers
	var rel: Array = [0.8, 1.32, 2.5, 3.78, 4.96, 5.48]
	var genres: Array = ["goutte", "tour", "deux_bulles", "goutte", "tour", "deux_bulles"]
	for i in range(MAISONS_ARTISANS.size()):
		_poser_maison(MAISONS_ARTISANS[i], _b0() + float(rel[i]), 37.5, _rng.randf_range(4.8, 5.5), _rng.randf_range(7.2, 8.2), PASTELS[(i + 1) % PASTELS.size()], genres[i])
	for k3 in range(6):
		_reverbere(_qp(_b0() + TAU * (k3 + 0.5) / 6.0, 11.5))
	for k4 in range(2):
		ile._lampe(_qp(_b0() + PI * k4 + 0.8, 11.5, 3.8), Color(1.0, 0.8, 0.5), 16.0)
	_verdure(16, 110, 15.0, 11.0)


## Un atelier où l'on entre (boutiques_v170 : « metier ») : une grande goutte, un auvent rayé, ce qu'on y
## fait devant la porte (les cuves de la Gelière, les bulles de verre, le mannequin et sa cape).
func _atelier(cle: String, b: float, r: float, R: float, H: float, col: Color, col2: Color, metier: String, proprio: String, nom: String, enseigne: String) -> void:
	var p: Vector3 = _qp(b, r)
	var face: Vector3 = centres[str(_q[0])] - p
	face.y = 0.0
	face = face.normalized()
	var x: Vector3 = face.cross(Vector3.UP).normalized()
	var tour: float = atan2(face.x, face.z)
	var orc := Color(1.0, 0.8, 0.3)
	var porte: Vector3 = _maison(p, face, R, H, col, "goutte")
	var haut: Vector3 = p + face * (Blob.rayon_goutte(0.3) * R + 0.6) + Vector3(0, 2.9, 0)
	for k in range(6):
		_boite("toile", haut + x * ((k - 2.5) * 0.6), Vector3(0.6, 0.08, 1.6), col2 if k % 2 == 0 else Color(0.98, 0.97, 0.95), tour)
	var e: Vector3 = haut + Vector3(0, 1.2, 0) + face * 0.2
	match cle:
		"geliere":
			# l'enseigne : une goutte rose ; dehors, trois cuves de cuivre pleines de gelée, leurs tuyaux
			var gs: SurfaceTool = ile._outil(_k("gelee"))
			Blob.goutte_maille(0.5, 0.8, Color(1.0, 0.4, 0.6, 0.85), 16, 8, gs, e - Vector3(0, 0.3, 0))
			for k2 in range(3):
				var cv: Vector3 = p + face.rotated(Vector3.UP, 0.95 + k2 * 0.42) * (R + 2.6)
				_tube("or", cv, cv + Vector3(0, 2.2, 0), 1.25, 1.3, Color(0.78, 0.45, 0.24), 16)
				ile._anneau(_k("or"), cv + Vector3(0, 2.2, 0), 1.1, 1.36, Color(0.9, 0.6, 0.3), 20)
				ile._disque(_k("gelee"), cv + Vector3(0, 2.0, 0), 1.12, [Color(1.0, 0.35, 0.55, 0.85), Color(0.4, 0.95, 0.65, 0.85), Color(1.0, 0.85, 0.3, 0.85)][k2], Color(-1, 0, 0), 20)
				var vers: Vector3 = (p - cv).normalized()
				_tube("or", cv + Vector3(0, 1.8, 0), cv + vers * 2.2 + Vector3(0, 3.4, 0), 0.16, 0.16, Color(0.78, 0.45, 0.24), 6)
				ile._collision_cylindre(cv, 1.3, 2.2)
				_obstacles.append([cv, 2.0])
			_spot("artisans_cour_1", p + face.rotated(Vector3.UP, 1.4) * (R + 5.0), -face.rotated(Vector3.UP, 1.4), "debout", _proche_rond(p + face * (R + 4.0)))
		"atelier_bulles":
			# l'enseigne : trois bulles de verre ; dehors, la cheminée du four et un présentoir de bulles
			for k2 in range(3):
				_boule("cristal", e + x * ((k2 - 1) * 0.6) + Vector3(0, 0.12 * (k2 % 2), 0), Vector3.ONE * (0.45 + 0.1 * (k2 % 2)), PASTELS[k2 + 1].lerp(Color(1, 1, 1), 0.3), 10)
			var fc: Vector3 = p - face * R * 0.4 + x * R * 0.7
			_tube("pierre", fc + Vector3(0, H * 0.4, 0), fc + Vector3(0, H + 3.0, 0), 0.6, 0.5, Color(0.55, 0.32, 0.3), 10)
			_tube("pierre", fc + Vector3(0, H + 3.0, 0), fc + Vector3(0, H + 3.3, 0), 0.7, 0.7, Color(0.4, 0.24, 0.24), 10)
			var pr: Vector3 = p + face.rotated(Vector3.UP, 1.0) * (R + 2.2)
			_boite("bois", pr + Vector3(0, 0.45, 0), Vector3(2.6, 0.9, 0.8), Color(0.55, 0.38, 0.3), atan2(x.x, x.z))
			for k3 in range(5):
				var bq: Vector3 = pr + x.rotated(Vector3.UP, 1.0) * ((k3 - 2) * 0.5) + Vector3(0, 0.9, 0)
				_tube("or", bq, bq + Vector3(0, 0.12, 0), 0.06, 0.05, orc, 6)
				_boule("cristal", bq + Vector3(0, 0.35, 0), Vector3.ONE * (0.34 + 0.06 * (k3 % 2)), PASTELS[k3 % PASTELS.size()].lerp(Color(1, 1, 1), 0.35), 10)
			ile._collision_boite(pr + Vector3(0, 0.5, 0), Vector3(2.6, 1.0, 0.8), atan2(x.x, x.z))
			_obstacles.append([pr, 2.0])
		"capes":
			# l'enseigne : une cape rouge sur son cintre d'or ; dehors, un mannequin en goutte qui porte une cape
			_tube("or", e + x * 0.6, e - x * 0.6, 0.04, 0.04, orc, 5)
			_tube("toile", e, e - Vector3(0, 1.0, 0), 0.08, 0.6, Color(0.75, 0.1, 0.2), 12)
			var mq: Vector3 = p + face.rotated(Vector3.UP, -1.0) * (R + 2.0)
			var ms: SurfaceTool = ile._outil(_k("maison"))
			Blob.goutte_maille(0.55, 1.15, Color(0.98, 0.94, 0.9), 18, 10, ms, mq + Vector3(0, 0.55, 0))
			_tube("pierre", mq, mq + Vector3(0, 0.55, 0), 0.06, 0.06, Color(0.3, 0.26, 0.36), 5)
			_tube("toile", mq + Vector3(0, 1.45, 0), mq + Vector3(0, 0.45, 0), 0.2, 0.7, Color(0.48, 0.12, 0.58), 14)
			_boule("or", mq + Vector3(0, 1.5, 0), Vector3(0.5, 0.12, 0.5), orc, 8)
			for k3 in range(4):
				var rl: Vector3 = p + face.rotated(Vector3.UP, 1.05) * (R + 1.8) + x.rotated(Vector3.UP, 1.05) * ((k3 - 1.5) * 0.45) + Vector3(0, 0.22, 0)
				_tube("toile", rl - face.rotated(Vector3.UP, 1.05) * 0.6, rl + face.rotated(Vector3.UP, 1.05) * 0.6, 0.2, 0.2, PASTELS[(k3 + 2) % PASTELS.size()].darkened(0.15), 10)
			ile._collision_cylindre(mq, 0.6, 1.6)
			_obstacles.append([mq, 1.5])
	var door := Vector3(porte.x, _niv() + 0.05, porte.z)
	ile.portes_v257.append({"door": door, "out": face, "metier": metier, "proprio": proprio, "nom": nom, "enseigne": enseigne})
	var nd: String = ile._pt("boutique_" + cle, door)
	var rond: String = _proche_rond(door)
	ile._link(nd, rond)
	_chemin(Vector3(porte.x, _niv(), porte.z), ile.points[rond], 2.4, Color(0.9, 0.85, 0.9))
	_spot(cle, door + face * 1.2 + x * 1.6, -face, "comptoir", nd)
	_spot(cle + "_2", door + face * 2.6 - x * 1.8, x, "debout", nd)
	_obstacles.append([p, R + 3.0])
