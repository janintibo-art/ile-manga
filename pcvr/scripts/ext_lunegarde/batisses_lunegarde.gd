extends RefCounted
## Extension « Lunegarde » : les bâtisses de la ville (une par parcelle). Huit sortes, et chacune tirée au
## hasard (une graine par parcelle : toujours la même ville) dans ses couleurs, ses étages, ses détails :
##  - colombage : un rez-de-chaussée de moellons, un ou deux étages à pans de bois en encorbellement, un
##    toit pentu de tuiles ou d'ardoise, une cheminée ;
##  - haute : une maison étroite de quatre étages, un toit en pointe, un balcon de fer, un tube de néon
##    qui court du haut en bas ;
##  - tour : une tour ronde de pierre, son toit en poivrière, un anneau de néon ;
##  - pierre : une maison de pierre à toit-terrasse crénelé, un jardin et des panneaux solaires dessus ;
##  - conteneur : des conteneurs de fer empilés de travers (le quartier des Néons) ;
##  - echoppe : une boutique à colombages, sa vitrine, son auvent rayé, son enseigne au néon ;
##  - atelier : une grande halle de moellons au toit de fer, sa porte roulante, sa cheminée qui luit ;
##  - taverne : une grande maison à colombages, ses tonneaux, sa terrasse, ses lampions.
## Partout, ce qui fait Lunegarde : des climatiseurs, des antennes, des paraboles, des tuyaux, des affiches,
## des écrans, des jardinières, des volets de bois et des filets de néon.
## batir(ile, lot) bâtit la parcelle dans les maillages de l'île et rend le point de la porte (dehors, au pied
## de la façade) ; il note dans lot["haut_cable"] un coin de toit où accrocher les câbles.

const Kit = preload("res://scripts/ext_lunegarde/kit_lunegarde.gd")

const ENDUITS := [Color(0.93, 0.88, 0.78), Color(0.9, 0.78, 0.6), Color(0.78, 0.84, 0.88), Color(0.9, 0.76, 0.76), Color(0.78, 0.84, 0.72),
	Color(0.84, 0.82, 0.9), Color(0.95, 0.92, 0.86), Color(0.86, 0.7, 0.56)]
const BOIS := [Color(0.36, 0.24, 0.16), Color(0.28, 0.2, 0.15), Color(0.45, 0.3, 0.18), Color(0.22, 0.2, 0.22)]
const TOITS := [Color(0.62, 0.36, 0.28), Color(0.5, 0.3, 0.25), Color(0.72, 0.45, 0.32)]
const ARDOISES := [Color(0.42, 0.45, 0.55), Color(0.36, 0.38, 0.46), Color(0.5, 0.48, 0.58)]
const NEONS := [Color(0.2, 0.9, 1.0), Color(1.0, 0.25, 0.7), Color(1.0, 0.75, 0.2), Color(0.45, 1.0, 0.4), Color(0.65, 0.35, 1.0), Color(1.0, 0.3, 0.25)]
const CONTENEURS := [Color(0.75, 0.25, 0.2), Color(0.2, 0.42, 0.7), Color(0.3, 0.55, 0.32), Color(0.85, 0.62, 0.15), Color(0.5, 0.5, 0.52), Color(0.6, 0.3, 0.55)]
const VITRE := [Color(1.0, 0.78, 0.45), Color(0.6, 0.85, 1.0), Color(1.0, 0.6, 0.8)]


static func batir(ile, lot: Dictionary) -> Vector3:
	var r := RandomNumberGenerator.new()
	r.seed = int(lot.get("seed", 1))
	var face: Vector3 = lot["face"]
	face.y = 0.0
	face = face.normalized()
	var d: float = float(lot["d"])
	var pied: Vector3 = (lot["pos"] as Vector3) + face * d * 0.5
	var T: Transform3D = Kit.repere(pied, face)
	var g: String = str(lot.get("genre", "colombage"))
	match g:
		"haute":
			return _haute(ile, lot, T, r)
		"tour":
			return _tour(ile, lot, T, r)
		"pierre":
			return _pierre(ile, lot, T, r)
		"conteneur":
			return _conteneur(ile, lot, T, r)
		"echoppe":
			return _colombage(ile, lot, T, r, true, false)
		"taverne":
			return _colombage(ile, lot, T, r, true, true)
		"atelier":
			return _atelier(ile, lot, T, r)
	return _colombage(ile, lot, T, r, false, false)


# =================================================================== les petits outils (repère du bâtiment)

## Une boîte dans le repère « T » (x le long de la façade, y en haut, z vers la rue ; 0 au pied de la façade).
static func _b(ile, cle: String, T: Transform3D, c: Vector3, t: Vector3, col: Color) -> void:
	Kit.boite(ile.outil(cle), T * c, t, T.basis, col)


static func _tube(ile, cle: String, T: Transform3D, a: Vector3, b: Vector3, r: float, col: Color, n: int = 6) -> void:
	Kit.tube(ile.outil(cle), T * a, T * b, r, r, col, n)


## Une collision : une boîte du repère.
static func _col(ile, T: Transform3D, c: Vector3, t: Vector3) -> void:
	var f: Vector3 = T.basis.z
	ile.collision_boite(T * c, t, atan2(f.x, f.z))


## Une fenêtre sur le plan z = z0 (le nu du mur) : la vitre, le cadre, l'appui ; des volets ouverts, une
## jardinière ou des barreaux (au rez-de-chaussée).
static func _fen(ile, T: Transform3D, r: RandomNumberGenerator, x: float, y: float, l: float, h: float, z0: float, cadre: String, col_cadre: Color,
		volets: Color, quoi: String = "") -> void:
	_b(ile, "vitre", T, Vector3(x, y, z0 + 0.02), Vector3(l, h, 0.05), VITRE[r.randi() % VITRE.size()])
	var e: float = 0.12
	_b(ile, cadre, T, Vector3(x, y + h * 0.5 + e * 0.5, z0 + 0.05), Vector3(l + e * 2.0, e, 0.12), col_cadre)
	_b(ile, cadre, T, Vector3(x, y - h * 0.5 - e * 0.5, z0 + 0.09), Vector3(l + e * 2.4, e, 0.2), col_cadre)
	for s in [-1.0, 1.0]:
		_b(ile, cadre, T, Vector3(x + s * (l * 0.5 + e * 0.5), y, z0 + 0.05), Vector3(e, h, 0.12), col_cadre)
	# un meneau et une traverse (en croix), et (v3) les petits-bois : des carreaux
	_b(ile, cadre, T, Vector3(x, y, z0 + 0.05), Vector3(0.05, h, 0.05), col_cadre)
	_b(ile, cadre, T, Vector3(x, y + h * 0.18, z0 + 0.05), Vector3(l, 0.05, 0.05), col_cadre)
	for py in [-0.2, 0.38]:
		_b(ile, cadre, T, Vector3(x, y + h * py, z0 + 0.05), Vector3(l, 0.022, 0.03), col_cadre)
	for px in [-0.25, 0.25]:
		_b(ile, cadre, T, Vector3(x + l * px, y, z0 + 0.05), Vector3(0.022, h, 0.03), col_cadre)
	# (v3) un reflet clair en biais sur le haut des vitres
	_b(ile, "metal", T, Vector3(x - l * 0.12, y + h * 0.3, z0 + 0.047), Vector3(l * 0.18, h * 0.22, 0.004), Color(0.8, 0.86, 0.92))
	# (v3) dedans, les rideaux tirés de chaque côté, leurs embrasses
	var rid: Color = [Color(0.62, 0.16, 0.2), Color(0.85, 0.78, 0.6), Color(0.25, 0.3, 0.55), Color(0.4, 0.22, 0.45), Color(0.3, 0.45, 0.32)][posmod(int(absf(x) * 7.0 + y * 13.0 + absf(T.origin.x) * 3.0), 5)]   # (sans tirer au sort : la ville reste la même)
	for s3 in [-1.0, 1.0]:
		_b(ile, "tissu", T, Vector3(x + s3 * l * 0.36, y + h * 0.02, z0 + 0.052), Vector3(l * 0.22, h * 0.96, 0.012), rid)
		_b(ile, "tissu", T, Vector3(x + s3 * l * 0.33, y - h * 0.12, z0 + 0.06), Vector3(l * 0.16, 0.035, 0.012), rid.darkened(0.35))
	# (v3) le linteau et sa clef ; l'appui sur deux consoles
	_b(ile, cadre, T, Vector3(x, y + h * 0.5 + e + 0.07, z0 + 0.07), Vector3(l + e * 3.2, 0.14, 0.16), col_cadre.darkened(0.12))
	_b(ile, cadre, T, Vector3(x, y + h * 0.5 + e + 0.07, z0 + 0.1), Vector3(0.16, 0.22, 0.18), col_cadre.lightened(0.08))
	for s4 in [-1.0, 1.0]:
		_b(ile, cadre, T, Vector3(x + s4 * (l * 0.5 + e * 0.4), y - h * 0.5 - e - 0.08, z0 + 0.1), Vector3(0.1, 0.16, 0.14), col_cadre.darkened(0.12))
	if volets.a > 0.0:
		for s2 in [-1.0, 1.0]:
			var xv: float = x + s2 * (l * 0.5 + e + l * 0.25)
			_b(ile, "bois", T, Vector3(xv, y, z0 + 0.06), Vector3(l * 0.48, h, 0.05), volets)
			# (v3) les planches, les barres et l'écharpe en Z, les pentures
			for pk in [-1.0, 1.0]:
				_b(ile, "bois", T, Vector3(xv + pk * l * 0.08, y, z0 + 0.087), Vector3(0.012, h * 0.98, 0.006), volets.darkened(0.4))
			for by in [-0.32, 0.32]:
				_b(ile, "bois", T, Vector3(xv, y + h * by, z0 + 0.092), Vector3(l * 0.44, 0.07, 0.02), volets.darkened(0.12))
			var Tz: Transform3D = T * Transform3D(Basis(Vector3(0, 0, 1), s2 * atan2(h * 0.64, l * 0.44)), Vector3(xv, y, z0 + 0.092))
			_b(ile, "bois", Tz, Vector3.ZERO, Vector3(sqrt(pow(h * 0.64, 2.0) + pow(l * 0.44, 2.0)) * 0.95, 0.06, 0.02), volets.darkened(0.12))
			for by2 in [-0.32, 0.32]:
				_b(ile, "metal", T, Vector3(xv - s2 * l * 0.12, y + h * by2, z0 + 0.105), Vector3(l * 0.22, 0.03, 0.01), Color(0.12, 0.12, 0.13))
	match quoi:
		"jardiniere":
			_b(ile, "bois", T, Vector3(x, y - h * 0.5 - 0.22, z0 + 0.22), Vector3(l + 0.1, 0.25, 0.3), Color(0.4, 0.26, 0.16))
			_b(ile, "herbe", T, Vector3(x, y - h * 0.5 - 0.06, z0 + 0.22), Vector3(l, 0.12, 0.24), Color(0.5, 0.62, 0.4))
			for k in range(3):
				Kit.boule(ile.outil("tissu"), T * Vector3(x - l * 0.3 + k * l * 0.3, y - h * 0.5 + 0.04, z0 + 0.22), Vector3.ONE * 0.09,
					[Color(0.9, 0.2, 0.3), Color(1.0, 0.8, 0.2), Color(0.7, 0.3, 0.9)][(k + r.randi()) % 3], 6)
		"barreaux":
			for k2 in range(5):
				_b(ile, "metal", T, Vector3(x - l * 0.4 + k2 * l * 0.2, y, z0 + 0.12), Vector3(0.035, h, 0.035), Color(0.2, 0.2, 0.22))
		"neon":
			_b(ile, "neon", T, Vector3(x, y - h * 0.5 - 0.2, z0 + 0.2), Vector3(l + 0.24, 0.04, 0.04), NEONS[r.randi() % NEONS.size()])


## Une porte de bois sur le plan z = z0, son linteau, sa marche, un filet de néon au-dessus ; rend son pied.
static func _porte(ile, T: Transform3D, r: RandomNumberGenerator, x: float, l: float, h: float, z0: float, cadre: String, col_cadre: Color, col: Color) -> Vector3:
	_b(ile, "bois", T, Vector3(x, h * 0.5, z0 + 0.04), Vector3(l, h, 0.08), col)
	# des planches et deux pentures de fer
	for k in range(3):
		_b(ile, "metal", T, Vector3(x - l * 0.15, h * (0.25 + k * 0.25), z0 + 0.1), Vector3(l * 0.6, 0.06, 0.03), Color(0.15, 0.15, 0.16))
	_b(ile, "metal", T, Vector3(x + l * 0.35, h * 0.5, z0 + 0.12), Vector3(0.06, 0.06, 0.08), Color(0.8, 0.7, 0.3))
	_b(ile, cadre, T, Vector3(x, h + 0.12, z0 + 0.08), Vector3(l + 0.5, 0.24, 0.18), col_cadre)
	for s in [-1.0, 1.0]:
		_b(ile, cadre, T, Vector3(x + s * (l * 0.5 + 0.1), h * 0.5, z0 + 0.06), Vector3(0.2, h, 0.14), col_cadre)
	_b(ile, "pierre", T, Vector3(x, 0.06, z0 + 0.35), Vector3(l + 0.6, 0.12, 0.6), Color(0.6, 0.58, 0.6))
	_b(ile, "neon", T, Vector3(x, h + 0.3, z0 + 0.2), Vector3(l * 0.9, 0.04, 0.04), NEONS[r.randi() % NEONS.size()])
	# une petite lanterne de fer à côté (son tube de néon)
	var xl: float = x + l * 0.5 + 0.45
	_b(ile, "metal", T, Vector3(xl, h - 0.1, z0 + 0.2), Vector3(0.05, 0.05, 0.35), Color(0.12, 0.12, 0.13))
	_b(ile, "metal", T, Vector3(xl, h - 0.35, z0 + 0.35), Vector3(0.2, 0.32, 0.2), Color(0.12, 0.12, 0.13))
	_b(ile, "neon", T, Vector3(xl, h - 0.36, z0 + 0.35), Vector3(0.12, 0.22, 0.12), Color(1.0, 0.7, 0.35))
	return T * Vector3(x, 0.0, z0 + 0.75)


## Ce qui fait Lunegarde sur les murs et les toits : un climatiseur, des tuyaux, une parabole, une antenne,
## une affiche, un écran. « h » : le haut des murs ; « toit » : là où l'on peut poser sur le toit.
static func _cyber(ile, T: Transform3D, r: RandomNumberGenerator, w: float, d: float, h: float, toit: Vector3) -> void:
	var cote: float = -1.0 if r.randf() < 0.5 else 1.0
	var xm: float = cote * w * 0.5
	# le climatiseur, sur le flanc
	if r.randf() < 0.75:
		var y: float = r.randf_range(3.6, maxf(3.8, h - 1.2))
		var z: float = -r.randf_range(1.2, maxf(1.4, d - 1.2))
		_b(ile, "metal", T, Vector3(xm + cote * 0.32, y, z), Vector3(0.6, 0.55, 0.9), Color(0.7, 0.72, 0.74))
		Kit.cylindre(ile.outil("sombre"), T * Vector3(xm + cote * 0.63, y - 0.22, z), 0.22, 0.0, 0.44, Color(0.15, 0.15, 0.16), 10)
		_tube(ile, "rouille", T, Vector3(xm + cote * 0.1, y - 0.3, z + 0.3), Vector3(xm + cote * 0.1, 0.1, z + 0.3), 0.04, Color(0.5, 0.4, 0.35))
	# un gros tuyau qui court le long du mur, du sol au toit, et un filet de néon à côté
	if r.randf() < 0.6:
		var z2: float = -d + 0.4
		_tube(ile, "rouille", T, Vector3(xm + cote * 0.15, 0.0, z2), Vector3(xm + cote * 0.15, h + 0.3, z2), 0.1, Color(0.55, 0.5, 0.48))
		for k in range(int(h / 2.0)):
			_b(ile, "metal", T, Vector3(xm + cote * 0.15, 1.0 + k * 2.0, z2), Vector3(0.28, 0.08, 0.28), Color(0.3, 0.3, 0.32))
		_b(ile, "neon", T, Vector3(xm + cote * 0.04, h * 0.5, z2 + 0.4), Vector3(0.05, h - 0.6, 0.05), NEONS[r.randi() % NEONS.size()])
	# sur le toit : une antenne, une parabole
	if r.randf() < 0.7:
		var p: Vector3 = toit + Vector3(r.randf_range(-w * 0.25, w * 0.25), 0.0, 0.0)
		_tube(ile, "metal", T, p, p + Vector3(0, 3.2, 0), 0.04, Color(0.4, 0.4, 0.42), 5)
		for k2 in range(3):
			_tube(ile, "metal", T, p + Vector3(-0.5 + k2 * 0.1, 2.0 + k2 * 0.4, 0), p + Vector3(0.5 - k2 * 0.1, 2.0 + k2 * 0.4, 0), 0.02, Color(0.4, 0.4, 0.42), 4)
		Kit.boule(ile.outil("neon"), T * (p + Vector3(0, 3.25, 0)), Vector3.ONE * 0.09, Color(1.0, 0.2, 0.2), 6)
	if r.randf() < 0.5:
		var p2: Vector3 = toit + Vector3(-cote * w * 0.25, 0.0, -0.5)
		_tube(ile, "metal", T, p2, p2 + Vector3(0, 0.8, 0), 0.05, Color(0.5, 0.5, 0.52), 5)
		var c2: Vector3 = T * (p2 + Vector3(0, 1.1, 0.1))
		var n2: Vector3 = (T.basis * Vector3(0.3, 0.6, 1.0)).normalized()
		var b2 := Basis(n2.cross(Vector3.UP).normalized(), n2, n2.cross(n2.cross(Vector3.UP)).normalized() * -1.0)
		Kit.boite(ile.outil("lisse"), c2, Vector3(0.9, 0.06, 0.9), b2, Color(0.85, 0.86, 0.88))
		Kit.boite(ile.outil("lisse"), c2 + n2 * 0.25, Vector3(0.08, 0.5, 0.08), b2, Color(0.3, 0.3, 0.32))
	# une affiche ou un écran, en bas d'un flanc
	var tour_x: Vector3 = T.basis.x * cote
	var pf: Vector3 = T * Vector3(xm + cote * 0.03, 1.7, -d * 0.5)
	if r.randf() < 0.45:
		ile.affiche(pf, tour_x, r.randi() % 4, 1.4)
	elif r.randf() < 0.35:
		ile.ecran(pf + Vector3(0, 1.2, 0), tour_x, 1.8, 1.05)


## Un filet de néon sous l'avant-toit, le long de la façade.
static func _filet(ile, T: Transform3D, r: RandomNumberGenerator, w: float, y: float, z: float) -> void:
	if r.randf() < 0.55:
		_b(ile, "neon", T, Vector3(0, y, z), Vector3(w, 0.05, 0.05), NEONS[r.randi() % NEONS.size()])


# =================================================================== à colombages (et les échoppes, la taverne)

static func _colombage(ile, lot: Dictionary, T: Transform3D, r: RandomNumberGenerator, boutique: bool, taverne: bool) -> Vector3:
	var w: float = float(lot["w"]) - r.randf_range(0.3, 1.4)
	var d: float = float(lot["d"]) - r.randf_range(0.2, 1.0)
	if taverne:
		w = float(lot["w"])
		d = float(lot["d"])
	var etages: int = 1 + (1 if r.randf() < 0.55 else 0)
	if taverne:
		etages = 2
	var h0: float = 3.3
	var he: float = 2.8
	var enduit: Color = ENDUITS[r.randi() % ENDUITS.size()]
	var bois: Color = BOIS[r.randi() % BOIS.size()]
	var ardoise: bool = r.randf() < 0.45
	var toit_col: Color = ARDOISES[r.randi() % ARDOISES.size()] if ardoise else TOITS[r.randi() % TOITS.size()]
	var volets: Color = [Color(0.25, 0.4, 0.3), Color(0.5, 0.2, 0.2), Color(0.25, 0.3, 0.5), Color(0, 0, 0, 0)][r.randi() % 4]
	# le rez-de-chaussée de moellons
	_b(ile, "moellons", T, Vector3(0, h0 * 0.5, -d * 0.5), Vector3(w, h0, d), Color(0.82, 0.8, 0.78))
	_col(ile, T, Vector3(0, (h0 + he * etages) * 0.5, -d * 0.5), Vector3(w, h0 + he * etages, d))
	var porte_x: float = 0.0 if boutique else (-w * 0.28 if r.randf() < 0.5 else w * 0.28)
	if taverne:
		porte_x = -w * 0.22
	var porte: Vector3 = _porte(ile, T, r, porte_x, 1.25 if not taverne else 1.6, 2.3, 0.0, "pierre", Color(0.66, 0.63, 0.62), bois.lightened(0.1))
	if boutique:
		# la vitrine (de part et d'autre de la porte), l'auvent rayé, l'enseigne
		for s in [-1.0, 1.0]:
			var xv: float = porte_x + s * (w * 0.27 + 0.2)
			if taverne and s < 0.0:
				continue
			_b(ile, "vitre", T, Vector3(xv, 1.55, 0.03), Vector3(w * 0.3, 1.9, 0.05), Color(1.0, 0.85, 0.55))
			_b(ile, "bois", T, Vector3(xv, 0.5, 0.1), Vector3(w * 0.32, 0.2, 0.22), bois)
			_b(ile, "bois", T, Vector3(xv, 2.6, 0.08), Vector3(w * 0.33, 0.14, 0.16), bois)
		var cols: Array = [[Color(0.75, 0.15, 0.2), Color(0.95, 0.9, 0.82)], [Color(0.15, 0.35, 0.6), Color(0.92, 0.9, 0.85)],
			[Color(0.2, 0.45, 0.25), Color(0.95, 0.85, 0.5)], [Color(0.4, 0.15, 0.5), Color(0.2, 0.9, 0.9)]][r.randi() % 4]
		var nb: int = int(w / 0.55)
		for k in range(nb):
			var xa: float = -w * 0.5 + (k + 0.5) * w / nb
			var a0: Vector3 = T * Vector3(xa, 3.0, 0.0)
			var a1: Vector3 = T * Vector3(xa, 2.55, 1.5)
			var cent: Vector3 = (a0 + a1) * 0.5
			var dirv: Vector3 = (a1 - a0).normalized()
			var bs := Basis(T.basis.x, dirv.cross(T.basis.x).normalized() * -1.0, dirv)
			Kit.boite(ile.outil("tissu"), cent, Vector3(w / nb, 0.04, (a1 - a0).length()), bs, cols[k % 2])
		_b(ile, "neon", T, Vector3(0, 2.52, 1.52), Vector3(w, 0.05, 0.05), cols[1] if taverne else NEONS[r.randi() % NEONS.size()])
		if lot.has("enseigne"):
			ile.enseigne(T * Vector3(0, h0 + 0.05, 0.08), T.basis.z, minf(w - 0.6, 6.0), str(lot["enseigne"]))
			# et l'enseigne qui pend à sa potence, de profil (pour qui vient de la rue)
			var xp: float = w * 0.5 - 0.2
			_b(ile, "metal", T, Vector3(xp, h0 + 0.9, 0.6), Vector3(0.06, 0.06, 1.2), Color(0.1, 0.1, 0.12))
			_b(ile, "neon", T, Vector3(xp, h0 + 0.5, 1.0), Vector3(0.06, 0.7, 0.7), NEONS[r.randi() % NEONS.size()])
			_b(ile, "sombre", T, Vector3(xp, h0 + 0.5, 1.0), Vector3(0.1, 0.62, 0.62), Color(0.1, 0.1, 0.12))
		ile.lampe(T * Vector3(0, 2.6, 1.6), Color(1.0, 0.75, 0.5), 7.0, 0.8)
	else:
		for s2 in [-1.0, 1.0]:
			var xf: float = -porte_x * 0.9 if s2 > 0.0 else -porte_x * 0.9 + (1.0 if porte_x < 0.0 else -1.0) * w * 0.5
			if absf(xf - porte_x) < 1.6 or absf(xf) > w * 0.5 - 0.7:
				continue
			_fen(ile, T, r, xf, 1.7, 1.0, 1.1, 0.0, "pierre", Color(0.66, 0.63, 0.62), Color(0, 0, 0, 0), "barreaux" if r.randf() < 0.4 else "")
	# les étages en encorbellement : chaque étage avance de 0,4 m sur la rue
	var y: float = h0
	var avance: float = 0.0
	for e in range(etages):
		avance += 0.4
		var dd: float = d + avance
		var zc: float = -d + dd * 0.5
		_b(ile, "enduit", T, Vector3(0, y + he * 0.5, zc), Vector3(w, he, dd), enduit)
		# les poutres d'encorbellement (les abouts sous l'étage)
		for k in range(int(w / 1.1) + 1):
			_b(ile, "bois", T, Vector3(-w * 0.5 + 0.1 + k * (w - 0.2) / int(w / 1.1), y - 0.08, avance - 0.25), Vector3(0.16, 0.18, 0.5), bois)
		# les pans de bois : sablières, poteaux, croix de Saint-André entre les fenêtres
		var zf: float = avance + 0.02
		_b(ile, "bois", T, Vector3(0, y + 0.1, zf), Vector3(w + 0.04, 0.2, 0.08), bois)
		_b(ile, "bois", T, Vector3(0, y + he - 0.1, zf), Vector3(w + 0.04, 0.2, 0.08), bois)
		var nf: int = maxi(1, int((w - 0.6) / 2.4))
		var pas: float = w / nf
		for k2 in range(nf + 1):
			_b(ile, "bois", T, Vector3(-w * 0.5 + k2 * pas, y + he * 0.5, zf), Vector3(0.18, he, 0.08), bois)
		for k3 in range(nf):
			var xc: float = -w * 0.5 + (k3 + 0.5) * pas
			if r.randf() < 0.82 or nf == 1:
				_fen(ile, T, r, xc, y + he * 0.52, minf(1.05, pas * 0.45), 1.15, zf + 0.02, "bois", bois, volets, ["", "jardiniere", "neon"][r.randi() % 3])
			else:
				# une croix de bois à la place de la fenêtre
				var a: Vector3 = Vector3(xc - pas * 0.4, y + 0.2, zf + 0.02)
				var b: Vector3 = Vector3(xc + pas * 0.4, y + he - 0.2, zf + 0.02)
				_tube(ile, "bois", T, a, b, 0.07, bois, 4)
				_tube(ile, "bois", T, Vector3(a.x, b.y, a.z), Vector3(b.x, a.y, b.z), 0.07, bois, 4)
		# sur les flancs, une fenêtre par étage et un poteau d'angle
		for s3 in [-1.0, 1.0]:
			if r.randf() < 0.7:
				var Ts: Transform3D = Kit.repere(T * Vector3(s3 * w * 0.5, 0, -d * 0.5 + avance * 0.5), T.basis.x * s3)
				_fen(ile, Ts, r, r.randf_range(-0.8, 0.8), y + he * 0.52, 0.9, 1.05, 0.0, "bois", bois, Color(0, 0, 0, 0))
		y += he
	_filet(ile, T, r, w, y - 0.05, avance + 0.1)
	# le toit : faîtage le long de la façade, pentu ; les pignons dans la matière des étages
	var tt := Transform3D(T.basis, T * Vector3(0, y, -d + (d + avance) * 0.5))
	var haut: float = (d + avance) * (0.62 if ardoise else 0.5)
	Kit.toit_deux_pans(ile.outil("ardoise" if ardoise else "tuiles"), ile.outil("enduit"), tt, w, d + avance, haut, 0.45, toit_col, enduit)
	# une lucarne en façade (un petit toit, une fenêtre)
	if w > 7.5 and r.randf() < 0.6:
		var zl: float = avance - (d + avance) * 0.22
		_b(ile, "enduit", T, Vector3(0, y + 0.75, zl), Vector3(1.4, 1.5, 1.2), enduit)
		_fen(ile, T, r, 0.0, y + 0.8, 0.7, 0.8, zl + 0.6, "bois", bois, Color(0, 0, 0, 0))
		var tl := Transform3D(Basis(T.basis.z, Vector3.UP, -T.basis.x), T * Vector3(0, y + 1.5, zl))
		Kit.toit_deux_pans(ile.outil("ardoise" if ardoise else "tuiles"), ile.outil("enduit"), tl, 1.4, 1.4, 0.6, 0.15, toit_col, enduit)
	# la cheminée
	var xc2: float = (w * 0.5 - 0.8) * (-1.0 if r.randf() < 0.5 else 1.0)
	_b(ile, "pierre", T, Vector3(xc2, y + haut * 0.7, -d * 0.5), Vector3(0.7, haut * 1.4 + 0.6, 0.7), Color(0.6, 0.56, 0.55))
	_b(ile, "rouille", T, Vector3(xc2, y + haut * 1.4 + 0.35, -d * 0.5), Vector3(0.85, 0.12, 0.85), Color(0.45, 0.35, 0.3))
	if taverne:
		# les tonneaux, la terrasse (deux tables rondes, leurs tabourets), les lampions sous l'auvent
		for k4 in range(3):
			var pb: Vector3 = T * Vector3(-w * 0.5 + 0.5, 0.0, 0.5 + k4 * 0.75)
			Kit.cylindre(ile.outil("bois"), pb, 0.32, 0.0, 0.9, Color(0.45, 0.3, 0.18), 10)
			Kit.disque(ile.outil("bois"), pb + Vector3(0, 0.9, 0), 0.32, Color(0.4, 0.27, 0.16), 10)
			Kit.anneau(ile.outil("metal"), pb + Vector3(0, 0.2, 0), 0.32, 0.34, Color(0.2, 0.2, 0.2), 10)
			Kit.cylindre(ile.outil("metal"), pb, 0.335, 0.18, 0.24, Color(0.2, 0.2, 0.2), 10)
			Kit.cylindre(ile.outil("metal"), pb, 0.335, 0.66, 0.72, Color(0.2, 0.2, 0.2), 10)
		for k5 in range(2):
			var pt: Vector3 = T * Vector3(w * 0.12 + k5 * 2.4, 0.0, 2.6)
			Kit.cylindre(ile.outil("metal"), pt, 0.06, 0.0, 0.75, Color(0.15, 0.15, 0.16), 6)
			Kit.cylindre(ile.outil("bois"), pt, 0.5, 0.72, 0.78, Color(0.5, 0.34, 0.2), 14)
			Kit.disque(ile.outil("bois"), pt + Vector3(0, 0.78, 0), 0.5, Color(0.5, 0.34, 0.2), 14)
			ile.collision_cylindre(pt, 0.5, 0.78)
			for k6 in range(3):
				var a6: float = TAU * k6 / 3.0 + 0.4
				var ps: Vector3 = pt + Vector3(cos(a6), 0, sin(a6)) * 0.85
				Kit.cylindre(ile.outil("bois"), ps, 0.2, 0.0, 0.45, Color(0.4, 0.27, 0.16), 8)
				Kit.disque(ile.outil("bois"), ps + Vector3(0, 0.45, 0), 0.2, Color(0.42, 0.28, 0.17), 8)
		lot["terrasse"] = [T * Vector3(w * 0.12, 0, 2.6), T * Vector3(w * 0.12 + 2.4, 0, 2.6)]
		for k7 in range(7):
			Kit.boule(ile.outil("neon"), T * Vector3(-w * 0.5 + 0.6 + k7 * (w - 1.2) / 6.0, 2.35, 1.45), Vector3.ONE * 0.12, [Color(1.0, 0.3, 0.5), Color(0.3, 0.9, 1.0), Color(1.0, 0.8, 0.25)][k7 % 3], 6)
		ile.banniere(T * Vector3(w * 0.5 - 0.9, y - 0.3, avance + 0.05), T.basis.z, 1.0)
	_cyber(ile, T, r, w, d, y, Vector3(0, y + haut * 0.4, -d * 0.5 - (d + avance) * 0.12))
	lot["haut_cable"] = T * Vector3((w * 0.5 - 0.2) * (-1.0 if r.randf() < 0.5 else 1.0), y - 0.2, avance + 0.2)
	lot["hauteur"] = y + haut
	return porte


# =================================================================== la maison haute et étroite

static func _haute(ile, lot: Dictionary, T: Transform3D, r: RandomNumberGenerator) -> Vector3:
	var w: float = minf(float(lot["w"]) - 1.0, r.randf_range(5.6, 7.0))
	var d: float = float(lot["d"]) - r.randf_range(0.5, 1.5)
	var etages: int = 3 + (1 if r.randf() < 0.6 else 0)
	var h0: float = 3.2
	var he: float = 2.9
	var enduit: Color = ENDUITS[r.randi() % ENDUITS.size()].darkened(r.randf_range(0.0, 0.15))
	var bois: Color = BOIS[r.randi() % BOIS.size()]
	var neon: Color = NEONS[r.randi() % NEONS.size()]
	var H: float = h0 + he * etages
	_b(ile, "pierre", T, Vector3(0, h0 * 0.5, -d * 0.5), Vector3(w, h0, d), Color(0.7, 0.68, 0.7))
	_b(ile, "enduit", T, Vector3(0, h0 + he * etages * 0.5, -d * 0.5), Vector3(w, he * etages, d), enduit)
	_col(ile, T, Vector3(0, H * 0.5, -d * 0.5), Vector3(w, H, d))
	# les bandeaux de pierre entre les étages, une corniche
	for e in range(etages + 1):
		_b(ile, "pierre", T, Vector3(0, h0 + e * he, -d * 0.5), Vector3(w + 0.16, 0.16, d + 0.16), Color(0.72, 0.7, 0.7))
	var porte: Vector3 = _porte(ile, T, r, -w * 0.22, 1.2, 2.3, 0.0, "pierre", Color(0.66, 0.63, 0.62), bois)
	_fen(ile, T, r, w * 0.24, 1.7, 1.0, 1.2, 0.0, "pierre", Color(0.66, 0.63, 0.62), Color(0, 0, 0, 0), "barreaux")
	var balcon: int = 1 + r.randi() % etages
	for e2 in range(etages):
		var y: float = h0 + e2 * he + he * 0.52
		var nf: int = 2
		for k in range(nf):
			var xf: float = -w * 0.25 + k * w * 0.5
			_fen(ile, T, r, xf, y, 1.0, 1.4, 0.0, "pierre", Color(0.7, 0.68, 0.68), Color(0, 0, 0, 0) if e2 % 2 == 1 else bois.lightened(0.2), "jardiniere" if r.randf() < 0.3 else "")
		if e2 + 1 == balcon:
			# un balcon de fer forgé, sa porte-fenêtre
			var yb: float = h0 + e2 * he
			_b(ile, "metal", T, Vector3(0, yb + 0.06, 0.55), Vector3(w * 0.7, 0.1, 1.1), Color(0.18, 0.18, 0.2))
			_b(ile, "metal", T, Vector3(0, yb + 1.0, 1.08), Vector3(w * 0.7, 0.05, 0.05), Color(0.18, 0.18, 0.2))
			for k2 in range(int(w * 0.7 / 0.18)):
				_b(ile, "metal", T, Vector3(-w * 0.35 + k2 * 0.18, yb + 0.5, 1.08), Vector3(0.025, 0.95, 0.025), Color(0.18, 0.18, 0.2))
			_b(ile, "neon", T, Vector3(0, yb + 0.02, 1.1), Vector3(w * 0.7, 0.04, 0.04), neon)
		# les flancs
		for s in [-1.0, 1.0]:
			if r.randf() < 0.6:
				var Ts: Transform3D = Kit.repere(T * Vector3(s * w * 0.5, 0, -d * 0.5), T.basis.x * s)
				_fen(ile, Ts, r, r.randf_range(-1.0, 1.0), y, 0.8, 1.2, 0.0, "pierre", Color(0.7, 0.68, 0.68), Color(0, 0, 0, 0))
	# le tube de néon qui court sur l'angle, du bas en haut
	var sx: float = -1.0 if r.randf() < 0.5 else 1.0
	_b(ile, "neon", T, Vector3(sx * (w * 0.5 + 0.06), H * 0.5 + 0.5, 0.06), Vector3(0.07, H - 1.2, 0.07), neon)
	# le toit en pointe d'ardoise, son épi
	var tt := Transform3D(T.basis, T * Vector3(0, H, -d * 0.5))
	var hp: float = maxf(w, d) * 0.85
	Kit.pyramide(ile.outil("ardoise"), tt, w, d, hp, 0.35, ARDOISES[r.randi() % ARDOISES.size()])
	_tube(ile, "metal", T, Vector3(0, H + hp - 0.2, -d * 0.5), Vector3(0, H + hp + 1.4, -d * 0.5), 0.04, Color(0.25, 0.25, 0.28), 5)
	Kit.boule(ile.outil("neon"), T * Vector3(0, H + hp + 1.45, -d * 0.5), Vector3.ONE * 0.12, neon, 6)
	_cyber(ile, T, r, w, d, H, Vector3(0, H + 0.1, -d * 0.5))
	lot["haut_cable"] = T * Vector3(sx * (w * 0.5 - 0.2), H - 0.3, 0.2)
	lot["hauteur"] = H + hp
	return porte


# =================================================================== la tour ronde

static func _tour(ile, lot: Dictionary, T: Transform3D, r: RandomNumberGenerator) -> Vector3:
	var R: float = minf(float(lot["w"]), float(lot["d"])) * r.randf_range(0.36, 0.42)
	var H: float = r.randf_range(9.5, 12.5)
	var c: Vector3 = T * Vector3(0, 0, -R - 0.05)
	var neon: Color = NEONS[r.randi() % NEONS.size()]
	var pierre: Color = Color(0.72, 0.7, 0.72).darkened(r.randf_range(0.0, 0.15))
	Kit.cylindre(ile.outil("pierre"), c, R, 0.0, H, pierre, 24)
	Kit.cylindre(ile.outil("pierre"), c, R + 0.18, H - 0.35, H, pierre.lightened(0.05), 24)
	Kit.anneau(ile.outil("pierre"), c + Vector3(0, H - 0.35, 0), R, R + 0.18, pierre, 24)
	ile.collision_cylindre(c, R, H)
	# le toit en poivrière, son épi, une girouette en croissant de lune
	var hc: float = R * 2.0
	Kit.cone(ile.outil("ardoise"), c + Vector3(0, H, 0), R + 0.55, hc, ARDOISES[r.randi() % ARDOISES.size()], 24)
	Kit.anneau(ile.outil("ardoise"), c + Vector3(0, H, 0), R, R + 0.55, ARDOISES[0].darkened(0.3), 24)
	_tube(ile, "metal", Transform3D.IDENTITY, c + Vector3(0, H + hc - 0.2, 0), c + Vector3(0, H + hc + 1.5, 0), 0.04, Color(0.25, 0.25, 0.28), 5)
	Kit.boite(ile.outil("neon"), c + Vector3(0, H + hc + 1.2, 0), Vector3(0.5, 0.06, 0.06), T.basis, Color(1.0, 0.85, 0.3))
	# deux anneaux de néon
	Kit.cylindre(ile.outil("neon"), c, R + 0.03, 3.3, 3.38, neon, 24)
	Kit.cylindre(ile.outil("neon"), c, R + 0.21, H - 0.42, H - 0.36, neon, 24)
	# les fenêtres (des meurtrières qui ont grandi), tout autour, à chaque étage ; pas au-dessus de la porte
	var etages: int = int((H - 1.5) / 3.0)
	for e in range(etages):
		var y: float = 1.8 + e * 3.0
		for k in range(5):
			var a: float = TAU * (k + 0.5 * (e % 2)) / 5.0 + 0.3
			var dv := Vector3(cos(a), 0, sin(a))
			if e == 0 and dv.dot(T.basis.z) > 0.6:
				continue
			var Tf: Transform3D = Kit.repere(c + dv * R, dv)
			_fen(ile, Tf, r, 0.0, y, 0.6, 1.3, -0.05, "pierre", pierre.lightened(0.08), Color(0, 0, 0, 0))
	var porte: Vector3 = _porte(ile, T, r, 0.0, 1.2, 2.3, -0.12, "pierre", pierre.lightened(0.05), BOIS[r.randi() % BOIS.size()])
	# un appentis de bois sur un flanc (le bûcher), une échelle
	var s: float = -1.0 if r.randf() < 0.5 else 1.0
	var pa: Vector3 = Vector3(s * (R + 0.6), 0, -R * 0.6)
	_b(ile, "bois", T, pa + Vector3(0, 0.9, 0), Vector3(1.4, 1.8, 2.0), BOIS[0].lightened(0.1))
	_b(ile, "tuiles", T, pa + Vector3(0, 1.88, 0), Vector3(1.6, 0.12, 2.2), TOITS[0])
	for k2 in range(4):
		Kit.cylindre(ile.outil("bois"), T * (pa + Vector3(s * 0.2, 0.15 + k2 * 0.3, 0.98)), 0.14, -0.02, 0.0, Color(0.6, 0.45, 0.3), 8)
	_cyber(ile, T, r, R * 2.0, R * 2.0, H, Vector3(0, H, -R))
	lot["haut_cable"] = c + T.basis.z * (R + 0.15) + T.basis.x * (R * 0.7 * s) + Vector3(0, H - 0.6, 0)
	lot["hauteur"] = H + hc
	return porte


# =================================================================== la maison de pierre à toit-terrasse

static func _pierre(ile, lot: Dictionary, T: Transform3D, r: RandomNumberGenerator) -> Vector3:
	var w: float = float(lot["w"]) - r.randf_range(0.4, 1.4)
	var d: float = float(lot["d"]) - r.randf_range(0.3, 1.2)
	var etages: int = 2 + (1 if r.randf() < 0.3 else 0)
	var he: float = 3.1
	var H: float = he * etages
	var pierre: Color = Color(0.78, 0.74, 0.68).lerp(Color(0.62, 0.62, 0.68), r.randf())
	var bois: Color = BOIS[r.randi() % BOIS.size()]
	_b(ile, "pierre", T, Vector3(0, H * 0.5, -d * 0.5), Vector3(w, H, d), pierre)
	_col(ile, T, Vector3(0, H * 0.5 + 0.5, -d * 0.5), Vector3(w, H + 1.0, d))
	# le parapet crénelé, le dessus (une terrasse de dalles)
	Kit.boite(ile.outil("dalles"), T * Vector3(0, H + 0.02, -d * 0.5), Vector3(w - 0.2, 0.05, d - 0.2), T.basis, Color(0.7, 0.68, 0.66))
	var coins: Array = [Vector3(-w * 0.5, H, 0), Vector3(w * 0.5, H, 0), Vector3(w * 0.5, H, -d), Vector3(-w * 0.5, H, -d)]
	for i in range(4):
		var a: Vector3 = coins[i] + (Vector3(0, 0, -d * 0.5) - coins[i]).normalized() * 0.0
		var b: Vector3 = coins[(i + 1) % 4]
		var mi: Vector3 = (a + b) * 0.5
		var dl: Vector3 = b - a
		var t := Vector3(dl.length() + 0.3, 0.5, 0.3) if absf(dl.x) > 0.1 else Vector3(0.3, 0.5, dl.length() + 0.3)
		_b(ile, "pierre", T, mi + Vector3(0, 0.25, 0), t, pierre.lightened(0.04))
		Kit.creneaux(ile.outil("pierre"), T * (a + Vector3(0, 0.5, 0)), T * (b + Vector3(0, 0.5, 0)), 0.3, pierre.lightened(0.04), 0.5, 0.45)
	# une arche en façade (la porte), les fenêtres cintrées (on fait simple : hautes, encadrées)
	var porte: Vector3 = _porte(ile, T, r, 0.0, 1.35, 2.5, 0.0, "pierre", pierre.darkened(0.12), bois)
	for e in range(etages):
		for k in range(3):
			var xf: float = -w * 0.33 + k * w * 0.33
			if e == 0 and k == 1:
				continue
			_fen(ile, T, r, xf, e * he + 1.75, 0.8, 1.5, 0.0, "pierre", pierre.darkened(0.12), Color(0, 0, 0, 0), "neon" if e > 0 and r.randf() < 0.3 else "")
		# des bandeaux
		_b(ile, "pierre", T, Vector3(0, e * he, -d * 0.5), Vector3(w + 0.12, 0.14, d + 0.12), pierre.darkened(0.1))
	for s in [-1.0, 1.0]:
		var Ts: Transform3D = Kit.repere(T * Vector3(s * w * 0.5, 0, -d * 0.5), T.basis.x * s)
		for e2 in range(etages):
			if r.randf() < 0.6:
				_fen(ile, Ts, r, r.randf_range(-1.2, 1.2), e2 * he + 1.75, 0.7, 1.3, 0.0, "pierre", pierre.darkened(0.12), Color(0, 0, 0, 0))
	# sur la terrasse : un carré de potager, des panneaux solaires ou un parasol
	if r.randf() < 0.6:
		_b(ile, "bois", T, Vector3(-w * 0.2, H + 0.2, -d * 0.5), Vector3(w * 0.35, 0.35, d * 0.5), Color(0.4, 0.26, 0.16))
		_b(ile, "herbe", T, Vector3(-w * 0.2, H + 0.38, -d * 0.5), Vector3(w * 0.33, 0.05, d * 0.48), Color(0.4, 0.58, 0.32))
		for k2 in range(6):
			Kit.boule(ile.outil("herbe"), T * Vector3(-w * 0.2 - w * 0.12 + (k2 % 3) * w * 0.12, H + 0.55, -d * 0.5 - 0.6 + (k2 / 3) * 1.2), Vector3(0.25, 0.3, 0.25), Color(0.3, 0.55, 0.25), 6)
	if r.randf() < 0.6:
		for k3 in range(3):
			var c3: Vector3 = T * Vector3(w * 0.25, H + 0.6, -d * 0.25 - k3 * 1.2)
			var bs := Basis(T.basis.x, Vector3.UP, T.basis.z) * Basis(Vector3.RIGHT, deg_to_rad(-28.0))
			Kit.boite(ile.outil("lisse"), c3, Vector3(1.8, 0.05, 1.0), bs, Color(0.12, 0.16, 0.3))
			Kit.boite(ile.outil("neon"), c3 + bs * Vector3(0, 0.03, 0), Vector3(1.7, 0.01, 0.02), bs, Color(0.3, 0.6, 1.0))
			_tube(ile, "metal", Transform3D.IDENTITY, c3, c3 - Vector3(0, 0.6, 0), 0.03, Color(0.4, 0.4, 0.42), 4)
	else:
		var pp: Vector3 = T * Vector3(w * 0.22, H, -d * 0.5)
		Kit.cylindre(ile.outil("metal"), pp, 0.04, 0.0, 2.2, Color(0.3, 0.3, 0.3), 6)
		Kit.cone(ile.outil("tissu"), pp + Vector3(0, 1.9, 0), 1.4, 0.5, [Color(0.9, 0.3, 0.3), Color(0.2, 0.6, 0.8), Color(0.95, 0.75, 0.2)][r.randi() % 3], 12)
	if r.randf() < 0.5:
		ile.banniere(T * Vector3(-w * 0.32, H - 0.6, 0.04), T.basis.z, 0.9)
	_cyber(ile, T, r, w, d, H, Vector3(0, H + 0.05, -d * 0.7))
	lot["haut_cable"] = T * Vector3((w * 0.5 - 0.2) * (-1.0 if r.randf() < 0.5 else 1.0), H + 0.4, -0.1)
	lot["hauteur"] = H + 0.5
	return porte


# =================================================================== les conteneurs empilés

static func _boite_conteneur(ile, T: Transform3D, r: RandomNumberGenerator, c: Vector3, le_long_x: bool, col: Color) -> void:
	var t: Vector3 = Vector3(6.1, 2.6, 2.45) if le_long_x else Vector3(2.45, 2.6, 6.1)
	_b(ile, "rouille", T, c, t, col)
	_col(ile, T, c, t)
	# les nervures (la tôle ondulée), les coins renforcés
	var long: float = t.x if le_long_x else t.z
	var n: int = int(long / 0.5)
	for k in range(n):
		var u: float = -long * 0.5 + (k + 0.5) * long / n
		for s in [-1.0, 1.0]:
			var p: Vector3 = c + (Vector3(u, 0, s * (t.z * 0.5 + 0.02)) if le_long_x else Vector3(s * (t.x * 0.5 + 0.02), 0, u))
			_b(ile, "rouille", T, p, Vector3(0.12, 2.4, 0.04) if le_long_x else Vector3(0.04, 2.4, 0.12), col.darkened(0.12))
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_b(ile, "metal", T, c + Vector3(sx * (t.x * 0.5 - 0.08), 0, sz * (t.z * 0.5 - 0.08)), Vector3(0.18, 2.62, 0.18), Color(0.3, 0.3, 0.32))
	# un filet de néon sur l'arête du haut
	if r.randf() < 0.7:
		var nc: Color = NEONS[r.randi() % NEONS.size()]
		if le_long_x:
			_b(ile, "neon", T, c + Vector3(0, 1.32, t.z * 0.5 + 0.03), Vector3(t.x, 0.05, 0.05), nc)
		else:
			_b(ile, "neon", T, c + Vector3(t.x * 0.5 + 0.03, 1.32, 0), Vector3(0.05, 0.05, t.z), nc)


static func _conteneur(ile, lot: Dictionary, T: Transform3D, r: RandomNumberGenerator) -> Vector3:
	var c1: Color = CONTENEURS[r.randi() % CONTENEURS.size()]
	var c2: Color = CONTENEURS[r.randi() % CONTENEURS.size()]
	var c3: Color = CONTENEURS[r.randi() % CONTENEURS.size()]
	var dx: float = r.randf_range(-0.8, 0.8)
	_boite_conteneur(ile, T, r, Vector3(dx, 1.3, -1.3), true, c1)
	_boite_conteneur(ile, T, r, Vector3(dx + r.randf_range(-0.6, 0.6), 1.3, -3.9), true, c2)
	_boite_conteneur(ile, T, r, Vector3(dx + r.randf_range(-1.6, 1.6), 3.9, -2.6), false, c3)
	var H: float = 5.2
	if r.randf() < 0.55:
		_boite_conteneur(ile, T, r, Vector3(dx + r.randf_range(-0.5, 0.5), 6.5, -2.2), true, CONTENEURS[r.randi() % CONTENEURS.size()])
		H = 7.8
	# la porte (au bout du premier : on y a percé une porte de bois), une grande baie vitrée, des néons
	var porte: Vector3 = _porte(ile, T, r, dx - 1.6, 1.1, 2.2, 0.0, "metal", Color(0.25, 0.25, 0.27), Color(0.3, 0.32, 0.35))
	_b(ile, "vitre", T, Vector3(dx + 1.2, 1.45, 0.0), Vector3(2.6, 1.3, 0.05), VITRE[r.randi() % VITRE.size()])
	_b(ile, "metal", T, Vector3(dx + 1.2, 0.75, 0.05), Vector3(2.8, 0.1, 0.12), Color(0.2, 0.2, 0.22))
	# un escalier de fer sur le flanc, qui monte au conteneur du dessus, sa rambarde
	var s: float = -1.0 if r.randf() < 0.5 else 1.0
	for k in range(9):
		var y: float = 0.15 + k * 0.29
		_b(ile, "metal", T, Vector3(s * (3.6 + 0.0) , y, -0.2 - k * 0.3), Vector3(0.9, 0.06, 0.3), Color(0.25, 0.25, 0.27))
	_tube(ile, "metal", T, Vector3(s * 4.05, 1.0, 0.0), Vector3(s * 4.05, 3.6, -2.6), 0.03, Color(0.25, 0.25, 0.27), 4)
	# une enseigne-hologramme ou un écran, des câbles qui pendent, une parabole
	ile.ecran(T * Vector3(dx + r.randf_range(-1.6, 1.6), 3.9, 0.45 + 0.04), T.basis.z, 1.6, 0.9)
	_cyber(ile, T, r, 6.2, 5.2, H, Vector3(dx, H, -2.6))
	if r.randf() < 0.5:
		ile.affiche(T * Vector3(dx - 0.2, 1.4, 0.04), T.basis.z, r.randi() % 4, 1.0)
	lot["haut_cable"] = T * Vector3(dx + 2.9, H - 0.1, -0.3)
	lot["hauteur"] = H
	return porte


# =================================================================== l'atelier (la forge, l'atelier de prothèses, la location)

static func _atelier(ile, lot: Dictionary, T: Transform3D, r: RandomNumberGenerator) -> Vector3:
	var w: float = float(lot["w"]) - 0.2
	var d: float = float(lot["d"]) - 0.2
	var H: float = 5.4
	var bois: Color = BOIS[r.randi() % BOIS.size()]
	_b(ile, "moellons", T, Vector3(0, H * 0.5, -d * 0.5), Vector3(w, H, d), Color(0.78, 0.74, 0.7))
	_col(ile, T, Vector3(0, H * 0.5 + 1.0, -d * 0.5), Vector3(w, H + 2.0, d))
	# des contreforts, un toit de fer à deux pans (faîtage vers la rue : le pignon en façade)
	for s in [-1.0, 1.0]:
		_b(ile, "pierre", T, Vector3(s * (w * 0.5 + 0.15), H * 0.4, -0.3), Vector3(0.45, H * 0.8, 0.6), Color(0.65, 0.62, 0.6))
		_b(ile, "pierre", T, Vector3(s * (w * 0.5 + 0.15), H * 0.4, -d + 0.3), Vector3(0.45, H * 0.8, 0.6), Color(0.65, 0.62, 0.6))
	var tt := Transform3D(Basis(T.basis.z, Vector3.UP, -T.basis.x), T * Vector3(0, H, -d * 0.5))
	Kit.toit_deux_pans(ile.outil("metal"), ile.outil("moellons"), tt, d, w, w * 0.32, 0.4, Color(0.55, 0.58, 0.62), Color(0.78, 0.74, 0.7))
	# la grande porte roulante (une tôle à lames), la porte de service, un oculus au pignon
	var metier: String = str(lot.get("metier", ""))
	_b(ile, "rouille", T, Vector3(w * 0.12, 1.7, 0.03), Vector3(3.2, 3.4, 0.06), Color(0.55, 0.55, 0.58))
	for k in range(12):
		_b(ile, "metal", T, Vector3(w * 0.12, 0.15 + k * 0.28, 0.07), Vector3(3.2, 0.04, 0.03), Color(0.35, 0.35, 0.38))
	_b(ile, "neon", T, Vector3(w * 0.12, 3.5, 0.1), Vector3(3.4, 0.06, 0.06), Color(1.0, 0.75, 0.2))
	# (les rayures jaunes et noires de part et d'autre)
	for s2 in [-1.0, 1.0]:
		for k2 in range(6):
			_b(ile, "lisse", T, Vector3(w * 0.12 + s2 * 1.75, 0.3 + k2 * 0.55, 0.05), Vector3(0.18, 0.27, 0.04), Color(0.95, 0.8, 0.1) if k2 % 2 == 0 else Color(0.1, 0.1, 0.1))
	var porte: Vector3 = _porte(ile, T, r, -w * 0.32, 1.1, 2.2, 0.0, "pierre", Color(0.62, 0.6, 0.58), bois)
	var co: Vector3 = T * Vector3(0, H + w * 0.14, 0.04)
	var nn: Vector3 = T.basis.z
	for k3 in range(12):
		var a0: float = TAU * k3 / 12.0
		var a1: float = TAU * (k3 + 1) / 12.0
		var x0: Vector3 = T.basis.x * cos(a0) * 0.6 + Vector3.UP * sin(a0) * 0.6
		var x1: Vector3 = T.basis.x * cos(a1) * 0.6 + Vector3.UP * sin(a1) * 0.6
		Kit.tri(ile.outil("vitre"), co, co + x0, co + x1, Color(1.0, 0.7, 0.4))
		Kit.tri(ile.outil("vitre"), co, co + x1, co + x0, Color(1.0, 0.7, 0.4))
	ile.enseigne(T * Vector3(-w * 0.1, H - 0.55, 0.1), nn, minf(w - 1.0, 6.4), str(lot.get("enseigne", "ouvert")))
	# la cheminée de briques qui luit en haut (la forge) ou des tuyaux et un ventilateur (les autres)
	var cx: float = w * 0.5 - 0.9
	if metier == "forge":
		_b(ile, "moellons", T, Vector3(cx, H + 2.4, -d * 0.6), Vector3(1.1, 4.8 + w * 0.3, 1.1), Color(0.6, 0.38, 0.3))
		_b(ile, "neon", T, Vector3(cx, H + 4.9 + w * 0.15, -d * 0.6), Vector3(0.8, 0.08, 0.8), Color(1.0, 0.45, 0.1))
		ile.lampe(T * Vector3(w * 0.12, 3.0, 1.5), Color(1.0, 0.55, 0.25), 9.0, 1.0)
		# l'enclume, devant, et un seau
		_b(ile, "sombre", T, Vector3(w * 0.12 + 2.6, 0.35, 1.6), Vector3(0.4, 0.7, 0.5), Color(0.2, 0.18, 0.17))
		_b(ile, "metal", T, Vector3(w * 0.12 + 2.6, 0.78, 1.6), Vector3(0.9, 0.18, 0.35), Color(0.22, 0.22, 0.24))
		ile.collision_boite(T * Vector3(w * 0.12 + 2.6, 0.45, 1.6), Vector3(0.9, 0.9, 0.5), atan2(nn.x, nn.z))
	else:
		_tube(ile, "metal", T, Vector3(cx, H - 0.5, -d * 0.6), Vector3(cx, H + 3.5, -d * 0.6), 0.25, Color(0.6, 0.6, 0.62), 10)
		_tube(ile, "rouille", T, Vector3(cx - 1.4, H + 0.3, -d * 0.3), Vector3(cx - 1.4, H + 2.0, -d * 0.3), 0.16, Color(0.55, 0.45, 0.4), 8)
		ile.lampe(T * Vector3(w * 0.12, 3.0, 1.5), Color(0.5, 0.85, 1.0), 8.0, 0.8)
	if metier == "location":
		# le râtelier devant (les trottinettes et les skates s'y garent : engins_lunegarde le meuble)
		_b(ile, "metal", T, Vector3(w * 0.12, 0.45, 2.3), Vector3(4.2, 0.08, 0.08), Color(0.2, 0.2, 0.22))
		for k4 in range(6):
			_b(ile, "metal", T, Vector3(w * 0.12 - 2.0 + k4 * 0.8, 0.22, 2.3), Vector3(0.06, 0.45, 0.06), Color(0.2, 0.2, 0.22))
		lot["ratelier"] = [T * Vector3(w * 0.12, 0, 2.3), T.basis.x]
	_cyber(ile, T, r, w, d, H, Vector3(-w * 0.2, H + w * 0.1, -d * 0.5))
	lot["haut_cable"] = T * Vector3(-w * 0.5 + 0.3, H - 0.2, 0.2)
	lot["hauteur"] = H + w * 0.32
	return porte
