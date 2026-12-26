extends Node
## V282 : LA GRANDE HISTOIRE, « Le Fil des Lumières » (la bible : docs/TRAME_FIL_DES_LUMIERES.md).
## Quelqu'un vole la lumière des mondes, et c'est elle, le fil qui les relie : sans elle, ils se dénouent et
## dérivent de travers. Un chapitre par version ; chaque chapitre est une quête du carnet de la sorte
## « Grande histoire » (journal_v56.gd), épinglée en tête des quêtes en cours.
## Ce fichier tient le fil : l'état de l'histoire (sauvé avec la partie, clé « histoire »), le démarrage, les
## scènes, Mèche (histoire/meche_v282.gd), le robot collecteur (histoire/collecteur_v282.gd), et ce que le
## carnet (le résumé) et la carte (où aller) en montrent.
##
## LE PROLOGUE, « La nuit où la teuf s'est éteinte » (quête histoire_prologue) :
##  1. la quête arrive dès le début d'une partie (et dans une partie déjà commencée) : ce soir, teuf ;
##  2. à la nuit tombée, près de la piste : le robot arrive de la mer et aspire les lumières une à une (les
##     projecteurs, la lumière de la piste, les guirlandes, les flambeaux) ; la musique ralentit et meurt ; la
##     flamme du dernier flambeau lui échappe et tombe dans le sable devant nous : Mèche ;
##  3. le robot file le long de la plage, vers le ponton de L'Hirondelle ; il attend qu'on le suive (il
##     accélère si on le serre de près) ; au bout, Mèche lui lance une étincelle : il hoquette, les lumières de
##     la sono s'échappent du bocal et rentrent chez elles, une étiquette tombe dans le sable, et le robot
##     s'enfuit au sud-est avec les flammes des flambeaux (ils restent éteints jusqu'à la fin de l'histoire) ;
##  4. l'étiquette (« LUEURS & CIE — Service des Lueurs. Livraison : Entrepôt 9. ») : la montrer à Lyra.
## LE CHAPITRE 1, « Les pannes de Port-Azur » (V283, quête histoire_ch1) : histoire/chapitre1_v283.gd, et la garde
## du phare (histoire/garde_phare_v283.gd). Il commence tout seul quand le prologue est fini.
## Rien ne prend la caméra (la VR) : tout se passe dans le monde, en bulles, en lumières et en sons.
## Les séries de tests coupent le démarrage tout seul (demarrage_auto, tests/series/_commun.gd).

const Meche = preload("res://scripts/histoire/meche_v282.gd")
const Collecteur = preload("res://scripts/histoire/collecteur_v282.gd")
const Chapitre1 = preload("res://scripts/histoire/chapitre1_v283.gd")
const QID := "histoire_prologue"
const TITRE := "La nuit où la teuf s'est éteinte"
const PISTE := Vector2(2.0, 51.5)
const RAYON_TEUF: float = 28.0
## La route du robot, de la piste de danse au ponton de L'Hirondelle, le long de la plage :
## (x, hauteur au-dessus du sable, z). Il attend à chaque point qu'on soit à moins de SUIVI m.
const ROUTE := [Vector3(2.0, 9.0, 53.0), Vector3(14.0, 6.0, 57.0), Vector3(25.0, 6.0, 52.0), Vector3(35.0, 6.0, 45.0),
	Vector3(44.0, 5.5, 38.0), Vector3(47.5, 3.0, 34.5)]
const SUIVI: float = 13.0
const ETINCELLE: float = 8.5                    # au bout de la route, Mèche tire à cette distance
const ETIQUETTE := Vector2(47.5, 34.5)          # où tombe l'étiquette (le sable, au pied du ponton)
const ARRIVEE := Vector3(30.0, 18.0, 118.0)     # d'où vient le robot (le large, au sud)
const FUITE := Vector3(1.0, 0.0, 0.75)          # par où il s'en va (le sud-est)
const FLAMMES := Color(1.0, 0.55, 0.15)
const GUIRLANDES := Color(1.0, 0.72, 0.4)

var main: Node
var etat: Dictionary = {}
var demarrage_auto: bool = true
var meche: Node3D
var robot: Node3D
var ch1: Node                                  # V283 : le chapitre 1
var phase: String = ""                         # "", "scene", "poursuite", "etincelle", "fuite"
var scenes_jouees: int = 0                     # (pour les tests)
var _t: float = 0.0
var _evts: Array = []                          # la scène en cours : [[instant, Callable]], dans l'ordre
var _clock: float = 0.0
var _session: float = 0.0
var _route_i: int = 0
var _attente: float = 0.0
var _vite_dit: bool = false
var _loin_t: float = 20.0
var _annonce_t: float = -1.0
var _lyra_dit: bool = false
var _etiquette_dit: bool = false
# ce que l'histoire fait à la teuf (teuf_v57.gd l'applique à chaque image)
var _eteints: int = 0
var _piste_off: bool = false
var _ampoules_off: bool = false
var _clignote: float = 0.0
var _flammes_off: Dictionary = {}              # n° de flambeau -> true
var _flammes_toutes: bool = false              # toutes éteintes (la poursuite reprise au chargement)
var _silence: bool = false
var _stupeur: bool = false
var _ralenti: Array = []                       # [t0, t1, de, a]
var _pitch: float = 1.0
var _teuf_touchee: bool = false
var _flambeaux: Array = []                     # [[position, [MeshInstance3D…]]…] (du plus loin au plus près du joueur)
var _rng := RandomNumberGenerator.new()


func setup(m: Node) -> void:
	main = m
	_rng.randomize()
	etat = _neuf()
	_lieu_etiquette()
	ch1 = Chapitre1.new()
	ch1.name = "Chapitre1_v283"
	add_child(ch1)
	ch1.setup(main, self)


func _neuf() -> Dictionary:
	return {"panne": false, "etincelle": false, "meche": false, "flambeaux": false, "dit_lyra": false, "dit_fin": false,
		"c1_reverbere": false, "c1_garde": false, "dit_c1": false}


## L'endroit où tombe l'étiquette : le carnet y pose l'objet à ramasser (journal_v56 « lieux »).
func _lieu_etiquette() -> void:
	var j: Node = main.get("journal_v56") if main != null else null
	if j != null:
		j.lieux["etiquette_lueurs"] = Vector3(ETIQUETTE.x, _sol(ETIQUETTE.x, ETIQUETTE.y) + 0.02, ETIQUETTE.y)


func serialize() -> Dictionary:
	return etat.duplicate()


func load_data(d: Dictionary) -> void:
	_arreter_tout()
	etat = _neuf()
	for k in d:
		if etat.has(k):
			etat[k] = bool(d[k])
	_lieu_etiquette()
	_session = 0.0
	_annonce_t = -1.0
	_lyra_dit = false
	_etiquette_dit = false
	if bool(etat["meche"]):
		_faire_meche()
		meche.suivre()
	if bool(etat["panne"]) and not bool(etat["etincelle"]):
		_reprendre_poursuite()
	_appliquer_teuf()
	if ch1 != null:
		ch1.charger()


## Tout ce que la partie d'avant avait en cours : la scène, le robot, Mèche, la teuf remise comme avant.
func _arreter_tout() -> void:
	if ch1 != null:
		ch1.arreter()
	phase = ""
	_evts.clear()
	_ralenti.clear()
	if robot != null and is_instance_valid(robot):
		robot.queue_free()
	robot = null
	if meche != null and is_instance_valid(meche):
		meche.queue_free()
	meche = null
	_eteints = 0
	_piste_off = false
	_clignote = 0.0
	_flammes_off.clear()
	_flammes_toutes = false
	_silence = false
	_stupeur = false
	_pitch = 1.0
	if _ampoules_off:
		_ampoules_off = false
		_rendre_ampoules()
	_appliquer_teuf()


## Pour le carnet (les étapes « etat ») et les habitants (« a_trouve » : prologue_teuf, prologue_robot, meche).
func trouvailles() -> Dictionary:
	var out := {"prologue_teuf": 1 if bool(etat.get("panne", false)) else 0,
		"prologue_robot": 1 if bool(etat.get("etincelle", false)) else 0,
		"meche": 1 if bool(etat.get("meche", false)) else 0}
	if ch1 != null:
		out.merge(ch1.trouvailles())
	return out


## Pour la carte : où aller (étapes « etat » de la grande histoire).
func cibles(cle: String) -> Array:
	match cle:
		"prologue_teuf":
			return [Vector3(PISTE.x, _sol(PISTE.x, PISTE.y), PISTE.y)]
		"prologue_robot":
			if robot != null and is_instance_valid(robot):
				return [robot.global_position]
			return [_route_pos(0)]
	return ch1.cibles(cle) if ch1 != null else []


## Le résumé de l'histoire jusqu'ici (le carnet, à la place du résumé de la quête).
func recap(qid: String, st: String) -> String:
	if qid == "histoire_ch1" and ch1 != null:
		return ch1.recap(st)
	if qid != QID:
		return ""
	var parts: Array = ["Ce soir, DJ Mistral fait la teuf sur la plage du village. Tout le monde y sera : les projecteurs, les guirlandes, les flambeaux de bambou… Il ne faut pas rater ça."]
	if bool(etat["panne"]):
		parts = ["La nuit de la teuf, un robot carré comme un frigo est sorti de la mer. Il a aspiré toutes les lumières de la plage dans son bocal : les projecteurs, les guirlandes, les flammes des flambeaux. Une petite flamme lui a échappé : Mèche. Elle veut retrouver ses cinq sœurs."]
	if bool(etat["etincelle"]):
		parts.append("Au bout de la plage, Mèche a lancé une étincelle au robot. Les lumières de la sono sont rentrées chez elles, mais il s'est enfui vers le sud-est avec les flammes des flambeaux. Il a laissé tomber une étiquette.")
	if st == "finie":
		parts.append("Lyra a lu l'étiquette : « Lueurs & Cie — Service des Lueurs. Livraison : Entrepôt 9. » Elle dit que la lumière de chaque monde est le fil qui les relie tous. Quelqu'un tire sur le fil. Prochaine étape : Port-Azur, et son phare.")
	return "\n\n".join(parts)


# =================================================================== chaque image

func _process(delta: float) -> void:
	if main == null or not bool(main.get("game_started")):
		return
	_session += delta
	if phase in ["scene", "etincelle"]:
		_t += delta
		while not _evts.is_empty() and float(_evts[0][0]) <= _t:
			var e: Array = _evts.pop_front()
			(e[1] as Callable).call()
	if not _ralenti.is_empty():
		var k: float = clampf((_t - float(_ralenti[0])) / maxf(float(_ralenti[1]) - float(_ralenti[0]), 0.01), 0.0, 1.0)
		_pitch = lerpf(float(_ralenti[2]), float(_ralenti[3]), k)
		if k >= 1.0:
			_ralenti.clear()
	if _clignote > 0.0:
		_clignote -= delta
		var tf: Node = _teuf()
		if tf != null and tf.decor_v163 != null and tf.decor_v163.ampoules_mat != null:
			tf.decor_v163.ampoules_mat.emission_energy_multiplier = 0.0 if (_clignote <= 0.0 or _rng.randf() < 0.55) else 1.6
	if phase == "poursuite":
		_poursuite(delta)
	if robot != null and is_instance_valid(robot) and bool(robot.parti):
		robot.queue_free()
		robot = null
		if phase == "fuite":
			phase = ""
	_appliquer_teuf_image()
	if ch1 != null:
		ch1.image(delta)
	_clock -= delta
	if _clock <= 0.0:
		_clock = 0.5
		_tick()
		if ch1 != null:
			ch1.tick(0.5)
			_tick_chapitre1()


func _tick() -> void:
	var j: Node = main.get("journal_v56")
	if j == null:
		return
	var st: String = j.state(QID)
	# une partie où le prologue a été fini d'un coup (le mode testeur) : Mèche est là, les flambeaux éteints
	if st == "finie" and not bool(etat["meche"]):
		for k in ["panne", "etincelle", "meche", "flambeaux", "dit_lyra", "dit_fin"]:
			etat[k] = true
		_faire_meche()
		meche.suivre()
	# le prologue arrive tout seul, au début d'une partie (ou dans une partie déjà commencée)
	if st == "" and demarrage_auto and _session > 12.0 and not _occupe():
		j.start_quest(QID)
		_dire_vr("Nouvelle quête : " + TITRE)
		_annonce_t = 4.5
	if _annonce_t > 0.0:
		_annonce_t -= 0.5
		if _annonce_t <= 0.0:
			main._show_message_v28("Ce soir, DJ Mistral fait la teuf sur la plage. Tout le village y sera !")
			_dire_vr("Ce soir, teuf sur la plage !")
	# la nuit, à la teuf : la scène de la panne
	if st == "en_cours" and int(j.step_of(QID)) == 0 and phase == "" and not bool(etat["panne"]):
		var t: Node = main.get("temps_v56")
		if t != null and bool(t.lamps_on) and _teuf() != null and _pres_teuf(RAYON_TEUF) and not _occupe() and not _a_bord():
			_scene_panne()
	_appliquer_teuf()
	# Mèche commente la suite
	if meche != null and is_instance_valid(meche) and st == "en_cours":
		var etape: int = int(j.step_of(QID))
		if etape == 2 and not _etiquette_dit and phase == "":
			var pe: Vector3 = main._player_pos_v27()
			if Vector2(pe.x - ETIQUETTE.x, pe.z - ETIQUETTE.y).length() > 30.0:
				_etiquette_dit = true
				meche.dire("L'étiquette ! Elle est restée dans le sable, au pied du ponton de L'Hirondelle !")
		if etape == 3 and not bool(etat["dit_lyra"]) and not _occupe():
			etat["dit_lyra"] = true
			meche.dire("« Lueurs et Cie… Entrepôt 9… » Ça ne me dit rien du tout. Mais Lyra, l'elfe, elle sait plein de choses. Elle vit au milieu de l'île.", 7.5)
		if etape == 3 and not _lyra_dit:
			var ly: Node3D = _pnj("lyra")
			if ly != null and ly.global_position.distance_to(main._player_pos_v27()) < 7.0:
				_lyra_dit = true
				meche.dire("C'est elle ? Elle est grande ! Montre-lui l'étiquette !", 3.5)
	if meche != null and is_instance_valid(meche) and st == "finie" and not bool(etat["dit_fin"]) and not _occupe():
		etat["dit_fin"] = true
		meche.dire("Port-Azur ! Le phare ! On y va ? … C'est loin ? Il y a de l'eau, sur le chemin ? Beaucoup d'eau ?", 6.5)


## V283 : le chapitre 1 commence quand le prologue est fini (et que Mèche a dit son mot) ; fini, elle a son monocle.
func _tick_chapitre1() -> void:
	var j: Node = main.get("journal_v56")
	if j == null:
		return
	var st: String = j.state("histoire_ch1")
	if st == "":
		if demarrage_auto and phase == "" and j.state(QID) == "finie" and bool(etat["dit_fin"]) and _session > 12.0 and not _occupe() \
				and meche != null and is_instance_valid(meche) and float(meche.parle_t) <= 0.0:
			j.start_quest("histoire_ch1")
			_dire_vr("Nouvelle quête : " + ch1.TITRE)
		return
	if st != "finie":
		return
	for k in ["c1_reverbere", "c1_garde"]:
		etat[k] = true
	if meche == null or not is_instance_valid(meche):
		return
	if float(meche.portee) <= 1.0:
		meche.monocle(true)
	if not bool(etat["dit_c1"]) and not _occupe():
		etat["dit_c1"] = true
		meche.dire("Un monocle ! J'ai un MONOCLE ! … Attends. Ne bouge plus. Oui… Je vois TOUT. Tu as du sable derrière l'oreille.", 6.5)


## V283 : l'étincelle de Mèche (pendant la garde du phare) : E, le clic (main, hero_v28), la gâchette droite.
func capte_tir() -> bool:
	return ch1 != null and ch1.garde != null and ch1.garde.actif() and ch1.garde.tirer()


func invite_v283() -> String:
	return ch1.garde.invite() if ch1 != null and ch1.garde != null else ""


var _gachette: bool = true


## Vrai pendant la garde : la main droite ne sert qu'à viser.
func vr_tick(trigger: float) -> bool:
	if ch1 == null or ch1.garde == null or not ch1.garde.actif():
		_gachette = trigger < 0.3
		return false
	if trigger > 0.6 and _gachette:
		_gachette = false
		ch1.garde.tirer()
	elif trigger < 0.3:
		_gachette = true
	return true


# =================================================================== le mode testeur

## V283 : F8, « La grande histoire » : un moment de l'histoire, tout de suite. Les quêtes de l'histoire et leurs
## objets repartent de là (« prologue », « ch1 », « garde », « fin1 »).
func testeur(quoi: String) -> void:
	var j: Node = main.get("journal_v56")
	var inv: Node = main.get("inventory_v28")
	var t: Node = main.get("temps_v56")
	if j == null or inv == null or t == null or ch1 == null:
		return
	for q in [[QID, "etiquette_lueurs"], ["histoire_ch1", "registre_lueurs"]]:
		j.states.erase(str(q[0]))
		var uid: String = "q56_%s_%s" % [str(q[0]), str(q[1])]
		inv.taken.erase(uid)
		for i in range(inv.pickups.size() - 1, -1, -1):
			if str(inv.pickups[i]["uid"]) == uid:
				if is_instance_valid(inv.pickups[i]["node"]):
					(inv.pickups[i]["node"] as Node).queue_free()
				inv.pickups.remove_at(i)
		inv.remove(str(q[1]), 9)
	var e: Dictionary = {}
	if quoi != "prologue":
		for k in ["panne", "etincelle", "meche", "flambeaux", "dit_lyra", "dit_fin"]:
			e[k] = true
		j.states[QID] = {"etat": "finie", "etape": 4, "debut": j._now(), "fin": j._now()}
		inv.add("etiquette_lueurs", 1)
	if quoi in ["garde", "fin1"]:
		e["c1_reverbere"] = true
		j.states["histoire_ch1"] = {"etat": "en_cours", "etape": 5, "debut": j._now()}
	if quoi == "fin1":
		e["c1_garde"] = true
		j.states["histoire_ch1"] = {"etat": "finie", "etape": 8, "debut": j._now(), "fin": j._now()}
	load_data(e)
	match quoi:
		"prologue":
			t.set_hour(21.3)
			j.start_quest(QID)
			main.place_player_v35(Vector3(0.0, _sol(0.0, 44.0) + 0.1, 44.0), Vector3(0, 0, 1))
		"ch1":
			t.set_hour(18.6)
			j.start_quest("histoire_ch1")
			ch1.testeur_pied()
		"garde":
			ch1.testeur_garde()
		"fin1":
			t.set_hour(21.0)
			ch1.testeur_pied()
	j.changed.emit()


# =================================================================== la scène de la panne

func _scene_panne() -> void:
	var tf: Node = _teuf()
	phase = "scene"
	scenes_jouees += 1
	_t = 0.0
	_evts.clear()
	_teuf_touchee = true
	print("ILE_MANGA_V282: la teuf s'éteint (la scène de la panne commence)")
	var haut: Vector3 = _route_pos(0)
	robot = Collecteur.new()
	main.add_child(robot)
	robot.setup(main)
	robot.global_position = Vector3(ARRIVEE.x, maxf(_sol(ARRIVEE.x, ARRIVEE.z), 0.0) + ARRIVEE.y, ARRIVEE.z)
	robot.cible = haut
	robot.vitesse = 9.0
	# les flambeaux : du plus loin au plus près du joueur (le dernier, c'est Mèche)
	_flambeaux = _liste_flambeaux()
	var p: Vector3 = main._player_pos_v27()
	_flambeaux.sort_custom(func(a: Array, b: Array) -> bool: return (a[0] as Vector3).distance_to(p) > (b[0] as Vector3).distance_to(p))
	var ev: Array = []
	ev.append([1.2, _chat.bind("mistral", "Hé… vous entendez ce bourdonnement ?")])
	ev.append([3.6, _chat.bind("momo", "Là-haut ! Un frigo volant !")])
	ev.append([5.0, _robot_dit.bind("COLLECTE N° 4812. LUEURS DÉTECTÉES : BEAUCOUP.", -1.0)])
	for i in range((tf.lights as Array).size()):
		ev.append([6.2 + i * 0.8, _vol_projecteur.bind(i)])
	ev.append([9.0, _ralentir])
	ev.append([9.6, _vol_guirlandes])
	ev.append([10.3, _guirlandes_noires])
	var nf: int = _flambeaux.size()
	for k in range(maxi(nf - 1, 0)):
		ev.append([10.8 + k * 0.5, _vol_flambeau.bind(k)])
	ev.append([12.6, _couper_son])
	ev.append([13.3, _evasion.bind(nf - 1)])
	ev.append([14.4, _robot_dit.bind("COLLECTE TERMINÉE. MERCI DE VOTRE COMPRÉHENSION.", -1.0)])
	ev.append([15.6, _meche_dit.bind("Pfiou ! … Hé ! HÉ ! Toi ! Il a avalé mes sœurs !", 3.6)])
	ev.append([16.2, _chat.bind("zoe", "Qui a éteint la lumière ?!")])
	ev.append([17.4, _chat.bind("mistral", "Ma sono ! Mes flambeaux !")])
	ev.append([18.3, _robot_dit.bind("ANOMALIE : UNE LUEUR MANQUANTE. TANT PIS. RETOUR À L'ENTREPÔT.", -1.0)])
	ev.append([20.4, _debut_poursuite])
	_evts = ev


func _vol_projecteur(i: int) -> void:
	var tf: Node = _teuf()
	if tf == null or i >= (tf.lights as Array).size():
		return
	var l: OmniLight3D = tf.lights[i]
	_eteints = i + 1
	_aspirer(l.global_position, l.light_color, false)


func _ralentir() -> void:
	_ralenti = [_t, 12.6, 1.0, 0.35]


func _vol_guirlandes() -> void:
	_piste_off = true
	_clignote = 0.6
	for q in _ampoules():
		_aspirer(q, GUIRLANDES, false)
	var tf: Node = _teuf()
	if tf != null and tf.floor_light != null:
		_aspirer(tf.floor_light.global_position, tf.floor_light.light_color, false)


func _guirlandes_noires() -> void:
	_ampoules_off = true


func _vol_flambeau(k: int) -> void:
	if k >= _flambeaux.size():
		return
	_flammes_off[k] = true
	var at: Vector3 = (_flambeaux[k][0] as Vector3) + Vector3.UP * 0.25
	_aspirer(at, FLAMMES, true)
	if k == 0 or k == 3:
		main.sfx("bougies_soufflees", at)


func _couper_son() -> void:
	_silence = true
	_stupeur = true
	_ralenti.clear()
	_pitch = 1.0
	var tf: Node = _teuf()
	if tf != null:
		main.sfx("radio_gresillement", tf.WALL + Vector3(0, 3.5, -2.6))


## Un projecteur, une ampoule, une flamme : sa lumière file dans le bocal.
func _aspirer(depuis: Vector3, c: Color, flamme: bool) -> void:
	if robot != null and is_instance_valid(robot):
		robot.aspirer(depuis, c, Callable(), flamme)


## La flamme du dernier flambeau file vers le bocal… et lui échappe : elle tombe dans le sable devant nous.
func _evasion(k: int) -> void:
	var depuis: Vector3 = _route_pos(0) + Vector3(0, -2.0, 0)
	if k >= 0 and k < _flambeaux.size():
		_flammes_off[k] = true
		depuis = (_flambeaux[k][0] as Vector3) + Vector3.UP * 0.25
	main.sfx("bougies_soufflees", depuis, -3.0)
	_faire_meche()
	meche.bavarde = false
	meche.global_position = depuis
	meche.taille = 0.55
	var mi_chemin: Vector3 = depuis.lerp(robot.bocal_pos() if robot != null and is_instance_valid(robot) else depuis + Vector3.UP * 4.0, 0.55)
	meche.voler_vers(mi_chemin, 0.5, _evasion_virage.bind(depuis))


## À mi-chemin du bocal, elle fait un crochet…
func _evasion_virage(depuis: Vector3) -> void:
	if meche == null or not is_instance_valid(meche):
		return
	if robot != null and is_instance_valid(robot):
		robot.regard = meche.global_position
	meche.peur(2.0)
	meche.voler_vers(_point_chute(depuis), 0.95, _evasion_chute)


## … et tombe dans le sable, où elle s'allume d'un coup.
func _evasion_chute() -> void:
	if meche == null or not is_instance_valid(meche):
		return
	meche.naitre(meche.global_position)
	main.sfx("flamme_impact", meche.global_position, -8.0)


## Où Mèche tombe : dans le sable, deux pas devant le joueur (ou au pied de son flambeau s'il est loin).
func _point_chute(flambeau: Vector3) -> Vector3:
	var p: Vector3 = main._player_pos_v27()
	var f: Vector3 = _devant()
	var q: Vector3 = p + f * 2.2 if Vector2(p.x - PISTE.x, p.z - PISTE.y).length() < 40.0 else flambeau + (Vector3(PISTE.x, 0, PISTE.y) - flambeau).normalized() * 1.5
	q.y = _sol_reel(q)
	return q


func _debut_poursuite() -> void:
	etat["panne"] = true
	etat["meche"] = true
	phase = "poursuite"
	_route_i = 1
	_attente = 0.0
	_vite_dit = false
	_loin_t = 20.0
	if robot != null and is_instance_valid(robot):
		robot.cible = _route_pos(1)
		robot.vitesse = 3.6
		robot.regard = Vector3.INF
	if meche != null and is_instance_valid(meche):
		meche.suivre()
		meche.dire("Vite ! Suis-le ! Je m'occupe du reste !", 3.5)
		meche.bavarde = true
	print("ILE_MANGA_V282: la poursuite commence")


## Une partie sauvée pendant la poursuite : le robot attend au-dessus de la piste, la teuf est dans le noir.
func _reprendre_poursuite() -> void:
	_teuf_touchee = true
	_eteints = 4
	_piste_off = true
	_ampoules_off = true
	_silence = true
	_stupeur = true
	_flammes_toutes = true
	robot = Collecteur.new()
	main.add_child(robot)
	robot.setup(main)
	robot.global_position = _route_pos(0)
	robot.cible = _route_pos(0)
	var cols: Array = [GUIRLANDES]
	var tf: Node = _teuf()
	if tf != null:
		for l in tf.lights:
			cols.append((l as OmniLight3D).light_color)
	robot.remplir(cols, 5)
	phase = "poursuite"
	_route_i = 0
	_attente = 0.0


# =================================================================== la poursuite

func _poursuite(delta: float) -> void:
	if robot == null or not is_instance_valid(robot):
		return
	var p: Vector3 = main._player_pos_v27()
	var rp: Vector3 = robot.global_position
	var d: float = Vector2(p.x - rp.x, p.z - rp.z).length()
	var dernier: int = ROUTE.size() - 1
	if robot.arrive():
		if _route_i >= dernier:
			# au bout : il calcule son chemin, tout bas ; Mèche tire quand on arrive
			robot.regard = p
			_attente -= delta
			if _attente <= 0.0:
				_attente = 9.0
				_robot_dit("CALCUL DE L'ITINÉRAIRE… ENTREPÔT 9… VEUILLEZ PATIENTER.")
			if d < ETINCELLE and absf(p.y - rp.y) < 9.0:
				_etincelle()
		elif d < SUIVI or (_route_i == 0 and d < SUIVI + 4.0):
			_route_i += 1
			robot.cible = _route_pos(_route_i)
			robot.vitesse = 3.6
			robot.regard = Vector3.INF
		else:
			# il nous attend, tourné vers nous
			robot.regard = p
			_attente -= delta
			if _attente <= 0.0:
				_attente = 8.0
				var piques: Array = ["VEUILLEZ NE PAS SUIVRE LE VÉHICULE.", "BIP. BIP. (BIP DE MÉFIANCE.)", "VITESSE DE CROISIÈRE : TRÈS RAISONNABLE.", "MERCI DE GARDER VOS DISTANCES."]
				_robot_dit(str(piques[_rng.randi() % piques.size()]))
	else:
		_attente = minf(_attente, 1.5)
		# serré de près : il file plus vite jusqu'au point suivant
		if d < 6.0 and robot.vitesse < 6.0:
			robot.vitesse = 6.5
			if not _vite_dit:
				_vite_dit = true
				_robot_dit("FUITE OPTIMISÉE.")
	# Mèche s'impatiente quand on le perd de vue
	_loin_t -= delta
	if d > 32.0 and _loin_t <= 0.0 and meche != null and is_instance_valid(meche):
		_loin_t = 25.0
		meche.dire("Par là ! Tu vois sa lumière, au-dessus de la plage ? Il nous attend… Il nous NARGUE !", 4.5)


## Au bout de la plage : l'étincelle de Mèche. Le robot hoquette, relâche les lumières de la sono, perd son
## étiquette et s'enfuit avec les flammes.
func _etincelle() -> void:
	phase = "etincelle"
	_t = 0.0
	print("ILE_MANGA_V282: l'étincelle de Mèche")
	if meche != null and is_instance_valid(meche):
		meche.bavarde = false
	_evts = [[0.0, _meche_dit.bind("À moi ! Prends ça, boîte de conserve !", 2.6)], [0.7, _tir]]


## Mèche file vers le bocal comme une fusée.
func _tir() -> void:
	if meche != null and is_instance_valid(meche) and robot != null and is_instance_valid(robot):
		meche.voler_vers(robot.bocal_pos(), 0.45, _impact, robot.bocal)
	else:
		_impact()


func _impact() -> void:
	if robot == null or not is_instance_valid(robot):
		_etiquette_posee()
		return
	main.sfx("flamme_impact", robot.global_position)
	robot.hoquet()
	_robot_dit("HIC !", 1.2)
	if meche != null and is_instance_valid(meche):
		meche.suivre()
	var tf: Node = _teuf()
	var base: float = _t
	# les lumières de la sono s'échappent du bocal et rentrent chez elles
	if tf != null:
		for i in range((tf.lights as Array).size()):
			_evts.append([base + 0.5 + i * 0.18, _relacher_projecteur.bind(i)])
		_evts.append([base + 1.3, _relacher_guirlandes])
		main.sfx("etoile_filante", robot.global_position)
	_evts.append([base + 1.9, _robot_dit.bind("COUVERCLE… FERMÉ. OUF.", 2.2)])
	_evts.append([base + 2.4, _lacher_etiquette])
	_evts.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))


func _relacher_projecteur(i: int) -> void:
	var tf: Node = _teuf()
	if tf == null or robot == null or not is_instance_valid(robot) or i >= (tf.lights as Array).size():
		_projecteur_revenu()
		return
	var l: OmniLight3D = tf.lights[i]
	robot.relacher(l.global_position, l.light_color, _projecteur_revenu, false, 2.2 + i * 0.12)


## Une lumière de la sono est rentrée : le projecteur se rallume ; à la première, la musique repart.
func _projecteur_revenu() -> void:
	_eteints = maxi(_eteints - 1, 0)
	if _silence:
		_silence = false
		_stupeur = false
		_chat("momo", "Ouaiiis ! La lumière revient !")


func _relacher_guirlandes() -> void:
	if robot == null or not is_instance_valid(robot):
		_guirlandes_revenues()
		return
	var pts: Array = _ampoules()
	var vers: Vector3 = pts[0] if not pts.is_empty() else Vector3(PISTE.x, _sol(PISTE.x, PISTE.y) + 4.0, PISTE.y)
	robot.relacher(vers, GUIRLANDES, _guirlandes_revenues, false, 2.6)


func _guirlandes_revenues() -> void:
	_piste_off = false
	if _ampoules_off:
		_ampoules_off = false
		_rendre_ampoules()


## Au cas où une lumière se serait perdue en route : quelques secondes après, tout est revenu.
func _tout_rendre() -> void:
	_eteints = 0
	_silence = false
	_stupeur = false
	_guirlandes_revenues()


## L'étiquette tombe du robot en tourbillonnant ; à l'arrivée, le carnet pose le vrai objet à ramasser.
func _lacher_etiquette() -> void:
	if robot == null or not is_instance_valid(robot):
		_etiquette_posee()
		return
	var depart: Vector3 = robot.bocal_pos() + Vector3(0, -0.3, 0)
	var arrivee := Vector3(ETIQUETTE.x, _sol(ETIQUETTE.x, ETIQUETTE.y) + 0.02, ETIQUETTE.y)
	var tag := Node3D.new()
	tag.name = "Etiquette_qui_tombe_v282"
	main.add_child(tag)
	var inv: Node = main.get("inventory_v28")
	if inv != null:
		var mdl: Node3D = inv.make_model("etiquette_lueurs")
		mdl.scale = Vector3.ONE * 1.6
		tag.add_child(mdl)
	tag.global_position = depart
	var tw: Tween = tag.create_tween()
	tw.set_parallel(true)
	tw.tween_property(tag, "global_position", arrivee, 1.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(tag, "rotation", Vector3(0.6, TAU * 2.0, 0.3), 1.3)
	tw.set_parallel(false)
	tw.tween_callback(_etiquette_arrivee.bind(tag, arrivee))


func _etiquette_arrivee(tag: Node3D, arrivee: Vector3) -> void:
	main.sfx("carte", arrivee, -4.0)
	if is_instance_valid(tag):
		tag.queue_free()
	_etiquette_posee()


func _etiquette_posee() -> void:
	etat["etincelle"] = true
	etat["flambeaux"] = true
	phase = "fuite"
	_evts.clear()
	_flammes_off.clear()
	_flammes_toutes = false
	_meche_dit("Il a perdu quelque chose ! Là, dans le sable !", 3.2)
	if robot != null and is_instance_valid(robot):
		_robot_dit("INCIDENT NOTÉ. DIRECTION : ENTREPÔT 9.", 3.0)
		robot.fuir(FUITE)
	if meche != null and is_instance_valid(meche):
		meche.bavarde = true
	# la teuf : les lumières de la sono finissent de rentrer (tout est revenu dans trois secondes au plus),
	# mais les flammes des flambeaux restent dans le bocal
	get_tree().create_timer(3.0).timeout.connect(_tout_rendre)
	print("ILE_MANGA_V282: l'étiquette est dans le sable, le robot s'enfuit")


# =================================================================== la teuf

func _teuf() -> Node:
	return main.get("teuf_v57") if main != null else null


## Les flammes des flambeaux de la teuf, rangées par flambeau : [[position, [MeshInstance3D…]]…].
func _liste_flambeaux() -> Array:
	var out: Array = []
	var tf: Node = _teuf()
	if tf == null or tf.decor_v163 == null:
		return out
	var fm: Material = tf.decor_v163.flamme_mat
	if fm == null:
		return out
	for c in tf.decor_v163.get_children():
		if not (c is MeshInstance3D) or (c as MeshInstance3D).material_override != fm:
			continue
		var p: Vector3 = (c as Node3D).global_position
		var vu: bool = false
		for e in out:
			if (e[0] as Vector3).distance_to(p) < 0.3:
				(e[1] as Array).append(c)
				vu = true
				break
		if not vu:
			out.append([p, [c]])
	return out


## Trois ampoules des guirlandes, bien réparties (d'où partent leurs lumières).
func _ampoules() -> Array:
	var out: Array = []
	var tf: Node = _teuf()
	if tf == null or tf.decor_v163 == null:
		return out
	var mmi: MultiMeshInstance3D = tf.decor_v163.get_node_or_null("Ampoules_guinguette") as MultiMeshInstance3D
	if mmi == null or mmi.multimesh == null:
		return out
	var n: int = mmi.multimesh.instance_count
	for k in [n / 6, n / 2, (5 * n) / 6]:
		if k < n:
			out.append(mmi.global_transform * mmi.multimesh.get_instance_transform(k).origin)
	return out


func _rendre_ampoules() -> void:
	var tf: Node = _teuf()
	var t: Node = main.get("temps_v56")
	if tf != null and tf.decor_v163 != null and tf.decor_v163.ampoules_mat != null:
		tf.decor_v163.ampoules_mat.emission_energy_multiplier = 1.6 if t != null and bool(t.lamps_on) else 0.0


## Ce que l'histoire fait à la teuf, à chaque image (les projecteurs, la musique, les teufeurs).
func _appliquer_teuf_image() -> void:
	var tf: Node = _teuf()
	if tf == null or not _teuf_touchee:
		return
	tf.eteints_v282 = _eteints
	tf.piste_v282 = _piste_off
	tf.silence_v282 = _silence
	tf.ralenti_v282 = _pitch
	tf.stupeur_v282 = _stupeur
	tf.panne_v282 = phase in ["scene", "poursuite", "etincelle"] or _silence
	if robot != null and is_instance_valid(robot):
		tf.regard_v282 = robot.global_position


## Deux fois par seconde : les guirlandes et les flammes des flambeaux (éteintes pendant la panne ; les
## flambeaux restent éteints après, jusqu'à la fin de l'histoire).
func _appliquer_teuf() -> void:
	var tf: Node = _teuf()
	if tf == null:
		return
	if bool(etat.get("flambeaux", false)) or not _flammes_off.is_empty() or _flammes_toutes:
		_teuf_touchee = true
	if not _teuf_touchee:
		return
	if _flambeaux.is_empty():
		_flambeaux = _liste_flambeaux()
	var tous: bool = bool(etat.get("flambeaux", false)) or _flammes_toutes
	for k in range(_flambeaux.size()):
		var off: bool = tous or _flammes_off.has(k)
		for mi in _flambeaux[k][1]:
			if is_instance_valid(mi) and (mi as Node3D).visible == off:
				(mi as Node3D).visible = not off
	if _ampoules_off and _clignote <= 0.0 and tf.decor_v163 != null and tf.decor_v163.ampoules_mat != null:
		tf.decor_v163.ampoules_mat.emission_energy_multiplier = 0.0
	_appliquer_teuf_image()
	# plus rien d'en cours, plus rien d'éteint : la teuf est rendue à elle-même
	if phase == "" and not _silence and _eteints == 0 and not _piste_off and not _ampoules_off and not tous and _flammes_off.is_empty():
		_teuf_touchee = false
		tf.eteints_v282 = 0
		tf.piste_v282 = false
		tf.silence_v282 = false
		tf.ralenti_v282 = 1.0
		tf.stupeur_v282 = false
		tf.panne_v282 = false


func _chat(qui: String, texte: String) -> void:
	var tf: Node = _teuf()
	if tf == null:
		return
	var n: Node = tf._people().get(qui, null)
	if n == null or not is_instance_valid(n) or str(n.state) == "parle":
		return
	n.say_bubble(texte, clampf(1.8 + texte.length() * 0.05, 2.6, 5.5))


# =================================================================== Mèche, le robot

func _faire_meche() -> void:
	if meche != null and is_instance_valid(meche):
		return
	meche = Meche.new()
	main.add_child(meche)
	meche.setup(main)
	meche.global_position = main._player_pos_v27() + Vector3.UP * 1.8


func _meche_dit(texte: String, s: float = -1.0) -> void:
	if meche != null and is_instance_valid(meche):
		meche.dire(texte, s)


func _robot_dit(texte: String, s: float = -1.0) -> void:
	if robot != null and is_instance_valid(robot):
		robot.dire(texte, s)


# =================================================================== petits outils

func _sol(x: float, z: float) -> float:
	return maxf(float(main._height_at(x, z)), 0.0) if main != null else 0.0


## Le sol sous un point, par un rayon (le sable, une planche du ponton…), sinon le relief.
func _sol_reel(q: Vector3) -> float:
	var w: World3D = (main as Node3D).get_world_3d()
	if w != null:
		var hit: Dictionary = w.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(q + Vector3.UP * 6.0, q + Vector3.DOWN * 12.0, 1))
		if not hit.is_empty():
			return float(hit["position"].y)
	return _sol(q.x, q.z)


func _route_pos(i: int) -> Vector3:
	var r: Vector3 = ROUTE[clampi(i, 0, ROUTE.size() - 1)]
	return Vector3(r.x, _sol(r.x, r.z) + r.y, r.z)


func _pres_teuf(r: float) -> bool:
	var p: Vector3 = main._player_pos_v27()
	return Vector2(p.x - PISTE.x, p.z - PISTE.y).length() < r and p.y > -3.0 and p.y < 20.0


func _devant() -> Vector3:
	var f := Vector3.FORWARD
	if bool(main.get("xr_active")) and main.get("xr_camera") != null:
		f = -main.xr_camera.global_basis.z
	elif main.get("hero_v28") != null and main.hero_v28 != null:
		f = main.hero_v28.facing
	f.y = 0.0
	return f.normalized() if f.length() > 0.01 else Vector3.FORWARD


func _occupe() -> bool:
	if not bool(main.get("game_started")):
		return true
	var dl: Node = main.get("dialogue_v31")
	if dl != null and bool(dl.opened):
		return true
	var gm: Node = main.get("game_menu")
	if gm != null and bool(gm.opened):
		return true
	var inv: Node = main.get("inventory_v28")
	return inv != null and bool(inv.opened)


func _a_bord() -> bool:
	var bt: Node = main.get("boat_v29")
	if bt != null and bool(bt.driving):
		return true
	var mer: Node = main.get("mer_v55")
	if mer != null and bool(mer.swimming):
		return true
	for k in ["ciel_v54", "aeronef_v76"]:
		var n: Node = main.get(k)
		if n != null and bool(n.get("riding")):
			return true
	return false


func _pnj(id: String) -> Node3D:
	for n in main.npcs_v31:
		if is_instance_valid(n) and str(n.profile.get("id", "")) == id:
			return n
	return null


## En VR, les messages de l'écran ne se voient pas : un petit texte devant les yeux.
func _dire_vr(texte: String) -> void:
	if not bool(main.get("xr_active")) or main.get("combat_v28") == null or main.combat_v28 == null:
		return
	var head: Vector3 = main.xr_camera.global_position
	var f: Vector3 = -main.xr_camera.global_basis.z
	main.combat_v28.float_text(head + f * 1.3 + Vector3.DOWN * 0.1, texte, Color(1.0, 0.85, 0.45))
