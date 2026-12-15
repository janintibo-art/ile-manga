extends Node3D
## V273 : les fonds de Maréa. Jusqu'ici, sous les villages, une calotte de sable, et rien d'autre : la mer était
## vide dessous. Maintenant (le relief : villages.gd, fond_rel et zone_rel) :
##  - sous chaque village, sa lagune : du sable clair, des herbiers, des coquillages ;
##  - autour, le récif, un plateau de 7 à 14 m : des « patates » de corail (branchus, cerveaux, tables,
##    gorgones, éponges, anémones) entre des chenaux de sable et des herbiers ; dans les villages du Nord
##    (Froidécume, Tourne-Phare), une forêt de laminaires et des rochers à oursins à la place des coraux ;
##  - à 165 m environ du bord du village, le tombant : une paroi qui plonge, couverte de gorgones et d'éponges ;
##  - au large, les grands fonds : une plaine de sable sombre vers 60 m, des dunes, de rares rochers.
## Comment c'est fait (pour rester léger, en VR aussi) :
##  - le grand fond : un seul maillage grossier (25 m), toute la mer, posé un peu plus bas que le vrai fond
##    (il ne se voit que là où le fond fin n'est pas : au loin) ; bâti pendant le voyage, une bande par image ;
##  - le fond fin : des carreaux de 64 m (une maille de 2 m) autour du joueur, 5 × 5, bâtis à la demande,
##    quelques millisecondes par image au plus ;
##  - le décor : un MultiMesh par sorte (un appel de dessin chacun), pour les 3 × 3 carreaux autour du joueur ;
##    chaque carreau tire toujours le même décor (sa graine) ;
##  - la vie : les bancs et les crabes qui accompagnent le plongeur (vie_ambiante_v202), les mêmes que chez nous.
## Les maillages des coraux, des algues, des rochers viennent de fond_marin_v55 (le fond de chez nous).

const Villages = preload("res://scripts/planete_v268/villages.gd")
const FondV55 = preload("res://scripts/fond_marin_v55.gd")
const Rocks = preload("res://scripts/rocks_v26.gd")
const VieAmbiante = preload("res://scripts/vie_ambiante_v202.gd")
const MER: float = -0.42
const CH: float = 64.0                  # un carreau de fond fin (m)
const CELL: float = 2.0                 # sa maille
const N: int = 32                       # CH / CELL
const PORTEE_SOL: int = 2               # 5 × 5 carreaux de fond fin
const PORTEE_DECOR: int = 1             # 3 × 3 carreaux de décor
const GRILLE_PAS: float = 12.5          # la grille des hauteurs du grand fond
const GROS_PAS: float = 25.0
const DEMI: float = 1875.0              # le grand fond : un carré de 3,75 km autour du centre
const SOUS: float = 1.2                 # le grand fond est posé ce qu'il faut plus bas que le fond fin
const BANDE: int = 22                   # lignes de la grille par étape de construction
const BUDGET_US: int = 3000             # le temps par image pour bâtir un carreau (µs)
const DECOR_PAS: float = 1.6            # l'espacement des points tirés pour le décor
const MAX_PAR_SORTE: int = 9000
const NORD := ["nord"]                  # les styles de village aux eaux froides (laminaires, pas de coraux)

var main: Node
var marea: Node
var centre: Vector3
var faits: int = 0                      # étapes de construction faites
var construit: bool = false
var gros: MeshInstance3D                 # le grand fond
var sols: Dictionary = {}               # Vector2i -> MeshInstance3D (le fond fin)
var decors: Dictionary = {}             # Vector2i -> Array (par sorte : PackedFloat32Array, 16 nombres par objet)
var hauteurs: Dictionary = {}           # Vector2i -> PackedFloat32Array : les hauteurs du carreau (avec une maille de bord)
var sortes: Array = []                  # {nom, mesh, mat}
var mmis: Array = []                    # un MultiMeshInstance3D par sorte
var vie: Node3D                         # les bancs autour du plongeur
var carreau: Vector2i = Vector2i(999999, 999999)   # le carreau du joueur
var chantier: Dictionary = {}           # le carreau en cours : {c, etape, h (PackedFloat32Array), i, buf}
var bati_sols: int = 0                  # (pour les tests et les mesures)
var bati_decors: int = 0
var objets: int = 0                     # le décor posé autour du joueur
var _outil: Node3D                      # fond_marin_v55, pour ses maillages (jamais dans l'arbre)
var _sol_mat: ShaderMaterial
var _grille := PackedFloat32Array()
var _gn: int = 0
var _sale: bool = false
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	name = "Fonds_marea"


func setup(m: Node, mr: Node, c: Vector3) -> void:
	main = m
	marea = mr
	centre = c
	position = c


# =================================================================== la construction (pendant le voyage)

static func nb_etapes() -> int:
	var gn: int = int(DEMI * 2.0 / GRILLE_PAS) + 1
	return 1 + int(ceil(float(gn) / BANDE)) + 2


## Une étape de plus : les outils, puis la grille des hauteurs par bandes, puis le grand fond, puis la vie.
func construire_un() -> bool:
	if construit:
		return false
	if faits == 0:
		_outils()
	elif _grille.size() < _gn * _gn:
		var j0: int = _grille.size() / _gn
		for j in range(j0, mini(j0 + BANDE, _gn)):
			var z: float = -DEMI + j * GRILLE_PAS
			for i in range(_gn):
				_grille.append(Villages.fond_rel(-DEMI + i * GRILLE_PAS, z))
	elif gros == null:
		_grand_fond()
	else:
		_la_vie()
		construit = true
	faits += 1
	return not construit


func _outils() -> void:
	_gn = int(DEMI * 2.0 / GRILLE_PAS) + 1
	_grille = PackedFloat32Array()
	_outil = FondV55.new()
	_outil._rng.seed = 27301
	_outil._make_materials()
	_sol_mat = _outil.floor_mat
	var coral: Material = _outil._coral_material()
	var sway: ShaderMaterial = _outil.sway_mat
	var an_mat: ShaderMaterial = sway.duplicate()
	an_mat.set_shader_parameter("use_tex", false)
	an_mat.set_shader_parameter("sway", 0.06)
	an_mat.set_shader_parameter("speed", 1.6)
	an_mat.set_shader_parameter("height_ref", 0.45)
	var kelp_mat: ShaderMaterial = sway.duplicate()
	kelp_mat.set_shader_parameter("sway", 1.4)
	kelp_mat.set_shader_parameter("use_tex", true)
	var herbe_mat: ShaderMaterial = sway.duplicate()
	herbe_mat.set_shader_parameter("leaf_tex", _outil._tex("res://assets/textures/mer/herbier.png"))
	herbe_mat.set_shader_parameter("sway", 0.35)
	herbe_mat.set_shader_parameter("use_tex", true)
	var roche_mat: Material = Rocks.material(Color(0.5, 0.47, 0.42), 0.7, 0.18)
	var recif_mat: Material = Rocks.material(Color(0.66, 0.52, 0.54), 0.3, 0.3)
	var petit := StandardMaterial3D.new()
	petit.vertex_color_use_as_albedo = true
	petit.roughness = 0.7
	petit.cull_mode = BaseMaterial3D.CULL_DISABLED
	var pal: Array = _outil._coral_colors()
	# (l'ordre compte : les indices servent dans _tirer)
	_sorte("branchu_violet", _outil._staghorn(pal[0][0], pal[0][1]), coral)          # 0
	_sorte("branchu_orange", _outil._staghorn(pal[1][0], pal[1][1]), coral)          # 1
	_sorte("branchu_bleu", _outil._staghorn(pal[3][0], pal[3][1]), coral)            # 2
	_sorte("branchu_rose", _outil._staghorn(pal[4][0], pal[4][1]), coral)            # 3
	_sorte("cerveau_ocre", _outil._brain(Color(0.86, 0.74, 0.42), Color(0.5, 0.4, 0.22)), coral)   # 4
	_sorte("cerveau_vert", _outil._brain(Color(0.62, 0.8, 0.55), Color(0.34, 0.48, 0.3)), coral)  # 5
	_sorte("table", _outil._table(Color(0.55, 0.62, 0.48)), coral)                   # 6
	_sorte("gorgone_rouge", _outil._fan(Color(0.75, 0.2, 0.35)), coral)              # 7
	_sorte("gorgone_orange", _outil._fan(Color(0.9, 0.6, 0.2)), coral)               # 8
	_sorte("eponge_orange", _outil._sponge(Color(0.85, 0.45, 0.15)), coral)          # 9
	_sorte("eponge_violette", _outil._sponge(Color(0.55, 0.3, 0.6)), coral)          # 10
	_sorte("anemone", _outil._anemone(Color(0.85, 0.55, 0.7), Color(0.6, 0.95, 0.5)), an_mat)   # 11
	_sorte("laminaire", _outil._kelp_mesh(1.0), kelp_mat)                           # 12
	_sorte("herbier", _outil._grass_mesh(), herbe_mat)                               # 13
	_sorte("rocher", Rocks.shape(27310, Vector3(1.0, 0.7, 1.0), 0.55, 0.22, 1.5, 16), roche_mat)    # 14
	_sorte("rocher_recif", Rocks.shape(27311, Vector3(1.0, 0.75, 1.0), 0.45, 0.3, 1.4, 16), recif_mat)   # 15
	_sorte("etoile", _outil._star_mesh(Color(0.9, 0.35, 0.15)), petit)               # 16
	_sorte("etoile_bleue", _outil._star_mesh(Color(0.25, 0.4, 0.85)), petit)         # 17
	_sorte("oursin", _outil._urchin_mesh(), petit)                                   # 18
	_sorte("coquillage", _outil._shell_mesh(Color(0.92, 0.82, 0.7)), petit)          # 19


func _sorte(nom: String, mesh: Mesh, mat: Material) -> void:
	sortes.append({"nom": nom, "mesh": mesh, "mat": mat, "aabb": mesh.get_aabb()})
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = 0
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "Fond_%s" % nom
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.custom_aabb = AABB(Vector3(-DEMI - 200.0, -90.0, -DEMI - 200.0), Vector3(DEMI * 2.0 + 400.0, 92.0, DEMI * 2.0 + 400.0))
	add_child(mmi)
	mmis.append(mmi)


## La couleur du fond pour son shader (fond_marin_v55) : r la roche, g la lumière (les creux et la profondeur
## l'assombrissent), b un bruit.
func _couleur(x: float, z: float, h: float, pente: float, zone: String) -> Color:
	var prof: float = MER - h
	var lum: float = clampf(1.15 - prof / 55.0, 0.32, 1.0)
	var roche: float = clampf((pente - 0.22) * 3.5, 0.0, 1.0)
	if zone == "recif":
		roche = maxf(roche, smoothstep(0.56, 0.72, Villages.bruit(x / 23.0 + 7.0, z / 23.0 + 3.0)))
	elif zone == "large":
		roche *= 0.6
	var n: float = sin(x * 0.07 + 1.3) * cos(z * 0.061) * 0.5 + 0.5
	return Color(roche, lum, n, 1.0)


## Le grand fond : un maillage de 25 m sur toute la mer, chaque sommet au plus bas des hauteurs voisines,
## et SOUS plus bas encore (le fond fin, quand il est là, le cache tout à fait).
func _grand_fond() -> void:
	var m: int = int(DEMI * 2.0 / GROS_PAS) + 1
	var pas: int = int(GROS_PAS / GRILLE_PAS)
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var hs := PackedFloat32Array()
	hs.resize(m * m)
	for j in range(m):
		for i in range(m):
			var gi: int = i * pas
			var gj: int = j * pas
			var lo: float = INF
			for dj in range(-1, 2):
				for di in range(-1, 2):
					var a: int = clampi(gi + di, 0, _gn - 1)
					var b: int = clampi(gj + dj, 0, _gn - 1)
					lo = minf(lo, _grille[b * _gn + a])
			hs[j * m + i] = lo - SOUS
	for j in range(m):
		for i in range(m):
			var x: float = -DEMI + i * GROS_PAS
			var z: float = -DEMI + j * GROS_PAS
			var h: float = hs[j * m + i]
			var hx: float = hs[j * m + mini(i + 1, m - 1)] - hs[j * m + maxi(i - 1, 0)]
			var hz: float = hs[mini(j + 1, m - 1) * m + i] - hs[maxi(j - 1, 0) * m + i]
			var nrm := Vector3(-hx, 2.0 * GROS_PAS, -hz).normalized()
			verts.append(Vector3(x, h, z))
			norms.append(nrm)
			uvs.append(Vector2(x, z) / 6.0)
			cols.append(_couleur(x, z, h, 1.0 - nrm.y, "large" if h < Villages.GRANDS_FONDS + 14.0 else "recif"))
	for j in range(m - 1):
		for i in range(m - 1):
			var a2: int = j * m + i
			idx.append_array([a2, a2 + 1, a2 + m, a2 + 1, a2 + m + 1, a2 + m])
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	gros = MeshInstance3D.new()
	gros.name = "Grand_fond_marea"
	gros.mesh = mesh
	gros.material_override = _sol_mat
	gros.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(gros)


func _la_vie() -> void:
	var mer: Node = main.get("mer_v55") if main != null else null
	var vie55: Variant = mer.get("vie") if mer != null else null
	if vie55 == null or vie55.get("_fish_mesh") == null:
		return
	vie = VieAmbiante.new()
	add_child(vie)
	vie.build(main, mer, vie55)
	vie.name = "Vie_ambiante_marea"


# =================================================================== chaque image

## Le joueur est à « p » (monde) : on bâtit ce qui manque autour de lui, quelques millisecondes au plus.
func tick(_delta: float, p: Vector3) -> void:
	if not construit:
		return
	var rel: Vector3 = p - centre
	var c := Vector2i(floori(rel.x / CH), floori(rel.z / CH))
	if c != carreau:
		carreau = c
		_oublier()
		_sale = true
	var t0: int = Time.get_ticks_usec()
	while Time.get_ticks_usec() - t0 < BUDGET_US:
		if chantier.is_empty():
			var suivant: Variant = _a_faire()
			if suivant == null:
				break
			chantier = {"c": suivant, "etape": "sol" if not sols.has(suivant) else "decor", "h": PackedFloat32Array(), "i": 0, "buf": []}
		_avancer()
	if _sale and chantier.is_empty() or _sale and _tous_decors():
		_poser_decor()


## Le carreau à bâtir ensuite (le plus proche du joueur d'abord) : son fond, puis son décor.
func _a_faire() -> Variant:
	var meilleur: Variant = null
	var bd: int = 999
	for dj in range(-PORTEE_SOL, PORTEE_SOL + 1):
		for di in range(-PORTEE_SOL, PORTEE_SOL + 1):
			var c := carreau + Vector2i(di, dj)
			var d: int = maxi(absi(di), absi(dj))
			var manque: bool = not sols.has(c) or (d <= PORTEE_DECOR and not decors.has(c))
			if manque and d < bd:
				bd = d
				meilleur = c
	return meilleur


func _tous_decors() -> bool:
	for dj in range(-PORTEE_DECOR, PORTEE_DECOR + 1):
		for di in range(-PORTEE_DECOR, PORTEE_DECOR + 1):
			if not decors.has(carreau + Vector2i(di, dj)):
				return false
	return true


## On oublie ce qui est trop loin (le fond fin au-delà de la portée, le décor au-delà de la sienne + 1).
func _oublier() -> void:
	for c in sols.keys():
		var v: Vector2i = c - carreau
		if maxi(absi(v.x), absi(v.y)) > PORTEE_SOL + 1:
			(sols[c] as Node).queue_free()
			sols.erase(c)
			hauteurs.erase(c)
	for c2 in decors.keys():
		var v2: Vector2i = c2 - carreau
		if maxi(absi(v2.x), absi(v2.y)) > PORTEE_DECOR + 1:
			decors.erase(c2)
	if not chantier.is_empty():
		var v3: Vector2i = (chantier["c"] as Vector2i) - carreau
		if maxi(absi(v3.x), absi(v3.y)) > PORTEE_SOL:
			chantier = {}


## Un morceau du carreau en chantier : ses hauteurs (une ligne à la fois), son maillage, puis son décor.
func _avancer() -> void:
	var c: Vector2i = chantier["c"]
	var x0: float = c.x * CH
	var z0: float = c.y * CH
	if chantier["etape"] == "sol":
		var h: PackedFloat32Array = chantier["h"]
		var m: int = N + 3                  # une maille de plus de chaque côté (pour les normales)
		var j: int = h.size() / m
		if j < m:
			var z: float = z0 + (j - 1) * CELL
			for i in range(m):
				h.append(Villages.fond_rel(x0 + (i - 1) * CELL, z))
			chantier["h"] = h
			return
		_sol(c, h)
		var v: Vector2i = c - carreau
		if maxi(absi(v.x), absi(v.y)) <= PORTEE_DECOR and not decors.has(c):
			chantier["etape"] = "decor"
			chantier["i"] = 0
			chantier["buf"] = []
			for _k in range(sortes.size()):
				chantier["buf"].append(PackedFloat32Array())
		else:
			chantier = {}
		return
	# le décor : une ligne de points à la fois
	if chantier["buf"].is_empty():
		for _k2 in range(sortes.size()):
			chantier["buf"].append(PackedFloat32Array())
	var nl: int = int(CH / DECOR_PAS)
	var jl: int = chantier["i"]
	if jl == 0:
		_rng.seed = hash(Vector3i(c.x, c.y, 273))
	if jl < nl:
		for il in range(nl):
			var x: float = x0 + (il + _rng.randf()) * DECOR_PAS
			var z2: float = z0 + (jl + _rng.randf()) * DECOR_PAS
			_tirer(x, z2, chantier["buf"], hauteurs[c], c)
		chantier["i"] = jl + 1
		return
	decors[c] = chantier["buf"]
	bati_decors += 1
	chantier = {}
	var v4: Vector2i = c - carreau
	if maxi(absi(v4.x), absi(v4.y)) <= PORTEE_DECOR:
		_sale = true


func _sol(c: Vector2i, h: PackedFloat32Array) -> void:
	var m: int = N + 3
	var x0: float = c.x * CH
	var z0: float = c.y * CH
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var tans := PackedFloat32Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var rocher: Vector2 = Villages.VILLAGES[Villages.VILLAGES.size() - 1]["pos"]
	for j in range(N + 1):
		for i in range(N + 1):
			var x: float = x0 + i * CELL
			var z: float = z0 + j * CELL
			var g: int = (j + 1) * m + (i + 1)
			var hh: float = h[g]
			var hx: float = h[g + 1] - h[g - 1]
			var hz: float = h[g + m] - h[g - m]
			var nrm := Vector3(-hx, 2.0 * CELL, -hz).normalized()
			var tan := Vector3(2.0 * CELL, hx, 0.0).normalized()
			verts.append(Vector3(x, hh, z))
			norms.append(nrm)
			tans.append_array([tan.x, tan.y, tan.z, 1.0])
			uvs.append(Vector2(x, z) / 6.0)
			cols.append(_couleur(x, z, hh, 1.0 - nrm.y, _zone_vite(x, z, hh)))
	for j2 in range(N):
		for i2 in range(N):
			# (sous le rocher de Tourne-Phare, sa roche suffit)
			if Vector2(x0 + (i2 + 0.5) * CELL, z0 + (j2 + 0.5) * CELL).distance_to(rocher) < 15.0:
				continue
			var a: int = j2 * (N + 1) + i2
			idx.append_array([a, a + 1, a + N + 1, a + 1, a + N + 2, a + N + 1])
	var mi := MeshInstance3D.new()
	mi.name = "Fond_%d_%d" % [c.x, c.y]
	if not idx.is_empty():
		var arr: Array = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = verts
		arr[Mesh.ARRAY_NORMAL] = norms
		arr[Mesh.ARRAY_TANGENT] = tans
		arr[Mesh.ARRAY_TEX_UV] = uvs
		arr[Mesh.ARRAY_COLOR] = cols
		arr[Mesh.ARRAY_INDEX] = idx
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		mi.mesh = mesh
	mi.material_override = _sol_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	sols[c] = mi
	hauteurs[c] = h
	bati_sols += 1


## La zone sans chercher le village : d'après la hauteur (pour la couleur du fond).
func _zone_vite(_x: float, _z: float, h: float) -> String:
	if h < Villages.GRANDS_FONDS + 14.0:
		return "large"
	if h > -6.0:
		return "lagune"
	return "recif"


## Un point du décor : ce qui pousse là, selon la zone, la profondeur, la pente et le village (chaud ou froid).
func _tirer(x: float, z: float, buf: Array, hc: PackedFloat32Array, c: Vector2i) -> void:
	# (la hauteur et la pente du maillage lui-même, pas du relief exact : rien ne flotte au-dessus d'une maille)
	var lx: float = (x - c.x * CH) / CELL
	var lz: float = (z - c.y * CH) / CELL
	var h: float = _sur_maille(hc, lx, lz)
	var prof: float = MER - h
	if prof < 1.6:
		return
	var zr: Array = Villages.zone_rel(x, z)
	var zone: String = zr[0]
	var froid: bool = str(Villages.VILLAGES[int(zr[1])]["style"]) in NORD
	var r: float = _rng.randf()
	var sorte: int = -1
	var taille: float = 1.0
	var haut: float = 1.0
	match zone:
		"lagune":
			if r < 0.3:
				sorte = 13
				taille = _rng.randf_range(0.7, 1.3)
			elif r < 0.315:
				sorte = 19
			elif r < 0.325:
				sorte = 16
		"recif":
			var bosse: float = Villages.bruit(x / 23.0 + 7.0, z / 23.0 + 3.0)
			if froid:
				if r < 0.16 and prof > 4.0:
					sorte = 12
					haut = clampf(_rng.randf_range(0.45, 0.85) * prof, 3.0, prof - 1.5)
				elif r < 0.2:
					sorte = 14
					taille = _rng.randf_range(0.8, 3.0)
				elif r < 0.24:
					sorte = 18
				elif r < 0.26:
					sorte = 17
				elif r < 0.28:
					sorte = 10
				elif r < 0.36 and bosse < 0.45:
					sorte = 13
			elif bosse > 0.47:
				if r < 0.3:
					sorte = _rng.randi() % 4
					taille = _rng.randf_range(0.8, 2.0)
				elif r < 0.36:
					sorte = 4 + _rng.randi() % 2
					taille = _rng.randf_range(1.2, 3.0)
				elif r < 0.4:
					sorte = 6
					taille = _rng.randf_range(1.0, 2.4)
				elif r < 0.44:
					sorte = 7 + _rng.randi() % 2
					taille = _rng.randf_range(0.8, 1.8)
				elif r < 0.48:
					sorte = 9 + _rng.randi() % 2
					taille = _rng.randf_range(0.8, 1.6)
				elif r < 0.52:
					sorte = 11
				elif r < 0.56:
					sorte = 15
					taille = _rng.randf_range(1.4, 3.2)
				elif r < 0.58:
					sorte = 16 + _rng.randi() % 3
			else:
				if r < 0.28:
					sorte = 13
					taille = _rng.randf_range(0.7, 1.4)
				elif r < 0.3:
					sorte = 19
				elif r < 0.31:
					sorte = 16
		"tombant":
			if r < 0.08:
				sorte = 7 + _rng.randi() % 2
				taille = _rng.randf_range(1.0, 2.2)
			elif r < 0.16:
				sorte = 9 + _rng.randi() % 2
				taille = _rng.randf_range(0.9, 2.0)
			elif r < 0.22:
				sorte = 15 if not froid else 14
				taille = _rng.randf_range(1.5, 3.5)
			elif r < 0.27 and froid and prof < 22.0:
				sorte = 12
				haut = clampf(_rng.randf_range(0.4, 0.7) * prof, 3.0, prof - 1.5)
		"large":
			if r < 0.008:
				sorte = 9 + _rng.randi() % 2
				taille = _rng.randf_range(1.0, 2.2)
			elif r < 0.02:
				sorte = 14
				taille = _rng.randf_range(1.0, 4.0)
			elif r < 0.024:
				sorte = 19
	if sorte < 0:
		return
	var b: PackedFloat32Array = buf[sorte]
	if b.size() >= MAX_PAR_SORTE * 16:
		return
	var nrm: Vector3 = _normale_maille(hc, lx, lz)
	if nrm.y < 0.55 and sorte != 7 and sorte != 8 and sorte != 9 and sorte != 10 and sorte != 15:
		return                              # (sur une paroi raide : seulement gorgones, éponges et roche)
	var up: Vector3 = nrm.lerp(Vector3.UP, 0.6 if sorte != 12 and sorte != 13 else 0.9).normalized()
	var right: Vector3 = up.cross(Vector3.FORWARD).normalized()
	var fwd: Vector3 = right.cross(up).normalized()
	var bas := Basis(right, up, -fwd).rotated(up, _rng.randf() * TAU)
	var o := Vector3(x, h - 0.05, z)
	if sorte == 12:
		bas = Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(_rng.randf_range(0.8, 1.3), haut, _rng.randf_range(0.8, 1.3)))
		o.y = h - 0.1
	elif sorte == 14 or sorte == 15:
		bas = Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(taille * _rng.randf_range(1.0, 1.5), taille * _rng.randf_range(0.55, 0.8), taille))
		o.y = h - taille * 0.25
	else:
		bas = bas.scaled(Vector3.ONE * taille)
	# (rien ne dépasse de l'eau, ni même ne l'effleure)
	if (Transform3D(bas, o) * (sortes[sorte]["aabb"] as AABB)).end.y > MER - 0.5:
		return
	var col := Color(_rng.randf_range(0.85, 1.15), _rng.randf_range(0.85, 1.1), 1.0, _rng.randf())
	b.append_array([bas.x.x, bas.y.x, bas.z.x, o.x, bas.x.y, bas.y.y, bas.z.y, o.y, bas.x.z, bas.y.z, bas.z.z, o.z, col.r, col.g, col.b, col.a])
	buf[sorte] = b


## La hauteur sur le maillage du carreau (ses deux triangles par maille), en mailles depuis son coin.
func _sur_maille(hc: PackedFloat32Array, lx: float, lz: float) -> float:
	var m: int = N + 3
	var i: int = clampi(int(floorf(lx)), 0, N - 1)
	var j: int = clampi(int(floorf(lz)), 0, N - 1)
	var fx: float = clampf(lx - i, 0.0, 1.0)
	var fz: float = clampf(lz - j, 0.0, 1.0)
	var h00: float = hc[(j + 1) * m + i + 1]
	var h10: float = hc[(j + 1) * m + i + 2]
	var h01: float = hc[(j + 2) * m + i + 1]
	var h11: float = hc[(j + 2) * m + i + 2]
	# (les triangles : [00, 10, 01] et [10, 11, 01])
	if fx + fz <= 1.0:
		return h00 + (h10 - h00) * fx + (h01 - h00) * fz
	return h11 + (h01 - h11) * (1.0 - fx) + (h10 - h11) * (1.0 - fz)


func _normale_maille(hc: PackedFloat32Array, lx: float, lz: float) -> Vector3:
	var hx: float = _sur_maille(hc, lx + 0.4, lz) - _sur_maille(hc, lx - 0.4, lz)
	var hz: float = _sur_maille(hc, lx, lz + 0.4) - _sur_maille(hc, lx, lz - 0.4)
	return Vector3(-hx, 0.8 * CELL, -hz).normalized()


## Le décor des 3 × 3 carreaux autour du joueur, mis dans les MultiMesh (un par sorte).
func _poser_decor() -> void:
	_sale = false
	objets = 0
	for k in range(sortes.size()):
		var tout := PackedFloat32Array()
		for dj in range(-PORTEE_DECOR, PORTEE_DECOR + 1):
			for di in range(-PORTEE_DECOR, PORTEE_DECOR + 1):
				var c := carreau + Vector2i(di, dj)
				if decors.has(c):
					tout.append_array(decors[c][k])
		var mm: MultiMesh = (mmis[k] as MultiMeshInstance3D).multimesh
		mm.instance_count = 0
		mm.instance_count = tout.size() / 16
		if tout.size() > 0:
			mm.buffer = tout
		objets += tout.size() / 16


# =================================================================== pour les autres (la pêche, les tests)

## Tout bâtir autour de « p » d'un coup (les tests, le rendu d'atelier).
func tout_autour(p: Vector3) -> void:
	tick(0.0, p)
	while true:
		if chantier.is_empty():
			var suivant: Variant = _a_faire()
			if suivant == null:
				break
			chantier = {"c": suivant, "etape": "sol" if not sols.has(suivant) else "decor", "h": PackedFloat32Array(), "i": 0, "buf": []}
		_avancer()
	_poser_decor()


## Combien d'objets d'une sorte autour du joueur (le décor posé).
func combien(nom: String) -> int:
	for k in range(sortes.size()):
		if str(sortes[k]["nom"]) == nom:
			return (mmis[k] as MultiMeshInstance3D).multimesh.instance_count
	return 0
