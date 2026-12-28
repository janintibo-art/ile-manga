## V284 : le grand check-up. Rien ne manque en silence : chaque objet du sac a un modèle 3D (176 n'en avaient pas :
## jetés ou posés pour une quête, on ne voyait que leur éclat), à une taille raisonnable et en peu de morceaux ;
## la guitare de Clou se voit posée par terre ; chaque bruitage demandé par un script existe (six manquaient, dont
## « porte ») ; chaque quête a son donneur, ses habitants, ses objets, ses lieux, et sa récompense existe.
const NOM := "70_objets_modeles"
const Modeles284 := preload("res://scripts/objets_modeles_v284.gd")


func _scripts284(d: String) -> Array:
	var out: Array = []
	for f in DirAccess.get_files_at(d):
		if f.ends_with(".gd"):
			out.append(d + "/" + f)
	for s in DirAccess.get_directories_at(d):
		out += _scripts284(d + "/" + s)
	return out


func _serie() -> void:
	# --- les objets
	var vides: Array = []
	var gros: Array = []
	var lourds: Array = []
	for it in inventory_v28.ITEMS:
		var m: Node3D = inventory_v28.make_model(str(it))
		var l: Array = m.find_children("*", "MeshInstance3D", true, false)
		if m is MeshInstance3D:
			l.append(m)
		if l.is_empty():
			vides.append(it)
		elif Modeles284.a(str(it)):
			var b: AABB = (l[0] as MeshInstance3D).mesh.get_aabb()
			for k in l:
				b = b.merge((k as MeshInstance3D).mesh.get_aabb())
			if b.size.length() > 1.4 or b.size.length() < 0.015 or b.position.y < -0.09:
				gros.append("%s %s" % [it, b])
			if l.size() > 14:
				lourds.append("%s %d" % [it, l.size()])
		m.free()
	_ok(vides.is_empty(), "les %d objets du sac ont un modèle (sans : %s)" % [inventory_v28.ITEMS.size(), str(vides)])
	_ok(gros.is_empty(), "les modèles de la V284 ont une taille raisonnable, posés au sol (%s)" % str(gros))
	_ok(lourds.is_empty(), "…et peu de morceaux (%s)" % str(lourds))
	var p0: Vector3 = _player_pos_v27()
	inventory_v28.spawn_pickup("essai284", "guitare_rouille", 1, p0 + Vector3(1.0, 0, 0))
	var vu: int = 0
	for pk in inventory_v28.pickups:
		if str(pk["uid"]) == "essai284":
			for mi in (pk["node"] as Node).find_children("*", "MeshInstance3D", true, false):
				if mi.name != "Eclat" and (mi as MeshInstance3D).is_visible_in_tree():
					vu += 1
	_ok(vu >= 5, "Germaine-la-Terrible, posée par terre, se voit (%d morceaux)" % vu)
	# --- les bruitages
	var re := RegEx.create_from_string("(?:\\bsfx|sfx_v50\\.play|sfx_v50\\.here)\\(\"([a-z][a-z0-9_]*[a-z0-9])\"")
	var muets: Dictionary = {}
	var n: int = 0
	for f in _scripts284("res://scripts"):
		if str(f).ends_with("virus_v96.gd"):
			continue                                 # (le mini-jeu fabrique ses propres sons)
		for r in re.search_all(FileAccess.get_file_as_string(f)):
			n += 1
			if sfx_v50._variants(r.get_string(1)).is_empty():
				muets[r.get_string(1)] = f
	_ok(n > 600 and muets.is_empty(), "%d bruitages demandés, tous existent (muets : %s)" % [n, str(muets)])
	# --- les quêtes
	var ids: Dictionary = {}
	for np in npcs_v31:
		if is_instance_valid(np):
			ids[str(np.profile.get("id", ""))] = true
	var J: Node = journal_v56
	var manque: Array = []
	for q in J.QUETES:
		var qid: String = str(q["id"])
		if str(q.get("donneur", "")) != "" and not ids.has(str(q["donneur"])):
			manque.append([qid, "donneur", q["donneur"]])
		for e in q.get("etapes", []):
			if e.has("pnj") and not ids.has(str(e["pnj"])):
				manque.append([qid, "habitant", e["pnj"]])
			var obs: Array = (e["objets"] as Dictionary).keys() if e.get("objets") is Dictionary else (e.get("objets", []) as Array).duplicate()
			for c in ["prend", "donne"]:
				for p in e.get(c, []):
					obs.append(p[0])
			for o in obs:
				if not inventory_v28.ITEMS.has(str(o)):
					manque.append([qid, "objet", o])
			var ls: Array = e.get("lieux", []) + e.get("apparait", [])
			if e.has("lieu"):
				ls.append(e["lieu"])
			for w in ls:
				if not J.lieux.has(str(w)):
					manque.append([qid, "lieu", w])
		for o2 in q.get("recompense", {}).get("objets", []):
			if not inventory_v28.ITEMS.has(str(o2[0])):
				manque.append([qid, "récompense", o2[0]])
	_ok(J.QUETES.size() >= 121 and manque.is_empty(), "les %d quêtes ont tout ce qu'il leur faut (manque : %s)" % [J.QUETES.size(), str(manque)])
