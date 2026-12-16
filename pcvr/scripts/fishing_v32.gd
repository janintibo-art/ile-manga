extends Node3D
## V32 : le mode pêche.
## Canne en main (donnée par Barnabé), face à l'eau :
##  1. MAINTENIR le clic (gâchette en VR) pour armer : plus on attend, plus on lance loin ;
##     RELÂCHER pour lancer. Le flotteur doit tomber dans l'eau (au moins 35 cm de fond).
##  2. ATTENDRE : le flotteur frétille parfois (touches légères)… puis plonge : ÇA MORD !
##  3. CLIQUER tout de suite pour ferrer (moins d'une seconde).
##  4. COMBAT : maintenir le clic pour mouliner. La tension monte quand on mouline et quand le
##     poisson tire ; la garder dans la zone verte. Trop tendue : la ligne casse. Trop molle
##     trop longtemps : le poisson se décroche. La jauge de prise pleine : poisson attrapé !
## Les espèces dépendent de l'endroit : côte du village, baie de la jungle, eau profonde.
## V274 : le matériel compte (planete_v268/peche_marea.gd) : la canne en main (portée, sensibilité,
## solidité), le meilleur moulinet du sac, les fils du sac, l'appât ou le leurre accroché (dans le sac :
## « Accrocher »). Sur Maréa, ses espèces : selon la zone (lagune, récif, tombant, large, le froid du Nord),
## l'heure, la marée (montante : ça mord plus vite) et l'appât. Un appât s'use à chaque touche ; un leurre se
## perd si la ligne casse. Le carnet de pêche (le carnet de voyage, onglet Pêche) : chaque espèce, son record.
## V275 : la pêche en bateau. À l'ancre (au large : E), on lance comme du quai ; en avançant doucement avec un leurre,
## c'est la traîne : un clic laisse filer le leurre derrière le bateau ; ça mord, on ferre, les gaz se coupent et un
## gros poisson tire le bateau. Sur Maréa, les chasses du large (des oiseaux qui plongent sur un banc,
## planete_v268/chasses.gd) : ça mord bien plus vite, et ce sont les chasseurs du large qui mordent.

signal caught(item_id: String, kg: float)
## V277 : une prise et sa manière (« ligne », « traine », « harpon ») : les concours de Grand-Ponton l'écoutent.
signal prise(item_id: String, kg: float, mode: String)

const Peche = preload("res://scripts/planete_v268/peche_marea.gd")

const WATER: float = -0.42
const MIN_DEPTH: float = 0.35
const CAST_MIN: float = 4.0
const CAST_MAX: float = 16.0
const BITE_WINDOW: float = 0.9

## poids (kg), force (0..1 : difficulté du combat), présence selon la zone.
const FISH := {
	"sardine": {"poids": [0.08, 0.25], "force": 0.22, "zones": {"village": 5.0, "jungle": 4.0, "profond": 1.5}},
	"maquereau": {"poids": [0.3, 1.0], "force": 0.38, "zones": {"village": 3.0, "jungle": 2.5, "profond": 2.5}},
	"dorade": {"poids": [0.4, 2.2], "force": 0.52, "zones": {"village": 1.6, "jungle": 1.3, "profond": 2.0}},
	"bar": {"poids": [0.6, 3.0], "force": 0.58, "zones": {"village": 1.2, "jungle": 0.6, "profond": 1.8}},
	"poisson_perroquet": {"poids": [0.6, 2.5], "force": 0.55, "zones": {"jungle": 1.5}},
	"merou": {"poids": [3.0, 14.0], "force": 0.82, "zones": {"profond": 0.8}},
	"poisson_lune": {"poids": [8.0, 20.0], "force": 0.93, "zones": {"profond": 0.06, "jungle": 0.03, "village": 0.02}},
	"vieille_botte": {"poids": [0.6, 1.2], "force": 0.08, "zones": {"village": 0.6, "jungle": 0.6, "profond": 0.3}},
}

var main: Node
var state: String = "repos"            # repos, charge, vol, attente, touche, combat
var power: float = 0.0
var held: bool = false                  # clic (ou gâchette) maintenu
var cast_origin: Vector3
var target: Vector3
var fly_from: Vector3
var fly_t: float = 0.0
var wait_clock: float = 0.0
var nibble_clock: float = 0.0
var dip: float = 0.0
var fish_id: String = ""
var fish_kg: float = 0.0
var force: float = 0.0
var tension: float = 0.3
var progress: float = 0.0
var slack: float = 0.0
var pull: float = 0.0
var pull_clock: float = 0.0
var zone: String = "village"
var stats := {"total": 0, "especes": {}, "record_id": "", "record_kg": 0.0, "records": {}, "traine": 0, "harpon": 0}
var appat: String = ""                 # V274 : l'appât ou le leurre accroché (« » : rien)
var marea_ici: Array = []              # V274 : sur Maréa, où est le flotteur : [zone, froid, village, profondeur]
var _canne: Dictionary = {}            # V274 : la canne en main (peche_marea.CANNES)
var _materiel: Dictionary = {}         # V274 : ce qu'apportent le moulinet et les fils, au lancer
var en_traine: bool = false            # V275 : la ligne file derrière le bateau (états « traine », « touche », « combat »)
var chasse_ici: bool = false           # V275 : le poisson qui mord était dans une chasse
var _traine_long: float = 0.0
var _traine_lent: float = 0.0
var _traine_dit: float = 0.0
var _clock: float = 0.0
var _bobber: Node3D
var _line: MeshInstance3D
var _line_mesh: ImmediateMesh
var _trophy: Node3D
var _trophy_clock: float = 0.0
var _rng := RandomNumberGenerator.new()
# Affichage PC
var _layer: CanvasLayer
var _status: Label
var _power_bar: ColorRect
var _power_fill: ColorRect
var _fight: Control
var _tension_mark: ColorRect
var _progress_fill: ColorRect
# Affichage VR
var _vr_label: Label3D


var _reel_clock: float = 0.0

func setup(main_node: Node) -> void:
	main = main_node
	_rng.randomize()
	_make_bobber()
	_line_mesh = ImmediateMesh.new()
	_line = MeshInstance3D.new()
	_line.name = "Ligne_v32"
	_line.mesh = _line_mesh
	var lm := StandardMaterial3D.new()
	lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lm.albedo_color = Color(0.92, 0.92, 0.88, 0.85)
	lm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lm.cull_mode = BaseMaterial3D.CULL_DISABLED
	_line.material_override = lm
	_line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_line)
	# V274 : « Accrocher » un appât ou un leurre, depuis le sac
	if main.inventory_v28 != null and "use_bait" in main.inventory_v28:
		main.inventory_v28.use_bait = choisir_appat
	if main.xr_active:
		_vr_label = Label3D.new()
		_vr_label.font_size = 34
		_vr_label.pixel_size = 0.0012
		_vr_label.outline_size = 10
		_vr_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_vr_label.no_depth_test = true
		_vr_label.position = Vector3(0, 0.16, -0.1)
		_vr_label.visible = false
		main.right_hand.add_child(_vr_label)
	else:
		_build_ui()


# =================================================================== objets

func _make_bobber() -> void:
	_bobber = Node3D.new()
	_bobber.name = "Flotteur_v32"
	_bobber.visible = false
	add_child(_bobber)
	var top := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.06
	s.height = 0.12
	top.mesh = s
	var white := StandardMaterial3D.new()
	white.albedo_color = Color(0.95, 0.95, 0.92)
	white.emission_enabled = true
	white.emission = Color(0.95, 0.95, 0.9)
	white.emission_energy_multiplier = 0.25
	top.material_override = white
	top.position.y = 0.02
	top.scale = Vector3(1, 0.8, 1)
	_bobber.add_child(top)
	var bottom := MeshInstance3D.new()
	bottom.mesh = s
	var red := StandardMaterial3D.new()
	red.albedo_color = Color(0.85, 0.12, 0.08)
	red.emission_enabled = true
	red.emission = Color(0.85, 0.12, 0.08)
	red.emission_energy_multiplier = 0.3
	bottom.material_override = red
	bottom.position.y = -0.015
	bottom.scale = Vector3(1, 0.7, 1)
	_bobber.add_child(bottom)
	var stick := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.006
	c.bottom_radius = 0.006
	c.height = 0.08
	stick.mesh = c
	stick.material_override = red
	stick.position.y = 0.1
	_bobber.add_child(stick)


func _build_ui() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 9
	_layer.visible = false
	add_child(_layer)
	_status = Label.new()
	_status.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_status.offset_top = -215
	_status.offset_bottom = -185
	_status.offset_left = -400
	_status.offset_right = 400
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.add_theme_font_size_override("font_size", 22)
	_status.add_theme_color_override("font_outline_color", Color.BLACK)
	_status.add_theme_constant_override("outline_size", 6)
	_layer.add_child(_status)
	_power_bar = _bar(Vector2(-160, -150), Vector2(320, 16), Color(0, 0, 0, 0.55))
	_power_fill = ColorRect.new()
	_power_fill.color = Color(0.98, 0.76, 0.32)
	_power_fill.size = Vector2(0, 16)
	_power_bar.add_child(_power_fill)
	_fight = Control.new()
	_fight.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_layer.add_child(_fight)
	var tension_bg := _bar(Vector2(-200, -150), Vector2(400, 22), Color(0.75, 0.2, 0.15, 0.85), _fight)
	var green := ColorRect.new()
	green.color = Color(0.25, 0.75, 0.3, 0.9)
	green.position = Vector2(400 * 0.2, 0)
	green.size = Vector2(400 * 0.55, 22)
	tension_bg.add_child(green)
	var amber := ColorRect.new()
	amber.color = Color(0.95, 0.7, 0.2, 0.9)
	amber.position = Vector2(400 * 0.75, 0)
	amber.size = Vector2(400 * 0.13, 22)
	tension_bg.add_child(amber)
	_tension_mark = ColorRect.new()
	_tension_mark.color = Color(1, 1, 1)
	_tension_mark.size = Vector2(6, 30)
	_tension_mark.position = Vector2(0, -4)
	tension_bg.add_child(_tension_mark)
	var tl := Label.new()
	tl.text = "Tension de la ligne"
	tl.position = Vector2(0, -24)
	tl.add_theme_font_size_override("font_size", 14)
	tension_bg.add_child(tl)
	var prog_bg := _bar(Vector2(-200, -112), Vector2(400, 12), Color(0, 0, 0, 0.55), _fight)
	_progress_fill = ColorRect.new()
	_progress_fill.color = Color(0.45, 0.8, 1.0)
	_progress_fill.size = Vector2(0, 12)
	prog_bg.add_child(_progress_fill)


func _bar(pos: Vector2, size: Vector2, col: Color, parent: Control = null) -> ColorRect:
	var r := ColorRect.new()
	r.color = col
	r.position = pos
	r.size = size
	if parent == null:
		var holder := Control.new()
		holder.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
		_layer.add_child(holder)
		holder.add_child(r)
	else:
		parent.add_child(r)
	return r


# =================================================================== état du joueur

func rod_in_hand() -> bool:
	if main.inventory_v28 == null or str(main.inventory_v28.equipped) == "":
		return false
	return str((main.inventory_v28.ITEMS.get(str(main.inventory_v28.equipped), {}) as Dictionary).get("kind", "")) == "canne"


## V274 : sur Maréa ?
func sur_marea() -> bool:
	var pl: Node = main.get("planete_v222")
	return pl != null and str(pl.get("lieu")) == "eau" and pl.get("eau") != null


## V275 : à bord du bateau (à la barre) ?
func _bateau() -> Node:
	return main.get("boat_v29") if main != null else null


func a_bord() -> bool:
	var b: Node = _bateau()
	return b != null and bool(b.driving)


func _a_l_ancre() -> bool:
	var b: Node = _bateau()
	return a_bord() and bool(b.get("ancre"))


## La bonne allure pour la traîne (ni arrêté, ni trop vite).
func allure_traine() -> bool:
	if not a_bord():
		return false
	var v: float = absf(float(_bateau().speed))
	return v >= Peche.TRAINE_MIN and v <= Peche.TRAINE_MAX


## V275 (casque, à la barre) : la gâchette sert-elle à pêcher ? (sinon : débarquer, l'ancre, la couchette)
func gachette_a_bord() -> bool:
	if not a_bord() or not rod_in_hand():
		return false
	return state != "repos" or _a_l_ancre() or allure_traine()


## V275 : les chasses de Maréa (rien ailleurs).
func _chasses() -> Node:
	if not sur_marea():
		return null
	return main.planete_v222.eau.get("chasses")


## V275 : dans une chasse, la touche vient bien plus vite.
func _mult_chasse(p: Vector3) -> float:
	var c: Node = _chasses()
	return 3.0 if c != null and c.dans(p) else 1.0


## V274 : accrocher (ou décrocher) un appât, un leurre. Rend vrai (le sac n'a rien d'autre à faire).
func choisir_appat(id: String) -> bool:
	if appat == id:
		appat = ""
		_say("Tu décroches %s." % str(main.inventory_v28.ITEMS[id]["art"]), 2.5)
		main.inventory_v28.notify.emit("%s décroché(e)." % str(main.inventory_v28.ITEMS[id]["name"]))
	else:
		appat = id
		main.inventory_v28.notify.emit("%s accroché(e) à l'hameçon." % str(main.inventory_v28.ITEMS[id]["name"]))
	if main.has_method("sfx"):
		main.sfx("equiper", _player_pos() + Vector3.UP * 1.2)
	return true


## V274 : l'appât accroché est-il encore dans le sac ? (sinon on le décroche)
func _appat_ok() -> void:
	if appat != "" and int(main.inventory_v28.count(appat)) <= 0:
		appat = ""


func _can_fish() -> bool:
	if not main.game_started or not rod_in_hand():
		return false
	if main.game_menu != null and main.game_menu.opened:
		return false
	if main.inventory_v28.opened or (main.dialogue_v31 != null and main.dialogue_v31.opened):
		return false
	# (V275 : à bord, on pêche : à l'ancre, ou à la traîne — press() décide)
	# V55 : pas de pêche en nageant
	var sea: Node = main.get("mer_v55")
	if sea != null and bool(sea.swimming):
		return false
	# V54 : pas de pêche à 150 m au-dessus de l'océan (ni sur le dos de Ventaile)
	var sky: Node = main.get("ciel_v54")
	if sky != null and (bool(sky.riding) or sky.on_sky(_player_pos())):
		return false
	var ae: Node = main.get("aeronef_v76")
	if ae != null and bool(ae.riding):
		return false
	if not main.xr_active and main.hero_v28 != null and not main.hero_v28.state in ["sol", "peche"] and not (a_bord() and str(main.hero_v28.state) == "bateau"):
		return false
	return true


## Un menu, l'inventaire, un dialogue ou le bateau interrompent la pêche.
func _busy() -> bool:
	if main.game_menu != null and main.game_menu.opened:
		return true
	if main.inventory_v28.opened or (main.dialogue_v31 != null and main.dialogue_v31.opened):
		return true
	# V275 : à bord, on pêche à l'ancre ou à la traîne ; l'ancre levée, la ligne lancée remonte
	if a_bord():
		return not (en_traine or _a_l_ancre())
	return false


func _player_pos() -> Vector3:
	return main.xr_camera.global_position if main.xr_active else main.pc_root.global_position


func _aim() -> Vector3:
	var f: Vector3
	if main.xr_active:
		f = -main.right_hand.global_basis.z
	elif a_bord() and get_viewport().get_camera_3d() != null:
		# V275 : assis à la barre, on lance là où l'on regarde
		f = -get_viewport().get_camera_3d().global_basis.z
	else:
		f = main.hero_v28.facing
	f.y = 0.0
	return f.normalized() if f.length() > 0.01 else Vector3.FORWARD


func _rod_tip() -> Vector3:
	var holder: Node = null
	if main.xr_active:
		holder = main.right_hand.get_node_or_null("Arme_VR_v28")
	elif main.hero_v28 != null:
		holder = main.hero_v28.sword_holder
	if holder != null:
		var tip: Node3D = holder.find_child("Pointe", true, false) as Node3D
		if tip != null:
			return tip.global_position
	return _player_pos() + Vector3.UP * 2.0 + _aim() * 1.2


func _depth_at(p: Vector3) -> float:
	return WATER - main._height_at(p.x, p.z)


func _zone_at(p: Vector3) -> String:
	if _depth_at(p) > 2.2:
		return "profond"
	if main.jungle_v29 != null and main.jungle_v29.contains(p.x, p.z) and Vector2(p.x, p.z).length() > 120.0:
		return "jungle"
	return "village"


# =================================================================== entrées

func _unhandled_input(event: InputEvent) -> void:
	if main == null or main.xr_active:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not _can_fish() and state == "repos":
			return
		# V275 : à la barre, le clic ne pêche qu'avec la canne en main
		if a_bord() and not rod_in_hand():
			return
		press(event.pressed)


## Clic (PC) ou gâchette (VR) : appui / relâchement.
func press(down: bool) -> void:
	if down == held:
		return
	held = down
	if down:
		match state:
			"repos":
				if _can_fish():
					if a_bord() and not _a_l_ancre():
						_demarrer_traine()
					else:
						state = "charge"
						power = 0.0
						_pose("peche_armer")
			"attente":
				_reel_in("Tu remontes la ligne.")
			"traine":
				_reel_in("Tu remontes la ligne de traîne.")
			"touche":
				_hook()
	else:
		if state == "charge":
			_cast()


func vr_tick(trigger: float) -> void:
	press(trigger > 0.7)


# =================================================================== déroulé

func _process(delta: float) -> void:
	if main == null:
		return
	_clock += delta
	if state != "repos" and (not rod_in_hand() or _busy()):
		cancel("")
	match state:
		"charge":
			power = minf(power + delta / 1.2, 1.0)
		"vol":
			_fly(delta)
		"attente":
			_wait(delta)
		"traine":
			_traine_tick(delta)
		"touche":
			if en_traine:
				_traine_point(delta)
			_bite(delta)
		"combat":
			_fight_tick(delta)
	if state in ["attente", "touche", "combat", "traine"]:
		if a_bord():
			cast_origin = _player_pos()      # V275 : on pêche du bateau, qui bouge un peu
		elif _player_pos().distance_to(cast_origin) > (1.6 if main.xr_active else 0.8):
			cancel("Tu t'es éloigné : la ligne remonte.")
	_trophy_tick(delta)
	_draw_line()
	_update_ui()


func _pose(name: String) -> void:
	# V275 : à bord, on reste assis à la barre
	if a_bord():
		return
	if not main.xr_active and main.hero_v28 != null:
		main.hero_v28.fishing_pose(name)


func _cast() -> void:
	var start: Vector3 = _player_pos()
	if main.has_method("sfx"):
		main.sfx("lancer", start + Vector3.UP * 1.5)
	var aim: Vector3 = _aim()
	# V274 : la canne en main (sa portée), le moulinet et les fils du sac
	_canne = Peche.canne(str(main.inventory_v28.equipped))
	var mo: Dictionary = Peche.moulinet(main.inventory_v28)
	var fi: Dictionary = Peche.fils(main.inventory_v28)
	_materiel = {"prise": float(_canne["prise"]) * float(mo["prise"]), "tension": float(mo["tension"]) * float(fi["tension"]) / float(_canne["solide"]), "attente": float(fi["attente"])}
	_appat_ok()
	var dist: float = lerpf(CAST_MIN, maxf(float(_canne["portee"]), CAST_MIN + 1.0), power)
	# On cherche l'eau dans la direction visée, du plus loin au plus près.
	var spot := Vector3.INF
	var d: float = dist
	while d >= 2.0:
		var p: Vector3 = start + aim * d
		if _depth_at(p) >= MIN_DEPTH:
			spot = p
			break
		d -= 0.5
	if spot == Vector3.INF:
		state = "repos"
		_pose("")
		_say("Pas d'eau assez profonde devant toi.", 2.5)
		return
	cast_origin = start
	target = Vector3(spot.x, WATER, spot.z)
	fly_from = _rod_tip()
	fly_t = 0.0
	state = "vol"
	_bobber.visible = true
	_pose("peche_lancer")


# =================================================================== V275 : la traîne

func _demarrer_traine() -> void:
	var b: Node = _bateau()
	_appat_ok()
	if appat == "" or not Peche.est_leurre(appat):
		_say("À la traîne, il faut un leurre au bout de la ligne : cuiller, poisson nageur, plume (dans le sac : Accrocher).", 4.0)
		return
	var v: float = absf(float(b.speed))
	if v < Peche.TRAINE_MIN and b.has_method("landing_spot") and b.landing_spot() != null:
		_say("Près du bord : débarque pour pêcher du ponton, ou gagne le large (l'ancre, la traîne).", 4.0)
		return
	if v < Peche.TRAINE_MIN:
		_say(("Jette l'ancre pour pêcher ici (gâchette), ou avance doucement pour la traîne." if main.xr_active else "Jette l'ancre pour pêcher ici (E), ou avance doucement pour la traîne."), 4.0)
		return
	if v > Peche.TRAINE_MAX:
		_say("Trop vite pour la traîne : ralentis.", 3.0)
		return
	_canne = Peche.canne(str(main.inventory_v28.equipped))
	var mo: Dictionary = Peche.moulinet(main.inventory_v28)
	var fi: Dictionary = Peche.fils(main.inventory_v28)
	_materiel = {"prise": float(_canne["prise"]) * float(mo["prise"]), "tension": float(mo["tension"]) * float(fi["tension"]) / float(_canne["solide"]), "attente": float(fi["attente"])}
	en_traine = true
	_traine_long = 3.0
	_traine_lent = 0.0
	cast_origin = _player_pos()
	state = "traine"
	_bobber.visible = false
	wait_clock = _rng.randf_range(8.0, 18.0) * float(_materiel.get("attente", 1.0))
	var t56: Node = main.get("temps_v56")
	if sur_marea() and t56 != null and str(Peche.maree(float(t56.hour), int(t56.day_count))[1]) == "montante":
		wait_clock *= 0.75
	_traine_point(0.0)
	if main.has_method("sfx"):
		main.sfx("moulinet", _player_pos() + Vector3.UP * 1.2)
	_say("Tu laisses filer le leurre derrière le bateau. Garde une allure douce…", 3.0)


## Le leurre file derrière le bateau (la ligne s'allonge jusqu'à TRAINE_LONG).
func _traine_point(delta: float) -> void:
	var b: Node = _bateau()
	if b == null or b.get("hull") == null:
		return
	_traine_long = minf(_traine_long + delta * 6.0, Peche.TRAINE_LONG)
	var f: Vector3 = b.forward()
	var p: Vector3 = (b.hull as Node3D).global_position - f * (float(b.length) * 0.5 + _traine_long)
	target = Vector3(p.x, WATER, p.z)
	_bobber.global_position = Vector3(p.x, WATER - 0.05 + sin(_clock * 7.0) * 0.02, p.z)


func _traine_tick(delta: float) -> void:
	_traine_point(delta)
	_traine_dit = maxf(_traine_dit - delta, 0.0)
	var v: float = absf(float(_bateau().speed))
	if v > Peche.TRAINE_MAX + 0.3:
		if _traine_dit <= 0.0:
			_traine_dit = 4.0
			_say("Trop vite : le leurre saute hors de l'eau. Ralentis.", 3.0)
		return
	if v < Peche.TRAINE_MIN * 0.6:
		_traine_lent += delta
		if _traine_lent > 6.0:
			_reel_in("Le bateau s'est arrêté : le leurre coule, tu remontes la ligne (à l'arrêt : jette l'ancre).")
		return
	_traine_lent = 0.0
	if _traine_long < Peche.TRAINE_LONG * 0.8:
		return
	wait_clock -= delta * _mult_chasse(target)
	if wait_clock > 0.0:
		return
	# ça mord : le moulinet crie
	marea_ici = Peche.ou(main.planete_v222.eau.CENTRE, target) if sur_marea() else []
	zone = _zone_at(target)
	_choose_fish()
	state = "touche"
	wait_clock = 1.8 * float(_canne.get("sens", 1.0))
	_splash(_bobber.global_position)
	if main.has_method("sfx"):
		main.sfx("moulinet", _player_pos() + Vector3.UP * 1.2, 4.0)
	_say("Le moulinet crie : ÇA MORD ! Vite, %s" % ("gâchette !" if main.xr_active else "clic !"), 1.8)


func _fly(delta: float) -> void:
	var duration: float = 0.45 + fly_from.distance_to(target) * 0.03
	fly_t += delta / duration
	var u: float = clampf(fly_t, 0.0, 1.0)
	var p: Vector3 = fly_from.lerp(target, u)
	p.y += sin(u * PI) * (1.5 + fly_from.distance_to(target) * 0.12)
	_bobber.global_position = p
	if u >= 1.0:
		_splash(target)
		zone = _zone_at(target)
		state = "attente"
		wait_clock = _rng.randf_range(4.0, 12.0) * (0.75 if zone == "profond" else 1.0)
		# V274 : sur Maréa, la zone du flotteur ; la marée montante, le fil invisible : ça mord plus vite
		marea_ici = []
		if sur_marea():
			marea_ici = Peche.ou(main.planete_v222.eau.CENTRE, target)
			var t56: Node = main.get("temps_v56")
			if t56 != null and str(Peche.maree(float(t56.hour), int(t56.day_count))[1]) == "montante":
				wait_clock *= 0.75
		wait_clock *= float(_materiel.get("attente", 1.0))
		nibble_clock = _rng.randf_range(1.5, 3.5)
		_pose("peche_tenir")
		_say("Le flotteur est à l'eau. Patience…", 2.5)


func _wait(delta: float) -> void:
	wait_clock -= delta * _mult_chasse(target)
	nibble_clock -= delta
	dip = move_toward(dip, 0.0, delta * 0.5)
	if nibble_clock <= 0.0 and wait_clock > 1.0:
		dip = 0.06 * float(_canne.get("sens", 1.0))   # petite touche : le flotteur frétille (V274 : plus, au bambou)
		nibble_clock = _rng.randf_range(1.2, 3.5)
	if wait_clock <= 0.0:
		_choose_fish()
		state = "touche"
		wait_clock = BITE_WINDOW * (1.0 - force * 0.25) * float(_canne.get("sens", 1.0))
		# V274 : l'appât est mangé (pris ou raté) ; un leurre, lui, reste
		if appat != "" and not Peche.est_leurre(appat):
			main.inventory_v28.remove(appat, 1)
			if int(main.inventory_v28.count(appat)) <= 0:
				appat = ""
		dip = 0.28
		_splash(_bobber.global_position)
		_say("ÇA MORD ! Vite, " + ("gâchette !" if main.xr_active else "clic !"), BITE_WINDOW)
	_float_bobber()


func _bite(delta: float) -> void:
	wait_clock -= delta
	_float_bobber()
	if wait_clock <= 0.0:
		dip = 0.0
		if en_traine:
			state = "traine"
			wait_clock = _rng.randf_range(6.0, 14.0)
			_say("Raté… le poisson a lâché le leurre. Garde l'allure, il en viendra un autre.", 2.5)
			return
		state = "attente"
		wait_clock = _rng.randf_range(4.0, 10.0)
		_say("Raté… le poisson a filé avec l'appât. Il en reviendra un autre.", 2.5)


func _choose_fish() -> void:
	# V274 : sur Maréa, ses espèces (la zone, le froid, le village, l'heure, l'appât)
	var ch: Node = _chasses()
	chasse_ici = ch != null and ch.dans(target)
	if not marea_ici.is_empty():
		var t56: Node = main.get("temps_v56")
		var h: float = float(t56.hour) if t56 != null else 12.0
		var r0: Array = Peche.tirer(_rng, str(marea_ici[0]), bool(marea_ici[1]), str(marea_ici[2]), h, appat, float(_canne.get("petits", 1.0)), chasse_ici)
		fish_id = str(r0[0])
		fish_kg = float(r0[1])
		force = float(r0[2])
		return
	var total: float = 0.0
	for id in FISH:
		total += float((FISH[id]["zones"] as Dictionary).get(zone, 0.0))
	var r: float = _rng.randf() * total
	fish_id = "sardine"
	for id in FISH:
		r -= float((FISH[id]["zones"] as Dictionary).get(zone, 0.0))
		if r <= 0.0:
			fish_id = id
			break
	var w: Array = FISH[fish_id]["poids"]
	# Les gros spécimens sont plus rares (tirage biaisé vers le bas).
	fish_kg = snappedf(lerpf(float(w[0]), float(w[1]), pow(_rng.randf(), 1.8)), 0.01)
	force = float(FISH[fish_id]["force"])


func _hook() -> void:
	if main.has_method("sfx"):
		main.sfx("ferrage", _player_pos() + Vector3.UP * 1.3)
	state = "combat"
	tension = 0.45
	progress = 0.0
	slack = 0.0
	pull = 0.0
	pull_clock = 0.0
	dip = 0.0
	_pose("peche_mouliner")
	if en_traine and _bateau() != null:
		_bateau().frein_peche = true
		_say("Ferré ! Les gaz sont coupés : le poisson tire le bateau. Garde la tension dans le vert.", 2.5)
		return
	_say("Ferré ! Garde la tension dans le vert.", 2.0)


func _fight_tick(delta: float) -> void:
	# Le poisson tire par à-coups, d'autant plus fort qu'il est gros et combatif.
	pull_clock -= delta
	if pull_clock <= 0.0:
		pull = _rng.randf_range(0.0, 1.0) * force * (1.4 if _rng.randf() < 0.25 else 0.8)
		pull_clock = _rng.randf_range(0.4, 1.4)
	var reel: bool = held
	# Mouliner tend la ligne, relâcher la détend ; les à-coups du poisson la tendent aussi.
	# V274 : le moulinet, les fils et la canne (sa solidité) : la tension monte moins vite
	var tm: float = float(_materiel.get("tension", 1.0))
	tension += ((0.3 * tm if reel else -0.7) + pull * 0.9 * tm - 0.15) * delta
	tension = clampf(tension, 0.0, 1.0)
	var in_green: bool = tension > 0.2 and tension < 0.75
	if reel:
		# V50 : le cliquetis du moulinet
		_reel_clock -= delta
		if _reel_clock <= 0.0:
			_reel_clock = 0.16
			if main.has_method("sfx"):
				main.sfx("moulinet", _player_pos() + Vector3.UP * 1.2)
		progress += delta * (0.2 - force * 0.1) * (1.0 if in_green else 0.35) * float(_materiel.get("prise", 1.0))
	else:
		progress -= delta * 0.03 * force
	progress = clampf(progress, 0.0, 1.0)
	slack = slack + delta if tension < 0.08 else 0.0
	_pose("peche_mouliner" if reel else "peche_tenir")
	# Le flotteur est entraîné vers le joueur et tiré de côté par le poisson.
	var to_player: Vector3 = cast_origin - target
	to_player.y = 0.0
	var side: Vector3 = to_player.normalized().cross(Vector3.UP)
	var p: Vector3 = target + to_player * progress * 0.8 + side * sin(_clock * 3.1) * pull * 0.8
	_bobber.global_position = Vector3(p.x, WATER - 0.05 + sin(_clock * 9.0) * 0.04, p.z)
	# V275 : à la traîne (pas à l'ancre), un gros poisson tire le bateau vers lui
	if en_traine and a_bord() and not _a_l_ancre():
		_bateau().remorquer(_bobber.global_position, pull * force * 2.4, delta)
	if _rng.randf() < delta * 3.0:
		_splash(_bobber.global_position)
	if tension >= 1.0:
		# V274 : un leurre part avec le poisson
		if appat != "" and Peche.est_leurre(appat):
			var nom_l: String = str(main.inventory_v28.ITEMS[appat]["art"])
			main.inventory_v28.remove(appat, 1)
			_appat_ok()
			_end("Crac ! La ligne a cassé… et %s est parti(e) avec." % nom_l)
		else:
			_end("Crac ! La ligne a cassé…")
	elif slack > 2.8:
		_end("Le poisson s'est décroché.")
	elif progress >= 1.0:
		_landed()


func _landed() -> void:
	if main.has_method("sfx"):
		main.sfx("gros_plouf", _player_pos() + Vector3.UP * 0.5)
	var got: int = main.inventory_v28.add(fish_id, 1)
	var info: Dictionary = main.inventory_v28.ITEMS[fish_id]
	stats["total"] = int(stats["total"]) + 1
	if en_traine:
		stats["traine"] = int(stats.get("traine", 0)) + 1
	if chasse_ici and _chasses() != null:
		_chasses().prise(target)
	var esp: Dictionary = stats["especes"]
	esp[fish_id] = int(esp.get(fish_id, 0)) + 1
	var record: bool = fish_id != "vieille_botte" and fish_kg > float(stats["record_kg"])
	if record:
		stats["record_id"] = fish_id
		stats["record_kg"] = fish_kg
	# V274 : le record de chaque espèce (le carnet de pêche)
	var recs: Dictionary = stats.get("records", {})
	var rec_esp: bool = fish_id != "vieille_botte" and esp[fish_id] > 1 and fish_kg > float(recs.get(fish_id, 0.0))
	if fish_id != "vieille_botte" and fish_kg > float(recs.get(fish_id, 0.0)):
		recs[fish_id] = fish_kg
	stats["records"] = recs
	var kg_text: String = ("%.2f kg" % fish_kg).replace(".", ",")
	var text: String
	if fish_id == "vieille_botte":
		text = "Une vieille botte… Bon. Ça compte quand même ?"
	else:
		text = str(info["name"]) + " ! " + kg_text + ("  — nouveau record !" if record else ("  — record de l'espèce !" if rec_esp else ""))
		if int(esp[fish_id]) == 1:
			text += "  (nouvelle espèce dans ton carnet)"
	if got <= 0:
		text += " (inventaire plein, tu le relâches)"
	caught.emit(fish_id, fish_kg)
	prise.emit(fish_id, fish_kg, "traine" if en_traine else "ligne")
	_show_trophy(fish_id)
	_end(text)


## V276 : une prise faite autrement qu'à la ligne (le fusil harpon : planete_v268/chasse_sous_marine.gd) : elle
## compte au carnet (l'espèce, son record, le total). Rend la fin du message (« record… », « nouvelle espèce… »).
func prise_externe(id: String, kg: float, mode: String) -> String:
	stats["total"] = int(stats["total"]) + 1
	stats[mode] = int(stats.get(mode, 0)) + 1
	var esp: Dictionary = stats["especes"]
	esp[id] = int(esp.get(id, 0)) + 1
	var suite: String = ""
	if kg > float(stats["record_kg"]):
		stats["record_id"] = id
		stats["record_kg"] = kg
		suite = "  — nouveau record !"
	var recs: Dictionary = stats.get("records", {})
	if kg > float(recs.get(id, 0.0)):
		if suite == "" and int(esp[id]) > 1:
			suite = "  — record de l'espèce !"
		recs[id] = kg
	stats["records"] = recs
	if int(esp[id]) == 1:
		suite += "  (nouvelle espèce dans ton carnet)"
	caught.emit(id, kg)
	prise.emit(id, kg, mode)
	return suite


func _end(text: String) -> void:
	state = "repos"
	held = false
	# V275 : la traîne finie, les gaz reviennent
	if en_traine:
		en_traine = false
		var b: Node = _bateau()
		if b != null and "frein_peche" in b:
			b.frein_peche = false
	_bobber.visible = false
	_pose("")
	if text != "":
		_say(text, 3.5)


func _reel_in(text: String) -> void:
	_end(text)


## Interrompt la pêche (on bouge, on range la canne, on ouvre un menu…).
func cancel(text: String) -> void:
	if state == "repos":
		return
	_end(text)


func _float_bobber() -> void:
	var p: Vector3 = target
	_bobber.global_position = Vector3(p.x, WATER + 0.01 + sin(_clock * 2.2) * 0.025 - dip + sin(_clock * 25.0) * dip * 0.3, p.z)


func _splash(at: Vector3) -> void:
	if main.has_method("sfx"):
		main.sfx("plouf", at)
	if main.combat_v28 != null:
		main.combat_v28.puff(at + Vector3.UP * 0.05, Color(0.85, 0.92, 1.0))


# =================================================================== ligne, trophée, affichage

func _draw_line() -> void:
	_line_mesh.clear_surfaces()
	if state in ["repos", "charge"] or (not _bobber.visible and not en_traine):
		return
	var a: Vector3 = _rod_tip()
	var b: Vector3 = _bobber.global_position + Vector3.UP * 0.1
	var sag: float = 0.05 if state == "combat" and tension > 0.3 else 0.6
	var pts: Array = []
	for i in range(17):
		var u: float = float(i) / 16.0
		var p: Vector3 = a.lerp(b, u)
		p.y -= sin(u * PI) * sag * clampf(a.distance_to(b) / 10.0, 0.2, 1.5)
		pts.append(p)
	# Ruban fin tourné vers la caméra (une ligne d'un pixel disparaît au loin).
	var cam: Camera3D = get_viewport().get_camera_3d()
	var eye: Vector3 = cam.global_position if cam != null else a + Vector3.UP
	_line_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in range(pts.size()):
		var p: Vector3 = pts[i]
		var tangent: Vector3 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var side: Vector3 = (p - eye).cross(tangent)
		side = side.normalized() if side.length() > 0.0001 else Vector3.RIGHT
		var w: float = maxf(0.004, p.distance_to(eye) * 0.0012)
		_line_mesh.surface_add_vertex(p - side * w)
		_line_mesh.surface_add_vertex(p + side * w)
	_line_mesh.surface_end()


func _show_trophy(id: String) -> void:
	if _trophy != null:
		_trophy.queue_free()
	_trophy = main.inventory_v28.make_model(id)
	add_child(_trophy)
	_trophy_clock = 2.5
	var s: float = clampf(0.6 + fish_kg * 0.05, 0.6, 1.6) if id != "vieille_botte" else 1.0
	_trophy.scale = Vector3.ONE * s


func _trophy_tick(delta: float) -> void:
	if _trophy == null:
		return
	_trophy_clock -= delta
	var base: Vector3 = _player_pos() + (Vector3.UP * (2.25 if not main.xr_active else -0.1)) + _aim() * (0.3 if not main.xr_active else 0.7)
	_trophy.global_position = base
	_trophy.rotation.y += delta * 2.0
	if _trophy_clock <= 0.0:
		_trophy.queue_free()
		_trophy = null


var _say_text: String = ""
var _say_clock: float = 0.0


func _say(text: String, seconds: float) -> void:
	_say_text = text
	_say_clock = seconds


func _bar_text(v: float, n: int = 12) -> String:
	var k: int = int(round(clampf(v, 0.0, 1.0) * n))
	return "■".repeat(k) + "□".repeat(n - k)


func _update_ui() -> void:
	_say_clock -= get_process_delta_time()
	var hint: String = ""
	match state:
		"charge":
			hint = "Relâche pour lancer"
		"attente":
			hint = "Attends la touche…  (clic : remonter)" if not main.xr_active else "Attends la touche…"
		"traine":
			hint = "Traîne : garde une allure douce…  (clic : remonter la ligne)" if not main.xr_active else "Traîne : garde une allure douce…"
		"combat":
			hint = "Maintiens pour mouliner, relâche si ça tire trop"
	var text: String = _say_text if _say_clock > 0.0 else hint
	if main.xr_active:
		if _vr_label == null:
			return
		_vr_label.visible = state != "repos" or _say_clock > 0.0
		var lines: Array = [text]
		if state == "charge":
			lines.append("Force  " + _bar_text(power))
		elif state == "combat":
			var t_word: String = "OK" if tension > 0.2 and tension < 0.75 else ("TROP TENDU !" if tension >= 0.75 else "trop mou")
			lines.append("Tension " + _bar_text(tension) + "  " + t_word)
			lines.append("Prise   " + _bar_text(progress))
		_vr_label.text = "\n".join(lines)
		return
	if _layer == null:
		return
	_layer.visible = rod_in_hand() and main.game_started and (state != "repos" or _say_clock > 0.0)
	_status.text = text
	_power_bar.visible = state == "charge"
	_power_fill.size.x = 320.0 * power
	_fight.visible = state == "combat"
	_tension_mark.position.x = 400.0 * tension - 3.0
	_progress_fill.size.x = 400.0 * progress


# =================================================================== sauvegarde

func serialize() -> Dictionary:
	var d: Dictionary = stats.duplicate(true)
	d["appat"] = appat
	return d


func load_data(d: Dictionary) -> void:
	stats = {"total": 0, "especes": {}, "record_id": "", "record_kg": 0.0, "records": {}, "traine": 0, "harpon": 0}
	appat = ""
	if d.is_empty():
		return
	stats["total"] = int(d.get("total", 0))
	stats["especes"] = d.get("especes", {}) if d.get("especes", {}) is Dictionary else {}
	stats["record_id"] = str(d.get("record_id", ""))
	stats["record_kg"] = float(d.get("record_kg", 0.0))
	stats["records"] = d.get("records", {}) if d.get("records", {}) is Dictionary else {}
	stats["traine"] = int(d.get("traine", 0))
	stats["harpon"] = int(d.get("harpon", 0))
	if d.get("concours", null) is Dictionary:
		stats["concours"] = (d["concours"] as Dictionary).duplicate()
	appat = str(d.get("appat", ""))
