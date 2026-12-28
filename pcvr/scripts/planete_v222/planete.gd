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
const Brins = preload("res://scripts/planete_v222/brins.gd")
const Airs = preload("res://scripts/planete_v222/airs.gd")
const Nyctals = preload("res://scripts/planete_v222/nyctals.gd")
const Givres = preload("res://scripts/planete_v222/givres.gd")
const Trognes = preload("res://scripts/planete_v222/trognes.gd")
const Eclats = preload("res://scripts/planete_v222/eclats.gd")
const Blobs = preload("res://scripts/planete_v222/blobs.gd")
## Extension « Lunegarde » : la cité flottante des hommes-loups (ext_lunegarde/)
const Lunegarde = preload("res://scripts/ext_lunegarde/lunegarde.gd")
const Rover = preload("res://scripts/planete_v222/rover.gd")
const Eau = preload("res://scripts/planete_v268/marea.gd")       # V268 : Maréa, la planète-océan
const CENTRE := Vector3(0.0, 0.0, 8000.0)
const AIRE := Vector3(0.0, 8.0, 8000.0)          # l'aire d'atterrissage, au cœur du cratère
const GARAGE := Vector3(13.0, 0.0, 7994.0)       # V225 : là où le Bourlingueur (le 4x4 lunaire) attend, près du vaisseau
## Ce qui reste éveillé quand notre monde s'endort (les systèmes, pas les décors).
const EVEILLES := ["Portee_v192", "Socle_VR_v205", "Joueur_ecran", "Heros_PC", "Physique_Quest3", "Physique_PC",
	"Combat_v28", "Combat_fx_v129", "Magie_v219", "Coups_v221", "Coups_v141", "Indicateurs_v130", "Inventaire_v28",
	"Heros_v28", "Dialogue_v31", "Trainee_v34", "Bruitages_v50", "Musique_v51", "Temps_v56", "Journal_v56",
	"Teleportation_v58", "Progression_v63", "Pouvoirs_v63", "Bavardages_v65", "Sorts_v67", "Elements_v143",
	"Cibles_v144", "Roue_v145", "Roue_armes_v220", "Testeur_v78", "Deblocage_v176", "Manette_v74", "Popularite_v120",
	"Jeux_v147", "Chargement_v131", "Planete_v222", "Maisons_v81", "Monstres_v36", "Prises_v247",
	"Peche_v32"]   # V275 : la pêche (sur Maréa, on pêche ; avant, elle dormait avec notre monde : la ligne restait en l'air)
## Éveillés, mais leurs décors s'endorment (ils tiennent des choses dont tout le jeu se sert).
const EVEILLES_VIDES := {"Temple_englouti_v35": ["_vr_hint"]}
## Ces systèmes-là travaillent sur les décors de notre monde : ils s'endorment avec lui.
## V284 : plus la veille (V218). Endormie avec notre monde, elle laissait les cent habitants d'Ysmara, leurs visages
## et leurs particules se calculer à chaque image, où que soit le joueur. Elle reste éveillée ici aussi : les habitants
## de chez nous (leur île est à l'arrêt) ne sont pas visités, ceux d'ici passent au ralenti loin du joueur.
const ENDORMIS_AUSSI := ["Allege_loin_v211", "Cache_v215"]

var main: Node
var sol: Node3D
var ciel: Node3D
var decor: Node3D
var nyctals: Node3D                 # V223 : Mycélia et ses habitants
var _nyctals_data: Dictionary = {}
var givres: Node3D                  # V224 : Pogo-les-Glaces et ses habitants, le peuple du héros
var _givres_data: Dictionary = {}
var trognes: Node3D                 # V227 : Grouillebourg, la ville des monstres (gobelins, ogres, trolls…)
var _trognes_data: Dictionary = {}
var eclats: Node3D                  # V236 : Vertige, la ville des Éclats (le peuple des aventuriers)
var _eclats_data: Dictionary = {}
var blobs: Node3D                   # V257 : Haute-Gelée, l'île des Blobs, qui flotte au-dessus du cratère
var _blobs_data: Dictionary = {}
var lunegarde: Node3D               # Extension : Lunegarde, la cité flottante des hommes-loups (au sud-ouest)
var _lunegarde_data: Dictionary = {}
var airs: Node3D                    # V226 : les spores, le sable, les flocons, les lucioles
var brins: Node3D                   # V226 : les petites choses du sol, autour du joueur
var rover: Node3D                   # V225 : le Bourlingueur, le 4x4 lunaire
var _rover_data: Dictionary = {}
var _rover_inter: Dictionary = {}
var voyage: Node3D
var lieu: String = "terre"          # "terre", "aller", "ysmara", "retour" ; V268 : "aller_eau", "eau", "retour_eau" (Maréa)
var eau: Node3D                     # V268 : Maréa, la planète-océan (marea.gd) ; elle se construit au premier voyage
var _eau_data: Dictionary = {}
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
	eau = Eau.new()
	add_child(eau)
	eau.setup(main, self)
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
	# V268 : le vaisseau a deux destinations (Ysmara, Maréa) : on choisit en montant
	d._interactions.append({"id": "ysmara_partir", "pos": aire_terre() + Vector3.UP * 0.6, "radius": 7.5,
		"text": "E : monter dans le Vaisseau des Lumens (Ysmara ou Maréa)", "vr": "Gâchette : monter dans le Vaisseau des Lumens",
		"call": func(): me.choisir_destination(), "when": func(): return me.lieu == "terre"})
	d._interactions.append({"id": "ysmara_rentrer", "pos": AIRE + Vector3.UP * 0.6, "radius": 7.5,
		"text": "E : monter dans le Vaisseau des Lumens (rentrer chez nous)", "vr": "Gâchette : rentrer chez nous",
		"call": func(): me.demander_retour(), "when": func(): return me.lieu == "ysmara"})
	# V225 : le Bourlingueur (ce point suit le 4x4 : voir _physics_process)
	_rover_inter = {"id": "ysmara_rover", "pos": GARAGE + Vector3.UP * 8.6, "radius": 3.6,
		"text": "E : monter dans le Bourlingueur (le 4x4 lunaire)", "vr": "Gâchette : conduire le Bourlingueur",
		"call": func(): me.monter_rover(), "when": func(): return me.lieu == "ysmara" and me.rover != null and not me.rover.conduit}
	d._interactions.append(_rover_inter)
	d._interactions.append({"id": "ysmara_rover_appel", "pos": GARAGE + Vector3.UP * 8.6, "radius": 4.0,
		"text": "E : faire revenir le Bourlingueur ici", "vr": "Gâchette : faire revenir le Bourlingueur",
		"call": func(): me.rappeler_rover(), "when": func(): return me.lieu == "ysmara" and me.rover != null and not me.rover.conduit and me.rover.global_position.distance_to(me.garage()) > 40.0})


func dire(texte: String, s: float = 6.0) -> void:
	if main != null and main.get("donjon_v35") != null and main.donjon_v35 != null:
		main.donjon_v35._say(texte, s)
	elif main != null and main.has_method("_show_message_v28"):
		main._show_message_v28(texte)


func sur_terre() -> bool:
	return lieu == "terre"


func en_voyage() -> bool:
	return lieu == "aller" or lieu == "retour" or lieu == "aller_eau" or lieu == "retour_eau"


## V268 : est-on sur Maréa (ou en route vers elle, ou en train d'en revenir) ?
func vers_eau() -> bool:
	return lieu == "eau" or lieu == "aller_eau" or lieu == "retour_eau"


## Ce qu'on dit à qui appelle son aéronef loin de chez nous.
func dit_aeronef() -> String:
	if vers_eau():
		return "Ton aéronef est resté chez nous : sur Maréa, on va en bateau (le Vaisseau des Lumens te ramène quand tu veux)."
	return "Ton aéronef est resté chez nous : sur Ysmara, on marche (le Vaisseau des Lumens te ramène quand tu veux)."


# =================================================================== V225 : le Bourlingueur

func en_rover() -> bool:
	return rover != null and bool(rover.conduit)


## V227 : vrai quand le joueur est dans une maison d'Ysmara (maisons_v81 : la pièce est bâtie ailleurs).
func dedans() -> bool:
	var mz: Variant = main.get("maisons_v81") if main != null else null
	return mz != null and is_instance_valid(mz) and bool(mz.get("inside"))


## V238 : le Premier Palier du Gouffre (palier1.gd, sous Vertige), s'il est construit.
func palier() -> Node3D:
	if eclats == null or eclats.get("guilde") == null or eclats.guilde == null:
		return null
	var pa: Variant = eclats.guilde.get("palier")
	return pa if pa is Node3D and bool((pa as Node3D).get("built")) else null


## V253 : la Glacière de Pogo, premier étage (glaciere_caves.gd, sous le quartier de la Glacière), si elle
## est construite.
func glaciere() -> Node3D:
	if givres == null or givres.get("caves") == null:
		return null
	var c: Variant = givres.caves
	return c if c is Node3D and bool((c as Node3D).get("built")) else null


## V253 : le donjon d'Ysmara où se trouve ce point (le joueur, par défaut) : le Premier Palier du Gouffre, la
## Glacière ; null dehors.
func donjon_de(p: Vector3 = Vector3.INF) -> Node3D:
	if lieu != "ysmara":
		return null
	var q: Vector3 = p
	if q == Vector3.INF:
		q = main._player_pos_v27() if main != null and main.has_method("_player_pos_v27") else Vector3.ZERO
	for d in [palier(), glaciere()]:
		if d != null and bool((d as Node3D).contains(q)):
			return d
	return null


## V238 : vrai quand ce point (le joueur, par défaut) est dans le Premier Palier du Gouffre. V253 : ou dans la
## Glacière (un donjon d'Ysmara, loin sous le sol : Ysmara attend dehors, telle quelle).
func en_gouffre(p: Vector3 = Vector3.INF) -> bool:
	return donjon_de(p) != null


## V253 : vrai quand ce point (le joueur, par défaut) est dans la Glacière.
func en_glaciere(p: Vector3 = Vector3.INF) -> bool:
	var d: Node3D = donjon_de(p)
	return d != null and d == glaciere()


## V238 : là où l'on se retrouve si l'on sauve la partie dans le Gouffre : au pied du Grand Treuil. V253 : dans
## la Glacière, devant sa grille.
func sortie_gouffre() -> Vector3:
	var d: Node3D = donjon_de()
	if d != null:
		return (d.exit_point()[0] as Vector3)
	var pa: Node3D = palier()
	if pa != null:
		return (pa.exit_point()[0] as Vector3)
	return point_de_retour()[0]


## V238 : un endroit d'Ysmara où les monstres sont réveillés (le nid d'araignées de cristal, quand elles
## sont sorties). Sous terre (le Gouffre), donjon_v35 s'en charge.
func hostile_zone(p: Vector3) -> bool:
	if lieu != "ysmara" or eclats == null or eclats.get("guilde") == null or eclats.guilde == null:
		return false
	return bool(eclats.guilde.zone_hostile(p))


## Les portes d'une ville d'Ysmara, notées pour maisons_v81 : chaque maison (on entre chez son habitant),
## puis ses boutiques ({door, out, metier, proprio, nom, enseigne}) et ses remises ({door, out, remise}).
func noter_portes(ville: Node3D, style: String, boutiques: Array = [], style_boutique: String = "") -> void:
	var KitV = load("res://scripts/azur_kit_v56.gd")
	var B170V = load("res://scripts/boutiques_v170.gd")
	for m in ville.maisons:
		var nom: String = str(m["nom"])
		if not (ville.points as Dictionary).has(nom):
			continue
		KitV.PORTES_V81.append({"door": ville.points[nom], "out": (m["face"] as Vector3).normalized(), "w": 7.6, "d": 7.0, "style": style,
			"floors": 1, "owner": nom.trim_prefix("porte_"), "ysmara": true})
	for b in boutiques:
		var door: Vector3 = b["door"]
		var out: Vector3 = b.get("out", ville.centre - door)
		out.y = 0.0
		if bool(b.get("remise", false)):
			# (une remise : personne dedans ; ce que la ville y a entassé)
			KitV.PORTES_V81.append({"door": door, "out": out.normalized(), "w": 6.4, "d": 5.8, "style": style, "floors": 1, "owner": "",
				"histoire": "vide", "entrer": str(b.get("entrer", "E : entrer")), "ysmara": true})
			continue
		if B170V.porte(door, out, style_boutique if style_boutique != "" else style, str(b["metier"]), str(b["proprio"]), str(b["nom"]), str(b["enseigne"])):
			(KitV.PORTES_V81[KitV.PORTES_V81.size() - 1] as Dictionary)["ysmara"] = true


## Quelque chose porte le joueur (le vaisseau, le 4x4) : main appelle ride_tick à la place de la marche.
func nous_porte() -> bool:
	return en_voyage() or en_rover() or (lunegarde != null and lieu == "ysmara" and lunegarde.porte()) or (blobs != null and lieu == "ysmara" and blobs.en_bulle()) or en_navette()


## V269 : assis dans une navette de Maréa (elle nous porte d'un village à l'autre).
func en_navette() -> bool:
	return eau != null and lieu == "eau" and eau.lignes != null and eau.lignes.porte()


func garage() -> Vector3:
	return Vector3(GARAGE.x, hauteur(GARAGE.x, GARAGE.z), GARAGE.z)


func monter_rover() -> void:
	if rover == null or lieu != "ysmara" or en_rover():
		return
	var inv: Node = main.get("inventory_v28")
	if inv != null and bool(inv.get("opened")):
		inv.close()
	rover.monter()


func descendre_rover() -> void:
	if en_rover():
		rover.quitter()


## Le joueur est envoyé ailleurs (un réveil, une téléportation) : le 4x4 reste où il est.
func lacher_rover() -> void:
	if en_rover():
		rover.lacher()


## V229 : envoyé chez nous d'un coup (le mode testeur, un réveil) alors qu'on était sur Ysmara : sans cela,
## notre monde restait endormi et Ysmara affichée — les deux planètes se mélangeaient. On rentre pour de bon :
## Ysmara se range, notre monde se réveille, le vaisseau nous attend à Astralys.
func envoye_v229(at: Vector3) -> void:
	# Extension : envoyé ailleurs pendant qu'une trottinette, un skate ou la cabine de Lunegarde nous portait
	if lunegarde != null and lunegarde.porte():
		lunegarde.lacher()
	# V264 : pareil dans une bulle volante (elle rentre seule à son quai)
	if blobs != null and blobs.en_bulle():
		blobs.bulle_lacher()
	# V269 : envoyé ailleurs pendant qu'une navette de Maréa nous portait (elle continue sa route)
	if en_navette():
		eau.lignes.lacher()
	# V268 : pareil depuis Maréa (elle se cache, la mer et le bateau de chez nous reprennent leur place)
	# (V271 : pas quand on entre dans une maison de Maréa : la pièce est bâtie loin sous la mer)
	if lieu == "eau" and not eau.pres(at.x, at.z) and at.y > -200.0:
		lieu = "terre"
		eau.montrer(false)
		reveiller_terre()
		_poser_a_astralys()
		if voyage.terre != null:
			voyage.terre.visible = false
		print("ILE_MANGA_V268: envoyé chez nous depuis Maréa (", at.round(), ") : notre monde se réveille")
		return
	if lieu != "ysmara" or Vector2(at.x, at.z).length() > 5000.0 or at.y < -200.0:
		return
	lieu = "terre"
	montrer_ysmara(false)
	reveiller_terre()
	_poser_a_astralys()
	if voyage.terre != null:
		voyage.terre.visible = false
	print("ILE_MANGA_V229: envoyé chez nous depuis Ysmara (", at.round(), ") : notre monde se réveille")


func rappeler_rover() -> void:
	if rover == null or en_rover():
		return
	var g: Vector3 = garage()
	rover.poser(g.x, g.z, 0.5)
	dire("Un rayon de lumière, et le Bourlingueur est de retour au cratère.", 4.0)


# =================================================================== partir, rentrer

## V268 : en montant dans le vaisseau, on choisit : Ysmara, Maréa, ou rester.
func choisir_destination() -> void:
	if lieu != "terre" or main == null or not main.has_method("ask_v69"):
		return
	var ch: Array = [
		{"id": "ysmara", "label": "Ysmara, la planète plate des Lumens"},
		{"id": "marea", "label": "Maréa, la planète-océan et ses villages sur pilotis"},
		{"id": "rester", "label": "(Rester ici)"},
	]
	main.ask_v69(voyage.vaisseau, "Ionie", "serein", "Le Vaisseau des Lumens est prêt. Le voyage dure moins d'une minute. Où allons-nous ?", ch, _destination_choisie, true)


func _destination_choisie(id: String) -> void:
	if main != null and main.has_method("_close_dialogue_v31"):
		main._close_dialogue_v31()
	if lieu != "terre":
		return
	match id:
		"ysmara":
			voyage.preparer_terre(4.0)
			_embarquer(true)
		"marea":
			voyage.preparer_terre(4.0)
			_embarquer_eau(true)


func demander_retour_eau() -> void:
	if lieu != "eau":
		return
	var t: float = Time.get_ticks_msec() * 0.001
	if t - _confirme_t > 8.0:
		_confirme_t = t
		if bool(main.xr_active):
			dire("Le Vaisseau des Lumens peut te ramener chez toi, à Astralys. Ton bateau t'attendra ici. Gâchette encore une fois pour décoller.", 7.0)
		else:
			dire("Le Vaisseau des Lumens peut te ramener chez toi, à Astralys. Ton bateau t'attendra ici. E encore une fois pour décoller.", 7.0)
		return
	_confirme_t = -100.0
	_embarquer_eau(false)


## V268 : partir pour Maréa (ou en revenir). Le même voyage que pour Ysmara, vers le nord.
func _embarquer_eau(aller: bool) -> void:
	lieu = "aller_eau" if aller else "retour_eau"
	var inv: Node = main.get("inventory_v28")
	if inv != null and bool(inv.get("opened")):
		inv.close()
	var h: Node = main.get("hero_v28")
	if h != null and not bool(main.xr_active):
		h.state = "bateau"
	_far.clear()
	for cam in [main.get("pc_camera"), main.get("xr_camera")]:
		if cam != null:
			_far.append([cam, (cam as Camera3D).far])
			(cam as Camera3D).far = maxf((cam as Camera3D).far, 40000.0)
	if aller:
		voyage.destination("Maréa", "res://assets/textures/ui/saut_marea.jpg")
		voyage.partir(aire_terre(), Eau.AIRE, true)
		dire("Le vaisseau s'élève. Cap au nord, de l'autre côté du ciel : Maréa, la planète-océan…", 5.0)
	else:
		voyage.partir(Eau.AIRE, aire_terre(), false)
		dire("Le vaisseau s'élève au-dessus de l'Escale. Les villages rapetissent sur la mer…", 5.0)
	_placer_passager()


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
	lacher_rover()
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
		voyage.destination("Ysmara", voyage.AFFICHE_SAUT)
		voyage.partir(aire_terre(), AIRE, true)
		dire("Le vaisseau s'élève. Sous le dôme, les feux tournent de plus en plus vite…", 5.0)
	else:
		voyage.partir(AIRE, aire_terre(), false)
		dire("Le vaisseau s'élève au-dessus du cratère. Ysmara s'éloigne…", 5.0)
	_placer_passager()


## Le saut : on passe d'un monde à l'autre (l'éclair le cache).
## V226 : le signal arrive quand l'éclair couvre tout d'une lumière unie. À l'aller on lui demande de
## rester plein, et le changement de monde se fait derrière lui, étalé sur plusieurs images (_process) :
## Ysmara se construit étape par étape, notre monde s'endort, Ysmara paraît. Avant, tout se faisait en une
## image, sous un éclair encore transparent : une seconde d'image figée dans le casque.
var _saut_etape: int = 0            # 0 : rien ; 1 : construire ; 2 : endormir notre monde ; 3 : montrer ; 4 : les habitants naissent ; 5 : fini
var saut_ms: Array = []             # la durée de chaque image du dernier saut (pour les essais et la sonde)


func _on_saut() -> void:
	if lieu == "aller" or lieu == "aller_eau":
		voyage.tenir_eclair = true
		_saut_etape = 1
		saut_ms.clear()
	elif lieu == "retour_eau":
		# V268 : on rentre de Maréa : elle se cache, notre monde se réveille
		eau.montrer(false)
		reveiller_terre()
		if voyage.terre != null:
			voyage.terre.visible = false
	elif lieu == "retour":
		montrer_ysmara(false)
		reveiller_terre()
		if voyage.terre != null:
			voyage.terre.visible = false


func _process(_delta: float) -> void:
	if _saut_etape == 0:
		return
	var t0: int = Time.get_ticks_usec()
	if lieu == "aller_eau":
		# V268 : le saut vers Maréa, derrière l'éclair : elle finit de se construire, notre monde s'endort, elle paraît
		match _saut_etape:
			1:
				if eau.construite:
					_saut_etape = 2
				else:
					eau.construire_une_etape()
			2:
				endormir_terre()
				_saut_etape = 3
			3:
				eau.montrer(true)
				if voyage.terre != null:
					voyage.terre.visible = true
				_saut_etape = 5
			_:
				_saut_etape = 0
				voyage.tenir_eclair = false
				var pire268: float = 0.0
				for m268 in saut_ms:
					pire268 = maxf(pire268, float(m268))
				print("ILE_MANGA_V268: le saut vers Maréa, derrière l'éclair : %d images, la plus longue %d ms" % [saut_ms.size(), int(pire268)])
				return
		saut_ms.append(float(Time.get_ticks_usec() - t0) / 1000.0)
		return
	match _saut_etape:
		1:
			if construite or not construire_une_etape():
				_saut_etape = 2
		2:
			endormir_terre()
			_saut_etape = 3
		3:
			if construite:
				montrer_ysmara(true)
			if voyage.terre != null:
				voyage.terre.visible = true
			_saut_etape = 4
		4:
			# les habitants naissent ici aussi, un par image (le premier de chaque peuple charge son corps :
			# un quart de seconde à lui seul, mesuré — invisible derrière l'éclair)
			if nyctals != null and nyctals.en_attente() > 0:
				nyctals.pas()
			elif givres != null and givres.en_attente() > 0:
				givres.pas()
			elif trognes != null and trognes.en_attente() > 0:
				trognes.pas()
			elif eclats != null and eclats.en_attente() > 0:
				eclats.pas()
			elif blobs != null and blobs.en_attente() > 0:
				blobs.pas()
			else:
				_saut_etape = 5
		_:
			_saut_etape = 0
			voyage.tenir_eclair = false
			var pire: float = 0.0
			for m in saut_ms:
				pire = maxf(pire, float(m))
			print("ILE_MANGA_V226: le saut vers Ysmara, derrière l'éclair : %d images, la plus longue %d ms" % [saut_ms.size(), int(pire)])
			return
	saut_ms.append(float(Time.get_ticks_usec() - t0) / 1000.0)


## Le saut est-il en train de se faire (l'éclair tenu plein) ?
func saut_en_cours() -> bool:
	return _saut_etape != 0


func _on_arrive() -> void:
	var vers_marea: bool = lieu == "aller_eau"
	var vers_ysmara: bool = lieu == "aller"
	lieu = "eau" if vers_marea else ("ysmara" if vers_ysmara else "terre")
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
	if vers_marea:
		# (sur Maréa, on se pose sur l'Escale des Lumens : une plate-forme sur pilotis)
		pied = Eau.AIRE + cote * 8.5 + Vector3.UP * 0.1
		eau.voyages += 1
	elif not vers_ysmara:
		# (à Astralys, l'aire est sur l'île flottante : on se pose sur l'aire elle-même, devant le vaisseau)
		pied = aire_terre() + cote * 8.5 + Vector3.UP * 0.2
	main.place_player_v35(pied, -cote)
	var h: Node = main.get("hero_v28")
	if h != null and not bool(main.xr_active) and h.has_method("leave_ride"):
		h.leave_ride()
	_sur = pied
	if vers_marea:
		dire("Maréa ! De l'eau jusqu'à l'horizon, et dix villages sur pilotis. Voici l'Escale des Lumens ; devant toi, Grand-Ponton. Ton bateau est amarré au premier ponton du quai : chaque village a le sien, et un poteau qui montre où sont les autres. Le vaisseau t'attend ici pour rentrer.", 11.0)
	elif vers_ysmara:
		dire("Ysmara ! Le cratère des Arrivées. Au nord, la banquise et ses aurores ; à l'est, les récifs du vide ; au sud, le désert de cristal ; à l'ouest, la jungle qui luit la nuit. Le vaisseau t'attend ici pour rentrer. Et le Bourlingueur, le 4x4 lunaire des Lumens, est garé juste à côté : il est à toi.", 10.0)
	else:
		dire("De retour à Astralys. Le Vaisseau des Lumens se repose sur son aire.", 5.0)


# =================================================================== le sommeil de notre monde

func endormir_terre() -> void:
	var t240: int = preload("res://scripts/lourd_v240.gd").t0()
	_endormir_terre_corps_v240()
	preload("res://scripts/lourd_v240.gd").signaler("notre monde s'endort : %.0f ms, %d morceaux" % [float(Time.get_ticks_usec() - t240) / 1000.0, _endormis.size()])


func _endormir_terre_corps_v240() -> void:
	if not _endormis.is_empty():
		return
	var t0: int = Time.get_ticks_msec()
	# V225 : la veille (V218) rend d'abord tous les habitants qu'elle tenait « au ralenti » : ceux de chez nous sont
	# rangés ici avec leur vrai mode de calcul, et ceux d'Ysmara repartent éveillés (V284 : elle les reprend ensuite)
	var veille: Node = main.get("veille_v218")
	if veille != null and veille.has_method("tout_reveiller"):
		veille.tout_reveiller()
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
	# V238 : le gestionnaire des monstres reste éveillé (le nid de Vertige, le Premier Palier : avant, endormi
	# avec notre monde, il cachait et figeait aussi les monstres d'Ysmara) ; ce sont les monstres de chez nous
	# qui s'endorment, un par un
	var mo: Node = main.get("monstres_v36")
	if mo != null:
		for m in mo.get_children():
			if m is CharacterBody3D:
				_endormir(m)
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
	var t240: int = preload("res://scripts/lourd_v240.gd").t0()
	_reveiller_terre_corps_v240()
	# V240 : la durée du réveil, pour la sonde du casque (le retour d'Ysmara fait sauter les images)
	preload("res://scripts/lourd_v240.gd").signaler("notre monde se réveille : %.0f ms, %d morceaux" % [float(Time.get_ticks_usec() - t240) / 1000.0, _nb_reveilles_v240])


var _nb_reveilles_v240: int = 0


func _reveiller_terre_corps_v240() -> void:
	# V238 : les monstres d'Ysmara (le nid, le Premier Palier) ne nous suivent pas chez nous
	if eclats != null and eclats.get("guilde") != null and eclats.guilde != null:
		eclats.guilde._nettoyer_nid()
		var pa: Node3D = palier()
		if pa != null:
			pa._reset_fight()
	# V253 : ni ceux de la Glacière
	var gc: Node3D = glaciere()
	if gc != null:
		gc._reset_fight()
	for e in _endormis:
		# (un morceau détruit pendant qu'on était sur Ysmara : on le saute, sinon tout le réveil s'arrête)
		var v: Variant = e[0]
		if not is_instance_valid(v):
			continue
		var n: Node = v
		n.process_mode = int(e[1])
		if int(e[2]) >= 0:
			(n as Node3D).visible = int(e[2]) == 1
	_nb_reveilles_v240 = _endormis.size()
	_endormis.clear()
	if _soleil_terre != null:
		_soleil_terre.visible = true
	print("ILE_MANGA_V222: notre monde se réveille")


func terre_endormie() -> bool:
	return not _endormis.is_empty()


# =================================================================== Ysmara

## V226 : Ysmara se construisait d'un bloc à l'instant du saut : 954 ms d'image figée dans le casque (mesuré
## le 30 novembre). Elle se construit maintenant par étapes, une par image, dès qu'on embarque : au saut,
## tout est prêt. construire() les enchaîne d'un coup (un chargement de partie, les essais).
var etapes_faites: int = 0
var etapes_ms: Array = []           # [nom, ms] de chaque étape (la dernière construction)
var _etape_ms: float = 0.0          # le temps déjà passé sur une étape faite en plusieurs images
var _etape_pire: float = 0.0        # sa plus longue image
const ETAPES := ["sol_carte", "sol_grille", "decor", "brins", "airs", "mycelia_ville", "mycelia_gens", "pogo_ville", "pogo_gens", "grouille_ville", "grouille_gens", "vertige_ville", "vertige_gens", "blobs_ville", "blobs_gens", "lunegarde_ville", "lunegarde_gens", "rover", "ciel"]


func construire() -> void:
	while not construite:
		if not construire_une_etape():
			return


## Une étape de plus. Faux si la construction ne peut pas continuer (la carte ne se charge pas).
func construire_une_etape() -> bool:
	if construite:
		return true
	var t0: int = Time.get_ticks_usec()
	var nom: String = ETAPES[etapes_faites]
	match nom:
		"sol_carte":
			etapes_ms.clear()
			sol = Sol.new()
			sol.name = "Sol_ysmara"
			add_child(sol)
			sol.visible = false
			if not sol.charger(CENTRE):
				push_error("V222 : la carte d'Ysmara ne se charge pas")
				sol.queue_free()
				sol = null
				return false
		"sol_grille":
			sol.construire()
		"decor":
			decor = Decor.new()
			decor.name = "Decor_ysmara"
			add_child(decor)
			decor.visible = false
			decor.setup(sol)
		"brins":
			# V226 : les petites choses du sol (cailloux, touffes, éclats, champignons), autour du joueur
			brins = Brins.new()
			add_child(brins)
			brins.visible = false
			brins.construire(sol)
		"airs":
			airs = Airs.new()
			add_child(airs)
			airs.visible = false
			airs.construire(sol)
		"mycelia_ville":
			# V223 : la première ville, Mycélia (ses habitants naissent un par image)
			nyctals = Nyctals.new()
			add_child(nyctals)
			nyctals.visible = false
			nyctals.setup(main, self)
			nyctals.load_data(_nyctals_data)
			nyctals.construire(sol, decor)
		"mycelia_gens":
			nyctals.register_interactions(main.get("donjon_v35"))
		"pogo_ville":
			# V224 : la ville des Givrés, sur la banquise
			# (V227 : en plusieurs images : tant qu'elle n'est pas finie, on reste sur cette étape)
			if givres == null:
				givres = Givres.new()
				add_child(givres)
				givres.visible = false
				givres.setup(main, self)
				givres.load_data(_givres_data)
			if not givres.construire(sol, decor):
				_etape_ms += float(Time.get_ticks_usec() - t0) / 1000.0
				_etape_pire = maxf(_etape_pire, float(Time.get_ticks_usec() - t0) / 1000.0)
				return true
		"pogo_gens":
			givres.register_interactions(main.get("donjon_v35"))
		"grouille_ville":
			# V227 : la ville des Trognes, dans le désert de cristal
			# (en plusieurs images : tant qu'elle n'est pas finie, on reste sur cette étape)
			if trognes == null:
				trognes = Trognes.new()
				add_child(trognes)
				trognes.visible = false
				trognes.setup(main, self)
				trognes.load_data(_trognes_data)
			if not trognes.construire(sol, decor):
				_etape_ms += float(Time.get_ticks_usec() - t0) / 1000.0
				_etape_pire = maxf(_etape_pire, float(Time.get_ticks_usec() - t0) / 1000.0)
				return true
		"grouille_gens":
			trognes.register_interactions(main.get("donjon_v35"))
		"vertige_ville":
			# V236 : la ville des Éclats, au bord du Grand Gouffre des récifs du vide
			# (en plusieurs images : tant qu'elle n'est pas finie, on reste sur cette étape)
			if eclats == null:
				eclats = Eclats.new()
				add_child(eclats)
				eclats.visible = false
				eclats.setup(main, self)
				eclats.load_data(_eclats_data)
			if not eclats.construire(sol, decor):
				_etape_ms += float(Time.get_ticks_usec() - t0) / 1000.0
				_etape_pire = maxf(_etape_pire, float(Time.get_ticks_usec() - t0) / 1000.0)
				return true
		"vertige_gens":
			eclats.register_interactions(main.get("donjon_v35"))
			# (rien ne pousse sur les places des villes, ni sous le vaisseau)
			var zv: Array = [Vector4(nyctals.ville.centre.x, nyctals.ville.centre.z, 74.0, 0.0),
				Vector4(givres.ville.centre.x, givres.ville.centre.z, 103.0, 0.0), Vector4(AIRE.x, AIRE.z, 9.0, 0.0),
				Vector4(trognes.ville.centre.x, trognes.ville.centre.z, 96.0, 0.0),
				Vector4(eclats.ville.centre.x, eclats.ville.centre.z, 100.0, 0.0)]
			# V252 : le quartier de la Glacière, à l'ouest de Pogo
			for zg in givres.ville.zones_glaciere():
				zv.append(Vector4((zg[0] as Vector2).x, (zg[0] as Vector2).y, float(zg[1]), 0.0))
			brins.villes(zv)
		"blobs_ville":
			# V257 : Haute-Gelée, l'île des Blobs, haut dans le ciel au-dessus du cratère (et le cercle de
			# lumière du cratère qui y monte) ; en plusieurs images
			if blobs == null:
				blobs = Blobs.new()
				add_child(blobs)
				blobs.visible = false
				blobs.setup(main, self)
				blobs.load_data(_blobs_data)
			if not blobs.construire(sol, decor):
				_etape_ms += float(Time.get_ticks_usec() - t0) / 1000.0
				_etape_pire = maxf(_etape_pire, float(Time.get_ticks_usec() - t0) / 1000.0)
				return true
		"blobs_gens":
			blobs.register_interactions(main.get("donjon_v35"))
		"lunegarde_ville":
			# Extension : Lunegarde, la cité des hommes-loups, sur son île flottante (en plusieurs images)
			if lunegarde == null:
				lunegarde = Lunegarde.new()
				add_child(lunegarde)
				lunegarde.visible = false
				lunegarde.setup(main, self)
				lunegarde.load_data(_lunegarde_data)
			if not lunegarde.construire(sol, decor):
				_etape_ms += float(Time.get_ticks_usec() - t0) / 1000.0
				_etape_pire = maxf(_etape_pire, float(Time.get_ticks_usec() - t0) / 1000.0)
				return true
		"lunegarde_gens":
			lunegarde.register_interactions(main.get("donjon_v35"))
		"rover":
			# V225 : le Bourlingueur attend près du vaisseau (ou là où on l'a laissé)
			rover = Rover.new()
			add_child(rover)
			rover.visible = false
			rover.setup(self, main)
		"ciel":
			ciel = Ciel.new()
			ciel.name = "Ciel_ysmara"
			add_child(ciel)
			ciel.construire(_we.environment if _we != null else null, _soleil_terre, sol.bruit)
			ciel.visible = false
	_etape_pire = maxf(_etape_pire, float(Time.get_ticks_usec() - t0) / 1000.0)
	etapes_ms.append([nom, float(Time.get_ticks_usec() - t0) / 1000.0 + _etape_ms, _etape_pire])
	_etape_ms = 0.0
	_etape_pire = 0.0
	etapes_faites += 1
	if etapes_faites >= ETAPES.size():
		construite = true
		rover.poser(GARAGE.x, GARAGE.z, 0.5)
		rover.load_data(_rover_data)
		var total: float = 0.0
		var pire: Array = ["", 0.0]
		for e in etapes_ms:
			total += float(e[1])
			if float(e[1]) > float(pire[1]):
				pire = e
		# (construite pendant qu'on est encore chez nous : elle reste cachée et endormie jusqu'au saut)
		if lieu != "ysmara":
			montrer_ysmara(false)
		print("ILE_MANGA_V222: Ysmara construite en %d ms, %d étapes (la plus longue : %s, %d ms)" % [int(total), etapes_ms.size(), str(pire[0]), int(pire[1])])
	return true


## Ysmara visible (son sol, son ciel, sa lumière) ou cachée (on est chez nous).
func montrer_ysmara(oui: bool) -> void:
	if not construite:
		return
	sol.visible = oui
	sol.process_mode = Node.PROCESS_MODE_INHERIT if oui else Node.PROCESS_MODE_DISABLED
	decor.visible = oui
	brins.visible = oui
	airs.visible = oui
	nyctals.visible = oui
	nyctals.process_mode = Node.PROCESS_MODE_INHERIT if oui else Node.PROCESS_MODE_DISABLED
	givres.visible = oui
	rover.visible = oui
	givres.process_mode = Node.PROCESS_MODE_INHERIT if oui else Node.PROCESS_MODE_DISABLED
	trognes.visible = oui
	trognes.process_mode = Node.PROCESS_MODE_INHERIT if oui else Node.PROCESS_MODE_DISABLED
	eclats.visible = oui
	eclats.process_mode = Node.PROCESS_MODE_INHERIT if oui else Node.PROCESS_MODE_DISABLED
	blobs.visible = oui
	blobs.process_mode = Node.PROCESS_MODE_INHERIT if oui else Node.PROCESS_MODE_DISABLED
	lunegarde.visible = oui
	lunegarde.process_mode = Node.PROCESS_MODE_INHERIT if oui else Node.PROCESS_MODE_DISABLED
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
	# V268 : près de Maréa, c'est le fond de sa mer
	if eau != null and eau.construite and eau.pres(x, z):
		return eau.hauteur(x, z)
	if not construite:
		return 0.0
	return sol.hauteur(x, z)


## main._height_at demande-t-il Ysmara ? (quand notre monde dort et qu'on est près d'Ysmara)
func reprend_hauteur(x: float, z: float) -> bool:
	if eau != null and eau.construite and terre_endormie() and eau.pres(x, z):
		return true
	return construite and terre_endormie() and absf(z - CENTRE.z) < 2600.0 and absf(x - CENTRE.x) < 2600.0


# =================================================================== chaque image

## Pendant le voyage : main l'appelle à la place des déplacements du héros.
func ride_tick(delta: float) -> void:
	if en_rover():
		rover.ride_tick(delta)
		return
	# Extension : la cabine de l'Ascenseur de Lunegarde, une trottinette, un skate
	if lunegarde != null and lunegarde.porte():
		lunegarde.ride_tick(delta)
		return
	# V264 : dans la nacelle d'une bulle volante du Port des Nuages
	if blobs != null and blobs.en_bulle():
		blobs.bulle_tick(delta)
		return
	# V269 : dans une navette de Maréa
	if en_navette():
		eau.lignes.ride_tick(delta)
		return
	if not voyage.en_cours:
		return
	if (lieu == "aller" or lieu == "aller_eau") and not voyage.carte_terre_prete:
		voyage.preparer_terre(2.5)
	# V268 : Maréa se construit dès qu'on embarque, une étape par image (au saut, tout est prêt)
	if lieu == "aller_eau" and _saut_etape == 0 and not eau.construite:
		eau.construire_une_etape()
	var p: Vector3 = voyage.avancer(delta)
	if eau != null and eau.montree:
		eau.voyage_tick(delta, p, voyage.espace())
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
		if lieu == "aller" and _saut_etape == 0:
			decor.suivre(AIRE, 2.0)
			# (V226 : les habitants sont nés derrière l'éclair ; s'il en reste, un toutes les 0,2 s)
			_naitre(delta)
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
	brins.regler_nuit(1.0 - ciel.jour)
	airs.regler_nuit(1.0 - ciel.jour)
	nyctals.regler_nuit(1.0 - ciel.jour)
	givres.regler_nuit(1.0 - ciel.jour)
	trognes.regler_nuit(1.0 - ciel.jour)
	eclats.regler_nuit(1.0 - ciel.jour)
	blobs.regler_nuit(1.0 - ciel.jour)
	lunegarde.regler_nuit(1.0 - ciel.jour)


func _physics_process(delta: float) -> void:
	if main == null:
		return
	if not voyage.en_cours:
		voyage.vaisseau.animer(delta)
	# V268 : sur Maréa
	if lieu == "eau" and eau != null and eau.construite:
		eau.tick(delta, main._player_pos_v27() if main.has_method("_player_pos_v27") else Eau.AIRE)
		return
	if lieu != "ysmara" or not construite:
		return
	var p: Vector3 = main._player_pos_v27() if main.has_method("_player_pos_v27") else Vector3.ZERO
	# V227 : dans une maison (la pièce est bâtie ailleurs, loin sous le sol) : Ysmara attend dehors, telle
	# quelle — ni le sol ni le décor ne suivent, le ciel ne touche pas à la lumière de la pièce, et l'on
	# n'est pas « tombé dans le vide »
	# V238 : dans le Premier Palier du Gouffre (loin sous Vertige) : pareil ; et les deux soleils d'Ysmara ne
	# l'éclairent pas
	if en_gouffre(p):
		ciel.vespa.visible = false
		ciel.ilo.visible = false
	if dedans() or en_gouffre(p):
		nyctals.tick(delta, _sur)
		givres.tick(delta, _sur)
		trognes.tick(delta, _sur)
		eclats.tick(delta, _sur)
		blobs.tick(delta, _sur)
		lunegarde.tick(delta, _sur)
		rover.tick(delta, 1.0 - ciel.jour)
		return
	var t240: int = preload("res://scripts/lourd_v240.gd").t0()
	sol.suivre(p)
	decor.suivre(p, 1.5)
	brins.suivre(p)
	preload("res://scripts/lourd_v240.gd").note("sol_ysmara", t240)
	airs.suivre(p, delta)
	_naitre(delta)
	nyctals.tick(delta, p)
	givres.tick(delta, p)
	trognes.tick(delta, p)
	eclats.tick(delta, p)
	blobs.tick(delta, p)
	lunegarde.tick(delta, p)
	rover.tick(delta, 1.0 - ciel.jour)
	_rover_inter["pos"] = rover.global_position + Vector3.UP * 0.9
	ciel.espace = 0.0
	_ciel_tick(delta)
	# V258 : la salle des Anciens (creusée sous le palais de Haute-Gelée, dans la roche) : les deux soleils
	# ne l'éclairent pas (la voûte ne fait pas d'ombre ; dans le noir, l'œil et les runes)
	if blobs != null and blobs.dans_salle(p):
		ciel.vespa.visible = false
		ciel.ilo.visible = false
		# (et la lumière du ciel n'y descend presque pas : ciel.regler la remet à chaque image)
		ciel.env.ambient_light_energy *= 0.2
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


var _naissance_t: float = 0.0


func _naitre(delta: float) -> void:
	_naissance_t -= delta
	if _naissance_t > 0.0:
		return
	_naissance_t = 0.2
	if nyctals.en_attente() > 0:
		nyctals.pas()
	elif givres.en_attente() > 0:
		givres.pas()
	elif trognes.en_attente() > 0:
		trognes.pas()
	elif eclats.en_attente() > 0:
		eclats.pas()
	elif lunegarde != null and lunegarde.en_attente() > 0:
		lunegarde.pas()
	else:
		blobs.pas()


## Un retour à la vie, un chargement de partie… sur Ysmara : on y reste, au cratère.
func point_de_retour() -> Array:
	if vers_eau() and eau != null:
		return eau.point_de_retour()
	return [AIRE + Vector3(0, 0.1, 9.0), Vector3.FORWARD]


## V237 : évanoui sur Ysmara : on se réveille sur la place du Fanal de Vertige (les Éclats nous y ont
## remonté), ou au cratère des Arrivées si la ville n'est pas construite.
func point_de_reveil() -> Array:
	if eclats != null and eclats.ville != null and eclats.ville.construite and eclats.ville.points.has("place_0"):
		var p: Vector3 = eclats.ville.points["place_0"]
		dire("Des Éclats t'ont ramené à Vertige, sur une civière de cordes. Druse dit que tu es entier. Elle a vérifié deux fois.", 7.0)
		return [p + Vector3(0, 0.1, 0), Vector3.FORWARD]
	return point_de_retour()


## Ce que le joueur a trouvé sur Ysmara (pour les conversations des habitants).
func trouvailles() -> Dictionary:
	var t: Dictionary = {"ysmara": 1 if voyages > 0 else 0}
	if eau != null:
		t.merge(eau.trouvailles())
	if nyctals != null:
		t.merge(nyctals.trouvailles())
	elif bool(_nyctals_data.get("recompense", false)):
		t["lanternes_mycelia"] = 1
	if givres != null:
		t.merge(givres.trouvailles())
	elif bool(_givres_data.get("recompense", false)):
		t["etincelles_pogo"] = 1
	if trognes != null:
		t.merge(trognes.trouvailles())
	elif bool(_trognes_data.get("recompense", false)):
		t["rouages_grouillebourg"] = 1
	if eclats != null:
		t.merge(eclats.trouvailles())
	elif bool(_eclats_data.get("recompense", false)):
		t["plaques_vertige"] = 1
	if blobs != null:
		t.merge(blobs.trouvailles())
	elif bool(_blobs_data.get("visite", false)):
		t["haute_gelee"] = 1
		# V258 : le plateau, le palais, la salle des Anciens
		t["plateau_pris"] = 1 if str(_blobs_data.get("plateau", "")) != "" else 0
		t["plateau_roi"] = 1 if str(_blobs_data.get("plateau", "")) == "livre" else 0
		t["palais_blobs"] = 1 if bool(_blobs_data.get("palais", false)) else 0
		t["passage_anciens"] = 1 if bool(_blobs_data.get("passage", false)) else 0
		t["salle_anciens"] = 1 if bool(_blobs_data.get("salle", false)) else 0
	if lunegarde != null:
		t.merge(lunegarde.trouvailles())
	elif bool(_lunegarde_data.get("visite", false)):
		t["lunegarde"] = 1
	# V259 : les yeux de pierre, le cercle, le secret (même si l'on n'est jamais monté)
	if blobs == null:
		var yd: Variant = _blobs_data.get("yeux", {})
		var n259: int = 0
		if yd is Dictionary:
			for k259 in ["mycelia", "pogo", "grouillebourg", "vertige"]:
				var o259: int = 1 if bool((yd as Dictionary).get(k259, false)) else 0
				t["oeil_" + k259] = o259
				n259 += o259
		t["yeux_anciens"] = 1 if n259 >= 4 else 0
		t["cercle_cratere"] = 1 if bool(_blobs_data.get("cercle", false)) else 0
		t["secret_blobs"] = 1 if bool(_blobs_data.get("secret", false)) else 0
		t["audience_roi"] = 1 if int(_blobs_data.get("audiences", 0)) > 0 else 0
		var cd263: Variant = _blobs_data.get("cour", {})
		t["course_rebonds"] = 1 if cd263 is Dictionary and int((cd263 as Dictionary).get("courses", 0)) > 0 else 0
		# V264 : le pot des Anciens, le Port des Nuages, une bulle volante
		t["pot_anciens"] = 1 if str(_blobs_data.get("pot", "")) in ["page", "fait"] else 0
		t["port_nuages"] = 1 if bool(_blobs_data.get("port", false)) else 0
		var pd264: Variant = _blobs_data.get("port_data", {})
		var nv264: int = 0
		var vv264: Variant = (pd264 as Dictionary).get("vols", {}) if pd264 is Dictionary else {}
		if vv264 is Dictionary:
			for k264 in vv264:
				nv264 += int(vv264[k264])
		t["bulle_volante"] = 1 if nv264 > 0 else 0
	if (rover != null and float(rover.parcouru) > 200.0) or float(_rover_data.get("parcouru", 0.0)) > 200.0:
		t["bourlingueur"] = 1
	return t


## V224 : la musique sur Ysmara (musique_v51 le demande) : près de la Scène de Pogo-les-Glaces, le soir,
## le concert ; sinon ce qui était prévu.
func musique(prevue: String) -> String:
	if lieu == "eau" and eau != null:
		return str(eau.musique(prevue))
	if lieu == "ysmara" and givres != null and givres.concert_entendu():
		return "concert_1"
	# V263 : à Haute-Gelée, la fête le soir sur la place ; les tambours de la relève
	if lieu == "ysmara" and blobs != null:
		return str(blobs.musique(prevue))
	return prevue


# =================================================================== sauvegarde

func serialize() -> Dictionary:
	var l: String = lieu
	# (une sauvegarde pendant le voyage : on la reprend à l'arrivée)
	if l == "aller":
		l = "ysmara"
	elif l == "retour" or l == "retour_eau":
		l = "terre"
	elif l == "aller_eau":
		l = "eau"
	return {"lieu": l, "voyages": voyages, "eau": eau.serialize() if eau != null else _eau_data, "nyctals": nyctals.serialize() if nyctals != null else _nyctals_data,
		"givres": givres.serialize() if givres != null else _givres_data,
		"trognes": trognes.serialize() if trognes != null else _trognes_data,
		"eclats": eclats.serialize() if eclats != null else _eclats_data,
		"blobs": blobs.serialize() if blobs != null else _blobs_data,
		"lunegarde": lunegarde.serialize() if lunegarde != null else _lunegarde_data,
		"rover": rover.serialize() if rover != null and construite else _rover_data}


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
	var td: Variant = d.get("trognes", {})
	_trognes_data = td if td is Dictionary else {}
	if trognes != null:
		trognes.load_data(_trognes_data)
	var ed: Variant = d.get("eclats", {})
	_eclats_data = ed if ed is Dictionary else {}
	if eclats != null:
		eclats.load_data(_eclats_data)
	var bd: Variant = d.get("blobs", {})
	_blobs_data = bd if bd is Dictionary else {}
	if blobs != null:
		blobs.load_data(_blobs_data)
	var lgd: Variant = d.get("lunegarde", {})
	_lunegarde_data = lgd if lgd is Dictionary else {}
	if lunegarde != null:
		lunegarde.lacher()
		lunegarde.load_data(_lunegarde_data)
	var rd: Variant = d.get("rover", {})
	_rover_data = rd if rd is Dictionary else {}
	if rover != null:
		rover.lacher()
		if construite:
			rover.poser(GARAGE.x, GARAGE.z, 0.5)
			rover.load_data(_rover_data)
	var ed268: Variant = d.get("eau", {})
	_eau_data = ed268 if ed268 is Dictionary else {}
	if eau != null:
		eau.load_data(_eau_data)
	_saut_etape = 0
	voyage.tenir_eclair = false
	var l: String = str(d.get("lieu", "terre"))
	if voyage.en_cours:
		voyage.en_cours = false
		for e in _far:
			if is_instance_valid(e[0]):
				(e[0] as Camera3D).far = float(e[1])
		_far.clear()
	if l == "eau" and eau != null:
		# V268 : la partie a été sauvée sur Maréa : on y retourne aussitôt
		lieu = "eau"
		montrer_ysmara(false)
		endormir_terre()
		eau.construire()
		eau.montrer(true)
		eau._echanger_bateau(true)
		voyage.vaisseau.global_transform = Transform3D(Basis(Vector3.UP, 0.6), Eau.AIRE)
		var pe: Vector3 = main._player_pos_v27() if main.has_method("_player_pos_v27") else Eau.AIRE
		if not eau.pied_ok(pe) or pe.y < -30.0:
			var re: Array = eau.point_de_retour()
			main.place_player_v35(re[0], re[1])
		if voyage.terre != null:
			voyage.terre.visible = false
		var bd268: Variant = _eau_data.get("bateau", {})
		if bd268 is Dictionary and bool((bd268 as Dictionary).get("a_bord", false)) and main.has_method("_board_boat_v29"):
			main._board_boat_v29()
	elif l == "ysmara":
		if eau != null:
			eau.montrer(false)
		lieu = "ysmara"
		endormir_terre()
		construire()
		montrer_ysmara(true)
		voyage.vaisseau.global_transform = Transform3D(Basis(Vector3.UP, 0.6), AIRE)
		var p: Vector3 = main._player_pos_v27() if main.has_method("_player_pos_v27") else AIRE
		# (la partie a peut-être été sauvée ailleurs qu'ici : le joueur reste où il était, s'il est bien sur Ysmara)
		if Vector2(p.x - CENTRE.x, p.z - CENTRE.z).length() > 2100.0 or p.y < CENTRE.y - 60.0:
			var r: Array = point_de_retour()
			main.place_player_v35(r[0], r[1])
			p = r[0]
		sol.suivre(p)
		decor.tout_construire(p)
		nyctals.tous_nes()
		givres.tous_nes()
		trognes.tous_nes()
		eclats.tous_nes()
		blobs.tous_nes()
		lunegarde.tous_nes()
		_sur = p
		if voyage.terre != null:
			voyage.terre.visible = false
	else:
		lieu = "terre"
		if eau != null:
			eau.montrer(false)
		montrer_ysmara(false)
		reveiller_terre()
		_poser_a_astralys()
		if voyage.terre != null:
			voyage.terre.visible = false


## V268 : avant qu'une partie se charge : le bateau de chez nous reprend sa place (c'est à lui que la partie
## rend sa position ; si elle a été sauvée sur Maréa, load_data refera l'échange).
func avant_chargement_v268() -> void:
	if eau != null:
		eau._echanger_bateau(false)


## V268 : le mode testeur va sur Maréa sans le voyage (et en revient).
func testeur_marea_v268(aller: bool) -> void:
	if eau == null or en_voyage():
		return
	if aller and lieu == "terre":
		lieu = "eau"
		endormir_terre()
		eau.construire()
		eau.montrer(true)
		eau.voyages += 1
		voyage.vaisseau.global_transform = Transform3D(Basis(Vector3.UP, 0.6), Eau.AIRE)
		var r: Array = eau.point_de_retour()
		main.place_player_v35(r[0], r[1])
	elif not aller and lieu == "eau":
		lieu = "terre"
		eau.montrer(false)
		reveiller_terre()
		_poser_a_astralys()
		main.place_player_v35(aire_terre() + Vector3(0, 0.2, 9.0), Vector3.FORWARD)
