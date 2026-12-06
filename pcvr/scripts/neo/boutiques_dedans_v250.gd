extends RefCounted
## V250 : on entre dans les boutiques de Néopolis (les 887 de neo/boutiques_v249), toutes.
## « E : entrer » devant la porte, un fondu, et l'on est dedans : la boutique est bâtie à sa vraie place,
## derrière sa vitrine (comme les étages des tours, tours_v153) ; par la vitre, on voit la vraie rue, les
## passants, la nuit qui tombe. Les murs de l'immeuble ne bloquent plus pendant la visite (ses collisions
## sont coupées) : ce sont ceux de la boutique qui tiennent. On ressort par la porte.
##  - La pièce est celle qu'on voyait par la vitrine (neo/boutiques_meubles_v250 : les mêmes meubles aux
##    mêmes places, en vrai : les rayons du konbini et ses frigos, le comptoir et les tabourets du
##    restaurant de nouilles, le tapis roulant des sushis, les machines de la laverie…).
##  - Le vendeur (ou la cuisinière, le coiffeur, la pharmacienne…) : on lui parle, on achète ce que vend
##    son métier, on lui vend ce qu'il achète (le poissonnier, nos poissons ; le bijoutier, nos trésors ;
##    l'épicier, nos fruits ; le réparateur, nos boulons…), ses services (une coupe, une lessive, une
##    cabine de karaoké, un poste au cybercafé, une partie à la salle de jeux, la tension à la pharmacie…).
##  - Manger, boire, s'asseoir : au comptoir des nouilles, au tapis des sushis, à la table du café… on
##    commande, on s'assoit, on est servi, et l'on reprend des forces.
##  - Des clients : certains sont là (ils lisent, ils mangent, ils regardent) ; d'autres entrent par la
##    porte, font leur tour, passent à la caisse et repartent dans la rue.
##  - Les heures : chaque boutique a les siennes (celles de sa vitrine). Fermée, on lit l'écriteau.
## Comme lieux_v171 à lieux_v175 (boutiques_v170 délègue ici les métiers « neo_… ») ; M : maisons_v81 ;
## R : la pièce (maisons_pieces_v81) ; C : le repère de la boutique (boutiques_meubles_v250.Ctx).

const B = preload("res://scripts/boutiques_v170.gd")
const Meubles = preload("res://scripts/neo/boutiques_meubles_v250.gd")
const Textes = preload("res://scripts/neo/boutiques_textes_v250.gd")
const Gens250 = preload("res://scripts/neo/boutiques_gens_v250.gd")
const Kit56 = preload("res://scripts/azur_kit_v56.gd")
const IleScript = preload("res://scripts/ile_neo_v94.gd")

const HISTOIRE := "b250"
## La hauteur sous plafond (celle de la boutique peinte derrière la vitre : vitrine_v249, HAUT)
const HAUT: float = 3.2

## Chaque métier (« neo_ » + celui de boutiques_v249) : [taille par défaut, hauteur] ; la vraie taille est
## celle de la devanture (taille250, sur la porte).
const METIERS := {
	"neo_konbini": [Vector2(6.0, 6.5), HAUT], "neo_laverie": [Vector2(6.0, 5.0), HAUT], "neo_ramen": [Vector2(6.0, 5.5), HAUT],
	"neo_fleuriste": [Vector2(6.0, 5.0), HAUT], "neo_pharmacie": [Vector2(6.0, 6.0), HAUT], "neo_electronique": [Vector2(6.0, 6.0), HAUT],
	"neo_mode": [Vector2(6.0, 6.0), HAUT], "neo_cafe": [Vector2(6.0, 6.0), HAUT], "neo_boulangerie": [Vector2(6.0, 5.0), HAUT],
	"neo_bulles": [Vector2(6.0, 5.0), HAUT], "neo_librairie": [Vector2(6.0, 6.0), HAUT], "neo_tatoueur": [Vector2(6.0, 5.0), HAUT],
	"neo_reparation": [Vector2(6.0, 6.0), HAUT], "neo_epicerie": [Vector2(6.0, 6.0), HAUT], "neo_jeux": [Vector2(6.0, 5.5), HAUT],
	"neo_karaoke": [Vector2(6.0, 5.0), HAUT], "neo_sushi": [Vector2(6.0, 6.0), HAUT], "neo_agence": [Vector2(6.0, 6.0), HAUT],
	"neo_coiffeur": [Vector2(6.0, 5.5), HAUT], "neo_jus": [Vector2(6.0, 5.0), HAUT], "neo_poissonnerie": [Vector2(6.0, 5.5), HAUT],
	"neo_cybercafe": [Vector2(6.0, 6.0), HAUT], "neo_a_louer": [Vector2(6.0, 5.0), HAUT], "neo_ferme": [Vector2(6.0, 4.0), HAUT],
	"neo_raviolis": [Vector2(6.0, 5.0), HAUT], "neo_bijoux": [Vector2(6.0, 5.0), HAUT],
}
const VILLES := {"neo": {}}
const RONDS: Array = []
const SEULS: Array = []

## Les heures d'ouverture de chaque sorte (boutiques_v249 : « h ») ; la graine de la boutique les décale
## d'une demi-heure au plus, comme sur sa vitrine (vitrine_v249 : ouvert()).
const HEURES := {0: [8.0, 20.0], 1: [10.0, 23.0], 2: [0.0, 24.0], 3: [17.0, 3.5], 5: [6.5, 19.5], 6: [10.0, 18.0]}
## La profondeur la plus petite d'une boutique (un immeuble très mince : on n'y entre pas plus loin)
const D_MIN: float = 2.8


# =================================================================== les portes

## Les portes des boutiques (pour maisons_v81) : une par boutique. B249 : neo/boutiques_v249 (déjà bâti).
static func portes(B249) -> int:
	var n: int = 0
	var neo: Node = B249.N
	for i in range((B249.boutiques as Array).size()):
		var bq: Dictionary = B249.boutiques[i]
		var met: String = str(bq["metier"])
		if not METIERS.has("neo_" + met) or not bq.has("f"):
			continue
		var f: Dictionary = bq["f"]
		var W: float = float(bq["largeur"])
		var D: float = minf(float(bq["D"]), profondeur(bq) - 0.6)
		if D < D_MIN:
			continue
		var a: float = float(bq["a"])
		var smid: float = a + W * 0.5
		var le: Vector3 = f["le_long"]
		var nrm: Vector3 = f["n"]
		# (le sol de la boutique 3 cm au-dessus du sol de l'île, qui passe sous les immeubles)
		var centre: Vector3 = B249.P(f, smid, 0.03, -D * 0.5)
		var place := Transform3D(Basis(le, Vector3.UP, nrm), centre)
		var pc: float = float(bq["pc"])
		var nom: String = str(bq["nom"])
		var h: int = int((B249.METIERS[met] as Dictionary)["h"])
		var graine: float = float(bq["graine"])
		var ferme := func() -> String:
			return ferme_msg(neo, met, nom, h, graine)
		Kit56.PORTES_V81.append({"door": B249.P(f, a + pc, 0.0, 0.55), "out": nrm, "w": W, "d": D, "style": "neo", "floors": 1, "owner": "",
			"histoire": HISTOIRE, "metier": "neo_" + met, "proprio": "", "nom170": nom, "enseigne170": nom,
			"entrer": "E : entrer " + Textes.chez(nom), "ferme_txt": "E : lire l'écriteau (%s)" % nom, "ferme_cb": ferme,
			"sur_place": place, "taille250": Vector2(W, D), "porte_x250": pc - W * 0.5, "b250": i})
		n += 1
	return n


## La place derrière la façade, jusqu'au bout de l'immeuble (m)
static func profondeur(bq: Dictionary) -> float:
	var f: Dictionary = bq["f"]
	var r: Array = (f["bt"] as Dictionary)["rect"]
	var nrm: Vector3 = f["n"]
	if absf(nrm.x) > 0.5:
		return float(r[2]) - float(r[0])
	return float(r[3]) - float(r[1])


## Ouverte à cette heure ? (comme la vitrine : vitrine_v249, ouvert())
static func ouvert(h: int, heure: float, graine: float) -> bool:
	var d: float = (graine - 0.5) * 1.0
	match h:
		0:
			return heure > 8.0 + d and heure < 20.0 + d
		1:
			return heure > 10.0 + d and heure < 23.0 + d
		2:
			return true
		3:
			return heure > 17.0 + d or heure < 3.5 + d
		5:
			return heure > 6.5 + d and heure < 19.5 + d
		6:
			# (à louer : on visite le jour)
			return heure > 10.0 + d and heure < 18.0 + d
	return false


## L'heure dite sur l'écriteau (« 8 h », « 19 h 30 ») : arrondie à la demi-heure
static func heure_txt(t: float) -> String:
	t = fposmod(roundf(t * 2.0) / 2.0, 24.0)
	var hh: int = int(floor(t))
	return ("%d h" % hh) if t - hh < 0.25 else ("%d h 30" % hh)


## Ce que dit l'écriteau d'une boutique fermée ("" : elle est ouverte)
static func ferme_msg(neo: Node, met: String, nom: String, h: int, graine: float) -> String:
	if met == "a_louer":
		h = 6
	var heure: float = 12.0
	var mn: Node = neo.get("main") if neo != null else null
	if mn != null and mn.get("temps_v56") != null:
		heure = float(mn.temps_v56.hour)
	if ouvert(h, heure, graine):
		return ""
	if met == "ferme":
		return Textes.ferme_pour_toujours(nom, graine)
	var e: Array = HEURES.get(h, [8.0, 20.0])
	var d: float = (graine - 0.5) * 1.0
	return Textes.ferme(nom, heure_txt(float(e[0]) + d), heure_txt(float(e[1]) + d), met)


# =================================================================== ce que boutiques_v170 demande

static func has_metier(met: String) -> bool:
	return METIERS.has(met)


static func _pal(_st: String, met: String) -> Dictionary:
	return Meubles.palette(met.trim_prefix("neo_"))


## La coque (à la place de R.shell) : vrai si ce module l'a faite.
static func coque(M) -> bool:
	var met: String = str(M.cur.get("metier", ""))
	if not met.begins_with("neo_"):
		return false
	var C = Meubles.contexte(M)
	M.ctx["c250"] = C
	# les murs de l'immeuble ne bloquent plus pendant la visite (ce sont ceux de la boutique qui tiennent)
	var cols: Array = _cols(M)
	for cs in cols:
		if is_instance_valid(cs):
			(cs as CollisionShape3D).set_deferred("disabled", true)
	M.ctx["fin250"] = func() -> void:
		for cs2 in cols:
			if is_instance_valid(cs2):
				(cs2 as CollisionShape3D).set_deferred("disabled", false)
		Gens250.fin(M)
	Meubles.coque(C)
	return true


## Les collisions de l'immeuble où est la boutique
static func _cols(M) -> Array:
	var bq: Dictionary = boutique(M)
	if bq.is_empty():
		return []
	return ((bq["f"] as Dictionary)["bt"] as Dictionary).get("cols", [])


## La boutique où l'on est (boutiques_v249.boutiques)
static func boutique(M) -> Dictionary:
	var neo: Node = M.main.get("neo_v94")
	if neo == null or neo.get("boutiques_v249") == null:
		return {}
	var i: int = int(M.cur.get("b250", -1))
	var l: Array = neo.boutiques_v249.boutiques
	return l[i] if i >= 0 and i < l.size() else {}


static func build(M) -> void:
	var C = M.ctx.get("c250", null)
	if C == null:
		return
	var plan: Dictionary = Meubles.meubler(C)
	M.ctx["plan250"] = plan
	Gens250.peupler(M, C, plan)
	var tick := func(delta: float) -> void:
		Gens250.tick(M, delta)
	M.ctx["tick170"] = tick
