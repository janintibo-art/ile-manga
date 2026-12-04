extends Node3D
## V243 : les forains du Parc du Volcan (l'Île Foraine). Avant, l'île n'avait pas un habitant : les
## manèges tournaient seuls. Ce gestionnaire leur donne un réseau de chemins (les allées de l'île), leurs
## lieux (le guichet, le pied de la rampe du Grand Frisson, le Marteau, la Chute, la Grande Balançoire, les
## Os du Géant, la Place du Mât et ses bancs, le portail) et les fait naître (fiches :
## pnj/forains_habitants_v243.gd ; cerveau des habitants de Montjoie, qui sait tenir un objet et jouer du luth).
## Le parc ouvre à 9 h et ferme à 23 h : la nuit, les forains repartent par le ponton (vers Montjoie).
## Même interface que les autres villes pour le cerveau des habitants : spot, spot_free, claim_spot,
## release_spot, hour, hostile_zone, concert_on.

const IleScript = preload("res://scripts/ile_foraine_v209.gd")
const HABITANTS := "res://scripts/pnj/forains_habitants_v243.gd"
const PNJ := "res://scripts/pnj/pnj_montjoie_v71.gd"
const PAS: float = 8.0                     # un nœud du réseau tous les 8 m le long des allées

var main: Node
var foraine: Node3D
var ile: Node3D
var points: Dictionary = {}                # nom -> Vector3 (monde)
var graph: Dictionary = {}                 # nom -> [voisins]
var spots: Dictionary = {}                 # nom -> {pos, face, pose, node}
var habitants: Array = []
var by_id: Dictionary = {}
var _claims: Dictionary = {}


func setup(foraine_node: Node3D) -> void:
	foraine = foraine_node
	main = foraine.main
	ile = foraine.ile
	_reseau()
	_lieux()


# =================================================================== le réseau

func _sol(x: float, z: float, dy: float = 0.05) -> Vector3:
	var w: Vector3 = IleScript.W(x, z)
	w.y = float(ile.height(w.x, w.z)) + dy
	return w


func _pt(nom: String, p: Vector3) -> String:
	points[nom] = p
	if not graph.has(nom):
		graph[nom] = []
	return nom


func _link(a: String, b: String) -> void:
	if a == b or not points.has(a) or not points.has(b):
		return
	if not (graph[a] as Array).has(b):
		(graph[a] as Array).append(b)
	if not (graph[b] as Array).has(a):
		(graph[b] as Array).append(a)


## Le nœud le plus proche d'un point (repère de l'île), sauf ceux qu'on écarte
func proche(x: float, z: float, sauf: Array = []) -> String:
	var w: Vector3 = IleScript.W(x, z)
	var best: String = ""
	var bd: float = INF
	for k in points:
		if str(k) in sauf:
			continue
		var p: Vector3 = points[k]
		var dd: float = Vector2(p.x - w.x, p.z - w.z).length()
		if dd < bd:
			bd = dd
			best = str(k)
	return best


## Les allées de l'île (IleScript.ALLEES) : un nœud à chaque coin et tous les PAS mètres ; le début d'une
## allée qui part du milieu d'une autre est relié au nœud le plus proche de celle-ci.
func _reseau() -> void:
	for ai in range(IleScript.ALLEES.size()):
		var pts: Array = IleScript.ALLEES[ai][0]
		var noms: Array = []
		for i in range(pts.size() - 1):
			var a := Vector2(float(pts[i][0]), float(pts[i][1]))
			var b := Vector2(float(pts[i + 1][0]), float(pts[i + 1][1]))
			var nb: int = maxi(1, int(ceil(a.distance_to(b) / PAS)))
			for k in range(nb + (1 if i == pts.size() - 2 else 0)):
				var q: Vector2 = a.lerp(b, float(k) / float(nb))
				noms.append(_pt("allee_%d_%d_%d" % [ai, int(round(q.x)), int(round(q.y))], _sol(q.x, q.y)))
		var premier: String = str(noms[0])
		var sauf: Array = noms.duplicate()
		if ai > 0:
			var p0 := Vector2(float(pts[0][0]), float(pts[0][1]))
			_link(premier, proche(p0.x, p0.y, sauf))
		for k2 in range(noms.size() - 1):
			_link(str(noms[k2]), str(noms[k2 + 1]))
	# le ponton : on y arrive le matin, on y repart le soir (la « maison » des forains)
	var dock: Vector2 = IleScript.DOCK_A
	_link(_pt("ponton", _sol(dock.x + 6.0, dock.y)), proche(dock.x + 12.0, dock.y, ["ponton"]))


# =================================================================== les lieux

## Un lieu : son propre point du réseau (debout, l'habitant se tient sur ce point), relié à l'allée la plus proche.
func _spot(nom: String, x: float, z: float, face: Vector3, pose: String, y: float = INF) -> void:
	var p: Vector3 = _sol(x, z)
	if y < INF:
		p.y = y
	var allee: String = proche(x, z, _hors_allees())
	var pt: String = _pt("lieu_" + nom, p)
	_link(pt, allee)
	spots[nom] = {"pos": p, "face": face.normalized(), "pose": pose, "node": pt}


## Les points qui ne sont pas sur les allées (le ponton, les lieux)
func _hors_allees() -> Array:
	var out: Array = []
	for k in points:
		if not str(k).begins_with("allee_"):
			out.append(k)
	return out


func _lieux() -> void:
	var e: Vector2 = IleScript.ENTREE
	# le guichet : derrière la vitre, face au client (au sud)
	_spot("guichet", e.x - 7.0, e.y - 8.9, Vector3(0, 0, 1), "comptoir")
	# le portail : on accueille ceux qui entrent (ils viennent de l'ouest)
	_spot("portail", e.x + 6.0, e.y + 4.0, Vector3(-1, 0, -0.3), "debout")
	# le Grand Frisson : au pied de la rampe du quai, face à l'allée
	_spot("rampe_frisson", -75.8, 52.0, Vector3(-0.3, 0, -1), "bras_croises")
	# les manèges : à côté de la borne « monter ici », tourné vers elle
	for m in foraine.maneges:
		var q: Vector3 = m.quai_pos
		var lq: Vector2 = IleScript.L(q.x, q.z)
		var vers: Vector2 = (Vector2(lq.x, lq.y) - _allee_vers(lq)).normalized()
		var at: Vector2 = lq - vers * 3.2 + Vector2(-vers.y, vers.x) * 1.6
		_spot("manege_" + str(m.cle), at.x, at.y, Vector3(vers.x, 0, vers.y), "debout")
	# les Os du Géant (le squelette du parc), et Grosse-Dent : la paléontologue
	if foraine.prehistoire != null:
		for s in foraine.prehistoire.statues:
			var c: String = str(s["cle"])
			if not c in ["squelette", "grosse_dent", "corne"]:
				continue
			var p: Vector3 = s["pos"]
			var lp: Vector2 = IleScript.L(p.x, p.z)
			var al: Vector2 = _allee_vers(lp)
			var d: Vector2 = (lp - al).normalized()
			var at2: Vector2 = al + d * minf(5.0, maxf(lp.distance_to(al) - float(s["rayon"]) - 1.5, 2.0))
			_spot("statue_" + c, at2.x, at2.y, Vector3(d.x, 0, d.y), "debout")
	# la Place du Mât : le musicien près du mât, les bancs (assis, tournés vers le mât)
	var c2: Vector2 = IleScript.PLACE
	_spot("place_musique", c2.x + 4.2, c2.y + 3.2, Vector3(0.2, 0, 1), "violon")
	_spot("place_mat", c2.x - 5.0, c2.y - 4.0, Vector3(1, 0, 0.8), "debout")
	for k in range(8):
		if k % 2 == 0:
			continue
		var ang: float = TAU * k / 8.0 + 0.2
		var bp := Vector2(c2.x + cos(ang) * 15.0, c2.y + sin(ang) * 15.0)
		var face: Vector3 = Basis(Vector3.UP, -ang + PI * 0.5) * Vector3(0, 0, -1)
		_spot("banc_%d" % (k / 2), bp.x, bp.y, face, "assis")
	# les tournées du balayeur : le long des allées
	var tour: Array = [[-140.0, 22.5], [-100.0, 17.5], [-60.0, 22.5], [10.0, 17.5], [50.0, 22.5], [-16.0, 60.0], [-21.0, 0.0]]
	for k3 in range(tour.size()):
		_spot("allee_%d" % k3, float(tour[k3][0]), float(tour[k3][1]), Vector3(1, 0, 0), "debout")
	# V246 : derrière le comptoir de chaque stand de l'allée. On y entre par le rabat du fond : un chemin
	# qui fait le tour de la hutte (le côté, l'arrière), relié à l'allée la plus proche.
	var st: Node = foraine.get("stands")
	if st != null:
		for e246 in st.stands:
			var xf: Transform3D = e246["xf"]
			var cle: String = str(e246["cle"])
			var dedans: Vector3 = xf * Vector3(1.5, 0.1, 1.1)
			var fond: Vector3 = xf * Vector3(1.5, 0.0, -2.9)
			var coin: Vector3 = xf * Vector3(3.7, 0.0, -2.9)
			var cote: Vector3 = xf * Vector3(3.7, 0.0, 3.4)
			var pts: Array = []
			for q in [fond, coin, cote]:
				var lq: Vector2 = IleScript.L(q.x, q.z)
				pts.append(_sol(lq.x, lq.y))
			var allee: String = proche(IleScript.L(cote.x, cote.z).x, IleScript.L(cote.x, cote.z).y, _hors_allees())
			var n_in: String = _pt("lieu_stand_" + cle, dedans)
			var n_fond: String = _pt("stand_%s_fond" % cle, pts[0])
			var n_coin: String = _pt("stand_%s_coin" % cle, pts[1])
			var n_cote: String = _pt("stand_%s_cote" % cle, pts[2])
			_link(n_in, n_fond)
			_link(n_fond, n_coin)
			_link(n_coin, n_cote)
			_link(n_cote, allee)
			spots["stand_" + cle] = {"pos": dedans, "face": (xf.basis * Vector3(0, 0, 1)).normalized(), "pose": "comptoir", "node": n_in}


## Le point de l'allée le plus proche (repère de l'île)
func _allee_vers(p: Vector2) -> Vector2:
	var best := p + Vector2(1, 0)
	var bd: float = INF
	for c in IleScript.ALLEES:
		var pts: Array = c[0]
		for i in range(pts.size() - 1):
			var q: Vector2 = Geometry2D.get_closest_point_to_segment(p, Vector2(float(pts[i][0]), float(pts[i][1])), Vector2(float(pts[i + 1][0]), float(pts[i + 1][1])))
			if p.distance_to(q) < bd:
				bd = p.distance_to(q)
				best = q
	return best


# =================================================================== pour les habitants

func spot(nom: String) -> Dictionary:
	return spots.get(nom, {})


func spot_free(nom: String, who: Node) -> bool:
	var c: Variant = _claims.get(nom, null)
	return c == null or c == who or not is_instance_valid(c)


func claim_spot(nom: String, who: Node) -> void:
	_claims[nom] = who


func release_spot(nom: String, who: Node) -> void:
	if _claims.get(nom, null) == who:
		_claims.erase(nom)


func hostile_zone(_p: Vector3) -> bool:
	return false


func concert_on() -> bool:
	return false


func hour() -> float:
	return float(main.temps_v56.hour) if main != null and main.get("temps_v56") != null and main.temps_v56 != null else 12.0


func spawn_npcs() -> void:
	if not habitants.is_empty() or not ResourceLoader.exists(HABITANTS) or not ResourceLoader.exists(PNJ):
		return
	var H = load(HABITANTS)
	var P = load(PNJ)
	for data in H.all_profiles():
		var start: String = "ponton"
		var npc: Node3D = P.new()
		main.add_child(npc)
		npc.setup(main, data, points, graph, start)
		npc.setup_azur(self, data)
		var saved: Variant = main.pending_pnj_v31.get(str(data["id"]), {}) if main.get("pending_pnj_v31") != null else {}
		if saved is Dictionary and not (saved as Dictionary).is_empty():
			npc.load_data(saved)
		main.npcs_v31.append(npc)
		habitants.append(npc)
		by_id[str(data["id"])] = npc
	print("ILE_MANGA_V243: %d forains au Parc du Volcan" % habitants.size())
