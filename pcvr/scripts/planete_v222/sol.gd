extends Node3D
## V222 : le sol d'Ysmara, la planète plate des Lumens (un disque de 4 km, comme notre monde).
##
## Le relief a été calculé une fois pour toutes (tests/outils/planete_carte.py) et livré avec le jeu :
## data/planete_v222/hauteur.bin (1024 x 1024 hauteurs, 4 m entre deux) et regions.bin (la part de chaque
## région en chaque point : la jungle lumineuse, le désert de cristal, la banquise, les récifs du vide ; le
## reste : le cratère du centre).
##
## Le terrain est dessiné par la carte graphique, en anneaux autour du joueur : 1 m entre deux points sous
## ses pieds, puis 2, 4… jusqu'à 128 m à l'horizon. Chaque anneau est une grille fixe qu'on déplace (par pas
## entiers, sans glisser) ; c'est le shader qui la pose sur le relief. Le coût est le même partout, et il
## est faible : huit grilles de 65 x 65 points. Les collisions : un carré de 128 m autour du joueur, refait
## quand il s'en éloigne. L'eau : une seule surface, que le shader ne montre que là où le sol est sous elle.
## Sous le disque, la roche descend en pointe vers le vide.
##
## « hauteur(x, z) » donne la hauteur partout (monde), la même que celle de l'image et des collisions.

const DOSSIER := "res://data/planete_v222/"
const N := 1024
const TAILLE := 4096.0
const PAS := TAILLE / N            # 4 m
const BAS := -120.0                # le vide
const RAYON := 2000.0
const NIVEAUX := 8
const CASES := 64                  # par côté d'un anneau
const COL_POINTS := 65             # le carré des collisions : 65 x 65 points…
const COL_PAS := 2.0               # … tous les 2 m (128 m de côté)

var centre := Vector3.ZERO          # le centre du disque (monde), à la hauteur de la mer
var hauteurs := PackedFloat32Array()
var regions := PackedByteArray()
var tex_hauteur: ImageTexture
var tex_regions: ImageTexture
var tex_carte: ImageTexture
var bruit: NoiseTexture2D
var pret: bool = false
var _anneaux: Array = []           # [MeshInstance3D, ShaderMaterial, pas]
var _mats: Array = []
var _eau: MeshInstance3D
var _dessous: MeshInstance3D
var _corps: StaticBody3D
var _forme: HeightMapShape3D
var _col_centre := Vector2(INF, INF)
var _col_vise := Vector2.ZERO        # V226 : le carré en cours de calcul
var _col_data := PackedFloat32Array()
var _col_rang: int = 0
var nuit: float = 0.0               # 0 le jour, 1 la nuit (la jungle et les récifs s'illuminent)


static func lire(nom: String, taille: int) -> PackedByteArray:
	var brut: PackedByteArray = FileAccess.get_file_as_bytes(DOSSIER + nom)
	if brut.is_empty():
		push_error("V222 : %s introuvable" % nom)
		return PackedByteArray()
	return brut.decompress(taille, FileAccess.COMPRESSION_DEFLATE)


## Charge la carte (un quart de seconde environ) ; à faire avant tout le reste.
func charger(c: Vector3) -> bool:
	centre = c
	var hb: PackedByteArray = lire("hauteur.bin", N * N * 4)
	var rb: PackedByteArray = lire("regions.bin", N * N * 4)
	var cb: PackedByteArray = lire("carte.bin", 512 * 512 * 4)
	if hb.size() != N * N * 4 or rb.size() != N * N * 4:
		return false
	hauteurs = hb.to_float32_array()
	regions = rb
	tex_hauteur = ImageTexture.create_from_image(Image.create_from_data(N, N, false, Image.FORMAT_RF, hb))
	var ir := Image.create_from_data(N, N, false, Image.FORMAT_RGBA8, rb)
	ir.generate_mipmaps()
	tex_regions = ImageTexture.create_from_image(ir)
	if cb.size() == 512 * 512 * 4:
		var ic := Image.create_from_data(512, 512, false, Image.FORMAT_RGBA8, cb)
		ic.generate_mipmaps()
		tex_carte = ImageTexture.create_from_image(ic)
	bruit = NoiseTexture2D.new()
	bruit.width = 256
	bruit.height = 256
	bruit.seamless = true
	bruit.generate_mipmaps = true
	var fn := FastNoiseLite.new()
	fn.frequency = 0.02
	fn.fractal_octaves = 4
	fn.seed = 222
	bruit.noise = fn
	pret = true
	return true


# =================================================================== la hauteur

## La hauteur du sol (monde) en x, z ; BAS + centre.y dans le vide.
func hauteur(x: float, z: float) -> float:
	return centre.y + hauteur_locale(x - centre.x, z - centre.z)


func hauteur_locale(lx: float, lz: float) -> float:
	if hauteurs.is_empty():
		return BAS
	var fx: float = (lx + TAILLE * 0.5) / PAS - 0.5
	var fz: float = (lz + TAILLE * 0.5) / PAS - 0.5
	if fx < 0.0 or fz < 0.0 or fx > N - 1.001 or fz > N - 1.001:
		return BAS
	var ix: int = int(fx)
	var iz: int = int(fz)
	var tx: float = fx - ix
	var tz: float = fz - iz
	var i: int = iz * N + ix
	var a: float = hauteurs[i]
	var b: float = hauteurs[i + 1]
	var c: float = hauteurs[i + N]
	var d: float = hauteurs[i + N + 1]
	return lerpf(lerpf(a, b, tx), lerpf(c, d, tx), tz)


## La part de chaque région en x, z (monde) : {jungle, desert, glace, recifs, centre} ; vide : tout à 0.
func region(x: float, z: float) -> Dictionary:
	var ix: int = clampi(int((x - centre.x + TAILLE * 0.5) / PAS), 0, N - 1)
	var iz: int = clampi(int((z - centre.z + TAILLE * 0.5) / PAS), 0, N - 1)
	var i: int = (iz * N + ix) * 4
	var r: Dictionary = {"jungle": 0.0, "desert": 0.0, "glace": 0.0, "recifs": 0.0, "centre": 0.0}
	if regions.is_empty():
		return r
	r["jungle"] = regions[i] / 255.0
	r["desert"] = regions[i + 1] / 255.0
	r["glace"] = regions[i + 2] / 255.0
	r["recifs"] = regions[i + 3] / 255.0
	if hauteur(x, z) > centre.y + BAS + 1.0:
		r["centre"] = maxf(0.0, 1.0 - float(r["jungle"]) - float(r["desert"]) - float(r["glace"]) - float(r["recifs"]))
	return r


## La région dominante en x, z : "jungle", "desert", "glace", "recifs", "centre" ou "vide".
func nom_region(x: float, z: float) -> String:
	var r: Dictionary = region(x, z)
	var best: String = "vide"
	var v: float = 0.05
	for k in r:
		if float(r[k]) > v:
			v = float(r[k])
			best = str(k)
	return best


const MATIERES := {"t_sable": "astralys/sable_stellaire.png", "t_sable_n": "astralys/sable_stellaire_n.png",
	"t_mousse": "astralys/mousse_astrale.png", "t_mousse_n": "astralys/mousse_astrale_n.png",
	"t_roche": "astralys/roche_astrale.png", "t_roche_n": "astralys/roche_astrale_n.png", "t_roche_e": "astralys/roche_astrale_e.png",
	"t_givre": "astralys/herbe_lunaire.png", "t_givre_n": "astralys/herbe_lunaire_n.png",
	"t_pierre": "terrain/stone.jpg", "t_pierre_n": "terrain/stone_n.png",
	"t_falaise": "terrain/rock.jpg", "t_falaise_n": "terrain/rock_n.png"}


func dans_le_vide(x: float, z: float) -> bool:
	return hauteur(x, z) < centre.y + BAS + 2.0


# =================================================================== le terrain

## Construit les anneaux, l'eau et le dessous (une seule fois ; ensuite on ne fait que les déplacer).
func construire() -> void:
	if not pret or not _anneaux.is_empty():
		return
	var sh_sol: Shader = load("res://shaders/planete_v222/sol.gdshader")
	for l in range(NIVEAUX):
		var pas_l: float = pow(2.0, l)
		var m := ShaderMaterial.new()
		m.shader = sh_sol
		_regler(m)
		m.set_shader_parameter("pas", pas_l)
		m.set_shader_parameter("trou", 0.0 if l == 0 else 1.0)
		var mi := MeshInstance3D.new()
		mi.name = "Anneau_%d" % l
		mi.mesh = _grille(l > 0)
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if l < 4 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# (la grille est déplacée par le shader : sa boîte doit couvrir tout le relief)
		mi.custom_aabb = AABB(Vector3(-CASES * 0.5, BAS - 60.0, -CASES * 0.5), Vector3(CASES, 720.0, CASES))
		mi.scale = Vector3(pas_l, 1.0, pas_l)
		add_child(mi)
		_anneaux.append([mi, m, pas_l])
		_mats.append(m)
	# l'eau
	var me := ShaderMaterial.new()
	me.shader = load("res://shaders/planete_v222/eau.gdshader")
	_regler(me)
	_eau = MeshInstance3D.new()
	_eau.name = "Eau_ysmara"
	var pm := PlaneMesh.new()
	pm.size = Vector2(TAILLE, TAILLE)
	pm.subdivide_width = 16
	pm.subdivide_depth = 16
	_eau.mesh = pm
	_eau.material_override = me
	_eau.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_eau)
	_eau.global_position = centre
	_mats.append(me)
	# le dessous : la roche descend en pointe vers le vide
	var md := ShaderMaterial.new()
	md.shader = load("res://shaders/planete_v222/dessous.gdshader")
	_regler(md)
	_dessous = MeshInstance3D.new()
	_dessous.name = "Dessous_ysmara"
	_dessous.mesh = _cone()
	_dessous.material_override = md
	_dessous.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_dessous)
	_dessous.global_position = centre
	_mats.append(md)
	# les collisions
	_corps = StaticBody3D.new()
	_corps.name = "Sol_ysmara_collision"
	var cs := CollisionShape3D.new()
	_forme = HeightMapShape3D.new()
	_forme.map_width = COL_POINTS
	_forme.map_depth = COL_POINTS
	cs.shape = _forme
	cs.scale = Vector3(COL_PAS, 1.0, COL_PAS)
	_corps.add_child(cs)
	add_child(_corps)


func _regler(m: ShaderMaterial) -> void:
	m.set_shader_parameter("hauteur", tex_hauteur)
	m.set_shader_parameter("regions", tex_regions)
	m.set_shader_parameter("bruit", bruit)
	m.set_shader_parameter("origine", Vector3(centre.x, centre.y, centre.z))
	m.set_shader_parameter("taille", TAILLE)
	m.set_shader_parameter("bas", BAS)
	# V226 : les matières du jeu (leur grain, leur relief) sur le sol
	for t in MATIERES:
		var chemin: String = "res://assets/textures/" + str(MATIERES[t])
		if ResourceLoader.exists(chemin):
			m.set_shader_parameter(t, load(chemin))
		else:
			m.set_shader_parameter("details", 0.0)


## Une grille de CASES x CASES cases de 1 m (l'anneau l est mis à l'échelle 2^l), centrée ; avec un trou
## au milieu (pour l'anneau plus fin) et une jupe sur le bord (elle descend : pas de fente entre anneaux).
## UV.x = 1 sur la jupe.
func _grille(trou: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h: int = CASES / 2
	# le trou : un peu plus petit que l'anneau intérieur (qui le recouvre toujours, quel que soit son pas)
	var t0: int = h / 2 - 1
	for z in range(-h, h):
		for x in range(-h, h):
			if trou and x >= -t0 and x < t0 and z >= -t0 and z < t0:
				continue
			var a := Vector3(x, 0, z)
			var b := Vector3(x + 1, 0, z)
			var c := Vector3(x, 0, z + 1)
			var d := Vector3(x + 1, 0, z + 1)
			for v in [a, b, c, b, d, c]:
				st.set_uv(Vector2.ZERO)
				st.add_vertex(v)
	# la jupe, tout autour
	var bord: Array = []
	for i in range(-h, h):
		bord.append([Vector3(i, 0, -h), Vector3(i + 1, 0, -h)])
		bord.append([Vector3(h, 0, i), Vector3(h, 0, i + 1)])
		bord.append([Vector3(i + 1, 0, h), Vector3(i, 0, h)])
		bord.append([Vector3(-h, 0, i + 1), Vector3(-h, 0, i)])
	for e in bord:
		var p0: Vector3 = e[0]
		var p1: Vector3 = e[1]
		for v in [[p0, 0.0], [p1, 0.0], [p0, 1.0], [p1, 0.0], [p1, 1.0], [p0, 1.0]]:
			st.set_uv(Vector2(float(v[1]), 0.0))
			st.add_vertex(v[0])
	return st.commit()


## Le dessous du disque : un cône irrégulier, du bord (à la hauteur BAS) vers une pointe 1300 m plus bas.
func _cone() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tours: int = 72
	var etages: int = 10
	for e in range(etages):
		for i in range(tours):
			var pts: Array = []
			for k in [[i, e], [i + 1, e], [i, e + 1], [i + 1, e + 1]]:
				var a: float = TAU * float(k[0]) / tours
				var f: float = float(k[1]) / etages
				var r: float = RAYON * 1.01 * pow(1.0 - f, 0.8) * (1.0 + 0.06 * sin(a * 7.0 + f * 5.0) + 0.04 * sin(a * 17.0))
				pts.append(Vector3(sin(a) * r, BAS + 2.0 - 1300.0 * pow(f, 1.25), -cos(a) * r))
			for idx in [0, 2, 1, 1, 2, 3]:
				st.add_vertex(pts[idx])
	st.generate_normals()
	return st.commit()


## À chaque image (planete_v222 l'appelle) : les anneaux suivent le joueur, les collisions aussi.
func suivre(joueur: Vector3) -> void:
	if _anneaux.is_empty():
		return
	for l in range(_anneaux.size()):
		var a: Array = _anneaux[l]
		var mi: MeshInstance3D = a[0]
		var pas_l: float = a[2]
		# (par pas entiers de deux cases : l'anneau plus large reste aligné sur celui-ci)
		var s: float = pas_l * 2.0
		var px: float = floorf(joueur.x / s) * s
		var pz: float = floorf(joueur.z / s) * s
		mi.global_position = Vector3(px, centre.y, pz)
		# l'anneau ne dessine pas ce que couvre le plus fin (sinon les deux se disputeraient l'image)
		if l > 0:
			var fin: Array = _anneaux[l - 1]
			(a[1] as ShaderMaterial).set_shader_parameter("dedans", Vector3((fin[0] as Node3D).global_position.x, (fin[0] as Node3D).global_position.z, float(CASES) * 0.5 * float(fin[2])))
	var c2 := Vector2(joueur.x, joueur.z)
	# V226 : le carré des collisions se recalcule en cinq images (13 rangées chacune) au lieu d'une seule :
	# au volant du Bourlingueur, à 108 km/h, il change toutes les 0,8 s. (Le tout premier se fait d'un coup.)
	if not _col_data.is_empty() and c2.distance_to(_col_centre) <= 48.0:
		_collisions_suite(13)
	elif c2.distance_to(_col_centre) > 24.0:
		if _col_centre.x == INF or c2.distance_to(_col_centre) > 48.0:
			# (le premier carré, ou une téléportation : d'un coup, on ne doit jamais passer à travers le sol)
			_collisions(c2)
		else:
			var s2: float = COL_PAS * 2.0
			_col_vise = Vector2(roundf(c2.x / s2) * s2, roundf(c2.y / s2) * s2)
			_col_data.resize(COL_POINTS * COL_POINTS)
			_col_rang = 0
			_collisions_suite(13)


func materiaux() -> Array:
	return _mats


func regler_nuit(n: float) -> void:
	nuit = n
	for m in _mats:
		(m as ShaderMaterial).set_shader_parameter("nuit", n)


func _collisions_suite(rangees: int) -> void:
	var h: int = COL_POINTS / 2
	var fin: int = mini(_col_rang + rangees, COL_POINTS)
	for z in range(_col_rang, fin):
		var wz: float = _col_vise.y + (z - h) * COL_PAS - centre.z
		var i: int = z * COL_POINTS
		for x in range(COL_POINTS):
			_col_data[i + x] = hauteur_locale(_col_vise.x + (x - h) * COL_PAS - centre.x, wz)
	_col_rang = fin
	if _col_rang >= COL_POINTS:
		_col_centre = _col_vise
		_forme.map_data = _col_data
		_corps.global_position = Vector3(_col_centre.x, centre.y, _col_centre.y)
		_col_data = PackedFloat32Array()


func _collisions(c2: Vector2) -> void:
	_col_data = PackedFloat32Array()
	var s: float = COL_PAS * 2.0
	_col_centre = Vector2(roundf(c2.x / s) * s, roundf(c2.y / s) * s)
	var data := PackedFloat32Array()
	data.resize(COL_POINTS * COL_POINTS)
	var h: int = COL_POINTS / 2
	var i: int = 0
	for z in range(COL_POINTS):
		for x in range(COL_POINTS):
			var wx: float = _col_centre.x + (x - h) * COL_PAS
			var wz: float = _col_centre.y + (z - h) * COL_PAS
			data[i] = hauteur_locale(wx - centre.x, wz - centre.z)
			i += 1
	_forme.map_data = data
	_corps.global_position = Vector3(_col_centre.x, centre.y, _col_centre.y)
