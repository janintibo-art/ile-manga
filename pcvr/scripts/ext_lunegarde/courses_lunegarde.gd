extends Node3D
## Extension « Lunegarde » (v2) : les Courses de la Rampe. Trois circuits chronométrés, des arches de néon
## au-dessus des rues :
##  - le Grand Cercle : deux tours de la rue ronde (8 arches) ;
##  - la Ronde des Remparts : un tour du chemin de ronde, au pied des murs (12 arches) ;
##  - le Tour de la Lisière : un tour du sentier, hors les murs, au bord du vide (14 arches).
## On part en passant sous l'arche de départ (damier rose) sur une trottinette ou un skate ; l'arche suivante
## s'allume ; on les passe dans l'ordre ; le temps s'affiche à chaque arche. Descendre de l'engin, rester
## 40 s sans passer d'arche ou tomber de l'île : la course s'arrête. Trois médailles par circuit (bronze,
## argent, or : des pièces la première fois), le record (et l'engin du record) sont gardés. À pied, la borne
## du départ donne les records ; au départ, Ollie ou Tancrède encouragent quand ils sont là.

const Kit = preload("res://scripts/ext_lunegarde/kit_lunegarde.gd")

## [id, nom, rayon (m), arches, tours, décalage (rad), largeur (m), or, argent, bronze (s)]
const CIRCUITS := [
	["cercle", "le Grand Cercle", 30.0, 8, 2, PI / 8.0, 7.0, 40.0, 50.0, 65.0],
	["ronde", "la Ronde des Remparts", 88.0, 12, 1, PI / 12.0, 5.6, 62.0, 78.0, 98.0],
	["lisiere", "le Tour de la Lisière", 106.0, 14, 1, PI / 14.0 + 0.11, 5.2, 74.0, 92.0, 118.0],
]
const RECOMPENSE := {"bronze": 3, "argent": 6, "or": 10}
const ABANDON_S := 40.0

var main: Node
var chef: Node
var ville: Node3D
var arches: Dictionary = {}          # id -> [{pos, face, mat}]
var bornes: Dictionary = {}          # id -> pos de la borne
var records: Dictionary = {}         # id -> {t, engin}
var medailles: Dictionary = {}       # id -> "bronze" | "argent" | "or"
var courses_finies: int = 0
var en_course: String = ""           # l'id du circuit en cours, "" sinon
var _prochaine: int = 0              # l'arche à passer (0 : la ligne)
var _tour: int = 0
var _t: float = 0.0
var _depuis: float = 0.0             # depuis la dernière arche
var _passes: int = 0
var _sous_depart: Dictionary = {}    # id -> vrai tant qu'on est sous l'arche de départ (pour ne partir qu'en y entrant)
var _mats: Dictionary = {}


func setup(m: Node, c: Node) -> void:
	main = m
	chef = c
	ville = c.ville
	name = "Courses_Lunegarde"
	_mats = {"metal": Kit.triplanaire("boucan/metal_rivete.png", 0.55, 0.5, 0.6), "sombre": Kit.uni(0.5, 0.4)}
	for ci in CIRCUITS:
		_circuit(ci)


func _st() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _neon(c: Color, force: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c * 0.4
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = force
	m.roughness = 0.3
	return m


## Une arche : deux poteaux de métal, un linteau, un cadre de néon (son matériau change avec la course).
## Pas de collision : on passe dessous, on ne s'y cogne pas.
func _circuit(ci: Array) -> void:
	var id: String = ci[0]
	var r: float = ci[2]
	var n: int = ci[3]
	var l: float = ci[6]
	var liste: Array = []
	var metal := _st()
	for k in range(n):
		var a: float = float(ci[5]) + TAU * k / n
		var p: Vector3 = ville.A(a, r)
		var face: Vector3 = Vector3(-sin(a), 0, cos(a))          # le sens de la course (les angles qui croissent)
		var x: Vector3 = ville.dir(a)                            # en travers de la rue
		var h: float = 4.2
		for s in [-1.0, 1.0]:
			Kit.tube(metal, p + x * s * l * 0.5, p + x * s * l * 0.5 + Vector3(0, h, 0), 0.11, 0.09, Color(0.3, 0.3, 0.34), 8)
			Kit.boite(metal, p + x * s * l * 0.5 + Vector3(0, 0.1, 0), Vector3(0.5, 0.2, 0.5), Basis(Vector3.UP, atan2(x.x, x.z)), Color(0.22, 0.22, 0.25))
		Kit.boite(metal, p + Vector3(0, h + 0.15, 0), Vector3(l + 0.4, 0.3, 0.3), Basis(Vector3.UP, atan2(face.x, face.z)) * Basis(Vector3.UP, PI * 0.5), Color(0.3, 0.3, 0.34))
		# le cadre de néon (un maillage par arche : sa couleur dit où l'on en est)
		var ne := _st()
		for s2 in [-1.0, 1.0]:
			Kit.boite(ne, p + x * s2 * (l * 0.5 - 0.16) + Vector3(0, h * 0.5, 0) + face * 0.0, Vector3(0.13, h - 0.2, 0.13), Basis.IDENTITY, Color.WHITE)
		Kit.boite(ne, p + Vector3(0, h - 0.12, 0), Vector3(l - 0.3, 0.13, 0.13), Basis(Vector3.UP, atan2(face.x, face.z)) * Basis(Vector3.UP, PI * 0.5), Color.WHITE)
		if k == 0:
			# l'arche du départ : un damier sur le linteau, des deux côtés
			for j in range(8):
				var u: float = (float(j) + 0.5) / 8.0 - 0.5
				for s3 in [-1.0, 1.0]:
					if (j % 2 == 0) == (s3 > 0.0):
						Kit.boite(ne, p + x * u * (l - 0.2) + Vector3(0, h + 0.15, 0) + face * s3 * 0.16, Vector3(0.02, 0.26, (l - 0.2) / 8.0), Basis(Vector3.UP, atan2(x.x, x.z) + PI * 0.5), Color.WHITE)
		var mi := MeshInstance3D.new()
		mi.mesh = ne.commit()
		var mat := _neon(Color(0.55, 0.3, 1.0), 0.8)
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		liste.append({"pos": p, "face": face, "mat": mat, "depart": k == 0})
	var mm := MeshInstance3D.new()
	mm.mesh = metal.commit()
	mm.material_override = _mats["metal"]
	add_child(mm)
	arches[id] = liste
	# la borne du départ, au bord de la rue, juste avant la ligne
	var a0: float = float(ci[5])
	var pb: Vector3 = ville.A(a0 - 3.2 / r, r + l * 0.5 + 0.9)
	if not ville.libre(pb, 0.8):
		pb = ville.A(a0 - 3.2 / r, r - l * 0.5 - 0.9)
	var bo := _st()
	Kit.boite(bo, pb + Vector3(0, 0.6, 0), Vector3(0.5, 1.2, 0.35), Basis(Vector3.UP, a0), Color(0.2, 0.2, 0.23))
	var mb := MeshInstance3D.new()
	mb.mesh = bo.commit()
	mb.material_override = _mats["sombre"]
	add_child(mb)
	var ec := _st()
	Kit.boite(ec, pb + Vector3(0, 1.32, 0), Vector3(0.56, 0.3, 0.06), Basis(Vector3.UP, a0), Color.WHITE)
	var me := MeshInstance3D.new()
	me.mesh = ec.commit()
	me.material_override = _neon(Color(1.0, 0.3, 0.75), 1.6)
	add_child(me)
	bornes[id] = pb
	_colorer(id)


func _circuit_de(id: String) -> Array:
	for ci in CIRCUITS:
		if ci[0] == id:
			return ci
	return []


## Les couleurs : au repos, violet sombre (le départ rose) ; en course, l'arche à passer en cyan vif, les
## passées en vert, les autres éteintes.
func _colorer(id: String) -> void:
	var liste: Array = arches.get(id, [])
	for k in range(liste.size()):
		var m: StandardMaterial3D = liste[k]["mat"]
		var c := Color(0.6, 0.35, 1.0)
		var f: float = 1.8
		if en_course == id:
			if k == _prochaine:
				c = Color(0.2, 1.0, 1.0)
				f = 4.0
			elif k < _prochaine and k > 0:
				c = Color(0.3, 1.0, 0.45)
				f = 1.2
			else:
				c = Color(0.3, 0.25, 0.4)
				f = 0.3
		elif k == 0:
			c = Color(1.0, 0.3, 0.75)
			f = 3.0
		m.emission = c
		m.albedo_color = c * 0.4
		m.emission_energy_multiplier = f


static func temps(t: float) -> String:
	return "%d:%04.1f" % [int(t) / 60, fmod(t, 60.0)]


func _dire(t: String, s: float = 4.0) -> void:
	chef.planete.dire(t, s)


func _sous(id: String, k: int, p: Vector3) -> bool:
	var a: Dictionary = arches[id][k]
	var ci: Array = _circuit_de(id)
	var q: Vector3 = p - (a["pos"] as Vector3)
	if q.y < -1.5 or q.y > 4.0:
		return false
	var le_long: float = q.dot(a["face"])
	var travers: float = q.dot(Vector3.UP.cross(a["face"]).normalized())
	return absf(le_long) < 1.4 and absf(travers) < float(ci[6]) * 0.5 + 0.4


func tick(delta: float, joueur: Vector3) -> void:
	var monte: bool = chef.engins != null and bool(chef.engins.conduit)
	if en_course == "":
		if not monte:
			_sous_depart.clear()
			return
		for ci in CIRCUITS:
			var id: String = ci[0]
			var dedans: bool = _sous(id, 0, joueur)
			if dedans and not bool(_sous_depart.get(id, false)) and absf(float(chef.engins.v)) > 1.0:
				_partir(id)
			_sous_depart[id] = dedans
		return
	_t += delta
	_depuis += delta
	if not monte:
		_arreter("Course arrêtée : tu es descendu de l'engin. (La borne du départ garde tes records.)")
		return
	if _depuis > ABANDON_S:
		_arreter("Course arrêtée : plus d'arche depuis %d secondes. On recommence quand tu veux, sous l'arche rose." % int(ABANDON_S))
		return
	if not ville.contains(joueur):
		_arreter("Course arrêtée.")
		return
	if _sous(en_course, _prochaine, joueur):
		_passer(joueur)


func _partir(id: String) -> void:
	var ci: Array = _circuit_de(id)
	en_course = id
	_prochaine = 1
	_tour = 1
	_t = 0.0
	_depuis = 0.0
	_passes = 0
	_colorer(id)
	main.sfx("holo_bip", bornes[id], 0.0)
	var rec: String = (" Record : %s." % temps(float(records[id]["t"]))) if records.has(id) else ""
	var tours: String = "%d tours, " % int(ci[4]) if int(ci[4]) > 1 else ""
	_dire("Course : %s ! %s%d arches, dans l'ordre (la cyan est la prochaine).%s C'est parti !" % [_maj(str(ci[1])), tours, int(ci[3]), rec], 4.0)
	# un habitant qui passe par là encourage
	for hid in ["ollie_lg", "tancrede_lg", "roquet_lg"]:
		var h: Node = chef.by_id.get(hid)
		if h != null and is_instance_valid(h) and (h as Node3D).global_position.distance_to(bornes[id]) < 25.0 and h.has_method("say_bubble"):
			h.say_bubble(["Vas-y, Sans-Poil !", "Penche-toi dans les virages !", "Plus vite ! Plus vite !"][randi() % 3], 3.0)
			break


func _passer(p: Vector3) -> void:
	var ci: Array = _circuit_de(en_course)
	var n: int = int(ci[3])
	_depuis = 0.0
	_passes += 1
	if _prochaine == 0:
		# la ligne : un tour de plus (ou l'arrivée)
		if _tour >= int(ci[4]):
			_arrivee(p)
			return
		_tour += 1
		_prochaine = 1
		main.sfx("ding_ascenseur", p, -4.0)
		_dire("Tour %d / %d — %s" % [_tour, int(ci[4]), temps(_t)], 2.5)
	else:
		_prochaine = (_prochaine + 1) % n
		main.sfx("holo_bip", p, -6.0)
		var total: int = n * int(ci[4])
		_dire("Arche %d / %d — %s" % [_passes, total, temps(_t)], 2.0)
	_colorer(en_course)


func _arrivee(p: Vector3) -> void:
	var ci: Array = _circuit_de(en_course)
	var id: String = en_course
	var t: float = _t
	en_course = ""
	_colorer(id)
	courses_finies += 1
	main.sfx("arcade", p, 0.0)
	var med: String = ""
	if t <= float(ci[7]):
		med = "or"
	elif t <= float(ci[8]):
		med = "argent"
	elif t <= float(ci[9]):
		med = "bronze"
	var txt: String = "Arrivée ! %s en %s." % [_maj(str(ci[1])), temps(t)]
	var engin: String = str(chef.engins.engins[chef.engins.actuel]["sorte"]) if chef.engins.actuel >= 0 else ""
	if not records.has(id) or t < float(records[id]["t"]):
		if records.has(id):
			txt += " Nouveau record (l'ancien : %s) !" % temps(float(records[id]["t"]))
		records[id] = {"t": t, "engin": engin}
	if med != "":
		txt += " Médaille d'%s !" % med if med != "bronze" else " Médaille de bronze !"
		var rang := {"": 0, "bronze": 1, "argent": 2, "or": 3}
		var avant: String = str(medailles.get(id, ""))
		if int(rang[med]) > int(rang[avant]):
			# les pièces des médailles gagnées pour la première fois (de la suivante jusqu'à celle-ci)
			var gain: int = 0
			for m2 in ["bronze", "argent", "or"]:
				if int(rang[m2]) > int(rang[avant]) and int(rang[m2]) <= int(rang[med]):
					gain += int(RECOMPENSE[m2])
			medailles[id] = med
			var inv: Node = main.get("inventory_v28")
			if inv != null and gain > 0:
				inv.add("piece", gain)
				txt += " Ollie te donne %d pièces." % gain
	else:
		txt += " (Le bronze, c'est %s.)" % temps(float(ci[9]))
	if med == "or":
		chef.hurler(false)
	_dire(txt, 7.0)


func _arreter(txt: String) -> void:
	var id: String = en_course
	en_course = ""
	_colorer(id)
	_dire(txt, 4.0)


static func _maj(t: String) -> String:
	return t.substr(0, 1).to_upper() + t.substr(1)


func register_interactions(d: Node) -> void:
	if d == null:
		return
	var me = self
	for ci in CIRCUITS:
		var id: String = ci[0]
		d._interactions.append({"id": "lunegarde_course_%s" % id, "pos": (bornes[id] as Vector3) + Vector3(0, 1.1, 0), "radius": 1.8,
			"text": "E : la borne de la course (%s)" % str(ci[1]), "vr": "Gâchette : la borne de la course",
			"call": func(): me.borne(id), "when": func(): return me.chef.planete.lieu == "ysmara" and not me.chef.porte()})


func borne(id: String) -> void:
	var ci: Array = _circuit_de(id)
	main.sfx("holo_bip", bornes[id], -4.0)
	var t: String = "COURSES DE LA RAMPE — %s : %d arches%s. Pour partir : passe sous l'arche rose sur une trottinette ou un skate. " % [_maj(str(ci[1])), int(ci[3]), (", %d tours" % int(ci[4])) if int(ci[4]) > 1 else ""]
	t += "Bronze %s, argent %s, or %s. " % [temps(float(ci[9])), temps(float(ci[8])), temps(float(ci[7]))]
	if records.has(id):
		var e: String = str(records[id].get("engin", ""))
		t += "Ton record : %s%s" % [temps(float(records[id]["t"])), (" (en %s)" % e) if e != "" else ""]
		if medailles.has(id):
			t += ", médaille d'%s." % medailles[id] if str(medailles[id]) != "bronze" else ", médaille de bronze."
		else:
			t += "."
	else:
		t += "Pas encore de record."
	_dire(t, 9.0)


func lacher() -> void:
	if en_course != "":
		var id: String = en_course
		en_course = ""
		_colorer(id)


func trouvailles() -> Dictionary:
	var ors: int = 0
	for id in medailles:
		if str(medailles[id]) == "or":
			ors += 1
	return {"course_lunegarde": 1 if courses_finies > 0 else 0, "or_lunegarde": 1 if ors > 0 else 0, "trois_ors_lunegarde": 1 if ors >= CIRCUITS.size() else 0}


func serialize() -> Dictionary:
	return {"records": records.duplicate(true), "medailles": medailles.duplicate(), "finies": courses_finies}


func load_data(d: Dictionary) -> void:
	lacher()
	records = {}
	medailles = {}
	var r: Variant = d.get("records", {})
	if r is Dictionary:
		for id in r:
			if r[id] is Dictionary:
				records[str(id)] = {"t": float((r[id] as Dictionary).get("t", 999.0)), "engin": str((r[id] as Dictionary).get("engin", ""))}
	var m: Variant = d.get("medailles", {})
	if m is Dictionary:
		for id2 in m:
			if str(m[id2]) in ["bronze", "argent", "or"]:
				medailles[str(id2)] = str(m[id2])
	courses_finies = int(d.get("finies", 0))
	for ci in CIRCUITS:
		if arches.has(ci[0]):
			_colorer(ci[0])
