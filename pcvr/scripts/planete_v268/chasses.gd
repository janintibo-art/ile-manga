extends Node3D
## V275 : les chasses du large de Maréa. Le jour, au-dessus des grands fonds, un banc de petits poissons remonte,
## les chasseurs du large (bonites, thons, coryphènes, maquereaux) le poursuivent, et les oiseaux de mer plongent
## dessus : de loin, on voit les oiseaux tourner et piquer, l'eau qui bouillonne, des poissons qui sautent. Une
## ligne dans la chasse : ça mord bien plus vite (fishing_v32), et ce sont les chasseurs du large qui mordent
## (peche_marea.poids_especes). Le banc finit par plonger (quelques prises, ou le temps) ; une autre chasse se lève
## ailleurs. Deux chasses au plus autour du joueur ; aucune la nuit (les oiseaux dorment).

const Peche = preload("res://scripts/planete_v268/peche_marea.gd")

const NB: int = 2
const RAYON_BANC: float = 16.0          # le banc, sous les oiseaux
const PRES: float = 22.0                # une ligne à moins de ça du milieu : dans la chasse
const OISEAUX: int = 9
const MER: float = -0.42

var main: Node
var monde: Node3D                      # marea.gd
var centre: Vector3
var chasses: Array = []                # {pos, cap, vie, prises, max, mm, oiseaux: [{a, r, h, w, ph, pl}], sauteurs: [{n, t, de, a}], dit}
var _rng := RandomNumberGenerator.new()
var _mesh: ArrayMesh
var _mat: ShaderMaterial
var _clock: float = 0.0
var _nouvelle_dans: float = 3.0
var _bouillon: float = 0.0
var _cri: float = 0.0
var _dit_clock: float = 0.0


func setup(m: Node, mo: Node3D, c: Vector3) -> void:
	main = m
	monde = mo
	centre = c
	name = "Chasses_marea_v275"
	_rng.seed = 2750
	_mesh = _oiseau()
	_mat = ShaderMaterial.new()
	_mat.shader = _shader()


## La part de la journée : pas de chasse la nuit.
func _de_jour() -> bool:
	var t56: Node = main.get("temps_v56") if main != null else null
	return t56 == null or Peche.moment(float(t56.hour)) != "nuit"


## Une ligne ici est-elle dans une chasse ?
func dans(p: Vector3) -> bool:
	return _chasse_a(p) >= 0


func _chasse_a(p: Vector3) -> int:
	for i in range(chasses.size()):
		var c: Dictionary = chasses[i]
		var q: Vector3 = c["pos"]
		if Vector2(p.x - q.x, p.z - q.z).length() < PRES:
			return i
	return -1


## Une prise dans la chasse : au bout de quelques-unes, le banc plonge et les oiseaux s'en vont.
func prise(p: Vector3) -> void:
	var i: int = _chasse_a(p)
	if i < 0:
		return
	var c: Dictionary = chasses[i]
	c["prises"] = int(c["prises"]) + 1
	if int(c["prises"]) >= int(c["max"]) and float(c["vie"]) > 10.0:
		c["vie"] = 10.0
		if monde != null:
			monde.dire("Le banc plonge : les oiseaux se dispersent. Une autre chasse se lèvera ailleurs.", 5.0)


## (le testeur, les vues du studio) une chasse ici, tout de suite.
func forcer(p: Vector3) -> void:
	_nouvelle_ici(Vector3(p.x, MER, p.z))


# =================================================================== chaque image

func tick(delta: float, p: Vector3) -> void:
	if not visible:
		return
	_clock += delta
	_dit_clock = maxf(_dit_clock - delta, 0.0)
	var jour: bool = _de_jour()
	for i in range(chasses.size() - 1, -1, -1):
		var c: Dictionary = chasses[i]
		c["vie"] = float(c["vie"]) - delta * (6.0 if not jour else 1.0)
		var q: Vector3 = c["pos"]
		if float(c["vie"]) <= 0.0 or Vector2(p.x - q.x, p.z - q.z).length() > 950.0:
			_finir(i)
			continue
		# le banc dérive doucement (il reste au large)
		var dir := Vector3(cos(float(c["cap"])), 0.0, sin(float(c["cap"])))
		var nq: Vector3 = q + dir * 0.6 * delta
		if Peche.ou(centre, nq)[0] != "large" or (monde != null and not monde.navigable(nq)):
			c["cap"] = float(c["cap"]) + PI * 0.7
		else:
			c["pos"] = nq
		_animer(c, delta, p)
	if jour and chasses.size() < NB:
		_nouvelle_dans -= delta
		if _nouvelle_dans <= 0.0:
			_nouvelle_dans = _rng.randf_range(20.0, 45.0)
			_nouvelle(p)


func _nouvelle(p: Vector3) -> void:
	for essai in range(14):
		var a: float = _rng.randf() * TAU
		var d: float = _rng.randf_range(140.0, 420.0)
		var q: Vector3 = Vector3(p.x + cos(a) * d, MER, p.z + sin(a) * d)
		if monde != null and not monde.navigable(q):
			continue
		if Peche.ou(centre, q)[0] != "large":
			continue
		var loin: bool = true
		for c in chasses:
			if (c["pos"] as Vector3).distance_to(q) < 200.0:
				loin = false
		if loin:
			_nouvelle_ici(q)
			return


func _nouvelle_ici(q: Vector3) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _mesh
	mm.instance_count = OISEAUX
	var mi := MultiMeshInstance3D.new()
	mi.name = "Oiseaux_chasse"
	mi.multimesh = mm
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.top_level = true                 # (les oiseaux sont placés dans le repère du monde)
	add_child(mi)
	mi.transform = Transform3D.IDENTITY
	var oiseaux: Array = []
	for k in range(OISEAUX):
		oiseaux.append({"a": _rng.randf() * TAU, "r": _rng.randf_range(4.0, RAYON_BANC), "h": _rng.randf_range(5.0, 13.0),
			"w": _rng.randf_range(0.35, 0.7) * (1.0 if _rng.randf() < 0.5 else -1.0), "ph": _rng.randf(), "pl": -_rng.randf_range(0.0, 9.0), "p": q})
	var sauteurs: Array = []
	for k2 in range(2):
		var n: Node3D = main.inventory_v28.make_model("bonite") if main != null and main.get("inventory_v28") != null else Node3D.new()
		n.name = "Sauteur_chasse"
		n.top_level = true
		n.visible = false
		add_child(n)
		sauteurs.append({"n": n, "t": -_rng.randf_range(0.0, 2.0), "de": q, "a": q})
	chasses.append({"pos": q, "cap": _rng.randf() * TAU, "vie": _rng.randf_range(240.0, 420.0), "prises": 0, "max": _rng.randi_range(3, 5),
		"mm": mi, "oiseaux": oiseaux, "sauteurs": sauteurs, "dit": false})


func _finir(i: int) -> void:
	var c: Dictionary = chasses[i]
	(c["mm"] as Node).queue_free()
	for s in c["sauteurs"]:
		(s["n"] as Node).queue_free()
	chasses.remove_at(i)


func _animer(c: Dictionary, delta: float, joueur: Vector3) -> void:
	var q: Vector3 = c["pos"]
	var loin: float = Vector2(joueur.x - q.x, joueur.z - q.z).length()
	var mi: MultiMeshInstance3D = c["mm"]
	mi.visible = loin < 700.0
	if not mi.visible:
		return
	var mm: MultiMesh = mi.multimesh
	var oiseaux: Array = c["oiseaux"]
	for k in range(oiseaux.size()):
		var o: Dictionary = oiseaux[k]
		o["a"] = float(o["a"]) + float(o["w"]) * delta
		var a: float = float(o["a"])
		var h: float = float(o["h"])
		var ailes: float = 1.0
		# le plongeon : il replie les ailes, pique dans l'eau (une gerbe), et remonte en battant fort
		o["pl"] = float(o["pl"]) + delta
		var pl: float = float(o["pl"])
		if pl > 0.0:
			if pl < 0.55:
				h = lerpf(h, -0.2, pl / 0.55)
				ailes = 0.0
			elif pl < 2.2:
				if float(o.get("gerbe", 0.0)) < 0.5 and loin < 220.0:
					o["gerbe"] = 1.0
					_gerbe(Vector3(q.x + cos(a) * float(o["r"]), MER, q.z + sin(a) * float(o["r"])))
				h = lerpf(-0.2, h, (pl - 0.55) / 1.65)
				ailes = 1.6
			else:
				o["pl"] = -_rng.randf_range(4.0, 11.0)
				o["gerbe"] = 0.0
		var pos := Vector3(q.x + cos(a) * float(o["r"]), MER + h, q.z + sin(a) * float(o["r"]))
		o["p"] = pos
		# il vole le long de son cercle (la tête en avant : -Z), penché dans le virage
		var sens: float = signf(float(o["w"]))
		var tang := Vector3(-sin(a), 0.0, cos(a)) * sens
		var cap: float = atan2(-tang.x, -tang.z)
		var bas: Basis = Basis(Vector3.UP, cap) * Basis(Vector3.BACK, -0.35 * sens)
		if pl > 0.0 and pl < 0.55:
			bas = Basis(Vector3.UP, cap) * Basis(Vector3.RIGHT, -1.25)
		mm.set_instance_transform(k, Transform3D(bas, pos))
		mm.set_instance_custom_data(k, Color(float(o["ph"]), ailes, 0.0, 0.0))
	# l'eau bouillonne, des poissons sautent, les oiseaux crient (de près)
	if loin < 200.0:
		_bouillon -= delta
		if _bouillon <= 0.0:
			_bouillon = 0.09 if loin < 120.0 else 0.25
			var a2: float = _rng.randf() * TAU
			var r2: float = sqrt(_rng.randf()) * RAYON_BANC * 0.8
			_gerbe(Vector3(q.x + cos(a2) * r2, MER, q.z + sin(a2) * r2), false)
		_cri -= delta
		if _cri <= 0.0 and loin < 150.0:
			_cri = _rng.randf_range(2.5, 6.0)
			if main != null and main.has_method("sfx"):
				main.sfx("mouette_cri", q + Vector3(0, 8.0, 0), -2.0)
		if not bool(c["dit"]) and _dit_clock <= 0.0 and monde != null:
			c["dit"] = true
			_dit_clock = 180.0
			monde.dire("Des oiseaux plongent au large : une chasse ! Le banc est dessous : ça va mordre.", 5.0)
	for s in c["sauteurs"]:
		var n: Node3D = s["n"]
		if loin > 200.0:
			n.visible = false
			continue
		s["t"] = float(s["t"]) + delta
		var t: float = float(s["t"])
		if t < 0.0:
			n.visible = false
			continue
		if not n.visible:
			var a3: float = _rng.randf() * TAU
			var r3: float = sqrt(_rng.randf()) * RAYON_BANC * 0.7
			var de: Vector3 = Vector3(q.x + cos(a3) * r3, MER, q.z + sin(a3) * r3)
			var cap3: float = _rng.randf() * TAU
			s["de"] = de
			s["a"] = de + Vector3(cos(cap3), 0.0, sin(cap3)) * _rng.randf_range(1.2, 2.4)
			n.visible = true
		var u: float = t / 0.7
		var p0: Vector3 = (s["de"] as Vector3).lerp(s["a"], u)
		p0.y = MER + sin(u * PI) * 0.9
		n.global_position = p0
		var d3: Vector3 = (s["a"] as Vector3) - (s["de"] as Vector3)
		# (la tête du modèle vers -X)
		n.rotation = Vector3(0.0, atan2(d3.z, -d3.x), (u - 0.5) * 1.6)
		if u >= 1.0:
			_gerbe(s["a"], false)
			n.visible = false
			s["t"] = -_rng.randf_range(0.4, 2.5)


func _gerbe(p: Vector3, son: bool = true) -> void:
	if main == null:
		return
	if main.get("combat_v28") != null:
		main.combat_v28.puff(p + Vector3.UP * 0.05, Color(0.88, 0.94, 1.0))
	if son and main.has_method("sfx"):
		main.sfx("plouf", p, -6.0)


# =================================================================== l'oiseau

## Un oiseau de mer (envergure 1,3 m) : corps blanc, dos et bouts d'ailes gris ardoise, bec jaune. Tête vers -Z.
func _oiseau() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var blanc := Color(0.95, 0.95, 0.93)
	var gris := Color(0.62, 0.66, 0.7)
	var noir := Color(0.12, 0.12, 0.14)
	var bec := Color(0.95, 0.72, 0.2)
	# le corps : un fuseau à 6 faces
	var nez := Vector3(0, 0.0, -0.28)
	var queue := Vector3(0, 0.0, 0.26)
	var anneau: Array = []
	for k in range(6):
		var a: float = TAU * k / 6.0
		anneau.append(Vector3(cos(a) * 0.065, sin(a) * 0.06, -0.02))
	for k2 in range(6):
		var a0: Vector3 = anneau[k2]
		var a1: Vector3 = anneau[(k2 + 1) % 6]
		var col: Color = gris if a0.y + a1.y > 0.05 else blanc
		_tri(st, nez, a1, a0, col)
		_tri(st, a0, a1, queue, col)
	# le bec
	_tri(st, nez, nez + Vector3(0.012, -0.008, -0.07), nez + Vector3(-0.012, -0.008, -0.07), bec)
	# la queue
	_tri(st, queue, queue + Vector3(0.07, 0.0, 0.1), queue + Vector3(-0.07, 0.0, 0.1), blanc)
	# les ailes (deux pans chacune : le bras, la main aux bouts noirs), un peu relevées
	for sx in [-1.0, 1.0]:
		var e0 := Vector3(0.05 * sx, 0.02, -0.07)
		var e1 := Vector3(0.05 * sx, 0.02, 0.06)
		var m0 := Vector3(0.36 * sx, 0.06, -0.05)
		var m1 := Vector3(0.36 * sx, 0.06, 0.07)
		var b0 := Vector3(0.65 * sx, 0.03, 0.03)
		_quad(st, e0, m0, m1, e1, gris)
		_tri(st, m0, b0, m1, noir)
	st.generate_normals()
	return st.commit()


func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	for v in [a, b, c]:
		st.set_color(col)
		st.add_vertex(v)


func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	_tri(st, a, b, c, col)
	_tri(st, a, c, d, col)


## Les ailes battent (repliées pendant le plongeon : la donnée de l'instance, y = 0). Les couleurs viennent de la
## forme (un MultiMesh sans couleurs d'instance ne transmet pas celles des sommets) : dos et dessus des ailes gris
## perle, ventre et dessous des ailes blancs, bouts des ailes noirs, bec jaune.
func _shader() -> Shader:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled;
varying vec3 lp;
void vertex() {
	lp = VERTEX;
	float bras = max(abs(VERTEX.x) - 0.05, 0.0);
	float battre = sin(TIME * 9.0 + INSTANCE_CUSTOM.x * 6.2832) * INSTANCE_CUSTOM.y;
	VERTEX.y += battre * bras * 0.75;
	VERTEX.x *= mix(0.35, 1.0, clamp(INSTANCE_CUSTOM.y, 0.0, 1.0));
}
void fragment() {
	vec3 nw = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	vec3 blanc = vec3(0.95, 0.95, 0.93);
	vec3 gris = vec3(0.62, 0.66, 0.7);
	vec3 c = blanc;
	if (lp.z < -0.285) {
		c = vec3(0.95, 0.72, 0.2);
	} else if (abs(lp.x) > 0.37) {
		c = vec3(0.12, 0.12, 0.14);
	} else if (abs(lp.x) > 0.07) {
		c = nw.y > 0.0 ? gris : blanc;
	} else if (lp.y > 0.02 && lp.z < 0.26) {
		c = gris;
	}
	ALBEDO = c;
	ROUGHNESS = 0.85;
	BACKLIGHT = vec3(0.35);
}
"""
	return sh
