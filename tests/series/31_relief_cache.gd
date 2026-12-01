## Ce que le relief cache n'est pas dessiné, V232 (occlusion_v232.gd) : après le début de la partie, le jeu
## taille un « cache » dans le relief des îles (par petits morceaux, sans à-coup) ; il est partout SOUS le
## vrai sol (sinon il cacherait ce qu'on voit) ; il n'y en a pas dans la mer, ni au-dessus de ce qui est sous
## terre ; il se pose d'un seul coup ; le réglage des Paramètres l'allume et l'éteint.
const NOM := "31_relief_cache"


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
	# --- rien au-dessus de ce qui est sous terre
	var sous232: int = 0
	var couverts232: int = 0
	var carres232: Dictionary = {}
	k232 = 0
	while k232 < v232.size():
		carres232[Vector2i(int(round(v232[k232].x / 10.0)), int(round(v232[k232].z / 10.0)))] = true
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
			if carres232.has(Vector2i(int(floor(c2_232.x / 10.0)), int(floor(c2_232.z / 10.0)))):
				couverts232 += 1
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
