extends RefCounted
## V284 : le grand check-up : 176 objets du sac n'avaient aucun modèle (jetés, posés pour une quête ou tenus en
## main, on ne voyait que leur petit éclat). Les voici tous, par familles : boire, manger, clés, papiers,
## plumes et crocs, cristaux, mécanique, curiosités, Port-Boucan, Astralys.
## I : l'inventaire (_part, _cyl, _sphere, _box_mesh, _mat). L'origine est au sol ; les tailles sont vraies.

const T_BLANC := Color(0.95, 0.94, 0.9)
const BOIS := Color(0.45, 0.28, 0.15)
const LAITON := Color(0.86, 0.66, 0.3)
const OR := Color(1.0, 0.78, 0.32)
const FER := Color(0.16, 0.16, 0.18)
const ARGENT := Color(0.84, 0.86, 0.9)
const CUIVRE := Color(0.78, 0.45, 0.28)
const PARCHEMIN := Color(0.88, 0.77, 0.54)
const ENCRE := Color(0.2, 0.13, 0.09)
const CUIR := Color(0.36, 0.2, 0.11)
const VERT := Color(0.25, 0.5, 0.2)

## Boire : [récipient, sa couleur, la boisson, le dessus ("" / mousse / fumee / creme / menthe / paille / or / citron)]
const BOIRE := {
	"grog_bordee": ["chope", Color(0.62, 0.63, 0.65), Color(0.62, 0.32, 0.08), "citron"],
	"cidre_carene": ["bolee", Color(0.72, 0.5, 0.34), Color(0.9, 0.66, 0.2), "mousse"],
	"rhum_murene": ["bouteille", Color(0.08, 0.1, 0.09), Color(0.1, 0.3, 0.32), ""],
	"rhum_balafre": ["bouteille", Color(0.3, 0.16, 0.06), Color(0.85, 0.75, 0.55), ""],
	"remontant_doc": ["flacon", Color(0.34, 0.17, 0.06), Color(0.92, 0.88, 0.78), ""],
	"huile_cornes": ["flacon", Color(0.85, 0.55, 0.15), Color(0.6, 0.12, 0.08), ""],
	"the_menthe": ["verre_the", Color(0.9, 0.95, 0.95), Color(0.75, 0.55, 0.15), "menthe"],
	"cafe_vapeur": ["tasse", CUIVRE, Color(0.13, 0.06, 0.03), "mousse"],
	"cafe_brasier": ["tasse", Color(0.12, 0.11, 0.12), Color(0.1, 0.04, 0.02), "braise"],
	"tisane_brume": ["bolee", Color(0.6, 0.68, 0.66), Color(0.62, 0.62, 0.25), "menthe"],
	"chocolat_chaud": ["tasse", Color(0.72, 0.16, 0.18), Color(0.3, 0.15, 0.07), "creme"],
	"chocolat_mineur": ["chope", Color(0.35, 0.4, 0.46), Color(0.32, 0.17, 0.08), "creme"],
	"chocolat_abysses": ["tasse", Color(0.12, 0.2, 0.4), Color(0.1, 0.05, 0.04), "mousse"],
	"cacao": ["bolee", Color(0.66, 0.3, 0.14), Color(0.34, 0.17, 0.08), "mousse"],
	"biere_heqet": ["bolee", Color(0.74, 0.55, 0.36), Color(0.78, 0.55, 0.25), "mousse"],
	"grog_soufre": ["chope", Color(0.2, 0.17, 0.17), Color(0.95, 0.75, 0.15), "braise"],
	"cidre_montjoie": ["chope", BOIS, Color(0.92, 0.7, 0.25), "mousse"],
	"limonade_boucan": ["verre", Color(0.9, 0.95, 0.95), Color(0.95, 0.9, 0.5), "citron"],
	"sirop_menthe": ["verre", Color(0.9, 0.95, 0.95), Color(0.15, 0.75, 0.35), "paille"],
	"limonade_gouffre": ["verre", Color(0.85, 0.95, 1.0), Color(0.85, 0.92, 0.7), "citron"],
	"limonade_bleue": ["verre", Color(0.85, 0.95, 1.0), Color(0.15, 0.45, 0.9), "citron"],
	"jus_pomme": ["verre", Color(0.9, 0.95, 0.95), Color(0.88, 0.66, 0.24), ""],
	"jus_soleil": ["verre", Color(0.95, 0.95, 0.9), Color(1.0, 0.56, 0.12), "paille"],
	"sirop_cascade": ["verre", Color(0.85, 0.95, 1.0), Color(0.55, 0.85, 0.85), "paille"],
	"lait_nuage": ["verre", Color(0.95, 0.97, 1.0), Color(0.98, 0.96, 0.9), "creme"],
	"the_stellaire": ["tasse", Color(0.86, 0.88, 0.98), Color(0.06, 0.08, 0.32), "or"],
	"the_sommets": ["tasse", T_BLANC, Color(0.85, 0.65, 0.25), "menthe"],
}

## Manger dans un bol : [le bol, la soupe, la couleur des morceaux, une deuxième couleur]
const BOLS := {
	"ragout_pirate": [Color(0.4, 0.26, 0.15), Color(0.5, 0.2, 0.08), Color(0.92, 0.75, 0.3), Color(0.55, 0.1, 0.08)],
	"bouillon_strates": [Color(0.55, 0.4, 0.28), Color(0.6, 0.4, 0.16), Color(0.5, 0.32, 0.2), Color(0.3, 0.5, 0.18)],
	"potee_gamelle": [Color(0.5, 0.52, 0.55), Color(0.62, 0.45, 0.2), Color(0.92, 0.82, 0.5), Color(0.5, 0.32, 0.2)],
	"soupe_salicorne": [Color(0.86, 0.9, 0.9), Color(0.5, 0.62, 0.3), Color(0.2, 0.45, 0.2), Color(0.95, 0.9, 0.75)],
	"lave_glacee": [Color(0.08, 0.07, 0.09), Color(0.75, 0.1, 0.08), Color(0.95, 0.3, 0.12), Color(0.6, 0.05, 0.12)],
}

## Pains, galettes, gâteaux : [forme, croûte, garniture]
const PAINS := {
	"pain_carotte": ["cake", Color(0.8, 0.45, 0.15), Color(0.95, 0.6, 0.2)],
	"pain_egypte": ["plat", Color(0.78, 0.58, 0.34), Color(0.6, 0.4, 0.2)],
	"pain_montjoie": ["miche", Color(0.72, 0.46, 0.2), Color(0.95, 0.9, 0.8)],
	"pain_chaudiere": ["miche", Color(0.6, 0.35, 0.15), Color(0.9, 0.82, 0.68)],
	"brioche_braise": ["miche", Color(0.9, 0.58, 0.18), Color(1.0, 0.78, 0.36)],
	"gateau_miel": ["miche", Color(0.82, 0.5, 0.14), Color(1.0, 0.66, 0.1)],
	"gateau_lune": ["plat", Color(0.82, 0.58, 0.28), Color(0.98, 0.9, 0.62)],
	"tourte_montjoie": ["tourte", Color(0.85, 0.6, 0.26), Color(0.6, 0.35, 0.14)],
	"galette_fougere": ["plat", Color(0.5, 0.52, 0.22), Color(0.25, 0.4, 0.14)],
	"galette_rouages": ["roue", Color(0.86, 0.6, 0.25), Color(0.6, 0.36, 0.14)],
	"biscuit_engrenage": ["roue", Color(0.9, 0.7, 0.4), Color(0.7, 0.45, 0.2)],
}

## Clés : [métal, matière de l'anneau, forme de l'anneau, longueur]
const CLES := {
	"cle_brasier": [FER, OR, "flamme", 0.19],
	"cle_cuivre": [Color(0.4, 0.58, 0.48), CUIVRE, "rond", 0.13],
	"cle_souterrains": [FER, FER, "trefle", 0.2],
	"cle_argent": [ARGENT, ARGENT, "hibou", 0.13],
	"cle_baleine": [LAITON, LAITON, "liege", 0.17],
}

## Plumes : [couleur, bout, longueur]
const PLUMES := {
	"plume_lune": [Color(0.86, 0.9, 0.98), Color(0.6, 0.66, 0.8), 0.24],
	"plume_perroquet": [Color(0.86, 0.08, 0.06), Color(0.08, 0.25, 0.85), 0.34],
	"plume_ara": [Color(0.88, 0.1, 0.05), Color(0.75, 0.04, 0.03), 0.38],
	"plume_furie": [Color(0.05, 0.04, 0.05), Color(0.45, 0.04, 0.04), 0.36],
}

## Crocs et dents : [couleur, longueur, racine]
const CROCS := {
	"dent_croco": [Color(0.86, 0.78, 0.52), 0.09, Color(0.6, 0.48, 0.28)],
	"croc_geant": [Color(0.84, 0.74, 0.48), 0.3, Color(0.5, 0.38, 0.22)],
	"croc_cerbere": [Color(0.96, 0.94, 0.88), 0.09, Color(0.55, 0.1, 0.06)],
	"croc_gobelin": [Color(0.88, 0.8, 0.36), 0.05, Color(0.6, 0.5, 0.2)],
}

## Cristaux : [couleur, lueur, nombre de pointes, hauteur]
const CRISTAUX := {
	"cristal_soufre": [Color(0.98, 0.86, 0.1), 0.15, 9, 0.11],
	"cristal_orage": [Color(0.55, 0.25, 0.95), 0.5, 5, 0.17],
	"cristal_astral": [Color(0.4, 0.38, 1.0), 0.5, 5, 0.18],
	"eclat_givre": [Color(0.6, 0.86, 1.0), 0.2, 3, 0.15],
	"coeur_fleche": [Color(0.25, 0.8, 1.0), 0.7, 1, 0.17],
	"copal": [Color(0.95, 0.82, 0.45), 0.0, 4, 0.06],
}

## Papiers posés à plat : [papier, encre, dessin, largeur, longueur]
const PAPIERS := {
	"carte_tresor": [PARCHEMIN, ENCRE, "croix", 0.3, 0.22],
	"carte_barbe": [Color(0.84, 0.72, 0.5), ENCRE, "coutures", 0.34, 0.25],
	"carte_morceau": [PARCHEMIN, ENCRE, "morceau", 0.15, 0.2],
	"diplome_infernal": [Color(0.86, 0.74, 0.5), Color(0.3, 0.08, 0.05), "sceau", 0.24, 0.32],
	"page_grimoire": [Color(0.86, 0.8, 0.66), Color(0.42, 0.14, 0.6), "cercle", 0.19, 0.27],
	"papyrus_thot": [Color(0.8, 0.68, 0.42), Color(0.1, 0.32, 0.45), "colonnes", 0.36, 0.22],
	"affiche_concert": [Color(0.96, 0.86, 0.16), Color(0.1, 0.09, 0.1), "rat", 0.3, 0.42],
	"bail_collectif": [T_BLANC, Color(0.15, 0.18, 0.4), "signatures", 0.3, 0.42],
	"carte_aventurier": [CUIR, OR, "portrait", 0.12, 0.08],
	"carte_sondeur": [LAITON, Color(0.3, 0.2, 0.08), "portrait", 0.11, 0.07],
	"badge_usine": [Color(0.55, 0.56, 0.58), Color(0.2, 0.2, 0.22), "portrait", 0.06, 0.09],
	"fanzine": [T_BLANC, Color(0.85, 0.1, 0.35), "rat", 0.15, 0.21],
	"patch_rat": [Color(0.1, 0.09, 0.1), Color(0.35, 0.8, 0.2), "rat", 0.1, 0.1],
	"carte_stellaire": [Color(0.05, 0.06, 0.2), Color(0.8, 0.9, 1.0), "etoiles", 0.3, 0.22],
}

## Papiers roulés : [papier, ruban, sceau (ou null), longueur]
const ROULEAUX := {
	"titre_propriete": [PARCHEMIN, Color(0.6, 0.08, 0.06), true, 0.26],
	"plans_lisse": [Color(0.62, 0.64, 0.66), Color(0.35, 0.36, 0.38), false, 0.62],
	"toile_voile": [Color(0.9, 0.86, 0.74), Color(0.55, 0.42, 0.24), false, 0.55],
}

const AUTRES := ["galette_sarrasin", "sardines_grillees", "dattes", "engrenage_or", "engrenage", "parapluie_helice", "chapeau_ventilateur",
	"montre_envers", "boite_a_rien", "canard_mecanique", "tasse_tourneuse", "lunettes_kaleido", "chaussettes_vapeur", "sifflet_muet",
	"boussole_sud", "tajine_poisson", "caillou_chantant", "gland_dore", "fiole_brume", "clochette_argent", "oreilles_renard", "coupe_course",
	"grelot_tanuki", "brochette_poisson", "dent_grosse_dent", "corde_chanvre", "attrape_reves", "peinture_clan", "des_pipes",
	"bourse_lestrange", "herbe_fievre", "graines", "poing_fer", "ceinture_champion", "tricorne_or", "viande_cerf", "os_jaguar",
	"jarre_pluie", "conque", "moustique", "scarabee", "galette_mais", "obole", "flamme_eternelle", "corne_or", "lanterne_braise",
	"piment_infernal", "fleur_braise", "lettre", "chapelet_soleil", "chapeau_baron", "coeur_gelee", "navet_dore", "cuisse_grenouille",
	"gelee_slime", "guitare_rouille", "ampli", "baguettes", "champi_ressort", "champi_lune", "champi_babil", "champi_arcenciel",
	"champi_geant", "panier_legumes", "pieces_velo", "antenne_radio", "bombe_peinture", "soupe_prix_libre", "boulon", "ressort", "os_sardine",
	"fragment_meteorite", "sifflet_compagnons", "truffe", "pelote_laine", "fromage_affine", "clochette_cochon", "graine_lumineuse",
	"puce_holo", "fleur_nebuleuse", "badge_visiteur", "appareil_holo", "gelee_cosmique", "biscuit_lunaire", "banniere_gobelin",
	"chouquettes", "fraise_geante", "fraises_lampes", "mandarine_lampes", "parapluie_ascenseur", "grille_pain_solaire", "boussole_nuages",
	"bocal_nuage", "bague_boulon", "spiruline", "perle_azur", "coquillage_chanteur"]


static func a(id: String) -> bool:
	for d in [BOIRE, BOLS, PAINS, CLES, PLUMES, CROCS, CRISTAUX, PAPIERS, ROULEAUX]:
		if (d as Dictionary).has(id):
			return true
	return AUTRES.has(id)


# =================================================================== matières et formes

static func _c(I, col: Color, rough: float = 0.7, metal: float = 0.0, lueur: float = 0.0) -> StandardMaterial3D:
	var m: StandardMaterial3D = I._mat("v284_%s_%.2f_%.2f_%.2f" % [col.to_html(true), rough, metal, lueur], col, rough)
	m.metallic = metal
	if col.a < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if lueur > 0.0:
		m.emission_enabled = true
		m.emission = Color(col.r, col.g, col.b)
		m.emission_energy_multiplier = lueur
	return m


static func _tore(r: float, e: float, seg: int = 28) -> TorusMesh:
	var t := TorusMesh.new()
	t.inner_radius = r - e
	t.outer_radius = r + e
	t.rings = seg
	t.ring_segments = 8
	return t


static func _boule(I, m: Node3D, r: float, mat: Material, p: Vector3, e: Vector3 = Vector3.ONE) -> void:
	I._part(m, I._sphere(r), mat, p, Vector3.ZERO, e)


## Un bout de tige, de p à q.
static func _troncon(I, m: Node3D, r: float, mat: Material, p: Vector3, q: Vector3) -> void:
	var d: Vector3 = q - p
	var mi: MeshInstance3D = I._part(m, I._cyl(r, r, d.length() * 1.12, 8), mat, (p + q) * 0.5)
	mi.basis = Basis(Quaternion(Vector3.UP, d.normalized()))


## Une forme plate et découpée (contour dans le plan x, z), d'épaisseur h, posée sur y.
static func _plaque(I, m: Node3D, pts: PackedVector2Array, h: float, mat: Material, y: float = 0.0) -> void:
	var idx: PackedInt32Array = Geometry2D.triangulate_polygon(pts)
	if idx.is_empty():
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sens: bool = not Geometry2D.is_polygon_clockwise(pts)
	for k in range(0, idx.size(), 3):
		for f in [[1.0, h], [-1.0, 0.0]]:
			var t: Array = [idx[k], idx[k + 1], idx[k + 2]]
			var p0: Vector2 = pts[t[0]]
			var p1: Vector2 = pts[t[1]]
			var p2: Vector2 = pts[t[2]]
			if ((p1 - p0).cross(p2 - p0) < 0.0) == (float(f[0]) > 0.0):
				t.reverse()
			for i in t:
				st.set_normal(Vector3(0, f[0], 0))
				st.add_vertex(Vector3(pts[i].x, f[1], pts[i].y))
	var n: int = pts.size()
	for k2 in range(n):
		var q0: Vector2 = pts[k2]
		var q1: Vector2 = pts[(k2 + 1) % n]
		var d: Vector2 = (q1 - q0).normalized()
		var no := Vector3(d.y, 0, -d.x) if sens else Vector3(-d.y, 0, d.x)
		var quad: Array = [Vector3(q0.x, 0, q0.y), Vector3(q0.x, h, q0.y), Vector3(q1.x, h, q1.y), Vector3(q0.x, 0, q0.y), Vector3(q1.x, h, q1.y), Vector3(q1.x, 0, q1.y)]
		if not sens:
			quad.reverse()
		for q in quad:
			st.set_normal(no)
			st.add_vertex(q)
	var mm: StandardMaterial3D = mat
	I._part(m, st.commit(), mm, Vector3(0, y, 0))


static func _contour_roue(r: float, dents: int, creux: float = 0.8) -> PackedVector2Array:
	var p := PackedVector2Array()
	for k in range(dents):
		for e in [[0.0, creux], [0.18, 1.0], [0.5, 1.0], [0.68, creux]]:
			var an: float = TAU * (k + float(e[0])) / dents
			p.append(Vector2(cos(an), sin(an)) * r * float(e[1]))
	return p


static func _roue(I, m: Node3D, r: float, h: float, dents: int, mat: Material, y: float = 0.0) -> void:
	_plaque(I, m, _contour_roue(r, dents), h, mat, y)


# =================================================================== les objets

## Chaque objet est fait une fois, fondu en un maillage par matière (quelques appels, pas quatre-vingts), et gardé.
static var _faits: Dictionary = {}


static func modele(I, m: Node3D, id: String) -> void:
	if not _faits.has(id):
		var brut := Node3D.new()
		_faire(I, brut, id)
		_faits[id] = _fondre(brut)
		brut.free()
	for e in _faits[id]:
		I._part(m, e[0], e[1], Vector3.ZERO)


static func _fondre(brut: Node3D) -> Array:
	var par: Dictionary = {}
	for mi in brut.find_children("*", "MeshInstance3D", true, false):
		var t := Transform3D.IDENTITY
		var q: Node = mi
		while q != brut:
			t = (q as Node3D).transform * t
			q = q.get_parent()
		var mat: Material = (mi as MeshInstance3D).material_override
		if not par.has(mat):
			par[mat] = SurfaceTool.new()
		(par[mat] as SurfaceTool).append_from((mi as MeshInstance3D).mesh, 0, t)
	var out: Array = []
	for k in par:
		out.append([(par[k] as SurfaceTool).commit(), k])
	return out


static func _faire(I, m: Node3D, id: String) -> void:
	if BOIRE.has(id):
		_boire(I, m, BOIRE[id])
	elif BOLS.has(id):
		_bol(I, m, BOLS[id])
	elif PAINS.has(id):
		_pain(I, m, id, PAINS[id])
	elif CLES.has(id):
		_cle(I, m, CLES[id])
	elif PLUMES.has(id):
		var p: Array = PLUMES[id]
		_plume(I, m, p[0], p[1], p[2], Vector3(0, 0.012, 0))
	elif CROCS.has(id):
		_croc(I, m, CROCS[id])
	elif CRISTAUX.has(id):
		_cristal(I, m, CRISTAUX[id])
	elif PAPIERS.has(id):
		_papier(I, m, PAPIERS[id])
	elif ROULEAUX.has(id):
		_rouleau(I, m, ROULEAUX[id])
	elif not _mecanique(I, m, id) and not _curiosite(I, m, id) and not _manger(I, m, id) and not _nature(I, m, id):
		_boucan(I, m, id)


static func _boire(I, m: Node3D, d: Array) -> void:
	var col: Color = d[1]
	var jus: StandardMaterial3D = _c(I, d[2], 0.12)
	var haut: float = 0.08       # la surface de la boisson
	var r: float = 0.034
	match str(d[0]):
		"tasse":
			var por: StandardMaterial3D = _c(I, col, 0.18, 0.85 if col == CUIVRE else 0.0)
			I._part(m, I._cyl(0.068, 0.045, 0.008, 28), por, Vector3(0, 0.004, 0))
			I._part(m, I._cyl(0.04, 0.026, 0.055, 24), por, Vector3(0, 0.036, 0))
			I._part(m, _tore(0.0385, 0.0022), por, Vector3(0, 0.063, 0))
			I._part(m, _tore(0.017, 0.004, 18), por, Vector3(0.05, 0.038, 0), Vector3(90, 0, 0))
			haut = 0.0642
			r = 0.036
		"chope":
			var bois: bool = col == BOIS
			var mt: StandardMaterial3D = _c(I, col, 0.7 if bois else 0.32, 0.0 if bois else 0.75)
			I._part(m, I._cyl(0.042, 0.048, 0.12, 24), mt, Vector3(0, 0.06, 0))
			for y in [0.018, 0.1]:
				I._part(m, _tore(0.0465 if y < 0.05 else 0.0435, 0.0035), _c(I, Color(0.3, 0.29, 0.28), 0.35, 0.8), Vector3(0, y, 0))
			I._part(m, _tore(0.03, 0.006, 20), mt, Vector3(0.06, 0.06, 0), Vector3(90, 0, 0), Vector3(0.8, 1, 1.15))
			haut = 0.1208
			r = 0.038
		"bolee":
			var gres: StandardMaterial3D = _c(I, col, 0.45)
			I._part(m, I._cyl(0.03, 0.034, 0.012, 24), gres, Vector3(0, 0.006, 0))
			I._part(m, I._cyl(0.056, 0.03, 0.055, 28), gres, Vector3(0, 0.038, 0))
			I._part(m, _tore(0.0545, 0.003), gres, Vector3(0, 0.065, 0))
			haut = 0.0664
			r = 0.052
		"bouteille":
			var vb: StandardMaterial3D = _c(I, col, 0.08)
			I._part(m, I._cyl(0.042, 0.042, 0.16, 24), vb, Vector3(0, 0.08, 0))
			I._part(m, I._cyl(0.014, 0.042, 0.05, 24), vb, Vector3(0, 0.185, 0))
			I._part(m, I._cyl(0.013, 0.014, 0.06, 16), vb, Vector3(0, 0.24, 0))
			I._part(m, _tore(0.0135, 0.0035, 18), vb, Vector3(0, 0.262, 0))
			I._part(m, I._cyl(0.0125, 0.0105, 0.03, 12), _c(I, Color(0.72, 0.55, 0.36), 0.9), Vector3(0, 0.28, 0))
			I._part(m, I._cyl(0.0428, 0.0428, 0.07, 24), _c(I, d[2], 0.85), Vector3(0, 0.085, 0))
			I._part(m, I._cyl(0.0432, 0.0432, 0.006, 24), _c(I, ENCRE, 0.8), Vector3(0, 0.107, 0))
			return
		"flacon":
			var vf: StandardMaterial3D = _c(I, Color(col.r, col.g, col.b, 0.85), 0.06)
			I._part(m, I._cyl(0.03, 0.032, 0.07, 20), vf, Vector3(0, 0.035, 0))
			_boule(I, m, 0.03, vf, Vector3(0, 0.07, 0), Vector3(1, 0.5, 1))
			I._part(m, I._cyl(0.011, 0.012, 0.03, 14), vf, Vector3(0, 0.094, 0))
			I._part(m, I._cyl(0.013, 0.01, 0.02, 12), _c(I, Color(0.72, 0.55, 0.36), 0.9), Vector3(0, 0.116, 0))
			I._part(m, I._cyl(0.0322, 0.0332, 0.03, 20), _c(I, d[2], 0.85), Vector3(0, 0.034, 0))
			return
		_:
			var the: bool = str(d[0]) == "verre_the"
			var ve: StandardMaterial3D = _c(I, Color(col.r, col.g, col.b, 0.3), 0.04)
			var hv: float = 0.085 if the else 0.13
			I._part(m, I._cyl(0.034, 0.027, hv, 24), ve, Vector3(0, hv * 0.5, 0))
			I._part(m, I._cyl(0.031, 0.025, hv * 0.8, 24), jus, Vector3(0, hv * 0.44, 0))
			if the:
				I._part(m, _tore(0.0335, 0.0014), _c(I, OR, 0.25, 1.0), Vector3(0, hv - 0.004, 0))
			haut = hv * 0.845
			r = 0.0305
	I._part(m, I._cyl(r, r, 0.002, 24), jus, Vector3(0, haut, 0))
	_dessus(I, m, str(d[3]), haut, r, d[2])


static func _dessus(I, m: Node3D, sorte: String, h: float, r: float, jus: Color) -> void:
	match sorte:
		"mousse":
			I._part(m, I._cyl(r * 0.96, r * 0.98, 0.006, 24), _c(I, jus.lerp(T_BLANC, 0.72), 0.95), Vector3(0, h + 0.003, 0))
			for k in range(7):
				var an: float = k * 2.4
				_boule(I, m, 0.004, _c(I, jus.lerp(T_BLANC, 0.85), 0.8), Vector3(cos(an), 0, sin(an)) * r * sqrt(k / 7.0) * 0.85 + Vector3(0, h + 0.006, 0))
		"creme":
			for k2 in range(4):
				_boule(I, m, r * (0.72 - k2 * 0.16), _c(I, Color(0.99, 0.97, 0.92), 0.75), Vector3(sin(k2 * 2.0) * 0.003, h + 0.004 + k2 * 0.009, cos(k2 * 2.0) * 0.003), Vector3(1, 0.45, 1))
			_boule(I, m, 0.0035, _c(I, Color(0.35, 0.18, 0.08), 0.7), Vector3(0.004, h + 0.037, 0))
		"menthe":
			for k3 in range(4):
				_boule(I, m, 0.011, _c(I, Color(0.2, 0.55, 0.22), 0.6), Vector3(cos(k3 * 1.7) * 0.012, h + 0.004 + k3 * 0.002, sin(k3 * 1.7) * 0.012), Vector3(1.0, 0.16, 0.55))
		"paille":
			I._part(m, I._cyl(0.003, 0.003, 0.15, 8), _c(I, Color(0.9, 0.2, 0.25), 0.5), Vector3(0.012, h + 0.005, 0), Vector3(0, 0, -14))
		"citron":
			I._part(m, I._cyl(0.02, 0.02, 0.004, 20), _c(I, Color(0.98, 0.86, 0.2), 0.5), Vector3(r * 0.95, h + 0.012, 0), Vector3(90, 20, 0))
			I._part(m, I._cyl(0.0165, 0.0165, 0.0046, 20), _c(I, Color(1.0, 0.95, 0.62), 0.4), Vector3(r * 0.95, h + 0.012, 0), Vector3(90, 20, 0))
		"braise":
			for k4 in range(6):
				_boule(I, m, 0.004, _c(I, Color(1.0, 0.42, 0.06), 0.5, 0.0, 2.2), Vector3(cos(k4 * 2.4), 0, sin(k4 * 2.4)) * r * 0.6 * sqrt((k4 + 1) / 6.0) + Vector3(0, h + 0.002, 0))
		"or":
			for k5 in range(9):
				_boule(I, m, 0.0018, _c(I, OR, 0.2, 0.6, 1.6), Vector3(cos(k5 * 2.4), 0, sin(k5 * 2.4)) * r * 0.85 * sqrt((k5 + 1) / 9.0) + Vector3(0, h + 0.002, 0))


static func _bol(I, m: Node3D, d: Array) -> void:
	var b: StandardMaterial3D = _c(I, d[0], 0.4)
	I._part(m, I._cyl(0.04, 0.045, 0.012, 24), b, Vector3(0, 0.006, 0))
	I._part(m, I._cyl(0.082, 0.042, 0.055, 32), b, Vector3(0, 0.038, 0))
	I._part(m, _tore(0.08, 0.004, 32), b, Vector3(0, 0.065, 0))
	I._part(m, I._cyl(0.077, 0.077, 0.003, 32), _c(I, d[1], 0.2), Vector3(0, 0.0655, 0))
	for k in range(9):
		var an: float = k * 2.4
		_boule(I, m, 0.013, _c(I, d[2] if k % 2 == 0 else d[3], 0.45), Vector3(cos(an), 0, sin(an)) * 0.066 * sqrt((k + 0.4) / 9.0) + Vector3(0, 0.065, 0), Vector3(1.1, 0.7, 0.9))


static func _pain(I, m: Node3D, id: String, d: Array) -> void:
	var cr: StandardMaterial3D = _c(I, d[1], 0.75)
	var ga: StandardMaterial3D = _c(I, d[2], 0.35 if id == "gateau_miel" else 0.8)
	match str(d[0]):
		"miche":
			_boule(I, m, 0.1, cr, Vector3(0, 0.045, 0), Vector3(1, 0.6, 1))
			I._part(m, I._cyl(0.085, 0.075, 0.02, 28), _c(I, (d[1] as Color).darkened(0.3), 0.85), Vector3(0, 0.01, 0))
			if id == "gateau_miel":
				_boule(I, m, 0.082, ga, Vector3(0, 0.068, 0), Vector3(1, 0.5, 1))
				for k in range(7):
					_boule(I, m, 0.014, ga, Vector3(cos(k * 0.9) * 0.088, 0.05 - (k % 3) * 0.01, sin(k * 0.9) * 0.088), Vector3(0.8, 1.7, 0.8))
			else:
				for r in [0.0, 90.0]:
					_boule(I, m, 0.05, ga, Vector3(0, 0.0985 if r == 0.0 else 0.0982, 0), Vector3(1.15, 0.12, 0.14) if r == 0.0 else Vector3(0.14, 0.12, 1.15))
		"cake":
			_boule(I, m, 0.06, cr, Vector3(0, 0.045, 0), Vector3(1.7, 0.65, 0.9))
			I._part(m, I._box_mesh(Vector3(0.17, 0.045, 0.09)), _c(I, (d[1] as Color).darkened(0.15), 0.85), Vector3(0, 0.0225, 0))
			for k1 in range(8):
				_boule(I, m, 0.006, ga, Vector3(-0.06 + k1 * 0.017, 0.082 - absf(k1 - 3.5) * 0.004, sin(k1 * 2.1) * 0.022))
		"plat":
			I._part(m, I._cyl(0.085, 0.09, 0.016, 32), cr, Vector3(0, 0.008, 0))
			I._part(m, _tore(0.085, 0.007, 32), cr, Vector3(0, 0.012, 0))
			if id == "gateau_lune":
				var pts := PackedVector2Array()
				for k2 in range(13):
					var an: float = -PI * 0.62 + k2 * PI * 1.24 / 12.0
					pts.append(Vector2(cos(an), sin(an)) * 0.045)
				for k3 in range(11, 0, -1):
					var an2: float = -PI * 0.62 + k3 * PI * 1.24 / 12.0
					pts.append(Vector2(cos(an2) * 0.028 + 0.004 - 0.013, sin(an2) * 0.04))
				_plaque(I, m, pts, 0.004, ga, 0.016)
			else:
				for k4 in range(9):
					_boule(I, m, 0.011, ga, Vector3(cos(k4 * 2.4), 0, sin(k4 * 2.4)) * 0.068 * sqrt((k4 + 0.5) / 9.0) + Vector3(0, 0.016, 0), Vector3(1, 0.18, 0.8))
		"roue":
			var gr: bool = id == "galette_rouages"
			_roue(I, m, 0.095 if gr else 0.05, 0.016 if gr else 0.009, 10, cr)
			I._part(m, _tore(0.03 if gr else 0.016, 0.004, 24), ga, Vector3(0, 0.016 if gr else 0.009, 0))
			for k5 in range(6):
				_boule(I, m, 0.004, ga, Vector3(cos(k5 * TAU / 6.0), 0, sin(k5 * TAU / 6.0)) * (0.055 if gr else 0.028) + Vector3(0, 0.016 if gr else 0.009, 0), Vector3(1, 0.4, 1))
		"tourte":
			I._part(m, I._cyl(0.11, 0.09, 0.045, 36), _c(I, Color(0.62, 0.32, 0.2), 0.5), Vector3(0, 0.0225, 0))
			_boule(I, m, 0.108, cr, Vector3(0, 0.044, 0), Vector3(1, 0.26, 1))
			for k6 in range(24):
				var a6: float = TAU * k6 / 24.0
				_boule(I, m, 0.014, cr, Vector3(cos(a6) * 0.104, 0.048, sin(a6) * 0.104), Vector3(1, 0.7, 1))
			for k7 in range(4):
				_boule(I, m, 0.022, ga, Vector3(cos(k7 * PI / 2.0) * 0.026, 0.072, sin(k7 * PI / 2.0) * 0.026), Vector3(1.0 if k7 % 2 == 0 else 0.35, 0.14, 0.35 if k7 % 2 == 0 else 1.0))


static func _cle(I, m: Node3D, d: Array) -> void:
	var mt: StandardMaterial3D = _c(I, d[0], 0.35, 0.85)
	var an: StandardMaterial3D = _c(I, d[1], 0.3, 0.9)
	var L: float = d[3]
	var y: float = 0.012
	I._part(m, I._cyl(0.0065, 0.0065, L * 0.68, 12), mt, Vector3(-L * 0.14, y, 0), Vector3(0, 0, 90))
	for x in [0.18, 0.12]:
		I._part(m, _tore(0.008, 0.0028, 14), mt, Vector3(L * x, y, 0), Vector3(0, 0, 90))
	for t in [[-0.46, 0.03], [-0.4, 0.022], [-0.34, 0.03]]:
		I._part(m, I._box_mesh(Vector3(L * 0.045, 0.007, float(t[1]))), mt, Vector3(L * float(t[0]), y, float(t[1]) * 0.5 + 0.004))
	var o := Vector3(L * 0.33, y, 0)
	match str(d[2]):
		"trefle":
			for k in range(3):
				var a3: float = (k - 1) * PI / 2.0
				I._part(m, _tore(0.017, 0.0045, 20), an, o + Vector3(cos(a3), 0, sin(a3)) * 0.02)
		_:
			I._part(m, _tore(0.025, 0.0055, 26), an, o)
	match str(d[2]):
		"flamme":
			_boule(I, m, 0.011, _c(I, Color(1.0, 0.6, 0.12), 0.3, 0.4, 0.9), o, Vector3(1.5, 0.45, 0.8))
		"hibou":
			for z in [-0.008, 0.008]:
				_boule(I, m, 0.0085, an, o + Vector3(0, 0, z), Vector3(1, 0.6, 1))
				_boule(I, m, 0.0035, _c(I, FER, 0.3), o + Vector3(0, 0.005, z))
		"liege":
			I._part(m, I._cyl(0.024, 0.021, 0.05, 18), _c(I, Color(0.76, 0.58, 0.38), 0.95), Vector3(L * 0.33 + 0.075, 0.024, 0.0), Vector3(0, 0, 90))
			I._part(m, I._cyl(0.002, 0.002, 0.04, 6), _c(I, Color(0.8, 0.72, 0.55), 0.9), Vector3(L * 0.33 + 0.038, 0.016, 0), Vector3(0, 0, 82))


## Une plume couchée le long de x (la hampe, les barbes en lames, un duvet à la base).
static func _plume(I, m: Node3D, col: Color, bout: Color, L: float, p: Vector3, rot: Vector3 = Vector3.ZERO) -> void:
	var n := Node3D.new()
	n.position = p
	n.rotation_degrees = rot
	m.add_child(n)
	I._part(n, I._cyl(0.001, 0.0026, L, 6), _c(I, T_BLANC, 0.5), Vector3.ZERO, Vector3(0, 0, -90))
	var N: int = 14
	for k in range(N):
		var t: float = float(k) / (N - 1)
		var w: float = L * 0.12 * sin(PI * clampf(t * 0.86 + 0.1, 0.0, 1.0)) + 0.003
		var mt: StandardMaterial3D = _c(I, col.lerp(bout, smoothstep(0.55, 0.9, t)), 0.65)
		for s in [-1.0, 1.0]:
			I._part(n, I._box_mesh(Vector3(L * 0.085, 0.0016, w)), mt, Vector3(-L * 0.3 + t * L * 0.76, 0.0008 * (k % 2), s * w * 0.42), Vector3(s * 12.0, s * -32.0, 0))


static func _croc(I, m: Node3D, d: Array) -> void:
	var L: float = d[1]
	var N: int = 16
	for k in range(N):
		var t: float = float(k) / N
		var r0: float = L * 0.16 * (1.0 - t)
		var r1: float = L * 0.16 * (1.0 - t - 1.0 / N)
		var an: float = t * 0.9
		I._part(m, I._cyl(maxf(r1, 0.0008), r0, L / N * 1.12, 16), _c(I, (d[2] as Color).lerp(d[0], minf(t * 3.0, 1.0)), 0.3),
			Vector3((t - 0.45) * L, L * 0.155, sin(an) * an * L * 0.35), Vector3(0, -an * 40.0, -90))


static func _cristal(I, m: Node3D, d: Array) -> void:
	var col: Color = d[0]
	var mt: StandardMaterial3D = _c(I, Color(col.r, col.g, col.b, 0.88), 0.06, 0.1, d[1])
	var n: int = d[2]
	var H: float = d[3]
	if n > 1:
		_boule(I, m, H * 0.28, _c(I, Color(0.4, 0.37, 0.36), 0.95), Vector3(0, H * 0.06, 0), Vector3(1.3, 0.5, 1.1))
	for k in range(n):
		var an: float = k * 2.4
		var h: float = H * (1.0 if k == 0 else 0.45 + 0.4 * absf(sin(k * 5.3)))
		var r: float = h * (0.17 if n < 9 else 0.09)
		var c := Node3D.new()
		c.position = Vector3(cos(an), 0, sin(an)) * (0.0 if k == 0 else H * 0.2)
		c.rotation_degrees = Vector3(sin(an) * 24.0, 0, -cos(an) * 24.0) if k > 0 else Vector3.ZERO
		m.add_child(c)
		if n == 1:
			I._part(c, I._cyl(r, 0.0, h * 0.3, 6), mt, Vector3(0, h * 0.15, 0))
			I._part(c, I._cyl(r, r, h * 0.35, 6), mt, Vector3(0, h * 0.475, 0))
			I._part(c, I._cyl(0.0, r, h * 0.35, 6), mt, Vector3(0, h * 0.825, 0))
		else:
			I._part(c, I._cyl(r, r * 0.85, h * 0.7, 6), mt, Vector3(0, h * 0.35, 0))
			I._part(c, I._cyl(0.0, r, h * 0.3, 6), mt, Vector3(0, h * 0.85, 0))


static func _papier(I, m: Node3D, d: Array) -> void:
	var w: float = d[3]
	var l: float = d[4]
	var metal: bool = d[0] == LAITON
	var pa: StandardMaterial3D = _c(I, d[0], 0.35 if metal else 0.9, 0.85 if metal else 0.0)
	var en: StandardMaterial3D = _c(I, d[1], 0.7, 0.8 if d[1] == OR else 0.0, 1.4 if str(d[2]) == "etoiles" else 0.0)
	var h: float = 0.004
	var pts := PackedVector2Array()
	if str(d[2]) in ["croix", "coutures", "morceau", "sceau", "cercle", "colonnes"]:
		# des bords irréguliers, un peu déchirés
		for c in [[Vector2(-1, -1), Vector2(1, -1)], [Vector2(1, -1), Vector2(1, 1)], [Vector2(1, 1), Vector2(-1, 1)], [Vector2(-1, 1), Vector2(-1, -1)]]:
			for k in range(6):
				var q: Vector2 = (c[0] as Vector2).lerp(c[1], k / 6.0)
				var j: float = 0.96 + 0.04 * sin(k * 7.3 + q.x * 3.0 + q.y * 5.0)
				if str(d[2]) == "morceau" and q.x > 0.9:
					j = 0.75 + 0.25 * (k % 2)
				pts.append(Vector2(q.x * w * 0.5 * j, q.y * l * 0.5 * j))
	else:
		pts = PackedVector2Array([Vector2(-w, -l) * 0.5, Vector2(w, -l) * 0.5, Vector2(w, l) * 0.5, Vector2(-w, l) * 0.5])
	_plaque(I, m, pts, h, pa)
	var y: float = h + 0.0006
	match str(d[2]):
		"croix", "coutures", "morceau":
			for k1 in range(9):
				var t1: float = k1 / 8.0
				I._part(m, I._box_mesh(Vector3(0.012, 0.001, 0.003)), en, Vector3((t1 - 0.5) * w * 0.62, y, sin(t1 * 6.0) * l * 0.2), Vector3(0, -cos(t1 * 6.0) * 45.0, 0))
			for k2 in range(5):
				_boule(I, m, 0.008, en, Vector3(-w * 0.3 + k2 * w * 0.05, y, -l * 0.3 + (k2 % 2) * 0.008), Vector3(1, 0.08, 0.5))
			if str(d[2]) != "morceau":
				for r in [45.0, -45.0]:
					I._part(m, I._box_mesh(Vector3(0.036, 0.0014, 0.007)), _c(I, Color(0.75, 0.08, 0.05), 0.7), Vector3(w * 0.33, y, -0.02), Vector3(0, r, 0))
			if str(d[2]) == "coutures":
				for x in [-0.17, 0.17]:
					for k3 in range(9):
						I._part(m, I._box_mesh(Vector3(0.016, 0.002, 0.0022)), _c(I, Color(0.7, 0.1, 0.1), 0.5), Vector3(w * x, y, (k3 / 8.0 - 0.5) * l * 0.9), Vector3(0, 20, 0))
		"sceau", "signatures":
			for k4 in range(7):
				I._part(m, I._box_mesh(Vector3(w * (0.72 - 0.14 * (k4 % 3)), 0.001, 0.005)), en, Vector3(-w * 0.03, y, -l * 0.36 + k4 * l * 0.075))
			if str(d[2]) == "sceau":
				I._part(m, I._cyl(0.022, 0.025, 0.008, 20), _c(I, Color(0.65, 0.05, 0.05), 0.35), Vector3(w * 0.25, y + 0.003, l * 0.33))
			else:
				for k5 in range(22):
					var a5: float = k5 * 2.4
					I._part(m, I._box_mesh(Vector3(0.02 + 0.012 * (k5 % 3), 0.001, 0.0035)), _c(I, [Color(0.8, 0.1, 0.2), Color(0.1, 0.4, 0.75), Color(0.15, 0.55, 0.2)][k5 % 3], 0.7),
						Vector3(cos(a5) * w * 0.36 * sqrt(k5 / 22.0), y, l * 0.29 + sin(a5) * l * 0.13 * sqrt(k5 / 22.0)), Vector3(0, k5 * 37.0, 0))
		"cercle":
			for r2 in [0.075, 0.06]:
				I._part(m, _tore(r2, 0.0014, 36), en, Vector3(0, h, 0))
			for k6 in range(5):
				var b6: float = TAU * k6 / 5.0 + 0.3
				var c6: float = TAU * (k6 + 2) / 5.0 + 0.3
				var pa6 := Vector3(cos(b6), 0, sin(b6)) * 0.06
				var pb6 := Vector3(cos(c6), 0, sin(c6)) * 0.06
				I._part(m, I._box_mesh(Vector3(pa6.distance_to(pb6), 0.001, 0.0022)), en, (pa6 + pb6) * 0.5 + Vector3(0, y, 0), Vector3(0, -rad_to_deg(atan2(pb6.z - pa6.z, pb6.x - pa6.x)), 0))
		"colonnes":
			for k7 in range(5):
				for j7 in range(7):
					I._part(m, I._box_mesh(Vector3(0.01 + 0.004 * ((k7 + j7) % 3), 0.001, 0.006 + 0.003 * (j7 % 2))), en, Vector3(-w * 0.4 + k7 * 0.024, y, -l * 0.38 + j7 * l * 0.125))
			# le dieu à tête d'ibis
			I._part(m, I._box_mesh(Vector3(0.022, 0.001, 0.09)), _c(I, Color(0.7, 0.3, 0.12), 0.8), Vector3(w * 0.26, y, 0.02))
			_boule(I, m, 0.014, en, Vector3(w * 0.26, y, -0.042), Vector3(1, 0.08, 1))
			I._part(m, I._box_mesh(Vector3(0.035, 0.001, 0.005)), en, Vector3(w * 0.26 - 0.022, y, -0.036), Vector3(0, 25, 0))
		"rat":
			# le rat à crête : la tête, l'oreille, le museau, la crête, le micro ; des lettres en bas
			var c0 := Vector3(0, y, -l * 0.12)
			var e0: float = w / 0.3
			_boule(I, m, 0.055 * e0, _c(I, Color(0.45, 0.43, 0.46), 0.8), c0, Vector3(1.15, 0.03, 0.85))
			_boule(I, m, 0.026 * e0, _c(I, Color(0.95, 0.6, 0.65), 0.8), c0 + Vector3(0.03, 0.0008, -0.04) * e0, Vector3(1, 0.05, 1))
			for k8 in range(6):
				I._part(m, I._box_mesh(Vector3(0.012, 0.003, 0.05) * e0), _c(I, Color(0.25, 0.85, 0.2), 0.6), c0 + Vector3(-0.03 + k8 * 0.012, 0.0008, -0.065 + absf(k8 - 2.5) * 0.004) * e0, Vector3(0, -20.0 + k8 * 8.0, 0))
			_boule(I, m, 0.022 * e0, _c(I, Color(0.7, 0.06, 0.1), 0.6), c0 + Vector3(-0.035, 0.0012, 0.02) * e0, Vector3(1, 0.08, 0.7))
			_boule(I, m, 0.007 * e0, _c(I, Color(0.05, 0.05, 0.05), 0.4), c0 + Vector3(-0.018, 0.0012, -0.012) * e0, Vector3(1, 0.3, 1))
			for k9 in range(8):
				I._part(m, I._box_mesh(Vector3(w * 0.075, 0.0014, l * (0.1 if k9 % 3 else 0.12))), en, Vector3(-w * 0.38 + k9 * w * 0.108, y, l * 0.32), Vector3(0, sin(k9 * 9.0) * 8.0, 0))
		"portrait":
			I._part(m, I._box_mesh(Vector3(w * 0.3, 0.001, l * 0.52)) if w > l else I._box_mesh(Vector3(w * 0.5, 0.001, l * 0.36)), _c(I, T_BLANC, 0.8), Vector3(-w * 0.27, y, 0) if w > l else Vector3(0, y, -l * 0.18))
			var pc: Vector3 = Vector3(-w * 0.27, y + 0.0004, 0) if w > l else Vector3(0, y + 0.0004, -l * 0.18)
			_boule(I, m, minf(w, l) * 0.11, _c(I, Color(0.85, 0.62, 0.48), 0.8), pc + Vector3(0, 0, -minf(w, l) * 0.06), Vector3(1, 0.1, 1.15))
			_boule(I, m, minf(w, l) * 0.16, en, pc + Vector3(0, 0, minf(w, l) * 0.14), Vector3(1, 0.05, 0.55))
			for ka in range(3):
				I._part(m, I._box_mesh(Vector3(w * (0.38 - ka * 0.06), 0.001, 0.0045)), en, Vector3(w * 0.2, y, -l * 0.2 + ka * l * 0.2) if w > l else Vector3(0, y, l * 0.14 + ka * l * 0.11))
			if metal:
				I._part(m, _tore(0.006, 0.002, 14), pa, Vector3(w * 0.5, h * 0.5, 0))
		"etoiles":
			for kb in range(26):
				var ab: float = kb * 2.4
				_boule(I, m, 0.0018 + 0.0012 * (kb % 3), en, Vector3(cos(ab) * w * 0.45 * sqrt(kb / 26.0), y, sin(ab) * l * 0.45 * sqrt(kb / 26.0)), Vector3(1, 0.4, 1))
			for r3 in [0.05, 0.085]:
				I._part(m, _tore(r3, 0.0008, 40), en, Vector3(0, h, 0))


static func _rouleau(I, m: Node3D, d: Array) -> void:
	var L: float = d[3]
	var r: float = 0.024 if L < 0.4 else 0.045
	var pa: StandardMaterial3D = _c(I, d[0], 0.9)
	I._part(m, I._cyl(r, r, L, 24), pa, Vector3(0, r, 0), Vector3(0, 0, 90))
	for s in [-1.0, 1.0]:
		for q in [0.72, 0.42]:
			I._part(m, _tore(r * q, 0.0016, 22), _c(I, (d[0] as Color).darkened(0.35), 0.9), Vector3(s * L * 0.5, r, 0), Vector3(0, 0, 90))
	I._part(m, I._box_mesh(Vector3(L, 0.003, r * 0.7)), pa, Vector3(0, 0.002, r * 0.7))
	for x in ([0.0] if L < 0.4 else [-0.3, 0.3]):
		I._part(m, _tore(r + 0.0008, 0.0025 if L < 0.4 else 0.004, 24), _c(I, d[1], 0.6), Vector3(x * L, r, 0), Vector3(0, 0, 90))
	if bool(d[2]):
		I._part(m, I._cyl(0.013, 0.015, 0.006, 18), _c(I, d[1], 0.3), Vector3(0, r * 2.0 + 0.002, 0))


# =================================================================== la mécanique (Cliquetis, Astralys, Hautefond)

static func _mecanique(I, m: Node3D, id: String) -> bool:
	var lai: StandardMaterial3D = _c(I, LAITON, 0.28, 0.95)
	var acier: StandardMaterial3D = _c(I, Color(0.62, 0.64, 0.67), 0.3, 0.9)
	var noir: StandardMaterial3D = _c(I, Color(0.08, 0.08, 0.09), 0.5)
	match id:
		"engrenage", "engrenage_or":
			var g: StandardMaterial3D = _c(I, OR, 0.2, 1.0) if id == "engrenage_or" else lai
			_roue(I, m, 0.07, 0.014, 14, g)
			I._part(m, _tore(0.045, 0.004, 32), g, Vector3(0, 0.014, 0))
			I._part(m, I._cyl(0.017, 0.019, 0.012, 20), g, Vector3(0, 0.018, 0))
			I._part(m, I._cyl(0.008, 0.008, 0.0126, 16), noir, Vector3(0, 0.0182, 0))
			for k in range(5):
				I._part(m, I._cyl(0.007, 0.007, 0.0008, 14), noir, Vector3(cos(k * TAU / 5.0) * 0.031, 0.0144, sin(k * TAU / 5.0) * 0.031))
		"boulon", "bague_boulon":
			if id == "bague_boulon":
				I._part(m, _tore(0.0105, 0.0024, 28), lai, Vector3(0, 0.013, 0), Vector3(90, 0, 0))
				I._part(m, I._cyl(0.0055, 0.0065, 0.004, 6), lai, Vector3(0, 0.0265, 0))
				_boule(I, m, 0.0036, _c(I, Color(0.3, 0.65, 1.0), 0.06, 0.2, 0.9), Vector3(0, 0.0295, 0))
			else:
				I._part(m, I._cyl(0.032, 0.032, 0.02, 6), acier, Vector3(-0.04, 0.028, 0), Vector3(0, 0, 90))
				I._part(m, I._cyl(0.015, 0.015, 0.09, 18), acier, Vector3(0.012, 0.028, 0), Vector3(0, 0, 90))
				for k1 in range(9):
					I._part(m, _tore(0.015, 0.0018, 20), acier, Vector3(-0.008 + k1 * 0.0075, 0.028, 0), Vector3(4, 0, 90))
		"ressort":
			for k2 in range(80):
				var a2: float = k2 * TAU / 16.0
				_troncon(I, m, 0.0032, acier, Vector3(cos(a2) * 0.024, 0.004 + k2 * 0.0011, sin(a2) * 0.024), Vector3(cos(a2 + TAU / 16.0) * 0.024, 0.0051 + k2 * 0.0011, sin(a2 + TAU / 16.0) * 0.024))
		"parapluie_helice", "parapluie_ascenseur":
			var toile: StandardMaterial3D = _c(I, Color(0.8, 0.08, 0.08) if id == "parapluie_helice" else Color(0.94, 0.95, 0.97), 0.6)
			I._part(m, I._cyl(0.007, 0.007, 0.72, 10), acier, Vector3(0, 0.4, 0))
			I._part(m, _tore(0.028, 0.0075, 20), _c(I, BOIS, 0.5), Vector3(0.028, 0.04, 0), Vector3(90, 0, 0), Vector3(1, 1, 1))
			I._part(m, I._cyl(0.02, 0.34, 0.16, 8), toile, Vector3(0, 0.72, 0))
			for k3 in range(8):
				var a3: float = TAU * k3 / 8.0
				I._part(m, I._cyl(0.0028, 0.0028, 0.36, 6), acier if id == "parapluie_helice" else _c(I, Color(0.1, 0.16, 0.36), 0.15, 0.4), Vector3(cos(a3) * 0.18, 0.724, sin(a3) * 0.18), Vector3(0, -rad_to_deg(a3), 63.4))
				if id == "parapluie_ascenseur":
					I._part(m, I._box_mesh(Vector3(0.13, 0.003, 0.07)), _c(I, Color(0.08, 0.13, 0.36), 0.12, 0.4), Vector3(cos(a3 + PI / 8.0) * 0.2, 0.722, sin(a3 + PI / 8.0) * 0.2), Vector3(0, -rad_to_deg(a3 + PI / 8.0), -26.5))
			I._part(m, I._cyl(0.012, 0.016, 0.05, 12), lai, Vector3(0, 0.82, 0))
			for k4 in range(3 if id == "parapluie_helice" else 2):
				var a4: float = TAU * k4 / (3.0 if id == "parapluie_helice" else 2.0)
				I._part(m, I._box_mesh(Vector3(0.15, 0.004, 0.034)), lai, Vector3(cos(a4) * 0.08, 0.846, sin(a4) * 0.08), Vector3(16, -rad_to_deg(a4), 0))
		"chapeau_ventilateur":
			I._part(m, I._cyl(0.17, 0.17, 0.01, 32), noir, Vector3(0, 0.005, 0))
			I._part(m, _tore(0.168, 0.006, 36), noir, Vector3(0, 0.007, 0))
			I._part(m, I._cyl(0.105, 0.095, 0.17, 32), noir, Vector3(0, 0.09, 0))
			I._part(m, I._cyl(0.0975, 0.0965, 0.03, 32), _c(I, Color(0.5, 0.08, 0.1), 0.6), Vector3(0, 0.026, 0))
			I._part(m, _tore(0.045, 0.004, 28), lai, Vector3(0, 0.11, 0.112), Vector3(90, 0, 0))
			for k5 in range(4):
				I._part(m, I._box_mesh(Vector3(0.038, 0.014, 0.002)), lai, Vector3(cos(k5 * PI / 2.0) * 0.021, 0.11 + sin(k5 * PI / 2.0) * 0.021, 0.112), Vector3(22, 0, k5 * 90.0))
			_boule(I, m, 0.009, lai, Vector3(0, 0.11, 0.115))
			I._part(m, I._cyl(0.003, 0.003, 0.05, 8), lai, Vector3(0.125, 0.11, 0), Vector3(0, 0, 90))
			I._part(m, I._cyl(0.003, 0.003, 0.035, 8), lai, Vector3(0.149, 0.125, 0))
			_boule(I, m, 0.008, _c(I, BOIS, 0.5), Vector3(0.149, 0.145, 0))
		"montre_envers", "boussole_sud", "boussole_nuages":
			var nu: bool = id == "boussole_nuages"
			var cm: StandardMaterial3D = _c(I, Color(0.8, 0.92, 1.0, 0.45), 0.05) if nu else lai
			I._part(m, I._cyl(0.034, 0.034, 0.012, 36), cm, Vector3(0, 0.006, 0))
			I._part(m, _tore(0.033, 0.0035, 36), lai if not nu else acier, Vector3(0, 0.011, 0))
			I._part(m, I._cyl(0.03, 0.03, 0.002, 32), _c(I, T_BLANC if not nu else Color(0.75, 0.88, 1.0), 0.5), Vector3(0, 0.0125, 0))
			for k6 in range(12 if id == "montre_envers" else 4):
				var a6: float = TAU * k6 / (12.0 if id == "montre_envers" else 4.0)
				I._part(m, I._box_mesh(Vector3(0.005, 0.0006, 0.0014)), noir, Vector3(cos(a6) * 0.025, 0.0138, sin(a6) * 0.025), Vector3(0, -rad_to_deg(a6), 0))
			if nu:
				for k7 in range(4):
					_boule(I, m, 0.0062, _c(I, Color(1, 1, 1), 0.9), Vector3(-0.009 + k7 * 0.006, 0.0165, 0.002 * (k7 % 2)), Vector3(1, 0.6, 1))
			elif id == "boussole_sud":
				for s in [-1.0, 1.0]:
					I._part(m, I._cyl(0.0, 0.0042, 0.022, 4), _c(I, Color(0.8, 0.08, 0.06), 0.4), Vector3(0, 0.0148, s * 0.011), Vector3(s * 90.0, 0, 0), Vector3(1, 1, 0.3))
				_boule(I, m, 0.003, lai, Vector3(0, 0.0155, 0))
			else:
				I._part(m, I._box_mesh(Vector3(0.0024, 0.0008, 0.017)), noir, Vector3(0.004, 0.0145, -0.006), Vector3(0, -34, 0))
				I._part(m, I._box_mesh(Vector3(0.0016, 0.0008, 0.023)), noir, Vector3(-0.008, 0.0148, -0.008), Vector3(0, 45, 0))
				I._part(m, _tore(0.0065, 0.0016, 16), lai, Vector3(0, 0.007, -0.043))
				for k8 in range(9):
					I._part(m, _tore(0.0035, 0.0009, 10), lai, Vector3(0.004 * sin(k8 * 0.9), 0.002, -0.052 - k8 * 0.0062), Vector3(0, 0, 90.0 * (k8 % 2)))
			if id != "montre_envers":
				I._part(m, I._cyl(0.031, 0.031, 0.0015, 32), _c(I, Color(0.9, 0.96, 1.0, 0.18), 0.02), Vector3(0, 0.018, 0))
		"canard_mecanique":
			_boule(I, m, 0.055, lai, Vector3(0, 0.055, 0), Vector3(1.4, 0.85, 0.95))
			_boule(I, m, 0.032, lai, Vector3(0.062, 0.115, 0))
			I._part(m, I._cyl(0.018, 0.026, 0.04, 18), lai, Vector3(0.052, 0.09, 0), Vector3(0, 0, -18))
			I._part(m, I._cyl(0.004, 0.014, 0.034, 14), _c(I, CUIVRE, 0.3, 0.9), Vector3(0.104, 0.11, 0), Vector3(0, 0, -96), Vector3(1, 1, 1.4))
			I._part(m, I._cyl(0.002, 0.026, 0.05, 10), lai, Vector3(-0.082, 0.075, 0), Vector3(0, 0, 58), Vector3(0.45, 1, 1))
			for s2 in [-1.0, 1.0]:
				_boule(I, m, 0.0055, noir, Vector3(0.076, 0.123, s2 * 0.024))
				_boule(I, m, 0.035, _c(I, CUIVRE, 0.35, 0.9), Vector3(-0.008, 0.062, s2 * 0.046), Vector3(1.4, 0.75, 0.3))
				for k9 in range(5):
					_boule(I, m, 0.0028, noir, Vector3(-0.042 + k9 * 0.017, 0.062 + 0.012 * sin(k9 * PI / 4.0), s2 * 0.0565))
			I._part(m, I._cyl(0.004, 0.004, 0.03, 10), acier, Vector3(-0.02, 0.11, 0))
			for x9 in [-0.011, 0.011]:
				I._part(m, _tore(0.009, 0.003, 16), acier, Vector3(-0.02 + x9, 0.131, 0), Vector3(90, 0, 0))
		"tasse_tourneuse":
			_boire(I, m, ["tasse", Color(0.9, 0.93, 0.97), Color(0.6, 0.32, 0.1), ""])
			I._part(m, I._box_mesh(Vector3(0.016, 0.022, 0.012)), lai, Vector3(0.066, 0.038, 0))
			I._part(m, I._cyl(0.0014, 0.0014, 0.05, 8), acier, Vector3(0.004, 0.072, 0), Vector3(0, 0, 12))
			_roue(I, m, 0.012, 0.003, 9, lai, 0.094)
		"grille_pain_solaire":
			var bl: StandardMaterial3D = _c(I, Color(0.95, 0.96, 0.97), 0.25)
			I._part(m, I._box_mesh(Vector3(0.24, 0.14, 0.12)), bl, Vector3(0, 0.08, 0))
			for x1 in [-0.12, 0.12]:
				I._part(m, I._cyl(0.06, 0.06, 0.012, 24), bl, Vector3(x1, 0.09, 0), Vector3(0, 0, 90))
			for z1 in [-0.026, 0.026]:
				I._part(m, I._box_mesh(Vector3(0.18, 0.003, 0.02)), noir, Vector3(0, 0.151, z1))
			I._part(m, I._box_mesh(Vector3(0.11, 0.08, 0.014)), _c(I, Color(0.82, 0.55, 0.25), 0.85), Vector3(0, 0.17, 0.026))
			for z2 in [-1.0, 1.0]:
				for x2 in range(4):
					for y2 in range(2):
						I._part(m, I._box_mesh(Vector3(0.048, 0.05, 0.003)), _c(I, Color(0.07, 0.12, 0.34), 0.1, 0.5), Vector3(-0.078 + x2 * 0.052, 0.052 + y2 * 0.054, z2 * 0.0612))
			I._part(m, I._box_mesh(Vector3(0.014, 0.012, 0.03)), noir, Vector3(0.132, 0.1, 0))
		"appareil_holo":
			I._part(m, I._box_mesh(Vector3(0.13, 0.085, 0.05)), _c(I, Color(0.25, 0.28, 0.42), 0.3, 0.5), Vector3(0, 0.045, 0))
			I._part(m, I._cyl(0.034, 0.034, 0.035, 28), acier, Vector3(0, 0.045, 0.04), Vector3(90, 0, 0))
			I._part(m, I._cyl(0.026, 0.026, 0.004, 28), _c(I, Color(0.4, 0.95, 1.0), 0.05, 0.1, 1.5), Vector3(0, 0.045, 0.058), Vector3(90, 0, 0))
			I._part(m, I._cyl(0.009, 0.009, 0.012, 14), _c(I, Color(1.0, 0.4, 0.7), 0.3, 0.0, 0.6), Vector3(0.042, 0.092, 0))
			for kg in range(5):
				_boule(I, m, 0.014, _c(I, Color(0.4, 0.95, 0.45, 0.6), 0.05), Vector3(-0.05 + kg * 0.024, 0.088 - (kg % 2) * 0.02, 0.02), Vector3(1.1, 0.6, 0.8))
		"puce_holo":
			I._part(m, I._box_mesh(Vector3(0.03, 0.004, 0.03)), _c(I, Color(0.12, 0.2, 0.3), 0.15, 0.4), Vector3(0, 0.002, 0))
			I._part(m, I._box_mesh(Vector3(0.018, 0.002, 0.018)), _c(I, Color(0.4, 1.0, 0.95), 0.1, 0.0, 1.8), Vector3(0, 0.0048, 0))
			for kh in range(5):
				for sh in [-1.0, 1.0]:
					I._part(m, I._box_mesh(Vector3(0.005, 0.0014, 0.0022)), _c(I, OR, 0.25, 1.0), Vector3(sh * 0.0172, 0.0012, -0.011 + kh * 0.0055))
			I._part(m, I._cyl(0.02, 0.006, 0.035, 20), _c(I, Color(0.4, 1.0, 0.95, 0.14), 0.3, 0.0, 0.8), Vector3(0, 0.024, 0))
		"badge_visiteur":
			I._part(m, I._cyl(0.034, 0.034, 0.006, 32), _c(I, Color(0.2, 0.22, 0.5), 0.2, 0.4), Vector3(0, 0.003, 0))
			I._part(m, _tore(0.033, 0.0026, 36), _c(I, Color(0.5, 0.9, 1.0), 0.2, 0.0, 1.5), Vector3(0, 0.006, 0))
			for ki in range(5):
				_boule(I, m, 0.0045, _c(I, Color(0.9, 0.97, 1.0), 0.2, 0.0, 1.4), Vector3(-0.018 + ki * 0.009, 0.0065, 0.004 * sin(ki * 2.2)), Vector3(1, 0.3, 1))
		_:
			return false
	return true


# =================================================================== les curiosités et les souvenirs

static func _curiosite(I, m: Node3D, id: String) -> bool:
	var bois: StandardMaterial3D = _c(I, BOIS, 0.65)
	var oro: StandardMaterial3D = _c(I, OR, 0.2, 1.0)
	var cuir: StandardMaterial3D = _c(I, CUIR, 0.75)
	var noir: StandardMaterial3D = _c(I, Color(0.07, 0.07, 0.08), 0.6)
	var arg: StandardMaterial3D = _c(I, ARGENT, 0.2, 0.95)
	var rouge: StandardMaterial3D = _c(I, Color(0.7, 0.07, 0.06), 0.65)
	match id:
		"boite_a_rien":
			I._part(m, I._box_mesh(Vector3(0.14, 0.07, 0.1)), bois, Vector3(0, 0.035, 0))
			I._part(m, I._box_mesh(Vector3(0.148, 0.018, 0.108)), _c(I, BOIS.darkened(0.25), 0.55), Vector3(0, 0.079, 0))
			for x in [-0.055, 0.055]:
				I._part(m, I._box_mesh(Vector3(0.012, 0.09, 0.11)), _c(I, LAITON, 0.3, 0.9), Vector3(x, 0.045, 0))
			I._part(m, I._box_mesh(Vector3(0.07, 0.024, 0.002)), _c(I, T_BLANC, 0.8), Vector3(0, 0.04, 0.0508))
			_mot_rien(I, m, Vector3(0, 0.04, 0.0522))
		"lunettes_kaleido":
			for s in [-1.0, 1.0]:
				I._part(m, _tore(0.024, 0.0035, 28), _c(I, LAITON, 0.28, 0.9), Vector3(s * 0.032, 0.027, 0), Vector3(90, 0, 0))
				for k in range(6):
					I._part(m, I._cyl(0.0, 0.0115, 0.022, 3), _c(I, Color.from_hsv(k / 6.0, 0.75, 1.0, 0.8), 0.05, 0.0, 0.25), Vector3(s * 0.032 + cos(k * PI / 3.0) * 0.011, 0.027 + sin(k * PI / 3.0) * 0.011, 0), Vector3(0, 0, k * 60.0 + 90.0), Vector3(1, 1, 0.16))
				I._part(m, I._box_mesh(Vector3(0.004, 0.005, 0.12)), _c(I, LAITON, 0.28, 0.9), Vector3(s * 0.058, 0.032, -0.06))
				I._part(m, I._box_mesh(Vector3(0.004, 0.02, 0.006)), _c(I, LAITON, 0.28, 0.9), Vector3(s * 0.058, 0.024, -0.12), Vector3(20, 0, 0))
			I._part(m, I._cyl(0.003, 0.003, 0.018, 8), _c(I, LAITON, 0.28, 0.9), Vector3(0, 0.031, 0), Vector3(0, 0, 90))
		"chaussettes_vapeur":
			for s1 in [-1.0, 1.0]:
				var la: StandardMaterial3D = _c(I, Color(0.55, 0.16, 0.14), 0.95)
				I._part(m, I._cyl(0.036, 0.032, 0.16, 20), la, Vector3(s1 * 0.05, 0.11, -0.02))
				_boule(I, m, 0.035, la, Vector3(s1 * 0.05, 0.034, -0.018), Vector3(1, 0.95, 1.05))
				_boule(I, m, 0.034, la, Vector3(s1 * 0.05, 0.03, 0.04), Vector3(1, 0.85, 1.9))
				for y in [0.15, 0.168, 0.186]:
					I._part(m, _tore(0.0355, 0.0035, 24), _c(I, Color(0.92, 0.86, 0.72), 0.95), Vector3(s1 * 0.05, y, -0.02))
				I._part(m, I._cyl(0.013, 0.013, 0.035, 16), _c(I, CUIVRE, 0.3, 0.9), Vector3(s1 * 0.096, 0.075, -0.02))
				I._part(m, I._cyl(0.004, 0.004, 0.03, 10), _c(I, CUIVRE, 0.3, 0.9), Vector3(s1 * 0.1, 0.105, -0.02))
		"sifflet_muet", "sifflet_compagnons":
			var os: StandardMaterial3D = _c(I, Color(0.9, 0.85, 0.7), 0.5) if id == "sifflet_compagnons" else arg
			I._part(m, I._cyl(0.014, 0.014, 0.02, 24), os, Vector3(0, 0.016, 0), Vector3(90, 0, 0))
			I._part(m, I._box_mesh(Vector3(0.04, 0.011, 0.018)), os, Vector3(0.026, 0.0235, 0))
			I._part(m, I._box_mesh(Vector3(0.007, 0.004, 0.012)), noir, Vector3(0.014, 0.0285, 0))
			I._part(m, _tore(0.006, 0.0014, 14), os, Vector3(-0.018, 0.016, 0), Vector3(90, 0, 0))
			if id == "sifflet_compagnons":
				for k1 in range(4):
					_boule(I, m, 0.0026, _c(I, ENCRE, 0.8), Vector3(cos(k1 * 1.57 + 0.7) * 0.0085, 0.016 + sin(k1 * 1.57 + 0.7) * 0.0085, 0.0102), Vector3(1, 1, 0.3))
			else:
				I._part(m, I._box_mesh(Vector3(0.026, 0.0024, 0.0008)), rouge, Vector3(0, 0.016, 0.0104), Vector3(0, 0, 45))
		"clochette_argent", "clochette_cochon", "grelot_tanuki":
			var mt: StandardMaterial3D = arg if id == "clochette_argent" else (_c(I, LAITON, 0.25, 0.95) if id == "clochette_cochon" else _c(I, CUIVRE, 0.3, 0.9))
			var ru: StandardMaterial3D = _c(I, Color(0.25, 0.55, 0.2), 0.8) if id == "clochette_cochon" else rouge
			if id == "grelot_tanuki":
				_boule(I, m, 0.022, mt, Vector3(0, 0.022, 0))
				I._part(m, _tore(0.0222, 0.0014, 28), mt, Vector3(0, 0.022, 0))
				I._part(m, I._box_mesh(Vector3(0.032, 0.0035, 0.046)), noir, Vector3(0, 0.006, 0), Vector3.ZERO, Vector3(1, 1, 0.12))
			else:
				I._part(m, I._cyl(0.013, 0.027, 0.036, 28), mt, Vector3(0, 0.026, 0))
				_boule(I, m, 0.013, mt, Vector3(0, 0.044, 0))
				I._part(m, _tore(0.0265, 0.0025, 30), mt, Vector3(0, 0.009, 0))
				_boule(I, m, 0.0065, mt, Vector3(0, 0.008, 0))
			I._part(m, _tore(0.0055, 0.0015, 14), mt, Vector3(0, 0.048 if id == "grelot_tanuki" else 0.06, 0), Vector3(90, 0, 0))
			for s2 in [-1.0, 1.0]:
				if id == "clochette_argent":
					continue
				I._part(m, I._box_mesh(Vector3(0.03, 0.001, 0.008)), ru, Vector3(s2 * 0.016, 0.056, 0), Vector3(0, s2 * 15.0, s2 * -28.0))
				I._part(m, _tore(0.008, 0.002, 14), ru, Vector3(s2 * 0.009, 0.066, 0), Vector3(90, 0, 0), Vector3(1.2, 1, 0.8))
		"oreilles_renard":
			for k2 in range(17):
				var a2: float = PI * k2 / 16.0
				_boule(I, m, 0.0065, noir, Vector3(cos(a2) * 0.085, sin(a2) * 0.1, 0))
			for s3 in [-1.0, 1.0]:
				var roux: StandardMaterial3D = _c(I, Color(0.8, 0.36, 0.1), 0.95)
				I._part(m, I._cyl(0.012, 0.034, 0.055, 4), roux, Vector3(s3 * 0.048, 0.112, 0), Vector3(0, 0, s3 * -16.0), Vector3(1, 1, 0.42))
				I._part(m, I._cyl(0.0, 0.0125, 0.026, 4), noir, Vector3(s3 * 0.0592, 0.15, 0), Vector3(0, 0, s3 * -16.0), Vector3(1, 1, 0.42))
				I._part(m, I._cyl(0.004, 0.02, 0.045, 4), _c(I, Color(0.95, 0.88, 0.78), 0.95), Vector3(s3 * 0.048, 0.11, 0.0075), Vector3(0, 0, s3 * -16.0), Vector3(1, 1, 0.42))
		"coupe_course":
			I._part(m, I._cyl(0.045, 0.055, 0.02, 28), bois, Vector3(0, 0.01, 0))
			I._part(m, I._cyl(0.012, 0.02, 0.06, 20), bois, Vector3(0, 0.05, 0))
			_boule(I, m, 0.014, bois, Vector3(0, 0.082, 0), Vector3(1.2, 0.7, 1.2))
			I._part(m, I._cyl(0.056, 0.018, 0.09, 28), bois, Vector3(0, 0.13, 0))
			I._part(m, _tore(0.055, 0.004, 32), _c(I, BOIS.lightened(0.25), 0.5), Vector3(0, 0.175, 0))
			for s4 in [-1.0, 1.0]:
				I._part(m, _tore(0.024, 0.0045, 22), bois, Vector3(s4 * 0.06, 0.135, 0), Vector3(90, 0, 0))
			# le lapin qui court, en clair
			var cl: StandardMaterial3D = _c(I, Color(0.86, 0.72, 0.5), 0.7)
			_boule(I, m, 0.014, cl, Vector3(-0.004, 0.135, 0.037), Vector3(1.4, 0.7, 0.4))
			_boule(I, m, 0.008, cl, Vector3(0.017, 0.143, 0.037), Vector3(1, 0.9, 0.5))
			for z4 in [0.0, 0.006]:
				_boule(I, m, 0.008, cl, Vector3(0.009 - z4, 0.155, 0.039), Vector3(0.8, 1.2, 0.3))
		"corde_chanvre":
			for k3 in range(5):
				I._part(m, _tore(0.09 - (k3 % 2) * 0.006, 0.0105, 36), _c(I, Color(0.72, 0.58, 0.36) if k3 % 2 else Color(0.66, 0.52, 0.31), 0.98), Vector3(0, 0.0105 + k3 * 0.0165, 0), Vector3(1.5 * sin(k3 * 2.0), 0, 1.5 * cos(k3 * 2.0)))
			for k4 in range(4):
				_boule(I, m, 0.0115, _c(I, Color(0.72, 0.58, 0.36), 0.98), Vector3(0.1 + k4 * 0.012, 0.0115, 0.01 + k4 * 0.006), Vector3(1.1, 0.95, 0.95))
		"attrape_reves":
			I._part(m, _tore(0.085, 0.006, 40), bois, Vector3(0, 0.2, 0), Vector3(90, 0, 0))
			for r5 in [[8, 0.0], [8, 0.4]]:
				for k5 in range(8):
					var a5: float = TAU * k5 / 8.0 + float(r5[1])
					var b5: float = TAU * (k5 + 3) / 8.0 + float(r5[1])
					var p5 := Vector3(cos(a5), sin(a5), 0) * 0.082
					var q5 := Vector3(cos(b5), sin(b5), 0) * 0.082
					I._part(m, I._cyl(0.0008, 0.0008, p5.distance_to(q5), 5), _c(I, Color(0.9, 0.84, 0.68), 0.9), (p5 + q5) * 0.5 + Vector3(0, 0.2, 0), Vector3(0, 0, rad_to_deg(atan2(q5.y - p5.y, q5.x - p5.x)) - 90.0))
			_boule(I, m, 0.0055, _c(I, Color(0.1, 0.55, 0.6), 0.2), Vector3(0, 0.2, 0))
			for x5 in [-0.05, 0.0, 0.05]:
				var yb: float = 0.2 - sqrt(0.085 * 0.085 - x5 * x5)
				_boule(I, m, 0.0048, _c(I, Color(0.75, 0.15, 0.1), 0.3), Vector3(x5, yb - 0.012, 0))
				_plume(I, m, Color(0.85, 0.8, 0.7), Color(0.4, 0.25, 0.15), 0.09, Vector3(x5, yb - 0.058, 0), Vector3(90, 0, -90))
		"peinture_clan":
			var pts := PackedVector2Array()
			for k6 in range(16):
				pts.append(Vector2(cos(k6 * TAU / 16.0) * 0.13, sin(k6 * TAU / 16.0) * 0.1) * (1.0 + 0.09 * sin(k6 * 3.7)))
			_plaque(I, m, pts, 0.026, _c(I, Color(0.6, 0.56, 0.5), 0.95))
			var oc: StandardMaterial3D = _c(I, Color(0.62, 0.2, 0.07), 0.95)
			_boule(I, m, 0.019, oc, Vector3(0, 0.0262, -0.042), Vector3(1, 0.05, 1.1))
			for b6 in [[Vector3(0, 0, 0.004), 0.06, 90.0], [Vector3(-0.022, 0, -0.012), 0.045, 25.0], [Vector3(0.022, 0, -0.012), 0.045, -25.0], [Vector3(-0.013, 0, 0.052), 0.05, 72.0], [Vector3(0.013, 0, 0.052), 0.05, 108.0]]:
				I._part(m, I._box_mesh(Vector3(b6[1], 0.0012, 0.011)), oc, (b6[0] as Vector3) + Vector3(0, 0.0266, 0), Vector3(0, b6[2], 0))
			for k7 in range(5):
				_boule(I, m, 0.0045, _c(I, T_BLANC, 0.95), Vector3(-0.085 + k7 * 0.008, 0.0264, 0.03 - k7 * 0.017), Vector3(1, 0.1, 1))
		"des_pipes":
			for k8 in range(3):
				var o := Vector3([-0.022, 0.018, -0.002][k8], 0.0085, [0.004, 0.01, -0.022][k8])
				var n := Node3D.new()
				n.position = o
				n.rotation_degrees = Vector3(0, k8 * 41.0, 0)
				m.add_child(n)
				I._part(n, I._box_mesh(Vector3(0.017, 0.017, 0.017)), _c(I, Color(0.93, 0.88, 0.75), 0.4), Vector3.ZERO)
				for q8 in [[-1, -1], [1, -1], [-1, 1], [1, 1], [-1, 0], [1, 0]]:
					_boule(I, n, 0.0014, noir, Vector3(q8[0] * 0.0046, 0.0085, q8[1] * 0.005), Vector3(1, 0.4, 1))
					_boule(I, n, 0.0014, noir, Vector3(q8[0] * 0.0046, q8[1] * 0.005, 0.0085), Vector3(1, 1, 0.4))
		"bourse_lestrange":
			_boule(I, m, 0.055, rouge, Vector3(0, 0.046, 0), Vector3(1.05, 0.9, 1.0))
			I._part(m, I._cyl(0.034, 0.018, 0.028, 18), rouge, Vector3(0, 0.108, 0))
			I._part(m, _tore(0.0205, 0.0035, 22), oro, Vector3(0, 0.095, 0))
			_boule(I, m, 0.012, noir, Vector3(0, 0.05, 0.053), Vector3(0.8, 1.0, 0.3))
			for k9 in range(8):
				var s9: float = -1.0 if k9 < 4 else 1.0
				I._part(m, I._cyl(0.001, 0.001, 0.02, 5), noir, Vector3(s9 * 0.015, 0.042 + (k9 % 4) * 0.006, 0.0525), Vector3(0, 0, s9 * (55.0 + (k9 % 4) * 18.0)))
		"graines":
			_boule(I, m, 0.04, _c(I, Color(0.82, 0.72, 0.52), 0.98), Vector3(0, 0.036, 0), Vector3(1, 0.95, 0.8))
			I._part(m, I._cyl(0.03, 0.02, 0.025, 16), _c(I, Color(0.82, 0.72, 0.52), 0.98), Vector3(0, 0.08, 0))
			for ka in range(12):
				_boule(I, m, 0.0048, _c(I, Color(0.2, 0.18, 0.17) if ka % 3 else Color(0.85, 0.82, 0.75), 0.6), Vector3(cos(ka * 2.4) * (0.008 + 0.005 * (ka % 4)), 0.092, sin(ka * 2.4) * (0.008 + 0.005 * (ka % 4))) if ka < 7 else Vector3(0.045 + 0.011 * (ka - 7), 0.003, 0.02 * sin(ka * 3.0)), Vector3(1.4, 0.5, 0.8))
		"poing_fer":
			for kb in range(4):
				I._part(m, _tore(0.0135, 0.0045, 20), _c(I, Color(0.3, 0.3, 0.33), 0.35, 0.9), Vector3(-0.036 + kb * 0.024, 0.03, 0), Vector3(90, 0, 0))
			I._part(m, I._box_mesh(Vector3(0.09, 0.012, 0.012)), _c(I, Color(0.3, 0.3, 0.33), 0.35, 0.9), Vector3(0, 0.007, 0))
			for kc in range(3):
				I._part(m, I._cyl(0.0, 0.007, 0.034, 12), _c(I, Color(0.88, 0.8, 0.55), 0.35), Vector3(-0.024 + kc * 0.024, 0.062, 0))
		"ceinture_champion":
			for kd in range(28):
				var ad: float = TAU * kd / 28.0
				I._part(m, I._box_mesh(Vector3(0.034, 0.065, 0.006)), cuir, Vector3(cos(ad) * 0.14, 0.0325, sin(ad) * 0.11), Vector3(0, -rad_to_deg(ad) + 90.0, 0))
				if kd % 2:
					_boule(I, m, 0.006, oro, Vector3(cos(ad) * 0.144, 0.0325, sin(ad) * 0.114))
			I._part(m, I._cyl(0.05, 0.05, 0.01, 32), oro, Vector3(0, 0.045, 0.114), Vector3(90, 0, 0))
			_boule(I, m, 0.024, _c(I, LAITON, 0.25, 0.95), Vector3(0, 0.043, 0.122), Vector3(1.1, 0.95, 0.6))
			for ke in range(4):
				_boule(I, m, 0.0085, _c(I, LAITON, 0.25, 0.95), Vector3(-0.019 + ke * 0.0127, 0.057, 0.13))
		"tricorne_or", "chapeau_baron":
			var tri: bool = id == "tricorne_or"
			var fe: StandardMaterial3D = noir if tri else _c(I, Color(0.33, 0.12, 0.42), 0.9)
			_boule(I, m, 0.095, fe, Vector3(0, 0.06, 0), Vector3(1, 0.95, 1.08) if not tri else Vector3(0.95, 0.95, 0.95))
			if tri:
				# un bord en trois pointes, replié contre la calotte entre les pointes, galonné d'or
				I._part(m, _bord_tricorne(), _double(fe), Vector3.ZERO)
				var avf: Vector3 = _tricorne_pt(1.0, 0.0)
				for kf in range(1, 61):
					var ptf: Vector3 = _tricorne_pt(1.0, TAU * kf / 60.0)
					_troncon(I, m, 0.0042, oro, avf, ptf)
					avf = ptf
				I._part(m, _tore(0.0925, 0.004, 40), oro, Vector3(0, 0.05, 0))
				_plume(I, m, Color(0.75, 0.05, 0.05), Color(0.4, 0.02, 0.02), 0.26, Vector3(-0.06, 0.14, 0.05), Vector3(0, 25, 150))
			else:
				I._part(m, I._cyl(0.205, 0.205, 0.008, 40), fe, Vector3(0, 0.008, 0), Vector3(3, 0, 0))
				I._part(m, _tore(0.203, 0.0045, 44), oro, Vector3(0, 0.009, 0), Vector3(3, 0, 0))
				I._part(m, _tore(0.0965, 0.007, 36), oro, Vector3(0, 0.028, 0), Vector3.ZERO, Vector3(1, 1, 1.08))
				_plume(I, m, T_BLANC, T_BLANC, 0.42, Vector3(-0.1, 0.12, 0.06), Vector3(0, 20, 160))
		"obole":
			I._part(m, I._cyl(0.013, 0.013, 0.0025, 28), _c(I, Color(0.5, 0.34, 0.16), 0.45, 0.85), Vector3(0, 0.00125, 0))
			I._part(m, _tore(0.012, 0.0011, 28), _c(I, Color(0.42, 0.28, 0.13), 0.45, 0.85), Vector3(0, 0.0025, 0))
			_boule(I, m, 0.0055, _c(I, Color(0.68, 0.48, 0.24), 0.35, 0.9), Vector3(0, 0.0026, 0.002), Vector3(1, 0.14, 0.4))
			I._part(m, I._box_mesh(Vector3(0.0007, 0.0008, 0.009)), _c(I, Color(0.68, 0.48, 0.24), 0.35, 0.9), Vector3(0.001, 0.0028, -0.002))
		"lettre":
			I._part(m, I._box_mesh(Vector3(0.16, 0.007, 0.11)), _c(I, Color(0.93, 0.88, 0.76), 0.92), Vector3(0, 0.0035, 0))
			for s5 in [-1.0, 1.0]:
				I._part(m, I._box_mesh(Vector3(0.1, 0.0012, 0.0016)), _c(I, Color(0.7, 0.62, 0.48), 0.9), Vector3(s5 * 0.04, 0.0074, -0.022), Vector3(0, s5 * 34.0, 0))
			I._part(m, I._cyl(0.013, 0.015, 0.005, 20), rouge, Vector3(0, 0.0095, 0.006))
		"chapelet_soleil":
			for kg in range(30):
				var ag: float = TAU * kg / 30.0
				_boule(I, m, 0.0052, _c(I, Color(0.8, 0.62, 0.4), 0.45), Vector3(cos(ag) * 0.055, 0.0052, sin(ag) * 0.045))
			for kh in range(3):
				_boule(I, m, 0.0052, _c(I, Color(0.8, 0.62, 0.4), 0.45), Vector3(0, 0.0052, 0.055 + kh * 0.0105))
			I._part(m, I._cyl(0.011, 0.011, 0.003, 24), oro, Vector3(0, 0.004, 0.097))
			for ki in range(8):
				I._part(m, I._cyl(0.0, 0.0035, 0.01, 4), oro, Vector3(cos(ki * PI / 4.0) * 0.015, 0.004, 0.097 + sin(ki * PI / 4.0) * 0.015), Vector3(0, -ki * 45.0, -90), Vector3(0.5, 1, 1))
		"corne_or":
			for kj in range(22):
				var tj: float = kj / 21.0
				var aj: float = tj * 4.6
				var rj: float = 0.105 * (1.0 - tj * 0.55)
				_boule(I, m, 0.034 * (1.0 - tj * 0.85), oro, Vector3(cos(aj) * rj, 0.036 + sin(aj) * rj + 0.07, tj * 0.05))
			I._part(m, I._box_mesh(Vector3(0.16, 0.022, 0.09)), _c(I, Color(0.1, 0.07, 0.07), 0.3), Vector3(0.02, 0.011, 0.02))
		"flamme_eternelle":
			var cr: StandardMaterial3D = _c(I, Color(0.85, 0.95, 1.0, 0.35), 0.03)
			I._part(m, I._cyl(0.035, 0.045, 0.012, 28), cr, Vector3(0, 0.006, 0))
			I._part(m, I._cyl(0.008, 0.012, 0.045, 16), cr, Vector3(0, 0.034, 0))
			I._part(m, I._cyl(0.055, 0.014, 0.05, 32), cr, Vector3(0, 0.08, 0))
			for kk in range(5):
				_boule(I, m, 0.024 - kk * 0.0042, _c(I, Color(1.0, 0.6 + kk * 0.08, 0.12 + kk * 0.1, 0.85), 0.4, 0.0, 2.2), Vector3(sin(kk * 1.4) * 0.004, 0.1 + kk * 0.02, 0), Vector3(1, 1.35, 1))
		"lanterne_braise":
			var fe2: StandardMaterial3D = _c(I, FER, 0.45, 0.8)
			I._part(m, I._cyl(0.042, 0.046, 0.014, 6), fe2, Vector3(0, 0.007, 0))
			I._part(m, I._cyl(0.038, 0.038, 0.09, 6), _c(I, Color(1.0, 0.7, 0.4, 0.22), 0.05), Vector3(0, 0.058, 0))
			for kl in range(6):
				I._part(m, I._cyl(0.0028, 0.0028, 0.09, 6), fe2, Vector3(cos(kl * PI / 3.0) * 0.038, 0.058, sin(kl * PI / 3.0) * 0.038))
			I._part(m, I._cyl(0.012, 0.047, 0.032, 6), fe2, Vector3(0, 0.118, 0))
			I._part(m, _tore(0.017, 0.0024, 20), fe2, Vector3(0, 0.15, 0), Vector3(90, 0, 0))
			for km in range(4):
				_boule(I, m, 0.017 - km * 0.0035, _c(I, Color(1.0, 0.36 + km * 0.14, 0.06), 0.4, 0.0, 2.6), Vector3(sin(km * 1.7) * 0.003, 0.034 + km * 0.014, 0), Vector3(1, 1.4, 1))
		"banniere_gobelin":
			I._part(m, I._cyl(0.012, 0.015, 0.95, 8), bois, Vector3(0, 0.475, 0), Vector3(0, 0, 2))
			var pg := PackedVector2Array([Vector2(0, -0.42), Vector2(0.34, -0.4), Vector2(0.31, -0.2), Vector2(0.36, -0.06), Vector2(0.27, -0.1), Vector2(0.22, 0.02), Vector2(0.14, -0.05), Vector2(0.08, 0.01), Vector2(0, -0.03)])
			var dr := Node3D.new()
			dr.position = Vector3(-0.005, 0.49, 0.012)
			dr.rotation_degrees = Vector3(90, 0, 0)
			m.add_child(dr)
			_plaque(I, dr, pg, 0.004, _c(I, Color(0.55, 0.08, 0.06), 0.98))
			_plaque(I, dr, PackedVector2Array([Vector2(0.1, -0.33), Vector2(0.24, -0.34), Vector2(0.185, -0.12), Vector2(0.155, -0.13)]), 0.007, _c(I, Color(0.9, 0.86, 0.72), 0.95), -0.0015)
			for yn in [0.88, 0.55]:
				_boule(I, m, 0.008, _c(I, FER, 0.4, 0.8), Vector3(0.006, yn, 0.018))
		"scarabee":
			var fa: StandardMaterial3D = _c(I, Color(0.05, 0.42, 0.62), 0.12)
			_boule(I, m, 0.028, fa, Vector3(0, 0.008, -0.004), Vector3(0.85, 0.5, 1.15))
			_boule(I, m, 0.017, fa, Vector3(0, 0.009, 0.026), Vector3(1.1, 0.6, 0.8))
			I._part(m, I._box_mesh(Vector3(0.0012, 0.003, 0.044)), oro, Vector3(0, 0.0212, -0.012))
			I._part(m, I._box_mesh(Vector3(0.04, 0.003, 0.0012)), oro, Vector3(0, 0.019, 0.012))
			for s6 in [-1.0, 1.0]:
				for k0 in range(3):
					I._part(m, I._cyl(0.0018, 0.0026, 0.02, 6), fa, Vector3(s6 * 0.029, 0.005, 0.02 - k0 * 0.02), Vector3(0, (k0 - 1) * 28.0 * s6, s6 * 75.0))
		"jarre_pluie":
			var bj: StandardMaterial3D = _c(I, Color(0.1, 0.38, 0.62), 0.5)
			_boule(I, m, 0.085, bj, Vector3(0, 0.082, 0), Vector3(1, 0.98, 1))
			I._part(m, I._cyl(0.055, 0.042, 0.045, 28), bj, Vector3(0, 0.17, 0))
			I._part(m, _tore(0.054, 0.007, 32), _c(I, Color(0.9, 0.8, 0.55), 0.6), Vector3(0, 0.19, 0))
			for s7 in [-1.0, 1.0]:
				I._part(m, _tore(0.02, 0.006, 24), _c(I, Color(0.9, 0.8, 0.55), 0.6), Vector3(s7 * 0.032, 0.1, 0.074), Vector3(78, s7 * 20.0, 0))
				_boule(I, m, 0.009, _c(I, Color(0.05, 0.05, 0.06), 0.3), Vector3(s7 * 0.032, 0.1, 0.079))
				I._part(m, I._cyl(0.0065, 0.0, 0.034, 8), _c(I, T_BLANC, 0.4), Vector3(s7 * 0.017, 0.045, 0.079), Vector3(-14, 0, 0))
			I._part(m, I._box_mesh(Vector3(0.06, 0.01, 0.012)), _c(I, Color(0.7, 0.14, 0.08), 0.6), Vector3(0, 0.066, 0.083))
		"conque", "coquillage_chanteur":
			var cq: Color = Color(0.96, 0.72, 0.68) if id == "conque" else Color(0.88, 0.9, 0.94)
			for kn in range(26):
				var tn: float = kn / 25.0
				var an: float = tn * 13.0
				var rn: float = 0.042 * pow(1.0 - tn, 1.25)
				_boule(I, m, rn * 0.95 + 0.003, _c(I, cq.lerp(T_BLANC, snappedf(0.5 + 0.5 * sin(kn * 1.3), 0.25)), 0.2, 0.1 if id == "conque" else 0.35), Vector3(-0.05 + tn * 0.15, 0.045 + cos(an) * rn * 0.35, sin(an) * rn * 0.35), Vector3(0.75, 1, 1))
			_boule(I, m, 0.036, _c(I, Color(0.95, 0.5, 0.5) if id == "conque" else Color(0.75, 0.85, 0.98), 0.12, 0.2), Vector3(-0.062, 0.042, 0.02), Vector3(1.3, 0.95, 0.5))
		"moustique":
			I._part(m, I._cyl(0.022, 0.022, 0.05, 20), _c(I, Color(0.72, 0.52, 0.28, 0.25), 0.35), Vector3(0, 0.036, 0))
			_boule(I, m, 0.034, _c(I, Color(0.72, 0.5, 0.26, 0.3), 0.4), Vector3(0, 0.032, 0), Vector3(1, 0.9, 1))
			I._part(m, I._cyl(0.014, 0.011, 0.018, 10), _c(I, VERT, 0.8), Vector3(0, 0.07, 0))
			_boule(I, m, 0.0045, noir, Vector3(0, 0.036, 0.006), Vector3(1.7, 0.8, 0.8))
			for s8 in [-1.0, 1.0]:
				_boule(I, m, 0.006, _c(I, Color(0.9, 0.95, 1.0, 0.6), 0.1), Vector3(-0.002, 0.041, 0.006 + s8 * 0.005), Vector3(0.7, 0.1, 1.2))
		"perle_azur":
			_boule(I, m, 0.011, _c(I, Color(0.06, 0.12, 0.42), 0.06, 0.45), Vector3(0, 0.011, 0.03))
			I._part(m, I._cyl(0.0035, 0.006, 0.006, 14), arg, Vector3(0, 0.0125, 0.0185), Vector3(-90, 0, 0))
			for ko in range(40):
				var ao: float = TAU * ko / 40.0
				_boule(I, m, 0.0014, arg, Vector3(cos(ao) * 0.042, 0.0014, -0.03 + sin(ao) * 0.05 * (0.92 + 0.08 * sin(ao * 3.0))))
		_:
			return false
	return true


static func _mot_rien(I, m: Node3D, p: Vector3) -> void:
	# R I E N, en petits bâtons
	var en: StandardMaterial3D = _c(I, ENCRE, 0.8)
	var h: float = 0.014
	var x: float = -0.024
	for tr in [
		[0.0, 0.0, 0.002, h, 0.0], [0.004, 0.006, 0.008, 0.002, 0.0], [0.004, 0.0005, 0.008, 0.002, 0.0], [0.0075, 0.0032, 0.002, 0.007, 0.0], [0.005, -0.0035, 0.002, 0.009, 32.0],
		[0.016, 0.0, 0.002, h, 0.0],
		[0.024, 0.0, 0.002, h, 0.0], [0.028, 0.006, 0.008, 0.002, 0.0], [0.0275, 0.0, 0.006, 0.002, 0.0], [0.028, -0.006, 0.008, 0.002, 0.0],
		[0.039, 0.0, 0.002, h, 0.0], [0.0435, 0.0, 0.002, 0.0155, 32.0], [0.048, 0.0, 0.002, h, 0.0]]:
		I._part(m, I._box_mesh(Vector3(tr[2], tr[3], 0.0008)), en, p + Vector3(x + float(tr[0]), tr[1], 0), Vector3(0, 0, tr[4]))


# =================================================================== à manger

static func _manger(I, m: Node3D, id: String) -> bool:
	var ass: StandardMaterial3D = _c(I, T_BLANC, 0.25)
	match id:
		"galette_sarrasin":
			_assiette(I, m, ass, 0.115)
			I._part(m, I._box_mesh(Vector3(0.14, 0.007, 0.14)), _c(I, Color(0.4, 0.26, 0.15), 0.8), Vector3(0, 0.017, 0), Vector3(0, 45, 0))
			for k in range(4):
				var ak: float = k * PI / 2.0
				I._part(m, I._box_mesh(Vector3(0.075, 0.005, 0.045)), _c(I, Color(0.34, 0.21, 0.12), 0.8), Vector3(cos(ak) * 0.05, 0.022, sin(ak) * 0.05), Vector3(0, -k * 90.0 + 90.0, 6))
			_boule(I, m, 0.03, _c(I, Color(0.98, 0.97, 0.93), 0.3), Vector3(0, 0.0225, 0), Vector3(1.1, 0.16, 1))
			_boule(I, m, 0.013, _c(I, Color(1.0, 0.68, 0.08), 0.15), Vector3(0.002, 0.027, 0), Vector3(1, 0.65, 1))
		"sardines_grillees", "brochette_poisson":
			var br: bool = id == "brochette_poisson"
			if not br:
				_assiette(I, m, _c(I, Color(0.3, 0.45, 0.62), 0.25), 0.13)
			for k1 in range(3 if br else 6):
				var pz: float = 0.0 if br else -0.055 + k1 * 0.022
				var px: float = -0.055 + k1 * 0.06 if br else 0.004 * sin(k1 * 2.0)
				var y1: float = 0.02 if br else 0.022
				_boule(I, m, 0.012 if not br else 0.014, _c(I, Color(0.62, 0.6, 0.55), 0.25, 0.5), Vector3(px, y1, pz), Vector3(4.0 if not br else 2.2, 0.75, 0.8))
				for k2 in range(3):
					I._part(m, I._box_mesh(Vector3(0.0025, 0.0012, 0.013)), _c(I, Color(0.16, 0.1, 0.06), 0.8), Vector3(px - 0.016 + k2 * 0.015, y1 + 0.0085, pz), Vector3(0, 15, 0))
				I._part(m, I._cyl(0.013, 0.002, 0.017, 4), _c(I, Color(0.5, 0.48, 0.44), 0.4, 0.4), Vector3(px - (0.052 if not br else 0.034), y1, pz), Vector3(0, 0, 90), Vector3(1, 1, 0.25))
			if br:
				I._part(m, I._cyl(0.0025, 0.0025, 0.3, 8), _c(I, Color(0.78, 0.68, 0.4), 0.7), Vector3(0.02, 0.02, 0), Vector3(0, 0, 90))
			else:
				I._part(m, I._cyl(0.02, 0.02, 0.006, 20), _c(I, Color(0.98, 0.86, 0.2), 0.45), Vector3(0.08, 0.017, 0.045), Vector3(12, 0, 0))
		"dattes", "chouquettes", "fraises_lampes":
			_assiette(I, m, _c(I, Color(0.7, 0.42, 0.24), 0.6) if id == "dattes" else ass, 0.09)
			for k3 in range(11):
				var a3: float = k3 * 2.4
				var p3: Vector3 = Vector3(cos(a3), 0, sin(a3)) * 0.052 * sqrt((k3 % 8) / 8.0) + Vector3(0, 0.024 + (0.018 if k3 >= 8 else 0.0), 0)
				if id == "dattes":
					_boule(I, m, 0.0105, _c(I, Color(0.3, 0.14, 0.06), 0.2), p3, Vector3(1.0 + 0.7 * (k3 % 2), 0.85, 1.7 - 0.7 * (k3 % 2)))
				elif id == "chouquettes":
					_boule(I, m, 0.018, _c(I, Color(0.86, 0.6, 0.28), 0.75), p3, Vector3(1, 0.8, 1))
					for k4 in range(4):
						_boule(I, m, 0.0026, _c(I, Color(1, 1, 1), 0.4), p3 + Vector3(cos(k4 * 1.7) * 0.009, 0.0125, sin(k4 * 1.7) * 0.009))
				else:
					_fraise(I, m, p3, 0.013)
		"fraise_geante":
			_fraise(I, m, Vector3(0, 0.052, 0), 0.055)
		"tajine_poisson":
			var te: StandardMaterial3D = _c(I, Color(0.7, 0.33, 0.15), 0.5)
			I._part(m, I._cyl(0.13, 0.105, 0.04, 36), te, Vector3(0, 0.02, 0))
			I._part(m, _tore(0.128, 0.006, 40), _c(I, Color(0.15, 0.3, 0.6), 0.4), Vector3(0, 0.04, 0))
			I._part(m, I._cyl(0.022, 0.118, 0.15, 36), te, Vector3(0, 0.115, 0))
			_boule(I, m, 0.025, te, Vector3(0, 0.198, 0), Vector3(1, 0.8, 1))
			for k5 in range(12):
				_boule(I, m, 0.007, _c(I, T_BLANC, 0.5), Vector3(cos(k5 * TAU / 12.0) * 0.092, 0.084, sin(k5 * TAU / 12.0) * 0.092))
		"galette_mais":
			_assiette(I, m, _c(I, Color(0.55, 0.3, 0.18), 0.7), 0.11)
			for k6 in range(3):
				var n6 := Node3D.new()
				n6.position = Vector3(0, 0.014 + k6 * 0.006, -0.035 + k6 * 0.034)
				n6.rotation_degrees = Vector3(-24, 0, 0)
				m.add_child(n6)
				_boule(I, n6, 0.062, _c(I, Color(0.95, 0.78, 0.4), 0.85), Vector3(0, 0.012, 0), Vector3(1, 0.12, 0.62))
				_boule(I, n6, 0.05, _c(I, Color(0.35, 0.14, 0.08), 0.6), Vector3(0, 0.02, 0.018), Vector3(1, 0.12, 0.4))
				_boule(I, n6, 0.058, _c(I, Color(0.92, 0.72, 0.34), 0.85), Vector3(0, 0.027, -0.004), Vector3(1, 0.1, 0.56))
		"piment_infernal":
			for k7 in range(18):
				var t7: float = k7 / 17.0
				_boule(I, m, 0.0125 * (1.0 - t7 * 0.8), _c(I, Color(0.85, 0.05, 0.02), 0.08, 0.0, 0.2), Vector3(-0.02 + t7 * 0.075, 0.0125 + t7 * t7 * 0.012, sin(t7 * 2.4) * 0.012), Vector3(1.3, 1, 1))
			I._part(m, I._cyl(0.0018, 0.0024, 0.022, 8), _c(I, VERT, 0.6), Vector3(-0.041, 0.016, 0), Vector3(0, 0, 70))
			_boule(I, m, 0.009, _c(I, VERT, 0.6), Vector3(-0.03, 0.0135, 0), Vector3(0.5, 1, 1))
		"viande_cerf", "cuisse_grenouille":
			var ce: bool = id == "viande_cerf"
			if ce:
				I._part(m, I._box_mesh(Vector3(0.4, 0.004, 0.17)), _c(I, Color(0.16, 0.42, 0.14), 0.6), Vector3(0, 0.002, 0), Vector3(0, 12, 0))
			_boule(I, m, 0.06, _c(I, Color(0.45, 0.13, 0.09) if ce else Color(0.62, 0.7, 0.36), 0.35), Vector3(-0.055, 0.055, 0), Vector3(1.5, 0.85, 1.0))
			_boule(I, m, 0.035, _c(I, Color(0.5, 0.16, 0.11) if ce else Color(0.7, 0.74, 0.42), 0.4), Vector3(0.045, 0.045, 0), Vector3(1.7, 0.8, 0.85))
			I._part(m, I._cyl(0.009, 0.011, 0.1, 12), _c(I, Color(0.93, 0.89, 0.78), 0.5), Vector3(0.13, 0.044, 0), Vector3(0, 0, 90))
			for z7 in [-0.009, 0.009]:
				_boule(I, m, 0.014, _c(I, Color(0.93, 0.89, 0.78), 0.5), Vector3(0.183, 0.044, z7))
		"truffe":
			for k8 in range(16):
				var u8: float = 1.0 - 2.0 * (k8 + 0.5) / 16.0
				var r8: float = sqrt(1.0 - u8 * u8)
				_boule(I, m, 0.0095, _c(I, Color(0.09, 0.07, 0.06), 0.9), Vector3(cos(k8 * 2.4) * r8, u8, sin(k8 * 2.4) * r8) * 0.021 + Vector3(0, 0.024, 0))
			_boule(I, m, 0.022, _c(I, Color(0.12, 0.09, 0.07), 0.95), Vector3(0, 0.024, 0))
		"fromage_affine":
			var pf := PackedVector2Array([Vector2(-0.07, 0.0)])
			for k9 in range(7):
				var a9: float = -0.42 + k9 * 0.14
				pf.append(Vector2(-0.07 + cos(a9) * 0.15, sin(a9) * 0.15))
			_plaque(I, m, pf, 0.05, _c(I, Color(0.97, 0.88, 0.58), 0.55))
			_plaque(I, m, pf, 0.004, _c(I, Color(0.78, 0.52, 0.2), 0.85), 0.05)
			for h9 in [[0.02, 0.032, 0.012], [0.055, 0.02, 0.009], [-0.015, 0.018, 0.007]]:
				for s9 in [-1.0, 1.0]:
					var pz9: float = (float(h9[0]) + 0.07) * tan(0.42)
					_boule(I, m, h9[2], _c(I, Color(0.82, 0.68, 0.36), 0.7), Vector3(h9[0], h9[1], s9 * pz9 * 0.965), Vector3(1, 1, 0.35))
		"gelee_cosmique", "gelee_slime", "coeur_gelee":
			var ge: Color = {"gelee_cosmique": Color(0.62, 0.2, 0.95, 0.72), "gelee_slime": Color(0.3, 0.85, 0.25, 0.75), "coeur_gelee": Color(0.2, 0.85, 0.35, 0.6)}[id]
			if id == "gelee_slime":
				I._part(m, I._cyl(0.034, 0.034, 0.06, 28), _c(I, ge, 0.06), Vector3(0, 0.032, 0))
				I._part(m, I._cyl(0.037, 0.037, 0.075, 28), _c(I, Color(0.9, 0.97, 0.97, 0.22), 0.03), Vector3(0, 0.0375, 0))
				I._part(m, I._cyl(0.038, 0.038, 0.012, 24), _c(I, Color(0.75, 0.58, 0.38), 0.9), Vector3(0, 0.08, 0))
			elif id == "gelee_cosmique":
				_assiette(I, m, ass, 0.085)
				I._part(m, I._cyl(0.034, 0.052, 0.05, 32), _c(I, ge, 0.05, 0.0, 0.25), Vector3(0, 0.037, 0))
				for ka in range(10):
					_boule(I, m, 0.0022, _c(I, Color(1, 1, 1), 0.2, 0.0, 2.0), Vector3(cos(ka * 2.4) * (0.018 + 0.003 * (ka % 5)), 0.02 + ka * 0.0042, sin(ka * 2.4) * (0.018 + 0.003 * (ka % 5))))
			else:
				_boule(I, m, 0.085, _c(I, ge, 0.05, 0.0, 0.5), Vector3(0, 0.07, 0), Vector3(1.05, 0.88, 1))
				_boule(I, m, 0.032, _c(I, Color(0.7, 1.0, 0.4), 0.2, 0.0, 1.8), Vector3(0, 0.066, 0))
				# la toute petite couronne
				I._part(m, _tore(0.022, 0.003, 24), _c(I, OR, 0.2, 1.0), Vector3(0, 0.146, 0))
				for kb in range(5):
					I._part(m, I._cyl(0.0, 0.005, 0.02, 6), _c(I, OR, 0.2, 1.0), Vector3(cos(kb * TAU / 5.0) * 0.022, 0.157, sin(kb * TAU / 5.0) * 0.022))
		"biscuit_lunaire":
			var pl := PackedVector2Array()
			for kc in range(15):
				var ac: float = -PI * 0.7 + kc * PI * 1.4 / 14.0
				pl.append(Vector2(cos(ac), sin(ac)) * 0.045)
			for kd in range(13, 0, -1):
				var ad: float = -PI * 0.7 + kd * PI * 1.4 / 14.0
				pl.append(Vector2(cos(ad) * 0.03 - 0.016, sin(ad) * 0.036))
			_plaque(I, m, pl, 0.01, _c(I, Color(0.92, 0.8, 0.55), 0.85))
			for ke in range(12):
				var ae: float = -PI * 0.55 + ke * PI * 1.1 / 11.0
				_boule(I, m, 0.0016, _c(I, Color(0.95, 0.97, 1.0), 0.15, 0.7), Vector3(cos(ae) * (0.034 + 0.004 * (ke % 2)), 0.0105, sin(ae) * (0.036 + 0.004 * (ke % 2))))
		"mandarine_lampes":
			_boule(I, m, 0.031, _c(I, Color(1.0, 0.48, 0.05), 0.45), Vector3(0, 0.026, 0), Vector3(1, 0.84, 1))
			I._part(m, I._cyl(0.004, 0.004, 0.005, 6), _c(I, VERT, 0.7), Vector3(0, 0.053, 0))
			_boule(I, m, 0.014, _c(I, Color(0.16, 0.42, 0.14), 0.45), Vector3(0.013, 0.056, 0.003), Vector3(1, 0.1, 0.45))
		"spiruline":
			_bol(I, m, [Color(0.86, 0.9, 0.9), Color(0.03, 0.3, 0.27), Color(0.05, 0.42, 0.36), Color(0.02, 0.24, 0.24)])
		"soupe_prix_libre":
			I._part(m, I._cyl(0.045, 0.045, 0.1, 28), _c(I, Color(0.9, 0.97, 0.97, 0.22), 0.03), Vector3(0, 0.05, 0))
			I._part(m, I._cyl(0.042, 0.042, 0.082, 28), _c(I, Color(0.85, 0.45, 0.12), 0.3), Vector3(0, 0.044, 0))
			for kf in range(7):
				_boule(I, m, 0.009, _c(I, Color(0.35, 0.6, 0.2) if kf % 2 else Color(0.95, 0.8, 0.4), 0.5), Vector3(cos(kf * 2.4) * 0.034, 0.02 + kf * 0.009, sin(kf * 2.4) * 0.034))
			I._part(m, I._box_mesh(Vector3(0.1, 0.012, 0.1)), _c(I, Color(0.7, 0.55, 0.36), 0.9), Vector3(0, 0.106, 0))
			I._part(m, I._box_mesh(Vector3(0.018, 0.016, 0.06)), _c(I, Color(0.62, 0.47, 0.3), 0.9), Vector3(0, 0.12, 0))
		_:
			return false
	return true


static func _assiette(I, m: Node3D, mat: Material, r: float) -> void:
	I._part(m, I._cyl(r, r * 0.68, 0.012, 36), mat, Vector3(0, 0.006, 0))
	I._part(m, _tore(r * 0.985, 0.0026, 40), mat, Vector3(0, 0.0125, 0))


static func _fraise(I, m: Node3D, p: Vector3, r: float) -> void:
	var ch: StandardMaterial3D = _c(I, Color(0.86, 0.06, 0.06), 0.2)
	_boule(I, m, r, ch, p + Vector3(0, r * 0.18, 0), Vector3(1, 0.75, 1))
	I._part(m, I._cyl(r * 0.99, r * 0.22, r * 1.1, 18), ch, p + Vector3(0, -r * 0.36, 0))
	for k in range(5):
		_boule(I, m, r * 0.5, _c(I, Color(0.2, 0.5, 0.16), 0.6), p + Vector3(cos(k * TAU / 5.0) * r * 0.45, r * 0.86, sin(k * TAU / 5.0) * r * 0.45), Vector3(0.35 + 0.65 * absf(cos(k * TAU / 5.0)), 0.14, 0.35 + 0.65 * absf(sin(k * TAU / 5.0))))
	if r > 0.03:
		for k1 in range(26):
			var u: float = k1 / 25.0
			var rr: float = lerpf(1.0, 0.34, u) * r
			_boule(I, m, r * 0.045, _c(I, Color(0.98, 0.84, 0.35), 0.4), p + Vector3(cos(k1 * 2.4) * rr, r * (0.2 - u * 0.95), sin(k1 * 2.4) * rr))


# =================================================================== la nature

static func _nature(I, m: Node3D, id: String) -> bool:
	match id:
		"caillou_chantant":
			_boule(I, m, 0.04, _c(I, Color(0.6, 0.62, 0.64), 0.7), Vector3(0, 0.028, 0), Vector3(1.25, 0.7, 0.95))
			for k in range(6):
				var p := Vector3(cos(k * 1.05) * 0.028, 0.0, sin(k * 1.05) * 0.021)
				p.y = 0.028 + 0.028 * sqrt(maxf(1.0 - p.x * p.x / 0.0025 - p.z * p.z / 0.00144, 0.0))
				_boule(I, m, 0.0052 - 0.0005 * k, _c(I, Color(0.12, 0.12, 0.13), 0.9), p, Vector3(1, 0.4, 1))
		"gland_dore":
			var g: StandardMaterial3D = _c(I, OR, 0.18, 1.0)
			_boule(I, m, 0.014, g, Vector3(0, 0.016, 0), Vector3(1, 1.35, 1))
			_boule(I, m, 0.0155, _c(I, Color(0.72, 0.5, 0.2), 0.5, 0.7), Vector3(0, 0.029, 0), Vector3(1, 0.6, 1))
			I._part(m, I._cyl(0.0014, 0.002, 0.012, 8), _c(I, Color(0.72, 0.5, 0.2), 0.5, 0.7), Vector3(0, 0.042, 0))
		"fiole_brume", "bocal_nuage":
			var bo: bool = id == "bocal_nuage"
			var e: float = 1.7 if bo else 1.0
			I._part(m, I._cyl(0.028 * e, 0.028 * e, 0.055 * e, 28), _c(I, Color(0.88, 0.96, 1.0, 0.2), 0.03), Vector3(0, 0.0275 * e, 0))
			_boule(I, m, 0.028 * e, _c(I, Color(0.88, 0.96, 1.0, 0.2), 0.03), Vector3(0, 0.055 * e, 0), Vector3(1, 0.5, 1))
			I._part(m, I._cyl((0.018 if bo else 0.011) * e, (0.018 if bo else 0.011) * e, 0.018 * e, 16), _c(I, Color(0.74, 0.56, 0.36), 0.95), Vector3(0, 0.076 * e, 0))
			for k1 in range(6):
				_boule(I, m, (0.0105 - 0.001 * (k1 % 3)) * e, _c(I, Color(1, 1, 1, 0.95) if bo else Color(0.86, 0.9, 0.95, 0.5), 0.95), Vector3(cos(k1 * 2.4) * 0.011, 0.032 + 0.0045 * sin(k1 * 1.9) + (0.0 if bo else 0.003 * k1 - 0.01), sin(k1 * 2.4) * 0.008) * e)
		"dent_grosse_dent":
			# en petits cubes, comme tout ce qui vient de l'Île Pixel
			for k2 in range(8):
				var w: int = [3, 3, 3, 2, 2, 2, 1, 1][k2]
				for x in range(w):
					for z in range(mini(w, 2)):
						I._part(m, I._box_mesh(Vector3(0.03, 0.03, 0.03)), _c(I, Color(0.93, 0.9, 0.78) if (x + z + k2) % 3 else Color(0.82, 0.76, 0.6), 0.6), Vector3((x - w * 0.5 + 0.5) * 0.03 + [0, 0, 0, 0.005, 0.01, 0.015, 0.03, 0.045][k2], 0.015 + k2 * 0.03, (z - mini(w, 2) * 0.5 + 0.5) * 0.03))
		"herbe_fievre":
			for k3 in range(18):
				var a3: float = k3 * 2.4
				var h3: float = 0.09 + 0.045 * absf(sin(k3 * 3.1))
				I._part(m, I._cyl(0.0004, 0.0026, h3, 5), _c(I, Color(0.72, 0.82, 0.78) if k3 % 3 else Color(0.5, 0.66, 0.56), 0.5), Vector3(cos(a3) * 0.018, h3 * 0.46, sin(a3) * 0.018), Vector3(sin(a3) * 22.0, 0, -cos(a3) * 22.0))
			I._part(m, _tore(0.0125, 0.003, 18), _c(I, Color(0.7, 0.55, 0.33), 0.95), Vector3(0, 0.02, 0))
		"os_jaguar", "os_sardine":
			for k4 in range(2 if id == "os_jaguar" else 1):
				var n := Node3D.new()
				n.position = Vector3(0, 0.014 + k4 * 0.017, 0)
				n.rotation_degrees = Vector3(0, 25.0 - k4 * 60.0, k4 * 5.0)
				m.add_child(n)
				var L: float = 0.2 if id == "os_jaguar" else 0.13
				I._part(n, I._cyl(0.0085, 0.0085, L, 14), _c(I, Color(0.93, 0.88, 0.74), 0.5), Vector3.ZERO, Vector3(0, 0, 90))
				for s in [-1.0, 1.0]:
					for z4 in [-0.0085, 0.0085]:
						_boule(I, n, 0.0135, _c(I, Color(0.93, 0.88, 0.74), 0.5), Vector3(s * L * 0.5, 0, z4))
		"fleur_braise", "fleur_nebuleuse":
			var br: bool = id == "fleur_braise"
			I._part(m, I._cyl(0.0022, 0.003, 0.15, 8), _c(I, Color(0.18, 0.1, 0.07) if br else Color(0.2, 0.3, 0.5), 0.7), Vector3(0, 0.075, 0))
			for s5 in [-1.0, 1.0]:
				_boule(I, m, 0.02, _c(I, Color(0.22, 0.13, 0.08) if br else Color(0.22, 0.42, 0.6), 0.6), Vector3(s5 * 0.018, 0.05 + s5 * 0.012, 0), Vector3(1, 0.15, 0.4))
			for r5 in range(2):
				for k5 in range(6):
					var a5: float = k5 * TAU / 6.0 + r5 * 0.5
					var pe := Node3D.new()
					pe.position = Vector3(0, 0.152 + r5 * 0.004, 0)
					pe.rotation_degrees = Vector3(0, -rad_to_deg(a5), 0)
					m.add_child(pe)
					I._part(pe, I._sphere(0.02), _c(I, (Color(0.95, 0.2, 0.04) if r5 == 0 else Color(1.0, 0.6, 0.1)) if br else (Color(0.4, 0.3, 0.95, 0.7) if r5 == 0 else Color(0.95, 0.45, 0.9, 0.7)), 0.35, 0.0, 0.9), Vector3(0.021 - r5 * 0.005, 0.006 + r5 * 0.007, 0), Vector3(0, 0, 28.0 + r5 * 22.0), Vector3(1.1, 0.12, 0.55))
			_boule(I, m, 0.0085, _c(I, Color(1.0, 0.86, 0.3) if br else Color(1, 1, 1), 0.3, 0.0, 1.8), Vector3(0, 0.162, 0))
			if not br:
				for k6 in range(10):
					_boule(I, m, 0.0013, _c(I, Color(1, 1, 1), 0.2, 0.0, 2.2), Vector3(cos(k6 * 2.4) * (0.012 + 0.0022 * k6), 0.165 + 0.006 * sin(k6 * 1.3), sin(k6 * 2.4) * (0.012 + 0.0022 * k6)))
		"navet_dore":
			_boule(I, m, 0.045, _c(I, OR, 0.22, 0.9), Vector3(0, 0.062, 0), Vector3(1, 0.9, 1))
			I._part(m, I._cyl(0.02, 0.0015, 0.045, 18), _c(I, OR, 0.22, 0.9), Vector3(0, 0.012, 0))
			for k7 in range(5):
				_boule(I, m, 0.026, _c(I, Color(0.24, 0.55, 0.18), 0.6), Vector3(cos(k7 * 1.26) * 0.013, 0.125, sin(k7 * 1.26) * 0.013), Vector3(0.3, 1.2, 0.45))
			for s7 in [-1.0, 1.0]:
				I._part(m, I._cyl(0.0035, 0.0045, 0.035, 8), _c(I, OR, 0.22, 0.9), Vector3(s7 * 0.054, 0.066, 0), Vector3(0, 0, s7 * -55.0))
				_boule(I, m, 0.0045, _c(I, Color(0.05, 0.05, 0.05), 0.2), Vector3(s7 * 0.013, 0.07, 0.042))
			I._part(m, I._box_mesh(Vector3(0.012, 0.002, 0.002)), _c(I, Color(0.25, 0.12, 0.05), 0.6), Vector3(0, 0.055, 0.0435))
		"champi_ressort", "champi_lune", "champi_babil", "champi_arcenciel", "champi_geant":
			_champi(I, m, id)
		"fragment_meteorite":
			for k8 in range(9):
				_boule(I, m, 0.03 + 0.01 * sin(k8 * 2.2), _c(I, Color(0.1, 0.09, 0.1) if k8 % 2 else Color(0.17, 0.14, 0.14), 0.6, 0.45), Vector3(cos(k8 * 2.4) * 0.026, 0.036 + 0.016 * sin(k8 * 1.7), sin(k8 * 2.4) * 0.024))
			for k9 in range(5):
				_boule(I, m, 0.0085, _c(I, Color(1.0, 0.4, 0.08), 0.5, 0.0, 1.4), Vector3(cos(k9 * 1.3) * 0.05, 0.036 + 0.018 * sin(k9 * 2.3), sin(k9 * 1.3) * 0.047), Vector3(1, 0.6, 1))
		"graine_lumineuse":
			_boule(I, m, 0.017, _c(I, Color(1.0, 0.72, 0.22), 0.3, 0.0, 0.8), Vector3(0, 0.016, 0), Vector3(1, 0.94, 1))
			I._part(m, _tore(0.0168, 0.0012, 28), _c(I, Color(0.65, 0.42, 0.15), 0.6), Vector3(0, 0.016, 0), Vector3(90, 0, 0))
			I._part(m, I._cyl(0.0008, 0.0016, 0.012, 6), _c(I, VERT, 0.6), Vector3(0.002, 0.037, 0), Vector3(0, 0, -20))
		"pelote_laine":
			var la: StandardMaterial3D = _c(I, Color(0.78, 0.07, 0.09), 0.98)
			_boule(I, m, 0.045, la, Vector3(0, 0.046, 0))
			for ka in range(14):
				I._part(m, _tore(0.0455, 0.0021, 30), _c(I, Color(0.86, 0.13, 0.15) if ka % 2 else Color(0.66, 0.05, 0.07), 0.98), Vector3(0, 0.046, 0), Vector3(ka * 37.0, ka * 71.0, ka * 23.0))
			for kb in range(16):
				_boule(I, m, 0.0026, la, Vector3(0.03 + kb * 0.0058, 0.0026, 0.03 + 0.012 * sin(kb * 0.7)), Vector3(1.4, 1, 1))
		_:
			return false
	return true


static func _champi(I, m: Node3D, id: String) -> void:
	var pied: StandardMaterial3D = _c(I, Color(0.94, 0.9, 0.8), 0.7)
	match id:
		"champi_ressort":
			for k in range(56):
				var a0: float = k * TAU / 14.0
				_troncon(I, m, 0.0036, pied, Vector3(cos(a0) * 0.016, 0.004 + k * 0.00118, sin(a0) * 0.016), Vector3(cos(a0 + TAU / 14.0) * 0.016, 0.00518 + k * 0.00118, sin(a0 + TAU / 14.0) * 0.016))
			_boule(I, m, 0.042, _c(I, Color(0.95, 0.45, 0.08), 0.35), Vector3(0, 0.076, 0), Vector3(1, 0.62, 1))
			I._part(m, I._cyl(0.04, 0.034, 0.006, 28), _c(I, Color(0.98, 0.85, 0.55), 0.8), Vector3(0, 0.07, 0))
		"champi_lune":
			I._part(m, I._cyl(0.008, 0.012, 0.075, 14), _c(I, Color(0.86, 0.9, 1.0), 0.5, 0.0, 0.3), Vector3(0, 0.0375, 0))
			_boule(I, m, 0.036, _c(I, Color(0.7, 0.78, 1.0), 0.3, 0.1, 0.45), Vector3(0, 0.08, 0), Vector3(1, 0.75, 1))
			for k1 in range(5):
				_boule(I, m, 0.0055, _c(I, Color(0.62, 0.68, 0.85), 0.5, 0.0, 0.5), Vector3(cos(k1 * 1.9) * 0.021, 0.0985 + 0.004 * (k1 % 2), sin(k1 * 1.9) * 0.021), Vector3(1, 0.4, 1))
		"champi_babil":
			I._part(m, I._cyl(0.011, 0.015, 0.07, 16), pied, Vector3(0, 0.035, 0))
			_boule(I, m, 0.044, _c(I, Color(0.5, 0.2, 0.75), 0.35), Vector3(0, 0.08, 0), Vector3(1, 0.7, 1))
			for s in [-1.0, 1.0]:
				_boule(I, m, 0.006, _c(I, Color(1, 1, 1), 0.2), Vector3(s * 0.014, 0.09, 0.0385))
				_boule(I, m, 0.003, _c(I, Color(0.05, 0.03, 0.08), 0.2), Vector3(s * 0.014, 0.09, 0.0435))
			_boule(I, m, 0.012, _c(I, Color(0.35, 0.03, 0.12), 0.3), Vector3(0, 0.072, 0.0385), Vector3(1.4, 0.7, 0.5))
			_boule(I, m, 0.006, _c(I, Color(0.95, 0.4, 0.5), 0.3), Vector3(0, 0.0685, 0.0425), Vector3(1.3, 0.5, 0.5))
		"champi_arcenciel":
			I._part(m, I._cyl(0.01, 0.013, 0.07, 16), pied, Vector3(0, 0.035, 0))
			for k2 in range(6):
				_boule(I, m, 0.046 - k2 * 0.0062, _c(I, Color.from_hsv(k2 / 6.5, 0.8, 1.0), 0.3, 0.0, 0.25), Vector3(0, 0.076 + k2 * 0.0052, 0), Vector3(1, 0.5, 1))
		"champi_geant":
			I._part(m, I._cyl(0.008, 0.013, 0.03, 14), pied, Vector3(0, 0.015, 0))
			_boule(I, m, 0.03, _c(I, Color(0.1, 0.4, 0.95), 0.25), Vector3(0, 0.046, 0), Vector3(1, 0.85, 1))
			for k3 in range(7):
				_boule(I, m, 0.0045, _c(I, T_BLANC, 0.6), Vector3(cos(k3 * 2.4) * 0.007 * sqrt(k3 + 1.0), 0.0715 - 0.0028 * k3, sin(k3 * 2.4) * 0.007 * sqrt(k3 + 1.0)), Vector3(1, 0.5, 1))


# =================================================================== Port-Boucan

static func _boucan(I, m: Node3D, id: String) -> void:
	var noir: StandardMaterial3D = _c(I, Color(0.06, 0.06, 0.07), 0.55)
	var acier: StandardMaterial3D = _c(I, Color(0.68, 0.7, 0.73), 0.28, 0.9)
	var erable: StandardMaterial3D = _c(I, Color(0.82, 0.62, 0.36), 0.5)
	match id:
		"guitare_rouille":
			# couchée sur le dos : la caisse à deux cornes, le manche, la tête, les micros, les cordes (il en manque une)
			var ca := PackedVector2Array()
			for p in [[-0.2, 0.0], [-0.19, 0.1], [-0.13, 0.155], [-0.06, 0.135], [-0.02, 0.105], [0.05, 0.125], [0.13, 0.15], [0.15, 0.125], [0.1, 0.075], [0.075, 0.035],
				[0.075, -0.035], [0.09, -0.07], [0.125, -0.1], [0.115, -0.13], [0.05, -0.12], [-0.02, -0.105], [-0.07, -0.14], [-0.14, -0.155], [-0.19, -0.1]]:
				ca.append(Vector2(p[0], p[1]))
			_plaque(I, m, ca, 0.042, _c(I, Color(0.68, 0.03, 0.07), 0.12))
			var pg := PackedVector2Array([Vector2(-0.1, 0.02), Vector2(-0.08, 0.1), Vector2(0.03, 0.095), Vector2(0.09, 0.04), Vector2(0.08, -0.03), Vector2(-0.09, -0.03)])
			_plaque(I, m, pg, 0.003, _c(I, Color(0.93, 0.91, 0.85), 0.4), 0.042)
			I._part(m, I._box_mesh(Vector3(0.52, 0.022, 0.048)), erable, Vector3(0.32, 0.043, 0))
			I._part(m, I._box_mesh(Vector3(0.52, 0.006, 0.046)), _c(I, Color(0.2, 0.11, 0.07), 0.6), Vector3(0.32, 0.057, 0))
			for k in range(17):
				I._part(m, I._box_mesh(Vector3(0.002, 0.0012, 0.046)), acier, Vector3(0.575 - 0.52 * (1.0 - pow(0.944, k)) * 1.35, 0.0606, 0))
			_plaque(I, m, PackedVector2Array([Vector2(0.57, -0.026), Vector2(0.6, -0.042), Vector2(0.73, -0.036), Vector2(0.75, 0.012), Vector2(0.6, 0.03), Vector2(0.57, 0.026)]), 0.018, erable, 0.03)
			for k1 in range(6):
				I._part(m, I._cyl(0.005, 0.005, 0.014, 10), acier, Vector3(0.612 + k1 * 0.021, 0.055, -0.024))
				_boule(I, m, 0.006, acier, Vector3(0.612 + k1 * 0.021, 0.042, -0.05), Vector3(0.7, 1, 1))
				if k1 != 1:
					I._part(m, I._cyl(0.0006, 0.0006, 0.7, 5), acier, Vector3(0.25, 0.0632, -0.0185 + k1 * 0.0074), Vector3(0, 0, 90))
			for x in [-0.055, 0.01]:
				I._part(m, I._box_mesh(Vector3(0.022, 0.01, 0.075)), noir, Vector3(x, 0.05, 0))
			I._part(m, I._box_mesh(Vector3(0.022, 0.014, 0.07)), acier, Vector3(-0.11, 0.051, 0))
			for k2 in range(3):
				I._part(m, I._cyl(0.009, 0.01, 0.012, 16), noir, Vector3(-0.12 + k2 * 0.04, 0.05, 0.08 + k2 * 0.004))
			for st in [[-0.15, -0.06, Color(0.98, 0.85, 0.1), 20.0], [-0.12, -0.105, Color(0.2, 0.75, 0.95), -15.0], [0.03, -0.085, Color(0.95, 0.95, 0.95), 40.0], [-0.155, 0.055, Color(0.3, 0.85, 0.25), 60.0]]:
				I._part(m, I._box_mesh(Vector3(0.04, 0.0012, 0.028)), _c(I, st[2], 0.6), Vector3(st[0], 0.0426, st[1]), Vector3(0, st[3], 0))
		"ampli":
			I._part(m, I._box_mesh(Vector3(0.52, 0.44, 0.24)), _c(I, Color(0.09, 0.085, 0.09), 0.85), Vector3(0, 0.225, 0))
			I._part(m, I._box_mesh(Vector3(0.47, 0.3, 0.006)), _c(I, Color(0.32, 0.27, 0.2), 0.95), Vector3(0, 0.175, 0.121))
			for x1 in [-0.12, 0.12]:
				I._part(m, _tore(0.105, 0.004, 36), _c(I, Color(0.2, 0.17, 0.13), 0.9), Vector3(x1, 0.175, 0.124), Vector3(90, 0, 0))
				_boule(I, m, 0.03, _c(I, Color(0.2, 0.17, 0.13), 0.9), Vector3(x1, 0.175, 0.122), Vector3(1, 1, 0.2))
			I._part(m, I._box_mesh(Vector3(0.47, 0.07, 0.006)), _c(I, Color(0.8, 0.78, 0.7), 0.35, 0.6), Vector3(0, 0.385, 0.121))
			for k3 in range(7):
				I._part(m, I._cyl(0.012, 0.014, 0.018, 18), noir, Vector3(-0.18 + k3 * 0.052, 0.385, 0.133), Vector3(90, 0, 0))
				I._part(m, I._box_mesh(Vector3(0.002, 0.011, 0.002)), _c(I, T_BLANC, 0.5), Vector3(-0.18 + k3 * 0.052, 0.391, 0.1425))
			_boule(I, m, 0.009, _c(I, Color(1.0, 0.25, 0.08), 0.2, 0.0, 2.2), Vector3(0.2, 0.385, 0.126))
			for cx in [-1.0, 1.0]:
				for cy in [0.01, 0.44]:
					for cz in [-1.0, 1.0]:
						_boule(I, m, 0.017, acier, Vector3(cx * 0.256, cy, cz * 0.116))
			I._part(m, I._box_mesh(Vector3(0.2, 0.012, 0.03)), _c(I, CUIR, 0.7), Vector3(0, 0.468, 0))
			for x2 in [-0.1, 0.1]:
				I._part(m, I._box_mesh(Vector3(0.02, 0.026, 0.032)), acier, Vector3(x2, 0.456, 0))
		"baguettes":
			for s in [-1.0, 1.0]:
				var n := Node3D.new()
				n.position = Vector3(0, 0.009 + (0.007 if s > 0 else 0.0), 0)
				n.rotation_degrees = Vector3(0, s * 9.0, 0)
				m.add_child(n)
				I._part(n, I._cyl(0.0068, 0.0072, 0.32, 14), erable, Vector3(-0.03, 0, 0), Vector3(0, 0, -90))
				I._part(n, I._cyl(0.003, 0.0068, 0.06, 14), erable, Vector3(0.16, 0, 0), Vector3(0, 0, -90))
				_boule(I, n, 0.0058, erable, Vector3(0.194, 0, 0), Vector3(1.35, 1, 1))
				for k4 in range(4):
					_boule(I, n, 0.0032, _c(I, Color(0.55, 0.38, 0.2), 0.9), Vector3(0.05 + k4 * 0.018, 0.0045, 0.004 * sin(k4 * 3.0)), Vector3(1.4, 0.6, 1))
				I._part(n, I._box_mesh(Vector3(0.06, 0.0008, 0.005)), _c(I, Color(0.75, 0.08, 0.08), 0.7), Vector3(-0.11, 0.0072, 0))
		"panier_legumes":
			var os: StandardMaterial3D = _c(I, Color(0.7, 0.52, 0.3), 0.95)
			for k5 in range(8):
				I._part(m, _tore(0.115 + k5 * 0.004, 0.0088, 36), os if k5 % 2 else _c(I, Color(0.6, 0.43, 0.23), 0.95), Vector3(0, 0.009 + k5 * 0.0155, 0))
			I._part(m, I._cyl(0.12, 0.112, 0.006, 32), os, Vector3(0, 0.006, 0))
			I._part(m, I._cyl(0.135, 0.13, 0.01, 32), _c(I, Color(0.3, 0.2, 0.1), 0.95), Vector3(0, 0.09, 0))
			for k6 in range(15):
				var a6: float = PI * k6 / 14.0
				_boule(I, m, 0.0095, os, Vector3(cos(a6) * 0.143, 0.125 + sin(a6) * 0.15, 0))
			for k7 in range(3):
				I._part(m, I._cyl(0.012, 0.014, 0.2, 14), _c(I, Color(0.93, 0.95, 0.85), 0.5), Vector3(-0.05 + k7 * 0.02, 0.15, -0.05), Vector3(-12, 0, 24.0 - k7 * 8.0))
				_boule(I, m, 0.03, _c(I, Color(0.2, 0.45, 0.2), 0.6), Vector3(-0.1 + k7 * 0.03, 0.262, -0.075), Vector3(0.55, 1.6, 0.35))
			_boule(I, m, 0.055, _c(I, Color(0.93, 0.5, 0.1), 0.5), Vector3(0.055, 0.125, 0.03), Vector3(1.1, 0.8, 1.1))
			I._part(m, I._cyl(0.006, 0.009, 0.025, 8), _c(I, VERT, 0.8), Vector3(0.055, 0.178, 0.03))
			for k8 in range(5):
				_boule(I, m, 0.025, _c(I, Color(0.72, 0.56, 0.32), 0.85), Vector3(-0.06 + k8 * 0.024, 0.108, 0.06 - (k8 % 2) * 0.03), Vector3(1.2, 0.85, 0.95))
		"pieces_velo":
			_boule(I, m, 0.1, _c(I, Color(0.55, 0.5, 0.36), 0.98), Vector3(0, 0.075, 0), Vector3(1.15, 0.8, 0.95))
			I._part(m, I._cyl(0.08, 0.062, 0.05, 20), _c(I, Color(0.5, 0.45, 0.32), 0.98), Vector3(0, 0.155, 0))
			I._part(m, _tore(0.075, 0.003, 32), acier, Vector3(0.02, 0.2, 0), Vector3(74, 20, 0))
			_roue(I, m, 0.045, 0.004, 20, acier, 0.178)
			for k9 in range(5):
				I._part(m, I._cyl(0.001, 0.001, 0.2, 5), acier, Vector3(-0.03 + k9 * 0.012, 0.24, -0.02), Vector3(8.0 * k9 - 18.0, 0, 12.0 - k9 * 7.0))
			_boule(I, m, 0.026, _c(I, Color(0.85, 0.87, 0.9), 0.08, 1.0), Vector3(-0.05, 0.19, 0.03), Vector3(1, 0.7, 1))
			I._part(m, I._box_mesh(Vector3(0.05, 0.016, 0.035)), noir, Vector3(0.06, 0.185, 0.035), Vector3(20, 30, 12))
			for ka in range(14):
				I._part(m, I._box_mesh(Vector3(0.011, 0.006, 0.006)), acier, Vector3(0.09 + 0.012 * sin(ka * 0.6), 0.165 - ka * 0.0115, 0.055 + 0.002 * ka), Vector3(0, 0, 80))
		"antenne_radio":
			I._part(m, I._cyl(0.012, 0.014, 0.85, 12), _c(I, BOIS, 0.8), Vector3(0, 0.425, 0), Vector3(0, 0, 4))
			I._part(m, I._box_mesh(Vector3(0.36, 0.018, 0.018)), acier, Vector3(-0.03, 0.85, 0), Vector3(0, 0, 9))
			for kb in range(10):
				I._part(m, I._cyl(0.003, 0.004, 0.1, 8), acier, Vector3(-0.19 + kb * 0.036, 0.88 + (kb - 4.5) * 0.0055, 0), Vector3(6.0 * sin(kb * 2.0), 0, 9.0 + 7.0 * sin(kb * 3.0)))
			for sg in [[Vector3(-0.09, 0.58, 0), 0.2, -28.0], [Vector3(0.09, 0.58, 0), 0.2, 28.0], [Vector3(0, 0.53, 0), 0.34, 90.0]]:
				I._part(m, I._cyl(0.0022, 0.0022, sg[1], 8), acier, sg[0], Vector3(0, 0, sg[2]))
			for yc in [0.3, 0.52, 0.66, 0.82]:
				I._part(m, I._cyl(0.0185, 0.0185, 0.035, 16), _c(I, Color(0.72, 0.74, 0.76), 0.35, 0.3), Vector3(-0.03 * (yc - 0.43), yc, 0), Vector3(0, 0, 4))
			for kc in range(12):
				_boule(I, m, 0.0035, noir, Vector3(0.018 + 0.004 * sin(kc * 1.4), 0.5 - kc * 0.042, 0.012), Vector3(0.8, 6.0, 0.8))
		"bombe_peinture":
			I._part(m, I._cyl(0.032, 0.032, 0.15, 28), _c(I, Color(0.85, 0.1, 0.45), 0.3, 0.3), Vector3(0, 0.078, 0))
			for yd in [0.004, 0.154]:
				I._part(m, _tore(0.031, 0.003, 30), acier, Vector3(0, yd, 0))
			_boule(I, m, 0.03, acier, Vector3(0, 0.154, 0), Vector3(1, 0.45, 1))
			I._part(m, I._cyl(0.009, 0.01, 0.016, 16), _c(I, T_BLANC, 0.4), Vector3(0, 0.174, 0))
			I._part(m, I._cyl(0.0022, 0.0022, 0.003, 8), noir, Vector3(0, 0.176, 0.0095), Vector3(90, 0, 0))
			for kd in range(8):
				_boule(I, m, 0.0075 + 0.003 * (kd % 3), _c(I, [Color(0.98, 0.9, 0.2), Color(0.3, 0.85, 0.4), Color(1, 1, 1)][kd % 3], 0.4), Vector3(cos(kd * 2.4) * 0.0315, 0.035 + kd * 0.012, sin(kd * 2.4) * 0.0315), Vector3(1, 1.3, 0.3) if absf(sin(kd * 2.4)) > 0.7 else Vector3(0.3, 1.3, 1))


## Le bord du tricorne : t de 0 (contre la calotte) à 1 (le galon), a : l'angle.
static func _tricorne_pt(t: float, a: float) -> Vector3:
	var pointe: float = pow(0.5 + 0.5 * cos(a * 3.0), 1.5)
	var r: float = lerpf(0.09, lerpf(0.118, 0.215, pointe), t)
	var y: float = 0.022 + lerpf(0.115, 0.03, pointe) * pow(t, 1.25)
	return Vector3(cos(a) * r, y, sin(a) * r)


static func _bord_tricorne() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in range(60):
		var a0: float = TAU * k / 60.0
		var a1: float = TAU * (k + 1) / 60.0
		for j in range(5):
			var p00: Vector3 = _tricorne_pt(j / 5.0, a0)
			var p01: Vector3 = _tricorne_pt(j / 5.0, a1)
			var p10: Vector3 = _tricorne_pt((j + 1) / 5.0, a0)
			var p11: Vector3 = _tricorne_pt((j + 1) / 5.0, a1)
			for q in [p00, p10, p11, p00, p11, p01]:
				st.set_smooth_group(0)
				st.add_vertex(q)
	st.index()
	st.generate_normals()
	return st.commit()


static func _double(mat: StandardMaterial3D) -> StandardMaterial3D:
	var d: StandardMaterial3D = mat.duplicate()
	d.cull_mode = BaseMaterial3D.CULL_DISABLED
	return d
