extends Node3D
## Extension « Le Château d'Ombrelac » (v20) : la quête « Le secret des Fondateurs » et ses deux énigmes.
##  - Ombeline, la préfète du Crépuscule (la gardienne du règlement !), a trouvé dans la reliure d'un vieux
##    règlement la Lettre des Fondateurs : quatre strophes, une énigme par fondateur, qui mènent aux quatre
##    passages secrets (secrets_ombrelac.gd). Elle n'ose pas chercher elle-même : le règlement l'interdit.
##  - Sous chaque sceau, le fondateur a gravé une phrase sur son arrivée à Ombrelac.
##  - Au pied de la Couronne des Fondateurs, quatre socles (la plume, la lance, la lentille, l'étoile) : on
##    y pose les sceaux, un à un, dans l'ordre où les fondateurs sont arrivés. Les quatre phrases gravées
##    suffisent à le retrouver (il n'y a qu'une réponse). Dans le mauvais ordre, les sceaux retombent.
##    Dans le bon, la Couronne s'arrête et les fondateurs parlent (secrets_ombrelac.gd, couronne()).
##  - Puis on raconte tout à Ombeline : la quête est accomplie.
## La quête est au carnet (chez Ombeline). Ses étapes se déduisent de ce qu'on a trouvé : on peut avoir
## ouvert des passages avant de lui parler. L'état : ombrelac.state["fondateurs"].

const Kit = preload("res://scripts/ext_chateau/archi_ombrelac.gd")
const Secrets = preload("res://scripts/ext_chateau/secrets_ombrelac.gd")
const Societe = preload("res://scripts/pnj/societe_v65.gd")

const QUI := "ombeline_om"
const TITRE := "Le secret des Fondateurs"
## L'ordre d'arrivée des fondateurs (la réponse de l'énigme de la Couronne)
const ORDRE := ["gaucelin", "ermengarde", "melisende", "aubin"]
## Les socles autour de la Couronne : l'angle (degrés, repère de la tour), l'emblème
const SOCLES := {"ermengarde": [75.0, "plume"], "gaucelin": [165.0, "lance"], "aubin": [255.0, "lentille"], "melisende": [345.0, "etoile"]}
const SOCLE_R := 2.1
const SOCLE_H := 0.95
const RECOMPENSE := [["piece_or", 5]]

## La Lettre des Fondateurs : une énigme par passage (dans l'ordre des strophes)
const LETTRE_DEBUT := "LA LETTRE DES FONDATEURS. « Toi qui lis ceci : l'Académie a quatre cœurs cachés. Chacun de nous a fermé le sien à sa manière. »"
const STROPHES := {
	"ermengarde": "I. LA SCRIBE. « Chez moi, mille dos et pas un visage. Tout au nord, l'un d'eux a rougi et ne tient plus dans le rang : remets-le à sa place en le tirant, et le mur s'ouvrira comme un livre. »",
	"gaucelin": "II. LA LAME. « Où l'on se lève avant le soleil, au bout des lits, deux lames se croisent sur un écu. Une clé n'entre pas toujours dans une serrure : parfois, on la tire de son fourreau. »",
	"aubin": "III. LE POLISSEUR. « Le petit astre dort sous le verre, avec tout ce qu'on ne touche plus. Regarde-le bien : ce qui dort dessous réveillera le grand escalier, qui se souviendra de ses marches. »",
	"melisende": "IV. L'ÉTOILE. « Cent vingt marches dans le vide pour monter au savoir. Sur la dernière, une étoile attend une main. La suivante n'existe que pour qui la cherche. »",
}
const LETTRE_FIN := "« Et quand nos quatre sceaux seront réunis, pose-les au pied de la Couronne dans l'ordre où nous sommes venus. Chacun de nous l'a gravé sous son sceau. »"
## Sous chaque sceau, gravé (l'énigme de l'ordre : Gaucelin, Ermengarde, Mélisende, Aubin)
const GRAVURES := {
	"gaucelin": "« Personne n'est arrivé à Ombrelac avant mon épée. »",
	"ermengarde": "« Quand j'ai ouvert mon premier registre, quelqu'un montait déjà la garde au bord du lac. »",
	"melisende": "« La Scribe était déjà là pour écrire mon nom dans son registre. »",
	"aubin": "« Je suis venu après l'Étoile : c'est elle qui m'a montré le ciel d'Ombrelac. »",
}

var main: Node
var ombrelac: Node
var chateau: Node3D
var vie: Node
var objets: Node
var secrets: Node
var socles: Dictionary = {}            # id -> Node3D (le sceau posé sur son socle, caché tant qu'il n'y est pas)
var _t: float = 0.0
var _t_retombe: float = -1.0           # les sceaux retombent (le mauvais ordre)


func build(the_main: Node, the_ombrelac: Node, the_chateau: Node3D, the_vie: Node, the_objets: Node, the_secrets: Node) -> void:
	main = the_main
	ombrelac = the_ombrelac
	chateau = the_chateau
	vie = the_vie
	objets = the_objets
	secrets = the_secrets
	name = "Ombrelac_fondateurs"
	if secrets != null:
		secrets.set("fondateurs", self)
	var q: Node = ombrelac.get("quetes") if ombrelac != null else null
	if q != null:
		q.set("fondateurs", self)
	_socles()
	_objets()
	appliquer()


# =================================================================== les socles de la Couronne

func _centre() -> Vector3:
	return Secrets.GROSSE + Vector3(0, Secrets.VIS_E2, 0)


func socle_p(id: String) -> Vector3:
	return _centre() + Secrets._d(float(SOCLES[id][0])) * SOCLE_R


func _socles() -> void:
	var k := Kit.new()
	for id in Secrets.IDS:
		var p: Vector3 = socle_p(str(id))
		var d: Vector3 = Secrets._d(float(SOCLES[id][0]))
		# la colonnette, son chapiteau, la cupule où l'on pose le sceau
		k.cyl("pierre_claire", Transform3D(Basis.IDENTITY, p), 0.24, 0.2, 0.08, 12, true)
		k.cyl("pierre_claire", Transform3D(Basis.IDENTITY, p + Vector3(0, 0.08, 0)), 0.12, 0.11, SOCLE_H - 0.2, 12, false)
		k.cyl("pierre_claire", Transform3D(Basis.IDENTITY, p + Vector3(0, SOCLE_H - 0.12, 0)), 0.12, 0.2, 0.08, 12, false)
		k.cyl("pierre_claire", Transform3D(Basis.IDENTITY, p + Vector3(0, SOCLE_H - 0.04, 0)), 0.2, 0.2, 0.04, 12, true)
		# l'emblème du fondateur, en or, sur la face de la colonnette tournée vers le dehors
		var e: Vector3 = p + d * 0.125 + Vector3(0, SOCLE_H * 0.55, 0)
		var t := Vector3(-d.z, 0, d.x)
		match str(SOCLES[id][1]):
			"plume":
				k.quad("or", Transform3D.IDENTITY, e - t * 0.03 - Vector3(0, 0.1, 0), e + t * 0.01 - Vector3(0, 0.1, 0), e + t * 0.05 + Vector3(0, 0.1, 0), e + t * 0.0 + Vector3(0, 0.1, 0), d)
			"lance":
				k.tri("or", Transform3D.IDENTITY, e - t * 0.04 - Vector3(0, 0.02, 0), e + t * 0.04 - Vector3(0, 0.02, 0), e + Vector3(0, 0.1, 0), d)
				k.quad("or", Transform3D.IDENTITY, e - t * 0.01 - Vector3(0, 0.12, 0), e + t * 0.01 - Vector3(0, 0.12, 0), e + t * 0.01 - Vector3(0, 0.02, 0), e - t * 0.01 - Vector3(0, 0.02, 0), d)
			"lentille":
				for i in range(10):
					var a0: float = TAU * i / 10.0
					var a1: float = TAU * (i + 1) / 10.0
					k.tri("or", Transform3D.IDENTITY, e, e + (t * cos(a0) + Vector3.UP * sin(a0)) * 0.06, e + (t * cos(a1) + Vector3.UP * sin(a1)) * 0.06, d)
			"etoile":
				for i in range(5):
					var a: float = TAU * i / 5.0 + PI * 0.5
					var tip: Vector3 = e + (t * cos(a) + Vector3.UP * sin(a)) * 0.08
					k.tri("or", Transform3D.IDENTITY, e, e + (t * cos(a - 0.63) + Vector3.UP * sin(a - 0.63)) * 0.03, tip, d)
					k.tri("or", Transform3D.IDENTITY, e, tip, e + (t * cos(a + 0.63) + Vector3.UP * sin(a + 0.63)) * 0.03, d)
		# le sceau posé (caché tant qu'il n'est pas là)
		var n := Node3D.new()
		n.name = "Sceau_pose_" + str(id)
		n.position = p + Vector3(0, SOCLE_H, 0)
		add_child(n)
		var ks := Kit.new()
		ks.box("velours_pourpre" if id != "melisende" else "velours_bleu", Transform3D.IDENTITY, Vector3(0.2, 0.04, 0.2))
		ks.cyl("or", Transform3D(Basis.IDENTITY, Vector3(0, 0.04, 0)), 0.075, 0.075, 0.018, 16, true)
		ks.cyl({"ermengarde": "velours_pourpre", "gaucelin": "fer", "aubin": "cristal", "melisende": "velours_bleu"}[id],
			Transform3D(Basis.IDENTITY, Vector3(0, 0.058, 0)), 0.05, 0.05, 0.006, 16, true)
		n.add_child(ks.commit("Sceau_pose_maillage"))
		n.visible = false
		socles[id] = n
	var mi: MeshInstance3D = k.commit("Ombrelac_socles_couronne")
	mi.visibility_range_end = 120.0
	add_child(mi)


# =================================================================== l'état (enregistré avec la partie)

func st() -> Dictionary:
	if ombrelac == null:
		return {}
	var s: Dictionary = ombrelac.state
	if not s.has("fondateurs") or not (s["fondateurs"] is Dictionary):
		s["fondateurs"] = {}
	var d: Dictionary = s["fondateurs"]
	if not d.has("ordre") or not (d["ordre"] is Array):
		d["ordre"] = []
	return d


func commencee() -> bool:
	return bool(st().get("commencee", false))


func rendue() -> bool:
	return bool(st().get("rendue", false))


func ordre() -> Array:
	return st()["ordre"]


func essais() -> int:
	return int(st().get("essais", 0))


## Où en est la quête : -1 pas commencée ; 0 les passages ; 1 les sceaux ; 2 la Couronne ; 3 raconter à
## Ombeline ; 4 accomplie
func etape() -> int:
	if rendue():
		return 4
	if not commencee():
		return -1
	if secrets.fini():
		return 3
	if secrets.nb_trouves() < 4:
		return 0
	if secrets.nb_sceaux() < 4:
		return 1
	return 2


func objectif() -> String:
	match etape():
		0:
			return "Résoudre l'énigme de la Lettre des Fondateurs : trouver les passages secrets (%d / 4)" % secrets.nb_trouves()
		1:
			return "Retrouver les sceaux des quatre fondateurs, dans leurs pièces cachées (%d / 4)" % secrets.nb_sceaux()
		2:
			return "Poser les sceaux au pied de la Couronne, dans l'ordre où les fondateurs sont arrivés"
		3:
			return "Revenir tout raconter à la préfète du Crépuscule"
	return TITRE


# =================================================================== le jeu autour

func _dire(txt: String, s: float = 8.0) -> void:
	if objets != null and objets.has_method("say"):
		objets.say(txt, s)
	elif main != null and main.has_method("_show_message_v28"):
		main._show_message_v28(txt)


func _sfx(nom: String, at: Variant = null) -> void:
	if main != null and main.has_method("sfx"):
		main.sfx(nom, at)


func _inv() -> Node:
	return main.get("inventory_v28") if main != null else null


func _npc(id: String) -> Node:
	if vie == null or vie.get("by_id") == null:
		return null
	var n: Variant = (vie.by_id as Dictionary).get(id)
	return n if n != null and is_instance_valid(n) else null


func monde(p: Vector3) -> Vector3:
	return secrets.monde(p) if secrets != null else p


func _nom(id: String) -> String:
	return str(Secrets.NOMS[id]).split(" ")[0]


# =================================================================== la lettre

## Le texte de la lettre : les strophes des passages déjà trouvés sont marquées
func lettre() -> String:
	var parts: Array = [LETTRE_DEBUT]
	for id in ["ermengarde", "gaucelin", "aubin", "melisende"]:
		parts.append(str(STROPHES[id]) + ("  (✓ trouvé)" if secrets != null and secrets.trouve(id) else ""))
	parts.append(LETTRE_FIN)
	return "  ".join(parts)


## (secrets_ombrelac.gd, prendre_sceau) ce qui est gravé sous le sceau
func gravure(id: String) -> String:
	return "Dessous, gravé dans la pierre : %s" % str(GRAVURES.get(id, ""))


# =================================================================== les objets (E)

func _objets() -> void:
	if objets == null or not objets.has_method("ajouter"):
		return
	var me = self
	var bx: Basis = secrets._xf().basis if secrets != null else Basis.IDENTITY
	for id in Secrets.IDS:
		var sid: String = str(id)
		var d: Vector3 = Secrets._d(float(SOCLES[sid][0]))
		objets.ajouter({"id": "fondateurs_socle_" + sid, "a": monde(socle_p(sid)), "face": bx * d, "portee": 1.0, "prio": 3.0,
			"si": func(): return not me.secrets.fini() and me.secrets.a_sceau(sid) and not me.ordre().has(sid) and me._t_retombe < 0.0,
			"verbe": "poser le sceau de %s sur son socle" % _nom(sid), "call": func(): me.poser(sid)})
		# (relire ce qui est gravé sous un sceau qu'on a déjà)
		var sp: Vector3 = (secrets.sceaux_n[sid] as Node3D).position
		objets.ajouter({"id": "fondateurs_gravure_" + sid, "a": monde(Vector3(sp.x, secrets._sol_sceau(sid), sp.z)), "portee": 1.3, "prio": 2.4,
			"si": func(): return me.secrets.a_sceau(sid),
			"verbe": "relire ce qui est gravé sous le sceau", "call": func(): me._dire("Là où était le sceau de %s, gravé dans la pierre : %s" % [str(Secrets.NOMS[sid]), str(GRAVURES[sid])], 9.0)})


## Poser un sceau sur son socle : au quatrième, la Couronne juge l'ordre
func poser(id: String) -> void:
	if secrets.fini() or not secrets.a_sceau(id) or ordre().has(id) or _t_retombe >= 0.0:
		return
	ordre().append(id)
	(socles[id] as Node3D).visible = true
	_sfx("cristal_chante", monde(socle_p(id)))
	var n: int = ordre().size()
	if n < 4:
		_dire("Tu poses le sceau de %s sur son socle. Il s'allume doucement. (%d / 4)" % [str(Secrets.NOMS[id]), n], 5.0)
		return
	if ordre() == ORDRE:
		_dire("Le quatrième sceau trouve sa place. Les quatre s'allument, l'un après l'autre, dans l'ordre où tu les as posés…", 4.0)
		secrets.couronne()
		_sync()
		return
	# le mauvais ordre : les sceaux s'éteignent et retombent dans la main
	st()["essais"] = essais() + 1
	_t_retombe = 2.5
	_sfx("pierre_glisse", monde(_centre()))
	var aide: String = ""
	if essais() >= 2:
		aide = " Une voix, très bas, comme un souffle de vent : « Le premier de nous tenait une épée. »"
	_dire("Les quatre sceaux s'allument… puis s'éteignent, et retombent au creux de ta main. La Couronne n'a pas bougé. Ce n'est pas l'ordre où les fondateurs sont arrivés. (Relis ce que chacun a gravé sous son sceau.)" + aide, 10.0)


func _retomber() -> void:
	st()["ordre"] = []
	for id in socles:
		(socles[id] as Node3D).visible = false


## Tout remettre comme l'état le dit (au chargement, à la construction)
func appliquer() -> void:
	_t_retombe = -1.0
	var fin: bool = secrets != null and secrets.fini()
	if fin:
		st()["ordre"] = ORDRE.duplicate()
	for id in socles:
		(socles[id] as Node3D).visible = fin or ordre().has(id)
	_sync()


func apres_chargement() -> void:
	appliquer()


# =================================================================== Ombeline : la conversation, le carnet

func _id(action: String) -> String:
	return "q56:service:omf_" + action


func sujets(npc: Node) -> Array:
	var out: Array = []
	if str(npc.profile.get("id", "")) != QUI:
		return out
	match etape():
		-1:
			out.append({"id": _id("lettre"), "label": "★ Vous avez l'air soucieuse, préfète ?"})
		0, 1, 2:
			out.append({"id": _id("relire"), "label": "★ Pouvez-vous me relire la Lettre des Fondateurs ?"})
		3:
			out.append({"id": _id("fin"), "label": "★ Les quatre sceaux sont au pied de la Couronne."})
	return out


func choisir(_npc: Node, quoi: String) -> Dictionary:
	match quoi:
		"lettre":
			if commencee():
				return {}
			st()["commencee"] = true
			_sfx("ui_quete")
			_sync()
			var deja: String = ""
			if secrets.nb_trouves() > 0:
				deja = " … Attendez. Vous dites que vous en avez déjà ouvert %d ? Sans la lettre ? Le règlement n'a rien prévu pour vous." % secrets.nb_trouves()
			return {"texte": "Soucieuse ? Moi ? … Bon. En recousant la reliure du vieux règlement du Crépuscule, j'ai trouvé ceci, plié entre deux pages. Une lettre des quatre fondateurs. Elle parle de passages secrets. Le règlement interdit formellement d'ouvrir les passages secrets… mais le règlement ne dit pas qu'ils existent. Je ne peux pas chercher moi-même : je suis préfète. Vous, vous êtes un visiteur. Lisez : %s%s  Revenez me dire ce que vous avez trouvé. Discrètement." % [lettre(), deja], "geste": "parle"}
		"relire":
			if not commencee():
				return {}
			return {"texte": "Je la connais par cœur, à force. %s" % lettre(), "geste": "parle"}
		"fin":
			if etape() != 3:
				return {}
			return _finir()
	return {}


func _finir() -> Dictionary:
	var inv: Node = _inv()
	if inv != null and inv.has_method("can_accept") and not bool(inv.can_accept(RECOMPENSE)):
		return {"texte": "Faites un peu de place dans votre sac : le Crépuscule tient à vous remercier comme il se doit.", "geste": "parle"}
	if inv != null:
		for g in RECOMPENSE:
			inv.add(str(g[0]), int(g[1]))
	st()["rendue"] = true
	var pr: Variant = main.get("progression_v63") if main != null else null
	var xp: String = ""
	if pr != null and pr.has_method("quest_xp"):
		xp = "  (+%d XP)" % int(pr.quest_xp("om_fondateurs", 3))
	if pr != null and pr.has_method("on_quest"):
		pr.on_quest("om_fondateurs", 3)
	if main != null and main.has_method("_show_message_v28"):
		main._show_message_v28("Quête accomplie : " + TITRE + xp)
	if main != null and main.has_method("jingle"):
		main.jingle("victoire")
	var j: Variant = main.get("journal_v56") if main != null else null
	var now: float = float(j._now()) if j != null and j.has_method("_now") else 0.0
	Societe.noter("quete", QUI, now, {"titre": TITRE})
	_sync()
	return {"texte": "La Couronne s'est arrêtée ? Les fondateurs ont parlé ? … Je vais noter ça dans le registre du Crépuscule. Dans la marge. Au crayon. Tenez : cinq pièces d'or, la caisse des préfètes. Et… merci. Le règlement, lui, n'en saura rien.", "geste": "parle"}


## Le carnet : Ombeline porte « Le secret des Fondateurs »
func _sync() -> void:
	var n: Node = _npc(QUI)
	if n == null or not (n.get("profile") is Dictionary) or n.get("brain") == null:
		return
	var pr: Dictionary = n.profile
	var e: int = etape()
	# (avant de lui parler, la quête est « à faire » dans le carnet : Ombeline a l'air soucieuse)
	pr["quete"] = {"sujet": TITRE, "objets": {objectif(): 1}, "note": "m'a confié la Lettre des Fondateurs",
		"souvenir": "Les quatre sceaux sont au pied de la Couronne. Le règlement n'en saura rien.", "affinite": 0.0}
	var rep: Dictionary = pr.get("repliques", {})
	var rap: Array = ["La lettre parle de quatre cœurs cachés. Moi, je commencerais par la Bibliothèque : Ermengarde y passait ses journées.",
		"Les sceaux des fondateurs… Ils doivent être dans les pièces elles-mêmes. Regardez bien partout.",
		"Dans l'ordre où ils sont arrivés ? Chacun l'a gravé sous son sceau. Un vrai problème de logique. J'adore les problèmes de logique."]
	rep["quete_manque"] = [{"t": str(rap[clampi(e, 0, rap.size() - 1)]), "si": {}}]
	rep["quete_fin"] = [{"t": "Chut. Le secret des Fondateurs reste entre nous. Et le règlement.", "si": {}}]
	pr["repliques"] = rep
	n.brain.memoire["quete"] = "" if e < 0 else ("finie" if e >= 4 else "demandee")


func _process(delta: float) -> void:
	if _t_retombe >= 0.0:
		_t_retombe -= delta
		if _t_retombe < 0.0:
			_t_retombe = -1.0
			_retomber()
	_t += delta
	if _t < 0.5:
		return
	_t = 0.0
	_sync()
