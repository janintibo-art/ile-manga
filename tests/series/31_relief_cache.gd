## Ce que le relief cache n'est pas dessiné, V232 (occlusion_v232.gd) : après le début de la partie, le jeu
## taille un « cache » dans le relief des îles (par petits morceaux, sans à-coup) ; il est partout SOUS le
## vrai sol (sinon il cacherait ce qu'on voit) ; il n'y en a pas dans la mer, ni au-dessus de ce qui est sous
## terre ; il se pose d'un seul coup ; le réglage des Paramètres l'allume et l'éteint. V248 : ce qui arrive
## sous terre après la pose (un donjon bâti à la première visite) le troue aussi.
const NOM := "31_relief_cache"


## Ce maillage est-il un morceau de personnage (porté par un squelette, accroché à un os) ?
func _personnage232(mi232b: Node) -> bool:
	var n232: Node = mi232b
	for k232b in range(10):
		n232 = n232.get_parent()
		if n232 == null or n232 == self:
			return false
		if n232 is Skeleton3D or n232 is BoneAttachment3D or str(n232.name).begins_with("PNJ_"):
			return true
	return false


func _serie() -> void:
	_ok(occlusion_v232 != null, "le jeu sait ne pas dessiner ce que le relief cache")
	if occlusion_v232 == null:
		return
	var oc232: Node = occlusion_v232
	var actif_avant232: bool = oc232.actif
	var garde232: int = 0
	var pire232: float = 0.0
	while not oc232.pret and garde232 < 9000:
		var t232: int = Time.get_ticks_usec()
		await get_tree().physics_frame
		pire232 = maxf(pire232, float(Time.get_ticks_usec() - t232) / 1000.0)
		garde232 += 1
	_ok(oc232.pret, "le cache se termine (%d ms de travail en %d pas)" % [int(oc232.ms_total), garde232])
	_ok(oc232.dalles_terre > 100 and oc232.triangles > 8000, "il couvre les îles (%d dalles de terre, %d triangles)" % [oc232.dalles_terre, oc232.triangles])
	_ok(oc232.triangles < 200000, "il reste grossier (%d triangles : le processeur le parcourt à chaque image)" % oc232.triangles)
	print("NOTE le cache : %d points où le sol n'est pas plein, %d objets sous terre ; le pas le plus long pendant la construction : %.0f ms" % [oc232.trous_sol, oc232.trous_objets, pire232])
	_ok(oc232.cache != null and oc232.cache.get_parent() == self and oc232.cache.occluder is ArrayOccluder3D, "il est posé d'un seul coup, dans le monde")
	if oc232.cache == null:
		return
	# --- partout sous le vrai sol, jamais dans la mer
	var v232: PackedVector3Array = (oc232.cache.occluder as ArrayOccluder3D).vertices
	var dessus232: int = 0
	var mer232: int = 0
	var pire_ecart232: float = INF
	var k232: int = 0
	while k232 < v232.size():
		for c232 in range(4):
			var p232: Vector3 = v232[k232 + c232]
			var sol232: float = float(_height_land_v55(p232.x, p232.z))
			pire_ecart232 = minf(pire_ecart232, sol232 - p232.y)
			if p232.y > sol232 - 0.5:
				dessus232 += 1
			if p232.y <= 0.5:
				mer232 += 1
		# le milieu du carré aussi (là où le cache s'écarte le plus de ses coins)
		var m232: Vector3 = (v232[k232] + v232[k232 + 1] + v232[k232 + 2] + v232[k232 + 3]) * 0.25
		if m232.y > float(_height_land_v55(m232.x, m232.z)) - 0.3:
			dessus232 += 1
		k232 += 4 * 7
	_ok(dessus232 == 0, "le cache est partout sous le vrai sol (au plus près : %.2f m dessous)" % pire_ecart232)
	_ok(mer232 == 0, "la mer ne cache rien")
	# --- le sol est plein sous chaque carré contrôlé (un rayon vertical le touche)
	var esp232: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var vides232: int = 0
	var vus232: int = 0
	k232 = 0
	while k232 < v232.size():
		var a232: Vector3 = v232[k232]
		var h232: float = float(_height_land_v55(a232.x, a232.z))
		var r232: Dictionary = esp232.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(a232.x, h232 + 1.2, a232.z), Vector3(a232.x, h232 - 5.0, a232.z)))
		vus232 += 1
		if r232.is_empty() or float((r232["position"] as Vector3).y) < a232.y:
			vides232 += 1
		k232 += 4 * 23
	_ok(vides232 == 0, "sous les carrés du cache, le sol est plein (%d contrôlés)" % vus232)
	# --- V248 : ce qui arrive sous terre APRÈS la pose troue le cache aussi (un donjon bâti à la première
	# visite, une cave creusée plus tard). On pose une caisse à 8 m sous le sol, au milieu d'un carré du cache
	# entouré de carrés (trois de chaque côté) : les carrés au-dessus d'elle et à 15 m autour s'en vont.
	_ok(oc232.has_method("a_jour") and oc232.get("_ou") != null and (oc232._ou as Dictionary).size() * 2 == oc232.triangles, "le cache sait où sont ses carrés (%d carrés, %d triangles)" % [(oc232._ou as Dictionary).size(), oc232.triangles])
	var ou248: Dictionary = oc232._ou
	var choisi248 := Vector2i(999999, 999999)
	for cle248 in ou248:
		var plein248: bool = true
		for dz248 in range(-3, 4):
			for dx248 in range(-3, 4):
				if not ou248.has((cle248 as Vector2i) + Vector2i(dx248, dz248)):
					plein248 = false
					break
			if not plein248:
				break
		if plein248:
			choisi248 = cle248
			break
	if _note(choisi248.x != 999999, "un carré du cache entouré de carrés existe"):
		var avant248: int = oc232.trous_tard
		var tri248: int = oc232.triangles
		var x248: float = float(choisi248.x) * 10.0 + 5.0
		var z248: float = float(choisi248.y) * 10.0 + 5.0
		var caisse248 := MeshInstance3D.new()
		caisse248.name = "Caisse_sous_terre_248"
		var bm248 := BoxMesh.new()
		bm248.size = Vector3(2.0, 2.0, 2.0)
		caisse248.mesh = bm248
		add_child(caisse248)
		caisse248.global_position = Vector3(x248, float(_height_land_v55(x248, z248)) - 8.0, z248)
		var g248: int = 0
		while g248 < 80 and (oc232.trous_tard == avant248 or not oc232.a_jour()):
			g248 += 1
			await _att(0.25)
		var reste248: int = 0        # les carrés encore là, à deux carrés ou moins de la caisse
		var bord248: int = 0         # ceux de la couronne suivante : ils doivent rester
		for dz248b in range(-3, 4):
			for dx248b in range(-3, 4):
				if ou248.has(choisi248 + Vector2i(dx248b, dz248b)):
					if maxi(absi(dx248b), absi(dz248b)) <= 2:
						reste248 += 1
					else:
						bord248 += 1
		_ok(oc232.trous_tard > avant248 and reste248 == 0 and bord248 == 24 and oc232.triangles <= tri248 - 50, "une caisse posée à 8 m sous le sol après coup : les 25 carrés du cache au-dessus et autour sont retirés, les suivants restent (%d encore là, %d autour, %d triangles de moins, en %.1f s)" % [reste248, bord248, tri248 - oc232.triangles, 0.25 * g248])
		# le cache du moteur a été reposé : ses carrés retirés sont réduits à un point, les autres n'ont pas bougé
		var v248: PackedVector3Array = (oc232.cache.occluder as ArrayOccluder3D).vertices
		var nuls248: int = 0
		var k248: int = 0
		while k248 < v248.size():
			if v248[k248 + 1] == v248[k248] and v248[k248 + 2] == v248[k248] and v248[k248 + 3] == v248[k248]:
				nuls248 += 1
			k248 += 4
		@warning_ignore("integer_division")
		_ok(v248.size() == v232.size() and nuls248 >= 25 and nuls248 == v248.size() / 4 - ou248.size(), "le cache du moteur est reposé avec ses trous (%d carrés réduits à un point sur %d)" % [nuls248, v248.size() / 4])
		caisse248.queue_free()
	# --- rien au-dessus de ce qui est sous terre (ce qui est arrivé depuis la pose a été regardé)
	var g232b: int = 0
	while g232b < 120 and not oc232.a_jour():
		g232b += 1
		await _att(0.25)
	v232 = (oc232.cache.occluder as ArrayOccluder3D).vertices
	var sous232: int = 0
	var couverts232: int = 0
	var carres232: Dictionary = {}
	k232 = 0
	while k232 < v232.size():
		# (V248 : on garde la hauteur du cache à cet endroit, à son point le plus bas ; un carré retiré après la
		# pose est réduit à un point)
		if v232[k232 + 1] != v232[k232]:
			carres232[Vector2i(int(round(v232[k232].x / 10.0)), int(round(v232[k232].z / 10.0)))] = minf(minf(v232[k232].y, v232[k232 + 1].y), minf(v232[k232 + 2].y, v232[k232 + 3].y))
		k232 += 4
	for g232 in find_children("*", "MeshInstance3D", true, false):
		var mi232 := g232 as MeshInstance3D
		if mi232.mesh == null:
			continue
		var b232: AABB = mi232.global_transform * mi232.get_aabb()
		var c2_232: Vector3 = b232.get_center()
		if absf(c2_232.x) > 3100.0 or absf(c2_232.z) > 3100.0 or Vector2(b232.size.x, b232.size.z).length() >= 150.0:
			continue
		var s232: float = float(_height_land_v55(c2_232.x, c2_232.z))
		if s232 > 0.6 and b232.end.y < s232 - 2.0:
			sous232 += 1
			# V248 : couvert, c'est avoir le cache AU-DESSUS de soi (avant, on comptait tout objet sous le sol
			# d'un carré du cache, même au pied d'une falaise où le cache passe bien plus bas : la cabine du
			# téléphérique de Cliquetis, en route, faisait échouer la série une fois sur deux en groupe). Et
			# un personnage rangé sous terre (un habitant rentré chez lui, caché) n'est pas un décor.
			var cle232 := Vector2i(int(floor(c2_232.x / 10.0)), int(floor(c2_232.z / 10.0)))
			if carres232.has(cle232) and b232.end.y < float(carres232[cle232]) and not _personnage232(mi232):
				couverts232 += 1
				if couverts232 <= 6:
					print("31_relief_cache : sous le cache : %s %s, %s" % [str(mi232.get_path()).right(120), str(c2_232.snapped(Vector3.ONE)), "visible" if mi232.is_visible_in_tree() else "caché"])
	_ok(couverts232 == 0, "aucun carré du cache au-dessus de ce qui est sous terre (%d objets sous terre)" % sous232)
	# --- le réglage
	oc232.actif = true
	oc232.appliquer()
	_ok(get_viewport().use_occlusion_culling and oc232.cache.visible and oc232.libelle() == "Relief qui cache : oui", "allumé : le moteur s'en sert")
	oc232.actif = false
	oc232.appliquer()
	_ok(not get_viewport().use_occlusion_culling and oc232.libelle() == "Relief qui cache : non", "éteint dans les Paramètres : tout est dessiné comme avant")
	oc232.actif = actif_avant232
	oc232.appliquer()
