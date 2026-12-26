## V282 : la grande histoire, « Le Fil des Lumières » : le prologue (histoire_v282.gd, histoire/meche_v282.gd,
## histoire/collecteur_v282.gd). La quête arrive toute seule (coupée pendant les séries : on la rallume), épinglée
## en tête du carnet ; le jour, rien à la teuf ; la nuit, près de la piste : le robot arrive, aspire les quatre
## projecteurs, la piste, les guirlandes, les flambeaux ; la musique ralentit et se tait ; une flamme lui échappe
## (Mèche) ; la poursuite le long de la plage (on le rejoint de point en point) ; au bout, l'étincelle : les
## lumières de la sono rentrent, la musique repart, les flambeaux restent éteints, l'étiquette tombe dans le
## sable et le robot s'enfuit ; on la ramasse ; Lyra la lit : le prologue est accompli (titre, on garde
## l'étiquette). Puis : la sauvegarde et le rechargement (Mèche, les flambeaux), une partie reprise en pleine
## poursuite, un prologue fini d'un coup (le mode testeur), une partie neuve (tout est remis).
const NOM := "98_trame_prologue"


func _jusqua282(cond: Callable, s: float) -> bool:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(s * 1000.0):
		if bool(cond.call()):
			return true
		await get_tree().physics_frame
	return bool(cond.call())


## Les flammes des flambeaux de la teuf qu'on voit encore.
func _flammes_vues282() -> int:
	var n: int = 0
	var fm: Material = teuf_v57.decor_v163.flamme_mat
	for c in teuf_v57.decor_v163.get_children():
		if c is MeshInstance3D and (c as MeshInstance3D).material_override == fm and (c as Node3D).visible:
			n += 1
	return n


func _projecteurs_allumes282() -> int:
	var n: int = 0
	for l in teuf_v57.lights:
		if (l as OmniLight3D).light_energy > 0.01:
			n += 1
	return n


func _serie() -> void:
	var H: Node = histoire_v282
	if not _ok(H != null and teuf_v57 != null, "la grande histoire et la teuf sont là"):
		return
	var Q: String = "histoire_prologue"
	_ok(journal_v56.state(Q) == "", "une partie de test : le prologue n'a pas commencé tout seul (démarrage coupé)")
	_ok(journal_v56.lieux.has("etiquette_lueurs"), "le carnet connaît l'endroit où tombera l'étiquette")
	# --- le démarrage tout seul
	H.demarrage_auto = true
	H._session = 13.0
	var ok1_282: bool = await _jusqua282(func(): return journal_v56.state(Q) == "en_cours", 3.0)
	_ok(ok1_282, "le prologue commence tout seul : « La nuit où la teuf s'est éteinte »")
	H.demarrage_auto = false                          # (le chapitre 1, qui suit, a sa série : 98_trame_chapitre1)
	var l282: Array = journal_v56.listing()["en_cours"]
	var e282: Dictionary = l282[0] if not l282.is_empty() else {}
	_ok(str(e282.get("id", "")) == Q and str(e282.get("sorte", "")) == "Grande histoire" and str(e282.get("qui", "")) == "Le Fil des Lumières", "épinglée en tête des quêtes en cours (sorte « Grande histoire », « Le Fil des Lumières »)")
	_ok(str(e282.get("texte", "")).begins_with("Ce soir, DJ Mistral"), "son résumé : la teuf de ce soir")
	# --- le jour : rien à la teuf
	temps_v56.frozen = true
	temps_v56.set_hour(11.0)
	place_player_v35(Vector3(0.0, _height_at(0.0, 44.0) + 0.3, 44.0), Vector3(0, 0, 1))
	await _att(2.0)
	_ok(H.phase == "" and int(journal_v56.step_of(Q)) == 0, "le jour, à la teuf : la soirée n'a pas commencé")
	var c0_282: Array = H.cibles("prologue_teuf")
	_ok(c0_282.size() == 1 and Vector2((c0_282[0] as Vector3).x - 2.0, (c0_282[0] as Vector3).z - 51.5).length() < 1.0, "la carte montre la piste de danse")
	# --- la nuit : la panne
	temps_v56.set_hour(22.0)
	await _att(1.0)
	_ok(_projecteurs_allumes282() == 4 and teuf_v57.music.playing and _flammes_vues282() >= 10, "la nuit, la teuf bat son plein (4 projecteurs, la musique, les flambeaux)")
	var ok2_282: bool = await _jusqua282(func(): return H.phase == "scene", 3.0)
	_ok(ok2_282 and H.robot != null, "près de la piste, les lampes allumées : la scène de la panne commence, le robot arrive")
	await _jusqua282(func(): return int(teuf_v57.eteints_v282) >= 4, 12.0)
	await _att(1.3)
	_ok(_projecteurs_allumes282() == 0, "les quatre projecteurs aspirés un à un")
	_ok(H.robot != null and int(H.robot.nb_lumieres()) >= 4, "leurs lumières tournent dans le bocal (%d)" % (int(H.robot.nb_lumieres()) if H.robot != null else -1))
	await _jusqua282(func(): return bool(teuf_v57.silence_v282), 6.0)
	await _att(0.6)
	_ok(not teuf_v57.music.playing, "la musique a ralenti puis s'est tue")
	_ok(float(teuf_v57.decor_v163.ampoules_mat.emission_energy_multiplier) < 0.01 and teuf_v57.floor_light.light_energy < 0.01, "les guirlandes et la lumière de la piste sont éteintes")
	await _att(1.5)
	_ok(_flammes_vues282() == 0, "les flammes des six flambeaux ont disparu")
	_ok(H.meche != null and is_instance_valid(H.meche), "une petite flamme a échappé au robot : Mèche")
	var stupeur282: int = 0
	for n in teuf_v57.dancers:
		if is_instance_valid(n) and str(n.current_anim) == "v28/idle":
			stupeur282 += 1
	_ok(bool(teuf_v57.stupeur_v282), "sans musique, les teufeurs ne dansent plus : ils regardent le robot (%d sur %d ont pris la pose)" % [stupeur282, teuf_v57.dancers.size()])
	var ok3_282: bool = await _jusqua282(func(): return H.phase == "poursuite", 10.0)
	_ok(ok3_282 and bool(H.etat["meche"]), "la poursuite commence, Mèche nous suit")
	var ok4_282: bool = await _jusqua282(func(): return int(journal_v56.step_of(Q)) == 1, 2.0)
	_ok(ok4_282, "le carnet : « Suivre le robot voleur de lumières »")
	_ok(H.meche.mode == "suit" and str(H.meche.derniere).begins_with("Vite"), "Mèche : « Vite ! Suis-le ! »")
	var cr282: Array = H.cibles("prologue_robot")
	_ok(cr282.size() == 1 and (cr282[0] as Vector3).distance_to(H.robot.global_position) < 0.5, "la carte montre le robot")
	# --- la poursuite : resté loin, on voit le robot nous attendre au premier point ; puis on le rejoint
	await _att(7.0)
	_ok(H.robot.arrive() and int(H._route_i) == 1 and H.phase == "poursuite", "resté en arrière, le robot nous attend au-dessus de la plage")
	var pas282: int = 0
	var t0_282: int = Time.get_ticks_msec()
	var deja282: Vector3 = Vector3.INF
	while H.phase == "poursuite" and Time.get_ticks_msec() - t0_282 < 120000:
		await _att(0.25)
		if H.robot == null or not H.robot.arrive():
			continue
		var rp282: Vector3 = H.robot.global_position
		if deja282 != Vector3.INF and deja282.distance_to(rp282) < 1.0:
			continue
		deja282 = rp282
		var vers282: Vector2 = Vector2(rp282.x, rp282.z - 4.0).normalized()
		var at282 := Vector2(rp282.x, rp282.z) - vers282 * 5.0
		place_player_v35(Vector3(at282.x, _height_at(at282.x, at282.y) + 0.3, at282.y), Vector3(vers282.x, 0, vers282.y))
		pas282 += 1
	_ok(pas282 >= 2, "on le rejoint de point en point le long de la plage (%d fois)" % pas282)
	_ok(H.phase in ["etincelle", "fuite"], "au bout de la plage : l'étincelle de Mèche (%s)" % H.phase)
	var ok5_282: bool = await _jusqua282(func(): return bool(H.etat["etincelle"]), 12.0)
	_ok(ok5_282, "le robot hoquette, l'étiquette tombe dans le sable")
	var ok6_282: bool = await _jusqua282(func(): return int(journal_v56.step_of(Q)) == 2, 2.0)
	_ok(ok6_282, "le carnet : « Ramasser ce que le robot a laissé tomber »")
	var pk282: int = -1
	for i in range(inventory_v28.pickups.size()):
		if str(inventory_v28.pickups[i]["uid"]) == "q56_histoire_prologue_etiquette_lueurs":
			pk282 = i
	_ok(pk282 >= 0, "l'étiquette est posée dans le sable, à ramasser")
	await _att(3.5)
	_ok(int(teuf_v57.eteints_v282) == 0 and not bool(teuf_v57.silence_v282) and teuf_v57.music.playing, "les lumières de la sono sont rentrées chez elles, la musique repart")
	_ok(float(teuf_v57.decor_v163.ampoules_mat.emission_energy_multiplier) > 1.0, "les guirlandes se rallument")
	_ok(_flammes_vues282() == 0 and bool(H.etat["flambeaux"]), "mais les flambeaux restent éteints (leurs flammes sont dans le bocal)")
	var ok7_282: bool = await _jusqua282(func(): return H.robot == null, 45.0)
	_ok(ok7_282, "le robot s'est enfui vers le sud-est")
	# --- l'étiquette
	var et282: Vector3 = journal_v56.lieux["etiquette_lueurs"]
	place_player_v35(et282 + Vector3(-1.0, 0.3, 0.0), Vector3(1, 0, 0))
	await _att(0.5)
	pk282 = -1
	for i2 in range(inventory_v28.pickups.size()):
		if str(inventory_v28.pickups[i2]["uid"]) == "q56_histoire_prologue_etiquette_lueurs":
			pk282 = i2
	_ok(pk282 >= 0 and inventory_v28.collect(pk282), "on ramasse l'étiquette")
	var ok8_282: bool = await _jusqua282(func(): return int(journal_v56.step_of(Q)) == 3, 2.0)
	_ok(ok8_282 and int(inventory_v28.count("etiquette_lueurs")) == 1, "elle est dans le sac ; le carnet : « Montrer l'étiquette à Lyra »")
	await _att(1.2)
	_ok(str(H.meche.derniere).contains("Lyra"), "Mèche pense à Lyra : « %s »" % str(H.meche.derniere).left(60))
	# --- Lyra
	var ly282: Node3D = elfes_v41.lyra if elfes_v41 != null else null
	if _ok(ly282 != null, "Lyra est là"):
		var f282: Vector3 = ly282.global_basis.z
		f282.y = 0.0
		f282 = f282.normalized() if f282.length() > 0.01 else Vector3.FORWARD
		place_player_v35(ly282.global_position + f282 * 1.6 + Vector3.UP * 0.3, -f282)
		await _att(0.6)
		_talk_v31(ly282)
		await _att(0.5)
		_on_dialogue_choice_v31("q56:etape:" + Q)
		await _att(0.6)
		_ok(journal_v56.state(Q) == "finie", "Lyra lit l'étiquette : le prologue est accompli")
		_ok(journal_v56.titres.has("Ami de Mèche"), "le titre « Ami de Mèche »")
		_ok(int(inventory_v28.count("etiquette_lueurs")) == 1, "on garde l'étiquette (elle servira)")
		_close_dialogue_v31()
		await _att(1.2)
	var fin282: Array = journal_v56.listing()["accomplies"]
	var rc282: String = ""
	for e2 in fin282:
		if str(e2["id"]) == Q:
			rc282 = str(e2["texte"])
	_ok(rc282.contains("Lyra a lu l'étiquette") and rc282.contains("Port-Azur, et son phare"), "le résumé de l'histoire jusqu'ici, et la suite : Port-Azur, et son phare")
	_ok(bool(H.etat["dit_fin"]) and str(H.meche.derniere).begins_with("Port-Azur"), "Mèche : « Port-Azur ! Le phare ! »")
	# --- la sauvegarde et le rechargement
	_ok(_save_slot(1), "la partie est sauvegardée")
	_start_save_slot(1, false)
	await _att(2.5)
	_ok(H.meche != null and is_instance_valid(H.meche) and bool(H.etat["flambeaux"]), "rechargée : Mèche est là, les flambeaux toujours éteints")
	_ok(_flammes_vues282() == 0, "on ne voit toujours aucune flamme aux flambeaux")
	# --- une partie reprise en pleine poursuite
	H.load_data({"panne": true, "meche": true})
	await _att(1.0)
	_ok(H.phase == "poursuite" and H.robot != null and int(H.robot.nb_lumieres()) >= 9, "une partie reprise en pleine poursuite : le robot attend au-dessus de la piste, son bocal plein")
	_ok(int(teuf_v57.eteints_v282) == 4 and bool(teuf_v57.silence_v282) and _flammes_vues282() == 0, "…et la teuf est dans le noir, sans musique")
	# --- un prologue fini d'un coup (le mode testeur) : Mèche et les flambeaux éteints quand même
	H.load_data({})
	await _att(1.2)
	_ok(H.robot == null and H.meche != null and bool(H.etat["meche"]) and bool(H.etat["flambeaux"]), "un prologue fini sans être joué : Mèche est là quand même, les flambeaux éteints")
	# --- une partie neuve : tout est remis
	H.demarrage_auto = false
	journal_v56.load_data({})
	H.load_data({})
	await _att(1.2)
	_ok(H.meche == null and H.robot == null and H.phase == "" and not bool(H.etat["flambeaux"]), "une partie neuve : ni Mèche ni robot")
	_ok(_flammes_vues282() >= 10 and int(teuf_v57.eteints_v282) == 0 and not bool(teuf_v57.silence_v282), "…et la teuf retrouve ses flambeaux et sa musique")
	temps_v56.frozen = false
