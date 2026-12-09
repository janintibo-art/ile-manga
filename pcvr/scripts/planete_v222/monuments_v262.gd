extends Node3D
## V262 : les monuments de Haute-Gelée, la capitale des Blobs (le chantier « un royaume digne d'un grand
## peuple » : V261 les quartiers, V262 les monuments). En marbre blanc, or et bleu roi, sur la grande île :
##  - l'avenue des Processions : l'avenue du sud (de la place au cercle de lumière) devient une voie royale,
##    un tapis bleu bordé d'or, des bordures de marbre, quatorze statues d'or des rois Gloup sur leurs socles,
##    des mâts à bannières, et au bout, l'Arche des Quatorze ;
##  - l'Opéra de la Gelée (à l'est de l'avenue) : une rotonde blanche à pilastres bleus, un dôme bleu roi à
##    côtes d'or coiffé d'une couronne de gelée, un portique de six colonnes ; dedans, la salle : le parterre
##    (des bancs de velours bleu en arcs), deux rangs de loges, la scène (un rideau bleu et or, un décor
##    peint), le grand lustre de gelée ;
##  - le musée de la dynastie (à l'ouest de l'avenue) : une galerie blanche à portique, un petit dôme ;
##    dedans, les quatorze portraits des rois (les originaux), quatre vitrines, la statue de Gloup Ier et la
##    Grande Toile de Fondant, en deux morceaux, de part et d'autre de la porte ;
##  - l'Académie royale (à l'ouest, vers le bord) : un portique à sphère armillaire ; dedans, le vestibule, la
##    bibliothèque (la salle de lecture, la carte d'Ysmara) et la salle de cours (le tableau noir) ; derrière,
##    l'observatoire : une tour blanche, une rampe en spirale qu'on monte à pied, la terrasse, la coupole et
##    sa grande lunette.
## Ce qui ne bouge pas va dans les maillages de l'île (ile_blobs.gd : un par matière et par morceau : la clé
## « matière|morceau »). Les collisions vont dans le corps de l'île. Les habitants y ont leurs chemins et
## leurs places ; les plaques, les vitrines, la lunette se lisent (blobs.gd).

const Outils = preload("res://scripts/planete_v222/rover.gd")
const Blob = preload("res://scripts/pnj/pnj_blob_v257.gd")

const BLANC := Color(0.97, 0.95, 1.0)
const CREME := Color(0.97, 0.92, 0.84)
const OR := Color(1.0, 0.8, 0.3)
const BLEU := Color(0.16, 0.22, 0.68)
const BLEU_NUIT := Color(0.07, 0.09, 0.28)
const VELOURS := Color(0.12, 0.16, 0.52)
const PIERRE := Color(0.9, 0.88, 0.95)

## Où sont les monuments (en m depuis le milieu de la place : x vers l'est, z vers le sud).
const OPERA_XZ := Vector2(34.0, 98.0)
const MUSEE_XZ := Vector2(-29.0, 97.0)
const ACAD_A := 2.75                 # l'Académie : l'angle (vers l'ouest-sud-ouest) et le rayon
const ACAD_R := 96.0
const TOUR_RECUL := 24.0             # l'observatoire, derrière l'Académie (vers le bord)
const AVENUE_Z0 := 47.0
const AVENUE_Z1 := 118.0
const ARCHE_Z := 116.5
## L'Opéra : la rotonde (rayon de dehors, épaisseur, hauteur du mur), la scène (le bord, la hauteur).
const R_OP := 14.0
const MUR_OP := 0.7
const H_OP := 12.0
const DOME_OP := 8.0
const SCENE_Z := -5.4
const SCENE_H := 1.2
## Le musée : demi-longueur, demi-profondeur, hauteur.
const L_MU := 14.0
const D_MU := 8.0
const H_MU := 9.0
## L'Académie : demi-longueur, demi-profondeur, hauteur ; la cloison entre le vestibule et les salles.
const L_AC := 13.0
const D_AC := 7.0
const H_AC := 9.5
const CLOISON := 3.0
## L'observatoire : le rayon de la tour, sa hauteur, la rampe (dedans, dehors), ses tours, ses morceaux.
const R_TOUR := 5.0
const H_TOUR := 13.0
const RAMPE_IN := 5.05
const RAMPE_OUT := 7.3
const RAMPE_TOURS := 1.75
const RAMPE_N := 49
const R_COUPOLE := 3.4
## Les quatorze rois, dans l'ordre (le nom sur le socle de la statue, sous le portrait).
const ROIS := ["Gloup Ier, le Fondateur", "Gloup II, l'Architecte", "Gloup III, le Gourmand", "Gloup IV, le Navigateur",
	"Gloup V, le Sage", "Gloup VI, le Bref", "Gloup VII, le Distrait", "Gloup VIII, le Danseur", "Gloup IX, l'Astronome",
	"Gloup X, le Grand", "Gloup XI, l'Immobile", "Gloup XII, le Prudent", "Gloup XIII, qui ne voulait pas", "Sa Majesté Gloup XIV"]
## Leurs couleurs (les portraits, la Grande Toile) et ce qu'ils portent sur la tête (les statues).
const ROIS_COULEURS := [Color(0.45, 0.7, 1.0), Color(0.95, 0.75, 0.4), Color(1.0, 0.55, 0.65), Color(0.4, 0.85, 0.8),
	Color(0.75, 0.62, 1.0), Color(1.0, 0.68, 0.3), Color(1.0, 0.6, 0.3), Color(0.95, 0.5, 0.85), Color(0.5, 0.6, 1.0),
	Color(0.55, 0.9, 0.5), Color(0.6, 0.9, 0.55), Color(0.85, 0.85, 0.95), Color(0.95, 0.55, 0.8), Color(0.98, 0.82, 0.45)]
const ROIS_COIFFES := ["couronne", "compas", "toque", "bicorne", "tiare", "couronne", "couronne", "plume", "lunette",
	"haute", "couronne", "casque", "chapeau", "couronne"]

var ile: Node3D
var opera := Vector3.ZERO            # le milieu de la rotonde (sur l'herbe)
var f_op := Vector3(-1, 0, 0)        # vers où regarde sa façade (vers l'avenue)
var musee := Vector3.ZERO
var f_mu := Vector3(1, 0, 0)
var academie := Vector3.ZERO
var f_ac := Vector3.ZERO
var tour := Vector3.ZERO             # le pied de l'observatoire (son axe)
var arche := Vector3.ZERO            # le milieu de l'Arche des Quatorze (au sol)
## Ce qui se lit ou se regarde (blobs.gd en fait des interactions) : [où l'on se tient, numéro].
var statues: Array = []
var portraits: Array = []
var vitrines: Array = []
var toiles: Array = []               # la Grande Toile : ses deux morceaux
var livres: Array = []               # les rayonnages de la bibliothèque
var scene := Vector3.ZERO            # devant la scène de l'Opéra
var lunette := Vector3.ZERO          # l'oculaire de la grande lunette
var tableau := Vector3.ZERO          # le tableau noir
var carte := Vector3.ZERO            # la carte d'Ysmara
var rampe_haut := Vector3.ZERO       # le haut de la rampe de l'observatoire (sur la terrasse)
var _psi0: float = 0.0               # l'angle où commence la rampe
var _cle: String = ""                # le morceau qu'on construit (la clé des maillages)
var _o := Vector3.ZERO               # le repère du monument qu'on construit : l'origine, devant, à droite
var _f := Vector3(0, 0, 1)
var _r := Vector3(1, 0, 0)
var _rng := RandomNumberGenerator.new()


# =================================================================== la géométrie (connue dès le début)

func preparer(i: Node3D) -> void:
	ile = i
	name = "Monuments_v262"
	_rng.seed = 2620
	opera = ile.W(OPERA_XZ.x, OPERA_XZ.y)
	musee = ile.W(MUSEE_XZ.x, MUSEE_XZ.y)
	academie = ile.A(ACAD_A, ACAD_R)
	f_ac = Vector3(-cos(ACAD_A), 0.0, -sin(ACAD_A)).normalized()
	tour = academie - f_ac * TOUR_RECUL
	arche = ile.W(0.0, ARCHE_Z)
	_psi0 = PI * 0.5
	rampe_haut = _rampe_point(1.0, (RAMPE_IN + RAMPE_OUT) * 0.5)


## « p » dans le repère d'un monument (x : à sa droite, y : devant lui).
static func _local(p: Vector3, o: Vector3, f: Vector3) -> Vector2:
	var r := Vector3(f.z, 0.0, -f.x)
	var d: Vector3 = p - o
	return Vector2(d.dot(r), d.dot(f))


## Ce point de la grande île est-il hors des monuments (pour les arbres, les fleurs, les mares) ?
func libre_ile(p: Vector3, marge: float) -> bool:
	var dx: float = p.x - ile.centre.x
	var dz: float = p.z - ile.centre.z
	if absf(dx) < 10.5 + marge and dz > AVENUE_Z0 - 3.0 - marge and dz < AVENUE_Z1 + 2.0 + marge:
		return false
	var lo: Vector2 = _local(p, opera, f_op)
	if lo.length() < R_OP + 1.5 + marge or (absf(lo.x) < 10.0 + marge and lo.y > 0.0 and lo.y < R_OP + 10.0 + marge):
		return false
	var lm: Vector2 = _local(p, musee, f_mu)
	if absf(lm.x) < L_MU + 2.0 + marge and lm.y > -D_MU - 2.0 - marge and lm.y < D_MU + 9.0 + marge:
		return false
	var la: Vector2 = _local(p, academie, f_ac)
	if absf(la.x) < L_AC + 2.0 + marge and la.y > -D_AC - 2.0 - marge and la.y < D_AC + 8.0 + marge:
		return false
	if absf(la.x) < 3.0 + marge and la.y < -D_AC and la.y > -TOUR_RECUL:
		return false
	if absf(la.x) < 2.5 + marge and la.y > 0.0 and la.y < ACAD_R - 46.0:
		return false
	return Vector2(p.x - tour.x, p.z - tour.z).length() > RAMPE_OUT + 2.5 + marge


## Dans la rotonde de l'Opéra ?
func dans_opera(p: Vector3) -> bool:
	return Vector2(p.x - opera.x, p.z - opera.z).length() < R_OP - MUR_OP and p.y > opera.y - 2.0 and p.y < opera.y + H_OP + DOME_OP


func dans_musee(p: Vector3) -> bool:
	var lm: Vector2 = _local(p, musee, f_mu)
	return absf(lm.x) < L_MU - 0.5 and absf(lm.y) < D_MU - 0.5 and p.y > musee.y - 2.0 and p.y < musee.y + H_MU


func dans_academie(p: Vector3) -> bool:
	var la: Vector2 = _local(p, academie, f_ac)
	return absf(la.x) < L_AC - 0.5 and absf(la.y) < D_AC - 0.5 and p.y > academie.y - 2.0 and p.y < academie.y + H_AC


func sur_observatoire(p: Vector3) -> bool:
	return Vector2(p.x - tour.x, p.z - tour.z).length() < RAMPE_OUT + 1.0 and p.y > tour.y - 2.0 and p.y < tour.y + H_TOUR + 8.0


func sur_avenue(p: Vector3) -> bool:
	var dz: float = p.z - ile.centre.z
	return absf(p.x - ile.centre.x) < 10.0 and dz > AVENUE_Z0 - 1.0 and dz < AVENUE_Z1 and absf(p.y - ile.centre.y) < 20.0


## « hg_opera », « hg_musee », « hg_academie », « hg_observatoire », « hg_avenue », ou "".
func zone_at(p: Vector3) -> String:
	if sur_observatoire(p):
		return "hg_observatoire"
	if dans_opera(p):
		return "hg_opera"
	if dans_musee(p):
		return "hg_musee"
	if dans_academie(p):
		return "hg_academie"
	if sur_avenue(p):
		return "hg_avenue"
	return ""


# =================================================================== les petits outils (dans le repère du monument)

func _cadre(o: Vector3, f: Vector3) -> void:
	_o = o
	_f = Vector3(f.x, 0.0, f.z).normalized()
	_r = Vector3(_f.z, 0.0, -_f.x)


## Un point du monument : x à droite, y en haut, z devant (m).
func M(x: float, y: float, z: float) -> Vector3:
	return _o + _r * x + Vector3.UP * y + _f * z


func _tour_f() -> float:
	return atan2(_f.x, _f.z)


func _k(cle: String) -> String:
	return cle + "|" + _cle


## Une boîte droite dans le repère du monument (c : son milieu).
func _bl(cle: String, x: float, y: float, z: float, sx: float, sy: float, sz: float, col: Color) -> void:
	ile._boite(_k(cle), M(x, y, z), Vector3(sx, sy, sz), col, _tour_f())


func _bl_col(x: float, y: float, z: float, sx: float, sy: float, sz: float) -> void:
	ile._collision_boite(M(x, y, z), Vector3(sx, sy, sz), _tour_f())


## Une boîte tournée comme on veut (une base quelconque), au point « c » (monde).
func _boite_b(cle: String, c: Vector3, t: Vector3, col: Color, b: Basis) -> void:
	var st: SurfaceTool = ile._outil(_k(cle))
	st.set_color(col)
	Outils.boite(st, c, t, b)


func _tube(cle: String, a: Vector3, b: Vector3, r0: float, r1: float, col: Color, n: int = 8) -> void:
	ile._tube(_k(cle), a, b, r0, r1, col, n)


func _boule(cle: String, c: Vector3, s: Vector3, col: Color, n: int = 8) -> void:
	ile._boule(_k(cle), c, s, col, n)


func _rond(cle: String, c: Vector3, n: Vector3, r: float, col: Color, etire: float = 1.0) -> void:
	ile._rond(_k(cle), c, n, r, col, etire)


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


## Une surface de révolution autour de l'axe vertical en « c » : le profil [Vector2(rayon, hauteur)], de bas
## en haut. (Au sommet, un rayon nul : un seul triangle par côté.)
func _revolution(cle: String, c: Vector3, profil: Array, col: Color, n: int = 24) -> void:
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
			elif p0.x < 0.001:
				for v2 in [q00, q10, q11]:
					st.add_vertex(v2)
			else:
				for v3 in [q00, q10, q01, q01, q10, q11]:
					st.add_vertex(v3)


## Un dôme : un quart d'ellipse (rayon R au bas, hauteur h), « k » anneaux.
static func _profil_dome(R: float, h: float, k: int = 10) -> Array:
	var pr: Array = []
	for i in range(k + 1):
		var t: float = float(i) / k
		pr.append(Vector2(R * cos(t * PI * 0.5), h * sin(t * PI * 0.5)))
	return pr


## Une goutte (la forme des Blobs) de rayon R et de hauteur H.
static func _profil_goutte(R: float, H: float) -> Array:
	var pr: Array = []
	for i in range(13):
		var t: float = float(i) / 12.0
		pr.append(Vector2(Blob.rayon_goutte(t) * R, t * H))
	return pr


## Un cercle de tubes à plat.
func _cercle(cle: String, c: Vector3, r: float, ep: float, col: Color, n: int = 24) -> void:
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		_tube(cle, c + Vector3(cos(a0) * r, 0, sin(a0) * r), c + Vector3(cos(a1) * r, 0, sin(a1) * r), ep, ep, col, 5)


## Un cercle de tubes debout, dans le plan (u, v).
func _cercle_debout(cle: String, c: Vector3, u: Vector3, v: Vector3, r: float, ep: float, col: Color, n: int = 20) -> void:
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		_tube(cle, c + (u * cos(a0) + v * sin(a0)) * r, c + (u * cos(a1) + v * sin(a1)) * r, ep, ep, col, 5)


## Une couronne d'or : un anneau, cinq pointes, des pierres.
func _couronne(c: Vector3, r: float) -> void:
	_cercle("or", c, r, r * 0.12, OR, 14)
	for k in range(5):
		var a: float = TAU * k / 5.0
		var p: Vector3 = c + Vector3(cos(a) * r, 0, sin(a) * r)
		_tube("or", p, p + Vector3(0, r * 0.9, 0), r * 0.14, r * 0.03, OR, 5)
		_boule("ampoule", p + Vector3(0, r * 0.95, 0), Vector3.ONE * r * 0.13, Color(1.0, 0.9, 0.6), 6)


func _lumiere(p: Vector3, col: Color, portee: float, force: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = col
	l.omni_range = portee
	l.light_energy = force
	l.shadow_enabled = false
	l.distance_fade_enabled = true
	l.distance_fade_begin = 45.0
	l.distance_fade_length = 10.0
	add_child(l)
	l.position = p
	return l


## Un prisme de collision : un polygone convexe (x, z dans le repère du monument), de y0 à y1.
func _prisme(poly: Array, y0: float, y1: float) -> void:
	var pts := PackedVector3Array()
	for v in poly:
		pts.append(M((v as Vector2).x, y0, (v as Vector2).y))
		pts.append(M((v as Vector2).x, y1, (v as Vector2).y))
	var cs := CollisionShape3D.new()
	var sh := ConvexPolygonShape3D.new()
	sh.points = pts
	cs.shape = sh
	ile._corps.add_child(cs)


## Un prisme de collision de points quelconques (monde).
func _prisme_pts(pts_monde: Array) -> void:
	var pts := PackedVector3Array()
	for v in pts_monde:
		pts.append(v)
	var cs := CollisionShape3D.new()
	var sh := ConvexPolygonShape3D.new()
	sh.points = pts
	cs.shape = sh
	ile._corps.add_child(cs)


## Un point du graphe (le chemin des habitants), à sa hauteur.
func _pt(nom: String, p: Vector3) -> String:
	return ile._pt(nom, Vector3(p.x, p.y + 0.05, p.z))


## Une place d'habitant (à sa hauteur : la scène, la terrasse de l'observatoire).
func _spot(nom: String, pos: Vector3, face: Vector3, pose: String, noeud: String) -> void:
	face.y = 0.0
	var ici: String = ile._pt("s_" + nom, Vector3(pos.x, pos.y + 0.05, pos.z))
	ile._link(ici, noeud)
	ile.spots[nom] = {"pos": pos, "face": face.normalized() if face.length() > 0.01 else Vector3(0, 0, 1), "pose": pose, "node": ici}


## Le point de l'avenue du sud le plus proche (av_s_0 … av_s_3).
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


## Une colonne de marbre (base, fût, chapiteau d'or) et sa collision.
func _colonne(p: Vector3, h: float, r: float) -> void:
	ile._boite(_k("pierre"), p + Vector3(0, 0.2, 0), Vector3(r * 2.4, 0.4, r * 2.4), PIERRE, _tour_f())
	_tube("marbre", p + Vector3(0, 0.4, 0), p + Vector3(0, h - 0.4, 0), r, r * 0.86, BLANC, 14)
	ile._boite(_k("or"), p + Vector3(0, h - 0.25, 0), Vector3(r * 2.5, 0.5, r * 2.5), OR, _tour_f())
	_cercle("or", p + Vector3(0, 0.45, 0), r * 1.02, 0.05, OR, 12)
	ile._collision_cylindre(p, r * 1.05, h)


## Un fronton : le triangle de devant (z = zf) et celui de derrière (z = zb), le toit en pente.
func _fronton(demi: float, y0: float, haut: float, zf: float, zb: float, col: Color) -> void:
	_tri("marbre", M(-demi, y0, zf), M(demi, y0, zf), M(0, y0 + haut, zf), col)
	_tri("marbre", M(-demi, y0, zb), M(demi, y0, zb), M(0, y0 + haut, zb), col)
	for s in [-1.0, 1.0]:
		_quad("marbre", M(s * demi, y0, zf), M(s * demi, y0, zb), M(0, y0 + haut, zf), M(0, y0 + haut, zb), col)
	# le cadre d'or du tympan
	var pente: float = atan2(haut, demi)
	var lg: float = sqrt(demi * demi + haut * haut)
	for s2 in [-1.0, 1.0]:
		var b: Basis = Basis(_f, -s2 * pente) * Basis(_r, Vector3.UP, _f)
		_boite_b("or", M(s2 * demi * 0.5, y0 + haut * 0.5 + 0.08, zf + 0.06), Vector3(lg, 0.18, 0.1), OR, b)
	_bl("or", 0, y0 + 0.08, zf + 0.06, demi * 2.0, 0.16, 0.1, OR)


## Une porte ouverte à deux battants (vers l'extérieur), dans un cadre d'or. « zp » : le plan du mur (devant).
func _porte(demi: float, h: float, zp: float, col: Color) -> void:
	for s in [-1.0, 1.0]:
		_bl("or", s * (demi + 0.12), h * 0.5, zp + 0.05, 0.24, h, 0.16, OR)
		# le battant tourne sur son gond, ouvert à 75° (vers dehors)
		var gond: Vector3 = M(s * demi, 0.0, zp + 0.1)
		var b: Basis = Basis(Vector3.UP, s * deg_to_rad(75.0)) * Basis(_r, Vector3.UP, _f)
		var dx: Vector3 = b * Vector3(-s * demi * 0.5, 0, 0)
		_boite_b("bois", gond + dx + Vector3(0, h * 0.5, 0), Vector3(demi, h, 0.1), col, b)
		_boite_b("or", gond + dx * 1.7 + Vector3(0, h * 0.48, 0) + b * Vector3(0, 0, 0.08), Vector3(0.08, 0.08, 0.08), OR, b)
	_bl("or", 0, h + 0.12, zp + 0.05, demi * 2.0 + 0.48, 0.24, 0.16, OR)


# =================================================================== l'avenue des Processions et l'Arche des Quatorze

func etape_avenue() -> void:
	_cle = "avenue"
	_cadre(ile.centre, Vector3(0, 0, 1))
	var z0: float = AVENUE_Z0
	var z1: float = AVENUE_Z1
	# le tapis bleu roi bordé d'or, les bordures de marbre
	ile._bande(_k("toile"), M(0, 0, z0), M(0, 0, z1), 2.4, BLEU, 0.045)
	for s in [-1.0, 1.0]:
		ile._bande(_k("or"), M(s * 1.27, 0, z0), M(s * 1.27, 0, z1), 0.14, OR, 0.05)
		ile._bande(_k("marbre"), M(s * 4.0, 0, z0 + 1.0), M(s * 4.0, 0, z1), 3.0, BLANC, 0.035)
		ile._bande(_k("or"), M(s * 5.55, 0, z0 + 1.0), M(s * 5.55, 0, z1), 0.1, OR, 0.04)
	# les quatorze rois : les impairs à l'est, les pairs à l'ouest, du premier (près de la place) au dernier
	for k in range(14):
		var s2: float = 1.0 if k % 2 == 0 else -1.0
		var z: float = 55.0 + 9.4 * floorf(k * 0.5)
		_statue(M(s2 * 7.6, 0, z), Vector3(-s2, 0, 0), k)
	# les mâts à bannières, à l'entrée de l'avenue
	for s3 in [-1.0, 1.0]:
		_mat_banniere(M(s3 * 7.6, 0, 49.5), Vector3(-s3, 0, 0))
	_arche()
	# deux places pour flâner devant les rois, une sous l'arche
	_spot("avenue_1", M(3.4, 0, 66.0), Vector3(1, 0, 0), "debout", _proche_avenue(M(0, 0, 66.0)))
	_spot("avenue_2", M(-3.4, 0, 84.8), Vector3(-1, 0, 0), "debout", _proche_avenue(M(0, 0, 84.8)))
	_spot("arche", M(2.6, 0, ARCHE_Z - 4.0), Vector3(0, 0, 1), "debout", _proche_avenue(M(0, 0, ARCHE_Z)))


## Une statue d'or d'un roi Gloup sur son socle de marbre, tournée vers l'avenue (« face »).
func _statue(p: Vector3, face: Vector3, k: int) -> void:
	var t: float = atan2(face.x, face.z)
	ile._boite(_k("pierre"), p + Vector3(0, 0.15, 0), Vector3(2.0, 0.3, 2.0), PIERRE, t)
	ile._boite(_k("marbre"), p + Vector3(0, 1.15, 0), Vector3(1.6, 1.7, 1.6), BLANC, t)
	ile._boite(_k("or"), p + Vector3(0, 2.08, 0), Vector3(1.8, 0.16, 1.8), OR, t)
	ile._boite(_k("or"), p + Vector3(0, 0.38, 0), Vector3(1.66, 0.1, 1.66), OR, t)
	# la plaque (son numéro), du côté de l'avenue
	ile._boite(_k("or"), p + face * 0.82 + Vector3(0, 1.35, 0), Vector3(0.9, 0.34, 0.05), OR, t)
	ile._collision_boite(p + Vector3(0, 1.1, 0), Vector3(1.6, 2.2, 1.6), t)
	# le roi : une goutte d'or, les yeux mi-clos, sa coiffe
	var base: Vector3 = p + Vector3(0, 2.16, 0)
	var R: float = 0.62 if k != 9 else 0.66
	var H: float = 1.35 if k != 9 else 1.85
	_revolution("or", base, _profil_goutte(R, H), OR, 16)
	var x: Vector3 = face.cross(Vector3.UP).normalized()
	for s in [-1.0, 1.0]:
		var oeil: Vector3 = base + Vector3(0, H * 0.6, 0) + face * (R * 0.82) + x * s * 0.2
		_boule("or", oeil, Vector3(0.11, 0.06, 0.05), OR, 6)
	_coiffe(base + Vector3(0, H * 0.93, 0), face, str(ROIS_COIFFES[k]), R)
	statues.append([p + face * 1.9, k])


## Ce qu'un roi porte sur la tête (les statues) : de l'or, sauf la plume.
func _coiffe(c: Vector3, face: Vector3, sorte: String, R: float) -> void:
	var x: Vector3 = face.cross(Vector3.UP).normalized()
	match sorte:
		"couronne":
			_couronne(c, R * 0.42)
		"compas":
			_couronne(c, R * 0.36)
			_tube("or", c + x * 0.35 + Vector3(0, 0.1, 0), c + x * 0.55 + face * 0.2 + Vector3(0, -0.9, 0), 0.03, 0.02, OR, 5)
		"toque":
			_tube("or", c, c + Vector3(0, 0.5, 0), R * 0.38, R * 0.48, OR, 12)
		"bicorne":
			ile._boite(_k("or"), c + Vector3(0, 0.14, 0), Vector3(R * 1.5, 0.28, 0.34), OR, atan2(face.x, face.z))
			_tube("or", c - x * R * 0.75 + Vector3(0, 0.12, 0), c + x * R * 0.75 + Vector3(0, 0.12, 0), 0.18, 0.18, OR, 8)
		"tiare":
			_tube("or", c, c + Vector3(0, 0.7, 0), R * 0.42, 0.03, OR, 10)
			for j in range(3):
				_cercle("or", c + Vector3(0, 0.12 + j * 0.2, 0), R * (0.4 - j * 0.1), 0.03, OR, 10)
		"plume":
			_couronne(c, R * 0.36)
			_tube("or", c + Vector3(0, 0.2, 0), c + Vector3(0, 0.75, 0) - face * 0.3, 0.07, 0.02, OR, 5)
			_boule("or", c + Vector3(0, 0.75, 0) - face * 0.32, Vector3(0.12, 0.22, 0.08), OR, 6)
		"lunette":
			_couronne(c, R * 0.36)
			_tube("or", c + x * 0.4 + Vector3(0, -0.2, 0), c + x * 0.75 + face * 0.25 + Vector3(0, 0.45, 0), 0.06, 0.09, OR, 8)
		"haute":
			_tube("or", c, c + Vector3(0, 0.25, 0), R * 0.42, R * 0.42, OR, 12)
			_couronne(c + Vector3(0, 0.25, 0), R * 0.42)
			_couronne(c + Vector3(0, 0.55, 0), R * 0.3)
		"casque":
			_revolution("or", c - Vector3(0, 0.08, 0), _profil_dome(R * 0.5, 0.42, 6), OR, 12)
			_tube("or", c + Vector3(0, 0.35, 0), c + Vector3(0, 0.7, 0), 0.04, 0.02, OR, 5)
		"chapeau":
			_tube("or", c, c + Vector3(0, 0.04, 0), R * 0.85, R * 0.85, OR, 14)
			_revolution("or", c + Vector3(0, 0.04, 0), _profil_dome(R * 0.45, 0.32, 6), OR, 12)


## Un mât à bannière (bleu roi, une goutte d'or brodée).
func _mat_banniere(p: Vector3, face: Vector3) -> void:
	_tube("or", p, p + Vector3(0, 9.0, 0), 0.1, 0.07, OR, 8)
	_boule("or", p + Vector3(0, 9.15, 0), Vector3.ONE * 0.2, OR, 8)
	ile._collision_cylindre(p, 0.14, 9.0)
	var t: float = atan2(face.x, face.z)
	var x: Vector3 = face.cross(Vector3.UP).normalized()
	_tube("or", p + Vector3(0, 8.4, 0) - x * 0.8, p + Vector3(0, 8.4, 0) + x * 0.8, 0.04, 0.04, OR, 5)
	ile._boite(_k("toile"), p + face * 0.12 + Vector3(0, 6.7, 0), Vector3(1.5, 3.3, 0.05), BLEU, t)
	ile._boite(_k("or"), p + face * 0.12 + Vector3(0, 5.0, 0), Vector3(1.5, 0.12, 0.06), OR, t)
	_rond("or", p + face * 0.16 + Vector3(0, 6.9, 0), face, 0.42, OR, 1.3)


## L'Arche des Quatorze : deux piliers, l'arc (la face pleine, l'intrados à caissons), l'attique, une grande
## goutte d'or au sommet, des bannières sur les piliers.
func _arche() -> void:
	var z: float = ARCHE_Z
	var ri: float = 5.8           # le rayon de l'arc
	var ya: float = 8.5           # la naissance de l'arc
	var yt: float = 15.6          # le haut de l'arc (le bas de l'attique)
	var ep: float = 1.3           # la demi-épaisseur
	for s in [-1.0, 1.0]:
		_bl("marbre", s * 7.0, yt * 0.5, z, 2.4, yt, ep * 2.0, BLANC)
		_bl("pierre", s * 7.0, 0.3, z, 2.8, 0.6, ep * 2.0 + 0.4, PIERRE)
		_bl("or", s * 7.0, ya - 0.15, z, 2.6, 0.3, ep * 2.0 + 0.2, OR)
		_bl_col(s * 7.0, yt * 0.5, z, 2.4, yt, ep * 2.0)
		for s2 in [-1.0, 1.0]:
			# une bannière sur chaque face du pilier
			_bl("toile", s * 7.0, 11.4, z + s2 * (ep + 0.04), 1.4, 4.4, 0.05, BLEU)
			_bl("or", s * 7.0, 9.25, z + s2 * (ep + 0.05), 1.45, 0.12, 0.06, OR)
			_rond("or", M(s * 7.0, 11.9, z + s2 * (ep + 0.08)), _f * s2, 0.38, OR, 1.3)
	# les faces de l'arc : entre le demi-cercle et le rectangle (de -ri à ri, de ya à yt)
	var angles: Array = []
	for i in range(25):
		angles.append(PI * float(i) / 24.0)
	var coin: float = atan2(yt - ya, ri)
	angles.append(coin)
	angles.append(PI - coin)
	angles.sort()
	for zf in [z - ep, z + ep]:
		for i2 in range(angles.size() - 1):
			var a0: float = angles[i2]
			var a1: float = angles[i2 + 1]
			_quad("marbre", M(cos(a0) * ri, ya + sin(a0) * ri, zf), M(cos(a1) * ri, ya + sin(a1) * ri, zf),
				_bord_rect(a0, ri, ya, yt, zf), _bord_rect(a1, ri, ya, yt, zf), BLANC)
	# l'intrados : bleu, des rosaces d'or
	for i3 in range(24):
		var b0: float = PI * float(i3) / 24.0
		var b1: float = PI * float(i3 + 1) / 24.0
		_quad("marbre", M(cos(b0) * ri, ya + sin(b0) * ri, z - ep), M(cos(b0) * ri, ya + sin(b0) * ri, z + ep),
			M(cos(b1) * ri, ya + sin(b1) * ri, z - ep), M(cos(b1) * ri, ya + sin(b1) * ri, z + ep), BLEU)
		if i3 % 2 == 1:
			for zz in [-0.6, 0.0, 0.6]:
				_boule("or", M(cos((b0 + b1) * 0.5) * (ri - 0.05), ya + sin((b0 + b1) * 0.5) * (ri - 0.05), z + zz), Vector3.ONE * 0.12, OR, 6)
	# la clé de voûte, l'archivolte d'or
	_bl("or", 0, ya + ri + 0.35, z, 0.9, 1.0, ep * 2.0 + 0.12, OR)
	for zf2 in [z - ep - 0.04, z + ep + 0.04]:
		for i4 in range(24):
			var c0: float = PI * float(i4) / 24.0
			var c1: float = PI * float(i4 + 1) / 24.0
			_tube("or", M(cos(c0) * (ri + 0.25), ya + sin(c0) * (ri + 0.25), zf2), M(cos(c1) * (ri + 0.25), ya + sin(c1) * (ri + 0.25), zf2), 0.09, 0.09, OR, 5)
	# l'attique, ses corniches, la bande d'or où l'inscription est gravée
	_bl("marbre", 0, yt + 1.3, z, 17.4, 2.6, ep * 2.0 + 0.4, BLANC)
	_bl("or", 0, yt + 0.1, z, 17.8, 0.2, ep * 2.0 + 0.6, OR)
	_bl("or", 0, yt + 2.7, z, 17.9, 0.22, ep * 2.0 + 0.7, OR)
	for s3 in [-1.0, 1.0]:
		_bl("or", 0, yt + 1.35, z + s3 * (ep + 0.22), 11.0, 0.62, 0.05, OR)
		_bl("toile", 0, yt + 1.35, z + s3 * (ep + 0.21), 11.6, 0.9, 0.04, BLEU)
	# au sommet, la grande goutte d'or, sur un socle
	_bl("marbre", 0, yt + 3.1, z, 3.2, 0.6, 2.6, BLANC)
	_revolution("or", M(0, yt + 3.4, z), _profil_goutte(1.25, 2.7), OR, 20)
	_couronne(M(0, yt + 3.4 + 2.55, z), 0.42)
	ile._lampe(M(0, ya + ri - 1.0, z), Color(1.0, 0.86, 0.6), 14.0)


## Le point du rectangle (de -ri à ri, de ya à yt) sur le rayon d'angle « a » parti de (0, ya).
func _bord_rect(a: float, ri: float, ya: float, yt: float, z: float) -> Vector3:
	var dx: float = cos(a)
	var dy: float = sin(a)
	var t: float = INF
	if absf(dx) > 0.0001:
		t = ri / absf(dx)
	if dy > 0.0001:
		t = minf(t, (yt - ya) / dy)
	return M(dx * t, ya + dy * t, z)


# =================================================================== l'Opéra de la Gelée (dehors)

## La direction (dans le repère de l'Opéra) de l'angle « phi » : 0 devant (la porte), PI au fond (la scène).
func _dir_op(phi: float) -> Vector3:
	return _r * sin(phi) + _f * cos(phi)


func etape_opera_dehors() -> void:
	_cle = "opera"
	_cadre(opera, f_op)
	var n: int = 36
	var corde: float = 2.0 * R_OP * sin(PI / n)
	var porte: float = deg_to_rad(10.5)
	for k in range(n):
		var phi: float = TAU * (k + 0.5) / n
		var d: Vector3 = _dir_op(phi)
		var tq: float = atan2(d.x, d.z)
		var ouvert: bool = absf(wrapf(phi, -PI, PI)) < porte
		if not ouvert:
			var c: Vector3 = _o + d * (R_OP - MUR_OP * 0.5) + Vector3(0, H_OP * 0.5, 0)
			ile._boite(_k("marbre"), c, Vector3(corde + 0.14, H_OP, MUR_OP), BLANC, tq)
			ile._collision_boite(c, Vector3(corde + 0.14, H_OP, MUR_OP), tq)
			# le socle, la frise bleue, la corniche d'or (dehors)
			ile._boite(_k("pierre"), _o + d * (R_OP + 0.1) + Vector3(0, 0.35, 0), Vector3(corde + 0.2, 0.7, 0.26), PIERRE, tq)
			# de hautes fenêtres en plein cintre, une sur deux (pas derrière : la scène)
			if k % 2 == 1 and absf(wrapf(phi, -PI, PI)) < deg_to_rad(125.0):
				ile._boite(_k("vitre"), _o + d * (R_OP + 0.02) + Vector3(0, 6.2, 0), Vector3(1.0, 3.2, 0.04), Color(1.0, 0.9, 0.7), tq)
				_rond("vitre", _o + d * (R_OP + 0.03) + Vector3(0, 7.8, 0), d, 0.5, Color(1.0, 0.9, 0.7))
				ile._boite(_k("or"), _o + d * (R_OP + 0.05) + Vector3(0, 4.55, 0), Vector3(1.3, 0.12, 0.1), OR, tq)
		ile._boite(_k("marbre"), _o + d * (R_OP + 0.12) + Vector3(0, H_OP - 1.25, 0), Vector3(corde + 0.18, 0.8, 0.28), BLEU, tq)
		ile._boite(_k("or"), _o + d * (R_OP + 0.25) + Vector3(0, H_OP - 0.4, 0), Vector3(corde + 0.26, 0.8, 0.55), OR, tq)
		# un pilastre bleu à chaque jointure
		var phi2: float = TAU * k / n
		if absf(wrapf(phi2, -PI, PI)) > porte + 0.02:
			var d2: Vector3 = _dir_op(phi2)
			var tq2: float = atan2(d2.x, d2.z)
			ile._boite(_k("marbre"), _o + d2 * (R_OP + 0.1) + Vector3(0, (H_OP - 1.6) * 0.5 + 0.35, 0), Vector3(0.5, H_OP - 2.3, 0.2), BLEU, tq2)
			ile._boite(_k("or"), _o + d2 * (R_OP + 0.16) + Vector3(0, H_OP - 1.85, 0), Vector3(0.7, 0.3, 0.3), OR, tq2)
	# au-dessus de la porte, le linteau ; l'imposte qui luit ; un panneau bleu bordé d'or
	_bl("marbre", 0, (5.6 + H_OP) * 0.5, R_OP - MUR_OP * 0.5, 5.2, H_OP - 5.6, MUR_OP, BLANC)
	_bl_col(0, (5.6 + H_OP) * 0.5, R_OP - MUR_OP * 0.5, 5.2, H_OP - 5.6, MUR_OP)
	_rond("vitre", M(0, 5.62, R_OP + 0.02), _f, 2.2, Color(1.0, 0.9, 0.7), 0.5)
	_porte(2.25, 5.5, R_OP, VELOURS)
	# le dôme bleu roi, ses côtes d'or, la lanterne, la couronne de gelée
	var pr: Array = _profil_dome(R_OP + 0.35, DOME_OP, 12)
	_revolution("marbre", M(0, H_OP, 0), pr, BLEU, 40)
	for j in range(12):
		var a: float = TAU * j / 12.0
		for i in range(pr.size() - 1):
			var p0: Vector2 = pr[i]
			var p1: Vector2 = pr[i + 1]
			_tube("or", M(0, H_OP, 0) + Vector3(cos(a) * (p0.x + 0.1), p0.y + 0.05, sin(a) * (p0.x + 0.1)),
				M(0, H_OP, 0) + Vector3(cos(a) * (p1.x + 0.1), p1.y + 0.05, sin(a) * (p1.x + 0.1)), 0.13, 0.13, OR, 5)
	var top: float = H_OP + DOME_OP
	_tube("marbre", M(0, top - 0.3, 0), M(0, top + 1.4, 0), 1.3, 1.3, BLANC, 16)
	_revolution("or", M(0, top + 1.4, 0), _profil_dome(1.45, 1.0, 6), OR, 16)
	_revolution("or", M(0, top + 2.3, 0), _profil_goutte(0.5, 1.6), OR, 14)
	for j2 in range(10):
		var a2: float = TAU * j2 / 10.0
		_boule("gelee", M(0, top + 0.3, 0) + Vector3(cos(a2) * 1.75, 0, sin(a2) * 1.75), Vector3(0.3, 0.55, 0.3), Color(0.55, 0.7, 1.0, 0.75), 8)
	# le portique : six colonnes, l'entablement, le fronton (une lyre d'or)
	var zc: float = R_OP + 5.6
	ile._boite(_k("marbre"), M(0, 0.02, R_OP + 3.0), Vector3(18.4, 0.04, 7.2), CREME, _tour_f())
	for s in [-1.0, 1.0]:
		for xc in [1.6, 4.8, 8.0]:
			_colonne(M(s * xc, 0, zc), 10.0, 0.48)
	_bl("marbre", 0, 10.6, R_OP + 2.9, 18.6, 1.2, 7.4, BLANC)
	_bl("marbre", 0, 10.25, R_OP + 6.62, 18.6, 0.5, 0.1, BLEU)
	_bl("or", 0, 10.95, R_OP + 6.64, 18.6, 0.18, 0.1, OR)
	_fronton(9.3, 11.2, 3.4, R_OP + 6.6, R_OP - 0.3, BLANC)
	_lyre(M(0, 11.6, R_OP + 6.66))
	# les lanternes de la porte
	for s4 in [-1.0, 1.0]:
		ile._reverbere(M(s4 * 3.6, 0, R_OP + 1.2))
		ile._lampe(M(s4 * 3.6, 3.9, R_OP + 1.2), Color(1.0, 0.86, 0.6), 9.0)
	# le parvis, le chemin vers l'avenue
	var parvis: String = _pt("op_parvis", M(0, 0, R_OP + 9.0))
	ile._link(parvis, _proche_avenue(M(0, 0, R_OP + 9.0)))
	ile._bande(_k("marbre"), M(0, 0, R_OP + 6.8), ile.W(4.8, OPERA_XZ.y), 6.0, CREME, 0.03)
	_spot("opera_parvis_1", M(-5.0, 0, R_OP + 8.0), _f, "debout", parvis)
	_spot("opera_parvis_2", M(5.0, 0, R_OP + 8.0), _f, "debout", parvis)


## Une lyre d'or (au fronton de l'Opéra) : deux bras, la traverse, les cordes.
func _lyre(c: Vector3) -> void:
	var u: Vector3 = _r
	var bras: Array = [Vector2(0.25, 0.0), Vector2(0.85, 0.35), Vector2(1.05, 1.05), Vector2(0.7, 1.75), Vector2(0.95, 2.1)]
	for s in [-1.0, 1.0]:
		for i in range(bras.size() - 1):
			var a: Vector2 = bras[i]
			var b: Vector2 = bras[i + 1]
			_tube("or", c + u * s * a.x + Vector3(0, a.y, 0), c + u * s * b.x + Vector3(0, b.y, 0), 0.09, 0.09, OR, 6)
		_boule("or", c + u * s * 0.95 + Vector3(0, 2.15, 0), Vector3.ONE * 0.13, OR, 6)
	_tube("or", c - u * 0.8 + Vector3(0, 1.72, 0), c + u * 0.8 + Vector3(0, 1.72, 0), 0.07, 0.07, OR, 6)
	_tube("or", c - u * 0.3 + Vector3(0, 0.0, 0), c + u * 0.3 + Vector3(0, 0.0, 0), 0.12, 0.12, OR, 6)
	for x in [-0.3, -0.1, 0.1, 0.3]:
		_tube("or", c + u * x + Vector3(0, 0.05, 0), c + u * x + Vector3(0, 1.7, 0), 0.02, 0.02, OR, 4)


# =================================================================== l'Opéra de la Gelée (dedans)

func etape_opera_dedans() -> void:
	_cle = "opera_salle"
	_cadre(opera, f_op)
	var ri: float = R_OP - MUR_OP
	# le sol de marbre, des cercles d'or, l'allée bleue
	ile._disque(_k("marbre"), M(0, 0.02, 0), ri, CREME, Color(0.9, 0.85, 0.78), 48)
	for rr in [4.0, 9.0]:
		ile._anneau(_k("or"), M(0, 0.03, 0), rr, rr + 0.12, OR, 48)
	ile._bande(_k("toile"), M(0, 0, ri), M(0, 0, SCENE_Z), 2.0, BLEU, 0.045)
	for s in [-1.0, 1.0]:
		ile._bande(_k("or"), M(s * 1.05, 0, ri), M(s * 1.05, 0, SCENE_Z), 0.1, OR, 0.05)
	# le bas des murs : un lambris de velours bleu, une moulure d'or
	var n: int = 36
	var corde: float = 2.0 * ri * sin(PI / n)
	for k in range(n):
		var phi: float = TAU * (k + 0.5) / n
		if absf(wrapf(phi, -PI, PI)) < deg_to_rad(10.5):
			continue
		var d: Vector3 = _dir_op(phi)
		var tq: float = atan2(d.x, d.z)
		ile._boite(_k("toile"), _o + d * (ri - 0.04) + Vector3(0, 1.5, 0), Vector3(corde + 0.06, 3.0, 0.06), VELOURS, tq)
		ile._boite(_k("or"), _o + d * (ri - 0.07) + Vector3(0, 3.05, 0), Vector3(corde + 0.06, 0.12, 0.1), OR, tq)
	# les chemins : la porte, l'allée, le devant de la scène, les rampes, la scène
	var porte: String = _pt("op_porte", M(0, 0, R_OP + 1.5))
	ile._link("op_parvis", porte)
	var entree: String = _pt("op_entree", M(0, 0, ri - 1.8))
	ile._link(porte, entree)
	var allee: String = _pt("op_allee", M(0, 0, 3.5))
	ile._link(entree, allee)
	var avant: String = _pt("op_avant", M(0, 0, SCENE_Z + 1.8))
	ile._link(allee, avant)
	var sur_scene: String = _pt("op_scene", M(0, SCENE_H, -8.0))
	for s2 in [-1.0, 1.0]:
		var cote: String = "g" if s2 < 0.0 else "d"
		var bas: String = _pt("op_rampe_bas_" + cote, M(s2 * 10.3, 0, -0.6))
		var haut: String = _pt("op_rampe_haut_" + cote, M(s2 * 10.3, SCENE_H, SCENE_Z - 1.2))
		var coulisse: String = _pt("op_coulisse_" + cote, M(s2 * 7.2, SCENE_H, -8.2))
		ile._link(avant, bas)
		ile._link(bas, haut)
		ile._link(haut, coulisse)
		ile._link(coulisse, sur_scene)
	_scene()
	_parterre()
	_loges()
	_lustre()
	# les étoiles d'or de la voûte (le dôme, vu de dedans)
	for k2 in range(70):
		var t: float = _rng.randf_range(0.15, 0.85)
		var a: float = _rng.randf() * TAU
		var rr2: float = (R_OP + 0.35) * cos(t * PI * 0.5) - 0.3
		_boule("ampoule", M(0, H_OP + DOME_OP * sin(t * PI * 0.5) - 0.2, 0) + Vector3(cos(a) * rr2, 0, sin(a) * rr2), Vector3.ONE * _rng.randf_range(0.12, 0.24), Color(1.0, 0.88, 0.55), 6)
	_lumiere(M(0, 8.4, 0.5), Color(1.0, 0.88, 0.7), 22.0, 1.5)
	_lumiere(M(0, 6.2, -8.6), Color(1.0, 0.93, 0.82), 11.0, 1.1)
	_spot("opera_scene", M(0, SCENE_H, -8.2), _f, "debout", "op_scene")
	_spot("opera_scene_2", M(3.4, SCENE_H, -9.0), _f, "debout", "op_scene")
	_spot("opera_coulisse", M(-9.6, SCENE_H, -8.4), _f, "debout", "op_coulisse_g")
	_spot("opera_fosse", M(0, 0, SCENE_Z + 2.6), -_f, "debout", avant)
	_spot("opera_foyer", M(-6.5, 0, 9.4), _r, "debout", entree)
	_spot("opera_foyer_2", M(6.5, 0, 9.4), -_r, "debout", entree)
	scene = M(0, 0.0, SCENE_Z + 3.4)


## La scène : le plancher (un segment de disque), ses deux rampes vers les coulisses, le cadre d'or, le
## rideau bleu et or, le décor peint (le ciel de Haute-Gelée), la rampe de lumières.
func _scene() -> void:
	var ri: float = R_OP - MUR_OP - 0.05
	var xc: float = sqrt(ri * ri - SCENE_Z * SCENE_Z)
	var poly: Array = [Vector2(xc, SCENE_Z)]
	var b0: float = acos(SCENE_Z / ri)
	var nb: int = 16
	for i in range(nb + 1):
		var b: float = b0 + (TAU - 2.0 * b0) * float(i) / nb
		poly.append(Vector2(ri * sin(b), ri * cos(b)))
	poly.append(Vector2(-xc, SCENE_Z))
	_prisme(poly, -0.2, SCENE_H)
	var milieu := Vector2(0.0, (SCENE_Z - ri) * 0.5)
	for i2 in range(poly.size() - 1):
		var a: Vector2 = poly[i2]
		var b2: Vector2 = poly[i2 + 1]
		_tri("bois", M(milieu.x, SCENE_H, milieu.y), M(a.x, SCENE_H, a.y), M(b2.x, SCENE_H, b2.y), Color(0.55, 0.36, 0.22))
	_quad("toile", M(-xc, 0, SCENE_Z), M(xc, 0, SCENE_Z), M(-xc, SCENE_H, SCENE_Z), M(xc, SCENE_H, SCENE_Z), BLEU_NUIT)
	_bl("or", 0, SCENE_H - 0.04, SCENE_Z + 0.04, xc * 2.0, 0.1, 0.1, OR)
	# la rampe de lumières
	for i3 in range(15):
		_boule("ampoule", M(-7.0 + i3 * 1.0, SCENE_H + 0.08, SCENE_Z + 0.25), Vector3(0.09, 0.07, 0.09), Color(1.0, 0.95, 0.8), 6)
	# les deux rampes (du parterre aux coulisses), leur garde-corps
	for s in [-1.0, 1.0]:
		var x0: float = s * 9.4
		var x1: float = s * 11.2
		var za: float = -1.2
		_prisme_pts([M(x0, -0.1, za), M(x1, -0.1, za), M(x0, -0.1, SCENE_Z), M(x1, -0.1, SCENE_Z),
			M(x0, 0.0, za), M(x1, 0.0, za), M(x0, SCENE_H, SCENE_Z - 0.02), M(x1, SCENE_H, SCENE_Z - 0.02)])
		_quad("bois", M(x0, 0.01, za), M(x1, 0.01, za), M(x0, SCENE_H + 0.01, SCENE_Z), M(x1, SCENE_H + 0.01, SCENE_Z), Color(0.55, 0.36, 0.22))
		_tri("marbre", M(x0, 0, za), M(x0, 0, SCENE_Z), M(x0, SCENE_H, SCENE_Z), CREME)
		_tube("or", M(x0, 0.9, za), M(x0, SCENE_H + 0.9, SCENE_Z), 0.04, 0.04, OR, 5)
		for t in [0.0, 0.5, 1.0]:
			var zt: float = lerpf(za, SCENE_Z, t)
			_tube("or", M(x0, SCENE_H * t, zt), M(x0, SCENE_H * t + 0.9, zt), 0.03, 0.03, OR, 5)
	# le cadre de scène : deux piliers d'or, la poutre, le mur au-dessus et sur les côtés (troué pour les
	# rampes : on monte en coulisses)
	var hc: float = 9.4
	for s2 in [-1.0, 1.0]:
		_bl("or", s2 * 8.25, SCENE_H + (hc - SCENE_H) * 0.5, SCENE_Z - 0.2, 0.7, hc - SCENE_H, 0.8, OR)
		_bl_col(s2 * 8.25, SCENE_H + (hc - SCENE_H) * 0.5, SCENE_Z - 0.2, 0.7, hc - SCENE_H, 0.8)
		var xm: float = sqrt(ri * ri - SCENE_Z * SCENE_Z) + 0.2
		_bl("marbre", s2 * 8.95, H_OP * 0.5, SCENE_Z - 0.2, 0.7, H_OP, 0.5, CREME)
		_bl_col(s2 * 8.95, H_OP * 0.5, SCENE_Z - 0.2, 0.7, H_OP, 0.5)
		_bl("marbre", s2 * (11.3 + xm) * 0.5, H_OP * 0.5, SCENE_Z - 0.2, xm - 11.3, H_OP, 0.5, CREME)
		_bl_col(s2 * (11.3 + xm) * 0.5, H_OP * 0.5, SCENE_Z - 0.2, xm - 11.3, H_OP, 0.5)
		_bl("marbre", s2 * 10.25, (SCENE_H + 2.8 + H_OP) * 0.5, SCENE_Z - 0.2, 2.1, H_OP - SCENE_H - 2.8, 0.5, CREME)
		_bl("or", s2 * 10.25, SCENE_H + 2.85, SCENE_Z + 0.07, 2.1, 0.12, 0.08, OR)
	_bl("or", 0, hc + 0.5, SCENE_Z - 0.2, 17.2, 1.0, 0.9, OR)
	_bl("marbre", 0, (hc + 1.0 + H_OP) * 0.5, SCENE_Z - 0.2, 17.2, H_OP - hc - 1.0, 0.5, CREME)
	_couronne(M(0, hc + 1.05, SCENE_Z + 0.2), 0.5)
	# le rideau : les deux pans tirés, le lambrequin, la frange d'or et les glands
	for s3 in [-1.0, 1.0]:
		for i4 in range(7):
			var x: float = s3 * (7.75 - i4 * 0.26)
			_tube("toile", M(x, SCENE_H, SCENE_Z - 0.45), M(x + s3 * 0.08 * sin(i4), hc - 0.1, SCENE_Z - 0.45), 0.2, 0.17, VELOURS, 8)
		_boule("or", M(s3 * 6.3, 4.4, SCENE_Z - 0.2), Vector3(0.14, 0.3, 0.14), OR, 6)
		_tube("or", M(s3 * 7.9, 4.6, SCENE_Z - 0.3), M(s3 * 6.3, 4.4, SCENE_Z - 0.2), 0.04, 0.04, OR, 5)
	_bl("toile", 0, hc - 0.55, SCENE_Z - 0.5, 16.0, 1.0, 0.3, VELOURS)
	_bl("or", 0, hc - 1.1, SCENE_Z - 0.5, 16.0, 0.14, 0.32, OR)
	for i5 in range(16):
		_boule("or", M(-7.5 + i5 * 1.0, hc - 1.3, SCENE_Z - 0.38), Vector3(0.07, 0.16, 0.07), OR, 6)
	# le décor peint, au fond : le ciel de Haute-Gelée, deux soleils, une île rose, des nuages
	var zd: float = -11.0
	var demi: float = sqrt(ri * ri - zd * zd) - 0.2
	_bl("toile", 0, SCENE_H + 4.0, zd, demi * 2.0, 8.0, 0.08, Color(0.45, 0.62, 0.95))
	_rond("toile", M(-3.2, 7.4, zd + 0.06), _f, 0.75, Color(1.0, 0.9, 0.45))
	_rond("toile", M(-1.6, 8.0, zd + 0.06), _f, 0.45, Color(1.0, 0.75, 0.45))
	_rond("toile", M(2.0, 3.4, zd + 0.06), _f, 2.4, Color(1.0, 0.72, 0.85), 0.35)
	for i6 in range(7):
		_boule("toile", M(-5.5 + i6 * 1.8, 2.3 + 0.3 * sin(i6 * 1.7), zd + 0.25), Vector3(1.0, 0.5, 0.25), Color(0.98, 0.98, 1.0), 8)
	# des coulisses : deux châssis de chaque côté
	for s4 in [-1.0, 1.0]:
		_bl("toile", s4 * 6.4, SCENE_H + 3.3, -7.6, 1.6, 6.6, 0.08, BLEU)
		_bl("toile", s4 * 5.6, SCENE_H + 3.3, -9.6, 1.6, 6.6, 0.08, Color(0.22, 0.3, 0.75))


## Le parterre : des bancs de velours bleu en arcs, tournés vers la scène, de part et d'autre de l'allée.
func _parterre() -> void:
	var S := Vector2(0.0, SCENE_Z)
	var ri: float = R_OP - MUR_OP
	var n_place: int = 0
	for k in range(6):
		var d: float = 4.6 + 1.45 * k
		for s in [-1.0, 1.0]:
			var a: float = asin(1.5 / d)
			var premier: bool = true
			while true:
				var da: float = 1.95 / d
				var am: float = a + da * 0.5
				var p := Vector2(s * d * sin(am), S.y + d * cos(am))
				# (pas plus loin que le côté de la salle, ni derrière le bord de la scène)
				if absf(p.x) > 8.6 or p.length() > ri - 1.3 or p.y > 9.6 or am > deg_to_rad(80.0) or p.y < SCENE_Z + 1.4:
					break
				var vers := Vector2(S.x - p.x, S.y - p.y).normalized()
				var c: Vector3 = M(p.x, 0, p.y)
				var face: Vector3 = (_r * vers.x + _f * vers.y).normalized()
				var t: float = atan2(face.x, face.z)
				ile._boite(_k("toile"), c + Vector3(0, 0.22, 0), Vector3(1.8, 0.44, 0.55), VELOURS, t)
				ile._boite(_k("toile"), c - face * 0.3 + Vector3(0, 0.72, 0), Vector3(1.8, 0.72, 0.12), VELOURS, t)
				ile._boite(_k("or"), c - face * 0.3 + Vector3(0, 1.1, 0), Vector3(1.82, 0.06, 0.15), OR, t)
				ile._collision_boite(c - face * 0.05 + Vector3(0, 0.25, 0), Vector3(1.8, 0.5, 0.65), t)
				# des places pour le public (les premières, près de l'allée, aux rangs 2, 3, 4)
				if premier and k >= 1 and k <= 3:
					n_place += 1
					_spot("opera_fauteuil_%d" % n_place, c + face * 0.05, face, "assis", "op_allee")
				premier = false
				a += da


## Deux rangs de loges sur les côtés : le plancher, la balustrade d'or et de velours, les cloisons, une petite
## lampe dans chaque loge.
func _loges() -> void:
	var ri: float = R_OP - MUR_OP
	var r0: float = ri - 1.7
	for y in [4.0, 7.2]:
		for s in [-1.0, 1.0]:
			var pas: float = deg_to_rad(6.0)
			var phi: float = deg_to_rad(38.0)
			var i: int = 0
			while phi < deg_to_rad(108.0):
				var pm: float = s * (phi + pas * 0.5)
				var d: Vector3 = _dir_op(pm)
				var tq: float = atan2(d.x, d.z)
				var corde: float = 2.0 * r0 * sin(pas * 0.5) + 0.06
				ile._boite(_k("marbre"), _o + d * (r0 + 0.85) + Vector3(0, y - 0.12, 0), Vector3(2.0 * ri * sin(pas * 0.5) + 0.08, 0.25, 1.75), CREME, tq)
				ile._boite(_k("toile"), _o + d * (r0 + 0.04) + Vector3(0, y + 0.42, 0), Vector3(corde, 0.84, 0.06), VELOURS, tq)
				ile._boite(_k("or"), _o + d * r0 + Vector3(0, y + 0.9, 0), Vector3(corde, 0.1, 0.12), OR, tq)
				ile._boite(_k("or"), _o + d * r0 + Vector3(0, y - 0.02, 0), Vector3(corde, 0.08, 0.1), OR, tq)
				ile._boite(_k("toile"), _o + d * (ri - 0.08) + Vector3(0, y + 1.4, 0), Vector3(2.0 * ri * sin(pas * 0.5) + 0.06, 2.8, 0.05), Color(0.1, 0.12, 0.4), tq)
				if i % 3 == 0:
					var dc: Vector3 = _dir_op(s * phi)
					ile._boite(_k("marbre"), _o + dc * (r0 + 0.85) + Vector3(0, y + 1.3, 0), Vector3(0.08, 2.6, 1.75), CREME, atan2(dc.x, dc.z))
					_boule("ampoule", _o + dc * (ri - 0.25) + Vector3(0, y + 2.1, 0), Vector3(0.12, 0.16, 0.12), Color(1.0, 0.9, 0.65), 6)
				phi += pas
				i += 1


## Le grand lustre de gelée : trois couronnes d'or, des gouttes de gelée qui pendent, des ampoules, la
## chaîne jusqu'en haut du dôme.
func _lustre() -> void:
	var c: Vector3 = M(0, 9.4, 0)
	_tube("or", c + Vector3(0, 1.3, 0), M(0, H_OP + DOME_OP - 0.3, 0), 0.05, 0.05, OR, 5)
	for anneau in [[2.5, 0.0], [1.7, 0.6], [0.9, 1.1]]:
		var r: float = anneau[0]
		var dy: float = anneau[1]
		_cercle("or", c + Vector3(0, dy, 0), r, 0.06, OR, 24)
		var nb: int = int(r * 9.0)
		for j in range(nb):
			var a: float = TAU * j / nb
			var p: Vector3 = c + Vector3(cos(a) * r, dy, sin(a) * r)
			_boule("gelee", p - Vector3(0, 0.42, 0), Vector3(0.13, 0.34, 0.13), Color(0.7, 0.82, 1.0, 0.72), 8)
			_tube("or", p, p - Vector3(0, 0.12, 0), 0.015, 0.015, OR, 4)
			if j % 2 == 0:
				_boule("ampoule", p + Vector3(0, 0.12, 0), Vector3(0.1, 0.13, 0.1), Color(1.0, 0.92, 0.7), 6)
	for k in range(6):
		var a2: float = TAU * k / 6.0
		_tube("or", c + Vector3(0, 1.3, 0), c + Vector3(cos(a2) * 2.5, 0, sin(a2) * 2.5), 0.03, 0.03, OR, 4)
	_boule("gelee", c - Vector3(0, 0.2, 0), Vector3(0.75, 0.95, 0.75), Color(0.6, 0.75, 1.0, 0.7), 12)
	_revolution("or", c - Vector3(0, 1.6, 0), _profil_goutte(0.22, 0.6), OR, 10)


# =================================================================== le musée de la dynastie (dehors)

func etape_musee_dehors() -> void:
	_cle = "musee"
	_cadre(musee, f_mu)
	var w: float = 0.6
	var porte: float = 2.2
	var hp: float = 5.6
	# les murs (la porte devant), leurs collisions
	var murs: Array = [[0.0, -D_MU + w * 0.5, L_MU * 2.0, w], [-L_MU + w * 0.5, 0.0, w, D_MU * 2.0], [L_MU - w * 0.5, 0.0, w, D_MU * 2.0],
		[-(L_MU + porte) * 0.5, D_MU - w * 0.5, L_MU - porte, w], [(L_MU + porte) * 0.5, D_MU - w * 0.5, L_MU - porte, w]]
	for m in murs:
		_bl("marbre", m[0], H_MU * 0.5, m[1], m[2], H_MU, m[3], BLANC)
		_bl_col(m[0], H_MU * 0.5, m[1], m[2], H_MU, m[3])
	_bl("marbre", 0, (hp + H_MU) * 0.5, D_MU - w * 0.5, porte * 2.0, H_MU - hp, w, BLANC)
	_bl_col(0, (hp + H_MU) * 0.5, D_MU - w * 0.5, porte * 2.0, H_MU - hp, w)
	_porte(porte - 0.15, hp - 0.1, D_MU, VELOURS)
	# dehors : le socle, la frise bleue, la corniche d'or ; des arcades aveugles bleues sur les côtés
	for s in [-1.0, 1.0]:
		_bl("pierre", s * (L_MU + 0.1), 0.35, 0, 0.3, 0.7, D_MU * 2.0 + 0.4, PIERRE)
		_bl("marbre", s * (L_MU + 0.08), H_MU - 1.2, 0, 0.18, 0.8, D_MU * 2.0 + 0.2, BLEU)
		_bl("or", s * (L_MU + 0.2), H_MU - 0.35, 0, 0.45, 0.7, D_MU * 2.0 + 0.6, OR)
		for zz in [-4.5, 0.0, 4.5]:
			_bl("marbre", s * (L_MU + 0.04), 4.0, zz, 0.1, 4.6, 2.2, BLEU)
			_rond("marbre", M(s * (L_MU + 0.05), 6.3, zz), _r * s, 1.1, BLEU, 0.6)
			_bl("or", s * (L_MU + 0.08), 1.7, zz, 0.1, 0.12, 2.5, OR)
	_bl("pierre", 0, 0.35, -D_MU - 0.1, L_MU * 2.0 + 0.4, 0.7, 0.3, PIERRE)
	_bl("marbre", 0, H_MU - 1.2, -D_MU - 0.08, L_MU * 2.0 + 0.2, 0.8, 0.18, BLEU)
	_bl("or", 0, H_MU - 0.35, -D_MU - 0.2, L_MU * 2.0 + 0.6, 0.7, 0.45, OR)
	_bl("marbre", 0, H_MU - 1.2, D_MU + 0.08, L_MU * 2.0 + 0.2, 0.8, 0.18, BLEU)
	_bl("or", 0, H_MU - 0.35, D_MU + 0.2, L_MU * 2.0 + 0.6, 0.7, 0.45, OR)
	# le toit, le petit dôme bleu, sa couronne
	_bl("marbre", 0, H_MU + 0.2, 0, L_MU * 2.0 + 0.6, 0.4, D_MU * 2.0 + 0.6, BLANC)
	_tube("marbre", M(0, H_MU + 0.4, 0), M(0, H_MU + 1.6, 0), 4.5, 4.5, BLANC, 28)
	_revolution("marbre", M(0, H_MU + 1.6, 0), _profil_dome(4.6, 3.2, 8), BLEU, 28)
	for j in range(8):
		var a: float = TAU * j / 8.0
		var pr: Array = _profil_dome(4.7, 3.25, 8)
		for i in range(pr.size() - 1):
			_tube("or", M(0, H_MU + 1.62, 0) + Vector3(cos(a) * (pr[i] as Vector2).x, (pr[i] as Vector2).y, sin(a) * (pr[i] as Vector2).x),
				M(0, H_MU + 1.62, 0) + Vector3(cos(a) * (pr[i + 1] as Vector2).x, (pr[i + 1] as Vector2).y, sin(a) * (pr[i + 1] as Vector2).x), 0.09, 0.09, OR, 5)
	_couronne(M(0, H_MU + 4.85, 0), 0.6)
	# le portique : six colonnes, l'entablement, le fronton (une couronne d'or)
	ile._boite(_k("marbre"), M(0, 0.02, D_MU + 2.6), Vector3(18.6, 0.04, 5.4), CREME, _tour_f())
	for s2 in [-1.0, 1.0]:
		for xc in [1.6, 4.8, 8.0]:
			_colonne(M(s2 * xc, 0, D_MU + 4.3), 8.0, 0.42)
	_bl("marbre", 0, 8.55, D_MU + 2.3, 18.6, 1.1, 5.4, BLANC)
	_bl("marbre", 0, 8.25, D_MU + 5.02, 18.6, 0.45, 0.1, BLEU)
	_bl("or", 0, 8.92, D_MU + 5.04, 18.6, 0.16, 0.1, OR)
	_fronton(9.3, 9.1, 2.9, D_MU + 5.0, D_MU - 0.4, BLANC)
	_couronne(M(0, 9.75, D_MU + 5.2), 0.7)
	for s4 in [-1.0, 1.0]:
		ile._reverbere(M(s4 * 3.4, 0, D_MU + 1.0))
		ile._lampe(M(s4 * 3.4, 3.9, D_MU + 1.0), Color(1.0, 0.86, 0.6), 9.0)
	var parvis: String = _pt("mu_parvis", M(0, 0, D_MU + 8.0))
	ile._link(parvis, _proche_avenue(M(0, 0, D_MU + 8.0)))
	ile._bande(_k("marbre"), M(0, 0, D_MU + 5.2), ile.W(-4.8, MUSEE_XZ.y), 6.0, CREME, 0.03)
	_spot("musee_parvis", M(-4.6, 0, D_MU + 7.0), _f, "debout", parvis)


# =================================================================== le musée de la dynastie (dedans)

func etape_musee_dedans() -> void:
	_cle = "musee_salle"
	_cadre(musee, f_mu)
	var w: float = 0.6
	var li: float = L_MU - w
	var di: float = D_MU - w
	# un damier de marbre blanc et bleu
	var cote: float = 2.0
	for i in range(int(L_MU)):
		for j in range(int(D_MU)):
			var x0: float = -L_MU + i * cote
			var z0: float = -D_MU + j * cote
			var col: Color = BLANC if (i + j) % 2 == 0 else Color(0.62, 0.66, 0.86)
			_quad("marbre", M(x0, 0.025, z0), M(x0 + cote, 0.025, z0), M(x0, 0.025, z0 + cote), M(x0 + cote, 0.025, z0 + cote), col)
	# les murs de dedans : bleu roi jusqu'à la moulure d'or, crème au-dessus ; le plafond, sa verrière
	var hb: float = 6.5
	_bl("toile", 0, hb * 0.5, -di + 0.03, li * 2.0, hb, 0.06, BLEU_NUIT.lightened(0.12))
	_bl("or", 0, hb + 0.05, -di + 0.06, li * 2.0, 0.14, 0.1, OR)
	for s in [-1.0, 1.0]:
		_bl("toile", s * (li - 0.03), hb * 0.5, 0, 0.06, hb, di * 2.0, BLEU_NUIT.lightened(0.12))
		_bl("or", s * (li - 0.06), hb + 0.05, 0, 0.1, 0.14, di * 2.0, OR)
		_bl("toile", s * (li + 2.2) * 0.5, hb * 0.5, di - 0.03, li - 2.2, hb, 0.06, BLEU_NUIT.lightened(0.12))
		_bl("or", s * (li + 2.2) * 0.5, hb + 0.05, di - 0.06, li - 2.2, 0.14, 0.1, OR)
	_bl("interieur", 0, H_MU - 0.1, 0, li * 2.0, 0.2, di * 2.0, CREME)
	_bl("vitre", 0, H_MU - 0.22, 0, 10.0, 0.04, 6.0, Color(1.0, 0.95, 0.82))
	for s2 in [-1.0, 1.0]:
		_bl("or", 0, H_MU - 0.24, s2 * 3.05, 10.2, 0.08, 0.12, OR)
		_bl("or", s2 * 5.05, H_MU - 0.24, 0, 0.12, 0.08, 6.2, OR)
	_lumiere(M(-7.0, 7.0, 0), Color(1.0, 0.92, 0.78), 14.0, 1.15)
	_lumiere(M(7.0, 7.0, 0), Color(1.0, 0.92, 0.78), 14.0, 1.15)
	# les quatorze portraits : trois à gauche (I, II, III, de la porte au fond), huit au fond (IV à XI), trois
	# à droite (XII, XIII, XIV, du fond à la porte)
	var places: Array = []
	for zz in [4.0, 0.0, -4.0]:
		places.append([Vector2(-li + 0.06, zz), _r])
	for k in range(8):
		places.append([Vector2(-10.5 + k * 3.0, -di + 0.06), _f])
	for zz2 in [-4.0, 0.0, 4.0]:
		places.append([Vector2(li - 0.06, zz2), -_r])
	for k2 in range(14):
		var pl: Vector2 = places[k2][0]
		var dir: Vector3 = places[k2][1]
		_portrait(M(pl.x, 3.7, pl.y), dir, k2)
	_vitrines()
	_statue_fondateur()
	_grande_toile()
	# l'accueil (un comptoir), deux banquettes de velours
	_bl("marbre", 9.5, 0.5, D_MU - 3.0, 3.0, 1.0, 0.8, BLANC)
	_bl("or", 9.5, 1.03, D_MU - 3.0, 3.1, 0.06, 0.9, OR)
	_bl_col(9.5, 0.5, D_MU - 3.0, 3.0, 1.0, 0.8)
	for s3 in [-1.0, 1.0]:
		_bl("toile", s3 * 7.5, 0.25, -1.0, 2.4, 0.5, 0.7, VELOURS)
		_bl("or", s3 * 7.5, 0.52, -1.0, 2.45, 0.05, 0.75, OR)
		_bl_col(s3 * 7.5, 0.25, -1.0, 2.4, 0.5, 0.7)
	# les chemins, les places
	var porte: String = _pt("mu_porte", M(0, 0, D_MU + 1.2))
	ile._link("mu_parvis", porte)
	var entree: String = _pt("mu_entree", M(0, 0, D_MU - 1.8))
	ile._link(porte, entree)
	var milieu: String = _pt("mu_milieu", M(0, 0, 0.8))
	ile._link(entree, milieu)
	var gauche: String = _pt("mu_gauche", M(-9.0, 0, -4.5))
	var droite: String = _pt("mu_droite", M(9.0, 0, -4.5))
	ile._link(milieu, gauche)
	ile._link(milieu, droite)
	var accueil: String = _pt("mu_accueil", M(6.2, 0, D_MU - 1.7))
	ile._link(entree, accueil)
	_spot("musee_accueil", M(9.5, 0, D_MU - 1.9), -_f, "comptoir", accueil)
	_spot("musee_galerie", M(-5.6, 0, -5.3), -_f, "debout", gauche)
	_spot("musee_galerie_2", M(5.6, 0, -5.3), -_f, "debout", droite)
	_spot("musee_toile", M(-8.0, 0, D_MU - 2.6), _f, "peindre", entree)
	_spot("musee_statue", M(2.2, 0, -1.4), -_r, "debout", milieu)
	_spot("musee_banc_1", M(-7.5, 0, -1.0), -_f, "assis", gauche)
	_spot("musee_banc_2", M(7.5, 0, -1.0), -_f, "assis", droite)
	_spot("musee_bureau", M(10.6, 0, -5.8), _r, "debout", droite)


## Un portrait de roi (le même art que ceux du palais : une goutte, sa couronne, ses yeux mi-clos ; le petit
## œil peint en haut à gauche, sur tous), son cadre, sa plaque. « dir » : vers où il regarde (la salle).
func _portrait(c: Vector3, dir: Vector3, k: int) -> void:
	var tour_p: float = atan2(dir.x, dir.z)
	var tg: Vector3 = dir.cross(Vector3.UP).normalized()
	var fonds: Array = [Color(0.12, 0.3, 0.2), Color(0.38, 0.08, 0.12), Color(0.1, 0.14, 0.36), Color(0.3, 0.12, 0.34), Color(0.36, 0.24, 0.08)]
	var col: Color = ROIS_COULEURS[k]
	ile._boite(_k("toile"), c, Vector3(2.0, 2.6, 0.06), fonds[k % fonds.size()], tour_p)
	for s in [-1.0, 1.0]:
		ile._boite(_k("or"), c + Vector3(0, s * 1.38, 0) + dir * 0.03, Vector3(2.35, 0.16, 0.1), OR, tour_p)
		ile._boite(_k("or"), c + tg * s * 1.09 + dir * 0.03, Vector3(0.16, 2.9, 0.1), OR, tour_p)
	var f: Vector3 = c + dir * 0.05
	if k == 13:
		# Sa Majesté n'est jamais venue poser : le trône, et la couronne qui flotte au-dessus
		ile._boite(_k("toile"), f + Vector3(0, -0.5, 0) + dir * 0.004, Vector3(1.0, 1.1, 0.01), Color(0.85, 0.65, 0.25), tour_p)
		ile._boite(_k("toile"), f + Vector3(0, 0.25, 0) + dir * 0.004, Vector3(0.8, 0.6, 0.01), Color(0.6, 0.1, 0.18), tour_p)
		ile._boite(_k("or"), f + Vector3(0, 0.85, 0) + dir * 0.006, Vector3(0.5, 0.18, 0.01), OR, tour_p)
	else:
		_rond("toile", f + Vector3(0, -0.35, 0), dir, 0.72, col, 1.15)
		_rond("toile", f + Vector3(0, 0.38, 0) + dir * 0.002, dir, 0.36, col, 1.0)
		ile._boite(_k("or"), f + Vector3(0, 0.78, 0) + dir * 0.004, Vector3(0.48, 0.17, 0.01), OR, tour_p)
		var gros: float = 1.35 if k == 6 else 1.0
		for s2 in [-1.0, 1.0]:
			var r_oeil: float = 0.11 * (gros if s2 > 0.0 else 1.0)
			_rond("toile", f + tg * s2 * 0.21 + Vector3(0, -0.05, 0) + dir * 0.006, dir, r_oeil, Color(0.98, 0.98, 1.0), 0.6)
			_rond("toile", f + tg * s2 * 0.21 + Vector3(0, -0.07, 0) + dir * 0.009, dir, r_oeil * 0.45, Color(0.08, 0.06, 0.12), 0.8)
		if k == 2:
			_tube("or", f + tg * 0.65 + Vector3(0, -0.6, 0) + dir * 0.01, f + tg * 0.75 + Vector3(0, 0.05, 0) + dir * 0.01, 0.03, 0.03, Color(0.85, 0.85, 0.9), 4)
		if k == 12:
			_rond("toile", f - tg * 0.62 + Vector3(0, -0.75, 0) + dir * 0.01, dir, 0.16, Color(0.5, 0.75, 0.4), 0.8)
	# le petit œil peint, en haut à gauche
	var coin: Vector3 = f + tg * 0.75 + Vector3(0, 1.05, 0) + dir * 0.006
	_rond("toile", coin, dir, 0.1, Color(0.98, 0.98, 1.0), 0.55)
	_rond("toile", coin + dir * 0.003, dir, 0.04, Color(0.25, 0.75, 0.85), 1.0)
	# la plaque
	ile._boite(_k("or"), c + Vector3(0, -1.75, 0) + dir * 0.04, Vector3(0.8, 0.26, 0.05), OR, tour_p)
	portraits.append([Vector3(c.x, _o.y, c.z) + dir * 1.6, k])


## Quatre vitrines (sur un socle, une cloche de verre) : la Louche d'or, la première couronne, le carnet de
## bord de Gloup IV, les Lois de la Gelée.
func _vitrines() -> void:
	var xs: Array = [-10.0, -4.6, 4.6, 10.0]
	for i in range(4):
		var x: float = xs[i]
		var z: float = 2.8
		_bl("marbre", x, 0.5, z, 1.1, 1.0, 0.8, BLANC)
		_bl("or", x, 1.02, z, 1.16, 0.05, 0.86, OR)
		_bl("or", x, 0.06, z, 1.2, 0.12, 0.9, OR)
		_bl_col(x, 0.85, z, 1.1, 1.7, 0.8)
		var c: Vector3 = M(x, 1.05, z)
		match i:
			0:
				_tube("or", c + _r * 0.35 + Vector3(0, 0.08, 0), c - _r * 0.15 + Vector3(0, 0.2, 0), 0.025, 0.025, OR, 5)
				_revolution("or", c - _r * 0.25, [Vector2(0.0, 0.0), Vector2(0.12, 0.02), Vector2(0.16, 0.1)], OR, 10)
			1:
				_couronne(c + Vector3(0, 0.12, 0), 0.08)
				_bl("toile", x, 1.08, z, 0.3, 0.06, 0.3, VELOURS)
			2:
				var b := Basis(_f, deg_to_rad(8.0)) * Basis(_r, Vector3.UP, _f)
				_boite_b("toile", c + _r * 0.16 + Vector3(0, 0.05, 0), Vector3(0.32, 0.02, 0.42), Color(0.95, 0.9, 0.78), b)
				var b2 := Basis(_f, deg_to_rad(-8.0)) * Basis(_r, Vector3.UP, _f)
				_boite_b("toile", c - _r * 0.16 + Vector3(0, 0.05, 0), Vector3(0.32, 0.02, 0.42), Color(0.95, 0.9, 0.78), b2)
				for j in range(4):
					var p: Vector3 = c + _r * (0.08 + 0.06 * (j % 2)) + _f * (-0.12 + 0.08 * j) + Vector3(0, 0.08, 0)
					_boule("toile", p, Vector3(0.022, 0.01, 0.022), Color(0.25, 0.25, 0.4), 4)
				_boule("toile", c - _r * 0.16 + Vector3(0, 0.08, 0), Vector3(0.05, 0.01, 0.03), Color(0.25, 0.7, 0.85), 6)
			3:
				_tube("toile", c - _r * 0.3 + Vector3(0, 0.06, 0), c + _r * 0.3 + Vector3(0, 0.06, 0), 0.05, 0.05, Color(0.95, 0.9, 0.78), 8)
				_bl("toile", x, 1.08, z + 0.15, 0.55, 0.01, 0.3, Color(0.96, 0.92, 0.82))
				_bl("toile", x, 1.09, z + 0.15, 0.3, 0.012, 0.04, Color(0.3, 0.25, 0.4))
		# la cloche de verre
		_bl("gelee", x, 1.45, z, 1.0, 0.8, 0.7, Color(0.85, 0.92, 1.0, 0.22))
		vitrines.append([M(x, 0, z + 1.4), i])


## Gloup Ier, au milieu de la salle : sur un socle rond, une goutte d'or qui tient la Louche d'or.
func _statue_fondateur() -> void:
	var p: Vector3 = M(0, 0, -2.8)
	_tube("marbre", p, p + Vector3(0, 1.2, 0), 0.9, 0.9, BLANC, 20)
	_cercle("or", p + Vector3(0, 1.2, 0), 0.92, 0.05, OR, 20)
	_cercle("or", p + Vector3(0, 0.1, 0), 0.92, 0.05, OR, 20)
	ile._collision_cylindre(p, 0.95, 3.2)
	_revolution("or", p + Vector3(0, 1.2, 0), _profil_goutte(0.7, 1.55), OR, 18)
	_couronne(p + Vector3(0, 1.2 + 1.45, 0), 0.3)
	for s in [-1.0, 1.0]:
		_boule("or", p + Vector3(0, 2.15, 0) + _f * 0.58 + _r * s * 0.22, Vector3(0.12, 0.06, 0.05), OR, 6)
	# la louche, qu'il tient levée
	_tube("or", p + Vector3(0, 1.8, 0) + _r * 0.6, p + Vector3(0, 2.9, 0) + _r * 0.9, 0.04, 0.035, OR, 6)
	_revolution("or", p + Vector3(0, 2.9, 0) + _r * 0.95, [Vector2(0.0, 0.0), Vector2(0.18, 0.04), Vector2(0.24, 0.16)], OR, 10)
	statues.append([p + _f * 1.6, 100])


## La Grande Toile de Fondant, en deux morceaux de part et d'autre de la porte : les huit premiers rois peints,
## les autres encore au fusain ; au bout, un quinzième cadre, vide.
func _grande_toile() -> void:
	var z: float = D_MU - 0.6 - 0.05
	for s in [-1.0, 1.0]:
		var xm: float = s * 8.05
		_bl("toile", xm, 3.0, z, 10.3, 2.8, 0.05, Color(0.96, 0.92, 0.84))
		for s2 in [-1.0, 1.0]:
			_bl("or", xm, 3.0 + s2 * 1.47, z - 0.03, 10.6, 0.16, 0.08, OR)
			_bl("or", xm + s2 * 5.22, 3.0, z - 0.03, 0.16, 3.1, 0.08, OR)
	for k in range(15):
		var x: float = -12.4 + k * 1.5 if k < 7 else 3.45 + (k - 7) * 1.3
		var f: Vector3 = M(x, 2.6, z - 0.04)
		if k < 8:
			var col: Color = ROIS_COULEURS[k]
			_rond("toile", f, -_f, 0.46, col, 1.15)
			_rond("toile", f + Vector3(0, 0.5, 0) - _f * 0.002, -_f, 0.24, col, 1.0)
			_bl("or", x, 3.3, z - 0.046, 0.32, 0.12, 0.01, OR)
		elif k < 14:
			# au fusain : un trait gris, le dedans encore blanc
			_rond("toile", f, -_f, 0.46, Color(0.45, 0.45, 0.5), 1.15)
			_rond("toile", f - _f * 0.002, -_f, 0.42, Color(0.96, 0.92, 0.84), 1.15)
			_rond("toile", f + Vector3(0, 0.5, 0) - _f * 0.003, -_f, 0.24, Color(0.45, 0.45, 0.5), 1.0)
			_rond("toile", f + Vector3(0, 0.5, 0) - _f * 0.005, -_f, 0.2, Color(0.96, 0.92, 0.84), 1.0)
		else:
			# le quinzième : un cadre esquissé, vide
			for s3 in [-1.0, 1.0]:
				_bl("toile", x + s3 * 0.45, 2.9, z - 0.045, 0.04, 1.4, 0.01, Color(0.5, 0.5, 0.55))
				_bl("toile", x, 2.9 + s3 * 0.7, z - 0.045, 0.94, 0.04, 0.01, Color(0.5, 0.5, 0.55))
	toiles.append(M(-8.0, 0, D_MU - 2.4))
	toiles.append(M(8.0, 0, D_MU - 2.4))


# =================================================================== l'Académie royale

func etape_academie() -> void:
	_cle = "academie"
	_cadre(academie, f_ac)
	var w: float = 0.6
	var porte: float = 1.8
	var hp: float = 5.2
	var murs: Array = [[-L_AC + w * 0.5, 0.0, w, D_AC * 2.0], [L_AC - w * 0.5, 0.0, w, D_AC * 2.0],
		[-(L_AC + porte) * 0.5, D_AC - w * 0.5, L_AC - porte, w], [(L_AC + porte) * 0.5, D_AC - w * 0.5, L_AC - porte, w],
		[-(L_AC + 1.5) * 0.5, -D_AC + w * 0.5, L_AC - 1.5, w], [(L_AC + 1.5) * 0.5, -D_AC + w * 0.5, L_AC - 1.5, w]]
	for m in murs:
		_bl("marbre", m[0], H_AC * 0.5, m[1], m[2], H_AC, m[3], BLANC)
		_bl_col(m[0], H_AC * 0.5, m[1], m[2], H_AC, m[3])
	_bl("marbre", 0, (hp + H_AC) * 0.5, D_AC - w * 0.5, porte * 2.0, H_AC - hp, w, BLANC)
	_bl_col(0, (hp + H_AC) * 0.5, D_AC - w * 0.5, porte * 2.0, H_AC - hp, w)
	_bl("marbre", 0, (4.2 + H_AC) * 0.5, -D_AC + w * 0.5, 3.0, H_AC - 4.2, w, BLANC)
	_bl_col(0, (4.2 + H_AC) * 0.5, -D_AC + w * 0.5, 3.0, H_AC - 4.2, w)
	_porte(porte - 0.15, hp - 0.1, D_AC, VELOURS)
	# les deux cloisons du vestibule (une porte chacune)
	for s in [-1.0, 1.0]:
		for zs in [-1.0, 1.0]:
			var zc: float = zs * (1.3 + (D_AC - w - 1.3) * 0.5)
			_bl("interieur", s * CLOISON, H_AC * 0.5, zc, 0.3, H_AC, D_AC - w - 1.3, CREME)
			_bl_col(s * CLOISON, H_AC * 0.5, zc, 0.3, H_AC, D_AC - w - 1.3)
		_bl("interieur", s * CLOISON, (4.0 + H_AC) * 0.5, 0, 0.3, H_AC - 4.0, 2.6, CREME)
		_bl("or", s * CLOISON, 4.05, 0, 0.36, 0.12, 2.7, OR)
	# dehors : de hautes fenêtres (qui luisent le soir), la frise, la corniche, le toit et sa balustrade
	for zf in [D_AC + 0.02, -D_AC - 0.02]:
		for xw in [-10.5, -7.0, -4.2, 4.2, 7.0, 10.5]:
			var dz: Vector3 = _f if zf > 0.0 else -_f
			_bl("vitre", xw, 5.4, zf, 1.2, 3.2, 0.04, Color(1.0, 0.9, 0.7))
			_rond("vitre", M(xw, 7.0, zf + 0.01 * signf(zf)), dz, 0.6, Color(1.0, 0.9, 0.7))
			_bl("or", xw, 3.75, zf + 0.04 * signf(zf), 1.5, 0.12, 0.1, OR)
	for s2 in [-1.0, 1.0]:
		_bl("pierre", 0, 0.35, s2 * (D_AC + 0.1), L_AC * 2.0 + 0.4, 0.7, 0.3, PIERRE)
		_bl("pierre", s2 * (L_AC + 0.1), 0.35, 0, 0.3, 0.7, D_AC * 2.0 + 0.4, PIERRE)
		_bl("marbre", 0, H_AC - 1.2, s2 * (D_AC + 0.08), L_AC * 2.0 + 0.2, 0.8, 0.18, BLEU)
		_bl("marbre", s2 * (L_AC + 0.08), H_AC - 1.2, 0, 0.18, 0.8, D_AC * 2.0 + 0.2, BLEU)
		_bl("or", 0, H_AC - 0.35, s2 * (D_AC + 0.2), L_AC * 2.0 + 0.6, 0.7, 0.45, OR)
		_bl("or", s2 * (L_AC + 0.2), H_AC - 0.35, 0, 0.45, 0.7, D_AC * 2.0 + 0.6, OR)
	_bl("marbre", 0, H_AC + 0.2, 0, L_AC * 2.0 + 0.6, 0.4, D_AC * 2.0 + 0.6, BLANC)
	var xb: float = -L_AC
	while xb <= L_AC + 0.01:
		_tube("marbre", M(xb, H_AC + 0.4, D_AC + 0.1), M(xb, H_AC + 1.2, D_AC + 0.1), 0.1, 0.08, BLANC, 6)
		xb += 0.8
	_bl("marbre", 0, H_AC + 1.25, D_AC + 0.1, L_AC * 2.0 + 0.2, 0.12, 0.3, BLANC)
	# le portique : quatre colonnes, l'entablement, le fronton, la sphère armillaire au sommet
	ile._boite(_k("marbre"), M(0, 0.02, D_AC + 2.4), Vector3(13.0, 0.04, 5.0), CREME, _tour_f())
	for s3 in [-1.0, 1.0]:
		for xc in [1.6, 4.8]:
			_colonne(M(s3 * xc, 0, D_AC + 3.7), 7.6, 0.4)
	_bl("marbre", 0, 8.1, D_AC + 2.0, 12.6, 1.0, 4.6, BLANC)
	_bl("marbre", 0, 7.8, D_AC + 4.32, 12.6, 0.4, 0.1, BLEU)
	_fronton(6.3, 8.6, 2.2, D_AC + 4.3, D_AC - 0.3, BLANC)
	var sph: Vector3 = M(0, 11.9, D_AC + 4.0)
	_tube("or", sph - Vector3(0, 1.1, 0), sph - Vector3(0, 0.75, 0), 0.08, 0.05, OR, 6)
	_cercle("or", sph, 0.75, 0.04, OR, 20)
	_cercle_debout("or", sph, _r, Vector3.UP, 0.75, 0.04, OR, 20)
	_cercle_debout("or", sph, _f, Vector3.UP, 0.75, 0.04, OR, 20)
	_cercle_debout("or", sph, (_r + Vector3.UP * 0.5).normalized(), (_f).normalized(), 0.75, 0.035, OR, 20)
	_boule("marbre", sph, Vector3.ONE * 0.24, BLEU, 10)
	for s4 in [-1.0, 1.0]:
		ile._reverbere(M(s4 * 3.0, 0, D_AC + 1.0))
		ile._lampe(M(s4 * 3.0, 3.9, D_AC + 1.0), Color(1.0, 0.86, 0.6), 9.0)
	# les chemins : le parvis (vers la place), la porte, le vestibule, les deux salles, la porte de derrière
	var parvis: String = _pt("ac_parvis", M(0, 0, D_AC + 7.0))
	ile._link(parvis, ile._proche_rond(M(0, 0, D_AC + 7.0)))
	ile._bande(_k("marbre"), M(0, 0, D_AC + 4.8), M(0, 0, ACAD_R - 49.0), 3.2, CREME, 0.03)
	var porte_p: String = _pt("ac_porte", M(0, 0, D_AC + 1.2))
	ile._link(parvis, porte_p)
	var entree: String = _pt("ac_entree", M(0, 0, D_AC - 1.8))
	ile._link(porte_p, entree)
	var centre_p: String = _pt("ac_centre", M(0, 0, 0))
	ile._link(entree, centre_p)
	var biblio: String = _pt("ac_biblio", M(-6.0, 0, 0))
	var classe: String = _pt("ac_classe", M(6.0, 0, 0))
	ile._link(centre_p, biblio)
	ile._link(centre_p, classe)
	var arriere: String = _pt("ac_arriere", M(0, 0, -D_AC + 1.6))
	ile._link(centre_p, arriere)
	var dehors: String = _pt("ac_dehors", M(0, 0, -D_AC - 1.6))
	ile._link(arriere, dehors)
	_spot("academie_parvis", M(4.0, 0, D_AC + 6.0), _f, "debout", parvis)
	_spot("academie_vestibule", M(1.2, 0, 2.6), -_r, "debout", centre_p)
	_academie_dedans()


## Dedans : le vestibule (un sol de marbre), la bibliothèque (les rayonnages, la table de lecture, la carte
## d'Ysmara), la salle de cours (les bancs, le pupitre, le tableau noir).
func _academie_dedans() -> void:
	var w: float = 0.6
	var li: float = L_AC - w
	var di: float = D_AC - w
	ile._disque(_k("marbre"), M(0, 0.036, 0), 2.4, BLANC, Color(0.85, 0.82, 0.92), 24)
	_bl("marbre", 0, 0.02, 0, CLOISON * 2.0, 0.02, di * 2.0, Color(0.9, 0.88, 0.95))
	_bl("bois", -(li + CLOISON) * 0.5, 0.02, 0, li - CLOISON, 0.02, di * 2.0, Color(0.5, 0.33, 0.2))
	_bl("bois", (li + CLOISON) * 0.5, 0.02, 0, li - CLOISON, 0.02, di * 2.0, Color(0.55, 0.38, 0.24))
	_bl("interieur", 0, H_AC - 0.1, 0, li * 2.0, 0.2, di * 2.0, CREME)
	# la bibliothèque : des rayonnages contre les murs
	var places: Array = []
	for zz in [-4.6, -2.0, 2.0, 4.6]:
		places.append([Vector2(-li + 0.3, zz), _r])
	for xx in [-10.6, -8.0, -5.4]:
		places.append([Vector2(xx, -di + 0.3), _f])
		places.append([Vector2(xx, di - 0.3), -_f])
	for pl in places:
		var p: Vector2 = pl[0]
		var d: Vector3 = pl[1]
		_rayonnage(M(p.x, 0, p.y), d)
	# la table de lecture, ses tabourets, ses lampes vertes
	_bl("bois", -8.0, 0.78, 0.0, 5.0, 0.08, 1.3, Color(0.45, 0.28, 0.16))
	for s in [-1.0, 1.0]:
		for xs in [-2.2, 2.2]:
			_bl("bois", -8.0 + xs, 0.38, s * 0.5, 0.1, 0.76, 0.1, Color(0.4, 0.25, 0.14))
		for xt in [-1.6, 0.0, 1.6]:
			_tube("bois", M(-8.0 + xt, 0, s * 1.15), M(-8.0 + xt, 0.46, s * 1.15), 0.22, 0.2, Color(0.45, 0.28, 0.16), 8)
			ile._collision_cylindre(M(-8.0 + xt, 0, s * 1.15), 0.22, 0.46)
	for xl in [-9.8, -8.0, -6.2]:
		_tube("or", M(xl, 0.82, 0), M(xl, 1.15, 0), 0.03, 0.03, OR, 5)
		_boule("ampoule", M(xl, 1.2, 0), Vector3(0.22, 0.1, 0.22), Color(0.4, 0.95, 0.55), 8)
	_bl_col(-8.0, 0.4, 0, 5.0, 0.8, 1.3)
	# la carte d'Ysmara (la planète plate) : une table ronde ; les cinq villes, dont l'île qui flotte
	var cc: Vector3 = M(-5.6, 0, 3.4)
	_tube("bois", cc, cc + Vector3(0, 0.85, 0), 0.18, 0.25, Color(0.45, 0.28, 0.16), 8)
	_tube("bois", cc + Vector3(0, 0.85, 0), cc + Vector3(0, 0.95, 0), 1.15, 1.15, Color(0.45, 0.28, 0.16), 24)
	ile._disque(_k("toile"), cc + Vector3(0, 0.955, 0), 1.08, Color(0.55, 0.75, 0.5), Color(0.35, 0.55, 0.85), 24)
	var villes: Array = [[Vector2(0.0, -0.6), Color(0.85, 0.95, 1.0)], [Vector2(-0.6, 0.1), Color(0.6, 0.3, 0.8)],
		[Vector2(0.6, 0.0), Color(0.6, 0.8, 1.0)], [Vector2(0.05, 0.62), Color(0.85, 0.65, 0.35)], [Vector2(-0.1, 0.1), Color(1.0, 0.7, 0.85)]]
	for v in villes:
		var pv: Vector2 = v[0]
		_boule("toile", cc + _r * pv.x + _f * pv.y + Vector3(0, 0.98, 0), Vector3(0.09, 0.04, 0.09), v[1], 6)
	_boule("gelee", cc + _r * -0.1 + _f * 0.1 + Vector3(0, 1.25, 0), Vector3(0.1, 0.06, 0.1), Color(1.0, 0.7, 0.85, 0.8), 6)
	ile._collision_cylindre(cc, 1.15, 0.95)
	carte = cc + _f * 1.6 - _r * 0.4
	# la salle de cours : trois rangs de bancs, le pupitre, le grand tableau noir
	for xr in [5.0, 6.7, 8.4]:
		for zs in [-2.3, 2.3]:
			_bl("bois", xr, 0.45, zs, 0.5, 0.08, 3.0, Color(0.5, 0.33, 0.2))
			_bl("bois", xr - 0.32, 0.7, zs, 0.08, 0.5, 3.0, Color(0.45, 0.3, 0.18))
			_bl("bois", xr + 0.55, 0.78, zs, 0.45, 0.06, 3.0, Color(0.5, 0.33, 0.2))
			_bl_col(xr + 0.1, 0.4, zs, 1.2, 0.8, 3.0)
	_bl("bois", 10.6, 0.6, 0, 0.7, 1.2, 1.0, Color(0.45, 0.28, 0.16))
	_bl("bois", 10.55, 1.24, 0, 0.8, 0.06, 1.1, Color(0.4, 0.25, 0.14))
	_bl_col(10.6, 0.6, 0, 0.7, 1.2, 1.0)
	_bl("bois", li - 0.06, 2.6, 0, 0.1, 2.8, 6.6, Color(0.4, 0.25, 0.14))
	_bl("noir", li - 0.12, 2.6, 0, 0.04, 2.4, 6.2, Color(0.08, 0.14, 0.1))
	# à la craie : deux soleils, une flèche, l'île, des lignes d'écriture
	var xt2: float = li - 0.15
	for sol in [[Vector2(-1.8, 3.2), 0.45], [Vector2(-0.6, 3.5), 0.3]]:
		var cs: Vector2 = sol[0]
		var rs: float = sol[1]
		for i in range(14):
			var a0: float = TAU * i / 14.0
			var a1: float = TAU * (i + 1) / 14.0
			_tube("noir", M(xt2, cs.y + sin(a0) * rs, cs.x + cos(a0) * rs), M(xt2, cs.y + sin(a1) * rs, cs.x + cos(a1) * rs), 0.018, 0.018, Color(0.95, 0.95, 0.92), 4)
	_tube("noir", M(xt2, 2.6, -1.2), M(xt2, 2.0, 0.6), 0.02, 0.02, Color(0.95, 0.95, 0.92), 4)
	_tube("noir", M(xt2, 2.0, 0.6), M(xt2, 2.2, 0.4), 0.02, 0.02, Color(0.95, 0.95, 0.92), 4)
	_tube("noir", M(xt2, 2.0, 0.6), M(xt2, 2.05, 0.35), 0.02, 0.02, Color(0.95, 0.95, 0.92), 4)
	for i2 in range(5):
		var lg: float = 1.4 + 0.5 * sin(i2 * 2.1)
		_tube("noir", M(xt2, 3.4 - i2 * 0.32, 1.0), M(xt2, 3.4 - i2 * 0.32, 1.0 + lg), 0.015, 0.015, Color(0.9, 0.9, 0.88), 4)
	tableau = M(li - 2.6, 0, 0)
	_lumiere(M(-8.0, 6.4, 0), Color(1.0, 0.92, 0.78), 11.0, 1.1)
	_lumiere(M(8.0, 6.4, 0), Color(1.0, 0.94, 0.84), 11.0, 1.0)
	# les places
	_spot("academie_lecture", M(-8.0, 0, 1.15), -_f, "lire", "ac_biblio")
	_spot("academie_lecture_2", M(-6.4, 0, -1.15), _f, "lire", "ac_biblio")
	_spot("academie_carte", M(-5.6, 0, 1.9), _f, "debout", "ac_biblio")
	_spot("academie_classe", M(10.0, 0, 0), -_r, "debout", "ac_classe")
	_spot("academie_eleve_1", M(5.1, 0, -2.3), _r, "assis", "ac_classe")
	_spot("academie_eleve_2", M(6.8, 0, 2.3), _r, "assis", "ac_classe")


## Un rayonnage de livres contre un mur (« d » : vers la salle) ; on peut en prendre un (blobs.gd).
func _rayonnage(p: Vector3, d: Vector3) -> void:
	var t: float = atan2(d.x, d.z)
	var x: Vector3 = d.cross(Vector3.UP).normalized()
	var bois := Color(0.4, 0.25, 0.14)
	ile._boite(_k("bois"), p + Vector3(0, 1.7, 0) - d * 0.22, Vector3(2.3, 3.4, 0.06), bois, t)
	for s in [-1.0, 1.0]:
		ile._boite(_k("bois"), p + x * s * 1.15 + Vector3(0, 1.7, 0), Vector3(0.08, 3.4, 0.5), bois, t)
	var cols: Array = [Color(0.55, 0.12, 0.15), Color(0.15, 0.25, 0.55), Color(0.2, 0.45, 0.25), Color(0.6, 0.45, 0.15), Color(0.35, 0.2, 0.45), Color(0.8, 0.75, 0.6)]
	for j in range(5):
		var y: float = 0.12 + j * 0.66
		ile._boite(_k("bois"), p + Vector3(0, y, 0), Vector3(2.3, 0.05, 0.5), bois, t)
		var xx: float = -1.05
		while xx < 1.0:
			var lg: float = _rng.randf_range(0.18, 0.4)
			var h: float = _rng.randf_range(0.38, 0.55)
			ile._boite(_k("toile"), p + x * (xx + lg * 0.5) + Vector3(0, y + 0.025 + h * 0.5, 0) - d * 0.02, Vector3(lg - 0.02, h, 0.36), cols[_rng.randi() % cols.size()], t)
			xx += lg + (0.12 if _rng.randf() < 0.08 else 0.0)
	ile._boite(_k("or"), p + Vector3(0, 3.42, 0) + d * 0.2, Vector3(2.35, 0.08, 0.1), OR, t)
	ile._collision_boite(p + Vector3(0, 1.7, 0), Vector3(2.3, 3.4, 0.5), t)
	livres.append(p + d * 1.2)


# =================================================================== l'observatoire (la tour, la rampe, la coupole)

## Un point de la rampe : « u » de 0 (en bas) à 1 (en haut), à « r » de l'axe de la tour, sur le dessus.
func _rampe_point(u: float, r: float) -> Vector3:
	var psi: float = _psi0 + RAMPE_TOURS * TAU * u
	var f: Vector3 = f_ac
	var rt := Vector3(f.z, 0.0, -f.x)
	return tour + (rt * cos(psi) + f * sin(psi)) * r + Vector3(0, H_TOUR * u, 0)


func etape_observatoire() -> void:
	_cle = "observatoire"
	_cadre(tour, f_ac)
	# la tour : un fût blanc, des bandes bleues, de petites fenêtres rondes le long de la rampe
	_tube("marbre", tour, tour + Vector3(0, H_TOUR, 0), R_TOUR, R_TOUR, BLANC, 32)
	ile._collision_cylindre(tour, R_TOUR, H_TOUR)
	for y in [0.4, 4.3, 8.6]:
		_tube("marbre", tour + Vector3(0, y, 0), tour + Vector3(0, y + 0.35, 0), R_TOUR + 0.04, R_TOUR + 0.04, BLEU, 32)
	_tube("or", tour + Vector3(0, H_TOUR - 0.3, 0), tour + Vector3(0, H_TOUR, 0), R_TOUR + 0.12, R_TOUR + 0.12, OR, 32)
	for i in range(7):
		var u: float = (float(i) + 0.6) / 7.0
		var q: Vector3 = _rampe_point(u, R_TOUR + 0.02) + Vector3(0, 1.6, 0)
		var dd: Vector3 = Vector3(q.x - tour.x, 0, q.z - tour.z).normalized()
		_rond("vitre", q, dd, 0.38, Color(1.0, 0.9, 0.7))
	# la rampe en spirale : chaque morceau, un prisme (le dessus en pente) ; le garde-corps dehors
	var col_rampe := Color(0.93, 0.9, 0.94)
	for i2 in range(RAMPE_N):
		var u0: float = float(i2) / RAMPE_N
		var u1: float = float(i2 + 1) / RAMPE_N
		var a0: Vector3 = _rampe_point(u0, RAMPE_IN)
		var b0: Vector3 = _rampe_point(u0, RAMPE_OUT)
		var a1: Vector3 = _rampe_point(u1, RAMPE_IN)
		var b1: Vector3 = _rampe_point(u1, RAMPE_OUT)
		var ep := Vector3(0, 0.4, 0)
		_prisme_pts([a0, b0, a1 + (a1 - a0) * 0.04, b1 + (b1 - b0) * 0.04, a0 - ep, b0 - ep, a1 - ep, b1 - ep])
		_quad("pave", a0 + Vector3(0, 0.02, 0), b0 + Vector3(0, 0.02, 0), a1 + Vector3(0, 0.02, 0), b1 + Vector3(0, 0.02, 0), col_rampe)
		_quad("marbre", a0 - ep, b0 - ep, a1 - ep, b1 - ep, BLANC)
		_quad("marbre", b0, b1, b0 - ep, b1 - ep, BLANC)
		if i2 >= 2:
			# le garde-corps (dehors) : un mur de collision, des balustres, la main courante d'or
			var m: Vector3 = (b0 + b1) * 0.5
			var dl: Vector3 = b1 - b0
			var dh := Vector3(dl.x, 0, dl.z)
			var tq: float = atan2(dh.x, dh.z) + PI * 0.5
			ile._collision_boite(m + Vector3(0, 0.55, 0), Vector3(dh.length() + 0.1, 1.6, 0.14), tq)
			_tube("or", b0 + Vector3(0, 1.0, 0), b1 + Vector3(0, 1.0, 0), 0.05, 0.05, OR, 5)
			_tube("marbre", b0, b0 + Vector3(0, 1.0, 0), 0.06, 0.05, BLANC, 5)
			_tube("marbre", (b0 + b1) * 0.5, (b0 + b1) * 0.5 + Vector3(0, 1.0, 0), 0.05, 0.04, BLANC, 5)
	# en haut, la rampe s'arrête net : une barrière au bout
	var fin_a: Vector3 = _rampe_point(1.0, RAMPE_IN)
	var fin_b: Vector3 = _rampe_point(1.0, RAMPE_OUT)
	var avant: Vector3 = _rampe_point(1.0, (RAMPE_IN + RAMPE_OUT) * 0.5) - _rampe_point(0.99, (RAMPE_IN + RAMPE_OUT) * 0.5)
	avant.y = 0.0
	avant = avant.normalized()
	var mb: Vector3 = (fin_a + fin_b) * 0.5 + avant * 0.15
	ile._collision_boite(mb + Vector3(0, 0.55, 0), Vector3(RAMPE_OUT - RAMPE_IN + 0.2, 1.6, 0.14), atan2(avant.x, avant.z))
	_tube("or", fin_a + avant * 0.15 + Vector3(0, 1.0, 0), fin_b + avant * 0.15 + Vector3(0, 1.0, 0), 0.05, 0.05, OR, 5)
	_tube("marbre", fin_b + avant * 0.15, fin_b + avant * 0.15 + Vector3(0, 1.0, 0), 0.06, 0.05, BLANC, 5)
	# la terrasse (le haut de la tour) : un sol de marbre, la rose des vents, le parapet (ouvert vers la rampe)
	var top: Vector3 = tour + Vector3(0, H_TOUR, 0)
	ile._disque(_k("marbre"), top + Vector3(0, 0.02, 0), R_TOUR, CREME, Color(0.88, 0.85, 0.92), 32)
	for k in range(8):
		var a: float = TAU * k / 8.0
		ile._bande(_k("or"), top, top + Vector3(cos(a), 0, sin(a)) * (R_TOUR - 0.4), 0.12, OR, 0.03)
	var dir_haut: Vector3 = Vector3(rampe_haut.x - tour.x, 0, rampe_haut.z - tour.z).normalized()
	var a_haut: float = atan2(dir_haut.z, dir_haut.x)
	var np: int = 28
	for k2 in range(np):
		var b: float = TAU * (k2 + 0.5) / np
		if absf(wrapf(b - a_haut, -PI, PI)) < 0.26:
			continue
		var pp: Vector3 = top + Vector3(cos(b), 0, sin(b)) * (R_TOUR - 0.15)
		var tq2: float = -b
		ile._collision_boite(pp + Vector3(0, 0.55, 0), Vector3(0.2, 1.1, 2.0 * (R_TOUR - 0.15) * sin(PI / np) + 0.06), tq2)
		var pa: Vector3 = top + Vector3(cos(b - PI / np), 0, sin(b - PI / np)) * (R_TOUR - 0.15)
		var pb: Vector3 = top + Vector3(cos(b + PI / np), 0, sin(b + PI / np)) * (R_TOUR - 0.15)
		_tube("or", pa + Vector3(0, 1.0, 0), pb + Vector3(0, 1.0, 0), 0.05, 0.05, OR, 5)
		_tube("marbre", pp, pp + Vector3(0, 1.0, 0), 0.06, 0.05, BLANC, 5)
	_coupole(top, dir_haut)
	# les chemins : du dos de l'Académie au pied de la rampe, la rampe, la terrasse, la coupole
	var pied: String = _pt("obs_pied", _rampe_point(0.0, (RAMPE_IN + RAMPE_OUT) * 0.5) + _f * 1.5)
	ile._link("ac_dehors", pied)
	ile._bande(_k("marbre"), M(0, 0, TOUR_RECUL - D_AC - 1.0), _rampe_point(0.0, (RAMPE_IN + RAMPE_OUT) * 0.5) + _f * 1.0, 2.6, CREME, 0.03)
	var prec: String = pied
	for j in range(1, 15):
		var nom: String = _pt("obs_r_%d" % j, _rampe_point(float(j) / 14.0, (RAMPE_IN + RAMPE_OUT) * 0.5))
		ile._link(prec, nom)
		prec = nom
	var terrasse: String = _pt("obs_terrasse", top + dir_haut * 3.9)
	ile._link(prec, terrasse)
	var dedans_c: String = _pt("obs_coupole", top + dir_haut * 1.2)
	ile._link(terrasse, dedans_c)
	_spot("observatoire", top + dir_haut * 1.75, -dir_haut, "debout", dedans_c)
	var cote: Vector3 = (dir_haut.rotated(Vector3.UP, 0.75)).normalized()
	_spot("observatoire_terrasse", top + cote * 4.1, cote, "debout", terrasse)
	lunette = top + dir_haut * 1.75
	_lumiere(top + Vector3(0, 2.4, 0), Color(1.0, 0.72, 0.6), 6.5, 0.7)


## La coupole : un petit tambour blanc (une porte vers la rampe), le dôme bleu nuit fendu de noir, la grande
## lunette de cuivre qui sort par la fente.
func _coupole(top: Vector3, vers_porte: Vector3) -> void:
	var n: int = 20
	var h: float = 2.5
	var a_porte: float = atan2(vers_porte.z, vers_porte.x)
	for k in range(n):
		var b: float = TAU * (k + 0.5) / n
		var ouvert: bool = absf(wrapf(b - a_porte, -PI, PI)) < 0.3
		var d := Vector3(cos(b), 0, sin(b))
		var corde: float = 2.0 * R_COUPOLE * sin(PI / n) + 0.08
		var tq: float = atan2(d.x, d.z)
		if ouvert:
			ile._boite(_k("marbre"), top + d * R_COUPOLE + Vector3(0, 2.3 + (h - 2.3) * 0.5, 0), Vector3(corde, h - 2.3, 0.22), BLANC, tq)
			continue
		ile._boite(_k("marbre"), top + d * R_COUPOLE + Vector3(0, h * 0.5, 0), Vector3(corde, h, 0.22), BLANC, tq)
		ile._collision_boite(top + d * R_COUPOLE + Vector3(0, h * 0.5, 0), Vector3(corde, h, 0.22), tq)
	_cercle("or", top + Vector3(0, h, 0), R_COUPOLE + 0.12, 0.08, OR, 24)
	_revolution("marbre", top + Vector3(0, h, 0), _profil_dome(R_COUPOLE + 0.1, R_COUPOLE, 8), BLEU_NUIT.lightened(0.15), 24)
	# la fente (du côté opposé à la porte), la lunette pointée vers elle
	var vers_fente: Vector3 = -vers_porte
	for i in range(8):
		var t0: float = float(i) / 8.0
		var t1: float = float(i + 1) / 8.0
		var r0: float = (R_COUPOLE + 0.13) * cos(t0 * PI * 0.5)
		var r1: float = (R_COUPOLE + 0.13) * cos(t1 * PI * 0.5)
		var y0: float = h + R_COUPOLE * sin(t0 * PI * 0.5)
		var y1: float = h + R_COUPOLE * sin(t1 * PI * 0.5)
		var x: Vector3 = vers_fente.cross(Vector3.UP).normalized() * 0.42
		_quad("noir", top + vers_fente * r0 - x + Vector3(0, y0, 0), top + vers_fente * r0 + x + Vector3(0, y0, 0),
			top + vers_fente * r1 - x + Vector3(0, y1, 0), top + vers_fente * r1 + x + Vector3(0, y1, 0), Color(0.02, 0.02, 0.05))
	var cuivre := Color(0.85, 0.55, 0.3)
	var pied: Vector3 = top + vers_fente * 0.2
	_tube("or", pied, pied + Vector3(0, 1.2, 0), 0.32, 0.22, cuivre, 10)
	ile._collision_cylindre(pied, 0.35, 1.3)
	var axe: Vector3 = (vers_fente * 0.75 + Vector3.UP * 0.66).normalized()
	var c: Vector3 = pied + Vector3(0, 1.9, 0)
	_tube("or", c - axe * 1.6, c + axe * 2.9, 0.22, 0.34, cuivre, 14)
	_cercle_debout("or", c + axe * 2.9, axe.cross(Vector3.UP).normalized(), axe.cross(axe.cross(Vector3.UP)).normalized(), 0.36, 0.05, OR, 14)
	_tube("or", c - axe * 1.6, c - axe * 1.95, 0.08, 0.06, Color(0.3, 0.25, 0.2), 8)
	_cercle_debout("or", c, axe.cross(Vector3.UP).normalized(), Vector3.UP, 0.4, 0.06, OR, 14)
