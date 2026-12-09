extends Node3D
## Extension « Lunegarde » : les trottinettes et les skates de la ville, en libre-service.
## Six stations (la Place de la Lune, devant « Trottis & Skates », au bord de la Rampe, à la porte Sud, à la
## gare de l'Ascenseur, au Marché) : deux trottinettes électriques et deux skates à chacune, chacun sa couleur
## et ses néons dessous. On en prend un (E, la gâchette au casque), on roule, on le laisse où l'on veut (E, le
## bouton A au casque) ; laissé loin de tout, il rentre seul à sa station au bout de quelques minutes.
## Conduite : Z/S (ou les flèches, le stick gauche) : pousser, freiner ; Q/D : tourner ; Maj (la gâchette droite) :
## la vitesse (le moteur de la trottinette, de grandes poussées en skate) ; Espace (le bouton B) : sauter (le
## « ollie ») ; en l'air, Q/D font tourner (180, 360…) et Maj fait une figure (le kickflip du skate, le tailwhip
## de la trottinette). Les roues suivent le sol (les pentes, les courbes de la Rampe : on monte, on s'envole à
## la verticale, on redescend en arrière) ; les murs arrêtent. La pesanteur d'Ysmara est faible : on vole haut.

const Kit = preload("res://scripts/ext_lunegarde/kit_lunegarde.gd")
const Porteur = preload("res://scripts/ext_lunegarde/porteur_lunegarde.gd")

const G := 7.5                        # m/s² (Ysmara : la pesanteur est faible)
const SORTES := {
	"trottinette": {"vmax": 8.5, "boost": 12.5, "acc": 3.2, "acc_boost": 5.0, "frein": 7.0, "roule": 0.35, "tourne": 1.9, "saut": 3.8, "pont": 0.17, "nom": "la trottinette"},
	"skate": {"vmax": 7.0, "boost": 10.5, "acc": 2.6, "acc_boost": 4.2, "frein": 4.5, "roule": 0.25, "tourne": 2.3, "saut": 4.3, "pont": 0.12, "nom": "le skate"},
}
const COULEURS := [Color(0.2, 0.9, 1.0), Color(1.0, 0.25, 0.7), Color(1.0, 0.7, 0.15), Color(0.45, 1.0, 0.4), Color(0.65, 0.35, 1.0), Color(1.0, 0.3, 0.25)]

var main: Node
var chef: Node                       # lunegarde.gd
var ville: Node3D
var engins: Array = []               # {sorte, noeud, roues, planche, pos, cap, maison, maison_cap, couleur, laisse_t, ia}
var stations: Array = []             # [pied, face]
var conduit: bool = false
var actuel: int = -1
# la conduite
var v: float = 0.0
var cap: float = 0.0
var en_l_air: bool = false
var vel := Vector3.ZERO
var normale := Vector3.UP
var gaz: float = 0.0
var volant: float = 0.0
var turbo: bool = false
var _saut_avant: bool = false
var _a_avant: bool = true
var _b_avant: bool = false
var _figure_avant: bool = false
var _cam_yaw: float = 0.0
var _cap_vr: float = 0.0
var _air_t: float = 0.0
var _air_y0: float = 0.0
var _air_ymax: float = 0.0
var _spin: float = 0.0
var _flip: float = 0.0               # la planche qui tourne sur elle-même (kickflip, tailwhip) : 0 → 1
var _flips: int = 0
var _bruit_t: float = 0.0
var _mats: Dictionary = {}
var _meshes: Dictionary = {}
var _exclus: Array = []
# ce qu'on a fait (la sauvegarde, les trouvailles)
var parcouru: float = 0.0
var figures: int = 0
var meilleur_saut: float = 0.0
var pris: Dictionary = {"trottinette": 0, "skate": 0}


func setup(m: Node, c: Node) -> void:
	main = m
	chef = c
	ville = c.ville
	_mats = {"metal": Kit.triplanaire("boucan/metal_rivete.png", 0.55, 0.5, 0.6), "neon": Kit.neon(), "bois": Kit.triplanaire("montjoie/bois_planches.png", 0.6, 0.85),
		"sombre": Kit.uni(0.6), "lisse": Kit.uni(0.4, 0.5)}
	_construire_meshes()
	_stations()


# =================================================================== les modèles (partagés)

func _st() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _construire_meshes() -> void:
	var I := Basis.IDENTITY
	# la trottinette (repère : avant vers -z, le plateau à 0,1 m) : le plateau, la colonne, le guidon, deux roues
	var tm := _st()
	Kit.boite(tm, Vector3(0, 0.1, 0.05), Vector3(0.16, 0.045, 0.78), I, Color(0.18, 0.18, 0.2))
	Kit.tube(tm, Vector3(0, 0.12, -0.36), Vector3(0, 0.98, -0.42), 0.022, 0.022, Color(0.75, 0.76, 0.8), 8)
	Kit.tube(tm, Vector3(-0.26, 0.98, -0.42), Vector3(0.26, 0.98, -0.42), 0.018, 0.018, Color(0.75, 0.76, 0.8), 8)
	for sx in [-1.0, 1.0]:
		Kit.tube(tm, Vector3(sx * 0.2, 0.98, -0.42), Vector3(sx * 0.27, 0.98, -0.42), 0.026, 0.026, Color(0.1, 0.1, 0.1), 8)
	Kit.boite(tm, Vector3(0, 0.07, 0.47), Vector3(0.12, 0.04, 0.16), I, Color(0.18, 0.18, 0.2))
	_meshes["trottinette"] = tm.commit()
	var tn := _st()
	Kit.boite(tn, Vector3(0, 0.074, 0.05), Vector3(0.17, 0.012, 0.7), I, Color.WHITE)
	Kit.boite(tn, Vector3(0, 0.86, -0.425), Vector3(0.1, 0.05, 0.03), I, Color.WHITE)
	_meshes["trottinette_neon"] = tn.commit()
	# le skate : la planche (les deux bouts relevés), les trucks
	var sk := _st()
	Kit.boite(sk, Vector3(0, 0.1, 0), Vector3(0.21, 0.025, 0.62), I, Color(0.45, 0.3, 0.2))
	for sz in [-1.0, 1.0]:
		var b := Basis(Vector3.RIGHT, sz * deg_to_rad(18.0))
		Kit.boite(sk, Vector3(0, 0.125, sz * 0.38), Vector3(0.2, 0.025, 0.16), b, Color(0.42, 0.28, 0.18))
		Kit.boite(sk, Vector3(0, 0.07, sz * 0.24), Vector3(0.17, 0.035, 0.05), I, Color(0.7, 0.7, 0.74))
	Kit.boite(sk, Vector3(0, 0.115, 0), Vector3(0.2, 0.006, 0.6), I, Color(0.08, 0.08, 0.09))
	_meshes["skate"] = sk.commit()
	var sn := _st()
	Kit.boite(sn, Vector3(0, 0.084, 0), Vector3(0.12, 0.01, 0.5), I, Color.WHITE)
	_meshes["skate_neon"] = sn.commit()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.0
	cyl.bottom_radius = 1.0
	cyl.height = 1.0
	cyl.radial_segments = 12
	cyl.rings = 1
	_meshes["roue"] = cyl


func _mat_neon_c(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 2.5
	return m


## Un engin : son nœud (le corps, les néons de sa couleur, ses roues).
func _engin(sorte: String, pied: Vector3, cap0: float, couleur: Color, k: int) -> void:
	var n := Node3D.new()
	n.name = "Engin_%s_%d" % [sorte, k]
	add_child(n)
	var corps := MeshInstance3D.new()
	corps.mesh = _meshes[sorte]
	corps.material_override = _mats["lisse"]
	var planche := Node3D.new()
	planche.name = "Planche"
	n.add_child(planche)
	planche.add_child(corps)
	var ne := MeshInstance3D.new()
	ne.mesh = _meshes[sorte + "_neon"]
	ne.material_override = _mat_neon_c(couleur)
	planche.add_child(ne)
	var roues: Array = []
	var mr := StandardMaterial3D.new()
	mr.albedo_color = couleur.lerp(Color(0.9, 0.9, 0.9), 0.5)
	mr.emission_enabled = true
	mr.emission = couleur
	mr.emission_energy_multiplier = 0.6
	var pos_roues: Array = [Vector3(0, 0.06, -0.33), Vector3(0, 0.06, 0.45)] if sorte == "trottinette" else \
		[Vector3(-0.08, 0.03, -0.24), Vector3(0.08, 0.03, -0.24), Vector3(-0.08, 0.03, 0.24), Vector3(0.08, 0.03, 0.24)]
	for pr in pos_roues:
		var r := MeshInstance3D.new()
		r.mesh = _meshes["roue"]
		r.material_override = mr
		var rr: float = 0.06 if sorte == "trottinette" else 0.03
		r.scale = Vector3(rr, 0.03 if sorte == "trottinette" else 0.025, rr)
		var piv := Node3D.new()
		piv.position = pr
		piv.rotation.z = PI * 0.5
		planche.add_child(piv)
		piv.add_child(r)
		roues.append(piv)
	var e: Dictionary = {"sorte": sorte, "noeud": n, "planche": planche, "roues": roues, "pos": pied, "cap": cap0, "maison": pied, "maison_cap": cap0,
		"couleur": couleur, "laisse_t": 0.0, "ia": {}}
	engins.append(e)
	_poser(e, Vector3.UP)


func _poser(e: Dictionary, n: Vector3) -> void:
	var b: Basis = _penche(n) * Basis(Vector3.UP, float(e["cap"]))
	(e["noeud"] as Node3D).global_transform = Transform3D(b, e["pos"])
	if e["ia"] is Dictionary and not (e["ia"] as Dictionary).is_empty():
		(e["ia"] as Dictionary)["pos"] = (e["pos"] as Vector3) + Vector3.UP * 0.5


static func _penche(n: Vector3) -> Basis:
	n = n.normalized()
	if n.dot(Vector3.UP) > 0.9999:
		return Basis.IDENTITY
	var axe: Vector3 = Vector3.UP.cross(n).normalized()
	return Basis(axe, Vector3.UP.angle_to(n))


## Les stations : un râtelier, une borne de néon ; deux trottinettes, deux skates.
func _stations() -> void:
	var c: Vector3 = ville.centre
	var liste: Array = []
	liste.append([ville.A(PI * 0.5 - 0.45, 14.6), -ville.dir(PI * 0.5 - 0.45)])
	for l in ville.lots:
		if l.has("ratelier"):
			var rp: Vector3 = (l["ratelier"] as Array)[0]
			liste.append([rp + (l["face"] as Vector3) * 0.9, l["face"]])
	if ville.objets.has("rampe"):
		var ax: Vector3 = ville.objets["rampe_axe"]
		var x: Vector3 = Vector3(ax.z, 0, -ax.x)
		var rp2: Vector3 = (ville.objets["rampe"] as Vector3) + Basis(Vector3.UP, atan2(ax.x, ax.z)) * Vector3(15.0 + 3.6, 0, 6.0)
		liste.append([rp2, -(Basis(Vector3.UP, atan2(ax.x, ax.z)) * Vector3(1, 0, 0))])
	liste.append([ville.A(PI * 0.5 + 0.17, 84.0), Vector3(0, 0, -1)])
	liste.append([(ville.objets["gare"] as Vector3) + Vector3(5.5, 0, -3.5), Vector3(-1, 0, 0)])
	if ville.objets.has("marche"):
		var mp: Vector3 = ville.objets["marche"]
		var vers: Vector3 = (c - mp)
		vers.y = 0.0
		liste.append([mp + vers.normalized() * 13.5, vers.normalized()])
	var st_m := _st()
	var st_n := _st()
	var k: int = 0
	for s in liste:
		var pied: Vector3 = s[0]
		pied.y = c.y
		var face: Vector3 = (s[1] as Vector3)
		face.y = 0.0
		face = face.normalized()
		var x2: Vector3 = Vector3.UP.cross(face).normalized()
		stations.append([pied, face])
		# le râtelier (une barre, des arceaux) et la borne
		Kit.boite(st_m, pied + Vector3(0, 0.35, 0) - face * 0.55, Vector3(0.06, 0.06, 0.06) + x2.abs() * 3.6, Basis.IDENTITY, Color(0.25, 0.25, 0.28))
		for j in range(5):
			Kit.tube(st_m, pied - face * 0.55 + x2 * (-1.6 + j * 0.8), pied - face * 0.55 + x2 * (-1.6 + j * 0.8) + Vector3(0, 0.36, 0), 0.025, 0.025, Color(0.25, 0.25, 0.28), 5)
		var borne: Vector3 = pied + x2 * 2.3 - face * 0.4
		Kit.boite(st_m, borne + Vector3(0, 0.8, 0), Vector3(0.36, 1.6, 0.26), Basis(Vector3.UP, atan2(face.x, face.z)), Color(0.15, 0.15, 0.18))
		Kit.boite(st_n, borne + Vector3(0, 1.25, 0) + face * 0.135, Vector3(0.28, 0.5, 0.01), Basis(Vector3.UP, atan2(face.x, face.z)), COULEURS[k % COULEURS.size()])
		Kit.boite(st_n, borne + Vector3(0, 1.62, 0), Vector3(0.4, 0.05, 0.3), Basis(Vector3.UP, atan2(face.x, face.z)), COULEURS[(k + 2) % COULEURS.size()])
		# deux trottinettes, deux skates, garés le long du râtelier (de travers : on les voit)
		var cap0: float = atan2(face.x, face.z) + PI * 0.5
		for j2 in range(4):
			var sorte: String = "trottinette" if j2 < 2 else "skate"
			var p: Vector3 = pied + x2 * (-1.2 + j2 * 0.8) - face * 0.1
			_engin(sorte, p, cap0 + (PI if j2 % 2 == 1 and sorte == "skate" else 0.0), COULEURS[(k * 4 + j2) % COULEURS.size()], k * 4 + j2)
		k += 1
	for e2 in [[st_m, "metal"], [st_n, "neon"]]:
		var mi := MeshInstance3D.new()
		mi.mesh = (e2[0] as SurfaceTool).commit()
		mi.material_override = _mats[e2[1]]
		add_child(mi)


func register_interactions(d: Node) -> void:
	if d == null:
		return
	var me = self
	for i in range(engins.size()):
		var idx: int = i
		var e: Dictionary = engins[i]
		var ia: Dictionary = {"id": "lunegarde_engin_%d" % i, "pos": (e["pos"] as Vector3) + Vector3.UP * 0.5, "radius": 1.25,
			"text": "E : prendre %s" % str(SORTES[e["sorte"]]["nom"]), "vr": "Gâchette : prendre %s" % str(SORTES[e["sorte"]]["nom"]),
			"call": func(): me.monter(idx), "when": func(): return me.chef.planete.lieu == "ysmara" and not me.chef.porte()}
		e["ia"] = ia
		d._interactions.append(ia)


# =================================================================== monter, descendre

func monter(i: int) -> void:
	if conduit or i < 0 or i >= engins.size():
		return
	var inv: Node = main.get("inventory_v28")
	if inv != null and bool(inv.get("opened")):
		inv.close()
	actuel = i
	conduit = true
	var e: Dictionary = engins[i]
	v = 0.0
	cap = float(e["cap"])
	# (on part dans le sens où l'on regarde, s'il est proche de celui de l'engin… sinon on le retourne)
	var regard: Vector3 = _regard()
	if regard.dot(_avant(cap)) < 0.0:
		cap = wrapf(cap + PI, -PI, PI)
	en_l_air = false
	vel = Vector3.ZERO
	normale = Vector3.UP
	_cam_yaw = cap
	_a_avant = true
	_saut_avant = true
	_exclus = _corps_joueur()
	if Porteur.xr(main):
		_cap_vr = float(main.xr_camera.rotation.y) * -1.0
	pris[e["sorte"]] = int(pris.get(e["sorte"], 0)) + 1
	main.sfx("skate", e["pos"], -6.0)
	var chef_p: Node = chef.planete
	if int(pris[e["sorte"]]) == 1 or Porteur.xr(main):
		if Porteur.xr(main):
			chef_p.dire("%s ! Stick gauche : avancer, tourner ; gâchette droite : vite ; bouton B : sauter (en l'air, le stick fait tourner, la gâchette une figure) ; bouton A : descendre." % _maj(str(SORTES[e["sorte"]]["nom"])), 8.0)
		else:
			chef_p.dire("%s ! Z, S : avancer, freiner ; Q, D : tourner ; Maj : vite ; Espace : sauter (en l'air, Q, D font tourner, Maj fait une figure) ; E : descendre. Essaie la Rampe !" % _maj(str(SORTES[e["sorte"]]["nom"])), 8.0)


static func _maj(t: String) -> String:
	return t.substr(0, 1).to_upper() + t.substr(1)


func descendre() -> void:
	if not conduit:
		return
	var e: Dictionary = engins[actuel]
	_finir()
	var p: Vector3 = (e["pos"] as Vector3) + _droite(cap) * 0.7 + Vector3.UP * 0.15
	main.place_player_v35(p, _avant(cap))
	main.sfx("skate", p, -10.0)


## Lâché sans cérémonie (téléportation, réveil, chargement) : l'engin reste là.
func lacher() -> void:
	if conduit:
		_finir()


func _finir() -> void:
	var e: Dictionary = engins[actuel]
	conduit = false
	e["cap"] = cap
	e["laisse_t"] = 0.0
	if en_l_air:
		var g: Dictionary = _sol(e["pos"], 0.5, 40.0)
		if not g.is_empty():
			e["pos"] = g["position"]
	en_l_air = false
	v = 0.0
	_flip = 0.0
	(e["planche"] as Node3D).rotation = Vector3.ZERO
	_poser(e, Vector3.UP)
	actuel = -1
	Porteur.lacher(main)
	Porteur.redresser(main)


# =================================================================== la conduite

static func _avant(c: float) -> Vector3:
	return Vector3(-sin(c), 0.0, -cos(c))


static func _droite(c: float) -> Vector3:
	return Vector3(cos(c), 0.0, -sin(c))


func _regard() -> Vector3:
	if Porteur.xr(main):
		var f: Vector3 = -(main.xr_camera.global_transform.basis.z as Vector3)
		f.y = 0.0
		return f.normalized()
	var h: Node = main.get("hero_v28")
	if h != null and h.get("facing") is Vector3:
		return h.facing
	return Vector3.FORWARD


func _corps_joueur() -> Array:
	var ex: Array = []
	for nom_c in ["vr_body", "pc_body"]:
		var b: Variant = main.get(nom_c)
		if b is CollisionObject3D:
			ex.append((b as CollisionObject3D).get_rid())
	return ex


func _sol(p: Vector3, haut: float, bas: float) -> Dictionary:
	if not is_inside_tree():
		return {}
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * haut, p - Vector3.UP * bas)
	q.exclude = _exclus
	q.collide_with_areas = false
	return get_world_3d().direct_space_state.intersect_ray(q)


func _mur(a: Vector3, b: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(a, b)
	q.exclude = _exclus
	q.collide_with_areas = false
	var r: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
	if not r.is_empty() and absf((r["normal"] as Vector3).y) > 0.55:
		return {}
	return r


func _commandes() -> void:
	gaz = 0.0
	volant = 0.0
	turbo = false
	var saut: bool = false
	var figure: bool = false
	if Porteur.xr(main):
		var st: Vector2 = main.left_hand.get_vector2("primary")
		if st.length() > 0.2:
			gaz = st.y
			volant = st.x
		turbo = main.right_hand.get_float("trigger") > 0.6
		figure = turbo
		saut = main.right_hand.is_button_pressed("by_button")
		var a_now: bool = main.right_hand.is_button_pressed("ax_button")
		if a_now and not _a_avant:
			_a_avant = a_now
			descendre()
			return
		_a_avant = a_now
	else:
		var libre: bool = main.get("inventory_v28") == null or not main.inventory_v28.opened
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
			figure = turbo
			saut = Input.is_key_pressed(KEY_SPACE)
			if main.has_method("pad_move_v74"):
				var pad: Vector2 = main.pad_move_v74()
				gaz = clampf(gaz - pad.y, -1.0, 1.0)
				volant = clampf(volant + pad.x, -1.0, 1.0)
	# un saut à l'appui (pas en gardant le doigt dessus)
	if saut and not _saut_avant and not en_l_air:
		_sauter()
	_saut_avant = saut
	if figure and not _figure_avant and en_l_air and _flip <= 0.0:
		_flip = 0.001
	_figure_avant = figure


func _sauter() -> void:
	var s: Dictionary = SORTES[engins[actuel]["sorte"]]
	var e: Dictionary = engins[actuel]
	var dir3: Vector3 = _le_long(normale)
	en_l_air = true
	vel = dir3 * v + normale * float(s["saut"])
	_debut_air(e["pos"])
	main.sfx("skate", e["pos"], -4.0)


func _debut_air(p: Vector3) -> void:
	_air_t = 0.0
	_air_y0 = p.y
	_air_ymax = p.y
	_spin = 0.0
	_flips = 0


## La direction de l'engin, posée sur le sol de normale n.
func _le_long(n: Vector3) -> Vector3:
	var f: Vector3 = _avant(cap)
	var d: Vector3 = f - n * f.dot(n)
	return d.normalized() if d.length() > 0.01 else f


func ride_tick(delta: float) -> void:
	if not conduit:
		return
	_commandes()
	if not conduit:
		return
	delta = minf(delta, 0.05)
	var e: Dictionary = engins[actuel]
	var s: Dictionary = SORTES[e["sorte"]]
	var p: Vector3 = e["pos"]
	if en_l_air:
		_air(delta, e, s)
	else:
		_au_sol(delta, e, s)
	p = e["pos"]
	parcouru += absf(v) * delta
	# l'engin : penché comme le sol, la planche qui fait sa figure, les roues qui tournent
	var n: Vector3 = normale if not en_l_air else Vector3.UP
	e["cap"] = cap
	_poser(e, n)
	if _flip > 0.0:
		_flip += delta / 0.55
		var pl: Node3D = e["planche"]
		if e["sorte"] == "skate":
			pl.rotation = Vector3(0, 0, _flip * TAU)
			pl.position = Vector3(0, 0.25 * sin(minf(_flip, 1.0) * PI), 0)
		else:
			pl.rotation = Vector3(0, _flip * TAU, 0)
		if _flip >= 1.0:
			_flip = 0.0
			_flips += 1
			pl.rotation = Vector3.ZERO
			pl.position = Vector3.ZERO
	for r in e["roues"]:
		(r as Node3D).rotate_object_local(Vector3.UP, -v * delta / (0.06 if e["sorte"] == "trottinette" else 0.03))
	# le joueur debout dessus (de profil sur un skate, de face sur une trottinette) ; la caméra suit le chemin
	var avant_vue: Vector3 = _avant(cap)
	if not en_l_air and v < -0.5:
		avant_vue = -avant_vue
	_cam_yaw = lerp_angle(_cam_yaw, atan2(-avant_vue.x, -avant_vue.z), clampf(delta * 3.0, 0.0, 1.0)) if not en_l_air else _cam_yaw
	var modele: Vector3 = _avant(cap)
	if e["sorte"] == "skate":
		modele = _avant(cap + deg_to_rad(80.0))
	var pont: float = float(s["pont"])
	Porteur.placer(main, p + n * pont, modele, "v28/jump" if en_l_air and _air_t < 0.35 else "v28/idle", _cam_yaw, _cap_vr, _penche(n))
	# le bruit des roues
	_bruit_t -= delta
	if not en_l_air and absf(v) > 2.0 and _bruit_t <= 0.0:
		_bruit_t = clampf(3.0 / absf(v), 0.25, 1.2)
		main.sfx("skate", p, -18.0 + absf(v))
	# tombé de l'île (par la gare) : les filets de la Garde
	if p.y < ville.centre.y - 25.0 and p.y > ville.centre.y - 250.0:
		descendre()
		chef._sur_age = 0.0


func _au_sol(delta: float, e: Dictionary, s: Dictionary) -> void:
	var p: Vector3 = e["pos"]
	var vmax: float = float(s["boost"]) if turbo else float(s["vmax"])
	if gaz > 0.1:
		var acc: float = float(s["acc_boost"]) if turbo else float(s["acc"])
		if v < vmax:
			v = minf(v + acc * gaz * delta, vmax)
		else:
			v = move_toward(v, vmax, 1.5 * delta)
	elif gaz < -0.1:
		v = move_toward(v, -1.2 if v <= 0.5 else 0.0, float(s["frein"]) * -gaz * delta)
	else:
		v = move_toward(v, 0.0, float(s["roule"]) * delta)
	var dir3: Vector3 = _le_long(normale)
	# la pente : elle freine qui monte, elle pousse qui descend
	v -= G * dir3.y * delta
	# tourner (moins vite à grande vitesse, et pas à l'arrêt)
	var man: float = clampf(absf(v) / 1.5, 0.25, 1.0) * lerpf(1.0, 0.6, clampf(absf(v) / 12.0, 0.0, 1.0))
	cap = wrapf(cap - volant * float(s["tourne"]) * man * delta, -PI, PI)
	dir3 = _le_long(normale)
	var pas: Vector3 = dir3 * v * delta
	var neuf: Vector3 = p + pas
	# les murs
	if pas.length() > 0.0001:
		var m: Dictionary = _mur(p + normale * 0.45, neuf + normale * 0.45 + pas.normalized() * 0.35)
		if not m.is_empty():
			if absf(v) > 4.0:
				main.sfx("touche_bois", p, -4.0)
			v = -v * 0.2
			neuf = p
	# le sol : il suit (une marche, une pente, une courbe) ; sinon, on s'envole
	var g: Dictionary = _sol(neuf, 0.9, 0.55 + absf(v) * delta)
	if g.is_empty():
		en_l_air = true
		vel = dir3 * v
		_debut_air(neuf)
		e["pos"] = neuf
		return
	var gp: Vector3 = g["position"]
	var gn: Vector3 = g["normal"]
	e["pos"] = gp
	normale = normale.slerp(gn, clampf(delta * 18.0, 0.0, 1.0)).normalized() if normale.dot(gn) > 0.0 else gn
	# le haut d'une courbe de la Rampe (presque à la verticale) : on s'envole tout droit vers le ciel
	if gn.y < 0.32 and dir3.y > 0.55 and v > 1.0:
		en_l_air = true
		vel = Vector3.UP * v * 0.95 + gn * 0.4
		_debut_air(gp)
		e["pos"] = gp + gn * 0.05
		return
	# trop raide et trop lent : on glisse en arrière (la pente gagne)


func _air(delta: float, e: Dictionary, s: Dictionary) -> void:
	var p: Vector3 = e["pos"]
	_air_t += delta
	vel.y -= G * delta
	# en l'air : on tourne sur soi (180, 360…)
	var tour: float = -volant * 5.2 * delta
	cap = wrapf(cap + tour, -PI, PI)
	_spin += tour
	var neuf: Vector3 = p + vel * delta
	var hor: Vector3 = Vector3(vel.x, 0, vel.z) * delta
	if hor.length() > 0.0001:
		var m: Dictionary = _mur(p + Vector3.UP * 0.5, neuf + Vector3.UP * 0.5 + hor.normalized() * 0.3)
		if not m.is_empty():
			vel.x = 0.0
			vel.z = 0.0
			neuf = Vector3(p.x, neuf.y, p.z)
	_air_ymax = maxf(_air_ymax, neuf.y)
	if vel.y <= 0.0:
		var g: Dictionary = _sol(neuf, 0.4 - vel.y * delta, 0.05)
		if g.is_empty():
			g = _sol(Vector3(neuf.x, p.y, neuf.z), 0.2, maxf(0.05, p.y - neuf.y + 0.05))
		if not g.is_empty() and (g["position"] as Vector3).y >= neuf.y - 0.06:
			_atterrir(e, s, g["position"], g["normal"])
			return
	e["pos"] = neuf


func _atterrir(e: Dictionary, s: Dictionary, gp: Vector3, gn: Vector3) -> void:
	en_l_air = false
	e["pos"] = gp
	normale = gn
	var vp: Vector3 = vel - gn * vel.dot(gn)
	var dir3: Vector3 = _le_long(gn)
	if vp.length() > 0.4:
		# on redescend en arrière (une courbe de la Rampe) : l'engin se retourne de lui-même
		if dir3.dot(vp.normalized()) < -0.2:
			cap = wrapf(cap + PI, -PI, PI)
			dir3 = _le_long(gn)
		v = maxf(0.0, dir3.dot(vp)) * 0.94
	else:
		v = 0.0
	main.sfx("atterrissage", gp, -14.0)
	# les figures : on les compte, on les nomme
	var haut: float = _air_ymax - _air_y0
	meilleur_saut = maxf(meilleur_saut, haut)
	var noms: Array = []
	var tours: float = absf(rad_to_deg(_spin))
	if tours >= 520.0:
		noms.append("540")
	elif tours >= 320.0:
		noms.append("360")
	elif tours >= 150.0:
		noms.append("180")
	if _flips > 0:
		var f: String = "kickflip" if e["sorte"] == "skate" else "tailwhip"
		noms.append(f if _flips == 1 else "double " + f)
	if haut > 2.5:
		noms.append("grand saut (%.1f m)" % haut)
	if _flip > 0.0:
		# la figure n'était pas finie : on se rattrape de justesse
		noms.clear()
		_flip = 0.0
		(e["planche"] as Node3D).rotation = Vector3.ZERO
		(e["planche"] as Node3D).position = Vector3.ZERO
		chef.planete.dire("Ouh là ! Réception de justesse…", 2.0)
		v *= 0.5
		return
	if not noms.is_empty():
		figures += 1
		var txt: String = " + ".join(noms)
		txt = txt.substr(0, 1).to_upper() + txt.substr(1) + " !"
		if figures == 1:
			txt += " Ta première figure à Lunegarde. Ollie serait fier."
		chef.planete.dire(txt, 2.5)
		if noms.size() >= 3 and chef.has_method("hurler"):
			# une figure de légende : la Meute hurle
			chef.hurler(false)


# =================================================================== chaque image

func tick(delta: float, joueur: Vector3) -> void:
	# laissés loin de tout, ils rentrent à leur station (quand personne ne regarde)
	for i in range(engins.size()):
		if conduit and i == actuel:
			continue
		var e: Dictionary = engins[i]
		if (e["pos"] as Vector3).distance_to(e["maison"]) < 0.5:
			continue
		e["laisse_t"] = float(e["laisse_t"]) + delta
		if float(e["laisse_t"]) > 180.0 and (e["pos"] as Vector3).distance_to(joueur) > 40.0 and (e["maison"] as Vector3).distance_to(joueur) > 40.0:
			e["pos"] = e["maison"]
			e["cap"] = e["maison_cap"]
			e["laisse_t"] = 0.0
			_poser(e, Vector3.UP)


func regler_nuit(_n: float) -> void:
	pass


func trouvailles() -> Dictionary:
	return {"trottinette_lunegarde": 1 if int(pris.get("trottinette", 0)) > 0 else 0, "skate_lunegarde": 1 if int(pris.get("skate", 0)) > 0 else 0,
		"figure_lunegarde": 1 if figures > 0 else 0, "grand_saut_lunegarde": 1 if meilleur_saut >= 4.0 else 0}


func serialize() -> Dictionary:
	return {"parcouru": parcouru, "figures": figures, "meilleur_saut": meilleur_saut, "pris": pris.duplicate()}


func load_data(d: Dictionary) -> void:
	parcouru = float(d.get("parcouru", 0.0))
	figures = int(d.get("figures", 0))
	meilleur_saut = float(d.get("meilleur_saut", 0.0))
	var p: Variant = d.get("pris", {})
	pris = {"trottinette": 0, "skate": 0}
	if p is Dictionary:
		for k in pris:
			pris[k] = int((p as Dictionary).get(k, 0))
