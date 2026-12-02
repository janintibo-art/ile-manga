## V237 : la Guilde des Sondeurs de Vertige (Ysmara) et la cordée du joueur. L'inscription chez Opale (l'épreuve :
## les cinq plaques) donne la carte de Sondeur et la Première Corde ; on recrute deux ou trois Sondeurs parmi
## les sept (trois au plus) ; ce sont de vrais Éclats (la crête, les éclats d'épaule, une arme de cristal) qui
## suivent, chacun son rôle (le bouclier, la soigneuse qui soigne, l'éclaireuse et son arc…) ; l'épreuve de
## cordée chez Maître Silex (le nid d'araignées de cristal, son fanion, les monstres qui sortent, la cordée qui se
## bat) ; la récompense et la Deuxième Corde ; renvoyer un Sondeur ; la sauvegarde ; le tableau des descentes ;
## évanoui sur Ysmara, on se réveille à Vertige ; de retour chez nous, la cordée attend à Vertige.
const NOM := "95_ysmara_guilde"


func _serie() -> void:
	var ys237: Node3D = planete_v222
	ys237.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	var ec237: Node3D = ys237.eclats
	_ok(ec237 != null and ec237.ville != null and ec237.ville.construite and ec237.guilde != null and ec237.cordee != null, "Vertige est construite, avec sa Guilde et la cordée")
	var v237: Node3D = ec237.ville
	var gu237: Node = ec237.guilde
	var co237: Node = ec237.cordee
	place_player_v35(v237.points["place_0"] + Vector3(0, 0.3, 0), Vector3.LEFT)
	await _att(2.5)
	_ok(ec237.habitants.size() == 15, "les quinze Éclats sont nés")
	var nid237: Vector3 = v237.nid
	var dn237: float = Vector2(nid237.x - v237.centre.x, nid237.z - v237.centre.z).length()
	_ok(dn237 > 100.0 and dn237 < 200.0 and not ys237.sol.dans_le_vide(nid237.x, nid237.z) and nid237.y > ys237.CENTRE.y + 0.4, "le nid d'araignées est dans les récifs, au sec, à %.0f m de la ville" % dn237)

	# --- avant l'inscription
	var opale237: Node3D = ec237.by_id["opale"]
	var silex237: Node3D = ec237.by_id["silex"]
	var onyx237: Node3D = ec237.by_id["onyx"]
	var ids237: Array = []
	for t237 in journal_v56.topics_for(opale237):
		ids237.append(str(t237["id"]))
	_ok(ids237.has("q56:service:sv237_inscrire"), "Opale propose l'inscription")
	var r237: Dictionary = journal_v56.choose(opale237, "q56:service:sv237_inscrire")
	_ok(not gu237.inscrit() and str(r237.get("texte", "")).contains("plaques"), "sans les cinq plaques : l'épreuve d'abord")
	r237 = journal_v56.choose(onyx237, "q56:service:sv237_viens")
	_ok(co237.active_ids().is_empty() and str(r237.get("texte", "")).contains("carte"), "sans carte de Sondeur, personne ne descend avec toi")
	_ok(journal_v56.topics_for(silex237).filter(func(t): return str(t["id"]).begins_with("q56:service:sv237_")).is_empty(), "Maître Silex attend qu'on soit inscrit")

	# --- l'inscription
	for i237 in range(5):
		ec237.ramasser(i237)
	await _images(2)
	r237 = journal_v56.choose(opale237, "q56:service:sv237_inscrire")
	_ok(gu237.inscrit() and inventory_v28.count("carte_sondeur") == 1 and gu237.corde() == "Première Corde", "les plaques rapportées : la carte de Sondeur, Première Corde")
	_ok(int(_trouvailles_v218().get("sondeur_inscrit", 0)) == 1, "les habitants le savent (leurs répliques changent)")

	# --- la cordée
	for id237 in ["onyx", "druse", "jais"]:
		r237 = journal_v56.choose(ec237.by_id[id237], "q56:service:sv237_viens")
	await _att(1.0)
	_ok(co237.active_ids().size() == 3, "trois Sondeurs dans la cordée (%s)" % str(co237.active_ids()))
	r237 = journal_v56.choose(ec237.by_id["grenat"], "q56:service:sv237_viens")
	_ok(co237.active_ids().size() == 3 and str(r237.get("texte", "")).contains("complète"), "un quatrième : la cordée est complète")
	var sans237: Array = []
	for id237b in co237.active_ids():
		var a237: Node3D = co237.get_ally(str(id237b))
		if a237 == null or a237.skel == null or a237.skel.find_child("Crete_eclat", true, false) == null or a237.skel.find_child("Eclats_epaule", true, false) == null:
			sans237.append(str(id237b))
	_ok(sans237.is_empty(), "ce sont de vrais Éclats : la crête, les éclats d'épaule (sans : %s)" % str(sans237))
	var armes237: int = 0
	for id237c in co237.active_ids():
		var a237c: Node3D = co237.get_ally(str(id237c))
		var n237: int = 0
		for b237 in a237c.skel.get_children():
			if b237 is BoneAttachment3D and (b237 as BoneAttachment3D).bone_name in ["RightHand", "LeftHand", "LeftForeArm"]:
				n237 += b237.get_child_count()
		if n237 > 0:
			armes237 += 1
	_ok(armes237 == 3, "chacun tient son arme de cristal (%d sur 3)" % armes237)
	_ok(not onyx237.visible or not onyx237.is_processing(), "l'habitant Onyx a quitté sa table (il est dans la cordée)")
	var druse237: Node3D = co237.get_ally("druse")
	var jais237: Node3D = co237.get_ally("jais")
	_ok(druse237._role() == "petronille" and jais237._role() == "archer" and co237.get_ally("onyx")._endurance_max() >= 12, "chacun son rôle : la soigneuse, l'éclaireuse, le bouclier")
	_ok(not druse237._clumsy(), "les Sondeurs ne trébuchent pas")
	_ok(not jais237.lines("repere").is_empty() and not druse237.lines("soin").is_empty() and not druse237.lines("vertige").is_empty(), "ils ont de quoi parler")

	# --- ils suivent
	var loin237: Vector3 = v237.points["allee_2"] + Vector3(0, 0.3, 0)
	place_player_v35(loin237, Vector3.LEFT)
	await _att(4.0)
	var pres237: int = 0
	for id237d in co237.active_ids():
		var a237d: Node3D = co237.get_ally(str(id237d))
		if a237d.global_position.distance_to(_pos()) < 6.0 and absf(a237d.global_position.y - ys237.hauteur(a237d.global_position.x, a237d.global_position.z)) < 0.8:
			pres237 += 1
	_ok(pres237 == 3, "la cordée suit, les pieds sur le sol d'Ysmara (%d sur 3 tout près)" % pres237)
	hero_v28.hp = hero_v28.HP_MAX - 3
	var t237: float = 0.0
	while t237 < 15.0 and int(hero_v28.hp) <= int(hero_v28.HP_MAX) - 3:
		await _att(0.5)
		t237 += 0.5
	_ok(int(hero_v28.hp) > int(hero_v28.HP_MAX) - 3, "blessé : Druse soigne (en %.1f s)" % t237)

	# --- l'épreuve de cordée
	var tops237: Array = []
	for t237b in journal_v56.topics_for(silex237):
		tops237.append(str(t237b["id"]))
	_ok(tops237.has("q56:service:sv237_epreuve"), "inscrit : Maître Silex propose l'épreuve de cordée")
	r237 = journal_v56.choose(silex237, "q56:service:sv237_epreuve")
	_ok(str(gu237.state["contrat"]) == "accepte" and str(r237.get("texte", "")).contains("nid") and gu237._fanion != null and gu237._fanion.visible, "l'épreuve acceptée : le nid, et son fanion rouge (« %s »)" % str(r237.get("texte", "")).left(60))
	_ok(gu237._fanion.global_position.distance_to(nid237) < 8.0, "le fanion est planté à côté du nid (à %.1f m ; fanion %s, nid %s)" % [gu237._fanion.global_position.distance_to(nid237), str(gu237._fanion.global_position), str(nid237)])
	place_player_v35(v237.points["place_0"] + Vector3(0, 0.3, 0), Vector3.LEFT)
	await _att(0.5)
	gu237.lire_tableau()
	place_player_v35(nid237 + Vector3(-12.0, 0.4, 0.0), Vector3.RIGHT)
	await _att(2.0)
	_ok(gu237._nid_monstres.size() == 6 and gu237.nid_vivants() == 6, "on approche : les araignées et le golem sortent du nid (%d)" % gu237._nid_monstres.size())
	var t237b: float = 0.0
	var vise237: bool = false
	while t237b < 60.0 and _pv_nid237(gu237) > 84 - 25:
		hero_v28.hp = hero_v28.HP_MAX
		for id237e in co237.active_ids():
			if co237.get_ally(str(id237e)).target != null:
				vise237 = true
		await _att(0.5)
		t237b += 0.5
	var etats237: Array = []
	for m237b in gu237._nid_monstres:
		if is_instance_valid(m237b):
			etats237.append("%s:%s:%s:%.1f" % [str(m237b.kind), str(m237b.get("state")), str(m237b.get("hp")), float((m237b as Node3D).global_position.y - ys237.hauteur((m237b as Node3D).global_position.x, (m237b as Node3D).global_position.z))])
	print("NOTE le nid après %.1f s : %s" % [t237b, str(etats237)])
	_ok(vise237, "la cordée prend les monstres pour cible")
	_ok(_pv_nid237(gu237) <= 84 - 25, "la cordée se bat : 25 points de vie retirés au nid en %.0f s (il en reste %d)" % [t237b, _pv_nid237(gu237)])
	_ok(str(ys237.lieu) == "ysmara", "on est toujours sur Ysmara")
	for m237 in gu237._nid_monstres:
		if is_instance_valid(m237) and str(m237.get("state")) != "mort":
			m237.take_hit(99, (m237 as Node3D).global_position + Vector3(0.5, 0, 0))
	await _att(2.0)
	hero_v28.hp = hero_v28.HP_MAX
	_ok(str(gu237.state["contrat"]) == "fait" and not gu237._fanion.visible, "le nid est nettoyé, le fanion s'en va")
	var pieces237: int = inventory_v28.count("piece")
	r237 = journal_v56.choose(silex237, "q56:service:sv237_rendre")
	await _att(1.2)
	_ok(inventory_v28.count("piece") == pieces237 + 40 and str(gu237.state["contrat"]) == "rendu", "Maître Silex paie : 40 pièces")
	_ok(int(gu237.state["points"]) == 50 and gu237.corde() == "Deuxième Corde", "50 points de Sondeur : la Deuxième Corde")
	_ok(int(_trouvailles_v218().get("nid_vertige", 0)) == 1, "Vertige le sait")

	# --- renvoyer un Sondeur, la sauvegarde
	r237 = journal_v56.choose(opale237, "q56:service:sv237_renvoyer_jais")
	await _att(3.5)
	_ok(co237.active_ids().size() == 2 and not co237.active_ids().has("jais") and co237.get_ally("jais") == null, "Jais renvoyée à la Guilde")
	var jais_h237: Node3D = ec237.by_id["jais"]
	_ok(jais_h237.is_processing(), "Jais reprend sa vie à Vertige")
	var sv237: Dictionary = ys237.serialize()
	var g237: Dictionary = (sv237.get("eclats", {}) as Dictionary).get("guilde", {})
	_ok(bool(g237.get("inscrit", false)) and int(g237.get("points", 0)) == 50 and ((g237.get("cordee", {}) as Dictionary).get("actifs", []) as Array).size() == 2, "la partie retient l'inscription, les points, la cordée")
	ys237.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	_ok(not gu237.inscrit() and co237.active_ids().is_empty(), "une partie neuve : ni carte ni cordée")
	ys237.load_data(sv237)
	await _att(3.0)
	_ok(gu237.inscrit() and co237.active_ids().size() == 2 and co237.get_ally("onyx") != null, "recharger : la cordée revient à côté de nous (%s)" % str(co237.active_ids()))
	await _att(1.0)
	var op237: Node3D = co237.get_ally("onyx")
	_ok(op237 != null and op237.global_position.distance_to(_pos()) < 8.0, "Onyx est à côté de nous")

	# --- le tableau, la renvoi près de soi, l'évanouissement
	var sp237: Dictionary = ec237.spot("guilde_tableau")
	place_player_v35((sp237["pos"] as Vector3) - (sp237["face"] as Vector3) * 0.8 + Vector3(0, 0.3, 0), sp237["face"])
	await _att(1.0)
	_ok(donjon_v35.prompt(_pos()).contains("tableau des descentes"), "dans la halle : « %s »" % donjon_v35.prompt(_pos()))
	place_player_v35(nid237 + Vector3(30.0, 0.4, 0.0), Vector3.LEFT)
	await _att(1.0)
	monstres_v36.respawn_player()
	await _att(1.0)
	_ok(str(ys237.lieu) == "ysmara" and _pos().distance_to(v237.points["place_0"]) < 6.0, "évanoui sur Ysmara : on se réveille à Vertige, pas chez nous")

	# --- de retour chez nous, la cordée attend à Vertige
	ys237.load_data({"lieu": "terre", "voyages": 2})
	await _att(0.6)
	_ok(not ec237.visible and (op237 == null or not op237.is_visible_in_tree()), "chez nous : la cordée attend à Vertige")
	ys237.load_data({})
	await _att(0.3)
	hero_v28.hp = hero_v28.HP_MAX

	# --- en anglais
	var lg237 = load("res://scripts/langue_v104.gd")
	lg237.choisir("en", false)
	await _images(2)
	var en1_237: String = lg237.t("☾ Renvoyer %s à la Guilde" % "Onyx")
	var en2_237: String = lg237.t("Je passe devant. Toi, tu restes derrière mon épaule. La gauche, c'est la plus large.")
	var en3_237: String = lg237.t("%s, %d points de Sondeur : %s. Ta cordée : %s." % ["Deuxième Corde", 50, "encore 70 points pour la Troisième Corde", "Onyx, Druse"])
	lg237.choisir("fr", false)
	await _images(2)
	_ok(en1_237 == "☾ Send Onyx back to the Guild" and en2_237.begins_with("I go in front"), "en anglais : « %s », « %s »" % [en1_237, en2_237.left(30)])
	_ok(en3_237.begins_with("Second Rope, 50 Sounder points: 70 more points for the Third Rope"), "les textes à trous aussi : « %s »" % en3_237)


func _pv_nid237(gu: Node) -> int:
	var n: int = 0
	for m in gu._nid_monstres:
		if is_instance_valid(m) and str(m.get("state")) != "mort":
			n += maxi(int(m.get("hp")), 0)
	return n
