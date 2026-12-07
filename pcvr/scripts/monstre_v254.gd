extends "res://scripts/monstre_v253.gd"
## V254 : Gros-Grelot, le chef des Grelottins (au fond du deuxième étage de la Glacière, sous Pogo-les-Glaces).
## Un Grelottin grand comme une armoire (le même modèle, planete_v222/grelottin.gd, paré : une couronne de
## cuillères tordues, une écharpe rouge, un gros grelot d'or au cou qui tinte quand il bouge). On le bat pour
## rire, comme les autres : pas de sang, pas de cri de douleur.
##  - il lance trois grosses boules de neige en éventail ;
##  - il s'écrase en tremblant (le grelot sonne) : il va sauter ; il retombe où l'on était, et la neige gicle
##    tout autour (un cœur, si l'on est trop près) ; après, il reste un moment étourdi : c'est le moment ;
##  - de près, un coup de ventre ;
##  - à deux tiers et à un tiers de ses forces, il sonne son grelot : deux Grelottins accourent (glaciere_caves).
## À bout : « POUF » (un gros tas de neige)… et il boude, assis, les moufles croisées, un nuage gris au-dessus.

const SPECS254 := {
	"grelot_chef": {"pv": 24, "vitesse": 1.9, "degats": 2, "portee": 2.1, "armer": 0.9, "repos": 1.5, "vue": 30.0, "laisse": 60.0,
		"rayon": 0.95, "haut": 1.15, "nom": "Gros-Grelot", "lance": 1.0},
}
const TAILLE := 2.4
const SAUT := 0.8

var arene := Rect2()                       # où il peut sauter (posé par glaciere_caves.gd, en x et z du monde)
var _cycle254: float = 2.5                 # avant la prochaine attaque
var _suite254: int = 0                     # boules, saut, boules, saut…
var _saut_de := Vector3.ZERO
var _saut_vers := Vector3.ZERO
var _saut_t: float = 0.0
var _grelot_t: float = 0.0
var sauts: int = 0                         # (pour les essais)
var gros_lancers: int = 0


func is_hittable() -> bool:
	if SPECS254.has(kind):
		return state != "mort"
	return super.is_hittable()


func setup(m: Node, k: String, at: Vector3) -> void:
	if not SPECS254.has(k):
		super.setup(m, k, at)
		return
	manager = m
	kind = k
	spec = (SPECS254[k] as Dictionary).duplicate()
	home = at
	hp = int(spec["pv"])
	hit_radius = float(spec["rayon"])
	hit_height = float(spec["haut"])
	name = "Monstre_%s_%d" % [k, get_instance_id()]
	collision_layer = 1
	collision_mask = 1
	var cs := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = 0.3 * TAILLE
	cs.shape = sp
	cs.position.y = 0.32 * TAILLE
	add_child(cs)
	_visual = Node3D.new()
	_visual.scale = Vector3.ONE * TAILLE
	add_child(_visual)
	_g253 = Modele253.new()
	_visual.add_child(_g253)
	_g253.construire(Color(0.78, 0.1, 0.12))
	_g253.parer_chef()
	add_to_group("cibles_v28")
	add_to_group("monstres_v36")
	global_position = at
	facing = Vector3(0, 0, -1)


func _physics_process(delta: float) -> void:
	if not SPECS254.has(kind):
		super._physics_process(delta)
		return
	if manager == null:
		return
	_clock += delta
	_tick_boules253(delta)
	if state == "mort":
		_mort_tick254(delta)
		return
	if not manager.active:
		return
	var p: Vector3 = _player()
	var to_p: Vector3 = p - global_position
	to_p.y = 0.0
	var dist: float = to_p.length()
	var dir_p: Vector3 = to_p / dist if dist > 0.01 else facing
	var move := Vector3.ZERO
	timer -= delta
	if state in ["chasse", "armer", "frappe", "souffle", "recul"]:
		_cycle254 -= delta
	match state:
		"veille":
			if dist < float(spec["vue"]):
				state = "chasse"
				manager.alert(self)
				_son253("gros_grelot_rire", 0.0)
				_cycle254 = 2.0
		"chasse":
			facing = facing.lerp(dir_p, clampf(delta * 5.0, 0.0, 1.0)).normalized()
			if _cycle254 <= 0.0:
				# (de près, il saute sur place : la neige gicle tout autour ; de loin, des boules ou un saut)
				_suite254 += 1
				if (_suite254 % 2 == 1 and dist > 3.5) or dist > 11.0:
					state = "armer_boules"
					timer = 0.8
				else:
					state = "armer_bond"
					timer = float(spec["armer"])
					_son253("grelot", -2.0)
			elif dist <= float(spec["portee"]):
				state = "armer"
				timer = 0.6
			else:
				move = dir_p * float(spec["vitesse"])
		"armer":
			facing = facing.lerp(dir_p, clampf(delta * 6.0, 0.0, 1.0)).normalized()
			if timer <= 0.0:
				state = "frappe"
				timer = 0.35
				_touche253 = false
				_knock = facing * 4.5
		"frappe":
			if timer > 0.05 and dist < 1.9 and not _touche253:
				_touche253 = true
				manager.hurt_player(int(spec["degats"]), global_position)
				_son253("grelottin_pouf", 0.0)
			if timer <= 0.0:
				state = "souffle"
				timer = float(spec["repos"])
		"armer_boules":
			facing = facing.lerp(dir_p, clampf(delta * 6.0, 0.0, 1.0)).normalized()
			if timer <= 0.0:
				for a in [-0.28, 0.0, 0.28]:
					_grosse_boule254(float(a))
				_son253("gros_grelot_rire", -4.0)
				state = "souffle"
				timer = 1.0
				_cycle254 = randf_range(2.2, 3.2)
		"armer_bond":
			facing = facing.lerp(dir_p, clampf(delta * 4.0, 0.0, 1.0)).normalized()
			if timer <= 0.0:
				state = "saut"
				_saut_t = 0.0
				_saut_de = global_position
				var cible: Vector3 = Vector3(p.x, global_position.y, p.z)
				if arene.has_area():
					cible.x = clampf(cible.x, arene.position.x + 1.2, arene.end.x - 1.2)
					cible.z = clampf(cible.z, arene.position.y + 1.2, arene.end.y - 1.2)
				_saut_vers = cible
				sauts += 1
		"saut":
			_saut_t += delta
			var f: float = clampf(_saut_t / SAUT, 0.0, 1.0)
			global_position = _saut_de.lerp(_saut_vers, f) + Vector3.UP * (4.0 * 2.2 * f * (1.0 - f))
			velocity = Vector3.ZERO
			if f >= 1.0:
				global_position = _saut_vers
				_atterrir254()
				state = "etourdi"
				timer = 1.8
				_cycle254 = randf_range(2.0, 3.0)
			rotation.y = atan2(facing.x, facing.z)
			_anim254(delta, 0.0)
			return
		"etourdi", "souffle":
			if timer <= 0.0:
				state = "chasse"
		"recul":
			if timer <= 0.0:
				state = "chasse"
	if _knock.length() > 0.05:
		move += _knock
		_knock = _knock.move_toward(Vector3.ZERO, delta * 10.0)
	velocity.x = move.x
	velocity.z = move.z
	velocity.y = 0.0 if is_on_floor() else maxf(velocity.y - 18.0 * delta, -20.0)
	move_and_slide()
	rotation.y = atan2(facing.x, facing.z)
	_anim254(delta, Vector2(move.x, move.z).length())
	# le grelot tinte quand il trottine
	_grelot_t -= delta
	if move.length() > 0.5 and _grelot_t <= 0.0:
		_grelot_t = 0.9
		_son253("grelot", -12.0)


## Il retombe : la neige gicle tout autour ; trop près, on est renversé (un cœur).
func _atterrir254() -> void:
	var mn: Node = _main253()
	var cb: Node = mn.get("combat_v28") if mn != null else null
	if cb != null:
		for k in range(10):
			var a: float = TAU * k / 10.0
			cb.puff(global_position + Vector3(cos(a) * 1.8, 0.25, sin(a) * 1.8), Color(0.95, 0.97, 1.0))
	if mn != null and mn.has_method("sfx"):
		mn.sfx("frappe_sol", global_position + Vector3.UP * 0.3, 0.0)
	var p: Vector3 = _player()
	if Vector2(p.x - global_position.x, p.z - global_position.z).length() < 2.8 and absf(p.y - global_position.y) < 2.6:
		manager.hurt_player(int(spec["degats"]), global_position)


## Une grosse boule de neige, lancée vers la poitrine du joueur (a : un peu à gauche, un peu à droite).
func _grosse_boule254(a: float) -> void:
	var mn: Node = _main253()
	if mn == null:
		return
	_lancer_boule253()
	if _boules253.is_empty():
		return
	var e: Array = _boules253[_boules253.size() - 1]
	var b: MeshInstance3D = e[0]
	b.scale = Vector3.ONE * 2.2
	var depart: Vector3 = global_position + Vector3(0, 1.5, 0) + facing * 1.0
	b.global_position = depart
	var cible: Vector3 = _cible253()
	var vers: Vector3 = cible - global_position
	vers.y = 0.0
	cible = global_position + vers.rotated(Vector3.UP, a) + Vector3(0, cible.y - global_position.y, 0)
	var d: float = Vector2(cible.x - depart.x, cible.z - depart.z).length()
	var t: float = clampf(d / 9.0, 0.45, 1.4)
	e[1] = (cible - depart) / t + Vector3(0, 0.5 * GRAVITE_BOULE * t, 0)
	gros_lancers += 1


func _anim254(delta: float, vitesse: float) -> void:
	if _g253 == null:
		return
	var c: Node3D = _g253.corps
	_phase253 += delta * (6.0 if vitesse > 0.3 else 2.0)
	var b: float = absf(sin(_phase253))
	var haut: float = 0.0
	var sx: float = 1.0
	var sy: float = 1.0
	c.rotation.z = 0.0
	match state:
		"armer", "armer_boules":
			sx = 1.12
			sy = 0.85
			c.rotation.z = sin(_clock * 30.0) * 0.04
		"armer_bond":
			sx = 1.25
			sy = 0.7
			c.rotation.z = sin(_clock * 45.0) * 0.06
		"saut":
			sx = 0.85
			sy = 1.25
		"frappe":
			sx = 0.9
			sy = 1.15
			haut = 0.1
		"etourdi":
			sx = 1.15
			sy = 0.88
			c.rotation.z = sin(_clock * 4.0) * 0.2
		_:
			c.rotation.z = sin(_clock * 2.0 + _phase253) * 0.05
			if vitesse > 0.3:
				haut = b * 0.15
				sx = 1.0 + (1.0 - b) * 0.08
				sy = 1.0 - (1.0 - b) * 0.1 + b * 0.04
	c.scale = c.scale.lerp(Vector3(sx, sy, sx), clampf(delta * 12.0, 0.0, 1.0))
	c.position.y = lerpf(c.position.y, haut, clampf(delta * 14.0, 0.0, 1.0))


func take_hit(damage: int, from_pos: Vector3) -> void:
	if not SPECS254.has(kind):
		super.take_hit(damage, from_pos)
		return
	if state == "mort":
		return
	hp -= damage
	var mn: Node = _main253()
	var cb: Node = mn.get("combat_v28") if mn != null else null
	if cb != null:
		cb.damage_number(global_position + Vector3.UP * 2.4, damage)
		cb.puff(global_position + Vector3.UP * 1.0, Color(0.95, 0.97, 1.0))
	if hp <= 0:
		_son253("grelottin_pouf", 3.0)
		_die()
		return
	_son253("gros_grelot_ouille", -2.0)
	if state != "saut" and state != "armer_bond":
		var away: Vector3 = global_position - from_pos
		away.y = 0.0
		_knock = (away.normalized() if away.length() > 0.01 else -facing) * 1.6


func _mort_tick254(delta: float) -> void:
	_mort253 += delta
	if _mort253 < 0.3 and _g253 != null and is_instance_valid(_g253):
		var c: Node3D = _g253.corps
		c.scale = Vector3(1.0 + _mort253 * 2.5, maxf(0.12, 1.0 - _mort253 * 3.0), 1.0 + _mort253 * 2.5)
	if _mort253 > 1.5 and _boudeur253 == null:
		_boudeur253 = Modele253.new()
		add_child(_boudeur253)
		_boudeur253.construire(Color(0.78, 0.1, 0.12))
		_boudeur253.parer_chef()
		_boudeur253.bouder()
		_boudeur253.name = "Gros_Grelot_boudeur"
		var vers: Vector3 = _player() - global_position
		vers.y = 0.0
		var dos: Vector3 = -vers.normalized() if vers.length() > 0.1 else facing
		_boudeur253.global_transform = Transform3D(Basis(Vector3.UP, atan2(dos.x, dos.z)), global_position)
		_boudeur253.scale = Vector3.ONE * TAILLE * 0.92
		if _g253 != null and is_instance_valid(_g253):
			_g253.visible = false
		_son253("gros_grelot_boude", 0.0)
	if _boudeur253 != null and is_instance_valid(_boudeur253):
		_boudeur253.corps.rotation.z = sin(_mort253 * 9.0) * 0.025


func loot(rng: RandomNumberGenerator) -> Array:
	if not SPECS254.has(kind):
		return super.loot(rng)
	return [["piece", rng.randi_range(10, 16)], ["eclat_givre", 2]]


func alert_text() -> String:
	if kind == "grelot_chef":
		return "Gros-Grelot, le chef des Grelottins ! Quand il s'écrase en tremblant et que son grelot sonne, il va sauter : écarte-toi, puis tape-le pendant qu'il a la tête qui tourne."
	return super.alert_text()
