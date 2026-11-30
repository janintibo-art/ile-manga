extends Node3D
## V223 : Mycélia, la cité-champignon des Nyctals, dans la jungle lumineuse d'Ysmara (à 950 m à l'ouest du
## cratère des Arrivées). Au milieu, l'Arbre-Mère (38 m : son tronc tordu, sa couronne, ses lanternes) et la
## place ronde, ses bancs, son bassin de lumière. Autour, neuf maisons-champignons (une porte ronde, des
## hublots qui luisent, un chapeau de sept mètres), l'auberge « La Spore qui chante » et sa terrasse, le
## marché (trois étals sous de petits chapeaux), l'atelier du lanternier, le jardin des spores. À l'est,
## l'allée des lanternes mène au totem d'entrée, du côté du cratère.
##
## Tout est construit ici, en quelques maillages (un par matière) : la ville coûte peu. Les maisons sont
## fermées pour l'instant (on parle à leurs habitants dehors). Ce script donne aussi aux habitants leurs
## chemins (points, graph), leurs places (spots) et leurs portes (doors), comme les autres villes du jeu.

const Decor = preload("res://scripts/planete_v222/decor.gd")
const LOCAL := Vector3(-950.0, 0.0, 80.0)        # par rapport au centre d'Ysmara
const RAYON := 125.0

var sol: Node
var centre := Vector3.ZERO                        # le pied de l'Arbre-Mère (monde)
var points: Dictionary = {}
var graph: Dictionary = {}
var spots: Dictionary = {}
var doors: Dictionary = {}
var objets: Dictionary = {}
var maisons: Array = []                           # {nom, pos, face}
var lanternes_eteintes: Array = []                # les cinq lanternes de la quête (monde)
var _st: Dictionary = {}                          # matière -> SurfaceTool
var _mats: Dictionary = {}
var _nuit_mats: Array = []
var _lampes: Array = []            # les lumières des lanternes sur pied : la nuit seulement
var construite: bool = false

const PROPRIETAIRES := ["sorgho", "lueur", "ombelle", "phosphore", "mousse", "braisette", "nacre", "tamis", "luciole"]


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
## de chemin (les habitants s'arrêtent sur le point de leur place), relié au point « noeud » ou au plus proche.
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
		"ecorce": Decor._mat(Color(1, 1, 1), 0.9),
		"chapeau": Decor._mat(Color(1, 1, 1), 0.55),
		"pierre": Decor._mat(Color(1, 1, 1), 0.85),
		"lueur": Decor._mat(Color(1, 1, 1), 0.4, Color(1, 1, 1), 1.6),
		"lanterne": Decor._mat(Color(1.0, 0.72, 0.35), 0.4, Color(1.0, 0.6, 0.22), 1.5),
		"eau": Decor._mat(Color(0.07, 0.36, 0.42), 0.08, Color(0.1, 0.75, 0.7), 0.28),
	}
	(_mats["lueur"] as StandardMaterial3D).vertex_color_use_as_albedo = true
	_nuit_mats = [[_mats["lueur"], 1.6], [_mats["lanterne"], 1.5], [_mats["eau"], 0.28]]


## Un disque plat (une dalle, un hublot posé à plat).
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
	for i in range(12):
		var a0: float = TAU * i / 12.0
		var a1: float = TAU * (i + 1) / 12.0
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


# =================================================================== la ville

func construire(s: Node) -> void:
	if construite:
		return
	sol = s
	centre = Vector3(sol.centre.x + LOCAL.x, 0.0, sol.centre.z + LOCAL.z)
	centre.y = sol.hauteur(centre.x, centre.z)
	_matieres()
	_arbre_mere()
	_place()
	_maisons()
	_auberge()
	_marche()
	_atelier_et_jardin()
	_allee()
	_quete()
	for cle in _st:
		var st: SurfaceTool = _st[cle]
		st.generate_normals()
		var mi := MeshInstance3D.new()
		mi.name = "Mycelia_" + str(cle)
		mi.mesh = st.commit()
		mi.material_override = _mats[cle]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cle in ["ecorce", "chapeau", "pierre"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 1100.0
		add_child(mi)
	_st.clear()
	construite = true


func _arbre_mere() -> void:
	var p: Vector3 = W(0, 0, -0.3)
	var ec: SurfaceTool = _outil("ecorce")
	var brun := Color(0.2, 0.13, 0.2)
	Decor._tige(ec, 4.2, 2.0, 30.0, Vector3(3.0, 0, 1.5), 14, brun, p)
	# les racines
	for k in range(7):
		var a: float = TAU * k / 7.0 + 0.3
		Decor._tige(ec, 1.1, 0.3, 2.2, Vector3(cos(a) * 7.0, -1.6, sin(a) * 7.0), 7, brun, p + Vector3(cos(a) * 3.2, 1.6, sin(a) * 3.2))
	# la couronne : de grands nuages violets
	var ch: SurfaceTool = _outil("chapeau")
	var haut: Vector3 = p + Vector3(3.0, 30.0, 1.5)
	for k in range(8):
		var a2: float = TAU * k / 8.0
		Decor._boule(ch, haut + Vector3(cos(a2) * 9.0, sin(a2 * 2.0) * 2.0, sin(a2) * 9.0), Vector3(8.5, 5.0, 8.5), 12, Color(0.4, 0.13, 0.52).lerp(Color(0.3, 0.1, 0.5), float(k % 3) * 0.4))
	Decor._boule(ch, haut + Vector3(0, 4.5, 0), Vector3(10.0, 6.5, 10.0), 12, Color(0.5, 0.18, 0.62))
	# ses lanternes : des fruits de lumière qui pendent
	var la: SurfaceTool = _outil("lanterne")
	var rng := RandomNumberGenerator.new()
	rng.seed = 22301
	for k in range(26):
		var a3: float = rng.randf() * TAU
		var r: float = rng.randf_range(5.0, 15.0)
		var q: Vector3 = haut + Vector3(cos(a3) * r, rng.randf_range(-9.0, -4.0), sin(a3) * r)
		Decor._boule(la, q, Vector3(0.45, 0.62, 0.45), 6, Color(1, 1, 1))
		Decor._tige(ec, 0.03, 0.03, 3.0, Vector3.ZERO, 3, brun, q + Vector3(0, 0.5, 0))
	_collision_cylindre(p, 4.0, 12.0)
	objets["arbre_mere"] = p + Vector3(0, 0.3, 0)
	var lum := OmniLight3D.new()
	lum.light_color = Color(1.0, 0.7, 0.4)
	lum.omni_range = 38.0
	lum.light_energy = 1.2
	lum.shadow_enabled = false
	add_child(lum)
	lum.position = p + Vector3(3.0, 20.0, 1.5)


func _place() -> void:
	# les dalles : des ronds de pierre pâle, en spirale autour de l'arbre
	var gris := Color(0.5, 0.46, 0.58)
	for k in range(64):
		var a: float = k * 0.62
		var r: float = 7.0 + k * 0.3
		_disque("pierre", W(cos(a) * r, sin(a) * r, 0.05), 1.1 + float(k % 3) * 0.25, gris.darkened(float(k % 4) * 0.06))
	# l'anneau de la place : huit points, reliés entre eux
	var noms: Array = []
	for k in range(8):
		var a2: float = TAU * k / 8.0
		noms.append(_pt("place_%d" % k, W(cos(a2) * 16.0, sin(a2) * 16.0, 0.05)))
	for k in range(8):
		_link(noms[k], noms[(k + 1) % 8])
	# trois bancs (des racines polies), tournés vers l'arbre
	for k in range(3):
		var a3: float = 0.9 + k * 2.1
		var b: Vector3 = W(cos(a3) * 10.5, sin(a3) * 10.5)
		Decor._boule(_outil("ecorce"), b + Vector3(0, 0.25, 0), Vector3(1.3, 0.28, 0.5), 8, Color(0.3, 0.2, 0.28))
		_spot("place_banc_%d" % (k + 1), b + Vector3(0, 0.05, 0), centre - b, "assis")
	# le bassin de lumière
	var bp: Vector3 = W(15.0, 15.0)
	_disque("pierre", bp + Vector3(0, 0.12, 0), 5.2, Color(0.36, 0.32, 0.45), 20)
	_disque("eau", bp + Vector3(0, 0.2, 0), 4.6, Color(1, 1, 1), 20)
	objets["bassin"] = bp
	_spot("bassin_1", bp + Vector3(-5.6, 0, 0.5), Vector3(1, 0, 0), "observer")
	_spot("bassin_2", bp + Vector3(0.5, 0, -5.6), Vector3(0, 0, 1), "mediter")
	# la veillée : quatre places sous l'arbre
	for k in range(4):
		var a4: float = 3.6 + k * 0.45
		var v: Vector3 = W(cos(a4) * 7.5, sin(a4) * 7.5)
		_spot("veillee_%d" % (k + 1), v, centre - v, "assis" if k % 2 == 0 else "debout")


## Une maison-champignon : un pied large (une porte ronde, des hublots), un chapeau.
func _champignon(p: Vector3, face: Vector3, r_pied: float, h_pied: float, r_chapeau: float, col: Color, col_lueur: Color) -> Vector3:
	face.y = 0.0
	face = face.normalized()
	Decor._tige(_outil("chapeau"), r_pied, r_pied * 0.82, h_pied, Vector3.ZERO, 14, Color(0.86, 0.82, 0.9), p + Vector3(0, -0.3, 0))
	Decor._boule(_outil("chapeau"), p + Vector3(0, h_pied - 0.2, 0), Vector3(r_chapeau, r_chapeau * 0.45, r_chapeau), 16, col, -0.12)
	# des taches claires sur le chapeau
	for k in range(6):
		var a: float = TAU * k / 6.0 + r_pied
		_disque("chapeau", p + Vector3(cos(a) * r_chapeau * 0.55, h_pied + r_chapeau * 0.36, sin(a) * r_chapeau * 0.55), r_chapeau * 0.1, col.lightened(0.5), 8)
	# les lamelles, sous le chapeau : elles luisent
	_disque("lueur", p + Vector3(0, h_pied - 0.25, 0), r_chapeau * 0.9, col_lueur.darkened(0.2), 16)
	# la porte, les hublots
	var porte: Vector3 = p + face * (r_pied * 0.97)
	_rond("ecorce", porte + Vector3(0, 1.15, 0) + face * 0.03, face, 0.85, Color(0.16, 0.1, 0.16), 1.3)
	_rond("lueur", porte + Vector3(0, 2.75, 0) + face * 0.03, face, 0.28, col_lueur)
	for s in [-1.0, 1.0]:
		var cote: Vector3 = face.rotated(Vector3.UP, s * 0.95)
		_rond("lueur", p + cote * (r_pied * 0.93) + Vector3(0, h_pied * 0.55, 0), cote, 0.5, col_lueur)
	_collision_cylindre(p, r_pied, h_pied)
	# la nuit, le seuil est éclairé de la couleur de la maison
	var l := OmniLight3D.new()
	l.light_color = col_lueur.lerp(Color(1, 1, 1), 0.25)
	l.omni_range = 12.0
	l.light_energy = 0.0
	l.shadow_enabled = false
	l.visible = false
	add_child(l)
	l.position = porte + face * 1.6 + Vector3(0, h_pied * 0.62, 0)
	_lampes.append(l)
	return porte + face * 1.3


func _maisons() -> void:
	var teintes: Array = [Color(0.16, 0.5, 0.6), Color(0.55, 0.16, 0.5), Color(0.2, 0.3, 0.62), Color(0.62, 0.3, 0.16), Color(0.14, 0.5, 0.4)]
	var lueurs: Array = [Color(0.3, 1.0, 0.9), Color(1.0, 0.5, 0.9), Color(0.6, 0.7, 1.0), Color(1.0, 0.75, 0.4), Color(0.5, 1.0, 0.6)]
	var n: int = PROPRIETAIRES.size()
	for k in range(n):
		# (un arc de cercle : l'est reste ouvert pour l'allée, le sud-ouest pour le marché)
		var a: float = 0.55 + k * (TAU - 1.1) / (n - 1)
		var r: float = 50.0 + float(k % 2) * 9.0
		var p: Vector3 = W(cos(a) * r, sin(a) * r)
		var face: Vector3 = centre - p
		var taille: float = 0.9 + float((k * 7) % 5) * 0.07
		var seuil: Vector3 = _champignon(p, face, 3.0 * taille, 4.6 * taille, 7.2 * taille, teintes[k % 5], lueurs[k % 5])
		seuil.y = sol.hauteur(seuil.x, seuil.z) + 0.05
		var nom: String = "porte_" + str(PROPRIETAIRES[k])
		doors[nom] = _pt(nom, seuil)
		maisons.append({"nom": nom, "pos": p, "face": face.normalized()})
		# la porte rejoint le point de la place le plus proche, par un point de rue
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
		if k > 0:
			_link(rue, "rue_%d" % (k - 1))
		_spot("rue_spot_%d" % k, (points[rue] as Vector3) + Vector3(1.2, 0, 0.8), centre - (points[rue] as Vector3), "debout", rue)
		# une lanterne sur pied devant chaque maison
		_lampadaire(seuil + face.normalized().rotated(Vector3.UP, 1.2) * 2.4)


func _lampadaire(p: Vector3) -> void:
	p.y = sol.hauteur(p.x, p.z)
	Decor._tige(_outil("ecorce"), 0.09, 0.05, 2.6, Vector3(0.35, 0, 0), 5, Color(0.22, 0.15, 0.22), p + Vector3(0, -0.2, 0))
	Decor._boule(_outil("lanterne"), p + Vector3(0.35, 2.55, 0), Vector3(0.26, 0.34, 0.26), 6, Color(1, 1, 1))
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.72, 0.42)
	l.omni_range = 13.0
	l.light_energy = 0.0
	l.shadow_enabled = false
	l.visible = false
	add_child(l)
	l.position = p + Vector3(0.35, 2.7, 0)
	_lampes.append(l)


func _auberge() -> void:
	# « La Spore qui chante » : le plus gros champignon, au nord-est ; sa terrasse devant
	var p: Vector3 = W(34.0, -38.0)
	var face: Vector3 = (centre - p).normalized()
	var seuil: Vector3 = _champignon(p, face, 4.6, 5.6, 10.5, Color(0.62, 0.22, 0.3), Color(1.0, 0.8, 0.45))
	seuil.y = sol.hauteur(seuil.x, seuil.z) + 0.05
	_pt("auberge", seuil)
	_link("auberge", "place_7")
	_link("auberge", "place_6")
	objets["auberge"] = seuil
	# le comptoir dehors (une souche longue), l'aubergiste derrière
	var cote: Vector3 = face.rotated(Vector3.UP, PI * 0.5)
	var cp: Vector3 = seuil + cote * 4.5 + face * 0.5
	Decor._boule(_outil("ecorce"), cp + Vector3(0, 0.55, 0), Vector3(1.2, 0.55, 1.2), 10, Color(0.3, 0.2, 0.26))
	_spot("auberge_comptoir", cp - face * 1.1, face, "comptoir", "auberge")
	objets["auberge_comptoir"] = cp
	# trois tables (des souches) et leurs tabourets
	for k in range(3):
		var tp: Vector3 = seuil + face * (4.0 + k * 1.2) + cote * (-3.5 + k * -3.2)
		tp.y = sol.hauteur(tp.x, tp.z)
		Decor._tige(_outil("ecorce"), 0.7, 0.75, 0.75, Vector3.ZERO, 9, Color(0.34, 0.24, 0.3), tp + Vector3(0, -0.1, 0))
		_disque("lueur", tp + Vector3(0, 0.67, 0), 0.5, Color(0.4, 1.0, 0.9).darkened(0.3), 9)
		for s in [-1.0, 1.0]:
			var sp: Vector3 = tp + cote * s * 1.25
			Decor._tige(_outil("ecorce"), 0.28, 0.3, 0.42, Vector3.ZERO, 7, Color(0.3, 0.2, 0.26), sp + Vector3(0, -0.1, 0))
			if s < 0.0 or k == 0:
				_spot("auberge_table_%d%s" % [k + 1, "" if s < 0.0 else "b"], sp + Vector3(0, 0.05, 0), tp - sp, "assis", "auberge")


func _marche() -> void:
	# trois étals sous de petits chapeaux, au sud-ouest de la place
	var mp: String = _pt("marche", W(-24.0, 20.0, 0.05))
	_link("marche", "place_3")
	_link("marche", "place_2")
	objets["marche"] = points[mp]
	var cols: Array = [Color(0.2, 0.55, 0.5), Color(0.6, 0.25, 0.5), Color(0.6, 0.45, 0.18)]
	for k in range(3):
		var a: float = 2.2 + k * 0.42
		var p: Vector3 = W(cos(a) * 34.0, sin(a) * 34.0)
		var face: Vector3 = (centre - p).normalized()
		Decor._tige(_outil("chapeau"), 0.22, 0.16, 3.1, Vector3.ZERO, 7, Color(0.86, 0.82, 0.9), p - face * 1.4 + Vector3(0, -0.2, 0))
		Decor._boule(_outil("chapeau"), p - face * 1.4 + Vector3(0, 3.0, 0), Vector3(2.7, 0.9, 2.7), 12, cols[k], -0.1)
		# l'étal : une planche de racine, des marchandises qui luisent
		Decor._boule(_outil("ecorce"), p + Vector3(0, 0.6, 0), Vector3(1.3, 0.55, 1.3), 10, Color(0.3, 0.2, 0.26))
		for j in range(4):
			var q: Vector3 = p + face.rotated(Vector3.UP, PI * 0.5) * (-0.9 + j * 0.6) + Vector3(0, 1.18, 0)
			Decor._boule(_outil("lueur"), q, Vector3(0.14, 0.17, 0.14), 6, [Color(0.3, 1.0, 0.9), Color(1.0, 0.5, 0.9), Color(1.0, 0.8, 0.4), Color(0.6, 0.7, 1.0)][(j + k) % 4])
		_spot("marche_etal_%d" % (k + 1), p - face * 1.2, face, "comptoir", "marche")
		_spot("marche_client_%d" % (k + 1), p + face * 1.5, -face, "observer", "marche")
		objets["etal_%d" % (k + 1)] = p


func _atelier_et_jardin() -> void:
	# l'atelier du lanternier : un établi sous un auvent de feuille, au nord-ouest
	var ap: Vector3 = W(-30.0, -22.0)
	_pt("atelier", ap + Vector3(1.5, 0.05, 1.5))
	_link("atelier", "place_5")
	_link("atelier", "place_4")
	Decor._boule(_outil("ecorce"), ap + Vector3(0, 0.75, 0), Vector3(1.6, 0.12, 0.7), 8, Color(0.32, 0.22, 0.28))
	for s in [-1.0, 1.0]:
		Decor._tige(_outil("ecorce"), 0.1, 0.1, 0.75, Vector3.ZERO, 5, Color(0.26, 0.18, 0.24), ap + Vector3(s * 1.2, -0.05, 0))
	for j in range(5):
		Decor._boule(_outil("lanterne"), ap + Vector3(-1.1 + j * 0.55, 1.05, 0), Vector3(0.16, 0.22, 0.16), 6, Color(1, 1, 1))
	Decor._tige(_outil("chapeau"), 0.2, 0.14, 3.6, Vector3(-0.6, 0, 0), 7, Color(0.86, 0.82, 0.9), ap + Vector3(1.9, -0.2, -1.0))
	Decor._boule(_outil("chapeau"), ap + Vector3(1.0, 3.5, -0.6), Vector3(3.2, 0.8, 2.6), 12, Color(0.6, 0.45, 0.18), -0.1)
	_spot("atelier", ap + Vector3(0, 0, 1.0), Vector3(0, 0, -1), "bricoler", "atelier")
	objets["atelier"] = ap
	# le jardin des spores : des rangs de petits champignons de lumière, au sud
	var jp: Vector3 = W(6.0, 34.0)
	_pt("jardin", jp + Vector3(0, 0.05, -3.0))
	_link("jardin", "place_2")
	_link("jardin", "place_1")
	for i in range(5):
		for j in range(7):
			var q: Vector3 = W(6.0 - 6.0 + j * 2.0, 34.0 + i * 1.6)
			Decor._tige(_outil("chapeau"), 0.06, 0.05, 0.45, Vector3.ZERO, 5, Color(0.86, 0.82, 0.9), q + Vector3(0, -0.05, 0))
			Decor._boule(_outil("lueur"), q + Vector3(0, 0.5, 0), Vector3(0.22, 0.13, 0.22), 6, [Color(0.3, 1.0, 0.9), Color(0.8, 0.5, 1.0), Color(0.5, 1.0, 0.6)][(i + j) % 3])
	_spot("jardin_1", jp + Vector3(-3.0, 0, -1.2), Vector3(0, 0, 1), "jardiner", "jardin")
	_spot("jardin_2", jp + Vector3(3.0, 0, -1.2), Vector3(0, 0, 1), "jardiner", "jardin")
	objets["jardin"] = jp


func _allee() -> void:
	# l'allée des lanternes, de la place au totem d'entrée (à l'est, côté cratère)
	var prec: String = "place_0"
	for k in range(5):
		var x: float = 28.0 + k * 17.0
		var nom: String = _pt("allee_%d" % k, W(x, sin(k * 0.9) * 3.0, 0.05))
		_link(prec, nom)
		prec = nom
		for s in [-1.0, 1.0]:
			_lampadaire(W(x + 4.0, sin(k * 0.9) * 3.0 + s * 3.4))
	var tp: Vector3 = W(104.0, 0.0)
	# le totem : trois champignons empilés, des yeux de lumière
	for k in range(3):
		Decor._tige(_outil("chapeau"), 0.5 - k * 0.1, 0.4 - k * 0.1, 1.9, Vector3.ZERO, 9, Color(0.86, 0.82, 0.9), tp + Vector3(0, k * 1.9 - 0.2, 0))
		Decor._boule(_outil("chapeau"), tp + Vector3(0, k * 1.9 + 1.8, 0), Vector3(1.5 - k * 0.3, 0.5, 1.5 - k * 0.3), 10, [Color(0.55, 0.16, 0.5), Color(0.16, 0.5, 0.6), Color(0.62, 0.3, 0.16)][k], -0.1)
		for s in [-1.0, 1.0]:
			_rond("lueur", tp + Vector3(0.42 - k * 0.1, k * 1.9 + 1.1, s * 0.18), Vector3(1, 0, 0), 0.09, Color(0.4, 1.0, 0.9))
	_collision_cylindre(tp, 0.5, 5.5)
	objets["entree"] = tp + Vector3(3.0, 0.1, 0)
	_spot("entree", tp + Vector3(1.5, 0, 2.5), Vector3(1, 0, 0), "debout", "allee_4")
	_spot("entree_2", tp + Vector3(-2.0, 0, -2.5), Vector3(1, 0, 0), "observer", "allee_4")


func _quete() -> void:
	# cinq lanternes éteintes dans la jungle, autour de la ville (la quête du lanternier)
	lanternes_eteintes.clear()
	for k in range(5):
		var a: float = 0.4 + k * 1.31
		var r: float = 150.0 + float(k % 2) * 40.0
		var x: float = cos(a) * r
		var z: float = sin(a) * r
		# (jamais dans l'eau : on recule vers la ville tant que le sol est noyé)
		var essais: int = 0
		while sol.hauteur(centre.x + x, centre.z + z) < sol.centre.y + 0.5 and essais < 20:
			x *= 0.94
			z *= 0.94
			essais += 1
		lanternes_eteintes.append(W(x, z))


func zone_at(p: Vector3) -> String:
	var d: float = Vector2(p.x - centre.x, p.z - centre.z).length()
	if d > RAYON:
		return ""
	if d < 20.0:
		return "my_place"
	return "my_ville"


func contains(p: Vector3) -> bool:
	return construite and Vector2(p.x - centre.x, p.z - centre.z).length() < RAYON


## La nuit, tout ce qui luit luit plus fort.
func regler_nuit(n: float) -> void:
	for e in _nuit_mats:
		(e[0] as StandardMaterial3D).emission_energy_multiplier = float(e[1]) * lerpf(0.5, 1.7, n)
	var f: float = clampf((n - 0.25) / 0.5, 0.0, 1.0)
	for l in _lampes:
		(l as OmniLight3D).visible = f > 0.01
		(l as OmniLight3D).light_energy = 1.5 * f
