extends "res://scripts/pnj/pnj_boucan_v75.gd"
## V224 : un Givré de Pogo-les-Glaces, le peuple du héros (la banquise d'Ysmara). Même vie réglée par
## l'heure que les autres, et les postures du Boucan (le pogo, le chant, la guitare, la basse, la batterie :
## chaque soir, le concert). Son corps est celui du héros (fiche « givre » : givres_v224/corps.gd) : la tête
## ronde et jaune, la crête ou une coiffe, le cuir clouté à sa couleur. Son visage est dessiné par la
## matière : il cligne des yeux, sa bouche suit son humeur (elle tombe quand on le fâche, il fronce les
## sourcils quand on le frappe) et remue quand il parle.

const CorpsG = preload("res://scripts/givres_v224/corps.gd")

var givre_mat: ShaderMaterial
var givre_bouche: float = 0.7           # ce que montre la bouche (-1 la moue … 1 le grand sourire)
var givre_parle: bool = false
var _g_t: float = 0.0
var _g_colere: float = 0.0
var _g_sourcils: float = 0.0


func _tenue_du_heros() -> bool:
	return true


## Le corps du héros, à la couleur de chacun (au lieu du teint des habitants d'avant la V64).
func _tint_old_body() -> void:
	var look: Dictionary = (profile.get("givre", {}) as Dictionary).duplicate()
	look["phase"] = float(abs(hash(str(profile.get("id", "x")))) % 100) / 100.0
	_g_sourcils = float(look.get("sourcils", 0.0))
	givre_mat = CorpsG.habiller(model, look)
	var taille: float = float(look.get("taille", 1.0))
	if absf(taille - 1.0) > 0.01:
		model.scale = Vector3.ONE * taille


func _accessories() -> void:
	if skel != null:
		CorpsG.coiffer(skel, profile.get("givre", {}))


func face_height() -> float:
	return CorpsG.TETE_C.y * (model.scale.y if model != null else 1.0)


func _process(delta: float) -> void:
	super._process(delta)
	_g_colere = maxf(0.0, _g_colere - delta)
	_g_t -= delta
	if _g_t > 0.0 or givre_mat == null:
		return
	_g_t = 0.12
	var h: float = float(brain.humeur) if brain != null else 0.6
	var vise: float = clampf(0.15 + h * 1.1, -1.0, 1.0)
	if _g_colere > 0.0:
		vise = -0.9
	givre_bouche = move_toward(givre_bouche, vise, 0.25)
	givre_parle = not _asleep and (state == "parle" or (bubble != null and bubble.visible and bubble_clock > 0.0))
	givre_mat.set_shader_parameter("humeur", givre_bouche)
	givre_mat.set_shader_parameter("parle", 1.0 if givre_parle else 0.0)
	givre_mat.set_shader_parameter("sourcils", -1.0 if _g_colere > 0.0 else (_g_sourcils if h > -0.3 else minf(_g_sourcils, -0.6)))


# =================================================================== V252 : patiner, sculpter

var _pat_on: bool = false
var _pat_t: float = 0.0             # où l'on en est sur l'ovale de la patinoire (un angle)


func _activity(delta: float, dist: float, to_player: Vector3) -> void:
	if pose == "patiner":
		_patiner(delta, dist, to_player)
		return
	_pat_on = false
	if pose == "sculpter":
		# Névé à ses statues, Banquise à ses blocs : le geste du peintre, sans la bombe
		_bo_props("")
		if dist < 2.2:
			_face(to_player, delta, 3.0)
			_play("v28/idle", 0.4)
		else:
			_play("v56/peindre", 0.4)
		return
	super._activity(delta, dist, to_player)


## V252 : à la Patinoire du Dégel, on glisse en rond sur l'ovale (la posture du skate, sans planche) ; on
## s'arrête pour parler.
func _patiner(delta: float, dist: float, to_player: Vector3) -> void:
	_bo_props("")
	var v: Node = azur.get("ville") if azur != null else null
	if v == null or not (v.get("objets") as Dictionary).has("patinoire"):
		_play("v28/idle", 0.4)
		return
	var c: Vector3 = v.objets["patinoire"]
	var a: float = float((v.get("glaciere") as Dictionary).get("patin_a", 9.0))
	var b: float = float((v.get("glaciere") as Dictionary).get("patin_b", 6.0))
	if not _pat_on:
		_pat_on = true
		var rel: Vector3 = global_position - c
		_pat_t = atan2(rel.z / b, rel.x / a)
	if dist < 2.4:
		_face(to_player, delta, 3.0)
		_play("v28/idle", 0.4)
		return
	_pat_t = wrapf(_pat_t + delta * 0.3, -PI, PI)
	global_position = Vector3(c.x + cos(_pat_t) * a, c.y + 0.12, c.z + sin(_pat_t) * b)
	var tg := Vector3(-sin(_pat_t) * a, 0.0, cos(_pat_t) * b)
	rotation.y = atan2(tg.x, tg.z)
	_play("bo/skate", 0.3)
	if _body != null:
		_body.global_transform = Transform3D(Basis(Vector3.UP, rotation.y), global_position)


func take_hit(damage: int, from_pos: Vector3) -> void:
	super.take_hit(damage, from_pos)
	_g_colere = 5.0
	_g_t = 0.0
