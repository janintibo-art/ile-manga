## V248 : le grand contrôle des règles (lancé par tests/outils/audit_regles.py, collé à la fin de main.gd
## comme une série). Le jeu a des règles pour rester fluide (tests/memoire/regles_fluidite.md) : un petit
## objet a une portée de vue, une lampe s'éteint de loin, des particules lointaines ne sont plus calculées,
## ce qui est loin ne travaille pas à chaque image, un gros maillage a ses paliers de loin, rien n'est
## dessiné sous terre pour rien, et le relief ne cache pas ce qu'on peut voir par un trou.
## Ici, on passe TOUT ce qui existe en revue (chaque nœud du jeu, une fois), et l'on range ce qui échappe à
## une règle par famille (le script qui l'a fabriqué). Ce n'est pas une mesure de temps : c'est la liste de
## qui échappe à quoi. Lignes : REG (un compte par passe, règle et famille), REG_EX (des exemples).
const NOM := "audit_regles"
var _rg_args: Dictionary = {}


## Une passe : le recensement (tests/series/_regles.gd), écrit dans le journal.
func _rg_passe(passe: String) -> void:
	var avant: int = _rg_liste.size()
	await _rg_a_jour()
	var r: Dictionary = _rg_recenser(passe)
	var ou: Vector3 = r["ou"]
	var dessin: Array = r["dessin"]
	var lampes: Array = r["lampes"]
	print("REG_PASSE\t%s\t%d\t%d\t%d\t%d" % [passe, int(ou.x), int(ou.y), int(ou.z), int(r["noeuds"])])
	print("REG_DESSIN\t%s\t%d\t%d\t%d\t%d" % [passe, dessin[0], dessin[1], dessin[2], dessin[3]])
	print("REG_LAMPES\t%s\t%d\t%d\t%d\t%d\t%d" % [passe, lampes[0], lampes[1], lampes[2], lampes[3], lampes[4]])
	var d: Dictionary = r["d"]
	for cle in d:
		var x: Array = d[cle]
		print("REG\t%s\t%s\t%d\t%d\t%d\t%d\t%d\t%d" % [passe, cle, x[0], x[1], x[2], x[3], x[4], x[5]])
	for k in range(avant, _rg_liste.size()):
		var e: Array = _rg_liste[k]
		print("REG_EX\t%s\t%s\t%s\t%s\t%s" % [e[0], e[1], e[2], e[3], e[4]])


func _serie() -> void:
	var fa := FileAccess.open("res://audit_args.json", FileAccess.READ)
	if fa != null:
		_rg_args = JSON.parse_string(fa.get_as_text())
	_rg_max_ex = int(_rg_args.get("exemples", 3))
	if temps_v56 != null:
		temps_v56.hour = float(_rg_args.get("heure", 14.0))
	# on attend que tout ce qui se prépare après le chargement soit prêt : les paliers de loin, le cache des
	# îles aériennes, le relief qui cache
	var garde := 0
	while garde < 1200 and ((allege_v211 != null and not allege_v211.tout_fini()) or (cache_v215 != null and not cache_v215.pret) or (occlusion_v232 != null and not occlusion_v232.pret)):
		await _att(0.5)
		garde += 1
	print("REG_PRET\t%d\t%s\t%s\t%s" % [garde, str(allege_v211 != null and allege_v211.tout_fini()), str(cache_v215 != null and cache_v215.pret), str(occlusion_v232 != null and occlusion_v232.pret)])
	await _att(float(_rg_args.get("attente", 4.0)))
	var depart: Vector3 = _player_pos_v27() + Vector3(0, 0.3, 0)
	await _rg_passe("depart")
	for l in _rg_args.get("lieux", []):
		var ou_l := Vector3.INF
		if (l as Array).size() >= 4:
			ou_l = Vector3(float(l[1]), float(l[2]), float(l[3]))
		elif teleport_v58 != null:
			var sp_l: Array = teleport_v58.spot(str(l[0]))
			if sp_l.size() >= 1 and sp_l[0] is Vector3:
				ou_l = sp_l[0]
		if ou_l == Vector3.INF:
			continue
		place_player_v35(ou_l, Vector3.FORWARD)
		await _att(float(_rg_args.get("attente", 4.0)))
		await _rg_passe(str(l[0]))
	if bool(_rg_args.get("maison", true)) and maisons_v81 != null and testeur_v78 != null:
		# dans une maison (la famille à table) : ce que la pièce coûte, et ce qui reste dessiné dehors
		place_player_v35(Vector3(0.0, _height_at(0.0, 0.0) + 0.3, 0.0), Vector3.FORWARD)
		await _att(1.0)
		testeur_v78._visit("famille")
		await _att(0.5)
		for k_m in range(80):
			if not maisons_v81.busy:
				break
			await _att(0.1)
		if maisons_v81.inside:
			await _att(1.0)
			await _rg_passe("maison")
		_ranger()
		place_player_v35(depart, Vector3.FORWARD)
		await _att(2.0)
	if bool(_rg_args.get("nuit", true)) and temps_v56 != null:
		# la nuit : les lampes sont allumées, la foule est rentrée
		place_player_v35(depart, Vector3.FORWARD)
		temps_v56.hour = 23.0
		await _att(float(_rg_args.get("attente", 4.0)) + 2.0)
		await _rg_passe("nuit")
		# le réglage « Lampes lointaines : éteintes » (Paramètres > Image) : ce qu'il change, du même endroit
		if portee_v192 != null and portee_v192.has_method("regler_lampes_loin"):
			var choix_l: bool = portee_v192.lampes_loin_eteintes
			portee_v192.regler_lampes_loin(true, false)
			await _images(3)
			await _rg_passe("nuit, lampes lointaines éteintes")
			portee_v192.regler_lampes_loin(choix_l, false)
		# la nuit, au milieu de Néopolis (la ville aux mille lampes)
		if teleport_v58 != null:
			var sp_neo: Array = teleport_v58.spot("neo")
			if sp_neo.size() >= 1 and sp_neo[0] is Vector3:
				place_player_v35(sp_neo[0], Vector3.FORWARD)
				await _att(float(_rg_args.get("attente", 4.0)))
				await _rg_passe("nuit_neopolis")
		place_player_v35(depart, Vector3.FORWARD)
		temps_v56.hour = float(_rg_args.get("heure", 14.0))
	if bool(_rg_args.get("ysmara", true)) and planete_v222 != null:
		planete_v222.load_data({"lieu": "ysmara", "voyages": 1})
		await _att(float(_rg_args.get("attente", 4.0)) + 4.0)
		await _rg_passe("ysmara")
		var ec: Variant = planete_v222.get("eclats")
		if ec != null and ec.get("ville") != null and (ec.ville.points as Dictionary).has("place_0"):
			place_player_v35((ec.ville.points["place_0"] as Vector3) + Vector3(0, 0.3, 0), Vector3.LEFT)
			await _att(float(_rg_args.get("attente", 4.0)))
			await _rg_passe("ysmara_ville")
	if occlusion_v232 != null and occlusion_v232.get("trous_tard") != null:
		print("REG_RELIEF\t%d\t%d\t%d\t%d" % [int(occlusion_v232.trous_objets), int(occlusion_v232.trous_tard), int(occlusion_v232.carres_retires), int(occlusion_v232.triangles)])
		for q in occlusion_v232.trous_tard_qui:
			print("REG_RELIEF_QUI\t%s" % str(q))
	if portee_v192 != null and portee_v192.get("_lents") != null:
		print("REG_LENTS\t%d" % (portee_v192._lents as Array).size())
	print("REG_FIN")
