## V255 : les aiguilles de glace de la banquise d'Ysmara se brisent quand le Bourlingueur fonce dessus. Lancé
## assez vite (selon leur taille, de 24 à 41 km/h), il les brise : leur dessin s'efface, une souche reste, les
## morceaux volent, retombent, se couchent, puis fondent ; il passe, un peu ralenti. Trop lent, elles l'arrêtent
## (il cogne, ça craque) et il peut toujours reculer. Une aiguille brisée le reste quand sa tuile revient. Les
## morceaux et la souche rejouent exactement le massif (la même boîte).
const NOM := "95_ysmara_aiguilles"


func _serie() -> void:
	var ys255: Node3D = planete_v222
	var S255 = load("res://scripts/sensations_v225.gd")
	var niveau_avant255: String = str(S255.niveau)
	var choisi_avant255: bool = bool(S255.choisi)
	S255.choisir("normales", false)
	ys255.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	var rv255: Node3D = ys255.rover
	var dec255: Node3D = ys255.decor
	var D255: Dictionary = dec255.dessins_v255
	_ok(not D255.is_empty() and (D255["morceaux"] as Array).size() == 14, "une aiguille brisée est prête : une souche et %d morceaux (la grande lame en quatre, quatre lames moyennes, six éclats)" % (D255.get("morceaux", []) as Array).size())
	# --- les morceaux et la souche rejouent le massif (le même hasard, tiré dans le même ordre)
	var orig255: AABB = ((dec255._sortes["aiguille"] as Dictionary)["mesh"] as Mesh).get_aabb()
	var union255: AABB = (D255["souche"] as Mesh).get_aabb()
	for mo255 in D255["morceaux"]:
		var ab255: AABB = (mo255["mesh"] as Mesh).get_aabb()
		ab255.position += mo255["centre"] as Vector3
		union255 = union255.merge(ab255)
	var ecart255: float = 0.0
	for k255 in range(3):
		ecart255 = maxf(ecart255, absf(orig255.position[k255] - union255.position[k255]))
		ecart255 = maxf(ecart255, absf(orig255.end[k255] - union255.end[k255]))
	_ok(ecart255 < 0.4, "les morceaux et la souche rejouent le massif : la même boîte, à %.2f m près" % ecart255)
	_ok(rv255.seuil_aiguille(0.5) < 7.0 and rv255.seuil_aiguille(1.8) < float(rv255.V_MAX) - 1.0, "toutes se brisent sans turbo : %.0f km/h pour une petite, %.0f pour la plus grande" % [rv255.seuil_aiguille(0.5) * 3.6, rv255.seuil_aiguille(1.8) * 3.6])
	_ok(sfx_v50._variants("aiguille_brise").size() == 3 and sfx_v50._variants("aiguille_chute").size() == 3, "leurs sons : la glace qui vole en éclats, les morceaux qui retombent")

	# --- sur la banquise
	var p255: Vector3 = ys255.CENTRE + Vector3(46, 0, -792)
	p255.y = ys255.hauteur(p255.x, p255.z) + 0.3
	place_player_v35(p255, Vector3(0, 0, -1))
	dec255.tout_construire(p255)
	await _att(0.4)
	var toutes255: int = 0
	for kt255 in dec255.aiguilles_v255:
		toutes255 += (dec255.aiguilles_v255[kt255] as Array).size()
	_ok(toutes255 > 20, "sur la banquise : %d aiguilles de glace autour de nous" % toutes255)
	# une aiguille moyenne, avec un chemin dégagé pour y foncer
	var a255: Dictionary = {}
	var dir255 := Vector3.ZERO
	var mieux255: float = INF
	for kc255 in dec255.aiguilles_v255:
		for ac255 in dec255.aiguilles_v255[kc255]:
			var e255: float = float(ac255["ech"])
			var ap255: Vector3 = ac255["p"]
			var d0_255: float = Vector2(ap255.x - p255.x, ap255.z - p255.z).length()
			if e255 < 0.8 or e255 > 1.6 or d0_255 > mieux255:
				continue
			for j255 in range(8):
				var dj255 := Vector3(cos(j255 * TAU / 8.0), 0.0, sin(j255 * TAU / 8.0))
				var libre255: bool = true
				for u255 in range(-44, 14, 2):
					var q255: Vector3 = ap255 + dj255 * float(u255)
					if absf(ys255.hauteur(q255.x, q255.z) - ap255.y) > 2.5 or ys255.sol.dans_le_vide(q255.x, q255.z):
						libre255 = false
						break
					var b255: Dictionary = dec255.aiguille_touchee(Vector3(q255.x, ap255.y, q255.z), 3.2)
					if not b255.is_empty() and b255 != ac255:
						libre255 = false
						break
				if libre255:
					a255 = ac255
					dir255 = dj255
					mieux255 = d0_255
					break
	_ok(not a255.is_empty(), "une aiguille de taille moyenne, un chemin dégagé pour y foncer")
	if a255.is_empty():
		_ranger255(ys255, S255, niveau_avant255, choisi_avant255)
		return
	var ap2_255: Vector3 = a255["p"]
	var ech255: float = float(a255["ech"])
	var cap255: float = atan2(-dir255.x, -dir255.z)
	print("NOTE aiguille de taille %.2f, seuil %.1f m/s (%.0f km/h)" % [ech255, rv255.seuil_aiguille(ech255), rv255.seuil_aiguille(ech255) * 3.6])

	# --- trop lent : elle l'arrête (il cogne, ça craque), rien ne casse
	var depart255: Vector3 = ap2_255 - dir255 * 16.0
	rv255.poser(depart255.x, depart255.z, cap255)
	rv255.vitesse = 0.0
	var craque0_255: int = int(sfx_v50.played.get("glace_craque", 0))
	var arrete255: bool = false
	for i255 in range(900):
		rv255.gaz = 0.18
		rv255.volant = 0.0
		rv255.avancer(1.0 / 60.0)
		if str(rv255.bloque) == "glace":
			arrete255 = true
			break
	var dist_lent255: float = Vector2(rv255.global_position.x - ap2_255.x, rv255.global_position.z - ap2_255.z).length()
	_ok(arrete255 and not bool(a255["cassee"]), "à 13 km/h, l'aiguille l'arrête à %.1f m de son cœur (bloqué : « %s »), elle tient" % [dist_lent255, str(rv255.bloque)])
	_ok(dist_lent255 > 2.6 * ech255 and dist_lent255 < 2.6 * ech255 + 4.2, "il s'arrête contre elle, pas au travers (%.1f m, son cœur fait %.1f m)" % [dist_lent255, 2.6 * ech255])
	_ok(int(sfx_v50.played.get("glace_craque", 0)) > craque0_255, "il la cogne : la glace craque")
	var avant_recul255: float = dist_lent255
	for i255r in range(90):
		rv255.gaz = -1.0
		rv255.avancer(1.0 / 60.0)
	rv255.gaz = 0.0
	var dist_recul255: float = Vector2(rv255.global_position.x - ap2_255.x, rv255.global_position.z - ap2_255.z).length()
	_ok(dist_recul255 > avant_recul255 + 2.0 and str(rv255.bloque) == "", "il peut toujours reculer (%.1f m → %.1f m)" % [avant_recul255, dist_recul255])

	# --- assez vite : elle vole en éclats, il passe
	depart255 = ap2_255 - dir255 * 40.0
	rv255.poser(depart255.x, depart255.z, cap255)
	var v0_255: float = minf(rv255.seuil_aiguille(ech255) + 4.0, float(rv255.V_MAX))
	rv255.vitesse = v0_255
	var n0_255: int = int(dec255.brisees_v255)
	var brise0_255: int = int(sfx_v50.played.get("aiguille_brise", 0))
	var juste_avant255: float = 0.0
	var juste_apres255: float = -1.0
	var bloque_glace255: bool = false
	var passe255: float = -99.0
	for i255f in range(600):
		rv255.gaz = 1.0
		rv255.volant = 0.0
		var avant_pas255: float = absf(float(rv255.vitesse))
		rv255.avancer(1.0 / 60.0)
		if str(rv255.bloque) == "glace":
			bloque_glace255 = true
		if juste_apres255 < 0.0 and int(dec255.brisees_v255) > n0_255:
			juste_avant255 = avant_pas255
			juste_apres255 = absf(float(rv255.vitesse))
		passe255 = (rv255.global_position - ap2_255).dot(dir255)
		if passe255 > 10.0:
			break
	_ok(bool(a255["cassee"]) and int(dec255.brisees_v255) == n0_255 + 1, "à %.0f km/h : l'aiguille est brisée" % (juste_avant255 * 3.6))
	_ok(not bloque_glace255 and passe255 > 10.0, "il passe : %.0f m au-delà (jamais arrêté)" % passe255)
	_ok(juste_apres255 > juste_avant255 * 0.6 and juste_apres255 < juste_avant255 - 0.5, "le choc le ralentit un peu : %.0f → %.0f km/h" % [juste_avant255 * 3.6, juste_apres255 * 3.6])
	_ok(int(sfx_v50.played.get("aiguille_brise", 0)) == brise0_255 + 1, "on l'entend voler en éclats")
	# (sans écran, la carte graphique factice ne retient pas les places d'un MultiMesh : on lit ce que le décor
	# lui a donné)
	var sc255: float = (a255.get("cache", Transform3D()) as Transform3D).basis.x.length()
	_ok(sc255 < 0.01 and is_instance_valid(a255["mmi"]), "son dessin s'efface (rétréci à %.3f, sous la neige)" % sc255)
	var tuile255: Node3D = a255["tuile"]
	var souche255: Node = tuile255.get_node_or_null("Souche_" + str(a255["cle"]))
	_ok(souche255 is MeshInstance3D and (souche255 as MeshInstance3D).global_position.distance_to(ap2_255) < 0.01, "une souche reste à sa place (les pieds brisés, les blocs)")
	var deb255: Node = tuile255.get_node_or_null("Eclats_" + str(a255["cle"]))
	_ok(deb255 != null and (deb255.pieces as Array).size() == 14 and (deb255.grele as Array).size() == 28 and deb255.poudre != null and bool(deb255.poudre.emitting), "les morceaux volent : 14 gros, 28 petits, de la poudre de givre")
	_ok(dec255.aiguille_touchee(Vector3(ap2_255.x, ap2_255.y, ap2_255.z), 0.5).is_empty() or dec255.aiguille_touchee(Vector3(ap2_255.x, ap2_255.y, ap2_255.z), 0.5) != a255, "brisée, elle n'arrête plus personne")
	if deb255 != null:
		# les morceaux partent devant, retombent, se couchent
		var y_haut255: float = 0.0
		for pc255 in deb255.pieces:
			y_haut255 = maxf(y_haut255, (pc255["n"] as Node3D).position.y - ap2_255.y)
		for i255d in range(480):
			deb255.avancer_v255(1.0 / 60.0)
		var dessous255: int = 0
		var couches255: int = 0
		var devant255: float = 0.0
		for pc2_255 in deb255.pieces:
			var n255: Node3D = pc2_255["n"]
			var ys_255: float = ys255.hauteur(n255.position.x, n255.position.z)
			if n255.position.y - float(pc2_255["r"]) * 0.7 < ys_255 - 0.3:
				dessous255 += 1
			if bool(pc2_255["pose"]):
				couches255 += 1
			devant255 += (n255.position - ap2_255).dot(dir255) / 14.0
		_ok(dessous255 == 0, "aucun morceau ne passe sous la neige (%d)" % dessous255)
		_ok(couches255 >= 12, "après 8 s, %d morceaux sur 14 sont retombés et glissent ou dorment" % couches255)
		_ok(devant255 > 3.0, "ils sont partis devant (en moyenne à %.1f m dans le sens du 4x4)" % devant255)
		_ok(int(deb255.sons) >= 1 and int(deb255.sons) <= 3, "les gros morceaux sonnent en retombant (%d fois, au plus trois)" % int(deb255.sons))
		print("NOTE le plus haut morceau au départ : %.1f m ; chassés par le 4x4 : %d" % [y_haut255, int(deb255.chasses)])
		for i255e in range(600):
			deb255.avancer_v255(1.0 / 60.0)
			if deb255.is_queued_for_deletion():
				break
		_ok(deb255.is_queued_for_deletion(), "puis ils fondent dans la neige et s'en vont (au bout de %.0f s)" % float(deb255.t))
	await _att(0.2)

	# --- brisée, elle le reste quand sa tuile revient
	dec255.vider()
	dec255.tout_construire(p255)
	var revue255: Dictionary = {}
	for kr255 in dec255.aiguilles_v255:
		for ar255 in dec255.aiguilles_v255[kr255]:
			if str(ar255["cle"]) == str(a255["cle"]):
				revue255 = ar255
	_ok(not revue255.is_empty() and bool(revue255["cassee"]) and (revue255["tuile"] as Node).get_node_or_null("Souche_" + str(a255["cle"])) != null, "sa tuile revient : elle est toujours brisée, sa souche est là")

	# --- en plein saut, au-dessus de la pointe : rien ; au sol : touchée
	var autre255: Dictionary = {}
	for ko255 in dec255.aiguilles_v255:
		for ao255 in dec255.aiguilles_v255[ko255]:
			if not bool(ao255["cassee"]):
				autre255 = ao255
				break
		if not autre255.is_empty():
			break
	var op255: Vector3 = autre255["p"]
	var oe255: float = float(autre255["ech"])
	_ok(not dec255.aiguille_touchee(op255 + Vector3(1, 0.5, 0), 1.45).is_empty() and dec255.aiguille_touchee(op255 + Vector3(1, dec255.HAUT_AIGUILLE * oe255 + 1.0, 0), 1.45).is_empty(), "au ras du sol on la touche ; en plein saut, au-dessus de sa pointe, on passe")

	# --- ce que ça coûte
	var t0_255: int = Time.get_ticks_usec()
	for i255c in range(1000):
		dec255.aiguille_touchee(p255 + Vector3(float(i255c % 40), 0.0, floorf(float(i255c) / 40.0)), 1.45)
	var us255: float = float(Time.get_ticks_usec() - t0_255) / 1000.0
	_ok(us255 < 40.0, "chercher l'aiguille qu'on touche : %.1f µs (deux fois par image)" % us255)
	var t1_255: int = Time.get_ticks_usec()
	var deb2_255: Node3D = dec255.briser_aiguille(autre255, Vector3(1, 0, 0), 12.0, self, rv255)
	var ms255: float = float(Time.get_ticks_usec() - t1_255) / 1000.0
	_ok(deb2_255 != null and ms255 < 8.0, "briser une aiguille : %.2f ms" % ms255)
	_ranger255(ys255, S255, niveau_avant255, choisi_avant255)


func _ranger255(ys: Node3D, S, niveau_avant: String, choisi_avant: bool) -> void:
	ys.rappeler_rover()
	ys.load_data({})
	if choisi_avant:
		S.choisir(niveau_avant)
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(S.FICHIER))
		S.niveau = "normales"
		S.choisi = false
