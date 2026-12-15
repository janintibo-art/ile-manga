## V272 : les cheveux et les barbes des habitants. De loin, les brins fins des mèches se découpaient en lambeaux
## (des trous jusqu'à la peau) ; on voyait la peau entre les mèches (la raie, le menton). Les mèches gardent leur
## couverture de loin (cheveux_v64.gdshader, « v272 »), la peau sous une coiffure ou une barbe prend la teinte
## sombre des racines (peau_v64.gdshader, « sous_cheveux », « sous_barbe »), sauf sous une crête ou un crâne
## chauve ; corps_v64.poils_appliquer remet un habitant comme avant (pour comparer sur le PC).
const NOM := "58_poils"
const CORPS272 = preload("res://scripts/pnj/corps_v64.gd")
const FIG272 = preload("res://scripts/pnj/figurant_v81.gd")


func _mat272(v: Dictionary, k: String) -> ShaderMaterial:
	var mi: Variant = v.get(k)
	if mi is MeshInstance3D and (mi as MeshInstance3D).material_override is ShaderMaterial:
		return (mi as MeshInstance3D).material_override as ShaderMaterial
	return null


func _f272(m: ShaderMaterial, p: String) -> float:
	if m == null:
		return -1.0
	var x: Variant = m.get_shader_parameter(p)
	if x == null:
		return 0.0
	if x is Vector3:
		return (x as Vector3).x
	if x is bool:
		return 1.0 if x else 0.0
	return float(x)


func _serie() -> void:
	# les règles (sans habitant)
	var l1: Dictionary = CORPS272._sous_poils({"cheveux_style": "long", "barbe_style": "barbe_moustache", "cheveux": [0.4, 0.25, 0.1]}, {})
	_ok(float(l1.get("sous_cheveux", 0.0)) == 1.0, "sous une coiffure : la peau du crâne aux racines")
	_ok(l1.get("sous_barbe", []) == [1.0, 0.0, 0.0], "sous une moustache : la lèvre seulement (%s)" % str(l1.get("sous_barbe")))
	var po272: Array = l1.get("poils", [])
	_ok(po272.size() == 3 and absf(float(po272[0]) - 0.4) < 0.001 and absf(float(po272[2]) - 0.1) < 0.001, "la peau sous la barbe à la couleur de la barbe (sans « poils » : les cheveux)")
	var l2: Dictionary = CORPS272._sous_poils({"cheveux_style": "crete", "barbe_style": ""}, {})
	_ok(not l2.has("sous_cheveux") and not l2.has("sous_barbe"), "une crête : les côtés rasés restent rasés")
	var l3: Dictionary = CORPS272._sous_poils({"cheveux_style": "chauve_couronne", "barbe_style": "barbe_longue"}, {"sans_barbe": true})
	_ok(not l3.has("sous_cheveux") and not l3.has("sous_barbe"), "un crâne chauve, une barbe ôtée (sous un masque) : rien dessous")
	var lk: Dictionary = {"cheveux_style": "long"}
	CORPS272._sous_poils(lk, {})
	_ok(not lk.has("sous_cheveux"), "la fiche du corps n'est pas touchée (une copie)")
	_ok(CORPS272.poils_v272, "les mèches retouchées sont celles du jeu")
	# un habitant barbu et chevelu : Hilaire (Pile-ou-Face)
	var p272: Vector3 = _pos() + Vector3(3.0, 0.0, 0.0)
	var f272: Node = FIG272.spawn(self, self, {"id": "hilaire", "nom": "Hilaire", "corps": "hilaire"}, p272, Vector3(0, 0, 1), "debout")
	f272.set("follow", false)
	var n272: Node3D = f272.get("npc")
	if n272.has_method("body64_build"):
		n272.call("body64_build")
	await _att(0.5)
	var v272: Dictionary = n272.get("v64")
	var peau272: ShaderMaterial = _mat272(v272, "peau")
	var ch272: ShaderMaterial = _mat272(v272, "cheveux")
	var ba272: ShaderMaterial = _mat272(v272, "barbe")
	_ok(peau272 != null and ch272 != null and ba272 != null, "Hilaire : sa peau, ses cheveux, sa barbe")
	_ok(_f272(ch272, "v272") == 1.0 and _f272(ba272, "v272") == 1.0, "ses mèches : la couverture gardée de loin")
	_ok(_f272(peau272, "sous_cheveux") == 1.0 and _f272(peau272, "sous_barbe") == 1.0, "sa peau : sombre sous les cheveux et sous la barbe")
	var lv: Variant = v272.get("look_v271")
	_ok(lv is Dictionary and not (lv as Dictionary).has("sous_cheveux"), "l'apparence d'avant est gardée (pour comparer)")
	# comme avant, puis de nouveau retouché
	CORPS272.poils_appliquer(v272, false)
	var peau_b: ShaderMaterial = _mat272(v272, "peau")
	_ok(_f272(ch272, "v272") == 0.0 and _f272(peau_b, "sous_cheveux") == 0.0 and _f272(peau_b, "sous_barbe") == 0.0, "poils_appliquer(faux) : comme en V271")
	_ok(CORPS272.poils_v272, "poils_appliquer ne change pas le réglage du jeu")
	CORPS272.poils_appliquer(v272, true)
	var peau_c: ShaderMaterial = _mat272(v272, "peau")
	_ok(_f272(ch272, "v272") == 1.0 and _f272(peau_c, "sous_cheveux") == 1.0, "poils_appliquer(vrai) : retouché de nouveau")
	f272.queue_free()
	# les shaders
	var sh1: String = (load("res://shaders/cheveux_v64.gdshader") as Shader).code
	var sh2: String = (load("res://shaders/peau_v64.gdshader") as Shader).code
	_ok(sh1.contains("garde_mip") and sh1.contains("uniform bool v272"), "le shader des mèches : la couverture par niveau de mip")
	_ok(sh2.contains("sous_cheveux") and sh2.contains("sous_barbe"), "le shader de la peau : sous les mèches")
