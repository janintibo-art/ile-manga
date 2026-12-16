extends Node3D
## V268 : Maréa, la planète-océan. Une mer sans terre (sauf un rocher), dix villages sur pilotis, des
## bateaux partout. On y va par le Vaisseau des Lumens (planete_v222 mène le voyage et endort notre monde) ;
## il se pose sur l'Escale des Lumens, une plate-forme ronde à côté de Grand-Ponton.
##
## Ce script est le chef d'orchestre de Maréa : il la construit (une étape par image, pendant le voyage), la
## montre et la cache, et prête à Maréa ce qui est à notre monde et dont elle a besoin :
##  - la mer elle-même (l'océan animé de main.gd : réveillé, teinté, il suit le joueur) ;
##  - la nage (mer_v55 : réveillée, mais ses fonds, l'Atlantide et sa faune restent endormis ; V273 : les fonds
##    de Maréa sont les siens, fonds.gd) ;
##  - le bateau du héros (bateau_joueur.gd prend la place de main.boat_v29 tant qu'on est ici).
## Maréa est posée à 8 km au nord de notre monde : aucun de nos lieux ne s'y déclenche.

const Villages = preload("res://scripts/planete_v268/villages.gd")
const Ciel = preload("res://scripts/planete_v268/ciel.gd")
const Bateau = preload("res://scripts/planete_v268/bateau_joueur.gd")
const Lignes = preload("res://scripts/planete_v268/lignes.gd")
const Gens = preload("res://scripts/planete_v268/gens.gd")
const MaisonsMarea = preload("res://scripts/planete_v268/maisons_marea.gd")
const Fonds = preload("res://scripts/planete_v268/fonds.gd")
const Chasses = preload("res://scripts/planete_v268/chasses.gd")
const ChasseSM = preload("res://scripts/planete_v268/chasse_sous_marine.gd")
const Concours = preload("res://scripts/planete_v268/concours.gd")
const CENTRE := Vector3(0.0, 0.0, -8000.0)
const AIRE := Vector3(0.0, 2.0, -8000.0)         # l'Escale des Lumens : le dessus de la plate-forme
const RAYON: float = 1750.0                      # la mer où l'on navigue ; au-delà, la brume du large
const MER: float = -0.42
const DECOUVERTES := {
	"grand_ponton": "Grand-Ponton, le grand port de Maréa : sa halle, son phare, son quai. Ton bateau t'attend au premier ponton — les Lumens l'ont fait suivre.",
	"lagon_clair": "Lagon-Clair : une promenade en arc sur l'eau turquoise, des farés de bambou coiffés de palmes.",
	"froidecume": "Froidécume : les cabanes peintes des pêcheurs du Nord, les morues qui sèchent, le phare.",
	"mille_lanternes": "Mille-Lanternes : les toits retroussés, la pagode, les jonques aux voiles rouges. Le soir, tous les lampions s'allument.",
	"filets_bleus": "Les Filets-Bleus : le village des pêcheurs. Les filets sèchent le long de l'allée, la halle à marée attend la pêche.",
	"cale_seche": "Cale-Sèche : le chantier naval de Maréa. Une coque sur ses bers, à moitié bordée.",
	"cordelune": "Cordelune : huit plates-formes perchées sur de hauts pieux, reliées par des ponts de corde.",
	"bois_flotte": "Bois-Flotté : des cabanes de bric et de broc, bâties avec ce que la mer apporte.",
	"roselieres": "Les Roselières : des îles de roseaux tressés qui flottent, une hutte sur chacune.",
	"tourne_phare": "Tourne-Phare : un rocher — la seule terre de Maréa —, un phare, trois cabanes.",
}

var main: Node
var planete: Node3D                  # planete_v222 : le voyage, le sommeil de notre monde
var villages: Node3D
var ciel: Node3D
var bateau: Node3D
var poteaux: Node3D
var lignes: Node3D                   # V269 : les navettes, les bateaux des habitants
var gens: Node3D                     # V270 : les Ondins (le peuple de la mer)
var fonds: Node3D                    # V273 : les fonds (récifs, tombants, grands fonds) et la vie qui y nage
var chasses: Node3D                  # V275 : les chasses du large (des oiseaux qui plongent sur un banc)
var chasse_sm: Node3D                # V276 : la chasse sous-marine (le fusil harpon) et les dangers de la mer
var concours: Node3D                 # V277 : les concours de pêche de Grand-Ponton (Hameçon)
var construite: bool = false
var montree: bool = false
var etapes_faites: int = 0
var etapes_ms: Array = []            # [nom, ms]
var visites: Dictionary = {}         # les villages déjà vus
var voyages: int = 0
var _bateau_data: Dictionary = {}
var _bateau_terre: Node3D            # le bateau de chez nous, pendant qu'on lui a pris sa place
var _dort: Array = []                # ce qu'on a endormi dans la mer de chez nous : [nœud, process_mode, visible]
var _eau_terre: Dictionary = {}      # les couleurs de la mer de chez nous
var _dans: int = -1
var _inter_fait: bool = false
var portes_notees: int = 0           # V271 : les portes de Maréa inscrites (maisons et phares où l'on entre)


func _init() -> void:
	name = "Marea_v268"


func setup(m: Node, p: Node3D) -> void:
	main = m
	planete = p


func dire(texte: String, s: float = 6.0) -> void:
	if planete != null:
		planete.dire(texte, s)


# =================================================================== la construction

func nb_etapes() -> int:
	return Villages.VILLAGES.size() + 4 + Fonds.nb_etapes()


func construire() -> void:
	while not construite:
		construire_une_etape()


## Une étape de plus (le ciel, un village, puis le bateau et les poteaux). Vrai tant qu'il en reste.
func construire_une_etape() -> bool:
	if construite:
		return false
	var t0: int = Time.get_ticks_usec()
	var nom: String = ""
	if etapes_faites == 0:
		nom = "ciel"
		etapes_ms.clear()
		ciel = Ciel.new()
		ciel.name = "Ciel_marea"
		add_child(ciel)
		var we: WorldEnvironment = planete.get("_we") if planete != null else null
		ciel.construire(we.environment if we != null else null, planete.get("_soleil_terre") if planete != null else null)
		ciel.visible = false
		villages = Villages.new()
		villages.name = "Villages_marea"
		add_child(villages)
		villages.centre = CENTRE
		villages.visible = false
	elif not villages.tous_faits():
		nom = str(Villages.VILLAGES[villages.faits]["id"])
		villages.construire_un()
	elif bateau == null:
		nom = "bateau"
		bateau = Bateau.new()
		add_child(bateau)
		bateau.construire_v268(main, self, villages.pontons, villages.echelles)
		if not _bateau_data.is_empty():
			bateau.load_data(_bateau_data)
		bateau.visible = false
		_poser_poteaux()
		# V275 : les chasses du large (légères : rien ne se construit avant qu'une chasse se lève)
		chasses = Chasses.new()
		add_child(chasses)
		chasses.setup(main, self, CENTRE)
		chasses.visible = false
		# V276 : la chasse sous-marine et les dangers de la mer (rien ne se construit avant la plongée)
		chasse_sm = ChasseSM.new()
		add_child(chasse_sm)
		chasse_sm.setup(main, self, CENTRE)
		chasse_sm.visible = false
		# V277 : les concours de pêche (le tableau, à côté de l'étal d'Hameçon)
		concours = Concours.new()
		add_child(concours)
		concours.setup(main, self, CENTRE)
		concours.preparer()
	elif lignes == null:
		# V269 : les navettes et les bateaux des habitants (leurs routes autour des villages)
		nom = "lignes"
		lignes = Lignes.new()
		lignes.name = "Lignes_marea"
		add_child(lignes)
		lignes.construire(main, self, villages)
		lignes.visible = false
	elif gens == null:
		# V270 : les Ondins (le plan de marche des villages peuplés ; ils naissent un par image, une fois là)
		nom = "gens"
		gens = Gens.new()
		add_child(gens)
		gens.construire(main, self, villages)
		gens.visible = false
	else:
		# V273 : les fonds (les outils, la grille des hauteurs par bandes, le grand fond, la vie)
		if fonds == null:
			fonds = Fonds.new()
			fonds.setup(main, self, CENTRE)
			add_child(fonds)
			fonds.visible = false
		nom = "fonds_%d" % fonds.faits
		if not fonds.construire_un():
			construite = true
	etapes_ms.append([nom, float(Time.get_ticks_usec() - t0) / 1000.0])
	etapes_faites += 1
	if construite:
		var total: float = 0.0
		var pire: Array = ["", 0.0]
		for e in etapes_ms:
			total += float(e[1])
			if float(e[1]) > float(pire[1]):
				pire = e
		process_mode = Node.PROCESS_MODE_DISABLED
		print("ILE_MANGA_V268: Maréa construite en %d ms, %d étapes (la plus longue : %s, %d ms), %d triangles" % [int(total), etapes_ms.size(), str(pire[0]), int(pire[1]), villages.triangles])
	return not construite


## Un poteau indicateur au départ de chaque ponton : une flèche par village, tournée vers lui, sa distance.
func _poser_poteaux() -> void:
	poteaux = Node3D.new()
	poteaux.name = "Poteaux_marea"
	add_child(poteaux)
	poteaux.visible = false
	var bois := StandardMaterial3D.new()
	bois.albedo_texture = load("res://assets/textures/azur/planches.png")
	bois.roughness = 0.85
	var fut := CylinderMesh.new()
	fut.top_radius = 0.07
	fut.bottom_radius = 0.09
	fut.height = 4.2
	fut.radial_segments = 8
	var planche := BoxMesh.new()
	planche.size = Vector3(1.7, 0.24, 0.05)
	for i in range(villages.pontons.size()):
		var d: Dictionary = villages.pontons[i]
		var pied: Vector3 = (d["start"] as Vector3) + (d["axis"] as Vector3) * 1.2 - (d["side"] as Vector3) * 0.95
		var p := Node3D.new()
		p.name = "Poteau_%d" % i
		poteaux.add_child(p)
		p.global_position = pied
		var mf := MeshInstance3D.new()
		mf.mesh = fut
		mf.material_override = bois
		mf.position.y = 2.1
		p.add_child(mf)
		# le nom du village, en haut
		var titre := Label3D.new()
		titre.text = str(Villages.VILLAGES[i]["nom"])
		titre.font_size = 64
		titre.pixel_size = 0.0045
		titre.outline_size = 14
		titre.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		titre.modulate = Color(1.0, 0.95, 0.8)
		titre.position.y = 4.6
		p.add_child(titre)
		var rang: int = 0
		for j in range(Villages.VILLAGES.size()):
			if j == i:
				continue
			var cj: Vector3 = CENTRE + Vector3((Villages.VILLAGES[j]["pos"] as Vector2).x, 0.0, (Villages.VILLAGES[j]["pos"] as Vector2).y)
			var vers: Vector3 = cj - pied
			vers.y = 0.0
			var dist: float = vers.length()
			# (la planche pointe vers le village : son bout droit, +x, dans cette direction)
			var cap: float = atan2(-vers.z, vers.x)
			var fl := MeshInstance3D.new()
			fl.mesh = planche
			fl.material_override = bois
			fl.rotation.y = cap
			fl.position = Vector3(0, 3.95 - rang * 0.28, 0) + Basis(Vector3.UP, cap) * Vector3(0.72, 0, 0)
			p.add_child(fl)
			for face in [1.0, -1.0]:
				var l := Label3D.new()
				l.text = ("%s  %d m  →" if face > 0.0 else "←  %s  %d m") % [str(Villages.VILLAGES[j]["nom"]), int(round(dist / 10.0) * 10.0)]
				l.font_size = 40
				l.pixel_size = 0.0026
				l.outline_size = 0
				l.modulate = Color(0.1, 0.08, 0.06)
				l.shaded = false
				l.double_sided = false
				l.position = Vector3(0, 0, 0.03 * face)
				l.rotation.y = 0.0 if face > 0.0 else PI
				fl.add_child(l)
			rang += 1


# =================================================================== montrer, cacher

## Maréa visible (ses villages, son ciel, sa lumière, la mer et la nage réveillées, le bateau du héros à
## sa place) ou cachée (on est chez nous, ou sur Ysmara).
func montrer(oui: bool) -> void:
	if not construite or oui == montree:
		return
	montree = oui
	process_mode = Node.PROCESS_MODE_INHERIT if oui else Node.PROCESS_MODE_DISABLED
	villages.visible = oui
	ciel.visible = oui
	bateau.visible = oui
	poteaux.visible = oui
	lignes.visible = oui
	gens.visible = oui
	if fonds != null:
		fonds.visible = oui
	if chasses != null:
		chasses.visible = oui
	if chasse_sm != null:
		chasse_sm.visible = oui
	if concours != null:
		concours.visible = oui
		if not oui:
			concours.abandonner("Tu as quitté Maréa : ton concours est abandonné.")
	var we: WorldEnvironment = planete.get("_we") if planete != null else null
	if oui:
		if we != null:
			if planete._env_terre == null:
				planete._env_terre = we.environment
			we.environment = ciel.env
		_reveiller_mer()
		_echanger_bateau(true)
		_inscrire()
	else:
		_echanger_bateau(false)
		_rendormir_mer()
		if we != null and planete._env_terre != null:
			we.environment = planete._env_terre
			planete._env_terre = null
		_dans = -1


## La mer de chez nous sert ici : l'océan animé (réveillé, teinté), la nage (mer_v55 ; ses fonds, l'Atlantide
## et sa faune restent endormis). planete_v222.reveiller_terre remettra l'océan et la mer comme avant.
func _reveiller_mer() -> void:
	if main == null:
		return
	var oc: Node3D = main.get("ocean")
	if oc != null:
		oc.process_mode = Node.PROCESS_MODE_INHERIT
		oc.visible = true
	var mat: ShaderMaterial = main.get("ocean_material")
	if mat != null and _eau_terre.is_empty():
		_eau_terre = {"shallow_color": mat.get_shader_parameter("shallow_color"), "deep_color": mat.get_shader_parameter("deep_color")}
		mat.set_shader_parameter("shallow_color", Color(0.1, 0.7, 0.66))
		mat.set_shader_parameter("deep_color", Color(0.008, 0.085, 0.2))
	var mer: Node3D = main.get("mer_v55")
	if mer != null and _dort.is_empty():
		mer.process_mode = Node.PROCESS_MODE_INHERIT
		mer.visible = true
		for nom in ["fond", "atl", "vie"]:
			var n: Variant = mer.get(nom)
			if n is Node3D:
				_dort.append([n, (n as Node3D).process_mode, (n as Node3D).visible])
				(n as Node3D).process_mode = Node.PROCESS_MODE_DISABLED
				(n as Node3D).visible = false
		mer.set("monde_v268", self)
		# (sous l'eau, c'est la brume de Maréa qu'elle teinte, et son soleil qu'elle baisse)
		if str(mer.get("_env_mode")) != "":
			mer._apply_env("")
		mer.set("_env", ciel.env)
		mer.set("_sun", ciel.soleil)
		mer.set("_env_base", {})


func _rendormir_mer() -> void:
	if main == null:
		return
	var mat: ShaderMaterial = main.get("ocean_material")
	if mat != null and not _eau_terre.is_empty():
		for k in _eau_terre:
			mat.set_shader_parameter(k, _eau_terre[k])
		_eau_terre = {}
	var mer: Node3D = main.get("mer_v55")
	if mer != null:
		if str(mer.get("_env_mode")) != "":
			mer._apply_env("")
			mer._set_muffled(false)
		mer.set("monde_v268", null)
		mer.set("_env_base", {})
		mer._find_env()
	for e in _dort:
		if is_instance_valid(e[0]):
			(e[0] as Node3D).process_mode = int(e[1])
			(e[0] as Node3D).visible = bool(e[2])
	_dort.clear()


## Tant qu'on est sur Maréa, « le bateau » du jeu (main.boat_v29) est celui d'ici, pareil à celui de chez nous.
func _echanger_bateau(ici: bool) -> void:
	if main == null or bateau == null:
		return
	var actuel: Variant = main.get("boat_v29")
	if ici:
		if actuel != bateau:
			_bateau_terre = actuel
			if _bateau_terre != null and _bateau_terre.has_method("evolution"):
				bateau.set_evolution(_bateau_terre.evolution())
			main.set("boat_v29", bateau)
	elif actuel == bateau:
		if bool(bateau.driving):
			bateau.driving = false
			bateau.speed = 0.0
			bateau._spy_off_now()
		main.set("boat_v29", _bateau_terre)


## Le bateau de chez nous (pour la sauvegarde : c'est lui qu'on garde sous « bateau », pas celui d'ici).
func bateau_terre() -> Node3D:
	return _bateau_terre


func _inscrire() -> void:
	if _inter_fait or main == null:
		return
	var d: Node = main.get("donjon_v35")
	if d == null:
		return
	_inter_fait = true
	var p: Node3D = planete
	d._interactions.append({"id": "marea_rentrer", "pos": AIRE + Vector3.UP * 0.6, "radius": 7.5,
		"text": "E : monter dans le Vaisseau des Lumens (rentrer chez nous)", "vr": "Gâchette : rentrer chez nous",
		"call": func(): p.demander_retour_eau(), "when": func(): return str(p.lieu) == "eau"})
	lignes.inscrire(d, p)


# =================================================================== le fond, les limites

## La hauteur du fond de la mer (monde) ; main._height_at passe par ici quand on est sur Maréa.
func hauteur(x: float, z: float) -> float:
	return Villages.fond_rel(x - CENTRE.x, z - CENTRE.z)


func pres(x: float, z: float) -> bool:
	return absf(x - CENTRE.x) < 2600.0 and absf(z - CENTRE.z) < 2600.0


## A-t-on le droit d'être là, à pied ou à la nage ? (partout, jusqu'à la brume du large)
func pied_ok(p: Vector3) -> bool:
	return Vector2(p.x - CENTRE.x, p.z - CENTRE.z).length() < RAYON + 60.0


## mer_v55 le demande : ce point est-il dans la mer de Maréa ?
func dans_la_mer(p: Vector3) -> bool:
	return Vector2(p.x - CENTRE.x, p.z - CENTRE.z).length() < RAYON + 80.0


func navigable(p: Vector3) -> bool:
	return Vector2(p.x - CENTRE.x, p.z - CENTRE.z).length() < RAYON


## Le bateau du héros bute-t-il ici ? (des pilotis, un bateau à quai, le rocher, un fond trop haut)
func bloque_bateau(p: Vector3) -> bool:
	return villages.bloque(p, 0.2) or hauteur(p.x, p.z) > MER - 0.55 or (lignes != null and lignes.bloque(p, 0.2))


## Un retour à la vie, un chargement de partie… sur Maréa : à l'Escale, face au village.
func point_de_retour() -> Array:
	return [AIRE + Vector3(0, 0.1, -10.0), Vector3.FORWARD]


# =================================================================== chaque image

## Tant qu'on est sur Maréa (planete_v222 l'appelle) : la mer suit le joueur, le ciel suit l'heure, les
## villages vivent ; un village où l'on arrive pour la première fois se présente.
func tick(delta: float, p: Vector3) -> void:
	if not construite:
		return
	# V277 : le concours de pêche court aussi quand on est dans une maison
	if concours != null:
		concours.tick(delta)
	# V270 : un Ondin naît à chaque image, tant qu'il en reste ; V271 : ensuite, on inscrit les portes des maisons
	# (les habitants nés, chacun retrouve la sienne)
	if gens.en_attente() > 0:
		gens.pas()
	elif portes_notees == 0:
		portes_notees = MaisonsMarea.noter(villages)
		print("ILE_MANGA_V271: %d maisons de Maréa où l'on entre" % portes_notees)
	# V271 : dans une maison (bâtie loin sous la mer) : Maréa attend dehors, telle quelle. Les navettes
	# continuent leur tour ; ni la mer, ni le ciel, ni son soleil ne touchent à la pièce.
	if planete != null and planete.dedans():
		ciel.soleil.visible = false
		ciel.lune.visible = false
		lignes.tick(delta, p)
		return
	_suivre(p)
	ciel.espace = 0.0
	ciel.altitude = p.y
	_ciel(delta)
	villages.tick(delta, p)
	lignes.tick(delta, p)
	fonds.tick(delta, p)
	if chasses != null:
		chasses.tick(delta, p)
	if chasse_sm != null:
		chasse_sm.tick(delta)
	var iv: int = villages.village_a(p)
	if iv != _dans:
		_dans = iv
		if iv >= 0:
			var id: String = str(Villages.VILLAGES[iv]["id"])
			if not visites.has(id):
				visites[id] = true
				if main != null and main.has_method("jingle"):
					main.jingle("decouverte")
				dire(str(DECOUVERTES.get(id, Villages.VILLAGES[iv]["nom"])), 9.0)
			elif main != null and main.has_method("_show_message_v28"):
				main._show_message_v28(str(Villages.VILLAGES[iv]["nom"]))


## Pendant le voyage, une fois Maréa montrée : la mer sous le vaisseau, le ciel qui passe de l'espace à l'air.
func voyage_tick(delta: float, p: Vector3, espace: float) -> void:
	if not construite or not montree:
		return
	_suivre(p)
	ciel.espace = espace
	ciel.altitude = p.y
	_ciel(delta)


func _suivre(p: Vector3) -> void:
	var oc: Node3D = main.get("ocean") if main != null else null
	if oc != null:
		oc.position.x = snappedf(p.x, 40.0)
		oc.position.z = snappedf(p.z, 40.0)


func _ciel(delta: float) -> void:
	var tp: Node = main.get("temps_v56") if main != null else null
	var heure: float = float(tp.hour) if tp != null else 10.0
	# (la tête sous l'eau, c'est mer_v55 qui tient la brume : on ne la lui reprend pas)
	var mer: Node = main.get("mer_v55") if main != null else null
	if mer == null or not bool(mer.get("under")):
		ciel.regler(heure)
	ciel.avancer(delta)
	villages.regler_nuit(1.0 - ciel.jour)


## La musique sur Maréa : celle du large.
func musique(_prevue: String) -> String:
	return "large"


## Ce que le joueur a trouvé sur Maréa (pour les conversations).
func trouvailles() -> Dictionary:
	return {"marea": 1 if voyages > 0 else 0, "villages_marea": visites.size()}


# =================================================================== sauvegarde

func serialize() -> Dictionary:
	return {"visites": visites.keys(), "voyages": voyages, "bateau": bateau.serialize() if bateau != null and construite else _bateau_data}


func load_data(d: Dictionary) -> void:
	visites.clear()
	var v: Variant = d.get("visites", [])
	if v is Array:
		for k in v:
			visites[str(k)] = true
	voyages = int(d.get("voyages", 0))
	var b: Variant = d.get("bateau", {})
	_bateau_data = b if b is Dictionary else {}
	_dans = -1
	if bateau != null and construite:
		bateau.driving = false
		bateau.load_data(_bateau_data)
