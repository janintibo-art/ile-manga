## V274 : la pêche de Maréa. Les espèces (où, quand, avec quoi), le matériel (quatre cannes, deux moulinets, deux
## fils, des appâts qu'on use, des leurres qu'on perd si la ligne casse), la marée ; l'étal d'Hameçon (les
## articles de pêche), les appâts frais de Varech (par lots), la criée qui achète la pêche ; le carnet de pêche
## (l'onglet Pêche du carnet de voyage) ; la sauvegarde.
const NOM := "96_marea_peche"
const PE274 = preload("res://scripts/planete_v268/peche_marea.gd")


func _compte274(zone: String, froid: bool, village: String, heure: float, appat: String, n: int = 400) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2740
	var out: Dictionary = {}
	for i in range(n):
		var r: Array = PE274.tirer(rng, zone, froid, village, heure, appat)
		out[r[0]] = int(out.get(r[0], 0)) + 1
	return out


func _serie() -> void:
	# --- les données
	var manque274: Array = []
	for id274 in PE274.ESPECES:
		if not inventory_v28.ITEMS.has(id274):
			manque274.append(id274)
	for id2_274 in PE274.CANNES.keys() + PE274.MOULINETS.keys() + PE274.FILS.keys() + PE274.APPATS.keys():
		if not inventory_v28.ITEMS.has(id2_274):
			manque274.append(id2_274)
	_ok(manque274.is_empty(), "chaque poisson et chaque article est un objet du jeu %s" % str(manque274))
	var modeles274: Array = []
	for id3_274 in ["canne_bambou", "canne_lancer", "canne_gros", "moulinet_nacre", "fil_tresse", "crevette", "cuiller", "leurre_nageur", "turlutte", "seiche", "thon_rouge", "lune_argent"]:
		var m274: Node3D = inventory_v28.make_model(id3_274)
		if m274 == null or m274.get_child_count() < 2:
			modeles274.append(id3_274)
		elif id3_274.begins_with("canne") and m274.find_child("Pointe", true, false) == null:
			modeles274.append(id3_274 + " (sans pointe)")
		if m274 != null:
			m274.free()
	_ok(modeles274.is_empty(), "chacun a son modèle (les cannes, leur pointe d'où part la ligne) %s" % str(modeles274))
	_ok(PE274.ORDRE.size() == 23, "23 espèces dans le carnet de Maréa")

	# --- où, quand, avec quoi
	var lag274: Dictionary = _compte274("lagune", false, "grand_ponton", 11.0, "ver_sable")
	var petits274: int = int(lag274.get("sardine", 0)) + int(lag274.get("rouget", 0)) + int(lag274.get("girelle", 0)) + int(lag274.get("mulet", 0))
	_ok(petits274 > 280, "dans la lagune, au ver de sable : des petits (%s)" % str(lag274))
	var rec274: Dictionary = _compte274("recif", false, "grand_ponton", 11.0, "crevette")
	_ok(int(rec274.get("dorade", 0)) + int(rec274.get("chirurgien", 0)) + int(rec274.get("baliste", 0)) + int(rec274.get("sar", 0)) > 120 and not rec274.has("poisson_perroquet"), "sur le récif de Grand-Ponton, à la crevette : dorades, chirurgiens, balistes ; pas de poisson-perroquet (%s)" % str(rec274))
	var lc274: Dictionary = _compte274("recif", false, "lagon_clair", 11.0, "crevette")
	_ok(int(lc274.get("poisson_perroquet", 0)) > 5, "le poisson-perroquet, seulement à Lagon-Clair (%d)" % int(lc274.get("poisson_perroquet", 0)))
	var fr274: Dictionary = _compte274("recif", true, "froidecume", 11.0, "calamar_appat")
	_ok(int(fr274.get("morue", 0)) > 150 and not fr274.has("chirurgien") and not fr274.has("baliste"), "au Nord, au calamar : des morues, rien des eaux chaudes (%s)" % str(fr274))
	var nuit274: Dictionary = _compte274("lagune", false, "grand_ponton", 23.0, "turlutte")
	_ok(int(nuit274.get("seiche", 0)) > 250, "la nuit, à la turlutte : des seiches (%d sur 400)" % int(nuit274.get("seiche", 0)))
	var jour274: Dictionary = _compte274("lagune", false, "grand_ponton", 12.0, "turlutte")
	_ok(int(jour274.get("seiche", 0)) < int(nuit274.get("seiche", 0)) / 2, "le jour, beaucoup moins (%d)" % int(jour274.get("seiche", 0)))
	var sans274: Dictionary = _compte274("lagune", false, "grand_ponton", 12.0, "")
	_ok(int(sans274.get("vieille_botte", 0)) > int(lag274.get("vieille_botte", 0)), "sans appât, plus de vieilles bottes (%d contre %d)" % [int(sans274.get("vieille_botte", 0)), int(lag274.get("vieille_botte", 0))])
	var mots274: Dictionary = {}
	for k274 in range(48):
		mots274[str(PE274.maree(k274 * 0.5, 3)[1])] = true
	_ok(mots274.size() == 4, "la marée monte, est haute, descend, est basse dans la journée %s" % str(mots274.keys()))

	# --- le matériel
	var pe274: Node = fishing_v32
	inventory_v28.add("canne_lancer", 1)
	inventory_v28.equip_item("canne_lancer")
	_ok(pe274.rod_in_hand(), "la canne de lancer en main, on pêche")
	_ok(PE274.canne("canne_lancer")["portee"] > PE274.canne("canne_peche")["portee"] * 1.6, "elle lance bien plus loin que la vieille canne")
	inventory_v28.add("crevette", 3)
	var avant274: String = str(pe274.appat)
	# (depuis le sac : « Accrocher »)
	var case274: int = -1
	for k2_274 in range(inventory_v28.slots.size()):
		if str(inventory_v28.slots[k2_274]["id"]) == "crevette":
			case274 = k2_274
			break
	inventory_v28.use_slot(case274)
	_ok(str(pe274.appat) == "crevette", "une crevette accrochée depuis le sac (avant : « %s »)" % avant274)
	# une touche : l'appât part
	pe274._canne = PE274.canne("canne_lancer")
	pe274._materiel = {"prise": 1.0, "tension": 1.0, "attente": 1.0}
	pe274.marea_ici = ["recif", false, "grand_ponton", 9.0]
	pe274.target = _pos() + Vector3(8, 0, 0)
	pe274.state = "attente"
	pe274.wait_clock = 0.0
	pe274.nibble_clock = 5.0
	pe274._wait(0.016)
	_ok(str(pe274.state) == "touche" and int(inventory_v28.count("crevette")) == 2, "à la touche, la crevette est mangée (il en reste %d)" % int(inventory_v28.count("crevette")))
	_ok(PE274.ESPECES.has(str(pe274.fish_id)), "un poisson de Maréa mord : %s" % str(pe274.fish_id))
	# un leurre perdu quand la ligne casse
	inventory_v28.add("cuiller", 1)
	pe274.choisir_appat("cuiller")
	pe274.state = "combat"
	pe274.tension = 0.999
	pe274.force = 0.9
	pe274.pull = 1.0
	pe274.pull_clock = 5.0
	pe274.held = true
	pe274._fight_tick(0.2)
	_ok(str(pe274.state) == "repos" and int(inventory_v28.count("cuiller")) == 0 and str(pe274.appat) == "", "la ligne casse : la cuiller est perdue")
	pe274.held = false
	# le moulinet, le fil : la ligne tient mieux, on ramène plus vite
	inventory_v28.add("moulinet_nacre", 1)
	inventory_v28.add("fil_tresse", 1)
	var mo274: Dictionary = PE274.moulinet(inventory_v28)
	var fi274: Dictionary = PE274.fils(inventory_v28)
	_ok(str(mo274["id"]) == "moulinet_nacre" and float(mo274["prise"]) > 1.4 and float(fi274["tension"]) < 0.9, "le moulinet de nacre et le fil tressé servent tout seuls, dans le sac")

	# --- une prise : le carnet, le record de l'espèce
	var n0_274: int = int((pe274.stats["especes"] as Dictionary).get("girelle", 0))
	pe274.fish_id = "girelle"
	pe274.fish_kg = 0.21
	pe274._landed()
	_ok(int(inventory_v28.count("girelle")) >= 1 and int((pe274.stats["especes"] as Dictionary).get("girelle", 0)) == n0_274 + 1, "une girelle dans le sac et dans le carnet")
	_ok(absf(float((pe274.stats["records"] as Dictionary).get("girelle", 0.0)) - 0.21) < 0.001 or float((pe274.stats["records"] as Dictionary).get("girelle", 0.0)) > 0.21, "son record est noté")
	var txt274: String = PE274.texte_carnet(self)
	_ok(txt274.contains("Carnet de pêche") and txt274.contains("Girelle") and txt274.contains("marée"), "le carnet de pêche : la marée, la girelle prise")
	_ok(inventory_v28.carnet.TABS.size() == 6 and str(inventory_v28.carnet.TABS[5]).contains("Pêche"), "un onglet Pêche dans le carnet de voyage")
	var sv274: Dictionary = pe274.serialize()
	pe274.load_data({})
	_ok((pe274.stats["records"] as Dictionary).is_empty(), "une nouvelle partie : un carnet vide")
	pe274.load_data(sv274)
	_ok(float((pe274.stats["records"] as Dictionary).get("girelle", 0.0)) > 0.0, "la sauvegarde garde les records")

	# --- les textes sont traduits
	var lg274 = load("res://scripts/langue_v104.gd")
	var sans_tr274: Array = []
	for code274 in ["en", "es"]:
		lg274.choisir(code274, false)
		for id5_274 in PE274.ESPECES.keys() + PE274.APPATS.keys() + PE274.CANNES.keys() + PE274.MOULINETS.keys() + PE274.FILS.keys():
			for cle274 in ["name", "desc"]:
				var frt274: String = str(inventory_v28.ITEMS[id5_274][cle274])
				if lg274.t(frt274) == frt274 and not (frt274 in ["Sardine", "Barracuda", "Hameçon"]):
					sans_tr274.append("%s:%s" % [code274, frt274.left(30)])
		for t274 in ["Carnet de pêche", "marée montante : ça mord plus vite", "dans la lagune, sous les villages", "🎣  Pêche", "Accrocher"]:
			if lg274.t(t274) == t274:
				sans_tr274.append("%s:%s" % [code274, t274])
	lg274.choisir("fr", false)
	_ok(sans_tr274.is_empty(), "les articles, les poissons, le carnet de pêche sont traduits %s" % str(sans_tr274.slice(0, 6)))

	# --- sur Maréa : l'étal d'Hameçon, les appâts de Varech
	var pl274: Node3D = planete_v222
	pl274.testeur_marea_v268(true)
	await _att(1.5)
	var ma274: Node3D = pl274.eau
	var ge274: Node3D = ma274.gens
	for i274 in range(60):
		if ge274.en_attente() == 0:
			break
		await _att(0.2)
	var ham274: Node3D = ge274.by_id.get("hamecon_ma", null)
	_ok(ham274 != null, "Hameçon, la marchande d'articles de pêche, vit à Grand-Ponton")
	_ok(not ge274.spot("grand_ponton:peche_etal").is_empty(), "son étal, au coin du grand quai")
	if ham274 != null:
		var vend274: Dictionary = ham274.profile["boutique"]["vend"]
		_ok(vend274.has("canne_gros") and vend274.has("moulinet_nacre") and vend274.has("turlutte") and vend274.size() <= 14, "elle vend les cannes, les moulinets, les fils, les leurres (%d articles)" % vend274.size())
	var va274: Node3D = ge274.by_id.get("varech_ma", null)
	if va274 != null:
		var f274: Vector3 = -va274.global_transform.basis.z
		f274.y = 0.0
		place_player_v35(va274.global_position + f274.normalized() * 1.5 + Vector3.UP * 0.1, -f274)
		await _att(0.6)
		inventory_v28.add("piece", 40)
		var p0_274: int = int(inventory_v28.count("piece"))
		var v0_274: int = int(inventory_v28.count("ver_sable"))
		_talk_v31(va274)
		await _att(0.5)
		_on_dialogue_choice_v31("achat:ver_sable")
		await _att(0.4)
		_ok(int(inventory_v28.count("ver_sable")) == v0_274 + 10 and int(inventory_v28.count("piece")) < p0_274, "Varech vend les vers de sable par dix (%d → %d)" % [v0_274, int(inventory_v28.count("ver_sable"))])
		_close_dialogue_v31()
		await _att(0.3)
		var rachete274: Dictionary = va274.profile["boutique"]["achete"]
		_ok(rachete274.has("morue") and rachete274.has("thon_rouge") and rachete274.has("girelle"), "la criée achète la pêche de Maréa")
	pl274.testeur_marea_v268(false)
	await _att(0.5)
	inventory_v28.equip_item("")
