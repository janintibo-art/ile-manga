extends Node
## V192 : la portée des petites choses. La mesure de fluidité (tests/outils/photos_pc.gd) l'a montré : du
## Boulevard des Néons, en regardant vers le quai, le jeu dessinait tout l'archipel jusqu'au moindre banc,
## au moindre caillou, à plus d'un kilomètre : 16 000 pièces, 21 millions de triangles, 33 images/s sur une
## RTX 4070 (le processeur débordé : 11,5 ms pour préparer l'image, contre 1,2 ms ailleurs).
## La règle : un objet de moins de TAILLE_MAX m (sa boîte, en diagonale) n'est plus dessiné au-delà d'une
## distance qui grandit avec lui : PORTEE_MIN m + PAR_METRE m par mètre de taille, PORTEE_MAX m au plus.
## Une poubelle (1,3 m) : 300 m ; un banc (2,2 m) : 340 m ; une maison (12 m) : 730 m ; une tour de 25 m :
## 1 200 m. À ces distances, l'objet tient en quelques points de l'écran. Les grandes masses (les îles, les
## tours, les falaises, les châteaux, les lots fusionnés de Kit.Batch) restent visibles de partout.
## Ce qui a déjà sa propre portée (l'herbe, les fleurs, les arbres des îles…) n'est pas touché. Un objet peut
## y échapper : set_meta("portee_libre", true) avant de l'ajouter à la scène.
## Posé au début de main._ready : il voit passer tout ce qui est construit, au chargement et ensuite.

const TAILLE_MAX := 30.0
const PORTEE_MIN := 250.0
const PAR_METRE := 40.0
const PORTEE_MAX := 1200.0

var reglees: int = 0              # combien d'objets ont reçu une portée
## V248 : ceux qu'on revoit plus tard (un objet sans forme à son arrivée, un corps porté par un squelette,
## une lampe). Une file par délai — REVOIR_MS : 3 s après l'arrivée, puis 12 s après, puis 45 s après (donc à
## 3 s, 15 s et 60 s) : dans chaque file les échéances se suivent, on ne regarde que la tête, et une file qui
## attend ne coûte rien. Un objet toujours sans forme après une minute (la ficelle d'un cerf-volant, tracée
## quand on joue ; l'étiquette d'un habitant qui n'a pas encore parlé) passe dans la liste lente : revue une
## fois par minute, tant qu'il vit. (Le contrôle des règles l'a montré : s'arrêter à la minute laissait sans
## portée ce qui prend forme plus tard.)
const REVOIR_MS := [3000, 12000, 45000]
const LENTS_MS := 60000
var _files: Array = [[], [], []]  # une file par délai : [objet, heure (ms)] ou [lampe, heure, étape]
var _tetes: Array = [0, 0, 0]     # où en est la tête de chaque file
var _lents: Array = []            # la liste lente
var _lents_i: int = -1            # le passage en cours dans la liste lente (-1 : aucun)
var _lents_fin: int = 0
var _lents_heure: int = 0         # l'heure du prochain passage (ms)
var _sq_heure: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# V248 : le réglage « Lampes lointaines » (Paramètres > Image)
	var cfg := ConfigFile.new()
	if cfg.load(REGLAGES) == OK:
		lampes_loin_eteintes = bool(cfg.get_value("image", "lampes_loin_eteintes", false))
	get_tree().node_added.connect(_ajoute)


## V248 : ceux qu'on revoit (au plus 200 par image)
func _process(_delta: float) -> void:
	var maintenant: int = Time.get_ticks_msec()
	var k: int = 0
	for f in _files.size():
		var file: Array = _files[f]
		if file.is_empty():
			continue
		var i: int = int(_tetes[f])
		while k < 200 and i < file.size() and int((file[i] as Array)[1]) <= maintenant:
			var e: Array = file[i]
			i += 1
			k += 1
			if e.size() > 2:
				_revoir_lampe(e[0], int(e[2]))
			else:
				_revoir(e[0])
		if i >= file.size():
			file.clear()
			i = 0
		elif i > 1024:
			# (la tête a bien avancé : on rend la place)
			_files[f] = file.slice(i)
			i = 0
		_tetes[f] = i
	# la liste lente : un passage par minute
	if _lents_i < 0 and not _lents.is_empty() and maintenant >= _lents_heure:
		_lents_i = 0
		_lents_fin = _lents.size()
	if _lents_i >= 0:
		while k < 200 and _lents_i < _lents_fin:
			var o: Variant = _lents[_lents_i]
			_lents_i += 1
			k += 1
			_revoir(o)
		if _lents_i >= _lents_fin:
			# (ceux qui sont toujours sans forme se sont réinscrits à la suite)
			_lents = _lents.slice(_lents_fin)
			_lents_i = -1
			_lents_heure = maintenant + LENTS_MS
	if k > 0 and maintenant - _sq_heure > 2000:
		_squelettes.clear()
		_sq_heure = maintenant


func _revoir(n: Variant) -> void:
	if n == null or not is_instance_valid(n):
		return
	if (n as Object).has_meta("portee_file_v248"):
		(n as Object).remove_meta("portee_file_v248")
	_regler(n)


## Revoir sans attendre la minute les objets restés sans forme (un script qui vient de tracer le sien peut
## le demander ; les essais aussi)
func revoir_les_lents() -> void:
	_lents_heure = 0


func _ajoute(n: Node) -> void:
	if n is CPUParticles3D or n is GPUParticles3D:
		_regler_grains.call_deferred(n)
	elif n is GeometryInstance3D:
		_regler.call_deferred(n)
	elif n is OmniLight3D or n is SpotLight3D:
		_regler_lampe.call_deferred(n)


## La distance au-delà de laquelle un objet de cette taille n'est plus dessiné (0 : toujours dessiné)
static func portee(taille: float) -> float:
	if taille <= 0.01 or taille >= TAILLE_MAX:
		return 0.0
	return clampf(PORTEE_MIN + PAR_METRE * taille, PORTEE_MIN, PORTEE_MAX)


## (V219 : « n » sans type : un objet créé puis détruit dans la même image — un effet de sort, un essai —
## arrivait ici déjà détruit, et le moteur écrivait une erreur dans le journal avant même d'entrer.)
func _regler(n: Variant) -> void:
	if n == null or not is_instance_valid(n) or not (n is GeometryInstance3D) or not (n as Node).is_inside_tree():
		return
	var g := n as GeometryInstance3D
	if g.has_meta("portee_auto_v248"):
		_regler_grand_corps(g)
		return
	if g.visibility_range_end > 0.0 or g.visibility_range_begin > 0.0 or g.has_meta("portee_libre"):
		return
	if g is MultiMeshInstance3D:
		_regler_nappe(g as MultiMeshInstance3D)
		return
	var ab: AABB = g.get_aabb()
	if ab.size == Vector3.ZERO:
		# V248 : pas encore de forme (une étiquette au texte vide, un signe sans image, un maillage donné après
		# coup) : on y revient trois secondes plus tard, puis à quinze secondes, puis à une minute, puis une
		# fois par minute tant qu'il vit. (Avant, un tel objet n'avait jamais de portée.)
		if g.has_meta("portee_file_v248"):
			return                # (il attend déjà son tour)
		g.set_meta("portee_file_v248", true)
		var vues: int = int(g.get_meta("portee_revue_v248", 0))
		if vues < REVOIR_MS.size():
			g.set_meta("portee_revue_v248", vues + 1)
			(_files[vues] as Array).append([g, Time.get_ticks_msec() + int(REVOIR_MS[vues])])
		else:
			_lents.append(g)
		return
	var s: Vector3 = g.global_transform.basis.get_scale()
	var taille: float = (ab.size * s.abs()).length()
	var p: float = portee(taille)
	# V248 : une boîte minuscule (un centimètre et moins : le pont d'une paire de lunettes ; un vêtement porté
	# par un squelette, dont la boîte est prise au repos, dans le repère des os) reçoit la portée la plus
	# courte. (Avant, elle n'en avait aucune : de loin, le corps s'effaçait et pas l'habit.)
	if p <= 0.0 and taille > 0.0 and taille <= 0.01:
		p = PORTEE_MIN
	if p <= 0.0:
		return
	g.visibility_range_end = p
	reglees += 1
	# V248 : un maillage porté par un squelette : sa boîte ne dit pas sa vraie taille. On y revient une fois
	# (le corps a pris sa taille et sa pose) : si c'est un grand corps, sa portée suit la taille du squelette.
	if g.get_parent() is Skeleton3D and not g.has_meta("portee_corps_v248"):
		g.set_meta("portee_corps_v248", true)
		g.set_meta("portee_auto_v248", p)
		(_files[0] as Array).append([g, Time.get_ticks_msec() + int(REVOIR_MS[0])])


## V228 : les objets posés par nappes (les enrochements des jetées, les ruines, les guirlandes, les jardins
## des tours… : un seul nœud pour des centaines de pièces). La nappe entière fait plus de TAILLE_MAX m : elle
## n'avait donc aucune portée, et ses milliers de petites pièces étaient dessinées de partout. La règle est
## la même que pour un objet seul, appliquée à UNE pièce de la nappe : la nappe n'est plus dessinée quand
## on est plus loin de son centre que son rayon + la portée d'une de ses pièces. Une nappe de grandes pièces
## (des tours) reste visible de partout.
var nappes_v228: int = 0


func _regler_nappe(g: MultiMeshInstance3D) -> void:
	var mm: MultiMesh = g.multimesh
	if mm == null or mm.mesh == null:
		return
	var nb: int = mm.instance_count
	if nb <= 0:
		# (pas encore remplie : on y revient une fois, un peu plus tard)
		if not g.has_meta("portee_revue_v228"):
			g.set_meta("portee_revue_v228", true)
			get_tree().create_timer(3.0).timeout.connect(_regler.bind(g))
		return
	var boite: AABB = mm.mesh.get_aabb()
	# (V229 : toute la nappe lue en UNE fois — lire les pièces une à une fait attendre le second cœur à
	# chaque appel : des milliers d'attentes au chargement)
	var tampon: PackedFloat32Array = mm.buffer
	var pas_f: int = 12 + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)
	if mm.transform_format != MultiMesh.TRANSFORM_3D or tampon.size() < nb * pas_f:
		return
	var pas: int = maxi(1, nb / 1500)
	var etendue := AABB()
	var premier: bool = true
	var echelle: float = 0.0
	var i: int = 0
	while i < nb:
		var o: int = i * pas_f
		var origine := Vector3(tampon[o + 3], tampon[o + 7], tampon[o + 11])
		echelle = maxf(echelle, maxf(Vector3(tampon[o], tampon[o + 4], tampon[o + 8]).length(), maxf(Vector3(tampon[o + 1], tampon[o + 5], tampon[o + 9]).length(), Vector3(tampon[o + 2], tampon[o + 6], tampon[o + 10]).length())))
		if premier:
			etendue = AABB(origine, Vector3.ZERO)
			premier = false
		else:
			etendue = etendue.expand(origine)
		i += pas
	# (sans carte graphique — les essais — le moteur ne rend pas la place des pièces : on ne règle rien)
	if nb > 1 and etendue.size == Vector3.ZERO:
		return
	var s: Vector3 = g.global_transform.basis.get_scale().abs()
	var piece: float = boite.size.length() * echelle * s[s.max_axis_index()]
	var large: float = (etendue.size * s).length() + piece
	var p: float = 0.0
	if large < TAILLE_MAX:
		p = portee(large)
	else:
		var pp: float = portee(piece)
		if pp > 0.0:
			p = large * 0.55 + pp
	if p <= 0.0:
		return
	g.visibility_range_end = p
	reglees += 1
	nappes_v228 += 1


## V248 (le grand check-up) : les lampes. Le contrôle des règles (tests/outils/audit_regles.py) en a compté
## 1 725 dans notre monde, dont 924 sans aucune limite de distance : une torche du Royaume des Racines à 70 m
## sous terre, une lampe de Forgefer, une lanterne du Temple englouti « éclairaient » encore à trois
## kilomètres ; le moteur les rangeait à chaque image (et au-delà de 512 lampes dans le champ, il en laisse
## tomber au hasard). Depuis la V70, les villes neuves donnent à leurs lampes un fondu avec la distance (50 à
## 60 m à Montjoie, à Port-Boucan) ; les autres n'en avaient pas. Deux cas, pour une lampe qui n'a pas son
## propre fondu :
##  - elle est ENFERMÉE (sous terre, ou sous la mer, plus bas que LAMPE_SOUS : les Racines, Forgefer, le
##    Temple, l'Atlantide, les mines, les souterrains) : on ne peut pas voir ce qu'elle éclaire depuis le
##    dehors, et aucun de ces lieux n'est plus grand que le fondu (le plus long, le Temple : 290 m). Elle
##    s'efface entre LAMPE_MIN m (ou LAMPE_FOIS fois sa portée, si c'est plus) et un quart plus loin. Rien
##    ne change à l'image.
##  - elle est À L'AIR LIBRE (une lanterne de Port-Azur, du Bois-Doré, une fenêtre du château) : de loin, la
##    tache qu'elle éclaire fait partie de la nuit. C'est un réglage d'image, donc le choix de l'auteur :
##    Paramètres > Image > « Lampes lointaines : allumées / éteintes ». Allumées (comme avant) tant qu'il n'a
##    pas choisi ; éteintes, elles suivent la même règle que les lampes enfermées.
## Une lampe est rangée dans un cas à son arrivée, puis revue (3 s, 15 s, 60 s plus tard) : créée à un
## endroit et posée ensuite à un autre (un souvenir du château posé sur son meuble, un objet qui attendait sa
## place), elle change de cas. Une lampe échappe à tout cela avec set_meta("portee_libre", true).
const LAMPE_MIN := 300.0
const LAMPE_FOIS := 25.0
const LAMPE_SOUS := -12.0                 # m : plus bas, on est sous terre ou sous la mer (comme cache_v215)
const REGLAGES := "user://reglages_son.cfg"
var lampes_v248: int = 0                  # les lampes enfermées qui ont reçu leur fondu
var lampes_libres: Array = []             # les lampes à l'air libre (celles que le réglage concerne)
var lampes_loin_eteintes: bool = false    # le réglage : les lampes lointaines s'effacent-elles ?
var cle_lampes: String = "lampes_loin_eteintes"    # le nom du réglage (le casque a le sien)
var _libres_tri: int = 2000               # au-delà, on retire de la liste les lampes détruites depuis


static func fondu_lampe(portee_lampe: float) -> float:
	return maxf(LAMPE_MIN, LAMPE_FOIS * portee_lampe)


## La lampe est-elle enfermée (sous terre, sous la mer) : ce qu'elle éclaire ne se voit pas du dehors ?
## (Le seul repère sûr est la profondeur. « À plus de deux mètres sous le sol d'une île » a été essayé : le
## contrôle a montré qu'il n'attrapait que des lampes rangées en attendant leur place — les bouquets du feu
## d'artifice de Larsen au point zéro du monde, les souvenirs du château avant qu'on les pose.)
func lampe_enfermee(l: Node3D) -> bool:
	return l.global_position.y < LAMPE_SOUS


func _portee_lampe(l: Light3D) -> float:
	return (l as OmniLight3D).omni_range if l is OmniLight3D else (l as SpotLight3D).spot_range


func _donner_fondu(l: Light3D) -> void:
	var debut: float = fondu_lampe(_portee_lampe(l))
	l.distance_fade_enabled = true
	l.distance_fade_begin = debut
	l.distance_fade_length = debut * 0.25
	# (son ombre, si elle en a une, tient jusqu'au début du fondu : rien ne change avant)
	l.distance_fade_shadow = debut


func _regler_lampe(n: Variant) -> void:
	if n == null or not is_instance_valid(n) or not (n is OmniLight3D or n is SpotLight3D) or not (n as Node).is_inside_tree():
		return
	var l := n as Light3D
	if l.distance_fade_enabled or l.has_meta("portee_libre") or l.has_meta("lampe_libre_v248") or l.has_meta("lampe_enfermee_v248"):
		return
	_ranger_lampe(l, lampe_enfermee(l))
	(_files[0] as Array).append([l, Time.get_ticks_msec() + int(REVOIR_MS[0]), 0])


func _ranger_lampe(l: Light3D, enfermee: bool) -> void:
	if enfermee:
		l.set_meta("lampe_enfermee_v248", true)
		_donner_fondu(l)
		lampes_v248 += 1
		return
	# à l'air libre : c'est le réglage qui décide
	l.set_meta("lampe_libre_v248", true)
	lampes_libres.append(l)
	if lampes_loin_eteintes:
		_donner_fondu(l)
	if lampes_libres.size() > _libres_tri:
		# (les lampes détruites depuis — celles d'un intérieur qu'on a quitté — sortent de la liste)
		var vivantes: Array = []
		for x in lampes_libres:
			if is_instance_valid(x):
				vivantes.append(x)
		lampes_libres = vivantes
		_libres_tri = maxi(2000, vivantes.size() * 2)


## Une lampe revue : a-t-elle été posée ailleurs depuis son arrivée (de l'air libre sous terre, ou l'inverse) ?
func _revoir_lampe(n: Variant, etape: int) -> void:
	if n == null or not is_instance_valid(n) or not (n is OmniLight3D or n is SpotLight3D):
		return
	var l := n as Light3D
	if l.is_inside_tree() and not l.has_meta("portee_libre"):
		var enfermee: bool = lampe_enfermee(l)
		if enfermee and l.has_meta("lampe_libre_v248"):
			l.remove_meta("lampe_libre_v248")
			lampes_libres.erase(l)
			# (si son script lui a donné entre-temps un fondu à lui, on le lui laisse)
			if not l.distance_fade_enabled or lampes_loin_eteintes:
				_ranger_lampe(l, true)
		elif not enfermee and l.has_meta("lampe_enfermee_v248"):
			l.remove_meta("lampe_enfermee_v248")
			lampes_v248 -= 1
			# (si son script lui a donné entre-temps un fondu à lui, on le lui laisse)
			if absf(l.distance_fade_begin - fondu_lampe(_portee_lampe(l))) < 0.01:
				l.distance_fade_enabled = false
				_ranger_lampe(l, false)
	if etape + 1 < REVOIR_MS.size():
		(_files[etape + 1] as Array).append([l, Time.get_ticks_msec() + int(REVOIR_MS[etape + 1]), etape + 1])


## V285 (choix de l'auteur) : au casque (et au casque simulé), les lampes lointaines sont éteintes tant qu'on ne les
## a pas rallumées dans le menu ; le casque a son réglage à lui, l'écran garde le sien.
func passer_au_casque() -> void:
	cle_lampes = "lampes_loin_eteintes_casque"
	var cfg := ConfigFile.new()
	cfg.load(REGLAGES)
	regler_lampes_loin(bool(cfg.get_value("image", cle_lampes, true)), false)


func libelle_lampes() -> String:
	return "Lampes lointaines : éteintes" if lampes_loin_eteintes else "Lampes lointaines : allumées"


## Le réglage change (Paramètres > Image) : toutes les lampes à l'air libre le suivent
func regler_lampes_loin(eteintes: bool, garder: bool = true) -> void:
	lampes_loin_eteintes = eteintes
	if garder:
		var cfg := ConfigFile.new()
		cfg.load(REGLAGES)
		cfg.set_value("image", cle_lampes, eteintes)
		cfg.save(REGLAGES)
	var vivantes: Array = []
	for l in lampes_libres:
		if not is_instance_valid(l):
			continue
		vivantes.append(l)
		if eteintes:
			_donner_fondu(l as Light3D)
		else:
			(l as Light3D).distance_fade_enabled = false
	lampes_libres = vivantes
	print("ILE_MANGA_V248: lampes lointaines : %s (%d lampes à l'air libre, %d enfermées)" % ["éteintes" if eteintes else "allumées", lampes_libres.size(), lampes_v248])


func basculer_lampes() -> void:
	regler_lampes_loin(not lampes_loin_eteintes)


## V248 : les particules (les feux, les fumées, les fontaines, les lucioles, les sillages). Le moteur ne
## donne pas de boîte à un jeu de particules : la règle des petites choses ne les voyait pas, et 454 jeux
## sur 615 étaient dessinés (et calculés) de n'importe où. On estime ici l'étendue du jeu — d'où partent les
## grains, jusqu'où ils vont pendant leur vie — et on lui applique la même règle qu'à un objet de cette
## taille (mesuré dans le jeu : une torche, 350 m ; le feu de camp du village, 700 m ; une fumée de
## cheminée, 900 à 1 100 m ; un panache de volcan, une pluie, un feu d'artifice — 30 m et plus : toujours).
## Au-delà, la veille (V218) ne calcule plus celles du processeur.
var grains_v248: int = 0


## L'étendue d'un jeu de particules du processeur, en mètres (large : on prend le plus loin qu'un grain
## puisse aller, dans tous les sens)
static func etendue_grains(pt: CPUParticles3D) -> float:
	var depart: float = 0.0
	match pt.emission_shape:
		CPUParticles3D.EMISSION_SHAPE_SPHERE, CPUParticles3D.EMISSION_SHAPE_SPHERE_SURFACE:
			depart = pt.emission_sphere_radius
		CPUParticles3D.EMISSION_SHAPE_BOX:
			depart = pt.emission_box_extents.length()
		CPUParticles3D.EMISSION_SHAPE_RING:
			depart = maxf(pt.emission_ring_radius, pt.emission_ring_height)
		CPUParticles3D.EMISSION_SHAPE_POINTS, CPUParticles3D.EMISSION_SHAPE_DIRECTED_POINTS:
			for q in pt.emission_points:
				depart = maxf(depart, q.length())
	var vie: float = pt.lifetime
	var pousse: float = pt.gravity.length() + maxf(absf(pt.linear_accel_max), absf(pt.linear_accel_min)) + maxf(absf(pt.radial_accel_max), absf(pt.radial_accel_min))
	var course: float = pt.initial_velocity_max * vie + 0.5 * pousse * vie * vie
	var grain: float = pt.scale_amount_max * (pt.mesh.get_aabb().size.length() if pt.mesh != null else 0.2)
	var s: Vector3 = pt.global_transform.basis.get_scale().abs()
	return 2.0 * (depart + course) * s[s.max_axis_index()] + grain


func _regler_grains(n: Variant) -> void:
	if n == null or not is_instance_valid(n) or not (n is GeometryInstance3D) or not (n as Node).is_inside_tree():
		return
	var g := n as GeometryInstance3D
	if g.visibility_range_end > 0.0 or g.visibility_range_begin > 0.0 or g.has_meta("portee_libre"):
		return
	var taille: float = 0.0
	if g is CPUParticles3D:
		taille = etendue_grains(g as CPUParticles3D)
	elif g is GPUParticles3D:
		var s: Vector3 = g.global_transform.basis.get_scale().abs()
		taille = ((g as GPUParticles3D).visibility_aabb.size * s).length()
	var p: float = portee(taille)
	if p <= 0.0:
		return
	g.visibility_range_end = p
	grains_v248 += 1


## V248 : les grands corps. Le grand contrôle des règles l'a montré : les géants de l'Île des Géants (15 m de
## haut) n'étaient plus dessinés au-delà de 250 m, comme un habitant ordinaire — la boîte d'un maillage porté
## par un squelette est prise au repos, dans le repère des os (deux centimètres pour un géant comme pour un
## enfant). Ils devaient pourtant se voir jusqu'à leur distance de veille (520 m) : entre les deux, l'île
## semblait vide, et ils apparaissaient d'un coup. La vraie taille d'un corps est celle de son squelette ;
## à partir de GRAND_CORPS mètres, c'est elle qui donne la portée (un géant de 15 m : 850 m). Les habitants
## ordinaires gardent la leur.
const GRAND_CORPS := 4.0
var grands_corps_v248: int = 0
var _squelettes: Dictionary = {}          # squelette (id) -> sa taille dans le monde


## La taille d'un squelette dans le monde (la boîte de ses os), en mètres
static func taille_squelette(sk: Skeleton3D) -> float:
	var boite := AABB()
	var premier: bool = true
	var xf: Transform3D = sk.global_transform
	for b in range(sk.get_bone_count()):
		var q: Vector3 = xf * sk.get_bone_global_pose(b).origin
		if premier:
			boite = AABB(q, Vector3.ZERO)
			premier = false
		else:
			boite = boite.expand(q)
	return boite.size.length()


func _regler_grand_corps(g: GeometryInstance3D) -> void:
	var auto: float = float(g.get_meta("portee_auto_v248"))
	g.remove_meta("portee_auto_v248")
	var sk: Variant = g.get_parent()
	# (entre-temps, son script lui a donné une autre portée : on la respecte)
	if not (sk is Skeleton3D) or absf(g.visibility_range_end - auto) > 0.01:
		return
	var id: int = (sk as Skeleton3D).get_instance_id()
	if not _squelettes.has(id):
		_squelettes[id] = taille_squelette(sk as Skeleton3D)
	var taille: float = float(_squelettes[id])
	if taille < GRAND_CORPS:
		return
	g.visibility_range_end = portee(taille)
	grands_corps_v248 += 1

