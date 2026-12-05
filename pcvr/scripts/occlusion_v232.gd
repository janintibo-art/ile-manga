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
##
## V248 (le grand check-up) : ce qui arrive sous terre APRÈS la pose le troue aussi. Avant, le cache ne
## connaissait que ce qui existait pendant sa construction : un donjon bâti à la première visite (le donjon
## maya de l'Île des Trois Soleils), une cave, une galerie qu'on ajouterait plus tard restaient sous un cache
## plein. Sans conséquence tant que ces lieux sont clos et profonds (on y est transporté : le cache est alors
## au-dessus de tout) ; mais un lieu creusé près de la surface, qu'on regarde par son entrée, aurait vu ses
## objets disparaître. Chaque maillage qui arrive est regardé deux fois (0,6 s puis 20 s plus tard : il a pris
## sa place) ; s'il est sous terre, les carrés du cache au-dessus de lui sont retirés. Le cache ne peut que
## rétrécir : rien de ce qui se voyait ne peut disparaître à cause de cela.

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
# V248 : les trous d'après la pose
const TARD_MS := [600, 20000]           # un maillage arrivé après la pose est regardé 0,6 s puis 20 s plus tard
const TARD_US := 300                    # par image, en millionièmes de seconde
const TARD_POSE_MS := 500               # le cache retaillé est reposé une demi-seconde après le dernier trou
var trous_tard: int = 0                 # objets arrivés après la pose qui ont troué le cache
var trous_tard_qui: Array = []          # les quarante premiers (chemin, place, carrés retirés) : pour le contrôle
var carres_retires: int = 0             # carrés du cache retirés après la pose
var _sommets := PackedVector3Array()    # les quatre coins de chaque carré posé
var _indices := PackedInt32Array()
var _ou: Dictionary = {}                # (x / MAILLE, z / MAILLE) -> le rang du carré encore en place
var _tard: Array = [[], []]             # une file par regard : [maillage, heure (ms)]
var _tard_i: Array = [0, 0]
var _sale: bool = false                 # le cache a été retaillé : à reposer
var _sale_heure: int = 0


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
	if pret:
		_trous_tardifs()
		return
	if main == null or _etape < 0:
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
	# V248 : à partir d'ici, ce qui arrive est noté, et regardé une fois le cache posé
	if not get_tree().node_added.is_connected(_arrive):
		get_tree().node_added.connect(_arrive)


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
		@warning_ignore("integer_division")
		_ou[Vector2i(int(round(x / MAILLE)), int(round(z / MAILLE)))] = base / 4
		sommets.append(Vector3(x, float(q[2]), z))
		sommets.append(Vector3(x + MAILLE, float(q[3]), z))
		sommets.append(Vector3(x, float(q[4]), z + MAILLE))
		sommets.append(Vector3(x + MAILLE, float(q[5]), z + MAILLE))
		indices.append_array(PackedInt32Array([base, base + 1, base + 2, base + 1, base + 3, base + 2]))
	_carres.clear()
	_trous.clear()
	_dalles.clear()
	triangles = indices.size() / 3
	_sommets = sommets
	_indices = indices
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


# =================================================================== V248 : les trous d'après la pose

func _arrive(n: Node) -> void:
	if n is MeshInstance3D:
		(_tard[0] as Array).append([n, Time.get_ticks_msec() + int(TARD_MS[0])])


## Un morceau de personnage (porté par un squelette, accroché à un os) : un habitant rentré chez lui est
## rangé sous terre, ce n'est pas un décor
func _personnage(mi: Node) -> bool:
	var n: Node = mi
	for _k in range(10):
		n = n.get_parent()
		if n == null or n == main:
			return false
		if n is Skeleton3D or n is BoneAttachment3D or str(n.name).begins_with("PNJ_"):
			return true
	return false


func _trous_tardifs() -> void:
	if not _sale and (_tard[0] as Array).is_empty() and (_tard[1] as Array).is_empty():
		return
	var maintenant: int = Time.get_ticks_msec()
	var t0: int = Time.get_ticks_usec()
	# (sur Ysmara, le relief de notre monde n'est pas lisible : on regardera au retour)
	var pl: Variant = main.get("planete_v222") if main != null else null
	var chez_nous: bool = main != null and (pl == null or bool(pl.sur_terre()))
	for f in _tard.size():
		var file: Array = _tard[f]
		if file.is_empty():
			continue
		var i: int = int(_tard_i[f])
		while i < file.size() and int((file[i] as Array)[1]) <= maintenant:
			var g: Variant = (file[i] as Array)[0]
			i += 1
			if is_instance_valid(g):
				if not chez_nous:
					# (ce qui se bâtit sur Ysmara est hors de notre monde : oublié ; le reste attend le retour)
					var ou: Vector3 = (g as Node3D).global_position if (g as Node).is_inside_tree() else Vector3.INF
					if absf(ou.x) <= BORD and absf(ou.z) <= BORD:
						(_tard[TARD_MS.size() - 1] as Array).append([g, maintenant + int(TARD_MS[TARD_MS.size() - 1])])
				else:
					_trouer(g)
					if f + 1 < TARD_MS.size():
						(_tard[f + 1] as Array).append([g, maintenant + int(TARD_MS[f + 1])])
			if Time.get_ticks_usec() - t0 > TARD_US:
				break
		if i >= file.size():
			file.clear()
			i = 0
		elif i > 2048:
			_tard[f] = file.slice(i)
			i = 0
		_tard_i[f] = i
	if _sale and maintenant >= _sale_heure and cache != null:
		_sale = false
		(cache.occluder as ArrayOccluder3D).set_arrays(_sommets, _indices)
		print("ILE_MANGA_V248: le relief qui cache est retaillé : %d objets arrivés sous terre depuis sa pose, %d carrés retirés (il en reste %d triangles)" % [trous_tard, carres_retires, triangles])


## Tout ce qui est arrivé a-t-il été regardé une première fois, et le cache reposé ? (pour les essais)
func a_jour() -> bool:
	return pret and (_tard[0] as Array).is_empty() and not _sale


## Ce maillage est-il sous terre ? Alors les carrés du cache au-dessus de lui (et autour : MARGE_TROU) s'en vont.
func _trouer(g: Variant) -> void:
	if not (g as Node).is_inside_tree() or _ou.is_empty():
		return
	var mi := g as MeshInstance3D
	if mi.mesh == null:
		return
	var b: AABB = mi.global_transform * mi.get_aabb()
	var c: Vector3 = b.get_center()
	if absf(c.x) > BORD or absf(c.z) > BORD or b.size == Vector3.ZERO:
		return
	var sol: float = float(main._height_land_v55(c.x, c.z))
	if sol <= MER:
		return
	var large: float = Vector2(b.size.x, b.size.z).length()
	var dessous: bool = b.end.y < sol - SOUS_TERRE and large < 150.0
	var plonge: bool = b.position.y < sol - PLONGE and b.end.y >= sol - SOUS_TERRE and large < 40.0
	if not (dessous or plonge) or _personnage(mi):
		return
	var m: float = MARGE_TROU if dessous else MARGE_TROU * 0.6
	var x0: float = b.position.x - m
	var x1: float = b.end.x + m
	var z0: float = b.position.z - m
	var z1: float = b.end.z + m
	var retires: int = 0
	for iz in range(int(floor(z0 / MAILLE)) - 1, int(floor(z1 / MAILLE)) + 1):
		if float(iz) * MAILLE > z1 or float(iz + 1) * MAILLE < z0:
			continue
		for ix in range(int(floor(x0 / MAILLE)) - 1, int(floor(x1 / MAILLE)) + 1):
			if float(ix) * MAILLE > x1 or float(ix + 1) * MAILLE < x0:
				continue
			var cle := Vector2i(ix, iz)
			if not _ou.has(cle):
				continue
			# le carré est réduit à un point : il ne cache plus rien (les rangs des autres ne bougent pas)
			var q: int = int(_ou[cle]) * 4
			_ou.erase(cle)
			var coin: Vector3 = _sommets[q]
			_sommets[q + 1] = coin
			_sommets[q + 2] = coin
			_sommets[q + 3] = coin
			retires += 1
	if retires > 0:
		if trous_tard_qui.size() < 40:
			trous_tard_qui.append("%s en %s : %d carrés" % [str(mi.get_path()).right(100), str(c.snapped(Vector3.ONE)), retires])
		trous_tard += 1
		carres_retires += retires
		triangles -= 2 * retires
		_sale = true
		_sale_heure = Time.get_ticks_msec() + TARD_POSE_MS
