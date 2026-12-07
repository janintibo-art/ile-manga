extends Node3D
## Extension « Le Château d'Ombrelac » (v22) : les rideaux des douze lits à baldaquin des dortoirs.
##  - Le long d'un lit (du côté gauche, en regardant la tête), E (la gâchette en VR) dénoue les embrasses et
##    tire les rideaux tout autour du lit ; encore E, on les rouvre et on les renoue aux colonnes.
##  - Les rideaux sont dessinés par les dortoirs (dortoirs_ombrelac.gd, _rideaux_tires) : les noués et les
##    tirés sont deux maillages à part, on montre l'un ou l'autre.
##  - Les lits aux rideaux tirés : ombrelac.state["rideaux"] (leurs numéros).

const PORTEE: float = 0.95

var main: Node
var ombrelac: Node
var chateau: Node3D
var objets: Node
var liste: Array = []                    # {noues, fermes, a, b, face, velours, n, tire}


func build(the_main: Node, the_ombrelac: Node, the_chateau: Node3D, the_objets: Node) -> void:
	main = the_main
	ombrelac = the_ombrelac
	chateau = the_chateau
	objets = the_objets
	name = "Ombrelac_rideaux"
	var xf: Transform3D = chateau.global_transform if chateau.is_inside_tree() else chateau.transform
	var dortoirs: Node = chateau.get_node_or_null("Ombrelac_dortoirs")
	var src: Array = []
	if dortoirs != null and dortoirs.get("rideaux") is Array:
		src = dortoirs.rideaux
	else:
		for b in chateau.get_children():
			if b.get("rideaux") is Array:
				src = b.rideaux
	var me = self
	for r0 in src:
		var r: Dictionary = (r0 as Dictionary).duplicate()
		r["n"] = liste.size()
		r["tire"] = false
		liste.append(r)
		if objets != null and objets.has_method("ajouter"):
			var face: Vector3 = (xf.basis * (r["face"] as Vector3)).normalized()
			objets.ajouter({"id": "omr_%d" % int(r["n"]), "a": xf * (r["a"] as Vector3), "b": xf * (r["b"] as Vector3),
				"face": face, "portee": PORTEE, "prio": -0.05,
				"verbe": func(): return me.verbe(r), "call": func(): me.basculer(r)})


func verbe(r: Dictionary) -> String:
	return "ouvrir les rideaux du lit" if bool(r["tire"]) else "tirer les rideaux du lit"


func basculer(r: Dictionary) -> void:
	r["tire"] = not bool(r["tire"])
	_montrer(r)
	var fm: Node3D = r["fermes"]
	var at: Variant = null
	if fm.is_inside_tree() and chateau != null:
		at = chateau.global_transform * (r["a"] as Vector3) + Vector3(0, 1.2, 0)
	_sfx("fendre_air", at)
	_noter()


func _montrer(r: Dictionary) -> void:
	var nn: MeshInstance3D = r["noues"]
	var fm: MeshInstance3D = r["fermes"]
	if not is_instance_valid(nn) or not is_instance_valid(fm):
		return
	nn.visible = not bool(r["tire"])
	fm.visible = bool(r["tire"])


## (pour les tests) les rideaux tirés de ce lit ?
func tire(n: int) -> bool:
	return n >= 0 and n < liste.size() and bool(liste[n]["tire"])


func nombre_tires() -> int:
	return liste.filter(func(r): return bool(r["tire"])).size()


func _sfx(nom: String, at: Variant = null) -> void:
	if main != null and main.has_method("sfx"):
		main.sfx(nom, at, -8.0)


# =================================================================== la partie

func _st() -> Array:
	if ombrelac == null:
		return []
	if not (ombrelac.state.get("rideaux") is Array):
		ombrelac.state["rideaux"] = []
	return ombrelac.state["rideaux"]


func _noter() -> void:
	var a: Array = _st()
	a.clear()
	for r in liste:
		if bool(r["tire"]):
			a.append(int(r["n"]))


func apres_chargement() -> void:
	var a: Array = _st()
	for r in liste:
		r["tire"] = a.has(int(r["n"])) or a.has(float(r["n"]))
		_montrer(r)
