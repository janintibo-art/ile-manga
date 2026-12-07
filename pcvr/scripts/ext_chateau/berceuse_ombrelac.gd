extends Node3D
## Extension « Le Château d'Ombrelac » (v22) : la quête « La Berceuse de la Herse » (chez Lison).
##  - Lison, de l'Aube, entend la nuit une boîte à musique sous la Porte du Viaduc : c'est la berceuse que lui
##    chantait sa grand-mère. Personne ne la croit. On va écouter, la nuit, dans le passage de la porte : la
##    musique tombe de la voûte.
##  - Gaspard Herse, le portier, raconte : au-dessus de la porte, il y avait la Chambre de la Herse, où vivait
##    Barthélemy Herse, le premier portier, avec sa fille Lisette. Le Grand Hiver a gelé la herse à mi-hauteur ;
##    l'horloger d'alors a emporté la manivelle du treuil pour la réparer, et l'on a muré la chambre.
##  - La manivelle est restée dans les rechanges de l'horloge (le coffre de la Salle des Poids) : on la prend
##    (mains_ombrelac.gd), on l'emmanche sur l'axe du treuil, dans le passage, on la tourne : la herse remonte,
##    l'assommoir s'ouvre, l'échelle descend (herse_ombrelac.gd). En haut : la boîte à musique de Lisette. On la
##    remonte ; à la fin de la berceuse, le tiroir secret, la lettre de Barthélemy.
##  - On raconte tout à Lison… Lisette était l'arrière-grand-mère de sa grand-mère. Et Gaspard, alors ?
## Les étapes se déduisent de ce qu'on a fait (on peut avoir trouvé la manivelle avant de parler à Lison).
## La nuit, tant que personne n'a lu la lettre, la berceuse joue au-dessus de la porte.
## L'état : ombrelac.state["berceuse"] (la chambre : ombrelac.state["herse"]).

const Herse = preload("res://scripts/ext_chateau/herse_ombrelac.gd")
const Societe = preload("res://scripts/pnj/societe_v65.gd")

const QUI := "lison_om"
const TITRE := "La Berceuse de la Herse"
const RECOMPENSE := [["piece_or", 4], ["biscuit_lunaire", 2]]
const MUSIQUE_PAS: float = 24.0          # s : la nuit, la berceuse revient toutes les tant de secondes
const MUSIQUE_LOIN: float = 22.0         # m : on l'entend de tant (autour de la porte)

const ETAPES := ["Écouter, la nuit, la musique sous la Porte du Viaduc",
	"Demander à Gaspard Herse, le portier, ce qu'il y a au-dessus de la porte",
	"Trouver la manivelle du treuil, dans les rechanges de l'horloge (le coffre de la Salle des Poids)",
	"Emmancher la manivelle sur l'axe du treuil, dans le passage de la porte",
	"Tourner la manivelle pour lever la herse tout en haut (%d / 6)",
	"Monter à l'échelle de corde, jusqu'à la Chambre de la Herse",
	"Remonter la boîte à musique de Lisette",
	"Tout raconter à Lison"]
const RAPPELS := ["La nuit, sous la Porte du Viaduc. Plante-toi au milieu du passage et écoute. Tu verras. Enfin, tu entendras.",
	"Gaspard sait tout ce qu'il y a dans cette porte. C'est son nom, après tout : Herse !",
	"Une manivelle chez Maître Rouage ? Il garde tout. Même les bouts de ficelle. Surtout les bouts de ficelle.",
	"Tu l'as ? Alors, au mur du passage : Gaspard a dit qu'il y a un axe carré. Ça doit s'emboîter.",
	"Tourne ! Encore ! J'entends les chaînes d'ici !",
	"Une échelle ? Monte ! Moi, je garde le passage. (Le règlement interdit aux élèves de grimper aux échelles. Ombeline me l'a dit trois fois.)",
	"Une boîte à musique… Remonte-la. S'il te plaît.",
	"Alors ? Raconte !"]

var main: Node
var ombrelac: Node
var chateau: Node3D
var vie: Node
var objets: Node
var mains: Node
var coffres: Node
var herse: Node                         # herse_ombrelac.gd
var manivelle_o: Dictionary = {}        # la manivelle (un objet de mains_ombrelac.gd)
var _coffre: Dictionary = {}            # le coffre aux rechanges de l'horloge (coffres_ombrelac.gd)
var _t: float = 0.0
var _t_musique: float = 8.0
var _dans_passage: float = 0.0
var _coffre_vu: bool = false
var musiques: int = 0                   # (pour les tests) combien de fois la berceuse a joué la nuit


func build(the_main: Node, the_ombrelac: Node, the_chateau: Node3D, the_vie: Node, the_objets: Node, the_mains: Node, the_coffres: Node, the_herse: Node) -> void:
	main = the_main
	ombrelac = the_ombrelac
	chateau = the_chateau
	vie = the_vie
	objets = the_objets
	mains = the_mains
	coffres = the_coffres
	herse = the_herse
	name = "Ombrelac_berceuse"
	if herse != null:
		herse.set("quete", self)
	var q: Node = ombrelac.get("quetes") if ombrelac != null else null
	if q != null:
		q.set("berceuse", self)
	_manivelle()


## La manivelle du treuil : au fond du coffre aux rechanges de l'horloge (on ne la voit, on ne la prend que coffre ouvert)
func _manivelle() -> void:
	if coffres == null or mains == null or not mains.has_method("ajouter_portable"):
		return
	for o in coffres.liste:
		if str(o.get("cle", "")) == "horloge_0":
			_coffre = o
	if _coffre.is_empty():
		return
	var xf: Transform3D = chateau.global_transform if chateau.is_inside_tree() else chateau.transform
	var ch: Vector3 = _coffre["charniere"]
	var av: Vector3 = _coffre["avant"]
	var c: Vector3 = (ch + av) * 0.5 + Vector3(0, 0.004, 0)      # posée sur le fond (la doublure, au niveau des charnières)
	var dir: Vector3 = (av - ch)
	var yaw: float = atan2(dir.x, dir.z) + PI * 0.5
	var me = self
	manivelle_o = mains.ajouter_portable("manivelle", xf * Transform3D(Basis(Vector3.UP, yaw), c + Vector3(-0.08, 0, 0)), "horloge",
		func(): return me._coffre_ouvert())


func _coffre_ouvert() -> bool:
	return not _coffre.is_empty() and bool(_coffre.get("ouvert", false))


# =================================================================== l'état

func st() -> Dictionary:
	if ombrelac == null:
		return {}
	var s: Dictionary = ombrelac.state
	if not (s.get("berceuse") is Dictionary):
		s["berceuse"] = {}
	return s["berceuse"]


func commencee() -> bool:
	return bool(st().get("commencee", false))


func rendue() -> bool:
	return bool(st().get("rendue", false))


## Où en est la quête : -1 pas commencée ; 0 écouter ; 1 Gaspard ; 2 la manivelle ; 3 l'emmancher ; 4 tourner ;
## 5 monter ; 6 la boîte à musique ; 7 raconter à Lison ; 8 accomplie
func etape() -> int:
	if rendue():
		return 8
	if not commencee():
		return -1
	if herse != null and herse.lettre_lue():
		return 7
	if herse != null and bool(herse.st().get("monte", false)):
		return 6
	if herse != null and herse.ouverte():
		return 5
	if herse != null and herse.emmanchee():
		return 4
	if bool(st().get("manivelle", false)):
		return 3
	if bool(st().get("gaspard", false)):
		return 2
	if bool(st().get("entendue", false)):
		return 1
	return 0


func objectif() -> String:
	var e: int = etape()
	if e < 0 or e >= ETAPES.size():
		return TITRE
	if e == 4:
		return str(ETAPES[4]) % (herse.tours() if herse != null else 0)
	if e == 6 and herse != null and herse.boite_jouee():
		return "Lire la lettre du tiroir secret de la boîte à musique"
	return str(ETAPES[e])


# =================================================================== le jeu autour

func _dire(txt: String, s: float = 8.0) -> void:
	if objets != null and objets.has_method("say"):
		objets.say(txt, s)
	elif main != null and main.has_method("_show_message_v28"):
		main._show_message_v28(txt)


func _sfx(nom: String, at: Variant = null, db: float = 0.0) -> void:
	if main != null and main.has_method("sfx"):
		main.sfx(nom, at, db)


func _inv() -> Node:
	return main.get("inventory_v28") if main != null else null


func _npc(id: String) -> Node:
	if vie == null or vie.get("by_id") == null:
		return null
	var n: Variant = (vie.by_id as Dictionary).get(id)
	return n if n != null and is_instance_valid(n) else null


func _joueur() -> Vector3:
	return main._player_pos_v27() if main != null and main.has_method("_player_pos_v27") else Vector3(0, -9999, 0)


func _local(p: Vector3) -> Vector3:
	return chateau.global_transform.affine_inverse() * p


func _heure() -> float:
	return float(main.temps_v56.hour) if main != null and main.get("temps_v56") != null and main.temps_v56 != null else 12.0


func nuit() -> bool:
	var h: float = _heure()
	return h >= 21.0 or h < 5.0


## (herse_ombrelac.gd) quelque chose a bougé : le carnet suit
func avance() -> void:
	_sync()


func vu_axe() -> void:
	if etape() == 1 or etape() == 2:
		_dire("Un axe de treuil, dans le mur de la porte… La musique venait d'au-dessus. Il y a forcément une pièce, là-haut.", 5.0)


# =================================================================== la berceuse, la nuit

## La nuit, la boîte joue toute seule au-dessus de la porte (tant que personne n'a lu la lettre)
func _musique(delta: float) -> void:
	if herse == null or herse.lettre_lue() or not nuit():
		_dans_passage = 0.0
		return
	var l: Vector3 = _local(_joueur())
	var pres: bool = Vector2(l.x, l.z - Herse.PORTE_Z).length() < MUSIQUE_LOIN and absf(l.y) < 6.0
	if Herse.dans_chambre(l):
		pres = false                     # (là-haut, c'est la boîte elle-même : on la remonte)
	_t_musique -= delta
	if pres and _t_musique <= 0.0 and herse.jeu < 0.0:
		_t_musique = MUSIQUE_PAS
		musiques += 1
		_sfx("boite_musique", herse.monde(Vector3(Herse.BOITE.x, Herse.CH_SOL + 1.0, Herse.BOITE.z)), -4.0)
	if Herse.dans_passage(l):
		_dans_passage += delta
		if _dans_passage > 1.0:
			ecouter()
	else:
		_dans_passage = 0.0


## On a entendu la berceuse sous la voûte
func ecouter() -> void:
	if bool(st().get("entendue", false)):
		return
	st()["entendue"] = true
	if _t_musique > 3.0 and herse != null:
		_t_musique = 0.0
	if commencee():
		_dire("La voilà ! Une boîte à musique, très loin et très près à la fois. Les notes tombent de la voûte, juste au-dessus de toi… Il y a quelque chose, là-haut, dans l'épaisseur de la porte. Gaspard Herse, le portier, doit savoir.", 9.0)
	_sync()


# =================================================================== chaque image

func _process(delta: float) -> void:
	if main == null:
		return
	_musique(delta)
	# la manivelle, au fond du coffre : on ne la voit que coffre ouvert
	if not manivelle_o.is_empty():
		var n: Node3D = manivelle_o["noeud"]
		var chez_elle: bool = str(manivelle_o["etat"]) == "pose" and n.global_position.distance_to((manivelle_o["maison"] as Transform3D).origin) < 0.05
		if str(manivelle_o["etat"]) != "fixe":
			n.visible = not chez_elle or _coffre_ouvert()
		if str(manivelle_o["etat"]) == "main" and not bool(st().get("manivelle", false)):
			st()["manivelle"] = true
			if commencee():
				_dire("Une grosse manivelle de fer, le bout carré, la poignée de bois polie par les mains… C'est elle ! Gaspard a dit que l'axe du treuil sort du mur du passage, sous la porte.", 8.0)
			_sync()
		if _coffre_ouvert() and not _coffre_vu and chez_elle and etape() == 2:
			_coffre_vu = true
			_dire("Et tout au fond du coffre, sous les ressorts : une grosse manivelle de fer, avec une étiquette jaunie : « Treuil de la herse. À réparer. Urgent. »", 7.0)
	_t += delta
	if _t < 0.5:
		return
	_t = 0.0
	_sync()


# =================================================================== Lison, Gaspard, Maître Rouage : la conversation

func _id(action: String) -> String:
	return "q56:service:omb_" + action


func sujets(npc: Node) -> Array:
	var out: Array = []
	var qui: String = str(npc.profile.get("id", ""))
	var e: int = etape()
	match qui:
		QUI:
			if e < 0:
				out.append({"id": _id("offre"), "label": "★ Tu as l'air rêveuse, Lison ?"})
			elif e == 7:
				out.append({"id": _id("fin"), "label": "★ J'ai trouvé la boîte à musique de la berceuse."})
			elif e < 7:
				out.append({"id": _id("ou"), "label": "★ Pour la berceuse… je fais quoi, déjà ?"})
		"herse_om":
			if e == 1:
				out.append({"id": _id("gaspard"), "label": "★ Qu'y a-t-il au-dessus de la porte, Gaspard ?"})
			elif e >= 8 and not bool(st().get("cousin", false)):
				out.append({"id": _id("cousin"), "label": "★ Gaspard… Lison est de votre famille."})
		"rouage_om":
			if e == 2 and not bool(st().get("manivelle", false)):
				out.append({"id": _id("rouage"), "label": "★ Auriez-vous la vieille manivelle du treuil de la herse ?"})
	return out


func choisir(npc: Node, quoi: String) -> Dictionary:
	match quoi:
		"offre":
			if commencee():
				return {}
			st()["commencee"] = true
			if npc.get("brain") != null and npc.brain.has_method("_bond"):
				npc.brain._bond(3.0)
			if main != null and main.has_method("_show_message_v28"):
				main._show_message_v28("Nouvelle quête : " + TITRE)
			_sfx("ui_quete")
			_sync()
			return {"texte": "Rêveuse ? Non… enfin, si. Tu vas te moquer. La nuit, quand je reviens de la Bibliothèque par la cour, j'entends une boîte à musique. Sous la Porte du Viaduc. Et c'est la berceuse de ma grand-mère ! « Dors, ma lanterne, la porte veille… » Elle la tient de sa grand-mère à elle. Personne ne la connaît, à part nous ! Barnabé dit que c'est le vent dans la herse. Le vent ne connaît pas les berceuses. Tu veux bien aller écouter, cette nuit ? Au milieu du passage.", "geste": "parle"}
		"ou":
			var e: int = etape()
			if e < 0 or e >= 7:
				return {}
			return {"texte": str(RAPPELS[e]), "geste": "parle"}
		"gaspard":
			if etape() != 1:
				return {}
			st()["gaspard"] = true
			_sync()
			return {"texte": "Au-dessus de la porte ? … Une musique, vous dites ? Ma moustache en frissonne. Écoutez. Mon arrière-arrière-grand-père, Barthélemy Herse, était le premier portier de l'Académie. Il vivait là-haut, dans la Chambre de la Herse, à côté du treuil, avec sa petite fille, Lisette. Puis il y a eu le Grand Hiver : la herse a gelé à mi-hauteur, elle n'a plus jamais bougé. L'horloger de l'époque a emporté la manivelle du treuil pour la réparer… et on a muré la chambre. Lisette est partie sur le continent, épouser un pêcheur, à ce qu'on dit. La manivelle ? Si elle existe encore, elle est dans les rechanges de l'horloge. Maître Rouage ne jette jamais rien. Et l'axe du treuil sort toujours du mur du passage, côté cour.", "geste": "parle"}
		"rouage":
			if etape() != 2:
				return {}
			return {"texte": "La manivelle du treuil ? Ha ! Mon prédécesseur du prédécesseur de mon prédécesseur l'a rangée « à réparer, urgent ». Il y a cent vingt ans. Elle est au fond du coffre aux rechanges, dans la Salle des Poids, sous les ressorts. Servez-vous. Elle n'est plus très urgente.", "geste": "rire"}
		"fin":
			if etape() != 7:
				return {}
			return _finir(npc)
		"cousin":
			if etape() < 8 or bool(st().get("cousin", false)):
				return {}
			st()["cousin"] = true
			return {"texte": "Lison ? De ma famille ? La petite de l'Aube qui pose trop de questions ? … Lisette, l'arrière-grand-mère de sa grand-mère. Par ma moustache. Elle est venue me le dire tout à l'heure, toute rouge, et elle m'a appelé « cousin Gaspard ». Je lui ai appris à allumer les lanternes du viaduc. Elle les a allumées toutes les quatorze. Toute seule. Comme Lisette.", "geste": "rire"}
	return {}


func _finir(npc: Node) -> Dictionary:
	var inv: Node = _inv()
	if inv != null and inv.has_method("can_accept") and not bool(inv.can_accept(RECOMPENSE)):
		return {"texte": "Attends, ton sac est plein ! Fais un peu de place : j'ai quelque chose pour toi.", "geste": "parle"}
	st()["rendue"] = true
	var pr: Variant = main.get("progression_v63") if main != null else null
	var xp: String = ""
	if pr != null and pr.has_method("quest_xp"):
		xp = "  (+%d XP)" % int(pr.quest_xp("om_berceuse", 4))
	if pr != null and pr.has_method("on_quest"):
		pr.on_quest("om_berceuse", 4)
	if main != null and main.has_method("_show_message_v28"):
		main._show_message_v28("Quête accomplie : " + TITRE + xp)
	if main != null and main.has_method("jingle"):
		main.jingle("victoire")
	if npc != null and npc.get("brain") != null and npc.brain.has_method("_bond"):
		npc.brain._bond(12.0)
	var j: Variant = main.get("journal_v56") if main != null else null
	var now: float = float(j._now()) if j != null and j.has_method("_now") else 0.0
	Societe.noter("quete", QUI, now, {"titre": TITRE})
	_sync()
	return {"texte": "Une chambre au-dessus de la porte ? Une boîte à musique, avec une danseuse à la lanterne ? Et une lettre… « Dors bien, ma lanterne. » … Lisette. Ma grand-mère m'a parlé de Lisette ! C'était l'arrière-grand-mère de SA grand-mère. Celle qui a appris la berceuse à toute la famille. Alors… le portier, Barthélemy, c'est mon arrière-arrière-arrière-… Et Gaspard ! Gaspard Herse, c'est mon cousin ?! Attends. Je vais le lui dire. Non, d'abord : merci. Prends ça, c'est tout ce que j'ai : mes pièces d'or et mes biscuits lunaires. Ce soir, la boîte se taira. Elle a été entendue.", "geste": "rire", "donner": RECOMPENSE}


## Le carnet : Lison porte « La Berceuse de la Herse »
func _sync() -> void:
	var n: Node = _npc(QUI)
	if n == null or not (n.get("profile") is Dictionary) or n.get("brain") == null:
		return
	var pr: Dictionary = n.profile
	var e: int = etape()
	pr["quete"] = {"sujet": TITRE, "objets": {objectif(): 1}, "note": "m'a parlé de la berceuse sous la porte",
		"souvenir": "La boîte à musique de Lisette s'est tue. Elle a été entendue.", "affinite": 0.0}
	var rep: Dictionary = pr.get("repliques", {})
	rep["quete_manque"] = [{"t": str(RAPPELS[clampi(e, 0, RAPPELS.size() - 1)]), "si": {}}]
	rep["quete_fin"] = [{"t": "Cousin Gaspard m'a appris à allumer les lanternes du viaduc ! Toutes les quatorze !", "si": {}}]
	pr["repliques"] = rep
	n.brain.memoire["quete"] = "" if e < 0 else ("finie" if e >= 8 else "demandee")


func apres_chargement() -> void:
	_dans_passage = 0.0
	_coffre_vu = false
	_t_musique = 8.0
	_sync()
