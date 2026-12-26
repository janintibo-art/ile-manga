extends Node
## V283 : LA GRANDE HISTOIRE, chapitre 1 : « LES PANNES DE PORT-AZUR » (quête histoire_ch1 du carnet ; le fil :
## histoire_v282.gd ; la bible : docs/TRAME_FIL_DES_LUMIERES.md).
## Lyra a envoyé le voyageur à Port-Azur. Depuis neuf nuits, la ville perd ses lumières :
##  0. ANSELME, le gardien du phare, compte les lumières chaque nuit : douze réverbères ont disparu, de la plage
##     jusqu'au bout du quai (ils sont vraiment éteints, le verre vide, un autocollant sur le poteau) ;
##  1. le dernier réverbère éteint : on l'examine (l'autocollant de « Lueurs & Cie ») ;
##  2. à 4. les témoins : le brigadier Lefort, Toni (ses guirlandes), Hortense (vingt-deux heures pile) ;
##  5. LA GARDE DU PHARE (garde_phare_v283.gd) : le soir, on monte à la galerie (trois cent vingt marches : un
##     fondu) ; le ciel s'accélère jusqu'à vingt-deux heures ; les Ramasseurs, le grand collecteur, l'éclat : les
##     lumières rentrent chez elles, réverbère après réverbère ;
##  6. le registre du robot, tombé sur la galerie ; 7. Anselme le lit : les cinq sœurs de Mèche sont « livrées,
##     Entrepôt 9 » ; Lueurs & Cie cherche maintenant les lumières anciennes (les cristaux : le chapitre 2).
##     Il donne à Mèche l'œilleton de son ancienne lentille : un monocle (elle éclaire plus loin).
## Après : la galerie reste ouverte (Anselme le soir, la porte le jour), le phare porte plus loin qu'avant.

const Garde = preload("res://scripts/histoire/garde_phare_v283.gd")
const QID := "histoire_ch1"
const TITRE := "Les pannes de Port-Azur"
## Les réverbères volés, de la plage vers le phare (repère ville : port_azur_v56, _beach et _quay).
const VOLES := [Vector2(-156.0, 23.3), Vector2(-134.0, 23.3), Vector2(-112.0, 23.3), Vector2(-90.0, 23.3), Vector2(-72.0, 8.6),
	Vector2(-56.0, 8.6), Vector2(-40.0, 8.6), Vector2(-24.0, 8.6), Vector2(-8.0, 8.6), Vector2(8.0, 8.6), Vector2(24.0, 8.6), Vector2(40.0, 8.6)]
const FAIBLE: float = 0.55                # le phare pendant les pannes
const FORT: float = 1.2                   # et après la garde : il porte plus loin qu'avant
const VITE: float = 0.3                   # l'attente sur la galerie : une heure de jeu en trois secondes

var main: Node
var H: Node
var port: Node
var garde: Node
var _lampes: Array = []                   # [{"pos", "lumiere", "coque", "auto", "eteinte"}]
var _montee: bool = false                 # Anselme a dit oui : on monte dès que le dialogue se ferme
var _fondu: bool = false
var _gel: bool = false                    # c'est nous qui avons arrêté l'heure
var _attente: float = 0.0                 # depuis quand on est sur la galerie
var _vite: bool = false                   # le ciel s'accélère
var _pile: bool = false                   # vingt-deux heures pile : l'heure reste arrêtée jusqu'aux robots
var _dit: Dictionary = {}                 # répliques de Mèche déjà dites pendant cette partie
var _suite: Array = []                    # répliques à venir : [secondes, texte, durée]
var _pose: bool = false


func setup(m: Node, histoire: Node) -> void:
	main = m
	H = histoire
	garde = Garde.new()
	garde.name = "Garde_du_phare_v283"
	add_child(garde)
	var az: Node = main.get("azur_v56")
	port = az.get("port") if az != null else null
	if port == null:
		return
	garde.setup(main, H, port)
	garde.gagnee.connect(_gagnee)
	garde.avant_eclat = donner_lampes
	_lieux()
	var j: Node = main.get("journal_v56")
	if j != null:
		j.add_service("anselme", Callable(self, "_anselme_sujets"), Callable(self, "_anselme_choix"))
	var dj: Node = main.get("donjon_v35")
	if dj != null:
		_interactions(dj._interactions)


func _lieux() -> void:
	var j: Node = main.get("journal_v56")
	if j != null and port != null:
		j.lieux["registre_lueurs"] = port.galerie(PI * 0.8, 2.2, 0.02)


func _interactions(l: Array) -> void:
	var rv: Vector3 = port.T(VOLES[11].x, VOLES[11].y, 0.9)
	l.append({"id": "ch1_reverbere", "pos": rv, "radius": 2.3, "text": "E : examiner le réverbère éteint", "vr": "Gâchette : examiner le réverbère",
		"call": _examiner, "when": func(): return etape() == 1})
	l.append({"id": "ch1_monter", "pos": port.phare_pied + port.phare_dir * 2.75 + Vector3.UP * 1.5, "radius": 1.75, "text": "E : la porte du phare", "vr": "Gâchette : la porte du phare",
		"call": _porte, "when": func(): return peut_monter() and not _fondu})
	l.append({"id": "ch1_descendre", "pos": port.galerie(0.0, 2.15, 0.2), "radius": 1.0, "text": "E : redescendre du phare", "vr": "Gâchette : redescendre",
		"call": descendre, "when": func(): return garde.phase in ["", "fini"] and not _vite and not _fondu})


# =================================================================== l'état

func etape() -> int:
	var j: Node = main.get("journal_v56")
	return int(j.step_of(QID)) if j != null and j.state(QID) == "en_cours" else -1


func finie() -> bool:
	var j: Node = main.get("journal_v56")
	return j != null and j.state(QID) == "finie"


## Les réverbères volés sont-ils encore dans le noir ? (du début du chapitre jusqu'à l'éclat du bocal)
func en_panne() -> bool:
	return etape() >= 0 and not bool(H.etat["c1_garde"])


func peut_monter() -> bool:
	return finie() or etape() >= 5


func arreter() -> void:
	garde.arreter()
	_montee = false
	_fondu = false
	_vite = false
	_pile = false
	_attente = 0.0
	_dit.clear()
	_suite.clear()
	_degeler()
	for l in _lampes:
		_rallumer(l)


## Une partie chargée (H.etat est déjà lu).
func charger() -> void:
	if port == null:
		return
	_lieux()
	_appliquer()


func trouvailles() -> Dictionary:
	return {"ch1_reverbere": 1 if bool(H.etat.get("c1_reverbere", false)) else 0, "ch1_garde": 1 if bool(H.etat.get("c1_garde", false)) else 0}


func cibles(cle: String) -> Array:
	if port == null:
		return []
	match cle:
		"ch1_reverbere":
			return [port.T(VOLES[11].x, VOLES[11].y)]
		"ch1_garde":
			return [port.phare_pied + port.phare_dir * 3.5]
	return []


func recap(st: String) -> String:
	var parts: Array = ["Port-Azur perd ses lumières. Lyra dit que, du haut du phare, on voit passer tout ce qui vole et tout ce qui navigue : il faut trouver Anselme, son gardien."]
	var e: int = etape() if st == "en_cours" else 99
	if e >= 1:
		parts.append("Chaque nuit, Anselme compte les lumières de la ville. Il en manque : douze réverbères, de la plage jusqu'au bout du quai. « Lueurs & Cie » colle un autocollant sur ce qu'elle vole.")
	if e >= 5:
		parts.append("Hortense est formelle : tout s'éteint à vingt-deux heures pile. Ce n'est pas quelqu'un, c'est une machine. Et ce soir, elle vient pour le phare.")
	if bool(H.etat.get("c1_garde", false)):
		parts.append("Sur la galerie du phare, Mèche a jeté les Ramasseurs à l'eau. Le grand robot a voulu boire le phare tout entier : son bocal a éclaté, et toutes les lumières de Port-Azur sont rentrées chez elles. Mais les sœurs de Mèche n'étaient pas dedans.")
	if st == "finie":
		parts.append("Le registre du robot dit où elles sont : à l'Entrepôt 9. Il dit aussi ce que « Lueurs & Cie » cherche maintenant : les lumières anciennes. Le Grand Cristal d'Atlantide, le Cœur-de-Pierre, la Flèche d'Astralys. Anselme a donné un monocle à Mèche.")
		parts.append("[i]La suite de l'histoire arrive dans une prochaine version.[/i]")
	return "\n\n".join(parts)


# =================================================================== chaque image, deux fois par seconde

func image(delta: float) -> void:
	if port == null:
		return
	# (le menu, le sac ouverts : la garde nous attend)
	if not H._occupe():
		garde.image(delta)
	if not _suite.is_empty():
		_suite[0][0] = float(_suite[0][0]) - delta
		if float(_suite[0][0]) <= 0.0:
			var s: Array = _suite.pop_front()
			_meche(str(s[1]), float(s[2]))
	if _vite and not H._occupe():
		_ciel(delta)
	if _montee and not _dialogue():
		_montee = false
		monter()


func tick(dt: float) -> void:
	if port == null:
		return
	_appliquer()
	if garde.phase == "":
		port.phare_force = FAIBLE if en_panne() else (FORT if bool(H.etat["c1_garde"]) else 1.0)
	if garde.phase != "":
		_pile = false
	elif not _vite and not _pile:
		_degeler()
	var e: int = etape()
	if e < 0:
		_attente = 0.0
		_pile = false
		return
	# sur la galerie, le soir de la garde : le ciel s'accélère jusqu'à vingt-deux heures, puis ils arrivent
	if e == 5 and not bool(H.etat["c1_garde"]) and garde.sur_galerie() and not _fondu:
		_attente += dt
		var h: float = float(main.temps_v56.hour)
		if garde.phase == "" and not _vite and not H._occupe():
			if h >= 17.0 and h < 21.95:
				if _attente > 1.5:
					_dire_une("attente", "Vingt-deux heures, elle a dit, la dame de l'horloge. On attend. … J'ai horreur d'attendre.", 4.6)
				if _attente > 6.0:
					_vite = true
					_geler()
					_dire_une("ciel", "Oh ! Regarde le ciel !", 2.6)
			elif h >= 21.95 or h < 4.5:
				if _attente > 3.0:
					_geler()
					garde.commencer()
			elif _attente > 2.0:
				_dire_une("jour", "C'est la nuit qu'ils viennent. À vingt-deux heures pile. On reviendra ce soir ?", 4.5)
	else:
		_attente = 0.0
		if garde.phase == "" and (_vite or _pile) and not garde.sur_galerie(6.0):
			_vite = false
			_pile = false
			_degeler()
	if H._occupe() or H.meche == null:
		return
	# Mèche, en chemin
	var p: Vector3 = main._player_pos_v27()
	var az: Node = main.get("azur_v56")
	var a_azur: bool = az != null and az.contains(p)
	if e == 0:
		if az != null and az.ferry != null and bool(az.ferry.riding):
			_dire_une("ferry", "Tout ça, c'est de l'EAU ? … Je ferme les yeux. Préviens-moi quand c'est fini.", 4.8)
		elif a_azur and str(az.zone_at(p)) == "azur_ville":
			if bool(main.temps_v56.lamps_on):
				_dire_une("ville", "Il fait drôlement noir, pour une ville. Et le quai ? Il est où, le quai ?", 4.5)
			else:
				_dire_une("ville", "Ça sent le poisson et la glace à la vanille ! … Le phare, c'est la grande chose blanche, là-bas ?", 4.8)
	elif e == 6 and garde.phase in ["", "fini"]:
		_dire_une("registre", "Et mes sœurs ? … Elles n'étaient pas dedans. … Attends ! Il a laissé tomber quelque chose, là !", 5.0)
	elif e == 7 and garde.sur_galerie(6.0):
		_dire_une("lu", "C'est écrit tout petit… « Flammes de bambou : cinq. » C'est ELLES ! Vite, on descend le montrer à Anselme !", 5.2)


## Le ciel s'accélère : du soir à vingt-deux heures en quelques secondes (l'heure du jeu, vraiment).
func _ciel(delta: float) -> void:
	var t: Node = main.temps_v56
	var h: float = float(t.hour)
	if h >= 21.98 or h < 12.0:
		_vite = false
		_pile = true
		t.set_hour(22.0)
		for k in range(3):
			get_tree().create_timer(0.2 + k * 1.3).timeout.connect(_cloche)
		_suite.append([0.6, "Vingt-deux heures. Pile.", 2.2])
		_attente = -0.6
		return
	# il ralentit en arrivant
	t.set_hour(minf(h + delta * VITE * clampf((22.05 - h) * 1.6, 0.18, 1.0), 21.99))


func _cloche() -> void:
	if port != null:
		main.sfx("cloche", null, -13.0)


# =================================================================== les réverbères

func _preparer_lampes() -> void:
	for v in VOLES:
		var pos: Vector3 = port.T(v.x, v.y, 3.5)
		var lum: OmniLight3D = null
		for c in port.get_children():
			if c is OmniLight3D and (c as OmniLight3D).position.distance_to(pos) < 0.3:
				lum = c
				break
		_lampes.append({"pos": pos, "lumiere": lum, "energie": lum.light_energy if lum != null else 0.0, "coque": null, "auto": null, "eteinte": false})


## Les réverbères volés : la lumière coupée, le verre vide (une coque sombre par-dessus : le verre de toute la
## ville est la même matière), l'autocollant sur le poteau.
func _appliquer() -> void:
	if _lampes.is_empty():
		_preparer_lampes()
	var noir: bool = en_panne()
	for l in _lampes:
		if bool(l.get("en_route", false)):
			continue                                     # sa lumière est en vol, elle rentre
		if noir:
			_eteindre(l)
		elif bool(l["eteinte"]):
			_rallumer(l)


func _eteindre(l: Dictionary) -> void:
	l["eteinte"] = true
	if l["lumiere"] != null:
		# (sans énergie non plus : au crépuscule, temps_v56 rallume toutes les lampes d'un coup)
		(l["lumiere"] as OmniLight3D).visible = false
		(l["lumiere"] as OmniLight3D).light_energy = 0.0
	if l["coque"] == null:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.1, 0.11, 0.13)
		m.roughness = 0.2
		m.metallic_specular = 0.7
		var cy := CylinderMesh.new()
		cy.top_radius = 0.212
		cy.bottom_radius = 0.182
		cy.height = 0.385
		cy.radial_segments = 6
		cy.rings = 1
		var mi := MeshInstance3D.new()
		mi.name = "Verre_vide_v283"
		mi.mesh = cy
		mi.material_override = m
		mi.position = (l["pos"] as Vector3) + Vector3.UP * 0.02
		mi.rotation.y = port.ile.TOWN_YAW + PI / 6.0
		mi.visibility_range_end = 160.0
		port.add_child(mi)
		l["coque"] = mi
	if l["auto"] == null:
		l["auto"] = _autocollant((l["pos"] as Vector3) + Vector3.DOWN * 2.0)


func _autocollant(at: Vector3) -> Node3D:
	var n := Node3D.new()
	n.name = "Autocollant_v283"
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.95, 0.94, 0.9)
	m.roughness = 0.5
	var bm := BoxMesh.new()
	bm.size = Vector3(0.17, 0.12, 0.004)
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.material_override = m
	mi.visibility_range_end = 30.0
	n.add_child(mi)
	var mj := StandardMaterial3D.new()
	mj.albedo_color = Color(0.97, 0.75, 0.1)
	mj.roughness = 0.5
	var bj := BoxMesh.new()
	bj.size = Vector3(0.17, 0.022, 0.005)
	var mk := MeshInstance3D.new()
	mk.mesh = bj
	mk.material_override = mj
	mk.position = Vector3(0, -0.049, 0)
	mk.visibility_range_end = 30.0
	n.add_child(mk)
	var lb := Label3D.new()
	lb.text = "LUEURS & CIE\nCOLLECTÉ"
	lb.font_size = 30
	lb.pixel_size = 0.0009
	lb.outline_size = 0
	lb.modulate = Color(0.12, 0.2, 0.45)
	lb.double_sided = false
	lb.position = Vector3(0, 0.012, 0.004)
	lb.visibility_range_end = 12.0
	n.add_child(lb)
	# collé au poteau, tourné vers la mer (là où l'on marche)
	n.transform = Transform3D(Basis(Vector3.UP, port.ile.TOWN_YAW + PI), at + port._town_dir(0.0, -0.068))
	port.add_child(n)
	return n


func _rallumer(l: Dictionary) -> void:
	var avant: bool = bool(l["eteinte"])
	l["eteinte"] = false
	l["en_route"] = false
	for k in ["coque", "auto"]:
		if l[k] != null and is_instance_valid(l[k]):
			(l[k] as Node).queue_free()
		l[k] = null
	if avant and l["lumiere"] != null:
		var t: Node = main.get("temps_v56")
		(l["lumiere"] as OmniLight3D).light_energy = float(l["energie"])
		(l["lumiere"] as OmniLight3D).visible = t != null and bool(t.lamps_on)


## Une lumière est rentrée chez elle.
func _lumiere_rentree(i: int) -> void:
	if i < _lampes.size():
		_rallumer(_lampes[i])
		main.sfx("lanterne_allume", _lampes[i]["pos"], -2.0)


# =================================================================== l'enquête

func _examiner() -> void:
	if etape() != 1:
		return
	H.etat["c1_reverbere"] = true
	main.sfx("ui_quete")
	_meche("Vide. Gobé comme un œuf.", 2.6)
	_suite.clear()
	_suite.append([2.8, "Il y a un autocollant ! « Collecté par Lueurs & Cie. Merci de votre compréhension. Notez-nous ! »", 5.6])
	var h: Node = main.get("hero_v28")
	if h != null and not bool(main.get("xr_active")):
		h.play_action("push", port.T(VOLES[11].x, VOLES[11].y, 1.4))


# =================================================================== monter, redescendre

func _anselme_sujets(npc: Node) -> Array:
	if port == null or not peut_monter() or (npc as Node3D).global_position.distance_to(port.phare_pied) > 9.0:
		return []
	return [{"id": "q56:service:monter_phare", "label": "★ Monter à la galerie du phare"}]


func _anselme_choix(_npc: Node, _id: String) -> Dictionary:
	_montee = true
	if etape() == 5:
		return {"texte": "Montez. Trois cent vingt marches. Ne les comptez pas, ça décourage. … Moi, je reste en bas, avec la lampe de secours. À mon âge, on monte une fois par nuit. Bonne garde.",
			"geste": "salut", "choix": [{"id": "fermer", "label": "(Monter les trois cent vingt marches)"}], "_complet": true}
	return {"texte": "Montez donc. D'en haut, on les voit toutes. Si vous arrivez au bout du compte, dites-moi combien vous en trouvez.",
		"geste": "salut", "choix": [{"id": "fermer", "label": "(Monter les trois cent vingt marches)"}], "_complet": true}


func _porte() -> void:
	var h: float = float(main.temps_v56.hour)
	if etape() == 5 and h >= 4.5 and h < 17.0:
		main._show_message_v28("La porte du phare est fermée à clé. Un mot est punaisé dessus : « J'ouvre à dix-huit heures. Anselme. »")
		H._dire_vr("Fermé. « J'ouvre à dix-huit heures. Anselme. »")
		return
	monter()


func monter() -> void:
	if _fondu or port == null:
		return
	_fondu = true
	_attente = 0.0
	main.sfx("porte_ouvre", port.phare_pied + port.phare_dir * 2.2 + Vector3.UP * 2.0)
	var t: Node = main.temps_v56
	await t._fade_to(1.0, 0.7)
	main.place_player_v35(port.galerie(0.62, 2.15, 0.06), Basis(Vector3.UP, 0.62) * port.phare_dir)
	main._show_message_v28("Trois cent vingt marches plus tard…")
	await get_tree().create_timer(0.7).timeout
	await t._fade_to(0.0, 0.9)
	_fondu = false
	if H.meche != null and is_instance_valid(H.meche):
		_dire_une("marches", "Trois cent vingt. Je les ai comptées. Toi, tu souffles comme un phoque.", 3.6)


func descendre() -> void:
	if _fondu or port == null:
		return
	_fondu = true
	var t: Node = main.temps_v56
	await t._fade_to(1.0, 0.6)
	var bas: Vector3 = port.phare_pied + port.phare_dir * 5.4
	bas.y = maxf(float(main._height_at(bas.x, bas.z)), 0.0) + 0.08
	main.place_player_v35(bas, port.phare_dir)
	main.sfx("porte_ferme", bas + Vector3.UP * 1.5)
	await get_tree().create_timer(0.4).timeout
	await t._fade_to(0.0, 0.7)
	_fondu = false


# =================================================================== la garde

## Le mode testeur : tout de suite sur la galerie, un peu avant l'heure des robots.
func testeur_garde() -> void:
	main.temps_v56.set_hour(20.5)
	monter()


## Le mode testeur : au pied du phare, devant Anselme.
func testeur_pied() -> void:
	if port == null:
		return
	var bas: Vector3 = port.phare_pied + port.phare_dir * 8.0
	bas.y = maxf(float(main._height_at(bas.x, bas.z)), 0.0) + 0.1
	main.place_player_v35(bas, -port.phare_dir)


## Juste avant l'éclat : où rentrent les lumières (garde_phare_v283.lampes).
func donner_lampes() -> void:
	garde.lampes.clear()
	for i in range(_lampes.size()):
		_lampes[i]["en_route"] = true
		garde.lampes.append([_lampes[i]["pos"], _lumiere_rentree.bind(i)])


func _gagnee() -> void:
	H.etat["c1_garde"] = true
	var j: Node = main.get("journal_v56")
	if j != null:
		j.lieux["registre_lueurs"] = garde.ou_registre
	_degeler()
	# au cas où une lumière se serait perdue en route
	get_tree().create_timer(9.0).timeout.connect(_tout_rallumer)
	print("ILE_MANGA_V283: la garde est gagnée, le registre est sur la galerie")


func _tout_rallumer() -> void:
	if en_panne():
		return
	for l in _lampes:
		if bool(l["eteinte"]):
			_rallumer(l)


func _geler() -> void:
	if main.temps_v56 != null and not bool(main.temps_v56.frozen):
		main.temps_v56.frozen = true
		_gel = true


func _degeler() -> void:
	if _gel:
		_gel = false
		main.temps_v56.frozen = false


# =================================================================== petits outils

func _dialogue() -> bool:
	var dl: Node = main.get("dialogue_v31")
	return dl != null and bool(dl.opened)


func _meche(texte: String, s: float) -> void:
	if H.meche != null and is_instance_valid(H.meche):
		H.meche.dire(texte, s)


## Une réplique de Mèche, une seule fois par partie chargée (elle attend qu'elle ait fini l'autre).
func _dire_une(cle: String, texte: String, s: float) -> void:
	if _dit.has(cle) or H.meche == null or not is_instance_valid(H.meche) or float(H.meche.parle_t) > 0.0:
		return
	_dit[cle] = true
	_meche(texte, s)
