## V238 : le Premier Palier du Grand Gouffre, sous Vertige (Ysmara) — le premier donjon des Sondeurs. Maître
## Silex l'ouvre (après l'épreuve du nid) ; Basalte y descend la cordée dans la nacelle du Grand Treuil ; la
## Corniche au-dessus du vide (la lumière bleue du Gouffre, les soleils d'Ysmara éteints) ; la Galerie des
## Lampes (des araignées, trois lampes qui ouvrent la porte) ; la Salle des Échos (la porte qui s'ouvre quand on
## se tait) ; le Pont (on glisse : on revient à l'entrée de la salle, pas à la surface) ; la Sentinelle (un
## grand golem) ; la plaque (70 points : la Troisième Corde, un titre) ; le coffre ; évanoui en bas ; la corde
## d'appel qui remonte au pied du Treuil ; la sauvegarde. Et le nid de la V237 : ses monstres se battent
## (avant, rien ne les réveillait sur Ysmara).
const NOM := "95_ysmara_palier"


func _serie() -> void:
	var ys238: Node3D = planete_v222
	ys238.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	var ec238: Node3D = ys238.eclats
	var v238: Node3D = ec238.ville
	var gu238: Node = ec238.guilde
	var co238: Node = ec238.cordee
	var pa238: Node3D = gu238.palier
	_ok(pa238 != null and not bool(pa238.built), "le Premier Palier existe, pas encore construit (rien ne coûte tant qu'on n'y descend pas)")
	place_player_v35(v238.points["place_0"] + Vector3(0, 0.3, 0), Vector3.LEFT)
	await _att(2.5)
	for i238 in range(5):
		ec238.ramasser(i238)
	await _images(2)
	journal_v56.choose(ec238.by_id["opale"], "q56:service:sv237_inscrire")
	for id238 in ["onyx", "druse", "fulgurite"]:
		journal_v56.choose(ec238.by_id[id238], "q56:service:sv237_viens")
	await _att(1.0)
	_ok(gu238.inscrit() and co238.active_ids().size() == 3, "inscrit, une cordée de trois (%s)" % str(co238.active_ids()))

	# --- le nid : ses monstres sont réveillés
	var silex238: Node3D = ec238.by_id["silex"]
	journal_v56.choose(silex238, "q56:service:sv237_epreuve")
	place_player_v35(v238.nid + Vector3(-12.0, 0.4, 0.0), Vector3.RIGHT)
	await _att(2.0)
	_ok(gu238.nid_vivants() == 6 and ys238.hostile_zone(_pos()), "au nid : les monstres sont sortis, l'endroit est dangereux")
	_ok(bool(monstres_v36.active), "les monstres du nid se battent (avant la V238, ils restaient figés)")
	var bouge238: float = 0.0
	var depart238: Array = []
	for m238 in gu238._nid_monstres:
		depart238.append((m238 as Node3D).global_position)
	await _att(2.0)
	for k238 in range(gu238._nid_monstres.size()):
		var m238b: Node3D = gu238._nid_monstres[k238]
		if is_instance_valid(m238b):
			bouge238 = maxf(bouge238, m238b.global_position.distance_to(depart238[k238]))
	_ok(bouge238 > 0.8, "ils bougent (%.1f m au plus en 2 s)" % bouge238)
	for m238c in gu238._nid_monstres:
		if is_instance_valid(m238c) and str(m238c.get("state")) != "mort":
			m238c.take_hit(99, (m238c as Node3D).global_position + Vector3(0.5, 0, 0))
	await _att(1.5)
	hero_v28.hp = hero_v28.HP_MAX
	journal_v56.choose(silex238, "q56:service:sv237_rendre")
	await _att(1.0)
	_ok(str(gu238.state["contrat"]) == "rendu" and gu238.corde() == "Deuxième Corde", "le nid rendu : Deuxième Corde")

	# --- Silex ouvre le premier palier, Basalte descend la cordée
	var ids238: Array = []
	for t238 in journal_v56.topics_for(silex238):
		ids238.append(str(t238["id"]))
	_ok(ids238.has("q56:service:sv237_p1_ouvrir"), "Maître Silex parle du premier palier")
	var r238: Dictionary = journal_v56.choose(silex238, "q56:service:sv237_p1_ouvrir")
	_ok(gu238.palier_ouvert() and str(r238.get("texte", "")).contains("Basalte"), "le premier palier est ouvert : voir Basalte")
	var tr238: Vector3 = v238.objets["treuil"]
	place_player_v35(tr238 + Vector3(0, 0.3, 0), Vector3.FORWARD)
	await _att(1.0)
	_ok(donjon_v35.prompt(_pos()).contains("premier palier"), "au pied du Treuil : « %s »" % donjon_v35.prompt(_pos()))
	var basalte238: Node3D = ec238.by_id["basalte"]
	ids238.clear()
	for t238b in journal_v56.topics_for(basalte238):
		ids238.append(str(t238b["id"]))
	_ok(ids238.has("q56:service:sv237_descendre"), "Basalte propose de descendre")
	r238 = journal_v56.choose(basalte238, "q56:service:sv237_descendre")
	_ok(bool(r238.get("fin", false)), "il referme la conversation pour descendre")
	await _att(4.5)
	_ok(bool(pa238.built) and ys238.en_gouffre() and str(pa238.room) == "corniche", "en bas : la Corniche du Premier Palier (salle « %s »)" % str(pa238.room))
	_ok(str(ys238.lieu) == "ysmara" and bool(donjon_v35.inside), "toujours sur Ysmara, « sous terre » pour le jeu")
	var env238: Environment = ys238.ciel.env
	_ok(env238.background_mode == Environment.BG_COLOR and env238.ambient_light_color.is_equal_approx(Color(0.46, 0.5, 0.66)), "la lumière du Gouffre : le noir, une pénombre bleue")
	await _att(0.5)
	_ok(not ys238.ciel.vespa.visible and not ys238.ciel.ilo.visible, "les soleils d'Ysmara n'éclairent pas le fond du Gouffre")
	await _att(2.5)
	var pres238: int = 0
	for id238b in co238.active_ids():
		var a238: Node3D = co238.get_ally(str(id238b))
		if a238 != null and a238.global_position.distance_to(_pos()) < 8.0:
			pres238 += 1
	_ok(pres238 == 3, "la cordée est descendue avec nous (%d sur 3)" % pres238)
	place_player_v35(pa238.W(pa238.APPEL_1 + Vector3(0, 0.2, 0.9)), Vector3.FORWARD)
	await _att(0.6)
	_ok(donjon_v35.prompt(_pos()).contains("corde d'appel"), "la corde d'appel, près du ponton : « %s »" % donjon_v35.prompt(_pos()))
	_ok(pa238.contains(pa238.W(Vector3(7.6, 0.3, 8.0))) and not pa238.contains(pa238.W(Vector3(30.0, -20.0, 8.0))), "la nacelle est dans le palier, le vide au-delà n'y est pas")

	# --- la Galerie des Lampes
	place_player_v35(pa238.W(Vector3(0, 0.2, 36.5)), Vector3.BACK)
	await _att(1.5)
	_ok(str(pa238.room) == "galerie" and pa238.room_spawned("galerie") and pa238.room_alive("galerie") == 4, "la Galerie des Lampes : quatre araignées de cristal (%d)" % pa238.room_alive("galerie"))
	_ok(bool(monstres_v36.active), "elles sont éveillées")
	_ok(not pa238.gate_open("lumiere"), "la porte au soleil est fermée")
	for m238d in pa238._room_monsters.get("galerie", []):
		if is_instance_valid(m238d):
			m238d.take_hit(99, (m238d as Node3D).global_position + Vector3(0.5, 0, 0))
	place_player_v35(pa238.W(pa238.LAMPES[0] + Vector3(0.9, 0.2, 0)), Vector3.LEFT)
	await _att(0.6)
	_ok(donjon_v35.prompt(_pos()).contains("lampe de cristal"), "près d'une lampe : « %s »" % donjon_v35.prompt(_pos()))
	pa238.allumer(0)
	pa238.allumer(1)
	_ok(not pa238.gate_open("lumiere") and (pa238._lampes[1][1] as OmniLight3D).visible, "deux lampes : elles brillent, la porte attend")
	pa238.allumer(2)
	await _att(2.6)
	_ok(pa238.gate_open("lumiere") and not bool(pa238.gates["lumiere"].visible), "trois lampes : la porte s'enfonce")

	# --- la Salle des Échos
	place_player_v35(pa238.W(Vector3(0, 0.2, 73.0)), Vector3.BACK)
	await _att(1.5)
	_ok(str(pa238.room) == "echos" and pa238.room_alive("echos") == 3, "la Salle des Échos : un golem, deux araignées (%d)" % pa238.room_alive("echos"))
	for m238e in pa238._room_monsters.get("echos", []):
		if is_instance_valid(m238e):
			m238e.take_hit(99, (m238e as Node3D).global_position + Vector3(0.5, 0, 0))
	place_player_v35(pa238.W(Vector3(0, 0.2, 93.4)), Vector3.BACK)
	await _att(0.6)
	_ok(donjon_v35.prompt(_pos()).contains("Porte des Échos"), "devant la porte : « %s »" % donjon_v35.prompt(_pos()))
	pa238._bouche()
	await _images(2)
	_ok(dialogue_v31.opened, "la bouche de pierre parle")
	pa238._bouche_reponse("sondeur")
	pa238._bouche_reponse("ouvre")
	_ok(not pa238.gate_open("echos"), "on lui parle : elle répète, et reste fermée")
	pa238._bouche_reponse("taire")
	await _att(2.6)
	_ok(pa238.gate_open("echos"), "on se tait : la porte s'ouvre")

	# --- le Pont (on glisse : on revient à l'entrée de la salle, au fond du Gouffre)
	place_player_v35(pa238.W(Vector3(0, 0.2, 99.0)), Vector3.BACK)
	await _att(1.5)
	_ok(str(pa238.room) == "pont" and (pa238._room_monsters.get("pont", []) as Array).size() == 3, "le Pont : trois chauves-souris (%d en vie)" % pa238.room_alive("pont"))
	for m238f in pa238._room_monsters.get("pont", []):
		if is_instance_valid(m238f):
			m238f.take_hit(99, (m238f as Node3D).global_position + Vector3(0.5, 0, 0))
	place_player_v35(pa238.W(Vector3(0, 0.2, 112.0)), Vector3.BACK)
	await _att(1.2)
	_ok(absf(pa238.L(_pos()).y) < 0.6, "on tient debout sur l'arche (hauteur %.2f)" % pa238.L(_pos()).y)
	place_player_v35(pa238.W(Vector3(2.6, 0.3, 112.0)), Vector3.BACK)
	await _att(3.0)
	_ok(ys238.en_gouffre() and pa238.L(_pos()).distance_to(Vector3(0, 0, 98.0)) < 2.0, "tombé de l'arche : on revient à l'entrée du pont, pas à la surface (%s)" % str(pa238.L(_pos()).round()))
	hero_v28.hp = hero_v28.HP_MAX

	# --- la Sentinelle
	place_player_v35(pa238.W(Vector3(0, 0.2, 131.0)), Vector3.BACK)
	await _att(1.0)
	place_player_v35(pa238.W(Vector3(0, 0.2, 135.0)), Vector3.BACK)
	await _att(1.0)
	var bo238: Node3D = pa238._boss
	_ok(bool(pa238.fight) and bo238 != null and int(bo238.hp) == 120 and float(bo238.hit_height) > 1.5, "la Sentinelle se déplie : 120 points de vie, grande (%s)" % (str(bo238.hp) if bo238 != null else "rien"))
	var vise238: bool = false
	var t238: float = 0.0
	while t238 < 12.0 and not vise238:
		hero_v28.hp = hero_v28.HP_MAX
		for id238c in co238.active_ids():
			var a238b: Node3D = co238.get_ally(str(id238c))
			if a238b != null and a238b.target == bo238:
				vise238 = true
		await _att(0.5)
		t238 += 0.5
	_ok(vise238, "la cordée s'attaque à la Sentinelle (en %.1f s)" % t238)
	bo238.take_hit(999, bo238.global_position + Vector3(0.5, 1.0, 0))
	await _att(3.0)
	hero_v28.hp = hero_v28.HP_MAX
	_ok(bool(pa238.state["boss"]) and pa238.gate_open("fond") and not bool(pa238.fight), "la Sentinelle vaincue : la porte du fond s'ouvre")

	# --- la plaque, le coffre
	place_player_v35(pa238.W(Vector3(0, 0.2, 169.4)), Vector3.BACK)
	await _att(1.0)
	_ok(donjon_v35.prompt(_pos()).contains("graver ton nom"), "devant la plaque : « %s »" % donjon_v35.prompt(_pos()))
	var pieces238: int = inventory_v28.count("piece")
	pa238.graver()
	await _att(2.6)
	_ok(int(gu238.state["points"]) == 120 and gu238.corde() == "Troisième Corde", "le nom gravé : 120 points, la Troisième Corde (%d)" % int(gu238.state["points"]))
	_ok((journal_v56.titres as Array).has("Sondeur du Premier Palier") and inventory_v28.count("piece") >= pieces238 + 60, "un titre, des pièces")
	_ok(int(_trouvailles_v218().get("palier1", 0)) == 1, "Vertige le sait")
	var coffre238: Dictionary = {}
	for it238 in donjon_v35._interactions:
		if str(it238.get("id", "")) == "palier1_coffre_plaque":
			coffre238 = it238
	_ok(not coffre238.is_empty(), "le coffre des Sondeurs est là")
	var eclats238: int = inventory_v28.count("eclat_cristal")
	if not coffre238.is_empty():
		(coffre238["call"] as Callable).call()
	_ok(inventory_v28.count("eclat_cristal") >= eclats238 + 3, "le coffre : trois éclats de cristal")

	# --- évanoui en bas ; la sauvegarde
	monstres_v36.respawn_player()
	await _att(1.0)
	_ok(ys238.en_gouffre() and str(ys238.lieu) == "ysmara", "évanoui dans le palier : on se réveille dans le palier")
	_ok(ys238.sortie_gouffre().distance_to(tr238) < 10.0, "sauvé en bas : on se réveillera au pied du Grand Treuil")

	# --- la corde d'appel
	pa238.remonter()
	await _att(5.0)
	_ok(not ys238.en_gouffre() and _pos().distance_to(tr238) < 10.0 and str(ys238.lieu) == "ysmara", "la corde d'appel : retour au pied du Grand Treuil")
	_ok(not bool(donjon_v35.inside) and env238.background_mode != Environment.BG_COLOR, "dehors : le ciel d'Ysmara revient")
	ids238.clear()
	for t238c in journal_v56.topics_for(silex238):
		ids238.append(str(t238c["id"]))
	_ok(ids238.has("q56:service:sv237_p1_fait"), "Maître Silex veut l'entendre")
	journal_v56.choose(silex238, "q56:service:sv237_p1_fait")
	_ok(bool(gu238.state["palier1_rendu"]), "c'est dit")

	# --- la partie retient le palier
	var sv238: Dictionary = ys238.serialize()
	ys238.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	_ok(not gu238.palier_ouvert() and not pa238.fini(), "une partie neuve : le palier est fermé")
	ys238.load_data(sv238)
	await _att(2.0)
	_ok(gu238.palier_ouvert() and pa238.fini() and pa238.gate_open("echos"), "recharger : le palier fait, ses portes ouvertes")
	ys238.load_data({})
	await _att(0.3)
	hero_v28.hp = hero_v28.HP_MAX

	# --- en anglais
	var lg238 = load("res://scripts/langue_v104.gd")
	lg238.choisir("en", false)
	await _images(2)
	var en1_238: String = lg238.t("E : tirer la corde d'appel (remonter à Vertige)")
	var en2_238: String = lg238.t("Le cristal frémit sous ta main, puis s'allume, bleu et calme. (%d sur 3)" % 2)
	var en3_238: String = lg238.t("PREMIER PALIER\nLa corde d'appel remonte à Vertige.\n— La Guilde")
	lg238.choisir("fr", false)
	await _images(2)
	_ok(en1_238.begins_with("E: pull the call rope"), "en anglais : « %s »" % en1_238)
	_ok(en2_238.ends_with("(2 of 3)"), "les textes à trous : « %s »" % en2_238)
	_ok(en3_238.begins_with("FIRST LEVEL\nThe call rope"), "les gravures : « %s »" % en3_238.replace("\n", " / "))
