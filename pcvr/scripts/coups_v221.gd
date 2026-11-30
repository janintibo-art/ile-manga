extends Node3D
## V221 : les coups spectaculaires. Les coups d'arme au niveau de la magie de la V219 : plus d'anneau parfait,
## plus d'étincelles en traits droits, plus de voile uni.
##  - le coup qui porte : une entaille de lumière dans le sens du coup (un croissant fin qui se dessine
##    d'un trait puis s'efface par où il a commencé), un éclat doux, des éclats qui jaillissent et que l'air
##    tord, et la signature de l'âme de l'arme (les braises de la forge, les arcs de l'orage, les gouttes de
##    la marée, les paillettes d'or, les éclats du cœur, la poussière des arcanes, les copeaux du bois, la
##    poussière du poing) ; un coup critique : une seconde entaille en croix et une vague au sol ;
##  - le coup chargé : une lame d'énergie vivante (un croissant au fil blanc de chaleur, un corps de la
##    couleur de l'arme que le bruit déchire en filets), qui sème une poussière de lumière dans son sillage ;
##  - l'attaque tournoyante : deux bras d'énergie qui se poursuivent en spirale autour du héros, la
##    poussière soulevée, une vague au sol ;
##  - le sol frappé de toute sa force (le coup plongeant), le coup final d'un enchaînement, l'ennemi qui
##    tombe à terre : des vagues irrégulières au sol au lieu de cercles parfaits, une poussière que l'air
##    roule au lieu de pastilles ;
##  - la mort d'un ennemi : son corps se consume (un front de braise le parcourt et le change en une forme
##    de lumière — en charbon veiné de braise s'il brûlait, en glace s'il était gelé), puis il s'en va pour de
##    bon, rongé d'un côté d'abord, en poussière que le souffle emporte.
## L'entaille, la lame d'énergie, les bras et la traînée de la lame (trainee_v34.gd) partagent une seule
## matière, le « ruban » (shaders/coups_v221/ruban.gdshader) : un coup de pinceau de lumière.
## Tout passe par la boîte à outils de magie_v219 (les jets de particules de la carte graphique, le bruit,
## les éclats, les vagues) : aucun calcul par image ici.
## Sans ce module (ou sans magie_v219), les effets d'avant (combat_fx_v129) servent encore.

const Armes := preload("res://scripts/armes_v129.gd")
const SH := "res://shaders/coups_v221/"
const MATIERES := ["ruban", "consume", "cendre"]
## Les formes du ruban (ruban.gdshader).
const BANDE := 0
const ENTAILLE := 1
const TRAINEE := 2

var main: Node
var lances: Dictionary = {}             # sorte d'effet -> combien de fois (pour les essais)
var dernier: Dictionary = {}            # le dernier effet de chaque sorte : ses objets (pour les essais)
var prechauffe: bool = false            # les matières ont été montrées une fois (au chargement)
var _chauffe: bool = false

var _shaders: Dictionary = {}
var _quad: QuadMesh
var _arc: ArrayMesh                     # la lame d'énergie : un croissant, vers -Z
var _anneau: ArrayMesh                  # l'anneau de la tournoyante
var _rng := RandomNumberGenerator.new()
var _cote: float = 1.0                  # les entailles penchent d'un côté, puis de l'autre


func setup(main_node: Node) -> void:
	main = main_node
	name = "Coups_v221"
	_rng.randomize()
	_quad = QuadMesh.new()
	_quad.size = Vector2(1, 1)
	_arc = _mesh_arc(-1.25, 1.25, 0.52, false, 0.6)
	_anneau = _mesh_arc(0.0, TAU, 0.5, true, 0.42)
	for nom in MATIERES:
		_shader(nom)
	if is_inside_tree():
		get_tree().create_timer(2.6).timeout.connect(prechauffer)


func _compte(sorte: String) -> void:
	lances[sorte] = int(lances.get(sorte, 0)) + 1


func _shader(nom: String) -> Shader:
	if not _shaders.has(nom):
		_shaders[nom] = load(SH + nom + ".gdshader")
	return _shaders[nom]


## La boîte à outils de la magie (ses jets, son bruit, ses éclats).
func _mg() -> Node:
	var mg: Node = main.get("magie_v219") if main != null else null
	return mg if mg != null and is_instance_valid(mg) and mg.is_inside_tree() else null


## Le module peut-il servir ? (il lui faut la magie de la V219)
func pret() -> bool:
	return is_inside_tree() and _mg() != null


## La poussière soulevée par un coup : des bouffées que le bruit ronge (la fumée de la magie, sans lueur).
func _mat_poussiere(mg: Node) -> ShaderMaterial:
	return mg._mat("poussiere_coup", "fumee_bouffee", {"bruit": mg.bruit, "opacite": 0.4, "vitesse": 0.2,
		"teinte": Vector3(0.5, 0.46, 0.4), "teinte_claire": Vector3(0.86, 0.83, 0.76), "lueur_force": 0.0})


## Une bande le long d'un arc de rayon 1, son milieu vers -Z. UV.x : le long de l'arc ; UV.y : du dedans (0)
## au fil, le bord extérieur (1). En coupe, la bande est un « V » couché : du fil, une aile monte vers le
## dedans, l'autre descend (« releve » : de quel angle) — vue de dessus, de côté ou par-derrière, elle garde
## de l'épaisseur. Un croissant est plus large au milieu qu'aux bouts.
func _mesh_arc(a0: float, a1: float, large: float, plein: bool, releve: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n: int = 56
	for aile in [1.0, -0.7]:
		var k: float = float(aile)
		for i in range(n):
			var pts: Array = []
			for u in [float(i) / n, float(i + 1) / n]:
				var a: float = lerpf(a0, a1, u)
				var w: float = large if plein else large * (0.25 + 0.75 * pow(sin(u * PI), 0.7))
				var d := Vector3(sin(a), 0.0, -cos(a))
				pts.append([d, Vector2(u, 1.0)])
				pts.append([d * (1.0 - w * cos(releve)) + Vector3.UP * (w * sin(releve) * k), Vector2(u, 0.0)])
			for idx in [0, 2, 1, 1, 2, 3]:
				st.set_uv(pts[idx][1])
				st.add_vertex(pts[idx][0])
	return st.commit()


## La couleur de l'âme d'une arme, plus saturée et plus sombre : la queue des rubans.
static func profond(c: Color) -> Color:
	return Color.from_hsv(c.h, minf(1.0, c.s * 1.5 + (0.3 if c.s > 0.05 else 0.0)), 0.85)


## Les couleurs d'un ruban : celles de l'âme d'une arme (c : sa couleur, c2 : sa couleur vive).
func teinter(m: ShaderMaterial, c: Color, c2: Color) -> void:
	var p: Color = profond(c)
	m.set_shader_parameter("couleur", Vector3(c.r, c.g, c.b))
	m.set_shader_parameter("profond", Vector3(p.r, p.g, p.b))
	m.set_shader_parameter("coeur", Vector3(c2.r, c2.g, c2.b))


## Une matière « ruban » (forme : BANDE, ENTAILLE ou TRAINEE), aux couleurs d'une arme.
func matiere(forme: int, c: Color, c2: Color, reglages: Dictionary = {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _shader("ruban")
	var mg: Node = _mg()
	if mg != null:
		m.set_shader_parameter("bruit", mg.bruit)
	m.set_shader_parameter("forme", forme)
	m.set_shader_parameter("bras", 0.0)
	m.set_shader_parameter("t", 0.0)
	m.set_shader_parameter("graine", _rng.randf() * 9.0)
	teinter(m, c, c2)
	for k in reglages:
		m.set_shader_parameter(str(k), reglages[k])
	return m


func _oeil() -> Vector3:
	var cam: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	return cam.global_position if cam != null else global_position + Vector3(0, 1.6, 4)


## De tout près, une lumière vive remplirait la vue : on la modère (encore plus dans le casque).
func _mesure(at: Vector3) -> float:
	var f: float = clampf(_oeil().distance_to(at) / 2.2, 0.55, 1.0)
	if main != null and bool(main.get("xr_active")):
		f *= 0.85
	return f


# =================================================================== le coup qui porte

## Le sens du coup : celui de la lame à l'instant où elle touche (la traînée de l'arme le sait), sinon en
## travers de la poussée, d'un côté puis de l'autre.
func _sens(pousse: Vector3) -> Vector3:
	var tr: Node = main.get("trainee_v34") if main != null else null
	if tr != null and tr.get("_points") is Array:
		var pts: Array = tr.get("_points")
		if pts.size() >= 2:
			var d: Vector3 = (pts[pts.size() - 1][0] as Vector3) - (pts[pts.size() - 2][0] as Vector3)
			if d.length() > 0.02:
				return d.normalized()
	_cote = -_cote
	var travers: Vector3 = pousse.cross(Vector3.UP)
	if travers.length() < 0.05:
		travers = Vector3.RIGHT
	return (travers.normalized() * _cote + Vector3.UP * _rng.randf_range(-0.55, 0.55)).normalized()


## L'entaille : un croissant de lumière posé face au regard, le long de « sens ».
func _entaille(at: Vector3, sens: Vector3, c: Color, c2: Color, long: float, vie: float, intensite: float = 1.0) -> MeshInstance3D:
	var oeil: Vector3 = _oeil()
	var z: Vector3 = oeil - at
	var loin: float = z.length()
	z = z.normalized() if loin > 0.05 else Vector3.BACK
	var x: Vector3 = sens - z * sens.dot(z)
	if x.length() < 0.05:
		x = z.cross(Vector3.UP)
	x = x.normalized()
	var y: Vector3 = z.cross(x).normalized()
	# (de tout près — dans le casque, l'ennemi est à un bras — elle est plus petite : elle ne barre pas la vue)
	long *= clampf(loin / 2.5, 0.55, 1.0)
	var m: ShaderMaterial = matiere(ENTAILLE, c, c2, {"intensite": intensite, "force": _mesure(at),
		"cambrure": _rng.randf_range(0.12, 0.24) * (1.0 if _rng.randf() < 0.5 else -1.0),
		"epaisseur": _rng.randf_range(0.15, 0.2)})
	var mi := MeshInstance3D.new()
	mi.name = "Entaille_coups"
	mi.mesh = _quad
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi, true)
	# (un peu vers le regard : devant le corps touché, pas dedans)
	mi.global_transform = Transform3D(Basis(x * long, y * long * 0.5, z), at + z * minf(0.28, loin * 0.25))
	var tw := mi.create_tween()
	tw.tween_property(m, "shader_parameter/t", 1.0, vie)
	tw.tween_callback(mi.queue_free)
	return mi


## Un coup qui porte, en « at », venu de « from », avec l'arme « item » (« » : les poings).
func impact(at: Vector3, crit: bool, item: String, from: Vector3 = Vector3.INF) -> void:
	var mg: Node = _mg()
	if mg == null:
		return
	_compte("impact")
	if crit:
		_compte("critique")
	var a: Dictionary = Armes.ame(item)
	var c: Color = a["c"]
	var c2: Color = a["c2"]
	var g: String = str(a["genre"])
	var big: float = 1.5 if crit else 1.0
	var pousse: Vector3 = Vector3.UP
	if from != Vector3.INF:
		pousse = at - from
		pousse.y = maxf(pousse.y, 0.0) + 0.25
		pousse = pousse.normalized() if pousse.length() > 0.01 else Vector3.UP
	var sens: Vector3 = _sens(pousse)
	var objets: Array = []
	# l'éclat, bref et doux
	objets.append(mg._eclat(at, c2, 0.22 * big, 1.05 * big, 0.13, 4.2))
	objets.append(mg._lumiere(at, c, 2.4 * big, 3.4, 0.18))
	# l'entaille (les poings n'en laissent pas : un choc sourd)
	if g != "poing":
		objets.append(_entaille(at, sens, c, c2, 1.5 * big, 0.3 if not crit else 0.38))
		if crit:
			# en croix : une seconde entaille, un instant plus tard
			var croix: Vector3 = sens.rotated((_oeil() - at).normalized(), deg_to_rad(_rng.randf_range(62.0, 96.0)))
			get_tree().create_timer(0.05).timeout.connect(_entaille.bind(at, croix, c, c2, 1.9, 0.4, 1.15))
	# les éclats : ils jaillissent dans le sens de la poussée, l'air les tord, ils retombent
	objets.append(mg._gerbe(at, {"n": int(20 * big), "vie": 0.62, "vers": pousse,
		"proc": mg._proc("coup_eclats:%s:%d" % [g, int(crit)], {"dir": Vector3.FORWARD, "ouverture": 62.0, "v0": 2.4 * big, "v1": 7.5 * big, "frein": 3.0,
			"poids": Vector3(0, -6.5, 0), "s0": 0.07, "s1": 0.17, "rayon": 0.06, "aligne": true, "hasard": 0.5,
			"tourbillon": 3.6, "grain": 1.3, "emprise": 0.35,
			"couleurs": [Color(c2.r, c2.g, c2.b, 1), Color(c.r, c.g, c.b, 1), Color(c.r, c.g, c.b, 0.8), Color(c.r * 0.6, c.g * 0.5, c.b * 0.5, 0)]}),
		"mat": mg._mat_braise()}))
	if crit:
		var sol: Dictionary = mg._sol(at, 2.4)
		if bool(sol["ok"]):
			mg._onde(sol["pos"], sol["n"], 3.6, 0.42, c, 3.4)
	objets.append_array(_ame(mg, g, at, pousse, c, c2, crit))
	dernier["impact"] = objets


## La signature de l'âme de l'arme.
func _ame(mg: Node, g: String, at: Vector3, pousse: Vector3, c: Color, c2: Color, crit: bool) -> Array:
	var objets: Array = []
	match g:
		"forge":
			# des braises qui montent dans l'air chaud
			objets.append(mg._gerbe(at, {"n": 16, "vie": 1.3,
				"proc": mg._proc("coup_forge", {"ouverture": 75.0, "v0": 0.7, "v1": 2.6, "frein": 1.2, "poids": Vector3(0, 1.4, 0), "s0": 0.06, "s1": 0.13,
					"rayon": 0.12, "aligne": true, "hasard": 0.5, "tourbillon": 3.0, "grain": 1.6, "emprise": 0.4,
					"couleurs": [Color(1.0, 0.92, 0.55, 1), Color(1.0, 0.5, 0.12, 1), Color(0.7, 0.14, 0.03, 0)]}),
				"mat": mg._mat_braise()}))
		"foudre":
			mg.arcs(at, 3 if not crit else 5, 0.75)
			objets.append(mg._gerbe(at, {"n": 12, "vie": 0.3,
				"proc": mg._proc("coup_foudre", {"v0": 1.6, "v1": 4.6, "frein": 4.0, "s0": 0.05, "s1": 0.11, "rayon": 0.1, "hasard": 0.5,
					"tourbillon": 5.0, "grain": 0.9, "emprise": 0.5,
					"couleurs": [Color(1, 1, 1, 1), Color(c.r, c.g, c.b, 1), Color(c.r, c.g, c.b, 0)]}),
				"mat": mg._mat_etincelle_foudre()}))
		"maree":
			# des gouttes qui giclent et retombent
			objets.append(mg._gerbe(at, {"n": 22, "vie": 0.85, "vers": pousse,
				"proc": mg._proc("coup_maree", {"dir": Vector3.FORWARD, "ouverture": 55.0, "v0": 1.6, "v1": 4.4, "frein": 0.4, "poids": Vector3(0, -9.0, 0),
					"s0": 0.06, "s1": 0.13, "rayon": 0.1, "aligne": true, "hasard": 0.4,
					"couleurs": [Color(0.92, 1.0, 1.0, 0.95), Color(c.r, c.g, c.b, 0.9), Color(c.r, c.g, c.b, 0)]}),
				"mat": mg._mat("goutte_coup", "poussiere", {"intensite": 2.4, "etire": 2.6, "scintille": 0.2})}))
			var sol: Dictionary = mg._sol(at, 1.8)
			if bool(sol["ok"]):
				mg._onde(sol["pos"], sol["n"], 2.2, 0.5, c, 2.4)
		"or":
			# des paillettes d'or qui flottent
			objets.append(mg._gerbe(at, {"n": 16, "vie": 1.2,
				"proc": mg._proc("coup_or", {"v0": 0.4, "v1": 1.9, "frein": 2.2, "poids": Vector3(0, -0.9, 0), "s0": 0.08, "s1": 0.17, "rayon": 0.14, "hasard": 0.5,
					"tourbillon": 1.8, "grain": 1.4, "emprise": 0.35,
					"couleurs": [Color(1, 1, 0.85, 1), Color(c.r, c.g, c.b, 1), Color(c.r, c.g, c.b, 0)]}),
				"mat": mg._mat_paillette()}))
		"coeur":
			# un battement : un second éclat, rouge, et des éclats lourds
			get_tree().create_timer(0.09).timeout.connect(mg._eclat.bind(at, c, 0.3, 1.5, 0.3, 2.6))
			objets.append(mg._gerbe(at, {"n": 12, "vie": 0.9, "vers": pousse,
				"proc": mg._proc("coup_coeur", {"dir": Vector3.FORWARD, "ouverture": 80.0, "v0": 1.4, "v1": 3.6, "frein": 0.6, "poids": Vector3(0, -8.0, 0),
					"s0": 0.07, "s1": 0.15, "rayon": 0.08, "aligne": true, "hasard": 0.4,
					"couleurs": [Color(1.0, 0.62, 0.5, 1), Color(1.0, 0.25, 0.2, 1), Color(0.7, 0.1, 0.1, 0)]}),
				"mat": mg._mat_braise()}))
		"arcane":
			# une poussière violette qui monte en spirale
			objets.append(mg._gerbe(at, {"n": 18, "vie": 1.1,
				"proc": mg._proc("coup_arcane", {"v0": 0.4, "v1": 1.5, "frein": 1.0, "poids": Vector3(0, 0.9, 0), "s0": 0.07, "s1": 0.15, "rayon": 0.2, "hasard": 0.5,
					"tourbillon": 4.2, "grain": 1.1, "emprise": 0.55,
					"couleurs": [Color(c2.r, c2.g, c2.b, 1), Color(c.r, c.g, c.b, 1), Color(c.r, c.g, c.b, 0)]}),
				"mat": mg._mat_paillette()}))
		"bois", "poing":
			# une bouffée de poussière (et pour le bois, des copeaux : ceux d'avant, par combat_fx_v129)
			objets.append(mg._gerbe(at, {"n": 5, "vie": 0.7, "explo": 0.9,
				"proc": mg._proc("coup_poussiere", {"ouverture": 80.0, "v0": 0.4, "v1": 1.3, "frein": 2.0, "poids": Vector3(0, 0.5, 0), "s0": 0.35, "s1": 0.6,
					"courbe": [[0.0, 0.5], [0.4, 1.0], [1.0, 1.3]], "rayon": 0.1, "hasard": 0.3,
					"couleurs": [Color(1, 1, 1, 0.55), Color(1, 1, 1, 0.3), Color(1, 1, 1, 0)]}),
				"mat": _mat_poussiere(mg)}))
	return objets


# =================================================================== le coup chargé, la tournoyante

func _bande(mesh: ArrayMesh, m: ShaderMaterial, nom: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nom
	mi.mesh = mesh
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi, true)
	return mi


## Le coup chargé : une lame d'énergie part devant la lame.
func lame(origin: Vector3, facing: Vector3, item: String) -> void:
	var mg: Node = _mg()
	if mg == null:
		return
	_compte("lame")
	var a: Dictionary = Armes.ame(item)
	var c: Color = a["c"]
	var c2: Color = a["c2"]
	var genre: String = str(a["genre"])
	facing.y = 0.0
	facing = facing.normalized() if facing.length() > 0.01 else Vector3.FORWARD
	# (elle penche d'un côté ou de l'autre, comme le coup qui la lance)
	var penche: float = _rng.randf_range(0.15, 0.45) * (1.0 if _rng.randf() < 0.5 else -1.0)
	var b: Basis = Basis.looking_at(facing, Vector3.UP).rotated(facing, penche)
	var objets: Array = []
	# deux croissants : le grand, et dans son creux un plus petit, plus clair, un instant plus tard
	for e in [[1.0, 0.0, 1.0, c], [0.7, 0.05, 0.9, c.lerp(c2, 0.5)]]:
		var m: ShaderMaterial = matiere(BANDE, e[3], c2, {"intensite": float(e[2]), "force": _mesure(origin + facing * 2.0)})
		var mi: MeshInstance3D = _bande(_arc, m, "Lame_coups")
		var k: float = float(e[0])
		mi.global_transform = Transform3D(b.scaled(Vector3.ONE * 0.75 * k), origin + facing * 0.45)
		var tw := mi.create_tween()
		tw.set_parallel(true)
		tw.tween_property(mi, "global_position", origin + facing * (0.45 + 3.9 * k), 0.4).set_delay(float(e[1])).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(mi, "scale", Vector3.ONE * 2.1 * k, 0.4).set_delay(float(e[1])).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(m, "shader_parameter/t", 1.0, 0.42).set_delay(float(e[1]))
		tw.chain().tween_callback(mi.queue_free)
		objets.append(mi)
	# son sillage : une poussière de lumière semée tout du long, que l'air emporte (le jet suit le grand
	# croissant, et s'éteint avec lui)
	objets.append(mg._gerbe(origin, {"n": 80, "vie": 0.75, "continu": true, "vers": facing,
		"proc": mg._proc("lame_sillage:" + genre, {"dir": Vector3.UP, "ouverture": 75.0, "v0": 0.2, "v1": 1.3, "frein": 1.2, "poids": Vector3(0, 0.5, 0),
			"s0": 0.04, "s1": 0.11, "boite": Vector3(0.95, 0.14, 0.15), "hasard": 0.5, "tourbillon": 2.6, "grain": 1.2, "emprise": 0.45,
			"couleurs": [Color(c2.r, c2.g, c2.b, 1), Color(c.r, c.g, c.b, 1), Color(c.r, c.g, c.b, 0)]}),
		"mat": mg._mat_paillette()}, objets[0]))
	# les éclats qu'elle arrache en partant
	objets.append(mg._gerbe(origin + facing * 0.9, {"n": 26, "vie": 0.7, "vers": facing,
		"proc": mg._proc("lame_eclats:" + genre, {"dir": Vector3.FORWARD, "ouverture": 34.0, "v0": 4.0, "v1": 10.0, "frein": 3.2, "poids": Vector3(0, -2.0, 0),
			"s0": 0.07, "s1": 0.16, "boite": Vector3(0.7, 0.25, 0.1), "aligne": true, "hasard": 0.5, "tourbillon": 3.0, "grain": 1.5, "emprise": 0.35,
			"couleurs": [Color(c2.r, c2.g, c2.b, 1), Color(c.r, c.g, c.b, 1), Color(c.r, c.g, c.b, 0)]}),
		"mat": mg._mat_braise()}))
	objets.append(mg._lumiere(origin + facing * 1.2, c, 3.0, 5.0, 0.3))
	dernier["lame"] = objets


## L'attaque tournoyante : deux bras d'énergie se poursuivent en spirale autour du héros.
func tourbillon(center: Vector3, item: String) -> void:
	var mg: Node = _mg()
	if mg == null:
		return
	_compte("tourbillon")
	var a: Dictionary = Armes.ame(item)
	var c: Color = a["c"]
	var c2: Color = a["c2"]
	var objets: Array = []
	# deux anneaux de deux bras, à deux hauteurs, qui ne tournent pas à la même allure
	for e in [[1.0, 1.0, -15.0, 1.0, c], [0.78, 1.28, -21.0, 0.9, c.lerp(c2, 0.5)]]:
		var m: ShaderMaterial = matiere(BANDE, e[4], c2, {"bras": 2.0, "intensite": float(e[3]), "force": _mesure(center)})
		var mi: MeshInstance3D = _bande(_anneau, m, "Anneau_coups")
		mi.global_position = center + Vector3.UP * float(e[1])
		mi.rotation = Vector3(_rng.randf_range(-0.12, 0.12), _rng.randf() * TAU, _rng.randf_range(-0.12, 0.12))
		mi.scale = Vector3.ONE * 1.15 * float(e[0])
		var tw := mi.create_tween()
		tw.set_parallel(true)
		tw.tween_property(mi, "scale", Vector3.ONE * 2.3 * float(e[0]), 0.46).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(mi, "rotation:y", mi.rotation.y + float(e[2]) * 0.46, 0.46)
		tw.tween_property(m, "shader_parameter/t", 1.0, 0.46)
		tw.chain().tween_callback(mi.queue_free)
		objets.append(mi)
	# les éclats partent en couronne, la poussière se soulève
	objets.append(mg._gerbe(center + Vector3.UP * 1.0, {"n": 34, "vie": 0.75,
		"proc": mg._proc("tourbillon_eclats:" + str(a["genre"]), {"dir": Vector3.UP, "ouverture": 86.0, "v0": 3.0, "v1": 7.0, "frein": 2.8, "poids": Vector3(0, -3.0, 0),
			"s0": 0.07, "s1": 0.16, "rayon": 0.9, "aligne": true, "hasard": 0.5, "tourbillon": 3.4, "grain": 1.6, "emprise": 0.4,
			"couleurs": [Color(c2.r, c2.g, c2.b, 1), Color(c.r, c.g, c.b, 1), Color(c.r, c.g, c.b, 0)]}),
		"mat": mg._mat_braise()}))
	var sol: Dictionary = mg._sol(center + Vector3.UP * 0.4, 2.0)
	if bool(sol["ok"]):
		mg._onde(sol["pos"], sol["n"], 5.6, 0.5, c, 2.8)
		objets.append(mg._gerbe((sol["pos"] as Vector3) + Vector3.UP * 0.15, {"n": 10, "vie": 0.9, "explo": 0.85,
			"proc": mg._proc("tourbillon_poussiere", {"dir": Vector3.UP, "ouverture": 88.0, "v0": 1.6, "v1": 3.4, "frein": 2.6, "poids": Vector3(0, 0.4, 0),
				"s0": 0.5, "s1": 0.95, "courbe": [[0.0, 0.5], [0.4, 1.0], [1.0, 1.35]], "rayon": 0.7, "hasard": 0.3,
				"couleurs": [Color(1, 1, 1, 0.5), Color(1, 1, 1, 0.28), Color(1, 1, 1, 0)]}),
			"mat": _mat_poussiere(mg)}))
	objets.append(mg._lumiere(center + Vector3.UP * 1.0, c, 2.6, 5.5, 0.35))
	dernier["tourbillon"] = objets


# =================================================================== le sol frappé, la poussière

## Le sol sous « c » : [sa place, sa normale].
func _au_sol(mg: Node, c: Vector3) -> Array:
	var sol: Dictionary = mg._sol(c + Vector3.UP * 0.5, 3.0)
	if bool(sol["ok"]):
		return [sol["pos"], sol["n"]]
	return [c, Vector3.UP]


## Le sol frappé de toute sa force (le coup plongeant, le sol frappé dans le casque), en « c », sur « rayon »
## mètres : une vague irrégulière qui s'élargit, une seconde plus lente, la poussière qui roule vers l'extérieur.
func onde_sol(c: Vector3, rayon: float) -> void:
	var mg: Node = _mg()
	if mg == null:
		return
	_compte("onde_sol")
	var sol: Array = _au_sol(mg, c)
	var pos: Vector3 = sol[0]
	var objets: Array = []
	mg._onde(pos, sol[1], rayon * 2.5, 0.45, Color(1.0, 0.9, 0.7), 3.6)
	mg._onde(pos, sol[1], rayon * 1.6, 0.7, Color(0.9, 0.72, 0.45), 2.2)
	objets.append(mg._gerbe(pos + Vector3.UP * 0.25, {"n": 20, "vie": 1.25, "explo": 0.9,
		"proc": mg._proc("onde_sol_poussiere", {"dir": Vector3.UP, "ouverture": 87.0, "v0": 2.6, "v1": 5.4, "frein": 2.4, "poids": Vector3(0, 0.3, 0),
			"s0": 0.7, "s1": 1.4, "courbe": [[0.0, 0.45], [0.35, 1.0], [1.0, 1.4]], "rayon": 0.5, "hasard": 0.3,
			"tourbillon": 1.2, "grain": 2.4, "emprise": 0.25,
			"couleurs": [Color(1, 1, 1, 0.62), Color(1, 1, 1, 0.34), Color(1, 1, 1, 0)]}),
		"mat": _mat_poussiere(mg)}))
	objets.append(mg._lumiere(pos + Vector3.UP * 0.4, Color(1.0, 0.85, 0.6), 3.0, 5.0, 0.2))
	dernier["onde_sol"] = objets


## Le coup final d'un enchaînement, en « c », vers « dir » : une vague rasante au sol, la poussière chassée
## devant soi.
func final(c: Vector3, dir: Vector3) -> void:
	var mg: Node = _mg()
	if mg == null:
		return
	_compte("final")
	var sol: Array = _au_sol(mg, c)
	var pos: Vector3 = sol[0]
	dir.y = 0.0
	dir = dir.normalized() if dir.length() > 0.01 else Vector3.FORWARD
	var objets: Array = []
	mg._onde(pos, sol[1], 2.9, 0.36, Color(1.0, 0.95, 0.85), 3.0)
	objets.append(mg._gerbe(pos + Vector3.UP * 0.2 + dir * 0.3, {"n": 8, "vie": 0.85, "explo": 0.9, "vers": dir + Vector3.UP * 0.25,
		"proc": mg._proc("final_poussiere", {"dir": Vector3.FORWARD, "ouverture": 55.0, "v0": 1.2, "v1": 3.2, "frein": 2.2, "poids": Vector3(0, 0.4, 0),
			"s0": 0.45, "s1": 0.9, "courbe": [[0.0, 0.5], [0.4, 1.0], [1.0, 1.35]], "rayon": 0.25, "hasard": 0.3,
			"tourbillon": 1.4, "grain": 2.0, "emprise": 0.3,
			"couleurs": [Color(1, 1, 1, 0.5), Color(1, 1, 1, 0.28), Color(1, 1, 1, 0)]}),
		"mat": _mat_poussiere(mg)}))
	dernier["final"] = objets


## Un ennemi tombe à terre, en « at » : le nuage de poussière de sa chute.
func chute(at: Vector3) -> void:
	var mg: Node = _mg()
	if mg == null:
		return
	_compte("chute")
	dernier["chute"] = [mg._gerbe(at + Vector3.UP * 0.15, {"n": 12, "vie": 1.2, "explo": 0.9,
		"proc": mg._proc("chute_poussiere", {"dir": Vector3.UP, "ouverture": 84.0, "v0": 0.5, "v1": 1.9, "frein": 1.8, "poids": Vector3(0, 0.35, 0),
			"s0": 0.55, "s1": 1.15, "courbe": [[0.0, 0.4], [0.35, 1.0], [1.0, 1.4]], "rayon": 0.45, "hasard": 0.3,
			"tourbillon": 1.0, "grain": 2.2, "emprise": 0.25,
			"couleurs": [Color(1, 1, 1, 0.58), Color(1, 1, 1, 0.32), Color(1, 1, 1, 0)]}),
		"mat": _mat_poussiere(mg)})]


# =================================================================== la mort d'un ennemi

## L'état de l'ennemi à sa mort : "feu", "gel" ou "".
func _etat(m: Node) -> String:
	var el: Node = main.get("elements_v143") if main != null else null
	if el != null and el.has_method("etat"):
		var e: String = str(el.etat(m))
		if e.begins_with("feu") or e == "brule":
			return "feu"
		if e.begins_with("gel"):
			return "gel"
	return ""


## L'ennemi « m » vient de mourir : son corps se consume, puis s'en va en poussière. (Il tombe d'abord, comme
## avant ; le jeu l'enlève de lui-même deux secondes plus tard.) Deux temps :
##  1. un front de braise parcourt son corps et le change (par-dessus sa matière : material_overlay) ;
##  2. le corps changé est rongé pour de bon, d'un côté d'abord (sa matière est remplacée :
##     material_override), pendant que la poussière s'envole dans le sens du souffle.
func mort(m: Node3D) -> void:
	var mg: Node = _mg()
	if mg == null or m == null or not is_instance_valid(m) or not m.is_inside_tree():
		return
	_compte("mort")
	var r: float = clampf(float(m.get("hit_radius")) if m.get("hit_radius") != null else 0.5, 0.25, 3.0)
	var h: float = clampf(float(m.get("hit_height")) if m.get("hit_height") != null else 1.0, 0.3, 6.0)
	var etat: String = _etat(m)
	# la lueur du front, ce qu'il laisse derrière lui, la force des veines de lumière
	var lueur := Color(1.0, 0.8, 0.5)
	var reste := Color(1.0, 0.93, 0.78)
	var veines: float = 0.3
	if etat == "feu":
		lueur = Color(1.0, 0.45, 0.1)
		reste = Color(0.07, 0.05, 0.045)
		veines = 1.0
	elif etat == "gel":
		lueur = Color(0.6, 0.85, 1.0)
		reste = Color(0.8, 0.92, 1.0)
		veines = 0.5
	var mats: Array = []
	for nom in ["consume", "cendre"]:
		var mat := ShaderMaterial.new()
		mat.shader = _shader(nom)
		mat.set_shader_parameter("bruit", mg.bruit)
		mat.set_shader_parameter("lueur", Vector3(lueur.r, lueur.g, lueur.b))
		mat.set_shader_parameter("reste", Vector3(reste.r, reste.g, reste.b))
		mat.set_shader_parameter("veines", veines)
		mat.set_shader_parameter("t", 0.0)
		mats.append(mat)
	var voile: ShaderMaterial = mats[0]
	var cendre: ShaderMaterial = mats[1]
	var corps: Array = m.find_children("*", "MeshInstance3D", true, false)
	for mi in corps:
		(mi as MeshInstance3D).material_overlay = voile
	# (un ennemi gelé ne tombe pas : il se brise presque tout de suite)
	var gel: bool = etat == "gel"
	var tw := m.create_tween()
	tw.tween_interval(0.12 if gel else 0.5)
	tw.tween_property(voile, "shader_parameter/t", 1.0, 0.3 if gel else 0.55)
	tw.tween_callback(_partir.bind(m, corps, cendre, r, h, lueur, etat))
	tw.tween_property(cendre, "shader_parameter/t", 1.0, 0.55 if gel else 0.85)
	tw.tween_callback(_cacher.bind(corps))
	dernier["mort"] = [voile, corps.size(), etat, cendre]


## Le second temps : le corps changé s'en va.
func _partir(m: Variant, corps: Array, cendre: ShaderMaterial, r: float, h: float, lueur: Color, etat: String) -> void:
	if m == null or not is_instance_valid(m) or not (m as Node3D).is_inside_tree():
		return
	var bete: Node3D = m
	var a: float = _rng.randf() * TAU
	var souffle := Vector3(cos(a), 0.5, sin(a)).normalized()
	cendre.set_shader_parameter("centre", bete.global_position + Vector3.UP * minf(h * 0.35, 0.6))
	cendre.set_shader_parameter("souffle", souffle)
	cendre.set_shader_parameter("rayon", maxf(r, h * 0.5))
	for mi in corps:
		if is_instance_valid(mi):
			(mi as MeshInstance3D).material_override = cendre
			(mi as MeshInstance3D).material_overlay = null
	_poussiere(bete, r, h, lueur, etat, souffle)


func _cacher(corps: Array) -> void:
	for mi in corps:
		if is_instance_valid(mi):
			(mi as MeshInstance3D).visible = false


## La poussière de lumière qui quitte le corps, emportée dans le sens du souffle.
func _poussiere(corps: Node3D, r: float, h: float, lueur: Color, etat: String, souffle: Vector3) -> void:
	var mg: Node = _mg()
	if mg == null:
		return
	var at: Vector3 = corps.global_position + Vector3.UP * minf(h * 0.35, 0.6)
	var clair: Color = lueur.lerp(Color(1, 1, 1), 0.6)
	var objets: Array = []
	objets.append(mg._gerbe(at, {"n": int(clampf(40.0 + r * 40.0, 44.0, 120.0)), "vie": 1.7, "explo": 0.45, "vers": souffle,
		"proc": mg._proc("mort_poussiere:%s:%.1f" % [etat, snappedf(r, 0.3)], {"dir": Vector3.FORWARD, "ouverture": 55.0, "v0": 0.4, "v1": 2.0, "frein": 1.0,
			"poids": Vector3(0, 0.9, 0), "s0": 0.06, "s1": 0.17, "boite": Vector3(r * 0.8, minf(h * 0.3, 0.5), r * 0.8), "hasard": 0.5,
			"tourbillon": 2.8, "grain": 1.8, "emprise": 0.45,
			"couleurs": [Color(clair.r, clair.g, clair.b, 1), Color(lueur.r, lueur.g, lueur.b, 1), Color(lueur.r, lueur.g, lueur.b, 0.7), Color(lueur.r * 0.5, lueur.g * 0.4, lueur.b * 0.4, 0)]}),
		"mat": mg._mat_paillette() if etat == "gel" else mg._mat_braise()}))
	if etat == "feu":
		# la cendre et la fumée
		objets.append(mg._gerbe(at, {"n": 7, "vie": 2.2, "explo": 0.6,
			"proc": mg._proc("mort_fumee:%.1f" % snappedf(r, 0.3), {"ouverture": 40.0, "v0": 0.5, "v1": 1.4, "frein": 1.0, "poids": Vector3(0, 0.9, 0), "s0": 0.8 + r, "s1": 1.3 + r,
				"courbe": [[0.0, 0.4], [0.3, 0.9], [1.0, 1.5]], "rayon": r * 0.6, "hasard": 0.3, "tourbillon": 1.0, "grain": 3.0, "emprise": 0.2,
				"couleurs": [Color(1, 1, 1, 0.8), Color(1, 1, 1, 0.6), Color(1, 1, 1, 0)]}),
			"mat": mg._mat("fumee_explosion", "fumee_bouffee", {"bruit": mg.bruit, "opacite": 0.72, "lueur_force": 2.2})}))
	elif etat == "gel":
		mg.eclats_glace(at)
	objets.append(mg._lumiere(at + Vector3.UP * 0.3, lueur, 2.2, 4.0 + r, 1.0))
	dernier["poussiere"] = objets


# =================================================================== au chargement

## Chaque matière est montrée une fois, loin sous le monde : la carte graphique prépare ses programmes
## d'avance (sinon le tout premier coup ferait une petite saccade).
func prechauffer() -> void:
	if _chauffe or not pret():
		return
	_chauffe = true
	var loin := Vector3(0, -3000, 30)
	for item in ["", "epee", "epee_naine", "epee_nuees", "trident_marees", "lame_coeur", "baton_sorcier"]:
		impact(loin, item == "epee", item, loin + Vector3(0, 0, 1))
	lame(loin, Vector3.FORWARD, "epee")
	tourbillon(loin, "epee")
	onde_sol(loin, 2.0)
	var bidon := MeshInstance3D.new()
	bidon.mesh = _quad
	var hote := Node3D.new()
	add_child(hote)
	hote.global_position = loin
	hote.add_child(bidon)
	mort(hote)
	# (les deux temps de la mort durent deux secondes : le ménage vient après)
	get_tree().create_timer(3.0).timeout.connect(_prechauffe_finie.bind(hote))


func _prechauffe_finie(hote: Variant) -> void:
	if hote != null and is_instance_valid(hote):
		(hote as Node).queue_free()
	# (la préparation ne compte pas comme des coups)
	lances.clear()
	dernier.clear()
	prechauffe = true
