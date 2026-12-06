## V249 : les boutiques de Néopolis, en relief (scripts/neo/boutiques_v249.gd, shaders/vitrine_v249 et les autres).
##   - elles sont posées : des centaines, sur les façades qui donnent sur une rue (et dans les ruelles des
##     Ruelles) ; chaque quartier a les siennes ; presque tous les métiers sont là, chacun avec son enseigne ;
##   - pas deux fois le même métier côte à côte, ni le même nom tout près ;
##   - les portes des tours (on y entre), les distributeurs, les bancs, les bacs : rien n'est recouvert ;
##   - ce qui est posé sur le trottoir ne gêne ni un passant (les chemins de neo_ville) ni quelqu'un qui
##     s'arrête ; devant les portes des boutiques, la place est libre ;
##   - on ne marche pas dans les devantures (le mur du rez-de-chaussée a sa collision), et l'on longe encore
##     tous les trottoirs essayés ;
##   - la nuit et l'heure arrivent jusqu'aux vitrines ; de près, le shader des tours ne peint plus les anciennes
##     vitrines ; chaque îlot a sa portée ; la construction reste rapide.
const NOM := "49_boutiques"


func _serie() -> void:
	var N: Node3D = neo_v94
	var B: Node = N.get("boutiques_v249")
	_ok(B != null and (B.boutiques as Array).size() > 300, "les boutiques sont posées (%d)" % (0 if B == null else (B.boutiques as Array).size()))
	if B == null:
		return
	var st249: Dictionary = B.stats
	print("NOTE les boutiques : %s" % str(st249))
	_ok(int(st249["ms"]) < 2500, "construites en %d ms (moins de 2,5 s, au chargement)" % int(st249["ms"]))
	var liste249: Array = B.boutiques
	# --- les quartiers, les métiers, les noms
	var par_q249: Dictionary = {}
	var par_m249: Dictionary = {}
	var ruelles249: int = 0
	var noms_ok249: bool = true
	var Atlas249 = load("res://scripts/neo/boutiques_atlas_v249.gd")
	for b in liste249:
		par_q249[str(b["quartier"])] = int(par_q249.get(str(b["quartier"]), 0)) + 1
		par_m249[str(b["metier"])] = int(par_m249.get(str(b["metier"]), 0)) + 1
		if bool(b["ruelle"]):
			ruelles249 += 1
		if not (Atlas249.NOMS as Dictionary).has(str(b["nom"])):
			noms_ok249 = false
			print("NOTE nom sans enseigne : %s" % str(b["nom"]))
	print("NOTE par quartier : %s" % str(par_q249))
	print("NOTE par métier : %s" % str(par_m249))
	_ok(par_q249.size() >= 5 and int(par_q249.get("ruelles", 0)) > 40 and int(par_q249.get("hauts", 0)) > 20, "chaque quartier a ses boutiques (%d quartiers)" % par_q249.size())
	_ok(ruelles249 > 20, "les ruelles des Ruelles ont les leurs (%d)" % ruelles249)
	_ok(par_m249.size() >= 22, "presque tous les métiers sont là (%d sur %d)" % [par_m249.size(), (B.METIERS as Dictionary).size()])
	_ok(noms_ok249, "chaque nom a son enseigne dans l'image des enseignes")
	# pas deux fois le même métier côte à côte ; pas deux fois le même nom à moins de 30 m
	var cote249: int = 0
	var voisins249: int = 0
	var proches249: int = 0
	for i in range(liste249.size()):
		var a: Dictionary = liste249[i]
		for j in range(i + 1, liste249.size()):
			var c: Dictionary = liste249[j]
			var d: float = (a["centre"] as Vector3).distance_to(c["centre"])
			if d > 30.0:
				continue
			# (« À LOUER » est écrit sur toutes les boutiques vides : ce n'est pas un nom)
			if str(a["nom"]) == str(c["nom"]) and str(a["metier"]) != "a_louer":
				proches249 += 1
				if d < 12.0:
					voisins249 += 1
					print("NOTE le même nom à %.1f m : %s" % [d, str(a["nom"])])
			if str(a["metier"]) == str(c["metier"]) and (a["n"] as Vector3).dot(c["n"]) > 0.9 and absf(float(a["s1"]) - float(c["s0"])) < 0.01 and absf(((a["centre"] as Vector3) - (c["centre"] as Vector3)).dot(a["n"])) < 0.1:
				cote249 += 1
	_ok(cote249 == 0, "pas deux fois le même métier côte à côte (%d)" % cote249)
	_ok(voisins249 == 0, "jamais deux fois le même nom à moins de 12 m (%d)" % voisins249)
	_ok(proches249 <= liste249.size() / 10, "rarement deux fois le même nom à moins de 30 m (%d sur %d boutiques ; des enseignes ont plusieurs boutiques)" % [proches249, liste249.size()])
	# --- les portes des tours : aucune boutique devant
	var couvertes249: int = 0
	var tours249: Array = N.tours.tours if N.get("tours") != null else []
	for t in tours249:
		var fp: Vector3 = t["face"]
		var fn: Vector3 = t["n"]
		for b in liste249:
			if (b["n"] as Vector3).dot(fn) < 0.9:
				continue
			var off: Vector3 = (b["centre"] as Vector3) - fp
			if absf(off.dot(fn)) > 0.6:
				continue
			var le: Vector3 = Vector3(fn.z, 0.0, -fn.x)
			var demi: float = (float(b["s1"]) - float(b["s0"])) * 0.5
			if absf(off.dot(le)) < demi + 1.6:
				couvertes249 += 1
				print("NOTE une boutique devant la porte de %s : %s" % [str(t.get("nom", "?")), str(b["nom"])])
	_ok(not tours249.is_empty() and couvertes249 == 0, "aucune boutique devant la porte d'une tour (%d tours)" % tours249.size())
	# --- devant les portes des boutiques : la place (pas d'obstacle à 0,8 m)
	var esp: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var bouchees249: int = 0
	var boule249 := SphereShape3D.new()
	boule249.radius = 0.28
	for b in liste249:
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = boule249
		q.collision_mask = 1
		q.transform = Transform3D(Basis(), (b["porte"] as Vector3) + (b["n"] as Vector3) * 0.85 + Vector3.UP * 0.6)
		if not esp.intersect_shape(q, 1).is_empty():
			bouchees249 += 1
	_ok(bouchees249 <= maxi(3, liste249.size() / 50), "devant les portes, la place est libre (%d portes encombrées sur %d)" % [bouchees249, liste249.size()])
	# --- la collision du rez-de-chaussée : on s'arrête devant la vitrine, pas dedans
	var arrets249: int = 0
	var essais249: int = 0
	for k in range(0, liste249.size(), maxi(1, liste249.size() / 25)):
		var b: Dictionary = liste249[k]
		var n: Vector3 = b["n"]
		var c0: Vector3 = (b["centre"] as Vector3) + Vector3.UP * 0.4
		var rq := PhysicsRayQueryParameters3D.create(c0 + n * 1.6, c0 - n * 0.4)
		rq.collision_mask = 1
		var h: Dictionary = esp.intersect_ray(rq)
		essais249 += 1
		if not h.is_empty():
			var d2: float = ((h["position"] as Vector3) - (b["centre"] as Vector3)).dot(n)
			if d2 > 0.08 and d2 < 0.3:
				arrets249 += 1
	_ok(arrets249 >= essais249 - 1, "on s'arrête devant les devantures (%d sur %d)" % [arrets249, essais249])
	# --- les chemins des passants : rien de posé dessus
	var v249: Node = N.ville
	var genes249: int = 0
	var vus249: int = 0
	var pts249: Dictionary = v249.points
	var cases249: Dictionary = {}
	for b in liste249:
		var kc: Vector2i = B._cle((b["centre"] as Vector3).x, (b["centre"] as Vector3).z)
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				cases249[Vector2i(kc.x + dx, kc.y + dz)] = true
	for a in v249.graph:
		for c in v249.graph[a]:
			if str(a) >= str(c) or not pts249.has(a) or not pts249.has(c):
				continue
			var pa: Vector3 = pts249[a]
			var pc: Vector3 = pts249[c]
			var l: float = pa.distance_to(pc)
			var nn: int = int(ceil(l / 0.8))
			for k in range(nn + 1):
				var p: Vector3 = pa.lerp(pc, float(k) / nn)
				# seulement près des boutiques
				if not cases249.has(B._cle(p.x, p.z)):
					continue
				vus249 += 1
				var q2 := PhysicsShapeQueryParameters3D.new()
				var sb := SphereShape3D.new()
				sb.radius = 0.22
				q2.shape = sb
				q2.collision_mask = 1
				q2.transform = Transform3D(Basis(), Vector3(p.x, N._ground(p.x - IleScript249.CENTER.x, p.z - IleScript249.CENTER.z).y + 0.6, p.z))
				for hit in esp.intersect_shape(q2, 4):
					var cs: Node = (hit["collider"] as Node)
					var shp: int = int(hit["shape"])
					var owner_id: int = (cs as CollisionObject3D).shape_find_owner(shp)
					var csn: Node = (cs as CollisionObject3D).shape_owner_get_owner(owner_id) as Node
					if csn != null and csn.has_meta("boutique_v249"):
						genes249 += 1
						print("NOTE un objet de boutique sur un chemin, en %s" % str(p))
	_ok(genes249 == 0, "rien de posé sur le chemin des passants (%d points vérifiés près des boutiques)" % vus249)
	# --- on longe encore les trottoirs (quelques-uns, dans chaque quartier)
	# (à 1,3 m des façades : entre ce que posent les boutiques et les réverbères)
	for e in [[-114.3, -40.0, -114.3, -70.0], [114.3, -20.0, 114.3, -50.0], [-65.6, 30.0, -65.6, 55.0], [-40.0, -114.3, -15.0, -114.3], [-40.0, 125.7, -15.0, 125.7]]:
		var a2: Vector3 = N._ground(float(e[0]), float(e[1]))
		var b2: Vector3 = N._ground(float(e[2]), float(e[3]))
		_ok(_voie_libre(a2, b2), "on longe le trottoir de (%.0f, %.0f) à (%.0f, %.0f)" % [float(e[0]), float(e[1]), float(e[2]), float(e[3])])
	# --- la nuit, l'heure, le shader des tours, la portée
	var vit249: ShaderMaterial = B.mats["vitrine"]
	B.regler(1.0, 22.0)
	_ok(absf(float(vit249.get_shader_parameter("nuit")) - 1.0) < 0.01 and absf(float(vit249.get_shader_parameter("heure")) - 22.0) < 0.01, "la nuit et l'heure arrivent jusqu'aux vitrines")
	N._lights_tick(_pos())
	_ok(absf(float(N.tours_mat.get_shader_parameter("boutiques_pres")) - float(B.PRES)) < 0.01, "de près, le shader des tours laisse la place aux boutiques (%.0f m)" % float(N.tours_mat.get_shader_parameter("boutiques_pres")))
	var portees249: bool = true
	var n_mi249: int = 0
	for mi in B.get_children():
		if mi is MeshInstance3D:
			n_mi249 += 1
			var g := mi as MeshInstance3D
			var demi2: float = Vector2(g.get_aabb().size.x, g.get_aabb().size.z).length() * 0.5
			if g.visibility_range_end < float(B.PRES) + demi2 or g.visibility_range_end > float(B.PRES) + demi2 + 60.0:
				portees249 = false
	_ok(n_mi249 > 20 and portees249, "chaque îlot a sa portée, plus loin que le shader (%d maillages)" % n_mi249)


const IleScript249 = preload("res://scripts/ile_neo_v94.gd")
