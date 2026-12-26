extends Node3D
## V282 : le ROBOT COLLECTEUR de « Lueurs & Cie » (la grande histoire, histoire_v282.gd). Un gros drone blanc,
## carré comme un frigo (« un frigo volant ! » disent les teufeurs), quatre hélices, un œil rouge, un suceur
## sous le nez, et dessous un bocal de verre où tournent les lumières qu'il a volées (elles éclairent le sable
## sous lui : on le suit de loin, la nuit). Il parle en majuscules, très poliment.
## Les lumières volent du lieu volé au bocal (et du bocal à leur place quand il les relâche) : des comètes.
## API : setup(main), cible / vitesse / regard (le déplacement), arrive(), dire(texte, s),
## aspirer(depuis, couleur, fin, flamme), relacher(vers, couleur, fin, flamme), hoquet(), fuir(direction),
## bocal_pos(), nb_lumieres().
## V283 : echelle et echelle_bocal (à donner avant setup) : les Ramasseurs, tout petits, et le grand collecteur
## au « bocal familial » de la garde du phare ; boire(depuis, k) : le rayon continu d'une grosse lumière ;
## remplissage (0 à 1) : le bocal qui s'illumine ; casser_bocal() ; tomber(élan) : il vrille jusqu'à la mer (plouf).

const SON_VOL := "res://assets/sons/sfx/drone_vol_1.ogg"

var main: Node
var cible := Vector3.ZERO
var vitesse: float = 4.0
var regard := Vector3.INF                  # un point à regarder (INF : regarder où l'on va)
var fuite: bool = false
var parti: bool = false                    # loin, plus besoin de lui (histoire_v282 le retire)
var echelle: float = 1.0                   # V283 : la taille de tout le robot
var echelle_bocal: float = 1.0             # V283 : la taille du bocal seul
var remplissage: float = 0.0               # V283 : une très grosse lumière dans le bocal (0 à 1)
var chute: bool = false                    # V283 : il tombe
var plouf_fait: bool = false
var _rayon_mi: MeshInstance3D              # V283 : le rayon continu (boire)
var _rayon_mat: ShaderMaterial
var _boit_t: float = 0.0
var _vrille := Vector3.ZERO
var _masse_mi: MeshInstance3D              # V283 : la lumière qui remplit le bocal
var corps: Node3D
var bocal: Node3D
var nez: Node3D                           # le bout du suceur
var parole: Label3D
var lampe: OmniLight3D
var son: AudioStreamPlayer3D
var vel := Vector3.ZERO
var _helices: Array = []
var _lumieres: Array = []                  # [{"node": MeshInstance3D, "col": Color, "a": float, "y": float, "flamme": bool}]
var _feux: Array = []                      # les feux de position (clignotent)
var _parole_t: float = 0.0
var _hoquet_t: float = 0.0
var _t: float = 0.0
var _cap: float = 0.0
var _mats: Dictionary = {}
var _rng := RandomNumberGenerator.new()


func setup(m: Node) -> void:
	main = m
	name = "Robot_collecteur_v282"
	_rng.randomize()
	_construire()
	son = AudioStreamPlayer3D.new()
	son.name = "Son_helices"
	if ResourceLoader.exists(SON_VOL):
		var st: AudioStream = load(SON_VOL)
		if st is AudioStreamOggVorbis:
			st = (st as AudioStreamOggVorbis).duplicate()
			(st as AudioStreamOggVorbis).loop = true
		son.stream = st
	son.bus = "Bruitages" if AudioServer.get_bus_index("Bruitages") >= 0 else "Master"
	son.unit_size = 7.0
	son.max_distance = 70.0
	son.volume_db = -4.0
	add_child(son)
	if son.stream != null:
		son.play()


# =================================================================== le modèle

func _mat(cle: String, c: Color, rough: float = 0.5, metal: float = 0.0) -> StandardMaterial3D:
	if _mats.has(cle):
		return _mats[cle]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	_mats[cle] = m
	return m


func _brille(cle: String, c: Color, force: float) -> StandardMaterial3D:
	if _mats.has(cle):
		return _mats[cle]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = force
	_mats[cle] = m
	return m


func _piece(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scl
	parent.add_child(mi)
	return mi


func _boite(s: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = s
	return b


func _cyl(rh: float, rb: float, h: float, seg: int = 16) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = rh
	c.bottom_radius = rb
	c.height = h
	c.radial_segments = seg
	c.rings = 1
	return c


func _boule(r: float, seg: int = 12) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = seg
	s.rings = maxi(seg / 2, 4)
	return s


func _construire() -> void:
	corps = Node3D.new()
	corps.name = "Corps"
	add_child(corps)
	var blanc := _mat("blanc", Color(0.9, 0.9, 0.87), 0.32, 0.05)
	var gris := _mat("gris", Color(0.2, 0.21, 0.23), 0.45, 0.6)
	var jaune := _mat("jaune", Color(0.97, 0.75, 0.1), 0.4)
	var noir := _mat("noir", Color(0.05, 0.05, 0.06), 0.3)
	# la caisse : un frigo couché, arêtes arrondies (une boîte et des bords en cylindres)
	_piece(corps, _boite(Vector3(0.86, 0.44, 0.62)), blanc, Vector3.ZERO)
	for sx in [-0.43, 0.43]:
		for sy in [-0.22, 0.22]:
			_piece(corps, _cyl(0.03, 0.03, 0.62, 8), blanc, Vector3(sx, sy, 0), Vector3(90, 0, 0))
	_piece(corps, _boite(Vector3(0.7, 0.04, 0.48)), gris, Vector3(0, 0.235, 0))
	_piece(corps, _boite(Vector3(0.875, 0.05, 0.635)), jaune, Vector3(0, -0.11, 0))
	# l'enseigne, des deux côtés
	for side in [-1.0, 1.0]:
		var lb := Label3D.new()
		lb.text = "LUEURS & CIE\nService des Lueurs"
		lb.font_size = 30
		lb.pixel_size = 0.0019
		lb.outline_size = 0
		lb.modulate = Color(0.12, 0.2, 0.45)
		lb.shaded = true
		lb.double_sided = false
		lb.position = Vector3(0.44 * side, 0.06, 0.0)
		lb.rotation_degrees = Vector3(0, 90.0 * side, 0)
		corps.add_child(lb)
	# la poignée chromée, à l'arrière : c'est bien un frigo (les teufeurs avaient raison)
	var chrome := _mat("chrome", Color(0.8, 0.82, 0.85), 0.18, 0.9)
	_piece(corps, _boite(Vector3(0.5, 0.035, 0.03)), chrome, Vector3(0, 0.1, -0.335))
	for hx in [-0.23, 0.23]:
		_piece(corps, _boite(Vector3(0.03, 0.035, 0.03)), chrome, Vector3(hx, 0.1, -0.318))
	# l'œil : un hublot noir, une pupille rouge
	_piece(corps, _cyl(0.1, 0.1, 0.05, 20), noir, Vector3(0, 0.05, 0.32), Vector3(90, 0, 0))
	_piece(corps, _boule(0.035), _brille("oeil", Color(1.0, 0.12, 0.06), 5.0), Vector3(0, 0.05, 0.35))
	# le suceur : un tuyau annelé sous le nez, terminé par un entonnoir
	var tuyau := Node3D.new()
	tuyau.position = Vector3(0, -0.18, 0.28)
	tuyau.rotation_degrees = Vector3(35, 0, 0)
	corps.add_child(tuyau)
	for k in range(5):
		_piece(tuyau, _cyl(0.045, 0.045, 0.05, 12), gris if k % 2 == 0 else noir, Vector3(0, 0, 0.04 + k * 0.05), Vector3(90, 0, 0))
	_piece(tuyau, _cyl(0.05, 0.12, 0.12, 16), gris, Vector3(0, 0, 0.33), Vector3(90, 0, 0))
	_piece(tuyau, _cyl(0.125, 0.125, 0.02, 16), jaune, Vector3(0, 0, 0.39), Vector3(90, 0, 0))
	nez = Node3D.new()
	nez.position = Vector3(0, 0, 0.42)
	tuyau.add_child(nez)
	# quatre bras, quatre hélices (et leur flou)
	for sx2 in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var bout := Vector3(0.62 * sx2, 0.16, 0.44 * sz)
			var bras := MeshInstance3D.new()
			bras.mesh = _boite(Vector3(0.05, 0.035, Vector2(bout.x, bout.z).length() * 0.9))
			bras.material_override = gris
			bras.position = Vector3(bout.x * 0.5, 0.16, bout.z * 0.5)
			bras.rotation.y = atan2(bout.x, bout.z)
			corps.add_child(bras)
			_piece(corps, _cyl(0.05, 0.055, 0.09, 12), gris, bout)
			var rot := Node3D.new()
			rot.position = bout + Vector3(0, 0.06, 0)
			corps.add_child(rot)
			for b in range(2):
				_piece(rot, _boite(Vector3(0.46, 0.008, 0.045)), noir, Vector3.ZERO, Vector3(6.0 if b == 0 else -6.0, 90.0 * b, 0))
			var flou := StandardMaterial3D.new()
			flou.albedo_color = Color(0.25, 0.25, 0.28, 0.16)
			flou.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			flou.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			flou.cull_mode = BaseMaterial3D.CULL_DISABLED
			_piece(rot, _cyl(0.24, 0.24, 0.003, 24), flou, Vector3.ZERO)
			_helices.append(rot)
			# un feu de position au bout de chaque bras (vert à droite, rouge à gauche)
			var fc: Color = Color(0.2, 1.0, 0.35) if sx2 > 0.0 else Color(1.0, 0.15, 0.1)
			_feux.append(_piece(corps, _boule(0.02, 8), _brille("feu_%d" % int(sx2), fc, 4.0), bout + Vector3(0, -0.06, 0)))
	# le bocal, sous la caisse : du verre, deux bagues de métal, les lumières volées dedans
	bocal = Node3D.new()
	bocal.name = "Bocal"
	bocal.position = Vector3(0, -0.5, -0.02)
	corps.add_child(bocal)
	var verre := StandardMaterial3D.new()
	verre.albedo_color = Color(0.7, 0.85, 1.0, 0.07)
	verre.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	verre.roughness = 0.08
	verre.metallic_specular = 0.6
	verre.cull_mode = BaseMaterial3D.CULL_DISABLED
	_piece(bocal, _cyl(0.2, 0.2, 0.44, 24), verre, Vector3.ZERO)
	_piece(bocal, _cyl(0.215, 0.215, 0.05, 24), gris, Vector3(0, 0.235, 0))
	_piece(bocal, _cyl(0.215, 0.2, 0.04, 24), gris, Vector3(0, -0.235, 0))
	_piece(bocal, _cyl(0.07, 0.07, 0.08, 12), gris, Vector3(0, 0.29, 0))
	lampe = OmniLight3D.new()
	lampe.name = "Lueur_bocal"
	lampe.omni_range = 7.0
	lampe.light_energy = 0.0
	lampe.shadow_enabled = false
	bocal.add_child(lampe)
	# ce qu'il dit, au-dessus de lui
	parole = Label3D.new()
	parole.name = "Parole_robot"
	parole.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	parole.font_size = 36
	parole.pixel_size = 0.0055
	parole.outline_size = 12
	parole.width = 900
	parole.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parole.no_depth_test = true
	parole.modulate = Color(0.62, 0.95, 1.0)
	parole.outline_modulate = Color(0.02, 0.07, 0.16)
	parole.position = Vector3(0, 1.05 * maxf(echelle, 0.6), 0)
	parole.visible = false
	add_child(parole)
	# V283 : les autres modèles (les petits Ramasseurs, le grand au bocal familial)
	corps.scale = Vector3.ONE * echelle
	bocal.scale = Vector3.ONE * echelle_bocal
	bocal.position.y = -0.22 - 0.28 * echelle_bocal
	if echelle < 0.8:
		parole.pixel_size = 0.0042
		lampe.omni_range = 4.5


# =================================================================== ce qu'on lui demande

func dire(texte: String, secondes: float = -1.0) -> void:
	parole.text = texte
	parole.visible = true
	parole.modulate.a = 1.0
	_parole_t = secondes if secondes > 0.0 else clampf(1.4 + texte.length() * 0.05, 2.5, 7.0)
	print("ILE_MANGA_V282: robot : ", texte)
	if main != null and main.has_method("sfx"):
		main.sfx("robot_voix", global_position, -4.0)


func arrive() -> bool:
	return global_position.distance_to(cible) < 0.7


func bocal_pos() -> Vector3:
	return bocal.global_position


func nb_lumieres() -> int:
	return _lumieres.size()


## Une lumière quitte sa place (depuis) et file dans le bocal ; fin() à l'arrivée.
func aspirer(depuis: Vector3, couleur: Color, fin: Callable = Callable(), flamme: bool = false) -> Node3D:
	regard = depuis
	_rayon(depuis)
	if main != null and main.has_method("sfx"):
		main.sfx("drone_zap", nez.global_position, -6.0)
	var c: Node3D = comete(depuis, null, couleur, 0.85, flamme, func():
		_ajouter(couleur, flamme)
		if fin.is_valid():
			fin.call())
	return c


## Une lumière sort du bocal et rentre chez elle (vers) ; fin() à l'arrivée.
func relacher(vers: Vector3, couleur: Color, fin: Callable = Callable(), flamme: bool = false, duree: float = 2.2) -> Node3D:
	_retirer(couleur)
	return comete(bocal_pos(), null, couleur, duree, flamme, fin, vers)


func hoquet() -> void:
	_hoquet_t = 1.8
	if main == null:
		return
	if main.has_method("sfx"):
		main.sfx("hoquet", global_position)
		main.sfx("electrocute", global_position, -2.0)
	_etincelles(global_position + Vector3(0, -0.1, 0), [Color(1.0, 0.75, 0.25), Color(0.5, 0.85, 1.0), Color(1.0, 1.0, 0.85)], 40)
	_fumee(global_position + Vector3(0, 0.2, 0))


func fuir(direction: Vector3) -> void:
	fuite = true
	var d: Vector3 = direction
	d.y = 0.0
	d = d.normalized() if d.length() > 0.01 else Vector3(1, 0, 1).normalized()
	cible = global_position + d * 260.0 + Vector3.UP * 45.0
	vitesse = 10.0
	regard = Vector3.INF


## V283 : il boit une grosse lumière (la lentille du phare) : un rayon continu, à redonner à chaque image ;
## k : son épaisseur. Il s'éteint tout seul quand on ne le redonne plus.
func boire(depuis: Vector3, k: float = 1.0) -> void:
	_boit_t = 0.12
	if _rayon_mi == null:
		_rayon_mat = ShaderMaterial.new()
		_rayon_mat.shader = load("res://shaders/filet_lumiere_v283.gdshader")
		_rayon_mi = MeshInstance3D.new()
		_rayon_mi.mesh = _cyl(0.05, 0.15, 1.0, 20)
		_rayon_mi.material_override = _rayon_mat
		_rayon_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		main.add_child(_rayon_mi)
	var a: Vector3 = nez.global_position
	var l: float = a.distance_to(depuis)
	if l < 0.1:
		return
	_rayon_mat.set_shader_parameter("force", 1.0 + 0.2 * sin(_t * 17.0))
	var up: Vector3 = (a - depuis).normalized()
	var side: Vector3 = up.cross(Vector3.FORWARD if absf(up.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT).normalized()
	var e: float = k * (1.0 + 0.18 * sin(_t * 11.0))
	_rayon_mi.global_transform = Transform3D(Basis(side * e, up * l, side.cross(up) * e), (a + depuis) * 0.5)
	_rayon_mi.visible = true


## V283 : le verre vole en éclats, il n'y a plus de bocal (les lumières, c'est l'affaire de qui l'a cassé).
func casser_bocal() -> void:
	for l in _lumieres:
		(l["node"] as Node).queue_free()
	_lumieres.clear()
	remplissage = 0.0
	if _masse_mi != null:
		_masse_mi.queue_free()
		_masse_mi = null
	_etincelles(bocal_pos(), [Color(1, 1, 1), Color(0.7, 0.9, 1.0)], 60)
	bocal.visible = false


## V283 : touché pour de bon : il vrille et tombe dans la mer (élan : la vitesse qu'il garde).
func tomber(elan: Vector3) -> void:
	chute = true
	vel = elan
	regard = Vector3.INF
	_vrille = Vector3(_rng.randf_range(-3.0, 3.0), _rng.randf_range(5.0, 9.0) * (1.0 if _rng.randf() < 0.5 else -1.0), _rng.randf_range(-3.0, 3.0))
	_fumee(global_position)


func _tomber(delta: float) -> void:
	vel.y -= 7.5 * delta
	global_position += vel * delta
	corps.rotation += _vrille * delta
	if son != null:
		son.pitch_scale = clampf(1.0 - vel.y * 0.04, 0.6, 1.9)
	for h in _helices:
		(h as Node3D).rotation.y += delta * 9.0
	if fmod(_t, 0.22) < delta:
		_fumee(global_position)
	var fond: float = maxf(float(main._height_at(global_position.x, global_position.z)), -0.42) if main.has_method("_height_at") else -0.42
	if global_position.y <= fond:
		plouf_fait = true
		parti = true
		if son != null:
			son.stop()


# =================================================================== chaque image

func _process(delta: float) -> void:
	if main == null:
		return
	_t += delta
	if _boit_t > 0.0:
		_boit_t -= delta
	elif _rayon_mi != null:
		_rayon_mi.visible = false
	_lueurs()
	if _parole_t > 0.0:
		_parole_t -= delta
		parole.modulate.a = clampf(_parole_t * 1.5, 0.0, 1.0)
		if _parole_t <= 0.0:
			parole.visible = false
	if chute:
		if not parti:
			_tomber(delta)
		return
	# vers la cible, en douceur (il freine en arrivant)
	var to: Vector3 = cible - global_position
	var d: float = to.length()
	var want: Vector3 = to / d * minf(vitesse, d * 1.4) if d > 0.02 else Vector3.ZERO
	vel = vel.lerp(want, 1.0 - exp(-delta * (1.6 if fuite else 2.4)))
	global_position += vel * delta
	# le cap : vers ce qu'il regarde, sinon là où il va
	var dir := Vector3.ZERO
	if regard != Vector3.INF:
		dir = regard - global_position
	elif vel.length() > 0.3:
		dir = vel
	dir.y = 0.0
	if dir.length() > 0.05:
		var cap: float = atan2(dir.x, dir.z)
		_cap = lerp_angle(_cap, cap, 1.0 - exp(-delta * 3.0))
	rotation.y = _cap
	# il se penche dans le sens de la marche, il flotte ; le hoquet le secoue
	var local_v: Vector3 = global_basis.inverse() * vel
	var sec: float = 0.0
	if _hoquet_t > 0.0:
		_hoquet_t -= delta
		sec = _hoquet_t
	corps.rotation = Vector3(clampf(local_v.z * 0.05, -0.3, 0.3) + sin(_t * 23.0) * 0.12 * sec, 0.0, clampf(-local_v.x * 0.05, -0.3, 0.3) + cos(_t * 19.0) * 0.15 * sec)
	corps.position = Vector3(sin(_t * 31.0) * 0.04 * sec, sin(_t * 1.7) * 0.07, 0.0)
	for h in _helices:
		(h as Node3D).rotation.y += delta * (38.0 + vel.length() * 3.0)
	for i in range(_feux.size()):
		(_feux[i] as Node3D).visible = fmod(_t + i * 0.13, 1.1) < 0.18
	if son != null:
		son.pitch_scale = 0.85 + minf(vel.length(), 10.0) * 0.035 + (0.25 * sec)
	if fuite:
		var p: Vector3 = main._player_pos_v27()
		if global_position.distance_to(p) > 170.0:
			parti = true
			if son != null:
				son.stop()


## Les lumières tournent dans le bocal (et l'éclairent) ; une très grosse lumière le remplit.
func _lueurs() -> void:
	var sum := Color(0, 0, 0)
	for l in _lumieres:
		var a: float = float(l["a"]) + _t * (1.6 if not bool(l["flamme"]) else 1.1)
		var y: float = float(l["y"]) + sin(_t * 1.3 + float(l["a"]) * 3.0) * 0.05
		(l["node"] as Node3D).position = Vector3(cos(a) * 0.11, y, sin(a) * 0.11)
		sum += l["col"]
	var n: int = _lumieres.size()
	var e: float = 0.0
	if n > 0:
		lampe.light_color = Color(sum.r / n, sum.g / n, sum.b / n).lerp(Color(1.0, 0.85, 0.6), 0.35)
		e = minf(0.6 + n * 0.28, 3.4) * (0.85 + 0.15 * sin(_t * 7.0))
	if remplissage > 0.0:
		if _masse_mi == null:
			var m := StandardMaterial3D.new()
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			_masse_mi = MeshInstance3D.new()
			_masse_mi.mesh = _cyl(0.17, 0.17, 0.4, 20)
			_masse_mi.material_override = m
			_masse_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			bocal.add_child(_masse_mi)
		var k: float = clampf(remplissage, 0.02, 1.0)
		var bat: float = 1.0 + (0.12 * sin(_t * 26.0) if remplissage >= 0.95 else 0.0)
		_masse_mi.scale = Vector3(bat, k, bat)
		_masse_mi.position = Vector3(0, -0.21 + 0.2 * k, 0)
		(_masse_mi.material_override as StandardMaterial3D).albedo_color = Color(1.0, 0.82, 0.5).lerp(Color(1.6, 1.5, 1.35), k)
		lampe.light_color = Color(1.0, 0.86, 0.6)
		e = maxf(e, 1.0 + 4.0 * k * bat)
	elif _masse_mi != null:
		_masse_mi.queue_free()
		_masse_mi = null
	lampe.light_energy = e


func _exit_tree() -> void:
	if _rayon_mi != null and is_instance_valid(_rayon_mi):
		_rayon_mi.queue_free()


# =================================================================== les lumières du bocal

func _ajouter(c: Color, flamme: bool) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.no_depth_test = false
	var mi := MeshInstance3D.new()
	mi.mesh = _boule(0.045 if flamme else 0.055, 10)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bocal.add_child(mi)
	_lumieres.append({"node": mi, "col": c, "a": _rng.randf() * TAU, "y": _rng.randf_range(-0.14, 0.14), "flamme": flamme})


## On retire la lumière la plus proche de cette couleur (elle s'en va).
func _retirer(c: Color) -> void:
	var best: int = -1
	var bd: float = INF
	for i in range(_lumieres.size()):
		var lc: Color = _lumieres[i]["col"]
		var dd: float = absf(lc.r - c.r) + absf(lc.g - c.g) + absf(lc.b - c.b)
		if dd < bd:
			bd = dd
			best = i
	if best >= 0:
		(_lumieres[best]["node"] as Node).queue_free()
		_lumieres.remove_at(best)


## Les lumières déjà dans le bocal (au chargement d'une partie : la poursuite reprend).
func remplir(cols: Array, flammes: int) -> void:
	for c in cols:
		_ajouter(c, false)
	for k in range(flammes):
		_ajouter(Color(1.0, 0.55, 0.15), true)


# =================================================================== les effets

## Un trait de lumière, du suceur au lieu volé, le temps d'un souffle.
func _rayon(vers: Vector3) -> void:
	var a: Vector3 = nez.global_position
	var l: float = a.distance_to(vers)
	if l < 0.2:
		return
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.7, 0.9, 1.0, 0.35)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.mesh = _cyl(0.03, 0.22, l, 12)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	main.add_child(mi)
	var up: Vector3 = (vers - a).normalized()
	var side: Vector3 = up.cross(Vector3.FORWARD if absf(up.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT).normalized()
	mi.global_transform = Transform3D(Basis(side, up, side.cross(up)).orthonormalized(), (a + vers) * 0.5)
	var tw: Tween = mi.create_tween()
	tw.tween_property(m, "albedo_color:a", 0.0, 0.55)
	tw.tween_callback(mi.queue_free)


## Une comète : une boule de lumière et sa traîne, d'un point à un autre (ou jusqu'au bocal s'il bouge),
## en arc. fin() à l'arrivée.
func comete(de: Vector3, _suivre: Node3D, couleur: Color, duree: float, flamme: bool, fin: Callable = Callable(), vers: Vector3 = Vector3.INF) -> Node3D:
	var c := Comete.new()
	main.add_child(c)
	c.lancer(de, self if vers == Vector3.INF else null, vers, couleur, duree, flamme, fin)
	return c


func _etincelles(at: Vector3, cols: Array, n: int) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.amount = n
	p.lifetime = 0.9
	p.explosiveness = 0.95
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 6.0
	p.gravity = Vector3(0, -9.0, 0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.2
	var g := Gradient.new()
	g.set_color(0, cols[0])
	g.set_color(1, Color(cols[cols.size() - 1].r, cols[cols.size() - 1].g, cols[cols.size() - 1].b, 0.0))
	p.color_ramp = g
	var q := SphereMesh.new()
	q.radius = 0.025
	q.height = 0.05
	q.radial_segments = 6
	q.rings = 3
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	q.material = m
	p.mesh = q
	main.add_child(p)
	p.global_position = at
	p.emitting = true
	get_tree().create_timer(1.6).timeout.connect(p.queue_free)


func _fumee(at: Vector3) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.amount = 14
	p.lifetime = 1.8
	p.explosiveness = 0.7
	p.direction = Vector3.UP
	p.spread = 35.0
	p.initial_velocity_min = 0.4
	p.initial_velocity_max = 1.2
	p.gravity = Vector3(0, 0.6, 0)
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.2
	var g := Gradient.new()
	g.set_color(0, Color(0.35, 0.35, 0.38, 0.55))
	g.set_color(1, Color(0.5, 0.5, 0.52, 0.0))
	p.color_ramp = g
	var q := SphereMesh.new()
	q.radius = 0.09
	q.height = 0.18
	q.radial_segments = 8
	q.rings = 4
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	q.material = m
	p.mesh = q
	main.add_child(p)
	p.global_position = at
	p.emitting = true
	get_tree().create_timer(2.4).timeout.connect(p.queue_free)


## Une lumière qui vole (aspirée vers le bocal, ou relâchée vers sa place) : une boule claire, une traîne de
## boules plus petites, une petite lampe pour les plus grosses.
class Comete:
	extends Node3D
	var de := Vector3.ZERO
	var vers := Vector3.ZERO
	var robot: Node3D
	var duree: float = 1.0
	var t: float = 0.0
	var fin: Callable
	var tete: MeshInstance3D
	var traine: Array = []
	var lampe: OmniLight3D
	var haut: float = 1.0
	var finie: bool = false
	var grosseur: float = 1.0              # V283 : (avant lancer) une grosse lumière, qu'on voit de loin
	var arc: float = -1.0                  # V283 : la hauteur de l'arc (-1 : selon la distance)
	var sans_lampe: bool = false           # V283 : pas de petite lampe (quand il y en a beaucoup)
	var ruban: bool = false                # V283 : un long vol : une traîne d'un seul tenant (pas des boules)

	var _dernier := Vector3.ZERO

	func lancer(a: Vector3, rob: Node3D, b: Vector3, c: Color, d: float, flamme: bool, f: Callable) -> void:
		de = a
		_dernier = a
		robot = rob
		vers = b
		duree = maxf(d, 0.1)
		fin = f
		var m := StandardMaterial3D.new()
		m.albedo_color = c.lerp(Color(1, 1, 1), 0.35)
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var r: float = (0.1 if flamme else 0.14) * grosseur
		ruban = de.distance_to(_but()) > 25.0
		for k in range(12 if ruban else 7):
			var mi := MeshInstance3D.new()
			var mk: StandardMaterial3D = m.duplicate() as StandardMaterial3D
			if ruban and k > 0:
				var cy := CylinderMesh.new()
				cy.top_radius = r * 0.8 * (1.0 - (k - 1) / 11.0)
				cy.bottom_radius = r * 0.8 * (1.0 - k / 11.0)
				cy.height = 1.0
				cy.radial_segments = 8
				cy.rings = 1
				cy.cap_top = false
				cy.cap_bottom = false
				mi.mesh = cy
				mk.albedo_color = Color(c.r, c.g, c.b, 0.6 * pow(1.0 - (k - 1) / 11.0, 1.5))
			else:
				var s := SphereMesh.new()
				s.radius = r * (1.0 - k * 0.12)
				s.height = s.radius * 2.0
				s.radial_segments = 10
				s.rings = 5
				mi.mesh = s
				mk.albedo_color = Color(c.r, c.g, c.b, 1.0 - k * 0.13) if k > 0 else m.albedo_color
			mi.material_override = mk
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mi)
			if k == 0:
				tete = mi
			else:
				traine.append(mi)
		if not flamme and not sans_lampe:
			lampe = OmniLight3D.new()
			lampe.light_color = c
			lampe.omni_range = 4.0 * maxf(grosseur, 1.0)
			lampe.light_energy = 1.2
			lampe.shadow_enabled = false
			add_child(lampe)
		var b0: Vector3 = _but()
		haut = arc if arc >= 0.0 else clampf(de.distance_to(b0) * 0.22, 0.6, 6.0)
		_placer(0.0)

	func _but() -> Vector3:
		if robot != null and is_instance_valid(robot) and robot.has_method("bocal_pos"):
			_dernier = robot.bocal_pos()
			return _dernier
		# (le robot a disparu pendant le vol : là où il était)
		return _dernier if vers == Vector3.INF else vers

	func _point(k: float) -> Vector3:
		var b: Vector3 = _but()
		var e: float = k * k * (3.0 - 2.0 * k)
		var p: Vector3 = de.lerp(b, e)
		p.y += sin(k * PI) * haut
		return p

	func _placer(k: float) -> void:
		tete.global_position = _point(k)
		if ruban:
			var p0: Vector3 = tete.global_position
			for i in range(traine.size()):
				var p1: Vector3 = _point(maxf(k - (i + 1) * 0.02, 0.0))
				var l: float = p0.distance_to(p1)
				var mi: Node3D = traine[i]
				mi.visible = l > 0.01
				if l > 0.01:
					var y: Vector3 = (p0 - p1) / l
					var x: Vector3 = y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
					mi.global_transform = Transform3D(Basis(x, y * l, x.cross(y)), (p0 + p1) * 0.5)
				p0 = p1
		else:
			for i in range(traine.size()):
				(traine[i] as Node3D).global_position = _point(maxf(k - (i + 1) * 0.035, 0.0))
		if lampe != null:
			lampe.global_position = tete.global_position

	func _process(delta: float) -> void:
		if finie:
			return
		t += delta
		var k: float = clampf(t / duree, 0.0, 1.0)
		_placer(k)
		if k >= 1.0:
			finie = true
			if fin.is_valid():
				fin.call()
			queue_free()
