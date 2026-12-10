## V265 : le mode testeur débloque les quêtes. « Toutes les quêtes disponibles » : une quête du carnet qui
## attendait la quête d'avant se propose, un habitant demande son service dès qu'on lui parle de lui ; ça se
## garde avec la partie, et ça s'éteint. « Finir un seul chapitre » (Les perles de l'Atlantide) : l'aventure
## est accomplie, le masque et les palmes sont dans le sac, les autres aventures n'ont pas bougé. « Tout
## finir » : toutes les quêtes du carnet, toutes les demandes d'habitants, toutes les grandes aventures, et
## sur Ysmara les quatre peuples, la Guilde des Sondeurs, la Glacière, Haute-Gelée ; les titres et les bonus ;
## l'état de fin dans les îles (le temple, le château du comte, l'Île Crayonnée, la Guilde de Montjoie) ;
## la partie est sauvegardée, rechargée, et l'on reste invincible ; sur Ysmara, le port est ouvert, le palais
## aussi, le Premier Palier fini ; l'anglais et l'espagnol des nouveaux textes.
const NOM := "80_quetes_testeur"
const Q265 := preload("res://scripts/testeur_quetes_v265.gd")
const Brain265 := preload("res://scripts/pnj/pnj_brain_v31.gd")
const Saves265 := preload("res://scripts/save_manager.gd")
const Langue265 := preload("res://scripts/langue_v104.gd")


func _jusqua265(cond: Callable, s: float) -> bool:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(s * 1000.0):
		if bool(cond.call()):
			return true
		await get_tree().physics_frame
	return bool(cond.call())


func _accomplies265() -> Array:
	var out: Array = []
	for e in journal_v56.listing()["accomplies"]:
		out.append(str(e["id"]))
	return out


func _memoire265(id: String) -> String:
	for n in npcs_v31:
		if is_instance_valid(n) and str(n.profile.get("id", "")) == id:
			return str(n.brain.memoire.get("quete", ""))
	var p: Variant = pending_pnj_v31.get(id, {})
	if p is Dictionary and (p as Dictionary).get("memoire", {}) is Dictionary:
		return str(((p as Dictionary)["memoire"] as Dictionary).get("quete", ""))
	return ""


func _serie() -> void:
	game_menu._load_or_create(2, true)
	await _att(1.5)
	# --- toutes les quêtes disponibles
	var q_apres: Dictionary = {}
	for q in journal_v56.QUETES:
		var si: Dictionary = q.get("si", {})
		if si.has("apres") and not bool(si.get("sans_offre", false)):
			q_apres = q
			break
	_ok(not q_apres.is_empty() and not journal_v56._can_offer(q_apres), "au départ, « %s » attend la quête d'avant" % str(q_apres.get("titre", "?")))
	var barnabe: Node = null
	for n in npcs_v31:
		if is_instance_valid(n) and str(n.profile.get("id", "")) == "barnabe":
			barnabe = n
	var cond: Dictionary = {"quete": "", "sujet_min": ["lui", 2]}
	var ctx: Dictionary = _npc_ctx_v31()
	_ok(barnabe != null and not barnabe.brain._ok(cond, ctx), "au départ, Barnabé ne demande ses coquillages qu'à qui le connaît")
	testeur_v78._pick("q_dispo")
	await _att(0.3)
	_ok(bool(journal_v56.tout_dispo) and Brain265.tout_dispo_v265, "le testeur rend toutes les quêtes disponibles")
	_ok(journal_v56._can_offer(q_apres), "« %s » se propose tout de suite" % str(q_apres.get("titre", "?")))
	_ok(barnabe != null and barnabe.brain._ok(cond, ctx), "Barnabé demande ses coquillages dès qu'on lui parle de lui")
	_ok(barnabe != null and not barnabe.brain._ok({"quete": "", "sujet_min": ["lui", 2], "humeur_min": 9.0}, ctx), "les autres conditions d'une réplique tiennent toujours")
	_ok(barnabe != null and not barnabe.brain._ok({"sujet_min": ["lui", 2]}, ctx), "une réplique ordinaire attend toujours qu'on se connaisse")
	_ok(_save_slot(2), "on sauvegarde")
	game_menu._load_or_create(2, false)
	await _att(1.5)
	_ok(bool(journal_v56.tout_dispo) and Brain265.tout_dispo_v265, "les quêtes restent disponibles dans la partie rechargée")
	testeur_v78._pick("q_dispo")
	await _att(0.3)
	_ok(not bool(journal_v56.tout_dispo) and not Brain265.tout_dispo_v265 and not journal_v56._can_offer(q_apres), "désactivé : les quêtes reviennent à la normale")
	# --- les chapitres du menu
	var ch: Array = testeur_v78._chapitres_v265()
	_ok(ch.size() == journal_v56.AVENTURES.size() + 11, "le menu propose %d chapitres (les %d aventures, le carnet, les habitants, les îles, Ysmara)" % [ch.size(), journal_v56.AVENTURES.size()])
	# --- un seul chapitre : les perles de l'Atlantide
	testeur_v78.invincible = true
	testeur_v78._pick("qok:atlantide")
	var ok_at: bool = await _jusqua265(func(): return _accomplies265().has("av_atlantide"), 20.0)
	_ok(ok_at, "un seul chapitre : « Les perles de l'Atlantide » est accomplie")
	_ok(inventory_v28.count("masque_plongee") > 0 and inventory_v28.count("palmes_atlante") > 0, "le masque et les palmes atlantes sont dans le sac")
	_ok(not _accomplies265().has("av_temple") and not _accomplies265().has("av_ciel"), "les autres aventures n'ont pas bougé")
	_ok(bool(testeur_v78.invincible), "on reste invincible après le rechargement")
	# --- tout finir
	testeur_v78._pick("qok:*")
	var ok_tout: bool = await _jusqua265(func(): return journal_v56.finished_count() == journal_v56.QUETES.size(), 30.0)
	await _att(1.0)
	_ok(ok_tout, "tout finir : les %d quêtes du carnet sont accomplies (%d)" % [journal_v56.QUETES.size(), journal_v56.finished_count()])
	var acc: Array = _accomplies265()
	var manque: Array = []
	for a in journal_v56.AVENTURES:
		if not acc.has("av_" + str(a["id"])):
			manque.append(str(a["id"]))
	_ok(manque.is_empty(), "toutes les grandes aventures sont accomplies (il manque : %s)" % ", ".join(manque))
	var en_cours: Array = []
	for e in journal_v56.listing()["en_cours"] + journal_v56.listing()["a_faire"]:
		en_cours.append(str(e["id"]))
	_ok(en_cours.is_empty(), "plus rien en cours ni à faire dans le carnet (%s)" % ", ".join(en_cours))
	var q: RefCounted = Q265.new(self)
	var pas_finies: Array = []
	for pid in q._fiches():
		if _memoire265(str(pid)) != "finie":
			pas_finies.append(str(pid))
	_ok(pas_finies.is_empty() and q._fiches().size() >= 20, "les %d demandes d'habitants sont accomplies (pas encore : %s)" % [q._fiches().size(), ", ".join(pas_finies)])
	_ok(journal_v56.titres.size() > 5 and int(journal_v56.bonus["coeur"]) > 0 and bool(journal_v56.flags.get("teleportation", false)), "les titres (%d), les bonus (+%d cœurs), la téléportation" % [journal_v56.titres.size(), int(journal_v56.bonus["coeur"])])
	_ok(bool(donjon_v35.state["naga"]) and int(donjon_v35.state["trappe_village"]) == 2, "le temple oublié : la trappe ouverte, la Naga vaincue")
	_ok(bool(sombreval_v121.state["herse"]) and bool(sombreval_v121.state["libere"]) and bool(sombreval_v121.castle.state["libres"]), "Sombreval : la herse levée, la ville libérée, les prisonniers aussi")
	_ok(bool(crayon_v99.state["fete"]) and (crayon_v99.state["pots"] as Dictionary).size() == 9, "l'Île Crayonnée a retrouvé ses neuf couleurs")
	_ok(montjoie_v71.guilde.rang_au_moins("S") and montjoie_v71.events.owns_house(), "Montjoie : rang S à la Guilde, la Chaumière des Glycines")
	_ok(int(nains_v46.helped_count()) >= 3, "Forgefer : %d nains aidés" % int(nains_v46.helped_count()))
	_ok(bool(testeur_v78.invincible), "on reste invincible")
	var t: Dictionary = planete_v222.trouvailles()
	var ys_manque: Array = []
	for k in ["lanternes_mycelia", "etincelles_pogo", "rouages_grouillebourg", "plaques_vertige", "yeux_anciens", "cercle_cratere", "secret_blobs",
			"palais_blobs", "passage_anciens", "plateau_roi", "pot_anciens", "port_nuages", "bulle_volante", "course_rebonds", "audience_roi"]:
		if int(t.get(k, 0)) <= 0:
			ys_manque.append(k)
	_ok(ys_manque.is_empty(), "Ysmara : les quatre peuples, les yeux, le palais, le pot, le port (il manque : %s)" % ", ".join(ys_manque))
	var d: Dictionary = Saves265.read_slot(2)
	_ok(str(((d.get("ysmara", {}) as Dictionary).get("blobs", {}) as Dictionary).get("pot", "")) == "fait", "la fin est écrite dans la sauvegarde")
	# --- sur Ysmara : le port, le palais, le Premier Palier, la Glacière
	d["ysmara"]["lieu"] = "ysmara"
	var a: Array = d["position"]
	Saves265.write_slot(2, Vector3(float(a[0]), float(a[1]), float(a[2])), float(d.get("yaw", 0.0)), float(d.get("play_seconds", 0.0)), d)
	game_menu._load_or_create(2, false)
	await _att(2.0)
	var bl: Node = planete_v222.blobs
	_ok(bl != null and bool(bl.port_ouvert) and str(bl.pot) == "fait" and bool(bl.palais_ouvert) and bool(bl.cercle_ouvert), "sur Ysmara : le Port des Nuages, le palais, le cercle sont ouverts")
	var gu: Node = planete_v222.eclats.guilde if planete_v222.eclats != null else null
	_ok(gu != null and gu.palier_ouvert() and bool(gu.palier.state["plaque"]) and bool(gu.palier.state["fini"]), "la Guilde des Sondeurs : le Premier Palier ouvert et fini")
	var cv: Node = planete_v222.givres.caves if planete_v222.givres != null else null
	_ok(cv != null and bool(cv.state["boss"]) and bool(cv.state["bonnet"]) and bool(planete_v222.givres.grille_ouverte), "la Glacière : la grille ouverte, le chef vaincu, le bonnet de Glagla")
	# --- les langues
	var neufs: Array = ["Les quêtes : toutes disponibles, tout finir", "Tout finir : toutes les quêtes du jeu", "Oui, finir",
		"Le carnet de quêtes (toutes les îles)", "Les demandes des habitants", "Ysmara : Haute-Gelée, le royaume des Blobs"]
	for c in Q265.APRES:
		neufs.append(str(c[1]))
	var sans: Array = []
	for code in ["en", "es"]:
		Langue265.choisir(code, false)
		await _att(0.2)
		for f in neufs:
			if Langue265.t(str(f)) == str(f):
				sans.append("%s : %s" % [code, str(f)])
	Langue265.choisir("fr", false)
	await _att(0.2)
	_ok(sans.is_empty(), "les nouveaux textes sont traduits (%s)" % ", ".join(sans))
	game_menu._load_or_create(3, true)
	await _att(1.0)
