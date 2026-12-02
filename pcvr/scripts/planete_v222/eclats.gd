extends Node3D
## V236 : les Éclats de Vertige — le chef d'orchestre de la ville des aventuriers, dans les récifs du vide
## d'Ysmara. Il construit la ville (vertige.gd), fait vivre ses quinze habitants selon l'heure (un par
## image, pendant le voyage : pas de saccade), tient leurs places, la Veillée des Retours du soir (20 h –
## 1 h, autour du Fanal) et la quête d'Opale : les cinq plaques de descente perdues dans les récifs autour
## de la ville, à ramasser (E, la gâchette dans le casque) — elles sont loin : c'est une course pour le
## Bourlingueur. La cinquième rendue, Opale ferme ses lignes ouvertes, et la Guilde remercie.
## Les habitants vivent sous ce nœud : quand on rentre chez nous, ils s'endorment avec Ysmara.

const Ville = preload("res://scripts/planete_v222/vertige.gd")
const HABITANTS := "res://scripts/pnj/eclats_habitants_v236.gd"
const PNJ := "res://scripts/pnj/pnj_eclat_v236.gd"
const Cordee = preload("res://scripts/planete_v222/cordee.gd")
const Guilde = preload("res://scripts/planete_v222/guilde_sondeurs.gd")

var main: Node
var planete: Node
var ville: Node3D
var habitants: Array = []
var by_id: Dictionary = {}
var ramassees: Array = [false, false, false, false, false]
var recompense: bool = false
var visite: bool = false
var gouffre_vu: bool = false
var _a_naitre: Array = []
var _claims: Dictionary = {}
var _plaques: Array = []             # [nœud, lumière]
var _visite_t: float = 0.0
var _horloge: float = 0.0
var _ms: float = 0.0
var cordee: Node                     # V237 : la cordée du joueur (deux ou trois Sondeurs)
var guilde: Node3D                   # V237 : la Guilde des Sondeurs (l'inscription, les Cordes, l'épreuve du nid)
var _guilde_data: Dictionary = {}


func setup(m: Node, p: Node) -> void:
	main = m
	planete = p
	name = "Eclats_v236"
	cordee = Cordee.new()
	add_child(cordee)
	cordee.setup_cordee(m, self, p)
	guilde = Guilde.new()
	add_child(guilde)
	guilde.setup(m, self, cordee)


## Construit la ville (une fois, en plusieurs appels : un morceau à chaque fois) et prépare la naissance des
## habitants. Vrai quand tout est fini.
func construire(sol: Node, decor: Node) -> bool:
	if ville != null and ville.construite:
		return true
	var t0: int = Time.get_ticks_usec()
	if ville == null:
		ville = Ville.new()
		ville.name = "Vertige"
		add_child(ville)
	if not ville.construire_etape(sol):
		_ms += float(Time.get_ticks_usec() - t0) / 1000.0
		return false
	# pas de cristaux sauvages dans la ville, sur son allée ni sur le chemin du Treuil
	decor.zones_libres.append([Vector2(ville.centre.x, ville.centre.z), 104.0])
	for k in range(5):
		var a: Vector3 = ville.points["allee_%d" % k]
		decor.zones_libres.append([Vector2(a.x, a.z), 9.0])
	_poser_plaques()
	guilde.load_data(_guilde_data)
	# on entre chez chacun, et à la taverne
	planete.noter_portes(ville, "cliquetis", ville.portes_v236, "boucan_entrepot")
	if ResourceLoader.exists(HABITANTS) and ResourceLoader.exists(PNJ):
		_a_naitre = load(HABITANTS).all_profiles()
	_ms += float(Time.get_ticks_usec() - t0) / 1000.0
	print("ILE_MANGA_V236: Vertige construite en %d ms" % int(_ms))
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
		print("ILE_MANGA_V236: %d Éclats à Vertige" % habitants.size())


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


## La Veillée des Retours : chaque soir, toute la ville autour du Fanal.
func veillee_on() -> bool:
	var h: float = hour()
	return h >= 20.0 or h < 1.0


func hour() -> float:
	var tp: Node = main.get("temps_v56")
	return float(tp.hour) if tp != null else 10.0


func contains(p: Vector3) -> bool:
	return ville != null and ville.contains(p)


func place_name(p: Vector3) -> String:
	if ville != null:
		match ville.zone_at(p):
			"ve_place":
				return "Vertige, la place du Fanal"
			"ve_guilde":
				return "Vertige, la Guilde des Sondeurs"
			"ve_gouffre":
				return "Vertige, le bord du Grand Gouffre"
	return "Vertige, la ville des Éclats"


# =================================================================== la quête des plaques

func _poser_plaques() -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.9, 0.7, 0.3)
	m.metallic = 0.8
	m.roughness = 0.3
	m.emission_enabled = true
	m.emission = Color(1.0, 0.75, 0.3)
	m.emission_energy_multiplier = 0.9
	# une plaque de descente : une lame de laiton à coins coupés, percée d'un trou, sa cordelette
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	st.set_color(Color(1, 1, 1))
	var Outils = load("res://scripts/planete_v222/rover.gd")
	Outils.boite(st, Vector3.ZERO, Vector3(0.34, 0.5, 0.04))
	Outils.boite(st, Vector3(0, 0.3, 0), Vector3(0.2, 0.12, 0.04))
	Outils.tube(st, Vector3(0, 0.36, 0), Vector3(0, 0.62, 0), 0.015, 0.015, 4)
	st.generate_normals()
	var maille: ArrayMesh = st.commit()
	for i in range(ville.plaques_perdues.size()):
		var p: Vector3 = ville.plaques_perdues[i]
		var n := Node3D.new()
		n.name = "Plaque_%d" % i
		add_child(n)
		n.position = p + Vector3(0, 1.0, 0)
		var mi := MeshInstance3D.new()
		mi.mesh = maille
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(mi)
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.8, 0.4)
		l.omni_range = 16.0
		l.light_energy = 1.8
		l.shadow_enabled = false
		n.add_child(l)
		_plaques.append([n, l])
	_peindre()


func _peindre() -> void:
	for i in range(_plaques.size()):
		(_plaques[i][0] as Node3D).visible = not bool(ramassees[i])


func nb_ramassees() -> int:
	var n: int = 0
	for a in ramassees:
		if bool(a):
			n += 1
	return n


## Ramasse la plaque « i » (la main posée dessus).
func ramasser(i: int) -> void:
	if i < 0 or i >= ramassees.size() or bool(ramassees[i]):
		return
	ramassees[i] = true
	_peindre()
	if main.has_method("sfx"):
		main.sfx("esprit", (_plaques[i][0] as Node3D).global_position)
	var n: int = nb_ramassees()
	if n >= ramassees.size():
		_recompenser()
	else:
		match ramassees.size() - n:
			4:
				planete.dire("Une plaque de laiton, gravée d'un fil à plomb : la plaque de descente d'un Sondeur. Opale, à la Guilde de Vertige, saura à qui elle est. Encore quatre.", 7.0)
			3:
				planete.dire("Une plaque de descente de plus dans ton sac. Encore trois.", 5.0)
			2:
				planete.dire("Une plaque de descente de plus dans ton sac. Encore deux.", 5.0)
			_:
				planete.dire("Une plaque de descente de plus dans ton sac. Plus qu'une !", 5.0)


func _recompenser() -> void:
	if recompense:
		return
	recompense = true
	var inv: Node = main.get("inventory_v28")
	if inv != null:
		inv.add("piece", 60)
		inv.add("eclat_cristal", 3)
		inv.add("potion_seve", 1)
	planete.dire("La cinquième plaque ! À Vertige, Opale referme cinq lignes restées ouvertes dans son grand registre : leurs Sondeurs étaient remontés, ils avaient seulement perdu leur plaque. La Guilde t'a fait porter 60 pièces, trois éclats de cristal et une potion de sève.", 11.0)


func register_interactions(d: Node) -> void:
	if d == null:
		return
	var me = self
	for i in range(_plaques.size()):
		var idx: int = i
		d._interactions.append({"id": "plaque_vertige_%d" % i, "pos": (_plaques[i][0] as Node3D).position, "radius": 3.4,
			"text": "E : ramasser la plaque de descente", "vr": "Gâchette : ramasser la plaque de descente",
			"call": func(): me.ramasser(idx), "when": func(): return me.planete.lieu == "ysmara" and not bool(me.ramassees[idx])})
	guilde.register_interactions(d)
	guilde.register_services()


func trouvailles() -> Dictionary:
	var t: Dictionary = {"plaques_vertige": 1 if recompense else 0, "vertige": 1 if visite else 0}
	t.merge(guilde.trouvailles())
	return t


## À chaque image sur Ysmara : les plaques qui tournent sur elles-mêmes, la nacelle du Treuil qui se
## balance, la première visite de la ville, le premier regard dans le Gouffre.
func tick(delta: float, joueur: Vector3) -> void:
	if ville == null:
		return
	_horloge += delta
	guilde.tick(delta, joueur)
	for i in range(_plaques.size()):
		var n: Node3D = _plaques[i][0]
		if n.visible:
			n.rotation.y = _horloge * 1.4 + i
			n.position.y = (ville.plaques_perdues[i] as Vector3).y + 1.0 + sin(_horloge * 1.5 + i * 1.3) * 0.15
	if ville.nacelle != null:
		ville.nacelle.rotation = Vector3(sin(_horloge * 0.7) * 0.05, 0.0, sin(_horloge * 0.53 + 1.0) * 0.06)
	if visite and gouffre_vu:
		return
	_visite_t += delta
	if _visite_t > 0.5:
		_visite_t = 0.0
		if not ville.contains(joueur):
			return
		if not visite and Vector2(joueur.x - ville.centre.x, joueur.z - ville.centre.z).length() < 100.0:
			visite = true
			planete.dire("Vertige, la ville des Éclats : une peau de basalte, des cristaux sur le crâne, et l'envie d'aller voir en bas. Ici, tout le monde est Sondeur, l'a été ou attend son tour.", 9.0)
		elif visite and not gouffre_vu and ville.zone_at(joueur) == "ve_gouffre":
			gouffre_vu = true
			planete.dire("Le Grand Gouffre. On n'en voit pas le fond. La nacelle du Treuil se balance au-dessus du vide : la Guilde n'y fait pas encore descendre les étrangers.", 9.0)


func regler_nuit(n: float) -> void:
	if ville != null:
		ville.regler_nuit(n)


func serialize() -> Dictionary:
	return {"ramassees": ramassees.duplicate(), "recompense": recompense, "visite": visite, "gouffre_vu": gouffre_vu,
		"guilde": guilde.serialize() if ville != null else _guilde_data}


func load_data(d: Dictionary) -> void:
	var a: Variant = d.get("ramassees", [])
	ramassees = [false, false, false, false, false]
	if a is Array:
		for i in range(mini((a as Array).size(), 5)):
			ramassees[i] = bool(a[i])
	recompense = bool(d.get("recompense", false))
	visite = bool(d.get("visite", false))
	gouffre_vu = bool(d.get("gouffre_vu", false))
	var gd: Variant = d.get("guilde", {})
	_guilde_data = gd if gd is Dictionary else {}
	if ville != null:
		guilde.load_data(_guilde_data)
	if not _plaques.is_empty():
		_peindre()
