extends Node3D
## V224 : les Givrés de Pogo-les-Glaces — le chef d'orchestre de la ville du peuple du héros, sur la
## banquise d'Ysmara. Il construit la ville (pogo.gd), fait vivre ses neuf habitants selon l'heure (un par
## image, pendant le voyage : pas de saccade), tient leurs places, le concert du soir (21 h – 23 h 30 : les
## Engelures sur la Scène, la ville dans la fosse) et la quête de Mémé Verglas : les cinq étincelles du
## Petit Soleil, tombées sur la banquise autour de la ville, à ramasser de la main (E, la gâchette dans le
## casque). La cinquième rentrée, le Petit Soleil brille plus fort, et Mémé Verglas remercie.
## Les habitants vivent sous ce nœud : quand on rentre chez nous, ils s'endorment avec Ysmara.

const Ville = preload("res://scripts/planete_v222/pogo.gd")
const Grelottin = preload("res://scripts/planete_v222/grelottin.gd")
const Caves = preload("res://scripts/planete_v222/glaciere_caves.gd")
const HABITANTS := "res://scripts/pnj/givres_habitants_v224.gd"
const PNJ := "res://scripts/pnj/pnj_givre_v224.gd"

var main: Node
var planete: Node
var ville: Node3D
var habitants: Array = []
var by_id: Dictionary = {}
var ramassees: Array = [false, false, false, false, false]
var recompense: bool = false
var visite: bool = false
var _a_naitre: Array = []
var _claims: Dictionary = {}
var _etincelles: Array = []          # [nœud, lumière]
var _visite_t: float = 0.0
var _horloge: float = 0.0
var visite_glaciere: bool = false      # V252 : le quartier de la Glacière, la première fois
var grelottin: Node3D                  # V252 : le guetteur, derrière la grille de la Glacière
var grille_vue: int = 0                # combien de fois on a regardé la grille (E)
var grille_ouverte: bool = false       # V253 : un chocolat chaud a fait fondre le verrou
var caves: Node3D                      # V253 : la Glacière, premier étage (glaciere_caves.gd)
var _caves_data: Dictionary = {}       # (sa sauvegarde, en attendant qu'elle existe)


func setup(m: Node, p: Node) -> void:
	main = m
	planete = p
	name = "Givres_v224"


## Construit la ville (une fois) et prépare la naissance des habitants.
var _ms: int = 0


func construire(sol: Node, decor: Node) -> bool:
	if ville != null and ville.construite:
		return true
	var t0: int = Time.get_ticks_msec()
	if ville == null:
		ville = Ville.new()
		ville.name = "Pogo"
		add_child(ville)
	# (V227 : en plusieurs appels, un morceau à chaque fois ; vrai quand tout est fini)
	if not ville.construire_etape(sol):
		_ms += Time.get_ticks_msec() - t0
		return false
	# pas de glaçons sauvages dans la ville ni sur son allée
	decor.zones_libres.append([Vector2(ville.centre.x, ville.centre.z), 103.0])
	# V252 : ni dans le quartier de la Glacière
	decor.zones_libres.append_array(ville.zones_glaciere())
	for k in range(5):
		var a: Vector3 = ville.points["allee_%d" % k]
		decor.zones_libres.append([Vector2(a.x, a.z), 9.0])
	_poser_etincelles()
	# V227 : on entre partout (chez chacun, au bar, dans les boutiques, dans les réserves)
	planete.noter_portes(ville, "boucan", ville.portes_v227)
	_eclat_soleil()
	# V252 : derrière la grille de la Glacière, un Grelottin guette
	if ville.glaciere.has("glaciere_xf"):
		grelottin = Grelottin.new()
		add_child(grelottin)
		grelottin.construire(Color(0.9, 0.15, 0.2))
		grelottin.guetter(main, ville.glaciere["glaciere_xf"], float(ville.glaciere.get("grille_b", -3.75)))
		# V253 : sous la Glacière, son premier étage (bâti à la première descente)
		caves = Caves.new()
		caves.name = "Glaciere_v253"
		add_child(caves)
		caves.setup(main, self)
		caves.placer(ville.glaciere["glaciere_xf"])
		caves.load_data(_caves_data)
		_appliquer_grille()
	if ResourceLoader.exists(HABITANTS) and ResourceLoader.exists(PNJ):
		_a_naitre = load(HABITANTS).all_profiles()
	print("ILE_MANGA_V224: Pogo-les-Glaces construite en %d ms" % (_ms + Time.get_ticks_msec() - t0))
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
		print("ILE_MANGA_V224: %d Givrés à Pogo-les-Glaces" % habitants.size())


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


func hour() -> float:
	var tp: Node = main.get("temps_v56")
	return float(tp.hour) if tp != null else 10.0


## Le concert des Engelures : chaque soir.
func concert_on() -> bool:
	var h: float = hour()
	return h >= 21.0 and h < 23.5


## Vrai quand le joueur est assez près de la Scène pour entendre le concert (la musique du jeu le joue).
func concert_entendu() -> bool:
	if ville == null or not concert_on() or not main.has_method("_player_pos_v27"):
		return false
	var p: Vector3 = main._player_pos_v27()
	var s: Vector3 = ville.objets.get("scene", ville.centre)
	return Vector2(p.x - s.x, p.z - s.z).length() < 75.0


func contains(p: Vector3) -> bool:
	return ville != null and ville.contains(p)


func place_name(p: Vector3) -> String:
	var z: String = ville.zone_at(p) if ville != null else ""
	if z == "po_scene":
		return "Pogo-les-Glaces, la Scène"
	if z == "po_place":
		return "Pogo-les-Glaces, la place du Petit Soleil"
	if z == "po_glaciere":
		return "Pogo-les-Glaces, le quartier de la Glacière"
	return "Pogo-les-Glaces, la ville des Givrés"


# =================================================================== la quête des étincelles

func _poser_etincelles() -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.85, 0.2)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.75, 0.1)
	m.emission_energy_multiplier = 3.5
	for i in range(ville.cordes.size()):
		var p: Vector3 = ville.cordes[i]
		var n := Node3D.new()
		n.name = "Etincelle_%d" % i
		add_child(n)
		n.position = p + Vector3(0, 1.0, 0)
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.22
		sm.height = 0.44
		sm.radial_segments = 10
		sm.rings = 5
		mi.mesh = sm
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(mi)
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.8, 0.35)
		l.omni_range = 14.0
		l.light_energy = 1.8
		l.shadow_enabled = false
		n.add_child(l)
		_etincelles.append([n, l])
	_peindre()


func _peindre() -> void:
	for i in range(_etincelles.size()):
		(_etincelles[i][0] as Node3D).visible = not bool(ramassees[i])


## Le Petit Soleil entier brille plus fort (la quête finie).
func _eclat_soleil() -> void:
	if ville == null:
		return
	var m: StandardMaterial3D = ville._mats.get("soleil", null)
	if m != null:
		m.emission = Color(1.0, 0.78, 0.1) if recompense else Color(1.0, 0.72, 0.0)
	for e in ville._nuit_mats:
		if e[0] == m:
			e[1] = 1.9 if recompense else 1.1


func nb_ramassees() -> int:
	var n: int = 0
	for a in ramassees:
		if bool(a):
			n += 1
	return n


## Ramasse l'étincelle « i » (la main posée dessus) : elle file vers le Petit Soleil.
func ramasser(i: int) -> void:
	if i < 0 or i >= ramassees.size() or bool(ramassees[i]):
		return
	ramassees[i] = true
	_peindre()
	if main.has_method("sfx"):
		main.sfx("esprit", (_etincelles[i][0] as Node3D).global_position)
	var n: int = nb_ramassees()
	if n >= ramassees.size():
		_recompenser()
	else:
		match ramassees.size() - n:
			4:
				planete.dire("L'étincelle te chauffe la paume, puis file vers la ville : elle rentre au Petit Soleil. Encore quatre.", 6.0)
			3:
				planete.dire("L'étincelle file vers le Petit Soleil. Encore trois.", 5.0)
			2:
				planete.dire("L'étincelle file vers le Petit Soleil. Encore deux.", 5.0)
			_:
				planete.dire("L'étincelle file vers le Petit Soleil. Plus qu'une !", 5.0)


func _recompenser() -> void:
	if recompense:
		return
	recompense = true
	_eclat_soleil()
	var inv: Node = main.get("inventory_v28")
	if inv != null:
		inv.add("piece", 50)
		inv.add("flocon_givre", 3)
		inv.add("chocolat_chaud", 2)
	planete.dire("La cinquième étincelle rentre : le Petit Soleil brille de tout son sourire. Mémé Verglas t'a fait porter 50 pièces, trois flocons de givre et deux chocolats chauds.", 10.0)


func register_interactions(d: Node) -> void:
	if d == null:
		return
	var me = self
	for i in range(_etincelles.size()):
		var idx: int = i
		d._interactions.append({"id": "etincelle_pogo_%d" % i, "pos": (_etincelles[i][0] as Node3D).position, "radius": 3.2,
			"text": "E : ramasser l'étincelle", "vr": "Gâchette : ramasser l'étincelle",
			"call": func(): me.ramasser(idx), "when": func(): return me.planete.lieu == "ysmara" and not bool(me.ramassees[idx])})
	# V252 : la grille de la Glacière (prise dans la glace : on regarde, on écoute). V253 : un chocolat chaud
	# fait fondre le verrou ; la grille ouverte, on descend dans la Glacière
	if ville != null and (ville.objets as Dictionary).has("glaciere_grille"):
		d._interactions.append({"id": "glaciere_grille", "pos": ville.objets["glaciere_grille"], "radius": 3.6,
			"text": "E : la grille de la Glacière", "vr": "Gâchette : la grille de la Glacière",
			"call": func(): me.regarder_grille(), "when": func(): return me.planete.lieu == "ysmara" and not me.grille_ouverte and not me._a_chocolat()})
		d._interactions.append({"id": "glaciere_degeler", "pos": ville.objets["glaciere_grille"], "radius": 3.6,
			"text": "E : verser un chocolat chaud sur la grille de la Glacière", "vr": "Gâchette : verser un chocolat chaud sur la grille de la Glacière",
			"call": func(): me.degeler(), "when": func(): return me.planete.lieu == "ysmara" and not me.grille_ouverte and me._a_chocolat()})
	if ville != null and (ville.objets as Dictionary).has("glaciere_trou"):
		d._interactions.append({"id": "glaciere_descendre", "pos": ville.objets["glaciere_trou"], "radius": 2.0,
			"text": "E : descendre dans la Glacière", "vr": "Gâchette : descendre dans la Glacière",
			"call": func(): me.descendre(), "when": func(): return me.planete.lieu == "ysmara" and me.grille_ouverte and me.caves != null})


## V252 : la grille de la Glacière. Elle ne s'ouvre pas (Grêlon la dégèle, un peu chaque matin) ; derrière,
## le Grelottin glousse.
func regarder_grille() -> void:
	grille_vue += 1
	if main.has_method("sfx") and grelottin != null:
		main.sfx("grelottin_rire", grelottin.global_position + Vector3(0, 0.4, 0))
	var lignes: Array = [
		"La grille de la Glacière est prise dans un bloc de glace. Elle ne bouge pas d'un cheveu. Derrière, dans le noir, quelque chose glousse.",
		"Tu colles ton oreille aux barreaux. Des petits pas mous, des chuchotements, et un rire qui grelotte. On se moque de toi, là-dessous.",
		"Deux grands yeux s'allument derrière le gros glaçon… et s'éteignent. Grêlon, le gardien, saura peut-être ce que c'est.",
		"La glace autour du verrou est plus mince qu'hier. Quelqu'un la dégèle, un peu chaque matin.",
		"Tu souffles sur le verrou. La glace fume un peu… et regèle aussitôt. Il faudrait quelque chose de bien plus chaud. Et de collant, tant qu'à faire.",
	]
	planete.dire(str(lignes[(grille_vue - 1) % lignes.size()]), 7.0)


func _a_chocolat() -> bool:
	var inv: Node = main.get("inventory_v28") if main != null else null
	return inv != null and int(inv.count("chocolat_chaud")) > 0


## V253 : un chocolat chaud sur le verrou : la glace fond, la grille s'ouvre, le Grelottin détale.
func degeler() -> void:
	if grille_ouverte or not _a_chocolat():
		return
	main.inventory_v28.remove("chocolat_chaud", 1)
	grille_ouverte = true
	var at: Vector3 = ville.objets["glaciere_grille"]
	if main.has_method("sfx"):
		main.sfx("verser", at + Vector3(0, 1.0, 0))
		main.sfx("vapeur", at + Vector3(0, 1.0, 0))
		get_tree().create_timer(0.9).timeout.connect(func(): main.sfx("glace_craque", at + Vector3(0, 1.0, 0)))
		get_tree().create_timer(1.7).timeout.connect(func(): main.sfx("grille", at + Vector3(0, 1.4, 0)))
		if grelottin != null:
			main.sfx("grelottin_rire", grelottin.global_position + Vector3(0, 0.4, 0))
	var cb: Node = main.get("combat_v28")
	if cb != null and cb.has_method("puff"):
		cb.puff(at + Vector3(0, 1.0, 0), Color(0.95, 0.9, 0.85))
	var me = self
	get_tree().create_timer(1.7).timeout.connect(func(): me._appliquer_grille())
	planete.dire("Tu verses le chocolat chaud sur le verrou. La glace fume, craque, coule en sirop… et la grille s'ouvre en grinçant. Derrière, un petit cri, et des pas mous qui détalent dans le noir.", 9.0)


## La grille ouverte : on ne la dessine plus, on passe ; le guetteur est parti au fond.
func _appliquer_grille() -> void:
	if ville == null:
		return
	var mi: Variant = ville.glaciere.get("grille_mi", null)
	if mi is MeshInstance3D:
		(mi as MeshInstance3D).visible = not grille_ouverte
	var cb: Variant = ville.glaciere.get("grille_corps", null)
	if cb is StaticBody3D:
		(cb as StaticBody3D).collision_layer = 0 if grille_ouverte else 1
	if grelottin != null:
		grelottin.visible = not grille_ouverte


func descendre() -> void:
	if caves == null or not grille_ouverte:
		return
	var d: Node = main.get("donjon_v35")
	if d != null and d.get("_busy") == true:
		return
	if planete.en_rover():
		return
	await caves.enter()


func trouvailles() -> Dictionary:
	var t: Dictionary = {"etincelles_pogo": 1 if recompense else 0, "pogo": 1 if visite else 0, "glaciere": 1 if visite_glaciere else 0,
		"glaciere_ouverte": 1 if grille_ouverte else 0}
	if caves != null:
		t.merge(caves.trouvailles())
	return t


## À chaque image sur Ysmara : la première visite de la ville, les étincelles qui dansent.
func tick(delta: float, joueur: Vector3) -> void:
	if ville == null:
		return
	_horloge += delta
	for i in range(_etincelles.size()):
		var n: Node3D = _etincelles[i][0]
		if n.visible:
			n.position.y = (ville.cordes[i] as Vector3).y + 1.0 + sin(_horloge * 1.7 + i * 1.3) * 0.18
	# V252 : le guetteur de la Glacière ne bouge que si l'on est dans le quartier
	if grelottin != null and not grille_ouverte and ville.dans_glaciere(joueur):
		grelottin.tick(delta, joueur)
	if visite and visite_glaciere:
		return
	_visite_t += delta
	if _visite_t > 0.5:
		_visite_t = 0.0
		if not visite and ville.contains(joueur) and Vector2(joueur.x - ville.centre.x, joueur.z - ville.centre.z).length() < 95.0:
			visite = true
			planete.dire("Pogo-les-Glaces, la ville des Givrés. Des têtes rondes et jaunes, des crêtes, du cuir clouté… Ils sont faits comme toi. Et ils te regardent tous.", 9.0)
		elif not visite_glaciere and ville.zone_at(joueur) == "po_glaciere" and joueur.x < ville.centre.x - 104.0:
			visite_glaciere = true
			planete.dire("Le quartier de la Glacière : la ville a grandi hors de son rempart. Une rue de maisons en briques de glace, une patinoire, et tout au bout, sous une butte de neige, la vieille Glacière des ancêtres.", 10.0)


func regler_nuit(n: float) -> void:
	if ville != null:
		ville.regler_nuit(n)


func serialize() -> Dictionary:
	return {"ramassees": ramassees.duplicate(), "recompense": recompense, "visite": visite, "visite_glaciere": visite_glaciere, "grille_vue": grille_vue,
		"grille_ouverte": grille_ouverte, "caves": caves.serialize() if caves != null else _caves_data.duplicate(true)}


func load_data(d: Dictionary) -> void:
	var a: Variant = d.get("ramassees", [])
	ramassees = [false, false, false, false, false]
	if a is Array:
		for i in range(mini((a as Array).size(), 5)):
			ramassees[i] = bool(a[i])
	recompense = bool(d.get("recompense", false))
	visite = bool(d.get("visite", false))
	visite_glaciere = bool(d.get("visite_glaciere", false))
	grille_vue = int(d.get("grille_vue", 0))
	grille_ouverte = bool(d.get("grille_ouverte", false))
	var cv: Variant = d.get("caves", {})
	_caves_data = (cv as Dictionary).duplicate(true) if cv is Dictionary else {}
	if caves != null:
		caves.load_data(_caves_data)
	_appliquer_grille()
	if not _etincelles.is_empty():
		_peindre()
		_eclat_soleil()
