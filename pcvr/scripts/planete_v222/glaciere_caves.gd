extends "res://scripts/enigmes_v69.gd"
## V253 : la Glacière de Pogo-les-Glaces (Ysmara), premier étage — la cave des ancêtres, chamboulée par les
## Grelottins. On y descend par la grille de la Glacière, au bout du quartier de la Glacière, une fois la glace
## du verrou fondue (un chocolat chaud de chez Fondue : givres.gd). Sept salles, l'une derrière l'autre (z local
## croissant) :
##  1. le palier : le pied de l'escalier des ancêtres (on remonte par là), les étagères, les traits gravés.
##  2. la salle des sardines : deux caisses de sardines, deux flocons gravés au sol. Quand chaque caisse est sur
##     un flocon, la herse de glace s'enfonce dans le sol.
##  3. le couloir : trois Grelottins (monstre_v253.gd) ; la herse s'ouvre quand ils boudent tous.
##  4. la salle des piliers : trois caisses, trois flocons, des piliers de glace.
##  5. le nid des Grelottins : quatre Grelottins (deux lanceurs) ; le tas des bonnets volés (celui de Glagla).
##  6. la salle des blocs : quatre blocs de glace de Grêlon (plus lourds), quatre flocons.
##  7. le fond : le coffre des ancêtres, l'échelle qui remonte, et l'escalier du deuxième étage, bouché par un
##     gros bouchon de glace (derrière, ça ronfle).
## Les énigmes sont des grilles de Sokoban (cases de 1,25 m), vérifiées par tests/outils/sokoban_v253.py
## (solubles, et pas en trois coups). Une caisse se pousse quand on marche contre elle (ou E, la gâchette), elle
## ne se tire jamais. Une caisse coincée dans un coin : un Grelottin sort et se moque ; la chaînette de la
## cloche, près de l'entrée, remet tout en place. Coincé entre les caisses : on appelle les Grelottins (E).
## Repère : O, loin sous la Glacière (y = -360 : « sous terre » pour donjon_v35 : la pénombre bleue de la
## glace, les monstres éveillés). Le gestionnaire : givres.gd (setup(main, givres), placer(xf), enter()).
## V254 : le deuxième étage, derrière le bouchon de glace (une braise du Four du Dégel le fait fondre) : seize
## mètres plus bas, à côté (X2, Y2) ; on y descend par l'escalier du bouchon (fondu au noir). Cinq salles :
## l'arrivée (la cascade gelée), le Lac Gelé et la Salle des Miroirs (des blocs de glace qui GLISSENT jusqu'à ce
## qu'ils butent, ou qu'ils entrent dans un tas de neige : tests/outils/sokoban_v254.py), la galerie (quatre
## Grelottins), la salle du trône de Gros-Grelot, leur chef (monstre_v254.gd) ; on remonte au jour par le passage
## des Grelottins. Ce qu'on y bâtit : glaciere_etage2.gd.

const Modele = preload("res://scripts/planete_v222/grelottin.gd")
const Etage2 = preload("res://scripts/planete_v222/glaciere_etage2.gd")
const TEX := "res://assets/textures/"
const C := 1.25                       # une case
const HAUT := 4.6                     # la hauteur des salles
const PORTE := 3.0                    # la hauteur des portes
const PROFOND := -360.0
const PIECES := 40
const TITRE := "Dégeleur de la Glacière"
const COUP_CAISSE := 0.28             # le temps qu'on appuie contre une caisse avant qu'elle bouge
const COUP_BLOC := 0.45
const ORDRE := ["sardines", "glaces", "grande"]
const X2 := 40.0                      # V254 : le deuxième étage (à côté, seize mètres plus bas)
const Y2 := -16.0
const HAUT2 := 7.0                    # la salle du trône
const ORDRE2 := ["lac", "miroirs"]
const TITRE2 := "Ami des Grelottins"
const PIECES2 := 80
const TAS_RENFORTS := [Vector3(X2 - 6.0, Y2, 48.6), Vector3(X2 + 6.0, Y2, 48.6), Vector3(X2 - 6.2, Y2, 56.2), Vector3(X2 + 6.2, Y2, 56.2)]
const NIVEAUX := {
	"sardines": {"z0": 11.0, "sorte": "caisse", "carte": [
		"###E###",
		"#     #",
		"#. . ##",
		"#  #$ #",
		"#  $  #",
		"#  @  #",
		"#######"]},
	"glaces": {"z0": 31.75, "sorte": "caisse", "carte": [
		"###E###",
		"# .  ##",
		"#     #",
		"# ..$##",
		"#  #  #",
		"## $$ #",
		"#  @  #",
		"#######"]},
	"grande": {"z0": 55.75, "sorte": "bloc", "carte": [
		"####E####",
		"#    .. #",
		"#  # $  #",
		"#   ### #",
		"## $  $ #",
		"#.   $# #",
		"##  @  .#",
		"#########"]},
	# V254 : la glace qui glisse (, : un tas de neige, où un bloc qui glisse s'arrête ; les flocons sont dessus)
	"lac": {"z0": 11.0, "x0": X2, "y": Y2, "sorte": "glisse", "carte": [
		"###E###",
		"# #   #",
		"# $ , #",
		"# $ #.#",
		"#    .#",
		"##    #",
		"#  @  #",
		"#######"]},
	"miroirs": {"z0": 33.0, "x0": X2, "y": Y2, "sorte": "glisse", "carte": [
		"####E####",
		"#     ###",
		"#  #  , #",
		"#     . #",
		"# #   $ #",
		"#   $$  #",
		"# .  . ,#",
		"#   @#  #",
		"#########"]},
}
const RESOLU := {
	"sardines": "Les deux caisses sont sur leurs flocons. Le givre gravé s'allume… et la herse de glace s'enfonce dans le sol. Devant, quelqu'un arrête de glousser.",
	"glaces": "Trois caisses, trois flocons. Les piliers tintent comme du verre, et la herse s'enfonce. Devant : des petits pas mous qui détalent.",
	"grande": "Les quatre blocs de Grêlon sont rangés, carrés comme des dés. La glace gronde… et la dernière herse s'enfonce. Le fond du premier étage est ouvert.",
	"lac": "Les deux blocs sont sur leurs flocons, dans la neige. Le lac gelé craque d'un bout à l'autre… et la herse s'enfonce.",
	"miroirs": "Trois blocs, trois flocons. Dans les murs de glace, mille reflets s'allument en même temps. La herse s'enfonce. Derrière, quelque chose d'énorme ronfle… et s'arrête net.",
}

var givres: Node                          # givres.gd
var _niv: Dictionary = {}                 # salle -> la grille : w, h, ce, z0, murs, cibles, depart, blocs…
var _contact_cle: String = ""             # on appuie contre une caisse : laquelle, dans quel sens
var _contact_t: float = 0.0
var _contact_oubli: float = 0.0
var _bute_t: float = 0.0
var _rieur: Node3D                        # le Grelottin qui se moque quand une caisse est coincée
var _rieur_t: float = -1.0
var _rieur_pos := Vector3.ZERO
var _bonnet: Node3D
var _eclat: MeshInstance3D                # la petite étincelle sur le bonnet de Glagla
var _aide: Dictionary = {}                # l'invite « appeler les Grelottins » (quand on est coincé)
var _enferme: bool = false
var _enferme_t: float = 0.0
var _horloge: float = 0.0
var _m_caisse: ArrayMesh
var _m_bloc: ArrayMesh
var _mat_cible: StandardMaterial3D
var _mat_cible_ok: StandardMaterial3D
var _mat_givre_ok: StandardMaterial3D
var pousses: int = 0                      # (pour les essais)
var _bouchon_mi: Array = []               # V254 : le bouchon de glace (et sa grosse tête gravée), à part
var _bouchon_corps: StaticBody3D
var _fonte_t: float = -1.0                # le bouchon fond (s), -1 : pas en ce moment
var _chef: Node3D                         # Gros-Grelot, pendant le combat
var _chef_decor: Node3D                   # Gros-Grelot sur son trône (endormi ; ou boudeur, après)
var _chef_decor_boude: bool = false
var _reveil_t: float = -1.0               # il se réveille (s), -1 : pas en ce moment
var _appels: int = 0                      # les renforts déjà appelés (deux fois)
var construit_ms: int = 0                 # (pour les essais)


func _init() -> void:
	key = "glaciere1"
	titre = "la Glacière (premier étage)"
	O = Vector3(0.0, PROFOND, 0.0)
	bbox = AABB(Vector3(-10.0, -40.0, -12.0), Vector3(65.0, 55.0, 95.0))
	for n in NIVEAUX:
		_preparer(str(n))


func setup(main_node: Node, manager: Node) -> void:
	super.setup(main_node, manager)
	givres = manager
	var me = self
	var c1: Callable = func(): return not me.gate_open("couloir")
	var c2: Callable = func(): return not me.gate_open("nid")
	var c3: Callable = func(): return not me.gate_open("e2_galerie")
	room_spawns = {
		"couloir": [["grelottin", -1.3, 0.0, 24.6, c1], ["grelottin", 1.4, 0.0, 26.8, c1], ["grelottin", 0.0, 0.0, 29.4, c1]],
		"nid": [["grelottin", -2.6, 0.0, 47.0, c2], ["grelottin", 2.8, 0.0, 48.6, c2], ["grelottin_lanceur", -3.4, 0.0, 53.2, c2],
			["grelottin_lanceur", 3.6, 0.0, 52.8, c2]],
		"e2_galerie": [["grelottin", X2 - 1.4, Y2, 25.4, c3], ["grelottin", X2 + 1.5, Y2, 27.6, c3], ["grelottin_lanceur", X2 - 1.8, Y2, 31.2, c3],
			["grelottin", X2 + 0.6, Y2, 30.0, c3]],
	}


## Le repère : loin sous la Glacière (avant toute construction).
func placer(xf: Transform3D) -> void:
	if built:
		return
	O = Vector3(xf.origin.x, PROFOND, xf.origin.z)


func _defaults() -> Dictionary:
	return {"blocs": {}, "resolu": {"sardines": false, "glaces": false, "grande": false, "lac": false, "miroirs": false}, "bonnet": false,
		"pousses": 0, "rires": 0, "bouchon": false, "visite2": false}


func ensure_built() -> void:
	if built:
		return
	built = true
	var t0: int = Time.get_ticks_msec()
	kit = Kit.new()
	kit.setup69(self, main, pc)
	kit.body.name = "Collisions_donjon_" + key
	_materiaux()
	_build()
	_register()
	_apply_state()
	_hide_all(false)
	construit_ms = Time.get_ticks_msec() - t0
	print("ILE_MANGA_V253: %s construite en %d ms" % [titre, construit_ms])


## V254 : la première descente : on passe au noir AVANT de bâtir (les deux étages, une centaine de
## millisecondes : on ne doit pas voir l'image se figer, surtout au casque).
func enter() -> void:
	if not built:
		var d: Node = main.get("donjon_v35")
		if d != null and d.has_method("_fade_to"):
			d._busy = true
			await d._fade_to(1.0, 0.45)
		ensure_built()
	await super.enter()


## On arrive au pied de l'escalier des ancêtres ; on ressort devant la grille de la Glacière.
func entry() -> Array:
	return [W(Vector3(0.0, 0.1, 2.4)), Vector3(0, 0, 1)]


func exit_point() -> Array:
	var v: Node = givres.get("ville") if givres != null else null
	if v != null and (v.get("glaciere") as Dictionary).has("glaciere_xf"):
		var xf: Transform3D = v.glaciere["glaciere_xf"]
		var p: Vector3 = xf * Vector3(0.0, 0.0, -2.9)
		p.y = maxf(p.y, float(v.sol.hauteur(p.x, p.z))) + 0.15
		return [p, xf.basis.z]
	var pl: Node = main.get("planete_v222")
	return pl.point_de_retour() if pl != null else [Vector3.ZERO, Vector3.FORWARD]


func trouvailles() -> Dictionary:
	return {"glaciere_visite": 1 if bool(state["visite"]) else 0, "glaciere_etage1": 1 if bool(state["fini"]) else 0,
		"bonnet_glagla": 1 if bool(state["bonnet"]) else 0, "glaciere_bouchon": 1 if bool(state["bouchon"]) else 0,
		"glaciere_etage2": 1 if bool(state["visite2"]) else 0, "glaciere_chef": 1 if bool(state["boss"]) else 0}


func fini() -> bool:
	return bool(state["fini"])


func resolu(n: String) -> bool:
	return bool((state["resolu"] as Dictionary).get(n, false))


# =================================================================== les grilles

func _preparer(n: String) -> void:
	var d: Dictionary = NIVEAUX[n]
	var carte: Array = d["carte"]
	var h: int = carte.size()
	var w: int = str(carte[0]).length()
	var murs: Dictionary = {}
	var cibles: Array = []
	var neiges: Array = []
	var depart: Array = []
	var ce: int = 0
	var sortie := Vector2i.ZERO
	for r in range(h):
		var ligne: String = carte[r]
		for c in range(w):
			var ch: String = ligne[c]
			var cell := Vector2i(c, r)
			if ch == "#" or ch == "E":
				murs[cell] = true
				if ch == "E":
					sortie = cell
			elif ch == "." or ch == "*":
				cibles.append(cell)
				neiges.append(cell)
			elif ch == ",":
				neiges.append(cell)
			if ch == "$" or ch == "*":
				depart.append(cell)
			if ch == "@":
				ce = c
	_niv[n] = {"w": w, "h": h, "ce": ce, "z0": float(d["z0"]), "x0": float(d.get("x0", 0.0)), "y": float(d.get("y", 0.0)), "sorte": str(d["sorte"]),
		"murs": murs, "cibles": cibles, "neiges": neiges, "depart": depart, "sortie": sortie, "entree": Vector2i(ce, h - 1), "blocs": [], "anim": 0.0,
		"decals": []}


## Le centre d'une case (local, au sol). La rangée 0 (la sortie) est au bout ; la dernière, à l'entrée.
func _centre(N: Dictionary, cell: Vector2i) -> Vector3:
	return Vector3(float(N["x0"]) + float(cell.x - int(N["ce"])) * C, float(N["y"]), float(N["z0"]) + float(int(N["h"]) - 1 - cell.y) * C + C * 0.5)


func _case_de(N: Dictionary, l: Vector3) -> Vector2i:
	return Vector2i(roundi((l.x - float(N["x0"])) / C) + int(N["ce"]), int(N["h"]) - 1 - floori((l.z - float(N["z0"])) / C))


func _dedans(N: Dictionary, cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < int(N["w"]) and cell.y < int(N["h"])


func _porte_case(N: Dictionary, cell: Vector2i) -> bool:
	return cell == (N["entree"] as Vector2i) or cell == (N["sortie"] as Vector2i)


func _bloc_en(N: Dictionary, cell: Vector2i) -> int:
	var bl: Array = N["blocs"]
	for i in range(bl.size()):
		if (bl[i]["case"] as Vector2i) == cell:
			return i
	return -1


## (pour les essais) la caisse (ou le bloc) posée sur cette case, ou -1.
func bloc_en(n: String, cell: Vector2i) -> int:
	return _bloc_en(_niv[n], cell) if _niv.has(n) else -1


func cases(n: String) -> Array:
	var out: Array = []
	for b in _niv[n]["blocs"]:
		out.append(b["case"])
	return out


func _bloque(N: Dictionary, cell: Vector2i) -> bool:
	return not _dedans(N, cell) or (N["murs"] as Dictionary).has(cell) or _bloc_en(N, cell) >= 0


## V254 : où s'arrête un bloc qui glisse de c dans le sens d (c s'il ne bouge pas) : contre un mur, un autre
## bloc, ou dans un tas de neige.
func _glisse_fin(N: Dictionary, c: Vector2i, d: Vector2i) -> Vector2i:
	var p: Vector2i = c
	while true:
		var n: Vector2i = p + d
		if _bloque(N, n):
			return p
		p = n
		if (N["neiges"] as Array).has(p):
			return p
	return p


func _sur_cible(N: Dictionary) -> int:
	var k: int = 0
	for b in N["blocs"]:
		if (N["cibles"] as Array).has(b["case"]):
			k += 1
	return k


## Une caisse dans un coin (deux murs, pas sur un flocon) : elle n'en sortira plus.
func _coincee(N: Dictionary, cell: Vector2i) -> bool:
	if (N["cibles"] as Array).has(cell):
		return false
	var m: Dictionary = N["murs"]
	var v: bool = m.has(cell + Vector2i(0, -1)) or m.has(cell + Vector2i(0, 1))
	var hz: bool = m.has(cell + Vector2i(-1, 0)) or m.has(cell + Vector2i(1, 0))
	return v and hz


# =================================================================== les matières

func _tex(nom: String) -> Texture2D:
	var p: String = TEX + nom
	return load(p) if ResourceLoader.exists(p) else null


func _surf(nom: String, tint: Color, rough: float, nscale: float, tri: float, monde: bool = true) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = _tex(nom + ".png")
	var nt: Texture2D = _tex(nom + "_n.png")
	if nt != null:
		m.normal_enabled = true
		m.normal_texture = nt
		m.normal_scale = nscale
	m.albedo_color = tint
	m.roughness = rough
	if tri > 0.0:
		m.uv1_triplanar = true
		m.uv1_world_triplanar = monde
		m.uv1_scale = Vector3.ONE * tri
	return m


func _plat(c: Color, rough: float, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


func _lueur(c: Color, e: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c * 0.8
	m.roughness = 0.12
	m.metallic_specular = 0.9
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = e
	m.rim_enabled = true
	m.rim = 0.4
	return m


func _flocon(c: Color, e: float, alpha: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var t: Texture2D = _tex("braise/givre_sym.png")
	m.albedo_texture = t
	m.albedo_color = Color(c.r, c.g, c.b, alpha)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.emission_enabled = true
	m.emission_texture = t
	m.emission = c
	m.emission_energy_multiplier = e
	m.roughness = 0.4
	return m


func _materiaux() -> void:
	# la glace des murs : des blocs taillés (deux teintes, qu'on alterne)
	for g in [["glace253", Color(0.58, 0.76, 0.95), 0.42], ["glace253b", Color(0.46, 0.66, 0.9), 0.34]]:
		var m: StandardMaterial3D = _surf("braise/glace", g[1], 0.16, 0.9, float(g[2]))
		m.metallic_specular = 0.8
		m.rim_enabled = true
		m.rim = 0.2
		kit.mats[str(g[0])] = m
	kit.mats["sol253"] = _surf("braise/givre", Color(0.76, 0.84, 0.97), 0.5, 1.0, 0.45)
	kit.mats["joint253"] = _plat(Color(0.1, 0.13, 0.19), 0.85)
	kit.mats["roche253"] = _surf("soleils/roche", Color(0.42, 0.48, 0.6), 0.9, 1.2, 0.22)
	kit.mats["neige253"] = _plat(Color(0.8, 0.85, 0.92), 0.95)
	kit.mats["trace253"] = _plat(Color(0.34, 0.42, 0.54), 0.9)
	var gl: StandardMaterial3D = _plat(Color(0.74, 0.9, 1.0), 0.05)
	gl.metallic_specular = 1.0
	gl.emission_enabled = true
	gl.emission = Color(0.3, 0.6, 0.9)
	gl.emission_energy_multiplier = 0.18
	gl.rim_enabled = true
	gl.rim = 0.5
	kit.mats["glacon253"] = gl
	kit.mats["cristal253"] = _lueur(Color(0.3, 0.7, 1.0), 0.55)
	kit.mats["lanterne253"] = _lueur(Color(1.0, 0.74, 0.4), 1.8)
	kit.mats["bois253"] = _surf("azur/planches", Color(0.78, 0.62, 0.46), 0.85, 1.0, 0.0)
	kit.mats["boissombre253"] = _plat(Color(0.26, 0.18, 0.12), 0.9)
	kit.mats["fer253"] = _plat(Color(0.32, 0.33, 0.36), 0.45, 0.7)
	kit.mats["bronze253"] = _plat(Color(0.72, 0.52, 0.26), 0.35, 0.8)
	kit.mats["noir253"] = _plat(Color(0.01, 0.012, 0.02), 1.0)
	var po: StandardMaterial3D = _surf("braise/glace", Color(0.56, 0.78, 1.0), 0.08, 0.8, 0.5, false)
	po.emission_enabled = true
	po.emission = Color(0.25, 0.5, 0.8)
	po.emission_energy_multiplier = 0.3
	po.metallic_specular = 1.0
	kit.mats["porte253"] = po
	kit.mats["flocon253"] = _flocon(Color(0.55, 0.85, 1.0), 1.4, 0.95)
	var bo: StandardMaterial3D = _surf("braise/glace", Color(0.7, 0.86, 1.0), 0.1, 0.6, 0.35)
	bo.emission_enabled = true
	bo.emission = Color(0.3, 0.55, 0.85)
	bo.emission_energy_multiplier = 0.22
	bo.rim_enabled = true
	bo.rim = 0.35
	kit.mats["bouchon253"] = bo
	for l in [["r", Color(0.85, 0.14, 0.18)], ["b", Color(0.2, 0.45, 0.92)], ["j", Color(0.95, 0.78, 0.12)], ["v", Color(0.2, 0.66, 0.32)],
			["rose", Color(0.95, 0.42, 0.72)], ["violet", Color(0.56, 0.3, 0.88)], ["orange", Color(1.0, 0.5, 0.1)], ["blanc", Color(0.94, 0.95, 0.97)]]:
		kit.mats["laine_%s253" % str(l[0])] = _plat(l[1], 0.95)
	# V254 : la glace polie (où les blocs glissent), ses bulles ; les blocs du trône, le premier bloc de Grêlon
	# (une glace sombre et profonde, presque noire de près : les tas de neige blancs s'y voient de loin)
	var pa: StandardMaterial3D = _surf("braise/glace", Color(0.26, 0.42, 0.64), 0.03, 0.4, 0.5)
	pa.metallic_specular = 1.0
	pa.rim_enabled = true
	pa.rim = 0.3
	kit.mats["patin254"] = pa
	kit.mats["bulle254"] = _plat(Color(0.85, 0.95, 1.0), 0.1)
	var bl: StandardMaterial3D = _surf("braise/glace", Color(0.84, 0.97, 1.0), 0.05, 1.0, 0.9)
	bl.metallic_specular = 1.0
	bl.emission_enabled = true
	bl.emission = Color(0.35, 0.75, 0.95)
	bl.emission_energy_multiplier = 0.3
	kit.mats["bloc254"] = bl
	var pr: StandardMaterial3D = _surf("braise/glace", Color(1.0, 0.92, 0.7), 0.05, 1.0, 0.9)
	pr.metallic_specular = 1.0
	pr.emission_enabled = true
	pr.emission = Color(1.0, 0.8, 0.45)
	pr.emission_energy_multiplier = 0.4
	kit.mats["premier254"] = pr
	kit.mats["argent254"] = _plat(Color(0.82, 0.84, 0.88), 0.25, 0.85)
	kit.mats["bouchon_face253"] = _plat(Color(0.1, 0.13, 0.19), 0.85)
	_mat_cible = _flocon(Color(0.5, 0.8, 1.0), 0.7, 0.75)
	_mat_cible_ok = _flocon(Color(0.7, 0.95, 1.0), 2.6, 1.0)
	_mat_givre_ok = StandardMaterial3D.new()
	_mat_givre_ok.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_givre_ok.albedo_color = Color(0.72, 0.9, 1.0, 0.28)
	_mat_givre_ok.emission_enabled = true
	_mat_givre_ok.emission = Color(0.35, 0.7, 1.0)
	_mat_givre_ok.emission_energy_multiplier = 0.55
	_mat_givre_ok.roughness = 0.2


# =================================================================== les outils

func _sol(x0: float, x1: float, z0: float, z1: float, y: float = 0.0, k: String = "sol253") -> void:
	kit.solid(X(Vector3((x0 + x1) * 0.5, y - 0.3, (z0 + z1) * 0.5)), Vector3(x1 - x0, 0.6, z1 - z0), k, 3.0, 4)


func _plafond(x0: float, x1: float, z0: float, z1: float, y: float = 0.0, h: float = HAUT) -> void:
	kit.box(X(Vector3((x0 + x1) * 0.5, y + h + 0.3, (z0 + z1) * 0.5)), Vector3(x1 - x0, 0.6, z1 - z0), "roche253", 3.0, 8)


## Un glaçon qui pend (de « l », local, vers le bas).
func _glacon(l: Vector3, long: float, r: float) -> void:
	kit.cyl(Transform3D(Basis(Vector3.RIGHT, PI), W(l)), r, 0.0, long, "glacon253", 5, false, 1.0)


## Une rangée de glaçons le long du plafond, de a à b (locaux, à la hauteur du plafond).
func _glacons(a: Vector3, b: Vector3, n: int, seed_v: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	for i in range(n):
		var p: Vector3 = a.lerp(b, (float(i) + rng.randf_range(0.2, 0.8)) / n)
		_glacon(p, rng.randf_range(0.25, 0.95), rng.randf_range(0.04, 0.09))


## Un ovoïde (ou sa moitié haute) de rayons r, centré en c (local), tourné par b : un tas de neige, un
## pompon, le bouchon de glace.
func _ovale(c: Vector3, r: Vector3, k: String, seg: int = 12, rangs: int = 6, demi: bool = true, b: Basis = Basis()) -> void:
	var st: SurfaceTool = kit._st(k)
	var lat0: float = 0.0 if demi else -PI * 0.5
	var pts: Array = []
	for j in range(rangs + 1):
		var la: float = lerpf(lat0, PI * 0.5, float(j) / rangs)
		var ligne: Array = []
		for i in range(seg + 1):
			var lo: float = TAU * float(i) / seg
			var d := Vector3(cos(la) * cos(lo), sin(la), cos(la) * sin(lo))
			var p: Vector3 = W(c + b * Vector3(d.x * r.x, d.y * r.y, d.z * r.z))
			var nrm: Vector3 = (b * Vector3(d.x / r.x, d.y / r.y, d.z / r.z)).normalized()
			ligne.append([p, nrm, Vector2(float(i) / seg * 2.0, float(j) / rangs)])
		pts.append(ligne)
	for j2 in range(rangs):
		for i2 in range(seg):
			var l0: Array = pts[j2]
			var l1: Array = pts[j2 + 1]
			_tri_lisse(st, l0[i2], l0[i2 + 1], l1[i2 + 1])
			_tri_lisse(st, l0[i2], l1[i2 + 1], l1[i2])


func _tri_lisse(st: SurfaceTool, a: Array, b: Array, c: Array) -> void:
	var n: Vector3 = (a[1] as Vector3) + (b[1] as Vector3) + (c[1] as Vector3)
	if ((b[0] as Vector3) - (a[0] as Vector3)).cross((c[0] as Vector3) - (a[0] as Vector3)).dot(n) > 0.0:
		var t: Array = b
		b = c
		c = t
	for v in [a, b, c]:
		st.set_normal(v[1])
		st.set_uv(v[2])
		st.add_vertex(v[0])


## Une touffe de cristaux de givre qui brillent (le pied : un bout de glace).
func _cristaux(l: Vector3, axe: Vector3, taille: float, n: int, seed_v: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var up: Vector3 = axe.normalized()
	var side: Vector3 = up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
	kit.cyl(Transform3D(Basis(side, up, side.cross(up).normalized()).orthonormalized(), W(l) - up * taille * 0.05), taille * 0.22, taille * 0.12, taille * 0.12, "glace253b", 6, true, 1.0)
	for i in range(n + 2):
		var d: Vector3 = up.rotated(side, rng.randf_range(-0.45, 0.45)).rotated(up, rng.randf() * TAU).normalized()
		var h: float = taille * rng.randf_range(0.4, 1.0) * (1.0 if i > 0 else 1.15)
		var r: float = h * rng.randf_range(0.15, 0.22)
		var x: Vector3 = d.cross(Vector3.FORWARD if absf(d.z) < 0.9 else Vector3.RIGHT).normalized()
		var z: Vector3 = x.cross(d).normalized()
		var p: Vector3 = W(l + side.rotated(up, rng.randf() * TAU) * rng.randf_range(0.0, taille * 0.16))
		var bs := Basis(x, d, z)
		kit.cyl(Transform3D(bs, p), r, r * 0.9, h * 0.75, "cristal253", 6, false, 1.0)
		kit.cyl(Transform3D(bs, p + d * h * 0.75), r * 0.9, 0.0, h * 0.3, "cristal253", 6, false, 1.0)


func _lumiere(salle: String, l: Vector3, col: Color, e: float, portee: float) -> OmniLight3D:
	return kit.glow_light(rooms[salle]["root"], W(l), col, e, portee)


## Une lanterne des ancêtres qui pend du plafond (une chaîne, une cage de fer, une flamme).
func _lanterne(salle: String, l: Vector3, chaine: float, haut: float = HAUT) -> void:
	kit.cyl(Transform3D(Basis(), W(Vector3(l.x, l.y + haut - chaine, l.z))), 0.015, 0.015, chaine, "fer253", 4, false, 1.0)
	var b: Vector3 = Vector3(l.x, l.y + haut - chaine - 0.42, l.z)
	kit.box(X(b + Vector3(0, 0.2, 0)), Vector3(0.22, 0.3, 0.22), "lanterne253", 1.0)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			kit.box(X(b + Vector3(sx * 0.12, 0.2, sz * 0.12)), Vector3(0.025, 0.36, 0.025), "fer253", 1.0)
	kit.cyl(Transform3D(Basis(), W(b + Vector3(0, 0.38, 0))), 0.18, 0.03, 0.1, "fer253", 8, true, 1.0)
	kit.box(X(b + Vector3(0, 0.02, 0)), Vector3(0.28, 0.04, 0.28), "fer253", 1.0)
	_lumiere(salle, b + Vector3(0, 0.15, 0), Color(1.0, 0.78, 0.52), 1.35, 9.5)


## Un tas de neige au pied d'un mur.
func _congere(l: Vector3, rx: float, ry: float, rz: float) -> void:
	_ovale(l, Vector3(rx, ry, rz), "neige253", 12, 4, true)


# =================================================================== construction

func _build() -> void:
	add_room("palier", Vector3(-4.5, 0.0, -3.0), Vector3(4.5, HAUT, 11.0), Vector3(0.0, 0.1, 2.4), Vector3(0, 0, 1), ["sardines"])
	var voisins: Dictionary = {"sardines": ["palier", "couloir"], "glaces": ["couloir", "nid"], "grande": ["nid", "fond"]}
	for n in ORDRE:
		var N: Dictionary = _niv[n]
		var xa: float = (-float(N["ce"]) - 0.5) * C
		var xb: float = (float(N["w"]) - float(N["ce"]) - 0.5) * C
		var z0: float = N["z0"]
		add_room(n, Vector3(xa, 0.0, z0), Vector3(xb, HAUT, z0 + float(N["h"]) * C), Vector3(0.0, 0.1, z0 + 1.0), Vector3(0, 0, 1), voisins[n])
	add_room("couloir", Vector3(-3.2, 0.0, 19.75), Vector3(3.2, HAUT, 31.75), Vector3(0.0, 0.1, 20.4), Vector3(0, 0, 1), ["sardines", "glaces"])
	add_room("nid", Vector3(-6.0, 0.0, 41.75), Vector3(6.0, HAUT, 55.75), Vector3(0.0, 0.1, 42.4), Vector3(0, 0, 1), ["glaces", "grande"])
	add_room("fond", Vector3(-4.5, -3.0, 65.75), Vector3(4.5, HAUT, 77.5), Vector3(0.0, 0.1, 66.4), Vector3(0, 0, 1), ["grande"])
	# V254 : le deuxième étage
	add_room("e2_arrivee", Vector3(X2 - 4.5, Y2, -3.0), Vector3(X2 + 4.5, Y2 + HAUT, 11.0), Vector3(X2, Y2 + 0.1, 2.4), Vector3(0, 0, 1), ["lac"])
	var voisins2: Dictionary = {"lac": ["e2_arrivee", "e2_galerie"], "miroirs": ["e2_galerie", "trone"]}
	for n3 in ORDRE2:
		var N3: Dictionary = _niv[n3]
		var xa3: float = X2 + (-float(N3["ce"]) - 0.5) * C
		var xb3: float = X2 + (float(N3["w"]) - float(N3["ce"]) - 0.5) * C
		var z3: float = N3["z0"]
		add_room(n3, Vector3(xa3, Y2, z3), Vector3(xb3, Y2 + HAUT, z3 + float(N3["h"]) * C), Vector3(X2, Y2 + 0.1, z3 + 1.0), Vector3(0, 0, 1), voisins2[n3])
	add_room("e2_galerie", Vector3(X2 - 3.6, Y2, 21.0), Vector3(X2 + 3.6, Y2 + HAUT, 33.0), Vector3(X2, Y2 + 0.1, 21.7), Vector3(0, 0, 1), ["lac", "miroirs"])
	add_room("trone", Vector3(X2 - 8.0, Y2, 44.25), Vector3(X2 + 11.2, Y2 + HAUT2, 62.0), Vector3(X2, Y2 + 0.1, 45.3), Vector3(0, 0, 1), ["miroirs"])
	_b_palier()
	for n2 in ORDRE + ORDRE2:
		_b_grille(str(n2))
	_b_couloir()
	_b_nid()
	_b_fond()
	Etage2.batir(self)
	kit.commit()
	# le bouchon (et sa tête gravée) : leurs maillages à part, pour qu'il fonde
	for nom in ["Ville_bouchon253", "Ville_bouchon_face253"]:
		var mb: Node = (rooms["fond"]["root"] as Node3D).get_node_or_null(nom)
		if mb is MeshInstance3D:
			_bouchon_mi.append(mb)


## Le palier : le pied de l'escalier des ancêtres, de vieilles étagères, une luge, les traits gravés.
func _b_palier() -> void:
	_in_room("palier")
	kit.room(X(Vector3.ZERO), -4.5, 4.5, 0.0, 11.0, 0.0, HAUT, "glace253", "", [["n", 0.0, 2.6, HAUT + 1.0], ["s", 0.0, C + 0.02, PORTE]], "", 0.8, 2.5)
	_sol(-4.5, 4.5, 0.0, 11.0)
	_plafond(-5.3, 5.3, -0.8, 11.0)
	# l'escalier qui remonte vers la grille (on ne le monte pas : on remonte avec E)
	for s in [-1.0, 1.0]:
		kit.solid(X(Vector3(s * 1.7, HAUT * 0.5, -3.6)), Vector3(0.8, HAUT, 5.6), "glace253b", 2.5)
	kit.stair(W(Vector3(0.0, 0.0, -0.2)), W(Vector3(0.0, 3.4, -5.4)), 2.6, "glace253b")
	kit.box(X(Vector3(0.0, HAUT + 0.3, -3.6)), Vector3(4.2, 0.6, 5.6), "roche253", 3.0, 8)
	kit.box(X(Vector3(0.0, 4.0, -5.9)), Vector3(2.6, 1.4, 0.2), "noir253", 1.0, 16)
	kit.col_box(X(Vector3(0.0, 2.0, -0.9)), Vector3(2.6, 4.0, 0.3))
	_glacons(Vector3(-1.2, HAUT, -0.4), Vector3(1.2, HAUT, -0.4), 6, 2531)
	# la lanterne, les cristaux
	_lanterne("palier", Vector3(0.0, 0.0, 5.6), 0.9)
	_cristaux(Vector3(-3.9, 0.0, 10.2), Vector3(0.3, 1.0, -0.2), 0.9, 4, 2532)
	_cristaux(Vector3(3.9, 3.6, 0.5), Vector3(-0.6, -0.3, 0.6), 0.6, 3, 2533)
	_lumiere("palier", Vector3(-3.5, 1.0, 9.6), Color(0.45, 0.8, 1.0), 0.7, 6.0)
	# les étagères des ancêtres (des pains de glace rangés, des pots)
	for z in [3.2, 7.4]:
		var e: Vector3 = Vector3(-4.05, 0.0, z)
		for sz in [-1.0, 1.0]:
			kit.box(X(e + Vector3(0, 1.1, sz * 1.0)), Vector3(0.08, 2.2, 0.08), "boissombre253", 1.0)
		for k in range(3):
			var y: float = 0.35 + k * 0.7
			kit.box(X(e + Vector3(0, y, 0)), Vector3(0.7, 0.05, 2.1), "boissombre253", 1.0)
			for j in range(3 - (k % 2)):
				kit.box(X(e + Vector3(0.02, y + 0.2, -0.6 + j * 0.62), 0.1 * j), Vector3(0.42, 0.34, 0.42), "glace253", 0.6)
		kit.col_box(X(e + Vector3(0, 1.1, 0)), Vector3(0.75, 2.2, 2.1))
	# une luge, contre le mur
	var lg: Vector3 = Vector3(3.6, 0.0, 6.5)
	for sx2 in [-1.0, 1.0]:
		kit.box(X(lg + Vector3(sx2 * 0.32, 0.05, 0)), Vector3(0.05, 0.06, 1.7), "fer253", 1.0)
		kit.box(X(lg + Vector3(sx2 * 0.32, 0.2, 0.0)), Vector3(0.06, 0.26, 0.06), "boissombre253", 1.0)
		kit.box(X(lg + Vector3(sx2 * 0.32, 0.2, 0.6)), Vector3(0.06, 0.26, 0.06), "boissombre253", 1.0)
		kit.box(X(lg + Vector3(sx2 * 0.32, 0.2, -0.6)), Vector3(0.06, 0.26, 0.06), "boissombre253", 1.0)
	kit.box(X(lg + Vector3(0, 0.36, 0)), Vector3(0.8, 0.06, 1.5), "bois253", 1.0)
	kit.col_box(X(lg + Vector3(0, 0.2, 0)), Vector3(0.8, 0.4, 1.7))
	# les traits gravés : les blocs rangés par les ancêtres, un par jour, par paquets de cinq
	var rng := RandomNumberGenerator.new()
	rng.seed = 2534
	for g in range(14):
		var gx: float = 2.0 + float(g % 7) * 0.42
		var gy: float = 2.3 - floorf(g / 7.0) * 0.55
		for t in range(4):
			kit.box(X(Vector3(4.49, gy, gx + t * 0.07)), Vector3(0.02, 0.36, 0.022), "joint253", 1.0)
		kit.box(Transform3D(Basis(Vector3.RIGHT, 0.9), W(Vector3(4.49, gy, gx + 0.1))), Vector3(0.02, 0.42, 0.022), "joint253", 1.0)
	# la neige, aux pieds des murs
	_congere(Vector3(-3.9, 0.0, 0.8), 1.1, 0.4, 0.9)
	_congere(Vector3(3.9, 0.0, 10.3), 1.0, 0.35, 0.8)
	_congere(Vector3(3.8, 0.0, 1.0), 0.8, 0.3, 0.7)
	_glacons(Vector3(-4.3, HAUT, 1.0), Vector3(-4.3, HAUT, 10.0), 9, 2535)
	_glacons(Vector3(4.3, HAUT, 1.0), Vector3(4.3, HAUT, 10.0), 9, 2536)


## Une salle d'énigme : la grille (des murs de blocs de glace taillés, empilés ; des dalles au sol, des
## flocons gravés), les caisses (ou les blocs), la cloche, la herse de la sortie.
func _b_grille(n: String) -> void:
	_in_room(n)
	var N: Dictionary = _niv[n]
	var w: int = N["w"]
	var h: int = N["h"]
	var z0: float = N["z0"]
	var y0: float = N["y"]
	var glisse: bool = str(N["sorte"]) == "glisse"
	var xa: float = float(N["x0"]) + (-float(N["ce"]) - 0.5) * C
	var xb: float = float(N["x0"]) + (float(w) - float(N["ce"]) - 0.5) * C
	var zb: float = z0 + float(h) * C
	var mx: float = (xa + xb) * 0.5
	var mz: float = (z0 + zb) * 0.5
	# le sol : une dalle par case, des joints sombres ; une seule collision ; le plafond
	kit.box(X(Vector3(mx, y0 - 0.05, mz)), Vector3(xb - xa, 0.08, zb - z0), "joint253", 2.0, 4)
	kit.col_box(X(Vector3(mx, y0 - 0.3, mz)), Vector3(xb - xa, 0.6, zb - z0))
	_plafond(xa, xb, z0, zb, y0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2540 + w * 13 + h
	var murs: Dictionary = N["murs"]
	var neiges: Array = N["neiges"]
	for r in range(h):
		for c in range(w):
			var cell := Vector2i(c, r)
			var p: Vector3 = _centre(N, cell)
			if not murs.has(cell) or _porte_case(N, cell):
				# (V254 : de la glace polie, d'un seul tenant, là où les blocs glissent ; des tas de neige)
				if glisse:
					kit.box(X(p + Vector3(0, -0.04, 0)), Vector3(C, 0.08, C), "patin254", 2.5, 4)
					if neiges.has(cell):
						kit.box(X(p + Vector3(0, 0.02, 0)), Vector3(C - 0.12, 0.07, C - 0.12), "neige253", 1.0, 4 | 1 | 2 | 16 | 32)
						for k3 in range(4):
							var a3: float = TAU * k3 / 4.0 + rng.randf_range(-0.4, 0.4)
							_ovale(p + Vector3(cos(a3) * 0.52, 0.0, sin(a3) * 0.52), Vector3(0.18, 0.08, 0.14), "neige253", 6, 2, true, Basis(Vector3.UP, -a3))
				else:
					kit.box(X(p + Vector3(0, -0.04, 0)), Vector3(C - 0.035, 0.08, C - 0.035), "sol253", 1.25, 4 | 1 | 2 | 16 | 32)
				if _porte_case(N, cell):
					# le linteau : dessous, et la face qui regarde la salle
					var cote: int = 32 if r == 0 else 16
					kit.box(X(p + Vector3(0, (PORTE + HAUT) * 0.5, 0)), Vector3(C, HAUT - PORTE, C), "glace253b", 1.5, 8 | cote)
				continue
			kit.col_box(X(p + Vector3(0, HAUT * 0.5, 0)), Vector3(C, HAUT, C))
			var faces: int = 0
			for e in [[Vector2i(1, 0), 1], [Vector2i(-1, 0), 2], [Vector2i(0, -1), 16], [Vector2i(0, 1), 32]]:
				var nb: Vector2i = cell + (e[0] as Vector2i)
				if _dedans(N, nb) and (not murs.has(nb) or _porte_case(N, nb)):
					faces |= int(e[1])
			if faces == 0:
				continue
			# le fond sombre des joints, puis trois rangs de blocs de glace, chacun un peu en saillie ou en retrait
			kit.box(X(p + Vector3(0, HAUT * 0.5, 0)), Vector3(C - 0.03, HAUT, C - 0.03), "joint253", 2.0, faces)
			var yk: float = 0.0
			for k in range(3):
				var hk: float = [1.45, 1.6, 1.55][k]
				var j: float = rng.randf_range(0.0, 0.045)
				var cle: String = "glace253" if (c * 7 + r * 3 + k) % 3 != 0 else "glace253b"
				kit.box(X(p + Vector3(0, yk + hk * 0.5, 0)), Vector3(C - 0.022 + j, hk - 0.03, C - 0.022 + j), cle, 1.25, faces)
				yk += hk
			# des glaçons au bord du plafond, au-dessus des cases ouvertes
			for e2 in [[Vector2i(1, 0), Vector3(0.6, 0, 0)], [Vector2i(-1, 0), Vector3(-0.6, 0, 0)], [Vector2i(0, -1), Vector3(0, 0, 0.6)], [Vector2i(0, 1), Vector3(0, 0, -0.6)]]:
				var nb2: Vector2i = cell + (e2[0] as Vector2i)
				if _dedans(N, nb2) and not murs.has(nb2) and rng.randf() < 0.55:
					var bord: Vector3 = p + (e2[1] as Vector3) + Vector3(0, HAUT, 0)
					var lat: Vector3 = Vector3(absf((e2[1] as Vector3).z), 0, absf((e2[1] as Vector3).x))
					_glacon(bord + lat * rng.randf_range(-0.45, 0.45), rng.randf_range(0.2, 0.75), rng.randf_range(0.035, 0.07))
	# les flocons gravés (on les allume quand une caisse est dessus) ; V254 : sur leur tas de neige
	var decals: Array = []
	var qm := QuadMesh.new()
	qm.size = Vector2(1.18, 1.18) if not glisse else Vector2(1.0, 1.0)
	for t in N["cibles"]:
		var mi := MeshInstance3D.new()
		mi.name = "Flocon_%s_%d" % [n, decals.size()]
		mi.mesh = qm
		mi.material_override = _mat_cible
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		(rooms[n]["root"] as Node3D).add_child(mi)
		mi.global_transform = Transform3D(Basis(Vector3.UP, 0.3) * Basis(Vector3.RIGHT, -PI * 0.5), W(_centre(N, t) + Vector3(0, 0.062 if glisse else 0.012, 0)))
		decals.append(mi)
	N["decals"] = decals
	# les caisses (ou les blocs de glace)
	var blocs: Array = []
	var bloc: bool = str(N["sorte"]) != "caisse"
	for i in range(N["depart"].size()):
		var nd := Node3D.new()
		nd.name = "%s_%s_%d" % ["Bloc" if bloc else "Caisse", n, i]
		(rooms[n]["root"] as Node3D).add_child(nd)
		var mi2 := MeshInstance3D.new()
		mi2.mesh = _mesh_bloc() if bloc else _mesh_caisse()
		mi2.rotation.y = rng.randf_range(-0.03, 0.03)
		nd.add_child(mi2)
		# (haute : on ne grimpe pas dessus, on ne l'enjambe pas — on la pousse)
		var sb := StaticBody3D.new()
		sb.name = "Corps"
		sb.set_meta("bloc253", [n, i])
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(0.98, 3.0, 0.98)
		cs.shape = bx
		cs.position = Vector3(0, 1.5, 0)
		sb.add_child(cs)
		nd.add_child(sb)
		nd.global_position = W(_centre(N, N["depart"][i]))
		blocs.append({"case": N["depart"][i], "noeud": nd, "mi": mi2, "ia": {}})
	N["blocs"] = blocs
	# la herse de glace de la sortie
	gate(n, n, _centre(N, N["sortie"]), C + 0.06, PORTE, 0.32, 0.0, "porte253", "flocon253")
	# la cloche (près de l'entrée, à gauche) : on tire la chaînette, tout est remis en place
	var cl: Vector3 = _cloche(N)
	kit.box(X(cl + Vector3(0, 2.75, 0.12)), Vector3(0.06, 0.06, 0.26), "fer253", 1.0)
	kit.cyl(Transform3D(Basis(), W(cl + Vector3(0, 2.45, 0.24))), 0.15, 0.06, 0.26, "bronze253", 12, true, 1.0)
	kit.cyl(Transform3D(Basis(), W(cl + Vector3(0, 1.35, 0.24))), 0.008, 0.008, 1.1, "fer253", 4, false, 1.0)
	kit.box(X(cl + Vector3(0, 1.3, 0.24)), Vector3(0.1, 0.1, 0.03), "bronze253", 1.0)
	# la lumière : une lanterne au-dessus de la case ouverte la plus proche du milieu, deux touffes de cristaux
	# sur les murs, dans les coins
	var mil := Vector3(mx, y0, mz)
	var best: Vector3 = mil
	var best_d: float = INF
	for r2 in range(h):
		for c2 in range(w):
			if murs.has(Vector2i(c2, r2)):
				continue
			var q0: Vector3 = _centre(N, Vector2i(c2, r2))
			if q0.distance_to(mil) < best_d:
				best_d = q0.distance_to(mil)
				best = q0
	_lanterne(n, best, 0.8)
	var coins: Array = [Vector3(xa + C, y0 + HAUT - 0.6, zb - C * 1.5), Vector3(xb - C, y0 + HAUT - 0.6, z0 + C * 1.5)]
	for k2 in range(coins.size()):
		var q: Vector3 = coins[k2]
		var vers: float = -signf(q.x - mx)
		_cristaux(q, Vector3(vers * 0.6, -1.0, 0.0), 0.55, 3, 2550 + k2 + w)
		_lumiere(n, q + Vector3(vers * 0.5, -0.4, 0), Color(0.45, 0.82, 1.0), 0.65, 6.0)


## La cloche d'une salle d'énigme : contre le mur de l'entrée, à gauche de la porte (locale, au sol).
func _cloche(N: Dictionary) -> Vector3:
	return Vector3(float(N["x0"]) - C, float(N["y"]), float(N["z0"]) + C)


## Une caisse de sardines : des planches, un cadre sombre, une sardine peinte au pochoir sur deux faces.
func _mesh_caisse() -> ArrayMesh:
	if _m_caisse != null:
		return _m_caisse
	var m := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_cube(st, Vector3(0, 0.5, 0), Vector3(0.92, 0.92, 0.92), 0.92)
	st.generate_tangents()
	st.commit(m)
	m.surface_set_material(0, kit.mat("bois253"))
	var st2 := SurfaceTool.new()
	st2.begin(Mesh.PRIMITIVE_TRIANGLES)
	var e: float = 0.455
	for a in [-e, e]:
		for b in [-e, e]:
			_cube(st2, Vector3(a, 0.5, b), Vector3(0.09, 1.0, 0.09), 1.0)
			_cube(st2, Vector3(0, 0.5 + a, b), Vector3(1.0, 0.09, 0.09), 1.0)
			_cube(st2, Vector3(a, 0.5 + b, 0), Vector3(0.09, 0.09, 1.0), 1.0)
	# les écharpes de bois en travers, sur les côtés sans pochoir
	for sx in [-1.0, 1.0]:
		var bs := Basis(Vector3.RIGHT, 0.785)
		_cube_xf(st2, Transform3D(bs, Vector3(sx * 0.475, 0.5, 0)), Vector3(0.04, 0.08, 1.18))
	st2.commit(m)
	m.surface_set_material(1, kit.mat("boissombre253"))
	var st3 := SurfaceTool.new()
	st3.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sz in [-1.0, 1.0]:
		var c: Vector3 = Vector3(0, 0.5, sz * 0.462)
		var nz := Vector3(0, 0, sz)
		var u := Vector3(-sz, 0, 0) * 0.3
		var v := Vector3(0, 0.3, 0)
		_tri(st3, c - u - v, c + u - v, c + u + v, nz, Vector2(0, 1), Vector2(1, 1), Vector2(1, 0))
		_tri(st3, c - u - v, c + u + v, c - u + v, nz, Vector2(0, 1), Vector2(1, 0), Vector2(0, 0))
	st3.commit(m)
	var po := StandardMaterial3D.new()
	po.albedo_texture = _tex("items/sardine.png")
	po.albedo_color = Color(0.32, 0.36, 0.46)
	po.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	po.alpha_scissor_threshold = 0.5
	po.roughness = 0.9
	m.surface_set_material(2, po)
	_m_caisse = m
	return m


## Un bloc de glace de Grêlon : un cube taillé, un peu de neige dessus.
func _mesh_bloc() -> ArrayMesh:
	if _m_bloc != null:
		return _m_bloc
	var m := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_cube(st, Vector3(0, 0.5, 0), Vector3(0.98, 0.98, 0.98), 0.98)
	st.generate_tangents()
	st.commit(m)
	# (plus clair, plus vert d'eau que les murs : on le distingue d'un coup d'œil)
	var gl: StandardMaterial3D = _surf("braise/glace", Color(0.84, 0.97, 1.0), 0.05, 1.0, 0.9, false)
	gl.metallic_specular = 1.0
	gl.emission_enabled = true
	gl.emission = Color(0.35, 0.75, 0.95)
	gl.emission_energy_multiplier = 0.3
	gl.rim_enabled = true
	gl.rim = 0.5
	m.surface_set_material(0, gl)
	var st2 := SurfaceTool.new()
	st2.begin(Mesh.PRIMITIVE_TRIANGLES)
	_cube(st2, Vector3(0.04, 0.99, -0.03), Vector3(0.82, 0.04, 0.78), 1.0)
	st2.commit(m)
	m.surface_set_material(1, kit.mat("neige253"))
	# les sangles de corde de la Taillerie (pour le traîneau), et leur anneau de fer
	var st3 := SurfaceTool.new()
	st3.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sx in [-0.26, 0.26]:
		_cube(st3, Vector3(sx, 0.995, 0.0), Vector3(0.07, 0.025, 1.0), 1.0)
		for sz in [-1.0, 1.0]:
			_cube(st3, Vector3(sx, 0.5, sz * 0.495), Vector3(0.07, 1.0, 0.025), 1.0)
	st3.commit(m)
	m.surface_set_material(2, _plat(Color(0.5, 0.38, 0.24), 0.95))
	var st4 := SurfaceTool.new()
	st4.begin(Mesh.PRIMITIVE_TRIANGLES)
	_cube_xf(st4, Transform3D(Basis(), Vector3(0, 1.05, 0)), Vector3(0.62, 0.035, 0.035))
	for sx2 in [-0.28, 0.28]:
		_cube_xf(st4, Transform3D(Basis(), Vector3(sx2, 1.03, 0)), Vector3(0.06, 0.05, 0.06))
	st4.commit(m)
	m.surface_set_material(3, kit.mat("fer253"))
	_m_bloc = m
	return m


func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3, ua: Vector2, ub: Vector2, uc: Vector2) -> void:
	if (b - a).cross(c - a).dot(n) > 0.0:
		var t: Vector3 = b
		b = c
		c = t
		var tu: Vector2 = ub
		ub = uc
		uc = tu
	for v in [[a, ua], [b, ub], [c, uc]]:
		st.set_normal(n)
		st.set_uv(v[1])
		st.add_vertex(v[0])


func _cube(st: SurfaceTool, c: Vector3, s: Vector3, tile: float) -> void:
	_cube_xf(st, Transform3D(Basis(), c), s, tile)


func _cube_xf(st: SurfaceTool, xf: Transform3D, s: Vector3, tile: float = 1.0) -> void:
	var h: Vector3 = s * 0.5
	for d in [[Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0), s.z, s.y], [Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0), s.z, s.y],
			[Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1), s.x, s.z], [Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1), s.x, s.z],
			[Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0), s.x, s.y], [Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0), s.x, s.y]]:
		var n: Vector3 = d[0]
		var u: Vector3 = d[1]
		var v: Vector3 = d[2]
		var cc: Vector3 = Vector3(n.x * h.x, n.y * h.y, n.z * h.z)
		var hu: Vector3 = Vector3(u.x * h.x, u.y * h.y, u.z * h.z)
		var hv: Vector3 = Vector3(v.x * h.x, v.y * h.y, v.z * h.z)
		var uw: float = float(d[3]) / tile
		var vh: float = float(d[4]) / tile
		var nw: Vector3 = (xf.basis * n).normalized()
		var p0: Vector3 = xf * (cc - hu - hv)
		var p1: Vector3 = xf * (cc + hu - hv)
		var p2: Vector3 = xf * (cc + hu + hv)
		var p3: Vector3 = xf * (cc - hu + hv)
		_tri(st, p0, p1, p2, nw, Vector2(0, vh), Vector2(uw, vh), Vector2(uw, 0))
		_tri(st, p0, p2, p3, nw, Vector2(0, vh), Vector2(uw, 0), Vector2(0, 0))


## Le couloir : de la neige, des cristaux, des traces de petits pieds ronds.
func _b_couloir() -> void:
	_in_room("couloir")
	kit.room(X(Vector3.ZERO), -3.2, 3.2, 19.75, 31.75, 0.0, HAUT, "glace253", "", [["n", 0.0, C + 0.02, PORTE], ["s", 0.0, C + 0.02, PORTE]], "", 0.8, 2.5)
	_sol(-3.2, 3.2, 19.75, 31.75)
	_plafond(-4.0, 4.0, 19.75, 31.75)
	gate("couloir", "couloir", Vector3(0.0, 0.0, 32.15), C + 0.06, PORTE, 0.32, 0.0, "porte253", "flocon253")
	_congere(Vector3(-2.8, 0.0, 22.5), 0.9, 0.45, 1.6)
	_congere(Vector3(2.7, 0.0, 26.0), 1.0, 0.5, 2.0)
	_congere(Vector3(-2.7, 0.0, 30.2), 0.8, 0.35, 1.2)
	_glacons(Vector3(-3.0, HAUT, 20.5), Vector3(-3.0, HAUT, 31.0), 12, 2560)
	_glacons(Vector3(3.0, HAUT, 20.5), Vector3(3.0, HAUT, 31.0), 12, 2561)
	_glacons(Vector3(-1.5, HAUT, 25.5), Vector3(1.5, HAUT, 27.5), 5, 2562)
	_cristaux(Vector3(-3.15, 2.8, 24.0), Vector3(1.0, 0.2, 0.0), 0.7, 4, 2563)
	_cristaux(Vector3(3.15, 1.2, 29.0), Vector3(-1.0, 0.4, 0.0), 0.8, 4, 2564)
	_lumiere("couloir", Vector3(-2.5, 2.9, 24.0), Color(0.45, 0.82, 1.0), 0.9, 8.0)
	_lumiere("couloir", Vector3(2.5, 1.5, 29.0), Color(0.45, 0.82, 1.0), 0.9, 8.0)
	# des traces de petits pieds ronds, dans tous les sens
	var rng := RandomNumberGenerator.new()
	rng.seed = 2565
	for i in range(26):
		var p: Vector3 = Vector3(rng.randf_range(-2.6, 2.6), 0.006, rng.randf_range(20.5, 31.0))
		kit.disc(Transform3D(Basis(), W(p)), rng.randf_range(0.07, 0.1), "trace253", 8, 1.0)
	# une caisse cassée, des planches
	for k in range(4):
		kit.box(Transform3D(Basis(Vector3.UP, rng.randf_range(-1.0, 1.0)), W(Vector3(2.2 + rng.randf_range(-0.4, 0.4), 0.03 + k * 0.04, 21.4 + rng.randf_range(-0.4, 0.4)))), Vector3(0.9, 0.04, 0.14), "bois253", 1.0)


## Le nid des Grelottins : une couronne de neige, le tas des bonnets volés (celui de Glagla dessus).
func _b_nid() -> void:
	_in_room("nid")
	kit.room(X(Vector3.ZERO), -6.0, 6.0, 41.75, 55.75, 0.0, HAUT, "glace253", "", [["n", 0.0, C + 0.02, PORTE], ["s", 0.0, C + 0.02, PORTE]], "", 0.8, 2.5)
	_sol(-6.0, 6.0, 41.75, 55.75)
	_plafond(-6.8, 6.8, 41.75, 55.75)
	gate("nid", "nid", Vector3(0.0, 0.0, 56.15), C + 0.06, PORTE, 0.32, 0.0, "porte253", "flocon253")
	var rng := RandomNumberGenerator.new()
	rng.seed = 2570
	# la couronne du nid
	for i in range(11):
		var a: float = TAU * i / 11.0
		_ovale(Vector3(cos(a) * 2.6, 0.0, 48.4 + sin(a) * 2.1), Vector3(0.75, 0.42 + rng.randf() * 0.15, 0.55), "neige253", 10, 4, true, Basis(Vector3.UP, -a))
	# le tas des bonnets volés
	var tas: Vector3 = Vector3(-3.6, 0.0, 52.6)
	_tas_bonnets(tas, 1.6, 1.25, 0.65, 26, 2570)
	var laines: Array = ["r", "b", "j", "v", "rose", "violet", "orange"]
	for k3 in range(6):
		_ovale(Vector3(rng.randf_range(-5.0, 5.0), 0.0, rng.randf_range(43.0, 54.5)), Vector3(0.09, 0.05, 0.13), "laine_%s253" % str(laines[k3 % laines.size()]), 6, 3, true)
	_bonnet_glagla(tas + Vector3(0.25, 0.62, -0.05))
	# la lumière : une lanterne volée (chaude), des cristaux (froids)
	_lanterne("nid", Vector3(-3.6, 0.0, 51.0), 1.4)
	_cristaux(Vector3(5.9, 3.2, 45.0), Vector3(-1.0, -0.2, 0.0), 0.8, 4, 2571)
	_cristaux(Vector3(5.2, 0.0, 54.6), Vector3(-0.2, 1.0, -0.3), 1.0, 5, 2572)
	_lumiere("nid", Vector3(5.2, 2.6, 45.0), Color(0.45, 0.82, 1.0), 0.9, 8.0)
	_lumiere("nid", Vector3(4.7, 1.2, 54.0), Color(0.45, 0.82, 1.0), 0.7, 7.0)
	_congere(Vector3(-5.4, 0.0, 43.0), 1.2, 0.6, 1.3)
	_congere(Vector3(5.4, 0.0, 50.0), 1.0, 0.5, 2.0)
	for s in [-1.0, 1.0]:
		_glacons(Vector3(s * 5.8, HAUT, 42.5), Vector3(s * 5.8, HAUT, 55.0), 14, 2573 + int(s))
	_glacons(Vector3(-2.0, HAUT, 48.0), Vector3(2.0, HAUT, 49.0), 7, 2575)


## Un tas de neige couvert de bonnets volés (et d'écharpes qui pendent).
func _tas_bonnets(tas: Vector3, rx: float, rz: float, hy0: float, n: int, seed_v: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	_ovale(tas, Vector3(rx, hy0, rz), "neige253", 14, 5, true)
	var laines: Array = ["r", "b", "j", "v", "rose", "violet", "orange"]
	for k in range(n):
		var a2: float = rng.randf() * TAU
		var rr: float = sqrt(rng.randf()) * 0.92
		var dx: float = cos(a2) * rr * rx
		var dz: float = sin(a2) * rr * rz
		var hy: float = hy0 * sqrt(maxf(0.0, 1.0 - rr * rr)) - 0.04
		var lc: String = "laine_%s253" % str(laines[k % laines.size()])
		var bs: Basis = Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.7, 0.7))
		var pb: Vector3 = W(tas + Vector3(dx, hy, dz))
		kit.cyl(Transform3D(bs, pb), 0.15, 0.03, 0.27, lc, 9, true, 1.0)
		kit.cyl(Transform3D(bs, pb), 0.155, 0.15, 0.05, "laine_blanc253", 9, false, 1.0)
		_ovale(L(pb + bs * Vector3(0, 0.28, 0)), Vector3(0.05, 0.05, 0.05), "laine_blanc253" if k % 3 != 0 else lc, 6, 3, false)
	for k2 in range(5):
		var lc2: String = "laine_%s253" % str(laines[(k2 * 3 + 1) % laines.size()])
		kit.box(Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.FORWARD, 0.5), W(tas + Vector3(rng.randf_range(-rx * 0.85, rx * 0.85), 0.2, rng.randf_range(-rz * 0.85, rz * 0.85)))), Vector3(0.16, 0.02, 1.1), lc2, 1.0)
	kit.col_box(X(tas + Vector3(0, hy0 * 0.45, 0)), Vector3(rx * 1.6, hy0 * 0.9, rz * 1.6))


## Le troisième bonnet de Glagla (celui de dessous) : rayé bleu et blanc, un pompon, une petite étincelle.
func _bonnet_glagla(l: Vector3) -> void:
	_bonnet = Node3D.new()
	_bonnet.name = "Bonnet_de_Glagla"
	(rooms["nid"]["root"] as Node3D).add_child(_bonnet)
	_bonnet.global_transform = Transform3D(Basis(Vector3(0.4, 0.0, 1.0).normalized(), 0.32), W(l))
	var bleu: Material = kit.mat("laine_b253")
	var blanc: Material = kit.mat("laine_blanc253")
	for k in range(5):
		var cm := CylinderMesh.new()
		cm.bottom_radius = 0.19 - k * 0.03
		cm.top_radius = 0.19 - (k + 1) * 0.03
		cm.height = 0.075
		cm.radial_segments = 14
		cm.rings = 1
		var mi := MeshInstance3D.new()
		mi.mesh = cm
		mi.material_override = bleu if k % 2 == 0 else blanc
		mi.position = Vector3(0, 0.0375 + k * 0.075, 0)
		_bonnet.add_child(mi)
	var rv := CylinderMesh.new()
	rv.bottom_radius = 0.2
	rv.top_radius = 0.2
	rv.height = 0.06
	rv.radial_segments = 14
	var mr := MeshInstance3D.new()
	mr.mesh = rv
	mr.material_override = blanc
	mr.position = Vector3(0, 0.02, 0)
	_bonnet.add_child(mr)
	var sp := SphereMesh.new()
	sp.radius = 0.075
	sp.height = 0.15
	sp.radial_segments = 10
	sp.rings = 6
	var pm := MeshInstance3D.new()
	pm.mesh = sp
	pm.material_override = blanc
	pm.position = Vector3(0, 0.42, 0)
	_bonnet.add_child(pm)
	# l'étincelle (elle palpite : on le remarque sur le tas)
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 1, 1, 1))
	grad.set_color(1, Color(0.6, 0.85, 1.0, 0))
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(0.5, 0.0)
	var gm := StandardMaterial3D.new()
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	gm.albedo_texture = gt
	gm.albedo_color = Color(1, 1, 1, 0.7)
	var qm := QuadMesh.new()
	qm.size = Vector2(0.5, 0.5)
	_eclat = MeshInstance3D.new()
	_eclat.mesh = qm
	_eclat.material_override = gm
	_eclat.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_eclat.position = Vector3(0.05, 0.3, 0.12)
	_bonnet.add_child(_eclat)


## Le fond : le coffre des ancêtres, l'échelle qui remonte, l'escalier du deuxième étage (bouché).
func _b_fond() -> void:
	_in_room("fond")
	kit.room(X(Vector3.ZERO), -4.5, 4.5, 65.75, 75.5, 0.0, HAUT, "glace253", "", [["n", 0.0, C + 0.02, PORTE]], "", 0.8, 2.5)
	_sol(-4.5, 4.5, 65.75, 71.5)
	_sol(-4.5, -1.3, 71.5, 75.5)
	_sol(1.3, 4.5, 71.5, 75.5)
	_plafond(-5.3, 5.3, 65.75, 76.3)
	# l'escalier du deuxième étage : il descend… jusqu'au bouchon de glace
	kit.stair(W(Vector3(0.0, -2.6, 74.5)), W(Vector3(0.0, 0.0, 71.5)), 2.6, "glace253b")
	kit.solid(X(Vector3(0.0, -2.9, 75.0)), Vector3(2.6, 0.6, 1.0), "sol253", 2.0, 4)
	for s in [-1.0, 1.0]:
		kit.solid(X(Vector3(s * 1.7, -1.4, 73.5)), Vector3(0.8, 2.8, 4.0), "glace253b", 2.0, 1 | 2 | 16 | 32)
	# (V254 : au fond, l'escalier continue dans le noir, derrière le bouchon : deux jambages, un linteau)
	for s5 in [-1.0, 1.0]:
		kit.solid(X(Vector3(s5 * 1.55, -1.4, 75.9)), Vector3(1.1, 2.8, 0.8), "glace253b", 2.0, 32 | 1 | 2)
	kit.solid(X(Vector3(0.0, -0.1, 75.9)), Vector3(2.0, 0.2, 0.8), "glace253b", 2.0, 32 | 8)
	for s6 in [-1.0, 1.0]:
		kit.box(X(Vector3(s6 * 1.05, -1.4, 76.9)), Vector3(0.1, 2.8, 1.2), "glace253b", 1.0, 1 | 2)
	kit.box(X(Vector3(0.0, -1.4, 77.4)), Vector3(2.0, 2.8, 0.1), "noir253", 1.0, 32)
	kit.box(X(Vector3(0.0, -2.75, 76.9)), Vector3(2.0, 0.3, 1.2), "glace253b", 1.0, 4)
	kit.col_box(X(Vector3(0.0, -1.4, 76.6)), Vector3(2.0, 2.8, 0.3))
	# le bouchon : un gros dôme de glace, une grosse tête de Grelottin endormie gravée dedans (à part : il fond)
	_ovale(Vector3(0.0, -1.2, 75.5), Vector3(1.35, 0.75, 2.6), "bouchon253", 16, 7, true, Basis(Vector3.RIGHT, -PI * 0.5))
	for sx in [-1.0, 1.0]:
		for t in range(5):
			var a: float = PI * (0.15 + 0.7 * t / 4.0)
			var q: Vector3 = Vector3(sx * 0.42 + cos(a) * 0.18, -0.35 - sin(a) * 0.08, 74.84)
			kit.box(X(q), Vector3(0.08, 0.035, 0.02), "bouchon_face253", 1.0)
	for t2 in range(7):
		var a2: float = PI * (0.1 + 0.8 * t2 / 6.0)
		kit.box(X(Vector3(cos(a2) * 0.45, -1.05 - sin(a2) * 0.2, 74.8)), Vector3(0.1, 0.04, 0.02), "bouchon_face253", 1.0)
	_bouchon_corps = StaticBody3D.new()
	_bouchon_corps.name = "Bouchon_de_glace"
	var bcs := CollisionShape3D.new()
	var bbx := BoxShape3D.new()
	bbx.size = Vector3(2.6, 3.4, 0.7)
	bcs.shape = bbx
	_bouchon_corps.add_child(bcs)
	(rooms["fond"]["root"] as Node3D).add_child(_bouchon_corps)
	_bouchon_corps.global_position = W(Vector3(0.0, -1.2, 75.15))
	# le coffre des ancêtres
	chest("tresor", "fond", Vector3(3.0, 0.0, 69.6), -PI * 0.5,
		[["piece", PIECES], ["eclat_givre", 2], ["beignet_degel", 2]], "Le coffre des ancêtres : les Grelottins ne l'avaient pas trouvé.")
	# l'échelle des ancêtres, qui remonte dans un puits noir
	for sz in [-1.0, 1.0]:
		kit.box(X(Vector3(-4.32, HAUT * 0.5, 68.0 + sz * 0.3)), Vector3(0.07, HAUT, 0.07), "boissombre253", 1.0)
	for k in range(14):
		kit.box(X(Vector3(-4.32, 0.3 + k * 0.31, 68.0)), Vector3(0.05, 0.05, 0.62), "boissombre253", 1.0)
	kit.box(X(Vector3(-4.0, HAUT + 0.02, 68.0)), Vector3(1.0, 0.02, 1.2), "noir253", 1.0, 8)
	# des cristaux, de la neige, des glaçons
	_cristaux(Vector3(-4.4, 3.2, 72.5), Vector3(1.0, -0.2, 0.0), 0.8, 4, 2580)
	_cristaux(Vector3(4.3, 0.0, 74.8), Vector3(-0.3, 1.0, -0.3), 1.0, 5, 2581)
	_lumiere("fond", Vector3(-3.8, 2.6, 72.5), Color(0.45, 0.82, 1.0), 0.9, 8.0)
	_lumiere("fond", Vector3(0.0, -1.0, 73.8), Color(0.4, 0.75, 1.0), 0.8, 5.0)
	_lanterne("fond", Vector3(1.8, 0.0, 68.2), 0.9)
	_congere(Vector3(-3.8, 0.0, 66.8), 0.9, 0.4, 1.0)
	_congere(Vector3(3.9, 0.0, 74.8), 0.7, 0.3, 0.8)
	_glacons(Vector3(-1.2, HAUT, 75.2), Vector3(1.2, HAUT, 75.2), 7, 2582)
	_glacons(Vector3(4.3, HAUT, 66.5), Vector3(4.3, HAUT, 74.5), 8, 2583)


# =================================================================== invites, énigmes

func _register() -> void:
	var me = self
	ia("remonter", Vector3(0.0, 0.0, 0.5), 1.3, "E : remonter l'escalier des ancêtres", "Gâchette : remonter l'escalier des ancêtres",
		func(): me.remonter("Tu remontes l'escalier des ancêtres. En haut, la lumière d'Ysmara te pique les yeux."))
	ia("traits", Vector3(3.7, 0.0, 3.2), 1.4, "E : regarder les traits gravés", "Gâchette : regarder les traits gravés",
		func(): me._say("Des centaines de petits traits gravés dans la glace, par paquets de cinq : les blocs rangés par les ancêtres, un par jour. Tout en bas, plus petit : « Grêlon, premier bloc. »", 7.0))
	for n in ORDRE + ORDRE2:
		var sn: String = n
		var N: Dictionary = _niv[sn]
		# (tout contre le mur : celui qui pousse une caisse depuis la case de la cloche ne la sonne pas)
		ia("cloche_" + sn, _cloche(N) + Vector3(0.0, 0.0, 0.15), 0.36, "E : tirer la chaînette de la cloche (tout remettre en place)",
			"Gâchette : tirer la chaînette de la cloche (tout remettre en place)", func(): me.remettre(sn), func(): return me.room == sn and not me.resolu(sn))
		var bloc: bool = str(N["sorte"]) != "caisse"
		for i in range((N["blocs"] as Array).size()):
			var k: int = i
			var b: Dictionary = N["blocs"][k]
			b["ia"] = ia("bloc_%s_%d" % [sn, k], _centre(N, b["case"]), 1.8, "E : pousser le bloc de glace" if bloc else "E : pousser la caisse",
				"Gâchette : pousser le bloc de glace" if bloc else "Gâchette : pousser la caisse",
				func(): me._pousser_e(sn, k), func(): return me.room == sn and not me.resolu(sn))
	_aide = ia("aide", Vector3(0.0, 0.0, -50.0), 1.0, "E : appeler les Grelottins (tout remettre en place)", "Gâchette : appeler les Grelottins (tout remettre en place)",
		func(): me._appeler(), func(): return me._enferme)
	ia("bonnet", Vector3(-2.3, 0.0, 51.6), 1.9, "E : ramasser le bonnet rayé", "Gâchette : ramasser le bonnet rayé",
		func(): me.ramasser_bonnet(), func(): return not bool(me.state["bonnet"]) and me.gate_open("nid"))
	ia("bouchon", Vector3(0.0, -2.6, 74.3), 1.6, "E : écouter le bouchon de glace", "Gâchette : écouter le bouchon de glace",
		func(): me.ecouter_bouchon(), func(): return not bool(me.state["bouchon"]) and me._fonte_t < 0.0 and not me._a_braise())
	# V254 : une braise du Four du Dégel fait fondre le bouchon ; derrière, on descend au deuxième étage
	ia("bouchon_braise", Vector3(0.0, -2.6, 74.3), 1.6, "E : poser le pot de braise contre le bouchon", "Gâchette : poser le pot de braise contre le bouchon",
		func(): me.fondre_bouchon(), func(): return not bool(me.state["bouchon"]) and me._fonte_t < 0.0 and me._a_braise())
	ia("descendre2", Vector3(0.0, -2.6, 75.4), 1.6, "E : descendre au deuxième étage", "Gâchette : descendre au deuxième étage",
		func(): me.descendre2(), func(): return bool(me.state["bouchon"]))
	ia("remonter2", Vector3(X2, Y2, 0.5), 1.3, "E : remonter au premier étage", "Gâchette : remonter au premier étage",
		func(): me.remonter2())
	ia("passage", Vector3(X2 + 9.4, Y2, 52.0), 1.5, "E : remonter par le passage des Grelottins", "Gâchette : remonter par le passage des Grelottins",
		func(): me.remonter("Tu grimpes l'escalier des Grelottins, tout tordu, tout étroit. Il débouche… derrière la grille de la Glacière. Évidemment."),
		func(): return bool(me.state["boss"]))
	ia("echelle", Vector3(-3.7, 0.0, 68.0), 1.4, "E : remonter par l'échelle des ancêtres", "Gâchette : remonter par l'échelle des ancêtres",
		func(): me.remonter("Tu grimpes à l'échelle des ancêtres… et tu ressors derrière la grille de la Glacière."))


func _apply_state() -> void:
	super._apply_state()
	for n in ORDRE + ORDRE2:
		_placer_blocs(str(n))
	if _bonnet != null:
		_bonnet.visible = not bool(state["bonnet"])
	_appliquer_bouchon()
	_decor_chef()


## V254 : le bouchon fondu (ou pas).
func _appliquer_bouchon() -> void:
	var fondu: bool = bool(state["bouchon"])
	for mi in _bouchon_mi:
		if is_instance_valid(mi):
			(mi as MeshInstance3D).visible = not fondu
			(mi as MeshInstance3D).material_override = null
	if _bouchon_corps != null:
		_bouchon_corps.collision_layer = 0 if fondu else 1


## V254 : Gros-Grelot sur son trône : endormi (avant) ; après, assis dans la neige au pied du trône, qui boude.
func _decor_chef() -> void:
	var boude: bool = bool(state["boss"])
	if _chef_decor != null and is_instance_valid(_chef_decor) and _chef_decor_boude == boude:
		_chef_decor.visible = _chef == null
		return
	if _chef_decor != null and is_instance_valid(_chef_decor):
		_chef_decor.queue_free()
	_chef_decor = Modele.new()
	_chef_decor.name = "Gros_Grelot_decor"
	(rooms["trone"]["root"] as Node3D).add_child(_chef_decor)
	_chef_decor.construire(Color(0.78, 0.1, 0.12))
	_chef_decor.parer_chef()
	if boude:
		_chef_decor.bouder()
		_chef_decor.global_transform = Transform3D(Basis(Vector3.UP, PI * 0.85).scaled(Vector3.ONE * 2.2), W(Vector3(X2 + 1.6, Y2, 56.6)))
	else:
		_chef_decor.endormir()
		_chef_decor.global_transform = Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * 2.4), W(Vector3(X2, Y2 + 1.0, 59.75)))
	_chef_decor_boude = boude
	_chef_decor.visible = _chef == null


## Les caisses à leur place : sur les flocons si l'énigme est résolue, là où on les a laissées (sauvé), ou
## au départ.
func _placer_blocs(n: String) -> void:
	var N: Dictionary = _niv[n]
	var bl: Array = N["blocs"]
	if bl.is_empty():
		return
	var cells: Array = []
	if resolu(n):
		cells = (N["cibles"] as Array).duplicate()
	else:
		var sv: Variant = (state["blocs"] as Dictionary).get(n, [])
		if sv is Array and (sv as Array).size() == bl.size():
			for e in sv:
				if e is Array and (e as Array).size() == 2:
					var c := Vector2i(int(e[0]), int(e[1]))
					if _dedans(N, c) and not (N["murs"] as Dictionary).has(c) and not cells.has(c):
						cells.append(c)
		if cells.size() != bl.size():
			cells = (N["depart"] as Array).duplicate()
	for i in range(bl.size()):
		var b: Dictionary = bl[i]
		b["case"] = cells[i]
		var to: Vector3 = W(_centre(N, cells[i]))
		(b["noeud"] as Node3D).global_position = to
		if not (b["ia"] as Dictionary).is_empty():
			b["ia"]["pos"] = to
	N["anim"] = 0.0
	_rafraichir(n)


func _sauver(n: String) -> void:
	var out: Array = []
	for b in _niv[n]["blocs"]:
		out.append([(b["case"] as Vector2i).x, (b["case"] as Vector2i).y])
	state["blocs"][n] = out


## Les flocons allumés, les caisses givrées, quand une caisse est sur un flocon.
func _rafraichir(n: String) -> void:
	var N: Dictionary = _niv[n]
	var cib: Array = N["cibles"]
	for t in range(cib.size()):
		var on: bool = _bloc_en(N, cib[t]) >= 0
		var d: Array = N["decals"]
		if t < d.size():
			(d[t] as MeshInstance3D).material_override = _mat_cible_ok if on else _mat_cible
	for b in N["blocs"]:
		(b["mi"] as MeshInstance3D).material_overlay = _mat_givre_ok if cib.has(b["case"]) else null


## E (la gâchette) devant une caisse : on la pousse, droit devant soi.
func _pousser_e(n: String, i: int) -> void:
	var N: Dictionary = _niv[n]
	var b: Dictionary = N["blocs"][i]
	var d: Vector3 = _centre(N, b["case"]) - L(_feet())
	var dir := Vector2i.ZERO
	if absf(d.x) > absf(d.z):
		if absf(d.z) > 0.6:
			_say("Mets-toi bien en face pour pousser.", 3.0)
			return
		dir = Vector2i(int(signf(d.x)), 0)
	else:
		if absf(d.x) > 0.6:
			_say("Mets-toi bien en face pour pousser.", 3.0)
			return
		dir = Vector2i(0, -int(signf(d.z)))
	pousser(n, i, dir)


## Pousse la caisse i d'une case dans le sens d (colonnes, rangées). Faux si ça coince.
func pousser(n: String, i: int, d: Vector2i, instant: bool = false) -> bool:
	if not _niv.has(n) or resolu(n):
		return false
	var N: Dictionary = _niv[n]
	if float(N["anim"]) > 0.0 and not instant:
		return false
	var b: Dictionary = N["blocs"][i]
	var glisse: bool = str(N["sorte"]) == "glisse"
	var de0: Vector2i = b["case"]
	var de: Vector2i = de0 + d
	# V254 : sur la glace polie, il glisse jusqu'à ce qu'il bute, ou qu'il entre dans un tas de neige
	if glisse:
		de = _glisse_fin(N, de0, d)
		if de == de0:
			_buter(n, b)
			return false
	elif _bloque(N, de):
		_buter(n, b)
		return false
	b["case"] = de
	pousses += 1
	state["pousses"] = int(state.get("pousses", 0)) + 1
	_sauver(n)
	var nd: Node3D = b["noeud"]
	var to: Vector3 = W(_centre(N, de))
	(b["ia"] as Dictionary)["pos"] = to
	var lourd: bool = str(N["sorte"]) == "bloc"
	if instant:
		nd.global_position = to
		_apres(n)
		return true
	var me = self
	if glisse:
		var cases_n: int = absi(de.x - de0.x) + absi(de.y - de0.y)
		var dur2: float = 0.12 + 0.11 * float(cases_n)
		N["anim"] = dur2
		var tw2 := create_tween()
		tw2.tween_property(nd, "global_position", to, dur2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		var neige: bool = (N["neiges"] as Array).has(de)
		tw2.tween_callback(func(): me._sfx("grelottin_pouf" if neige else "touche_pierre", to + Vector3.UP * 0.4))
		tw2.tween_callback(func(): me._apres(n))
		_sfx("bloc_glisse", nd.global_position + Vector3.UP * 0.5)
		return true
	var dur: float = 0.5 if lourd else 0.32
	N["anim"] = dur
	var tw := create_tween()
	tw.tween_property(nd, "global_position", to, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func(): me._apres(n))
	_sfx("bloc_pousse" if lourd else "caisse_pousse", to + Vector3.UP * 0.5)
	return true


func _buter(n: String, b: Dictionary) -> void:
	if _bute_t > 0.0:
		return
	_bute_t = 0.8
	_sfx("touche_pierre" if str(_niv[n]["sorte"]) != "caisse" else "touche_bois", (b["noeud"] as Node3D).global_position + Vector3.UP * 0.5)
	_once("bute_" + n, "Ça coince : il y a quelque chose derrière. Une caisse ne pousse pas une autre caisse.", 4.0)


func _apres(n: String) -> void:
	var N: Dictionary = _niv[n]
	N["anim"] = 0.0
	_rafraichir(n)
	if _sur_cible(N) == (N["cibles"] as Array).size():
		state["resolu"][n] = true
		(state["blocs"] as Dictionary).erase(n)
		var sortie: Vector3 = W(_centre(N, N["sortie"]))
		_sfx("cristal_eveil", sortie + Vector3.UP * 1.5)
		open_gate(n, str(RESOLU[n]))
		if main.has_method("jingle"):
			main.jingle("decouverte")
		return
	for b in N["blocs"]:
		if _coincee(N, b["case"]):
			_moquerie(n)
			break


## La chaînette de la cloche : les Grelottins remettent tout en place (ils adorent ça).
func remettre(n: String, texte: String = "Tu tires la chaînette. Une clochette tinte… et des petites mains blanches sortent de partout. En trois secondes, tout est remis en place. Quelqu'un glousse.") -> void:
	if not _niv.has(n) or resolu(n):
		return
	var N: Dictionary = _niv[n]
	if float(N["anim"]) > 0.0:
		return
	# (personne sous une caisse qui revient : on est poussé à l'entrée de la salle)
	var pl: Vector3 = L(_feet())
	for c in N["depart"]:
		var q: Vector3 = _centre(N, c)
		if Vector2(pl.x - q.x, pl.z - q.z).length() < 1.1:
			main.place_player_v35(W(rooms[n]["cp"]), rooms[n]["face"])
			break
	var avant: Array = []
	for b in N["blocs"]:
		avant.append((b["noeud"] as Node3D).global_position)
	(state["blocs"] as Dictionary).erase(n)
	_placer_blocs(n)
	_sfx("clochette", W(_cloche(N) + Vector3(0, 2.4, 0)))
	var cb: Node = main.get("combat_v28")
	if cb != null and cb.has_method("puff"):
		for p in avant:
			cb.puff((p as Vector3) + Vector3.UP * 0.5, Color(0.92, 0.96, 1.0))
		for b2 in N["blocs"]:
			cb.puff((b2["noeud"] as Node3D).global_position + Vector3.UP * 0.5, Color(0.92, 0.96, 1.0))
	_enferme = false
	if texte != "":
		_say(texte, 6.0)


func _appeler() -> void:
	remettre(room, "Tu appelles. Des Grelottins accourent en gloussant, poussent tout dans tous les sens… et tout est remis en place. Ils adorent ça.")


## Une caisse coincée dans un coin : un Grelottin sort de la niche de la sortie et se moque.
func _moquerie(n: String) -> void:
	state["rires"] = int(state.get("rires", 0)) + 1
	if _rieur == null:
		_rieur = Modele.new()
		_rieur.name = "Grelottin_moqueur"
		add_child(_rieur)
		_rieur.construire(Color(1.0, 0.5, 0.1))
	var N: Dictionary = _niv[n]
	_rieur_pos = W(_centre(N, N["sortie"]) + Vector3(0.0, 0.0, -0.44))
	_rieur.visible = true
	_rieur_t = 0.0
	_sfx("grelottin_rire", _rieur_pos + Vector3.UP * 0.4)
	if _said.has("moquerie"):
		_say("« Hi-hi ! Coincée ! » (La chaînette de la cloche, près de l'entrée, remet tout en place.)", 5.0)
	else:
		_said["moquerie"] = true
		_say("« Hi-hi-hi ! » Un Grelottin se moque de toi : une caisse coincée dans un coin n'en sortira plus. Une caisse, ça se pousse, ça ne se tire jamais. La chaînette de la cloche, près de l'entrée, remet tout en place.", 9.0)


func ramasser_bonnet() -> void:
	if bool(state["bonnet"]):
		return
	state["bonnet"] = true
	var inv: Node = _inv()
	if inv.add("bonnet_glagla", 1) <= 0:
		inv.spawn_pickup("glaciere1_bonnet", "bonnet_glagla", 1, _bonnet.global_position + Vector3(1.0, 0.2, 0.0))
	_bonnet.visible = false
	_sfx("ramasse", _bonnet.global_position)
	_say("Un bonnet rayé bleu et blanc, avec un G brodé dedans. Le troisième bonnet de Glagla ! Celui de dessous. Il va être content.", 7.0)


func ecouter_bouchon() -> void:
	_sfx("ronflement_geant", W(Vector3(0.0, -1.2, 75.3)))
	_say("Tu colles ton oreille contre le bouchon de glace. Ça ronfle. Un ronflement énorme, qui fait trembler les glaçons. Le chef des Grelottins ? Pour descendre au deuxième étage, il faudra faire fondre ce bouchon. Grêlon saura peut-être comment.", 9.0)


# =================================================================== V254 : le deuxième étage

func _a_braise() -> bool:
	var inv: Node = main.get("inventory_v28") if main != null else null
	return inv != null and int(inv.count("braise_degel")) > 0


## Le pot de braise du Four du Dégel, posé contre le bouchon : la glace fume, ruisselle, s'effondre (trois
## secondes) ; derrière, l'escalier continue.
func fondre_bouchon() -> void:
	if bool(state["bouchon"]) or _fonte_t >= 0.0 or not _a_braise():
		return
	_inv().remove("braise_degel", 1)
	_fonte_t = 0.0
	for mi in _bouchon_mi:
		if is_instance_valid(mi):
			var m0: Material = kit.mat("bouchon253") if str((mi as Node).name).contains("bouchon253") else kit.mat("bouchon_face253")
			var m: StandardMaterial3D = (m0 as StandardMaterial3D).duplicate()
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			(mi as MeshInstance3D).material_override = m
	_sfx("vapeur", W(Vector3(0.0, -1.2, 74.8)))
	_say("Tu poses le pot de braise contre le bouchon et tu recules. La glace fume, siffle, ruisselle… la grosse tête gravée fond en grimaçant. Derrière, l'escalier continue dans le noir.", 8.0)


func _tick_fonte(delta: float) -> void:
	if _fonte_t < 0.0:
		return
	_fonte_t += delta
	var f: float = clampf(_fonte_t / 3.0, 0.0, 1.0)
	for mi in _bouchon_mi:
		if is_instance_valid(mi) and (mi as MeshInstance3D).material_override is StandardMaterial3D:
			var m: StandardMaterial3D = (mi as MeshInstance3D).material_override
			m.albedo_color.a = 1.0 - f
			m.emission_energy_multiplier = 0.2 + 1.6 * sin(f * PI)
	var cb: Node = main.get("combat_v28")
	if cb != null and fmod(_fonte_t, 0.35) < delta:
		cb.puff(W(Vector3(randf_range(-1.0, 1.0), randf_range(-2.4, 0.6), 74.7)), Color(0.9, 0.93, 0.97))
	if fmod(_fonte_t, 1.1) < delta:
		_sfx("glace_craque", W(Vector3(0.0, -1.0, 74.9)))
	if f >= 1.0:
		_fonte_t = -1.0
		state["bouchon"] = true
		_appliquer_bouchon()
		_sfx("gros_plouf", W(Vector3(0.0, -2.4, 75.0)))


func descendre2() -> void:
	if not bool(state["bouchon"]) or main.donjon_v35.get("_busy") == true:
		return
	_reset_fight()
	await main.donjon_v35._travel(W(Vector3(X2, Y2 + 0.1, 2.4)), Vector3(0, 0, 1))
	if not bool(state["visite2"]):
		state["visite2"] = true
		_say("Tu descends, descends… l'escalier tourne sur lui-même. En bas, le deuxième étage : ici, le sol n'est plus de givre mais de glace polie, lisse comme un miroir. Au plafond, une cascade s'est figée en tombant.", 9.0)
	else:
		_say("Le deuxième étage de la Glacière.", 4.0)


func remonter2() -> void:
	if main.donjon_v35.get("_busy") == true:
		return
	_reset_fight()
	await main.donjon_v35._travel(W(Vector3(0.0, -2.45, 74.9)), Vector3(0, 0, -1))
	_say("Tu remontes au premier étage, au pied de l'escalier du bouchon.", 4.0)


## Dans la salle du trône : Gros-Grelot se réveille, saute de son trône.
func _reveiller_chef() -> void:
	_reveil_t = -1.0
	if bool(state["boss"]) or fight or room != "trone":
		return
	var me = self
	_appels = 0
	_chef = _start_boss("grelot_chef", Vector3(X2, Y2, 56.4), "Gros-Grelot, le chef des Grelottins", func(): me._chef_vaincu())
	if _chef != null:
		_chef.set("arene", Rect2(Vector2(O.x + X2 - 7.0, O.z + 45.6), Vector2(14.0, 11.9)))
		_chef.set("facing", Vector3(0, 0, -1))
	if _chef_decor != null and is_instance_valid(_chef_decor):
		_chef_decor.visible = false
	# (son conseil, après qu'il a parlé)
	var mo: Node = main.get("monstres_v36")
	if mo != null and _chef != null and mo.has_method("alert"):
		var ch: Node3D = _chef
		get_tree().create_timer(7.5).timeout.connect(func(): if is_instance_valid(ch) and str(ch.get("state")) != "mort": mo.alert(ch))
	_sfx("grelot", W(Vector3(X2, Y2 + 2.0, 57.0)))
	_say("« QUI… VIENT… DANS MON TRÔNE ? » Gros-Grelot ouvre un œil, puis l'autre, et saute de son trône dans un grand « POUF ». Son grelot d'or tinte. Les Grelottins gloussent tout autour.", 7.0)


## À deux tiers, puis à un tiers de ses forces : il sonne son grelot, deux Grelottins sortent des tas de neige.
func _tick_chef(_delta: float) -> void:
	if not fight or _boss == null or not is_instance_valid(_boss) or str(_boss.get("state")) == "mort":
		return
	var f: float = float(_boss.get("hp")) / float((_boss.get("spec") as Dictionary)["pv"])
	if (_appels == 0 and f <= 0.67) or (_appels == 1 and f <= 0.34):
		_appels += 1
		_sfx("grelot", (_boss as Node3D).global_position + Vector3.UP * 1.5)
		var cb: Node = main.get("combat_v28")
		for k in range(2):
			var q: Vector3 = TAS_RENFORTS[(k + _appels * 2) % TAS_RENFORTS.size()]
			var m: Node3D = spawn_in("trone", "grelottin", q + Vector3(0.0, 0.0, -1.1 if q.z > 52.0 else 1.1), true)
			if cb != null and m != null:
				cb.puff(m.global_position + Vector3.UP * 0.4, Color(0.95, 0.97, 1.0))
		_say("« DRING DRING ! » Gros-Grelot secoue son grelot : deux Grelottins jaillissent des tas de neige !", 5.0)


func _chef_vaincu() -> void:
	state["boss"] = true
	open_gate("passage")
	var me = self
	get_tree().create_timer(3.0).timeout.connect(func(): me._chef_parle())


func _chef_parle() -> void:
	_reward("couronne_grelot", TITRE2, PIECES2, W(Vector3(X2, Y2 + 0.5, 55.0)))
	_say("Gros-Grelot boude, assis dans la neige. Puis il marmonne : « Bon. BON. On rend tout. Les bonnets, les blocs de Grêlon, les cuillères… Mais on garde le rire. Le rire, c'est à nous. » Il te tend sa couronne de cuillères tordues. (Un cœur de plus, et un titre : « Ami des Grelottins ».) Derrière le trône, la herse du passage des Grelottins s'est levée.", 12.0)


func remonter(texte: String) -> void:
	if main.donjon_v35.get("_busy") == true:
		return
	await leave(texte)


func _finir() -> void:
	state["fini"] = true
	var j: Node = main.get("journal_v56")
	if j != null and not (j.titres as Array).has(TITRE):
		j.titres.append(TITRE)
	if main.has_method("jingle"):
		main.jingle("victoire")
	var me = self
	get_tree().create_timer(6.5).timeout.connect(func(): me._say("Le premier étage de la Glacière est propre : les caisses rangées, les blocs à leur place, les Grelottins qui boudent. Grêlon va en pleurer de joie (des petits glaçons). Un titre : « Dégeleur de la Glacière ».", 9.0))


# =================================================================== entrer, chaque image

func _on_enter(first: bool) -> void:
	if first:
		_say("Tu descends l'escalier des ancêtres. En bas, il fait un froid bleu, un froid propre, qui sent la glace taillée. Devant, une porte basse… et partout, des petits rires qui s'arrêtent dès que tu tends l'oreille.", 9.0)
	else:
		_say("La Glacière. L'escalier des ancêtres remonte derrière toi.", 4.0)


func _enter_room(_old: String, r: String) -> void:
	match r:
		"sardines":
			if not resolu(r):
				_once(r, "Des caisses de sardines, poussées n'importe comment par les Grelottins. Sur le sol, deux flocons gravés dans le givre : leurs places. Pousse-les dessus (en marchant contre une caisse, ou E). Une caisse, ça se pousse… ça ne se tire jamais.", 10.0)
		"couloir":
			if not gate_open(r):
				_once(r, "Un couloir de glace. Dans le noir, des yeux s'allument, deux par deux… et ça glousse. Ils sont trois !", 6.0)
		"glaces":
			if not resolu(r):
				_once(r, "La salle des piliers : trois caisses, trois flocons, des piliers de glace partout. Réfléchis avant de pousser : une caisse dans un coin, elle y reste.", 8.0)
		"nid":
			if not gate_open(r):
				_once(r, "Le nid des Grelottins ! Un tas de bonnets volés, d'écharpes, de moufles… et leurs nouveaux propriétaires n'ont pas l'air contents de te voir.", 7.0)
		"grande":
			if not resolu(r):
				_once(r, "La salle des blocs : les blocs de glace de Grêlon, carrés comme des dés. Quatre blocs, quatre flocons. Ils sont lourds : appuie bien.", 8.0)
		"fond":
			if not fini():
				_once(r, "Le fond du premier étage. Un coffre, une échelle qui remonte… et un escalier qui descend, bouché par un énorme bouchon de glace. Derrière, quelque chose ronfle.", 8.0)
		"lac":
			if not resolu(r):
				_once(r, "Le Lac Gelé : de la glace polie d'un mur à l'autre, et deux blocs. Ici, un bloc qu'on pousse GLISSE, jusqu'à ce qu'il bute… ou qu'il entre dans un tas de neige. Les flocons sont sur la neige.", 10.0)
		"e2_galerie":
			if not gate_open(r):
				_once(r, "Une galerie de glace polie. Quatre Grelottins y font des glissades… et s'arrêtent net en te voyant.", 6.0)
		"miroirs":
			if not resolu(r):
				_once(r, "La Salle des Miroirs : trois blocs, trois flocons, des piliers. Chaque bloc file jusqu'à ce qu'il bute : pense à ce qui l'arrêtera avant de pousser.", 9.0)
		"trone":
			if not bool(state["boss"]) and not fight and _reveil_t < 0.0:
				_say("La salle du trône. Tout au fond, sur un trône de blocs volés, un Grelottin grand comme une armoire dort, une couronne de cuillères sur la tête. Il ronfle. Son grelot d'or se soulève à chaque ronflement.", 7.0)
				_sfx("ronflement_geant", W(Vector3(X2, Y2 + 2.0, 59.0)))
				_reveil_t = 0.0


func _tick(delta: float, p: Vector3, r: String) -> void:
	_horloge += delta
	_bute_t = maxf(_bute_t - delta, 0.0)
	_tick_pousse(delta, r)
	_tick_rieur(delta, p)
	_tick_aide(delta, r)
	if _eclat != null and _bonnet != null and _bonnet.visible:
		_eclat.scale = Vector3.ONE * (0.75 + 0.35 * absf(sin(_horloge * 2.2)))
	_tick_fonte(delta)
	if _reveil_t >= 0.0:
		_reveil_t += delta
		if _reveil_t > 7.0 or (r == "trone" and _reveil_t > 3.5):
			_reveiller_chef()
	_tick_chef(delta)
	for fr in ["couloir", "nid", "e2_galerie"]:
		if not gate_open(fr) and room_spawned(fr) and (_room_monsters.get(fr, []) as Array).size() > 0 and room_alive(fr) == 0:
			if fr == "couloir":
				open_gate(fr, "Pouf, pouf, pouf ! Trois Grelottins assis qui boudent, les moufles croisées. La herse de glace s'enfonce dans le sol.")
			elif fr == "e2_galerie":
				open_gate(fr, "Quatre « pouf », quatre boudeurs assis sur la glace. La herse s'enfonce.")
			else:
				open_gate(fr, "Le nid est calme : quatre boudeurs, les moufles croisées. La herse s'enfonce… et sur le tas de bonnets, un bonnet rayé bleu et blanc brille un peu plus que les autres.")
	if not fini() and bool((state["coffres"] as Dictionary).get("tresor", false)):
		_finir()


## On marche contre une caisse (bien en face) : au bout d'un moment, elle glisse d'une case.
func _tick_pousse(delta: float, r: String) -> void:
	var cle: String = ""
	var ib: int = -1
	var sens := Vector2i.ZERO
	if _niv.has(r) and not resolu(r) and float(_niv[r]["anim"]) <= 0.0:
		var body: CharacterBody3D = main.vr_body if main.xr_active else main.pc_body
		if body != null:
			for k in range(body.get_slide_collision_count()):
				var kc: KinematicCollision3D = body.get_slide_collision(k)
				var co: Object = kc.get_collider()
				if co == null or not (co is Node) or not (co as Node).has_meta("bloc253"):
					continue
				var m: Array = (co as Node).get_meta("bloc253")
				if str(m[0]) != r:
					continue
				var nrm: Vector3 = kc.get_normal()
				var d := Vector2i.ZERO
				if absf(nrm.x) > 0.75:
					d = Vector2i(-int(signf(nrm.x)), 0)
				elif absf(nrm.z) > 0.75:
					d = Vector2i(0, int(signf(nrm.z)))
				else:
					continue
				var N: Dictionary = _niv[r]
				var cc: Vector3 = _centre(N, N["blocs"][int(m[1])]["case"])
				var lp: Vector3 = L(body.global_position)
				var lat: float = absf(lp.z - cc.z) if d.x != 0 else absf(lp.x - cc.x)
				if lat > 0.5:
					continue
				ib = int(m[1])
				sens = d
				cle = "%s/%d/%d,%d" % [r, ib, d.x, d.y]
				break
	if cle != "" and cle == _contact_cle:
		_contact_t += delta
		_contact_oubli = 0.0
		var seuil: float = COUP_BLOC if str(_niv[r]["sorte"]) != "caisse" else COUP_CAISSE
		if _contact_t >= seuil:
			_contact_t = -0.15
			pousser(r, ib, sens)
	elif cle != "":
		_contact_cle = cle
		_contact_t = delta
		_contact_oubli = 0.0
	else:
		_contact_oubli += delta
		if _contact_oubli > 0.15:
			_contact_cle = ""
			_contact_t = 0.0


## Coincé entre les caisses (on ne peut plus rejoindre l'entrée) : on peut appeler les Grelottins.
func _tick_aide(delta: float, r: String) -> void:
	_enferme_t -= delta
	if _enferme_t <= 0.0:
		_enferme_t = 0.3
		_enferme = _niv.has(r) and not resolu(r) and float(_niv[r]["anim"]) <= 0.0 and est_enferme(r)
	if _enferme:
		_aide["pos"] = _feet()


func est_enferme(n: String) -> bool:
	var N: Dictionary = _niv[n]
	var dep: Vector2i = _case_de(N, L(_feet()))
	var entree: Vector2i = N["entree"]
	if not _dedans(N, dep) or dep == entree or (N["murs"] as Dictionary).has(dep) or _bloc_en(N, dep) >= 0:
		return false
	var vu: Dictionary = {dep: true}
	var file: Array = [dep]
	while not file.is_empty():
		var c: Vector2i = file.pop_back()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nb: Vector2i = c + d
			if nb == entree:
				return false
			if vu.has(nb) or _bloque(N, nb):
				continue
			vu[nb] = true
			file.append(nb)
	return true


func _tick_rieur(delta: float, p: Vector3) -> void:
	if _rieur == null or _rieur_t < 0.0:
		return
	_rieur_t += delta
	var s: float = clampf(_rieur_t / 0.25, 0.0, 1.0)
	if _rieur_t > 3.3:
		s = clampf(1.0 - (_rieur_t - 3.3) / 0.3, 0.0, 1.0)
	if _rieur_t > 3.6:
		_rieur.visible = false
		_rieur_t = -1.0
		return
	var vers: Vector3 = p - _rieur_pos
	_rieur.global_transform = Transform3D(Basis(Vector3.UP, atan2(vers.x, vers.z)).scaled(Vector3.ONE * maxf(s, 0.01)), _rieur_pos)
	var rebond: float = absf(sin(_rieur_t * 9.0))
	_rieur.corps.position.y = rebond * 0.08
	_rieur.corps.rotation.z = sin(_rieur_t * 5.0) * 0.18
	_rieur.corps.scale = Vector3(1.0 + 0.07 * (1.0 - rebond), 1.0 - 0.07 * (1.0 - rebond), 1.0 + 0.07 * (1.0 - rebond))


func _fall_text(_r: String) -> String:
	return "Tu glisses sur la glace… et tu te retrouves, un peu étourdi, à l'entrée de la salle."


func _faint_text() -> String:
	return "Un Grelottin t'a recouvert d'une couverture. Une couverture volée, mais quand même."


func _on_reset() -> void:
	# (V254 : Gros-Grelot, s'il n'est pas vaincu, retourne dormir sur son trône)
	if _chef != null and is_instance_valid(_chef):
		var mo: Node = main.get("monstres_v36")
		if mo != null:
			mo.monsters.erase(_chef)
		_chef.queue_free()
	_chef = null
	_reveil_t = -1.0
	_appels = 0
	if built:
		_decor_chef()
	_contact_cle = ""
	_contact_t = 0.0
	_enferme = false
	if _rieur != null:
		_rieur.visible = false
	_rieur_t = -1.0
