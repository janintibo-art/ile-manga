extends Node3D
## V270 : les Ondins, le peuple de la mer de Maréa — le chef d'orchestre de leurs villages. Il trace le plan
## de marche de chaque village peuplé (des points sur les planchers, leurs liens ; les lieux où l'on se tient,
## posés par villages.gd ; une porte devant chaque maison), fait naître les habitants un par un (une image
## chacun : pas de saccade), tient leurs places, et la Veillée des Deux Lunes (20 h – 23 h, autour de la
## lanterne de la place).
##
## Les villages se peuplent l'un après l'autre (une version chacun) : PLANS dit lesquels le sont (V270 :
## Grand-Ponton ; V278 : Lagon-Clair).
## Les noms des points, des lieux et des portes commencent par l'identifiant du village (« grand_ponton: ») :
## d'un village à l'autre, les noms ne se mélangent pas.
## Les habitants vivent sous ce nœud : quand Maréa se cache, ils s'endorment avec elle.

const Villages = preload("res://scripts/planete_v268/villages.gd")
const HABITANTS := "res://scripts/pnj/ondins_habitants_v270.gd"
const PNJ := "res://scripts/pnj/pnj_ondin_v270.gd"
const PONT: float = 1.0

## Le plan de marche des villages peuplés (repère du village, sur l'eau : x, z).
##  - points : les carrefours, le long des allées, autour de la halle ;
##  - liens : qui va à qui (en ligne droite, sur les planches) ;
##  - portes_nommees : une maison bâtie à ce point (à 1 m près) donne aussi sa porte sous ce nom ;
##  - portes_fixes : une porte qui n'est pas celle d'une maison (le phare) : [où, vers où elle s'ouvre].
const PLANS := {
	"grand_ponton": {
		"points": {
			"place_o": Vector2(-11.0, 0.5), "place_so": Vector2(-7.5, 4.0), "place_s": Vector2(-1.0, 6.2), "place_se": Vector2(7.2, 6.2),
			"place_e": Vector2(10.0, 0.5), "place_ne": Vector2(9.0, -9.5), "place_n": Vector2(0.0, -10.0), "place_no": Vector2(-11.0, -9.5),
			"halle_o": Vector2(-10.2, -3.5), "halle_m": Vector2(-3.0, -3.5), "halle_e": Vector2(4.4, -3.5),
			"veillee": Vector2(-5.0, 10.6), "terrasse": Vector2(7.0, 11.2), "gargote_cote": Vector2(12.3, 3.6), "etal_quai": Vector2(18.0, 1.4), "etal_coin": Vector2(18.0, 4.75),
			"o_1": Vector2(-14.0, 0.0), "o_2": Vector2(-23.0, 0.0), "o_3": Vector2(-32.0, 0.0), "o_4": Vector2(-41.0, 0.0), "o_5": Vector2(-50.0, 0.0), "o_6": Vector2(-57.0, 0.0),
			"phare": Vector2(-60.0, 0.0), "phare_porte": Vector2(-62.0, 4.6),
			"e_1": Vector2(14.0, 0.0), "e_2": Vector2(20.0, 0.0), "e_3": Vector2(27.2, 0.0), "e_4": Vector2(34.0, 0.0), "e_5": Vector2(41.0, 0.0),
			"e_6": Vector2(48.0, 0.0), "e_7": Vector2(55.0, 0.0), "e_8": Vector2(60.5, 0.5), "capit_coin": Vector2(61.6, 3.4), "capitainerie": Vector2(64.5, 3.4),
			"guichet_1": Vector2(27.3, 3.4), "guichet_2": Vector2(27.2, 5.1),
			"p2_1": Vector2(34.0, 6.0), "p2_2": Vector2(34.0, 13.0), "p2_3": Vector2(34.0, 21.5),
			"p3_1": Vector2(48.0, 6.0), "p3_2": Vector2(48.0, 13.0), "p3_3": Vector2(48.0, 21.5),
			"n_1": Vector2(0.0, -13.0), "n_2": Vector2(0.0, -22.0), "n_3": Vector2(0.0, -31.0), "n_4": Vector2(0.0, -40.0), "n_5": Vector2(0.0, -49.0), "n_6": Vector2(0.0, -55.0),
			"sud_1": Vector2(0.0, 13.0), "sud_2": Vector2(0.0, 21.0), "sud_3": Vector2(0.0, 29.0), "sud_4": Vector2(0.0, 37.0),
		},
		"liens": [
			["place_o", "place_so"], ["place_so", "place_s"], ["place_s", "place_se"], ["place_se", "place_e"], ["place_e", "place_ne"],
			["place_ne", "place_n"], ["place_n", "place_no"], ["place_no", "place_o"],
			["halle_o", "place_o"], ["halle_o", "place_no"], ["halle_o", "halle_m"], ["halle_m", "halle_e"], ["halle_e", "place_e"], ["halle_e", "place_ne"],
			["veillee", "place_so"], ["veillee", "place_s"], ["terrasse", "place_se"], ["gargote_cote", "place_e"], ["e_1", "etal_quai"], ["etal_quai", "e_2"], ["etal_quai", "etal_coin"],
			["place_o", "o_1"], ["o_1", "o_2"], ["o_2", "o_3"], ["o_3", "o_4"], ["o_4", "o_5"], ["o_5", "o_6"], ["o_6", "phare"], ["phare", "phare_porte"],
			["place_e", "e_1"], ["e_1", "e_2"], ["e_2", "e_3"], ["e_3", "e_4"], ["e_4", "e_5"], ["e_5", "e_6"], ["e_6", "e_7"], ["e_7", "e_8"], ["e_8", "capit_coin"], ["capit_coin", "capitainerie"],
			["e_3", "guichet_1"], ["guichet_1", "guichet_2"],
			["e_4", "p2_1"], ["p2_1", "p2_2"], ["p2_2", "p2_3"], ["e_6", "p3_1"], ["p3_1", "p3_2"], ["p3_2", "p3_3"],
			["place_n", "n_1"], ["n_1", "n_2"], ["n_2", "n_3"], ["n_3", "n_4"], ["n_4", "n_5"], ["n_5", "n_6"],
			["place_s", "sud_1"], ["sud_1", "sud_2"], ["sud_2", "sud_3"], ["sud_3", "sud_4"],
		],
		"portes_nommees": {"capitainerie": Vector2(66.5, -2.0)},
		# V271 : la vraie porte du phare (au sud de la tour, côté +z) ; on y va en contournant la tour
		"portes_fixes": {"phare": [Vector2(-66.0, 4.57), Vector2(0.0, 1.0)]},
		# (les lieux qui ne se rejoignent pas par le point le plus proche : par celui-ci)
		"lieux_par": {"guichet": "guichet_2", "criee_1": "halle_o", "criee_2": "halle_m", "criee_3": "halle_o", "gargote": "gargote_cote",
			"terrasse_1_a": "place_se", "terrasse_1_b": "terrasse", "terrasse_2_a": "place_e", "terrasse_2_b": "place_se",
			"capitainerie": "capitainerie", "banc_3": "capitainerie", "phare": "phare", "peche_1": "p2_3", "peche_2": "p3_3", "ponton_2": "p2_2", "peche_etal": "etal_coin"},
	},
	# V278 : Lagon-Clair (villages.gd, _plan_arc et _vie_lagon) : l'arc des planches (ses treize coudes « a_ »,
	# le milieu de chaque tronçon « m_ », le bout de chaque passerelle de bungalow « pa_ »), l'allée du Grand
	# Faré (« fa_ »), le tour du Faré entre les nattes et les poteaux (« fr_ », un point entre deux poteaux),
	# son milieu (la lampe), le bord du Faré côté lagon (« fo_ »), le passage derrière les deux étals, et les
	# deux pontons, aux bouts de l'arc.
	"lagon_clair": {
		"points": {
			"a_0": Vector2(-43.53, 14.87), "a_1": Vector2(-46.0, 0.58), "a_2": Vector2(-43.89, -13.78), "a_3": Vector2(-37.42, -26.76),
			"a_4": Vector2(-27.22, -37.08), "a_5": Vector2(-14.32, -43.71), "a_6": Vector2(0.0, -46.0), "a_7": Vector2(14.32, -43.71),
			"a_8": Vector2(27.22, -37.08), "a_9": Vector2(37.42, -26.76), "a_10": Vector2(43.89, -13.78), "a_11": Vector2(46.0, 0.58), "a_12": Vector2(43.53, 14.87),
			"m_1": Vector2(-44.76, 7.72), "m_2": Vector2(-44.94, -6.6), "m_3": Vector2(-40.65, -20.27), "m_4": Vector2(-32.32, -31.92),
			"m_5": Vector2(-20.77, -40.4), "m_6": Vector2(-7.16, -44.86), "m_7": Vector2(7.16, -44.86), "m_8": Vector2(20.77, -40.4),
			"m_9": Vector2(32.32, -31.92), "m_10": Vector2(40.65, -20.27), "m_11": Vector2(44.94, -6.6), "m_12": Vector2(44.76, 7.72),
			"pa_1": Vector2(-48.7, 8.4), "pa_2": Vector2(-48.9, -7.18), "pa_3": Vector2(-44.23, -22.05), "pa_4": Vector2(-35.17, -34.73), "pa_5": Vector2(-22.6, -43.95),
			"pa_7": Vector2(7.79, -48.81), "pa_8": Vector2(22.6, -43.95), "pa_9": Vector2(35.17, -34.73), "pa_10": Vector2(44.23, -22.05), "pa_11": Vector2(48.9, -7.18),
			"fa_1": Vector2(0.0, -36.0), "fa_2": Vector2(0.0, -24.0), "fa_3": Vector2(0.0, -11.0),
			"fr_0": Vector2(5.73, 2.37), "fr_1": Vector2(2.37, 5.73), "fr_2": Vector2(-2.37, 5.73), "fr_3": Vector2(-5.73, 2.37),
			"fr_4": Vector2(-5.73, -2.37), "fr_5": Vector2(-2.37, -5.73), "fr_6": Vector2(2.37, -5.73), "fr_7": Vector2(5.73, -2.37),
			"fare_c": Vector2(0.0, 0.0),
			"fo_0": Vector2(8.68, 3.6), "fo_1": Vector2(3.6, 8.68), "fo_2": Vector2(-3.6, 8.68), "fo_3": Vector2(-8.68, 3.6),
			"ec_in": Vector2(8.03, 5.17), "ec_out": Vector2(9.42, 5.74), "na_in": Vector2(-9.34, 2.03), "na_out": Vector2(-10.72, 2.6),
			"w_1": Vector2(-47.6, 17.78), "w_2": Vector2(-51.67, 20.68), "w_3": Vector2(-56.14, 23.88),
			"e_1": Vector2(47.6, 17.78), "e_2": Vector2(51.67, 20.68), "e_3": Vector2(55.74, 23.59),
		},
		"liens": [
			["a_0", "m_1"], ["m_1", "a_1"], ["a_1", "m_2"], ["m_2", "a_2"], ["a_2", "m_3"], ["m_3", "a_3"], ["a_3", "m_4"], ["m_4", "a_4"],
			["a_4", "m_5"], ["m_5", "a_5"], ["a_5", "m_6"], ["m_6", "a_6"], ["a_6", "m_7"], ["m_7", "a_7"], ["a_7", "m_8"], ["m_8", "a_8"],
			["a_8", "m_9"], ["m_9", "a_9"], ["a_9", "m_10"], ["m_10", "a_10"], ["a_10", "m_11"], ["m_11", "a_11"], ["a_11", "m_12"], ["m_12", "a_12"],
			["m_1", "pa_1"], ["m_2", "pa_2"], ["m_3", "pa_3"], ["m_4", "pa_4"], ["m_5", "pa_5"],
			["m_7", "pa_7"], ["m_8", "pa_8"], ["m_9", "pa_9"], ["m_10", "pa_10"], ["m_11", "pa_11"],
			["a_6", "fa_1"], ["fa_1", "fa_2"], ["fa_2", "fa_3"], ["fa_3", "fr_5"], ["fa_3", "fr_6"],
			["fr_0", "fr_1"], ["fr_1", "fr_2"], ["fr_2", "fr_3"], ["fr_3", "fr_4"], ["fr_4", "fr_5"], ["fr_5", "fr_6"], ["fr_6", "fr_7"], ["fr_7", "fr_0"],
			["fare_c", "fr_1"], ["fare_c", "fr_2"], ["fare_c", "fr_4"], ["fare_c", "fr_7"],
			["fr_0", "fo_0"], ["fr_1", "fo_1"], ["fr_2", "fo_2"], ["fr_3", "fo_3"],
			["fo_0", "ec_in"], ["ec_in", "ec_out"], ["fo_3", "na_in"], ["na_in", "na_out"],
			["a_0", "w_1"], ["w_1", "w_2"], ["w_2", "w_3"], ["a_12", "e_1"], ["e_1", "e_2"], ["e_2", "e_3"],
		],
		"lieux_par": {"etal_ecaille": "ec_out", "etal_natte": "na_out", "bord_1": "fo_1", "bord_2": "fo_2",
			"chantier": "w_2", "ponton_o": "w_1", "parc_perles": "w_3", "nasses": "e_1", "ponton_e": "e_2"},
	},
}

var main: Node
var marea: Node3D
var villages: Node3D
var points: Dictionary = {}          # nom -> Vector3 (monde), pour tous les villages peuplés
var graph: Dictionary = {}           # nom -> [noms]
var spots: Dictionary = {}           # nom -> {pos, face, pose, node}
var portes: Dictionary = {}          # nom -> Vector3 : la porte de chaque maison
var habitants: Array = []
var by_id: Dictionary = {}
var construit: bool = false
var _a_naitre: Array = []
var _claims: Dictionary = {}


func _init() -> void:
	name = "Gens_marea"


## Trace le plan des villages peuplés et prépare la naissance de leurs habitants.
func construire(m: Node, ma: Node3D, vi: Node3D) -> void:
	main = m
	marea = ma
	villages = vi
	for iv in range(Villages.VILLAGES.size()):
		var id: String = str(Villages.VILLAGES[iv]["id"])
		if PLANS.has(id) and iv < villages.infos.size():
			_tracer(iv, PLANS[id])
	if ResourceLoader.exists(HABITANTS) and ResourceLoader.exists(PNJ):
		_a_naitre = load(HABITANTS).all_profiles()
	construit = true


func _tracer(iv: int, plan: Dictionary) -> void:
	var id: String = str(Villages.VILLAGES[iv]["id"])
	var pre: String = id + ":"
	var xf: Transform3D = (villages.noeuds[iv] as Node3D).global_transform
	var info: Dictionary = villages.infos[iv]
	var pts: Dictionary = plan["points"]
	for k in pts:
		var p: Vector2 = pts[k]
		points[pre + str(k)] = xf * Vector3(p.x, PONT + 0.05, p.y)
	for l in plan["liens"]:
		_link(pre + str(l[0]), pre + str(l[1]))
	# les lieux (posés par villages.gd) : chacun relié au point le plus proche du plan (ou à celui qu'on dit)
	var par: Dictionary = plan.get("lieux_par", {})
	var lieux: Dictionary = info.get("lieux", {})
	for nom in lieux:
		var l2: Array = lieux[nom]
		var w: Vector3 = xf * ((l2[0] as Vector3) + Vector3(0, 0.05, 0))
		var face: Vector3 = (xf.basis * (l2[1] as Vector3)).normalized()
		var ici: String = pre + "s_" + str(nom)
		points[ici] = w
		var voisin: String = pre + str(par[nom]) if par.has(nom) else _proche(w, pre)
		_link(ici, voisin)
		spots[pre + str(nom)] = {"pos": w, "face": face, "pose": str(l2[2]), "node": ici}
	# les portes : devant chaque maison, reliées au plan par le plus court chemin vers une allée
	var nommees: Dictionary = plan.get("portes_nommees", {})
	var maisons: Array = info.get("maisons", [])
	for k2 in range(maisons.size()):
		var mz: Array = maisons[k2]
		var c: Vector2 = mz[0]
		var y: float = mz[4]
		# V271 : devant la vraie porte (elle n'est pas toujours au milieu de la façade)
		var pl: Vector2 = Villages.devant_porte(mz)
		var nomp: String = pre + "porte_%d" % k2
		_porte(nomp, xf * Vector3(pl.x, y + 0.05, pl.y), pre)
		for alias in nommees:
			if (nommees[alias] as Vector2).distance_to(c) < 1.0:
				_porte(pre + "porte_" + str(alias), xf * Vector3(pl.x, y + 0.05, pl.y), pre)
	var fixes: Dictionary = plan.get("portes_fixes", {})
	for alias2 in fixes:
		var pf: Vector2 = fixes[alias2][0]
		_porte(pre + "porte_" + str(alias2), xf * Vector3(pf.x, PONT + 0.05, pf.y), pre)


## Une porte, reliée au plan : par le pied de la perpendiculaire sur le lien le plus proche (un point de plus,
## sur l'allée), pour ne pas couper à travers la maison d'à côté.
func _porte(nom: String, w: Vector3, pre: String) -> void:
	points[nom] = w
	portes[nom] = w
	var best: Array = []
	var bd: float = INF
	for a in graph:
		if not str(a).begins_with(pre) or str(a).contains(":s_") or str(a).contains(":porte_"):
			continue
		for b in graph[a]:
			if str(b).contains(":s_") or str(b).contains(":porte_") or str(b) < str(a):
				continue
			var pa: Vector3 = points[a]
			var pb: Vector3 = points[b]
			var ab: Vector3 = pb - pa
			var t: float = clampf((w - pa).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
			var q: Vector3 = pa + ab * t
			var dd: float = Vector2(w.x - q.x, w.z - q.z).length()
			if dd < bd:
				bd = dd
				best = [a, b, q, t]
	if best.is_empty():
		return
	if float(best[3]) < 0.05:
		_link(nom, str(best[0]))
	elif float(best[3]) > 0.95:
		_link(nom, str(best[1]))
	else:
		var pied: String = nom + "_pied"
		points[pied] = best[2]
		_link(pied, str(best[0]))
		_link(pied, str(best[1]))
		_link(nom, pied)


func _link(a: String, b: String) -> void:
	if a == b or not points.has(a) or not points.has(b):
		return
	if not graph.has(a):
		graph[a] = []
	if not graph.has(b):
		graph[b] = []
	if not (graph[a] as Array).has(b):
		graph[a].append(b)
	if not (graph[b] as Array).has(a):
		graph[b].append(a)


func _proche(p: Vector3, pre: String) -> String:
	var best: String = ""
	var bd: float = INF
	for k in points:
		if not str(k).begins_with(pre) or str(k).contains(":s_") or str(k).contains(":porte_"):
			continue
		var d: float = (points[k] as Vector3).distance_to(p)
		if d < bd:
			bd = d
			best = str(k)
	return best


# =================================================================== les naissances

## Un habitant naît à chaque appel (marea l'appelle à chaque image tant qu'il en reste).
func pas() -> void:
	if _a_naitre.is_empty() or main == null:
		return
	var data: Dictionary = _a_naitre.pop_front()
	var home: String = str(data.get("maison", ""))
	var start: String = home if points.has(home) else str(data.get("depart", ""))
	if not points.has(start):
		push_warning("V270 : %s n'a ni maison ni départ sur le plan" % str(data.get("id", "?")))
		return
	var P = load(PNJ)
	var npc: Node3D = P.new()
	add_child(npc)
	npc.setup(main, data, points, graph, start)
	npc.setup_azur(self, data)
	var pending: Variant = main.get("pending_pnj_v31")
	var saved: Variant = (pending as Dictionary).get(str(data["id"]), {}) if pending is Dictionary else {}
	if saved is Dictionary and not (saved as Dictionary).is_empty():
		npc.load_data(saved)
	var liste: Variant = main.get("npcs_v31")
	if liste is Array:
		(liste as Array).append(npc)
	habitants.append(npc)
	by_id[str(data["id"])] = npc
	if _a_naitre.is_empty():
		print("ILE_MANGA_V270: %d Ondins sur Maréa" % habitants.size())


func tous_nes() -> void:
	while not _a_naitre.is_empty():
		pas()


func en_attente() -> int:
	return _a_naitre.size()


# =================================================================== ce que les habitants demandent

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


func concert_on() -> bool:
	return false


## La Veillée des Deux Lunes : chaque soir, sur la grand-place de Grand-Ponton, autour de la lanterne.
func veillee_on() -> bool:
	var h: float = hour()
	return h >= 20.0 and h < 23.0


func hour() -> float:
	var tp: Node = main.get("temps_v56") if main != null else null
	return float(tp.hour) if tp != null else 10.0


## Le nom du lieu où se trouve un point (pour le carnet, le journal).
func place_name(p: Vector3) -> String:
	if villages == null:
		return "Maréa"
	# V271 : dans une maison (bâtie ailleurs, loin sous la mer) : le village de sa porte
	var mz: Variant = main.get("maisons_v81") if main != null else null
	if p.y < -200.0 and mz != null and bool(mz.get("inside")):
		p = mz.outside_pos()
	var iv: int = villages.village_a(p)
	if iv < 0:
		return "Maréa, en mer"
	return "Maréa, %s" % str(Villages.VILLAGES[iv]["nom"])


func contains(p: Vector3) -> bool:
	return villages != null and villages.village_a(p) >= 0
