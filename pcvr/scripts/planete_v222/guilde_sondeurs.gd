extends Node3D
## V237 : la Guilde des Sondeurs de Vertige (Ysmara) ouvre ses portes aux Peaux-tendres.
##  - L'inscription, chez Opale : l'épreuve d'entrée est la quête des cinq plaques de descente (qui sait
##    lire les récifs sait remonter). Elle donne la carte de Sondeur, au rang de Première Corde.
##  - Les rangs, les « Cordes » : Première, Deuxième, Troisième, Quatrième, Cinquième (points de Sondeur :
##    0, 40, 120, 250, 450). Les points viennent des épreuves et, bientôt, des paliers du Gouffre.
##  - La cordée (cordee.gd) : deux ou trois Sondeurs parmi les sept de la Guilde, qu'on va chercher à leur
##    table (« Viens dans ma cordée ! ») ; on en renvoie un à la Guilde (E près de lui, ou chez Opale).
##  - L'épreuve de cordée, chez Maître Silex : un nid d'araignées de cristal s'est installé dans les récifs
##    (vertige.nid) ; un fanion le signale ; on approche, elles sortent (cinq araignées et un golem) ; le nid
##    nettoyé, Silex paie (40 pièces) et donne 50 points : la Deuxième Corde.
##  - Le tableau des descentes, dans la halle (E) : le rang, la cordée, les descentes ouvertes.
##  - V238 : le Premier Palier du Gouffre (palier1.gd). Silex l'ouvre une fois l'épreuve du nid rendue ;
##    Basalte y descend la cordée dans la nacelle du Grand Treuil (ou E au pied du Treuil). La plaque du
##    palier donne 70 points : la Troisième Corde.
## Ce nœud vit sous les Éclats (il dort avec Ysmara).

const Langue = preload("res://scripts/langue_v104.gd")
const Palier1 = preload("res://scripts/planete_v222/palier1.gd")
const CORDES := ["Première Corde", "Deuxième Corde", "Troisième Corde", "Quatrième Corde", "Cinquième Corde"]
const SEUILS := [0, 40, 120, 250, 450]
const NID_SORTES := ["araignee", "araignee", "araignee", "araignee", "araignee", "golem"]
const NID_PIECES := 40
const NID_POINTS := 50
const ROLES := {"onyx": "le bouclier", "druse": "la soigneuse", "fulgurite": "la mage", "jais": "l'éclaireuse", "grenat": "le bretteur", "tuf": "le porteur", "geode": "le barde"}

var main: Node
var chef: Node                       # eclats.gd
var cordee: Node                     # cordee.gd
var state := {}
var _nid_monstres: Array = []
var _fanion: Node3D
var _tick_t: float = 0.0
var _ally_ia: Dictionary = {}
var _services_faits: bool = false
var palier: Node3D                   # V238 : le Premier Palier du Gouffre (construit à la première descente)


func setup(m: Node, c: Node, co: Node) -> void:
	main = m
	chef = c
	cordee = co
	name = "Guilde_sondeurs_v237"
	state = _fresh()
	palier = Palier1.new()
	palier.name = "Premier_palier_v238"
	add_child(palier)
	palier.setup(m, self)


func _fresh() -> Dictionary:
	return {"inscrit": false, "points": 0, "corde": 0, "contrat": "", "nid_vu": false, "cordee_vue": false, "palier1": "", "palier1_rendu": false}


func serialize() -> Dictionary:
	var d: Dictionary = state.duplicate(true)
	d["cordee"] = cordee.serialize() if cordee != null else {}
	d["palier"] = palier.serialize() if palier != null else {}
	return d


func load_data(d: Dictionary) -> void:
	state = _fresh()
	for k in state:
		if d.has(k):
			state[k] = d[k]
	if cordee != null:
		var cd: Variant = d.get("cordee", {})
		cordee.load_data(cd if cd is Dictionary else {})
	if palier != null:
		var pd: Variant = d.get("palier", {})
		palier.load_data(pd if pd is Dictionary else {})
	_nettoyer_nid()
	_peindre_fanion()


func trouvailles() -> Dictionary:
	var t: Dictionary = {"sondeur_inscrit": 1 if inscrit() else 0, "cordee_vertige": 1 if bool(state["cordee_vue"]) else 0,
		"nid_vertige": 1 if str(state["contrat"]) in ["fait", "rendu"] else 0, "corde_sondeur": int(state["corde"]) + (1 if inscrit() else 0),
		"palier1_ouvert": 1 if palier_ouvert() else 0}
	if palier != null:
		t.merge(palier.trouvailles())
	return t


## V238 : Silex a ouvert le Premier Palier (Basalte y descend la cordée).
func palier_ouvert() -> bool:
	return str(state["palier1"]) == "ouvert"


func palier_fini() -> bool:
	return palier != null and palier.fini()


## Descendre au Premier Palier, dans la nacelle du Grand Treuil.
func descendre() -> void:
	if not palier_ouvert() or palier == null:
		return
	var d: Node = main.get("donjon_v35")
	if d != null and d.get("_busy") == true:
		return
	if chef.planete.en_rover():
		return
	chef.planete.dire("Tu montes dans la nacelle. Basalte crache dans ses mains, et la manivelle se met à tourner. Trois cents tours.", 4.0)
	await get_tree().create_timer(1.0).timeout
	await palier.enter()


# =================================================================== le rang

func inscrit() -> bool:
	return bool(state["inscrit"])


func corde() -> String:
	return CORDES[int(state["corde"])]


func inscrire() -> void:
	if inscrit():
		return
	state["inscrit"] = true
	state["corde"] = 0
	var inv: Node = main.get("inventory_v28")
	if inv != null and int(inv.count("carte_sondeur")) <= 0:
		inv.add("carte_sondeur", 1)
	if main.has_method("sfx"):
		main.sfx("ui_quete")


func add_points(n: int) -> void:
	if n <= 0 or not inscrit():
		return
	state["points"] = int(state["points"]) + n
	var r: int = int(state["corde"])
	while r + 1 < SEUILS.size() and int(state["points"]) >= SEUILS[r + 1]:
		r += 1
	if main.has_method("_show_message_v28"):
		main._show_message_v28("+%d points de Sondeur" % n)
	if r > int(state["corde"]):
		state["corde"] = r
		chef.planete.dire("Opale grave une encoche de plus sur ta carte de Sondeur : te voilà %s ! Sur la place, Géode improvise déjà un couplet." % corde(), 8.0)


func _prochain() -> String:
	var r: int = int(state["corde"])
	if r + 1 >= SEUILS.size():
		return "plus rien au-dessus : la Cinquième Corde, c'est la corde de Silex"
	return "encore %d points pour la %s" % [SEUILS[r + 1] - int(state["points"]), CORDES[r + 1]]


# =================================================================== les services (Opale, Silex, Basalte, les Sondeurs)

func register_services() -> void:
	var j: Node = main.get("journal_v56")
	if j == null or _services_faits:
		return
	_services_faits = true
	_wrap(j, "opale", Callable(self, "_opale_topics"), Callable(self, "_opale_choose"))
	_wrap(j, "silex", Callable(self, "_silex_topics"), Callable(self, "_silex_choose"))
	_wrap(j, "basalte", Callable(self, "_basalte_topics"), Callable(self, "_basalte_choose"))
	for id in ROLES:
		_wrap(j, str(id), Callable(self, "_recrue_topics"), Callable(self, "_recrue_choose"))


## Notre service s'ajoute à celui qui existe déjà (comme guilde_v71._wrap).
func _wrap(journal: Node, pid: String, topics: Callable, choose: Callable) -> void:
	var prev: Variant = journal.services.get(pid, null)
	journal.add_service(pid, Callable(self, "_wrapped_topics").bind(topics, prev), Callable(self, "_wrapped_choose").bind(choose, prev))


func _wrapped_topics(npc: Node, topics: Callable, prev: Variant) -> Array:
	var out: Array = topics.call(npc)
	if prev != null:
		out += (prev[0] as Callable).call(npc)
	return out


func _wrapped_choose(npc: Node, choice: String, choose: Callable, prev: Variant) -> Dictionary:
	if choice.begins_with("q56:service:sv237_"):
		return choose.call(npc, choice)
	if prev != null:
		return (prev[1] as Callable).call(npc, choice)
	return {}


func _opale_topics(_npc: Node) -> Array:
	if not inscrit():
		return [{"id": "q56:service:sv237_inscrire", "label": "★ Je voudrais m'inscrire à la Guilde des Sondeurs"}]
	var out: Array = [{"id": "q56:service:sv237_corde", "label": "✎ Ma corde à la Guilde"}, {"id": "q56:service:sv237_qui", "label": "✎ Qui peut descendre avec moi ?"}]
	for cid in cordee.active_ids():
		out.append({"id": "q56:service:sv237_renvoyer_" + str(cid), "label": "☾ Renvoyer %s à la Guilde" % cordee.nom_de(str(cid))})
	return out


func _opale_choose(_npc: Node, choice: String) -> Dictionary:
	var key: String = choice.trim_prefix("q56:service:sv237_")
	if key == "inscrire":
		if inscrit():
			return {"texte": "Tu es déjà dans le registre, Peau-tendre. Page cent douze, tout en bas, avec un dessin de toi. Il est ressemblant.", "geste": "rire"}
		if not bool(chef.recompense):
			return {"texte": "Pour la carte de Sondeur, il y a l'épreuve : retrouver dans les récifs les cinq plaques de descente que nos Sondeurs ont perdues. Qui sait lire les récifs sait remonter. Rapporte-les toutes, et je t'inscris le jour même.", "geste": "parle"}
		inscrire()
		return {"texte": "Les cinq plaques… Tu sais lire les récifs. Alors c'est dit. (Opale grave ton nom au bas de son registre, puis sur une plaque de laiton.) Voici ta carte de Sondeur : Première Corde, comme tout le monde au début. Les Sondeurs qui cherchent une cordée sont à nos tables. Parle-leur. Deux ou trois, pas plus : une cordée trop longue s'emmêle.",
			"geste": "salut"}
	if key == "corde":
		return {"texte": "%s, %d points de Sondeur : %s. Ta cordée : %s." % [corde(), int(state["points"]), _prochain(), _cordee_texte()], "geste": "parle"}
	if key == "qui":
		var parts: Array = []
		for id in ROLES:
			parts.append("%s (%s)%s" % [cordee.nom_de(str(id)), Langue.t(str(ROLES[id])), "" if not cordee.is_active(str(id)) else " ★"])
		return {"texte": "Sept Sondeurs cherchent une cordée : %s. Ils sont à nos tables le matin et le soir, à la taverne à midi. Un conseil : quelqu'un devant, quelqu'un qui soigne." % "; ".join(parts), "geste": "parle"}
	if key.begins_with("renvoyer_"):
		var cid: String = key.trim_prefix("renvoyer_")
		var nm: String = cordee.nom_de(cid)
		cordee.dismiss(cid)
		return {"texte": "Je note : « %s, retour à la Guilde ». Sa table l'attend. Tu pourras revenir le chercher quand tu voudras." % nm, "geste": "salut"}
	return {}


func _cordee_texte() -> String:
	var noms: Array = []
	for cid in cordee.active_ids():
		noms.append(cordee.nom_de(str(cid)))
	return ", ".join(noms) if not noms.is_empty() else "personne pour l'instant"


func _silex_topics(_npc: Node) -> Array:
	if not inscrit():
		return []
	match str(state["contrat"]):
		"":
			return [{"id": "q56:service:sv237_epreuve", "label": "★ Une première descente pour ma cordée ?"}]
		"accepte":
			return [{"id": "q56:service:sv237_nid", "label": "✎ Le nid d'araignées de cristal"}]
		"fait":
			return [{"id": "q56:service:sv237_rendre", "label": "★ Le nid est nettoyé"}]
	if str(state["palier1"]) == "":
		return [{"id": "q56:service:sv237_p1_ouvrir", "label": "★ Et le premier palier du Gouffre ?"}]
	if palier_fini() and not bool(state["palier1_rendu"]):
		return [{"id": "q56:service:sv237_p1_fait", "label": "★ Mon nom est sur la plaque du premier palier"}]
	if not palier_fini():
		return [{"id": "q56:service:sv237_p1_info", "label": "✎ Le premier palier"}]
	return [{"id": "q56:service:sv237_suite", "label": "✎ Et maintenant ?"}]


func _silex_choose(_npc: Node, choice: String) -> Dictionary:
	var key: String = choice.trim_prefix("q56:service:sv237_")
	match key:
		"epreuve":
			state["contrat"] = "accepte"
			_peindre_fanion()
			var seul: String = "  Et prends au moins deux Sondeurs avec toi : seul, on ne descend pas, on tombe." if cordee.active_ids().size() < 2 else ""
			if main.has_method("_show_message_v28"):
				main._show_message_v28("Épreuve de cordée : nettoyer le nid d'araignées de cristal")
			return {"texte": "Le Gouffre, pas encore. D'abord, l'épreuve de cordée. Des araignées de cristal ont fait leur nid dans les récifs, %s, à %d mètres d'ici. Jais a planté un fanion rouge à côté. Nettoie-le avec ta cordée, et reviens me voir." % [_direction(nid()), int(_dist_nid())] + seul,
				"geste": "parle"}
		"nid":
			return {"texte": "Le nid est %s, à %d mètres : cherche le fanion rouge. Elles sortent quand on approche. Elles sont rapides, elles mordent, et le golem qui dort au milieu n'aime pas qu'on le réveille." % [_direction(nid()), int(_dist_nid())], "geste": "parle"}
		"rendre":
			state["contrat"] = "rendu"
			_peindre_fanion()
			var inv: Node = main.get("inventory_v28")
			if inv != null:
				inv.add("piece", NID_PIECES)
			get_tree().create_timer(0.6).timeout.connect(func(): add_points(NID_POINTS))
			return {"texte": "Jais est passée voir : plus une patte. Bien. Une cordée qui revient entière d'un nid, c'est une cordée. Voici %d pièces, et %d points de Sondeur : Opale grave déjà ton encoche." % [NID_PIECES, NID_POINTS],
				"geste": "salut"}
		"p1_ouvrir":
			state["palier1"] = "ouvert"
			if main.has_method("_show_message_v28"):
				main._show_message_v28("Le Premier Palier du Gouffre est ouvert : Basalte descend la cordée")
			return {"texte": "Basalte a fini ses cordes. Trois cents, une par une : je l'ai entendu compter toute la nuit. Le premier palier est ouvert pour ta cordée. Va voir Basalte au Grand Treuil. En bas : la Galerie des Lampes, la Salle des Échos, le Pont, et la Sentinelle qui garde la plaque. Grave ton nom dessus, et reviens.",
				"geste": "parle"}
		"p1_info":
			return {"texte": "Au premier palier, les portes ne s'ouvrent pas avec les mains. Une veut de la lumière, une autre… Fulgurite te dira. Ou plutôt, elle ne te dira rien : c'est toute l'histoire. Et méfie-toi de la Sentinelle : elle a l'air d'un tas de cailloux. Ce n'en est pas un.",
				"geste": "parle"}
		"p1_fait":
			state["palier1_rendu"] = true
			return {"texte": "Je sais. Opale l'a déjà recopié dans le registre : ton nom, sous celui de Géode. Le premier palier, c'est là que la plupart des Sondeurs s'arrêtent. Pas toi. Le deuxième palier ? Basalte doit d'abord changer six cents cordes. Laisse-lui le temps.",
				"geste": "salut"}
		"suite":
			return {"texte": "Le deuxième palier. Six cents tours de manivelle, et des cordes neuves. Basalte s'y est mis ; moi, j'ai mis Quartz sur la carte. D'ici là, retourne au premier quand tu veux : les araignées reviennent toujours. Une cordée, ça s'entretient.", "geste": "parle"}
	return {}


func _basalte_topics(_npc: Node) -> Array:
	if not inscrit():
		return []
	if palier_ouvert():
		return [{"id": "q56:service:sv237_descendre", "label": "★ Descends-nous au premier palier"}]
	return [{"id": "q56:service:sv237_nacelle", "label": "✎ La nacelle, pour ma cordée ?"}]


func _basalte_choose(_npc: Node, choice: String) -> Dictionary:
	if choice.ends_with("_descendre") and palier_ouvert():
		get_tree().create_timer(0.6).timeout.connect(func(): descendre())
		var seul: String = "  … Seul ? Bon. La nacelle ne juge pas." if cordee.active_ids().is_empty() else ""
		return {"texte": "… Monte. Tiens-toi au bord. Trois cents tours. Je compte. En bas, la corde d'appel : tu tires, la cloche sonne ici, je te remonte." + seul, "geste": "parle", "fin": true}
	return {"texte": "… Pas encore. Je change les cordes du Treuil. Trois cents. Une par une. … Quand Silex ouvrira le premier palier, je te descendrai. Toi et ta cordée. Doucement.", "geste": "parle"}


func _recrue_topics(npc: Node) -> Array:
	var id: String = str(npc.profile.get("id", ""))
	if not ROLES.has(id) or cordee == null or cordee.is_active(id):
		return []
	return [{"id": "q56:service:sv237_viens", "label": "★ Viens dans ma cordée !"}]


func _recrue_choose(npc: Node, _choice: String) -> Dictionary:
	var id: String = str(npc.profile.get("id", ""))
	if not inscrit():
		return {"texte": "Sans carte de Sondeur, personne ne descend avec toi. C'est la règle, et c'est Opale qui la tient. Va la voir, à la Guilde : elle t'expliquera l'épreuve.", "geste": "parle"}
	if cordee.active_ids().size() >= cordee.MAX:
		return {"texte": "Ta cordée est complète : trois, c'est le plus long qu'une corde supporte. Renvoie quelqu'un à la Guilde d'abord.", "geste": "parle"}
	var arr: Array = _ligne(id, "recruter")
	cordee.saluer = false
	cordee.recruit(id)
	cordee.saluer = true
	state["cordee_vue"] = true
	return {"texte": str(arr[randi() % arr.size()]) if not arr.is_empty() else "Corde tendue !", "geste": "salut", "fin": true}


func _ligne(id: String, cle: String) -> Array:
	var cm: Dictionary = load("res://scripts/pnj/sondeurs_textes_v237.gd").get_script_constant_map()
	return ((cm.get("TEXTES", {}) as Dictionary).get(id, {}) as Dictionary).get(cle, [])


# =================================================================== les invites

func register_interactions(d: Node) -> void:
	if d == null or chef == null or chef.ville == null:
		return
	var me = self
	var sp: Dictionary = chef.spot("guilde_tableau")
	if not sp.is_empty():
		d._interactions.append({"id": "tableau_descentes_v237", "pos": (sp["pos"] as Vector3) - (sp["face"] as Vector3) * 0.8 + Vector3.UP * 1.0, "radius": 2.2,
			"text": "E : lire le tableau des descentes", "vr": "Gâchette : lire le tableau des descentes",
			"call": func(): me.lire_tableau(), "when": func(): return me.chef.planete.lieu == "ysmara"})
	# V238 : au pied du Grand Treuil, la nacelle (une fois le premier palier ouvert)
	var tr: Variant = (chef.ville.objets as Dictionary).get("treuil", null)
	if tr is Vector3:
		d._interactions.append({"id": "treuil_descendre_v238", "pos": (tr as Vector3) + Vector3.UP * 1.0, "radius": 4.0,
			"text": "E : descendre au premier palier (la nacelle de Basalte)", "vr": "Gâchette : descendre au premier palier (la nacelle de Basalte)",
			"call": func(): me.descendre(), "when": func(): return me.chef.planete.lieu == "ysmara" and me.palier_ouvert() and not me.chef.planete.en_rover()})
	_ally_ia = {"id": "cordee_renvoyer_v237", "pos": Vector3(0, -9999, 0), "radius": 1.3, "text": "E : renvoyer ce Sondeur à la Guilde",
		"vr": "Gâchette : renvoyer ce Sondeur à la Guilde", "call": func(): me._renvoyer_proche(), "when": func(): return me._proche() != ""}
	d._interactions.append(_ally_ia)


## Le tableau : des lignes séparées par deux espaces (chacune se traduit à part).
func lire_tableau() -> void:
	var l: Array = ["Le tableau des descentes."]
	if not inscrit():
		l.append("Une ligne à la craie, tout en haut : « Peaux-tendres : voir Opale. L'épreuve d'entrée, ce sont les cinq plaques perdues. »")
	else:
		l.append("%s, %d points (%s). Ta cordée : %s." % [corde(), int(state["points"]), _prochain(), _cordee_texte()])
		match str(state["contrat"]):
			"":
				l.append("« Épreuve de cordée : voir Maître Silex. »")
			"accepte":
				l.append("« Le nid d'araignées de cristal, %s, à %d mètres. Fanion rouge. »" % [_direction(nid()), int(_dist_nid())])
			"fait":
				l.append("« Le nid : nettoyé. Voir Maître Silex. »")
			_:
				l.append("« Le nid : nettoyé par ta cordée. »")
		if palier_fini():
			l.append("Plus bas : « Premier palier du Gouffre — ton nom est sur la plaque. »")
		elif palier_ouvert():
			l.append("Plus bas : « Premier palier du Gouffre — ouvert : voir Basalte, au Grand Treuil. »")
		elif str(state["contrat"]) == "rendu":
			l.append("Plus bas : « Premier palier du Gouffre — voir Maître Silex. »")
		else:
			l.append("Plus bas : « Premier palier du Gouffre — fermé : la nacelle est à l'entretien. »")
	chef.planete.dire("  ".join(l), 10.0)


func _proche() -> String:
	if cordee == null or chef == null or chef.planete.lieu != "ysmara":
		return ""
	return str(cordee.nearest_ally(1.3))


func _renvoyer_proche() -> void:
	var id: String = _proche()
	if id == "":
		return
	var nm: String = cordee.nom_de(id)
	cordee.dismiss(id)
	chef.planete.dire("%s rentre à la Guilde de Vertige. Sa table l'attend." % nm, 4.0)


# =================================================================== le nid d'araignées de cristal

func nid() -> Vector3:
	return chef.ville.nid if chef != null and chef.ville != null else Vector3.ZERO


func _dist_nid() -> float:
	if chef == null or chef.ville == null:
		return 0.0
	var c: Vector3 = chef.ville.centre
	return Vector2(nid().x - c.x, nid().z - c.z).length()


## « au nord-est de Vertige » : la direction du point vu depuis la ville (le nord : -z).
func _direction(p: Vector3) -> String:
	var c: Vector3 = chef.ville.centre
	var a: float = rad_to_deg(atan2(p.x - c.x, -(p.z - c.z)))
	var noms: Array = ["au nord de la ville", "au nord-est de la ville", "à l'est de la ville", "au sud-est de la ville", "au sud de la ville", "au sud-ouest de la ville",
		"à l'ouest de la ville", "au nord-ouest de la ville"]
	return str(noms[int(round(fposmod(a, 360.0) / 45.0)) % 8])


func _peindre_fanion() -> void:
	if chef == null or chef.ville == null:
		return
	if _fanion == null:
		_fanion = Node3D.new()
		_fanion.name = "Fanion_nid"
		add_child(_fanion)
		var bois := StandardMaterial3D.new()
		bois.albedo_color = Color(0.2, 0.18, 0.2)
		bois.roughness = 0.7
		var rouge := StandardMaterial3D.new()
		rouge.albedo_color = Color(0.85, 0.15, 0.12)
		rouge.emission_enabled = true
		rouge.emission = Color(0.9, 0.2, 0.15)
		rouge.emission_energy_multiplier = 0.6
		rouge.cull_mode = BaseMaterial3D.CULL_DISABLED
		var mat := CylinderMesh.new()
		mat.top_radius = 0.06
		mat.bottom_radius = 0.08
		mat.height = 5.0
		var mi := MeshInstance3D.new()
		mi.mesh = mat
		mi.material_override = bois
		mi.position = Vector3(0, 2.5, 0)
		_fanion.add_child(mi)
		var drap := PrismMesh.new()
		drap.size = Vector3(1.6, 0.9, 0.02)
		var mf := MeshInstance3D.new()
		mf.name = "Drapeau"
		mf.mesh = drap
		mf.material_override = rouge
		mf.position = Vector3(0.8, 4.4, 0)
		mf.rotation = Vector3(0, 0, -PI * 0.5)
		_fanion.add_child(mf)
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.4, 0.3)
		l.omni_range = 14.0
		l.light_energy = 1.4
		l.shadow_enabled = false
		l.position = Vector3(0, 4.6, 0)
		_fanion.add_child(l)
		_fanion.global_position = _au_sol(nid() + Vector3(4.0, 0, 0))
	_fanion.visible = str(state["contrat"]) == "accepte"


## Un point posé sur le sol d'Ysmara (celui de la ville : il existe dès sa construction).
func _au_sol(p: Vector3) -> Vector3:
	var sol: Variant = chef.ville.get("sol") if chef != null and chef.ville != null else null
	if sol != null:
		return Vector3(p.x, float(sol.hauteur(p.x, p.z)), p.z)
	return p


func _nettoyer_nid() -> void:
	for m in _nid_monstres:
		if is_instance_valid(m):
			(m as Node).queue_free()
	_nid_monstres.clear()


## V238 : près du nid, quand ses monstres sont sortis : monstres_v36 les réveille (avant, sur Ysmara, ils
## restaient figés : rien ne disait au gestionnaire des monstres que l'endroit était dangereux).
func zone_hostile(p: Vector3) -> bool:
	if _nid_monstres.is_empty() or nid_vivants() == 0:
		return false
	return Vector2(p.x - nid().x, p.z - nid().z).length() < 80.0


func nid_vivants() -> int:
	var n: int = 0
	for m in _nid_monstres:
		if is_instance_valid(m) and str(m.get("state")) != "mort":
			n += 1
	return n


func _lacher_nid() -> void:
	var ms: Node = main.get("monstres_v36")
	if ms == null or not ms.has_method("spawn_extra"):
		return
	var c: Vector3 = nid()
	for i in range(NID_SORTES.size()):
		var a: float = TAU * float(i) / NID_SORTES.size()
		var r: float = 0.0 if str(NID_SORTES[i]) == "golem" else 5.0
		var p: Vector3 = _au_sol(c + Vector3(cos(a) * r, 0, sin(a) * r)) + Vector3(0, 0.3, 0)
		var m: Node3D = ms.spawn_extra(str(NID_SORTES[i]), p)
		if m != null:
			_nid_monstres.append(m)
	if not bool(state["nid_vu"]):
		state["nid_vu"] = true
		chef.planete.dire("Le cristal du nid craque : des araignées de cristal en sortent, et au milieu, quelque chose de beaucoup plus gros se déplie.", 6.0)


func tick(delta: float, joueur: Vector3) -> void:
	_tick_t -= delta
	if _ally_ia.size() > 0 and cordee != null:
		var id: String = _proche()
		var a: Node3D = cordee.get_ally(id) if id != "" else null
		_ally_ia["pos"] = a.global_position if a != null else Vector3(0, -9999, 0)
	if _tick_t > 0.0:
		return
	_tick_t = 0.5
	if str(state["contrat"]) != "accepte" or chef == null or chef.ville == null:
		return
	if _fanion != null and _fanion.visible:
		var dr: Node3D = _fanion.get_node_or_null("Drapeau")
		if dr != null:
			dr.rotation.y = sin(Time.get_ticks_msec() * 0.0015) * 0.25
	var d: float = Vector2(joueur.x - nid().x, joueur.z - nid().z).length()
	if _nid_monstres.is_empty():
		if d < 40.0:
			_lacher_nid()
		return
	if nid_vivants() == 0:
		_nid_monstres.clear()
		state["contrat"] = "fait"
		_peindre_fanion()
		chef.planete.dire("Le nid est nettoyé. Plus une patte ne bouge dans le cristal. Maître Silex voudra l'entendre de ta bouche.", 7.0)
		if main.has_method("sfx"):
			main.sfx("ui_quete")
	elif d > 220.0:
		# on s'est éloigné : le nid se referme (elles ressortiront au retour)
		_nettoyer_nid()
