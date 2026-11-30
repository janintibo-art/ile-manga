extends SceneTree
## V221 : des images des coups d'arme, pour juger l'effet (lancé par tests/outils/rendu_coups221.sh). Le même
## atelier que rendu_magie.gd (un sol, un ciel simple, un mur, un sanglier, un poteau de 1,80 m) ; chaque
## effet, image par image : le coup qui porte (l'acier, puis un coup critique de la forge, puis l'âme de chaque
## arme), la lame d'énergie du coup chargé, l'anneau de la tournoyante, le sol frappé (le coup plongeant, le
## coup final, la chute d'un ennemi), la mort d'un ennemi (ordinaire, en feu, gelé), la traînée de la lame. « avant » : les effets d'avant la V221 ; « apres » : ceux de coups_v221.gd,
## par le même chemin que le jeu quand il est branché. Le temps avance d'un pas fixe (--fixed-fps).
## Arguments : DOSSIER [tout | une scène] [jour | nuit] [deux | apres | avant].

const Bete := preload("res://scripts/monstre_v140.gd")
const Fx := preload("res://scripts/combat_fx_v129.gd")
const Coups := preload("res://scripts/coups_v141.gd")
const Elements := preload("res://scripts/elements_v143.gd")
const Combat := preload("res://scripts/combat_v28.gd")
const Armes := preload("res://scripts/armes_v129.gd")
const Trainee := preload("res://scripts/trainee_v34.gd")


class FauxSac:
	extends Node
	var equipped: String = "epee"


class FakeMain:
	extends Node3D
	var combat_fx_v129: Node = null
	var combat_v28: Node = null
	var coups_v141: Node = null
	var inventory_v28: Node = null
	var elements_v143: Node = null
	var magie_v219: Node = null
	var coups_v221: Node = null
	var trainee_v34: Node = null
	var hero_v28: Node = null
	var right_hand: Node3D = null
	var pc_body: Node = null
	var vr_body: Node = null
	var xr_active: bool = false

	func _height_at(_x: float, _z: float) -> float:
		return 0.0

	func sfx(_n: String, _at: Variant = null, _v: float = 0.0) -> void:
		pass

	func _show_message_v28(_t: String) -> void:
		pass

	func _player_pos_v27() -> Vector3:
		return Vector3(0, 0, 60)


class FakeMgr:
	extends Node3D
	var main: Node
	var active: bool = false

	func night() -> bool:
		return false

	func alert(_m: Node) -> void:
		pass

	func hurt_player(_a: int, _f: Vector3) -> void:
		pass

	func take_token(_b: Node) -> bool:
		return true

	func release_token(_b: Node) -> void:
		pass

	func shove(_v: Vector3) -> void:
		pass


var out: String = ""
var quoi: String = "tout"
var nuit: bool = false
var versions: Array = ["apres", "avant"]
var cam: Camera3D
var mgr: Node3D
var fm: FakeMain
var fx: Node
var el: Node
var M: Node
var C: Node
var sun: DirectionalLight3D
var n_img: int = 0
var bete: CharacterBody3D
## le jeu passe-t-il déjà par coups_v221 ? (sinon l'outil l'appelle lui-même, pour la mise au point)
var branche: bool = false


func _initialize() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	out = str(a[0])
	quoi = str(a[1]) if a.size() > 1 else "tout"
	nuit = a.size() > 2 and str(a[2]) == "nuit"
	if a.size() > 3 and str(a[3]) in ["apres", "avant"]:
		versions = [str(a[3])]
	_monde()
	fm = FakeMain.new()
	root.add_child(fm)
	fx = Fx.new()
	fm.add_child(fx)
	fx.setup(fm)
	fm.combat_fx_v129 = fx
	var cp: Node = Coups.new()
	fm.add_child(cp)
	cp.setup(fm)
	fm.coups_v141 = cp
	var cb: Node = Combat.new()
	fm.add_child(cb)
	cb.set("main", fm)
	fm.combat_v28 = cb
	el = Elements.new()
	fm.add_child(el)
	el.setup(fm)
	fm.elements_v143 = el
	M = load("res://scripts/magie_v219.gd").new()
	fm.add_child(M)
	M.setup(fm)
	fm.magie_v219 = M
	C = load("res://scripts/coups_v221.gd").new()
	fm.add_child(C)
	C.setup(fm)
	fm.inventory_v28 = FauxSac.new()
	fm.add_child(fm.inventory_v28)
	branche = (Fx as GDScript).source_code.contains("coups_v221")
	print("RENDU le jeu passe par coups_v221 : ", branche)
	mgr = FakeMgr.new()
	mgr.main = fm
	root.add_child(mgr)
	cam = Camera3D.new()
	cam.fov = 50.0
	root.add_child(cam)
	cam.current = true
	var poteau := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.08
	cm.bottom_radius = 0.08
	cm.height = 1.8
	poteau.mesh = cm
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.5, 0.36, 0.22)
	poteau.material_override = pmat
	poteau.position = Vector3(-2.4, 0.9, -0.6)
	root.add_child(poteau)
	for i in 3:
		await process_frame
	bete = _sanglier(Vector3(2.2, 0, -1.0))
	for i in 30:
		await process_frame
	for scene in ["impact", "ames", "lame", "tourbillon", "sol", "mort", "trainee"]:
		if quoi in ["tout", scene]:
			for version in versions:
				await call("_" + scene, version)
	quit()


func _sanglier(at: Vector3) -> CharacterBody3D:
	var b: CharacterBody3D = Bete.new()
	mgr.add_child(b)
	b.setup(mgr, "sanglier", at)
	b.set_physics_process(false)
	b.set_process(false)
	return b


## « apres » : le jeu avec coups_v221 ; « avant » : sans.
func _version(version: String) -> bool:
	var neuf: bool = version == "apres"
	fm.coups_v221 = C if neuf else null
	return neuf


func _menage(s: float = 1.2) -> void:
	await _attendre(s)
	for c in M.get_children():
		c.queue_free()
	for c in C.get_children():
		c.queue_free()
	M.marques.clear()
	M.givres.clear()
	await process_frame


func _vise(at: Vector3, d: float, haut: float = 0.3, tour: float = 0.55) -> void:
	cam.global_position = at + Vector3(sin(tour) * d, d * haut, cos(tour) * d)
	cam.look_at(at, Vector3.UP)


func _attendre(s: float) -> void:
	await create_timer(s).timeout


func _shot(nom: String) -> void:
	await process_frame
	n_img += 1
	var img: Image = root.get_texture().get_image()
	img.save_png("%s/%02d_%s.png" % [out, n_img, nom])
	print("RENDU ", nom)


## Le flanc du sanglier, côté caméra, et d'où vient le coup (de devant la caméra, un peu à gauche : comme
## dans le jeu, où l'on voit le coup depuis celui qui frappe).
func _flanc() -> Array:
	var h: float = maxf(float(bete.get("hit_height")), 0.3)
	var c: Vector3 = bete.global_position + Vector3.UP * h * 0.62 + Vector3(0.1, 0, 0.35)
	return [c, c + Vector3(0.3, 0.1, 1.7)]


func _coup(neuf: bool, at: Vector3, crit: bool, item: String, from: Vector3) -> void:
	if neuf and not branche:
		C.impact(at, crit, item, from)
	else:
		fx.impact(at, crit, item, from)


## Le coup qui porte : l'acier, puis un coup critique de la forge.
func _impact(version: String) -> void:
	var neuf: bool = _version(version)
	var f: Array = _flanc()
	_vise(f[0], 4.6, 0.22, 0.45)
	_coup(neuf, f[0], false, "epee", f[1])
	for e in [["1_acier", 0.04], ["2_acier", 0.07], ["3_acier", 0.1]]:
		await _attendre(float(e[1]))
		await _shot("impact_%s_%s" % [version, e[0]])
	await _menage()
	_coup(neuf, f[0], true, "epee_naine", f[1])
	for e in [["4_critique", 0.07], ["5_critique", 0.07], ["6_critique", 0.14]]:
		await _attendre(float(e[1]))
		await _shot("impact_%s_%s" % [version, e[0]])
	await _menage()


## L'âme de chaque arme.
func _ames(version: String) -> void:
	var neuf: bool = _version(version)
	var f: Array = _flanc()
	_vise(f[0], 4.6, 0.22, 0.45)
	for item in ["epee_nuees", "trident_marees", "sabre_corsaire", "lame_coeur", "baton_sorcier", ""]:
		_coup(neuf, f[0], false, item, f[1])
		await _attendre(0.1)
		await _shot("ames_%s_%s" % [version, str(Armes.ame(item)["genre"])])
		await _menage(1.0)


## Le coup chargé : vu de côté, puis par celui qui le lance.
func _lame(version: String) -> void:
	var neuf: bool = _version(version)
	var o := Vector3(-2.2, 1.1, 0.6)
	var dir := Vector3(1, 0, -0.35).normalized()
	for vue in ["cote", "heros"]:
		if vue == "cote":
			_vise(Vector3(0.6, 1.0, 0), 7.5, 0.3, 0.75)
		else:
			cam.global_position = o - dir * 2.6 + Vector3.UP * 0.75
			cam.look_at(o + dir * 3.0 + Vector3.UP * -0.2, Vector3.UP)
		if neuf and not branche:
			C.lame(o, dir, "epee" if vue == "cote" else "epee_naine")
		else:
			fx.slash_wave(o, dir, "epee" if vue == "cote" else "epee_naine")
		for e in [["1", 0.06], ["2", 0.1], ["3", 0.14]]:
			await _attendre(float(e[1]))
			await _shot("lame_%s_%s_%s" % [version, vue, e[0]])
		await _menage()


## L'attaque tournoyante.
func _tourbillon(version: String) -> void:
	var neuf: bool = _version(version)
	var c := Vector3(-0.4, 0, 0.6)
	_vise(c + Vector3.UP * 1.0, 7.5, 0.34, 0.5)
	if neuf and not branche:
		C.tourbillon(c, "epee_naine")
	else:
		fx.whirl(c, "epee_naine")
	for e in [["1", 0.05], ["2", 0.12], ["3", 0.16]]:
		await _attendre(float(e[1]))
		await _shot("tourbillon_%s_%s" % [version, e[0]])
	await _menage()


## Le sol frappé de toute sa force (le coup plongeant), le coup final d'un enchaînement, la chute d'un ennemi.
func _sol(version: String) -> void:
	var neuf: bool = _version(version)
	var c := Vector3(-0.4, 0, 0.6)
	var dir := Vector3(1, 0, -0.3).normalized()
	_vise(c + Vector3.UP * 0.6, 7.5, 0.42, 0.5)
	if neuf and not branche:
		C.onde_sol(c, 2.4)
	else:
		fm.coups_v141.onde_sol(c + Vector3.UP * 0.2, 2.4)
	for e in [["onde_1", 0.08], ["onde_2", 0.14], ["onde_3", 0.3]]:
		await _attendre(float(e[1]))
		await _shot("sol_%s_%s" % [version, e[0]])
	await _menage(1.6)
	if neuf and not branche:
		C.final(c, dir)
	else:
		fm.coups_v141.coup_final(c + Vector3.UP * 1.0, dir, false)
	for e in [["final_1", 0.1], ["final_2", 0.2]]:
		await _attendre(float(e[1]))
		await _shot("sol_%s_%s" % [version, e[0]])
	await _menage(1.4)
	if neuf and not branche:
		C.chute(c)
	else:
		fx._puffs(c + Vector3.UP * 0.12, 12, Color(0.62, 0.56, 0.46, 0.6), 0.4, 1.5, 1.2, 0.4, 1.5, 0.12, 0.5)
	await _attendre(0.35)
	await _shot("sol_%s_chute" % version)
	await _menage(1.6)


## La mort d'un ennemi : ordinaire, puis en feu, puis gelé.
func _mort(version: String) -> void:
	var neuf: bool = _version(version)
	for etat in ["", "feu", "gel"]:
		var b: CharacterBody3D = _sanglier(Vector3(-0.3, 0, 0.8))
		_vise(b.global_position + Vector3.UP * 0.7, 5.6, 0.3, 0.5)
		await _attendre(0.3)
		if etat == "feu":
			el.enflammer(b)
		elif etat == "gel":
			el.geler(b, 6.0)
		await _attendre(0.3)
		b.set_physics_process(true)
		b.call("_die")
		# (dans le jeu, c'est la faune qui prévient le module ; l'atelier n'a pas de faune)
		if neuf:
			C.mort(b)
		# (il tombe, le front le parcourt, il est changé, il s'en va ; gelé, tout va plus vite)
		var pas: Array = [0.2, 0.2, 0.2, 0.2, 0.2] if etat == "gel" else [0.3, 0.45, 0.35, 0.3, 0.3]
		for i in pas.size():
			await _attendre(float(pas[i]))
			await _shot("mort_%s_%s%d" % [version, (etat + "_") if etat != "" else "", i + 1])
		await _attendre(0.8)
		if is_instance_valid(b):
			b.queue_free()
		el.reset()
		await _menage(0.6)


## La traînée de la lame : une épée tenue comme dans le casque, pour un grand coup de taille en travers (de
## l'épaule droite à la hanche gauche), vu de face.
func _trainee(version: String) -> void:
	var neuf: bool = _version(version)
	fm.xr_active = true
	var main_d := Node3D.new()
	fm.add_child(main_d)
	fm.right_hand = main_d
	var porte := Node3D.new()
	porte.name = "Arme_VR_v28"
	porte.rotation_degrees = Vector3(-90, 0, 0)
	porte.position = Vector3(0, -0.01, 0.03)
	porte.add_child(Armes.build("epee_naine"))
	main_d.add_child(porte)
	fm.inventory_v28.equipped = "epee_naine"
	var tr: Node = Trainee.new()
	fm.add_child(tr)
	tr.setup(fm)
	fm.trainee_v34 = tr
	var epaule := Vector3(-0.2, 1.35, 0.9)
	cam.global_position = epaule + Vector3(-0.5, 0.25, -3.4)
	cam.look_at(epaule + Vector3(0.0, -0.1, -0.6), Vector3.UP)
	var pris: int = 0
	for i in range(14):
		var u: float = float(i) / 13.0
		var a: float = lerpf(1.0, -0.9, u)
		var dir := Vector3(sin(a) * 0.8, 0.85 - 1.5 * u, -0.6 - 0.25 * sin(u * PI)).normalized()
		main_d.global_position = epaule + dir * 0.55
		main_d.global_transform = Transform3D(Basis.looking_at(dir, Vector3.UP), main_d.global_position)
		await process_frame
		if i in [5, 9, 13]:
			pris += 1
			await _shot("trainee_%s_%d" % [version, pris])
	await _attendre(0.1)
	await _shot("trainee_%s_4" % version)
	tr.queue_free()
	main_d.queue_free()
	fm.trainee_v34 = null
	fm.xr_active = false
	fm.inventory_v28.equipped = "epee"
	await _menage(0.6)


func _monde() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	if nuit:
		psm.sky_top_color = Color(0.01, 0.015, 0.04)
		psm.sky_horizon_color = Color(0.04, 0.05, 0.09)
		psm.ground_bottom_color = Color(0.01, 0.01, 0.02)
		psm.ground_horizon_color = Color(0.04, 0.05, 0.09)
	sky.sky_material = psm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.35 if nuit else 1.0
	# comme dans le jeu (main.gd) : AgX, la lueur des matières vives
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.glow_enabled = true
	env.glow_intensity = 0.35
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.15
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 35, 0)
	sun.shadow_enabled = true
	sun.light_energy = 0.12 if nuit else 1.2
	sun.light_color = Color(0.6, 0.7, 1.0) if nuit else Color(1.0, 0.96, 0.9)
	root.add_child(sun)
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(60, 60)
	g.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.33, 0.39, 0.22)
	gm.roughness = 0.95
	g.material_override = gm
	root.add_child(g)
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(60, 1, 60)
	cs.shape = bs
	cs.position.y = -0.5
	body.add_child(cs)
	root.add_child(body)
	# un mur, pour voir la lumière des sorts sur le décor
	var mur := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(9, 3.2, 0.5)
	mur.mesh = bm
	var mm := StandardMaterial3D.new()
	mm.albedo_color = Color(0.55, 0.52, 0.48)
	mm.roughness = 0.9
	mur.material_override = mm
	mur.position = Vector3(1.0, 1.6, -4.5)
	root.add_child(mur)
