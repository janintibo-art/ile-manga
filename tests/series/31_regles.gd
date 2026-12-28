## Les règles de fluidité, V248 (le grand check-up). Tout ce qui existe dans le jeu est passé en revue (le
## recensement de tests/series/_regles.gd, le même que l'outil tests/outils/audit_regles.py), et rien
## n'échappe à une règle sans être nommé ici, avec sa raison :
##  1. un objet de moins de 30 m a une portée de vue (portee_v192) ;
##  2. une lampe enfermée (sous terre, sous la mer) s'efface avec la distance ; à l'air libre, c'est le
##     réglage « Lampes lointaines » de l'auteur (V248) ;
##  3. un jeu de particules a une portée, et la veille le connaît (V218, V248) ;
##  4. ce qui est loin ne travaille pas à chaque image (V218) : pas plus de nœuds qu'aujourd'hui ;
##  5. un gros maillage a ses paliers de loin, même posé après le chargement (V211, V248) ;
##  6. rien n'est oublié au point zéro du monde, rien n'est dessiné sous le relief qui cache (V232, V248).
## Un ajout au jeu qui échappe à une règle fait échouer cette série : on corrige l'ajout, ou l'on écrit
## ici pourquoi il en a le droit. Puis les gardiens eux-mêmes : une lampe, des particules, un objet sans
## forme ajoutés au monde reçoivent leur portée ; et les mêmes règles sur Ysmara.
## INCLURE: _regles.gd
const NOM := "31_regles"

## Ceux qui travaillent encore à plus de 600 m du joueur, vus du village de départ (la règle 4) : chacun ne
## fait presque rien (une bulle qui s'efface, un bateau à l'ancre), mais leur nombre ne doit pas grandir.
## Une famille qui n'est pas ici a droit à deux nœuds.
const LOIN248 := {"caverne_v90": 8, "fee_v44": 10, "mini_moai_v88": 4, "navire_v68": 4, "navire_braise_v70": 2, "monstre_v36": 26}
const LOIN_EN_TOUT248 := 60

## Ce qui est visible sous le sol, à portée de vue du village (la règle 6) : des bêtes et des bateaux qui
## passent sous un surplomb, la ligne de pêche rangée… Leur nombre ne doit pas grandir.
const SOUS_TERRE248 := 25


func _total248(d248: Dictionary, regle248: String, col248: int) -> int:
	var n248: int = 0
	for cle248 in d248:
		if str(cle248).get_slice("\t", 0) == regle248:
			n248 += int((d248[cle248] as Array)[col248])
	return n248


## Les familles qui dépassent (« famille : n »), au-delà de ce qui leur est permis
func _qui248(d248: Dictionary, regle248: String, col248: int, permis248: Dictionary = {}, defaut248: int = 0) -> Array:
	var out248: Array = []
	for cle248 in d248:
		if str(cle248).get_slice("\t", 0) != regle248:
			continue
		var fam248: String = str(cle248).get_slice("\t", 1)
		var n248: int = int((d248[cle248] as Array)[col248])
		if n248 > int(permis248.get(fam248, defaut248)):
			out248.append("%s : %d" % [fam248, n248])
	out248.sort()
	return out248


## Les exemples notés pour une règle pendant cette passe (au plus six), pour dire où regarder
func _ou248(passe248: String, regle248: String) -> String:
	var out248: Array = []
	for e248 in _rg_liste:
		if str(e248[0]) == passe248 and str(e248[1]) == regle248 and out248.size() < 6:
			out248.append("%s (%s)" % [str(e248[3]).right(70), str(e248[4])])
	return "" if out248.is_empty() else " — " + " ; ".join(out248)


func _regles_du_monde248(passe248: String, sur_terre248: bool) -> void:
	await _rg_a_jour()
	var r248: Dictionary = _rg_recenser(passe248)
	var d248: Dictionary = r248["d"]
	print("NOTE %s : %d nœuds passés en revue ; %d lampes allumées, %d comptent d'ici" % [passe248, int(r248["noeuds"]), int((r248["lampes"] as Array)[0]), int((r248["lampes"] as Array)[1])])
	# 1. la portée de vue
	_ok(_total248(d248, "portee", 1) == 0, "%s : chaque objet de moins de 30 m a sa portée de vue (%d objets ; sans : %s)%s" % [passe248, _total248(d248, "portee", 0), str(_qui248(d248, "portee", 1)), _ou248(passe248, "portee")])
	_ok(_total248(d248, "grands_corps", 1) == 0, "%s : un grand corps se voit d'aussi loin que sa taille le veut (%d maillages de géants ; trop court : %s)%s" % [passe248, _total248(d248, "grands_corps", 0), str(_qui248(d248, "grands_corps", 1)), _ou248(passe248, "grands_corps")])
	_ok(_total248(d248, "portee", 5) == 0, "%s : aucun lot d'objets ne disparaît alors qu'on se tient dedans (%s)%s" % [passe248, str(_qui248(d248, "portee", 5)), _ou248(passe248, "portee_courte")])
	# 2. les lampes
	_ok(_total248(d248, "lampes", 0) > 15 and _total248(d248, "lampes", 1) == 0, "%s : chaque lampe enfermée (sous terre, sous la mer) s'efface avec la distance (%d lampes en tout, %d à l'air libre sans fondu : le réglage ; enfermées sans fondu : %s)%s" % [passe248, _total248(d248, "lampes", 0), _total248(d248, "lampes", 5), str(_qui248(d248, "lampes", 1)), _ou248(passe248, "lampes")])
	# 3. les particules
	_ok(_total248(d248, "particules", 1) == 0, "%s : la veille connaît chaque jeu de particules du processeur (%d jeux ; inconnus : %s)%s" % [passe248, _total248(d248, "particules", 0), str(_qui248(d248, "particules", 1)), _ou248(passe248, "particules")])
	_ok(_total248(d248, "particules", 2) == 0 and _total248(d248, "particules_carte", 1) == 0, "%s : chaque jeu de particules a sa portée de vue (sans : %s %s)%s%s" % [passe248, str(_qui248(d248, "particules", 2)), str(_qui248(d248, "particules_carte", 1)), _ou248(passe248, "particules_portee"), _ou248(passe248, "particules_carte")])
	if not sur_terre248:
		return
	# 4. ce qui travaille loin
	var loin248: int = _total248(d248, "calculs", 1)
	var trop248: Array = _qui248(d248, "calculs", 1, LOIN248, 2)
	_ok(trop248.is_empty() and loin248 <= LOIN_EN_TOUT248, "%s : pas plus de nœuds qu'avant ne travaillent à plus de 600 m (%d ; de trop : %s)%s" % [passe248, loin248, str(trop248), _ou248(passe248, "calculs") if not trop248.is_empty() else ""])
	# 5. les paliers de loin
	_ok(_total248(d248, "paliers", 0) > 800 and _total248(d248, "paliers", 1) == 0, "%s : chaque gros maillage a ses paliers de loin (%d gros maillages ; inconnus de l'allègement : %s)%s" % [passe248, _total248(d248, "paliers", 0), str(_qui248(d248, "paliers", 1)), _ou248(passe248, "paliers")])
	# 6. sous terre
	_ok(_total248(d248, "point_zero", 0) == 0, "%s : rien n'est resté au point zéro du monde, sous le village (%s)%s" % [passe248, str(_qui248(d248, "point_zero", 0)), _ou248(passe248, "point_zero")])
	_ok(_total248(d248, "sous_terre", 3) < 1000, "%s : rien de visible n'est sous le relief qui cache%s" % [passe248, _ou248(passe248, "sous_cache")])
	_ok(_total248(d248, "sous_terre", 4) <= SOUS_TERRE248, "%s : pas plus d'objets qu'avant ne sont dessinés sous le sol (%d ; %s)" % [passe248, _total248(d248, "sous_terre", 4), str(_qui248(d248, "sous_terre", 4))])


func _serie() -> void:
	_ranger()
	if not _note(portee_v192 != null and allege_v211 != null and cache_v215 != null and occlusion_v232 != null and veille_v218 != null, "les gardiens des règles existent"):
		return
	var garde248: int = 0
	while garde248 < 1200 and (not allege_v211.tout_fini() or not cache_v215.pret or not occlusion_v232.pret):
		await _att(0.5)
		garde248 += 1
	_ok(allege_v211.tout_fini() and cache_v215.pret and occlusion_v232.pret, "le monde est prêt (les paliers, le cache, le relief qui cache)")
	var depart248 := Vector3(2.0, _height_at(2.0, 8.0) + 0.3, 8.0)
	place_player_v35(depart248, Vector3.FORWARD)
	if temps_v56 != null:
		temps_v56.hour = 14.0
	await _att(4.5)
	_rg_max_ex = 6
	await _regles_du_monde248("notre monde", true)

	# ------------------------------------------------------------------ les géants : on les voit de loin
	# (un géant de 15 m n'était plus dessiné au-delà de 250 m, comme un habitant ordinaire : sa boîte ment)
	if teleport_v58 != null and (teleport_v58.spot("geants") as Array).size() >= 1:
		place_player_v35((teleport_v58.spot("geants") as Array)[0], Vector3.FORWARD)
		await _att(5.0)
		var rg248: Dictionary = _rg_recenser("les géants")
		var dg248: Dictionary = rg248["d"]
		_ok(_total248(dg248, "grands_corps", 0) >= 10 and _total248(dg248, "grands_corps", 1) == 0, "sur l'Île des Géants : leurs corps ont la portée de leur taille (%d maillages ; trop court : %s)%s" % [_total248(dg248, "grands_corps", 0), str(_qui248(dg248, "grands_corps", 1)), _ou248("les géants", "grands_corps")])
		var loin248g: float = 0.0
		for g248 in find_children("*", "Skeleton3D", true, false):
			if portee_v192.taille_squelette(g248 as Skeleton3D) >= 10.0:
				for m248 in (g248 as Node).get_children():
					if m248 is MeshInstance3D and str(m248.name) == "Corps64_peau":
						loin248g = maxf(loin248g, (m248 as MeshInstance3D).visibility_range_end)
		_ok(loin248g > 700.0, "un géant de plus de 10 m se voit à plus de 700 m (%.0f m)" % loin248g)
		place_player_v35(depart248, Vector3.FORWARD)
		await _att(1.0)

	# ------------------------------------------------------------------ les gardiens : ce qu'on ajoute est réglé
	var boite248 := Node3D.new()
	boite248.name = "Essai_regles_248"
	add_child(boite248)
	boite248.global_position = depart248 + Vector3(6.0, 1.0, 0.0)
	var lampe248 := OmniLight3D.new()
	lampe248.omni_range = 8.0
	boite248.add_child(lampe248)
	var phare248 := SpotLight3D.new()
	phare248.spot_range = 60.0
	boite248.add_child(phare248)
	var reglee248 := OmniLight3D.new()
	reglee248.omni_range = 8.0
	reglee248.distance_fade_enabled = true
	reglee248.distance_fade_begin = 55.0
	boite248.add_child(reglee248)
	var libre248 := OmniLight3D.new()
	libre248.set_meta("portee_libre", true)
	boite248.add_child(libre248)
	# deux lampes sous terre (une cave, une mine) : une torche, un phare de mine
	var cave248 := Node3D.new()
	boite248.add_child(cave248)
	cave248.global_position = depart248 + Vector3(6.0, -40.0, 0.0)
	var torche248 := OmniLight3D.new()
	torche248.omni_range = 8.0
	cave248.add_child(torche248)
	var projo248 := SpotLight3D.new()
	projo248.spot_range = 60.0
	cave248.add_child(projo248)
	# deux lampes créées à un endroit, qu'on posera à un autre (un souvenir, un objet rangé en attendant)
	var posee248 := OmniLight3D.new()
	posee248.omni_range = 6.0
	boite248.add_child(posee248)
	var montee248 := OmniLight3D.new()
	montee248.omni_range = 6.0
	cave248.add_child(montee248)
	var feu248 := CPUParticles3D.new()
	feu248.amount = 8
	feu248.lifetime = 1.5
	feu248.initial_velocity_min = 1.0
	feu248.initial_velocity_max = 1.5
	feu248.gravity = Vector3(0, 0.5, 0)
	boite248.add_child(feu248)
	var panache248 := CPUParticles3D.new()
	panache248.amount = 8
	panache248.lifetime = 6.0
	panache248.initial_velocity_max = 12.0
	boite248.add_child(panache248)
	var lucioles248 := GPUParticles3D.new()
	lucioles248.amount = 8
	boite248.add_child(lucioles248)
	var tard248 := MeshInstance3D.new()
	boite248.add_child(tard248)
	var etiquette248 := Label3D.new()
	boite248.add_child(etiquette248)
	await _images(3)
	_ok(torche248.distance_fade_enabled and absf(torche248.distance_fade_begin - 300.0) < 0.5 and absf(torche248.distance_fade_length - 75.0) < 0.5, "une torche de 8 m ajoutée sous terre s'efface entre 300 et 375 m (%.0f, %.0f)" % [torche248.distance_fade_begin, torche248.distance_fade_length])
	_ok(projo248.distance_fade_enabled and absf(projo248.distance_fade_begin - 1500.0) < 0.5, "sous terre, un projecteur qui porte à 60 m s'efface à 1 500 m (%.0f)" % projo248.distance_fade_begin)
	_ok(not lampe248.distance_fade_enabled and not phare248.distance_fade_enabled, "une lanterne et un phare à l'air libre restent allumés de loin : c'est le réglage de l'auteur qui décide")
	_ok(not posee248.distance_fade_enabled and montee248.distance_fade_enabled, "à leur arrivée : la lampe du dehors n'a pas de fondu, celle de la cave a le sien")
	posee248.global_position = cave248.global_position + Vector3(1.0, 0.0, 0.0)
	montee248.global_position = boite248.global_position + Vector3(1.0, 0.5, 0.0)
	# le réglage « Lampes lointaines » (Paramètres > Image) : éteintes, celles de l'air libre suivent la règle
	var choix248: bool = portee_v192.lampes_loin_eteintes
	_ok(portee_v192.libelle_lampes() == ("Lampes lointaines : éteintes" if choix248 else "Lampes lointaines : allumées") and portee_v192.lampes_libres.size() > 100, "le réglage : « %s » (%d lampes à l'air libre, %d enfermées)" % [portee_v192.libelle_lampes(), portee_v192.lampes_libres.size(), int(portee_v192.lampes_v248)])
	portee_v192.regler_lampes_loin(true, false)
	var sans248: int = 0
	for l248 in portee_v192.lampes_libres:
		if is_instance_valid(l248) and not (l248 as Light3D).distance_fade_enabled:
			sans248 += 1
	_ok(portee_v192.libelle_lampes() == "Lampes lointaines : éteintes" and sans248 == 0 and absf(lampe248.distance_fade_begin - 300.0) < 0.5 and absf(phare248.distance_fade_begin - 1500.0) < 0.5, "« éteintes » : toutes les lampes à l'air libre s'effacent de loin (la lanterne à 300 m, le phare à 1 500 m ; %d sans fondu)" % sans248)
	portee_v192.regler_lampes_loin(false, false)
	var avec248: int = 0
	for l2_248 in portee_v192.lampes_libres:
		if is_instance_valid(l2_248) and (l2_248 as Light3D).distance_fade_enabled:
			avec248 += 1
	_ok(portee_v192.libelle_lampes() == "Lampes lointaines : allumées" and avec248 == 0 and torche248.distance_fade_enabled, "« allumées » : elles brillent de loin comme avant ; les lampes enfermées gardent leur fondu (%d)" % avec248)
	# V285 : au casque, éteintes tant qu'on n'a pas choisi ; un réglage à part de celui de l'écran
	var cfg285 := ConfigFile.new()
	cfg285.load(portee_v192.REGLAGES)
	if not cfg285.has_section_key("image", "lampes_loin_eteintes_casque"):
		portee_v192.passer_au_casque()
		_ok(portee_v192.lampes_loin_eteintes and portee_v192.cle_lampes == "lampes_loin_eteintes_casque", "au casque : les lampes lointaines sont éteintes par défaut")
		portee_v192.cle_lampes = "lampes_loin_eteintes"
	portee_v192.regler_lampes_loin(choix248, false)
	# dans les Paramètres (Image et fluidité) : la ligne existe, et la choisir bascule le réglage
	var m248: Node = game_menu
	if m248 != null and m248.has_method("_show_view"):
		var vue248: String = str(m248.view)
		m248._show_view("set_image")
		var ligne248: int = (m248.options as Array).find(portee_v192.libelle_lampes())
		_ok(ligne248 >= 0 and str(m248.options[m248.options.size() - 1]) == "Retour", "Paramètres > Image et fluidité : « %s » (%d lignes, « Retour » la dernière)" % [portee_v192.libelle_lampes(), m248.options.size()])
		if ligne248 >= 0:
			m248._activate(ligne248)
			_ok(portee_v192.lampes_loin_eteintes != choix248 and (m248.options as Array).has(portee_v192.libelle_lampes()), "la choisir bascule le réglage : « %s »" % portee_v192.libelle_lampes())
			m248._activate((m248.options as Array).find(portee_v192.libelle_lampes()))
			_ok(portee_v192.lampes_loin_eteintes == choix248, "une seconde fois : « %s »" % portee_v192.libelle_lampes())
		m248._show_view(vue248)
		var lg248 = load("res://scripts/langue_v104.gd")
		lg248.choisir("en", false)
		await _images(2)
		var en248: String = lg248.t("Lampes lointaines : éteintes")
		lg248.choisir("es", false)
		await _images(2)
		var es248: String = lg248.t("Lampes lointaines : allumées")
		lg248.choisir("fr", false)
		await _images(2)
		_ok(en248 == "Distant lamps: off" and es248 == "Lámparas lejanas: encendidas", "en anglais et en espagnol : « %s », « %s »" % [en248, es248])
	_ok(absf(reglee248.distance_fade_begin - 55.0) < 0.01, "une lampe qui a déjà son fondu le garde (%.0f m)" % reglee248.distance_fade_begin)
	_ok(not libre248.distance_fade_enabled, "une lampe marquée « portee_libre » reste telle quelle")
	var etendue248: float = portee_v192.etendue_grains(feu248)
	_ok(etendue248 > 3.0 and etendue248 < 12.0 and absf(feu248.visibility_range_end - portee_v192.portee(etendue248)) < 0.5, "un feu de camp (des grains qui montent à %.1f m) a la portée d'un objet de cette taille (%.0f m)" % [etendue248 * 0.5, feu248.visibility_range_end])
	_ok(panache248.visibility_range_end <= 0.0, "un grand panache (%.0f m) reste dessiné de partout" % portee_v192.etendue_grains(panache248))
	_ok(lucioles248.visibility_range_end > 250.0, "des particules de la carte graphique ont leur portée (%.0f m)" % lucioles248.visibility_range_end)
	_ok(tard248.visibility_range_end <= 0.0 and etiquette248.visibility_range_end <= 0.0, "un objet sans forme n'a pas encore de portée")
	var bm248 := BoxMesh.new()
	bm248.size = Vector3(1.0, 1.0, 1.0)
	tard248.mesh = bm248
	etiquette248.text = "Les Mondes de Travers"
	await _att(3.6)
	_ok(tard248.visibility_range_end > 250.0 and etiquette248.visibility_range_end > 250.0, "sa forme arrivée après coup, il la reçoit dans les trois secondes (%.0f m, %.0f m)" % [tard248.visibility_range_end, etiquette248.visibility_range_end])
	# un objet qui ne prend forme que bien plus tard (la ficelle d'un cerf-volant, tracée quand on joue) : après
	# une minute sans forme il passe dans la liste lente, revue une fois par minute tant qu'il vit
	var ficelle248 := MeshInstance3D.new()
	ficelle248.set_meta("portee_revue_v248", 3)       # (comme s'il avait déjà été revu à 3 s, 15 s et 60 s)
	boite248.add_child(ficelle248)
	await _images(3)
	_ok((portee_v192._lents as Array).has(ficelle248) and ficelle248.visibility_range_end <= 0.0, "un objet toujours sans forme après une minute attend dans la liste lente (%d objets)" % (portee_v192._lents as Array).size())
	await _rg_a_jour()
	_ok((portee_v192._lents as Array).has(ficelle248) and ficelle248.visibility_range_end <= 0.0, "revu sans forme, il y reste")
	var bm248b := BoxMesh.new()
	bm248b.size = Vector3(0.1, 0.1, 20.0)
	ficelle248.mesh = bm248b
	await _rg_a_jour()
	_ok(ficelle248.visibility_range_end > 900.0 and not (portee_v192._lents as Array).has(ficelle248), "sa forme venue (une ficelle de 20 m), il reçoit sa portée au passage suivant (%.0f m)" % ficelle248.visibility_range_end)
	# une lampe posée ailleurs après son arrivée est revue (3 s, 15 s, 60 s) : elle change de cas
	var tours248: int = 0
	while tours248 < 40 and not (posee248.distance_fade_enabled and not montee248.distance_fade_enabled):
		tours248 += 1
		await _att(0.5)
	_ok(posee248.distance_fade_enabled and absf(posee248.distance_fade_begin - 300.0) < 0.5 and not portee_v192.lampes_libres.has(posee248), "posée sous terre après coup, une lampe reçoit le fondu des lampes enfermées (%.0f m)" % posee248.distance_fade_begin)
	_ok(not montee248.distance_fade_enabled and portee_v192.lampes_libres.has(montee248), "remontée à l'air libre après coup, une lampe retrouve le réglage de l'auteur (sans fondu tant qu'il garde « allumées »)")
	# la veille prend les particules en charge : loin, elles ne sont plus calculées
	feu248.emitting = true
	boite248.global_position = depart248 + Vector3(0.0, 1.0, feu248.visibility_range_end + 80.0)
	await _att(1.6)
	_ok(not feu248.is_processing_internal(), "hors de sa portée, le feu n'est plus calculé")
	boite248.global_position = depart248 + Vector3(6.0, 1.0, 0.0)
	await _att(1.6)
	_ok(feu248.is_processing_internal(), "il reprend quand on revient")
	boite248.queue_free()
	await _images(2)

	# ------------------------------------------------------------------ sur Ysmara : les mêmes règles
	if planete_v222 != null:
		planete_v222.load_data({"lieu": "ysmara", "voyages": 1})
		await _att(8.0)
		if _ok(not planete_v222.sur_terre() and bool(planete_v222.construite), "sur Ysmara"):
			await _regles_du_monde248("Ysmara", false)
		planete_v222.load_data({"lieu": "terre", "voyages": 2})
		await _att(1.0)
		planete_v222.load_data({})
		await _att(0.5)
	place_player_v35(depart248, Vector3.FORWARD)
	await _att(0.5)
