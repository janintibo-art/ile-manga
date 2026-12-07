extends RefCounted
## V252 : le quartier de la Glacière, à l'ouest de Pogo-les-Glaces (la ville des Givrés, le peuple du héros).
## La ville a grandi hors de son rempart : on passe la Porte des Tailleurs (une arche de glace dans le
## rempart, à l'ouest) et l'on suit la Rue des Tailleurs, bordée de maisons de briques de glace (on entre
## partout : chez les nouveaux habitants, dans quatre boutiques, dans trois réserves). Au milieu, côté sud,
## la Patinoire du Dégel ; au bout, la Place de la Glacière, les sculptures de Névé, la cour de la Taillerie
## (des blocs de glace qu'on taille dans la mer, qu'on pousse, qu'on empile) et la Glacière : la vieille
## cave des ancêtres, où l'on gardait la glace d'été. Sa grille est prise dans la glace ; derrière, dans le
## noir, quelque chose glousse (les Grelottins : planete_v222/grelottin.gd).
## Construit par pogo.gd, en cinq morceaux (etape 0 à 4 : une image chacun), avec les maillages de la
## ville (une matière, un maillage). Repère : celui de la ville (x vers l'est, z vers le sud, en mètres,
## depuis le pied du Petit Soleil) ; tout est à l'ouest, de x = -96 à x = -246.

const Decor = preload("res://scripts/planete_v222/decor.gd")

const MUR_N := -42.0            # le mur du quartier, au nord (z)
const MUR_S := 42.0             # au sud
const MUR_O := -246.0           # à l'ouest (x)
const FACADE := 6.0             # les façades, de part et d'autre de la rue (z = ±6)
const RUE_X := [-106.0, -112.0, -122.5, -133.0, -143.5, -154.0, -164.5, -175.0, -185.5, -196.0, -206.0]
const PLACE := Vector2(-221.0, 0.0)
const GLACIERE := Vector2(-236.0, 0.0)          # le seuil de la Glacière (le haut de son perron)
const PATINOIRE := Vector2(-154.0, 22.0)
const PATIN_A := 12.0                            # la piste : une ellipse (demi-axes)
const PATIN_B := 8.5
const COUR := Vector2(-210.0, 19.0)              # la cour de la Taillerie
## Le chemin de la vieille ville à la Porte des Tailleurs : il passe entre les igloos, loin du décor.
const CHEMIN_VILLE := [Vector2(-39.0, -4.5), Vector2(-48.0, -9.0), Vector2(-59.0, -9.0), Vector2(-70.0, -6.0), Vector2(-81.0, -3.5), Vector2(-92.0, -1.0)]

## Les maisons de la rue. rang 1 : au nord (la façade regarde le sud) ; -1 : au sud.
const BATIS := [
	{"x": -112.0, "rang": 1, "sorte": "boutique", "id": "four", "metier": "boulangerie", "proprio": "fondue", "nom": "au Four du Dégel", "enseigne": "Le Four du Dégel", "crete": [0.95, 0.55, 0.15], "dessin": "pain", "h": 3.6},
	{"x": -122.5, "rang": 1, "sorte": "maison", "id": "glagla", "crete": [0.3, 0.75, 1.0], "h": 3.3},
	{"x": -133.0, "rang": 1, "sorte": "maison", "id": "fondue", "crete": [0.95, 0.55, 0.15], "h": 3.4},
	{"x": -143.5, "rang": 1, "sorte": "boutique", "id": "chansons", "metier": "libraire", "proprio": "crecelle", "nom": "à la Boîte à Chansons", "enseigne": "La Boîte à Chansons", "crete": [0.85, 0.2, 0.6], "dessin": "note", "h": 3.5},
	{"x": -154.0, "rang": 1, "sorte": "maison", "id": "crecelle", "crete": [0.85, 0.2, 0.6], "h": 5.4},
	{"x": -164.5, "rang": 1, "sorte": "remise", "entrer": "E : entrer dans le grenier à luges", "crete": [0.62, 0.8, 0.95], "h": 3.2},
	{"x": -175.0, "rang": 1, "sorte": "maison", "id": "sorbet", "crete": [1.0, 0.45, 0.55], "h": 3.3},
	{"x": -185.5, "rang": 1, "sorte": "boutique", "id": "salon", "metier": "barbier", "proprio": "givrette", "nom": "au Salon des Crêtes", "enseigne": "Le Salon des Crêtes", "crete": [0.65, 0.3, 0.95], "dessin": "crete", "h": 3.5},
	{"x": -196.0, "rang": 1, "sorte": "maison", "id": "givrette", "crete": [0.65, 0.3, 0.95], "h": 5.2},
	{"x": -112.0, "rang": -1, "sorte": "maison", "id": "neve", "crete": [0.85, 0.95, 1.0], "h": 3.4},
	{"x": -122.5, "rang": -1, "sorte": "remise", "entrer": "E : entrer dans la réserve de bois", "crete": [0.62, 0.8, 0.95], "h": 3.2},
	{"x": -133.0, "rang": -1, "sorte": "maison", "id": "banquise", "crete": [0.2, 0.6, 0.35], "h": 3.6},
	{"x": -175.0, "rang": -1, "sorte": "maison", "id": "grelon", "crete": [0.92, 0.93, 0.96], "h": 5.6},
	{"x": -185.5, "rang": -1, "sorte": "remise", "entrer": "E : entrer dans la réserve de poisson séché", "crete": [0.62, 0.8, 0.95], "h": 3.2},
	{"x": -196.0, "rang": -1, "sorte": "boutique", "id": "taillerie", "metier": "atelier", "proprio": "banquise", "nom": "à la Taillerie de Glace", "enseigne": "La Taillerie de Glace", "crete": [0.2, 0.6, 0.35], "dessin": "bloc", "h": 3.8},
]

## Au sud-ouest, la banquise se relève en colline (jusqu'à 20 m) : le mur coupe le coin, de (-202, 42) à
## (-234, 26), et rien n'est bâti au-delà.
const COIN_SO := [Vector2(-202.0, 42.0), Vector2(-234.0, 26.0)]


## Le bord sud du quartier à l'abscisse x (repère de la ville).
static func bord_sud(x: float) -> float:
	var a: Vector2 = COIN_SO[0]
	var b: Vector2 = COIN_SO[1]
	if x >= a.x:
		return MUR_S
	if x <= b.x:
		return b.y
	return lerpf(a.y, b.y, (a.x - x) / (a.x - b.x))


const BOIS := Color(0.36, 0.23, 0.13)
const FER := Color(0.3, 0.31, 0.34)
const NUIT := Color(0.02, 0.025, 0.04)


static func etape(V, k: int) -> void:
	match k:
		0:
			_sol(V)
			_murs(V)
			_porte(V)
			_rue(V)
			_chemin_ville(V)
		1, 2, 3:
			# (cinq maisons par image : une image de construction reste courte)
			for i in range((k - 1) * 5, mini(k * 5, BATIS.size())):
				_bati(V, BATIS[i], i)
		_:
			_patinoire(V)
			_place(V)
			_glaciere(V)
			_cour(V)
			_sculptures(V)
			_arriere(V)
			_concert(V)


# =================================================================== les outils

static func _L(V, x: float, z: float, dy: float = 0.0) -> Vector3:
	return V.W(x, z, dy)


## Une boîte tournée comme on veut (xf : son centre et ses axes).
static func _bloc(V, cle: String, xf: Transform3D, t: Vector3, col: Color) -> void:
	var st: SurfaceTool = V._outil(cle)
	var h: Vector3 = t * 0.5
	var faces: Array = [[Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)], [Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)],
		[Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(1, 0, 0)], [Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)],
		[Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)], [Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)]]
	for f in faces:
		var n: Vector3 = f[0]
		var u: Vector3 = f[1]
		var v: Vector3 = f[2]
		var o: Vector3 = n * h
		var q: Array = [o - u * h - v * h, o + u * h - v * h, o + u * h + v * h, o - u * h + v * h]
		for i in [0, 2, 1, 0, 3, 2]:
			st.set_color(col)
			st.add_vertex(xf * (q[i] as Vector3))


## Un triangle vu des deux côtés (les pignons).
static func _tri(V, cle: String, a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	var st: SurfaceTool = V._outil(cle)
	for p in [a, b, c, a, c, b]:
		st.set_color(col)
		st.add_vertex(p)


## Une dalle posée sur le sol (le dessus seulement), de (x0, z0) à (x1, z1) dans le repère de la ville.
static func _dalle(V, cle: String, x0: float, z0: float, x1: float, z1: float, dy: float, col: Color) -> void:
	var st: SurfaceTool = V._outil(cle)
	var a: Vector3 = _L(V, x0, z0, dy)
	var b: Vector3 = _L(V, x1, z0, dy)
	var c: Vector3 = _L(V, x1, z1, dy)
	var d: Vector3 = _L(V, x0, z1, dy)
	for p in [a, b, c, a, c, d]:
		st.set_color(col)
		st.add_vertex(p)


## Un pic (un cône à n côtés) : sa base en anneau autour de « base », sa pointe à h au-dessus (h < 0 : un
## glaçon qui pend), décalée de « pli ». Quinze sommets pour cinq côtés (Decor._tige en a cent quatre-vingts).
static func _pic(V, cle: String, base: Vector3, r: float, h: float, pli: Vector3, n: int, col: Color) -> void:
	var st: SurfaceTool = V._outil(cle)
	var sommet: Vector3 = base + Vector3(0, h, 0) + pli
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		var p0: Vector3 = base + Vector3(cos(a0) * r, 0, sin(a0) * r)
		var p1: Vector3 = base + Vector3(cos(a1) * r, 0, sin(a1) * r)
		for v in ([p0, p1, sommet] if h > 0.0 else [p1, p0, sommet]):
			st.set_color(col)
			st.add_vertex(v)


static func _col_xf(V, xf: Transform3D, t: Vector3) -> void:
	var b := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = t
	cs.shape = bx
	b.add_child(cs)
	V.add_child(b)
	b.transform = xf


## Un réverbère de glace : un pied, une crosse, une lanterne ; une lampe (la nuit) si « lampe ».
static func _reverbere(V, p: Vector3, vers: Vector3, lampe: bool) -> void:
	Decor._tige(V._outil("glace"), 0.16, 0.1, 3.6, Vector3.ZERO, 6, Color(0.72, 0.88, 1.0), p + Vector3(0, -0.1, 0))
	var bout: Vector3 = p + Vector3(0, 3.5, 0) + vers * 0.7
	Decor._tige(V._outil("sombre"), 0.04, 0.04, 0.8, vers * 0.7 - Vector3(0, 0.8, 0), 4, FER, p + Vector3(0, 3.4, 0))
	V._boite("sombre", bout - Vector3(0, 0.05, 0), Vector3(0.36, 0.08, 0.36), FER)
	Decor._boule(V._outil("lueur"), bout - Vector3(0, 0.32, 0), Vector3(0.2, 0.26, 0.2), 8, Color(1.0, 0.86, 0.55))
	if lampe:
		V._lampe(bout - Vector3(0, 0.5, 0), Color(1.0, 0.82, 0.55), 13.0, 1.5)


## Des bougies de glace qui pendent (sous un avant-toit), de « a » à « b ».
static func _glacons(V, a: Vector3, b: Vector3, n: int, rng: RandomNumberGenerator) -> void:
	for i in range(n):
		var q: Vector3 = a.lerp(b, (i + 0.5) / n)
		var l: float = rng.randf_range(0.18, 0.62)
		_pic(V, "glace", q, 0.07, -l, Vector3.ZERO, 4, Color(0.8, 0.93, 1.0))


# =================================================================== le sol, les murs, la porte, la rue

static func _sol(V) -> void:
	# la glace bleue de la ville, comme au-dedans du rempart (en carreaux de 4 m : elle suit la mer gelée)
	var x: float = -96.0
	while x > MUR_O - 1.0:
		var z: float = MUR_N
		while z < MUR_S:
			var dx: float = -minf(4.0, x - (MUR_O - 1.0))
			# (pas sous le rempart de la vieille ville : il commence à 99 m du Petit Soleil)
			var x1: float = x + dx
			var dedans: bool = z + 4.0 <= bord_sud(x1) + 0.3 and z + 4.0 <= bord_sud(x) + 0.3
			if dedans and (Vector2(x, z + 2.0).length() > 97.5 or Vector2(x1, z + 2.0).length() > 97.5):
				_dalle(V, "glace", x1, z, x, z + 4.0, 0.05, Color(0.5, 0.7, 0.88))
			z += 4.0
		x -= 4.0
	# la rue : des dalles de glace claire (deux mètres), de la porte à la place
	var rx: float = -100.5
	var k: int = 0
	while rx > PLACE.x + 9.0:
		for zz in [-4.0, -2.0, 0.0, 2.0]:
			_dalle(V, "glace", rx - 1.94, zz + 0.03, rx - 0.03, zz + 1.97, 0.09, Color(0.74, 0.88, 0.98).darkened(0.05 * float((k + int(zz)) % 3)))
		rx -= 2.0
		k += 1
	# des bordures de neige tassée, le long des façades
	for s in [-1.0, 1.0]:
		var bx: float = -101.0
		while bx > PLACE.x + 9.0:
			_dalle(V, "neige", bx - 2.0, s * 4.5 - 0.42, bx, s * 4.5 + 0.42, 0.08, Color(0.86, 0.9, 0.97))
			bx -= 2.0


## Le mur du quartier : des blocs de neige et des pics de glace, comme le rempart (et de vrais murs).
static func _murs(V) -> void:
	var x0: float = -sqrt(99.0 * 99.0 - MUR_N * MUR_N) + 1.2
	var a0: Vector2 = COIN_SO[0]
	var b0: Vector2 = COIN_SO[1]
	var cotes: Array = [[Vector2(x0, MUR_N), Vector2(MUR_O, MUR_N)], [Vector2(MUR_O, MUR_N), Vector2(MUR_O, b0.y)], [Vector2(MUR_O, b0.y), b0],
		[b0, a0], [a0, Vector2(x0, MUR_S)]]
	var k: int = 0
	for c in cotes:
		var a: Vector2 = c[0]
		var b: Vector2 = c[1]
		var l: float = a.distance_to(b)
		var n: int = int(ceil(l / 6.5))
		var dir: Vector2 = (b - a) / l
		var tour: float = atan2(dir.x, dir.y)
		for i in range(n):
			var m: Vector2 = a.lerp(b, (i + 0.5) / n)
			var h: float = 1.5 + absf(sin(k * 1.7)) * 0.7
			var p: Vector3 = _L(V, m.x, m.y)
			V._boite("neige", p + Vector3(0, h * 0.5 - 0.2, 0), Vector3(1.6, h, l / n + 0.15), Color(0.88, 0.92, 0.98).darkened(float(k % 3) * 0.04), tour)
			if k % 3 == 0:
				var dehors: Vector3 = Vector3(-dir.y, 0, dir.x) * 0.8
				_pic(V, "glace", p + Vector3(0, h - 0.4, 0), 0.6, 3.4 + absf(sin(k * 2.3)) * 2.4, dehors, 5, Color(0.72, 0.9, 1.0))
			if k % 8 == 4:
				Decor._tige(V._outil("sombre"), 0.05, 0.04, 3.2, Vector3.ZERO, 4, Color(0.12, 0.12, 0.14), p + Vector3(0, h - 0.3, 0))
				V._boite("couleur", p + Vector3(dir.x * 0.55, h + 2.5, dir.y * 0.55), Vector3(0.05, 0.7, 1.1), V.CRETES[(k / 8) % V.CRETES.size()], tour)
			k += 1
		var mid: Vector2 = (a + b) * 0.5
		var pm: Vector3 = _L(V, mid.x, mid.y)
		_col_xf(V, Transform3D(Basis(Vector3.UP, tour), pm + Vector3(0, 1.1, 0)), Vector3(1.6, 2.6, l))


## La Porte des Tailleurs : deux piliers de blocs de glace dans le rempart, un linteau, des glaçons de
## toutes les couleurs, un petit soleil.
static func _porte(V) -> void:
	var px: float = -99.2
	var rng := RandomNumberGenerator.new()
	rng.seed = 2521
	for s in [-1.0, 1.0]:
		for j in range(6):
			var p: Vector3 = _L(V, px, s * 8.8) + Vector3(0, 0.45 + j * 0.9, 0)
			V._boite("glace", p, Vector3(1.5 - 0.08 * (j % 2), 0.86, 1.5 - 0.08 * ((j + 1) % 2)), Color(0.64, 0.82, 0.96).lightened(rng.randf_range(0.0, 0.12)))
		V._collision_cylindre(_L(V, px, s * 8.8), 0.85, 5.4)
	var haut: Vector3 = _L(V, px, 0.0) + Vector3(0, 5.85, 0)
	V._boite("glace", haut, Vector3(1.6, 0.9, 19.2), Color(0.7, 0.86, 0.98))
	for i in range(13):
		var z: float = -8.4 + i * 1.4
		var h: float = 0.6 + 0.9 * sin(PI * (i + 0.5) / 13.0)
		_pic(V, "couleur", _L(V, px, z) + Vector3(0, 6.25, 0), 0.24, h, Vector3.ZERO, 5, V.CRETES[i % V.CRETES.size()])
	Decor._boule(V._outil("soleil"), haut + Vector3(0, 1.9, 0), Vector3(0.7, 0.7, 0.7), 12, Color(1, 1, 1))
	_glacons(V, haut + Vector3(0.8, -0.45, -9.0), haut + Vector3(0.8, -0.45, 9.0), 22, rng)
	_glacons(V, haut + Vector3(-0.8, -0.45, -9.0), haut + Vector3(-0.8, -0.45, 9.0), 22, rng)
	for s2 in [-1.0, 1.0]:
		Decor._boule(V._outil("lueur"), _L(V, px - 1.0, s2 * 7.6) + Vector3(0, 3.2, 0), Vector3(0.22, 0.28, 0.22), 8, Color(1.0, 0.85, 0.5))
		V._lampe(_L(V, px - 1.6, s2 * 6.5) + Vector3(0, 3.2, 0), Color(1.0, 0.82, 0.55), 12.0, 1.4)
	V.objets["porte_tailleurs"] = _L(V, px, 0.0)


## La Rue des Tailleurs : ses points (les habitants y passent), ses réverbères, ses guirlandes.
static func _rue(V) -> void:
	var prec: String = ""
	for i in range(RUE_X.size()):
		var nom: String = V._pt("gl_rue_%d" % i, _L(V, float(RUE_X[i]), 0.0, 0.05))
		if prec != "":
			V._link(prec, nom)
		prec = nom
	var rng := RandomNumberGenerator.new()
	rng.seed = 2522
	var k: int = 0
	for x in [-117.0, -138.0, -170.0, -191.0, -202.0]:
		var s: float = 1.0 if k % 2 == 0 else -1.0
		_reverbere(V, _L(V, x, s * 4.9), Vector3(0, 0, -s), k != 4)
		k += 1
	# des guirlandes de lampions d'une façade à l'autre, en zigzag au-dessus de la rue
	for i in range(8):
		var xa: float = -106.0 - i * 12.0
		var a: Vector3 = _L(V, xa, -5.6) + Vector3(0, 4.3, 0)
		var b: Vector3 = _L(V, xa - 6.0, 5.6) + Vector3(0, 4.3, 0)
		V._guirlande(a, b, 0.9 + rng.randf() * 0.5)


## De la vieille ville à la Porte des Tailleurs : entre les igloos de Stalac et de Frimas.
static func _chemin_ville(V) -> void:
	var prec: String = "rue_6" if V.points.has("rue_6") else V._proche(_L(V, -30.0, 0.0))
	var p0: Vector3 = V.points[prec]
	for i in range(CHEMIN_VILLE.size()):
		var c: Vector2 = CHEMIN_VILLE[i]
		var nom: String = V._pt("gl_ville_%d" % i, _L(V, c.x, c.y, 0.05))
		V._link(prec, nom)
		V._chemin(p0, V.points[nom], 1.2)
		p0 = V.points[nom]
		prec = nom
	var porte: String = V._pt("gl_porte", _L(V, -99.2, 0.0, 0.05))
	V._link(prec, porte)
	V._link(porte, "gl_rue_0")
	V._chemin(p0, V.points[porte], 1.3)
	V._chemin(V.points[porte], V.points["gl_rue_0"], 1.3)


# =================================================================== les maisons de briques de glace

## Une maison de briques de glace (ou une boutique, une réserve) : le cœur, les briques de la façade et des
## côtés, les piliers d'angle, le toit à deux pans couvert de neige (sa crête de glaçons à la couleur de
## l'habitant), la porte de bois cloutée, les fenêtres qui luisent et leurs volets, la cheminée ; ses
## collisions, sa porte (on entre), son point de chemin.
static func _bati(V, e: Dictionary, idx: int) -> void:
	var rang: int = int(e["rang"])
	var n := Vector3(0, 0, float(rang))
	var u: Vector3 = Vector3.UP.cross(n)
	var fz: float = -FACADE * rang
	var cx: float = float(e["x"])
	var o: Vector3 = _L(V, cx, fz)
	var xf := Transform3D(Basis(u, Vector3.UP, n), o)
	var rng := RandomNumberGenerator.new()
	rng.seed = 25200 + idx
	var sorte: String = str(e["sorte"])
	var w: float = 8.4 if sorte == "boutique" else (7.4 if sorte == "remise" else 8.0)
	var d: float = 7.0
	var h: float = float(e.get("h", 3.4))
	var deux: bool = h > 5.0
	var crete: Color = Color(e["crete"][0], e["crete"][1], e["crete"][2])
	var teinte: Color = [Color(0.66, 0.83, 0.96), Color(0.7, 0.86, 0.94), Color(0.62, 0.8, 0.95), Color(0.74, 0.88, 0.98)][idx % 4]
	var da: float = -1.4 if sorte == "boutique" else (0.0 if sorte == "remise" else -0.8 * float(1 - 2 * (idx % 2)))
	var dw: float = 1.12 if sorte != "remise" else 1.9
	# le cœur (le mortier entre les briques)
	_bloc(V, "glace", xf * Transform3D(Basis(), Vector3(0, h * 0.5, -d * 0.5)), Vector3(w - 0.16, h, d - 0.16), teinte.darkened(0.22))
	# les ouvertures de la façade : [a0, a1, y0, y1]
	var trous: Array = [[da - dw * 0.5 - 0.12, da + dw * 0.5 + 0.12, 0.0, 2.38]]
	var fen: Array = []
	if sorte == "boutique":
		fen.append([1.6, 1.05, 2.3, 1.45])           # [centre, bas, largeur, hauteur] : la vitrine
	elif sorte == "maison":
		for s in [-1.0, 1.0]:
			var fa: float = s * (w * 0.5 - 1.55)
			if absf(fa - da) > 1.4:
				fen.append([fa, 1.05, 0.85, 0.95])
	if deux:
		for s2 in [-1.0, 1.0]:
			fen.append([s2 * 1.6, 3.4, 0.8, 0.9])
	for f in fen:
		trous.append([float(f[0]) - float(f[2]) * 0.5 - 0.14, float(f[0]) + float(f[2]) * 0.5 + 0.14, float(f[1]) - 0.14, float(f[1]) + float(f[3]) + 0.14])
	# les briques de la façade (en relief, chacune sa teinte)
	var bh: float = h / round(h / 0.5)
	var rows: int = int(round(h / bh))
	for j in range(rows):
		var y0: float = j * bh
		var a: float = -w * 0.5 + (0.5 if j % 2 == 1 else 0.0)
		var bl: float = 1.0
		if j % 2 == 1:
			_brique(V, xf, -w * 0.5, -w * 0.5 + 0.5, y0, bh, trous, teinte, rng)
		while a < w * 0.5 - 0.01:
			var a1: float = minf(a + bl, w * 0.5)
			_brique(V, xf, a, a1, y0, bh, trous, teinte, rng)
			a = a1
	# les briques des côtés (plus longues)
	for s3 in [-1.0, 1.0]:
		for j2 in range(rows):
			var b0: float = -d + (0.7 if j2 % 2 == 1 else 0.0)
			if j2 % 2 == 1:
				_brique_cote(V, xf, s3, w, -d, -d + 0.7, j2 * bh, bh, teinte, rng)
			while b0 < -0.01:
				var b1: float = minf(b0 + 1.4, 0.0)
				_brique_cote(V, xf, s3, w, b0, b1, j2 * bh, bh, teinte, rng)
				b0 = b1
	# les piliers d'angle
	for sa in [-1.0, 1.0]:
		for sb in [0.0, -1.0]:
			_bloc(V, "glace", xf * Transform3D(Basis(), Vector3(sa * w * 0.5, h * 0.5 + 0.08, sb * d)), Vector3(0.46, h + 0.16, 0.46), teinte.lightened(0.18))
	# le soubassement (des blocs plus sombres) et le seuil
	_bloc(V, "glace", xf * Transform3D(Basis(), Vector3(0, 0.16, 0.12)), Vector3(w + 0.1, 0.32, 0.3), teinte.darkened(0.32))
	_bloc(V, "glace", xf * Transform3D(Basis(), Vector3(da, 0.07, 0.6)), Vector3(dw + 0.6, 0.14, 0.9), teinte.darkened(0.15))
	# le toit à deux pans, couvert de neige
	var pente: float = deg_to_rad(28.0 + float(idx % 3) * 4.0)
	var deb: float = 0.55
	var demi: float = d * 0.5 + deb
	var monte: float = demi * tan(pente)
	var lp: float = demi / cos(pente)
	# (le dessous de chaque pan passe par le haut des murs : pas de jour entre le mur et le toit)
	var yc: float = h + (d * 0.5 - demi * 0.5) * tan(pente) + 0.15 / cos(pente)
	for sp in [1.0, -1.0]:
		var bc: float = -d * 0.5 + sp * demi * 0.5
		_bloc(V, "neige", xf * Transform3D(Basis(Vector3.RIGHT, sp * pente), Vector3(0, yc, bc)), Vector3(w + 0.9, 0.3, lp + 0.05), Color(0.93, 0.95, 1.0))
		_bloc(V, "glace", xf * Transform3D(Basis(Vector3.RIGHT, sp * pente), Vector3(0, yc - 0.22 / cos(pente), bc)), Vector3(w + 0.5, 0.14, lp - 0.1), teinte.darkened(0.1))
	# les pignons
	for sg in [-1.0, 1.0]:
		var ag: float = sg * (w * 0.5 - 0.02)
		_tri(V, "glace", xf * Vector3(ag, h, 0.0), xf * Vector3(ag, h, -d), xf * Vector3(ag, h + monte * (d * 0.5) / demi, -d * 0.5), teinte.darkened(0.05))
	if deux:
		_rond_xf(V, "lueur", xf * Vector3(w * 0.5 + 0.04, h + 0.9, -d * 0.5), u, 0.34, Color(1.0, 0.8, 0.45))
	# la crête de glaçons, sur le faîte, à la couleur de l'habitant
	var faite: Vector3 = xf * Vector3(0, h + d * 0.5 * tan(pente) + 0.3 / cos(pente), -d * 0.5)
	for i in range(9):
		var t: float = -0.5 + i / 8.0
		var hg: float = 1.1 - absf(t) * 0.9 + rng.randf_range(-0.1, 0.15)
		_pic(V, "couleur", faite + u * t * (w - 0.8) - Vector3(0, 0.15, 0), 0.2, hg, n * 0.12 * hg, 5, crete.lerp(Color(1, 1, 1), 0.12 * float(i % 2)))
	# les glaçons sous l'avant-toit
	var y_av: float = h - (deb - 0.08) * tan(pente) + 0.02
	_glacons(V, xf * Vector3(-w * 0.5 - 0.3, y_av, deb - 0.08), xf * Vector3(w * 0.5 + 0.3, y_av, deb - 0.08), int(w * 2.2), rng)
	# la cheminée
	var ch: Vector3 = xf * Vector3(w * 0.5 - 1.3, h + monte * 0.55 + 0.6, -d * 0.5 - 1.0)
	V._boite("sombre", ch, Vector3(0.62, 1.5, 0.62), Color(0.32, 0.3, 0.33))
	V._boite("neige", ch + Vector3(0, 0.8, 0), Vector3(0.74, 0.14, 0.74), Color(0.95, 0.97, 1.0))
	# la porte : des planches, des clous (on aime les clous, ici), un hublot
	var pd: Vector3 = Vector3(da, 1.1, -0.05)
	_bloc(V, "sombre", xf * Transform3D(Basis(), pd), Vector3(dw, 2.2, 0.1), BOIS)
	for pl in range(int(dw / 0.28)):
		_bloc(V, "sombre", xf * Transform3D(Basis(), pd + Vector3(-dw * 0.5 + 0.14 + pl * 0.28, 0, 0.055)), Vector3(0.02, 2.1, 0.02), BOIS.darkened(0.35))
	for cy in [0.45, 1.75]:
		_bloc(V, "sombre", xf * Transform3D(Basis(), Vector3(da, cy, 0.03)), Vector3(dw - 0.1, 0.09, 0.05), FER)
		for cl in range(5):
			Decor._boule(V._outil("sombre"), xf * Vector3(da - dw * 0.4 + cl * dw * 0.2, cy, 0.07), Vector3(0.035, 0.035, 0.03), 5, Color(0.75, 0.76, 0.8))
	if sorte != "remise":
		_rond_xf(V, "lueur", xf * Vector3(da, 1.62, 0.02), n, 0.13, Color(1.0, 0.82, 0.5))
	# le linteau et les jambages de glace claire
	_bloc(V, "glace", xf * Transform3D(Basis(), Vector3(da, 2.32, 0.08)), Vector3(dw + 0.5, 0.28, 0.32), teinte.lightened(0.22))
	for sj in [-1.0, 1.0]:
		_bloc(V, "glace", xf * Transform3D(Basis(), Vector3(da + sj * (dw * 0.5 + 0.12), 1.1, 0.06)), Vector3(0.24, 2.2, 0.28), teinte.lightened(0.15))
	# les fenêtres : la vitre qui luit, les croisillons, les volets à la couleur de la crête
	for f2 in fen:
		var fa2: float = f2[0]
		var fy: float = float(f2[1]) + float(f2[3]) * 0.5
		var fw: float = f2[2]
		var fh: float = f2[3]
		_bloc(V, "lueur", xf * Transform3D(Basis(), Vector3(fa2, fy, -0.06)), Vector3(fw, fh, 0.04), Color(1.0, 0.8, 0.45).darkened(0.1 * float(idx % 3)))
		_bloc(V, "sombre", xf * Transform3D(Basis(), Vector3(fa2, fy, -0.02)), Vector3(0.05, fh, 0.05), FER)
		_bloc(V, "sombre", xf * Transform3D(Basis(), Vector3(fa2, fy, -0.02)), Vector3(fw, 0.05, 0.05), FER)
		_bloc(V, "glace", xf * Transform3D(Basis(), Vector3(fa2, float(f2[1]) - 0.08, 0.1)), Vector3(fw + 0.36, 0.14, 0.32), teinte.lightened(0.2))
		if fw < 1.5:
			for sv in [-1.0, 1.0]:
				_bloc(V, "couleur", xf * Transform3D(Basis(Vector3.UP, sv * 0.5), Vector3(fa2 + sv * (fw * 0.5 + 0.28), fy, 0.16)), Vector3(fw * 0.5, fh + 0.06, 0.05), crete.darkened(0.15))
	# une lanterne près de la porte
	var lan: Vector3 = xf * Vector3(da + dw * 0.5 + 0.45, 2.05, 0.22)
	V._boite("sombre", lan + Vector3(0, 0.22, 0), Vector3(0.22, 0.05, 0.22), FER)
	Decor._boule(V._outil("lueur"), lan, Vector3(0.11, 0.17, 0.11), 6, Color(1.0, 0.84, 0.5))
	# des congères au pied des murs
	for sc in [-1.0, 1.0]:
		Decor._boule(V._outil("neige"), xf * Vector3(sc * (w * 0.5 + 0.2), 0.0, -d * 0.55), Vector3(0.9, 0.45, 1.6), 8, Color(0.92, 0.95, 1.0), 0.0)
	# les collisions (le corps de la maison, le toit qui déborde)
	V._collision_boite(xf * Vector3(0, h * 0.5, -d * 0.5), Vector3(w, h, d))
	# la porte, le chemin
	var seuil: Vector3 = xf * Vector3(da, 0.05, 1.25)
	seuil.y = V.sol.hauteur(seuil.x, seuil.z) + 0.05
	var rue: String = _rue_proche(V, seuil)
	var centre: Vector3 = xf * Vector3(0, 0, -d * 0.5)
	match sorte:
		"maison":
			var nom: String = "porte_" + str(e["id"])
			V.doors[nom] = V._pt(nom, seuil)
			V.maisons.append({"nom": nom, "pos": centre, "face": n})
			V._link(nom, rue)
		"boutique":
			V.portes_v227.append({"door": seuil, "out": n, "metier": str(e["metier"]), "proprio": str(e["proprio"]), "nom": str(e["nom"]), "enseigne": str(e["enseigne"]), "pied": centre, "rayon": 5.5, "glaciere": true})
			V.objets["gl_" + str(e["id"])] = seuil
			_enseigne(V, xf, w, h, str(e["dessin"]), crete)
		_:
			V.portes_v227.append({"door": seuil, "out": n, "remise": true, "entrer": str(e["entrer"]), "pied": centre, "rayon": 5.0, "glaciere": true})
	V.glaciere["batis"] = int(V.glaciere.get("batis", 0)) + 1


static func _brique(V, xf: Transform3D, a0: float, a1: float, y0: float, bh: float, trous: Array, teinte: Color, rng: RandomNumberGenerator) -> void:
	for t in trous:
		if a1 > float(t[0]) and a0 < float(t[1]) and y0 + bh > float(t[2]) and y0 < float(t[3]):
			return
	var col: Color = teinte.lightened(rng.randf_range(-0.04, 0.12))
	if rng.randf() < 0.12:
		col = col.lerp(Color(0.55, 0.78, 0.92), 0.5)
	_bloc(V, "glace", xf * Transform3D(Basis(), Vector3((a0 + a1) * 0.5, y0 + bh * 0.5, -0.02)), Vector3(a1 - a0 - 0.05, bh - 0.05, 0.14), col)


static func _brique_cote(V, xf: Transform3D, s: float, w: float, b0: float, b1: float, y0: float, bh: float, teinte: Color, rng: RandomNumberGenerator) -> void:
	var col: Color = teinte.lightened(rng.randf_range(-0.04, 0.1))
	_bloc(V, "glace", xf * Transform3D(Basis(), Vector3(s * (w * 0.5 - 0.06), y0 + bh * 0.5, (b0 + b1) * 0.5)), Vector3(0.14, bh - 0.05, b1 - b0 - 0.05), col)


## Un rond debout dans le repère du monde (comme pogo._rond).
static func _rond_xf(V, cle: String, c: Vector3, n: Vector3, r: float, col: Color) -> void:
	V._rond(cle, c, n, r, col)


## L'enseigne d'une boutique : une potence de fer, une plaque à la couleur de la crête, son dessin (le pain,
## la note, la crête, le bloc de glace et sa scie).
static func _enseigne(V, xf: Transform3D, w: float, h: float, dessin: String, col: Color) -> void:
	var a: float = 1.0
	var bras: Vector3 = Vector3(a, minf(h - 0.4, 3.2), 0.0)
	_bloc(V, "sombre", xf * Transform3D(Basis(), bras + Vector3(0, 0, 0.55)), Vector3(0.06, 0.06, 1.1), FER)
	var plaque: Vector3 = bras + Vector3(0, -0.5, 0.85)
	_bloc(V, "couleur", xf * Transform3D(Basis(), plaque), Vector3(0.06, 0.62, 0.78), col)
	_bloc(V, "sombre", xf * Transform3D(Basis(), plaque + Vector3(0, 0.33, 0)), Vector3(0.08, 0.04, 0.82), FER)
	for s in [-1.0, 1.0]:
		var q: Vector3 = xf * (plaque + Vector3(s * 0.05, 0, 0))
		var basis: Basis = xf.basis
		match dessin:
			"pain":
				Decor._boule(V._outil("couleur"), q, Vector3(0.04, 0.14, 0.27), 8, Color(0.78, 0.5, 0.2))
				for k in range(3):
					_bloc(V, "couleur", Transform3D(basis, q + basis * Vector3(s * 0.03, 0.08, -0.12 + k * 0.12)), Vector3(0.02, 0.1, 0.02), Color(0.95, 0.85, 0.6))
			"note":
				Decor._boule(V._outil("sombre"), q + basis * Vector3(0, -0.12, -0.08), Vector3(0.03, 0.09, 0.11), 8, Color(0.08, 0.08, 0.1))
				_bloc(V, "sombre", Transform3D(basis, q + basis * Vector3(0, 0.06, 0.02)), Vector3(0.03, 0.36, 0.03), Color(0.08, 0.08, 0.1))
				_bloc(V, "sombre", Transform3D(basis, q + basis * Vector3(0, 0.2, 0.09)), Vector3(0.03, 0.05, 0.14), Color(0.08, 0.08, 0.1))
			"crete":
				for k2 in range(5):
					_pic(V, "couleur", q + basis * Vector3(0, -0.12, -0.2 + k2 * 0.1), 0.04, 0.18 + 0.08 * (2 - absf(k2 - 2)), Vector3.ZERO, 4, Color(0.95, 0.85, 0.2))
			_:
				_bloc(V, "glace", Transform3D(basis, q + basis * Vector3(0, -0.04, 0)), Vector3(0.05, 0.3, 0.3), Color(0.75, 0.9, 1.0))
				_bloc(V, "sombre", Transform3D(basis * Basis(Vector3.RIGHT, 0.5), q + basis * Vector3(0, 0.1, 0.08)), Vector3(0.02, 0.06, 0.4), FER)


static func _rue_proche(V, p: Vector3) -> String:
	var best: String = "gl_rue_0"
	var bd: float = INF
	for i in range(RUE_X.size()):
		var q: Vector3 = V.points["gl_rue_%d" % i]
		var dd: float = Vector2(q.x - p.x, q.z - p.z).length()
		if dd < bd:
			bd = dd
			best = "gl_rue_%d" % i
	return best


# =================================================================== la patinoire, la place, la Glacière

## La Patinoire du Dégel : une piste de glace lisse en ellipse, une barrière de blocs de neige ouverte sur la
## rue, des lampions tout autour, deux bancs, la cabane à patins de Glagla.
static func _patinoire(V) -> void:
	var c: Vector3 = _L(V, PATINOIRE.x, PATINOIRE.y)
	V.objets["patinoire"] = c
	V.glaciere["patin_a"] = PATIN_A - 2.6
	V.glaciere["patin_b"] = PATIN_B - 2.4
	# la piste (en anneaux : plus claire au milieu, rayée par les patins)
	for k in range(3):
		var f: float = 1.0 - k * 0.3
		_ellipse(V, "glace", c + Vector3(0, 0.1 + k * 0.006, 0), PATIN_A * f, PATIN_B * f, Color(0.42, 0.66, 0.92).lightened(0.12 * k), 36)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2523
	for i in range(14):
		var a: float = rng.randf() * TAU
		var r: float = rng.randf_range(0.35, 0.85)
		var p: Vector3 = c + Vector3(cos(a) * PATIN_A * r, 0.125, sin(a) * PATIN_B * r)
		V._boite("glace", p, Vector3(rng.randf_range(1.5, 3.5), 0.004, 0.04), Color(0.95, 0.98, 1.0), rng.randf() * PI)
	# la barrière : des blocs de neige, ouverte au nord (sur la rue)
	var nb: int = 34
	for i in range(nb):
		var a2: float = TAU * (i + 0.5) / nb
		if absf(wrapf(a2 + PI * 0.5, -PI, PI)) < 0.2:
			continue
		var p2: Vector3 = c + Vector3(cos(a2) * (PATIN_A + 0.5), 0.0, sin(a2) * (PATIN_B + 0.5))
		p2.y = V.sol.hauteur(p2.x, p2.z)
		var tan: Vector2 = Vector2(-sin(a2) * PATIN_A, cos(a2) * PATIN_B).normalized()
		V._boite("neige", p2 + Vector3(0, 0.38, 0), Vector3(0.5, 0.76, 2.15), Color(0.92, 0.95, 1.0).darkened(0.03 * float(i % 3)), atan2(tan.x, tan.y))
		V._boite("couleur", p2 + Vector3(0, 0.79, 0), Vector3(0.54, 0.06, 2.0), V.CRETES[i % V.CRETES.size()], atan2(tan.x, tan.y))
		_col_xf(V, Transform3D(Basis(Vector3.UP, atan2(tan.x, tan.y)), p2 + Vector3(0, 0.4, 0)), Vector3(0.5, 0.8, 2.15))
	# des lampions tout autour, sur six mâts
	var mats: Array = []
	for i2 in range(6):
		var a3: float = TAU * i2 / 6.0 + 0.52
		var mp: Vector3 = c + Vector3(cos(a3) * (PATIN_A + 1.6), 0.0, sin(a3) * (PATIN_B + 1.6))
		mp.y = V.sol.hauteur(mp.x, mp.z)
		Decor._tige(V._outil("sombre"), 0.07, 0.05, 4.4, Vector3.ZERO, 5, Color(0.12, 0.12, 0.14), mp + Vector3(0, -0.1, 0))
		mats.append(mp + Vector3(0, 4.2, 0))
	for i3 in range(6):
		V._guirlande(mats[i3], mats[(i3 + 1) % 6], 0.7)
	V._lampe(c + Vector3(-4.0, 4.0, 0), Color(1.0, 0.85, 0.6), 15.0, 1.4)
	V._lampe(c + Vector3(4.0, 4.0, 0), Color(0.75, 0.85, 1.0), 15.0, 1.2)
	# l'entrée, le point au milieu de la piste (on y va tout droit d'où qu'on soit)
	var ent: String = V._pt("gl_patinoire", _L(V, PATINOIRE.x, 9.0, 0.05))
	V._link(ent, _rue_proche(V, V.points[ent]))
	var dedans: String = V._pt("gl_patinoire_in", _L(V, PATINOIRE.x, PATINOIRE.y - PATIN_B + 3.0, 0.12))
	V._link(ent, dedans)
	# quatre places de patineurs, sur l'ovale qu'ils parcourent
	for k2 in range(4):
		var a4: float = TAU * k2 / 4.0 + 0.4
		var sp: Vector3 = c + Vector3(cos(a4) * (PATIN_A - 2.6), 0.12, sin(a4) * (PATIN_B - 2.4))
		V._spot("gl_patin_%d" % (k2 + 1), sp, Vector3(-sin(a4), 0, cos(a4)), "patiner", dedans)
	# deux bancs devant la piste, la cabane à patins
	for s in [-1.0, 1.0]:
		var bp: Vector3 = _L(V, PATINOIRE.x + s * 7.5, 9.6)
		V._boite("glace", bp + Vector3(0, 0.2, 0), Vector3(2.2, 0.4, 0.7), Color(0.75, 0.9, 1.0))
		V._boite("couleur", bp + Vector3(0, 0.42, 0), Vector3(1.9, 0.06, 0.6), [Color(0.6, 0.15, 0.15), Color(0.2, 0.3, 0.6)][0 if s < 0 else 1])
		V._spot("gl_banc_%d" % (1 if s < 0 else 2), bp + Vector3(0, 0.05, 0), Vector3(0, 0, 1), "assis", ent)
	var cab: Vector3 = _L(V, PATINOIRE.x + 11.5, 10.5)
	V._boite("glace", cab + Vector3(0, 1.2, 0), Vector3(3.0, 2.4, 2.4), Color(0.68, 0.84, 0.96))
	V._boite("neige", cab + Vector3(0, 2.55, 0), Vector3(3.4, 0.3, 2.8), Color(0.94, 0.96, 1.0))
	V._boite("sombre", cab + Vector3(0, 1.3, -1.22), Vector3(1.6, 0.7, 0.05), BOIS)
	V._boite("lueur", cab + Vector3(0, 1.3, -1.24), Vector3(1.4, 0.5, 0.02), Color(1.0, 0.82, 0.5))
	for i4 in range(4):
		# des patins pendus au mur
		V._boite("sombre", cab + Vector3(-1.1 + i4 * 0.7, 1.9, -1.27), Vector3(0.12, 0.18, 0.04), [Color(0.85, 0.15, 0.2), Color(0.2, 0.45, 0.9), Color(0.95, 0.75, 0.1), Color(0.95, 0.95, 0.95)][i4])
	V._collision_boite(cab + Vector3(0, 1.2, 0), Vector3(3.0, 2.4, 2.4))
	V._spot("gl_cabane", cab + Vector3(-0.6, 0.05, -2.0), Vector3(-0.6, 0, -0.8), "observer", ent)
	V.objets["cabane_patins"] = cab


## Une ellipse plate (le dessus seulement).
static func _ellipse(V, cle: String, c: Vector3, a: float, b: float, col: Color, n: int) -> void:
	var st: SurfaceTool = V._outil(cle)
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		for v in [c, c + Vector3(cos(a1) * a, 0, sin(a1) * b), c + Vector3(cos(a0) * a, 0, sin(a0) * b)]:
			st.set_color(col)
			st.add_vertex(v)


## La Place de la Glacière : des dalles en rond, deux bancs, deux braseros ; ses points.
static func _place(V) -> void:
	var c: Vector3 = _L(V, PLACE.x, PLACE.y)
	V._disque("glace", c + Vector3(0, 0.08, 0), 12.5, Color(0.6, 0.78, 0.94), 28)
	for k in range(26):
		var a: float = k * 0.83
		var r: float = 2.5 + k * 0.36
		V._disque("glace", c + Vector3(cos(a) * r, 0.1, sin(a) * r), 0.7 + float(k % 3) * 0.25, Color(0.82, 0.93, 1.0).darkened(float(k % 4) * 0.04), 10)
	var pl: String = V._pt("gl_place", _L(V, PLACE.x + 3.0, 0.0, 0.05))
	V._link(pl, "gl_rue_%d" % (RUE_X.size() - 1))
	V.objets["place_glaciere"] = c
	for s in [-1.0, 1.0]:
		var bp: Vector3 = _L(V, PLACE.x + 5.0, s * 8.0)
		V._boite("glace", bp + Vector3(0, 0.2, 0), Vector3(2.2, 0.4, 0.7), Color(0.75, 0.9, 1.0), PI * 0.5)
		V._boite("couleur", bp + Vector3(0, 0.42, 0), Vector3(1.9, 0.06, 0.6), [Color(0.2, 0.55, 0.3), Color(0.55, 0.3, 0.7)][0 if s < 0 else 1], PI * 0.5)
		V._spot("gl_banc_%d" % (3 if s < 0 else 4), bp + Vector3(0, 0.05, 0), Vector3(-1, 0, -s * 0.4), "assis", pl)
		V._brasero(_L(V, PLACE.x + 8.5, s * 6.5))
	# le crieur du quartier a ses coins (et un dans la vieille ville, près de la Porte des Tailleurs)
	var crieurs: Array = [Vector2(-119.0, 2.6), Vector2(-149.0, -2.6), Vector2(-181.0, 2.6), Vector2(PLACE.x + 6.0, -3.0)]
	for i in range(crieurs.size()):
		var q: Vector2 = crieurs[i]
		V._spot("gl_crieur_%d" % (i + 1), _L(V, q.x, q.y), Vector3(0, 0, -signf(q.y)), "debout", _rue_proche(V, _L(V, q.x, q.y)) if i < 3 else pl)
	V._spot("gl_crieur_5", _L(V, -84.0, -4.5), Vector3(1, 0, 0.2), "debout", "gl_ville_4")
	for i2 in range(3):
		var rq: Vector2 = [Vector2(-127.0, -2.4), Vector2(-160.0, 2.4), Vector2(-190.0, -2.4)][i2]
		V._spot("gl_rue_spot_%d" % (i2 + 1), _L(V, rq.x, rq.y), Vector3(0, 0, -signf(rq.y)), "debout", _rue_proche(V, _L(V, rq.x, rq.y)))


## La Glacière : la vieille cave des ancêtres, sous une butte de neige. Un perron de trois marches, une
## arche de gros blocs de glace, un escalier qui descend dans le noir, la grille de glaçons prise dans la
## glace ; derrière, une salle sombre où guette un Grelottin (grelottin.gd). Une lanterne bleue.
static func _glaciere(V) -> void:
	var n := Vector3(1, 0, 0)
	var u: Vector3 = Vector3.UP.cross(n)
	var o: Vector3 = _L(V, GLACIERE.x, GLACIERE.y)
	var xf := Transform3D(Basis(u, Vector3.UP, n), o)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2524
	var bleu := Color(0.6, 0.8, 0.95)
	# la butte de neige qui couvre la cave
	# (son devant passe juste derrière l'arche ; on ne la traverse pas, mais l'escalier reste libre)
	# (deux flancs, un dos et un dôme posé sur le plafond de la cage : l'escalier passe entre eux, à l'abri)
	for s1 in [-1.0, 1.0]:
		Decor._boule(V._outil("neige"), xf * Vector3(s1 * 6.6, -0.6, -6.6), Vector3(6.8, 5.8, 3.7), 16, Color(0.9, 0.93, 0.99), -0.1)
	Decor._boule(V._outil("neige"), xf * Vector3(0, -0.6, -11.6), Vector3(4.2, 5.6, 4.6), 16, Color(0.9, 0.93, 0.99), -0.1)
	Decor._boule(V._outil("neige"), xf * Vector3(0, 4.5, -3.8), Vector3(3.9, 1.3, 3.4), 14, Color(0.92, 0.95, 1.0), 0.0)
	for s0 in [-1.0, 1.0]:
		_col_xf(V, xf * Transform3D(Basis(), Vector3(s0 * 5.75, 2.5, -6.5)), Vector3(5.7, 5.0, 11.5))
	_col_xf(V, xf * Transform3D(Basis(), Vector3(0, 2.5, -9.9)), Vector3(5.8, 5.0, 5.6))
	# le perron : trois marches, le palier
	for k in range(3):
		var hk: float = 0.3 * (k + 1)
		_bloc(V, "glace", xf * Transform3D(Basis(), Vector3(0, hk * 0.5, 3.6 - k * 0.5)), Vector3(6.4 - k * 0.2, hk, 0.5), bleu.lightened(0.08 * k))
		_col_xf(V, xf * Transform3D(Basis(), Vector3(0, hk * 0.5, 3.6 - k * 0.5)), Vector3(6.4 - k * 0.2, hk, 0.5))
	_bloc(V, "glace", xf * Transform3D(Basis(), Vector3(0, 0.6, 1.175)), Vector3(6.6, 1.2, 2.35), bleu.lightened(0.15))
	_col_xf(V, xf * Transform3D(Basis(), Vector3(0, 0.6, 1.175)), Vector3(6.6, 1.2, 2.35))
	# l'escalier qui descend, sous l'arche, vers la grille
	for k2 in range(4):
		var hy: float = 1.2 - 0.3 * (k2 + 1)
		if hy > 0.01:
			_bloc(V, "glace", xf * Transform3D(Basis(), Vector3(0, hy * 0.5, -0.45 - k2 * 0.9)), Vector3(4.4, hy, 0.9), bleu.darkened(0.12 + 0.08 * k2))
			_col_xf(V, xf * Transform3D(Basis(), Vector3(0, hy * 0.5, -0.45 - k2 * 0.9)), Vector3(4.4, hy, 0.9))
	# les murs de la cage d'escalier, le plafond, la salle noire derrière la grille
	for s in [-1.0, 1.0]:
		_bloc(V, "glace", xf * Transform3D(Basis(), Vector3(s * 2.55, 2.1, -3.4)), Vector3(0.7, 4.2, 7.0), bleu.darkened(0.25))
		_col_xf(V, xf * Transform3D(Basis(), Vector3(s * 2.55, 2.1, -3.4)), Vector3(0.7, 4.2, 7.0))
	_bloc(V, "glace", xf * Transform3D(Basis(), Vector3(0, 4.35, -3.4)), Vector3(5.8, 0.4, 7.0), bleu.darkened(0.3))
	_bloc(V, "sombre", xf * Transform3D(Basis(), Vector3(0, 2.0, -6.95)), Vector3(4.4, 4.0, 0.1), NUIT)
	_bloc(V, "sombre", xf * Transform3D(Basis(), Vector3(0, 4.12, -5.4)), Vector3(4.4, 0.06, 3.2), NUIT)
	for s2 in [-1.0, 1.0]:
		_bloc(V, "sombre", xf * Transform3D(Basis(), Vector3(s2 * 2.16, 2.0, -5.4)), Vector3(0.06, 4.0, 3.2), NUIT)
	_bloc(V, "sombre", xf * Transform3D(Basis(), Vector3(0, 0.03, -5.4)), Vector3(4.4, 0.06, 3.2), Color(0.06, 0.08, 0.12))
	# V253 : au fond de la salle noire, l'escalier des ancêtres plonge sous la terre : un trou noir, le bord
	# des premières marches, du givre autour
	_bloc(V, "sombre", xf * Transform3D(Basis(), Vector3(0, 0.07, -5.6)), Vector3(2.6, 0.02, 2.2), Color(0.0, 0.0, 0.01))
	for k3 in range(3):
		_bloc(V, "glace", xf * Transform3D(Basis(), Vector3(0, 0.075 + 0.005 * k3, -4.65 - k3 * 0.55)), Vector3(2.5 - k3 * 0.25, 0.02, 0.07), Color(0.5, 0.68, 0.85).darkened(0.25 * k3))
	for s5 in [-1.0, 1.0]:
		_bloc(V, "glace", xf * Transform3D(Basis(), Vector3(s5 * 1.42, 0.09, -5.6)), Vector3(0.22, 0.06, 2.3), Color(0.82, 0.92, 1.0))
	# la grille : des barreaux de glace, pris dans un bloc de glace. V253 : à part (matière « grille ») : un
	# chocolat chaud fait fondre le verrou, la grille s'ouvre (givres.gd la cache, sa collision s'éteint)
	var g: float = -3.75
	for i in range(9):
		var a: float = -1.9 + i * 0.475
		_bloc(V, "grille", xf * Transform3D(Basis(), Vector3(a, 1.6, g)), Vector3(0.13, 3.2, 0.13), Color(0.75, 0.9, 1.0))
	for y in [0.22, 1.3, 2.6]:
		_bloc(V, "grille", xf * Transform3D(Basis(), Vector3(0, y, g)), Vector3(4.2, 0.12, 0.12), Color(0.75, 0.9, 1.0))
	_bloc(V, "grille", xf * Transform3D(Basis(), Vector3(0.9, 0.9, g + 0.1)), Vector3(1.4, 1.5, 0.3), Color(0.82, 0.94, 1.0))
	var gb := StaticBody3D.new()
	gb.name = "Grille_glaciere"
	var gcs := CollisionShape3D.new()
	var gbx := BoxShape3D.new()
	gbx.size = Vector3(4.4, 3.4, 0.3)
	gcs.shape = gbx
	gb.add_child(gcs)
	V.add_child(gb)
	gb.transform = xf * Transform3D(Basis(), Vector3(0, 1.7, g))
	V.glaciere["grille_corps"] = gb
	# l'arche : deux jambages de gros blocs, un linteau, la clé de voûte au petit soleil, des glaçons
	for s3 in [-1.0, 1.0]:
		for j in range(5):
			_bloc(V, "glace", xf * Transform3D(Basis(Vector3.UP, rng.randf_range(-0.04, 0.04)), Vector3(s3 * 2.75, 0.55 + j * 1.1, 0.2)), Vector3(1.3, 1.06, 1.2), bleu.lightened(rng.randf_range(0.05, 0.25)))
		_col_xf(V, xf * Transform3D(Basis(), Vector3(s3 * 2.75, 2.75, 0.2)), Vector3(1.3, 5.5, 1.2))
	_bloc(V, "glace", xf * Transform3D(Basis(), Vector3(0, 5.95, 0.2)), Vector3(7.0, 1.0, 1.35), bleu.lightened(0.2))
	Decor._boule(V._outil("soleil"), xf * Vector3(0, 6.0, 0.92), Vector3(0.42, 0.42, 0.42), 12, Color(1, 1, 1))
	for i2 in range(11):
		var t: float = -0.5 + i2 / 10.0
		_pic(V, "glace", xf * Vector3(t * 6.6, 6.42, 0.2), 0.28, 0.9 + 0.8 * (1.0 - absf(t) * 2.0) + rng.randf_range(0.0, 0.4), Vector3(0, 0, 0.1), 5, Color(0.78, 0.92, 1.0))
	_glacons(V, xf * Vector3(-3.3, 5.42, 0.9), xf * Vector3(3.3, 5.42, 0.9), 18, rng)
	# un panneau cloué : une tête de Grelottin barrée (« défense d'entrer »)
	var pn: Vector3 = Vector3(-3.9, 2.2, 0.9)
	_bloc(V, "sombre", xf * Transform3D(Basis(), pn), Vector3(1.0, 0.8, 0.06), BOIS)
	Decor._boule(V._outil("neige"), xf * (pn + Vector3(0, 0, 0.06)), Vector3(0.24, 0.24, 0.04), 10, Color(0.95, 0.97, 1.0))
	for s4 in [-1.0, 1.0]:
		Decor._boule(V._outil("sombre"), xf * (pn + Vector3(s4 * 0.08, 0.05, 0.1)), Vector3(0.04, 0.05, 0.02), 6, Color(0.05, 0.05, 0.06))
	_bloc(V, "couleur", xf * Transform3D(Basis(Vector3(0, 0, 1), 0.7), pn + Vector3(0, 0, 0.12)), Vector3(0.75, 0.07, 0.02), Color(0.85, 0.1, 0.1))
	Decor._tige(V._outil("sombre"), 0.04, 0.04, 2.2, Vector3.ZERO, 4, BOIS.darkened(0.2), xf * Vector3(-3.9, 0.0, 0.85))
	# la lanterne bleue
	var lb: Vector3 = xf * Vector3(2.9, 4.4, 1.2)
	Decor._boule(V._outil("lueur"), lb, Vector3(0.2, 0.26, 0.2), 8, Color(0.5, 0.8, 1.0))
	V._lampe(lb + Vector3(0, -0.3, 0), Color(0.55, 0.78, 1.0), 12.0, 1.3)
	# les points : le pied du perron, la grille (où l'on parle de la Glacière)
	var pied: Vector3 = xf * Vector3(0, 0.05, 5.0)
	pied.y = V.sol.hauteur(pied.x, pied.z) + 0.05
	var pp: String = V._pt("gl_glaciere", pied)
	V._link(pp, "gl_place")
	V.objets["glaciere"] = xf * Vector3(0, 0.0, 0.0)
	V.objets["glaciere_grille"] = xf * Vector3(0, 0.0, g + 0.6)
	V.objets["glaciere_salle"] = xf * Vector3(0, 0.0, -5.4)
	V.objets["glaciere_trou"] = xf * Vector3(0, 0.0, -4.9)
	V.glaciere["glaciere_xf"] = xf
	V.glaciere["grille_b"] = g
	V._spot("gl_glaciere", xf * Vector3(3.4, 0.0, 5.2), n + Vector3(0, 0, 0.3), "bras_croises", pp)
	V._spot("gl_glaciere_banc", xf * Vector3(-4.6, 0.0, 6.0), n + Vector3(0, 0, -0.3), "observer", pp)


## La cour de la Taillerie : des blocs de glace taillés dans la mer, en piles ; une grande scie ; un
## chevalet à poulie qui soulève un bloc ; des traîneaux.
static func _cour(V) -> void:
	var c: Vector3 = _L(V, COUR.x, COUR.y)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2525
	for i in range(5):
		for j in range(3):
			for k in range(3 - j):
				if rng.randf() < 0.18:
					continue
				var p: Vector3 = c + Vector3(-5.0 + i * 1.15 + j * 0.55, 0.5 + j * 1.0, 3.2 + k * 1.1 - j * 0.1)
				V._boite("glace", p, Vector3(1.0, 0.96, 1.0), Color(0.72, 0.88, 1.0).lightened(rng.randf_range(0.0, 0.16)), rng.randf_range(-0.05, 0.05))
	V._collision_boite(c + Vector3(-2.5, 1.0, 4.3), Vector3(6.4, 2.0, 3.4))
	# un bloc à moitié scié, la scie plantée dedans
	var b: Vector3 = c + Vector3(2.6, 0.5, 0.6)
	V._boite("glace", b, Vector3(1.4, 1.0, 1.0), Color(0.78, 0.92, 1.0))
	V._boite("sombre", b + Vector3(0.0, 0.62, 0), Vector3(0.03, 0.35, 1.6), Color(0.7, 0.72, 0.76), 0.0)
	V._boite("sombre", b + Vector3(0.0, 0.86, -0.95), Vector3(0.12, 0.3, 0.14), BOIS)
	V._boite("sombre", b + Vector3(0.0, 0.86, 0.95), Vector3(0.12, 0.3, 0.14), BOIS)
	V._collision_boite(b, Vector3(1.4, 1.0, 1.0))
	# le chevalet à poulie : trois perches, une corde, un bloc suspendu
	var ch: Vector3 = c + Vector3(-1.2, 0.0, -1.4)
	var sommet: Vector3 = ch + Vector3(0, 4.2, 0)
	for k2 in range(3):
		var a: float = TAU * k2 / 3.0 + 0.3
		var pied: Vector3 = ch + Vector3(cos(a) * 1.5, 0, sin(a) * 1.5)
		Decor._tige(V._outil("sombre"), 0.07, 0.06, 4.45, sommet - pied - Vector3(0, 4.45, 0), 5, BOIS, pied)
	Decor._tige(V._outil("sombre"), 0.015, 0.015, 2.3, Vector3.ZERO, 3, Color(0.75, 0.68, 0.5), sommet - Vector3(0, 2.3, 0))
	Decor._boule(V._outil("sombre"), sommet - Vector3(0, 0.1, 0), Vector3(0.16, 0.16, 0.16), 6, FER)
	V._boite("glace", sommet - Vector3(0, 2.75, 0), Vector3(0.9, 0.85, 0.9), Color(0.8, 0.93, 1.0), 0.4)
	# deux traîneaux à blocs
	V._luge(c + Vector3(4.0, 0, -1.2), 0.2)
	V._luge(c + Vector3(-5.6, 0, -0.8), 1.4)
	var sp: Vector3 = c + Vector3(1.8, 0.0, -0.2)
	V._spot("gl_taillerie", sp, Vector3(0.6, 0, 0.8), "sculpter", V._pt("gl_cour", c + Vector3(1.0, 0.05, -2.6)))
	V._link("gl_cour", "gl_rue_%d" % (RUE_X.size() - 1))
	V.objets["cour_taillerie"] = c


## Les sculptures de Névé, autour de la place : la tête d'un Givré qui sourit, la guitare de Riff, un
## bonhomme qui saute (et le pied de chacune, où Névé travaille).
static func _sculptures(V) -> void:
	var gla := Color(0.78, 0.92, 1.0)
	# 1. la tête d'un Givré, grande comme un igloo, sa crête de glace
	var p1: Vector3 = _L(V, PLACE.x + 1.0, -11.5)
	V._boite("glace", p1 + Vector3(0, 0.4, 0), Vector3(1.8, 0.8, 1.8), Color(0.6, 0.78, 0.94))
	Decor._boule(V._outil("glace"), p1 + Vector3(0, 2.2, 0), Vector3(1.4, 1.4, 1.4), 16, gla)
	for k in range(7):
		var t: float = -0.75 + k * 0.25
		_pic(V, "glace", p1 + Vector3(0, 3.4 + sqrt(maxf(0.0, 0.6 - t * t * 0.6)) * 0.25, t * 0.9), 0.22, 1.3 - absf(t) * 0.6, Vector3(0, 0, -t * 0.5), 5, Color(0.85, 0.96, 1.0))
	for s in [-1.0, 1.0]:
		Decor._boule(V._outil("sombre"), p1 + Vector3(1.2, 2.5, s * 0.42), Vector3(0.1, 0.22, 0.12), 6, Color(0.3, 0.45, 0.6))
	for i in range(9):
		var a: float = -0.6 + i * 0.15
		Decor._boule(V._outil("sombre"), p1 + Vector3(1.26 * cos(a * 0.5), 1.85 - 0.18 * cos(a * 2.6), sin(a) * 0.62), Vector3(0.07, 0.07, 0.07), 5, Color(0.3, 0.45, 0.6))
	V._collision_cylindre(p1, 1.4, 3.6)
	V._spot("gl_sculpture_1", p1 + Vector3(2.2, 0.0, 0.9), Vector3(-1, 0, -0.3), "sculpter", "gl_place")
	# 2. la guitare de Riff, plantée debout
	var p2: Vector3 = _L(V, PLACE.x - 6.5, -9.5)
	Decor._boule(V._outil("glace"), p2 + Vector3(0, 1.0, 0), Vector3(0.9, 1.0, 0.3), 14, gla)
	Decor._boule(V._outil("glace"), p2 + Vector3(0, 2.15, 0), Vector3(0.7, 0.75, 0.28), 14, gla)
	V._boite("glace", p2 + Vector3(0, 3.6, 0), Vector3(0.24, 2.3, 0.12), Color(0.7, 0.86, 1.0))
	V._boite("glace", p2 + Vector3(0, 4.9, 0), Vector3(0.42, 0.5, 0.14), Color(0.7, 0.86, 1.0))
	V._rond("sombre", p2 + Vector3(0, 1.6, 0.31), Vector3(0, 0, 1), 0.22, Color(0.25, 0.4, 0.6))
	for k2 in range(6):
		V._boite("glace", p2 + Vector3(-0.1 + k2 * 0.04, 2.9, 0.08), Vector3(0.01, 3.2, 0.01), Color(0.95, 0.98, 1.0))
	V._collision_cylindre(p2, 0.9, 3.0)
	V._spot("gl_sculpture_2", p2 + Vector3(1.6, 0.0, 1.2), Vector3(-0.8, 0, -0.6), "sculpter", "gl_place")
	# 3. le bonhomme qui saute (il ne touche le sol que d'un pied de glace)
	var p3: Vector3 = _L(V, PLACE.x - 6.5, 9.5)
	Decor._tige(V._outil("glace"), 0.18, 0.12, 1.3, Vector3.ZERO, 6, gla, p3)
	Decor._boule(V._outil("neige"), p3 + Vector3(0, 1.75, 0), Vector3(0.62, 0.58, 0.62), 12, Color(0.95, 0.97, 1.0))
	Decor._boule(V._outil("neige"), p3 + Vector3(0, 2.6, 0), Vector3(0.48, 0.45, 0.48), 12, Color(0.95, 0.97, 1.0))
	Decor._boule(V._outil("soleil"), p3 + Vector3(0, 3.35, 0), Vector3(0.36, 0.36, 0.36), 12, Color(1, 1, 1))
	for s2 in [-1.0, 1.0]:
		Decor._tige(V._outil("sombre"), 0.035, 0.02, 0.9, Vector3(0, 0.5, s2 * 0.5), 4, Color(0.25, 0.18, 0.12), p3 + Vector3(0, 2.6, s2 * 0.4))
		Decor._boule(V._outil("sombre"), p3 + Vector3(0.32, 3.42, s2 * 0.12), Vector3(0.05, 0.07, 0.04), 5, Color(0.05, 0.05, 0.06))
	for k3 in range(5):
		var u: float = -0.5 + k3 * 0.25
		_pic(V, "couleur", p3 + Vector3(-u * 0.5, 3.62 + sqrt(maxf(0.0, 0.25 - u * u)) * 0.2, 0), 0.07, 0.38 - absf(u) * 0.25, Vector3.ZERO, 4, Color(0.95, 0.35, 0.7))
	V._collision_cylindre(p3, 0.7, 3.0)
	V._spot("gl_sculpture_3", p3 + Vector3(1.6, 0.0, -1.2), Vector3(-0.8, 0, 0.6), "sculpter", "gl_place")
	V.objets["sculptures"] = [p1, p2, p3]


## Derrière les maisons : des cours de neige, des bonshommes, des luges, des tas de bûches, des séchoirs à
## poissons (personne n'y passe : rien ne gêne un chemin).
static func _arriere(V) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2526
	var poses: int = 0
	var essais: int = 0
	while poses < 30 and essais < 400:
		essais += 1
		var x: float = rng.randf_range(-108.0, -204.0)
		var s: float = 1.0 if rng.randf() < 0.5 else -1.0
		var z: float = s * rng.randf_range(16.5, MUR_S - 3.5)
		# (ni sur la patinoire ni dans la cour de la Taillerie, ni contre le rempart de la vieille ville)
		if s > 0.0 and absf(x - PATINOIRE.x) < PATIN_A + 4.5 and z < PATINOIRE.y + PATIN_B + 4.0:
			continue
		if Vector2(x, z).length() < 103.0 or z > bord_sud(x) - 3.5:
			continue
		var q: Vector3 = _L(V, x, z)
		var libre: bool = true
		for e in V.glaciere.get("arriere", []):
			if Vector2((e as Vector3).x - q.x, (e as Vector3).z - q.z).length() < 6.0:
				libre = false
				break
		if not libre:
			continue
		if not V.glaciere.has("arriere"):
			V.glaciere["arriere"] = []
		(V.glaciere["arriere"] as Array).append(q)
		poses += 1
		match poses % 5:
			0:
				V._bonhomme(q, Vector3(0, 0, -s), V.CRETES[poses % V.CRETES.size()])
			1:
				V._luge(q, rng.randf() * TAU)
			2:
				for j in range(5):
					V._boite("sombre", q + Vector3(0, 0.18 + (j / 3) * 0.3, -0.35 + (j % 3) * 0.35), Vector3(1.5, 0.28, 0.3), Color(0.4, 0.26, 0.16).darkened(0.08 * (j % 2)), x)
				Decor._boule(V._outil("neige"), q + Vector3(0, 0.62, 0), Vector3(0.9, 0.2, 0.7), 8, Color(0.95, 0.97, 1.0), 0.0)
			3:
				# un séchoir à poissons : deux perches, une barre, des poissons pendus
				for sp in [-1.0, 1.0]:
					Decor._tige(V._outil("sombre"), 0.05, 0.05, 2.0, Vector3.ZERO, 4, BOIS, q + Vector3(sp * 1.2, -0.1, 0))
				V._boite("sombre", q + Vector3(0, 1.9, 0), Vector3(2.6, 0.06, 0.06), BOIS)
				for f in range(6):
					Decor._boule(V._outil("glace"), q + Vector3(-1.0 + f * 0.4, 1.6, 0), Vector3(0.06, 0.24, 0.12), 6, Color(0.55, 0.6, 0.68))
			_:
				for j2 in range(3):
					Decor._boule(V._outil("neige"), q + Vector3(rng.randf_range(-1.2, 1.2), 0.1, rng.randf_range(-1.2, 1.2)), Vector3(rng.randf_range(1.0, 1.9), rng.randf_range(0.5, 0.9), rng.randf_range(1.0, 1.9)), 9, Color(0.9, 0.94, 0.99), 0.0)
	# les places du four et du salon, devant leurs portes ; la caisse de Crécelle
	for e2 in V.portes_v227:
		if not bool((e2 as Dictionary).get("glaciere", false)) or bool((e2 as Dictionary).get("remise", false)):
			continue
		var door: Vector3 = e2["door"]
		var out: Vector3 = e2["out"]
		var cote: Vector3 = Vector3.UP.cross(out)
		var rue: String = _rue_proche(V, door)
		match str(e2["proprio"]):
			"fondue":
				# un comptoir de glace dehors, des pains dessus
				var cp: Vector3 = door + cote * 2.7 + out * 0.2
				cp.y = V.sol.hauteur(cp.x, cp.z)
				V._boite("glace", cp + Vector3(0, 0.55, 0), Vector3(2.4, 1.1, 0.8), Color(0.72, 0.88, 1.0), atan2(cote.x, cote.z) + PI * 0.5)
				for k in range(4):
					Decor._boule(V._outil("couleur"), cp + cote * (-0.8 + k * 0.53) + Vector3(0, 1.17, 0), Vector3(0.2, 0.09, 0.12), 8, Color(0.8, 0.52, 0.22).lightened(0.05 * k))
				V._collision_boite(cp + Vector3(0, 0.55, 0), Vector3(2.4, 1.1, 2.4) if absf(cote.x) < 0.5 else Vector3(2.4, 1.1, 0.8))
				# (on passe à côté du comptoir pour aller derrière, pas au travers)
				var fc: String = V._pt("gl_four_cote", door + cote * 4.3 - out * 0.55)
				var fr: String = V._pt("gl_four_rue", door + cote * 4.3 + out * 1.4)
				V._link(fc, fr)
				V._link(fr, rue)
				V._spot("gl_four", cp - out * 0.75, out, "comptoir", fc)
				V._spot("gl_four_client", cp + out * 1.2 + cote * 0.4, -out, "observer", rue)
				V._spot("gl_four_client2", cp + out * 1.4 - cote * 0.9, -out + cote * 0.3, "debout", rue)
			"crecelle":
				var cs: Vector3 = door + cote * 2.4 + out * 0.4
				cs.y = V.sol.hauteur(cs.x, cs.z)
				V._boite("sombre", cs + Vector3(0, 0.22, 0), Vector3(0.6, 0.44, 0.6), BOIS)
				V._spot("gl_chansons", cs + Vector3(0, 0.05, 0), out, "guitare", rue)
			"givrette":
				V._spot("gl_salon", door + cote * 2.3 + out * 0.6, out + cote * 0.4, "bras_croises", rue)
			_:
				pass


## Le soir, le concert : sept places de plus dans la fosse (les gens du quartier viennent sauter).
static func _concert(V) -> void:
	for k in range(7):
		var f: Vector3 = V.W(-7.0 + k * 2.0, -32.6 + float(k % 2) * 1.6)
		V._spot("fosse_%d" % (k + 6), f, Vector3(0, 0, -1), "pogo", "scene")
