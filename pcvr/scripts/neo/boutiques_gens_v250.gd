extends RefCounted
## V250 : les gens des boutiques de Néopolis (boutiques_dedans_v250).
##  - Le vendeur, à sa place (derrière le comptoir, à la cuisine, à l'établi…) : on lui parle, on achète,
##    on vend, ses services ; dans les restaurants, on commande « à manger ici ».
##  - Des clients déjà là (ils flânent dans les rayons, ils lisent, ils mangent au comptoir).
##  - Des clients qui vont et viennent : ils arrivent par le trottoir (on les voit par la vitrine), la porte
##    s'ouvre, ils font leur tour (un rayon, une place libre au comptoir), passent à la caisse et repartent
##    dans la rue. On peut leur parler.
##  - S'asseoir (sur les tabourets, les chaises, les bancs, les fauteuils) : « E : s'asseoir » ; on se lève
##    en marchant. Une commande arrive quand on est assis (au comptoir, à table) ; on mange, on reprend
##    des forces.
## M : maisons_v81 ; C : le repère de la boutique (boutiques_meubles_v250.Ctx) ; G : M.ctx["gens250"].

const B = preload("res://scripts/boutiques_v170.gd")
const Mb = preload("res://scripts/neo/boutiques_meubles_v250.gd")
const Textes = preload("res://scripts/neo/boutiques_textes_v250.gd")
const ROLES := ["homme", "femme", "homme", "femme", "vieux", "vieille"]
const PAS: float = 0.25                    # la grille des chemins, dans la boutique (m)


# =================================================================== repères

## L'angle (degrés, monde) d'un regard d'angle a (repère de la vitrine) : pour M.person
static func _yaw(C, a: float) -> float:
	var f: Vector3 = C.regard(a)
	return rad_to_deg(atan2(f.x, f.z))


## Un client (ou le second, en cuisine) : il reste tourné vers ce qu'il fait (le rayon, sa table, son chemin) ;
## il ne se tourne vers le joueur que quand on lui parle (le vendeur, lui, nous regarde : boutiques_v170)
static func _personne(M, C, role: String, x: float, z: float, a: float, pose: String, nom: String = "") -> Node:
	var f: Node = M.person(role, C.X(x), C.Z(z), _yaw(C, a), pose, nom)
	if f != null and "follow" in f:
		f.follow = false
	return f


static func _G(M) -> Dictionary:
	return M.ctx.get("gens250", {})


# =================================================================== peupler

static func peupler(M, C, plan: Dictionary) -> void:
	var rng: RandomNumberGenerator = C.rng
	var G := {"marcheurs": [], "sieges": [], "assis": {}, "commande": {}, "t": 0.0, "assiettes": [], "porte": 0.0, "plats": [], "C": C, "plan": plan,
		"grille": {}, "service": {}}
	M.ctx["gens250"] = G
	for s in plan["sieges"]:
		(G["sieges"] as Array).append({"s": s, "pris": null})
	_grille(M, C, G)
	# le vendeur
	var v: Array = plan["vendeur"]
	if not v.is_empty():
		var qui: Dictionary = Textes.vendeur(C.met, C.nom, rng)
		var st0: String = str(M.ctx.get("style", "neo"))
		if bool(qui.get("android", false)):
			M.ctx["style"] = "neo_android"
		var menu: Dictionary = _menu(M, C, plan)
		var f: Node = B._marchand(M, C.X(float(v[0])), C.Z(float(v[1])), _yaw(C, float(v[2])), str(v[3]), str(qui["role"]), str(qui["nom"]), Textes.lignes(C.met), menu)
		M.ctx["style"] = st0
		G["vendeur"] = f
		if str(v[3]) == "assis":
			f.npc.global_position += Vector3.UP * 0.0
	M.ctx["bonjour170"] = Textes.bonjour(C.met, C.nom)
	M.ctx["bonjour_nuit170"] = Textes.bonjour_nuit(C.met)
	M.ctx["cloche170"] = true
	M.ctx["entree"] = Textes.entree(C.met, C.nom)
	# le second (en cuisine, au deuxième bureau)
	if plan.has("second"):
		var s2: Array = plan["second"]
		var f2: Node = _personne(M, C, ROLES[rng.randi() % 4], float(s2[0]), float(s2[1]), float(s2[2]), str(s2[3]))
		f2.lines = Textes.lignes_second(C.met)
	# des clients déjà là (moins la nuit)
	var nb: int = 1 if C.nuit else 2
	var flane: Array = (plan["flane"] as Array).duplicate()
	for i in range(mini(nb, flane.size())):
		var e: Array = flane.pop_at(rng.randi() % flane.size())
		var f3: Node = _personne(M, C, ROLES[rng.randi() % ROLES.size()], float(e[0]), float(e[1]), float(e[2]), str(e[3]))
		f3.lines = Textes.lignes_client(C.met, rng)
	# des clients assis (ils mangent, ils attendent, ils lisent)
	var libres: Array = []
	for j in range((G["sieges"] as Array).size()):
		libres.append(j)
	var na: int = mini(libres.size() / 3, 3)
	for k in range(na):
		var j2: int = libres.pop_at(rng.randi() % libres.size())
		var sg: Dictionary = G["sieges"][j2]
		var s: Dictionary = sg["s"]
		var pose: String = "manger" if bool(s["repas"]) else ("lire" if C.met in ["laverie", "librairie", "pharmacie", "coiffeur"] else "assis")
		var f4: Node = _assis_pnj(M, C, s, pose, ROLES[rng.randi() % ROLES.size()])
		f4.lines = Textes.lignes_client(C.met, rng)
		sg["pris"] = f4
	# ceux qui vont et viennent (par la porte)
	_marcheurs(M, C, plan, rng)
	# les sièges : on s'y assoit
	for j3 in range((G["sieges"] as Array).size()):
		var sg2: Dictionary = G["sieges"][j3]
		var s3: Dictionary = sg2["s"]
		var at: Vector3 = C.P(float(s3["x"]), 0.0, float(s3["z"])) + C.regard(float(s3["a"])) * 0.32
		var libre := func() -> bool:
			return sg2["pris"] == null and (G["assis"] as Dictionary).is_empty()
		var cb := func() -> void:
			asseoir(M, j3)
		M.act(at, "E : s'asseoir", cb, 0.75, libre, "Gâchette : s'asseoir")
	# le tapis des sushis : les assiettes qui passent
	if plan.has("tapis"):
		_assiettes(M, C, plan)


## Un client assis (son corps posé sur le siège, tourné vers où l'on regarde)
static func _assis_pnj(M, C, s: Dictionary, pose: String, role: String) -> Node:
	var f: Node = _personne(M, C, role, float(s["x"]), float(s["z"]), float(s["a"]), pose)
	f.npc.global_position = C.P(float(s["x"]), float(s["h"]) - 0.45, float(s["z"]))
	return f


# =================================================================== la grille des chemins

## La place libre dans la boutique (les meubles réservés, les murs) : une grille de PAS m
static func _grille(M, C, G: Dictionary) -> void:
	var R = M.R
	var nx: int = int(C.W / PAS)
	var nz: int = int(C.D / PAS)
	var g: Dictionary = {}
	for i in range(nx):
		for j in range(nz):
			var x: float = -C.W * 0.5 + (i + 0.5) * PAS
			var z: float = -C.D * 0.5 + (j + 0.5) * PAS
			if absf(x) > C.W * 0.5 - 0.3 or z < -C.D * 0.5 + 0.3 or z > C.D * 0.5 - 0.35:
				continue
			var ok: bool = true
			for o in R.occupied:
				if (o as Rect2).grow(0.22).has_point(Vector2(x, z)):
					ok = false
					break
			if ok:
				g[Vector2i(i, j)] = true
	G["grille"] = g
	G["nx"] = nx
	G["nz"] = nz


static func _case(C, p: Vector2) -> Vector2i:
	return Vector2i(int(floor((p.x + C.W * 0.5) / PAS)), int(floor((p.y + C.D * 0.5) / PAS)))


static func _centre_case(C, c: Vector2i) -> Vector2:
	return Vector2(-C.W * 0.5 + (c.x + 0.5) * PAS, -C.D * 0.5 + (c.y + 0.5) * PAS)


## La case libre la plus proche
static func _libre_pres(G: Dictionary, c: Vector2i) -> Vector2i:
	var g: Dictionary = G["grille"]
	if g.has(c):
		return c
	for r in range(1, 6):
		for dx in range(-r, r + 1):
			for dz in range(-r, r + 1):
				if absi(dx) == r or absi(dz) == r:
					var q := Vector2i(c.x + dx, c.y + dz)
					if g.has(q):
						return q
	return c


## Un chemin (repère de la pièce, x z) de a à b dans la grille (A*, huit voisins) ; [] s'il n'y en a pas
static func chemin(C, G: Dictionary, a: Vector2, b: Vector2) -> Array:
	var g: Dictionary = G["grille"]
	var ca: Vector2i = _libre_pres(G, _case(C, a))
	var cb: Vector2i = _libre_pres(G, _case(C, b))
	if not g.has(ca) or not g.has(cb):
		return []
	var ouverts: Array = [ca]
	var venu: Dictionary = {}
	var cout: Dictionary = {ca: 0.0}
	var n: int = 0
	while not ouverts.is_empty() and n < 3000:
		n += 1
		var bi: int = 0
		var bf: float = INF
		for i in range(ouverts.size()):
			var c: Vector2i = ouverts[i]
			var f: float = float(cout[c]) + Vector2(c - cb).length()
			if f < bf:
				bf = f
				bi = i
		var cur: Vector2i = ouverts.pop_at(bi)
		if cur == cb:
			var out: Array = [b]
			var k: Vector2i = cur
			while venu.has(k):
				k = venu[k]
				out.push_front(_centre_case(C, k))
			out[0] = a
			return _lisser(C, G, out)
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]:
			var q: Vector2i = cur + d
			if not g.has(q):
				continue
			if d.x != 0 and d.y != 0 and (not g.has(Vector2i(cur.x + d.x, cur.y)) or not g.has(Vector2i(cur.x, cur.y + d.y))):
				continue
			var nc: float = float(cout[cur]) + Vector2(d).length()
			if not cout.has(q) or nc < float(cout[q]):
				cout[q] = nc
				venu[q] = cur
				if not ouverts.has(q):
					ouverts.append(q)
	return []


## Moins de virages : on saute les points qu'on voit en ligne droite
static func _lisser(C, G: Dictionary, pts: Array) -> Array:
	if pts.size() <= 2:
		return pts
	var out: Array = [pts[0]]
	var i: int = 0
	while i < pts.size() - 1:
		var j: int = pts.size() - 1
		while j > i + 1 and not _droit(C, G, pts[i], pts[j]):
			j -= 1
		out.append(pts[j])
		i = j
	return out


static func _droit(C, G: Dictionary, a: Vector2, b: Vector2) -> bool:
	var n: int = int(ceil(a.distance_to(b) / (PAS * 0.5)))
	for k in range(n + 1):
		if not (G["grille"] as Dictionary).has(_case(C, a.lerp(b, float(k) / maxf(1.0, n)))):
			return false
	return true


# =================================================================== ceux qui vont et viennent

static func _marcheurs(M, C, plan: Dictionary, rng: RandomNumberGenerator) -> void:
	var G: Dictionary = _G(M)
	var n: int = clampi(int(C.W * C.D / 14.0), 1, 3)
	if C.nuit:
		n = maxi(1, n - 1)
	if C.met in ["a_louer", "ferme"]:
		n = 0
	# le trottoir, devant la porte : de quel côté peut-on marcher (rien ne gêne, à 1,5 m de la façade) ?
	var cotes: Array = []
	var esp: PhysicsDirectSpaceState3D = M.room.get_world_3d().direct_space_state
	var dehors: Vector3 = C.P(C.px, 0.0, -1.4)
	for s in [-1.0, 1.0]:
		var bout: Vector3 = dehors + C.dir(s, 0.0) * 5.0
		var q := PhysicsRayQueryParameters3D.create(dehors + Vector3.UP * 0.9, bout + Vector3.UP * 0.9)
		q.collision_mask = 1
		if esp.intersect_ray(q).is_empty():
			cotes.append(s)
	G["cotes"] = cotes
	for i in range(n):
		var f: Node = _personne(M, C, ROLES[rng.randi() % ROLES.size()], C.px, -1.4, 180.0, "marcher")
		f.lines = Textes.lignes_client(C.met, rng)
		var talk := func() -> void:
			if is_instance_valid(f) and not (f.lines as Array).is_empty():
				f.say(str(f.lines[rng.randi() % f.lines.size()]), 3.5)
		var it: Dictionary = M.talk_spot(f, talk)
		var npc0: Node3D = f.npc
		it["when"] = func() -> bool:
			return is_instance_valid(npc0) and npc0.visible
		var m := {"f": f, "etat": "attend", "t": rng.randf_range(1.0, 10.0) + i * 9.0, "pts": [], "i": 0, "v": rng.randf_range(0.95, 1.25), "it": it, "siege": -1}
		_cacher(f, true)
		(G["marcheurs"] as Array).append(m)


## Cacher (ou montrer) quelqu'un : son corps, ses collisions
static func _cacher(f: Node, cache: bool) -> void:
	var npc: Node3D = f.get("npc")
	if npc == null:
		return
	npc.visible = not cache
	f.process_mode = Node.PROCESS_MODE_DISABLED if cache else Node.PROCESS_MODE_INHERIT
	for k in npc.get_children():
		if k is PhysicsBody3D:
			for cs in k.get_children():
				if cs is CollisionShape3D:
					(cs as CollisionShape3D).set_deferred("disabled", cache)


## Un peu transparent (on le voit arriver de loin, ou partir) : 0 visible, 1 invisible
static func _fondu(f: Node, a: float) -> void:
	var npc: Node3D = f.get("npc")
	if npc == null:
		return
	for g in npc.find_children("*", "GeometryInstance3D", true, false):
		(g as GeometryInstance3D).transparency = a


## Ce que vient faire un client : une place libre au comptoir (on y mange), un rayon, la caisse
static func _but(M, C, G: Dictionary, m: Dictionary, rng: RandomNumberGenerator) -> Array:
	var plan: Dictionary = G["plan"]
	var sieges: Array = G["sieges"]
	if bool(plan["repas"]) or C.met in ["laverie", "coiffeur", "cybercafe", "pharmacie"]:
		var libres: Array = []
		for j in range(sieges.size()):
			if sieges[j]["pris"] == null and (bool((sieges[j]["s"] as Dictionary)["repas"]) or not bool(plan["repas"])):
				libres.append(j)
		if not libres.is_empty() and rng.randf() < 0.7:
			var j2: int = libres[rng.randi() % libres.size()]
			return ["siege", j2]
	var fl: Array = plan["flane"]
	if not fl.is_empty() and rng.randf() < 0.8:
		return ["flane", fl[rng.randi() % fl.size()]]
	var cs: Array = plan["caisse"]
	if not cs.is_empty():
		return ["caisse", cs]
	return ["flane", [C.W * 0.5, minf(C.D - 1.0, 2.0), 180.0, "debout"]]


static func _tick_marcheurs(M, C, G: Dictionary, delta: float) -> void:
	var rng: RandomNumberGenerator = C.rng
	var porte: Vector2 = Vector2(C.X(C.px), C.Z(0.0))
	var pres_porte: bool = false
	for m in G["marcheurs"]:
		var f: Node = m["f"]
		if not is_instance_valid(f) or f.get("npc") == null or not is_instance_valid(f.npc):
			continue
		var npc: Node3D = f.npc
		var etat: String = m["etat"]
		m["t"] = float(m["t"]) - delta
		# (quand on lui parle, il s'arrête)
		if f.get("talking") == true:
			continue
		match etat:
			"attend":
				if float(m["t"]) <= 0.0:
					_entre(M, C, G, m, rng)
			"va", "sort":
				var pts: Array = m["pts"]
				var i: int = m["i"]
				if i >= pts.size():
					if etat == "va":
						_arrive(M, C, G, m, rng)
					else:
						_cacher(f, true)
						_fondu(f, 0.0)
						m["etat"] = "attend"
						m["t"] = rng.randf_range(12.0, 35.0)
					continue
				var tg: Vector3 = pts[i]
				var p0: Vector3 = npc.global_position
				var dv := Vector3(tg.x - p0.x, 0.0, tg.z - p0.z)
				if dv.length() < 0.1:
					m["i"] = i + 1
					continue
				var st: float = minf(dv.length(), float(m["v"]) * delta)
				npc.global_position = Vector3(p0.x, tg.y, p0.z) + dv.normalized() * st
				f.face_dir = dv.normalized()
				npc.rotation.y = lerp_angle(npc.rotation.y, atan2(dv.x, dv.z), minf(1.0, delta * 8.0))
				# (dehors, loin de la porte : on apparaît, on s'efface)
				var dp: float = Vector2(npc.global_position.x, npc.global_position.z).distance_to(Vector2(C.P(C.px, 0.0, -1.4).x, C.P(C.px, 0.0, -1.4).z))
				_fondu(f, clampf((dp - 3.2) / 1.6, 0.0, 1.0))
			"fait":
				if float(m["t"]) <= 0.0:
					_repart(M, C, G, m, rng)
			"paie":
				if float(m["t"]) <= 0.0:
					var vd: Variant = G.get("vendeur", null)
					if vd != null and is_instance_valid(vd):
						vd.gesture("salut", 1.2)
					M.main.sfx("ramasse_pieces", npc.global_position, -14.0)
					_repart(M, C, G, m, rng, true)
		var it: Dictionary = m["it"]
		if not it.is_empty():
			it["pos"] = npc.global_position + Vector3.UP * 0.05
		if npc.visible:
			var lp: Vector3 = C.R.xf0.affine_inverse() * npc.global_position
			if Vector2(lp.x, lp.z).distance_to(porte) < 1.05:
				pres_porte = true
	G["porte_vise"] = 1.0 if pres_porte else 0.0


## Un client arrive : du bout du trottoir jusqu'à la porte, la porte, puis là où il va
static func _entre(M, C, G: Dictionary, m: Dictionary, rng: RandomNumberGenerator) -> void:
	var but: Array = _but(M, C, G, m, rng)
	var f: Node = m["f"]
	var cotes: Array = G.get("cotes", [])
	var dehors: Vector3 = C.P(C.px, 0.0, -1.4)
	var depart: Vector3 = dehors if cotes.is_empty() else dehors + C.dir(float(cotes[rng.randi() % cotes.size()]), 0.0) * rng.randf_range(4.2, 5.0)
	var cible: Vector2 = _cible(C, G, but)
	var pts: Array = [dehors, C.P(C.px, 0.0, -0.3), C.P(C.px, 0.0, 0.9)]
	var ch: Array = chemin(C, G, Vector2(C.X(C.px), C.Z(0.9)), cible)
	if ch.is_empty() and but[0] != "flane":
		but = ["flane", [C.px + 0.5, 1.6, 180.0, "debout"]]
		ch = chemin(C, G, Vector2(C.X(C.px), C.Z(0.9)), _cible(C, G, but))
	for p in ch.slice(1):
		pts.append(C.R.xf0 * Vector3((p as Vector2).x, 0.0, (p as Vector2).y))
	if but[0] == "siege":
		(G["sieges"][int(but[1])] as Dictionary)["pris"] = f
		m["siege"] = int(but[1])
	m["but"] = but
	m["pts"] = pts
	m["i"] = 0
	m["etat"] = "va"
	f.npc.global_position = depart
	f.set_pose("marcher", (dehors - depart).normalized() if depart.distance_to(dehors) > 0.1 else C.regard(180.0))
	_fondu(f, 1.0)
	_cacher(f, false)


static func _cible(C, G: Dictionary, but: Array) -> Vector2:
	match str(but[0]):
		"siege":
			var s: Dictionary = (G["sieges"][int(but[1])] as Dictionary)["s"]
			var p: Vector3 = Vector3(float(s["x"]), 0.0, float(s["z"]))
			var dv: Vector3 = Vector3(sin(deg_to_rad(float(s["a"]))), 0.0, -cos(deg_to_rad(float(s["a"]))))
			return Vector2(C.X(p.x + dv.x * 0.45), C.Z(p.z + dv.z * 0.45))
		"caisse":
			var c: Array = but[1]
			return Vector2(C.X(float(c[0])), C.Z(float(c[1])))
	var e: Array = but[1]
	return Vector2(C.X(float(e[0])), C.Z(float(e[1])))


## Arrivé : il s'assoit, il regarde le rayon, ou il paie
static func _arrive(M, C, G: Dictionary, m: Dictionary, rng: RandomNumberGenerator) -> void:
	var f: Node = m["f"]
	var but: Array = m["but"]
	match str(but[0]):
		"siege":
			var s: Dictionary = (G["sieges"][int(but[1])] as Dictionary)["s"]
			f.npc.global_position = C.P(float(s["x"]), float(s["h"]) - 0.45, float(s["z"]))
			f.set_pose("manger" if bool(s["repas"]) else ("lire" if C.met in ["laverie", "pharmacie", "coiffeur"] else "assis"), C.regard(float(s["a"])))
			m["etat"] = "fait"
			m["t"] = rng.randf_range(25.0, 55.0)
		"caisse":
			var c: Array = but[1]
			f.set_pose("comptoir", C.regard(float(c[2])))
			m["etat"] = "paie"
			m["t"] = rng.randf_range(2.5, 4.0)
		_:
			var e: Array = but[1]
			f.set_pose(str(e[3]) if str(e[3]) != "lire" or rng.randf() < 0.5 else "debout", C.regard(float(e[2])))
			m["etat"] = "fait"
			m["t"] = rng.randf_range(7.0, 18.0)


## Il repart : (par la caisse s'il y en a une, s'il n'est pas passé), la porte, le trottoir
static func _repart(M, C, G: Dictionary, m: Dictionary, rng: RandomNumberGenerator, a_paye: bool = false) -> void:
	var f: Node = m["f"]
	var plan: Dictionary = G["plan"]
	var npc: Node3D = f.npc
	var lp: Vector3 = C.R.xf0.affine_inverse() * npc.global_position
	if int(m["siege"]) >= 0:
		(G["sieges"][int(m["siege"])] as Dictionary)["pris"] = null
		var s: Dictionary = (G["sieges"][int(m["siege"])] as Dictionary)["s"]
		var dv: Vector3 = Vector3(sin(deg_to_rad(float(s["a"]))), 0.0, -cos(deg_to_rad(float(s["a"]))))
		npc.global_position = C.P(float(s["x"]) + dv.x * 0.45, 0.0, float(s["z"]) + dv.z * 0.45)
		lp = C.R.xf0.affine_inverse() * npc.global_position
		m["siege"] = -1
	var cs: Array = plan["caisse"]
	if not a_paye and not cs.is_empty() and str((m["but"] as Array)[0]) != "caisse" and rng.randf() < 0.75:
		var ch: Array = chemin(C, G, Vector2(lp.x, lp.z), Vector2(C.X(float(cs[0])), C.Z(float(cs[1]))))
		if not ch.is_empty():
			var pts0: Array = []
			for p in ch.slice(1):
				pts0.append(C.R.xf0 * Vector3((p as Vector2).x, 0.0, (p as Vector2).y))
			m["but"] = ["caisse", cs]
			m["pts"] = pts0
			m["i"] = 0
			m["etat"] = "va"
			f.set_pose("marcher")
			return
	var pts: Array = []
	for p2 in chemin(C, G, Vector2(lp.x, lp.z), Vector2(C.X(C.px), C.Z(0.9))).slice(1):
		pts.append(C.R.xf0 * Vector3((p2 as Vector2).x, 0.0, (p2 as Vector2).y))
	var dehors: Vector3 = C.P(C.px, 0.0, -1.4)
	pts.append(C.P(C.px, 0.0, -0.3))
	pts.append(dehors)
	var cotes: Array = G.get("cotes", [])
	if not cotes.is_empty():
		pts.append(dehors + C.dir(float(cotes[rng.randi() % cotes.size()]), 0.0) * rng.randf_range(4.2, 5.0))
	m["pts"] = pts
	m["i"] = 0
	m["etat"] = "sort"
	f.set_pose("marcher")


# =================================================================== s'asseoir

## Le joueur s'assoit sur le siège j (PC : le héros prend la pose ; VR : on se tient à la place, on peut
## s'asseoir pour de vrai)
static func asseoir(M, j: int) -> void:
	var G: Dictionary = _G(M)
	var C = G.get("C", null)
	if C == null or not (G["assis"] as Dictionary).is_empty():
		return
	var sg: Dictionary = G["sieges"][j]
	var s: Dictionary = sg["s"]
	var main: Node = M.main
	var hero: Node = main.get("hero_v28")
	var regard: Vector3 = C.regard(float(s["a"]))
	var vr: bool = main.get("xr_active") == true
	var A := {"j": j, "t": 0.0, "regard": regard, "vr": vr}
	if vr or hero == null:
		var at: Vector3 = C.P(float(s["x"]), 0.0, float(s["z"])) + regard * 0.12
		main.place_player_v35(at + Vector3.UP * 0.05, regard)
		A["pied"] = at
	else:
		var corps: CharacterBody3D = main.get("pc_body")
		var hh: float = _bassin(hero)
		var siege: Vector3 = C.P(float(s["x"]), float(s["h"]), float(s["z"]))
		var xf := Transform3D(Basis.looking_at(regard, Vector3.UP), siege + Vector3.UP * (0.37 + 0.1 - hh))
		A["xf"] = xf
		A["pied"] = corps.global_position if corps != null else siege
		A["racine"] = main.pc_root.global_position if main.get("pc_root") != null else siege
		hero.ride(xf)
	sg["pris"] = "joueur"
	G["assis"] = A
	var cmd: Dictionary = G["commande"]
	if not cmd.is_empty() and bool(s["repas"]):
		cmd["t"] = 0.0


## Se lever
static func lever(M, silence: bool = false) -> void:
	var G: Dictionary = _G(M)
	var A: Dictionary = G.get("assis", {})
	if A.is_empty():
		return
	var main: Node = M.main
	var hero: Node = main.get("hero_v28")
	if hero != null and str(hero.get("state")) == "bateau" and not bool(A["vr"]):
		hero.leave_ride()
	(G["sieges"][int(A["j"])] as Dictionary)["pris"] = null
	G["assis"] = {}
	if not silence and not bool(A["vr"]) and A.has("racine"):
		main.place_player_v35(A["racine"], A["regard"])


## La hauteur du bassin du héros dans la pose assise (pour le poser sur l'assise : ext_chateau, objets_ombrelac)
static func _bassin(hero: Node) -> float:
	var anim: AnimationPlayer = hero.get("anim")
	var skel: Skeleton3D = hero.get("skel")
	var vis: Node3D = hero.get("hero")
	if anim == null or skel == null or vis == null or not anim.has_animation("v28/sit") or not skel.is_inside_tree():
		return 0.45
	var a: Animation = anim.get_animation("v28/sit")
	for t in range(a.get_track_count()):
		if a.track_get_type(t) == Animation.TYPE_POSITION_3D and str(a.track_get_path(t)).ends_with(":Hips"):
			var v: Vector3 = a.position_track_interpolate(t, 0.0) * skel.motion_scale
			var h: float = (skel.global_transform * v).y - vis.global_position.y
			if h > 0.1 and h < 1.2:
				return h
	return 0.45


static func _jouable(M) -> bool:
	var main: Node = M.main
	for nom in ["game_menu", "inventory_v28", "dialogue_v31"]:
		var n: Variant = main.get(nom)
		if n != null and n.get("opened") == true:
			return false
	return not bool(M.busy)


static func _tick_assis(M, C, G: Dictionary, delta: float) -> void:
	var A: Dictionary = G["assis"]
	if A.is_empty():
		return
	var main: Node = M.main
	A["t"] = float(A["t"]) + delta
	if bool(A["vr"]):
		var p: Vector3 = main._player_pos_v27()
		if Vector2(p.x - (A["pied"] as Vector3).x, p.z - (A["pied"] as Vector3).z).length() > 0.9:
			lever(M, true)
		return
	var hero: Node = main.get("hero_v28")
	var corps: CharacterBody3D = main.get("pc_body")
	if hero == null or corps == null:
		lever(M, true)
		return
	if corps.global_position.distance_to(A["pied"]) > 2.5 or str(hero.get("state")) not in ["bateau", "sol", "air"]:
		lever(M, true)
		return
	var ax: Vector2 = hero._axis() if hero.has_method("_axis") else Vector2.ZERO
	if _jouable(M) and float(A["t"]) > 0.4 and (ax.length() > 0.3 or Input.is_key_pressed(KEY_SPACE)):
		lever(M)
		return
	corps.global_position = A["pied"]
	corps.velocity = Vector3.ZERO
	hero.ride(A["xf"])


# =================================================================== à manger, ici

## Ce qu'on peut commander pour manger (ou boire) sur place, et les services du métier : le menu
static func _menu(M, C, plan: Dictionary) -> Dictionary:
	var menu: Dictionary = Textes.menu(C.met, C.nom)
	var sv: Array = []
	if bool(plan["repas"]):
		for p in Textes.plats(C.met):
			var pl: Array = p
			var cb := func() -> void:
				commander(M, pl)
			var fmt: String = "Prendre ici : %s — %d pièces" if C.met in ["cafe", "bulles", "jus"] else "Manger ici : %s — %d pièces"
			sv.append({"label": fmt % [Textes.nom_objet(str(pl[0])), B._prix(M, int(pl[1]))], "cb": cb})
	for s in Textes.services(C.met):
		var se: Array = s
		var cb2 := func() -> void:
			service(M, str(se[0]), int(se[2]))
		sv.append({"label": ("%s — %d pièces" % [str(se[1]), B._prix(M, int(se[2]))]) if int(se[2]) > 0 else str(se[1]), "cb": cb2})
	menu["services"] = sv
	return menu


static func _payer(M, prix: int) -> bool:
	var inv: Node = M.main.get("inventory_v28")
	var p: int = B._prix(M, prix)
	if inv == null or int(inv.count("piece")) < p:
		return false
	inv.remove("piece", p)
	M.main.sfx("obole")
	return true


## On commande : on paie, on s'installe ; le plat arrive quand on est assis
static func commander(M, pl: Array) -> void:
	var G: Dictionary = _G(M)
	var f: Variant = G.get("vendeur", null)
	if not _payer(M, int(pl[1])):
		M.close_talk()
		if f != null and is_instance_valid(f):
			f.say(Textes.pas_assez(), 3.5)
		return
	G["commande"] = {"plat": str(pl[0]), "t": 0.0, "servi": false, "texte": str(pl[2]), "fin": str(pl[3]), "soin": int(pl[4])}
	M.close_talk()
	if f != null and is_instance_valid(f):
		f.say(Textes.installe_toi(), 3.5)
		f.gesture("salut", 1.2)
	if not (G["assis"] as Dictionary).is_empty():
		(G["commande"] as Dictionary)["t"] = 0.0
	else:
		M.say(Textes.choisis_place(), 4.0)


static func _tick_commande(M, C, G: Dictionary, delta: float) -> void:
	var cmd: Dictionary = G["commande"]
	var A: Dictionary = G["assis"]
	if cmd.is_empty() or A.is_empty():
		return
	var s: Dictionary = (G["sieges"][int(A["j"])] as Dictionary)["s"]
	if not bool(s["repas"]):
		return
	cmd["t"] = float(cmd["t"]) + delta
	if not bool(cmd["servi"]) and float(cmd["t"]) > 2.5:
		cmd["servi"] = true
		var inv: Node = M.main.get("inventory_v28")
		var tb: Vector3 = s["table"]
		if inv != null and tb != Vector3.INF and inv.has_method("make_model"):
			var mdl: Node3D = inv.make_model(str(cmd["plat"]))
			M.room.add_child(mdl)
			mdl.global_transform = Transform3D(C.R.xf0.basis * Basis(Vector3.UP, deg_to_rad(C.A(float(s["a"])) + 180.0)), C.P(tb.x, tb.y + 0.005, tb.z))
			(G["plats"] as Array).append(mdl)
		M.main.sfx("couvercle", C.P(float(s["x"]), 1.0, float(s["z"])), -6.0)
		M.say(str(cmd["texte"]), 6.0)
	elif bool(cmd["servi"]) and float(cmd["t"]) > 9.0:
		var hero: Node = M.main.get("hero_v28")
		if hero != null:
			if int(cmd["soin"]) >= 99 and hero.has_method("set_health"):
				hero.set_health(int(hero.HP_MAX))
			elif hero.has_method("heal"):
				hero.heal(int(cmd["soin"]))
		M.main.sfx("manger", null, -4.0)
		M.say(str(cmd["fin"]), 6.0)
		M.state()["repas250"] = int(M.state().get("repas250", 0)) + 1
		G["commande"] = {}


# =================================================================== les services

static func service(M, id: String, prix: int) -> void:
	var G: Dictionary = _G(M)
	var C = G.get("C", null)
	var f: Variant = G.get("vendeur", null)
	if prix > 0 and not _payer(M, prix):
		M.close_talk()
		if f != null and is_instance_valid(f):
			f.say(Textes.pas_assez(), 3.5)
		return
	M.close_talk()
	var r: Dictionary = Textes.service(id, C.rng if C != null else RandomNumberGenerator.new(), M.state())
	if f != null and is_instance_valid(f) and str(r.get("dit", "")) != "":
		f.say(str(r["dit"]), 4.0)
		f.gesture("salut", 1.2)
	match id:
		"soins":
			var hero: Node = M.main.get("hero_v28")
			if hero != null and hero.has_method("set_health"):
				hero.set_health(int(hero.HP_MAX))
			M.main.sfx("soin", null, -6.0)
		"lessive":
			G["service"] = {"id": id, "t": 0.0, "fin": 20.0}
			for a in C.anims:
				if str(a[1]) == "tourne":
					a[2] = float(a[2]) * 4.0
					break
		"coupe", "essayage", "karaoke":
			_fondu_service(M, C, G, id)
			return
		"poste":
			G["service"] = {"id": id, "t": 0.0, "fin": 25.0, "dit": 0}
		"partie":
			M.main.sfx("arcade", null, -6.0)
		"gouter":
			var hero2: Node = M.main.get("hero_v28")
			if hero2 != null and hero2.has_method("heal"):
				hero2.heal(1)
			M.main.sfx("manger", null, -8.0)
	if str(r.get("msg", "")) != "":
		M.say(str(r["msg"]), 7.0)


## Les services qui prennent un moment (une coupe, une cabine d'essayage, une chanson) : un fondu, puis le récit
static func _fondu_service(M, C, G: Dictionary, id: String) -> void:
	var dj: Node = M.main.get("donjon_v35")
	var r: Dictionary = Textes.service(id + "_fin", C.rng, M.state())
	if dj != null:
		await dj._fade_to(1.0, 0.4)
	if id == "karaoke":
		M.main.sfx("karaoke", null, -4.0)
		var cab: Dictionary = (G["plan"] as Dictionary).get("cabine", {})
		if not cab.is_empty():
			M.main.place_player_v35(C.P(float(cab["x"]), 0.05, float(cab["z"])), C.regard(float(cab["a"])))
	if M.room != null and is_instance_valid(M.room):
		await M.timer(0.8)
	if dj != null:
		await dj._fade_to(0.0, 0.5)
	M.say(str(r.get("msg", "")), 8.0)


static func _tick_service(M, C, G: Dictionary, delta: float) -> void:
	var sv: Dictionary = G["service"]
	if sv.is_empty():
		return
	sv["t"] = float(sv["t"]) + delta
	match str(sv["id"]):
		"lessive":
			if float(sv["t"]) > float(sv["fin"]):
				for a in C.anims:
					if str(a[1]) == "tourne" and float(a[2]) > 8.0:
						a[2] = float(a[2]) / 4.0
						break
				M.main.sfx("bip", null, -8.0)
				M.say(str(Textes.service("lessive_fin", C.rng, M.state()).get("msg", "")), 6.0)
				G["service"] = {}
		"poste":
			var n: int = int(sv["dit"])
			if float(sv["t"]) > 3.0 + n * 7.0 and n < 3:
				sv["dit"] = n + 1
				M.say(Textes.reseau(C.rng), 6.5)
			if n >= 3:
				G["service"] = {}


# =================================================================== ce qui bouge

static func _assiettes(M, C, plan: Dictionary) -> void:
	var G: Dictionary = _G(M)
	var t: Array = plan["tapis"]
	var per: float = 2.0 * ((float(t[2]) - float(t[0])) + (float(t[3]) - float(t[1])))
	var n: int = int(per / 0.45)
	var couleurs: Array = [Color(0.95, 0.95, 0.95), Color(0.85, 0.2, 0.2), Color(0.95, 0.75, 0.2), Color(0.2, 0.45, 0.85)]
	for i in range(n):
		var g := Node3D.new()
		M.room.add_child(g)
		var pl := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.09
		cm.bottom_radius = 0.07
		cm.height = 0.018
		cm.radial_segments = 14
		pl.mesh = cm
		pl.material_override = C.R.mat(Mb.mc(C, "assiette%d_250" % (i % 4), couleurs[i % 4], 0.25))
		g.add_child(pl)
		if i % 3 != 2:
			for k in range(2):
				var su := MeshInstance3D.new()
				var bm := BoxMesh.new()
				bm.size = Vector3(0.05, 0.035, 0.08)
				su.mesh = bm
				su.material_override = C.R.mat("blanc250")
				su.position = Vector3(-0.03 + k * 0.06, 0.025, 0)
				g.add_child(su)
				var ps := MeshInstance3D.new()
				var bm2 := BoxMesh.new()
				bm2.size = Vector3(0.052, 0.012, 0.082)
				ps.mesh = bm2
				ps.material_override = C.R.mat(["poisson_rose250", "prod1_250", "prod0_250"][(i + k) % 3]) if C.R.mat("poisson_rose250") != null else C.R.mat("prod1_250")
				ps.position = Vector3(-0.03 + k * 0.06, 0.047, 0)
				g.add_child(ps)
		(G["assiettes"] as Array).append([g, float(i) * per / n])
	G["tapis"] = [t, per]


static func _pos_tapis(C, t: Array, u: float) -> Vector3:
	var x0: float = t[0]
	var z0: float = t[1]
	var x1: float = t[2]
	var z1: float = t[3]
	var lx: float = x1 - x0
	var lz: float = z1 - z0
	u = fposmod(u, 2.0 * (lx + lz))
	var x: float
	var z: float
	if u < lx:
		x = x0 + u
		z = z0
	elif u < lx + lz:
		x = x1
		z = z0 + (u - lx)
	elif u < 2.0 * lx + lz:
		x = x1 - (u - lx - lz)
		z = z1
	else:
		x = x0
		z = z1 - (u - 2.0 * lx - lz)
	return C.P(x, 0.975, z)


static func tick(M, delta: float) -> void:
	var G: Dictionary = _G(M)
	var C = G.get("C", null)
	if C == null:
		return
	G["t"] = float(G["t"]) + delta
	var t: float = G["t"]
	_tick_marcheurs(M, C, G, delta)
	_tick_assis(M, C, G, delta)
	_tick_commande(M, C, G, delta)
	_tick_service(M, C, G, delta)
	# la porte : elle s'ouvre quand quelqu'un passe
	var pn: Node3D = C.porte_noeud
	if pn != null and is_instance_valid(pn):
		var cible: float = float(G.get("porte_vise", 0.0))
		var o: float = move_toward(float(G["porte"]), cible, delta * 2.2)
		if o > 0.02 and float(G["porte"]) <= 0.02:
			M.main.sfx("clochette", pn.global_position, -12.0)
		G["porte"] = o
		pn.rotation.y = float(pn.get_meta("sens", 1.0)) * deg_to_rad(78.0) * smoothstep(0.0, 1.0, o)
	# les hublots qui tournent, la vapeur, les horloges, les étincelles, la boule à facettes
	for a in C.anims:
		match str(a[1]):
			"tourne":
				var n: Variant = a[0]
				if n is Node3D and is_instance_valid(n):
					(n as Node3D).rotate_object_local(Vector3.UP, float(a[2]) * delta)
	# les assiettes du tapis roulant
	if G.has("tapis"):
		var tp: Array = G["tapis"]
		for e in G["assiettes"]:
			var g: Node3D = e[0]
			if is_instance_valid(g):
				g.global_position = _pos_tapis(C, tp[0], float(e[1]) + t * 0.22)


static func fin(M) -> void:
	var G: Dictionary = _G(M)
	if not (G.get("assis", {}) as Dictionary).is_empty():
		lever(M, true)
