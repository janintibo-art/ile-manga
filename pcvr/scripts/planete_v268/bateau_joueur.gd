extends "res://scripts/boat_v29.gd"
## V268 : le bateau du héros sur Maréa. C'est le sien (boat_v29) : la même coque, la même propulsion, les
## mêmes accessoires que chez nous — les Lumens l'ont fait suivre dans la soute du vaisseau. Ce qui change :
## ses pontons sont ceux des villages (un par village : là où il s'amarre, là où l'on débarque), ses échelles
## celles de leurs planchers, et il bute sur les pilotis, les bateaux à quai, le rocher du phare, les
## hauts-fonds et la brume du large (marea.gd lui dit où).
##
## Tant qu'on est sur Maréa, main.boat_v29 est ce bateau-ci (marea.gd fait l'échange) : la barre, la caméra,
## le casque, les messages… tout ce qui marche chez nous marche ici.

var monde: Node3D
var _brume_dit: float = 0.0


## « pontons » : {name, start, end, axis, side, length} ; « ech » : {pied, haut, face} (villages.gd).
func construire_v268(main_node: Node, m: Node3D, pontons: Array, ech: Array) -> void:
	main = main_node
	monde = m
	name = "Bateau_marea_v268"
	process_priority = 50
	_wood = StandardMaterial3D.new()
	_wood.albedo_texture = load("res://assets/textures/doors/wood_plain.png")
	_wood.uv1_triplanar = true
	_wood.uv1_scale = Vector3(1.6, 1.6, 1.6)
	_wood.roughness = 0.75
	_wood.cull_mode = BaseMaterial3D.CULL_DISABLED
	_paint = StandardMaterial3D.new()
	_paint.albedo_color = Color(0.13, 0.32, 0.38)
	_paint.roughness = 0.55
	_sail_mat = StandardMaterial3D.new()
	_sail_mat.albedo_color = Color(0.92, 0.88, 0.78)
	_sail_mat.roughness = 0.95
	_sail_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_sail_mat.backlight_enabled = true
	_sail_mat.backlight = Color(0.35, 0.32, 0.25)
	_rope = StandardMaterial3D.new()
	_rope.albedo_color = Color(0.55, 0.45, 0.3)
	docks = pontons.duplicate(true)
	echelles = ech.duplicate(true)
	_make_boat()
	hull.name = "Barque_marea_v268"
	moor(0)
	print("ILE_MANGA_V268: le bateau du héros sur Maréa, ", docks.size(), " pontons, ", echelles.size(), " échelles")


## Le bateau bute-t-il ? (les pilotis, les bateaux à quai, le rocher, un haut-fond, la brume du large)
func _blocked(next: Vector3) -> bool:
	if monde == null:
		return false
	if not monde.navigable(next):
		var t: float = Time.get_ticks_msec() * 0.001
		if t - _brume_dit > 12.0:
			_brume_dit = t
			monde.dire("Au large, la brume se referme : plus un village en vue. Tu vires de bord.", 5.0)
		return true
	var fwd: Vector3 = forward() * signf(speed if absf(speed) > 0.01 else 1.0)
	var right: Vector3 = Vector3(-fwd.z, 0, fwd.x)
	var bow: float = length * 0.5
	var sh: float = length * 0.3043
	var half: float = beam * 0.4375
	for probe in [next + fwd * bow, next + fwd * sh + right * half, next + fwd * sh - right * half, next]:
		if monde.bloque_bateau(probe):
			return true
	return false
