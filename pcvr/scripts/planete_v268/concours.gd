extends Node3D
## V277 : les concours de pêche de Grand-Ponton. Hameçon les organise, un par jour, de 7 h à 18 h ; chaque jour
## son épreuve (le plus gros poisson, le plus beau panier, le plus d'espèces, la chasse sous-marine). On s'inscrit
## chez elle (10 pièces) ; un coup de cloche, et l'on a cinq minutes. Trois Ondins concourent aussi (Mérou,
## Bigorneau, Amarre ; Perle à la chasse sous-marine) : leurs prises sont tirées comme les nôtres (peche_marea),
## selon leur coin, leur appât et leur adresse. Le tableau, à côté de l'étal, tient le classement ; au PC, un
## petit cadre en haut à droite aussi. À la fin : la pesée, les prix (100, 40, 15 pièces), la coupe au premier
## concours gagné ; le carnet compte les concours joués et gagnés (fishing_v32.stats["concours"]).
## Comptent les prises faites sur Maréa pendant l'épreuve : à la ligne et à la traîne, ou au harpon pour la chasse
## sous-marine (fishing_v32, signal « prise »). Quitter Maréa abandonne le concours.

const Peche = preload("res://scripts/planete_v268/peche_marea.gd")
const Villages = preload("res://scripts/planete_v268/villages.gd")
const Langue = preload("res://scripts/langue_v104.gd")

const EPREUVES := ["lourd", "total", "especes", "harpon"]
const NOMS := {"lourd": "le plus gros poisson", "total": "le plus beau panier", "especes": "le plus d'espèces", "harpon": "la chasse sous-marine"}
const REGLES := {
	"lourd": "Un seul poisson compte : ton plus lourd. À la ligne ou à la traîne.",
	"total": "Tout ce que tu prends s'additionne, au poids. À la ligne ou à la traîne.",
	"especes": "Chaque espèce différente compte un point ; à égalité, le poids départage. À la ligne ou à la traîne.",
	"harpon": "Au fusil harpon seulement : tout ce que tu prends s'additionne, au poids.",
}
const INSCRIPTION: int = 10
const PRIX := [100, 40, 15]
const DUREE: float = 300.0
const ATTENTE: float = 15.0
const HEURES := [7.0, 18.0]
## Les concurrents : leur nom, leur coin, leur appât, leur adresse (plus haut : des prises plus fréquentes).
const RIVAUX := {
	"ligne": [["Mérou", "lagune", "ver_sable", 1.0], ["Bigorneau", "lagune", "crevette", 1.15], ["Amarre", "tombant", "calamar_appat", 0.8]],
	"harpon": [["Perle", "recif", "", 1.2], ["Bigorneau", "lagune", "", 0.75], ["Amarre", "tombant", "", 0.85]],
}

var main: Node
var monde: Node3D                      # marea.gd
var centre: Vector3
var etat: String = "libre"             # libre, attente, en_cours
var epreuve: String = ""
var temps: float = 0.0
var joueur: Dictionary = {}            # {nom, prises: [[id, kg]]}
var rivaux: Array = []                 # {nom, zone, appat, adresse, prises, prochain}
var dernier: Array = []                # le classement de la dernière épreuve (pour Hameçon, les tests)
var _rng := RandomNumberGenerator.new()
var _tableau: Node3D
var _texte: Label3D
var _cadre: CanvasLayer
var _cadre_label: Label
var _annonce: float = 60.0
var _premier: String = ""
var _branche: bool = false


func setup(m: Node, mo: Node3D, c: Vector3) -> void:
	main = m
	monde = mo
	centre = c
	name = "Concours_v277"
	_rng.randomize()


# =================================================================== l'épreuve du jour

func _jour() -> int:
	var t56: Node = main.get("temps_v56") if main != null else null
	return int(t56.day_count) if t56 != null else 1


func _heure() -> float:
	var t56: Node = main.get("temps_v56") if main != null else null
	return float(t56.hour) if t56 != null else 12.0


func epreuve_du_jour() -> String:
	return EPREUVES[_jour() % EPREUVES.size()]


func _stats() -> Dictionary:
	var fi: Node = main.get("fishing_v32")
	if fi == null:
		return {}
	var st: Dictionary = fi.stats
	if not st.has("concours") or not (st["concours"] is Dictionary):
		st["concours"] = {"joues": 0, "gagnes": 0, "podiums": 0, "jour": -1}
	return st["concours"]


## Peut-on s'inscrire maintenant ? Rend "" si oui, sinon la raison.
func pourquoi_pas() -> String:
	if etat != "libre":
		return "Le concours est déjà lancé !"
	var h: float = _heure()
	if h < float(HEURES[0]) or h >= float(HEURES[1]):
		return "Les concours, c'est de sept heures à six heures du soir. Reviens demain matin."
	if int(_stats().get("jour", -1)) == _jour():
		return "Un concours par jour, pas plus : les poissons aussi ont besoin de souffler. Reviens demain."
	if int(main.inventory_v28.count("piece")) < INSCRIPTION:
		return "L'inscription, c'est dix pièces. Tu ne les as pas."
	return ""


# =================================================================== le dialogue avec Hameçon

## Les choix « c277:… » du dialogue (main._on_dialogue_choice_v31). Rend {texte, geste, choix}.
func choose(npc: Node3D, id: String) -> Dictionary:
	var ctx: Dictionary = main._npc_ctx_v31()
	var retour: Array = npc.brain.topics(ctx)
	var ep: String = epreuve_du_jour()
	match id:
		"c277:menu":
			if etat != "libre":
				return {"texte": _etat_texte(), "geste": "parle", "choix": retour}
			var t: String = _tf("Le concours du jour : %s. %s Cinq minutes, au son de la cloche. L'inscription : dix pièces. Les prix : cent pièces au premier, quarante au deuxième, quinze au troisième. Et la coupe, la première fois.", [NOMS[ep], REGLES[ep]])
			var choix: Array = []
			var non: String = pourquoi_pas()
			if non == "":
				choix.append({"id": "c277:inscription", "label": Langue.t("Je m'inscris (10 pièces).")})
			else:
				t += "\n" + _tt(non)
			if not dernier.is_empty():
				choix.append({"id": "c277:resultats", "label": Langue.t("Les résultats du dernier concours ?")})
			choix.append_array(retour)
			return {"texte": t, "geste": "parle", "choix": choix}
		"c277:inscription":
			var non2: String = pourquoi_pas()
			if non2 != "":
				return {"texte": Langue.t(non2), "geste": "non", "choix": retour}
			inscrire()
			var conseil: String = "Prends ton fusil, et va voir le récif." if ep == "harpon" else "Trouve-toi un bon coin, et vérifie ton appât."
			var dit: String = _tf("Inscrit ! Mérou, Bigorneau et Amarre sont déjà prêts. %s Au son de la cloche, dans quinze secondes !" if ep != "harpon" else "Inscrit ! Perle est déjà dans l'eau, Bigorneau et Amarre aussi. %s Au son de la cloche, dans quinze secondes !", [conseil])
			return {"texte": dit, "geste": "rire", "choix": [{"id": "fermer", "label": Langue.t("J'y vais !")}]}
		"c277:resultats":
			return {"texte": resultats_texte(), "geste": "parle", "choix": retour}
	return {"texte": "Hm ?", "geste": "parle", "choix": retour}


func _etat_texte() -> String:
	if etat == "attente":
		return _tt("Prépare-toi : la cloche va sonner !")
	return _tf("Le concours est en cours ! Il reste %s.", [_duree_texte(DUREE - temps)]) + "\n" + _place_texte()


# =================================================================== le déroulement

func inscrire() -> void:
	main.inventory_v28.remove("piece", INSCRIPTION)
	epreuve = epreuve_du_jour()
	etat = "attente"
	temps = 0.0
	_annonce = 60.0
	_premier = ""
	joueur = {"nom": "Toi", "prises": []}
	rivaux.clear()
	for r in RIVAUX["harpon" if epreuve == "harpon" else "ligne"]:
		rivaux.append({"nom": r[0], "zone": r[1], "appat": r[2], "adresse": float(r[3]), "prises": [], "prochain": _rng.randf_range(20.0, 45.0) / float(r[3])})
	var st: Dictionary = _stats()
	st["jour"] = _jour()
	_brancher()
	_construire_tableau()
	_montrer_cadre(true)
	_maj_affichage()


func _brancher() -> void:
	if _branche:
		return
	var fi: Node = main.get("fishing_v32")
	if fi != null and fi.has_signal("prise"):
		fi.prise.connect(_sur_prise)
		_branche = true


## Une prise du joueur (fishing_v32 : ligne, traîne, harpon).
func _sur_prise(id: String, kg: float, mode: String) -> void:
	if etat != "en_cours" or id == "vieille_botte":
		return
	if monde == null or not monde.visible:
		return
	if (epreuve == "harpon") != (mode == "harpon"):
		_dire(_tf("(Cette prise ne compte pas : le concours du jour, c'est %s.)", [NOMS[epreuve]]), 2.5)
		return
	(joueur["prises"] as Array).append([id, kg])
	_maj_affichage()
	_dire(_place_texte(), 3.0)


func tick(delta: float) -> void:
	if etat == "libre":
		return
	if monde == null or not monde.visible:
		abandonner(_tt("Tu as quitté Maréa : ton concours est abandonné."))
		return
	temps += delta
	if etat == "attente":
		if temps >= ATTENTE:
			etat = "en_cours"
			temps = 0.0
			if main.has_method("sfx"):
				main.sfx("cloche_bateau", main._player_pos_v27(), 2.0)
			_dire(_tf("La cloche sonne : le concours commence ! Cinq minutes : %s.", [NOMS[epreuve]]), 4.0)
		_maj_affichage()
		return
	# les concurrents pêchent
	for r in rivaux:
		r["prochain"] = float(r["prochain"]) - delta
		if float(r["prochain"]) <= 0.0:
			r["prochain"] = _rng.randf_range(22.0, 50.0) / float(r["adresse"])
			_prise_rival(r)
	_annonce -= delta
	if _annonce <= 0.0 and DUREE - temps > 20.0:
		_annonce = 60.0
		_dire(_tf("Concours : il reste %s.", [_duree_texte(DUREE - temps)]) + "\n" + _place_texte(), 3.5)
	_maj_affichage()
	if temps >= DUREE:
		finir()


func _prise_rival(r: Dictionary) -> void:
	var id: String = ""
	var kg: float = 0.0
	var h: float = _heure()
	if epreuve == "harpon":
		var w: Dictionary = Peche.poids_especes(str(r["zone"]), false, "grand_ponton", h, "")
		for k in ["sardine", "vieille_botte", "lune_argent", "espadon"]:
			w.erase(k)
		var total: float = 0.0
		for k2 in w:
			total += float(w[k2])
		var x: float = _rng.randf() * total
		for k3 in w:
			x -= float(w[k3])
			if x <= 0.0:
				id = k3
				break
		if id == "":
			return
		var pw: Array = Peche.ESPECES[id].get("poids", [0.5, 2.0])
		kg = snappedf(_rng.randf_range(float(pw[0]), minf(float(pw[1]), 8.0 + 30.0 * float(r["adresse"] > 1.0))), 0.05)
	else:
		var t: Array = Peche.tirer(_rng, str(r["zone"]), false, "grand_ponton", h, str(r["appat"]), 1.0)
		id = str(t[0])
		kg = float(t[1])
	var nom_p: String = str(main.inventory_v28.ITEMS.get(id, {}).get("name", id))
	if id == "vieille_botte":
		if _rng.randf() < 0.5:
			_dire(_tf("%s remonte une vieille botte. Sur les pontons, on rit.", [r["nom"]]), 2.5)
		return
	var avant: String = _premier
	(r["prises"] as Array).append([id, kg])
	var cl: Array = classement()
	_premier = str(cl[0]["nom"]) if not cl.is_empty() and _score(cl[0]) > 0.0 else ""
	if _premier == str(r["nom"]) and avant != _premier:
		_dire(_tf("%s prend la tête : %s de %.1f kg !", [r["nom"], nom_p, kg]), 3.0)
	elif kg >= 3.0:
		_dire(_tf("%s sort %s de %.1f kg.", [r["nom"], nom_p, kg]), 2.5)


## La fin : la pesée, les prix, la coupe, le carnet.
func finir() -> void:
	var cl: Array = classement()
	dernier = []
	for e in cl:
		dernier.append({"nom": e["nom"], "score": _score_texte(e), "valeur": _score(e)})
	var rang: int = _rang("Toi")
	var st: Dictionary = _stats()
	st["joues"] = int(st.get("joues", 0)) + 1
	var gain: int = 0
	var lignes: Array = []
	for i in range(cl.size()):
		lignes.append(_tf("%d. %s — %s", [i + 1, cl[i]["nom"], _score_texte(cl[i])]))
	var fin: String = _tt("Fin du concours !") + "\n" + "\n".join(lignes)
	if _score(joueur) <= 0.0:
		fin += "\n" + _tt("Rien dans ton panier, cette fois. Ce sera pour demain.")
	elif rang <= 3:
		gain = int(PRIX[rang - 1])
		main.inventory_v28.add("piece", gain)
		st["podiums"] = int(st.get("podiums", 0)) + 1
		fin += "\n" + _tf(["Premier : %d pièces !", "Deuxième : %d pièces !", "Troisième : %d pièces !"][rang - 1], [gain])
		if rang == 1:
			st["gagnes"] = int(st.get("gagnes", 0)) + 1
			if int(main.inventory_v28.count("coupe_peche")) == 0 and main.inventory_v28.can_accept([["coupe_peche", 1]]):
				main.inventory_v28.add("coupe_peche", 1)
				fin += "\n" + _tt("Et la coupe du concours de Grand-Ponton est à toi.")
		if main.has_method("sfx"):
			main.sfx("foule_acclame" if rang == 1 else "coffre_pieces", main._player_pos_v27())
	else:
		fin += "\n" + _tt("Quatrième. Les poissons t'ont boudé ; ils ne boudent jamais longtemps.")
	if main.has_method("sfx"):
		main.sfx("cloche_bateau", main._player_pos_v27())
	_dire(fin, 9.0)
	etat = "libre"
	_montrer_cadre(false)
	_maj_affichage()


func abandonner(raison: String) -> void:
	if etat == "libre":
		return
	etat = "libre"
	_montrer_cadre(false)
	_dire(raison, 3.0)
	_maj_affichage()


# =================================================================== les scores

func _score(e: Dictionary) -> float:
	var pr: Array = e["prises"]
	match epreuve:
		"lourd":
			var m: float = 0.0
			for p in pr:
				m = maxf(m, float(p[1]))
			return m
		"especes":
			var ids: Dictionary = {}
			var tot: float = 0.0
			for p2 in pr:
				ids[p2[0]] = true
				tot += float(p2[1])
			return float(ids.size()) * 1000.0 + tot
		_:
			var s: float = 0.0
			for p3 in pr:
				s += float(p3[1])
			return s


func _score_texte(e: Dictionary) -> String:
	var v: float = _score(e)
	if epreuve == "especes":
		var n: int = int(v / 1000.0)
		return _tf("%d espèce" if n == 1 else "%d espèces", [n])
	return "%.1f kg" % v


func classement() -> Array:
	var tous: Array = [joueur]
	tous.append_array(rivaux)
	tous.sort_custom(func(a, b): return _score(a) > _score(b))
	return tous


func _rang(nom: String) -> int:
	var cl: Array = classement()
	for i in range(cl.size()):
		if str(cl[i]["nom"]) == nom:
			return i + 1
	return cl.size()


func _place_texte() -> String:
	if _score(joueur) <= 0.0:
		return _tt("Rien encore dans ton panier.")
	var modeles := ["Concours : tu es premier (%s).", "Concours : tu es deuxième (%s).", "Concours : tu es troisième (%s).", "Concours : tu es quatrième (%s)."]
	return _tf(modeles[clampi(_rang("Toi") - 1, 0, 3)], [_score_texte(joueur)])


static func _duree_texte(s: float) -> String:
	var n: int = maxi(int(ceil(s)), 0)
	return "%d:%02d" % [n / 60, n % 60]


func resultats_texte() -> String:
	if dernier.is_empty():
		return _tt("Pas encore de concours, aujourd'hui.")
	var l: Array = []
	for i in range(dernier.size()):
		l.append(_tf("%d. %s — %s", [i + 1, dernier[i]["nom"], dernier[i]["score"]]))
	return _tt("Le dernier concours :") + "\n" + "\n".join(l)


# =================================================================== le tableau, le cadre

## Le tableau du concours : un panneau de planches sur deux poteaux, à côté de l'étal d'Hameçon.
func _construire_tableau() -> void:
	if _tableau != null and is_instance_valid(_tableau):
		return
	var iv: int = -1
	for i in range(Villages.VILLAGES.size()):
		if str(Villages.VILLAGES[i]["id"]) == "grand_ponton":
			iv = i
	if iv < 0 or monde == null or monde.get("villages") == null or iv >= (monde.villages.noeuds as Array).size():
		return
	var xf: Transform3D = (monde.villages.noeuds[iv] as Node3D).global_transform
	_tableau = Node3D.new()
	_tableau.name = "Tableau_concours_v277"
	_tableau.top_level = true
	add_child(_tableau)
	# (repère du village : l'étal en (15,75 ; 4), le comptoir tourné vers -Z ; le tableau à l'ouest, face au quai)
	_tableau.global_transform = xf * Transform3D(Basis(Vector3.UP, PI), Vector3(13.35, Villages.PONT, 2.95))
	var bois := StandardMaterial3D.new()
	bois.albedo_color = Color(0.45, 0.32, 0.2)
	bois.roughness = 0.85
	var fond := StandardMaterial3D.new()
	fond.albedo_color = Color(0.16, 0.22, 0.2)
	fond.roughness = 0.9
	for sx in [-0.72, 0.72]:
		var po := MeshInstance3D.new()
		var pb := BoxMesh.new()
		pb.size = Vector3(0.09, 2.1, 0.09)
		po.mesh = pb
		po.material_override = bois
		po.position = Vector3(sx, 1.05, 0)
		_tableau.add_child(po)
	var pan := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(1.6, 1.05, 0.05)
	pan.mesh = pm
	pan.material_override = fond
	pan.position = Vector3(0, 1.45, 0)
	_tableau.add_child(pan)
	var cadre := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(1.7, 0.08, 0.07)
	cadre.mesh = cm
	cadre.material_override = bois
	cadre.position = Vector3(0, 2.0, 0)
	_tableau.add_child(cadre)
	_texte = Label3D.new()
	_texte.name = "Classement"
	_texte.position = Vector3(0, 1.45, 0.035)
	_texte.pixel_size = 0.0021
	_texte.font_size = 40
	_texte.outline_size = 0
	_texte.modulate = Color(0.95, 0.93, 0.85)
	_texte.width = 700.0
	_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_texte.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tableau.add_child(_texte)


func tableau_texte() -> String:
	var ep: String = epreuve if etat != "libre" else epreuve_du_jour()
	var l: Array = []
	l.append(_tf("Concours de Grand-Ponton : %s", [NOMS[ep]]))
	match etat:
		"attente":
			l.append(_tt("Au son de la cloche !"))
		"en_cours":
			l.append(_tf("Il reste %s", [_duree_texte(DUREE - temps)]))
		_:
			l.append(_tt("Inscriptions chez Hameçon, de 7 h à 18 h"))
	var cl: Array = classement() if etat != "libre" else []
	if etat == "libre" and not dernier.is_empty():
		l.append(_tt("Dernier concours :"))
		for i in range(dernier.size()):
			l.append(_tf("%d. %s — %s", [i + 1, str(dernier[i]["nom"]), str(dernier[i]["score"])]))
	for i2 in range(cl.size()):
		l.append(_tf("%d. %s — %s", [i2 + 1, str(cl[i2]["nom"]), _score_texte(cl[i2])]))
	return "\n".join(l)


func _maj_affichage() -> void:
	var txt: String = tableau_texte()
	if _texte != null and is_instance_valid(_texte):
		_texte.text = txt
	if _cadre_label != null and is_instance_valid(_cadre_label):
		_cadre_label.text = txt


## Au PC : un petit cadre en haut à droite pendant l'épreuve (au casque : le tableau et les messages).
func _montrer_cadre(oui: bool) -> void:
	if main == null or bool(main.xr_active):
		return
	if oui and _cadre == null:
		_cadre = CanvasLayer.new()
		_cadre.layer = 5
		add_child(_cadre)
		var pc := PanelContainer.new()
		pc.anchor_left = 1.0
		pc.anchor_right = 1.0
		pc.offset_left = -330.0
		pc.offset_right = -16.0
		pc.offset_top = 16.0
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.05, 0.12, 0.13, 0.78)
		sb.set_corner_radius_all(8)
		sb.content_margin_left = 12
		sb.content_margin_right = 12
		sb.content_margin_top = 8
		sb.content_margin_bottom = 8
		pc.add_theme_stylebox_override("panel", sb)
		_cadre.add_child(pc)
		_cadre_label = Label.new()
		_cadre_label.add_theme_font_size_override("font_size", 17)
		_cadre_label.add_theme_color_override("font_color", Color(0.95, 0.93, 0.85))
		pc.add_child(_cadre_label)
	if _cadre != null:
		_cadre.visible = oui


## Traduire un modèle et ses morceaux (le nom de l'épreuve, d'un poisson…), comme les répliques des habitants.
static func _tf(fmt: String, args: Array) -> String:
	var a: Array = []
	for x in args:
		a.append(Langue.t(x) if x is String else x)
	var tr: String = Langue.exact(fmt)
	if Langue.code != "fr" and tr != "" and tr.count("%") == fmt.count("%"):
		return Langue.marque(tr % a)
	if Langue.code == "fr":
		return fmt % a
	return Langue.marque(Langue.t(fmt % a))


static func _tt(t: String) -> String:
	return Langue.marque(Langue.t(t)) if Langue.code != "fr" else t


func _dire(t: String, duree: float = 3.0) -> void:
	if main != null and main.has_method("_show_message_v28"):
		main._show_message_v28(t)
		main.message_clock_v28 = duree


## (les tests, et le tableau qu'on voit en arrivant) : bâtir le tableau tout de suite.
func preparer() -> void:
	_construire_tableau()
	_maj_affichage()
