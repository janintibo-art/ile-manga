extends Node3D
## V268 : les villages sur pilotis de Maréa, la planète-océan. Dix villages, du grand port au hameau, chacun
## dans son style : Grand-Ponton (le comptoir, et l'Escale des Lumens où se pose le vaisseau), Lagon-Clair
## (bambou et palmes), Froidécume (les cabanes peintes du Nord), Mille-Lanternes (les toits retroussés, les
## jonques), Les Filets-Bleus (les pêcheurs), Cale-Sèche (le chantier naval), Cordelune (perché sur de hauts
## pieux, des ponts de corde), Bois-Flotté (des cabanes de bric et de broc), Les Roselières (des îles de
## roseaux qui flottent) et Tourne-Phare (un rocher, un phare, trois cabanes).
##
## Tout est bâti ici avec la boîte à outils (kit.gd) : un village tient en une douzaine de maillages (un par
## matière), ses bateaux à quai en un lot par modèle (bateaux.gd), ses planchers en boîtes où l'on marche.
## Le repère d'un village : son nœud est posé au milieu, tourné de son cap ; y = 0 au niveau zéro du monde
## (la mer est à MER, les planchers à PONT, comme les pontons de chez nous).
## Ce script dit aussi où le bateau ne passe pas (bloque), où il s'amarre (pontons), où l'on remonte de l'eau
## (echelles), et la forme du fond (fond_rel : un haut-fond de sable sous chaque village).

const Kit = preload("res://scripts/planete_v268/kit.gd")
const Bateaux = preload("res://scripts/planete_v268/bateaux.gd")
const Bancs = preload("res://scripts/pnj/bancs_v183.gd")
const PONT: float = 1.0
const MER: float = -0.42
const FOND: float = -38.0                 # (jusqu'à la V272 : le fond partout ailleurs)
const GRANDS_FONDS: float = -60.0         # V273 : la plaine des grands fonds
const RECIF: float = 165.0                # V273 : la largeur du récif autour d'un village (jusqu'au tombant)
## pos : par rapport au centre de la planète (x vers l'est, z vers le sud) ; cap : l'angle du village ;
## hf : la profondeur de son haut-fond.
const VILLAGES := [
	{"id": "grand_ponton", "nom": "Grand-Ponton", "pos": Vector2(0, -62), "cap": 0.0, "style": "comptoir", "plan": "croix", "rayon": 95.0, "hf": -4.2, "graine": 11},
	{"id": "lagon_clair", "nom": "Lagon-Clair", "pos": Vector2(-620, 380), "cap": 0.7, "style": "lagon", "plan": "arc", "rayon": 85.0, "hf": -1.9, "graine": 23},
	{"id": "froidecume", "nom": "Froidécume", "pos": Vector2(350, -820), "cap": 3.3, "style": "nord", "plan": "peigne", "rayon": 70.0, "hf": -5.5, "graine": 37},
	{"id": "mille_lanternes", "nom": "Mille-Lanternes", "pos": Vector2(760, 160), "cap": -1.2, "style": "lanternes", "plan": "grille", "rayon": 80.0, "hf": -3.6, "graine": 41},
	{"id": "filets_bleus", "nom": "Les Filets-Bleus", "pos": Vector2(-420, -520), "cap": 2.2, "style": "peche", "plan": "ligne", "rayon": 60.0, "hf": -4.4, "graine": 53},
	{"id": "cale_seche", "nom": "Cale-Sèche", "pos": Vector2(480, 620), "cap": -0.5, "style": "chantier", "plan": "ligne", "rayon": 65.0, "hf": -4.8, "graine": 67},
	{"id": "cordelune", "nom": "Cordelune", "pos": Vector2(-980, -180), "cap": 1.6, "style": "hauts", "plan": "hauts", "rayon": 50.0, "hf": -6.0, "graine": 71},
	{"id": "bois_flotte", "nom": "Bois-Flotté", "pos": Vector2(-140, 900), "cap": 0.2, "style": "flotte", "plan": "ligne", "rayon": 50.0, "hf": -3.4, "graine": 83},
	{"id": "roselieres", "nom": "Les Roselières", "pos": Vector2(1080, -520), "cap": -2.4, "style": "roseaux", "plan": "anneau", "rayon": 48.0, "hf": -2.6, "graine": 97},
	{"id": "tourne_phare", "nom": "Tourne-Phare", "pos": Vector2(-1100, 820), "cap": 0.9, "style": "nord", "plan": "rocher", "rayon": 42.0, "hf": -7.0, "graine": 101},
]
## murs : au choix pour chaque maison ; forme : celle du toit ; w, d, h : la largeur, la profondeur et la
## hauteur des murs (du plus petit au plus grand) ; bateaux : les modèles du village.
const STYLES := {
	"comptoir": {"murs": ["bordage", "cabane", "blanc", "bordage"], "toit": "tuiles", "forme": "pignon", "pont": "planches", "w": [5.0, 7.5], "d": [5.0, 7.0], "h": [3.0, 4.6], "lisere": "", "porte": "porte", "bateaux": ["barque", "peche", "voilier", "caboteur", "voilier", "barque"]},
	"lagon": {"murs": ["bambou", "natte", "bambou"], "toit": "palmes", "forme": "chaume", "pont": "pont", "w": [4.6, 6.0], "d": [4.6, 6.0], "h": [2.5, 2.9], "lisere": "", "porte": "natte", "bateaux": ["pirogue", "pirogue", "barque", "pirogue"]},
	"nord": {"murs": ["rouge", "rouge", "jaune", "blanc", "bleu", "rouge"], "toit": "ardoise", "forme": "pignon", "pont": "planches", "w": [4.6, 6.0], "d": [6.0, 8.0], "h": [2.8, 3.5], "lisere": "blanc", "porte": "porte_c", "bateaux": ["peche", "barque", "peche", "voilier"]},
	"lanternes": {"murs": ["laque", "enduit", "bordage", "laque"], "toit": "tuiles_v", "forme": "pagode", "pont": "pont", "w": [5.0, 7.0], "d": [5.0, 6.5], "h": [3.0, 3.6], "lisere": "laque_r", "porte": "laque_r", "bateaux": ["jonque", "barque", "barque", "jonque", "barque"]},
	"peche": {"murs": ["cabane", "bordage", "flotte", "bleu"], "toit": "ardoise", "forme": "pignon", "pont": "planches", "w": [4.5, 6.0], "d": [5.0, 6.5], "h": [2.7, 3.3], "lisere": "", "porte": "porte_c", "bateaux": ["peche", "peche", "barque", "peche"]},
	"chantier": {"murs": ["bordage", "planches", "cabane"], "toit": "tole", "forme": "pignon", "pont": "planches", "w": [5.5, 8.0], "d": [6.0, 8.0], "h": [3.2, 4.4], "lisere": "", "porte": "porte", "bateaux": ["caboteur", "barque", "voilier", "peche"]},
	"hauts": {"murs": ["bambou", "flotte"], "toit": "chaume", "forme": "cone", "pont": "pont", "w": [4.4, 5.4], "d": [4.4, 5.4], "h": [2.4, 2.8], "lisere": "", "porte": "natte", "bateaux": ["barque", "pirogue", "barque"]},
	"flotte": {"murs": ["flotte", "tole", "cabane", "flotte"], "toit": "tole", "forme": "appentis", "pont": "flotte", "w": [3.6, 5.0], "d": [3.6, 5.0], "h": [2.4, 3.2], "lisere": "", "porte": "porte", "bateaux": ["barque", "barque", "peche", "barque"]},
	"roseaux": {"murs": ["paille"], "toit": "paille", "forme": "dome", "pont": "natte", "w": [4.0, 5.0], "d": [4.6, 5.6], "h": [1.2, 1.4], "lisere": "", "porte": "natte", "bateaux": ["roseau", "roseau", "roseau", "barque"]},
}
## Le rocher de Tourne-Phare : (rayon, hauteur), du pied au sommet plat où se dresse le phare.
const ROCHER := [Vector2(24.0, -7.0), Vector2(18.5, -2.4), Vector2(15.0, -0.5), Vector2(12.8, 1.2), Vector2(10.2, 3.5), Vector2(7.6, 5.7), Vector2(5.6, 7.1), Vector2(0.0, 7.3)]
const TEINTES := [Color(0.72, 0.16, 0.14), Color(0.14, 0.36, 0.55), Color(0.93, 0.9, 0.82), Color(0.16, 0.45, 0.32), Color(0.9, 0.68, 0.16), Color(0.1, 0.5, 0.52), Color(0.45, 0.25, 0.14)]

var centre := Vector3.ZERO           # le centre de la planète (monde)
var faits: int = 0                   # les villages déjà bâtis
var noeuds: Array = []               # le nœud de chaque village
var infos: Array = []                # par village : ses obstacles, ses bateaux, ses lampes…
var pontons: Array = []              # où le bateau du joueur s'amarre : {name, start, end, axis, side, length} (monde)
var echelles: Array = []             # où l'on remonte de l'eau : {pied, haut, face} (monde)
var triangles: int = 0
static var _mats: Dictionary = {}
var _nuit: float = -1.0
var _clock: float = 0.0
# le village en cours de construction
var _k: RefCounted
var _st: Dictionary
var _rng := RandomNumberGenerator.new()
var _info: Dictionary
var _xf := Transform3D()
var _occupes: Array = []
var _niveau: int = 0


# =================================================================== les matières

static func _tex(chemin: String) -> Texture2D:
	var p: String = "res://assets/textures/" + chemin
	return load(p) if ResourceLoader.exists(p) else null


static func _m(chemin: String, teinte := Color(1, 1, 1), rugueux: float = 0.85, deux_faces: bool = false, k: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = teinte
	m.roughness = rugueux
	if chemin != "":
		m.albedo_texture = _tex(chemin)
		var n: Texture2D = _tex(chemin.replace(".png", "_n.png"))
		if n != null:
			m.normal_enabled = true
			m.normal_texture = n
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.uv1_scale = Vector3(k, k, k)
	if deux_faces:
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


static func matieres() -> Dictionary:
	if not _mats.is_empty():
		return _mats
	_mats = {
		"planches": _m("azur/planches.png", Color(1, 1, 1), 0.85, true), "pont": _m("carene/pont.png", Color(0.95, 0.9, 0.82), 0.85, true),
		"bordage": _m("carene/bordage.png"), "cabane": _m("carene/planches_cabane.png"),
		"blanc": _m("beau161/bois_peint.png", Color(0.95, 0.94, 0.9)), "rouge": _m("beau161/bois_peint.png", Color(0.66, 0.15, 0.12)),
		"jaune": _m("beau161/bois_peint.png", Color(0.93, 0.72, 0.2)), "bleu": _m("beau161/bois_peint.png", Color(0.2, 0.42, 0.6)),
		"vert": _m("beau161/bois_peint.png", Color(0.2, 0.5, 0.36)),
		"tuiles": _m("azur/tuiles.png", Color(1, 1, 1), 0.8, true), "tuiles_v": _m("hautefond/ardoise_hf.png", Color(0.55, 1.0, 0.8), 0.45, true),
		"ardoise": _m("hautefond/ardoise_hf.png", Color(1, 1, 1), 0.7, true), "chaume": _m("ramure/chaume.png", Color(1, 1, 1), 0.95, true),
		"palmes": _m("pirates/palmes.png", Color(1, 1, 1), 0.95, true), "bambou": _m("beau163/bambou.png"), "natte": _m("beau171/natte.png", Color(1, 1, 1), 0.9, true),
		"paille": _m("beau165/paille_tressee.png", Color(1.0, 0.95, 0.8), 0.95, true), "flotte": _m("beau163/bois_flotte.png", Color(0.9, 0.88, 0.84), 0.9, true),
		"tole": _m("boucan/tole_rouille.png", Color(1, 1, 1), 0.6, true), "corde": _m("beau161/corde.png", Color(1, 1, 1), 0.95, false, 2.0),
		"toile_b": _m("carene/toile_bleue.png", Color(1, 1, 1), 0.95, true), "toile_r": _m("carene/toile_rouge.png", Color(1, 1, 1), 0.95, true),
		"voile": _m("pirates/voile_blanche.png", Color(1, 1, 1), 0.95, true), "voile_rouge": _m("pirates/voile_rouge.png", Color(1, 1, 1), 0.95, true),
		"porte": _m("azur/porte.png", Color(0.5, 0.36, 0.24), 0.7), "porte_c": _m("azur/porte.png", Color(0.2, 0.5, 0.52), 0.7),
		"laque": _m("carene/bordage.png", Color(0.42, 0.2, 0.15), 0.6), "laque_r": _m("", Color(0.7, 0.1, 0.08), 0.45),
		"sable": _m("mer/sable_fond.png", Color(1, 1, 1), 0.95, false, 0.25), "roche": _m("mer/roche_recif.png", Color(0.8, 0.8, 0.8), 0.9, false, 0.3),
		"enduit": _m("azur/enduit.png", Color(0.97, 0.96, 0.93), 0.8), "enduit_r": _m("azur/enduit.png", Color(0.75, 0.14, 0.12), 0.8),
		"metal": _m("", Color(0.16, 0.17, 0.19), 0.5), "bois": _m("carene/bordage.png", Color(0.62, 0.5, 0.4), 0.8, true),
		"lumen": _m("azur/dalles.png", Color(0.62, 0.6, 0.78), 0.45, false, 0.5),
	}
	(_mats["metal"] as StandardMaterial3D).metallic = 0.7
	# les vitres : sombres le jour, éclairées la nuit (regler_nuit)
	var v := _m("azur/fenetre.png", Color(1, 1, 1), 0.2)
	v.emission_enabled = true
	v.emission_texture = _tex("azur/fenetre_lum.png")
	v.emission = Color(1.0, 0.82, 0.5)
	v.emission_energy_multiplier = 0.0
	_mats["vitre"] = v
	# les lampions, les fanaux : du papier éclairé de l'intérieur
	for e in [["lampion", Color(1.0, 0.36, 0.2)], ["fanal", Color(1.0, 0.85, 0.55)], ["lueur", Color(0.75, 0.7, 1.0)]]:
		var l := _m("", e[1], 0.6)
		l.emission_enabled = true
		l.emission = e[1]
		l.emission_energy_multiplier = 0.25
		_mats[e[0]] = l
	# le filet : un quadrillage à jours
	var f := _m("azur/filet.png", Color(0.75, 0.8, 0.85), 1.0, true)
	f.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	f.alpha_scissor_threshold = 0.35
	_mats["filet"] = f
	# la peinture des bateaux : teintée par la couleur de chaque bateau
	var p := _m("beau161/bois_peint.png", Color(1, 1, 1), 0.6, true)
	p.vertex_color_use_as_albedo = true
	_mats["peinture"] = p
	return _mats


# =================================================================== le fond de la mer

## Le bruit de valeur (0..1), lisse, le même partout et à chaque partie (pour le relief du fond).
static func bruit(x: float, z: float) -> float:
	var ix: float = floorf(x)
	var iz: float = floorf(z)
	var fx: float = x - ix
	var fz: float = z - iz
	fx = fx * fx * (3.0 - 2.0 * fx)
	fz = fz * fz * (3.0 - 2.0 * fz)
	var a: float = _h2(ix, iz)
	var b: float = _h2(ix + 1.0, iz)
	var c: float = _h2(ix, iz + 1.0)
	var d: float = _h2(ix + 1.0, iz + 1.0)
	return lerpf(lerpf(a, b, fx), lerpf(c, d, fx), fz)


static func _h2(x: float, z: float) -> float:
	var h: float = sin(x * 127.1 + z * 311.7) * 43758.5453
	return h - floorf(h)


## V273 : les grands fonds, au large : une plaine de sable sombre vers 60 m, de longues ondulations (± 12 m)
## et des dunes (± 3 m).
static func large_rel(x: float, z: float) -> float:
	var dunes: float = sin(x * 0.045 + sin(z * 0.013) * 2.0) * 1.6 + sin(z * 0.031 - x * 0.012) * 1.1
	return GRANDS_FONDS + (bruit(x / 420.0, z / 420.0) - 0.5) * 24.0 + dunes


## La hauteur du fond en un point (par rapport au centre de la planète).
## V273 : sous chaque village, son haut-fond de sable ; autour, le récif : un plateau de 7 à 14 m, bosselé ; à
## 165 m environ du bord du village (le bord est irrégulier), le tombant : une paroi qui plonge vers les grands
## fonds. Et le rocher de Tourne-Phare (la seule terre de Maréa).
static func fond_rel(x: float, z: float) -> float:
	var hl: float = large_rel(x, z)
	var h: float = hl
	for v in VILLAGES:
		var p: Vector2 = v["pos"]
		var d: float = Vector2(x - p.x, z - p.y).length()
		var r: float = v["rayon"]
		if d < r + RECIF + 45.0:
			var plateau: float = minf(-10.5 + (bruit(x / 23.0 + 7.0, z / 23.0 + 3.0) - 0.5) * 7.0, -2.6)
			var hs: float = lerpf(float(v["hf"]), plateau, smoothstep(r * 0.7, r + 55.0, d))
			var bord: float = (bruit(x / 60.0 + 31.0, z / 60.0 + 17.0) - 0.5) * 40.0
			h = maxf(h, lerpf(hs, hl, smoothstep(r + RECIF + bord - 24.0, r + RECIF + bord + 22.0, d)))
			if str(v["plan"]) == "rocher" and d < 24.0:
				for q in range(ROCHER.size() - 1):
					var r0: Vector2 = ROCHER[q]
					var r1: Vector2 = ROCHER[q + 1]
					if d <= r0.x and d >= r1.x:
						h = maxf(h, lerpf(r0.y, r1.y, (r0.x - d) / maxf(r0.x - r1.x, 0.001)))
	return h


## V273 : où est-on ? [zone, indice du village le plus proche] ; zone : « lagune » (sous le village), « recif »,
## « tombant », « large ».
static func zone_rel(x: float, z: float) -> Array:
	var best: int = -1
	var bd: float = INF
	for i in range(VILLAGES.size()):
		var p: Vector2 = VILLAGES[i]["pos"]
		var d: float = Vector2(x - p.x, z - p.y).length() - float(VILLAGES[i]["rayon"])
		if d < bd:
			bd = d
			best = i
	var r: float = VILLAGES[best]["rayon"]
	var dd: float = bd + r
	if dd < r * 0.85:
		return ["lagune", best]
	var bord: float = (bruit(x / 60.0 + 31.0, z / 60.0 + 17.0) - 0.5) * 40.0
	if dd < r + RECIF + bord - 20.0:
		return ["recif", best]
	if dd < r + RECIF + bord + 22.0:
		return ["tombant", best]
	return ["large", best]


# =================================================================== la construction

func tous_faits() -> bool:
	return faits >= VILLAGES.size()


## Bâtit le village suivant. Faux quand il n'en reste plus.
func construire_un() -> bool:
	if tous_faits():
		return false
	var v: Dictionary = VILLAGES[faits]
	var t0: int = Time.get_ticks_usec()
	_k = Kit.new()
	_st = STYLES[str(v["style"])]
	_rng.seed = int(v["graine"])
	_occupes.clear()
	var pos: Vector2 = v["pos"]
	_xf = Transform3D(Basis(Vector3.UP, float(v["cap"])), centre + Vector3(pos.x, 0.0, pos.y))
	_info = {"id": v["id"], "nom": v["nom"], "centre": _xf.origin, "rayon": float(v["rayon"]), "rects": [], "ronds": [], "lots": {}, "lampes": [], "faisceaux": [], "bases": {}, "mm": {}, "maisons": [], "lieux": {}, "phares": []}
	var noeud := Node3D.new()
	noeud.name = "Village_%s" % str(v["id"])
	add_child(noeud)
	noeud.global_transform = _xf
	# (V273 : plus de calotte de sable sous le village : le fond de Maréa, fonds.gd, est partout)
	call("_plan_" + str(v["plan"]), v)
	_mouillage(int(float(v["rayon"]) / 9.0))
	var mis: Array = _k.maillages(noeud, matieres(), str(v["id"]), [])
	for mi in mis:
		var m: MeshInstance3D = mi
		# (le sable du fond ne porte pas d'ombre ; un village est une grande masse : il se voit de loin)
		if str(m.name).ends_with("_sable"):
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visibility_range_end = 2400.0
		m.set_meta("vu_v211", true)
		triangles += (m.mesh as ArrayMesh).surface_get_array_index_len(0) / 3
	_k.collisions(noeud, "Planchers_%s" % str(v["id"]))
	_poser_bateaux(noeud)
	for l in _info["lampes"]:
		noeud.add_child(l)
	for f in _info["faisceaux"]:
		noeud.add_child(f)
	infos.append(_info)
	noeuds.append(noeud)
	faits += 1
	_nuit = -1.0
	print("ILE_MANGA_V268: %s bâti en %d ms" % [str(v["nom"]), (Time.get_ticks_usec() - t0) / 1000])
	return true


func _v3(p: Vector2, y: float = PONT) -> Vector3:
	return Vector3(p.x, y, p.y)


## Le haut-fond de sable sous le village (une calotte), qu'on voit à travers l'eau. (Plus appelée depuis la V273.)
func _fond_sable(v: Dictionary) -> void:
	var r: float = float(v["rayon"]) + 90.0
	var pos: Vector2 = v["pos"]
	var inv: Basis = Basis(Vector3.UP, -float(v["cap"]))
	var na: int = 20
	var nr: int = 7
	var avant: Array = []
	for j in range(nr + 1):
		var rr: float = r * pow(float(j) / nr, 0.8)
		var ligne: Array = []
		for i in range(na + 1):
			var a: float = TAU * i / na
			var loc := Vector3(cos(a) * rr, 0, sin(a) * rr)
			var m: Vector3 = Basis(Vector3.UP, float(v["cap"])) * loc
			loc.y = fond_rel(pos.x + m.x, pos.y + m.z)
			ligne.append(loc)
		if j > 0:
			for i2 in range(na):
				var mat: String = "roche" if (avant[i2] as Vector3).y > MER - 0.6 or (ligne[i2] as Vector3).y > MER - 0.6 else "sable"
				_k.quad(mat, avant[i2], avant[i2 + 1], ligne[i2 + 1], ligne[i2], Vector2(avant[i2].x, avant[i2].z), Vector2(avant[i2 + 1].x, avant[i2 + 1].z), Vector2(ligne[i2 + 1].x, ligne[i2 + 1].z), Vector2(ligne[i2].x, ligne[i2].z))
		avant = ligne


# =================================================================== les pièces

## Un plancher sur pilotis : un rectangle (son centre, sa taille, son angle), à la hauteur « y ».
func _plancher(c: Vector2, t: Vector2, rot: float = 0.0, y: float = PONT, mat: String = "", pieux: bool = true) -> void:
	if mat == "":
		mat = str(_st["pont"])
	var b := Basis(Vector3.UP, rot)
	# (deux planchers qui se recouvrent ne sont jamais tout à fait à la même hauteur : pas de scintillement)
	_niveau = (_niveau + 1) % 4
	_k.boite(mat, Vector3(c.x, y - 0.06 - _niveau * 0.004, c.y), Vector3(t.x, 0.12, t.y), b, 0.5)
	# la ceinture, sous le bord
	for s in [-1.0, 1.0]:
		_k.boite("planches", Vector3(c.x, y - 0.2, c.y) + b.x * (t.x * 0.5 - 0.08) * s, Vector3(0.14, 0.2, t.y), b, 0.5, 2)
		_k.boite("planches", Vector3(c.x, y - 0.2, c.y) + b.z * (t.y * 0.5 - 0.08) * s, Vector3(t.x - 0.3, 0.2, 0.14), b, 0.5, 2)
	_k.collision(Vector3(c.x, y - 0.2, c.y), Vector3(t.x, 0.4, t.y), b)
	(_info["rects"] as Array).append([c, t * 0.5, rot])
	if not pieux:
		return
	var nx: int = maxi(1, int(ceil(t.x / 3.6)))
	var nz: int = maxi(1, int(ceil(t.y / 3.6)))
	var bas: float = minf(-3.2, float(VILLAGES[faits]["hf"]) - 0.4)
	for i in range(nx + 1):
		for j in range(nz + 1):
			if i > 0 and i < nx and j > 0 and j < nz and (i + j) % 2 == 1:
				continue
			var p: Vector3 = Vector3(c.x, 0, c.y) + b.x * (t.x * (float(i) / nx - 0.5) * 0.94) + b.z * (t.y * (float(j) / nz - 0.5) * 0.94)
			_k.pieu("planches", Vector3(p.x, bas, p.z), Vector3(p.x, y - 0.1, p.z), 0.13, 0.11, 6)


## Une allée de planches de « a » à « b », large de « w ».
func _allee(a: Vector2, b: Vector2, w: float, y: float = PONT) -> void:
	var d: Vector2 = b - a
	_plancher((a + b) * 0.5, Vector2(w, d.length() + w * 0.5), atan2(d.x, d.y), y)


## Un plancher rond (une île de roseaux, la plate-forme d'un phare, l'Escale).
func _rond(c: Vector2, r: float, y: float, mat: String, epais: float = 0.3, pieux: int = 0, cotes: int = 16) -> void:
	_k.tour(mat, Vector3(c.x, y - epais, c.y), [Vector2(0.0, 0.0), Vector2(r * 0.96, 0.0), Vector2(r, epais * 0.5), Vector2(r, epais), Vector2(0.0, epais)], cotes, 0.5)
	for q in range(3):
		_k.collision(Vector3(c.x, y - 0.2, c.y), Vector3(r * 2.0, 0.4, r * 1.155), Basis(Vector3.UP, q * PI / 3.0))
	(_info["ronds"] as Array).append([c, r])
	var bas: float = minf(-3.2, float(VILLAGES[faits]["hf"]) - 0.4)
	for i in range(pieux):
		var a: float = TAU * i / pieux
		_k.pieu("planches", Vector3(c.x + cos(a) * r * 0.86, bas, c.y + sin(a) * r * 0.86), Vector3(c.x + cos(a) * r * 0.86, y - epais + 0.02, c.y + sin(a) * r * 0.86), 0.16, 0.13, 6)


## Un ponton où le bateau du joueur s'amarre : de « a » (le village) à « b » (le large). Une bitte, une
## échelle, un fanal au bout.
func _ponton(a: Vector2, b: Vector2, nom: String) -> void:
	_allee(a, b, 2.4)
	var axe: Vector2 = (b - a).normalized()
	var cote := Vector2(-axe.y, axe.x)                       # axe × haut, comme boat_v29 (le bateau s'amarre de ce côté)
	var bout: Vector3 = _v3(b)
	var ax3 := Vector3(axe.x, 0, axe.y)
	var co3 := Vector3(cote.x, 0, cote.y)
	_k.tour("planches", bout - ax3 * 0.4 + co3 * 0.85, [Vector2(0.14, 0.0), Vector2(0.12, 0.5), Vector2(0.17, 0.56), Vector2(0.0, 0.62)], 8)
	_echelle(b - axe * 1.2 - cote * 1.24, -cote)
	# le fanal du bout : un poteau, une lanterne
	var pf: Vector3 = bout + ax3 * 0.3 - co3 * 0.9
	_k.pieu("planches", pf, pf + Vector3.UP * 2.3, 0.06, 0.05, 6)
	_k.tour("fanal", pf + Vector3.UP * 2.3, [Vector2(0.05, 0.0), Vector2(0.15, 0.1), Vector2(0.15, 0.34), Vector2(0.0, 0.46)], 6, 1.0)
	pontons.append({"name": "Ponton_" + nom, "start": _xf * _v3(a), "end": _xf * bout, "axis": (_xf.basis * ax3).normalized(), "side": (_xf.basis * co3).normalized(), "length": (b - a).length()})
	# (le chenal par où le héros amène son bateau : aucun bateau n'y jette l'ancre)
	_info["chenal"] = [a, b + axe * 160.0]


## Une échelle du plancher jusque sous l'eau, au point « p », tournée vers « dehors ».
func _echelle(p: Vector2, dehors: Vector2, y: float = PONT) -> void:
	var o3 := Vector3(dehors.x, 0, dehors.y)
	var t3 := Vector3(-dehors.y, 0, dehors.x)
	var pied: Vector3 = _v3(p, 0.0) + o3 * 0.08
	for s in [-1.0, 1.0]:
		_k.pieu("planches", pied + t3 * 0.27 * s + Vector3.UP * (MER - 1.6), pied + t3 * 0.27 * s + Vector3.UP * (y + 0.9), 0.035, 0.035, 5)
	var n: int = int((y + 0.6 - (MER - 1.4)) / 0.3)
	for i in range(n):
		_k.pieu("planches", pied - t3 * 0.27 + Vector3.UP * (MER - 1.4 + i * 0.3), pied + t3 * 0.27 + Vector3.UP * (MER - 1.4 + i * 0.3), 0.025, 0.025, 4)
	echelles.append({"pied": _xf * Vector3(pied.x + o3.x * 0.5, MER, pied.z + o3.z * 0.5), "haut": _xf * (_v3(p, y + 0.1) - o3 * 0.9), "face": -(_xf.basis * o3).normalized()})


func _libre(c: Vector2, r: float) -> bool:
	for o in _occupes:
		if (c - (o[0] as Vector2)).length() < r + float(o[1]):
			return false
	return true


## Une maison : son centre, la direction de sa porte, sa largeur, sa profondeur, la hauteur de ses murs.
func _maison(c: Vector2, vers: Vector2, w: float, d: float, h: float, y: float = PONT, forme: String = "", mur: String = "") -> void:
	if forme == "":
		forme = str(_st["forme"])
	var murs: Array = _st["murs"]
	if mur == "":
		mur = str(murs[_rng.randi() % murs.size()])
	var toit: String = str(_st["toit"])
	var rot: float = atan2(vers.x, vers.y)
	var garde: Transform3D = _k.origine
	_k.origine = Transform3D(Basis(Vector3.UP, rot), Vector3(c.x, y, c.y))
	# (V271 : une hutte de roseaux est plus haute que ses murs : sa voûte)
	var hc: float = h + (w * 0.5 * 0.75 if forme == "dome" else 0.0)
	_k.collision(Vector3(0, hc * 0.5, 0), Vector3(w, hc, d))
	_occupes.append([c, maxf(w, d) * 0.62])
	# V270 : les maisons du village (leurs habitants y rentrent le soir : la porte est devant, côté « vers »)
	# V271 : et, plus bas, où est la porte sur la façade, le mur, la forme et la hauteur (pour bâtir le dedans)
	var fiche: Array = [c, vers, w, d, y]
	(_info["maisons"] as Array).append(fiche)
	var hd: float = d * 0.5
	var hw: float = w * 0.5
	match forme:
		"cone":
			# une case ronde, un toit de chaume en pointe
			var r: float = w * 0.5
			_k.tour(mur, Vector3.ZERO, [Vector2(r, 0.0), Vector2(r, h)], 12, 0.5)
			_k.tour(toit, Vector3(0, h - 0.25, 0), [Vector2(r + 0.75, 0.0), Vector2(r * 0.45, r * 0.8), Vector2(0.0, r * 1.45)], 12, 0.5)
			hd = r - 0.04
		"dome":
			# une hutte de roseaux : une voûte le long de la profondeur, deux pignons ronds
			var n: int = 7
			var rv: float = hw
			var avant: Vector3 = Vector3(-rv, 0.0, 0.0)
			for i in range(1, n + 1):
				var a: float = PI * i / n
				var p := Vector3(-cos(a) * rv, sin(a) * (h + rv * 0.75), 0.0)
				_k.quad(toit, Vector3(avant.x, avant.y, hd + 0.2), Vector3(p.x, p.y, hd + 0.2), Vector3(p.x, p.y, -hd - 0.2), Vector3(avant.x, avant.y, -hd - 0.2), Vector2(0, float(i - 1) / n * 3.0), Vector2(0, float(i) / n * 3.0), Vector2(d * 0.5, float(i) / n * 3.0), Vector2(d * 0.5, float(i - 1) / n * 3.0))
				for s in [-1.0, 1.0]:
					if s > 0.0:
						_k.tri(mur, Vector3(p.x, p.y, hd), Vector3(avant.x, avant.y, hd), Vector3(0, 0, hd), Vector2(p.x, -p.y) * 0.5, Vector2(avant.x, -avant.y) * 0.5, Vector2(0, 0))
					else:
						_k.tri(mur, Vector3(avant.x, avant.y, -hd), Vector3(p.x, p.y, -hd), Vector3(0, 0, -hd), Vector2(avant.x, -avant.y) * 0.5, Vector2(p.x, -p.y) * 0.5, Vector2(0, 0))
				avant = p
		_:
			_k.boite(mur, Vector3(0, h * 0.5, 0), Vector3(w, h, d), Basis.IDENTITY, 0.5, 3)
			var lis: String = str(_st["lisere"])
			if lis != "":
				for sx in [-1.0, 1.0]:
					for sz in [-1.0, 1.0]:
						_k.boite(lis, Vector3(sx * hw, h * 0.5, sz * hd), Vector3(0.16, h, 0.16), Basis.IDENTITY, 0.5, 3)
			match forme:
				"pignon":
					# (le faîte le long de la profondeur : le pignon regarde l'allée)
					_k.toit_pignon(toit, mur, Vector3(0, h, 0), w, d, w * _rng.randf_range(0.36, 0.5), Basis.IDENTITY, 0.45)
					if lis != "":
						_k.boite(lis, Vector3(0, h + 0.02, hd + 0.01), Vector3(w, 0.14, 0.05), Basis.IDENTITY, 0.5)
				"chaume":
					_k.toit_pans(toit, Vector3(0, h - 0.1, 0), w, d, w * 0.78, Basis.IDENTITY, 0.95, d * 0.3, 0.0, -0.18)
				"pagode":
					_k.toit_pans(toit, Vector3(0, h, 0), w, d, w * 0.36, Basis.IDENTITY, 1.0, d * 0.5, 0.5, 0.14)
					_k.boite("laque_r", Vector3(0, h + w * 0.36 + 0.02, 0), Vector3(0.22, 0.2, d * 0.5 + 0.5))
					_k.boite("laque_r", Vector3(0, h - 0.12, 0), Vector3(w + 0.3, 0.2, d + 0.3), Basis.IDENTITY, 0.5, 3)
				"appentis":
					# un toit d'une seule pente, en tôle, qui penche de travers
					var pente: float = _rng.randf_range(0.12, 0.26)
					var bt := Basis(Vector3.RIGHT, pente) * Basis(Vector3.FORWARD, _rng.randf_range(-0.04, 0.04))
					_k.boite(toit, Vector3(0, h + d * 0.5 * tan(pente) * 0.5 + 0.08, 0), Vector3(w + 0.8, 0.06, (d + 0.9) / cos(pente)), bt, 0.5)
					_k.boite(mur, Vector3(0, h + d * 0.25 * tan(pente), -hd + 0.03), Vector3(w, d * 0.5 * tan(pente), 0.06), Basis.IDENTITY, 0.5)
					# un tuyau de poêle
					_k.pieu("metal", Vector3(hw * 0.5, h, -hd * 0.3), Vector3(hw * 0.5, h + 1.5, -hd * 0.3), 0.08, 0.08, 6)
	# la porte (devant, vers l'allée), une marche, deux fenêtres ; d'autres sur les côtés
	var pm: String = str(_st["porte"])
	var px: float = _rng.randf_range(-0.3, 0.3) * hw
	fiche.append_array([0.0 if forme == "dome" else px, mur, forme, h])
	if forme == "dome":
		_k.quad(pm, Vector3(-0.45, 0.02, hd + 0.03), Vector3(0.45, 0.02, hd + 0.03), Vector3(0.45, 1.5, hd + 0.03), Vector3(-0.45, 1.5, hd + 0.03))
	else:
		_k.quad(pm, Vector3(px - 0.5, 0.02, hd + 0.03), Vector3(px + 0.5, 0.02, hd + 0.03), Vector3(px + 0.5, 2.05, hd + 0.03), Vector3(px - 0.5, 2.05, hd + 0.03))
		_k.boite("planches", Vector3(px, 2.12, hd + 0.05), Vector3(1.25, 0.12, 0.1))
		if forme != "cone":
			for fx in [px - 1.55, px + 1.55]:
				if absf(fx) < hw - 0.6:
					_fenetre(Vector3(fx, 1.5, hd + 0.03), Vector3.RIGHT)
			for sx2 in [-1.0, 1.0]:
				var nf: int = 2 if d > 5.6 else 1
				for q in range(nf):
					_fenetre(Vector3(sx2 * (hw + 0.03), 1.5, (float(q) - (nf - 1) * 0.5) * d * 0.42), Vector3(0, 0, -sx2))
			# un étage : des fenêtres en haut aussi, et sous le pignon
			if h > 4.0:
				for fx2 in [-hw * 0.45, hw * 0.45]:
					_fenetre(Vector3(fx2, 3.5, hd + 0.03), Vector3.RIGHT)
		else:
			_fenetre(Vector3(0, 1.5, -(hd + 0.06)), Vector3.LEFT, 0.7)
	# ce qui traîne devant : un tonneau, une caisse, un banc, une lanterne à la porte
	var quoi: int = _rng.randi() % 5
	var cx: float = (hw - 0.5) * (1.0 if px < 0.0 else -1.0)
	if forme in ["dome", "cone"]:
		cx = hw + 0.6
	if quoi == 0:
		_k.tour("bordage", Vector3(cx, 0, hd + 0.5), [Vector2(0.3, 0.0), Vector2(0.38, 0.42), Vector2(0.3, 0.88), Vector2(0.0, 0.88)], 8)
	elif quoi == 1:
		_k.boite("planches", Vector3(cx, 0.3, hd + 0.55), Vector3(0.75, 0.6, 0.6), Basis(Vector3.UP, 0.3))
		_k.boite("planches", Vector3(cx + 0.1, 0.82, hd + 0.5), Vector3(0.5, 0.42, 0.45), Basis(Vector3.UP, -0.4))
	elif quoi == 2:
		_k.boite("planches", Vector3(cx, 0.45, hd + 0.35), Vector3(1.3, 0.07, 0.38))
		for sb in [-0.5, 0.5]:
			_k.boite("planches", Vector3(cx + sb, 0.22, hd + 0.35), Vector3(0.08, 0.44, 0.34))
	elif quoi == 3 and forme not in ["dome", "cone"]:
		_k.quad("filet", Vector3(cx - 0.9, 0.5, hd + 0.06), Vector3(cx + 0.9, 0.5, hd + 0.06), Vector3(cx + 0.9, 2.3, hd + 0.06), Vector3(cx - 0.9, 2.3, hd + 0.06), Vector2(0, 1.5), Vector2(1.5, 1.5), Vector2(1.5, 0), Vector2(0, 0))
	var lm: String = "lampion" if str(_st["forme"]) == "pagode" else "fanal"
	if forme != "dome":
		_k.tour(lm, Vector3(px + 0.85, 2.0, hd + 0.22), [Vector2(0.04, 0.0), Vector2(0.11, 0.08), Vector2(0.11, 0.26), Vector2(0.03, 0.36)], 6, 1.0)
	_k.origine = garde


## V271 : le point devant la porte d'une maison (repère du village, sur le plancher) : la fiche de _info["maisons"].
static func devant_porte(mz: Array) -> Vector2:
	var c: Vector2 = mz[0]
	var vers: Vector2 = (mz[1] as Vector2).normalized()
	var d: float = float(mz[3])
	var px: float = float(mz[5]) if mz.size() > 5 else 0.0
	# (le côté droit de la façade, vu de dehors : l'axe x de la maison)
	return c + vers * (d * 0.5 + 0.7) + Vector2(vers.y, -vers.x) * px


## Une fenêtre : son milieu, la direction de sa largeur (elle regarde du côté « largeur × haut »).
func _fenetre(c: Vector3, large: Vector3, l: float = 0.95) -> void:
	var hx: Vector3 = large * l * 0.5
	var hy: Vector3 = Vector3.UP * 0.55
	var dehors: Vector3 = large.cross(Vector3.UP)
	_k.quad("vitre", c - hx - hy, c + hx - hy, c + hx + hy, c - hx + hy, Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0))
	_k.boite("planches", c - hy - Vector3.UP * 0.05 + dehors * 0.04, Vector3(absf(large.x) * (l + 0.2) + absf(large.z) * 0.12, 0.08, absf(large.z) * (l + 0.2) + absf(large.x) * 0.12))


## Une rangée de maisons le long d'une allée (de « a » à « b »), du côté « cote » (1 ou -1), chacune sur son
## plancher ; « n » maisons au plus ; « bord » : la demi-largeur de l'allée.
func _rangee(a: Vector2, b: Vector2, cote: float, n: int, bord: float, y: float = PONT) -> int:
	var axe: Vector2 = (b - a).normalized()
	var nrm := Vector2(-axe.y, axe.x) * cote
	var long: float = (b - a).length()
	var s: float = 0.8
	var posees: int = 0
	while posees < n and s < long - 2.0:
		var w: float = _rng.randf_range(float(_st["w"][0]), float(_st["w"][1]))
		var d: float = _rng.randf_range(float(_st["d"][0]), float(_st["d"][1]))
		var h: float = _rng.randf_range(float(_st["h"][0]), float(_st["h"][1]))
		if s + w + 1.0 > long + 1.5:
			break
		var c: Vector2 = a + axe * (s + w * 0.5 + 0.5) + nrm * (bord + d * 0.5 + 0.9)
		if _libre(c, maxf(w, d) * 0.62):
			_plancher(a + axe * (s + w * 0.5 + 0.5) + nrm * (bord + (d + 1.5) * 0.5 - 0.05), Vector2(d + 1.5, w + 1.0), atan2(axe.x, axe.y), y)
			_maison(c, -nrm, w, d, h, y)
			posees += 1
		s += w + _rng.randf_range(1.6, 3.2)
	return posees


## Un bateau à quai : son modèle, où, son cap (0 : la proue vers -z du village), sa couleur.
func _bateau(modele: String, c: Vector2, cap: float, teinte: Color = Color(0, 0, 0, 0)) -> void:
	var dm: Dictionary = Bateaux.dims(modele)
	if teinte.a == 0.0:
		teinte = TEINTES[_rng.randi() % TEINTES.size()]
	var lots: Dictionary = _info["lots"]
	if not lots.has(modele):
		lots[modele] = []
	(lots[modele] as Array).append([Transform3D(Basis(Vector3.UP, cap), Vector3(c.x, MER, c.y)), teinte, _rng.randf() * TAU])
	(_info["ronds"] as Array).append([c, float(dm["L"]) * 0.42])
	# on peut sauter dedans : un fond où poser le pied
	_k.collision(Vector3(c.x, MER + float(dm["D"]) - float(dm["T"]) - 0.45, c.y), Vector3(float(dm["B"]) * 0.7, 0.3, float(dm["L"]) * 0.72), Basis(Vector3.UP, cap))


## Des bateaux amarrés le long d'un ponton (de « a » à « b »), d'un côté (1 ou -1), l'un derrière l'autre.
func _a_quai(a: Vector2, b: Vector2, cote: float, n: int, depart: float = 2.0) -> void:
	var axe: Vector2 = (b - a).normalized()
	var nrm := Vector2(-axe.y, axe.x) * cote
	var long: float = (b - a).length()
	var modeles: Array = _st["bateaux"]
	var s: float = depart
	for i in range(n):
		var modele: String = str(modeles[_rng.randi() % modeles.size()])
		var dm: Dictionary = Bateaux.dims(modele)
		var L: float = dm["L"]
		if s + L > long + 1.0:
			modele = "roseau" if "roseau" in modeles else "barque"
			dm = Bateaux.dims(modele)
			L = dm["L"]
			if s + L > long + 1.0:
				break
		var c: Vector2 = a + axe * (s + L * 0.5) + nrm * (1.2 + float(dm["B"]) * 0.5 + 0.35)
		# (le long du ponton, la proue vers le large ou vers le village)
		_bateau(modele, c, atan2(-axe.x, -axe.y) + (PI if _rng.randf() < 0.3 else 0.0) + _rng.randf_range(-0.05, 0.05))
		s += L + _rng.randf_range(1.0, 2.4)


## Des bateaux à l'ancre dans les eaux du village (« beaucoup de bateaux »), hors du chenal du ponton où le
## héros amène le sien, loin des planchers, des pilotis et des autres bateaux, là où il y a du fond.
func _mouillage(n: int) -> void:
	var modeles: Array = _st["bateaux"]
	var rayon: float = float(_info["rayon"])
	var chenal: Array = _info.get("chenal", [])
	var poses: int = 0
	var essais: int = 0
	while poses < n and essais < n * 16:
		essais += 1
		var modele: String = str(modeles[_rng.randi() % modeles.size()])
		var L: float = float(Bateaux.dims(modele)["L"])
		var ang: float = _rng.randf() * TAU
		var c: Vector2 = Vector2(cos(ang), sin(ang)) * _rng.randf_range(rayon * 0.3, rayon + 20.0 - L * 0.5)
		if _touche(c, L * 0.5 + 2.5):
			continue
		if chenal.size() == 2 and _au_segment(c, chenal[0], chenal[1]) < 12.0 + L * 0.5:
			continue
		var w: Vector3 = _xf * Vector3(c.x, 0.0, c.y)
		if fond_rel(w.x - centre.x, w.z - centre.z) > MER - 1.3:
			continue
		_bateau(modele, c, _rng.randf() * TAU)
		poses += 1


## Ce point (dans le village) touche-t-il un plancher, un pieu, un bateau, à « marge » près ?
func _touche(q: Vector2, marge: float) -> bool:
	for r in _info["rects"]:
		var rel: Vector2 = (q - (r[0] as Vector2)).rotated(float(r[2]))
		if absf(rel.x) < (r[1] as Vector2).x + marge and absf(rel.y) < (r[1] as Vector2).y + marge:
			return true
	for o in _info["ronds"]:
		if (q - (o[0] as Vector2)).length() < float(o[1]) + marge:
			return true
	return false


static func _au_segment(q: Vector2, a: Vector2, b: Vector2) -> float:
	var ab: Vector2 = b - a
	var t: float = clampf((q - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return (q - (a + ab * t)).length()


func _poser_bateaux(noeud: Node3D) -> void:
	var lots: Dictionary = _info["lots"]
	var mats: Dictionary = matieres()
	for modele in lots:
		var liste: Array = lots[modele]
		var am: ArrayMesh = Bateaux.maillage(str(modele))
		for s in range(am.get_surface_count()):
			if am.surface_get_material(s) == null:
				am.surface_set_material(s, mats.get(am.surface_get_name(s), null))
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = am
		mm.instance_count = liste.size()
		for i in range(liste.size()):
			mm.set_instance_transform(i, liste[i][0])
			mm.set_instance_color(i, liste[i][1])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Bateaux_%s" % str(modele)
		mmi.multimesh = mm
		mmi.visibility_range_end = 1100.0
		mmi.set_meta("vu_v211", true)
		var r: float = float(_info["rayon"]) + 30.0
		mmi.custom_aabb = AABB(Vector3(-r, -3.0, -r), Vector3(r * 2.0, 22.0, r * 2.0))
		noeud.add_child(mmi)
		(_info["mm"] as Dictionary)[modele] = mm


# =================================================================== les monuments

## Un phare : une tour blanche à bandes rouges sur son socle rond, la lanterne en haut, le faisceau la nuit.
func _phare(c: Vector2, haut: float, y: float = PONT) -> void:
	var p: Vector3 = _v3(c, y)
	var r0: float = haut * 0.13
	_k.tour("enduit", p, [Vector2(r0 * 1.25, 0.0), Vector2(r0 * 1.2, 0.5), Vector2(r0, 0.6), Vector2(r0 * 0.9, haut * 0.3)], 14, 0.5)
	_k.tour("enduit_r", p, [Vector2(r0 * 0.9, haut * 0.3), Vector2(r0 * 0.8, haut * 0.55)], 14, 0.5)
	_k.tour("enduit", p, [Vector2(r0 * 0.8, haut * 0.55), Vector2(r0 * 0.7, haut * 0.8)], 14, 0.5)
	# la galerie, la lanterne, le toit
	_k.tour("metal", p, [Vector2(r0 * 0.7, haut * 0.8), Vector2(r0 * 1.1, haut * 0.8 + 0.15), Vector2(r0 * 1.1, haut * 0.8 + 0.3), Vector2(r0 * 0.55, haut * 0.8 + 0.3)], 14, 1.0)
	for i in range(8):
		var a: float = TAU * i / 8.0
		_k.pieu("metal", p + Vector3(cos(a) * r0 * 1.05, haut * 0.8 + 0.3, sin(a) * r0 * 1.05), p + Vector3(cos(a) * r0 * 1.05, haut * 0.8 + 1.25, sin(a) * r0 * 1.05), 0.025, 0.025, 4)
	_k.tour("metal", p, [Vector2(r0 * 1.06, haut * 0.8 + 1.25), Vector2(r0 * 1.06, haut * 0.8 + 1.3)], 14, 1.0)
	_k.tour("fanal", p, [Vector2(r0 * 0.55, haut * 0.8 + 0.3), Vector2(r0 * 0.55, haut * 0.8 + 1.9)], 10, 1.0)
	_k.tour("enduit_r", p, [Vector2(r0 * 0.72, haut * 0.8 + 1.9), Vector2(r0 * 0.4, haut * 0.8 + 2.5), Vector2(0.0, haut * 0.8 + 3.1)], 10, 1.0)
	_k.quad("porte_c", p + Vector3(-0.5, 0.0, r0 * 1.24), p + Vector3(0.5, 0.0, r0 * 1.24), p + Vector3(0.5, 2.1, r0 * 1.2), p + Vector3(-0.5, 2.1, r0 * 1.2))
	# V271 : on entre dans le phare (sa porte regarde +z) : [centre, rayon du pied, hauteur du sol]
	(_info["phares"] as Array).append([c, r0 * 1.24, y])
	_k.collision(p + Vector3.UP * haut * 0.4, Vector3(r0 * 1.7, haut * 0.8, r0 * 1.7))
	_occupes.append([c, r0 * 1.6])
	# le faisceau : deux pinceaux de lumière qui tournent (la nuit) ; une lampe en haut
	var f := MeshInstance3D.new()
	f.name = "Faisceau_du_phare"
	var cm := CylinderMesh.new()
	cm.top_radius = 0.3
	cm.bottom_radius = 5.5
	cm.height = 150.0
	cm.radial_segments = 10
	cm.rings = 1
	cm.cap_top = false
	cm.cap_bottom = false
	f.mesh = cm
	var fm := StandardMaterial3D.new()
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	fm.cull_mode = BaseMaterial3D.CULL_DISABLED
	fm.albedo_color = Color(1.0, 0.92, 0.7, 0.05)
	fm.disable_fog = true
	f.material_override = fm
	f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f.set_meta("portee_libre", true)
	f.set_meta("hauteur", Vector3(p.x, p.y + haut * 0.8 + 1.1, p.z))
	f.visible = false
	(_info["faisceaux"] as Array).append(f)
	_lampe(Vector3(p.x, p.y + haut * 0.8 + 1.1, p.z), Color(1.0, 0.9, 0.65), 30.0, 3.0)


## Une lampe (allumée la nuit, éteinte de loin).
func _lampe(p: Vector3, teinte: Color, portee: float, force: float) -> void:
	var l := OmniLight3D.new()
	l.name = "Lampe_v268"
	l.position = p
	l.light_color = teinte
	l.omni_range = portee
	l.light_energy = force
	l.shadow_enabled = false
	l.distance_fade_enabled = true
	l.distance_fade_begin = 90.0
	l.distance_fade_length = 40.0
	l.visible = false
	l.set_meta("force", force)
	(_info["lampes"] as Array).append(l)


## Une halle ouverte : un toit sur des poteaux, des étals dessous.
func _halle(c: Vector2, t: Vector2, rot: float, toit: String, forme: String = "pignon") -> void:
	var garde: Transform3D = _k.origine
	_k.origine = Transform3D(Basis(Vector3.UP, rot), _v3(c))
	var h: float = 3.6
	var nx: int = maxi(1, int(t.x / 4.0))
	for i in range(nx + 1):
		for s in [-1.0, 1.0]:
			var x: float = t.x * (float(i) / nx - 0.5)
			_k.boite("bordage", Vector3(x, h * 0.5, s * t.y * 0.5), Vector3(0.24, h, 0.24), Basis.IDENTITY, 0.5, 3)
			_k.collision(Vector3(x, h * 0.5, s * t.y * 0.5), Vector3(0.3, h, 0.3))
	_k.boite("bordage", Vector3(0, h, t.y * 0.5), Vector3(t.x + 0.3, 0.22, 0.2))
	_k.boite("bordage", Vector3(0, h, -t.y * 0.5), Vector3(t.x + 0.3, 0.22, 0.2))
	if forme == "pagode":
		_k.toit_pans(toit, Vector3(0, h + 0.1, 0), t.x, t.y, t.y * 0.32, Basis.IDENTITY, 1.2, t.x * 0.55, 0.6, 0.16)
	else:
		_k.toit_pignon(toit, "", Vector3(0, h + 0.1, 0), t.y, t.x, t.y * 0.36, Basis(Vector3.UP, PI * 0.5), 0.7)
	# les étals : une table, un auvent rayé, des paniers
	var ne: int = maxi(1, int(t.x / 3.4))
	for e in range(ne):
		var ex: float = t.x * ((e + 0.5) / ne - 0.5)
		for s2 in [-1.0, 1.0]:
			if (e + int(s2)) % 3 == 0:
				continue
			var ez: float = s2 * (t.y * 0.5 - 1.3)
			_k.boite("planches", Vector3(ex, 0.85, ez), Vector3(2.2, 0.08, 1.0))
			for q in [-0.95, 0.95]:
				_k.boite("planches", Vector3(ex + q, 0.42, ez), Vector3(0.1, 0.84, 0.9))
			_k.collision(Vector3(ex, 0.45, ez), Vector3(2.2, 0.9, 1.0))
			for b in range(3):
				_k.tour("natte" if b != 1 else "corde", Vector3(ex - 0.7 + b * 0.7, 0.89, ez), [Vector2(0.18, 0.0), Vector2(0.26, 0.22), Vector2(0.0, 0.3)], 7, 1.0)
	_k.origine = garde
	_occupes.append([c, maxf(t.x, t.y) * 0.55])


## Une rangée de lampions (ou de fanions) tendue entre deux poteaux.
func _lampions(a: Vector2, b: Vector2, n: int, mat: String = "lampion", y: float = PONT) -> void:
	var pa: Vector3 = _v3(a, y)
	var pb: Vector3 = _v3(b, y)
	for p in [pa, pb]:
		_k.pieu("laque_r" if mat == "lampion" else "planches", p, p + Vector3.UP * 3.4, 0.07, 0.06, 6)
	var avant: Vector3 = pa + Vector3.UP * 3.3
	for i in range(1, n + 2):
		var t: float = float(i) / (n + 1)
		var p2: Vector3 = pa.lerp(pb, t) + Vector3.UP * (3.3 - sin(t * PI) * 0.55)
		_k.pieu("corde", avant, p2, 0.012, 0.012, 4)
		if i <= n:
			_k.tour(mat, p2 - Vector3.UP * 0.42, [Vector2(0.04, 0.0), Vector2(0.14, 0.1), Vector2(0.14, 0.28), Vector2(0.04, 0.38)], 6, 1.0)
		avant = p2


## Un séchoir à poisson : des chevalets, des perches, des morues qui pendent.
func _sechoir(c: Vector2, rot: float, long: float) -> void:
	var garde: Transform3D = _k.origine
	_k.origine = Transform3D(Basis(Vector3.UP, rot), _v3(c))
	for s in [-1.0, 1.0]:
		for q in [-1.0, 1.0]:
			_k.pieu("flotte", Vector3(s * long * 0.5, 0, q * 1.3), Vector3(s * long * 0.5, 3.0, 0), 0.06, 0.05, 5)
	for hh in [3.0, 2.2, 1.5]:
		var dz: float = (3.0 - hh) / 3.0 * 1.3
		for q2 in ([0.0] if hh == 3.0 else [-1.0, 1.0]):
			_k.pieu("flotte", Vector3(-long * 0.5 - 0.3, hh, q2 * dz), Vector3(long * 0.5 + 0.3, hh, q2 * dz), 0.035, 0.035, 5)
			var n: int = int(long / 0.3)
			for i in range(n):
				var x: float = -long * 0.5 + (i + 0.5) * long / n
				_k.quad("flotte", Vector3(x, hh - 0.55, q2 * dz - 0.07), Vector3(x, hh - 0.55, q2 * dz + 0.07), Vector3(x, hh - 0.03, q2 * dz + 0.05), Vector3(x, hh - 0.03, q2 * dz - 0.05))
	_k.origine = garde


## Un portique rouge (l'entrée de Mille-Lanternes).
func _portique(c: Vector2, rot: float, large: float) -> void:
	var garde: Transform3D = _k.origine
	_k.origine = Transform3D(Basis(Vector3.UP, rot), _v3(c))
	for s in [-1.0, 1.0]:
		_k.pieu("laque_r", Vector3(s * large * 0.5, 0, 0), Vector3(s * large * 0.47, 4.6, 0), 0.2, 0.17, 8)
		_k.collision(Vector3(s * large * 0.5, 2.3, 0), Vector3(0.4, 4.6, 0.4))
	_k.boite("laque_r", Vector3(0, 3.7, 0), Vector3(large + 0.9, 0.24, 0.22))
	_k.boite("laque_r", Vector3(0, 4.6, 0), Vector3(large + 2.0, 0.3, 0.34))
	_k.toit_pans("tuiles_v", Vector3(0, 4.75, 0), large + 2.0, 0.5, 0.35, Basis.IDENTITY, 0.25, large + 1.6, 0.3, 0.0)
	_k.origine = garde


## Une pagode à étages, sur la place.
func _pagode(c: Vector2, cote: float, etages: int) -> void:
	var garde: Transform3D = _k.origine
	_k.origine = Transform3D(Basis.IDENTITY, _v3(c))
	var y: float = 0.0
	var l: float = cote
	for e in range(etages):
		var h: float = 3.0 if e == 0 else 2.2
		_k.boite("laque" if e % 2 == 0 else "blanc", Vector3(0, y + h * 0.5, 0), Vector3(l, h, l), Basis.IDENTITY, 0.5, 3)
		for sx in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				_k.boite("laque_r", Vector3(sx * l * 0.5, y + h * 0.5, sz * l * 0.5), Vector3(0.2, h, 0.2), Basis.IDENTITY, 0.5, 3)
		for q in range(4):
			var b := Basis(Vector3.UP, q * PI * 0.5)
			_fenetre(b * Vector3(0, y + h * 0.55, l * 0.5 + 0.03), b * Vector3.RIGHT, 1.1)
		y += h
		_k.toit_pans("tuiles_v", Vector3(0, y, 0), l, l, 1.0 if e < etages - 1 else l * 0.6, Basis.IDENTITY, 1.3, 0.0 if e == etages - 1 else l * 0.55, 0.6, 0.12)
		if e < etages - 1:
			y += 0.45
			l *= 0.74
	_k.pieu("laque_r", Vector3(0, y + l * 0.6 - 0.1, 0), Vector3(0, y + l * 0.6 + 1.6, 0), 0.07, 0.02, 6)
	_k.quad("laque_r", Vector3(-0.6, 0.02, cote * 0.5 + 0.03), Vector3(0.6, 0.02, cote * 0.5 + 0.03), Vector3(0.6, 2.3, cote * 0.5 + 0.03), Vector3(-0.6, 2.3, cote * 0.5 + 0.03))
	_k.collision(Vector3(0, 3.0, 0), Vector3(cote, 6.0, cote))
	_k.origine = garde
	_occupes.append([c, cote * 0.8])


## Le chantier naval : une cale en pente, une coque sur ses bers (les couples nus à l'avant), une chèvre.
func _chantier(c: Vector2, rot: float) -> void:
	var garde: Transform3D = _k.origine
	_k.origine = Transform3D(Basis(Vector3.UP, rot), _v3(c))
	# la coque en construction : la quille, les couples, le bordé posé sur la moitié arrière
	var L: float = 16.0
	var B: float = 4.6
	var D: float = 2.6
	_k.boite("bordage", Vector3(0, 0.45, 0), Vector3(0.3, 0.3, L))
	for i in range(13):
		var s: float = -1.0 + 2.0 * i / 12.0
		var demi: float = B * 0.5 * (1.0 - pow(maxf(s, 0.0), 2.2) if s >= 0.0 else (1.0 - 0.2 * pow(-s, 2.4)))
		var avant := Vector3(0, 0.6, -s * L * 0.5)
		for j in range(1, 6):
			var t: float = j / 5.0
			var p := Vector3(demi * pow(t, 0.5), 0.6 + D * pow(t, 1.7), -s * L * 0.5)
			for sx in [-1.0, 1.0]:
				_k.pieu("bordage", Vector3(avant.x * sx, avant.y, avant.z), Vector3(p.x * sx, p.y, p.z), 0.06, 0.06, 4)
				if s < 0.1 and i < 12:
					var s1: float = -1.0 + 2.0 * (i + 1) / 12.0
					var demi1: float = B * 0.5 * (1.0 - pow(maxf(s1, 0.0), 2.2) if s1 >= 0.0 else (1.0 - 0.2 * pow(-s1, 2.4)))
					var av1 := Vector3(demi1 * pow((j - 1) / 5.0, 0.5), 0.6 + D * pow((j - 1) / 5.0, 1.7), -s1 * L * 0.5)
					var p1 := Vector3(demi1 * pow(t, 0.5), 0.6 + D * pow(t, 1.7), -s1 * L * 0.5)
					if sx > 0.0:
						_k.quad("flotte", avant, av1, p1, p)
					else:
						_k.quad("flotte", Vector3(-av1.x, av1.y, av1.z), Vector3(-avant.x, avant.y, avant.z), Vector3(-p.x, p.y, p.z), Vector3(-p1.x, p1.y, p1.z))
			avant = p
	# les bers et les étais
	for z in [-5.0, 0.0, 5.0]:
		_k.boite("planches", Vector3(0, 0.15, z), Vector3(B + 1.6, 0.3, 0.4))
		for sx2 in [-1.0, 1.0]:
			_k.pieu("planches", Vector3(sx2 * (B * 0.5 + 0.9), 0.1, z), Vector3(sx2 * B * 0.36, 1.9, z), 0.06, 0.06, 5)
	_k.collision(Vector3(0, 1.4, 0), Vector3(B * 0.8, 2.6, L * 0.9))
	# la chèvre : trois mâts, un palan, une charge
	var g := Vector3(B * 0.5 + 3.0, 0, -2.0)
	for a in [0.0, TAU / 3.0, TAU * 2.0 / 3.0]:
		_k.pieu("bordage", g + Vector3(cos(a) * 1.8, 0, sin(a) * 1.8), g + Vector3(0, 7.5, 0), 0.1, 0.08, 6)
	_k.pieu("corde", g + Vector3(0, 7.4, 0), g + Vector3(0, 2.4, 0), 0.02, 0.02, 4)
	_k.boite("planches", g + Vector3(0, 1.9, 0), Vector3(0.9, 0.9, 0.9), Basis(Vector3.UP, 0.4))
	# des planches en tas, un établi
	for q in range(4):
		_k.boite("pont", Vector3(-B * 0.5 - 2.4, 0.08 + q * 0.13, 2.0 + q * 0.1), Vector3(0.9, 0.12, 5.0), Basis(Vector3.UP, 0.05 * q))
	_k.boite("planches", Vector3(-B * 0.5 - 2.4, 0.85, -3.6), Vector3(1.0, 0.1, 2.4))
	for q2 in [-1.0, 1.0]:
		_k.boite("planches", Vector3(-B * 0.5 - 2.4, 0.42, -3.6 + q2), Vector3(0.9, 0.84, 0.1))
	_k.origine = garde
	_occupes.append([c, 9.5])


## Un pont de corde entre deux plates-formes hautes : des planches, deux mains courantes.
func _pont_corde(a: Vector3, b: Vector3) -> void:
	var d: Vector3 = b - a
	var long: float = d.length()
	var axe: Vector3 = d / long
	var cote: Vector3 = axe.cross(Vector3.UP).normalized()
	var n: int = maxi(4, int(long / 1.6))
	var avant: Vector3 = a
	for i in range(1, n + 1):
		var t: float = float(i) / n
		var p: Vector3 = a.lerp(b, t) - Vector3.UP * sin(t * PI) * long * 0.035
		var m: Vector3 = (avant + p) * 0.5
		var seg: Vector3 = p - avant
		var bs := Basis(cote, seg.normalized().cross(cote) * -1.0, seg.normalized() * -1.0).orthonormalized()
		_k.boite("flotte", m - Vector3.UP * 0.04, Vector3(1.3, 0.07, seg.length() + 0.02), bs, 0.5)
		_k.collision(m - Vector3.UP * 0.15, Vector3(1.3, 0.3, seg.length() + 0.1), bs)
		for s in [-1.0, 1.0]:
			_k.pieu("corde", avant + cote * 0.68 * s + Vector3.UP * 1.0, p + cote * 0.68 * s + Vector3.UP * 1.0, 0.02, 0.02, 4)
			_k.pieu("corde", p + cote * 0.68 * s, p + cote * 0.68 * s + Vector3.UP * 1.0, 0.012, 0.012, 4)
			_k.collision(m + cote * 0.74 * s + Vector3.UP * 0.5, Vector3(0.08, 1.0, seg.length()), bs)
		avant = p


## Une rampe de planches d'une hauteur à l'autre (de « a » à « b »).
func _rampe(a: Vector3, b: Vector3, w: float) -> void:
	var d: Vector3 = b - a
	var long: float = d.length()
	var axe: Vector3 = d / long
	var cote: Vector3 = axe.cross(Vector3.UP).normalized()
	var bs := Basis(cote, axe.cross(cote) * -1.0, axe * -1.0).orthonormalized()
	var m: Vector3 = (a + b) * 0.5
	_k.boite(str(_st["pont"]), m - bs.y * 0.06, Vector3(w, 0.12, long), bs, 0.5)
	_k.collision(m - bs.y * 0.2, Vector3(w, 0.4, long), bs)
	var n: int = int(long / 0.5)
	for i in range(n):
		_k.boite("planches", a + axe * (i + 0.5) * long / n + bs.y * 0.02, Vector3(w - 0.2, 0.04, 0.07), bs)
	(_info["rects"] as Array).append([Vector2(m.x, m.z), Vector2(w * 0.5, long * 0.5), atan2(d.x, d.z)])
	for t in [0.25, 0.75]:
		var p: Vector3 = a.lerp(b, t)
		for s in [-1.0, 1.0]:
			_k.pieu("planches", Vector3(p.x, -4.0, p.z) + cote * (w * 0.5 - 0.15) * s, p + cote * (w * 0.5 - 0.15) * s - Vector3.UP * 0.1, 0.11, 0.1, 6)


# =================================================================== les plans des villages

## Grand-Ponton : une grande place, quatre allées en croix, le phare à l'ouest, la halle sur la place, le
## grand quai à l'est ; au sud, l'allée de l'Escale monte à la plate-forme ronde où se pose le vaisseau.
func _plan_croix(_v: Dictionary) -> void:
	_plancher(Vector2(0, 0), Vector2(26, 24))
	_occupes.append([Vector2(0, 0), 14.0])
	_halle(Vector2(-3.0, -3.5), Vector2(13.0, 8.0), 0.0, "tuiles")
	# un puits de lumière : le mât aux fanions, au milieu
	_lampions(Vector2(8.5, -9.0), Vector2(8.5, 9.0), 7, "fanal")
	# les quatre allées
	_allee(Vector2(-13, 0), Vector2(-58, 0), 3.4)
	_allee(Vector2(13, 0), Vector2(60, 0), 5.0)
	_allee(Vector2(0, -12), Vector2(0, -56), 3.4)
	_allee(Vector2(0, 12), Vector2(0, 40), 3.4)
	_rangee(Vector2(-15, 0), Vector2(-52, 0), 1.0, 5, 1.7)
	_rangee(Vector2(-15, 0), Vector2(-52, 0), -1.0, 5, 1.7)
	_rangee(Vector2(0, -14), Vector2(0, -56), 1.0, 5, 1.7)
	_rangee(Vector2(0, -14), Vector2(0, -56), -1.0, 5, 1.7)
	_rangee(Vector2(15, 0), Vector2(58, 0), -1.0, 6, 2.5)
	_rangee(Vector2(0, 14), Vector2(0, 38), 1.0, 2, 1.7)
	_rangee(Vector2(0, 14), Vector2(0, 38), -1.0, 2, 1.7)
	# le phare, au bout de l'allée de l'ouest
	_rond(Vector2(-66, 0), 8.0, PONT, "planches", 0.3, 8)
	_phare(Vector2(-66, 0), 24.0)
	# la capitainerie : une grande maison à étage, au coin du quai
	_plancher(Vector2(66.5, -1.5), Vector2(11, 12))
	_maison(Vector2(66.5, -2.0), Vector2(0, 1), 8.5, 8.0, 5.2, PONT, "pignon", "blanc")
	# le grand quai : trois pontons vers le sud ; le premier est celui du héros
	_ponton(Vector2(20, 2.5), Vector2(20, 21), "grand_ponton")
	_allee(Vector2(34, 2.5), Vector2(34, 24), 2.4)
	_allee(Vector2(48, 2.5), Vector2(48, 24), 2.4)
	_a_quai(Vector2(34, 3), Vector2(34, 24), 1.0, 3)
	_a_quai(Vector2(34, 3), Vector2(34, 24), -1.0, 2)
	_a_quai(Vector2(48, 3), Vector2(48, 24), 1.0, 2)
	_bateau("caboteur", Vector2(62, 17), 0.0)
	_bateau("caboteur", Vector2(-8, -64), PI * 0.5)
	for z in [-30.0, -44.0]:
		_bateau("barque", Vector2(-9.0 - _rng.randf() * 2.0, z), _rng.randf() * TAU)
	# l'Escale des Lumens : la plate-forme ronde (le milieu de la planète), sa rampe, ses bornes de lumière
	var esc := Vector2(0, 62)
	_rond(esc, 15.0, 2.0, "lumen", 0.5, 10, 24)
	_rampe(Vector3(0, PONT, 41.5), Vector3(0, 2.0, 48.5), 3.4)
	_k.tour("lueur", Vector3(esc.x, 2.0, esc.y), [Vector2(9.2, 0.012), Vector2(9.6, 0.012)], 40, 1.0)
	_k.tour("lueur", Vector3(esc.x, 2.0, esc.y), [Vector2(4.0, 0.012), Vector2(4.25, 0.012)], 28, 1.0)
	for i in range(8):
		var a: float = TAU * (i + 0.5) / 8.0
		var pb := Vector3(esc.x + cos(a) * 13.6, 2.0, esc.y + sin(a) * 13.6)
		_k.tour("lumen", pb, [Vector2(0.3, 0.0), Vector2(0.2, 1.5)], 8, 1.0)
		_k.tour("lueur", pb, [Vector2(0.2, 1.5), Vector2(0.3, 1.75), Vector2(0.0, 2.2)], 8, 1.0)
	_lampe(Vector3(0, 6.0, 62), Color(0.75, 0.7, 1.0), 26.0, 1.6)
	_lampe(Vector3(0, 5.0, 0), Color(1.0, 0.8, 0.55), 24.0, 2.0)
	_lampe(Vector3(34, 4.0, 4), Color(1.0, 0.8, 0.55), 20.0, 1.6)
	# V270 : la vie de Grand-Ponton (les Ondins) : les étals de la criée, la gargote « La Bouée Tiède » et
	# sa terrasse, le guichet des navettes, des bancs, la lanterne de la Veillée des Deux Lunes, des caisses
	# au bout des pontons de pêche
	_lieu("criee_1", Vector2(-7.33, -1.75), Vector2(0, 1), "comptoir")
	_lieu("criee_2", Vector2(-3.0, -1.75), Vector2(0, 1), "comptoir")
	_lieu("criee_3", Vector2(-7.33, -5.2), Vector2(0, -1), "comptoir")
	_comptoir(Vector2(11.0, 5.8), Vector2(-1, 0), 2.6)
	_lieu("gargote", Vector2(12.0, 5.8), Vector2(-1, 0), "comptoir")
	_table_m(Vector2(4.6, 9.4), Vector2(0, 1), "terrasse_1")
	_table_m(Vector2(4.6, 3.2), Vector2(0, 1), "terrasse_2")
	_plancher(Vector2(25.7, 4.3), Vector2(4.6, 3.2))
	_guichet(Vector2(25.4, 4.6), Vector2(0, -1))
	_lieu("guichet", Vector2(25.4, 5.05), Vector2(0, -1), "comptoir")
	_banc_m(Vector2(4.2, -10.7), Vector2(0, 1), 1.8, "banc_1")
	_banc_m(Vector2(-11.7, 7.0), Vector2(1, 0), 1.8, "banc_2", "guitare")
	_banc_m(Vector2(63.0, 3.7), Vector2(0, 1), 1.8, "banc_3", "lire")
	var vl := Vector2(-5.0, 7.0)
	_k.pieu("planches", _v3(vl), _v3(vl, PONT + 3.0), 0.09, 0.07, 6)
	_k.tour("fanal", _v3(vl, PONT + 3.0), [Vector2(0.08, 0.0), Vector2(0.24, 0.16), Vector2(0.24, 0.5), Vector2(0.0, 0.66)], 8, 1.0)
	_k.collision(_v3(vl, PONT + 1.5), Vector3(0.3, 3.0, 0.3))
	for i2 in range(8):
		var a2: float = TAU * i2 / 8.0 + 0.2
		var q2: Vector2 = vl + Vector2(cos(a2), sin(a2)) * 2.9
		_lieu("veillee_%d" % (i2 + 1), q2, vl - q2, "debout")
	_caisse(Vector2(34.0, 23.0), Vector2(0, 1), "peche_1")
	_caisse(Vector2(48.0, 23.0), Vector2(0, 1), "peche_2")
	_lieu("capitainerie", Vector2(68.6, 3.4), Vector2(0, 1), "bras_croises")
	_lieu("quai_1", Vector2(29.0, 1.6), Vector2(0, 1), "debout")
	_lieu("quai_2", Vector2(43.0, 1.6), Vector2(0, 1), "debout")
	_lieu("ponton_2", Vector2(34.0, 12.0), Vector2(1, 0), "bras_croises")
	_lieu("phare", Vector2(-60.4, 1.3), Vector2(-1, 0), "bras_croises")
	_lieu("place", Vector2(-1.0, 9.5), Vector2(0, -1), "debout")
	_lampe(Vector3(-5, 4.2, 7), Color(1.0, 0.78, 0.5), 14.0, 1.2)
	# V274 : l'étal d'Hameçon, les articles de pêche, au coin du grand quai (face à l'allée de l'est)
	_plancher(Vector2(15.6, 4.85), Vector2(5.8, 5.3))   # (il mord sur la place et sur le quai : pas de joint)
	_etal_peche(Vector2(15.75, 4.0), Vector2(0, -1))
	_lieu("peche_etal", Vector2(15.75, 4.75), Vector2(0, -1), "comptoir")


## V270 : un lieu où un habitant se tient (repère du village) : sa place, la direction où il regarde, sa pose.
func _lieu(nom: String, p: Vector2, face: Vector2, pose: String, y: float = PONT) -> void:
	(_info["lieux"] as Dictionary)[nom] = [Vector3(p.x, y, p.y), Vector3(face.x, 0.0, face.y).normalized(), pose]


## V270 : un banc de planches (long « l », l'assise à 46 cm) ; « face » : où l'on regarde, assis. Il s'inscrit
## parmi les bancs où les habitants s'assoient juste (bancs_v183) ; son lieu s'appelle « nom ».
func _banc_m(c: Vector2, face: Vector2, l: float, nom: String, pose: String = "assis", y: float = PONT) -> void:
	var f := Vector3(face.x, 0, face.y).normalized()
	var rot: float = atan2(f.x, f.z)
	var b := Basis(Vector3.UP, rot)
	var p := Vector3(c.x, y, c.y)
	_k.boite("planches", p + Vector3(0, 0.42, 0), Vector3(l, 0.06, 0.42), b)
	_k.boite("planches", p - f * 0.2 + Vector3(0, 0.72, 0), Vector3(l, 0.34, 0.05), b * Basis(Vector3.RIGHT, -0.15))
	for s in [-1.0, 1.0]:
		_k.boite("planches", p + b.x * (l * 0.5 - 0.12) * s + Vector3(0, 0.2, 0), Vector3(0.08, 0.4, 0.38), b)
	_k.collision(p + Vector3(0, 0.22, 0), Vector3(l, 0.45, 0.42), b)
	Bancs.ajouter(_xf * Transform3D(b, p), 0.45, l, -0.21, 0.21)
	_lieu(nom, c, face, pose, y)


## V270 : une table de terrasse et ses deux bancs (le long de « axe ») ; deux lieux : nom_a, nom_b.
func _table_m(c: Vector2, axe: Vector2, nom: String, y: float = PONT) -> void:
	var a: Vector2 = axe.normalized()
	var b := Basis(Vector3.UP, atan2(a.x, a.y))
	var p := Vector3(c.x, y, c.y)
	_k.boite("planches", p + Vector3(0, 0.74, 0), Vector3(1.5, 0.06, 0.8), b)
	for s in [-1.0, 1.0]:
		for t in [-1.0, 1.0]:
			_k.boite("planches", p + b.x * 0.62 * s + b.z * 0.3 * t + Vector3(0, 0.36, 0), Vector3(0.07, 0.72, 0.07), b)
	_k.collision(p + Vector3(0, 0.38, 0), Vector3(1.5, 0.76, 0.8), b)
	# un pichet d'eau, deux bols
	_k.tour("vitre", p + Vector3(0.25, 0.77, 0.05), [Vector2(0.06, 0.0), Vector2(0.07, 0.12), Vector2(0.05, 0.2)], 8, 1.0)
	for q in [-0.4, 0.1]:
		_k.tour("planches", p + b.x * q + Vector3(0, 0.77, 0), [Vector2(0.04, 0.0), Vector2(0.08, 0.05)], 8, 1.0)
	_banc_m(c - a * 0.72, a, 1.5, nom + "_a", "assis", y)
	_banc_m(c + a * 0.72, -a, 1.5, nom + "_b", "assis", y)


## V270 : un comptoir (la gargote) : le plateau, le devant en planches peintes ; « face » : le côté des clients.
func _comptoir(c: Vector2, face: Vector2, l: float, y: float = PONT) -> void:
	var f := Vector3(face.x, 0, face.y).normalized()
	var b := Basis(Vector3.UP, atan2(f.x, f.z))
	var p := Vector3(c.x, y, c.y)
	_k.boite("bleu", p + Vector3(0, 0.5, 0), Vector3(l, 1.0, 0.55), b, 0.5, 1)
	_k.boite("planches", p + Vector3(0, 1.04, 0) + f * 0.05, Vector3(l + 0.1, 0.07, 0.7), b)
	_k.collision(p + Vector3(0, 0.52, 0), Vector3(l, 1.05, 0.6), b)
	# des marmites, des bols, une pile de galettes
	_k.tour("metal", p + Vector3(0, 1.08, 0) - b.x * 0.6, [Vector2(0.2, 0.0), Vector2(0.22, 0.26), Vector2(0.19, 0.28)], 10, 1.0)
	_k.tour("metal", p + Vector3(0, 1.08, 0) + b.x * 0.1, [Vector2(0.16, 0.0), Vector2(0.18, 0.2), Vector2(0.15, 0.22)], 10, 1.0)
	_k.tour("planches", p + Vector3(0, 1.08, 0) + b.x * 0.75, [Vector2(0.12, 0.0), Vector2(0.12, 0.14)], 10, 1.0)


## V270 : le guichet des navettes : une petite cabane ouverte sur l'allée, son comptoir, son toit, son
## panneau ; « face » : le côté des voyageurs.
func _guichet(c: Vector2, face: Vector2, y: float = PONT) -> void:
	var f := Vector3(face.x, 0, face.y).normalized()
	var b := Basis(Vector3.UP, atan2(f.x, f.z))
	var p := Vector3(c.x, y, c.y)
	var garde: Transform3D = _k.origine
	_k.origine = Transform3D(b, p)
	_k.boite("blanc", Vector3(0, 1.25, -1.1), Vector3(2.6, 2.5, 0.12), Basis.IDENTITY, 0.5)
	# (un seul mur de côté : on entre derrière le comptoir par l'autre)
	_k.boite("blanc", Vector3(1.25, 1.25, -0.4), Vector3(0.12, 2.5, 1.5), Basis.IDENTITY, 0.5)
	_k.pieu("planches", Vector3(-1.32, 0.0, 0.32), Vector3(-1.32, 2.5, 0.32), 0.06, 0.06, 6)
	_k.pieu("planches", Vector3(-1.32, 0.0, -1.1), Vector3(-1.32, 2.5, -1.1), 0.06, 0.06, 6)
	_k.boite("bleu", Vector3(0, 0.55, 0.3), Vector3(2.6, 1.1, 0.12), Basis.IDENTITY, 0.5)
	_k.boite("planches", Vector3(0, 1.13, 0.32), Vector3(2.7, 0.06, 0.45))
	_k.boite("ardoise", Vector3(0, 2.56, -0.35), Vector3(3.0, 0.1, 2.2))
	_k.collision(Vector3(0, 1.25, -1.1), Vector3(2.6, 2.5, 0.14))
	_k.collision(Vector3(1.25, 1.25, -0.4), Vector3(0.14, 2.5, 1.5))
	_k.collision(Vector3(0, 0.56, 0.3), Vector3(2.6, 1.12, 0.14))
	_k.origine = garde


## V274 : l'étal des articles de pêche (Hameçon, à Grand-Ponton) : un comptoir peint, un auvent de toile rouge
## sur quatre poteaux, au fond le râtelier des cannes (de toutes les longueurs), un filet tendu, des bouées, des
## paniers d'appâts, et l'enseigne : un poisson de bois au bout d'une potence. « face » : le côté des clients.
func _etal_peche(c: Vector2, face: Vector2, y: float = PONT) -> void:
	var f := Vector3(face.x, 0, face.y).normalized()
	var b := Basis(Vector3.UP, atan2(f.x, f.z))
	var garde: Transform3D = _k.origine
	_k.origine = Transform3D(b, Vector3(c.x, y, c.y))
	# le comptoir (le devant vers les clients : +z ici)
	_k.boite("bleu", Vector3(0, 0.52, 0.0), Vector3(3.0, 1.04, 0.5), Basis.IDENTITY, 0.5)
	_k.boite("planches", Vector3(0, 1.07, 0.05), Vector3(3.1, 0.06, 0.66))
	_k.collision(Vector3(0, 0.53, 0.0), Vector3(3.0, 1.06, 0.52))
	# les poteaux et l'auvent (il penche vers les clients)
	for px in [-1.65, 1.65]:
		for pz in [0.55, -2.1]:
			_k.pieu("planches", Vector3(px, 0.0, pz), Vector3(px, 2.6 if pz > 0.0 else 2.95, pz), 0.06, 0.05, 6)
	_k.boite("toile_r", Vector3(0, 2.82, -0.78), Vector3(3.7, 0.05, 3.2), Basis(Vector3.RIGHT, -0.11))
	for k in range(6):
		_k.quad("toile_b", Vector3(-1.85 + k * 0.62, 2.65, 0.82), Vector3(-1.85 + (k + 1) * 0.62, 2.65, 0.82), Vector3(-1.85 + (k + 0.5) * 0.62, 2.42, 0.86), Vector3(-1.85 + k * 0.62, 2.65, 0.82))
	# le râtelier : une barre, et les cannes debout, de toutes les longueurs
	_k.boite("planches", Vector3(0, 0.25, -1.95), Vector3(3.0, 0.08, 0.18))
	_k.boite("planches", Vector3(0, 1.6, -2.02), Vector3(3.0, 0.07, 0.08))
	var longueurs: Array = [2.2, 2.55, 1.8, 2.4, 2.1, 2.6, 1.7, 2.3, 2.5]
	for k2 in range(longueurs.size()):
		var x: float = -1.35 + k2 * 0.34
		var mat: String = ["bambou", "metal", "planches"][k2 % 3]
		_k.pieu(mat, Vector3(x, 0.3, -1.95), Vector3(x + 0.02, 0.3 + float(longueurs[k2]), -2.05), 0.018, 0.006, 5)
		_k.tour("metal", Vector3(x + 0.05, 0.52, -1.95), [Vector2(0.0, 0.0), Vector2(0.04, 0.0), Vector2(0.04, 0.04), Vector2(0.0, 0.04)], 8, 1.0)
	# un filet tendu sur le côté, des bouées
	_k.quad("filet", Vector3(1.62, 0.3, -1.9), Vector3(1.62, 0.3, 0.4), Vector3(1.62, 2.3, 0.4), Vector3(1.62, 2.3, -1.9), Vector2(0, 1.5), Vector2(1.5, 1.5), Vector2(1.5, 0), Vector2(0, 0))
	for k3 in range(3):
		_k.tour("rouge" if k3 % 2 == 0 else "blanc", Vector3(1.55, 1.0 + k3 * 0.42, -1.4 + k3 * 0.55), [Vector2(0.0, -0.13), Vector2(0.13, 0.0), Vector2(0.0, 0.13)], 10, 1.0)
	# des paniers d'appâts sur le comptoir, une bobine, une boîte à leurres
	for k4 in range(3):
		_k.tour("natte", Vector3(-1.1 + k4 * 0.45, 1.1, 0.05), [Vector2(0.12, 0.0), Vector2(0.15, 0.14), Vector2(0.14, 0.15)], 10, 1.0)
	_k.boite("laque_r", Vector3(0.7, 1.16, 0.0), Vector3(0.42, 0.1, 0.28))
	_k.tour("vert", Vector3(1.2, 1.1, 0.05), [Vector2(0.05, 0.0), Vector2(0.05, 0.08)], 10, 1.0)
	# l'enseigne : une potence, un poisson de bois peint
	_k.pieu("planches", Vector3(-1.65, 2.3, 0.55), Vector3(-1.65, 2.3, 1.35), 0.04, 0.04, 6)
	_k.pieu("corde", Vector3(-1.65, 2.3, 1.3), Vector3(-1.65, 2.05, 1.3), 0.008, 0.008, 4)
	_k.boite("jaune", Vector3(-1.65, 1.86, 1.3), Vector3(0.06, 0.28, 0.7), Basis.IDENTITY, 0.5)
	_k.tour("jaune", Vector3(-1.65, 1.86, 1.68), [Vector2(0.0, -0.18), Vector2(0.03, 0.0), Vector2(0.0, 0.18)], 4, 1.0)
	_k.origine = garde


## V270 : une caisse où s'asseoir (au bout d'un ponton : on y regarde la mer).
func _caisse(c: Vector2, face: Vector2, nom: String, y: float = PONT) -> void:
	var f := Vector3(face.x, 0, face.y).normalized()
	var b := Basis(Vector3.UP, atan2(f.x, f.z))
	var p := Vector3(c.x, y, c.y)
	_k.boite("planches", p + Vector3(0, 0.22, 0), Vector3(0.62, 0.44, 0.46), b, 0.5)
	_k.collision(p + Vector3(0, 0.22, 0), Vector3(0.62, 0.44, 0.46), b)
	Bancs.ajouter(_xf * Transform3D(b, p), 0.44, 0.62, -0.23, 0.23)
	_lieu(nom, c, face, "assis", y)


## Lagon-Clair : une promenade en arc sur le lagon, un faré devant chaque maison, le Grand Faré au milieu.
func _plan_arc(_v: Dictionary) -> void:
	var r: float = 46.0
	var n: int = 12
	var a0: float = -1.9
	var a1: float = 1.9
	var avant := Vector2(sin(a0) * r, -cos(a0) * r)
	for i in range(1, n + 1):
		var a: float = lerpf(a0, a1, float(i) / n)
		var p := Vector2(sin(a) * r, -cos(a) * r)
		_allee(avant, p, 2.4)
		# un bungalow au bout d'une petite passerelle, vers le large
		var m: Vector2 = (avant + p) * 0.5
		var dehors: Vector2 = m.normalized()
		if i % 6 != 0:
			var w: float = _rng.randf_range(4.6, 5.8)
			var cb: Vector2 = m + dehors * (5.0 + w * 0.5)
			_allee(m + dehors * 1.2, m + dehors * 4.4, 1.5)
			_plancher(cb, Vector2(w + 2.6, w + 2.6), atan2(dehors.x, dehors.y))
			_maison(cb + dehors * 0.6, -dehors, w, w, _rng.randf_range(2.5, 2.9))
			_echelle(cb + dehors * (w * 0.5 + 1.25), dehors)
			if i % 2 == 0:
				_bateau("pirogue", cb + Vector2(-dehors.y, dehors.x) * (w * 0.5 + 3.0), atan2(-dehors.x, -dehors.y) + 0.2)
		avant = p
	# le Grand Faré : un rond de planches au milieu du lagon, un grand toit de palmes sur des poteaux
	_allee(Vector2(0, -r + 1.2), Vector2(0, -12), 2.4)
	_rond(Vector2(0, 0), 12.0, PONT, "pont", 0.3, 10)
	for i2 in range(8):
		var a2: float = TAU * i2 / 8.0
		_k.pieu("bambou", _v3(Vector2(cos(a2), sin(a2)) * 8.0), _v3(Vector2(cos(a2), sin(a2)) * 8.0, PONT + 3.2), 0.16, 0.14, 8)
		_k.collision(_v3(Vector2(cos(a2), sin(a2)) * 8.0, PONT + 1.6), Vector3(0.36, 3.2, 0.36))
	_k.tour("palmes", _v3(Vector2.ZERO, PONT + 2.9), [Vector2(10.5, 0.0), Vector2(5.0, 3.6), Vector2(0.0, 7.0)], 16, 0.5)
	for q in range(5):
		var a3: float = TAU * q / 5.0 + 0.3
		_k.tour("natte", _v3(Vector2(cos(a3), sin(a3)) * 4.5), [Vector2(0.5, 0.0), Vector2(0.55, 0.42), Vector2(0.0, 0.42)], 8, 1.0)
	_lampe(Vector3(0, PONT + 2.6, 0), Color(1.0, 0.8, 0.5), 20.0, 1.8)
	# deux pontons, aux bouts de l'arc
	var b0 := Vector2(sin(a0) * r, -cos(a0) * r)
	var b1 := Vector2(sin(a1) * r, -cos(a1) * r)
	_ponton(b1, b1 + Vector2(14, 10), "lagon_clair")
	_allee(b0, b0 + Vector2(-14, 10), 2.4)
	_a_quai(b0, b0 + Vector2(-14, 10), 1.0, 2)
	_a_quai(b0, b0 + Vector2(-14, 10), -1.0, 2)
	for q2 in range(3):
		_bateau("pirogue", Vector2(-10.0 + q2 * 9.0, 22.0 + _rng.randf() * 6.0), _rng.randf() * TAU)
	# V278 : la vie de Lagon-Clair (après les tirages au sort : les maisons et les pirogues restent où elles étaient)
	_vie_lagon(b0, b1)


## V278 : les lieux des habitants de Lagon-Clair (gens.gd, PLANS["lagon_clair"]) et ce qui va avec : les
## nattes du Grand Faré (on s'y assied : bancs_v183), la veillée autour de la lampe, les deux étals du marché
## sous le grand toit (Natte la tisserande, Écaille la guérisseuse), le bord du Faré côté lagon, le chantier
## des pirogues et le parc à perles au ponton de l'ouest (ses bouées sur l'eau), les nasses de Vieux Tortue
## au ponton de l'est. « b0 », « b1 » : les deux bouts de l'arc. Aucun tirage au sort ici.
func _vie_lagon(b0: Vector2, b1: Vector2) -> void:
	for q in range(5):
		var a3: float = TAU * q / 5.0 + 0.3
		var c := Vector2(cos(a3), sin(a3)) * 4.5
		var vers: Vector2 = -c.normalized()
		var bn := Basis(Vector3.UP, atan2(vers.x, vers.y))
		Bancs.ajouter(_xf * Transform3D(bn, _v3(c)), 0.42, 0.9, -0.4, 0.4)
		_lieu("fare_%d" % (q + 1), c, vers, "assis")
	for v in range(3):
		var p4: Vector2 = Vector2(cos(deg_to_rad(30.0 + 60.0 * v)), sin(deg_to_rad(30.0 + 60.0 * v))) * 2.3
		_lieu("veillee_%d" % (v + 1), p4, -p4, "debout")
	_lieu("fare_chef", Vector2(0, -2.6), Vector2(0, -1), "bras_croises")
	# le marché du Faré : entre les poteaux, sous le bord du grand toit, les clients du côté de la lampe
	for e in [["etal_ecaille", 22.5, "ecaille"], ["etal_natte", 157.5, "natte"]]:
		var dir := Vector2(cos(deg_to_rad(float(e[1]))), sin(deg_to_rad(float(e[1]))))
		_etal_lagon(dir * 10.15, -dir, str(e[2]))
		_lieu(str(e[0]), dir * 10.9, -dir, "comptoir")
	# le bord du Faré, côté lagon : on y regarde l'eau (le jardin de corail est dessous)
	_lieu("bord_1", Vector2(cos(deg_to_rad(67.5)), sin(deg_to_rad(67.5))) * 11.0, Vector2(cos(deg_to_rad(67.5)), sin(deg_to_rad(67.5))), "debout")
	_lieu("bord_2", Vector2(cos(deg_to_rad(112.5)), sin(deg_to_rad(112.5))) * 11.0, Vector2(cos(deg_to_rad(112.5)), sin(deg_to_rad(112.5))), "bras_croises")
	# le ponton de l'ouest : le chantier des pirogues (Pagaie), le parc à perles au bout (Huître)
	var aw: Vector2 = Vector2(-14, 10).normalized()
	var cw := Vector2(-aw.y, aw.x)
	_lieu("chantier", b0 + aw * 9.0 + cw * 0.75, cw, "bras_croises")
	_lieu("ponton_o", b0 + aw * 6.0 - cw * 0.75, -cw, "debout")
	_lieu("parc_perles", b0 + aw * 16.4, aw, "bras_croises")
	# (des planches et une pagaie neuve sur deux tréteaux, au bord du chantier)
	var t0: Vector2 = b0 + aw * 11.2 + cw * 0.8
	for s in [-0.45, 0.45]:
		var ts: Vector2 = t0 + aw * s
		_k.pieu("planches", _v3(ts - cw * 0.25), _v3(ts, PONT + 0.62), 0.03, 0.03, 5)
		_k.pieu("planches", _v3(ts + cw * 0.25), _v3(ts, PONT + 0.62), 0.03, 0.03, 5)
	var bt := Basis(Vector3.UP, atan2(aw.x, aw.y))
	_k.boite("flotte", _v3(t0, PONT + 0.66), Vector3(0.36, 0.05, 1.5), bt)
	_k.boite("bordage", _v3(t0, PONT + 0.72), Vector3(0.3, 0.04, 1.3), bt)
	_k.collision(_v3(t0, PONT + 0.37), Vector3(0.6, 0.74, 1.4), bt)
	# le parc à perles : deux lignes de bouées blanches au-delà du bout du ponton (les huîtres pendent dessous)
	var bout_o: Vector2 = b0 + Vector2(-14, 10)
	for rg in range(2):
		var l0: Vector2 = bout_o + aw * 3.0 + cw * (rg * 3.2 - 1.6)
		_k.pieu("corde", _v3(l0, MER + 0.12), _v3(l0 + aw * 10.0, MER + 0.12), 0.015, 0.015, 4)
		for k in range(5):
			var pb: Vector2 = l0 + aw * (k * 2.5)
			_k.tour("blanc", _v3(pb, MER - 0.12), [Vector2(0.0, 0.0), Vector2(0.22, 0.08), Vector2(0.27, 0.26), Vector2(0.2, 0.46), Vector2(0.0, 0.52)], 12, 1.0)
	# le ponton de l'est : la caisse et les nasses de Vieux Tortue (du côté où personne n'amarre)
	var ae: Vector2 = Vector2(14, 10).normalized()
	var ce := Vector2(-ae.y, ae.x)
	_caisse(b1 + ae * 4.0 - ce * 0.82, -ce, "nasses")
	_lieu("ponton_e", b1 + ae * 12.0 - ce * 0.6, -ce, "debout")
	var pn: Vector2 = b1 + ae * 2.8 - ce * 0.82
	var bnz := Basis(Vector3.UP, atan2(ae.x, ae.y))
	for k2 in range(3):
		var cn: Vector3 = _v3(pn + ae * (0.31 if k2 == 2 else (k2 % 2) * 0.62), PONT + 0.2 + (0.36 if k2 == 2 else 0.0))
		_k.pieu("paille", cn - Vector3(ce.x, 0, ce.y) * 0.3, cn + Vector3(ce.x, 0, ce.y) * 0.3, 0.19, 0.12, 8)
		_k.tour("natte", cn + Vector3(ce.x, 0, ce.y) * 0.3, [Vector2(0.12, 0.0), Vector2(0.0, 0.02)], 8, 1.0)
	_k.collision(_v3(pn + ae * 0.31, PONT + 0.38), Vector3(0.62, 0.76, 1.1), bnz)


## V278 : un étal du marché de Lagon-Clair : une table de bambou à nattes tressées, un petit auvent de
## palmes sur deux perches, et ce qu'on y vend (« sorte » : « natte », les chapeaux, les paniers, les nattes
## roulées ; « ecaille », les bols de bouillon, les fioles, les bottes d'algues, les noix de coco).
## « face » : le côté des clients.
func _etal_lagon(c: Vector2, face: Vector2, sorte: String, y: float = PONT) -> void:
	var f := Vector3(face.x, 0, face.y).normalized()
	var b := Basis(Vector3.UP, atan2(f.x, f.z))
	var garde: Transform3D = _k.origine
	_k.origine = Transform3D(b, Vector3(c.x, y, c.y))
	for px in [-0.92, 0.92]:
		for pz in [-0.24, 0.24]:
			_k.pieu("bambou", Vector3(px, 0.0, pz), Vector3(px, 0.86, pz), 0.035, 0.035, 6)
	_k.boite("planches", Vector3(0, 0.89, 0), Vector3(2.0, 0.06, 0.6))
	_k.boite("natte", Vector3(0, 0.88, 0.02), Vector3(2.04, 0.02, 0.66), Basis.IDENTITY, 1.8)
	_k.boite("natte", Vector3(0, 0.46, 0.27), Vector3(1.9, 0.8, 0.03), Basis.IDENTITY, 1.8)
	_k.collision(Vector3(0, 0.46, 0), Vector3(2.0, 0.92, 0.6))
	# l'auvent : deux perches derrière la vendeuse, des palmes qui penchent vers les clients
	for px2 in [-1.05, 1.05]:
		_k.pieu("bambou", Vector3(px2, 0.0, -1.3), Vector3(px2, 2.4, -1.3), 0.04, 0.035, 6)
		_k.pieu("bambou", Vector3(px2, 2.4, -1.3), Vector3(px2, 2.1, 0.3), 0.03, 0.03, 5)
	_k.quad("palmes", Vector3(-1.25, 2.05, 0.4), Vector3(1.25, 2.05, 0.4), Vector3(1.25, 2.45, -1.4), Vector3(-1.25, 2.45, -1.4))
	_k.quad("palmes", Vector3(-1.25, 2.45, -1.4), Vector3(1.25, 2.45, -1.4), Vector3(1.25, 2.05, 0.4), Vector3(-1.25, 2.05, 0.4))
	if sorte == "natte":
		# des chapeaux de palme empilés, des paniers, des nattes roulées
		for k in range(3):
			_k.tour("paille", Vector3(-0.62, 0.92 + k * 0.05, 0.0), [Vector2(0.24, 0.0), Vector2(0.22, 0.03), Vector2(0.11, 0.06), Vector2(0.1, 0.16), Vector2(0.0, 0.18)], 12, 1.0)
		for k2 in range(2):
			_k.tour("natte", Vector3(0.05 + k2 * 0.36, 0.92, 0.05), [Vector2(0.1, 0.0), Vector2(0.15, 0.18), Vector2(0.16, 0.2)], 10, 1.0)
		for k3 in range(3):
			_k.pieu("natte", Vector3(0.72, 0.99 + k3 * 0.11, -0.18 + (k3 % 2) * 0.06), Vector3(0.72, 0.99 + k3 * 0.11, 0.2 + (k3 % 2) * 0.06), 0.06, 0.06, 8)
		# une natte suspendue à l'auvent, en enseigne
		_k.quad("natte", Vector3(-0.5, 1.3, -1.27), Vector3(0.5, 1.3, -1.27), Vector3(0.5, 2.2, -1.27), Vector3(-0.5, 2.2, -1.27), Vector2(0, 1.6), Vector2(1.8, 1.6), Vector2(1.8, 0), Vector2(0, 0))
		_k.quad("natte", Vector3(0.5, 1.3, -1.27), Vector3(-0.5, 1.3, -1.27), Vector3(-0.5, 2.2, -1.27), Vector3(0.5, 2.2, -1.27), Vector2(0, 1.6), Vector2(1.8, 1.6), Vector2(1.8, 0), Vector2(0, 0))
	else:
		# des bols de bouillon, des fioles, des bottes d'algues, des noix de coco
		for k4 in range(3):
			_k.tour("planches", Vector3(-0.7 + k4 * 0.22, 0.92, 0.08), [Vector2(0.04, 0.0), Vector2(0.09, 0.05), Vector2(0.08, 0.06)], 10, 1.0)
		for k5 in range(4):
			_k.tour("vitre", Vector3(-0.05 + k5 * 0.1, 0.92, -0.1), [Vector2(0.03, 0.0), Vector2(0.035, 0.1), Vector2(0.012, 0.14), Vector2(0.012, 0.17)], 8, 1.0)
		for k6 in range(3):
			_k.boite("vert", Vector3(0.55 + k6 * 0.14, 0.95, 0.0), Vector3(0.08, 0.06, 0.42))
		for k7 in range(3):
			_k.tour("flotte", Vector3(-0.45 + k7 * 0.13, 0.92, -0.18), [Vector2(0.0, 0.0), Vector2(0.06, 0.02), Vector2(0.065, 0.07), Vector2(0.0, 0.13)], 8, 1.0)
		# des bottes d'algues qui sèchent à l'auvent
		for k8 in range(5):
			var x8: float = -0.8 + k8 * 0.4
			_k.pieu("corde", Vector3(x8, 2.18, -0.6), Vector3(x8, 1.95, -0.6), 0.006, 0.006, 4)
			_k.pieu("vert", Vector3(x8, 1.95, -0.6), Vector3(x8, 1.55, -0.6), 0.05, 0.02, 6)
	_k.origine = garde


## Froidécume : un long quai, les cabanes peintes en rang d'un côté, les pontons en peigne de l'autre, les
## séchoirs à morue au bout, le phare sur sa plate-forme.
func _plan_peigne(_v: Dictionary) -> void:
	_allee(Vector2(-42, 0), Vector2(42, 0), 3.6)
	_rangee(Vector2(-40, 0), Vector2(30, 0), -1.0, 9, 1.8)
	_rangee(Vector2(-26, -12.5), Vector2(26, -12.5), -1.0, 5, 0.6)
	_allee(Vector2(-27, -12.0), Vector2(35, -12.0), 1.6)
	_allee(Vector2(35, 0), Vector2(35, -12.0), 2.0)
	for x in [-30.0, -15.0, 0.0, 15.0]:
		_allee(Vector2(x, 1.8), Vector2(x, 17.0), 2.2)
		_a_quai(Vector2(x, 2.5), Vector2(x, 17.0), 1.0, 1)
		_a_quai(Vector2(x, 2.5), Vector2(x, 17.0), -1.0, 1)
	_ponton(Vector2(30, 1.8), Vector2(30, 19.0), "froidecume")
	# les séchoirs
	_plancher(Vector2(-50.5, -3.0), Vector2(13, 12))
	_sechoir(Vector2(-52.5, -5.5), 0.0, 6.0)
	_sechoir(Vector2(-49.0, -0.5), 0.0, 7.0)
	# le phare
	_rond(Vector2(50, -2), 7.0, PONT, "planches", 0.3, 8)
	_phare(Vector2(50, -2), 19.0)
	_lampe(Vector3(0, 4.0, 0), Color(1.0, 0.8, 0.55), 22.0, 1.8)


## Mille-Lanternes : deux rues parallèles, trois traverses, la pagode sur la place, le portique rouge à
## l'entrée, des guirlandes de lampions partout ; le marché flottant devant.
func _plan_grille(_v: Dictionary) -> void:
	_plancher(Vector2(0, 0), Vector2(20, 18))
	_pagode(Vector2(0, -1.0), 7.0, 3)
	for z in [-16.0, 16.0]:
		_allee(Vector2(-44, z), Vector2(44, z), 3.2)
	for x in [-36.0, 0.0, 36.0]:
		_allee(Vector2(x, -16), Vector2(x, 16), 2.6)
	_rangee(Vector2(-42, -16), Vector2(42, -16), -1.0, 8, 1.6)
	_rangee(Vector2(-42, 16), Vector2(-14, 16), -1.0, 3, 1.6)
	_rangee(Vector2(14, 16), Vector2(42, 16), -1.0, 3, 1.6)
	_rangee(Vector2(-34, -16), Vector2(-12, -16), 1.0, 2, 1.6)
	_rangee(Vector2(12, -16), Vector2(34, -16), 1.0, 2, 1.6)
	# les lampions au-dessus des rues
	for x2 in [-30.0, -18.0, -6.0, 6.0, 18.0, 30.0]:
		_lampions(Vector2(x2, -17.4), Vector2(x2 + 10.0, -17.4), 5)
		_lampions(Vector2(x2, 14.6), Vector2(x2 + 10.0, 14.6), 5)
	# l'entrée : le portique, le ponton, le marché flottant
	_allee(Vector2(0, 17.6), Vector2(0, 30), 3.4)
	_portique(Vector2(0, 21.0), 0.0, 3.6)
	_ponton(Vector2(1.7, 28.5), Vector2(19, 28.5), "mille_lanternes")
	_allee(Vector2(-1.7, 28.5), Vector2(-22, 28.5), 2.4)
	_a_quai(Vector2(-2, 28.5), Vector2(-22, 28.5), 1.0, 4)
	_a_quai(Vector2(-2, 28.5), Vector2(-22, 28.5), -1.0, 1)
	for q in range(7):
		_bateau("barque", Vector2(-20.0 + q * 5.2 + _rng.randf() * 2.0, 36.0 + _rng.randf() * 9.0), _rng.randf() * TAU)
	_bateau("jonque", Vector2(30, 40), 1.1)
	_bateau("jonque", Vector2(-52, 2), 0.2)
	_lampe(Vector3(0, 4.5, 8), Color(1.0, 0.5, 0.3), 24.0, 2.0)
	_lampe(Vector3(-24, 4.0, -16), Color(1.0, 0.5, 0.3), 20.0, 1.6)
	_lampe(Vector3(24, 4.0, -16), Color(1.0, 0.5, 0.3), 20.0, 1.6)


## Un village en long : une allée qui fait un coude, des maisons des deux côtés, des pontons au bout. Les
## Filets-Bleus (les pêcheurs et leurs filets), Cale-Sèche (le chantier naval), Bois-Flotté.
func _plan_ligne(v: Dictionary) -> void:
	var id: String = str(v["id"])
	var a := Vector2(-34, -6)
	var m := Vector2(0, 0)
	var b := Vector2(30, 10)
	var axe: Vector2 = (m - a).normalized()
	var nord := Vector2(axe.y, -axe.x)
	_allee(a, m, 3.0)
	_allee(m, b, 3.0)
	_plancher(m, Vector2(9, 9), 0.3)
	_occupes.append([m, 5.5])
	if id == "cale_seche":
		# le chantier occupe tout un côté de la première allée : la coque regarde le large
		var cc: Vector2 = a.lerp(m, 0.55) + nord * 12.4
		_plancher(cc, Vector2(22, 26), atan2(axe.x, axe.y))
		_chantier(cc, atan2(nord.x, nord.y))
		_rangee(a, m, 1.0, 4, 1.5)
		_bateau("caboteur", cc + nord * 24.0, atan2(-axe.x, -axe.y))
	else:
		_rangee(a, m, 1.0, 4, 1.5)
		_rangee(a, m, -1.0, 4, 1.5)
	_rangee(m, b, 1.0, 3, 1.5)
	_rangee(m, b, -1.0, 3, 1.5)
	if id == "filets_bleus":
		# les filets qui sèchent le long de l'allée ; la halle à marée, au bout
		for q in range(4):
			var p0: Vector2 = a.lerp(m, 0.12 + q * 0.22) + nord * 1.3
			var p1: Vector2 = p0 + axe * 3.2
			_k.pieu("flotte", _v3(p0), _v3(p0, PONT + 2.6), 0.05, 0.05, 5)
			_k.pieu("flotte", _v3(p1), _v3(p1, PONT + 2.6), 0.05, 0.05, 5)
			_k.quad("filet", _v3(p0, PONT + 0.6), _v3(p1, PONT + 0.6), _v3(p1, PONT + 2.5), _v3(p0, PONT + 2.5), Vector2(0, 1.6), Vector2(2.6, 1.6), Vector2(2.6, 0), Vector2(0, 0))
		_plancher(a - axe * 8.5, Vector2(12, 15), atan2(axe.x, axe.y))
		_halle(a - axe * 8.5, Vector2(10.0, 7.0), atan2(axe.x, axe.y) + PI * 0.5, "ardoise")
	# le ponton du héros part de la placette ; deux autres, en éventail, au bout de l'allée
	var au_large := Vector2(-0.3, 1.0).normalized()
	_ponton(m + au_large * 4.6, m + au_large * 21.0, id)
	var bout: Vector2 = (b - m).normalized()
	for ang in [-0.9, 0.5]:
		var dq: Vector2 = bout.rotated(ang)
		_allee(b + dq * 1.4, b + dq * 16.0, 2.2)
		_a_quai(b + dq * 2.0, b + dq * 16.0, 1.0, 2)
		_a_quai(b + dq * 2.0, b + dq * 16.0, -1.0, 2)
	for q3 in range(3):
		# (à l'ouest du ponton du héros : la navette passe à l'est)
		_bateau(str(_st["bateaux"][q3 % (_st["bateaux"] as Array).size()]), Vector2(-64.0 + q3 * 11.0 + _rng.randf() * 3.0, 30.0 + _rng.randf() * 6.0), _rng.randf() * TAU)
	_lampe(Vector3(m.x, 4.0, m.y), Color(1.0, 0.8, 0.55), 22.0, 1.8)


## Cordelune : huit cases rondes perchées sur de hauts pieux, en cercle, reliées par des ponts de corde ; en
## bas, au milieu, le plancher du port et l'escalier qui monte.
func _plan_hauts(_v: Dictionary) -> void:
	var haut: float = 5.6
	var r: float = 28.5
	var n: int = 8
	_rond(Vector2(0, 0), 8.5, PONT, "pont", 0.3, 8)
	var avant: Vector2 = Vector2.ZERO
	var premier: Vector2 = Vector2.ZERO
	for i in range(n):
		var a: float = TAU * i / n + 0.2
		var c := Vector2(cos(a), sin(a)) * r
		_rond(c, 4.6, haut, "pont", 0.3, 6, 12)
		# (les hauts pieux : jusqu'au fond)
		if i % 2 == 0 or i == 1:
			_maison(c, -c.normalized(), 5.0, 5.0, 2.6, haut)
		else:
			# une plate-forme sans case : un belvédère, une lanterne
			_k.pieu("bambou", _v3(c, haut), _v3(c, haut + 2.6), 0.07, 0.06, 6)
			_k.tour("fanal", _v3(c, haut + 2.6), [Vector2(0.05, 0.0), Vector2(0.18, 0.12), Vector2(0.18, 0.4), Vector2(0.0, 0.55)], 6, 1.0)
		if i > 0:
			_pont_corde(_v3(avant + (c - avant).normalized() * 4.3, haut), _v3(c - (c - avant).normalized() * 4.3, haut))
		else:
			premier = c
		avant = c
	_pont_corde(_v3(avant + (premier - avant).normalized() * 4.3, haut), _v3(premier - (premier - avant).normalized() * 4.3, haut))
	# l'escalier : deux rampes, un palier
	var c1: Vector2 = Vector2(cos(0.2 + TAU / n), sin(0.2 + TAU / n)) * r
	var dir: Vector2 = c1.normalized()
	var mi: Vector2 = dir * 16.0
	_rond(mi, 2.4, 3.3, "pont", 0.3, 4, 10)
	_rampe(_v3(dir * 7.8, PONT), _v3(mi - dir * 2.0, 3.3), 1.6)
	_rampe(_v3(mi + dir * 2.0, 3.3), _v3(c1 - dir * 4.3, haut), 1.6)
	# le ponton du héros : il passe entre deux plates-formes, sous un pont de corde, et finit au large
	# (dans l'anneau, le bateau n'avait pas la place de manœuvrer)
	var large: Vector2 = Vector2(cos(0.2 + TAU * 2.5 / n), sin(0.2 + TAU * 2.5 / n))
	_ponton(large * 7.6, large * 44.0, "cordelune")
	_allee(Vector2(-7.6, 0), Vector2(-20, 0), 2.2)
	_a_quai(Vector2(-7.6, 0), Vector2(-20, 0), 1.0, 2)
	_a_quai(Vector2(-7.6, 0), Vector2(-20, 0), -1.0, 2)
	_lampe(Vector3(0, 4.0, 0), Color(1.0, 0.8, 0.55), 22.0, 1.8)


## Les Roselières : des îles de roseaux qui flottent, une grande au milieu, six autour, une hutte sur chacune.
func _plan_anneau(_v: Dictionary) -> void:
	var y: float = 0.25
	_rond(Vector2(0, 0), 11.0, y, "paille", 0.7, 0, 18)
	_maison(Vector2(-3.5, -3.0), Vector2(0.5, 1).normalized(), 4.8, 5.4, 1.3, y)
	_maison(Vector2(4.0, -2.0), Vector2(-0.4, 1).normalized(), 4.2, 5.0, 1.2, y)
	# le foyer, des bottes de roseaux qui sèchent
	_k.tour("roche", _v3(Vector2(0, 4.5), y), [Vector2(0.7, 0.0), Vector2(0.6, 0.25), Vector2(0.0, 0.25)], 8, 1.0)
	for i in range(6):
		var a: float = TAU * i / 6.0 + 0.4
		var c := Vector2(cos(a), sin(a)) * 17.5
		_rond(c, 7.2, y, "paille", 0.7, 0, 14)
		if i != 1:
			_maison(c + c.normalized() * 1.0, -c.normalized(), _rng.randf_range(4.0, 4.8), _rng.randf_range(4.6, 5.4), _rng.randf_range(1.2, 1.4), y)
		for q in range(2):
			var pb: Vector2 = c + Vector2(cos(a + 1.6 + q), sin(a + 1.6 + q)) * 5.4
			_k.tour("paille", _v3(pb, y), [Vector2(0.45, 0.0), Vector2(0.2, 1.1), Vector2(0.5, 1.9)], 7, 1.0)
		_bateau("roseau", c + c.normalized() * 10.5, a + PI * 0.5)
	# le ponton : une île longue, au niveau de l'eau, un vrai bout de planches pour le bateau
	var c1 := Vector2(cos(0.4 + TAU / 6.0), sin(0.4 + TAU / 6.0)) * 17.5
	var dir: Vector2 = c1.normalized()
	_rampe(_v3(c1 + dir * 6.4, y), _v3(c1 + dir * 10.4, PONT), 2.2)
	_ponton(c1 + dir * 10.2, c1 + dir * 24.0, "roselieres")
	_lampe(Vector3(0, 2.6, 4.5), Color(1.0, 0.6, 0.3), 18.0, 2.0)


## Tourne-Phare : le rocher (la seule terre de Maréa), le phare dessus, une allée de planches autour, trois
## cabanes, un ponton.
func _plan_rocher(_v: Dictionary) -> void:
	# le rocher : son maillage à lui (on marche dessus : une collision à sa forme), le même que fond_rel
	var kr: RefCounted = Kit.new()
	kr.tour("roche", Vector3.ZERO, ROCHER, 16, 0.25)
	var mr: Array = kr.maillages(Node3D.new(), matieres(), "rocher")
	var roc: MeshInstance3D = mr[0]
	roc.get_parent().remove_child(roc)
	roc.set_meta("vu_v211", true)
	var corps := StaticBody3D.new()
	corps.name = "Rocher_collision"
	corps.collision_layer = 1
	corps.collision_mask = 0
	var cs := CollisionShape3D.new()
	cs.shape = roc.mesh.create_trimesh_shape()
	corps.add_child(cs)
	roc.add_child(corps)
	(_info["faisceaux"] as Array).append(roc)
	(_info["ronds"] as Array).append([Vector2.ZERO, 14.5])
	_phare(Vector2(0, 0), 26.0, 7.3)
	# le sentier du sommet : une rampe de planches
	_rampe(Vector3(0, PONT, 19.0), Vector3(0, 7.3, 4.6), 2.0)
	var n: int = 9
	var avant := Vector2(sin(-2.2) * 22.0, cos(-2.2) * 22.0)
	for i in range(1, n + 1):
		var a: float = lerpf(-2.2, 2.2, float(i) / n)
		var p := Vector2(sin(a) * 22.0, cos(a) * 22.0)
		_allee(avant, p, 2.4)
		if i in [2, 5, 8]:
			var m: Vector2 = (avant + p) * 0.5
			var dehors: Vector2 = m.normalized()
			var w: float = _rng.randf_range(4.6, 5.4)
			_plancher(m + dehors * (1.2 + (w + 1.4) * 0.5), Vector2(w + 1.2, w + 1.4), atan2(dehors.x, dehors.y))
			_maison(m + dehors * (1.9 + w * 0.5), -dehors, w, w, 2.9)
		avant = p
	_ponton(Vector2(0, 23.2), Vector2(0, 40), "tourne_phare")
	_allee(Vector2(sin(1.2) * 23.2, cos(1.2) * 23.2), Vector2(sin(1.2) * 37.0, cos(1.2) * 37.0), 2.2)
	_a_quai(Vector2(sin(1.2) * 23.2, cos(1.2) * 23.2), Vector2(sin(1.2) * 37.0, cos(1.2) * 37.0), 1.0, 1)
	_a_quai(Vector2(sin(1.2) * 23.2, cos(1.2) * 23.2), Vector2(sin(1.2) * 37.0, cos(1.2) * 37.0), -1.0, 1)
	_lampe(Vector3(0, 4.0, 22), Color(1.0, 0.8, 0.55), 20.0, 1.6)


# =================================================================== la vie des villages

## 0 le jour, 1 la nuit : les fenêtres, les lampions, les lampes, les faisceaux des phares.
func regler_nuit(n: float) -> void:
	if absf(n - _nuit) < 0.02:
		return
	_nuit = n
	var mats: Dictionary = matieres()
	(mats["vitre"] as StandardMaterial3D).emission_energy_multiplier = n * 1.6
	(mats["lampion"] as StandardMaterial3D).emission_energy_multiplier = 0.25 + n * 2.6
	(mats["fanal"] as StandardMaterial3D).emission_energy_multiplier = 0.2 + n * 2.8
	(mats["lueur"] as StandardMaterial3D).emission_energy_multiplier = 0.6 + n * 2.0
	for info in infos:
		for l in info["lampes"]:
			(l as OmniLight3D).visible = n > 0.25
			(l as OmniLight3D).light_energy = float((l as OmniLight3D).get_meta("force")) * smoothstep(0.25, 0.8, n)
		for f in info["faisceaux"]:
			if (f as MeshInstance3D).has_meta("hauteur"):
				(f as MeshInstance3D).visible = n > 0.35


## Chaque image : les bateaux à quai bougent sur l'eau (ceux du village où l'on est), les phares tournent.
func tick(delta: float, p: Vector3) -> void:
	_clock += delta
	for info in infos:
		var c: Vector3 = info["centre"]
		var d: float = Vector2(p.x - c.x, p.z - c.z).length()
		for f in info["faisceaux"]:
			var fm: MeshInstance3D = f
			if fm.visible and fm.has_meta("hauteur"):
				var h: Vector3 = fm.get_meta("hauteur")
				var b := Basis(Vector3.UP, _clock * 0.5) * Basis(Vector3.RIGHT, PI * 0.5 - 0.03)
				fm.transform = Transform3D(b, h + b.y * -75.0)
		if d > float(info["rayon"]) + 140.0:
			continue
		var lots: Dictionary = info["lots"]
		for modele in lots:
			var mm: MultiMesh = (info["mm"] as Dictionary).get(modele, null)
			if mm == null:
				continue
			var liste: Array = lots[modele]
			var k: float = 4.4 / float(Bateaux.dims(str(modele))["L"])
			for i in range(liste.size()):
				var xf: Transform3D = liste[i][0]
				var ph: float = liste[i][2]
				var roulis := Basis(Vector3.FORWARD, sin(_clock * 0.9 + ph) * 0.05 * k) * Basis(Vector3.RIGHT, sin(_clock * 1.1 + ph * 1.7) * 0.03 * k)
				mm.set_instance_transform(i, Transform3D(xf.basis * roulis, xf.origin + Vector3.UP * (sin(_clock * 1.3 + ph) * 0.05 + sin(_clock * 2.1 + ph * 0.6) * 0.02)))


# =================================================================== où l'on passe, où l'on est

## Le bateau du joueur bute-t-il ici ? (un plancher, une île de roseaux, un bateau à quai, le rocher)
func bloque(p: Vector3, marge: float = 0.6) -> bool:
	for iv in range(infos.size()):
		var info: Dictionary = infos[iv]
		var c: Vector3 = info["centre"]
		if absf(p.x - c.x) > float(info["rayon"]) + 30.0 or absf(p.z - c.z) > float(info["rayon"]) + 30.0:
			continue
		var noeud: Node3D = noeuds[iv]
		var loc: Vector3 = noeud.global_transform.affine_inverse() * p
		var q := Vector2(loc.x, loc.z)
		for r in info["rects"]:
			var rel: Vector2 = (q - (r[0] as Vector2)).rotated(float(r[2]))
			if absf(rel.x) < (r[1] as Vector2).x + marge and absf(rel.y) < (r[1] as Vector2).y + marge:
				return true
		for o in info["ronds"]:
			if (q - (o[0] as Vector2)).length() < float(o[1]) + marge:
				return true
	return false


## Le village où l'on est (son indice), ou -1 en mer.
func village_a(p: Vector3) -> int:
	for i in range(infos.size()):
		var c: Vector3 = infos[i]["centre"]
		if Vector2(p.x - c.x, p.z - c.z).length() < float(infos[i]["rayon"]) + 25.0:
			return i
	return -1
