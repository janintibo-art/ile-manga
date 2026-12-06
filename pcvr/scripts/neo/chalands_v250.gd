extends Node3D
## V250 : les allées et venues devant les boutiques de Néopolis. Près du joueur (de 8 à 45 m), quelques
## passants sortent d'une boutique ouverte, longent le trottoir et s'en vont ; d'autres arrivent par le
## trottoir et entrent dans une boutique. Ils apparaissent et s'effacent doucement à la porte (on les voit
## aussi de dedans, par la vitrine). Dans la boutique où l'on est, ce sont ses clients à elle
## (boutiques_gens_v250) qui entrent et sortent.
## Ils marchent le long des façades, à 1,3 m du mur (là où l'on a vérifié que les trottoirs sont libres),
## et jamais là où quelque chose gêne (une collision sur le chemin : ce chemin-là n'est pas pris).

const LOURD_V240 := preload("res://scripts/lourd_v240.gd")
const Gens = preload("res://scripts/pnj/maisons_habitants_v81.gd")
const Figurant = preload("res://scripts/pnj/figurant_v81.gd")
const IleScript = preload("res://scripts/ile_neo_v94.gd")
const L250 = preload("res://scripts/neo/boutiques_dedans_v250.gd")
const ROLES := ["homme", "femme", "homme", "femme", "vieux", "vieille", "garcon", "fille"]
const LIGNES := [["Je cherche un cadeau…", "Il ferme à quelle heure, déjà ?"], ["J'ai oublié le pain !", "Encore un sac de plus…"],
	["Les néons sont beaux, ce soir.", "Tu as vu la nouvelle boutique ?"], ["Vite, vite, je suis en retard !", "Il me reste trois courses."]]

var main: Node
var N: Node3D
var B249: Node
var nb_max: int = 7
var actifs: Array = []                    # {f, pts, i, v, etat, t}
var reserve: Array = []                   # figurants cachés, prêts à resservir
var _t: float = 0.0
var _spawn_t: float = 1.0
var _rng := RandomNumberGenerator.new()
var trajets: int = 0                      # combien de passants sont entrés ou sortis (essais)
var _proches: Array = []                 # les boutiques entre 8 et 45 m du joueur (revues toutes les 2 s)
var _proches_t: float = 0.0


func setup(main_node: Node, neo: Node3D) -> void:
	main = main_node
	N = neo
	B249 = neo.get("boutiques_v249")
	name = "Neo_chalands_v250"
	_rng.seed = 250250
	nb_max = 5 if main.get("xr_active") == true else 7


func _process(delta: float) -> void:
	var t240: int = LOURD_V240.t0()
	_corps(delta)
	LOURD_V240.note("chalands_v250", t240)


func _actif() -> bool:
	if main == null or B249 == null or main.get("game_started") != true:
		return false
	var p: Vector3 = main._player_pos_v27()
	return Vector2(p.x - IleScript.CENTER.x, p.z - IleScript.CENTER.z).length() < 280.0 and absf(p.y - IleScript.Y0) < 30.0


func _corps(delta: float) -> void:
	_t += delta
	var actif: bool = _actif()
	if not actif:
		if not actifs.is_empty():
			for a in actifs:
				_ranger(a["f"])
			actifs.clear()
		return
	var p: Vector3 = main._player_pos_v27()
	# ceux qui marchent
	for a in actifs.duplicate():
		var f: Node = a["f"]
		if not is_instance_valid(f) or f.get("npc") == null:
			actifs.erase(a)
			continue
		var npc: Node3D = f.npc
		var pts: Array = a["pts"]
		var i: int = a["i"]
		if i >= pts.size() or npc.global_position.distance_to(p) > 70.0:
			_ranger(f)
			actifs.erase(a)
			trajets += 1
			continue
		var tg: Vector3 = pts[i]
		var p0: Vector3 = npc.global_position
		var dv := Vector3(tg.x - p0.x, 0.0, tg.z - p0.z)
		if dv.length() < 0.1:
			a["i"] = i + 1
			continue
		var st: float = minf(dv.length(), float(a["v"]) * delta)
		npc.global_position = Vector3(p0.x, tg.y, p0.z) + dv.normalized() * st
		f.face_dir = dv.normalized()
		npc.rotation.y = lerp_angle(npc.rotation.y, atan2(dv.x, dv.z), minf(1.0, delta * 8.0))
		# l'apparition et l'effacement, à la porte (au début ou à la fin du trajet)
		var d0: float = npc.global_position.distance_to(pts[0])
		var d1: float = npc.global_position.distance_to(pts[pts.size() - 1])
		_fondu(f, 1.0 - clampf(minf(d0, d1) / 1.2, 0.0, 1.0))
	# les boutiques proches (887 distances, toutes les 2 s : on ne tire plus au hasard dans toute la ville)
	_proches_t -= delta
	if _proches_t <= 0.0:
		_proches_t = 2.0
		_proches.clear()
		var l0: Array = B249.boutiques
		for i0 in range(l0.size()):
			var pr: Vector3 = (l0[i0] as Dictionary)["porte"]
			var d0: float = Vector2(pr.x - p.x, pr.z - p.z).length()
			if d0 >= 8.0 and d0 <= 45.0:
				_proches.append(i0)
	# en faire partir un autre, de temps en temps
	_spawn_t -= delta
	if _spawn_t <= 0.0 and actifs.size() < nb_max:
		_spawn_t = _rng.randf_range(1.2, 3.0)
		_lancer(p)


## Un passant de plus : il sort d'une boutique ouverte (ou il y entre), près du joueur
func _lancer(p: Vector3) -> void:
	var l: Array = B249.boutiques
	if l.is_empty():
		return
	var heure: float = float(main.temps_v56.hour) if main.get("temps_v56") != null else 12.0
	var mv: Node = main.get("maisons_v81")
	var ici: int = int(mv.cur.get("b250", -1)) if mv != null and mv.inside else -1
	if _proches.is_empty():
		return
	for essai in range(8):
		var i: int = int(_proches[_rng.randi() % _proches.size()])
		var bq: Dictionary = l[i]
		if i == ici or not bq.has("f"):
			continue
		var met: String = str(bq["metier"])
		if met in ["ferme", "a_louer"]:
			continue
		var porte: Vector3 = bq["porte"]
		var dist: float = Vector2(porte.x - p.x, porte.z - p.z).length()
		if dist < 8.0 or dist > 45.0:
			continue
		if not L250.ouvert(int((B249.METIERS[met] as Dictionary)["h"]), heure, float(bq["graine"])):
			continue
		var pts: Array = _chemin(bq)
		if pts.is_empty():
			continue
		var f: Node = _figurant()
		if f == null:
			return
		var entre: bool = _rng.randf() < 0.5
		if entre:
			pts.reverse()
		f.npc.global_position = pts[0]
		f.set_pose("marcher", ((pts[1] as Vector3) - (pts[0] as Vector3)).normalized())
		_fondu(f, 1.0)
		_montrer(f, true)
		actifs.append({"f": f, "pts": pts, "i": 1, "v": _rng.randf_range(0.95, 1.3)})
		return


## Le trajet : de la porte, le pas de la porte, puis le long du trottoir (à 1,3 m du mur), d'un côté
static func _droit_libre(esp: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var sb := SphereShape3D.new()
	sb.radius = 0.24
	q.shape = sb
	q.collision_mask = 1
	var n: int = int(ceil(a.distance_to(b) / 0.6))
	for k in range(n + 1):
		q.transform = Transform3D(Basis(), a.lerp(b, float(k) / maxf(1.0, n)) + Vector3.UP * 0.9)
		if not esp.intersect_shape(q, 1).is_empty():
			return false
	return true


func _chemin(bq: Dictionary) -> Array:
	var f: Dictionary = bq["f"]
	var le: Vector3 = f["le_long"]
	var nrm: Vector3 = f["n"]
	var porte: Vector3 = bq["porte"]
	var esp: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var seuil: Vector3 = porte + nrm * 0.35
	var trottoir: Vector3 = porte + nrm * 1.3
	if not _droit_libre(esp, porte + nrm * 0.6, trottoir):
		return []
	var sens: float = 1.0 if _rng.randf() < 0.5 else -1.0
	for k in range(2):
		var s: float = sens * (1.0 if k == 0 else -1.0)
		var long: float = _rng.randf_range(7.0, 14.0)
		var bout: Vector3 = trottoir + le * s * long
		if _droit_libre(esp, trottoir, bout):
			return [seuil, trottoir, bout]
	return []


## Un figurant (de la réserve, ou un nouveau)
func _figurant() -> Node:
	if not reserve.is_empty():
		return reserve.pop_back()
	var role: String = ROLES[_rng.randi() % ROLES.size()]
	var style: String = "neo_android" if _rng.randf() < 0.12 else "neo"
	var prof: Dictionary = Gens.pick(style, role, _rng)
	if prof.is_empty():
		return null
	prof["nom"] = Gens.prenom(style, role, _rng)
	var f: Node = Figurant.spawn(self, main, prof, Vector3(0, -500, 0), Vector3(0, 0, 1), "marcher")
	if f != null:
		f.set("lines", LIGNES[_rng.randi() % LIGNES.size()])
	return f


func _ranger(f: Node) -> void:
	if not is_instance_valid(f):
		return
	_montrer(f, false)
	reserve.append(f)


func _montrer(f: Node, oui: bool) -> void:
	var npc: Node3D = f.get("npc")
	if npc == null:
		return
	npc.visible = oui
	f.process_mode = Node.PROCESS_MODE_INHERIT if oui else Node.PROCESS_MODE_DISABLED
	for k in npc.get_children():
		if k is PhysicsBody3D:
			for cs in k.get_children():
				if cs is CollisionShape3D:
					(cs as CollisionShape3D).set_deferred("disabled", not oui)


func _fondu(f: Node, a: float) -> void:
	var npc: Node3D = f.get("npc")
	if npc == null:
		return
	for g in npc.find_children("*", "GeometryInstance3D", true, false):
		(g as GeometryInstance3D).transparency = a
