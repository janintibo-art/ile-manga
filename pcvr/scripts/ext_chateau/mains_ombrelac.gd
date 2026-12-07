extends Node3D
## Extension « Le Château d'Ombrelac » (v21) : les petits objets qu'on prend dans la main.
##  - Sur les tables du château, des choses qu'on peut emporter : les livres et les parchemins de la
##    Bibliothèque, une pomme et un gobelet sur chaque table de la Grande Salle, les sabliers de la Salle
##    des Astres, une fiole au bout de chaque paillasse des Élixirs, sur les tables de chevet des dortoirs,
##    le rouage de rechange de Maître Rouage, et deux bougeoirs allumés (la Salle Commune, le bureau du
##    Recteur) : on les emporte pour éclairer le château la nuit, et les caves.
##  - PC : E pour prendre (l'objet passe dans la main droite du héros ; l'arme se range le temps qu'on le
##    tient) ; E tapé : on le pose devant soi (sur la table s'il y en a une, sinon par terre) ; E tenu puis
##    relâché : on le lance, d'autant plus loin qu'on a tenu longtemps.
##  - VR : la main droite près d'un objet, la poignée serrée : on le prend ; on la relâche : il tombe, ou
##    il part comme on l'a lancé (la vitesse de la main). La gâchette devant un objet le met aussi dans
##    la main. La roue des armes (poignée droite) ne s'ouvre pas tant qu'on tient quelque chose.
##  - Ce qu'on lâche tombe, rebondit, roule un peu, s'arrête sur ce qui est dessous (le sol, une table, un
##    lit…) ; il heurte les murs. Une fiole lancée trop fort se brise (elle revient à sa place plus tard).
##    Un objet lancé qui frôle un habitant : il proteste.
##  - Les objets restent où on les a laissés, même après avoir quitté le jeu (ombrelac.state["mains"]) ;
##    chaque matin à l'aube, Mère Fournil remet tout à sa place. Emporté hors de l'île, un objet retourne
##    à l'Académie tout seul.
## Ce qui est posé où : les intérieurs le notent (interieurs_ombrelac.gd, _portable) ; ici on les fabrique.
## (v22) Ce qu'on tient, on s'en sert : E tapé (la gâchette en VR) fait d'abord ce que l'objet propose, sinon il
## le pose :
##  - devant quelque chose qui sert avec (objets_ombrelac.gd, cherche_avec) : remplir le gobelet à la fontaine,
##    allumer une bougie au bougeoir (lumieres_ombrelac.gd), emmancher la manivelle (herse_ombrelac.gd) ;
##  - près de sa place : le remettre à sa place (comme Mère Fournil) ;
##  - une pomme : la croquer (trois bouchées, un demi-cœur chacune ; reste le trognon) ; un gobelet plein : le
##    boire (un cœur). En VR, on la porte à la bouche. Chaque matin, une pomme neuve, un gobelet plein.
##  - ajouter_portable() : un objet de plus, fabriqué après les autres (la manivelle du treuil de la herse).

const Kit = preload("res://scripts/ext_chateau/archi_ombrelac.gd")

## Les sortes d'objets : le nom (avec son article), r (son rayon, pour les chocs), h (sa hauteur posé),
## fragile (il se brise), le bruit quand il tombe
const SORTES := {
	"livre": {"nom": "le livre", "un": "un livre", "r": 0.13, "h": 0.045, "son": "touche_bois"},
	"parchemin": {"nom": "le parchemin", "un": "un parchemin", "r": 0.13, "h": 0.045, "son": "ramasse"},
	"pomme": {"nom": "la pomme", "un": "une pomme", "r": 0.045, "h": 0.08, "son": "ramasse"},
	"gobelet": {"nom": "le gobelet", "un": "un gobelet", "r": 0.05, "h": 0.17, "son": "touche_pierre"},
	"fiole": {"nom": "la fiole", "un": "une fiole d'élixir", "r": 0.05, "h": 0.16, "son": "touche_pierre", "fragile": true},
	"sablier": {"nom": "le sablier", "un": "un sablier", "r": 0.065, "h": 0.18, "son": "touche_bois"},
	"rouage": {"nom": "le rouage", "un": "un rouage", "r": 0.1, "h": 0.03, "son": "touche_pierre"},
	"bougeoir": {"nom": "le bougeoir", "un": "un bougeoir", "r": 0.08, "h": 0.17, "son": "touche_pierre"},
	"manivelle": {"nom": "la manivelle", "un": "une manivelle de fer", "r": 0.18, "h": 0.06, "son": "touche_pierre"},     # (v22)
}
const BOUCHEES: int = 3                   # (v22) une pomme, trois bouchées
const SOIN_BOUCHEE: int = 1               # (v22) un demi-cœur par bouchée
const SOIN_GORGEE: int = 2                # (v22) un cœur par gobelet
const PLACE: float = 1.1                  # (v22) m : on est près de la place d'un objet (E : l'y remettre)
const BOUCHE: float = 0.17                # (v22) VR : l'objet à moins de ça de la bouche
const G: float = 9.8
const PORTEE: float = 0.9                 # m : à combien on prend un objet posé (au sol, à plat)
const PORTEE_MAIN: float = 0.2            # m : en VR, la main à moins de ça de l'objet
const LANCER_MIN: float = 0.3             # s : E tenu moins longtemps : on pose ; plus : on lance
const LANCER_MAX: float = 1.2             # s : au-delà, l'élan n'augmente plus
const BRISE: float = 5.5                  # m/s : une fiole qui touche plus vite se brise
const RETOUR_CASSE: float = 90.0          # s : une fiole brisée revient à sa place
const LOIN: float = 260.0                 # m : emporté plus loin du château, il y retourne
const LUMIERE := Color(1.0, 0.7, 0.42)

var main: Node
var ombrelac: Node
var chateau: Node3D
var objets: Node                          # objets_ombrelac.gd : chaque objet posé y est inscrit (E : prendre)
var vie: Node
var liste: Array = []                     # {id, sorte, variante, noeud, maison (Transform3D monde), etat, v, w, ia, piece, t}
var tenu: Dictionary = {}                 # l'objet dans la main (ou {})
var _arme: String = ""                    # l'arme rangée le temps de tenir l'objet
var _charge: float = -1.0                 # E tenu depuis… (PC ; -1 : pas d'élan)
var _dit_elan: bool = false
var _main_hist: Array = []                # VR : les dernières positions de la main [t, pos]
var _poignee: bool = false
var _maillages: Dictionary = {}
var _rng := RandomNumberGenerator.new()
var _aube_jour: int = -1
var _t_save: float = 0.0
var protestes: int = 0                    # (pour les tests) les habitants qui ont protesté
var _t_bouche: float = 0.0                # (v22) VR : le temps depuis la dernière bouchée


# =================================================================== construire

func build(the_main: Node, the_ombrelac: Node, the_chateau: Node3D, the_objets: Node, the_vie: Node) -> void:
	main = the_main
	ombrelac = the_ombrelac
	chateau = the_chateau
	objets = the_objets
	vie = the_vie
	name = "Ombrelac_mains"
	_rng.seed = 2111
	var xf: Transform3D = chateau.global_transform if chateau.is_inside_tree() else chateau.transform
	for n in chateau.get_children():
		var ps: Variant = n.get("portables")
		if not (ps is Array):
			continue
		for e in ps:
			var sv: Array = _sorte_variante(str(e[0]))
			var t := Transform3D(Basis(Vector3.UP, float(e[2])), e[1] as Vector3)
			_creer(sv[0], sv[1], xf * t, str(e[3]))
	# (v22) la fontaine du cloître remplit le gobelet qu'on tient
	if objets != null and objets.get("objets") is Array:
		var me = self
		for f in objets.objets:
			if str(f.get("sorte", "")) == "fontaine":
				f["avec"] = func(t: Dictionary): return str(t["sorte"]) == "gobelet" and str(t.get("boisson", "")) != "eau" and me._fontaine_pleine()
				f["verbe_avec"] = "remplir le gobelet à la fontaine"
				f["call_avec"] = func(t: Dictionary): me.remplir(t, "eau")


## (v22) Il y a de l'eau dans le bassin (la Minuit le vide quand elle est ouverte)
func _fontaine_pleine() -> bool:
	var q: Variant = ombrelac.get("quetes") if ombrelac != null else null
	return q == null or not (q as Object).has_method("eau_visible") or bool(q.eau_visible())


## « livre_bleu » → ["livre", "bleu"]
static func _sorte_variante(s: String) -> Array:
	for k in SORTES:
		if s == k:
			return [k, ""]
		if s.begins_with(k + "_"):
			return [k, s.substr(k.length() + 1)]
	return ["livre", ""]


func _creer(sorte: String, variante: String, maison: Transform3D, piece: String, si: Callable = Callable()) -> Dictionary:
	var o: Dictionary = {"id": "omm_%d" % liste.size(), "sorte": sorte, "variante": variante, "maison": maison, "etat": "pose",
		"v": Vector3.ZERO, "w": Vector3.ZERO, "piece": piece, "t": 0.0, "bouchees": 0, "boisson": "jus" if sorte == "gobelet" else ""}
	var n := Node3D.new()
	n.name = "Objet_%s_%d" % [sorte, liste.size()]
	var mi := MeshInstance3D.new()
	mi.mesh = _maillage(sorte, variante, _etat_forme(o))
	mi.name = "Maillage"
	n.add_child(mi)
	if sorte == "bougeoir":
		var l := OmniLight3D.new()
		l.name = "Lueur"
		l.position = Vector3(0, 0.22, 0)
		l.light_color = LUMIERE
		l.omni_range = 4.0
		l.omni_attenuation = 1.3
		l.light_energy = 0.7
		l.shadow_enabled = false
		l.light_specular = 0.3
		n.add_child(l)
	add_child(n)
	if n.is_inside_tree():
		n.global_transform = maison
	else:
		n.transform = maison
	o["noeud"] = n
	liste.append(o)
	# on le prend (E, la gâchette) quand on est devant
	var me = self
	if objets != null and objets.has_method("ajouter"):
		objets.ajouter({"id": o["id"], "a": _sol_de(maison.origin), "portee": PORTEE, "prio": -0.2,
			"verbe": func(): return "prendre " + me.nom(o), "call": func(): me.prendre(o),
			"si": func(): return str(o["etat"]) == "pose" and (not si.is_valid() or bool(si.call()))})
		o["ia"] = objets.objet(o["id"])
	if si.is_valid():
		o["si"] = si
	return o


## (v22) Un petit objet de plus (après ceux des intérieurs : leurs numéros ne changent pas). maison : repère
## monde ; si : quand on peut le prendre (sinon toujours)
func ajouter_portable(sorte_variante: String, maison: Transform3D, piece: String, si: Callable = Callable()) -> Dictionary:
	var sv: Array = _sorte_variante(sorte_variante)
	return _creer(sv[0], sv[1], maison, piece, si)


## Le point « au sol » de l'invite : un peu sous l'objet (on prend aussi ce qui est sur une table)
static func _sol_de(p: Vector3) -> Vector3:
	return p - Vector3(0, 0.75, 0)


func nom(o: Dictionary) -> String:
	var s: String = str(SORTES[str(o["sorte"])]["nom"])
	if str(o["sorte"]) == "fiole":
		s += " d'élixir"
	# (v22) ce qu'il reste d'une pomme
	if str(o["sorte"]) == "pomme" and int(o.get("bouchees", 0)) >= BOUCHEES:
		s = "le trognon"
	return s


func _un(o: Dictionary) -> String:
	return str(SORTES[str(o["sorte"])]["un"])


# =================================================================== les maillages

## (v22) La forme du moment : une pomme croquée (« b1 », « b2 »), le trognon (« t ») ; un gobelet vide, d'eau
static func _etat_forme(o: Dictionary) -> String:
	match str(o.get("sorte", "")):
		"pomme":
			var b: int = int(o.get("bouchees", 0))
			return "" if b <= 0 else ("t" if b >= BOUCHEES else "b%d" % b)
		"gobelet":
			return str(o.get("boisson", "jus"))
	return ""


func _maillage(sorte: String, variante: String, forme: String = "") -> Mesh:
	var cle: String = sorte + "_" + variante + "_" + forme
	if _maillages.has(cle):
		return _maillages[cle]
	var k := Kit.new()
	var I := Transform3D.IDENTITY
	match sorte:
		"livre":
			var cuir: String = "velours_" + (variante if variante in ["bleu", "pourpre", "vert"] else "pourpre")
			k.box(cuir, I, Vector3(0.17, 0.007, 0.24))
			k.box(cuir, I.translated(Vector3(0, 0.038, 0)), Vector3(0.17, 0.007, 0.24))
			k.box(cuir, I.translated(Vector3(-0.081, 0, 0)), Vector3(0.01, 0.045, 0.24))
			k.box("drap", I.translated(Vector3(0.004, 0.007, 0)), Vector3(0.158, 0.031, 0.228))
			k.box("or", I.translated(Vector3(-0.087, 0.012, 0)), Vector3(0.002, 0.02, 0.1))
			k.box("or", I.translated(Vector3(0, 0.045, 0)), Vector3(0.05, 0.001, 0.07))
		"parchemin":
			k.cyl("drap", Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.13, 0.022, 0)), 0.022, 0.022, 0.26, 10)
			k.cyl("velours_pourpre", Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.012, 0.022, 0)), 0.024, 0.024, 0.024, 10)
			k.cyl("potion_rouge", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0.022, 0.018)), 0.012, 0.012, 0.008, 8)
		"pomme":
			var m: String = "pomme_verte" if variante == "verte" else "pomme_rouge"
			if forme == "t":
				# (v22) le trognon : le cœur pâle, le haut et le bas de la peau, la queue
				k.cyl("cire", I.translated(Vector3(0, 0.012, 0)), 0.013, 0.011, 0.054, 10, false)
				k.cyl(m, I.translated(Vector3(0, 0.0, 0)), 0.026, 0.013, 0.014, 10)
				k.cyl(m, I.translated(Vector3(0, 0.064, 0)), 0.013, 0.024, 0.012, 10)
				k.cyl("bois", I.translated(Vector3(0, 0.076, 0)), 0.004, 0.003, 0.022, 4, false)
			else:
				_boule(k, m, Vector3(0, 0.039, 0), 0.042, 0.92)
				k.cyl("bois", I.translated(Vector3(0, 0.072, 0)), 0.004, 0.003, 0.022, 4, false)
				# (v22) les bouchées : la chair pâle, de côté (une, puis deux en face)
				if forme == "b1" or forme == "b2":
					for i in range(1 if forme == "b1" else 2):
						var cote: Vector3 = Vector3.RIGHT if i == 0 else Vector3.LEFT
						k.cyl("cire", Transform3D(Basis(Vector3.BACK, -PI * 0.5 * cote.x), Vector3(0, 0.039, 0) + cote * 0.03), 0.028, 0.028, 0.016, 10)
		"gobelet":
			k.cyl("or", I, 0.035, 0.03, 0.008, 12)
			k.cyl("or", I.translated(Vector3(0, 0.008, 0)), 0.008, 0.008, 0.06, 6, false)
			k.cyl("or", I.translated(Vector3(0, 0.068, 0)), 0.012, 0.042, 0.03, 12, false)
			k.cyl("or", I.translated(Vector3(0, 0.098, 0)), 0.042, 0.046, 0.07, 12, false)
			# (v22) ce qu'il y a dedans : le jus de mûre du dîner, l'eau de la fontaine, rien (le fond doré)
			if forme == "vide":
				k.cyl("or", I.translated(Vector3(0, 0.1, 0)), 0.041, 0.041, 0.002, 12)
			else:
				k.cyl("eau_fontaine" if forme == "eau" else "suie", I.translated(Vector3(0, 0.15, 0)), 0.04, 0.04, 0.002, 12)
		"fiole":
			var liq: String = "potion_" + (variante if variante in ["vert", "bleu", "rouge", "violet", "ambre"] else "bleu")
			_boule(k, liq, Vector3(0, 0.046, 0), 0.046, 1.0)
			k.cyl("verre", I.translated(Vector3(0, 0.084, 0)), 0.016, 0.013, 0.06, 10, false)
			k.cyl("bois", I.translated(Vector3(0, 0.14, 0)), 0.015, 0.017, 0.022, 8)
		"sablier":
			k.cyl("chene", I, 0.062, 0.062, 0.016, 12)
			k.cyl("chene", I.translated(Vector3(0, 0.164, 0)), 0.062, 0.062, 0.016, 12)
			k.cyl("verre", I.translated(Vector3(0, 0.016, 0)), 0.045, 0.008, 0.074, 12, false)
			k.cyl("verre", I.translated(Vector3(0, 0.09, 0)), 0.008, 0.045, 0.074, 12, false)
			k.cyl("paille", I.translated(Vector3(0, 0.016, 0)), 0.04, 0.012, 0.03, 10)
			for i in range(3):
				var a: float = TAU * i / 3.0
				k.cyl("chene", I.translated(Vector3(cos(a) * 0.052, 0.016, sin(a) * 0.052)), 0.006, 0.006, 0.148, 6, false)
		"rouage":
			k.cyl("bronze", I, 0.085, 0.085, 0.014, 24)
			k.cyl("bronze", I, 0.022, 0.022, 0.028, 12)
			for i in range(16):
				var a2: float = TAU * i / 16.0
				k.box("bronze", Transform3D(Basis(Vector3.UP, -a2), Vector3(cos(a2) * 0.093, 0, sin(a2) * 0.093)), Vector3(0.018, 0.014, 0.02))
			for i in range(4):
				var a3: float = TAU * i / 4.0 + 0.4
				k.box("suie", Transform3D(Basis(Vector3.UP, -a3), Vector3(cos(a3) * 0.05, 0.0, sin(a3) * 0.05)), Vector3(0.03, 0.0145, 0.028))
		"manivelle":
			# (v22) la manivelle du treuil de la herse : le carré qui s'emmanche, le bras, la poignée de bois
			k.box("fer", I, Vector3(0.09, 0.09, 0.09))
			k.box("fer", I.translated(Vector3(0.2, 0.025, 0)), Vector3(0.34, 0.04, 0.05))
			k.box("fer", I.translated(Vector3(0.36, 0.0, 0)), Vector3(0.05, 0.09, 0.06))
			k.cyl("bois", Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.39, 0.035, 0)), 0.024, 0.024, 0.14, 8)
			k.cyl("suie", Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.025, 0.045, 0)), 0.03, 0.03, 0.002, 8)
		"bougeoir":
			k.cyl("or", I, 0.07, 0.066, 0.012, 16)
			k.cyl("or", I.translated(Vector3(0, 0.012, 0)), 0.03, 0.022, 0.03, 10)
			k.box("or", I.translated(Vector3(0.08, 0.004, 0)), Vector3(0.05, 0.006, 0.016))
			k.cyl("or", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.11, 0.022, -0.008)), 0.017, 0.017, 0.016, 10, false)
			k.cyl("cire", I.translated(Vector3(0, 0.035, 0)), 0.02, 0.018, 0.1, 8)
			# la flamme (numéro 0 : elle brûle toujours)
			for d in [Vector3.RIGHT, Vector3.BACK]:
				var e: Vector3 = d * 0.025
				var p: Vector3 = Vector3(0, 0.137, 0)
				k.quad("flamme", I, p - e, p + e, p + e + Vector3(0, 0.1, 0), p - e + Vector3(0, 0.1, 0), d.cross(Vector3.UP),
					Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), Vector2(fposmod(float(liste.size()) * 0.37, 1.0), 0.0))
	var tmp: MeshInstance3D = k.commit("x")
	var mesh: Mesh = tmp.mesh
	tmp.free()
	_maillages[cle] = mesh
	return mesh


func _boule(k: RefCounted, m: String, c: Vector3, r: float, ecrase: float) -> void:
	var nl: int = 6
	var nm: int = 10
	for i in range(nl):
		var t0: float = PI * i / nl - PI * 0.5
		var t1: float = PI * (i + 1) / nl - PI * 0.5
		for j in range(nm):
			var p0: float = TAU * j / nm
			var p1: float = TAU * (j + 1) / nm
			var d := [Vector3(cos(t0) * cos(p0), sin(t0), cos(t0) * sin(p0)), Vector3(cos(t0) * cos(p1), sin(t0), cos(t0) * sin(p1)),
				Vector3(cos(t1) * cos(p1), sin(t1), cos(t1) * sin(p1)), Vector3(cos(t1) * cos(p0), sin(t1), cos(t1) * sin(p0))]
			var e: Array = []
			for q in d:
				e.append(Vector3(q.x, q.y * ecrase, q.z) * r)
			k.quad_smooth(m, Transform3D(Basis.IDENTITY, c), e[0], e[1], e[2], e[3], d[0], d[1], d[2], d[3])


# =================================================================== le jeu autour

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


func _dire(txt: String, s: float = 4.0) -> void:
	if objets != null and objets.has_method("say"):
		objets.say(txt, s)


func _sfx(nom: String, at: Variant = null) -> void:
	if main != null and main.has_method("sfx"):
		main.sfx(nom, at)


func _st() -> Dictionary:
	if ombrelac == null:
		return {}
	if not (ombrelac.state.get("mains") is Dictionary):
		ombrelac.state["mains"] = {}
	return ombrelac.state["mains"]


## Ce qui arrête un objet : le décor (calque 1), sans le joueur
func _exclus() -> Array:
	var ex: Array = []
	for nom in ["vr_body", "player"]:
		var b: Variant = main.get(nom) if main != null else null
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


# =================================================================== prendre

func tient() -> bool:
	return not tenu.is_empty()


## Prendre un objet posé (E, la gâchette, la poignée en VR) : il passe dans la main droite
func prendre(o: Dictionary, vr_main: bool = false) -> bool:
	if not tenu.is_empty() or str(o["etat"]) != "pose":
		return false
	var sac: Node = _sac()
	_arme = ""
	if sac != null and str(sac.get("equipped")) != "" and sac.has_method("equip_item"):
		_arme = str(sac.equipped)
		sac.equip_item("")
	# (v22) « remettre à sa place » : seulement s'il n'y était pas, ou une fois qu'on s'en est éloigné
	o["parti"] = (o["noeud"] as Node3D).global_position.distance_to((o["maison"] as Transform3D).origin) > 0.3
	o["etat"] = "main"
	tenu = o
	_charge = -1.0
	_accrocher(o, vr_main or _xr())
	_sfx("ramasse", (o["noeud"] as Node3D).global_position)
	var n: int = _compte("pris")
	if n == 1:
		_dire(("Tu prends %s. Relâche la poignée pour le poser ; lance-le d'un geste pour le jeter." if _xr() else
			"Tu prends %s. E : le poser devant toi. Tenir E puis lâcher : le lancer.") % nom(o), 6.0)
	elif str(o["sorte"]) in ["pomme", "gobelet"] and _compte("miam") == 1:
		_dire(("Porte-le à ta bouche pour y goûter." if _xr() else "Tu prends %s. E : y goûter (ou le poser, quand c'est fini). Tenir E puis lâcher : le lancer." % nom(o)), 6.0)
	return true


## La main qui tient l'objet : la main droite du héros (PC), la manette droite (VR)
func _accrocher(o: Dictionary, vr: bool) -> void:
	var n: Node3D = o["noeud"]
	var parent: Node3D = null
	var local := Transform3D.IDENTITY
	var h: float = float(SORTES[str(o["sorte"])]["h"])
	if vr and main != null and main.get("right_hand") is Node3D:
		parent = main.right_hand
		# (repère « grip » : -Z dans le poing) l'objet dans la paume, debout
		local = Transform3D(Basis.IDENTITY, Vector3(0.0, -0.02 - h * 0.5, -0.07))
	else:
		var hero: Node = _hero()
		var skel: Variant = hero.get("skel") if hero != null else null
		if skel is Skeleton3D:
			var att := BoneAttachment3D.new()
			att.name = "Objet_main_ombrelac"
			att.bone_name = "RightHand"
			(skel as Skeleton3D).add_child(att)
			var hold := Node3D.new()
			# (repère de l'os : y vers les doigts ; le squelette est en centimètres)
			hold.position = Vector3(1.5, 8.0, 3.5)
			hold.scale = Vector3.ONE * 100.0
			att.add_child(hold)
			parent = hold
			local = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, -h * 0.5, 0))
	if parent == null:
		# (sans corps : devant le joueur, à hauteur de main)
		parent = self
		local = Transform3D(Basis.IDENTITY, _joueur() + _regard() * 0.4 + Vector3(0, 0.9, 0))
	n.reparent(parent, false)
	n.transform = local
	o["accroche"] = parent


func _decrocher(o: Dictionary) -> Transform3D:
	var n: Node3D = o["noeud"]
	var gt: Transform3D = n.global_transform
	var att: Variant = o.get("accroche")
	n.reparent(self, false)
	n.global_transform = gt
	if att is Node and is_instance_valid(att) and att != self and att != (main.get("right_hand") if main != null else null):
		var haut: Node = (att as Node).get_parent()
		if haut is BoneAttachment3D:
			haut.queue_free()
	o.erase("accroche")
	return gt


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
	var yaw: float = atan2(_regard().x, _regard().z)
	(o["noeud"] as Node3D).global_transform = Transform3D(Basis(Vector3.UP, yaw), dep)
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
	var v: Vector3 = f * lerpf(3.5, 10.0, clampf(force, 0.0, 1.0)) + Vector3(0, lerpf(2.0, 3.6, clampf(force, 0.0, 1.0)), 0)
	_sfx("lancer", dep)
	_compte("lances")
	_lacher(o, v, Vector3(_rng.randf_range(-9, 9), _rng.randf_range(-6, 6), _rng.randf_range(-9, 9)))


## VR : la main s'ouvre ; l'objet part avec la vitesse de la main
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
		match str(o["etat"]):
			"vol":
				_voler(o, delta)
			"casse":
				o["t"] = float(o["t"]) + delta
				if float(o["t"]) > RETOUR_CASSE:
					remettre(o)
	if not tenu.is_empty() and not bool(tenu.get("parti", true)):
		var mo: Vector3 = (tenu["maison"] as Transform3D).origin
		var pj: Vector3 = _joueur()
		if Vector2(pj.x - mo.x, pj.z - mo.z).length() > PLACE + 0.6 or absf(pj.y - mo.y) > 3.0:
			tenu["parti"] = true
	if not tenu.is_empty():
		# emporté loin de l'île : il retourne à l'Académie
		var p: Vector3 = (tenu["noeud"] as Node3D).global_position
		if chateau != null and Vector2(p.x - chateau.global_position.x, p.z - chateau.global_position.z).length() > LOIN:
			var o2: Dictionary = tenu
			_decrocher(o2)
			tenu = {}
			_rendre_arme()
			remettre(o2)
			_dire("%s s'échappe de ta main et file vers l'Académie : il ne quitte pas l'île." % nom(o2).capitalize(), 5.0)
	if _xr():
		_vr_tick(delta)


func _process(delta: float) -> void:
	if main == null:
		return
	if _charge >= 0.0:
		_charge += delta
		if _charge > LANCER_MIN and not _dit_elan:
			_dit_elan = true
			_dire("Tu prends de l'élan… lâche E pour lancer.", 2.0)
	_t_save += delta
	if _t_save > 2.0:
		_t_save = 0.0
		_aube()


## Un objet en l'air : la pesanteur, les chocs (rebondir, glisser, s'arrêter, se briser)
func _voler(o: Dictionary, delta: float) -> void:
	var n: Node3D = o["noeud"]
	var r: float = float(SORTES[str(o["sorte"])]["r"])
	var v: Vector3 = o["v"]
	o["t"] = float(o["t"]) + delta
	v.y -= G * delta
	var p: Vector3 = n.global_position
	var pas: Vector3 = v * delta
	var lg: float = pas.length()
	var hit: Dictionary = {}
	if lg > 1e-5:
		hit = _rayon(p + Vector3(0, 0.02, 0), p + pas + pas / lg * r * 0.5)
	# (le dessous : posé sur rien, il tombe ; sous lui, il touche)
	if hit.is_empty():
		var bas: Dictionary = _rayon(p + Vector3(0, 0.05, 0), p + Vector3(0, minf(pas.y, 0.0) - 0.01, 0))
		if not bas.is_empty() and v.y <= 0.0:
			hit = bas
	_frole(o, p)
	if hit.is_empty():
		n.global_position = p + pas
		var w: Vector3 = o["w"]
		if w.length() > 0.01:
			n.global_basis = (Basis(w.normalized(), w.length() * delta) * n.global_basis).orthonormalized()
		o["v"] = v
		if float(o["t"]) > 8.0 or p.y < (o["maison"] as Transform3D).origin.y - 40.0:
			remettre(o)
		return
	var hn: Vector3 = hit["normal"]
	var hp: Vector3 = hit["position"]
	var vn: float = v.dot(hn)
	var choc: float = absf(vn)
	if bool(SORTES[str(o["sorte"])].get("fragile", false)) and v.length() > BRISE:
		_briser(o, hp)
		return
	if choc > 1.2:
		_sfx(str(SORTES[str(o["sorte"])]["son"]), hp)
	if hn.y > 0.6:
		# sur le sol, une table : on rebondit un peu, puis on s'arrête
		if choc < 1.6 or float(o["t"]) > 3.0:
			_arreter(o, hp)
			return
		v = v - hn * vn * 1.35
		v = Vector3(v.x * 0.55, v.y, v.z * 0.55)
		n.global_position = hp + hn * 0.01
	else:
		# un mur : il repart, plus lentement
		v = (v - hn * vn * 1.4) * 0.6
		n.global_position = hp + hn * (r + 0.01)
	o["w"] = (o["w"] as Vector3) * 0.6
	o["v"] = v


## Posé : debout sur ce qu'il a touché, tourné comme il est arrivé
func _arreter(o: Dictionary, p: Vector3) -> void:
	var n: Node3D = o["noeud"]
	var z: Vector3 = n.global_basis.z
	z.y = 0.0
	var yaw: float = atan2(z.x, z.z) if z.length() > 0.05 else 0.0
	n.global_transform = Transform3D(Basis(Vector3.UP, yaw), p)
	o["etat"] = "pose"
	o["v"] = Vector3.ZERO
	o["w"] = Vector3.ZERO
	_inscrire(o)
	_noter(o)


## L'invite (E : prendre) suit l'objet
func _inscrire(o: Dictionary) -> void:
	var ia: Variant = o.get("ia")
	if ia is Dictionary:
		var s: Vector3 = _sol_de((o["noeud"] as Node3D).global_position)
		(ia as Dictionary)["a"] = s
		(ia as Dictionary)["b"] = s


## Où il est (enregistré avec la partie, dans le repère du château) ; à sa place : rien à noter
func _noter(o: Dictionary) -> void:
	var st: Dictionary = _st()
	var n: Node3D = o["noeud"]
	var m: Transform3D = o["maison"]
	if n.global_position.distance_to(m.origin) < 0.05:
		st.erase(str(o["id"]))
		return
	var l: Vector3 = chateau.global_transform.affine_inverse() * n.global_position
	var z: Vector3 = n.global_basis.z
	st[str(o["id"])] = [snappedf(l.x, 0.001), snappedf(l.y, 0.001), snappedf(l.z, 0.001), snappedf(atan2(z.x, z.z), 0.01)]


func _briser(o: Dictionary, p: Vector3) -> void:
	var n: Node3D = o["noeud"]
	n.visible = false
	n.global_position = p
	o["etat"] = "casse"
	o["t"] = 0.0
	_sfx("jarre_casse", p)
	_eclats(p, str(o["variante"]))
	_dire("Crac ! La fiole se brise : l'élixir s'étale par terre en fumant. Maîtresse Alambic en a d'autres… elle reviendra sur sa paillasse.", 5.0)
	_compte("brises")
	_st().erase(str(o["id"]))


func _eclats(p: Vector3, variante: String) -> void:
	if not is_inside_tree():
		return
	var c := CPUParticles3D.new()
	c.one_shot = true
	c.amount = 24
	c.lifetime = 0.9
	c.explosiveness = 1.0
	c.direction = Vector3.UP
	c.spread = 70.0
	c.initial_velocity_min = 1.0
	c.initial_velocity_max = 2.6
	c.gravity = Vector3(0, -9.8, 0)
	c.scale_amount_min = 0.5
	c.scale_amount_max = 1.0
	var sm := SphereMesh.new()
	sm.radius = 0.012
	sm.height = 0.024
	var mat := StandardMaterial3D.new()
	mat.albedo_color = {"vert": Color(0.4, 1.0, 0.5), "rouge": Color(1.0, 0.3, 0.3), "violet": Color(0.8, 0.4, 1.0)}.get(variante, Color(0.4, 0.7, 1.0))
	mat.emission_enabled = true
	mat.emission = mat.albedo_color * 0.6
	sm.material = mat
	c.mesh = sm
	add_child(c)
	c.global_position = p + Vector3(0, 0.05, 0)
	c.emitting = true
	get_tree().create_timer(2.0).timeout.connect(c.queue_free)


## Un objet lancé qui frôle un habitant de l'Académie : il proteste (une fois par lancer)
func _frole(o: Dictionary, p: Vector3) -> void:
	if vie == null or (o["v"] as Vector3).length() < 2.5:
		return
	var deja: Dictionary = o.get("frole", {})
	var hab: Array = vie.get("habitants") if vie.get("habitants") is Array else []
	for npc in hab:
		if not is_instance_valid(npc) or deja.has(npc.get_instance_id()):
			continue
		var q: Vector3 = (npc as Node3D).global_position
		if absf(p.y - q.y - 1.0) < 1.1 and Vector2(p.x - q.x, p.z - q.z).length() < 0.7:
			deja[npc.get_instance_id()] = true
			o["frole"] = deja
			protestes += 1
			if npc.has_method("say_bubble"):
				var l: Array = ["Hé ! On ne lance pas les affaires de l'Académie !", "Aïe ! Ça va pas, non ?", "Attention, voyons !",
					"Ouh là ! J'ai senti le vent passer.", "Si la Rectrice te voit faire ça…"]
				npc.say_bubble(str(l[_rng.randi() % l.size()]), 3.0)


## Remettre un objet à sa place (une fiole brisée, l'aube, un objet perdu)
func remettre(o: Dictionary) -> void:
	if is_same(tenu, o):
		_decrocher(o)
		tenu = {}
		_rendre_arme()
	var n: Node3D = o["noeud"]
	if n.get_parent() != self:
		n.reparent(self, false)
	n.global_transform = o["maison"]
	n.visible = true
	o["etat"] = "pose"
	o["v"] = Vector3.ZERO
	o["w"] = Vector3.ZERO
	o["t"] = 0.0
	_inscrire(o)
	_st().erase(str(o["id"]))


## Chaque matin à l'aube, Mère Fournil range : tout ce qui n'est pas à sa place y retourne (sauf ce qu'on tient)
func _aube() -> void:
	var tps: Variant = main.get("temps_v56") if main != null else null
	if tps == null:
		return
	var h: float = float(tps.hour)
	var j: int = int(tps.day_count)
	if h < 5.0 or h > 6.0 or j == _aube_jour:
		return
	_aube_jour = j
	for o in liste:
		if is_same(o, tenu) or str(o["etat"]) in ["vol", "fixe"]:
			continue
		if (o["noeud"] as Node3D).global_position.distance_to((o["maison"] as Transform3D).origin) > 0.05 or str(o["etat"]) == "casse":
			remettre(o)
		# (v22) une pomme neuve, un gobelet plein
		_renouveler(o)


func _compte(cle: String) -> int:
	var st: Dictionary = _st()
	var c: Dictionary = st.get("_comptes", {}) if st.get("_comptes") is Dictionary else {}
	c[cle] = int(c.get(cle, 0)) + 1
	st["_comptes"] = c
	return int(c[cle])


# =================================================================== PC : la touche E

## E quand on tient un objet (objets_ombrelac.gd nous le passe d'abord) : tapé, on pose ; tenu, on lance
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
			geste()
		else:
			lancer((c - LANCER_MIN) / (LANCER_MAX - LANCER_MIN))
	return true


## L'invite pendant qu'on tient quelque chose (v22 : ce qu'on peut en faire d'abord)
func invite_pc() -> String:
	var a: Dictionary = action_courante()
	if not a.is_empty():
		return "E : %s (tenir E : lancer)" % str(a["verbe"])
	return "E : poser %s (tenir E : lancer)" % nom(tenu)


func invite_vr() -> String:
	var a: Dictionary = action_courante()
	if not a.is_empty():
		return "Gâchette : %s · poignée relâchée : poser" % str(a["verbe"])
	return "Poignée relâchée : poser %s (d'un geste : le lancer)" % nom(tenu)


# =================================================================== (v22) se servir de ce qu'on tient

## Ce que E tapé (la gâchette) fera de l'objet tenu : {verbe, call} ; {} : le poser
func action_courante() -> Dictionary:
	if tenu.is_empty():
		return {}
	var o: Dictionary = tenu
	var me = self
	# devant quelque chose qui sert avec (la fontaine, une bougie éteinte, le treuil…)
	if objets != null and objets.has_method("cherche_avec"):
		var av: Dictionary = objets.cherche_avec(_joueur(), o)
		if not av.is_empty():
			return {"verbe": objets.verbe_avec(av, o), "call": func(): (av["call_avec"] as Callable).call(o)}
	# près de sa place
	if pres_de_sa_place(o):
		return {"verbe": "remettre %s à sa place" % nom(o), "call": func(): me.remettre_en_place(o)}
	if str(o["sorte"]) == "pomme" and int(o.get("bouchees", 0)) < BOUCHEES:
		return {"verbe": "croquer la pomme", "call": func(): me.croquer(o)}
	if str(o["sorte"]) == "gobelet" and str(o.get("boisson", "")) in ["jus", "eau"]:
		return {"verbe": "boire " + ("l'eau fraîche" if str(o["boisson"]) == "eau" else "le jus de mûre"), "call": func(): me.boire(o)}
	return {}


## E tapé, la gâchette : se servir de l'objet tenu, ou le poser
func geste() -> void:
	var a: Dictionary = action_courante()
	if a.is_empty():
		poser()
	else:
		(a["call"] as Callable).call()


## Le joueur est près de la place de l'objet (et il n'y est pas déjà)
func pres_de_sa_place(o: Dictionary) -> bool:
	if bool(o.get("sans_place", false)) or not bool(o.get("parti", true)):
		return false
	var m: Vector3 = _sol_de((o["maison"] as Transform3D).origin)
	var p: Vector3 = _joueur()
	var dy: float = p.y - m.y
	return dy > -0.6 and dy < 2.6 and Vector2(p.x - m.x, p.z - m.z).length() < PLACE


## Le remettre à sa place, comme il était (E près de sa place)
func remettre_en_place(o: Dictionary) -> void:
	if not is_same(o, tenu):
		return
	var at: Vector3 = (o["maison"] as Transform3D).origin
	remettre(o)
	_sfx(str(SORTES[str(o["sorte"])]["son"]), at)
	if _compte("ranges") == 1:
		_dire("Tu remets %s exactement à sa place. Mère Fournil n'aura rien à ranger demain matin." % nom(o), 5.0)


func _hero_soigne(n: int) -> bool:
	var h: Node = _hero()
	if h != null and h.has_method("heal"):
		return bool(h.heal(n))
	return false


## Croquer la pomme qu'on tient : une bouchée (un demi-cœur) ; à la troisième, il reste le trognon
func croquer(o: Dictionary) -> void:
	if str(o["sorte"]) != "pomme" or int(o.get("bouchees", 0)) >= BOUCHEES:
		return
	o["bouchees"] = int(o.get("bouchees", 0)) + 1
	_reforme(o)
	_noter_conso(o)
	_hero_soigne(SOIN_BOUCHEE)
	_sfx("manger", (o["noeud"] as Node3D).global_position)
	var n: int = _compte("bouchees")
	if int(o["bouchees"]) >= BOUCHEES:
		_dire("Croc ! Il ne reste que le trognon. (Les pommes des vergers d'Ombrelac : sucrées, un peu acides. Mère Fournil en remet chaque matin.)" if _compte("pommes") == 1 else "Croc ! Il ne reste que le trognon.", 5.0)
	elif n == 1:
		_dire("Croc ! Elle est croquante, juste ce qu'il faut. (Un demi-cœur par bouchée.)", 4.0)


## Boire ce qu'il y a dans le gobelet qu'on tient (un cœur)
func boire(o: Dictionary) -> void:
	if str(o["sorte"]) != "gobelet" or not (str(o.get("boisson", "")) in ["jus", "eau"]):
		return
	var eau: bool = str(o["boisson"]) == "eau"
	o["boisson"] = "vide"
	_reforme(o)
	_noter_conso(o)
	_hero_soigne(SOIN_GORGEE)
	_sfx("boire", (o["noeud"] as Node3D).global_position)
	var n: int = _compte("gorgees")
	if eau:
		_dire("L'eau de la fontaine du cloître : glacée, et elle a un petit goût de pierre et de menthe. Ça réveille.", 4.0)
	elif n == 1:
		_dire("Du jus de mûre des falaises, épais et sucré. Tu as maintenant une moustache violette. (Un cœur.)", 5.0)
	else:
		_dire("Glou… Le gobelet est vide. (La fontaine du cloître peut le remplir.)", 3.5)


## Remplir le gobelet tenu (à la fontaine) : « eau »
func remplir(o: Dictionary, quoi: String = "eau") -> void:
	if str(o["sorte"]) != "gobelet":
		return
	o["boisson"] = quoi
	_reforme(o)
	_noter_conso(o)
	_sfx("plouf", (o["noeud"] as Node3D).global_position)
	if _compte("remplis") == 1:
		_dire("Tu plonges le gobelet dans le bassin : il ressort plein d'une eau claire et froide. (E : la boire.)", 4.0)


## La forme de l'objet suit son état (la pomme croquée, le gobelet vide)
func _reforme(o: Dictionary) -> void:
	var mi: Variant = (o["noeud"] as Node3D).get_node_or_null("Maillage")
	if mi is MeshInstance3D:
		(mi as MeshInstance3D).mesh = _maillage(str(o["sorte"]), str(o["variante"]), _etat_forme(o))


func _noter_conso(o: Dictionary) -> void:
	var st: Dictionary = _st()
	var c: Dictionary = st.get("_conso", {}) if st.get("_conso") is Dictionary else {}
	if int(o.get("bouchees", 0)) == 0 and str(o.get("boisson", "")) in ["", "jus"]:
		c.erase(str(o["id"]))
	else:
		c[str(o["id"])] = [int(o.get("bouchees", 0)), str(o.get("boisson", ""))]
	st["_conso"] = c


## Une pomme neuve, un gobelet plein (l'aube)
func _renouveler(o: Dictionary) -> void:
	if int(o.get("bouchees", 0)) == 0 and str(o.get("boisson", "")) in ["", "jus"]:
		return
	o["bouchees"] = 0
	o["boisson"] = "jus" if str(o["sorte"]) == "gobelet" else ""
	_reforme(o)
	_noter_conso(o)


# =================================================================== VR : la main droite

func _vr_tick(delta: float) -> void:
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
	# (v22) l'objet porté à la bouche : on croque la pomme, on boit le gobelet
	_t_bouche += delta
	if not tenu.is_empty() and _t_bouche > 0.9 and main.get("xr_camera") is Node3D:
		var cam: Node3D = main.xr_camera
		var bouche: Vector3 = cam.global_position - cam.global_basis.y * 0.09 - cam.global_basis.z * 0.05
		var obj: Vector3 = (tenu["noeud"] as Node3D).global_position + Vector3(0, float(SORTES[str(tenu["sorte"])]["h"]) * 0.6, 0)
		if obj.distance_to(bouche) < BOUCHE:
			var o3: Dictionary = tenu
			if str(o3["sorte"]) == "pomme" and int(o3.get("bouchees", 0)) < BOUCHEES:
				_t_bouche = 0.0
				croquer(o3)
			elif str(o3["sorte"]) == "gobelet" and str(o3.get("boisson", "")) in ["jus", "eau"]:
				_t_bouche = 0.0
				boire(o3)
	# (tant qu'on tient l'objet, la poignée droite n'ouvre pas la roue des armes)
	if not tenu.is_empty() and serre:
		var roue: Variant = main.get("roue_armes_v220")
		if roue is Object and (roue as Object).get("_poignee_muette") != null:
			(roue as Object).set("_poignee_muette", true)


## L'objet posé le plus proche de la main (à moins de PORTEE_MAIN de son milieu), ou {}
func pres_de_la_main(hp: Vector3) -> Dictionary:
	var best: Dictionary = {}
	var bd: float = PORTEE_MAIN
	for o in liste:
		if str(o["etat"]) != "pose":
			continue
		var n: Node3D = o["noeud"]
		var m: Vector3 = n.global_position + Vector3(0, float(SORTES[str(o["sorte"])]["h"]) * 0.5, 0)
		var d: float = m.distance_to(hp)
		if d < bd:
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


# =================================================================== la partie

func apres_chargement() -> void:
	if not tenu.is_empty():
		var o: Dictionary = tenu
		_decrocher(o)
		tenu = {}
		_arme = ""
	_charge = -1.0
	var st: Dictionary = _st()
	var xf: Transform3D = chateau.global_transform
	for o in liste:
		var n: Node3D = o["noeud"]
		n.visible = true
		o["etat"] = "pose"
		o["v"] = Vector3.ZERO
		var e: Variant = st.get(str(o["id"]))
		if e is Array and (e as Array).size() >= 4:
			n.global_transform = Transform3D(Basis(Vector3.UP, float(e[3])), xf * Vector3(float(e[0]), float(e[1]), float(e[2])))
		else:
			n.global_transform = o["maison"]
		_inscrire(o)
		# (v22) les pommes croquées, les gobelets bus ou remplis
		var cs: Dictionary = st.get("_conso", {}) if st.get("_conso") is Dictionary else {}
		var c: Variant = cs.get(str(o["id"]))
		o["bouchees"] = int(c[0]) if c is Array and (c as Array).size() >= 2 else 0
		o["boisson"] = str(c[1]) if c is Array and (c as Array).size() >= 2 else ("jus" if str(o["sorte"]) == "gobelet" else "")
		_reforme(o)


## (v22) L'objet n'est plus à prendre : il a trouvé sa place pour de bon (la manivelle, sur l'axe du treuil)
func fixer(o: Dictionary) -> void:
	if o.is_empty():
		return
	if is_same(tenu, o):
		_decrocher(o)
		tenu = {}
		_charge = -1.0
		_rendre_arme()
	o["etat"] = "fixe"
	var n: Node3D = o["noeud"]
	n.visible = false
	var ia: Variant = o.get("ia")
	if ia is Dictionary:
		(ia as Dictionary)["a"] = Vector3(0, -9999, 0)
		(ia as Dictionary)["b"] = Vector3(0, -9999, 0)
	_st().erase(str(o["id"]))


## Un objet par son identifiant (ou {})
func par_id(id: String) -> Dictionary:
	for o in liste:
		if str(o["id"]) == id:
			return o
	return {}


func nombre(sorte: String) -> int:
	return liste.filter(func(o): return str(o["sorte"]) == sorte).size()
