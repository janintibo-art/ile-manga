## V276 : la chasse sous-marine sur Maréa. Le fusil harpon (court, long), la combinaison chez Hameçon ; sous l'eau,
## sur le récif : des proies du coin autour du plongeur ; on vise, on tire, le poisson revient au bout du fil et
## rejoint le sac et le carnet ; il faut réarmer ; trop gros pour le fusil court, le long le tient ; un tir
## effraie ; les dangers : les méduses (la combinaison protège), les murènes dans leurs trous (le harpon les
## renvoie au fond), les requins du large (un poisson qui saigne les attire, ils mordent, arrachent la prise,
## trois coups les font partir) ; le sang seulement en Public averti ; hors de l'eau, les requins s'en vont ;
## le clic avec le fusil ou une canne n'est pas un coup d'épée ; le carnet ; les textes traduits.
const NOM := "96_marea_harpon"
const PE276 = preload("res://scripts/planete_v268/peche_marea.gd")
const PU276 = preload("res://scripts/public_v111.gd")


func _point276(c: Vector3, zone: String, prof_min: float, prof_max: float) -> Vector3:
	for d276 in [140.0, 180.0, 220.0, 260.0, 320.0, 380.0, 440.0]:
		for k276 in range(36):
			var a276: float = TAU * k276 / 36.0
			var q276: Vector3 = c + Vector3(cos(a276) * d276, 0.0, -62.0 + sin(a276) * d276)
			var f276: float = planete_v222.eau.hauteur(q276.x, q276.z)
			if str(PE276.ou(c, q276)[0]) == zone and f276 < -prof_min and f276 > -prof_max:
				return Vector3(q276.x, f276, q276.z)
	return Vector3.INF


func _serie() -> void:
	# --- les objets
	for id276 in ["fusil_harpon", "fusil_harpon_long", "combinaison"]:
		var m276: Node3D = inventory_v28.make_model(id276)
		_ok(inventory_v28.ITEMS.has(id276) and m276 != null and m276.get_child_count() >= 3, "%s : un objet, un modèle" % id276)
		if m276 != null:
			m276.free()

	# --- sur Maréa, sous l'eau, sur le récif de Grand-Ponton
	var pl276: Node3D = planete_v222
	pl276.testeur_marea_v268(true)
	await _att(1.5)
	temps_v56.set_hour(11.0)
	var ma276: Node3D = pl276.eau
	var c276: Vector3 = ma276.CENTRE
	var sm276: Node3D = ma276.chasse_sm
	_ok(sm276 != null, "la chasse sous-marine existe")
	if int(inventory_v28.count("masque_plongee")) == 0:
		inventory_v28.add("masque_plongee", 1)
	var recif276: Vector3 = _point276(c276, "recif", 5.0, 14.0)
	_ok(recif276 != Vector3.INF, "un coin de récif de 5 à 14 m de fond")
	place_player_v35(recif276 + Vector3(0, 1.6, 0), Vector3.FORWARD)
	await _att(2.0)
	_ok(sm276.plonge(), "sous l'eau, sur le récif (nage %s, sous l'eau %s)" % [str(mer_v55.swimming), str(mer_v55.under)])
	for k2_276 in range(40):
		if sm276.proies.size() >= 3:
			break
		await _att(0.1)
	var bons276: bool = sm276.proies.size() >= 3
	for f276 in sm276.proies:
		if not PE276.ESPECES.has(str(f276["id"])) or str(f276["id"]) in sm276.PAS_AU_HARPON:
			bons276 = false
	var ids276: Array = []
	for f2_276 in sm276.proies:
		ids276.append(f2_276["id"])
	_ok(bons276, "des poissons du coin nagent autour (%s)" % str(ids276))

	# --- le fusil : viser, tirer, le poisson revient au bout du fil
	inventory_v28.add("fusil_harpon", 1)
	inventory_v28.equip_item("fusil_harpon")
	await _att(0.2)
	_ok(sm276.fusil() == "fusil_harpon", "le fusil en main")
	var v276: Array = sm276._visee()
	var f0_276: Dictionary = sm276.proies[0]
	var id0_276: String = f0_276["id"]
	f0_276["kg"] = 1.5
	f0_276["lg"] = 0.4
	f0_276["pos"] = (v276[0] as Vector3) + (v276[1] as Vector3) * 3.0
	f0_276["peur"] = 0.0
	(f0_276["node"] as Node3D).global_position = f0_276["pos"]
	var n0_276: int = int(inventory_v28.count(id0_276))
	var h0_276: int = int(fishing_v32.stats.get("harpon", 0))
	_ok(sm276.tirer(), "la flèche part")
	for k3_276 in range(40):
		if sm276.tir.is_empty():
			break
		await _att(0.1)
	_ok(int(inventory_v28.count(id0_276)) == n0_276 + 1 and int(fishing_v32.stats.get("harpon", 0)) == h0_276 + 1 and int(fishing_v32.stats["especes"].get(id0_276, 0)) >= 1, "touché : %s revient au bout du fil, dans le sac et le carnet" % id0_276)
	_ok(sm276.recharge > 0.0 and not sm276.tirer(), "il faut réarmer le fusil")

	# --- trop gros pour le fusil court ; le long le tient
	await _att(2.0)
	var av276: Array = sm276._visee()
	sm276._nouvelle_proie("merou", (av276[0] as Vector3) + (av276[1] as Vector3) * 2.5)
	var g276: Dictionary = sm276.proies[sm276.proies.size() - 1]
	g276["kg"] = 12.0
	g276["lg"] = 0.95
	var nm276: int = int(inventory_v28.count("merou"))
	_ok(sm276.tirer(), "on tire sur un mérou de 12 kg")
	for k4_276 in range(40):
		if sm276.tir.is_empty():
			break
		await _att(0.1)
	_ok(int(inventory_v28.count("merou")) == nm276 and sm276.proies.has(g276) and float(g276["peur"]) > 0.0, "trop gros pour le fusil court : il arrache la flèche et file")
	inventory_v28.add("fusil_harpon_long", 1)
	inventory_v28.equip_item("fusil_harpon_long")
	sm276.recharge = 0.0
	var av2_276: Array = sm276._visee()
	g276["pos"] = (av2_276[0] as Vector3) + (av2_276[1] as Vector3) * 2.5
	g276["peur"] = 0.0
	(g276["node"] as Node3D).global_position = g276["pos"]
	sm276.tirer()
	for k5_276 in range(50):
		if sm276.tir.is_empty():
			break
		await _att(0.1)
	_ok(int(inventory_v28.count("merou")) == nm276 + 1, "le fusil long le tient")
	_ok(sm276.recharge > 2.0, "et il est plus long à réarmer (%.1f s)" % sm276.recharge)

	# --- un tir effraie les poissons voisins ; immobile, ils viennent voir
	var p276: Vector3 = sm276._joueur()
	var q276: Vector3 = p276 + Vector3(2.5, 0.0, 0.0)
	sm276._nouvelle_proie("sar", q276)
	var e276: Dictionary = sm276.proies[sm276.proies.size() - 1]
	sm276._effrayer(q276, 5.0)
	await _att(1.2)
	_ok(float(e276["peur"]) > 0.0 and (e276["pos"] as Vector3).distance_to(p276) > 4.0, "effrayé, le poisson file (%.1f m)" % (e276["pos"] as Vector3).distance_to(p276))

	# --- les méduses (la combinaison protège)
	var pi0_276: int = int(sm276.stats["piqures"])
	var hp0_276: int = int(hero_v28.hp)
	sm276._nouvelle_meduse(p276 + Vector3(0, -0.2, 0))
	var j276: Dictionary = sm276.meduses[sm276.meduses.size() - 1]
	j276["t"] = 0.0
	sm276._meduse_cd = 0.0
	sm276._tick_meduses(0.016, p276)
	_ok(int(sm276.stats["piqures"]) == pi0_276 + 1, "une méduse frôlée pique")
	inventory_v28.add("combinaison", 1)
	var pi1_276: int = int(sm276.stats["piqures"])
	for k6_276 in range(40):
		sm276._meduse_cd = 0.0
		j276["t"] = 0.0
		j276["base"] = p276 + Vector3(0, -0.2, 0)
		sm276._tick_meduses(0.016, p276)
	var pi2_276: int = int(sm276.stats["piqures"]) - pi1_276
	_ok(pi2_276 < 20, "avec la combinaison, la plupart glissent (%d piqûres sur 40)" % pi2_276)

	# --- les murènes
	var fond276: float = planete_v222.eau.hauteur(p276.x, p276.z)
	sm276._nouvelle_murene(Vector3(p276.x + 3.0, fond276, p276.z))
	var mu276: Dictionary = sm276.murenes[sm276.murenes.size() - 1]
	await _images(2)
	var tete276: Vector3 = (mu276["tete"] as Node3D).global_position
	var mo0_276: int = int(sm276.stats["morsures"])
	mu276["cd"] = 0.0
	sm276._tick_murenes(0.016, tete276 + Vector3(0.6, 0, 0))
	_ok(int(sm276.stats["morsures"]) == mo0_276 + 1, "trop près du trou : la murène mord")
	sm276._touche_murene(mu276)
	mu276["cd"] = 0.0
	sm276._tick_murenes(0.016, tete276 + Vector3(0.6, 0, 0))
	_ok(bool(mu276["cache"]) and int(sm276.stats["morsures"]) == mo0_276 + 1, "touchée au harpon, elle se retire au fond de son trou (on ne la tue pas)")

	# --- le sang : seulement en Public averti
	var mode0_276: String = PU276.mode
	PU276.mode = "tout"
	sm276._nuage(p276)
	var tout276: Color = sm276.dernier_nuage
	PU276.mode = "averti"
	sm276._nuage(p276)
	var averti276: Color = sm276.dernier_nuage
	PU276.mode = mode0_276
	_ok(tout276.r > 0.7 and tout276.g > 0.7 and averti276.r > 0.4 and averti276.g < 0.1, "du sang en Public averti, des écailles et des bulles en Tout public")

	# --- les requins du large
	var large276: Vector3 = _point276(c276, "large", 20.0, 120.0)
	_ok(large276 != Vector3.INF, "un coin de large")
	place_player_v35(Vector3(large276.x, -6.0, large276.z), Vector3.FORWARD)
	_touche(KEY_CTRL, true)      # (on plonge : sans ça, le plongeur remonte respirer)
	for k8_276 in range(50):
		await _att(0.1)
		if sm276.plonge() and _pos().y < -4.0:
			break
	_ok(sm276.plonge() and sm276.requins.is_empty(), "au large, sous l'eau : pas encore de requin (plonge %s, nage %s, sous l'eau %s, requins %d, zone %s, y %.1f)" % [str(sm276.plonge()), str(mer_v55.swimming), str(mer_v55.under), sm276.requins.size(), str(PE276.ou(c276, _pos())[0]), _pos().y])
	var pl2_276: Vector3 = sm276._joueur()
	sm276.sang_t = 25.0
	sm276.sang_pos = pl2_276
	await _att(1.0)
	_ok(sm276.requins.size() >= 1, "un poisson saigne : les requins arrivent (%d)" % sm276.requins.size())
	var r276: Dictionary = sm276.requins[0]
	var pl3_276: Vector3 = sm276._joueur()
	r276["state"] = "charge"
	r276["timer"] = 2.0
	r276["cd"] = 0.0
	r276["pos"] = pl3_276 + Vector3(1.2, 0, 0)
	var mo1_276: int = int(sm276.stats["morsures"])
	await _images(3)
	_ok(int(sm276.stats["morsures"]) > mo1_276, "il charge et mord")
	# il arrache la prise qui revient au bout du fil
	sm276._nouvelle_proie("bonite", pl3_276 + Vector3(0, 0, 3.0))
	var b276: Dictionary = sm276.proies[sm276.proies.size() - 1]
	b276["prise"] = true
	sm276.tir = {"etat": "retour", "pos": pl3_276 + Vector3(0, 0, 3.0), "dir": Vector3.FORWARD, "dist": 3.0, "portee": 5.0, "proie": b276, "fusil": "fusil_harpon_long", "depart": pl3_276}
	r276["state"] = "charge"
	r276["timer"] = 2.0
	r276["pos"] = pl3_276 + Vector3(0, 0, 3.5)
	await _images(2)
	_ok((sm276.tir.get("proie", {}) as Dictionary).is_empty() and not sm276.proies.has(b276), "un requin qui charge arrache la prise au bout du fil")
	for k7_276 in range(3):
		sm276._touche_requin(r276, pl3_276)
	_ok(str(r276["state"]) == "parti", "trois coups : il renonce et file vers le large (on ne le tue pas)")

	_touche(KEY_CTRL, false)
	# --- le clic : avec le fusil ou une canne, pas de coup d'épée
	mer_v55._attack_t = -1.0
	hero_v28.attack()
	_ok(float(mer_v55._attack_t) < 0.0, "le fusil en main, le clic ne frappe pas")

	# --- hors de l'eau, les requins s'en vont
	var pt276: Dictionary = ma276.villages.pontons[0]
	place_player_v35((pt276["end"] as Vector3) - (pt276["axis"] as Vector3) * 2.6 + Vector3.UP * 0.2, pt276["side"])
	await _att(1.0)
	_ok(not sm276.plonge() and sm276.requins.is_empty() and sm276.tir.is_empty(), "hors de l'eau : plus de requin, la flèche rentrée")
	inventory_v28.add("canne_lancer", 1)
	inventory_v28.equip_item("canne_lancer")
	await _att(0.2)
	hero_v28.attack()
	_ok(str(hero_v28.state) != "attaque", "une canne en main, le clic ne frappe pas non plus (%s)" % str(hero_v28.state))
	inventory_v28.equip_item("")

	# --- le carnet, la boutique
	var txt276: String = PE276.texte_carnet(self)
	_ok(txt276.contains("Au harpon") and txt276.contains("Sous l'eau"), "le carnet de pêche : au harpon, sous l'eau")

	# --- les textes traduits
	var lg276 = load("res://scripts/langue_v104.gd")
	var sans276: Array = []
	for code276 in ["en", "es"]:
		lg276.choisir(code276, false)
		for t276 in [str(inventory_v28.ITEMS["fusil_harpon"]["name"]), str(inventory_v28.ITEMS["fusil_harpon_long"]["desc"]), str(inventory_v28.ITEMS["combinaison"]["desc"]),
				"Sous l'eau", "Au harpon", "La murène mord ! Ne passe pas si près des trous.", "Le requin t'arrache ta prise !", "Une méduse ! Ça brûle. (Une combinaison protège.)"]:
			if lg276.t(t276) == t276:
				sans276.append("%s:%s" % [code276, t276.left(30)])
	lg276.choisir("fr", false)
	_ok(sans276.is_empty(), "les textes de la chasse sous-marine sont traduits %s" % str(sans276.slice(0, 6)))

	pl276.testeur_marea_v268(false)
	await _att(0.5)
