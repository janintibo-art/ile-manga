## V252 : le quartier de la Glacière, à l'ouest de Pogo-les-Glaces (planete_v222/glaciere.gd). La Porte des
## Tailleurs dans le vieux rempart, la Rue des Tailleurs et ses quinze maisons de briques de glace (huit
## chez les nouveaux habitants, quatre boutiques, trois réserves : on entre partout), la Patinoire du Dégel,
## la Place de la Glacière (les sculptures de Névé, la cour de la Taillerie), la Glacière et sa grille prise
## dans la glace, le Grelottin qui guette derrière. Les huit Givrés du quartier vivent selon l'heure
## (patiner, sculpter, tenir boutique, crier les nouvelles, sauter le soir dans la fosse) ; les chemins
## passent au large du décor ; rien de sauvage ne pousse dans le quartier ; trois objets neufs.
const NOM := "95_ysmara_glaciere"

const IDS252 := ["grelon", "banquise", "fondue", "givrette", "crecelle", "neve", "glagla", "sorbet"]


func _serie() -> void:
	var ys252: Node3D = planete_v222
	ys252.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	var gv252: Node3D = ys252.givres
	var v252: Node3D = gv252.ville
	_ok(v252 != null and v252.construite and int(v252.glaciere.get("batis", 0)) == 15, "le quartier de la Glacière est bâti : quinze maisons de briques de glace (%d)" % int(v252.glaciere.get("batis", 0)))
	var c252: Vector3 = v252.centre
	var ms252: float = 0.0
	var pire252: float = 0.0
	for e252c in ys252.etapes_ms:
		if str(e252c[0]) == "pogo_ville":
			ms252 = float(e252c[1])
			pire252 = float(e252c[2])
	print("NOTE Pogo-les-Glaces (et la Glacière) construite en %.0f ms, sa plus longue image %.0f ms" % [ms252, pire252])
	_ok(pire252 < 250.0, "elle se construit par petits morceaux, derrière l'éclair du saut (la plus longue image : %.0f ms)" % pire252)
	var G = load("res://scripts/planete_v222/glaciere.gd")

	# --- le sol : la mer gelée est plate sous le quartier ; rien de sauvage n'y pousse
	var hmin252: float = INF
	var hmax252: float = -INF
	for x252 in range(-100, -245, -4):
		for z252 in range(-40, 41, 4):
			if not v252.dans_glaciere(Vector3(c252.x + x252, 0.0, c252.z + z252)):
				continue
			var h252: float = ys252.hauteur(c252.x + x252, c252.z + z252)
			hmin252 = minf(hmin252, h252)
			hmax252 = maxf(hmax252, h252)
	_ok(hmax252 - hmin252 < 1.2, "la mer gelée est presque plate sous le quartier, la colline du sud-ouest reste dehors (de %.2f à %.2f m)" % [hmin252, hmax252])
	var libres252: int = 0
	for zl252 in ys252.decor.zones_libres:
		if Vector2(c252.x - 160.0, c252.z).distance_to(zl252[0]) < float(zl252[1]):
			libres252 += 1
	_ok(libres252 >= 1, "ni glaçons sauvages ni pierres dans la rue (%d zones)" % libres252)
	var nb_brins252: int = 0
	for m252 in ys252.brins._mats:
		var vv252: PackedVector4Array = (m252 as ShaderMaterial).get_shader_parameter("villes")
		for q252 in vv252:
			if Vector2(q252.x, q252.y).distance_to(Vector2(c252.x - 160.0, c252.z)) < q252.z:
				nb_brins252 += 1
		break
	_ok(nb_brins252 >= 1, "ni brins (le sol de la rue est nu)")

	# --- les lieux, les noms
	_ok(v252.zone_at(c252 + Vector3(-150, 0, 0)) == "po_glaciere" and gv252.place_name(c252 + Vector3(-150, 0, 0)).contains("Glacière"), "dans la rue : « %s »" % gv252.place_name(c252 + Vector3(-150, 0, 0)))
	_ok(v252.zone_at(c252 + Vector3(-40, 0, 5)) != "po_glaciere" and gv252.contains(c252 + Vector3(-200, 0, 0)), "la vieille ville reste la vieille ville ; le quartier est dans la ville")
	var hors252: int = 0
	for ep252 in v252.cordes:
		if v252.dans_glaciere(ep252):
			hors252 += 1
	_ok(hors252 == 0, "aucune étincelle de Mémé Verglas ne tombe dans le quartier")
	for nom252 in ["porte_tailleurs", "patinoire", "place_glaciere", "glaciere", "glaciere_grille", "cour_taillerie", "cabane_patins", "gl_four", "gl_salon", "gl_chansons", "gl_taillerie"]:
		_ok(v252.objets.has(nom252), "le quartier a : %s" % nom252)
	_ok(v252._lampes.size() >= 27, "la nuit, la rue, la patinoire, la place et la Glacière s'éclairent (%d lumières en tout)" % v252._lampes.size())

	# --- les chemins : de la vieille ville à la Glacière, tous reliés
	var vus252: Dictionary = {"place_0": true}
	var pile252: Array = ["place_0"]
	while not pile252.is_empty():
		var n252: String = pile252.pop_back()
		for m252b in v252.graph.get(n252, []):
			if not vus252.has(m252b):
				vus252[m252b] = true
				pile252.append(m252b)
	_ok(vus252.has("gl_glaciere") and vus252.has("gl_porte") and vus252.has("s_gl_patin_1") and vus252.has("porte_grelon"), "de la place du Petit Soleil, on va jusqu'à la Glacière, à la patinoire, chez Grêlon")
	# chaque bout de chemin du quartier passe au large de ce qui est construit (des points tous les 25 cm,
	# à trois hauteurs, loin des deux bouts) ; les habitants n'y sont pas comptés
	await _att(0.2)
	var sp252: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var exclus252: Array = []
	for hb252 in gv252.habitants:
		var b252: Variant = hb252.get("_body")
		if b252 is CollisionObject3D:
			exclus252.append((b252 as CollisionObject3D).get_rid())
	var bouts252: int = 0
	var touches252: Array = []
	for a252 in v252.graph:
		for b252b in v252.graph[a252]:
			if str(a252) >= str(b252b):
				continue
			var quartier252: bool = str(a252).contains("gl_") or str(b252b).contains("gl_") or str(a252).begins_with("s_fosse_") or str(b252b).begins_with("s_fosse_")
			for id252 in IDS252:
				if str(a252) == "porte_" + id252 or str(b252b) == "porte_" + id252:
					quartier252 = true
			if not quartier252:
				continue
			bouts252 += 1
			var pa252: Vector3 = v252.points[a252]
			var pb252: Vector3 = v252.points[b252b]
			var l252: float = Vector2(pa252.x - pb252.x, pa252.z - pb252.z).length()
			var t252: float = 0.6
			while t252 < l252 - 0.6:
				var q252b: Vector3 = pa252.lerp(pb252, t252 / l252)
				var sol252: float = ys252.hauteur(q252b.x, q252b.z)
				for hh252 in [0.55, 1.0, 1.45]:
					var pq252 := PhysicsPointQueryParameters3D.new()
					pq252.position = Vector3(q252b.x, sol252 + hh252, q252b.z)
					pq252.collision_mask = 1
					pq252.exclude = exclus252
					if not sp252.intersect_point(pq252, 1).is_empty():
						if touches252.size() < 6:
							touches252.append("%s-%s à %.1f m" % [a252, b252b, t252])
						t252 = l252
						break
				t252 += 0.25
	_ok(bouts252 > 60 and touches252.is_empty(), "les %d bouts de chemin du quartier passent au large des murs, des comptoirs, des statues (heurtés : %s)" % [bouts252, str(touches252)])
	# la rue elle-même : de la Porte des Tailleurs à la place, on marche sans rien heurter
	var rue252: int = 0
	var x252b: float = -97.0
	while x252b > -214.0:
		for zz252 in [-3.0, 0.0, 3.0]:
			var pq252b := PhysicsPointQueryParameters3D.new()
			pq252b.position = Vector3(c252.x + x252b, ys252.hauteur(c252.x + x252b, c252.z + zz252) + 1.0, c252.z + zz252)
			pq252b.collision_mask = 1
			pq252b.exclude = exclus252
			if not sp252.intersect_point(pq252b, 1).is_empty():
				rue252 += 1
		x252b -= 0.5
	_ok(rue252 == 0, "la Rue des Tailleurs est libre, de la porte à la place (%d points heurtés)" % rue252)

	# --- les portes : huit maisons, quatre boutiques, trois réserves ; on entre
	maisons_v81.collect()
	var maisons252: int = 0
	var boutiques252: int = 0
	var remises252: int = 0
	for e252 in maisons_v81.portes:
		if not bool((e252 as Dictionary).get("ysmara", false)) or not v252.dans_glaciere(e252["door"]):
			continue
		if str(e252.get("histoire", "")) == "vide":
			remises252 += 1
		elif str(e252.get("metier", "")) != "":
			boutiques252 += 1
			_ok(e252.get("owner_node", null) != null, "%s : la boutique a sa marchande, son marchand" % str(e252.get("nom170", "")))
		else:
			maisons252 += 1
			_ok(e252.get("owner_node", null) != null, "chez %s : l'habitant est connu" % str(e252.get("owner", "")))
	_ok(maisons252 == 8 and boutiques252 == 4 and remises252 == 3, "huit maisons (%d), quatre boutiques (%d), trois réserves (%d)" % [maisons252, boutiques252, remises252])
	temps_v56.set_hour(11.0)
	var four252: Vector3 = v252.objets["gl_four"]
	place_player_v35(four252 + Vector3(0, 0.2, 0), Vector3.FORWARD)
	await _att(1.0)
	_ok(donjon_v35.prompt(_pos()).contains("Four du Dégel"), "devant le four : « %s »" % donjon_v35.prompt(_pos()))
	var i252: int = -1
	for k252 in range(maisons_v81.portes.size()):
		if (maisons_v81.portes[k252]["door"] as Vector3).distance_to(four252) < 0.6:
			i252 = k252
	if _ok(i252 >= 0, "la porte du Four du Dégel est notée"):
		maisons_v81.enter(i252)
		await _att(0.3)
		for k252b in range(60):
			if not maisons_v81.busy:
				break
			await _att(0.1)
		_ok(maisons_v81.inside and ys252.dedans(), "on entre au Four du Dégel")
		await _att(1.0)
		maisons_v81.leave()
		await _att(0.3)
		for k252c in range(60):
			if not maisons_v81.busy:
				break
			await _att(0.1)
		_ok(not maisons_v81.inside and _pos().distance_to(four252) < 3.0, "on ressort devant la porte (à %.1f m)" % _pos().distance_to(four252))

	# --- les huit habitants du quartier
	var H252 = load("res://scripts/pnj/givres_habitants_v224.gd")
	var fiches252: Dictionary = {}
	for p252 in H252.all_profiles():
		fiches252[str(p252["id"])] = p252
	var manque252: Array = []
	for id252b in IDS252:
		if not gv252.by_id.has(id252b) or not v252.doors.has("porte_" + id252b) or not fiches252.has(id252b):
			manque252.append(id252b)
	_ok(manque252.is_empty(), "les huit Givrés du quartier sont là, chacun chez soi (manque : %s)" % str(manque252))
	var objets_inconnus252: Array = []
	for id252c in IDS252:
		var bq252: Dictionary = (fiches252.get(id252c, {}) as Dictionary).get("boutique", {})
		for o252 in (bq252.get("vend", {}) as Dictionary).keys() + (bq252.get("achete", {}) as Dictionary).keys():
			if not inventory_v28.ITEMS.has(o252):
				objets_inconnus252.append(str(o252))
	_ok(objets_inconnus252.is_empty(), "ce qu'ils vendent et achètent existe (inconnus : %s)" % str(objets_inconnus252))
	# trois objets neufs : une image, un modèle
	for o252b in ["beignet_degel", "gel_crete", "disque_glace"]:
		var mdl252: Node3D = inventory_v28.make_model(o252b)
		var mi252: int = mdl252.find_children("*", "MeshInstance3D", true, false).size() if mdl252 != null else 0
		_ok(inventory_v28.ITEMS.has(o252b) and FileAccess.file_exists("res://assets/textures/items/%s.png" % o252b) and mi252 >= 2, "%s : la fiche, l'image, le modèle (%d pièces)" % [o252b, mi252])
		if mdl252 != null:
			mdl252.free()
	# Fondue à son four, à 11 h
	var fondue252: Node3D = gv252.by_id["fondue"]
	var but252: Vector3 = v252.spots["gl_four"]["pos"]
	var t252b: float = 0.0
	while t252b < 90.0 and fondue252.global_position.distance_to(but252) > 1.5:
		await _att(0.5)
		t252b += 0.5
		temps_v56.set_hour(11.0)
	_ok(fondue252.global_position.distance_to(but252) < 1.5, "à 11 h, Fondue est à son comptoir (à %.1f m)" % fondue252.global_position.distance_to(but252))
	# patiner : le long de l'ovale de la piste
	var glagla252: Node3D = gv252.by_id["glagla"]
	var sp_patin252: Dictionary = v252.spots["gl_patin_1"]
	glagla252.global_position = sp_patin252["pos"]
	glagla252.pose = "patiner"
	var p0_252: Vector3 = glagla252.global_position
	for k252d in range(30):
		glagla252._activity(0.1, 99.0, Vector3.ZERO)
	var pc252: Vector3 = v252.objets["patinoire"]
	var a252b: float = float(v252.glaciere["patin_a"])
	var b252c: float = float(v252.glaciere["patin_b"])
	var gp252: Vector3 = glagla252.global_position
	var ell252: float = pow((gp252.x - pc252.x) / a252b, 2.0) + pow((gp252.z - pc252.z) / b252c, 2.0)
	_ok(gp252.distance_to(p0_252) > 2.0 and absf(ell252 - 1.0) < 0.08 and str(glagla252.current_anim) == "bo/skate", "Glagla patine : il glisse sur l'ovale de la piste (%.1f m, %s)" % [gp252.distance_to(p0_252), str(glagla252.current_anim)])
	var neve252: Node3D = gv252.by_id["neve"]
	neve252.pose = "sculpter"
	neve252._activity(0.1, 99.0, Vector3.ZERO)
	_ok(str(neve252.current_anim) == "v56/peindre", "Névé sculpte (%s)" % str(neve252.current_anim))
	neve252.pose = "debout"
	glagla252.pose = "debout"

	# --- la Glacière : la grille, le Grelottin
	var gr252: Vector3 = v252.objets["glaciere_grille"]
	place_player_v35(gr252 + Vector3(2.6, 1.0, 0.0), Vector3.LEFT)
	await _att(1.0)
	_ok(donjon_v35.prompt(_pos()).contains("grille de la Glacière"), "devant la grille : « %s »" % donjon_v35.prompt(_pos()))
	gv252.regarder_grille()
	_ok(gv252.grille_vue == 1, "on regarde la grille : elle est prise dans la glace, quelque chose glousse derrière")
	var gl252: Node3D = gv252.grelottin
	_ok(gl252 != null and gl252.is_inside_tree() and gl252.find_children("*", "MeshInstance3D", true, false).size() > 20, "un Grelottin guette derrière la grille (une boule de neige, des yeux, un bonnet volé)")
	if gl252 != null:
		place_player_v35(v252.objets["glaciere"] + Vector3(10.0, 0.4, 0.0), Vector3.LEFT)
		var vu0_252: int = gl252.vu
		var t252c: float = 0.0
		while t252c < 16.0 and gl252.vu == vu0_252:
			await _att(0.5)
			t252c += 0.5
		_ok(gl252.vu > vu0_252, "à dix mètres, il sort la tête et glousse (en %.1f s)" % t252c)
		place_player_v35(gr252 + Vector3(0.8, 0.6, 0.0), Vector3.LEFT)
		await _att(3.0)
		_ok(str(gl252._etat) == "cache", "tout près, il se cache derrière le gros glaçon (%s)" % str(gl252._etat))
		var grille252: Vector3 = v252.glaciere["glaciere_xf"] * Vector3(0, 0, float(v252.glaciere["grille_b"]))
		var loc252: Vector3 = (v252.glaciere["glaciere_xf"] as Transform3D).affine_inverse() * gl252.global_position
		_ok(loc252.z < float(v252.glaciere["grille_b"]) - 0.3 and grille252.distance_to(gl252.global_position) < 3.0, "il reste derrière la grille, dans la cave")

	# --- la première visite du quartier ; la partie s'en souvient
	gv252.visite_glaciere = false
	place_player_v35(v252.points["gl_rue_4"] + Vector3(0, 0.3, 0), Vector3.LEFT)
	await _att(1.5)
	_ok(gv252.visite_glaciere and int(_trouvailles_v218().get("glaciere", 0)) == 1, "entrer dans le quartier : on le découvre")
	var sv252: Dictionary = ys252.serialize()
	_ok(bool((sv252.get("givres", {}) as Dictionary).get("visite_glaciere", false)) and int((sv252.get("givres", {}) as Dictionary).get("grille_vue", 0)) == 1, "la partie retient la visite et la grille")

	# --- le soir, ils sautent dans la fosse (sept places de plus)
	var fosse252: int = 0
	for k252e in range(6, 13):
		if v252.spots.has("fosse_%d" % k252e) and (v252.graph.get(v252.spots["fosse_%d" % k252e]["node"], []) as Array).has("scene"):
			fosse252 += 1
	_ok(fosse252 == 7, "sept places de plus dans la fosse, devant la Scène (%d)" % fosse252)

	# --- ce que ça coûte à dessiner
	var sommets252: int = 0
	var mailles252: int = 0
	for mi252b in v252.get_children():
		if mi252b is MeshInstance3D and (mi252b as MeshInstance3D).mesh != null:
			mailles252 += 1
			for s252 in range((mi252b as MeshInstance3D).mesh.get_surface_count()):
				sommets252 += (mi252b as MeshInstance3D).mesh.surface_get_array_len(s252)
	_ok(mailles252 <= 8 and sommets252 < 900000, "toute la ville en %d maillages, %d sommets" % [mailles252, sommets252])
	ys252.load_data({})
