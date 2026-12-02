extends Node3D
## V31 : fenêtre de dialogue, la même pour tous les personnages.
## PC : panneau en bas d'écran, texte qui s'écrit, choix à la souris ou aux touches 1 à 9 (et 0),
## Espace / E pour finir d'afficher le texte, Échap pour prendre congé.
## VR : panneau flottant près du personnage, stick droit pour choisir, gâchette pour répondre,
## bouton B pour prendre congé.

signal chosen(id: String)

const TYPE_SPEED: float = 45.0          # lettres par seconde
## V77 : la réponse reste affichée tant que le joueur ne l'a pas validée : on lit à son rythme.
## Les choix n'apparaissent qu'après « ▸ Continuer » (E, Espace, Entrée, clic, A, gâchette).
const LIRE := "__lire"
const READ_DELAY: float = 0.45          # après la fin du texte, avant d'accepter une touche

var opened: bool = false
var xr_mode: bool = false
var choices: Array = []
var selection: int = 0
var _layer: CanvasLayer
var _name: Label
var _mood: Label
var _text: Label
var _box: GridContainer
var _buttons: Array = []
var _typing: float = 0.0
var _gate: bool = false                 # V77 : on attend « Continuer » avant de montrer les choix
var _shown_t: float = 0.0               # V77 : depuis quand le texte est entièrement affiché
var _vr_panel: Node3D
var _vr_text: Label3D
var _vr_back: MeshInstance3D            # V65 : le fond grandit avec le texte (histoires, anecdotes)
var _vr_neutral: bool = true
# V199 : en VR, une ligne par réponse, et le rayon de la manette droite pour choisir (comme le menu)
const VR_LIGNE := 0.0445                # hauteur d'une ligne de texte (m)
const VR_CAR := 52                      # lettres par ligne, environ
var _vr_choix: Array = []               # Label3D, une par réponse affichée
var _vr_y: Array = []                   # [haut, bas] de chaque réponse, dans le panneau
var _vr_aide: Label3D
var _vr_barre: MeshInstance3D           # la barre dorée derrière la réponse visée
var vr_rayon: MeshInstance3D
var vr_point: MeshInstance3D
var _vr_trigger_ready: bool = false
var _vr_b_ready: bool = false
## V235 : un panneau sans habitant en face (le mode testeur) est posé une fois, puis il reste là : il
## suivait le regard à chaque page et glissait vers la gauche.
var _vr_libre_v235: bool = false
var _npc: Node3D
var _portrait_vp: SubViewport           # V53 : portrait du personnage (PC)
var _portrait_cam: Camera3D
const COL_W: int = 736
## V107 : le mot d'humeur dans la langue du joueur (la couleur se choisit sur le mot français)
const Langue = preload("res://scripts/langue_v104.gd")


func setup(use_xr: bool) -> void:
	xr_mode = use_xr
	if xr_mode:
		_build_vr()
	else:
		_build_pc()


func _style(bg: Color, border: Color, radius: int, width: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(10)
	return s


func _build_pc() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 10
	_layer.visible = false
	add_child(_layer)
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	panel.offset_left = -470
	panel.offset_right = 470
	# V53 : la fenêtre prend la hauteur de son contenu (plus de grand vide sous le texte).
	panel.offset_top = -60
	panel.offset_bottom = -24
	# V33 : avec beaucoup de choix (boutique), le panneau grandit vers le haut.
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var ps := _style(Color(0.025, 0.08, 0.12, 0.93), Color(0.98, 0.76, 0.32), 16, 2)
	ps.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel", ps)
	_layer.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	panel.add_child(row)
	# V53 : portrait vivant du personnage (une petite caméra filme son visage).
	var frame := PanelContainer.new()
	var fs := _style(Color(0.0, 0.0, 0.0, 0.0), Color(0.98, 0.76, 0.32), 12, 2)
	fs.set_content_margin_all(3)
	frame.add_theme_stylebox_override("panel", fs)
	frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(frame)
	var svc := SubViewportContainer.new()
	svc.stretch = true
	svc.custom_minimum_size = Vector2(148, 148)
	frame.add_child(svc)
	_portrait_vp = SubViewport.new()
	_portrait_vp.size = Vector2i(148, 148)
	_portrait_vp.msaa_3d = Viewport.MSAA_4X
	_portrait_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	svc.add_child(_portrait_vp)
	_portrait_cam = Camera3D.new()
	_portrait_cam.fov = 32.0
	_portrait_cam.near = 0.05
	_portrait_cam.far = 60.0
	_portrait_vp.add_child(_portrait_cam)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	row.add_child(col)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 14)
	col.add_child(head)
	_name = Label.new()
	_name.add_theme_font_size_override("font_size", 22)
	_name.add_theme_color_override("font_color", Color(1.0, 0.82, 0.47))
	head.add_child(_name)
	_mood = Label.new()
	_mood.add_theme_font_size_override("font_size", 15)
	_mood.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(_mood)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(COL_W, 0)
	_text.add_theme_font_size_override("font_size", 18)
	_text.add_theme_color_override("font_color", Color(0.94, 0.95, 0.92))
	col.add_child(_text)
	_box = GridContainer.new()
	_box.columns = 1
	_box.add_theme_constant_override("h_separation", 8)
	_box.add_theme_constant_override("v_separation", 4)
	col.add_child(_box)


func _build_vr() -> void:
	_vr_panel = Node3D.new()
	_vr_panel.name = "Dialogue_VR"
	_vr_panel.visible = false
	add_child(_vr_panel)
	var back := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(1.0, 0.72)
	back.mesh = q
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.025, 0.08, 0.12, 0.9)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	q.material = m
	_vr_panel.add_child(back)
	_vr_back = back
	_vr_text = Label3D.new()
	_vr_text.font_size = 32
	_vr_text.pixel_size = 0.0011
	_vr_text.width = 860
	_vr_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_vr_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_vr_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_vr_text.offset = Vector2(-430, 300)
	_vr_text.position = Vector3(0, 0, 0.005)
	_vr_text.no_depth_test = true
	_vr_panel.add_child(_vr_text)
	# V199 : la barre dorée, les réponses, l'aide, le rayon
	_vr_barre = MeshInstance3D.new()
	var qb := QuadMesh.new()
	qb.size = Vector2(0.97, 0.05)
	var mb := StandardMaterial3D.new()
	mb.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mb.albedo_color = Color(0.85, 0.66, 0.25, 0.4)
	mb.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qb.material = mb
	_vr_barre.mesh = qb
	_vr_barre.visible = false
	_vr_panel.add_child(_vr_barre)
	_vr_aide = _label_vr()
	_vr_aide.modulate = Color(0.7, 0.8, 0.88)
	_vr_aide.text = "Visez avec la manette droite, gâchette : répondre   |   Stick droit : choisir   |   B : partir"
	_vr_aide.font_size = 24
	var mr := StandardMaterial3D.new()
	mr.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mr.albedo_color = Color(0.75, 0.92, 1.0, 0.55)
	mr.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vr_rayon = MeshInstance3D.new()
	vr_rayon.name = "Rayon_dialogue_v199"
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
	vr_point.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	vr_point.top_level = true
	vr_point.visible = false
	add_child(vr_point)


func _label_vr() -> Label3D:
	var l := Label3D.new()
	l.font_size = 32
	l.pixel_size = 0.0011
	l.width = 860
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l.offset = Vector2(-430, 0)
	l.no_depth_test = true
	l.render_priority = 2
	_vr_panel.add_child(l)
	return l


func _lignes(t: String) -> int:
	var n: int = 0
	for l in t.split("\n"):
		n += maxi(1, int(ceil(float(l.length()) / float(VR_CAR))))
	return n


func open(npc: Node3D) -> void:
	_npc = npc
	opened = true
	_vr_libre_v235 = false
	_vr_trigger_ready = false
	_vr_b_ready = false
	if _layer != null:
		_layer.visible = true
		_portrait_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		_aim_portrait()
	if _vr_panel != null:
		_vr_panel.visible = true


func close() -> void:
	opened = false
	if _layer != null:
		_layer.visible = false
		_portrait_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if _vr_panel != null:
		_vr_panel.visible = false
		vr_rayon.visible = false
		vr_point.visible = false


func _mood_color(word: String) -> Color:
	if word.begins_with("rayonnant") or word.begins_with("de bonne"):
		return Color(0.55, 0.95, 0.55)
	if word.begins_with("bougon"):
		return Color(1.0, 0.65, 0.35)
	if word.begins_with("furieux"):
		return Color(1.0, 0.4, 0.35)
	return Color(0.75, 0.85, 0.95)


## Affiche une réplique et ses choix (liste de {id, label}).
## V235 : « direct » : les réponses tout de suite, sans « Continuer » (les menus du mode testeur).
func show_line(who: String, mood_word: String, text: String, new_choices: Array, direct: bool = false) -> void:
	# V77 : plusieurs réponses possibles après un vrai texte : on valide d'abord la lecture
	choices = new_choices
	_gate = not direct and new_choices.size() > 1 and text.strip_edges().length() > 24
	selection = 0
	_shown_t = 0.0
	if _layer != null:
		_name.text = who
		_mood.text = "— " + Langue.t(mood_word)
		_mood.add_theme_color_override("font_color", _mood_color(mood_word))
		_text.text = text
		_text.visible_characters = 0
		_typing = 0.0
	_build_buttons()
	if _vr_panel != null:
		_vr_text.set_meta("entete", who + "  — " + Langue.t(mood_word))
		_vr_text.set_meta("texte", text)
		_refresh_vr()
		_place_vr()


func _build_buttons() -> void:
	if _layer != null:
		for b in _buttons:
			b.queue_free()
		_buttons.clear()
		# V33 : au-delà de 5 choix, deux colonnes.
		var shown: Array = _shown_choices()
		_box.columns = 2 if shown.size() > 5 else 1
		for i in range(shown.size()):
			var b := Button.new()
			b.text = "%d.  %s" % [(i + 1) % 10, shown[i]["label"]]
			b.custom_minimum_size = Vector2(COL_W / 2 - 4 if _box.columns == 2 else COL_W, 0)
			# V126 : un choix long revient à la ligne au lieu d'être coupé (« En bois de cag… »)
			b.clip_text = false
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.focus_mode = Control.FOCUS_NONE
			b.add_theme_font_size_override("font_size", 16)
			b.add_theme_stylebox_override("normal", _style(Color(0.06, 0.16, 0.22, 0.9), Color(0.3, 0.42, 0.52), 8, 1))
			b.add_theme_stylebox_override("hover", _style(Color(0.1, 0.24, 0.32, 0.95), Color(1.0, 0.85, 0.45), 8, 2))
			b.pressed.connect(_pick.bind(i))
			b.visible = _text.visible_characters == -1
			_box.add_child(b)
			_buttons.append(b)


func _shown_choices() -> Array:
	return [{"id": LIRE, "label": "▸ Continuer"}] if _gate else choices


func _pick(i: int) -> void:
	if _gate:
		# la lecture est validée : les vraies réponses apparaissent (le texte reste)
		_gate = false
		selection = 0
		_shown_t = 0.0
		_build_buttons()
		if _vr_panel != null:
			_refresh_vr()
		return
	if i < 0 or i >= choices.size():
		return
	chosen.emit(str(choices[i]["id"]))


## V53 : la caméra du portrait se place face au visage du personnage.
func _aim_portrait() -> void:
	if _npc == null or _portrait_cam == null or not is_instance_valid(_npc):
		return
	var model: Node3D = _npc.get("model")
	var k: float = model.scale.y if model != null else 0.7
	var face: Vector3 = _npc.global_position + Vector3.UP * (1.42 * k)
	# V64 : les habitants ont leur vraie taille : on vise leurs yeux
	if _npc.has_method("face_height"):
		face = _npc.global_position + Vector3.UP * float(_npc.call("face_height"))
	if model == null and _npc.get("hit_height") != null:
		face = _npc.global_position + Vector3.UP * (float(_npc.get("hit_height")) * 0.8)
	# le personnage se tourne vers le joueur pendant la conversation : on filme de ce côté
	var cam: Camera3D = get_viewport().get_camera_3d()
	var fwd: Vector3 = (cam.global_position - _npc.global_position) if cam != null else _npc.global_basis.z
	# V84 : les habitants des maisons (figurants) : on filme leur visage, là où ils regardent
	# (assis dans leur bain, ou tournés vers le héros qui n'est pas forcément devant la caméra)
	var fig: Node = _npc.get_node_or_null("Figurant_v81")
	if fig != null and not bool(fig.get("_lying")):
		fwd = _npc.global_basis.z
	elif _npc.has_method("freeze"):
		fwd = _npc.global_basis.z         # V88 : un petit Moaï regarde celui qui lui parle
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length() > 0.01 else Vector3.BACK
	var side: Vector3 = fwd.cross(Vector3.UP).normalized()
	_portrait_cam.global_position = face + fwd * (1.05 * k) + side * (0.18 * k) + Vector3.UP * (0.04 * k)
	_portrait_cam.look_at(face, Vector3.UP)


func _process(delta: float) -> void:
	if opened and _vr_panel != null:
		_viser_vr()
	if not opened or _layer == null:
		return
	_aim_portrait()
	if _text.visible_characters >= 0 and _text.visible_characters < _text.get_total_character_count():
		_typing += delta * TYPE_SPEED
		_text.visible_characters = int(_typing)
	else:
		_text.visible_characters = -1
		_shown_t += delta
		for b in _buttons:
			b.visible = true


func _unhandled_input(event: InputEvent) -> void:
	if not opened or _layer == null:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k: int = event.keycode
		if k == KEY_SPACE or k == KEY_E or k == KEY_ENTER:
			if _text.visible_characters != -1:
				_text.visible_characters = -1
			elif (choices.size() == 1 or _gate) and _shown_t >= READ_DELAY:
				_pick(0)
			get_viewport().set_input_as_handled()
		elif digit_index(event) >= 0:
			# Pas besoin d'attendre la fin du texte pour répondre (0 = dixième choix) ; V77 : sauf
			# pendant « Continuer » : la touche affiche alors seulement les réponses.
			_text.visible_characters = -1
			_pick(digit_index(event))
			get_viewport().set_input_as_handled()
		elif k == KEY_ESCAPE:
			chosen.emit("au_revoir" if _has_choice("au_revoir") else "fermer")
			get_viewport().set_input_as_handled()


## V80 : le numéro de réponse d'une touche (0 pour « 1 », … 9 pour « 0 »), -1 sinon. Sur un clavier
## AZERTY, la rangée du haut donne « & é " ' ( … » sans Maj : on lit donc aussi la touche physique,
## et le pavé numérique.
static func digit_index(event: InputEventKey) -> int:
	for k in [event.keycode, event.physical_keycode]:
		if k >= KEY_1 and k <= KEY_9:
			return k - KEY_1
		if k == KEY_0:
			return 9
		if k >= KEY_KP_1 and k <= KEY_KP_9:
			return k - KEY_KP_1
		if k == KEY_KP_0:
			return 9
	return -1


func _has_choice(id: String) -> bool:
	for c in choices:
		if str(c["id"]) == id:
			return true
	return false


# =================================================================== VR

func _place_vr() -> void:
	var main: Node = get_parent()
	if _npc == null or main == null or main.get("xr_camera") == null:
		return
	var head: Vector3 = main.xr_camera.global_position
	var to_head: Vector3 = head - _npc.global_position
	to_head.y = 0.0
	if to_head.length() < 1.2:
		# V199 : pas d'habitant en face (le mode testeur, un panneau) : le texte se pose devant soi
		var regard: Vector3 = -main.xr_camera.global_basis.z
		regard.y = 0.0
		regard = regard.normalized() if regard.length() > 0.01 else Vector3.FORWARD
		# V235 : déjà posé, encore à portée et pas dans le dos : il ne bouge plus d'une page à l'autre
		var vers235: Vector3 = _vr_panel.global_position - head
		vers235.y = 0.0
		if _vr_libre_v235 and vers235.length() < 2.4 and vers235.length() > 0.3 and vers235.normalized().dot(regard) > 0.0:
			return
		_vr_libre_v235 = true
		_vr_panel.global_position = head + regard * 1.3 + Vector3.DOWN * 0.15
		_vr_panel.look_at(head, Vector3.UP)
		_vr_panel.rotate_object_local(Vector3.UP, PI)
		return
	to_head = to_head.normalized() if to_head.length() > 0.01 else Vector3.FORWARD
	var side: Vector3 = to_head.cross(Vector3.UP).normalized()
	_vr_panel.global_position = _npc.global_position + to_head * 0.9 + side * 0.75 + Vector3.UP * 1.45
	_vr_panel.look_at(head, Vector3.UP)
	_vr_panel.rotate_object_local(Vector3.UP, PI)


func _refresh_vr() -> void:
	var tete: String = str(_vr_text.get_meta("entete", "")) + "\n\n" + str(_vr_text.get_meta("texte", ""))
	_vr_text.text = tete
	var y: float = 0.33 - (_lignes(tete) + 1) * VR_LIGNE
	var shown: Array = _shown_choices()
	while _vr_choix.size() < shown.size():
		_vr_choix.append(_label_vr())
	_vr_y.clear()
	for i in range(_vr_choix.size()):
		var l: Label3D = _vr_choix[i]
		l.visible = i < shown.size()
		if not l.visible:
			continue
		l.text = "%d.  %s" % [(i + 1) % 10, str(shown[i]["label"])]
		l.position = Vector3(0, y, 0.006)
		var h: float = _lignes(l.text) * VR_LIGNE
		_vr_y.append([y + 0.006, y - h - 0.006])
		y -= h + 0.012
	_vr_aide.position = Vector3(0, y - 0.02, 0.006)
	y -= 0.02 + 2 * VR_LIGNE * 0.75
	_barre()
	# le fond suit le texte et les réponses
	if _vr_back != null and _vr_back.mesh is QuadMesh:
		var h2: float = maxf(0.72, 0.36 - y + 0.03)
		(_vr_back.mesh as QuadMesh).size = Vector2(1.0, h2)
		_vr_back.position.y = 0.36 - h2 * 0.5


func _barre() -> void:
	if _vr_barre == null:
		return
	_vr_barre.visible = selection >= 0 and selection < _vr_y.size()
	if not _vr_barre.visible:
		return
	var hb: Array = _vr_y[selection]
	var haut: float = float(hb[0])
	var bas: float = float(hb[1])
	(_vr_barre.mesh as QuadMesh).size = Vector2(0.97, haut - bas)
	_vr_barre.position = Vector3(0, (haut + bas) * 0.5, 0.003)


## Le rayon de la manette droite (pose « aim ») : la réponse visée devient le choix en cours.
func _viser_vr() -> void:
	var main: Node = get_parent()
	var c: Node3D = null
	if main != null:
		c = main.get("visee_droite_v199")
		if c == null:
			c = main.get("right_hand")
	if c == null or not _vr_panel.visible:
		vr_rayon.visible = false
		vr_point.visible = false
		return
	var o: Vector3 = c.global_position
	var d: Vector3 = -c.global_basis.z
	var plan_n: Vector3 = _vr_panel.global_basis.z
	var den: float = d.dot(plan_n)
	var longueur: float = 3.0
	if absf(den) > 0.0001:
		var tt: float = (_vr_panel.global_position - o).dot(plan_n) / den
		if tt > 0.0 and tt < 6.0:
			var hit: Vector3 = o + d * tt
			var loc: Vector3 = _vr_panel.to_local(hit)
			var hb: Vector2 = (_vr_back.mesh as QuadMesh).size if _vr_back != null else Vector2(1, 1)
			if absf(loc.x) < 0.5 and loc.y < 0.37 and loc.y > 0.36 - hb.y - 0.01:
				longueur = tt
				vr_point.global_position = hit + plan_n * 0.008
				for i in range(_vr_y.size()):
					if loc.y <= float(_vr_y[i][0]) and loc.y > float(_vr_y[i][1]) - 0.006 and i != selection:
						selection = i
						_barre()
	vr_point.visible = longueur < 3.0
	vr_rayon.visible = true
	var mid: Vector3 = o + d * longueur * 0.5
	var b := Basis(Quaternion(Vector3.UP, d.normalized()))
	vr_rayon.global_transform = Transform3D(b.scaled(Vector3(1.0, longueur, 1.0)), mid)


func vr_tick(stick_y: float, trigger: float, b_button: bool) -> void:
	if not opened or _vr_panel == null:
		return
	if absf(stick_y) < 0.3:
		_vr_neutral = true
	elif _vr_neutral and not choices.is_empty():
		selection = wrapi(selection + (1 if stick_y < 0.0 else -1), 0, _shown_choices().size())
		_vr_neutral = false
		_barre()
	var pressed: bool = trigger > 0.7
	if pressed and _vr_trigger_ready and not choices.is_empty():
		_pick(selection)
	_vr_trigger_ready = not pressed
	if b_button and _vr_b_ready:
		chosen.emit("au_revoir" if _has_choice("au_revoir") else "fermer")
	_vr_b_ready = not b_button
