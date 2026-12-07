extends Node3D
## V251 : la circulation de Néopolis. Des voitures flottantes (neo/voitures_v251) roulent au ras des rues,
## à droite, d'un carrefour à l'autre : elles s'arrêtent au feu rouge (le même que celui qu'on voit : les
## lentilles des feux suivent l'horloge tenue ici), gardent leurs distances, tournent aux carrefours (à
## gauche, elles laissent passer ceux d'en face), freinent devant les piétons, devant le joueur (et
## klaxonnent s'il reste planté là), devant la Néo-Auto qu'il conduit. Le Boulevard des Néons est piéton
## autour de la piste de Kira (entre les carrefours z = 60 et z = 120) : on n'y passe pas, des bornes le
## ferment ; les voitures tournent avant.
## Seulement autour du joueur (RAYON) : une voiture qui s'éloigne trop s'efface, une autre apparaît plus
## loin, hors de la vue. Toutes sont dessinées ensemble (un MultiMesh par modèle) ; chacune a sa boîte de
## collision (on ne les traverse pas, la Néo-Auto non plus).
## Repère : celui du monde ; la ville : IleScript (une rue tous les PAS mètres, de -3 à 3).

const IleScript = preload("res://scripts/ile_neo_v94.gd")
const V = preload("res://scripts/neo/voitures_v251.gd")
const Kit = preload("res://scripts/neo_kit_v94.gd")
const LOURD_V240 := preload("res://scripts/lourd_v240.gd")

const MODELES_CIRC := ["citadine", "berline", "sportive", "utilitaire", "taxi"]
const POIDS := [0.31, 0.3, 0.1, 0.13, 0.16]
const RAYON := 115.0
const V_VILLE := 13.9               # m/s (50 km/h)
const V_GRAND := 16.7               # le Boulevard, la rue z = 0, le tour de ville (60 km/h)
const V_VIRAGE := 6.5
const A_MAX := 2.4                  # accélération confortable (m/s²)
const B_CONF := 3.2                 # freinage confortable
const S0 := 2.4                     # l'écart à l'arrêt (pare-chocs à pare-chocs)
const T_SUIVI := 1.2                # le temps d'écart en roulant
## La zone piétonne du Boulevard (repère île) : x de -6 à 6, z de PIETON_Z0 à PIETON_Z1
const PIETON_Z0 := 72.0
const PIETON_Z1 := 108.0

var main: Node
var N: Node3D
var noeuds: Dictionary = {}          # Vector2i -> Vector3 (le centre du carrefour, monde)
var aretes: Array = []               # les voies : {a, b, ns, d, r, p0, p1, long, lim}
var sorties: Dictionary = {}         # Vector2i -> [voies qui partent de ce carrefour]
var _vias: Dictionary = {}           # (voie d'arrivée, voie de départ) -> {pts, long, sorte}
var voitures: Array = []
var _par_arete: Dictionary = {}      # voie -> [voitures dessus]
var _mm: Dictionary = {}             # modèle -> MultiMesh
var _corps: Array = []               # les boîtes de collision (une par place)
var _rng := RandomNumberGenerator.new()
var feux_t: float = 0.0
var nb_max: int = 40
var _obst: Array = []                # [position, rayon, ce que c'est] : piétons, joueur, Néo-Auto
var _obst_t: float = 0.0
var _son_t: float = 0.0
var _nuit_vue: float = -1.0
var actif: bool = false
var arrets_rouge: int = 0            # (essais) combien de fois une voiture s'est arrêtée au rouge
var klaxons: int = 0
var apparues: int = 0


func setup(main_node: Node, neo: Node3D) -> void:
	main = main_node
	N = neo
	name = "Neo_circulation_v251"
	_rng.seed = 251251
	nb_max = 26 if main.get("xr_active") == true else 40
	_graphe()
	_rendu()
	_bornes_pietonnes()


# =================================================================== le graphe des rues

## Le centre d'un carrefour (monde)
func centre(k: Vector2i) -> Vector3:
	return noeuds[k]


func _graphe() -> void:
	for kx in range(-3, 4):
		for kz in range(-3, 4):
			var w: Vector3 = N._ground(kx * IleScript.PAS, kz * IleScript.PAS)
			noeuds[Vector2i(kx, kz)] = w
			sorties[Vector2i(kx, kz)] = []
	for k in range(-3, 4):
		for m in range(-3, 3):
			# la rue nord-sud x = k : de m à m + 1 et retour ; le Boulevard est piéton entre z = 60 et z = 120
			if not (k == 0 and m == 1):
				_voie(Vector2i(k, m), Vector2i(k, m + 1), true)
				_voie(Vector2i(k, m + 1), Vector2i(k, m), true)
			# la rue est-ouest z = k
			_voie(Vector2i(m, k), Vector2i(m + 1, k), false)
			_voie(Vector2i(m + 1, k), Vector2i(m, k), false)


## Une voie : de la ligne d'arrêt du carrefour a (côté sortie) à celle du carrefour b, à droite de la rue
func _voie(a: Vector2i, b: Vector2i, ns: bool) -> void:
	var ca: Vector3 = noeuds[a]
	var cb: Vector3 = noeuds[b]
	var d: Vector3 = Vector3(cb.x - ca.x, 0.0, cb.z - ca.z).normalized()
	var r := Vector3(-d.z, 0.0, d.x)
	var ligne: int = a.x if ns else a.y
	var demi: float = IleScript.largeur(ligne).x
	var voie: float = demi * 0.5
	# (la ligne d'arrêt : juste avant le passage piéton de la rue qu'on croise)
	var sa: float = IleScript.largeur(a.y if ns else a.x).y + 4.3
	var sb: float = IleScript.largeur(b.y if ns else b.x).y + 4.3
	var p0: Vector3 = ca + d * sa + r * voie
	var p1: Vector3 = cb - d * sb + r * voie
	var grand: bool = demi > 5.0 or absi(ligne) == 3
	var e := {"a": a, "b": b, "ns": ns, "d": d, "r": r, "p0": p0, "p1": p1, "long": p0.distance_to(p1), "lim": V_GRAND if grand else V_VILLE, "id": aretes.size()}
	aretes.append(e)
	(sorties[a] as Array).append(e["id"])
	_par_arete[e["id"]] = []


## Le trajet dans un carrefour, d'une voie à la suivante (une courbe de Bézier, ou tout droit)
func via(ei: int, eo: int) -> Dictionary:
	var cle: int = ei * 1000 + eo
	if _vias.has(cle):
		return _vias[cle]
	var a: Dictionary = aretes[ei]
	var b: Dictionary = aretes[eo]
	var p0: Vector3 = a["p1"]
	var p3: Vector3 = b["p0"]
	var d0: Vector3 = a["d"]
	var d1: Vector3 = b["d"]
	var tourne: float = d0.x * d1.z - d0.z * d1.x
	var sorte: String = "droit" if absf(tourne) < 0.5 else ("droite" if tourne > 0.0 else "gauche")
	var pts := PackedVector3Array()
	var n: int = 2 if sorte == "droit" else 10
	var ctrl: Vector3 = p0 + d0 * (p3 - p0).dot(d0)
	for i in range(n + 1):
		var t: float = float(i) / n
		if sorte == "droit":
			pts.append(p0.lerp(p3, t))
		else:
			pts.append(p0 * (1.0 - t) * (1.0 - t) + ctrl * 2.0 * t * (1.0 - t) + p3 * t * t)
	var lg: float = 0.0
	for i2 in range(1, pts.size()):
		lg += pts[i2 - 1].distance_to(pts[i2])
	var v := {"pts": pts, "long": lg, "sorte": sorte, "ei": ei, "eo": eo}
	_vias[cle] = v
	return v


## Un point d'un trajet (à la distance t depuis le début) et sa direction
static func sur_via(v: Dictionary, t: float) -> Array:
	var pts: PackedVector3Array = v["pts"]
	var reste: float = clampf(t, 0.0, float(v["long"]))
	for i in range(1, pts.size()):
		var lg: float = pts[i - 1].distance_to(pts[i])
		if reste <= lg or i == pts.size() - 1:
			var dir: Vector3 = (pts[i] - pts[i - 1]).normalized()
			return [pts[i - 1] + dir * minf(reste, lg), dir]
		reste -= lg
	return [pts[pts.size() - 1], Vector3.FORWARD]


## La voie suivante, au carrefour b : tout droit une fois sur deux, sinon à droite ou à gauche (jamais demi-tour)
func _choisir(e: Dictionary) -> int:
	var choix: Array = []
	var poids: Array = []
	var d: Vector3 = e["d"]
	for eo in sorties[e["b"]]:
		var o: Dictionary = aretes[eo]
		if o["b"] == e["a"]:
			continue
		var tourne: float = d.x * (o["d"] as Vector3).z - d.z * (o["d"] as Vector3).x
		choix.append(eo)
		poids.append(0.5 if absf(tourne) < 0.5 else 0.25)
	if choix.is_empty():
		for eo2 in sorties[e["b"]]:
			choix.append(eo2)
			poids.append(1.0)
	var tot: float = 0.0
	for w in poids:
		tot += float(w)
	var x: float = _rng.randf() * tot
	for i in range(choix.size()):
		x -= float(poids[i])
		if x <= 0.0:
			return int(choix[i])
	return int(choix[choix.size() - 1])


# =================================================================== le dessin

func _rendu() -> void:
	var mats: Dictionary = V.materiaux()
	for nom in MODELES_CIRC:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = V.maillage(nom)
		mm.instance_count = nb_max
		mm.visible_instance_count = 0
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Circulation_" + nom
		mmi.multimesh = mm
		# (une matière par surface : on les pose sur le maillage partagé de la circulation)
		for i2 in range(V.SURF.size()):
			mm.mesh.surface_set_material(i2, mats[V.SURF[i2]])
		mm.custom_aabb = AABB(Vector3(IleScript.CENTER.x - 260.0, -5.0, IleScript.CENTER.z - 260.0), Vector3(520.0, 30.0, 520.0))
		add_child(mmi)
		mmi.global_transform = Transform3D.IDENTITY
		_mm[nom] = mm
	# les boîtes de collision : une par place
	for i3 in range(nb_max):
		var b := AnimatableBody3D.new()
		b.name = "Voiture_corps_%d" % i3
		b.sync_to_physics = false
		b.collision_layer = 1
		b.collision_mask = 0
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = Vector3(1.8, 1.3, 4.4)
		cs.shape = sh
		cs.disabled = true
		b.add_child(cs)
		add_child(b)
		b.global_position = Vector3(0, -400.0 - i3, 0)
		_corps.append(b)


## Les bornes qui ferment le Boulevard piéton (des deux côtés de la piste de Kira), et leur collision
func _bornes_pietonnes() -> void:
	var b := Kit.Batch.new()
	for z in [PIETON_Z0, PIETON_Z1]:
		for i in range(9):
			var x: float = -6.0 + 0.75 + i * 1.3
			var at: Vector3 = N._ground(x, z)
			b.cyl_at("metal_noir", at, 0.12, 0.11, 0.95, 12)
			b.cyl_at("neon_cyan", at + Vector3.UP * 0.82, 0.115, 0.115, 0.05, 12)
			b.cyl_at("metal", at + Vector3.UP * 0.95, 0.11, 0.07, 0.05, 12)
			N._col(Transform3D(Basis(), at + Vector3.UP * 0.5), Vector3(0.26, 1.0, 0.26))
	b.commit(N, "Neo_bornes_pietonnes_v251")


# =================================================================== la vie

func _process(delta: float) -> void:
	var t240: int = LOURD_V240.t0()
	_corps_process(delta)
	LOURD_V240.note("circulation_v251", t240)


## La ville est-elle là (le joueur y est, ou tout près) ?
func _ville_active() -> bool:
	if main == null or main.get("game_started") != true:
		return false
	var p: Vector3 = main._player_pos_v27()
	return Vector2(p.x - IleScript.CENTER.x, p.z - IleScript.CENTER.z).length() < 330.0 and absf(p.y - IleScript.Y0) < 60.0


func _corps_process(delta: float) -> void:
	# l'horloge des feux (les lentilles suivent)
	feux_t = fmod(feux_t + delta, 30.0)
	Kit.feux_horloge(feux_t)
	var nuit: float = float(N.get("night"))
	if absf(nuit - _nuit_vue) > 0.01:
		_nuit_vue = nuit
		V.nuit(nuit)
	var a: bool = _ville_active()
	if a != actif:
		actif = a
		if not actif:
			for c in voitures.duplicate():
				_retirer(c)
		else:
			_remplir(true)
	if not actif:
		return
	_obst_t -= delta
	if _obst_t <= 0.0:
		_obst_t = 0.2
		_obstacles()
	avancer(delta)
	_remplir(false)
	_dessiner()
	_sons(delta)


## Les piétons et le joueur, près des voitures (revus cinq fois par seconde)
func _obstacles() -> void:
	_obst.clear()
	var p: Vector3 = main._player_pos_v27()
	# la Néo-Auto (qu'on la conduise ou qu'on l'ait laissée là), sinon le joueur à pied
	var na: Node = N.get("neo_auto_v251")
	var voiture: Variant = na.get("auto") if na != null else null
	var en_auto: bool = na != null and bool(na.get("conduit"))
	if voiture is Node3D and is_instance_valid(voiture):
		_obst.append([(voiture as Node3D).global_position, 2.4, "auto"])
	if not en_auto:
		_obst.append([p, 0.6, "joueur"])
	var ville: Node = N.get("ville")
	if ville != null:
		for h in ville.get("habitants"):
			if is_instance_valid(h) and (h as Node3D).is_visible_in_tree():
				var hp: Vector3 = (h as Node3D).global_position
				if hp.distance_to(p) < RAYON + 20.0:
					_obst.append([hp, 0.5, "pieton"])


## Remplir la ville autour du joueur (au départ : partout ; ensuite : loin, hors de la vue)
func _remplir(partout: bool) -> void:
	var p: Vector3 = main._player_pos_v27()
	var essais: int = 30 if partout else 3
	var cam: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	while voitures.size() < nb_max and essais > 0:
		essais -= 1
		var e: Dictionary = aretes[_rng.randi() % aretes.size()]
		var s: float = _rng.randf_range(4.0, float(e["long"]) - 2.0)
		var pos: Vector3 = (e["p0"] as Vector3) + (e["d"] as Vector3) * s
		var dist: float = pos.distance_to(p)
		if dist > RAYON - 5.0 or dist < (30.0 if partout else 70.0):
			continue
		# (pas sous les yeux du joueur : une voiture ne surgit pas du néant)
		if not partout and cam != null and dist < 125.0:
			var vers: Vector3 = (pos - cam.global_position).normalized()
			if vers.dot(-cam.global_transform.basis.z) > 0.25:
				continue
		var libre: bool = true
		for c in _par_arete[e["id"]]:
			if absf(float(c["s"]) - s) < 14.0:
				libre = false
				break
		if not libre:
			continue
		_ajouter(e, s)


func _ajouter(e: Dictionary, s: float) -> Dictionary:
	var x: float = _rng.randf()
	var mi: int = 0
	for i in range(POIDS.size()):
		x -= float(POIDS[i])
		if x <= 0.0:
			mi = i
			break
	var nom: String = MODELES_CIRC[mi]
	var coul: Color = V.JAUNE_TAXI if nom == "taxi" else (V.COULEURS[_rng.randi() % V.COULEURS.size()] as Color)
	var c := {"nom": nom, "L": V.longueur(nom), "W": V.largeur(nom), "e": int(e["id"]), "s": s, "v": float(e["lim"]) * 0.7,
		"etat": "voie", "via": {}, "t": 0.0, "suiv": -1, "coul": coul, "frein": 0.0, "bloque": 0.0, "corps": -1, "bob": _rng.randf_range(0.0, TAU),
		"vmax": float(e["lim"]) * _rng.randf_range(0.88, 1.04), "rouge_vu": false}
	voitures.append(c)
	(_par_arete[c["e"]] as Array).append(c)
	for i2 in range(_corps.size()):
		var pris: bool = false
		for c2 in voitures:
			if int(c2["corps"]) == i2:
				pris = true
				break
		if not pris:
			c["corps"] = i2
			var cs: CollisionShape3D = (_corps[i2] as Node).get_child(0)
			(cs.shape as BoxShape3D).size = Vector3(float(c["W"]) * 0.95, 1.3 if nom != "utilitaire" else 2.2, float(c["L"]) * 0.97)
			cs.disabled = false
			break
	apparues += 1
	return c


func _retirer(c: Dictionary) -> void:
	voitures.erase(c)
	if str(c["etat"]) == "voie":
		(_par_arete[c["e"]] as Array).erase(c)
	if int(c["corps"]) >= 0:
		var b: AnimatableBody3D = _corps[int(c["corps"])]
		(b.get_child(0) as CollisionShape3D).disabled = true
		b.global_position = Vector3(0, -400.0 - int(c["corps"]), 0)


## Où est la voiture : l'avant (le pare-chocs) et sa direction
func avant_de(c: Dictionary) -> Array:
	if str(c["etat"]) == "voie":
		var e: Dictionary = aretes[c["e"]]
		return [(e["p0"] as Vector3) + (e["d"] as Vector3) * float(c["s"]), e["d"]]
	return sur_via(c["via"], float(c["t"]))


## Peut-on entrer dans le carrefour (au bout de la voie de c) ?
func _peut_entrer(c: Dictionary, e: Dictionary) -> bool:
	var f: int = Kit.feu(bool(e["ns"]), feux_t)
	if f == 0:
		return false
	if f == 1:
		# orange : on ne passe que si l'on ne peut plus s'arrêter
		var reste: float = float(e["long"]) - float(c["s"])
		if reste > float(c["v"]) * float(c["v"]) / (2.0 * B_CONF) - 1.0:
			return false
	if int(c["suiv"]) < 0:
		c["suiv"] = _choisir(e)
	var v: Dictionary = via(int(c["e"]), int(c["suiv"]))
	# la voie de sortie a de la place
	for c2 in _par_arete[c["suiv"]]:
		if float(c2["s"]) < float(c2["L"]) + 3.0:
			return false
	for c3 in voitures:
		if str(c3["etat"]) == "virage" and int((c3["via"] as Dictionary)["eo"]) == int(c["suiv"]) and float(c3["t"]) < float((c3["via"] as Dictionary)["long"]) * 0.6:
			return false
	# à gauche : laisser passer ceux d'en face (qui arrivent, ou qui sont déjà dans le carrefour)
	if str(v["sorte"]) == "gauche":
		var dface: Vector3 = -(e["d"] as Vector3)
		for c4 in voitures:
			if is_same(c4, c):
				continue
			if str(c4["etat"]) == "voie":
				var e4: Dictionary = aretes[c4["e"]]
				if e4["b"] == e["b"] and (e4["d"] as Vector3).dot(dface) > 0.9 and float(e4["long"]) - float(c4["s"]) < 32.0 and float(c4["v"]) > 1.0:
					return false
			elif str(c4["etat"]) == "virage":
				var e5: Dictionary = aretes[(c4["via"] as Dictionary)["ei"]]
				if e5["b"] == e["b"] and (e5["d"] as Vector3).dot(dface) > 0.9:
					return false
	return true


## Le meneur de c : [écart (m, de son avant à l'arrière du meneur), vitesse du meneur] ; [INF, 0] s'il n'y en a pas
func _meneur(c: Dictionary) -> Array:
	var gap: float = INF
	var vl: float = 0.0
	if str(c["etat"]) == "voie":
		var e: Dictionary = aretes[c["e"]]
		for c2 in _par_arete[c["e"]]:
			if is_same(c2, c):
				continue
			var ds: float = float(c2["s"]) - float(c2["L"]) - float(c["s"])
			if float(c2["s"]) > float(c["s"]) and ds < gap:
				gap = ds
				vl = c2["v"]
		var reste: float = float(e["long"]) - float(c["s"])
		if gap == INF and reste < 60.0:
			# devant : ceux qui sont dans le carrefour en venant de cette voie, puis la voie suivante
			for c3 in voitures:
				if str(c3["etat"]) == "virage" and int((c3["via"] as Dictionary)["ei"]) == int(c["e"]):
					var ds3: float = reste + float(c3["t"]) - float(c3["L"])
					if ds3 < gap:
						gap = ds3
						vl = c3["v"]
		return [gap, vl]
	# dans un virage : ceux qui sont devant sur le même trajet, puis la voie de sortie
	var v: Dictionary = c["via"]
	for c4 in voitures:
		if is_same(c4, c):
			continue
		if str(c4["etat"]) == "virage" and int((c4["via"] as Dictionary)["ei"]) == int(v["ei"]) and int((c4["via"] as Dictionary)["eo"]) == int(v["eo"]) and float(c4["t"]) > float(c["t"]):
			var ds4: float = float(c4["t"]) - float(c4["L"]) - float(c["t"])
			if ds4 < gap:
				gap = ds4
				vl = c4["v"]
	var reste2: float = float(v["long"]) - float(c["t"])
	for c5 in _par_arete[v["eo"]]:
		var ds5: float = reste2 + float(c5["s"]) - float(c5["L"])
		if ds5 < gap:
			gap = ds5
			vl = c5["v"]
	return [gap, vl]


## Un piéton (le joueur, la Néo-Auto) dans le couloir devant : l'écart jusqu'à lui (INF sinon)
func _obstacle_devant(c: Dictionary) -> Array:
	var av: Array = avant_de(c)
	var f: Vector3 = av[0]
	var d: Vector3 = av[1]
	var r := Vector3(-d.z, 0.0, d.x)
	var gap: float = INF
	var quoi: String = ""
	var portee: float = 6.0 + float(c["v"]) * 2.2
	for o in _obst:
		var op: Vector3 = o[0]
		var dl: Vector3 = op - f
		var le_long: float = dl.dot(d)
		var cote: float = absf(dl.dot(r))
		if le_long > -1.0 and le_long < portee and cote < float(c["W"]) * 0.5 + float(o[1]) + 0.5 and absf(dl.y) < 3.0:
			var g: float = le_long - float(o[1])
			if g < gap:
				gap = g
				quoi = o[2]
	return [gap, quoi]


## Les voitures avancent d'un pas de temps (aussi pour les essais)
func avancer(delta: float) -> void:
	if delta <= 0.0:
		return
	for c in voitures.duplicate():
		var etat: String = c["etat"]
		var v: float = c["v"]
		var vmax: float = c["vmax"]
		var m: Array = _meneur(c)
		var gap: float = m[0]
		var vl: float = m[1]
		# le carrefour : peut-on y entrer ? sinon, la ligne d'arrêt est un meneur à l'arrêt
		if etat == "voie":
			var e: Dictionary = aretes[c["e"]]
			var reste: float = float(e["long"]) - float(c["s"])
			if reste < 70.0:
				if int(c["suiv"]) < 0:
					c["suiv"] = _choisir(e)
				var sorte: String = str(via(int(c["e"]), int(c["suiv"]))["sorte"])
				if sorte != "droit":
					vmax = minf(vmax, lerpf(V_VIRAGE, vmax, clampf((reste - 8.0) / 45.0, 0.0, 1.0)))
				if not _peut_entrer(c, e):
					if reste < gap:
						gap = maxf(reste - 0.3, 0.0)
						vl = 0.0
					if not bool(c["rouge_vu"]) and Kit.feu(bool(e["ns"]), feux_t) == 0 and reste < 4.0 and v < 0.3:
						c["rouge_vu"] = true
						arrets_rouge += 1
		else:
			vmax = minf(vmax, V_VIRAGE if str((c["via"] as Dictionary)["sorte"]) != "droit" else vmax)
		# un piéton, le joueur, la Néo-Auto devant
		var ob: Array = _obstacle_devant(c)
		if float(ob[0]) < gap:
			gap = maxf(float(ob[0]) - 0.6, 0.0)
			vl = 0.0
		# (planté devant : on klaxonne, poliment)
		if float(ob[0]) < 8.0 and str(ob[1]) in ["joueur", "auto"] and v < 0.5:
			c["bloque"] = float(c["bloque"]) + delta
			if float(c["bloque"]) > 3.0:
				c["bloque"] = -6.0
				klaxons += 1
				if main != null:
					main.sfx("klaxon_neo", (avant_de(c)[0] as Vector3), -10.0)
		elif float(c["bloque"]) > 0.0:
			c["bloque"] = 0.0
		# le modèle du conducteur prudent (accélérer, suivre, freiner)
		var sstar: float = S0 + maxf(0.0, v * T_SUIVI + v * (v - vl) / (2.0 * sqrt(A_MAX * B_CONF)))
		var acc: float = A_MAX * (1.0 - pow(v / maxf(vmax, 0.1), 4.0))
		if gap < 200.0:
			acc -= A_MAX * pow(sstar / maxf(gap, 0.05), 2.0)
		acc = clampf(acc, -9.0, A_MAX)
		v = maxf(0.0, v + acc * delta)
		var pas: float = v * delta
		if gap < 0.2 or pas > gap:
			pas = maxf(minf(pas, gap), 0.0)
			if gap < 0.2:
				v = 0.0
		c["v"] = v
		c["frein"] = clampf(-acc / 3.0, 0.0, 1.0) if v > 0.3 else 1.0
		if v > 1.0:
			c["rouge_vu"] = false
		if etat == "voie":
			c["s"] = float(c["s"]) + pas
			var e2: Dictionary = aretes[c["e"]]
			if float(c["s"]) >= float(e2["long"]):
				if int(c["suiv"]) < 0:
					c["suiv"] = _choisir(e2)
				(_par_arete[c["e"]] as Array).erase(c)
				c["etat"] = "virage"
				c["via"] = via(int(c["e"]), int(c["suiv"]))
				c["t"] = float(c["s"]) - float(e2["long"])
		else:
			c["t"] = float(c["t"]) + pas
			var vv: Dictionary = c["via"]
			if float(c["t"]) >= float(vv["long"]):
				c["etat"] = "voie"
				c["e"] = int(vv["eo"])
				c["s"] = float(c["t"]) - float(vv["long"])
				c["suiv"] = -1
				c["via"] = {}
				(_par_arete[c["e"]] as Array).append(c)
		# trop loin du joueur : elle s'efface
		var pj: Vector3 = main._player_pos_v27() if main != null else Vector3.ZERO
		if (avant_de(c)[0] as Vector3).distance_to(pj) > RAYON + 20.0:
			_retirer(c)


## La transformation d'une voiture (au milieu de sa longueur, au sol ; elle se balance un peu sur son coussin)
func xf_de(c: Dictionary) -> Transform3D:
	var av: Array = avant_de(c)
	var d: Vector3 = av[1]
	var centre_v: Vector3 = (av[0] as Vector3) - d * float(c["L"]) * 0.5
	var y: float = float(N.ile.height(centre_v.x, centre_v.z)) if N != null and N.ile != null else centre_v.y
	var tt: float = Time.get_ticks_msec() / 1000.0
	var bob: float = sin(tt * 2.3 + float(c["bob"])) * 0.018
	var bs := Basis(Vector3.UP, atan2(-d.x, -d.z))
	# (elle penche un peu au freinage, et dans les virages)
	var tangage: float = -float(c["frein"]) * 0.025 if float(c["v"]) > 0.3 else 0.0
	var roulis: float = 0.0
	if str(c["etat"]) == "virage" and str((c["via"] as Dictionary)["sorte"]) != "droit":
		roulis = (0.04 if str((c["via"] as Dictionary)["sorte"]) == "gauche" else -0.04) * clampf(float(c["v"]) / 8.0, 0.0, 1.0)
	bs = bs * Basis(Vector3.RIGHT, tangage) * Basis(Vector3.FORWARD, roulis)
	return Transform3D(bs, Vector3(centre_v.x, y + bob, centre_v.z))


func _dessiner() -> void:
	var n: Dictionary = {}
	for nom in MODELES_CIRC:
		n[nom] = 0
	for c in voitures:
		var nom2: String = c["nom"]
		var mm: MultiMesh = _mm[nom2]
		var i: int = n[nom2]
		if i >= mm.instance_count:
			continue
		var xf: Transform3D = xf_de(c)
		mm.set_instance_transform(i, xf)
		mm.set_instance_color(i, c["coul"])
		mm.set_instance_custom_data(i, Color(float(c["frein"]), 0.0, 0.0, 0.0))
		n[nom2] = i + 1
		if int(c["corps"]) >= 0:
			(_corps[int(c["corps"])] as AnimatableBody3D).global_transform = Transform3D(xf.basis, xf.origin + Vector3.UP * (V.HOVER + (0.7 if str(c["nom"]) != "utilitaire" else 1.15)))
	for nom3 in MODELES_CIRC:
		(_mm[nom3] as MultiMesh).visible_instance_count = n[nom3]


## Une voiture passe tout près : son souffle
func _sons(delta: float) -> void:
	_son_t -= delta
	if _son_t > 0.0 or main == null:
		return
	var p: Vector3 = main._player_pos_v27()
	for c in voitures:
		if float(c["v"]) > 6.0:
			var cp: Vector3 = avant_de(c)[0]
			if cp.distance_to(p) < 9.0:
				main.sfx("glisseur_passe", cp, -8.0)
				_son_t = 1.8
				return


# =================================================================== pour les essais et les outils

## Les voies qui passent par un point (repère île) : celles dont le tracé est à moins de r mètres
func voies_pres(x: float, z: float, r: float) -> Array:
	var w: Vector3 = IleScript.W(x, z)
	var out: Array = []
	for e in aretes:
		var p0: Vector3 = e["p0"]
		var d: Vector3 = e["d"]
		var t: float = clampf((w - p0).dot(d), 0.0, float(e["long"]))
		var q: Vector3 = p0 + d * t
		if Vector2(q.x - w.x, q.z - w.z).length() < r:
			out.append(e["id"])
	return out


## Les voies où quelque chose barre le passage (un pilier, une borne, un escalier) : [voie, point, ce qui gêne]
## (la boîte d'une voiture, tous les mètres ; les voitures de la circulation ne comptent pas)
func voies_genees(pas: float = 1.0) -> Array:
	var out: Array = []
	var esp: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(1.8, 1.0, 1.2)
	q.shape = sh
	q.collision_mask = 1
	var ex: Array = []
	for b in _corps:
		ex.append((b as CollisionObject3D).get_rid())
	q.exclude = ex
	for e in aretes:
		var n: int = int(float(e["long"]) / pas)
		for i in range(n + 1):
			var pt: Vector3 = (e["p0"] as Vector3) + (e["d"] as Vector3) * (i * pas)
			q.transform = Transform3D(Basis(Vector3.UP, atan2((e["d"] as Vector3).x, (e["d"] as Vector3).z)), pt + Vector3.UP * (V.HOVER + 0.6))
			var r: Array = esp.intersect_shape(q, 1)
			if not r.is_empty():
				var co: Object = r[0].get("collider")
				out.append([e["id"], pt, str((co as Node).get_path()) if co is Node else str(co)])
				break
	return out


## (essais) poser une voiture sur une voie, à s mètres de son début
func poser_voiture(eid: int, s: float) -> Dictionary:
	return _ajouter(aretes[eid], s)
