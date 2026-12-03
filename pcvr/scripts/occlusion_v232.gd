extends Node

## V232 : ce que le relief cache n'est pas dessiné — et c'est le processeur qui en décide.
##
## Mesuré au casque : à 36 images par seconde, le cœur principal du processeur ne travaille que 4 ms par image
## (il a droit à 14), et les autres cœurs ne font presque rien : c'est le rendu qui ne suit pas. Or, dans une
## ville, un tiers à la moitié des objets « affichables » sont derrière une colline, une falaise, le flanc de
## l'île (mesuré : 31 % à Port-Boucan, 54 % à Montjoie, 60 % à Larsen, 13 % au village). Le moteur ne le sait
## pas : il les prépare et les envoie tous à la carte graphique.
##
## Ici, on lui donne un « cache » : une copie grossière du relief des îles (un point tous les 10 m), posée un
## peu SOUS le vrai sol. À chaque image, le moteur regarde (sur plusieurs cœurs du processeur) ce que ce cache
## masque entièrement vu d'où l'on est, et ne le dessine pas. Rien d'autre ne change à l'image.
##
## Le cache est prudent : chaque point est au plus bas du sol dans un rayon de 10 m, moins 75 cm (il est
## partout sous le vrai sol) ; il n'existe que là où le sol est vraiment plein (un rayon vertical doit toucher
## le sol : un puits, une faille, une entrée de grotte font un trou dans le cache) ; il est troué au-dessus de
## tout ce qui se trouve sous terre (les galeries, les caves, les puits) ; la mer ne cache rien.
##
## Il se construit après le début de la partie, par petits morceaux (2 ms par image) ; il est posé d'un seul
## coup à la fin. Paramètres > « Relief qui cache » : oui / non, pour comparer.

const LOURD_V240 := preload("res://scripts/lourd_v240.gd")
const REGLAGES := "user://reglages_son.cfg"
const BORD := 3200.0                    # m : le monde est fouillé de -BORD à +BORD
const DALLE := 80.0                     # m : par dalles de cette taille
const MAILLE := 10.0                    # m : un point du cache tous les 10 m
const FIN := 5.0                        # m : le sol est sondé tous les 5 m
const SOUS := 0.75                      # m : le cache est posé à cette profondeur sous le sol le plus bas alentour
const MER := 0.6                        # m : en dessous, c'est la mer (elle ne cache rien)
const BUDGET_US := 2000                 # par image, en millionièmes de seconde
const APRES := 4.0                      # s après le début de la partie
const SOUS_TERRE := 2.0                 # m : un objet dont le dessus est à plus de 2 m sous le sol est « sous terre »
const PLONGE := 4.0                     # m : un objet qui s'enfonce de plus de 4 m est un puits, une cave, une faille
const MARGE_TROU := 15.0                # m : le trou dans le cache, autour d'un objet sous terre

var main: Node
var actif: bool = true
var pret: bool = false
var triangles: int = 0
var dalles_terre: int = 0
var trous_sol: int = 0                  # points où le sol n'était pas plein
var trous_objets: int = 0               # objets sous terre qui ont troué le cache
var ms_total: float = 0.0
var cache: OccluderInstance3D
var _etape: int = 0
var _attente: float = 0.0
var _dalles: Array = []                 # [x0, z0] des dalles qui portent de la terre
var _i: int = 0
var _carres: Array = []                 # [x, z, y00, y10, y01, y11] : les carrés du cache
var _objets: Array = []
var _trous: Array = []                  # Rect2 (x, z) à retirer du cache


func setup(main_node: Node) -> void:
	main = main_node
	name = "Occlusion_v232"
	var cfg := ConfigFile.new()
	if cfg.load(REGLAGES) == OK:
		actif = bool(cfg.get_value("image", "relief_cache", true))


func libelle() -> String:
	return "Relief qui cache : oui" if actif else "Relief qui cache : non"


func basculer() -> void:
	actif = not actif
	var cfg := ConfigFile.new()
	cfg.load(REGLAGES)
	cfg.set_value("image", "relief_cache", actif)
	cfg.save(REGLAGES)
	appliquer()
	print("ILE_MANGA_V232: le relief qui cache : ", "oui" if actif else "non", " (changé dans le menu)")


func appliquer() -> void:
	var vp: Viewport = get_viewport()
	if vp != null:
		vp.use_occlusion_culling = actif and pret
	if cache != null:
		cache.visible = actif


## Le sol est-il plein en (x, z) ? Un rayon vertical, d'un peu au-dessus du sol à 5 m dessous, doit toucher.
func _plein(espace: PhysicsDirectSpaceState3D, x: float, z: float, plancher: float) -> bool:
	var h: float = float(main._height_land_v55(x, z))
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, h + 1.2, z), Vector3(x, h - 5.0, z))
	var r: Dictionary = espace.intersect_ray(q)
	return not r.is_empty() and float((r["position"] as Vector3).y) >= plancher


func _physics_process(delta: float) -> void:
	# V240 : le chrono de la tâche (lu par la sonde du casque ; il ne change rien)
	var t240: int = LOURD_V240.t0()
	_physics_process_corps_v240(delta)
	LOURD_V240.note("relief_qui_cache", t240)


func _physics_process_corps_v240(delta: float) -> void:
	if pret or main == null or _etape < 0:
		return
	if _etape == 0:
		if not bool(main.get("game_started")):
			return
		# (sur Ysmara, le relief de notre monde n'est pas lisible : on attend d'être chez nous)
		var pl: Variant = main.get("planete_v222")
		if pl != null and not bool(pl.sur_terre()):
			return
		_attente += delta
		if _attente < APRES:
			return
		_etape = 1
		_i = 0
	# (parti pour Ysmara pendant la construction : notre monde dort, son sol ne répond plus ; on attend)
	var pl2: Variant = main.get("planete_v222")
	if pl2 != null and not bool(pl2.sur_terre()):
		return
	var t0: int = Time.get_ticks_usec()
	match _etape:
		1:
			_chercher_la_terre(t0)
		2:
			_tailler(t0)
		3:
			_chercher_dessous(t0)
		4:
			_poser()
	ms_total += float(Time.get_ticks_usec() - t0) / 1000.0


## 1. Quelles dalles portent de la terre ? (25 sondes par dalle)
func _chercher_la_terre(t0: int) -> void:
	var n: int = int(2.0 * BORD / DALLE)
	while _i < n * n:
		var x0: float = -BORD + float(_i % n) * DALLE
		var z0: float = -BORD + float(_i / n) * DALLE
		_i += 1
		var terre: bool = false
		for k in range(25):
			if float(main._height_land_v55(x0 + float(k % 5) * DALLE * 0.25, z0 + float(k / 5) * DALLE * 0.25)) > MER + SOUS:
				terre = true
				break
		if terre:
			_dalles.append([x0, z0])
		if Time.get_ticks_usec() - t0 > BUDGET_US:
			return
	dalles_terre = _dalles.size()
	_etape = 2
	_i = 0


## 2. Chaque dalle : le sol sondé tous les 5 m (une rangée de sondes par tour : pas d'à-coup), une maille
## au-delà de ses bords ; puis ses points (au plus bas alentour, moins SOUS), gardés si le sol y est plein et
## hors de l'eau ; un carré du cache là où ses quatre coins sont gardés.
var _rangee: int = 0
var _fin := PackedFloat32Array()


func _tailler(t0: int) -> void:
	var espace: PhysicsDirectSpaceState3D = (main as Node3D).get_world_3d().direct_space_state
	var n: int = int(DALLE / MAILLE)
	var k: int = int(MAILLE / FIN)
	var nf: int = n * k + 1 + 2 * k           # les sondes d'une rangée (avec la marge d'une maille de chaque côté)
	while _i < _dalles.size():
		var x0: float = float(_dalles[_i][0])
		var z0: float = float(_dalles[_i][1])
		if _rangee == 0:
			_fin.resize(nf * nf)
		if _rangee < nf:
			var zf: float = z0 + float(_rangee - k) * FIN
			for i in range(nf):
				_fin[_rangee * nf + i] = float(main._height_land_v55(x0 + float(i - k) * FIN, zf))
			_rangee += 1
		else:
			_rangee = 0
			_i += 1
			var ys := PackedFloat32Array()
			ys.resize((n + 1) * (n + 1))
			for j in range(n + 1):
				for i2 in range(n + 1):
					var y: float = INF
					for dz in range(2 * k + 1):
						for dx in range(2 * k + 1):
							y = minf(y, _fin[(j * k + dz) * nf + i2 * k + dx])
					y -= SOUS
					if y <= MER:
						y = -INF
					elif not _plein(espace, x0 + i2 * MAILLE, z0 + j * MAILLE, y):
						y = -INF
						trous_sol += 1
					ys[j * (n + 1) + i2] = y
			for j2 in range(n):
				for i3 in range(n):
					var a: float = ys[j2 * (n + 1) + i3]
					var b: float = ys[j2 * (n + 1) + i3 + 1]
					var c: float = ys[(j2 + 1) * (n + 1) + i3]
					var d: float = ys[(j2 + 1) * (n + 1) + i3 + 1]
					if a > -1e9 and b > -1e9 and c > -1e9 and d > -1e9:
						_carres.append([x0 + i3 * MAILLE, z0 + j2 * MAILLE, a, b, c, d])
		if Time.get_ticks_usec() - t0 > BUDGET_US:
			return
	_etape = 3
	_i = 0
	_objets = main.find_children("*", "MeshInstance3D", true, false)


## 3. Ce qui est sous terre (une galerie, une cave) ou s'y enfonce (un puits, une faille) troue le cache.
func _chercher_dessous(t0: int) -> void:
	while _i < _objets.size():
		var g: Variant = _objets[_i]
		_i += 1
		if not is_instance_valid(g) or not (g as Node).is_inside_tree():
			continue
		var mi := g as MeshInstance3D
		if mi.mesh == null:
			continue
		var b: AABB = mi.global_transform * mi.get_aabb()
		var c: Vector3 = b.get_center()
		if absf(c.x) > BORD or absf(c.z) > BORD:
			continue
		var sol: float = float(main._height_land_v55(c.x, c.z))
		if sol <= MER:
			continue
		var large: float = Vector2(b.size.x, b.size.z).length()
		var dessous: bool = b.end.y < sol - SOUS_TERRE and large < 150.0
		var plonge: bool = b.position.y < sol - PLONGE and b.end.y >= sol - SOUS_TERRE and large < 40.0
		if dessous or plonge:
			var m: float = MARGE_TROU if dessous else MARGE_TROU * 0.6
			_trous.append(Rect2(b.position.x - m, b.position.z - m, b.size.x + 2.0 * m, b.size.z + 2.0 * m))
			trous_objets += 1
		if (_i & 63) == 0 and Time.get_ticks_usec() - t0 > BUDGET_US:
			return
	_objets.clear()
	_etape = 4


## 4. Le cache, posé d'un seul coup (le moteur ne range ses caches qu'une fois).
func _poser() -> void:
	# les trous, rangés par dalle de 80 m pour ne pas tout comparer à tout
	var par_case: Dictionary = {}
	for t in _trous:
		var r: Rect2 = t
		for cz in range(int(floor(r.position.y / DALLE)), int(floor(r.end.y / DALLE)) + 1):
			for cx in range(int(floor(r.position.x / DALLE)), int(floor(r.end.x / DALLE)) + 1):
				var cle := Vector2i(cx, cz)
				if not par_case.has(cle):
					par_case[cle] = []
				(par_case[cle] as Array).append(r)
	var sommets := PackedVector3Array()
	var indices := PackedInt32Array()
	for q in _carres:
		var x: float = float(q[0])
		var z: float = float(q[1])
		var carre := Rect2(x, z, MAILLE, MAILLE)
		var troue: bool = false
		for r2 in par_case.get(Vector2i(int(floor(x / DALLE)), int(floor(z / DALLE))), []):
			if (r2 as Rect2).intersects(carre, true):
				troue = true
				break
		if troue:
			continue
		var base: int = sommets.size()
		sommets.append(Vector3(x, float(q[2]), z))
		sommets.append(Vector3(x + MAILLE, float(q[3]), z))
		sommets.append(Vector3(x, float(q[4]), z + MAILLE))
		sommets.append(Vector3(x + MAILLE, float(q[5]), z + MAILLE))
		indices.append_array(PackedInt32Array([base, base + 1, base + 2, base + 1, base + 3, base + 2]))
	_carres.clear()
	_trous.clear()
	_dalles.clear()
	triangles = indices.size() / 3
	if triangles > 0:
		var forme := ArrayOccluder3D.new()
		forme.set_arrays(sommets, indices)
		cache = OccluderInstance3D.new()
		cache.name = "Relief_qui_cache"
		cache.occluder = forme
		main.add_child(cache)
	pret = true
	_etape = -1
	appliquer()
	print("ILE_MANGA_V232: le relief qui cache : %d dalles de terre, %d triangles, %d points où le sol n'est pas plein, %d objets sous terre, en %d ms (%s)" % [
		dalles_terre, triangles, trous_sol, trous_objets, int(ms_total), "en service" if actif else "éteint dans les Paramètres"])
