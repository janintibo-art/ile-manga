extends Node3D
## V222 : le voyage entre notre monde et Ysmara, à bord du Vaisseau des Lumens (vaisseau.gd).
##
## Le vaisseau suit une courbe : il se soulève de son aire, monte tout droit, puis file en grimpant ; à
## 3 500 m, un éclair bleu — « le saut » : à l'aller, notre monde s'endort (planete_v222 l'éteint) et son
## image prend sa place, un disque d'océan et d'îles qui rapetisse derrière nous ; Ysmara se construit
## pendant ce temps. Le vaisseau culmine à 14 km, dans l'espace (le ciel noir, les étoiles), puis descend
## vers Ysmara, traverse son ciel violet et se pose au cratère. Au retour, le même chemin à l'envers : le
## saut a lieu en descendant vers notre monde, qui se réveille.
## Le passager reste debout sous le dôme (dans le casque, il regarde où il veut) ; rien ne se commande.

signal saut                          # le moment de passer d'un monde à l'autre (caché par l'éclair)
signal arrive                        # posé

const Vaisseau = preload("res://scripts/planete_v222/vaisseau.gd")
const ALT_SAUT := 3500.0
const ALT_ESPACE := [2500.0, 7000.0]
const TERRE_CENTRE := Vector3(311.0, 0.0, 495.0)
const TERRE_COTE := 6800.0           # le carré de l'image de notre monde
const TERRE_N := 160

var main: Node
var vaisseau: Node3D
var en_cours: bool = false
var aller: bool = true
var t: float = 0.0
var _pts: Array = []                 # les points de passage
var _temps: Array = []               # l'heure de chaque point
var _t_saut: float = 0.0
var _saut_fait: bool = false
var yaw: float = 0.0
var terre: MeshInstance3D            # notre monde vu de l'espace
var _img_terre: Image
var _ligne: int = 0
var carte_terre_prete: bool = false
var _eclair: MeshInstance3D
var _eclair_t: float = -1.0
var _eclair_parti: bool = false
var _eclair_plein: bool = false
var tenir_eclair: bool = false      # V226 : l'éclair reste plein (le monde se construit derrière)
## V239 : pendant que l'éclair tient (Ysmara se construit derrière), une vraie vue d'Ysmara la nuit, prise
## dans le jeu (Mycélia, les aurores, la lune à anneau) : une toile à 1,5 m devant le regard, qui paraît et
## s'efface avec l'éclair. Seulement à l'aller.
const AFFICHE_SAUT := "res://assets/textures/ui/saut_ysmara.jpg"
var affiche: MeshInstance3D
var _affiche_mat: StandardMaterial3D
var _affiche_txt: Label3D
var _affiche_posee: bool = false


func setup(m: Node) -> void:
	main = m
	vaisseau = Vaisseau.new()
	add_child(vaisseau)
	_eclair = MeshInstance3D.new()
	_eclair.name = "Eclair_du_saut"
	var sm := SphereMesh.new()
	sm.radius = 2.0
	sm.height = 4.0
	sm.radial_segments = 16
	sm.rings = 8
	_eclair.mesh = sm
	var me := StandardMaterial3D.new()
	me.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	me.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	me.cull_mode = BaseMaterial3D.CULL_FRONT
	me.no_depth_test = true
	me.render_priority = 120
	me.albedo_color = Color(0.75, 0.9, 1.0, 0.0)
	_eclair.material_override = me
	_eclair.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_eclair.visible = false
	add_child(_eclair)
	_creer_affiche()


## La texture de l'affiche : importée (le jeu exporté), ou lue directement (une copie d'essai pas encore
## importée) ; null si elle manque (alors l'éclair reste blanc, comme avant).
static func texture_saut() -> Texture2D:
	if ResourceLoader.exists(AFFICHE_SAUT):
		var t: Variant = load(AFFICHE_SAUT)
		if t is Texture2D:
			return t
	var img := Image.load_from_file(ProjectSettings.globalize_path(AFFICHE_SAUT))
	return ImageTexture.create_from_image(img) if img != null and not img.is_empty() else null


func _creer_affiche() -> void:
	var tex: Texture2D = texture_saut()
	if tex == null:
		return
	affiche = MeshInstance3D.new()
	affiche.name = "Affiche_du_saut_v239"
	var q := QuadMesh.new()
	var larg: float = 1.5
	q.size = Vector2(larg, larg * float(tex.get_height()) / maxf(float(tex.get_width()), 1.0))
	affiche.mesh = q
	_affiche_mat = StandardMaterial3D.new()
	_affiche_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_affiche_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_affiche_mat.no_depth_test = true
	_affiche_mat.disable_fog = true
	_affiche_mat.render_priority = 127
	_affiche_mat.albedo_texture = tex
	_affiche_mat.albedo_color = Color(1, 1, 1, 0)
	_affiche_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	affiche.material_override = _affiche_mat
	affiche.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	affiche.visible = false
	_eclair.add_child(affiche)
	_affiche_txt = Label3D.new()
	_affiche_txt.text = "En route pour Ysmara…"
	_affiche_txt.font_size = 40
	_affiche_txt.pixel_size = 0.0018
	_affiche_txt.outline_size = 10
	_affiche_txt.modulate = Color(0.95, 0.85, 1.0, 0)
	_affiche_txt.outline_modulate = Color(0.1, 0.05, 0.2, 0)
	_affiche_txt.no_depth_test = true
	_affiche_txt.render_priority = 127
	_affiche_txt.outline_render_priority = 126
	_affiche_txt.position = Vector3(0, -q.size.y * 0.5 - 0.09, 0)
	affiche.add_child(_affiche_txt)


## V268 : le vaisseau a deux destinations : le nom sous l'affiche, et son image (celle d'Ysmara si elle manque).
func destination(nom: String, image: String) -> void:
	if _affiche_txt != null:
		_affiche_txt.text = "En route pour %s…" % nom
	if _affiche_mat == null:
		return
	var tex: Texture2D = null
	if ResourceLoader.exists(image):
		tex = load(image) as Texture2D
	if tex == null and FileAccess.file_exists(image):
		var img := Image.load_from_file(ProjectSettings.globalize_path(image))
		if img != null and not img.is_empty():
			tex = ImageTexture.create_from_image(img)
	if tex == null:
		tex = texture_saut()
	if tex != null:
		_affiche_mat.albedo_texture = tex


## L'affiche suit l'éclair : posée devant le regard quand il devient plein, du même blanc que lui.
func _regler_affiche(a: float) -> void:
	if affiche == null:
		return
	var montre: bool = aller and a > 0.01 and _eclair_parti
	affiche.visible = montre
	if not montre:
		_affiche_posee = false
		return
	if not _affiche_posee:
		_affiche_posee = true
		var cam: Camera3D = get_viewport().get_camera_3d() if get_viewport() != null else null
		var avant: Vector3 = Vector3.FORWARD
		if cam != null:
			avant = -cam.global_transform.basis.z
		avant.y = 0.0
		avant = avant.normalized() if avant.length() > 0.1 else Vector3.FORWARD
		affiche.global_transform = Transform3D(Basis.looking_at(avant, Vector3.UP), _eclair.global_position + avant * 1.5)
	var k: float = smoothstep(0.55, 1.0, a)
	_affiche_mat.albedo_color.a = k
	_affiche_txt.modulate.a = k
	_affiche_txt.outline_modulate.a = k


# =================================================================== notre monde vu de l'espace

## L'image de notre monde se calcule par petits bouts (quelques lignes par image) ; à lancer à l'embarquement.
func preparer_terre(budget_ms: float = 2.5) -> void:
	if carte_terre_prete or main == null:
		return
	if _img_terre == null:
		_img_terre = Image.create(TERRE_N, TERRE_N, false, Image.FORMAT_RGBA8)
		_ligne = 0
	var t0: int = Time.get_ticks_usec()
	while _ligne < TERRE_N and Time.get_ticks_usec() - t0 < int(budget_ms * 1000.0):
		var z: float = TERRE_CENTRE.z + ((_ligne + 0.5) / TERRE_N - 0.5) * TERRE_COTE
		for i in range(TERRE_N):
			var x: float = TERRE_CENTRE.x + ((i + 0.5) / TERRE_N - 0.5) * TERRE_COTE
			_img_terre.set_pixel(i, _ligne, _couleur_terre(x, z))
		_ligne += 1
	if _ligne >= TERRE_N:
		carte_terre_prete = true
		_img_terre.generate_mipmaps()
		_construire_terre()


func _couleur_terre(x: float, z: float) -> Color:
	var h: float = float(main._height_at(x, z))
	var d: float = Vector2(x - TERRE_CENTRE.x, z - TERRE_CENTRE.z).length() / (TERRE_COTE * 0.5)
	var c: Color
	if h < -0.3:
		c = Color(0.18, 0.55, 0.62).lerp(Color(0.03, 0.16, 0.36), clampf(-h / 40.0, 0.0, 1.0))
	elif h < 2.0:
		c = Color(0.86, 0.8, 0.6)
	elif h < 70.0:
		c = Color(0.27, 0.48, 0.2).lerp(Color(0.13, 0.3, 0.12), clampf((h - 2.0) / 60.0, 0.0, 1.0))
	elif h < 200.0:
		c = Color(0.45, 0.42, 0.38)
	else:
		c = Color(0.92, 0.93, 0.96)
	# le bord du disque : l'océan s'éclaircit, puis le vide
	c.a = 1.0 - smoothstep(0.92, 1.0, d)
	return c


func _construire_terre() -> void:
	terre = MeshInstance3D.new()
	terre.name = "Notre_monde_vu_de_loin"
	var pm := PlaneMesh.new()
	pm.size = Vector2(TERRE_COTE, TERRE_COTE)
	terre.mesh = pm
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(_img_terre)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.roughness = 0.6
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	terre.material_override = m
	terre.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	terre.visible = false
	add_child(terre)
	terre.global_position = TERRE_CENTRE
	# son dessous : la roche en pointe, comme Ysmara
	var dessous := MeshInstance3D.new()
	var profil: Array = []
	for k in range(9):
		var f: float = k / 8.0
		profil.append(Vector2(TERRE_COTE * 0.5 * 0.96 * pow(1.0 - f, 0.8), -1.0 - 1600.0 * pow(f, 1.3)))
	profil.reverse()
	dessous.mesh = Vaisseau.tour(profil, 48)
	var md := StandardMaterial3D.new()
	md.albedo_color = Color(0.2, 0.15, 0.13)
	md.roughness = 0.95
	md.cull_mode = BaseMaterial3D.CULL_DISABLED
	dessous.material_override = md
	dessous.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	terre.add_child(dessous)


# =================================================================== le voyage

## Part de « depart » (le dessous du vaisseau posé) vers « arrivee » ; « vers_ysmara » : l'aller.
func partir(depart: Vector3, arrivee: Vector3, vers_ysmara: bool) -> void:
	aller = vers_ysmara
	var dir := Vector3(arrivee.x - depart.x, 0.0, arrivee.z - depart.z).normalized()
	var mid := (depart + arrivee) * 0.5
	_pts = [depart, depart + Vector3.UP * 14.0, depart + Vector3.UP * 260.0 + dir * 120.0,
		Vector3(depart.x, ALT_SAUT, depart.z) + dir * 1100.0, Vector3(mid.x, 14000.0, mid.z),
		Vector3(arrivee.x, ALT_SAUT - 1200.0, arrivee.z) - dir * 900.0, arrivee + Vector3.UP * 70.0, arrivee]
	_temps = [0.0, 5.0, 10.0, 17.0, 31.0, 44.0, 51.0, 56.0]
	_t_saut = _temps[3] if aller else _temps[5] - 2.5
	yaw = atan2(-dir.x, -dir.z)
	t = 0.0
	_saut_fait = false
	_eclair_parti = false
	_eclair_plein = false
	tenir_eclair = false
	en_cours = true
	vaisseau.visible = true
	vaisseau.global_transform = Transform3D(Basis(Vector3.UP, yaw), depart)


func duree() -> float:
	return float(_temps[_temps.size() - 1]) if not _temps.is_empty() else 0.0


## La position sur la courbe à l'instant « tt ». Entre deux points, une courbe d'Hermite dont la vitesse à
## chaque point est celle qu'il faut pour passer du point d'avant au point d'après dans le temps donné : elle
## suit le rythme du voyage sans rebondir (pas de plongeon sous l'aire au décollage). Le premier et le
## dernier tronçon sont droits : on se soulève et on se pose à la verticale, en douceur.
func position_a(tt: float) -> Vector3:
	var n: int = _pts.size()
	tt = clampf(tt, 0.0, duree())
	var i: int = 0
	while i < n - 2 and tt > float(_temps[i + 1]):
		i += 1
	var h: float = maxf(float(_temps[i + 1]) - float(_temps[i]), 0.001)
	var s: float = (tt - float(_temps[i])) / h
	if i == 0 or i == n - 2:
		return (_pts[i] as Vector3).lerp(_pts[i + 1], smoothstep(0.0, 1.0, s))
	var p1: Vector3 = _pts[i]
	var p2: Vector3 = _pts[i + 1]
	var pente: Vector3 = (p2 - p1) / h
	var m1: Vector3 = _borner(_vitesse(i), pente)
	var m2: Vector3 = _borner(_vitesse(i + 1), pente)
	var s2: float = s * s
	var s3: float = s2 * s
	return (2.0 * s3 - 3.0 * s2 + 1.0) * p1 + (s3 - 2.0 * s2 + s) * h * m1 + (-2.0 * s3 + 3.0 * s2) * p2 + (s3 - s2) * h * m2


## Une courbe qui ne revient jamais en arrière : sur chaque axe, la vitesse a le sens de la pente du tronçon
## et n'en dépasse pas le triple.
static func _borner(m: Vector3, pente: Vector3) -> Vector3:
	var r := Vector3.ZERO
	for k in range(3):
		if absf(pente[k]) < 0.0001 or signf(m[k]) != signf(pente[k]):
			r[k] = 0.0
		else:
			r[k] = signf(pente[k]) * minf(absf(m[k]), 3.0 * absf(pente[k]))
	return r


## La vitesse du vaisseau au point « i » (nulle au départ et à l'arrivée, et au bout des tronçons droits).
func _vitesse(i: int) -> Vector3:
	var n: int = _pts.size()
	if i <= 0 or i >= n - 1:
		return Vector3.ZERO
	var v: Vector3 = ((_pts[i + 1] as Vector3) - (_pts[i - 1] as Vector3)) / maxf(float(_temps[i + 1]) - float(_temps[i - 1]), 0.001)
	if i == 1 or i == n - 2:
		return v * 0.35
	return v


## Un pas du voyage ; rend la position du vaisseau.
func avancer(delta: float) -> Vector3:
	t += delta
	var p: Vector3 = position_a(t)
	var q: Vector3 = position_a(t + 0.25)
	var v: Vector3 = (q - p) / 0.25
	# il penche un peu dans le sens où il file, et tourne lentement sur lui-même au décollage et à l'arrivée
	var pente: float = clampf(Vector2(v.x, v.z).length() / 900.0, 0.0, 0.18)
	var lent: float = 1.0 - smoothstep(4.0, 9.0, minf(t, duree() - t))
	var tourne: float = lent * sin(t * 0.6) * 0.25
	var b := Basis(Vector3.UP, yaw + tourne) * Basis(Vector3.RIGHT, -pente)
	vaisseau.global_transform = Transform3D(b, p)
	vaisseau.puissance = clampf(v.length() / 300.0, 0.25, 1.0)
	vaisseau.animer(delta)
	# V226 : le saut se faisait au DÉBUT de l'éclair (encore transparent) : on voyait l'image se figer
	# une seconde (mesuré dans le casque). L'éclair monte d'abord jusqu'à tout couvrir d'une lumière unie ;
	# alors seulement le monde change (« saut »), et l'éclair reste plein tant que planete_v222 le demande
	# (tenir_eclair : elle construit Ysmara, une étape par image) ; puis il retombe.
	if not _eclair_parti and t >= _t_saut:
		_eclair_parti = true
		_eclair_plein = false
		_eclair_t = 0.0
	if _eclair_t >= 0.0:
		var pas_e: float = minf(delta, 0.05)
		if not _saut_fait:
			_eclair_t = minf(_eclair_t + pas_e, 0.45)
			if _eclair_t >= 0.45:
				if _eclair_plein:
					_saut_fait = true
					saut.emit()
				# (une image entièrement couverte a été montrée avant de changer de monde)
				_eclair_plein = true
		elif not tenir_eclair:
			_eclair_t += pas_e
		var a: float = sin(clampf(_eclair_t / 0.9, 0.0, 1.0) * PI)
		_eclair.visible = a > 0.01
		(_eclair.material_override as StandardMaterial3D).albedo_color.a = a
		_regler_affiche(a)
		if _eclair_t > 0.9:
			_eclair_t = -1.0
			_eclair.visible = false
			_regler_affiche(0.0)
	if t >= duree() and en_cours:
		en_cours = false
		vaisseau.puissance = 0.2
		arrive.emit()
	return p


## L'éclair entoure l'œil du passager.
func placer_eclair(oeil: Vector3) -> void:
	_eclair.global_position = oeil


## 0 dans l'air, 1 dans l'espace (selon l'altitude du vaisseau).
func espace() -> float:
	var y: float = vaisseau.global_position.y
	return smoothstep(float(ALT_ESPACE[0]), float(ALT_ESPACE[1]), y)
