extends Node3D
## V223 : les Nyctals de Mycélia — le chef d'orchestre de la première ville d'Ysmara. Il construit la cité
## (mycelia.gd), fait vivre ses neuf habitants selon l'heure (un par image, pendant le voyage : pas de
## saccade), tient leurs places, et la quête du lanternier : cinq lanternes éteintes sur les sentiers
## autour de la ville, à rallumer de la main (E, la gâchette dans le casque). La dernière rallumée,
## Phosphore remercie : des pièces, une lanterne de poche, des éclats de cristal.
## Les habitants vivent sous ce nœud : quand on rentre chez nous, ils s'endorment avec Ysmara.

const Ville = preload("res://scripts/planete_v222/mycelia.gd")
const Decor = preload("res://scripts/planete_v222/decor.gd")
const HABITANTS := "res://scripts/pnj/mycelia_habitants_v223.gd"
const PNJ := "res://scripts/pnj/pnj_lumen_v76.gd"

var main: Node
var planete: Node
var ville: Node3D
var habitants: Array = []
var by_id: Dictionary = {}
var allumees: Array = [false, false, false, false, false]
var recompense: bool = false
var visite: bool = false
var _a_naitre: Array = []
var _claims: Dictionary = {}
var _lanternes: Array = []           # [nœud, matière du fruit, lumière]
var _visite_t: float = 0.0


func setup(m: Node, p: Node) -> void:
	main = m
	planete = p
	name = "Nyctals_v223"


## Construit la ville (une fois) et prépare la naissance des habitants.
func construire(sol: Node, decor: Node) -> void:
	if ville != null:
		return
	var t0: int = Time.get_ticks_msec()
	ville = Ville.new()
	ville.name = "Mycelia"
	add_child(ville)
	ville.construire(sol)
	# pas d'arbres sauvages dans la ville ni sur son allée
	decor.zones_libres.append([Vector2(ville.centre.x, ville.centre.z), 74.0])
	for k in range(5):
		var a: Vector3 = ville.points["allee_%d" % k]
		decor.zones_libres.append([Vector2(a.x, a.z), 9.0])
	_poser_lanternes()
	# V227 : on entre chez chacun, et à l'auberge
	planete.noter_portes(ville, "ramure", [{"door": ville.objets["auberge"], "metier": "cafe", "proprio": "lueur",
		"nom": "à « La Spore qui chante »", "enseigne": "La Spore qui chante"}])
	if ResourceLoader.exists(HABITANTS) and ResourceLoader.exists(PNJ):
		_a_naitre = load(HABITANTS).all_profiles()
	print("ILE_MANGA_V223: Mycélia construite en %d ms" % (Time.get_ticks_msec() - t0))


## Un habitant naît à chaque appel (planete_v222 l'appelle à chaque image tant qu'il en reste).
func pas() -> void:
	if _a_naitre.is_empty() or ville == null:
		return
	var data: Dictionary = _a_naitre.pop_front()
	var P = load(PNJ)
	var home: String = str(data.get("maison", ""))
	var start: String = home if ville.points.has(home) else "place_0"
	var npc: Node3D = P.new()
	add_child(npc)
	npc.setup(main, data, ville.points, ville.graph, start)
	npc.setup_azur(self, data)
	var saved: Variant = main.pending_pnj_v31.get(str(data["id"]), {})
	if saved is Dictionary and not (saved as Dictionary).is_empty():
		npc.load_data(saved)
	main.npcs_v31.append(npc)
	habitants.append(npc)
	by_id[str(data["id"])] = npc
	if _a_naitre.is_empty():
		print("ILE_MANGA_V223: %d Nyctals à Mycélia" % habitants.size())


func tous_nes() -> void:
	while not _a_naitre.is_empty():
		pas()


func en_attente() -> int:
	return _a_naitre.size()


# =================================================================== ce que les habitants demandent

func spot(nom: String) -> Dictionary:
	if ville != null and (ville.spots as Dictionary).has(nom):
		return ville.spots[nom]
	return {}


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


func hour() -> float:
	var tp: Node = main.get("temps_v56")
	return float(tp.hour) if tp != null else 10.0


func contains(p: Vector3) -> bool:
	return ville != null and ville.contains(p)


func place_name(p: Vector3) -> String:
	if ville != null and ville.zone_at(p) == "my_place":
		return "Mycélia, la place de l'Arbre-Mère"
	return "Mycélia, la cité-champignon"


# =================================================================== la quête des lanternes

func _poser_lanternes() -> void:
	for i in range(ville.lanternes_eteintes.size()):
		var p: Vector3 = ville.lanternes_eteintes[i]
		var n := Node3D.new()
		n.name = "Lanterne_%d" % i
		add_child(n)
		n.position = p
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		Decor._tige(st, 0.14, 0.07, 3.0, Vector3(0.5, 0, 0), 6, Color(0.22, 0.15, 0.22), Vector3(0, -0.2, 0))
		st.generate_normals()
		var pied := MeshInstance3D.new()
		pied.mesh = st.commit()
		pied.material_override = Decor._mat(Color(1, 1, 1), 0.9)
		n.add_child(pied)
		var fruit := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.36
		sm.height = 0.95
		sm.radial_segments = 10
		sm.rings = 6
		fruit.mesh = sm
		var m := StandardMaterial3D.new()
		m.roughness = 0.45
		m.emission_enabled = true
		fruit.material_override = m
		fruit.position = Vector3(0.5, 2.85, 0)
		fruit.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(fruit)
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.7, 0.4)
		l.omni_range = 16.0
		l.shadow_enabled = false
		l.position = Vector3(0.5, 2.9, 0)
		n.add_child(l)
		_lanternes.append([n, m, l])
	_peindre()


func _peindre() -> void:
	for i in range(_lanternes.size()):
		var m: StandardMaterial3D = _lanternes[i][1]
		var oui: bool = bool(allumees[i])
		m.albedo_color = Color(1.0, 0.72, 0.35) if oui else Color(0.36, 0.36, 0.4)
		m.emission = Color(1.0, 0.62, 0.25)
		m.emission_energy_multiplier = 3.0 if oui else 0.0
		(_lanternes[i][2] as OmniLight3D).visible = oui
		(_lanternes[i][2] as OmniLight3D).light_energy = 1.6


func nb_allumees() -> int:
	var n: int = 0
	for a in allumees:
		if bool(a):
			n += 1
	return n


## Rallume la lanterne « i » (la main posée dessus).
func rallumer(i: int) -> void:
	if i < 0 or i >= allumees.size() or bool(allumees[i]):
		return
	allumees[i] = true
	_peindre()
	if main.has_method("sfx"):
		main.sfx("esprit", (_lanternes[i][0] as Node3D).global_position)
	var n: int = nb_allumees()
	if n >= allumees.size():
		_recompenser()
	else:
		match allumees.size() - n:
			4:
				planete.dire("La lanterne se réveille sous ta main : une lueur d'ambre, et le sentier reparaît. Encore quatre.", 6.0)
			3:
				planete.dire("La lanterne se réveille sous ta main. Encore trois.", 5.0)
			2:
				planete.dire("La lanterne se réveille sous ta main. Encore deux.", 5.0)
			_:
				planete.dire("La lanterne se réveille sous ta main. Plus qu'une !", 5.0)


func _recompenser() -> void:
	if recompense:
		return
	recompense = true
	var inv: Node = main.get("inventory_v28")
	if inv != null:
		inv.add("piece", 40)
		inv.add("lanterne_fee", 1)
		inv.add("eclat_cristal", 3)
	planete.dire("La cinquième lanterne s'allume : les cinq sentiers de Mycélia brillent de nouveau. Phosphore t'a fait porter 40 pièces, une lanterne de fée et trois éclats de cristal.", 10.0)


func register_interactions(d: Node) -> void:
	if d == null:
		return
	var me = self
	for i in range(_lanternes.size()):
		var idx: int = i
		d._interactions.append({"id": "lanterne_mycelia_%d" % i, "pos": (_lanternes[i][0] as Node3D).position + Vector3.UP * 1.2, "radius": 3.2,
			"text": "E : rallumer la lanterne", "vr": "Gâchette : rallumer la lanterne",
			"call": func(): me.rallumer(idx), "when": func(): return me.planete.lieu == "ysmara" and not bool(me.allumees[idx])})


func trouvailles() -> Dictionary:
	return {"lanternes_mycelia": 1 if recompense else 0, "mycelia": 1 if visite else 0}


## À chaque image sur Ysmara : la première visite de la ville.
func tick(delta: float, joueur: Vector3) -> void:
	if ville == null or visite:
		return
	_visite_t += delta
	if _visite_t > 0.5:
		_visite_t = 0.0
		if ville.contains(joueur) and Vector2(joueur.x - ville.centre.x, joueur.z - ville.centre.z).length() < 95.0:
			visite = true
			planete.dire("Mycélia, la cité-champignon des Nyctals. Au bout de l'allée des lanternes, l'Arbre-Mère veille sur la place.", 8.0)


func regler_nuit(n: float) -> void:
	if ville != null:
		ville.regler_nuit(n)


func serialize() -> Dictionary:
	return {"allumees": allumees.duplicate(), "recompense": recompense, "visite": visite}


func load_data(d: Dictionary) -> void:
	var a: Variant = d.get("allumees", [])
	allumees = [false, false, false, false, false]
	if a is Array:
		for i in range(mini((a as Array).size(), 5)):
			allumees[i] = bool(a[i])
	recompense = bool(d.get("recompense", false))
	visite = bool(d.get("visite", false))
	if not _lanternes.is_empty():
		_peindre()
