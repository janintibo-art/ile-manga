extends Node3D
## V282 : MÈCHE, la petite flamme vivante de la grande histoire (histoire_v282.gd). C'était la flamme d'un
## flambeau de bambou de la teuf ; le robot collecteur a avalé ses cinq sœurs, elle lui a échappé. Depuis,
## elle nous suit : bavarde, froussarde (l'eau, le vent, les éternuements), elle éclaire les coins sombres.
##  - le corps : une flamme qui danse (meche_v282.gdshader : celle des flambeaux, mais qui se voit aussi en
##    plein jour), un cœur plus clair, un halo rond, deux yeux qui clignent, une bouche quand elle parle ;
##    toujours tournée vers la caméra ;
##  - une lumière, sans ombre : plus forte la nuit et dans le noir ;
##  - une bulle (Label3D) dont la taille suit la distance à la caméra : lisible au PC comme dans le casque ;
##  - au PC, elle se tient à l'épaule du héros ; en VR, à droite du regard, un peu plus bas ; elle vient
##    devant quand elle parle, monte au-dessus de la tête quand on nage, et se cache dans la poche sous l'eau.
## Rien ne prend la caméra : elle vit dans le monde.
## API : setup(main), dire(texte, s, prioritaire), voler_vers(pos, s, fin), naitre(pos), peur(s), suivre(),
## bavarde (ses remarques à elle, en plus des répliques de l'histoire).
## V283 : etincelle(cible, fin) : elle lance une étincelle (une petite comète) sur un robot ; monocle(oui) : le
## cadeau d'Anselme, un œilleton de phare : elle voit (et éclaire) plus loin.

const FLAMME := "res://shaders/meche_v282.gdshader"
const TELEPORT: float = 25.0
const Collecteur = preload("res://scripts/histoire/collecteur_v282.gd")

## Ce qu'elle dit d'elle-même, de temps en temps (toutes les quatre à sept minutes).
const BAVARDAGES := [
	"Tu crois qu'elles ont peur, dans le bocal, mes sœurs ? Moi, j'aurais peur. Un peu. Beaucoup.",
	"Atch… atch… ATCHOUM ! … Ouf. Toujours allumée.",
	"Je ne suis pas petite. Je suis une flamme de poche. Nuance.",
	"Quand on aura retrouvé mes sœurs, on refera la teuf. La plus grande de toutes. Avec moi tout en haut du flambeau.",
	"Tu sais ce qui est pire que l'eau ? La pluie. C'est de l'eau qui tombe exprès sur toi.",
	"Un jour, j'ai fait fondre une guimauve. Une seule. J'en suis très fière.",
	"Si tu as froid aux mains, mets-les près de moi. Pas trop près. Là. Voilà.",
	"Lueurs et Cie… Qui peut avoir envie de mettre de la lumière dans un bocal ? La lumière, ça se partage !",
]

var main: Node
var corps: Node3D
var visage: Node3D
var flamme_mat: ShaderMaterial
var coeur_mat: ShaderMaterial
var halo_mat: StandardMaterial3D
var yeux: Array = []
var bouche: MeshInstance3D
var lumiere: OmniLight3D
var bulle: Label3D
var mode: String = "suit"                 # suit, vole, nait, pose, cachee
var bavarde: bool = true                  # ses remarques à elle (l'histoire peut les couper pendant une scène)
var derniere: String = ""                 # la dernière réplique (pour les tests)
var repliques: int = 0
var taille: float = 1.0
var parle_t: float = 0.0
var _prioritaire: bool = false
var _t: float = 0.0
var _cligne_t: float = 3.0
var _cligne: float = 0.0
var _peur_t: float = 0.0
var _vol_de := Vector3.ZERO
var _vol_a := Vector3.ZERO
var _vol_t: float = 0.0
var _vol_d: float = 0.5
var _vol_fin: Callable
var _vol_suivre: Node3D                   # voler vers un objet qui bouge (le robot)
var _nait_t: float = 0.0
var _pose := Vector3.ZERO
var _rng := RandomNumberGenerator.new()
# ses remarques à elle
var _ctx_t: float = 0.0
var _bavard_t: float = 300.0
var _deja: Dictionary = {}                # remarques déjà faites (une fois par situation)
var _nage_avant: bool = false
var _sous_avant: bool = false
var _barque_avant: bool = false
var _vol_avant: bool = false
var _nuit_avant: bool = false
var _noir_avant: bool = false
var _vie_avant: int = -1
var _aie_t: float = 0.0
var _cacher_t: float = -1.0
var _premier: bool = true
var portee: float = 1.0                   # V283 : le monocle : elle éclaire plus loin
var _monocle: Node3D
var _elan: float = 0.0                    # V283 : elle bondit en lançant son étincelle


func setup(m: Node) -> void:
	main = m
	name = "Meche_v282"
	_rng.randomize()
	corps = Node3D.new()
	corps.name = "Corps"
	add_child(corps)
	# un halo rond derrière elle (un dégradé doux, toujours face à la caméra) : on voit une petite boule de
	# lumière vivante, pas seulement une flamme de bougie
	var halo_tex := GradientTexture2D.new()
	var g := Gradient.new()
	# (V283 : il s'efface en courbe ; en ligne droite, on voyait le bord du disque la nuit)
	g.set_color(0, Color(1.0, 0.62, 0.25, 0.62))
	g.set_color(1, Color(1.0, 0.45, 0.1, 0.0))
	g.add_point(0.2, Color(1.0, 0.58, 0.22, 0.36))
	g.add_point(0.42, Color(1.0, 0.53, 0.17, 0.135))
	g.add_point(0.68, Color(1.0, 0.48, 0.13, 0.03))
	halo_tex.gradient = g
	halo_tex.fill = GradientTexture2D.FILL_RADIAL
	halo_tex.fill_from = Vector2(0.5, 0.5)
	halo_tex.fill_to = Vector2(1.0, 0.5)
	halo_tex.width = 64
	halo_tex.height = 64
	halo_mat = StandardMaterial3D.new()
	halo_mat.albedo_texture = halo_tex
	halo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halo_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	halo_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	halo_mat.render_priority = -1
	var hq := QuadMesh.new()
	hq.size = Vector2(0.54, 0.54)
	_maille(corps, hq, halo_mat, Vector3(0, 0.07, -0.01))
	flamme_mat = ShaderMaterial.new()
	flamme_mat.shader = load(FLAMME)
	flamme_mat.set_shader_parameter("glow", 1.0)
	flamme_mat.set_shader_parameter("coeur_col", Vector3(1.0, 0.8, 0.38))
	flamme_mat.set_shader_parameter("bord_col", Vector3(1.0, 0.3, 0.04))
	var q := QuadMesh.new()
	q.size = Vector2(0.3, 0.42)
	q.center_offset = Vector3(0, 0.15, 0)
	_maille(corps, q, flamme_mat, Vector3.ZERO)
	# le cœur de la flamme : plus petit, plus clair, juste devant (pas trop blanc : les yeux s'y posent)
	coeur_mat = flamme_mat.duplicate() as ShaderMaterial
	coeur_mat.set_shader_parameter("coeur_col", Vector3(1.0, 0.9, 0.55))
	coeur_mat.set_shader_parameter("bord_col", Vector3(1.0, 0.55, 0.14))
	var q2 := QuadMesh.new()
	q2.size = Vector2(0.13, 0.2)
	q2.center_offset = Vector3(0, 0.05, 0)
	_maille(corps, q2, coeur_mat, Vector3(0, -0.015, 0.012))
	# le visage : deux yeux (avec un reflet) et une bouche, dessinés APRÈS la flamme (sinon le feu les efface)
	visage = Node3D.new()
	visage.name = "Visage"
	visage.position = Vector3(0, 0.0, 0.03)
	corps.add_child(visage)
	var noir := _mat_visage(Color(0.03, 0.01, 0.0), 3)
	var blanc := _mat_visage(Color(1.0, 0.98, 0.94), 4)
	for sx in [-1.0, 1.0]:
		var oeil := Node3D.new()
		oeil.position = Vector3(0.031 * sx, 0.08, 0.0)
		visage.add_child(oeil)
		var s := SphereMesh.new()
		s.radius = 0.019
		s.height = 0.038
		s.radial_segments = 12
		s.rings = 6
		var mi: MeshInstance3D = _maille(oeil, s, noir, Vector3.ZERO)
		mi.scale = Vector3(0.8, 1.25, 0.5)
		var r := SphereMesh.new()
		r.radius = 0.0055
		r.height = 0.011
		r.radial_segments = 8
		r.rings = 4
		_maille(oeil, r, blanc, Vector3(0.0055, 0.009, 0.01))
		yeux.append(oeil)
	var b := SphereMesh.new()
	b.radius = 0.012
	b.height = 0.024
	b.radial_segments = 10
	b.rings = 5
	bouche = _maille(visage, b, noir, Vector3(0, 0.04, 0.002))
	bouche.scale = Vector3(1.3, 0.45, 0.4)
	bouche.visible = false
	lumiere = OmniLight3D.new()
	lumiere.name = "Lumiere_meche"
	lumiere.light_color = Color(1.0, 0.62, 0.3)
	lumiere.omni_range = 5.0
	lumiere.light_energy = 0.8
	lumiere.shadow_enabled = false
	lumiere.position = Vector3(0, 0.08, 0)
	add_child(lumiere)
	bulle = Label3D.new()
	bulle.name = "Bulle_meche"
	bulle.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bulle.font_size = 30
	bulle.outline_size = 10
	bulle.width = 520
	bulle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bulle.no_depth_test = true
	bulle.render_priority = 6
	bulle.outline_render_priority = 5
	bulle.modulate = Color(1.0, 0.92, 0.74)
	bulle.outline_modulate = Color(0.24, 0.08, 0.02)
	bulle.position = Vector3(0, 0.36, 0)
	bulle.visible = false
	add_child(bulle)


func _maille(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _mat_visage(c: Color, prio: int) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.render_priority = prio
	return m


# =================================================================== ce qu'on lui demande

## Une réplique dans sa bulle. Une réplique de l'histoire (prioritaire) remplace celle en cours ; une
## remarque à elle attend son tour (elle est perdue si Mèche parle déjà).
func dire(texte: String, secondes: float = -1.0, prioritaire: bool = true) -> void:
	if bulle == null or texte == "":
		return
	if parle_t > 0.0 and not prioritaire:
		return
	bulle.text = texte
	bulle.visible = mode != "cachee"
	bulle.modulate.a = 1.0
	parle_t = secondes if secondes > 0.0 else clampf(1.6 + texte.length() * 0.055, 2.8, 8.5)
	_prioritaire = prioritaire
	derniere = texte
	repliques += 1
	print("ILE_MANGA_V282: Mèche : ", texte)


func voler_vers(pos: Vector3, secondes: float, fin: Callable = Callable(), cible: Node3D = null) -> void:
	_vol_de = global_position
	_vol_a = pos
	_vol_t = 0.0
	_vol_d = maxf(secondes, 0.1)
	_vol_fin = fin
	_vol_suivre = cible
	mode = "vole"
	visible = true


## Elle apparaît là (posée dans le sable) : elle grandit d'un coup, comme une allumette qu'on frotte.
func naitre(pos: Vector3) -> void:
	global_position = pos
	_pose = pos
	_nait_t = 0.0
	taille = 0.05
	mode = "nait"
	visible = true


func poser(pos: Vector3) -> void:
	_pose = pos
	mode = "pose"


func suivre() -> void:
	mode = "suit"
	visible = true


func peur(secondes: float) -> void:
	_peur_t = maxf(_peur_t, secondes)


## V283 : une étincelle file jusqu'à la cible (un robot : elle le suit) ; fin() quand elle touche.
func etincelle(cible: Node3D, fin: Callable = Callable(), vers: Vector3 = Vector3.INF) -> void:
	_elan = 0.28
	var c: Node3D = Collecteur.Comete.new()
	main.add_child(c)
	c.grosseur = 0.62
	c.arc = 0.12
	var but: Vector3 = vers if cible == null else cible.global_position
	var d: float = global_position.distance_to(but)
	c.lancer(global_position + Vector3.UP * 0.08, cible, vers, Color(1.0, 0.58, 0.18), clampf(d / 26.0, 0.1, 0.6), true, fin)
	if main.has_method("sfx"):
		main.sfx("flamme_lance", global_position, -9.0)


## V283 : l'œilleton de l'ancienne lentille du phare, cerclé de laiton : un monocle. Elle en est très fière.
func monocle(oui: bool) -> void:
	portee = 1.6 if oui else 1.0
	if not oui:
		if _monocle != null:
			_monocle.queue_free()
			_monocle = null
		return
	if _monocle != null or yeux.size() < 2:
		return
	_monocle = Node3D.new()
	_monocle.name = "Monocle"
	_monocle.position = (yeux[1] as Node3D).position + Vector3(0, 0, 0.012)
	visage.add_child(_monocle)
	var laiton := _mat_visage(Color(0.86, 0.62, 0.2), 6)
	var tm := TorusMesh.new()
	tm.inner_radius = 0.0245
	tm.outer_radius = 0.0305
	tm.rings = 22
	tm.ring_segments = 6
	var cercle: MeshInstance3D = _maille(_monocle, tm, laiton, Vector3.ZERO)
	cercle.rotation.x = PI * 0.5
	var verre := _mat_visage(Color(0.75, 0.92, 1.0, 0.22), 5)
	var cy := CylinderMesh.new()
	cy.top_radius = 0.025
	cy.bottom_radius = 0.025
	cy.height = 0.001
	cy.radial_segments = 20
	cy.rings = 1
	var v: MeshInstance3D = _maille(_monocle, cy, verre, Vector3.ZERO)
	v.rotation.x = PI * 0.5
	# la chaînette, qui pend sur le côté
	for k in range(6):
		var b := SphereMesh.new()
		b.radius = 0.0024
		b.height = 0.0048
		b.radial_segments = 6
		b.rings = 3
		_maille(_monocle, b, laiton, Vector3(0.03 + sin(k * 0.5) * 0.008, -0.012 - k * 0.0085, 0.0))


# =================================================================== chaque image

func _process(delta: float) -> void:
	if main == null:
		return
	_t += delta
	_elan = maxf(_elan - delta, 0.0)
	var cam: Camera3D = get_viewport().get_camera_3d()
	match mode:
		"suit", "cachee":
			_suivre(delta, cam)
		"vole":
			_voler(delta)
		"nait":
			_nait_t += delta
			var k: float = clampf(_nait_t / 0.7, 0.0, 1.0)
			# elle jaillit (un peu trop grande), puis se pose à sa taille
			taille = 0.05 + 0.95 * (1.0 - pow(1.0 - k, 3.0)) + sin(k * PI) * 0.35
			global_position = _pose + Vector3.UP * (0.12 + sin(k * PI) * 0.25)
			if k >= 1.0:
				taille = 1.0
				mode = "pose"
		"pose":
			global_position = global_position.lerp(_pose + Vector3.UP * (0.14 + sin(_t * 2.1) * 0.03), 1.0 - exp(-delta * 6.0))
	_animer(delta, cam)
	if bavarde and mode in ["suit", "cachee"]:
		_ctx_t -= delta
		if _ctx_t <= 0.0:
			_ctx_t = 0.5
			_remarques(0.5)


func _vr() -> bool:
	return bool(main.get("xr_active"))


## Où se tenir : à l'épaule du héros (PC) ou à droite du regard (VR) ; devant quand elle parle ; au-dessus
## de la tête quand on nage.
func _cible(cam: Camera3D) -> Vector3:
	var nage: bool = main.get("mer_v55") != null and main.mer_v55 != null and bool(main.mer_v55.swimming)
	var parle: bool = parle_t > 0.0 and mode == "suit"
	if _vr() and main.get("xr_camera") != null:
		var head: Vector3 = main.xr_camera.global_position
		var fwd: Vector3 = -main.xr_camera.global_basis.z
		fwd.y = 0.0
		fwd = fwd.normalized() if fwd.length() > 0.01 else Vector3.FORWARD
		var right: Vector3 = fwd.cross(Vector3.UP)
		if nage:
			return head + Vector3.UP * 0.32 + right * 0.18 + fwd * 0.3
		if parle:
			return head + fwd * 0.72 + right * 0.26 + Vector3.DOWN * 0.1
		return head + right * 0.42 + fwd * 0.3 + Vector3.DOWN * 0.24
	var base: Vector3 = main._player_pos_v27()
	var cr := Vector3.RIGHT
	var cf := Vector3.FORWARD
	if cam != null:
		cr = cam.global_basis.x
		cr.y = 0.0
		cr = cr.normalized() if cr.length() > 0.01 else Vector3.RIGHT
		cf = -cam.global_basis.z
		cf.y = 0.0
		cf = cf.normalized() if cf.length() > 0.01 else Vector3.FORWARD
	if nage:
		return base + Vector3.UP * 2.25 + cr * 0.3
	if parle:
		return base + Vector3.UP * 1.95 + cr * 0.55 - cf * 0.35
	return base + Vector3.UP * 1.8 + cr * 0.62 - cf * 0.08


func _suivre(delta: float, cam: Camera3D) -> void:
	var c: Vector3 = _cible(cam)
	# elle flotte (un petit tour sur elle-même, de haut en bas)
	c += Vector3(sin(_t * 0.9) * 0.05, sin(_t * 2.3) * 0.04, cos(_t * 0.7) * 0.05)
	if global_position.distance_to(c) > TELEPORT:
		global_position = c
	else:
		global_position = global_position.lerp(c, 1.0 - exp(-delta * (7.0 if _vr() else 5.0)))


func _voler(delta: float) -> void:
	_vol_t += delta
	var k: float = clampf(_vol_t / _vol_d, 0.0, 1.0)
	var a: Vector3 = _vol_a
	if _vol_suivre != null and is_instance_valid(_vol_suivre):
		a = _vol_suivre.global_position
	var e: float = k * k * (3.0 - 2.0 * k)
	var p: Vector3 = _vol_de.lerp(a, e)
	p.y += sin(k * PI) * minf(_vol_de.distance_to(a) * 0.25, 2.5)
	global_position = p
	if k >= 1.0:
		mode = "suit"
		var f: Callable = _vol_fin
		_vol_fin = Callable()
		_vol_suivre = null
		if f.is_valid():
			f.call()


func _animer(delta: float, cam: Camera3D) -> void:
	# toujours tournée vers la caméra (seulement autour de la verticale)
	if cam != null:
		var to: Vector3 = cam.global_position - global_position
		to.y = 0.0
		if to.length() > 0.01:
			corps.global_basis = Basis.looking_at(-to.normalized(), Vector3.UP)
	_peur_t = maxf(_peur_t - delta, 0.0)
	var tremble: float = sin(_t * 47.0) * 0.012 * minf(_peur_t, 1.0)
	corps.position = Vector3(tremble, sin(_t * 2.6) * 0.012, 0.0)
	var s: float = taille * (0.7 if _vr() else 1.0) * (1.0 - 0.22 * minf(_peur_t, 1.0)) * (1.0 + 0.5 * sin(_elan / 0.28 * PI))
	# la flamme respire (et s'étire quand elle vole)
	var etire: float = 1.0 + (0.25 if mode == "vole" else 0.0) + sin(_t * 5.3) * 0.04
	corps.scale = Vector3(s, s * etire, s)
	# les yeux clignent ; la peur les ouvre grands
	_cligne_t -= delta
	if _cligne_t <= 0.0:
		_cligne_t = _rng.randf_range(2.2, 5.0)
		_cligne = 0.13
	_cligne = maxf(_cligne - delta, 0.0)
	var oy: float = 0.12 if _cligne > 0.0 else (1.25 if _peur_t > 0.0 else 1.0)
	for o in yeux:
		(o as Node3D).scale = Vector3(1.0, oy, 1.0)
	# la bouche bouge quand elle parle
	if parle_t > 0.0:
		parle_t -= delta
		bouche.visible = true
		bouche.scale = Vector3(1.3, 0.25 + 0.75 * absf(sin(_t * 13.0)), 0.4)
		bulle.modulate.a = clampf(parle_t * 1.5, 0.0, 1.0)
		if parle_t <= 0.0:
			bulle.visible = false
			bouche.visible = false
			_prioritaire = false
	if bulle.visible and cam != null:
		# la bulle garde la même taille à l'œil, de près (casque) comme de loin (PC)
		var d: float = cam.global_position.distance_to(bulle.global_position)
		bulle.pixel_size = clampf(d * 0.00105, 0.0005, 0.006)
		bulle.position = Vector3(0, 0.36 * s + 0.04, 0)
	# la lumière : plus forte la nuit et dans le noir ; elle vacille ; la nuit, la flamme rayonne (et le halo)
	var noir: float = _noirceur()
	var vacille: float = 0.88 + 0.12 * sin(_t * 9.1) * sin(_t * 3.7 + 1.3)
	lumiere.light_energy = lerpf(0.18, 1.35, noir) * vacille * clampf(taille, 0.0, 1.2)
	flamme_mat.set_shader_parameter("eclat", lerpf(1.0, 1.7, noir))
	coeur_mat.set_shader_parameter("eclat", lerpf(1.05, 1.9, noir))
	halo_mat.albedo_color = Color(1, 1, 1, lerpf(0.12, 1.0, noir))
	lumiere.omni_range = lerpf(3.0, 6.5, noir) * portee
	lumiere.visible = mode != "cachee"
	corps.visible = mode != "cachee"


## 0 en plein jour dehors, 1 la nuit ou dans un endroit fermé (une maison, un souterrain).
func _noirceur() -> float:
	var t: Node = main.get("temps_v56")
	if t == null:
		return 0.5
	if not t.outdoor():
		return 1.0
	var mv: Node = main.get("maisons_v81")
	if mv != null and bool(mv.get("inside")):
		return 1.0
	if main._player_pos_v27().y < -4.0:
		return 1.0
	return clampf(float(t.w_night) + float(t.w_dusk) * 0.5, 0.0, 1.0)


# =================================================================== ses remarques à elle

func _remarques(dt: float) -> void:
	var mer: Node = main.get("mer_v55")
	var sous: bool = mer != null and bool(mer.under)
	var nage: bool = mer != null and bool(mer.swimming)
	if _premier:
		# la première fois (elle arrive, ou la partie vient d'être chargée) : elle regarde où elle est, sans
		# commenter ce qui était déjà là (la nuit déjà tombée, la barque déjà en mer…)
		_premier = false
		var t0: Node = main.get("temps_v56")
		var bt0: Node = main.get("boat_v29")
		_sous_avant = false
		_nage_avant = nage
		_barque_avant = bt0 != null and bool(bt0.driving)
		_vol_avant = _en_vol()
		_nuit_avant = t0 != null and bool(t0.lamps_on)
		_noir_avant = _noirceur() >= 1.0 and t0 != null and not t0.outdoor()
		return
	# sous l'eau : dans la poche ! (le temps de le dire, puis elle disparaît ; elle ressort en remontant)
	if sous and not _sous_avant:
		peur(1.5)
		dire("Je t'attends dans ta poche ! Bloup !", 1.8)
		_cacher_t = 1.5
	elif not sous and _sous_avant:
		_cacher_t = -1.0
		mode = "suit"
		peur(1.5)
		dire("Pfff… Je suis encore allumée ? Oui ? Ouf.", 3.2)
	_sous_avant = sous
	if _cacher_t > 0.0:
		_cacher_t -= dt
		if _cacher_t <= 0.0 and sous:
			mode = "cachee"
	if mode == "cachee":
		bulle.visible = false
		return
	if nage and not _nage_avant:
		peur(2.5)
		dire("Pas l'eau ! Pas l'eau ! Je monte sur ta tête !", 3.0, false)
	_nage_avant = nage
	var bt: Node = main.get("boat_v29")
	var barque: bool = bt != null and bool(bt.driving)
	if barque and not _barque_avant:
		dire("Ça tangue… Rame doucement. Pas d'éclaboussures, hein !", 3.5, false)
	_barque_avant = barque
	var vol: bool = _en_vol()
	if vol and not _vol_avant:
		peur(3.0)
		dire("Le vent ! Le VENT ! Ne me lâche pas !", 3.0, false)
	_vol_avant = vol
	var t: Node = main.get("temps_v56")
	var nuit: bool = t != null and bool(t.lamps_on)
	if nuit and not _nuit_avant and t.outdoor():
		dire("La nuit tombe. Regarde comme je brille !", 3.0, false)
	_nuit_avant = nuit
	var noir: bool = _noirceur() >= 1.0 and t != null and not t.outdoor()
	if noir and not _noir_avant:
		dire("Il fait tout noir, ici. Reste près de moi.", 3.0, false)
	_noir_avant = noir
	# on a pris un coup
	var h: Node = main.get("hero_v28")
	_aie_t = maxf(_aie_t - dt, 0.0)
	if h != null:
		var hp: int = int(h.hp)
		if _vie_avant >= 0 and hp < _vie_avant and _aie_t <= 0.0:
			_aie_t = 40.0
			dire("Ouille ! Ça va ? Fais attention à toi… et à moi !", 3.0, false)
		_vie_avant = hp
	# de temps en temps, une idée qui lui passe par la tête
	_bavard_t -= dt
	if _bavard_t <= 0.0:
		_bavard_t = _rng.randf_range(240.0, 420.0)
		var i: int = _rng.randi() % BAVARDAGES.size()
		dire(str(BAVARDAGES[i]), -1.0, false)
		if str(BAVARDAGES[i]).begins_with("Atch") and main.has_method("sfx"):
			main.sfx("eternuement", global_position, -10.0)


func _en_vol() -> bool:
	for k in ["ciel_v54", "aeronef_v76"]:
		var n: Node = main.get(k)
		if n != null and bool(n.get("riding")):
			return true
	return false
