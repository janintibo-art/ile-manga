extends Node3D
## V264 : le royaume qui rayonne. Le Port des Nuages, au bord ouest de Haute-Gelée (entre la rigole de
## l'ouest et l'avenue du Quartier des Artisans) : une esplanade de marbre et sa rose des vents, cinq passerelles
## au-dessus du vide (une bulle volante à chacune : Pogo-les-Glaces, Mycélia, Lunegarde, le Grand Tour,
## Grouillebourg, Vertige), la capitainerie et son phare, l'entrepôt et la grue, le tableau des départs, l'étal de Pistache,
## les drapeaux des cinq peuples. Fermé (Gloup XII l'avait fermé), il dort sous les ronces de nuage ; rouvert
## (la page arrachée portée au roi), les bulles reviennent, et volent dans le ciel autour de l'île.
## L'allée des Ambassades y mène depuis le rond : quatre ambassades (les Givrés, les Nyctals, les Trognes, les
## Éclats), chacune dans le style de son peuple.
## Les voyages : on monte dans une bulle, elle part tout droit, fait le tour de l'île au large (jamais à travers
## les quartiers ni l'île), descend vers la ville et se pose au bord (un fondu : on descend à côté de l'œil de
## pierre) ; le Grand Tour revient au quai. Le joueur est porté comme dans le 4x4 (planete.nous_porte).

const Blob = preload("res://scripts/pnj/pnj_blob_v257.gd")

const BLANC := Color(0.97, 0.95, 1.0)
const CREME := Color(0.97, 0.92, 0.84)
const OR := Color(1.0, 0.8, 0.3)
const BLEU := Color(0.16, 0.22, 0.68)
const ROUGE := Color(0.72, 0.12, 0.2)
const PAVE := Color(0.95, 0.91, 0.95)
const NUAGE := Color(0.9, 0.88, 0.96)
const RONCE := Color(0.42, 0.36, 0.52)

const AXE := 3.57                  # l'angle du port (vers l'ouest), depuis le milieu de l'île
const R_O := 126.0                 # le milieu de l'esplanade
const QUAI_Z := 17.0               # le bord du quai (le vide au-delà)
const DEMI_L := 27.0               # la demi-largeur de l'esplanade
const PASSERELLE := 7.0            # la longueur d'une passerelle
const NACELLE_Z := 25.6            # le milieu de la nacelle d'une bulle à quai
const R_NACELLE := 1.15
const POSTES := [[-22.5, "pogo"], [-13.5, "mycelia"], [-4.5, "lunegarde"], [4.5, "tour"], [13.5, "grouillebourg"], [22.5, "vertige"]]
const VILLES := {"pogo": "Pogo-les-Glaces", "mycelia": "Mycélia", "lunegarde": "Lunegarde", "grouillebourg": "Grouillebourg", "vertige": "Vertige", "tour": "le Grand Tour"}
const COULEURS := {"pogo": Color(0.6, 0.85, 1.0), "mycelia": Color(0.75, 0.55, 1.0), "lunegarde": Color(0.5, 0.6, 1.0), "tour": Color(1.0, 0.6, 0.8), "grouillebourg": Color(1.0, 0.7, 0.35), "vertige": Color(0.55, 1.0, 0.85)}
## Les ambassades : [peuple, x, z (dans l'axe de l'allée), couleur, couleur 2]
const AMBASSADES := [["givres", -12.5, -37.0, Color(0.85, 0.95, 1.0), Color(0.45, 0.75, 1.0)],
	["nyctals", 12.5, -37.0, Color(0.55, 0.35, 0.85), Color(0.55, 1.0, 0.8)],
	["trognes", -12.5, -22.0, Color(0.62, 0.42, 0.26), Color(0.95, 0.55, 0.15)],
	["eclats", 12.5, -22.0, Color(0.45, 0.5, 0.62), Color(0.6, 0.85, 1.0)]]
const ALLEE_Z0 := -77.0            # le début de l'allée (près du rond)
const R_TOUR := 330.0              # le tour de l'île, au large (au-delà des quartiers et des îlots)
const V_BULLE := 34.0              # m/s, la vitesse de croisière d'une bulle
const ACCEL := 6.0                 # m/s², au départ, à l'arrivée

var ile: Node3D
var blobs: Node
var ouvert: bool = false
var o := Vector3.ZERO              # le milieu de l'esplanade (au sol)
var f := Vector3.ZERO              # vers le vide (dehors)
var r := Vector3.ZERO              # le long du quai
var postes: Array = []             # [{id, x, quai (le bout de la passerelle), nacelle, bulle (Node3D)}]
var capitainerie := Vector3.ZERO   # sa porte
var tableau := Vector3.ZERO        # où l'on se tient pour lire le tableau des départs
var etal := Vector3.ZERO           # l'étal de Pistache
var ambassades: Dictionary = {}    # peuple -> {centre, porte, face, plaque}
var bulles_ciel: Array = []        # [nœud, rayon, hauteur, vitesse, phase]
var vols: Dictionary = {}          # destination -> nombre de voyages
var vol: Dictionary = {}           # le voyage en cours : {id, pts, acc, s, v, total, poste, fin, face, yaw, cam_y0, fondu}
var _ronces: Array = []            # [MeshInstance3D] (trouvés après la construction)
var _murs: Array = []              # [CollisionShape3D] : les ronces ferment les passerelles
var _drapeaux: Array = []
var _t: float = 0.0
var _cle: String = ""
var _o := Vector3.ZERO
var _f := Vector3(0, 0, 1)
var _r := Vector3(1, 0, 0)
var _rng := RandomNumberGenerator.new()
var _cam_avant: float = 0.0


# =================================================================== la géométrie (connue dès le début)

func preparer(i: Node3D) -> void:
	ile = i
	name = "Port_v264"
	_rng.seed = 2640
	f = Vector3(cos(AXE), 0.0, sin(AXE))
	r = Vector3(f.z, 0.0, -f.x)
	o = ile.A(AXE, R_O)
	_cadre(o, f)
	postes.clear()
	for p in POSTES:
		var x: float = float(p[0])
		postes.append({"id": str(p[1]), "x": x, "quai": M(x, 0.05, QUAI_Z + PASSERELLE - 1.2), "nacelle": M(x, 0.05, NACELLE_Z), "bulle": null})
	capitainerie = M(-26.0, 0, 4.0)
	tableau = M(0, 0, 4.0)
	etal = M(14.0, 0, -9.0)
	ambassades.clear()
	for a in AMBASSADES:
		var c: Vector3 = M(float(a[1]), 0, float(a[2]))
		var face: Vector3 = -r * signf(float(a[1]))
		ambassades[str(a[0])] = {"centre": c, "face": face, "porte": c + face * 3.2, "plaque": c + face * 3.4 + r * 1.6 * signf(float(a[1]))}


## Les coordonnées de l'esplanade : x le long du quai, y en haut, z vers le vide.
func L(p: Vector3) -> Vector2:
	var d: Vector3 = p - o
	return Vector2(d.dot(r), d.dot(f))


## Hors du port, de l'allée, des ambassades (les arbres, les fleurs, les mares) ?
func libre_ile(p: Vector3, marge: float) -> bool:
	var l: Vector2 = L(p)
	if absf(l.x) < DEMI_L + 9.0 + marge and l.y > -19.0 - marge and l.y < QUAI_Z + 12.0:
		return false
	if absf(l.x) < 3.2 + marge and l.y > ALLEE_Z0 - 2.0 and l.y < -15.0:
		return false
	for a in ambassades.values():
		var c: Vector3 = a["centre"]
		if Vector2(p.x - c.x, p.z - c.z).length() < 6.5 + marge:
			return false
	return true


## La balustrade du bord s'ouvre sur le quai (le quai a la sienne, ouverte aux passerelles).
func ouverture(p: Vector3) -> bool:
	var l: Vector2 = L(p)
	return absf(l.x) < DEMI_L + 0.5 and l.y > 8.0


## Sur l'esplanade, sur une passerelle (sur l'île, pour blobs.gd) ?
func contains(p: Vector3) -> bool:
	var l: Vector2 = L(p)
	return absf(l.x) < DEMI_L + 1.0 and l.y > -18.0 and l.y < QUAI_Z + PASSERELLE + 1.5 and absf(p.y - o.y) < 6.0


func zone_at(p: Vector3) -> String:
	if absf(p.y - o.y) > 14.0:
		return ""
	for k in ambassades:
		var c: Vector3 = ambassades[k]["centre"]
		if Vector2(p.x - c.x, p.z - c.z).length() < 7.5:
			return "hg_amb_" + str(k)
	var l: Vector2 = L(p)
	if absf(l.x) < DEMI_L + 9.0 and l.y > -18.0 and l.y < QUAI_Z + PASSERELLE + 4.0:
		return "hg_port"
	if absf(l.x) < 18.0 and l.y > ALLEE_Z0 and l.y <= -18.0:
		return "hg_ambassades"
	return ""


# =================================================================== les petits outils

func _cadre(c: Vector3, fd: Vector3) -> void:
	_o = c
	_f = Vector3(fd.x, 0.0, fd.z).normalized()
	_r = Vector3(_f.z, 0.0, -_f.x)


func M(x: float, y: float, z: float) -> Vector3:
	return _o + _r * x + Vector3.UP * y + _f * z


func _tour_f() -> float:
	return atan2(_f.x, _f.z)


func _k(cle: String) -> String:
	return cle + "|" + _cle


func _bl(cle: String, x: float, y: float, z: float, sx: float, sy: float, sz: float, col: Color) -> void:
	ile._boite(_k(cle), M(x, y, z), Vector3(sx, sy, sz), col, _tour_f())


func _bl_col(x: float, y: float, z: float, sx: float, sy: float, sz: float) -> CollisionShape3D:
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(sx, sy, sz)
	cs.shape = b
	ile._corps.add_child(cs)
	cs.global_transform = Transform3D(Basis(Vector3.UP, _tour_f()), M(x, y, z))
	return cs


func _tube(cle: String, a: Vector3, b: Vector3, r0: float, r1: float, col: Color, n: int = 8) -> void:
	ile._tube(_k(cle), a, b, r0, r1, col, n)


func _boule(cle: String, c: Vector3, s: Vector3, col: Color, n: int = 8) -> void:
	ile._boule(_k(cle), c, s, col, n)


func _tri(cle: String, a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	# (une clé déjà complète, « matière|morceau » : telle quelle)
	var st: SurfaceTool = ile._outil(cle if "|" in cle else _k(cle))
	st.set_color(col)
	for v in [a, b, c]:
		st.add_vertex(v)


func _quad(cle: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	_tri(cle, a, b, c, col)
	_tri(cle, a, c, d, col)


## Un volume de révolution (le profil : [Vector2(rayon, hauteur)] de bas en haut).
func _revolution(cle: String, c: Vector3, profil: Array, col: Color, n: int = 20) -> void:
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
			else:
				for v2 in [q00, q10, q01, q01, q10, q11]:
					st.add_vertex(v2)


static func _goutte(R: float, H: float) -> Array:
	var pr: Array = []
	for i in range(11):
		var t: float = float(i) / 10.0
		pr.append(Vector2(Blob.rayon_goutte(t) * R, t * H))
	return pr


func _pt(nom: String, p: Vector3) -> String:
	return ile._pt(nom, Vector3(p.x, p.y + 0.05, p.z))


func _spot(nom: String, pos: Vector3, face: Vector3, pose: String, noeud: String) -> void:
	face.y = 0.0
	var ici: String = ile._pt("s_" + nom, Vector3(pos.x, pos.y + 0.05, pos.z))
	ile._link(ici, noeud)
	ile.spots[nom] = {"pos": pos, "face": face.normalized() if face.length() > 0.01 else Vector3(0, 0, 1), "pose": pose, "node": ici}


func _drapeau(pied: Vector3, h: float, col: Color, col2: Color, cle: String) -> void:
	_tube("or", pied, pied + Vector3(0, h, 0), 0.06, 0.045, OR, 6)
	ile._boule(_k("or"), pied + Vector3(0, h + 0.12, 0), Vector3.ONE * 0.14, OR, 6)
	var haut: Vector3 = pied + Vector3(0, h - 0.15, 0)
	var x: Vector3 = _r * 1.5
	var bas: Vector3 = Vector3(0, -0.95, 0)
	_quad(cle, haut, haut + x, haut + x + bas, haut + bas, col)
	_quad(cle, haut + _f * 0.01 + Vector3(0, -0.32, 0), haut + x + _f * 0.01 + Vector3(0, -0.32, 0), haut + x + _f * 0.01 + Vector3(0, -0.6, 0), haut + _f * 0.01 + Vector3(0, -0.6, 0), col2)


# =================================================================== le port

func etape_port() -> void:
	_cle = "port"
	_cadre(o, f)
	# l'esplanade : un dallage clair, des bandes bleues, une rose des vents au milieu
	var st: SurfaceTool = ile._outil(_k("pave"))
	st.set_color(PAVE)
	var c0: Vector3 = M(-DEMI_L, 0.035, -16.0)
	var c1: Vector3 = M(DEMI_L, 0.035, -16.0)
	var c2: Vector3 = M(DEMI_L, 0.035, QUAI_Z)
	var c3: Vector3 = M(-DEMI_L, 0.035, QUAI_Z)
	for v in [c0, c2, c1, c0, c3, c2]:
		st.add_vertex(v)
	for x in [-18.0, -6.0, 6.0, 18.0]:
		ile._bande(_k("pave"), M(x, 0, -16.0), M(x, 0, QUAI_Z), 0.5, BLEU.lightened(0.35), 0.045)
	ile._bande(_k("pave"), M(-DEMI_L, 0, -16.0), M(DEMI_L, 0, -16.0), 0.6, BLEU.lightened(0.2), 0.045)
	ile._disque(_k("marbre"), M(0, 0.05, -4.0), 5.2, BLANC, BLANC.darkened(0.06), 32)
	ile._anneau(_k("or"), M(0, 0.055, -4.0), 5.0, 5.3, OR, 40)
	for k in range(8):
		var a: float = TAU * k / 8.0
		var lg: float = 4.6 if k % 2 == 0 else 2.8
		var p: Vector3 = M(0, 0.06, -4.0)
		var d: Vector3 = _r * cos(a) + _f * sin(a)
		var e: Vector3 = d.cross(Vector3.UP) * 0.55
		_tri("marbre", p + e, p + d * lg, p - e, BLEU if k % 2 == 0 else OR)
	# le dessous du quai qui dépasse du bord (une dalle épaisse, qui porte)
	_bl("marbre", 0, -0.45, QUAI_Z - 4.5, DEMI_L * 2.0, 0.9, 9.0, BLANC.darkened(0.05))
	_bl_col(0, -0.45, QUAI_Z - 4.5, DEMI_L * 2.0, 0.98, 9.0)
	# le bord du quai : une bordure de marbre, une balustrade d'or (ouverte aux cinq passerelles)
	var bords: Array = [-DEMI_L]
	for p2 in postes:
		bords.append(float(p2["x"]) - 1.2)
		bords.append(float(p2["x"]) + 1.2)
	bords.append(DEMI_L)
	for i in range(0, bords.size(), 2):
		var xa: float = bords[i]
		var xb: float = bords[i + 1]
		var xm: float = (xa + xb) * 0.5
		var lg2: float = xb - xa
		_bl("marbre", xm, 0.12, QUAI_Z - 0.2, lg2, 0.24, 0.4, BLANC)
		_tube("or", M(xa, 1.0, QUAI_Z - 0.2), M(xb, 1.0, QUAI_Z - 0.2), 0.045, 0.045, OR, 5)
		_tube("or", M(xa, 0.55, QUAI_Z - 0.2), M(xb, 0.55, QUAI_Z - 0.2), 0.03, 0.03, OR, 5)
		var n: int = maxi(int(lg2 / 1.4), 1)
		for j in range(n + 1):
			var xp: float = lerpf(xa, xb, float(j) / n)
			_tube("or", M(xp, 0.24, QUAI_Z - 0.2), M(xp, 1.0, QUAI_Z - 0.2), 0.035, 0.035, OR, 5)
		_bl_col(xm, 0.8, QUAI_Z - 0.2, lg2, 1.6, 0.35)
	# les côtés de l'esplanade, au bord (jusqu'à la balustrade de l'île)
	for s in [-1.0, 1.0]:
		_tube("or", M(s * DEMI_L, 1.0, 8.0), M(s * DEMI_L, 1.0, QUAI_Z - 0.2), 0.045, 0.045, OR, 5)
		for zp in [8.0, 12.5, QUAI_Z - 0.2]:
			_tube("or", M(s * DEMI_L, 0, zp), M(s * DEMI_L, 1.0, zp), 0.035, 0.035, OR, 5)
		_bl_col(s * DEMI_L, 0.8, (8.0 + QUAI_Z) * 0.5, 0.35, 1.6, QUAI_Z - 8.0)
	_passerelles()
	_capitainerie()
	_entrepot()
	_tableau_departs()
	_etal_pistache()
	# les bancs face au vide, les réverbères, les drapeaux des cinq peuples (le drapeau des Blobs au milieu)
	for s2 in [-1.0, 1.0]:
		ile._banc(M(s2 * 9.0, 0, 11.0), _f)
		ile._reverbere(M(s2 * 12.0, 0, 6.0))
		ile._reverbere(M(s2 * 23.0, 0, -13.0))
	_drapeau(M(0, 0, -14.0), 7.5, BLEU, OR, "toile")
	var peuples: Array = [["givres", -14.0], ["nyctals", -7.0], ["trognes", 7.0], ["eclats", 14.0]]
	for pp in peuples:
		var a2: Array = []
		for aa in AMBASSADES:
			if str(aa[0]) == str(pp[0]):
				a2 = aa
		_drapeau(M(float(pp[1]), 0, -14.0), 6.5, a2[3], a2[4], "toile|drapeaux_port")
	ile._lampe(M(0, 4.5, 2.0), Color(1.0, 0.88, 0.65), 22.0)
	_ronces_port()
	_chemins_port()


## Les cinq passerelles : un plancher crème, des rambardes d'or, un mât d'amarrage au bout ; dessous, des
## jambes de force jusqu'à la falaise.
func _passerelles() -> void:
	for p in postes:
		var x: float = p["x"]
		var z0: float = QUAI_Z - 0.4
		var z1: float = QUAI_Z + PASSERELLE
		_bl("bois", x, -0.06, (z0 + z1) * 0.5, 2.0, 0.22, z1 - z0, CREME)
		_bl_col(x, -0.1, (z0 + z1) * 0.5, 2.0, 0.3, z1 - z0)
		for s in [-1.0, 1.0]:
			_tube("or", M(x + s, 1.0, z0), M(x + s, 1.0, z1), 0.04, 0.04, OR, 5)
			_tube("or", M(x + s, 0.5, z0), M(x + s, 0.5, z1), 0.03, 0.03, OR, 5)
			for j in range(6):
				var zp: float = lerpf(z0 + 0.3, z1, float(j) / 5.0)
				_tube("or", M(x + s, 0.05, zp), M(x + s, 1.0, zp), 0.03, 0.03, OR, 5)
			_bl_col(x + s * 1.05, 0.8, (z0 + z1) * 0.5, 0.2, 1.6, z1 - z0)
			# les jambes de force
			_tube("bois", M(x + s * 0.8, -0.15, z1 - 0.6), M(x + s * 0.8, -5.5, QUAI_Z - 2.0), 0.09, 0.12, CREME.darkened(0.15), 6)
		# le bout : une barre, et le mât d'amarrage
		_tube("or", M(x - 1.0, 1.0, z1), M(x + 1.0, 1.0, z1), 0.045, 0.045, OR, 5)
		_bl_col(x, 0.8, z1 + 0.05, 2.2, 1.6, 0.2)
		var mat: Vector3 = M(x + 1.6, 0, z1 - 0.9)
		_tube("or", mat + Vector3(0, -0.2, 0), mat + Vector3(0, 7.2, 0), 0.08, 0.06, OR, 8)
		ile._anneau(_k("or"), mat + Vector3(0, 7.0, 0), 0.18, 0.28, OR, 10)
		ile._boule(_k("or"), mat + Vector3(0, 7.35, 0), Vector3.ONE * 0.16, OR, 6)
		# une plaque à l'entrée de la passerelle : la couleur de la destination
		var col: Color = COULEURS[str(p["id"])]
		_bl("toile", x - 1.35, 1.5, QUAI_Z - 0.3, 0.06, 0.5, 0.7, col)
		_tube("or", M(x - 1.35, 0, QUAI_Z - 0.3), M(x - 1.35, 1.3, QUAI_Z - 0.3), 0.03, 0.03, OR, 5)


## La capitainerie : une tour ronde, blanche à bandes bleues, sa galerie d'or, la lanterne du phare.
func _capitainerie() -> void:
	var c: Vector3 = M(-30.0, 0, 4.0)
	var rr: float = 3.4
	var h: float = 9.0
	for j in range(6):
		var y0: float = h * j / 6.0
		_revolution("marbre", c, [Vector2(rr, y0), Vector2(rr - 0.02, y0 + h / 6.0)], BLANC if j % 2 == 0 else BLEU.lightened(0.25), 24)
	_revolution("or", c + Vector3(0, h, 0), [Vector2(rr + 0.6, 0.0), Vector2(rr + 0.6, 0.18), Vector2(0.0, 0.18)], OR, 24)
	for k in range(16):
		var a: float = TAU * k / 16.0
		_tube("or", c + Vector3(cos(a) * (rr + 0.5), h + 0.18, sin(a) * (rr + 0.5)), c + Vector3(cos(a) * (rr + 0.5), h + 1.1, sin(a) * (rr + 0.5)), 0.03, 0.03, OR, 4)
	ile._anneau(_k("or"), c + Vector3(0, h + 1.1, 0), rr + 0.45, rr + 0.55, OR, 24)
	_revolution("vitre", c + Vector3(0, h + 0.18, 0), [Vector2(1.6, 0.0), Vector2(1.6, 2.2)], Color(1.0, 0.95, 0.75), 16)
	_revolution("marbre", c + Vector3(0, h + 2.38, 0), [Vector2(1.9, 0.0), Vector2(1.2, 0.8), Vector2(0.0, 1.5)], BLEU, 16)
	_revolution("or", c + Vector3(0, h + 3.8, 0), _goutte(0.35, 0.9), OR, 12)
	ile._lampe(c + Vector3(0, h + 1.3, 0), Color(1.0, 0.9, 0.6), 30.0)
	# la porte, vers l'esplanade (sombre : on n'entre pas), deux fenêtres
	var cote: Vector3 = _r
	var porte: Vector3 = c + cote * (rr + 0.02)
	ile._boite(_k("noir"), porte + Vector3(0, 1.2, 0), Vector3(0.05, 2.3, 1.3), Color(0.04, 0.04, 0.08), atan2(_f.x, _f.z))
	for s in [-1.0, 1.0]:
		ile._boite(_k("or"), porte + Vector3(0, 1.2, 0) + _f * s * 0.72, Vector3(0.1, 2.5, 0.12), OR, atan2(_f.x, _f.z))
	for y2 in [4.5, 7.0]:
		ile._boite(_k("vitre"), c + cote * (rr + 0.02) + Vector3(0, y2, 0), Vector3(0.05, 1.0, 0.7), Color(1.0, 0.92, 0.7), atan2(_f.x, _f.z))
	ile._collision_cylindre(c, rr, h + 3.5)
	capitainerie = porte + cote * 1.3
	_spot("port_capitainerie", porte + cote * 1.5 + _f * 1.6, cote, "debout", "")


## L'entrepôt (ouvert sur l'esplanade) : des caisses, des tonneaux, des filets ; la grue, au bord du quai.
func _entrepot() -> void:
	var x0: float = 31.0
	var w: float = 3.2
	var l: float = 6.5
	var h: float = 4.2
	_bl("pierre", x0 + w, h * 0.5, 2.0, 0.4, h, l * 2.0, CREME)
	_bl_col(x0 + w, h * 0.5, 2.0, 0.4, h, l * 2.0)
	for s in [-1.0, 1.0]:
		_bl("pierre", x0, h * 0.5, 2.0 + s * l, w * 2.0, h, 0.4, CREME)
		_bl_col(x0, h * 0.5, 2.0 + s * l, w * 2.0, h, 0.4)
	# le toit (deux pans bleus), la poutre d'or
	for s2 in [-1.0, 1.0]:
		var a: Vector3 = M(x0 - w - 0.6, h, 2.0 + s2 * (l + 0.5))
		var b: Vector3 = M(x0 + w + 0.6, h, 2.0 + s2 * (l + 0.5))
		var a2: Vector3 = M(x0 - w - 0.6, h + 1.6, 2.0)
		var b2: Vector3 = M(x0 + w + 0.6, h + 1.6, 2.0)
		_quad("marbre", a, b, b2, a2, BLEU)
	_tube("or", M(x0 - w - 0.6, h + 1.6, 2.0), M(x0 + w + 0.6, h + 1.6, 2.0), 0.08, 0.08, OR, 6)
	_bl("toile", x0 - w - 0.05, h - 0.5, 2.0, 0.08, 0.8, l * 1.6, BLEU)
	# les caisses, les tonneaux
	var caisses: Array = [[x0 + 1.6, -2.5, 1.2], [x0 + 1.6, -1.1, 1.0], [x0 + 1.6, -1.8, 0.9], [x0 + 2.0, 4.5, 1.2], [x0 + 0.6, 5.6, 1.0], [x0 - 1.6, 6.2, 0.8], [x0 + 2.0, 6.5, 1.0]]
	for cz in caisses:
		var y: float = 0.5 * float(cz[2])
		if cz == caisses[2]:
			y = 1.0 + 0.45
		_bl("bois", cz[0], y, cz[1], cz[2], cz[2], cz[2], Color(0.72, 0.52, 0.32))
		_bl("or", cz[0], y, cz[1], float(cz[2]) + 0.02, 0.08, float(cz[2]) + 0.02, OR.darkened(0.3))
	_bl_col(x0 + 1.6, 0.8, -1.8, 1.4, 1.6, 3.2)
	_bl_col(x0 + 1.3, 0.6, 5.7, 3.0, 1.2, 2.8)
	for k in range(4):
		var tp: Vector3 = M(x0 - 1.5 + (k % 2) * 0.9, 0, -3.5 + floorf(k / 2.0) * 0.9)
		_tube("bois", tp, tp + Vector3(0, 1.0, 0), 0.38, 0.38, Color(0.55, 0.34, 0.2), 10)
		ile._anneau(_k("or"), tp + Vector3(0, 0.25, 0), 0.37, 0.41, OR.darkened(0.3), 12)
		ile._anneau(_k("or"), tp + Vector3(0, 0.78, 0), 0.37, 0.41, OR.darkened(0.3), 12)
	_bl_col(x0 - 1.05, 0.5, -3.05, 1.8, 1.0, 1.8)
	# la grue : un pied, un mât, une flèche au-dessus du vide, une caisse qui pend
	var g: Vector3 = M(25.6, 0, 11.5)
	_tube("pierre", g, g + Vector3(0, 0.6, 0), 1.0, 1.0, BLANC, 12)
	_tube("or", g + Vector3(0, 0.6, 0), g + Vector3(0, 7.0, 0), 0.18, 0.14, OR, 8)
	var bout: Vector3 = M(28.5, 7.2, 18.5)
	_tube("bois", g + Vector3(0, 6.8, 0) - _f * 2.0, bout, 0.14, 0.1, Color(0.6, 0.4, 0.24), 6)
	_tube("or", g + Vector3(0, 7.8, 0), bout, 0.03, 0.03, OR, 4)
	_tube("or", g + Vector3(0, 7.0, 0), g + Vector3(0, 7.8, 0), 0.08, 0.06, OR, 6)
	_tube("pierre", bout, bout - Vector3(0, 3.2, 0), 0.02, 0.02, Color(0.3, 0.28, 0.3), 4)
	ile._boite(_k("bois"), bout - Vector3(0, 3.7, 0), Vector3(1.0, 1.0, 1.0), Color(0.72, 0.52, 0.32), _tour_f() + 0.3)
	ile._collision_cylindre(g, 1.0, 2.0)
	_spot("port_grue", M(23.0, 0, 9.5), _f, "debout", "")


## Le tableau des départs (tourné vers l'esplanade) : cinq lignes, cinq couleurs.
func _tableau_departs() -> void:
	var c: Vector3 = M(0, 0, 6.2)
	for s in [-1.0, 1.0]:
		_tube("or", c + _r * s * 2.1, c + _r * s * 2.1 + Vector3(0, 3.4, 0), 0.08, 0.07, OR, 6)
	ile._boite(_k("marbre"), c + Vector3(0, 2.2, 0), Vector3(4.2, 2.4, 0.12), BLEU.darkened(0.25), _tour_f())
	ile._boite(_k("or"), c + Vector3(0, 3.5, 0), Vector3(4.4, 0.3, 0.16), OR, _tour_f())
	for i in range(postes.size()):
		var y: float = 3.1 - i * 0.38
		var col: Color = COULEURS[str(postes[i]["id"])]
		ile._boite(_k("toile"), c + Vector3(0, y, 0) - _f * 0.08 - _r * 1.6, Vector3(0.5, 0.26, 0.02), col, _tour_f())
		ile._boite(_k("toile"), c + Vector3(0, y, 0) - _f * 0.08 + _r * 0.35, Vector3(3.0, 0.16, 0.02), Color(0.95, 0.95, 1.0), _tour_f())
	ile._collision_boite(c + Vector3(0, 2.2, 0), Vector3(4.4, 4.4, 0.3), _tour_f())
	tableau = c - _f * 1.6
	_spot("port_tableau", c - _f * 2.0 + _r * 2.6, _f, "debout", "")


## L'étal de Pistache : un comptoir, un auvent rayé rose et blanc, une enseigne (« Vous êtes monté ! »).
func _etal_pistache() -> void:
	var c: Vector3 = M(14.0, 0, -9.0)
	ile._boite(_k("bois"), c + Vector3(0, 0.5, 0), Vector3(2.6, 1.0, 0.8), CREME, _tour_f())
	ile._boite(_k("or"), c + Vector3(0, 1.02, 0), Vector3(2.7, 0.06, 0.9), OR, _tour_f())
	ile._collision_boite(c + Vector3(0, 0.5, 0), Vector3(2.6, 1.0, 0.8), _tour_f())
	for s in [-1.0, 1.0]:
		_tube("or", c + _r * s * 1.3 - _f * 0.9, c + _r * s * 1.3 - _f * 0.9 + Vector3(0, 2.6, 0), 0.04, 0.04, OR, 5)
		_tube("or", c + _r * s * 1.3 + _f * 0.4, c + _r * s * 1.3 + _f * 0.4 + Vector3(0, 2.2, 0), 0.04, 0.04, OR, 5)
	for k in range(6):
		var x0: float = -1.4 + k * (2.8 / 6.0)
		var x1: float = x0 + 2.8 / 6.0
		_quad("toile", c + _r * x0 - _f * 1.0 + Vector3(0, 2.6, 0), c + _r * x1 - _f * 1.0 + Vector3(0, 2.6, 0),
			c + _r * x1 + _f * 0.7 + Vector3(0, 2.15, 0), c + _r * x0 + _f * 0.7 + Vector3(0, 2.15, 0), Color(1.0, 0.6, 0.78) if k % 2 == 0 else BLANC)
	ile._boite(_k("toile"), c + Vector3(0, 2.95, 0) - _f * 1.0, Vector3(2.4, 0.55, 0.06), Color(1.0, 0.6, 0.78), _tour_f())
	ile._boite(_k("or"), c + Vector3(0, 2.95, 0) - _f * 1.03, Vector3(2.0, 0.12, 0.02), OR, _tour_f())
	# quelques bulles-souvenirs sur le comptoir
	for k2 in range(3):
		ile._boule(_k("gelee"), c + _r * (-0.8 + k2 * 0.8) + Vector3(0, 1.2, 0), Vector3.ONE * 0.16, Color(0.8, 0.9, 1.0, 0.6), 8)
	etal = c + _f * 1.2
	_spot("port_etal", c - _f * 0.9, _f, "debout", "")


## Les ronces de nuage (le port fermé) : des nuages gris qui ont pris sur les passerelles, des tiges
## sombres qui s'y emmêlent ; elles ferment le passage (un mur, qu'on enlève à la réouverture).
func _ronces_port() -> void:
	for p in postes:
		var x: float = p["x"]
		for j in range(6):
			var c: Vector3 = M(x + _rng.randf_range(-1.6, 1.6), _rng.randf_range(0.3, 2.6), QUAI_Z + 0.6 + j * 1.4)
			var s: float = _rng.randf_range(1.2, 2.3)
			ile._boule("pompon|ronces_port", c, Vector3(s, s * 0.8, s), NUAGE.darkened(_rng.randf_range(0.0, 0.15)), 8)
		ile._boule("pompon|ronces_port", M(x, 3.6, NACELLE_Z), Vector3(3.0, 2.4, 3.0), NUAGE.darkened(0.08), 10)
		for k in range(5):
			var a: Vector3 = M(x + _rng.randf_range(-1.5, 1.5), _rng.randf_range(0.2, 1.4), QUAI_Z - 0.5)
			var b: Vector3 = M(x + _rng.randf_range(-1.8, 1.8), _rng.randf_range(0.5, 2.8), QUAI_Z + _rng.randf_range(2.0, 6.5))
			var m: Vector3 = (a + b) * 0.5 + Vector3(_rng.randf_range(-0.6, 0.6), 0.8, _rng.randf_range(-0.6, 0.6))
			ile._tube("bois|ronces_port", a, m, 0.05, 0.04, RONCE, 5)
			ile._tube("bois|ronces_port", m, b, 0.04, 0.02, RONCE, 5)
		_murs.append(_bl_col(x, 1.0, QUAI_Z + 0.3, 2.4, 2.0, 0.4))


## Les chemins du port : du rond par l'allée, sur l'esplanade, jusqu'aux passerelles.
func _chemins_port() -> void:
	var prec: String = ""
	var suite: Array = [["port_allee_0", M(0, 0, ALLEE_Z0 + 1.0)], ["port_allee_1", M(0, 0, -50.0)], ["port_allee_2", M(0, 0, -29.5)],
		["port_entree", M(0, 0, -15.0)], ["port_centre", M(0, 0, 0.0)]]
	for e in suite:
		var nom: String = _pt(str(e[0]), e[1])
		if prec == "":
			ile._link(nom, ile._proche_rond(e[1]))
		else:
			ile._link(nom, prec)
		prec = nom
	var ouest: String = _pt("port_ouest", M(-18.0, 0, 3.0))
	var est: String = _pt("port_est", M(18.0, 0, 3.0))
	ile._link(ouest, "port_centre")
	ile._link(est, "port_centre")
	var qo: String = _pt("port_quai_o", M(-14.0, 0, 13.0))
	var qe: String = _pt("port_quai_e", M(14.0, 0, 13.0))
	ile._link(qo, ouest)
	ile._link(qe, est)
	ile._link(qo, "port_centre")
	ile._link(qe, "port_centre")
	for nm in ["port_capitainerie", "port_grue", "port_tableau", "port_etal"]:
		var sp: Dictionary = ile.spots.get(nm, {})
		if not sp.is_empty():
			var meilleur: String = "port_centre"
			var dmin: float = INF
			for cand in ["port_centre", "port_ouest", "port_est", "port_quai_o", "port_quai_e", "port_entree"]:
				var dd: float = (ile.points[cand] as Vector3).distance_to(sp["pos"])
				if dd < dmin:
					dmin = dd
					meilleur = cand
			ile._link(str(sp["node"]), meilleur)
	_spot("port_quai_1", M(-18.0, 0, 13.5), _f, "debout", qo)
	_spot("port_quai_2", M(0.0, 0, 14.0), _f, "debout", "port_centre")
	_spot("port_quai_3", M(18.0, 0, 13.0), _f, "debout", qe)
	_spot("port_banc_1", M(-9.0, 0, 11.0), _f, "assis", "port_centre")
	_spot("port_banc_2", M(9.0, 0, 11.0), _f, "assis", "port_centre")


# =================================================================== l'allée des Ambassades

func etape_ambassades() -> void:
	_cle = "amb"
	_cadre(o, f)
	ile._bande(_k("pave"), M(0, 0, ALLEE_Z0), M(0, 0, -16.0), 4.2, PAVE)
	for s in [-1.0, 1.0]:
		ile._bande(_k("or"), M(s * 2.15, 0, ALLEE_Z0), M(s * 2.15, 0, -16.0), 0.14, OR, 0.045)
		for zl in [-70.0, -58.0, -44.0, -30.0]:
			ile._reverbere(M(s * 3.3, 0, zl))
	# l'arche d'entrée (deux piliers, un arc d'or, la goutte)
	var za: float = ALLEE_Z0 + 3.0
	for s2 in [-1.0, 1.0]:
		_tube("marbre", M(s2 * 2.8, 0, za), M(s2 * 2.8, 4.2, za), 0.3, 0.26, BLANC, 10)
		ile._collision_cylindre(M(s2 * 2.8, 0, za), 0.32, 4.2)
	var prec: Vector3 = M(-2.8, 4.2, za)
	for k in range(1, 13):
		var a: float = PI * k / 12.0
		var p: Vector3 = M(-2.8 * cos(a), 4.2 + 1.5 * sin(a), za)
		_tube("or", prec, p, 0.14, 0.14, OR, 6)
		prec = p
	_revolution("or", M(0, 5.75, za), _goutte(0.3, 0.75), OR, 10)
	for a2 in AMBASSADES:
		_ambassade(str(a2[0]), a2[3], a2[4])


## Une ambassade, dans le style de son peuple ; son drapeau, sa plaque ; la place de l'ambassadeur devant.
func _ambassade(id: String, col: Color, col2: Color) -> void:
	var a: Dictionary = ambassades[id]
	var c: Vector3 = a["centre"]
	var face: Vector3 = a["face"]
	var oo: Vector3 = _o
	var ff: Vector3 = _f
	_cadre(c, face)
	match id:
		"givres":
			# un igloo : un dôme de blocs de glace, un tunnel d'entrée, un flocon d'or au sommet
			var prof: Array = []
			for i in range(9):
				var t: float = float(i) / 8.0
				prof.append(Vector2(3.1 * cos(t * PI * 0.5), 3.1 * sin(t * PI * 0.5)))
			_revolution("marbre", c, prof, col, 24)
			for j in range(1, 4):
				var yj: float = 3.1 * sin(j * PI / 8.0)
				ile._anneau(_k("marbre"), c + Vector3(0, yj, 0), 3.1 * cos(j * PI / 8.0) - 0.02, 3.1 * cos(j * PI / 8.0) + 0.03, col2, 24)
			for k in range(5):
				var a0: float = PI * k / 4.0
				_tube("marbre", M(cos(a0) * 1.2, 1.1 + sin(a0) * 1.0, 2.4), M(cos(a0) * 1.2, 1.1 + sin(a0) * 1.0, 3.6), 0.32, 0.32, col, 6)
			_bl("noir", 0, 0.9, 3.55, 1.3, 1.8, 0.05, Color(0.04, 0.05, 0.1))
			for k2 in range(6):
				var b: float = TAU * k2 / 6.0
				_tube("or", c + Vector3(0, 3.4, 0), c + Vector3(cos(b) * 0.5, 3.4 + sin(b) * 0.5, 0), 0.04, 0.03, OR, 4)
			ile._collision_cylindre(c, 3.0, 3.0)
			_bl_col(0, 1.2, 3.0, 2.6, 2.4, 1.3)
		"nyctals":
			# un grand champignon : un pied crème, un chapeau violet constellé de points qui luisent
			_tube("marbre", c, c + Vector3(0, 3.0, 0), 1.7, 1.45, Color(0.95, 0.9, 0.98), 16)
			_revolution("marbre", c + Vector3(0, 2.8, 0), [Vector2(4.2, 0.0), Vector2(4.0, 0.6), Vector2(3.2, 1.4), Vector2(1.8, 2.0), Vector2(0.0, 2.2)], col, 24)
			_revolution("marbre", c + Vector3(0, 2.8, 0), [Vector2(1.5, 0.0), Vector2(4.2, 0.0)], col.darkened(0.3), 24)
			for k in range(14):
				var b2: float = TAU * k / 14.0 + 0.2
				var rr: float = 2.0 + (k % 3) * 0.7
				var hh: float = 2.8 + 2.2 * (1.0 - pow(rr / 4.2, 2.0)) + 0.05
				ile._boule(_k("rune"), c + Vector3(cos(b2) * rr, hh, sin(b2) * rr), Vector3.ONE * (0.16 + (k % 2) * 0.08), col2, 6)
			_bl("noir", 0, 0.95, 1.6, 1.1, 1.9, 0.05, Color(0.04, 0.03, 0.08))
			_revolution("or", M(0, 0, 1.62), [Vector2(0.62, 1.9), Vector2(0.0, 2.25)], OR, 8)
			ile._collision_cylindre(c, 1.75, 3.0)
			ile._lampe(c + Vector3(0, 2.4, 0) + face * 2.5, col2, 9.0)
		"trognes":
			# une maison trapue : des murs de pierre brune, un toit de planches, une cheminée, un chaudron
			_bl("pierre", 0, 1.4, 0, 5.4, 2.8, 4.6, col)
			ile._collision_boite(c + Vector3(0, 1.4, 0), Vector3(5.4, 2.8, 4.6), _tour_f())
			for s in [-1.0, 1.0]:
				_quad("bois", M(-3.0, 2.7, s * 2.6), M(3.0, 2.7, s * 2.6), M(3.0, 4.3, 0), M(-3.0, 4.3, 0), Color(0.45, 0.28, 0.16))
				_tri("pierre", M(s * 2.7, 2.8, -2.3), M(s * 2.7, 2.8, 2.3), M(s * 2.7, 4.2, 0), col)
			_bl("pierre", 1.6, 4.0, -1.0, 0.8, 1.8, 0.8, col.darkened(0.2))
			_bl("noir", 0, 1.0, 2.32, 1.2, 2.0, 0.05, Color(0.05, 0.03, 0.02))
			var ch: Vector3 = M(-1.9, 0, 3.3)
			_revolution("noir", ch, [Vector2(0.35, 0.0), Vector2(0.55, 0.25), Vector2(0.55, 0.65), Vector2(0.5, 0.75)], Color(0.1, 0.1, 0.1), 12)
			ile._disque(_k("gelee"), ch + Vector3(0, 0.7, 0), 0.48, Color(0.55, 0.75, 0.25, 0.9), Color(0.45, 0.6, 0.2, 0.9), 12)
			ile._collision_cylindre(ch, 0.55, 0.75)
			for s3 in [-1.0, 1.0]:
				_tube("bois", M(s3 * 2.0, 0, 2.6), M(s3 * 2.0, 2.4, 2.6), 0.1, 0.1, Color(0.45, 0.28, 0.16), 6)
			ile._boite(_k("bois"), M(0, 2.6, 2.7), Vector3(4.4, 0.16, 0.9), Color(0.5, 0.32, 0.18), _tour_f())
			ile._lampe(M(0, 2.0, 3.4), col2, 7.0)
		"eclats":
			# un pavillon d'ardoise à six pans, une couronne de cristaux, des cordes enroulées
			var prof2: Array = [Vector2(3.2, 0.0), Vector2(3.2, 3.0), Vector2(3.4, 3.0), Vector2(3.4, 3.25), Vector2(0.0, 3.3)]
			_revolution("pierre", c, prof2, col, 6)
			for k in range(7):
				var b3: float = TAU * k / 7.0
				var pk: Vector3 = c + Vector3(cos(b3) * 1.2, 3.25, sin(b3) * 1.2)
				_tube("cristal", pk, pk + Vector3(cos(b3) * 0.6, 1.6 + (k % 3) * 0.6, sin(b3) * 0.6), 0.32, 0.02, col2, 6)
			_tube("cristal", c + Vector3(0, 3.25, 0), c + Vector3(0, 6.2, 0), 0.5, 0.02, col2, 6)
			_bl("noir", 0, 1.1, 3.0, 1.3, 2.2, 0.05, Color(0.03, 0.04, 0.06))
			for k2 in range(2):
				var cr: Vector3 = M(-2.0 + k2 * 4.0, 0, 3.3)
				for j in range(4):
					ile._anneau(_k("bois"), cr + Vector3(0, 0.12 + j * 0.1, 0), 0.25, 0.42, Color(0.75, 0.62, 0.4), 12)
			ile._collision_cylindre(c, 3.2, 3.3)
			ile._lampe(c + Vector3(0, 5.0, 0), col2, 8.0)
	# le drapeau, la plaque, la place de l'ambassadeur
	var cote: Vector3 = _r
	_drapeau(c + face * 3.6 - cote * 3.0, 5.5, col, col2, "toile")
	ile._boite(_k("or"), c + face * 3.5 + cote * 1.6 + Vector3(0, 1.3, 0), Vector3(0.7, 0.45, 0.06), OR, _tour_f())
	_tube("or", c + face * 3.5 + cote * 1.6, c + face * 3.5 + cote * 1.6 + Vector3(0, 1.1, 0), 0.03, 0.03, OR, 5)
	var porte: String = _pt("porte_ambassade_" + id, c + face * 3.4)
	var d1: float = (ile.points["port_allee_1"] as Vector3).distance_to(c)
	var d2: float = (ile.points["port_allee_2"] as Vector3).distance_to(c)
	ile._link(porte, "port_allee_2" if d2 < d1 else "port_allee_1")
	_spot("ambassade_" + id, c + face * 4.6 + cote * 0.6, face, "debout", porte)
	_cadre(oo, ff)


# =================================================================== ouvert, fermé ; les bulles

## Le port fermé (sous les ronces) ou rouvert (les bulles à quai, celles qui volent, les drapeaux).
func appliquer(o2: bool) -> void:
	ouvert = o2
	if _ronces.is_empty() and ile != null:
		for nom in ["HauteGelee_pompon_ronces_port", "HauteGelee_bois_ronces_port"]:
			var n: Node = ile.get_node_or_null(nom)
			if n != null:
				_ronces.append(n)
		var dn: Node = ile.get_node_or_null("HauteGelee_toile_drapeaux_port")
		if dn != null:
			_drapeaux.append(dn)
	for n2 in _ronces:
		(n2 as Node3D).visible = not ouvert
	for d in _drapeaux:
		(d as Node3D).visible = ouvert
	for m in _murs:
		(m as CollisionShape3D).disabled = ouvert
	if ouvert:
		for p in postes:
			if p["bulle"] == null:
				var b: Node3D = bulle(COULEURS[str(p["id"])])
				add_child(b)
				b.global_position = p["nacelle"]
				b.rotation.y = atan2(-f.x, -f.z)
				p["bulle"] = b
		if bulles_ciel.is_empty():
			var routes: Array = [[290.0, 18.0, 13.0, 0.0], [380.0, -55.0, -15.0, 2.1], [250.0, 40.0, 10.0, 4.2]]
			for i in range(routes.size()):
				var b2: Node3D = bulle([Color(1.0, 0.7, 0.85), Color(0.7, 0.9, 1.0), Color(1.0, 0.85, 0.5)][i])
				add_child(b2)
				bulles_ciel.append([b2] + routes[i])
	for p2 in postes:
		if p2["bulle"] != null:
			(p2["bulle"] as Node3D).visible = ouvert
	for bc in bulles_ciel:
		(bc[0] as Node3D).visible = ouvert


## Une bulle volante : une grande goutte de gelée (l'enveloppe), un cerclage d'or, six cordes, une nacelle
## d'osier de sucre (ouverte, on y tient debout), une banquette, une petite hélice, un fanion.
func bulle(col: Color) -> Node3D:
	var n := Node3D.new()
	n.name = "BulleVolante"
	var env := MeshInstance3D.new()
	var sp := SphereMesh.new()
	sp.radius = 2.4
	sp.height = 4.6
	sp.radial_segments = 24
	sp.rings = 12
	env.mesh = sp
	var me := StandardMaterial3D.new()
	me.albedo_color = Color(col.r, col.g, col.b, 0.55)
	me.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	me.roughness = 0.05
	me.metallic_specular = 0.9
	me.rim_enabled = true
	me.rim = 0.6
	me.emission_enabled = true
	me.emission = col
	me.emission_energy_multiplier = 0.18
	me.cull_mode = BaseMaterial3D.CULL_BACK
	env.material_override = me
	env.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	env.position = Vector3(0, 4.3, 0)
	n.add_child(env)
	var mo: StandardMaterial3D = Blob.mat257(OR, 0.3, 0.0, 0.85)
	var anneau := MeshInstance3D.new()
	var to := TorusMesh.new()
	to.inner_radius = 2.33
	to.outer_radius = 2.48
	to.rings = 32
	anneau.mesh = to
	anneau.material_override = mo
	anneau.position = Vector3(0, 4.1, 0)
	n.add_child(anneau)
	var mn := StandardMaterial3D.new()
	mn.albedo_color = Color(0.95, 0.78, 0.5)
	mn.roughness = 0.7
	mn.cull_mode = BaseMaterial3D.CULL_DISABLED
	var na := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = R_NACELLE
	cy.bottom_radius = R_NACELLE - 0.2
	cy.height = 0.95
	cy.cap_top = false
	cy.radial_segments = 20
	na.mesh = cy
	na.material_override = mn
	na.position = Vector3(0, 0.475, 0)
	n.add_child(na)
	var bord := MeshInstance3D.new()
	var tb := TorusMesh.new()
	tb.inner_radius = R_NACELLE - 0.05
	tb.outer_radius = R_NACELLE + 0.07
	tb.rings = 24
	bord.mesh = tb
	bord.material_override = mo
	bord.position = Vector3(0, 0.95, 0)
	n.add_child(bord)
	var banc := MeshInstance3D.new()
	var bb := BoxMesh.new()
	bb.size = Vector3(1.2, 0.12, 0.4)
	banc.mesh = bb
	banc.material_override = mn
	banc.position = Vector3(0, 0.45, -0.5)
	n.add_child(banc)
	var mc: StandardMaterial3D = Blob.mat257(Color(0.85, 0.75, 0.6), 0.8)
	for k in range(6):
		var a: float = TAU * k / 6.0
		var bas: Vector3 = Vector3(cos(a) * R_NACELLE, 0.95, sin(a) * R_NACELLE)
		var haut: Vector3 = Vector3(cos(a) * 1.6, 2.45, sin(a) * 1.6)
		var corde := MeshInstance3D.new()
		var cc := CylinderMesh.new()
		cc.top_radius = 0.02
		cc.bottom_radius = 0.02
		cc.height = bas.distance_to(haut)
		cc.radial_segments = 4
		cc.rings = 1
		corde.mesh = cc
		corde.material_override = mc
		n.add_child(corde)
		corde.position = (bas + haut) * 0.5
		var d: Vector3 = (haut - bas).normalized()
		var ax: Vector3 = Vector3.UP.cross(d)
		if ax.length() > 0.001:
			corde.basis = Basis(ax.normalized(), Vector3.UP.angle_to(d))
	var helice := Node3D.new()
	helice.name = "Helice"
	n.add_child(helice)
	helice.position = Vector3(0, 0.6, R_NACELLE + 0.35)
	for k2 in range(3):
		var pale := MeshInstance3D.new()
		var pb := BoxMesh.new()
		pb.size = Vector3(0.09, 0.55, 0.02)
		pale.mesh = pb
		pale.material_override = mo
		pale.rotation.z = TAU * k2 / 3.0
		pale.position = Vector3(sin(TAU * k2 / 3.0) * -0.27, cos(TAU * k2 / 3.0) * 0.27, 0)
		helice.add_child(pale)
	var fan := MeshInstance3D.new()
	var pf := PrismMesh.new()
	pf.size = Vector3(0.5, 0.35, 0.02)
	fan.mesh = pf
	fan.material_override = Blob.mat257(col.darkened(0.2), 0.6)
	fan.position = Vector3(0, 6.9, 0)
	fan.rotation.z = -PI * 0.5
	n.add_child(fan)
	return n


func tick(delta: float, joueur: Vector3) -> void:
	_t += delta
	if not ouvert:
		return
	var loin: bool = Vector2(joueur.x - ile.centre.x, joueur.z - ile.centre.z).length() > 2500.0
	for p in postes:
		var b: Node3D = p["bulle"]
		if b == null or (not vol.is_empty() and str(vol["id"]) == str(p["id"])):
			continue
		b.global_position = (p["nacelle"] as Vector3) + Vector3(0, sin(_t * 1.1 + float(p["x"])) * 0.06, 0)
	if loin:
		return
	for bc in bulles_ciel:
		var n: Node3D = bc[0]
		var R: float = bc[1]
		var w: float = float(bc[3]) / R
		var a: float = _t * w + float(bc[4])
		n.global_position = ile.centre + Vector3(cos(a) * R, float(bc[2]) + sin(_t * 0.3 + float(bc[4])) * 6.0, sin(a) * R)
		var dx: float = -sin(a) * signf(w)
		var dz: float = cos(a) * signf(w)
		n.rotation.y = atan2(-dx, -dz)
		var h: Node3D = n.get_node_or_null("Helice")
		if h != null:
			h.rotation.z = _t * 9.0


# =================================================================== les voyages

func poste(id: String) -> Dictionary:
	for p in postes:
		if str(p["id"]) == id:
			return p
	return {}


func en_vol() -> bool:
	return not vol.is_empty()


## Le trajet d'une bulle : tout droit au large, le tour de l'île à R_TOUR (du côté le plus court), puis vers
## « but » (une ville) ; ou, pour le Grand Tour, un tour complet et le retour au quai. Des points tous les 3 m.
func trajet(id: String, but: Vector3) -> Array:
	var p0: Vector3 = poste(id)["nacelle"]
	var c: Vector3 = ile.centre
	var pts: Array = [p0]
	var sortie: Vector3 = c + f * R_TOUR + Vector3(0, 6.0, 0)
	_segment(pts, p0, sortie, 3.0)
	var a0: float = AXE
	var tour: bool = id == "tour"
	var a1: float = a0 + TAU
	var yb: float = c.y - 40.0
	if not tour:
		var vb: Vector3 = but - c
		a1 = atan2(vb.z, vb.x)
		var da: float = wrapf(a1 - a0, -PI, PI)
		a1 = a0 + da
		yb = lerpf(c.y, but.y, 0.35)
	var arc: float = absf(a1 - a0) * R_TOUR
	var n: int = maxi(int(arc / 3.0), 1)
	for i in range(1, n + 1):
		var t: float = float(i) / n
		var a: float = lerpf(a0, a1, t)
		var y: float = lerpf(c.y + 6.0, yb, sin(t * PI) if tour else t)
		pts.append(c + Vector3(cos(a) * R_TOUR, y - c.y, sin(a) * R_TOUR))
	if tour:
		_segment(pts, pts[pts.size() - 1], p0, 3.0)
	else:
		_segment(pts, pts[pts.size() - 1], but, 3.0)
	return pts


static func _segment(pts: Array, a: Vector3, b: Vector3, pas: float) -> void:
	var n: int = maxi(int(a.distance_to(b) / pas), 1)
	for i in range(1, n + 1):
		pts.append(a.lerp(b, float(i) / n))


## Où la bulle s'arrête au-dessus d'une ville (au bord, du côté de l'île, à 60 m au-dessus du sol).
static func survol(centre_ville: Vector3, rayon_ville: float, centre_ile: Vector3, sol_y: float) -> Vector3:
	var vers := Vector3(centre_ile.x - centre_ville.x, 0, centre_ile.z - centre_ville.z).normalized()
	var p: Vector3 = centre_ville + vers * (rayon_ville + 45.0)
	return Vector3(p.x, sol_y + 60.0, p.z)


## On monte dans la bulle « id » (le joueur est au bout de la passerelle) ; « but » : le survol de la ville.
func partir(id: String, but: Vector3, main: Node) -> bool:
	if not ouvert or en_vol():
		return false
	var p: Dictionary = poste(id)
	if p.is_empty() or p["bulle"] == null:
		return false
	var pts: Array = trajet(id, but)
	var acc: Array = [0.0]
	for i in range(1, pts.size()):
		acc.append(float(acc[i - 1]) + (pts[i] as Vector3).distance_to(pts[i - 1]))
	var yaw: float = 0.0
	var cam_y0: float = 1.2
	if main != null and bool(main.get("xr_active")) and main.get("xr_camera") != null:
		yaw = float(main.xr_origin.rotation.y)
		var y: float = float(main.xr_camera.position.y)
		cam_y0 = clampf(y, 0.6, 2.1) if y > 0.3 else 1.2
	elif main != null:
		var h: Node = main.get("hero_v28")
		if h != null:
			_cam_avant = float(h.cam_distance)
			h.cam_distance = 3.2
	vol = {"id": id, "pts": pts, "acc": acc, "s": 0.0, "v": 0.0, "total": float(acc[acc.size() - 1]), "yaw": yaw, "cam_y0": cam_y0, "fin": false}
	vols[id] = int(vols.get(id, 0)) + 1
	return true


## Où en est la bulle sur son trajet (à « s » m du départ).
func point_vol(s: float) -> Vector3:
	var pts: Array = vol["pts"]
	var acc: Array = vol["acc"]
	s = clampf(s, 0.0, float(vol["total"]))
	var lo: int = 0
	var hi: int = acc.size() - 1
	while hi - lo > 1:
		var mid: int = (lo + hi) >> 1
		if float(acc[mid]) <= s:
			lo = mid
		else:
			hi = mid
	var l: float = maxf(float(acc[hi]) - float(acc[lo]), 0.001)
	return (pts[lo] as Vector3).lerp(pts[hi], (s - float(acc[lo])) / l)


## Un pas du voyage : la bulle avance (elle accélère, file, ralentit), le joueur est porté dans la nacelle.
## Rend vrai quand elle est arrivée.
func vol_tick(delta: float, main: Node) -> bool:
	if vol.is_empty():
		return true
	var total: float = vol["total"]
	var s: float = vol["s"]
	var v: float = vol["v"]
	var reste: float = total - s
	var vmax: float = minf(V_BULLE, sqrt(2.0 * ACCEL * maxf(reste, 0.0)) + 1.5)
	v = move_toward(v, vmax, ACCEL * delta)
	s = minf(s + v * delta, total)
	vol["s"] = s
	vol["v"] = v
	var p: Vector3 = point_vol(s)
	var b: Node3D = poste(str(vol["id"]))["bulle"]
	if b != null:
		b.global_position = p
		var h: Node3D = b.get_node_or_null("Helice")
		if h != null:
			h.rotation.z += delta * (2.0 + v * 0.6)
	_porter(p, main)
	if main != null and main.get("autosave_clock") != null:
		main.autosave_clock = 0.0
	return s >= total - 0.01


## Le joueur dans la nacelle (comme au volant du 4x4 : au casque, l'origine suit la nacelle, la tête garde ses
## mouvements, l'horizon reste droit et le cap ne tourne pas ; sur PC, assis sur la banquette).
func _porter(p: Vector3, main: Node) -> void:
	if main == null:
		return
	var siege: Vector3 = p + Vector3(0, 0.45, 0)
	if bool(main.get("xr_active")):
		var b := Basis(Vector3.UP, float(vol["yaw"]))
		var cam_local: Vector3 = main.xr_camera.position
		main.xr_origin.global_transform = Transform3D(b, Vector3.ZERO)
		var off: Vector3 = b * Vector3(cam_local.x, 0.0, cam_local.z)
		main.xr_origin.global_position = siege - off + b * Vector3(0, 0.8 - float(vol["cam_y0"]), 0)
		main.vr_body.global_position = siege + Vector3.UP * 0.4
		main.vr_body.velocity = Vector3.ZERO
	else:
		main.pc_root.position = siege
		main.pc_body.global_position = siege + Vector3.UP * 0.4
		main.pc_body.velocity = Vector3.ZERO
		var h: Node = main.get("hero_v28")
		if h != null and h.has_method("ride"):
			h.ride(Transform3D(Basis(Vector3.UP, _tour_f()), siege + Vector3.UP * 0.1))


## Le voyage est fini (ou interrompu) : la bulle rentre à son quai ; le joueur se relève.
func finir(main: Node) -> void:
	if vol.is_empty():
		return
	var p: Dictionary = poste(str(vol["id"]))
	vol = {}
	if p.has("bulle") and p["bulle"] != null:
		(p["bulle"] as Node3D).global_position = p["nacelle"]
	if main == null:
		return
	if bool(main.get("xr_active")) and main.get("xr_origin") != null:
		main.xr_origin.rotation = Vector3(0.0, main.xr_origin.rotation.y, 0.0)
	else:
		var h: Node = main.get("hero_v28")
		if h != null:
			if h.has_method("leave_ride"):
				h.leave_ride()
			if _cam_avant > 0.0:
				h.cam_distance = _cam_avant


func serialize() -> Dictionary:
	return {"vols": vols.duplicate()}


func load_data(d: Dictionary) -> void:
	vols = {}
	var vd: Variant = d.get("vols", {})
	if vd is Dictionary:
		for k in vd:
			vols[str(k)] = int(vd[k])
