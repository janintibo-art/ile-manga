extends "res://scripts/ext_chateau/interieurs_ombrelac.gd"
## Extension « Le Château d'Ombrelac » (v19) : les passages secrets des Fondateurs.
## Chacun des quatre fondateurs de l'Académie a laissé un passage et une pièce cachée :
##  - Ermengarde la Scribe : au bout nord de la Bibliothèque, un registre rouge dépasse du rayonnage ; on
##    le tire, un pan du rayonnage pivote sur sa charnière : derrière, le pignon s'ouvre sur le Scriptorium
##    d'Ermengarde, dans la tour d'angle (son pupitre, ses registres, son registre secret) ;
##  - Gaucelin Fer-de-Lance : au bout ouest du Dortoir de l'Aube, une panoplie (l'écu, deux épées) ; on tire
##    l'épée, le panneau de pierre recule et glisse dans le mur : un couloir traverse le mur jusqu'à la Salle
##    d'Armes de Gaucelin, dans la tour d'angle (les armures, le râtelier, la partie d'échecs jamais finie) ;
##  - Aubin le Polisseur : dans la Salle des Reliques, sous la vitrine de l'astrolabe de poche, une molette ;
##    on la tourne : la rambarde du dernier palier de l'escalier à vis s'enfonce, les marches d'une troisième
##    volée sortent une à une de la muraille, la trappe du haut s'ouvre : l'Atelier d'Aubin, sous le toit de
##    la Grosse Tour (l'établi, la meule, les lentilles pendues, sa première lunette) ;
##  - Mélisende d'Ombre : sur la dernière des cent vingt marches flottantes, une étoile gravée ; on y pose la
##    main : cinquante-deux marches de plus apparaissent dans le vide, le plafond étoilé s'ouvre : la Chambre
##    de l'Étoile, au-dessus du Cabinet des Sortilèges (l'Étoile qui flotte, le journal de Mélisende).
## Dans chaque pièce, le sceau du fondateur. Avec les quatre sceaux, au pied de la Couronne des Fondateurs
## (Salle des Reliques) : la Couronne s'arrête… et les fondateurs parlent.
## Les indices : au dos des portraits des quatre fondateurs (le Bureau du Recteur), sous la vitrine de
## l'astrolabe de poche, chez Dame Reliure (★), dans le registre secret d'Ermengarde.
## Repère : celui du château (ce nœud est un enfant du château). L'état : ombrelac.state["secrets"].

const T = preload("res://scripts/ext_chateau/textes_ombrelac.gd")

# =================================================================== les mesures (repère château)

## Ermengarde : la tour d'angle de la Bibliothèque (pleine jusqu'en v18), le passage dans le pignon nord
const BIB_TOUR := Vector3(52.0, 0.0, -32.5)
const BIB_TOUR_R := 4.4
const BIB_TOUR_T := 0.9
const BIB_PIGNON_Z := -30.0          # la face du dehors du pignon nord de la Bibliothèque
const BIB_PORTE := Vector3(51.0, 0.0, -30.0)
const BIB_PORTE_L := 1.2
const BIB_PORTE_H := 2.6
const RAYON_L := 1.5                 # le pan de rayonnage qui pivote
const SCRIPT_H := 4.4                # le plafond du Scriptorium
## Gaucelin : la tour d'angle ouest de l'Aile des Dortoirs, le couloir dans le bout ouest de l'aile
const ARMES_TOUR := Vector3(-17.5, 0.0, -46.0)
const ARMES_TOUR_R := 5.6
const ARMES_TOUR_T := 1.1
const ARMES_PIGNON_X := -16.0        # la face du dehors du pignon ouest de l'aile
const ARMES_SOL := 6.25              # le plancher des dortoirs
const ARMES_H := 4.6
const ARMES_COULOIR := Vector3(-13.4, 6.25, -46.0)
const ARMES_COULOIR_L := 1.2
const ARMES_COULOIR_H := 2.5
const DORTOIR_MUR_X := -10.8         # le mur ouest du Dortoir de l'Aube (le panneau secret)
## Aubin : la Grosse Tour (centre, rayon du dedans), la cage de sa vis, l'Atelier sous le toit
const GROSSE := Vector3(62.0, 0.0, -40.0)
const GROSSE_RI := 6.9
const VIS_C := Vector3(2.15, 0.0, -3.7239)   # le centre de la cage (repère de la tour) : 4,3 m à 300°
const VIS_PHI := 120.0               # l'angle des portes de la cage (degrés)
const VIS_RVI := 2.28                # le dedans de la cage
const VIS_NOYAU := 0.3
const VIS_E2 := 24.0                 # le dernier palier (la Salle des Reliques)
const VIS_TROU := 2.45               # l'ouverture des combles, au-dessus de la cage
const AUBIN_N := 68                  # les marches de la troisième volée
const ATELIER_Y := 35.86             # le plancher de l'Atelier
const ATELIER_H := 42.3              # son plafond
## Mélisende : la Tour des Sortilèges, ses marches flottantes (le pas, la montée), la Chambre de l'Étoile
const SORT := Vector3(-52.0, 0.0, 34.0)
const SORT_RI := 5.3
const SORT_R_ESC := 3.9
const SORT_PAS := 9.0                # degrés par marche
const SORT_MONTEE := 0.2
const SORT_DEPART := 30.0
const SORT_N0 := 120                 # les marches de la v8
const ETOILE_N := 52                 # les marches cachées
const ETOILE_Y := 34.4               # le plancher de la Chambre de l'Étoile
const ETOILE_H := 40.4               # son plafond
const ETOILE_TROU := [35.0, 141.0, 3.72]   # l'ouverture : de 35° à 141°, au-delà de 3,72 m du centre

const IDS := ["ermengarde", "gaucelin", "aubin", "melisende"]
const NOMS := {"ermengarde": "Ermengarde la Scribe", "gaucelin": "Gaucelin Fer-de-Lance", "aubin": "Aubin le Polisseur",
	"melisende": "Mélisende d'Ombre"}
const PIECES := {"ermengarde": "le Scriptorium d'Ermengarde", "gaucelin": "la Salle d'Armes de Gaucelin",
	"aubin": "l'Atelier d'Aubin", "melisende": "la Chambre de l'Étoile"}
const SCEAUX := {"ermengarde": "le sceau d'Ermengarde (une plume d'argent)", "gaucelin": "le sceau de Gaucelin (une pointe de lance de fer)",
	"aubin": "le sceau d'Aubin (une lentille de cristal)", "melisende": "le sceau de Mélisende (une étoile d'or)"}
## Les portraits des fondateurs (Bureau du Recteur, leurs numéros) : ce qui est écrit au dos du cadre
const INDICES := {0: ["melisende", "Au dos du cadre, d'une écriture fine : « Cent vingt marches pour apprendre ; la cent vingt et unième pour comprendre. »"],
	1: ["ermengarde", "Au dos du cadre, à l'encre de brume : « Mon registre préféré ne tient jamais droit dans son rayon, au bout nord de la Bibliothèque. »"],
	2: ["gaucelin", "Au dos du cadre, gravé à la pointe d'une épée : « Mes épées gardent mes secrets mieux que mes serrures. Cherchez-les chez les plus matinaux. »"],
	3: ["aubin", "Au dos du cadre, en lettres minuscules : « Le petit tourne comme le grand. Le petit sait où mène l'escalier. »"]}
const REGISTRE := ["LE REGISTRE SECRET D'ERMENGARDE. « Nous avons bâti cette école à quatre, et chacun y a caché une pièce : un endroit pour penser seul. Voici où sont les trois autres, pour qui saura lire. »",
	"« Gaucelin a mis sa salle d'armes derrière ses épées, au bout du dortoir des plus matinaux. Il dit que c'est pour s'entraîner. C'est pour finir notre partie d'échecs, qu'il perd depuis onze ans. »",
	"« Aubin polit ses lentilles tout en haut de la Grosse Tour. Son escalier dort dans le mur ; son petit astrolabe le réveille. »",
	"« Mélisende a mis sa chambre au-dessus des étoiles du Cabinet. On y monte par une marche qui n'existe pas encore. »",
	"« Qui aura trouvé nos quatre sceaux les posera au pied de la Couronne. Elle s'arrêtera. Ne t'inquiète pas. »"]
const JOURNAL := ["Le journal de Mélisende, ouvert à la dernière page : « Les élèves croient que la Couronne fait tourner l'Académie. C'est l'inverse : c'est l'Académie qui la fait tourner, chaque fois que quelqu'un y apprend quelque chose. »",
	"Le journal de Mélisende : « Aujourd'hui, une élève m'a demandé pourquoi l'escalier de la tour flottait. Je lui ai répondu : pour qu'on regarde où l'on met les pieds. C'est la meilleure leçon de sortilèges que je connaisse. »",
	"Le journal de Mélisende : « Gaucelin a encore perdu aux échecs. Ermengarde l'a noté dans son registre. Aubin n'a rien vu : il regardait Saturnelle. Je les aime, tous les trois. »"]
const PARTIE := "La partie d'échecs de Gaucelin contre Ermengarde, jamais finie. Les blancs (Gaucelin) n'ont plus que leur roi, un cavalier et une tour ; les noirs n'ont presque rien perdu. Sur un papier jauni, de la main de Gaucelin : « Je réfléchis. » Le papier a deux cents ans."
const LUNETTE_AUBIN := "La première lunette d'Aubin, sur son trépied, tournée vers la fenêtre. Dedans, la Couronne Boréale, toute petite. Une étiquette : « Lentille n° 1. Polie onze hivers. Encore une rayure. »"
## (v20) au pied de la Couronne, les quatre socles (fondateurs_ombrelac.gd) : l'énigme de l'ordre
const COURONNE_ENIGME := "Au pied de la colonne de lumière, quatre socles de pierre : une plume, une lance, une lentille, une étoile. Sur l'anneau de la Couronne, une ligne gravée : « Posez nos sceaux dans l'ordre où nous sommes venus. »"
const COURONNE_FIN := "La Couronne des Fondateurs ralentit… et s'arrête. Quatre voix parlent ensemble, très doucement : « Ce qui se passe quand elle s'arrête ? Rien du tout. Nous voulions seulement que personne n'y touche sans nous connaître. Maintenant, tu nous connais. » La Couronne repart. Dans la vitrine de Mélisende, quelque chose brille pour toi."

## Les récompenses : chaque sceau, puis les quatre réunis
const RECOMPENSE := [["piece_or", 12], ["elixir_etoile", 2], ["eclat_lune", 1]]

var main: Node
var ombrelac: Node
var chateau: Node3D
var om_objets: Node
var fondateurs: Node                  # (v20) la quête et les énigmes (fondateurs_ombrelac.gd)
var quetes: Node
var biblio: Node
var grosse: Node
var sortileges: Node
## Les portes : le pan de rayonnage (Ermengarde), le panneau de pierre (Gaucelin), la rambarde et la trappe
## (Aubin), le couvercle du plafond étoilé (Mélisende)
var rayon: Node3D
var rayon_xf0: Transform3D
var registre_rouge: Node3D
var panneau: Node3D
var panneau_p0: Vector3
var epee: Node3D
var rambarde: Node3D
var rambarde_p0: Vector3
var trappe: Array = []                 # les deux vantaux de la trappe de l'Atelier
var couvercle: Node3D                  # le morceau de plafond étoilé qui cache l'ouverture
## Les marches qui sortent du mur (Aubin) et celles qui apparaissent (Mélisende) : [Node3D, …], et leurs collisions
var marches_aubin: Array = []
var col_aubin: Array = []
var marches_etoile: Array = []
var col_etoile: Array = []
var etoile_gravee: Node3D
var etoile: Node3D                     # l'Étoile de Mélisende, qui flotte et tourne
var bougies_etoile: Array = []         # [Node3D, angle, hauteur]
var meule: Node3D                      # la meule d'Aubin, qui tourne
var lentilles: Array = []              # [Node3D, phase]
var sceaux_n: Dictionary = {}          # id -> Node3D (le sceau posé dans sa pièce)
var lum_aubin: OmniLight3D
var _anim: Dictionary = {}             # id -> {t, duree} : une ouverture en cours
var _tt: float = 0.0
var _rng := RandomNumberGenerator.new()


# =================================================================== construire

func build(the_main: Node, the_ombrelac: Node, the_chateau: Node3D, the_objets: Node, the_quetes: Node) -> void:
	main = the_main
	ombrelac = the_ombrelac
	chateau = the_chateau
	om_objets = the_objets
	quetes = the_quetes
	name = "Ombrelac_secrets"
	_rng.seed = 1919
	biblio = chateau.get_node_or_null("Ombrelac_bibliotheque")
	grosse = chateau.get_node_or_null("Ombrelac_grosse_tour_dedans")
	sortileges = chateau.get_node_or_null("Ombrelac_sortileges_dedans")
	var k := Kit.new()
	_scriptorium(k)
	_salle_armes(k)
	_atelier(k)
	_chambre_etoile(k)
	var mi: MeshInstance3D = k.commit("Ombrelac_secrets_pieces")
	mi.visibility_range_end = 160.0
	add_child(mi)
	if not k.shapes.is_empty():
		add_child(k.body("Ombrelac_secrets_pieces_col"))
	_porte_ermengarde()
	_porte_gaucelin()
	_vis_aubin()
	_marches_etoile()
	_sceaux()
	if quetes != null:
		quetes.set("secrets", self)
	if om_objets != null:
		om_objets.set("secrets", self)
	_objets()
	appliquer()


func _xf() -> Transform3D:
	return chateau.global_transform if chateau.is_inside_tree() else chateau.transform


func monde(p: Vector3) -> Vector3:
	return _xf() * p


static func _d(a_deg: float) -> Vector3:
	return Vector3(cos(deg_to_rad(a_deg)), 0, sin(deg_to_rad(a_deg)))


## (dx, dz) au-dessus de la cage de la vis d'Aubin (repère de la Grosse Tour) : le plafond y est ouvert
static func trou_aubin(dx: float, dz: float) -> bool:
	return Vector2(dx - VIS_C.x, dz - VIS_C.z).length() < VIS_TROU


## (dx, dz) au-dessus des marches cachées de Mélisende (repère de la Tour des Sortilèges)
static func trou_etoile(dx: float, dz: float) -> bool:
	var r: float = Vector2(dx, dz).length()
	if r < float(ETOILE_TROU[2]):
		return false
	var a: float = fposmod(rad_to_deg(atan2(dz, dx)), 360.0)
	return a > float(ETOILE_TROU[0]) and a < float(ETOILE_TROU[1])


## Un disque (c au centre, rayon r) en cellules (anneaux × secteurs), sauf là où trou(dx, dz) est vrai ; la
## face tournée vers « n ». Rend les triangles (pour une collision).
static func disque_troue(k: RefCounted, m: String, c: Vector3, r: float, trou: Callable, n: Vector3, xf: Transform3D = Transform3D.IDENTITY) -> PackedVector3Array:
	var faces := PackedVector3Array()
	var na: int = 14
	var ns: int = 72
	for i in range(na):
		var r0: float = r * i / na
		var r1: float = r * (i + 1) / na
		for j in range(ns):
			var a0: float = TAU * j / ns
			var a1: float = TAU * (j + 1) / ns
			var am: float = (a0 + a1) * 0.5
			var rm: float = (r0 + r1) * 0.5
			if trou.is_valid() and bool(trou.call(cos(am) * rm, sin(am) * rm)):
				continue
			var p00: Vector3 = c + Vector3(cos(a0) * r0, 0, sin(a0) * r0)
			var p01: Vector3 = c + Vector3(cos(a1) * r0, 0, sin(a1) * r0)
			var p10: Vector3 = c + Vector3(cos(a0) * r1, 0, sin(a0) * r1)
			var p11: Vector3 = c + Vector3(cos(a1) * r1, 0, sin(a1) * r1)
			k.quad(m, xf, p00, p10, p11, p01, n, Vector2(p00.x, p00.z) * 0.25, Vector2(p10.x, p10.z) * 0.25, Vector2(p11.x, p11.z) * 0.25, Vector2(p01.x, p01.z) * 0.25)
			for q in [xf * p00, xf * p10, xf * p11, xf * p00, xf * p11, xf * p01]:
				faces.append(q)
	return faces


## Une collision en triangles (un plancher troué)
func _plancher_col(k: RefCounted, faces: PackedVector3Array) -> void:
	var s := ConcavePolygonShape3D.new()
	s.backface_collision = true
	s.set_faces(faces)
	k.shapes.append([s, Transform3D.IDENTITY])


## Une pièce ronde dans une tour (c : le centre au plancher), coupée par un plan (là où (p - c)·dir > dmax :
## le mur du bâtiment voisin) : le plancher, le parement courbe du dedans, le plafond (et ses solives)
func _piece_ronde(k: RefCounted, c: Vector3, ri: float, dir: Vector3, dmax: float, h: float, sol: String, plafond: String) -> void:
	var poly := PackedVector2Array()
	var n: int = 64
	var dd := Vector2(dir.x, dir.z)
	var pts: Array = []
	for i in range(n):
		var a: float = TAU * i / n
		var v := Vector2(cos(a), sin(a)) * ri
		pts.append(v)
	# le contour : l'arc gardé, puis la corde le long du mur voisin
	var garde: Array = []
	for i in range(n):
		garde.append((pts[i] as Vector2).dot(dd) <= dmax)
	var i0: int = 0
	for i in range(n):
		if garde[i] and not garde[(i - 1 + n) % n]:
			i0 = i
	var t := Vector2(-dd.y, dd.x)
	var ex: float = sqrt(maxf(ri * ri - dmax * dmax, 0.0))
	poly.append(dd * dmax + t * (ex if (pts[i0] as Vector2).dot(t) > 0.0 else -ex))
	for j in range(n):
		var ii: int = (i0 + j) % n
		if not garde[ii]:
			break
		poly.append(pts[ii])
	poly.append(dd * dmax - t * (ex if (pts[i0] as Vector2).dot(t) > 0.0 else -ex))
	var tris: PackedInt32Array = Geometry2D.triangulate_polygon(poly)
	for q in range(0, tris.size(), 3):
		var a3: Vector2 = poly[tris[q]]
		var b3: Vector2 = poly[tris[q + 1]]
		var c3: Vector2 = poly[tris[q + 2]]
		var A := Vector3(a3.x, 0, a3.y) + c
		var B := Vector3(b3.x, 0, b3.y) + c
		var C := Vector3(c3.x, 0, c3.y) + c
		k.tri(sol, Transform3D.IDENTITY, A, B, C, Vector3.UP, Vector2(A.x, A.z) * 0.5, Vector2(B.x, B.z) * 0.5, Vector2(C.x, C.z) * 0.5)
		k.tri(plafond, Transform3D.IDENTITY, A + Vector3(0, h, 0), B + Vector3(0, h, 0), C + Vector3(0, h, 0), Vector3.DOWN, Vector2(A.x, A.z) * 0.5, Vector2(B.x, B.z) * 0.5, Vector2(C.x, C.z) * 0.5)
	# le parement (le long de l'arc), tourné vers le dedans
	for j2 in range(1, poly.size() - 2):
		var p0: Vector2 = poly[j2]
		var p1: Vector2 = poly[j2 + 1]
		var m: Vector2 = (p0 + p1) * 0.5
		k.quad("pierre_int", Transform3D.IDENTITY, Vector3(p0.x, 0, p0.y) + c, Vector3(p1.x, 0, p1.y) + c, Vector3(p1.x, h, p1.y) + c, Vector3(p0.x, h, p0.y) + c, -Vector3(m.x, 0, m.y),
			Vector2(j2 * 0.35, 0), Vector2((j2 + 1) * 0.35, 0), Vector2((j2 + 1) * 0.35, h * 0.5), Vector2(j2 * 0.35, h * 0.5))
	# (le premier et le dernier bout d'arc, jusqu'au mur voisin)
	for e in [[poly[0], poly[1]], [poly[poly.size() - 2], poly[poly.size() - 1]]]:
		var q0: Vector2 = e[0]
		var q1: Vector2 = e[1]
		var mm: Vector2 = (q0 + q1) * 0.5
		k.quad("pierre_int", Transform3D.IDENTITY, Vector3(q0.x, 0, q0.y) + c, Vector3(q1.x, 0, q1.y) + c, Vector3(q1.x, h, q1.y) + c, Vector3(q0.x, h, q0.y) + c, -Vector3(mm.x, 0, mm.y))
	# le plancher (la collision : un cylindre plat, sous le plancher), les solives du plafond
	var cs := CylinderShape3D.new()
	cs.radius = ri
	cs.height = 0.3
	k.shapes.append([cs, Transform3D(Basis.IDENTITY, c + Vector3(0, -0.15, 0))])
	for s in [-1.0, 0.0, 1.0]:
		var o: Vector3 = c + Vector3(t.x, 0, t.y) * s * ri * 0.45 + Vector3(0, h - 0.2, 0)
		var lg: float = sqrt(maxf(ri * ri - (s * ri * 0.45) * (s * ri * 0.45), 0.1))
		var a4: Vector3 = o - Vector3(dd.x, 0, dd.y) * lg
		var b4: Vector3 = o + Vector3(dd.x, 0, dd.y) * minf(lg, dmax)
		_poutre(k, "chene", a4, b4, 0.2, Vector3.UP)


## Une sonde de reflets (la lumière du dedans, et non le ciel)
func _sonde_piece(c: Vector3, taille: Vector3) -> void:
	var s := ReflectionProbe.new()
	s.position = c
	s.size = taille
	s.interior = true
	s.box_projection = true
	s.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	s.ambient_color = AMBIANT_JOUR
	s.update_mode = ReflectionProbe.UPDATE_ONCE
	s.max_distance = 30.0
	s.blend_distance = 0.1
	add_child(s)
	sondes_p.append(s)


var sondes_p: Array = []


func set_nuit(n: float) -> void:
	super.set_nuit(n)
	for s in sondes_p:
		(s as ReflectionProbe).ambient_color = AMBIANT_JOUR.lerp(AMBIANT_NUIT, n * 0.6)


## Un rayonnage de livres (t : le milieu du pied ; x le long, z+ la face)
func _rayon_livres(k: RefCounted, t: Transform3D, lg: float, h: float, prof: float = 0.42) -> void:
	k.box("bois", t, Vector3(lg, 0.12, prof))
	k.box("bois", t * Transform3D(Basis.IDENTITY, Vector3(0, h - 0.08, 0)), Vector3(lg + 0.12, 0.1, prof + 0.08))
	for e in [-1.0, 1.0]:
		k.box("bois", t * Transform3D(Basis.IDENTITY, Vector3(e * (lg * 0.5 - 0.03), 0, 0)), Vector3(0.06, h, prof))
	k.box("bois", t * Transform3D(Basis.IDENTITY, Vector3(0, 0.12, -prof * 0.5 + 0.02)), Vector3(lg - 0.08, h - 0.2, 0.03))
	var nr: int = int((h - 0.3) / 0.38)
	var pas: float = (h - 0.2) / nr
	for i in range(nr):
		var y0: float = 0.12 + i * pas
		if i > 0:
			k.box("bois", t * Transform3D(Basis.IDENTITY, Vector3(0, y0 - 0.03, 0)), Vector3(lg - 0.08, 0.03, prof - 0.02))
		var a := Vector3(-lg * 0.5 + 0.05, y0, prof * 0.5 - 0.04)
		var b := Vector3(lg * 0.5 - 0.05, y0, prof * 0.5 - 0.04)
		var w: float = lg - 0.1
		k.quad("livres", t, a, b, b + Vector3(0, pas - 0.04, 0), a + Vector3(0, pas - 0.04, 0), Vector3(0, 0, 1),
			Vector2(0, 0), Vector2(w, 0), Vector2(w, 1), Vector2(0, 1), Vector2(_rng.randf() * 9.0, float(i)))
	k.shapes.append([_boite_col(Vector3(lg, h, prof)), t * Transform3D(Basis.IDENTITY, Vector3(0, h * 0.5, 0))])


static func _boite_col(sz: Vector3) -> BoxShape3D:
	var b := BoxShape3D.new()
	b.size = sz
	return b


## Une petite sphère lissée
func _boule_k(k: RefCounted, m: String, c: Vector3, r: float, sy: float = 1.0) -> void:
	var nl: int = 8
	var nm: int = 12
	for i in range(nl):
		var t0: float = PI * i / nl - PI * 0.5
		var t1: float = PI * (i + 1) / nl - PI * 0.5
		for j in range(nm):
			var p0: float = TAU * j / nm
			var p1: float = TAU * (j + 1) / nm
			var d := [Vector3(cos(t0) * cos(p0), sin(t0) * sy, cos(t0) * sin(p0)), Vector3(cos(t0) * cos(p1), sin(t0) * sy, cos(t0) * sin(p1)),
				Vector3(cos(t1) * cos(p1), sin(t1) * sy, cos(t1) * sin(p1)), Vector3(cos(t1) * cos(p0), sin(t1) * sy, cos(t1) * sin(p0))]
			k.quad_smooth(m, Transform3D(Basis.IDENTITY, c), d[0] * r, d[1] * r, d[2] * r, d[3] * r, d[0], d[1], d[2], d[3])


func _lanterne_k(k: RefCounted, c: Vector3) -> void:
	var r: float = 0.22
	for i in range(6):
		var a0: float = TAU * i / 6.0
		var a1: float = TAU * (i + 1) / 6.0
		var p0 := Vector3(cos(a0) * r, 0, sin(a0) * r)
		var p1 := Vector3(cos(a1) * r, 0, sin(a1) * r)
		k.quad("lanterne", Transform3D(Basis.IDENTITY, c), p0 - Vector3(0, 0.28, 0), p1 - Vector3(0, 0.28, 0), p1 + Vector3(0, 0.28, 0), p0 + Vector3(0, 0.28, 0), (p0 + p1) * 0.5)
		_poutre(k, "fer", c + p0 - Vector3(0, 0.3, 0), c + p0 + Vector3(0, 0.3, 0), 0.025)
	k.cyl("fer", Transform3D(Basis.IDENTITY, c + Vector3(0, 0.28, 0)), r + 0.04, 0.03, 0.22, 6)
	k.cyl("fer", Transform3D(Basis.IDENTITY, c - Vector3(0, 0.34, 0)), 0.03, r + 0.03, 0.07, 6)


## Une bougie au mur (une applique de fer)
func _applique(k: RefCounted, p: Vector3, out: Vector3) -> void:
	_poutre(k, "fer", p, p + out * 0.22, 0.03)
	k.cyl("fer", Transform3D(Basis.IDENTITY, p + out * 0.22 - Vector3(0, 0.02, 0)), 0.06, 0.07, 0.03, 8)
	_bougie(k, p + out * 0.22 + Vector3(0, 0.01, 0), 0.2)


# =================================================================== Ermengarde : le Scriptorium

func _scriptorium(k: RefCounted) -> void:
	var c: Vector3 = BIB_TOUR
	var ri: float = BIB_TOUR_R - BIB_TOUR_T
	_piece_ronde(k, c, ri, Vector3(0, 0, 1), BIB_PIGNON_Z - c.z, SCRIPT_H, "parquet", "chene")
	# le seuil du passage (le dallage dans l'épaisseur du pignon)
	k.box("dalles_int", Transform3D(Basis.IDENTITY, Vector3(BIB_PORTE.x, -0.2, BIB_PIGNON_Z + 0.6)), Vector3(BIB_PORTE_L, 0.2, 1.25), true)
	# le pupitre d'écriture, au fond (au nord), tourné vers la porte
	var pd: Vector3 = c + Vector3(0, 0, -2.35)
	var tp := Transform3D(Basis.IDENTITY, pd)
	for ex in [-0.55, 0.55]:
		for ez in [-0.22, 0.22]:
			k.box("chene", tp * Transform3D(Basis.IDENTITY, Vector3(ex, 0, ez)), Vector3(0.07, 0.9 if ez < 0 else 0.78, 0.07))
	k.box("chene", tp * Transform3D(Basis(Vector3.RIGHT, -0.22), Vector3(0, 0.84, 0)), Vector3(1.3, 0.05, 0.62), true)
	k.box("bois", tp * Transform3D(Basis.IDENTITY, Vector3(0, 0.15, 0)), Vector3(1.1, 0.04, 0.4))
	_livre_ouvert(k, tp * Transform3D(Basis(Vector3.RIGHT, -0.22), Vector3(-0.1, 0.875, 0.02)), 0.62, 0.42, "velours_pourpre")
	_encrier(k, pd + Vector3(0.5, 0.93, -0.18))
	_bougie(k, pd + Vector3(-0.55, 0.93, -0.2), 0.2)
	k.cyl("or", Transform3D(Basis.IDENTITY, pd + Vector3(-0.55, 0.91, -0.2)), 0.06, 0.07, 0.02, 8)
	_tabouret(k, Transform3D(Basis.IDENTITY, pd + Vector3(0, 0, 0.75)), 0.62)
	_objet_secret("registre_secret", pd + Vector3(0, 0, 0.62), "lire le registre secret d'Ermengarde", func(): _lire_registre(), 1.2)
	# les rayonnages de registres, le long du mur courbe
	for a in [200.0, 235.0, 305.0, 340.0]:
		var d: Vector3 = _d(a)
		var p: Vector3 = c + d * (ri - 0.28)
		_rayon_livres(k, Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.z)), p), 1.5, 3.0)
	# des piles de registres par terre, un coffre ferré, un lutrin
	for pl in [[c + _d(160.0) * 2.6, 6], [c + _d(150.0) * 2.1, 4], [c + _d(20.0) * 2.6, 5]]:
		var base: Vector3 = pl[0]
		for i in range(int(pl[1])):
			_livre_ferme(k, Transform3D(Basis(Vector3.UP, _rng.randf_range(-0.4, 0.4)), base + Vector3(0, i * 0.075, 0)),
				Vector3(0.3, 0.07, 0.42), ["velours_pourpre", "velours_bleu", "velours_vert"][i % 3])
	_coffre_ferre(k, Transform3D(Basis(Vector3.UP, deg_to_rad(-35.0)), c + _d(30.0) * 1.9), 0.9, 0.55, 0.5, true, "scriptorium")
	# une lanterne pendue, deux appliques, la lumière
	_lanterne_k(k, c + Vector3(0, SCRIPT_H - 1.0, -0.6))
	_poutre(k, "fer", c + Vector3(0, SCRIPT_H - 0.7, -0.6), c + Vector3(0, SCRIPT_H - 0.2, -0.6), 0.025)
	for a2 in [250.0, 290.0]:
		var d2: Vector3 = _d(a2)
		_applique(k, c + d2 * (ri - 0.02) + Vector3(0, 2.1, 0), -d2)
	_lumiere(c + Vector3(0, 2.8, -0.8), 8.0, 0.75, 1.1)
	_sonde_piece(c + Vector3(0, SCRIPT_H * 0.5, -0.5), Vector3(ri * 2.0 + 0.4, SCRIPT_H + 0.4, ri * 2.0))


# =================================================================== Gaucelin : la Salle d'Armes

func _salle_armes(k: RefCounted) -> void:
	var c: Vector3 = ARMES_TOUR + Vector3(0, ARMES_SOL, 0)
	var ri: float = ARMES_TOUR_R - ARMES_TOUR_T
	_piece_ronde(k, c, ri, Vector3(1, 0, 0), ARMES_PIGNON_X - c.x, ARMES_H, "dalles_int", "chene")
	# le seuil dans l'épaisseur du pignon
	k.box("dalles_int", Transform3D(Basis.IDENTITY, Vector3(ARMES_PIGNON_X + 0.6, ARMES_SOL - 0.25, ARMES_COULOIR.z)), Vector3(1.25, 0.25, ARMES_COULOIR_L), true)
	# le râtelier d'armes, à l'ouest (en face du couloir) : épées et lances
	var dr: Vector3 = _d(180.0)
	var pr: Vector3 = c + dr * (ri - 0.3)
	var tr := Transform3D(Basis(Vector3.UP, atan2(-dr.x, -dr.z)), pr)
	k.box("chene", tr * Transform3D(Basis.IDENTITY, Vector3(0, 0.0, 0)), Vector3(2.4, 0.12, 0.4), true)
	k.box("chene", tr * Transform3D(Basis.IDENTITY, Vector3(0, 1.3, -0.1)), Vector3(2.4, 0.1, 0.18))
	for e in [-1.15, 1.15]:
		k.box("chene", tr * Transform3D(Basis.IDENTITY, Vector3(e, 0, -0.1)), Vector3(0.1, 2.3, 0.12))
	for i in range(7):
		var x: float = -0.95 + i * 0.32
		var lance: bool = i % 3 == 1
		var pied: Vector3 = tr * Vector3(x, 0.12, 0.02)
		if lance:
			_poutre(k, "bois", pied, pied + Vector3(0, 2.6, 0), 0.04)
			k.cyl("fer", Transform3D(Basis.IDENTITY, pied + Vector3(0, 2.6, 0)), 0.04, 0.0, 0.28, 4)
		else:
			_poutre(k, "fer", pied + Vector3(0, 0.25, 0), pied + Vector3(0, 1.25, 0), 0.035, tr.basis.x)
			k.box("or", Transform3D(tr.basis, pied + Vector3(0, 0.15, 0)), Vector3(0.05, 0.1, 0.05))
			k.box("or", Transform3D(tr.basis, pied + Vector3(0, 0.24, 0)), Vector3(0.22, 0.03, 0.04))
	# deux armures sur leurs supports
	for a in [140.0, 220.0]:
		_armure(k, c + _d(a) * 3.1, -_d(a))
	# un écu et deux épées croisées au mur, une bannière
	var de: Vector3 = _d(105.0)
	var pe: Vector3 = c + de * (ri - 0.06) + Vector3(0, 2.4, 0)
	k.cyl("fer", Transform3D(Basis(de.cross(Vector3.UP).normalized(), -de, Vector3.UP).orthonormalized() * Basis(Vector3.RIGHT, PI * 0.5), pe), 0.42, 0.42, 0.05, 16)
	k.cyl("potion_rouge", Transform3D(Basis(de.cross(Vector3.UP).normalized(), -de, Vector3.UP).orthonormalized() * Basis(Vector3.RIGHT, PI * 0.5), pe - de * 0.05), 0.3, 0.3, 0.012, 16)
	for s in [-1.0, 1.0]:
		var tg: Vector3 = de.cross(Vector3.UP).normalized()
		_poutre(k, "fer", pe - de * 0.08 + tg * s * 0.7 - Vector3(0, 0.6, 0), pe - de * 0.08 - tg * s * 0.7 + Vector3(0, 0.6, 0), 0.035, de)
	_banniere(k, "banniere_pourpre", c + _d(255.0) * (ri - 0.07) + Vector3(0, ARMES_H - 0.4, 0), 1.1, 2.6, -_d(255.0))
	# la table d'échecs (la partie jamais finie), deux tabourets
	var pt: Vector3 = c + Vector3(-1.4, 0, 0.9)
	k.cyl("chene", Transform3D(Basis.IDENTITY, pt), 0.25, 0.18, 0.06, 12, true, true)
	k.cyl("chene", Transform3D(Basis.IDENTITY, pt + Vector3(0, 0.06, 0)), 0.07, 0.07, 0.62, 10, false, true)
	k.box("chene", Transform3D(Basis.IDENTITY, pt + Vector3(0, 0.68, 0)), Vector3(0.75, 0.05, 0.75), true)
	for i in range(8):
		for j in range(8):
			k.box("drap" if (i + j) % 2 == 0 else "suie", Transform3D(Basis.IDENTITY, pt + Vector3(-0.28 + i * 0.08, 0.73, -0.28 + j * 0.08)), Vector3(0.08, 0.004, 0.08))
	var pieces := [[1, 1, "drap", 0.09], [5, 2, "drap", 0.06], [6, 6, "drap", 0.07], [3, 6, "suie", 0.09], [4, 5, "suie", 0.06], [2, 4, "suie", 0.06],
		[6, 3, "suie", 0.07], [0, 7, "suie", 0.05], [5, 7, "suie", 0.05], [7, 5, "suie", 0.05], [2, 6, "suie", 0.06]]
	for pc in pieces:
		var q: Vector3 = pt + Vector3(-0.28 + int(pc[0]) * 0.08, 0.734, -0.28 + int(pc[1]) * 0.08)
		k.cyl(str(pc[2]), Transform3D(Basis.IDENTITY, q), 0.025, 0.018, float(pc[3]), 8)
		k._ball(Transform3D(Basis.IDENTITY, q + Vector3(0, float(pc[3]) + 0.01, 0)), 0.016)
	for e2 in [-1.0, 1.0]:
		_tabouret(k, Transform3D(Basis.IDENTITY, pt + Vector3(0, 0, e2 * 0.75)), 0.5)
	_objet_secret("partie_gaucelin", pt + Vector3(0.7, 0, 0), "regarder la partie d'échecs jamais finie", func(): _dire(PARTIE, 10.0), 1.0)
	# une cible de paille, un banc
	var dc: Vector3 = _d(60.0)
	var pc2: Vector3 = c + dc * (ri - 0.6)
	k.cyl("paille", Transform3D(Basis(dc.cross(Vector3.UP).normalized(), -dc, Vector3.UP).orthonormalized() * Basis(Vector3.RIGHT, PI * 0.5), pc2 + Vector3(0, 1.4, 0)), 0.5, 0.5, 0.18, 16)
	for rr in [0.36, 0.2]:
		k.cyl("potion_rouge" if rr < 0.3 else "drap", Transform3D(Basis(dc.cross(Vector3.UP).normalized(), -dc, Vector3.UP).orthonormalized() * Basis(Vector3.RIGHT, PI * 0.5), pc2 + Vector3(0, 1.4, 0) - dc * (0.19 + (0.36 - rr) * 0.02)), rr, rr, 0.01, 16)
	for e3 in [-0.35, 0.35]:
		_poutre(k, "chene", pc2 + dc.cross(Vector3.UP).normalized() * e3 + dc * 0.2, pc2 + dc.cross(Vector3.UP).normalized() * e3 * 0.4 + Vector3(0, 1.4, 0), 0.06)
	_banc(k, Transform3D(Basis(Vector3.UP, atan2(-_d(300.0).x, -_d(300.0).z)), c + _d(300.0) * (ri - 0.45)), 1.6, "velours_pourpre")
	# les torches, la lumière
	for a3 in [150.0, 210.0, 280.0]:
		var d3: Vector3 = _d(a3)
		_applique(k, c + d3 * (ri - 0.02) + Vector3(0, 2.2, 0), -d3)
	_lumiere(c + Vector3(-0.8, 3.0, 0), 9.0, 0.8, 1.2)
	_sonde_piece(c + Vector3(-0.8, ARMES_H * 0.5, 0), Vector3(ri * 2.0, ARMES_H + 0.4, ri * 2.0 + 0.4))
	# le couloir : deux appliques
	for zz in [-0.55, 0.55]:
		_applique(k, Vector3(ARMES_COULOIR.x, ARMES_SOL + 1.9, ARMES_COULOIR.z + zz), Vector3(0, 0, -signf(zz)))
	_lumiere(Vector3(ARMES_COULOIR.x, ARMES_SOL + 2.1, ARMES_COULOIR.z), 4.0, 0.4, 0.6)


## Une armure sur son support (p : au sol ; face : vers où elle regarde)
func _armure(k: RefCounted, p: Vector3, face: Vector3) -> void:
	var b := Basis(face.cross(Vector3.UP).normalized(), Vector3.UP, face).orthonormalized()
	var t := Transform3D(b, p)
	k.box("chene", t, Vector3(0.6, 0.08, 0.5), true)
	k.box("chene", t * Transform3D(Basis.IDENTITY, Vector3(0, 0.08, -0.12)), Vector3(0.06, 1.0, 0.06))
	for e in [-0.11, 0.11]:
		k.cyl("fer", t * Transform3D(Basis.IDENTITY, Vector3(e, 0.08, 0)), 0.06, 0.08, 0.85, 8)
	k.cyl("fer", t * Transform3D(Basis.IDENTITY, Vector3(0, 0.9, 0)), 0.22, 0.26, 0.3, 10)
	k.cyl("fer", t * Transform3D(Basis.IDENTITY, Vector3(0, 1.2, 0)), 0.24, 0.2, 0.42, 10)
	for e2 in [-1.0, 1.0]:
		_boule_k(k, "fer", t * Vector3(e2 * 0.27, 1.58, 0), 0.11, 0.8)
		_poutre(k, "fer", t * Vector3(e2 * 0.3, 1.55, 0), t * Vector3(e2 * 0.33, 1.05, 0.08), 0.08)
	k.cyl("fer", t * Transform3D(Basis.IDENTITY, Vector3(0, 1.62, 0)), 0.07, 0.07, 0.08, 8)
	_boule_k(k, "fer", t * Vector3(0, 1.82, 0), 0.15, 1.15)
	k.box("suie", t * Transform3D(Basis.IDENTITY, Vector3(0, 1.82, 0.13)), Vector3(0.14, 0.025, 0.05))
	k.box("potion_rouge", t * Transform3D(Basis.IDENTITY, Vector3(0, 1.98, -0.02)), Vector3(0.03, 0.12, 0.2))
	k.shapes.append([_boite_col(Vector3(0.6, 2.0, 0.5)), t * Transform3D(Basis.IDENTITY, Vector3(0, 1.0, 0))])


# =================================================================== Aubin : l'Atelier (sous le toit de la Grosse Tour)

func _gt(p: Vector3) -> Vector3:
	return GROSSE + p


func _atelier(k: RefCounted) -> void:
	var c: Vector3 = GROSSE + Vector3(0, ATELIER_Y, 0)
	var ri: float = GROSSE_RI
	var tr_g: Callable = Callable(self, "trou_aubin")
	# le plancher (troué au-dessus de la cage), sa collision ; le parement ; le plafond et ses poutres
	var faces: PackedVector3Array = disque_troue(k, "parquet", c, ri + 0.05, tr_g, Vector3.UP)
	_plancher_col(k, faces)
	var n: int = 56
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		var d0 := Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), 0, sin(a1))
		k.quad("pierre_int", Transform3D.IDENTITY, c + d1 * ri, c + d0 * ri, c + d0 * ri + Vector3(0, ATELIER_H - ATELIER_Y, 0), c + d1 * ri + Vector3(0, ATELIER_H - ATELIER_Y, 0), -(d0 + d1),
			Vector2(i * 0.5, 0), Vector2((i + 1) * 0.5, 0), Vector2((i + 1) * 0.5, 3.0), Vector2(i * 0.5, 3.0))
	disque_troue(k, "chene", GROSSE + Vector3(0, ATELIER_H, 0), ri + 0.05, Callable(), Vector3.DOWN)
	for i2 in range(6):
		var a: float = TAU * i2 / 6.0 + 0.3
		_poutre(k, "chene", GROSSE + Vector3(0, ATELIER_H - 0.25, 0) - _d(rad_to_deg(a)) * ri, GROSSE + Vector3(0, ATELIER_H - 0.25, 0) + _d(rad_to_deg(a)) * ri, 0.24, Vector3.UP)
	# le rebord de l'ouverture : une rambarde de fer autour de la cage, sauf là où arrive l'escalier
	var vc: Vector3 = GROSSE + VIS_C + Vector3(0, ATELIER_Y, 0)
	var nb: int = 20
	for i3 in range(nb):
		var a0: float = deg_to_rad(VIS_PHI + 105.0) + TAU * 0.83 * i3 / nb
		var a1: float = deg_to_rad(VIS_PHI + 105.0) + TAU * 0.83 * (i3 + 1) / nb
		var p0: Vector3 = vc + Vector3(cos(a0), 0, sin(a0)) * (VIS_TROU + 0.06)
		var p1: Vector3 = vc + Vector3(cos(a1), 0, sin(a1)) * (VIS_TROU + 0.06)
		_poutre(k, "fer", p0 + Vector3(0, 1.0, 0), p1 + Vector3(0, 1.0, 0), 0.05, Vector3.UP)
		_poutre(k, "fer", p0, p0 + Vector3(0, 1.0, 0), 0.035)
		var dm: Vector3 = ((p0 + p1) * 0.5 - vc).normalized()
		k.shapes.append([_boite_col(Vector3(0.1, 1.2, p0.distance_to(p1) + 0.05)), Transform3D(Basis(Vector3.UP, atan2(dm.cross(Vector3.UP).x, dm.cross(Vector3.UP).z)), (p0 + p1) * 0.5 + Vector3(0, 0.6, 0))])
	# l'établi d'Aubin, contre le mur (au nord-est) : les lentilles, la meule, les plateaux de sable
	var de: Vector3 = _d(40.0)
	var pe: Vector3 = c + de * (ri - 0.55)
	var te := Transform3D(Basis(Vector3.UP, atan2(-de.x, -de.z)), pe)
	k.box("chene", te * Transform3D(Basis.IDENTITY, Vector3(0, 0.86, 0)), Vector3(2.6, 0.08, 0.8), true)
	for ex in [-1.2, 1.2]:
		for ez in [-0.32, 0.32]:
			k.box("chene", te * Transform3D(Basis.IDENTITY, Vector3(ex, 0, ez)), Vector3(0.09, 0.86, 0.09))
	k.box("bois", te * Transform3D(Basis.IDENTITY, Vector3(0, 0.22, 0)), Vector3(2.3, 0.04, 0.6))
	for i4 in range(3):
		var pl: Vector3 = te * Vector3(-0.85 + i4 * 0.45, 0.94, 0.1)
		k.box("bois", Transform3D(te.basis, pl), Vector3(0.34, 0.04, 0.26))
		k.box("paille", Transform3D(te.basis, pl + Vector3(0, 0.035, 0)), Vector3(0.3, 0.012, 0.22))
	for i5 in range(5):
		var pl2: Vector3 = te * Vector3(0.35 + i5 * 0.16, 0.94, -0.2 + (i5 % 2) * 0.12)
		k.cyl("verre", Transform3D(te.basis * Basis(Vector3.RIGHT, PI * 0.5), pl2 + Vector3(0, 0.07, 0)), 0.06 + i5 * 0.008, 0.06 + i5 * 0.008, 0.012, 16)
		k.box("bois", Transform3D(te.basis, pl2), Vector3(0.05, 0.02, 0.1))
	# la meule (un nœud à part : elle tourne)
	meule = Node3D.new()
	meule.name = "Meule_aubin"
	meule.transform = Transform3D(te.basis * Basis(Vector3.FORWARD, PI * 0.5), te * Vector3(1.0, 1.15, -0.15))
	add_child(meule)
	var km := Kit.new()
	km.cyl("pierre_claire", Transform3D(Basis.IDENTITY, Vector3(0, -0.04, 0)), 0.22, 0.22, 0.08, 20)
	km.cyl("fer", Transform3D(Basis.IDENTITY, Vector3(0, -0.12, 0)), 0.02, 0.02, 0.24, 8)
	km.box("suie", Transform3D(Basis.IDENTITY, Vector3(0.17, 0.0, 0)), Vector3(0.06, 0.09, 0.02))
	meule.add_child(km.commit("Meule_maillage"))
	k.box("bois", te * Transform3D(Basis.IDENTITY, Vector3(1.0, 0.9, -0.15)), Vector3(0.06, 0.25, 0.3))
	_tabouret(k, te * Transform3D(Basis.IDENTITY, Vector3(-0.3, 0, 0.8)), 0.6)
	# les lentilles pendues aux poutres (des nœuds : elles tournent un peu)
	for i6 in range(9):
		var a6: float = 15.0 + i6 * 40.0
		var r6: float = 3.2 + (i6 % 3) * 0.7
		var hp: Vector3 = c + _d(a6) * r6
		if trou_aubin(hp.x - GROSSE.x, hp.z - GROSSE.z) or Vector2(hp.x - GROSSE.x - VIS_C.x, hp.z - GROSSE.z - VIS_C.z).length() < VIS_TROU + 0.5:
			continue
		var y6: float = ATELIER_H - ATELIER_Y - 1.4 - (i6 % 4) * 0.35
		_poutre(k, "drap", hp + Vector3(0, y6 + 0.12, 0), hp + Vector3(0, ATELIER_H - ATELIER_Y - 0.35, 0), 0.008)
		var l := Node3D.new()
		l.position = hp + Vector3(0, y6, 0)
		add_child(l)
		var kl := Kit.new()
		kl.cyl("verre", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, -0.008)), 0.11 + (i6 % 3) * 0.04, 0.11 + (i6 % 3) * 0.04, 0.016, 18)
		kl.cyl("or", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, -0.01)), 0.12 + (i6 % 3) * 0.04, 0.12 + (i6 % 3) * 0.04, 0.02, 18, false)
		l.add_child(kl.commit("Lentille"))
		lentilles.append([l, _rng.randf() * TAU])
	# la première lunette d'Aubin, sur son trépied, tournée vers la fenêtre de l'ouest
	var dl: Vector3 = _d(190.0)
	var pl3: Vector3 = c + dl * (ri - 1.5)
	for i7 in range(3):
		var a7: float = TAU * i7 / 3.0
		_poutre(k, "chene", pl3 + Vector3(cos(a7), 0, sin(a7)) * 0.45, pl3 + Vector3(0, 1.3, 0), 0.04)
	var axe: Vector3 = (dl + Vector3(0, 0.45, 0)).normalized()
	k.cyl("cuivre", Transform3D(Basis(axe.cross(Vector3.UP).normalized(), axe, axe.cross(axe.cross(Vector3.UP).normalized())).orthonormalized(), pl3 + Vector3(0, 1.35, 0) - axe * 0.6), 0.07, 0.1, 1.5, 14)
	_objet_secret("lunette_aubin", pl3 - dl * 0.7, "regarder dans la première lunette d'Aubin", func(): _dire(LUNETTE_AUBIN, 9.0), 1.1)
	# les cartes du ciel au mur, les sacs de sable du lac, un coffre
	for a8 in [110.0, 135.0, 300.0]:
		var d8: Vector3 = _d(a8)
		var q8: Vector3 = c + d8 * (ri - 0.03) + Vector3(0, 1.4, 0)
		var tg8: Vector3 = d8.cross(Vector3.UP).normalized() * 0.55
		k.quad("carte_ciel", Transform3D.IDENTITY, q8 - tg8, q8 + tg8, q8 + tg8 + Vector3(0, 1.2, 0), q8 - tg8 + Vector3(0, 1.2, 0), -d8,
			Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), Vector2(float(int(a8) % 7), 0))
	for i9 in range(4):
		var p9: Vector3 = c + _d(250.0 + i9 * 12.0) * (ri - 0.6)
		_boule_k(k, "paille", p9 + Vector3(0, 0.28, 0), 0.32, 0.85)
	_coffre_ferre(k, Transform3D(Basis(Vector3.UP, atan2(_d(160.0).x, _d(160.0).z)), c + _d(160.0) * (ri - 0.5)), 1.0, 0.6, 0.55, true, "atelier")
	# les fenêtres vues du dedans (celles du haut de la tour)
	for b in [[80.0, 39.0], [190.0, 39.0], [340.0, 39.0]]:
		var db: Vector3 = _d(float(b[0]))
		k.window(Transform3D(Basis(Vector3.UP, atan2(-db.x, -db.z)), GROSSE + Vector3(0, float(b[1]), 0) + db * (ri + 0.02)), 1.1, 2.8, "vitre", 0.15)
	# les lumières
	for a10 in [20.0, 200.0]:
		_lanterne_k(k, c + _d(a10) * 3.0 + Vector3(0, 3.6, 0))
		_poutre(k, "fer", c + _d(a10) * 3.0 + Vector3(0, 3.9, 0), c + _d(a10) * 3.0 + Vector3(0, ATELIER_H - ATELIER_Y - 0.4, 0), 0.025)
	_lumiere(c + _d(40.0) * 3.0 + Vector3(0, 2.6, 0), 9.0, 0.7, 1.2)
	_lumiere(c + _d(200.0) * 3.0 + Vector3(0, 2.6, 0), 9.0, 0.6, 1.1)
	_sonde_piece(c + Vector3(0, (ATELIER_H - ATELIER_Y) * 0.5, 0), Vector3(ri * 2.0 + 0.4, ATELIER_H - ATELIER_Y + 0.4, ri * 2.0 + 0.4))


# =================================================================== Mélisende : la Chambre de l'Étoile

func _chambre_etoile(k: RefCounted) -> void:
	var c: Vector3 = SORT + Vector3(0, ETOILE_Y, 0)
	var ri: float = SORT_RI
	var faces: PackedVector3Array = disque_troue(k, "parquet", c, ri + 0.05, Callable(self, "trou_etoile"), Vector3.UP)
	_plancher_col(k, faces)
	var h: float = ETOILE_H - ETOILE_Y
	var n: int = 48
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		var d0 := Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), 0, sin(a1))
		k.quad("pierre_int", Transform3D.IDENTITY, c + d1 * ri - Vector3(0, 0.1, 0), c + d0 * ri - Vector3(0, 0.1, 0), c + d0 * ri + Vector3(0, h, 0), c + d1 * ri + Vector3(0, h, 0), -(d0 + d1),
			Vector2(i * 0.5, 0), Vector2((i + 1) * 0.5, 0), Vector2((i + 1) * 0.5, 3.0), Vector2(i * 0.5, 3.0))
	# le plafond : le ciel peint (le même que celui du Cabinet), ses huit poutres, la clé d'or
	var R: float = ri + 0.05
	for i2 in range(28):
		var a0: float = TAU * i2 / 28.0
		var a1: float = TAU * (i2 + 1) / 28.0
		k.tri("lambris", Transform3D.IDENTITY, c + Vector3(0, h, 0), c + _d(rad_to_deg(a0)) * R + Vector3(0, h, 0), c + _d(rad_to_deg(a1)) * R + Vector3(0, h, 0), Vector3.DOWN,
			Vector2(0.5, 0.5), Vector2(0.5 + cos(a0) * 0.5, 0.5 + sin(a0) * 0.5), Vector2(0.5 + cos(a1) * 0.5, 0.5 + sin(a1) * 0.5))
	for i3 in range(8):
		_poutre(k, "chene", c + Vector3(0, h - 0.22, 0), c + _d(i3 * 45.0 + 22.5) * ri + Vector3(0, h - 0.22, 0), 0.2, Vector3.UP)
	k.cyl("or", Transform3D(Basis.IDENTITY, c + Vector3(0, h - 0.45, 0)), 0.4, 0.55, 0.25, 16)
	# la rambarde de lumière le long de l'ouverture (du côté du milieu), jusqu'à l'arrivée de l'escalier
	var a_fin: float = float(ETOILE_TROU[1]) - 22.0
	var nr: int = 12
	for i4 in range(nr):
		var a0: float = lerpf(float(ETOILE_TROU[0]), a_fin, float(i4) / nr)
		var a1: float = lerpf(float(ETOILE_TROU[0]), a_fin, float(i4 + 1) / nr)
		var p0: Vector3 = c + _d(a0) * (float(ETOILE_TROU[2]) - 0.05)
		var p1: Vector3 = c + _d(a1) * (float(ETOILE_TROU[2]) - 0.05)
		k.quad("voile", Transform3D.IDENTITY, p0, p1, p1 + Vector3(0, 1.0, 0), p0 + Vector3(0, 1.0, 0), -_d((a0 + a1) * 0.5))
		_poutre(k, "rune_violet", p0 + Vector3(0, 1.0, 0), p1 + Vector3(0, 1.0, 0), 0.03, Vector3.UP)
		var dm: Vector3 = _d((a0 + a1) * 0.5)
		k.shapes.append([_boite_col(Vector3(0.12, 1.4, p0.distance_to(p1) + 0.06)), Transform3D(Basis(Vector3.UP, atan2(dm.cross(Vector3.UP).x, dm.cross(Vector3.UP).z)), (p0 + p1) * 0.5 + Vector3(0, 0.7, 0))])
	# (le bord de l'ouverture du côté du départ, en travers)
	var q0: Vector3 = c + _d(float(ETOILE_TROU[0]) - 1.0) * (float(ETOILE_TROU[2]) - 0.05)
	var q1: Vector3 = c + _d(float(ETOILE_TROU[0]) - 1.0) * (ri - 0.02)
	k.quad("voile", Transform3D.IDENTITY, q0, q1, q1 + Vector3(0, 1.0, 0), q0 + Vector3(0, 1.0, 0), _d(float(ETOILE_TROU[0]) - 90.0))
	_poutre(k, "rune_violet", q0 + Vector3(0, 1.0, 0), q1 + Vector3(0, 1.0, 0), 0.03, Vector3.UP)
	var dq: Vector3 = (q1 - q0).normalized()
	k.shapes.append([_boite_col(Vector3(0.12, 1.4, q0.distance_to(q1))), Transform3D(Basis(Vector3.UP, atan2(dq.x, dq.z)), (q0 + q1) * 0.5 + Vector3(0, 0.7, 0))])
	# le tapis rond, le bureau de Mélisende et son journal, sa chaise, le lutrin, la bibliothèque
	var nt: int = 32
	for i5 in range(nt):
		var a0: float = TAU * i5 / nt
		var a1: float = TAU * (i5 + 1) / nt
		k.tri("tapis", Transform3D.IDENTITY, c + Vector3(0, 0.012, 0), c + _d(rad_to_deg(a0)) * 2.2 + Vector3(0, 0.012, 0), c + _d(rad_to_deg(a1)) * 2.2 + Vector3(0, 0.012, 0), Vector3.UP,
			Vector2(0.5, 0.5), Vector2(0.5 + cos(a0) * 0.5, 0.5 + sin(a0) * 0.5), Vector2(0.5 + cos(a1) * 0.5, 0.5 + sin(a1) * 0.5))
	var dd: Vector3 = _d(235.0)
	var pd: Vector3 = c + dd * 3.9
	var td := Transform3D(Basis(Vector3.UP, atan2(-dd.x, -dd.z)), pd)
	k.box("chene", td * Transform3D(Basis.IDENTITY, Vector3(0, 0.76, 0)), Vector3(1.6, 0.06, 0.75), true)
	for ex in [-0.7, 0.7]:
		k.box("bois", td * Transform3D(Basis.IDENTITY, Vector3(ex, 0, 0)), Vector3(0.12, 0.76, 0.65))
	_livre_ouvert(k, td * Transform3D(Basis.IDENTITY, Vector3(0.1, 0.79, 0.05)), 0.5, 0.36, "velours_bleu")
	_encrier(k, td * Vector3(0.55, 0.79, -0.15))
	for e in [-0.6, 0.6]:
		k.cyl("or", Transform3D(Basis.IDENTITY, td * Vector3(e, 0.79, -0.25)), 0.05, 0.06, 0.03, 8)
		_bougie(k, td * Vector3(e, 0.82, -0.25), 0.24)
	k.box("velours_bleu", td * Transform3D(Basis.IDENTITY, Vector3(0, 0.0, 0.75)), Vector3(0.5, 0.45, 0.5))
	k.box("chene", td * Transform3D(Basis.IDENTITY, Vector3(0, 0.45, 0.98)), Vector3(0.5, 0.65, 0.06))
	_objet_secret("journal_melisende", td * Vector3(0, 0, 0.6), "lire le journal de Mélisende", func(): _lire_journal(), 1.1)
	for a6 in [270.0, 300.0]:
		var d6: Vector3 = _d(a6)
		_rayon_livres(k, Transform3D(Basis(Vector3.UP, atan2(-d6.x, -d6.z)), c + d6 * (ri - 0.27)), 1.5, 2.8)
	# les appliques, les lumières
	for a7 in [170.0, 210.0, 330.0, 10.0]:
		var d7: Vector3 = _d(a7)
		_applique(k, c + d7 * (ri - 0.02) + Vector3(0, 2.2, 0), -d7)
	_lueur(c + Vector3(0, 3.0, 0), Color(0.82, 0.78, 1.0), 9.0, 0.9, 1.4)
	_lumiere(c + _d(235.0) * 3.0 + Vector3(0, 2.2, 0), 6.0, 0.5, 0.9)
	_sonde_piece(c + Vector3(0, h * 0.5, 0), Vector3(ri * 2.0 + 0.4, h + 0.4, ri * 2.0 + 0.4))
	# l'Étoile, au milieu (un nœud : elle tourne et flotte), ses sept bougies qui flottent autour
	etoile = Node3D.new()
	etoile.name = "Etoile_melisende"
	etoile.position = c + Vector3(0, 3.1, 0)
	add_child(etoile)
	var ke := Kit.new()
	for i8 in range(8):
		var a8: float = TAU * i8 / 8.0
		var lg: float = 0.62 if i8 % 2 == 0 else 0.4
		var tip := Vector3(cos(a8), sin(a8), 0) * lg
		for s in [-1.0, 1.0]:
			var l0 := Vector3(cos(a8 - 0.4), sin(a8 - 0.4), 0) * 0.16
			var l1 := Vector3(cos(a8 + 0.4), sin(a8 + 0.4), 0) * 0.16
			var f := Vector3(0, 0, s * 0.1)
			ke.tri("soleil", Transform3D.IDENTITY, l0, tip, f, Vector3(0, 0, s))
			ke.tri("soleil", Transform3D.IDENTITY, tip, l1, f, Vector3(0, 0, s))
	etoile.add_child(ke.commit("Etoile_maillage"))
	var le := OmniLight3D.new()
	le.light_color = Color(1.0, 0.88, 0.6)
	le.light_energy = 1.3
	le.omni_range = 6.0
	etoile.add_child(le)
	for i9 in range(7):
		var b := Node3D.new()
		add_child(b)
		var kb := Kit.new()
		_bougie(kb, Vector3.ZERO, 0.22)
		b.add_child(kb.commit("Bougie_flottante"))
		bougies_etoile.append([b, TAU * i9 / 7.0, 1.6 + 0.35 * sin(i9 * 1.7)])


func _lueur(p: Vector3, col: Color, portee: float, jour: float, nuit_e: float) -> OmniLight3D:
	var l: OmniLight3D = _lumiere(p, portee, jour, nuit_e)
	l.light_color = col
	return l


# =================================================================== les portes

## Ermengarde : le pan de rayonnage (bibliotheque_ombrelac.gd) et le registre rouge qui dépasse
func _porte_ermengarde() -> void:
	rayon = biblio.get("rayon_secret") if biblio != null else null
	if rayon == null:
		return
	rayon_xf0 = rayon.transform
	registre_rouge = Node3D.new()
	registre_rouge.name = "Registre_rouge"
	registre_rouge.position = Vector3(0.0, 1.62, RAYON_L * 0.62)
	rayon.add_child(registre_rouge)
	var kr := Kit.new()
	_livre_ferme(kr, Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(0.02, -0.17, 0)), Vector3(0.36, 0.09, 0.26), "potion_rouge")
	registre_rouge.add_child(kr.commit("Registre_rouge_maillage"))


## Gaucelin : le panneau de pierre au bout du Dortoir de l'Aube, et la panoplie (l'écu, deux épées, l'une
## à part : on la tire)
func _porte_gaucelin() -> void:
	panneau = Node3D.new()
	panneau.name = "Panneau_gaucelin"
	panneau_p0 = Vector3(DORTOIR_MUR_X - 0.14, ARMES_SOL, ARMES_COULOIR.z)
	panneau.position = panneau_p0
	add_child(panneau)
	var k := Kit.new()
	k.box("pierre_int", Transform3D.IDENTITY, Vector3(0.26, ARMES_COULOIR_H + 0.1, ARMES_COULOIR_L + 0.14), true)
	# la panoplie : l'écu bleu au croissant, deux épées croisées
	var pe := Vector3(0.15, 1.75, 0)
	var bx := Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(1, 0, 0))
	k.cyl("fer", Transform3D(bx * Basis(Vector3.RIGHT, PI * 0.5), pe), 0.36, 0.36, 0.05, 16)
	k.cyl("velours_bleu", Transform3D(bx * Basis(Vector3.RIGHT, PI * 0.5), pe + Vector3(0.05, 0, 0)), 0.29, 0.29, 0.012, 16)
	k.box("or", Transform3D(Basis.IDENTITY, pe + Vector3(0.065, 0.05, 0)), Vector3(0.01, 0.16, 0.06))
	_poutre(k, "fer", pe + Vector3(0.09, -0.55, -0.55), pe + Vector3(0.09, 0.55, 0.55), 0.035, Vector3(1, 0, 0))
	panneau.add_child(k.commit("Panneau_maillage"))
	panneau.add_child(k.body("Panneau_col"))
	epee = Node3D.new()
	epee.name = "Epee_gaucelin"
	epee.position = pe + Vector3(0.1, 0, 0)
	panneau.add_child(epee)
	var ke := Kit.new()
	_poutre(ke, "fer", Vector3(0, -0.6, 0.55), Vector3(0, 0.45, -0.45), 0.035, Vector3(1, 0, 0))
	ke.box("or", Transform3D(Basis(Vector3.RIGHT, atan2(-1.0, 1.05)), Vector3(0, 0.47, -0.47)), Vector3(0.04, 0.04, 0.26))
	ke.box("bois", Transform3D(Basis(Vector3.RIGHT, atan2(-1.0, 1.05)), Vector3(0, 0.56, -0.56)), Vector3(0.045, 0.16, 0.045))
	epee.add_child(ke.commit("Epee_maillage"))


## Aubin : la troisième volée de la vis (cachée dans la muraille de la cage), la rambarde du dernier palier
## (grosse_tour_ombrelac.gd), la trappe des combles
func _vis_aubin() -> void:
	rambarde = grosse.get("rambarde_vis") if grosse != null else null
	if rambarde != null:
		rambarde_p0 = rambarde.position
	var c: Vector3 = GROSSE + VIS_C
	var rm: float = (VIS_NOYAU + VIS_RVI) * 0.5
	var da: float = deg_to_rad(15.0)
	var rise: float = (ATELIER_Y - VIS_E2) / AUBIN_N
	var m_pierre: Material = Kit.mat("pierre_claire")
	var lg_m: float = VIS_RVI - VIS_NOYAU + 0.04
	var w: float = 2.0 * VIS_RVI * sin(da * 0.5) + 0.08
	var bm := BoxMesh.new()
	bm.size = Vector3(lg_m, 0.32, w)
	bm.material = m_pierre
	var corps := StaticBody3D.new()
	corps.name = "Vis_aubin_col"
	add_child(corps)
	for j in range(AUBIN_N):
		var a: float = deg_to_rad(VIS_PHI + 120.0) + (j + 0.5) * da
		var d := Vector3(cos(a), 0, sin(a))
		var t := Vector3(cos(a + PI * 0.5), 0, sin(a + PI * 0.5))
		var yt: float = VIS_E2 + (j + 1) * rise
		# la marche : un nœud au mur (elle en sort), son bloc tourné vers le noyau
		var nd := Node3D.new()
		nd.transform = Transform3D(Basis(d, Vector3.UP, t), c + d * (VIS_RVI + 0.02) + Vector3(0, yt - 0.16, 0))
		add_child(nd)
		var mi := MeshInstance3D.new()
		mi.mesh = bm
		mi.position = Vector3(-lg_m * 0.5, 0, 0)
		nd.add_child(mi)
		marches_aubin.append(nd)
		# la rampe de collision sous le nez des marches
		var pente: float = atan2(rise, rm * da)
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(VIS_RVI - VIS_NOYAU, 0.3, rm * da / cos(pente) + 0.12)
		cs.shape = bs
		var bt: Basis = Basis(d, Vector3.UP, t) * Basis(Vector3.RIGHT, -pente)
		cs.transform = Transform3D(bt, c + d * rm + Vector3(0, VIS_E2 + (j + 0.5) * rise, 0) - bt.y * 0.15)
		corps.add_child(cs)
		col_aubin.append(cs)
	# la main courante de fer, contre le mur (elle est là depuis toujours : on la voit du palier)
	var k := Kit.new()
	for j2 in range(0, AUBIN_N, 1):
		var a2: float = deg_to_rad(VIS_PHI + 120.0) + j2 * da
		var q0: Vector3 = c + Vector3(cos(a2), 0, sin(a2)) * (VIS_RVI - 0.12) + Vector3(0, VIS_E2 + j2 * rise + 1.0, 0)
		var q1: Vector3 = c + Vector3(cos(a2 + da), 0, sin(a2 + da)) * (VIS_RVI - 0.12) + Vector3(0, VIS_E2 + (j2 + 1) * rise + 1.0, 0)
		_poutre(k, "fer", q0, q1, 0.04, Vector3.UP)
		if j2 % 4 == 0:
			_poutre(k, "fer", c + Vector3(cos(a2), 0, sin(a2)) * (VIS_RVI - 0.01) + Vector3(0, VIS_E2 + j2 * rise + 1.0, 0), q0, 0.03)
		# la fente où dort chaque marche
		var dn := Vector3(cos(a2 + da * 0.5), 0, sin(a2 + da * 0.5))
		k.box("suie", Transform3D(Basis(dn, Vector3.UP, Vector3(cos(a2 + da * 0.5 + PI * 0.5), 0, sin(a2 + da * 0.5 + PI * 0.5))), c + dn * (VIS_RVI - 0.005) + Vector3(0, VIS_E2 + (j2 + 1) * rise - 0.33, 0)), Vector3(0.012, 0.34, w - 0.06))
	add_child(k.commit("Vis_aubin_rampe"))
	# la trappe des combles : deux vantaux de chêne, au-dessus de la cage
	for s in [-1.0, 1.0]:
		var v := Node3D.new()
		v.name = "Trappe_aubin"
		var dv := Vector3(s, 0, 0)
		v.position = c + Vector3(0, ATELIER_Y - 0.06, 0) + dv * VIS_TROU
		add_child(v)
		var kt := Kit.new()
		kt.box("chene", Transform3D(Basis.IDENTITY, -dv * VIS_TROU * 0.5), Vector3(VIS_TROU, 0.06, VIS_TROU * 2.0))
		for e in [-0.6, 0.0, 0.6]:
			kt.box("fer", Transform3D(Basis.IDENTITY, -dv * VIS_TROU * 0.5 + Vector3(0, 0.06, e * VIS_TROU)), Vector3(VIS_TROU - 0.1, 0.012, 0.08))
		v.add_child(kt.commit("Trappe_maillage"))
		trappe.append(v)
	lum_aubin = OmniLight3D.new()
	lum_aubin.position = c + Vector3(0, 30.0, 0)
	lum_aubin.light_color = LUMIERE
	lum_aubin.omni_range = 7.0
	lum_aubin.light_energy = 0.0
	add_child(lum_aubin)


## Mélisende : les cinquante-deux marches qui n'existent pas encore, leur rambarde de lumière, l'étoile
## gravée sur la cent-vingtième, le couvercle du plafond étoilé
func _marches_etoile() -> void:
	var dth: float = deg_to_rad(SORT_PAS)
	var lg: float = 4.6 * dth
	var larg: float = SORT_RI - SORT_R_ESC - 0.05
	var bm := BoxMesh.new()
	bm.size = Vector3(larg, 0.17, lg - 0.09)
	bm.material = Kit.mat("pierre_claire")
	var bmr := BoxMesh.new()
	bmr.size = Vector3(larg * 0.4, 0.008, 0.06)
	var corps := StaticBody3D.new()
	corps.name = "Marches_etoile_col"
	add_child(corps)
	for j in range(SORT_N0, SORT_N0 + ETOILE_N):
		var th: float = deg_to_rad(SORT_DEPART) + (j + 0.5) * dth
		var d := Vector3(cos(th), 0, sin(th))
		var t := Vector3(cos(th + PI * 0.5), 0, sin(th + PI * 0.5))
		var yaw: float = atan2(t.x, t.z)
		var top: float = (j + 1) * SORT_MONTEE
		var nd := Node3D.new()
		nd.transform = Transform3D(Basis(Vector3.UP, yaw), SORT + d * ((SORT_RI + SORT_R_ESC) * 0.5) + Vector3(0, top - 0.17, 0))
		add_child(nd)
		var mi := MeshInstance3D.new()
		mi.mesh = bm
		mi.position = Vector3(0, 0.085, 0)
		nd.add_child(mi)
		var mr := MeshInstance3D.new()
		mr.mesh = bmr
		mr.material_override = Kit.mat("rune_violet" if j % 2 == 0 else "rune")
		mr.position = Vector3(0, -0.005, 0)
		nd.add_child(mr)
		# la rambarde de lumière (côté du vide)
		var a0: float = th - dth * 0.5
		var a1: float = th + dth * 0.5
		var ya: float = j * SORT_MONTEE + 0.05
		var yb: float = (j + 1) * SORT_MONTEE + 0.05
		var kv := Kit.new()
		var pa: Vector3 = Vector3(cos(a0), 0, sin(a0)) * SORT_R_ESC
		var pb: Vector3 = Vector3(cos(a1), 0, sin(a1)) * SORT_R_ESC
		var inv: Transform3D = nd.transform.affine_inverse()
		kv.quad("voile", inv, SORT + pa + Vector3(0, ya, 0), SORT + pb + Vector3(0, yb, 0), SORT + pb + Vector3(0, yb + 1.0, 0), SORT + pa + Vector3(0, ya + 1.0, 0), inv.basis * -d)
		_poutre(kv, "rune_violet", inv * (SORT + pa + Vector3(0, ya + 1.0, 0)), inv * (SORT + pb + Vector3(0, yb + 1.0, 0)), 0.03)
		nd.add_child(kv.commit("Rambarde_lumiere"))
		marches_etoile.append(nd)
		# les collisions : la rampe, la rambarde
		var zt: Vector3 = (t * lg + Vector3.UP * SORT_MONTEE).normalized()
		var y: Vector3 = zt.cross(d)
		var ctr: Vector3 = SORT + Vector3(0, (j + 0.5) * SORT_MONTEE, 0) + d * ((SORT_RI + SORT_R_ESC) * 0.5)
		var cs := CollisionShape3D.new()
		cs.shape = _boite_col(Vector3(larg + 0.1, 0.3, Vector2(lg, SORT_MONTEE).length() * 1.08))
		cs.transform = Transform3D(Basis(d, y, zt), ctr - y * 0.15)
		corps.add_child(cs)
		col_etoile.append(cs)
		var gs := CollisionShape3D.new()
		gs.shape = _boite_col(Vector3(0.12, 1.5, lg * 1.05))
		gs.transform = Transform3D(Basis(Vector3.UP, yaw), SORT + Vector3(0, (j + 0.5) * SORT_MONTEE + 0.7, 0) + d * (SORT_R_ESC - 0.04))
		corps.add_child(gs)
		col_etoile.append(gs)
	# l'étoile gravée sur la cent-vingtième marche (celle qui arrive au Cabinet)
	var th0: float = deg_to_rad(SORT_DEPART) + (SORT_N0 - 0.5) * dth
	etoile_gravee = Node3D.new()
	etoile_gravee.name = "Etoile_gravee"
	etoile_gravee.position = SORT + Vector3(cos(th0), 0, sin(th0)) * 4.75 + Vector3(0, SORT_N0 * SORT_MONTEE + 0.004, 0)
	add_child(etoile_gravee)
	var kg := Kit.new()
	for i in range(5):
		var a: float = TAU * i / 5.0
		var tip := Vector3(cos(a), 0, sin(a)) * 0.16
		var l0 := Vector3(cos(a - 0.63), 0, sin(a - 0.63)) * 0.06
		var l1 := Vector3(cos(a + 0.63), 0, sin(a + 0.63)) * 0.06
		kg.tri("or", Transform3D.IDENTITY, l0, tip, Vector3.ZERO, Vector3.UP)
		kg.tri("or", Transform3D.IDENTITY, tip, l1, Vector3.ZERO, Vector3.UP)
	etoile_gravee.add_child(kg.commit("Etoile_gravee_maillage"))
	# le couvercle : le morceau de plafond étoilé qui cache l'ouverture (il s'efface quand elle s'ouvre)
	couvercle = Node3D.new()
	couvercle.name = "Couvercle_etoile"
	add_child(couvercle)
	var kc := Kit.new()
	var R: float = SORT_RI + 0.05
	var na: int = 12
	var ns: int = 72
	var y0: float = 34.0 - 0.02
	for i2 in range(na):
		for j2 in range(ns):
			var a0: float = TAU * j2 / ns
			var a1: float = TAU * (j2 + 1) / ns
			var r0: float = R * i2 / na
			var r1: float = R * (i2 + 1) / na
			var am: float = (a0 + a1) * 0.5
			if not trou_etoile(cos(am) * (r0 + r1) * 0.5, sin(am) * (r0 + r1) * 0.5):
				continue
			var q: Array = [Vector3(cos(a0), 0, sin(a0)) * r0, Vector3(cos(a1), 0, sin(a1)) * r0, Vector3(cos(a1), 0, sin(a1)) * r1, Vector3(cos(a0), 0, sin(a0)) * r1]
			var uv: Array = []
			for v in q:
				uv.append(Vector2(0.5 + (v as Vector3).x / R * 0.5, 0.5 + (v as Vector3).z / R * 0.5))
			kc.quad("lambris", Transform3D.IDENTITY, SORT + q[0] + Vector3(0, y0, 0), SORT + q[1] + Vector3(0, y0, 0), SORT + q[2] + Vector3(0, y0, 0), SORT + q[3] + Vector3(0, y0, 0), Vector3.DOWN, uv[0], uv[1], uv[2], uv[3])
	couvercle.add_child(kc.commit("Couvercle_maillage"))


## Les quatre sceaux, chacun dans sa pièce (sur un coussin)
func _sceaux() -> void:
	var places := {"ermengarde": BIB_TOUR + _d(30.0) * 1.9 + Vector3(0, 0.56, 0), "gaucelin": ARMES_TOUR + Vector3(-2.9, ARMES_SOL + 0.13, 0.85),
		"aubin": GROSSE + Vector3(0, ATELIER_Y, 0) + _d(40.0) * (GROSSE_RI - 0.55) + _d(130.0) * 0.6 + Vector3(0, 0.94, 0),
		"melisende": SORT + Vector3(0, ETOILE_Y + 1.05, 0)}
	for id in IDS:
		var n := Node3D.new()
		n.name = "Sceau_" + str(id)
		n.position = places[id]
		add_child(n)
		var k := Kit.new()
		k.box("velours_pourpre" if id != "melisende" else "velours_bleu", Transform3D.IDENTITY, Vector3(0.22, 0.05, 0.22))
		match str(id):
			"ermengarde":
				_poutre(k, "or", Vector3(-0.09, 0.07, 0.04), Vector3(0.12, 0.07, -0.05), 0.012, Vector3.UP)
				k.quad("drap", Transform3D.IDENTITY, Vector3(-0.06, 0.075, 0.03), Vector3(0.1, 0.075, -0.04), Vector3(0.09, 0.075, -0.07), Vector3(-0.04, 0.075, 0.0), Vector3.UP)
			"gaucelin":
				k.cyl("fer", Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(0.1, 0.08, 0)), 0.035, 0.0, 0.18, 4)
				k.box("bois", Transform3D(Basis.IDENTITY, Vector3(-0.04, 0.06, 0)), Vector3(0.08, 0.035, 0.035))
			"aubin":
				k.cyl("cristal", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0.12, -0.01)), 0.07, 0.07, 0.02, 18)
				k.cyl("or", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0.12, -0.012)), 0.078, 0.078, 0.024, 18, false)
				k.box("or", Transform3D.IDENTITY, Vector3(0.02, 0.06, 0.02))
			"melisende":
				k.cyl("pierre_claire", Transform3D(Basis.IDENTITY, Vector3(0, -1.05, 0)), 0.3, 0.22, 1.0, 12, true, true)
				for i in range(5):
					var a: float = TAU * i / 5.0
					k.tri("or", Transform3D.IDENTITY, Vector3(cos(a - 0.63), 0, sin(a - 0.63)) * 0.035 + Vector3(0, 0.07, 0), Vector3(cos(a), 0, sin(a)) * 0.09 + Vector3(0, 0.07, 0), Vector3(0, 0.08, 0), Vector3.UP)
					k.tri("or", Transform3D.IDENTITY, Vector3(cos(a), 0, sin(a)) * 0.09 + Vector3(0, 0.07, 0), Vector3(cos(a + 0.63), 0, sin(a + 0.63)) * 0.035 + Vector3(0, 0.07, 0), Vector3(0, 0.08, 0), Vector3.UP)
		n.add_child(k.commit("Sceau_maillage"))
		if id == "melisende":
			var b := StaticBody3D.new()
			var cs := CollisionShape3D.new()
			var cy := CylinderShape3D.new()
			cy.radius = 0.3
			cy.height = 1.05
			cs.shape = cy
			cs.position = Vector3(0, -0.52, 0)
			b.add_child(cs)
			n.add_child(b)
		sceaux_n[id] = n


# =================================================================== l'état (enregistré avec la partie)

func st() -> Dictionary:
	if ombrelac == null:
		return {}
	var s: Dictionary = ombrelac.state
	if not s.has("secrets") or not (s["secrets"] is Dictionary):
		s["secrets"] = {}
	var d: Dictionary = s["secrets"]
	for cle in ["trouves", "sceaux"]:
		if not d.has(cle) or not (d[cle] is Array):
			d[cle] = []
	if not d.has("ouverts") or not (d["ouverts"] is Dictionary):
		d["ouverts"] = {}
	return d


func trouve(id: String) -> bool:
	return (st()["trouves"] as Array).has(id)


func nb_trouves() -> int:
	return (st()["trouves"] as Array).size()


func a_sceau(id: String) -> bool:
	return (st()["sceaux"] as Array).has(id)


func nb_sceaux() -> int:
	return (st()["sceaux"] as Array).size()


func ouvert(id: String) -> bool:
	return bool((st()["ouverts"] as Dictionary).get(id, false))


func fini() -> bool:
	return bool(st().get("fini", false))


# =================================================================== le jeu autour

func _dire(txt: String, s: float = 8.0) -> void:
	if om_objets != null and om_objets.has_method("say"):
		om_objets.say(txt, s)
	elif main != null and main.has_method("_show_message_v28"):
		main._show_message_v28(txt)


func _sfx(nom: String, at: Variant = null) -> void:
	if main != null and main.has_method("sfx"):
		main.sfx(nom, at)


func _inv() -> Node:
	return main.get("inventory_v28") if main != null else null


## Un objet (E) d'une pièce secrète (p : repère château, au sol)
func _objet_secret(id: String, p: Vector3, verbe: Variant, appel: Callable, portee: float = 1.2, prio: float = 1.0, si: Callable = Callable()) -> void:
	_attente_objets.append([id, p, verbe, appel, portee, prio, si])


var _attente_objets: Array = []


func _objets() -> void:
	if om_objets == null or not om_objets.has_method("ajouter"):
		return
	var me = self
	var bx: Basis = _xf().basis
	for o in _attente_objets:
		var d: Dictionary = {"id": "secret_" + str(o[0]), "a": monde(o[1]), "portee": float(o[4]), "prio": float(o[5]), "verbe": o[2], "call": o[3]}
		if (o[6] as Callable).is_valid():
			d["si"] = o[6]
		om_objets.ajouter(d)
	# Ermengarde : devant le rayonnage (côté Bibliothèque), et dans le passage (côté Scriptorium)
	var bp: Vector3 = BIB_PORTE + Vector3(0, 0, 2.05)
	om_objets.ajouter({"id": "secret_rayon", "a": monde(bp + Vector3(-0.1, 0, 0)), "b": monde(bp + Vector3(0.6, 0, 0)), "face": bx * Vector3(0, 0, 1), "portee": 1.15, "prio": 1.5,
		"verbe": func(): return me._verbe_porte("ermengarde"), "call": func(): me.actionner("ermengarde")})
	om_objets.ajouter({"id": "secret_rayon_dedans", "a": monde(BIB_PORTE + Vector3(0, 0, -0.6)), "face": bx * Vector3(0, 0, -1), "portee": 1.1, "prio": 1.5,
		"verbe": func(): return "refermer le rayonnage" if me.ouvert("ermengarde") else "pousser le rayonnage",
		"call": func(): me.actionner("ermengarde")})
	# Gaucelin : devant la panoplie (côté dortoir), et dans le couloir
	om_objets.ajouter({"id": "secret_panoplie", "a": monde(Vector3(DORTOIR_MUR_X + 0.75, ARMES_SOL, ARMES_COULOIR.z)), "face": bx * Vector3(1, 0, 0), "portee": 1.15, "prio": 1.5,
		"verbe": func(): return me._verbe_porte("gaucelin"), "call": func(): me.actionner("gaucelin")})
	om_objets.ajouter({"id": "secret_panneau_dedans", "a": monde(Vector3(DORTOIR_MUR_X - 1.1, ARMES_SOL, ARMES_COULOIR.z)), "face": bx * Vector3(-1, 0, 0), "portee": 0.9, "prio": 1.5,
		"verbe": func(): return "refermer le passage" if me.ouvert("gaucelin") else "pousser le panneau de pierre",
		"call": func(): me.actionner("gaucelin")})
	# Aubin : la molette, sous la vitrine de l'astrolabe de poche (Salle des Reliques)
	om_objets.ajouter({"id": "secret_molette", "a": monde(_molette_p()), "face": bx * -_d(250.0), "portee": 1.1, "prio": 2.0,
		"si": func(): return bool(me.st().get("molette", false)) and not me.trouve("aubin"),
		"verbe": "tourner la petite molette sous la vitrine", "call": func(): me.actionner("aubin")})
	# Mélisende : l'étoile gravée sur la dernière marche
	om_objets.ajouter({"id": "secret_etoile_gravee", "a": monde(etoile_gravee.position - Vector3(0, 0.0, 0)), "portee": 0.9, "prio": 2.0,
		"si": func(): return not me.trouve("melisende"),
		"verbe": "poser la main sur l'étoile gravée", "call": func(): me.actionner("melisende")})
	# les sceaux
	for id in IDS:
		var sid: String = str(id)
		var sp: Vector3 = (sceaux_n[sid] as Node3D).position
		var sol: Vector3 = Vector3(sp.x, _sol_sceau(sid), sp.z)
		om_objets.ajouter({"id": "secret_sceau_" + sid, "a": monde(sol), "portee": 1.3, "prio": 2.5,
			"si": func(): return not me.a_sceau(sid),
			"verbe": "prendre " + str(SCEAUX[sid]).split(" (")[0], "call": func(): me.prendre_sceau(sid)})
	# la Couronne des Fondateurs : les quatre sceaux
	om_objets.ajouter({"id": "secret_couronne", "a": monde(GROSSE + Vector3(0, VIS_E2, 0)), "portee": 2.3, "rmin": 0.4, "prio": 2.0,
		"si": func(): return me.nb_sceaux() >= 1 and not me.fini(),
		"verbe": "regarder la Couronne des Fondateurs", "call": func(): me._dire(COURONNE_ENIGME, 10.0)})


func _sol_sceau(id: String) -> float:
	match id:
		"ermengarde":
			return BIB_TOUR.y
		"gaucelin":
			return ARMES_SOL
		"aubin":
			return ATELIER_Y
		"melisende":
			return ETOILE_Y
	return 0.0


## La vitrine de l'astrolabe de poche (la sixième, à 250°) : où l'on se tient devant elle
func _molette_p() -> Vector3:
	var dv: Vector3 = _d(250.0)
	return GROSSE + dv * (4.9 - 0.85) + Vector3(0, VIS_E2, 0)


func _verbe_porte(id: String) -> String:
	if ouvert(id):
		return "refermer le rayonnage" if id == "ermengarde" else "refermer le passage"
	if id == "ermengarde":
		return "tirer le registre rouge qui dépasse"
	return "tirer l'épée de la panoplie"


# =================================================================== les actions

## Ouvrir (ou refermer) le passage d'un fondateur ; la première fois : le secret est trouvé
func actionner(id: String) -> void:
	if _anim.has(id):
		return
	var s: Dictionary = st()
	var o: Dictionary = s["ouverts"]
	var premier: bool = not trouve(id)
	if (id == "aubin" or id == "melisende") and not premier:
		return
	var vers: bool = not bool(o.get(id, false))
	o[id] = vers
	if premier:
		(s["trouves"] as Array).append(id)
	_anim[id] = {"t": 0.0, "vers": vers, "duree": {"ermengarde": 2.6, "gaucelin": 2.8, "aubin": 6.5, "melisende": 6.0}[id]}
	match id:
		"ermengarde":
			_sfx("pierre_glisse", monde(BIB_PORTE))
			if premier:
				_dire("Tu tires le registre rouge… clic ! Quelque chose se décroche derrière les livres. Le rayonnage pivote lentement sur une charnière cachée : derrière, un passage voûté s'enfonce dans le mur.", 9.0)
		"gaucelin":
			_sfx("porte", monde(Vector3(DORTOIR_MUR_X, ARMES_SOL + 1.0, ARMES_COULOIR.z)))
			_sfx("pierre_glisse", monde(Vector3(DORTOIR_MUR_X, ARMES_SOL + 1.0, ARMES_COULOIR.z)))
			if premier:
				_dire("L'épée bascule comme un levier. Un grondement : le panneau de pierre recule, puis glisse dans le mur. Un étroit couloir s'enfonce dans l'épaisseur de la muraille, vers la tour d'angle.", 9.0)
		"aubin":
			_sfx("cliquet_roue", monde(_molette_p()))
			_sfx("rouage", monde(_molette_p()))
			_dire("Tu tournes la molette : tic, tic, tic… L'astrolabe de poche se met à tourner à l'envers. Quelque part dans l'escalier à vis, un long grondement de pierre : la rambarde du dernier palier s'enfonce, et des marches sortent une à une de la muraille, vers le haut.", 10.0)
		"melisende":
			_sfx("sort_lumiere", monde(etoile_gravee.position))
			_sfx("cristal_chante", monde(etoile_gravee.position))
			_dire("Sous ta main, l'étoile s'allume. Puis, une à une, des marches de lumière se posent dans le vide et deviennent de pierre ; elles montent le long du mur, et le plafond étoilé s'ouvre comme un rideau de nuit. La cent vingt et unième marche existe, maintenant.", 10.0)
	if premier:
		var n: int = nb_trouves()
		_sfx("ui_quete")
		get_tree().create_timer(4.0).timeout.connect(func(): _dire("★ Passage secret trouvé : %s (%d / 4)." % [PIECES[id], n], 6.0))


func _lire_registre() -> void:
	_sfx("carte", monde(BIB_TOUR))
	var s: Dictionary = st()
	var i: int = int(s.get("registre", 0))
	s["registre"] = i + 1
	var page: String = str(REGISTRE[i % REGISTRE.size()])
	_dire(page + "  (Page %d sur %d.)" % [i % REGISTRE.size() + 1, REGISTRE.size()], 11.0)


func _lire_journal() -> void:
	_sfx("carte", monde(SORT + Vector3(0, ETOILE_Y, 0)))
	var s: Dictionary = st()
	var i: int = int(s.get("journal", 0))
	s["journal"] = i + 1
	_dire(str(JOURNAL[i % JOURNAL.size()]), 10.0)


func prendre_sceau(id: String) -> void:
	if a_sceau(id):
		return
	(st()["sceaux"] as Array).append(id)
	(sceaux_n[id] as Node3D).visible = false
	_sfx("coffre_pieces")
	var inv: Node = _inv()
	if inv != null:
		inv.add("piece_or", 2)
	var n: int = nb_sceaux()
	# (v20) sous le sceau, une phrase gravée (fondateurs_ombrelac.gd : l'énigme de l'ordre des sceaux)
	var gr: String = (" " + str(fondateurs.gravure(id))) if fondateurs != null and fondateurs.has_method("gravure") else ""
	_dire("Tu prends %s. (%d sceau%s sur 4%s) Deux pièces d'or l'accompagnent.%s" % [SCEAUX[id], n, "x" if n > 1 else "", " : il est temps d'aller voir la Couronne des Fondateurs, dans la Salle des Reliques." if n >= 4 else "", gr], 11.0)


## Les quatre sceaux au pied de la Couronne : elle s'arrête, les fondateurs parlent, la récompense
func couronne() -> void:
	if fini() or nb_sceaux() < 4:
		return
	st()["fini"] = true
	if grosse != null:
		grosse.set("arret_couronne", 6.0)
	_sfx("cristal_chante", monde(GROSSE + Vector3(0, VIS_E2 + 2.0, 0)))
	_sfx("ui_quete")
	var inv: Node = _inv()
	var gains: Array = []
	for r in RECOMPENSE:
		if inv != null:
			inv.add(str(r[0]), int(r[1]))
		gains.append("%d %s" % [int(r[1]), str(r[0])])
	_dire(COURONNE_FIN + " (Douze pièces d'or, deux élixirs d'étoile, un éclat de lune.)", 14.0)


## La porte (ou l'escalier) à l'état « ouvert » f (0 : fermé, 1 : ouvert) : la place, les collisions
func _poser_porte(id: String, f: float) -> void:
	match id:
		"ermengarde":
			if rayon != null:
				var g: float = smoothstep(0.25, 1.0, f)
				rayon.transform = rayon_xf0 * Transform3D(Basis(Vector3.UP, -deg_to_rad(92.0) * g), Vector3.ZERO)
				registre_rouge.rotation = Vector3(0, 0, 0)
				registre_rouge.position = Vector3(-0.12 * smoothstep(0.0, 0.25, f) * (1.0 if f < 0.999 or true else 0.0), 1.62, RAYON_L * 0.62)
		"gaucelin":
			var g1: float = smoothstep(0.15, 0.4, f)
			var g2: float = smoothstep(0.4, 1.0, f)
			panneau.position = panneau_p0 + Vector3(-0.28 * g1, 0, -(ARMES_COULOIR_L + 0.2) * g2)
			epee.rotation = Vector3(-0.5 * smoothstep(0.0, 0.15, f), 0, 0)
		"aubin":
			for j in range(marches_aubin.size()):
				var g3: float = clampf(f * AUBIN_N * 1.35 / AUBIN_N * (AUBIN_N + 8.0) - j, 0.0, 1.0) if f < 1.0 else 1.0
				var nd: Node3D = marches_aubin[j]
				nd.scale = Vector3(maxf(g3, 0.001), 1.0, 1.0)
				nd.visible = g3 > 0.002
				(col_aubin[j] as CollisionShape3D).disabled = g3 < 0.999
			if rambarde != null:
				var g4: float = smoothstep(0.0, 0.15, f)
				rambarde.position = rambarde_p0 - Vector3(0, 1.35 * g4, 0)
				rambarde.visible = g4 < 0.999
				for cs in rambarde.find_children("*", "CollisionShape3D", true, false):
					(cs as CollisionShape3D).disabled = g4 > 0.5
			for i in range(trappe.size()):
				var g5: float = smoothstep(0.75, 1.0, f)
				(trappe[i] as Node3D).rotation = Vector3(0, 0, (1.0 if i == 0 else -1.0) * -deg_to_rad(100.0) * g5)
			if lum_aubin != null:
				lum_aubin.light_energy = 0.8 * f
		"melisende":
			for j in range(marches_etoile.size()):
				var g6: float = clampf(f * (ETOILE_N + 6.0) - j, 0.0, 1.0) if f < 1.0 else 1.0
				var nd2: Node3D = marches_etoile[j]
				nd2.scale = Vector3.ONE * maxf(g6, 0.001)
				nd2.visible = g6 > 0.002
				(col_etoile[j * 2] as CollisionShape3D).disabled = g6 < 0.999
				(col_etoile[j * 2 + 1] as CollisionShape3D).disabled = g6 < 0.999
			if couvercle != null:
				var g7: float = smoothstep(0.55, 0.85, f)
				couvercle.visible = g7 < 0.999
				couvercle.position = Vector3(0, -0.3 * g7, 0)
				couvercle.scale = Vector3(1.0, 1.0, 1.0)
			etoile_gravee.scale = Vector3.ONE * (1.0 + 0.5 * sin(f * PI))


## Tout remettre comme l'état le dit (au chargement, à la construction)
func appliquer() -> void:
	_anim.clear()
	for id in IDS:
		var f: float = 1.0 if ouvert(str(id)) else 0.0
		if str(id) == "aubin" or str(id) == "melisende":
			f = 1.0 if trouve(str(id)) else 0.0
		_poser_porte(str(id), f)
		if sceaux_n.has(id):
			(sceaux_n[id] as Node3D).visible = not a_sceau(str(id))


func apres_chargement() -> void:
	appliquer()


# =================================================================== les indices (les portraits, la vitrine)

## (objets_ombrelac.gd) Avant l'objet : vrai si on s'en est chargé
func intercepte(o: Dictionary) -> bool:
	match str(o.get("sorte", "")):
		"portrait":
			var n: int = int(o.get("portrait", 0))
			if not INDICES.has(n):
				return false
			var r: Array = T.RECTEURS[n % T.RECTEURS.size()]
			var ind: Array = INDICES[n]
			var suite: String = str(ind[1]) if not trouve(str(ind[0])) else "(Tu as trouvé son passage secret : %s.)" % PIECES[ind[0]]
			var vus: Array = om_objets.call("_liste", "portraits") if om_objets != null else []
			if not vus.has(n):
				vus.append(n)
			_dire("%s. %s %s" % [r[0], r[1], suite], 11.0)
			return true
		"relique":
			if int(o.get("relique", -1)) != 5:
				return false
			var rq: Array = T.RELIQUES[5 % T.RELIQUES.size()]
			_sfx("cristal_chante")
			var dejavu: bool = bool(st().get("molette", false))
			st()["molette"] = true
			var suite2: String = "" if trouve("aubin") else (" Sous la vitrine, une petite molette de laiton, gravée d'une étoile. Elle a l'air de pouvoir tourner." if not dejavu else " La petite molette, sous la vitrine, attend toujours.")
			_dire("%s. %s%s" % [rq[0], rq[1], suite2], 10.0)
			return true
	return false


## (quetes_ombrelac.gd) Les sujets ★ de Dame Reliure
func sujets(npc: Node) -> Array:
	var out: Array = []
	if str(npc.profile.get("id", "")) != "reliure_om":
		return out
	if not bool(st().get("rumeur", false)) and nb_trouves() < 4:
		out.append({"id": "q56:service:oms_rumeur", "label": "★ L'Académie a-t-elle des passages secrets ?"})
	elif nb_trouves() > 0 and nb_trouves() < 4:
		out.append({"id": "q56:service:oms_encore", "label": "★ J'ai trouvé un passage secret !"})
	return out


func choisir(_npc: Node, quoi: String) -> Dictionary:
	match quoi:
		"rumeur":
			st()["rumeur"] = true
			return {"texte": "Des passages secrets ? Chut… Pas si fort. On raconte que chacun des quatre fondateurs s'est gardé une pièce à lui, quelque part dans le château. Ermengarde la Scribe tenait un registre secret, et l'on dit que ses registres ne tiennent jamais droit. Si j'étais vous, je regarderais au dos des portraits du Bureau du Recteur. Mais je ne vous ai rien dit. Je range des livres. … Tiens, c'est drôle : la préfète Ombeline m'a posé les mêmes questions cette semaine. Elle avait l'air bien soucieuse.", "geste": "parle"}
		"encore":
			return {"texte": "Déjà %d ? Ermengarde serait fière de vous. Moi, je n'ai jamais rien trouvé : je n'ose pas tirer les livres, de peur de les abîmer." % nb_trouves(), "geste": "parle"}
	return {}


# =================================================================== chaque image

func _process(delta: float) -> void:
	super._process(delta)
	_tt += delta
	for id in _anim.keys():
		var a: Dictionary = _anim[id]
		a["t"] = float(a["t"]) + delta
		var f: float = clampf(float(a["t"]) / float(a["duree"]), 0.0, 1.0)
		_poser_porte(str(id), f if bool(a["vers"]) else 1.0 - f)
		if f >= 1.0:
			_anim.erase(id)
	if etoile != null and etoile.is_visible_in_tree():
		etoile.rotation = Vector3(0, _tt * 0.4, 0)
		etoile.position.y = SORT.y + ETOILE_Y + 3.1 + 0.12 * sin(_tt * 0.9)
		for b in bougies_etoile:
			var ang: float = float(b[1]) + _tt * 0.15
			(b[0] as Node3D).position = SORT + Vector3(cos(ang) * 1.9, ETOILE_Y + float(b[2]) + 0.08 * sin(_tt * 1.3 + float(b[1]) * 3.0), sin(ang) * 1.9)
	if meule != null:
		meule.rotate_object_local(Vector3.UP, delta * 1.5)
	for l in lentilles:
		(l[0] as Node3D).rotation = Vector3(0, float(l[1]) + 0.4 * sin(_tt * 0.3 + float(l[1])), 0)
