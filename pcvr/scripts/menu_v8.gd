extends Node
const Lumi126 := preload("res://scripts/luminosite_v126.gd")
## Menu PC + panneau 3D en VR ; manette droite pour selection, gachette pour valider.
signal start_slot(slot: int, new_game: bool)
signal save_requested(slot: int)
signal delete_requested(slot: int)
signal resume_requested

const Saves = preload("res://scripts/save_manager.gd")
const Langue = preload("res://scripts/langue_v104.gd")
const Public = preload("res://scripts/public_v111.gd")
const Sensations = preload("res://scripts/sensations_v225.gd")
## V111 : au début d'une nouvelle partie (ou en reprenant une partie si rien n'a encore été choisi),
## le menu demande la version : Tout public ou Public averti. [action, emplacement] en attente.
const PUBLIC_CHOIX := ["Tout public  —  sans alcool, pour toute la famille", "Public averti  —  rhum, grog, insultes salées, bagarres plus rudes"]
var _apres_public: Array = []
var opened: bool = true
var playing: bool = false
var pc_layer: CanvasLayer
var frame: Control
var list_box: VBoxContainer
var heading: Label
var menu_glow_time: float = 0.0
var vr_panel: Node3D
var vr_text: Label3D
var vr_titre: Label3D                      # V235 : le nom du jeu, en or, dans le bandeau
var vr_help: Label3D
## V199 : en VR, le menu est posé devant soi dans le monde (il ne suit plus la tête) ; un rayon part de
## la manette droite : la ligne visée s'éclaire, la gâchette la choisit (le joystick marche toujours).
const RANGEES_VR := 20
## V230 : les Paramètres comptent 14 lignes dans le casque pour 13 places : « Retour » ne s'affichait plus.
## Jusqu'à 13 lignes rien ne change ; au-delà, les lignes se resserrent pour tenir toutes dans le panneau.
const RANGEES_PLEINES := 13
const RANGEE_H := 0.075
const RANGEE_HAUT := 0.36
var vr_rangees: Array = []                 # les lignes du menu (Label3D)
var vr_surbrillance: MeshInstance3D        # la barre dorée derrière la ligne choisie
var vr_rayon: MeshInstance3D               # le rayon de la manette
var vr_point: MeshInstance3D               # là où il touche le panneau
var visee: XRController3D                  # la manette droite, pose « aim » (pour viser)
var _vise: int = -1
var _hors_vue: float = 0.0
var _pose_ok: bool = false
var right_hand: XRController3D
var xr_camera: XRCamera3D
var xr_mode: bool = false
var selection: int = 0
var neutral: bool = true
var trigger_ready: bool = true
var options: Array[String] = []
var view: String = "home"
## V72 : une confirmation avant d'écraser, d'effacer ou de quitter : [action, emplacement]
var _confirm: Array = []
var _logo: TextureRect                   # V74 : le logo rapetisse si l'écran est bas
var seconds: float = 0.0
var active_slot: int = 1

func setup(use_xr: bool, camera: XRCamera3D, controller: XRController3D) -> void:
	xr_mode = use_xr
	xr_camera = camera
	right_hand = controller
	if xr_mode:
		_make_vr_panel()
	else:
		_make_pc_panel()
	_show_view("home")

func _make_pc_panel() -> void:
	pc_layer = CanvasLayer.new()
	pc_layer.layer = 12
	add_child(pc_layer)
	frame = ColorRect.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.color = Color(0.018, 0.047, 0.085, 0.42)
	pc_layer.add_child(frame)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(690, 540)
	# ILE_MANGA_MENU_V9 : panneau aux couleurs de l'aventure.
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.095, 0.145, 0.93)
	style.border_color = Color(0.98, 0.76, 0.32)
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	style.set_content_margin_all(24)
	style.shadow_color = Color(0, 0, 0, 0.45)
	style.shadow_size = 16
	card.add_theme_stylebox_override("panel", style)
	center.add_child(card)
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 13)
	card.add_child(inner)
	heading = Label.new()
	heading.text = "✦  LES MONDES DE TRAVERS  ✦"
	heading.add_theme_color_override("font_color", Color(1.0, 0.82, 0.47))
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 28)
	inner.add_child(heading)
	var top_line := Label.new()
	top_line.text = "✦  UN HORIZON, MILLE HISTOIRES  ✦"
	top_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top_line.add_theme_color_override("font_color", Color(0.74, 0.92, 1.0))
	top_line.add_theme_font_size_override("font_size", 15)
	inner.add_child(top_line)
	# V53 : l'illustration du titre seule (l'icône du jeu contient de faux boutons)
	var logo_file := load("res://assets/textures/ui/les_mondes_de_travers_logo.png") as Texture2D
	if logo_file != null:
		var logo := TextureRect.new()
		_logo = logo
		logo.texture = logo_file
		logo.custom_minimum_size = Vector2(0, 170)
		logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		inner.add_child(logo)
	list_box = VBoxContainer.new()
	list_box.add_theme_constant_override("separation", 8)
	inner.add_child(list_box)

func _make_vr_panel() -> void:
	vr_panel = Node3D.new()
	vr_panel.name = "Menu_VR_3D"
	# V199 : posé dans le monde (enfant de l'origine VR, il suit les déplacements, pas la tête)
	var origine: Node = xr_camera.get_parent() if xr_camera.get_parent() != null else xr_camera
	origine.add_child(vr_panel)
	vr_panel.position = Vector3(0.0, 1.5, -1.8)
	var background := MeshInstance3D.new()
	var rect := QuadMesh.new()
	rect.size = Vector2(1.9, 1.45)
	background.mesh = rect
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	# V235 : un fond plein : transparent, il se dessinait parfois par-dessus le titre et l'aide (ternis)
	material.albedo_color = Color(0.03, 0.075, 0.135)
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	background.material_override = material
	background.position.z = -0.03
	vr_panel.add_child(background)
	# V235 : un cadre doré autour du panneau, un bandeau pour le titre, un filet doré dessous et un autre
	# au-dessus de l'aide ; le nom du jeu en or, le titre de la page en dessous
	for d235 in [[Vector2(1.94, 1.49), Vector3(0, 0, -0.034), Color(0.98, 0.76, 0.32, 1.0)], [Vector2(1.9, 0.27), Vector3(0, 0.59, -0.024), Color(0.075, 0.16, 0.27, 1.0)],
			[Vector2(1.78, 0.005), Vector3(0, 0.447, -0.02), Color(0.98, 0.76, 0.32, 1.0)], [Vector2(1.78, 0.003), Vector3(0, -0.595, -0.02), Color(0.5, 0.42, 0.24, 1.0)]]:
		var deco := MeshInstance3D.new()
		var qd := QuadMesh.new()
		qd.size = d235[0]
		deco.mesh = qd
		var md := StandardMaterial3D.new()
		md.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		md.albedo_color = d235[2]
		if (d235[2] as Color).a < 1.0:
			md.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		md.cull_mode = BaseMaterial3D.CULL_DISABLED
		deco.material_override = md
		deco.position = d235[1]
		deco.name = "Deco_v235_%d" % vr_panel.get_child_count()
		vr_panel.add_child(deco)
	vr_titre = Label3D.new()
	vr_titre.font_size = 64
	vr_titre.pixel_size = 0.0015
	vr_titre.outline_size = 10
	vr_titre.modulate = Color(1.0, 0.82, 0.47)
	vr_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vr_titre.position = Vector3(0, 0.635, 0.0)
	vr_panel.add_child(vr_titre)
	vr_text = Label3D.new()
	vr_text.font_size = 44
	vr_text.pixel_size = 0.0014
	vr_text.outline_size = 8
	vr_text.modulate = Color(0.74, 0.92, 1.0)
	vr_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vr_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	vr_text.position = Vector3(0, 0.515, 0.0)
	vr_panel.add_child(vr_text)
	vr_surbrillance = MeshInstance3D.new()
	var barre := QuadMesh.new()
	barre.size = Vector2(1.78, RANGEE_H * 0.92)
	vr_surbrillance.mesh = barre
	var mb := StandardMaterial3D.new()
	mb.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mb.albedo_color = Color(0.99, 0.76, 0.32, 0.28)
	mb.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mb.render_priority = -1
	vr_surbrillance.material_override = mb
	vr_surbrillance.position = Vector3(0, RANGEE_HAUT, -0.015)
	vr_panel.add_child(vr_surbrillance)
	for i in range(RANGEES_VR):
		var r := Label3D.new()
		r.font_size = 44
		r.pixel_size = 0.0013
		r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		r.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		r.position = Vector3(0, RANGEE_HAUT - RANGEE_H * i, 0.0)
		r.modulate = Color(0.86, 0.92, 1.0)
		r.outline_size = 6
		vr_panel.add_child(r)
		vr_rangees.append(r)
	vr_help = Label3D.new()
	vr_help.text = "Visez avec la manette droite, gâchette : valider  |  Joystick droit : choisir  |  Bouton ≡ gauche : ouvrir ou fermer"
	vr_help.font_size = 34
	vr_help.pixel_size = 0.001
	vr_help.modulate = Color(0.66, 0.76, 0.86)
	vr_help.position = Vector3(0, -0.64, 0.01)
	vr_panel.add_child(vr_help)
	# le rayon de la manette et son point lumineux
	var mr := StandardMaterial3D.new()
	mr.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mr.albedo_color = Color(0.75, 0.92, 1.0, 0.55)
	mr.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vr_rayon = MeshInstance3D.new()
	vr_rayon.name = "Rayon_menu_v199"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.0025
	cyl.bottom_radius = 0.0025
	cyl.height = 1.0
	cyl.radial_segments = 6
	cyl.rings = 1
	vr_rayon.mesh = cyl
	vr_rayon.material_override = mr
	vr_rayon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	vr_rayon.top_level = true
	vr_rayon.visible = false
	add_child(vr_rayon)
	vr_point = MeshInstance3D.new()
	var sp := SphereMesh.new()
	sp.radius = 0.012
	sp.height = 0.024
	vr_point.mesh = sp
	var mp := StandardMaterial3D.new()
	mp.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mp.albedo_color = Color(1.0, 0.85, 0.45)
	vr_point.material_override = mp
	vr_point.top_level = true
	vr_point.visible = false
	add_child(vr_point)
	_premier_plan_v242()


## V242 : le menu passe devant tout. Posé à 1,8 m, il pouvait se cacher derrière un mur, un arbre, un
## habitant ou le tableau de bord du rover. Chaque morceau du panneau se dessine désormais sans tenir compte
## de ce qui est devant, dans un ordre fixé : le cadre, le fond, le bandeau et les filets, la ligne choisie,
## puis les textes (le contour, puis la lettre) ; le rayon et son point en dernier.
func _premier_plan_v242() -> void:
	var nb_deco: int = 0
	for n in vr_panel.get_children():
		if n is Label3D:
			var l: Label3D = n
			l.no_depth_test = true
			l.outline_render_priority = 103
			l.render_priority = 104
		elif n is MeshInstance3D:
			var mi: MeshInstance3D = n
			var prio: int = 100
			if mi == vr_surbrillance:
				prio = 102
			elif str(mi.name).begins_with("Deco_v235"):
				prio = 99 if nb_deco == 0 else 101
				nb_deco += 1
			_devant_v242(mi, prio)
	_devant_v242(vr_rayon, 105)
	_devant_v242(vr_point, 105)


func _devant_v242(mi: MeshInstance3D, prio: int) -> void:
	var m: StandardMaterial3D = mi.material_override as StandardMaterial3D
	if m == null:
		return
	m.no_depth_test = true
	# (dans la passe des transparents, où l'ordre de dessin suit la priorité ; à 1,0 d'opacité, rien ne change)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.render_priority = prio
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("portee_libre", true)


## V199 : le panneau, devant la tête, à 1,8 m, à la hauteur des yeux (un peu plus bas), tourné vers elle.
func _poser_panneau() -> void:
	if vr_panel == null or xr_camera == null or not xr_camera.is_inside_tree():
		return
	var tete: Vector3 = xr_camera.global_position
	var f: Vector3 = -xr_camera.global_basis.z
	f.y = 0.0
	f = f.normalized() if f.length() > 0.05 else Vector3.FORWARD
	var at: Vector3 = tete + f * 1.8 + Vector3.DOWN * 0.12
	vr_panel.global_position = at
	vr_panel.look_at(at + f, Vector3.UP)
	_hors_vue = 0.0


## V199 : le rayon de la manette droite (pose « aim ») sur le panneau : la ligne visée, ou -1.
func _viser() -> int:
	var c: Node3D = visee if visee != null else right_hand
	if c == null or vr_panel == null or not vr_panel.visible:
		vr_rayon.visible = false
		vr_point.visible = false
		return -1
	var o: Vector3 = c.global_position
	var d: Vector3 = -c.global_basis.z
	var plan_n: Vector3 = vr_panel.global_basis.z
	var plan_o: Vector3 = vr_panel.global_position
	var den: float = d.dot(plan_n)
	var longueur: float = 3.0
	var ligne: int = -1
	if absf(den) > 0.0001:
		var tt: float = (plan_o - o).dot(plan_n) / den
		if tt > 0.0 and tt < 6.0:
			var hit: Vector3 = o + d * tt
			var loc: Vector3 = vr_panel.to_local(hit)
			if absf(loc.x) < 0.95 and absf(loc.y) < 0.725:
				longueur = tt
				vr_point.global_position = hit + plan_n * 0.005
				var k: int = int(round((RANGEE_HAUT - loc.y) / rangee_h()))
				if k >= 0 and k < options.size() and absf(loc.x) < 0.9:
					ligne = k
	vr_point.visible = longueur < 3.0
	vr_rayon.visible = true
	var mid: Vector3 = o + d * longueur * 0.5
	var b := Basis(Quaternion(Vector3.UP, d.normalized()))
	vr_rayon.global_transform = Transform3D(b.scaled(Vector3(1.0, longueur, 1.0)), mid)
	return ligne


func _show_view(which: String) -> void:
	view = which
	selection = 0
	options.clear()
	if view == "home":
		if playing:
			options.append("Reprendre")
		if Saves.latest_slot() >= 0:
			options.append("Continuer")
		options.append("Nouvelle partie")
		if playing:
			options.append("Sauvegarder")
		# V176 : le héros coincé (pris dans un meuble, dans un recoin) repart d'une place libre
		if playing and get_parent() != null and get_parent().get("deblocage_v176") != null:
			options.append("Me débloquer")
		options.append_array(["Charger une partie", "Effacer une sauvegarde", "Paramètres"])
		# V121 : le mode testeur (F8 au clavier) s'ouvre aussi d'ici : à la manette et en réalité virtuelle
		if playing and get_parent() != null and get_parent().get("testeur_v78") != null:
			options.append("Mode testeur")
		options.append("Quitter")
	elif view == "load" or view == "new" or view == "save" or view == "delete":
		for i in range(1, 7):
			var data: Dictionary = Saves.read_slot(i)
			var info: String = "vide"
			if not data.is_empty():
				info = "%s  •  %s  •  %d min" % [str(data.get("zone", "Les Mondes de Travers")), str(data.get("saved_at", "date inconnue")), int(float(data.get("play_seconds", 0.0)) / 60.0)]
			options.append("Partie %d : %s" % [i, info])
		options.append("Retour")
	elif view == "public":
		options.append_array(PUBLIC_CHOIX)
		options.append("Retour")
		selection = 1 if Public.averti() else 0
	elif view == "sensations":
		# V225 : juste après la version, les sensations (le mal de mer, au choix)
		options.append_array(Sensations.CHOIX)
		options.append("Retour")
		selection = Sensations.NIVEAUX.find(Sensations.niveau)
	elif view == "settings":
		# V235 : les Paramètres sont rangés par rubrique (ils faisaient une seule liste de 14 lignes)
		options.append_array(["Son", "Jeu", "Image et fluidité"])
		if xr_mode:
			options.append("Confort VR")
		options.append("Retour")
	elif view == "set_son":
		# V51 : volumes de la musique, des bruitages et des ambiances
		var mu: Node = _music()
		if mu != null:
			options = [mu.volume_label("musique"), mu.volume_label("bruitages"), mu.volume_label("ambiances")]
		options.append("Retour")
	elif view == "set_jeu":
		# V104 : la langue du jeu ; V111 : Tout public / Public averti ; V225 : les sensations
		options.append("Langue : " + Langue.nom(Langue.code))
		options.append(_version_option())
		options.append(Sensations.libelle())
		options.append("Retour")
	elif view == "set_image":
		# V126 : la luminosité (pour les lieux sombres : château, donjons, nuit)
		options.append(Lumi126.libelle())
		var flu: Variant = get_parent().get("fluidite_v199") if get_parent() != null else null
		if xr_mode and flu != null:
			options.append(str(flu.libelle()))
		# V232 : ce que le relief cache n'est pas dessiné (oui / non, pour comparer)
		var occ: Variant = get_parent().get("occlusion_v232") if get_parent() != null else null
		if occ != null:
			options.append(str(occ.libelle()))
		# V248 : les lampes à l'air libre s'effacent-elles de loin ? (allumées / éteintes, pour comparer)
		var por: Variant = get_parent().get("portee_v192") if get_parent() != null else null
		if por != null and por.has_method("libelle_lampes"):
			options.append(str(por.libelle_lampes()))
		options.append_array(["Graphismes : PC/VR automatiques", "Retour"])
	elif view == "set_vr":
		# V199 : la vue dans la peau du héros ou de dehors, la rotation ; V205 : debout ou assis ;
		# V201 : un voile sombre sur les bords de la vue pendant la chute libre
		var vue: Variant = get_parent().get("vue_v199") if get_parent() != null else null
		if vue != null:
			options.append(str(vue.libelle()))
			options.append(str(vue.libelle_rotation()))
		var pos205: Variant = get_parent().get("posture_v205") if get_parent() != null else null
		if pos205 != null:
			options.append(str(pos205.libelle()))
		var para: Variant = get_parent().get("parachute_v201") if get_parent() != null else null
		if para != null:
			options.append(str(para.libelle_confort()))
		options.append("Retour")
	_redraw()

## La hauteur d'une ligne du menu dans le casque : resserrée quand il y en a plus de RANGEES_PLEINES.
func rangee_h() -> float:
	return RANGEE_H * minf(1.0, float(RANGEES_PLEINES) / float(maxi(options.size(), 1)))


func _redraw() -> void:
	if not opened:
		return
	if xr_mode:
		vr_titre.text = "✦  LES MONDES DE TRAVERS  ✦"
		vr_text.text = Langue.t(titre_v235()) + ("   •   " + _version_v21() if view == "home" else "")
		# V199 : une ligne par choix, la barre dorée derrière le choix en cours
		var rh: float = rangee_h()
		for i in range(vr_rangees.size()):
			var r: Label3D = vr_rangees[i]
			r.visible = i < options.size()
			r.position.y = RANGEE_HAUT - rh * i
			r.pixel_size = 0.0013 * rh / RANGEE_H
			if i < options.size():
				r.text = ("➤  " if i == selection else "") + Langue.t(options[i])
				r.modulate = Color(1.0, 0.95, 0.8) if i == selection else Color(0.8, 0.88, 1.0)
		vr_surbrillance.visible = selection >= 0 and selection < options.size()
		vr_surbrillance.position.y = RANGEE_HAUT - rh * selection
		vr_surbrillance.scale.y = rh / RANGEE_H
	else:
		for n in list_box.get_children():
			n.queue_free()
		heading.text = {"home": "✦  LES MONDES DE TRAVERS  ✦", "new": "✦  NOUVELLE PARTIE  ✦", "load": "✦  CHARGER UNE PARTIE  ✦",
			"save": "✦  SAUVEGARDER  ✦", "delete": "✦  EFFACER UNE SAUVEGARDE  ✦", "settings": "✦  PARAMÈTRES  ✦", "set_son": "✦  PARAMÈTRES  ›  SON  ✦", "set_jeu": "✦  PARAMÈTRES  ›  JEU  ✦",
			"set_image": "✦  PARAMÈTRES  ›  IMAGE ET FLUIDITÉ  ✦", "set_vr": "✦  PARAMÈTRES  ›  CONFORT VR  ✦", "confirm": "✦  ÊTES-VOUS SÛR ?  ✦",
			"public": "✦  QUELLE VERSION ?  ✦", "sensations": "✦  QUELLES SENSATIONS ?  ✦"}.get(view, "✦  LES MONDES DE TRAVERS  ✦")
		frame.modulate.a = 0.84
		for i in range(options.size()):
			var choice: String = options[i]
			var button := Button.new()
			button.text = ("✧  " if view == "home" else "▸  ") + choice
			button.custom_minimum_size.y = 45
			button.add_theme_font_size_override("font_size", 17)
			var normal := StyleBoxFlat.new()
			normal.bg_color = Color(0.12, 0.25, 0.32)
			normal.border_color = Color(0.43, 0.47, 0.37)
			normal.set_border_width_all(1)
			normal.set_corner_radius_all(9)
			button.add_theme_stylebox_override("normal", normal)
			var hover := normal.duplicate() as StyleBoxFlat
			hover.bg_color = Color(0.24, 0.43, 0.43)
			hover.border_color = Color(0.99, 0.76, 0.32)
			button.add_theme_stylebox_override("hover", hover)
			button.add_theme_stylebox_override("focus", hover)
			button.pressed.connect(_activate.bind(i))
			list_box.add_child(button)
		if view in ["load", "save", "new", "delete"]:
			var footer := Label.new()
			footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			footer.text = "6 emplacements  •  F5 : sauvegarde rapide"
			footer.add_theme_color_override("font_color", Color(0.82, 0.79, 0.64))
			list_box.add_child(footer)
		if view == "public" or view == "sensations":
			var note_p := Label.new()
			note_p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			note_p.text = "Tu pourras changer d'avis dans les Paramètres."
			note_p.add_theme_color_override("font_color", Color(0.82, 0.79, 0.64))
			list_box.add_child(note_p)
		if view == "load" and playing:
			var warn := Label.new()
			warn.text = "Charger remplace la partie en cours : pense à sauvegarder avant."
			warn.add_theme_color_override("font_color", Color(1.0, 0.78, 0.45))
			list_box.add_child(warn)
		_fit_logo()
		if (view == "load" or view == "save") and playing:
			var note := Label.new()
			note.text = "La sauvegarde automatique est mise à jour régulièrement."
			list_box.add_child(note)

func _activate(index: int) -> void:
	if index < 0 or index >= options.size():
		return
	selection = index
	var action: String = options[index]
	if view == "home":
		match action:
			"Reprendre":
				_close()
				resume_requested.emit()
			"Continuer":
				var recent: int = Saves.latest_slot()
				if recent >= 0:
					_start_or_ask(recent, false)
			"Nouvelle partie":
				_show_view("new")
			"Sauvegarder":
				_show_view("save")
			"Charger une partie":
				_show_view("load")
			"Effacer une sauvegarde":
				_show_view("delete")
			"Paramètres":
				_show_view("settings")
			"Me débloquer":
				_close()
				resume_requested.emit()
				var mn176: Node = get_parent()
				if mn176 != null and mn176.get("deblocage_v176") != null:
					mn176.deblocage_v176.demande()
			"Mode testeur":
				_close()
				resume_requested.emit()
				var mn: Node = get_parent()
				get_tree().create_timer(0.2).timeout.connect(func():
					if mn != null and mn.get("testeur_v78") != null:
						mn.testeur_v78.open_menu())
			"Quitter":
				_ask_confirm("quit", 0)
	elif view == "settings":
		match action:
			"Son":
				_show_view("set_son")
			"Jeu":
				_show_view("set_jeu")
			"Image et fluidité":
				_show_view("set_image")
			"Confort VR":
				_show_view("set_vr")
			"Retour":
				_show_view("home")
	elif view.begins_with("set_"):
		var mu: Node = _music()
		var keys := ["musique", "bruitages", "ambiances"]
		if view == "set_son" and mu != null and index < 3:
			mu.cycle_volume(keys[index])
			_show_view(view)
			selection = index
			_redraw()
		elif action.begins_with("Langue : "):
			Langue.choisir(Langue.suivante())
			var keep: int = index
			_show_view(view)
			selection = keep
			_redraw()
		elif action.begins_with("Version : "):
			# V111 : Tout public <-> Public averti (les textes changent tout de suite)
			Public.choisir(Public.suivant())
			Langue.choisir(Langue.code, false)
			var keep2: int = index
			_show_view(view)
			selection = keep2
			_redraw()
		elif action.begins_with("Sensations : "):
			Sensations.choisir(Sensations.suivant())
			var keep225: int = index
			_show_view(view)
			selection = keep225
			_redraw()
		elif action.begins_with("Luminosité : "):
			Lumi126.suivante(get_parent())
			var keep3: int = index
			_show_view(view)
			selection = keep3
			_redraw()
		elif action.begins_with("Vue VR : "):
			var vue2: Variant = get_parent().get("vue_v199") if get_parent() != null else null
			if vue2 != null:
				vue2.basculer()
			var keep4: int = index
			_show_view(view)
			selection = keep4
			_redraw()
		elif action.begins_with("Lampes lointaines : "):
			var por2: Variant = get_parent().get("portee_v192") if get_parent() != null else null
			if por2 != null:
				por2.basculer_lampes()
			var keep248: int = index
			_show_view(view)
			selection = keep248
			_redraw()
		elif action.begins_with("Relief qui cache : "):
			var occ2: Variant = get_parent().get("occlusion_v232") if get_parent() != null else null
			if occ2 != null:
				occ2.basculer()
			var keep232: int = index
			_show_view(view)
			selection = keep232
			_redraw()
		elif action.begins_with("Fluidité VR : "):
			var flu2: Variant = get_parent().get("fluidite_v199") if get_parent() != null else null
			if flu2 != null:
				flu2.basculer()
			var keep7: int = index
			_show_view(view)
			selection = keep7
			_redraw()
		elif action.begins_with("Posture VR : "):
			var pos205b: Variant = get_parent().get("posture_v205") if get_parent() != null else null
			if pos205b != null:
				pos205b.basculer()
			var keep205: int = index
			_show_view(view)
			selection = keep205
			_redraw()
		elif action.begins_with("Confort de chute : "):
			var para2: Variant = get_parent().get("parachute_v201") if get_parent() != null else null
			if para2 != null:
				para2.basculer_confort()
			var keep5: int = index
			_show_view(view)
			selection = keep5
			_redraw()
		elif action.begins_with("Rotation VR : "):
			var vue3: Variant = get_parent().get("vue_v199") if get_parent() != null else null
			if vue3 != null:
				vue3.basculer_rotation()
			var keep6: int = index
			_show_view(view)
			selection = keep6
			_redraw()
		elif action == "Retour":
			var rub235: int = ["set_son", "set_jeu", "set_image", "set_vr"].find(view)
			_show_view("settings")
			selection = clampi(rub235, 0, options.size() - 1)
			_redraw()
	elif view == "public":
		if index >= PUBLIC_CHOIX.size():
			_apres_public = []
			_show_view("home")
			return
		Public.choisir("averti" if index == 1 else "tout")
		Langue.choisir(Langue.code, false)
		# V225 : puis les sensations (pour une nouvelle partie, ou tant qu'on ne les a jamais choisies)
		if _apres_public.size() == 2 and (bool(_apres_public[1]) or not Sensations.choisi):
			_show_view("sensations")
			return
		var todo: Array = _apres_public
		_apres_public = []
		if todo.size() == 2:
			_load_or_create(int(todo[0]), bool(todo[1]))
		else:
			_show_view("home")
	elif view == "sensations":
		if index >= Sensations.CHOIX.size():
			_show_view("public")
			return
		Sensations.choisir(Sensations.NIVEAUX[index])
		var todo225: Array = _apres_public
		_apres_public = []
		if todo225.size() == 2:
			_load_or_create(int(todo225[0]), bool(todo225[1]))
		else:
			_show_view("home")
	elif view == "confirm":
		var what: String = str(_confirm[0]) if not _confirm.is_empty() else ""
		var slot: int = int(_confirm[1]) if not _confirm.is_empty() else 0
		_confirm = []
		if index != 0:
			_show_view("home")
			return
		match what:
			"new":
				_start_or_ask(slot, true)
			"delete":
				delete_requested.emit(slot)
				_show_view("delete")
			"save":
				active_slot = slot
				save_requested.emit(active_slot)
				_show_view("home")
			"quit":
				get_tree().quit()
	elif index == 6:
		_show_view("home")
	elif view == "new":
		if not Saves.read_slot(index + 1).is_empty():
			_ask_confirm("new", index + 1)
		else:
			_start_or_ask(index + 1, true)
	elif view == "load":
		if not Saves.read_slot(index + 1).is_empty():
			_start_or_ask(index + 1, false)
	elif view == "delete":
		if not Saves.read_slot(index + 1).is_empty():
			_ask_confirm("delete", index + 1)
		else:
			_show_view("delete")
	elif view == "save":
		if index + 1 != active_slot and not Saves.read_slot(index + 1).is_empty():
			_ask_confirm("save", index + 1)
		else:
			active_slot = index + 1
			save_requested.emit(active_slot)
			_show_view("home")


## V74 : en 1280 × 720 avec six sauvegardes, le panneau dépassait de l'écran : le logo prend
## seulement la place qui reste (et disparaît s'il en reste trop peu).
func _fit_logo() -> void:
	if _logo == null or frame == null:
		return
	var vh: float = frame.get_viewport().get_visible_rect().size.y
	var labels: int = 0
	if view in ["load", "save", "new", "delete"]:
		labels += 1
	if view == "load" and playing:
		labels += 1
	if (view == "load" or view == "save") and playing:
		labels += 1
	var used: float = 48.0 + 2.0 * 24.0 + 40.0 + 22.0 + 3.0 * 13.0 + options.size() * 53.0 + labels * 30.0 + 24.0
	var h: float = clampf(vh - used, 0.0, 170.0)
	_logo.visible = h >= 60.0
	_logo.custom_minimum_size.y = h if _logo.visible else 0.0


## V72 : « Êtes-vous sûr ? » avant d'écraser une partie, de l'effacer ou de quitter.
func _ask_confirm(what: String, slot: int) -> void:
	_confirm = [what, slot]
	view = "confirm"
	selection = 1
	options.clear()
	match what:
		"new":
			options.append("Oui, recommencer la partie %d" % slot)
		"delete":
			options.append("Oui, effacer la partie %d" % slot)
		"save":
			options.append("Oui, écraser la partie %d" % slot)
		"quit":
			options.append("Oui, quitter le jeu")
	options.append("Non, revenir")
	_redraw()

## V111 : une nouvelle partie commence toujours par le choix de la version ; une partie
## sauvegardée aussi, tant que le joueur n'a jamais choisi.
func _start_or_ask(slot: int, new_game: bool) -> void:
	if new_game or not Public.choisi:
		_apres_public = [slot, new_game]
		_show_view("public")
		return
	_load_or_create(slot, new_game)


func _version_option() -> String:
	if not Public.choisi:
		return "Version : pas encore choisie"
	return "Version : " + Public.nom(Public.mode)


func _music() -> Node:
	var p: Node = get_parent()
	return p.get("music_v51") if p != null else null


func _load_or_create(slot: int, new_game: bool) -> void:
	active_slot = slot
	playing = true
	start_slot.emit(slot, new_game)
	_close()

func _close() -> void:
	opened = false
	if xr_mode:
		vr_panel.visible = false
		vr_rayon.visible = false
		vr_point.visible = false
	else:
		frame.visible = false

## V235 : une seconde pression sur le bouton menu referme le menu et reprend la partie.
func fermer_v235() -> void:
	if not opened or not playing:
		return
	_confirm = []
	_apres_public = []
	_close()
	resume_requested.emit()


## Le titre de la page en cours (sous le nom du jeu).
func titre_v235() -> String:
	return {"home": "Un horizon, mille histoires", "new": "Nouvelle partie", "load": "Charger une partie", "save": "Sauvegarder",
		"delete": "Effacer une sauvegarde", "settings": "Paramètres", "set_son": "Paramètres  ›  Son", "set_jeu": "Paramètres  ›  Jeu",
		"set_image": "Paramètres  ›  Image et fluidité", "set_vr": "Paramètres  ›  Confort VR", "confirm": "Êtes-vous sûr ?",
		"public": "Quelle version du jeu ?", "sensations": "Quelles sensations ?"}.get(view, "")


func open_menu() -> void:
	opened = true
	if xr_mode:
		vr_panel.visible = true
		_poser_panneau()
	else:
		frame.visible = true
	_show_view("home")

func _process(delta: float) -> void:
	if opened and not xr_mode and frame != null:
		frame.modulate.a = move_toward(frame.modulate.a, 1.0, delta * 2.3)
		menu_glow_time += delta
		if heading != null:
			heading.modulate.a = 0.91 + 0.09 * sin(menu_glow_time * 1.45)
	if playing and not opened:
		seconds += delta
	if not opened or not xr_mode or right_hand == null:
		return
	# V199 : au lancement, le casque met un instant à donner la position de la tête : on pose le
	# panneau dès qu'elle est là ; puis, si on le perd de vue plus d'une seconde, il revient devant soi
	if not _pose_ok and xr_camera.position.y > 0.3:
		_pose_ok = true
		_poser_panneau()
	var vers: Vector3 = vr_panel.global_position - xr_camera.global_position
	var regard: Vector3 = -xr_camera.global_basis.z
	vers.y = 0.0
	regard.y = 0.0
	if vers.length() > 0.1 and regard.length() > 0.1 and vers.normalized().dot(regard.normalized()) < 0.5:
		_hors_vue += delta
		if _hors_vue > 1.2:
			_poser_panneau()
	else:
		_hors_vue = 0.0
	var vise: int = _viser()
	if vise >= 0 and vise != selection:
		selection = vise
		_redraw()
	_vise = vise
	var stick: Vector2 = right_hand.get_vector2("primary")
	if absf(stick.y) < 0.25:
		neutral = true
	elif neutral and absf(stick.y) > 0.65:
		# V72 : le joystick vers le haut remonte dans la liste (comme le dialogue et le carnet)
		selection = posmod(selection + (1 if stick.y < 0.0 else -1), options.size())
		neutral = false
		_redraw()
	var pressed: bool = right_hand.get_float("trigger") > 0.65
	if pressed and trigger_ready:
		trigger_ready = false
		_activate(selection)
	elif not pressed:
		trigger_ready = true


func _version_v21() -> String:
	var parts: PackedStringArray = str(ProjectSettings.get_setting("application/config/name", "")).split(" ")
	return parts[parts.size() - 1] if parts.size() > 0 else ""
