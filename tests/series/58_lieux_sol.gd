## V284 : chaque lieu où un habitant va dans sa journée (debout ou assis) a un sol, tout près sous ses pieds : à
## Cliquetis, le grutier et les flâneurs du quai se tenaient dans le ciel, 28 m au-dessus du port. On prend tous les
## lieux des emplois du temps, on sonde le sol sous chacun ; un lieu sans sol est revu avec le joueur à côté.
const NOM := "58_lieux_sol"


func _sol284(p: Vector3, haut: float, bas: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * haut, p + Vector3.DOWN * bas, 0xFFFFFFFF)
	var ex: Array = []
	for k in 8:
		q.exclude = ex
		var r: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
		if r.is_empty():
			return -INF
		if not (r["collider"] is CharacterBody3D) and not (r["collider"] is Area3D):
			return (r["position"] as Vector3).y
		ex.append(r["rid"])
	return -INF


func _serie() -> void:
	var lieux: Dictionary = {}
	for np in npcs_v31:
		if not is_instance_valid(np) or np.get("agenda") == null or np.get("azur") == null or not (np.azur.get("spots") is Dictionary):
			continue
		if (np as Node3D).global_position.z > 4000.0:
			continue
		for t in np.agenda:
			for w in (t[2] if t[2] is Array else [t[2]]):
				var nom: String = str(w)
				if np.azur.spots.has(nom) and np.azur.spots[nom] is Dictionary and np.azur.spots[nom].has("pos"):
					var p: Vector3 = np.azur.spots[nom]["pos"]
					lieux["%s %s" % [nom, p.snapped(Vector3.ONE * 0.1)]] = [p, str(np.get("display_name")), str(np.azur.spots[nom].get("pose", ""))]
	print("LIEUX ", lieux.size())
	var doute: Array = []
	for k in lieux:
		var p1: Vector3 = lieux[k][0]
		if _sol284(p1, 0.6, 1.3) == -INF:
			doute.append(k)
	print("DOUTE ", doute.size())
	var faux: Array = []
	for k2 in doute:
		var p2: Vector3 = lieux[k2][0]
		place_player_v35(p2 + Vector3(1.5, 0.5, 1.5), Vector3.FORWARD)
		await _att(0.35)
		var ok2: bool = _sol284(p2, 0.6, 1.3) > -INF
		if not ok2 and str(lieux[k2][2]) == "assis":
			# assis au bord d'un quai, les jambes dans le vide : le sol est juste derrière
			for d2 in [Vector3(1.2, 0, 0), Vector3(-1.2, 0, 0), Vector3(0, 0, 1.2), Vector3(0, 0, -1.2)]:
				ok2 = ok2 or _sol284(p2 + d2, 0.6, 1.3) > -INF
		if not ok2:
			faux.append("%s (%s, %s) sol %.2f" % [k2, lieux[k2][1], lieux[k2][2], _sol284(p2, 0.6, 60.0) - p2.y])
	for f in faux:
		print("FAUX ", f)
	_ok(lieux.size() > 600 and faux.is_empty(), "les %d lieux des habitants ont un sol sous les pieds (sans : %d)" % [lieux.size(), faux.size()])
