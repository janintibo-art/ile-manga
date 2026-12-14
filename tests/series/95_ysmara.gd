## V222 : Ysmara, la planète plate des Lumens. Le Vaisseau des Lumens attend au Spatioport d'Astralys ; on
## monte (deux fois E) ; le voyage : il s'élève, le joueur reste à bord ; au saut, notre monde s'endort (ses
## décors invisibles et arrêtés, ses collisions retirées ; le héros, l'inventaire, l'interface restent) et
## Ysmara se construit (son sol, son ciel, ses décors) ; l'arrivée au cratère ; le sol porte le joueur, à la
## hauteur de la carte ; les cinq régions ; les décors autour du joueur ; tomber dans le vide ramène au
## dernier endroit sûr ; ni voyage rapide ni aéronef depuis Ysmara ; la sauvegarde ; le retour réveille notre
## monde, tel qu'il était.
const NOM := "95_ysmara"


func _attendre_lieu222(l222: String, max222: float) -> bool:
	var t222: float = 0.0
	while t222 < max222:
		if str(planete_v222.lieu) == l222:
			return true
		await _att(0.25)
		t222 += 0.25
	return str(planete_v222.lieu) == l222


func _serie() -> void:
	var ys: Node3D = planete_v222
	_ok(ys != null and ys.is_inside_tree(), "Ysmara existe (planete_v222)")
	_ok(str(ys.lieu) == "terre" and not ys.construite, "au départ, on est chez nous ; Ysmara n'est pas construite (elle ne coûte rien)")
	var aire222: Vector3 = ys.aire_terre()
	var v222: Node3D = ys.voyage.vaisseau
	_ok(v222.visible and v222.global_position.distance_to(aire222) < 1.0, "le Vaisseau des Lumens attend sur l'aire d'envol d'Astralys (%s)" % str(aire222.snapped(Vector3.ONE)))
	var ids222: Array = []
	for it222 in donjon_v35._interactions:
		ids222.append(str(it222.get("id", "")))
	_ok("ysmara_partir" in ids222 and "ysmara_rentrer" in ids222, "on peut y monter (E), et en revenir")

	# --- monter à bord
	place_player_v35(aire222 + Vector3(6.0, 0.2, 0.0), Vector3.LEFT)
	await _att(1.0)
	_ok(donjon_v35.prompt(_pos()).contains("Ysmara"), "près du vaisseau : « %s »" % donjon_v35.prompt(_pos()))
	ys.demander_depart()
	_ok(str(ys.lieu) == "terre", "une première fois : Ionie explique, on ne part pas encore")
	ys.demander_depart()
	_ok(str(ys.lieu) == "aller" and ys.voyage.en_cours, "une seconde fois : le vaisseau décolle")
	var elfes222: Node3D = get_node_or_null("Elfes_v41")
	Engine.time_scale = 3.0
	await _att(7.0)
	var pv222: Vector3 = v222.global_position
	_ok(pv222.y > aire222.y + 10.0, "il s'élève (%.0f m au-dessus de l'aire)" % (pv222.y - aire222.y))
	_ok(_pos().distance_to(v222.place_passager()) < 1.5, "le joueur est à bord, sous le dôme")
	var t222: float = 0.0
	while not ys.terre_endormie() and t222 < 30.0:
		await _att(0.25)
		t222 += 0.25
	Engine.time_scale = 1.0
	# (Ysmara s'affiche à l'image qui suit le sommeil de notre monde : on la laisse passer)
	await _images(3)
	_ok(ys.terre_endormie(), "au saut, notre monde s'endort (%d morceaux)" % ys._endormis.size())
	_ok(v222.global_position.y > 3000.0, "c'était haut dans le ciel (%.0f m)" % v222.global_position.y)
	# (V262 : « notre monde s'éloigne » se juge sur la course du vaisseau, pas sur l'instant où l'on mesure :
	# quand la machine est chargée, le saut dure plus longtemps et le vaisseau, mesuré trop tard, redescendait
	# déjà vers Ysmara. On compare le sommet de la course et le saut, et l'on vérifie qu'on est loin du départ.)
	var tc222: Vector3 = ys.voyage.TERRE_CENTRE
	var d_depart222: float = ys.voyage.position_a(0.0).distance_to(tc222)
	var d_saut222: float = ys.voyage.position_a(float(ys.voyage._t_saut)).distance_to(tc222)
	var d_sommet222: float = ys.voyage.position_a(float(ys.voyage._temps[4])).distance_to(tc222)
	if elfes222 != null:
		_ok(not elfes222.visible and elfes222.process_mode == Node.PROCESS_MODE_DISABLED, "le pays des elfes : invisible, arrêté")
	_ok(hero_v28.process_mode != Node.PROCESS_MODE_DISABLED and inventory_v28.process_mode != Node.PROCESS_MODE_DISABLED, "le héros et son sac restent éveillés")
	_ok(ys.construite and ys.sol.visible and ys.sol.pret, "Ysmara est construite pendant le voyage")
	var we222: WorldEnvironment = ys._we
	_ok(we222 != null and we222.environment == ys.ciel.env, "son ciel remplace le nôtre")
	_ok(ys.voyage.terre != null and ys.voyage.terre.visible, "notre monde vu de l'espace : un disque d'océan et d'îles")
	# (V271 : on attend que le vaisseau y soit, au plus 30 s de jeu, au lieu de 6 s fixes : quand la machine
	# est chargée, la montée prend plus d'images ; mesuré : 1 361 à 5 582 m après 6 s, en V270 comme en V271)
	Engine.time_scale = 3.0
	var te271: float = 0.0
	while not (ys.ciel.espace > 0.9 and v222.global_position.y > 7000.0) and te271 < 30.0:
		await _att(0.5)
		te271 += 0.5
	Engine.time_scale = 1.0
	_ok(ys.ciel.espace > 0.9 and v222.global_position.y > 7000.0, "dans l'espace (%.0f m, espace %.2f, après %.1f s)" % [v222.global_position.y, ys.ciel.espace, te271])
	Engine.time_scale = 3.0
	await _att(3.0)
	var d_ici222: float = v222.global_position.distance_to(tc222)
	_ok(d_sommet222 > d_saut222 + 1000.0 and d_ici222 > d_depart222 + 5000.0, "notre monde s'éloigne (au saut %.0f m, au sommet %.0f m ; ici %.0f m, au départ %.0f m)" % [d_saut222, d_sommet222, d_ici222, d_depart222])
	var arrive222: bool = await _attendre_lieu222("ysmara", 70.0)
	Engine.time_scale = 1.0
	_ok(arrive222, "le vaisseau se pose sur Ysmara")
	await _att(1.5)

	# --- sur Ysmara
	var p222: Vector3 = _pos()
	var g222: float = ys.hauteur(p222.x, p222.z)
	_ok(Vector2(p222.x - ys.CENTRE.x, p222.z - ys.CENTRE.z).length() < 40.0, "au cratère des Arrivées, près du vaisseau")
	_ok(absf(p222.y - g222) < 0.6, "debout sur le sol d'Ysmara (%.2f m au-dessus)" % (p222.y - g222))
	_ok(is_equal_approx(_height_at(p222.x + 30.0, p222.z - 20.0), ys.hauteur(p222.x + 30.0, p222.z - 20.0)), "le jeu prend la hauteur d'Ysmara")
	_ok(ys.decor.instances > 100 and ys.decor.construites > 4, "ses décors sont posés autour (%d choses, %d tuiles)" % [ys.decor.instances, ys.decor.construites])
	await _att(2.0)
	_ok(absf(_pos().y - g222) < 0.6, "deux secondes après, toujours debout (le sol a ses collisions)")
	for r222 in [["glace", Vector3(100, 0, -900)], ["recifs", Vector3(900, 0, 0)], ["desert", Vector3(0, 0, 900)], ["jungle", Vector3(-900, 0, 0)], ["centre", Vector3(0, 0, 40)]]:
		var q222: Vector3 = ys.CENTRE + (r222[1] as Vector3)
		_ok(ys.sol.nom_region(q222.x, q222.z) == str(r222[0]), "%s : %s" % [str(r222[0]), ys.sol.nom_region(q222.x, q222.z)])
	_ok(ys.sol.dans_le_vide(ys.CENTRE.x + 2300.0, ys.CENTRE.z), "au-delà du bord : le vide")
	# marcher dans la jungle
	var j222: Vector3 = ys.CENTRE + Vector3(-700, 0, 60)
	j222.y = ys.hauteur(j222.x, j222.z) + 0.3
	place_player_v35(j222, Vector3.LEFT)
	await _att(2.5)
	_ok(absf(_pos().y - ys.hauteur(_pos().x, _pos().z)) < 0.6, "dans la jungle, on tient debout (%.2f m)" % (_pos().y - ys.hauteur(_pos().x, _pos().z)))
	_ok(ys.decor.en_attente() < 40, "les décors suivent le joueur (%d tuiles à construire)" % ys.decor.en_attente())
	await _att(1.0)
	# tomber dans le vide
	var sur222: Vector3 = ys._sur
	var b222: Vector3 = ys.CENTRE + Vector3(-2010, 0, 0)
	place_player_v35(Vector3(b222.x - 40.0, ys.CENTRE.y - 20.0, b222.z), Vector3.LEFT)
	await _att(3.0)
	_ok(_pos().distance_to(sur222) < 3.0, "tombé dans le vide : ramené au dernier endroit sûr")
	# ni voyage rapide, ni aéronef
	_ok(not teleport_v58.go("village"), "pas de voyage rapide vers nos lieux depuis Ysmara")
	# la sauvegarde
	var sv222: Dictionary = ys.serialize()
	_ok(str(sv222.get("lieu", "")) == "ysmara" and int(sv222.get("voyages", 0)) == 1, "la partie sait qu'on est sur Ysmara (%s)" % str(sv222))
	ys.load_data(sv222)
	await _att(0.5)
	_ok(str(ys.lieu) == "ysmara" and ys.terre_endormie(), "recharger la partie : on reste sur Ysmara")

	# --- le retour
	place_player_v35(ys.AIRE + Vector3(6.0, 0.1, 0.0), Vector3.LEFT)
	await _att(1.0)
	ys.demander_retour()
	ys.demander_retour()
	_ok(str(ys.lieu) == "retour", "le vaisseau repart vers chez nous")
	Engine.time_scale = 3.0
	var revenu222: bool = await _attendre_lieu222("terre", 70.0)
	Engine.time_scale = 1.0
	_ok(revenu222, "de retour")
	await _att(1.0)
	_ok(not ys.terre_endormie(), "notre monde s'est réveillé")
	if elfes222 != null:
		_ok(elfes222.visible and elfes222.process_mode != Node.PROCESS_MODE_DISABLED, "le pays des elfes : visible, il vit")
	_ok(we222.environment != ys.ciel.env and not ys.sol.visible, "notre ciel est revenu ; Ysmara est cachée")
	_ok(_pos().distance_to(aire222) < 16.0, "posé à Astralys, près du vaisseau")
	_ok(absf(_height_at(10.0, 20.0) - _height_land_v55_ou(10.0, 20.0)) < 0.01, "le jeu reprend la hauteur de notre monde")
	ys.load_data({})
	_ok(str(ys.lieu) == "terre", "une nouvelle partie commence chez nous")


func _height_land_v55_ou(x222: float, z222: float) -> float:
	return maxf(_height_land_v55(x222, z222), mer_v55.seabed(x222, z222)) if mer_v55 != null else _height_land_v55(x222, z222)
