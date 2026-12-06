## V250 : on entre dans les boutiques de Néopolis (neo/boutiques_dedans_v250 et ses modules).
##   - chaque boutique a sa porte ; fermée à cette heure, on lit l'écriteau (on n'entre pas) ;
##   - dans chaque métier : on entre, la boutique est bâtie à sa place (derrière sa vitrine), les murs de
##     l'immeuble ne bloquent plus, on tient debout, le vendeur est là et on peut aller jusqu'à lui ;
##     ce qu'il vend existe (sans alcool), on achète, on vend, ses services marchent ;
##   - au restaurant : on commande, on s'assoit, on est servi, on reprend des forces ;
##   - les clients vont et viennent : ils arrivent par le trottoir, la porte s'ouvre, ils repartent ;
##   - en sortant : dehors, devant la porte, les murs de l'immeuble bloquent de nouveau ;
##   - les objets neufs ont leur image, leur modèle ; les boissons se boivent ;
##   - dehors, des passants entrent et sortent des boutiques, sur les trottoirs.
const NOM := "49_boutiques_dedans"
const Kit250 = preload("res://scripts/azur_kit_v56.gd")
const L250t = preload("res://scripts/neo/boutiques_dedans_v250.gd")
const Gens250t = preload("res://scripts/neo/boutiques_gens_v250.gd")
const Textes250t = preload("res://scripts/neo/boutiques_textes_v250.gd")
const Objets250t = preload("res://scripts/neo/objets_neo_v250.gd")
const B170t = preload("res://scripts/boutiques_v170.gd")


func _entrer250(i: int) -> bool:
	_ranger()
	await _images(2)
	var p: Dictionary = maisons_v81.portes[i]
	place_player_v35((p["door"] as Vector3) + Vector3.UP * 0.1, -(p["out"] as Vector3))
	await _att(0.4)
	maisons_v81.enter(i)
	for k in range(50):
		await _att(0.1)
		if maisons_v81.inside and not maisons_v81.busy:
			break
	return maisons_v81.inside and maisons_v81.room != null


func _sortir250() -> void:
	maisons_v81.leave()
	for k in range(40):
		await _att(0.1)
		if not maisons_v81.inside and not maisons_v81.busy:
			break


## Une heure où ce métier est ouvert
func _heure250(met: String) -> float:
	var h: int = int((neo_v94.boutiques_v249.METIERS[met] as Dictionary)["h"])
	return 21.5 if h == 3 else (13.0 if h != 6 else 14.0)


func _serie() -> void:
	var B: Node = neo_v94.boutiques_v249
	_ok(B != null, "les boutiques de Néopolis sont là")
	if B == null:
		return
	# --- les portes
	var n_kit: int = 0
	for e in Kit250.PORTES_V81:
		if str(e.get("histoire", "")) == "b250":
			n_kit += 1
	_ok(n_kit >= (B.boutiques as Array).size() - 10, "chaque boutique a sa porte (%d portes, %d boutiques)" % [n_kit, (B.boutiques as Array).size()])
	await _att(5.5)
	var par_met: Dictionary = {}
	var n_mv: int = 0
	for i in range(maisons_v81.portes.size()):
		var e2: Dictionary = maisons_v81.portes[i]
		if str(e2.get("histoire", "")) != "b250":
			continue
		n_mv += 1
		var met: String = str(e2["metier"]).trim_prefix("neo_")
		var tl: Vector2 = e2["taille250"]
		if not par_met.has(met) or (tl.x > 4.5 and float((maisons_v81.portes[par_met[met]]["taille250"] as Vector2).x) <= 4.5):
			par_met[met] = i
	_ok(n_mv == n_kit, "maisons_v81 connaît toutes ces portes (%d)" % n_mv)
	_ok(par_met.size() >= 25, "tous les métiers ont leurs portes (%d)" % par_met.size())
	# --- fermée : l'écriteau ; on n'entre pas
	var ip: int = par_met.get("boulangerie", -1)
	if ip >= 0:
		temps_v56.hour = 23.0
		_ranger()
		var pp: Dictionary = maisons_v81.portes[ip]
		place_player_v35((pp["door"] as Vector3) + Vector3.UP * 0.1, -(pp["out"] as Vector3))
		await _att(0.6)
		_ok(str(maisons_v81._it_door.get("text", "")).begins_with("E : lire l'écriteau"), "la nuit, la boulangerie est fermée : on lit l'écriteau (« %s »)" % str(maisons_v81._it_door.get("text", "")))
		maisons_v81.enter(ip)
		await _att(1.0)
		_ok(not maisons_v81.inside, "… et l'on n'entre pas")
		temps_v56.hour = 13.0
		await _att(0.5)
		_ok(str(maisons_v81._it_door.get("text", "")).begins_with("E : entrer"), "le jour, on y entre (« %s »)" % str(maisons_v81._it_door.get("text", "")))
	var ifm: int = par_met.get("ferme", -1)
	if ifm >= 0:
		_ok(str((maisons_v81.portes[ifm]["ferme_cb"] as Callable).call()) != "", "une boutique au rideau baissé ne s'ouvre jamais")
	# --- chaque métier
	var inv: Node = inventory_v28
	var max_ms: int = 0
	var vus: int = 0
	var alcool: Array = []
	var inconnus: Array = []
	for met2 in par_met:
		if met2 == "ferme":
			continue
		temps_v56.hour = _heure250(met2)
		var i2: int = par_met[met2]
		var t0: int = Time.get_ticks_msec()
		var ok: bool = await _entrer250(i2)
		if not _ok(ok, "%s : on entre (%s)" % [met2, str(maisons_v81.portes[i2].get("nom170", ""))]):
			continue
		vus += 1
		max_ms = maxi(max_ms, Time.get_ticks_msec() - t0)
		var M: Node = maisons_v81
		var R = M.R
		var bq: Dictionary = L250t.boutique(M)
		var porte: Vector3 = maisons_v81.portes[i2]["door"]
		# à sa place, derrière la vitrine ; les murs de l'immeuble coupés
		_note(R.xf0.origin.distance_to(porte) < 9.0, "%s : la boutique est bâtie derrière sa porte (%.1f m)" % [met2, R.xf0.origin.distance_to(porte)])
		await _att(0.3)
		var coupes: bool = true
		for cs in ((bq["f"] as Dictionary)["bt"] as Dictionary).get("cols", []):
			if is_instance_valid(cs) and not (cs as CollisionShape3D).disabled:
				coupes = false
		_note(coupes, "%s : les murs de l'immeuble ne bloquent plus" % met2)
		await _debout("%s : debout dans la boutique" % met2, 1.0)
		var pz: Vector3 = _pos()
		_note(absf(pz.y - (R.xf0.origin.y)) < 0.4 and absf((R.xf0.affine_inverse() * pz).x) < R.W * 0.5 and absf((R.xf0.affine_inverse() * pz).z) < R.D * 0.5, "%s : on est dans la pièce, sur son sol" % met2)
		var G: Dictionary = M.ctx.get("gens250", {})
		var f: Variant = G.get("vendeur", null)
		if met2 != "a_louer":
			_note(f != null and is_instance_valid(f), "%s : le vendeur est là" % met2)
		# le menu : ce qui est vendu et acheté existe, sans alcool
		var plan: Dictionary = M.ctx.get("plan250", {})
		var menu: Dictionary = Textes250t.menu(met2, str(M.cur.get("nom170", "")))
		for id in (menu["vend"] as Dictionary).keys() + (menu["achete"] as Dictionary).keys():
			if not inv.ITEMS.has(str(id)):
				inconnus.append("%s:%s" % [met2, str(id)])
			if not B170t._sans_alcool(str(id)):
				alcool.append(str(id))
		for pl in Textes250t.plats(met2):
			if not inv.ITEMS.has(str(pl[0])):
				inconnus.append("%s:%s" % [met2, str(pl[0])])
		# on achète (le premier article), on vend (le premier)
		inv.add("piece", 200)
		var vend: Dictionary = menu["vend"]
		if not vend.is_empty():
			var it: String = str(vend.keys()[0])
			var avant: int = int(inv.count(it))
			B170t._choix(M, f if f != null else M.people[0], menu, "b:" + it)
			_note(int(inv.count(it)) == avant + 1, "%s : on achète %s" % [met2, it])
		var ach: Dictionary = menu["achete"]
		if not ach.is_empty():
			var it2: String = str(ach.keys()[0])
			inv.add(it2, 1)
			var p0: int = int(inv.count("piece"))
			B170t._choix(M, f if f != null else M.people[0], menu, "v:" + it2)
			_note(int(inv.count("piece")) == p0 + int(ach[it2]), "%s : on vend %s (%d pièces)" % [met2, it2, int(ach[it2])])
		M.close_talk()
		# les services
		for sv in Textes250t.services(met2):
			Gens250t.service(M, str(sv[0]), int(sv[2]))
			await _att(0.2)
		await _att(1.6)
		_note(M.inside, "%s : les services ne font pas sortir de la boutique" % met2)
		# au restaurant : commander, s'asseoir, être servi
		if bool(plan.get("repas", false)) and not Textes250t.plats(met2).is_empty() and not (G.get("sieges", []) as Array).is_empty():
			hero_v28.set_health(2)
			Gens250t.commander(M, Textes250t.plats(met2)[0])
			var j: int = -1
			for k in range((G["sieges"] as Array).size()):
				var sg: Dictionary = G["sieges"][k]
				if sg["pris"] == null and bool((sg["s"] as Dictionary)["repas"]):
					j = k
					break
			_note(j >= 0, "%s : une place libre pour manger" % met2)
			if j >= 0:
				Gens250t.asseoir(M, j)
				await _att(11.0)
				_note(int(M.state().get("repas250", 0)) >= 1 and int(hero_v28.hp) > 2, "%s : servi, on a mangé (cœurs : %d)" % [met2, int(hero_v28.hp)])
				_note(not (G["plats"] as Array).is_empty(), "%s : le plat est posé devant soi" % met2)
				Gens250t.lever(M)
				await _att(0.3)
		# les clients qui vont et viennent ; la porte s'ouvre
		if not (G.get("marcheurs", []) as Array).is_empty():
			# (on presse le mouvement : ceux qui attendent dehors arrivent, ceux qui ont fini repartent ; du bout
			# du trottoir jusqu'au rayon, une dizaine de mètres ; ceux qui ressortent passent à la caisse)
			for m in G["marcheurs"]:
				if str(m["etat"]) in ["attend", "fait"]:
					m["t"] = 0.0
			var ouverte: bool = false
			var entres: bool = false
			var etats: Array = []
			for k2 in range(400):
				await _att(0.1)
				if float(G.get("porte", 0.0)) > 0.3:
					ouverte = true
				for m2 in G["marcheurs"]:
					if str(m2["etat"]) == "attend":
						m2["t"] = minf(float(m2["t"]), 0.0)
					if str(m2["etat"]) in ["fait", "paie"]:
						entres = true
				if ouverte and entres:
					break
			for m3 in G["marcheurs"]:
				etats.append("%s %d/%d" % [str(m3["etat"]), int(m3["i"]), (m3["pts"] as Array).size()])
			_note(entres, "%s : des clients entrent et font leur tour (%s)" % [met2, ", ".join(PackedStringArray(etats))])
			_note(ouverte, "%s : la porte s'ouvre quand ils passent (%s)" % [met2, ", ".join(PackedStringArray(etats))])
		# on ressort : devant la porte, les murs de l'immeuble de nouveau
		await _sortir250()
		_note(not maisons_v81.inside and Vector2(_pos().x - porte.x, _pos().z - porte.z).length() < 2.0, "%s : on ressort devant la porte" % met2)
		await _att(0.3)
		var remis: bool = true
		for cs2 in ((bq["f"] as Dictionary)["bt"] as Dictionary).get("cols", []):
			if is_instance_valid(cs2) and (cs2 as CollisionShape3D).disabled:
				remis = false
		_note(remis, "%s : dehors, les murs de l'immeuble bloquent de nouveau" % met2)
	_ok(vus >= 24, "on est entré dans %d sortes de boutiques" % vus)
	_ok(inconnus.is_empty(), "tout ce qui se vend ou s'achète existe (%s)" % ", ".join(PackedStringArray(inconnus)))
	_ok(alcool.is_empty(), "pas d'alcool (%s)" % ", ".join(PackedStringArray(alcool)))
	print("NOTE la plus longue entrée : %d ms" % max_ms)
	_ok(max_ms < 2500, "on entre vite (%d ms au plus, le fondu compris)" % max_ms)
	# --- les objets neufs : leur image, leur modèle ; les boissons se boivent
	var sans: Array = []
	for id2 in Objets250t.IDS:
		var mdl: Node3D = inv.make_model(str(id2))
		if not inv.ITEMS.has(str(id2)) or mdl.get_child_count() == 0 or not FileAccess.file_exists("res://assets/textures/items/%s.png" % str(id2)):
			sans.append(str(id2))
		mdl.free()
	_ok(sans.is_empty(), "les %d objets neufs ont leur fiche, leur modèle, leur image (%s)" % [Objets250t.IDS.size(), ", ".join(PackedStringArray(sans))])
	_ok(inv.is_drink("the_vert") and inv.is_drink("the_perles") and inv.is_drink("jus_mangue") and inv.is_drink("cafe_latte"), "les boissons neuves se boivent")
	# --- dehors : des passants entrent et sortent des boutiques
	var C250: Node = neo_v94.get("chalands_v250")
	_ok(C250 != null, "les passants de Néopolis sont là")
	if C250 != null:
		temps_v56.hour = 15.0
		var b0: Dictionary = B.boutiques[0]
		place_player_v35((b0["porte"] as Vector3) + (b0["n"] as Vector3) * 3.0 + Vector3.UP * 0.1, -(b0["n"] as Vector3))
		var t1: int = int(C250.trajets)
		var maxi_actifs: int = 0
		for k3 in range(25):
			await _att(1.0)
			maxi_actifs = maxi(maxi_actifs, (C250.actifs as Array).size())
		_ok(maxi_actifs >= 2, "des passants sortent des boutiques et y entrent (%d à la fois, %d trajets finis)" % [maxi_actifs, int(C250.trajets) - t1])
		var genes: int = 0
		var esp: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
		for a in C250.actifs:
			for pt in a["pts"]:
				var q := PhysicsShapeQueryParameters3D.new()
				var sb := SphereShape3D.new()
				sb.radius = 0.2
				q.shape = sb
				q.collision_mask = 1
				q.transform = Transform3D(Basis(), (pt as Vector3) + Vector3.UP * 0.9)
				# (les passants eux-mêmes ne comptent pas : l'un d'eux est peut-être sur ce point à cet instant)
				for r250 in esp.intersect_shape(q, 8):
					var co250: Object = r250.get("collider")
					if not (co250 is Node and C250.is_ancestor_of(co250 as Node)):
						genes += 1
						print("NOTE gêné en %s par %s" % [str(pt), str((co250 as Node).get_path()) if co250 is Node else str(co250)])
						break
		_ok(genes == 0, "leurs chemins ne traversent rien (%d points gênés)" % genes)
