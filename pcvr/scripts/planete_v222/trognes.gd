extends Node3D
## V227 : les Trognes de Grouillebourg — le chef d'orchestre de la ville des monstres, dans le désert de
## cristal d'Ysmara. Il construit la ville (grouillebourg.gd), fait vivre ses neuf habitants selon l'heure
## (un par image, pendant le voyage : pas de saccade), tient leurs places, la Grande Soupe du soir (20 h –
## 1 h, autour du Grand Chaudron) et la quête de Bidouille : les cinq rouages de la Grande Bricole,
## emportés par une tempête de sable, à ramasser dans le désert autour de la ville (E, la gâchette dans le
## casque) — ils sont loin : c'est une course pour le Bourlingueur. Le cinquième rentré, la grande roue
## se remet à tourner, et Bidouille remercie.
## Les habitants vivent sous ce nœud : quand on rentre chez nous, ils s'endorment avec Ysmara.

const Ville = preload("res://scripts/planete_v222/grouillebourg.gd")
const HABITANTS := "res://scripts/pnj/grouillebourg_habitants_v227.gd"
const PNJ := "res://scripts/pnj/pnj_trogne_v227.gd"

var main: Node
var planete: Node
var ville: Node3D
var habitants: Array = []
var by_id: Dictionary = {}
var ramasses: Array = [false, false, false, false, false]
var recompense: bool = false
var visite: bool = false
var _a_naitre: Array = []
var _claims: Dictionary = {}
var _rouages: Array = []             # [nœud, lumière]
var _visite_t: float = 0.0
var _horloge: float = 0.0


func setup(m: Node, p: Node) -> void:
	main = m
	planete = p
	name = "Trognes_v227"


## Construit la ville (une fois, en plusieurs appels : un morceau à chaque fois) et prépare la naissance des
## habitants. Vrai quand tout est fini.
var _ms: float = 0.0


func construire(sol: Node, decor: Node) -> bool:
	if ville != null and ville.construite:
		return true
	var t0: int = Time.get_ticks_usec()
	if ville == null:
		ville = Ville.new()
		ville.name = "Grouillebourg"
		add_child(ville)
	if not ville.construire_etape(sol):
		_ms += float(Time.get_ticks_usec() - t0) / 1000.0
		return false
	# pas de cristaux sauvages dans la ville ni sur son allée
	decor.zones_libres.append([Vector2(ville.centre.x, ville.centre.z), Ville.PALISSADE + 4.0])
	for k in range(5):
		var a: Vector3 = ville.points["allee_%d" % k]
		decor.zones_libres.append([Vector2(a.x, a.z), 9.0])
	_poser_rouages()
	# V227 : on entre partout (chez chacun, dans les boutiques, dans les remises)
	planete.noter_portes(ville, "cliquetis", ville.portes_v227, "boucan_entrepot")
	if ResourceLoader.exists(HABITANTS) and ResourceLoader.exists(PNJ):
		_a_naitre = load(HABITANTS).all_profiles()
	_ms += float(Time.get_ticks_usec() - t0) / 1000.0
	print("ILE_MANGA_V227: Grouillebourg construite en %d ms" % int(_ms))
	return true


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
		print("ILE_MANGA_V227: %d Trognes à Grouillebourg" % habitants.size())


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


## La Grande Soupe : chaque soir, toute la ville autour du Grand Chaudron.
func soupe_on() -> bool:
	var h: float = hour()
	return h >= 20.0 or h < 1.0


func hour() -> float:
	var tp: Node = main.get("temps_v56")
	return float(tp.hour) if tp != null else 10.0


func contains(p: Vector3) -> bool:
	return ville != null and ville.contains(p)


func place_name(p: Vector3) -> String:
	if ville != null and ville.zone_at(p) == "gr_place":
		return "Grouillebourg, la place du Grand Chaudron"
	return "Grouillebourg, la ville des Trognes"


# =================================================================== la quête des rouages

func _poser_rouages() -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.9, 0.7, 0.25)
	m.metallic = 0.7
	m.roughness = 0.35
	m.vertex_color_use_as_albedo = false
	m.emission_enabled = true
	m.emission = Color(1.0, 0.7, 0.2)
	m.emission_energy_multiplier = 0.8
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	ville._rouage(st, Vector3.ZERO, Vector3(0, 0, 1), 0.42, 0.1, 9, Color(1, 1, 1))
	st.generate_normals()
	var maille: ArrayMesh = st.commit()
	for i in range(ville.rouages_perdus.size()):
		var p: Vector3 = ville.rouages_perdus[i]
		var n := Node3D.new()
		n.name = "Rouage_%d" % i
		add_child(n)
		n.position = p + Vector3(0, 1.0, 0)
		var mi := MeshInstance3D.new()
		mi.mesh = maille
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(mi)
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.8, 0.35)
		l.omni_range = 16.0
		l.light_energy = 1.8
		l.shadow_enabled = false
		n.add_child(l)
		_rouages.append([n, l])
	_peindre()


func _peindre() -> void:
	for i in range(_rouages.size()):
		(_rouages[i][0] as Node3D).visible = not bool(ramasses[i])


func nb_ramasses() -> int:
	var n: int = 0
	for a in ramasses:
		if bool(a):
			n += 1
	return n


## Ramasse le rouage « i » (la main posée dessus).
func ramasser(i: int) -> void:
	if i < 0 or i >= ramasses.size() or bool(ramasses[i]):
		return
	ramasses[i] = true
	_peindre()
	if main.has_method("sfx"):
		main.sfx("esprit", (_rouages[i][0] as Node3D).global_position)
	var n: int = nb_ramasses()
	if n >= ramasses.size():
		_recompenser()
	else:
		match ramasses.size() - n:
			4:
				planete.dire("Un rouage de la Grande Bricole ! Il est encore tiède. Tu le fourres dans ton sac. Encore quatre.", 6.0)
			3:
				planete.dire("Un rouage de plus dans ton sac. Encore trois.", 5.0)
			2:
				planete.dire("Un rouage de plus dans ton sac. Encore deux.", 5.0)
			_:
				planete.dire("Un rouage de plus dans ton sac. Plus qu'un !", 5.0)


func _recompenser() -> void:
	if recompense:
		return
	recompense = true
	var inv: Node = main.get("inventory_v28")
	if inv != null:
		inv.add("piece", 60)
		inv.add("eclat_cristal", 3)
		inv.add("potion_seve", 1)
	planete.dire("Le cinquième rouage ! À Grouillebourg, la Grande Bricole se remet à tourner, à cliqueter et à clignoter. Bidouille t'a fait porter 60 pièces, trois éclats de cristal et une potion de sève.", 10.0)


func register_interactions(d: Node) -> void:
	if d == null:
		return
	var me = self
	for i in range(_rouages.size()):
		var idx: int = i
		d._interactions.append({"id": "rouage_grouillebourg_%d" % i, "pos": (_rouages[i][0] as Node3D).position, "radius": 3.4,
			"text": "E : ramasser le rouage", "vr": "Gâchette : ramasser le rouage",
			"call": func(): me.ramasser(idx), "when": func(): return me.planete.lieu == "ysmara" and not bool(me.ramasses[idx])})


func trouvailles() -> Dictionary:
	return {"rouages_grouillebourg": 1 if recompense else 0, "grouillebourg": 1 if visite else 0}


## À chaque image sur Ysmara : les rouages qui tournent sur eux-mêmes, la grande roue (réparée), la
## première visite de la ville.
func tick(delta: float, joueur: Vector3) -> void:
	if ville == null:
		return
	_horloge += delta
	for i in range(_rouages.size()):
		var n: Node3D = _rouages[i][0]
		if n.visible:
			n.rotation.y = _horloge * 1.4 + i
			n.position.y = (ville.rouages_perdus[i] as Vector3).y + 1.0 + sin(_horloge * 1.5 + i * 1.3) * 0.15
	if ville.roue != null:
		# (cassée : elle hoquette d'un cran de temps en temps ; réparée : elle tourne rond)
		if recompense:
			ville.roue.rotate_object_local(Vector3(0, 0, 1), delta * 0.9)
		elif fmod(_horloge, 4.0) < 0.12:
			ville.roue.rotate_object_local(Vector3(0, 0, 1), delta * 0.8)
	if visite:
		return
	_visite_t += delta
	if _visite_t > 0.5:
		_visite_t = 0.0
		if ville.contains(joueur) and Vector2(joueur.x - ville.centre.x, joueur.z - ville.centre.z).length() < 95.0:
			visite = true
			planete.dire("Grouillebourg, la ville des Trognes : gobelins, ogres, trolls et compagnie. Rien n'y est droit, tout y est rafistolé… et ça sent drôlement bon la soupe.", 9.0)


func regler_nuit(n: float) -> void:
	if ville != null:
		ville.regler_nuit(n)


func serialize() -> Dictionary:
	return {"ramasses": ramasses.duplicate(), "recompense": recompense, "visite": visite}


func load_data(d: Dictionary) -> void:
	var a: Variant = d.get("ramasses", [])
	ramasses = [false, false, false, false, false]
	if a is Array:
		for i in range(mini((a as Array).size(), 5)):
			ramasses[i] = bool(a[i])
	recompense = bool(d.get("recompense", false))
	visite = bool(d.get("visite", false))
	if not _rouages.is_empty():
		_peindre()
