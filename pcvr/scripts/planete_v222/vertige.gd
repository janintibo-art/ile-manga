extends Node3D
## V236 : Vertige, la ville des Éclats — le peuple des aventuriers —, dans les récifs du vide d'Ysmara (à
## 930 m à l'est du cratère des Arrivées), bâtie au bord du Grand Gouffre. Au milieu, la place du Fanal : un
## grand cristal sur son socle de basalte, qu'on allume chaque soir pour que ceux d'en bas sachent où est le
## haut. Au nord, la halle de la Guilde des Sondeurs (un toit sur des piliers de basalte : le comptoir de
## la greffière, le pupitre du maître, le tableau des descentes, trois tables). Autour : la taverne « Le
## Dernier Piton » et sa terrasse, la forge aux pitons, la table du cartographe (une maquette du Gouffre),
## l'étal d'équipement, quinze maisons d'orgues de basalte coiffées d'un cristal. Au sud, au bord du
## vide : le Grand Treuil et sa nacelle, trois belvédères, une rambarde de cordes. On entre à l'ouest, côté
## cratère, par la Porte des Cordées : deux orgues de basalte, une corde tendue entre elles.
##
## Tout est construit ici, en quelques maillages (un par matière). Ce script donne aussi aux habitants
## leurs chemins (points, graph), leurs places (spots) et leurs portes (doors), comme les autres villes.

const Decor = preload("res://scripts/planete_v222/decor.gd")
const Outils = preload("res://scripts/planete_v222/rover.gd")
const LOCAL := Vector3(904.0, 0.0, 232.0)        # par rapport au centre d'Ysmara
const RAYON := 130.0
const VERS_GOUFFRE := Vector3(-0.196, 0.0, 0.981)

var sol: Node
var centre := Vector3.ZERO                        # le pied du Fanal (monde)
var vers_cratere := Vector3(-1, 0, 0)             # la direction de la Porte des Cordées (l'entrée)
var g := Vector3(0, 0, 1)                         # vers le Gouffre
var e := Vector3(-1, 0, 0)                        # vers l'entrée, d'équerre avec « g »
var points: Dictionary = {}
var graph: Dictionary = {}
var spots: Dictionary = {}
var doors: Dictionary = {}
var objets: Dictionary = {}
var maisons: Array = []                           # {nom, pos, face}
var portes_v236: Array = []                       # les boutiques où l'on entre (pour maisons_v81)
var plaques_perdues: Array = []                   # les cinq plaques de la quête (monde)
var nid: Vector3                                  # V237 : le nid d'araignées de cristal (l'épreuve de cordée)
var nacelle: Node3D                               # la nacelle du Grand Treuil (elle se balance)
var bord_treuil: float = 84.0                     # où commence le vide, sur l'axe du Treuil (m du Fanal)
var _st: Dictionary = {}                          # matière -> SurfaceTool
var _mats: Dictionary = {}
var _nuit_mats: Array = []
var _lampes: Array = []                           # les lampes : la nuit seulement
var _fanal: OmniLight3D
var _rng := RandomNumberGenerator.new()
var construite: bool = false

const PROPRIETAIRES := ["silex", "opale", "gabbro", "scorie", "pyrite", "quartz", "mica", "basalte", "onyx", "druse", "fulgurite", "jais",
	"grenat", "tuf", "geode"]
## Où sont les maisons : [angle en degrés compté de l'entrée vers le Gouffre, rayon].
const MAISONS := [[-22, 62], [-42, 72], [-64, 64], [-84, 76], [-104, 76], [-124, 74], [-144, 64], [-164, 68], [176, 70], [158, 66],
	[138, 68], [118, 60], [64, 58], [44, 68], [22, 62]]
const CRISTAUX := [Color(1.0, 0.78, 0.3), Color(1.0, 0.45, 0.75), Color(0.3, 0.9, 1.0), Color(0.85, 0.95, 1.0), Color(1.0, 0.36, 0.3),
	Color(0.72, 0.45, 1.0), Color(0.4, 1.0, 0.6), Color(0.3, 0.9, 1.0), Color(1.0, 0.78, 0.3), Color(0.85, 0.95, 1.0),
	Color(0.72, 0.45, 1.0), Color(0.4, 1.0, 0.6), Color(1.0, 0.36, 0.3), Color(0.3, 0.9, 1.0), Color(1.0, 0.45, 0.75)]
const BASALTE := Color(0.17, 0.17, 0.21)
const BASALTE_CLAIR := Color(0.27, 0.27, 0.33)
const BOIS := Color(0.4, 0.27, 0.17)
const BOIS_SOMBRE := Color(0.24, 0.16, 0.11)
const LAITON := Color(0.85, 0.65, 0.3)
const TOILE := Color(0.72, 0.64, 0.46)
const CORDE := Color(0.66, 0.55, 0.36)


## Un point de la ville : « ve » mètres vers l'entrée, « vg » mètres vers le Gouffre, posé sur le sol.
func W(ve: float, vg: float, dy: float = 0.0) -> Vector3:
	var p: Vector3 = centre + e * ve + g * vg
	p.y = sol.hauteur(p.x, p.z) + dy
	return p


## Pareil, par un angle (degrés, de l'entrée vers le Gouffre) et un rayon.
func A(deg: float, r: float, dy: float = 0.0) -> Vector3:
	return W(cos(deg_to_rad(deg)) * r, sin(deg_to_rad(deg)) * r, dy)


func _au_sol(p: Vector3, dy: float = 0.0) -> Vector3:
	return Vector3(p.x, sol.hauteur(p.x, p.z) + dy, p.z)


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
		st.set_normal(Vector3.UP)
		_st[cle] = st
	return _st[cle]


func _matieres() -> void:
	_mats = {
		"basalte": Decor._mat(Color(1, 1, 1), 0.82),
		"pave": Decor._mat(Color(1, 1, 1), 0.7),
		"bois": Decor._mat(Color(1, 1, 1), 0.9),
		"toile": Decor._mat(Color(1, 1, 1), 0.85),
		"laiton": Decor._mat(Color(1, 1, 1), 0.38, Color(0, 0, 0), 0.0, 0.75),
		"cristal": Decor._mat(Color(1, 1, 1), 0.12, Color(0.75, 0.85, 1.0), 0.55),
		"fanal": Decor._mat(Color(1.0, 0.86, 0.55), 0.15, Color(1.0, 0.78, 0.4), 0.7),
		"braise": Decor._mat(Color(1.0, 0.55, 0.2), 0.4, Color(1.0, 0.45, 0.12), 1.6),
		"vitre": Decor._mat(Color(1.0, 0.9, 0.6), 0.3, Color(1.0, 0.82, 0.45), 0.5),
	}
	(_mats["cristal"] as StandardMaterial3D).rim_enabled = true
	(_mats["cristal"] as StandardMaterial3D).rim = 0.5
	_nuit_mats = [[_mats["cristal"], 0.45], [_mats["fanal"], 0.7], [_mats["braise"], 1.6], [_mats["vitre"], 0.5]]


func _boite(cle: String, c: Vector3, t: Vector3, col: Color, tour: float = 0.0, penche: Vector3 = Vector3.ZERO) -> void:
	var st: SurfaceTool = _outil(cle)
	st.set_color(col)
	Outils.boite(st, c, t, Basis(Vector3.UP, tour) * Basis.from_euler(penche))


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


## Une orgue de basalte : une colonne à six pans, le dessus plat (un peu de biais), plus claire en haut.
func _orgue(pied: Vector3, r: float, h: float, col: Color = BASALTE, tour: float = 0.0, cle: String = "basalte") -> void:
	var st: SurfaceTool = _outil(cle)
	st.set_smooth_group(-1)
	var haut_c: Color = col.lightened(0.12)
	var pts: Array = []
	for i in range(6):
		var a: float = TAU * i / 6.0 + tour
		pts.append(Vector3(cos(a) * r, 0, sin(a) * r))
	var biais: float = r * 0.18
	for i in range(6):
		var p0: Vector3 = pied + pts[i]
		var p1: Vector3 = pied + pts[(i + 1) % 6]
		var q0: Vector3 = p0 + Vector3(0, h + (pts[i] as Vector3).x / r * biais, 0)
		var q1: Vector3 = p1 + Vector3(0, h + (pts[(i + 1) % 6] as Vector3).x / r * biais, 0)
		for vc in [[p0, col], [q0, haut_c], [p1, col], [p1, col], [q0, haut_c], [q1, haut_c]]:
			st.set_color(vc[1])
			st.add_vertex(vc[0])
		for vc2 in [[pied + Vector3(0, h, 0), haut_c], [q1, haut_c], [q0, haut_c]]:
			st.set_color(vc2[1])
			st.add_vertex(vc2[0])
	st.set_smooth_group(0)


## Un massif de cristaux (une grande lame, des petites autour), de la couleur « col ».
func _cristaux(pied: Vector3, taille: float, col: Color, n: int = 4, cle: String = "cristal") -> void:
	var st: SurfaceTool = _outil(cle)
	# (la boîte à outils des décors colore du bleu au blanc : on teinte après coup, par la couleur du sommet)
	var tmp := SurfaceTool.new()
	tmp.begin(Mesh.PRIMITIVE_TRIANGLES)
	Decor._eclat_v235(tmp, _rng, Vector3.ZERO, Vector3(_rng.randf_range(-0.1, 0.1), 1.0, _rng.randf_range(-0.1, 0.1)), 0.22 * taille, taille, 5)
	for k in range(n):
		var a: float = TAU * (k + _rng.randf_range(-0.2, 0.2)) / maxf(1.0, float(n))
		Decor._eclat_v235(tmp, _rng, Vector3(cos(a), 0, sin(a)) * 0.2 * taille, Vector3(cos(a) * 0.55, 1.0, sin(a) * 0.55), 0.12 * taille, taille * _rng.randf_range(0.35, 0.6), 4)
	tmp.generate_normals()
	var arr: Array = tmp.commit_to_arrays()
	var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var cs: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	var ns: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var idx: Variant = arr[Mesh.ARRAY_INDEX]
	var ordre: PackedInt32Array = idx if idx is PackedInt32Array else PackedInt32Array()
	if ordre.is_empty():
		for i in range(vs.size()):
			ordre.append(i)
	st.set_smooth_group(-1)
	for i in ordre:
		var lum: float = (cs[i].r + cs[i].g + cs[i].b) / 3.0
		st.set_color(Color(col.r * (0.45 + lum * 0.7), col.g * (0.45 + lum * 0.7), col.b * (0.45 + lum * 0.7)))
		st.set_normal(ns[i])
		st.add_vertex(pied + vs[i])
	st.set_smooth_group(0)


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


func _collision_boite(c: Vector3, t: Vector3, tour: float) -> void:
	var b := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = t
	cs.shape = bx
	b.add_child(cs)
	add_child(b)
	b.position = c
	b.rotation.y = tour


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


## L'angle (autour de la verticale) d'une boîte dont la face regarde « face ».
func _tour(face: Vector3) -> float:
	return atan2(face.x, face.z)


# =================================================================== la ville

## La ville se construit en plusieurs fois (une par image, derrière l'éclair du saut) : chaque appel fait
## un morceau ; vrai quand tout est fini.
var _etape: int = 0


func construire_etape(s: Node) -> bool:
	if construite:
		return true
	match _etape:
		0:
			sol = s
			_rng.seed = 2360
			centre = Vector3(sol.centre.x + LOCAL.x, 0.0, sol.centre.z + LOCAL.z)
			centre.y = sol.hauteur(centre.x, centre.z)
			vers_cratere = Vector3(-LOCAL.x, 0.0, -LOCAL.z).normalized()
			g = VERS_GOUFFRE.normalized()
			e = (vers_cratere - g * vers_cratere.dot(g)).normalized()
			_matieres()
			_place()
		1:
			_guilde()
		2:
			_maisons()
		3:
			_taverne()
			_forge()
			_etals()
		4:
			_gouffre()
			_entree()
			_quete()
		5:
			_chemins()
			_bazar()
		_:
			for cle in _st:
				var st: SurfaceTool = _st[cle]
				st.generate_normals()
				var mi := MeshInstance3D.new()
				mi.name = "Vertige_" + str(cle)
				mi.mesh = st.commit()
				mi.material_override = _mats[cle]
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cle in ["basalte", "bois", "toile", "laiton"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.visibility_range_end = 1100.0
				add_child(mi)
			_st.clear()
			construite = true
	_etape += 1
	return construite


func construire(s: Node) -> void:
	while not construire_etape(s):
		pass


## Un piton-lanterne : une tige de fer plantée de biais, un anneau, un éclat de cristal qui pend.
func _piton(p: Vector3, col: Color = Color(0.3, 0.9, 1.0), lampe: bool = true) -> void:
	p = _au_sol(p)
	_tube("laiton", p + Vector3(0, -0.2, 0), p + Vector3(0.18, 2.5, 0.08), 0.05, 0.04, Color(0.3, 0.28, 0.3), 5)
	_tube("laiton", p + Vector3(0.18, 2.5, 0.08), p + Vector3(0.6, 2.62, 0.08), 0.03, 0.03, LAITON, 4)
	_cristaux(p + Vector3(0.6, 2.05, 0.08), 0.5, col, 2)
	if lampe:
		_lampe(p + Vector3(0.6, 2.3, 0.08), col.lerp(Color(1, 1, 1), 0.35), 12.0)


func _banc(b: Vector3, face: Vector3) -> void:
	face.y = 0.0
	face = face.normalized()
	var cote: Vector3 = face.cross(Vector3.UP).normalized()
	_boite("basalte", b + Vector3(0, 0.36, 0), Vector3(2.4, 0.14, 0.6), BASALTE_CLAIR, _tour(face))
	for s in [-1.0, 1.0]:
		_orgue(b + cote * s * 0.85 + Vector3(0, -0.1, 0), 0.26, 0.4, BASALTE, s)


func _tabouret(v: Vector3) -> void:
	_orgue(v + Vector3(0, -0.1, 0), 0.3, 0.5, BASALTE_CLAIR, v.x)


## Une table : un plateau de bois sur une orgue, ses deux tabourets ; rend les deux places.
func _table(c: Vector3, axe: Vector3, nom: String, noeud: String = "") -> void:
	axe.y = 0.0
	axe = axe.normalized()
	_orgue(c + Vector3(0, -0.1, 0), 0.34, 0.78, BASALTE)
	_boite("bois", c + Vector3(0, 0.74, 0), Vector3(1.5, 0.07, 1.0), BOIS, _tour(axe))
	var a: Vector3 = c + axe * 0.95
	var b: Vector3 = c - axe * 0.95
	_tabouret(a)
	_tabouret(b)
	_spot(nom, _au_sol(a, 0.05), c - a, "assis", noeud)
	_spot(nom + "b", _au_sol(b, 0.05), c - b, "assis", noeud)
	# une chope, une carte
	_tube("laiton", c + Vector3(0.3, 0.78, 0.1), c + Vector3(0.3, 0.96, 0.1), 0.06, 0.07, LAITON, 6)
	_boite("toile", c + Vector3(-0.2, 0.785, -0.05), Vector3(0.5, 0.01, 0.36), TOILE, _tour(axe) + 0.3)


func _place() -> void:
	# le pavage : des hexagones de basalte, en rond, quelques-uns plus clairs
	for k in range(70):
		var a: float = k * 0.71
		var r: float = 3.6 + k * 0.26
		_disque("pave", W(cos(a) * r, sin(a) * r, 0.05), 1.15 + float(k % 3) * 0.2, BASALTE_CLAIR.darkened(float(k % 4) * 0.08), 6)
	var noms: Array = []
	for k in range(8):
		var a2: float = TAU * k / 8.0
		noms.append(_pt("place_%d" % k, W(cos(a2) * 15.0, sin(a2) * 15.0, 0.05)))
	for k in range(8):
		_link(noms[k], noms[(k + 1) % 8])
	# le Fanal : un socle d'orgues en gradins, une cage de laiton, le grand cristal
	var p: Vector3 = W(0, 0)
	for k in range(6):
		var a3: float = TAU * k / 6.0
		_orgue(p + Vector3(cos(a3) * 1.5, -0.3, sin(a3) * 1.5), 0.95, 1.0 + float(k % 2) * 0.35, BASALTE, a3)
	_orgue(p + Vector3(0, -0.3, 0), 1.25, 2.1, BASALTE_CLAIR)
	_cristaux(p + Vector3(0, 1.75, 0), 7.5, Color(1.0, 0.9, 0.62), 5, "fanal")
	for k in range(4):
		var a4: float = TAU * k / 4.0 + 0.4
		var d: Vector3 = Vector3(cos(a4), 0, sin(a4))
		_tube("laiton", p + d * 2.0 + Vector3(0, 0.9, 0), p + d * 1.2 + Vector3(0, 6.4, 0), 0.07, 0.05, LAITON, 5)
	_tube("laiton", p + Vector3(0, 6.3, 0), p + Vector3(0, 6.5, 0), 1.35, 1.35, LAITON, 12)
	_tube("laiton", p + Vector3(0, 3.4, 0), p + Vector3(0, 3.55, 0), 1.72, 1.72, LAITON, 12)
	_collision_cylindre(p, 2.4, 3.0)
	objets["fanal"] = p
	_fanal = OmniLight3D.new()
	_fanal.light_color = Color(1.0, 0.88, 0.62)
	_fanal.omni_range = 34.0
	_fanal.light_energy = 0.7
	_fanal.shadow_enabled = false
	add_child(_fanal)
	_fanal.position = p + Vector3(0, 6.0, 0)
	# la Veillée des Retours : quinze places autour du Fanal, un tabouret sur deux
	for k in range(15):
		var a5: float = TAU * k / 15.0 + 0.2
		var v: Vector3 = W(cos(a5) * 6.4, sin(a5) * 6.4)
		if k % 2 == 0:
			_tabouret(v)
		_spot("fanal_%d" % (k + 1), v + Vector3(0, 0.05, 0), centre - v, "assis" if k % 2 == 0 else "debout")
	# trois bancs
	for k in range(3):
		var a6: float = [35.0, 150.0, 255.0][k]
		var b: Vector3 = A(a6, 11.5)
		_banc(b, centre - b)
		_spot("place_banc_%d" % (k + 1), b + Vector3(0, 0.05, 0), centre - b, "assis")
	# quatre pitons-lanternes au bord de la place
	for k in range(4):
		_piton(A(45.0 + k * 90.0, 19.0), [Color(0.3, 0.9, 1.0), Color(1.0, 0.78, 0.3), Color(0.72, 0.45, 1.0), Color(0.4, 1.0, 0.6)][k])


## La halle de la Guilde des Sondeurs : un toit sur des piliers de basalte, ouverte sur la place.
func _guilde() -> void:
	var c: Vector3 = W(-4.0, -42.0)
	var face: Vector3 = g                       # elle regarde la place (et le Gouffre, derrière)
	var cote: Vector3 = e
	var tour: float = _tour(face)
	var L: float = 24.0
	var P: float = 14.0
	var sol_y: float = c.y + 0.35
	# la dalle (une marche au-dessus du sol), le perron
	_boite("pave", Vector3(c.x, sol_y - 0.25, c.z), Vector3(L + 1.0, 0.5, P + 1.0), BASALTE_CLAIR.darkened(0.1), tour)
	_boite("pave", Vector3(c.x, sol_y - 0.42, c.z) + face * (P * 0.5 + 1.1), Vector3(9.0, 0.3, 1.6), BASALTE_CLAIR, tour)
	_collision_boite(Vector3(c.x, sol_y - 0.25, c.z), Vector3(L + 1.0, 0.5, P + 1.0), tour)
	_collision_boite(Vector3(c.x, sol_y - 0.42, c.z) + face * (P * 0.5 + 1.1), Vector3(9.0, 0.3, 1.6), tour)
	var base: Vector3 = Vector3(c.x, sol_y, c.z)
	# dix piliers d'orgues, le mur du fond
	for k in range(5):
		var x: float = -L * 0.5 + 1.0 + k * (L - 2.0) / 4.0
		for z in [P * 0.5 - 0.8, -P * 0.5 + 0.8]:
			var q: Vector3 = base + cote * x + face * z
			if absf(x) < 3.0 and z > 0.0:
				continue
			_orgue(q + Vector3(0, -0.4, 0), 0.6, 6.2, BASALTE, x)
			_collision_cylindre(q, 0.6, 5.8)
	_boite("basalte", base - face * (P * 0.5 - 0.3) + Vector3(0, 2.9, 0), Vector3(L - 2.4, 5.8, 0.5), BASALTE.darkened(0.1), tour)
	_collision_boite(base - face * (P * 0.5 - 0.3) + Vector3(0, 2.9, 0), Vector3(L - 2.4, 5.8, 0.5), tour)
	# le toit : deux pans de bois sombre, une faîtière de laiton, trois lucarnes de cristal
	_boite("bois", base + face * (P * 0.27) + Vector3(0, 7.0, 0), Vector3(L + 2.0, 0.22, P * 0.62), BOIS_SOMBRE, tour, Vector3(0.36, 0, 0))
	_boite("bois", base - face * (P * 0.27) + Vector3(0, 7.0, 0), Vector3(L + 2.0, 0.22, P * 0.62), BOIS_SOMBRE.darkened(0.1), tour, Vector3(-0.36, 0, 0))
	_tube("laiton", base + cote * (L * 0.5 + 1.1) + Vector3(0, 8.42, 0), base - cote * (L * 0.5 + 1.1) + Vector3(0, 8.42, 0), 0.16, 0.16, LAITON, 6)
	for k in range(3):
		_cristaux(base + cote * (-7.0 + k * 7.0) + Vector3(0, 8.35, 0), 1.8, [Color(1.0, 0.78, 0.3), Color(0.3, 0.9, 1.0), Color(1.0, 0.45, 0.75)][k], 3)
	# l'emblème des Sondeurs au fronton : un fil à plomb (une corde, un poids de laiton) dans un anneau
	var fr: Vector3 = base + face * (P * 0.5 + 0.2) + Vector3(0, 6.1, 0)
	_tube("laiton", fr - face * 0.1, fr + face * 0.1, 1.0, 1.0, LAITON, 14)
	_rond("basalte", fr + face * 0.11, face, 0.86, BASALTE.darkened(0.2))
	_tube("toile", fr + face * 0.14 + Vector3(0, 0.7, 0), fr + face * 0.14 + Vector3(0, -0.25, 0), 0.03, 0.03, CORDE, 4)
	Decor._prisme(_outil("laiton"), fr + face * 0.14 + Vector3(0, -0.2, 0), Vector3.DOWN, 0.16, 0.5, 6, LAITON)
	# deux bannières de chaque côté de l'entrée
	for s in [-1.0, 1.0]:
		var bq: Vector3 = base + cote * s * 3.6 + face * (P * 0.5 - 0.7)
		_orgue(bq + Vector3(0, -0.4, 0), 0.6, 6.2, BASALTE, s)
		_collision_cylindre(bq, 0.6, 5.8)
		_boite("toile", bq + face * 0.66 + Vector3(0, 3.6, 0), Vector3(0.9, 3.0, 0.04), Color(0.55, 0.14, 0.12), tour)
		_rond("laiton", bq + face * 0.69 + Vector3(0, 4.2, 0), face, 0.28, LAITON)
	objets["guilde"] = base + face * (P * 0.5 + 2.0)
	# les chemins de la halle : le perron, l'allée du milieu
	var perron: String = _pt("guilde_seuil", _au_sol(base + face * (P * 0.5 + 2.6), 0.05))
	_link(perron, _place_proche(points[perron]))
	var dedans: String = _pt("guilde_milieu", base + face * 1.0 + Vector3(0, 0.05, 0))
	_link(perron, dedans)
	var fond: String = _pt("guilde_fond", base - face * 3.2 + Vector3(0, 0.05, 0))
	_link(dedans, fond)
	var gauche: String = _pt("guilde_gauche", base + cote * 7.0 + face * 0.5 + Vector3(0, 0.05, 0))
	var droite: String = _pt("guilde_droite", base - cote * 7.0 + face * 0.5 + Vector3(0, 0.05, 0))
	_link(dedans, gauche)
	_link(dedans, droite)
	_spot("guilde_perron", _au_sol(base + face * (P * 0.5 + 2.4) + cote * 2.6, 0.05), face, "debout", perron)
	# le comptoir de la greffière (au fond, à gauche), son grand registre, le tableau des descentes derrière
	var cp: Vector3 = base - face * 3.6 + cote * 4.5
	_boite("bois", cp + Vector3(0, 0.55, 0), Vector3(4.2, 1.1, 0.8), BOIS, tour)
	_boite("laiton", cp + Vector3(0, 1.12, 0), Vector3(4.4, 0.06, 0.95), LAITON, tour)
	_boite("toile", cp + cote * 0.6 + Vector3(0, 1.2, 0), Vector3(0.8, 0.1, 0.6), Color(0.86, 0.82, 0.7), tour, Vector3(0.12, 0, 0))
	_collision_boite(cp + Vector3(0, 0.55, 0), Vector3(4.2, 1.1, 0.8), tour)
	_spot("guilde_comptoir", cp - face * 1.1 + Vector3(0, 0.05, 0), face, "comptoir", fond)
	var tb: Vector3 = base - face * (P * 0.5 - 0.62) + cote * 4.5 + Vector3(0, 3.0, 0)
	_boite("bois", tb, Vector3(6.0, 3.2, 0.12), BOIS_SOMBRE, tour)
	for i in range(4):
		for j in range(3):
			var pl: Vector3 = tb + cote * (-2.1 + i * 1.4) + Vector3(0, 0.95 - j * 0.95, 0) + face * 0.08
			_boite("laiton" if (i + j) % 3 != 0 else "toile", pl, Vector3(1.0, 0.62, 0.04), LAITON.darkened(0.1 * ((i * 3 + j) % 3)) if (i + j) % 3 != 0 else TOILE, tour, Vector3(0, 0, sin(i * 2.0 + j) * 0.05))
	objets["tableau"] = cp + face * 2.2
	_spot("guilde_tableau", cp + face * 2.0 + cote * 2.4 + Vector3(0, 0.05, 0), -face, "debout", fond)
	# le pupitre du maître (au fond, à droite), une maquette du Gouffre sur son socle
	var mp: Vector3 = base - face * 3.4 - cote * 5.5
	_orgue(mp + Vector3(0, -0.3, 0), 0.5, 1.35, BASALTE_CLAIR)
	_boite("bois", mp + Vector3(0, 1.12, 0) + face * 0.1, Vector3(1.5, 0.08, 1.0), BOIS, tour, Vector3(0.3, 0, 0))
	_spot("guilde_maitre", mp - face * 1.0 + Vector3(0, 0.05, 0), face, "debout", fond)
	var mq: Vector3 = base - face * 3.8 - cote * 9.0
	_orgue(mq + Vector3(0, -0.3, 0), 0.9, 1.2, BASALTE)
	for k in range(4):
		_orgue(mq + Vector3(cos(k * 1.6) * 0.42, 0.9, sin(k * 1.6) * 0.42), 0.26, 0.3 + k * 0.16, BASALTE_CLAIR, k)
	_cristaux(mq + Vector3(0.2, 0.92, -0.2), 0.5, Color(0.3, 0.9, 1.0), 2)
	# trois tables, deux places chacune
	for k in range(3):
		_table(base + cote * (-7.5 + k * 6.6) + face * (2.4 if k != 1 else 3.6), cote if k != 1 else face, "guilde_table_%d" % (k + 1), dedans if k == 1 else (droite if k == 0 else gauche))
	# deux lampes sous le toit
	_lampe(base + cote * 6.0 + Vector3(0, 4.6, 0), Color(1.0, 0.85, 0.55), 15.0)
	_lampe(base - cote * 6.0 + Vector3(0, 4.6, 0), Color(1.0, 0.85, 0.55), 15.0)


## Une maison d'Éclat : un bouquet d'orgues de basalte (la plus grosse au milieu, creuse), un toit en
## gradins, un cristal de la couleur de son habitant, une porte ronde de bois cerclée de laiton, un hublot.
func _maison(p: Vector3, face: Vector3, taille: float, cristal: Color, k: int) -> Vector3:
	face.y = 0.0
	face = face.normalized()
	var cote: Vector3 = face.cross(Vector3.UP).normalized()
	var r: float = 4.1 * taille
	var h: float = 4.2 * taille
	var bas: Vector3 = p + Vector3(0, -0.5, 0)
	_orgue(bas, r, h + 0.5, BASALTE.lightened(0.03 * (k % 3)), k * 0.4)
	# les orgues accolées, de hauteurs inégales (le dos et les côtés : la façade reste libre)
	for j in range(7):
		var a: float = _tour(face) + PI * 0.5 + 0.5 + j * 0.62
		var d: Vector3 = Vector3(sin(a), 0, cos(a))
		if d.dot(face) > 0.55:
			continue
		var rr: float = r * (0.38 + 0.12 * float((j + k) % 3))
		# (derrière, elles montent plus haut que la maison : une silhouette de tuyaux d'orgue)
		var derriere: float = clampf(-d.dot(face), 0.0, 1.0)
		_orgue(bas + d * (r * 0.86), rr, h * (0.55 + 0.22 * float((j * 2 + k) % 4) + derriere * 0.75), BASALTE.darkened(0.06 * (j % 3)), j * 0.7)
	# le toit : deux gradins plus étroits, puis le cristal
	_orgue(p + Vector3(0, h - 0.2, 0), r * 0.7, 0.9, BASALTE_CLAIR.darkened(0.15), k * 0.4 + 0.5)
	_orgue(p + Vector3(0, h + 0.5, 0), r * 0.4, 0.7, BASALTE_CLAIR, k * 0.4)
	_cristaux(p + Vector3(0, h + 1.1, 0), 2.2 * taille, cristal, 3)
	# la porte ronde, son cercle de laiton, le hublot qui luit, le seuil
	var porte: Vector3 = p + face * (r * 0.87 + 0.04) + Vector3(0, 1.2, 0)
	# deux lames de cristal de part et d'autre de la porte, comme des lanternes
	for sx in [-1.0, 1.0]:
		_cristaux(_au_sol(p + face * (r * 0.9) + cote * sx * 1.7, -0.1), 1.1, cristal, 1)
	_rond("laiton", porte, face, 0.98, LAITON, 1.18)
	_rond("bois", porte + face * 0.03, face, 0.84, BOIS_SOMBRE, 1.2)
	_rond("laiton", porte + face * 0.05 + cote * 0.45, face, 0.07, LAITON)
	_rond("vitre", porte + cote * (r * 0.5) + Vector3(0, 1.3, 0) - face * 0.25, (face + cote * 0.5).normalized(), 0.34, Color(1, 1, 1))
	var seuil: Vector3 = _au_sol(p + face * (r * 0.87 + 1.5))
	_boite("pave", _au_sol(p + face * (r * 0.87 + 0.7), 0.06), Vector3(1.9, 0.14, 1.3), BASALTE_CLAIR, _tour(face))
	_collision_cylindre(Vector3(p.x, p.y - 0.3, p.z), r * 0.98, h + 1.2)
	return seuil + face * 0.5


func _maisons() -> void:
	var n: int = PROPRIETAIRES.size()
	var prec: String = ""
	for k in range(n):
		var deg: float = float(MAISONS[k][0])
		var r: float = float(MAISONS[k][1])
		var p: Vector3 = A(deg, r)
		var face: Vector3 = centre - p
		var taille: float = 1.0 + float((k * 7) % 5) * 0.05
		var seuil: Vector3 = _maison(p, face, taille, CRISTAUX[k], k)
		seuil.y = sol.hauteur(seuil.x, seuil.z) + 0.05
		var nom: String = "porte_" + str(PROPRIETAIRES[k])
		doors[nom] = _pt(nom, seuil)
		maisons.append({"nom": nom, "pos": p, "face": face.normalized()})
		# la rue : un anneau à mi-chemin de la place (deux maisons voisines se rejoignent par là)
		var rue: String = _pt("rue_%d" % k, A(deg, minf(r - 22.0, 40.0), 0.05))
		_link(nom, rue)
		_link(rue, _place_proche(points[rue]))
		if prec != "" and (points[rue] as Vector3).distance_to(points[prec]) < 34.0:
			_link(rue, prec)
		prec = rue
		if k < 8:
			var rp: Vector3 = (points[rue] as Vector3) + face.normalized().rotated(Vector3.UP, 1.3) * 1.6
			_spot("rue_spot_%d" % k, _au_sol(rp, 0.05), centre - rp, "debout", rue)
		if k % 2 == 0:
			_piton(seuil + face.normalized().rotated(Vector3.UP, 1.2) * 2.4, CRISTAUX[k], k % 4 == 0)


## « Le Dernier Piton » : une grosse maison d'orgues, une terrasse sous un auvent de toile, le comptoir dehors.
func _taverne() -> void:
	var p: Vector3 = A(190.0, 45.0)
	var face: Vector3 = (centre - p)
	face.y = 0.0
	face = face.normalized()
	var cote: Vector3 = face.cross(Vector3.UP).normalized()
	var seuil: Vector3 = _maison(p, face, 1.5, Color(0.3, 0.9, 1.0), 31)
	objets["taverne"] = seuil
	portes_v236.append({"door": _au_sol(seuil, 0.05), "out": face, "metier": "cafe", "proprio": "gabbro", "nom": "au Dernier Piton", "enseigne": "Le Dernier Piton"})
	var rue: String = _pt("taverne_seuil", _au_sol(seuil + face * 1.5, 0.05))
	_link(rue, _place_proche(points[rue]))
	# l'enseigne : un piton géant planté de biais dans la façade, une chope de laiton qui pend
	var en: Vector3 = p + face * 5.2 + Vector3(0, 6.2, 0)
	_tube("laiton", en - face * 1.4 + Vector3(0, 0.6, 0), en + face * 1.6 + Vector3(0, -0.2, 0), 0.14, 0.06, Color(0.3, 0.28, 0.3), 6)
	_tube("laiton", en + face * 1.4 + Vector3(0, -0.2, 0), en + face * 1.4 + Vector3(0, -0.9, 0), 0.02, 0.02, LAITON, 3)
	_tube("laiton", en + face * 1.4 + Vector3(0, -1.5, 0), en + face * 1.4 + Vector3(0, -0.9, 0), 0.26, 0.3, LAITON, 8)
	# la terrasse, à droite de la porte : l'auvent sur quatre perches, le comptoir, trois tables
	var t: Vector3 = _au_sol(p + cote * 9.5 + face * 3.0)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var pq: Vector3 = _au_sol(t + cote * sx * 4.6 + face * sz * 3.4)
			_tube("bois", pq + Vector3(0, -0.2, 0), pq + Vector3(0, 3.4 + (0.5 if sz < 0.0 else 0.0), 0), 0.09, 0.08, BOIS_SOMBRE, 5)
	_boite("toile", t + Vector3(0, 3.62, 0), Vector3(9.8, 0.06, 7.4), Color(0.6, 0.2, 0.16), _tour(face), Vector3(0.07, 0, 0))
	for k in range(3):
		_boite("toile", t + cote * (-3.2 + k * 3.2) + Vector3(0, 3.66, 0), Vector3(0.9, 0.06, 7.4), TOILE, _tour(face), Vector3(0.07, 0, 0))
	var cp: Vector3 = _au_sol(t - face * 2.5)
	_boite("bois", cp + Vector3(0, 0.55, 0), Vector3(5.0, 1.1, 0.8), BOIS, _tour(face))
	_boite("basalte", cp + Vector3(0, 1.12, 0), Vector3(5.2, 0.07, 0.95), BASALTE_CLAIR, _tour(face))
	for k in range(3):
		_tube("bois", cp + cote * (-1.6 + k * 1.6) - face * 1.6 + Vector3(0, -0.1, 0), cp + cote * (-1.6 + k * 1.6) - face * 1.6 + Vector3(0, 1.0, 0), 0.42, 0.38, BOIS.darkened(0.1 * k), 8)
	_collision_boite(cp + Vector3(0, 0.55, 0), Vector3(5.0, 1.1, 0.8), _tour(face))
	_spot("taverne_comptoir", _au_sol(cp - face * 1.0, 0.05), face, "comptoir", rue)
	for k in range(3):
		var tc: Vector3 = _au_sol(t + cote * (-3.0 + k * 3.0) + face * 1.2)
		_orgue(tc + Vector3(0, -0.1, 0), 0.34, 0.78, BASALTE)
		_boite("bois", tc + Vector3(0, 0.74, 0), Vector3(1.3, 0.07, 1.3), BOIS, _tour(face) + 0.4)
		var tv: Vector3 = tc + face * 1.0
		_tabouret(tv)
		_tabouret(tc - face * 1.0 + cote * 0.3)
		_spot("taverne_table_%d" % (k + 1), _au_sol(tv, 0.05), tc - tv, "assis", rue)
	_lampe(t + Vector3(0, 2.8, 0), Color(1.0, 0.8, 0.5), 14.0)


## La forge aux pitons : un four d'orgues qui rougeoie, l'enclume, des pitons en bottes, un bac à tremper.
func _forge() -> void:
	var p: Vector3 = A(146.0, 44.0)
	var face: Vector3 = centre - p
	face.y = 0.0
	face = face.normalized()
	var cote: Vector3 = face.cross(Vector3.UP).normalized()
	# le four : trois orgues, une gueule de braise, la cheminée
	for k in range(3):
		_orgue(p - face * 1.6 + cote * (-1.5 + k * 1.5) + Vector3(0, -0.4, 0), 1.0, 2.6 + (1.8 if k == 1 else 0.0), BASALTE.darkened(0.1), k)
	_rond("braise", p - face * 0.72 + Vector3(0, 1.0, 0), face, 0.55, Color(1, 1, 1), 0.8)
	_tube("basalte", p - face * 1.6 + Vector3(0, 4.0, 0), p - face * 1.6 + Vector3(0.2, 6.2, 0), 0.5, 0.36, BASALTE.darkened(0.25), 6)
	_collision_cylindre(_au_sol(p - face * 1.6), 2.3, 3.0)
	# l'auvent de bois sur deux perches
	for s in [-1.0, 1.0]:
		var pq: Vector3 = _au_sol(p + face * 2.8 + cote * s * 3.2)
		_tube("bois", pq + Vector3(0, -0.2, 0), pq + Vector3(0, 3.3, 0), 0.1, 0.09, BOIS_SOMBRE, 5)
	_boite("bois", p + face * 0.9 + Vector3(0, 3.7, 0), Vector3(7.4, 0.14, 5.0), BOIS_SOMBRE, _tour(face), Vector3(-0.16, 0, 0))
	# l'enclume sur son billot, le marteau, le bac
	var en: Vector3 = _au_sol(p + face * 1.6 + cote * 0.4)
	_tube("bois", en + Vector3(0, -0.1, 0), en + Vector3(0, 0.6, 0), 0.4, 0.38, BOIS, 8)
	_boite("laiton", en + Vector3(0, 0.78, 0), Vector3(0.9, 0.3, 0.36), Color(0.22, 0.22, 0.25), _tour(cote))
	_boite("laiton", en + Vector3(0, 1.0, 0) + cote * 0.25, Vector3(0.3, 0.14, 0.14), Color(0.3, 0.3, 0.34), _tour(cote) + 0.5)
	objets["forge"] = en
	var bac: Vector3 = _au_sol(p + face * 0.6 - cote * 2.6)
	_tube("bois", bac + Vector3(0, -0.1, 0), bac + Vector3(0, 0.75, 0), 0.6, 0.66, BOIS.darkened(0.1), 9)
	_disque("vitre", bac + Vector3(0, 0.62, 0), 0.58, Color(0.3, 0.5, 0.6), 9)
	# des bottes de pitons contre le four, des rouleaux de corde
	for k in range(5):
		var bq: Vector3 = _au_sol(p - face * 0.2 + cote * (2.2 + k * 0.22))
		_tube("laiton", bq + Vector3(0, 0.0, 0), bq + Vector3(0.1 * sin(k * 2.0), 1.3, -0.25), 0.03, 0.02, Color(0.34, 0.32, 0.34), 4)
	_rouleau(p + face * 3.4 - cote * 2.2)
	var rue: String = _pt("forge_seuil", _au_sol(p + face * 4.6, 0.05))
	_link(rue, _place_proche(points[rue]))
	_spot("forge", _au_sol(en + face * 0.9, 0.05), -face, "forger", rue)
	_spot("forge_2", _au_sol(p + face * 3.6 + cote * 2.4, 0.05), -face, "debout", rue)
	_lampe(p + face * 0.4 + Vector3(0, 1.6, 0), Color(1.0, 0.55, 0.25), 13.0)


## Un rouleau de corde posé à terre.
func _rouleau(p: Vector3) -> void:
	p = _au_sol(p)
	for k in range(3):
		_tube("toile", p + Vector3(0, 0.08 + k * 0.13, 0), p + Vector3(0, 0.2 + k * 0.13, 0), 0.42 - k * 0.03, 0.42 - k * 0.03, CORDE.darkened(0.08 * k), 9)


## Un étal sous une tente : quatre perches, une toile à deux pans, une table.
func _tente(p: Vector3, face: Vector3, col: Color) -> Array:
	face.y = 0.0
	face = face.normalized()
	var cote: Vector3 = face.cross(Vector3.UP).normalized()
	p = _au_sol(p)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var pq: Vector3 = _au_sol(p + cote * sx * 2.8 + face * sz * 2.0)
			_tube("bois", pq + Vector3(0, -0.2, 0), pq + Vector3(0, 2.7, 0), 0.08, 0.07, BOIS_SOMBRE, 5)
	_boite("toile", p + cote * 1.5 + Vector3(0, 3.15, 0), Vector3(3.4, 0.05, 4.6), col, _tour(face), Vector3(0, 0, -0.32))
	_boite("toile", p - cote * 1.5 + Vector3(0, 3.15, 0), Vector3(3.4, 0.05, 4.6), col.darkened(0.15), _tour(face), Vector3(0, 0, 0.32))
	_boite("bois", p + face * 1.0 + Vector3(0, 0.8, 0), Vector3(4.6, 0.1, 1.3), BOIS, _tour(face))
	for s in [-1.0, 1.0]:
		_orgue(_au_sol(p + face * 1.0 + cote * s * 1.8, -0.1), 0.3, 0.86, BASALTE)
	_collision_boite(p + face * 1.0 + Vector3(0, 0.45, 0), Vector3(4.6, 0.9, 1.3), _tour(face))
	return [p, face, cote]


func _etals() -> void:
	# la table du cartographe : une maquette du Gouffre (des orgues en creux), des rouleaux de cartes
	var q: Vector3 = A(-43.0, 38.0)
	var t: Array = _tente(q, centre - q, Color(0.2, 0.36, 0.26))
	var p: Vector3 = t[0]
	var face: Vector3 = t[1]
	var cote: Vector3 = t[2]
	for k in range(7):
		_orgue(p + face * 1.0 + cote * (-1.5 + k * 0.5) + Vector3(0, 0.84, 0), 0.24, 0.08 + absf(3 - k) * 0.11, BASALTE_CLAIR, k)
	_cristaux(p + face * 1.0 + Vector3(0, 0.86, 0), 0.3, Color(0.72, 0.45, 1.0), 1)
	for k in range(4):
		_tube("toile", p + face * 0.6 + cote * (1.3 + k * 0.16) + Vector3(0, 0.9, 0), p + face * 1.45 + cote * (1.35 + k * 0.16) + Vector3(0, 0.92, 0), 0.06, 0.06, TOILE.darkened(0.05 * k), 5)
	objets["cartes"] = p + face * 2.4
	var rue: String = _pt("cartes_seuil", _au_sol(p + face * 3.2, 0.05))
	_link(rue, _place_proche(points[rue]))
	_spot("cartes", _au_sol(p - face * 0.1, 0.05), face, "comptoir", rue)
	_spot("cartes_2", _au_sol(p + face * 2.4 + cote * 1.2, 0.05), -face, "debout", rue)
	# l'étal d'équipement : des cordes pendues, des lanternes de cristal, des fioles, des caisses
	q = A(39.0, 38.0)
	t = _tente(q, centre - q, Color(0.7, 0.5, 0.22))
	p = t[0]
	face = t[1]
	cote = t[2]
	for k in range(5):
		var hq: Vector3 = p + cote * (-2.2 + k * 1.1) - face * 1.9 + Vector3(0, 2.6, 0)
		_tube("toile", hq, hq + Vector3(0, -0.9 - 0.2 * (k % 2), 0), 0.12, 0.12, CORDE.darkened(0.06 * k), 7)
	for k in range(4):
		_cristaux(p + face * 1.0 + cote * (-1.6 + k * 1.05) + Vector3(0, 0.86, 0), 0.34, [Color(0.3, 0.9, 1.0), Color(0.4, 1.0, 0.6), Color(1.0, 0.78, 0.3), Color(1.0, 0.45, 0.75)][k], 1)
	for k in range(3):
		_boite("bois", _au_sol(p - face * 0.4 + cote * (3.6 + (k % 2) * 0.2), 0.35 + (k / 2) * 0.7), Vector3(0.9, 0.7, 0.9), BOIS.darkened(0.1 * k), _tour(face) + k * 0.3)
	_rouleau(p + face * 2.2 - cote * 3.2)
	objets["equipement"] = p + face * 2.4
	var rue2: String = _pt("equipement_seuil", _au_sol(p + face * 3.2, 0.05))
	_link(rue2, _place_proche(points[rue2]))
	_spot("equipement", _au_sol(p - face * 0.1, 0.05), face, "comptoir", rue2)
	_spot("equipement_2", _au_sol(p + face * 2.4 - cote * 1.2, 0.05), -face, "debout", rue2)


## Où commence le vide, à « ve » mètres de l'axe du Treuil (m du Fanal, vers le Gouffre).
func bord(ve: float) -> float:
	for s in range(40, 170):
		var p: Vector3 = centre + e * ve + g * float(s)
		if sol.dans_le_vide(p.x, p.z) or sol.hauteur(p.x, p.z) < centre.y - 40.0:
			return float(s)
	return 170.0


## Le bord du Gouffre : le Grand Treuil et sa nacelle au-dessus du vide, trois belvédères, la rambarde.
func _gouffre() -> void:
	bord_treuil = bord(0.0)
	# le chemin de la place au Treuil
	var prec: String = _place_proche(centre + g * 15.0)
	for k in range(4):
		var nom: String = _pt("gouffre_%d" % k, W(sin(k * 1.1) * 1.5, 26.0 + k * (bord_treuil - 36.0) / 3.0, 0.05))
		_link(prec, nom)
		prec = nom
		if k > 0:
			for s in [-1.0, 1.0]:
				_piton(W(s * 3.4, 26.0 + k * (bord_treuil - 36.0) / 3.0 - 4.0), Color(0.3, 0.9, 1.0), s > 0.0 and k == 2)
	# le Treuil : deux montants d'orgues, un tambour de bois et sa corde, une flèche au-dessus du vide
	var t: Vector3 = W(0.0, bord_treuil - 5.5)
	for s in [-1.0, 1.0]:
		_orgue(_au_sol(t + e * s * 2.6, -0.4), 0.8, 5.2, BASALTE, s)
		_collision_cylindre(_au_sol(t + e * s * 2.6), 0.8, 5.0)
	_tube("bois", t + e * 2.9 + Vector3(0, 3.2, 0), t - e * 2.9 + Vector3(0, 3.2, 0), 0.75, 0.75, BOIS, 10)
	_tube("toile", t + e * 1.5 + Vector3(0, 3.2, 0), t - e * 1.5 + Vector3(0, 3.2, 0), 0.86, 0.86, CORDE, 10)
	# la manivelle (une roue à poignées)
	var mv: Vector3 = t + e * 3.5 + Vector3(0, 3.2, 0)
	_tube("laiton", mv - e * 0.1, mv + e * 0.1, 1.3, 1.3, LAITON, 12)
	for k in range(6):
		var a: float = TAU * k / 6.0
		_tube("bois", mv + e * 0.12, mv + e * 0.12 + (g * cos(a) + Vector3.UP * sin(a)) * 1.65, 0.05, 0.05, BOIS_SOMBRE, 4)
	# la flèche : deux poutres qui avancent au-dessus du vide, une poulie au bout
	var bout: Vector3 = t + g * 11.5 + Vector3(0, 7.2, 0)
	for s in [-1.0, 1.0]:
		_tube("bois", t + e * s * 2.2 + Vector3(0, 5.0, 0), bout + e * s * 0.4, 0.2, 0.14, BOIS_SOMBRE, 6)
	_tube("bois", t + Vector3(0, 0.2, 0) + g * 1.0, bout - g * 3.0 + Vector3(0, -0.6, 0), 0.16, 0.12, BOIS_SOMBRE, 5)
	_tube("laiton", bout - e * 0.5, bout + e * 0.5, 0.4, 0.4, LAITON, 10)
	_tube("toile", t + Vector3(0, 4.0, 0), bout + Vector3(0, 0.35, 0), 0.05, 0.05, CORDE, 4)
	# la nacelle : un panier de bois cerclé de laiton, pendu à sa corde (elle se balance : un nœud à part)
	nacelle = Node3D.new()
	nacelle.name = "Nacelle"
	add_child(nacelle)
	nacelle.position = bout
	var stn := SurfaceTool.new()
	stn.begin(Mesh.PRIMITIVE_TRIANGLES)
	stn.set_normal(Vector3.UP)
	stn.set_color(CORDE)
	Outils.tube(stn, Vector3(0, -0.3, 0), Vector3(0, -5.2, 0), 0.05, 0.05, 4)
	stn.set_color(BOIS)
	Outils.boite(stn, Vector3(0, -7.3, 0), Vector3(2.2, 0.14, 2.2))
	for s in [-1.0, 1.0]:
		Outils.boite(stn, Vector3(s * 1.05, -6.7, 0), Vector3(0.1, 1.2, 2.2))
		Outils.boite(stn, Vector3(0, -6.7, s * 1.05), Vector3(2.2, 1.2, 0.1))
		for s2 in [-1.0, 1.0]:
			stn.set_color(CORDE)
			Outils.tube(stn, Vector3(s * 1.0, -6.1, s2 * 1.0), Vector3(0, -5.2, 0), 0.03, 0.03, 3)
			stn.set_color(BOIS)
	stn.set_color(LAITON)
	Outils.tube(stn, Vector3(0, -6.12, 0), Vector3(0, -6.02, 0), 1.6, 1.6, 4)
	stn.generate_normals()
	var mn := MeshInstance3D.new()
	mn.mesh = stn.commit()
	mn.material_override = _mats["bois"]
	nacelle.add_child(mn)
	objets["treuil"] = _au_sol(t - g * 2.5)
	_spot("treuil", _au_sol(t + e * 4.6 - g * 0.6, 0.05), -e, "debout", prec)
	_spot("treuil_2", _au_sol(t - e * 4.2 - g * 2.6, 0.05), g, "debout", prec)
	_lampe(t + Vector3(0, 5.6, 0), Color(0.6, 0.95, 1.0), 16.0)
	# la rambarde de cordes le long du bord : des pitons tous les 5 m, deux cordes
	var avant: Vector3 = Vector3.ZERO
	var a_avant: bool = false
	for k in range(-17, 18):
		var ve: float = k * 5.0
		if absf(ve) < 4.0:
			a_avant = false
			continue
		var b: float = bord(ve)
		if b > 160.0:
			a_avant = false
			continue
		var pq: Vector3 = W(ve, b - 2.2)
		_tube("laiton", pq + Vector3(0, -0.3, 0), pq + Vector3(0, 1.25, 0), 0.05, 0.04, Color(0.3, 0.28, 0.3), 5)
		if a_avant:
			for hh in [0.65, 1.15]:
				_tube("toile", avant + Vector3(0, hh, 0), pq + Vector3(0, hh, 0), 0.03, 0.03, CORDE, 3)
		avant = pq
		a_avant = true
	# trois belvédères : une dalle au bord, un banc, une longue-vue de laiton sur son pied
	var bv: Array = [-38.0, 34.0, -78.0]
	for k in range(3):
		var ve2: float = float(bv[k])
		var b2: float = bord(ve2)
		var c: Vector3 = W(ve2, b2 - 6.0)
		for j in range(7):
			_disque("pave", c + Vector3(cos(j * 0.9) * 2.0, 0.06, sin(j * 0.9) * 2.0) * (0.0 if j == 0 else 1.0), 1.5, BASALTE_CLAIR.darkened(0.06 * (j % 3)), 6)
		var lv: Vector3 = _au_sol(c + g * 2.2 + e * 1.2)
		_tube("laiton", lv + Vector3(0, -0.1, 0), lv + Vector3(0, 1.3, 0), 0.05, 0.04, LAITON, 5)
		_tube("laiton", lv + Vector3(0, 1.4, 0) - g * 0.45, lv + Vector3(0, 1.25, 0) + g * 0.55, 0.07, 0.11, LAITON, 7)
		var nom2: String = _pt("belvedere_%d_pt" % (k + 1), _au_sol(c - g * 2.0, 0.05))
		# (les deux premiers rejoignent le chemin du Treuil ; le troisième, plus loin, passe par le premier)
		_link(nom2, prec if k < 2 else "belvedere_1_pt")
		_spot("belvedere_%d" % (k + 1), _au_sol(c + g * 1.4, 0.05), g, "observer" if k != 1 else "debout", nom2)
		objets["belvedere_%d" % (k + 1)] = c
		_piton(c - g * 2.6 - e * 2.6, [Color(0.4, 1.0, 0.6), Color(1.0, 0.78, 0.3), Color(0.72, 0.45, 1.0)][k], k == 0)


## La Porte des Cordées et son allée, côté cratère.
func _entree() -> void:
	var prec: String = _place_proche(centre + e * 15.0)
	for k in range(5):
		var nom: String = _pt("allee_%d" % k, W(28.0 + k * 17.0, sin(k * 0.9) * 2.0, 0.05))
		_link(prec, nom)
		prec = nom
		if k < 4 and k % 2 == 1:
			for s in [-1.0, 1.0]:
				_piton(W(33.0 + k * 17.0, s * 3.8), Color(1.0, 0.78, 0.3), s > 0.0)
	var gp: Vector3 = W(100.0, 0.0)
	for s in [-1.0, 1.0]:
		# deux bouquets d'orgues, la plus haute coiffée d'un cristal
		var b: Vector3 = _au_sol(gp + g * s * 5.2)
		_orgue(b + Vector3(0, -0.5, 0), 1.3, 8.4, BASALTE, s)
		_orgue(b + g * s * 1.9 + Vector3(0, -0.5, 0), 1.0, 5.6, BASALTE.darkened(0.08), s + 1.0)
		_orgue(b + e * 1.6 + g * s * 0.9 + Vector3(0, -0.5, 0), 0.85, 3.6, BASALTE_CLAIR.darkened(0.2), s + 2.0)
		_orgue(b - e * 1.5 + g * s * 1.0 + Vector3(0, -0.5, 0), 0.9, 4.4, BASALTE, s + 3.0)
		_cristaux(b + Vector3(0, 7.9, 0), 2.6, Color(1.0, 0.78, 0.3) if s > 0.0 else Color(0.3, 0.9, 1.0), 3)
		_collision_cylindre(b, 2.2, 6.0)
	# la corde tendue entre les deux, ses fanions
	var c0: Vector3 = _au_sol(gp + g * 5.2) + Vector3(0, 7.0, 0)
	var c1: Vector3 = _au_sol(gp - g * 5.2) + Vector3(0, 7.0, 0)
	for j in range(10):
		var f0: float = j / 10.0
		var f1: float = (j + 1) / 10.0
		var m0: Vector3 = c0.lerp(c1, f0) - Vector3(0, sin(f0 * PI) * 1.4, 0)
		var m1: Vector3 = c0.lerp(c1, f1) - Vector3(0, sin(f1 * PI) * 1.4, 0)
		_tube("toile", m0, m1, 0.04, 0.04, CORDE, 3)
		if j > 0:
			_boite("toile", m0 + Vector3(0, -0.36, 0), Vector3(0.04, 0.6, 0.42), [Color(0.62, 0.16, 0.13), Color(0.85, 0.65, 0.3), Color(0.16, 0.3, 0.46)][j % 3], _tour(e))
	_lampe(gp + Vector3(0, 5.5, 0), Color(1.0, 0.85, 0.55), 20.0)
	objets["entree"] = W(108.0, 0.0, 0.1)
	_spot("entree", W(96.0, 3.0), e, "debout", "allee_4")
	_spot("entree_2", W(96.0, -3.0), e, "observer", "allee_4")


## La quête d'Opale : cinq plaques de descente perdues dans les récifs autour de la ville.
func _quete() -> void:
	plaques_perdues.clear()
	for k in range(5):
		var deg: float = [-150.0, -95.0, -40.0, 12.0, 168.0][k]
		var r: float = 190.0 + float(k % 2) * 55.0
		var essais: int = 0
		var p: Vector3 = A(deg, r)
		while essais < 24 and (sol.dans_le_vide(p.x, p.z) or sol.hauteur(p.x, p.z) < sol.centre.y + 0.5 or _pres_du_vide(p, 9.0)):
			r *= 0.93
			p = A(deg, r)
			essais += 1
		plaques_perdues.append(p)
	# V237 : le nid d'araignées de cristal, l'épreuve de la première cordée (entre deux plaques, plus près)
	var rn: float = 150.0
	var pn: Vector3 = A(-68.0, rn)
	var en: int = 0
	while en < 24 and (sol.dans_le_vide(pn.x, pn.z) or sol.hauteur(pn.x, pn.z) < sol.centre.y + 0.5 or _pres_du_vide(pn, 14.0)):
		rn *= 0.94
		pn = A(-68.0 + en * 3.0, rn)
		en += 1
	nid = pn


func _pres_du_vide(p: Vector3, marge: float) -> bool:
	for k in range(8):
		var a: float = TAU * k / 8.0
		if sol.dans_le_vide(p.x + cos(a) * marge, p.z + sin(a) * marge):
			return true
	return false


## Un chemin pavé de a à b : des dalles à six pans.
func _chemin(a: Vector3, b: Vector3, large: float = 1.0) -> void:
	var n: int = maxi(1, int(Vector2(a.x - b.x, a.z - b.z).length() / 1.7))
	for i in range(n + 1):
		var q: Vector3 = a.lerp(b, float(i) / n)
		q += Vector3(sin(i * 2.3) * 0.22, 0, cos(i * 1.7) * 0.22)
		q.y = sol.hauteur(q.x, q.z) + 0.045
		_disque("pave", q, large * (0.9 + 0.18 * sin(i * 1.3)), BASALTE_CLAIR.darkened(float(i % 3) * 0.07), 6)


func _chemins() -> void:
	for k in range(PROPRIETAIRES.size()):
		_chemin(points["porte_" + str(PROPRIETAIRES[k])], points["rue_%d" % k], 0.9)
		_chemin(points["rue_%d" % k], points[_place_proche(points["rue_%d" % k])], 0.9)
	for nom in ["guilde_seuil", "taverne_seuil", "forge_seuil", "cartes_seuil", "equipement_seuil"]:
		_chemin(points[nom], points[_place_proche(points[nom])], 1.3)
	var prec: Vector3 = points[_place_proche(centre + e * 15.0)]
	for k in range(5):
		_chemin(prec, points["allee_%d" % k], 1.6)
		prec = points["allee_%d" % k]
	_chemin(prec, objets["entree"], 1.6)
	prec = points[_place_proche(centre + g * 15.0)]
	for k in range(4):
		_chemin(prec, points["gouffre_%d" % k], 1.6)
		prec = points["gouffre_%d" % k]
	for k in range(3):
		_chemin(points["belvedere_%d_pt" % (k + 1)], prec if k < 2 else points["belvedere_1_pt"], 0.9)


## Ce qui traîne dans une ville d'aventuriers : des caisses, des rouleaux de corde, des sacs, des cairns.
func _bazar() -> void:
	var pose: int = 0
	var k: int = 0
	while pose < 26 and k < 240:
		k += 1
		var a: float = _rng.randf_range(0.0, TAU)
		var r: float = _rng.randf_range(22.0, 78.0)
		var q: Vector3 = centre + e * cos(a) * r + g * sin(a) * minf(r, bord_treuil - 14.0)
		q = _au_sol(q)
		if not _libre(q, 3.2):
			continue
		match pose % 4:
			0:
				for j in range(2 + pose % 2):
					_boite("bois", q + Vector3(j * 0.5, 0.38 + j * 0.74, j * 0.2), Vector3(0.95, 0.74, 0.95), BOIS.darkened(0.08 * j), a + j * 0.4)
				_collision_cylindre(q, 0.7, 1.0)
			1:
				_rouleau(q)
				_rouleau(q + Vector3(0.95, 0, 0.3))
			2:
				# un cairn : trois orgues de plus en plus petites
				_orgue(q + Vector3(0, -0.3, 0), 0.7, 1.0, BASALTE, a)
				_orgue(q + Vector3(0.08, 0.7, 0), 0.5, 0.7, BASALTE_CLAIR.darkened(0.15), a + 0.5)
				_orgue(q + Vector3(0, 1.4, 0.06), 0.3, 0.5, BASALTE_CLAIR, a + 1.0)
				_collision_cylindre(q, 0.7, 1.6)
			_:
				for j in range(3):
					Decor._boule(_outil("toile"), q + Vector3(cos(j * 2.1) * 0.5, 0.32, sin(j * 2.1) * 0.5), Vector3(0.42, 0.34, 0.36), 6, TOILE.darkened(0.08 * j))
		pose += 1
	# des cristaux sauvages qui percent le pavé, çà et là
	for j in range(12):
		var a2: float = _rng.randf_range(0.0, TAU)
		var r2: float = _rng.randf_range(24.0, 90.0)
		var q2: Vector3 = _au_sol(centre + e * cos(a2) * r2 + g * sin(a2) * minf(r2, bord_treuil - 10.0))
		if _libre(q2, 2.6):
			_cristaux(q2 + Vector3(0, -0.2, 0), _rng.randf_range(0.8, 1.9), CRISTAUX[j % CRISTAUX.size()], 3)


func _libre(q: Vector3, marge: float) -> bool:
	var d: float = Vector2(q.x - centre.x, q.z - centre.z).length()
	if d < 21.0:
		return false
	if sol.dans_le_vide(q.x, q.z) or _pres_du_vide(q, 6.0):
		return false
	for k in points:
		var pp: Vector3 = points[k]
		if Vector2(pp.x - q.x, pp.z - q.z).length() < marge * 0.8:
			return false
	for nom in spots:
		var sp: Vector3 = spots[nom]["pos"]
		if Vector2(sp.x - q.x, sp.z - q.z).length() < marge:
			return false
	for m in maisons:
		var mp: Vector3 = m["pos"]
		if Vector2(mp.x - q.x, mp.z - q.z).length() < marge + 4.5:
			return false
	for nom2 in ["guilde", "taverne", "forge", "cartes", "equipement", "treuil"]:
		var op: Vector3 = objets[nom2]
		if Vector2(op.x - q.x, op.z - q.z).length() < marge + (16.0 if nom2 == "guilde" else 9.0):
			return false
	# (ni dans l'allée, ni sur le chemin du Treuil)
	var rel: Vector3 = q - centre
	if rel.dot(e) > 10.0 and absf(rel.dot(g)) < 7.0:
		return false
	if rel.dot(g) > 10.0 and absf(rel.dot(e)) < 7.0:
		return false
	return true


func zone_at(p: Vector3) -> String:
	var d: float = Vector2(p.x - centre.x, p.z - centre.z).length()
	if d > RAYON:
		return ""
	if d < 21.0:
		return "ve_place"
	var rel: Vector3 = p - centre
	if rel.dot(g) > bord_treuil - 16.0:
		return "ve_gouffre"
	if objets.has("guilde") and Vector2(p.x - (objets["guilde"] as Vector3).x, p.z - (objets["guilde"] as Vector3).z).length() < 15.0:
		return "ve_guilde"
	return "ve_ville"


func contains(p: Vector3) -> bool:
	return construite and Vector2(p.x - centre.x, p.z - centre.z).length() < RAYON


## La nuit, les cristaux et le Fanal luisent plus fort ; les lampes s'allument.
func regler_nuit(n: float) -> void:
	for m in _nuit_mats:
		(m[0] as StandardMaterial3D).emission_energy_multiplier = float(m[1]) * lerpf(0.5, 1.6, n)
	var f: float = clampf((n - 0.25) / 0.5, 0.0, 1.0)
	for l in _lampes:
		(l as OmniLight3D).visible = f > 0.01
		(l as OmniLight3D).light_energy = 2.0 * f
	if _fanal != null:
		_fanal.light_energy = lerpf(0.4, 2.6, n)
