extends RefCounted
## V250 : les meubles de chaque métier, dans les boutiques de Néopolis (boutiques_dedans_v250), aux places
## que montre la vitrine (vitrine_v249 : les mêmes formules). Repère de la vitrine (boutiques_meubles_v250) :
## x de 0 à W (la porte à gauche, en C.px), z de 0 (la vitre) à D (le fond) ; on ne pose rien dans le
## passage de la porte (x < C.xr, z < 1,4).
## Chaque métier remplit le plan : le vendeur [x, z, angle, pose], la caisse (où le client se tient pour
## payer), les places où les clients flânent [x, z, angle, pose], les sièges {x, z, a, h, table, repas}.

const Mb = preload("res://scripts/neo/boutiques_meubles_v250.gd")
const F_D := 1
const F_G := 2
const F_H := 4
const F_B := 8
const F_AV := 16
const F_AR := 32
const TOUT := 63


## Le plafond de chaque métier (comme la vitrine) : 0 des rampes, 1 des spots, 2 des suspensions, 3 la pénombre
static func style_plafond(met: String) -> int:
	match met:
		"konbini", "laverie", "pharmacie", "reparation", "epicerie", "poissonnerie", "agence":
			return 0
		"fleuriste", "mode", "sushi", "coiffeur", "cybercafe_", "a_louer", "ferme", "bijoux":
			return 1
		"ramen", "cafe", "boulangerie", "bulles", "librairie", "jus", "raviolis":
			return 2
	return 3


## La lumière de chaque métier (comme la vitrine : « lum »)
static func lumiere(met: String) -> Color:
	match met:
		"konbini":
			return Color(0.95, 0.98, 1.0)
		"laverie":
			return Color(0.9, 0.96, 1.0)
		"ramen", "raviolis":
			return Color(1.0, 0.76, 0.5)
		"fleuriste":
			return Color(1.0, 0.96, 0.88)
		"pharmacie":
			return Color(0.95, 1.0, 0.97)
		"electronique":
			return Color(0.65, 0.82, 1.0)
		"mode":
			return Color(1.0, 0.92, 0.8)
		"cafe":
			return Color(1.0, 0.78, 0.55)
		"boulangerie":
			return Color(1.0, 0.84, 0.6)
		"bulles":
			return Color(1.0, 0.92, 0.95)
		"librairie":
			return Color(1.0, 0.84, 0.64)
		"tatoueur":
			return Color(1.0, 0.62, 0.86)
		"reparation":
			return Color(1.0, 0.82, 0.62)
		"epicerie":
			return Color(1.0, 0.95, 0.86)
		"jeux":
			return Color(0.8, 0.6, 1.0)
		"karaoke":
			return Color(0.8, 0.55, 1.0)
		"sushi":
			return Color(1.0, 0.94, 0.84)
		"agence":
			return Color(0.94, 0.97, 1.0)
		"coiffeur":
			return Color(1.0, 0.95, 0.92)
		"jus":
			return Color(1.0, 0.95, 0.82)
		"poissonnerie":
			return Color(0.9, 0.96, 1.0)
		"cybercafe":
			return Color(0.6, 0.75, 1.0)
		"bijoux":
			return Color(1.0, 0.9, 0.76)
	return Color(0.95, 0.95, 0.95)


## Les matières propres à un métier (l'allège, la tablette)
static func matieres(C) -> void:
	match C.met:
		"ramen", "raviolis", "sushi", "cafe", "librairie", "boulangerie":
			C.R._put("tablette250", C.R.mat("noyer250") if C.met != "sushi" else C.R.mat("chene250"))
			C.R._put("allege250", C.R.mat("noyer250") if C.met != "sushi" else C.R.mat("chene250"))


## Un produit : [largeur, hauteur, profondeur, forme, matière du corps, case d'étiquette]
static func produit(sorte: String, r: RandomNumberGenerator, i: int) -> Array:
	var c: String = "prod%d_250" % r.randi_range(0, 11)
	match sorte:
		"boissons":
			if r.randf() < 0.5:
				return [0.075, 0.27, 0.075, "bouteille", "verre250" if r.randf() < 0.4 else c, 32 + r.randi_range(0, 15)]
			return [0.068, 0.125, 0.068, "canette", c, 48 + r.randi_range(0, 15)]
		"konbini_a":
			if r.randf() < 0.55:
				return [r.randf_range(0.13, 0.2), r.randf_range(0.18, 0.26), r.randf_range(0.05, 0.08), "sachet", c, r.randi_range(0, 31)]
			return [r.randf_range(0.1, 0.16), r.randf_range(0.12, 0.2), r.randf_range(0.08, 0.12), "boite", c, r.randi_range(0, 31)]
		"konbini_b":
			if r.randf() < 0.6:
				return [0.11, 0.11, 0.11, "pot", c, 64 + r.randi_range(0, 15)]
			return [0.068, 0.125, 0.068, "canette", c, 48 + r.randi_range(0, 15)]
		"magazines":
			return [0.21, 0.28, 0.02, "livre", c, 208 + r.randi_range(0, 15)]
		"pharma":
			if r.randf() < 0.7:
				return [r.randf_range(0.07, 0.11), r.randf_range(0.08, 0.14), r.randf_range(0.03, 0.06), "boite", "blanc250", 80 + r.randi_range(0, 15)]
			return [0.06, r.randf_range(0.1, 0.16), 0.06, "bouteille", "blanc250" if r.randf() < 0.5 else c, 96 + r.randi_range(0, 15)]
		"cosmetiques":
			if r.randf() < 0.5:
				return [0.05, r.randf_range(0.12, 0.2), 0.05, "bouteille", c, 96 + r.randi_range(0, 15)]
			return [0.07, 0.06, 0.07, "pot", c, 96 + r.randi_range(0, 15)]
		"electro":
			return [r.randf_range(0.14, 0.3), r.randf_range(0.1, 0.24), r.randf_range(0.08, 0.2), "boite", "blanc250" if r.randf() < 0.5 else "anthracite250", 112 + r.randi_range(0, 15)]
		"livres":
			return [r.randf_range(0.025, 0.05), r.randf_range(0.19, 0.27), r.randf_range(0.14, 0.19), "livre", c, 128 + r.randi_range(0, 15)]
		"mangas":
			return [0.018, 0.18, 0.13, "livre", c, 128 + r.randi_range(0, 15)]
		"jeux_video":
			return [0.025, 0.19, 0.135, "livre", c, 160 + r.randi_range(0, 15)]
		"epicerie":
			var t: float = r.randf()
			if t < 0.35:
				return [0.08, 0.12, 0.08, "bocal", "verre250" if r.randf() < 0.5 else c, 176 + r.randi_range(0, 15)]
			if t < 0.7:
				return [r.randf_range(0.1, 0.16), r.randf_range(0.14, 0.24), 0.07, "boite", c, r.randi_range(0, 31)]
			return [r.randf_range(0.12, 0.18), r.randf_range(0.16, 0.24), 0.06, "sachet", c, 176 + r.randi_range(0, 15)]
		"the":
			if r.randf() < 0.5:
				return [0.08, 0.14, 0.08, "pot", c, 192 + r.randi_range(0, 15)]
			return [0.11, 0.16, 0.07, "boite", c, 192 + r.randi_range(0, 15)]
		"graines":
			return [0.09, 0.13, 0.01, "livre", "blanc250", 224 + r.randi_range(0, 15)]
		"pieces":
			return [r.randf_range(0.16, 0.26), r.randf_range(0.1, 0.14), r.randf_range(0.18, 0.28), "boite", ["prod0_250", "prod4_250", "prod2_250", "anthracite250"][r.randi_range(0, 3)], 240 + r.randi_range(0, 15)]
		"fruits":
			return [r.randf_range(0.08, 0.11), 0.1, 0.1, "fruit", ["prod0_250", "prod1_250", "prod2_250", "prod3_250"][r.randi_range(0, 3)], -1]
	return [0.12, 0.15, 0.1, "boite", c, r.randi_range(0, 31)]


# =================================================================== la répartition

static func meubler(C, plan: Dictionary) -> void:
	match C.met:
		"konbini":
			_konbini(C, plan)
		"laverie":
			_laverie(C, plan)
		"ramen", "raviolis":
			_nouilles(C, plan)
		"fleuriste":
			_fleuriste(C, plan)
		"pharmacie":
			_pharmacie(C, plan)
		"electronique":
			_electronique(C, plan)
		"mode":
			_mode(C, plan)
		"cafe":
			_cafe(C, plan)
		"boulangerie":
			_boulangerie(C, plan)
		"bulles", "jus":
			_bulles(C, plan)
		"librairie":
			_librairie(C, plan)
		"tatoueur":
			_tatoueur(C, plan)
		"reparation":
			_reparation(C, plan)
		"epicerie":
			_epicerie(C, plan)
		"jeux":
			_jeux(C, plan)
		"karaoke":
			_karaoke(C, plan)
		"sushi":
			_sushi(C, plan)
		"agence":
			_agence(C, plan)
		"coiffeur":
			_coiffeur(C, plan)
		"poissonnerie":
			_poissonnerie(C, plan)
		"cybercafe":
			_cybercafe(C, plan)
		"bijoux":
			_bijoux(C, plan)
		_:
			_a_louer(C, plan)


## Un siège pour le plan : x, z (repère de la vitrine), a (vers où l'on regarde, assis), h (l'assise),
## table (où l'on pose le plat, ou Vector3.INF), repas (on y mange)
static func _siege(plan: Dictionary, x: float, z: float, a: float, h: float, table: Vector3 = Vector3.INF, repas: bool = false) -> void:
	(plan["sieges"] as Array).append({"x": x, "z": z, "a": a, "h": h, "table": table, "repas": repas})


## Une enseigne au nom de la boutique, au mur (les lettres de l'image des enseignes, comme dehors)
static func _nom_au_mur(C, x: float, y: float, z: float, a: float, hl: float, couleur: Color, metal: float = 0.0) -> void:
	var Atlas = load("res://scripts/neo/boutiques_atlas_v249.gd")
	if not (Atlas.NOMS as Dictionary).has(C.nom):
		return
	var neo: Node = C.M.main.get("neo_v94")
	if neo == null or neo.get("boutiques_v249") == null:
		return
	var mat: Material = (neo.boutiques_v249.mats as Dictionary).get("lettres", null)
	if mat == null:
		return
	var r: Rect2 = Atlas.uv_nom(C.nom)
	var lw: float = Atlas.largeur_nom(C.nom, hl)
	if lw > C.W - 0.6:
		lw = C.W - 0.6
		hl = lw / Atlas.largeur_nom(C.nom, 1.0)
	var xf: Transform3D = C.L(x, y, z, a)
	var fwd: Vector3 = xf.basis * Vector3(0, 0, 1)
	var le: Vector3 = xf.basis * Vector3(1, 0, 0)
	var c: Vector3 = xf.origin + fwd * 0.01
	var hw: Vector3 = le * lw * 0.5
	var hh: Vector3 = Vector3.UP * hl * 0.5
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts: Array = [c - hw - hh, c + hw - hh, c + hw + hh, c - hw + hh]
	var uvs: Array = [Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.end.y), Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.position.y)]
	for t in [[0, 1, 2], [0, 2, 3]]:
		for j in [t[0], t[2], t[1]]:
			st.set_color(couleur)
			st.set_uv(uvs[j])
			st.set_uv2(Vector2(0.0, metal))
			st.set_normal(fwd)
			st.add_vertex(pts[j])
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	C.M.room.add_child(mi)


# =================================================================== le konbini

static func _konbini(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	var xr: float = C.xr
	var g: int = int(C.graine * 1000.0)
	# au fond : les frigos des boissons
	Mb.frigos(C, 0.2, W - 0.2, D - 0.74, 2.05, 0.72, g)
	if W >= 3.9:
		# le comptoir, le long du mur de droite ; la caisse, le présentoir chaud, la machine à café
		Mb.comptoir(C, W - 1.32, 0.95, W - 0.78, 2.85, 0.96, "blanc250", "anthracite250", F_G)
		Mb.caisse(C, W - 1.05, 0.96, 1.55, -90.0)
		C.boite(W - 1.3, 0.96, 2.2, W - 0.8, 1.3, 2.75, "verre250", 1.0, TOUT)
		C.boite(W - 1.28, 0.98, 2.22, W - 0.82, 1.01, 2.73, Mb.lueur(C, "chauffe250", Color(1.0, 0.6, 0.25), 1.2), 1.0, F_H)
		for j in range(3):
			Mb.sphere(C, W - 1.15 + j * 0.15, 1.06, 2.45, 0.05, "pain", 6)
		C.boite(W - 1.25, 0.96, 1.0, W - 0.95, 1.34, 1.25, "anthracite250", 1.0, TOUT)
		Mb.etagere(C, W - 0.42, 0.9, W - 0.02, 2.9, 2.0, 5, F_G, "konbini_a", g + 3)
		plan["vendeur"] = [W - 0.6, 1.9, -90.0, "comptoir"]
		plan["caisse"] = [W - 1.75, 1.75, 90.0]
		# les gondoles, entre le passage de la porte et le comptoir
		var x: float = xr + 0.3
		var n: int = 0
		while x + 0.3 < W - 1.32 - 0.85:
			Mb.gondole(C, x, 1.75, D - 1.7, 1.45, 5, "konbini_a" if n % 2 == 0 else "konbini_b", "konbini_b" if n % 2 == 0 else "konbini_a", g + 31 * n, Rect2(0, 0, 500, 330))
			(plan["flane"] as Array).append([x + 0.62, (1.75 + D - 1.7) * 0.5, -90.0, "debout"])
			x += 1.55
			n += 1
		# le comptoir le long de la vitre, pour manger sur place (on regarde la rue)
		var b0: float = maxf(xr, 0.25)
		var b1: float = W - 1.45
		if b1 - b0 > 1.1:
			C.boite(b0, 1.04, 0.05, b1, 1.08, 0.48, "chene250", 1.0, TOUT)
			for xb in [b0 + 0.1, b1 - 0.1]:
				C.boite(xb - 0.02, 0.0, 0.3, xb + 0.02, 1.04, 0.34, "chrome250", 1.0, TOUT)
			C.bloc(b0, 0.0, 0.05, b1, 1.08, 0.48)
			var ns: int = int((b1 - b0) / 0.7)
			for j2 in range(ns):
				var xs: float = b0 + (j2 + 0.5) * (b1 - b0) / ns
				var hs: float = Mb.tabouret(C, xs, 0.82, 0.74, "anthracite250")
				_siege(plan, xs, 0.82, 0.0, hs, Vector3(xs, 1.08, 0.3), true)
			plan["repas"] = true
	else:
		# étroit : le comptoir au fond à gauche, un rayon le long du mur de droite
		Mb.comptoir(C, 0.35, D - 2.4, 0.85, D - 1.0, 0.96, "blanc250", "anthracite250", F_D)
		Mb.caisse(C, 0.6, 0.96, D - 1.6, 90.0)
		plan["vendeur"] = [0.18, D - 1.7, 90.0, "comptoir"]
		plan["caisse"] = [1.2, D - 1.7, -90.0]
		Mb.etagere(C, W - 0.42, 1.5, W - 0.02, D - 0.9, 1.7, 5, F_G, "konbini_a", g + 5)
		(plan["flane"] as Array).append([W - 0.9, D * 0.5, -90.0, "debout"])
	# le présentoir des magazines, contre le mur de la porte (au-delà du passage)
	if D - 0.95 - 1.7 > 0.8:
		Mb.etagere(C, 0.0, 1.7, 0.36, minf(D - 0.95, 3.6), 1.5, 4, F_D, "magazines", g + 9)
		(plan["flane"] as Array).append([0.75, 2.3, -90.0, "lire"])
	# le porte-parapluies, près de la porte (dedans)
	C.cyl(C.px + C.pw * 0.5 + 0.25, 0.0, 0.35, 0.13, 0.14, 0.5, "anthracite250", 12)
	for j3 in range(4):
		var a3: float = TAU * j3 / 4.0
		C.cyl(C.px + C.pw * 0.5 + 0.25 + cos(a3) * 0.06, 0.1, 0.35 + sin(a3) * 0.06, 0.012, 0.012, 0.75, ["prod4_250", "noir250", "prod0_250", "blanc250"][j3], 6, false)
	(plan["flane"] as Array).append([W * 0.5, D - 1.25, 180.0, "debout"])


# =================================================================== la laverie

static func _laverie(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	var g: int = int(C.graine * 1000.0)
	# au fond : les machines (les lave-linge en bas, les sèche-linge au-dessus), leurs hublots qui tournent
	var n: int = maxi(1, int((W - 0.5) / 0.68))
	var w: float = (W - 0.5) / n
	var blanc: String = "blanc250"
	var hub: String = Mb.verre(C, "hublot250", Color(0.6, 0.7, 0.8), 0.35)
	for i in range(n):
		var x0: float = 0.25 + i * w
		for etage in range(2):
			var y0: float = 0.0 if etage == 0 else 0.95
			C.boite(x0 + 0.01, y0, D - 0.72, x0 + w - 0.01, y0 + 0.93, D - 0.05, blanc, 1.0, TOUT & ~F_B)
			C.boite(x0 + 0.04, y0 + 0.78, D - 0.735, x0 + w - 0.04, y0 + 0.9, D - 0.72, "anthracite250", 1.0, F_AV)
			var xc: float = x0 + w * 0.5
			var yc: float = y0 + 0.42
			C.k.ring(C.L(xc, yc, D - 0.74) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO), 0.2, 0.25, 0.03, "chrome250", 20)
			# le linge qui tourne (un disque à part : boutiques_gens_v250 le fait tourner)
			var tam := MeshInstance3D.new()
			var cy := CylinderMesh.new()
			cy.top_radius = 0.2
			cy.bottom_radius = 0.2
			cy.height = 0.02
			cy.radial_segments = 18
			tam.mesh = cy
			tam.material_override = C.R.mat(Mb.mc(C, "linge%d_250" % ((i + etage + g) % 4), [Color(0.7, 0.25, 0.25), Color(0.25, 0.4, 0.75), Color(0.9, 0.85, 0.6), Color(0.35, 0.6, 0.35)][(i + etage + g) % 4], 0.95))
			C.M.room.add_child(tam)
			tam.global_transform = Transform3D(C.R.xf0.basis * Basis(Vector3.RIGHT, PI * 0.5), C.P(xc, yc, D - 0.7))
			C.anims.append([tam, "tourne", 2.0 + float((i * 7 + etage) % 5)])
			C.k.cyl(C.L(xc, yc, D - 0.755) * Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3.ZERO), 0.2, 0.2, 0.01, hub, 18)
			Mb.etiquette(C, C.P(x0 + w * 0.5, y0 + 0.84, D - 0.737), C.dir(0, -1), w * 0.6, 0.07, 240 + (i % 8))
	C.bloc(0.25, 0.0, D - 0.72, W - 0.25, 1.9, D - 0.05)
	# le banc au milieu, et la table à plier contre le mur de droite
	var bx0: float = maxf(C.xr, W * 0.3)
	var bx1: float = minf(W - 1.0, W * 0.75)
	if bx1 - bx0 > 0.9:
		C.boite(bx0, 0.42, 1.65, bx1, 0.47, 2.05, "chene250", 1.0, TOUT)
		for xb in [bx0 + 0.08, bx1 - 0.08]:
			C.boite(xb - 0.025, 0.0, 1.72, xb + 0.025, 0.42, 1.98, "chrome250", 1.0, TOUT)
		C.bloc(bx0, 0.0, 1.65, bx1, 0.47, 2.05)
		var ns: int = int((bx1 - bx0) / 0.6)
		for j in range(ns):
			_siege(plan, bx0 + (j + 0.5) * (bx1 - bx0) / ns, 1.85, 180.0, 0.47)
	if W - 0.6 > C.xr:
		Mb.comptoir(C, W - 0.6, 1.4, W - 0.05, D - 1.0, 0.92, "blanc250", "chene250", F_G)
		(plan["flane"] as Array).append([W - 0.95, (1.4 + D - 1.0) * 0.5, -90.0, "bricoler"])
	# le distributeur de lessive et de boissons, contre le mur de la porte
	if D - 1.0 > 2.4:
		C.boite(0.05, 0.0, D - 1.55, 0.8, 1.85, D - 0.85, "prod4_250", 1.0, TOUT & ~F_B)
		C.boite(0.12, 0.9, D - 1.56, 0.73, 1.7, D - 1.55, Mb.lueur(C, "distrib250", Color(0.85, 0.95, 1.0), 1.0), 1.0, F_AV | F_D)
		C.bloc(0.05, 0.0, D - 1.55, 0.8, 1.85, D - 0.85)
	plan["vendeur"] = [W - 0.95, D - 1.5, -90.0, "debout"] if W - 0.6 > C.xr else [W * 0.5, D - 1.2, 180.0, "debout"]
	plan["caisse"] = []
	Mb.affiche(C, W * 0.5, 2.35, D - 0.04, 0.0, 0.9, 0.6, Rect2(0, 1024, 512, 340))


# =================================================================== les nouilles (ramen, raviolis)

static func _nouilles(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	var zc: float = D * 0.5
	var g: int = int(C.graine * 1000.0)
	var rav: bool = C.met == "raviolis"
	# le comptoir de bois, d'un mur à l'autre ; derrière, la cuisine
	C.boite(0.2, 0.0, zc, W - 0.2, 0.92, zc + 0.55, "noyer250", 1.0, TOUT & ~F_B)
	C.boite(0.15, 0.92, zc - 0.08, W - 0.15, 1.0, zc + 0.55, "chene250", 1.0, TOUT)
	C.boite(0.2, 1.0, zc + 0.4, W - 0.2, 1.22, zc + 0.48, "chene250", 1.0, TOUT)
	C.bloc(0.15, 0.0, zc - 0.08, W - 0.15, 1.22, zc + 0.55)
	# l'accès à la cuisine, à droite (un rideau noren)
	var noren: String = Mb.mc(C, "noren250", Color(0.15, 0.2, 0.42) if not rav else Color(0.6, 0.08, 0.08), 0.95)
	# la cuisine : le plan de travail en inox, les marmites qui fument, les étagères de bols
	C.boite(0.2, 0.0, D - 0.65, W - 0.2, 0.9, D - 0.05, "inox250", 1.0, TOUT & ~F_B)
	C.bloc(0.2, 0.0, D - 0.65, W - 0.2, 0.9, D - 0.05)
	var np: int = clampi(int((W - 1.0) / 0.7), 1, 5)
	for i in range(np):
		var xp: float = 0.6 + i * (W - 1.2) / maxf(1.0, float(np - 1)) if np > 1 else W * 0.5
		if rav and i % 2 == 1:
			# les paniers de bambou empilés (les raviolis à la vapeur)
			for e in range(3):
				C.cyl(xp, 0.9 + e * 0.09, D - 0.35, 0.16, 0.16, 0.08, "lattes250", 14)
			C.cyl(xp, 1.17, D - 0.35, 0.16, 0.1, 0.05, "lattes250", 14)
		else:
			C.cyl(xp, 0.9, D - 0.35, 0.17, 0.16, 0.3, "inox250", 16)
			C.cyl(xp, 1.2, D - 0.35, 0.175, 0.175, 0.015, "inox250", 16, false)
		C.anims.append([C.P(xp, 1.25, D - 0.35), "vapeur"])
	for et in range(2):
		var ye: float = 1.55 + et * 0.4
		C.boite(0.3, ye, D - 0.3, W - 0.3, ye + 0.025, D - 0.02, "noyer250", 1.0, TOUT)
		var nb: int = int((W - 0.7) / 0.2)
		for j in range(nb):
			var xb: float = 0.4 + j * 0.2
			C.cyl(xb, ye + 0.025, D - 0.16, 0.06, 0.08, 0.07, "ceramique" if (j + et) % 3 != 0 else "prod0_250", 12)
	# les menus de bois accrochés au-dessus (une planchette par plat)
	var nm: int = clampi(int((W - 0.6) / 0.24), 3, 16)
	for j2 in range(nm):
		var xm: float = 0.35 + (j2 + 0.5) * (W - 0.7) / nm
		C.boite(xm - 0.09, 2.3, D - 0.05, xm + 0.09, 2.78, D - 0.03, "chene250", 1.0, F_AV)
		Mb.etiquette(C, C.P(xm, 2.54, D - 0.055), C.dir(0, -1), 0.15, 0.44, 144 + (j2 + g) % 16)
	# les lanternes rouges, au-dessus du comptoir
	for i2 in range(3):
		Mb.lanterne(C, W * (0.25 + 0.25 * i2), 2.65, zc - 1.0, 0.17, Color(0.95, 0.22, 0.12) if not rav else Color(0.98, 0.65, 0.2))
	# les tabourets ronds, devant le comptoir (on y mange)
	var ns: int = clampi(int((W - 0.6) / 0.8), 1, 6)
	for k in range(ns):
		var xs: float = 0.6 + k * 0.8
		if xs > W - 0.4:
			break
		var hs: float = Mb.tabouret(C, xs, zc - 0.4, 0.68, Mb.mc(C, "assise_rouge250", Color(0.62, 0.1, 0.08), 0.5))
		_siege(plan, xs, zc - 0.4, 180.0, hs, Vector3(xs, 1.0, zc - 0.02), true)
	plan["repas"] = true
	# la machine à tickets, près de la porte (quand il y a la place)
	if W - 0.75 > C.xr and zc - 0.9 > 0.95:
		C.boite(W - 0.72, 0.0, 0.25, W - 0.12, 1.7, 0.75, "blanc250", 1.0, TOUT & ~F_B)
		var nt: int = 12
		for t in range(nt):
			var bx: float = W - 0.66 + float(t % 4) * 0.13
			var by: float = 1.45 - float(t / 4) * 0.14
			C.boite(bx, by, 0.235, bx + 0.11, by + 0.11, 0.25, Mb.lueur(C, "bouton%d_250" % (t % 3), [Color(1.0, 0.85, 0.3), Color(0.5, 0.9, 1.0), Color(1.0, 0.5, 0.4)][t % 3], 0.9), 1.0, F_AV)
		C.bloc(W - 0.72, 0.0, 0.25, W - 0.12, 1.7, 0.75)
	plan["vendeur"] = [W * 0.5, zc + 0.95, 0.0, "cuisiner"]
	plan["caisse"] = [W * 0.5 + 0.4, zc - 0.55, 180.0]
	plan["second"] = [W * 0.25, D - 0.9, 180.0, "cuisiner"]
	# le nom de la boutique, peint au-dessus de la cuisine
	_nom_au_mur(C, W * 0.5, 2.98, D - 0.02, 0.0, 0.26, Color(0.96, 0.9, 0.78))


# =================================================================== la fleuriste

static func _fleuriste(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	var g: int = int(C.graine * 1000.0)
	var vert: String = Mb.mc(C, "feuillage250", Color(0.16, 0.38, 0.16), 0.75)
	var vert2: String = Mb.mc(C, "feuillage_clair250", Color(0.28, 0.52, 0.22), 0.75)
	var fleurs: Array = [Mb.mc(C, "fleur0_250", Color(0.92, 0.2, 0.3), 0.6), Mb.mc(C, "fleur1_250", Color(0.98, 0.85, 0.3), 0.6),
		Mb.mc(C, "fleur2_250", Color(0.95, 0.55, 0.7), 0.6), Mb.mc(C, "fleur3_250", Color(0.98, 0.97, 0.95), 0.6), Mb.mc(C, "fleur4_250", Color(0.55, 0.35, 0.85), 0.6)]
	# les gradins de seaux, contre le mur de droite
	C.boite(W - 0.9, 0.0, 0.6, W, 0.8, D - 0.6, "zinc250" if C.R.mat("zinc250") != null else Mb.mc(C, "zinc250", Color(0.55, 0.57, 0.58), 0.5, 0.6), 1.0, TOUT & ~F_B)
	C.boite(W - 0.5, 0.8, 0.6, W, 1.4, D - 0.6, "zinc250", 1.0, TOUT & ~F_B)
	C.bloc(W - 0.9, 0.0, 0.6, W, 1.4, D - 0.6)
	var r := RandomNumberGenerator.new()
	r.seed = g
	for e in [[W - 0.7, 0.8], [W - 0.28, 1.4]]:
		var z: float = 0.75
		while z < D - 0.75:
			var xb: float = float(e[0])
			var yb: float = float(e[1])
			C.cyl(xb, yb, z, 0.13, 0.11, 0.26, "zinc250", 12)
			var fl: String = fleurs[r.randi() % fleurs.size()]
			for f in range(5):
				var a: float = TAU * f / 5.0 + r.randf()
				Mb.sphere(C, xb + cos(a) * 0.07, yb + 0.42 + r.randf_range(0.0, 0.12), z + sin(a) * 0.07, 0.055, fl, 6)
			Mb.sphere(C, xb, yb + 0.3, z, 0.12, vert if r.randf() < 0.5 else vert2, 6)
			z += 0.36
	# la table du milieu : les bouquets, les plantes en pot
	var tx0: float = maxf(W * 0.36, C.xr + 0.2)
	var tx1: float = minf(W * 0.68, W - 1.6)
	if tx1 - tx0 > 0.6:
		Mb.table_carree(C, (tx0 + tx1) * 0.5, 2.1, tx1 - tx0, 1.0, 0.85, "chene250")
		for j in range(4):
			var bx: float = tx0 + 0.2 + j * (tx1 - tx0 - 0.4) / 3.0
			C.cyl(bx, 0.85, 1.85 + 0.5 * float(j % 2), 0.08, 0.06, 0.18, "terre_cuite", 10)
			Mb.sphere(C, bx, 1.15, 1.85 + 0.5 * float(j % 2), 0.15, vert2, 7)
			Mb.sphere(C, bx + 0.05, 1.25, 1.85 + 0.5 * float(j % 2), 0.06, fleurs[(j + g) % fleurs.size()], 6)
		(plan["flane"] as Array).append([(tx0 + tx1) * 0.5, 1.35, 180.0, "debout"])
	# le comptoir au fond (on y fait les bouquets), le papier, la caisse
	var cx1: float = W - 1.2
	var cx0: float = maxf(0.6, cx1 - 2.0)
	if cx1 - cx0 > 0.8:
		Mb.comptoir(C, cx0, D - 1.35, cx1, D - 0.8, 0.95, "chene250", "chene250")
		Mb.caisse(C, cx1 - 0.35, 0.95, D - 1.05, 0.0)
		for j2 in range(3):
			C.cyl(cx0 + 0.3 + j2 * 0.25, 0.95, D - 1.0, 0.04, 0.04, 0.5, Mb.mc(C, "kraft250", Color(0.72, 0.55, 0.38), 0.9), 8)
		plan["vendeur"] = [(cx0 + cx1) * 0.5, D - 0.45, 0.0, "comptoir"]
		plan["caisse"] = [(cx0 + cx1) * 0.5 + 0.3, D - 1.75, 180.0]
	else:
		plan["vendeur"] = [W * 0.5, D - 0.6, 0.0, "debout"]
	# le mur de verdure du fond (des boules de feuillage, serrées)
	for x in range(int(W / 0.3)):
		for y in range(5):
			Mb.sphere(C, 0.15 + x * 0.3, 1.5 + y * 0.28, D - 0.12, 0.17, vert if (x + y) % 2 == 0 else vert2, 6)
	# les sachets de graines, sur un petit présentoir, côté porte
	if D - 1.7 > 2.4:
		Mb.etagere(C, 0.0, 1.7, 0.32, 2.7, 1.3, 4, F_D, "graines", g + 4, "chene250")
	Mb.plante(C, C.xr + 0.1, D - 1.7, 1.6, "terre_cuite")


# =================================================================== la pharmacie

static func _pharmacie(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	var g: int = int(C.graine * 1000.0)
	# le comptoir au fond, d'un bout à l'autre (on laisse passer à droite)
	var cx0: float = 0.8
	var cx1: float = W - 0.8
	Mb.comptoir(C, cx0, D - 1.6, cx1, D - 1.0, 1.02, "blanc250", Mb.mc(C, "vert_pharma250", Color(0.1, 0.55, 0.32), 0.4))
	Mb.caisse(C, cx0 + 0.45, 1.02, D - 1.3, 0.0)
	if cx1 - cx0 > 2.2:
		Mb.caisse(C, cx1 - 0.45, 1.02, D - 1.3, 0.0)
	# derrière : les tiroirs et les rayons des médicaments
	Mb.etagere(C, 0.3, D - 0.42, W - 0.3, D - 0.02, 2.4, 6, F_AV, "pharma", g)
	# la croix verte qui brille, au fond
	var croix: String = Mb.lueur(C, "croix250", Color(0.15, 0.9, 0.45), 2.2)
	C.boite(W * 0.5 - 0.06, 2.55, D - 0.05, W * 0.5 + 0.06, 2.95, D - 0.02, croix, 1.0, F_AV)
	C.boite(W * 0.5 - 0.2, 2.69, D - 0.05, W * 0.5 + 0.2, 2.81, D - 0.02, croix, 1.0, F_AV)
	# la gondole du milieu (les soins, les crèmes)
	if W > 4.0:
		var xg: float = maxf(W * 0.5, C.xr + 0.35)
		if xg + 0.3 < W - 0.4:
			Mb.gondole(C, xg, 1.6, D - 2.2, 1.35, 4, "cosmetiques", "pharma", g + 7)
			(plan["flane"] as Array).append([xg + 0.6, (1.6 + D - 2.2) * 0.5, -90.0, "debout"])
	# les chaises d'attente, contre le mur de droite
	var z: float = 0.9
	var nch: int = 0
	while z < D - 2.0 and nch < 3:
		var hs: float = Mb.chaise(C, W - 0.32, z + 0.25, -90.0, "chrome250", Mb.mc(C, "assise_verte250", Color(0.2, 0.5, 0.35), 0.6))
		_siege(plan, W - 0.32, z + 0.25, -90.0, hs)
		C.bloc(W - 0.55, 0.0, z, W - 0.08, 0.5, z + 0.5, false)
		z += 0.55
		nch += 1
	# la balance et le tensiomètre, côté porte
	C.boite(0.1, 0.0, 1.7, 0.5, 0.06, 2.1, "blanc250", 1.0, TOUT & ~F_B)
	C.boite(0.12, 0.06, 1.72, 0.48, 1.25, 1.78, "blanc250", 1.0, TOUT)
	C.boite(0.15, 1.0, 1.69, 0.45, 1.22, 1.72, Mb.lueur(C, "ecran_vert250", Color(0.3, 0.95, 0.55), 0.8), 1.0, F_AV)
	C.bloc(0.1, 0.0, 1.7, 0.5, 1.25, 2.1)
	plan["vendeur"] = [W * 0.5, D - 0.72, 0.0, "comptoir"]
	plan["caisse"] = [cx0 + 0.45, D - 2.0, 180.0]
	Mb.affiche(C, 0.03, 1.8, 3.0, 90.0, 0.6, 0.85, Rect2(512, 1024, 300, 420))


# =================================================================== l'électronique

static func _electronique(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	var g: int = int(C.graine * 1000.0)
	# les deux tables d'exposition (les téléphones, les tablettes, les montres : leurs écrans allumés)
	for k in range(2):
		var x0: float = W * (0.12 if k == 0 else 0.56)
		var x1: float = W * (0.44 if k == 0 else 0.88)
		x0 = maxf(x0, C.xr if k == 0 else x0)
		if x1 - x0 < 0.6:
			continue
		C.boite(x0, 0.0, 1.6, x1, 0.86, 2.8, "blanc250", 1.0, TOUT & ~F_B)
		C.boite(x0 - 0.02, 0.86, 1.58, x1 + 0.02, 0.9, 2.82, "noir250", 1.0, TOUT)
		C.bloc(x0, 0.0, 1.6, x1, 0.9, 2.8)
		var r := RandomNumberGenerator.new()
		r.seed = g + k
		var x: float = x0 + 0.18
		while x < x1 - 0.15:
			for zz in [1.85, 2.5]:
				var tw: float = r.randf_range(0.08, 0.22)
				var ec: String = Mb.lueur(C, "ecran_app%d_250" % (r.randi() % 5), [Color(0.3, 0.6, 1.0), Color(0.9, 0.4, 0.8), Color(0.3, 0.9, 0.6), Color(1.0, 0.7, 0.3), Color(0.8, 0.85, 0.95)][r.randi() % 5], 1.3)
				var xf: Transform3D = C.L(x, 0.95, zz, r.randf_range(-15.0, 15.0)) * Transform3D(Basis(Vector3.RIGHT, -0.9), Vector3.ZERO)
				C.k.box(xf, Vector3(tw, tw * 1.6, 0.012), "noir250", 1.0)
				C.k.box(xf * Transform3D(Basis(), Vector3(0, 0, -0.007)), Vector3(tw * 0.9, tw * 1.5, 0.002), ec, 1.0)
				C.boite(x - 0.03, 0.9, zz - 0.03, x + 0.03, 0.95, zz + 0.03, "anthracite250", 1.0, TOUT & ~F_B)
			x += 0.42
		(plan["flane"] as Array).append([(x0 + x1) * 0.5, 1.2, 180.0, "debout"])
	# le mur d'écrans, au fond, et le comptoir devant
	var nx: int = clampi(int((W - 0.6) / 1.1), 1, 6)
	for i in range(nx):
		for j in range(2):
			Mb.ecran(C, 0.3 + (i + 0.5) * (W - 0.6) / nx, 1.75 + j * 0.62, D - 0.05, 0.0, (W - 0.6) / nx - 0.12, 0.52, ["neo156/ecran_code.png", "neo156/ecran_graphes.png", "neo156/ecran_messages.png"][(i + j + g) % 3], 1.0)
	var cx0: float = maxf(W * 0.5, C.xr)
	Mb.comptoir(C, cx0, D - 1.5, W - 0.3, D - 0.95, 0.98, "noir250", "blanc250")
	Mb.caisse(C, W - 0.65, 0.98, D - 1.2, 0.0)
	plan["vendeur"] = [(cx0 + W - 0.3) * 0.5, D - 0.6, 0.0, "comptoir"]
	plan["caisse"] = [(cx0 + W - 0.3) * 0.5, D - 1.95, 180.0]
	# les rayons des accessoires, contre le mur de droite
	if D - 1.7 > 1.8:
		Mb.etagere(C, W - 0.4, 0.8, W - 0.02, D - 1.7, 2.0, 5, F_G, "electro", g + 3, "anthracite250")
	if D - 1.6 > 2.6:
		Mb.etagere(C, 0.0, 1.6, 0.4, D - 1.6, 2.0, 5, F_D, "electro", g + 5, "anthracite250")


# =================================================================== la mode

static func _mode(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	var g: int = int(C.graine * 1000.0)
	var p0: float = C.px - C.pw * 0.5 - 0.35
	var p1: float = C.px + C.pw * 0.5 + 0.35
	# les estrades de la vitrine, de part et d'autre de la porte : les mannequins regardent la rue
	var k: int = 0
	for e in [[0.15, p0], [p1, W - 0.15]]:
		var x0: float = e[0]
		var x1: float = e[1]
		if x1 - x0 < 0.7:
			continue
		C.boite(x0, 0.0, 0.3, x1, 0.22, 1.2, "blanc250", 1.0, TOUT & ~F_B)
		C.bloc(x0, 0.0, 0.3, x1, 0.22, 1.2)
		var nm: int = clampi(int((x1 - x0) / 0.8), 1, 3)
		for j in range(nm):
			_mannequin(C, x0 + (j + 0.5) * (x1 - x0) / nm, 0.22, 0.75, 0.0, g + k * 3 + j)
		k += 1
	# les portants, le long des murs
	var rr := RandomNumberGenerator.new()
	rr.seed = g + 9
	for cote in [0, 1]:
		var xw: float = 0.35 if cote == 0 else W - 0.35
		var za: float = 1.7
		var zb: float = D - 1.4
		if zb - za < 0.8:
			continue
		C.boite(xw - 0.02, 1.62, za, xw + 0.02, 1.66, zb, "chrome250", 1.0, TOUT)
		for zz in [za, zb]:
			C.boite(xw - 0.02, 0.0, zz - 0.02, xw + 0.02, 1.64, zz + 0.02, "chrome250", 1.0, TOUT)
		var z: float = za + 0.08
		while z < zb - 0.06:
			var tc: String = "prod%d_250" % rr.randi_range(0, 11)
			C.boite(xw - 0.2, 0.75 + rr.randf_range(0.0, 0.25), z, xw + 0.2, 1.6, z + 0.035, tc, 1.0, TOUT)
			C.boite(xw - 0.13, 1.6, z + 0.005, xw + 0.13, 1.63, z + 0.03, "chrome250", 1.0, F_H)
			z += 0.065
		C.bloc(xw - 0.25, 0.0, za, xw + 0.25, 1.66, zb, true)
		(plan["flane"] as Array).append([xw + (0.7 if cote == 0 else -0.7), (za + zb) * 0.5, -90.0 if cote == 0 else 90.0, "debout"])
	# la table des pulls pliés, au milieu
	if W > 4.2 and D > 4.6:
		Mb.table_carree(C, W * 0.5, D - 2.1, minf(1.6, W - 2.4), 0.8, 0.8, "chene250")
		for j2 in range(4):
			for h in range(3):
				C.boite(W * 0.5 - 0.6 + j2 * 0.4, 0.8 + h * 0.06, D - 2.3, W * 0.5 - 0.3 + j2 * 0.4, 0.86 + h * 0.06, D - 1.95, "prod%d_250" % ((j2 * 3 + h + g) % 12), 1.0, TOUT & ~F_B)
	# le comptoir (à droite, au fond) et la cabine d'essayage (à gauche)
	Mb.comptoir(C, W - 1.8, D - 1.0, W - 0.5, D - 0.5, 0.98, "noir250", "marbre250")
	Mb.caisse(C, W - 0.9, 0.98, D - 0.75, 0.0)
	plan["vendeur"] = [W - 1.15, D - 0.25, 0.0, "comptoir"]
	plan["caisse"] = [W - 1.15, D - 1.45, 180.0]
	var rideau: String = Mb.mc(C, "rideau_cabine250", Color(0.3, 0.12, 0.15), 0.95)
	C.boite(0.1, 0.0, D - 1.2, 0.15, 2.3, D - 0.05, "noyer250", 1.0, TOUT)
	C.boite(0.1, 2.25, D - 1.2, 1.2, 2.3, D - 1.15, "chrome250", 1.0, TOUT)
	C.boite(0.15, 0.05, D - 1.18, 1.15, 2.25, D - 1.14, rideau, 1.0, F_AV | F_AR)
	C.bloc(0.1, 0.0, D - 1.2, 1.2, 2.3, D - 0.05)
	# un grand miroir, au mur
	C.boite(W * 0.5 - 0.35, 0.3, D - 0.04, W * 0.5 + 0.35, 2.1, D - 0.02, Mb.mc(C, "miroir250", Color(0.85, 0.88, 0.9), 0.02, 1.0), 1.0, F_AV)
	Mb.plante(C, W * 0.5 - 0.8 if W > 3.5 else W - 0.5, D - 0.4, 1.5, "blanc250")


## Un mannequin de vitrine (le pied, le corps habillé, le cou, la tête lisse)
static func _mannequin(C, x: float, y: float, z: float, a: float, graine: int) -> void:
	var habit: String = "prod%d_250" % (graine % 12)
	var haut: String = "prod%d_250" % ((graine * 7 + 3) % 12)
	var peau: String = Mb.mc(C, "mannequin250", Color(0.92, 0.9, 0.86), 0.35)
	C.cyl(x, y, z, 0.16, 0.16, 0.02, "chrome250", 14)
	C.cyl(x, y + 0.02, z, 0.015, 0.015, 0.25, "chrome250", 6, false)
	if graine % 2 == 0:
		C.cyl(x, y + 0.27, z, 0.25, 0.15, 0.68, habit, 14)
	else:
		for s in [-1.0, 1.0]:
			C.cyl(x + s * 0.07, y + 0.27, z, 0.065, 0.075, 0.68, habit, 10)
	C.cyl(x, y + 0.95, z, 0.15, 0.17, 0.58, haut, 14)
	for s2 in [-1.0, 1.0]:
		C.k.cyl(C.L(x + s2 * 0.2, y + 1.48, z) * Transform3D(Basis(Vector3.BACK, s2 * 0.2), Vector3.ZERO), 0.045, 0.04, -0.55, haut, 8)
	C.cyl(x, y + 1.53, z, 0.045, 0.045, 0.1, peau, 8)
	Mb.sphere(C, x, y + 1.72, z, 0.1, peau, 10, 1.2)


# =================================================================== le café

static func _cafe(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	var g: int = int(C.graine * 1000.0)
	# le comptoir au fond à droite, la machine à expresso, la vitrine des gâteaux, l'ardoise
	var cx0: float = maxf(W - 2.4, C.xr)
	Mb.comptoir(C, cx0, D - 1.5, W - 0.2, D - 0.9, 1.04, "noyer250", "marbre250")
	C.boite(W - 1.45, 1.04, D - 1.35, W - 0.9, 1.48, D - 1.0, "inox250", 1.0, TOUT & ~F_B)
	C.boite(W - 1.42, 1.48, D - 1.33, W - 0.93, 1.52, D - 1.02, "chrome250", 1.0, TOUT & ~F_B)
	for t in range(2):
		C.cyl(W - 1.3 + t * 0.25, 1.16, D - 1.42, 0.03, 0.035, 0.06, "ceramique", 10)
	if W - 1.6 - cx0 > 0.5:
		C.boite(cx0 + 0.1, 1.04, D - 1.48, W - 1.6, 1.4, D - 1.05, "verre250", 1.0, TOUT)
		var ng: int = int((W - 1.7 - cx0) / 0.2)
		for j in range(ng):
			C.cyl(cx0 + 0.25 + j * 0.2, 1.06, D - 1.25, 0.075, 0.075, 0.07, ["gateau", "chocolat", "prod1_250", "prod6_250"][(j + g) % 4], 12)
	Mb.etagere(C, cx0, D - 0.35, W - 0.2, D - 0.02, 2.2, 4, F_AV, "the", g, "noyer250")
	Mb.affiche(C, cx0 - 0.6 if cx0 > 1.4 else W * 0.5, 2.0 if cx0 > 1.4 else 2.6, D - 0.03, 0.0, 0.9 if cx0 > 1.4 else 0.75, 0.7 if cx0 > 1.4 else 0.56, Rect2(0, 1400, 600, 460))
	plan["vendeur"] = [(cx0 + W - 0.2) * 0.5, D - 0.6, 0.0, "comptoir"]
	plan["caisse"] = [(cx0 + W - 0.2) * 0.5, D - 1.95, 180.0]
	plan["repas"] = true
	# les tables : contre la vitre (on regarde la rue), puis une rangée au milieu
	var bois: String = "noyer250"
	var assise: String = Mb.mc(C, "assise_cafe250", Color(0.45, 0.22, 0.14), 0.6)
	for e in [[0.8, true], [2.3, false]]:
		var zt: float = float(e[0])
		if zt + 0.9 > D - 1.6:
			continue
		var x: float = (C.xr + 0.55) if bool(e[1]) else 0.85
		while x + 0.55 < (W - 0.3 if zt < D - 2.4 else cx0 - 0.3):
			Mb.table_ronde(C, x, zt, 0.34, 0.76, "marbre250", "noir250")
			for s in [-1.0, 1.0]:
				var xc: float = x + s * 0.52
				var hs: float = Mb.chaise(C, xc, zt, -90.0 * s, bois, assise)
				_siege(plan, xc, zt, -90.0 * s, hs, Vector3(x + s * 0.12, 0.76, zt), true)
			x += 1.45
	Mb.suspension(C, W * 0.3, 1.6, 2.35, 0.14, Mb.lueur(C, "globe250", Color(1.0, 0.85, 0.62), 1.6))
	Mb.suspension(C, W * 0.7, 1.6, 2.35, 0.14, "globe250")
	Mb.suspension(C, (cx0 + W) * 0.5, D - 1.2, 2.25, 0.12, "globe250")


# =================================================================== la boulangerie

static func _boulangerie(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	# la vitrine réfrigérée des gâteaux, d'un bout à l'autre (on passe à droite)
	var x0: float = 0.4
	var x1: float = W - 0.9
	C.boite(x0, 0.0, D - 1.8, x1, 0.75, D - 1.1, "blanc250", 1.0, TOUT & ~F_B)
	C.boite(x0, 0.75, D - 1.8, x1, 0.78, D - 1.1, "marbre250", 1.0, TOUT)
	C.boite(x0, 0.78, D - 1.75, x1, 1.2, D - 1.12, "verre250", 1.0, TOUT)
	C.boite(x0, 1.2, D - 1.8, x1, 1.23, D - 1.1, "blanc250", 1.0, TOUT)
	C.bloc(x0, 0.0, D - 1.8, x1, 1.23, D - 1.1)
	var n: int = int((x1 - x0 - 0.2) / 0.22)
	for i in range(n):
		for j in range(2):
			var xc: float = x0 + 0.2 + i * 0.22
			var zz: float = D - 1.6 + j * 0.28
			match (i + j) % 4:
				0:
					C.cyl(xc, 0.8, zz, 0.08, 0.08, 0.06, "gateau", 12)
					Mb.sphere(C, xc, 0.88, zz, 0.025, "prod0_250", 5)
				1:
					C.cyl(xc, 0.8, zz, 0.07, 0.07, 0.07, "chocolat", 12)
				2:
					Mb.sphere(C, xc, 0.84, zz, 0.06, "pain", 7, 0.6)
				_:
					C.boite(xc - 0.07, 0.8, zz - 0.04, xc + 0.07, 0.86, zz + 0.04, "prod1_250", 1.0, TOUT & ~F_B)
	Mb.caisse(C, x1 - 0.3, 1.23, D - 1.45, 0.0)
	# derrière : les paniers de pains, les baguettes dressées
	C.boite(0.3, 0.0, D - 0.5, W - 0.3, 2.1, D - 0.05, "noyer250", 1.0, F_AV | F_H | F_D | F_G)
	for et in range(4):
		var y: float = 0.5 + et * 0.4
		C.boite(0.32, y, D - 0.5, W - 0.32, y + 0.025, D - 0.05, "noyer250", 1.0, TOUT)
		var nb: int = int((W - 0.8) / 0.3)
		for k in range(nb):
			var xb: float = 0.5 + k * 0.3
			if et == 3:
				for b in range(3):
					C.k.cyl(C.L(xb - 0.05 + b * 0.05, y + 0.025, D - 0.2) * Transform3D(Basis(Vector3.RIGHT, -0.25), Vector3.ZERO), 0.025, 0.028, 0.38, "pain", 8)
			else:
				Mb.sphere(C, xb, y + 0.08, D - 0.28, 0.1, "pain", 8, 0.65)
	C.bloc(0.3, 0.0, D - 0.5, W - 0.3, 2.1, D - 0.05)
	plan["vendeur"] = [W * 0.5 - 0.3, D - 0.8, 0.0, "comptoir"]
	plan["caisse"] = [x1 - 0.3, D - 2.15, 180.0]
	plan["file"] = [[W * 0.5, D - 2.6, 180.0], [W * 0.5 + 0.2, D - 3.2, 180.0]]
	# le présentoir des biscuits, près de la vitre (côté droit)
	if W - 0.8 > C.xr + 0.6:
		Mb.table_ronde(C, W - 0.75, 1.0, 0.35, 0.8, "noyer250")
		for j2 in range(5):
			C.boite(W - 0.95 + float(j2 % 3) * 0.14, 0.8, 0.88 + float(j2 / 3) * 0.16, W - 0.83 + float(j2 % 3) * 0.14, 0.92, 0.98 + float(j2 / 3) * 0.16, "prod%d_250" % (j2 + 1), 1.0, TOUT & ~F_B)
	_nom_au_mur(C, W * 0.5, 2.55, D - 0.04, 0.0, 0.3, Color(0.42, 0.22, 0.08))
	Mb.suspension(C, W * 0.3, D - 1.45, 2.3, 0.13, Mb.lueur(C, "globe250", Color(1.0, 0.85, 0.62), 1.6))
	Mb.suspension(C, W * 0.7, D - 1.45, 2.3, 0.13, "globe250")


# =================================================================== le bubble tea, le bar à jus

static func _bulles(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	var g: int = int(C.graine * 1000.0)
	var jus: bool = C.met == "jus"
	var face: String = Mb.mc(C, "face_bar250", Color(0.65, 0.88, 0.8) if not jus else Color(0.95, 0.55, 0.15), 0.5)
	Mb.comptoir(C, 0.3, D - 1.4, W - 0.3, D - 0.9, 1.04, face, "blanc250")
	Mb.caisse(C, W - 0.75, 1.04, D - 1.15, 0.0)
	# derrière : les machines, les théières, les shakers ; ou les paniers de fruits et les mixeurs
	C.boite(0.3, 0.0, D - 0.55, W - 0.3, 0.92, D - 0.05, "inox250", 1.0, TOUT & ~F_B)
	C.bloc(0.3, 0.0, D - 0.55, W - 0.3, 0.92, D - 0.05)
	var nm: int = int((W - 0.8) / 0.4)
	for i in range(nm):
		var xm: float = 0.55 + i * 0.4
		if jus:
			if i % 2 == 0:
				C.cyl(xm, 0.92, D - 0.3, 0.07, 0.08, 0.12, "anthracite250", 12)
				C.cyl(xm, 1.04, D - 0.3, 0.07, 0.09, 0.22, "verre250", 12)
			else:
				C.cyl(xm, 0.92, D - 0.3, 0.16, 0.12, 0.12, "lattes250", 12)
				for f in range(5):
					Mb.sphere(C, xm + cos(f * 1.3) * 0.08, 1.06, D - 0.3 + sin(f * 1.3) * 0.08, 0.05, ["prod1_250", "prod2_250", "prod3_250", "prod0_250"][(f + i) % 4], 6)
		else:
			C.cyl(xm, 0.92, D - 0.3, 0.11, 0.11, 0.38, "inox250", 14)
			C.cyl(xm, 1.3, D - 0.3, 0.06, 0.03, 0.05, "noir250", 8)
	# les écrans du menu, au-dessus
	var ne: int = clampi(int((W - 0.6) / 1.0), 1, 5)
	for j in range(ne):
		Mb.affiche(C, 0.3 + (j + 0.5) * (W - 0.6) / ne, 2.15, D - 0.03, 0.0, (W - 0.6) / ne - 0.1, 0.62, Rect2(1024 + (j % 2) * 512, 0, 500, 330) if not jus else Rect2(1024 + (j % 2) * 512, 340, 500, 330), "menus_lum250")
	# le comptoir le long de la vitre, et ses tabourets hauts
	var b0: float = maxf(C.xr, 0.2)
	var b1: float = W - 0.2
	if b1 - b0 > 1.0:
		C.boite(b0, 1.04, 0.05, b1, 1.08, 0.45, "blanc250", 1.0, TOUT)
		C.bloc(b0, 0.0, 0.05, b1, 1.08, 0.45)
		for xb in [b0 + 0.1, b1 - 0.1]:
			C.boite(xb - 0.02, 0.0, 0.25, xb + 0.02, 1.04, 0.29, "chrome250", 1.0, TOUT)
		var ns: int = int((b1 - b0) / 0.65)
		for k in range(ns):
			var xs: float = b0 + (k + 0.5) * (b1 - b0) / ns
			var hs: float = Mb.tabouret(C, xs, 0.8, 0.74, Mb.mc(C, "assise_bulle250", Color(0.98, 0.6, 0.75) if not jus else Color(0.3, 0.65, 0.3), 0.5))
			_siege(plan, xs, 0.8, 0.0, hs, Vector3(xs, 1.08, 0.28), true)
	plan["repas"] = true
	plan["vendeur"] = [W * 0.5, D - 0.7, 0.0, "comptoir"]
	plan["caisse"] = [W - 0.75, D - 1.85, 180.0]
	(plan["flane"] as Array).append([W * 0.5 - 0.5, D - 2.2, 180.0, "debout"])
	_nom_au_mur(C, W * 0.5, 2.75, D - 0.03, 0.0, 0.22, Color(0.15, 0.15, 0.18) if jus else Color(0.85, 0.2, 0.45))
	if g % 2 == 0:
		Mb.plante(C, W - 0.45, 1.5 if D > 4.0 else 1.2, 1.3, "blanc250")


# =================================================================== la librairie

static func _librairie(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	var g: int = int(C.graine * 1000.0)
	var bois: String = "noyer250"
	# les bibliothèques, du sol au plafond, le long des deux murs (côté porte, après le passage)
	Mb.etagere(C, W - 0.38, 0.3, W - 0.02, D - 0.05, 2.5, 7, F_G, "livres" if g % 2 == 0 else "mangas", g, bois)
	Mb.etagere(C, 0.0, 1.5, 0.38, D - 0.05, 2.5, 7, F_D, "mangas" if g % 2 == 0 else "livres", g + 11, bois)
	(plan["flane"] as Array).append([W - 0.85, D * 0.5, -90.0, "lire"])
	(plan["flane"] as Array).append([0.85, D * 0.5 + 0.5, 90.0, "debout"])
	# la table des nouveautés, au milieu (les piles, les livres ouverts)
	var tx0: float = maxf(W * 0.3, C.xr - 0.2)
	var tx1: float = W * 0.7
	if tx1 - tx0 > 0.7 and W > 3.6:
		Mb.table_carree(C, (tx0 + tx1) * 0.5, 2.1, tx1 - tx0, 0.9, 0.8, bois)
		var r := RandomNumberGenerator.new()
		r.seed = g + 3
		var x: float = tx0 + 0.15
		while x < tx1 - 0.15:
			for zz in [1.85, 2.3]:
				var nh: int = r.randi_range(2, 6)
				for h in range(nh):
					C.boite(x - 0.1, 0.8 + h * 0.03, zz - 0.14, x + 0.1, 0.83 + h * 0.03, zz + 0.14, "prod%d_250" % r.randi_range(0, 11), 1.0, TOUT & ~F_B)
				Mb.etiquette(C, C.P(x, 0.832 + nh * 0.03, zz), Vector3.UP, 0.19, 0.27, 208 + r.randi_range(0, 15))
			x += 0.3
	# le comptoir du libraire, au fond, et le fauteuil pour lire
	var cx0: float = maxf(0.6, W - 2.2)
	if W - 0.45 - cx0 > 0.8:
		Mb.comptoir(C, cx0, D - 1.3, W - 0.45, D - 0.8, 0.95, bois, "chene250")
		Mb.caisse(C, W - 0.8, 0.95, D - 1.05, 0.0)
		plan["vendeur"] = [(cx0 + W - 0.45) * 0.5, D - 0.5, 0.0, "comptoir"]
		plan["caisse"] = [(cx0 + W - 0.45) * 0.5, D - 1.75, 180.0]
	else:
		plan["vendeur"] = [W * 0.5, D - 0.6, 0.0, "debout"]
	if D > 4.4 and W > 3.2:
		var fx: float = maxf(C.xr - 0.3, 0.75)
		var hs: float = _fauteuil(C, fx, D - 1.0, 0.0, "cuir250")
		_siege(plan, fx, D - 1.0, 0.0, hs)
		Mb.suspension(C, fx + 0.5, D - 1.1, 2.1, 0.12, Mb.lueur(C, "globe250", Color(1.0, 0.85, 0.62), 1.6))
	Mb.suspension(C, W * 0.5, 2.1, 2.4, 0.14, Mb.lueur(C, "globe250", Color(1.0, 0.85, 0.62), 1.6))


## Un fauteuil (de cuir) ; renvoie la hauteur de l'assise
static func _fauteuil(C, x: float, z: float, a: float, cuir: String) -> float:
	var xf: Transform3D = C.L(x, 0.0, z, a)
	C.k.box(xf * Transform3D(Basis(), Vector3(0, 0.22, 0)), Vector3(0.78, 0.24, 0.74), cuir, 1.0)
	C.k.box(xf * Transform3D(Basis(), Vector3(0, 0.38, 0.02)), Vector3(0.6, 0.08, 0.62), cuir, 1.0)
	C.k.box(xf * Transform3D(Basis(Vector3.RIGHT, -0.12), Vector3(0, 0.66, -0.3)), Vector3(0.74, 0.6, 0.14), cuir, 1.0)
	for s in [-1.0, 1.0]:
		C.k.box(xf * Transform3D(Basis(), Vector3(s * 0.34, 0.52, 0.0)), Vector3(0.12, 0.26, 0.72), cuir, 1.0)
		for sz in [-0.3, 0.3]:
			C.k.box(xf * Transform3D(Basis(), Vector3(s * 0.32, 0.05, sz)), Vector3(0.05, 0.1, 0.05), "noyer250", 1.0)
	C.k.col_box(xf * Transform3D(Basis(), Vector3(0, 0.3, -0.05)), Vector3(0.78, 0.6, 0.7))
	C.garde(x - 0.45, z - 0.45, x + 0.45, z + 0.45)
	return 0.42


# =================================================================== le tatoueur

static func _tatoueur(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	var g: int = int(C.graine * 1000.0)
	# le fauteuil de tatouage, au milieu, sous sa lampe
	var fx: float = maxf(W * 0.4, C.xr)
	var noir: String = "cuir_noir250"
	C.boite(fx + 0.1, 0.0, 2.3, fx + 0.55, 0.45, 3.3, "chrome250", 1.0, TOUT & ~F_B)
	C.boite(fx, 0.45, 2.0, fx + 0.65, 0.62, 3.6, noir, 1.0, TOUT)
	C.k.box(C.L(fx + 0.325, 0.82, 3.55) * Transform3D(Basis(Vector3.RIGHT, 0.55), Vector3.ZERO), Vector3(0.62, 0.5, 0.1), noir, 1.0)
	C.bloc(fx, 0.0, 2.0, fx + 0.65, 0.7, 3.6)
	C.cyl(fx + 0.9, 0.0, 2.5, 0.2, 0.2, 0.02, "chrome250", 12)
	C.cyl(fx + 0.9, 0.02, 2.5, 0.02, 0.02, 1.6, "chrome250", 6, false)
	C.boite(fx + 0.9, 1.6, 2.5, fx + 0.35, 1.63, 2.53, "chrome250", 1.0, TOUT)
	C.cyl(fx + 0.35, 1.45, 2.51, 0.12, 0.05, 0.15, "noir250", 12)
	C.cyl(fx + 0.35, 1.45, 2.51, 0.1, 0.1, 0.006, Mb.lueur(C, "lampe_froide250", Color(0.9, 0.95, 1.0), 2.6), 12)
	# le petit chariot (les encres, les gants)
	C.boite(fx - 0.6, 0.0, 2.6, fx - 0.15, 0.8, 3.0, "inox250", 1.0, TOUT & ~F_B)
	C.bloc(fx - 0.6, 0.0, 2.6, fx - 0.15, 0.8, 3.0)
	for j in range(6):
		C.cyl(fx - 0.52 + float(j % 3) * 0.14, 0.8, 2.7 + float(j / 3) * 0.15, 0.025, 0.025, 0.08, "prod%d_250" % (j * 2), 8)
	# les planches de dessins au mur (la porte d'un côté, l'accueil de l'autre)
	for i in range(int((W - 0.8) / 0.55)):
		for jj in range(2):
			Mb.affiche(C, 0.5 + i * 0.55, 1.55 + jj * 0.62, D - 0.03, 0.0, 0.46, 0.56, Rect2(1024 + ((i + jj + g) % 4) * 256, 680, 250, 300))
	# l'accueil, côté droit près de la vitre, et le canapé d'attente
	if W - 1.4 > C.xr:
		Mb.comptoir(C, W - 1.4, 0.8, W - 0.2, 1.3, 1.02, "noir250", "noir250", F_G)
		Mb.caisse(C, W - 0.8, 1.02, 1.05, -90.0)
	if D - 1.0 > 2.2:
		var hs: float = _canape(C, 0.45, 2.4, 90.0, "cuir_noir250")
		_siege(plan, 0.45, 2.15, 90.0, hs)
		_siege(plan, 0.45, 2.75, 90.0, hs)
	plan["vendeur"] = [fx + 1.0, 2.1, -90.0, "bras_croises"]
	plan["caisse"] = [W - 1.85, 1.05, 90.0]
	var neon: String = Mb.lueur(C, "neon_rose250", Color(1.0, 0.25, 0.75), 2.6)
	C.k.ring(C.L(W * 0.5, 2.55, D - 0.04) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO), 0.28, 0.3, 0.02, neon, 24)
	_nom_au_mur(C, W * 0.5, 2.55, D - 0.03, 0.0, 0.18, Color(0.95, 0.95, 0.95))


## Un canapé (le long de z, l'assise vers « a ») ; renvoie la hauteur de l'assise
static func _canape(C, x: float, z: float, a: float, cuir: String) -> float:
	var xf: Transform3D = C.L(x, 0.0, z, a)
	C.k.box(xf * Transform3D(Basis(), Vector3(0, 0.22, 0)), Vector3(1.5, 0.24, 0.72), cuir, 1.0)
	C.k.box(xf * Transform3D(Basis(), Vector3(0, 0.38, 0.04)), Vector3(1.36, 0.08, 0.6), cuir, 1.0)
	C.k.box(xf * Transform3D(Basis(), Vector3(0, 0.62, -0.3)), Vector3(1.5, 0.5, 0.14), cuir, 1.0)
	for s in [-1.0, 1.0]:
		C.k.box(xf * Transform3D(Basis(), Vector3(s * 0.7, 0.5, 0.0)), Vector3(0.12, 0.24, 0.72), cuir, 1.0)
	C.k.col_box(xf * Transform3D(Basis(), Vector3(0, 0.3, -0.05)), Vector3(1.5, 0.6, 0.7))
	var e: float = 0.4
	C.garde(x - e, z - 0.8, x + e, z + 0.8)
	return 0.42


# =================================================================== la réparation des robots

static func _reparation(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	var g: int = int(C.graine * 1000.0)
	# l'établi, au fond ; le robot qu'on répare dessus ; le panneau d'outils
	C.boite(0.3, 0.0, D - 1.0, W - 0.3, 0.88, D - 0.3, "anthracite250", 1.0, TOUT & ~F_B)
	C.boite(0.25, 0.88, D - 1.05, W - 0.25, 0.94, D - 0.28, "chene250", 1.0, TOUT)
	C.bloc(0.25, 0.0, D - 1.05, W - 0.25, 0.94, D - 0.28)
	_robot(C, W * 0.5, 0.94, D - 0.65, 0.0, 0.7, g)
	C.boite(0.3, 1.2, D - 0.04, W - 0.3, 2.3, D - 0.02, Mb.mc(C, "panneau_outils250", Color(0.85, 0.55, 0.12), 0.7), 1.0, F_AV)
	var r := RandomNumberGenerator.new()
	r.seed = g
	for i in range(int((W - 0.8) / 0.22)):
		var xo: float = 0.45 + i * 0.22
		C.boite(xo - 0.015, 1.4 + r.randf_range(0.0, 0.5), D - 0.06, xo + 0.015, 2.1, D - 0.04, "alu250" if i % 2 == 0 else "noir250", 1.0, TOUT)
	C.k.box(C.L(W * 0.5 - 0.6, 0.94, D - 0.45), Vector3(0.25, 0.12, 0.18), "prod0_250", 1.0)
	C.anims.append([C.P(W * 0.5 + 0.15, 1.1, D - 0.55), "etincelles"])
	# les rayons des pièces, contre le mur de droite (des bacs étiquetés)
	if D - 1.5 > 1.6:
		Mb.etagere(C, W - 0.48, 0.9, W - 0.02, D - 1.5, 2.1, 5, F_G, "pieces", g + 2, "alu250")
	# les robots qui attendent, avec leur étiquette (contre le mur de la porte)
	var z: float = 1.8
	var nr: int = 0
	while z < D - 1.4 and nr < 2:
		_robot(C, 0.45, 0.0, z, 90.0, 1.1, g + nr)
		C.bloc(0.15, 0.0, z - 0.3, 0.75, 1.2, z + 0.3)
		z += 0.85
		nr += 1
	# le comptoir des clients, près de la vitre à droite
	if W - 1.5 > C.xr:
		Mb.comptoir(C, W - 1.5, 0.9, W - 0.55, 1.4, 1.0, "anthracite250", "chene250", F_AV)
		Mb.caisse(C, W - 0.85, 1.0, 1.15, 0.0)
		plan["caisse"] = [W - 1.0, 0.5, 180.0]
	plan["vendeur"] = [W * 0.5 + 0.5, D - 1.45, 180.0, "bricoler"]
	(plan["flane"] as Array).append([1.15, 2.1, -90.0, "debout"])


## Un robot (en panne, ou qu'on répare) : la caisse du corps, la tête et son œil, les bras
static func _robot(C, x: float, y: float, z: float, a: float, s: float, graine: int) -> void:
	var corps: String = ["alu250", "prod1_250", "prod4_250", "blanc250"][graine % 4]
	var xf: Transform3D = C.L(x, y, z, a)
	C.k.box(xf * Transform3D(Basis(), Vector3(0, 0.25 * s, 0)), Vector3(0.36, 0.42, 0.28) * s, corps, 1.0)
	C.k.box(xf * Transform3D(Basis(), Vector3(0, 0.6 * s, 0)), Vector3(0.26, 0.22, 0.24) * s, corps, 1.0)
	C.k.box(xf * Transform3D(Basis(), Vector3(0, 0.62 * s, 0.125 * s)), Vector3(0.16, 0.05, 0.01) * s, Mb.lueur(C, "oeil_robot250", Color(0.25, 0.9, 1.0), 2.0), 1.0)
	for sx in [-1.0, 1.0]:
		C.k.cyl(xf * Transform3D(Basis(Vector3.BACK, sx * 0.5), Vector3(sx * 0.2 * s, 0.38 * s, 0)), 0.035 * s, 0.03 * s, -0.32 * s, "anthracite250", 8)
	C.k.cyl(xf * Transform3D(Basis(), Vector3(0, 0.71 * s, 0)), 0.006, 0.006, 0.12 * s, "anthracite250", 4)


# =================================================================== l'épicerie

static func _epicerie(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	var g: int = int(C.graine * 1000.0)
	Mb.etagere(C, W - 0.45, 0.5, W - 0.02, D - 0.05, 2.0, 5, F_G, "epicerie", g, "chene250")
	if D - 0.05 - 1.5 > 1.0:
		Mb.etagere(C, 0.0, 1.5, 0.45, D - 1.3, 2.0, 5, F_D, "epicerie", g + 3, "chene250")
	# les cageots de fruits et de légumes, en pente, au milieu
	if W > 3.5:
		var xg: float = maxf(W * 0.5, C.xr + 0.4)
		if xg + 0.45 < W - 0.9:
			C.boite(xg - 0.45, 0.0, 1.3, xg + 0.45, 0.6, D - 1.4, "chene250", 1.0, TOUT & ~F_B)
			C.bloc(xg - 0.45, 0.0, 1.3, xg + 0.45, 0.75, D - 1.4)
			var r := RandomNumberGenerator.new()
			r.seed = g + 5
			var z: float = 1.4
			while z < D - 1.5:
				for s in [-1.0, 1.0]:
					var xc: float = xg + s * 0.22
					C.boite(xc - 0.2, 0.6, z, xc + 0.2, 0.68, z + 0.36, "lattes250", 1.0, TOUT & ~F_B)
					var fr: String = ["prod0_250", "prod1_250", "prod2_250", "prod3_250", "pomme"][r.randi() % 5]
					for f in range(6):
						Mb.sphere(C, xc - 0.12 + float(f % 3) * 0.12, 0.73, z + 0.09 + float(f / 3) * 0.17, 0.055, fr, 6)
				z += 0.42
			(plan["flane"] as Array).append([xg - 0.85, (1.3 + D - 1.4) * 0.5, 90.0, "debout"])
	# le comptoir, au fond à gauche, la balance, la caisse
	Mb.comptoir(C, 0.6, D - 1.2, minf(2.4, W - 1.0), D - 0.65, 0.95, "chene250", "chene250")
	Mb.caisse(C, minf(2.4, W - 1.0) - 0.35, 0.95, D - 0.9, 0.0)
	C.cyl(0.95, 0.95, D - 0.95, 0.12, 0.12, 0.03, "inox250", 14)
	C.boite(0.85, 0.95, D - 1.05, 1.05, 1.08, D - 0.85, "blanc250", 1.0, TOUT & ~F_B)
	plan["vendeur"] = [(0.6 + minf(2.4, W - 1.0)) * 0.5, D - 0.35, 0.0, "comptoir"]
	plan["caisse"] = [(0.6 + minf(2.4, W - 1.0)) * 0.5 + 0.2, D - 1.6, 180.0]
	(plan["flane"] as Array).append([W - 0.9, D * 0.5, -90.0, "debout"])


# =================================================================== la salle de jeux

static func _jeux(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	var g: int = int(C.graine * 1000.0)
	# deux rangées de bornes (dos à dos au milieu, ou face à la vitre)
	var lignes: Array = [1.8, 3.6]
	var nb: int = 0
	for zl in lignes:
		if zl + 0.6 > D - 0.3:
			continue
		var x: float = maxf(0.35, C.xr if zl < 2.0 else 0.35)
		while x + 0.62 < W - 0.3:
			_borne(C, x + 0.31, zl, 0.0, g + nb)
			if nb % 2 == 0:
				(plan["flane"] as Array).append([x + 0.31, zl - 0.55, 180.0, "debout"])
			x += 0.7
			nb += 1
	# le changeur de jetons, près de la porte
	if W - 0.8 > C.xr:
		C.boite(W - 0.75, 0.0, 0.4, W - 0.2, 1.65, 0.85, "anthracite250", 1.0, TOUT & ~F_B)
		C.boite(W - 0.7, 1.1, 0.39, W - 0.25, 1.45, 0.4, Mb.lueur(C, "changeur250", Color(1.0, 0.8, 0.2), 1.4), 1.0, F_AV)
		C.bloc(W - 0.75, 0.0, 0.4, W - 0.2, 1.65, 0.85)
	plan["vendeur"] = [W - 0.55, 1.4, -90.0, "bras_croises"]
	plan["caisse"] = []


## Une borne d'arcade (le meuble, l'écran qui joue tout seul, le tableau de commande, le fronton lumineux)
static func _borne(C, x: float, z: float, a: float, graine: int) -> void:
	var xf: Transform3D = C.L(x, 0.0, z, a)
	var corps: String = ["borne_vert250", "borne_bleu250", "borne_rouge250", "borne_violet250"][graine % 4]
	if C.R.mat(corps) == null:
		Mb.mc(C, "borne_vert250", Color(0.03, 0.16, 0.07), 0.45)
		Mb.mc(C, "borne_bleu250", Color(0.03, 0.06, 0.2), 0.45)
		Mb.mc(C, "borne_rouge250", Color(0.25, 0.02, 0.04), 0.45)
		Mb.mc(C, "borne_violet250", Color(0.14, 0.03, 0.22), 0.45)
	C.k.box(xf * Transform3D(Basis(), Vector3(0, 0.45, 0.05)), Vector3(0.62, 0.9, 0.6), corps, 1.0)
	C.k.box(xf * Transform3D(Basis(), Vector3(0, 1.3, 0.12)), Vector3(0.62, 0.8, 0.46), corps, 1.0)
	C.k.box(xf * Transform3D(Basis(Vector3.RIGHT, 0.35), Vector3(0, 0.98, -0.22)), Vector3(0.6, 0.06, 0.32), "noir250", 1.0)
	for b in range(4):
		C.k.cyl(xf * Transform3D(Basis(Vector3.RIGHT, 0.35), Vector3(-0.15 + b * 0.1, 1.02, -0.24)), 0.025, 0.025, 0.02, Mb.lueur(C, "bouton_borne%d_250" % (b % 3), [Color(1.0, 0.2, 0.2), Color(0.2, 0.6, 1.0), Color(1.0, 0.85, 0.2)][b % 3], 1.5), 8)
	C.k.cyl(xf * Transform3D(Basis(), Vector3(0.2, 1.0, -0.2)), 0.012, 0.012, 0.09, "noir250", 6)
	var ec: String = "ecran_borne%d_250" % (graine % 4)
	if C.R.mat(ec) == null:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/arcade_ecran_v175.gdshader")
		m.set_shader_parameter("jeu", graine % 4)
		m.set_shader_parameter("graine", float(graine % 97) * 0.37)
		m.set_shader_parameter("force", 1.4)
		C.R._put(ec, m)
	C.k.quad(xf * Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 1.32, -0.115)), 0.5, 0.4, ec)
	C.k.box(xf * Transform3D(Basis(), Vector3(0, 1.82, -0.02)), Vector3(0.62, 0.22, 0.3), Mb.lueur(C, "fronton%d_250" % (graine % 4), [Color(0.3, 1.0, 0.45), Color(0.3, 0.7, 1.0), Color(1.0, 0.3, 0.3), Color(0.75, 0.35, 1.0)][graine % 4], 1.3), 1.0)
	C.k.col_box(xf * Transform3D(Basis(), Vector3(0, 0.95, 0.08)), Vector3(0.62, 1.9, 0.62))
	C.garde(x - 0.31, z - 0.28, x + 0.31, z + 0.38)


# =================================================================== le karaoké

static func _karaoke(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	var g: int = int(C.graine * 1000.0)
	# l'accueil, à droite près de la vitre
	if W - 1.8 > C.xr:
		Mb.comptoir(C, W - 1.8, 0.9, W - 0.3, 1.4, 1.04, Mb.mc(C, "accueil_k250", Color(0.3, 0.08, 0.35), 0.4), "noir250")
		Mb.caisse(C, W - 0.65, 1.04, 1.15, 0.0)
		plan["vendeur"] = [W - 1.05, 1.75, 180.0, "comptoir"]
		plan["caisse"] = [W - 1.05, 0.55, 0.0]
	else:
		plan["vendeur"] = [W * 0.5, 1.6, 180.0, "debout"]
	# la cabine vitrée, au fond : la banquette, l'écran, les micros, la boule à facettes
	var zb: float = maxf(2.3, D - 2.6)
	var cab: String = Mb.verre(C, "verre_cabine250", Color(0.6, 0.4, 0.8), 0.22)
	C.boite(0.25, 0.0, zb, W - 0.25, 2.5, zb + 0.04, cab, 1.0, TOUT)
	C.boite(0.25, 2.5, zb - 0.02, W - 0.25, C.H, zb + 0.06, "noir250", 1.0, TOUT)
	C.k.col_box(C.L(W * 0.5, 1.25, zb + 0.02), Vector3(W - 0.5, 2.5, 0.06))
	var hs: float = _canape(C, W * 0.5, D - 0.5, 180.0, Mb.mc(C, "skai_k250", Color(0.45, 0.06, 0.42), 0.4))
	Mb.ecran(C, W * 0.5, 1.7, zb + 0.08, 180.0, minf(1.4, W - 1.0), 0.8, "neo156/ecran_messages.png", 1.0)
	plan["cabine"] = {"x": W * 0.5, "z": D - 0.75, "a": 180.0, "h": hs, "zb": zb}
	_siege(plan, W * 0.5 - 0.35, D - 0.5, 180.0, hs)
	_siege(plan, W * 0.5 + 0.35, D - 0.5, 180.0, hs)
	var boule: String = Mb.mc(C, "facettes250", Color(0.85, 0.86, 0.9), 0.05, 1.0)
	Mb.sphere(C, W * 0.5, 2.55, (zb + D) * 0.5, 0.16, boule, 10)
	C.anims.append([C.P(W * 0.5, 2.55, (zb + D) * 0.5), "disco"])
	# les fauteuils d'attente, côté porte (après le passage)
	if zb - 1.5 > 0.6:
		var fh: float = _fauteuil(C, 0.55, zb - 0.6, 90.0, Mb.mc(C, "skai_k250", Color(0.45, 0.06, 0.42), 0.4))
		_siege(plan, 0.55, zb - 0.6, 90.0, fh)
	Mb.affiche(C, W - 0.03, 2.0, 1.9, -90.0, 0.55, 0.78, Rect2(1024, 1024, 400, 560))


# =================================================================== les sushis

static func _sushi(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	# le comptoir en boucle et son tapis roulant (les assiettes passent : boutiques_gens_v250)
	var x0: float = 0.8
	var x1: float = W - 0.8
	var z0: float = 1.6
	var z1: float = D - 1.2
	if x1 - x0 < 1.6:
		x0 = 0.5
		x1 = W - 0.5
	C.boite(x0, 0.0, z0, x1, 0.9, z1, "chene250", 1.0, TOUT & ~F_B)
	C.boite(x0 - 0.05, 0.9, z0 - 0.05, x1 + 0.05, 0.95, z1 + 0.05, "chene250", 1.0, TOUT)
	C.bloc(x0 - 0.05, 0.0, z0 - 0.05, x1 + 0.05, 0.95, z1 + 0.05)
	var tapis: String = Mb.mc(C, "tapis_sushi250", Color(0.25, 0.25, 0.27), 0.4, 0.3)
	var bd: float = 0.15
	C.boite(x0 + 0.05, 0.95, z0 + 0.05, x1 - 0.05, 0.97, z0 + 0.35, tapis, 1.0, F_H)
	C.boite(x0 + 0.05, 0.95, z1 - 0.35, x1 - 0.05, 0.97, z1 - 0.05, tapis, 1.0, F_H)
	C.boite(x0 + 0.05, 0.95, z0 + 0.35, x0 + 0.35, 0.97, z1 - 0.35, tapis, 1.0, F_H)
	C.boite(x1 - 0.35, 0.95, z0 + 0.35, x1 - 0.05, 0.97, z1 - 0.35, tapis, 1.0, F_H)
	plan["tapis"] = [x0 + 0.2, z0 + 0.2, x1 - 0.2, z1 - 0.2]
	# le chef, au milieu de la boucle (s'il y a la place), sa planche, les poissons sous verre
	var mid: bool = z1 - z0 > 1.6 and x1 - x0 > 2.2
	if mid:
		C.boite(x0 + 0.45, 0.97, z0 + 0.45, x1 - 0.45, 1.25, z0 + 0.7, "verre250", 1.0, TOUT)
		for j in range(int((x1 - x0 - 1.0) / 0.25)):
			C.k.box(C.L(x0 + 0.6 + j * 0.25, 1.0, z0 + 0.58), Vector3(0.16, 0.04, 0.08), ["prod0_250", "prod1_250", "blanc250"][j % 3], 1.0)
		plan["vendeur"] = [(x0 + x1) * 0.5, (z0 + z1) * 0.5 + 0.2, 0.0, "cuisiner"]
	else:
		plan["vendeur"] = [W * 0.5, D - 0.6, 0.0, "cuisiner"]
	# les tabourets, tout autour (devant, et sur les côtés si la place le permet)
	var assise: String = Mb.mc(C, "assise_sushi250", Color(0.75, 0.62, 0.45), 0.6)
	var x: float = x0 + 0.3
	while x < x1 - 0.2:
		if x > C.xr - 0.2 or z0 - 0.4 > 1.4:
			var hs: float = Mb.tabouret(C, x, z0 - 0.42, 0.68, assise)
			_siege(plan, x, z0 - 0.42, 180.0, hs, Vector3(x, 0.95, z0 + 0.1), true)
		x += 0.62
	if x0 > 0.6:
		var z: float = z0 + 0.3
		while z < z1 - 0.2:
			var hs2: float = Mb.tabouret(C, x0 - 0.4, z, 0.68, assise)
			_siege(plan, x0 - 0.4, z, 90.0, hs2, Vector3(x0 + 0.1, 0.95, z), true)
			var hs3: float = Mb.tabouret(C, x1 + 0.4, z, 0.68, assise)
			_siege(plan, x1 + 0.4, z, -90.0, hs3, Vector3(x1 - 0.1, 0.95, z), true)
			z += 0.62
	plan["repas"] = true
	plan["caisse"] = [W - 0.6, 0.9, 90.0] if W - 0.6 > C.xr else []
	# le comptoir des plats à emporter, près de la vitre à droite, et les lanternes
	for i in range(2):
		Mb.lanterne(C, W * (0.3 + 0.4 * i), 2.6, z0 - 0.9, 0.15, Color(0.98, 0.95, 0.85))
	_nom_au_mur(C, W * 0.5, 2.6, D - 0.03, 0.0, 0.26, Color(0.08, 0.12, 0.32))
	Mb.affiche(C, W * 0.5, 2.0, D - 0.03, 0.0, minf(1.6, W - 1.0), 0.5, Rect2(0, 1880, 1000, 160))


# =================================================================== l'agence

static func _agence(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	var g: int = int(C.graine * 1000.0)
	# deux bureaux (ou un), leur écran ; les chaises des clients devant
	var bureaux: Array = [W * 0.3, W * 0.7] if W > 4.6 else [W * 0.6]
	var k: int = 0
	for xb in bureaux:
		Mb.table_carree(C, xb, 2.45, 1.2, 0.7, 0.75, "blanc250", "chrome250")
		C.boite(xb - 0.25, 0.75, 2.6, xb + 0.25, 1.08, 2.63, "noir250", 1.0, TOUT)
		C.boite(xb - 0.23, 0.77, 2.595, xb + 0.23, 1.06, 2.6, Mb.lueur(C, "ecran_agence250", Color(0.7, 0.85, 1.0), 1.0), 1.0, F_AV)
		C.boite(xb - 0.02, 0.75, 2.63, xb + 0.02, 0.85, 2.68, "noir250", 1.0, TOUT)
		C.boite(xb - 0.2, 0.75, 2.25, xb + 0.2, 0.77, 2.38, "noir250", 1.0, TOUT & ~F_B)
		var hv: float = Mb.chaise(C, xb, 3.05, 0.0, "noir250", "cuir_noir250")
		for s in [-1.0, 1.0]:
			if bureaux.size() == 1 or absf(s) > 0.0:
				var xc: float = xb + s * 0.32
				var hs: float = Mb.chaise(C, xc, 1.85, 180.0, "chrome250", "tissu250")
				_siege(plan, xc, 1.85, 180.0, hs)
		if k == 0:
			plan["vendeur"] = [xb, 3.05, 0.0, "assis"]
		else:
			plan["second"] = [xb, 3.05, 0.0, "assis"]
		k += 1
	plan["caisse"] = []
	# les annonces (les maisons, les voyages) aux murs, le présentoir des brochures
	for i in range(clampi(int((W - 0.6) / 0.7), 1, 8)):
		Mb.affiche(C, 0.4 + i * 0.7, 1.75, D - 0.03, 0.0, 0.5, 0.68, Rect2(((i + g) % 4) * 256, 680, 250, 340))
	C.boite(W - 0.5, 0.0, D - 1.0, W - 0.1, 1.5, D - 0.6, "chrome250", 1.0, TOUT & ~F_B)
	for j in range(4):
		C.k.box(C.L(W - 0.3, 0.35 + j * 0.3, D - 1.02) * Transform3D(Basis(Vector3.RIGHT, -0.2), Vector3.ZERO), Vector3(0.3, 0.22, 0.01), "prod%d_250" % ((j + g) % 12), 1.0)
	C.bloc(W - 0.5, 0.0, D - 1.0, W - 0.1, 1.5, D - 0.6)
	Mb.plante(C, 0.45, D - 0.45, 1.7, "blanc250")
	_nom_au_mur(C, W * 0.5, 2.55, D - 0.03, 0.0, 0.24, Color(0.12, 0.13, 0.15))


# =================================================================== le coiffeur

static func _coiffeur(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	# les fauteuils face aux miroirs, au fond
	var nc: int = clampi(int((W - 0.4) / 1.3), 1, 4)
	var cuir: String = "cuir_noir250"
	var miroir: String = Mb.mc(C, "miroir250", Color(0.85, 0.88, 0.9), 0.02, 1.0)
	for k in range(nc):
		var x: float = 0.9 + k * 1.3
		if x > W - 0.5:
			break
		C.boite(x - 0.4, 1.0, D - 0.04, x + 0.4, 2.2, D - 0.02, miroir, 1.0, F_AV)
		C.boite(x - 0.45, 0.85, D - 0.3, x + 0.45, 0.88, D - 0.05, "blanc250", 1.0, TOUT)
		for j in range(3):
			C.cyl(x - 0.3 + j * 0.12, 0.88, D - 0.15, 0.025, 0.025, 0.12 + 0.04 * j, "prod%d_250" % (j * 3 + k), 8)
		# le fauteuil (sur son pied chromé, il pivote)
		C.cyl(x, 0.0, D - 1.6, 0.25, 0.25, 0.03, "chrome250", 16)
		C.cyl(x, 0.03, D - 1.6, 0.05, 0.05, 0.35, "chrome250", 8)
		C.k.box(C.L(x, 0.45, D - 1.6, 180.0), Vector3(0.56, 0.14, 0.52), cuir, 1.0)
		C.k.box(C.L(x, 0.82, D - 1.38, 180.0) * Transform3D(Basis(Vector3.RIGHT, 0.1), Vector3.ZERO), Vector3(0.52, 0.62, 0.1), cuir, 1.0)
		for s in [-1.0, 1.0]:
			C.k.box(C.L(x + s * 0.3, 0.63, D - 1.6, 180.0), Vector3(0.06, 0.06, 0.45), "chrome250", 1.0)
		C.k.col_box(C.L(x, 0.45, D - 1.6), Vector3(0.6, 0.9, 0.6))
		C.garde(x - 0.35, D - 1.95, x + 0.35, D - 1.25)
		_siege(plan, x, D - 1.62, 180.0, 0.52)
		if k == 0:
			plan["vendeur"] = [x + 0.55, D - 1.75, -90.0, "debout"]
			plan["fauteuil"] = [x, D - 1.62]
	# le banc d'attente près de la vitre, à droite ; l'accueil
	if W - 1.6 > C.xr:
		C.boite(W - 1.6, 0.42, 0.55, W - 0.2, 0.47, 0.95, "chene250", 1.0, TOUT)
		C.boite(W - 1.55, 0.0, 0.6, W - 0.25, 0.42, 0.9, "blanc250", 1.0, TOUT & ~F_B)
		C.bloc(W - 1.6, 0.0, 0.55, W - 0.2, 0.47, 0.95)
		_siege(plan, W - 1.2, 0.75, 180.0, 0.47)
		_siege(plan, W - 0.6, 0.75, 180.0, 0.47)
	plan["caisse"] = []
	plan["poste"] = "coiffeur"
	Mb.affiche(C, 0.03, 1.7, minf(2.6, D - 2.0), 90.0, 0.55, 0.75, Rect2(1430, 1024, 300, 420))


# =================================================================== la poissonnerie

static func _poissonnerie(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	var g: int = int(C.graine * 1000.0)
	# l'étal en pente, sur la glace pilée, d'un bout à l'autre (on passe à droite)
	var x0: float = 0.3
	var x1: float = W - 0.95
	var z0: float = 2.0
	var z1: float = 2.9
	if z1 > D - 1.4:
		z0 = D - 2.6
		z1 = D - 1.7
	C.boite(x0, 0.0, z0, x1, 0.82, z1, "inox250", 1.0, TOUT & ~F_B)
	var glace: String = Mb.mc(C, "glace_pilee250", Color(0.86, 0.92, 0.96), 0.35)
	C.k.box(C.L((x0 + x1) * 0.5, 0.9, (z0 + z1) * 0.5) * Transform3D(Basis(Vector3.RIGHT, 0.22), Vector3.ZERO), Vector3(x1 - x0, 0.08, z1 - z0), glace, 1.0)
	C.bloc(x0, 0.0, z0, x1, 1.0, z1)
	var r := RandomNumberGenerator.new()
	r.seed = g
	_etal_poissons(C, x0, z0, x1, z1, r)
	# derrière : la balance, la planche à découper, la porte de la chambre froide
	C.boite(0.3, 0.0, D - 0.6, W - 0.3, 0.9, D - 0.05, "inox250", 1.0, TOUT & ~F_B)
	C.bloc(0.3, 0.0, D - 0.6, W - 0.3, 0.9, D - 0.05)
	C.boite(0.6, 0.9, D - 0.5, 1.2, 0.94, D - 0.15, "blanc250", 1.0, TOUT & ~F_B)
	Mb.caisse(C, W - 0.8, 0.9, D - 0.35, 0.0)
	if W > 3.0:
		C.boite(W * 0.5 - 0.45, 0.0, D - 0.04, W * 0.5 + 0.45, 2.1, D - 0.02, "inox250", 1.0, F_AV)
	plan["vendeur"] = [(x0 + x1) * 0.5, z1 + 0.45, 0.0, "comptoir"]
	plan["caisse"] = [(x0 + x1) * 0.5 + 0.3, z0 - 0.5, 180.0]
	Mb.affiche(C, W * 0.5, 2.45, D - 0.03, 0.0, minf(1.6, W - 1.0), 0.42, Rect2(1024, 1600, 1000, 160))


## L'étal sur la glace pilée : une espèce par case (une ardoise par case), les poissons en rangs serrés, la
## tête vers les clients ; des pavés de saumon, un tas de crevettes, des citrons et du persil entre les cases.
## La glace descend vers les clients (0,22 rad) : sa surface est à 0,939 + 0,218 × (z − le milieu).
static func _etal_poissons(C, x0: float, z0: float, x1: float, z1: float, r: RandomNumberGenerator) -> void:
	var zm: float = (z0 + z1) * 0.5
	var pente := Transform3D(Basis(Vector3.RIGHT, 0.22), Vector3.ZERO)
	# [nom, longueur, hauteur, épaisseur, dos, ventre, nageoires, petit]
	var esp: Array = [
		["dorade", 0.3, 0.12, 0.05, Color(0.42, 0.47, 0.52), Color(0.8, 0.81, 0.82), Color(0.35, 0.38, 0.42), false],
		["maquereau", 0.32, 0.07, 0.045, Color(0.1, 0.28, 0.3), Color(0.86, 0.88, 0.88), Color(0.2, 0.25, 0.27), false],
		["sardine", 0.17, 0.045, 0.028, Color(0.16, 0.28, 0.42), Color(0.84, 0.86, 0.9), Color(0.3, 0.35, 0.42), true],
		["rouget", 0.22, 0.065, 0.04, Color(0.78, 0.28, 0.22), Color(0.96, 0.72, 0.6), Color(0.85, 0.45, 0.35), false],
		["bar", 0.4, 0.1, 0.055, Color(0.32, 0.36, 0.38), Color(0.88, 0.89, 0.9), Color(0.3, 0.32, 0.34), false],
		["saumon"], ["crevettes"]]
	var ordre: Array = range(esp.size())
	for i in range(ordre.size() - 1, 0, -1):
		var j: int = r.randi_range(0, i)
		var t: int = ordre[i]
		ordre[i] = ordre[j]
		ordre[j] = t
	var citron: String = Mb.mc(C, "citron250", Color(0.98, 0.86, 0.2), 0.45)
	var persil: String = Mb.mc(C, "persil250", Color(0.16, 0.42, 0.12), 0.7)
	var ns: int = maxi(1, int((x1 - x0) / 0.6))
	for s in range(ns):
		var sx0: float = x0 + s * 0.6 + 0.03
		var sx1: float = x0 + (s + 1) * 0.6 - 0.03
		var e: Array = esp[ordre[s % ordre.size()]]
		# l'ardoise de la case, piquée dans la glace, à la craie (affiches : 140 × 110 chacune, dans l'ordre d'esp)
		var ya: float = 0.939 + 0.218 * (z0 + 0.012 - zm)
		Mb.affiche(C, (sx0 + sx1) * 0.5, ya + 0.045, z0 + 0.012, 0.0, 0.15, 0.118, Rect2(1024 + int(ordre[s % ordre.size()]) * 142, 1784, 140, 110))
		C.boite((sx0 + sx1) * 0.5 - 0.075, ya - 0.015, z0 + 0.014, (sx0 + sx1) * 0.5 + 0.075, ya + 0.104, z0 + 0.022, Mb.mc(C, "cadre_ardoise250", Color(0.46, 0.34, 0.2), 0.7), 1.0, TOUT & ~F_B & ~F_AV)
		match str(e[0]):
			"saumon":
				var chair: String = Mb.mc(C, "saumon_chair250", Color(0.95, 0.5, 0.32), 0.45)
				var gras: String = Mb.mc(C, "saumon_gras250", Color(1.0, 0.86, 0.76), 0.5)
				var zz: float = z0 + 0.12
				while zz < z1 - 0.1:
					var xx: float = sx0 + 0.06
					while xx < sx1 - 0.05:
						var ys: float = 0.939 + 0.218 * (zz - zm) + 0.016
						var xf: Transform3D = C.L(xx, ys, zz, r.randf_range(-5.0, 5.0)) * pente
						C.k.box(xf, Vector3(0.095, 0.032, 0.125), chair, 1.0)
						for b in [-0.03, 0.01, 0.045]:
							C.k.box(xf * Transform3D(Basis(), Vector3(0, 0.0165, b)), Vector3(0.093, 0.002, 0.005), gras, 1.0, 4)
						xx += 0.11
					zz += 0.145
			"crevettes":
				var rose: String = Mb.mc(C, "crevette250", Color(0.96, 0.52, 0.42), 0.4)
				for n in range(26):
					var cx: float = r.randf_range(sx0 + 0.04, sx1 - 0.04)
					var cz: float = r.randf_range(z0 + 0.08, z1 - 0.1)
					var a0: float = r.randf_range(0.0, TAU)
					var ys2: float = 0.939 + 0.218 * (cz - zm) + 0.008 + 0.012 * float(n % 3)
					for q in range(4):
						var aq: float = a0 + float(q) * 0.75
						var rq: float = [0.011, 0.0095, 0.008, 0.006][q]
						Mb.sphere(C, cx + cos(aq) * 0.022, ys2 + rq * 0.6, cz + sin(aq) * 0.022, rq, rose, 6, 0.8)
			_:
				var lg: float = float(e[1])
				var ht: float = float(e[2])
				var ep: float = float(e[3])
				var nom: String = str(e[0])
				var dos: String = Mb.mc(C, "pdos_%s250" % nom, e[4], 0.32, 0.3)
				var ventre: String = Mb.mc(C, "pventre_%s250" % nom, e[5], 0.22, 0.5)
				var nag: String = Mb.mc(C, "pnag_%s250" % nom, e[6], 0.5, 0.1)
				var rangs: int = clampi(int((z1 - z0 - 0.08 - lg) / (lg * 0.88)) + 1, 1, 4)
				for rg in range(rangs):
					var zc: float = z0 + 0.06 + lg * 0.5 + rg * lg * 0.88
					var xx2: float = sx0 + ht * 0.6 + (ht * 0.5 if rg % 2 == 1 else 0.0)
					while xx2 < sx1 - ht * 0.55:
						var l2: float = lg * r.randf_range(0.9, 1.08)
						var ys3: float = 0.939 + 0.218 * (zc - zm) + ep * 0.5 - 0.004 + rg * 0.004
						Mb.poisson(C, C.L(xx2, ys3, zc, r.randf_range(-6.0, 6.0)) * pente, l2, ht * l2 / lg, ep, dos, ventre, nag, bool(e[7]))
						xx2 += ht * 1.05
		# entre deux cases : une moitié de citron, un brin de persil
		if s < ns - 1 or (x1 - x0) - ns * 0.6 > 0.12:
			var xb: float = x0 + (s + 1) * 0.6
			for q2 in range(2):
				var zq: float = z0 + 0.2 + q2 * 0.4 + r.randf_range(-0.05, 0.05)
				var yq: float = 0.939 + 0.218 * (zq - zm)
				Mb.sphere(C, xb, yq + 0.012, zq, 0.032, citron, 7, 0.55)
				for p in range(3):
					Mb.sphere(C, xb + r.randf_range(-0.03, 0.03), yq + 0.03 + 0.008 * p, zq + 0.04 + r.randf_range(-0.02, 0.02), 0.016, persil, 5)


# =================================================================== le cybercafé

static func _cybercafe(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	var g: int = int(C.graine * 1000.0)
	var k: int = 0
	for zl in [1.6, 3.4]:
		if zl + 0.7 > D - 0.4:
			continue
		var xa: float = 0.3
		var xb: float = W - 0.3
		C.boite(xa, 0.73, zl, xb, 0.76, zl + 0.7, "anthracite250", 1.0, TOUT)
		for xp in [xa + 0.05, xb - 0.05]:
			C.boite(xp - 0.025, 0.0, zl + 0.1, xp + 0.025, 0.73, zl + 0.6, "anthracite250", 1.0, TOUT)
		C.bloc(xa, 0.0, zl, xb, 0.76, zl + 0.7)
		# les cloisons, les écrans, les claviers ; et une chaise devant chaque poste
		var np: int = int((xb - xa) / 0.9)
		for i in range(np):
			var xc: float = xa + (i + 0.5) * (xb - xa) / np
			C.boite(xc - 0.3, 0.76, zl + 0.5, xc + 0.3, 1.14, zl + 0.53, "noir250", 1.0, TOUT)
			var ec: String = Mb.lueur(C, "ecran_cyber%d_250" % ((i + k + g) % 4), [Color(0.35, 0.55, 1.0), Color(0.4, 0.95, 0.6), Color(0.95, 0.5, 0.9), Color(0.95, 0.85, 0.5)][(i + k + g) % 4], 1.2)
			C.boite(xc - 0.28, 0.78, zl + 0.495, xc + 0.28, 1.12, zl + 0.5, ec, 1.0, F_AV)
			C.boite(xc - 0.2, 0.76, zl + 0.15, xc + 0.2, 0.775, zl + 0.3, "noir250", 1.0, TOUT & ~F_B)
			if i < np - 1:
				C.boite(xc + (xb - xa) / np * 0.5 - 0.01, 0.76, zl, xc + (xb - xa) / np * 0.5 + 0.01, 1.2, zl + 0.7, "verre250", 1.0, F_D | F_G)
			if zl > 2.0 or xc > C.xr:
				var hs: float = Mb.chaise(C, xc, zl - 0.35, 180.0, "noir250", "tissu250")
				_siege(plan, xc, zl - 0.35, 180.0, hs, Vector3(xc, 0.76, zl + 0.2), false)
			k += 1
	plan["caisse"] = []
	plan["poste"] = "cyber"
	# l'accueil, près de la vitre à droite, et le distributeur de boissons
	if W - 1.5 > C.xr:
		Mb.comptoir(C, W - 1.5, 0.55, W - 0.25, 1.0, 1.0, "noir250", "anthracite250")
		Mb.caisse(C, W - 0.6, 1.0, 0.8, 180.0)
		plan["vendeur"] = [W - 0.85, 1.3, 180.0, "comptoir"]
	else:
		plan["vendeur"] = [W * 0.5, D - 0.5, 0.0, "debout"]
	if D > 4.8:
		C.boite(0.05, 0.0, D - 0.85, 0.8, 1.85, D - 0.1, "prod4_250", 1.0, TOUT & ~F_B)
		C.boite(0.12, 0.9, D - 0.86, 0.73, 1.7, D - 0.85, Mb.lueur(C, "distrib250", Color(0.85, 0.95, 1.0), 1.0), 1.0, F_AV)
		C.bloc(0.05, 0.0, D - 0.85, 0.8, 1.85, D - 0.1)


# =================================================================== les bijoux, l'horlogerie

static func _bijoux(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	var g: int = int(C.graine * 1000.0)
	var vit: String = Mb.verre(C, "verre_bijoux250", Color(0.9, 0.95, 1.0), 0.1)
	var velours: String = Mb.mc(C, "velours250", Color(0.12, 0.08, 0.1), 0.95)
	var or_: String = "laiton250"
	# les vitrines des deux côtés (la porte est au milieu), puis le comptoir du fond
	var p0: float = C.px - C.pw * 0.5 - 0.45
	var p1: float = C.px + C.pw * 0.5 + 0.45
	var cases: Array = []
	if p0 - 0.3 > 0.6:
		cases.append([0.3, p0])
	if W - 0.3 - p1 > 0.6:
		cases.append([p1, W - 0.3])
	for e in cases:
		var x0: float = e[0]
		var x1: float = e[1]
		C.boite(x0, 0.0, 1.7, x1, 0.9, 2.25, "noir250", 1.0, TOUT & ~F_B)
		C.boite(x0, 0.9, 1.7, x1, 0.93, 2.25, velours, 1.0, F_H)
		C.boite(x0, 0.93, 1.7, x1, 1.22, 2.25, vit, 1.0, TOUT)
		C.bloc(x0, 0.0, 1.7, x1, 1.22, 2.25)
		_bijoux_dans(C, x0 + 0.1, x1 - 0.1, 0.93, 1.97, g)
		(plan["flane"] as Array).append([(x0 + x1) * 0.5, 1.25, 180.0, "debout"])
	Mb.comptoir(C, W * 0.3, D - 1.55, W * 0.7, D - 1.0, 0.98, "noir250", "marbre_noir250")
	C.boite(W * 0.3 + 0.1, 0.98, D - 1.5, W * 0.7 - 0.1, 1.2, D - 1.05, vit, 1.0, TOUT)
	_bijoux_dans(C, W * 0.3 + 0.15, W * 0.7 - 0.15, 0.98, D - 1.27, g + 7)
	plan["vendeur"] = [W * 0.5, D - 0.65, 0.0, "comptoir"]
	plan["caisse"] = [W * 0.5, D - 1.45 - 0.5, 180.0]
	# les horloges au mur (elles marquent l'heure : boutiques_gens_v250 fait tourner leurs aiguilles)
	var nh: int = clampi(int((W - 0.8) / 0.6), 1, 7)
	for i in range(nh):
		var xh: float = 0.4 + (i + 0.5) * (W - 0.8) / nh
		var yh: float = 1.9 + 0.35 * float(i % 2)
		var rh: float = 0.14 + 0.05 * float(i % 3)
		C.k.cyl(C.L(xh, yh, D - 0.03) * Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3.ZERO), rh, rh, 0.03, or_, 20)
		C.k.cyl(C.L(xh, yh, D - 0.06) * Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3.ZERO), rh * 0.88, rh * 0.88, 0.005, "blanc250", 20)
		C.anims.append([C.P(xh, yh, D - 0.07), "horloge", rh * 0.8])
	Mb.suspension(C, W * 0.5, 1.6, 2.4, 0.18, Mb.lueur(C, "globe250", Color(1.0, 0.85, 0.62), 1.6))


## Ce qu'il y a sous le verre : des bagues, des montres, des colliers de perles, des pierres de jade
static func _bijoux_dans(C, x0: float, x1: float, y: float, z: float, graine: int) -> void:
	var gemme: Array = [Mb.lueur(C, "gemme_v250", Color(0.2, 0.9, 0.45), 0.5), Mb.lueur(C, "gemme_r250", Color(0.95, 0.15, 0.25), 0.5), Mb.lueur(C, "gemme_b250", Color(0.2, 0.4, 0.98), 0.5)]
	var perle: String = Mb.mc(C, "perle250", Color(0.96, 0.95, 0.92), 0.15, 0.2)
	var x: float = x0 + 0.08
	var i: int = graine
	while x < x1 - 0.06:
		match i % 4:
			0:
				C.k.ring(C.L(x, y + 0.03, z) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO), 0.016, 0.022, 0.006, "laiton250", 14)
				Mb.sphere(C, x, y + 0.055, z, 0.009, gemme[i % 3], 5)
			1:
				C.k.cyl(C.L(x, y, z), 0.03, 0.03, 0.012, "laiton250", 16)
				C.k.cyl(C.L(x, y + 0.012, z), 0.025, 0.025, 0.002, "blanc250", 16)
			2:
				for p in range(10):
					var a: float = TAU * p / 10.0
					Mb.sphere(C, x + cos(a) * 0.05, y + 0.008, z + sin(a) * 0.035, 0.008, perle, 5)
			_:
				Mb.sphere(C, x, y + 0.02, z, 0.02, gemme[0], 6, 0.7)
		x += 0.13
		i += 1


# =================================================================== à louer (et fermée)

static func _a_louer(C, plan: Dictionary) -> void:
	var W: float = C.W
	var D: float = C.D
	# un local vide : les bâches, l'escabeau, les pots de peinture, les tréteaux et les plans
	var bache: String = Mb.mc(C, "bache250", Color(0.85, 0.85, 0.82), 0.95)
	C.boite(0.4, 0.0, D - 1.6, W * 0.6, 0.02, D - 0.4, bache, 1.0, F_H)
	# V285 : l'escabeau contre le mur (au milieu, dans les petits locaux, l'habitant était planté dedans)
	var xe: float = W - 0.5
	for s in [-1.0, 1.0]:
		C.k.box(C.L(xe + s * 0.2, 0.85, D - 1.15) * Transform3D(Basis(Vector3.RIGHT, s * 0.18), Vector3.ZERO), Vector3(0.45, 1.75, 0.04), "alu250", 1.0)
	C.bloc(xe - 0.3, 0.0, D - 1.6, xe + 0.3, 1.8, D - 0.7)
	for j in range(3):
		C.cyl(0.6 + j * 0.3, 0.0, D - 0.55, 0.11, 0.11, 0.2, "blanc250", 12)
		C.cyl(0.6 + j * 0.3, 0.2, D - 0.55, 0.115, 0.115, 0.012, ["prod4_250", "prod2_250", "blanc250"][j], 12)
	if W > 3.4 and D > 3.6:
		Mb.table_carree(C, maxf(C.xr + 0.6, W * 0.35), 2.2, 1.4, 0.7, 0.85, "chene250", "alu250")
		C.boite(maxf(C.xr + 0.6, W * 0.35) - 0.5, 0.85, 2.0, maxf(C.xr + 0.6, W * 0.35) + 0.3, 0.852, 2.45, "blanc250", 1.0, F_H)
		plan["vendeur"] = [minf(maxf(C.xr + 0.6, W * 0.35), W - 1.3), 2.85, 180.0, "debout"]
	else:
		plan["vendeur"] = [maxf(0.55, minf(W * 0.35, W - 1.3)), D - 1.2, 0.0, "debout"]
	plan["caisse"] = []
	# une ampoule nue au plafond
	Mb.suspension(C, W * 0.5, D * 0.5, 2.6, 0.05, Mb.lueur(C, "ampoule250", Color(1.0, 0.92, 0.75), 3.0))
