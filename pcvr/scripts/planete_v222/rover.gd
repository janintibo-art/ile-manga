extends Node3D
## V225 : le Bourlingueur — le 4x4 lunaire des Lumens, garé au cratère des Arrivées. On y monte, on le
## conduit sur toute la planète (40 km/h en plaine), on en descend où l'on veut : il reste là. Quatre grosses
## roues à crampons sur des bras de suspension, un châssis de nacre, un arceau, deux sièges, une parabole,
## un panneau solaire, des caisses arrimées, deux phares qui s'allument la nuit.
##
## Il roule sans moteur physique : sa place et son cap, et à chaque image la hauteur du sol sous ses quatre
## roues (il se penche et se cabre comme le terrain). Il s'arrête devant le vide, l'eau profonde, une pente
## trop raide, un mur. Cinq dessins pour la carrosserie (un par matière), un par roue.

const LONG := 4.3
const LARGE := 2.7
const ROUE_R := 0.64
const EMPATTEMENT := 2.7            # entre les essieux
const VOIE := 2.3                   # entre les roues d'un même essieu
const GARDE := 0.62                 # le plancher au-dessus du sol
const V_MAX := 20.0                 # m/s (72 km/h) ; V225 bis : « qu'on puisse aller plus vite »
const V_TURBO := 30.0               # m/s (108 km/h), turbo enfoncé (Maj, ou la gâchette droite au casque) ;
                                    # selon les sensations : 25 à 38 m/s (voir sensations_v225.gd)
const Sensations = preload("res://scripts/sensations_v225.gd")
const V_ARRIERE := 5.0
const ACCEL := 6.5
const ACCEL_TURBO := 9.5
const FREIN := 10.0
const GRAVITE := 6.5                # m/s² : la pesanteur d'Ysmara est faible (selon les sensations : 4,5 à 9)
const DECOLLE := 0.06               # m : au-dessus du sol de plus que ça, il est en l'air
const BRAQUAGE := 0.95              # rad/s à pleine vitesse de manœuvre
const SIEGE := Vector3(-0.48, GARDE + 0.52, 0.18)     # là où l'on s'assoit (le conducteur, à gauche)
const YEUX_SIEGE := 0.8             # V242 : m, les yeux du conducteur au-dessus du siège (au-dessus du volant)

var planete: Node3D
var main: Node
var cap: float = 0.0                # 0 : il regarde vers -z
var vitesse: float = 0.0
var conduit: bool = false
var gaz: float = 0.0
var volant: float = 0.0
var bloque: String = ""             # pourquoi il ne peut pas avancer ("" : il peut)
var parcouru: float = 0.0           # m roulés depuis toujours (pour les conversations, les essais)
var roues: Array = []               # [nœud qui porte la roue, la roue (elle tourne), avant ?, côté]
var phares: Array = []
var lampe: SpotLight3D
var poussiere: CPUParticles3D
var _nuit: float = 0.0
var _tour: float = 0.0
var _penche: Basis = Basis.IDENTITY
## V229 : le cap de la vue dans le casque, tenu ici. Avant, on le relisait chaque image sur la vue elle-même :
## dès qu'elle penchait (sensations fortes, extrêmes), la lecture était faussée d'un rien, l'erreur
## s'ajoutait d'image en image, et l'on tournait sur son siège. Et en montant, on gardait le sens dans
## lequel on était arrivé : on se retrouvait assis de travers.
var _cap_vue: float = 0.0
var _dit_t: float = 0.0
var _a_vr: bool = true
var _cam_avant: float = 1.0
var _mat_phare: StandardMaterial3D
# V225 bis : les sauts. Il garde sa vitesse verticale ; si le sol s'enfuit sous lui plus vite que la
# pesanteur ne le ramène (une bosse, une crête, prise vite), il décolle, vole, et retombe.
var vy: float = 0.0
var en_l_air: bool = false
var air_t: float = 0.0              # depuis combien de temps il vole
var vol_max: float = 0.0            # son plus long vol (s)
var sauts: int = 0                  # combien de sauts de plus d'un tiers de seconde
var impact: float = 0.0             # la vitesse verticale du dernier atterrissage (m/s)
var turbo: bool = false
var _ecrase: float = 0.0            # la carrosserie tassée sur ses ressorts, à l'atterrissage
var corps: Node3D
var _tete_y: float = 0.0             # la hauteur de la tête du conducteur (lissée selon les sensations)
var _secoue: float = 0.0             # la secousse de l'atterrissage, qui s'éteint
var _secoue_t: float = 0.0
var _mat_feu: StandardMaterial3D
var _cam_y0_v242: float = 0.0        # V242 : la hauteur du casque dans la pièce, prise en montant
var aiguilles_brisees: int = 0        # V255 : combien d'aiguilles de glace il a brisées (cette partie)


func _init() -> void:
	name = "Bourlingueur_ysmara"


func setup(p: Node3D, m: Node) -> void:
	planete = p
	main = m
	_construire()


# =================================================================== le dessin

static func _mat(c: Color, rough: float, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


static func _lumineux(c: Color, force: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = force
	return m


## Une boîte (centre, taille), tournée par « b ».
static func boite(st: SurfaceTool, c: Vector3, t: Vector3, b: Basis = Basis.IDENTITY) -> void:
	var h: Vector3 = t * 0.5
	var faces := [[Vector3.RIGHT, Vector3.UP, Vector3.BACK], [Vector3.LEFT, Vector3.UP, Vector3.FORWARD],
		[Vector3.UP, Vector3.BACK, Vector3.RIGHT], [Vector3.DOWN, Vector3.FORWARD, Vector3.RIGHT],
		[Vector3.BACK, Vector3.UP, Vector3.LEFT], [Vector3.FORWARD, Vector3.UP, Vector3.RIGHT]]
	for f in faces:
		var n: Vector3 = f[0]
		var u: Vector3 = f[1]
		var v: Vector3 = f[2]
		var o: Vector3 = n * h
		var du: Vector3 = u * h
		var dv: Vector3 = v * h
		var q := [o - du - dv, o + du - dv, o + du + dv, o - du + dv]
		for idx in [0, 2, 1, 0, 3, 2]:
			st.set_normal((b * n).normalized())
			st.add_vertex(c + b * (q[idx] as Vector3))


## Un tube de a à b (rayons r0, r1), fermé aux deux bouts.
static func tube(st: SurfaceTool, a: Vector3, b: Vector3, r0: float, r1: float, n: int = 8) -> void:
	var axe: Vector3 = b - a
	if axe.length() < 0.0001:
		return
	var z: Vector3 = axe.normalized()
	var x: Vector3 = z.cross(Vector3.UP if absf(z.y) < 0.95 else Vector3.RIGHT).normalized()
	var y: Vector3 = x.cross(z)
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		var d0: Vector3 = x * cos(a0) + y * sin(a0)
		var d1: Vector3 = x * cos(a1) + y * sin(a1)
		var q := [a + d0 * r0, a + d1 * r0, b + d0 * r1, b + d1 * r1]
		var nn := [d0, d1, d0, d1]
		for idx in [0, 1, 2, 1, 3, 2]:
			st.set_normal(nn[idx])
			st.add_vertex(q[idx])
		for idx2 in [[a, a + d1 * r0, a + d0 * r0, -z], [b, b + d0 * r1, b + d1 * r1, z]]:
			st.set_normal(idx2[3])
			st.add_vertex(idx2[0])
			st.set_normal(idx2[3])
			st.add_vertex(idx2[1])
			st.set_normal(idx2[3])
			st.add_vertex(idx2[2])


func _piece(nom: String, st: SurfaceTool, mat: Material, parent: Node3D = null, ombre: bool = true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nom
	mi.mesh = st.commit()
	mi.material_override = mat
	if not ombre:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(parent if parent != null else self).add_child(mi)
	return mi


func _nouveau() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _roue_mesh() -> ArrayMesh:
	# le pneu (axe : x), ses crampons, puis la jante
	var pneu := _nouveau()
	var l: float = 0.27
	tube(pneu, Vector3(-l, 0, 0), Vector3(l, 0, 0), ROUE_R - 0.05, ROUE_R - 0.05, 20)
	tube(pneu, Vector3(-l - 0.04, 0, 0), Vector3(-l, 0, 0), ROUE_R - 0.2, ROUE_R - 0.05, 20)
	tube(pneu, Vector3(l, 0, 0), Vector3(l + 0.04, 0, 0), ROUE_R - 0.05, ROUE_R - 0.2, 20)
	for i in range(16):
		var a: float = TAU * i / 16.0
		var b := Basis(Vector3.RIGHT, a)
		var dec: float = 0.09 if i % 2 == 0 else -0.09
		boite(pneu, b * Vector3(dec, ROUE_R - 0.03, 0), Vector3(0.36, 0.07, 0.11), b)
	var mesh: ArrayMesh = pneu.commit()
	var jante := _nouveau()
	tube(jante, Vector3(-l - 0.05, 0, 0), Vector3(l + 0.05, 0, 0), ROUE_R - 0.24, ROUE_R - 0.24, 14)
	tube(jante, Vector3(-l - 0.11, 0, 0), Vector3(l + 0.11, 0, 0), 0.11, 0.11, 8)
	for i2 in range(6):
		var b2 := Basis(Vector3.RIGHT, TAU * i2 / 6.0)
		for cote in [-1.0, 1.0]:
			boite(jante, b2 * Vector3(cote * (l + 0.065), (ROUE_R - 0.24) * 0.5, 0), Vector3(0.03, ROUE_R - 0.26, 0.07), b2)
	jante.commit(mesh)
	return mesh


func _construire() -> void:
	var nacre: StandardMaterial3D = _mat(Color(0.86, 0.88, 0.93), 0.32, 0.55)
	var sombre: StandardMaterial3D = _mat(Color(0.09, 0.09, 0.11), 0.85)
	var tubes: StandardMaterial3D = _mat(Color(0.42, 0.45, 0.52), 0.35, 0.85)
	var or_: StandardMaterial3D = _mat(Color(0.95, 0.68, 0.22), 0.28, 0.9)
	var cuir: StandardMaterial3D = _mat(Color(0.2, 0.42, 0.5), 0.75)
	corps = Node3D.new()
	corps.name = "Corps"
	add_child(corps)
	var hz: float = EMPATTEMENT * 0.5
	var hx: float = VOIE * 0.5

	# --- la carrosserie de nacre : le plancher, le capot, les ailes, le coffre
	var st := _nouveau()
	boite(st, Vector3(0, GARDE + 0.06, 0), Vector3(1.9, 0.12, LONG - 0.5))
	boite(st, Vector3(0, GARDE + 0.38, -LONG * 0.5 + 0.75), Vector3(1.7, 0.5, 1.0))                       # le capot
	boite(st, Vector3(0, GARDE + 0.34, -LONG * 0.5 + 0.2), Vector3(1.5, 0.36, 0.22), Basis(Vector3.RIGHT, 0.5))
	boite(st, Vector3(0, GARDE + 0.34, LONG * 0.5 - 0.75), Vector3(1.9, 0.46, 1.1))                       # le coffre
	for cx in [-1.0, 1.0]:
		boite(st, Vector3(cx * 0.93, GARDE + 0.3, 0.1), Vector3(0.12, 0.44, 1.5))                           # les flancs
		for cz in [-1.0, 1.0]:
			# les ailes : un arc de trois plaques au-dessus de chaque roue
			var cw := Vector3(cx * hx, ROUE_R, cz * hz)
			for k in range(3):
				var a: float = (k - 1) * 0.72
				var bb := Basis(Vector3.RIGHT, a)
				boite(st, cw + bb * Vector3(0, ROUE_R + 0.16, 0), Vector3(0.62, 0.05, 0.68), bb)
	_piece("Carrosserie", st, nacre, corps)

	# --- le sombre : le dessous, le tableau de bord, les butoirs, les caisses
	st = _nouveau()
	boite(st, Vector3(0, GARDE - 0.08, 0), Vector3(1.3, 0.2, LONG - 1.2))
	boite(st, Vector3(0, GARDE + 0.72, -0.62), Vector3(1.6, 0.3, 0.2), Basis(Vector3.RIGHT, -0.35))        # le tableau de bord
	boite(st, Vector3(0, GARDE + 0.12, -LONG * 0.5 - 0.02), Vector3(2.0, 0.2, 0.16))                       # les butoirs
	boite(st, Vector3(0, GARDE + 0.12, LONG * 0.5 + 0.02), Vector3(2.0, 0.2, 0.16))
	boite(st, Vector3(-0.45, GARDE + 0.78, LONG * 0.5 - 0.95), Vector3(0.7, 0.42, 0.6))                    # deux caisses arrimées
	boite(st, Vector3(0.42, GARDE + 0.72, LONG * 0.5 - 0.6), Vector3(0.6, 0.3, 0.5), Basis(Vector3.UP, 0.25))
	_piece("Dessous", st, sombre, corps)

	# --- les tubes : l'arceau, les bras de suspension, les pare-buffles, le mât
	st = _nouveau()
	var haut: float = GARDE + 1.95
	for cx2 in [-1.0, 1.0]:
		tube(st, Vector3(cx2 * 0.9, GARDE + 0.5, -0.6), Vector3(cx2 * 0.8, haut, -0.15), 0.045, 0.045)
		tube(st, Vector3(cx2 * 0.8, haut, -0.15), Vector3(cx2 * 0.8, haut, 0.95), 0.045, 0.045)
		tube(st, Vector3(cx2 * 0.8, haut, 0.95), Vector3(cx2 * 0.9, GARDE + 0.55, 1.25), 0.045, 0.045)
		for cz2 in [-1.0, 1.0]:
			# deux bras par roue, et l'amortisseur
			var moyeu := Vector3(cx2 * (hx - 0.36), ROUE_R, cz2 * hz)
			tube(st, Vector3(cx2 * 0.6, GARDE + 0.02, cz2 * hz - 0.28), moyeu, 0.04, 0.04, 6)
			tube(st, Vector3(cx2 * 0.6, GARDE + 0.02, cz2 * hz + 0.28), moyeu, 0.04, 0.04, 6)
			tube(st, Vector3(cx2 * 0.78, GARDE + 0.5, cz2 * hz), moyeu + Vector3(0, 0.06, 0), 0.055, 0.035, 8)
	tube(st, Vector3(-0.8, haut, -0.15), Vector3(0.8, haut, -0.15), 0.045, 0.045)
	tube(st, Vector3(-0.8, haut, 0.95), Vector3(0.8, haut, 0.95), 0.045, 0.045)
	tube(st, Vector3(-0.75, GARDE + 0.5, -LONG * 0.5 - 0.12), Vector3(0.75, GARDE + 0.5, -LONG * 0.5 - 0.12), 0.04, 0.04)   # le pare-buffle
	for cx3 in [-0.75, 0.0, 0.75]:
		tube(st, Vector3(cx3, GARDE + 0.1, -LONG * 0.5 - 0.1), Vector3(cx3, GARDE + 0.5, -LONG * 0.5 - 0.12), 0.035, 0.035, 6)
	tube(st, Vector3(0.7, GARDE + 0.55, LONG * 0.5 - 0.3), Vector3(0.7, GARDE + 2.5, LONG * 0.5 - 0.3), 0.035, 0.025, 6)      # le mât
	tube(st, Vector3(0.0, GARDE + 0.72, -0.5), Vector3(-0.48, GARDE + 0.98, -0.3), 0.025, 0.025, 6)                             # la colonne du volant
	_piece("Tubes", st, tubes, corps)

	# --- l'or : la parabole, la feuille d'or du coffre, les moyeux du volant
	st = _nouveau()
	var pc := Vector3(0.7, GARDE + 2.5, LONG * 0.5 - 0.3)
	var pb := Basis(Vector3.RIGHT, -0.9)
	for i in range(10):
		var a0: float = TAU * i / 10.0
		var a1: float = TAU * (i + 1) / 10.0
		var o: Vector3 = pc + pb * Vector3(0, 0.0, 0)
		var p0: Vector3 = pc + pb * Vector3(cos(a0) * 0.46, 0.17, sin(a0) * 0.46)
		var p1: Vector3 = pc + pb * Vector3(cos(a1) * 0.46, 0.17, sin(a1) * 0.46)
		var nrm: Vector3 = (p0 - o).cross(p1 - o).normalized()
		for tri in [[o, p0, p1], [o, p1, p0]]:
			for pt in tri:
				st.set_normal(nrm)
				st.add_vertex(pt)
	tube(st, pc, pc + pb * Vector3(0, 0.42, 0), 0.02, 0.012, 5)
	boite(st, Vector3(0, GARDE + 0.585, LONG * 0.5 - 0.75), Vector3(1.7, 0.03, 0.9))
	boite(st, Vector3(0, GARDE + 0.645, -LONG * 0.5 + 0.75), Vector3(0.5, 0.03, 0.8))
	# le volant : un cercle de huit petits tubes
	var vc := Vector3(-0.48, GARDE + 0.98, -0.3)
	var vb := Basis(Vector3.RIGHT, -1.05)
	for i3 in range(8):
		var b0: float = TAU * i3 / 8.0
		var b1: float = TAU * (i3 + 1) / 8.0
		tube(st, vc + vb * Vector3(cos(b0) * 0.19, 0, sin(b0) * 0.19), vc + vb * Vector3(cos(b1) * 0.19, 0, sin(b1) * 0.19), 0.02, 0.02, 5)
	_piece("Or", st, or_, corps)

	# --- les deux sièges
	st = _nouveau()
	for cx4 in [-0.48, 0.48]:
		boite(st, Vector3(cx4, GARDE + 0.36, 0.2), Vector3(0.62, 0.16, 0.62))
		boite(st, Vector3(cx4, GARDE + 0.8, 0.55), Vector3(0.6, 0.8, 0.14), Basis(Vector3.RIGHT, -0.16))
		boite(st, Vector3(cx4, GARDE + 1.3, 0.63), Vector3(0.34, 0.2, 0.12), Basis(Vector3.RIGHT, -0.16))
	_piece("Sieges", st, cuir, corps)

	# --- le panneau solaire, derrière l'arceau (bleu nuit, un reflet)
	st = _nouveau()
	boite(st, Vector3(0, haut + 0.06, 0.4), Vector3(1.75, 0.04, 1.2))
	var solaire: StandardMaterial3D = _mat(Color(0.05, 0.09, 0.28), 0.12, 0.7)
	_piece("Panneau", st, solaire, corps)

	# --- les lumières : deux phares, deux feux rouges, l'écran du tableau de bord, le fanal du mât
	_mat_phare = _lumineux(Color(1.0, 0.95, 0.8), 1.2)
	_mat_feu = _lumineux(Color(1.0, 0.15, 0.1), 1.0)
	st = _nouveau()
	for cx5 in [-0.6, 0.6]:
		tube(st, Vector3(cx5, GARDE + 0.42, -LONG * 0.5 + 0.1), Vector3(cx5, GARDE + 0.42, -LONG * 0.5 + 0.02), 0.13, 0.15, 10)
	tube(st, Vector3(0.7, GARDE + 2.5, LONG * 0.5 - 0.3), Vector3(0.7, GARDE + 2.56, LONG * 0.5 - 0.3), 0.05, 0.05, 6)
	phares.append(_piece("Phares", st, _mat_phare, corps, false))
	st = _nouveau()
	for cx6 in [-0.8, 0.8]:
		boite(st, Vector3(cx6, GARDE + 0.38, LONG * 0.5 - 0.19), Vector3(0.22, 0.12, 0.04))
	_piece("Feux", st, _mat_feu, corps, false)
	st = _nouveau()
	boite(st, Vector3(0.1, GARDE + 0.76, -0.515), Vector3(0.7, 0.18, 0.02), Basis(Vector3.RIGHT, -0.35))
	_piece("Ecran", st, _lumineux(Color(0.3, 1.0, 0.9), 1.6), corps, false)

	# --- les quatre roues
	var rm: ArrayMesh = _roue_mesh()
	var jante: StandardMaterial3D = _mat(Color(0.8, 0.82, 0.88), 0.3, 0.8)
	for cz3 in [-1.0, 1.0]:
		for cx7 in [-1.0, 1.0]:
			var porte := Node3D.new()
			porte.name = "Roue_%s_%s" % ["avant" if cz3 < 0.0 else "arriere", "gauche" if cx7 < 0.0 else "droite"]
			porte.position = Vector3(cx7 * hx, ROUE_R, cz3 * hz)
			add_child(porte)
			var r := MeshInstance3D.new()
			r.mesh = rm
			r.set_surface_override_material(0, sombre)
			r.set_surface_override_material(1, jante)
			porte.add_child(r)
			roues.append([porte, r, cz3 < 0.0, cx7])

	# --- le faisceau des phares (allumé seulement la nuit, quand on conduit) et la poussière
	lampe = SpotLight3D.new()
	lampe.name = "Faisceau"
	lampe.position = Vector3(0, GARDE + 0.6, -LONG * 0.5)
	lampe.rotation.x = -0.12
	lampe.spot_range = 46.0
	lampe.spot_angle = 34.0
	lampe.light_energy = 5.0
	lampe.light_color = Color(1.0, 0.94, 0.8)
	lampe.shadow_enabled = false
	lampe.visible = false
	corps.add_child(lampe)
	poussiere = CPUParticles3D.new()
	poussiere.name = "Poussiere"
	poussiere.position = Vector3(0, 0.25, LONG * 0.5 + 0.2)
	poussiere.amount = 26
	poussiere.lifetime = 1.3
	poussiere.emitting = false
	poussiere.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	poussiere.emission_box_extents = Vector3(1.2, 0.1, 0.2)
	poussiere.direction = Vector3(0, 1, 0.6)
	poussiere.spread = 30.0
	poussiere.initial_velocity_min = 0.8
	poussiere.initial_velocity_max = 2.2
	poussiere.gravity = Vector3(0, -0.6, 0)
	poussiere.scale_amount_min = 0.5
	poussiere.scale_amount_max = 1.3
	var qm := QuadMesh.new()
	qm.size = Vector2(0.7, 0.7)
	var pmat := StandardMaterial3D.new()
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pmat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	pmat.vertex_color_use_as_albedo = true
	pmat.albedo_color = Color(0.8, 0.72, 0.78, 0.22)
	qm.material = pmat
	poussiere.mesh = qm
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0.9))
	g.set_color(1, Color(1, 1, 1, 0.0))
	poussiere.color_ramp = g
	poussiere.visibility_range_end = 140.0
	add_child(poussiere)


# =================================================================== le terrain sous les roues

func _sol(x: float, z: float) -> float:
	return float(planete.hauteur(x, z))


func avant() -> Vector3:
	return Vector3(-sin(cap), 0.0, -cos(cap))


func droite() -> Vector3:
	return Vector3(cos(cap), 0.0, -sin(cap))


## Pose le 4x4 en (x, z), tourné vers « c » : à plat sur ses quatre roues, penché comme le sol.
func poser(x: float, z: float, c: float, doux: float = 1.0, y_vol: float = INF) -> float:
	cap = c
	if doux >= 1.0 and y_vol == INF:
		# posé d'un coup (au garage, au chargement) : il est au sol, immobile
		en_l_air = false
		vy = 0.0
		air_t = 0.0
	var f: Vector3 = avant()
	var d: Vector3 = droite()
	var hz: float = EMPATTEMENT * 0.5
	var hx: float = VOIE * 0.5
	var h: Array = []
	for r in roues:
		var loc: Vector3 = (r[0] as Node3D).position
		var w: Vector3 = Vector3(x, 0, z) + d * loc.x - f * loc.z
		h.append(_sol(w.x, w.z))
	# (roues dans l'ordre : avant gauche, avant droite, arrière gauche, arrière droite)
	var h_av: float = (float(h[0]) + float(h[1])) * 0.5
	var h_ar: float = (float(h[2]) + float(h[3])) * 0.5
	var h_g: float = (float(h[0]) + float(h[2])) * 0.5
	var h_d: float = (float(h[1]) + float(h[3])) * 0.5
	var sol_y: float = (h_av + h_ar) * 0.5
	var y: float = sol_y
	var tangage: float = clampf(atan2(h_av - h_ar, hz * 2.0), -0.6, 0.6)
	var roulis: float = clampf(atan2(h_g - h_d, hx * 2.0), -0.5, 0.5)
	if y_vol != INF:
		# en l'air : le nez suit la trajectoire, sans à-coups ; il ne se penche plus sur le côté
		y = y_vol
		tangage = clampf(atan2(vy, maxf(absf(vitesse), 4.0)) * 0.7, -0.45, 0.45)
		roulis = 0.0
	var vise: Basis = Basis(Vector3.UP, cap) * Basis(Vector3.RIGHT, tangage) * Basis(Vector3.BACK, -roulis)
	_penche = vise if doux >= 1.0 else _penche.slerp(vise, clampf(doux, 0.0, 1.0)).orthonormalized()
	global_transform = Transform3D(_penche, Vector3(x, y, z))
	# chaque roue suit son bout de terrain (la suspension)
	for i in range(roues.size()):
		var porte: Node3D = roues[i][0]
		if y_vol != INF:
			porte.position.y = move_toward(porte.position.y, ROUE_R - 0.22, 0.04)       # en l'air, les roues pendent
			continue
		var attendu: float = (global_transform * Vector3(porte.position.x, 0.0, porte.position.z)).y
		porte.position.y = ROUE_R + clampf(float(h[i]) - attendu, -0.22, 0.22)
	return sol_y


## Peut-il aller en (x, z) ? "" si oui, sinon la raison.
func obstacle(x: float, z: float) -> String:
	var sol: Node3D = planete.sol
	var f: Vector3 = avant() * signf(vitesse if absf(vitesse) > 0.05 else gaz)
	var nez: Vector3 = Vector3(x, 0, z) + f * (LONG * 0.5 + 0.6)
	if sol.dans_le_vide(nez.x, nez.z) or sol.dans_le_vide(x, z):
		return "vide"
	var h0: float = _sol(x, z)
	var h1: float = _sol(nez.x, nez.z)
	if h1 < float(planete.CENTRE.y) - 0.75:
		return "eau"
	if h1 - h0 > 2.1:
		return "pente"
	# un mur, un igloo, un champignon géant : un rayon à hauteur de capot
	if is_inside_tree():
		var de: Vector3 = Vector3(x, h0 + GARDE + 0.5, z)
		var q := PhysicsRayQueryParameters3D.create(de, de + f * (LONG * 0.5 + 0.9))
		var ex: Array = []
		for nom in ["pc_body", "vr_body"]:
			var b: Variant = main.get(nom)
			if b is CollisionObject3D:
				ex.append((b as CollisionObject3D).get_rid())
		q.exclude = ex
		var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
		if not hit.is_empty() and (hit["normal"] as Vector3).y < 0.55:
			return "mur"
	return ""


# =================================================================== conduire

func siege() -> Transform3D:
	return Transform3D(Basis(Vector3.UP, cap), global_transform * SIEGE)


## Où poser le pied en descendant (à gauche du 4x4, ou à droite si la gauche donne sur le vide).
func descente() -> Vector3:
	for cote in [-1.0, 1.0]:
		var p: Vector3 = global_position + droite() * cote * (LARGE * 0.5 + 1.1)
		if not planete.sol.dans_le_vide(p.x, p.z) and _sol(p.x, p.z) > float(planete.CENTRE.y) - 0.6:
			return Vector3(p.x, _sol(p.x, p.z) + 0.1, p.z)
	return global_position + Vector3.UP * 1.2


func monter() -> void:
	if conduit:
		return
	conduit = true
	vitesse = 0.0
	_a_vr = true
	var h: Node = main.get("hero_v28")
	if h != null and not bool(main.xr_active):
		_cam_avant = float(h.cam_distance)
		h.cam_distance = 1.6
	main.sfx("atterrissage", global_position, -8.0)
	if bool(main.xr_active):
		# assis face à la route : le regard dans l'axe du 4x4, où que l'on regardait en montant
		_cap_vue = cap - float(main.xr_camera.rotation.y)
		_cam_y0_v242 = _hauteur_casque_v242()
		planete.dire("Le Bourlingueur. Stick gauche : avancer, reculer, tourner ; gâchette droite : turbo. Bouton A : descendre. Pour les grands sauts : les dunes du désert de cristal, au sud.", 7.0)
	else:
		planete.dire("Le Bourlingueur. Z, S : avancer, reculer ; Q, D : tourner ; Maj : turbo. E : descendre. Pour les grands sauts : les dunes du désert de cristal, au sud.", 7.0)


func quitter() -> void:
	if not conduit:
		return
	conduit = false
	vitesse = 0.0
	gaz = 0.0
	volant = 0.0
	poussiere.emitting = false
	lampe.visible = false
	_redresser()
	var p: Vector3 = descente()
	main.place_player_v35(p, avant())
	var h: Node = main.get("hero_v28")
	if h != null and not bool(main.xr_active):
		if h.has_method("leave_ride"):
			h.leave_ride()
		h.cam_distance = _cam_avant
	main.sfx("atterrissage", p, -8.0)


## Lâché sans cérémonie (un réveil, une téléportation, le départ du vaisseau) : il reste où il est.
func lacher() -> void:
	if not conduit:
		return
	conduit = false
	vitesse = 0.0
	poussiere.emitting = false
	lampe.visible = false
	_redresser()
	var h: Node = main.get("hero_v28")
	if h != null and not bool(main.xr_active):
		if h.has_method("leave_ride"):
			h.leave_ride()
		h.cam_distance = _cam_avant


func _commandes() -> void:
	gaz = 0.0
	volant = 0.0
	if bool(main.xr_active):
		var st: Vector2 = main.left_hand.get_vector2("primary")
		if st.length() > 0.2:
			gaz = st.y
			volant = st.x
		turbo = main.right_hand.get_float("trigger") > 0.6
		var a_now: bool = main.right_hand.is_button_pressed("ax_button")
		if a_now and not _a_vr:
			_a_vr = a_now
			quitter()
			return
		_a_vr = a_now
	else:
		var libre: bool = main.inventory_v28 == null or not main.inventory_v28.opened
		if libre:
			if Input.is_key_pressed(KEY_Z) or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
				gaz += 1.0
			if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
				gaz -= 1.0
			if Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
				volant -= 1.0
			if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
				volant += 1.0
			turbo = Input.is_key_pressed(KEY_SHIFT)
			if main.has_method("pad_move_v74"):
				var pad: Vector2 = main.pad_move_v74()
				gaz = clampf(gaz - pad.y, -1.0, 1.0)
				volant = clampf(volant + pad.x, -1.0, 1.0)


## Chaque image au volant (main l'appelle à la place de la marche, par la planète).
func ride_tick(delta: float) -> void:
	_commandes()
	if not conduit:
		return
	avancer(delta)
	_placer_conducteur()


## Le 4x4 avance d'un pas de temps selon « gaz » et « volant » (aussi pour les essais, sans conducteur).
func avancer(delta: float) -> void:
	var pente: float = -_penche.z.y           # > 0 : le nez monte
	if en_l_air:
		# en l'air : ni moteur ni volant ni frein (l'air est mince : il garde sa vitesse)
		vitesse *= 1.0 - 0.02 * delta
	else:
		var vmax: float = Sensations.p("turbo") if turbo and gaz > 0.0 else V_MAX
		var vise: float = gaz * (vmax if gaz > 0.0 else V_ARRIERE)
		vise *= clampf(1.0 - maxf(pente * signf(gaz), 0.0) * 1.5, 0.3, 1.0)
		var acc: float = ACCEL_TURBO if turbo and gaz > 0.0 else ACCEL
		var taux: float = acc if absf(vise) > absf(vitesse) and vise * vitesse >= 0.0 else FREIN
		vitesse = move_toward(vitesse, vise, taux * delta)
	# le cap : on ne tourne qu'en roulant, au sol, plus doucement à grande vitesse
	var manoeuvre: float = 0.0 if en_l_air else clampf(absf(vitesse) / 3.0, 0.0, 1.0) * lerpf(1.0, 0.45, clampf(absf(vitesse) / V_TURBO, 0.0, 1.0))
	var tourne: float = -volant * BRAQUAGE * manoeuvre * signf(vitesse) * delta
	cap = wrapf(cap + tourne, -PI, PI)
	var pas: Vector3 = avant() * vitesse * delta
	var nx: float = global_position.x + pas.x
	var nz: float = global_position.z + pas.z
	bloque = ""
	if absf(vitesse) > 0.05 or absf(gaz) > 0.05:
		bloque = obstacle(nx, nz)
		# (en vol, seuls le vide et les murs l'arrêtent : il passe au-dessus du reste)
		if en_l_air and bloque in ["eau", "pente"]:
			bloque = ""
		# V255 : une aiguille de glace : lancé assez vite, il la brise ; trop lent, elle l'arrête
		if bloque == "":
			bloque = _aiguilles_v255(nx, nz)
	if bloque != "":
		if bloque == "glace" and absf(vitesse) > 2.0:
			_cogne_v255(absf(vitesse))
		vitesse = 0.0
		nx = global_position.x
		nz = global_position.z
		_dit_t -= delta
		if conduit and _dit_t <= 0.0 and absf(gaz) > 0.3:
			_dit_t = 5.0
			match bloque:
				"vide":
					planete.dire("Le Bourlingueur s'arrête net : devant, c'est le vide.", 3.5)
				"eau":
					planete.dire("Trop profond : le Bourlingueur ne nage pas.", 3.5)
				"pente":
					planete.dire("Trop raide pour le Bourlingueur : contourne.", 3.5)
				"glace":
					planete.dire("L'aiguille de glace tient bon : recule, prends de l'élan et fonce dessus !", 3.5)
				_:
					planete.dire("Quelque chose barre la route.", 3.0)
	else:
		_dit_t = 0.0
		parcouru += absf(vitesse) * delta
	_vertical(nx, nz, delta)
	# les roues tournent, celles de devant braquent
	_tour += vitesse * delta / ROUE_R
	for r in roues:
		(r[1] as Node3D).rotation.x = -_tour
		if bool(r[2]):
			(r[0] as Node3D).rotation.y = -volant * 0.42
	_ecrase = move_toward(_ecrase, 0.0, delta * 1.2)
	corps.position.y = -_ecrase
	poussiere.emitting = absf(vitesse) > 2.5 and not en_l_air
	lampe.visible = conduit and _nuit > 0.5
	if tourne != 0.0 and conduit and bool(main.xr_active):
		_cap_vue += tourne



# =================================================================== V255 : les aiguilles de glace

## La vitesse qu'il faut pour briser une aiguille de glace de cette taille (m/s) : 24 km/h pour une petite,
## 41 km/h pour la plus grande. Toutes cèdent sans le turbo.
static func seuil_aiguille(ech: float) -> float:
	return 5.0 + 3.5 * ech


## Le nez (ou l'arrière, en marche arrière) et le milieu du 4x4 en (nx, nz) touchent-ils une aiguille de
## glace ? Assez vite : elle vole en éclats et il passe (un peu ralenti) ; trop lent : « glace » (arrêté). Il
## peut toujours s'en éloigner (un 4x4 laissé contre une aiguille ne reste pas coincé).
func _aiguilles_v255(nx: float, nz: float) -> String:
	var dec: Variant = planete.get("decor")
	if dec == null or not (dec as Object).has_method("aiguille_touchee"):
		return ""
	var sens: float = signf(vitesse) if absf(vitesse) > 0.05 else signf(gaz)
	var f: Vector3 = avant() * sens
	var y: float = global_position.y
	for c in [Vector3(nx, y, nz) + f * 1.5, Vector3(nx, y, nz)]:
		var a: Dictionary = dec.aiguille_touchee(c, 1.45)
		if a.is_empty():
			continue
		var ap: Vector3 = a["p"]
		var d_avant: float = Vector2(ap.x - global_position.x, ap.z - global_position.z).length()
		var d_apres: float = Vector2(ap.x - nx, ap.z - nz).length()
		if d_apres >= d_avant:
			continue
		if absf(vitesse) >= seuil_aiguille(float(a["ech"])):
			_briser_v255(dec, a, f)
			continue
		return "glace"
	return ""


func _briser_v255(dec: Object, a: Dictionary, f: Vector3) -> void:
	var e: float = float(a["ech"])
	var v0: float = absf(vitesse)
	dec.briser_aiguille(a, f, v0, main, self)
	# le choc : il perd de l'élan (plus l'aiguille est grosse, plus il en perd), la carrosserie encaisse
	vitesse *= 1.0 - clampf(0.1 + 0.08 * e, 0.1, 0.3)
	aiguilles_brisees += 1
	_ecrase = maxf(_ecrase, 0.1 + 0.04 * e)
	_secoue = clampf(0.3 + 0.25 * e, 0.3, 0.8) * Sensations.p("secousse")
	_secoue_t = 0.0
	if main != null and main.has_method("sfx"):
		main.sfx("aiguille_brise", a["p"] + Vector3.UP * (1.0 + 0.4 * e), clampf(-5.0 + 3.0 * e, -4.0, 0.0))
	_vibrer_v255(clampf(0.5 + 0.25 * e, 0.4, 1.0), 0.2)
	if conduit and int(dec.get("brisees_v255")) == 1:
		planete.dire("Craaac ! L'aiguille de glace vole en éclats.", 3.0)


## Trop lent : il cogne l'aiguille, qui craque mais tient.
func _cogne_v255(v: float) -> void:
	_secoue = clampf(v / 12.0, 0.1, 0.4) * Sensations.p("secousse")
	_secoue_t = 0.0
	if main != null and main.has_method("sfx"):
		main.sfx("glace_craque", global_position + avant() * signf(vitesse) * 2.2 + Vector3.UP, clampf(-10.0 + v, -10.0, -3.0))
	_vibrer_v255(clampf(v / 10.0, 0.15, 0.5), 0.12)


func _vibrer_v255(amp: float, duree: float) -> void:
	if not conduit or main == null or not bool(main.get("xr_active")):
		return
	var force: float = amp * Sensations.p("vibre")
	for main_h in [main.get("right_hand"), main.get("left_hand")]:
		if main_h != null and (main_h as Object).has_method("trigger_haptic_pulse"):
			main_h.trigger_haptic_pulse("haptic", 0.0, force, duree, 0.0)


## La hauteur : au sol il suit le terrain ; s'il file plus haut que le sol ne le porte (une bosse prise
## vite), il vole, et la pesanteur d'Ysmara le ramène.
func _vertical(nx: float, nz: float, delta: float) -> void:
	var y0: float = global_position.y
	var sol_y: float = _sol_sous(nx, nz)
	if en_l_air:
		vy -= Sensations.p("gravite") * delta
		var y1: float = y0 + vy * delta
		air_t += delta
		if y1 <= sol_y:
			_atterrir(-vy)
			poser(nx, nz, cap, delta * 10.0)
		else:
			poser(nx, nz, cap, delta * 3.0, y1)
		return
	# au sol : la vitesse verticale que le terrain lui donne (lissée : la carte est faite de facettes de 4 m)
	var g: float = Sensations.p("gravite")
	var lance: float = y0 + vy * delta - 0.5 * g * delta * delta
	if absf(vitesse) > 6.0 and lance > sol_y + DECOLLE and delta > 0.0:
		en_l_air = true
		air_t = 0.0
		vy -= g * delta
		poser(nx, nz, cap, delta * 3.0, lance)
		return
	var y_sol: float = poser(nx, nz, cap, delta * 7.0)
	if delta > 0.0:
		vy = lerpf(vy, clampf((y_sol - y0) / delta, -14.0, 14.0), 0.5)


func _sol_sous(x: float, z: float) -> float:
	var f: Vector3 = avant()
	var hz: float = EMPATTEMENT * 0.5
	return (_sol(x - f.x * -hz, z - f.z * -hz) + _sol(x - f.x * hz, z - f.z * hz)) * 0.5


func _atterrir(v: float) -> void:
	en_l_air = false
	impact = v
	if air_t > 0.33:
		sauts += 1
	vol_max = maxf(vol_max, air_t)
	air_t = 0.0
	vy = 0.0
	# les ressorts s'écrasent, il perd un peu de vitesse ; plus il tombe vite, plus ça cogne
	_ecrase = clampf(v / 9.0, 0.0, 1.0) * 0.28
	vitesse *= 1.0 - clampf((v - 3.0) / 30.0, 0.0, 0.25)
	_secoue = clampf(v / 9.0, 0.0, 1.2) * Sensations.p("secousse")
	_secoue_t = 0.0
	if v > 2.5 and main != null:
		main.sfx("atterrissage", global_position, clampf(-14.0 + v * 1.2, -14.0, 2.0))
		if conduit and bool(main.xr_active):
			var amp: float = clampf(v / 10.0, 0.15, 1.0) * Sensations.p("vibre")
			for main_h in [main.right_hand, main.left_hand]:
				if main_h != null and (main_h as Node).has_method("trigger_haptic_pulse"):
					main_h.trigger_haptic_pulse("haptic", 0.0, amp, 0.12 + amp * 0.15, 0.0)


func _placer_conducteur() -> void:
	var s: Transform3D = siege()
	var dt: float = get_process_delta_time() if is_inside_tree() else 1.0 / 60.0
	# la tête suit les bosses (plus ou moins : les sensations douces lissent)
	var suivi: float = Sensations.p("suivi")
	if _tete_y == 0.0 or absf(s.origin.y - _tete_y) > 6.0:
		_tete_y = s.origin.y
	_tete_y = lerpf(_tete_y, s.origin.y, clampf(suivi * 60.0 * dt, 0.0, 1.0) if suivi < 1.0 else 1.0)
	var tete: Vector3 = Vector3(s.origin.x, _tete_y, s.origin.z)
	# la secousse de l'atterrissage (fortes, extrêmes)
	if _secoue > 0.001:
		_secoue_t += dt
		var k: float = _secoue * exp(-_secoue_t * 5.0)
		tete += Vector3(sin(_secoue_t * 47.0) * 0.4, sin(_secoue_t * 31.0 + 1.0), sin(_secoue_t * 53.0 + 2.0) * 0.3) * k
		if _secoue_t > 1.2:
			_secoue = 0.0
	if bool(main.xr_active):
		# la vue penche avec le véhicule selon les sensations (0 : l'horizon reste droit)
		var yaw: float = _cap_vue
		var penche: Basis = Basis.IDENTITY
		var inc: float = Sensations.p("inclinaison")
		if inc > 0.0:
			var loc: Basis = Basis(Vector3.UP, -cap) * _penche
			penche = Basis.IDENTITY.slerp(loc.orthonormalized(), clampf(inc, 0.0, 1.0))
		var b: Basis = Basis(Vector3.UP, yaw) * penche
		var cam_local: Vector3 = main.xr_camera.position
		main.xr_origin.global_transform = Transform3D(b, Vector3.ZERO)
		var off: Vector3 = b * Vector3(cam_local.x, 0.0, cam_local.z)
		# V242 : les yeux à YEUX_SIEGE au-dessus du siège, quelle que soit la taille du joueur, debout ou assis
		# dans sa pièce (la hauteur du casque est prise en montant ; la tête garde ses vrais mouvements). Avant,
		# l'origine était posée 0,55 m sous le siège : assis dans sa pièce, on se retrouvait sous le volant.
		if _cam_y0_v242 < 0.3:
			_cam_y0_v242 = _hauteur_casque_v242()
		main.xr_origin.global_position = tete - off + b * Vector3(0, YEUX_SIEGE - _cam_y0_v242, 0)
		main.vr_body.global_position = s.origin + Vector3.UP * 0.4
		main.vr_body.velocity = Vector3.ZERO
	else:
		main.pc_root.rotation.y = cap
		main.pc_root.position = tete
		main.pc_body.global_position = s.origin + Vector3.UP * 0.4
		main.pc_body.velocity = Vector3.ZERO
		var h: Node = main.get("hero_v28")
		if h != null:
			h.ride(Transform3D(_penche, s.origin + Vector3.UP * 0.1))


## V242 : la hauteur du casque dans la pièce (au-dessus du sol réel) ; s'il ne la donne pas encore : 1,2 m.
func _hauteur_casque_v242() -> float:
	var y: float = float(main.xr_camera.position.y) if main != null and main.get("xr_camera") != null else 0.0
	return clampf(y, 0.6, 2.1) if y > 0.3 else 1.2


## La vue redevient droite (on descend, on est envoyé ailleurs).
func _redresser() -> void:
	_cam_y0_v242 = 0.0
	_tete_y = 0.0
	_secoue = 0.0
	if main != null and bool(main.get("xr_active")) and main.get("xr_origin") != null:
		main.xr_origin.rotation = Vector3(0.0, _cap_vue, 0.0)


## Au repos (personne au volant) : il finit de s'arrêter. La nuit : les phares et les feux brillent plus.
func tick(delta: float, nuit: float) -> void:
	_nuit = nuit
	_mat_phare.emission_energy_multiplier = lerpf(1.0, 4.5, nuit) if conduit else lerpf(0.25, 1.2, nuit)
	_mat_feu.emission_energy_multiplier = lerpf(0.8, 2.6, nuit)
	if not conduit and (absf(vitesse) > 0.01 or en_l_air):
		gaz = 0.0
		volant = 0.0
		avancer(delta)


func serialize() -> Dictionary:
	return {"x": global_position.x, "z": global_position.z, "cap": cap, "parcouru": parcouru}


func load_data(d: Dictionary) -> void:
	parcouru = float(d.get("parcouru", 0.0))
	if d.has("x") and d.has("z") and planete != null and bool(planete.construite):
		poser(float(d["x"]), float(d["z"]), float(d.get("cap", 0.0)))
