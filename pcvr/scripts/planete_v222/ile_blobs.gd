extends Node3D
## V257 : Haute-Gelée, l'île du royaume des Blobs, qui flotte à 430 m au-dessus du cratère des Arrivées
## d'Ysmara : on la voit de partout, personne n'y est jamais monté. Un plateau d'herbe tendre posé sur une
## montagne renversée (de la roche mauve en strates, des cristaux qui luisent la nuit), des nuages qui
## l'entourent, des îlots qui flottent autour.
##  - au milieu, la place de la Grande Gelée : la fontaine et la statue d'or du roi Gloup XIV ; l'eau de la
##    fontaine part par trois rigoles et tombe dans le vide en trois cascades qui deviennent nuage ;
##  - autour, douze maisons en goutte (la forme des Blobs), quatre boutiques : la confiserie « À la Gelée
##    Royale », la chapellerie, la Poste des Nuages, la Bibliothèque des Bulles ;
##  - au nord, le palais du roi : un grand dôme bleu roi et or, ses deux petits dômes, ses flèches, sa
##    grille, ses jardins (V258 : palais_v258.gd — le pavillon d'entrée, la grande porte, la salle du trône,
##    et dessous, dans la roche, la salle des Anciens) ;
##  - au sud, le cercle de lumière du téléporteur, au bord de l'île : on arrive là, on repart de là ;
##  - trois belvédères au bord du vide, une balustrade blanche tout autour ;
##  - V261 : trois îles-quartiers et leurs ponts (quartiers_v261.gd) ; V262 : l'avenue des Processions,
##    l'Opéra de la Gelée, le musée de la dynastie, l'Académie royale et son observatoire (monuments_v262.gd) ;
##    V263 : le Corps de garde (la relève), le kiosque et les lampions (la fête), le Jardin des Jeux (cour_v263.gd).
##    V264 : le Port des Nuages et l'allée des Ambassades, au bord ouest (port_v264.gd).
## Tout est construit ici, en quelques maillages (un par matière). Ce script donne aussi aux habitants leurs
## chemins (points, graph), leurs places (spots) et leurs portes (maisons), comme les autres villes.

const Decor = preload("res://scripts/planete_v222/decor.gd")
const Outils = preload("res://scripts/planete_v222/rover.gd")
const Blob = preload("res://scripts/pnj/pnj_blob_v257.gd")
const Palais = preload("res://scripts/planete_v222/palais_v258.gd")
const Quartiers = preload("res://scripts/planete_v222/quartiers_v261.gd")
const Monuments = preload("res://scripts/planete_v222/monuments_v262.gd")
const Cour = preload("res://scripts/planete_v222/cour_v263.gd")
const Port = preload("res://scripts/planete_v222/port_v264.gd")
const LOCAL := Vector3(-70.0, 0.0, -150.0)       # par rapport au centre d'Ysmara
const ALT := 430.0                               # la hauteur de l'île (au-dessus du centre d'Ysmara)
const RAYON := 150.0
const FOND := 175.0                              # la profondeur de la montagne renversée
const CASCADES := [0.0, PI, 0.785]               # les trois rigoles (l'angle : 0 vers l'est, PI/2 vers le sud)
const BOUTIQUES := [[1.05, "confiserie"], [2.1, "chapellerie"], [-2.6, "poste"], [-0.55, "bibliotheque"]]
const MAISONS := [0.32, 0.56, 1.0, 1.27, 1.95, 2.27, 2.57, 2.86, -2.86, -2.56, -0.8, -0.3]
const PROPRIETAIRES := ["gelon", "gelbert", "flan", "mousse", "pectine", "agar", "gommette", "colloide", "glucose", "glycerine", "nappage", "bulle"]
const PASTELS := [Color(1.0, 0.72, 0.82), Color(0.72, 0.85, 1.0), Color(0.78, 1.0, 0.82), Color(1.0, 0.9, 0.62), Color(0.86, 0.76, 1.0),
	Color(1.0, 0.8, 0.66), Color(0.7, 0.96, 0.96), Color(0.98, 0.98, 0.84)]

var sol: Node
var centre := Vector3.ZERO                        # le milieu de la place (monde), au niveau de l'herbe
var points: Dictionary = {}
var graph: Dictionary = {}
var spots: Dictionary = {}
var doors: Dictionary = {}
var objets: Dictionary = {}
var maisons: Array = []                           # {nom, pos, face}
var portes_v257: Array = []                       # les boutiques où l'on entre (pour maisons_v81)
var arrivee := Vector3.ZERO                       # là où l'on arrive par le téléporteur
var palais := Vector3.ZERO                        # le milieu du grand dôme du palais
var grille := Vector3.ZERO                        # devant la grille du palais
var cascades: Array = []                          # [MeshInstance3D]
var ilots: Array = []                             # [nœud, y, phase]
var nuages: Array = []                            # [MeshInstance3D]
var construite: bool = false
var _st: Dictionary = {}
var _mats: Dictionary = {}
var _nuit_mats: Array = []
var _lampes: Array = []
var _eau: ShaderMaterial
var _nuage_mat: StandardMaterial3D
var _rng := RandomNumberGenerator.new()
var _corps: StaticBody3D                          # toutes les collisions de l'île (un seul corps)
var _arbres: Array = []                           # [pied, taille, couleur]
var _fleurs: Array = []                           # [pied, couleur, taille]
var etapes_ms: Array = []                         # ce que coûte chaque morceau de la construction (ms)
var palais_v258: Node3D                           # V258 : le palais (dehors, dedans) et la salle des Anciens
var quartiers_v261: Node3D                        # V261 : les trois îles-quartiers, leurs ponts (quartiers_v261.gd)
var monuments_v262: Node3D                        # V262 : l'avenue des Processions, l'Opéra, le musée, l'Académie (monuments_v262.gd)
var cour_v263: Node3D                             # V263 : le Corps de garde, la relève, la fête, le Jardin des Jeux (cour_v263.gd)
var port_v264: Node3D                             # V264 : le Port des Nuages, les bulles, les ambassades (port_v264.gd)
var _t: float = 0.0


## Un point de l'île : x vers l'est, z vers le sud (m), à « dy » au-dessus de l'herbe.
func W(x: float, z: float, dy: float = 0.0) -> Vector3:
	return centre + Vector3(x, dy, z)


## Pareil, par un angle (0 : l'est, PI/2 : le sud) et un rayon.
func A(a: float, r: float, dy: float = 0.0) -> Vector3:
	return W(cos(a) * r, sin(a) * r, dy)


## Le bord de l'île à l'angle « a » (m du milieu).
static func bord(a: float) -> float:
	return RAYON + 7.0 * sin(3.0 * a + 0.5) + 4.0 * sin(5.0 * a + 1.3) + 3.0 * sin(9.0 * a + 2.1)


func _pt(nom: String, p: Vector3) -> String:
	points[nom] = p
	return nom


func _link(a: String, b: String) -> void:
	if a == b or not points.has(a) or not points.has(b):
		return
	if not graph.has(a):
		graph[a] = []
	if not graph.has(b):
		graph[b] = []
	if not (graph[a] as Array).has(b):
		graph[a].append(b)
	if not (graph[b] as Array).has(a):
		graph[b].append(a)


func _proche(p: Vector3) -> String:
	var best: String = ""
	var bd: float = INF
	for k in points:
		if str(k).begins_with("s_"):
			continue
		var d: float = (points[k] as Vector3).distance_to(p)
		if d < bd:
			bd = d
			best = str(k)
	return best


func _spot(nom: String, pos: Vector3, face: Vector3, pose: String, noeud: String = "") -> void:
	face.y = 0.0
	var voisin: String = noeud if noeud != "" and points.has(noeud) else _proche(pos)
	var ici: String = _pt("s_" + nom, Vector3(pos.x, centre.y + 0.05, pos.z))
	_link(ici, voisin)
	spots[nom] = {"pos": Vector3(pos.x, centre.y, pos.z), "face": face.normalized() if face.length() > 0.01 else Vector3(0, 0, 1), "pose": pose, "node": ici}


# =================================================================== les matières, les maillages

func _outil(cle: String) -> SurfaceTool:
	if not _st.has(cle):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		# (une normale dès le départ : les outils partagés en posent, generate_normals les refait)
		st.set_normal(Vector3.UP)
		_st[cle] = st
	return _st[cle]


func _matieres() -> void:
	_mats = {
		"roche": Decor._mat(Color(1, 1, 1), 0.9),
		"herbe": Decor._mat(Color(1, 1, 1), 0.95),
		"pave": Decor._mat(Color(1, 1, 1), 0.75),
		"pierre": Decor._mat(Color(1, 1, 1), 0.6),
		"maison": Decor._mat(Color(1, 1, 1), 0.18),
		"bois": Decor._mat(Color(1, 1, 1), 0.85),
		"toile": Decor._mat(Color(1, 1, 1), 0.85),
		"or": Decor._mat(Color(1, 1, 1), 0.28, Color(0, 0, 0), 0.0, 0.85),
		"pompon": Decor._mat(Color(1, 1, 1), 0.7),
		"haie": Decor._mat(Color(1, 1, 1), 0.9),
		"cristal": Decor._mat(Color(1, 1, 1), 0.12, Color(0.8, 0.6, 1.0), 0.5),
		"vitre": Decor._mat(Color(1.0, 0.92, 0.7), 0.3, Color(1.0, 0.85, 0.55), 0.4),
		"ampoule": Decor._mat(Color(1.0, 0.95, 0.8), 0.2, Color(1.0, 0.88, 0.6), 0.6),
		"rune": Decor._mat(Color(0.6, 0.95, 1.0), 0.2, Color(0.45, 0.9, 1.0), 1.2),
		# V258 : le marbre (le sol du palais, celui de la salle des Anciens), les murs de dedans, le noir
		"marbre": Decor._mat(Color(1, 1, 1), 0.16),
		"interieur": Decor._mat(Color(1, 1, 1), 0.55),
		"noir": Decor._mat(Color(0, 0, 0), 1.0),
		# V261 : la gelée (les parapets des ponts, la voûte de la Halle, les fontaines) : brillante, un peu
		# transparente (l'alpha des sommets), elle luit doucement la nuit
		"gelee": Decor._mat(Color(1, 1, 1), 0.06, Color(1.0, 0.85, 0.95), 0.12),
	}
	var gelee: StandardMaterial3D = _mats["gelee"]
	gelee.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gelee.metallic_specular = 0.9
	gelee.rim_enabled = true
	gelee.rim = 0.4
	var marbre: StandardMaterial3D = _mats["marbre"]
	marbre.metallic_specular = 0.7
	marbre.clearcoat_enabled = true
	marbre.clearcoat = 0.6
	(_mats["noir"] as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for k in ["maison"]:
		var m: StandardMaterial3D = _mats[k]
		m.metallic_specular = 0.8
		m.clearcoat_enabled = true
		m.clearcoat = 0.8
		m.cull_mode = BaseMaterial3D.CULL_BACK
	(_mats["cristal"] as StandardMaterial3D).rim_enabled = true
	(_mats["cristal"] as StandardMaterial3D).rim = 0.5
	_nuit_mats = [[_mats["cristal"], 0.5], [_mats["vitre"], 0.4], [_mats["ampoule"], 0.6], [_mats["rune"], 1.2], [_mats["gelee"], 0.12]]
	# l'eau qui coule (les rigoles, les cascades : le même dessin, qui descend le long de UV.y)
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, specular_schlick_ggx;
uniform float vitesse = 0.6;
uniform float fond = 0.0;     // 1 : une cascade (elle s'efface en bas, devient nuage)
uniform float nuit = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 uv = UV;
	float t = TIME * vitesse;
	float a = n(vec2(uv.x * 7.0, uv.y * 3.0 - t * 4.0)) * 0.6 + n(vec2(uv.x * 19.0, uv.y * 9.0 - t * 9.0)) * 0.4;
	float ecume = smoothstep(0.62, 0.9, a);
	vec3 c = mix(vec3(0.42, 0.72, 0.98), vec3(0.95, 0.98, 1.0), ecume * 0.8 + fond * uv.y * 0.6);
	c = mix(c, c * vec3(0.35, 0.4, 0.7), nuit * 0.6);
	ALBEDO = c;
	ROUGHNESS = 0.08;
	SPECULAR = 0.7;
	EMISSION = vec3(0.25, 0.55, 0.8) * nuit * 0.25 * (0.4 + ecume);
	float bords = smoothstep(0.0, 0.12, uv.x) * smoothstep(1.0, 0.88, uv.x);
	ALPHA = clamp((0.72 + ecume * 0.28) * mix(1.0, bords, fond) * (1.0 - fond * smoothstep(0.45, 1.0, uv.y)), 0.0, 1.0);
}
"""
	_eau = ShaderMaterial.new()
	_eau.shader = sh
	# les nuages : des ronds flous, blancs le jour, mauves la nuit
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0.92))
	g.set_color(1, Color(1, 1, 1, 0.0))
	g.add_point(0.55, Color(1, 1, 1, 0.55))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 128
	tex.height = 128
	_nuage_mat = StandardMaterial3D.new()
	_nuage_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_nuage_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_nuage_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_nuage_mat.albedo_texture = tex
	_nuage_mat.albedo_color = Color(1.0, 0.97, 1.0)
	_nuage_mat.billboard_keep_scale = true


func _boite(cle: String, c: Vector3, t: Vector3, col: Color, tour: float = 0.0) -> void:
	var st: SurfaceTool = _outil(cle)
	st.set_color(col)
	Outils.boite(st, c, t, Basis(Vector3.UP, tour))


func _tube(cle: String, a: Vector3, b: Vector3, r0: float, r1: float, col: Color, n: int = 8) -> void:
	var st: SurfaceTool = _outil(cle)
	st.set_color(col)
	Outils.tube(st, a, b, r0, r1, n)


func _boule(cle: String, c: Vector3, s: Vector3, col: Color, n: int = 8) -> void:
	Decor._boule(_outil(cle), c, s, n, col)


## Un disque à plat (au-dessus de « c »), de couleur « col » au milieu et « bord_c » au bord.
func _disque(cle: String, c: Vector3, r: float, col: Color, bord_c: Color = Color(-1, 0, 0), n: int = 24) -> void:
	var st: SurfaceTool = _outil(cle)
	var cb: Color = col if bord_c.r < 0.0 else bord_c
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		st.set_color(col)
		st.add_vertex(c)
		st.set_color(cb)
		st.add_vertex(c + Vector3(cos(a1) * r, 0, sin(a1) * r))
		st.set_color(cb)
		st.add_vertex(c + Vector3(cos(a0) * r, 0, sin(a0) * r))


## Un anneau à plat (entre r0 et r1).
func _anneau(cle: String, c: Vector3, r0: float, r1: float, col: Color, n: int = 32) -> void:
	var st: SurfaceTool = _outil(cle)
	st.set_color(col)
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		var p0: Vector3 = c + Vector3(cos(a0) * r0, 0, sin(a0) * r0)
		var p1: Vector3 = c + Vector3(cos(a1) * r0, 0, sin(a1) * r0)
		var q0: Vector3 = c + Vector3(cos(a0) * r1, 0, sin(a0) * r1)
		var q1: Vector3 = c + Vector3(cos(a1) * r1, 0, sin(a1) * r1)
		for v in [p0, q1, q0, p0, p1, q1]:
			st.add_vertex(v)


## Un rond debout (une porte, une fenêtre), face à « n ».
func _rond(cle: String, c: Vector3, n: Vector3, r: float, col: Color, etire: float = 1.0) -> void:
	var st: SurfaceTool = _outil(cle)
	n = n.normalized()
	var x: Vector3 = n.cross(Vector3.UP).normalized()
	st.set_color(col)
	for i in range(14):
		var a0: float = TAU * i / 14.0
		var a1: float = TAU * (i + 1) / 14.0
		for v in [c, c + x * cos(a0) * r + Vector3.UP * sin(a0) * r * etire, c + x * cos(a1) * r + Vector3.UP * sin(a1) * r * etire]:
			st.add_vertex(v)


## Une bande à plat de « a » à « b » (un chemin), large de « l ».
func _bande(cle: String, a: Vector3, b: Vector3, l: float, col: Color, dy: float = 0.03) -> void:
	var st: SurfaceTool = _outil(cle)
	var d: Vector3 = (b - a)
	d.y = 0.0
	var x: Vector3 = d.normalized().cross(Vector3.UP) * l * 0.5
	var p0: Vector3 = a + x + Vector3.UP * dy
	var p1: Vector3 = a - x + Vector3.UP * dy
	var q0: Vector3 = b + x + Vector3.UP * dy
	var q1: Vector3 = b - x + Vector3.UP * dy
	st.set_color(col)
	for v in [p0, q0, p1, p1, q0, q1]:
		st.add_vertex(v)


func _collision_cylindre(p: Vector3, r: float, h: float) -> void:
	var cs := CollisionShape3D.new()
	var cy := CylinderShape3D.new()
	cy.radius = r
	cy.height = h
	cs.shape = cy
	cs.position = p + Vector3.UP * h * 0.5
	_corps.add_child(cs)


func _collision_boite(c: Vector3, t: Vector3, tour: float) -> void:
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = t
	cs.shape = bx
	cs.position = c
	cs.rotation.y = tour
	_corps.add_child(cs)


func _lampe(p: Vector3, col: Color, portee: float) -> void:
	var l := OmniLight3D.new()
	l.light_color = col
	l.omni_range = portee
	l.light_energy = 0.0
	l.shadow_enabled = false
	l.visible = false
	add_child(l)
	l.position = p
	_lampes.append(l)


## Un réverbère : un pied sombre recourbé, une ampoule ronde qui luit.
func _reverbere(p: Vector3) -> void:
	_tube("pierre", p, p + Vector3(0, 3.2, 0), 0.07, 0.05, Color(0.22, 0.2, 0.3), 6)
	_tube("pierre", p + Vector3(0, 3.2, 0), p + Vector3(0.0, 3.5, 0.0), 0.05, 0.03, Color(0.22, 0.2, 0.3), 6)
	_boule("ampoule", p + Vector3(0, 3.75, 0), Vector3(0.32, 0.36, 0.32), Color(1.0, 0.95, 0.82))
	_boule("or", p + Vector3(0, 4.07, 0), Vector3(0.08, 0.08, 0.08), Color(1.0, 0.8, 0.3))


## Un arbre-pompon : un tronc fin, trois pompons de couleur (noté ici, dessiné avec les autres en une fois :
## _vegetation).
func _pompon(p: Vector3, taille: float, col: Color) -> void:
	_arbres.append([p, taille, col])
	_collision_cylindre(p, 0.25 * taille, 3.2 * taille)


## Une fleur (notée ici, dessinée avec les autres en une fois).
func _fleur(p: Vector3, col: Color, taille: float = 1.0) -> void:
	_fleurs.append([p, col, taille])


## Les arbres et les fleurs : un tronc, trois formes de pompons, une fleur, répétés (MultiMesh : peu à
## construire, peu à dessiner).
func _vegetation() -> void:
	var tr := SurfaceTool.new()
	tr.begin(Mesh.PRIMITIVE_TRIANGLES)
	tr.set_normal(Vector3.UP)
	tr.set_color(Color(0.55, 0.42, 0.5))
	Outils.tube(tr, Vector3.ZERO, Vector3(0.1, 3.3, 0.05), 0.18, 0.12, 6)
	tr.generate_normals()
	var tronc: ArrayMesh = tr.commit()
	var houppes: Array = []
	var r2 := RandomNumberGenerator.new()
	r2.seed = 2571
	for v in range(3):
		var hp := SurfaceTool.new()
		hp.begin(Mesh.PRIMITIVE_TRIANGLES)
		hp.set_normal(Vector3.UP)
		for k in range(3):
			var o := Vector3(r2.randf_range(-0.7, 0.7), 3.2 + k * 0.55, r2.randf_range(-0.5, 0.5))
			var sz: float = r2.randf_range(1.2, 1.7)
			Decor._boule(hp, o, Vector3(sz, sz * 0.85, sz), 10, Color(1, 1, 1).darkened(0.06 * (2 - k)))
		hp.generate_normals()
		houppes.append(hp.commit())
	var mat := Decor._mat(Color(1, 1, 1), 0.7)
	var mt := MultiMesh.new()
	mt.transform_format = MultiMesh.TRANSFORM_3D
	mt.mesh = tronc
	mt.instance_count = _arbres.size()
	var par: Array = [[], [], []]
	for i in range(_arbres.size()):
		var a: Array = _arbres[i]
		var xf := Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * float(a[1])), a[0])
		mt.set_instance_transform(i, xf)
		(par[i % 3] as Array).append([xf, a[2]])
	_multimesh("Arbres_troncs", mt, mat, true, 1500.0)
	for v2 in range(3):
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = houppes[v2]
		mm.instance_count = (par[v2] as Array).size()
		for j in range((par[v2] as Array).size()):
			mm.set_instance_transform(j, par[v2][j][0])
			mm.set_instance_color(j, par[v2][j][1])
		_multimesh("Arbres_pompons_%d" % v2, mm, mat, true, 1500.0)
	var fl := SphereMesh.new()
	fl.radius = 0.14
	fl.height = 0.2
	fl.radial_segments = 6
	fl.rings = 3
	var mf := MultiMesh.new()
	mf.transform_format = MultiMesh.TRANSFORM_3D
	mf.use_colors = true
	mf.mesh = fl
	mf.instance_count = _fleurs.size()
	for i2 in range(_fleurs.size()):
		var f: Array = _fleurs[i2]
		mf.set_instance_transform(i2, Transform3D(Basis.from_scale(Vector3(1.0, 0.8, 1.0) * float(f[2])), (f[0] as Vector3) + Vector3(0, 0.1, 0)))
		mf.set_instance_color(i2, f[1])
	var mfl := StandardMaterial3D.new()
	mfl.vertex_color_use_as_albedo = true
	mfl.roughness = 0.6
	_multimesh("Fleurs", mf, mfl, false, 400.0)


func _multimesh(nom: String, mm: MultiMesh, m: Material, ombre: bool, loin: float) -> void:
	var mi := MultiMeshInstance3D.new()
	mi.name = nom
	mi.multimesh = mm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = loin
	add_child(mi)


## Un banc de pierre blanche.
func _banc(c: Vector3, face: Vector3) -> void:
	var t: float = atan2(face.x, face.z)
	_boite("pierre", c + Vector3(0, 0.45, 0), Vector3(1.9, 0.12, 0.55), Color(0.96, 0.94, 0.98), t)
	_boite("pierre", c + Vector3(0, 0.2, 0) + Basis(Vector3.UP, t) * Vector3(0.75, 0, 0), Vector3(0.18, 0.4, 0.45), Color(0.9, 0.88, 0.94), t)
	_boite("pierre", c + Vector3(0, 0.2, 0) + Basis(Vector3.UP, t) * Vector3(-0.75, 0, 0), Vector3(0.18, 0.4, 0.45), Color(0.9, 0.88, 0.94), t)


# =================================================================== la construction (un morceau par appel)

var _etape: int = 0


var _t0_etape: int = 0


func construire_etape(s: Node) -> bool:
	if construite:
		return true
	_t0_etape = Time.get_ticks_usec()
	match _etape:
		0:
			sol = s
			_rng.seed = 2570
			centre = Vector3(sol.centre.x + LOCAL.x, sol.centre.y + ALT, sol.centre.z + LOCAL.z)
			_corps = StaticBody3D.new()
			_corps.name = "Ile_collisions"
			add_child(_corps)
			_matieres()
			# V261 : les quartiers sont connus dès le début (les avenues, les ouvertures des balustrades)
			quartiers_v261 = Quartiers.new()
			add_child(quartiers_v261)
			quartiers_v261.preparer(self)
			# V262 : les monuments aussi (les arbres et les mares les évitent)
			monuments_v262 = Monuments.new()
			add_child(monuments_v262)
			monuments_v262.preparer(self)
			# V263 : le Corps de garde, le kiosque, le Jardin des Jeux
			cour_v263 = Cour.new()
			add_child(cour_v263)
			cour_v263.preparer(self)
			# V264 : le Port des Nuages et l'allée des Ambassades (la balustrade s'y ouvre)
			port_v264 = Port.new()
			add_child(port_v264)
			port_v264.preparer(self)
			_ile()
		1:
			_cristaux_roche()
		2:
			_place()
			_rigoles()
		3:
			_maisons()
		4:
			_boutiques()
		5:
			_palais()
		6:
			_teleporteur()
			_belvederes()
		7:
			_balustrade()
		8:
			_chemins()
			_mares()
		9:
			_jardins()
		10:
			quartiers_v261.etape_iles()
		11:
			quartiers_v261.etape_ponts()
		12:
			quartiers_v261.etape_bulles()
		13:
			quartiers_v261.etape_marche()
		14:
			quartiers_v261.etape_artisans()
		15:
			monuments_v262.etape_avenue()
		16:
			monuments_v262.etape_opera_dehors()
		17:
			monuments_v262.etape_opera_dedans()
		18:
			monuments_v262.etape_musee_dehors()
		19:
			monuments_v262.etape_musee_dedans()
		20:
			monuments_v262.etape_academie()
		21:
			monuments_v262.etape_observatoire()
		22:
			cour_v263.etape_cour()
		23:
			cour_v263.etape_jeux()
		24:
			port_v264.etape_port()
		25:
			port_v264.etape_ambassades()
		26:
			_vegetation()
			_cascades()
			_nuages()
		27:
			_ilots()
		28:
			palais_v258.dedans()
		29:
			palais_v258.salle_construire()
		_:
			# (un maillage par image : generate_normals coûte)
			if not _st.is_empty():
				var cle: String = str(_st.keys()[0])
				# (V261 : « matière|quartier » : un maillage par quartier, la même matière)
				var base: String = cle.get_slice("|", 0)
				var st: SurfaceTool = _st[cle]
				st.generate_normals()
				var mi := MeshInstance3D.new()
				mi.name = "HauteGelee_" + cle.replace("|", "_")
				mi.mesh = st.commit()
				mi.material_override = _mats[base]
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if base in ["maison", "pierre", "or", "pompon", "haie", "bois", "toile", "marbre"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				# (l'île elle-même se voit de partout ; la ville, de près)
				mi.visibility_range_end = 0.0 if base in ["roche", "herbe", "cristal"] else 1500.0
				add_child(mi)
				_st.erase(cle)
				etapes_ms.append(["maillage_" + cle, float(Time.get_ticks_usec() - _t0_etape) / 1000.0])
				return false
			construite = true
	etapes_ms.append([_etape, float(Time.get_ticks_usec() - _t0_etape) / 1000.0])
	_etape += 1
	return construite


func construire(s: Node) -> void:
	while not construire_etape(s):
		pass


# =================================================================== l'île : l'herbe, la montagne renversée

func _ile() -> void:
	var n: int = 96
	# l'herbe : des anneaux du milieu jusqu'au bord (le bord suit bord(a))
	var rs: Array = [0.0, 0.06, 0.12, 0.18, 0.25, 0.32, 0.4, 0.48, 0.55, 0.62, 0.7, 0.76, 0.82, 0.87, 0.92, 0.96, 1.0]
	var herbe: SurfaceTool = _outil("herbe")
	for j in range(rs.size() - 1):
		for i in range(n):
			var a0: float = TAU * i / n
			var a1: float = TAU * (i + 1) / n
			var quad: Array = []
			for pr in [[a0, rs[j]], [a1, rs[j]], [a0, rs[j + 1]], [a1, rs[j + 1]]]:
				var a: float = pr[0]
				var r: float = float(pr[1]) * (bord(a) - 0.5)
				var v: float = sin(a * 7.0 + r * 0.05) * 0.5 + 0.5
				var v2: float = sin(a * 17.0 - r * 0.11 + 1.3) * sin(r * 0.07 + a * 3.0) * 0.5 + 0.5
				var col := Color(0.36, 0.64, 0.44).lerp(Color(0.56, 0.82, 0.55), v).lerp(Color(0.46, 0.7, 0.4), v2 * 0.6).lerp(Color(0.62, 0.8, 0.62), float(pr[1]) * 0.25)
				quad.append([Vector3(centre.x + cos(a) * r, centre.y, centre.z + sin(a) * r), col])
			for k in [0, 2, 1, 1, 2, 3]:
				herbe.set_color(quad[k][1])
				herbe.add_vertex(quad[k][0])
	# le bord : une lèvre de terre, puis la montagne renversée en strates, jusqu'à la pointe
	var roche: SurfaceTool = _outil("roche")
	var prof: Array = [0.0, 0.03, 0.08, 0.16, 0.27, 0.4, 0.53, 0.65, 0.76, 0.85, 0.92, 0.97, 1.0]
	var anneaux: Array = []
	for j in range(prof.size()):
		var d: float = float(prof[j])
		var ring: Array = []
		for i in range(n + 1):
			var a: float = TAU * float(i % n) / n
			var f: float = pow(1.0 - d, 1.35) if d > 0.0 else 1.0
			if j == 1:
				f = 0.995
			var bosse: float = 1.0 + (sin(a * 11.0 + d * 9.0) * 0.06 + sin(a * 23.0 - d * 17.0) * 0.035) * clampf(d * 4.0, 0.0, 1.0)
			var r: float = bord(a) * f * bosse
			var y: float = -d * FOND - (1.6 if j == 1 else 0.0)
			# (la pointe se tord un peu, comme une racine)
			var tord := Vector3(sin(d * 3.0) * 6.0, 0, cos(d * 2.0) * 4.0) * d
			ring.append(centre + Vector3(cos(a) * r, y, sin(a) * r) + tord)
		anneaux.append(ring)
	for j in range(prof.size() - 1):
		for i in range(n):
			var cols: Array = []
			for jj in [j, j + 1]:
				var d2: float = float(prof[jj])
				var strate: float = sin(d2 * 40.0 + float(i) * 0.05) * 0.5 + 0.5
				var c := Color(0.5, 0.36, 0.5).lerp(Color(0.66, 0.5, 0.66), strate).lerp(Color(0.32, 0.26, 0.42), d2 * 0.6)
				if jj <= 1:
					c = Color(0.45, 0.32, 0.26)
				cols.append(c)
			var p0: Vector3 = anneaux[j][i]
			var p1: Vector3 = anneaux[j][i + 1]
			var q0: Vector3 = anneaux[j + 1][i]
			var q1: Vector3 = anneaux[j + 1][i + 1]
			# (vu de dehors : sens des aiguilles d'une montre)
			for vc in [[p0, cols[0]], [p1, cols[0]], [q0, cols[1]], [q0, cols[1]], [p1, cols[0]], [q1, cols[1]]]:
				roche.set_color(vc[1])
				roche.add_vertex(vc[0])
	# le sol où l'on marche (l'herbe est plate). V261 : des secteurs qui suivent le bord, au lieu d'un grand
	# cylindre qui portait jusqu'à 16 m au-delà de la balustrade (là où partent maintenant les ponts)
	_sol_secteurs(centre, func(a: float) -> float: return bord(a) + 1.0, 96, 6.0)


## V261 : un sol plat (son dessus à la hauteur de « c ») fait de « n » secteurs en prisme, du milieu jusqu'à
## « rayon_de(angle) » ; épais de « ep ». Ils se chevauchent un peu (un rayon pile dans un joint passerait).
func _sol_secteurs(c: Vector3, rayon_de: Callable, n: int, ep: float) -> void:
	for i in range(n):
		var a0: float = TAU * i / n - 0.004
		var a1: float = TAU * (i + 1) / n + 0.004
		var r0: float = rayon_de.call(a0)
		var r1: float = rayon_de.call(a1)
		var pts := PackedVector3Array()
		for q in [c, c + Vector3(cos(a0) * r0, 0, sin(a0) * r0), c + Vector3(cos(a1) * r1, 0, sin(a1) * r1)]:
			pts.append(q)
			pts.append(q - Vector3(0, ep, 0))
		var cs := CollisionShape3D.new()
		var sh := ConvexPolygonShape3D.new()
		sh.points = pts
		cs.shape = sh
		_corps.add_child(cs)


## Des cristaux qui sortent de la roche, sous l'île (ils luisent la nuit).
func _cristaux_roche() -> void:
	var cristaux: SurfaceTool = _outil("cristal")
	for k in range(26):
		var a2: float = _rng.randf() * TAU
		var d3: float = _rng.randf_range(0.12, 0.8)
		var r2: float = bord(a2) * pow(1.0 - d3, 1.35) * 0.98
		var pied: Vector3 = centre + Vector3(cos(a2) * r2, -d3 * FOND, sin(a2) * r2)
		var dehors := Vector3(cos(a2), -0.6, sin(a2)).normalized()
		var col: Color = [Color(1.0, 0.5, 0.8), Color(0.4, 0.9, 1.0), Color(0.8, 0.6, 1.0)][k % 3]
		var tmp := SurfaceTool.new()
		tmp.begin(Mesh.PRIMITIVE_TRIANGLES)
		var taille: float = _rng.randf_range(5.0, 14.0)
		Decor._eclat_v235(tmp, _rng, Vector3.ZERO, dehors, 0.22 * taille, taille, 5)
		for m2 in range(3):
			var d4: Vector3 = (dehors + Vector3(_rng.randf_range(-0.6, 0.6), _rng.randf_range(-0.4, 0.4), _rng.randf_range(-0.6, 0.6))).normalized()
			Decor._eclat_v235(tmp, _rng, d4 * 0.5, d4, 0.12 * taille, taille * _rng.randf_range(0.35, 0.65), 4)
		var arr: Array = tmp.commit_to_arrays()
		var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var cs: PackedColorArray = arr[Mesh.ARRAY_COLOR]
		for i2 in range(vs.size()):
			var lum: float = (cs[i2].r + cs[i2].g + cs[i2].b) / 3.0
			cristaux.set_color(Color(col.r * (0.45 + lum * 0.7), col.g * (0.45 + lum * 0.7), col.b * (0.45 + lum * 0.7)))
			cristaux.add_vertex(pied + vs[i2])


# =================================================================== la place, la fontaine, les rigoles

func _place() -> void:
	# le pavé : des cercles roses et blancs
	_disque("pave", W(0, 0, 0.02), 27.0, Color(0.94, 0.86, 0.9), Color(0.86, 0.74, 0.82), 48)
	for k in range(4):
		_anneau("pave", W(0, 0, 0.03), 9.5 + k * 4.5, 10.1 + k * 4.5, Color(0.98, 0.97, 1.0), 48)
	# la fontaine : un bassin de pierre blanche, l'eau, la statue d'or du roi Gloup XIV sur son socle
	var st: SurfaceTool = _outil("pierre")
	st.set_color(Color(0.97, 0.95, 1.0))
	Outils.tube(st, W(0, 0, 0.0), W(0, 0, 0.75), 7.4, 7.2, 40)
	_anneau("pierre", W(0, 0, 0.76), 6.6, 7.4, Color(0.99, 0.98, 1.0), 40)
	var eau := MeshInstance3D.new()
	var dm := CylinderMesh.new()
	dm.top_radius = 6.6
	dm.bottom_radius = 6.6
	dm.height = 0.05
	dm.radial_segments = 40
	eau.mesh = dm
	eau.material_override = _eau
	eau.position = W(0, 0, 0.55) - global_position
	add_child(eau)
	_tube("pierre", W(0, 0, 0.0), W(0, 0, 2.2), 1.7, 1.4, Color(0.95, 0.93, 0.98), 16)
	_boite("or", W(0, 0, 2.25), Vector3(2.6, 0.12, 2.6), Color(1.0, 0.8, 0.3), 0.785)
	var statue: SurfaceTool = _outil("or")
	Blob.goutte_maille(1.6, 3.4, Color(1.0, 0.82, 0.32), 28, 16, statue, W(0, 0, 2.3))
	for k in range(6):
		var a: float = TAU * k / 6.0
		_tube("or", W(cos(a) * 0.55, sin(a) * 0.55, 5.6), W(cos(a) * 0.62, sin(a) * 0.62, 6.15), 0.12, 0.0, Color(1.0, 0.8, 0.3), 5)
	_anneau("or", W(0, 0, 5.62), 0.5, 0.7, Color(1.0, 0.8, 0.3), 16)
	# (ses yeux à demi fermés, l'air entendu : même en or, c'est un Dignitaire)
	for s in [-1.0, 1.0]:
		_boule("or", W(s * 0.48, 1.36, 2.3 + 2.04), Vector3(0.36, 0.3, 0.2), Color(1.0, 0.9, 0.55), 8)
	objets["statue"] = W(0, 0, 4.0)
	_collision_cylindre(W(0, 0, 0), 7.4, 0.8)
	_collision_cylindre(W(0, 0, 0), 1.8, 6.0)
	# les points de la place (autour de la fontaine) et du rond (la rue qui fait le tour)
	for k in range(8):
		var a2: float = TAU * k / 8.0
		_pt("place_%d" % k, A(a2, 14.0, 0.05))
	for k in range(8):
		_link("place_%d" % k, "place_%d" % ((k + 1) % 8))
	for k in range(16):
		_pt("rond_%d" % k, A(TAU * k / 16.0, 46.0, 0.05))
	for k in range(16):
		_link("rond_%d" % k, "rond_%d" % ((k + 1) % 16))
	for pr in [[0, 0], [2, 4], [4, 8], [6, 12], [1, 2], [3, 6], [5, 10], [7, 14]]:
		_link("place_%d" % pr[0], "rond_%d" % pr[1])
	# les huit places autour de la fontaine, les quatre bancs
	for k in range(8):
		var a3: float = TAU * (k + 0.5) / 8.0
		_spot("fontaine_%d" % (k + 1), A(a3, 9.0), -Vector3(cos(a3), 0, sin(a3)), "debout")
	for k in range(4):
		var a4: float = TAU * k / 4.0 + 0.39
		var pb: Vector3 = A(a4, 19.0)
		_banc(pb, -Vector3(cos(a4), 0, sin(a4)))
		_spot("place_banc_%d" % (k + 1), pb + Vector3(cos(a4), 0, sin(a4)) * 0.2, -Vector3(cos(a4), 0, sin(a4)), "assis")
		_collision_boite(pb + Vector3(0, 0.3, 0), Vector3(1.9, 0.6, 0.55), atan2(-cos(a4), -sin(a4)))
	# les réverbères de la place
	for k in range(8):
		var a5: float = TAU * k / 8.0 + 0.2
		_reverbere(A(a5, 25.0))
	for k in range(4):
		_lampe(A(TAU * k / 4.0 + 0.2, 25.0, 3.8), Color(1.0, 0.86, 0.6), 16.0)


## Les rigoles : de la fontaine au bord de l'île, entre deux bordures blanches, sous de petits ponts.
func _rigoles() -> void:
	for a in CASCADES:
		var r1: float = bord(a) - 1.5
		var p0: Vector3 = A(a, 7.4, 0.06)
		var p1: Vector3 = A(a, r1, 0.06)
		# l'eau (un ruban qui coule vers le bord)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var x: Vector3 = Vector3(cos(a), 0, sin(a)).cross(Vector3.UP) * 1.1
		var long: float = p0.distance_to(p1)
		for v in [[p0 + x, Vector2(0, 0)], [p1 + x, Vector2(0, long / 6.0)], [p0 - x, Vector2(1, 0)], [p0 - x, Vector2(1, 0)], [p1 + x, Vector2(0, long / 6.0)], [p1 - x, Vector2(1, long / 6.0)]]:
			st.set_uv(v[1])
			st.set_normal(Vector3.UP)
			st.add_vertex((v[0] as Vector3) - global_position)
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = _eau
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		# les bordures
		_bande("pierre", p0 + x * 1.25, p1 + x * 1.25, 0.4, Color(0.97, 0.95, 1.0), 0.12)
		_bande("pierre", p0 - x * 1.25, p1 - x * 1.25, 0.4, Color(0.97, 0.95, 1.0), 0.12)
		# deux petits ponts (sur la rue du rond, et à mi-chemin)
		for r in [46.0, 100.0]:
			var pc: Vector3 = A(a, r, 0.0)
			_boite("pierre", pc + Vector3(0, 0.25, 0), Vector3(2.0, 0.18, 4.6), Color(0.96, 0.94, 1.0), -a)
		objets["rigole_%d" % CASCADES.find(a)] = p1


# =================================================================== les maisons, les boutiques

## Une maison en goutte : brillante, pastel, une porte ronde, des hublots, une petite cheminée, un pompon
## d'or au sommet. « face » : vers la rue.
func _maison_goutte(p: Vector3, face: Vector3, R: float, H: float, col: Color) -> Vector3:
	face = face.normalized()
	var st: SurfaceTool = _outil("maison")
	Blob.goutte_maille(R, H, col, 32, 16, st, p)
	_boule("or", p + Vector3(0, H + 0.25, 0), Vector3(0.6, 0.6, 0.6), Color(1.0, 0.8, 0.3))
	var x: Vector3 = face.cross(Vector3.UP).normalized()
	var ent: Vector3 = p + face * (Blob.rayon_goutte(0.12) * R + 0.02)
	_rond("bois", ent + Vector3(0, 1.15, 0), face, 0.8, Color(0.42, 0.26, 0.3), 1.4)
	_boule("or", ent + face * 0.06 + x * 0.45 + Vector3(0, 1.05, 0), Vector3.ONE * 0.12, Color(1.0, 0.8, 0.3))
	for s in [-1.0, 1.0]:
		var aw: float = s * 0.55
		var dirw: Vector3 = face.rotated(Vector3.UP, aw)
		var t: float = 0.42
		_rond("vitre", p + dirw * (Blob.rayon_goutte(t) * R + 0.03) + Vector3(0, t * H, 0), dirw, 0.55, Color(1.0, 0.92, 0.7))
		_rond("or", p + dirw * (Blob.rayon_goutte(t) * R + 0.015) + Vector3(0, t * H, 0), dirw, 0.66, Color(1.0, 0.8, 0.3))
	var dirc: Vector3 = face.rotated(Vector3.UP, 2.4)
	var pc: Vector3 = p + dirc * Blob.rayon_goutte(0.6) * R * 0.85 + Vector3(0, H * 0.6, 0)
	_tube("pierre", pc, pc + Vector3(0, H * 0.35, 0), 0.35, 0.3, Color(0.9, 0.86, 0.94), 8)
	# le paillasson
	_boite("toile", ent + face * 0.7 + Vector3(0, 0.02, 0), Vector3(1.4, 0.03, 0.8), col.darkened(0.25), atan2(face.x, face.z))
	_collision_cylindre(p, R * 0.95, H * 0.7)
	return ent + face * 1.4


func _maisons() -> void:
	for i in range(MAISONS.size()):
		var a: float = MAISONS[i]
		var p: Vector3 = A(a, 70.0 + 3.0 * sin(i * 1.7))
		var face: Vector3 = -Vector3(cos(a), 0, sin(a))
		var R: float = _rng.randf_range(5.0, 6.2)
		var H: float = _rng.randf_range(7.2, 9.0)
		var col: Color = PASTELS[i % PASTELS.size()]
		var porte: Vector3 = _maison_goutte(p, face, R, H, col)
		var nom: String = "porte_" + str(PROPRIETAIRES[i])
		_pt(nom, Vector3(porte.x, centre.y + 0.05, porte.z))
		_link(nom, _proche_rond(porte))
		maisons.append({"nom": nom, "pos": p, "face": face})
		doors[nom] = porte
		# un pompon de chaque côté (V263 : sauf sur l'allée du Jardin des Jeux ; le tirage reste le même)
		var pp: Vector3 = p + face.rotated(Vector3.UP, 1.1) * (R + 3.0)
		var tp: float = _rng.randf_range(0.8, 1.1)
		if (cour_v263 == null or cour_v263.libre_ile(pp, 1.0)) and (port_v264 == null or port_v264.libre_ile(pp, 1.0)):
			_pompon(pp, tp, PASTELS[(i + 3) % PASTELS.size()])
	# les places le long du rond
	for k in range(6):
		var a2: float = TAU * k / 6.0 + 0.26
		_spot("rue_spot_%d" % k, A(a2, 49.0), Vector3(cos(a2), 0, sin(a2)), "debout")


func _proche_rond(p: Vector3) -> String:
	var best: String = "rond_0"
	var bd: float = INF
	for k in range(16):
		var d: float = (points["rond_%d" % k] as Vector3).distance_to(p)
		if d < bd:
			bd = d
			best = "rond_%d" % k
	return best


## Les quatre boutiques : de grandes gouttes, un auvent rayé, une enseigne qui dit ce qu'on y trouve.
func _boutiques() -> void:
	var infos: Dictionary = {
		"confiserie": ["boulangerie", "pectine", "à la Gelée Royale", "À la Gelée Royale", Color(1.0, 0.7, 0.8), Color(1.0, 0.35, 0.5)],
		"chapellerie": ["chapelier", "agar", "chez Maître Agar, le chapelier", "Chapellerie Agar", Color(0.75, 1.0, 0.85), Color(0.1, 0.55, 0.4)],
		"poste": ["poste", "gommette", "à la Poste des Nuages", "La Poste des Nuages", Color(1.0, 0.92, 0.6), Color(0.2, 0.3, 0.75)],
		"bibliotheque": ["libraire", "colloide", "à la Bibliothèque des Bulles", "Bibliothèque des Bulles", Color(0.85, 0.75, 1.0), Color(0.5, 0.25, 0.65)],
	}
	for b in BOUTIQUES:
		var a: float = b[0]
		var cle: String = b[1]
		var inf: Array = infos[cle]
		var p: Vector3 = A(a, 37.0)
		var face: Vector3 = -Vector3(cos(a), 0, sin(a))
		var porte: Vector3 = _maison_goutte(p, face, 6.6, 9.6, inf[4])
		# l'auvent rayé au-dessus de la porte
		var x: Vector3 = face.cross(Vector3.UP).normalized()
		var haut: Vector3 = p + face * (Blob.rayon_goutte(0.3) * 6.6 + 0.6) + Vector3(0, 2.9, 0)
		for k in range(6):
			var o: float = (k - 2.5) * 0.6
			_boite("toile", haut + x * o, Vector3(0.6, 0.08, 1.6), inf[5] if k % 2 == 0 else Color(0.98, 0.97, 0.95), atan2(face.x, face.z))
		# l'enseigne : ce qu'on y trouve, en grand, au-dessus de l'auvent
		var e: Vector3 = haut + Vector3(0, 1.2, 0) + face * 0.2
		match cle:
			"confiserie":
				_tube("toile", e - Vector3(0, 0.35, 0), e + Vector3(0, 0.2, 0), 0.6, 0.55, Color(1.0, 0.5, 0.65), 12)
				_boule("toile", e + Vector3(0, 0.3, 0), Vector3(1.0, 0.4, 1.0), Color(0.98, 0.96, 0.98), 10)
				_boule("pompon", e + Vector3(0, 0.62, 0), Vector3.ONE * 0.28, Color(0.9, 0.1, 0.2), 8)
			"chapellerie":
				_tube("toile", e - Vector3(0, 0.3, 0), e - Vector3(0, 0.26, 0), 0.75, 0.75, Color(0.1, 0.08, 0.12), 14)
				_tube("toile", e - Vector3(0, 0.26, 0), e + Vector3(0, 0.6, 0), 0.42, 0.38, Color(0.1, 0.08, 0.12), 14)
				_tube("toile", e - Vector3(0, 0.12, 0), e + Vector3(0, 0.0, 0), 0.425, 0.42, Color(0.75, 0.15, 0.2), 14)
			"poste":
				_boite("toile", e, Vector3(1.4, 0.9, 0.1), Color(0.98, 0.97, 0.92), atan2(face.x, face.z))
				_boule("toile", e + face * 0.08, Vector3(0.3, 0.3, 0.08), Color(0.8, 0.1, 0.15), 8)
			"bibliotheque":
				for k in range(3):
					_boule("cristal", e + x * ((k - 1) * 0.7) + Vector3(0, 0.15 * (k % 2), 0), Vector3.ONE * (0.5 + 0.1 * (k % 2)), Color(0.85, 0.8, 1.0), 10)
		var door: Vector3 = Vector3(porte.x, centre.y + 0.05, porte.z)
		portes_v257.append({"door": door, "out": face, "metier": inf[0], "proprio": inf[1], "nom": inf[2], "enseigne": inf[3]})
		var nd: String = _pt("boutique_" + cle, door)
		_link(nd, _proche_place_ou_rond(door))
		_spot(cle, door + face * 1.2 + x * 1.6, -face, "comptoir", nd)
		_spot(cle + "_2", door + face * 2.6 - x * 1.8, x, "debout", nd)


func _proche_place_ou_rond(p: Vector3) -> String:
	var best: String = "rond_0"
	var bd: float = INF
	for k in points:
		if not (str(k).begins_with("rond_") or str(k).begins_with("place_")):
			continue
		var d: float = (points[k] as Vector3).distance_to(p)
		if d < bd:
			bd = d
			best = str(k)
	return best


# =================================================================== le palais (V258 : palais_v258.gd)

func _palais() -> void:
	palais_v258 = Palais.new()
	add_child(palais_v258)
	palais_v258.exterieur(self)


# =================================================================== le téléporteur, les belvédères, la balustrade

func _teleporteur() -> void:
	var a: float = PI * 0.5
	var r: float = bord(a) - 14.0
	var c: Vector3 = A(a, r)
	_disque("pave", c + Vector3(0, 0.22, 0), 7.5, Color(0.97, 0.95, 1.0), Color(0.88, 0.84, 0.95), 40)
	var st: SurfaceTool = _outil("pierre")
	st.set_color(Color(0.92, 0.9, 0.97))
	Outils.tube(st, c, c + Vector3(0, 0.22, 0), 7.5, 7.5, 40)
	_anneau("rune", c + Vector3(0, 0.25, 0), 4.6, 5.0, Color(0.6, 0.95, 1.0), 40)
	_anneau("rune", c + Vector3(0, 0.25, 0), 2.2, 2.4, Color(0.6, 0.95, 1.0), 32)
	for k in range(6):
		var b: float = TAU * k / 6.0
		var p: Vector3 = c + Vector3(cos(b) * 6.4, 0.22, sin(b) * 6.4)
		_tube("pierre", p, p + Vector3(0, 2.6, 0), 0.3, 0.22, Color(0.95, 0.93, 1.0), 6)
		_boule("rune", p + Vector3(0, 2.85, 0), Vector3.ONE * 0.45, Color(0.6, 0.95, 1.0))
		_collision_cylindre(p, 0.3, 2.8)
	_collision_cylindre(c, 7.5, 0.22)
	_lampe(c + Vector3(0, 3.0, 0), Color(0.5, 0.9, 1.0), 14.0)
	arrivee = c + Vector3(0, 0.3, -3.0)
	objets["teleporteur"] = c + Vector3(0, 0.3, 0)
	_pt("tele", c + Vector3(0, 0.27, -6.0))
	# l'avenue du sud, de la place au téléporteur
	var prec: String = "rond_4"
	var z0: float = 46.0
	var n: int = 4
	for k in range(n):
		var z: float = lerpf(z0, r - 8.0, float(k + 1) / (n + 1))
		var nom: String = _pt("av_s_%d" % k, W(0, z, 0.05))
		_link(prec, nom)
		prec = nom
	_link(prec, "tele")
	_spot("teleporteur", c + Vector3(3.0, 0.22, -5.5), Vector3(0, 0, 1), "debout", "tele")


func _belvederes() -> void:
	var angles: Array = [0.4, 2.45, -1.15]
	for i in range(angles.size()):
		var a: float = angles[i]
		var r: float = bord(a) - 9.0
		var c: Vector3 = A(a, r)
		_disque("pave", c + Vector3(0, 0.04, 0), 5.5, Color(0.96, 0.92, 0.96), Color(0.9, 0.84, 0.92), 28)
		var d := Vector3(cos(a), 0, sin(a))
		# une longue-vue de laiton, tournée vers le Dessous
		_tube("or", c + d * 2.5, c + d * 2.5 + Vector3(0, 1.2, 0), 0.06, 0.05, Color(1.0, 0.8, 0.3), 6)
		_tube("or", c + d * 2.1 + Vector3(0, 1.2, 0), c + d * 3.4 + Vector3(0, 1.0, 0), 0.08, 0.12, Color(1.0, 0.8, 0.3), 8)
		_banc(c - d * 2.0, d)
		var nom: String = _pt("belv_%d" % i, c + Vector3(0, 0.05, 0) - d * 3.5)
		_link(nom, _proche_rond(c))
		_spot("belvedere_%d" % (i + 1), c + d * 1.2, d, "debout", nom)
		_reverbere(c - d * 4.5 + d.cross(Vector3.UP) * 2.5)
		objets["belvedere_%d" % (i + 1)] = c


## La balustrade blanche tout autour : des piliers ronds, une main courante, un corps (on ne tombe pas).
func _balustrade() -> void:
	var n: int = 220
	var prec: Vector3 = Vector3.INF
	var prec_ouv: bool = true
	for i in range(n + 1):
		var a: float = TAU * float(i % n) / n
		var r: float = bord(a) - 2.0
		var p: Vector3 = A(a, r)
		# V261 : ouverte au bout des trois ponts (une arche et deux bouts de mur la ferment : quartiers_v261)
		var ouv: bool = quartiers_v261.ouverture(p) or (port_v264 != null and port_v264.ouverture(p))
		var avant: bool = prec_ouv
		prec_ouv = ouv
		if ouv:
			prec = p
			continue
		_tube("pierre", p, p + Vector3(0, 1.0, 0), 0.09, 0.07, Color(0.97, 0.96, 1.0), 6)
		if prec != Vector3.INF and not avant and not quartiers_v261.ouverture((prec + p) * 0.5) and not (port_v264 != null and port_v264.ouverture((prec + p) * 0.5)):
			_tube("pierre", prec + Vector3(0, 1.05, 0), p + Vector3(0, 1.05, 0), 0.08, 0.08, Color(0.99, 0.98, 1.0), 6)
			_tube("pierre", prec + Vector3(0, 0.15, 0), p + Vector3(0, 0.15, 0), 0.06, 0.06, Color(0.95, 0.94, 0.98), 5)
			var m: Vector3 = (prec + p) * 0.5
			var d: Vector3 = p - prec
			_collision_boite(m + Vector3(0, 1.1, 0), Vector3(0.4, 2.2, d.length() + 0.3), atan2(d.x, d.z))
		prec = p


# =================================================================== les chemins, les jardins

func _chemins() -> void:
	var pave := Color(0.93, 0.88, 0.92)
	# le rond, les rues de la place au rond, l'avenue du sud, la rue du palais
	for k in range(16):
		_bande("pave", points["rond_%d" % k], points["rond_%d" % ((k + 1) % 16)], 4.2, pave)
	for pr in [[0, 0], [2, 4], [4, 8], [6, 12], [1, 2], [3, 6], [5, 10], [7, 14]]:
		_bande("pave", A(TAU * float(pr[0]) / 8.0, 26.0), points["rond_%d" % pr[1]], 3.4, pave)
	_bande("pave", points["rond_4"], points["tele"], 5.0, pave)
	_bande("pave", points["rond_12"], points["grille"], 5.0, pave)
	for m in maisons:
		_bande("pave", doors[m["nom"]], points[_proche_rond(doors[m["nom"]])], 1.8, pave.darkened(0.04))
	for b in portes_v257:
		_bande("pave", b["door"], points[_proche_place_ou_rond(b["door"])], 2.4, pave.darkened(0.04))
	for i in range(3):
		_bande("pave", points["belv_%d" % i], points[_proche_rond(points["belv_%d" % i])], 2.2, pave.darkened(0.04))
	# des réverbères le long de l'avenue du sud et du rond
	var z: float = 52.0
	while z < (points["tele"] as Vector3).z - centre.z - 4.0:
		for s in [-1.0, 1.0]:
			_reverbere(W(s * 3.6, z))
		z += 14.0
	for k in range(16):
		if k % 2 == 1:
			_reverbere(A(TAU * (k + 0.5) / 16.0, 49.5))
	_lampe(W(0, 70.0, 3.8), Color(1.0, 0.86, 0.6), 18.0)


func _jardins() -> void:
	# les jardins du palais : des haies taillées en boules, des arbres-pompons en allée
	for s in [-1.0, 1.0]:
		for k in range(5):
			var p: Vector3 = W(s * (12.0 + k * 3.5), -60.0)
			_boule("haie", p + Vector3(0, 0.9, 0), Vector3(2.4, 1.9, 2.4), Color(0.25, 0.55, 0.35), 10)
			_collision_cylindre(p, 1.1, 1.8)
		for k in range(3):
			_pompon(W(s * (42.0 + k * 9.0), -66.0 + k * 6.0), 1.2, PASTELS[(k + (2 if s > 0 else 5)) % PASTELS.size()])
	_spot("palais_jardin", W(37.0, -58.0), Vector3(-1, 0, 0), "debout")
	_spot("jardin_1", W(-31.0, -55.0), Vector3(1, 0, 0), "debout")
	_spot("jardin_2", W(29.0, -54.0), Vector3(0, 0, -1), "debout")
	_spot("jardin_3", W(-58.0, 44.0), Vector3(1, 0, 0), "debout")
	# les arbres-pompons et les fleurs sur les pelouses (loin des chemins, des maisons, des rigoles)
	var poses: int = 0
	var essais: int = 0
	while poses < 120 and essais < 2500:
		essais += 1
		var a: float = _rng.randf() * TAU
		var r: float = _rng.randf_range(30.0, bord(a) - 8.0)
		var p2: Vector3 = A(a, r)
		if not _libre(p2, 4.0):
			continue
		_pompon(p2, _rng.randf_range(0.8, 1.35), PASTELS[_rng.randi() % PASTELS.size()])
		poses += 1
		# (en bosquets : un ou deux voisins)
		for j in range(_rng.randi_range(0, 2)):
			var p4: Vector3 = p2 + Vector3(_rng.randf_range(-5.0, 5.0), 0, _rng.randf_range(-5.0, 5.0))
			if _libre(p4, 2.5) and poses < 120:
				_pompon(p4, _rng.randf_range(0.7, 1.1), PASTELS[_rng.randi() % PASTELS.size()])
				poses += 1
	for k in range(700):
		var a3: float = _rng.randf() * TAU
		var r3: float = _rng.randf_range(20.0, bord(a3) - 4.0)
		var p3: Vector3 = A(a3, r3)
		if not _libre(p3, 1.2):
			continue
		var c3: Color = [Color(1.0, 0.55, 0.75), Color(1.0, 0.92, 0.5), Color(0.7, 0.8, 1.0), Color(1.0, 1.0, 1.0)][k % 4]
		_fleur(p3, c3)
	# les places au bord des cascades
	for i in range(CASCADES.size()):
		var a4: float = CASCADES[i]
		var pc: Vector3 = A(a4 + 0.04, bord(a4) - 8.0)
		_spot("cascade_%d" % (i + 1), pc, Vector3(cos(a4), 0, sin(a4)), "debout")


## Des mares de gelée (rose, menthe, citron, lilas) dans leurs bordures de pierre blanche, et des
## parterres de fleurs en couronne.
var mares: Array = []                             # [centre, rayon]


func _mares() -> void:
	var cols: Array = [Color(1.0, 0.45, 0.7), Color(0.45, 0.95, 0.7), Color(1.0, 0.9, 0.35), Color(0.7, 0.55, 1.0)]
	var essais: int = 0
	while mares.size() < 4 and essais < 400:
		essais += 1
		var a: float = _rng.randf() * TAU
		var r: float = _rng.randf_range(60.0, bord(a) - 22.0)
		var c: Vector3 = A(a, r)
		var R: float = _rng.randf_range(4.0, 6.5)
		if not _libre(c, R + 3.0):
			continue
		var proche: bool = false
		for m in mares:
			if (m[0] as Vector3).distance_to(c) < 40.0:
				proche = true
		if proche:
			continue
		var col: Color = cols[mares.size()]
		_anneau("pierre", c + Vector3(0, 0.05, 0), R, R + 0.6, Color(0.97, 0.95, 1.0), 28)
		var st: SurfaceTool = _outil("pierre")
		st.set_color(Color(0.95, 0.93, 0.98))
		Outils.tube(st, c, c + Vector3(0, 0.18, 0), R + 0.6, R + 0.6, 28)
		var g := MeshInstance3D.new()
		var cy := CylinderMesh.new()
		cy.top_radius = R
		cy.bottom_radius = R
		cy.height = 0.04
		cy.radial_segments = 28
		g.mesh = cy
		var m2 := StandardMaterial3D.new()
		m2.albedo_color = Color(col.r, col.g, col.b, 0.78)
		m2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m2.roughness = 0.05
		m2.metallic_specular = 0.9
		m2.rim_enabled = true
		m2.rim = 0.4
		g.material_override = m2
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(g)
		g.position = c + Vector3(0, 0.14, 0) - global_position
		mares.append([c, R + 0.6])
		# un parterre en couronne autour
		for k in range(18):
			var b: float = TAU * k / 18.0
			_fleur(c + Vector3(cos(b), 0, sin(b)) * (R + 1.5), cols[(mares.size() + k) % 4].lerp(Color(1, 1, 1), 0.3), 2.2)


## Ce point est-il loin des chemins, des maisons, des rigoles, du palais, du téléporteur ?
func _libre(p: Vector3, marge: float) -> bool:
	var q := Vector2(p.x - centre.x, p.z - centre.z)
	var r: float = q.length()
	var a: float = atan2(q.y, q.x)
	if r < 30.0 + marge:
		return false
	if absf(r - 46.0) < 3.0 + marge:
		return false
	for c in CASCADES:
		if absf(wrapf(a - float(c), -PI, PI)) * r < 2.5 + marge:
			return false
	for m in maisons:
		if Vector2(p.x - (m["pos"] as Vector3).x, p.z - (m["pos"] as Vector3).z).length() < 7.5 + marge:
			return false
	for b in portes_v257:
		if Vector2(p.x - (b["door"] as Vector3).x, p.z - (b["door"] as Vector3).z).length() < 9.0 + marge:
			return false
	if absf(q.x) < 3.5 + marge and q.y > 0.0:
		return false
	if absf(q.x) < 36.0 + marge and q.y < -48.0:
		return false
	for k in points:
		if str(k).begins_with("belv_") and Vector2(p.x - (points[k] as Vector3).x, p.z - (points[k] as Vector3).z).length() < 9.0 + marge:
			return false
	if Vector2(p.x - (points["tele"] as Vector3).x, p.z - (points["tele"] as Vector3).z).length() < 13.0 + marge:
		return false
	for m3 in mares:
		if Vector2(p.x - (m3[0] as Vector3).x, p.z - (m3[0] as Vector3).z).length() < float(m3[1]) + 1.0 + marge:
			return false
	# V262 : les monuments, l'avenue des Processions
	if monuments_v262 != null and not monuments_v262.libre_ile(p, marge):
		return false
	# V263 : le Corps de garde, le kiosque, le Jardin des Jeux
	if cour_v263 != null and not cour_v263.libre_ile(p, marge):
		return false
	# V264 : le Port des Nuages, l'allée des Ambassades
	if port_v264 != null and not port_v264.libre_ile(p, marge):
		return false
	# V261 : les avenues qui mènent aux ponts des quartiers
	if quartiers_v261 != null and not quartiers_v261.libre_ile(p, marge):
		return false
	return r < bord(a) - 4.0


# =================================================================== les cascades, les nuages, les îlots

func _cascades() -> void:
	for a in CASCADES:
		var d := Vector3(cos(a), 0, sin(a))
		var x: Vector3 = d.cross(Vector3.UP)
		var r0: float = bord(a) - 1.5
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var n: int = 18
		var prec: Array = []
		for k in range(n + 1):
			var t: float = float(k) / n
			# elle tombe en s'écartant de la roche, et s'élargit
			var y: float = -t * 190.0
			var dehors: float = 1.1 + t * t * 22.0
			var large: float = 1.2 + t * 7.0
			var c: Vector3 = A(a, r0 + dehors, 0.05) + Vector3(0, y, 0) - global_position
			var g: Vector3 = c - x * large
			var dr: Vector3 = c + x * large
			if not prec.is_empty():
				for v in [[prec[0], Vector2(0, prec[2])], [g, Vector2(0, t)], [prec[1], Vector2(1, prec[2])], [prec[1], Vector2(1, prec[2])], [g, Vector2(0, t)], [dr, Vector2(1, t)]]:
					st.set_uv(v[1])
					st.add_vertex(v[0])
			prec = [g, dr, t]
		st.generate_normals()
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		var m: ShaderMaterial = _eau.duplicate()
		m.set_shader_parameter("fond", 1.0)
		m.set_shader_parameter("vitesse", 0.9)
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		cascades.append(mi)


func _nuages() -> void:
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	for k in range(34):
		var a: float = TAU * float(k) / 34.0 + _rng.randf_range(-0.08, 0.08)
		var r: float = bord(a) * _rng.randf_range(0.55, 1.05)
		var y: float = -_rng.randf_range(35.0, 120.0)
		var mi := MeshInstance3D.new()
		mi.mesh = q
		mi.material_override = _nuage_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var s: float = _rng.randf_range(45.0, 85.0)
		mi.scale = Vector3(s * 1.6, s, 1.0)
		# V258 : un nuage (qui se tourne toujours vers nous) ne doit pas traverser la salle des Anciens, creusée
		# dans la roche sous le palais : on le voyait de dedans, comme une brume coupée net
		var sal: Vector3 = W(Palais.SALLE_LOCAL.x, Palais.SALLE_LOCAL.z, Palais.SALLE_LOCAL.y)
		var pn: Vector3 = A(a, r, y)
		if Vector2(pn.x - sal.x, pn.z - sal.z).length() < s * 0.8 + Palais.SALLE_R + 2.0:
			y = minf(y, Palais.SALLE_LOCAL.y - 2.0 - s * 0.5)
		# V261 : ni à travers un quartier, ni à travers un pont : sous leur herbe, sous leur tablier
		for qq in Quartiers.QUARTIERS:
			var cq: Vector3 = quartiers_v261.centres[qq[0]]
			var pt: Vector3 = quartiers_v261.tablier(qq[0], 0.5)
			if Vector2(pn.x - cq.x, pn.z - cq.z).length() < s * 0.8 + float(qq[4]) + 6.0 or Vector2(pn.x - pt.x, pn.z - pt.z).length() < s * 0.8 + 22.0:
				y = minf(y, float(qq[5]) - 14.0 - s * 0.5)
		add_child(mi)
		mi.position = A(a, r, y) - global_position
		nuages.append(mi)


## Des îlots qui flottent autour (un peu d'herbe, un rocher renversé, parfois un arbre-pompon) ; ils se
## balancent doucement (tick).
func _ilots() -> void:
	for k in range(6):
		var a: float = TAU * k / 6.0 + 0.4
		var dist: float = _rng.randf_range(195.0, 260.0)
		var R: float = _rng.randf_range(8.0, 17.0)
		var c: Vector3 = A(a, dist, _rng.randf_range(-45.0, 25.0))
		# V261 : pas d'îlot là où flotte un quartier
		var gene: bool = false
		for qq in Quartiers.QUARTIERS:
			if absf(wrapf(a - float(qq[2]), -PI, PI)) < 0.55:
				gene = true
		# V264 : ni devant le Port des Nuages (les bulles y passent)
		if absf(wrapf(a - Port.AXE, -PI, PI)) < 0.45:
			gene = true
		if gene:
			continue
		var n := Node3D.new()
		n.name = "Ilot_%d" % k
		add_child(n)
		n.position = c - global_position
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_normal(Vector3.UP)
		var m: int = 18
		var prof: Array = [0.0, 0.15, 0.4, 0.7, 1.0]
		var anneaux: Array = []
		for j in range(prof.size()):
			var ring: Array = []
			for i in range(m + 1):
				var b: float = TAU * float(i % m) / m
				var f: float = pow(1.0 - float(prof[j]), 1.3)
				var rr: float = R * f * (1.0 + sin(b * 3.0 + k) * 0.12)
				ring.append(Vector3(cos(b) * rr, -float(prof[j]) * R * 2.2, sin(b) * rr))
			anneaux.append(ring)
		for i in range(m):
			for v in [Vector3.ZERO, anneaux[0][i + 1], anneaux[0][i]]:
				st.set_color(Color(0.5, 0.78, 0.55))
				st.add_vertex(v)
		for j in range(prof.size() - 1):
			for i in range(m):
				var c0: Color = Color(0.58, 0.44, 0.58).lerp(Color(0.38, 0.3, 0.48), float(prof[j]))
				for v2 in [anneaux[j][i], anneaux[j][i + 1], anneaux[j + 1][i], anneaux[j + 1][i], anneaux[j][i + 1], anneaux[j + 1][i + 1]]:
					st.set_color(c0)
					st.add_vertex(v2)
		if k % 2 == 0:
			Outils.tube(st, Vector3.ZERO, Vector3(0, 3.5, 0), 0.25, 0.15, 8)
			for j2 in range(3):
				Decor._boule(st, Vector3(_rng.randf_range(-0.8, 0.8), 3.6 + j2 * 0.6, _rng.randf_range(-0.6, 0.6)), Vector3.ONE * _rng.randf_range(1.4, 2.0), 10, PASTELS[(k + j2) % PASTELS.size()])
		st.generate_normals()
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = _mats["roche"]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(mi)
		ilots.append([n, n.position.y, _rng.randf() * TAU])


# =================================================================== la vie de l'île

func tick(delta: float) -> void:
	_t += delta
	if quartiers_v261 != null:
		quartiers_v261.tick(delta)
	for il in ilots:
		var n: Node3D = il[0]
		n.position.y = float(il[1]) + sin(_t * 0.25 + float(il[2])) * 2.5
		n.rotation.y = sin(_t * 0.05 + float(il[2])) * 0.2


func zone_at(p: Vector3) -> String:
	if palais_v258 != null and palais_v258.dans_salle(p):
		return "hg_salle"
	if quartiers_v261 != null:
		var zq: String = quartiers_v261.zone_at(p)
		if zq != "":
			return zq
	if monuments_v262 != null:
		var zm: String = monuments_v262.zone_at(p)
		if zm != "":
			return zm
	if cour_v263 != null:
		var zc: String = cour_v263.zone_at(p)
		if zc != "":
			return zc
	if port_v264 != null:
		var zp: String = port_v264.zone_at(p)
		if zp != "":
			return zp
	if palais_v258 != null and palais_v258.dans_trone(p):
		return "hg_trone"
	var q := Vector2(p.x - centre.x, p.z - centre.z)
	if q.length() < 28.0:
		return "hg_place"
	if Vector2(p.x - grille.x, p.z - grille.z).length() < 16.0 or q.y < -70.0 and absf(q.x) < 36.0:
		return "hg_palais"
	if objets.has("teleporteur") and Vector2(p.x - (objets["teleporteur"] as Vector3).x, p.z - (objets["teleporteur"] as Vector3).z).length() < 10.0:
		return "hg_teleporteur"
	return "hg_ville"


## Ce point est-il sur l'île (au-dessus de son herbe, pas en dessous) ? V258 : ou dans la salle des Anciens,
## creusée dans la roche, sous le palais.
func contains(p: Vector3) -> bool:
	var q := Vector2(p.x - centre.x, p.z - centre.z)
	if palais_v258 != null and palais_v258.dans_salle(p):
		return true
	# V261 : les trois quartiers et leurs ponts
	if quartiers_v261 != null and quartiers_v261.contains(p):
		return true
	# V264 : le quai et les passerelles du Port des Nuages (au-dessus du vide)
	if port_v264 != null and port_v264.contains(p):
		return true
	return q.length() < bord(atan2(q.y, q.x)) + 4.0 and p.y > centre.y - 8.0 and p.y < centre.y + 60.0


## V261 : un endroit sûr où reposer quelqu'un qui est tombé (sur l'herbe, loin du bord ; ou sur un quartier,
## ou au milieu d'un pont).
func sur_sol(p: Vector3) -> bool:
	var q := Vector2(p.x - centre.x, p.z - centre.z)
	if absf(p.y - centre.y) < 1.6 and q.length() < bord(atan2(q.y, q.x)) - 6.0:
		return true
	return quartiers_v261 != null and quartiers_v261.sur_sol(p)


func regler_nuit(n: float) -> void:
	for m in _nuit_mats:
		(m[0] as StandardMaterial3D).emission_energy_multiplier = float(m[1]) * lerpf(0.4, 1.8, n)
	var f: float = clampf((n - 0.25) / 0.5, 0.0, 1.0)
	for l in _lampes:
		(l as OmniLight3D).visible = f > 0.01
		(l as OmniLight3D).light_energy = 2.2 * f
	if _eau != null:
		_eau.set_shader_parameter("nuit", n)
		for c in cascades:
			((c as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("nuit", n)
	if _nuage_mat != null:
		_nuage_mat.albedo_color = Color(1.0, 0.97, 1.0).lerp(Color(0.32, 0.26, 0.48), n)
