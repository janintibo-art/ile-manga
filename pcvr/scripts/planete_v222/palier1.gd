extends "res://scripts/enigmes_v69.gd"
## V238 : le Premier Palier du Grand Gouffre, sous Vertige (Ysmara) — le premier donjon des Sondeurs.
## On y descend dans la nacelle du Grand Treuil (Basalte tourne la manivelle : trois cents tours), une fois
## que Maître Silex l'a ouvert (après l'épreuve du nid). Six salles, du nord au sud :
##  1. la Corniche : une vire de basalte accrochée à la paroi, au-dessus du vide ; la nacelle posée sur son
##     ponton, la corde qui remonte dans le noir ; en face, très loin, l'autre paroi du Gouffre et ses veines
##     de cristal. Le vieux campement des Sondeurs (la pierre plate de Géode). La corde d'appel : on remonte.
##  2. la Galerie des Lampes : des araignées de cristal ; trois lampes de cristal éteintes ; la porte au soleil
##     gravé boit leur lumière (« certaines portes veulent de la lumière »).
##  3. la Salle des Échos : la Porte des Échos, une bouche de pierre qui répète tout. Elle s'ouvre quand on ne
##     dit rien (« une m'a demandé de me taire » : Fulgurite). Un golem, deux araignées.
##  4. le Pont : une arche de pierre au-dessus d'une crevasse, une rambarde de cordes ; des chauves-souris.
##  5. la Salle de la Sentinelle : la Sentinelle du Premier Palier (un grand golem de basalte et de cristal).
##  6. la Plaque : la plaque du palier, où chaque Sondeur grave son nom (70 points de Sondeur, un titre, un
##     cœur de plus) ; un coffre ; la seconde corde d'appel.
## Repère : O, loin sous Vertige (y < -40 : « sous terre » pour donjon_v35 : la pénombre, les monstres
## éveillés). Les rambardes ont des collisions : on ne tombe pas dans le vide (en casque, une chute donne
## le vertige). Le gestionnaire : guilde_sondeurs.gd (setup(main, guilde), enter(), leave(), contains(p)).

const Mats69 = preload("res://scripts/soleils_mats_v69.gd")
const POINTS := 70
const PIECES := 60
const TITRE := "Sondeur du Premier Palier"
const LAMPES := [Vector3(-2.15, 0.0, 42.0), Vector3(2.15, 0.0, 52.0), Vector3(-2.15, 0.0, 62.0)]
const NACELLE := Vector3(7.6, 0.0, 8.0)
const APPEL_1 := Vector3(5.0, 0.0, 11.4)
const APPEL_2 := Vector3(3.2, 0.0, 168.6)
const PLAQUE := Vector3(0.0, 0.0, 171.4)
const SENTINELLE := Vector3(0.0, 0.0, 147.0)

var guilde: Node                                 # guilde_sondeurs.gd
var _lampes: Array = []                          # [cristal (MeshInstance3D), lumière]
var _yeux: Array = []                            # les yeux de la Bouche des Échos
var _reponses: int = 0
var _mat_on: StandardMaterial3D
var _mat_off: StandardMaterial3D
var _rng := RandomNumberGenerator.new()
var _tas: Node3D                                 # la Sentinelle endormie : un tas de basalte et de cristal


func _init() -> void:
	key = "palier1"
	titre = "le Premier Palier du Gouffre"
	O = Vector3(904.0, -420.0, 8232.0)
	bbox = AABB(Vector3(-16.0, -60.0, -45.0), Vector3(80.0, 110.0, 220.0))
	room_spawns = {
		"galerie": [["araignee", 0.0, 0.0, 45.0], ["araignee", 1.0, 0.0, 50.0], ["araignee", -1.0, 0.0, 57.0], ["araignee", 0.6, 0.0, 64.0]],
		"echos": [["golem", 0.0, 0.0, 84.0], ["araignee", -6.0, 0.0, 78.0], ["araignee", 6.0, 0.0, 80.0]],
		"pont": [["chauve_souris", 0.0, 0.0, 104.0], ["chauve_souris", 0.0, 0.0, 113.0], ["chauve_souris", 0.0, 0.0, 121.0]],
	}


func setup(main_node: Node, manager: Node) -> void:
	super.setup(main_node, manager)
	guilde = manager


func _defaults() -> Dictionary:
	return {"lampes": [false, false, false], "plaque": false}


func ensure_built() -> void:
	if built:
		return
	built = true
	var t0: int = Time.get_ticks_msec()
	kit = Kit.new()
	kit.setup69(self, main, pc)
	kit.body.name = "Collisions_donjon_" + key
	_materiaux()
	_build()
	_register()
	_apply_state()
	_hide_all(false)
	print("ILE_MANGA_V238: %s construit en %d ms" % [titre, Time.get_ticks_msec() - t0])


## On arrive dans la nacelle, sur son ponton ; on repart au pied du Grand Treuil, à Vertige.
func entry() -> Array:
	return [W(NACELLE + Vector3(-2.4, 0.1, 0.0)), Vector3(-1, 0, 0)]


func exit_point() -> Array:
	var ch: Node = guilde.chef if guilde != null else null
	if ch != null and ch.ville != null and bool(ch.ville.construite):
		var sp: Dictionary = ch.spot("treuil")
		if not sp.is_empty():
			var f: Vector3 = -(sp["face"] as Vector3)
			return [(sp["pos"] as Vector3) + Vector3(0, 0.15, 0), f]
	var pl: Node = main.get("planete_v222")
	return pl.point_de_retour() if pl != null else [Vector3.ZERO, Vector3.FORWARD]


func trouvailles() -> Dictionary:
	return {"palier1_visite": 1 if bool(state["visite"]) else 0, "palier1_sentinelle": 1 if bool(state["boss"]) else 0,
		"palier1": 1 if bool(state["plaque"]) else 0}


func fini() -> bool:
	return bool(state["plaque"])


# =================================================================== les matières

func _materiaux() -> void:
	var paroi: StandardMaterial3D = Mats69._surface("roche", Color(0.5, 0.51, 0.6), 0.92, 1.2)
	paroi.uv1_triplanar = true
	paroi.uv1_scale = Vector3.ONE * 0.22
	kit.mats["paroi238"] = paroi
	var sol: StandardMaterial3D = Mats69._surface("pierre_sombre", Color(1.12, 1.12, 1.24), 0.86, 1.2)
	kit.mats["sol238"] = sol
	var orgue: StandardMaterial3D = Mats69._surface("roche", Color(0.32, 0.32, 0.38), 0.72, 1.5)
	orgue.uv1_triplanar = true
	orgue.uv1_scale = Vector3.ONE * 0.4
	kit.mats["orgue238"] = orgue
	var loin: StandardMaterial3D = Mats69._surface("roche", Color(0.26, 0.26, 0.33), 0.95, 1.0)
	loin.uv1_triplanar = true
	loin.uv1_scale = Vector3.ONE * 0.05
	kit.mats["lointain238"] = loin
	kit.mats["laiton238"] = _mat(Color(0.85, 0.65, 0.3), 0.38, 0.75)
	kit.mats["corde238"] = _mat(Color(0.66, 0.55, 0.36), 0.95)
	kit.mats["bois238"] = _mat(Color(0.4, 0.27, 0.17), 0.86)
	kit.mats["boissombre238"] = _mat(Color(0.24, 0.16, 0.11), 0.9)
	kit.mats["toile238"] = _mat(Color(0.62, 0.55, 0.4), 0.92)
	kit.mats["noir238"] = _mat(Color(0.02, 0.02, 0.025), 1.0)
	kit.mats["braise238"] = _lueur(Color(1.0, 0.45, 0.15), 1.4)
	# (une lueur modérée : les facettes doivent prendre la lumière, sinon un cristal n'est qu'une silhouette)
	for c in [["bleu", Color(0.3, 0.85, 1.0), 0.22], ["violet", Color(0.72, 0.42, 1.0), 0.25], ["ambre", Color(1.0, 0.72, 0.3), 0.2],
			["rose", Color(1.0, 0.45, 0.72), 0.2], ["blanc", Color(0.82, 0.92, 1.0), 0.18]]:
		kit.mats["cristal_%s238" % str(c[0])] = _lueur(c[1], float(c[2]))
	# les veines de l'autre paroi, très loin : à peine
	kit.mats["veine238"] = _lueur(Color(0.45, 0.75, 1.0), 2.2)
	_mat_off = _mat(Color(0.2, 0.22, 0.27), 0.12)
	_mat_off.metallic_specular = 0.9
	_mat_off.rim_enabled = true
	_mat_off.rim = 0.3
	_mat_on = _lueur(Color(0.4, 0.9, 1.0), 2.4)


func _mat(c: Color, rough: float, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


func _lueur(c: Color, e: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c * 0.8
	m.roughness = 0.12
	m.metallic = 0.25
	m.metallic_specular = 0.9
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = e
	m.rim_enabled = true
	m.rim = 0.4
	return m


# =================================================================== les outils

func _xf() -> Transform3D:
	return Transform3D(Basis(), O)


func _bloc(a: Vector3, b: Vector3, k: String, tile: float = 3.0, dur: bool = true) -> void:
	var c: Vector3 = (a + b) * 0.5
	var s: Vector3 = (b - a).abs()
	if dur:
		kit.solid(X(c), s, k, tile)
	else:
		kit.box(X(c), s, k, tile)


## Un cylindre de a à b (locaux) : une corde, une tige, un piton.
func _tige(a: Vector3, b: Vector3, r: float, k: String, seg: int = 5, bouts: bool = false) -> void:
	var d: Vector3 = b - a
	var h: float = d.length()
	if h < 0.01:
		return
	var y: Vector3 = d / h
	var x: Vector3 = y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	var z: Vector3 = x.cross(y).normalized()
	kit.cyl(Transform3D(Basis(x, y, z), W(a)), r, r, h, k, seg, bouts, 1.0)


## Des orgues de basalte (prismes à six pans) le long d'une paroi, de z0 à z1 (ou de x0 à x1).
func _orgues(a: Vector3, b: Vector3, hmin: float, hmax: float, r: float, seed_v: int, k: String = "orgue238") -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var n: int = maxi(int(a.distance_to(b) / (r * 1.75)), 1)
	for i in range(n + 1):
		var p: Vector3 = a.lerp(b, float(i) / n) + Vector3(rng.randf_range(-0.12, 0.12), 0, rng.randf_range(-0.12, 0.12))
		var h: float = rng.randf_range(hmin, hmax)
		kit.cyl(Transform3D(Basis(Vector3.UP, rng.randf() * 1.0), W(p)), r * rng.randf_range(0.85, 1.1), r * rng.randf_range(0.8, 1.0), h, k, 6, true, 1.2)


## Une touffe de cristaux qui pousse d'un point (local) selon « axe » (le haut de la touffe).
func _cristaux(l: Vector3, axe: Vector3, taille: float, k: String, n: int, seed_v: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var up: Vector3 = axe.normalized()
	var side: Vector3 = up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
	# le pied de la touffe : un bout de roche
	kit.cyl(Transform3D(Basis(side, up, side.cross(up).normalized()).orthonormalized(), W(l) - up * taille * 0.05), taille * 0.22, taille * 0.12, taille * 0.12, "orgue238", 6, true, 1.0)
	for i in range(n + 2):
		var d: Vector3 = up.rotated(side, rng.randf_range(-0.4, 0.4)).rotated(up, rng.randf() * TAU).normalized()
		var h: float = taille * rng.randf_range(0.4, 1.0) * (1.0 if i > 0 else 1.15)
		var r: float = h * rng.randf_range(0.17, 0.25)
		var x: Vector3 = d.cross(Vector3.FORWARD if absf(d.z) < 0.9 else Vector3.RIGHT).normalized()
		var z: Vector3 = x.cross(d).normalized()
		var p: Vector3 = W(l + side.rotated(up, rng.randf() * TAU) * rng.randf_range(0.0, taille * 0.16))
		var b := Basis(x, d, z)
		kit.cyl(Transform3D(b, p), r, r * 0.9, h * 0.75, k, 6, false, 1.0)
		kit.cyl(Transform3D(b, p + d * h * 0.75), r * 0.9, 0.0, h * 0.3, k, 6, false, 1.0)


## Une lampe de Sondeur : un piton de laiton planté dans la roche, un cristal au bout, sa lumière.
func _lampe(n: String, l: Vector3, col: Color, k: String, energie: float = 0.9, portee: float = 9.0) -> void:
	_tige(l, l + Vector3(0, 1.9, 0), 0.04, "laiton238", 6)
	_tige(l + Vector3(0, 1.9, 0), l + Vector3(0, 1.9, 0) + Vector3(0.0, 0.02, 0.3), 0.03, "laiton238", 5)
	_cristaux(l + Vector3(0, 1.85, 0.32), Vector3.UP, 0.34, k, 3, int(l.x * 13.0 + l.z * 7.0))
	kit.glow_light(rooms[n]["root"], W(l + Vector3(0, 2.15, 0.3)), col, energie, portee)


## Une rambarde de cordes (des pitons tous les 2,5 m, deux cordes), solide (on ne tombe pas).
func _rambarde(a: Vector3, b: Vector3) -> void:
	var n: int = maxi(int(a.distance_to(b) / 2.5), 1)
	var prev: Vector3 = a
	for i in range(n + 1):
		var p: Vector3 = a.lerp(b, float(i) / n)
		_tige(p + Vector3(0, -0.1, 0), p + Vector3(0, 1.2, 0), 0.045, "laiton238", 5)
		if i > 0:
			for hh in [0.62, 1.12]:
				var mid: Vector3 = (prev + p) * 0.5 + Vector3(0, hh - 0.08, 0)
				_tige(prev + Vector3(0, hh, 0), mid, 0.028, "corde238", 4)
				_tige(mid, p + Vector3(0, hh, 0), 0.028, "corde238", 4)
		prev = p
	var d: Vector3 = b - a
	var yaw: float = atan2(d.x, d.z)
	kit.col_box(Transform3D(Basis(Vector3.UP, yaw), W((a + b) * 0.5 + Vector3(0, 0.8, 0))), Vector3(0.2, 1.6, d.length() + 0.2))


## Un panneau gravé (Label3D) sur la paroi : l = le centre, yaw : il regarde +Z tourné.
func _gravure(n: String, l: Vector3, yaw: float, w: float, text: String, font: int = 34, col: Color = Color(0.82, 0.9, 1.0)) -> void:
	var lb := Label3D.new()
	lb.text = text
	lb.font_size = font
	lb.pixel_size = 0.004
	lb.outline_size = 6
	lb.outline_modulate = Color(0.02, 0.02, 0.04)
	lb.modulate = col
	lb.width = w / 0.004
	lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	(rooms[n]["root"] as Node3D).add_child(lb)
	lb.global_transform = Transform3D(Basis(Vector3.UP, yaw), W(l))


# =================================================================== construction

func _build() -> void:
	add_room("corniche", Vector3(-7, 0, -2), Vector3(10, 14, 34), entry()[0] - O, Vector3(-1, 0, 0), ["galerie"])
	add_room("galerie", Vector3(-3, 0, 34), Vector3(3, 5, 70), Vector3(0, 0, 36.0), Vector3(0, 0, 1), ["corniche", "echos"])
	add_room("echos", Vector3(-11, 0, 70), Vector3(11, 10, 96), Vector3(0, 0, 72.0), Vector3(0, 0, 1), ["galerie", "pont"])
	add_room("pont", Vector3(-3, 0, 96), Vector3(3, 9, 128), Vector3(0, 0, 98.0), Vector3(0, 0, 1), ["echos", "sentinelle"])
	add_room("sentinelle", Vector3(-13, 0, 128), Vector3(13, 12, 160), Vector3(0, 0, 130.5), Vector3(0, 0, 1), ["pont", "plaque"])
	add_room("plaque", Vector3(-5, 0, 160), Vector3(5, 6, 172.5), Vector3(0, 0, 162.0), Vector3(0, 0, 1), ["sentinelle"])
	_build_corniche()
	_build_galerie()
	_build_echos()
	_build_pont()
	_build_sentinelle()
	_build_plaque()
	kit.commit()


func _build_corniche() -> void:
	_in_room("corniche")
	# la vire : le sol, et toute la falaise qui descend dessous (on ne la voit que du ponton)
	_bloc(Vector3(-7, -0.6, -2), Vector3(5.5, 0, 34), "sol238", 3.0)
	_bloc(Vector3(-9, -60, -4), Vector3(5.5, -0.6, 37), "paroi238", 6.0, false)
	# la paroi, derrière : des orgues de basalte, des cristaux ; le bout nord ; le bout sud (la galerie)
	_bloc(Vector3(-9, 0, -4), Vector3(-7, 32, 37), "paroi238", 4.0)
	_bloc(Vector3(-9, 0, -4), Vector3(5.5, 32, -2), "paroi238", 4.0)
	_bloc(Vector3(-9, 0, 34), Vector3(-1.9, 32, 37), "paroi238", 4.0)
	_bloc(Vector3(1.9, 0, 34), Vector3(5.5, 32, 37), "paroi238", 4.0)
	_bloc(Vector3(-1.9, 4.2, 34), Vector3(1.9, 32, 37), "paroi238", 4.0)
	_orgues(Vector3(-6.75, 0, -1.4), Vector3(-6.75, 0, 33.4), 7.0, 22.0, 0.55, 2381)
	_orgues(Vector3(-6.5, 0, -1.75), Vector3(4.8, 0, -1.75), 6.0, 16.0, 0.5, 2382)
	_orgues(Vector3(-6.5, 0, 33.75), Vector3(-2.6, 0, 33.75), 6.0, 14.0, 0.5, 2383)
	_orgues(Vector3(2.6, 0, 33.75), Vector3(5.0, 0, 33.75), 6.0, 14.0, 0.5, 2384)
	# l'entrée de la galerie : un encadrement taillé, une plaque de laiton
	kit.door_frame(X(Vector3(0, 0, 33.6)), 3.4, 4.0, 0.9, "orgue238", "paroi238")
	_gravure("corniche", Vector3(0, 5.3, 33.1), PI, 3.6, "GALERIE DES LAMPES\nPremier Palier — trois cents tours", 30, Color(1.0, 0.85, 0.55))
	_cristaux(Vector3(-6.4, 6.0, 12.0), Vector3(1, 0.4, 0), 1.6, "cristal_violet238", 6, 11)
	_cristaux(Vector3(-6.4, 3.0, 21.0), Vector3(1, 0.2, 0.2), 1.1, "cristal_bleu238", 5, 12)
	_cristaux(Vector3(-6.0, 0.0, 30.0), Vector3(0.6, 1, 0), 0.9, "cristal_ambre238", 4, 13)
	_cristaux(Vector3(-6.3, 9.0, 3.0), Vector3(1, -0.2, 0.3), 1.3, "cristal_bleu238", 5, 14)
	# le gouffre : l'autre paroi, très loin, ses veines de cristal ; la voûte ; le bout sud
	_bloc(Vector3(55, -90, -45), Vector3(62, 50, 40), "lointain238", 20.0, false)
	_bloc(Vector3(-9, 46, -45), Vector3(62, 52, 40), "lointain238", 20.0, false)
	_bloc(Vector3(5.5, -90, 37), Vector3(62, 50, 41), "lointain238", 20.0, false)
	_bloc(Vector3(-9, -90, -49), Vector3(62, 50, -45), "lointain238", 20.0, false)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2385
	for i in range(46):
		var vz: float = rng.randf_range(-40.0, 36.0)
		var vy: float = rng.randf_range(-60.0, 40.0)
		_cristaux(Vector3(55.0, vy, vz), Vector3(-1, rng.randf_range(-0.4, 0.4), rng.randf_range(-0.4, 0.4)), rng.randf_range(1.5, 4.0), "veine238", 3, 2390 + i)
	for i in range(10):
		var cz: float = rng.randf_range(-40.0, 36.0)
		_cristaux(Vector3(rng.randf_range(8.0, 50.0), 46.0, cz), Vector3(0, -1, 0), rng.randf_range(2.0, 4.5), "veine238", 3, 2450 + i)
	# le ponton de la nacelle, ses poutres, sa rambarde
	_bloc(Vector3(5.5, -0.18, 5.6), Vector3(9.8, 0.0, 10.4), "planches", 1.2)
	for z in [5.9, 8.0, 10.1]:
		_tige(Vector3(5.5, -0.25, z), Vector3(9.7, -0.25, z), 0.12, "boissombre238", 6)
		_tige(Vector3(9.5, -0.3, z), Vector3(6.0, -3.2, z), 0.1, "boissombre238", 6)
	_rambarde(Vector3(5.7, 0, -1.6), Vector3(5.7, 0, 5.6))
	_rambarde(Vector3(5.7, 0, 10.4), Vector3(5.7, 0, 33.6))
	_rambarde(Vector3(5.7, 0, 5.6), Vector3(9.8, 0, 5.6))
	_rambarde(Vector3(5.7, 0, 10.4), Vector3(9.8, 0, 10.4))
	_rambarde(Vector3(9.8, 0, 5.6), Vector3(9.8, 0, 10.4))
	# la nacelle, posée, et sa corde qui monte dans le noir
	_bloc(NACELLE + Vector3(-1.1, 0.0, -1.1), NACELLE + Vector3(1.1, 0.14, 1.1), "planches", 1.0, false)
	for s in [-1.0, 1.0]:
		_bloc(NACELLE + Vector3(s * 1.05 - 0.05, 0.14, -1.1), NACELLE + Vector3(s * 1.05 + 0.05, 1.3, 1.1), "planches", 1.0)
		_bloc(NACELLE + Vector3(-1.1, 0.14, s * 1.05 - 0.05), NACELLE + Vector3(1.1, 1.3, s * 1.05 + 0.05), "planches", 1.0)
		for s2 in [-1.0, 1.0]:
			_tige(NACELLE + Vector3(s * 1.0, 1.3, s2 * 1.0), NACELLE + Vector3(0, 2.4, 0), 0.025, "corde238", 4)
	_tige(NACELLE + Vector3(-1.12, 1.26, 0), NACELLE + Vector3(1.12, 1.26, 0), 0.06, "laiton238", 8)
	_tige(NACELLE + Vector3(0, 2.4, 0), NACELLE + Vector3(0, 46.0, 0), 0.05, "corde238", 5)
	kit.glow_light(rooms["corniche"]["root"], W(NACELLE + Vector3(0, 2.0, 0)), Color(1.0, 0.82, 0.5), 0.9, 8.0)
	# la corde d'appel : une cloche de laiton au bout d'une corde (on tire, Basalte remonte)
	_appel("corniche", APPEL_1)
	# le campement des Sondeurs : la pierre plate de Géode, un foyer, des caisses, une toile tendue
	var pierre := Vector3(-3.6, 0, 16.0)
	kit.cyl(X(pierre), 0.9, 0.85, 0.42, "paroi238", 7, true, 1.0)
	kit.col_cyl(W(pierre), 0.9, 0.42)
	_gravure("corniche", pierre + Vector3(0, 0.6, 0.95), 0.0, 2.2, "Géode s'est assis ici.\nDeux fois.", 26, Color(1.0, 0.86, 0.6))
	var foyer := Vector3(-1.4, 0, 19.5)
	for i in range(8):
		var a: float = TAU * i / 8.0
		kit.cyl(X(foyer + Vector3(cos(a) * 0.62, 0, sin(a) * 0.62)), 0.17, 0.12, 0.2, "orgue238", 6, true, 1.0)
	_bloc(foyer + Vector3(-0.32, 0, -0.32), foyer + Vector3(0.32, 0.06, 0.32), "braise238", 1.0, false)
	kit.glow_light(rooms["corniche"]["root"], W(foyer + Vector3(0, 0.6, 0)), Color(1.0, 0.55, 0.25), 0.9, 6.0)
	kit.crate(W(Vector3(-5.6, 0, 22.4)), 0.3, 0.7, true)
	kit.crate(W(Vector3(-5.7, 0, 23.4)), -0.2, 0.55, true)
	kit.barrel(W(Vector3(-5.5, 0, 24.6)), true)
	for i in range(3):
		_tige(Vector3(-6.6, 0.15 + i * 0.12, 25.6 + i * 0.05), Vector3(-5.6, 0.15 + i * 0.12, 26.4 - i * 0.05), 0.11, "corde238", 8)
	# deux sacs de couchage roulés, près du foyer
	for z in [20.6, 21.5]:
		_tige(Vector3(-3.6, 0.2, z), Vector3(-2.4, 0.2, z), 0.2, "toile238", 10, true)
	# les lampes de Sondeurs
	_lampe("corniche", Vector3(-6.0, 0, 3.0), Color(0.45, 0.85, 1.0), "cristal_bleu238", 1.0, 10.0)
	_lampe("corniche", Vector3(-6.0, 0, 29.0), Color(0.45, 0.85, 1.0), "cristal_bleu238", 1.0, 10.0)
	_gravure("corniche", Vector3(-5.95, 2.6, 8.0), PI * 0.5, 2.6, "PREMIER PALIER\nLa corde d'appel remonte à Vertige.\n— La Guilde", 28, Color(1.0, 0.85, 0.55))


## Une corde d'appel : une corde qui pend d'un piton, une cloche de laiton.
func _appel(n: String, l: Vector3) -> void:
	_tige(l + Vector3(0, 0, -0.4), l + Vector3(0, 3.4, -0.4), 0.06, "laiton238", 6)
	_tige(l + Vector3(0, 3.4, -0.4), l + Vector3(0, 3.4, 0.25), 0.05, "laiton238", 5)
	_tige(l + Vector3(0, 3.35, 0.25), l + Vector3(0, 0.9, 0.25), 0.03, "corde238", 5)
	kit.cyl(X(l + Vector3(0, 2.7, 0.25)), 0.22, 0.1, 0.36, "laiton238", 10, true, 1.0)
	kit.glow_light(rooms[n]["root"], W(l + Vector3(0, 2.6, 0.6)), Color(1.0, 0.8, 0.45), 0.6, 5.0)


func _build_galerie() -> void:
	_in_room("galerie")
	kit.room(_xf(), -3, 3, 34, 70, 0, 5, "paroi238", "sol238", [["n", 0, 3.4, 4.0], ["s", 0, 3.4, 4.2]], "paroi238", 0.8)
	_orgues(Vector3(-2.65, 0, 35.0), Vector3(-2.65, 0, 69.0), 2.4, 5.0, 0.32, 2391)
	_orgues(Vector3(2.65, 0, 35.0), Vector3(2.65, 0, 69.0), 2.4, 5.0, 0.32, 2392)
	_cristaux(Vector3(-2.4, 4.6, 39.0), Vector3(0.5, -1, 0), 0.8, "cristal_violet238", 4, 21)
	_cristaux(Vector3(2.4, 4.6, 47.5), Vector3(-0.5, -1, 0), 0.7, "cristal_violet238", 4, 22)
	_cristaux(Vector3(-2.4, 4.6, 57.0), Vector3(0.5, -1, 0), 0.8, "cristal_rose238", 4, 23)
	_cristaux(Vector3(2.3, 0, 66.5), Vector3(-0.3, 1, 0), 0.7, "cristal_violet238", 3, 24)
	kit.glow_light(rooms["galerie"]["root"], W(Vector3(0, 3.8, 43.0)), Color(0.7, 0.45, 1.0), 0.55, 9.0)
	kit.glow_light(rooms["galerie"]["root"], W(Vector3(0, 3.8, 58.0)), Color(0.95, 0.5, 0.8), 0.5, 9.0)
	# les trois lampes éteintes : un pied de laiton, un gros cristal (il s'allume), sa lumière
	_lampes.clear()
	for i in range(3):
		var l: Vector3 = LAMPES[i]
		kit.cyl(X(l), 0.28, 0.2, 0.25, "laiton238", 8, true, 1.0)
		_tige(l + Vector3(0, 0.25, 0), l + Vector3(0, 1.1, 0), 0.06, "laiton238", 6)
		kit.col_cyl(W(l), 0.3, 1.2)
		var c := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.0
		cm.bottom_radius = 0.22
		cm.height = 0.7
		cm.radial_segments = 6
		c.mesh = cm
		c.material_override = _mat_off
		(rooms["galerie"]["root"] as Node3D).add_child(c)
		c.global_position = W(l + Vector3(0, 1.48, 0))
		var c2 := MeshInstance3D.new()
		var cm2 := CylinderMesh.new()
		cm2.top_radius = 0.22
		cm2.bottom_radius = 0.0
		cm2.height = 0.3
		cm2.radial_segments = 6
		c2.mesh = cm2
		c.add_child(c2)
		c2.position = Vector3(0, -0.5, 0)
		var lt := OmniLight3D.new()
		lt.light_color = Color(0.45, 0.9, 1.0)
		lt.light_energy = 1.3
		lt.omni_range = 9.0
		lt.omni_attenuation = 1.2
		lt.shadow_enabled = false
		lt.visible = false
		c.add_child(lt)
		lt.position = Vector3(0, 0.2, 0)
		_lampes.append([c, lt])
	# la porte au soleil gravé, au bout
	gate("lumiere", "galerie", Vector3(0, 0, 69.75), 3.5, 4.3, 0.5, 0.0, "orgue238")
	var g: Node3D = gates["lumiere"]
	var soleil := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 0.55
	sm.bottom_radius = 0.55
	sm.height = 0.06
	sm.radial_segments = 12
	soleil.mesh = sm
	soleil.material_override = kit.mat("laiton238")
	g.add_child(soleil)
	soleil.position = Vector3(0, 2.6, -0.28)
	soleil.rotation.x = PI * 0.5
	for i in range(12):
		var rayon := MeshInstance3D.new()
		var rb := BoxMesh.new()
		rb.size = Vector3(0.08, 0.5, 0.05)
		rayon.mesh = rb
		rayon.material_override = kit.mat("laiton238")
		g.add_child(rayon)
		var a: float = TAU * i / 12.0
		rayon.position = Vector3(cos(a) * 0.9, 2.6 + sin(a) * 0.9, -0.28)
		rayon.rotation.z = a - PI * 0.5
	_gravure("galerie", Vector3(0, 4.6, 69.92), PI, 3.0, "Ce qui ne voit pas ne passe pas.", 26)


func _build_echos() -> void:
	_in_room("echos")
	kit.room(_xf(), -11, 11, 70, 96, 0, 10, "paroi238", "sol238", [["n", 0, 3.4, 4.2], ["s", 0, 3.4, 4.4]], "paroi238", 0.8)
	# des orgues en couronne, les coins abattus
	for s in [-1.0, 1.0]:
		_orgues(Vector3(s * 10.6, 0, 71.0), Vector3(s * 10.6, 0, 95.0), 6.0, 10.0, 0.5, 2400 + int(s))
		_orgues(Vector3(s * 10.4, 0, 70.6), Vector3(s * 6.0, 0, 70.6), 5.0, 10.0, 0.48, 2410 + int(s))
		_orgues(Vector3(s * 10.4, 0, 95.4), Vector3(s * 3.0, 0, 95.4), 6.0, 10.0, 0.48, 2420 + int(s))
	for c in [Vector3(-6.0, 0, 78.0), Vector3(6.0, 0, 78.0), Vector3(-6.0, 0, 89.0), Vector3(6.0, 0, 89.0)]:
		kit.cyl(X(c), 0.75, 0.68, 10.0, "orgue238", 6, false, 1.5)
		kit.col_cyl(W(c), 0.75, 10.0)
	_cristaux(Vector3(-9.8, 7.0, 82.0), Vector3(1, -0.3, 0), 1.4, "cristal_violet238", 6, 31)
	_cristaux(Vector3(9.8, 6.0, 86.0), Vector3(-1, -0.2, 0), 1.2, "cristal_bleu238", 5, 32)
	_cristaux(Vector3(-9.6, 0.0, 92.5), Vector3(0.5, 1, -0.3), 1.0, "cristal_violet238", 4, 33)
	kit.glow_light(rooms["echos"]["root"], W(Vector3(-7.5, 6.5, 82.0)), Color(0.72, 0.45, 1.0), 0.8, 13.0)
	kit.glow_light(rooms["echos"]["root"], W(Vector3(7.5, 5.5, 86.0)), Color(0.4, 0.8, 1.0), 0.7, 12.0)
	_lampe("echos", Vector3(-3.0, 0, 71.4), Color(0.45, 0.85, 1.0), "cristal_bleu238", 0.7, 9.0)
	# la Porte des Échos et, au-dessus, la Bouche : un visage taillé dans le basalte
	gate("echos", "echos", Vector3(0, 0, 95.75), 3.5, 4.5, 0.5, 0.0, "orgue238")
	_bloc(Vector3(-2.2, 4.6, 95.2), Vector3(2.2, 8.4, 95.6), "orgue238", 1.5)
	_bloc(Vector3(-1.9, 7.3, 94.85), Vector3(1.9, 7.75, 95.2), "orgue238", 1.0)
	_bloc(Vector3(-0.32, 6.0, 94.95), Vector3(0.32, 7.3, 95.2), "orgue238", 1.0)
	_bloc(Vector3(-1.1, 5.15, 95.1), Vector3(1.1, 5.45, 95.2), "noir238", 1.0, false)
	_yeux.clear()
	for s in [-1.0, 1.0]:
		var oe := MeshInstance3D.new()
		var om := SphereMesh.new()
		om.radius = 0.2
		om.height = 0.26
		oe.mesh = om
		oe.material_override = kit.mat("cristal_violet238")
		(rooms["echos"]["root"] as Node3D).add_child(oe)
		oe.global_position = W(Vector3(s * 0.95, 6.85, 95.12))
		_yeux.append(oe)
	kit.glow_light(rooms["echos"]["root"], W(Vector3(0, 6.6, 94.0)), Color(0.72, 0.45, 1.0), 0.6, 6.0)
	_gravure("echos", Vector3(-9.95, 2.6, 84.0), PI * 0.5, 3.4, "Ici, tout ce qu'on dit revient.\nTrois fois.", 30)
	_gravure("echos", Vector3(9.95, 2.2, 79.0), -PI * 0.5, 3.0, "Grenat est passé par ici.\n(Grenat)", 24, Color(1.0, 0.6, 0.5))


func _build_pont() -> void:
	_in_room("pont")
	# la crevasse : ses deux parois, sa voûte, ses deux bouts
	for s in [-1.0, 1.0]:
		_bloc(Vector3(s * 14.0 - (2.0 if s < 0 else 0.0), -50, 96), Vector3(s * 14.0 + (2.0 if s > 0 else 0.0), 22, 128), "paroi238", 6.0, false)
		_bloc(Vector3(minf(s * 11.8, s * 14.0), -50, 95.2), Vector3(maxf(s * 11.8, s * 14.0), 22, 96.8), "paroi238", 6.0, false)
		_bloc(Vector3(minf(s * 13.8, s * 14.0), -50, 127.2), Vector3(maxf(s * 13.8, s * 14.0), 22, 128.8), "paroi238", 6.0, false)
		_orgues(Vector3(s * 13.6, -30, 97.0), Vector3(s * 13.6, -30, 127.0), 28.0, 46.0, 0.7, 2430 + int(s))
	_bloc(Vector3(-11.8, 10.8, 95.2), Vector3(11.8, 22, 96.8), "paroi238", 6.0, false)
	_bloc(Vector3(-13.8, 12.8, 127.2), Vector3(13.8, 22, 128.8), "paroi238", 6.0, false)
	_bloc(Vector3(-16, 22, 95.2), Vector3(16, 26, 128.8), "paroi238", 8.0, false)
	# les bords qui manquent entre la salle des Échos et la crevasse (sous le sol de la salle)
	_bloc(Vector3(-11.8, -50, 95.2), Vector3(11.8, -0.6, 96.8), "paroi238", 6.0, false)
	_bloc(Vector3(-13.8, -50, 127.2), Vector3(13.8, -0.6, 128.8), "paroi238", 6.0, false)
	# l'arche : un pont de pierre, plus épais aux deux bouts
	_bloc(Vector3(-1.4, -0.7, 96), Vector3(1.4, 0, 128), "sol238", 2.5)
	_bloc(Vector3(-1.5, -7.0, 96), Vector3(1.5, -0.7, 101), "paroi238", 3.0, false)
	_bloc(Vector3(-1.5, -7.0, 123), Vector3(1.5, -0.7, 128), "paroi238", 3.0, false)
	_bloc(Vector3(-1.45, -2.6, 101), Vector3(1.45, -0.7, 123), "paroi238", 3.0, false)
	_rambarde(Vector3(-1.3, 0, 96.4), Vector3(-1.3, 0, 127.6))
	_rambarde(Vector3(1.3, 0, 96.4), Vector3(1.3, 0, 127.6))
	# des cristaux sur les parois, au loin dans la crevasse
	var rng := RandomNumberGenerator.new()
	rng.seed = 2440
	for i in range(18):
		var s2: float = -1.0 if i % 2 == 0 else 1.0
		_cristaux(Vector3(s2 * 12.8, rng.randf_range(-30.0, 14.0), rng.randf_range(98.0, 126.0)), Vector3(-s2, rng.randf_range(-0.3, 0.3), 0), rng.randf_range(0.8, 2.2),
			["cristal_bleu238", "cristal_violet238", "veine238"][i % 3], 4, 2460 + i)
	kit.glow_light(rooms["pont"]["root"], W(Vector3(-9.0, 2.0, 106.0)), Color(0.45, 0.8, 1.0), 0.9, 16.0)
	kit.glow_light(rooms["pont"]["root"], W(Vector3(9.0, -2.0, 118.0)), Color(0.72, 0.45, 1.0), 0.9, 16.0)
	_lampe("pont", Vector3(-1.0, 0, 111.0), Color(0.45, 0.85, 1.0), "cristal_bleu238", 0.6, 8.0)


func _build_sentinelle() -> void:
	_in_room("sentinelle")
	kit.room(_xf(), -13, 13, 128, 160, 0, 12, "paroi238", "sol238", [["n", 0, 3.4, 4.6], ["s", 0, 3.4, 4.4]], "paroi238", 0.8)
	for s in [-1.0, 1.0]:
		_orgues(Vector3(s * 12.55, 0, 129.0), Vector3(s * 12.55, 0, 159.0), 7.0, 12.0, 0.6, 2470 + int(s))
		_orgues(Vector3(s * 12.4, 0, 128.6), Vector3(s * 3.0, 0, 128.6), 6.0, 12.0, 0.55, 2480 + int(s))
		_orgues(Vector3(s * 12.4, 0, 159.4), Vector3(s * 3.0, 0, 159.4), 7.0, 12.0, 0.55, 2490 + int(s))
	for c in [Vector3(-7.0, 0, 136.0), Vector3(7.0, 0, 136.0), Vector3(-7.0, 0, 152.0), Vector3(7.0, 0, 152.0)]:
		kit.cyl(X(c), 1.0, 0.9, 12.0, "orgue238", 6, false, 1.5)
		kit.col_cyl(W(c), 1.0, 12.0)
		_cristaux(c + Vector3(0, 3.5, 0), Vector3(1 if c.x < 0 else -1, 0.6, 0), 1.0, "cristal_bleu238", 4, int(c.z) + 9)
	# au milieu, le socle de la Sentinelle : un cercle de basalte, des éclats arrachés
	kit.cyl(X(SENTINELLE + Vector3(0, -0.02, 0)), 3.4, 3.4, 0.06, "orgue238", 12, true, 1.0)
	_cristaux(SENTINELLE + Vector3(-3.0, 0, -1.6), Vector3(0.2, 1, 0), 0.6, "cristal_blanc238", 3, 51)
	_cristaux(SENTINELLE + Vector3(2.8, 0, 2.0), Vector3(-0.2, 1, 0.3), 0.5, "cristal_blanc238", 3, 52)
	_tas = Node3D.new()
	_tas.name = "Tas_sentinelle"
	(rooms["sentinelle"]["root"] as Node3D).add_child(_tas)
	_tas.global_position = W(SENTINELLE)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2502
	for i in range(11):
		var bloc := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.radial_segments = 6
		cm.top_radius = rng.randf_range(0.35, 0.6)
		cm.bottom_radius = cm.top_radius * 1.05
		cm.height = rng.randf_range(0.5, 1.4)
		bloc.mesh = cm
		bloc.material_override = kit.mat("orgue238")
		_tas.add_child(bloc)
		var a: float = rng.randf() * TAU
		var r: float = rng.randf_range(0.0, 1.1)
		bloc.position = Vector3(cos(a) * r, cm.height * 0.4 + (0.6 if i < 3 else 0.0), sin(a) * r)
		bloc.rotation = Vector3(rng.randf_range(-0.9, 0.9), rng.randf() * TAU, rng.randf_range(-0.9, 0.9))
	for i in range(5):
		var cr := MeshInstance3D.new()
		var cc := CylinderMesh.new()
		cc.radial_segments = 6
		cc.top_radius = 0.0
		cc.bottom_radius = rng.randf_range(0.1, 0.16)
		cc.height = rng.randf_range(0.5, 0.9)
		cr.mesh = cc
		cr.material_override = kit.mat("cristal_bleu238")
		_tas.add_child(cr)
		cr.position = Vector3(rng.randf_range(-0.6, 0.6), 1.2 + rng.randf_range(0.0, 0.4), rng.randf_range(-0.6, 0.6))
		cr.rotation = Vector3(rng.randf_range(-0.7, 0.7), 0, rng.randf_range(-0.7, 0.7))
	kit.glow_light(rooms["sentinelle"]["root"], W(Vector3(0, 8.0, 140.0)), Color(0.55, 0.75, 1.0), 0.8, 16.0)
	kit.glow_light(rooms["sentinelle"]["root"], W(Vector3(0, 8.0, 154.0)), Color(0.7, 0.5, 1.0), 0.8, 16.0)
	_lampe("sentinelle", Vector3(-2.6, 0, 129.6), Color(0.45, 0.85, 1.0), "cristal_bleu238", 0.6, 8.0)
	gate("fond", "sentinelle", Vector3(0, 0, 159.75), 3.5, 4.5, 0.5, 0.0, "orgue238")


func _build_plaque() -> void:
	_in_room("plaque")
	kit.room(_xf(), -5, 5, 160, 172.5, 0, 6, "paroi238", "sol238", [["n", 0, 3.4, 4.4]], "", 0.8)
	# la voûte percée : le puits de remontée (la corde d'appel y monte)
	_bloc(Vector3(-5.8, 6.0, 159.2), Vector3(5.8, 6.8, 166.0), "paroi238", 3.0)
	_bloc(Vector3(-5.8, 6.0, 166.0), Vector3(1.6, 6.8, 173.3), "paroi238", 3.0)
	_bloc(Vector3(4.8, 6.0, 166.0), Vector3(5.8, 6.8, 173.3), "paroi238", 3.0)
	_bloc(Vector3(1.6, 6.0, 171.0), Vector3(4.8, 6.8, 173.3), "paroi238", 3.0)
	for s in [-1.0, 1.0]:
		_bloc(Vector3(1.6 if s < 0 else 4.8, 6.8, 166.0), Vector3(1.8 if s < 0 else 5.0, 30.0, 171.0), "paroi238", 4.0, false)
	_bloc(Vector3(1.6, 6.8, 165.8), Vector3(5.0, 30.0, 166.0), "paroi238", 4.0, false)
	_bloc(Vector3(1.6, 6.8, 171.0), Vector3(5.0, 30.0, 171.2), "paroi238", 4.0, false)
	_appel("plaque", APPEL_2)
	_tige(APPEL_2 + Vector3(0, 3.4, -0.4), APPEL_2 + Vector3(0, 24.0, -0.4), 0.05, "corde238", 5)
	kit.glow_light(rooms["plaque"]["root"], W(APPEL_2 + Vector3(0, 9.0, 0)), Color(0.8, 0.9, 1.0), 0.7, 12.0)
	# la plaque du palier : une grande dalle de basalte, des noms gravés, un cadre de laiton
	_bloc(PLAQUE + Vector3(-2.2, 0.0, -0.3), PLAQUE + Vector3(2.2, 0.5, 0.6), "orgue238", 1.0)
	_bloc(PLAQUE + Vector3(-1.9, 0.5, 0.05), PLAQUE + Vector3(1.9, 3.6, 0.4), "orgue238", 1.0)
	_tige(PLAQUE + Vector3(-1.95, 0.5, 0.0), PLAQUE + Vector3(-1.95, 3.65, 0.0), 0.05, "laiton238", 6)
	_tige(PLAQUE + Vector3(1.95, 0.5, 0.0), PLAQUE + Vector3(1.95, 3.65, 0.0), 0.05, "laiton238", 6)
	_tige(PLAQUE + Vector3(-1.95, 3.65, 0.0), PLAQUE + Vector3(1.95, 3.65, 0.0), 0.05, "laiton238", 6)
	_gravure("plaque", PLAQUE + Vector3(0, 2.15, 0.0), PI, 3.5, "PREMIER PALIER\n\nSilex — Opale — Onyx — Druse — Jais\nTuf — Fulgurite (la porte, enfin)\nGrenat (deux fois)\nGéode : « j'ai trouvé la pierre plate »", 28, Color(1.0, 0.86, 0.6))
	kit.glow_light(rooms["plaque"]["root"], W(PLAQUE + Vector3(0, 3.6, -1.6)), Color(1.0, 0.8, 0.5), 0.8, 7.0)
	_cristaux(Vector3(-4.6, 0, 169.0), Vector3(0.4, 1, 0), 0.9, "cristal_ambre238", 4, 61)
	chest("plaque", "plaque", Vector3(-3.4, 0, 165.0), PI * 0.5, [["eclat_cristal", 3], ["potion_seve", 2], ["piece", 30]],
		"Le coffre des Sondeurs : de quoi remonter en forme.")


# =================================================================== les invites

func _register() -> void:
	var me = self
	ia("appel_1", APPEL_1 + Vector3(0, 0, 0.6), 1.8, "E : tirer la corde d'appel (remonter à Vertige)", "Gâchette : tirer la corde d'appel (remonter à Vertige)",
		func(): me.remonter())
	ia("appel_2", APPEL_2 + Vector3(0, 0, 0.6), 1.8, "E : tirer la corde d'appel (remonter à Vertige)", "Gâchette : tirer la corde d'appel (remonter à Vertige)",
		func(): me.remonter())
	for i in range(3):
		var k: int = i
		ia("lampe_%d" % i, LAMPES[i] + Vector3(0, 0, 0), 1.7, "E : réveiller la lampe de cristal", "Gâchette : réveiller la lampe de cristal",
			func(): me.allumer(k), func(): return not bool((me.state["lampes"] as Array)[k]))
	ia("bouche", Vector3(0, 0, 93.8), 2.6, "E : parler à la Porte des Échos", "Gâchette : parler à la Porte des Échos",
		func(): me._bouche(), func(): return not me.gate_open("echos"))
	ia("plaque", PLAQUE + Vector3(0, 0, -1.4), 2.0, "E : graver ton nom sur la plaque du palier", "Gâchette : graver ton nom sur la plaque du palier",
		func(): me.graver(), func(): return not bool(me.state["plaque"]))
	ia("pierre", Vector3(-3.6, 0, 17.3), 1.6, "E : lire la pierre plate", "Gâchette : lire la pierre plate",
		func(): me._say("Une pierre plate, polie par beaucoup de fonds de pantalon. Gravé dessus : « Géode s'est assis ici. Deux fois. »", 5.0))


func _apply_state() -> void:
	super._apply_state()
	var l: Array = state["lampes"]
	for i in range(mini(_lampes.size(), 3)):
		_peindre_lampe(i, bool(l[i]))
	for oe in _yeux:
		(oe as MeshInstance3D).material_override = kit.mat("noir238") if gate_open("echos") else kit.mat("cristal_violet238")
	if _tas != null:
		_tas.visible = not bool(state["boss"]) and not fight


func _peindre_lampe(i: int, on: bool) -> void:
	var e: Array = _lampes[i]
	(e[0] as MeshInstance3D).material_override = _mat_on if on else _mat_off
	((e[0] as MeshInstance3D).get_child(0) as MeshInstance3D).material_override = _mat_on if on else _mat_off
	(e[1] as OmniLight3D).visible = on


## Une lampe de la galerie : on pose la main sur le cristal, il se réveille.
func allumer(i: int) -> void:
	var l: Array = state["lampes"]
	if bool(l[i]):
		return
	l[i] = true
	_peindre_lampe(i, true)
	_sfx("sistre", W(LAMPES[i] + Vector3(0, 1.4, 0)))
	var n: int = 0
	for b in l:
		if bool(b):
			n += 1
	if n < 3:
		_say("Le cristal frémit sous ta main, puis s'allume, bleu et calme. (%d sur 3)" % n, 4.0)
		return
	open_gate("lumiere", "Les trois lampes brillent. Le soleil gravé sur la porte boit leur lumière… et la porte s'enfonce dans le sol.")
	_dire_allie("", "Certaines portes veulent de la lumière. Celle-là était facile.")


## La Porte des Échos : une bouche de pierre qui répète tout. Elle s'ouvre quand on ne dit rien.
func _bouche() -> void:
	var at: Vector3 = W(Vector3(0, 6.6, 95.0))
	var choix: Array = [{"id": "sondeur", "label": "Un Sondeur de Vertige !"}, {"id": "cordee", "label": "Moi, et ma cordée."},
		{"id": "ouvre", "label": "Ouvre-toi !"}, {"id": "taire", "label": "… (Ne rien dire.)"}, {"id": "fermer", "label": "Je reviendrai plus tard."}]
	_ask(at, "La Porte des Échos", "de pierre", "Une bouche de pierre s'ouvre au-dessus de la porte, et parle avec ta propre voix : « Qui descend ? … descend ? … end ? »", choix, Callable(self, "_bouche_reponse"))


func _bouche_reponse(id: String) -> void:
	_close_dialog()
	var at: Vector3 = W(Vector3(0, 6.6, 95.0))
	match id:
		"sondeur":
			_say("« … Vertige ! … ertige ! … tige ! » La bouche répète, de plus en plus loin. La porte ne bouge pas.", 5.0)
		"cordee":
			_say("« … cordée ! … ordée ! … dée ! » Les échos se cognent aux murs. La porte reste fermée.", 5.0)
		"ouvre":
			_say("« … toi ! … oi ! … oi ! » La porte ne s'ouvre pas. On dirait même qu'elle se ferme un peu plus.", 5.0)
		"taire":
			_sfx("pierre_glisse", at)
			open_gate("echos", "Tu ne dis rien. Pas un mot, pas un écho. La bouche attend… puis se referme, satisfaite. La porte s'enfonce dans le sol.")
			for oe in _yeux:
				(oe as MeshInstance3D).material_override = kit.mat("noir238")
			if not _dire_allie("fulgurite", "Tu t'es tu. Du premier coup. Moi, l'an dernier, je lui ai parlé pendant une heure."):
				_dire_allie("", "Il y a des portes qui veulent qu'on se taise. Je le noterai pour Quartz.")
			return
		_:
			return
	_sfx("statue_parle", at)
	_reponses += 1
	if _reponses == 2:
		get_tree().create_timer(2.5).timeout.connect(func(): _dire_allie("", "Une porte qui répète tout… Et si on ne lui donnait rien à répéter ?"))


## Un Sondeur de la cordée dit quelque chose (« id » vide : n'importe lequel). Faux s'il n'y a personne.
func _dire_allie(id: String, text: String) -> bool:
	var co: Node = guilde.cordee if guilde != null else null
	if co == null:
		return false
	var ids: Array = co.active_ids()
	if ids.is_empty():
		return false
	var qui: String = id if id != "" else str(ids[_rng.randi() % ids.size()])
	if not ids.has(qui):
		return false
	var a: Node3D = co.get_ally(qui)
	if a == null:
		return false
	a.say_text(text)
	return true


## La plaque du palier : on y grave son nom. 70 points de Sondeur, un titre, un cœur de plus, des pièces.
func graver() -> void:
	if bool(state["plaque"]):
		return
	if not bool(state["boss"]):
		_say("La Sentinelle garde encore le palier.", 3.0)
		return
	state["plaque"] = true
	state["fini"] = true
	_reward("eclat_cristal", TITRE, PIECES, W(PLAQUE + Vector3(0, 0.5, -1.2)))
	_sfx("pierre_glisse", W(PLAQUE + Vector3(0, 1.5, 0)))
	_say("Tu graves ton nom au bas de la plaque, sous celui de Géode. Le Premier Palier est à toi. (Un cœur de plus, et le titre de « Sondeur du Premier Palier ».)", 8.0)
	if guilde != null:
		get_tree().create_timer(2.0).timeout.connect(func(): guilde.add_points(POINTS))
	_dire_allie("", "Ton nom est sur la plaque. Maintenant, c'est vrai.")


func remonter() -> void:
	if main.donjon_v35.get("_busy") == true:
		return
	_say("Tu tires la corde d'appel. Tout là-haut, une cloche répond. Basalte remonte la nacelle : trois cents tours.", 4.0)
	await get_tree().create_timer(1.2).timeout
	await leave("Te voilà à Vertige, au pied du Grand Treuil. Basalte souffle sur ses mains.")


func _on_enter(first: bool) -> void:
	if first:
		_say("La nacelle se pose sur le Premier Palier. Au-dessus, la corde monte dans le noir ; en face, très loin, l'autre paroi du Gouffre brille de veines de cristal. Le vent sent la pierre mouillée.", 9.0)
	else:
		_say("Le Premier Palier. La corde d'appel est là, près du ponton, pour remonter.", 5.0)
	var co: Node = guilde.cordee if guilde != null else null
	if co != null:
		co.on_enter_dungeon()


# =================================================================== les salles

func _enter_room(_old: String, r: String) -> void:
	match r:
		"galerie":
			if not gate_open("lumiere"):
				_once("galerie", "Trois lampes de cristal, éteintes, le long de la galerie. Au bout, une porte sans poignée, un soleil gravé dessus.", 6.0)
		"echos":
			_once("echos", "Tes pas reviennent de partout à la fois. Ici, chaque bruit rebondit trois fois avant de tomber.", 6.0)
		"pont":
			_once("pont", "Une arche de pierre au-dessus d'une crevasse. Les Sondeurs ont tendu une rambarde de cordes. Quelque chose bat des ailes, en bas.", 6.0)
		"sentinelle":
			if not bool(state["boss"]):
				_once("sentinelle", "Une grande salle. Au milieu, un tas de basalte et de cristal, immobile. Beaucoup trop régulier pour un tas.", 6.0)
		"plaque":
			if not bool(state["plaque"]):
				_once("plaque", "La plaque du Premier Palier. Des noms gravés, et une place en bas. La tienne.", 6.0)


func _tick(_delta: float, p: Vector3, r: String) -> void:
	if r == "sentinelle" and not bool(state["boss"]) and not fight and L(p).z > 133.0:
		_reveil_sentinelle()


## La Sentinelle du Premier Palier : un golem des hauteurs, mais grand, et plein de cristaux.
func _reveil_sentinelle() -> void:
	var mo: Node = main.get("monstres_v36")
	if mo == null:
		return
	fight = true
	var at: Vector3 = W(SENTINELLE + Vector3(0, 0.1, 0))
	var b: Node3D = mo.spawn_extra("golem", at)
	if _tas != null:
		_tas.visible = false
	var sp: Dictionary = (b.spec as Dictionary).duplicate()
	sp["pv"] = 120
	sp["nom"] = "la Sentinelle du Premier Palier"
	sp["vitesse"] = 1.5
	sp["vue"] = 30.0
	sp["laisse"] = 40.0
	sp["boss"] = true
	b.spec = sp
	b.hp = 120
	b.hit_radius = float(b.hit_radius) * 1.6
	b.hit_height = float(b.hit_height) * 1.6
	var vis: Variant = b.get("_visual")
	if vis is Node3D:
		(vis as Node3D).scale = Vector3.ONE * 1.6
		_cristaux_sentinelle(vis as Node3D)
	for c in b.get_children():
		if c is CollisionShape3D and (c as CollisionShape3D).shape is CapsuleShape3D:
			var cap: CapsuleShape3D = ((c as CollisionShape3D).shape as CapsuleShape3D).duplicate()
			cap.radius *= 1.5
			cap.height *= 1.6
			(c as CollisionShape3D).shape = cap
			(c as CollisionShape3D).position.y = cap.height * 0.5
	b.home = at
	b.state = "chasse"
	_boss = b
	_boss_cb = Callable(self, "_sentinelle_vaincue")
	if main.combat_v28 != null:
		main.combat_v28.puff(at + Vector3.UP * 1.5, Color(0.7, 0.85, 1.0))
	_show_bar("La Sentinelle du Premier Palier", 120)
	_sfx("pierre_glisse", at + Vector3.UP)
	_say("Le tas se déplie : des bras de basalte, une tête de cristal. La Sentinelle du Premier Palier !", 5.0)
	_dire_allie("onyx", "Derrière moi ! Elle frappe fort, mais moi je ne bouge pas.")


func _cristaux_sentinelle(v: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2501
	var m: Material = kit.mat("cristal_bleu238")
	for i in range(9):
		var c := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.0
		cm.bottom_radius = rng.randf_range(0.07, 0.12)
		cm.height = rng.randf_range(0.35, 0.6)
		cm.radial_segments = 6
		c.mesh = cm
		c.material_override = m
		v.add_child(c)
		var a: float = rng.randf_range(-1.2, 1.2)
		c.position = Vector3(sin(a) * 0.35, rng.randf_range(1.5, 2.2), -cos(a) * 0.3 - 0.1)
		c.rotation = Vector3(rng.randf_range(-0.9, -0.3), 0, sin(a) * 0.7)


func _sentinelle_vaincue() -> void:
	state["boss"] = true
	open_gate("fond", "La Sentinelle s'effondre en un tas de basalte, pour de bon. Au fond de la salle, la porte s'enfonce dans le sol.")
	_dire_allie("", "On l'a eue ! Ensemble. C'est ça, une cordée.")


func _fall_text(_r: String) -> String:
	return "Tu glisses… et tu te rattrapes à une corde de Sondeur. Tu te retrouves, étourdi, à l'entrée de la salle."


func _faint_text() -> String:
	return "Druse dit que tu es entier. Elle a vérifié deux fois."


func _on_reset() -> void:
	_reponses = 0
	if _tas != null:
		_tas.visible = not bool(state["boss"])
