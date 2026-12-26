extends Node
## (diagnostic VR, V218) La sonde qui écoute. Elle ne touche à RIEN : aucun réglage (ni de l'image, ni du
## moteur), aucun objet du jeu, aucune pause ; elle ne fait que lire des compteurs. Une ligne par seconde
## pendant 40 minutes :
##   - les images par seconde et la pire image de la seconde ;
##   - le TRAVAIL du cœur principal du processeur par image (le pas de physique + le pas de calculs, sans
##     l'attente du casque) : la moyenne et le pire de la seconde ; le casque laisse 13,9 ms par image ;
##   - combien d'objets la carte graphique dessine ;
##   - où en est la veille (V218) : les habitants au ralenti, les particules arrêtées ou ralenties.
## V239 (demandé par l'auteur) : le temps de la CARTE GRAPHIQUE par image (les deux yeux), et celui du processeur
## pour préparer ce rendu, comparés au temps qu'accorde le casque (13,9 ms à 72 Hz). Pour cela, la sonde allume
## la mesure du temps de rendu (des horloges posées dans le travail de la carte) : une MESURE, pas un réglage de
## l'image, rien d'autre ne change. Elle la lit une fois par seconde (lire le rendu fait attendre le jeu un
## instant : une fois par seconde, pas à chaque image). Le verdict de la seconde : « la carte freine » quand
## elle dépasse le temps du casque. tests/outils/lire_ecoute.py fait le bilan d'une séance.
## V240 (la chasse aux à-coups) : chaque image en retard (plus d'une fois et demie le temps du casque) a sa
## ligne « ACCOUP » : sa durée, le travail du processeur pour cette image (calculs, physique), les tâches
## lourdes qui tournaient (les chronos de pcvr/scripts/lourd_v240.gd), l'endroit. Et les grands moments
## (« MOMENT » : notre monde qui s'endort ou se réveille, avec leur durée). Toujours rien de changé.

const DUREE_MS := 2400000

var _t := 0.0
var _t0 := 0
var _n := 0
var _pire := 0.0
var _t_phys := -1
var _t_proc := -1
var _t_fin := -1
var _images := 0
var _travail := 0.0
var _travail_pire := 0.0
var _physique := 0.0
var _physique_pire := 0.0
var _pas := 0
var _vp_rid: RID
var _budget := 1000.0 / 72.0
var _der_calculs := 0.0
var _der_physique := 0.0
var _der_image := 0
var _accoups := 0
var _accoups_tus := 0
var _lourd: Script = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# appelée la dernière : son appel différé marque la fin du travail de l'image
	process_priority = 1000000
	_t0 = Time.get_ticks_msec()
	get_tree().physics_frame.connect(_un_pas)
	get_tree().process_frame.connect(_debut_calculs)
	_vp_rid = get_tree().root.get_viewport_rid()
	if ResourceLoader.exists("res://scripts/lourd_v240.gd"):
		_lourd = load("res://scripts/lourd_v240.gd")
	RenderingServer.viewport_set_measure_render_time(_vp_rid, true)
	print("ECOUTE sonde prête (elle ne change rien) ; %d cœurs ; préparation de l'image sur un second cœur : %s" % [
		OS.get_processor_count(), str(not RenderingServer.is_on_render_thread())])


func _un_pas() -> void:
	_clore()
	_pas += 1
	if _t_phys < 0:
		_t_phys = Time.get_ticks_usec()


func _debut_calculs() -> void:
	if _t_proc >= 0:
		_clore()
	_t_proc = Time.get_ticks_usec()


func _fin_calculs() -> void:
	_t_fin = Time.get_ticks_usec()


func _clore() -> void:
	if _t_proc < 0 or _t_fin < 0:
		return
	var calculs: float = float(_t_fin - _t_proc) / 1000.0
	var physique: float = float(_t_proc - _t_phys) / 1000.0 if _t_phys >= 0 else 0.0
	_t_phys = -1
	_t_proc = -1
	_t_fin = -1
	_images += 1
	_travail += calculs + physique
	_travail_pire = maxf(_travail_pire, calculs + physique)
	_physique += physique
	_physique_pire = maxf(_physique_pire, physique)
	_der_calculs = calculs
	_der_physique = physique
	_der_image = Engine.get_process_frames() - 1


## V240 : une image en retard. Le travail du processeur qu'on connaît est celui de l'image qui vient de finir.
func _accoup(ms: float) -> void:
	_accoups += 1
	if _accoups > 4:
		_accoups_tus += 1
		return
	var travail: float = _der_calculs + _der_physique
	var cause: String = "le processeur" if travail > _budget else ("la physique" if _der_physique > _budget * 0.5 else "ni les calculs ni la physique (carte, casque ou chargement)")
	var taches: String = ""
	if _lourd != null:
		taches = str(_lourd.call("de_l_image", _der_image))
	var cam: Camera3D = get_tree().root.get_camera_3d()
	var pos: Vector3 = cam.global_position if cam != null else Vector3.ZERO
	print("ACCOUP %d s : image de %.1f ms ; calculs %.1f ms, physique %.1f ms ; cause : %s ; tâches lourdes : %s ; pos (%d, %d, %d)" % [
		(Time.get_ticks_msec() - _t0) / 1000, ms, _der_calculs, _der_physique, cause, taches if taches != "" else "aucune",
		int(pos.x), int(pos.y), int(pos.z)])


func _process(delta: float) -> void:
	_fin_calculs.call_deferred()
	_t += delta
	_n += 1
	_pire = maxf(_pire, delta)
	if delta * 1000.0 > _budget * 1.5:
		_accoup(delta * 1000.0)
	if _t < 1.0:
		return
	var cam: Camera3D = get_tree().root.get_camera_3d()
	var pos: Vector3 = cam.global_position if cam != null else Vector3.ZERO
	var veille: String = ""
	var jeu: Node = get_tree().current_scene
	if jeu != null and jeu.get("veille_v218") != null:
		var v: Node = jeu.get("veille_v218")
		var total: int = (jeu.get("npcs_v31") as Array).size() if jeu.get("npcs_v31") is Array else 0
		veille = " ; veille : %d habitants au ralenti sur %d, particules %d arrêtées et %d ralenties, %d décors endormis" % [
			(v.get("lents") as Dictionary).size(), total, int(v.get("grains_arretes")), int(v.get("grains_ralentis")), int(v.get("decors_endormis"))]
	# (la mémoire : celle du jeu, celle de la carte graphique, ce qui reste libre sur le PC — on ne fait que lire)
	var mi: Dictionary = OS.get_memory_info()
	# (le temps que le processeur passe à préparer l'image pour la carte graphique : lu, rien de plus)
	veille += " ; préparation de l'image %.1f ms" % RenderingServer.get_frame_setup_time_cpu()
	# (les réglages en service : lus, rien de plus)
	var vp: Viewport = get_viewport()
	var occ: Variant = jeu.get("occlusion_v232") if jeu != null else null
	var flu: Variant = jeu.get("fluidite_v199") if jeu != null else null
	veille += " ; lissage x%d, relief qui cache %s (%s), fluidité %s" % [[1, 2, 4, 8][clampi(vp.msaa_3d, 0, 3)],
		"oui" if vp.use_occlusion_culling else "non", "prêt" if occ != null and bool(occ.get("pret")) else "pas prêt",
		str(flu.nom_mode()) if flu != null and flu.has_method("nom_mode") else "?"]
	veille += " ; mémoire : jeu %d Mo, carte graphique %d Mo, PC %d Go libres sur %d" % [
		int(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0), int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0),
		int(float(mi.get("available", 0)) / 1073741824.0), int(float(mi.get("physical", 0)) / 1073741824.0)]
	# V239 : la carte graphique (lu une fois par seconde)
	var xr: XRInterface = XRServer.primary_interface
	if xr != null and xr is OpenXRInterface and float((xr as OpenXRInterface).display_refresh_rate) > 30.0:
		_budget = 1000.0 / float((xr as OpenXRInterface).display_refresh_rate)
	var g_ms: float = RenderingServer.viewport_get_measured_render_time_gpu(_vp_rid)
	var c_ms: float = RenderingServer.viewport_get_measured_render_time_cpu(_vp_rid)
	# V281 : le casque simulé (« --casque-simule ») : les deux yeux sont dessinés à part ; on les ajoute
	var sim: Node = get_tree().root.find_child("Casque_simule_v281", true, false)
	if sim != null and sim.has_method("gpu_ms"):
		g_ms += float(sim.call("gpu_ms"))
		c_ms += float(sim.call("cpu_ms"))
	var verdict: String = "la carte freine" if g_ms > _budget * 0.92 else ("le processeur freine" if _travail / maxf(float(_images), 1.0) > _budget * 0.92 else "dans le temps")
	veille += " ; carte graphique %.1f ms, rendu préparé %.1f ms, budget %.1f ms : %s" % [g_ms, c_ms, _budget, verdict]
	var im: float = maxf(float(_images), 1.0)
	print("ECOUTE %d s : %d i/s (pire image %.1f ms) ; travail du cœur principal %.1f ms par image (pire %.1f), dont physique %.1f (pire %.1f), %d pas ; %d appels, %d objets, %d k triangles%s ; pos (%d, %d, %d)" % [
		(Time.get_ticks_msec() - _t0) / 1000, _n, _pire * 1000.0, _travail / im, _travail_pire, _physique / im, _physique_pire, _pas,
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000), veille, int(pos.x), int(pos.y), int(pos.z)])
	if _accoups_tus > 0:
		print("ACCOUP encore %d autres images en retard cette seconde" % _accoups_tus)
	_accoups = 0
	_accoups_tus = 0
	if _lourd != null:
		for m in (_lourd.call("prendre_evenements") as PackedStringArray):
			print("MOMENT %d s : %s" % [(Time.get_ticks_msec() - _t0) / 1000, m])
	_t = 0.0
	_n = 0
	_pire = 0.0
	_images = 0
	_travail = 0.0
	_travail_pire = 0.0
	_physique = 0.0
	_physique_pire = 0.0
	_pas = 0
	if Time.get_ticks_msec() - _t0 > DUREE_MS:
		queue_free()
