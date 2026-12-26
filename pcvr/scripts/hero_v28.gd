extends Node
## V28 : le héros PC bouge vraiment.
## - Animations : les clips du modèle (course, marche, combo de coups, chute) et des poses
##   construites ici, os par os (repos, saut, chute, réception, escalade, se hisser,
##   pousser une porte, coups d'épée, parade, roulade, ramasser, manger, être touché).
## - Mouvements : courir (Maj), sauter (Espace), s'accrocher à un mur et grimper,
##   se hisser sur un rebord, roulade (Ctrl), frapper (clic gauche), parer (F maintenu).
## - Vie (cœurs) et endurance (escalade, sprint, roulade), dégâts de chute.
## La VR garde son déplacement au joystick ; elle réutilise seulement la recherche de rebord.

signal health_changed(hp: int, hp_max: int)
signal fainted

const JUMP_SPEED: float = 6.6          # ~1,2 m de haut avec la gravité du jeu (18)
const RUN_SPEED: float = 5.0
const WALK_SPEED: float = 3.1
const CLIMB_SPEED: float = 1.25
const ROLL_SPEED: float = 6.2
const ROLL_TIME: float = 0.62
const COYOTE: float = 0.14
const JUMP_BUFFER: float = 0.16
var STAMINA_MAX: float = 16.0          # V56 : + endurance gagnée en aidant les gens ; V123 : + le niveau
var HP_MAX: int = 10                    # 5 cœurs, par demi-cœurs (V56 : + cœurs gagnés)
var HEARTS: int = 5
var bonus_force: int = 0                # V56 : + force (quêtes de Port-Azur)
# V66 : un verre (objets_v66.gd) : +1 de force un moment ; un verre de trop fait tanguer
var temp_force: int = 0
var tipsy: float = 0.0                  # 0 sobre … 1 bien pompette (PC seulement)
var _tipsy_t: float = 0.0
var _drink_att: Node3D
# V63 : la progression (progression_v63.gd) : talents, agilité, forge
var talents: Dictionary = {}
var agilite: int = 0
var forge_bonus: int = 0                # lame affûtée, trempée, runique
var armor_chance: float = 0.0           # armure : chance d'amortir un demi-cœur
var block_t: float = 0.0                # depuis quand la garde est levée (parade parfaite)
var _double_used: bool = false
var _lmb_down: bool = false
var _hold_t: float = 0.0
var _charge_t: float = 0.0
var _charge_fx: Node3D
var _heavy: String = ""                 # "" / "charge" / "tourne" : le coup en cours
var _spin_t: float = -1.0
var _counter_t: float = 0.0             # riposte après une parade parfaite
var plongees: int = 0                   # V141 (tests) : coups plongeants
var _souffle_cd: float = 0.0
var _vr_charge_cd: float = 0.0
var sol_mult: float = 1.0               # V63 : sables mouvants, mains d'ombre (ralentissent)
var jump_mult: float = 1.0              # V75 : le Bolet-Ressort (on saute trois fois plus haut)
var speed_mult: float = 1.0             # V75 : l'Arc-en-ciel (on court plus vite)
var fall_bonus: float = 0.0             # V75 : avec le Bolet-Ressort, on retombe sans se faire mal
var sink: float = 0.0                   # V63 : le héros s'enfonce dans le sable (m)
const LEDGE_MIN: float = 0.45           # en dessous, la marche automatique suffit
const LEDGE_MAX: float = 2.15           # rebord le plus haut qu'on attrape depuis le sol
const SAFE_FALL: float = 5.0            # chute sans dégâts (m)

const BONES := ["Hips", "LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "RightUpLeg", "RightLeg",
	"RightFoot", "RightToeBase", "Spine02", "Spine01", "Spine", "LeftShoulder", "LeftArm", "LeftForeArm",
	"LeftHand", "RightShoulder", "RightArm", "RightForeArm", "RightHand", "neck", "Head"]

## Combo de poings : [début, fin, instants des coups] dans le clip Punch_Combo_5.
const PUNCH_SEGMENTS := [[0.30, 1.12, [0.92]], [1.12, 1.58, [1.40]], [1.58, 1.93, [1.80]], [1.93, 3.05, [2.06, 2.60]]]
const PUNCH_SPEED: float = 1.35
const SLASHES := ["v28/slash1", "v28/slash2", "v28/slash3"]
const SLASH_HIT: float = 0.22           # instant du coup dans une animation d'épée (s)

var main: Node                          # main.gd (pour _move_player, la caméra, les entrées)
var body: CharacterBody3D
var root: Node3D
var hero: Node3D
var camera: Camera3D
var anim: AnimationPlayer
var skel: Skeleton3D
var sword_holder: Node3D                # épée visible dans la main droite
var weapon: String = ""                 # identifiant de l'arme équipée ("" = mains nues)
var weapon_damage: int = 1

var state: String = "sol"               # sol, air, escalade, hisser, roulade, attaque, action, ko
var hp: int = HP_MAX
var stamina: float = STAMINA_MAX
var stamina_lock: bool = false          # endurance vidée : il faut attendre qu'elle remonte
var facing: Vector3 = Vector3.FORWARD
var coyote: float = 0.0
var jump_buffer: float = 0.0
var fall_top: float = 0.0
var action_time: float = 0.0
var action_length: float = 0.0
var roll_dir: Vector3 = Vector3.ZERO
var blocking: bool = false
var wall_normal: Vector3 = Vector3.BACK
var mantle_from: Vector3
var mantle_mid: Vector3
var mantle_to: Vector3
var combo_index: int = 0
var combo_queued: bool = false
var hits_pending: Array = []            # instants (dans l'animation en cours) des coups à porter
var attack_clock: float = 0.0
var cam_distance: float = 1.0
var _dlg_npc_v126: Node3D = null         # V126 : la caméra de dialogue garde son côté
var _dlg_alt_v126: bool = false
var cam_pitch: float = 0.0              # V123 : -1 = regard levé vers le ciel, +1 = vue plongeante


## V123 : pas de réglage de la hauteur du regard pendant un dialogue (plan fixe de côté).
func talking_free() -> bool:
	return main == null or main.get("talking_npc_v31") == null
var _indoor_k: float = 0.0                # V77 : 0 dehors, 1 sous un plafond (caméra rapprochée)
var current_anim: String = ""
var ko_time: float = 0.0
var hurt_cooldown: float = 0.0
var air_time: float = 0.0
var climb_time: float = 0.0

## Fonction appelée pour frapper : (origine, direction, portée, dégâts) -> nombre de cibles touchées.
var strike: Callable


func setup(main_node: Node, player_body: CharacterBody3D, player_root: Node3D, hero_model: Node3D, cam: Camera3D) -> void:
	main = main_node
	body = player_body
	root = player_root
	hero = hero_model
	camera = cam
	if hero != null:
		anim = hero.find_child("AnimationPlayer", true, false) as AnimationPlayer
		var found := hero.find_children("*", "Skeleton3D", true, false)
		skel = found[0] if found.size() > 0 else null
	if anim != null and skel != null:
		_build_animations()
		_play("v28/idle", 0.0)
	print("ILE_MANGA_V28: héros animé = ", anim != null and skel != null)


# =================================================================== animations

func _build_animations() -> void:
	var lib: AnimationLibrary = anim.get_animation_library("")
	for clip in ["Walking", "Running"]:
		if lib.has_animation(clip):
			lib.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	if lib.has_animation("Knock_Down"):
		_pin_root(lib.get_animation("Knock_Down"))
	_bassin_v182(lib)
	var poses := AnimationLibrary.new()
	var arms_in := {"LeftArm": Vector3(0, 0, -13), "RightArm": Vector3(0, 0, 13), "LeftForeArm": Vector3(-14, 0, 0), "RightForeArm": Vector3(-14, 0, 0)}
	var idle_b := arms_in.duplicate()
	idle_b["Spine"] = Vector3(-2.5, 0, 0)
	idle_b["Head"] = Vector3(2, 3, 0)
	idle_b["LeftArm"] = Vector3(-2, 0, -11)
	idle_b["RightArm"] = Vector3(-2, 0, 11)
	poses.add_animation("idle", _clip(3.2, true, [[0.0, arms_in, Vector3.ZERO], [1.6, idle_b, Vector3(0, -0.6, 0)], [3.2, arms_in, Vector3.ZERO]]))
	# V180 : les bras des poses du héros (et des habitants, des compagnons, des monstres qui jouent ces
	# clips) posés par directions (_bras, _bras2) ; l'arme tenue en main pointe là où il faut (_lame).
	# Avant, des angles autour de X, Y, Z qui, sur ce squelette (au repos les bras en A), écartaient les
	# bras en croix (touché, saut, chute) ou les levaient au ciel (parade, escalade, coups d'épée).
	# Saut : impulsion bras lancés devant, vers le haut, puis jambes repliées, les mains devant soi.
	var push := _bras2({"Spine02": Vector3(-6, 0, 0), "LeftUpLeg": Vector3(-10, 0, 0), "RightUpLeg": Vector3(8, 0, 0), "RightLeg": Vector3(25, 0, 0), "Head": Vector3(-8, 0, 0)},
		Vector3(0.25, 0.25, 0.93), Vector3(0.12, 0.6, 0.79))
	var tuck := _bras2({"LeftUpLeg": Vector3(-60, 0, 0), "LeftLeg": Vector3(85, 0, 0), "RightUpLeg": Vector3(-25, 0, 0), "RightLeg": Vector3(70, 0, 0), "Spine02": Vector3(8, 0, 0)},
		Vector3(0.4, -0.3, 0.87), Vector3(-0.05, 0.25, 0.97))
	poses.add_animation("jump", _clip(0.4, false, [[0.0, push, Vector3(0, 2, 0)], [0.4, tuck, Vector3(0, 4, 0)]]))
	# Chute : les bras écartés devant soi, à hauteur d'épaules, les coudes pliés (on cherche l'équilibre).
	var fall_a := _bras2({"LeftUpLeg": Vector3(-30, 0, 0), "LeftLeg": Vector3(45, 0, 0), "RightUpLeg": Vector3(-8, 0, 0), "RightLeg": Vector3(25, 0, 0), "Spine02": Vector3(-4, 0, 0), "Head": Vector3(10, 0, 0)},
		Vector3(0.85, 0.1, 0.5), Vector3(0.6, 0.35, 0.72))
	var fall_b := _merge(_merge(fall_a, _bras("Left", Vector3(0.9, 0.2, 0.4), Vector3(0.65, 0.5, 0.57))), _bras("Right", Vector3(-0.8, 0.0, 0.6), Vector3(-0.55, 0.25, 0.8)))
	fall_b["LeftUpLeg"] = Vector3(-14, 0, 0)
	fall_b["RightUpLeg"] = Vector3(-26, 0, 0)
	poses.add_animation("fall", _clip(0.9, true, [[0.0, fall_a, Vector3.ZERO], [0.45, fall_b, Vector3.ZERO], [0.9, fall_a, Vector3.ZERO]]))
	# Réception : accroupi, les mains devant les genoux.
	var crouch := _bras2({"LeftUpLeg": Vector3(-52, 0, 0), "RightUpLeg": Vector3(-52, 0, 0), "LeftLeg": Vector3(88, 0, 0), "RightLeg": Vector3(88, 0, 0),
		"LeftFoot": Vector3(-34, 0, 0), "RightFoot": Vector3(-34, 0, 0), "Spine02": Vector3(28, 0, 0), "Head": Vector3(-18, 0, 0)},
		Vector3(0.3, -0.55, 0.78), Vector3(0.1, -0.35, 0.93))
	poses.add_animation("land", _clip(0.36, false, [[0.0, crouch, Vector3.ZERO, "pieds"], [0.36, arms_in, Vector3.ZERO]]))
	# Escalade : main gauche haute / main droite haute, en alternance, les mains sur la paroi devant
	# soi ; genoux qui montent.
	var climb_a := _merge(_merge({"LeftUpLeg": Vector3(-18, 0, 0), "LeftLeg": Vector3(30, 0, 0), "RightUpLeg": Vector3(-62, 0, 0), "RightLeg": Vector3(85, 0, 0),
		"Spine02": Vector3(6, 0, 0), "Head": Vector3(-22, 0, 0)}, _bras("Left", Vector3(0.3, 0.85, 0.43), Vector3(0.05, 0.92, 0.39))),
		_bras("Right", Vector3(-0.4, -0.35, 0.85), Vector3(-0.1, 0.8, 0.6)))
	var climb_b := _merge(_merge({"RightUpLeg": Vector3(-18, 0, 0), "RightLeg": Vector3(30, 0, 0), "LeftUpLeg": Vector3(-62, 0, 0), "LeftLeg": Vector3(85, 0, 0),
		"Spine02": Vector3(6, 0, 0), "Head": Vector3(-22, 0, 0)}, _bras("Right", Vector3(-0.3, 0.85, 0.43), Vector3(-0.05, 0.92, 0.39))),
		_bras("Left", Vector3(0.4, -0.35, 0.85), Vector3(0.1, 0.8, 0.6)))
	poses.add_animation("climb", _clip(1.1, true, [[0.0, climb_a, Vector3(0, 0, -4)], [0.55, climb_b, Vector3(0, 0, -4)], [1.1, climb_a, Vector3(0, 0, -4)]]))
	# Se hisser : suspendu (les bras tendus vers le rebord), traction (les coudes qui descendent, les mains
	# au rebord), appui sur les mains, debout.
	var hang := _bras2({"LeftUpLeg": Vector3(-12, 0, 0), "RightUpLeg": Vector3(-4, 0, 0), "LeftLeg": Vector3(20, 0, 0), "RightLeg": Vector3(14, 0, 0), "Head": Vector3(-20, 0, 0)},
		Vector3(0.18, 0.95, 0.25), Vector3(0.12, 0.96, 0.25))
	var pull := _bras2({"LeftUpLeg": Vector3(-75, 0, 0), "LeftLeg": Vector3(95, 0, 0), "RightUpLeg": Vector3(-30, 0, 0), "RightLeg": Vector3(50, 0, 0), "Spine02": Vector3(25, 0, 0)},
		Vector3(0.65, -0.35, 0.67), Vector3(-0.05, 0.9, 0.43))
	var press := _bras2({"LeftUpLeg": Vector3(-80, 0, 0), "LeftLeg": Vector3(110, 0, 0), "RightUpLeg": Vector3(-10, 0, 0), "RightLeg": Vector3(30, 0, 0), "Spine02": Vector3(35, 0, 0)},
		Vector3(0.3, -0.75, 0.6), Vector3(0.15, -0.8, 0.58))
	poses.add_animation("mantle", _clip(0.85, false, [[0.0, hang, Vector3(0, -6, -6)], [0.35, pull, Vector3(0, -4, 0)], [0.62, press, Vector3(0, -14, 6)], [0.85, arms_in, Vector3.ZERO]]))
	# Pousser une porte : bras droit tendu devant soi, petit pas en avant.
	var shove := _merge(_merge({"Spine02": Vector3(10, 12, 0), "LeftUpLeg": Vector3(-22, 0, 0), "LeftLeg": Vector3(20, 0, 0), "RightUpLeg": Vector3(10, 0, 0)},
		_bras("Right", Vector3(-0.2, 0.15, 0.97), Vector3(-0.08, 0.2, 0.98))), _bras("Left", Vector3(0.22, -0.95, 0.2), Vector3(0.12, -0.85, 0.5)))
	poses.add_animation("push", _clip(0.7, false, [[0.0, arms_in, Vector3.ZERO], [0.25, shove, Vector3(0, 0, 3), "pieds"], [0.45, shove, Vector3(0, 0, 4), "pieds"], [0.7, arms_in, Vector3.ZERO]]))
	# Ramasser : on s'accroupit, main droite au sol.
	var reach := crouch.duplicate()
	reach["Spine02"] = Vector3(45, 0, 0)
	# V179 : la main droite vers le sol devant soi, la gauche qui pend (avant : les deux bras écartés)
	reach = _merge(_merge(reach, _bras("Right", Vector3(-0.1, -0.65, 0.75), Vector3(-0.05, -0.6, 0.8))), _bras("Left", Vector3(0.15, -0.75, 0.64), Vector3(0.1, -0.6, 0.8)))
	poses.add_animation("pickup", _clip(0.75, false, [[0.0, arms_in, Vector3.ZERO], [0.32, reach, Vector3.ZERO, "pieds"], [0.45, reach, Vector3.ZERO, "pieds"], [0.75, arms_in, Vector3.ZERO]]))
	# Manger : main droite à la bouche (V180 : le bras de la gorgée de « boire », la tête droite ; avant,
	# la main partait à côté de la tête).
	var bite := arms_in.duplicate()
	bite["RightArm"] = Vector3(-87.5, 60.6, -20)
	bite["RightForeArm"] = Vector3(-34.4, 36.9, -5)
	bite["Head"] = Vector3(-6, 0, 0)
	poses.add_animation("eat", _clip(1.1, false, [[0.0, arms_in, Vector3.ZERO], [0.3, bite, Vector3.ZERO], [0.8, bite, Vector3.ZERO], [1.1, arms_in, Vector3.ZERO]]))
	# V66 : boire : le coude se lève devant, la chope monte à la bouche, la tête bascule en
	# arrière (angles cherchés pour que la main arrive devant la bouche du héros)
	var lift := arms_in.duplicate()
	lift["RightArm"] = Vector3(-50, 32, -6)
	lift["RightForeArm"] = Vector3(-60, 22, -3)
	var gulp := arms_in.duplicate()
	gulp["RightArm"] = Vector3(-87.5, 60.6, -20)
	gulp["RightForeArm"] = Vector3(-34.4, 36.9, -5)
	gulp["Head"] = Vector3(-18, 0, 0)
	gulp["neck"] = Vector3(-8, 0, 0)
	gulp["Spine02"] = Vector3(-4, 0, 0)
	var gulp_b := gulp.duplicate()
	gulp_b["Head"] = Vector3(-24, 0, 0)
	gulp_b["RightArm"] = Vector3(-92, 60.6, -20)
	poses.add_animation("boire", _clip(2.0, false, [[0.0, arms_in, Vector3.ZERO], [0.38, lift, Vector3.ZERO], [0.62, gulp, Vector3.ZERO], [1.0, gulp_b, Vector3(0, 0.5, 0)],
		[1.4, gulp, Vector3.ZERO], [2.0, arms_in, Vector3.ZERO]]))
	# V66 : le hoquet : un petit sursaut des épaules
	var hic := arms_in.duplicate()
	hic["Spine02"] = Vector3(-6, 0, 0)
	hic["LeftShoulder"] = Vector3(0, 0, -8)
	hic["RightShoulder"] = Vector3(0, 0, 8)
	hic["Head"] = Vector3(-8, 0, 0)
	poses.add_animation("hoquet", _clip(0.35, false, [[0.0, arms_in, Vector3.ZERO], [0.08, hic, Vector3(0, 2.5, 0)], [0.35, arms_in, Vector3.ZERO]]))
	# Touché : recul du buste, les mains qui remontent devant la poitrine (V180 ; avant : les bras en croix).
	var flinch := _bras2({"Spine02": Vector3(-18, 0, 0), "Head": Vector3(-20, 0, 0)}, Vector3(0.35, -0.65, 0.68), Vector3(-0.2, 0.35, 0.92))
	poses.add_animation("hurt", _clip(0.4, false, [[0.0, arms_in, Vector3.ZERO], [0.12, flinch, Vector3(0, 0, -6), "pieds"], [0.4, arms_in, Vector3.ZERO]]))
	# Parade : avant-bras levés devant le visage, l'arme en travers, la pointe en haut à gauche ; genoux
	# fléchis (V180 ; avant : les bras levés au ciel, écartés).
	var guard := _lame(_bras2({"Spine02": Vector3(10, 0, 0), "LeftUpLeg": Vector3(-20, 0, 0), "RightUpLeg": Vector3(-12, 0, 0), "LeftLeg": Vector3(28, 0, 0), "RightLeg": Vector3(22, 0, 0), "Head": Vector3(-6, 0, 0)},
		Vector3(0.35, -0.35, 0.87), Vector3(-0.35, 0.8, 0.48)), "Right", Vector3(0.8, 0.55, 0.2))
	poses.add_animation("block", _clip(0.2, true, [[0.0, guard, Vector3.ZERO, "pieds"], [0.2, guard, Vector3.ZERO, "pieds"]]))
	# Roulade avant : le bassin fait un tour complet, corps groupé (les mains devant la poitrine).
	var keys := []
	var curled := _bras2({"LeftUpLeg": Vector3(-115, 0, 0), "RightUpLeg": Vector3(-115, 0, 0), "LeftLeg": Vector3(130, 0, 0), "RightLeg": Vector3(130, 0, 0),
		"Spine02": Vector3(30, 0, 0), "Spine01": Vector3(10, 0, 0), "Head": Vector3(30, 0, 0)}, Vector3(0.3, -0.35, 0.89), Vector3(-0.25, 0.25, 0.93))
	for k in range(9):
		var u: float = float(k) / 8.0
		var pose := curled.duplicate()
		pose["Hips"] = Vector3(u * 360.0 if k < 8 else 0.0, 0, 0)
		var low: float = sin(u * PI)
		keys.append([u * ROLL_TIME, pose if k > 0 and k < 8 else crouch, Vector3(0, -48.0 * low - (17.0 if k == 0 or k == 8 else 0.0), 0)])
	poses.add_animation("roll", _clip(ROLL_TIME, false, keys))
	# Épée : coup droit (de droite à gauche), revers (de gauche à droite), coup de haut en bas. V180 : le
	# bras armé posé par directions, la lame qui pointe où va le coup (armée derrière l'épaule, puis
	# balayée devant soi) ; l'autre bras équilibre (avant : les bras en croix, la lame vers le sol).
	# V181 : une pose au milieu de chaque coup (la lame devant soi, à plat, à hauteur de poitrine : le
	# balayage reste à l'horizontale, au lieu de passer par la lame dressée au ciel) ; le coup de haut en
	# bas finit à hauteur de l'adversaire, la lame devant soi (avant : plantée vers le sol).
	var stance := {"LeftUpLeg": Vector3(-28, 0, 0), "LeftLeg": Vector3(26, 0, 0), "RightUpLeg": Vector3(14, 0, 0), "RightLeg": Vector3(12, 0, 0)}
	# V182 : le coup final en fente (la jambe avant pliée, l'arrière allongée derrière) ; la hauteur du bassin
	# de chaque coup est calculée pour que les pieds restent au sol (_au_sol : avant, ils s'y enfonçaient de 6 à 14 cm)
	var fente := {"LeftUpLeg": Vector3(-44, 0, 0), "LeftLeg": Vector3(56, 0, 0), "RightUpLeg": Vector3(22, 0, 0), "RightLeg": Vector3(26, 0, 0)}
	var w1 := _lame(_merge(_merge(_merge(stance, {"Spine02": Vector3(0, -38, 0)}), _bras("Right", Vector3(-0.85, 0.25, 0.0), Vector3(0.1, 0.8, -0.15))),
		_bras("Left", Vector3(0.35, -0.8, 0.48), Vector3(0.15, -0.3, 0.94))), "Right", Vector3(0.3, 0.35, -0.89))
	var m1 := _lame(_merge(_merge(_merge(stance, {"Spine02": Vector3(3, 0, 0)}), _bras("Right", Vector3(-0.45, 0.05, 0.89), Vector3(-0.2, 0.1, 0.97))),
		_bras("Left", Vector3(0.35, -0.85, 0.4), Vector3(0.2, -0.6, 0.77))), "Right", Vector3(0.0, 0.05, 1.0))
	var s1 := _lame(_merge(_merge(_merge(stance, {"Spine02": Vector3(6, 42, 0)}), _bras("Right", Vector3(0.05, -0.12, 0.99), Vector3(0.3, -0.12, 0.95))),
		_bras("Left", Vector3(0.35, -0.88, -0.3), Vector3(0.25, -0.9, 0.35))), "Right", Vector3(0.7, -0.15, 0.7))
	poses.add_animation("slash1", _clip(0.5, false, [[0.0, arms_in, Vector3.ZERO], [0.12, w1, Vector3.ZERO, "pieds"], [0.17, m1, Vector3(0, 0, 3), "pieds"],
		[SLASH_HIT, s1, Vector3(0, 0, 6), "pieds"], [0.5, arms_in, Vector3.ZERO]]))
	var w2 := _lame(_merge(_merge(_merge(stance, {"Spine02": Vector3(0, 40, 0)}), _bras("Right", Vector3(0.3, -0.4, 0.87), Vector3(0.7, 0.55, 0.1))),
		_bras("Left", Vector3(0.25, -0.9, 0.35), Vector3(0.05, -0.35, 0.94))), "Right", Vector3(0.45, 0.45, -0.77))
	var m2 := _lame(_merge(_merge(_merge(stance, {"Spine02": Vector3(3, 0, 0)}), _bras("Right", Vector3(0.1, -0.05, 0.99), Vector3(-0.1, 0.05, 0.99))),
		_bras("Left", Vector3(0.35, -0.85, 0.4), Vector3(0.2, -0.6, 0.77))), "Right", Vector3(0.0, 0.05, 1.0))
	var s2 := _lame(_merge(_merge(_merge(stance, {"Spine02": Vector3(6, -40, 0)}), _bras("Right", Vector3(-0.65, -0.1, 0.75), Vector3(-0.75, -0.05, 0.66))),
		_bras("Left", Vector3(0.45, -0.85, 0.25), Vector3(0.3, -0.6, 0.74))), "Right", Vector3(-0.85, 0.0, 0.53))
	poses.add_animation("slash2", _clip(0.5, false, [[0.0, s1, Vector3(0, 0, 6), "pieds"], [0.12, w2, Vector3.ZERO, "pieds"], [0.17, m2, Vector3(0, 0, 3), "pieds"],
		[SLASH_HIT, s2, Vector3(0, 0, 6), "pieds"], [0.5, arms_in, Vector3.ZERO]]))
	var w3 := _lame(_merge(_merge(_merge(stance, {"Spine02": Vector3(-12, 0, 0)}), _bras("Right", Vector3(-0.5, 0.82, 0.28), Vector3(-0.15, 0.95, -0.25))),
		_bras("Left", Vector3(0.3, -0.25, 0.92), Vector3(0.15, 0.1, 0.98))), "Right", Vector3(-0.1, 0.2, -0.97))
	var m3 := _lame(_merge(_merge(_merge(stance, {"Spine02": Vector3(8, 0, 0)}), _bras("Right", Vector3(-0.3, 0.75, 0.6), Vector3(-0.1, 0.9, 0.42))),
		_bras("Left", Vector3(0.3, -0.5, 0.81), Vector3(0.15, -0.2, 0.97))), "Right", Vector3(0.0, 0.9, 0.43))
	var s3 := _lame(_merge(_merge(_merge(_merge(stance, fente), {"Spine02": Vector3(30, 0, 0)}), _bras("Right", Vector3(-0.12, 0.1, 0.99), Vector3(-0.05, 0.2, 0.98))),
		_bras("Left", Vector3(0.3, -0.85, 0.43), Vector3(0.15, -0.55, 0.82))), "Right", Vector3(0.0, 0.35, 0.94))
	poses.add_animation("slash3", _clip(0.62, false, [[0.0, arms_in, Vector3.ZERO], [0.16, w3, Vector3(0, 0, -4), "pieds"], [0.22, m3, Vector3(0, 0, 4), "pieds"],
		[SLASH_HIT + 0.05, s3, Vector3(0, 0, 10), "pieds"], [0.62, arms_in, Vector3.ZERO]]))
	# V141 : le coup plongeant : l'arme levée, les jambes repliées, puis le sol frappé, accroupi (V180 :
	# la lame plantée devant soi).
	var plie := {"LeftUpLeg": Vector3(-62, 0, 0), "LeftLeg": Vector3(72, 0, 0), "RightUpLeg": Vector3(-38, 0, 0), "RightLeg": Vector3(64, 0, 0)}
	poses.add_animation("plonge", _clip(0.22, false, [[0.0, w3, Vector3(0, 2, 0)], [0.22, _merge(w3, plie), Vector3(0, 6, 0)]]))
	var accroupi := _lame(_merge(_merge(_merge(s3, {"LeftUpLeg": Vector3(-74, 0, 0), "LeftLeg": Vector3(86, 0, 0), "RightUpLeg": Vector3(-18, 0, 0), "RightLeg": Vector3(64, 0, 0),
		"Spine02": Vector3(40, 0, 0)}), _bras("Right", Vector3(-0.15, -0.6, 0.78), Vector3(-0.05, -0.75, 0.66))),
		_bras("Left", Vector3(0.3, -0.75, 0.6), Vector3(0.15, -0.7, 0.7))), "Right", Vector3(0.0, -0.85, 0.52))
	poses.add_animation("plonge_frappe", _clip(0.45, false, [[0.0, accroupi, Vector3(0, 0, 8), "pieds"], [0.22, accroupi, Vector3(0, 0, 8), "pieds"], [0.45, arms_in, Vector3.ZERO]]))
	# V29 : assis (sur le banc de la barque, sur une chaise) ; V179 : les mains posées sur les cuisses
	# (avant : les bras écartés, les mains en l'air devant soi)
	var seated := _mains({"LeftUpLeg": Vector3(-88, 0, 6), "RightUpLeg": Vector3(-88, 0, -6), "LeftLeg": Vector3(85, 0, 0), "RightLeg": Vector3(85, 0, 0),
		"LeftFoot": Vector3(-5, 0, 0), "RightFoot": Vector3(-5, 0, 0), "Spine02": Vector3(4, 0, 0)}, "LeftUpLeg", Vector3(2, 9, 24), Vector3(1, -0.5, -0.5))
	var seated_b := seated.duplicate()
	seated_b["Head"] = Vector3(-4, 8, 0)
	seated_b["Spine02"] = Vector3(6, 3, 0)
	# V32 : pêche — canne tenue devant soi à deux mains (elle monte devant, ~30°), lancer par-dessus
	# l'épaule, moulinet (V180 : les bras par directions, la canne pointée par _lame).
	var hold := _lame(_merge(_merge({"Spine02": Vector3(-3, 0, 0), "LeftUpLeg": Vector3(-10, 0, 0), "RightUpLeg": Vector3(6, 0, 0)},
		_bras("Right", Vector3(-0.2, -0.8, 0.56), Vector3(0.45, 0.15, 0.88))), _bras("Left", Vector3(0.12, -0.85, 0.5), Vector3(-0.75, 0.1, 0.65))),
		"Right", Vector3(0.1, 0.5, 0.86))
	var hold_b := hold.duplicate()
	hold_b["Head"] = Vector3(3, 4, 0)
	hold_b["Spine02"] = Vector3(-2, 2, 0)
	poses.add_animation("peche_tenir", _clip(3.0, true, [[0.0, hold, Vector3.ZERO], [1.5, hold_b, Vector3(0, -0.5, 0)], [3.0, hold, Vector3.ZERO]]))
	var libre := _bras("Left", Vector3(0.25, -0.8, 0.55), Vector3(0.1, -0.2, 0.97))
	var back := _lame(_merge(_merge(_merge(hold, {"Spine02": Vector3(-12, -18, 0), "LeftUpLeg": Vector3(-22, 0, 0), "LeftLeg": Vector3(18, 0, 0)}),
		_bras("Right", Vector3(-0.35, 0.55, 0.76), Vector3(-0.1, 0.95, -0.3))), libre), "Right", Vector3(0.0, 0.4, -0.92))   # canne par-dessus l'épaule, vers l'arrière
	var throw := _lame(_merge(_merge(_merge(hold, {"Spine02": Vector3(14, 8, 0), "LeftUpLeg": Vector3(-26, 0, 0), "LeftLeg": Vector3(22, 0, 0), "RightUpLeg": Vector3(12, 0, 0)}),
		_bras("Right", Vector3(-0.15, 0.15, 0.98), Vector3(-0.05, 0.25, 0.97))), libre), "Right", Vector3(0.0, 0.3, 0.95))
	poses.add_animation("peche_armer", _clip(0.35, false, [[0.0, hold, Vector3.ZERO, "pieds"], [0.35, back, Vector3(0, 0, -3), "pieds"]]))
	poses.add_animation("peche_lancer", _clip(0.55, false, [[0.0, back, Vector3(0, 0, -3), "pieds"], [0.16, throw, Vector3(0, 0, 6), "pieds"], [0.55, hold, Vector3.ZERO, "pieds"]]))
	var reel_a := _lame(_merge(_merge(_merge(hold, {"Spine02": Vector3(-10, 0, 0), "LeftUpLeg": Vector3(-24, 0, 0), "LeftLeg": Vector3(26, 0, 0), "RightUpLeg": Vector3(14, 0, 0)}),
		_bras("Right", Vector3(-0.2, -0.8, 0.56), Vector3(0.45, 0.15, 0.88))), _bras("Left", Vector3(0.1, -0.75, 0.65), Vector3(-0.7, 0.25, 0.67))),
		"Right", Vector3(0.1, 0.55, 0.83))
	var reel_b := _merge(reel_a, _bras("Left", Vector3(0.1, -0.75, 0.65), Vector3(-0.6, -0.1, 0.79)))
	reel_b["Spine02"] = Vector3(-14, 4, 0)
	poses.add_animation("peche_mouliner", _clip(0.5, true, [[0.0, reel_a, Vector3(0, 0, -2), "pieds"], [0.25, reel_b, Vector3(0, 0, -3), "pieds"], [0.5, reel_a, Vector3(0, 0, -2), "pieds"]]))
	# V33 : creuser à la pelle — on enfonce le fer, on fait levier, on rejette la terre (V180 : les deux
	# mains devant soi sur le manche, la pelle pointée vers le sol, puis devant).
	var dig_up := _lame(_merge(_merge(_merge(stance, {"Spine02": Vector3(8, 0, 0)}), _bras("Right", Vector3(-0.25, -0.55, 0.8), Vector3(0.05, 0.55, 0.83))),
		_bras("Left", Vector3(0.1, -0.8, 0.6), Vector3(-0.55, 0.0, 0.84))), "Right", Vector3(0.05, -0.9, 0.42))
	var dig_in := _lame(_merge(_merge(_merge(stance, {"Spine02": Vector3(34, 0, 0), "Head": Vector3(-10, 0, 0), "LeftUpLeg": Vector3(-40, 0, 0), "LeftLeg": Vector3(45, 0, 0)}),
		_bras("Right", Vector3(-0.2, -0.8, 0.56), Vector3(0.05, -0.3, 0.95))), _bras("Left", Vector3(0.1, -0.85, 0.5), Vector3(-0.5, -0.4, 0.77))),
		"Right", Vector3(0.0, -0.85, 0.53))
	var dig_lift := _lame(_merge(_merge(_merge(stance, {"Spine02": Vector3(-6, 22, 0)}), _bras("Right", Vector3(-0.3, -0.45, 0.84), Vector3(0.15, 0.3, 0.94))),
		_bras("Left", Vector3(0.15, -0.7, 0.7), Vector3(-0.45, 0.1, 0.89))), "Right", Vector3(0.2, -0.1, 0.97))
	poses.add_animation("creuser", _clip(1.25, false, [[0.0, arms_in, Vector3.ZERO], [0.25, dig_up, Vector3.ZERO, "pieds"], [0.55, dig_in, Vector3(0, 0, 4), "pieds"],
		[0.85, dig_lift, Vector3.ZERO, "pieds"], [1.25, arms_in, Vector3.ZERO]]))
	poses.add_animation("sit", _clip(4.0, true, [[0.0, seated, Vector3(0, -38, 0)], [2.0, seated_b, Vector3(0, -38, 0)], [4.0, seated, Vector3(0, -38, 0)]]))
	# V55 : la nage — sur place (bras qui godillent, jambes qui pédalent), la brasse à la
	# surface (le corps est couché par mer_v55.gd), le crawl sous l'eau (bras en moulinet,
	# battements de jambes). Rotations dans le repère du corps : la tête regarde devant.
	var sw_tread_a := {"LeftArm": Vector3(-20, 0, 62), "RightArm": Vector3(-35, 0, -55), "LeftForeArm": Vector3(-30, 0, 0), "RightForeArm": Vector3(-45, 0, 0),
		"LeftUpLeg": Vector3(-38, 0, 4), "LeftLeg": Vector3(58, 0, 0), "RightUpLeg": Vector3(-8, 0, -4), "RightLeg": Vector3(22, 0, 0), "Spine02": Vector3(6, 0, 0), "Head": Vector3(-6, 0, 0)}
	var sw_tread_b := {"LeftArm": Vector3(-35, 0, 55), "RightArm": Vector3(-20, 0, -62), "LeftForeArm": Vector3(-45, 0, 0), "RightForeArm": Vector3(-30, 0, 0),
		"LeftUpLeg": Vector3(-8, 0, 4), "LeftLeg": Vector3(22, 0, 0), "RightUpLeg": Vector3(-38, 0, -4), "RightLeg": Vector3(58, 0, 0), "Spine02": Vector3(6, 0, 0), "Head": Vector3(-4, 3, 0)}
	poses.add_animation("nage_surplace", _clip(1.8, true, [[0.0, sw_tread_a, Vector3.ZERO], [0.9, sw_tread_b, Vector3(0, 2, 0)], [1.8, sw_tread_a, Vector3.ZERO]]))
	var sw_glide := {"LeftArm": Vector3(-170, 0, 8), "RightArm": Vector3(-170, 0, -8), "LeftForeArm": Vector3(0, 0, 0), "RightForeArm": Vector3(0, 0, 0),
		"LeftUpLeg": Vector3(0, 0, 3), "RightUpLeg": Vector3(0, 0, -3), "LeftFoot": Vector3(40, 0, 0), "RightFoot": Vector3(40, 0, 0), "Spine02": Vector3(-10, 0, 0), "Head": Vector3(-48, 0, 0)}
	var sw_pull := {"LeftArm": Vector3(-110, 0, 62), "RightArm": Vector3(-110, 0, -62), "LeftForeArm": Vector3(-25, 0, 0), "RightForeArm": Vector3(-25, 0, 0),
		"LeftUpLeg": Vector3(-55, 0, 22), "RightUpLeg": Vector3(-55, 0, -22), "LeftLeg": Vector3(100, 0, 0), "RightLeg": Vector3(100, 0, 0), "LeftFoot": Vector3(-20, 0, 0), "RightFoot": Vector3(-20, 0, 0),
		"Spine02": Vector3(-16, 0, 0), "Head": Vector3(-55, 0, 0)}
	var sw_tuck := {"LeftArm": Vector3(-40, 0, 32), "RightArm": Vector3(-40, 0, -32), "LeftForeArm": Vector3(-125, 0, 0), "RightForeArm": Vector3(-125, 0, 0),
		"LeftUpLeg": Vector3(-25, 0, 35), "RightUpLeg": Vector3(-25, 0, -35), "LeftLeg": Vector3(45, 0, 0), "RightLeg": Vector3(45, 0, 0), "Spine02": Vector3(-12, 0, 0), "Head": Vector3(-50, 0, 0)}
	var sw_reach := {"LeftArm": Vector3(-150, 0, 10), "RightArm": Vector3(-150, 0, -10), "LeftForeArm": Vector3(-35, 0, 0), "RightForeArm": Vector3(-35, 0, 0),
		"LeftUpLeg": Vector3(-4, 0, 8), "RightUpLeg": Vector3(-4, 0, -8), "LeftLeg": Vector3(8, 0, 0), "RightLeg": Vector3(8, 0, 0), "LeftFoot": Vector3(35, 0, 0), "RightFoot": Vector3(35, 0, 0),
		"Spine02": Vector3(-8, 0, 0), "Head": Vector3(-46, 0, 0)}
	poses.add_animation("nage_brasse", _clip(1.25, true, [[0.0, sw_glide, Vector3.ZERO], [0.38, sw_pull, Vector3(0, 0, 3)], [0.66, sw_tuck, Vector3(0, 0, 4)], [0.92, sw_reach, Vector3.ZERO], [1.25, sw_glide, Vector3.ZERO]]))
	var sw_crawl_a := {"LeftArm": Vector3(-175, 0, 10), "RightArm": Vector3(18, 0, -12), "LeftForeArm": Vector3(0, 0, 0), "RightForeArm": Vector3(-20, 0, 0),
		"LeftUpLeg": Vector3(-16, 0, 2), "RightUpLeg": Vector3(12, 0, -2), "LeftLeg": Vector3(18, 0, 0), "RightLeg": Vector3(4, 0, 0), "LeftFoot": Vector3(40, 0, 0), "RightFoot": Vector3(40, 0, 0),
		"Spine02": Vector3(-6, 10, 0), "Head": Vector3(-38, 0, 0)}
	var sw_crawl_b := {"LeftArm": Vector3(-100, 0, 22), "RightArm": Vector3(-60, 0, -42), "LeftForeArm": Vector3(-40, 0, 0), "RightForeArm": Vector3(-75, 0, 0),
		"LeftUpLeg": Vector3(12, 0, 2), "RightUpLeg": Vector3(-16, 0, -2), "LeftLeg": Vector3(4, 0, 0), "RightLeg": Vector3(18, 0, 0), "LeftFoot": Vector3(40, 0, 0), "RightFoot": Vector3(40, 0, 0),
		"Spine02": Vector3(-6, 0, 0), "Head": Vector3(-40, 0, 0)}
	var sw_crawl_c := {"LeftArm": Vector3(18, 0, 12), "RightArm": Vector3(-175, 0, -10), "LeftForeArm": Vector3(-20, 0, 0), "RightForeArm": Vector3(0, 0, 0),
		"LeftUpLeg": Vector3(-16, 0, 2), "RightUpLeg": Vector3(12, 0, -2), "LeftLeg": Vector3(18, 0, 0), "RightLeg": Vector3(4, 0, 0), "LeftFoot": Vector3(40, 0, 0), "RightFoot": Vector3(40, 0, 0),
		"Spine02": Vector3(-6, -10, 0), "Head": Vector3(-38, 0, 0)}
	var sw_crawl_d := {"LeftArm": Vector3(-60, 0, 42), "RightArm": Vector3(-100, 0, -22), "LeftForeArm": Vector3(-75, 0, 0), "RightForeArm": Vector3(-40, 0, 0),
		"LeftUpLeg": Vector3(12, 0, 2), "RightUpLeg": Vector3(-16, 0, -2), "LeftLeg": Vector3(4, 0, 0), "RightLeg": Vector3(18, 0, 0), "LeftFoot": Vector3(40, 0, 0), "RightFoot": Vector3(40, 0, 0),
		"Spine02": Vector3(-6, 0, 0), "Head": Vector3(-40, 0, 0)}
	poses.add_animation("nage_crawl", _clip(1.3, true, [[0.0, sw_crawl_a, Vector3.ZERO], [0.325, sw_crawl_b, Vector3.ZERO], [0.65, sw_crawl_c, Vector3.ZERO], [0.975, sw_crawl_d, Vector3.ZERO], [1.3, sw_crawl_a, Vector3.ZERO]]))
	anim.add_animation_library("v28", poses)


func _merge(a: Dictionary, b: Dictionary) -> Dictionary:
	var out := a.duplicate()
	for k in b:
		out[k] = b[k]
	return out


## V179 : un bras posé par directions, dans le repère du corps au repos (X vers sa gauche, Y vers le
## haut, Z vers l'avant) : « coude » va de l'épaule au coude, « main » du coude au poignet. Le coude
## plie comme un vrai coude : le haut du bras tourne sur lui-même pour que l'avant-bras plie dans son
## plan (sans quoi le coude se tord). Rend {cote + "Arm", cote + "ForeArm"} en degrés, pour _clip.
## (Avant V179, les bras s'écrivaient en angles autour de X, Y, Z : le squelette est au repos les bras
## écartés en A, l'avant-bras qui part encore plus en dehors ; « plier le coude » autour de X envoyait
## la main en l'air et sur le côté : les bras croisés devenaient des bras levés, paumes au ciel.)
func _bras(cote: String, coude: Vector3, main: Vector3, roulis: float = 0.0) -> Dictionary:
	var a: int = skel.find_bone(cote + "Arm")
	var f: int = skel.find_bone(cote + "ForeArm")
	var h: int = skel.find_bone(cote + "Hand")
	if a < 0 or f < 0 or h < 0:
		return {}
	var da: Vector3 = (skel.get_bone_global_rest(f).origin - skel.get_bone_global_rest(a).origin).normalized()
	var df: Vector3 = (skel.get_bone_global_rest(h).origin - skel.get_bone_global_rest(f).origin).normalized()
	var c: Vector3 = coude.normalized()
	var m: Vector3 = main.normalized()
	var qa: Quaternion
	var h1: Vector3 = c.cross(m)
	if h1.length() < 0.08:
		qa = Quaternion(da, c)
	else:
		# la charnière du coude : au repos, l'avant-bras plie vers l'avant (autour de da × Z) ;
		# posée, il plie de c vers m (autour de c × m)
		var h0: Vector3 = da.cross(Vector3(0, 0, 1)).normalized()
		h1 = h1.normalized()
		var b0 := Basis(da, h0, da.cross(h0))
		var b1 := Basis(c, h1, c.cross(h1))
		qa = (b1 * b0.transposed()).get_rotation_quaternion()
	if roulis != 0.0:
		qa = Quaternion(c, deg_to_rad(roulis)) * qa
	var qf := Quaternion(df, (qa.inverse() * m).normalized())
	return {cote + "Arm": Basis(qa).get_euler() * (180.0 / PI), cote + "ForeArm": Basis(qf).get_euler() * (180.0 / PI)}


## V179 : un bras qui va poser le poignet à un endroit du corps : près de l'os « os » (« Hips »,
## « Spine02 » le ventre, « Spine01 » le bas de la poitrine, « Spine » la poitrine, « Head »,
## « LeftUpLeg » le haut de la cuisse…), décalé de « decal » (en cm, pour un adulte dont le haut du bras
## mesure 26 cm : mis à l'échelle de chaque corps), le coude tiré vers « pole ». Au repos (le corps
## droit) : les poses qui penchent le buste emportent les bras avec lui.
func _main(cote: String, os: String, decal: Vector3, pole: Vector3) -> Dictionary:
	var a: int = skel.find_bone(cote + "Arm")
	var f: int = skel.find_bone(cote + "ForeArm")
	var h: int = skel.find_bone(cote + "Hand")
	var b: int = skel.find_bone(os)
	if a < 0 or f < 0 or h < 0 or b < 0:
		return {}
	var pa: Vector3 = skel.get_bone_global_rest(a).origin
	var l1: float = (skel.get_bone_global_rest(f).origin - pa).length()
	var l2: float = (skel.get_bone_global_rest(h).origin - skel.get_bone_global_rest(f).origin).length()
	var w: Vector3 = skel.get_bone_global_rest(b).origin + decal * (l1 / 26.2)
	var u: Vector3 = w - pa
	var d: float = clampf(u.length(), absf(l1 - l2) + 0.01 * l1, (l1 + l2) * 0.995)
	u = u.normalized()
	var x: float = (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var y: float = sqrt(maxf(0.0, l1 * l1 - x * x))
	var p: Vector3 = pole.normalized()
	var pp: Vector3 = p - u * p.dot(u)
	if pp.length() < 0.01:
		pp = Vector3(0, -1, 0) - u * (-u.y)
	var e: Vector3 = pa + u * x + pp.normalized() * y
	return _bras(cote, e - pa, pa + u * d - e)


## V179 : les deux poignets posés en miroir (decal et pole du bras gauche ; le droit : X inversé).
func _mains(p: Dictionary, os: String, decal: Vector3, pole: Vector3) -> Dictionary:
	var out: Dictionary = p.duplicate()
	var g: Dictionary = _main("Left", os.replace("Right", "Left"), decal, pole)
	var d: Dictionary = _main("Right", os.replace("Left", "Right"), Vector3(-decal.x, decal.y, decal.z), Vector3(-pole.x, pole.y, pole.z))
	for k in g:
		out[k] = g[k]
	for k in d:
		out[k] = d[k]
	return out


## V179 : les deux bras, l'un le miroir de l'autre (directions du bras gauche ; le droit : X inversé),
## ajoutés à la pose « p ».
func _bras2(p: Dictionary, coude: Vector3, main: Vector3, roulis: float = 0.0) -> Dictionary:
	var out: Dictionary = p.duplicate()
	var g: Dictionary = _bras("Left", coude, main, roulis)
	var d: Dictionary = _bras("Right", Vector3(-coude.x, coude.y, coude.z), Vector3(-main.x, main.y, main.z), -roulis)
	for k in g:
		out[k] = g[k]
	for k in d:
		out[k] = d[k]
	return out


## V180 : ce que tient la main « cote » (l'épée, la canne, la pelle : tenus comme equip les tient, le
## long de l'axe Z de l'os de la main) pointe vers « dir » (repère du corps au repos, comme _bras) ; le
## bras est déjà posé dans « p ». L'avant-bras tourne d'abord sur lui-même (comme un vrai poignet qui
## tourne, jusqu'à 90°), puis la main se plie pour le reste. Rend la pose complétée (l'avant-bras et la
## main de ce côté).
func _lame(p: Dictionary, cote: String, dir: Vector3) -> Dictionary:
	var f: int = skel.find_bone(cote + "ForeArm")
	var h: int = skel.find_bone(cote + "Hand")
	if f < 0 or h < 0:
		return p
	var out: Dictionary = p.duplicate()
	var qa := Quaternion.from_euler(Vector3(p.get(cote + "Arm", Vector3.ZERO)) * (PI / 180.0))
	var qf := Quaternion.from_euler(Vector3(p.get(cote + "ForeArm", Vector3.ZERO)) * (PI / 180.0))
	var df: Vector3 = (skel.get_bone_global_rest(h).origin - skel.get_bone_global_rest(f).origin).normalized()
	var z0: Vector3 = skel.get_bone_global_rest(h).basis.orthonormalized().z
	var b: Vector3 = dir.normalized()
	var axe: Vector3 = (qa * qf * df).normalized()
	var cur: Vector3 = qa * qf * z0
	# la torsion de l'avant-bras autour de son axe : l'arme au plus près de « dir »
	var c1: Vector3 = cur - axe * cur.dot(axe)
	var b1: Vector3 = b - axe * b.dot(axe)
	var t: float = 0.0
	if c1.length() > 0.05 and b1.length() > 0.05:
		t = clampf(c1.signed_angle_to(b1, axe), deg_to_rad(-90.0), deg_to_rad(90.0))
	var qf2: Quaternion = (qa.inverse() * Quaternion(axe, t) * qa * qf).normalized()
	# puis le poignet qui se plie
	var qh := Quaternion(z0, ((qa * qf2).inverse() * b).normalized())
	out[cote + "ForeArm"] = Basis(qf2).get_euler() * (180.0 / PI)
	out[cote + "Hand"] = Basis(qh).get_euler() * (180.0 / PI)
	return out


# =================================================================== V182 : les pieds au sol

## V182 : la rotation d'un os dans la pose (degrés, repère du corps au repos, comme _clip).
func _rq(p: Dictionary, os: String) -> Quaternion:
	return Quaternion.from_euler(Vector3(p.get(os, Vector3.ZERO)) * (PI / 180.0))


## V182 : où est l'os « b » dans la pose « p », par rapport au bassin (unités du squelette, comme le
## décalage du bassin des clés de _clip) : chaque os tourne avec tous ceux qui le portent.
func _pos_pose(p: Dictionary, b: int) -> Vector3:
	var chaine: Array = []
	var c: int = b
	while c >= 0:
		chaine.push_front(c)
		c = skel.get_bone_parent(c)
	var q := Quaternion.IDENTITY
	var pos := Vector3.ZERO
	for i in range(1, chaine.size()):
		var par: int = chaine[i - 1]
		q = q * _rq(p, skel.get_bone_name(par))
		pos += q * (skel.get_bone_global_rest(chaine[i]).origin - skel.get_bone_global_rest(par).origin)
	return pos


## V182 : la hauteur du bassin (le Y du décalage des clés de _clip) qui pose la pose « p » sur le sol.
## Avant, chaque pose donnait la sienne à l'œil : les pieds s'enfonçaient (coups d'épée, ramasser, à
## genoux, assis par terre) ou flottaient (prier, moudre). « appui » :
##   « pieds » : debout, accroupi, fendu : le plus bas des pieds à sa hauteur du repos ;
##   « genoux » : à genoux : les genoux posés, le dessus des pieds (ou les orteils) au sol ;
##   « fesses » : assis par terre : le bassin posé, les genoux et les pieds au sol ou au-dessus.
## Calculé sur le squelette de ce corps (la longueur de ses os) ; le bassin des clips est multiplié par
## motion_scale, les os non.
func _au_sol(p: Dictionary, appui: String = "pieds") -> float:
	var hips: int = skel.find_bone("Hips")
	if hips < 0:
		return 0.0
	var ms: float = skel.motion_scale if skel.motion_scale > 0.001 else 1.0
	var h0: float = skel.get_bone_rest(hips).origin.y
	var base: float = skel.get_bone_global_rest(hips).origin.y
	# la hauteur de chaque os au repos, debout (le bassin des clips à h0)
	var cheville: float = INF
	var voulu: Dictionary = {}          # os -> sa hauteur voulue au-dessus du sol (au plus bas)
	for os in ["LeftFoot", "RightFoot", "LeftToeBase", "RightToeBase"]:
		var b: int = skel.find_bone(os)
		if b >= 0:
			voulu[b] = ms * h0 + skel.get_bone_global_rest(b).origin.y - base
			if os.ends_with("Foot"):
				cheville = minf(cheville, float(voulu[b]))
	if cheville == INF:
		return 0.0
	if appui != "pieds":
		# à genoux, assis par terre : les pieds tendus ou couchés, plus bas que debout
		for b in voulu.keys():
			voulu[b] = minf(float(voulu[b]), cheville * 0.5)
		for os in ["LeftLeg", "RightLeg"]:
			if skel.find_bone(os) >= 0:
				voulu[skel.find_bone(os)] = cheville * 0.7
	if appui == "fesses":
		voulu[hips] = cheville * 1.35
	var y: float = -INF
	for b in voulu:
		y = maxf(y, (float(voulu[b]) - _pos_pose(p, b).y) / ms)
	return y - h0


## V182 : une jambe posée par directions (repère du corps au repos, comme _bras) : « genou » va de la
## hanche au genou, « pied » du genou à la cheville. Le genou plie comme un vrai genou (la jambe en
## arrière de la cuisse) : la cuisse tourne sur elle-même pour qu'il plie dans le plan des deux.
func _jambe(cote: String, genou: Vector3, pied: Vector3) -> Dictionary:
	var a: int = skel.find_bone(cote + "UpLeg")
	var l: int = skel.find_bone(cote + "Leg")
	var f: int = skel.find_bone(cote + "Foot")
	if a < 0 or l < 0 or f < 0:
		return {}
	var da: Vector3 = (skel.get_bone_global_rest(l).origin - skel.get_bone_global_rest(a).origin).normalized()
	var dl: Vector3 = (skel.get_bone_global_rest(f).origin - skel.get_bone_global_rest(l).origin).normalized()
	var c: Vector3 = genou.normalized()
	var m: Vector3 = pied.normalized()
	var qa: Quaternion
	var h1: Vector3 = c.cross(m)
	if h1.length() < 0.08:
		qa = Quaternion(da, c)
	else:
		# la charnière du genou : au repos, la jambe plie vers l'arrière (autour de da × -Z) ; posée,
		# elle plie de c vers m (autour de c × m)
		var h0: Vector3 = da.cross(Vector3(0, 0, -1)).normalized()
		h1 = h1.normalized()
		var b0 := Basis(da, h0, da.cross(h0))
		var b1 := Basis(c, h1, c.cross(h1))
		qa = (b1 * b0.transposed()).get_rotation_quaternion()
	var ql := Quaternion(dl, (qa.inverse() * m).normalized())
	return {cote + "UpLeg": Basis(qa).get_euler() * (180.0 / PI), cote + "Leg": Basis(ql).get_euler() * (180.0 / PI)}


## V182 : les deux jambes en miroir (directions de la jambe gauche ; la droite : X inversé), ajoutées à
## la pose « p ».
func _jambes2(p: Dictionary, genou: Vector3, pied: Vector3) -> Dictionary:
	var out: Dictionary = p.duplicate()
	var g: Dictionary = _jambe("Left", genou, pied)
	var d: Dictionary = _jambe("Right", Vector3(-genou.x, genou.y, genou.z), Vector3(-pied.x, pied.y, pied.z))
	for k in g:
		out[k] = g[k]
	for k in d:
		out[k] = d[k]
	return out


## V182 : le pied « cote » (de la cheville aux orteils) pointe vers « dir » (repère du corps au repos) ;
## la jambe est déjà posée dans « p ». Rend la pose complétée.
func _pied(p: Dictionary, cote: String, dir: Vector3) -> Dictionary:
	var f: int = skel.find_bone(cote + "Foot")
	var t: int = skel.find_bone(cote + "ToeBase")
	if f < 0 or t < 0:
		return p
	var out: Dictionary = p.duplicate()
	var df: Vector3 = (skel.get_bone_global_rest(t).origin - skel.get_bone_global_rest(f).origin).normalized()
	var q: Quaternion = _rq(p, cote + "UpLeg") * _rq(p, cote + "Leg")
	out[cote + "Foot"] = Basis(Quaternion(df, (q.inverse() * dir.normalized()).normalized())).get_euler() * (180.0 / PI)
	return out


## Rotation locale d'un os : « rot » est donnée dans le repère du personnage au repos
## (X vers sa gauche, Y vers le haut, Z vers l'avant), autour de l'articulation.
func _local_rotation(bone: int, rot_deg: Vector3) -> Quaternion:
	var rest: Quaternion = skel.get_bone_rest(bone).basis.orthonormalized().get_rotation_quaternion()
	if rot_deg == Vector3.ZERO:
		return rest
	var parent: int = skel.get_bone_parent(bone)
	var gp := Quaternion.IDENTITY
	if parent >= 0:
		gp = skel.get_bone_global_rest(parent).basis.orthonormalized().get_rotation_quaternion()
	var r := Quaternion.from_euler(rot_deg * (PI / 180.0))
	return (gp.inverse() * r * gp * rest).normalized()


## keys : [[instant, {os: rotation en degrés}, décalage du bassin (cm)], ...]
## V182 : une clé peut finir par un appui (« pieds », « genoux », « fesses », voir _au_sol) : la hauteur
## du bassin est alors calculée pour que la pose touche le sol (le Y donné ne compte plus).
func _clip(length: float, loop: bool, keys: Array) -> Animation:
	var a := Animation.new()
	a.length = length
	a.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	var base: String = str(anim.get_node(anim.root_node).get_path_to(skel)) + ":"
	for bone_name in BONES:
		var b: int = skel.find_bone(bone_name)
		if b < 0:
			continue
		var t: int = a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(t, NodePath(base + bone_name))
		for key in keys:
			var pose: Dictionary = key[1]
			a.rotation_track_insert_key(t, float(key[0]), _local_rotation(b, pose.get(bone_name, Vector3.ZERO)))
	var hips: int = skel.find_bone("Hips")
	var pt: int = a.add_track(Animation.TYPE_POSITION_3D)
	a.track_set_path(pt, NodePath(base + "Hips"))
	for key in keys:
		var dec: Vector3 = key[2]
		if key.size() > 3:
			dec.y = _au_sol(key[1], str(key[3]))
		a.position_track_insert_key(pt, float(key[0]), skel.get_bone_rest(hips).origin + dec)
	return a


## V182 : des clips du modèle ont le bassin trop haut : on parle au comptoir, on salue, on applaudit… les
## pieds à 6 cm du sol (8 cm sur un adulte) ; on s'allonge sur la plage… à un mètre au-dessus du sable. On
## descend leur piste du bassin (unités du squelette, cm), une seule fois : ces clips sont partagés par
## tous ceux qui ont ce modèle (le héros, les habitants, les compagnons).
const BASSIN_V182 := {"Talk_with_Right_Hand_Open": -6.4, "Formal_Bow": -6.2, "Motivational_Cheer": -6.3, "Lie_Down_Hands_Spread": -89.0}


func _bassin_v182(lib: AnimationLibrary) -> void:
	for nom in BASSIN_V182:
		if not lib.has_animation(nom):
			continue
		var a: Animation = lib.get_animation(nom)
		if a.has_meta("bassin_v182"):
			continue
		a.set_meta("bassin_v182", true)
		for t in a.get_track_count():
			if a.track_get_type(t) == Animation.TYPE_POSITION_3D and str(a.track_get_path(t)).ends_with(":Hips"):
				for k in a.track_get_key_count(t):
					var v: Vector3 = a.track_get_key_value(t, k)
					a.track_set_key_value(t, k, v + Vector3(0, float(BASSIN_V182[nom]), 0))


## Le clip de chute part en arrière de plusieurs mètres : on le ramène sur place.
func _pin_root(a: Animation) -> void:
	for t in a.get_track_count():
		if a.track_get_type(t) == Animation.TYPE_POSITION_3D and str(a.track_get_path(t)).ends_with(":Hips"):
			var first: Vector3 = a.track_get_key_value(t, 0)
			for k in a.track_get_key_count(t):
				var v: Vector3 = a.track_get_key_value(t, k)
				a.track_set_key_value(t, k, Vector3(v.x - first.x, v.y, v.z - first.z))


func _play(name: String, blend: float = 0.18, speed: float = 1.0, from: float = -1.0) -> void:
	if anim == null:
		return
	if name != current_anim or from >= 0.0:
		anim.play(name, blend, speed)
		if from >= 0.0:
			anim.seek(from, true)
		current_anim = name
	else:
		anim.play(name, blend, speed)


# =================================================================== entrées

func _unhandled_input(event: InputEvent) -> void:
	if not _can_act():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE:
				jump_buffer = JUMP_BUFFER
				if state == "escalade":
					_climb_leap()
			KEY_CTRL:
				if state == "escalade":
					_let_go()
				else:
					_start_roll()
	elif event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# V63 : on relâche le clic : le coup chargé (ou l'attaque tournoyante) part
		_lmb_down = false
		_release_charge()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_lmb_down = true
			_hold_t = 0.0
			attack()
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			cam_distance = clampf(cam_distance - 0.1, 0.45, 1.6)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cam_distance = clampf(cam_distance + 0.1, 0.45, 1.6)


func _can_act() -> bool:
	if main == null or not main.game_started or main.xr_active:
		return false
	if main.game_menu != null and main.game_menu.opened:
		return false
	if main.inventory_v28 != null and main.inventory_v28.opened:
		return false
	if main.dialogue_v31 != null and main.dialogue_v31.opened:
		return false
	return true


func _axis() -> Vector2:
	var axis := Vector2.ZERO
	if not _can_act():
		return axis
	if Input.is_key_pressed(KEY_Z) or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		axis.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		axis.y += 1.0
	if Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		axis.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		axis.x += 1.0
	axis = axis.normalized() if axis.length() > 0.0 else axis
	# V74 : le stick gauche de la manette (analogique)
	if main.has_method("pad_move_v74"):
		axis = (axis + main.pad_move_v74()).limit_length(1.0)
	return axis


# =================================================================== boucle

func physics(delta: float) -> void:
	if body == null:
		return
	var axis: Vector2 = _axis()
	var dir: Vector3 = root.global_basis.x * axis.x + root.global_basis.z * axis.y
	dir.y = 0.0
	if dir.length() > 0.01:
		dir = dir.normalized()
	jump_buffer = maxf(jump_buffer - delta, 0.0)
	hurt_cooldown = maxf(hurt_cooldown - delta, 0.0)
	match state:
		"escalade":
			_climb_tick(delta, axis)
		"hisser":
			_mantle_tick(delta)
		"ko":
			_ko_tick(delta)
		"parachute":
			# V201 : la chute libre, puis la voile (voir parachute_v201.gd)
			var pa: Node = main.get("parachute_v201")
			if pa == null:
				state = "air"
			else:
				pa.pc_tick(self, delta, dir, axis)
				var an: String = "v28/fall" if str(pa.etat) == "chute" else "v28/idle"
				if state == "parachute" and current_anim != an:
					_play(an, 0.3)
		"nage":
			# V55 : dans l'eau (voir mer_v55.gd)
			if main.get("mer_v55") != null and main.mer_v55 != null:
				main.mer_v55.swim_pc(self, delta, dir)
			else:
				state = "sol"
		_:
			_ground_tick(delta, dir, axis)
	_regen(delta)
	update_hud()
	_update_visual(delta)
	_update_camera()


func _ground_tick(delta: float, dir: Vector3, axis: Vector2) -> void:
	# V55 : plus pied ? on nage.
	if state in ["sol", "air", "plonge"] and main.get("mer_v55") != null and main.mer_v55 != null and main.mer_v55.should_swim(body.global_position):
		main.mer_v55.start_swim_pc(self)
		return
	var on_floor: bool = body.is_on_floor()
	coyote = COYOTE if on_floor else maxf(coyote - delta, 0.0)
	var was_blocking: bool = blocking
	blocking = Input.is_key_pressed(KEY_F) and _can_act() and state in ["sol", "air"] and on_floor
	# V63 : la parade parfaite compte depuis quand la garde est levée
	block_t = block_t + delta if was_blocking and blocking else 0.0
	_counter_t = maxf(_counter_t - delta, 0.0)
	_souffle_cd = maxf(_souffle_cd - delta, 0.0)
	if not _can_act():
		_lmb_down = false
	var sprint: bool = Input.is_key_pressed(KEY_SHIFT) and _can_act() and dir.length() > 0.1 and not stamina_lock and not blocking
	var speed: float = (RUN_SPEED * (1.1 if talents.has("pas_du_vent") else 1.0) if sprint else WALK_SPEED) * (1.0 + 0.04 * agilite) * sol_mult * speed_mult
	var move: Vector3 = dir * speed
	# V66 : un verre de trop : la marche zigzague
	if tipsy > 0.01 and dir.length() > 0.1 and state == "sol":
		_tipsy_t += delta
		var side: Vector3 = dir.cross(Vector3.UP).normalized()
		move += side * sin(_tipsy_t * 2.1) * speed * 0.34 * tipsy + dir * sin(_tipsy_t * 3.7) * speed * 0.1 * tipsy
	if state == "roulade":
		action_time += delta
		var k: float = 1.0 - smoothstep(0.55, 1.0, action_time / ROLL_TIME)
		move = roll_dir * ROLL_SPEED * k * (1.0 + 0.04 * agilite) * (1.12 if talents.has("roulade_esquive") else 1.0)
		if action_time >= ROLL_TIME:
			state = "sol"
	elif state == "attaque":
		move = dir * 0.6
		# V141 : le coup final d'un enchaînement à la lame : un pas en avant, de tout son poids
		if _finisher_step() and attack_clock < SLASH_HIT + 0.05:
			move += facing * 2.8
		_attack_tick(delta)
	elif state == "plonge":
		# V141 : le coup plongeant : on fond sur le sol
		move = facing * 1.2
		body.velocity.y = minf(body.velocity.y, -12.0)
	elif state == "charge":
		# V63 : la lame se charge tant que le clic est tenu
		move = dir * 1.3
		if dir.length() > 0.1:
			facing = facing.lerp(dir, clampf(delta * 6.0, 0.0, 1.0)).normalized()
		_charge_tick(delta)
	elif state == "action":
		move = Vector3.ZERO
		action_time += delta
		if action_time >= action_length:
			state = "sol"
	elif state == "peche":
		# Ligne à l'eau : on reste planté sur place (bouger fait remonter la ligne).
		move = Vector3.ZERO
		if dir.length() > 0.1 and main.fishing_v32 != null:
			main.fishing_v32.cancel("Tu bouges : la ligne remonte.")
	elif blocking:
		move = dir * 1.2
	if sprint and state == "sol" and on_floor:
		# V123 : courir fatigue un peu moins (la carte est grande)
		_spend(1.2 * delta * (0.5 if talents.has("pas_du_vent") else 1.0))
	if dir.length() > 0.1 and state in ["sol", "air"] and not blocking:
		facing = dir
	# V63 : clic tenu après un coup d'arme : la lame se charge
	if _lmb_down:
		_hold_t += delta
		if state == "sol" and on_floor and not blocking and talents.has("coup_charge") and _weapon_blade() and _hold_t > 0.3 and stamina >= 2.0 and not stamina_lock:
			_start_charge()
	if on_floor and state != "air":
		_double_used = false
	# Saut (ou rebord à saisir / mur à attraper).
	if jump_buffer > 0.0 and state in ["sol", "air"] and not blocking:
		var aim: Vector3 = facing if dir.length() < 0.1 else dir
		if _try_mantle(body, aim):
			jump_buffer = 0.0
			return
		if coyote > 0.0 and _wall_close(aim) and _try_grab_wall(aim):
			jump_buffer = 0.0
			return
		if coyote > 0.0:
			body.velocity.y = JUMP_SPEED * jump_mult
			coyote = 0.0
			jump_buffer = 0.0
			state = "air"
			fall_top = body.position.y
			_play("v28/jump", 0.1)
		elif _try_grab_wall(dir if dir.length() > 0.1 else facing):
			jump_buffer = 0.0
			return
		elif state == "air" and talents.has("double_saut") and not _double_used:
			# V63 : le double saut, en plein vol
			_double_used = true
			jump_buffer = 0.0
			body.velocity.y = JUMP_SPEED * 0.95 * jump_mult
			fall_top = body.position.y
			_play("v28/jump", 0.05, 1.0, 0.0)
			if main.has_method("sfx"):
				main.sfx("double_saut", body.global_position + Vector3.UP * 0.5)
			if main.combat_v28 != null:
				main.combat_v28.puff(body.global_position + Vector3.UP * 0.1, Color(0.85, 0.9, 1.0))
	# En l'air en avançant vers un rebord à portée de mains : on l'agrippe.
	if state == "air" and dir.length() > 0.1 and body.velocity.y < 2.0:
		if _try_mantle(body, dir):
			return
	main._move_player(root, move * delta)
	on_floor = body.is_on_floor()
	air_time = 0.0 if on_floor else air_time + delta
	# Coincé sur une pente trop raide sans vraiment tomber : on considère qu'on a pied.
	if not on_floor and air_time > 0.35 and absf(body.velocity.y) < 0.4 and body.get_slide_collision_count() > 0:
		on_floor = true
		coyote = COYOTE
	if not on_floor:
		fall_top = maxf(fall_top, body.position.y)
		if state == "sol":
			state = "air"
		# V201 : on tombe dans le vide avec un parachute : la chute libre commence
		var pa201: Node = main.get("parachute_v201")
		if state == "air" and pa201 != null and pa201.peut_sauter(body):
			state = "parachute"
			pa201.commencer(body)
			return
	elif state == "air":
		_landed()
	elif state == "plonge":
		_atterrit_plonge()
	if on_floor and state == "sol":
		fall_top = body.position.y
	_pick_locomotion(move, on_floor)


func _pick_locomotion(move: Vector3, on_floor: bool) -> void:
	if state == "air":
		if body.velocity.y < -1.0 and current_anim != "v28/fall" and (current_anim != "v28/jump" or not anim.is_playing()):
			_play("v28/fall", 0.25)
		return
	if state != "sol":
		return
	if not on_floor:
		return
	# V32 : canne en main, immobile : on la tient devant soi.
	if weapon == "canne_peche" and Vector2(move.x, move.z).length() < 0.3:
		_play("v28/peche_tenir", 0.3)
		return
	if blocking:
		_play("v28/block", 0.12)
		return
	var v: float = Vector2(move.x, move.z).length()
	# V66 : le hoquet va jusqu'au bout (s'il ne bouge pas)
	if v <= 0.3 and current_anim == "v28/hoquet" and anim.is_playing():
		return
	if v > 2.2:
		_play("Running", 0.2, v / 2.6)
	elif v > 0.3:
		_play("Walking", 0.2, maxf(v / 1.0, 0.8))
	elif current_anim != "v28/land" or not anim.is_playing():
		_play("v28/idle", 0.25)


func _landed() -> void:
	state = "sol"
	var drop: float = fall_top - body.position.y
	fall_top = body.position.y
	if drop > SAFE_FALL + fall_bonus:
		# En demi-cœurs : 8 m = 2, 11 m = 4 (deux cœurs), 20 m = 8.
		var dmg: int = 1 + int((drop - SAFE_FALL - fall_bonus) / 2.0)
		hurt(dmg, Vector3.ZERO)
		if hp <= 0:
			return
	if drop > 0.6:
		_play("v28/land", 0.06)
		if main.has_method("sfx"):
			main.sfx("atterrissage", body.global_position, -6.0 + minf(drop, 6.0))


# =================================================================== rebords et escalade

## Cherche un rebord devant « forward » : renvoie {top, wall_normal} ou {} si rien.
func find_ledge(b: CharacterBody3D, forward: Vector3, reach_max: float = LEDGE_MAX) -> Dictionary:
	forward.y = 0.0
	if forward.length() < 0.01:
		return {}
	forward = forward.normalized()
	var space := b.get_world_3d().direct_space_state
	var feet: Vector3 = b.global_position
	var exclude := [b.get_rid()]
	# Un mur juste devant, à hauteur des genoux ou de la taille.
	var wall := {}
	for h in [0.2, 0.55, 1.0, 1.5]:
		var q := PhysicsRayQueryParameters3D.create(feet + Vector3.UP * h, feet + Vector3.UP * h + forward * 0.85, b.collision_mask, exclude)
		wall = space.intersect_ray(q)
		if not wall.is_empty() and absf(wall.normal.y) < 0.6:
			break
		wall = {}
	if wall.is_empty():
		return {}
	var n: Vector3 = Vector3(wall.normal.x, 0, wall.normal.z).normalized()
	# On tâte le dessus de plus en plus loin de l'arête (les bords de rocher sont arrondis).
	for depth in [0.3, 0.6, 0.9, 1.2]:
		var probe_xz: Vector3 = Vector3(wall.position.x, feet.y, wall.position.z) - n * float(depth)
		var down := PhysicsRayQueryParameters3D.create(probe_xz + Vector3.UP * (reach_max + 0.35), probe_xz + Vector3.UP * (LEDGE_MIN - 0.1), b.collision_mask, exclude)
		var top := space.intersect_ray(down)
		if top.is_empty() or top.normal.y < 0.72:
			continue
		var rise: float = top.position.y - feet.y
		if rise < LEDGE_MIN or rise > reach_max:
			continue
		var target: Vector3 = Vector3(wall.position.x, top.position.y + 0.04, wall.position.z) - n * (float(depth) + 0.15)
		if not _capsule_free(b, target) or not _capsule_free(b, Vector3(feet.x, top.position.y + 0.06, feet.z)):
			continue
		return {"top": target, "normal": n}
	return {}


func _capsule_free(b: CharacterBody3D, at: Vector3) -> bool:
	var shape_node: CollisionShape3D = b.get_node_or_null("Capsule_joueur")
	if shape_node == null:
		return false
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = shape_node.shape
	q.collision_mask = b.collision_mask
	q.exclude = [b.get_rid()]
	q.margin = 0.02
	q.transform = Transform3D(Basis.IDENTITY, at) * shape_node.transform
	return b.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func _try_mantle(b: CharacterBody3D, forward: Vector3) -> bool:
	var ledge: Dictionary = find_ledge(b, forward)
	if ledge.is_empty():
		return false
	_start_mantle(ledge)
	return true


func _start_mantle(ledge: Dictionary) -> void:
	state = "hisser"
	action_time = 0.0
	wall_normal = ledge["normal"]
	facing = -wall_normal
	mantle_from = body.global_position
	mantle_to = ledge["top"]
	mantle_mid = Vector3(mantle_from.x, mantle_to.y + 0.02, mantle_from.z)
	body.velocity = Vector3.ZERO
	_play("v28/mantle", 0.08)


func _mantle_tick(delta: float) -> void:
	action_time += delta
	var u: float = clampf(action_time / 0.85, 0.0, 1.0)
	var p: Vector3
	if u < 0.6:
		p = mantle_from.lerp(mantle_mid, smoothstep(0.0, 1.0, u / 0.6))
	else:
		p = mantle_mid.lerp(mantle_to, smoothstep(0.0, 1.0, (u - 0.6) / 0.4))
	body.global_position = p
	body.velocity = Vector3.ZERO
	root.position = body.position
	if u >= 1.0:
		state = "sol"
		fall_top = body.position.y
		main._move_player(root, Vector3.ZERO)


## Surface d'escalade : pente raide, et pas un tronc ou un tonneau (cylindres).
func _climbable(hit: Dictionary) -> bool:
	# V29 : tout ce qui est trop raide pour marcher (plus de 45°) s'escalade.
	if hit.is_empty() or absf(hit.normal.y) > 0.7:
		return false
	var col: Object = hit.collider
	# V63 : les murs taillés du Cœur-de-Pierre sont lisses : on n'y grimpe pas
	if col is Node and (col as Node).has_meta("lisse"):
		return false
	if col is CollisionObject3D:
		var owner_id: int = (col as CollisionObject3D).shape_find_owner(int(hit.shape))
		if owner_id >= 0 and (col as CollisionObject3D).shape_owner_get_shape_count(owner_id) > 0:
			if (col as CollisionObject3D).shape_owner_get_shape(owner_id, 0) is CylinderShape3D:
				return false
	return true


func _wall_ray(from_h: float, dir: Vector3, length: float = 0.9) -> Dictionary:
	var space := body.get_world_3d().direct_space_state
	var o: Vector3 = body.global_position + Vector3.UP * from_h
	return space.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + dir * length, body.collision_mask, [body.get_rid()]))


func _wall_close(forward: Vector3) -> bool:
	forward.y = 0.0
	if forward.length() < 0.01:
		return false
	var hit: Dictionary = _wall_ray(1.2, forward.normalized(), 1.3)
	return _climbable(hit)


func _try_grab_wall(forward: Vector3) -> bool:
	if stamina_lock or stamina <= 0.5:
		return false
	forward.y = 0.0
	if forward.length() < 0.01:
		return false
	var hit: Dictionary = _wall_ray(1.2, forward.normalized(), 1.35)
	if not _climbable(hit):
		return false
	wall_normal = Vector3(hit.normal.x, 0, hit.normal.z).normalized()
	state = "escalade"
	climb_time = 0.0
	facing = -wall_normal
	body.velocity = Vector3.ZERO
	_play("v28/climb", 0.15, 0.0)
	return true


func _climb_tick(delta: float, axis: Vector2) -> void:
	body.velocity = Vector3.ZERO
	var chest: Dictionary = _wall_ray(1.25, -wall_normal, 1.5)
	var up_along: Vector3 = Vector3.UP
	if not chest.is_empty() and absf(chest.normal.y) < 0.75:
		# Orientation d'ensemble du mur (trois contacts), lissée : les reliefs en grille
		# ont de petites faces en escalier dont la normale saute d'un carreau à l'autre.
		var n3: Vector3 = _sample_wall_normal(chest)
		var flat_n := Vector3(n3.x, 0, n3.z).normalized()
		if flat_n.dot(wall_normal) > 0.3:
			wall_normal = wall_normal.lerp(flat_n, 0.25).normalized()
		up_along = (Vector3.UP - n3 * n3.dot(Vector3.UP)).normalized()
	elif chest.is_empty():
		# Plus de mur à hauteur de poitrine : on est en haut, on se hisse.
		var ledge: Dictionary = find_ledge(body, -wall_normal, 1.6)
		if ledge.is_empty():
			ledge = _ledge_from_climb()
		if not ledge.is_empty():
			_start_mantle(ledge)
			return
		if _wall_ray(0.5, -wall_normal, 1.0).is_empty() and _wall_ray(0.1, -wall_normal, 1.0).is_empty():
			_let_go()
			return
	var right: Vector3 = (-wall_normal).cross(Vector3.UP).normalized()
	var move: Vector3 = (up_along * -axis.y + right * axis.x) * CLIMB_SPEED * delta
	# Rester collé au mur à distance constante.
	if not chest.is_empty():
		var gap: float = Vector2(chest.position.x - body.global_position.x, chest.position.z - body.global_position.z).length()
		move += -wall_normal * clampf(gap - 0.42, -0.05, 0.05) * minf(delta * 90.0, 1.0)
	body.velocity = move / maxf(delta, 0.001)
	body.move_and_slide()
	body.velocity = Vector3.ZERO
	root.position = body.position
	climb_time += delta
	# Arrivé sur un replat où l'on tient debout (vire, sommet en pente douce) : on lâche le mur.
	if climb_time > 0.4 and body.is_on_floor():
		state = "sol"
		fall_top = body.position.y
		return
	var moving: bool = axis.length() > 0.1
	_spend((0.85 if moving else 0.3) * delta * (0.2 if _on_ladder(chest) else 1.0))
	_play("v28/climb", 0.15, 1.2 if moving else 0.0)
	if stamina <= 0.0:
		_let_go()
		return
	# Redescendu jusqu'au sol.
	if axis.y > 0.1:
		var space := body.get_world_3d().direct_space_state
		var feet: Vector3 = body.global_position
		var floor_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(feet + Vector3.UP * 0.1, feet - Vector3.UP * 0.12, body.collision_mask, [body.get_rid()]))
		if not floor_hit.is_empty() and floor_hit.normal.y > 0.7:
			state = "sol"
			fall_top = body.position.y


func _sample_wall_normal(center_hit: Dictionary) -> Vector3:
	var right: Vector3 = (-wall_normal).cross(Vector3.UP).normalized()
	var space := body.get_world_3d().direct_space_state
	var pts: Array = []
	for off in [[-0.35, 1.0], [0.35, 1.0], [0.0, 1.75]]:
		var o: Vector3 = body.global_position + right * float(off[0]) + Vector3.UP * float(off[1])
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(o, o - wall_normal * 1.8, body.collision_mask, [body.get_rid()]))
		if hit.is_empty():
			return center_hit.normal
		pts.append(hit.position)
	var n: Vector3 = (pts[1] - pts[0]).cross(pts[2] - pts[0])
	if n.length() < 0.0001:
		return center_hit.normal
	n = n.normalized()
	if n.dot(wall_normal) < 0.0:
		n = -n
	return n


## Pendant l'escalade : un replat où poser les pieds, juste au-dessus et devant.
func _ledge_from_climb() -> Dictionary:
	var space := body.get_world_3d().direct_space_state
	var feet: Vector3 = body.global_position
	for i in range(8):
		var depth: float = 0.45 + i * 0.25
		var q: Vector3 = feet - wall_normal * depth
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(q + Vector3.UP * 2.1, q - Vector3.UP * 0.6, body.collision_mask, [body.get_rid()]))
		if hit.is_empty() or hit.normal.y < 0.72:
			continue
		var target: Vector3 = hit.position + Vector3.UP * 0.04 - wall_normal * 0.15
		if _capsule_free(body, target) and _capsule_free(body, Vector3(feet.x, hit.position.y + 0.06, feet.z)):
			return {"top": target, "normal": wall_normal}
	return {}


## V33 : s'accrocher à une échelle (E au pied ou en haut) ; « foot » = pieds du joueur
## contre l'échelle, « normal » = face de l'échelle tournée vers le joueur.
func climb_ladder(foot: Vector3, normal: Vector3) -> void:
	normal.y = 0.0
	normal = normal.normalized()
	body.global_position = foot
	body.velocity = Vector3.ZERO
	root.position = body.position
	wall_normal = normal
	facing = -normal
	state = "escalade"
	climb_time = 0.0
	_play("v28/climb", 0.15, 0.0)


## V33 : une échelle fatigue beaucoup moins qu'une paroi.
func _on_ladder(hit: Dictionary) -> bool:
	return not hit.is_empty() and hit.collider is Node and (hit.collider as Node).is_in_group("echelle_v33")


func _climb_leap() -> void:
	if stamina < 2.0:
		return
	_spend(2.0)
	body.move_and_collide(Vector3.UP * 0.8)
	root.position = body.position


func _let_go() -> void:
	state = "air"
	fall_top = body.position.y
	body.velocity = wall_normal * 2.0
	_play("v28/fall", 0.2)


# =================================================================== roulade et combat

func _start_roll() -> void:
	if state != "sol" or not body.is_on_floor() or stamina_lock or stamina < 1.0:
		return
	_spend(1.0 if talents.has("roulade_esquive") else 1.5)
	state = "roulade"
	action_time = 0.0
	var axis: Vector2 = _axis()
	var dir: Vector3 = root.global_basis.x * axis.x + root.global_basis.z * axis.y
	dir.y = 0.0
	roll_dir = dir.normalized() if dir.length() > 0.1 else facing
	facing = roll_dir
	_play("v28/roll", 0.05)


func attack() -> void:
	# V283 : pendant la garde du phare (la grande histoire), le clic lance l'étincelle de Mèche
	if main != null and main.get("histoire_v282") != null and main.histoire_v282.capte_tir():
		_lmb_down = false
		return
	# V32 : canne en main, le clic sert à pêcher (voir fishing_v32.gd).
	if weapon == "canne_peche":
		return
	# V274-V276 : toute canne (fishing_v32), le fusil harpon (planete_v268/chasse_sous_marine.gd)
	if main != null and main.get("inventory_v28") != null:
		var info: Dictionary = main.inventory_v28.ITEMS.get(weapon, {})
		if str(info.get("kind", "")) == "canne" or str(info.get("sorte", "")) == "Chasse sous-marine":
			return
	# V33 : pelle en main, le clic sert à creuser (voir digging_v33.gd).
	if weapon == "pelle":
		if state == "sol" and not blocking and main.digging_v33 != null:
			main.digging_v33.dig_hero()
		return
	if state == "nage":
		if main.get("mer_v55") != null and main.mer_v55 != null:
			main.mer_v55.swim_attack(self)
		return
	if state == "attaque":
		combo_queued = true
		return
	# V141 : en plein saut, frapper : le coup plongeant
	if state == "air" and _peut_plonger():
		_start_plonge()
		return
	if state != "sol" or blocking:
		return
	combo_index = 0
	_start_attack_step()


## V141 : le coup plongeant n'a de sens qu'un peu haut au-dessus du sol (et avec du souffle).
func _peut_plonger() -> bool:
	if stamina_lock or stamina < 1.5 or body == null:
		return false
	var space := body.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(body.global_position + Vector3.UP * 0.2, body.global_position + Vector3.DOWN * 40.0, 1, [body.get_rid()])
	var hit: Dictionary = space.intersect_ray(q)
	return hit.is_empty() or body.global_position.y - float(hit.position.y) > 0.9


func _start_plonge() -> void:
	state = "plonge"
	_spend(1.5)
	body.velocity.y = minf(body.velocity.y, 0.0) - 12.0
	_play("v28/plonge", 0.06)
	if main.has_method("sfx"):
		main.sfx("plonge_vent", body.global_position + Vector3.UP * 1.0)


## V141 : on touche le sol : l'onde de choc frappe tout autour (les plus proches tombent).
func _atterrit_plonge() -> void:
	var drop: float = fall_top - body.position.y
	fall_top = body.position.y
	state = "action"
	action_time = 0.0
	action_length = 0.45
	_play("v28/plonge_frappe", 0.02)
	# (de très haut, on se fait quand même mal ; un peu moins qu'en tombant)
	if drop > SAFE_FALL + fall_bonus + 2.0:
		hurt(1 + int((drop - SAFE_FALL - fall_bonus - 2.0) / 2.0), Vector3.ZERO)
		if hp <= 0:
			return
	plongees += 1
	if main.combat_v28 != null and main.combat_v28.has_method("slam"):
		main.combat_v28.slam(body.global_position, 2.4, damage_for(weapon) * 2, 3)


## V141 : le coup en cours est-il le coup final d'un enchaînement à la lame ?
func _finisher_step() -> bool:
	return weapon in ["epee", "hache", "epee_naine", "epee_nuees", "trident_marees", "sabre_corsaire", "lame_coeur"] and combo_index % SLASHES.size() == 2 and _heavy == ""


func _start_attack_step() -> void:
	state = "attaque"
	combo_queued = false
	attack_clock = 0.0
	_face_nearest_target()
	if weapon != "":
		var name: String = SLASHES[combo_index % SLASHES.size()]
		action_length = anim.get_animation(name).length
		hits_pending = [SLASH_HIT + (0.05 if combo_index % 3 == 2 else 0.0)]
		_play(name, 0.06, 1.0, 0.0)
		if main.has_method("sfx"):
			main.sfx("fendre_lourd" if combo_index % 3 == 2 else "fendre_air", body.global_position + Vector3.UP * 1.2)
	else:
		var seg: Array = PUNCH_SEGMENTS[combo_index % PUNCH_SEGMENTS.size()]
		action_length = (float(seg[1]) - float(seg[0])) / PUNCH_SPEED
		hits_pending = []
		for h in seg[2]:
			hits_pending.append((float(h) - float(seg[0])) / PUNCH_SPEED)
		_play("Punch_Combo_5", 0.08 if combo_index == 0 else 0.0, PUNCH_SPEED, float(seg[0]))


func _attack_tick(delta: float) -> void:
	attack_clock += delta
	while hits_pending.size() > 0 and attack_clock >= float(hits_pending[0]):
		hits_pending.pop_front()
		_deliver_hit()
	if _heavy != "":
		# V63 : coup chargé ou attaque tournoyante : pas d'enchaînement
		if attack_clock >= action_length:
			state = "sol"
			combo_index = 0
			_heavy = ""
		return
	var steps: int = SLASHES.size() if weapon != "" else PUNCH_SEGMENTS.size()
	# Enchaîner : on peut relancer dès la fin du coup.
	if combo_queued and hits_pending.is_empty() and attack_clock >= action_length * 0.75 and combo_index + 1 < steps:
		combo_index += 1
		_start_attack_step()
		return
	if attack_clock >= action_length:
		state = "sol"
		combo_index = 0


func _deliver_hit() -> void:
	if not strike.is_valid():
		return
	var reach: float = 1.9 if weapon != "" else 1.35
	var dmg: int = damage_for(weapon)
	# V34 : épée et hache — le troisième coup d'un enchaînement frappe moitié plus fort.
	var finisher: bool = weapon in ["epee", "hache", "epee_naine", "epee_nuees", "trident_marees", "sabre_corsaire", "lame_coeur"] and combo_index % SLASHES.size() == 2 and _heavy == ""
	if finisher:
		dmg = int(round(dmg * (2.0 if talents.has("coup_de_grace") else 1.5)))
	# V63 : coup critique (Coup de grâce), riposte après une parade parfaite, coups chargés
	var crit: bool = finisher
	if not crit and talents.has("coup_de_grace") and randf() < 0.125:
		crit = true
		dmg = int(round(dmg * 1.5))
	var riposte: bool = _counter_t > 0.0
	if _counter_t > 0.0:
		_counter_t = 0.0
		crit = true
		dmg *= 2
	if _heavy == "charge":
		dmg = int(round(dmg * 2.5))
		reach += 0.6
		crit = true
	elif _heavy == "tourne":
		dmg = dmg * 2
		crit = true
	# V141 : la force du coup : le coup final et le coup chargé mettent à terre ; la tournoyante, la
	# riposte et le dernier coup de poing font tituber
	var force: int = 1
	if finisher or _heavy == "charge":
		force = 3
	elif _heavy == "tourne" or riposte or (weapon == "" and combo_index % PUNCH_SEGMENTS.size() == PUNCH_SEGMENTS.size() - 1):
		force = 2
	if main.combat_v28 != null:
		main.combat_v28.critical = crit
		if "force_v141" in main.combat_v28:
			main.combat_v28.force_v141 = force
	var touches: int = 0
	if _heavy == "tourne" and main.combat_v28 != null and main.combat_v28.has_method("strike_around"):
		touches = int(main.combat_v28.strike_around(body.global_position + Vector3.UP * 1.1, reach + 0.5, dmg))
	else:
		touches = int(strike.call(body.global_position + Vector3.UP * 1.1, facing, reach, dmg))
	if main.combat_v28 != null:
		main.combat_v28.critical = false
		if "force_v141" in main.combat_v28:
			main.combat_v28.force_v141 = 1
	# V141 : le coup final frappe jusqu'au sol (l'onde rasante, la poussière, le poids du coup)
	if finisher and main.get("coups_v141") != null and main.coups_v141 != null:
		main.coups_v141.coup_final(body.global_position + facing * 1.3 + Vector3.UP * 0.3, facing, touches > 0)


## V63 : une vraie lame (pas un outil, pas les poings) : elle se charge et profite de la forge.
## V72 : une seule formule de dégâts pour tous les coups (PC, VR, tournoyante).
func damage_for(item: String) -> int:
	if item == "":
		return 1 + bonus_force + temp_force
	var base: int = weapon_damage if item == weapon else 1
	var blade: bool = false
	if main != null and main.get("inventory_v28") != null and main.inventory_v28 != null:
		var it: Dictionary = main.inventory_v28.ITEMS.get(item, {})
		base = int(it.get("damage", base))
		blade = str(it.get("kind", "")) == "arme"
	return base + (forge_bonus if blade else 0) + bonus_force + temp_force


func _weapon_blade() -> bool:
	if weapon == "" or main == null or main.get("inventory_v28") == null or main.inventory_v28 == null:
		return false
	return str(main.inventory_v28.ITEMS.get(weapon, {}).get("kind", "")) == "arme"


# =================================================================== V63 : coup chargé, tournoyante

func _start_charge() -> void:
	state = "charge"
	_charge_t = 0.0
	_play("v28/block", 0.15)
	if _charge_fx == null and hero != null:
		_charge_fx = Node3D.new()
		_charge_fx.name = "Charge_v63"
		var parts := CPUParticles3D.new()
		parts.name = "Etincelles"
		parts.amount = 24
		parts.lifetime = 0.5
		parts.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		parts.emission_sphere_radius = 0.35
		parts.gravity = Vector3(0, 1.0, 0)
		parts.initial_velocity_min = 0.1
		parts.initial_velocity_max = 0.5
		var q := QuadMesh.new()
		q.size = Vector2(0.05, 0.05)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.vertex_color_use_as_albedo = true
		q.material = m
		parts.mesh = q
		_charge_fx.add_child(parts)
		var l := OmniLight3D.new()
		l.name = "Lueur"
		l.omni_range = 2.5
		l.light_energy = 0.0
		_charge_fx.add_child(l)
		main.add_child(_charge_fx)
	if _charge_fx != null:
		_charge_fx.visible = true


func _charge_tick(delta: float) -> void:
	var before: float = _charge_t
	_charge_t += delta
	if _charge_fx != null:
		_charge_fx.global_position = body.global_position + Vector3.UP * 1.1 + facing * 0.45
		var spin_ready: bool = talents.has("tournoyante") and _charge_t >= 1.4
		var col: Color = Color(0.5, 0.8, 1.0) if spin_ready else Color(1.0, 0.78, 0.35)
		var parts: CPUParticles3D = _charge_fx.get_node("Etincelles")
		parts.color = col
		parts.emitting = _charge_t > 0.15
		var l: OmniLight3D = _charge_fx.get_node("Lueur")
		l.light_color = col
		l.light_energy = clampf(_charge_t / 0.7, 0.0, 1.0) * (1.6 if spin_ready else 1.0)
	if before < 0.7 and _charge_t >= 0.7 and main.has_method("sfx"):
		main.sfx("charge_pret", body.global_position + Vector3.UP)
	if talents.has("tournoyante") and before < 1.4 and _charge_t >= 1.4 and main.has_method("sfx"):
		main.sfx("charge_pret", body.global_position + Vector3.UP, 3.0)
	if not _lmb_down:
		_release_charge()


func _release_charge() -> void:
	if state != "charge":
		return
	if _charge_fx != null:
		_charge_fx.visible = false
		(_charge_fx.get_node("Etincelles") as CPUParticles3D).emitting = false
	if talents.has("tournoyante") and _charge_t >= 1.4 and stamina >= 2.0:
		spin_attack()
	elif _charge_t >= 0.7:
		_charged_slash()
	else:
		state = "sol"


func _charged_slash() -> void:
	_spend(2.0)
	state = "attaque"
	_heavy = "charge"
	combo_index = 2
	attack_clock = 0.0
	_face_nearest_target()
	var name: String = "v28/slash3"
	action_length = anim.get_animation(name).length * 1.1
	hits_pending = [SLASH_HIT + 0.08]
	_play(name, 0.05, 0.9, 0.0)
	if main.has_method("sfx"):
		main.sfx("coup_charge", body.global_position + Vector3.UP * 1.2)
	# V129 : un croissant d'énergie part devant la lame
	if main.get("combat_fx_v129") != null:
		var fx: Node = main.combat_fx_v129
		get_tree().create_timer(SLASH_HIT * 0.9).timeout.connect(func():
			if is_instance_valid(fx) and is_instance_valid(body):
				fx.slash_wave(body.global_position + Vector3.UP * 1.1, facing, weapon)
				if main.has_method("sfx"):
					main.sfx("onde_lame", body.global_position + Vector3.UP * 1.2))


## L'attaque tournoyante (aussi en VR : clic du stick droit) : un tour complet, deux coups.
func spin_attack() -> void:
	_spend(3.0)
	state = "attaque"
	_heavy = "tourne"
	combo_index = 1
	attack_clock = 0.0
	var name: String = "v28/slash2"
	action_length = 0.62
	hits_pending = [0.16, 0.38]
	_spin_t = 0.0
	_play(name, 0.05, 1.3, 0.0)
	if main.has_method("sfx"):
		main.sfx("tournoyante", body.global_position + Vector3.UP * 1.2)
	if main.get("combat_fx_v129") != null:
		main.combat_fx_v129.whirl(body.global_position, weapon)
	if main.combat_v28 != null:
		for k in range(0 if main.get("coups_v221") != null else 6):
			var a: float = TAU * k / 6.0
			main.combat_v28.puff(body.global_position + Vector3(cos(a), 0.9, sin(a)) * Vector3(1.4, 1.0, 1.4), Color(0.6, 0.85, 1.0))


## V63 (VR) : esquive (clic du stick gauche) : un bond court dans la direction du stick,
## invulnérable pendant un instant.
func vr_dodge() -> void:
	if main == null or not main.xr_active or stamina < 1.0 or stamina_lock:
		return
	var vb: CharacterBody3D = main.vr_body
	if vb == null or not vb.is_on_floor():
		return
	_spend(1.0)
	var stick: Vector2 = main.left_hand.get_vector2("primary")
	var fwd: Vector3 = -main.xr_camera.global_basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var right: Vector3 = main.xr_camera.global_basis.x
	right.y = 0.0
	right = right.normalized()
	var d: Vector3 = (right * stick.x + fwd * stick.y)
	if d.length() < 0.2:
		d = -fwd
	d = d.normalized()
	hurt_cooldown = maxf(hurt_cooldown, 0.45)
	var tw := create_tween()
	for k in range(6):
		tw.tween_callback(func(): main._move_xr_body_v23(d * 0.42))
		tw.tween_interval(0.03)
	if main.has_method("sfx"):
		main.sfx("esquive", vb.global_position + Vector3.UP)


## V63 (VR) : attaque tournoyante : tout autour de soi, en un geste (clic du stick droit).
func vr_spin() -> void:
	if main == null or not main.xr_active or stamina < 3.0 or stamina_lock:
		return
	_spend(3.0)
	var vb: CharacterBody3D = main.vr_body
	var dmg: int = damage_for(str(main.inventory_v28.equipped))
	if main.combat_v28 != null:
		main.combat_v28.critical = true
		main.combat_v28.strike_around(vb.global_position + Vector3.UP * 1.1, 2.6, dmg * 2)
		main.combat_v28.critical = false
		for k in range(0 if main.get("coups_v221") != null else 6):
			var a: float = TAU * k / 6.0
			main.combat_v28.puff(vb.global_position + Vector3(cos(a) * 1.4, 0.9, sin(a) * 1.4), Color(0.6, 0.85, 1.0))
	if main.has_method("sfx"):
		main.sfx("tournoyante", vb.global_position + Vector3.UP * 1.2)
	if main.get("combat_fx_v129") != null:
		main.combat_fx_v129.whirl(vb.global_position, str(main.inventory_v28.equipped))


## V63 (VR) : à chaque image : la riposte et le second souffle s'écoulent.
## V240 : et l'endurance remonte. Avant, elle ne remontait que dans le pas du héros sur PC (_regen, jamais appelé
## dans le casque) : une fois à bout de souffle en courant (ou après des coups chargés), on ne pouvait plus
## jamais courir dans le casque. Elle remonte quand on ne court pas et qu'on a les pieds au sol, au même rythme
## que sur PC.
func vr_tick(delta: float) -> void:
	_counter_t = maxf(_counter_t - delta, 0.0)
	_souffle_cd = maxf(_souffle_cd - delta, 0.0)
	_vr_charge_cd = maxf(_vr_charge_cd - delta, 0.0)
	vr_regen(delta)


func vr_regen(delta: float) -> void:
	if main == null:
		return
	var vb: Variant = main.get("vr_body")
	var au_sol: bool = vb is CharacterBody3D and (vb as CharacterBody3D).is_on_floor()
	if au_sol and not bool(main.get("course_v199")):
		stamina = minf(stamina + 0.26 * maxf(STAMINA_MAX, 10.0) * (1.0 + 0.08 * agilite) * delta, STAMINA_MAX)
	if stamina_lock and stamina >= STAMINA_MAX * 0.35:
		stamina_lock = false


## V63 (VR) : coup très rapide avec le talent Coup chargé : dégâts multipliés (une fois par
## seconde au plus). Renvoie le multiplicateur.
func vr_heavy_mult(speed: float) -> float:
	if not talents.has("coup_charge") or speed < 5.0 or _vr_charge_cd > 0.0:
		return 1.0
	_vr_charge_cd = 1.0
	return 2.5


func _face_nearest_target() -> void:
	# V144 : la cible verrouillée d'abord (si elle est à portée de quelques pas)
	var cv: Node = main.get("cibles_v144") if main != null else null
	if cv != null and bool(cv.verrou) and cv.cible != null and is_instance_valid(cv.cible):
		var ov: Vector3 = (cv.cible as Node3D).global_position - body.global_position
		ov.y = 0.0
		if ov.length() > 0.05 and ov.length() < 5.0:
			facing = ov.normalized()
			return
	var best: Node3D = null
	var best_d: float = 2.8
	for t in get_tree().get_nodes_in_group("cibles_v28"):
		var n3: Node3D = t as Node3D
		var off: Vector3 = n3.global_position - body.global_position
		off.y = 0.0
		var d: float = off.length()
		if d < best_d and (facing.dot(off.normalized()) > 0.2 or d < 1.2):
			best_d = d
			best = n3
	if best != null:
		var off2: Vector3 = best.global_position - body.global_position
		off2.y = 0.0
		if off2.length() > 0.05:
			facing = off2.normalized()


## Arme tenue en main (identifiant d'objet, dégâts, maillage à afficher).
func equip(item_id: String, damage: int, model: Node3D) -> void:
	weapon = item_id
	weapon_damage = damage
	if sword_holder != null:
		sword_holder.queue_free()
		sword_holder = null
	if item_id == "" or model == null or skel == null:
		return
	var att := BoneAttachment3D.new()
	att.name = "Arme_main_v28"
	att.bone_name = "RightHand"
	skel.add_child(att)
	# Os de la main : Y vers les doigts. La poignée traverse le poing, la lame part vers l'avant.
	var hold := Node3D.new()
	hold.position = Vector3(0, 8.5, 2.5)
	hold.rotation_degrees = Vector3(90, 0, 0)
	hold.scale = Vector3.ONE * 100.0      # le squelette est en centimètres
	att.add_child(hold)
	hold.add_child(model)
	sword_holder = att


# =================================================================== actions simples

## V32 : poses de pêche pilotées par fishing_v32.gd (état « peche » : immobile).
func fishing_pose(name: String, blend: float = 0.12) -> void:
	if name == "":
		if state == "peche":
			state = "sol"
		return
	state = "peche"
	_play("v28/" + name, blend, 1.0, 0.0 if name in ["peche_armer", "peche_lancer"] else -1.0)


## V66 : boire (la boisson en main le temps de la gorgée ; l'arme se range un instant).
func play_drink(prop: Node3D) -> bool:
	if state != "sol" or anim == null or skel == null or not anim.has_animation("v28/boire"):
		return false
	play_action("boire")
	if _drink_att != null and is_instance_valid(_drink_att):
		_drink_att.queue_free()
	if prop != null:
		var att := BoneAttachment3D.new()
		att.name = "Boisson_main_v66"
		att.bone_name = "RightHand"
		skel.add_child(att)
		var hold := Node3D.new()
		# la chope entre la main et la bouche, penchée vers le visage (repère de l'os de la main)
		hold.basis = Basis(Quaternion(Vector3.UP, Vector3(0.41, 0.02, -0.91).normalized()))
		hold.position = Vector3(2.2, 2.7, -0.4)
		hold.scale = Vector3.ONE * 100.0      # le squelette est en centimètres
		att.add_child(hold)
		hold.add_child(prop)
		_drink_att = att
	if sword_holder != null:
		sword_holder.visible = false
	get_tree().create_timer(action_length).timeout.connect(func():
		if _drink_att != null and is_instance_valid(_drink_att):
			_drink_att.queue_free()
		_drink_att = null
		if sword_holder != null and is_instance_valid(sword_holder):
			sword_holder.visible = true)
	return true


## V66 : un hoquet (seulement debout et sans rien faire d'autre).
func hiccup() -> void:
	if state == "sol" and anim != null and anim.has_animation("v28/hoquet") and body.is_on_floor() and current_anim == "v28/idle":
		_play("v28/hoquet", 0.05, 1.0, 0.0)


func play_action(name: String, look_at_point: Variant = null) -> void:
	if state != "sol" or anim == null:
		return
	if look_at_point is Vector3:
		var off: Vector3 = (look_at_point as Vector3) - body.global_position
		off.y = 0.0
		if off.length() > 0.05:
			facing = off.normalized()
	state = "action"
	action_time = 0.0
	action_length = anim.get_animation("v28/" + name).length
	_play("v28/" + name, 0.1, 1.0, 0.0)


# =================================================================== bateau (V29)

## Le héros assis dans la barque : il suit le banc (tangage et roulis compris).
func ride(seat: Transform3D) -> void:
	state = "bateau"
	if current_anim != "v28/sit":
		_play("v28/sit", 0.25)
	if hero != null:
		hero.global_transform = Transform3D(seat.basis * Basis(Vector3.UP, PI), seat.origin - seat.basis.y * 0.37)
	facing = -seat.basis.z
	facing.y = 0.0
	facing = facing.normalized()
	update_hud()
	_update_camera()


func leave_ride() -> void:
	state = "sol"
	if hero != null:
		hero.rotation = Vector3(0, hero.rotation.y, 0)
	_play("v28/idle", 0.2)


# =================================================================== vie et endurance

func _spend(amount: float) -> void:
	stamina = maxf(stamina - amount, 0.0)
	if stamina <= 0.0:
		stamina_lock = true


func _regen(delta: float) -> void:
	var resting: bool = state in ["sol", "action"] and body.is_on_floor() and not (Input.is_key_pressed(KEY_SHIFT) and _axis().length() > 0.1)
	if resting:
		# V123 : la recharge suit l'endurance maximale (une jauge vide se remplit toujours en ~4 s)
		stamina = minf(stamina + 0.26 * maxf(STAMINA_MAX, 10.0) * (1.0 + 0.08 * agilite) * delta, STAMINA_MAX)
	if stamina_lock and stamina >= STAMINA_MAX * 0.35:
		stamina_lock = false


func heal(amount: int) -> bool:
	if hp >= HP_MAX:
		return false
	hp = mini(hp + amount, HP_MAX)
	health_changed.emit(hp, HP_MAX)
	return true


func hurt(amount: int, from_pos: Vector3) -> void:
	if state == "ko" or hurt_cooldown > 0.0:
		return
	# V78 : le mode testeur (F8) : invincible
	var tst: Variant = main.get("testeur_v78")
	if tst != null and bool(tst.invincible):
		return
	var me: Vector3 = _me()
	# V63 : la roulade d'esquive : les coups passent à travers
	if state == "roulade" and talents.has("roulade_esquive") and action_time < ROLL_TIME * 0.8:
		hurt_cooldown = 0.25
		if main.combat_v28 != null:
			main.combat_v28.float_text(me + Vector3.UP * 2.0, "Esquive !", Color(0.75, 0.95, 1.0))
		if main.has_method("sfx"):
			main.sfx("esquive", me + Vector3.UP)
		return
	var parried: bool = false
	if blocking and from_pos != Vector3.ZERO and facing.dot((from_pos - me).normalized()) > 0.3:
		# V63 : la parade parfaite : la garde levée au dernier moment
		if talents.has("parade_parfaite") and block_t < 0.3:
			_perfect_parry(from_pos)
			return
		amount = int(amount * 0.5)
		_spend(1.5)
		parried = true
	# V63 : l'armure amortit (une chance sur…), la Peau de pierre retire un demi-cœur aux gros coups
	if amount > 0 and armor_chance > 0.0 and randf() < armor_chance:
		amount -= 1
	if amount >= 2 and talents.has("peau_de_pierre"):
		amount -= 1
	if amount <= 0:
		hurt_cooldown = 0.5
		if main.has_method("sfx"):
			main.sfx("parade" if parried else "armure_bloque", me + Vector3.UP * 1.2)
		if main.combat_v28 != null and not parried:
			main.combat_v28.float_text(me + Vector3.UP * 2.0, "L'armure tient !", Color(0.85, 0.9, 1.0))
		return
	if main.has_method("sfx"):
		main.sfx("parade" if parried else "joueur_blesse", me + Vector3.UP * 1.2)
	hurt_cooldown = 0.6
	# V63 : le second souffle
	if hp - amount <= 0 and talents.has("second_souffle") and _souffle_cd <= 0.0 and hp > 1:
		_souffle_cd = 600.0
		amount = hp - 1
		if main.combat_v28 != null:
			main.combat_v28.float_text(me + Vector3.UP * 2.2, "Second souffle !", Color(1.0, 0.85, 0.5))
	hp = maxi(hp - amount, 0)
	health_changed.emit(hp, HP_MAX)
	if state == "charge" and _charge_fx != null:
		_charge_fx.visible = false
	_heavy = ""
	if hp <= 0:
		state = "ko"
		ko_time = 0.0
		_play("Knock_Down", 0.1)
	elif state in ["sol", "attaque", "charge"]:
		state = "action"
		action_time = 0.0
		action_length = 0.4
		_play("v28/hurt", 0.05, 1.0, 0.0)


## V63 : où est le joueur (le corps VR en VR, le héros au PC).
func _me() -> Vector3:
	if main != null and main.xr_active and main.get("vr_body") != null and main.vr_body != null:
		return main.vr_body.global_position
	return body.global_position


## V63 : parade parfaite : aucun dégât, l'ennemi le plus proche du coup est sonné, la
## riposte frappe double.
func _perfect_parry(from_pos: Vector3) -> void:
	hurt_cooldown = 0.45
	_counter_t = 1.4
	var me: Vector3 = _me()
	if main.has_method("sfx"):
		main.sfx("parade_parfaite", me + Vector3.UP * 1.2)
	if main.combat_v28 != null:
		main.combat_v28.float_text(me + Vector3.UP * 2.1, "Parade parfaite !", Color(1.0, 0.95, 0.55))
		main.combat_v28.puff(me + Vector3.UP * 1.1 + facing * 0.6, Color(1.0, 0.95, 0.7))
	var best: Node = null
	var best_d: float = 3.5
	for m in get_tree().get_nodes_in_group("monstres_v36"):
		var n3: Node3D = m as Node3D
		if n3 == null or not is_instance_valid(n3) or str(n3.get("state")) == "mort":
			continue
		var d: float = n3.global_position.distance_to(from_pos)
		if d < best_d:
			best_d = d
			best = n3
	if best != null:
		if best.has_method("stun"):
			best.stun(1.6)
		else:
			best.set("state", "recul")
			best.set("timer", 1.4)
		var away: Vector3 = (best as Node3D).global_position - me
		away.y = 0.0
		if away.length() > 0.01 and best.get("_knock") != null:
			best.set("_knock", away.normalized() * 4.0)


func _ko_tick(delta: float) -> void:
	ko_time += delta
	main._move_player(root, Vector3.ZERO)
	if ko_time > 3.0:
		hp = HP_MAX
		stamina = STAMINA_MAX
		state = "sol"
		health_changed.emit(hp, HP_MAX)
		fainted.emit()


## V56 : nombre de cœurs (demi-cœurs) ; on refait la rangée de cœurs du haut de l'écran.
func set_max_hearts(hp_max: int) -> void:
	var gained: int = hp_max - HP_MAX
	HP_MAX = hp_max
	HEARTS = hp_max / 2
	if gained > 0:
		hp = mini(hp + gained, HP_MAX)
	hp = mini(hp, HP_MAX)
	if _hud_box != null:
		for h in _hearts:
			(h as Node).queue_free()
		_hearts.clear()
		_hud_box.offset_left = -20.0 - HEARTS * 42.0
		for i in range(HEARTS):
			var heart := TextureRect.new()
			heart.custom_minimum_size = Vector2(40, 40)
			heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			_hud_box.add_child(heart)
			_hearts.append(heart)
	health_changed.emit(hp, HP_MAX)


func set_health(value: int) -> void:
	hp = clampi(value, 1, HP_MAX)
	health_changed.emit(hp, HP_MAX)


# =================================================================== affichage

var _hearts: Array = []
var _ring: Control
var _hud_box: Control


## Cœurs en haut à droite, roue d'endurance à côté du personnage (seulement quand elle baisse).
func make_hud(hud: CanvasLayer) -> void:
	var box := HBoxContainer.new()
	box.name = "Coeurs_v28"
	box.add_theme_constant_override("separation", 2)
	box.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	box.offset_left = -20.0 - HEARTS * 42.0
	box.offset_right = -20.0
	box.offset_top = 16.0
	box.offset_bottom = 56.0
	hud.add_child(box)
	for i in range(HEARTS):
		var heart := TextureRect.new()
		heart.custom_minimum_size = Vector2(40, 40)
		heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		box.add_child(heart)
		_hearts.append(heart)
	_hud_box = box
	_ring = Control.new()
	_ring.name = "Endurance_v28"
	_ring.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_ring.offset_left = 90.0
	_ring.offset_top = -110.0
	_ring.offset_right = 150.0
	_ring.offset_bottom = -50.0
	_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ring.draw.connect(_draw_ring)
	hud.add_child(_ring)
	health_changed.connect(func(_a: int, _b: int): _refresh_hearts())
	_refresh_hearts()


func _refresh_hearts() -> void:
	var full: Texture2D = load("res://assets/textures/items/coeur_plein.png") if ResourceLoader.exists("res://assets/textures/items/coeur_plein.png") else null
	var half: Texture2D = load("res://assets/textures/items/coeur_moitie.png") if ResourceLoader.exists("res://assets/textures/items/coeur_moitie.png") else null
	var empty: Texture2D = load("res://assets/textures/items/coeur_vide.png") if ResourceLoader.exists("res://assets/textures/items/coeur_vide.png") else null
	for i in range(_hearts.size()):
		var left: int = hp - i * 2
		(_hearts[i] as TextureRect).texture = full if left >= 2 else (half if left == 1 else empty)


func _draw_ring() -> void:
	if stamina >= STAMINA_MAX - 0.01:
		return
	var c := Vector2(30, 30)
	var ratio: float = stamina / STAMINA_MAX
	_ring.draw_arc(c, 22.0, 0.0, TAU, 48, Color(0, 0, 0, 0.45), 9.0, true)
	var col := Color(0.95, 0.35, 0.25) if stamina_lock else Color(0.45, 0.95, 0.45)
	_ring.draw_arc(c, 22.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 48, col, 7.0, true)


func update_hud() -> void:
	var show: bool = main != null and main.game_started and not main.xr_active
	if _hud_box != null:
		_hud_box.visible = show
	if _ring != null:
		_ring.visible = show
		_ring.queue_redraw()

func _update_visual(delta: float) -> void:
	if hero == null:
		return
	if state == "nage" and main.get("mer_v55") != null and main.mer_v55 != null:
		main.mer_v55.swim_visual(self, delta)
		return
	hero.position = root.position + Vector3.UP * (main.hero_mesh_floor_offset_v11 - sink)
	var target_yaw: float = atan2(facing.x, facing.z)
	var k: float = 1.0 if state in ["escalade", "hisser"] else clampf(delta * 14.0, 0.0, 1.0)
	# V63 : l'attaque tournoyante : un tour complet sur soi-même
	if _spin_t >= 0.0:
		_spin_t += delta
		if _spin_t >= 0.5 or state != "attaque":
			_spin_t = -1.0
		else:
			hero.rotation.y = target_yaw + TAU * smoothstep(0.0, 0.5, _spin_t)
			return
	hero.rotation.y = lerp_angle(hero.rotation.y, target_yaw, k)


func _in_house() -> bool:
	var mv: Node = main.get("maisons_v81") if main != null else null
	return mv != null and bool(mv.get("inside"))


## V126 : la longueur libre (sans mur) entre deux points, pour la caméra
func _free_len_v126(space: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3) -> float:
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1 | 256, [body.get_rid()]))
	return a.distance_to(b) if hit.is_empty() else a.distance_to(hit.position)


## Caméra à l'épaule qui ne traverse plus les murs (intérieurs des maisons).
func _update_camera() -> void:
	if camera == null or not camera.current:
		return
	var pivot: Vector3 = root.global_position + Vector3.UP * 1.5
	# V123 : la hauteur du regard (clic droit + souris haut/bas) : la caméra tourne autour du héros,
	# de presque à ras du sol (on lève les yeux vers le ciel) jusqu'à une vue plongeante.
	var e0: float = atan2(2.5, 5.0)
	var pk: float = cam_pitch if talking_free() else 0.0
	var e: float = e0 + (pk * 0.6 if pk > 0.0 else pk * (e0 - 0.09))
	# V131 : en levant franchement les yeux, la caméra se rapproche un peu du héros
	var dk: float = cam_distance * (1.0 - 0.22 * maxf(-pk, 0.0) * maxf(-pk, 0.0))
	var wanted: Vector3 = root.global_transform * (Vector3(0, sin(e), cos(e)) * 5.59 * dk + Vector3(0, 1.5 * (1.0 - dk), 0))
	# V31 : pendant un dialogue, plan de côté qui montre les deux personnages.
	var npc: Node3D = main.talking_npc_v31 if main.get("talking_npc_v31") != null else null
	var alt_wanted := Vector3.ZERO
	if npc != null:
		var to_npc: Vector3 = npc.global_position - root.global_position
		to_npc.y = 0.0
		var dist: float = maxf(to_npc.length(), 0.5)
		var fwd: Vector3 = to_npc / dist
		var side: Vector3 = fwd.cross(Vector3.UP)
		var mid: Vector3 = root.global_position + to_npc * 0.5 + Vector3.UP * 1.45
		pivot = mid
		wanted = mid + side * (2.6 + dist * 0.4) - fwd * 1.2 + Vector3.UP * 0.35
		alt_wanted = mid - side * (2.6 + dist * 0.4) - fwd * 1.2 + Vector3.UP * 0.35
	var space := body.get_world_3d().direct_space_state
	if npc != null:
		# V126 : un mur, un bastingage ou un mât de ce côté-là ? On filme de l'autre côté, et on
		# garde le côté le plus dégagé (avant : la caméra se collait à l'obstacle et plongeait).
		# (le côté est choisi une fois par conversation : la caméra ne saute pas d'un côté à l'autre)
		if npc != _dlg_npc_v126:
			_dlg_npc_v126 = npc
			_dlg_alt_v126 = _free_len_v126(space, pivot, alt_wanted) > _free_len_v126(space, pivot, wanted) + 0.3
		if _dlg_alt_v126:
			wanted = alt_wanted
	else:
		_dlg_npc_v126 = null
	# V77 : sous un plafond bas (une pièce), la caméra se rapproche et monte au-dessus de
	# l'épaule : elle tient dans la pièce au lieu de s'écraser contre un mur.
	if npc == null:
		var up_q := PhysicsRayQueryParameters3D.create(pivot, pivot + Vector3.UP * 3.0, 1 | 256, [body.get_rid()])
		var indoor: bool = not space.intersect_ray(up_q).is_empty()
		_indoor_k = move_toward(_indoor_k, 1.0 if indoor else 0.0, get_physics_process_delta_time() * 2.5)
		if _indoor_k > 0.0:
			var wanted_in: Vector3 = root.global_transform * Vector3(0, 2.0, 1.9)
			# V84 : dans les maisons, plus haut, plus loin et un peu sur le côté : la tête du
			# héros ne cache plus la pièce
			if _in_house():
				wanted_in = root.global_transform * Vector3(0.5, 2.5, 2.55)
			wanted = wanted.lerp(wanted_in, smoothstep(0.0, 1.0, _indoor_k))
	# V53 : calque 9 (256) = toits et auvents qui arrêtent la caméra sans gêner le joueur.
	var q := PhysicsRayQueryParameters3D.create(pivot, wanted, 1 | 256, [body.get_rid()])
	var hit := space.intersect_ray(q)
	var place: Vector3 = wanted
	if not hit.is_empty():
		place = hit.position + (pivot - hit.position).normalized() * 0.35
		# trop près du héros (dos au mur) : la caméra monte au-dessus de sa tête, sous le plafond
		var d: float = place.distance_to(pivot)
		# V84 : dans une maison (pièce étroite), la caméra monte plus tôt et plus haut : elle
		# regarde par-dessus le héros au lieu de se coller à son dos
		var near_d: float = 1.7 if _in_house() else 0.9
		if d < near_d:
			var lift: float = (near_d - d) * (1.1 if _in_house() else 0.7)
			var up_room := space.intersect_ray(PhysicsRayQueryParameters3D.create(place, place + Vector3.UP * (lift + 0.3), 1 | 256, [body.get_rid()]))
			if not up_room.is_empty():
				lift = maxf(0.0, (up_room.position as Vector3).y - place.y - 0.3)
			place += Vector3.UP * lift
	camera.global_position = place
	var look: Vector3 = root.global_position + Vector3.UP * 1.2
	# V123 : regard levé : on vise au-dessus du héros
	# V131 : jusqu'à ~75° vers le ciel (on voit les étoiles, les îles flottantes, l'aigle)
	if pk < 0.0:
		var hd: float = Vector2(place.x - look.x, place.z - look.z).length()
		look += Vector3.UP * (-pk) * maxf(hd, 1.5) * (1.25 + 2.3 * pk * pk) * (1.0 - 0.6 * _indoor_k)
	if npc == null and _indoor_k > 0.0 and _in_house():
		# V84 : on regarde la pièce devant le héros, pas l'arrière de sa tête
		var ahead: Vector3 = -root.global_basis.z
		ahead.y = 0.0
		if ahead.length() > 0.01:
			var look_in: Vector3 = root.global_position + Vector3.UP * 0.95 + ahead.normalized() * 1.6
			look = look.lerp(look_in, smoothstep(0.0, 1.0, _indoor_k))
	if npc != null:
		# La fenêtre de dialogue couvre le bas de l'écran : on vise un peu plus bas.
		look = pivot + Vector3.DOWN * 0.55
	if place.distance_to(look) > 0.1:
		camera.look_at(look, Vector3.UP)
		# V66 : un verre de trop : l'horizon tangue
		if tipsy > 0.01:
			var tt: float = Time.get_ticks_msec() * 0.001
			camera.rotate_object_local(Vector3(0, 0, 1), (sin(tt * 0.9) * 0.07 + sin(tt * 2.3) * 0.02) * tipsy)
