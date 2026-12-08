extends Node3D
## V222 : les décors d'Ysmara, posés autour du joueur par carrés de 128 m (« tuiles ») et retirés quand il
## s'éloigne. Chaque sorte de chose est un seul maillage, répété par la carte graphique (MultiMesh) :
##  - la jungle lumineuse : des arbres-lanternes (tronc tordu, couronne violette), des champignons géants
##    (leurs lamelles luisent la nuit), des bulbes de lumière au ras du sol ;
##  - le désert de cristal : des amas de cristaux roses et bleus, des plantes en spirale, des blocs ;
##  - la banquise : des aiguilles de glace, des rochers sous la neige ;
##  - les récifs du vide : des flèches de cristal, des rochers qui flottent au-dessus du vide ;
##  - le cratère : des menhirs de lumière.
## Les places sont tirées d'un hasard fixe (la même tuile donne toujours les mêmes choses). Une tuile se
## construit en quelques millisecondes ; on n'en construit qu'une ou deux par image.

const Aiguilles = preload("res://scripts/planete_v222/aiguilles_v255.gd")

const TUILE := 128.0
const PORTEE := 700.0               # les tuiles à moins de cette distance existent
const LIBERE := 900.0               # au-delà, on les retire

var sol: Node                        # sol.gd (la hauteur, les régions)
var _tuiles: Dictionary = {}         # Vector2i -> Node3D
var _a_faire: Array = []
var _job: Dictionary = {}            # V226 : la tuile en cours de fabrication (une sorte à la fois)
var _sortes: Dictionary = {}         # nom -> {mesh, region, densite, ...}
var _centre_vu := Vector2i(99999, 99999)
var construites: int = 0
var instances: int = 0
var zones_libres: Array = []         # [centre (Vector2), rayon] : là, pas de décor sauvage (les villes)
## V255 : les aiguilles de glace qu'on peut briser (le Bourlingueur qui fonce dessus) : par tuile, leur place,
## leur taille, leur dessin. Une aiguille brisée le reste pour toute la partie (elle repousse au chargement).
const RAYON_AIGUILLE := 2.6          # le cœur du massif (× sa taille) : là, le 4x4 le touche
const HAUT_AIGUILLE := 11.0          # sa hauteur (× sa taille) : au-dessus, un 4x4 qui saute passe
var aiguilles_v255: Dictionary = {}  # Vector2i (la tuile) -> [{p, ech, i, mmi, xf, tuile, cle, cassee}]
var cassees_v255: Dictionary = {}    # cle -> true
var brisees_v255: int = 0
var dessins_v255: Dictionary = {}    # aiguilles_v255.dessins : la souche, les morceaux, l'éclat, la poudre


func setup(s: Node) -> void:
	sol = s
	_definir()


# =================================================================== les maillages

static func _mat(c: Color, rough: float = 0.8, em: Color = Color(0, 0, 0), em_force: float = 0.0, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.vertex_color_use_as_albedo = true
	m.roughness = rough
	m.metallic = metal
	# (les deux faces : un chapeau se voit de dessus comme de dessous)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if em_force > 0.0:
		m.emission_enabled = true
		m.emission = em
		m.emission_energy_multiplier = em_force
	return m


## V235 : la glace des massifs : lisse, des reflets nets sur les facettes, un liseré clair sur les arêtes,
## une lueur bleue au cœur (les couleurs viennent des sommets).
static func _glace_v235() -> StandardMaterial3D:
	var m: StandardMaterial3D = _mat(Color(1, 1, 1), 0.09, Color(0.25, 0.55, 1.0), 0.3, 0.05)
	m.metallic_specular = 0.9
	m.rim_enabled = true
	m.rim = 0.55
	m.rim_tint = 0.4
	m.clearcoat_enabled = true
	m.clearcoat = 0.5
	m.clearcoat_roughness = 0.1
	return m


## Un cylindre (r0 en bas, r1 en haut), courbé : le haut part de « pli ».
static func _tige(st: SurfaceTool, r0: float, r1: float, h: float, pli: Vector3, n: int, col: Color, base: Vector3 = Vector3.ZERO) -> void:
	var etages: int = 6
	for e in range(etages):
		for i in range(n):
			var q: Array = []
			for k in [[i, e], [i + 1, e], [i, e + 1], [i + 1, e + 1]]:
				var a: float = TAU * float(k[0]) / n
				var f: float = float(k[1]) / etages
				var r: float = lerpf(r0, r1, f)
				q.append(base + Vector3(cos(a) * r, f * h, sin(a) * r) + pli * f * f)
			for idx in [0, 2, 1, 1, 2, 3]:
				st.set_color(col)
				st.add_vertex(q[idx])


## Une boule aplatie ou étirée (sx, sy, sz), à « c ».
static func _boule(st: SurfaceTool, c: Vector3, s: Vector3, n: int, col: Color, bas_coupe: float = -1.0) -> void:
	var anneaux: int = maxi(3, n / 2)
	for j in range(anneaux):
		var v0: float = PI * float(j) / anneaux
		var v1: float = PI * float(j + 1) / anneaux
		if cos(v1) < bas_coupe and cos(v0) < bas_coupe:
			continue
		for i in range(n):
			var u0: float = TAU * float(i) / n
			var u1: float = TAU * float(i + 1) / n
			var q: Array = []
			for uv in [[u0, v0], [u1, v0], [u0, v1], [u1, v1]]:
				var u: float = uv[0]
				var v: float = uv[1]
				q.append(c + Vector3(sin(v) * cos(u) * s.x, cos(v) * s.y, sin(v) * sin(u) * s.z))
			for idx in [0, 1, 2, 1, 3, 2]:
				st.set_color(col)
				st.add_vertex(q[idx])


## Un prisme (un cristal) : n faces, une pointe.
static func _prisme(st: SurfaceTool, base: Vector3, axe: Vector3, r: float, h: float, n: int, col: Color) -> void:
	var b := Basis.looking_at(axe.normalized(), Vector3.RIGHT if absf(axe.normalized().y) > 0.9 else Vector3.UP)
	var haut: float = h * 0.8
	for i in range(n):
		var a0: float = TAU * float(i) / n
		var a1: float = TAU * float(i + 1) / n
		var p0: Vector3 = base + b * Vector3(cos(a0) * r, sin(a0) * r, 0.0)
		var p1: Vector3 = base + b * Vector3(cos(a1) * r, sin(a1) * r, 0.0)
		var q0: Vector3 = p0 + axe.normalized() * haut
		var q1: Vector3 = p1 + axe.normalized() * haut
		var pointe: Vector3 = base + axe.normalized() * h
		for v in [p0, q0, p1, p1, q0, q1, q0, pointe, q1]:
			st.set_color(col)
			st.add_vertex(v)


## V235 : une lame de glace à facettes : un pied, un ventre plus large, une épaule, une pointe décalée ; les
## arêtes sont inégales et chaque étage tourne un peu (la glace ne pousse pas en tube). La couleur monte
## du bleu profond au givre blanc.
static func _eclat_v235(st: SurfaceTool, rng: RandomNumberGenerator, base: Vector3, axe: Vector3, r: float, h: float, n: int) -> void:
	var ax: Vector3 = axe.normalized()
	var b := Basis.looking_at(ax, Vector3.RIGHT if absf(ax.y) > 0.9 else Vector3.UP)
	var etages: Array = [[0.0, 0.9, Color(0.26, 0.5, 0.88)], [0.2, 1.0, Color(0.42, 0.7, 0.97)], [0.6, 0.8, Color(0.68, 0.87, 1.0)], [0.86, 0.5, Color(0.9, 0.97, 1.0)]]
	var anneaux: Array = []
	var tour: float = rng.randf_range(0.0, TAU)
	# (des facettes franches : pas de lissage entre les faces)
	st.set_smooth_group(-1)
	for e in etages:
		var pts: Array = []
		tour += rng.randf_range(-0.22, 0.22)
		for i in range(n):
			var a: float = tour + TAU * float(i) / n
			var rr: float = r * float(e[1]) * rng.randf_range(0.62, 1.25)
			pts.append(base + ax * (h * float(e[0])) + b * Vector3(cos(a) * rr, sin(a) * rr, 0.0))
		anneaux.append(pts)
	var pointe: Vector3 = base + ax * h + b * Vector3(rng.randf_range(-0.45, 0.45) * r, rng.randf_range(-0.45, 0.45) * r, 0.0)
	for e in range(etages.size() - 1):
		var c0: Color = etages[e][2]
		var c1: Color = etages[e + 1][2]
		for i in range(n):
			var p0: Vector3 = anneaux[e][i]
			var p1: Vector3 = anneaux[e][(i + 1) % n]
			var q0: Vector3 = anneaux[e + 1][i]
			var q1: Vector3 = anneaux[e + 1][(i + 1) % n]
			for vc in [[p0, c0], [q0, c1], [p1, c0], [p1, c0], [q0, c1], [q1, c1]]:
				st.set_color(vc[1])
				st.add_vertex(vc[0])
	var ch: Color = etages[etages.size() - 1][2]
	for i in range(n):
		for vc in [[anneaux[3][i], ch], [pointe, Color(1, 1, 1)], [anneaux[3][(i + 1) % n], ch]]:
			st.set_color(vc[1])
			st.add_vertex(vc[0])
	st.set_smooth_group(0)


func _fin(st: SurfaceTool) -> ArrayMesh:
	st.generate_normals()
	return st.commit()


func _definir() -> void:
	var st: SurfaceTool
	# --- la jungle : l'arbre-lanterne
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tige(st, 0.55, 0.28, 9.0, Vector3(1.4, 0, 0.6), 9, Color(0.24, 0.16, 0.22))
	for k in range(5):
		var a: float = TAU * k / 5.0
		_boule(st, Vector3(1.4 + cos(a) * 2.2, 9.5 + sin(a * 2.0) * 0.8, 0.6 + sin(a) * 2.2), Vector3(2.4, 1.6, 2.4), 10, Color(0.38, 0.12, 0.5))
	_boule(st, Vector3(1.4, 10.6, 0.6), Vector3(2.6, 1.8, 2.6), 10, Color(0.46, 0.16, 0.58))
	var arbre: ArrayMesh = _fin(st)
	# les lanternes (des fruits qui luisent sous la couronne)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in range(7):
		var a2: float = TAU * k / 7.0 + 0.4
		_boule(st, Vector3(1.4 + cos(a2) * 2.0, 8.2 + sin(a2 * 3.0) * 0.4, 0.6 + sin(a2) * 2.0), Vector3(0.32, 0.45, 0.32), 6, Color(1, 1, 1))
	var lanternes: ArrayMesh = _fin(st)
	# le champignon géant
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tige(st, 0.7, 0.45, 6.0, Vector3(0.3, 0, -0.2), 10, Color(0.85, 0.8, 0.9))
	_boule(st, Vector3(0.3, 6.2, -0.2), Vector3(3.6, 1.5, 3.6), 14, Color(0.18, 0.55, 0.65), -0.15)
	var champi: ArrayMesh = _fin(st)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_boule(st, Vector3(0.3, 6.0, -0.2), Vector3(3.3, 0.35, 3.3), 14, Color(1, 1, 1))
	var lamelles: ArrayMesh = _fin(st)
	# les bulbes
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tige(st, 0.05, 0.03, 0.7, Vector3(0.1, 0, 0), 5, Color(0.2, 0.5, 0.4))
	_boule(st, Vector3(0.1, 0.8, 0.0), Vector3(0.18, 0.24, 0.18), 6, Color(1, 1, 1))
	var bulbe: ArrayMesh = _fin(st)
	# --- le désert : un amas de cristaux
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2221
	for k in range(7):
		var ax := Vector3(rng.randf_range(-0.6, 0.6), 1.0, rng.randf_range(-0.6, 0.6))
		_prisme(st, Vector3(rng.randf_range(-0.5, 0.5), -0.2, rng.randf_range(-0.5, 0.5)), ax, rng.randf_range(0.18, 0.4), rng.randf_range(1.2, 3.2), 6, Color(1, 1, 1))
	var cristaux: ArrayMesh = _fin(st)
	# une plante en spirale
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in range(9):
		var a3: float = k * 0.7
		_tige(st, 0.12, 0.02, 1.4 + k * 0.12, Vector3(cos(a3) * 0.9, 0, sin(a3) * 0.9), 5, Color(0.65, 0.45, 0.2), Vector3(cos(a3) * 0.1, 0, sin(a3) * 0.1))
	var spirale: ArrayMesh = _fin(st)
	# un bloc de roche
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_boule(st, Vector3(0, 0.6, 0), Vector3(2.2, 1.6, 1.7), 7, Color(1, 1, 1))
	var bloc: ArrayMesh = _fin(st)
	# --- la banquise : l'aiguille de glace
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	rng.seed = 2222
	# V235 : un vrai massif de glace au lieu de quatre prismes : une grande lame au milieu, des lames
	# moyennes qui s'écartent, des éclats au pied, des blocs brisés sous la neige. Chaque lame a un ventre,
	# une épaule et une pointe, des arêtes inégales, du bleu profond au pied jusqu'au givre blanc en haut.
	_eclat_v235(st, rng, Vector3(0, -0.6, 0), Vector3(rng.randf_range(-0.08, 0.08), 1.0, rng.randf_range(-0.08, 0.08)), 1.25, 12.0, 5)
	for k in range(4):
		var a235: float = TAU * (float(k) + rng.randf_range(-0.25, 0.25)) / 4.0
		var d235: float = rng.randf_range(1.0, 1.7)
		_eclat_v235(st, rng, Vector3(cos(a235) * d235, -0.5, sin(a235) * d235), Vector3(cos(a235) * rng.randf_range(0.18, 0.5), 1.0, sin(a235) * rng.randf_range(0.18, 0.5)), rng.randf_range(0.55, 0.95), rng.randf_range(4.5, 8.5), 5)
	for k in range(6):
		var b235: float = TAU * (float(k) + rng.randf_range(-0.3, 0.3)) / 6.0 + 0.5
		var e235: float = rng.randf_range(2.0, 3.1)
		_eclat_v235(st, rng, Vector3(cos(b235) * e235, -0.3, sin(b235) * e235), Vector3(cos(b235) * rng.randf_range(0.4, 0.9), 1.0, sin(b235) * rng.randf_range(0.4, 0.9)), rng.randf_range(0.22, 0.42), rng.randf_range(1.2, 2.8), 4)
	for k in range(4):
		var c235: float = TAU * float(k) / 4.0 + 1.1
		var f235: float = rng.randf_range(2.2, 3.4)
		_boule(st, Vector3(cos(c235) * f235, 0.1, sin(c235) * f235), Vector3(rng.randf_range(0.8, 1.4), rng.randf_range(0.4, 0.7), rng.randf_range(0.7, 1.2)), 6, Color(0.93, 0.97, 1.0), -0.3)
	var aiguille: ArrayMesh = _fin(st)
	# --- les récifs : une flèche de cristal, un rocher flottant
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_prisme(st, Vector3(0, -1.0, 0), Vector3(0.1, 1.0, 0.05), 1.3, 22.0, 6, Color(1, 1, 1))
	_prisme(st, Vector3(1.6, -0.5, 0.4), Vector3(0.4, 1.0, 0.1), 0.6, 9.0, 6, Color(1, 1, 1))
	var fleche: ArrayMesh = _fin(st)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_boule(st, Vector3(0, 0, 0), Vector3(6.0, 2.2, 5.0), 9, Color(1, 1, 1), -2.0)
	_prisme(st, Vector3(0, -1.0, 0), Vector3(0, -1.0, 0), 4.0, 11.0, 7, Color(1, 1, 1))
	var flottant: ArrayMesh = _fin(st)
	# --- le cratère : un menhir de lumière
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_prisme(st, Vector3(0, -0.5, 0), Vector3(0, 1, 0), 0.7, 6.0, 4, Color(1, 1, 1))
	var menhir: ArrayMesh = _fin(st)

	# [maillage, matière, région, par tuile, échelle min-max, pente max, ombre, portée, flotte, couleurs]
	_sortes = {
		"arbre": {"mesh": arbre, "mat": _mat(Color(1, 1, 1), 0.85), "region": "jungle", "n": 26, "ech": [0.8, 1.5], "pente": 0.35, "ombre": true, "portee": 700.0},
		"lanternes": {"mesh": lanternes, "mat": _mat(Color(1.0, 0.75, 0.35), 0.4, Color(1.0, 0.6, 0.25), 2.5), "suit": "arbre", "portee": 450.0},
		"champi": {"mesh": champi, "mat": _mat(Color(1, 1, 1), 0.6), "region": "jungle", "n": 9, "ech": [0.7, 1.8], "pente": 0.3, "ombre": true, "portee": 650.0},
		"lamelles": {"mesh": lamelles, "mat": _mat(Color(0.3, 1.0, 0.9), 0.4, Color(0.2, 1.0, 0.85), 1.2), "suit": "champi", "portee": 400.0, "nuit": true},
		"bulbe": {"mesh": bulbe, "mat": _mat(Color(0.75, 0.4, 1.0), 0.4, Color(0.7, 0.3, 1.0), 1.5), "region": "jungle", "n": 140, "ech": [0.7, 1.6], "pente": 0.45, "ombre": false, "portee": 160.0, "nuit": true},
		"cristaux": {"mesh": cristaux, "mat": _mat(Color(1, 1, 1), 0.08, Color(1.0, 0.4, 0.8), 0.5, 0.1), "region": "desert", "n": 18, "ech": [0.6, 2.4], "pente": 0.5, "ombre": true, "portee": 600.0, "teintes": [Color(1.0, 0.45, 0.75), Color(0.5, 0.75, 1.0), Color(0.95, 0.85, 1.0)]},
		"spirale": {"mesh": spirale, "mat": _mat(Color(1, 1, 1), 0.85), "region": "desert", "n": 34, "ech": [0.7, 1.4], "pente": 0.3, "ombre": false, "portee": 220.0},
		"bloc": {"mesh": bloc, "mat": _mat(Color(0.62, 0.27, 0.16), 0.95), "region": "desert", "n": 14, "ech": [0.5, 2.6], "pente": 0.7, "ombre": true, "portee": 500.0},
		"aiguille": {"mesh": aiguille, "mat": _glace_v235(), "region": "glace", "n": 16, "ech": [0.5, 1.8], "pente": 0.4, "ombre": true, "portee": 650.0, "teintes": [Color(1, 1, 1), Color(0.86, 0.95, 1.0), Color(0.92, 0.9, 1.0), Color(0.82, 1.0, 0.98)]},
		"neige": {"mesh": bloc, "mat": _mat(Color(0.9, 0.94, 1.0), 0.7), "region": "glace", "n": 12, "ech": [0.4, 1.6], "pente": 0.5, "ombre": true, "portee": 400.0},
		"fleche": {"mesh": fleche, "mat": _mat(Color(0.3, 0.85, 1.0), 0.1, Color(0.2, 0.8, 1.0), 0.9, 0.2), "region": "recifs", "n": 7, "ech": [0.5, 1.4], "pente": 0.5, "ombre": true, "portee": 900.0},
		"flottant": {"mesh": flottant, "mat": _mat(Color(0.12, 0.1, 0.15), 0.8), "region": "recifs", "n": 3, "ech": [0.8, 2.4], "pente": 2.0, "ombre": true, "portee": 1200.0, "flotte": true},
		"menhir": {"mesh": menhir, "mat": _mat(Color(0.85, 0.82, 0.95), 0.3, Color(0.4, 0.95, 1.0), 0.6), "region": "centre", "n": 5, "ech": [0.8, 1.5], "pente": 0.3, "ombre": true, "portee": 600.0},
	}
	_ajouts_v226()
	# V255 : la souche et les morceaux d'une aiguille brisée (dessinés une fois, au chargement)
	dessins_v255 = Aiguilles.dessins(get_script())


## V226 : « ça manque de détail ». Dix sortes de plus, à la suite des premières (le hasard des premières ne
## change pas : chaque chose déjà posée reste à sa place).
##  - la jungle : des fougères, des troncs tombés couverts de mousse, des fleurs-clochettes qui luisent ;
##  - le désert : des arches de pierre et de grands squelettes (rares), des buissons secs ;
##  - la banquise : des congères, des bulles gelées (une lueur prise dans la glace) ;
##  - les récifs : des coraux de cristal ;
##  - le cratère : des cercles de pierres dressées (rares).
func _ajouts_v226() -> void:
	# --- la fougère : neuf frondes en arc, larges au milieu
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(9):
		var a: float = TAU * i / 9.0 + 0.35 * sin(i * 1.9)
		var dir := Vector3(cos(a), 0.0, sin(a))
		var cote: Vector3 = dir.cross(Vector3.UP)
		var lon: float = 1.1 + 0.35 * sin(i * 2.7)
		var avant := [Vector3.ZERO, Vector3.ZERO]
		for k in range(6):
			var f: float = float(k) / 5.0
			var c: Vector3 = dir * lon * f + Vector3.UP * (sin(f * 2.4) * 0.75 * lon - f * f * 0.25)
			var l: float = 0.2 * sin(f * PI) + 0.012
			var bords := [c - cote * l, c + cote * l]
			if k > 0:
				var col: Color = Color(0.05, 0.42, 0.4).lerp(Color(0.45, 0.2, 0.75), f)
				for v in [avant[0], avant[1], bords[0], avant[1], bords[1], bords[0]]:
					st.set_color(col)
					st.add_vertex(v)
			avant = bords
	var fougere: ArrayMesh = _fin(st)

	# --- le tronc tombé : couché, moussu, deux moignons de branches
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_boule(st, Vector3(0, 0.3, 0), Vector3(2.6, 0.42, 0.42), 9, Color(0.2, 0.12, 0.25))
	_tige(st, 0.14, 0.05, 0.9, Vector3(0.3, 0, 0.2), 5, Color(0.2, 0.12, 0.25), Vector3(0.9, 0.5, 0.0))
	_tige(st, 0.12, 0.04, 0.7, Vector3(-0.2, 0, -0.3), 5, Color(0.2, 0.12, 0.25), Vector3(-1.2, 0.5, 0.05))
	for mm in [[-1.4, 0.2], [-0.3, -0.15], [0.7, 0.18], [1.7, -0.1]]:
		_boule(st, Vector3(float(mm[0]), 0.66, float(mm[1])), Vector3(0.5, 0.14, 0.34), 6, Color(0.1, 0.5, 0.45))
	var tronc: ArrayMesh = _fin(st)

	# --- la fleur-clochette : une tige qui se courbe ; sa clochette (elle luit) est un dessin à part
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tige(st, 0.035, 0.018, 1.5, Vector3(0.42, -0.1, 0.1), 5, Color(0.12, 0.35, 0.35))
	for fe in [[0.5, 0.9], [0.9, 2.6]]:
		var d2 := Vector3(cos(float(fe[1])), 0.25, sin(float(fe[1])))
		var o2 := Vector3(0.05, float(fe[0]), 0.0)
		for v2 in [o2, o2 + d2 * 0.4 + d2.cross(Vector3.UP) * 0.09, o2 + d2 * 0.4 - d2.cross(Vector3.UP) * 0.09]:
			st.set_color(Color(0.08, 0.4, 0.36))
			st.add_vertex(v2)
	var fleur: ArrayMesh = _fin(st)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_boule(st, Vector3(0.42, 1.3, 0.1), Vector3(0.13, 0.19, 0.13), 7, Color(1, 1, 1), -0.35)
	var clochette: ArrayMesh = _fin(st)

	# --- l'arche de pierre : deux piliers qui se rejoignent, un bloc posé dessus
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tige(st, 1.15, 0.8, 6.2, Vector3(2.9, 0.0, 0.3), 7, Color(0.7, 0.32, 0.18), Vector3(-3.4, 0, 0))
	_tige(st, 1.0, 0.85, 6.0, Vector3(-2.7, 0.0, -0.2), 7, Color(0.62, 0.27, 0.15), Vector3(3.2, 0, 0))
	_boule(st, Vector3(0, 6.3, 0), Vector3(2.3, 0.8, 1.1), 8, Color(0.76, 0.4, 0.24))
	_boule(st, Vector3(-3.9, 0.3, 1.0), Vector3(0.9, 0.5, 0.8), 6, Color(0.6, 0.26, 0.15))
	var arche: ArrayMesh = _fin(st)

	# --- le grand squelette : une échine, sept paires de côtes, à demi ensablé
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var os := Color(0.93, 0.88, 0.8)
	for k2 in range(7):
		var z: float = (k2 - 3) * 1.25
		var gr: float = 1.0 - absf(k2 - 3) * 0.13
		_boule(st, Vector3(0, 0.25, z), Vector3(0.3, 0.26, 0.55), 6, os)
		for cx in [-1.0, 1.0]:
			_tige(st, 0.13, 0.04, 3.1 * gr, Vector3(-cx * 1.25 * gr, 0.0, 0.25), 5, os, Vector3(cx * 1.45 * gr, -0.2, z))
	_boule(st, Vector3(0, 0.55, -5.4), Vector3(0.85, 0.7, 1.2), 8, os)
	_tige(st, 0.12, 0.03, 1.3, Vector3(0.5, 0.0, -0.3), 5, os, Vector3(0.5, 0.9, -5.6))
	_tige(st, 0.12, 0.03, 1.3, Vector3(-0.5, 0.0, -0.3), 5, os, Vector3(-0.5, 0.9, -5.6))
	var squelette: ArrayMesh = _fin(st)

	# --- le buisson sec : onze brindilles
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i3 in range(11):
		var a3: float = TAU * i3 / 11.0 + 0.5 * sin(i3 * 3.1)
		var d3 := Vector3(cos(a3) * 0.75, 0.8 + 0.3 * sin(i3 * 1.3), sin(a3) * 0.75)
		_prisme(st, Vector3(cos(a3) * 0.05, 0.0, sin(a3) * 0.05), d3, 0.022, 0.75 + 0.2 * sin(i3 * 2.1), 3, Color(0.5, 0.3, 0.2))
	var buisson: ArrayMesh = _fin(st)

	# --- la congère : la neige poussée par le vent
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_boule(st, Vector3(0, 0.0, 0), Vector3(3.2, 0.75, 1.5), 10, Color(0.93, 0.96, 1.0), -0.15)
	_boule(st, Vector3(1.6, 0.0, 0.7), Vector3(1.9, 0.5, 1.1), 8, Color(0.86, 0.92, 1.0), -0.15)
	var congere: ArrayMesh = _fin(st)

	# --- la bulle gelée : un dôme de glace, une lueur dedans (un dessin à part)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_boule(st, Vector3(0, 0.0, 0), Vector3(0.9, 0.8, 0.9), 12, Color(1, 1, 1), -0.1)
	var bulle: ArrayMesh = _fin(st)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_boule(st, Vector3(0, 0.3, 0), Vector3(0.22, 0.22, 0.22), 6, Color(1, 1, 1))
	_boule(st, Vector3(0.25, 0.18, 0.1), Vector3(0.1, 0.1, 0.1), 5, Color(1, 1, 1))
	var coeur: ArrayMesh = _fin(st)
	var glace := StandardMaterial3D.new()
	glace.albedo_color = Color(0.7, 0.9, 1.0, 0.32)
	glace.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glace.roughness = 0.05
	glace.metallic = 0.2
	glace.vertex_color_use_as_albedo = true

	# --- le corail de cristal : des branches qui se divisent, un bouton au bout de chacune
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i4 in range(6):
		var a4: float = TAU * i4 / 6.0 + 0.4 * sin(i4 * 2.2)
		var pli := Vector3(cos(a4) * 0.8, 0.0, sin(a4) * 0.8)
		var h4: float = 1.1 + 0.5 * sin(i4 * 1.7)
		_tige(st, 0.09, 0.05, h4, pli, 5, Color(0.85, 0.9, 1.0), Vector3(cos(a4) * 0.12, 0, sin(a4) * 0.12))
		_boule(st, Vector3(cos(a4) * 0.12, h4, sin(a4) * 0.12) + pli, Vector3(0.13, 0.13, 0.13), 5, Color(1, 1, 1))
		_tige(st, 0.05, 0.03, h4 * 0.5, pli * 0.3 + Vector3(-sin(a4), 0, cos(a4)) * 0.4, 4, Color(0.85, 0.9, 1.0), Vector3(cos(a4) * 0.12, h4 * 0.45, sin(a4) * 0.12) + pli * 0.2)
	var corail: ArrayMesh = _fin(st)

	# --- le cercle de pierres dressées, une dalle de lumière au milieu (un dessin à part)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i5 in range(7):
		var a5: float = TAU * i5 / 7.0
		var h5: float = 1.5 + 0.7 * sin(i5 * 2.3)
		_prisme(st, Vector3(cos(a5) * 4.2, -0.2, sin(a5) * 4.2), Vector3(cos(a5) * -0.08, 1.0, sin(a5) * -0.08), 0.42, h5 + 0.2, 5, Color(0.55, 0.5, 0.64))
	var cercle: ArrayMesh = _fin(st)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_boule(st, Vector3(0, 0.02, 0), Vector3(1.5, 0.06, 1.5), 12, Color(1, 1, 1))
	for i6 in range(7):
		var a6: float = TAU * i6 / 7.0
		_boule(st, Vector3(cos(a6) * 4.2, 1.0, sin(a6) * 4.2) * Vector3(0.93, 1, 0.93), Vector3(0.05, 0.3, 0.05), 4, Color(1, 1, 1))
	var dalle: ArrayMesh = _fin(st)

	_sortes["fougere"] = {"mesh": fougere, "mat": _mat(Color(1, 1, 1), 0.7, Color(0.1, 0.8, 0.7), 0.12), "region": "jungle", "n": 70, "ech": [0.6, 1.5], "pente": 0.4, "ombre": false, "portee": 190.0}
	_sortes["tronc"] = {"mesh": tronc, "mat": _mat(Color(1, 1, 1), 0.9), "region": "jungle", "n": 5, "ech": [0.7, 1.6], "pente": 0.25, "ombre": true, "portee": 380.0}
	_sortes["fleur"] = {"mesh": fleur, "mat": _mat(Color(1, 1, 1), 0.7), "region": "jungle", "n": 34, "ech": [0.7, 1.5], "pente": 0.4, "ombre": false, "portee": 230.0}
	_sortes["clochette"] = {"mesh": clochette, "mat": _mat(Color(1.0, 0.5, 0.85), 0.4, Color(1.0, 0.4, 0.8), 1.3), "suit": "fleur", "portee": 230.0, "nuit": true}
	_sortes["arche"] = {"mesh": arche, "mat": _mat(Color(1, 1, 1), 0.95), "region": "desert", "n": 1, "rare": 0.3, "ech": [1.0, 2.2], "pente": 0.22, "ombre": true, "portee": 900.0}
	_sortes["squelette"] = {"mesh": squelette, "mat": _mat(Color(1, 1, 1), 0.75), "region": "desert", "n": 1, "rare": 0.22, "ech": [0.8, 2.0], "pente": 0.18, "ombre": true, "portee": 600.0}
	_sortes["buisson"] = {"mesh": buisson, "mat": _mat(Color(1, 1, 1), 0.9), "region": "desert", "n": 44, "ech": [0.5, 1.4], "pente": 0.35, "ombre": false, "portee": 170.0}
	_sortes["congere"] = {"mesh": congere, "mat": _mat(Color(1, 1, 1), 0.6), "region": "glace", "n": 20, "ech": [0.5, 1.7], "pente": 0.3, "ombre": false, "portee": 420.0}
	_sortes["bulle"] = {"mesh": bulle, "mat": glace, "region": "glace", "n": 7, "ech": [0.6, 1.8], "pente": 0.25, "ombre": false, "portee": 300.0}
	_sortes["coeur_bulle"] = {"mesh": coeur, "mat": _mat(Color(0.5, 0.95, 1.0), 0.3, Color(0.35, 0.9, 1.0), 1.4), "suit": "bulle", "portee": 300.0, "nuit": true}
	_sortes["corail"] = {"mesh": corail, "mat": _mat(Color(1, 1, 1), 0.25, Color(0.3, 0.85, 1.0), 0.7, 0.1), "region": "recifs", "n": 26, "ech": [0.6, 2.0], "pente": 0.5, "ombre": false, "portee": 330.0, "nuit": true, "teintes": [Color(0.3, 0.9, 1.0), Color(1.0, 0.45, 0.8), Color(1.0, 0.7, 0.35), Color(0.65, 0.5, 1.0)]}
	_sortes["cercle"] = {"mesh": cercle, "mat": _mat(Color(1, 1, 1), 0.8), "region": "centre", "n": 1, "rare": 0.3, "ech": [0.9, 1.4], "pente": 0.15, "ombre": true, "portee": 600.0}
	_sortes["dalle"] = {"mesh": dalle, "mat": _mat(Color(0.5, 0.95, 1.0), 0.3, Color(0.4, 0.9, 1.0), 1.0), "suit": "cercle", "portee": 450.0, "nuit": true}


# =================================================================== les tuiles

## À chaque image : les tuiles qui manquent se construisent (une ou deux), les lointaines s'en vont.
func suivre(joueur: Vector3, budget_ms: float = 2.0) -> void:
	var ci := Vector2i(floori(joueur.x / TUILE), floori(joueur.z / TUILE))
	if ci != _centre_vu:
		_centre_vu = ci
		var r: int = ceili(PORTEE / TUILE)
		_a_faire.clear()
		for dz in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var k := Vector2i(ci.x + dx, ci.y + dz)
				var c := Vector2((k.x + 0.5) * TUILE, (k.y + 0.5) * TUILE)
				if c.distance_to(Vector2(joueur.x, joueur.z)) < PORTEE and not _tuiles.has(k):
					_a_faire.append(k)
		# les plus proches d'abord
		var j2 := Vector2(joueur.x, joueur.z)
		_a_faire.sort_custom(func(a, b): return Vector2((a.x + 0.5) * TUILE, (a.y + 0.5) * TUILE).distance_squared_to(j2) < Vector2((b.x + 0.5) * TUILE, (b.y + 0.5) * TUILE).distance_squared_to(j2))
		for k2 in _tuiles.keys():
			var c2 := Vector2((k2.x + 0.5) * TUILE, (k2.y + 0.5) * TUILE)
			if c2.distance_to(j2) > LIBERE:
				(_tuiles[k2] as Node).queue_free()
				_tuiles.erase(k2)
				aiguilles_v255.erase(k2)
	var t0: int = Time.get_ticks_usec()
	while (not _a_faire.is_empty() or not _job.is_empty()) and Time.get_ticks_usec() - t0 < int(budget_ms * 1000.0):
		if _job.is_empty():
			var k3: Vector2i = _a_faire.pop_front()
			if _tuiles.has(k3):
				continue
			_job = _tuile_debut(k3)
			_tuiles[k3] = _job["noeud"]
		if _tuile_sorte(_job):
			_job = {}


## Tout ce qui reste à construire autour de « joueur » (au chargement d'une partie, à l'arrivée).
func tout_construire(joueur: Vector3) -> void:
	_centre_vu = Vector2i(99999, 99999)
	suivre(joueur, 0.0)
	if not _job.is_empty():
		while not _tuile_sorte(_job):
			pass
		_job = {}
	while not _a_faire.is_empty():
		var k: Vector2i = _a_faire.pop_front()
		if not _tuiles.has(k):
			_tuiles[k] = _tuile(k)


func en_attente() -> int:
	return _a_faire.size() + (0 if _job.is_empty() else 1)


## V226 : une tuile se fabrique sorte par sorte (25 sortes depuis la V226), et suivre() peut s'arrêter entre
## deux sortes : plus d'image longue quand une tuile arrive. Le hasard est tiré dans le même ordre qu'avant
## (chaque chose reste à sa place).
func _tuile_debut(k: Vector2i) -> Dictionary:
	var n := Node3D.new()
	n.name = "Tuile_%d_%d" % [k.x, k.y]
	add_child(n)
	construites += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(k.x * 7919 + 13, k.y * 104729 + 7))
	var noms: Array = []
	for nom in _sortes:
		if not (_sortes[nom] as Dictionary).has("suit"):
			noms.append(nom)
	return {"k": k, "noeud": n, "rng": rng, "noms": noms, "i": 0}


## La sorte suivante de cette tuile. Vrai quand la tuile est finie.
func _tuile_sorte(job: Dictionary) -> bool:
	var noms: Array = job["noms"]
	if int(job["i"]) >= noms.size() or not is_instance_valid(job["noeud"]):
		return true
	var nom: String = noms[int(job["i"])]
	job["i"] = int(job["i"]) + 1
	var k: Vector2i = job["k"]
	var n: Node3D = job["noeud"]
	var rng: RandomNumberGenerator = job["rng"]
	var so: Dictionary = _sortes[nom]
	var fini: bool = int(job["i"]) >= noms.size()
	var xf: Array = []
	var cols: Array = []
	var n_essais: int = int(so["n"])
	for i in range(n_essais):
		var x: float = (k.x + rng.randf()) * TUILE
		var z: float = (k.y + rng.randf()) * TUILE
		var tire: float = rng.randf()
		var ech: float = rng.randf_range(float(so["ech"][0]), float(so["ech"][1]))
		var rot: float = rng.randf() * TAU
		var teinte_i: int = rng.randi()
		# (V226 : les choses rares — une arche, un squelette — ne sont pas dans chaque tuile)
		if so.has("rare") and rng.randf() > float(so["rare"]):
			continue
		var r: Dictionary = sol.region(x, z)
		if tire > float(r.get(str(so["region"]), 0.0)) * 1.3 - 0.15:
			continue
		var y: float = sol.hauteur(x, z)
		if sol.dans_le_vide(x, z) and not so.has("flotte"):
			continue
		if not so.has("flotte"):
			# (ni dans l'eau, ni sur une pente trop raide)
			if y < sol.centre.y + 0.2:
				continue
			var hx: float = sol.hauteur(x + 2.0, z) - sol.hauteur(x - 2.0, z)
			var hz: float = sol.hauteur(x, z + 2.0) - sol.hauteur(x, z - 2.0)
			if Vector2(hx, hz).length() / 4.0 > float(so["pente"]) * 2.0:
				continue
			# (pas sur l'aire d'atterrissage, ni dans une ville)
			if Vector2(x - sol.centre.x, z - sol.centre.z).length() < 70.0:
				continue
			var pris: bool = false
			for zl in zones_libres:
				if (zl[0] as Vector2).distance_to(Vector2(x, z)) < float(zl[1]):
					pris = true
					break
			if pris:
				continue
		else:
			# un rocher flotte au-dessus du vide (ou près du bord)
			if not sol.dans_le_vide(x, z):
				continue
			y = sol.centre.y + rng.randf_range(10.0, 70.0)
		var b := Basis(Vector3.UP, rot).scaled(Vector3.ONE * ech)
		xf.append(Transform3D(b, Vector3(x, y - 0.1, z)))
		if so.has("teintes"):
			var tt: Array = so["teintes"]
			cols.append(tt[teinte_i % tt.size()])
		else:
			cols.append(Color(1, 1, 1).darkened(float(teinte_i % 7) * 0.035))
	if xf.is_empty():
		return fini
	var mmi_v255: MultiMeshInstance3D = _multimesh(n, nom, so, xf, cols)
	if nom == "aiguille":
		_noter_aiguilles_v255(k, n, mmi_v255, xf)
	for nom2 in _sortes:
		if str((_sortes[nom2] as Dictionary).get("suit", "")) == nom:
			_multimesh(n, nom2, _sortes[nom2], xf, cols)
	return fini


func _tuile(k: Vector2i) -> Node3D:
	var job: Dictionary = _tuile_debut(k)
	while not _tuile_sorte(job):
		pass
	return job["noeud"]


func _multimesh(parent: Node3D, nom: String, so: Dictionary, xf: Array, cols: Array) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = so["mesh"]
	mm.instance_count = xf.size()
	# V226 : tous les exemplaires d'un coup (un seul envoi à la carte graphique, au lieu de deux par
	# exemplaire : c'était le plus gros de l'à-coup quand une tuile arrivait)
	var buf := PackedFloat32Array()
	buf.resize(xf.size() * 16)
	var blanc: bool = so.has("suit")
	var o: int = 0
	for i in range(xf.size()):
		var t: Transform3D = xf[i]
		var b: Basis = t.basis
		buf[o] = b.x.x
		buf[o + 1] = b.y.x
		buf[o + 2] = b.z.x
		buf[o + 3] = t.origin.x
		buf[o + 4] = b.x.y
		buf[o + 5] = b.y.y
		buf[o + 6] = b.z.y
		buf[o + 7] = t.origin.y
		buf[o + 8] = b.x.z
		buf[o + 9] = b.y.z
		buf[o + 10] = b.z.z
		buf[o + 11] = t.origin.z
		var c: Color = Color(1, 1, 1) if blanc else (cols[i] as Color)
		buf[o + 12] = c.r
		buf[o + 13] = c.g
		buf[o + 14] = c.b
		buf[o + 15] = c.a
		o += 16
	mm.buffer = buf
	var mmi := MultiMeshInstance3D.new()
	mmi.name = nom
	mmi.multimesh = mm
	mmi.material_override = so["mat"]
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if bool(so.get("ombre", false)) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = float(so.get("portee", 500.0))
	mmi.visibility_range_end_margin = 40.0
	mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	parent.add_child(mmi)
	instances += xf.size()
	return mmi


## La nuit, ce qui luit luit plus fort.
func regler_nuit(n: float) -> void:
	for nom in _sortes:
		var so: Dictionary = _sortes[nom]
		if bool(so.get("nuit", false)):
			var m: StandardMaterial3D = so["mat"]
			if not so.has("em0"):
				so["em0"] = m.emission_energy_multiplier
			m.emission_energy_multiplier = float(so["em0"]) * lerpf(0.35, 2.2, n)


## Tout retirer (on quitte Ysmara).
func vider() -> void:
	for k in _tuiles:
		(_tuiles[k] as Node).queue_free()
	_tuiles.clear()
	aiguilles_v255.clear()
	_a_faire.clear()
	_centre_vu = Vector2i(99999, 99999)


# =================================================================== V255 : les aiguilles qu'on brise

func _noter_aiguilles_v255(k: Vector2i, tuile: Node3D, mmi: MultiMeshInstance3D, xf: Array) -> void:
	var l: Array = []
	for i in range(xf.size()):
		var t: Transform3D = xf[i]
		var a: Dictionary = {"p": t.origin, "ech": t.basis.x.length(), "i": i, "mmi": mmi, "xf": t, "tuile": tuile, "cle": "%d_%d_%d" % [k.x, k.y, i], "cassee": false}
		l.append(a)
		if cassees_v255.has(str(a["cle"])):
			_casser_v255(a)
	aiguilles_v255[k] = l


## L'aiguille de glace (pas encore brisée) dont le cœur touche un disque de rayon « r » autour de « p » (le
## 4x4) : la plus proche, ou {}. Au-dessus de sa pointe (en plein saut), rien.
func aiguille_touchee(p: Vector3, r: float) -> Dictionary:
	var ci := Vector2i(floori(p.x / TUILE), floori(p.z / TUILE))
	var mieux: Dictionary = {}
	var md: float = INF
	# (une aiguille touche au plus à 2,6 × 1,8 m de son cœur : les tuiles voisines seulement près du bord)
	var marge: float = RAYON_AIGUILLE * 1.8 + r + 0.5
	var fx: float = p.x - ci.x * TUILE
	var fz: float = p.z - ci.y * TUILE
	for dz in range(-1 if fz < marge else 0, 2 if fz > TUILE - marge else 1):
		for dx in range(-1 if fx < marge else 0, 2 if fx > TUILE - marge else 1):
			var l: Variant = aiguilles_v255.get(Vector2i(ci.x + dx, ci.y + dz))
			if l == null:
				continue
			for a in l:
				if bool(a["cassee"]):
					continue
				var ap: Vector3 = a["p"]
				var e: float = float(a["ech"])
				if p.y > ap.y + HAUT_AIGUILLE * e:
					continue
				var d: float = Vector2(ap.x - p.x, ap.z - p.z).length() - RAYON_AIGUILLE * e
				if d < r and d < md:
					md = d
					mieux = a
	return mieux


## Brise l'aiguille « a » : son dessin s'efface, une souche reste, les morceaux volent dans le sens « dir », à
## la vitesse du 4x4. Rend le nœud des morceaux (ou null).
func briser_aiguille(a: Dictionary, dir: Vector3, vitesse: float, m: Node = null, rv: Node3D = null) -> Node3D:
	if bool(a.get("cassee", true)):
		return null
	cassees_v255[str(a["cle"])] = true
	brisees_v255 += 1
	_casser_v255(a)
	var tuile: Node3D = a["tuile"]
	if not is_instance_valid(tuile) or dessins_v255.is_empty():
		return null
	var deb: Node3D = Aiguilles.new()
	deb.name = "Eclats_" + str(a["cle"])
	tuile.add_child(deb)
	deb.lancer(dessins_v255, a["xf"], dir, vitesse, (_sortes["aiguille"] as Dictionary)["mat"], sol, m, rv)
	return deb


## Son dessin s'efface (rétréci sous la neige), la souche apparaît.
func _casser_v255(a: Dictionary) -> void:
	a["cassee"] = true
	var t: Transform3D = a["xf"]
	var mmi: MultiMeshInstance3D = a["mmi"]
	# (rétréci à un millième, deux mètres sous la neige ; gardé aussi ici : sans écran, la carte graphique
	# factice des essais ne retient pas les places d'un MultiMesh)
	a["cache"] = Transform3D(Basis.from_scale(Vector3.ONE * 0.001), t.origin - Vector3(0, 2, 0))
	if is_instance_valid(mmi):
		mmi.multimesh.set_instance_transform(int(a["i"]), a["cache"])
	var tuile: Node3D = a["tuile"]
	if is_instance_valid(tuile) and not dessins_v255.is_empty():
		var s := MeshInstance3D.new()
		s.name = "Souche_" + str(a["cle"])
		s.mesh = dessins_v255["souche"]
		s.material_override = (_sortes["aiguille"] as Dictionary)["mat"]
		s.visibility_range_end = 650.0
		tuile.add_child(s)
		s.transform = t
