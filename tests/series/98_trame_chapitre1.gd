## V283 : la grande histoire, chapitre 1 : « Les pannes de Port-Azur » (histoire/chapitre1_v283.gd et la garde du
## phare, histoire/garde_phare_v283.gd). Le prologue fini, la quête arrive toute seule ; douze réverbères du bord
## de mer sont éteints (le verre vide, l'autocollant) ; Anselme, le dernier réverbère, Lefort, Toni, Hortense ; le
## jour, la porte du phare est fermée ; le soir, Anselme nous fait monter à la galerie ; le ciel s'accélère
## jusqu'à vingt-deux heures ; huit Ramasseurs à toucher (E, le clic, la gâchette), qui tombent à l'eau ; le
## grand collecteur : une étincelle trop tôt ne fait rien, le bocal plein, elle le fait éclater ; les réverbères
## se rallument, le registre tombe sur la galerie ; Anselme le lit : le chapitre est accompli (titre, monocle).
## Puis : la galerie reste ouverte, la sauvegarde et le rechargement (en pleine enquête, et fini), le phare qui
## s'éteint (on recommence), la garde abandonnée, le mode testeur, une partie neuve.
const NOM := "98_trame_chapitre1"
const Q283 := "histoire_ch1"
const Langue283 := preload("res://scripts/langue_v104.gd")


func _jusqua283(cond: Callable, s: float) -> bool:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(s * 1000.0):
		if bool(cond.call()):
			return true
		await get_tree().physics_frame
	return bool(cond.call())


## Les réverbères volés dont la lumière est allumée, et ceux dont le verre est vide.
func _allumes283() -> int:
	var n: int = 0
	for l in histoire_v282.ch1._lampes:
		if l["lumiere"] != null and (l["lumiere"] as OmniLight3D).visible and (l["lumiere"] as OmniLight3D).light_energy > 0.1:
			n += 1
	return n


func _vides283() -> int:
	var n: int = 0
	for l in histoire_v282.ch1._lampes:
		if l["coque"] != null and is_instance_valid(l["coque"]) and l["auto"] != null and is_instance_valid(l["auto"]):
			n += 1
	return n


## Devant un habitant, face à lui.
func _devant283(n: Node3D) -> void:
	var f: Vector3 = n.global_basis.z
	f.y = 0.0
	f = f.normalized() if f.length() > 0.01 else Vector3.FORWARD
	place_player_v35(n.global_position + f * 1.6 + Vector3.UP * 0.3, -f)


## Un habitant de Port-Azur, tout de suite là où son agenda le veut à cette heure (sinon il y va à pied).
func _placer283(id: String) -> Node3D:
	var n: Node3D = journal_v56._npc(id)
	if n != null:
		n._start_slot(n._slot_now(), true)
	return n


## L'étape « parler » (ou « rendre ») avec cet habitant : le sujet du carnet, puis on ferme.
func _parler283(id: String) -> bool:
	var n: Node3D = _placer283(id)
	if n == null:
		return false
	_devant283(n)
	await _att(0.7)
	_devant283(n)
	await _att(0.3)
	_talk_v31(n)
	await _att(0.6)
	var e: int = int(journal_v56.step_of(Q283))
	_on_dialogue_choice_v31("q56:etape:" + Q283)
	await _att(0.7)
	var ok: bool = int(journal_v56.step_of(Q283)) > e or journal_v56.state(Q283) == "finie"
	_close_dialogue_v31()
	await _att(0.5)
	return ok


## Sur la galerie, tourné vers ce point.
func _viser283(q: Vector3) -> void:
	var port: Node = azur_v56.port
	var d: Vector3 = q - port.phare_pied
	d.y = 0.0
	var a: float = (port.phare_dir as Vector3).signed_angle_to(d.normalized(), Vector3.UP)
	var at: Vector3 = port.galerie(a, 2.2, 0.1)
	place_player_v35(at, q - at)


## Le prochain Ramasseur à portée (en train de guetter ou de boire).
func _cible283() -> Dictionary:
	for r in histoire_v282.ch1.garde.robots:
		if str(r["etat"]) in ["guette", "boit"] and is_instance_valid(r["n"]):
			return r
	return {}


func _serie() -> void:
	var H: Node = histoire_v282
	var C: Node = H.ch1 if H != null else null
	if not _ok(C != null and C.port != null and C.garde != null, "le chapitre 1, Port-Azur et la garde du phare sont là"):
		return
	var G: Node = C.garde
	var port: Node = C.port
	_ok(journal_v56.lieux.has("registre_lueurs"), "le carnet connaît l'endroit où tombera le registre")
	_ok(inventory_v28.ITEMS.has("registre_lueurs") and inventory_v28.make_model("registre_lueurs").get_child_count() >= 6, "le registre des collectes : un objet de quête, son modèle")
	temps_v56.frozen = true
	temps_v56.set_hour(23.0)
	await _att(1.0)
	C._appliquer()
	_ok(C._lampes.size() == 12 and _allumes283() == 12, "avant l'histoire, la nuit : les douze réverbères du bord de mer brillent (%d)" % _allumes283())
	# --- le chapitre commence tout seul, quand le prologue est fini
	journal_v56.states["histoire_prologue"] = {"etat": "finie", "etape": 4, "debut": 0.0, "fin": 0.0}
	H.load_data({"panne": true, "etincelle": true, "meche": true, "flambeaux": true, "dit_lyra": true, "dit_fin": true})
	await _att(1.0)
	_ok(journal_v56.state(Q283) == "", "démarrage coupé : le chapitre 1 n'a pas commencé")
	H.demarrage_auto = true
	H._session = 13.0
	var o1: bool = await _jusqua283(func(): return journal_v56.state(Q283) == "en_cours", 6.0)
	H.demarrage_auto = false
	_ok(o1, "le prologue fini, le chapitre commence tout seul : « Les pannes de Port-Azur »")
	var l283: Array = journal_v56.listing()["en_cours"]
	var e283: Dictionary = l283[0] if not l283.is_empty() else {}
	_ok(str(e283.get("id", "")) == Q283 and str(e283.get("sorte", "")) == "Grande histoire", "épinglé en tête des quêtes en cours")
	await _att(1.2)
	_ok(_allumes283() == 0 and _vides283() == 12, "les douze réverbères sont éteints : le verre vide, l'autocollant (%d allumés, %d vides)" % [_allumes283(), _vides283()])
	_ok(absf(float(port.phare_force) - C.FAIBLE) < 0.01, "le phare est affaibli (%.2f)" % float(port.phare_force))
	# (les lampes qui s'éteignent et se rallument avec le jour ne ramènent pas celles-là)
	temps_v56.set_hour(12.0)
	await _att(0.6)
	temps_v56.set_hour(20.0)
	await _att(1.2)
	_ok(_allumes283() == 0, "la nuit suivante aussi, elles restent éteintes")
	# --- Anselme
	var anselme: Node3D = journal_v56._npc("anselme")
	if not _ok(anselme != null, "Anselme est là"):
		return
	_placer283("anselme")
	await _att(0.6)
	_ok(anselme.global_position.distance_to(port.phare_pied) < 7.0 and absf(anselme.global_position.y - port.phare_pied.y) < 1.6, "le soir, il est au pied du phare, devant la porte (à %.1f m)" % anselme.global_position.distance_to(port.phare_pied))
	_ok(C._anselme_sujets(anselme).is_empty(), "il ne propose pas encore de monter")
	_ok(await _parler283("anselme"), "Anselme : « Depuis neuf nuits, il en manque »")
	# --- le dernier réverbère
	var cr283: Array = H.cibles("ch1_reverbere")
	_ok(cr283.size() == 1, "la carte montre le dernier réverbère éteint")
	var rv283: Vector3 = cr283[0]
	var pr283: Vector3 = rv283 + port._town_dir(0.0, -1.4)
	pr283.y = _height_at(pr283.x, pr283.z) + 0.3
	place_player_v35(pr283, port._town_dir(0.0, 1.0))
	await _att(0.8)
	_ok(donjon_v35.prompt(_player_pos_v27()).contains("examiner le réverbère"), "au bout du quai : « %s »" % donjon_v35.prompt(_player_pos_v27()))
	_interact_v28()
	var o2: bool = await _jusqua283(func(): return int(journal_v56.step_of(Q283)) == 2, 2.0)
	_ok(o2 and str(H.meche.derniere).begins_with("Vide"), "Mèche : « %s »" % str(H.meche.derniere))
	var o2b: bool = await _jusqua283(func(): return str(H.meche.derniere).contains("autocollant"), 5.0)
	_ok(o2b, "puis elle lit l'autocollant de « Lueurs & Cie »")
	# --- les témoins
	temps_v56.set_hour(15.0)
	await _att(2.0)
	_ok(await _parler283("lefort"), "le brigadier Lefort : « J'ai mis une étoile. Sur cinq. »")
	temps_v56.set_hour(11.0)
	await _att(2.0)
	_ok(await _parler283("toni"), "Toni : « Mes guirlandes ! »")
	temps_v56.set_hour(10.0)
	await _att(2.0)
	_ok(await _parler283("hortense"), "Hortense : « Vingt-deux heures. Pas vingt-deux heures une. »")
	_ok(int(journal_v56.step_of(Q283)) == 5, "le carnet : monter la garde au phare, le soir")
	# --- le jour, la porte est fermée
	var bas283: Vector3 = port.phare_pied + port.phare_dir * 3.7
	bas283.y = port.phare_pied.y + 0.9
	place_player_v35(bas283, -port.phare_dir)
	await _att(0.8)
	_ok(donjon_v35.prompt(_player_pos_v27()).contains("la porte du phare"), "devant la porte : « %s »" % donjon_v35.prompt(_player_pos_v27()))
	donjon_v35.interact(_player_pos_v27())
	await _att(0.5)
	_ok(not bool(C._fondu), "à dix heures du matin, elle est fermée à clé (« J'ouvre à dix-huit heures »)")
	# --- le soir : Anselme nous fait monter
	temps_v56.set_hour(20.6)
	await _att(1.0)
	_placer283("anselme")
	await _att(0.4)
	_devant283(anselme)
	await _att(0.5)
	_talk_v31(anselme)
	await _att(0.6)
	var sj283: Array = journal_v56.topics_for(anselme)
	var sj_ok: bool = false
	for s0 in sj283:
		if str(s0["id"]) == "q56:service:monter_phare":
			sj_ok = true
	_ok(sj_ok, "le soir, Anselme propose de monter à la galerie")
	temps_v56.frozen = false
	_on_dialogue_choice_v31("q56:service:monter_phare")
	await _att(0.6)
	_ok(bool(C._montee) and dialogue_v31.opened, "« Trois cent vingt marches. Ne les comptez pas, ça décourage. »")
	_on_dialogue_choice_v31("fermer")
	var o3: bool = await _jusqua283(func(): return G.sur_galerie() and not bool(C._fondu), 8.0)
	_ok(o3, "le dialogue fermé, un fondu, et nous voilà sur la galerie")
	await _att(1.0)
	var y283: float = _player_pos_v27().y - port.phare_pied.y
	_ok(absf(y283 - port.GALERIE_Y) < 0.4 and G.sur_galerie(3.2), "debout sur la galerie (%.2f m au-dessus du pied du phare)" % y283)
	# --- le ciel s'accélère jusqu'à vingt-deux heures
	var o4: bool = await _jusqua283(func(): return bool(C._vite), 12.0)
	_ok(o4 and bool(temps_v56.frozen), "on attend un peu… et le ciel s'accélère")
	var o5: bool = await _jusqua283(func(): return G.phase == "ramasseurs", 45.0)
	_ok(o5 and absf(float(temps_v56.hour) - 22.0) < 0.01 and bool(temps_v56.frozen), "vingt-deux heures pile : les Ramasseurs arrivent (l'heure est arrêtée : %.2f, « %s »)" % [float(temps_v56.hour), str(G.phase)])
	# --- les Ramasseurs
	var o6: bool = await _jusqua283(func(): return not _cible283().is_empty(), 25.0)
	_ok(o6, "un Ramasseur s'est placé autour de la lanterne")
	var plein0: float = float(G.force)
	await _jusqua283(func(): return float(G.force) < 0.985, 12.0)
	_ok(float(G.force) < plein0, "il boit la lumière du phare (%.2f)" % float(G.force))
	_ok(str(H.invite_v283()).contains("l'étincelle de Mèche") and str(H.invite_v283()).contains("Ramasseurs : 0 / 8"), "l'invite : « %s »" % str(H.invite_v283()))
	# (elle se traduit par morceaux : le pourcentage, le compte)
	var fr283: String = str(H.invite_v283())
	Langue283.choisir("en", false)
	var en283: String = Langue283.t(fr283)
	Langue283.choisir("fr", false)
	_ok(en283.contains("Wick's spark") and en283.contains("The lighthouse:") and en283.contains("Gatherers: 0 / 8"), "en anglais : « %s »" % en283)
	var ensemble: int = 0
	var clics: int = 0
	var t0_283: int = Time.get_ticks_msec()
	var vus: Dictionary = {}
	while G.phase == "ramasseurs" and Time.get_ticks_msec() - t0_283 < 150000:
		ensemble = maxi(ensemble, G.robots.size())
		var r283: Dictionary = _cible283()
		if r283.is_empty() or float(G._recharge) > 0.0:
			await _att(0.1)
			continue
		_viser283((r283["n"] as Node3D).global_position)
		await _images(3)
		if G.vise() == null:
			await _att(0.15)
			continue
		# une fois sur deux avec le clic, sinon E, et la gâchette pour finir
		if clics % 3 == 0:
			_interact_v28()
		elif clics % 3 == 1:
			hero_v28.attack()
		else:
			H.vr_tick(0.0)
			H.vr_tick(0.9)
		clics += 1
		vus[int(G.touches)] = true
		await _att(0.8)
	_ok(int(G.touches) == 8 and G.phase in ["entracte", "grand"], "les huit Ramasseurs sont tombés à l'eau (%d touchés, %d étincelles, %d à la fois au plus)" % [int(G.touches), clics, ensemble])
	_ok(ensemble <= 5, "jamais plus de trois à la fois autour du phare (et ceux qui tombent)")
	_ok(hero_v28.get("_lmb_down") == false, "le clic n'a pas armé un coup d'épée")
	# --- le grand collecteur
	var o7: bool = await _jusqua283(func(): return G.phase == "grand" and G.grand_etat == "boit", 30.0)
	_ok(o7 and G.grand != null, "le grand robot revient, avec un bocal familial")
	_viser283(G.grand.global_position)
	await _images(3)
	_ok(G.vise() is String, "on peut le viser")
	G._recharge = 0.0
	G.tirer()
	await _att(1.2)
	_ok(G.phase == "grand" and float(G._solide_t) > 0.0, "trop tôt : l'étincelle rebondit sur le bocal")
	var o8: bool = await _jusqua283(func(): return G.grand_etat == "plein", 25.0)
	_ok(o8 and float(G.remplissage) >= 1.0, "son bocal est plein : il clignote")
	_viser283(G.grand.global_position)
	await _images(3)
	G._recharge = 0.0
	G.tirer()
	var o9: bool = await _jusqua283(func(): return G.phase in ["eclat", "fini"], 3.0)
	_ok(o9, "une étincelle : le bocal éclate")
	_ok(G.lampes.size() == 12, "les douze lumières rentrent chez elles")
	var o10: bool = await _jusqua283(func(): return bool(H.etat["c1_garde"]), 5.0)
	_ok(o10, "le registre du robot tombe sur la galerie")
	var o11: bool = await _jusqua283(func(): return int(journal_v56.step_of(Q283)) == 6, 2.0)
	_ok(o11, "le carnet : « Ramasser le registre du robot »")
	var o12: bool = await _jusqua283(func(): return _allumes283() == 12, 12.0)
	_ok(o12 and _vides283() == 0, "les douze réverbères sont rallumés, un par un (%d)" % _allumes283())
	var o13: bool = await _jusqua283(func(): return G.phase == "", 12.0)
	_ok(o13 and G.robots.is_empty() and G.grand == null, "la garde est finie, plus un robot en l'air")
	await _att(0.8)
	_ok(absf(float(port.phare_force) - C.FORT) < 0.01, "le phare porte plus loin qu'avant (%.2f)" % float(port.phare_force))
	_ok(not bool(temps_v56.frozen), "l'heure repart")
	temps_v56.frozen = true
	# --- le registre
	var pk283: int = -1
	for i in range(inventory_v28.pickups.size()):
		if str(inventory_v28.pickups[i]["uid"]) == "q56_histoire_ch1_registre_lueurs":
			pk283 = i
	if _ok(pk283 >= 0, "le registre est posé sur la galerie"):
		var pp283: Vector3 = inventory_v28.pickups[pk283]["pos"]
		_ok(absf(pp283.y - port.phare_pied.y - port.GALERIE_Y) < 0.2 and Vector2(pp283.x - port.phare_pied.x, pp283.z - port.phare_pied.z).length() < 2.8, "…bien sur le plancher, à l'intérieur du garde-corps")
		_viser283(pp283)
		await _att(0.5)
		_ok(inventory_v28.nearest_pickup(_player_pos_v27()) >= 0, "à portée de main (E : ramasser)")
		for i2 in range(inventory_v28.pickups.size()):
			if str(inventory_v28.pickups[i2]["uid"]) == "q56_histoire_ch1_registre_lueurs":
				pk283 = i2
		_ok(inventory_v28.collect(pk283), "on ramasse le registre")
	var o14: bool = await _jusqua283(func(): return int(journal_v56.step_of(Q283)) == 7, 2.0)
	_ok(o14, "le carnet : « Montrer le registre à Anselme »")
	var o15: bool = await _jusqua283(func(): return str(H.meche.derniere).contains("C'est ELLES"), 14.0)
	_ok(o15, "Mèche lit : « Flammes de bambou : cinq. » C'est ELLES !")
	# --- redescendre
	place_player_v35(port.galerie(0.0, 2.3, 0.1), port.phare_dir)
	await _att(0.6)
	_ok(donjon_v35.prompt(_player_pos_v27()).contains("redescendre"), "à la trappe : « %s »" % donjon_v35.prompt(_player_pos_v27()))
	donjon_v35.interact(_player_pos_v27())
	var o16: bool = await _jusqua283(func(): return not bool(C._fondu) and _player_pos_v27().y < port.phare_pied.y + 4.0, 6.0)
	await _att(0.6)
	_ok(o16 and _player_pos_v27().distance_to(port.phare_pied) < 8.0, "nous revoilà au pied du phare")
	# --- Anselme lit le registre
	temps_v56.set_hour(22.4)
	await _att(0.6)
	_ok(await _parler283("anselme") and journal_v56.state(Q283) == "finie", "Anselme lit le registre : le chapitre 1 est accompli")
	_ok(journal_v56.titres.has("Veilleur de Port-Azur") and bool(journal_v56.flags.get("c1_fini", false)), "le titre « Veilleur de Port-Azur »")
	_ok(int(inventory_v28.count("registre_lueurs")) == 1, "on garde le registre (il servira)")
	var o17: bool = await _jusqua283(func(): return bool(H.etat["dit_c1"]), 8.0)
	_ok(o17 and float(H.meche.portee) > 1.4 and str(H.meche.derniere).contains("MONOCLE"), "Mèche a son monocle : elle éclaire plus loin")
	var rc283: String = ""
	for a2 in journal_v56.listing()["accomplies"]:
		if str(a2["id"]) == Q283:
			rc283 = str(a2["texte"])
	_ok(rc283.contains("Entrepôt 9") and rc283.contains("Grand Cristal d'Atlantide") and rc283.contains("prochaine version"), "le résumé de l'histoire, et « la suite arrive »")
	# --- après : on peut remonter, plus personne ne vient
	_ok(not C._anselme_sujets(anselme).is_empty(), "Anselme propose toujours de monter")
	C.monter()
	var o18: bool = await _jusqua283(func(): return G.sur_galerie() and not bool(C._fondu), 8.0)
	await _att(5.0)
	_ok(o18 and G.phase == "" and not bool(C._vite), "sur la galerie, la nuit : le calme (aucun robot)")
	C.descendre()
	await _jusqua283(func(): return not bool(C._fondu), 6.0)
	# --- la sauvegarde et le rechargement
	_ok(_save_slot(1), "la partie est sauvegardée")
	_start_save_slot(1, false)
	await _att(3.0)
	_ok(H.meche != null and is_instance_valid(H.meche) and float(H.meche.portee) > 1.4 and bool(H.etat["dit_c1"]), "rechargée : Mèche a gardé son monocle")
	temps_v56.frozen = true
	temps_v56.set_hour(23.0)
	await _att(1.2)
	_ok(_vides283() == 0 and _allumes283() == 12, "et les réverbères brillent")
	# --- le mode testeur : la garde tout de suite ; le phare qui s'éteint : on recommence
	temps_v56.frozen = false
	testeur_v78.open_menu()
	await _att(0.3)
	testeur_v78._pick("quetes")
	testeur_v78._pick("histoire283")
	await _att(0.3)
	testeur_v78._pick("hi:garde")
	var o19: bool = await _jusqua283(func(): return G.sur_galerie() and not bool(C._fondu), 10.0)
	_ok(o19 and int(journal_v56.step_of(Q283)) == 5 and int(inventory_v28.count("registre_lueurs")) == 0, "le mode testeur : la garde du phare, tout de suite")
	await _att(1.0)
	_ok(_vides283() == 12 and float(H.meche.portee) < 1.1, "les réverbères sont de nouveau vides, Mèche n'a pas encore son monocle")
	var o20: bool = await _jusqua283(func(): return G.phase == "ramasseurs", 45.0)
	_ok(o20, "les Ramasseurs reviennent")
	await _jusqua283(func(): return not _cible283().is_empty(), 25.0)
	G.force = 0.03
	var o21: bool = await _jusqua283(func(): return G.phase == "rate", 20.0)
	_ok(o21, "personne ne tire : le phare s'éteint")
	var o22: bool = await _jusqua283(func(): return G.phase == "ramasseurs" and int(G.essais) == 1, 9.0)
	_ok(o22 and float(G.force) > 0.95 and int(G.touches) == 0, "la lampe de secours : on recommence (deuxième essai)")
	# --- partir : tout s'arrête
	C.descendre()
	var o23: bool = await _jusqua283(func(): return G.phase == "" and not bool(C._fondu), 8.0)
	await _att(0.8)
	_ok(o23 and G.robots.is_empty() and not bool(temps_v56.frozen), "redescendu : la garde s'arrête, l'heure repart, on pourra revenir")
	_ok(not H.vr_tick(0.9) and not H.capte_tir() and H.invite_v283() == "", "en bas, E, le clic et la gâchette servent comme d'habitude")
	# --- une partie rechargée en pleine enquête
	_ok(_save_slot(1), "sauvegardée en pleine enquête")
	_start_save_slot(1, false)
	await _att(3.0)
	temps_v56.set_hour(23.0)
	await _att(1.2)
	_ok(int(journal_v56.step_of(Q283)) == 5 and _allumes283() == 0 and _vides283() == 12, "rechargée : l'enquête continue, les réverbères sont éteints")
	# --- une partie neuve : tout est remis
	journal_v56.load_data({})
	H.load_data({})
	await _att(1.2)
	_ok(H.meche == null and _vides283() == 0 and _allumes283() == 12 and absf(float(port.phare_force) - 1.0) < 0.01, "une partie neuve : les réverbères et le phare comme avant, ni Mèche ni robot")
	temps_v56.frozen = false
