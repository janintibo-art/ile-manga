extends RefCounted
## Extension « Lunegarde, la cité des hommes-loups » (Ysmara) : la boîte à outils de la ville.
##  - les matières : la pierre des remparts, les moellons, l'enduit et les poutres des colombages, l'ardoise et
##    les tuiles des toits, les pavés, les dalles, le métal riveté et la rouille (le côté « néon » de la ville),
##    l'herbe et la roche de l'île (des images du jeu, posées « en triplanaire » : pas de coordonnées à
##    calculer) ; et ce qui luit : les néons (la couleur des sommets luit, plus fort la nuit, un tube grésille
##    parfois), les vitres (certaines fenêtres s'allument le soir), les hologrammes (transparents, des lignes
##    qui défilent), les enseignes, la bannière de la Meute, les affiches, les écrans ;
##  - la géométrie : des boîtes, des tubes, des toits à deux pans, des cônes, des pyramides, des créneaux, des
##    câbles qui pendent, des quads (avec ou sans coordonnées d'image). Chaque morceau pose ses normales (on
##    n'appelle pas generate_normals : les arêtes restent vives).
## Tout est ajouté à un SurfaceTool (un par matière : la ville est dessinée en quelques maillages).

const TX := "res://assets/textures/"
const EXT := "res://assets/textures/ext_lunegarde/"

## Les enseignes de enseignes_lunegarde.png (l'une sous l'autre ; leur numéro)
const ENSEIGNES := ["taverne", "forge", "atelier", "apothicaire", "boulangerie", "archives", "horloger", "location", "couture",
	"barbier", "lunegarde", "ouvert", "rampe", "marche", "place", "ascenseur"]
const N_ENSEIGNES: int = 16


# =================================================================== les matières

static func _tex(chemin: String) -> Texture2D:
	return load(chemin) if ResourceLoader.exists(chemin) else null


## Une matière d'image posée en triplanaire (dans le monde), teintée par la couleur des sommets.
static func triplanaire(image: String, echelle: float, rough: float, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = _tex(TX + image)
	m.vertex_color_use_as_albedo = true
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * echelle
	m.uv1_triplanar_sharpness = 4.0
	m.roughness = rough
	m.metallic = metal
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


static func uni(rough: float, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = rough
	m.metallic = metal
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Les néons : la couleur des sommets luit (plus fort la nuit) ; un tube sur vingt grésille.
static func neon() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
uniform float nuit = 0.0;
uniform float force = 1.0;
varying vec3 pos_monde;
float h1(vec3 p) { return fract(sin(dot(floor(p * 0.5), vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
void vertex() { pos_monde = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float g = h1(pos_monde);
	float gresille = 1.0;
	if (g > 0.95) {
		float t = TIME * (3.0 + g * 9.0);
		gresille = step(0.25, fract(sin(floor(t) * 91.7 + g * 13.0) * 437.5)) * 0.85 + 0.15;
	}
	ALBEDO = COLOR.rgb * 0.25;
	ROUGHNESS = 0.3;
	EMISSION = COLOR.rgb * mix(1.1, 4.2, nuit) * force * gresille;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	return m


## Les vitres : sombres et brillantes le jour ; le soir, une fenêtre sur trois s'allume (chaude ou bleutée,
## la couleur des sommets), et l'on devine des rideaux.
static func vitre() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
uniform float nuit = 0.0;
varying vec3 pos_monde;
float h1(vec3 p) { return fract(sin(dot(floor(p * 0.7), vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
void vertex() { pos_monde = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float allume = step(0.62, h1(pos_monde + vec3(0.3, 0.0, 0.7)));
	float rideau = 0.75 + 0.25 * sin(pos_monde.x * 9.0 + pos_monde.z * 9.0);
	ALBEDO = mix(vec3(0.05, 0.07, 0.1), COLOR.rgb * 0.4, 0.3);
	ROUGHNESS = 0.08;
	METALLIC = 0.4;
	SPECULAR = 0.8;
	EMISSION = COLOR.rgb * allume * nuit * 2.2 * rideau + COLOR.rgb * 0.05;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	return m


## Les hologrammes : transparents, des lignes qui défilent, un léger tremblement de la lumière.
static func holo() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode cull_disabled, unshaded, blend_add, depth_draw_never;
uniform float nuit = 0.0;
varying vec3 pos_monde;
void vertex() { pos_monde = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float lignes = 0.55 + 0.45 * sin(pos_monde.y * 40.0 - TIME * 6.0);
	float tremble = 0.85 + 0.15 * sin(TIME * 23.0 + pos_monde.x);
	ALBEDO = COLOR.rgb * lignes * tremble * mix(0.55, 1.0, nuit);
	ALPHA = 1.0;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	return m


## Une image qui luit (les enseignes, les écrans) : elle luit le jour, plus fort la nuit.
static func lumineuse(image: String) -> ShaderMaterial:
	# (un shader plutôt que la lumière d'une StandardMaterial3D : avec le moteur de compatibilité, son image de
	# lumière sortait toute blanche)
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float force = 1.2;
void fragment() {
	vec3 c = texture(tex, UV).rgb;
	ALBEDO = c * 0.3;
	ROUGHNESS = 0.35;
	EMISSION = c * force;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("tex", _tex(EXT + image))
	return m


static func image(chemin: String, decoupe: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = _tex(chemin)
	m.roughness = 0.85
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if decoupe:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.5
	return m


## Toutes les matières de la ville (clé -> matière).
static func materiaux() -> Dictionary:
	return {
		"pierre": triplanaire("montjoie/pierre_rempart.png", 0.32, 0.9),
		"moellons": triplanaire("montjoie/moellons.png", 0.45, 0.92),
		"enduit": triplanaire("montjoie/enduit.png", 0.35, 0.95),
		"bois": triplanaire("montjoie/bois_planches.png", 0.6, 0.85),
		"ardoise": triplanaire("arcanelle/ecailles.png", 0.9, 0.6),
		"tuiles": triplanaire("montjoie/tuiles.png", 0.55, 0.8),
		"paves": triplanaire("montjoie/paves.png", 0.3, 0.88),
		"dalles": triplanaire("montjoie/dalles.png", 0.22, 0.8),
		"metal": triplanaire("boucan/metal_rivete.png", 0.55, 0.5, 0.6),
		"rouille": triplanaire("boucan/acier_rouille.png", 0.45, 0.8, 0.3),
		"herbe": triplanaire("montjoie/prairie.png", 0.12, 0.95),
		"roche": triplanaire("montjoie/roche_crocs.png", 0.045, 0.95),
		"lisse": uni(0.45, 0.55),
		"beton": triplanaire("montjoie/enduit.png", 0.25, 0.85),
		"tissu": uni(0.9),
		"sombre": uni(0.7),
		"neon": neon(),
		"vitre": vitre(),
		"holo": holo(),
		"enseignes": lumineuse("enseignes_lunegarde.png"),
		"ecran": lumineuse("ecran_lunegarde.png"),
		"banniere": image(EXT + "banniere_lunegarde.png", true),
		"affiches": image(EXT + "affiches_lunegarde.png"),
	}


## Quelles matières font ombre
const OMBRE := ["beton", "pierre", "moellons", "enduit", "bois", "ardoise", "tuiles", "metal", "rouille", "lisse", "tissu", "sombre", "banniere"]


# =================================================================== la géométrie

static func _v(st: SurfaceTool, p: Vector3, n: Vector3) -> void:
	st.set_normal(n)
	st.add_vertex(p)


## Un quad (a, b, c, d dans l'ordre du tour), sa normale.
static func quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	var n: Vector3 = (b - a).cross(d - a)
	n = n.normalized() if n.length() > 0.000001 else Vector3.UP
	st.set_color(col)
	for p in [a, b, c, a, c, d]:
		_v(st, p, n)


## Un quad avec ses coordonnées d'image (le rectangle uv : x, y, largeur, hauteur) ; a en bas à gauche.
static func quad_uv(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, uv: Rect2, col: Color = Color.WHITE) -> void:
	var n: Vector3 = (b - a).cross(d - a)
	n = n.normalized() if n.length() > 0.000001 else Vector3.UP
	var u := [Vector2(uv.position.x, uv.end.y), Vector2(uv.end.x, uv.end.y), Vector2(uv.end.x, uv.position.y), Vector2(uv.position.x, uv.position.y)]
	var q := [a, b, c, d]
	st.set_color(col)
	for i in [0, 1, 2, 0, 2, 3]:
		st.set_normal(n)
		st.set_uv(u[i])
		st.add_vertex(q[i])


static func tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	var n: Vector3 = (b - a).cross(c - a)
	n = n.normalized() if n.length() > 0.000001 else Vector3.UP
	st.set_color(col)
	for p in [a, b, c]:
		_v(st, p, n)


## Une boîte (centre, taille), tournée par « b ».
static func boite(st: SurfaceTool, c: Vector3, t: Vector3, b: Basis, col: Color) -> void:
	var h: Vector3 = t * 0.5
	st.set_color(col)
	var faces := [[Vector3.RIGHT, Vector3.UP, Vector3.BACK], [Vector3.LEFT, Vector3.UP, Vector3.FORWARD],
		[Vector3.UP, Vector3.BACK, Vector3.RIGHT], [Vector3.DOWN, Vector3.FORWARD, Vector3.RIGHT],
		[Vector3.BACK, Vector3.UP, Vector3.LEFT], [Vector3.FORWARD, Vector3.UP, Vector3.RIGHT]]
	for f in faces:
		var n: Vector3 = f[0]
		var u: Vector3 = f[1]
		var v: Vector3 = f[2]
		var o: Vector3 = n * h
		var du: Vector3 = u * h
		var dv: Vector3 = v * h
		var q := [o - du - dv, o + du - dv, o + du + dv, o - du + dv]
		var nn: Vector3 = (b * n).normalized()
		for idx in [0, 2, 1, 0, 3, 2]:
			_v(st, c + b * (q[idx] as Vector3), nn)


## Un tube de a à b (rayons r0, r1), fermé aux deux bouts.
static func tube(st: SurfaceTool, a: Vector3, b: Vector3, r0: float, r1: float, col: Color, n: int = 8, bouts: bool = true) -> void:
	var axe: Vector3 = b - a
	if axe.length() < 0.0001:
		return
	st.set_color(col)
	var z: Vector3 = axe.normalized()
	var x: Vector3 = z.cross(Vector3.UP if absf(z.y) < 0.95 else Vector3.RIGHT).normalized()
	var y: Vector3 = x.cross(z)
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		var d0: Vector3 = x * cos(a0) + y * sin(a0)
		var d1: Vector3 = x * cos(a1) + y * sin(a1)
		var q := [a + d0 * r0, a + d1 * r0, b + d0 * r1, b + d1 * r1]
		var nn := [d0, d1, d0, d1]
		for idx in [0, 1, 2, 1, 3, 2]:
			_v(st, q[idx], nn[idx])
		if bouts:
			for e in [[a, a + d1 * r0, a + d0 * r0, -z], [b, b + d0 * r1, b + d1 * r1, z]]:
				_v(st, e[0], e[3])
				_v(st, e[1], e[3])
				_v(st, e[2], e[3])


## Un cône (un toit de tourelle) : la base en « c », la pointe à « h » au-dessus.
static func cone(st: SurfaceTool, c: Vector3, r: float, h: float, col: Color, n: int = 16) -> void:
	st.set_color(col)
	var pointe: Vector3 = c + Vector3(0, h, 0)
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		var p0: Vector3 = c + Vector3(cos(a0) * r, 0, sin(a0) * r)
		var p1: Vector3 = c + Vector3(cos(a1) * r, 0, sin(a1) * r)
		var n0: Vector3 = Vector3(cos(a0) * h, r, sin(a0) * h).normalized()
		var n1: Vector3 = Vector3(cos(a1) * h, r, sin(a1) * h).normalized()
		_v(st, p0, n0)
		_v(st, pointe, (n0 + n1).normalized())
		_v(st, p1, n1)


## Un cylindre debout (des murs ronds) entre y0 et y1 autour de « c ».
static func cylindre(st: SurfaceTool, c: Vector3, r: float, y0: float, y1: float, col: Color, n: int = 16) -> void:
	st.set_color(col)
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		var d0 := Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), 0, sin(a1))
		var q := [c + d0 * r + Vector3(0, y0, 0), c + d1 * r + Vector3(0, y0, 0), c + d0 * r + Vector3(0, y1, 0), c + d1 * r + Vector3(0, y1, 0)]
		var nn := [d0, d1, d0, d1]
		for idx in [0, 2, 1, 1, 2, 3]:
			_v(st, q[idx], nn[idx])


## Un disque à plat (le dessus d'une tour, une place) à la hauteur de « c ».
static func disque(st: SurfaceTool, c: Vector3, r: float, col: Color, n: int = 24) -> void:
	st.set_color(col)
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		_v(st, c, Vector3.UP)
		_v(st, c + Vector3(cos(a1) * r, 0, sin(a1) * r), Vector3.UP)
		_v(st, c + Vector3(cos(a0) * r, 0, sin(a0) * r), Vector3.UP)


## Un anneau à plat entre r0 et r1.
static func anneau(st: SurfaceTool, c: Vector3, r0: float, r1: float, col: Color, n: int = 32) -> void:
	st.set_color(col)
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		var p0: Vector3 = c + Vector3(cos(a0) * r0, 0, sin(a0) * r0)
		var p1: Vector3 = c + Vector3(cos(a1) * r0, 0, sin(a1) * r0)
		var q0: Vector3 = c + Vector3(cos(a0) * r1, 0, sin(a0) * r1)
		var q1: Vector3 = c + Vector3(cos(a1) * r1, 0, sin(a1) * r1)
		for v in [p0, q1, q0, p0, p1, q1]:
			_v(st, v, Vector3.UP)


## Une boule (repère monde, rayons s), normales lisses.
static func boule(st: SurfaceTool, c: Vector3, s: Vector3, col: Color, n: int = 10) -> void:
	st.set_color(col)
	var anneaux: int = maxi(3, n / 2)
	for j in range(anneaux):
		var v0: float = PI * float(j) / anneaux
		var v1: float = PI * float(j + 1) / anneaux
		for i in range(n):
			var u0: float = TAU * float(i) / n
			var u1: float = TAU * float(i + 1) / n
			var q: Array = []
			var nn: Array = []
			for uv in [[u0, v0], [u1, v0], [u0, v1], [u1, v1]]:
				var d := Vector3(sin(uv[1]) * cos(uv[0]), cos(uv[1]), sin(uv[1]) * sin(uv[0]))
				q.append(c + d * s)
				nn.append(Vector3(d.x / maxf(s.x, 0.001), d.y / maxf(s.y, 0.001), d.z / maxf(s.z, 0.001)).normalized())
			for idx in [0, 1, 2, 1, 3, 2]:
				_v(st, q[idx], nn[idx])


## Un toit à deux pans sur un rectangle (repère « t » : x le long du faîtage, z en travers, y en haut ;
## l'origine au milieu du haut des murs) ; « debord » : ce qui dépasse des murs. Les pignons (les deux
## triangles des bouts) vont dans « pignons » (la matière des murs).
static func toit_deux_pans(toit: SurfaceTool, pignons: SurfaceTool, t: Transform3D, long: float, large: float, haut: float, debord: float, col: Color, col_p: Color) -> void:
	var lx: float = long * 0.5 + debord
	var lz: float = large * 0.5 + debord
	var dz: float = debord * haut / (large * 0.5)
	var f0: Vector3 = t * Vector3(-lx, haut, 0)
	var f1: Vector3 = t * Vector3(lx, haut, 0)
	var a0: Vector3 = t * Vector3(-lx, -dz, lz)
	var a1: Vector3 = t * Vector3(lx, -dz, lz)
	var b0: Vector3 = t * Vector3(-lx, -dz, -lz)
	var b1: Vector3 = t * Vector3(lx, -dz, -lz)
	quad(toit, a0, a1, f1, f0, col)
	quad(toit, b1, b0, f0, f1, col)
	# l'épaisseur du bord
	var ep: Vector3 = t.basis * Vector3(0, -0.12, 0)
	quad(toit, a0 + ep, a1 + ep, a1, a0, col.darkened(0.3))
	quad(toit, b1 + ep, b0 + ep, b0, b1, col.darkened(0.3))
	# les pignons
	for sx in [-1.0, 1.0]:
		var x: float = sx * long * 0.5
		tri(pignons, t * Vector3(x, 0, large * 0.5), t * Vector3(x, 0, -large * 0.5), t * Vector3(x, haut * (1.0 - debord / (lz)) + 0.0, 0), col_p)
		tri(pignons, t * Vector3(x, 0, large * 0.5), t * Vector3(x, haut, 0), t * Vector3(x, 0, -large * 0.5), col_p)


## Une pyramide (un toit à quatre pans) sur un rectangle (repère « t », origine au milieu du haut des murs).
static func pyramide(st: SurfaceTool, t: Transform3D, lx: float, lz: float, haut: float, debord: float, col: Color) -> void:
	var x: float = lx * 0.5 + debord
	var z: float = lz * 0.5 + debord
	var s: Vector3 = t * Vector3(0, haut, 0)
	var c := [t * Vector3(-x, -0.1, -z), t * Vector3(x, -0.1, -z), t * Vector3(x, -0.1, z), t * Vector3(-x, -0.1, z)]
	for i in range(4):
		tri(st, c[i], c[(i + 1) % 4], s, col)


## Des créneaux le long de a -> b (le haut du mur à la hauteur de a, b), épais de « ep ».
static func creneaux(st: SurfaceTool, a: Vector3, b: Vector3, ep: float, col: Color, merlon: float = 0.9, haut: float = 0.9) -> void:
	var d: Vector3 = b - a
	var l: float = d.length()
	if l < 0.5:
		return
	var n: int = maxi(1, int(l / (merlon * 2.0)))
	var pas: float = l / n
	var bs := Basis(d.normalized(), Vector3.UP, d.normalized().cross(Vector3.UP).normalized())
	for i in range(n):
		var c: Vector3 = a + d.normalized() * (pas * (i + 0.5)) + Vector3(0, haut * 0.5, 0)
		boite(st, c, Vector3(pas * 0.55, haut, ep), bs, col)


## Un câble qui pend entre a et b (flèche « f »), en petits tubes.
static func cable(st: SurfaceTool, a: Vector3, b: Vector3, f: float, r: float, col: Color, n: int = 8) -> void:
	var prev: Vector3 = a
	for i in range(1, n + 1):
		var t: float = float(i) / n
		var p: Vector3 = a.lerp(b, t) - Vector3(0, f * 4.0 * t * (1.0 - t), 0)
		tube(st, prev, p, r, r, col, 4, false)
		prev = p


## Le repère d'un bâtiment : son pied au milieu de la façade (« face » : vers la rue), x vers la droite de
## qui regarde la façade… depuis la rue (donc vers la gauche du bâtiment), z vers la rue.
static func repere(pied: Vector3, face: Vector3) -> Transform3D:
	face.y = 0.0
	face = face.normalized()
	var x: Vector3 = Vector3.UP.cross(face).normalized()
	return Transform3D(Basis(x, Vector3.UP, face), pied)
