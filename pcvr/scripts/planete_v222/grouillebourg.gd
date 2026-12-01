extends Node3D
## V227 : Grouillebourg, la ville des Trognes — gobelins, ogres, trolls, kobolds et cornus —, dans le désert
## de cristal d'Ysmara (à 930 m au sud-est du cratère des Arrivées). Une ville de bric et de broc : rien n'y
## est droit, tout y est rafistolé. Au milieu, la place du Grand Chaudron (la soupe du soir y mijote sur
## un feu vert). Autour, neuf cabanes de travers sur leurs pilotis (des planches, des tôles, une cheminée
## qui penche), la taverne « Le Chaudron qui rote » (une marmite grande comme une maison), le marché (trois
## tentes rapiécées), la Grande Bricole (la machine de Bidouille : sa roue dentée a perdu cinq rouages), le
## Tas (la colline de ferraille où trône le Grand Chef), le bain de boue et le jardin de cactus de
## cristal. Une palissade de pieux entoure le tout ; au nord-ouest, côté cratère, on entre par la Gueule :
## le crâne d'une bête géante.
##
## Tout est construit ici, en quelques maillages (un par matière). Ce script donne aussi aux habitants
## leurs chemins (points, graph), leurs places (spots) et leurs portes (doors), comme Mycélia et Pogo.

const Decor = preload("res://scripts/planete_v222/decor.gd")
const Outils = preload("res://scripts/planete_v222/rover.gd")
const LOCAL := Vector3(550.0, 0.0, 750.0)        # par rapport au centre d'Ysmara
const RAYON := 125.0
const PALISSADE := 82.0

var sol: Node
var centre := Vector3.ZERO                        # le Grand Chaudron (monde)
var vers_cratere := Vector3(-1, 0, 0)             # la direction de la Gueule (l'entrée)
var points: Dictionary = {}
var graph: Dictionary = {}
var spots: Dictionary = {}
var doors: Dictionary = {}
var objets: Dictionary = {}
var maisons: Array = []                           # {nom, pos, face}
var bazar_pose: int = 0                           # combien de charrettes, de piles, de tas ont trouvé leur place
var portes_v227: Array = []                       # les boutiques et les remises où l'on entre (pour maisons_v81)
var rouages_perdus: Array = []                    # les cinq rouages de la quête (monde)
var roue: Node3D                                  # la roue dentée de la Grande Bricole (elle tourne, réparée)
var _st: Dictionary = {}                          # matière -> SurfaceTool
var _mats: Dictionary = {}
var _nuit_mats: Array = []
var _lampes: Array = []                           # les lanternes : la nuit seulement
var _feu: OmniLight3D
var construite: bool = false

const PROPRIETAIRES := ["trogne", "glouton", "chipote", "bidouille", "verrue", "krok", "farfouille", "crapaude", "cornu"]
const BOIS := Color(0.36, 0.24, 0.16)
const BOIS_SOMBRE := Color(0.22, 0.15, 0.11)
const TOLE := Color(0.42, 0.36, 0.32)
const ROUILLE := Color(0.55, 0.28, 0.14)
const COULEUR_OS := Color(0.86, 0.82, 0.7)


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


func _place_proche(p: Vector3) -> String:
	var best: String = "place_0"
	var bd: float = INF
	for j in range(8):
		var d: float = (points["place_%d" % j] as Vector3).distance_to(p)
		if d < bd:
			bd = d
			best = "place_%d" % j
	return best


# =================================================================== les matières, les maillages

func _outil(cle: String) -> SurfaceTool:
	if not _st.has(cle):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		# (les boîtes et les tubes donnent une normale, les boules non : tous les sommets en ont une dès le
		# premier, et elles sont recalculées à la fin)
		st.set_normal(Vector3.UP)
		_st[cle] = st
	return _st[cle]


func _matieres() -> void:
	_mats = {
		"bois": Decor._mat(Color(1, 1, 1), 0.92),
		"toile": Decor._mat(Color(1, 1, 1), 0.8),
		"fer": Decor._mat(Color(1, 1, 1), 0.55, Color(0, 0, 0), 0.0, 0.6),
		"os": Decor._mat(Color(1, 1, 1), 0.7),
		"feu": Decor._mat(Color(0.45, 1.0, 0.3), 0.4, Color(0.4, 1.0, 0.25), 1.8),
		"braise": Decor._mat(Color(1.0, 0.6, 0.2), 0.4, Color(1.0, 0.5, 0.15), 1.6),
		"boue": Decor._mat(Color(0.3, 0.2, 0.14), 0.25),
		"cristal": Decor._mat(Color(1, 1, 1), 0.2, Color(0.9, 0.5, 0.8), 0.5),
	}
	_nuit_mats = [[_mats["feu"], 1.8], [_mats["braise"], 1.6], [_mats["cristal"], 0.5]]


## Une boîte de la couleur « col », tournée de « tour » autour de la verticale et penchée de « penche ».
func _boite(cle: String, c: Vector3, t: Vector3, col: Color, tour: float = 0.0, penche: Vector3 = Vector3.ZERO) -> void:
	var st: SurfaceTool = _outil(cle)
	st.set_color(col)
	var b := Basis(Vector3.UP, tour) * Basis.from_euler(penche)
	Outils.boite(st, c, t, b)


func _tube(cle: String, a: Vector3, b: Vector3, r0: float, r1: float, col: Color, n: int = 7) -> void:
	var st: SurfaceTool = _outil(cle)
	st.set_color(col)
	Outils.tube(st, a, b, r0, r1, n)


func _disque(cle: String, c: Vector3, r: float, col: Color, n: int = 14) -> void:
	var st: SurfaceTool = _outil(cle)
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		for v in [c, c + Vector3(cos(a1) * r, 0, sin(a1) * r), c + Vector3(cos(a0) * r, 0, sin(a0) * r)]:
			st.set_color(col)
			st.add_vertex(v)


## Un rond debout (une porte, un hublot), face à « n ».
func _rond(cle: String, c: Vector3, n: Vector3, r: float, col: Color, etire: float = 1.0) -> void:
	var st: SurfaceTool = _outil(cle)
	n = n.normalized()
	var x: Vector3 = n.cross(Vector3.UP).normalized()
	for i in range(10):
		var a0: float = TAU * i / 10.0
		var a1: float = TAU * (i + 1) / 10.0
		for v in [c, c + x * cos(a0) * r + Vector3.UP * sin(a0) * r * etire, c + x * cos(a1) * r + Vector3.UP * sin(a1) * r * etire]:
			st.set_color(col)
			st.add_vertex(v)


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


func _lampe(p: Vector3, col: Color, portee: float) -> void:
	var l := OmniLight3D.new()
	l.light_color = col
	l.omni_range = portee
	l.light_energy = 0.0
	l.shadow_enabled = false
	l.visible = false
	add_child(l)
	l.position = p
	_lampes.append(l)


# =================================================================== la ville

## La ville se construit en quatre fois (une par image, derrière l'éclair du saut) : chaque appel fait un
## morceau ; vrai quand tout est fini. (V227 : six fois, avec les boutiques, les remises et le bazar.)
var _etape: int = 0


func construire_etape(s: Node) -> bool:
	if construite:
		return true
	match _etape:
		0:
			sol = s
			centre = Vector3(sol.centre.x + LOCAL.x, 0.0, sol.centre.z + LOCAL.z)
			centre.y = sol.hauteur(centre.x, centre.z)
			vers_cratere = Vector3(-LOCAL.x, 0.0, -LOCAL.z).normalized()
			_matieres()
			_place()
			_cabanes()
		1:
			_taverne()
			_marche()
			_bricole()
		2:
			_tas()
			_boue_et_jardin()
			_palissade()
			_allee()
			_quete()
		3:
			_boutiques()
			_remises()
		4:
			_chemins()
			_bazar()
		_:
			for cle in _st:
				var st: SurfaceTool = _st[cle]
				st.generate_normals()
				var mi := MeshInstance3D.new()
				mi.name = "Grouillebourg_" + str(cle)
				mi.mesh = st.commit()
				mi.material_override = _mats[cle]
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cle in ["bois", "toile", "fer", "os"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.visibility_range_end = 1100.0
				add_child(mi)
			_st.clear()
			construite = true
	_etape += 1
	return construite


func construire(s: Node) -> void:
	while not construire_etape(s):
		pass


## Un poteau à lanterne tordu : une flamme verte dans une cage.
func _lanterne(p: Vector3) -> void:
	p.y = sol.hauteur(p.x, p.z)
	_tube("bois", p + Vector3(0, -0.2, 0), p + Vector3(0.25, 2.7, 0.1), 0.09, 0.06, BOIS_SOMBRE, 5)
	_tube("fer", p + Vector3(0.25, 2.7, 0.1), p + Vector3(0.7, 2.75, 0.1), 0.03, 0.03, TOLE, 4)
	Decor._boule(_outil("feu"), p + Vector3(0.7, 2.45, 0.1), Vector3(0.17, 0.26, 0.17), 6, Color(1, 1, 1))
	_lampe(p + Vector3(0.7, 2.5, 0.1), Color(0.6, 1.0, 0.45), 12.0)


func _place() -> void:
	# la terre battue : des plaques sombres, en rond
	for k in range(52):
		var a: float = k * 0.71
		var r: float = 4.5 + k * 0.33
		_disque("os", W(cos(a) * r, sin(a) * r, 0.05), 1.0 + float(k % 3) * 0.25, Color(0.5, 0.27, 0.17).darkened(float(k % 4) * 0.05), 9)
	var noms: Array = []
	for k in range(8):
		var a2: float = TAU * k / 8.0
		noms.append(_pt("place_%d" % k, W(cos(a2) * 15.0, sin(a2) * 15.0, 0.05)))
	for k in range(8):
		_link(noms[k], noms[(k + 1) % 8])
	# le Grand Chaudron : une marmite de fer sur trois pierres, un feu vert dessous, la soupe qui luit
	var p: Vector3 = W(0, 0)
	for k in range(3):
		var a3: float = TAU * k / 3.0 + 0.4
		Decor._boule(_outil("os"), p + Vector3(cos(a3) * 1.7, 0.3, sin(a3) * 1.7), Vector3(0.6, 0.5, 0.6), 7, Color(0.4, 0.38, 0.42))
	Decor._boule(_outil("fer"), p + Vector3(0, 1.75, 0), Vector3(2.3, 1.6, 2.3), 14, Color(0.16, 0.15, 0.17), -0.55)
	_disque("feu", p + Vector3(0, 2.55, 0), 1.85, Color(0.8, 1.0, 0.6), 14)
	Decor._boule(_outil("braise"), p + Vector3(0, 0.3, 0), Vector3(1.1, 0.45, 1.1), 8, Color(0.5, 1.0, 0.4))
	# la louche plantée dedans
	_tube("bois", p + Vector3(0.6, 2.4, 0.3), p + Vector3(2.1, 4.3, 0.9), 0.07, 0.06, BOIS, 5)
	_collision_cylindre(p, 2.3, 2.6)
	objets["chaudron"] = p
	_feu = OmniLight3D.new()
	_feu.light_color = Color(0.6, 1.0, 0.4)
	_feu.omni_range = 26.0
	_feu.light_energy = 0.9
	_feu.shadow_enabled = false
	add_child(_feu)
	_feu.position = p + Vector3(0, 3.4, 0)
	# la Grande Soupe du soir : neuf places autour du chaudron
	for k in range(9):
		var a4: float = TAU * k / 9.0 + 0.2
		var v: Vector3 = W(cos(a4) * 5.4, sin(a4) * 5.4)
		if k % 2 == 0:
			_tube("bois", v + Vector3(0, -0.1, 0), v + Vector3(0, 0.4, 0), 0.34, 0.32, BOIS, 7)
		_spot("soupe_%d" % (k + 1), v + Vector3(0, 0.05, 0), centre - v, "assis" if k % 2 == 0 else "debout")
	# deux bancs de planches
	for k in range(2):
		var a5: float = 2.3 + k * 2.6
		var b: Vector3 = W(cos(a5) * 11.0, sin(a5) * 11.0)
		_boite("bois", b + Vector3(0, 0.42, 0), Vector3(2.4, 0.1, 0.55), BOIS, -a5 + PI * 0.5, Vector3(0, 0, 0.04))
		for s in [-1.0, 1.0]:
			_boite("bois", b + Vector3(-sin(a5) * s * 0.9, 0.2, cos(a5) * s * 0.9), Vector3(0.14, 0.42, 0.4), BOIS_SOMBRE, -a5 + PI * 0.5)
		_spot("place_banc_%d" % (k + 1), b + Vector3(0, 0.05, 0), centre - b, "assis")
	# trois totems : des trognes empilées, les yeux qui luisent
	for k in range(3):
		var a6: float = 0.9 + k * 2.1
		var t: Vector3 = W(cos(a6) * 19.5, sin(a6) * 19.5)
		for e in range(3):
			var col: Color = [Color(0.3, 0.45, 0.2), Color(0.5, 0.28, 0.16), Color(0.28, 0.3, 0.4)][(e + k) % 3]
			_boite("bois", t + Vector3(0, 0.7 + e * 1.25, 0), Vector3(1.0 - e * 0.12, 1.2, 1.0 - e * 0.12), col, a6 + e * 0.25)
			var f: Vector3 = (centre - t).normalized().rotated(Vector3.UP, e * 0.25)
			f.y = 0.0
			for s2 in [-1.0, 1.0]:
				_rond("feu", t + Vector3(0, 0.9 + e * 1.25, 0) + f * (0.56 - e * 0.06) + f.cross(Vector3.UP) * s2 * 0.22, f, 0.1, Color(1, 1, 1))
		_collision_cylindre(t, 0.6, 3.8)


## Une cabane de travers : quatre pilotis, une caisse de planches qui penche, un toit de tôles, une cheminée.
func _cabane(p: Vector3, face: Vector3, taille: float, col: Color, k: int) -> Vector3:
	face.y = 0.0
	face = face.normalized()
	var tour: float = atan2(face.x, face.z)
	var penche := Vector3(sin(k * 1.7) * 0.06, 0, cos(k * 2.3) * 0.07)
	var l: float = 5.6 * taille
	var h: float = 3.4 * taille
	var cote: Vector3 = face.cross(Vector3.UP).normalized()
	# les pilotis (tordus)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var pied: Vector3 = p + cote * sx * l * 0.4 + face * sz * l * 0.36
			pied.y = sol.hauteur(pied.x, pied.z) - 0.3
			_tube("bois", pied, Vector3(pied.x + sx * 0.12, p.y + 1.3, pied.z), 0.16, 0.13, BOIS_SOMBRE, 5)
	# la caisse
	var c: Vector3 = p + Vector3(0, 1.2 + h * 0.5, 0)
	_boite("bois", c, Vector3(l, h, l * 0.86), col, tour, penche)
	# des planches clouées de travers, des rustines de tôle
	for j in range(4):
		var q: Vector3 = c + face * (l * 0.435) + cote * (-l * 0.3 + j * l * 0.2) + Vector3(0, sin(j * 2.1 + k) * 0.5, 0)
		_boite("bois", q, Vector3(0.5, h * 0.7, 0.08), col.darkened(0.25 + 0.1 * (j % 2)), tour, Vector3(0, 0, sin(j * 1.3 + k) * 0.18))
	_boite("fer", c + cote * (l * 0.505) + Vector3(0, 0.3, 0), Vector3(0.06, 1.2, 1.5), ROUILLE if k % 2 == 0 else TOLE, tour, Vector3(0.1, 0, 0))
	_boite("fer", c - cote * (l * 0.505) + Vector3(0, -0.2, 0.4), Vector3(0.06, 1.0, 1.2), TOLE if k % 2 == 0 else ROUILLE, tour, Vector3(-0.15, 0, 0))
	# le toit : deux tôles qui se chevauchent mal
	var haut: Vector3 = p + Vector3(0, 1.2 + h, 0)
	_boite("fer", haut + cote * (l * 0.25) + Vector3(0, 0.55, 0), Vector3(l * 0.68, 0.1, l * 1.05), TOLE, tour, penche + Vector3(0, 0, -0.42))
	_boite("fer", haut - cote * (l * 0.25) + Vector3(0, 0.62, 0), Vector3(l * 0.68, 0.1, l * 1.0), ROUILLE.darkened(0.15), tour, penche + Vector3(0, 0, 0.46))
	# la cheminée qui penche, sa braise
	var ch: Vector3 = haut + cote * (l * 0.2) - face * (l * 0.2) + Vector3(0, 0.3, 0)
	_tube("fer", ch, ch + Vector3(0.35, 1.9, 0.15), 0.24, 0.2, Color(0.2, 0.19, 0.2), 6)
	Decor._boule(_outil("braise"), ch + Vector3(0.35, 1.9, 0.15), Vector3(0.17, 0.08, 0.17), 6, Color(1, 1, 1))
	# la porte ronde (une trappe de tôle), l'échelle, le hublot qui luit
	var porte: Vector3 = c + face * (l * 0.43 + 0.06) + Vector3(0, -h * 0.18, 0)
	_rond("bois", porte, face, 0.8, BOIS_SOMBRE, 1.25)
	_rond("feu", porte + cote * (l * 0.28) + Vector3(0, 0.75, 0), face, 0.36, Color(1.0, 0.95, 0.6))
	var bas: Vector3 = p + face * (l * 0.43 + 1.4)
	bas.y = sol.hauteur(bas.x, bas.z)
	for s in [-1.0, 1.0]:
		_tube("bois", bas + cote * s * 0.45, porte + cote * s * 0.45 + Vector3(0, -1.0, 0), 0.05, 0.05, BOIS, 4)
	for j in range(4):
		var f: float = (j + 0.5) / 4.0
		var m: Vector3 = bas.lerp(porte + Vector3(0, -1.0, 0), f)
		_tube("bois", m - cote * 0.5, m + cote * 0.5, 0.04, 0.04, BOIS, 4)
	_collision_cylindre(Vector3(p.x, p.y, p.z), l * 0.5, h + 1.4)
	_lampe(porte + face * 1.5 + Vector3(0, 0.8, 0), Color(1.0, 0.85, 0.5), 11.0)
	return bas + face * 0.9


func _cabanes() -> void:
	var teintes: Array = [BOIS, Color(0.3, 0.34, 0.2), Color(0.44, 0.26, 0.2), Color(0.3, 0.26, 0.34), Color(0.4, 0.33, 0.2)]
	var n: int = PROPRIETAIRES.size()
	var a_entree: float = atan2(vers_cratere.z, vers_cratere.x)
	for k in range(n):
		# (un arc de cercle : le côté de la Gueule reste ouvert pour l'allée)
		var a: float = a_entree + 0.6 + k * (TAU - 1.2) / (n - 1)
		var r: float = 56.0 + float(k % 2) * 9.0
		var p: Vector3 = W(cos(a) * r, sin(a) * r)
		var face: Vector3 = centre - p
		var taille: float = 1.25 + float((k * 7) % 5) * 0.07
		var seuil: Vector3 = _cabane(p, face, taille, teintes[k % 5], k)
		seuil.y = sol.hauteur(seuil.x, seuil.z) + 0.05
		var nom: String = "porte_" + str(PROPRIETAIRES[k])
		doors[nom] = _pt(nom, seuil)
		maisons.append({"nom": nom, "pos": p, "face": face.normalized()})
		var rue: String = _pt("rue_%d" % k, W(cos(a) * 31.0, sin(a) * 31.0, 0.05))
		_link(nom, rue)
		_link(rue, _place_proche(points[rue]))
		if k > 0:
			_link(rue, "rue_%d" % (k - 1))
		_spot("rue_spot_%d" % k, (points[rue] as Vector3) + Vector3(1.2, 0, 0.8), centre - (points[rue] as Vector3), "debout", rue)
		_lanterne(seuil + face.normalized().rotated(Vector3.UP, 1.2) * 2.6)
		# du bazar au pied de chaque cabane : un tas de ferraille, deux tonneaux
		_ferraille(p + face.normalized().rotated(Vector3.UP, -1.1) * 6.5, 1.1 + float(k % 3) * 0.3, 200 + k)
		for j in range(2):
			var t: Vector3 = p + face.normalized().rotated(Vector3.UP, 0.9 + j * 0.25) * (6.2 + j * 0.9)
			t.y = sol.hauteur(t.x, t.z)
			_tube("bois", t + Vector3(0, -0.1, 0), t + Vector3(0, 1.0, 0), 0.42, 0.38, BOIS.darkened(0.1 * j), 8)
		# une guirlande de lampions verts jusqu'à la cabane d'avant
		if k > 0:
			var q0: Vector3 = (maisons[k - 1]["pos"] as Vector3) + Vector3(0, 6.2, 0)
			var q1: Vector3 = p + Vector3(0, 6.2, 0)
			for j in range(8):
				var f0: float = j / 8.0
				var f1: float = (j + 1) / 8.0
				var m0: Vector3 = q0.lerp(q1, f0) - Vector3(0, sin(f0 * PI) * 2.2, 0)
				var m1: Vector3 = q0.lerp(q1, f1) - Vector3(0, sin(f1 * PI) * 2.2, 0)
				_tube("bois", m0, m1, 0.025, 0.025, BOIS_SOMBRE, 3)
				if j > 0:
					Decor._boule(_outil("feu" if j % 2 == 0 else "braise"), m0 + Vector3(0, -0.22, 0), Vector3(0.16, 0.22, 0.16), 5, Color(1, 1, 1))


func _dir(angle: float) -> Vector3:
	# (un angle compté à partir de la direction de la Gueule)
	return vers_cratere.rotated(Vector3.UP, angle)


func _taverne() -> void:
	# « Le Chaudron qui rote » : une marmite grande comme une maison, couchée sur le flanc
	var d: Vector3 = _dir(1.15) * 37.0
	var p: Vector3 = W(d.x, d.z)
	var face: Vector3 = (centre - p).normalized()
	face.y = 0.0
	var cote: Vector3 = face.cross(Vector3.UP).normalized()
	Decor._boule(_outil("fer"), p + Vector3(0, 3.2, 0), Vector3(6.0, 4.6, 6.0), 16, Color(0.17, 0.16, 0.18), -0.7)
	for k in range(4):
		var a: float = TAU * k / 4.0 + 0.5
		_tube("fer", p + Vector3(cos(a) * 4.2, -0.3, sin(a) * 4.2), p + Vector3(cos(a) * 3.4, 1.4, sin(a) * 3.4), 0.4, 0.3, Color(0.14, 0.13, 0.15), 6)
	# la bouche de la marmite, la porte, l'enseigne (une louche et un os en croix)
	var porte: Vector3 = p + face * 5.75 + Vector3(0, 1.3, 0)
	_rond("bois", porte, face, 1.1, BOIS_SOMBRE, 1.3)
	_rond("feu", porte + Vector3(0, 2.6, 0) - face * 0.6, face, 0.5, Color(1.0, 0.9, 0.5))
	_tube("os", porte + Vector3(0, 4.3, 0) + cote * 0.9, porte + Vector3(0, 5.3, 0) - cote * 0.9, 0.09, 0.09, COULEUR_OS, 5)
	_tube("bois", porte + Vector3(0, 4.3, 0) - cote * 0.9, porte + Vector3(0, 5.3, 0) + cote * 0.9, 0.07, 0.07, BOIS, 5)
	# la cheminée : un tuyau coudé qui crache des braises
	_tube("fer", p + Vector3(0, 7.4, 0), p + Vector3(0.8, 10.2, 0.3), 0.6, 0.45, Color(0.2, 0.19, 0.2), 7)
	Decor._boule(_outil("braise"), p + Vector3(0.8, 10.2, 0.3), Vector3(0.38, 0.14, 0.38), 6, Color(1, 1, 1))
	_collision_cylindre(p, 5.6, 7.0)
	_lampe(porte + face * 2.0 + Vector3(0, 1.6, 0), Color(1.0, 0.8, 0.45), 15.0)
	var seuil: Vector3 = p + face * 7.6
	seuil.y = sol.hauteur(seuil.x, seuil.z) + 0.05
	_pt("taverne", seuil)
	_link("taverne", _place_proche(seuil))
	objets["taverne"] = seuil
	portes_v227.append({"door": seuil, "out": face, "metier": "restaurant", "proprio": "glouton", "nom": "au Chaudron qui rote", "enseigne": "Le Chaudron qui rote"})
	# le comptoir dehors : une planche sur deux tonneaux
	var cp: Vector3 = seuil + cote * 4.6 + face * 0.4
	cp.y = sol.hauteur(cp.x, cp.z)
	for s in [-1.0, 1.0]:
		_tube("bois", cp + cote * s * 1.0 + Vector3(0, -0.1, 0), cp + cote * s * 1.0 + Vector3(0, 0.95, 0), 0.42, 0.4, BOIS, 8)
	_boite("bois", cp + Vector3(0, 1.02, 0), Vector3(0.8, 0.1, 3.2), BOIS_SOMBRE, atan2(face.x, face.z) + PI * 0.5)
	_spot("taverne_comptoir", cp - face * 1.1, face, "comptoir", "taverne")
	objets["taverne_comptoir"] = cp
	# trois tables (des tonneaux) et leurs tabourets (des seaux retournés)
	for k in range(3):
		var tp: Vector3 = seuil + face * (3.4 + k * 1.3) + cote * (-3.4 - k * 3.1)
		tp.y = sol.hauteur(tp.x, tp.z)
		_tube("bois", tp + Vector3(0, -0.1, 0), tp + Vector3(0, 0.8, 0), 0.62, 0.58, BOIS, 9)
		Decor._boule(_outil("feu"), tp + Vector3(0, 0.95, 0), Vector3(0.1, 0.16, 0.1), 5, Color(1, 1, 1))
		for s2 in [-1.0, 1.0]:
			var sp: Vector3 = tp + cote * s2 * 1.25
			_tube("fer", sp + Vector3(0, -0.1, 0), sp + Vector3(0, 0.42, 0), 0.3, 0.24, TOLE, 7)
			if s2 < 0.0 or k == 0:
				_spot("taverne_table_%d%s" % [k + 1, "" if s2 < 0.0 else "b"], sp + Vector3(0, 0.05, 0), tp - sp, "assis", "taverne")


func _marche() -> void:
	# trois tentes rapiécées, de l'autre côté de la place
	var d: Vector3 = _dir(-1.25) * 25.0
	var mp: String = _pt("marche", W(d.x, d.z, 0.05))
	_link("marche", _place_proche(points[mp]))
	objets["marche"] = points[mp]
	var cols: Array = [Color(0.55, 0.2, 0.2), Color(0.25, 0.4, 0.22), Color(0.5, 0.42, 0.18)]
	for k in range(3):
		var d2: Vector3 = _dir(-1.25 + (k - 1) * 0.4) * 35.0
		var p: Vector3 = W(d2.x, d2.z)
		var face: Vector3 = (centre - p).normalized()
		face.y = 0.0
		var cote: Vector3 = face.cross(Vector3.UP).normalized()
		# la tente : un mât tordu, une toile en cône, des rustines
		var mat: Vector3 = p - face * 1.5
		_tube("bois", mat + Vector3(0, -0.2, 0), mat + Vector3(0.2, 4.0, 0), 0.1, 0.07, BOIS_SOMBRE, 5)
		_tube("toile", mat + Vector3(0.1, 2.2, 0), mat + Vector3(0.2, 4.0, 0), 3.0, 0.05, cols[k], 9)
		for j in range(3):
			var a: float = j * 2.2 + k
			_disque("toile", mat + Vector3(cos(a) * 1.5, 3.12, sin(a) * 1.5), 0.35, cols[(k + 1 + j) % 3].lightened(0.2), 6)
		# l'étal : une caisse, le bric-à-brac dessus
		_boite("bois", p + Vector3(0, 0.5, 0), Vector3(2.6, 1.0, 1.0), BOIS, atan2(face.x, face.z), Vector3(0, 0, 0.03))
		for j in range(4):
			var q: Vector3 = p + cote * (-0.9 + j * 0.6) + Vector3(0, 1.12, 0)
			match (j + k) % 4:
				0:
					Decor._prisme(_outil("cristal"), q + Vector3(0, -0.1, 0), Vector3.UP, 0.09, 0.4, 5, Color(1.0, 0.6, 0.9))
				1:
					Decor._boule(_outil("os"), q, Vector3(0.16, 0.14, 0.16), 6, COULEUR_OS)
				2:
					_boite("fer", q, Vector3(0.26, 0.2, 0.2), ROUILLE, j * 0.7)
				_:
					Decor._boule(_outil("feu"), q, Vector3(0.11, 0.15, 0.11), 5, Color(1, 1, 1))
		_spot("marche_etal_%d" % (k + 1), p - face * 1.2, face, "comptoir", "marche")
		_spot("marche_client_%d" % (k + 1), p + face * 1.6, -face, "observer", "marche")
		objets["etal_%d" % (k + 1)] = p


## Une roue dentée posée à plat dans le maillage « cle », autour de l'axe « axe ».
func _rouage(st: SurfaceTool, c: Vector3, axe: Vector3, r: float, ep: float, dents: int, col: Color) -> void:
	axe = axe.normalized()
	st.set_color(col)
	Outils.tube(st, c - axe * ep * 0.5, c + axe * ep * 0.5, r * 0.78, r * 0.78, maxi(10, dents))
	var x: Vector3 = axe.cross(Vector3.UP if absf(axe.y) < 0.9 else Vector3.RIGHT).normalized()
	var y: Vector3 = axe.cross(x).normalized()
	for i in range(dents):
		var a: float = TAU * i / dents
		var dir: Vector3 = x * cos(a) + y * sin(a)
		Outils.boite(st, c + dir * r * 0.86, Vector3(r * 0.3, r * 0.24, ep), Basis(dir, axe.cross(dir).normalized(), axe))


func _bricole() -> void:
	# la Grande Bricole : la machine de Bidouille. Personne ne sait à quoi elle sert ; elle fait de la
	# lumière et du bruit, c'est déjà beaucoup. Sa grande roue a perdu cinq rouages.
	var d: Vector3 = _dir(2.45) * 36.0
	var p: Vector3 = W(d.x, d.z)
	var face: Vector3 = (centre - p).normalized()
	face.y = 0.0
	var cote: Vector3 = face.cross(Vector3.UP).normalized()
	_pt("bricole", p + face * 5.0 + Vector3(0, 0.05, 0))
	points["bricole"] = Vector3(points["bricole"].x, sol.hauteur(points["bricole"].x, points["bricole"].z) + 0.05, points["bricole"].z)
	_link("bricole", _place_proche(points["bricole"]))
	# le bâti : deux portiques de poutres, une chaudière, des tuyaux
	for s in [-1.0, 1.0]:
		_tube("bois", p + cote * s * 2.6 + Vector3(0, -0.3, 0), p + cote * s * 1.3 + Vector3(0, 6.2, 0), 0.26, 0.2, BOIS_SOMBRE, 6)
		_tube("bois", p + cote * s * 2.6 - face * 2.4 + Vector3(0, -0.3, 0), p + cote * s * 1.3 + Vector3(0, 6.2, 0), 0.2, 0.16, BOIS, 6)
	_tube("fer", p + cote * 1.5 + Vector3(0, 6.2, 0), p - cote * 1.5 + Vector3(0, 6.2, 0), 0.16, 0.16, TOLE, 6)
	var chaud: Vector3 = p - face * 3.4 + cote * 1.2
	chaud.y = sol.hauteur(chaud.x, chaud.z)
	Decor._boule(_outil("fer"), chaud + Vector3(0, 1.6, 0), Vector3(1.7, 1.9, 1.7), 10, ROUILLE)
	_tube("fer", chaud + Vector3(0, 3.3, 0), chaud + Vector3(-0.3, 6.6, 0.2), 0.34, 0.28, Color(0.2, 0.19, 0.2), 6)
	Decor._boule(_outil("braise"), chaud + Vector3(-0.3, 6.6, 0.2), Vector3(0.24, 0.1, 0.24), 6, Color(1, 1, 1))
	_rond("braise", chaud + face * 1.68 + Vector3(0, 1.3, 0), face, 0.42, Color(1, 1, 1))
	_tube("fer", chaud + Vector3(0, 2.6, 0) + face * 1.2, p + Vector3(0, 5.6, 0), 0.14, 0.14, TOLE, 5)
	_tube("fer", p - cote * 2.2 + Vector3(0, 0.4, 0), p - cote * 1.4 + Vector3(0, 5.9, 0), 0.1, 0.1, ROUILLE, 5)
	# de petits rouages fixes, des ampoules vertes
	_rouage(_outil("fer"), p + cote * 1.9 + Vector3(0, 2.0, 0) + face * 0.3, face, 0.8, 0.16, 8, TOLE)
	_rouage(_outil("fer"), p - cote * 2.0 + Vector3(0, 3.1, 0) + face * 0.3, face, 0.6, 0.16, 7, ROUILLE)
	for k in range(4):
		Decor._boule(_outil("feu"), p + cote * (-1.2 + k * 0.8) + Vector3(0, 6.5, 0), Vector3(0.15, 0.2, 0.15), 5, Color(1, 1, 1))
	# la grande roue (un nœud à part : elle tourne quand la machine est réparée)
	roue = Node3D.new()
	roue.name = "Grande_roue"
	add_child(roue)
	roue.position = p + Vector3(0, 3.9, 0) + face * 0.5
	roue.basis = Basis.looking_at(-face, Vector3.UP)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_rouage(st, Vector3.ZERO, Vector3(0, 0, 1), 2.3, 0.26, 14, Color(0.6, 0.5, 0.25))
	st.set_color(BOIS_SOMBRE)
	for k in range(3):
		var a: float = TAU * k / 6.0
		Outils.boite(st, Vector3(0, 0, 0.16), Vector3(3.3, 0.18, 0.08), Basis(Vector3(0, 0, 1), a))
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mats["fer"]
	roue.add_child(mi)
	_collision_cylindre(p - face * 1.2, 3.2, 6.0)
	_lampe(p + face * 2.0 + Vector3(0, 4.5, 0), Color(0.6, 1.0, 0.45), 16.0)
	objets["bricole"] = p
	# l'établi de Bidouille, son tas de ferraille
	var ep: Vector3 = p + face * 4.2 + cote * 4.2
	ep.y = sol.hauteur(ep.x, ep.z)
	_boite("bois", ep + Vector3(0, 0.8, 0), Vector3(2.4, 0.12, 1.0), BOIS, atan2(face.x, face.z))
	for s2 in [-1.0, 1.0]:
		_tube("bois", ep + cote * s2 * 1.0 + Vector3(0, -0.1, 0), ep + cote * s2 * 1.0 + Vector3(0, 0.8, 0), 0.09, 0.09, BOIS_SOMBRE, 4)
	_rouage(_outil("fer"), ep + Vector3(0.3, 0.92, 0), Vector3.UP, 0.3, 0.08, 7, Color(0.6, 0.5, 0.25))
	_spot("bricole", ep + face * 1.0, -face, "bricoler", "bricole")
	_spot("bricole_2", p + face * 5.2 - cote * 2.5, -face, "observer", "bricole")
	_ferraille(p + face * 3.0 - cote * 5.5, 1.6, 31)


## Un tas de ferraille : des caisses, des tuyaux, des rouages jetés là.
func _ferraille(p: Vector3, r: float, graine: int) -> void:
	p.y = sol.hauteur(p.x, p.z)
	var rng := RandomNumberGenerator.new()
	rng.seed = graine
	for k in range(int(r * 7.0)):
		var a: float = rng.randf() * TAU
		var dd: float = rng.randf() * r
		var q: Vector3 = p + Vector3(cos(a) * dd, (r - dd) * 0.55 * rng.randf_range(0.3, 1.0), sin(a) * dd)
		var col: Color = [TOLE, ROUILLE, Color(0.3, 0.3, 0.34), ROUILLE.darkened(0.3)][k % 4]
		match k % 3:
			0:
				_boite("fer", q, Vector3(rng.randf_range(0.4, 1.0), rng.randf_range(0.3, 0.7), rng.randf_range(0.4, 0.9)), col, rng.randf() * TAU, Vector3(rng.randf() * 0.5, 0, rng.randf() * 0.5))
			1:
				_tube("fer", q, q + Vector3(rng.randf_range(-1, 1), rng.randf_range(0.1, 0.8), rng.randf_range(-1, 1)), 0.1, 0.1, col, 5)
			_:
				_rouage(_outil("fer"), q, Vector3(rng.randf() - 0.5, 1.0, rng.randf() - 0.5), rng.randf_range(0.25, 0.5), 0.08, 7, col)


func _tas() -> void:
	# le Tas : la colline de ferraille du Grand Chef, son trône (un fauteuil de tôle et d'os) tout en haut…
	# enfin, à mi-pente : tout en haut, ça glisse
	var d: Vector3 = _dir(PI) * 36.0
	var p: Vector3 = W(d.x, d.z)
	var face: Vector3 = (centre - p).normalized()
	face.y = 0.0
	var cote: Vector3 = face.cross(Vector3.UP).normalized()
	Decor._boule(_outil("fer"), p + Vector3(0, 0.2, 0) - face * 2.5, Vector3(5.5, 3.4, 5.0), 10, Color(0.3, 0.26, 0.24), -0.1)
	_ferraille(p - face * 2.5 + cote * 3.5, 2.2, 77)
	_ferraille(p - face * 2.0 - cote * 3.8, 2.0, 78)
	# l'estrade et le trône
	var tp: Vector3 = p + face * 2.4
	tp.y = sol.hauteur(tp.x, tp.z)
	_boite("bois", tp + Vector3(0, 0.25, 0), Vector3(3.4, 0.5, 2.6), BOIS, atan2(face.x, face.z))
	_boite("fer", tp - face * 0.5 + Vector3(0, 0.75, 0), Vector3(1.1, 0.5, 0.9), ROUILLE, atan2(face.x, face.z))
	_boite("fer", tp - face * 0.95 + Vector3(0, 1.7, 0), Vector3(1.2, 2.0, 0.12), TOLE, atan2(face.x, face.z), Vector3(-0.08, 0, 0))
	for s in [-1.0, 1.0]:
		_tube("os", tp - face * 0.95 + cote * s * 0.6 + Vector3(0, 2.4, 0), tp - face * 1.1 + cote * s * 1.2 + Vector3(0, 3.5, 0), 0.1, 0.02, COULEUR_OS, 5)
	Decor._boule(_outil("os"), tp - face * 0.92 + Vector3(0, 2.95, 0), Vector3(0.34, 0.3, 0.3), 7, COULEUR_OS)
	_pt("tas", tp + face * 2.4 + Vector3(0, 0.05, 0))
	points["tas"] = Vector3(points["tas"].x, sol.hauteur(points["tas"].x, points["tas"].z) + 0.05, points["tas"].z)
	_link("tas", _place_proche(points["tas"]))
	_spot("trone", tp - face * 0.25 + Vector3(0, 0.55, 0), face, "assis", "tas")
	_spot("tas_1", tp + face * 2.6 + cote * 1.6, -face, "debout", "tas")
	_spot("tas_2", tp + face * 2.8 - cote * 1.8, -face, "observer", "tas")
	_collision_cylindre(p - face * 2.5, 4.6, 3.0)
	objets["tas"] = tp
	_lanterne(tp + cote * 2.4 + face * 0.6)
	_lanterne(tp - cote * 2.4 + face * 0.6)


func _boue_et_jardin() -> void:
	# le bain de boue : rien de tel pour le teint (vert)
	var d: Vector3 = _dir(-2.3) * 33.0
	var bp: Vector3 = W(d.x, d.z)
	_pt("boue", bp + (centre - bp).normalized() * 6.0)
	points["boue"] = Vector3(points["boue"].x, sol.hauteur(points["boue"].x, points["boue"].z) + 0.05, points["boue"].z)
	_link("boue", _place_proche(points["boue"]))
	_disque("os", bp + Vector3(0, 0.1, 0), 5.0, Color(0.4, 0.36, 0.34), 16)
	_disque("boue", bp + Vector3(0, 0.2, 0), 4.4, Color(0.42, 0.3, 0.2), 16)
	for k in range(5):
		var a: float = k * 1.3
		Decor._boule(_outil("boue"), bp + Vector3(cos(a) * 2.2, 0.2, sin(a) * 2.2), Vector3(0.3, 0.14, 0.3), 6, Color(0.5, 0.36, 0.24))
	_spot("boue_1", bp + Vector3(-5.6, 0, 0.4), Vector3(1, 0, 0), "observer", "boue")
	_spot("boue_2", bp + Vector3(0.4, 0, 5.6), Vector3(0, 0, -1), "mediter", "boue")
	objets["boue"] = bp
	# le jardin de cactus de cristal de Krok : des rangs bien droits (les seuls de la ville)
	var d2: Vector3 = _dir(-0.7) * 38.0
	var jp: Vector3 = W(d2.x, d2.z)
	var vers: Vector3 = (centre - jp).normalized()
	_pt("jardin", jp + vers * 4.5)
	points["jardin"] = Vector3(points["jardin"].x, sol.hauteur(points["jardin"].x, points["jardin"].z) + 0.05, points["jardin"].z)
	_link("jardin", _place_proche(points["jardin"]))
	for i in range(4):
		for j in range(6):
			var q: Vector3 = W(jp.x - centre.x - 5.0 + j * 2.0, jp.z - centre.z - 3.0 + i * 2.0)
			var col: Color = [Color(1.0, 0.55, 0.85), Color(0.6, 0.9, 1.0), Color(0.75, 1.0, 0.6)][(i + j) % 3]
			var hh: float = 0.9 + float((i * 5 + j * 3) % 4) * 0.25
			Decor._prisme(_outil("cristal"), q + Vector3(0, -0.1, 0), Vector3.UP, 0.2, hh, 6, col)
			if (i + j) % 2 == 0:
				Decor._prisme(_outil("cristal"), q + Vector3(0.12, hh * 0.45, 0), Vector3(1, 0.8, 0), 0.09, 0.45, 5, col)
	_spot("jardin_1", jp + vers * 4.0 + Vector3(-2.5, 0, 0), -vers, "jardiner", "jardin")
	_spot("jardin_2", jp + vers * 4.0 + Vector3(2.5, 0, 0), -vers, "jardiner", "jardin")
	objets["jardin"] = jp


func _palissade() -> void:
	# des pieux taillés en pointe, tout autour ; un trou du côté de la Gueule
	var a_entree: float = atan2(vers_cratere.z, vers_cratere.x)
	var n: int = 84
	for k in range(n):
		var a: float = TAU * k / n
		var ecart: float = absf(wrapf(a - a_entree, -PI, PI))
		if ecart < 0.11:
			continue
		var p: Vector3 = W(cos(a) * PALISSADE, sin(a) * PALISSADE)
		var h: float = 3.6 + sin(k * 2.7) * 0.6
		_tube("bois", p + Vector3(0, -0.4, 0), p + Vector3(sin(k * 1.9) * 0.25, h, cos(k * 1.3) * 0.25), 0.3, 0.05, BOIS.darkened(float(k % 3) * 0.1), 5)
		if k % 2 == 0:
			var p2: Vector3 = W(cos(a + PI / n) * PALISSADE, sin(a + PI / n) * PALISSADE)
			_tube("bois", p + Vector3(0, 1.6, 0), p2 + Vector3(0, 1.9, 0), 0.08, 0.08, BOIS_SOMBRE, 4)


func _allee() -> void:
	# l'allée des lanternes, de la place à la Gueule (côté cratère)
	var prec: String = _place_proche(centre + vers_cratere * 15.0)
	var cote: Vector3 = vers_cratere.cross(Vector3.UP).normalized()
	for k in range(5):
		var d: Vector3 = vers_cratere * (28.0 + k * 17.0) + cote * sin(k * 0.9) * 2.5
		var nom: String = _pt("allee_%d" % k, W(d.x, d.z, 0.05))
		_link(prec, nom)
		prec = nom
		if k < 4:
			for s in [-1.0, 1.0]:
				var l: Vector3 = d + vers_cratere * 5.0 + cote * s * 3.6
				_lanterne(W(l.x, l.z))
	# la Gueule : le crâne d'une bête géante, la mâchoire ouverte ; on passe entre ses crocs
	var g: Vector3 = vers_cratere * PALISSADE
	var gp: Vector3 = W(g.x, g.z)
	Decor._boule(_outil("os"), gp + Vector3(0, 6.4, 0), Vector3(5.6, 3.6, 4.6), 14, COULEUR_OS, -0.25)
	for s in [-1.0, 1.0]:
		# les mâchoires (deux piliers d'os), les cornes, les orbites qui luisent
		_tube("os", gp + cote * s * 4.6 + Vector3(0, -0.4, 0), gp + cote * s * 4.4 + Vector3(0, 5.6, 0), 0.9, 0.7, COULEUR_OS.darkened(0.08), 8)
		_tube("os", gp + cote * s * 4.6 + Vector3(0, 8.2, 0), gp + cote * s * 8.2 + Vector3(0, 11.8, 0) + vers_cratere * 1.5, 0.7, 0.06, COULEUR_OS.darkened(0.15), 7)
		Decor._boule(_outil("fer"), gp + cote * s * 2.3 + Vector3(0, 7.0, 0) + vers_cratere * 3.7, Vector3(1.25, 1.1, 0.9), 9, Color(0.07, 0.06, 0.08))
		Decor._boule(_outil("feu"), gp + cote * s * 2.3 + Vector3(0, 7.0, 0) + vers_cratere * 4.35, Vector3(0.5, 0.5, 0.4), 7, Color(1, 1, 1))
		Decor._boule(_outil("fer"), gp + cote * s * 0.6 + Vector3(0, 5.5, 0) + vers_cratere * 6.6, Vector3(0.3, 0.42, 0.3), 6, Color(0.07, 0.06, 0.08))
		_collision_cylindre(gp + cote * s * 4.6, 1.0, 6.0)
	# le museau, qui avance au-dessus du passage
	Decor._boule(_outil("os"), gp + Vector3(0, 5.6, 0) + vers_cratere * 4.0, Vector3(3.6, 1.7, 3.4), 12, COULEUR_OS.darkened(0.05), -0.2)
	for k in range(7):
		var x: float = -3.3 + k * 1.1
		if absf(x) < 0.3:
			continue
		_tube("os", gp + cote * x + Vector3(0, 5.4, 0) + vers_cratere * 6.2, gp + cote * x + Vector3(0, 4.0 - absf(sin(k * 1.7)) * 0.5, 0) + vers_cratere * 6.5, 0.28, 0.03, Color(0.95, 0.93, 0.85), 5)
	_lampe(gp + Vector3(0, 5.0, 0), Color(0.6, 1.0, 0.45), 20.0)
	for s in [-1.0, 1.0]:
		var tg: Vector3 = g - vers_cratere * 9.0 + cote * s * 13.0
		var tp: Vector3 = W(tg.x, tg.z)
		for a in range(4):
			var d: Vector3 = Vector3(cos(a * PI * 0.5 + 0.78), 0, sin(a * PI * 0.5 + 0.78))
			_tube("bois", tp + d * 1.9 + Vector3(0, -0.3, 0), tp + d * 1.2 + Vector3(0, 8.0, 0), 0.2, 0.15, BOIS_SOMBRE, 5)
		_boite("bois", tp + Vector3(0, 8.1, 0), Vector3(3.2, 0.2, 3.2), BOIS, 0.78 + s * 0.1, Vector3(0.03 * s, 0, 0.04))
		_boite("fer", tp + Vector3(0, 10.9, 0), Vector3(3.8, 0.1, 3.8), ROUILLE, 0.78 - s * 0.15, Vector3(0.12 * s, 0, 0.1))
		for a in range(4):
			var d2: Vector3 = Vector3(cos(a * PI * 0.5 + 0.78), 0, sin(a * PI * 0.5 + 0.78))
			_tube("bois", tp + d2 * 2.0 + Vector3(0, 8.1, 0), tp + d2 * 2.2 + Vector3(0, 10.9, 0), 0.08, 0.08, BOIS, 4)
		Decor._boule(_outil("feu"), tp + Vector3(0, 10.2, 0), Vector3(0.3, 0.42, 0.3), 6, Color(1, 1, 1))
		_lampe(tp + Vector3(0, 9.6, 0), Color(0.6, 1.0, 0.45), 22.0)
		_collision_cylindre(tp, 1.6, 8.0)
	var e: Vector3 = g + vers_cratere * 8.0
	objets["entree"] = W(e.x, e.z, 0.1)
	var e1: Vector3 = g - vers_cratere * 4.0 + cote * 3.0
	var e2: Vector3 = g - vers_cratere * 4.0 - cote * 3.0
	_spot("entree", W(e1.x, e1.z), vers_cratere, "debout", "allee_4")
	_spot("entree_2", W(e2.x, e2.z), vers_cratere, "observer", "allee_4")


func _quete() -> void:
	# cinq rouages perdus dans le désert, autour de la ville (la tempête de sable les a emportés) : assez
	# loin pour que le Bourlingueur serve
	rouages_perdus.clear()
	for k in range(5):
		var a: float = 0.7 + k * 1.27
		var r: float = 190.0 + float(k % 2) * 60.0
		var x: float = cos(a) * r
		var z: float = sin(a) * r
		var essais: int = 0
		while essais < 24 and (sol.hauteur(centre.x + x, centre.z + z) < sol.centre.y + 0.5 or sol.dans_le_vide(centre.x + x, centre.z + z) \
				or sol.dans_le_vide(centre.x + x * 1.15, centre.z + z * 1.15)):
			x *= 0.93
			z *= 0.93
			essais += 1
		rouages_perdus.append(W(x, z))



# =================================================================== V227 : une ville plus fournie

## Une bâtisse de plus (une cabane, grande ou petite) à l'angle « da » compté depuis la Gueule, à « r »
## du chaudron : rend [le seuil, la direction de la rue, le pied].
func _batisse(da: float, r: float, taille: float, col: Color, k: int) -> Array:
	var a: float = atan2(vers_cratere.z, vers_cratere.x) + da
	var p: Vector3 = W(cos(a) * r, sin(a) * r)
	var face: Vector3 = centre - p
	face.y = 0.0
	face = face.normalized()
	var seuil: Vector3 = _cabane(p, face, taille, col, k)
	seuil.y = sol.hauteur(seuil.x, seuil.z) + 0.05
	return [seuil, face, p]


## Une enseigne : un poteau, une potence, une planche peinte qui pend, son dessin (0 un rouage, 1 une
## fiole, 2 un cristal, 3 une caisse).
func _enseigne(seuil: Vector3, face: Vector3, col: Color, dessin: int) -> void:
	var cote: Vector3 = face.cross(Vector3.UP).normalized()
	var pied: Vector3 = seuil + cote * 2.6 + face * 0.4
	pied.y = sol.hauteur(pied.x, pied.z)
	_tube("bois", pied + Vector3(0, -0.2, 0), pied + Vector3(0.1, 4.0, 0), 0.1, 0.08, BOIS_SOMBRE, 5)
	_tube("bois", pied + Vector3(0.1, 3.8, 0), pied + Vector3(0.1, 3.8, 0) - cote * 1.5, 0.05, 0.05, BOIS_SOMBRE, 4)
	var c: Vector3 = pied + Vector3(0.1, 3.05, 0) - cote * 0.85
	_boite("bois", c, Vector3(1.3, 1.0, 0.08), col, atan2(face.x, face.z), Vector3(0, 0, 0.05))
	for s in [-1.0, 1.0]:
		_tube("fer", c + cote * s * 0.5 + Vector3(0, 0.5, 0), c + cote * s * 0.5 + Vector3(0, 0.75, 0), 0.015, 0.015, TOLE, 3)
	for s2 in [-1.0, 1.0]:
		var q: Vector3 = c + face * s2 * 0.06
		match dessin:
			0:
				_rouage(_outil("fer"), q, face, 0.32, 0.04, 8, Color(0.85, 0.7, 0.3))
			1:
				Decor._boule(_outil("feu"), q + Vector3(0, -0.08, 0), Vector3(0.22, 0.24, 0.05), 7, Color(1, 1, 1))
				_tube("fer", q + Vector3(0, 0.12, 0), q + Vector3(0, 0.34, 0), 0.06, 0.05, TOLE, 5)
			2:
				Decor._prisme(_outil("cristal"), q + Vector3(0, -0.36, 0), Vector3.UP, 0.16, 0.72, 5, Color(1.0, 0.6, 0.9))
			_:
				_boite("fer", q, Vector3(0.5, 0.4, 0.05), ROUILLE, atan2(face.x, face.z))


func _boutiques() -> void:
	# trois boutiques de plus, sur la place : de grandes cabanes à enseigne (on y entre : maisons_v81)
	var b: Array = _batisse(2.05, 44.0, 1.5, Color(0.5, 0.24, 0.2), 11)
	_enseigne(b[0], b[1], Color(0.55, 0.2, 0.5), 3)
	portes_v227.append({"door": b[0], "out": b[1], "metier": "bazar", "proprio": "chipote", "nom": "au Bric-à-Brac de Chipote", "enseigne": "Le Bric-à-Brac de Chipote"})
	objets["bazar"] = b[0]
	b = _batisse(4.72, 44.0, 1.45, Color(0.26, 0.3, 0.22), 12)
	_enseigne(b[0], b[1], Color(0.2, 0.36, 0.22), 1)
	portes_v227.append({"door": b[0], "out": b[1], "metier": "apothicaire", "proprio": "crapaude", "nom": "à l'Antre de Mémère Crapaude", "enseigne": "L'Antre de Mémère Crapaude"})
	objets["apothicaire"] = b[0]
	b = _batisse(5.9, 43.0, 1.5, Color(0.34, 0.3, 0.3), 13)
	_enseigne(b[0], b[1], Color(0.3, 0.3, 0.34), 0)
	portes_v227.append({"door": b[0], "out": b[1], "metier": "atelier", "proprio": "bidouille", "nom": "à l'atelier de Bidouille", "enseigne": "L'atelier de Bidouille"})
	objets["atelier"] = b[0]


func _remises() -> void:
	# cinq remises derrière les cabanes : de petites cabanes où la ville entasse ce qu'elle trouve
	var angles: Array = [0.92, 2.19, 3.46, 4.73, 5.36]
	for k in range(angles.size()):
		var b: Array = _batisse(float(angles[k]), 72.0, 0.82, BOIS.darkened(0.12 * (k % 3)), 20 + k)
		portes_v227.append({"door": b[0], "out": b[1], "remise": true, "entrer": "E : entrer dans la remise"})
		_ferraille((b[2] as Vector3) + (b[1] as Vector3).rotated(Vector3.UP, 1.4) * 5.0, 1.4, 300 + k)
	objets["remise"] = (portes_v227[portes_v227.size() - 1] as Dictionary)["door"]


## Un chemin de terre battue de a à b : des plaques sombres.
func _chemin(a: Vector3, b: Vector3, large: float = 1.0) -> void:
	var n: int = maxi(1, int(Vector2(a.x - b.x, a.z - b.z).length() / 1.5))
	for i in range(n + 1):
		var q: Vector3 = a.lerp(b, float(i) / n)
		q += Vector3(sin(i * 2.3) * 0.25, 0, cos(i * 1.7) * 0.25)
		q.y = sol.hauteur(q.x, q.z) + 0.045
		_disque("os", q, large * (0.85 + 0.2 * sin(i * 1.3)), Color(0.5, 0.27, 0.17).darkened(float(i % 3) * 0.05), 7)


func _chemins() -> void:
	# de chaque porte à la rue, de la rue à la place ; l'anneau des rues ; l'allée
	for k in range(PROPRIETAIRES.size()):
		_chemin(points["porte_" + str(PROPRIETAIRES[k])], points["rue_%d" % k])
		_chemin(points["rue_%d" % k], points[_place_proche(points["rue_%d" % k])])
		if k > 0:
			_chemin(points["rue_%d" % k], points["rue_%d" % (k - 1)], 0.8)
	for e in portes_v227:
		var d: Vector3 = e["door"]
		if not bool((e as Dictionary).get("remise", false)):
			_chemin(d, points[_place_proche(d)])
	var prec: Vector3 = points[_place_proche(centre + vers_cratere * 15.0)]
	for k in range(5):
		_chemin(prec, points["allee_%d" % k], 1.5)
		prec = points["allee_%d" % k]
	_chemin(prec, objets["entree"], 1.5)


## Une charrette : une caisse, deux roues, deux brancards.
func _charrette(p: Vector3, tour: float) -> void:
	p.y = sol.hauteur(p.x, p.z)
	var b := Basis(Vector3.UP, tour)
	_boite("bois", p + Vector3(0, 0.95, 0), Vector3(2.2, 0.7, 1.3), BOIS, tour, Vector3(0, 0, 0.06))
	for s in [-1.0, 1.0]:
		_rouage(_outil("fer"), p + b * Vector3(0.1, 0.55, s * 0.78), b * Vector3(0, 0, 1), 0.56, 0.1, 10, BOIS_SOMBRE)
		_tube("bois", p + b * Vector3(1.0, 0.85, s * 0.5), p + b * Vector3(2.5, 0.35, s * 0.5), 0.05, 0.05, BOIS_SOMBRE, 4)
	for j in range(3):
		_boite("fer", p + b * Vector3(-0.6 + j * 0.6, 1.45, 0.1 * j - 0.1), Vector3(0.45, 0.35, 0.5), [ROUILLE, TOLE, Color(0.3, 0.3, 0.34)][j], tour + j * 0.5)


## Une bannière : un mât, une traverse, une toile peinte, la trogne dessus (deux yeux verts).
func _banniere(p: Vector3, vers: Vector3, col: Color) -> void:
	p.y = sol.hauteur(p.x, p.z)
	vers.y = 0.0
	vers = vers.normalized()
	var cote: Vector3 = vers.cross(Vector3.UP).normalized()
	_tube("bois", p + Vector3(0, -0.3, 0), p + Vector3(0.1, 6.2, 0), 0.11, 0.07, BOIS_SOMBRE, 5)
	_tube("bois", p + Vector3(0.1, 5.8, 0) - cote * 0.9, p + Vector3(0.1, 5.8, 0) + cote * 0.9, 0.04, 0.04, BOIS_SOMBRE, 4)
	_boite("toile", p + Vector3(0.1, 4.5, 0) + vers * 0.06, Vector3(1.6, 2.5, 0.04), col, atan2(vers.x, vers.z), Vector3(0.04, 0, 0))
	for s in [-1.0, 1.0]:
		_rond("feu", p + Vector3(0.1, 4.9, 0) + vers * 0.1 + cote * s * 0.32, vers, 0.16, Color(1, 1, 1))
	_boite("toile", p + Vector3(0.1, 4.2, 0) + vers * 0.09, Vector3(0.8, 0.12, 0.02), col.darkened(0.5), atan2(vers.x, vers.z))


## Un bout de clôture de planches de travers, de a à b.
func _cloture(a: Vector3, b: Vector3) -> void:
	var n: int = maxi(2, int(a.distance_to(b) / 0.9))
	for i in range(n + 1):
		var q: Vector3 = a.lerp(b, float(i) / n)
		q.y = sol.hauteur(q.x, q.z)
		var h: float = 1.0 + absf(sin(i * 2.9)) * 0.5
		_boite("bois", q + Vector3(0, h * 0.5 - 0.1, 0), Vector3(0.5, h, 0.07), BOIS.darkened(float(i % 3) * 0.12), atan2((b - a).x, (b - a).z) + PI * 0.5, Vector3(0, 0, sin(i * 1.9) * 0.12))
	var m0: Vector3 = Vector3(a.x, sol.hauteur(a.x, a.z) + 0.7, a.z)
	var m1: Vector3 = Vector3(b.x, sol.hauteur(b.x, b.z) + 0.7, b.z)
	_tube("bois", m0, m1, 0.04, 0.04, BOIS_SOMBRE, 4)


func _bazar() -> void:
	var cote: Vector3 = vers_cratere.cross(Vector3.UP).normalized()
	# des bannières autour de la place, et le long de l'allée
	var cols: Array = [Color(0.6, 0.16, 0.14), Color(0.22, 0.4, 0.2), Color(0.5, 0.4, 0.14), Color(0.34, 0.2, 0.42)]
	for k in range(8):
		var a: float = TAU * k / 8.0 + 0.39
		var bp: Vector3 = W(cos(a) * 23.5, sin(a) * 23.5)
		_banniere(bp, centre - bp, cols[k % 4])
	for k in range(4):
		for s in [-1.0, 1.0]:
			var d: Vector3 = vers_cratere * (36.0 + k * 13.0) + cote * s * 5.6
			_banniere(W(d.x, d.z), -cote * s, cols[(k + (1 if s > 0.0 else 3)) % 4])
	# des clôtures de planches le long de l'allée, entre les bannières
	for k in range(3):
		for s2 in [-1.0, 1.0]:
			var d0: Vector3 = vers_cratere * (38.5 + k * 13.0) + cote * s2 * 5.8
			var d1: Vector3 = vers_cratere * (46.5 + k * 13.0) + cote * s2 * 5.8
			_cloture(W(d0.x, d0.z), W(d1.x, d1.z))
	# des charrettes, des piles de caisses, des tas d'os, des tonneaux, un peu partout
	var rng := RandomNumberGenerator.new()
	rng.seed = 22727
	var poses: int = 0
	var essais: int = 0
	while poses < 46 and essais < 600:
		essais += 1
		var a2: float = rng.randf() * TAU
		var r: float = rng.randf_range(20.0, 78.0)
		var q: Vector3 = W(cos(a2) * r, sin(a2) * r)
		if not _libre(q, 4.2):
			continue
		poses += 1
		match poses % 5:
			0:
				_charrette(q, rng.randf() * TAU)
			1:
				for j in range(3 + poses % 3):
					var c: Vector3 = q + Vector3(rng.randf_range(-0.9, 0.9), 0.35 + (0.7 if j > 2 else 0.0), rng.randf_range(-0.9, 0.9))
					_boite("bois", c, Vector3(0.7, 0.7, 0.7), BOIS.darkened(0.1 * (j % 3)), rng.randf() * TAU)
			2:
				for j in range(6):
					var o: Vector3 = q + Vector3(rng.randf_range(-0.8, 0.8), 0.12, rng.randf_range(-0.8, 0.8))
					_tube("os", o, o + Vector3(rng.randf_range(-0.6, 0.6), 0.1, rng.randf_range(-0.6, 0.6)), 0.06, 0.05, COULEUR_OS.darkened(0.1 * (j % 3)), 4)
				Decor._boule(_outil("os"), q + Vector3(0, 0.3, 0), Vector3(0.28, 0.26, 0.3), 6, COULEUR_OS)
			3:
				for j in range(3):
					var t: Vector3 = q + Vector3(cos(j * 2.1) * 0.6, 0, sin(j * 2.1) * 0.6)
					_tube("bois", t + Vector3(0, -0.1, 0), t + Vector3(0, 1.0, 0), 0.42, 0.38, BOIS.darkened(0.1 * j), 8)
			_:
				_ferraille(q, rng.randf_range(0.9, 1.5), 400 + poses)
	bazar_pose = poses
	# quelques lanternes de plus, sur la place et dans les ruelles
	for k in range(6):
		var a3: float = TAU * k / 6.0 + 0.9
		var lp: Vector3 = W(cos(a3) * 27.0, sin(a3) * 27.0)
		if _libre(lp, 2.0):
			_lanterne(lp)


## Vrai si rien n'est construit autour de « q » (ni bâtiment, ni chemin, ni place assise) à moins de « marge ».
func _libre(q: Vector3, marge: float) -> bool:
	var d: float = Vector2(q.x - centre.x, q.z - centre.z).length()
	if d < 19.0 or d > PALISSADE - 3.0:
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
		if Vector2(mp.x - q.x, mp.z - q.z).length() < marge + 5.5:
			return false
	for e in portes_v227:
		var dp: Vector3 = e["door"]
		if Vector2(dp.x - q.x, dp.z - q.z).length() < marge + 8.0:
			return false
	for nom2 in ["chaudron", "taverne", "bricole", "tas", "boue", "jardin", "etal_1", "etal_2", "etal_3"]:
		var op: Vector3 = objets[nom2]
		if Vector2(op.x - q.x, op.z - q.z).length() < marge + 7.5:
			return false
	# (ni dans l'allée)
	var rel: Vector3 = q - centre
	var le_long: float = rel.dot(vers_cratere)
	var travers: float = absf(rel.dot(vers_cratere.cross(Vector3.UP).normalized()))
	if le_long > 10.0 and travers < 7.5:
		return false
	return true


func zone_at(p: Vector3) -> String:
	var d: float = Vector2(p.x - centre.x, p.z - centre.z).length()
	if d > RAYON:
		return ""
	if d < 20.0:
		return "gr_place"
	return "gr_ville"


func contains(p: Vector3) -> bool:
	return construite and Vector2(p.x - centre.x, p.z - centre.z).length() < RAYON


## La nuit, les feux verts et les braises luisent plus fort ; les lanternes s'allument.
func regler_nuit(n: float) -> void:
	for e in _nuit_mats:
		(e[0] as StandardMaterial3D).emission_energy_multiplier = float(e[1]) * lerpf(0.55, 1.7, n)
	var f: float = clampf((n - 0.25) / 0.5, 0.0, 1.0)
	for l in _lampes:
		(l as OmniLight3D).visible = f > 0.01
		(l as OmniLight3D).light_energy = 2.2 * f
	if _feu != null:
		_feu.light_energy = lerpf(0.5, 1.8, n)
