extends Node3D
## V247 : prendre, porter, poser, lancer (et casser) les petits objets, dans tout le jeu.
## Premier pas du chantier « les interactions avec les objets » (demandé par l'auteur : « pouvoir prendre,
## casser ou brûler des choses, ouvrir les placards, s'asseoir, déplacer une échelle, un peu tout ce qu'on
## peut faire dans la vraie vie »). Les mêmes gestes qu'au château d'Ombrelac (ext_chateau/mains_ombrelac) :
##  - PC : E prend l'objet devant soi (il passe dans la main droite du héros, l'arme se range le temps
##    qu'on le tient) ; E tapé : on le pose devant soi ; E tenu puis relâché : on le lance, d'autant plus
##    loin qu'on a tenu longtemps.
##  - Casque : la main droite près de l'objet, la poignée serrée : on le prend (on peut le tourner, il suit
##    la main) ; la poignée relâchée : il tombe, ou il part avec l'élan de la main. La gâchette devant un
##    objet le met aussi dans la main. La roue des armes ne s'ouvre pas tant qu'on tient quelque chose.
##  - Ce qu'on lâche tombe, rebondit, s'arrête sur ce qui est dessous : le sol, une table, un autre objet
##    (on empile). Ce qui est fragile (vaisselle, verre, pots de terre) se brise s'il touche trop vite.
##  - Les habitants réagissent : un objet lancé qui les frôle, de la vaisselle cassée chez eux (la
##    popularité de l'île baisse un peu ; à la troisième casse, on est mis dehors), un objet emporté.
##  - Tout revient en place à l'aube. D'ici là, ce qu'on a déplacé reste où on l'a laissé, même après avoir
##    quitté la maison ou le jeu (state["lieux"]).
## Qui donne les objets :
##  - les maisons et les boutiques : maisons_pieces_v81.prise (la vaisselle des tables, les pots des
##    étagères, les livres en pile, les bougies, les pots de fleurs, les bocaux et le pain de la cuisine)
##    et maisons_deco_v86 (le panier, le seau, les bottes, les bûches, les casseroles, les assiettes au
##    mur…) : la géométrie de l'objet part dans un nœud à lui ; ouvrir_piece() les inscrit ici ;
##  - dehors : dehors() (l'île de départ : autour du feu de camp, sur les caisses du village, à la teuf).

const Pop120 = preload("res://scripts/popularite_v120.gd")

const G: float = 9.8
const PORTEE: float = 1.25                # m : à combien on prend un objet (à plat)
const PORTEE_MAIN: float = 0.22           # m : au casque, la main à moins de ça du milieu de l'objet
const LANCER_MIN: float = 0.3             # s : E tenu moins longtemps : on pose ; plus : on lance
const LANCER_MAX: float = 1.2             # s : au-delà, l'élan n'augmente plus
const BRISE: float = 5.0                  # m/s : un objet fragile qui touche plus vite se brise
const CASSES_DEHORS: int = 3              # à la troisième casse chez quelqu'un, il nous met dehors

## Les sortes d'objets : le nom (avec son article), « un », la matière, fragile, lourd (on le lance moins
## loin), rebond (0 à 1)
const SORTES := {
	"assiette": {"nom": "l'assiette", "un": "une assiette", "matiere": "ceramique", "fragile": true},
	"verre": {"nom": "le verre", "un": "un verre", "matiere": "verre", "fragile": true},
	"plat": {"nom": "le plat", "un": "un plat", "matiere": "ceramique", "fragile": true, "lourd": true},
	"pot": {"nom": "le pot", "un": "un pot", "matiere": "ceramique", "fragile": true},
	"bocal": {"nom": "le bocal", "un": "un bocal", "matiere": "verre", "fragile": true},
	"flacon": {"nom": "le flacon", "un": "un flacon", "matiere": "verre", "fragile": true},
	"bibelot": {"nom": "le bibelot", "un": "un bibelot", "matiere": "metal"},
	"livre": {"nom": "le livre", "un": "un livre", "matiere": "papier"},
	"liasse": {"nom": "la liasse de papiers", "un": "une liasse de papiers", "matiere": "papier"},
	"rouleau": {"nom": "le rouleau", "un": "un rouleau", "matiere": "papier"},
	"bougie": {"nom": "la bougie", "un": "une bougie", "matiere": "cire"},
	"pot_fleurs": {"nom": "le pot de fleurs", "un": "un pot de fleurs", "matiere": "terre", "fragile": true, "lourd": true},
	"pain": {"nom": "le pain", "un": "un pain", "matiere": "fruit"},
	"casserole": {"nom": "la casserole", "un": "une casserole", "matiere": "metal"},
	"panier": {"nom": "le panier", "un": "un panier", "matiere": "osier", "lourd": true, "anse": true},
	"seau": {"nom": "le seau", "un": "un seau", "matiere": "metal", "lourd": true, "anse": true},
	"bottes": {"nom": "la paire de bottes", "un": "une paire de bottes", "matiere": "cuir"},
	"buche": {"nom": "la bûche", "un": "une bûche", "matiere": "bois", "lourd": true},
	"chope": {"nom": "la chope", "un": "une chope", "matiere": "bois"},
	"gobelet": {"nom": "le gobelet", "un": "un gobelet", "matiere": "bois"},
	"bouteille": {"nom": "la bouteille", "un": "une bouteille", "matiere": "verre", "fragile": true},
	"noix_coco": {"nom": "la noix de coco", "un": "une noix de coco", "matiere": "bois", "rebond": 0.35},
	"ballon": {"nom": "le ballon", "un": "un ballon", "matiere": "ballon", "rebond": 0.72},
	"coquillage": {"nom": "le coquillage", "un": "un coquillage", "matiere": "ceramique"},
	"pomme": {"nom": "la pomme", "un": "une pomme", "matiere": "fruit"},
	"poelon": {"nom": "le poêlon", "un": "un poêlon", "matiere": "metal"},
}
## Les matières : le bruit du choc, celui de la casse, la couleur des éclats
const MATIERES := {
	"ceramique": {"choc": "soucoupe_pose", "casse": "jarre_casse", "eclats": Color(0.93, 0.91, 0.86)},
	"verre": {"choc": "soucoupe_pose", "casse": "brise_glace", "eclats": Color(0.82, 0.93, 0.96)},
	"terre": {"choc": "touche_pierre", "casse": "jarre_casse", "eclats": Color(0.72, 0.42, 0.28)},
	"bois": {"choc": "touche_bois"},
	"metal": {"choc": "armure_bloque", "db": -10.0},
	"papier": {"choc": "ramasse"},
	"osier": {"choc": "ramasse_bois"},
	"cuir": {"choc": "ramasse"},
	"cire": {"choc": "ramasse"},
	"fruit": {"choc": "ramasse"},
	"ballon": {"choc": "pop", "db": -8.0},
}
## Ce qu'on dit quand le joueur casse quelque chose sous nos yeux, quand un objet nous frôle, quand il
## part avec nos affaires
const DIT_CASSE := ["Hé ! Ma vaisselle !", "Oh non… C'était à ma grand-mère !", "Mais enfin ! Fais attention !", "Tu vas tout me casser !",
	"Ça va pas, non ? C'est fragile !"]
const DIT_FROLE := ["Hé ! On ne lance pas les affaires des gens !", "Aïe ! Ça va pas, non ?", "Attention, voyons !", "Ouh là ! J'ai senti le vent passer.",
	"Tu vises quoi, au juste ?"]
const DIT_EMPORTE := ["Hé ! C'est à moi, ça !", "Où tu vas avec ça ? Rapporte-le-moi !", "Eh bien, ne te gêne pas…"]

var main: Node
var liste: Array = []                     # les objets vivants : {id, lieu, k, sorte, noeud, maison, etat, v, w, t, r, h}
var tenu: Dictionary = {}                 # l'objet dans la main (ou {})
var courant: Dictionary = {}              # l'objet devant soi (celui que E prendrait)
var state: Dictionary = {}                # sauvegardé : {jour, lieux: {lieu: {k: [x, y, z, lacet] | "c" | "p"}}, comptes}
var piece_lieu: String = ""               # la maison où l'on est (son identifiant), "" dehors
var piece_R = null                        # sa pièce (maisons_pieces_v81)
var protestes: int = 0                    # (pour les tests) les habitants qui ont protesté
var _ia: Dictionary = {}                  # l'invite « E : prendre… » (une seule, elle suit l'objet courant)
var _inscrit: bool = false
var _arme: String = ""                    # l'arme rangée le temps de tenir l'objet
var _charge: float = -1.0                 # E tenu depuis… (PC ; -1 : pas d'élan)
var _dit_elan: bool = false
var _main_hist: Array = []                # casque : les dernières positions de la main [t, pos]
var _poignee: bool = false
var _rng := RandomNumberGenerator.new()
var _t: float = 0.0
var _t_casse_dehors: float = -999.0
var _mats: Dictionary = {}


func setup(main_node: Node) -> void:
	main = main_node
	_rng.seed = 247
	state = _frais()
	var me = self
	_ia = {"id": "prises_v247", "pos": Vector3(0, -9999, 0), "radius": 1.0, "text": "", "vr": "",
		"call": func(): me.agir(), "when": func(): return not me.courant.is_empty() or me.tient()}


func _frais() -> Dictionary:
	return {"jour": -1, "lieux": {}, "comptes": {}}


# =================================================================== les repères du jeu

func _xr() -> bool:
	return main != null and main.get("xr_active") == true


func _hero() -> Node:
	return main.get("hero_v28") if main != null else null


func _joueur() -> Vector3:
	return main._player_pos_v27() if main != null and main.has_method("_player_pos_v27") else Vector3.ZERO


func _regard() -> Vector3:
	var f := Vector3.FORWARD
	if _xr() and main.get("xr_camera") != null:
		f = -(main.xr_camera.global_basis.z as Vector3)
	else:
		var h: Node = _hero()
		if h != null and h.get("facing") != null:
			f = h.facing
	f.y = 0.0
	return f.normalized() if f.length() > 0.01 else Vector3.FORWARD


func _sac() -> Node:
	return main.get("inventory_v28") if main != null else null


func _dire(txt: String) -> void:
	if main != null and main.has_method("_show_message_v28"):
		main._show_message_v28(txt)


func _sfx(nom_son: String, at: Variant = null, db: float = 0.0) -> void:
	if main != null and main.has_method("sfx"):
		main.sfx(nom_son, at, db)


func _maisons() -> Node:
	return main.get("maisons_v81") if main != null else null


func _jour() -> int:
	var tps: Variant = main.get("temps_v56") if main != null else null
	return int(tps.day_count) if tps != null else 0


func _heure() -> float:
	var tps: Variant = main.get("temps_v56") if main != null else null
	return float(tps.hour) if tps != null else 12.0


func _jouable() -> bool:
	if main == null or main.get("game_started") != true:
		return false
	for nom_n in ["game_menu", "inventory_v28", "dialogue_v31"]:
		var n: Variant = main.get(nom_n)
		if n != null and n.get("opened") == true:
			return false
	var j: Variant = main.get("jeux_v147")
	if j != null and j.get("assis") != null and str(j.get("assis")) != "":
		return false
	var d: Variant = main.get("donjon_v35")
	if d != null and d.get("_busy") == true:
		return false
	var bt: Variant = main.get("boat_v29")
	if bt != null and bt.get("driving") == true:
		return false
	return true


## Ce qui arrête un objet : le décor et les habitants (calque 1), sans le joueur
func _exclus() -> Array:
	var ex: Array = []
	for nom_c in ["vr_body", "pc_body"]:
		var b: Variant = main.get(nom_c) if main != null else null
		if b is CollisionObject3D:
			ex.append((b as CollisionObject3D).get_rid())
	var h: Node = _hero()
	if h != null and h.get("body") is CollisionObject3D:
		ex.append((h.body as CollisionObject3D).get_rid())
	return ex


func _rayon(a: Vector3, b: Vector3) -> Dictionary:
	if not is_inside_tree():
		return {}
	var q := PhysicsRayQueryParameters3D.create(a, b, 1, _exclus())
	return get_world_3d().direct_space_state.intersect_ray(q)


## Le château d'Ombrelac a ses propres objets (ext_chateau/mains_ombrelac) : en tient-on un ?
func _chateau_tient() -> bool:
	var om: Variant = main.get("ombrelac_ext") if main != null else null
	if om == null or om.get("mains") == null:
		return false
	var m: Variant = om.get("mains")
	return m is Object and (m as Object).has_method("tient") and bool((m as Object).call("tient"))


func nom(o: Dictionary) -> String:
	return str((SORTES.get(str(o["sorte"]), {}) as Dictionary).get("nom", "l'objet"))


func _sorte(o: Dictionary) -> Dictionary:
	return SORTES.get(str(o["sorte"]), {})


func _matiere(o: Dictionary) -> Dictionary:
	return MATIERES.get(str(_sorte(o).get("matiere", "bois")), {})


# =================================================================== les objets

func _nouvel(lieu: String, k: String, sorte: String, noeud: Node3D, r: float, h: float) -> Dictionary:
	var o: Dictionary = {"id": lieu + ":" + k, "lieu": lieu, "k": k, "sorte": sorte, "noeud": noeud, "maison": noeud.global_transform,
		"etat": "pose", "v": Vector3.ZERO, "w": Vector3.ZERO, "t": 0.0, "r": maxf(r, 0.02), "h": maxf(h, 0.01), "frole": {}}
	liste.append(o)
	return o


func _lieu_st(lieu: String) -> Dictionary:
	if not (state.get("lieux") is Dictionary):
		state["lieux"] = {}
	var l: Dictionary = state["lieux"]
	if not (l.get(lieu) is Dictionary):
		l[lieu] = {}
	return l[lieu]


## Ce qui est noté pour ce lieu, sans rien créer
func _lu(lieu: String) -> Dictionary:
	var l: Variant = state.get("lieux")
	if l is Dictionary and (l as Dictionary).get(lieu) is Dictionary:
		return (l as Dictionary)[lieu]
	return {}


## L'objet est de nouveau à sa place : plus rien à noter pour lui
func _oublier(o: Dictionary) -> void:
	var lieu: String = str(o["lieu"])
	var l: Variant = state.get("lieux")
	if not (l is Dictionary) or not ((l as Dictionary).get(lieu) is Dictionary):
		return
	var d: Dictionary = (l as Dictionary)[lieu]
	d.erase(str(o["k"]))
	if d.is_empty():
		(l as Dictionary).erase(lieu)


func _compte(cle: String, de: int = 1) -> int:
	if not (state.get("comptes") is Dictionary):
		state["comptes"] = {}
	var c: Dictionary = state["comptes"]
	c[cle] = int(c.get(cle, 0)) + de
	return int(c[cle])


## L'état noté d'un objet (où on l'a laissé, cassé, perdu) s'applique à l'objet qui vient d'être construit
func _appliquer(o: Dictionary, origine: Transform3D) -> void:
	var s: Variant = _lu(str(o["lieu"])).get(str(o["k"]))
	var n: Node3D = o["noeud"]
	if s is Array and (s as Array).size() >= 4:
		var a: Array = s
		n.global_transform = Transform3D(Basis(Vector3.UP, float(a[3])), origine * Vector3(float(a[0]), float(a[1]), float(a[2])))
		o.erase("a_poser")
	elif s is String:
		n.visible = false
		o["etat"] = "casse" if str(s) == "c" else "perdu"
		o.erase("a_poser")


## Une maison vient d'être construite (maisons_v81._build) : ses objets (R.prises) entrent dans la liste
func ouvrir_piece(R, lieu: String) -> void:
	fermer_piece()
	_verifier_jour()
	piece_lieu = lieu
	piece_R = R
	var prises: Array = R.get("prises") if R != null and R.get("prises") is Array else []
	for i in range(prises.size()):
		var e: Dictionary = prises[i]
		var n: Variant = e.get("noeud")
		if not (n is Node3D) or not is_instance_valid(n):
			continue
		var o: Dictionary = _nouvel(lieu, str(i), str(e["sorte"]), n, float(e["r"]), float(e["h"]))
		_appliquer(o, R.xf0)


## V248 : une pièce de plus dans la même maison (la cave sous le tapis, la pièce secrète derrière la
## bibliothèque) : ses objets se prennent aussi. Ils sont notés avec ceux de la maison (leur clé commence par
## le préfixe), par rapport à la même origine.
func ajouter_piece(P, prefixe: String) -> void:
	if piece_lieu == "" or piece_R == null or P == null or not (P.get("prises") is Array):
		return
	var prises: Array = P.get("prises")
	for i in range(prises.size()):
		var e: Dictionary = prises[i]
		var n: Variant = e.get("noeud")
		if not (n is Node3D) or not is_instance_valid(n):
			continue
		var o: Dictionary = _nouvel(piece_lieu, prefixe + str(i), str(e["sorte"]), n, float(e["r"]), float(e["h"]))
		_appliquer(o, piece_R.xf0)


## On quitte la maison (maisons_v81._teardown) : ses objets partent avec elle. Celui qu'on tient sort
## avec nous (il reviendra à l'aube).
func fermer_piece() -> void:
	if piece_lieu == "":
		return
	var reste: Array = []
	for o in liste:
		if str(o["lieu"]) != piece_lieu:
			reste.append(o)
			continue
		if is_same(o, tenu):
			_lieu_st(piece_lieu)[str(o["k"])] = "p"
			o["lieu"] = "monde"
			o["id"] = "monde:" + str(o["id"])
			reste.append(o)
			_emporte(o)
			continue
		var n: Variant = o.get("noeud")
		if n is Node3D and is_instance_valid(n) and (n as Node3D).get_parent() == self:
			(n as Node3D).queue_free()
	liste = reste
	piece_lieu = ""
	piece_R = null
	courant = {}


## Un objet de dehors (l'île de départ…) : fabriqué ici, posé à « pos » (il se cale sur ce qui est dessous
## la première fois qu'on s'en approche)
func dehors(k: String, sorte: String, pos: Vector3, lacet: float = 0.0, couleur: Color = Color(0, 0, 0, 0)) -> Dictionary:
	var f: Array = _fabriquer(sorte, couleur)
	var n: Node3D = f[0]
	n.name = "Prise_" + k
	add_child(n)
	n.global_transform = Transform3D(Basis(Vector3.UP, lacet), pos)
	var o: Dictionary = _nouvel("dehors", k, sorte, n, float(f[1]), float(f[2]))
	o["a_poser"] = true
	_appliquer(o, Transform3D.IDENTITY)
	return o


## L'île de départ : de quoi essayer dès les premiers pas. Autour du feu de camp du village (des bûches,
## un poêlon, deux chopes, un seau), sur les caisses derrière les maisons (des pots de fleurs, des pommes,
## un livre), à la teuf de la plage (les gobelets, une bouteille de jus et une noix de coco sur la table
## basse du coin des palettes, un ballon de plage, des coquillages).
const DEPART := [
	["feu_buche_1", "buche", 1.9, 4.9, 0.4], ["feu_buche_2", "buche", 2.15, 4.35, 1.3], ["feu_buche_3", "buche", -1.9, 5.2, 2.2],
	["feu_poelon", "poelon", -1.6, 3.2, 0.8], ["feu_chope_1", "chope", 1.5, 2.9, 0.0], ["feu_chope_2", "chope", 1.75, 3.1, 1.0],
	["feu_seau", "seau", -2.3, 4.4, 0.0],
	["caisse_pot_1", "pot_fleurs", 15.0, 12.2, 0.0], ["caisse_pomme_1", "pomme", 15.62, 12.12, 0.0], ["caisse_pomme_2", "pomme", 15.55, 12.3, 0.0],
	["caisse_livre", "livre", -15.1, 14.8, 0.5], ["caisse_pot_2", "pot_fleurs", -14.48, 14.8, 0.0],
	["teuf_gobelet_1", "gobelet", -11.9, 51.4, 0.0], ["teuf_gobelet_2", "gobelet", -11.5, 51.7, 0.0], ["teuf_gobelet_3", "gobelet", -11.3, 51.35, 0.0],
	["teuf_bouteille", "bouteille", -11.65, 51.55, 0.0], ["teuf_coco", "noix_coco", -11.15, 51.62, 0.0],
	["teuf_ballon", "ballon", -13.0, 49.4, 0.0], ["plage_coquillage_1", "coquillage", -9.5, 54.0, 0.6], ["plage_coquillage_2", "coquillage", -14.2, 47.4, 2.0],
]
const DEPART_COULEURS := {"teuf_gobelet_1": Color(0.86, 0.2, 0.16), "teuf_gobelet_2": Color(0.16, 0.4, 0.8), "teuf_gobelet_3": Color(0.96, 0.78, 0.16),
	"caisse_pot_2": Color(0.98, 0.8, 0.25), "caisse_pomme_2": Color(0.55, 0.72, 0.2), "caisse_livre": Color(0.16, 0.3, 0.5)}


func ile_depart() -> void:
	if main == null or not main.has_method("_height_at"):
		return
	for e in DEPART:
		var x: float = float(e[2])
		var z: float = float(e[3])
		var y: float = float(main._height_at(x, z))
		dehors(str(e[0]), str(e[1]), Vector3(x, y + 0.75, z), float(e[4]), DEPART_COULEURS.get(str(e[0]), Color(0, 0, 0, 0)))


func par_id(id: String) -> Dictionary:
	for o in liste:
		if str(o["id"]) == id:
			return o
	return {}


func de_lieu(lieu: String) -> Array:
	var out: Array = []
	for o in liste:
		if str(o["lieu"]) == lieu:
			out.append(o)
	return out


# =================================================================== fabriquer (les objets de dehors)

func _mat(cle: String, c: Color, rough: float = 0.7, metal: float = 0.0) -> StandardMaterial3D:
	var id: String = "%s_%s" % [cle, c.to_html()]
	if _mats.has(id):
		return _mats[id]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	if c.a < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mats[id] = m
	return m


## Une matière avec sa texture (plaquée dans le repère de l'objet : elle ne glisse pas quand on le déplace)
func _tmat(cle: String, tex: String, normale: String, teinte: Color, echelle: float, rough: float, metal: float = 0.0) -> StandardMaterial3D:
	var id: String = "t_%s_%s" % [cle, teinte.to_html()]
	if _mats.has(id):
		return _mats[id]
	var m := StandardMaterial3D.new()
	var chemin: String = "res://assets/textures/" + tex
	if ResourceLoader.exists(chemin):
		m.albedo_texture = load(chemin)
	m.albedo_color = teinte
	if normale != "" and ResourceLoader.exists("res://assets/textures/" + normale):
		m.normal_enabled = true
		m.normal_texture = load("res://assets/textures/" + normale)
		m.normal_scale = 0.8
	m.uv1_triplanar = true
	m.uv1_triplanar_sharpness = 4.0
	m.uv1_scale = Vector3.ONE * echelle
	m.roughness = rough
	m.metallic = metal
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mats[id] = m
	return m


func _forme(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scl
	mi.visibility_range_end = 90.0
	parent.add_child(mi)
	return mi


func _cyl(r_haut: float, r_bas: float, h: float, seg: int = 12, haut: bool = true) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = r_haut
	c.bottom_radius = r_bas
	c.height = h
	c.radial_segments = seg
	c.rings = 1
	c.cap_top = haut
	return c


func _boule(r: float, seg: int = 14) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = seg
	s.rings = int(seg / 2.0)
	return s


func _boite(s: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = s
	return b


## Renvoie [nœud (posé sur son origine), rayon, hauteur]
func _fabriquer(sorte: String, couleur: Color) -> Array:
	var n := Node3D.new()
	var teinte: bool = couleur.a > 0.01
	match sorte:
		"buche":
			var bois := _tmat("ecorce", "azur/ecorce_pin.png", "azur/ecorce_pin_n.png", Color(0.82, 0.74, 0.66), 3.0, 0.95)
			_forme(n, _cyl(0.075, 0.08, 0.42, 11, false), bois, Vector3(0, 0.08, 0), Vector3(0, 0, 90))
			# les deux bouts sciés : le bois clair, ses cernes
			var coupe := _tmat("coupe", "doors/wood_plain.png", "", Color(0.95, 0.82, 0.6), 5.0, 0.85)
			_forme(n, _cyl(0.072, 0.076, 0.424, 11), coupe, Vector3(0, 0.08, 0), Vector3(0, 0, 90))
			_forme(n, _cyl(0.02, 0.025, 0.07, 6), bois, Vector3(0.06, 0.15, 0.02), Vector3(0, 0, 30))
			return [n, 0.2, 0.16]
		"poelon":
			var fer := _tmat("fonte", "cliquetis/fonte.png", "cliquetis/fonte_n.png", Color(0.42, 0.42, 0.45), 4.0, 0.5, 0.45)
			_forme(n, _cyl(0.13, 0.11, 0.05, 16, false), fer, Vector3(0, 0.025, 0))
			_forme(n, _cyl(0.11, 0.11, 0.008, 16), fer, Vector3(0, 0.004, 0))
			_forme(n, _boite(Vector3(0.2, 0.018, 0.03)), fer, Vector3(0.22, 0.04, 0))
			return [n, 0.14, 0.05]
		"chope":
			var bc := _tmat("chope", "doors/wood_plain.png", "", Color(0.8, 0.6, 0.4), 5.0, 0.8)
			_forme(n, _cyl(0.045, 0.05, 0.12, 12, false), bc, Vector3(0, 0.06, 0))
			_forme(n, _cyl(0.05, 0.05, 0.008, 12), bc, Vector3(0, 0.004, 0))
			for y in [0.025, 0.1]:
				_forme(n, _cyl(0.052, 0.052, 0.012, 12, false), _mat("cercle", Color(0.2, 0.2, 0.22), 0.5, 0.7), Vector3(0, y, 0))
			_forme(n, _boite(Vector3(0.012, 0.07, 0.03)), bc, Vector3(0.062, 0.06, 0))
			return [n, 0.055, 0.12]
		"seau":
			var zinc := _tmat("zinc", "beau161/zinc_galva.png", "beau161/zinc_galva_n.png", Color(0.95, 0.96, 0.98), 3.0, 0.45, 0.4)
			_forme(n, _cyl(0.14, 0.11, 0.26, 14, false), zinc, Vector3(0, 0.13, 0))
			_forme(n, _cyl(0.11, 0.11, 0.008, 14), zinc, Vector3(0, 0.004, 0))
			_forme(n, _cyl(0.132, 0.126, 0.004, 14), _mat("eau_seau", Color(0.2, 0.42, 0.55), 0.08), Vector3(0, 0.2, 0))
			# le bord roulé, et l'anse rabattue dessus (un demi-cercle de fil de fer)
			_forme(n, _cyl(0.145, 0.145, 0.012, 14, false), zinc, Vector3(0, 0.256, 0))
			for k0 in range(7):
				var a0: float = PI * (k0 + 0.5) / 7.0
				_forme(n, _boite(Vector3(0.07, 0.007, 0.007)), _mat("fil_fer", Color(0.3, 0.3, 0.32), 0.5, 0.5), Vector3(cos(a0) * 0.15, 0.266, sin(a0) * 0.15), Vector3(0, 90.0 - rad_to_deg(a0), 0))
			return [n, 0.15, 0.26]
		"pot_fleurs":
			var tc := _tmat("terre_cuite", "beau161/terre_cuite.png", "beau161/terre_cuite_n.png", Color(1.0, 0.95, 0.9), 3.0, 0.9)
			_forme(n, _cyl(0.11, 0.075, 0.17, 12, false), tc, Vector3(0, 0.085, 0))
			_forme(n, _cyl(0.075, 0.075, 0.008, 12), tc, Vector3(0, 0.004, 0))
			_forme(n, _cyl(0.114, 0.114, 0.022, 12, false), tc, Vector3(0, 0.162, 0))
			_forme(n, _cyl(0.103, 0.103, 0.006, 12), _mat("terreau", Color(0.2, 0.14, 0.1), 1.0), Vector3(0, 0.155, 0))
			var fleur: Color = couleur if teinte else Color(0.92, 0.3, 0.42)
			for k in range(5):
				var a: float = TAU * k / 5.0
				_forme(n, _boite(Vector3(0.012, 0.16, 0.012)), _mat("tige", Color(0.25, 0.5, 0.2), 0.9), Vector3(cos(a) * 0.04, 0.23, sin(a) * 0.04), Vector3(sin(a) * 14.0, 0, -cos(a) * 14.0))
				_forme(n, _boule(0.028, 10), _mat("fleur", fleur, 0.8), Vector3(cos(a) * 0.06, 0.32, sin(a) * 0.06), Vector3.ZERO, Vector3(1, 0.6, 1))
				_forme(n, _boule(0.011, 6), _mat("coeur_fleur", Color(0.98, 0.85, 0.3), 0.7), Vector3(cos(a) * 0.06, 0.336, sin(a) * 0.06))
				_forme(n, _boite(Vector3(0.05, 0.004, 0.022)), _mat("feuille", Color(0.22, 0.48, 0.2), 0.85), Vector3(cos(a) * 0.075, 0.22, sin(a) * 0.075), Vector3(0, -rad_to_deg(a), 25.0))
			return [n, 0.12, 0.34]
		"pomme":
			_forme(n, _boule(0.04, 18), _mat("pomme", couleur if teinte else Color(0.75, 0.1, 0.08), 0.28), Vector3(0, 0.038, 0), Vector3.ZERO, Vector3(1, 0.92, 1))
			_forme(n, _cyl(0.003, 0.004, 0.025, 5), _mat("queue", Color(0.3, 0.2, 0.1), 0.9), Vector3(0, 0.082, 0))
			_forme(n, _boule(0.014, 8), _mat("feuille", Color(0.22, 0.48, 0.2), 0.85), Vector3(0.014, 0.09, 0), Vector3(0, 0, -30), Vector3(1.4, 0.2, 0.7))
			return [n, 0.045, 0.08]
		"livre":
			var cuir := _tmat("couverture", "neo156/cuir.png", "neo156/cuir_n.png", couleur if teinte else Color(0.62, 0.2, 0.16), 6.0, 0.75)
			# les deux plats, le dos, la tranche des pages, un filet doré
			_forme(n, _boite(Vector3(0.17, 0.005, 0.24)), cuir, Vector3(0, 0.0025, 0))
			_forme(n, _boite(Vector3(0.17, 0.005, 0.24)), cuir, Vector3(0, 0.0325, 0))
			_forme(n, _boite(Vector3(0.006, 0.035, 0.24)), cuir, Vector3(-0.082, 0.0175, 0))
			_forme(n, _boite(Vector3(0.158, 0.025, 0.23)), _mat("pages", Color(0.94, 0.9, 0.8), 0.95), Vector3(0.004, 0.0175, 0))
			_forme(n, _boite(Vector3(0.11, 0.0012, 0.012)), _mat("dorure", Color(0.95, 0.76, 0.3), 0.35, 0.8), Vector3(0.0, 0.0355, 0.06))
			return [n, 0.14, 0.035]
		"gobelet":
			var gb := _mat("gobelet", couleur if teinte else Color(0.86, 0.2, 0.16), 0.4)
			_forme(n, _cyl(0.04, 0.028, 0.11, 16, false), gb, Vector3(0, 0.055, 0))
			_forme(n, _cyl(0.028, 0.028, 0.006, 16), gb, Vector3(0, 0.003, 0))
			_forme(n, _cyl(0.0375, 0.027, 0.105, 16, false), _mat("gobelet_dedans", Color(0.96, 0.96, 0.94), 0.5), Vector3(0, 0.057, 0))
			_forme(n, _cyl(0.042, 0.042, 0.006, 16, false), gb, Vector3(0, 0.109, 0))
			return [n, 0.045, 0.11]
		"bouteille":
			var vb := _mat("verre_bouteille", couleur if teinte else Color(0.2, 0.5, 0.26, 0.82), 0.08)
			_forme(n, _cyl(0.036, 0.038, 0.17, 12), vb, Vector3(0, 0.085, 0))
			_forme(n, _cyl(0.013, 0.034, 0.06, 10, false), vb, Vector3(0, 0.2, 0))
			_forme(n, _cyl(0.013, 0.013, 0.05, 10), vb, Vector3(0, 0.255, 0))
			_forme(n, _cyl(0.0385, 0.0385, 0.07, 12, false), _mat("etiquette", Color(0.95, 0.9, 0.7), 0.9), Vector3(0, 0.09, 0))
			return [n, 0.045, 0.28]
		"noix_coco":
			_forme(n, _boule(0.085, 16), _tmat("coco", "azur/ecorce_pin.png", "azur/ecorce_pin_n.png", Color(0.62, 0.44, 0.3), 9.0, 0.95), Vector3(0, 0.08, 0), Vector3.ZERO, Vector3(1, 0.95, 1.08))
			for k2 in range(3):
				var a2: float = TAU * k2 / 3.0
				_forme(n, _boule(0.012, 6), _mat("coco_oeil", Color(0.16, 0.1, 0.06), 0.9), Vector3(cos(a2) * 0.03, 0.15, sin(a2) * 0.03 + 0.03))
			return [n, 0.09, 0.16]
		"ballon":
			_forme(n, _boule(0.17, 18), _mat("ballon", couleur if teinte else Color(0.95, 0.25, 0.2), 0.35), Vector3(0, 0.17, 0))
			# les quartiers : une bande blanche, une bande jaune
			_forme(n, _cyl(0.172, 0.172, 0.07, 18, false), _mat("ballon_blanc", Color(0.97, 0.97, 0.95), 0.35), Vector3(0, 0.17, 0), Vector3(90, 0, 0))
			_forme(n, _cyl(0.172, 0.172, 0.07, 18, false), _mat("ballon_jaune", Color(1.0, 0.82, 0.2), 0.35), Vector3(0, 0.17, 0), Vector3(0, 0, 90))
			return [n, 0.17, 0.34]
		"coquillage":
			var nacre := _mat("coquille", couleur if teinte else Color(0.96, 0.86, 0.78), 0.3)
			_forme(n, _boule(0.05, 10), nacre, Vector3(0, 0.018, 0), Vector3.ZERO, Vector3(1.0, 0.38, 0.85))
			for k3 in range(5):
				_forme(n, _boite(Vector3(0.004, 0.006, 0.07)), _mat("strie", Color(0.8, 0.62, 0.52), 0.5), Vector3(-0.03 + k3 * 0.015, 0.034, 0.0), Vector3(0, (k3 - 2) * 11.0, 0))
			return [n, 0.05, 0.04]
		_:
			_forme(n, _boite(Vector3(0.12, 0.12, 0.12)), _mat("objet", Color(0.6, 0.45, 0.3), 0.8), Vector3(0, 0.06, 0))
			return [n, 0.08, 0.12]


# =================================================================== prendre

func tient() -> bool:
	return not tenu.is_empty()


## Prendre un objet posé (E, la gâchette, la poignée au casque) : il passe dans la main droite
func prendre(o: Dictionary, vr_main: bool = false) -> bool:
	if not tenu.is_empty() or o.is_empty() or str(o["etat"]) != "pose":
		return false
	# (le château a ses propres objets : un seul objet à la fois dans la main)
	if _chateau_tient():
		return false
	var sac: Node = _sac()
	_arme = ""
	if sac != null and str(sac.get("equipped")) != "" and sac.has_method("equip_item"):
		_arme = str(sac.equipped)
		sac.equip_item("")
	o["etat"] = "main"
	o.erase("a_poser")
	tenu = o
	courant = {}
	_charge = -1.0
	_reveiller_dessus(o)
	_accrocher(o, vr_main or _xr())
	_sfx("ramasse", (o["noeud"] as Node3D).global_position)
	if _compte("pris") == 1:
		_dire(("Tu prends %s. Relâche la poignée pour poser ; un geste du bras pour lancer." if _xr() else
			"Tu prends %s. Tape E pour poser devant toi ; tiens E puis lâche pour lancer.") % nom(o))
	return true


## Ce qui était posé sur l'objet qu'on prend (un livre sur la pile, un verre sur une assiette) tombe
func _reveiller_dessus(o: Dictionary) -> void:
	var n: Node3D = o["noeud"]
	var p: Vector3 = n.global_position
	for a in liste:
		if is_same(a, o) or str(a["etat"]) != "pose":
			continue
		var q: Vector3 = (a["noeud"] as Node3D).global_position
		if q.y > p.y + 0.005 and q.y < p.y + float(o["h"]) + 0.06 and Vector2(q.x - p.x, q.z - p.z).length() < maxf(float(o["r"]), float(a["r"])):
			a["etat"] = "vol"
			a["v"] = Vector3.ZERO
			a["w"] = Vector3.ZERO
			a["t"] = 0.0


## La main qui tient l'objet : la main droite du héros (PC), la manette droite (casque)
func _accrocher(o: Dictionary, vr: bool) -> void:
	var n: Node3D = o["noeud"]
	var parent: Node3D = null
	var local := Transform3D.IDENTITY
	var h: float = float(o["h"])
	if vr and main != null and main.get("right_hand") is Node3D:
		parent = main.right_hand
		# (repère « grip » : -Z dans le poing) l'objet dans la paume, debout
		local = Transform3D(Basis.IDENTITY, Vector3(0.0, -0.02 - minf(h, 0.3) * 0.5, -0.07))
	else:
		var hero: Node = _hero()
		var skel: Variant = hero.get("skel") if hero != null else null
		if skel is Skeleton3D and (skel as Skeleton3D).find_bone("RightHand") >= 0:
			var att := BoneAttachment3D.new()
			att.name = "Objet_main_v247"
			att.bone_name = "RightHand"
			(skel as Skeleton3D).add_child(att)
			var hold := Node3D.new()
			# (repère de l'os : y vers les doigts, x vers la paume ; le squelette est en centimètres) : le
			# creux de la main. L'objet y reste droit (_tenir_droit), le bras se plie pour le porter devant soi.
			hold.position = Vector3(3.0, 7.0, 0.0)
			hold.scale = Vector3.ONE * 100.0
			att.add_child(hold)
			parent = hold
			o["porte"] = true
			_porter(skel as Skeleton3D, true)
	if parent == null:
		# (sans corps : devant le joueur, à hauteur de main)
		parent = self
		local = Transform3D(Basis.IDENTITY, _joueur() + _regard() * 0.4 + Vector3(0, 0.9, 0))
	n.reparent(parent, false)
	n.transform = local
	o["accroche"] = parent
	_tenir_droit()


## L'objet porté par le héros reste droit dans sa main (un seau pend sous la main, par son anse)
func _tenir_droit() -> void:
	if tenu.is_empty() or not bool(tenu.get("porte", false)):
		return
	var hold: Variant = tenu.get("accroche")
	var hero: Node = _hero()
	if not (hold is Node3D) or not is_instance_valid(hold) or hero == null or not (hero.get("skel") is Skeleton3D):
		return
	var n: Node3D = tenu["noeud"]
	var av: Vector3 = (hero.skel as Skeleton3D).global_basis.z
	av.y = 0.0
	av = av.normalized() if av.length() > 1e-6 else _regard()
	var h: float = float(tenu["h"])
	var p: Vector3 = (hold as Node3D).global_position
	if bool(_sorte(tenu).get("anse", false)):
		p += av * 0.02 + Vector3(0, -h - 0.01, 0)
	else:
		p += av * (0.02 + minf(float(tenu["r"]), 0.16) * 0.5) + Vector3(0, -minf(h, 0.24) * 0.5, 0)
	n.global_transform = Transform3D(Basis(Vector3.UP, atan2(av.x, av.z)), p)


## Le bras droit du héros se plie pour porter (ou se détend) : un modificateur posé sur son squelette
func _porter(skel: Skeleton3D, oui: bool) -> void:
	var m: Variant = skel.get_node_or_null("Porter_v247")
	if m == null:
		if not oui:
			return
		var neuf := Porter.new()
		neuf.name = "Porter_v247"
		skel.add_child(neuf)
		neuf.regler(skel)
		m = neuf
	(m as Porter).cible = 1.0 if oui else 0.0


## Le bras qui porte : le coude plié, l'avant-bras à l'horizontale devant soi, par-dessus l'animation
class Porter extends SkeletonModifier3D:
	const BRAS := Vector3(-26.0, 0.0, 5.0)        # (repère du personnage au repos : X vers sa gauche, Z vers l'avant)
	const AVANT := Vector3(-66.0, 0.0, 0.0)
	var cible: float = 0.0
	var poids: float = 0.0
	var b_bras: int = -1
	var b_avant: int = -1
	var q_bras := Quaternion.IDENTITY
	var q_avant := Quaternion.IDENTITY

	func regler(sk: Skeleton3D) -> void:
		b_bras = sk.find_bone("RightArm")
		b_avant = sk.find_bone("RightForeArm")
		if b_bras >= 0:
			q_bras = _locale(sk, b_bras, BRAS)
		if b_avant >= 0:
			q_avant = _locale(sk, b_avant, AVANT)

	## (comme hero_v28._local_rotation) la rotation donnée dans le repère du personnage, autour de l'articulation
	func _locale(sk: Skeleton3D, bone: int, rot_deg: Vector3) -> Quaternion:
		var rest: Quaternion = sk.get_bone_rest(bone).basis.orthonormalized().get_rotation_quaternion()
		var parent: int = sk.get_bone_parent(bone)
		var gp := Quaternion.IDENTITY
		if parent >= 0:
			gp = sk.get_bone_global_rest(parent).basis.orthonormalized().get_rotation_quaternion()
		var r := Quaternion.from_euler(rot_deg * (PI / 180.0))
		return (gp.inverse() * r * gp * rest).normalized()

	func _process_modification_with_delta(delta: float) -> void:
		poids = move_toward(poids, cible, delta * 6.0)
		var sk: Skeleton3D = get_skeleton()
		if sk == null or poids <= 0.001 or b_bras < 0 or b_avant < 0:
			return
		sk.set_bone_pose_rotation(b_bras, sk.get_bone_pose_rotation(b_bras).normalized().slerp(q_bras, poids).normalized())
		sk.set_bone_pose_rotation(b_avant, sk.get_bone_pose_rotation(b_avant).normalized().slerp(q_avant, poids).normalized())


func _decrocher(o: Dictionary) -> Transform3D:
	var n: Node3D = o["noeud"]
	var gt: Transform3D = n.global_transform
	var att: Variant = o.get("accroche")
	n.reparent(self, false)
	n.global_transform = Transform3D(gt.basis.orthonormalized(), gt.origin)
	if att is Node and is_instance_valid(att) and att != self and att != (main.get("right_hand") if main != null else null):
		var haut: Node = (att as Node).get_parent()
		if haut is BoneAttachment3D:
			if haut.get_parent() is Skeleton3D:
				_porter(haut.get_parent() as Skeleton3D, false)
			haut.queue_free()
	o.erase("accroche")
	o.erase("porte")
	return n.global_transform


func _rendre_arme() -> void:
	var sac: Node = _sac()
	if _arme != "" and sac != null and sac.has_method("equip_item") and str(sac.get("equipped")) == "":
		sac.equip_item(_arme)
	_arme = ""


# =================================================================== poser, lancer

## Le point devant soi d'où part l'objet (pas dans un mur)
func _depart() -> Vector3:
	var p: Vector3 = _joueur()
	var f: Vector3 = _regard()
	var poitrine: Vector3 = p + Vector3(0, 1.05, 0)
	var loin: Vector3 = poitrine + f * 0.6
	var r: Dictionary = _rayon(poitrine, loin + f * 0.15)
	if not r.is_empty():
		loin = (r["position"] as Vector3) - f * 0.18
	return loin


## Poser l'objet tenu devant soi : il descend sur ce qui est dessous (la table, le sol)
func poser() -> void:
	if tenu.is_empty():
		return
	var o: Dictionary = tenu
	var gt: Transform3D = _decrocher(o)
	var dep: Vector3 = _depart() if not _xr() else gt.origin
	var lacet: float = atan2(_regard().x, _regard().z)
	(o["noeud"] as Node3D).global_transform = Transform3D(Basis(Vector3.UP, lacet), dep)
	o["doux"] = true
	_lacher(o, Vector3.ZERO, Vector3.ZERO)


## Lancer l'objet tenu : force de 0 à 1 (PC : le temps qu'on a tenu E)
func lancer(force: float) -> void:
	if tenu.is_empty():
		return
	var o: Dictionary = tenu
	_decrocher(o)
	var f: Vector3 = _regard()
	var dep: Vector3 = _depart()
	(o["noeud"] as Node3D).global_position = dep
	var k: float = 0.72 if bool(_sorte(o).get("lourd", false)) else 1.0
	var u: float = clampf(force, 0.0, 1.0)
	var v: Vector3 = (f * lerpf(3.5, 10.0, u) + Vector3(0, lerpf(2.0, 3.6, u), 0)) * k
	_sfx("lancer", dep)
	_compte("lances")
	_lacher(o, v, Vector3(_rng.randf_range(-9, 9), _rng.randf_range(-6, 6), _rng.randf_range(-9, 9)))


## Casque : la main s'ouvre ; l'objet part avec la vitesse de la main
func lacher_vr(v: Vector3) -> void:
	if tenu.is_empty():
		return
	var o: Dictionary = tenu
	_decrocher(o)
	var vit: float = v.length()
	if vit > 2.2:
		_sfx("lancer", (o["noeud"] as Node3D).global_position)
		_compte("lances")
	_lacher(o, v * 1.15 if vit > 0.5 else Vector3.ZERO, Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1), _rng.randf_range(-1, 1)) * minf(vit * 3.0, 9.0))


func _lacher(o: Dictionary, v: Vector3, w: Vector3) -> void:
	o["etat"] = "vol"
	o["v"] = v
	o["w"] = w
	o["t"] = 0.0
	o["frole"] = {}
	tenu = {}
	_charge = -1.0
	_dit_elan = false
	_rendre_arme()


# =================================================================== chaque image

func _physics_process(delta: float) -> void:
	if main == null:
		return
	for o in liste:
		if str(o["etat"]) == "vol":
			_voler(o, delta)
	if _xr() and _jouable():
		_vr_tick(delta)


func _process(delta: float) -> void:
	if main == null:
		return
	if not _inscrit and main.get("donjon_v35") != null and main.donjon_v35 != null and main.donjon_v35.get("_interactions") != null:
		main.donjon_v35._interactions.append(_ia)
		_inscrit = true
	# (l'objet tenu a disparu avec la main qui le portait : un nouveau corps, une scène qui change)
	if not tenu.is_empty() and not is_instance_valid(tenu.get("noeud")):
		liste.erase(tenu)
		tenu = {}
		_charge = -1.0
		_rendre_arme()
	_tenir_droit()
	if _charge >= 0.0:
		_charge += delta
		if _charge > LANCER_MIN and not _dit_elan and not tenu.is_empty():
			_dit_elan = true
			_dire("Tu prends ton élan… lâche E pour lancer %s." % nom(tenu))
	# une arme reprise dans le sac pendant qu'on tient l'objet, un objet du château pris en plus, on se met à
	# nager : on le lâche
	if not tenu.is_empty():
		var sac: Node = _sac()
		var hero: Node = _hero()
		if (sac != null and str(sac.get("equipped")) != "") or _chateau_tient():
			_arme = ""
			poser()
		elif not _xr() and hero != null and str(hero.get("state")) == "nage":
			poser()
	_t += delta
	if _t < 0.1:
		return
	_t = 0.0
	_verifier_jour()
	_caler_proches()
	_suivre()


## L'objet devant soi, et l'invite (« E : prendre… ») qui va avec
func _suivre() -> void:
	var p: Vector3 = _joueur()
	if tient():
		courant = {}
		_ia["pos"] = p
		_ia["radius"] = 1.0
		_ia["text"] = invite_pc()
		_ia["vr"] = invite_vr()
		return
	var regard: Vector3 = _regard() if not _xr() else Vector3.ZERO
	var o: Dictionary = cherche(p, regard) if _jouable() else {}
	# un habitant tout près : E lui parle, sauf si c'est l'objet qu'on regarde (la vaisselle d'une table où
	# des gens sont assis : on se tourne vers le plat, pas vers eux)
	if not o.is_empty() and main.has_method("_nearest_npc_v31"):
		var npc: Node3D = main._nearest_npc_v31()
		if npc != null:
			var q0: Vector3 = (o["noeud"] as Node3D).global_position
			if _note_regard(npc.global_position, p, regard) < _note_regard(q0, p, regard):
				o = {}
	# V248 : le plus proche gagne. Un objet à ramasser pour le sac, ou la porte d'une maison du village, plus
	# près que l'objet à prendre : E est pour lui (avant, « prendre » passait toujours devant)
	if not o.is_empty() and autre_plus_pres(p, (o["noeud"] as Node3D).global_position):
		o = {}
	courant = o
	if o.is_empty():
		_ia["pos"] = Vector3(0, -9999, 0)
		_ia["text"] = ""
		_ia["vr"] = ""
		return
	var q: Vector3 = (o["noeud"] as Node3D).global_position
	_ia["pos"] = Vector3(q.x, p.y, q.z)
	_ia["radius"] = Vector2(q.x - p.x, q.z - p.z).length() + 0.35
	_ia["text"] = "E : prendre %s" % nom(o)
	_ia["vr"] = "Poignée ou gâchette : prendre %s" % nom(o)


## V248 : y a-t-il, plus près que « q », autre chose que E servirait : un objet à ramasser (le sac), la porte
## d'une maison du village ? (Les coffres, les portes des autres maisons, les leviers… sont déjà départagés :
## ils sont dans la même liste que notre invite, et c'est le plus proche qui est proposé.)
func autre_plus_pres(p: Vector3, q: Vector3) -> bool:
	var d: float = Vector2(q.x - p.x, q.z - p.z).length()
	var sac: Node = _sac()
	if sac != null and sac.has_method("nearest_pickup"):
		var pk: int = int(sac.nearest_pickup(p))
		if pk >= 0 and float(sac.pickup_distance(pk, p)) < d:
			return true
	var portes: Variant = main.get("houses_v27")
	# (« nearest » et pas « prompt » : prompt règle aussi les étiquettes du casque)
	if portes is Object and (portes as Object).has_method("nearest") and main.has_method("_door_distance_v28"):
		if int(portes.nearest(p)) >= 0 and float(main._door_distance_v28()) < d:
			return true
	return false


## À quel point « q » est ce qu'on vise d'ici : sa distance, plus un malus s'il n'est pas devant soi
func _note_regard(q: Vector3, p: Vector3, regard: Vector3) -> float:
	var d := Vector2(q.x - p.x, q.z - p.z)
	var dl: float = d.length()
	if regard == Vector3.ZERO or dl < 0.05:
		return dl
	return dl + (1.0 - (d / dl).dot(Vector2(regard.x, regard.z).normalized())) * 1.2


## Notre invite passe-t-elle avant l'habitant d'à côté (main : l'invite « E : parler à… ») ?
func avant_habitant() -> bool:
	return tient() or (not courant.is_empty() and _invite_vue())


## L'objet posé qu'on prendrait d'ici : le plus proche, de préférence devant soi
func cherche(p: Vector3, regard: Vector3) -> Dictionary:
	var best: Dictionary = {}
	var bs: float = INF
	for o in liste:
		if str(o["etat"]) != "pose":
			continue
		var n: Node3D = o["noeud"]
		if not is_instance_valid(n) or not n.visible:
			continue
		var q: Vector3 = n.global_position
		var dy: float = q.y - p.y
		if dy < -0.4 or dy > 2.1:
			continue
		var d := Vector2(q.x - p.x, q.z - p.z)
		var dl: float = d.length()
		if dl > PORTEE:
			continue
		var s: float = dl
		if regard != Vector3.ZERO and dl > 0.15:
			s += (1.0 - (d / dl).dot(Vector2(regard.x, regard.z))) * 0.6
		if s < bs:
			bs = s
			best = o
	return best


## Les objets de dehors se calent sur ce qui est dessous la première fois qu'on s'en approche (le sol, une
## caisse, une table : les collisions sont alors là)
func _caler_proches() -> void:
	var p: Vector3 = _joueur()
	for o in liste:
		if not o.has("a_poser") or str(o["etat"]) != "pose":
			continue
		var n: Node3D = o["noeud"]
		if n.global_position.distance_to(p) > 140.0:
			continue
		var q: Vector3 = n.global_position
		var hit: Dictionary = _rayon(q + Vector3(0, 0.6, 0), q + Vector3(0, -3.0, 0))
		# (rien dessous pour l'instant, ou quelqu'un qui passe juste là : on réessaiera)
		if hit.is_empty() or _quelquun(hit) != null:
			continue
		n.global_position = hit["position"]
		o["maison"] = n.global_transform
		o.erase("a_poser")


## E (PC) : avant les habitants et le reste, quand notre invite est celle qu'on voit
func _unhandled_input(event: InputEvent) -> void:
	if main == null or _xr() or not (event is InputEventKey):
		return
	var e: InputEventKey = event
	if tient() and _jouable() and clavier(e):
		get_viewport().set_input_as_handled()
		return
	if not e.pressed or e.echo or e.keycode != KEY_E:
		return
	if courant.is_empty() or not _jouable() or not _invite_vue():
		return
	agir()
	get_viewport().set_input_as_handled()


## Notre invite est-elle celle que le jeu propose (pas une porte, un coffre plus près) ?
func _invite_vue() -> bool:
	var dj: Variant = main.get("donjon_v35")
	if dj == null or not dj.has_method("_current"):
		return true
	var it: Dictionary = dj._current(_joueur(), true)
	return it.is_empty() or is_same(it, _ia)


## Faire ce que l'invite propose (E, la gâchette, les tests)
func agir() -> void:
	if tient():
		poser()
		return
	if courant.is_empty():
		_suivre()
	if not courant.is_empty():
		prendre(courant)


func clavier(e: InputEventKey) -> bool:
	if tenu.is_empty() or e.keycode != KEY_E or _xr():
		return false
	if e.pressed and not e.echo:
		_charge = 0.0
		_dit_elan = false
	elif not e.pressed and _charge >= 0.0:
		var c: float = _charge
		_charge = -1.0
		if c < LANCER_MIN:
			poser()
		else:
			lancer((c - LANCER_MIN) / (LANCER_MAX - LANCER_MIN))
	return true


func invite_pc() -> String:
	return "E : poser %s (tenir E : lancer)" % nom(tenu)


func invite_vr() -> String:
	return "Poignée relâchée : poser %s (d'un geste : lancer)" % nom(tenu)


# =================================================================== le casque : la main droite

func _vr_tick(_delta: float) -> void:
	var rh: Variant = main.get("right_hand")
	if not (rh is XRController3D):
		return
	var c: XRController3D = rh
	var hp: Vector3 = c.global_position
	var t: float = Time.get_ticks_msec() / 1000.0
	_main_hist.append([t, hp])
	while _main_hist.size() > 2 and t - float(_main_hist[0][0]) > 0.12:
		_main_hist.pop_front()
	var serre: bool = c.get_float("grip") > 0.6
	if serre and not _poignee:
		if tenu.is_empty():
			var o: Dictionary = pres_de_la_main(hp)
			if not o.is_empty():
				prendre(o, true)
	elif not serre and _poignee and not tenu.is_empty():
		lacher_vr(vitesse_main())
	_poignee = serre
	# (tant qu'on tient l'objet, la poignée droite n'ouvre pas la roue des armes)
	if not tenu.is_empty() and serre:
		var roue: Variant = main.get("roue_armes_v220")
		if roue is Object and (roue as Object).get("_poignee_muette") != null:
			(roue as Object).set("_poignee_muette", true)


## L'objet posé le plus proche de la main (à moins de PORTEE_MAIN de son milieu), ou {}
func pres_de_la_main(hp: Vector3) -> Dictionary:
	var best: Dictionary = {}
	var bd: float = INF
	for o in liste:
		if str(o["etat"]) != "pose":
			continue
		var n: Node3D = o["noeud"]
		if not is_instance_valid(n) or not n.visible:
			continue
		var m: Vector3 = n.global_position + Vector3(0, float(o["h"]) * 0.5, 0)
		var d: float = m.distance_to(hp) - maxf(float(o["r"]) - 0.08, 0.0)
		if d < PORTEE_MAIN and d < bd:
			bd = d
			best = o
	return best


func vitesse_main() -> Vector3:
	if _main_hist.size() < 2:
		return Vector3.ZERO
	var a: Array = _main_hist[0]
	var b: Array = _main_hist[_main_hist.size() - 1]
	var dt: float = float(b[0]) - float(a[0])
	return ((b[1] as Vector3) - (a[1] as Vector3)) / dt if dt > 0.001 else Vector3.ZERO


# =================================================================== le vol, la chute

func _dedans(p: Vector3) -> bool:
	var dj: Variant = main.get("donjon_v35")
	return dj != null and dj.has_method("is_inside") and bool(dj.is_inside(p))


## Sous la surface de la mer (pas sous le dôme de l'Atlantide, pas dans une maison ou un souterrain)
func _dans_la_mer(p: Vector3) -> bool:
	if _dedans(p):
		return false
	var mer: Variant = main.get("mer_v55")
	if mer == null or not (mer as Object).has_method("is_sea"):
		return p.y < -0.45
	return bool(mer.is_sea(p)) and p.y < float(mer.niveau(p)) - 0.4


## Un autre objet posé juste dessous, sur lequel on se pose (empiler) : renvoie le point d'appui, ou INF
func _appui_objet(o: Dictionary, p: Vector3, bas: float) -> Vector3:
	var best := Vector3.INF
	for a in liste:
		if is_same(a, o) or str(a["etat"]) != "pose":
			continue
		var n: Node3D = a["noeud"]
		if not is_instance_valid(n) or not n.visible:
			continue
		var q: Vector3 = n.global_position
		var dessus: float = q.y + float(a["h"])
		if dessus <= p.y + 0.02 and dessus >= p.y + bas - 0.02 and Vector2(q.x - p.x, q.z - p.z).length() < maxf(float(a["r"]) * 0.85, 0.04):
			if best == Vector3.INF or dessus > best.y:
				best = Vector3(p.x, dessus, p.z)
	return best


## Ce que le rayon a touché est-il quelqu'un (un habitant, une bête) ? Renvoie la personne, ou null
func _quelquun(hit: Dictionary) -> Node:
	var c: Variant = hit.get("collider")
	if c is AnimatableBody3D or c is CharacterBody3D:
		var qui: Node = (c as Node).get_parent()
		return qui if qui is Node3D else (c as Node)
	return null


func _voler(o: Dictionary, delta: float) -> void:
	var n: Node3D = o["noeud"]
	if not is_instance_valid(n):
		o["etat"] = "perdu"
		return
	var r: float = float(o["r"])
	var v: Vector3 = o["v"]
	o["t"] = float(o["t"]) + delta
	v.y -= G * delta
	var p: Vector3 = n.global_position
	var pas: Vector3 = v * delta
	var lg: float = pas.length()
	var hit: Dictionary = {}
	if lg > 1e-5:
		hit = _rayon(p + Vector3(0, 0.02, 0), p + pas + pas / lg * minf(r, 0.12) * 0.5)
	# (le dessous : posé sur rien, il tombe ; sous lui, il touche)
	if hit.is_empty() and v.y <= 0.0:
		var bas: Dictionary = _rayon(p + Vector3(0, 0.05, 0), p + Vector3(0, minf(pas.y, 0.0) - 0.01, 0))
		if not bas.is_empty():
			hit = bas
		else:
			var ap: Vector3 = _appui_objet(o, p, minf(pas.y, 0.0))
			if ap != Vector3.INF:
				hit = {"position": ap, "normal": Vector3.UP, "objet": true}
	_frole(o, p)
	if hit.is_empty():
		n.global_position = p + pas
		var w: Vector3 = o["w"]
		if w.length() > 0.01:
			n.global_basis = (Basis(w.normalized(), w.length() * delta) * n.global_basis).orthonormalized()
		o["v"] = v
		# dans la mer : plouf, il est perdu jusqu'à demain
		if _dans_la_mer(p):
			_sfx("plouf", p, -4.0)
			_perdre(o, "Plouf ! Tu perds %s au fond de l'eau. Tout sera remis en place demain matin." % nom(o))
		elif float(o["t"]) > 9.0 or (str(o["lieu"]) != "monde" and p.y < (o["maison"] as Transform3D).origin.y - 60.0):
			# (tombé hors du monde, ou en l'air depuis trop longtemps : il retourne à sa place)
			if str(o["lieu"]) == "monde":
				_perdre(o, "")
			else:
				remettre(o)
		return
	var hn: Vector3 = hit["normal"]
	var hp: Vector3 = hit["position"]
	# quelqu'un : l'objet ne se pose pas sur sa tête, il glisse à côté (et la personne proteste)
	var qui: Node = _quelquun(hit)
	if qui != null:
		var cote := Vector3(hp.x - (qui as Node3D).global_position.x, 0.0, hp.z - (qui as Node3D).global_position.z)
		hn = cote.normalized() if cote.length() > 0.02 else -Vector3(v.x, 0.0, v.z).normalized()
		if hn.length() < 0.5:
			hn = Vector3(1, 0, 0)
		var deja: Dictionary = o.get("frole", {})
		if not deja.has(qui.get_instance_id()) and v.length() > 1.5:
			deja[qui.get_instance_id()] = true
			o["frole"] = deja
			_bulle(qui, DIT_FROLE)
	var vn: float = v.dot(hn)
	var choc: float = absf(vn)
	var so: Dictionary = _sorte(o)
	if bool(so.get("fragile", false)) and v.length() > BRISE and not bool(o.get("doux", false)):
		_briser(o, hp)
		return
	var ma: Dictionary = _matiere(o)
	if choc > 1.2:
		_sfx(str(ma.get("choc", "touche_bois")), hp, float(ma.get("db", 0.0)))
	var reb: float = float(so.get("rebond", 0.0))
	if hn.y > 0.6:
		# sur le sol, une table, un autre objet : on rebondit un peu, puis on s'arrête
		if choc < 1.6 + reb * 2.0 or float(o["t"]) > 4.0:
			_arreter(o, hp)
			return
		v = v - hn * vn * (1.35 + reb * 0.6)
		v = Vector3(v.x * (0.55 + reb * 0.35), v.y, v.z * (0.55 + reb * 0.35))
		n.global_position = hp + hn * 0.01
	else:
		# un mur, quelqu'un : il repart, plus lentement
		v = (v - hn * vn * (1.4 + reb * 0.4)) * (0.6 + reb * 0.25)
		if qui != null:
			v += hn * 0.8
		n.global_position = hp + hn * (minf(r, 0.12) + 0.01)
	o["w"] = (o["w"] as Vector3) * 0.6
	o["v"] = v
	o.erase("doux")


## Posé : debout sur ce qu'il a touché, tourné comme il est arrivé ; pas dans un autre objet
func _arreter(o: Dictionary, p: Vector3) -> void:
	var n: Node3D = o["noeud"]
	var z: Vector3 = n.global_basis.z
	z.y = 0.0
	var lacet: float = atan2(z.x, z.z) if z.length() > 0.05 else 0.0
	# (à côté d'un objet posé au même niveau : on s'écarte un peu)
	for a in liste:
		if is_same(a, o) or str(a["etat"]) != "pose":
			continue
		var q: Vector3 = (a["noeud"] as Node3D).global_position
		if absf(q.y - p.y) > 0.008:
			continue
		var d := Vector2(p.x - q.x, p.z - q.z)
		var mini_d: float = (float(a["r"]) + float(o["r"])) * 0.8
		if d.length() < mini_d:
			var dir: Vector2 = d.normalized() if d.length() > 0.005 else Vector2(1, 0).rotated(_rng.randf() * TAU)
			p += Vector3(dir.x, 0, dir.y) * (mini_d - d.length())
	n.global_transform = Transform3D(Basis(Vector3.UP, lacet), p)
	o["etat"] = "pose"
	o["v"] = Vector3.ZERO
	o["w"] = Vector3.ZERO
	o.erase("doux")
	_noter(o)


## Où il est (enregistré avec la partie) ; à sa place : rien à noter
func _noter(o: Dictionary) -> void:
	var lieu: String = str(o["lieu"])
	if lieu == "monde":
		return
	var n: Node3D = o["noeud"]
	var m: Transform3D = o["maison"]
	if n.global_position.distance_to(m.origin) < 0.03:
		_oublier(o)
		return
	var st: Dictionary = _lieu_st(lieu)
	var origine := Transform3D.IDENTITY
	if lieu == piece_lieu and piece_R != null:
		origine = piece_R.xf0
	var l: Vector3 = origine.affine_inverse() * n.global_position
	var z: Vector3 = n.global_basis.z
	st[str(o["k"])] = [snappedf(l.x, 0.001), snappedf(l.y, 0.001), snappedf(l.z, 0.001), snappedf(atan2(z.x, z.z), 0.01)]


func _perdre(o: Dictionary, txt: String) -> void:
	var n: Node3D = o["noeud"]
	n.visible = false
	o["etat"] = "perdu"
	o["v"] = Vector3.ZERO
	if str(o["lieu"]) != "monde":
		_lieu_st(str(o["lieu"]))[str(o["k"])] = "p"
	if txt != "":
		_dire(txt)


func _briser(o: Dictionary, p: Vector3) -> void:
	var n: Node3D = o["noeud"]
	n.visible = false
	n.global_position = p
	o["etat"] = "casse"
	o["v"] = Vector3.ZERO
	o["t"] = 0.0
	var ma: Dictionary = _matiere(o)
	_sfx(str(ma.get("casse", "jarre_casse")), p)
	_eclats(p, ma.get("eclats", Color(0.9, 0.9, 0.86)), float(o["r"]))
	if str(o["sorte"]) == "pot_fleurs":
		_eclats(p, Color(0.2, 0.14, 0.1), float(o["r"]) * 0.7)
	if str(o["lieu"]) != "monde":
		_lieu_st(str(o["lieu"]))[str(o["k"])] = "c"
	if _compte("brises") == 1:
		_dire("Crac ! Tu casses %s. Tout sera remis en place demain matin." % nom(o))
	_reagir_casse(o, p)


func _eclats(p: Vector3, c: Color, taille: float) -> void:
	if not is_inside_tree():
		return
	var e := CPUParticles3D.new()
	e.one_shot = true
	e.amount = 22
	e.lifetime = 1.1
	e.explosiveness = 1.0
	e.direction = Vector3.UP
	e.spread = 75.0
	e.initial_velocity_min = 0.8
	e.initial_velocity_max = 2.6
	e.gravity = Vector3(0, -9.8, 0)
	e.angular_velocity_min = -400.0
	e.angular_velocity_max = 400.0
	e.scale_amount_min = 0.5
	e.scale_amount_max = 1.2
	var bm := BoxMesh.new()
	var s: float = clampf(taille * 0.28, 0.012, 0.035)
	bm.size = Vector3(s, s * 0.3, s * 0.8)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = c
	mat.roughness = 0.4
	bm.material = mat
	e.mesh = bm
	add_child(e)
	e.global_position = p + Vector3(0, 0.04, 0)
	e.emitting = true
	get_tree().create_timer(2.5).timeout.connect(e.queue_free)


# =================================================================== les habitants

## Les habitants de la maison où l'on est (ceux qui sont là)
## Les gens de la maison. V248 : avec « p », seulement ceux qui sont dans la même pièce que ce point (la
## famille, en haut, ne voit pas ce qu'on fait dans la cave ou dans la pièce secrète)
func _gens_piece(p: Vector3 = Vector3.INF) -> Array:
	var out: Array = []
	var M: Node = _maisons()
	if M == null or M.get("people") == null:
		return out
	for f in M.people:
		if is_instance_valid(f) and f.get("npc") != null and is_instance_valid(f.npc):
			if p != Vector3.INF and piece_de((f.npc as Node3D).global_position) != piece_de(p):
				continue
			out.append(f.npc)
	return out


## Dans quelle pièce de la maison est ce point : 0 la pièce, 1 la cave (dessous), 2 la pièce secrète (à côté)
func piece_de(p: Vector3) -> int:
	var M: Node = _maisons()
	if M == null:
		return 0
	# (V250 : une boutique de Néopolis est bâtie sur place, pas sur la scène : n'a ni cave ni pièce secrète)
	if M.has_method("centre") and (M.centre() as Vector3) != (M.STAGE as Vector3):
		return 0
	var l: Vector3 = p - (M.STAGE as Vector3)
	if l.y < float(M.CAVE_DY) * 0.5:
		return 1
	if l.x > float(M.SECRET_DX) * 0.6:
		return 2
	return 0


## Les habitants de dehors à moins de « rayon » de p
func _gens_pres(p: Vector3, rayon: float) -> Array:
	var out: Array = []
	var tous: Variant = main.get("npcs_v31")
	if not (tous is Array):
		return out
	for npc in tous:
		if not is_instance_valid(npc) or not (npc is Node3D) or not (npc as Node3D).is_inside_tree():
			continue
		if npc.get("hidden_home") == true:
			continue
		if ((npc as Node3D).global_position - p).length_squared() < rayon * rayon:
			out.append(npc)
	return out


func _bulle(npc: Node, lignes: Array) -> void:
	protestes += 1
	if npc != null and npc.has_method("say_bubble"):
		npc.say_bubble(str(lignes[_rng.randi() % lignes.size()]), 3.5)
	if npc != null and npc.has_method("gesture"):
		npc.gesture("colere")


func _plus_proche(gens: Array, p: Vector3) -> Node:
	var best: Node = null
	var bd: float = INF
	for g in gens:
		var d: float = (g as Node3D).global_position.distance_to(p)
		if d < bd:
			bd = d
			best = g
	return best


## Quelque chose de cassé sous les yeux des gens
func _reagir_casse(o: Dictionary, p: Vector3) -> void:
	var M: Node = _maisons()
	if piece_lieu != "" and M != null and M.get("inside") == true:
		var gens: Array = _gens_piece(p)
		if gens.is_empty():
			return
		_bulle(_plus_proche(gens, p), DIT_CASSE)
		var n: int = _compte("casses:" + piece_lieu)
		var region: String = str(Pop120.region_maison(M.cur))
		if n < CASSES_DEHORS:
			Pop120.gagne(region, "casse")
		elif n == CASSES_DEHORS and M.has_method("expel") and M.get("busy") != true:
			M.expel("« Ça suffit ! Tu casses tout ! Dehors ! » On te pousse vers la porte.")
		return
	var pres: Array = _gens_pres(p, 12.0)
	if pres.is_empty():
		return
	_bulle(_plus_proche(pres, p), DIT_CASSE)
	var t: float = Time.get_ticks_msec() / 1000.0
	if t - _t_casse_dehors > 60.0:
		_t_casse_dehors = t
		Pop120.gagne(str(Pop120.region_at(p)), "casse")


## Un objet lancé qui frôle quelqu'un : il proteste (une fois par lancer)
func _frole(o: Dictionary, p: Vector3) -> void:
	if (o["v"] as Vector3).length() < 2.5:
		return
	if not o.has("temoins"):
		o["temoins"] = _gens_piece(p) if piece_lieu != "" else _gens_pres(p, 25.0)
	var deja: Dictionary = o.get("frole", {})
	for npc in o["temoins"]:
		if not is_instance_valid(npc) or deja.has(npc.get_instance_id()):
			continue
		var q: Vector3 = (npc as Node3D).global_position
		if absf(p.y - q.y - 1.0) < 1.1 and Vector2(p.x - q.x, p.z - q.z).length() < 0.7:
			deja[npc.get_instance_id()] = true
			o["frole"] = deja
			_bulle(npc, DIT_FROLE)


## On sort de la maison avec un objet dans la main
func _emporte(o: Dictionary) -> void:
	var gens: Array = _gens_piece()
	if not gens.is_empty():
		var M: Node = _maisons()
		_bulle(_plus_proche(gens, _joueur()), DIT_EMPORTE)
		if M != null:
			Pop120.change(str(Pop120.region_maison(M.cur)), -1.0, "emporte")
	_dire("Tu emportes %s. Tout sera remis en place demain matin." % nom(o))


# =================================================================== ranger, l'aube

## Remettre un objet à sa place
func remettre(o: Dictionary) -> void:
	if is_same(tenu, o):
		_decrocher(o)
		tenu = {}
		_rendre_arme()
	var n: Variant = o.get("noeud")
	if not (n is Node3D) or not is_instance_valid(n):
		return
	var nd: Node3D = n
	nd.global_transform = o["maison"]
	nd.visible = true
	o["etat"] = "pose"
	o["v"] = Vector3.ZERO
	o["w"] = Vector3.ZERO
	o["t"] = 0.0
	o.erase("temoins")
	if str(o["lieu"]) != "monde":
		_oublier(o)


## À l'aube (un nouveau jour, passé 5 h), tout revient en place : ce qui est cassé, perdu, déplacé
func _verifier_jour() -> void:
	if main == null or main.get("temps_v56") == null:
		return
	var j: int = _jour()
	if int(state.get("jour", -1)) < 0:
		state["jour"] = j
		return
	if j == int(state["jour"]) or (j == int(state["jour"]) + 1 and _heure() < 5.0):
		return
	state["jour"] = j
	aube()


func aube() -> void:
	state["lieux"] = {}
	var comptes: Dictionary = state.get("comptes", {}) if state.get("comptes") is Dictionary else {}
	for cle in comptes.keys():
		if str(cle).begins_with("casses:"):
			comptes.erase(cle)
	var reste: Array = []
	for o in liste:
		if is_same(o, tenu) or str(o["etat"]) == "vol":
			reste.append(o)
			continue
		if str(o["lieu"]) == "monde":
			var n: Variant = o.get("noeud")
			if n is Node3D and is_instance_valid(n):
				(n as Node3D).queue_free()
			continue
		remettre(o)
		reste.append(o)
	liste = reste


# =================================================================== la partie

func serialize() -> Dictionary:
	return state.duplicate(true)


func load_data(d: Dictionary) -> void:
	# on lâche tout, tout revient à sa place, puis l'état de la partie s'applique
	if not tenu.is_empty():
		var o: Dictionary = tenu
		_decrocher(o)
		tenu = {}
		_arme = ""
		if str(o["lieu"]) == "monde":
			(o["noeud"] as Node3D).queue_free()
			liste.erase(o)
	_charge = -1.0
	state = _frais()
	for k in state:
		if d.has(k):
			state[k] = d[k]
	if not (state["lieux"] is Dictionary):
		state["lieux"] = {}
	if not (state["comptes"] is Dictionary):
		state["comptes"] = {}
	state["jour"] = int(state.get("jour", -1))
	var reste: Array = []
	for o2 in liste:
		if str(o2["lieu"]) == "monde":
			var n: Variant = o2.get("noeud")
			if n is Node3D and is_instance_valid(n):
				(n as Node3D).queue_free()
			continue
		var nd: Variant = o2.get("noeud")
		if not (nd is Node3D) or not is_instance_valid(nd):
			continue
		(nd as Node3D).global_transform = o2["maison"]
		(nd as Node3D).visible = true
		o2["etat"] = "pose"
		o2["v"] = Vector3.ZERO
		if str(o2["lieu"]) == "dehors":
			o2["a_poser"] = true
			_appliquer(o2, Transform3D.IDENTITY)
		elif str(o2["lieu"]) == piece_lieu and piece_R != null:
			_appliquer(o2, piece_R.xf0)
		reste.append(o2)
	liste = reste


func nombre(sorte: String, lieu: String = "") -> int:
	var n: int = 0
	for o in liste:
		if str(o["sorte"]) == sorte and (lieu == "" or str(o["lieu"]) == lieu):
			n += 1
	return n
