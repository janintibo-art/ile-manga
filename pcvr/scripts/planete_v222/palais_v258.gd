extends Node3D
## V258 : le palais du roi Gloup XIV, à Haute-Gelée (l'île des Blobs), et la salle des Anciens, dessous.
##  - dehors : la terrasse, le grand dôme bleu roi (une goutte, comme ceux qui l'habitent), ses deux petits
##    dômes, ses flèches d'or ; devant, le pavillon d'entrée (une façade blanche, deux pilastres d'or, une
##    imposte qui luit, une couronne au fronton, un balcon) et sa grande porte rouge à deux battants ; la cour,
##    sa grille d'or à deux battants. La grille et la porte s'ouvrent (la quête du plateau : blobs.gd) ;
##  - dedans, la salle du trône : une rotonde (seize colonnes blanches et or, une balustrade, un sol de marbre,
##    le tapis rouge), la voûte bleue étoilée d'or, le lustre, l'estrade et le trône d'or, les douze chapeaux
##    du roi sur leur portemanteau (on les soulève : le bon ouvre le passage), quatre portraits des rois
##    d'avant, des bannières ; derrière le trône, une dalle où un œil est gravé : la trappe ;
##  - dessous, creusée dans la roche de l'île (30 m sous le palais), la salle des Anciens : une salle ronde et
##    sombre, des runes au sol et aux murs, le Grand Œil qui flotte au milieu et suit du regard, quatre miroirs
##    tournés vers les quatre villes d'en bas (chacun montre sa ville, vue d'en haut : une caméra, rendue
##    quand on descend), cinq Anciens (ancien_v258.gd), l'escalier en colimaçon qui remonte.
## Ce qui ne bouge pas va dans les maillages de l'île (ile_blobs.gd : un par matière) ; ce qui bouge (les
## battants, la dalle, les chapeaux, le plateau, l'œil, les Anciens) a ses nœuds.

const Blob = preload("res://scripts/pnj/pnj_blob_v257.gd")
const Outils = preload("res://scripts/planete_v222/rover.gd")
const Decor = preload("res://scripts/planete_v222/decor.gd")
const Ancien = preload("res://scripts/planete_v222/ancien_v258.gd")

const R_DOME := 19.0
const H_DOME := 27.0
const COULOIR := 2.0                 # la demi-largeur du couloir d'entrée
const PORTE_H := 6.5                 # la hauteur de la porte (et du couloir)
const PAV := 5.0                     # la demi-largeur du pavillon d'entrée
const PAV_H := 9.5
const PAV_Z0 := 11.3                 # le pavillon : de l'intérieur de la rotonde (z, du milieu du dôme)…
const PAV_Z1 := 20.4                 # … jusqu'à la façade
const ROTONDE := 11.6                # le rayon de la colonnade
const MUR := 11.75                   # là où l'on s'arrête, dedans
const DAIS_Z := -4.5
const TRAPPE_Z := -9.5
const SALLE_LOCAL := Vector3(0.0, -30.0, -86.0)   # le sol de la salle des Anciens (par rapport au milieu de la place)
const SALLE_R := 13.0
const SALLE_MUR := 4.5               # la hauteur du mur droit, avant la voûte
const SALLE_H := 12.0
const ESCALIER := 110.0              # l'angle (degrés, 0 : l'est, 90 : le sud) de l'escalier, dans la salle
const LUEUR := Color(0.35, 0.95, 1.0)
const OR := Color(1.0, 0.8, 0.3)
## Les quatre villes d'en bas (leur LOCAL, par rapport au centre d'Ysmara : celui de leurs scripts).
const VILLES := [["pogo", Vector3(-120.0, 0.0, -820.0)], ["mycelia", Vector3(-950.0, 0.0, 80.0)],
	["vertige", Vector3(904.0, 0.0, 232.0)], ["grouillebourg", Vector3(550.0, 0.0, 750.0)]]
## Les cinq Anciens : l'Aïeul près du Grand Œil, les quatre autres devant le miroir de leur ville.
const ANCIENS := [
	{"id": "agaragar", "nom": "l'Aïeul Agaragar", "rayon": 0.95, "haut": 2.5, "aieul": true},
	{"id": "carraghene", "nom": "Carraghène", "ville": "pogo", "rayon": 0.62, "haut": 1.25},
	{"id": "alginate", "nom": "Alginate", "ville": "mycelia", "rayon": 0.56, "haut": 1.1},
	{"id": "xanthane", "nom": "Xanthane", "ville": "vertige", "rayon": 0.6, "haut": 1.2},
	{"id": "guar", "nom": "Guar", "ville": "grouillebourg", "rayon": 0.55, "haut": 1.05},
]
## Les douze chapeaux du roi, de gauche à droite sur le portemanteau (le dixième, en pierre, ouvre la trappe).
const CHAPEAUX := ["melon", "haut_de_forme", "bonnet_poil", "perruque", "toque", "casquette", "beret", "tiare", "bicorne", "pierre", "plume", "couronne_voyage"]
const BON_CHAPEAU := 9

var ile: Node3D
var p0 := Vector3.ZERO               # le sol de la salle du trône, au milieu du dôme (monde)
var salle := Vector3.ZERO            # le sol de la salle des Anciens, au milieu (monde)
var porte_dehors := Vector3.ZERO     # devant la grande porte, sur la terrasse
var guichet := Vector3.ZERO          # la petite table de la confiserie où attend le plateau du roi
var trappe := Vector3.ZERO           # la dalle derrière le trône (au sol)
var sortie_trappe := Vector3.ZERO    # là où l'on se retrouve en remontant
var arrivee_salle := Vector3.ZERO    # là où l'on arrive dans la salle des Anciens
var remonter := Vector3.ZERO         # le pied de l'escalier (pour remonter)
var trone := Vector3.ZERO            # le siège du trône
var oeil_pos := Vector3.ZERO
var chapeaux: Array = []             # [nœud, y de repos, temps qui reste à le tenir soulevé, position où l'on se tient]
var portraits: Array = []            # là où l'on se tient pour lire la plaque
var miroirs: Array = []              # {id, pos, devant, vp, cam}
var anciens: Array = []              # [Ancien]
var rendus: int = 0                  # combien de fois les miroirs ont été rendus
var ouv_grille: float = 0.0
var ouv_porte: float = 0.0
var ouv_trappe: float = 0.0
var cible_grille: float = 0.0
var cible_porte: float = 0.0
var cible_trappe: float = 0.0
var _rng := RandomNumberGenerator.new()
var _battants_grille: Array = []     # [pivot, côté]
var _battants_porte: Array = []
var _dalle: Node3D
var _garde_trappe: Node3D
var _plateau_guichet: Node3D
var _plateau_roi: Node3D
var _mobiles: StaticBody3D
var _col_grille: CollisionShape3D
var _col_porte: CollisionShape3D
var _col_trappe: Array = []
var _oeil: Node3D
var _oeil_pivot: Node3D
var _paupiere: MeshInstance3D
var _oeil_anneau: Node3D
var _cligne: float = 3.0
var _cligne_t: float = -1.0
var _pierre_m: StandardMaterial3D
var _t: float = 0.0


func L(x: float, y: float, z: float) -> Vector3:
	return p0 + Vector3(x, y, z)


## Un point de la rotonde : angle (degrés, 0 : l'est, 90 : le sud, vers l'entrée), rayon, hauteur.
func P(deg: float, r: float, y: float) -> Vector3:
	var a: float = deg_to_rad(deg)
	return L(cos(a) * r, y, sin(a) * r)


func SA(deg: float, r: float, y: float) -> Vector3:
	var a: float = deg_to_rad(deg)
	return salle + Vector3(cos(a) * r, y, sin(a) * r)


func _poser(n: Node3D, parent: Node3D, monde: Vector3) -> void:
	parent.add_child(n)
	n.global_position = monde


static func _mat(c: Color, rough: float = 0.4, emis: float = 0.0, metal: float = 0.0) -> StandardMaterial3D:
	return Blob.mat257(c, rough, emis, metal)


func _mi(parent: Node3D, mesh: Mesh, m: Material, p: Vector3, s: Vector3 = Vector3.ONE, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = p
	mi.scale = s
	mi.rotation_degrees = rot_deg
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _cyl(haut: float, r_haut: float, r_bas: float, n: int = 16) -> CylinderMesh:
	var cy := CylinderMesh.new()
	cy.top_radius = r_haut
	cy.bottom_radius = r_bas
	cy.height = haut
	cy.radial_segments = n
	cy.rings = 1
	return cy


func _lumiere(p: Vector3, col: Color, portee: float, force: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = col
	l.omni_range = portee
	l.light_energy = force
	l.shadow_enabled = false
	l.distance_fade_enabled = true
	l.distance_fade_begin = 45.0
	l.distance_fade_length = 10.0
	_poser(l, self, p)
	return l


# =================================================================== les coques (dômes en goutte, troués où passe le couloir)

## Le quad (en coordonnées du dôme) touche-t-il le couloir d'entrée ?
static func _dans_couloir(vs: Array) -> bool:
	var x0: float = INF
	var x1: float = -INF
	var y0: float = INF
	var z1: float = -INF
	for v in vs:
		x0 = minf(x0, (v as Vector3).x)
		x1 = maxf(x1, (v as Vector3).x)
		y0 = minf(y0, (v as Vector3).y)
		z1 = maxf(z1, (v as Vector3).z)
	return x0 < COULOIR + 0.3 and x1 > -COULOIR - 0.3 and y0 < PORTE_H + 0.3 and z1 > 0.0


## Le grand dôme : la coque de dehors (bleu roi, vue de dehors) ou celle de dedans (vue de dedans : la crème
## en bas, un filet d'or, la voûte bleue). « retrait » : de combien elle rentre ; « abaisse » : le sommet.
func _coque(cle: String, retrait: float, abaisse: float, dedans: bool) -> void:
	var st: SurfaceTool = ile._outil(cle)
	var n: int = 48
	var pas: int = 22
	var anneaux: Array = []
	for j in range(pas + 1):
		var t: float = float(j) / pas
		var ring: Array = []
		var r: float = maxf(0.0, Blob.rayon_goutte(t) * R_DOME - retrait)
		for i in range(n + 1):
			var a: float = TAU * float(i) / n
			ring.append(Vector3(sin(a) * r, t * (H_DOME - abaisse), cos(a) * r))
		anneaux.append(ring)
	for j in range(pas):
		var tm: float = (float(j) + 0.5) / pas
		var col := Color(0.2, 0.24, 0.72)
		if dedans:
			if tm < 0.27:
				col = Color(0.96, 0.92, 0.84).lerp(Color(0.88, 0.83, 0.74), clampf(1.0 - tm / 0.27, 0.0, 1.0) * 0.5)
			elif tm < 0.31:
				col = Color(0.95, 0.75, 0.3)
			else:
				col = Color(0.13, 0.16, 0.48).lerp(Color(0.22, 0.28, 0.66), (tm - 0.31) / 0.69)
		st.set_color(col)
		for i in range(n):
			var p_0: Vector3 = anneaux[j][i]
			var p_1: Vector3 = anneaux[j][i + 1]
			var q_0: Vector3 = anneaux[j + 1][i]
			var q_1: Vector3 = anneaux[j + 1][i + 1]
			if _dans_couloir([p_0, p_1, q_0, q_1]):
				continue
			# (vue de dehors : sens des aiguilles d'une montre ; de dedans : l'inverse)
			var ordre: Array = [p_0, p_1, q_0, q_0, p_1, q_1] if dedans else [p_0, q_0, p_1, p_1, q_0, q_1]
			for v in ordre:
				st.add_vertex(p0 + v)


## Un demi-disque debout (l'imposte au-dessus de la porte), face à « n ».
func _demi_rond(cle: String, c: Vector3, n: Vector3, r: float, col: Color) -> void:
	var st: SurfaceTool = ile._outil(cle)
	var x: Vector3 = n.normalized().cross(Vector3.UP).normalized()
	st.set_color(col)
	for i in range(12):
		var a0: float = PI * i / 12.0
		var a1: float = PI * (i + 1) / 12.0
		for v in [c, c + x * cos(a0) * r + Vector3.UP * sin(a0) * r, c + x * cos(a1) * r + Vector3.UP * sin(a1) * r]:
			st.add_vertex(v)


## Un cercle de tubes (horizontal).
func _cercle(cle: String, c: Vector3, r: float, ep: float, col: Color, n: int = 24) -> void:
	for k in range(n):
		var a0: float = TAU * k / n
		var a1: float = TAU * (k + 1) / n
		ile._tube(cle, c + Vector3(cos(a0) * r, 0, sin(a0) * r), c + Vector3(cos(a1) * r, 0, sin(a1) * r), ep, ep, col, 5)


## Une couronne d'or (un cercle, des pointes, des pierres).
func _couronne(c: Vector3, r: float) -> void:
	_cercle("or", c, r, r * 0.09, OR, 16)
	_cercle("or", c + Vector3(0, r * 0.3, 0), r, r * 0.07, OR, 16)
	for k in range(6):
		var a: float = TAU * k / 6.0
		var b: Vector3 = c + Vector3(cos(a) * r, r * 0.3, sin(a) * r)
		ile._tube("or", b, b + Vector3(0, r * 0.75, 0), r * 0.13, 0.0, OR, 5)
		ile._boule("pompon", b + Vector3(0, r * 0.82, 0), Vector3.ONE * r * 0.24, Color(0.85, 0.1, 0.2) if k % 2 == 0 else Color(0.2, 0.4, 0.95), 6)


# =================================================================== dehors (V257 : le palais fermé ; V258 : il s'ouvre)

func exterieur(i: Node3D) -> void:
	ile = i
	name = "Palais_v258"
	_rng.seed = 2580
	ile.palais = ile.W(0, -100)
	p0 = ile.palais + Vector3(0, 1.2, 0)
	var blanc := Color(0.95, 0.93, 0.98)
	_mobiles = StaticBody3D.new()
	_mobiles.name = "Palais_mobiles"
	add_child(_mobiles)
	# la terrasse, l'escalier
	ile._boite("pierre", ile.palais + Vector3(0, 0.6, 2.0), Vector3(66, 1.2, 46), blanc)
	ile._collision_boite(ile.palais + Vector3(0, 0.6, 2.0), Vector3(66, 1.2, 46), 0.0)
	for k in range(5):
		ile._boite("pierre", ile.palais + Vector3(0, 0.12 + k * 0.24, 25.0 + 2.6 - k * 0.5), Vector3(14, 0.24, 0.55), Color(0.97, 0.96, 1.0))
	# le grand dôme, troué là où passe le couloir (le pavillon cache le bord du trou)
	_coque("maison", 0.0, 0.0, false)
	var st: SurfaceTool = ile._outil("maison")
	# (les deux petits dômes : un peu plus petits et plus loin qu'en V257, pour ne pas percer le grand, vu de dedans)
	for s in [-1.0, 1.0]:
		Blob.goutte_maille(8.0, 14.0, Color(0.28, 0.3, 0.78), 32, 14, st, ile.palais + Vector3(s * 27.2, 1.2, 6.0))
		ile._tube("or", ile.palais + Vector3(s * 27.2, 15.0, 6.0), ile.palais + Vector3(s * 27.2, 21.0, 6.0), 0.4, 0.0, OR, 8)
		ile._boule("or", ile.palais + Vector3(s * 27.2, 15.2, 6.0), Vector3.ONE * 1.1, OR)
		ile._collision_cylindre(ile.palais + Vector3(s * 27.2, 1.2, 6.0), 7.7, 11.0)
	ile._tube("or", ile.palais + Vector3(0, 27.8, 0), ile.palais + Vector3(0, 38.0, 0), 0.7, 0.0, OR, 10)
	ile._boule("or", ile.palais + Vector3(0, 28.2, 0), Vector3.ONE * 2.2, OR)
	# la couronne de hublots dorés (au-dessus du pavillon)
	for k in range(14):
		var a: float = PI * 0.5 + (k - 6.5) * 0.2
		var d := Vector3(cos(a), 0, sin(a))
		ile._rond("vitre", p0 + Vector3(0, 0.42 * H_DOME, 0) + d * (Blob.rayon_goutte(0.42) * R_DOME + 0.05), d, 0.9, Color(1.0, 0.92, 0.7))
	_pavillon(blanc)
	_collisions_dome()
	_cour()
	_guichet_confiserie()
	# la rue du palais, les gardes, le perron ; et le chemin (pour le roi) jusqu'à la salle du trône
	ile._pt("av_n_0", ile.W(0, -55, 0.05))
	ile._pt("grille", ile.grille + Vector3(0, 0.05, 3.0))
	ile._link("rond_12", "av_n_0")
	ile._link("av_n_0", "grille")
	ile._spot("garde_1", ile.grille + Vector3(-3.2, 0, 1.6), Vector3(0, 0, 1), "debout", "grille")
	ile._spot("garde_2", ile.grille + Vector3(3.2, 0, 1.6), Vector3(0, 0, 1), "debout", "grille")
	ile._spot("garde_3", ile.grille + Vector3(-8.5, 0, 2.6), Vector3(0.3, 0, 1), "debout", "grille")
	ile._spot("palais_perron", ile.grille + Vector3(8.5, 0, 3.0), Vector3(-0.4, 0, 1), "debout", "grille")
	ile._pt("cour", ile.grille + Vector3(0, 0.05, -3.0))
	ile._pt("perron_p", L(0, 0.05, PAV_Z1 + 3.0))
	ile._pt("couloir", L(0, 0.05, (PAV_Z0 + PAV_Z1) * 0.5))
	# (la cour ne tient qu'à la rue du palais, pas au point de la grille : un garde qui flâne autour de sa
	# place, d'un point à l'autre, passerait à travers la grille fermée)
	ile._link("av_n_0", "cour")
	ile._link("cour", "perron_p")
	ile._link("perron_p", "couloir")
	ile.objets["grille"] = ile.grille + Vector3(0, 1.2, 1.2)
	porte_dehors = L(0, 0.0, PAV_Z1 + 1.6)
	ile.objets["porte_palais"] = porte_dehors
	for s2 in [-1.0, 1.0]:
		ile._reverbere(ile.W(s2 * 4.6, -58))


## Le pavillon d'entrée : un bloc blanc (troué du couloir) qui sort du dôme ; la façade, la porte.
func _pavillon(blanc: Color) -> void:
	var zc: float = (PAV_Z0 + PAV_Z1) * 0.5
	var lz: float = PAV_Z1 - PAV_Z0
	for s in [-1.0, 1.0]:
		var cx: float = s * (COULOIR + PAV) * 0.5
		ile._boite("pierre", L(cx, PAV_H * 0.5, zc), Vector3(PAV - COULOIR, PAV_H, lz), blanc)
		ile._collision_boite(L(cx, PAV_H * 0.5, zc), Vector3(PAV - COULOIR, PAV_H, lz), 0.0)
	ile._boite("pierre", L(0, (PORTE_H + PAV_H) * 0.5, zc), Vector3(COULOIR * 2.0, PAV_H - PORTE_H, lz), blanc)
	ile._collision_boite(L(0, (PORTE_H + PAV_H) * 0.5, zc), Vector3(COULOIR * 2.0, PAV_H - PORTE_H, lz), 0.0)
	# la corniche, le balcon sur le toit du pavillon
	ile._boite("pierre", L(0, PAV_H + 0.18, zc + 0.2), Vector3(PAV * 2.0 + 0.6, 0.36, lz + 0.4), Color(0.99, 0.98, 1.0))
	var x: float = -PAV
	while x <= PAV + 0.01:
		ile._tube("or", L(x, PAV_H + 0.36, PAV_Z1 + 0.1), L(x, PAV_H + 1.2, PAV_Z1 + 0.1), 0.05, 0.05, OR, 5)
		x += 0.62
	ile._tube("or", L(-PAV, PAV_H + 1.2, PAV_Z1 + 0.1), L(PAV, PAV_H + 1.2, PAV_Z1 + 0.1), 0.07, 0.07, OR, 6)
	_couronne(L(0, PAV_H + 0.4, PAV_Z1 - 1.2), 0.9)
	# la façade : deux pilastres d'or, le cadre de la porte, l'imposte qui luit et son arc d'or
	for s in [-1.0, 1.0]:
		ile._tube("or", L(s * (PAV - 0.6), 0.0, PAV_Z1 + 0.15), L(s * (PAV - 0.6), PAV_H, PAV_Z1 + 0.15), 0.3, 0.26, OR, 10)
		ile._boite("or", L(s * (PAV - 0.6), PAV_H - 0.25, PAV_Z1 + 0.15), Vector3(0.8, 0.4, 0.5), OR)
		ile._boite("or", L(s * (PAV - 0.6), 0.15, PAV_Z1 + 0.15), Vector3(0.8, 0.3, 0.5), OR)
		ile._boite("or", L(s * (COULOIR + 0.15), PORTE_H * 0.5, PAV_Z1 + 0.06), Vector3(0.3, PORTE_H + 0.1, 0.16), OR)
		# les lanternes de chaque côté de la porte
		ile._boule("ampoule", L(s * (COULOIR + 0.9), 4.6, PAV_Z1 + 0.35), Vector3(0.36, 0.5, 0.36), Color(1.0, 0.95, 0.82))
		ile._tube("or", L(s * (COULOIR + 0.9), 4.25, PAV_Z1 + 0.35), L(s * (COULOIR + 0.9), 4.25, PAV_Z1 + 0.02), 0.04, 0.04, OR, 5)
	ile._boite("or", L(0, PORTE_H + 0.08, PAV_Z1 + 0.06), Vector3(COULOIR * 2.0 + 0.6, 0.18, 0.16), OR)
	_demi_rond("vitre", L(0, PORTE_H + 0.2, PAV_Z1 + 0.05), Vector3(0, 0, 1), 1.75, Color(1.0, 0.9, 0.65))
	for k in range(10):
		var a0: float = PI * k / 10.0
		var a1: float = PI * (k + 1) / 10.0
		ile._tube("or", L(cos(a0) * 1.95, PORTE_H + 0.2 + sin(a0) * 1.95, PAV_Z1 + 0.08), L(cos(a1) * 1.95, PORTE_H + 0.2 + sin(a1) * 1.95, PAV_Z1 + 0.08), 0.12, 0.12, OR, 6)
	# le couloir : le tapis rouge, deux appliques
	ile._bande("toile", L(0, 0, PAV_Z1 + 1.2), L(0, 0, PAV_Z0 - 0.2), 2.6, Color(0.62, 0.08, 0.14), 0.04)
	for s in [-1.0, 1.0]:
		ile._boule("ampoule", L(s * (COULOIR - 0.12), 4.4, zc), Vector3(0.22, 0.3, 0.22), Color(1.0, 0.95, 0.82))
		ile._boite("or", L(s * (COULOIR - 0.05), 4.1, zc), Vector3(0.1, 0.3, 0.3), OR)
	# la grande porte : deux battants rouges cloutés d'or (ils s'ouvrent vers l'intérieur)
	for s in [-1.0, 1.0]:
		_battants_porte.append([_battant_porte(s), s])
	_col_porte = CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(COULOIR * 2.0, PORTE_H, 0.3)
	_col_porte.shape = bx
	_mobiles.add_child(_col_porte)
	_col_porte.global_position = L(0, PORTE_H * 0.5, PAV_Z1 - 0.25)


## Un battant de la grande porte ; « s » : -1 à gauche (vu de dehors), 1 à droite. Il tourne sur ses gonds.
func _battant_porte(s: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = "Porte_palais_%s" % ("g" if s < 0.0 else "d")
	_poser(pivot, self, L(s * COULOIR, 0.0, PAV_Z1 - 0.25))
	var sb := SurfaceTool.new()
	sb.begin(Mesh.PRIMITIVE_TRIANGLES)
	sb.set_normal(Vector3.UP)
	var so := SurfaceTool.new()
	so.begin(Mesh.PRIMITIVE_TRIANGLES)
	so.set_normal(Vector3.UP)
	var dx: float = -s
	var w: float = COULOIR
	sb.set_color(Color(0.5, 0.12, 0.2))
	Outils.boite(sb, Vector3(dx * w * 0.5, PORTE_H * 0.5, 0), Vector3(w - 0.04, PORTE_H - 0.02, 0.16))
	so.set_color(OR)
	# deux panneaux encadrés d'or, de chaque côté
	for face in [1.0, -1.0]:
		for pan in [[1.5, 2.2], [4.6, 2.6]]:
			var yc: float = pan[0]
			var hh: float = pan[1]
			var zf: float = face * 0.09
			Outils.boite(so, Vector3(dx * w * 0.5, yc + hh * 0.5, zf), Vector3(w * 0.7, 0.07, 0.04))
			Outils.boite(so, Vector3(dx * w * 0.5, yc - hh * 0.5, zf), Vector3(w * 0.7, 0.07, 0.04))
			Outils.boite(so, Vector3(dx * w * 0.15, yc, zf), Vector3(0.07, hh, 0.04))
			Outils.boite(so, Vector3(dx * w * 0.85, yc, zf), Vector3(0.07, hh, 0.04))
		# des clous d'or
		for k in range(5):
			Decor._boule(so, Vector3(dx * w * 0.5, 0.35 + k * 1.45, face * 0.1), Vector3.ONE * 0.09, 6, OR)
	# l'anneau du heurtoir, dehors
	Outils.tube(so, Vector3(dx * (w - 0.35), 3.2, 0.1), Vector3(dx * (w - 0.35), 3.2, 0.2), 0.16, 0.16, 10)
	sb.generate_normals()
	so.generate_normals()
	_mi(pivot, sb.commit(), ile._mats["bois"], Vector3.ZERO).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_mi(pivot, so.commit(), ile._mats["or"], Vector3.ZERO)
	return pivot


## Le dôme se touche comme une couronne épaisse (de MUR à 18,6 m) : des secteurs, sauf là où passe le
## couloir (le pavillon a ses propres murs). Dedans, la rotonde ; dehors, on ne frôle pas la goutte.
func _collisions_dome() -> void:
	var n: int = 36
	var r0: float = MUR
	var r1: float = 18.6
	for k in range(n):
		# (les secteurs se chevauchent un peu : pas de fente entre deux, même pour un rayon pile dans le joint)
		var a0: float = TAU * k / n - 0.004
		var a1: float = TAU * (k + 1) / n + 0.004
		var poly: Array = [Vector2(sin(a0) * r0, cos(a0) * r0), Vector2(sin(a0) * r1, cos(a0) * r1), Vector2(sin(a1) * r1, cos(a1) * r1), Vector2(sin(a1) * r0, cos(a1) * r0)]
		var x0: float = INF
		var x1: float = -INF
		var z1: float = -INF
		for v in poly:
			x0 = minf(x0, (v as Vector2).x)
			x1 = maxf(x1, (v as Vector2).x)
			z1 = maxf(z1, (v as Vector2).y)
		if x0 < COULOIR and x1 > -COULOIR and z1 > 0.0:
			for morceau in [_couper(poly, COULOIR, true), _couper(poly, -COULOIR, false)]:
				if (morceau as Array).size() >= 3:
					_prisme(morceau, 22.0)
		else:
			_prisme(poly, 22.0)


static func _couper(poly: Array, c: float, garder_plus: bool) -> Array:
	var out: Array = []
	for i in range(poly.size()):
		var a: Vector2 = poly[i]
		var b: Vector2 = poly[(i + 1) % poly.size()]
		var ia: bool = a.x >= c if garder_plus else a.x <= c
		var ib: bool = b.x >= c if garder_plus else b.x <= c
		if ia:
			out.append(a)
		if ia != ib:
			out.append(a.lerp(b, (c - a.x) / (b.x - a.x)))
	return out


func _prisme(poly: Array, h: float, base: Vector3 = Vector3.INF) -> void:
	var o: Vector3 = p0 if base == Vector3.INF else base
	var pts := PackedVector3Array()
	for v in poly:
		pts.append(Vector3((v as Vector2).x, 0.0, (v as Vector2).y))
		pts.append(Vector3((v as Vector2).x, h, (v as Vector2).y))
	var cs := CollisionShape3D.new()
	var sh := ConvexPolygonShape3D.new()
	sh.points = pts
	cs.shape = sh
	ile._corps.add_child(cs)
	cs.global_position = o


## La cour : ses murs, ses deux piliers, sa grille d'or à deux battants.
func _cour() -> void:
	ile.grille = ile.W(0, -66)
	var g: Vector3 = ile.grille
	for s in [-1.0, 1.0]:
		ile._boite("pierre", g + Vector3(s * 6.2, 2.0, 0), Vector3(1.4, 4.0, 1.4), Color(0.95, 0.93, 0.98))
		ile._boule("or", g + Vector3(s * 6.2, 4.4, 0), Vector3.ONE * 0.9, OR)
		ile._collision_boite(g + Vector3(s * 6.2, 2.0, 0), Vector3(1.4, 4.0, 1.4), 0.0)
		ile._boite("pierre", g + Vector3(s * 20.0, 1.1, 0), Vector3(26.0, 2.2, 0.8), Color(0.95, 0.93, 0.98))
		ile._collision_boite(g + Vector3(s * 20.0, 1.5, 0), Vector3(26.0, 3.0, 0.8), 0.0)
		ile._boite("pierre", g + Vector3(s * 33.0, 1.1, -17.0), Vector3(0.8, 2.2, 34.0), Color(0.95, 0.93, 0.98))
		ile._collision_boite(g + Vector3(s * 33.0, 1.5, -17.0), Vector3(0.8, 3.0, 34.0), 0.0)
		_battants_grille.append([_battant_grille(s), s])
	_col_grille = CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(11.0, 3.6, 0.5)
	_col_grille.shape = bx
	_mobiles.add_child(_col_grille)
	_col_grille.global_position = g + Vector3(0, 1.8, 0)
	ile._lampe(g + Vector3(0, 4.5, 2.0), Color(1.0, 0.85, 0.55), 14.0)


func _battant_grille(s: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = "Grille_palais_%s" % ("g" if s < 0.0 else "d")
	_poser(pivot, self, ile.grille + Vector3(s * 5.45, 0, 0))
	var so := SurfaceTool.new()
	so.begin(Mesh.PRIMITIVE_TRIANGLES)
	so.set_normal(Vector3.UP)
	so.set_color(OR)
	var dx: float = -s
	for k in range(9):
		var lx: float = 0.3 + k * 0.62
		var xm: float = s * 5.45 + dx * lx           # (la place du barreau, du milieu de la grille)
		Outils.tube(so, Vector3(dx * lx, 0.0, 0), Vector3(dx * lx, 3.6 + 0.4 * cos(xm * 0.3), 0), 0.05, 0.05, 5)
		Decor._boule(so, Vector3(dx * lx, 3.62 + 0.4 * cos(xm * 0.3), 0), Vector3.ONE * 0.16, 6, OR)
	Outils.tube(so, Vector3(0, 1.2, 0), Vector3(dx * 5.45, 1.2, 0), 0.07, 0.07, 5)
	Outils.tube(so, Vector3(0, 3.2, 0), Vector3(dx * 5.45, 3.2, 0), 0.07, 0.07, 5)
	# un médaillon (une goutte couronnée) près du milieu
	Decor._boule(so, Vector3(dx * 4.9, 2.2, 0), Vector3(0.6, 0.8, 0.1), 10, OR)
	so.generate_normals()
	_mi(pivot, so.commit(), ile._mats["or"], Vector3.ZERO).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return pivot


## Devant la confiserie de Dame Pectine, une petite table ronde : le plateau du roi attend là, sous sa cloche.
func _guichet_confiserie() -> void:
	for b in ile.portes_v257:
		if str(b["proprio"]) != "pectine":
			continue
		var door: Vector3 = b["door"]
		var out: Vector3 = b["out"]
		var x: Vector3 = out.cross(Vector3.UP).normalized()
		guichet = door + out * 1.5 - x * 3.6
		guichet.y = ile.centre.y
	if guichet == Vector3.ZERO:
		return
	var blanc := Color(0.97, 0.95, 1.0)
	ile._tube("pierre", guichet, guichet + Vector3(0, 0.92, 0), 0.07, 0.06, blanc, 8)
	ile._tube("pierre", guichet, guichet + Vector3(0, 0.05, 0), 0.32, 0.3, blanc, 12)
	ile._tube("pierre", guichet + Vector3(0, 0.92, 0), guichet + Vector3(0, 0.97, 0), 0.5, 0.5, blanc, 16)
	ile._disque("pierre", guichet + Vector3(0, 0.97, 0), 0.5, blanc, blanc, 16)
	ile._collision_cylindre(guichet, 0.5, 1.0)
	_plateau_guichet = _plateau(true)
	_poser(_plateau_guichet, self, guichet + Vector3(0, 0.98, 0))


## Un plateau d'argent ; « cloche » : sous sa cloche (plein), sinon la cloche posée à côté (vide).
func _plateau(cloche: bool) -> Node3D:
	var n := Node3D.new()
	var argent := _mat(Color(0.86, 0.88, 0.92), 0.15, 0.0, 0.9)
	_mi(n, _cyl(0.03, 0.36, 0.34, 24), argent, Vector3(0, 0.015, 0))
	if cloche:
		_mi(n, Blob.demi_boule(), argent, Vector3(0, 0.03, 0), Vector3(0.6, 0.7, 0.6))
		_mi(n, Blob.boule(), argent, Vector3(0, 0.22, 0), Vector3.ONE * 0.06)
	else:
		_mi(n, Blob.demi_boule(), argent, Vector3(0.5, 0.03, 0.15), Vector3(0.6, 0.7, 0.6), Vector3(0, 0, 18))
		# il ne reste que quelques miettes de gelée de lune
		for k in range(3):
			_mi(n, Blob.boule(), _mat(Color(0.75, 0.8, 1.0), 0.1, 0.4), Vector3(0.08 * k - 0.08, 0.04, 0.05 * (k % 2)), Vector3.ONE * 0.04)
	return n


# =================================================================== dedans : la salle du trône

func dedans() -> void:
	_coque("interieur", 0.5, 0.8, true)
	# les hublots, vus de dedans (ils luisent)
	for k in range(14):
		var a: float = PI * 0.5 + (k - 6.5) * 0.2
		var d := Vector3(cos(a), 0, sin(a))
		ile._rond("vitre", p0 + Vector3(0, 0.42 * (H_DOME - 0.8), 0) + d * (Blob.rayon_goutte(0.42) * R_DOME - 0.56), -d, 0.85, Color(1.0, 0.92, 0.7))
	# les étoiles d'or de la voûte
	for k in range(70):
		var t: float = _rng.randf_range(0.36, 0.9)
		var a2: float = _rng.randf() * TAU
		var r: float = Blob.rayon_goutte(t) * R_DOME - 0.56
		ile._boule("ampoule", p0 + Vector3(sin(a2) * r, t * (H_DOME - 0.8), cos(a2) * r), Vector3.ONE * _rng.randf_range(0.14, 0.26), Color(1.0, 0.88, 0.55), 6)
	# le sol de marbre (des cercles), deux filets d'or, une rose des vents au milieu
	ile._disque("marbre", L(0, 0.02, 0), ROTONDE + 0.5, Color(0.97, 0.95, 0.98), Color(0.92, 0.88, 0.95), 64)
	for k in range(4):
		ile._anneau("marbre", L(0, 0.026, 0), 1.6 + k * 2.6, 2.6 + k * 2.6, Color(0.88, 0.82, 0.92) if k % 2 == 0 else Color(0.98, 0.97, 1.0), 64)
	for rr in [3.95, 8.4]:
		ile._anneau("or", L(0, 0.032, 0), rr, rr + 0.12, OR, 64)
	for k in range(8):
		var a3: float = TAU * k / 8.0
		ile._bande("or", L(0, 0, 0), L(cos(a3) * (1.2 if k % 2 == 0 else 0.7), 0, sin(a3) * (1.2 if k % 2 == 0 else 0.7)), 0.2, OR, 0.036)
	# le tapis rouge, de la porte à l'estrade
	ile._bande("toile", L(0, 0, PAV_Z0), L(0, 0, DAIS_Z + 3.3), 3.0, Color(0.62, 0.08, 0.14), 0.045)
	for s in [-1.0, 1.0]:
		ile._bande("or", L(s * 1.55, 0, PAV_Z0), L(s * 1.55, 0, DAIS_Z + 3.3), 0.12, OR, 0.05)
	# l'intérieur de la porte : un cadre d'or, la tribune au-dessus (sur le pavillon)
	for s in [-1.0, 1.0]:
		ile._boite("or", L(s * (COULOIR + 0.12), PORTE_H * 0.5, PAV_Z0 - 0.06), Vector3(0.24, PORTE_H, 0.14), OR)
	ile._boite("or", L(0, PORTE_H + 0.1, PAV_Z0 - 0.06), Vector3(COULOIR * 2.0 + 0.5, 0.22, 0.14), OR)
	_couronne(L(0, PORTE_H + 0.35, PAV_Z0 - 0.35), 0.55)
	var x: float = -PAV
	while x <= PAV + 0.01:
		ile._tube("or", L(x, PAV_H, PAV_Z0 + 0.1), L(x, PAV_H + 0.85, PAV_Z0 + 0.1), 0.04, 0.04, OR, 5)
		x += 0.5
	ile._tube("or", L(-PAV, PAV_H + 0.85, PAV_Z0 + 0.1), L(PAV, PAV_H + 0.85, PAV_Z0 + 0.1), 0.06, 0.06, OR, 6)
	_colonnade()
	_trone()
	_chapeaux()
	_portraits()
	_lustre()
	_trappe()
	# le chemin du roi : de la porte à son trône (il ne le quitte jamais)
	ile._pt("salle_0", L(0, 0.05, 5.0))
	ile._link("couloir", "salle_0")
	trone = L(0, 0.75 + 0.6, -5.3)
	ile._pt("s_trone", trone + Vector3(0, 0.05, 0))
	ile._link("salle_0", "s_trone")
	ile.spots["trone"] = {"pos": trone, "face": Vector3(0, 0, 1), "pose": "debout", "node": "s_trone"}
	# V263 : la cour (de 15 h à 17 h, l'heure des audiences) : cinq Dignitaires de part et d'autre du tapis rouge
	var places_cour: Array = [Vector3(-3.0, 0, 3.0), Vector3(3.0, 0, 3.0), Vector3(-3.0, 0, 0.2), Vector3(3.0, 0, 0.2), Vector3(-3.0, 0, -2.4)]
	for k in range(places_cour.size()):
		var pc: Vector3 = places_cour[k]
		var nom: String = "cour_%d" % (k + 1)
		var pos: Vector3 = L(pc.x, 0.0, pc.z)
		ile._pt("s_" + nom, pos + Vector3(0, 0.05, 0))
		ile._link("s_" + nom, "salle_0")
		ile.spots[nom] = {"pos": pos, "face": Vector3(-signf(pc.x), 0, 0), "pose": "debout", "node": "s_" + nom}


## Seize colonnes blanches et or en rond (sauf devant : la porte), l'entablement, la balustrade entre elles.
func _colonnade() -> void:
	var blanc := Color(0.97, 0.96, 1.0)
	var cols: Array = []
	for k in range(16):
		if k in [15, 0, 1]:
			continue
		cols.append(P(90.0 + k * 22.5, ROTONDE, 0.0))
	# (deux de plus, de chaque côté de la porte, là où la rotonde touche le pavillon)
	var ac: float = rad_to_deg(acos((PAV + 0.25) / ROTONDE))
	var coins: Array = [P(180.0 - ac, ROTONDE, 0.0), P(ac, ROTONDE, 0.0)]
	for c in cols + coins:
		var b: Vector3 = c
		ile._tube("pierre", b + Vector3(0, 0.3, 0), b + Vector3(0, 7.1, 0), 0.3, 0.26, blanc, 12)
		ile._boite("or", b + Vector3(0, 0.15, 0), Vector3(0.78, 0.3, 0.78), OR)
		ile._boite("or", b + Vector3(0, 7.25, 0), Vector3(0.8, 0.36, 0.8), OR)
		ile._collision_cylindre(b, 0.34, 7.4)
	# l'entablement (sauf devant)
	var n: int = 64
	for k in range(n):
		var a0: float = TAU * k / n
		var a1: float = TAU * (k + 1) / n
		var q0: Vector3 = L(cos(a0) * ROTONDE, 0, sin(a0) * ROTONDE)
		var q1: Vector3 = L(cos(a1) * ROTONDE, 0, sin(a1) * ROTONDE)
		var m: Vector3 = (q0 + q1) * 0.5
		var am: float = rad_to_deg(TAU * (k + 0.5) / n)
		if am > ac and am < 180.0 - ac:
			continue
		var d: Vector3 = q1 - q0
		ile._boite("pierre", m + Vector3(0, 7.8, 0), Vector3(0.75, 0.6, d.length() + 0.04), blanc, atan2(d.x, d.z))
		ile._boite("or", m + Vector3(0, 7.47, 0), Vector3(0.8, 0.08, d.length() + 0.04), OR, atan2(d.x, d.z))
	# la balustrade, d'une colonne à la suivante (et jusqu'aux colonnes du pavillon)
	var tour: Array = cols.duplicate()
	var paires: Array = []
	for i in range(tour.size() - 1):
		paires.append([tour[i], tour[i + 1]])
	paires.append([coins[0], tour[0]])
	paires.append([tour[tour.size() - 1], coins[1]])
	for pr in paires:
		var a: Vector3 = pr[0]
		var b2: Vector3 = pr[1]
		var dir: Vector3 = (b2 - a).normalized()
		var a2: Vector3 = a + dir * 0.32
		var b3: Vector3 = b2 - dir * 0.32
		ile._tube("pierre", a2 + Vector3(0, 0.95, 0), b3 + Vector3(0, 0.95, 0), 0.08, 0.08, blanc, 6)
		ile._tube("pierre", a2 + Vector3(0, 0.12, 0), b3 + Vector3(0, 0.12, 0), 0.07, 0.07, blanc, 6)
		var long: float = a2.distance_to(b3)
		var nb: int = int(long / 0.42)
		for j in range(1, nb):
			var p: Vector3 = a2.lerp(b3, float(j) / nb)
			ile._tube("pierre", p + Vector3(0, 0.12, 0), p + Vector3(0, 0.9, 0), 0.06, 0.045, blanc, 6)


## L'estrade (trois marches rondes), le trône d'or et de velours, les deux candélabres, le guéridon.
func _trone() -> void:
	var rs: Array = [3.4, 2.9, 2.4]
	for k in range(3):
		var y0: float = k * 0.25
		var y1: float = (k + 1) * 0.25
		ile._tube("pierre", L(0, y0, DAIS_Z), L(0, y1, DAIS_Z), rs[k], rs[k], Color(0.97, 0.96, 1.0), 40)
		var dessus: Color = Color(0.2, 0.22, 0.62) if k == 2 else Color(0.97, 0.95, 0.98)
		ile._disque("toile" if k == 2 else "marbre", L(0, y1 + 0.005, DAIS_Z), rs[k], dessus, dessus, 40)
		ile._anneau("or", L(0, y1 + 0.012, DAIS_Z), rs[k] - 0.1, rs[k], OR, 40)
		ile._collision_cylindre(L(0, 0, DAIS_Z), rs[k], y1)
	var rouge := Color(0.62, 0.06, 0.14)
	var h: float = 0.75
	ile._boite("or", L(0, h + 0.3, -5.3), Vector3(2.6, 0.6, 2.0), OR)
	ile._collision_boite(L(0, h + 0.3, -5.3), Vector3(2.6, 0.6, 2.0), 0.0)
	ile._boite("toile", L(0, h + 0.66, -5.3), Vector3(2.3, 0.14, 1.8), rouge)
	ile._boule("or", L(0, h + 0.6 + 2.1, -6.55), Vector3(3.2, 4.4, 0.5), OR, 20)
	ile._boule("toile", L(0, h + 0.6 + 2.0, -6.28), Vector3(2.5, 3.7, 0.12), rouge, 20)
	ile._collision_boite(L(0, h + 0.6 + 2.1, -6.55), Vector3(3.2, 4.4, 0.5), 0.0)
	for s in [-1.0, 1.0]:
		ile._tube("or", L(s * 1.4, h + 1.25, -6.3), L(s * 1.4, h + 1.25, -4.4), 0.13, 0.13, OR, 8)
		ile._tube("or", L(s * 1.4, h + 0.6, -4.45), L(s * 1.4, h + 1.25, -4.45), 0.1, 0.1, OR, 8)
		ile._boule("or", L(s * 1.4, h + 1.28, -4.35), Vector3.ONE * 0.32, OR, 8)
	_couronne(L(0, h + 0.6 + 4.35, -6.55), 0.6)
	# les candélabres, de chaque côté de l'estrade
	for s in [-1.0, 1.0]:
		var c: Vector3 = L(s * 4.3, 0, -2.4)
		ile._tube("or", c, c + Vector3(0, 0.1, 0), 0.4, 0.35, OR, 10)
		ile._tube("or", c, c + Vector3(0, 2.2, 0), 0.07, 0.05, OR, 8)
		for j in range(3):
			var aj: float = TAU * j / 3.0
			var bras: Vector3 = c + Vector3(cos(aj) * 0.45, 2.15, sin(aj) * 0.45)
			ile._tube("or", c + Vector3(0, 1.9, 0), bras, 0.04, 0.04, OR, 5)
			ile._boule("ampoule", bras + Vector3(0, 0.18, 0), Vector3(0.18, 0.28, 0.18), Color(1.0, 0.95, 0.82))
		ile._collision_cylindre(c, 0.4, 2.3)
		_lumiere(c + Vector3(0, 2.6, 0), Color(1.0, 0.85, 0.6), 9.0, 1.1)
	# le guéridon, où le plateau du roi reviendra vide
	var g: Vector3 = L(3.9, 0, -5.6)
	ile._tube("or", g, g + Vector3(0, 0.9, 0), 0.06, 0.05, OR, 8)
	ile._tube("or", g, g + Vector3(0, 0.05, 0), 0.3, 0.28, OR, 12)
	ile._tube("marbre", g + Vector3(0, 0.9, 0), g + Vector3(0, 0.95, 0), 0.5, 0.5, Color(0.97, 0.95, 0.98), 16)
	ile._disque("marbre", g + Vector3(0, 0.95, 0), 0.5, Color(0.97, 0.95, 0.98), Color(0.97, 0.95, 0.98), 16)
	ile._collision_cylindre(g, 0.5, 1.0)
	_plateau_roi = _plateau(false)
	_poser(_plateau_roi, self, g + Vector3(0, 0.96, 0))
	_plateau_roi.visible = false


## Le portemanteau du roi : douze patères d'or en arc, à l'est, et un chapeau sur chacune.
func _chapeaux() -> void:
	var a0: float = -62.0
	var pasa: float = 80.0 / 11.0
	var prec: Vector3 = Vector3.INF
	for k in range(CHAPEAUX.size()):
		var deg: float = a0 + k * pasa
		var pied: Vector3 = P(deg, 9.2, 0.0)
		ile._tube("or", pied, pied + Vector3(0, 0.06, 0), 0.22, 0.2, OR, 10)
		ile._tube("or", pied, pied + Vector3(0, 1.45, 0), 0.045, 0.035, OR, 6)
		ile._boule("or", pied + Vector3(0, 1.47, 0), Vector3.ONE * 0.1, OR, 6)
		if prec != Vector3.INF:
			ile._tube("or", prec + Vector3(0, 1.1, 0), pied + Vector3(0, 1.1, 0), 0.025, 0.025, OR, 5)
		prec = pied
		ile._collision_cylindre(pied, 0.12, 1.5)
		var hat: Node3D = _chapeau(str(CHAPEAUX[k]))
		hat.name = "Chapeau_" + str(CHAPEAUX[k])
		_poser(hat, self, pied + Vector3(0, 1.5, 0))
		var vers: Vector3 = p0 - pied
		hat.rotation.y = atan2(vers.x, vers.z)
		chapeaux.append([hat, hat.position.y, 0.0, P(deg, 8.0, 0.0)])


## Un chapeau (posé : sa base à 0), face vers +Z.
func _chapeau(sorte: String) -> Node3D:
	var n := Node3D.new()
	var noir := _mat(Color(0.08, 0.07, 0.1), 0.4)
	var blanc := _mat(Color(0.97, 0.96, 0.94), 0.7)
	var or_m := _mat(OR, 0.25, 0.25, 0.9)
	var bd := Blob.demi_boule()
	var bo := Blob.boule()
	match sorte:
		"melon":
			_mi(n, _cyl(0.03, 0.3, 0.3), noir, Vector3(0, 0.015, 0))
			_mi(n, bd, noir, Vector3(0, 0.02, 0), Vector3(0.42, 0.62, 0.42))
		"haut_de_forme":
			_mi(n, _cyl(0.03, 0.32, 0.32), noir, Vector3(0, 0.015, 0))
			_mi(n, _cyl(0.46, 0.2, 0.18), noir, Vector3(0, 0.25, 0))
			_mi(n, _cyl(0.07, 0.185, 0.185), _mat(Color(0.7, 0.15, 0.2), 0.5), Vector3(0, 0.08, 0))
		"bonnet_poil":
			for k in range(4):
				_mi(n, bo, _mat(Color(0.06, 0.05, 0.07), 0.95), Vector3(0.01 * (k % 2), 0.08 + k * 0.13, 0), Vector3(0.46 - k * 0.04, 0.24, 0.46 - k * 0.04))
		"perruque":
			for k in range(9):
				var a: float = TAU * k / 9.0
				_mi(n, bo, blanc, Vector3(cos(a) * 0.17, 0.08 + 0.05 * (k % 2), sin(a) * 0.17), Vector3.ONE * 0.15)
			_mi(n, bo, blanc, Vector3(0, 0.2, 0), Vector3(0.36, 0.2, 0.36))
			_mi(n, bo, blanc, Vector3(0, 0.1, -0.2), Vector3(0.12, 0.3, 0.12))
		"toque":
			_mi(n, _cyl(0.16, 0.17, 0.16), blanc, Vector3(0, 0.08, 0))
			_mi(n, bo, blanc, Vector3(0, 0.22, 0), Vector3(0.44, 0.22, 0.44))
		"casquette":
			_mi(n, bd, _mat(Color(0.2, 0.3, 0.75), 0.5), Vector3(0, 0.0, 0), Vector3(0.4, 0.36, 0.4))
			_mi(n, _cyl(0.015, 0.16, 0.16), _mat(Color(0.2, 0.3, 0.75), 0.5), Vector3(0, 0.02, 0.2), Vector3(1.0, 1.0, 0.7))
			_mi(n, bo, or_m, Vector3(0, 0.13, 0.17), Vector3.ONE * 0.05)
		"beret":
			_mi(n, bo, _mat(Color(0.55, 0.35, 0.75), 0.8), Vector3(0.02, 0.05, 0), Vector3(0.44, 0.1, 0.42), Vector3(0, 0, -8))
			_mi(n, bo, _mat(Color(0.55, 0.35, 0.75), 0.8), Vector3(0.02, 0.11, 0), Vector3.ONE * 0.04)
		"tiare":
			_mi(n, _cyl(0.05, 0.17, 0.18), or_m, Vector3(0, 0.025, 0))
			for k in range(5):
				var a2: float = PI * 0.5 + (k - 2) * 0.35
				_mi(n, bo, _mat(Color(0.6, 0.85, 1.0), 0.05, 0.6), Vector3(cos(a2) * 0.18, 0.07 + 0.025 * (2 - absi(k - 2)), sin(a2) * 0.18), Vector3.ONE * 0.06)
		"bicorne":
			_mi(n, bo, noir, Vector3(0, 0.12, 0), Vector3(0.62, 0.24, 0.2))
			_mi(n, bo, or_m, Vector3(0.12, 0.15, 0.09), Vector3(0.08, 0.08, 0.03))
			_mi(n, bo, _mat(Color(0.85, 0.1, 0.2), 0.5), Vector3(0.12, 0.15, 0.1), Vector3(0.05, 0.05, 0.02))
		"pierre":
			# le vieux chapeau de pierre, plus vieux que l'île ; un œil gravé, à peine luisant
			_pierre_m = StandardMaterial3D.new()
			_pierre_m.albedo_color = Color(0.55, 0.55, 0.6)
			_pierre_m.roughness = 0.95
			_mi(n, _cyl(0.4, 0.06, 0.26, 10), _pierre_m, Vector3(0, 0.2, 0))
			_mi(n, _cyl(0.05, 0.3, 0.3, 10), _pierre_m, Vector3(0, 0.025, 0))
			var oeil_m := StandardMaterial3D.new()
			oeil_m.albedo_color = LUEUR
			oeil_m.emission_enabled = true
			oeil_m.emission = LUEUR
			oeil_m.emission_energy_multiplier = 0.25
			_mi(n, bo, oeil_m, Vector3(0, 0.17, 0.2), Vector3(0.14, 0.07, 0.03), Vector3(-22, 0, 0)).name = "Oeil_grave"
			_mi(n, bo, _mat(Color(0.05, 0.04, 0.1), 0.3), Vector3(0, 0.17, 0.213), Vector3(0.04, 0.05, 0.02), Vector3(-22, 0, 0))
			for k in range(3):
				_mi(n, bo, _mat(Color(0.3, 0.5, 0.3), 0.95), Vector3(0.12 * (k - 1), 0.05 + 0.02 * k, -0.18), Vector3.ONE * 0.07)
		"plume":
			_mi(n, _cyl(0.025, 0.38, 0.38), _mat(Color(0.35, 0.12, 0.3), 0.7), Vector3(0, 0.015, 0))
			_mi(n, _cyl(0.14, 0.17, 0.19), _mat(Color(0.35, 0.12, 0.3), 0.7), Vector3(0, 0.09, 0))
			_mi(n, bo, _mat(Color(0.95, 0.85, 0.4), 0.6), Vector3(-0.12, 0.38, -0.05), Vector3(0.06, 0.55, 0.12), Vector3(0, 0, 25))
		"couronne_voyage":
			_mi(n, _cyl(0.05, 0.14, 0.15), or_m, Vector3(0, 0.025, 0))
			for k in range(5):
				var a3: float = TAU * k / 5.0
				_mi(n, _cyl(0.12, 0.0, 0.035, 6), or_m, Vector3(cos(a3) * 0.14, 0.11, sin(a3) * 0.14))
	return n


## Quatre portraits des rois d'avant (à l'ouest, entre les colonnes) ; des bannières bleu roi (à l'est).
func _portraits() -> void:
	var fonds: Array = [Color(0.12, 0.3, 0.2), Color(0.38, 0.08, 0.12), Color(0.1, 0.14, 0.36), Color(0.3, 0.12, 0.34)]
	var rois: Array = [Color(0.45, 0.7, 1.0), Color(1.0, 0.6, 0.3), Color(0.6, 0.9, 0.55), Color(0.95, 0.55, 0.8)]
	for k in range(4):
		var deg: float = 168.75 + k * 22.5
		var c: Vector3 = P(deg, 11.42, 3.5)
		var dir: Vector3 = (c - p0)
		dir.y = 0.0
		dir = dir.normalized()
		var tour: float = atan2(dir.x, dir.z)
		var tg: Vector3 = dir.cross(Vector3.UP).normalized()
		ile._boite("toile", c, Vector3(2.4, 3.2, 0.06), fonds[k], tour)
		for s in [-1.0, 1.0]:
			ile._boite("or", c + Vector3(0, s * 1.68, 0) - dir * 0.03, Vector3(2.75, 0.18, 0.1), OR, tour)
			ile._boite("or", c + tg * s * 1.3 - dir * 0.03, Vector3(0.18, 3.5, 0.1), OR, tour)
		# le roi peint : une goutte, sa couronne, ses yeux mi-clos
		var f: Vector3 = c - dir * 0.05
		ile._rond("toile", f + Vector3(0, -0.3, 0), -dir, 0.85, rois[k], 1.15)
		ile._rond("toile", f + Vector3(0, 0.55, 0) - dir * 0.002, -dir, 0.42, rois[k], 1.0)
		ile._boite("or", f + Vector3(0, 1.0, 0) - dir * 0.004, Vector3(0.55, 0.2, 0.01), OR, tour)
		for s2 in [-1.0, 1.0]:
			ile._rond("toile", f + tg * s2 * 0.25 + Vector3(0, 0.05, 0) - dir * 0.006, -dir, 0.13, Color(0.98, 0.98, 1.0), 0.6)
			ile._rond("toile", f + tg * s2 * 0.25 + Vector3(0, 0.02, 0) - dir * 0.009, -dir, 0.06, Color(0.08, 0.06, 0.12), 0.8)
		# le petit œil peint, en haut à gauche (sur tous les portraits)
		var coin: Vector3 = f + tg * 0.85 + Vector3(0, 1.25, 0) - dir * 0.006
		ile._rond("toile", coin, -dir, 0.12, Color(0.98, 0.98, 1.0), 0.55)
		ile._rond("toile", coin - dir * 0.003, -dir, 0.05, LUEUR.darkened(0.2), 1.0)
		# la plaque
		ile._boite("or", P(deg, 11.3, 1.45), Vector3(0.9, 0.3, 0.06), OR, tour)
		portraits.append(P(deg, 10.1, 0.0))
	for k in range(4):
		var deg2: float = 11.25 - k * 22.5
		var c2: Vector3 = P(deg2, 11.45, 5.0)
		var dir2: Vector3 = c2 - p0
		dir2.y = 0.0
		dir2 = dir2.normalized()
		var tour2: float = atan2(dir2.x, dir2.z)
		ile._boite("toile", c2, Vector3(1.7, 4.4, 0.05), Color(0.16, 0.2, 0.62), tour2)
		ile._boite("or", c2 + Vector3(0, -2.25, 0), Vector3(1.75, 0.16, 0.07), OR, tour2)
		# (une couronne d'or brodée)
		var tg2: Vector3 = dir2.cross(Vector3.UP).normalized()
		var e2: Vector3 = c2 + Vector3(0, 0.8, 0) - dir2 * 0.04
		ile._boite("or", e2, Vector3(0.9, 0.2, 0.02), OR, tour2)
		for j in range(3):
			var ej: Vector3 = e2 + tg2 * (float(j) - 1.0) * 0.36 + Vector3(0, 0.26 + 0.08 * float(j % 2 == 0), 0)
			ile._boite("or", ej, Vector3(0.14, 0.36 + 0.12 * float(j == 1), 0.02), OR, tour2)
			ile._rond("ampoule", ej + Vector3(0, 0.26 + 0.06 * float(j == 1), 0) - dir2 * 0.01, -dir2, 0.09, Color(1.0, 0.9, 0.6))


## Le lustre : deux couronnes d'or, seize ampoules, la chaîne jusqu'en haut de la voûte ; sa lumière.
func _lustre() -> void:
	var c: Vector3 = L(0, 9.6, 0)
	_cercle("or", c, 2.3, 0.07, OR, 24)
	_cercle("or", c + Vector3(0, 0.7, 0), 1.4, 0.06, OR, 18)
	for k in range(8):
		var a: float = TAU * k / 8.0
		ile._tube("or", c + Vector3(cos(a) * 2.3, 0, sin(a) * 2.3), c + Vector3(cos(a) * 0.3, 1.6, sin(a) * 0.3), 0.04, 0.04, OR, 5)
	for k in range(16):
		var a2: float = TAU * k / 16.0
		var b: Vector3 = c + Vector3(cos(a2) * 2.3, 0.05, sin(a2) * 2.3)
		ile._tube("or", b, b + Vector3(0, 0.12, 0), 0.09, 0.07, OR, 6)
		ile._boule("ampoule", b + Vector3(0, 0.3, 0), Vector3(0.2, 0.32, 0.2), Color(1.0, 0.95, 0.82))
	ile._boule("or", c + Vector3(0, 1.6, 0), Vector3.ONE * 0.5, OR, 8)
	ile._tube("or", c + Vector3(0, 1.6, 0), L(0, H_DOME - 1.0, 0), 0.06, 0.06, OR, 6)
	_lumiere(c - Vector3(0, 0.6, 0), Color(1.0, 0.86, 0.62), 18.0, 2.6)


## Derrière le trône : une dalle grise, plus vieille que le sol, un œil gravé dessus. Dessous, l'escalier.
func _trappe() -> void:
	trappe = L(0, 0, TRAPPE_Z)
	sortie_trappe = L(-2.3, 0.1, TRAPPE_Z + 0.4)
	# le trou (on ne le voit que la dalle poussée) : du noir, le haut des premières marches
	ile._boite("noir", trappe + Vector3(0, 0.008, 0), Vector3(1.8, 0.01, 1.8), Color(0, 0, 0))
	for k in range(3):
		ile._boite("pierre", trappe + Vector3(0, 0.014 + k * 0.001, 0.6 - k * 0.38), Vector3(1.7, 0.004, 0.28), Color(0.5, 0.48, 0.56).darkened(k * 0.3))
	ile._anneau("or", trappe + Vector3(0, 0.03, 0), 1.25, 1.35, OR, 32)
	_dalle = Node3D.new()
	_dalle.name = "Trappe_dalle"
	_poser(_dalle, self, trappe)
	var gris := _mat(Color(0.56, 0.56, 0.62), 0.9)
	var bx := BoxMesh.new()
	bx.size = Vector3(1.95, 0.08, 1.95)
	_mi(_dalle, bx, gris, Vector3(0, 0.04, 0))
	var oeil := _mat(LUEUR, 0.3, 0.6)
	_mi(_dalle, Blob.boule(), oeil, Vector3(0, 0.08, 0), Vector3(0.95, 0.02, 0.42))
	_mi(_dalle, Blob.boule(), gris, Vector3(0, 0.082, 0), Vector3(0.78, 0.02, 0.28))
	_mi(_dalle, Blob.boule(), _mat(Color(0.05, 0.04, 0.1), 0.3), Vector3(0, 0.085, 0), Vector3(0.22, 0.02, 0.22))
	# la petite barrière d'or (elle sort du sol quand la dalle glisse)
	_garde_trappe = Node3D.new()
	_garde_trappe.name = "Trappe_garde"
	_poser(_garde_trappe, self, trappe)
	var or_m := _mat(OR, 0.25, 0.25, 0.9)
	for s in [-1.0, 1.0]:
		for s2 in [-1.0, 1.0]:
			_mi(_garde_trappe, _cyl(0.95, 0.04, 0.04, 6), or_m, Vector3(s * 1.05, 0.47, s2 * 1.05))
		_mi(_garde_trappe, _cyl(2.1, 0.035, 0.035, 6), or_m, Vector3(s * 1.05, 0.92, 0), Vector3.ONE, Vector3(90, 0, 0))
		_mi(_garde_trappe, _cyl(2.1, 0.035, 0.035, 6), or_m, Vector3(0, 0.92, s * 1.05), Vector3.ONE, Vector3(0, 0, 90))
	_garde_trappe.position.y -= 1.2
	for k in range(4):
		var cs := CollisionShape3D.new()
		var b := BoxShape3D.new()
		b.size = Vector3(2.2, 1.0, 0.15) if k < 2 else Vector3(0.15, 1.0, 2.2)
		cs.shape = b
		_mobiles.add_child(cs)
		var off: Vector3 = Vector3(0, 0.5, 1.05 * (1.0 if k == 0 else -1.0)) if k < 2 else Vector3(1.05 * (1.0 if k == 2 else -1.0), 0.5, 0)
		cs.global_position = trappe + off
		cs.disabled = true
		_col_trappe.append(cs)


# =================================================================== dessous : la salle des Anciens

func salle_construire() -> void:
	salle = ile.centre + SALLE_LOCAL
	var st: SurfaceTool = ile._outil("interieur")
	# la coque : un mur droit, puis la voûte (vue de dedans)
	var n: int = 48
	var pas: int = 16
	var anneaux: Array = []
	for j in range(pas + 1):
		var r: float = SALLE_R
		var y: float = 0.0
		if j <= 3:
			y = SALLE_MUR * j / 3.0
		else:
			var u: float = float(j - 3) / float(pas - 3)
			y = SALLE_MUR + (SALLE_H - SALLE_MUR) * sin(u * PI * 0.5)
			r = SALLE_R * cos(u * PI * 0.5)
		var ring: Array = []
		for i in range(n + 1):
			var a: float = TAU * float(i) / n
			ring.append(salle + Vector3(cos(a) * r, y, sin(a) * r))
		anneaux.append(ring)
	for j in range(pas):
		var tm: float = (float(j) + 0.5) / pas
		st.set_color(Color(0.1, 0.085, 0.19).lerp(Color(0.03, 0.025, 0.07), tm))
		for i in range(n):
			var q0: Vector3 = anneaux[j][i]
			var q1: Vector3 = anneaux[j][i + 1]
			var r0: Vector3 = anneaux[j + 1][i]
			var r1: Vector3 = anneaux[j + 1][i + 1]
			for v in [q0, r0, q1, q1, r0, r1]:
				st.add_vertex(v)
	# le sol sombre et ses cercles de runes
	ile._disque("interieur", salle + Vector3(0, 0.02, 0), SALLE_R + 0.05, Color(0.05, 0.045, 0.09), Color(0.08, 0.07, 0.14), 64)
	for rr in [[3.0, 3.16], [6.7, 6.82], [10.55, 10.66]]:
		ile._anneau("rune", salle + Vector3(0, 0.03, 0), rr[0], rr[1], LUEUR, 64)
	for k in range(12):
		var a2: float = TAU * k / 12.0 + 0.13
		ile._bande("rune", salle + Vector3(cos(a2) * 3.4, 0, sin(a2) * 3.4), salle + Vector3(cos(a2) * 6.4, 0, sin(a2) * 6.4), 0.07, LUEUR, 0.032)
	for k in range(24):
		var a3: float = TAU * k / 24.0
		ile._disque("rune", salle + Vector3(cos(a3) * 8.6, 0.033, sin(a3) * 8.6), 0.12, LUEUR, LUEUR, 8)
	# le filet de runes tout autour du mur
	for k in range(48):
		var a4: float = TAU * k / 48.0
		var a5: float = TAU * (k + 1) / 48.0
		ile._tube("rune", salle + Vector3(cos(a4), 0, sin(a4)) * (SALLE_R - 0.06) + Vector3(0, 4.3, 0), salle + Vector3(cos(a5), 0, sin(a5)) * (SALLE_R - 0.06) + Vector3(0, 4.3, 0), 0.04, 0.04, LUEUR, 4)
	# des points de lumière dans la voûte
	for k in range(90):
		var u2: float = _rng.randf_range(0.15, 0.95)
		var a6: float = _rng.randf() * TAU
		var r2: float = SALLE_R * cos(u2 * PI * 0.5) - 0.08
		ile._boule("rune", salle + Vector3(cos(a6) * r2, SALLE_MUR + (SALLE_H - SALLE_MUR) * sin(u2 * PI * 0.5) - 0.05, sin(a6) * r2), Vector3.ONE * _rng.randf_range(0.06, 0.14), LUEUR, 6)
	# ce qui arrête : le sol, le mur
	ile._collision_cylindre(salle - Vector3(0, 1.0, 0), SALLE_R + 0.3, 1.0)
	for k in range(36):
		var b0: float = TAU * k / 36.0 - 0.004
		var b1: float = TAU * (k + 1) / 36.0 + 0.004
		var poly: Array = [Vector2(cos(b0) * 12.6, sin(b0) * 12.6), Vector2(cos(b0) * 13.8, sin(b0) * 13.8), Vector2(cos(b1) * 13.8, sin(b1) * 13.8), Vector2(cos(b1) * 12.6, sin(b1) * 12.6)]
		_prisme(poly, SALLE_H, salle)
	_escalier_salle()
	_grand_oeil()
	_miroirs()
	_yeux_peints()
	_anciens()
	_lumiere(salle + Vector3(0, SALLE_H - 2.0, 0), Color(0.7, 0.55, 1.0), 18.0, 0.8)


## L'escalier en colimaçon qui remonte au palais : il se perd dans un trou noir de la voûte.
func _escalier_salle() -> void:
	var c: Vector3 = SA(ESCALIER, 9.4, 0.0)
	var sombre := Color(0.32, 0.3, 0.42)
	ile._tube("pierre", c, c + Vector3(0, 11.5, 0), 0.32, 0.3, sombre, 12)
	for k in range(22):
		var a: float = k * 0.5
		var d := Vector3(cos(a), 0, sin(a))
		ile._boite("pierre", c + d * 1.05 + Vector3(0, 0.25 + k * 0.4, 0), Vector3(0.62, 0.1, 1.5), sombre.lightened(0.15 * float(k % 2)), atan2(d.x, d.z))
	ile._disque("noir", c + Vector3(0, 9.55, 0), 2.3, Color(0, 0, 0), Color(0, 0, 0), 24)
	ile._collision_cylindre(c, 2.0, 3.0)
	arrivee_salle = SA(ESCALIER, 6.6, 0.1)
	remonter = SA(ESCALIER, 7.6, 0.0)


## Le Grand Œil : il flotte au-dessus d'une vasque de lumière, il suit du regard, il cligne parfois.
func _grand_oeil() -> void:
	var sombre := Color(0.22, 0.2, 0.32)
	ile._tube("pierre", salle, salle + Vector3(0, 1.0, 0), 1.3, 1.1, sombre, 24)
	ile._disque("rune", salle + Vector3(0, 1.0, 0), 1.0, LUEUR.lightened(0.3), LUEUR, 24)
	ile._anneau("or", salle + Vector3(0, 1.005, 0), 1.0, 1.12, OR, 24)
	ile._collision_cylindre(salle, 1.35, 1.0)
	oeil_pos = salle + Vector3(0, 4.6, 0)
	# le rayon qui monte de la vasque jusqu'à l'œil
	var rayon := StandardMaterial3D.new()
	rayon.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rayon.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rayon.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	rayon.albedo_color = Color(0.3, 0.75, 1.0, 0.12)
	rayon.cull_mode = BaseMaterial3D.CULL_DISABLED
	var ry := MeshInstance3D.new()
	ry.mesh = _cyl(2.6, 0.3, 0.55, 20)
	ry.material_override = rayon
	ry.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_poser(ry, self, salle + Vector3(0, 2.3, 0))
	_oeil = Node3D.new()
	_oeil.name = "Grand_Oeil"
	_poser(_oeil, self, oeil_pos)
	_oeil_pivot = Node3D.new()
	_oeil.add_child(_oeil_pivot)
	var bo := Blob.boule()
	var blanc := StandardMaterial3D.new()
	blanc.albedo_color = Color(0.96, 0.95, 1.0)
	blanc.roughness = 0.12
	blanc.metallic_specular = 0.9
	blanc.emission_enabled = true
	blanc.emission = Color(0.55, 0.55, 0.75)
	blanc.emission_energy_multiplier = 0.35
	_mi(_oeil_pivot, bo, blanc, Vector3.ZERO, Vector3.ONE * 3.0)
	_mi(_oeil_pivot, bo, _mat(Color(0.55, 0.35, 1.0), 0.1, 1.6), Vector3(0, 0, -1.3), Vector3(1.8, 1.8, 0.55))
	_mi(_oeil_pivot, bo, _mat(LUEUR, 0.1, 2.0), Vector3(0, 0, -1.42), Vector3(1.15, 1.15, 0.4))
	_mi(_oeil_pivot, bo, _mat(Color(0.02, 0.01, 0.05), 0.1), Vector3(0, 0, -1.6), Vector3(0.5, 0.85, 0.16))
	_mi(_oeil_pivot, bo, _mat(Color(1, 1, 1), 0.1, 1.5), Vector3(0.32, 0.38, -1.62), Vector3.ONE * 0.2)
	var paup := StandardMaterial3D.new()
	paup.albedo_color = Color(0.36, 0.28, 0.72)
	paup.roughness = 0.1
	paup.metallic_specular = 0.9
	paup.clearcoat_enabled = true
	paup.clearcoat = 1.0
	paup.rim_enabled = true
	paup.rim = 0.5
	paup.cull_mode = BaseMaterial3D.CULL_DISABLED
	# (les paupières : celle du haut, un peu baissée — l'air entendu, comme tous les Blobs — cligne parfois)
	_paupiere = _mi(_oeil_pivot, Blob.demi_boule(), paup, Vector3.ZERO, Vector3.ONE * 3.12, Vector3(22, 0, 0))
	_mi(_oeil_pivot, Blob.demi_boule(), paup, Vector3.ZERO, Vector3.ONE * 3.1, Vector3(150, 0, 0))
	_oeil_anneau = Node3D.new()
	_oeil.add_child(_oeil_anneau)
	var to := TorusMesh.new()
	to.inner_radius = 2.35
	to.outer_radius = 2.42
	to.rings = 48
	to.ring_segments = 6
	_mi(_oeil_anneau, to, _mat(LUEUR, 0.2, 1.8), Vector3.ZERO, Vector3.ONE, Vector3(70, 0, 15))
	_lumiere(oeil_pos + Vector3(0, -0.5, 0), Color(0.6, 0.8, 1.0), 22.0, 2.2)


## Les quatre miroirs, tournés vers les quatre villes d'en bas. Chacun a sa caméra (rendue quand on descend).
func _miroirs() -> void:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, cull_back;
uniform sampler2D vue : source_color, filter_linear;
uniform vec3 teinte = vec3(0.7, 0.9, 1.0);
uniform float vu = 0.0;
void fragment() {
	vec2 c = (UV - 0.5) * 2.0;
	float r = length(c);
	if (r > 1.0) { discard; }
	vec2 w = UV + vec2(sin(UV.y * 18.0 + TIME * 1.3), cos(UV.x * 14.0 + TIME * 1.1)) * 0.004;
	vec3 img = texture(vue, w).rgb * 1.15;
	float vig = smoothstep(1.0, 0.55, r);
	vec3 fond = teinte * (0.12 + 0.06 * sin(TIME * 0.8 + UV.y * 6.0));
	ALBEDO = mix(fond, mix(fond, img * mix(vec3(1.0), teinte, 0.2), vu), vig);
}
"""
	for v in VILLES:
		var ville: Vector3 = ile.sol.centre + (v[1] as Vector3)
		var d := Vector3(ville.x - ile.centre.x, 0, ville.z - ile.centre.z).normalized()
		var deg: float = rad_to_deg(atan2(d.z, d.x))
		var pos: Vector3 = SA(deg, SALLE_R - 0.65, 2.7)
		var nd := Node3D.new()
		nd.name = "Miroir_" + str(v[0])
		_poser(nd, self, pos)
		# (le dos au mur, la face vers le milieu ; sans look_at : il veut le nœud déjà dans l'arbre)
		nd.basis = Basis.looking_at(d, Vector3.UP)
		# le cadre d'or (un anneau étiré en ovale), une goutte couronnée en haut
		var to := TorusMesh.new()
		to.inner_radius = 0.92
		to.outer_radius = 1.04
		to.rings = 40
		to.ring_segments = 8
		_mi(nd, to, _mat(OR, 0.25, 0.3, 0.9), Vector3.ZERO, Vector3(1.1, 1.0, 1.55), Vector3(90, 0, 0))
		_mi(nd, Blob.boule(), _mat(OR, 0.25, 0.3, 0.9), Vector3(0, 1.72, 0.02), Vector3(0.3, 0.38, 0.12))
		# la vue
		var vp := SubViewport.new()
		vp.name = "Vue_" + str(v[0])
		vp.size = Vector2i(320, 480)
		vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		vp.msaa_3d = Viewport.MSAA_DISABLED
		add_child(vp)
		var cam := Camera3D.new()
		cam.fov = 52.0
		cam.near = 0.5
		cam.far = 6000.0
		vp.add_child(cam)
		cam.current = true
		var m := ShaderMaterial.new()
		m.shader = sh
		m.set_shader_parameter("vue", vp.get_texture())
		var q := QuadMesh.new()
		q.size = Vector2(2.1, 3.1)
		_mi(nd, q, m, Vector3(0, 0, 0.01))
		miroirs.append({"id": str(v[0]), "pos": pos, "devant": SA(deg, SALLE_R - 2.4, 0.0), "vp": vp, "cam": cam, "mat": m, "dir": d, "deg": deg, "noeud": nd})


## Des yeux peints sur le mur, entre les miroirs (ils regardent tous vers le milieu).
func _yeux_peints() -> void:
	var pris: Array = [ESCALIER]
	for m in miroirs:
		pris.append(float(m["deg"]))
	for k in range(16):
		var deg: float = k * 22.5 + 11.25
		var libre: bool = true
		for a in pris:
			if absf(wrapf(deg - float(a), -180.0, 180.0)) < 16.0:
				libre = false
		if not libre:
			continue
		var c: Vector3 = SA(deg, SALLE_R - 0.05, 2.8)
		var dir: Vector3 = c - salle
		dir.y = 0.0
		dir = dir.normalized()
		ile._rond("interieur", c, -dir, 0.75, Color(0.85, 0.84, 0.95), 0.5)
		ile._rond("rune", c - dir * 0.01, -dir, 0.3, LUEUR.darkened(0.25), 1.0)
		ile._rond("noir", c - dir * 0.02, -dir, 0.13, Color(0, 0, 0), 1.3)


func _anciens() -> void:
	for d in ANCIENS:
		var a := Ancien.new()
		var pos: Vector3
		var vers: Vector3
		if bool(d.get("aieul", false)):
			pos = SA(ESCALIER - 40.0, 3.6, 0.0)
			vers = arrivee_salle - pos
		else:
			var m: Dictionary = {}
			for mm in miroirs:
				if str(mm["id"]) == str(d["ville"]):
					m = mm
			pos = SA(float(m["deg"]), 8.6, 0.0)
			vers = m["dir"]
		_poser(a, self, pos)
		a.construire(d, vers)
		ile._collision_cylindre(pos, float(d["rayon"]) * 0.8, 1.6)
		anciens.append(a)


# =================================================================== ce qui bouge

## Tout de suite (au chargement) : la grille et la porte ouvertes ou non, la trappe, le plateau.
func appliquer(ouvert: bool, passage: bool, plateau: String) -> void:
	cible_grille = 1.0 if ouvert else 0.0
	cible_porte = cible_grille
	cible_trappe = 1.0 if passage else 0.0
	ouv_grille = cible_grille
	ouv_porte = cible_porte
	ouv_trappe = cible_trappe
	_poser_mobiles()
	if _plateau_guichet != null:
		_plateau_guichet.visible = plateau == ""
	if _plateau_roi != null:
		_plateau_roi.visible = plateau == "livre"


func ouvrir_palais() -> void:
	cible_grille = 1.0
	cible_porte = 1.0


func ouvrir_passage() -> void:
	cible_trappe = 1.0


func plateau_pris() -> void:
	if _plateau_guichet != null:
		_plateau_guichet.visible = false


func plateau_livre() -> void:
	if _plateau_roi != null:
		_plateau_roi.visible = true


## On soulève le chapeau « k » (il remonte tout seul sur sa patère).
func soulever(k: int) -> void:
	if k >= 0 and k < chapeaux.size():
		chapeaux[k][2] = 1.6


func _poser_mobiles() -> void:
	for b in _battants_grille:
		(b[0] as Node3D).rotation.y = -float(b[1]) * deg_to_rad(105.0) * _doux(ouv_grille)
	for b in _battants_porte:
		(b[0] as Node3D).rotation.y = -float(b[1]) * deg_to_rad(88.0) * _doux(ouv_porte)
	if _dalle != null:
		_dalle.global_position = trappe + Vector3(2.15 * _doux(ouv_trappe), 0.0, 0.0)
		_garde_trappe.global_position = trappe + Vector3(0, -1.2 + 1.2 * _doux(clampf(ouv_trappe * 1.4 - 0.4, 0.0, 1.0)), 0)
	if _col_grille != null:
		_col_grille.set_deferred("disabled", ouv_grille > 0.05)
	if _col_porte != null:
		_col_porte.set_deferred("disabled", ouv_porte > 0.05)
	for cs in _col_trappe:
		(cs as CollisionShape3D).set_deferred("disabled", ouv_trappe < 0.95)
	if _pierre_m != null and ouv_trappe > 0.0:
		var oeil: MeshInstance3D = null
		for h in chapeaux:
			var o: Node = (h[0] as Node3D).get_node_or_null("Oeil_grave")
			if o != null:
				oeil = o
		if oeil != null:
			(oeil.material_override as StandardMaterial3D).emission_energy_multiplier = lerpf(0.25, 2.5, ouv_trappe)


static func _doux(x: float) -> float:
	return x * x * (3.0 - 2.0 * x)


func dans_salle(p: Vector3) -> bool:
	if salle == Vector3.ZERO:
		return false
	return Vector2(p.x - salle.x, p.z - salle.z).length() < SALLE_R + 0.5 and p.y > salle.y - 2.0 and p.y < salle.y + SALLE_H


func dans_trone(p: Vector3) -> bool:
	return p0 != Vector3.ZERO and Vector2(p.x - p0.x, p.z - p0.z).length() < MUR + 0.3 and p.y > p0.y - 0.6 and p.y < p0.y + 20.0


## Les miroirs montrent leur ville, vue d'en haut (depuis Haute-Gelée) : une image chacun, l'un après l'autre.
func rafraichir_miroirs(planete: Node) -> void:
	if planete == null:
		return
	var chefs: Dictionary = {"pogo": planete.get("givres"), "mycelia": planete.get("nyctals"), "vertige": planete.get("eclats"), "grouillebourg": planete.get("trognes")}
	for m in miroirs:
		var chef: Variant = chefs.get(str(m["id"]))
		if chef == null or (chef as Node).get("ville") == null:
			continue
		viser(m, (chef as Node).ville.centre)
		if is_inside_tree():
			await get_tree().process_frame
	rendus += 1


## Le miroir « m » prend l'image de sa ville (« c » : son milieu), vue d'en haut, depuis Haute-Gelée.
func viser(m: Dictionary, c: Vector3) -> void:
	var d: Vector3 = c - ile.centre
	d.y = 0.0
	d = d.normalized()
	var cam: Camera3D = m["cam"]
	cam.global_position = c - d * 85.0 + Vector3(0, 60.0, 0)
	cam.look_at(c + Vector3(0, 5.0, 0), Vector3.UP)
	(m["vp"] as SubViewport).render_target_update_mode = SubViewport.UPDATE_ONCE
	(m["mat"] as ShaderMaterial).set_shader_parameter("vu", 1.0)


func tick(delta: float, joueur: Vector3) -> void:
	_t += delta
	var bouge: bool = false
	for v in [["ouv_grille", "cible_grille", 0.45], ["ouv_porte", "cible_porte", 0.35], ["ouv_trappe", "cible_trappe", 0.5]]:
		var o: float = get(v[0])
		var c: float = get(v[1])
		if absf(o - c) > 0.0001:
			set(v[0], move_toward(o, c, delta * float(v[2])))
			bouge = true
	if bouge:
		_poser_mobiles()
	for h in chapeaux:
		if float(h[2]) > 0.0:
			h[2] = maxf(0.0, float(h[2]) - delta)
			var u: float = 1.0 - float(h[2]) / 1.6
			(h[0] as Node3D).position.y = float(h[1]) + sin(u * PI) * 0.4
	if not dans_salle(joueur):
		return
	# le Grand Œil suit du regard (la tête du joueur), cligne, flotte ; les Anciens vivent
	var tete: Vector3 = joueur + Vector3(0, 1.6, 0)
	if _oeil != null:
		_oeil.position.y = (oeil_pos.y - global_position.y) + sin(_t * 0.8) * 0.15
		var vers: Vector3 = (tete - _oeil.global_position)
		if vers.length() > 0.5:
			var b := Basis.looking_at(vers.normalized(), Vector3.UP)
			_oeil_pivot.basis = _oeil_pivot.basis.slerp(b, clampf(delta * 2.5, 0.0, 1.0)).orthonormalized()
		_oeil_anneau.rotation.y += delta * 0.4
		_cligne -= delta
		if _cligne <= 0.0 and _cligne_t < 0.0:
			_cligne_t = 0.0
			_cligne = _rng.randf_range(3.5, 7.0)
		if _cligne_t >= 0.0:
			_cligne_t += delta
			var u2: float = clampf(_cligne_t / 0.32, 0.0, 1.0)
			_paupiere.rotation_degrees.x = lerpf(22.0, -88.0, sin(u2 * PI))
			if u2 >= 1.0:
				_cligne_t = -1.0
	for a in anciens:
		(a as Node3D).call("tick", delta, joueur)
