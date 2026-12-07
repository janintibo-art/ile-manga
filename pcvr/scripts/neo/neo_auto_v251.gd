extends Node3D
## V251 : les Néo-Auto, les voitures flottantes en libre-service de Néopolis. Des stations (une borne, trois
## places marquées au sol) dans la ville et sur les quais ; on prend une voiture (« E : prendre la
## Néo-Auto »), on la conduit (comme le Bourlingueur d'Ysmara : Z, S, Q, D, Maj pour filer sur le tour de
## ville ; au casque : le stick gauche, la gâchette droite, A pour descendre), on la laisse où l'on veut
## (« E : descendre ») : quand on s'en est éloigné, elle rentre seule à sa station. C'est la ville qui
## l'offre.
## Elle flotte au ras du sol (son coussin d'air la balance un peu, elle penche dans les virages, elle pique
## du nez au freinage). Elle va vite sur la chaussée, au pas sur les trottoirs et les places ; elle ne
## quitte pas la dalle de la ville (pas sur l'eau). Son champ de sécurité freine tout seul devant un
## piéton ; un mur, un pilier, une autre voiture l'arrêtent (un petit choc).
## La circulation (circulation_v251) la voit : les voitures s'arrêtent derrière elle.

const V = preload("res://scripts/neo/voitures_v251.gd")
const IleScript = preload("res://scripts/ile_neo_v94.gd")
const LOURD_V240 := preload("res://scripts/lourd_v240.gd")

## Les stations (repère île) : leur nom, le milieu, l'orientation des places (0 : le nez vers le nord, -z ;
## PI/2 : vers l'ouest), la borne (de quel côté)
## (V251 : places choisies par l'essai : les trois places libres, la voie libre jusqu'à la chaussée, le nez vers elle)
const STATIONS := [
	{"nom": "Néo-Auto — le Quai", "c": Vector2(17.5, -194.0), "a": PI},
	{"nom": "Néo-Auto — la Place", "c": Vector2(-25.0, -48.0), "a": 0.0},
	{"nom": "Néo-Auto — les Ruelles", "c": Vector2(-194.0, 17.0), "a": -PI * 0.5},
	{"nom": "Néo-Auto — le Quai Sud", "c": Vector2(34.5, 194.0), "a": 0.0},
	{"nom": "Néo-Auto — le Quai Est", "c": Vector2(191.0, -135.5), "a": PI * 0.5},
]
const ECART := 3.1                   # entre deux places
const V_MAX := 19.0                  # m/s (68 km/h), sur la chaussée
const V_TURBO := 26.0                # Maj, ou la gâchette droite au casque (94 km/h)
const V_LENT := 3.0                  # sur un trottoir, une place
const V_ARRIERE := 5.0
const ACCEL := 5.0
const ACCEL_TURBO := 7.5
const FREIN := 9.0
const BRAQUAGE := 1.35               # rad/s, à vitesse de manœuvre
const SIEGE := Vector3(-0.38, V.HOVER + 0.5, 0.22)       # le conducteur (à gauche), dans le repère de la voiture
const YEUX_SIEGE := 0.72             # les yeux au-dessus du siège (comme le Bourlingueur, V242)

var main: Node
var N: Node3D
var places: Array = []               # {station, xf (au sol), garee (la voiture est là), noeud, corps}
var auto: MeshInstance3D             # la voiture qu'on conduit (ou qu'on vient de laisser)
var auto_place: int = -1             # sa place, à sa station
var auto_corps: StaticBody3D
var conduit: bool = false
var cap: float = 0.0                 # 0 : le nez vers -z
var vitesse: float = 0.0
var gaz: float = 0.0
var volant: float = 0.0
var turbo: bool = false
var bloque: String = ""
var parcouru: float = 0.0
var prises: int = 0                  # (essais) combien de fois on en a pris une
var rentrees: int = 0                # combien sont rentrées seules
var chocs: int = 0
var freinages_pietons: int = 0
var heurte_quoi: String = ""         # (essais) ce que la voiture a heurté en dernier
var _abandon_t: float = 0.0
var _penche: Basis = Basis.IDENTITY
var _roulis: float = 0.0
var _tangage: float = 0.0
var _cap_vue: float = 0.0
var _cam_avant: float = 1.0
var _cam_y0: float = 0.0
var _a_vr: bool = true
var _dit_t: float = 0.0
var _choc_t: float = 0.0
var _mats_dedans: Dictionary = {}
var _son: AudioStreamPlayer3D
var _phares: SpotLight3D
var _dit_champ: bool = false


func setup(main_node: Node, neo: Node3D) -> void:
	main = main_node
	N = neo
	name = "Neo_auto_v251"
	var b = load("res://scripts/neo_kit_v94.gd").Batch.new()
	for si in range(STATIONS.size()):
		var st: Dictionary = STATIONS[si]
		var c: Vector2 = st["c"]
		var a: float = st["a"]
		var bs := Basis(Vector3.UP, a)
		var g: Vector3 = N._ground(c.x, c.y)
		for k in range(3):
			var off: Vector3 = bs * Vector3((k - 1) * ECART, 0.0, 0.0)
			var xf := Transform3D(bs, g + off)
			var pl := {"station": si, "xf": xf, "garee": true}
			places.append(pl)
			_poser_garee(pl)
			# le marquage au sol : un cadre cyan, le logo
			for s in [-1.0, 1.0]:
				b.box("neon_cyan", Transform3D(bs, g + off + bs * Vector3(s * ECART * 0.5, 0.012, 0.0)), Vector3(0.08, 0.02, 5.4))
			b.box("neon_cyan", Transform3D(bs, g + off + bs * Vector3(0.0, 0.012, -2.7)), Vector3(ECART, 0.02, 0.08))
		# la borne : un fût, son écran, le lanternon
		var bp: Vector3 = g + bs * Vector3(ECART * 1.5 + 0.9, 0.0, -1.8)
		b.cyl_at("metal_noir", bp, 0.22, 0.2, 1.25, 14)
		b.box("neon_cyan", Transform3D(bs, bp + Vector3.UP * 1.05 + bs * Vector3(0, 0, -0.19)), Vector3(0.32, 0.4, 0.02))
		b.cyl_at("neon_cyan", bp + Vector3.UP * 1.3, 0.24, 0.24, 0.08, 14)
		b.cyl_at("metal", bp + Vector3.UP * 1.38, 0.23, 0.05, 0.06, 14)
		N._col(Transform3D(Basis(), bp + Vector3.UP * 0.65), Vector3(0.45, 1.3, 0.45))
		_ia({"id": "neo_auto_borne_%d" % si, "pos": bp, "radius": 1.8, "text": "E : la borne Néo-Auto", "vr": "Gâchette : la borne Néo-Auto",
			"call": _borne.bind(si)})
	b.commit(N, "Neo_auto_stations_v251")
	for i in range(places.size()):
		var pl2: Dictionary = places[i]
		var xf2: Transform3D = pl2["xf"]
		_ia({"id": "neo_auto_prendre_%d" % i, "pos": xf2.origin + xf2.basis * Vector3(-1.2, 0.0, 0.0), "radius": 1.6,
			"text": "E : prendre la Néo-Auto", "vr": "Gâchette : prendre la Néo-Auto", "call": prendre.bind(i),
			"when": func() -> bool: return bool(places[i]["garee"]) and not conduit})
	_ia({"id": "neo_auto_reprendre", "pos": Vector3(0, -900, 0), "radius": 1.8, "text": "E : reprendre la Néo-Auto", "vr": "Gâchette : reprendre la Néo-Auto",
		"call": reprendre, "when": func() -> bool: return auto != null and auto.visible and not conduit})
	_son = AudioStreamPlayer3D.new()
	_son.name = "Son_neo_auto"
	_son.bus = "Bruitages" if AudioServer.get_bus_index("Bruitages") >= 0 else "Master"
	_son.unit_size = 5.0
	_son.max_distance = 60.0
	_son.volume_db = -60.0
	var chemin: String = "res://assets/sons/sfx/glisseur_moteur_1.ogg"
	var s0: AudioStream = load(chemin) if ResourceLoader.exists(chemin) else (AudioStreamOggVorbis.load_from_file(ProjectSettings.globalize_path(chemin)) if FileAccess.file_exists(chemin) else null)
	if s0 is AudioStreamOggVorbis:
		(s0 as AudioStreamOggVorbis).loop = true
	_son.stream = s0
	add_child(_son)


## Une interaction de la ville (dans la liste commune, comme les autres de Néopolis)
func _ia(e: Dictionary) -> void:
	var d: Node = main.get("donjon_v35")
	if d != null and bool(N.get("_registered")):
		d._interactions.append(e)
	else:
		(N._interactions as Array).append(e)


func _interaction(id: String) -> Dictionary:
	var d: Node = main.get("donjon_v35")
	var lst: Array = d._interactions if d != null and bool(N.get("_registered")) else N._interactions
	for e in lst:
		if str(e.get("id", "")) == id:
			return e
	return {}


## Une Néo-Auto garée à sa place (son dessin, sa collision)
func _poser_garee(pl: Dictionary) -> void:
	var mi: MeshInstance3D = V.noeud("neoauto")
	add_child(mi)
	mi.global_transform = pl["xf"]
	pl["noeud"] = mi
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	sb.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(V.largeur("neoauto") * 0.95, 1.2, V.longueur("neoauto") * 0.96)
	cs.shape = bx
	sb.add_child(cs)
	add_child(sb)
	sb.global_transform = Transform3D((pl["xf"] as Transform3D).basis, (pl["xf"] as Transform3D).origin + Vector3.UP * (V.HOVER + 0.6))
	pl["corps"] = sb


func _borne(si: int) -> void:
	var libres: int = 0
	for pl in places:
		if int(pl["station"]) == si and bool(pl["garee"]):
			libres += 1
	main.sfx("holo_bip", null, -6.0)
	var t: String = "%s. Libre-service, offert par la ville : prends une voiture, laisse-la où tu veux, elle rentre seule. %s" % [str(STATIONS[si]["nom"]),
		"Plus de voiture ici : elles reviennent bientôt." if libres == 0 else ("Une voiture t'attend." if libres == 1 else "%d voitures t'attendent." % libres)]
	main._show_message_v28(t)


# =================================================================== monter, descendre

## Prendre la Néo-Auto de la place i
func prendre(i: int) -> void:
	if conduit or i < 0 or i >= places.size() or not bool(places[i]["garee"]):
		return
	# celle qu'on avait laissée ailleurs rentre d'abord à sa station
	if auto != null:
		_rentrer()
	var pl: Dictionary = places[i]
	pl["garee"] = false
	(pl["noeud"] as Node3D).visible = false
	((pl["corps"] as Node).get_child(0) as CollisionShape3D).disabled = true
	_nouvelle(pl["xf"])
	auto_place = i
	prises += 1
	_monter()


## Reprendre celle qu'on a laissée
func reprendre() -> void:
	if conduit or auto == null:
		return
	_monter()


func _nouvelle(xf: Transform3D) -> void:
	auto = V.noeud("neoauto", true)
	add_child(auto)
	auto.global_transform = xf
	cap = atan2(-(xf.basis * Vector3.FORWARD).x, -(xf.basis * Vector3.FORWARD).z)
	auto_corps = StaticBody3D.new()
	auto_corps.collision_layer = 1
	auto_corps.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(V.largeur("neoauto") * 0.95, 1.2, V.longueur("neoauto") * 0.96)
	cs.shape = bx
	auto_corps.add_child(cs)
	add_child(auto_corps)
	_phares = SpotLight3D.new()
	_phares.spot_range = 26.0
	_phares.spot_angle = 32.0
	_phares.light_energy = 0.0
	_phares.light_color = Color(1.0, 0.96, 0.88)
	_phares.shadow_enabled = false
	auto.add_child(_phares)
	_phares.position = Vector3(0.0, V.HOVER + 0.5, -V.longueur("neoauto") * 0.5 - 0.1)
	_phares.rotation = Vector3(-0.12, 0.0, 0.0)
	_placer(0.0)


func _monter() -> void:
	conduit = true
	vitesse = 0.0
	_a_vr = true
	_abandon_t = 0.0
	((auto_corps as Node).get_child(0) as CollisionShape3D).disabled = true
	var h: Node = main.get("hero_v28")
	if h != null and not bool(main.xr_active):
		_cam_avant = float(h.cam_distance)
		h.cam_distance = 1.6
	main.sfx("portiere_neo", auto.global_position, -4.0)
	if bool(main.xr_active):
		_cap_vue = cap - float(main.xr_camera.rotation.y)
		_cam_y0 = _hauteur_casque()
		main._show_message_v28("La Néo-Auto. Stick gauche : avancer, reculer, tourner ; gâchette droite : filer (sur le tour de ville). Bouton A : descendre.")
	else:
		main._show_message_v28("La Néo-Auto. Z, S : avancer, reculer ; Q, D : tourner ; Maj : filer (sur le tour de ville). E : descendre.")
	_son.play()


## Où poser le pied en descendant (à gauche, ou à droite si la gauche est prise)
func _descente() -> Vector3:
	var esp: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	for cote in [-1.0, 1.0, 0.0]:
		var p: Vector3 = auto.global_position + _droite() * cote * (V.largeur("neoauto") * 0.5 + 0.8)
		if cote == 0.0:
			p = auto.global_position - _avant() * (V.longueur("neoauto") * 0.5 + 0.9)
		var q := PhysicsShapeQueryParameters3D.new()
		var sp := SphereShape3D.new()
		sp.radius = 0.35
		q.shape = sp
		q.collision_mask = 1
		q.transform = Transform3D(Basis(), p + Vector3.UP * 0.9)
		if esp.intersect_shape(q, 1).is_empty():
			return Vector3(p.x, _sol(p.x, p.z) + 0.05, p.z)
	return auto.global_position + Vector3.UP * 1.6


func descendre() -> void:
	if not conduit:
		return
	conduit = false
	vitesse = 0.0
	gaz = 0.0
	volant = 0.0
	_redresser()
	var p: Vector3 = _descente()
	((auto_corps as Node).get_child(0) as CollisionShape3D).disabled = false
	main.place_player_v35(p, _avant())
	_fin_conduite()
	main.sfx("portiere_neo", p, -4.0)
	_abandon_t = 0.0


## Lâchée sans cérémonie (une téléportation, un évanouissement) : elle reste où elle est
func lacher() -> void:
	if not conduit:
		return
	conduit = false
	vitesse = 0.0
	_redresser()
	((auto_corps as Node).get_child(0) as CollisionShape3D).disabled = false
	_fin_conduite()


func _fin_conduite() -> void:
	_son.stop()
	var h: Node = main.get("hero_v28")
	if h != null and not bool(main.xr_active):
		if h.has_method("leave_ride"):
			h.leave_ride()
		h.cam_distance = _cam_avant


## Elle rentre seule à sa station (on s'en est éloigné, ou l'on en prend une autre)
func _rentrer() -> void:
	if auto == null:
		return
	if auto_place >= 0:
		var pl: Dictionary = places[auto_place]
		pl["garee"] = true
		(pl["noeud"] as Node3D).visible = true
		((pl["corps"] as Node).get_child(0) as CollisionShape3D).disabled = false
	auto.queue_free()
	auto_corps.queue_free()
	auto = null
	auto_corps = null
	_phares = null
	auto_place = -1
	rentrees += 1


# =================================================================== conduire

func _avant() -> Vector3:
	return Vector3(-sin(cap), 0.0, -cos(cap))


func _droite() -> Vector3:
	return Vector3(cos(cap), 0.0, -sin(cap))


func _sol(x: float, z: float) -> float:
	return float(N.ile.height(x, z)) if N != null and N.ile != null else IleScript.Y0


## Le siège du conducteur, dans le monde
func siege() -> Transform3D:
	return auto.global_transform * Transform3D(Basis(), SIEGE)


func _commandes() -> void:
	gaz = 0.0
	volant = 0.0
	turbo = false
	if bool(main.xr_active):
		var st: Vector2 = main.left_hand.get_vector2("primary")
		if st.length() > 0.2:
			gaz = st.y
			volant = st.x
		turbo = main.right_hand.get_float("trigger") > 0.6
		var a_now: bool = main.right_hand.is_button_pressed("ax_button")
		if a_now and not _a_vr:
			_a_vr = a_now
			descendre()
			return
		_a_vr = a_now
	else:
		var libre: bool = main.inventory_v28 == null or not main.inventory_v28.opened
		if libre:
			if Input.is_key_pressed(KEY_Z) or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
				gaz += 1.0
			if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
				gaz -= 1.0
			if Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
				volant -= 1.0
			if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
				volant += 1.0
			turbo = Input.is_key_pressed(KEY_SHIFT)
			if main.has_method("pad_move_v74"):
				var pad: Vector2 = main.pad_move_v74()
				gaz = clampf(gaz - pad.y, -1.0, 1.0)
				volant = clampf(volant + pad.x, -1.0, 1.0)


## Chaque image au volant (main l'appelle à la place de la marche)
func ride_tick(delta: float) -> void:
	_commandes()
	if not conduit:
		return
	avancer(delta)
	_placer_conducteur()


## Ce qui est sous la voiture : la chaussée (on file), un trottoir ou une place (au pas), l'eau (on n'y va pas)
func zone(x: float, z: float) -> String:
	var l: Vector2 = IleScript.L(x, z)
	if not N.ile.contains(x, z) or _sol(x, z) < IleScript.Y0 - 0.3:
		return "eau"
	if IleScript.on_road(l.x, l.y):
		# (le Boulevard piéton est fermé par ses bornes)
		return "route"
	return "pied"


## Le piéton le plus proche dans le couloir devant (son écart), ou INF
func _pieton_devant(sens: float) -> float:
	var f: Vector3 = auto.global_position + _avant() * sens * V.longueur("neoauto") * 0.5
	var d: Vector3 = _avant() * sens
	var r: Vector3 = _droite()
	var best: float = INF
	var gens: Array = []
	var ville: Node = N.get("ville")
	if ville != null:
		gens.append_array(ville.get("habitants"))
		for c in ville.get("crowd"):
			gens.append(c[0])
	var ch: Node = N.get("chalands_v250")
	if ch != null:
		for a in ch.get("actifs"):
			gens.append(a["f"])
	for g in gens:
		var nd: Node3D = null
		if g is Node3D:
			nd = g
		elif g is Object and (g as Object).get("npc") != null:
			nd = (g as Object).get("npc")
		if nd == null or not is_instance_valid(nd) or not nd.is_visible_in_tree():
			continue
		var dl: Vector3 = nd.global_position - f
		var le_long: float = dl.dot(d)
		if le_long > -0.5 and le_long < 18.0 and absf(dl.dot(r)) < V.largeur("neoauto") * 0.5 + 0.7 and absf(dl.y) < 2.5:
			best = minf(best, le_long)
	return best


## Avance d'un pas de temps selon « gaz » et « volant » (aussi pour les essais, sans conducteur)
func avancer(delta: float) -> void:
	if auto == null or delta <= 0.0:
		return
	var z0: String = zone(auto.global_position.x, auto.global_position.z)
	var vmax: float = (V_TURBO if turbo and gaz > 0.0 else V_MAX) if z0 == "route" else V_LENT
	var vise: float = gaz * (vmax if gaz > 0.0 else V_ARRIERE)
	# le champ de sécurité : jamais plus vite qu'on ne peut s'arrêter avant un piéton
	var sens: float = 1.0 if vitesse >= 0.0 and gaz >= 0.0 else -1.0
	var pd: float = _pieton_devant(sens)
	if pd < INF:
		var permis: float = sqrt(2.0 * FREIN * maxf(pd - 1.2, 0.0))
		if absf(vise) > permis:
			vise = permis * signf(vise)
			if absf(vitesse) > permis + 0.5:
				freinages_pietons += 1
				if not _dit_champ:
					_dit_champ = true
					main._show_message_v28("Le champ de sécurité de la Néo-Auto freine tout seul : un piéton devant.")
	var acc: float = (ACCEL_TURBO if turbo else ACCEL) if absf(vise) > absf(vitesse) and vise * vitesse >= 0.0 else FREIN
	var v0: float = vitesse
	vitesse = move_toward(vitesse, vise, acc * delta)
	# le cap : on tourne d'autant plus qu'on roule doucement (et à l'envers en reculant)
	var manoeuvre: float = clampf(absf(vitesse) / 2.5, 0.0, 1.0) * lerpf(1.0, 0.38, clampf(absf(vitesse) / V_TURBO, 0.0, 1.0))
	var tourne: float = -volant * BRAQUAGE * manoeuvre * signf(vitesse) * delta
	var cap0: float = cap
	cap = wrapf(cap + tourne, -PI, PI)
	var pas: Vector3 = _avant() * vitesse * delta
	var np: Vector3 = auto.global_position + pas
	bloque = ""
	if absf(vitesse) > 0.01:
		if zone(np.x, np.z) == "eau":
			bloque = "eau"
		elif _heurte(np, cap):
			bloque = "choc"
	if bloque != "":
		cap = cap0 if bloque == "choc" else cap
		if bloque == "choc" and absf(vitesse) > 2.0 and _choc_t <= 0.0:
			chocs += 1
			_choc_t = 0.8
			main.sfx("atterrissage", auto.global_position, clampf(-14.0 + absf(vitesse), -14.0, -2.0))
			_vibrer(clampf(absf(vitesse) / 12.0, 0.2, 1.0))
		vitesse = -vitesse * 0.15 if bloque == "choc" else 0.0
		np = auto.global_position
		_dit_t -= delta
		if _dit_t <= 0.0 and absf(gaz) > 0.3:
			_dit_t = 5.0
			if bloque == "eau":
				main._show_message_v28("Le coussin d'air ne porte pas au-dessus de l'eau : la Néo-Auto reste sur la dalle de la ville.")
	else:
		_dit_t = 0.0
		parcouru += absf(vitesse) * delta
	_choc_t -= delta
	# elle penche dans les virages, pique du nez au freinage, se cabre en accélérant
	var acc_long: float = (vitesse - v0) / delta
	_tangage = lerpf(_tangage, clampf(acc_long * 0.006, -0.05, 0.04), clampf(delta * 5.0, 0.0, 1.0))
	_roulis = lerpf(_roulis, clampf(-volant * absf(vitesse) / V_MAX * 0.06, -0.07, 0.07), clampf(delta * 4.0, 0.0, 1.0))
	auto.global_position = np
	_placer(delta)
	if tourne != 0.0 and conduit and bool(main.xr_active):
		_cap_vue += tourne


## Une voiture placée en np (cap c) heurterait-elle quelque chose ?
func _heurte(np: Vector3, c: float) -> bool:
	var esp: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(V.largeur("neoauto") * 0.92, 1.0, V.longueur("neoauto") * 0.94)
	q.shape = bx
	q.collision_mask = 1
	var ex: Array = []
	if auto_corps != null:
		ex.append(auto_corps.get_rid())
	for nom in ["pc_body", "vr_body"]:
		var b: Variant = main.get(nom)
		if b is CollisionObject3D:
			ex.append((b as CollisionObject3D).get_rid())
	q.exclude = ex
	q.transform = Transform3D(Basis(Vector3.UP, c), Vector3(np.x, _sol(np.x, np.z) + V.HOVER + 0.75, np.z))
	var r: Array = esp.intersect_shape(q, 1)
	if r.is_empty():
		return false
	var co: Object = r[0].get("collider")
	heurte_quoi = str((co as Node).name) if co is Node else "?"
	return true


func _vibrer(amp: float) -> void:
	if not bool(main.xr_active):
		return
	for mh in [main.right_hand, main.left_hand]:
		if mh != null and (mh as Node).has_method("trigger_haptic_pulse"):
			mh.trigger_haptic_pulse("haptic", 0.0, amp, 0.15, 0.0)


## La voiture à sa place : au sol + son coussin (qui la balance un peu), penchée comme elle roule
func _placer(_delta: float) -> void:
	var p: Vector3 = auto.global_position
	var y: float = _sol(p.x, p.z)
	var tt: float = Time.get_ticks_msec() / 1000.0
	var bob: float = sin(tt * 2.1) * 0.016 + sin(tt * 5.3) * 0.004 * clampf(absf(vitesse) / 10.0, 0.0, 1.0)
	_penche = Basis(Vector3.UP, cap) * Basis(Vector3.RIGHT, _tangage) * Basis(Vector3.FORWARD, _roulis)
	auto.global_transform = Transform3D(_penche, Vector3(p.x, y + bob, p.z))
	if auto_corps != null:
		auto_corps.global_transform = Transform3D(Basis(Vector3.UP, cap), Vector3(p.x, y + V.HOVER + 0.6, p.z))


func _placer_conducteur() -> void:
	var s: Transform3D = siege()
	if bool(main.xr_active):
		var b: Basis = Basis(Vector3.UP, _cap_vue)
		var cam_local: Vector3 = main.xr_camera.position
		main.xr_origin.global_transform = Transform3D(b, Vector3.ZERO)
		var off: Vector3 = b * Vector3(cam_local.x, 0.0, cam_local.z)
		if _cam_y0 < 0.3:
			_cam_y0 = _hauteur_casque()
		main.xr_origin.global_position = s.origin - off + Vector3(0, YEUX_SIEGE - _cam_y0, 0)
		main.vr_body.global_position = s.origin + Vector3.UP * 0.4
		main.vr_body.velocity = Vector3.ZERO
	else:
		main.pc_root.rotation.y = cap
		main.pc_root.position = s.origin
		main.pc_body.global_position = s.origin + Vector3.UP * 0.4
		main.pc_body.velocity = Vector3.ZERO
		var h: Node = main.get("hero_v28")
		if h != null:
			h.ride(Transform3D(_penche, s.origin + Vector3.UP * 0.05))


func _hauteur_casque() -> float:
	var y: float = float(main.xr_camera.position.y) if main != null and main.get("xr_camera") != null else 0.0
	return clampf(y, 0.6, 2.1) if y > 0.3 else 1.2


func _redresser() -> void:
	_cam_y0 = 0.0
	if main != null and bool(main.get("xr_active")) and main.get("xr_origin") != null:
		main.xr_origin.rotation = Vector3(0.0, _cap_vue, 0.0)


# =================================================================== la vie

func _process(delta: float) -> void:
	var t240: int = LOURD_V240.t0()
	_corps_process(delta)
	LOURD_V240.note("neo_auto_v251", t240)


func _corps_process(delta: float) -> void:
	if auto == null:
		return
	var nuit: float = float(N.get("night"))
	if _phares != null:
		_phares.light_energy = 2.2 * nuit if conduit else 0.0
		_phares.visible = conduit and nuit > 0.05
	# le ronron du coussin d'air : plus fort et plus aigu avec la vitesse
	if conduit and _son.stream != null:
		_son.global_position = auto.global_position
		_son.volume_db = lerpf(-20.0, -7.0, clampf(absf(vitesse) / V_TURBO, 0.0, 1.0))
		_son.pitch_scale = lerpf(0.85, 1.45, clampf(absf(vitesse) / V_TURBO, 0.0, 1.0))
	var ir: Dictionary = _interaction("neo_auto_reprendre")
	if not conduit:
		# laissée là : elle s'arrête ; quand on s'en est éloigné (40 m, une demi-minute), elle rentre seule
		if absf(vitesse) > 0.01:
			gaz = 0.0
			volant = 0.0
			avancer(delta)
		if not ir.is_empty():
			ir["pos"] = auto.global_position + _droite() * -1.3
		var p: Vector3 = main._player_pos_v27()
		if p.distance_to(auto.global_position) > 40.0:
			_abandon_t += delta
			if _abandon_t > 30.0:
				_rentrer()
		else:
			_abandon_t = 0.0
	elif not ir.is_empty():
		ir["pos"] = Vector3(0, -900, 0)


func serialize() -> Dictionary:
	return {"parcouru": parcouru}


func load_data(d: Dictionary) -> void:
	parcouru = float(d.get("parcouru", 0.0))
