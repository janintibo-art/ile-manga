extends Node3D
## Extension « Lunegarde, la cité des hommes-loups » (Ysmara) : l'île du Croc-de-Lune et sa ville.
## L'île flotte à 300 m au-dessus d'Ysmara, au sud-ouest (entre la jungle lumineuse et le désert de cristal) :
## un plateau posé sur une montagne renversée de roche sombre, hérissée de crocs. Dessus, Lunegarde, la cité
## de la Meute : un mélange de Moyen Âge et de néons.
##  - un rempart crénelé tout autour (huit tours rondes coiffées d'ardoise, une antenne et un anneau de néon
##    sur chacune), trois portes (sud, est, ouest) ; au nord, le Donjon du Croc s'adosse au rempart ;
##  - au milieu, la Place de la Lune et l'Horloge-Lune, une tour de pierre que coiffe une grande lune
##    holographique qui tourne ; autour, le Cercle (la rue ronde) et quatre rues qui partent vers les portes
##    et le donjon ; le long du rempart, le chemin de ronde ;
##  - les bâtiments : des maisons à colombages à encorbellement, des tours d'habitation, des maisons de pierre à
##    toit-terrasse, des conteneurs empilés, de hautes maisons étroites, des échoppes et des ateliers (on entre
##    partout : maisons_v81) ; des câbles tendus entre les toits, des enseignes au néon, des bannières de la
##    Meute, des affiches, des écrans ;
##  - le Marché de la Pleine Lune (au sud-ouest), la Rampe (le skatepark, au nord-est) ;
##  - hors les murs, la Lisière : de l'herbe, des sapins, un sentier, la balustrade au bord du vide ; au sud,
##    la gare de l'Ascenseur à chaînes, dont le pylône descend jusqu'au sol d'Ysmara.
## Tout est bâti ici, en quelques maillages (un par matière), un morceau par appel. Ce script donne aussi aux
## habitants leurs chemins (points, graph), leurs places (spots) et leurs portes (maisons).

const Kit = preload("res://scripts/ext_lunegarde/kit_lunegarde.gd")
const Batisses = preload("res://scripts/ext_lunegarde/batisses_lunegarde.gd")

const LOCAL := Vector3(-620.0, 0.0, 700.0)        # par rapport au centre d'Ysmara
const ALT := 300.0                                # la hauteur du plateau (au-dessus du centre d'Ysmara)
const RAYON := 118.0
const FOND := 150.0                               # la profondeur de la montagne renversée
const REMPART := 96.0                             # le milieu du rempart (m du centre)
const REMPART_EP := 2.6
const REMPART_H := 7.5
const PORTE_L := 7.0                              # la largeur des portes du rempart
const PLACE := 16.0                               # le rayon de la Place de la Lune
const CERCLE := 30.0                              # le milieu du Cercle (la rue ronde)
const RONDE := 88.0                               # le chemin de ronde
const SENTIER := 106.0                            # le sentier de la Lisière (hors les murs)
## Les rues : [nom, angle (0 : l'est, PI/2 : le sud), jusqu'où]
const RUES := [["sud", PI * 0.5, 112.0], ["est", 0.0, 104.0], ["ouest", PI, 104.0], ["nord", -PI * 0.5, 56.0]]
const PORTES := ["sud", "est", "ouest"]
const DONJON := Vector2(0.0, -70.0)                # le milieu du donjon (x, z)
const MARCHE_A := PI * 0.75                       # le Marché de la Pleine Lune (angle, rayon)
const MARCHE_R := 44.0
const RAMPE_A := -PI * 0.25                       # la Rampe (le skatepark)
const RAMPE_R := 58.0
const GARE := Vector2(0.0, 113.0)                 # la gare de l'Ascenseur, au bord sud
const PYLONE := Vector2(0.0, 125.0)               # le pylône de l'Ascenseur (hors de l'île)

var sol: Node
var centre := Vector3.ZERO                        # le milieu de la place (monde), au niveau du sol
var points: Dictionary = {}
var graph: Dictionary = {}
var spots: Dictionary = {}
var doors: Dictionary = {}
var objets: Dictionary = {}                       # nom -> position (monde) : ce dont les autres scripts ont besoin
var maisons: Array = []                           # {nom, pos, face, w, d, genre, style, metier, proprio, enseigne, entrer}
var lots: Array = []                              # les parcelles (batisses_lunegarde les bâtit)
var bancs: Array = []                             # [centre, face] : les bancs (on s'y assied)
var lanternes: Array = []                         # les pieds des lanternes
var construite: bool = false
var etapes_ms: Array = []
var bas_pylone := Vector3.ZERO                    # le pied du pylône, au sol d'Ysmara
var haut_pylone := Vector3.ZERO                   # le quai d'en haut
var lune: Node3D                                  # la lune holographique de l'Horloge-Lune (elle tourne)
var aiguilles: Array = []                         # [nœud, 12 ou 60] : les aiguilles de l'Horloge-Lune
var _st: Dictionary = {}
var _mats: Dictionary = {}
var _lampes: Array = []
var _rng := RandomNumberGenerator.new()
var _corps: StaticBody3D
var _sapins: Array = []                           # [pied, taille]
var _obstacles: Array = []                        # [centre (x, z), rayon] : ce qui occupe le sol (rien d'autre ne s'y pose)
var _t: float = 0.0
var _etape: int = 0
var _t0_etape: int = 0


## Un point de l'île : x vers l'est, z vers le sud (m), à « dy » au-dessus du sol.
func W(x: float, z: float, dy: float = 0.0) -> Vector3:
	return centre + Vector3(x, dy, z)


## Pareil, par un angle (0 : l'est, PI/2 : le sud) et un rayon.
func A(a: float, r: float, dy: float = 0.0) -> Vector3:
	return W(cos(a) * r, sin(a) * r, dy)


static func dir(a: float) -> Vector3:
	return Vector3(cos(a), 0.0, sin(a))


## Le bord de l'île à l'angle « a » (m du milieu).
static func bord(a: float) -> float:
	return RAYON + 4.0 * sin(3.0 * a + 0.5) + 2.5 * sin(5.0 * a + 1.3) + 1.5 * sin(9.0 * a + 2.1)


func _pt(nom: String, p: Vector3) -> String:
	points[nom] = Vector3(p.x, centre.y + 0.05, p.z)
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


## Le point des rues le plus proche (pas une place d'habitant, pas une porte).
func proche_rue(p: Vector3) -> String:
	var best: String = ""
	var bd: float = INF
	for k in points:
		var s: String = str(k)
		if s.begins_with("s_") or s.begins_with("porte_") or s.begins_with("boutique_"):
			continue
		var d: float = Vector2((points[k] as Vector3).x - p.x, (points[k] as Vector3).z - p.z).length()
		if d < bd:
			bd = d
			best = s
	return best


func _spot(nom: String, pos: Vector3, face: Vector3, pose: String, noeud: String = "") -> void:
	face.y = 0.0
	var voisin: String = noeud if noeud != "" and points.has(noeud) else proche_rue(pos)
	var ici: String = _pt("s_" + nom, pos)
	_link(ici, voisin)
	spots[nom] = {"pos": Vector3(pos.x, centre.y, pos.z), "face": face.normalized() if face.length() > 0.01 else Vector3(0, 0, 1), "pose": pose, "node": ici}


# =================================================================== les maillages, les collisions

func outil(cle: String) -> SurfaceTool:
	if not _st.has(cle):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_normal(Vector3.UP)
		st.set_color(Color.WHITE)
		if cle.get_slice("|", 0) in ["enseignes", "ecran", "banniere", "affiches"]:
			st.set_uv(Vector2.ZERO)
		_st[cle] = st
	return _st[cle]


func boite(cle: String, c: Vector3, t: Vector3, col: Color, tour: float = 0.0) -> void:
	Kit.boite(outil(cle), c, t, Basis(Vector3.UP, tour), col)


func tube(cle: String, a: Vector3, b: Vector3, r0: float, r1: float, col: Color, n: int = 8) -> void:
	Kit.tube(outil(cle), a, b, r0, r1, col, n)


func collision_boite(c: Vector3, t: Vector3, tour: float) -> void:
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = t
	cs.shape = bx
	cs.position = c - _corps.global_position
	cs.rotation.y = tour
	_corps.add_child(cs)


func collision_cylindre(p: Vector3, r: float, h: float) -> void:
	var cs := CollisionShape3D.new()
	var cy := CylinderShape3D.new()
	cy.radius = r
	cy.height = h
	cs.shape = cy
	cs.position = p - _corps.global_position + Vector3.UP * h * 0.5
	_corps.add_child(cs)


## Une forme convexe (des points dans le monde) : une rampe, une marche.
func collision_convexe(pts: PackedVector3Array) -> void:
	var loc := PackedVector3Array()
	for q in pts:
		loc.append(q - _corps.global_position)
	var cs := CollisionShape3D.new()
	var sh := ConvexPolygonShape3D.new()
	sh.points = loc
	cs.shape = sh
	_corps.add_child(cs)


func lampe(p: Vector3, col: Color, portee: float, force: float = 1.0) -> void:
	var l := OmniLight3D.new()
	l.light_color = col
	l.omni_range = portee
	l.light_energy = 0.0
	l.shadow_enabled = false
	l.visible = false
	l.set_meta("force", force)
	add_child(l)
	l.global_position = p
	_lampes.append(l)


func noter_obstacle(p: Vector3, r: float) -> void:
	_obstacles.append([Vector2(p.x, p.z), r])


func libre(p: Vector3, marge: float) -> bool:
	for o in _obstacles:
		if Vector2(p.x, p.z).distance_to(o[0]) < float(o[1]) + marge:
			return false
	return true


# =================================================================== la construction (un morceau par appel)

func construire_etape(s: Node) -> bool:
	if construite:
		return true
	_t0_etape = Time.get_ticks_usec()
	match _etape:
		0:
			sol = s
			_rng.seed = 4242
			centre = Vector3(sol.centre.x + LOCAL.x, sol.centre.y + ALT, sol.centre.z + LOCAL.z)
			_corps = StaticBody3D.new()
			_corps.name = "Lunegarde_collisions"
			add_child(_corps)
			_corps.global_position = centre
			_mats = Kit.materiaux()
			_ile()
		1:
			_dessous()
		2:
			_rues()
			_reseau()
		3:
			_rempart()
		4:
			_tours_rempart()
			_portes()
		5:
			_place()
			_horloge()
		6:
			_donjon()
		7:
			_lots()
			_batir(0, 10)
		8:
			_batir(10, 20)
		9:
			_batir(20, 30)
		10:
			_batir(30, lots.size())
		11:
			_marche()
		12:
			_rampe()
		13:
			_lisiere()
			_balustrade()
		14:
			_ascenseur()
		15:
			_cables()
			_lanternes()
		16:
			_sapins_mm()
		_:
			# (un maillage par image)
			if not _st.is_empty():
				var cle: String = str(_st.keys()[0])
				var base: String = cle.get_slice("|", 0)
				var st: SurfaceTool = _st[cle]
				var mi := MeshInstance3D.new()
				mi.name = "Lunegarde_" + cle.replace("|", "_")
				mi.mesh = st.commit()
				mi.material_override = _mats[base]
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if base in Kit.OMBRE else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				# (l'île elle-même se voit de partout ; la ville, de près)
				mi.visibility_range_end = 0.0 if base in ["roche", "herbe", "neon", "holo"] or cle.ends_with("|loin") else 1400.0
				add_child(mi)
				_st.erase(cle)
				etapes_ms.append(["maillage_" + cle, float(Time.get_ticks_usec() - _t0_etape) / 1000.0])
				return false
			construite = true
	etapes_ms.append([_etape, float(Time.get_ticks_usec() - _t0_etape) / 1000.0])
	_etape += 1
	return construite


func construire(s: Node) -> void:
	while not construire_etape(s):
		pass


# =================================================================== l'île : le plateau, la montagne renversée

func _ile() -> void:
	var n: int = 96
	# le sol : des pavés dans les murs, de l'herbe dehors (deux maillages qui se touchent au pied du rempart)
	var rs_dedans: Array = [0.0, 0.25, 0.5, 0.75, 1.0]
	var paves: SurfaceTool = outil("paves")
	for j in range(rs_dedans.size() - 1):
		for i in range(n):
			var a0: float = TAU * i / n
			var a1: float = TAU * (i + 1) / n
			var r0: float = float(rs_dedans[j]) * REMPART
			var r1: float = float(rs_dedans[j + 1]) * REMPART
			var col := Color(0.86, 0.84, 0.88).lerp(Color(0.74, 0.72, 0.78), float(j) / 4.0)
			Kit.quad(paves, A(a0, r0), A(a0, r1), A(a1, r1), A(a1, r0), col)
	var herbe: SurfaceTool = outil("herbe")
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		var c0 := Color(0.42, 0.5, 0.42)
		var c1 := Color(0.36, 0.44, 0.38)
		Kit.quad(herbe, A(a0, REMPART), A(a0, bord(a0)), A(a1, bord(a1)), A(a1, REMPART), c0.lerp(c1, 0.5 + 0.5 * sin(a0 * 7.0)))
	# le sol où l'on marche : des secteurs qui suivent le bord
	for i in range(n):
		var a0: float = TAU * i / n - 0.004
		var a1: float = TAU * (i + 1) / n + 0.004
		var pts := PackedVector3Array()
		for q in [centre, A(a0, bord(a0) + 1.0), A(a1, bord(a1) + 1.0)]:
			pts.append(q)
			pts.append(q - Vector3(0, 6.0, 0))
		collision_convexe(pts)


## La montagne renversée : une lèvre de terre, puis la roche en strates jusqu'à la pointe ; des crocs de roche
## qui pendent dessous ; des cristaux bleus qui luisent la nuit.
func _dessous() -> void:
	var n: int = 72
	var roche: SurfaceTool = outil("roche")
	var prof: Array = [0.0, 0.03, 0.09, 0.18, 0.3, 0.44, 0.58, 0.7, 0.8, 0.88, 0.94, 0.98, 1.0]
	var anneaux: Array = []
	for j in range(prof.size()):
		var d: float = float(prof[j])
		var ring: Array = []
		for i in range(n + 1):
			var a: float = TAU * float(i % n) / n
			var f: float = pow(1.0 - d, 1.25) if d > 0.0 else 1.0
			if j == 1:
				f = 0.995
			var bosse: float = 1.0 + (sin(a * 9.0 + d * 7.0) * 0.07 + sin(a * 21.0 - d * 13.0) * 0.04) * clampf(d * 4.0, 0.0, 1.0)
			var r: float = bord(a) * f * bosse
			var y: float = -d * FOND - (1.4 if j == 1 else 0.0)
			var tord := Vector3(sin(d * 2.6) * 7.0, 0, cos(d * 2.1) * 5.0) * d
			ring.append(centre + Vector3(cos(a) * r, y, sin(a) * r) + tord)
		anneaux.append(ring)
	for j in range(prof.size() - 1):
		for i in range(n):
			var cols: Array = []
			for jj in [j, j + 1]:
				var d2: float = float(prof[jj])
				var strate: float = sin(d2 * 36.0 + float(i) * 0.07) * 0.5 + 0.5
				var c := Color(0.36, 0.33, 0.4).lerp(Color(0.5, 0.46, 0.52), strate).lerp(Color(0.22, 0.2, 0.3), d2 * 0.7)
				if jj <= 1:
					c = Color(0.36, 0.3, 0.26)
				cols.append(c)
			var p0: Vector3 = anneaux[j][i]
			var p1: Vector3 = anneaux[j][i + 1]
			var q0: Vector3 = anneaux[j + 1][i]
			var q1: Vector3 = anneaux[j + 1][i + 1]
			var nn: Vector3 = (p1 - p0).cross(q0 - p0).normalized()
			if nn.dot((p0 - centre) * Vector3(1, 0, 1)) < 0.0:
				nn = -nn
			roche.set_color(cols[0])
			for v in [p0, p1, q0]:
				roche.set_normal(nn)
				roche.add_vertex(v)
			for v2 in [[q0, cols[1]], [p1, cols[0]], [q1, cols[1]]]:
				roche.set_color(v2[1])
				roche.set_normal(nn)
				roche.add_vertex(v2[0])
	# les crocs de roche qui pendent (ils donnent son nom à l'île)
	for k in range(22):
		var a2: float = _rng.randf() * TAU
		var d3: float = _rng.randf_range(0.15, 0.75)
		var r2: float = bord(a2) * pow(1.0 - d3, 1.25) * 0.92
		var pied: Vector3 = centre + Vector3(cos(a2) * r2, -d3 * FOND + 2.0, sin(a2) * r2)
		var long: float = _rng.randf_range(12.0, 34.0)
		var pointe: Vector3 = pied + Vector3(_rng.randf_range(-3, 3), -long, _rng.randf_range(-3, 3))
		Kit.tube(roche, pied, pointe, _rng.randf_range(3.0, 6.5), 0.2, Color(0.3, 0.28, 0.34), 7)
	# les cristaux bleus (ils luisent : la matière des néons)
	var neon: SurfaceTool = outil("neon|loin")
	for k2 in range(30):
		var a3: float = _rng.randf() * TAU
		var d4: float = _rng.randf_range(0.08, 0.7)
		var r3: float = bord(a3) * pow(1.0 - d4, 1.25) * 0.97
		var pied2: Vector3 = centre + Vector3(cos(a3) * r3, -d4 * FOND, sin(a3) * r3)
		var dehors: Vector3 = (Vector3(cos(a3), -0.5, sin(a3)) + Vector3(_rng.randf_range(-0.3, 0.3), 0, _rng.randf_range(-0.3, 0.3))).normalized()
		var t: float = _rng.randf_range(3.0, 9.0)
		Kit.tube(neon, pied2, pied2 + dehors * t, 0.35 * t * 0.2, 0.02, [Color(0.2, 0.6, 1.0), Color(0.5, 0.3, 1.0), Color(0.1, 0.9, 0.9)][k2 % 3], 5)


# =================================================================== les rues

## Les rues (pavés plus clairs, des bordures de pierre, un fil de lumière bleue au ras du sol le long des
## trottoirs), la Place de la Lune (des dalles, une lune en mosaïque lumineuse), le Cercle, le chemin de ronde.
func _rues() -> void:
	var clair := Color(0.78, 0.76, 0.8)
	var bordure := Color(0.5, 0.48, 0.52)
	var fil := Color(0.15, 0.75, 1.0)
	var dalles: SurfaceTool = outil("dalles")
	var neon: SurfaceTool = outil("neon")
	# le Cercle et le chemin de ronde : des anneaux de pavés clairs bordés de lumière
	for anneau in [[CERCLE, 6.0], [RONDE, 4.5]]:
		var r: float = anneau[0]
		var l: float = anneau[1]
		Kit.anneau(outil("paves"), W(0, 0, 0.02), r - l * 0.5, r + l * 0.5, clair, 64)
		for cote in [-1.0, 1.0]:
			var rr: float = r + cote * l * 0.5
			for i in range(64):
				var a0: float = TAU * i / 64.0
				var a1: float = TAU * (i + 1) / 64.0
				if _dans_une_rue(A((a0 + a1) * 0.5, rr), 3.6):
					continue
				Kit.boite(outil("pierre"), (A(a0, rr, 0.06) + A(a1, rr, 0.06)) * 0.5, Vector3(0.35, 0.12, (A(a0, rr) - A(a1, rr)).length() + 0.05), Basis(Vector3.UP, -((a0 + a1) * 0.5)), bordure)
				Kit.boite(neon, (A(a0, rr - cote * 0.25, 0.03) + A(a1, rr - cote * 0.25, 0.03)) * 0.5, Vector3(0.06, 0.03, (A(a0, rr) - A(a1, rr)).length()), Basis(Vector3.UP, -((a0 + a1) * 0.5)), fil)
	# les rues droites (de la place jusqu'aux portes, et au donjon)
	for r in RUES:
		var a: float = r[1]
		var fin: float = r[2]
		var d: Vector3 = dir(a)
		var x: Vector3 = Vector3(-d.z, 0, d.x)
		var p0: Vector3 = A(a, PLACE - 0.5, 0.025)
		var p1: Vector3 = A(a, fin, 0.025)
		Kit.quad(outil("paves"), p0 + x * 3.0, p1 + x * 3.0, p1 - x * 3.0, p0 - x * 3.0, clair)
		for cote in [-1.0, 1.0]:
			var r0: float = PLACE
			while r0 < fin - 0.5:
				var r1: float = minf(r0 + 4.0, fin)
				var m: Vector3 = A(a, (r0 + r1) * 0.5) + x * cote * 3.0
				if absf(((r0 + r1) * 0.5) - CERCLE) > 3.4 and absf(((r0 + r1) * 0.5) - RONDE) > 2.6 and absf(((r0 + r1) * 0.5) - REMPART) > 2.0:
					Kit.boite(outil("pierre"), m + Vector3(0, 0.06, 0), Vector3(0.35, 0.12, r1 - r0), Basis(Vector3.UP, atan2(d.x, d.z)), bordure)
					Kit.boite(neon, m - x * cote * 0.25 + Vector3(0, 0.03, 0), Vector3(0.06, 0.03, r1 - r0), Basis(Vector3.UP, atan2(d.x, d.z)), fil)
				r0 = r1
	# la Place de la Lune : de grandes dalles, une lune en mosaïque lumineuse, un anneau de runes
	Kit.disque(dalles, W(0, 0, 0.04), PLACE, Color(0.86, 0.84, 0.9), 48)
	Kit.anneau(neon, W(0, 0, 0.05), PLACE - 0.5, PLACE - 0.3, Color(0.3, 0.8, 1.0), 64)
	for k in range(12):
		var ak: float = TAU * k / 12.0
		var pk: Vector3 = A(ak, PLACE - 1.6, 0.05)
		Kit.boite(neon, pk, Vector3(0.7, 0.02, 0.18), Basis(Vector3.UP, -ak), Color(0.5, 0.9, 1.0))


## Le point « p » est-il sur une des rues droites (à « l » m de son axe) ?
func _dans_une_rue(p: Vector3, l: float) -> bool:
	var q := Vector2(p.x - centre.x, p.z - centre.z)
	for r in RUES:
		var d := Vector2(cos(float(r[1])), sin(float(r[1])))
		var le_long: float = q.dot(d)
		if le_long > 0.0 and le_long < float(r[2]) and absf(q.dot(Vector2(-d.y, d.x))) < l:
			return true
	return false


## Le réseau des habitants : la place, le Cercle (16 points), les rues (un point tous les 7 m), le chemin de
## ronde (24 points), le sentier de la Lisière, la gare.
func _reseau() -> void:
	for k in range(8):
		_pt("place_%d" % k, A(TAU * k / 8.0 + PI / 8.0, PLACE - 3.0))
	for k in range(8):
		_link("place_%d" % k, "place_%d" % ((k + 1) % 8))
	for k in range(16):
		_pt("cercle_%d" % k, A(TAU * k / 16.0, CERCLE))
	for k in range(16):
		_link("cercle_%d" % k, "cercle_%d" % ((k + 1) % 16))
	for k in range(24):
		_pt("ronde_%d" % k, A(TAU * k / 24.0 + PI / 24.0, RONDE))
	for k in range(24):
		_link("ronde_%d" % k, "ronde_%d" % ((k + 1) % 24))
	for r in RUES:
		var nom: String = r[0]
		var a: float = r[1]
		var fin: float = minf(float(r[2]), RONDE if nom != "nord" else float(r[2]))
		var prec: String = ""
		var rr: float = PLACE + 1.0
		var i: int = 0
		while rr <= fin + 0.01:
			var id: String = _pt("rue_%s_%d" % [nom, i], A(a, rr))
			if prec != "":
				_link(prec, id)
			prec = id
			i += 1
			rr += 7.0
		# la rue rejoint la place, le Cercle, le chemin de ronde
		_link("rue_%s_0" % nom, _plus_proche("place_", A(a, PLACE)))
		_link(_plus_proche("rue_%s_" % nom, A(a, CERCLE)), _plus_proche("cercle_", A(a, CERCLE)))
		if nom != "nord":
			_link(prec, _plus_proche("ronde_", A(a, RONDE)))
			# et, par la porte, le sentier de la Lisière
			var dehors: String = _pt("porte_rempart_%s" % nom, A(a, REMPART + 5.0))
			_link(dehors, _plus_proche("ronde_", A(a, RONDE)))
	for k in range(20):
		_pt("sentier_%d" % k, A(TAU * k / 20.0, SENTIER))
	for k in range(20):
		_link("sentier_%d" % k, "sentier_%d" % ((k + 1) % 20))
	for nom2 in PORTES:
		var a2: float = 0.0
		for r2 in RUES:
			if r2[0] == nom2:
				a2 = r2[1]
		_link("porte_rempart_%s" % nom2, _plus_proche("sentier_", A(a2, SENTIER)))
	_pt("gare", W(GARE.x, GARE.y - 3.0))
	_link("gare", _plus_proche("sentier_", W(GARE.x, GARE.y)))
	_link("gare", "porte_rempart_sud")


func _plus_proche(prefixe: String, p: Vector3) -> String:
	var best: String = ""
	var bd: float = INF
	for k in points:
		if not str(k).begins_with(prefixe):
			continue
		var d: float = Vector2((points[k] as Vector3).x - p.x, (points[k] as Vector3).z - p.z).length()
		if d < bd:
			bd = d
			best = str(k)
	return best


# =================================================================== le rempart, ses tours, ses portes

func _rempart() -> void:
	var n: int = 96
	var pierre := Color(0.62, 0.6, 0.62)
	var ouvert: float = asin(PORTE_L * 0.5 / REMPART)
	var portes_a: Array = []
	for r in RUES:
		if r[0] in PORTES:
			portes_a.append(float(r[1]))
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		var am: float = (a0 + a1) * 0.5
		var trou: bool = false
		for pa in portes_a:
			if absf(angle_difference(am, pa)) < ouvert + PI / n:
				trou = true
		if trou:
			continue
		var p0: Vector3 = A(a0, REMPART)
		var p1: Vector3 = A(a1, REMPART)
		var m: Vector3 = (p0 + p1) * 0.5
		var l: float = p0.distance_to(p1) + 0.08
		var tour: float = atan2((p1 - p0).x, (p1 - p0).z)
		boite("pierre", m + Vector3(0, REMPART_H * 0.5, 0), Vector3(REMPART_EP, REMPART_H, l), pierre.darkened(0.04 * (i % 3)), tour)
		# le haut : un parapet crénelé côté dehors, et côté dedans, un liseré de néon violet
		Kit.creneaux(outil("pierre"), p0 + dir(am) * (REMPART_EP * 0.5 - 0.3) + Vector3(0, REMPART_H, 0), p1 + dir(am) * (REMPART_EP * 0.5 - 0.3) + Vector3(0, REMPART_H, 0), 0.6, pierre, 0.7, 1.0)
		Kit.boite(outil("neon"), m - dir(am) * (REMPART_EP * 0.5 + 0.02) + Vector3(0, REMPART_H - 0.35, 0), Vector3(0.05, 0.08, l), Basis(Vector3.UP, tour), Color(0.62, 0.3, 1.0))
		collision_boite(m + Vector3(0, REMPART_H * 0.5 + 0.5, 0), Vector3(REMPART_EP, REMPART_H + 1.0, l), tour)


## Huit tours rondes entre les portes : la pierre, une ceinture de néon, un toit d'ardoise en cône, une antenne
## qui clignote au sommet.
func _tours_rempart() -> void:
	for k in range(8):
		var a: float = TAU * k / 8.0 + PI / 8.0
		var c: Vector3 = A(a, REMPART)
		var r: float = 4.2
		var h: float = 12.0
		Kit.cylindre(outil("pierre"), c, r, 0.0, h, Color(0.6, 0.58, 0.6), 18)
		Kit.anneau(outil("pierre"), c + Vector3(0, h, 0), r - 0.6, r + 0.5, Color(0.55, 0.53, 0.56), 18)
		Kit.cylindre(outil("neon"), c, r + 0.04, h * 0.62, h * 0.62 + 0.22, Color(0.25, 0.85, 1.0), 18)
		Kit.cone(outil("ardoise"), c + Vector3(0, h, 0), r + 0.6, 6.5, Color(0.42, 0.46, 0.58), 18)
		for j in range(3):
			var aj: float = a + PI + (j - 1) * 0.5
			var pf: Vector3 = c + dir(aj) * (r + 0.02) + Vector3(0, h * 0.4 + j * 1.6, 0)
			Kit.boite(outil("vitre"), pf, Vector3(0.05, 0.9, 0.35), Basis(Vector3.UP, -aj), Color(1.0, 0.7, 0.4))
		tube("lisse", c + Vector3(0, h + 6.3, 0), c + Vector3(0, h + 9.5, 0), 0.08, 0.04, Color(0.25, 0.25, 0.28), 5)
		Kit.boule(outil("neon|loin"), c + Vector3(0, h + 9.6, 0), Vector3.ONE * 0.22, Color(1.0, 0.15, 0.2), 8)
		collision_cylindre(c, r, h)
		noter_obstacle(c, r + 1.0)
		objets["tour_%d" % k] = c


## Les trois portes : une arche de pierre, une herse de lumière (un hologramme rouge, relevé : on passe), les
## bannières de la Meute de part et d'autre, une enseigne au-dessus de celle du sud (« LUNEGARDE »).
func _portes() -> void:
	for r in RUES:
		if not (r[0] in PORTES):
			continue
		var a: float = r[1]
		var d: Vector3 = dir(a)
		var x: Vector3 = Vector3(-d.z, 0, d.x)
		var c: Vector3 = A(a, REMPART)
		var tour: float = atan2(d.x, d.z)
		var b := Basis(Vector3.UP, tour)
		# les deux piliers et le linteau (plus haut que le rempart)
		for s in [-1.0, 1.0]:
			var pp: Vector3 = c + x * s * (PORTE_L * 0.5 + 0.9)
			boite("pierre", pp + Vector3(0, 5.0, 0), Vector3(1.8, 10.0, 3.4), Color(0.58, 0.56, 0.58), tour)
			Kit.creneaux(outil("pierre"), pp + Vector3(0, 10.0, 0) - x * 0.9, pp + Vector3(0, 10.0, 0) + x * 0.9, 3.4, Color(0.58, 0.56, 0.58), 0.45, 0.8)
			collision_boite(pp + Vector3(0, 5.0, 0), Vector3(1.8, 10.0, 3.4), tour)
			# la bannière, sur la face de dehors
			var ban: Vector3 = pp + d * 1.75 + Vector3(0, 6.3, 0)
			Kit.quad_uv(outil("banniere"), ban + x * 0.7 - Vector3(0, 2.6, 0), ban - x * 0.7 - Vector3(0, 2.6, 0), ban - x * 0.7 + Vector3(0, 2.6, 0), ban + x * 0.7 + Vector3(0, 2.6, 0), Rect2(0, 0, 1, 1))
		boite("pierre", c + Vector3(0, 8.6, 0), Vector3(PORTE_L + 0.4, 2.8, 3.4), Color(0.6, 0.58, 0.6), tour)
		# la herse de lumière, relevée sous le linteau (des barreaux rouges qui luisent)
		for k in range(7):
			var xb: float = (k - 3) * PORTE_L / 7.0
			Kit.boite(outil("holo"), c + x * xb + Vector3(0, 6.6, 0), Vector3(0.08, 1.6, 0.08), b, Color(1.0, 0.15, 0.2))
		Kit.boite(outil("neon"), c + Vector3(0, 7.25, 0) + d * 1.72, Vector3(PORTE_L, 0.1, 0.05), b, Color(1.0, 0.2, 0.25))
		objets["porte_" + str(r[0])] = c
		noter_obstacle(c, 1.0)
		if r[0] == "sud":
			_enseigne(c + d * 1.74 + Vector3(0, 8.6, 0), d, 5.2, "lunegarde")


## Une enseigne au néon (une case de enseignes_lunegarde.png) : posée à plat contre un mur (« face » : vers où
## elle regarde), large de « l » ; la hauteur suit l'image (8 pour 1).
func _enseigne(c: Vector3, face: Vector3, l: float, quoi: String) -> void:
	var i: int = Kit.ENSEIGNES.find(quoi)
	if i < 0:
		return
	face.y = 0.0
	face = face.normalized()
	var x: Vector3 = Vector3.UP.cross(face).normalized()
	var h: float = l / 8.0
	var uv := Rect2(0.0, float(i) / Kit.N_ENSEIGNES, 1.0, 1.0 / Kit.N_ENSEIGNES)
	Kit.quad_uv(outil("enseignes"), c - x * l * 0.5 - Vector3(0, h * 0.5, 0), c + x * l * 0.5 - Vector3(0, h * 0.5, 0), c + x * l * 0.5 + Vector3(0, h * 0.5, 0), c - x * l * 0.5 + Vector3(0, h * 0.5, 0), uv)


## Pour les bâtisses : une enseigne au néon (le même dessin).
func enseigne(c: Vector3, face: Vector3, l: float, quoi: String) -> void:
	_enseigne(c, face, l, quoi)


## Une affiche (une des quatre, 0 à 3) collée à plat contre un mur.
func affiche(c: Vector3, face: Vector3, k: int, taille: float = 1.0) -> void:
	face.y = 0.0
	face = face.normalized()
	var x: Vector3 = Vector3.UP.cross(face).normalized()
	var s: float = 0.5 * taille
	var uv := Rect2(0.5 * (k % 2), 0.5 * ((k / 2) % 2), 0.5, 0.5)
	var p: Vector3 = c + face * 0.02
	Kit.quad_uv(outil("affiches"), p - x * s - Vector3(0, s, 0), p + x * s - Vector3(0, s, 0), p + x * s + Vector3(0, s, 0), p - x * s + Vector3(0, s, 0), uv)


## Une bannière de la Meute pendue à un mur.
func banniere(c: Vector3, face: Vector3, l: float) -> void:
	face.y = 0.0
	face = face.normalized()
	var x: Vector3 = Vector3.UP.cross(face).normalized()
	var p: Vector3 = c + face * 0.03
	Kit.quad_uv(outil("banniere"), p - x * l * 0.5 - Vector3(0, l, 0), p + x * l * 0.5 - Vector3(0, l, 0), p + x * l * 0.5 + Vector3(0, l, 0), p - x * l * 0.5 + Vector3(0, l, 0), Rect2(0, 0, 1, 1))


## Un écran (ce qu'affichent les écrans de la ville).
func ecran(c: Vector3, face: Vector3, l: float, h: float) -> void:
	face.y = 0.0
	face = face.normalized()
	var x: Vector3 = Vector3.UP.cross(face).normalized()
	var p: Vector3 = c + face * 0.04
	Kit.boite(outil("lisse"), c, Vector3(l + 0.16, h + 0.16, 0.06), Basis(x, Vector3.UP, face), Color(0.12, 0.12, 0.14))
	Kit.quad_uv(outil("ecran"), p - x * l * 0.5 - Vector3(0, h * 0.5, 0), p + x * l * 0.5 - Vector3(0, h * 0.5, 0), p + x * l * 0.5 + Vector3(0, h * 0.5, 0), p - x * l * 0.5 + Vector3(0, h * 0.5, 0), Rect2(0, 0, 1, 1))


# =================================================================== la Place de la Lune, l'Horloge-Lune

func _place() -> void:
	# huit bancs de pierre tournés vers l'horloge, quatre lanternes doubles
	for k in range(8):
		var a: float = TAU * k / 8.0
		var p: Vector3 = A(a, PLACE - 5.2)
		_banc(p, -dir(a))
	for k2 in range(4):
		var a2: float = TAU * k2 / 4.0 + PI / 4.0
		lanternes.append(A(a2, PLACE - 1.2))
	objets["place"] = W(0, 0)
	# les places des habitants : sur les bancs, autour de l'horloge (on bavarde), et celle du crieur
	for k3 in range(8):
		var a3: float = TAU * k3 / 8.0
		_spot("place_banc_%d" % (k3 + 1), A(a3, PLACE - 5.2) + dir(a3) * 0.25, -dir(a3), "assis", "place_%d" % k3)
	for k4 in range(6):
		var a4: float = TAU * k4 / 6.0 + 0.3
		_spot("place_%d" % (k4 + 1), A(a4, 8.6), -dir(a4), "debout", "place_%d" % (k4 % 8))
	_spot("crieur", A(PI * 0.5 + 0.25, 7.5), dir(PI * 0.5 + 0.25), "debout", "place_2")


## Un banc de pierre (assise, deux pieds), noté pour s'y asseoir.
func _banc(c: Vector3, face: Vector3) -> void:
	var t: float = atan2(face.x, face.z)
	var b := Basis(Vector3.UP, t)
	boite("pierre", c + Vector3(0, 0.45, 0), Vector3(1.9, 0.12, 0.55), Color(0.7, 0.68, 0.72), t)
	boite("pierre", c + Vector3(0, 0.2, 0) + b * Vector3(0.75, 0, 0), Vector3(0.18, 0.4, 0.45), Color(0.62, 0.6, 0.64), t)
	boite("pierre", c + Vector3(0, 0.2, 0) + b * Vector3(-0.75, 0, 0), Vector3(0.18, 0.4, 0.45), Color(0.62, 0.6, 0.64), t)
	Kit.boite(outil("neon"), c + Vector3(0, 0.38, 0) + b * Vector3(0, 0, 0.28), Vector3(1.8, 0.03, 0.03), b, Color(0.3, 0.8, 1.0))
	collision_boite(c + Vector3(0, 0.25, 0), Vector3(1.9, 0.5, 0.55), t)
	bancs.append([c, face.normalized()])
	noter_obstacle(c, 1.2)


## L'Horloge-Lune : une tour carrée de pierre (une horloge sur chaque face, ses aiguilles), un toit en pointe
## d'ardoise, et au-dessus, une grande lune holographique qui tourne sur elle-même.
func _horloge() -> void:
	var c: Vector3 = W(0, 0)
	var l: float = 5.0
	var h: float = 22.0
	boite("pierre", c + Vector3(0, 1.0, 0), Vector3(l + 1.4, 2.0, l + 1.4), Color(0.55, 0.53, 0.56))
	boite("pierre", c + Vector3(0, h * 0.5, 0), Vector3(l, h, l), Color(0.64, 0.62, 0.64))
	for k in range(4):
		var a: float = TAU * k / 4.0
		var f: Vector3 = dir(a)
		var x: Vector3 = Vector3(-f.z, 0, f.x)
		# le cadran : un disque clair, les douze heures, un anneau de néon
		var cc: Vector3 = c + f * (l * 0.5 + 0.05) + Vector3(0, h - 4.2, 0)
		var st: SurfaceTool = outil("lisse")
		for i in range(24):
			var b0: float = TAU * i / 24.0
			var b1: float = TAU * (i + 1) / 24.0
			Kit.tri(st, cc, cc + (x * cos(b0) + Vector3.UP * sin(b0)) * 1.9, cc + (x * cos(b1) + Vector3.UP * sin(b1)) * 1.9, Color(0.92, 0.9, 0.82))
		for i2 in range(12):
			var b2: float = TAU * i2 / 12.0
			Kit.boite(outil("sombre"), cc + f * 0.03 + (x * cos(b2) + Vector3.UP * sin(b2)) * 1.6, Vector3(0.12, 0.12, 0.04), Basis(x, Vector3.UP, f), Color(0.1, 0.1, 0.12))
		for i3 in range(32):
			var b3: float = TAU * i3 / 32.0
			var b4: float = TAU * (i3 + 1) / 32.0
			Kit.tube(outil("neon"), cc + f * 0.04 + (x * cos(b3) + Vector3.UP * sin(b3)) * 2.0, cc + f * 0.04 + (x * cos(b4) + Vector3.UP * sin(b4)) * 2.0, 0.05, 0.05, Color(1.0, 0.85, 0.4), 4, false)
		# les aiguilles (des nœuds : elles tournent avec l'heure)
		for j in [[12, 1.0, 0.09], [60, 1.5, 0.06]]:
			var piv := Node3D.new()
			add_child(piv)
			piv.global_transform = Transform3D(Basis(-x, Vector3.UP, -f).orthonormalized(), cc + f * 0.08)
			var mi := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(float(j[2]), float(j[1]), 0.03)
			mi.mesh = bm
			mi.position = Vector3(0, float(j[1]) * 0.5 - 0.15, 0)
			mi.material_override = _mats["sombre"]
			var mm := StandardMaterial3D.new()
			mm.albedo_color = Color(0.08, 0.07, 0.1)
			mi.material_override = mm
			mi.visibility_range_end = 400.0
			piv.add_child(mi)
			aiguilles.append([piv, int(j[0])])
		# des fentes de fenêtre, une bannière plus bas
		for y in [6.0, 10.0, 14.0]:
			Kit.boite(outil("vitre"), c + f * (l * 0.5 + 0.03) + Vector3(0, y, 0), Vector3(0.4, 1.2, 0.05), Basis(x, Vector3.UP, f), Color(1.0, 0.75, 0.45))
		banniere(c + f * (l * 0.5 + 0.02) + Vector3(0, 3.6, 0), f, 1.6)
	# le haut : une corniche, quatre clochetons, le toit en pointe
	boite("pierre", c + Vector3(0, h + 0.3, 0), Vector3(l + 0.8, 0.6, l + 0.8), Color(0.58, 0.56, 0.6))
	for k2 in range(4):
		var coin: Vector3 = c + Vector3((1 if k2 % 2 == 0 else -1) * (l * 0.5 + 0.1), h + 0.6, (1 if k2 < 2 else -1) * (l * 0.5 + 0.1))
		Kit.cone(outil("ardoise"), coin, 0.5, 2.0, Color(0.4, 0.44, 0.56), 8)
	Kit.pyramide(outil("ardoise"), Transform3D(Basis(), c + Vector3(0, h + 0.6, 0)), l, l, 6.0, 0.3, Color(0.4, 0.44, 0.56))
	tube("lisse", c + Vector3(0, h + 6.4, 0), c + Vector3(0, h + 9.0, 0), 0.1, 0.06, Color(0.3, 0.3, 0.32), 6)
	collision_boite(c + Vector3(0, h * 0.5, 0), Vector3(l + 1.4, h, l + 1.4), 0.0)
	noter_obstacle(c, 5.5)
	# la lune holographique : une sphère de lignes de lumière, ses cratères, un anneau
	lune = Node3D.new()
	lune.name = "Lune_holo"
	add_child(lune)
	lune.global_position = c + Vector3(0, h + 13.5, 0)
	var st2 := SurfaceTool.new()
	st2.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i4 in range(12):
		var lat: float = -PI * 0.5 + PI * (i4 + 0.5) / 12.0
		for i5 in range(32):
			var lo0: float = TAU * i5 / 32.0
			var lo1: float = TAU * (i5 + 1) / 32.0
			Kit.tube(st2, Vector3(cos(lat) * cos(lo0), sin(lat), cos(lat) * sin(lo0)) * 4.0, Vector3(cos(lat) * cos(lo1), sin(lat), cos(lat) * sin(lo1)) * 4.0, 0.03, 0.03, Color(0.75, 0.9, 1.0), 3, false)
	for i6 in range(16):
		var lo: float = TAU * i6 / 16.0
		for i7 in range(16):
			var la0: float = -PI * 0.5 + PI * i7 / 16.0
			var la1: float = -PI * 0.5 + PI * (i7 + 1) / 16.0
			Kit.tube(st2, Vector3(cos(la0) * cos(lo), sin(la0), cos(la0) * sin(lo)) * 4.0, Vector3(cos(la1) * cos(lo), sin(la1), cos(la1) * sin(lo)) * 4.0, 0.025, 0.025, Color(0.6, 0.8, 1.0), 3, false)
	for cr in [[Vector3(0.5, 0.4, 0.75), 0.9], [Vector3(-0.6, -0.2, 0.75), 0.6], [Vector3(0.1, -0.7, 0.7), 0.7], [Vector3(-0.3, 0.75, -0.55), 0.5], [Vector3(0.7, -0.1, -0.7), 0.8]]:
		var cp: Vector3 = (cr[0] as Vector3).normalized() * 4.02
		Kit.boule(st2, cp, Vector3.ONE * float(cr[1]), Color(1.0, 0.95, 0.75), 10)
	Kit.anneau(st2, Vector3.ZERO, 5.2, 5.5, Color(0.4, 0.8, 1.0), 48)
	var mi2 := MeshInstance3D.new()
	mi2.mesh = st2.commit()
	mi2.material_override = _mats["holo"]
	mi2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi2.set_meta("portee_libre", true)
	lune.add_child(mi2)
	lampe(c + Vector3(0, h + 13.5, 0), Color(0.6, 0.8, 1.0), 40.0, 1.6)
	objets["horloge"] = c + Vector3(0, 0, l * 0.5 + 1.2)


# =================================================================== le Donjon du Croc

## Le donjon : un grand corps de pierre adossé au rempart nord, quatre tours d'angle, des mâchicoulis, une
## grande porte fermée (pour l'instant), des écrans et des antennes sur le toit.
func _donjon() -> void:
	var c: Vector3 = W(DONJON.x, DONJON.y)
	var lx: float = 24.0
	var lz: float = 16.0
	var h: float = 17.0
	var pierre := Color(0.56, 0.54, 0.58)
	boite("pierre", c + Vector3(0, h * 0.5, 0), Vector3(lx, h, lz), pierre)
	Kit.creneaux(outil("pierre"), c + Vector3(-lx * 0.5, h, lz * 0.5 - 0.3), c + Vector3(lx * 0.5, h, lz * 0.5 - 0.3), 0.6, pierre, 0.8, 1.1)
	Kit.creneaux(outil("pierre"), c + Vector3(-lx * 0.5, h, -lz * 0.5 + 0.3), c + Vector3(lx * 0.5, h, -lz * 0.5 + 0.3), 0.6, pierre, 0.8, 1.1)
	Kit.creneaux(outil("pierre"), c + Vector3(-lx * 0.5 + 0.3, h, -lz * 0.5), c + Vector3(-lx * 0.5 + 0.3, h, lz * 0.5), 0.6, pierre, 0.8, 1.1)
	Kit.creneaux(outil("pierre"), c + Vector3(lx * 0.5 - 0.3, h, -lz * 0.5), c + Vector3(lx * 0.5 - 0.3, h, lz * 0.5), 0.6, pierre, 0.8, 1.1)
	for k in range(4):
		var coin: Vector3 = c + Vector3((1 if k % 2 == 0 else -1) * lx * 0.5, 0, (1 if k < 2 else -1) * lz * 0.5)
		Kit.cylindre(outil("pierre"), coin, 3.2, 0.0, h + 5.0, pierre.lightened(0.04), 16)
		Kit.cone(outil("ardoise"), coin + Vector3(0, h + 5.0, 0), 3.8, 7.0, Color(0.36, 0.4, 0.54), 16)
		Kit.cylindre(outil("neon"), coin, 3.24, h - 1.0, h - 0.8, Color(0.62, 0.3, 1.0), 16)
		collision_cylindre(coin, 3.2, h + 5.0)
	# la façade (au sud, vers la place) : la grande porte, deux torches de néon, les fenêtres, la bannière
	var f := Vector3(0, 0, 1)
	var fa: Vector3 = c + Vector3(0, 0, lz * 0.5 + 0.05)
	Kit.boite(outil("bois"), fa + Vector3(0, 2.6, 0), Vector3(4.2, 5.2, 0.2), Basis(), Color(0.32, 0.22, 0.16))
	for s in [-1.0, 1.0]:
		Kit.boite(outil("pierre"), fa + Vector3(s * 2.5, 2.8, 0.15), Vector3(0.7, 5.6, 0.6), Basis(), pierre.darkened(0.1))
		Kit.tube(outil("neon"), fa + Vector3(s * 3.4, 2.2, 0.35), fa + Vector3(s * 3.4, 3.4, 0.35), 0.08, 0.08, Color(1.0, 0.45, 0.15), 6)
		banniere(fa + Vector3(s * 7.0, 10.5, 0), f, 2.2)
	Kit.boite(outil("pierre"), fa + Vector3(0, 5.6, 0.15), Vector3(5.6, 0.7, 0.6), Basis(), pierre.darkened(0.1))
	for y in [8.0, 12.5]:
		for xw in [-9.0, -4.5, 4.5, 9.0]:
			Kit.boite(outil("vitre"), fa + Vector3(xw, y, 0.02), Vector3(1.0, 2.0, 0.05), Basis(), Color(1.0, 0.72, 0.4))
	ecran(fa + Vector3(0, 9.5, 0.1), f, 3.6, 2.0)
	# le toit : des antennes, deux paraboles
	for k2 in range(5):
		var pa: Vector3 = c + Vector3(-8.0 + k2 * 4.0, h, -3.0 + (k2 % 2) * 4.0)
		tube("lisse", pa, pa + Vector3(0, 4.0 + (k2 % 3) * 2.0, 0), 0.08, 0.04, Color(0.3, 0.3, 0.33), 5)
		Kit.boule(outil("neon|loin"), pa + Vector3(0, 4.1 + (k2 % 3) * 2.0, 0), Vector3.ONE * 0.18, Color(1.0, 0.15, 0.2), 8)
	for s2 in [-1.0, 1.0]:
		var pd: Vector3 = c + Vector3(s2 * 5.0, h + 1.6, 3.0)
		Kit.boule(outil("lisse"), pd, Vector3(1.4, 0.4, 1.4), Color(0.75, 0.76, 0.8), 12)
		tube("lisse", pd + Vector3(0, -1.6, 0), pd, 0.12, 0.12, Color(0.3, 0.3, 0.32), 6)
	collision_boite(c + Vector3(0, h * 0.5, 0), Vector3(lx, h, lz), 0.0)
	noter_obstacle(c, 15.0)
	objets["donjon_porte"] = fa + Vector3(0, 0, 1.6)
	var np: String = _pt("donjon_porte", fa + Vector3(0, 0, 2.5))
	_link(np, _plus_proche("rue_nord_", fa))
	for s3 in [-1.0, 1.0]:
		_spot("donjon_garde_%d" % (1 if s3 < 0.0 else 2), fa + Vector3(s3 * 4.2, 0, 1.6), f, "debout", np)


# =================================================================== les bâtiments

## Les parcelles : le long des rues droites (de part et d'autre, tous les 14 m), au bord intérieur du Cercle
## (face à la place), au bord du chemin de ronde (face au rempart). Certaines sont des échoppes (ce qu'on y
## trouve, qui la tient) ; le Marché et la Rampe en prennent la place.
func _lots() -> void:
	var r_lots: Array = []
	for r in RUES:
		var a: float = r[1]
		var d: Vector3 = dir(a)
		var x: Vector3 = Vector3(-d.z, 0, d.x)
		var rangs: Array = [48.0, 62.0, 76.0] if r[0] != "nord" else [43.0]
		for rr in rangs:
			for s in [-1.0, 1.0]:
				r_lots.append({"pos": A(a, rr) + x * s * 10.5, "face": -x * s, "w": 9.5, "d": 8.5, "rue": str(r[0]), "rang": rr, "cote": s})
	var milieux: Array = [PI * 0.25, PI * 0.75, -PI * 0.75, -PI * 0.25]
	for m in milieux:
		for s2 in [-1.0, 1.0]:
			var ai: float = m + s2 * 0.25
			if absf(angle_difference(m, MARCHE_A)) < 0.1:
				continue
			r_lots.append({"pos": A(ai, 39.5), "face": -dir(ai), "w": 9.0, "d": 8.0, "rue": "cercle", "rang": 39.5, "cote": s2, "secteur": m})
		for s3 in [-1.0, 0.0, 1.0]:
			var ao: float = m + s3 * 0.36
			r_lots.append({"pos": A(ao, 79.0), "face": dir(ao), "w": 10.0, "d": 8.0, "rue": "ronde", "rang": 79.0, "cote": s3, "secteur": m})
	# les échoppes : [rue, rang, côté (ou secteur), métier, enseigne, « E : entrer … », proprio]
	var echoppes: Array = [
		["cercle", 39.5, -1.0, PI * 0.25, "cafe", "taverne", "au Croc Électrique", "Le Croc Électrique", "griotte_lg"],
		["ronde", 79.0, 0.0, PI * 0.25, "forge", "forge", "à la Forge-Néon", "La Forge-Néon", "tison_lg"],
		["cercle", 39.5, 1.0, -PI * 0.25, "atelier", "atelier", "chez Pièces & Prothèses", "Pièces & Prothèses", "boulon_lg"],
		["cercle", 39.5, -1.0, -PI * 0.25, "location", "location", "chez Trottis & Skates", "Trottis & Skates", "ollie_lg"],
		["cercle", 39.5, 1.0, -PI * 0.75, "apothicaire", "apothicaire", "chez Herbes & Circuits", "Herbes & Circuits", "sauge_lg"],
		["ronde", 79.0, 0.0, -PI * 0.75, "libraire", "archives", "aux Archives du Croc", "Archives du Croc", "grimoire_lg"],
		["nord", 43.0, -1.0, 0.0, "horloger", "horloger", "aux Rouages de Lune", "Rouages de Lune", "tictac_lg"],
		["sud", 48.0, -1.0, 0.0, "boulangerie", "boulangerie", "au Fournil de la Lune", "Le Fournil de la Lune", "miche_lg"],
		["ouest", 48.0, -1.0, 0.0, "couture", "couture", "chez Cuirs & Néons", "Cuirs & Néons", "zip_lg"],
		["ouest", 48.0, 1.0, 0.0, "barbier", "barbier", "chez le Toiletteur", "Le Toiletteur", "frange_lg"],
	]
	for e in echoppes:
		for l in r_lots:
			if str(l["rue"]) == str(e[0]) and absf(float(l["rang"]) - float(e[1])) < 0.1 and absf(float(l["cote"]) - float(e[2])) < 0.1 \
					and (not l.has("secteur") or absf(angle_difference(float(l["secteur"]), float(e[3]))) < 0.1):
				l["metier"] = e[4]
				l["enseigne"] = e[5]
				l["entrer"] = e[6]
				l["nom"] = e[7]
				l["proprio"] = e[8]
	# le genre de chaque bâtisse : les échoppes ont le leur ; ailleurs, selon le quartier (le nord-est, le
	# quartier des Néons, a ses conteneurs) et au hasard (une graine fixe : toujours la même ville)
	var r2 := RandomNumberGenerator.new()
	r2.seed = 961
	var i: int = 0
	for l2 in r_lots:
		var genre: String
		if l2.has("metier"):
			genre = "atelier" if str(l2["metier"]) in ["forge", "atelier", "location"] else "echoppe"
			if str(l2["metier"]) == "cafe":
				genre = "taverne"
		else:
			var p: Vector3 = l2["pos"]
			var q := Vector2(p.x - centre.x, p.z - centre.z)
			var ang: float = atan2(q.y, q.x)
			var neons: bool = ang < -0.15 and ang > -PI * 0.5 + 0.15
			var choix: Array = ["colombage", "colombage", "colombage", "haute", "tour", "pierre"]
			if neons:
				choix = ["conteneur", "conteneur", "colombage", "haute", "pierre"]
			genre = choix[r2.randi() % choix.size()]
		l2["genre"] = genre
		l2["id"] = "lg_%02d" % i
		l2["seed"] = 9600 + i * 17
		i += 1
		lots.append(l2)


func _batir(de: int, a: int) -> void:
	for i in range(de, mini(a, lots.size())):
		var l: Dictionary = lots[i]
		var porte: Vector3 = Batisses.batir(self, l)
		var nom: String = "porte_" + str(l["id"])
		if l.has("proprio") and str(l["proprio"]) != "":
			nom = "boutique_" + str(l["enseigne"])
		_pt(nom, porte)
		_link(nom, proche_rue(porte))
		doors[nom] = porte
		l["porte"] = porte
		l["nom_porte"] = nom
		maisons.append({"nom": nom, "pos": l["pos"], "face": l["face"], "w": l["w"], "d": l["d"], "genre": l["genre"],
			"metier": l.get("metier", ""), "proprio": l.get("proprio", ""), "enseigne": l.get("nom", ""), "entrer": l.get("entrer", "")})
		noter_obstacle(l["pos"], maxf(float(l["w"]), float(l["d"])) * 0.62)
		# devant chaque boutique, la place de qui la tient (il attend le client sur le pas de sa porte) ; autour
		# des tables de la terrasse de la taverne, quatre places assises
		var fc: Vector3 = (l["face"] as Vector3).normalized()
		if l.has("enseigne"):
			var cote: Vector3 = Vector3(-fc.z, 0, fc.x)
			_spot("devant_" + str(l["enseigne"]), porte + fc * 1.4 + cote * 1.3, fc, "debout", nom)
		if l.has("terrasse"):
			var kt: int = 1
			for tp in l["terrasse"]:
				for an in [0.4 + TAU / 3.0, 0.4 + TAU * 2.0 / 3.0]:
					var ps: Vector3 = (tp as Vector3) + Vector3(cos(an), 0, sin(an)) * 0.85
					_spot("terrasse_%d" % kt, ps, (tp as Vector3) - ps, "assis", nom)
					kt += 1


# =================================================================== le Marché de la Pleine Lune

## Six étals sous des auvents rayés, autour d'une petite place dallée ; des lampions, une enseigne en arc.
func _marche() -> void:
	var c: Vector3 = A(MARCHE_A, MARCHE_R)
	objets["marche"] = c
	Kit.disque(outil("dalles"), c + Vector3(0, 0.035, 0), 12.5, Color(0.8, 0.76, 0.7), 32)
	var cols: Array = [Color(0.8, 0.15, 0.3), Color(0.15, 0.45, 0.8), Color(0.85, 0.6, 0.1), Color(0.2, 0.65, 0.35), Color(0.55, 0.2, 0.7), Color(0.9, 0.35, 0.15)]
	for k in range(6):
		var a: float = MARCHE_A + PI + (k - 2.5) * 0.62
		var p: Vector3 = c + dir(a) * 9.0
		var face: Vector3 = -dir(a)
		var t: float = atan2(face.x, face.z)
		var b := Basis(Vector3.UP, t)
		# le comptoir, les quatre poteaux, l'auvent rayé, un néon sous l'auvent
		boite("bois", p + Vector3(0, 0.5, 0), Vector3(3.0, 1.0, 1.0), Color(0.5, 0.36, 0.24), t)
		for s in [-1.0, 1.0]:
			for s2 in [-1.0, 1.0]:
				tube("bois", p + b * Vector3(s * 1.45, 0, s2 * 0.6 - 0.3), p + b * Vector3(s * 1.45, 2.5, s2 * 0.6 - 0.3), 0.06, 0.06, Color(0.4, 0.28, 0.18), 5)
		for j in range(6):
			var xj: float = (j - 2.5) * 0.55
			Kit.boite(outil("tissu"), p + b * Vector3(xj, 2.55, -0.1), Vector3(0.55, 0.05, 2.0), b * Basis(Vector3.RIGHT, -0.22), cols[k] if j % 2 == 0 else Color(0.95, 0.93, 0.88))
		Kit.boite(outil("neon"), p + b * Vector3(0, 2.3, 0.62), Vector3(3.0, 0.04, 0.04), b, (cols[k] as Color).lightened(0.3))
		collision_boite(p + Vector3(0, 0.55, 0), Vector3(3.0, 1.1, 1.0), t)
		noter_obstacle(p, 2.0)
		objets["etal_%d" % (k + 1)] = p + Vector3(0, 1.0, 0)
		objets["etal_%d_face" % (k + 1)] = face
		# le marchand derrière, un client devant
		var nd: String = _pt("marche_%d" % k, p + face * 2.2)
		_link(nd, proche_rue(p + face * 4.0))
		_spot("etal_%d" % (k + 1), p - face * 1.0, face, "comptoir", nd)
		_spot("marche_client_%d" % (k + 1), p + face * 1.5, -face, "debout", nd)
	var np: String = _pt("marche_place", c)
	_link(np, _plus_proche("cercle_", c))
	for k2 in range(6):
		_link("marche_%d" % k2, np)
	# l'enseigne en arc, à l'entrée (côté Cercle)
	var e: Vector3 = c - dir(MARCHE_A) * 12.5
	var fe: Vector3 = -dir(MARCHE_A)
	var xe: Vector3 = Vector3(-fe.z, 0, fe.x)
	for s3 in [-1.0, 1.0]:
		tube("lisse", e + xe * s3 * 3.2, e + xe * s3 * 3.2 + Vector3(0, 4.2, 0), 0.1, 0.1, Color(0.2, 0.2, 0.24), 6)
	_enseigne(e + Vector3(0, 4.3, 0), fe, 6.4, "marche")
	lanternes.append(c + dir(MARCHE_A + PI * 0.5) * 11.0)
	lanternes.append(c + dir(MARCHE_A - PI * 0.5) * 11.0)


# =================================================================== la Rampe (le skatepark)

## La Rampe : une dalle de béton lisse, deux grandes courbes (quarter pipes) aux deux bouts, une boîte à
## sauts au milieu (deux pentes et un plateau), deux tremplins, une barre, des projecteurs.
## Les formes portent les trottinettes et les skates (et les piétons).
var rampe_formes: Array = []                       # [type, repère, mesures] (engins_lunegarde : la hauteur du sol)


func _rampe() -> void:
	var c: Vector3 = A(RAMPE_A, RAMPE_R)
	objets["rampe"] = c
	var axe: Vector3 = dir(RAMPE_A + PI * 0.5)        # la longueur de la Rampe (en travers de son rayon)
	var t: float = atan2(axe.x, axe.z)
	var b := Basis(Vector3.UP, t)
	var lx: float = 15.0                               # demi-largeur
	var lz: float = 17.0                               # demi-longueur (le long de axe)
	var beton := Color(0.62, 0.63, 0.67)
	# la dalle (un peu au-dessus des pavés), son bord peint
	Kit.boite(outil("beton"), c + Vector3(0, 0.03, 0), Vector3(lx * 2.0, 0.06, lz * 2.0), b, beton)
	for s in [-1.0, 1.0]:
		Kit.boite(outil("neon"), c + b * Vector3(s * lx, 0.07, 0), Vector3(0.08, 0.04, lz * 2.0), b, Color(1.0, 0.5, 0.1))
	# les deux courbes, aux deux bouts : 3 m de haut, 4 m de long, en douze pans
	for s2 in [-1.0, 1.0]:
		var prev := Vector2(0.0, 0.0)
		for i in range(1, 13):
			var u: float = float(i) / 12.0
			var ang: float = u * PI * 0.5 * 0.92
			var pz: float = sin(ang) * 3.2
			var py: float = (1.0 - cos(ang)) * 3.2
			var z0: float = lz - 4.0 + prev.x
			var z1: float = lz - 4.0 + pz
			var a0: Vector3 = c + b * Vector3(-lx, prev.y + 0.06, s2 * z0)
			var a1: Vector3 = c + b * Vector3(lx, prev.y + 0.06, s2 * z0)
			var q0: Vector3 = c + b * Vector3(-lx, py + 0.06, s2 * z1)
			var q1: Vector3 = c + b * Vector3(lx, py + 0.06, s2 * z1)
			quad_dessus(outil("beton"), a0, a1, q1, q0, beton.lightened(0.05))
			var pts := PackedVector3Array([a0, a1, q0, q1, a0 - Vector3(0, 0.3, 0), a1 - Vector3(0, 0.3, 0), q0 - Vector3(0, 0.3, 0), q1 - Vector3(0, 0.3, 0)])
			pts.append(c + b * Vector3(-lx, 0.0, s2 * z1))
			pts.append(c + b * Vector3(lx, 0.0, s2 * z1))
			collision_convexe(pts)
			prev = Vector2(pz, py)
		# le dos de la courbe, la plateforme en haut, le liseré (coping)
		var haut: float = prev.y + 0.06
		var zb: float = lz - 4.0 + prev.x
		Kit.boite(outil("beton"), c + b * Vector3(0, haut * 0.5, s2 * (zb + 0.9)), Vector3(lx * 2.0, haut, 1.8), b, beton.darkened(0.1))
		Kit.tube(outil("lisse"), c + b * Vector3(-lx, haut + 0.03, s2 * zb), c + b * Vector3(lx, haut + 0.03, s2 * zb), 0.06, 0.06, Color(0.75, 0.75, 0.8), 6)
		Kit.boite(outil("neon"), c + b * Vector3(0, haut - 0.4, s2 * (zb + 1.82)), Vector3(lx * 2.0, 0.06, 0.04), b, Color(1.0, 0.5, 0.1))
		collision_boite(c + b * Vector3(0, haut * 0.5, s2 * (zb + 0.9)), Vector3(lx * 2.0, haut, 1.8), t)
		rampe_formes.append(["courbe", s2, haut])
	# la boîte à sauts : deux pentes de 2,5 m, un plateau de 3 m, 0,8 m de haut, au milieu
	var hb: float = 0.8
	var pente: float = 2.5
	var plat: float = 1.5
	var lb: float = 3.0
	for s3 in [-1.0, 1.0]:
		var a0b: Vector3 = c + b * Vector3(-lb, 0.06, s3 * (plat + pente))
		var a1b: Vector3 = c + b * Vector3(lb, 0.06, s3 * (plat + pente))
		var q0b: Vector3 = c + b * Vector3(-lb, hb, s3 * plat)
		var q1b: Vector3 = c + b * Vector3(lb, hb, s3 * plat)
		quad_dessus(outil("beton"), a0b, a1b, q1b, q0b, beton.lightened(0.08))
		collision_convexe(PackedVector3Array([a0b, a1b, q0b, q1b, c + b * Vector3(-lb, 0.06, s3 * plat), c + b * Vector3(lb, 0.06, s3 * plat)]))
		for s4 in [-1.0, 1.0]:
			tri_deux(outil("beton"), c + b * Vector3(s4 * lb, 0.06, s3 * (plat + pente)), c + b * Vector3(s4 * lb, hb, s3 * plat), c + b * Vector3(s4 * lb, 0.06, s3 * plat), beton.darkened(0.15))
	Kit.boite(outil("beton"), c + Vector3(0, hb * 0.5, 0), Vector3(lb * 2.0, hb, plat * 2.0), b, beton)
	collision_boite(c + Vector3(0, hb * 0.5, 0), Vector3(lb * 2.0, hb, plat * 2.0), t)
	Kit.boite(outil("neon"), c + b * Vector3(0, hb + 0.01, 0), Vector3(lb * 2.0, 0.02, 0.06), b, Color(0.2, 1.0, 0.6))
	rampe_formes.append(["boite", hb, plat, pente, lb])
	# deux tremplins (sur les côtés) : 1 m de long… pour s'envoler
	for s5 in [-1.0, 1.0]:
		var pc: Vector3 = c + b * Vector3(s5 * 9.0, 0, 4.0 * s5)
		var hk: float = 0.55
		var lk: float = 1.8
		var wk: float = 1.4
		var k0: Vector3 = pc + b * Vector3(-wk, 0.06, -lk * s5)
		var k1: Vector3 = pc + b * Vector3(wk, 0.06, -lk * s5)
		var k2: Vector3 = pc + b * Vector3(wk, hk, lk * s5)
		var k3: Vector3 = pc + b * Vector3(-wk, hk, lk * s5)
		quad_dessus(outil("rouille"), k0, k1, k2, k3, Color(0.8, 0.5, 0.3))
		tri_deux(outil("rouille"), k3, k2, pc + b * Vector3(wk, 0.06, lk * s5), Color(0.6, 0.35, 0.2))
		tri_deux(outil("rouille"), k3, pc + b * Vector3(wk, 0.06, lk * s5), pc + b * Vector3(-wk, 0.06, lk * s5), Color(0.6, 0.35, 0.2))
		for s6 in [-1.0, 1.0]:
			tri_deux(outil("rouille"), pc + b * Vector3(s6 * wk, 0.06, -lk * s5), pc + b * Vector3(s6 * wk, hk, lk * s5), pc + b * Vector3(s6 * wk, 0.06, lk * s5), Color(0.55, 0.32, 0.18))
		collision_convexe(PackedVector3Array([k0, k1, k2, k3, pc + b * Vector3(wk, 0.06, lk * s5), pc + b * Vector3(-wk, 0.06, lk * s5)]))
		rampe_formes.append(["tremplin", pc, s5, hk, lk, wk])
	# la barre (on glisse… dans un prochain épisode) : un tube sur deux pieds
	var ba: Vector3 = c + b * Vector3(-9.0, 0, -6.0)
	var bb: Vector3 = c + b * Vector3(-9.0, 0, 2.0)
	for p in [ba, bb]:
		tube("lisse", p, p + Vector3(0, 0.45, 0), 0.05, 0.05, Color(0.3, 0.3, 0.34), 6)
	tube("lisse", ba + Vector3(0, 0.45, 0), bb + Vector3(0, 0.45, 0), 0.04, 0.04, Color(0.85, 0.85, 0.9), 8)
	# des projecteurs sur des mâts, l'enseigne « LA RAMPE », des graffitis (les affiches de la course)
	for k in range(4):
		var pm: Vector3 = c + b * Vector3((1 if k % 2 == 0 else -1) * (lx + 1.2), 0, (1 if k < 2 else -1) * (lz - 2.0))
		tube("lisse", pm, pm + Vector3(0, 7.0, 0), 0.12, 0.08, Color(0.25, 0.25, 0.28), 6)
		Kit.boite(outil("neon"), pm + Vector3(0, 7.1, 0), Vector3(0.8, 0.3, 0.5), b, Color(1.0, 0.95, 0.85))
		collision_cylindre(pm, 0.15, 7.0)
		lampe(pm + Vector3(0, 6.8, 0) - (pm - c).normalized() * 0.8, Color(1.0, 0.92, 0.8), 22.0, 1.4)
	var ep: Vector3 = c + b * Vector3(lx + 1.2, 0, 0)
	tube("lisse", ep + b * Vector3(0, 0, -3.5), ep + b * Vector3(0, 4.6, -3.5), 0.1, 0.1, Color(0.2, 0.2, 0.24), 6)
	tube("lisse", ep + b * Vector3(0, 0, 3.5), ep + b * Vector3(0, 4.6, 3.5), 0.1, 0.1, Color(0.2, 0.2, 0.24), 6)
	_enseigne(ep + Vector3(0, 4.7, 0), -(b * Vector3(1, 0, 0)), 7.0, "rampe")
	noter_obstacle(c, 22.0)
	# les spectateurs (au bord) et le chemin jusqu'à la Rampe
	# (la rue la plus proche, cherchée avant de poser le point de la Rampe : sinon c'est lui le plus proche)
	var rue_r: String = proche_rue(c + b * Vector3(lx + 6.0, 0, 0))
	var nd: String = _pt("rampe", c + b * Vector3(lx + 2.5, 0, 0))
	_link(nd, rue_r)
	for k2 in range(4):
		_spot("rampe_%d" % (k2 + 1), c + b * Vector3(lx + 1.6, 0, -7.5 + k2 * 5.0), -(b * Vector3(1, 0, 0)), "debout", nd)
	objets["rampe_depart"] = c + b * Vector3(0, 0, -6.0)
	objets["rampe_axe"] = axe


## La hauteur de la Rampe sous « p » (monde) ; -INF hors de la Rampe (engins_lunegarde s'en sert pour que les
## roues suivent les courbes sans rayon).
## Un quad tourné vers le haut (quel que soit l'ordre de ses coins).
func quad_dessus(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	if (b - a).cross(d - a).y < 0.0:
		Kit.quad(st, b, a, d, c, col)
	else:
		Kit.quad(st, a, b, c, d, col)


## Un triangle vu des deux côtés.
func tri_deux(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	Kit.tri(st, a, b, c, col)
	Kit.tri(st, a, c, b, col)


func hauteur_rampe(p: Vector3) -> float:
	if not objets.has("rampe"):
		return -INF
	var c: Vector3 = objets["rampe"]
	var axe: Vector3 = objets["rampe_axe"]
	var x: Vector3 = Vector3(axe.z, 0, -axe.x)
	var q: Vector3 = p - c
	var lx_: float = q.dot(Basis(Vector3.UP, atan2(axe.x, axe.z)) * Vector3(1, 0, 0))
	var lz_: float = q.dot(axe)
	if absf(lx_) > 15.0 or absf(lz_) > 19.0:
		return -INF
	return centre.y + 0.06


# =================================================================== la Lisière (hors les murs), la balustrade

func _lisiere() -> void:
	# le sentier (de la terre battue), des sapins sombres, des rochers, des bancs face au vide
	Kit.anneau(outil("paves"), W(0, 0, 0.03), SENTIER - 1.3, SENTIER + 1.3, Color(0.52, 0.46, 0.4), 80)
	for k in range(90):
		var a: float = _rng.randf() * TAU
		var r: float = _rng.randf_range(REMPART + 4.0, bord(a) - 3.5)
		if absf(r - SENTIER) < 2.6:
			continue
		var p: Vector3 = A(a, r)
		if _dans_une_rue(p, 5.0) or Vector2(p.x - W(GARE.x, GARE.y).x, p.z - W(GARE.x, GARE.y).z).length() < 9.0:
			continue
		var tl: float = _rng.randf_range(0.8, 1.5)
		_sapins.append([p, tl])
		collision_cylindre(p, 0.35 * tl, 3.0)
	for k2 in range(6):
		var a2: float = TAU * k2 / 6.0 + 0.4
		if absf(angle_difference(a2, PI * 0.5)) < 0.3:
			continue
		var p2: Vector3 = A(a2, bord(a2) - 4.5)
		_banc(p2, dir(a2))
		_spot("lisiere_banc_%d" % (k2 + 1), p2 - dir(a2) * 0.25, dir(a2), "assis", _plus_proche("sentier_", p2))
	for k3 in range(10):
		var a3: float = TAU * k3 / 10.0 + 0.15
		lanternes.append(A(a3, SENTIER + 1.8))


## La balustrade au bord du vide : des poteaux de fer, deux lisses, un fil de néon ; ouverte devant la gare.
func _balustrade() -> void:
	var n: int = 160
	var prec: Vector3 = Vector3.INF
	var ouv_a: float = atan2(GARE.y, GARE.x)
	for i in range(n + 1):
		var a: float = TAU * float(i % n) / n
		var p: Vector3 = A(a, bord(a) - 1.2)
		var ouvert: bool = absf(angle_difference(a, ouv_a)) < 0.022
		if ouvert:
			prec = Vector3.INF
			continue
		tube("lisse", p, p + Vector3(0, 1.1, 0), 0.05, 0.05, Color(0.22, 0.22, 0.26), 5)
		if prec != Vector3.INF:
			tube("lisse", prec + Vector3(0, 1.1, 0), p + Vector3(0, 1.1, 0), 0.04, 0.04, Color(0.3, 0.3, 0.34), 5)
			tube("lisse", prec + Vector3(0, 0.5, 0), p + Vector3(0, 0.5, 0), 0.03, 0.03, Color(0.3, 0.3, 0.34), 4)
			Kit.tube(outil("neon"), prec + Vector3(0, 1.17, 0), p + Vector3(0, 1.17, 0), 0.02, 0.02, Color(0.3, 0.85, 1.0), 4, false)
			var m: Vector3 = (prec + p) * 0.5
			var d: Vector3 = p - prec
			collision_boite(m + Vector3(0, 1.1, 0), Vector3(0.3, 2.2, d.length() + 0.25), atan2(d.x, d.z))
		prec = p


# =================================================================== l'Ascenseur à chaînes

## La gare d'en haut (un quai de métal au bord sud, une guérite, l'enseigne), le pylône (quatre jambes d'acier
## et leurs croisillons, de la terre jusqu'au quai), les deux chaînes, les feux qui clignotent du bas en haut,
## et la gare d'en bas, au sol d'Ysmara. La cabine elle-même est un nœud qui monte et descend (lunegarde.gd).
func _ascenseur() -> void:
	var g: Vector3 = W(GARE.x, GARE.y)
	var py: Vector3 = W(PYLONE.x, PYLONE.y)
	var sol_y: float = float(sol.hauteur(py.x, py.z)) if sol != null else centre.y - ALT
	bas_pylone = Vector3(py.x, sol_y, py.z)
	haut_pylone = Vector3(py.x, centre.y, py.z)
	objets["gare"] = g
	objets["quai_haut"] = Vector3(py.x, centre.y, py.z - 3.2)
	objets["quai_bas"] = Vector3(py.x, sol_y, py.z + 4.5)
	# le quai d'en haut : une passerelle du bord de l'île au pylône
	var d: Vector3 = (py - g).normalized()
	var t: float = atan2(d.x, d.z)
	var lq: float = g.distance_to(py) + 4.6
	Kit.boite(outil("metal"), (g + py) * 0.5 + d * 0.5 + Vector3(0, -0.15, 0), Vector3(5.0, 0.3, lq), Basis(Vector3.UP, t), Color(0.55, 0.55, 0.6))
	collision_boite((g + py) * 0.5 + d * 0.5 + Vector3(0, -0.15, 0), Vector3(5.0, 0.3, lq), t)
	for s in [-1.0, 1.0]:
		var x: Vector3 = Vector3(-d.z, 0, d.x) * s * 2.4
		tube("lisse", g + x + Vector3(0, 1.1, 0), py + x - d * 2.0 + Vector3(0, 1.1, 0), 0.05, 0.05, Color(0.3, 0.3, 0.34), 5)
		Kit.tube(outil("neon"), g + x + Vector3(0, 1.17, 0), py + x - d * 2.0 + Vector3(0, 1.17, 0), 0.02, 0.02, Color(0.2, 1.0, 0.85), 4, false)
		collision_boite((g + py) * 0.5 + x + Vector3(0, 1.0, 0) - d * 1.0, Vector3(0.2, 2.0, lq - 3.0), t)
		for k in range(6):
			var pp: Vector3 = g.lerp(py - d * 2.0, float(k) / 5.0) + x
			tube("lisse", pp, pp + Vector3(0, 1.1, 0), 0.04, 0.04, Color(0.3, 0.3, 0.34), 5)
	# la guérite (côté île) et l'enseigne
	var gu: Vector3 = g + Vector3(-4.6, 0, -1.0)
	boite("pierre", gu + Vector3(0, 1.4, 0), Vector3(2.4, 2.8, 2.4), Color(0.55, 0.53, 0.56))
	Kit.pyramide(outil("ardoise"), Transform3D(Basis(), gu + Vector3(0, 2.8, 0)), 2.4, 2.4, 1.6, 0.2, Color(0.4, 0.44, 0.56))
	Kit.boite(outil("vitre"), gu + Vector3(0, 1.6, 1.22), Vector3(1.4, 0.9, 0.04), Basis(), Color(0.4, 0.9, 1.0))
	collision_boite(gu + Vector3(0, 1.4, 0), Vector3(2.4, 2.8, 2.4), 0.0)
	noter_obstacle(gu, 2.0)
	objets["guerite"] = gu
	_spot("ascenseur", gu + Vector3(1.6, 0, 1.4), Vector3(1, 0, 0.3), "debout", "gare")
	# le pylône : quatre jambes, des croisillons tous les 10 m, une tête au-dessus du quai
	var l: float = 2.2
	var haut: float = centre.y + 9.0
	var coins: Array = [Vector3(-l, 0, -l), Vector3(l, 0, -l), Vector3(l, 0, l), Vector3(-l, 0, l)]
	for c in coins:
		tube("rouille|loin", Vector3(py.x, sol_y, py.z) + c * 1.6, Vector3(py.x, haut, py.z) + c, 0.25, 0.2, Color(0.45, 0.32, 0.26), 6)
	var y: float = sol_y + 6.0
	var etage: int = 0
	while y < haut - 4.0:
		var f: float = clampf((y - sol_y) / (haut - sol_y), 0.0, 1.0)
		var k: float = lerpf(1.6, 1.0, f)
		for i in range(4):
			var a0: Vector3 = Vector3(py.x, y, py.z) + (coins[i] as Vector3) * k
			var a1: Vector3 = Vector3(py.x, y, py.z) + (coins[(i + 1) % 4] as Vector3) * k
			var b1: Vector3 = Vector3(py.x, y + 10.0, py.z) + (coins[(i + 1) % 4] as Vector3) * lerpf(1.6, 1.0, clampf((y + 10.0 - sol_y) / (haut - sol_y), 0.0, 1.0))
			tube("rouille|loin", a0, a1, 0.1, 0.1, Color(0.42, 0.3, 0.24), 4)
			tube("rouille|loin", a0, b1, 0.08, 0.08, Color(0.42, 0.3, 0.24), 4)
		if etage % 3 == 0:
			Kit.boule(outil("neon|loin"), Vector3(py.x, y, py.z) + (coins[etage % 4] as Vector3) * k * 1.05, Vector3.ONE * 0.28, Color(1.0, 0.2, 0.2), 6)
		y += 10.0
		etage += 1
	boite("metal|loin", Vector3(py.x, haut, py.z), Vector3(l * 2.6, 1.6, l * 2.6), Color(0.4, 0.4, 0.44))
	for s2 in [-1.0, 1.0]:
		var roue: Vector3 = Vector3(py.x + s2 * 1.1, haut + 1.4, py.z + 3.0)
		Kit.tube(outil("metal|loin"), roue - Vector3(0.15, 0, 0), roue + Vector3(0.15, 0, 0), 1.0, 1.0, Color(0.3, 0.3, 0.34), 14)
		# les chaînes (de gros maillons, de haut en bas)
		Kit.tube(outil("lisse|loin"), Vector3(py.x + s2 * 0.9, sol_y + 1.0, py.z + 3.0), Vector3(py.x + s2 * 0.9, haut + 1.4, py.z + 3.0), 0.07, 0.07, Color(0.5, 0.5, 0.55), 4, false)
	Kit.boule(outil("neon|loin"), Vector3(py.x, haut + 3.0, py.z), Vector3.ONE * 0.5, Color(0.2, 1.0, 0.85), 8)
	_enseigne(g + d * 2.0 + Vector3(0, 3.4, 0) + Vector3(-d.z, 0, d.x) * 0.0, -d, 4.0, "ascenseur")
	for s3 in [-1.0, 1.0]:
		tube("lisse", g + d * 2.0 + Vector3(-d.z, 0, d.x) * s3 * 2.2, g + d * 2.0 + Vector3(-d.z, 0, d.x) * s3 * 2.2 + Vector3(0, 3.5, 0), 0.07, 0.07, Color(0.25, 0.25, 0.28), 5)
	# (le pylône arrête qui monte ou descend à côté ; il s'arrête sous le quai d'en haut)
	collision_cylindre(Vector3(py.x, sol_y + 1.0, py.z), 2.6, centre.y - 1.4 - sol_y)
	# la gare d'en bas : une dalle, une arche de fer, une borne, une enseigne
	var bas: Vector3 = Vector3(py.x, sol_y, py.z + 4.0)
	Kit.boite(outil("metal|loin"), bas + Vector3(0, 0.15, -2.0), Vector3(9.0, 0.3, 12.0), Basis(), Color(0.5, 0.5, 0.55))
	collision_boite(bas + Vector3(0, 0.15, -2.0), Vector3(9.0, 0.3, 12.0), 0.0)
	for s4 in [-1.0, 1.0]:
		tube("rouille|loin", bas + Vector3(s4 * 3.5, 0, 2.0), bas + Vector3(s4 * 3.5, 5.0, 2.0), 0.18, 0.15, Color(0.42, 0.3, 0.24), 6)
	tube("rouille|loin", bas + Vector3(-3.5, 5.0, 2.0), bas + Vector3(3.5, 5.0, 2.0), 0.15, 0.15, Color(0.42, 0.3, 0.24), 6)
	_enseigne(bas + Vector3(0, 5.8, 2.0), Vector3(0, 0, 1), 5.0, "ascenseur")
	_enseigne(bas + Vector3(0, 6.6, 2.0), Vector3(0, 0, 1), 5.0, "lunegarde")
	lampe(bas + Vector3(0, 4.0, 3.0), Color(0.3, 1.0, 0.9), 18.0, 1.2)
	lampe(g + d * 2.0 + Vector3(0, 3.0, 0), Color(0.3, 1.0, 0.9), 16.0, 1.0)


# =================================================================== les câbles, les lanternes, les sapins

## Des câbles tendus d'un toit à l'autre, par-dessus les rues (des fils et, sur certains, des lampions).
func _cables() -> void:
	var r2 := RandomNumberGenerator.new()
	r2.seed = 77
	var hauts: Array = []
	for l in lots:
		if l.has("haut_cable"):
			hauts.append(l["haut_cable"])
	for i in range(hauts.size()):
		var a: Vector3 = hauts[i]
		var meilleurs: Array = []
		for j in range(hauts.size()):
			if j == i:
				continue
			var d: float = Vector2(a.x - (hauts[j] as Vector3).x, a.z - (hauts[j] as Vector3).z).length()
			if d > 12.0 and d < 26.0:
				meilleurs.append([d, j])
		meilleurs.sort_custom(func(x, y): return float(x[0]) < float(y[0]))
		for m in meilleurs.slice(0, 1):
			var j2: int = m[1]
			if j2 < i:
				continue
			var b: Vector3 = hauts[j2]
			Kit.cable(outil("sombre"), a, b, 0.9, 0.025, Color(0.08, 0.08, 0.1), 10)
			if r2.randf() < 0.6:
				# des lampions (de petites boules de néon) le long du câble
				for k in range(1, 6):
					var t: float = float(k) / 6.0
					var p: Vector3 = a.lerp(b, t) - Vector3(0, 0.9 * 4.0 * t * (1.0 - t) + 0.2, 0)
					Kit.boule(outil("neon"), p, Vector3.ONE * 0.13, [Color(1.0, 0.3, 0.6), Color(0.3, 0.9, 1.0), Color(1.0, 0.8, 0.2)][(k + i) % 3], 6)


## Les lanternes des rues : un pied de fer forgé, une cage, un tube de néon dedans. Une lampe vraie sur trois.
func _lanternes() -> void:
	# le long des rues droites, d'un côté puis de l'autre, tous les 14 m
	for r in RUES:
		var a: float = r[1]
		var d: Vector3 = dir(a)
		var x: Vector3 = Vector3(-d.z, 0, d.x)
		var rr: float = PLACE + 6.0
		var s: float = 1.0
		while rr < float(r[2]) - 2.0:
			if absf(rr - CERCLE) > 5.0 and absf(rr - RONDE) > 4.0 and absf(rr - REMPART) > 4.0:
				lanternes.append(A(a, rr) + x * s * 3.6)
			rr += 14.0
			s = -s
	# autour du Cercle
	for k in range(12):
		var ak: float = TAU * k / 12.0 + PI / 12.0
		lanternes.append(A(ak, CERCLE + 3.6))
	var i: int = 0
	for p in lanternes:
		var q: Vector3 = p
		tube("sombre", q, q + Vector3(0, 3.4, 0), 0.07, 0.05, Color(0.1, 0.1, 0.12), 6)
		tube("sombre", q + Vector3(0, 3.4, 0), q + Vector3(0, 3.4, 0) + Vector3(0.45, 0.1, 0), 0.03, 0.03, Color(0.1, 0.1, 0.12), 4)
		var cage: Vector3 = q + Vector3(0.45, 2.95, 0)
		Kit.boite(outil("sombre"), cage + Vector3(0, 0.38, 0), Vector3(0.36, 0.06, 0.36), Basis(), Color(0.1, 0.1, 0.12))
		Kit.cone(outil("sombre"), cage + Vector3(0, 0.41, 0), 0.24, 0.22, Color(0.1, 0.1, 0.12), 4)
		Kit.boite(outil("neon"), cage, Vector3(0.12, 0.62, 0.12), Basis(), [Color(1.0, 0.55, 0.2), Color(0.3, 0.8, 1.0), Color(0.75, 0.4, 1.0)][i % 3])
		collision_cylindre(q, 0.12, 3.4)
		noter_obstacle(q, 0.6)
		if i % 3 == 0:
			lampe(cage, [Color(1.0, 0.65, 0.35), Color(0.45, 0.8, 1.0), Color(0.75, 0.5, 1.0)][i % 3], 11.0, 1.0)
		i += 1


func _sapins_mm() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	Kit.tube(st, Vector3.ZERO, Vector3(0, 1.4, 0), 0.22, 0.16, Color(0.3, 0.22, 0.16), 6)
	for k in range(4):
		var y0: float = 0.9 + k * 1.15
		Kit.cone(st, Vector3(0, y0, 0), 1.9 - k * 0.38, 2.0, Color(0.16, 0.26, 0.24).lightened(k * 0.04), 9)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = st.commit()
	mm.instance_count = _sapins.size()
	for i in range(_sapins.size()):
		var s: Array = _sapins[i]
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * float(s[1])), s[0]))
	var mi := MultiMeshInstance3D.new()
	mi.name = "Lunegarde_sapins"
	mi.multimesh = mm
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.9
	mi.material_override = m
	mi.visibility_range_end = 1200.0
	add_child(mi)


# =================================================================== chaque image ; ce que les autres demandent

func tick(delta: float, heure: float) -> void:
	_t += delta
	if lune != null:
		lune.rotation.y = _t * 0.12
		lune.rotation.z = sin(_t * 0.07) * 0.12
	for a in aiguilles:
		var piv: Node3D = a[0]
		var tours: float = fmod(heure, 12.0) / 12.0 if int(a[1]) == 12 else fmod(heure, 1.0)
		piv.rotation.z = 0.0
		var b: Basis = piv.global_transform.basis
		var z: Vector3 = b.z.normalized()
		piv.global_transform = Transform3D(Basis(z, -tours * TAU) * Basis(b.x.normalized(), Vector3.UP, z).orthonormalized(), piv.global_position)


func regler_nuit(n: float) -> void:
	for k in ["neon", "vitre", "holo"]:
		var m: Variant = _mats.get(k)
		if m is ShaderMaterial:
			(m as ShaderMaterial).set_shader_parameter("nuit", n)
	for k2 in ["enseignes", "ecran"]:
		var m2: Variant = _mats.get(k2)
		if m2 is ShaderMaterial:
			(m2 as ShaderMaterial).set_shader_parameter("force", lerpf(1.0, 3.2, n))
	var f: float = clampf((n - 0.25) / 0.5, 0.0, 1.0)
	for l in _lampes:
		(l as OmniLight3D).visible = f > 0.01
		(l as OmniLight3D).light_energy = 2.0 * f * float((l as OmniLight3D).get_meta("force", 1.0))


## Ce point est-il sur l'île (au-dessus de son sol, pas en dessous) ?
func contains(p: Vector3) -> bool:
	var q := Vector2(p.x - centre.x, p.z - centre.z)
	if q.length() < bord(atan2(q.y, q.x)) + 4.0 and p.y > centre.y - 8.0 and p.y < centre.y + 70.0:
		return true
	# le quai de l'ascenseur
	var g := Vector2(centre.x + PYLONE.x, centre.z + PYLONE.y)
	return Vector2(p.x, p.z).distance_to(g) < 9.0 and p.y > centre.y - 8.0 and p.y < centre.y + 20.0


## Un endroit sûr où reposer quelqu'un qui est tombé (au sol, dans les murs ou sur la Lisière, loin du bord).
func sur_sol(p: Vector3) -> bool:
	var q := Vector2(p.x - centre.x, p.z - centre.z)
	return absf(p.y - centre.y) < 1.6 and q.length() < bord(atan2(q.y, q.x)) - 5.0


func zone_at(p: Vector3) -> String:
	var q := Vector2(p.x - centre.x, p.z - centre.z)
	var r: float = q.length()
	if r < PLACE + 1.0:
		return "lg_place"
	if objets.has("marche") and Vector2(p.x - (objets["marche"] as Vector3).x, p.z - (objets["marche"] as Vector3).z).length() < 14.0:
		return "lg_marche"
	if objets.has("rampe") and Vector2(p.x - (objets["rampe"] as Vector3).x, p.z - (objets["rampe"] as Vector3).z).length() < 21.0:
		return "lg_rampe"
	if Vector2(p.x - (centre.x + DONJON.x), p.z - (centre.z + DONJON.y)).length() < 18.0:
		return "lg_donjon"
	if r > REMPART + 2.0:
		return "lg_lisiere"
	return "lg_ville"
