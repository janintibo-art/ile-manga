extends "res://scripts/allie_v71.gd"
## V237 : un Sondeur de Vertige dans la cordée du joueur (Ysmara). Même compagnon que ceux de Montjoie
## (allie_v71 : suivre, attendre, se battre, s'asseoir à bout de souffle, ne jamais mourir), avec le vrai
## corps d'Éclat de l'habitant (pnj/pnj_eclat_v236.gd : la peau de basalte, la crête, les éclats d'épaule,
## les yeux et les cristaux qui luisent plus fort la nuit), une arme de cristal, et un rôle :
##  - Onyx, le bouclier : un bouclier de basalte et une masse ; beaucoup de souffle ; il dit quand il a pris
##    un coup pour toi ;
##  - Druse, la soigneuse : soigne le joueur et le bénit (comme Pétronille, sans trébucher) ;
##  - Fulgurite, la mage : la foudre en zone (comme Violette, sans se foudroyer elle-même) ;
##  - Jais, l'éclaireuse : un arc ; elle garde ses distances, tire, et prévient quand quelque chose approche ;
##  - Grenat, le bretteur : charge le plus gros (comme Tancrède, sans se prendre dans sa cape) ;
##  - Tuf, le porteur : un gros marteau, des coups lents et lourds, beaucoup de souffle ;
##  - Géode, le barde : chante une bénédiction de cordée (+1 de force) et se bat au diapason.
## Ses répliques : pnj/sondeurs_textes_v237.gd. Ysmara n'a pas de mer : jamais d'eau profonde ; il attend
## quand le joueur conduit le Bourlingueur.

const PNJ_ECLAT := "res://scripts/pnj/pnj_eclat_v236.gd"
const TEXTES_SONDEURS := "res://scripts/pnj/sondeurs_textes_v237.gd"
const ROLES := {"onyx": "", "druse": "petronille", "fulgurite": "violette", "jais": "archer", "grenat": "tancrede", "tuf": "", "geode": "barde"}
const SOUFFLE := {"onyx": 12, "druse": 8, "fulgurite": 5, "jais": 8, "grenat": 9, "tuf": 12, "geode": 8}
const COUPS := {"onyx": [1.5, 3], "druse": [1.8, 1], "fulgurite": [1.6, 2], "jais": [1.4, 2], "grenat": [1.2, 3], "tuf": [2.1, 5], "geode": [1.6, 2]}

static var _sondeurs_textes: Dictionary = {}

var _lueur_t: float = 0.0
var _veille_t: float = 2.0
var _pv_vu: int = -1
var _fleches: Array = []


func _role() -> String:
	return str(ROLES.get(id, ""))


func _clumsy() -> bool:
	return false


func _melee_stats() -> Array:
	return COUPS.get(id, [1.4, 3])


func _endurance_max() -> int:
	return int(SOUFFLE.get(id, 8))


# =================================================================== le corps

func _build_body() -> void:
	var scr: Script = load(PNJ_ECLAT)
	npc = scr.new()
	add_child(npc)
	var chef: Node = mgr.get("island") if mgr != null else null
	# l'objet tenu par l'habitant (le bâton à boule de Fulgurite) laisse la place à son arme de cristal
	var fiche: Dictionary = profile.duplicate(true)
	if fiche.has("demon"):
		(fiche["demon"] as Dictionary).erase("objet")
	npc.setup(main, fiche, {"ici": global_position}, {"ici": []}, "ici")
	if chef != null:
		npc.setup_azur(chef, fiche)
	npc.body64_build()
	npc.position = Vector3.ZERO
	npc.rotation = Vector3.ZERO
	# ce n'est plus un habitant : ni cible, ni passant
	for gr in ["cibles_v28", "pnj_v31"]:
		if npc.is_in_group(gr):
			npc.remove_from_group(gr)
	npc.set_process(false)
	npc.set_physics_process(false)
	var bd: Node = npc.get("_body")
	if bd != null:
		for c in bd.get_children():
			if c is CollisionShape3D:
				(c as CollisionShape3D).disabled = true
		(bd as CollisionObject3D).collision_layer = 0
		bd.process_mode = Node.PROCESS_MODE_DISABLED
	bubble = npc.get("bubble")
	if bubble == null:
		bubble = Label3D.new()
		bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		bubble.font_size = 38
		bubble.pixel_size = 0.0028
		bubble.outline_size = 12
		bubble.width = 620
		bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bubble.position = Vector3(0, 2.35, 0)
		bubble.no_depth_test = true
		add_child(bubble)
	bubble.visible = false
	var vl: Node = npc.get("vr_label")
	if vl != null:
		(vl as Node3D).visible = false
	anim = npc.get("anim")
	skel = npc.get("skel")
	_build_poses()
	_fallback_props(false)
	_lueur(true)
	_play("v28/idle")


## Les armes de cristal (la couleur du cristal de chacun), tenues à la main.
func _fallback_props(_has_props: bool) -> void:
	# (une copie plus sage que celle du corps : en bouquet, les cristaux d'une arme brûlaient au blanc)
	var cristal: Material = _m(Color(0.6, 0.9, 1.0), 0.2)
	if npc != null and npc.has_method("_mat_cristal"):
		var mc: StandardMaterial3D = (npc.call("_mat_cristal") as StandardMaterial3D).duplicate()
		mc.emission_energy_multiplier = 0.35
		mc.albedo_color = mc.albedo_color.darkened(0.2)
		cristal = mc
	var maille: Mesh = npc.cristal_maille() if npc != null and npc.has_method("cristal_maille") else _sph(0.5)
	var basalte := _m(Color(0.16, 0.16, 0.2), 0.75)
	var cuir := _m(Color(0.3, 0.18, 0.1), 0.75)
	var laiton := _m(Color(0.85, 0.65, 0.3), 0.3, 0.9)
	var bois := _m(Color(0.36, 0.24, 0.14), 0.7)
	match id:
		"onyx":
			var h: Node3D = _hold("RightHand")
			if h != null:
				_part(h, _cylm(0.02, 0.022, 0.5), cuir, Vector3(0, 0.1, 0))
				_part(h, _cylm(0.07, 0.06, 0.16, 6), basalte, Vector3(0, 0.38, 0))
				for k in range(4):
					var a: float = TAU * k / 4.0
					_part(h, maille, cristal, Vector3(cos(a) * 0.055, 0.36, sin(a) * 0.055), Vector3(0.035, 0.1, 0.035), Vector3(sin(a) * 0.6, 0, -cos(a) * 0.6))
			var b: Node3D = _hold("LeftForeArm")
			if b != null:
				# le bouclier : une dalle de basalte à six pans, cerclée de laiton, un cristal au centre
				var bouclier := Node3D.new()
				bouclier.position = Vector3(0.0, -0.02, -0.13)
				bouclier.rotation_degrees = Vector3(0, 0, 90)
				b.add_child(bouclier)
				_part(bouclier, _cylm(0.34, 0.34, 0.06, 6), basalte, Vector3.ZERO, Vector3.ONE, Vector3(0, 0, PI * 0.5))
				_part(bouclier, _cylm(0.365, 0.365, 0.025, 6), laiton, Vector3.ZERO, Vector3.ONE, Vector3(0, 0, PI * 0.5))
				for sx in [-1.0, 1.0]:
					_part(bouclier, maille, cristal, Vector3(sx * 0.03, 0, 0), Vector3(0.08, 0.1, 0.08), Vector3(0, 0, -sx * PI * 0.5))
		"druse":
			var h2: Node3D = _hold("RightHand")
			if h2 != null:
				_part(h2, _cylm(0.016, 0.019, 1.3), bois, Vector3(0, 0.2, 0))
				_part(h2, _cylm(0.03, 0.03, 0.05), laiton, Vector3(0, 0.84, 0))
				_part(h2, maille, cristal, Vector3(0, 0.85, 0), Vector3(0.06, 0.2, 0.06))
				for k in range(3):
					var a2: float = TAU * k / 3.0
					_part(h2, maille, cristal, Vector3(cos(a2) * 0.035, 0.86, sin(a2) * 0.035), Vector3(0.03, 0.1, 0.03), Vector3(sin(a2) * 0.5, 0, -cos(a2) * 0.5))
		"fulgurite":
			var h3: Node3D = _hold("RightHand")
			if h3 != null:
				_part(h3, _cylm(0.015, 0.02, 1.4), basalte, Vector3(0, 0.25, 0))
				for k in range(5):
					var a3: float = TAU * k / 5.0
					_part(h3, maille, cristal, Vector3(cos(a3) * 0.04, 0.92, sin(a3) * 0.04), Vector3(0.035, 0.16 + 0.04 * (k % 2), 0.035), Vector3(sin(a3) * 0.45, 0, -cos(a3) * 0.45))
				_part(h3, maille, cristal, Vector3(0, 0.92, 0), Vector3(0.05, 0.26, 0.05))
		"jais":
			var h4: Node3D = _hold("LeftHand")
			if h4 != null:
				# l'arc : une branche courbe de bois noir, ses bouts de cristal, la corde
				var n: int = 8
				var prev := Vector3.ZERO
				for k in range(n + 1):
					var t: float = float(k) / n
					var y: float = (t - 0.5) * 1.1
					var p := Vector3(0, y, -0.16 * (1.0 - pow((t - 0.5) * 2.0, 2)))
					if k > 0:
						var mid: Vector3 = (p + prev) * 0.5
						var dir: Vector3 = p - prev
						var mi: MeshInstance3D = _part(h4, _cylm(0.014, 0.014, dir.length() + 0.01, 6), _m(Color(0.1, 0.09, 0.1), 0.6), mid)
						mi.rotation = Vector3(atan2(dir.z, dir.y), 0, 0)
					prev = p
				_part(h4, maille, cristal, Vector3(0, 0.56, -0.005), Vector3(0.02, 0.07, 0.02))
				_part(h4, maille, cristal, Vector3(0, -0.56, -0.005), Vector3(0.02, 0.07, 0.02), Vector3(PI, 0, 0))
				_part(h4, _cylm(0.003, 0.003, 1.1, 4), _m(Color(0.85, 0.82, 0.7), 0.8), Vector3(0, 0, 0.0))
		"grenat":
			var h5: Node3D = _hold("RightHand")
			if h5 != null:
				_part(h5, _cylm(0.018, 0.018, 0.16), cuir, Vector3(0, 0.0, 0))
				_part(h5, _sph(0.026), laiton, Vector3(0, -0.09, 0))
				var garde := BoxMesh.new()
				garde.size = Vector3(0.2, 0.03, 0.04)
				_part(h5, garde, basalte, Vector3(0, 0.09, 0))
				# « Dernière Parole » : une lame de cristal rouge, longue et fine
				_part(h5, maille, cristal, Vector3(0, 0.1, 0), Vector3(0.035, 0.9, 0.012))
		"tuf":
			var h6: Node3D = _hold("RightHand")
			if h6 != null:
				_part(h6, _cylm(0.022, 0.026, 1.0), bois, Vector3(0, 0.2, 0))
				var tete := BoxMesh.new()
				tete.size = Vector3(0.3, 0.16, 0.16)
				_part(h6, tete, basalte, Vector3(0, 0.72, 0))
				_part(h6, _cylm(0.09, 0.09, 0.02, 8), laiton, Vector3(0.155, 0.72, 0), Vector3.ONE, Vector3(0, 0, PI * 0.5))
				_part(h6, maille, cristal, Vector3(-0.15, 0.72, 0), Vector3(0.05, 0.1, 0.05), Vector3(0, 0, PI * 0.5))
		"geode":
			var h7: Node3D = _hold("RightHand")
			if h7 != null:
				# le diapason de cristal : un bâton court, deux branches qui chantent
				_part(h7, _cylm(0.015, 0.018, 0.7), bois, Vector3(0, 0.1, 0))
				_part(h7, _cylm(0.03, 0.03, 0.04), laiton, Vector3(0, 0.46, 0))
				for sx in [-1.0, 1.0]:
					_part(h7, maille, cristal, Vector3(sx * 0.04, 0.47, 0), Vector3(0.022, 0.24, 0.022))


# =================================================================== paroles

func lines(key: String) -> Array:
	if _sondeurs_textes.is_empty() and ResourceLoader.exists(TEXTES_SONDEURS):
		var cm: Dictionary = load(TEXTES_SONDEURS).get_script_constant_map()
		_sondeurs_textes = cm.get("TEXTES", {})
	var mine: Dictionary = _sondeurs_textes.get(id, {})
	var v: Variant = mine.get(key, [])
	if v is Array:
		return v
	if v is String and str(v) != "":
		return [v]
	return []


# =================================================================== Ysmara

func _deep_water(_p: Vector3) -> bool:
	return false


func _player_riding() -> bool:
	var pl: Node = main.get("planete_v222")
	if pl != null and pl.has_method("en_rover") and bool(pl.en_rover()):
		return true
	return super._player_riding()


## Les cristaux et les yeux luisent selon la nuit (le corps n'a plus son propre _process).
func _lueur(force: bool = false) -> void:
	if npc == null:
		return
	var nuit: float = 0.0
	var pl: Node = main.get("planete_v222")
	if pl != null and pl.get("ciel") != null and pl.ciel != null:
		nuit = 1.0 - float(pl.ciel.get("jour"))
	var g: float = lerpf(0.35, 1.0, clampf(nuit, 0.0, 1.0))
	if not force and absf(g - float(npc.get("_eye_glow"))) < 0.02:
		return
	npc.set("_eye_glow", g)
	var em: Variant = npc.get("_eye_mat")
	if em is ShaderMaterial:
		(em as ShaderMaterial).set_shader_parameter("lueur", g)
	var cm: Variant = npc.get("_ec_mat")
	if cm is StandardMaterial3D:
		(cm as StandardMaterial3D).emission_energy_multiplier = 0.5 + g * 0.45


func _physics_process(delta: float) -> void:
	# hors d'Ysmara (le voyage, chez nous), le Sondeur attend à Vertige, invisible
	var pl: Node = main.get("planete_v222") if main != null else null
	if pl != null and str(pl.get("lieu")) != "ysmara":
		visible = false
		return
	visible = true
	super._physics_process(delta)
	if main == null or npc == null:
		return
	_lueur_t -= delta
	if _lueur_t <= 0.0:
		_lueur_t = 1.0
		_lueur()
	_fleches_tick(delta)
	_veille_t -= delta
	if _veille_t <= 0.0:
		_veille_t = 0.5
		_veille()


## Onyx dit qu'il a pris le coup pour toi ; Jais prévient quand quelque chose approche.
func _veille() -> void:
	if not main.game_started or state == "depart":
		return
	var hero: Node = main.get("hero_v28")
	if id == "onyx" and hero != null:
		var pv: int = int(hero.hp)
		if _pv_vu >= 0 and pv < _pv_vu and _in_fight and _rng.randf() < 0.5:
			say("garde")
		_pv_vu = pv
	if id == "jais" and target == null and not _in_fight:
		var ms: Node = main.get("monstres_v36")
		if ms == null:
			return
		var pp: Vector3 = _player_feet()
		for m in ms.monsters:
			if _valid_monster(m) and (m as Node3D).global_position.distance_to(pp) < 24.0:
				say("repere")
				return


# =================================================================== l'arc de Jais

func _fight(delta: float, pp: Vector3) -> void:
	if id != "jais":
		super._fight(delta, pp)
		return
	_calm_t = 0.0
	if not _in_fight:
		_start_fight(target)
		say("combat")
	var tp: Vector3 = target.global_position
	var to_t: Vector3 = tp - global_position
	to_t.y = 0.0
	var d: float = to_t.length()
	if _atk_cd <= 0.0 and d < 16.0:
		_tirer(target)
		return
	var want: float = 7.0
	if d < want - 2.0:
		_walk_dir(-to_t, RUN, delta)
	elif d > want + 6.0:
		_walk_dir(to_t, RUN, delta)
	else:
		_face(to_t, delta, 8.0)
		_play("v28/idle", 0.3)
		_snap_ground()


func _tirer(m: Node3D) -> void:
	_atk_cd = 2.0
	_face(m.global_position - global_position, 1.0, 60.0)
	_play("v28/idle", 0.1)
	var depart: Vector3 = global_position + Vector3.UP * 1.45 + global_basis.z * 0.4
	var fl := Node3D.new()
	main.add_child(fl)
	fl.global_position = depart
	var tige := MeshInstance3D.new()
	tige.mesh = _cylm(0.008, 0.008, 0.7, 4)
	tige.material_override = _m(Color(0.12, 0.1, 0.1), 0.6)
	tige.rotation = Vector3(PI * 0.5, 0, 0)
	fl.add_child(tige)
	var pointe := MeshInstance3D.new()
	pointe.mesh = npc.cristal_maille() if npc.has_method("cristal_maille") else _sph(0.03)
	pointe.material_override = npc.call("_mat_cristal") if npc.has_method("_mat_cristal") else _m(Color(0.4, 1.0, 0.6), 0.2)
	pointe.scale = Vector3(0.02, 0.06, 0.02)
	pointe.position = Vector3(0, 0, -0.36)
	pointe.rotation = Vector3(-PI * 0.5, 0, 0)
	fl.add_child(pointe)
	_fleches.append({"n": fl, "cible": m, "t": 0.0, "de": depart})
	_sfx("fendre_air", depart)
	_spend()
	if _rng.randf() < 0.3:
		say("tir")


func _fleches_tick(delta: float) -> void:
	for f in _fleches.duplicate():
		var n: Node3D = f["n"]
		var m: Variant = f["cible"]
		f["t"] = float(f["t"]) + delta
		var fin: Vector3 = (m as Node3D).global_position + Vector3.UP * 0.6 if _valid_monster(m) else (f["de"] as Vector3) + global_basis.z * 8.0
		var k: float = clampf(float(f["t"]) / 0.3, 0.0, 1.0)
		var p: Vector3 = (f["de"] as Vector3).lerp(fin, k) + Vector3.UP * sin(k * PI) * 0.4
		if is_instance_valid(n):
			if p.distance_to(n.global_position) > 0.001:
				n.look_at_from_position(n.global_position, p, Vector3.UP)
			n.global_position = p
		if k >= 1.0:
			if _valid_monster(m):
				(m as Node3D).take_hit(int(_melee_stats()[1]), global_position)
				_sfx("touche_chair", (m as Node3D).global_position + Vector3.UP * 0.8)
			if is_instance_valid(n):
				n.queue_free()
			_fleches.erase(f)


func _exit_tree() -> void:
	for f in _fleches:
		if is_instance_valid(f["n"]):
			(f["n"] as Node3D).queue_free()
	_fleches.clear()
