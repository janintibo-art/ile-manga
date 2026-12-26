extends Node
## V281 : le casque simulé (demandé par l'auteur : « le jeu se lance en double, pour faire des tests sans le
## casque »). Lancé avec l'argument « --casque-simule » (Mondes_de_Travers_controle\10_casque_simule.bat), le jeu
## sur l'écran du PC dessine ce que dessinerait le casque :
##   - DEUX images, une par œil, chacune à la taille d'image du casque (celle que le vrai casque a demandée la
##     dernière fois qu'il a lancé cette copie du jeu, rangée dans user://casque_reel.cfg ; sinon 2064 × 2208,
##     l'écran d'un œil du Quest 3), les deux yeux écartés de 6,4 cm, le champ de vision du Quest 3 ;
##   - avec les réglages du casque : le lissage et les ombres choisis au lancement (main._configure_quality),
##     la fluidité VR (modèles « casque », seuil de détail, ombrage des recoins coupé : vr_fluidite_v199.gd),
##     le bord de l'image calculé moins finement (comme le rendu fovéal du casque, V199) ;
##   - la fenêtre montre les deux yeux côte à côte, en petit ; le jeu se joue au clavier et à la souris.
## La sonde (tests/memoire/outils/sonde_vr_ecoute.gd) additionne le temps de la carte graphique des deux yeux :
## son journal se lit comme celui d'une balade au casque (tests/outils/lire_ecoute.py).
## Ce qui diffère du vrai casque (à savoir en lisant les chiffres) : le casque dessine les deux yeux d'une seule
## passe (le tri des objets une fois) ; ici, deux passes : le processeur de rendu travaille un peu plus. Pas de
## transmission vers le casque (Link), pas de déformation des lentilles. À recaler sur une vraie balade.

const CFG := "user://casque_reel.cfg"
const ECART_YEUX := 0.064
const FOV_VERTICAL := 96.0
const TAILLE_DEFAUT := Vector2i(2064, 2208)

var main: Node
var taille: Vector2i = TAILLE_DEFAUT
var yeux: Array = []          # [SubViewport gauche, SubViewport droit]
var cameras: Array = []
var _horloge := 0.0


static func demande() -> bool:
	return OS.get_cmdline_user_args().has("--casque-simule") or OS.get_cmdline_args().has("--casque-simule")


## Le vrai casque note la taille d'image qu'il demande (appelé par main._init_native_xr).
static func noter_casque(xr: XRInterface) -> void:
	if xr == null:
		return
	var t: Vector2 = xr.get_render_target_size()
	if t.x < 100.0 or t.y < 100.0:
		return
	var cfg := ConfigFile.new()
	cfg.load(CFG)
	cfg.set_value("casque", "largeur", int(t.x))
	cfg.set_value("casque", "hauteur", int(t.y))
	cfg.save(CFG)
	print("ILE_MANGA_V281: taille d'image du casque par œil : %d × %d (notée pour le casque simulé)" % [int(t.x), int(t.y)])


func setup(main_node: Node) -> void:
	main = main_node
	name = "Casque_simule_v281"
	process_mode = Node.PROCESS_MODE_ALWAYS
	var cfg := ConfigFile.new()
	var source: String = "l'écran d'un œil du Quest 3 (le vrai casque n'a pas encore lancé cette copie)"
	if cfg.load(CFG) == OK and int(cfg.get_value("casque", "largeur", 0)) > 100:
		taille = Vector2i(int(cfg.get_value("casque", "largeur", 0)), int(cfg.get_value("casque", "hauteur", 0)))
		source = "celle que le casque a demandée"
	main.add_child(self)
	var vp: Viewport = get_viewport()
	var couche := CanvasLayer.new()
	couche.layer = -10
	add_child(couche)
	var boite := HBoxContainer.new()
	boite.set_anchors_preset(Control.PRESET_FULL_RECT)
	boite.add_theme_constant_override("separation", 4)
	boite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	couche.add_child(boite)
	var fovea: ImageTexture = _fovea()
	for i in range(2):
		var sv := SubViewport.new()
		sv.name = "Oeil_gauche" if i == 0 else "Oeil_droit"
		sv.size = taille
		sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		sv.vrs_mode = Viewport.VRS_TEXTURE
		sv.vrs_texture = fovea
		add_child(sv)
		var cam := Camera3D.new()
		cam.fov = FOV_VERTICAL
		cam.keep_aspect = Camera3D.KEEP_HEIGHT
		sv.add_child(cam)
		cam.current = true
		yeux.append(sv)
		cameras.append(cam)
		RenderingServer.viewport_set_measure_render_time(sv.get_viewport_rid(), true)
		var tr := TextureRect.new()
		tr.texture = sv.get_texture()
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tr.size_flags_vertical = Control.SIZE_EXPAND_FILL
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		boite.add_child(tr)
	_copier_reglages()
	# la fenêtre ne dessine plus le monde elle-même : seulement les deux yeux (et l'interface par-dessus)
	vp.disable_3d = true
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	print("ILE_MANGA_V281: casque simulé : deux yeux de %d × %d (%s), champ %.0f°, lissage %s, rendu fovéal" % [
		taille.x, taille.y, source, FOV_VERTICAL, str(yeux[0].msaa_3d)])


## On rend la fenêtre à son monde (les tests ; le jeu, lui, garde le casque simulé jusqu'au bout).
func arreter() -> void:
	var vp: Viewport = get_viewport()
	if vp != null:
		vp.disable_3d = false
	queue_free()


## Le temps de la carte graphique pour les deux yeux (ms), et celui du processeur de rendu.
func gpu_ms() -> float:
	var s := 0.0
	for sv in yeux:
		s += RenderingServer.viewport_get_measured_render_time_gpu((sv as SubViewport).get_viewport_rid())
	return s


func cpu_ms() -> float:
	var s := 0.0
	for sv in yeux:
		s += RenderingServer.viewport_get_measured_render_time_cpu((sv as SubViewport).get_viewport_rid())
	return s


func _process(delta: float) -> void:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam != null:
		for i in range(2):
			var c: Camera3D = cameras[i]
			c.global_transform = cam.global_transform * Transform3D(Basis.IDENTITY, Vector3((-0.5 if i == 0 else 0.5) * ECART_YEUX, 0, 0))
			c.near = cam.near
			c.far = cam.far
			c.cull_mask = cam.cull_mask
			c.environment = cam.environment
			c.attributes = cam.attributes
	_horloge -= delta
	if _horloge <= 0.0:
		_horloge = 1.0
		_copier_reglages()


## Les réglages d'image que le jeu pose sur la fenêtre (lissage, seuil de détail…) vont aux deux yeux.
func _copier_reglages() -> void:
	var vp: Viewport = get_viewport()
	for sv in yeux:
		var s: SubViewport = sv
		s.msaa_3d = vp.msaa_3d
		s.screen_space_aa = vp.screen_space_aa
		s.use_taa = false
		s.use_debanding = vp.use_debanding
		s.mesh_lod_threshold = vp.mesh_lod_threshold
		s.positional_shadow_atlas_size = vp.positional_shadow_atlas_size
		s.positional_shadow_atlas_16_bits = vp.positional_shadow_atlas_16_bits
		s.scaling_3d_mode = vp.scaling_3d_mode
		s.scaling_3d_scale = vp.scaling_3d_scale


## Le rendu fovéal (comme vrs_min_radius 32 %, vrs_strength 0,6 du casque) : le centre plein, puis le bord
## calculé un point sur quatre, puis un sur seize tout au bord.
func _fovea() -> ImageTexture:
	var n := 128
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in range(n):
		for x in range(n):
			var r: float = Vector2((x + 0.5) / n - 0.5, (y + 0.5) / n - 0.5).length() * 2.0
			var c := Color(0, 0, 0)
			if r > 0.9:
				c = Color(1.0, 1.0, 0.0)
			elif r > 0.32:
				c = Color(0.5, 0.5, 0.0)
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)
