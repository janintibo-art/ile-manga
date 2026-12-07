extends Node3D
## V224 : Pogo-les-Glaces, la ville des Givrés — le peuple du héros — sur la mer gelée de la banquise
## d'Ysmara (à 830 m au nord du cratère des Arrivées). Au milieu, le Petit Soleil : une grosse boule jaune
## qui sourit, en haut d'une colonne de glace ; c'est elle qui chauffe la ville, et les Givrés disent qu'ils
## lui doivent leur teint. Autour : la place et ses bancs de glace ; au nord la Scène (une estrade de glace,
## un mur d'amplis, la batterie) et sa fosse, où l'on joue et où l'on saute chaque soir ; à l'est le bar
## « Le Glaçon Pilé » ; à l'ouest le marché (trois étals) ; neuf igloos, chacun avec sa crête de glaçons
## peinte à la couleur de son habitant ; au sud-ouest les trous de pêche ; au sud, l'allée des braseros et
## la porte (deux grands pics de glace croisés), du côté du cratère.
##
## Tout est construit ici, en quelques maillages (un par matière). Ce script donne aussi aux habitants leurs
## chemins (points, graph), leurs places (spots) et leurs portes (doors), comme les autres villes du jeu.

const Decor = preload("res://scripts/planete_v222/decor.gd")
const Glaciere = preload("res://scripts/planete_v222/glaciere.gd")
const LOCAL := Vector3(-120.0, 0.0, -820.0)      # par rapport au centre d'Ysmara
const RAYON := 120.0
const PROPRIETAIRES := ["verglas", "riff", "tonnerre", "blizzard", "rivette", "bise", "frimas", "stalac", "pogo"]
const CRETES := [Color(0.12, 0.12, 0.14), Color(0.9, 0.15, 0.2), Color(0.2, 0.5, 1.0), Color(0.1, 0.55, 0.3), Color(0.95, 0.5, 0.1),
	Color(0.95, 0.35, 0.7), Color(0.45, 0.25, 0.12), Color(0.6, 0.3, 0.9), Color(0.1, 0.8, 0.8)]

var sol: Node
var centre := Vector3.ZERO                        # le pied du Petit Soleil (monde)
var points: Dictionary = {}
var graph: Dictionary = {}
var spots: Dictionary = {}
var doors: Dictionary = {}
var objets: Dictionary = {}
var maisons: Array = []
var portes_v227: Array = []        # V227 : les boutiques et les réserves où l'on entre (pour maisons_v81)
var decor_pose: int = 0            # combien de bonshommes, de luges, de tas… ont trouvé leur place
var decor_places: Array = []       # V252 : où ils sont (monde) : le chemin du quartier de la Glacière les évite
var cordes: Array = []                            # les cinq cordes de la quête (monde)
var glaciere: Dictionary = {}                     # V252 : le quartier de la Glacière (glaciere.gd) : ce qu'il a posé
var _st: Dictionary = {}
var _mats: Dictionary = {}
var _nuit_mats: Array = []
var _lampes: Array = []                           # [lumière, énergie] : la nuit seulement
var construite: bool = false


func W(x: float, z: float, dy: float = 0.0) -> Vector3:
	var p := Vector3(centre.x + x, 0.0, centre.z + z)
	p.y = sol.hauteur(p.x, p.z) + dy
	return p


func _pt(nom: String, p: Vector3) -> String:
	points[nom] = p
	return nom


func _link(a: String, b: String) -> void:
	if a == b or not points.has(a) or not points.has(b):
		return
	if not graph.has(a):
		graph[a] = []
	if not graph.has(b):
		graph[b] = []
	if not (graph[a] as Array).has(b):
		graph[a].append(b)
	if not (graph[b] as Array).has(a):
		graph[b].append(a)


## Une place : où l'on se tient, vers où l'on regarde, dans quelle posture. Chaque place a son propre point
## de chemin, relié au point « noeud » ou au plus proche.
func _spot(nom: String, pos: Vector3, face: Vector3, pose: String, noeud: String = "") -> void:
	face.y = 0.0
	var voisin: String = noeud if noeud != "" and points.has(noeud) else _proche(pos)
	var ici: String = _pt("s_" + nom, Vector3(pos.x, sol.hauteur(pos.x, pos.z) + 0.05, pos.z))
	_link(ici, voisin)
	spots[nom] = {"pos": pos, "face": face.normalized() if face.length() > 0.01 else Vector3(0, 0, 1), "pose": pose, "node": ici}


func _proche(p: Vector3) -> String:
	var best: String = ""
	var bd: float = INF
	for k in points:
		var d: float = (points[k] as Vector3).distance_to(p)
		if d < bd:
			bd = d
			best = str(k)
	return best


# =================================================================== les matières, les maillages

func _outil(cle: String) -> SurfaceTool:
	if not _st.has(cle):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_st[cle] = st
	return _st[cle]


func _matieres() -> void:
	_mats = {
		"neige": Decor._mat(Color(1, 1, 1), 0.92),
		"glace": Decor._mat(Color(1, 1, 1), 0.12, Color(0.35, 0.6, 0.8), 0.12),
		"sombre": Decor._mat(Color(1, 1, 1), 0.7),
		"couleur": Decor._mat(Color(1, 1, 1), 0.6),
		"lueur": Decor._mat(Color(1, 1, 1), 0.4, Color(1.0, 0.8, 0.45), 1.3),
		"feu": Decor._mat(Color(1.0, 0.55, 0.15), 0.5, Color(1.0, 0.45, 0.1), 2.2),
		"soleil": Decor._mat(Color(1.0, 0.8, 0.05), 0.45, Color(1.0, 0.72, 0.0), 1.1),
	}
	# V253 : la grille de la Glacière, à part (elle s'ouvre) : la même glace
	_mats["grille"] = _mats["glace"]
	_nuit_mats = [[_mats["lueur"], 1.3], [_mats["feu"], 2.2], [_mats["soleil"], 1.1]]


func _disque(cle: String, c: Vector3, r: float, col: Color, n: int = 14) -> void:
	var st: SurfaceTool = _outil(cle)
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		for v in [c, c + Vector3(cos(a1) * r, 0, sin(a1) * r), c + Vector3(cos(a0) * r, 0, sin(a0) * r)]:
			st.set_color(col)
			st.add_vertex(v)


## Un rond debout (une porte, un hublot, un haut-parleur), face à « n ».
func _rond(cle: String, c: Vector3, n: Vector3, r: float, col: Color, etire: float = 1.0) -> void:
	var st: SurfaceTool = _outil(cle)
	n = n.normalized()
	var x: Vector3 = n.cross(Vector3.UP).normalized()
	for i in range(12):
		var a0: float = TAU * i / 12.0
		var a1: float = TAU * (i + 1) / 12.0
		for v in [c, c + x * cos(a0) * r + Vector3.UP * sin(a0) * r * etire, c + x * cos(a1) * r + Vector3.UP * sin(a1) * r * etire]:
			st.set_color(col)
			st.add_vertex(v)


## Une boîte posée (centre, taille), tournée de « tour » autour de la verticale.
func _boite(cle: String, c: Vector3, t: Vector3, col: Color, tour: float = 0.0) -> void:
	var st: SurfaceTool = _outil(cle)
	var b := Basis(Vector3.UP, tour)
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
			st.add_vertex(c + b * (q[i] as Vector3))


func _collision_cylindre(p: Vector3, r: float, h: float) -> void:
	var b := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var cy := CylinderShape3D.new()
	cy.radius = r
	cy.height = h
	cs.shape = cy
	b.add_child(cs)
	add_child(b)
	b.position = p + Vector3.UP * h * 0.5


func _collision_boite(c: Vector3, t: Vector3) -> void:
	var b := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = t
	cs.shape = bx
	b.add_child(cs)
	add_child(b)
	b.position = c


func _lampe(p: Vector3, col: Color, portee: float, energie: float) -> void:
	var l := OmniLight3D.new()
	l.light_color = col
	l.omni_range = portee
	l.light_energy = 0.0
	l.shadow_enabled = false
	l.visible = false
	add_child(l)
	l.position = p
	_lampes.append([l, energie])


# =================================================================== la ville

## V227 : la ville se construit en plusieurs fois (une par image, derrière l'éclair du saut) : chaque appel
## fait un morceau ; vrai quand tout est fini.
var _etape: int = 0


func construire_etape(s: Node) -> bool:
	if construite:
		return true
	match _etape:
		0:
			sol = s
			centre = Vector3(sol.centre.x + LOCAL.x, 0.0, sol.centre.z + LOCAL.z)
			centre.y = sol.hauteur(centre.x, centre.z)
			_matieres()
			_petit_soleil()
			_place()
			_scene()
			_bar()
			_marche()
		1:
			_igloos()
			_peche()
			_allee()
			_quete()
		2:
			_boutiques()
			_reserves()
		3:
			_rempart()
			_chemins()
		4:
			_decor_v227()
		5:
			# V252 : le quartier de la Glacière, à l'ouest, hors du vieux rempart (après le décor de la
			# V227 : il reste où il était)
			Glaciere.etape(self, 0)
		6, 7, 8, 9:
			Glaciere.etape(self, _etape - 5)
		_:
			for cle in _st:
				var st: SurfaceTool = _st[cle]
				st.generate_normals()
				var mi := MeshInstance3D.new()
				mi.name = "Pogo_" + str(cle)
				mi.mesh = st.commit()
				mi.material_override = _mats[cle]
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cle in ["neige", "glace", "sombre", "couleur", "grille"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.visibility_range_end = 1100.0
				add_child(mi)
				if cle == "grille":
					glaciere["grille_mi"] = mi
			_st.clear()
			construite = true
	_etape += 1
	return construite


func construire(s: Node) -> void:
	while not construire_etape(s):
		pass


## Le Petit Soleil : une boule jaune qui sourit, en haut de sa colonne de glace.
func _petit_soleil() -> void:
	var p: Vector3 = W(0, 0, -0.2)
	Decor._tige(_outil("glace"), 1.5, 0.9, 8.0, Vector3.ZERO, 10, Color(0.7, 0.88, 1.0), p)
	for k in range(6):
		var a: float = TAU * k / 6.0
		Decor._tige(_outil("glace"), 0.5, 0.0, 2.2 + float(k % 2) * 0.9, Vector3(cos(a) * 0.5, 0, sin(a) * 0.5), 5, Color(0.8, 0.93, 1.0), p + Vector3(cos(a) * 1.7, 0, sin(a) * 1.7))
	var c: Vector3 = p + Vector3(0, 10.4, 0)
	Decor._boule(_outil("soleil"), c, Vector3(2.8, 2.8, 2.8), 20, Color(1, 1, 1))
	# son visage, tourné vers la porte de la ville (le sud) : deux yeux, un sourire
	var noir := Color(0.08, 0.05, 0.02)
	for sx in [-1.0, 1.0]:
		var d := Vector3(sx * 0.3, 0.22, 0.0)
		d.z = sqrt(1.0 - d.x * d.x - d.y * d.y)
		_rond("sombre", c + d * 2.83, d, 0.26, noir, 1.9)
	for i in range(13):
		var x: float = -0.44 + i * 0.88 / 12.0
		var y: float = -0.3 - 0.2 * (1.0 - pow(x / 0.44, 2.0)) + 0.08
		var d2 := Vector3(x, y, 0.0)
		d2.z = sqrt(1.0 - d2.x * d2.x - d2.y * d2.y)
		_rond("sombre", c + d2 * 2.83, d2, 0.16, noir)
	_collision_cylindre(p, 1.6, 8.0)
	objets["petit_soleil"] = p + Vector3(0, 0.3, 2.4)
	var lum := OmniLight3D.new()
	lum.light_color = Color(1.0, 0.82, 0.45)
	lum.omni_range = 46.0
	lum.light_energy = 1.4
	lum.shadow_enabled = false
	add_child(lum)
	lum.position = c + Vector3(0, -3.2, 0)


func _place() -> void:
	# le sol de la ville : de la glace vive, bleue, balayée par les habitants (elle tranche sur la neige)
	_disque("glace", W(0, 0, 0.05), 72.0, Color(0.5, 0.7, 0.88), 40)
	_disque("glace", W(0, 0, 0.07), 21.0, Color(0.42, 0.62, 0.84), 28)
	# la place : des dalles de glace claire en rond
	for k in range(40):
		var a: float = k * 0.71
		var r: float = 5.0 + k * 0.42
		_disque("glace", W(cos(a) * r, sin(a) * r, 0.1), 1.0 + float(k % 3) * 0.3, Color(0.8, 0.92, 1.0).darkened(float(k % 4) * 0.04))
	var noms: Array = []
	for k in range(8):
		var a2: float = TAU * k / 8.0
		noms.append(_pt("place_%d" % k, W(cos(a2) * 15.0, sin(a2) * 15.0, 0.05)))
	for k in range(8):
		_link(noms[k], noms[(k + 1) % 8])
	# trois bancs : un bloc de glace, une peau dessus ; on s'y chauffe face au Petit Soleil
	for k in range(3):
		var a3: float = 0.75 + k * 0.82
		var b: Vector3 = W(cos(a3) * 8.5, sin(a3) * 8.5)
		var tour: float = -a3 + PI * 0.5
		_boite("glace", b + Vector3(0, 0.2, 0), Vector3(2.2, 0.4, 0.7), Color(0.75, 0.9, 1.0), tour)
		_boite("couleur", b + Vector3(0, 0.42, 0), Vector3(1.9, 0.06, 0.6), [Color(0.6, 0.15, 0.15), Color(0.2, 0.3, 0.6), Color(0.5, 0.35, 0.2)][k], tour)
		_spot("place_banc_%d" % (k + 1), b + Vector3(0, 0.05, 0), centre - b, "assis")
	_spot("soleil_1", W(-3.2, 4.2), Vector3(3.2, 0, -4.2), "observer")
	_spot("soleil_2", W(4.4, 2.6), Vector3(-4.4, 0, -2.6), "bras_croises")
	_spot("soleil_3", W(0.6, 5.4), Vector3(-0.6, 0, -5.4), "debout")


## La Scène, au nord : une estrade de glace, un mur d'amplis, la batterie ; devant, la fosse.
func _scene() -> void:
	var sp: Vector3 = W(0.0, -46.0)
	var haut: float = 0.9
	_boite("glace", sp + Vector3(0, haut * 0.5, 0), Vector3(15.0, haut, 8.0), Color(0.68, 0.85, 0.98))
	_collision_boite(sp + Vector3(0, haut * 0.5, 0), Vector3(15.0, haut, 8.0))
	# le mur d'amplis
	for i in range(5):
		for j in range(2):
			var q: Vector3 = sp + Vector3(-5.6 + i * 2.8, haut + 0.9 + j * 1.8, -3.2)
			_boite("sombre", q, Vector3(2.6, 1.7, 1.1), Color(0.07, 0.07, 0.08))
			for sx in [-0.6, 0.6]:
				_rond("sombre", q + Vector3(sx, 0, 0.56), Vector3(0, 0, 1), 0.5, Color(0.2, 0.2, 0.22))
				_rond("sombre", q + Vector3(sx, 0, 0.57), Vector3(0, 0, 1), 0.2, Color(0.04, 0.04, 0.05))
	# deux pics de glace de chaque côté, des projecteurs au bout
	for sx2 in [-1.0, 1.0]:
		Decor._tige(_outil("glace"), 0.9, 0.0, 9.0, Vector3(sx2 * -1.2, 0, 0.6), 6, Color(0.75, 0.9, 1.0), sp + Vector3(sx2 * 8.6, 0, -2.0))
		Decor._boule(_outil("lueur"), sp + Vector3(sx2 * 7.0, 5.2, 0.4), Vector3(0.35, 0.35, 0.35), 8, [Color(1.0, 0.3, 0.5), Color(0.3, 0.7, 1.0)][0 if sx2 < 0.0 else 1])
		_lampe(sp + Vector3(sx2 * 5.0, 4.6, 1.5), [Color(1.0, 0.3, 0.5), Color(0.3, 0.7, 1.0)][0 if sx2 < 0.0 else 1], 16.0, 2.2)
	# la batterie
	var bp: Vector3 = sp + Vector3(0, haut, -1.2)
	Decor._tige(_outil("couleur"), 0.55, 0.55, 0.5, Vector3.ZERO, 12, Color(0.85, 0.12, 0.15), bp + Vector3(0, 0.25, 0.9))
	for sx3 in [-1.0, 1.0]:
		Decor._tige(_outil("couleur"), 0.3, 0.3, 0.32, Vector3.ZERO, 10, Color(0.85, 0.12, 0.15), bp + Vector3(sx3 * 0.75, 0.55, 0.55))
		Decor._tige(_outil("sombre"), 0.02, 0.02, 1.25, Vector3.ZERO, 4, Color(0.6, 0.6, 0.62), bp + Vector3(sx3 * 1.15, 0, 0.2))
		_disque("lueur", bp + Vector3(sx3 * 1.15, 1.26, 0.2), 0.34, Color(0.9, 0.75, 0.3), 10)
	Decor._tige(_outil("sombre"), 0.26, 0.26, 0.48, Vector3.ZERO, 8, Color(0.1, 0.1, 0.12), bp + Vector3(0, 0, -0.1))
	_pt("scene", W(0.0, -39.5, 0.05))
	_link("scene", "place_6")
	_link("scene", "place_5")
	_link("scene", "place_7")
	_spot("halle_scene_1", sp + Vector3(0, haut, 2.6), Vector3(0, 0, 1), "chanter", "scene")
	_spot("halle_scene_2", sp + Vector3(-4.0, haut, 1.8), Vector3(0.2, 0, 1), "guitare", "scene")
	_spot("halle_scene_3", sp + Vector3(4.0, haut, 1.8), Vector3(-0.2, 0, 1), "basse", "scene")
	_spot("halle_scene_4", bp + Vector3(0, 0.0, -0.1), Vector3(0, 0, 1), "batterie", "scene")
	objets["scene"] = sp + Vector3(0, haut, 2.0)
	# la fosse : cinq places où l'on saute
	for k in range(5):
		var f: Vector3 = W(-4.0 + k * 2.0, -37.0 + float(k % 2) * 1.8)
		_spot("fosse_%d" % (k + 1), f, Vector3(0, 0, -1), "pogo", "scene")
	_spot("scene_regarde", W(6.5, -34.0), Vector3(-0.3, 0, -1), "bras_croises", "scene")


## Un igloo : un dôme de neige, un tunnel d'entrée, une crête de glaçons peinte. Rend le seuil.
func _igloo(p: Vector3, face: Vector3, r: float, crete: Color, lueur: Color) -> Vector3:
	face.y = 0.0
	face = face.normalized()
	var cote: Vector3 = face.cross(Vector3.UP).normalized()
	Decor._boule(_outil("neige"), p + Vector3(0, -0.1, 0), Vector3(r, r * 0.95, r), 16, Color(0.86, 0.9, 0.97), 0.0)
	# un rang de blocs de glace au pied
	for j in range(14):
		var ab: float = TAU * j / 14.0
		_boite("glace", p + Vector3(cos(ab) * r * 1.0, 0.3, sin(ab) * r * 1.0), Vector3(0.7, 0.6, r * 0.46), Color(0.6, 0.78, 0.93), -ab)
	# le tunnel
	var t: Vector3 = p + face * (r * 0.95)
	Decor._boule(_outil("neige"), t + Vector3(0, -0.1, 0), Vector3(1.5, 1.75, 1.5) + Vector3(absf(face.x), 0, absf(face.z)) * 0.9, 12, Color(0.8, 0.86, 0.95), 0.0)
	var porte: Vector3 = t + face * 1.9
	_rond("sombre", porte + Vector3(0, 0.95, 0) + face * 0.42, face, 0.72, Color(0.1, 0.07, 0.05), 1.3)
	# un hublot de chaque côté, qui luit ; un petit soleil peint au-dessus de la porte
	for s in [-1.0, 1.0]:
		var dir: Vector3 = (face * 0.55 + cote * s * 0.83).normalized()
		var q: Vector3 = p + dir * r * 0.93 + Vector3(0, r * 0.36, 0)
		_rond("lueur", q + dir * 0.08, (dir + Vector3(0, 0.4, 0)).normalized(), 0.42, lueur)
	_rond("lueur", t + face * 1.72 + Vector3(0, 1.95, 0), (face + Vector3(0, 0.6, 0)).normalized(), 0.3, Color(1.0, 0.8, 0.1))
	# la crête : des glaçons en rang sur le toit, de l'avant vers l'arrière
	for k in range(7):
		var u: float = -0.75 + k * 0.25
		var pos: Vector3 = p + face * (-u * r * 0.85) + Vector3(0, r * 0.95 * sqrt(maxf(0.0, 1.0 - u * u * 0.72)) - 0.3, 0)
		var h: float = (2.3 - absf(u) * 1.0) * (r / 4.0)
		Decor._tige(_outil("couleur"), 0.42 * (r / 4.0), 0.0, h, face * (-0.25 * h), 5, crete.lerp(Color(1, 1, 1), 0.15 * float(k % 2)), pos)
	_collision_cylindre(p, r * 0.96, 3.0)
	_lampe(porte + face * 1.4 + Vector3(0, 2.2, 0), lueur.lerp(Color(1, 1, 1), 0.3), 11.0, 1.3)
	return porte + face * 1.5


func _igloos() -> void:
	var angles: Array = [-0.95, -0.47, 0.47, 0.95, PI - 0.92, PI - 0.46, PI, PI + 0.46, PI + 0.92]
	var lueurs: Array = [Color(1.0, 0.8, 0.45), Color(1.0, 0.6, 0.35), Color(1.0, 0.9, 0.6)]
	for k in range(PROPRIETAIRES.size()):
		var a: float = angles[k]
		var r: float = 54.0 + float(k % 2) * 7.0
		var p: Vector3 = W(cos(a) * r, sin(a) * r)
		var face: Vector3 = centre - p
		var taille: float = 3.7 + float((k * 5) % 4) * 0.3
		var seuil: Vector3 = _igloo(p, face, taille, CRETES[k], lueurs[k % 3])
		seuil.y = sol.hauteur(seuil.x, seuil.z) + 0.05
		var nom: String = "porte_" + str(PROPRIETAIRES[k])
		doors[nom] = _pt(nom, seuil)
		maisons.append({"nom": nom, "pos": p, "face": face.normalized()})
		var rue: String = _pt("rue_%d" % k, W(cos(a) * 30.0, sin(a) * 30.0, 0.05))
		_link(nom, rue)
		var meilleur: String = ""
		var bd: float = INF
		for j in range(8):
			var d: float = (points["place_%d" % j] as Vector3).distance_to(points[rue])
			if d < bd:
				bd = d
				meilleur = "place_%d" % j
		_link(rue, meilleur)
		if k > 0 and k != 4:
			_link(rue, "rue_%d" % (k - 1))
		_spot("rue_spot_%d" % k, (points[rue] as Vector3) + Vector3(1.2, 0, 0.8), centre - (points[rue] as Vector3), "debout", rue)


## Un brasero : un bidon, des braises ; la nuit il éclaire.
func _brasero(p: Vector3) -> void:
	p.y = sol.hauteur(p.x, p.z)
	Decor._tige(_outil("sombre"), 0.36, 0.4, 0.95, Vector3.ZERO, 9, Color(0.16, 0.13, 0.12), p + Vector3(0, -0.05, 0))
	Decor._boule(_outil("feu"), p + Vector3(0, 0.98, 0), Vector3(0.33, 0.24, 0.33), 8, Color(1, 1, 1))
	Decor._tige(_outil("feu"), 0.2, 0.0, 0.7, Vector3(0.06, 0, 0.03), 5, Color(1, 1, 1), p + Vector3(0, 1.0, 0))
	_lampe(p + Vector3(0, 1.7, 0), Color(1.0, 0.6, 0.3), 13.0, 1.6)


## « Le Glaçon Pilé », à l'est : le plus gros igloo, son comptoir de glace dehors, trois tabourets.
func _bar() -> void:
	var p: Vector3 = W(38.0, 0.0)
	var face: Vector3 = (centre - p).normalized()
	var seuil: Vector3 = _igloo(p, face, 5.6, Color(0.2, 0.75, 0.95), Color(1.0, 0.75, 0.4))
	seuil.y = sol.hauteur(seuil.x, seuil.z) + 0.05
	_pt("bar", seuil + face * 2.0)
	_link("bar", "place_0")
	_link("bar", "place_1")
	_link("bar", "place_7")
	objets["bar"] = seuil
	portes_v227.append({"door": seuil, "out": face, "metier": "cafe", "proprio": "blizzard", "nom": "au Glaçon Pilé", "enseigne": "Le Glaçon Pilé"})
	var cote: Vector3 = face.cross(Vector3.UP).normalized()
	var cp: Vector3 = seuil + cote * 5.2 + face * 0.6
	var tour: float = atan2(cote.x, cote.z) + PI * 0.5
	_boite("glace", cp + Vector3(0, 0.55, 0), Vector3(0.8, 1.1, 3.6), Color(0.7, 0.88, 1.0), tour)
	for j in range(4):
		Decor._tige(_outil("lueur"), 0.08, 0.06, 0.3, Vector3.ZERO, 6, [Color(0.4, 0.9, 1.0), Color(1.0, 0.5, 0.6), Color(0.6, 1.0, 0.5), Color(1.0, 0.85, 0.4)][j], cp + cote * (-1.2 + j * 0.8) + Vector3(0, 1.1, 0))
	_spot("bar_comptoir", cp - face * 1.0, face, "comptoir", "bar")
	objets["bar_comptoir"] = cp
	for k in range(3):
		var tp: Vector3 = cp + face * 1.25 + cote * (-1.3 + k * 1.3)
		tp.y = sol.hauteur(tp.x, tp.z)
		Decor._tige(_outil("glace"), 0.3, 0.26, 0.5, Vector3.ZERO, 7, Color(0.8, 0.92, 1.0), tp + Vector3(0, -0.05, 0))
		_spot("bar_tabouret_%d" % (k + 1), tp + Vector3(0, 0.08, 0), -face, "assis", "bar")
	_brasero(cp + face * 3.4 + cote * 2.6)


## Le marché, à l'ouest : trois étals de glace sous des toiles de couleur.
func _marche() -> void:
	var mp: String = _pt("marche", W(-27.0, 4.0, 0.05))
	_link("marche", "place_4")
	_link("marche", "place_3")
	_link("marche", "place_5")
	objets["marche"] = points[mp]
	var cols: Array = [Color(0.8, 0.15, 0.2), Color(0.2, 0.45, 0.85), Color(0.95, 0.75, 0.1)]
	for k in range(3):
		var a: float = PI - 0.36 + k * 0.36
		var p: Vector3 = W(cos(a) * 36.0, sin(a) * 36.0 + 4.0)
		var face: Vector3 = (centre - p).normalized()
		var cote: Vector3 = face.cross(Vector3.UP).normalized()
		var tour: float = atan2(cote.x, cote.z) + PI * 0.5
		_boite("glace", p + Vector3(0, 0.5, 0), Vector3(0.9, 1.0, 2.8), Color(0.72, 0.88, 1.0), tour)
		# la toile, sur quatre piquets
		for sa in [-1.0, 1.0]:
			for sb in [-1.0, 1.0]:
				Decor._tige(_outil("sombre"), 0.05, 0.05, 2.7, Vector3.ZERO, 4, Color(0.25, 0.2, 0.18), p + cote * sa * 1.6 + face * (sb * 1.2 - 0.6) + Vector3(0, -0.1, 0))
		_boite("couleur", p - face * 0.6 + Vector3(0, 2.65, 0), Vector3(2.8, 0.08, 3.5), cols[k], tour)
		for j in range(4):
			var q: Vector3 = p + cote * (-0.9 + j * 0.6) + Vector3(0, 1.08, 0)
			if k == 0:
				Decor._tige(_outil("sombre"), 0.07, 0.0, 0.22, Vector3.ZERO, 5, Color(0.75, 0.76, 0.8), q + Vector3(0, -0.06, 0))
			elif k == 1:
				Decor._boule(_outil("couleur"), q + Vector3(0, 0.06, 0), Vector3(0.2, 0.17, 0.2), 8, [Color(0.85, 0.2, 0.2), Color(0.2, 0.5, 0.9), Color(0.95, 0.4, 0.7), Color(0.2, 0.7, 0.4)][j], 0.0)
			else:
				Decor._boule(_outil("glace"), q + Vector3(0, 0.03, 0), Vector3(0.3, 0.07, 0.11), 6, Color(0.55, 0.7, 0.85))
		_spot("marche_etal_%d" % (k + 1), p - face * 1.1, face, "comptoir", "marche")
		_spot("marche_client_%d" % (k + 1), p + face * 1.5, -face, "observer", "marche")
		objets["etal_%d" % (k + 1)] = p
	_brasero(W(-29.0, 9.5))


## Les trous de pêche, au sud-ouest : un rond d'eau noire dans la glace, un tabouret.
func _peche() -> void:
	_pt("peche", W(-22.0, 33.0, 0.05))
	_link("peche", "place_3")
	_link("peche", "place_2")
	for k in range(2):
		var hp: Vector3 = W(-27.0 - k * 7.0, 40.0 + k * 5.0)
		_disque("sombre", hp + Vector3(0, 0.03, 0), 1.25, Color(0.03, 0.08, 0.14), 14)
		for j in range(9):
			var a: float = TAU * j / 9.0
			_boite("glace", hp + Vector3(cos(a) * 1.45, 0.12, sin(a) * 1.45), Vector3(0.5, 0.26, 0.42), Color(0.8, 0.92, 1.0), -a)
		Decor._tige(_outil("glace"), 0.28, 0.25, 0.45, Vector3.ZERO, 7, Color(0.8, 0.92, 1.0), hp + Vector3(2.3, -0.05, 0.4))
		_spot("peche_%d" % (k + 1), hp + Vector3(1.95, 0, 0.3), Vector3(-1, 0, -0.15), "pecher", "peche")
		objets["trou_%d" % (k + 1)] = hp


## L'allée des braseros, de la place à la porte de la ville (au sud, du côté du cratère).
func _allee() -> void:
	var prec: String = "place_2"
	for k in range(5):
		var z: float = 27.0 + k * 15.0
		var nom: String = _pt("allee_%d" % k, W(sin(k * 0.8) * 2.5, z, 0.05))
		_link(prec, nom)
		prec = nom
		if k % 2 == 0:
			for s in [-1.0, 1.0]:
				_brasero(W(sin(k * 0.8) * 2.5 + s * 3.6, z + 3.0))
	# la porte : deux grands pics de glace qui se croisent
	var tp: Vector3 = W(0.0, 100.0)
	for s2 in [-1.0, 1.0]:
		Decor._tige(_outil("glace"), 1.3, 0.0, 12.0, Vector3(s2 * -5.4, 0, 0), 6, Color(0.72, 0.9, 1.0), tp + Vector3(s2 * 4.6, -0.3, 0))
		Decor._tige(_outil("glace"), 0.7, 0.0, 4.5, Vector3(s2 * 1.2, 0, 0.5), 5, Color(0.82, 0.94, 1.0), tp + Vector3(s2 * 6.0, -0.3, 0.8))
		_collision_cylindre(tp + Vector3(s2 * 4.6, 0, 0), 1.1, 4.0)
	# le petit soleil de la porte
	Decor._boule(_outil("soleil"), tp + Vector3(0, 6.6, 0), Vector3(0.8, 0.8, 0.8), 12, Color(1, 1, 1))
	objets["entree"] = tp + Vector3(0, 0.1, 3.0)
	_spot("entree", tp + Vector3(3.0, 0, -2.0), Vector3(0, 0, 1), "debout", "allee_4")
	_spot("entree_2", tp + Vector3(-3.0, 0, -4.5), Vector3(0.3, 0, 1), "observer", "allee_4")



# =================================================================== V227 : une ville plus fournie

## Un igloo de plus à l'angle « a », à « r » du Petit Soleil : rend [le seuil, la direction de la rue, le pied].
func _igloo_a(a: float, r: float, rayon: float, crete: Color, lueur: Color) -> Array:
	var p: Vector3 = W(cos(a) * r, sin(a) * r)
	var face: Vector3 = centre - p
	face.y = 0.0
	face = face.normalized()
	var seuil: Vector3 = _igloo(p, face, rayon, crete, lueur)
	seuil.y = sol.hauteur(seuil.x, seuil.z) + 0.05
	return [seuil, face, p]


## Une enseigne plantée dans la neige : un mât noir, une planche de couleur, son dessin (0 un bonnet,
## 1 un clou, 2 une guitare, 3 un poisson).
func _enseigne(seuil: Vector3, face: Vector3, col: Color, dessin: int) -> void:
	var cote: Vector3 = face.cross(Vector3.UP).normalized()
	var pied: Vector3 = seuil + cote * 2.4 + face * 0.3
	pied.y = sol.hauteur(pied.x, pied.z)
	Decor._tige(_outil("sombre"), 0.08, 0.06, 3.6, Vector3.ZERO, 5, Color(0.12, 0.12, 0.14), pied + Vector3(0, -0.2, 0))
	var c: Vector3 = pied + Vector3(0, 3.0, 0)
	var tour: float = atan2(cote.x, cote.z) + PI * 0.5
	_boite("couleur", c, Vector3(0.1, 0.95, 1.5), col, tour)
	for s in [-1.0, 1.0]:
		var q: Vector3 = c + face * s * 0.07
		match dessin:
			0:
				Decor._boule(_outil("couleur"), q + Vector3(0, -0.1, 0), Vector3(0.3, 0.32, 0.05), 8, Color(0.95, 0.9, 0.2), 0.0)
				Decor._boule(_outil("neige"), q + Vector3(0, 0.26, 0), Vector3(0.1, 0.1, 0.05), 6, Color(1, 1, 1))
			1:
				Decor._tige(_outil("sombre"), 0.07, 0.0, 0.6, Vector3.ZERO, 5, Color(0.8, 0.82, 0.86), q + Vector3(0, -0.3, 0))
				_rond("sombre", q + Vector3(0, -0.3, 0) + face * s * 0.01, face * s, 0.16, Color(0.8, 0.82, 0.86))
			2:
				Decor._boule(_outil("couleur"), q + Vector3(0, -0.14, 0), Vector3(0.26, 0.22, 0.05), 8, Color(0.9, 0.15, 0.2))
				_boite("sombre", q + Vector3(0, 0.2, 0), Vector3(0.03, 0.5, 0.08), Color(0.1, 0.1, 0.12), tour)
			_:
				Decor._boule(_outil("glace"), q, Vector3(0.36, 0.17, 0.05), 8, Color(0.5, 0.7, 0.9))
	# un petit soleil au bout du mât
	Decor._boule(_outil("soleil"), pied + Vector3(0, 3.75, 0), Vector3(0.2, 0.2, 0.2), 8, Color(1, 1, 1))


func _boutiques() -> void:
	# quatre boutiques de plus, sur un second rang d'igloos, plus près de la place
	var liste: Array = [
		[0.72, Color(0.95, 0.85, 0.2), 0, "chapelier", "bise", "aux Bonnets de Bise", "Les Bonnets de Bise", "bonnets"],
		[-0.72, Color(0.95, 0.5, 0.1), 1, "forge", "rivette", "à la Clouterie de Rivette", "La Clouterie de Rivette", "clouterie"],
		[3.86, Color(0.9, 0.15, 0.2), 2, "atelier", "riff", "au local des Engelures", "Le local des Engelures", "local"],
		[1.25, Color(0.2, 0.5, 1.0), 3, "poissonnerie", "frimas", "à la Poissonnerie de Frimas", "La Poissonnerie de Frimas", "poissonnerie"],
	]
	for e in liste:
		var b: Array = _igloo_a(float(e[0]), 43.0, 4.9, e[1], Color(1.0, 0.8, 0.5))
		_enseigne(b[0], b[1], e[1], int(e[2]))
		portes_v227.append({"door": b[0], "out": b[1], "metier": str(e[3]), "proprio": str(e[4]), "nom": str(e[5]), "enseigne": str(e[6]), "pied": b[2], "rayon": 4.9})
		objets[str(e[7])] = b[0]


func _reserves() -> void:
	# cinq petits igloos derrière les autres : les réserves (le bois, le poisson séché, les vieux amplis)
	var angles: Array = [0.0, 1.25, 2.45, -1.25, -1.9]
	for k in range(angles.size()):
		var b: Array = _igloo_a(float(angles[k]), 76.0, 2.8, Color(0.6, 0.78, 0.93), Color(1.0, 0.85, 0.6))
		portes_v227.append({"door": b[0], "out": b[1], "remise": true, "entrer": "E : entrer dans la réserve", "pied": b[2], "rayon": 2.8})
	objets["reserve"] = (portes_v227[portes_v227.size() - 1] as Dictionary)["door"]


## Le rempart : un mur de blocs de neige et de pics de glace tout autour, ouvert au sud sur la porte.
func _rempart() -> void:
	var n: int = 96
	for k in range(n):
		var a: float = TAU * k / n
		if absf(wrapf(a - PI * 0.5, -PI, PI)) < 0.085:
			continue
		# V252 : la Porte des Tailleurs, à l'ouest (le quartier de la Glacière)
		if absf(wrapf(a - PI, -PI, PI)) < 0.09:
			continue
		var p: Vector3 = W(cos(a) * 99.0, sin(a) * 99.0)
		var h: float = 1.5 + absf(sin(k * 1.7)) * 0.7
		_boite("neige", p + Vector3(0, h * 0.5 - 0.2, 0), Vector3(1.6, h, 6.7), Color(0.88, 0.92, 0.98).darkened(float(k % 3) * 0.04), -a)
		if k % 3 == 0:
			Decor._tige(_outil("glace"), 0.6, 0.0, 3.4 + absf(sin(k * 2.3)) * 2.4, Vector3(cos(a) * 0.8, 0, sin(a) * 0.8), 5, Color(0.72, 0.9, 1.0), p + Vector3(0, h - 0.4, 0))
		if k % 8 == 4:
			# un fanion planté sur le mur
			Decor._tige(_outil("sombre"), 0.05, 0.04, 3.2, Vector3.ZERO, 4, Color(0.12, 0.12, 0.14), p + Vector3(0, h - 0.3, 0))
			_boite("couleur", p + Vector3(-sin(a) * 0.55, h + 2.5, cos(a) * 0.55), Vector3(0.05, 0.7, 1.1), CRETES[(k / 8) % CRETES.size()], -a)


## Un chemin de neige tassée de a à b : des plaques bleutées.
func _chemin(a: Vector3, b: Vector3, large: float = 1.0) -> void:
	var n: int = maxi(1, int(Vector2(a.x - b.x, a.z - b.z).length() / 1.5))
	for i in range(n + 1):
		var q: Vector3 = a.lerp(b, float(i) / n)
		q += Vector3(sin(i * 2.3) * 0.2, 0, cos(i * 1.7) * 0.2)
		q.y = sol.hauteur(q.x, q.z) + 0.04
		_disque("neige", q, large * (0.9 + 0.2 * sin(i * 1.3)), Color(0.74, 0.82, 0.94).darkened(float(i % 3) * 0.03), 8)


func _place_proche(p: Vector3) -> String:
	var best: String = "place_0"
	var bd: float = INF
	for j in range(8):
		if not points.has("place_%d" % j):
			continue
		var d: float = (points["place_%d" % j] as Vector3).distance_to(p)
		if d < bd:
			bd = d
			best = "place_%d" % j
	return best


func _chemins() -> void:
	for k in range(PROPRIETAIRES.size()):
		_chemin(points["porte_" + str(PROPRIETAIRES[k])], points["rue_%d" % k])
		_chemin(points["rue_%d" % k], points[_place_proche(points["rue_%d" % k])])
	for e in portes_v227:
		var d: Vector3 = e["door"]
		if not bool((e as Dictionary).get("remise", false)):
			_chemin(d, points[_place_proche(d)])
	var prec: Vector3 = points["place_2"]
	for k in range(5):
		_chemin(prec, points["allee_%d" % k], 1.5)
		prec = points["allee_%d" % k]
	_chemin(prec, objets["entree"], 1.5)
	_chemin(points["place_6"], points["scene"], 1.3)
	_chemin(points["place_3"], points["peche"])
	_chemin(points["peche"], objets["trou_1"])
	_chemin(points["peche"], objets["trou_2"])


## Un bonhomme de neige à crête : trois boules, deux yeux de charbon, la crête de sa couleur.
func _bonhomme(p: Vector3, vers: Vector3, crete: Color) -> void:
	p.y = sol.hauteur(p.x, p.z)
	vers.y = 0.0
	vers = vers.normalized()
	var cote: Vector3 = vers.cross(Vector3.UP).normalized()
	Decor._boule(_outil("neige"), p + Vector3(0, 0.5, 0), Vector3(0.62, 0.58, 0.62), 10, Color(0.95, 0.97, 1.0))
	Decor._boule(_outil("neige"), p + Vector3(0, 1.3, 0), Vector3(0.45, 0.42, 0.45), 10, Color(0.95, 0.97, 1.0))
	Decor._boule(_outil("soleil"), p + Vector3(0, 1.95, 0), Vector3(0.34, 0.34, 0.34), 10, Color(1, 1, 1))
	for s in [-1.0, 1.0]:
		Decor._boule(_outil("sombre"), p + Vector3(0, 2.0, 0) + vers * 0.3 + cote * s * 0.12, Vector3(0.05, 0.07, 0.04), 5, Color(0.05, 0.05, 0.06))
		Decor._tige(_outil("sombre"), 0.03, 0.02, 0.7, cote * s * 0.5, 4, Color(0.25, 0.18, 0.12), p + Vector3(0, 1.3, 0) + cote * s * 0.4)
	for k in range(5):
		var u: float = -0.5 + k * 0.25
		Decor._tige(_outil("couleur"), 0.07, 0.0, 0.38 - absf(u) * 0.25, Vector3.ZERO, 4, crete, p + Vector3(0, 2.2 + sqrt(maxf(0.0, 0.25 - u * u)) * 0.2, 0) - vers * u * 0.5)


## Une luge chargée de bûches.
func _luge(p: Vector3, tour: float) -> void:
	p.y = sol.hauteur(p.x, p.z)
	var b := Basis(Vector3.UP, tour)
	for s in [-1.0, 1.0]:
		_boite("sombre", p + b * Vector3(0, 0.12, s * 0.35), Vector3(2.0, 0.08, 0.08), Color(0.3, 0.2, 0.14), tour)
	_boite("sombre", p + Vector3(0, 0.3, 0), Vector3(1.6, 0.08, 0.8), Color(0.42, 0.28, 0.18), tour)
	for j in range(4):
		_boite("sombre", p + b * Vector3(-0.5 + (j % 2) * 0.9, 0.5 + (j / 2) * 0.28, 0), Vector3(0.26, 0.26, 0.9), Color(0.4, 0.26, 0.16).darkened(0.1 * (j % 2)), tour)


## Une guirlande de lampions entre deux toits.
func _guirlande(q0: Vector3, q1: Vector3, creux: float) -> void:
	for j in range(1, 9):
		var f: float = j / 9.0
		var m: Vector3 = q0.lerp(q1, f) - Vector3(0, sin(f * PI) * creux, 0)
		Decor._boule(_outil("lueur"), m, Vector3(0.16, 0.2, 0.16), 5, [Color(1.0, 0.8, 0.3), Color(1.0, 0.4, 0.4), Color(0.4, 0.8, 1.0), Color(0.5, 1.0, 0.5)][j % 4])
		var m2: Vector3 = q0.lerp(q1, (j - 1) / 9.0) - Vector3(0, sin((j - 1) / 9.0 * PI) * creux, 0)
		Decor._tige(_outil("sombre"), 0.02, 0.02, m.distance_to(m2), (m - m2) - Vector3(0, m.distance_to(m2), 0), 3, Color(0.1, 0.1, 0.12), m2)


## Vrai si rien n'est construit autour de « q » à moins de « marge ».
func _libre(q: Vector3, marge: float) -> bool:
	var d: float = Vector2(q.x - centre.x, q.z - centre.z).length()
	if d < 20.0 or d > 94.0:
		return false
	for k in points:
		var pp: Vector3 = points[k]
		if Vector2(pp.x - q.x, pp.z - q.z).length() < marge * 0.75:
			return false
	for nom in spots:
		var sp: Vector3 = spots[nom]["pos"]
		if Vector2(sp.x - q.x, sp.z - q.z).length() < marge:
			return false
	for m in maisons:
		var mp: Vector3 = m["pos"]
		if Vector2(mp.x - q.x, mp.z - q.z).length() < marge + 6.5:
			return false
	for e in portes_v227:
		var ep: Vector3 = e.get("pied", e["door"])
		if Vector2(ep.x - q.x, ep.z - q.z).length() < marge + float(e.get("rayon", 5.6)) + 3.0:
			return false
	for nom2 in ["scene", "marche", "etal_1", "etal_2", "etal_3", "trou_1", "trou_2", "bar_comptoir"]:
		var op: Vector3 = objets[nom2]
		if Vector2(op.x - q.x, op.z - q.z).length() < marge + (12.0 if nom2 == "scene" else 5.0):
			return false
	# (ni dans l'allée, au sud)
	if q.z - centre.z > 12.0 and absf(q.x - centre.x) < 7.5:
		return false
	return true


func _decor_v227() -> void:
	# des guirlandes de lampions d'un igloo à l'autre
	for k in range(1, maisons.size()):
		var a: Vector3 = maisons[k - 1]["pos"]
		var b: Vector3 = maisons[k]["pos"]
		if a.distance_to(b) < 40.0:
			_guirlande(a + Vector3(0, 5.6, 0), b + Vector3(0, 5.6, 0), 1.6)
	# des mâts à fanions autour de la place, des guirlandes de mât en mât
	var mats: Array = []
	for k in range(8):
		var an: float = TAU * k / 8.0 + 0.39
		var mp: Vector3 = W(cos(an) * 22.5, sin(an) * 22.5)
		Decor._tige(_outil("sombre"), 0.09, 0.06, 5.6, Vector3.ZERO, 5, Color(0.12, 0.12, 0.14), mp + Vector3(0, -0.2, 0))
		_boite("couleur", mp + Vector3(-sin(an) * 0.6, 4.9, cos(an) * 0.6), Vector3(0.05, 0.75, 1.15), CRETES[k % CRETES.size()], -an)
		mats.append(mp + Vector3(0, 5.3, 0))
	for k in range(8):
		_guirlande(mats[k], mats[(k + 1) % 8], 1.1)
	# des bonshommes de neige à crête, des luges, des congères, des sculptures de glace, des braseros
	var rng := RandomNumberGenerator.new()
	rng.seed = 22424
	var essais: int = 0
	while decor_pose < 54 and essais < 700:
		essais += 1
		var a2: float = rng.randf() * TAU
		var r: float = rng.randf_range(21.0, 92.0)
		var q: Vector3 = W(cos(a2) * r, sin(a2) * r)
		if not _libre(q, 3.6):
			continue
		decor_pose += 1
		decor_places.append(q)
		match decor_pose % 6:
			0:
				_bonhomme(q, centre - q, CRETES[decor_pose % CRETES.size()])
			1:
				_luge(q, rng.randf() * TAU)
			2:
				# une congère : des bosses de neige
				for j in range(3):
					Decor._boule(_outil("neige"), q + Vector3(rng.randf_range(-1.2, 1.2), 0.1, rng.randf_range(-1.2, 1.2)), Vector3(rng.randf_range(1.0, 1.9), rng.randf_range(0.5, 0.9), rng.randf_range(1.0, 1.9)), 9, Color(0.9, 0.94, 0.99), 0.0)
			3:
				# une sculpture de glace : des pics en bouquet
				for j in range(4):
					Decor._tige(_outil("glace"), 0.32, 0.0, rng.randf_range(1.6, 3.6), Vector3(rng.randf_range(-0.7, 0.7), 0, rng.randf_range(-0.7, 0.7)), 5, Color(0.72, 0.9, 1.0), q + Vector3(rng.randf_range(-0.4, 0.4), -0.2, rng.randf_range(-0.4, 0.4)))
			4:
				# un tas de bûches sous sa neige
				for j in range(5):
					_boite("sombre", q + Vector3(0, 0.18 + (j / 3) * 0.3, -0.35 + (j % 3) * 0.35), Vector3(1.5, 0.28, 0.3), Color(0.4, 0.26, 0.16).darkened(0.08 * (j % 2)), a2)
				Decor._boule(_outil("neige"), q + Vector3(0, 0.62, 0), Vector3(0.9, 0.2, 0.7), 8, Color(0.95, 0.97, 1.0), 0.0)
			_:
				if decor_pose % 12 == 5:
					_brasero(q)
				else:
					# une caisse d'ampli abandonnée dans la neige
					_boite("sombre", q + Vector3(0, 0.45, 0), Vector3(0.9, 1.0, 0.6), Color(0.1, 0.1, 0.12), a2)
					_rond("sombre", q + Vector3(0, 0.45, 0) + Vector3(sin(a2), 0, cos(a2)) * 0.31, Vector3(sin(a2), 0, cos(a2)), 0.3, Color(0.3, 0.3, 0.33))


## Les cinq cordes de la guitare de Riff, emportées par le vent : sur la banquise, autour de la ville.
func _quete() -> void:
	cordes.clear()
	for k in range(5):
		var a: float = 0.9 + k * 1.27
		var r: float = 150.0 + float(k % 2) * 35.0
		# V252 : la troisième tombait sur le quartier de la Glacière : elle est un peu plus au nord
		if k == 2:
			a = 3.86
		cordes.append(W(cos(a) * r, sin(a) * r))


## V252 : où rien de sauvage ne pousse (ni glaçons, ni pierres, ni brins) : le quartier de la Glacière, en
## quatre ronds qui le couvrent ([centre (monde, Vector2), rayon]).
func zones_glaciere() -> Array:
	var out: Array = []
	for x in [-124.0, -160.0, -196.0, -226.0]:
		out.append([Vector2(centre.x + x, centre.z), 50.0])
	return out


## V252 : dans le quartier de la Glacière (le rectangle de ses murs) ?
func dans_glaciere(p: Vector3) -> bool:
	var x: float = p.x - centre.x
	var z: float = p.z - centre.z
	return construite and x < -96.0 and x > Glaciere.MUR_O - 1.0 and z > Glaciere.MUR_N - 1.0 and z < Glaciere.bord_sud(x) + 1.0


func zone_at(p: Vector3) -> String:
	var d: float = Vector2(p.x - centre.x, p.z - centre.z).length()
	if d > 99.5 and dans_glaciere(p):
		return "po_glaciere"
	if d > RAYON:
		return ""
	if Vector2(p.x - centre.x, p.z - (centre.z - 40.0)).length() < 14.0:
		return "po_scene"
	if d < 20.0:
		return "po_place"
	return "po_ville"


func contains(p: Vector3) -> bool:
	return construite and (Vector2(p.x - centre.x, p.z - centre.z).length() < RAYON or dans_glaciere(p))


## La nuit, les hublots, les braseros et le Petit Soleil luisent plus fort ; les lampes s'allument.
func regler_nuit(n: float) -> void:
	for e in _nuit_mats:
		(e[0] as StandardMaterial3D).emission_energy_multiplier = float(e[1]) * lerpf(0.6, 1.5, n)
	var f: float = clampf((n - 0.25) / 0.5, 0.0, 1.0)
	for e2 in _lampes:
		(e2[0] as OmniLight3D).visible = f > 0.01
		(e2[0] as OmniLight3D).light_energy = float(e2[1]) * f
