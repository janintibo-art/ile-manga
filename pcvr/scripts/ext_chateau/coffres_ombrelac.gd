extends Node3D
## Extension « Le Château d'Ombrelac » (v21) : ce qui s'ouvre.
##  - Les douze malles au pied des lits des dortoirs : le couvercle bombé se soulève (E, la gâchette) ;
##    dedans, les affaires de l'élève, et ce qu'on y découvre (chaque malle la sienne).
##  - Les huit tables de chevet des dortoirs : leur tiroir glisse vers l'allée ; dedans, une lettre, une
##    pièce, parfois un biscuit avec un mot « Sers-toi ! ».
##  - Le tiroir du Recteur (le bureau, en haut de la Grosse Tour), les deux coffres d'archives de la Salle
##    des Reliques, le coffre aux pièces de rechange de la Salle de l'Horloge, et (v19) les coffres
##    ferrés du Scriptorium d'Ermengarde et de l'Atelier d'Aubin : de quoi lire, et quelques trouvailles
##    (des pièces d'or chez les Fondateurs, un biscuit-engrenage chez Maître Rouage), une seule fois.
##  - E ouvre, E referme. Ce qu'on a déjà trouvé, et ce qui est resté ouvert : ombrelac.state["coffres"].
## Les pièces qui bougent sont dessinées à part par les intérieurs (interieurs_ombrelac.gd, _ouvrable).

const DUREE: float = 0.55                 # s : le temps d'ouvrir ou de fermer

const NOMS := {"malle": ["la malle", "ouvrir la malle", "refermer la malle"], "tiroir": ["le tiroir", "ouvrir le tiroir", "refermer le tiroir"],
	"coffre": ["le coffre", "ouvrir le coffre", "refermer le coffre"]}
const PORTEES := {"malle": 1.05, "tiroir": 0.95, "coffre": 1.15}

## Ce qu'on trouve dans les malles des élèves (une par malle, dans l'ordre où elles sont construites)
const MALLES := [
	"Des chaussettes dépareillées (une bleue, une à rayures), une écharpe de l'Aube et un caillou du lac, rangé dans du coton comme un trésor.",
	"Un uniforme plié au carré, si parfaitement qu'on n'ose pas y toucher. Sur le dessus, une étiquette : « Ne pas déranger. Merci. »",
	"Un fouillis : des parchemins froissés, une baguette d'entraînement mâchonnée au bout, et une chouette en peluche qui a beaucoup vécu.",
	"Des livres de géométrie, cornés à chaque page. Entre deux pages, une fleur séchée de la Fougère du cloître.",
	"Un herbier, épais comme un dictionnaire. Chaque plante a son étiquette, de la main appliquée d'un élève qui veut devenir jardinier.",
	"Une boîte à musique cabossée. Tu tournes la manivelle : trois notes, puis un cliquetis. Elle a dû tomber de très haut.",
	"Une cape pourpre trop grande, sûrement héritée d'un grand frère, et un carnet où quelqu'un s'entraîne à signer « Préfet ».",
	"Une collection de plumes de chouette, rangées de la plus petite à la plus grande. Minerve en a perdu beaucoup, on dirait.",
	"Des lettres de chez soi, attachées par un ruban. Tu n'en lis aucune : ça ne se fait pas.",
	"Un télescope en carton, fait maison, et une carte du ciel où une étoile est entourée trois fois : « la mienne ».",
	"Des bonbons à la réglisse, cachés sous un pull. Le papier dit : « Pour les soirs où le dortoir est trop calme. »",
	"Un jeu d'échecs de voyage. Il manque la reine blanche : à sa place, un bouton de manteau.",
]
## Les tiroirs des tables de chevet : [ce qu'on y trouve, un cadeau (id, nombre) ou rien]
const CHEVETS := [
	["Une lettre qui commence par « Ma chère petite étoile », et un dessin du château fait à six ans.", []],
	["Un biscuit lunaire, avec un mot : « Sers-toi ! (Pas plus d'un.) — Barnabé ». Tu en prends un.", ["biscuit_lunaire", 1]],
	["Une bougie de rechange, des allumettes et un horaire des cours, annoté de petites lunes aux heures de géométrie.", []],
	["Une pièce d'argent ancienne, percée d'un trou, au bout d'un lacet. Un porte-bonheur : tu la laisses où elle est.", []],
	["Un carnet de rêves. La dernière page : « J'ai rêvé que l'Horloge sonnait treize coups. »", []],
	["Deux biscuits lunaires et un mot : « Pour qui passera par là. — Sidonie ». Tu en prends un.", ["biscuit_lunaire", 1]],
	["Un sifflet de bois en forme d'oiseau. Tu souffles dedans : on dirait Minerve.", []],
	["Un mouchoir brodé d'un M, et dedans, soigneusement plié, un trèfle à quatre feuilles.", []],
]
## Les autres : [ce qu'on y trouve, cadeau (id, nombre, …)]
const AUTRES := {
	"recteur": ["Le tiroir de la Rectrice : son carnet de notes (« Lison : peut mieux faire en dortoir, ou plutôt moins bien »), un sceau de rechange, et une boîte de chocolats presque vide. Tu en prends un : elle ne comptera pas.", ["chocolat_chaud", 1]],
	"archives": ["Des rouleaux d'archives : les registres de l'Académie, siècle après siècle. Les élèves, les maîtres, et dans la marge, d'une écriture ancienne : « M., E., G., A. — ici, tout a commencé. »", []],
	"horloge": ["Les pièces de rechange de Maître Rouage : des ressorts, des roues dentées rangées par taille, une clé de remontage longue comme le bras… et sa boîte à biscuits. Tu en prends un.", ["biscuit_engrenage", 1]],
	"scriptorium": ["Le coffre d'Ermengarde : des registres vierges, des plumes taillées d'avance, et une bourse. « Pour le premier qui saura lire mes registres. » Cinq pièces d'or.", ["piece_or", 5]],
	# (v22) le coffre de Barthélemy Herse, dans la Chambre de la Herse
	"herse": ["Le coffre de Barthélemy : des chemises raccommodées, une paire de bottes fourrées, un almanach de l'an du Grand Hiver, une petite lanterne d'enfant… et, dans une chaussette, les économies d'un portier. Quatre pièces d'or.", ["piece_or", 4]],
	"atelier": ["Le coffre d'Aubin : des lentilles polies une à une, un compas de cuivre, et quelques pièces enveloppées dans un chiffon. Trois pièces d'or.", ["piece_or", 3]],
}

var main: Node
var ombrelac: Node
var chateau: Node3D
var objets: Node
var liste: Array = []          # {n, sorte, pivot, base (Transform3D local), ouvert, t (0 fermé … 1 ouvert), angle, glisse, contenu, cle, i}
var _bouge: bool = false


# =================================================================== construire

func build(the_main: Node, the_ombrelac: Node, the_chateau: Node3D, the_objets: Node) -> void:
	main = the_main
	ombrelac = the_ombrelac
	chateau = the_chateau
	objets = the_objets
	name = "Ombrelac_coffres"
	var xf: Transform3D = chateau.global_transform if chateau.is_inside_tree() else chateau.transform
	var compte: Dictionary = {}
	for b in chateau.get_children():
		var ov: Variant = b.get("ouvrables")
		if not (ov is Array):
			continue
		for o0 in ov:
			var o: Dictionary = (o0 as Dictionary).duplicate()
			var c: String = str(o.get("contenu", ""))
			o["i"] = int(compte.get(c, 0))
			compte[c] = int(o["i"]) + 1
			o["n"] = liste.size()
			o["cle"] = "%s_%d" % [c, int(o["i"])]
			o["base"] = (o["pivot"] as Node3D).transform
			o["ouvert"] = false
			o["t"] = 0.0
			# un couvercle : de quel côté tourner pour que le devant se lève
			if o.has("angle"):
				var ax: Vector3 = o["axe"]
				var av: Vector3 = (o["avant"] as Vector3) - (o["charniere"] as Vector3)
				var a: float = float(o["angle"])
				if (Basis(ax, a) * av).y < (Basis(ax, -a) * av).y:
					o["angle"] = -a
			liste.append(o)
			var me = self
			var la: Vector3 = xf * (o["a"] as Vector3)
			var face: Vector3 = (xf.basis * (o["face"] as Vector3)) if (o["face"] as Vector3).length() > 0.01 else Vector3.ZERO
			if objets != null and objets.has_method("ajouter"):
				objets.ajouter({"id": "omo_%d" % int(o["n"]), "a": la, "face": face, "portee": float(PORTEES.get(str(o["sorte"]), 1.0)),
					"prio": -0.1, "verbe": func(): return me.verbe(o), "call": func(): me.basculer(o)})


func verbe(o: Dictionary) -> String:
	var nm: Array = NOMS.get(str(o["sorte"]), NOMS["coffre"])
	return str(nm[2]) if bool(o["ouvert"]) else str(nm[1])


func basculer(o: Dictionary) -> void:
	if bool(o["ouvert"]):
		fermer(o)
	else:
		ouvrir(o)


func ouvrir(o: Dictionary, bruit: bool = true) -> void:
	if bool(o["ouvert"]):
		return
	o["ouvert"] = true
	_bouge = true
	if bruit:
		var p: Vector3 = (o["pivot"] as Node3D).global_position
		_sfx("coffre" if str(o["sorte"]) != "tiroir" else "pierre_glisse", p)
		_trouver(o)
	_noter()


func fermer(o: Dictionary, bruit: bool = true) -> void:
	if not bool(o["ouvert"]):
		return
	o["ouvert"] = false
	_bouge = true
	if bruit:
		_sfx("porte_ferme" if str(o["sorte"]) != "tiroir" else "pierre_glisse", (o["pivot"] as Node3D).global_position)
	_noter()


## Ce qu'il y a dedans (le cadeau, une seule fois)
func _trouver(o: Dictionary) -> void:
	var c: String = str(o.get("contenu", ""))
	var i: int = int(o["i"])
	var txt: String = ""
	var don: Array = []
	match c:
		"malle":
			txt = str(MALLES[i % MALLES.size()])
		"chevet":
			var e: Array = CHEVETS[i % CHEVETS.size()]
			txt = str(e[0])
			don = e[1]
		_:
			if AUTRES.has(c):
				txt = str(AUTRES[c][0])
				don = AUTRES[c][1]
	var st: Dictionary = _st()
	var vus: Array = st["fouilles"]
	var premiere: bool = not vus.has(str(o["cle"]))
	if premiere:
		vus.append(str(o["cle"]))
	if not premiere:
		# (déjà fouillé : on ne reprend rien ; on se souvient de ce qu'il y avait)
		if not don.is_empty():
			txt = txt.split(".")[0] + "."
		don = []
	if not don.is_empty():
		var inv: Node = main.get("inventory_v28") if main != null else null
		if inv != null and inv.has_method("add"):
			inv.add(str(don[0]), int(don[1]))
			_sfx("coffre_pieces" if str(don[0]) == "piece_or" else "ramasse")
	if txt != "":
		_dire(txt, 9.0)


func _st() -> Dictionary:
	if ombrelac == null:
		return {"ouverts": [], "fouilles": []}
	var s: Variant = ombrelac.state.get("coffres")
	if not (s is Dictionary):
		s = {}
		ombrelac.state["coffres"] = s
	if not ((s as Dictionary).get("ouverts") is Array):
		s["ouverts"] = []
	if not ((s as Dictionary).get("fouilles") is Array):
		s["fouilles"] = []
	return s


func _noter() -> void:
	var l: Array = []
	for o in liste:
		if bool(o["ouvert"]):
			l.append(str(o["cle"]))
	_st()["ouverts"] = l


# =================================================================== chaque image

func _process(delta: float) -> void:
	if not _bouge:
		return
	_bouge = false
	for o in liste:
		var cible: float = 1.0 if bool(o["ouvert"]) else 0.0
		var t0: float = o["t"]
		if t0 == cible:
			continue
		o["t"] = move_toward(t0, cible, delta / DUREE)
		_poser(o)
		if float(o["t"]) != cible:
			_bouge = true


## Le couvercle (ou le tiroir) à sa place : t = 0 fermé, 1 ouvert (un peu de ressort au bout)
func _poser(o: Dictionary) -> void:
	var t: float = float(o["t"])
	var e: float = t * t * (3.0 - 2.0 * t)
	var base: Transform3D = o["base"]
	var pivot: Node3D = o["pivot"]
	if o.has("glisse"):
		var ax: Vector3 = o["axe"]
		pivot.transform = Transform3D(base.basis, base.origin + ax * float(o["glisse"]) * e)
	else:
		pivot.transform = Transform3D(Basis(o["axe"] as Vector3, float(o["angle"]) * e) * base.basis, base.origin)


func _dire(txt: String, s: float = 4.0) -> void:
	if objets != null and objets.has_method("say"):
		objets.say(txt, s)


func _sfx(nom: String, at: Variant = null) -> void:
	if main != null and main.has_method("sfx"):
		main.sfx(nom, at)


# =================================================================== la partie

func apres_chargement() -> void:
	var ouverts: Array = _st()["ouverts"]
	for o in liste:
		o["ouvert"] = ouverts.has(str(o["cle"]))
		o["t"] = 1.0 if bool(o["ouvert"]) else 0.0
		_poser(o)


func nombre(sorte: String) -> int:
	return liste.filter(func(o): return str(o["sorte"]) == sorte).size()


func par_contenu(contenu: String, i: int = 0) -> Dictionary:
	for o in liste:
		if str(o.get("contenu", "")) == contenu and int(o["i"]) == i:
			return o
	return {}
