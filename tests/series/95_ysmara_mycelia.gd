## V223 : Mycélia, la cité-champignon des Nyctals (la jungle lumineuse d'Ysmara). La ville est construite
## avec Ysmara (l'Arbre-Mère, neuf maisons et leurs portes, l'auberge, le marché, l'atelier, le jardin,
## l'allée et le totem) sur son assise plate, sans arbre sauvage dedans ; ses neuf habitants naissent, vivent
## sous le nœud d'Ysmara, tiennent debout sur le sol, vont à leurs places selon l'heure ; on leur parle ; trois
## tiennent boutique ; la quête du lanternier (cinq lanternes à rallumer, la récompense) ; la sauvegarde ;
## de retour chez nous, la ville dort.
const NOM := "95_ysmara_mycelia"


func _serie() -> void:
	var ys: Node3D = planete_v222
	# (on y va tout de suite, sans le voyage : comme une partie sauvée là-bas)
	ys.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	var ny: Node3D = ys.nyctals
	_ok(str(ys.lieu) == "ysmara" and ny != null and ny.ville != null and ny.ville.construite, "sur Ysmara, Mycélia est construite")
	var v223: Node3D = ny.ville
	var c223: Vector3 = v223.centre
	_ok(Vector2(c223.x - ys.CENTRE.x, c223.z - ys.CENTRE.z).distance_to(Vector2(-950, 80)) < 1.0 and ys.sol.nom_region(c223.x, c223.z) == "jungle", "dans la jungle lumineuse, à 950 m à l'ouest du cratère")
	var hmin223: float = INF
	var hmax223: float = -INF
	for k223 in range(24):
		var a223: float = TAU * k223 / 24.0
		for r223 in [20.0, 50.0, 70.0]:
			var h223: float = ys.hauteur(c223.x + cos(a223) * r223, c223.z + sin(a223) * r223)
			hmin223 = minf(hmin223, h223)
			hmax223 = maxf(hmax223, h223)
	_ok(hmax223 - hmin223 < 0.6 and hmin223 > ys.CENTRE.y + 2.0, "son assise est plate et au sec (de %.1f à %.1f m)" % [hmin223, hmax223])
	_ok(v223.doors.size() == 9 and v223.maisons.size() == 9, "neuf maisons-champignons, neuf portes")
	for nom223 in ["arbre_mere", "bassin", "auberge", "auberge_comptoir", "marche", "etal_1", "etal_3", "atelier", "jardin", "entree"]:
		_ok(v223.objets.has(nom223), "la ville a : %s" % nom223)
	var H223 = load("res://scripts/pnj/mycelia_habitants_v223.gd")
	var manque223: Array = []
	for s223 in H223.SPOTS:
		if not v223.spots.has(s223):
			manque223.append(s223)
	_ok(manque223.is_empty(), "toutes les places que nomment les agendas existent (manque : %s)" % str(manque223))
	# le réseau des chemins : tout se rejoint
	var vus223: Dictionary = {"place_0": true}
	var pile223: Array = ["place_0"]
	while not pile223.is_empty():
		var n223: String = pile223.pop_back()
		for m223 in v223.graph.get(n223, []):
			if not vus223.has(m223):
				vus223[m223] = true
				pile223.append(m223)
	_ok(vus223.size() == v223.points.size(), "tous les chemins se rejoignent (%d points sur %d)" % [vus223.size(), v223.points.size()])
	var sous223: int = 0
	for k223 in v223.points:
		var pp223: Vector3 = v223.points[k223]
		if absf(pp223.y - ys.hauteur(pp223.x, pp223.z)) > 0.4:
			sous223 += 1
	_ok(sous223 == 0, "tous les points sont au sol (%d ne le sont pas)" % sous223)
	_ok(ys.decor.zones_libres.size() >= 6, "pas d'arbres sauvages dans la ville ni sur l'allée")

	# --- les habitants
	place_player_v35(v223.objets["entree"], Vector3.LEFT)
	await _att(1.5)
	_ok(ny.habitants.size() == 9 and ny.en_attente() == 0, "neuf Nyctals (%d)" % ny.habitants.size())
	var hors223: int = 0
	var noms223: Array = []
	for h223b in ny.habitants:
		noms223.append(str(h223b.display_name))
		if h223b.get_parent() != ny or not (h223b in npcs_v31):
			hors223 += 1
	_ok(hors223 == 0, "ils vivent sous le nœud d'Ysmara, et le jeu les connaît (%s)" % ", ".join(noms223))
	# (V224) leur corps : celui d'un Lumen, emprunté et retouché — plus l'ancien corps des habitants
	var sans_corps223: Array = []
	var antennes223: int = 0
	var clairs223: int = 0
	for h223d in ny.habitants:
		if h223d.v64.is_empty() or not (h223d.profile as Dictionary).has("corps"):
			sans_corps223.append(str(h223d.display_name))
			continue
		var lk223: Dictionary = h223d.v64["look"]
		var pe223: Array = lk223.get("peau", [1, 1, 1])
		if float(pe223[0]) + float(pe223[1]) + float(pe223[2]) > 1.4:
			clairs223 += 1
		for g223 in lk223.get("tenue", []):
			if str(g223.get("v", "")) in ["ch_lumen_antennes", "chaussures", "bottes_hautes"]:
				antennes223 += 1
	_ok(sans_corps223.is_empty(), "chacun a un vrai corps, emprunté à un Lumen (sans : %s)" % str(sans_corps223))
	_ok(clairs223 == 0 and antennes223 == 0, "à la peau sombre des Nyctals, sans antennes, pieds nus")
	var lumen223: Node = null
	for n223b in npcs_v31:
		if str(n223b.profile.get("id", "")) == "nova":
			lumen223 = n223b
	if lumen223 != null and not lumen223.v64.is_empty():
		var pl223: Array = (lumen223.v64["look"] as Dictionary).get("peau", [0, 0, 0])
		var tl223: Array = []
		for g223b in (lumen223.v64["look"] as Dictionary).get("tenue", []):
			tl223.append(str(g223b.get("v", "")))
		_ok(float(pl223[1]) > 0.7 and tl223.has("ch_lumen_antennes"), "le Lumen qui prête son corps garde sa peau et ses antennes")
	temps_v56.set_hour(10.0)
	await _att(0.5)
	var nacre223: Node3D = ny.by_id["nacre"]
	# (on se tient à l'écart : de près, elle s'arrêterait pour nous saluer)
	place_player_v35((v223.spots["entree"]["pos"] as Vector3) + Vector3(22.0, 0.2, 0.0), Vector3.LEFT)
	var t223: float = 0.0
	while t223 < 40.0 and nacre223.global_position.distance_to(v223.spots["entree"]["pos"]) > 2.5:
		await _att(0.5)
		t223 += 0.5
	_ok(nacre223.global_position.distance_to(v223.spots["entree"]["pos"]) < 2.5, "à 10 h, Nacre guette au totem (à %.1f m de sa place)" % nacre223.global_position.distance_to(v223.spots["entree"]["pos"]))
	_ok(absf(nacre223.global_position.y - ys.hauteur(nacre223.global_position.x, nacre223.global_position.z)) < 0.6, "debout sur le sol d'Ysmara")
	_ok(nacre223.visible and nacre223.is_visible_in_tree(), "on la voit")
	var p_nacre223: Dictionary = nacre223.profile
	_ok(str(p_nacre223.get("groupe", "")) == "mycelia" and (p_nacre223.get("repliques", {}) as Dictionary).has("accueil") and (p_nacre223.get("repliques", {}) as Dictionary).has("au_revoir"), "elle a de quoi parler (ses répliques, celles de son peuple)")
	var boutiques223: int = 0
	for h223c in ny.habitants:
		if (h223c.profile as Dictionary).has("boutique"):
			boutiques223 += 1
			for obj223 in ((h223c.profile["boutique"] as Dictionary).get("vend", {}) as Dictionary):
				if not inventory_v28.ITEMS.has(obj223):
					_ok(false, "%s vend un objet inconnu : %s" % [str(h223c.display_name), str(obj223)])
	_ok(boutiques223 == 3, "trois tiennent boutique (l'aubergiste, la marchande de spores, la tailleuse de cristaux)")
	_ok(ny.spot("auberge_comptoir").has("pos") and ny.spot_free("auberge_comptoir", nacre223) == (ny._claims.get("auberge_comptoir", null) == null), "les places se réservent")

	# --- la quête du lanternier
	_ok(v223.lanternes_eteintes.size() == 5 and ny._lanternes.size() == 5 and ny.nb_allumees() == 0, "cinq lanternes éteintes autour de la ville")
	var noyees223: int = 0
	for lp223 in v223.lanternes_eteintes:
		var d223: float = Vector2((lp223 as Vector3).x - c223.x, (lp223 as Vector3).z - c223.z).length()
		if (lp223 as Vector3).y < ys.CENTRE.y + 0.4 or d223 < 90.0 or d223 > 200.0:
			noyees223 += 1
	_ok(noyees223 == 0, "sur les sentiers, au sec, de 90 à 200 m de l'arbre")
	var l0_223: Vector3 = v223.lanternes_eteintes[0]
	place_player_v35(l0_223 + Vector3(1.5, 0.3, 0.0), Vector3.LEFT)
	await _att(1.0)
	_ok(donjon_v35.prompt(_pos()).contains("lanterne"), "près d'une lanterne : « %s »" % donjon_v35.prompt(_pos()))
	var pieces223: int = inventory_v28.count("piece")
	ny.rallumer(0)
	await _images(2)
	_ok(ny.nb_allumees() == 1 and (ny._lanternes[0][2] as OmniLight3D).visible and (ny._lanternes[0][1] as StandardMaterial3D).emission_energy_multiplier > 1.0, "la main dessus : elle se rallume")
	_ok(not donjon_v35.prompt(_pos()).contains("lanterne"), "une lanterne allumée ne se rallume pas")
	ny.rallumer(0)
	_ok(ny.nb_allumees() == 1 and not ny.recompense, "deux fois la même : une seule compte")
	var sv223: Dictionary = ys.serialize()
	_ok(((sv223.get("nyctals", {}) as Dictionary).get("allumees", []) as Array)[0] == true, "la partie retient les lanternes rallumées")
	for i223 in range(1, 5):
		ny.rallumer(i223)
	await _images(2)
	_ok(ny.recompense and inventory_v28.count("piece") == pieces223 + 40 and inventory_v28.count("lanterne_fee") >= 1, "la cinquième : Phosphore remercie (40 pièces, une lanterne de fée, des éclats)")
	_ok(int(_trouvailles_v218().get("lanternes_mycelia", 0)) == 1 and int(_trouvailles_v218().get("ysmara", 0)) == 1, "les habitants le sauront (leurs répliques en tiennent compte)")
	ys.load_data(sv223)
	await _att(0.3)
	_ok(ny.nb_allumees() == 1 and not ny.recompense and not (ny._lanternes[3][2] as OmniLight3D).visible, "recharger la partie d'avant : une seule lanterne brille")

	# --- la première visite, la nuit
	ny.visite = false
	place_player_v35(v223.points["allee_2"], Vector3.LEFT)
	await _att(1.5)
	_ok(ny.visite and int(_trouvailles_v218().get("mycelia", 0)) == 1, "entrer dans la ville : on la découvre")
	temps_v56.set_hour(23.0)
	await _att(1.0)
	_ok((v223._mats["lanterne"] as StandardMaterial3D).emission_energy_multiplier > 2.0, "la nuit, la ville luit plus fort")
	_ok(v223._lampes.size() >= 15 and (v223._lampes[0] as OmniLight3D).visible and (v223._lampes[0] as OmniLight3D).light_energy > 1.0, "ses lanternes sur pied et ses seuils éclairent le sol (%d lumières)" % v223._lampes.size())
	temps_v56.set_hour(10.0)

	# --- de retour chez nous, la ville dort
	ys.load_data({"lieu": "terre", "voyages": 2})
	await _att(0.5)
	_ok(not ny.visible and ny.process_mode == Node.PROCESS_MODE_DISABLED and not nacre223.is_visible_in_tree(), "chez nous : Mycélia et ses habitants dorment")
	ys.load_data({})
