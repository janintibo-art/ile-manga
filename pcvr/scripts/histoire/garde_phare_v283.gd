extends Node
## V283 : LA GARDE DU PHARE (la grande histoire, chapitre 1 : histoire/chapitre1_v283.gd). À vingt-deux heures,
## sur la galerie du phare de Port-Azur, les robots de « Lueurs & Cie » viennent voler la plus grande lumière de
## la ville. On les vise (la caméra au PC, la main droite au casque), et Mèche leur lance une étincelle (E, le
## clic, la gâchette) :
##  1. LES RAMASSEURS, huit petits robots, trois à la fois : ils tournent autour de la lanterne et boivent sa
##     lumière ; touchés, ils vrillent et tombent à l'eau, et le phare retrouve un peu de force ;
##  2. LE GRAND COLLECTEUR (celui de la teuf), avec un « bocal familial » : il boit le phare tout entier ; les
##     étincelles ne lui font rien… jusqu'à ce que son bocal soit plein : là, il clignote quelques secondes, et une
##     étincelle le fait éclater. Trop tôt : rien. Trop tard : il se vide un peu et recommence ;
##  3. L'ÉCLAT : toutes les lumières volées sortent d'un coup et rentrent chez elles, réverbère après réverbère
##     (chapitre1 donne leurs places), le phare éblouit, le robot tombe à l'eau et perd son registre.
## Si le phare s'éteint : la lampe de secours, et on recommence (ils boivent moins vite à chaque essai). Si on
## s'en va : tout s'arrête, on peut revenir. Rien ne prend la caméra. L'heure est arrêtée pendant la garde.
## API : setup(main, H, port), commencer(), arreter(), image(delta), actif(), tirer(), invite(), phase,
## force (0 à 1 : ce qu'il reste au phare), gagnee (signal : le registre est posé, à « ou_registre »).

signal gagnee

const Collecteur = preload("res://scripts/histoire/collecteur_v282.gd")
const RAMASSEURS: int = 8
const ENSEMBLE: int = 3
const BOIT: float = 0.024               # la part du phare qu'un Ramasseur boit, par seconde
const RENDU: float = 0.1                # ce que le phare retrouve quand on en touche un
const PORTEE: float = 18.0
const RECHARGE: float = 0.7
const REMPLIR: float = 13.0             # le grand robot remplit son bocal en tant de secondes
const PLEIN: float = 5.5                # la fenêtre où l'étincelle le fait éclater
const BASE: float = 0.8                 # la force du phare pendant la garde (il est déjà affaibli)
const DITS := ["LUMIÈRE EN VUE.", "JE PRENDS.", "BIP. À MOI.", "COLLECTE EN COURS.", "NE FAITES PAS ATTENTION À MOI."]
const TOUCHES := ["AÏE. CORRECTION : BIP.", "RAPPORT D'INCIDENT : AÏE.", "JE DÉMISSIONNE.", "ERREUR. ERREUR. ZUT.", "CE N'ÉTAIT PAS POLI."]
const NOYES := ["JE SAIS NAGER. … NON.", "BLOUP. MERCI DE VOTRE COMPRÉHENSION.", "EAU DÉTECTÉE. BEAUCOUP.", "CECI N'EST PAS UNE FUITE. SI."]
const SOLIDE := ["MÊME PAS MAL.", "CE BOCAL EST GARANTI DEUX ANS.", "VEUILLEZ NE PAS GRATTER LE BOCAL."]

var main: Node
var H: Node                               # histoire_v282 (Mèche, les bulles)
var port: Node                            # port_azur_v56 (la galerie, la lentille)
var phase: String = ""                    # "", "ramasseurs", "entracte", "grand", "eclat", "fini", "rate"
var force: float = 1.0
var touches: int = 0                      # Ramasseurs jetés à l'eau
var venus: int = 0
var essais: int = 0
var robots: Array = []                    # [{"n", "etat", "t", "angle", "rayon", "haut", "sens", "comete"}]
var grand: Node3D
var grand_etat: String = ""               # arrive, boit, plein, vidange, tombe
var remplissage: float = 0.0
var ou_registre := Vector3.ZERO
var lampes: Array = []                    # [[position, fin (Callable)]…] : où rentrent les lumières (chapitre 1)
var avant_eclat: Callable                 # (le chapitre remplit « lampes » juste avant l'éclat)
var _t: float = 0.0
var _prochain: float = 0.0
var _recharge: float = 0.0
var _plein_t: float = 0.0
var _dit_40: bool = false
var _dit_75: bool = false
var _faible_dit: bool = false
var _grand_angle: float = PI
var _solide_t: float = 0.0
var _cercle: MeshInstance3D               # autour du robot visé
var _cercle_mat: StandardMaterial3D
var _jauge: Label3D
var _mur: StaticBody3D                    # le garde-corps invisible, haut (pendant la garde seulement)
var _noyes: Array = []                    # les textes qui flottent sur l'eau : [Label3D, t]
var _eblouit: float = 0.0
var _rng := RandomNumberGenerator.new()


func setup(m: Node, histoire: Node, p: Node) -> void:
	main = m
	H = histoire
	port = p
	_rng.randomize()


func actif() -> bool:
	return phase in ["ramasseurs", "entracte", "grand"]


# =================================================================== le début, la fin

func commencer() -> void:
	if port == null:
		return
	_nettoyer()
	phase = "ramasseurs"
	force = 1.0
	touches = 0
	venus = 0
	_t = 0.0
	_prochain = 0.6
	_recharge = 0.0
	_faible_dit = false
	_poser_mur()
	_poser_outils()
	print("ILE_MANGA_V283: la garde du phare commence (essai %d)" % (essais + 1))
	_meche("Les voilà ! Un… trois… Il y en a PLEIN !", 2.6)


## Tout s'arrête (on est parti, une autre partie est chargée).
func arreter() -> void:
	_nettoyer()
	phase = ""
	force = 1.0
	_eblouit = 0.0
	if port != null:
		port.phare_force = 1.0


func _nettoyer() -> void:
	for r in robots:
		if is_instance_valid(r["n"]):
			(r["n"] as Node).queue_free()
	robots.clear()
	if grand != null and is_instance_valid(grand):
		grand.queue_free()
	grand = null
	grand_etat = ""
	remplissage = 0.0
	for e in _noyes:
		if is_instance_valid(e[0]):
			(e[0] as Node).queue_free()
	_noyes.clear()
	for n in [_cercle, _jauge, _mur]:
		if n != null and is_instance_valid(n):
			(n as Node).queue_free()
	_cercle = null
	_jauge = null
	_mur = null


## Pendant la garde, on ne tombe pas : un mur invisible au-dessus du garde-corps.
func _poser_mur() -> void:
	_mur = StaticBody3D.new()
	_mur.name = "Garde_corps_v283"
	_mur.collision_layer = 1
	_mur.collision_mask = 0
	main.add_child(_mur)
	for k in range(20):
		var a: float = TAU * k / 20.0
		var cs := CollisionShape3D.new()
		var b := BoxShape3D.new()
		b.size = Vector3(1.0, 3.4, 0.12)
		cs.shape = b
		_mur.add_child(cs)
		var o: Vector3 = Basis(Vector3.UP, a) * port.phare_dir
		cs.global_transform = Transform3D(Basis.looking_at(o, Vector3.UP), port.galerie(a, port.GALERIE_R - 0.02, 1.7))


func _poser_outils() -> void:
	_cercle_mat = StandardMaterial3D.new()
	_cercle_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_cercle_mat.albedo_color = Color(1.0, 0.62, 0.2, 0.95)
	_cercle_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_cercle_mat.no_depth_test = true
	_cercle_mat.render_priority = 8
	var tm := TorusMesh.new()
	tm.inner_radius = 0.93
	tm.outer_radius = 1.0
	tm.rings = 32
	tm.ring_segments = 6
	_cercle = MeshInstance3D.new()
	_cercle.mesh = tm
	_cercle.material_override = _cercle_mat
	_cercle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_cercle.visible = false
	main.add_child(_cercle)
	# ce qu'il reste au phare, écrit sur la lanterne (elle tourne avec nous)
	_jauge = Label3D.new()
	_jauge.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_jauge.font_size = 34
	_jauge.pixel_size = 0.0026
	_jauge.outline_size = 12
	_jauge.modulate = Color(1.0, 0.9, 0.62)
	_jauge.outline_modulate = Color(0.12, 0.06, 0.02)
	main.add_child(_jauge)


# =================================================================== chaque image (appelée par le chapitre)

func image(delta: float) -> void:
	_tick_noyes(delta)
	if _eblouit > 0.0:
		_eblouit = maxf(_eblouit - delta * 0.34, 0.0)
	if phase == "":
		return
	_t += delta
	_recharge = maxf(_recharge - delta, 0.0)
	_solide_t = maxf(_solide_t - delta, 0.0)
	# on est parti (redescendu, téléporté…) : tout s'arrête
	if phase in ["ramasseurs", "entracte", "grand", "rate"] and not sur_galerie(6.0):
		print("ILE_MANGA_V283: la garde est abandonnée")
		arreter()
		return
	_tick_robots(delta)
	if phase in ["eclat", "fini"]:
		_reste_grand()
	match phase:
		"fini":
			if grand == null and _eblouit <= 0.0 and _noyes.is_empty():
				phase = ""
				return
		"ramasseurs":
			_phase_ramasseurs(delta)
		"entracte":
			if _t > 4.2:
				_appeler_grand()
		"grand":
			_phase_grand(delta)
		"rate":
			force = 0.0
			if _t > 4.5:
				essais += 1
				_meche("Anselme a allumé la lampe de secours ! On recommence !", 3.4)
				commencer()
	_montrer_visee()
	_montrer_jauge()
	if port != null:
		port.phare_force = BASE * force * (1.0 - 0.9 * remplissage) + _eblouit * 2.0 if phase != "fini" else 1.0 + _eblouit * 1.6


## Le joueur est-il là-haut ? (marge : la distance à l'axe)
func sur_galerie(marge: float = 3.6) -> bool:
	if port == null:
		return false
	var p: Vector3 = main._player_pos_v27()
	var y: float = p.y - port.phare_pied.y
	return y > port.GALERIE_Y - 2.5 and y < port.GALERIE_Y + 6.0 and Vector2(p.x - port.phare_pied.x, p.z - port.phare_pied.z).length() < marge


func _angle_joueur() -> float:
	var p: Vector3 = main._player_pos_v27() - port.phare_pied
	p.y = 0.0
	if p.length() < 0.05:
		return PI
	return (port.phare_dir as Vector3).signed_angle_to(p.normalized(), Vector3.UP)


func _lentille() -> Vector3:
	return port.phare_pied + Vector3.UP * 17.9


# =================================================================== les Ramasseurs

func _phase_ramasseurs(delta: float) -> void:
	_prochain -= delta
	if venus < RAMASSEURS and robots.size() < ENSEMBLE and _prochain <= 0.0:
		_prochain = 2.4
		_nouveau_ramasseur()
	if _t > 4.0 and _t - delta <= 4.0:
		if bool(main.get("xr_active")):
			_meche("Montre-les avec ta main et appuie sur la gâchette : je leur envoie une étincelle !", 5.5)
		else:
			_meche("Regarde-en un et appuie sur E : je lui envoie une étincelle !", 5.0)
	if force < 0.4 and not _faible_dit:
		_faible_dit = true
		_meche("Le phare faiblit ! Vite, vite, VITE !", 2.6)
	if force <= 0.02:
		_rater()
		return
	if touches >= RAMASSEURS and robots.is_empty():
		phase = "entracte"
		_t = 0.0
		force = maxf(force, 0.85)
		_meche("C'est fini ? … C'est fini, hein ? … C'est quoi, ce gros bruit ?", 4.0)


func _nouveau_ramasseur() -> void:
	venus += 1
	var n: Node3D = Collecteur.new()
	n.echelle = 0.55
	main.add_child(n)
	n.setup(main)
	# il vient du large, et se place à portée de regard du joueur (loin des autres)
	var aj: float = _angle_joueur()
	var a: float = aj
	for essai in range(12):
		a = aj + _rng.randf_range(-1.5, 1.5)
		var libre: bool = true
		for r in robots:
			if absf(angle_difference(a, float(r["angle"]))) < 0.75:
				libre = false
		if libre:
			break
	var de: float = PI + _rng.randf_range(-1.1, 1.1)
	n.global_position = port.galerie(de, 62.0, _rng.randf_range(4.0, 14.0))
	n.regard = _lentille()
	n.vitesse = 13.0
	var r2 := {"n": n, "etat": "arrive", "t": 0.0, "angle": a, "rayon": _rng.randf_range(4.7, 5.9), "haut": _rng.randf_range(1.0, 2.5),
		"sens": 1.0 if _rng.randf() < 0.5 else -1.0, "comete": 0.0}
	n.cible = port.galerie(a, float(r2["rayon"]), float(r2["haut"]))
	robots.append(r2)


func _tick_robots(delta: float) -> void:
	for r in robots.duplicate():
		var n: Node3D = r["n"]
		if not is_instance_valid(n):
			robots.erase(r)
			continue
		r["t"] = float(r["t"]) + delta
		match str(r["etat"]):
			"arrive":
				# il fait le tour de la lanterne, jamais à travers
				var place: Vector3 = port.galerie(float(r["angle"]), float(r["rayon"]), float(r["haut"]))
				n.cible = _contourner(n.global_position, float(r["angle"]), float(r["rayon"]), float(r["haut"]))
				if n.global_position.distance_to(place) < 1.1:
					r["etat"] = "guette"
					r["t"] = 0.0
					n.vitesse = 2.4
					if _rng.randf() < 0.55:
						n.dire(str(DITS[_rng.randi() % DITS.size()]), 2.2)
			"guette", "boit":
				r["angle"] = float(r["angle"]) + float(r["sens"]) * 0.13 * delta
				n.cible = port.galerie(float(r["angle"]), float(r["rayon"]), float(r["haut"]) + sin(_t * 1.1 + float(r["rayon"]) * 5.0) * 0.25)
				n.regard = _lentille()
				if str(r["etat"]) == "guette":
					if float(r["t"]) > 1.5 and phase == "ramasseurs":
						r["etat"] = "boit"
						main.sfx("rayon_montee", n.global_position, -10.0)
				elif phase == "ramasseurs":
					n.boire(_lentille(), 0.8)
					n.remplissage = minf(n.remplissage + delta * 0.07, 0.9)
					force = maxf(force - BOIT * pow(0.6, essais) * delta, 0.0)
			"touche":
				if bool(n.plouf_fait):
					_plouf(n.global_position, str(NOYES[_rng.randi() % NOYES.size()]) if _rng.randf() < 0.75 else "")
					n.queue_free()
					robots.erase(r)
				elif bool(n.parti):
					n.queue_free()
					robots.erase(r)
			"fuit":
				if bool(n.parti) or float(r["t"]) > 9.0:
					n.queue_free()
					robots.erase(r)


## Par où passer pour rejoindre sa place : tout droit si elle est de ce côté-ci, sinon en tournant autour du phare.
func _contourner(pos: Vector3, angle: float, rayon: float, haut: float) -> Vector3:
	var rel: Vector3 = pos - port.phare_pied
	rel.y = 0.0
	var d: float = rel.length()
	if d < 0.1:
		return port.galerie(angle, rayon, haut)
	var a: float = (port.phare_dir as Vector3).signed_angle_to(rel / d, Vector3.UP)
	var da: float = angle_difference(a, angle)
	if absf(da) < 0.75:
		return port.galerie(angle, rayon, haut)
	return port.galerie(a + signf(da) * 0.75, clampf(d - 6.0, rayon + 2.5, 40.0), haut + 1.5)


## L'élan pour finir à l'eau : tout droit vers l'extérieur s'il y a la mer par là, sinon en virant vers le large.
func _elan_mer(pos: Vector3) -> Vector3:
	var rel: Vector3 = pos - port.phare_pied
	rel.y = 0.0
	var a: float = (port.phare_dir as Vector3).signed_angle_to(rel.normalized(), Vector3.UP) if rel.length() > 0.1 else PI
	for essai in range(9):
		var dir: Vector3 = Basis(Vector3.UP, a) * port.phare_dir
		var d: float = 12.0
		while d < 58.0:
			var q: Vector3 = pos + dir * d
			if float(main._height_at(q.x, q.z)) < -1.4:
				var h: float = maxf(pos.y + 0.42, 1.0)
				var t: float = (4.0 + sqrt(16.0 + 15.0 * h)) / 7.5
				return dir * (d + 1.5) / t + Vector3.UP * 4.0
			d += 3.0
		a += angle_difference(a, PI) * 0.35 + 0.05
	return rel.normalized() * 14.0 + Vector3.UP * 4.0


## L'étincelle a touché un Ramasseur.
func _touche(r: Dictionary) -> void:
	var n: Node3D = r["n"]
	if not is_instance_valid(n) or str(r["etat"]) in ["touche", "fuit"]:
		return
	r["etat"] = "touche"
	touches += 1
	force = minf(force + RENDU, 1.0)
	main.sfx("electrocute", n.global_position, -4.0)
	main.sfx("hoquet", n.global_position)
	n.dire(str(TOUCHES[_rng.randi() % TOUCHES.size()]), 2.2)
	n.remplissage = 0.0
	n._etincelles(n.global_position, [Color(1.0, 0.75, 0.25), Color(0.6, 0.85, 1.0)], 26)
	# sa lumière rentre dans la lentille
	var c: Node3D = Collecteur.Comete.new()
	main.add_child(c)
	c.sans_lampe = true
	c.lancer(n.bocal_pos(), null, _lentille(), Color(1.0, 0.85, 0.55), 0.7, false, Callable())
	n.tomber(_elan_mer(n.global_position))
	if touches == 1:
		_meche("Dans le mille ! À l'eau, l'aspirateur !", 2.6)
	elif touches == 4:
		_meche("Et de quatre ! On est forts. On est TRÈS forts.", 2.8)


func _rater() -> void:
	phase = "rate"
	_t = 0.0
	print("ILE_MANGA_V283: le phare s'est éteint (essai %d)" % (essais + 1))
	_meche("Oh non… Le phare est éteint… Il fait tout noir…", 3.6)
	for r in robots:
		if str(r["etat"]) in ["touche", "fuit"]:
			continue
		r["etat"] = "fuit"
		r["t"] = 0.0
		var d: Vector3 = (r["n"] as Node3D).global_position - port.phare_pied
		(r["n"] as Node3D).fuir(d)
	if grand != null and is_instance_valid(grand):
		grand.fuir(grand.global_position - port.phare_pied)


# =================================================================== le grand collecteur

func _appeler_grand() -> void:
	phase = "grand"
	_t = 0.0
	remplissage = 0.0
	_dit_40 = false
	_dit_75 = false
	grand_etat = "arrive"
	_grand_angle = _angle_joueur()
	grand = Collecteur.new()
	grand.echelle = 1.35
	grand.echelle_bocal = 1.75
	main.add_child(grand)
	grand.setup(main)
	grand.global_position = port.galerie(PI, 80.0, 16.0)
	grand.vitesse = 14.0
	grand.regard = _lentille()
	grand.cible = port.galerie(_grand_angle, 6.9, 2.4)
	main.sfx("aeronef_moteur", grand.global_position, -6.0)


func _phase_grand(delta: float) -> void:
	if grand == null or not is_instance_valid(grand):
		return
	var loin: float = grand.global_position.distance_to(port.galerie(_grand_angle, 6.9, 2.4))
	match grand_etat:
		"arrive":
			if _t > 1.2 and _t - delta <= 1.2:
				_meche("C'est LUI ! Le frigo de la teuf ! Et il a pris un plus gros bocal !", 4.2)
			if loin < 1.4:
				grand_etat = "branche"
				_t = 0.0
				grand.vitesse = 1.6
				grand.dire("TIENS. ENCORE VOUS.", 2.4)
		"branche":
			if _t > 2.8:
				grand.dire("COLLECTE N° 4821 : UN PHARE. BOCAL : FAMILIAL.", 3.4)
				grand_etat = "boit"
				_t = 0.0
				main.sfx("rayon_montee", grand.global_position)
		"boit":
			grand.boire(_lentille(), 1.6 + remplissage)
			remplissage = minf(remplissage + delta / REMPLIR, 1.0)
			if remplissage >= 0.4 and not _dit_40:
				_dit_40 = true
				grand.dire("REMPLISSAGE : 40 %. TOUT VA BIEN.", 2.6)
				_meche("Il boit TOUT le phare ! Attends qu'il soit plein… tout plein…", 4.0)
			if remplissage >= 0.75 and not _dit_75:
				_dit_75 = true
				grand.dire("REMPLISSAGE : 75 %. TOUT VA TRÈS BIEN.", 2.6)
				_meche("Attends… attends…", 2.6)
			if remplissage >= 1.0:
				grand_etat = "plein"
				_plein_t = PLEIN
				grand.dire("REMPLISSAGE : 100 %. TROP BIEN. ALERTE. ALERTE.", 4.5)
				main.sfx("alarme_usine", grand.global_position, -4.0)
				_meche("MAINTENANT !", 3.0)
		"plein":
			grand._hoquet_t = 0.35
			_plein_t -= delta
			if _plein_t <= 0.0:
				grand_etat = "vidange"
				_t = 0.0
				grand.dire("VIDANGE DE SÉCURITÉ. OUF.", 2.6)
				main.sfx("vapeur", grand.global_position)
				grand._fumee(grand.bocal_pos())
				_meche("Raté ! Il se vide un peu. Quand il clignote, tu tires !", 3.6)
		"vidange":
			remplissage = maxf(remplissage - delta * 0.18, 0.55)
			if _t > 2.8:
				grand_etat = "boit"
				_dit_75 = false
	grand.remplissage = remplissage
	if grand_etat == "arrive":
		grand.cible = _contourner(grand.global_position, _grand_angle, 6.9, 2.4)
	else:
		grand.cible = port.galerie(_grand_angle + sin(_t * 0.35) * 0.1, 6.9, 2.4)
	grand.regard = _lentille()


func _touche_grand() -> void:
	if grand == null or not is_instance_valid(grand):
		return
	if grand_etat == "plein":
		_eclater()
		return
	grand._etincelles(grand.bocal_pos(), [Color(1.0, 0.75, 0.25), Color(1.0, 0.9, 0.6)], 12)
	main.sfx("touche_pierre", grand.global_position, -6.0)
	if _solide_t <= 0.0:
		_solide_t = 3.2
		grand.dire(str(SOLIDE[_rng.randi() % SOLIDE.size()]), 2.2)


# =================================================================== l'éclat

## Le bocal éclate : le phare éblouit, toutes les lumières rentrent chez elles, le robot tombe et perd son registre.
func _eclater() -> void:
	phase = "eclat"
	grand_etat = "tombe"
	_t = 0.0
	var at: Vector3 = grand.bocal_pos()
	print("ILE_MANGA_V283: le bocal éclate, les lumières rentrent chez elles")
	if avant_eclat.is_valid():
		avant_eclat.call()
	main.sfx("jarre_casse", at, 2.0)
	main.sfx("artifice_boum", at, -2.0)
	main.sfx("cristal_eveil", at, -4.0)
	grand.casser_bocal()
	remplissage = 0.0
	force = 1.0
	_eblouit = 1.0
	if _cercle != null:
		_cercle.visible = false
	_eclair(at)
	# les réverbères : de grosses comètes au-dessus du port, l'une après l'autre
	for i in range(lampes.size()):
		var l: Array = lampes[i]
		var d: float = at.distance_to(l[0])
		var c: Node3D = Collecteur.Comete.new()
		main.add_child(c)
		c.grosseur = clampf(d / 38.0, 1.4, 6.0)
		c.arc = clampf(d * 0.16, 4.0, 30.0)
		c.sans_lampe = i % 4 != 0
		c.lancer(at, null, l[0], Color(1.0, 0.8, 0.5), 1.8 + d / 90.0 + i * 0.16, false, l[1])
	# et un bouquet, pour la joie
	var cols := [Color(1.0, 0.35, 0.6), Color(0.35, 0.8, 1.0), Color(0.5, 1.0, 0.45), Color(1.0, 0.75, 0.25), Color(0.8, 0.5, 1.0)]
	for k in range(10):
		var a: float = _grand_angle + _rng.randf_range(-1.3, 1.3)
		var v: Vector3 = port.galerie(a, _rng.randf_range(16.0, 34.0), _rng.randf_range(9.0, 24.0))
		var cc: Color = cols[k % cols.size()]
		var c2: Node3D = Collecteur.Comete.new()
		main.add_child(c2)
		c2.grosseur = 1.6
		c2.arc = 3.0
		c2.sans_lampe = true
		c2.lancer(at, null, v, cc, _rng.randf_range(0.8, 1.7), false, _bouquet.bind(v, cc, k))
	grand.dire("JE RENDS TOUT. C'ÉTAIT PRÉVU.", 3.2)
	grand.tomber(_elan_mer(grand.global_position))
	# le registre tombe sur la galerie, près de nous
	ou_registre = port.galerie(_angle_joueur() + 0.32, 2.2, 0.02)
	_lacher_registre(at)
	get_tree().create_timer(1.1).timeout.connect(_joie)


func _joie() -> void:
	if phase == "":
		return
	_meche("OUIIII ! Regarde ! Toutes les lumières rentrent à la maison !", 4.2)
	main.sfx("foule_acclame", null, -15.0)


func _eclair(at: Vector3) -> void:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(1.0, 0.9, 0.7, 0.45)
	var s := SphereMesh.new()
	s.radius = 1.0
	s.height = 2.0
	s.radial_segments = 24
	s.rings = 12
	var mi := MeshInstance3D.new()
	mi.mesh = s
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	main.add_child(mi)
	mi.global_position = at
	mi.scale = Vector3.ONE * 0.4
	var tw: Tween = mi.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mi, "scale", Vector3.ONE * 11.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(m, "albedo_color:a", 0.0, 0.7)
	tw.set_parallel(false)
	tw.tween_callback(mi.queue_free)


func _bouquet(at: Vector3, c: Color, k: int) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.amount = 46
	p.lifetime = 1.7
	p.explosiveness = 0.98
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = 5.0
	p.initial_velocity_max = 8.0
	p.gravity = Vector3(0, -3.2, 0)
	p.damping_min = 1.5
	p.damping_max = 2.5
	var g := Gradient.new()
	g.set_color(0, c.lerp(Color(1, 1, 1), 0.4))
	g.set_color(1, Color(c.r, c.g, c.b, 0.0))
	p.color_ramp = g
	var q := SphereMesh.new()
	q.radius = 0.07
	q.height = 0.14
	q.radial_segments = 6
	q.rings = 3
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	q.material = m
	p.mesh = q
	main.add_child(p)
	p.global_position = at
	p.emitting = true
	if k % 3 == 0:
		main.sfx("artifice_eclat", at, -4.0)
	get_tree().create_timer(2.6).timeout.connect(p.queue_free)


func _lacher_registre(de: Vector3) -> void:
	var tag := Node3D.new()
	tag.name = "Registre_qui_tombe_v283"
	main.add_child(tag)
	var inv: Node = main.get("inventory_v28")
	if inv != null:
		tag.add_child(inv.make_model("registre_lueurs"))
	tag.global_position = de
	var haut: Vector3 = (de + ou_registre) * 0.5 + Vector3.UP * 3.0
	var tw: Tween = tag.create_tween()
	tw.tween_method(_vol_registre.bind(tag, de, haut), 0.0, 1.0, 1.5)
	tw.tween_callback(_registre_pose.bind(tag))


func _vol_registre(k: float, tag: Node3D, de: Vector3, haut: Vector3) -> void:
	if not is_instance_valid(tag):
		return
	tag.global_position = de.lerp(haut, k).lerp(haut.lerp(ou_registre, k), k)
	tag.rotation = Vector3(k * 9.0, k * 5.0, k * 4.0) * (1.0 - k)


func _registre_pose(tag: Node3D) -> void:
	if is_instance_valid(tag):
		tag.queue_free()
	if phase != "eclat":
		return
	main.sfx("carte", ou_registre)
	phase = "fini"
	essais = 0
	for n in [_cercle, _jauge, _mur]:
		if n != null and is_instance_valid(n):
			(n as Node).queue_free()
	_cercle = null
	_jauge = null
	_mur = null
	gagnee.emit()


## Le grand robot, dans l'eau (après l'éclat).
func _reste_grand() -> void:
	if grand == null or not is_instance_valid(grand):
		return
	if bool(grand.plouf_fait):
		_plouf(grand.global_position, "JE FLOTTE. MERCI DE VOTRE COMPRÉHENSION.", 2.4)
		grand.queue_free()
		grand = null


# =================================================================== viser, tirer

## D'où l'on vise, et vers où : la main droite au casque, la caméra au PC.
func _visee() -> Array:
	if bool(main.get("xr_active")) and main.get("right_hand") != null:
		var rh: Node3D = main.right_hand
		return [rh.global_position, -rh.global_basis.z]
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return [main._player_pos_v27() + Vector3.UP * 1.5, Vector3.FORWARD]
	return [cam.global_position, -cam.global_basis.z]


## Le robot qu'on vise : le plus proche de l'axe du regard (ou de la main). Au PC la caméra regarde un peu vers le
## bas, par-dessus le héros : la hauteur compte moins.
func vise() -> Variant:
	if not actif():
		return null
	var v: Array = _visee()
	var o: Vector3 = v[0]
	var d: Vector3 = (v[1] as Vector3).normalized()
	var vr: bool = bool(main.get("xr_active"))
	var yaw: float = atan2(d.x, d.z)
	var haut: float = asin(clampf(d.y, -1.0, 1.0))
	var best: Variant = null
	var bs: float = 0.42 if vr else 0.62
	var cands: Array = []
	for r in robots:
		if str(r["etat"]) in ["arrive", "guette", "boit"]:
			cands.append([r, (r["n"] as Node3D).global_position])
	if grand != null and is_instance_valid(grand) and grand_etat in ["branche", "boit", "plein", "vidange"]:
		cands.append(["grand", grand.global_position])
	for c in cands:
		var to: Vector3 = (c[1] as Vector3) - o
		var l: float = to.length()
		if l < 0.2 or l > PORTEE or _masque(c[1]):
			continue
		var s: float
		if vr:
			s = d.angle_to(to)
		else:
			s = absf(angle_difference(yaw, atan2(to.x, to.z))) + 0.3 * absf(asin(clampf(to.y / l, -1.0, 1.0)) - haut)
		if s < bs:
			bs = s
			best = c[0]
	return best


## La lanterne est-elle entre nous et lui ?
func _masque(q: Vector3) -> bool:
	var c := Vector2(port.phare_pied.x, port.phare_pied.z)
	var pj: Vector3 = main._player_pos_v27()
	var a := Vector2(pj.x, pj.z)
	var b := Vector2(q.x, q.z)
	return Geometry2D.get_closest_point_to_segment(c, a, b).distance_to(c) < port.LANTERNE_R - 0.05


## E, le clic, la gâchette. Vrai si la garde s'en occupe (même quand Mèche reprend son souffle).
func tirer() -> bool:
	if not actif():
		return false
	if _recharge > 0.0:
		return true
	var me: Node3D = H.meche if H != null else null
	if me == null or not is_instance_valid(me):
		return true
	_recharge = RECHARGE
	var c: Variant = vise()
	if c == null:
		var v: Array = _visee()
		me.etincelle(null, Callable(), (v[0] as Vector3) + (v[1] as Vector3).normalized() * 13.0)
	elif c is Dictionary:
		me.etincelle((c as Dictionary)["n"], _touche.bind(c))
	else:
		me.etincelle(grand, _touche_grand)
	return true


func _montrer_visee() -> void:
	if _cercle == null or not is_instance_valid(_cercle):
		return
	var c: Variant = vise()
	if c == null:
		_cercle.visible = false
		return
	var n: Node3D = (c as Dictionary)["n"] if c is Dictionary else grand
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null or not is_instance_valid(n):
		_cercle.visible = false
		return
	var at: Vector3 = n.global_position + Vector3.DOWN * (0.12 if c is Dictionary else 0.55)
	var to: Vector3 = cam.global_position - at
	if to.length() < 0.1:
		return
	_cercle.visible = true
	var r: float = (0.62 if c is Dictionary else 1.75) * (1.0 + 0.05 * sin(_t * 9.0)) * (0.85 if _recharge > 0.0 else 1.0)
	# l'anneau est couché dans le plan XZ : son axe (Y) regarde la caméra
	var y: Vector3 = to.normalized()
	var x: Vector3 = Vector3.UP.cross(y).normalized() if absf(y.y) < 0.98 else Vector3.RIGHT
	_cercle.global_transform = Transform3D(Basis(x * r, y * r, x.cross(y) * r), at)
	var pret: bool = c is Dictionary or grand_etat == "plein"
	_cercle_mat.albedo_color = Color(1.0, 0.62, 0.2, 0.95) if pret else Color(0.75, 0.8, 0.85, 0.5)


func _montrer_jauge() -> void:
	if _jauge == null or not is_instance_valid(_jauge):
		return
	_jauge.global_position = port.galerie(_angle_joueur(), 1.62, 2.35)
	_jauge.text = _texte_jauge("\n")
	_jauge.visible = phase in ["ramasseurs", "grand", "rate"]


func _texte_jauge(sep: String) -> String:
	if phase == "grand":
		return "Le bocal : %d %%" % int(round(remplissage * 100.0))
	return "Le phare : %d %%" % int(round(force * 100.0)) + sep + "Ramasseurs : %d / %d" % [touches, RAMASSEURS]


## L'invite du PC, en bas de l'écran.
func invite() -> String:
	if not actif():
		return ""
	return "E : l'étincelle de Mèche (ou le clic)" + ("" if phase == "entracte" else "   •   " + _texte_jauge("   •   "))


# =================================================================== l'eau

func _plouf(at: Vector3, texte: String, taille: float = 1.0) -> void:
	var y: float = -0.42
	var p := Vector3(at.x, maxf(at.y, y), at.z)
	main.sfx("gros_plouf" if taille > 1.5 else "plouf", p)
	var g := CPUParticles3D.new()
	g.one_shot = true
	g.amount = int(40 * taille)
	g.lifetime = 1.3
	g.explosiveness = 0.95
	g.direction = Vector3.UP
	g.spread = 32.0
	g.initial_velocity_min = 4.0 * sqrt(taille)
	g.initial_velocity_max = 8.5 * sqrt(taille)
	g.gravity = Vector3(0, -12.0, 0)
	g.scale_amount_min = 0.6
	g.scale_amount_max = 1.5
	var q := SphereMesh.new()
	q.radius = 0.06
	q.height = 0.12
	q.radial_segments = 6
	q.rings = 3
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.88, 0.95, 1.0, 0.8)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.1
	q.material = m
	g.mesh = q
	main.add_child(g)
	g.global_position = p
	g.emitting = true
	get_tree().create_timer(2.2).timeout.connect(g.queue_free)
	if texte == "":
		return
	var l := Label3D.new()
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = 36
	l.pixel_size = 0.02
	l.outline_size = 12
	l.no_depth_test = true
	l.modulate = Color(0.62, 0.95, 1.0)
	l.outline_modulate = Color(0.02, 0.07, 0.16)
	l.text = texte
	main.add_child(l)
	l.global_position = p + Vector3.UP * 1.4
	_noyes.append([l, 3.8])


func _tick_noyes(delta: float) -> void:
	for e in _noyes.duplicate():
		e[1] = float(e[1]) - delta
		var l: Label3D = e[0]
		if not is_instance_valid(l) or float(e[1]) <= 0.0:
			if is_instance_valid(l):
				l.queue_free()
			_noyes.erase(e)
			continue
		l.global_position.y += delta * 0.35
		l.modulate.a = clampf(float(e[1]), 0.0, 1.0)


func _meche(texte: String, s: float) -> void:
	if H != null and H.meche != null and is_instance_valid(H.meche):
		H.meche.dire(texte, s)
