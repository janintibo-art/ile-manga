## V251 : la circulation de Néopolis et les Néo-Auto (neo/circulation_v251, neo/neo_auto_v251, neo/voitures_v251).
##   - le graphe des rues : toutes les voies sur la chaussée, à droite ; aucune dans le Boulevard piéton ;
##     rien ne barre une voie (piliers, escaliers, bornes) ; les bornes ferment le Boulevard piéton ;
##   - les feux : la circulation et les lentilles suivent la même horloge ;
##   - les voitures : elles apparaissent autour du joueur, roulent, s'arrêtent au rouge, ne se chevauchent
##     jamais, restent sur la chaussée, freinent devant un piéton, devant le joueur (et klaxonnent), devant la
##     Néo-Auto ; avancer leur coûte peu ;
##   - les Néo-Auto : chaque station a ses trois voitures, ses places libres, sa borne ; on en prend une, on
##     sort de la station jusqu'à la chaussée sans rien heurter, on file sur la rue, on s'arrête devant un
##     mur (un choc), le champ de sécurité freine devant un piéton, on ne va pas sur l'eau ; on descend à
##     côté ; laissée là, elle rentre seule ; téléporté au volant, on la lâche ;
##   - les modèles : chacun a ses surfaces, des proportions de voiture.
const NOM := "49_circulation"
const IleS251 = preload("res://scripts/ile_neo_v94.gd")
const KitS251 = preload("res://scripts/neo_kit_v94.gd")
const VS251 = preload("res://scripts/neo/voitures_v251.gd")


func _serie() -> void:
	var C: Node = neo_v94.get("circulation_v251")
	var A: Node = neo_v94.get("neo_auto_v251")
	_ok(C != null and A != null, "la circulation et les Néo-Auto sont là")
	if C == null or A == null:
		return
	# --- le graphe
	var voies251: Array = C.aretes
	var hors251: int = 0
	var pieton251: int = 0
	var gauche251: int = 0
	for e in voies251:
		for t in [0.0, 0.5, 1.0]:
			var p: Vector3 = (e["p0"] as Vector3).lerp(e["p1"], t)
			var l: Vector2 = IleS251.L(p.x, p.z)
			if not IleS251.on_road(l.x, l.y):
				hors251 += 1
			if absf(l.x) < 6.0 and l.y > C.PIETON_Z0 and l.y < C.PIETON_Z1:
				pieton251 += 1
		# à droite : le côté de la voie, vu dans le sens où l'on roule
		var r: Vector3 = e["r"]
		var cen: Vector3 = C.centre(e["a"])
		if ((e["p0"] as Vector3) - cen).dot(r) < 0.5:
			gauche251 += 1
	_ok(voies251.size() > 150 and (C.noeuds as Dictionary).size() == 49, "les rues : %d voies, %d carrefours" % [voies251.size(), (C.noeuds as Dictionary).size()])
	_ok(hors251 == 0, "toutes les voies sont sur la chaussée (%d points dehors)" % hors251)
	_ok(pieton251 == 0, "aucune voie dans le Boulevard piéton (%d)" % pieton251)
	_ok(gauche251 == 0, "on roule à droite (%d voies à gauche)" % gauche251)
	var genees251: Array = C.voies_genees(1.0)
	for g in genees251:
		print("NOTE voie gênée : %d en %s par %s" % [int(g[0]), str(IleS251.L((g[1] as Vector3).x, (g[1] as Vector3).z)), str(g[2])])
	_ok(genees251.is_empty(), "rien ne barre une voie (%d)" % genees251.size())
	# les bornes du Boulevard piéton : on ne passe pas
	var esp251: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	# (une voiture : 1,7 m de large ; où qu'on se présente sur la largeur du Boulevard, une borne gêne)
	var qb := PhysicsShapeQueryParameters3D.new()
	var shb := BoxShape3D.new()
	shb.size = Vector3(1.7, 0.8, 0.6)
	qb.shape = shb
	qb.collision_mask = 1
	var passe251: int = 0
	for zb in [C.PIETON_Z0, C.PIETON_Z1]:
		for xi in range(-8, 9):
			qb.transform = Transform3D(Basis(), IleS251.W(xi * 0.5, zb) + Vector3(0.0, IleS251.Y0 + 0.6, 0.0))
			if esp251.intersect_shape(qb, 1).is_empty():
				passe251 += 1
	_ok(passe251 == 0, "des bornes ferment le Boulevard piéton (%d passages pour une voiture)" % passe251)
	# --- les feux : une seule horloge
	C.feux_t = 3.0
	KitS251.feux_horloge(3.0)
	var m0: ShaderMaterial = KitS251.mat("feux_ns_2")
	_ok(absf(float(m0.get_shader_parameter("horloge")) - 3.0) < 0.01 and KitS251.feu(true, 3.0) == 2 and KitS251.feu(false, 3.0) == 0, "les lentilles et les voitures lisent la même horloge (vert d'un côté, rouge de l'autre)")
	_ok(KitS251.feu(true, 13.0) == 1 and KitS251.feu(true, 20.0) == 0 and KitS251.feu(false, 20.0) == 2, "le cycle : vert 12 s, orange 3 s, rouge 15 s")
	# --- les voitures autour du joueur
	_ranger()
	_poser(IleS251.W(30.0, 34.0) + Vector3(0, IleS251.Y0 + 0.2, 0))
	await _att(2.0)
	_ok(C.actif and (C.voitures as Array).size() >= 20, "des voitures autour du joueur (%d)" % (C.voitures as Array).size())
	var avant251: Array = []
	for c in C.voitures:
		avant251.append([c, C.avant_de(c)[0]])
	await _att(6.0)
	var bougent251: int = 0
	for a in avant251:
		if (C.voitures as Array).has(a[0]) and (C.avant_de(a[0])[0] as Vector3).distance_to(a[1]) > 3.0:
			bougent251 += 1
	_ok(bougent251 >= 8, "elles roulent (%d en 6 s)" % bougent251)
	var r0: int = C.arrets_rouge
	await _att(30.0)
	_ok(C.arrets_rouge > r0, "elles s'arrêtent au rouge (%d arrêts en 30 s)" % (C.arrets_rouge - r0))
	var chev251: int = 0
	var trott251: int = 0
	var vs: Array = C.voitures
	for i in range(vs.size()):
		var xa: Transform3D = C.xf_de(vs[i])
		var la: Vector2 = IleS251.L(xa.origin.x, xa.origin.z)
		if not IleS251.on_road(la.x, la.y):
			trott251 += 1
		for j in range(i + 1, vs.size()):
			if xa.origin.distance_to(C.xf_de(vs[j]).origin) < 3.2:
				chev251 += 1
	_ok(chev251 == 0, "elles ne se chevauchent jamais (%d)" % chev251)
	_ok(trott251 == 0, "elles restent sur la chaussée (%d)" % trott251)
	var t0: int = Time.get_ticks_usec()
	for k in range(30):
		C.avancer(1.0 / 72.0)
	var ms251: float = float(Time.get_ticks_usec() - t0) / 30000.0
	print("NOTE avancer : %.2f ms par image (%d voitures)" % [ms251, (C.voitures as Array).size()])
	_ok(ms251 < 2.0, "les faire avancer coûte peu (%.2f ms par image)" % ms251)
	# le joueur planté sur la chaussée : la voiture s'arrête devant lui, et klaxonne
	var e0: Dictionary = voies251[C.voies_pres(30.0, 0.0, 4.0)[0]]
	var surv: Vector3 = (e0["p0"] as Vector3) + (e0["d"] as Vector3) * 30.0
	_poser(surv + Vector3.UP * 0.2, -(e0["d"] as Vector3))
	await _att(0.5)
	C._obstacles()
	var cv: Dictionary = C.poser_voiture(int(e0["id"]), 2.0)
	var k0: int = C.klaxons
	for k2 in range(260):
		C.avancer(0.05)
	var ecart251: float = (C.avant_de(cv)[0] as Vector3).distance_to(_pos())
	_ok(float(cv["v"]) < 0.2 and ecart251 > 0.8 and ecart251 < 6.0, "devant le joueur, la voiture s'arrête (à %.1f m)" % ecart251)
	_ok(C.klaxons > k0, "et klaxonne s'il reste planté là")
	# un piéton qui traverse : la voiture freine
	var h251: Node3D = null
	for hh in neo_v94.ville.habitants:
		if (hh as Node3D).is_visible_in_tree():
			h251 = hh
			break
	if h251 != null:
		_poser(IleS251.W(30.0, 34.0) + Vector3(0, IleS251.Y0 + 0.2, 0))
		await _att(0.3)
		var e1: Dictionary = voies251[C.voies_pres(90.0, 0.0, 4.0)[0]]
		var hp0: Vector3 = h251.global_position
		h251.global_position = (e1["p0"] as Vector3) + (e1["d"] as Vector3) * 30.0
		C._obstacles()
		var cp: Dictionary = C.poser_voiture(int(e1["id"]), 2.0)
		for k3 in range(260):
			C.avancer(0.05)
		var dp: float = (C.avant_de(cp)[0] as Vector3).distance_to(h251.global_position)
		_ok(float(cp["v"]) < 0.2 and dp > 0.6, "devant un piéton, la voiture s'arrête (à %.1f m)" % dp)
		h251.global_position = hp0
	# --- les Néo-Auto
	var places251: Array = A.places
	_ok(places251.size() == A.STATIONS.size() * 3 and A.STATIONS.size() >= 5, "%d stations, trois voitures chacune" % A.STATIONS.size())
	var q := PhysicsShapeQueryParameters3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(2.0, 1.2, 4.6)
	q.shape = sh
	q.collision_mask = 1
	var ex: Array = []
	for pl in places251:
		ex.append((pl["corps"] as CollisionObject3D).get_rid())
	q.exclude = ex
	var genes251: int = 0
	for pl2 in places251:
		var xf: Transform3D = pl2["xf"]
		q.transform = Transform3D(xf.basis, xf.origin + Vector3.UP * (VS251.HOVER + 0.75))
		if not esp251.intersect_shape(q, 1).is_empty():
			genes251 += 1
	_ok(genes251 == 0, "les places des stations sont libres (%d gênées)" % genes251)
	var pts251: int = 0
	for nm in neo_v94.ville.points:
		var pp: Vector3 = neo_v94.ville.points[nm]
		for st in A.STATIONS:
			var c0: Vector2 = st["c"]
			var lp: Vector3 = Basis(Vector3.UP, float(st["a"])).inverse() * (pp - IleS251.W(c0.x, c0.y))
			if absf(lp.x) < 4.7 and absf(lp.z) < 2.6:
				pts251 += 1
	_ok(pts251 == 0, "aucun chemin de passant ne traverse une station (%d)" % pts251)
	# sortir de chaque station jusqu'à la chaussée, sans rien heurter
	var sorties251: int = 0
	for si in range(A.STATIONS.size()):
		var i0: int = si * 3 + 1
		var xf0: Transform3D = places251[i0]["xf"]
		_poser(xf0.origin + xf0.basis * Vector3(-1.6, 0.0, 0.0) + Vector3.UP * 0.2)
		await _att(0.4)
		A.prendre(i0)
		await _att(0.3)
		var c0b: int = A.chocs
		for k4 in range(90):
			A.gaz = 1.0
			A.volant = 0.0
			A.avancer(0.05)
			if A.zone(A.auto.global_position.x, A.auto.global_position.z) == "route":
				break
		var z1: String = A.zone(A.auto.global_position.x, A.auto.global_position.z)
		if z1 == "route" and A.chocs == c0b:
			sorties251 += 1
		else:
			print("NOTE station %d : %s, chocs %d, heurté %s" % [si, z1, A.chocs - c0b, A.heurte_quoi])
		A.descendre()
		await _att(0.3)
		A._rentrer()
	_ok(sorties251 == A.STATIONS.size(), "de chaque station, on sort jusqu'à la chaussée sans rien heurter (%d sur %d)" % [sorties251, A.STATIONS.size()])
	# conduire : la rue, un mur, un piéton, l'eau
	var xq: Transform3D = places251[1]["xf"]
	_poser(xq.origin + xq.basis * Vector3(-1.6, 0.0, 0.0) + Vector3.UP * 0.2)
	await _att(0.4)
	A.prendre(1)
	await _att(0.4)
	_ok(A.conduit and A.prises >= 1, "on prend la Néo-Auto")
	_ok(_pos().distance_to(A.siege().origin) < 1.0, "assis à la place du conducteur")
	var e2: Dictionary = voies251[C.voies_pres(30.0, 0.0, 4.0)[0]]
	var pos2: Vector3 = (e2["p0"] as Vector3) + (e2["d"] as Vector3) * 4.0
	A.auto.global_position = pos2
	A.cap = atan2(-(e2["d"] as Vector3).x, -(e2["d"] as Vector3).z)
	A.vitesse = 0.0
	for k5 in range(100):
		A.gaz = 1.0
		A.avancer(0.05)
	_ok(A.vitesse > 15.0 and pos2.distance_to(A.auto.global_position) > 45.0, "sur la chaussée, elle file (%.0f km/h)" % (A.vitesse * 3.6))
	A.auto.global_position = (e2["p0"] as Vector3) + (e2["d"] as Vector3) * 20.0 + (e2["r"] as Vector3) * 2.0
	A.cap = atan2(-(e2["r"] as Vector3).x, -(e2["r"] as Vector3).z)
	A.vitesse = 0.0
	var c1: int = A.chocs
	for k6 in range(100):
		A.gaz = 1.0
		A.avancer(0.05)
	_ok(A.bloque == "choc" and A.vitesse < 1.0, "un mur l'arrête (%s)" % A.heurte_quoi)
	if h251 != null:
		A.auto.global_position = pos2
		A.cap = atan2(-(e2["d"] as Vector3).x, -(e2["d"] as Vector3).z)
		A.vitesse = 0.0
		var hp1: Vector3 = h251.global_position
		h251.global_position = pos2 + (e2["d"] as Vector3) * 22.0
		var mini251: float = 99.0
		for k7 in range(120):
			A.gaz = 1.0
			A.avancer(0.05)
			mini251 = minf(mini251, (A.auto.global_position + (e2["d"] as Vector3) * VS251.longueur("neoauto") * 0.5).distance_to(h251.global_position))
		_ok(mini251 > 0.5 and A.vitesse < 0.5, "le champ de sécurité freine devant un piéton (au plus près : %.1f m)" % mini251)
		h251.global_position = hp1
	# vers la mer, au bout d'un quai : elle s'arrête au bord
	var bord: Vector3 = IleS251.W(100.0, -232.0) + Vector3(0, IleS251.Y0, 0)
	A.auto.global_position = bord
	A.cap = 0.0
	A.vitesse = 0.0
	for k8 in range(120):
		A.gaz = 1.0
		A.avancer(0.05)
	var lq: Vector2 = IleS251.L(A.auto.global_position.x, A.auto.global_position.z)
	_ok(A.zone(A.auto.global_position.x, A.auto.global_position.z) != "eau", "elle ne va pas sur l'eau (%s)" % str(lq))
	# descendre ; laissée là, elle rentre seule
	A.auto.global_position = pos2
	A.vitesse = 0.0
	await _att(0.3)
	A.descendre()
	await _att(0.4)
	_ok(not A.conduit and A.auto != null and _pos().distance_to(A.auto.global_position) < 3.5, "on descend à côté ; elle reste là")
	var rn: int = A.rentrees
	_poser(_pos() + Vector3(60.0, 0.0, 0.0))
	await _att(0.4)
	for k9 in range(32):
		A._corps_process(1.0)
	_ok(A.rentrees == rn + 1 and A.auto == null and bool(places251[1]["garee"]), "loin d'elle, elle rentre seule à sa station")
	# téléporté au volant : elle reste où elle est
	A.prendre(4)
	await _att(0.3)
	place_player_v35(_pos() + Vector3(6.0, 0.0, 0.0), Vector3.FORWARD)
	_ok(not A.conduit and A.auto != null, "téléporté au volant : on la lâche")
	A._rentrer()
	# --- les modèles
	for nom in ["citadine", "berline", "sportive", "utilitaire", "taxi", "neoauto"]:
		var mm: ArrayMesh = VS251.maillage(nom)
		# (la caisse seule : la lueur des phares s'étend devant, la nuit)
		var bb: AABB = AABB()
		var vx: PackedVector3Array = mm.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for vi in range(vx.size()):
			bb = AABB(vx[vi], Vector3.ZERO) if vi == 0 else bb.expand(vx[vi])
		_note(mm.get_surface_count() == VS251.SURF.size() and bb.size.z > 3.4 and bb.size.z < 5.6 and bb.size.y > 0.9 and bb.size.y < 2.8, "le modèle %s : %d surfaces, %s m" % [nom, mm.get_surface_count(), str(bb.size)])
