extends SceneTree
## Le catalogue (V266) : ce que le code du jeu sait de lui-même, rangé en JSON pour faire_catalogue.py.
## Lancé par tests/outils/catalogue/faire_catalogue.py (Godot sans écran, sans charger le monde) :
##   - les habitants : toutes les fiches (« id », « nom », et une réplique, un titre ou une maison) des
##     scripts du jeu, par leurs constantes et par all_profiles() / fiches() ; le fichier où elles sont ;
##   - les quêtes du carnet et les grandes aventures (journal_v56) ;
##   - les objets (inventory_v28.ITEMS), les sorts (sorts_v67).
## Rien ne se construit : seuls les scripts sont lus.

var out: Dictionary = {"fiches": [], "quetes": [], "aventures": [], "objets": {}, "sorts": {}, "fichiers": 0}
var _vus: Dictionary = {}


func _initialize() -> void:
	var dest: String = OS.get_cmdline_user_args()[0]
	var liste: Array = []
	_lister("res://scripts", liste)
	for p in liste:
		_lire(str(p))
	var J: Script = load("res://scripts/journal_v56.gd")
	var jc: Dictionary = J.get_script_constant_map()
	for q in jc["QUETES"]:
		out["quetes"].append(_propre(q))
	for a in jc["AVENTURES"]:
		out["aventures"].append(_propre(a))
	var I: Script = load("res://scripts/inventory_v28.gd")
	out["objets"] = _propre(I.get_script_constant_map()["ITEMS"])
	var So: Script = load("res://scripts/sorts_v67.gd")
	var sc: Dictionary = So.get_script_constant_map()
	out["sorts"] = {"ordre": _propre(sc.get("ORDRE", [])), "info": _propre(sc.get("INFO", {}))}
	var f := FileAccess.open(dest, FileAccess.WRITE)
	f.store_string(JSON.stringify(out))
	f.close()
	print("CATALOGUE_FINI %d fichiers, %d fiches, %d quêtes, %d aventures, %d objets" % [int(out["fichiers"]), (out["fiches"] as Array).size(),
		(out["quetes"] as Array).size(), (out["aventures"] as Array).size(), (out["objets"] as Dictionary).size()])
	quit()


func _lister(dir: String, liste: Array) -> void:
	var d := DirAccess.open(dir)
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".gd"):
			liste.append(dir + "/" + f)
	for sd in d.get_directories():
		_lister(dir + "/" + sd, liste)


func _lire(p: String) -> void:
	var s: Script = load(p)
	if s == null:
		return
	out["fichiers"] = int(out["fichiers"]) + 1
	var src: String = p.trim_prefix("res://scripts/")
	var cm: Dictionary = s.get_script_constant_map()
	for k in cm:
		_chercher(cm[k], src, 0)
	for m in s.get_script_method_list():
		var nom: String = str(m.get("name", ""))
		if nom in ["all_profiles", "fiches"] and (m.get("args", []) as Array).is_empty() and (int(m.get("flags", 0)) & METHOD_FLAG_STATIC) != 0:
			var r: Variant = s.call(nom)
			_chercher(r, src, 0)


func _chercher(v: Variant, src: String, prof: int) -> void:
	if prof > 6:
		return
	if v is Dictionary:
		var d: Dictionary = v
		if d.get("id") is String and d.get("nom") is String and (d.has("repliques") or d.has("titre") or d.has("maison")):
			var id: String = str(d["id"])
			if not _vus.has(id):
				_vus[id] = true
				var q: Dictionary = d.get("quete", {}) if d.get("quete") is Dictionary else {}
				out["fiches"].append({"id": id, "nom": str(d["nom"]), "titre": str(d.get("titre", "")), "src": src,
					"village": str(d.get("village", d.get("groupe", ""))), "maison": str(d.get("maison", "")),
					"boutique": d.get("boutique") is Dictionary and not (d["boutique"] as Dictionary).is_empty(),
					"quete": _propre(q)})
			return
		for k in d:
			if d[k] is Dictionary or d[k] is Array:
				_chercher(d[k], src, prof + 1)
	elif v is Array:
		for x in v:
			if x is Dictionary or x is Array:
				_chercher(x, src, prof + 1)


## Une copie qui passe en JSON (sans couleurs, vecteurs, ressources).
func _propre(v: Variant) -> Variant:
	if v is Dictionary:
		var o: Dictionary = {}
		for k in v:
			o[str(k)] = _propre(v[k])
		return o
	if v is Array:
		var a: Array = []
		for x in v:
			a.append(_propre(x))
		return a
	if v is String or v is int or v is float or v is bool or v == null:
		return v
	if v is StringName:
		return str(v)
	return str(v)
