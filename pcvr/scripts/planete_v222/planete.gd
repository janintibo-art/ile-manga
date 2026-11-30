extends Node3D
## V222 : Ysmara, la planète plate des Lumens — le chef d'orchestre.
##
## On part du Spatioport d'Astralys, à bord du Vaisseau des Lumens posé sur l'aire d'envol (« E : partir
## pour Ysmara », deux fois pour confirmer). Le voyage (voyage.gd) dure moins d'une minute. Au saut, notre
## monde s'endort : tous ses décors, ses habitants, sa mer, sa faune sont éteints (plus rien n'y tourne,
## plus rien n'y est dessiné) ; seuls restent éveillés le héros, son inventaire, ses armes et sa magie,
## l'interface, l'horloge et les sons. Ysmara se construit au même moment (sol.gd, ciel.gd) : sa carte est
## livrée avec le jeu, rien ne se calcule longtemps. Au retour, le saut réveille notre monde.
##
## Ysmara est posée à 8 km au sud de notre monde : aucune de ses zones, aucun de ses lieux ne s'y
## déclenche. Tomber dans le vide (au bord du disque, dans les gouffres des récifs) ramène au dernier
## endroit sûr.
##
## Ce que sauvegarde une partie : où l'on est (« terre » ou « ysmara »), le nombre de voyages.

const Sol = preload("res://scripts/planete_v222/sol.gd")
const Ciel = preload("res://scripts/planete_v222/ciel.gd")
const Voyage = preload("res://scripts/planete_v222/voyage.gd")
const Decor = preload("res://scripts/planete_v222/decor.gd")
const Nyctals = preload("res://scripts/planete_v222/nyctals.gd")
const Givres = preload("res://scripts/planete_v222/givres.gd")
const CENTRE := Vector3(0.0, 0.0, 8000.0)
const AIRE := Vector3(0.0, 8.0, 8000.0)          # l'aire d'atterrissage, au cœur du cratère
## Ce qui reste éveillé quand notre monde s'endort (les systèmes, pas les décors).
const EVEILLES := ["Portee_v192", "Socle_VR_v205", "Joueur_ecran", "Heros_PC", "Physique_Quest3", "Physique_PC",
	"Combat_v28", "Combat_fx_v129", "Magie_v219", "Coups_v221", "Coups_v141", "Indicateurs_v130", "Inventaire_v28",
	"Heros_v28", "Dialogue_v31", "Trainee_v34", "Bruitages_v50", "Musique_v51", "Temps_v56", "Journal_v56",
	"Teleportation_v58", "Progression_v63", "Pouvoirs_v63", "Bavardages_v65", "Sorts_v67", "Elements_v143",
	"Cibles_v144", "Roue_v145", "Roue_armes_v220", "Testeur_v78", "Deblocage_v176", "Manette_v74", "Popularite_v120",
	"Jeux_v147", "Chargement_v131", "Planete_v222"]
## Éveillés, mais leurs décors s'endorment (ils tiennent des choses dont tout le jeu se sert).
const EVEILLES_VIDES := {"Temple_englouti_v35": ["_vr_hint"]}
## Ces systèmes-là travaillent sur les décors de notre monde : ils s'endorment avec lui.
const ENDORMIS_AUSSI := ["Allege_loin_v211", "Cache_v215", "Veille_v218"]

var main: Node
var sol: Node3D
var ciel: Node3D
var decor: Node3D
var nyctals: Node3D                 # V223 : Mycélia et ses habitants
var _nyctals_data: Dictionary = {}
var givres: Node3D                  # V224 : Pogo-les-Glaces et ses habitants, le peuple du héros
var _givres_data: Dictionary = {}
var voyage: Node3D
var lieu: String = "terre"          # "terre", "aller", "ysmara", "retour"
var voyages: int = 0
var construite: bool = false
var _endormis: Array = []           # [nœud, process_mode, visible ou -1]
var _we: WorldEnvironment
var _env_terre: Environment
var _soleil_terre: DirectionalLight3D
var _far: Array = []                # [caméra, far] d'avant le voyage
var _confirme_t: float = -100.0
var _sur: Vector3 = AIRE            # le dernier endroit sûr (pour qui tombe dans le vide)
var _sur_t: float = 0.0
var _clock: float = 0.0
var _aire_terre: Vector3 = Vector3.INF


func _init() -> void:
	name = "Planete_v222"


func setup(m: Node) -> void:
	main = m
	for c in main.get_children():
		if c is WorldEnvironment and _we == null:
			_we = c
		if c is DirectionalLight3D and str(c.name) == "Soleil_v24":
			_soleil_terre = c
	voyage = Voyage.new()
	voyage.name = "Voyage_v222"
	add_child(voyage)
	voyage.setup(main)
	voyage.saut.connect(_on_saut)
	voyage.arrive.connect(_on_arrive)
	_poser_a_astralys()


## L'aire d'envol du Spatioport d'Astralys (là où attend le vaisseau).
func aire_terre() -> Vector3:
	if _aire_terre != Vector3.INF:
		return _aire_terre
	var a: Node = main.get("astralys_v76")
	if a != null and a.get("city") != null and a.city != null and (a.city.get("objets") as Dictionary).has("aire_envol"):
		_aire_terre = (a.city.objets["aire_envol"] as Vector3) + Vector3.UP * 0.35
	else:
		_aire_terre = Vector3(-560.0, 381.0, -560.0)
	return _aire_terre


func _poser_a_astralys() -> void:
	voyage.vaisseau.global_transform = Transform3D(Basis(Vector3.UP, 0.6), aire_terre())
	voyage.vaisseau.visible = true


func register_interactions(d: Node) -> void:
	if d == null:
		return
	var me = self
	d._interactions.append({"id": "ysmara_partir", "pos": aire_terre() + Vector3.UP * 0.6, "radius": 7.5,
		"text": "E : monter dans le Vaisseau des Lumens (partir pour Ysmara)", "vr": "Gâchette : partir pour Ysmara",
		"call": func(): me.demander_depart(), "when": func(): return me.lieu == "terre"})
	d._interactions.append({"id": "ysmara_rentrer", "pos": AIRE + Vector3.UP * 0.6, "radius": 7.5,
		"text": "E : monter dans le Vaisseau des Lumens (rentrer chez nous)", "vr": "Gâchette : rentrer chez nous",
		"call": func(): me.demander_retour(), "when": func(): return me.lieu == "ysmara"})


func dire(texte: String, s: float = 6.0) -> void:
	if main != null and main.get("donjon_v35") != null and main.donjon_v35 != null:
		main.donjon_v35._say(texte, s)
	elif main != null and main.has_method("_show_message_v28"):
		main._show_message_v28(texte)


func sur_terre() -> bool:
	return lieu == "terre"


func en_voyage() -> bool:
	return lieu == "aller" or lieu == "retour"


# =================================================================== partir, rentrer

func demander_depart() -> void:
	if lieu != "terre":
		return
	var t: float = Time.get_ticks_msec() * 0.001
	if t - _confirme_t > 8.0:
		_confirme_t = t
		if bool(main.xr_active):
			dire("Ionie : « Le Vaisseau des Lumens part pour Ysmara, notre planète sœur, de l'autre côté du ciel. Le voyage dure moins d'une minute. » Gâchette encore une fois pour décoller.", 8.0)
		else:
			dire("Ionie : « Le Vaisseau des Lumens part pour Ysmara, notre planète sœur, de l'autre côté du ciel. Le voyage dure moins d'une minute. » E encore une fois pour décoller.", 8.0)
		voyage.preparer_terre(4.0)
		return
	_confirme_t = -100.0
	_embarquer(true)


func demander_retour() -> void:
	if lieu != "ysmara":
		return
	var t: float = Time.get_ticks_msec() * 0.001
	if t - _confirme_t > 8.0:
		_confirme_t = t
		if bool(main.xr_active):
			dire("Le Vaisseau des Lumens peut te ramener chez toi, à Astralys. Gâchette encore une fois pour décoller.", 7.0)
		else:
			dire("Le Vaisseau des Lumens peut te ramener chez toi, à Astralys. E encore une fois pour décoller.", 7.0)
		return
	_confirme_t = -100.0
	_embarquer(false)


func _embarquer(vers_ysmara: bool) -> void:
	lieu = "aller" if vers_ysmara else "retour"
	voyages += 1
	var inv: Node = main.get("inventory_v28")
	if inv != null and bool(inv.get("opened")):
		inv.close()
	var h: Node = main.get("hero_v28")
	if h != null and not bool(main.xr_active):
		h.state = "bateau"
	# on voit loin pendant le voyage
	_far.clear()
	for cam in [main.get("pc_camera"), main.get("xr_camera")]:
		if cam != null:
			_far.append([cam, (cam as Camera3D).far])
			(cam as Camera3D).far = maxf((cam as Camera3D).far, 40000.0)
	if vers_ysmara:
		voyage.partir(aire_terre(), AIRE, true)
		dire("Le vaisseau s'élève. Sous le dôme, les feux tournent de plus en plus vite…", 5.0)
	else:
		voyage.partir(AIRE, aire_terre(), false)
		dire("Le vaisseau s'élève au-dessus du cratère. Ysmara s'éloigne…", 5.0)
	_placer_passager()


## Le saut : on passe d'un monde à l'autre (l'éclair le cache).
func _on_saut() -> void:
	if lieu == "aller":
		endormir_terre()
		construire()
		montrer_ysmara(true)
		if voyage.terre != null:
			voyage.terre.visible = true
	elif lieu == "retour":
		montrer_ysmara(false)
		reveiller_terre()
		if voyage.terre != null:
			voyage.terre.visible = false


func _on_arrive() -> void:
	var vers_ysmara: bool = lieu == "aller"
	lieu = "ysmara" if vers_ysmara else "terre"
	for e in _far:
		if is_instance_valid(e[0]):
			(e[0] as Camera3D).far = float(e[1])
	_far.clear()
	# on descend à côté du vaisseau
	var v: Node3D = voyage.vaisseau
	var cote: Vector3 = v.global_transform.basis.z.normalized()
	cote.y = 0.0
	cote = cote.normalized() if cote.length() > 0.1 else Vector3.BACK
	var pied: Vector3 = v.global_position + cote * 8.5
	pied.y = hauteur(pied.x, pied.z) + 0.1 if vers_ysmara else float(main._height_at(pied.x, pied.z)) + 0.1
	if not vers_ysmara:
		# (à Astralys, l'aire est sur l'île flottante : on se pose sur l'aire elle-même, devant le vaisseau)
		pied = aire_terre() + cote * 8.5 + Vector3.UP * 0.2
	main.place_player_v35(pied, -cote)
	var h: Node = main.get("hero_v28")
	if h != null and not bool(main.xr_active) and h.has_method("leave_ride"):
		h.leave_ride()
	_sur = pied
	if vers_ysmara:
		dire("Ysmara ! Le cratère des Arrivées. Au nord, la banquise et ses aurores ; à l'est, les récifs du vide ; au sud, le désert de cristal ; à l'ouest, la jungle qui luit la nuit. Le vaisseau t'attend ici pour rentrer.", 10.0)
	else:
		dire("De retour à Astralys. Le Vaisseau des Lumens se repose sur son aire.", 5.0)


# =================================================================== le sommeil de notre monde

func endormir_terre() -> void:
	if not _endormis.is_empty():
		return
	var t0: int = Time.get_ticks_msec()
	for c in main.get_children():
		var nom: String = str(c.name)
		if c == self or nom in EVEILLES or c is CanvasLayer or c is WorldEnvironment:
			continue
		if EVEILLES_VIDES.has(nom):
			for cc in c.get_children():
				if not (str(cc.name) in (EVEILLES_VIDES[nom] as Array)):
					_endormir(cc)
			continue
		if c is Node3D or nom in ENDORMIS_AUSSI:
			_endormir(c)
	if _soleil_terre != null:
		_soleil_terre.visible = false
	print("ILE_MANGA_V222: notre monde s'endort (%d morceaux, %d ms)" % [_endormis.size(), Time.get_ticks_msec() - t0])


func _endormir(n: Node) -> void:
	var vis: int = -1
	if n is Node3D:
		vis = 1 if (n as Node3D).visible else 0
		(n as Node3D).visible = false
	_endormis.append([n, n.process_mode, vis])
	n.process_mode = Node.PROCESS_MODE_DISABLED


func reveiller_terre() -> void:
	for e in _endormis:
		var n: Node = e[0]
		if not is_instance_valid(n):
			continue
		n.process_mode = int(e[1])
		if int(e[2]) >= 0:
			(n as Node3D).visible = int(e[2]) == 1
	_endormis.clear()
	if _soleil_terre != null:
		_soleil_terre.visible = true
	print("ILE_MANGA_V222: notre monde se réveille")


func terre_endormie() -> bool:
	return not _endormis.is_empty()


# =================================================================== Ysmara

func construire() -> void:
	if construite:
		return
	var t0: int = Time.get_ticks_msec()
	sol = Sol.new()
	sol.name = "Sol_ysmara"
	add_child(sol)
	if not sol.charger(CENTRE):
		push_error("V222 : la carte d'Ysmara ne se charge pas")
		return
	sol.construire()
	decor = Decor.new()
	decor.name = "Decor_ysmara"
	add_child(decor)
	decor.setup(sol)
	# V223 : la première ville, Mycélia (ses habitants naissent un par image)
	nyctals = Nyctals.new()
	add_child(nyctals)
	nyctals.setup(main, self)
	nyctals.load_data(_nyctals_data)
	nyctals.construire(sol, decor)
	nyctals.register_interactions(main.get("donjon_v35"))
	# V224 : la ville des Givrés, sur la banquise
	givres = Givres.new()
	add_child(givres)
	givres.setup(main, self)
	givres.load_data(_givres_data)
	givres.construire(sol, decor)
	givres.register_interactions(main.get("donjon_v35"))
	ciel = Ciel.new()
	ciel.name = "Ciel_ysmara"
	add_child(ciel)
	ciel.construire(_we.environment if _we != null else null, _soleil_terre, sol.bruit)
	construite = true
	print("ILE_MANGA_V222: Ysmara construite en %d ms" % (Time.get_ticks_msec() - t0))


## Ysmara visible (son sol, son ciel, sa lumière) ou cachée (on est chez nous).
func montrer_ysmara(oui: bool) -> void:
	if not construite:
		return
	sol.visible = oui
	sol.process_mode = Node.PROCESS_MODE_INHERIT if oui else Node.PROCESS_MODE_DISABLED
	decor.visible = oui
	nyctals.visible = oui
	nyctals.process_mode = Node.PROCESS_MODE_INHERIT if oui else Node.PROCESS_MODE_DISABLED
	givres.visible = oui
	givres.process_mode = Node.PROCESS_MODE_INHERIT if oui else Node.PROCESS_MODE_DISABLED
	ciel.visible = oui
	if _we != null:
		if oui:
			if _env_terre == null:
				_env_terre = _we.environment
			_we.environment = ciel.env
		elif _env_terre != null:
			_we.environment = _env_terre
			_env_terre = null


## La hauteur du sol d'Ysmara (monde) ; main._height_at passe par ici quand on y est.
func hauteur(x: float, z: float) -> float:
	if not construite:
		return 0.0
	return sol.hauteur(x, z)


## main._height_at demande-t-il Ysmara ? (quand notre monde dort et qu'on est près d'Ysmara)
func reprend_hauteur(x: float, z: float) -> bool:
	return construite and terre_endormie() and absf(z - CENTRE.z) < 2600.0 and absf(x - CENTRE.x) < 2600.0


# =================================================================== chaque image

## Pendant le voyage : main l'appelle à la place des déplacements du héros.
func ride_tick(delta: float) -> void:
	if not voyage.en_cours:
		return
	if lieu == "aller" and not voyage.carte_terre_prete:
		voyage.preparer_terre(2.5)
	var p: Vector3 = voyage.avancer(delta)
	if construite and sol.visible:
		var c: Vector3 = p
		# (de haut, les anneaux se centrent sur le disque : on le voit en entier)
		var d := Vector2(c.x - CENTRE.x, c.z - CENTRE.z)
		if d.length() > 1800.0:
			d = d.normalized() * 1800.0
		sol.suivre(Vector3(CENTRE.x + d.x, c.y, CENTRE.z + d.y))
		ciel.espace = voyage.espace()
		_ciel_tick(delta)
		# (pendant la descente, les décors du cratère se construisent : à l'arrivée, tout est là)
		if lieu == "aller":
			decor.suivre(AIRE, 3.0)
			# (un habitant par image : d'abord ceux de Mycélia, puis ceux de Pogo-les-Glaces)
			if nyctals.en_attente() > 0:
				nyctals.pas()
			else:
				givres.pas()
	if voyage.en_cours:
		_placer_passager()


func _placer_passager() -> void:
	var v: Node3D = voyage.vaisseau
	var at: Vector3 = v.place_passager()
	if bool(main.xr_active):
		var cam_local: Vector3 = main.xr_camera.position
		var off: Vector3 = Basis(Vector3.UP, main.xr_origin.rotation.y) * Vector3(cam_local.x, 0.0, cam_local.z)
		main.xr_origin.position = Vector3(at.x - off.x, at.y, at.z - off.z)
		main.vr_body.global_position = at + Vector3.UP * 0.5
		main.vr_body.velocity = Vector3.ZERO
		voyage.placer_eclair(main.xr_camera.global_position)
	else:
		main.pc_root.position = at
		main.pc_body.global_position = at + Vector3.UP * 0.5
		main.pc_body.velocity = Vector3.ZERO
		var h: Node = main.get("hero_v28")
		if h != null:
			h.state = "bateau"
			h.fall_top = at.y
			if h.get("hero") != null and h.hero != null:
				h.hero.global_position = at
		if main.pc_camera != null:
			voyage.placer_eclair(main.pc_camera.global_position)


func _ciel_tick(delta: float) -> void:
	_clock += delta
	var tp: Node = main.get("temps_v56")
	var heure: float = float(tp.hour) if tp != null else 10.0
	ciel.regler(heure)
	ciel.avancer(delta)
	sol.regler_nuit(1.0 - ciel.jour * (1.0 - ciel.espace))
	decor.regler_nuit(1.0 - ciel.jour)
	nyctals.regler_nuit(1.0 - ciel.jour)
	givres.regler_nuit(1.0 - ciel.jour)


func _physics_process(delta: float) -> void:
	if main == null:
		return
	if not voyage.en_cours:
		voyage.vaisseau.animer(delta)
	if lieu != "ysmara" or not construite:
		return
	var p: Vector3 = main._player_pos_v27() if main.has_method("_player_pos_v27") else Vector3.ZERO
	sol.suivre(p)
	decor.suivre(p, 1.5)
	if nyctals.en_attente() > 0:
		nyctals.pas()
	else:
		givres.pas()
	nyctals.tick(delta, p)
	givres.tick(delta, p)
	ciel.espace = 0.0
	_ciel_tick(delta)
	# tombé dans le vide : on revient au dernier endroit sûr
	_sur_t += delta
	if sol.dans_le_vide(p.x, p.z) or p.y < CENTRE.y - 60.0:
		if p.y < hauteur(_sur.x, _sur.z) - 30.0 or p.y < CENTRE.y - 60.0:
			main.place_player_v35(_sur, Vector3.FORWARD)
			dire("Tu as glissé dans le vide… Les Lumens te repêchent d'un rayon de lumière.", 5.0)
	elif _sur_t > 1.0:
		_sur_t = 0.0
		var g: float = hauteur(p.x, p.z)
		if absf(p.y - g) < 1.5 and not sol.dans_le_vide(p.x + 6.0, p.z) and not sol.dans_le_vide(p.x - 6.0, p.z) \
				and not sol.dans_le_vide(p.x, p.z + 6.0) and not sol.dans_le_vide(p.x, p.z - 6.0):
			_sur = Vector3(p.x, g + 0.1, p.z)


## Un retour à la vie, un chargement de partie… sur Ysmara : on y reste, au cratère.
func point_de_retour() -> Array:
	return [AIRE + Vector3(0, 0.1, 9.0), Vector3.FORWARD]


## Ce que le joueur a trouvé sur Ysmara (pour les conversations des habitants).
func trouvailles() -> Dictionary:
	var t: Dictionary = {"ysmara": 1 if voyages > 0 else 0}
	if nyctals != null:
		t.merge(nyctals.trouvailles())
	elif bool(_nyctals_data.get("recompense", false)):
		t["lanternes_mycelia"] = 1
	if givres != null:
		t.merge(givres.trouvailles())
	elif bool(_givres_data.get("recompense", false)):
		t["etincelles_pogo"] = 1
	return t


## V224 : la musique sur Ysmara (musique_v51 le demande) : près de la Scène de Pogo-les-Glaces, le soir,
## le concert ; sinon ce qui était prévu.
func musique(prevue: String) -> String:
	if lieu == "ysmara" and givres != null and givres.concert_entendu():
		return "concert_1"
	return prevue


# =================================================================== sauvegarde

func serialize() -> Dictionary:
	var l: String = lieu
	# (une sauvegarde pendant le voyage : on la reprend à l'arrivée)
	if l == "aller":
		l = "ysmara"
	elif l == "retour":
		l = "terre"
	return {"lieu": l, "voyages": voyages, "nyctals": nyctals.serialize() if nyctals != null else _nyctals_data,
		"givres": givres.serialize() if givres != null else _givres_data}


## Après le chargement d'une partie : si elle a été sauvée sur Ysmara, on y retourne aussitôt.
func load_data(d: Dictionary) -> void:
	voyages = int(d.get("voyages", 0))
	var nd: Variant = d.get("nyctals", {})
	_nyctals_data = nd if nd is Dictionary else {}
	if nyctals != null:
		nyctals.load_data(_nyctals_data)
	var gd: Variant = d.get("givres", {})
	_givres_data = gd if gd is Dictionary else {}
	if givres != null:
		givres.load_data(_givres_data)
	var l: String = str(d.get("lieu", "terre"))
	if voyage.en_cours:
		voyage.en_cours = false
		for e in _far:
			if is_instance_valid(e[0]):
				(e[0] as Camera3D).far = float(e[1])
		_far.clear()
	if l == "ysmara":
		lieu = "ysmara"
		endormir_terre()
		construire()
		montrer_ysmara(true)
		voyage.vaisseau.global_transform = Transform3D(Basis(Vector3.UP, 0.6), AIRE)
		var p: Vector3 = main._player_pos_v27() if main.has_method("_player_pos_v27") else AIRE
		# (la partie a peut-être été sauvée ailleurs qu'ici : le joueur reste où il était, s'il est bien sur Ysmara)
		if Vector2(p.x - CENTRE.x, p.z - CENTRE.z).length() > 2100.0:
			var r: Array = point_de_retour()
			main.place_player_v35(r[0], r[1])
			p = r[0]
		sol.suivre(p)
		decor.tout_construire(p)
		nyctals.tous_nes()
		givres.tous_nes()
		_sur = p
		if voyage.terre != null:
			voyage.terre.visible = false
	else:
		lieu = "terre"
		montrer_ysmara(false)
		reveiller_terre()
		_poser_a_astralys()
		if voyage.terre != null:
			voyage.terre.visible = false
