extends "res://scripts/monstre_v124.gd"
## V253 : les Grelottins, les farceurs de la Glacière (sous Pogo-les-Glaces, sur Ysmara). Des boules de neige
## vivantes, hautes comme un genou (le modèle : planete_v222/grelottin.gd), un bonnet volé sur la tête. Ils ont
## chamboulé la cave des ancêtres et ils gloussent. On les bat pour rire : pas de sang, pas de cri de douleur.
##  - le grelottin : il arrive par petits bonds, s'écrase avant de bondir (on recule), et cogne de tout son
##    corps ; parfois, de loin, il lance une boule de neige ;
##  - le grelottin lanceur : il garde ses distances et lance des boules de neige ; si l'on fonce sur lui, il
##    détale.
## Une tape : « ouille » (un couinement), il recule ; à bout : « pouf », il part en neige… et l'on retrouve,
## à sa place, un Grelottin assis qui boude, les moufles croisées, un petit nuage gris au-dessus de la tête.
## Même règle que les autres monstres (groupe « cibles_v28 », take_hit, butin, conseil à la première
## rencontre ; monstres_v36.spawn_extra les fait naître).

const Modele253 = preload("res://scripts/planete_v222/grelottin.gd")

const SPECS253 := {
	"grelottin": {"pv": 4, "vitesse": 2.5, "degats": 1, "portee": 1.3, "armer": 0.55, "repos": 1.3, "vue": 10.0, "laisse": 18.0,
		"rayon": 0.36, "haut": 0.45, "nom": "Grelottin", "lance": 0.25},
	"grelottin_lanceur": {"pv": 3, "vitesse": 2.2, "degats": 1, "portee": 0.0, "armer": 0.6, "repos": 2.0, "vue": 12.0, "laisse": 18.0,
		"rayon": 0.34, "haut": 0.45, "nom": "Grelottin lanceur", "lance": 1.0},
}
const BONNETS := [Color(0.9, 0.15, 0.2), Color(0.2, 0.45, 0.95), Color(0.95, 0.8, 0.1), Color(0.2, 0.7, 0.35),
	Color(0.95, 0.4, 0.75), Color(0.6, 0.3, 0.9), Color(1.0, 0.5, 0.1)]
const GRAVITE_BOULE := 9.0

static var _boule_mesh: SphereMesh
static var _boule_mat: StandardMaterial3D

var _g253: Node3D                         # le corps (grelottin.gd)
var _boudeur253: Node3D                   # après le « pouf » : celui qui boude
var _phase253: float = 0.0
var _lancer253: float = 2.0               # avant la prochaine boule de neige
var _boules253: Array = []                # [nœud, vitesse, âge]
var _touche253: bool = false
var _mort253: float = 0.0
var boules_lancees: int = 0               # (pour les essais)


func is_hittable() -> bool:
	if SPECS253.has(kind):
		return state != "mort"
	return super.is_hittable()


func setup(m: Node, k: String, at: Vector3) -> void:
	if not SPECS253.has(k):
		super.setup(m, k, at)
		return
	manager = m
	kind = k
	spec = (SPECS253[k] as Dictionary).duplicate()
	spec["vitesse"] = float(spec["vitesse"]) * randf_range(0.92, 1.08)
	home = at
	hp = int(spec["pv"])
	hit_radius = float(spec["rayon"])
	hit_height = float(spec["haut"])
	name = "Monstre_%s_%d" % [k, get_instance_id()]
	collision_layer = 1
	collision_mask = 1
	var cs := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = 0.3
	cs.shape = sp
	cs.position.y = 0.32
	add_child(cs)
	_visual = Node3D.new()
	add_child(_visual)
	_g253 = Modele253.new()
	_visual.add_child(_g253)
	_g253.construire(BONNETS[randi() % BONNETS.size()])
	add_to_group("cibles_v28")
	add_to_group("monstres_v36")
	global_position = at
	facing = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()
	_phase253 = randf() * TAU
	_lancer253 = randf_range(1.5, 3.5)


func _main253() -> Node:
	return manager.main if manager != null else null


func _son253(nom: String, db: float = 0.0) -> void:
	var mn: Node = _main253()
	if mn != null and mn.has_method("sfx"):
		mn.sfx(nom, global_position + Vector3(0, 0.4, 0), db)


## La poitrine du joueur (on vise là), au PC comme au casque.
func _cible253() -> Vector3:
	var mn: Node = _main253()
	if mn == null:
		return Vector3.ZERO
	if bool(mn.get("xr_active")):
		return (mn.xr_camera as Node3D).global_position - Vector3(0, 0.45, 0)
	return (mn.pc_root as Node3D).global_position + Vector3(0, 1.15, 0)


# =================================================================== chaque image

func _physics_process(delta: float) -> void:
	if not SPECS253.has(kind):
		super._physics_process(delta)
		return
	if manager == null:
		return
	_clock += delta
	_tick_boules253(delta)
	if state == "mort":
		_mort_tick253(delta)
		return
	if not manager.active:
		return
	var lanceur: bool = kind == "grelottin_lanceur"
	var p: Vector3 = _player()
	var to_p: Vector3 = p - global_position
	var dy: float = absf(to_p.y)
	to_p.y = 0.0
	var dist: float = to_p.length()
	var dir_p: Vector3 = to_p / dist if dist > 0.01 else facing
	var from_home: float = Vector2(global_position.x - home.x, global_position.z - home.z).length()
	var move := Vector3.ZERO
	timer -= delta
	_lancer253 -= delta
	match state:
		"veille":
			if dist < float(spec["vue"]) and dy < 3.0:
				state = "chasse"
				manager.alert(self)
				_son253("grelottin_rire", -4.0)
			elif from_home > 1.0:
				var back: Vector3 = home - global_position
				back.y = 0.0
				move = back.normalized() * float(spec["vitesse"]) * 0.5
				facing = facing.lerp(back.normalized(), delta * 4.0).normalized()
		"chasse":
			facing = facing.lerp(dir_p, clampf(delta * 8.0, 0.0, 1.0)).normalized()
			if dist > float(spec["vue"]) * 1.6 or from_home > float(spec["laisse"]) or dy > 3.0:
				state = "veille"
			elif lanceur:
				# il garde ses distances : trop près, il détale ; trop loin, il approche ; sinon il tourne autour
				if dist < 3.6:
					move = -dir_p * float(spec["vitesse"]) * 1.15
				elif dist > 7.5:
					move = dir_p * float(spec["vitesse"])
				else:
					move = Vector3(-dir_p.z, 0, dir_p.x) * float(spec["vitesse"]) * 0.45 * (1.0 if sin(_clock * 0.7 + _phase253) > 0.0 else -1.0)
				if _lancer253 <= 0.0 and dist > 3.0 and dist < 11.0:
					state = "armer"
					timer = float(spec["armer"])
			elif dist <= float(spec["portee"]):
				state = "armer"
				timer = float(spec["armer"])
				_son253("grelottin_rire", -8.0)
			else:
				move = dir_p * float(spec["vitesse"])
				# de loin, parfois, une boule de neige
				if _lancer253 <= 0.0 and dist > 3.5 and dist < 9.0:
					_lancer253 = randf_range(3.5, 6.0)
					if randf() < float(spec["lance"]) * 4.0:
						state = "armer"
						timer = float(spec["armer"])
						set_meta("lancer253", true)
		"armer":
			facing = facing.lerp(dir_p, clampf(delta * 6.0, 0.0, 1.0)).normalized()
			if timer <= 0.0:
				if lanceur or has_meta("lancer253"):
					remove_meta("lancer253")
					_lancer_boule253()
					_lancer253 = randf_range(2.2, 3.4) if lanceur else randf_range(4.0, 7.0)
					state = "souffle"
					timer = float(spec["repos"]) * 0.6
				else:
					# il bondit de tout son corps
					state = "frappe"
					timer = 0.3
					_touche253 = false
					_knock = facing * 5.5
		"frappe":
			if timer > 0.05 and dist < 0.95 and not _touche253:
				_touche253 = true
				manager.hurt_player(int(spec["degats"]), global_position)
				_son253("grelottin_pouf", -6.0)
			if timer <= 0.0:
				state = "souffle"
				timer = float(spec["repos"])
				if _touche253:
					_son253("grelottin_rire", -5.0)
		"souffle":
			if not lanceur:
				move = -dir_p * 0.6
			if timer <= 0.0:
				state = "chasse"
		"recul":
			if timer <= 0.0:
				state = "chasse"
	if _knock.length() > 0.05:
		move += _knock
		_knock = _knock.move_toward(Vector3.ZERO, delta * 14.0)
	velocity.x = move.x
	velocity.z = move.z
	velocity.y = 0.0 if is_on_floor() else maxf(velocity.y - 18.0 * delta, -20.0)
	move_and_slide()
	rotation.y = atan2(facing.x, facing.z)
	_anim253(delta, Vector2(move.x, move.z).length())


## Les bonds (un rebond qui écrase et étire), la préparation (il s'écrase et tremble), le coup (étiré).
func _anim253(delta: float, vitesse: float) -> void:
	if _g253 == null:
		return
	var c: Node3D = _g253.corps
	_phase253 += delta * (9.0 if vitesse > 0.3 else 3.0)
	var b: float = absf(sin(_phase253))
	var haut: float = 0.0
	var sx: float = 1.0
	var sy: float = 1.0
	match state:
		"armer":
			sx = 1.18
			sy = 0.78
			c.rotation.z = sin(_clock * 40.0) * 0.06
		"frappe":
			sx = 0.88
			sy = 1.22
			haut = 0.18
		"recul":
			sx = 1.2
			sy = 0.8
		_:
			c.rotation.z = sin(_clock * 3.0 + _phase253) * 0.08
			if vitesse > 0.3:
				haut = b * 0.28
				sx = 1.0 + (1.0 - b) * 0.12
				sy = 1.0 - (1.0 - b) * 0.14 + b * 0.06
			else:
				sy = 1.0 + sin(_clock * 2.2 + _phase253) * 0.03
	c.scale = c.scale.lerp(Vector3(sx, sy, sx), clampf(delta * 16.0, 0.0, 1.0))
	c.position.y = lerpf(c.position.y, haut, clampf(delta * 18.0, 0.0, 1.0))


# =================================================================== les boules de neige

func _lancer_boule253() -> void:
	var mn: Node = _main253()
	if mn == null:
		return
	if _boule_mesh == null:
		_boule_mesh = SphereMesh.new()
		_boule_mesh.radius = 0.09
		_boule_mesh.height = 0.18
		_boule_mesh.radial_segments = 10
		_boule_mesh.rings = 5
		_boule_mat = StandardMaterial3D.new()
		_boule_mat.albedo_color = Color(0.96, 0.98, 1.0)
		_boule_mat.roughness = 0.9
		_boule_mat.emission_enabled = true
		_boule_mat.emission = Color(0.6, 0.75, 0.9)
		_boule_mat.emission_energy_multiplier = 0.25
	var b := MeshInstance3D.new()
	b.name = "Boule_de_neige_253"
	b.mesh = _boule_mesh
	b.material_override = _boule_mat
	b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mn.add_child(b)
	var depart: Vector3 = global_position + Vector3(0, 0.55, 0) + facing * 0.35
	b.global_position = depart
	var cible: Vector3 = _cible253()
	var d: float = Vector2(cible.x - depart.x, cible.z - depart.z).length()
	var t: float = clampf(d / 9.0, 0.35, 1.3)
	var v: Vector3 = (cible - depart) / t + Vector3(0, 0.5 * GRAVITE_BOULE * t, 0)
	_boules253.append([b, v, 0.0])
	boules_lancees += 1
	_son253("grelottin_rire", -8.0)


func _tick_boules253(delta: float) -> void:
	if _boules253.is_empty():
		return
	var cible: Vector3 = _cible253()
	var mn: Node = _main253()
	var gardes: Array = []
	for e in _boules253:
		var b: MeshInstance3D = e[0]
		if not is_instance_valid(b):
			continue
		var v: Vector3 = e[1]
		v.y -= GRAVITE_BOULE * delta
		b.global_position += v * delta
		e[1] = v
		e[2] = float(e[2]) + delta
		var p: Vector3 = b.global_position
		var touche: bool = p.distance_to(cible) < 0.5 or p.distance_to(cible + Vector3(0, 0.45, 0)) < 0.35
		if touche or float(e[2]) > 3.0 or p.y < home.y - 0.4:
			if touche and manager != null:
				manager.hurt_player(1, global_position)
			var cb: Node = mn.get("combat_v28") if mn != null else null
			if cb != null:
				cb.puff(p, Color(0.95, 0.97, 1.0))
			if mn != null and mn.has_method("sfx"):
				mn.sfx("grelottin_pouf", p, -8.0)
			b.queue_free()
			continue
		gardes.append(e)
	_boules253 = gardes


# =================================================================== les coups, le « pouf »

func take_hit(damage: int, from_pos: Vector3) -> void:
	if not SPECS253.has(kind):
		super.take_hit(damage, from_pos)
		return
	if state == "mort":
		return
	hp -= damage
	var away: Vector3 = global_position - from_pos
	away.y = 0.0
	away = away.normalized() if away.length() > 0.01 else -facing
	_knock = away * 3.6
	var mn: Node = _main253()
	var cb: Node = mn.get("combat_v28") if mn != null else null
	if cb != null:
		cb.damage_number(global_position + Vector3.UP * 0.9, damage)
		cb.puff(global_position + Vector3.UP * 0.35, Color(0.95, 0.97, 1.0))
	if hp <= 0:
		_son253("grelottin_pouf", 0.0)
		_die()
		return
	_son253("grelottin_ouille", -2.0)
	state = "recul"
	timer = 0.35
	if has_meta("lancer253"):
		remove_meta("lancer253")


func _mort_tick253(delta: float) -> void:
	_mort253 += delta
	if _mort253 < 0.25 and _g253 != null and is_instance_valid(_g253):
		# « pouf » : il s'aplatit d'un coup
		var c: Node3D = _g253.corps
		c.scale = Vector3(1.0 + _mort253 * 3.0, maxf(0.15, 1.0 - _mort253 * 4.0), 1.0 + _mort253 * 3.0)
	if _mort253 > 1.3 and _boudeur253 == null:
		# … et le voilà qui boude, assis là, le dos tourné
		_boudeur253 = Modele253.new()
		add_child(_boudeur253)
		var bonnet: Color = BONNETS[0]
		if _g253 != null and is_instance_valid(_g253) and _g253.get("_bonnet") != null:
			var bm: Node = (_g253._bonnet as Node3D).get_child(0)
			if bm is MeshInstance3D and (bm as MeshInstance3D).material_override is StandardMaterial3D:
				bonnet = ((bm as MeshInstance3D).material_override as StandardMaterial3D).albedo_color
		_boudeur253.construire(bonnet)
		_boudeur253.bouder()
		_boudeur253.name = "Grelottin_boudeur"
		var vers: Vector3 = _player() - global_position
		vers.y = 0.0
		var dos: Vector3 = -vers.normalized() if vers.length() > 0.1 else facing
		_boudeur253.global_transform = Transform3D(Basis(Vector3.UP, atan2(dos.x, dos.z)), global_position)
		_boudeur253.scale = Vector3.ONE * 0.85
		_son253("grelottin_boude", -4.0)
	if _boudeur253 != null and is_instance_valid(_boudeur253):
		# il tremble un peu de rage
		_boudeur253.corps.rotation.z = sin(_mort253 * 13.0) * 0.03


func boude() -> bool:
	return _boudeur253 != null and is_instance_valid(_boudeur253)


func _exit_tree() -> void:
	for e in _boules253:
		if is_instance_valid(e[0]):
			(e[0] as Node).queue_free()
	_boules253.clear()
	super._exit_tree()


func loot(rng: RandomNumberGenerator) -> Array:
	if not SPECS253.has(kind):
		return super.loot(rng)
	var g: Array = []
	if rng.randf() < 0.7:
		g.append(["piece", rng.randi_range(1, 3)])
	if rng.randf() < 0.2:
		g.append(["eclat_givre", 1])
	for e in get_meta("butin_extra", []):
		g.append(e)
	return g


func alert_text() -> String:
	match kind:
		"grelottin":
			return "Un Grelottin ! Une boule de neige qui glousse… et qui cogne. Quand il s'écrase en tremblant, il va bondir : recule, puis tape-le. Il fait « pouf ». Et il boude."
		"grelottin_lanceur":
			return "Un Grelottin lanceur ! Il garde ses distances et te lance des boules de neige. Fonce sur lui : il déteste ça."
	return super.alert_text()
