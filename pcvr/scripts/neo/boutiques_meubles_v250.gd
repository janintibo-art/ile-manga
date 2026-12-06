extends RefCounted
## V250 : les boutiques de Néopolis, dedans (boutiques_dedans_v250) : le repère de la boutique, sa coque
## (le sol, les murs, le plafond et ses lumières, la devanture vue de dedans : l'allège et sa tablette, les
## vitres, les montants, la porte vitrée qui s'ouvre quand quelqu'un passe), et les meubles qu'on retrouve
## dans chaque métier (comptoirs, rayons chargés, frigos, gondoles, tabourets, tables, écrans, affiches).
## Les meubles de chaque métier sont dans boutiques_metiers_v250, aux places que la vitrine montre
## (vitrine_v249).
##
## Le repère « de la vitrine » (C.X, C.Z) : x de 0 à W le long de la vitrine, la porte toujours à gauche
## (une boutique dont la porte est à droite est retournée), z de 0 (la vitre) à D (le mur du fond) ; un
## angle (en degrés) de 0 regarde la vitrine, 180 le fond, 90 le mur de droite.

const B = preload("res://scripts/boutiques_v170.gd")
const V249 = preload("res://scripts/neo/boutiques_v249.gd")
const Metiers = preload("res://scripts/neo/boutiques_metiers_v250.gd")
const TX := "neo250/"
const Y_VITRE: float = 2.86
const Y_PORTE: float = 2.4

## Les faces d'une boîte, dans le repère de la vitrine
const F_D := 1          # vers la droite (+x)
const F_G := 2          # vers la gauche
const F_H := 4          # le dessus
const F_B := 8          # le dessous
const F_AV := 16        # vers la vitrine
const F_AR := 32        # vers le fond
const TOUT := 63


class Ctx:
	var M
	var R
	var k
	var met: String = ""
	var nom: String = ""
	var W: float = 6.0
	var D: float = 6.0
	var H: float = 3.2
	var mir: bool = false
	var mil: bool = false
	var px: float = 1.0                  # le milieu de la porte (repère de la vitrine)
	var pw: float = 1.0                  # sa largeur
	var al: float = 0.4                  # l'allège (le bas des vitres)
	var xr: float = 2.0                  # au-delà, on n'est plus dans le passage de la porte
	var graine: float = 0.5
	var heure: float = 12.0
	var nuit: bool = false
	var ouvert: bool = true
	var cadre: Color = Color(0.2, 0.2, 0.22)
	var cadre_mat: String = "cadre"
	var lum: Color = Color(1.0, 0.92, 0.82)
	var rng := RandomNumberGenerator.new()
	var bq: Dictionary = {}
	var porte_noeud: Node3D               # la porte vitrée (elle s'ouvre : boutiques_gens_v250)
	var porte_ouv: float = 0.0
	var anims: Array = []                 # [noeud, sorte, …] : ce qui bouge

	## Du repère de la vitrine à celui de la pièce
	func X(x: float) -> float:
		return (W - x if mir else x) - W * 0.5

	func Z(z: float) -> float:
		return D * 0.5 - z

	func A(a: float) -> float:
		return -a if mir else a

	func L(x: float, y: float, z: float, a: float = 0.0) -> Transform3D:
		return R.L(X(x), y, Z(z), A(a))

	func P(x: float, y: float, z: float) -> Vector3:
		return R.P(X(x), y, Z(z))

	## Une direction (repère de la vitrine) dans le monde
	func dir(dx: float, dz: float) -> Vector3:
		return (R.xf0.basis * Vector3(-dx if mir else dx, 0.0, -dz)).normalized()

	## Un regard d'angle a (repère de la vitrine) dans le monde
	func regard(a: float) -> Vector3:
		return (R.xf0.basis * (Basis(Vector3.UP, deg_to_rad(A(a))) * Vector3(0, 0, 1))).normalized()

	func faces(f: int) -> int:
		var o: int = f & (F_H | F_B)
		if f & F_D:
			o |= 2 if mir else 1
		if f & F_G:
			o |= 1 if mir else 2
		if f & F_AV:
			o |= 16
		if f & F_AR:
			o |= 32
		return o

	## Une boîte, de (x0, y0, z0) à (x1, y1, z1)
	func boite(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, cle: String, tuile: float = 1.0, f: int = TOUT) -> void:
		k.box(L((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(absf(x1 - x0), absf(y1 - y0), absf(z1 - z0)), cle, tuile, faces(f))

	## Une collision de boîte (et la place prise au sol)
	func bloc(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, garde: bool = true) -> void:
		k.col_box(L((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(absf(x1 - x0), absf(y1 - y0), absf(z1 - z0)))
		if garde:
			R.reserve(X((x0 + x1) * 0.5), Z((z0 + z1) * 0.5), absf(x1 - x0), absf(z1 - z0))

	func garde(x0: float, z0: float, x1: float, z1: float) -> void:
		R.reserve(X((x0 + x1) * 0.5), Z((z0 + z1) * 0.5), absf(x1 - x0), absf(z1 - z0))

	func libre(x0: float, z0: float, x1: float, z1: float) -> bool:
		return R.is_free(X((x0 + x1) * 0.5), Z((z0 + z1) * 0.5), absf(x1 - x0), absf(z1 - z0))

	## Un cylindre dressé (de y à y + h)
	func cyl(x: float, y: float, z: float, r0: float, r1: float, h: float, cle: String, seg: int = 12, bouts: bool = true) -> void:
		k.cyl(L(x, y, z), r0, r1, h, cle, seg, bouts)


# =================================================================== le repère

static func contexte(M) -> Ctx:
	var C := Ctx.new()
	C.M = M
	C.R = M.R
	C.k = M.R.kit
	C.met = str(M.cur.get("metier", "")).trim_prefix("neo_")
	C.nom = str(M.cur.get("nom170", ""))
	var t: Vector2 = M.cur.get("taille250", Vector2(6, 6))
	C.W = t.x
	C.D = t.y
	C.H = 3.2
	M.R.H = C.H
	var bq: Dictionary = B.L250.boutique(M)
	C.bq = bq
	var pc: float = float(bq.get("pc", C.W * 0.5))
	C.pw = float(bq.get("pw", 1.0))
	C.al = float(bq.get("al", 0.4))
	C.graine = float(bq.get("graine", 0.5))
	C.mil = absf(pc - C.W * 0.5) < 0.3
	C.mir = not C.mil and pc > C.W * 0.5
	C.px = C.W - pc if C.mir else pc
	C.xr = C.px + C.pw * 0.5 + 0.45
	var m: Dictionary = V249.METIERS.get(C.met, {})
	C.cadre = m.get("cadre", Color(0.2, 0.2, 0.22))
	C.cadre_mat = str(m.get("cadre_mat", "cadre"))
	C.lum = m.get("lum", Color(1.0, 0.92, 0.82))
	C.heure = float(M.ctx.get("hour", 12.0))
	C.nuit = C.heure >= 19.5 or C.heure < 6.5
	C.rng.seed = hash(str(M.cur.get("id", ""))) + 250
	return C


# =================================================================== les matières

static var _brutes: Dictionary = {}


## Une image (textures/…) : importée, ou lue telle quelle (la copie du casque n'importe pas les images neuves)
static func tex(C: Ctx, chemin: String) -> Texture2D:
	var t: Texture2D = C.R._tex(chemin)
	if t != null:
		return t
	if _brutes.has(chemin):
		return _brutes[chemin]
	var p: String = "res://assets/textures/" + chemin
	var im: Image = null
	if FileAccess.file_exists(p):
		im = Image.load_from_file(ProjectSettings.globalize_path(p))
	var t2: Texture2D = null
	if im != null and not im.is_empty():
		im.generate_mipmaps()
		t2 = ImageTexture.create_from_image(im)
	_brutes[chemin] = t2
	return t2


## La palette d'un métier (pour boutiques_v170.shell : le sol, le mur, le bas, le plafond) : [image, teinte, répétition]
static func palette(met: String) -> Dictionary:
	var beton := ["neo156/beton_cire.png", Color(0.82, 0.82, 0.8), 3.0]
	var plafond := ["neo156/plafond_dalles.png", Color(0.95, 0.95, 0.94), 1.8]
	var enduit := ["neo156/enduit.png", Color(0.93, 0.92, 0.9), 2.5]
	var p := {"sol": beton, "mur": enduit, "bas": ["neo156/panneaux_metal.png", Color(0.3, 0.3, 0.32), 1.6], "plafond": plafond, "fenetre": "aucune", "sans_poutres": true, "sans_lampe": true}
	match met:
		"konbini", "pharmacie":
			p["sol"] = ["neo156/carrelage.png", Color(0.95, 0.95, 0.94), 1.2]
			p["mur"] = ["neo156/enduit.png", Color(0.96, 0.96, 0.95), 2.5]
		"laverie":
			p["sol"] = ["maisons/damier_noir_blanc.png", Color(0.95, 0.95, 0.95), 0.8]
			p["mur"] = ["neo156/enduit.png", Color(0.66, 0.84, 0.93), 2.5]
		"ramen", "raviolis":
			p["sol"] = [TX + "carreaux_terre.png", Color(1, 1, 1), 1.2]
			p["mur"] = [TX + "lattes_sombres.png", Color(1, 1, 1), 1.4]
			p["plafond"] = ["neo156/lattes_bois.png", Color(0.45, 0.32, 0.22), 1.4]
		"fleuriste":
			p["sol"] = ["neo156/beton_banche.png", Color(0.78, 0.78, 0.74), 2.5]
			p["mur"] = ["neo156/briques.png", Color(0.92, 0.9, 0.86), 2.0]
		"electronique", "jeux", "cybercafe":
			p["sol"] = ["neo156/sol_technique.png", Color(0.32, 0.33, 0.36), 1.6]
			p["mur"] = ["neo156/beton_cire.png", Color(0.2, 0.21, 0.25), 3.0]
			p["plafond"] = ["neo156/beton_cire.png", Color(0.08, 0.08, 0.1), 4.0]
		"mode", "agence":
			p["sol"] = ["neo156/bois_chene.png", Color(0.95, 0.92, 0.88), 1.6]
			p["mur"] = ["neo156/enduit.png", Color(0.95, 0.94, 0.91), 2.5]
		"cafe":
			p["sol"] = ["neo156/bois_noyer.png", Color(0.95, 0.9, 0.85), 1.6]
			p["mur"] = ["neo156/briques.png", Color(0.75, 0.55, 0.45), 2.0]
			p["plafond"] = ["neo156/lattes_bois.png", Color(0.6, 0.45, 0.32), 1.4]
		"boulangerie":
			p["sol"] = [TX + "carreaux_terre.png", Color(1.0, 0.9, 0.82), 1.2]
			p["mur"] = ["neo156/enduit.png", Color(0.95, 0.89, 0.76), 2.5]
		"bulles", "jus":
			p["sol"] = [TX + "terrazzo.png", Color(1, 1, 1), 1.6]
			p["mur"] = ["neo156/enduit.png", Color(1.0, 0.82, 0.86) if met == "bulles" else Color(1.0, 0.86, 0.5), 2.5]
		"librairie":
			p["sol"] = ["neo156/bois_chene.png", Color(0.8, 0.68, 0.55), 1.6]
			p["mur"] = ["neo156/enduit.png", Color(0.36, 0.44, 0.36), 2.5]
		"tatoueur":
			p["sol"] = ["maisons/damier_noir_blanc.png", Color(0.85, 0.85, 0.85), 0.8]
			p["mur"] = ["neo156/briques.png", Color(0.22, 0.2, 0.22), 2.0]
			p["plafond"] = ["neo156/beton_cire.png", Color(0.1, 0.1, 0.11), 4.0]
		"reparation":
			p["sol"] = ["neo156/beton_banche.png", Color(0.6, 0.6, 0.6), 2.5]
			p["mur"] = ["neo156/panneaux_metal.png", Color(0.55, 0.57, 0.6), 1.6]
		"epicerie":
			p["sol"] = [TX + "carreaux_terre.png", Color(0.9, 0.85, 0.8), 1.2]
			p["mur"] = ["neo156/enduit.png", Color(0.92, 0.88, 0.78), 2.5]
		"karaoke":
			p["sol"] = ["neo156/moquette.png", Color(0.35, 0.15, 0.4), 2.0]
			p["mur"] = ["neo156/papier_peint.png", Color(0.38, 0.16, 0.45), 2.0]
			p["plafond"] = ["neo156/beton_cire.png", Color(0.06, 0.04, 0.08), 4.0]
		"sushi":
			p["sol"] = ["neo156/bois_chene.png", Color(1.0, 0.95, 0.88), 1.6]
			p["mur"] = [TX + "lattes_claires.png", Color(1, 1, 1), 1.4]
		"coiffeur":
			p["sol"] = ["maisons/damier_noir_blanc.png", Color(0.95, 0.95, 0.95), 0.8]
			p["mur"] = ["neo156/enduit.png", Color(0.97, 0.9, 0.9), 2.5]
		"poissonnerie":
			p["sol"] = ["neo156/carrelage.png", Color(0.78, 0.86, 0.9), 1.2]
			p["mur"] = [TX + "faience_metro.png", Color(1, 1, 1), 1.0]
		"a_louer", "ferme":
			p["sol"] = ["neo156/beton_banche.png", Color(0.7, 0.7, 0.68), 2.5]
			p["mur"] = ["neo156/beton_banche.png", Color(0.85, 0.84, 0.8), 2.5]
		"bijoux":
			p["sol"] = ["neo156/marbre_noir.png", Color(0.9, 0.9, 0.9), 1.6]
			p["mur"] = ["neo156/papier_peint.png", Color(0.3, 0.22, 0.16), 2.0]
	return p


## Une matière de couleur (mise en cache dans la pièce)
static func mc(C: Ctx, cle: String, c: Color, rough: float = 0.6, metal: float = 0.0, emit: float = 0.0) -> String:
	return B._c(C.R, cle, c, rough, metal, emit)


## Une matière d'image (et son relief s'il existe)
static func mt(C: Ctx, cle: String, chemin: String, teinte: Color = Color(1, 1, 1), rough: float = 0.8, metal: float = 0.0) -> String:
	if C.R.mat(cle) == null:
		var m: StandardMaterial3D = C.R._texmat(chemin, teinte, rough)
		m.metallic = metal
		if m.albedo_texture == null:
			m.albedo_texture = tex(C, chemin)
		if m.albedo_texture == null:
			m.albedo_color = teinte * 0.85
		C.R._put(cle, m)
	return cle


## Une matière qui brille d'elle-même (un tube, une diode, un écran uni)
static func lueur(C: Ctx, cle: String, c: Color, force: float = 1.6) -> String:
	if C.R.mat(cle) == null:
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = force
		m.roughness = 0.4
		C.R._put(cle, m)
	return cle


## Un verre (transparent), teinté
static func verre(C: Ctx, cle: String, c: Color = Color(0.85, 0.92, 0.96), a: float = 0.12) -> String:
	if C.R.mat(cle) == null:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(c.r, c.g, c.b, a)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = 0.04
		m.metallic_specular = 0.9
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		C.R._put(cle, m)
	return cle


## Une image de l'atlas des étiquettes ou des affiches (textures/neo250/…) ; « brille » : un peu de lumière
static func atlas(C: Ctx, cle: String, chemin: String, brille: float = 0.0, rough: float = 0.55) -> String:
	if C.R.mat(cle) == null:
		var m := StandardMaterial3D.new()
		var t: Texture2D = tex(C, chemin)
		m.albedo_texture = t
		m.roughness = rough
		if t == null:
			m.albedo_color = Color(0.85, 0.8, 0.7)
		if brille > 0.0:
			m.emission_enabled = true
			m.emission_texture = t
			m.emission = Color(0, 0, 0)
			m.emission_energy_multiplier = brille
		C.R._put(cle, m)
	return cle


## Les matières de toutes les boutiques
static func matieres(C: Ctx) -> void:
	mc(C, "blanc250", Color(0.93, 0.93, 0.92), 0.5)
	mc(C, "blanc_mat250", Color(0.9, 0.9, 0.88), 0.85)
	mc(C, "gris250", Color(0.55, 0.56, 0.58), 0.6)
	mc(C, "anthracite250", Color(0.16, 0.17, 0.19), 0.5)
	mc(C, "noir250", Color(0.04, 0.04, 0.05), 0.35)
	mc(C, "caoutchouc250", Color(0.06, 0.06, 0.06), 0.9)
	mc(C, "chrome250", Color(0.86, 0.87, 0.9), 0.12, 0.95)
	mc(C, "alu250", Color(0.75, 0.76, 0.78), 0.35, 0.8)
	mc(C, "laiton250", Color(0.85, 0.66, 0.32), 0.3, 0.9)
	mt(C, "inox250", "neo156/inox_brosse.png", Color(0.9, 0.9, 0.93), 0.32, 0.75)
	mt(C, "chene250", "neo156/bois_chene.png", Color(1, 1, 1), 0.6)
	mt(C, "noyer250", "neo156/bois_noyer.png", Color(1, 1, 1), 0.55)
	mt(C, "lattes250", "neo156/lattes_bois.png", Color(0.9, 0.78, 0.62), 0.7)
	mt(C, "marbre250", "neo156/marbre_blanc.png", Color(1, 1, 1), 0.15)
	mt(C, "marbre_noir250", "neo156/marbre_noir.png", Color(1, 1, 1), 0.15)
	mt(C, "cuir250", "neo156/cuir.png", Color(0.55, 0.32, 0.2), 0.55)
	mt(C, "cuir_noir250", "neo156/cuir.png", Color(0.14, 0.13, 0.13), 0.5)
	mt(C, "tissu250", "neo156/tissu.png", Color(0.35, 0.38, 0.45), 0.95)
	mt(C, "beton250", "neo156/beton_cire.png", Color(0.75, 0.75, 0.74), 0.7)
	verre(C, "verre250")
	verre(C, "vitre250", Color(0.75, 0.85, 0.9), 0.07)
	lueur(C, "led250", Color(1.0, 0.97, 0.92), 2.2)
	lueur(C, "led_chaude250", Color(1.0, 0.82, 0.58), 2.0)
	atlas(C, "etiq250", TX + "etiquettes.png", 0.0, 0.5)
	atlas(C, "affiche250", TX + "affiches.png", 0.25, 0.6)
	atlas(C, "menus_lum250", TX + "affiches.png", 0.9, 0.4)
	mc(C, "cadre250", C.cadre, 0.35, 0.5 if C.cadre_mat == "cadre" else 0.0)
	mc(C, "allege250", Color(0.88, 0.88, 0.86), 0.85)
	mc(C, "tablette250", Color(0.9, 0.9, 0.88), 0.45)
	mc(C, "plinthe250", Color(0.15, 0.15, 0.16), 0.5)
	Metiers.matieres(C)
	# les couleurs des produits (les corps des paquets, des bouteilles, des boîtes)
	var pal: Array = [Color(0.85, 0.15, 0.15), Color(0.95, 0.6, 0.1), Color(0.95, 0.85, 0.2), Color(0.3, 0.65, 0.25), Color(0.15, 0.45, 0.8),
		Color(0.55, 0.25, 0.65), Color(0.95, 0.5, 0.65), Color(0.92, 0.92, 0.9), Color(0.2, 0.2, 0.22), Color(0.55, 0.35, 0.2),
		Color(0.2, 0.7, 0.7), Color(0.8, 0.2, 0.45)]
	for i in range(pal.size()):
		mc(C, "prod%d_250" % i, pal[i], 0.45)


# =================================================================== la coque

static func coque(C: Ctx) -> void:
	matieres(C)
	var R = C.R
	# (les images des sols et des murs neuves : lues telles quelles si elles ne sont pas importées)
	for cle in ["sol", "mur", "bas", "plafond"]:
		var m0: Material = R.mat(cle)
		if m0 is StandardMaterial3D and (m0 as StandardMaterial3D).albedo_texture == null and R.pal.has(cle):
			var tt: Texture2D = tex(C, str((R.pal[cle] as Array)[0]))
			if tt != null:
				(m0 as StandardMaterial3D).albedo_texture = tt
	var k = C.k
	var W: float = C.W
	var D: float = C.D
	var H: float = C.H
	var hw: float = W * 0.5
	var hd: float = D * 0.5
	var pal: Dictionary = R.pal
	# le sol et le plafond
	k.box(R.L(0, -0.1, 0), Vector3(W, 0.2, D), "sol", float((pal["sol"] as Array)[2]), 4)
	k.col_box(R.L(0, -0.25, 0), Vector3(W + 1.0, 0.5, D + 1.0))
	k.box(R.L(0, H + 0.1, 0), Vector3(W, 0.2, D), "plafond", float((pal["plafond"] as Array)[2]), 8)
	k.col_box(R.L(0, H + 0.35, 0), Vector3(W + 1.0, 0.5, D + 1.0))
	# le fond et les côtés : l'enduit, une plinthe
	var tm: float = float((pal["mur"] as Array)[2])
	for e in [[R.L(0, 0, -hd, 0), W], [R.L(-hw, 0, 0, 90), D], [R.L(hw, 0, 0, -90), D]]:
		var xf: Transform3D = e[0]
		var lg: float = float(e[1])
		k.box(xf * Transform3D(Basis(), Vector3(0, H * 0.5, 0.01)), Vector3(lg, H, 0.02), "mur", tm, 16)
		k.box(xf * Transform3D(Basis(), Vector3(0, 0.05, 0.025)), Vector3(lg, 0.1, 0.03), "plinthe250" if R.mat("plinthe250") != null else "anthracite250", 1.0, 16 + 4)
	var ep: float = 0.3
	k.col_box(R.L(0, H * 0.5, -hd - ep * 0.5), Vector3(W + 2.0 * ep, H + 0.4, ep))
	for sx in [-1.0, 1.0]:
		k.col_box(R.L(sx * (hw + ep * 0.5), H * 0.5, 0), Vector3(ep, H + 0.4, D + 2.0 * ep))
	# l'ombre de l'immeuble autour de la boutique (on ne la voit pas) : une dalle au-dessus, le fond et les
	# côtés, épais et débordants, pour que le soleil n'entre que par la vitrine (sans filet de lumière le long
	# des arêtes du plafond). Le devant reste ouvert, sous la dalle.
	for o in [[Vector3(0, H + 0.45, -0.2), Vector3(W + 1.2, 0.5, D + 0.8)], [Vector3(0, H * 0.5, -hd - 0.3), Vector3(W + 1.2, H + 1.4, 0.5)],
			[Vector3(-hw - 0.3, H * 0.5, -0.2), Vector3(0.5, H + 1.4, D + 0.8)], [Vector3(hw + 0.3, H * 0.5, -0.2), Vector3(0.5, H + 1.4, D + 0.8)]]:
		var om := MeshInstance3D.new()
		var ob := BoxMesh.new()
		ob.size = o[1]
		om.mesh = ob
		om.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		C.M.room.add_child(om)
		om.global_transform = R.L(o[0].x, o[0].y, o[0].z)
	_devanture(C)
	_plafond(C)


## La devanture vue de dedans : l'allège et sa tablette, les vitres (on voit la rue au travers), les
## montants aux mêmes places que dehors, la traverse, le bandeau de mur au-dessus, la porte vitrée et son
## imposte ; une collision tout du long (on ressort par « E : sortir »).
static func _devanture(C: Ctx) -> void:
	var W: float = C.W
	var D: float = C.D
	var H: float = C.H
	var al: float = C.al
	var p0: float = C.px - C.pw * 0.5
	var p1: float = C.px + C.pw * 0.5
	var cad: String = "cadre250"
	# le bandeau de mur au-dessus des vitres
	C.boite(0.0, Y_VITRE + 0.06, -0.02, W, H, 0.16, "mur", 2.5, F_AR | F_B)
	C.boite(0.0, Y_VITRE, -0.02, W, Y_VITRE + 0.06, 0.08, cad, 1.0, F_AR | F_B)
	# de part et d'autre de la porte : l'allège, la vitre, les montants
	for part in [[0.0, p0 - 0.06], [p1 + 0.06, W]]:
		var u0: float = part[0]
		var u1: float = part[1]
		if u1 - u0 < 0.05:
			continue
		if u1 - u0 < 0.25:
			C.boite(u0, 0.0, -0.02, u1, Y_VITRE, 0.1, cad, 1.0, F_AR | F_D | F_G)
			continue
		if al > 0.01:
			C.boite(u0, 0.0, -0.02, u1, al, 0.12, "allege250" if C.R.mat("allege250") != null else "blanc_mat250", 1.0, F_AR | F_H)
			# la tablette (on y pose des choses, on s'y accoude)
			C.boite(u0, al, -0.02, u1, al + 0.035, 0.2, "tablette250" if C.R.mat("tablette250") != null else "blanc250", 1.0, TOUT)
		C.boite(u0, al - 0.02 if al > 0.01 else 0.0, -0.02, u1, (al if al > 0.01 else 0.0) + 0.04, 0.06, cad, 1.0, F_AR | F_H)
		# la vitre (vue de dedans ; dehors, la vitrine a la sienne)
		C.k.quad(C.L((u0 + u1) * 0.5, (al + Y_VITRE) * 0.5, 0.035, 0.0), u1 - u0, Y_VITRE - al, "vitre250")
		# les montants : un tous les 1,6 m au plus (comme dehors)
		var nm: int = int(floor((u1 - u0) / 1.6))
		for j in range(1, nm + 1):
			var x: float = lerpf(u0, u1, float(j) / (nm + 1))
			C.boite(x - 0.03, al, -0.02, x + 0.03, Y_VITRE, 0.07, cad, 1.0, F_AR | F_D | F_G)
		# les bords contre les murs
		C.boite(u0, al, -0.02, u0 + 0.05, Y_VITRE, 0.08, cad, 1.0, F_AR | F_D)
		C.boite(u1 - 0.05, al, -0.02, u1, Y_VITRE, 0.08, cad, 1.0, F_AR | F_G)
	# la porte : son cadre, l'imposte, le seuil
	C.boite(p0 - 0.06, 0.0, -0.02, p0, Y_VITRE, 0.1, cad, 1.0, F_AR | F_D | F_G)
	C.boite(p1, 0.0, -0.02, p1 + 0.06, Y_VITRE, 0.1, cad, 1.0, F_AR | F_D | F_G)
	C.boite(p0, Y_PORTE, -0.02, p1, Y_PORTE + 0.07, 0.1, cad, 1.0, F_AR | F_B)
	C.k.quad(C.L(C.px, (Y_PORTE + 0.07 + Y_VITRE) * 0.5, 0.035, 0.0), C.pw, Y_VITRE - Y_PORTE - 0.07, "vitre250")
	C.boite(p0, 0.0, -0.02, p1, 0.012, 0.25, "alu250", 1.0, F_H)
	# un paillasson
	var tapis: String = mc(C, "paillasson250", Color(0.12, 0.12, 0.13), 1.0)
	C.boite(C.px - minf(0.6, C.pw * 0.5), 0.0, 0.3, C.px + minf(0.6, C.pw * 0.5), 0.015, 1.0, tapis, 1.0, F_H | F_AV | F_AR | F_D | F_G)
	# la collision de la façade (la porte comprise)
	C.k.col_box(C.L(W * 0.5, C.H * 0.5, -0.09), Vector3(W + 0.6, C.H + 0.4, 0.42))
	_porte(C, p0, p1)


## La porte vitrée : un nœud à part (elle s'ouvre vers l'intérieur, sur ses gonds, quand quelqu'un passe)
static func _porte(C: Ctx, p0: float, p1: float) -> void:
	var g := Node3D.new()
	g.name = "Porte_v250"
	C.M.room.add_child(g)
	# les gonds du côté du mur le plus proche (la porte s'ouvre contre lui)
	var gond_g: bool = C.px < C.W * 0.5 or C.mil
	var xg: float = p0 if gond_g else p1
	g.global_transform = Transform3D(C.R.xf0.basis * Basis(Vector3.UP, deg_to_rad(C.A(0.0))), C.P(xg, 0.0, 0.02))
	var w: float = p1 - p0
	var sg: float = 1.0 if gond_g else -1.0
	var cad: Material = C.R.mat("cadre250")
	var vit: Material = C.R.mat("verre250")
	var chrome: Material = C.R.mat("chrome250")
	var feuille := Node3D.new()
	g.add_child(feuille)
	# (le repère du nœud : x le long de la vitrine dans le sens de la pièce ; on retourne si la boutique l'est)
	var sx: float = sg * (-1.0 if C.mir else 1.0)
	for e in [[Vector3(sx * w * 0.5, 0.04, 0.0), Vector3(w, 0.08, 0.05), cad], [Vector3(sx * w * 0.5, Y_PORTE - 0.06, 0.0), Vector3(w, 0.07, 0.05), cad],
			[Vector3(sx * 0.03, Y_PORTE * 0.5, 0.0), Vector3(0.06, Y_PORTE - 0.02, 0.05), cad], [Vector3(sx * (w - 0.03), Y_PORTE * 0.5, 0.0), Vector3(0.06, Y_PORTE - 0.02, 0.05), cad],
			[Vector3(sx * w * 0.5, Y_PORTE * 0.5, 0.0), Vector3(w - 0.1, Y_PORTE - 0.15, 0.012), vit],
			[Vector3(sx * w * 0.5, 1.02, -0.07), Vector3(w * 0.7, 0.035, 0.035), chrome],
			[Vector3(sx * w * 0.2, 1.02, -0.045), Vector3(0.03, 0.03, 0.05), chrome], [Vector3(sx * w * 0.8, 1.02, -0.045), Vector3(0.03, 0.03, 0.05), chrome]]:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = e[1]
		mi.mesh = bm
		mi.material_override = e[2]
		mi.position = e[0]
		feuille.add_child(mi)
	C.porte_noeud = feuille
	feuille.set_meta("sens", sg * (-1.0 if C.mir else 1.0))


## Le plafond et ses lumières : des rampes (0), des spots (1), des suspensions (2), la pénombre et ses
## néons (3) ; les lampes (de deux à quatre, sans ombre en VR)
static func _plafond(C: Ctx) -> void:
	var st: int = Metiers.style_plafond(C.met)
	var W: float = C.W
	var D: float = C.D
	var H: float = C.H
	var lum: Color = Metiers.lumiere(C.met)
	var led: String = lueur(C, "led_piece250", lum.lerp(Color(1, 1, 1), 0.5), 2.4 if st != 3 else 1.2)
	match st:
		0:
			var n: int = clampi(int(W / 2.0), 1, 4)
			for i in range(n):
				var x: float = W * (i + 0.5) / n
				C.boite(x - 0.08, H - 0.05, 0.8, x + 0.08, H, D - 0.6, "alu250", 1.0, F_B | F_D | F_G)
				C.boite(x - 0.06, H - 0.055, 0.85, x + 0.06, H - 0.045, D - 0.65, led, 1.0, F_B)
		1:
			var nx: int = clampi(int(W / 1.6), 1, 6)
			var nz: int = clampi(int(D / 1.6), 2, 4)
			for i in range(nx):
				for j in range(nz):
					var x2: float = W * (i + 0.5) / nx
					var z2: float = D * (j + 0.5) / nz
					C.cyl(x2, H - 0.02, z2, 0.07, 0.07, 0.02, "anthracite250", 10)
					C.cyl(x2, H - 0.025, z2, 0.05, 0.05, 0.006, led, 10)
		2:
			pass
		3:
			# des tubes de néon le long des murs, en haut
			var c3: Color = Metiers.lumiere(C.met)
			var neon: String = lueur(C, "neon_piece250", c3, 2.6)
			C.boite(0.05, H - 0.25, 0.6, 0.09, H - 0.21, D - 0.3, neon, 1.0, TOUT)
			C.boite(W - 0.09, H - 0.25, 0.6, W - 0.05, H - 0.21, D - 0.3, neon, 1.0, TOUT)
			C.boite(0.3, H - 0.25, D - 0.09, W - 0.3, H - 0.21, D - 0.05, neon, 1.0, TOUT)
	# les lampes
	var nl: int = clampi(int(W * D / 14.0) + 1, 1, 3)
	for i in range(nl):
		var x: float = W * (i + 0.5) / nl
		var l := OmniLight3D.new()
		l.light_color = lum
		l.light_energy = 1.5 if st != 3 else 1.0
		l.omni_range = maxf(W / nl, D) * 1.1 + 1.5
		l.omni_attenuation = 1.0
		l.light_specular = 0.35
		l.shadow_enabled = i == 0 and C.R.pc and not bool(C.M.main.get("xr_active"))
		C.M.room.add_child(l)
		l.global_position = C.P(x, H - 0.5, D * 0.55)
		C.R.lights.append(l)


# =================================================================== les meubles (communs)

static func meubler(C: Ctx) -> Dictionary:
	var plan := {"vendeur": [], "caisse": [], "flane": [], "sieges": [], "repas": false, "debout": []}
	Metiers.meubler(C, plan)
	return plan


## Un comptoir moderne (de x0 à x1, de z0 à z1, haut de h) : le corps, le plateau qui déborde côté client,
## la plinthe en retrait ; « cote » : où sont les clients (F_AV vers la vitrine, F_G, F_D)
static func comptoir(C: Ctx, x0: float, z0: float, x1: float, z1: float, h: float, corps: String, dessus: String, cote: int = F_AV) -> void:
	var dx: float = 0.04 if cote == F_D else (-0.04 if cote == F_G else 0.0)
	var dz: float = -0.04 if cote == F_AV else (0.04 if cote == F_AR else 0.0)
	C.boite(x0 + 0.04, 0.0, z0 + 0.04, x1 - 0.04, 0.1, z1 - 0.04, "noir250", 1.0, TOUT & ~F_B)
	C.boite(x0, 0.1, z0, x1, h - 0.04, z1, corps, 1.0, TOUT & ~F_B)
	C.boite(minf(x0, x0 + dx), h - 0.04, minf(z0, z0 + dz), maxf(x1, x1 + dx), h, maxf(z1, z1 + dz), dessus, 1.0, TOUT)
	C.bloc(x0, 0.0, z0, x1, h, z1)


## Une caisse moderne : la tablette sur son pied, le lecteur de cartes, l'imprimante
static func caisse(C: Ctx, x: float, y: float, z: float, a: float) -> void:
	var xf: Transform3D = C.L(x, y, z, a)
	var k = C.k
	k.box(xf * Transform3D(Basis(), Vector3(0, 0.01, 0)), Vector3(0.18, 0.02, 0.14), "anthracite250", 1.0)
	k.box(xf * Transform3D(Basis(), Vector3(0, 0.12, -0.02)), Vector3(0.03, 0.22, 0.03), "anthracite250", 1.0)
	var ec: String = lueur(C, "ecran_caisse250", Color(0.55, 0.75, 0.95), 1.1)
	k.box(xf * Transform3D(Basis(Vector3.RIGHT, -0.35), Vector3(0, 0.26, 0.0)), Vector3(0.3, 0.2, 0.02), "noir250", 1.0)
	k.box(xf * Transform3D(Basis(Vector3.RIGHT, -0.35), Vector3(0, 0.26, -0.012)), Vector3(0.27, 0.17, 0.004), ec, 1.0)
	k.box(xf * Transform3D(Basis(), Vector3(0.26, 0.035, 0.06)), Vector3(0.08, 0.07, 0.13), "noir250", 1.0)
	k.box(xf * Transform3D(Basis(), Vector3(-0.27, 0.05, 0.0)), Vector3(0.14, 0.1, 0.16), "blanc250", 1.0)


## Une étiquette (une case de l'atlas des étiquettes, 16 × 16) posée à plat, tournée vers « vers »
static func etiquette(C: Ctx, c: Vector3, vers: Vector3, w: float, h: float, case_i: int, cle: String = "etiq250") -> void:
	var cx: int = case_i % 16
	var cy: int = (case_i / 16) % 16
	var b := Basis.looking_at(vers, Vector3.UP if absf(vers.y) < 0.9 else Vector3.FORWARD)
	C.k.quad(Transform3D(b, c), w, h, cle, Vector2(cx / 16.0 + 0.002, cy / 16.0 + 0.002), Vector2((cx + 1) / 16.0 - 0.002, (cy + 1) / 16.0 - 0.002))


## Une affiche (un rectangle de l'atlas des affiches) : r en pixels sur 2048 × 2048
static func affiche(C: Ctx, x: float, y: float, z: float, a: float, w: float, h: float, r: Rect2, cle: String = "affiche250") -> void:
	var xf: Transform3D = C.L(x, y, z, a) * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	C.k.quad(xf, w, h, cle, r.position / 2048.0, r.end / 2048.0)


## Un rayon de produits le long de x (de x0 à x1), sur une planche à la hauteur y, vers « vers » (repère
## de la vitrine : F_AV, F_AR, F_G, F_D) ; z : le bord avant de la planche ; « sorte » : ce qu'on y range
static func rangee(C: Ctx, x0: float, x1: float, y: float, z: float, prof: float, hmax: float, cote: int, sorte: String, graine: int) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = graine
	var vers: Vector3 = _vers(C, cote)
	# (z : le bord de la planche du côté des clients ; les produits vont vers le fond de la planche)
	var sz: float = 1.0 if cote == F_AV else -1.0
	var x: float = x0 + 0.03
	var i: int = 0
	while x < x1 - 0.06:
		var d: Array = Metiers.produit(sorte, r, i)
		var w: float = d[0]
		var hh: float = minf(float(d[1]), hmax)
		var pr: float = minf(float(d[2]), prof - 0.04)
		var forme: String = d[3]
		var corps: String = d[4]
		var case_i: int = d[5]
		var n_rang: int = maxi(1, int(prof / maxf(pr, 0.05)) if forme != "livre" else 1)
		if x + w > x1:
			break
		for j in range(mini(n_rang, 3)):
			var zc: float = z + sz * (pr * 0.5 + 0.02 + j * (pr + 0.01))
			var cx: float = x + w * 0.5
			match forme:
				"boite", "livre", "sachet":
					C.boite(cx - w * 0.5, y, zc - pr * 0.5, cx + w * 0.5, y + hh, zc + pr * 0.5, corps, 1.0, TOUT & ~F_B)
					if j == 0 and case_i >= 0:
						var front: Vector3 = C.P(cx, y + hh * 0.5, zc - sz * (pr * 0.5 + 0.002))
						etiquette(C, front, vers, w * 0.92, hh * 0.92, case_i)
				"canette", "bouteille", "pot", "bocal":
					var rr: float = minf(w, pr) * 0.5
					if forme == "bouteille":
						C.cyl(cx, y, zc, rr, rr, hh * 0.68, corps, 10)
						C.cyl(cx, y + hh * 0.68, zc, rr, rr * 0.35, hh * 0.18, corps, 10, false)
						C.cyl(cx, y + hh * 0.86, zc, rr * 0.35, rr * 0.35, hh * 0.14, "noir250" if graine % 2 == 0 else "blanc250", 8)
					else:
						C.cyl(cx, y, zc, rr, rr, hh, corps, 12)
					if j == 0 and case_i >= 0:
						var front2: Vector3 = C.P(cx, y + hh * (0.35 if forme == "bouteille" else 0.5), zc - sz * (rr + 0.002))
						etiquette(C, front2, vers, rr * 1.6, hh * (0.4 if forme == "bouteille" else 0.62), case_i)
				"fruit":
					var rf: float = w * 0.45
					sphere(C, cx, y + rf, zc, rf, corps, 6)
		x += w + 0.012
		i += 1


static func _vers(C: Ctx, cote: int) -> Vector3:
	match cote:
		F_AV:
			return C.dir(0.0, -1.0)
		F_AR:
			return C.dir(0.0, 1.0)
		F_G:
			return C.dir(-1.0, 0.0)
	return C.dir(1.0, 0.0)


## Une étagère murale (de x0 à x1, contre un mur ; « cote » : vers où elle regarde), « rangs » planches,
## chargée de « sorte »
static func etagere(C: Ctx, x0: float, z0: float, x1: float, z1: float, h: float, rangs: int, cote: int, sorte: String, graine: int, bois: String = "blanc250") -> void:
	# (x0, z0, x1, z1 : son emprise au sol ; les planches vont le long de son grand côté)
	var le_long_x: bool = cote == F_AV or cote == F_AR
	C.boite(x0, 0.0, z0, x1, 0.1, z1, "anthracite250", 1.0, TOUT & ~F_B)
	if le_long_x:
		var zf: float = z1 if cote == F_AV else z0
		var ep: float = 0.03 * (1.0 if cote == F_AV else -1.0)
		C.boite(x0, 0.1, zf - ep, x1, h, zf, bois, 1.0, TOUT)
		for sx in [x0, x1 - 0.03]:
			C.boite(sx, 0.0, z0, sx + 0.03, h, z1, bois, 1.0, TOUT)
		for i in range(rangs):
			var y: float = 0.12 + (h - 0.2) * float(i) / rangs
			C.boite(x0 + 0.03, y, z0, x1 - 0.03, y + 0.025, z1, bois, 1.0, TOUT)
			var zb: float = z0 if cote == F_AV else z1
			rangee(C, x0 + 0.03, x1 - 0.03, y + 0.025, zb, absf(z1 - z0), (h - 0.2) / rangs - 0.06, cote, sorte, graine + i * 7)
			# l'étiquette des prix, au bord de la planche
			C.boite(x0 + 0.03, y - 0.03, zb - 0.006 * (1.0 if cote == F_AV else -1.0), x1 - 0.03, y + 0.02, zb, "blanc250", 1.0, F_AV if cote == F_AV else F_AR)
	else:
		var xf: float = x0 if cote == F_D else x1
		var ep2: float = 0.03 * (1.0 if cote == F_D else -1.0)
		C.boite(xf, 0.1, z0, xf + ep2, h, z1, bois, 1.0, TOUT)
		for sz in [z0, z1 - 0.03]:
			C.boite(x0, 0.0, sz, x1, h, sz + 0.03, bois, 1.0, TOUT)
		for i2 in range(rangs):
			var y2: float = 0.12 + (h - 0.2) * float(i2) / rangs
			C.boite(x0, y2, z0 + 0.03, x1, y2 + 0.025, z1 - 0.03, bois, 1.0, TOUT)
			rangee_z(C, z0 + 0.03, z1 - 0.03, y2 + 0.025, x1 if cote == F_D else x0, absf(x1 - x0), (h - 0.2) / rangs - 0.06, cote, sorte, graine + i2 * 7)
	C.bloc(x0, 0.0, z0, x1, h, z1)


## Un rayon le long de z (contre un mur de côté)
static func rangee_z(C: Ctx, z0: float, z1: float, y: float, x: float, prof: float, hmax: float, cote: int, sorte: String, graine: int) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = graine
	var vers: Vector3 = _vers(C, cote)
	var sx: float = 1.0 if cote == F_D else -1.0
	var z: float = z0 + 0.03
	var i: int = 0
	while z < z1 - 0.06:
		var d: Array = Metiers.produit(sorte, r, i)
		var w: float = d[0]
		var hh: float = minf(float(d[1]), hmax)
		var pr: float = minf(float(d[2]), prof - 0.04)
		var forme: String = d[3]
		var corps: String = d[4]
		var case_i: int = d[5]
		if z + w > z1:
			break
		var zc: float = z + w * 0.5
		for j in range(mini(maxi(1, int(prof / maxf(pr, 0.05))), 3)):
			var xc: float = x - sx * (pr * 0.5 + 0.02 + j * (pr + 0.01))
			match forme:
				"boite", "livre", "sachet":
					C.boite(xc - pr * 0.5, y, zc - w * 0.5, xc + pr * 0.5, y + hh, zc + w * 0.5, corps, 1.0, TOUT & ~F_B)
					if j == 0 and case_i >= 0:
						etiquette(C, C.P(xc + sx * (pr * 0.5 + 0.002), y + hh * 0.5, zc), vers, w * 0.92, hh * 0.92, case_i)
				"canette", "bouteille", "pot", "bocal":
					var rr: float = minf(w, pr) * 0.5
					C.cyl(xc, y, zc, rr, rr, hh, corps, 10)
					if j == 0 and case_i >= 0:
						etiquette(C, C.P(xc + sx * (rr + 0.002), y + hh * 0.45, zc), vers, rr * 1.6, hh * 0.55, case_i)
				"fruit":
					sphere(C, xc, y + w * 0.45, zc, w * 0.45, corps, 6)
		z += w + 0.012
		i += 1


## Une gondole (un rayonnage double, au milieu) : de z0 à z1, centrée en x, large de 0,6 m
static func gondole(C: Ctx, x: float, z0: float, z1: float, h: float, rangs: int, sorte_g: String, sorte_d: String, graine: int, aff: Rect2 = Rect2()) -> void:
	var e: float = 0.3
	C.boite(x - e, 0.0, z0, x + e, 0.12, z1, "anthracite250", 1.0, TOUT & ~F_B)
	C.boite(x - 0.025, 0.12, z0, x + 0.025, h, z1, "blanc250", 1.0, TOUT)
	for i in range(rangs):
		var y: float = 0.14 + (h - 0.24) * float(i) / rangs
		for s in [-1.0, 1.0]:
			C.boite(x + s * 0.025 if s > 0 else x - e, y, z0, x + e if s > 0 else x - 0.025, y + 0.022, z1, "blanc250", 1.0, TOUT)
			C.boite(x + s * (e - 0.005), y - 0.035, z0, x + s * e, y + 0.02, z1, "blanc250", 1.0, F_D if s > 0 else F_G)
			rangee_z(C, z0 + 0.02, z1 - 0.02, y + 0.022, x + s * e, e - 0.03, (h - 0.24) / rangs - 0.05, F_D if s > 0 else F_G, sorte_d if s > 0 else sorte_g, graine + i * 13 + (1 if s > 0 else 0))
	# les deux bouts : une affiche de promotion
	for zb in [z0, z1]:
		C.boite(x - e, h, zb - 0.01 if zb == z0 else zb - 0.02, x + e, h + 0.28, zb + 0.02 if zb == z0 else zb + 0.01, "blanc250", 1.0, TOUT)
		if aff.size.x > 0.0:
			affiche(C, x, h + 0.14, zb - 0.012 if zb == z0 else zb + 0.012, 0.0 if zb == z0 else 180.0, 0.39, 0.26, aff)
	C.bloc(x - e, 0.0, z0, x + e, h, z1)


## Une rangée de frigos (portes vitrées, l'intérieur éclairé, les bouteilles et les canettes)
static func frigos(C: Ctx, x0: float, x1: float, z: float, h: float, prof: float, graine: int) -> void:
	var n: int = maxi(1, int((x1 - x0) / 0.75))
	var w: float = (x1 - x0) / n
	var fond: String = lueur(C, "frigo_fond250", Color(0.92, 0.96, 1.0), 1.2)
	C.boite(x0, 0.0, z, x1, 0.15, z + prof, "anthracite250", 1.0, TOUT & ~F_B)
	C.boite(x0, h - 0.25, z, x1, h, z + prof, "blanc250", 1.0, TOUT & ~F_B)
	C.boite(x0, 0.15, z + prof - 0.03, x1, h - 0.25, z + prof, fond, 1.0, F_AV)
	for i in range(n):
		var xa: float = x0 + i * w
		C.boite(xa, 0.15, z, xa + 0.04, h - 0.25, z + prof, "alu250", 1.0, TOUT)
		for j in range(4):
			var y: float = 0.2 + (h - 0.5) * float(j) / 4.0
			C.boite(xa + 0.04, y, z + 0.06, xa + w, y + 0.012, z + prof - 0.04, "verre250", 1.0, F_H)
			rangee(C, xa + 0.05, xa + w - 0.02, y + 0.012, z + 0.05, prof - 0.1, (h - 0.5) / 4.0 - 0.05, F_AV, "boissons", graine + i * 11 + j)
		C.k.quad(C.L(xa + w * 0.5, (h - 0.1) * 0.5 + 0.07, z + 0.02, 180.0), w - 0.06, h - 0.45, "verre250")
		C.boite(xa + w - 0.1, h * 0.35, z - 0.02, xa + w - 0.08, h * 0.65, z, "alu250", 1.0, TOUT)
	C.boite(x1 - 0.04, 0.15, z, x1, h - 0.25, z + prof, "alu250", 1.0, TOUT)
	C.bloc(x0, 0.0, z, x1, h, z + prof)


## Un tabouret rond (pied chromé, assise de couleur) ; renvoie la hauteur de l'assise
static func tabouret(C: Ctx, x: float, z: float, h: float, assise: String) -> float:
	C.cyl(x, 0.0, z, 0.2, 0.2, 0.02, "chrome250", 14)
	C.cyl(x, 0.02, z, 0.025, 0.025, h - 0.08, "chrome250", 8, false)
	C.k.ring(C.L(x, h * 0.35, z), 0.15, 0.17, 0.02, "chrome250", 14)
	C.cyl(x, h - 0.07, z, 0.17, 0.18, 0.07, assise, 16)
	C.k.col_cyl(C.P(x, 0.0, z), 0.18, h)
	C.garde(x - 0.2, z - 0.2, x + 0.2, z + 0.2)
	return h


## Une chaise (assise, dossier, quatre pieds) ; a : vers où regarde celui qui s'assoit
static func chaise(C: Ctx, x: float, z: float, a: float, bois: String, assise: String = "") -> float:
	var xf: Transform3D = C.L(x, 0.0, z, a)
	var k = C.k
	var hs: float = 0.46
	for sx in [-0.19, 0.19]:
		for sz in [-0.19, 0.19]:
			k.box(xf * Transform3D(Basis(), Vector3(sx, hs * 0.5, sz)), Vector3(0.035, hs, 0.035), bois, 1.0)
	k.box(xf * Transform3D(Basis(), Vector3(0, hs, 0)), Vector3(0.44, 0.04, 0.42), assise if assise != "" else bois, 1.0)
	k.box(xf * Transform3D(Basis(), Vector3(0, hs + 0.24, -0.2)), Vector3(0.42, 0.3, 0.03), bois, 1.0)
	for sx2 in [-0.19, 0.19]:
		k.box(xf * Transform3D(Basis(), Vector3(sx2, hs + 0.2, -0.2)), Vector3(0.035, 0.42, 0.035), bois, 1.0)
	C.k.col_box(xf * Transform3D(Basis(), Vector3(0, hs * 0.5, 0)), Vector3(0.44, hs, 0.42))
	C.garde(x - 0.23, z - 0.23, x + 0.23, z + 0.23)
	return hs + 0.02


## Une table ronde (plateau, pied central, piètement)
static func table_ronde(C: Ctx, x: float, z: float, r: float, h: float, dessus: String, pied: String = "noir250") -> void:
	C.cyl(x, 0.0, z, 0.24, 0.26, 0.03, pied, 14)
	C.cyl(x, 0.03, z, 0.035, 0.035, h - 0.06, pied, 8, false)
	C.cyl(x, h - 0.03, z, r, r, 0.03, dessus, 20)
	C.k.col_cyl(C.P(x, 0.0, z), r, h)
	C.garde(x - r, z - r, x + r, z + r)


## Une table carrée (plateau, quatre pieds)
static func table_carree(C: Ctx, x: float, z: float, w: float, d: float, h: float, dessus: String, pied: String = "noir250") -> void:
	C.boite(x - w * 0.5, h - 0.035, z - d * 0.5, x + w * 0.5, h, z + d * 0.5, dessus, 1.0, TOUT)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var px: float = x + sx * (w * 0.5 - 0.05)
			var pz: float = z + sz * (d * 0.5 - 0.05)
			C.boite(px - 0.02, 0.0, pz - 0.02, px + 0.02, h - 0.035, pz + 0.02, pied, 1.0, TOUT & ~F_B & ~F_H)
	C.bloc(x - w * 0.5, 0.0, z - d * 0.5, x + w * 0.5, h, z + d * 0.5)


## Une boule (une lanterne, une tête de mannequin, un fruit) : dans la cuisine des meubles (pas un nœud)
static func sphere(C: Ctx, x: float, y: float, z: float, r: float, cle: String, seg: int = 8, ecrase: float = 1.0) -> void:
	var c: Vector3 = C.P(x, y, z)
	var anneaux: int = maxi(3, seg / 2)
	for i in range(anneaux):
		var t0: float = PI * float(i) / anneaux - PI * 0.5
		var t1: float = PI * float(i + 1) / anneaux - PI * 0.5
		for j in range(seg):
			var a0: float = TAU * float(j) / seg
			var a1: float = TAU * float(j + 1) / seg
			var p00: Vector3 = Vector3(cos(t0) * cos(a0), sin(t0) * ecrase, cos(t0) * sin(a0))
			var p01: Vector3 = Vector3(cos(t0) * cos(a1), sin(t0) * ecrase, cos(t0) * sin(a1))
			var p11: Vector3 = Vector3(cos(t1) * cos(a1), sin(t1) * ecrase, cos(t1) * sin(a1))
			var p10: Vector3 = Vector3(cos(t1) * cos(a0), sin(t1) * ecrase, cos(t1) * sin(a0))
			var nm: Vector3 = (p00 + p01 + p11 + p10).normalized()
			C.k.quad4(cle, c + p00 * r, c + p01 * r, c + p11 * r, c + p10 * r, nm, Vector2(float(j) / seg, 1.0 - float(i) / anneaux), Vector2(float(j + 1) / seg, 1.0 - float(i) / anneaux),
				Vector2(float(j + 1) / seg, 1.0 - float(i + 1) / anneaux), Vector2(float(j) / seg, 1.0 - float(i + 1) / anneaux))


## Un poisson entier couché sur le flanc (V250) : le corps fuselé (le dos foncé, le ventre argenté), la
## queue en V, la nageoire du dos, l'œil. xf : son repère (z : de la queue vers la tête, x : du dos vers le
## ventre, y : l'épaisseur, vers le haut) ; lg : sa longueur, ht : sa hauteur, ep : son épaisseur.
static func poisson(C: Ctx, xf: Transform3D, lg: float, ht: float, ep: float, dos: String, ventre: String, nag: String, fin: bool = false) -> void:
	var k = C.k
	var nl: int = 5 if fin else 7
	var na: int = 6 if fin else 8
	var hx: float = ht * 0.5
	var hy: float = ep * 0.5
	var zt: float = lg * 0.5
	var zp: float = zt - lg * 0.84
	var anneaux: Array = []
	for i in range(nl + 1):
		var u: float = float(i) / nl
		var r: float = pow(maxf(sin(PI * pow(u, 0.6)), 0.0), 0.8) * (1.0 - 0.8 * u) + 0.16 * u
		var z: float = zt - u * (zt - zp)
		var an: Array = []
		for j in range(na + 1):
			var a: float = TAU * float(j) / na
			an.append(Vector3(cos(a) * hx * r, sin(a) * hy * r, z))
		anneaux.append(an)
	for i in range(nl):
		for j in range(na):
			var p00: Vector3 = anneaux[i][j]
			var p01: Vector3 = anneaux[i][j + 1]
			var p11: Vector3 = anneaux[i + 1][j + 1]
			var p10: Vector3 = anneaux[i + 1][j]
			var c: Vector3 = (p00 + p01 + p11 + p10) * 0.25
			var n: Vector3 = (p11 - p00).cross(p10 - p01)
			if n.length() < 0.000001:
				continue
			n = n.normalized()
			if n.dot(Vector3(c.x, c.y, 0.0)) < 0.0:
				n = -n
			var cle: String = dos if c.x < -hx * 0.12 else ventre
			k.quad4(cle, xf * p00, xf * p01, xf * p11, xf * p10, (xf.basis * n).normalized(),
				Vector2(float(j) / na, float(i) / nl), Vector2(float(j + 1) / na, float(i) / nl), Vector2(float(j + 1) / na, float(i + 1) / nl), Vector2(float(j) / na, float(i + 1) / nl))
	# la queue en V (à plat, des deux côtés)
	var rp: float = hx * 0.16
	var ze: float = -zt
	var cr: float = lg * 0.06
	var haut: Vector3 = (xf.basis * Vector3.UP).normalized()
	for s in [1.0, -1.0]:
		var dy: Vector3 = Vector3(0.0, 0.002 * s, 0.0)
		k.quad4(nag, xf * (Vector3(-rp, 0, zp) + dy), xf * (Vector3(-hx * 0.95, 0, ze) + dy), xf * (Vector3(0, 0, ze + cr) + dy), xf * (Vector3(0, 0, zp) + dy), haut * s,
			Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1))
		k.quad4(nag, xf * (Vector3(0, 0, zp) + dy), xf * (Vector3(0, 0, ze + cr) + dy), xf * (Vector3(hx * 0.95, 0, ze) + dy), xf * (Vector3(rp, 0, zp) + dy), haut * s,
			Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1))
		# la nageoire du dos
		var za: float = zt - 0.3 * (zt - zp)
		var zb: float = zt - 0.62 * (zt - zp)
		k.tri(nag, xf * (Vector3(-hx * 0.9, 0, za) + dy), xf * (Vector3(-hx * 0.75, 0, zb) + dy), xf * (Vector3(-hx * 1.35, 0, zb + (za - zb) * 0.2) + dy), haut * s,
			Vector2(0, 0), Vector2(1, 0), Vector2(0.5, 1))
	# l'œil, sur le flanc du dessus
	var ue: float = 0.09
	var re: float = pow(sin(PI * pow(ue, 0.6)), 0.8) * (1.0 - 0.8 * ue) + 0.16 * ue
	var pe: Vector3 = Vector3(-hx * 0.18, hy * re * 0.93, zt - ue * (zt - zp))
	k.disc(xf * Transform3D(Basis(), pe), ht * 0.1, "oeil_poisson250" if C.R.mat("oeil_poisson250") != null else mc(C, "oeil_poisson250", Color(0.85, 0.85, 0.8), 0.15, 0.3), 8)
	k.disc(xf * Transform3D(Basis(), pe + Vector3(0, 0.0015, 0)), ht * 0.055, "noir250", 8)


## Une plante dans un grand pot (le pot, la terre, le feuillage en boules)
static func plante(C: Ctx, x: float, z: float, h: float, pot: String = "anthracite250") -> void:
	var feuille: String = mc(C, "feuillage250", Color(0.16, 0.38, 0.16), 0.75)
	var feuille2: String = mc(C, "feuillage_clair250", Color(0.28, 0.52, 0.22), 0.75)
	C.cyl(x, 0.0, z, 0.17, 0.21, 0.42, pot, 14)
	C.cyl(x, 0.4, z, 0.19, 0.19, 0.02, "terreau", 14)
	C.cyl(x, 0.42, z, 0.02, 0.015, h - 0.6, "noyer250", 6, false)
	for i in range(6):
		var a: float = TAU * float(i) / 6.0 + float(i) * 0.4
		var rr: float = 0.12 + 0.05 * float(i % 3)
		sphere(C, x + cos(a) * 0.16, h - 0.35 + 0.15 * sin(float(i) * 1.7), z + sin(a) * 0.16, rr, feuille if i % 2 == 0 else feuille2, 7)
	sphere(C, x, h - 0.12, z, 0.16, feuille2, 7)
	C.k.col_cyl(C.P(x, 0.0, z), 0.2, 0.42)
	C.garde(x - 0.25, z - 0.25, x + 0.25, z + 0.25)


## Un écran (une télé, un menu lumineux) : une image qui brille (neo156/ecran_*.png ou l'atlas des affiches)
static func ecran(C: Ctx, x: float, y: float, z: float, a: float, w: float, h: float, image: String, force: float = 1.2) -> void:
	var cle: String = "ecran_%s_250" % image.get_file().get_basename()
	if C.R.mat(cle) == null:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var t: Texture2D = tex(C, image)
		m.albedo_texture = t
		m.albedo_color = Color(force, force, force) if t != null else Color(0.2, 0.4, 0.7)
		C.R._put(cle, m)
	# le cadre noir, derrière l'image (contre un mur du fond ou de côté)
	var dv: Vector3 = Basis(Vector3.UP, deg_to_rad(a)) * Vector3(0, 0, 1)
	var cx: float = x - dv.x * 0.025
	var cz: float = z + dv.z * 0.025
	var lx: float = (w + 0.04) * absf(dv.z) + 0.04 * absf(dv.x)
	var lz: float = (w + 0.04) * absf(dv.x) + 0.04 * absf(dv.z)
	C.boite(cx - lx * 0.5, y - h * 0.5 - 0.02, cz - lz * 0.5, cx + lx * 0.5, y + h * 0.5 + 0.02, cz + lz * 0.5, "noir250", 1.0, TOUT)
	C.k.quad(C.L(x + dv.x * 0.003, y, z - dv.z * 0.003, a) * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO), w, h, cle)


## Une suspension (une boule de verre opalin, son fil)
static func suspension(C: Ctx, x: float, z: float, y: float, r: float, cle: String) -> void:
	C.cyl(x, y + r, z, 0.005, 0.005, C.H - y - r, "noir250", 4, false)
	C.cyl(x, y + r * 0.9, z, 0.04, 0.04, 0.06, "laiton250", 8)
	sphere(C, x, y, z, r, cle, 10)


## Une lanterne de papier (ronde, ses côtes, ses bouts noirs) : elle brille
static func lanterne(C: Ctx, x: float, y: float, z: float, r: float, c: Color) -> void:
	var cle: String = lueur(C, "lanterne_%s_250" % c.to_html(false), c, 1.4)
	C.cyl(x, y + r * 0.8, z, 0.004, 0.004, C.H - y - r * 0.8, "noir250", 4, false)
	sphere(C, x, y, z, r, cle, 10, 1.15)
	C.cyl(x, y + r * 1.05, z, r * 0.45, r * 0.45, 0.05, "noir250", 10)
	C.cyl(x, y - r * 1.12, z, r * 0.45, r * 0.45, 0.05, "noir250", 10)
