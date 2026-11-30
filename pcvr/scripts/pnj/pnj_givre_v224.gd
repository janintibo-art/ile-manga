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


func take_hit(damage: int, from_pos: Vector3) -> void:
	super.take_hit(damage, from_pos)
	_g_colere = 5.0
	_g_t = 0.0
