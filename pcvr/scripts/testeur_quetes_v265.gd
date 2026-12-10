extends RefCounted
## V265 : le mode testeur débloque les quêtes (F8, « Les quêtes »).
##
##  - « Toutes les quêtes disponibles » (oui / non, enregistré avec la partie) : les quêtes du carnet se
##    proposent sans attendre la quête d'avant, le rang de la Guilde ou le niveau de l'aéronef ; les
##    habitants demandent leur service dès qu'on leur parle d'eux (plus besoin de bien les connaître).
##  - « Tout finir » : toutes les quêtes du jeu d'un coup, ou un seul chapitre (une grande aventure, une
##    île, un peuple d'Ysmara), pour ouvrir ce qui vient après ou voir la fin. Chaque île reçoit son état
##    de fin (portes ouvertes, boss vaincus, couleurs rendues…) ; les objets uniques qui ouvrent la suite
##    (le masque, les palmes, l'épée naine…) arrivent dans le sac ; les quêtes du carnet donnent leurs
##    titres, leurs bonus, leurs remises. Puis la partie est sauvegardée et rechargée aussitôt : chaque
##    île se remet en place comme après un chargement. Les pièces et les objets ordinaires des
##    récompenses ne sont pas donnés (le testeur a « + 500 pièces »).
## Lunegarde n'est pas touchée (elle se construit encore, ses courses et ses livraisons se jouent).

const Brain = preload("res://scripts/pnj/pnj_brain_v31.gd")
const SaveStore = preload("res://scripts/save_manager.gd")
const Glaciere = preload("res://scripts/pnj/glaciere_habitants_v252.gd")
const Fees = preload("res://scripts/pnj/fees_v44.gd")

## Les fiches d'habitants qui ont une demande (« quete ») : on y cherche toutes les fiches.
const SOURCES := ["res://scripts/pnj/barnabe_v31.gd", "res://scripts/pnj/octave_v33.gd", "res://scripts/pnj/lyra_v41.gd",
	"res://scripts/pnj/elfes_habitants_v42.gd", "res://scripts/pnj/nains_habitants_v47.gd", "res://scripts/pnj/atlantes_habitants_v55.gd"]

## Les portes des donjons à énigmes (enigmes_v69 : state["portes"]).
const PORTES := {
	"pyramide": ["thot", "galerie", "verites", "douat"],
	"xibalba": ["cour", "obscure", "jaguars", "balle"],
	"cinq_soleils": ["cinquieme", "cipactli"],
	"cercles": ["limbes", "minos", "cerbere", "avares", "dite"],
	"mille_marches": ["pieges", "lac", "biblio"],
	"usine": ["bureaux", "chaufferie", "entrepot"],
	"palier1": ["lumiere", "echos", "fond"],
	"glaciere": ["couloir", "nid", "e2_galerie", "passage"],
}

## Les chapitres en plus des grandes aventures du carnet (journal_v56.AVENTURES).
const AVANT := [["carnet", "Le carnet de quêtes (toutes les îles)"], ["habitants", "Les demandes des habitants"]]
const APRES := [
	["arcanelle", "Arcanelle : les leçons, la cérémonie, les six sorts"],
	["balafre", "L'Île de la Balafre : les champions, le Capitaine, le trésor"],
	["moai", "L'Île aux Moaïs : la légende, les yeux, le souterrain"],
	["pixel", "L'Île Pixelithique : le Clan, le T-rex, les grottes"],
	["ombrelac", "Le Château d'Ombrelac : les quêtes de l'Académie"],
	["ys_peuples", "Ysmara : les quêtes des quatre peuples"],
	["ys_sondeurs", "Ysmara : la Guilde des Sondeurs et le Premier Palier"],
	["ys_glaciere", "Ysmara : la Glacière de Pogo"],
	["ys_blobs", "Ysmara : Haute-Gelée, le royaume des Blobs"],
]
## Les quêtes du carnet de chaque île (leur « sorte »), finies avec son chapitre.
const SORTES := {"trois_soleils": "Trois Soleils", "braise": "Île de Braise", "montjoie": "Île de Montjoie", "boucan": "Île du Boucan",
	"astralys": "Astralys", "larsen": "Île de Larsen", "neo": "Néopolis", "pasta": "L'Île Al Dente", "crayon": "L'Île Crayonnée",
	"geants": "Île des Géants", "arcanelle": "Arcanelle", "balafre": "Balafre", "yggdrasil": "Royaume des fées"}
## Les demandes d'habitants qui font partie d'une aventure (toutes celles d'un fichier de fiches).
const DEMANDES := {"arbre_sacre": ["res://scripts/pnj/lyra_v41.gd"], "forgefer": ["res://scripts/pnj/nains_habitants_v47.gd"],
	"atlantide": ["res://scripts/pnj/atlantes_habitants_v55.gd"], "racines": ["res://scripts/pnj/fees_v44.gd"],
	"ys_glaciere": ["res://scripts/pnj/glaciere_habitants_v252.gd"]}

var main: Node
var J: Node
var nb_quetes: int = 0
var nb_demandes: int = 0
var nb_chapitres: int = 0
var _objets: Array = []              # les objets uniques à mettre dans le sac
var _sorts: Array = []               # les sorts appris en route
var _ys: Array = []                  # les chapitres d'Ysmara (écrits dans la sauvegarde)
var _profils: Dictionary = {}        # id -> fiche « quete » (toutes les demandes d'habitants)
var _par_source: Dictionary = {}     # fichier de fiches -> [id, …]


func _init(m: Node) -> void:
	main = m
	J = m.get("journal_v56") if m != null else null


# =================================================================== les chapitres

func chapitres() -> Array:
	var out: Array = AVANT.duplicate(true)
	if J != null:
		for a in J.AVENTURES:
			out.append([str(a["id"]), str(a["titre"])])
	out.append_array(APRES.duplicate(true))
	return out


func titre(id: String) -> String:
	for c in chapitres():
		if str(c[0]) == id:
			return str(c[1])
	return id


# =================================================================== disponibles

func disponibles() -> bool:
	return J != null and bool(J.get("tout_dispo"))


func rendre_disponibles(on: bool) -> void:
	if J == null:
		return
	J.tout_dispo = on
	Brain.tout_dispo_v265 = on
	J.changed.emit()


# =================================================================== tout finir

## Finit les chapitres demandés (tous si ids est vide), sauvegarde la partie et la recharge.
## Renvoie false si la partie n'a pas pu être sauvegardée (rien n'est alors rechargé).
func finir(ids: Array) -> bool:
	if main == null or J == null or not bool(main.get("game_started")):
		return false
	var tous: bool = ids.is_empty()
	if tous:
		for c in chapitres():
			ids.append(str(c[0]))
	for id in ids:
		_chapitre(str(id))
		nb_chapitres += 1
	# les objets, les sorts (dans le sac avant la sauvegarde)
	var inv: Node = main.get("inventory_v28")
	if inv != null:
		for o in _objets:
			var it: Dictionary = inv.ITEMS.get(str(o), {})
			if not it.is_empty() and int(inv.count(str(o))) <= 0:
				inv.add(str(o), 1)
	var so: Node = main.get("sorts_v67")
	if so != null:
		for s in _sorts:
			so.learn(str(s))
	J.apply_bonuses()
	# la sauvegarde, Ysmara, le rechargement
	var slot: int = int(main.game_menu.active_slot) if main.get("game_menu") != null else 1
	if not main._save_slot(slot):
		return false
	if not _ys.is_empty():
		var d: Dictionary = SaveStore.read_slot(slot)
		var y: Dictionary = d.get("ysmara", {}) if d.get("ysmara", {}) is Dictionary else {}
		for c in _ys:
			_ysmara(str(c), y)
		d["ysmara"] = y
		var a: Array = d.get("position", [0.0, 0.0, 0.0])
		if not SaveStore.write_slot(slot, Vector3(float(a[0]), float(a[1]), float(a[2])), float(d.get("yaw", 0.0)), float(d.get("play_seconds", 0.0)), d):
			return false
	var te: Node = main.get("testeur_v78")
	var inv78: bool = te != null and bool(te.get("invincible"))
	main._start_save_slot(slot, false)
	if te != null:
		te.invincible = inv78
	return true


func _chapitre(id: String) -> void:
	if SORTES.has(id):
		_carnet(str(SORTES[id]))
	_fiches()
	for src in DEMANDES.get(id, []):
		for npc_id in _par_source.get(str(src), []):
			_demande(str(npc_id))
	match id:
		"carnet":
			_carnet("")
		"habitants":
			for pid in _fiches():
				_demande(str(pid))
		"temple":
			var dj: Node = main.get("donjon_v35")
			if dj != null:
				_vrai(dj.state)
				dj.state["trappe_village"] = 2
				dj.state["trappe_jungle"] = 2
		"arbre_sacre":
			var el: Node = main.get("elfes_v41")
			if el != null:
				_vrai(el.state)
		"racines":
			var el2: Node = main.get("elfes_v41")
			if el2 != null:
				el2.state["visite"] = true
				var fq: Node = el2.get("feerique")
				if fq != null:
					_vrai(fq.state)
					fq.state["esprits"] = (1 << int(fq.N_SPIRITS)) - 1
		"forgefer":
			var na: Node = main.get("nains_v46")
			if na != null:
				_vrai(na.state)
		"ciel":
			var ci: Node = main.get("ciel_v54")
			if ci != null:
				_vrai(ci.state)
				ci.state["aigle"] = "amie"
		"atlantide":
			var me: Node = main.get("mer_v55")
			if me != null:
				_vrai(me.state, ["masque_donne"])
			_objets.append("masque_plongee")
		"yggdrasil":
			var fe: Node = main.get("feerie_v58")
			if fe != null:
				_vrai(fe.state)
			J.flags["teleportation"] = true
		"coeur_pierre":
			var gr: Node = main.get("grande_v59")
			if gr != null:
				_vrai(gr.state)
			var sc: Node = main.get("sceaux_v63")
			if sc != null:
				_vrai(sc.state)
			var co: Node = main.get("coeur_v63")
			if co != null:
				_vrai(co.state)
				co.state["marees_eau"] = (co.WATER as Array).size() - 1
			var pr: Node = main.get("progression_v63")
			if pr != null:
				for s in (pr.get_script() as Script).get_script_constant_map().get("SEAL_ORDER", []):
					pr.give_seal(str(s))
		"trois_soleils":
			var so: Node = main.get("soleils_v69")
			if so != null:
				_vrai(so.state)
				_vus(so.state, "visites", ["egypte", "maya", "azteque"])
				_au_moins(so.state, "sphinx", 3)
				_vus(so.state, "reliques", (so.altar_slots as Dictionary).keys())
				var dn: Dictionary = so.dungeons
				if dn.has("egypte"):
					_donjon(dn["egypte"], PORTES["pyramide"])
				if dn.has("maya"):
					_donjon(dn["maya"], PORTES["xibalba"])
				if dn.has("azteque"):
					_donjon(dn["azteque"], PORTES["cinq_soleils"])
		"braise":
			var br: Node = main.get("braise_v70")
			if br != null:
				_vrai(br.state)
				_vus(br.state, "visites", ["cite"])
				if br.arena != null:
					_au_moins(br.state, "tournoi", (br.arena.ROUNDS as Array).size())
				if br.fete != null:
					_vus(br.state, "lanternes", (br.fete.lanterns as Dictionary).keys())
				_donjon(br.dungeon, PORTES["cercles"])
		"montjoie":
			var mj: Node = main.get("montjoie_v71")
			if mj != null:
				_vrai(mj.state)
				_vus(mj.state, "visites", ["ville"])
				_vus(mj.state, "repaires", ["camp", "lac_sud", "lac_nord", "pres_est", "pres_ouest"])
				if mj.guilde != null:
					mj.guilde.state["compagnon"] = true
					_au_moins(mj.guilde.state, "rang", (mj.guilde.RANGS as Array).size() - 1)
					_au_moins(mj.guilde.state, "points", int((mj.guilde.SEUILS as Array).back()))
				if mj.dungeon != null:
					_donjon(mj.dungeon, PORTES["mille_marches"])
					_au_moins(mj.dungeon.state, "profond", 5)
		"boucan":
			var bo: Node = main.get("boucan_v75")
			if bo != null:
				_vrai(bo.state)
				_vus(bo.state, "visites", ["ville"])
				_vus(bo.state, "repaires", ["champignard_roi", "usine_cour"])
				if bo.dungeon != null:
					_donjon(bo.dungeon, PORTES["usine"])
					_au_moins(bo.dungeon.state, "profond", 5)
				if bo.events != null:
					_vrai(bo.events.state)
					_au_moins(bo.events.state, "pogo", 1)
					_au_moins(bo.events.state, "concerts", 1)
				if bo.champis != null:
					var m: Dictionary = bo.champis.state.get("manges", {})
					for k in bo.champis.KINDS:
						m[k] = maxi(int(m.get(k, 0)), 1)
					bo.champis.state["manges"] = m
		"astralys":
			var ast: Node = main.get("astralys_v76")
			if ast != null:
				_vrai(ast.state)
				_vus(ast.state, "visites", ["ville"])
				_au_moins(ast.state, "parcours", 1)
				_au_moins(ast.state, "rayon", 1)
				if ast.events != null:
					_vrai(ast.events.state)
				else:
					var pe: Dictionary = ast.get("_pending_ev") if ast.get("_pending_ev") is Dictionary else {}
					for k2 in ["pixel", "quark", "meduse", "course", "coeur", "glisseur"]:
						pe[k2] = true
					ast.set("_pending_ev", pe)
		"larsen":
			var la: Node = main.get("larsen_v91")
			if la != null:
				_vrai(la.state)
				_vus(la.state, "visites", ["fleurs", "rainville", "festival", "chanvre", "coquelicots", "colline"])
				_au_moins(la.state, "djembe", 8)
		"neo":
			var ne: Node = main.get("neo_v94")
			if ne != null:
				_vrai(ne.state)
				_vus(ne.state, "visites", ["place", "marche", "ruelles", "hauts", "jardin"])
				_vus(ne.state, "stations", ["0", "1", "2", "3"])
				_au_moins(ne.state, "arcade", 3)
				_au_moins(ne.state, "nouilles", 1)
				_au_moins(ne.state, "sodas", 1)
		"pasta":
			var pa: Node = main.get("pasta_v97")
			if pa != null:
				_vrai(pa.state)
				_vus(pa.state, "visites", ["borgo", "barque"])
				for k3 in ["couvercle", "sauce", "eruptions", "tomates"]:
					_au_moins(pa.state, k3, 1)
		"crayon":
			_crayon()
		"ailes":
			var at: Node = main.get("atelier_ailes_v76")
			if at != null:
				at.state["visite"] = true
			var ae: Node = main.get("aeronef_v76")
			if ae != null:
				if int(ae.lvl) < 4:
					ae.set_level(4, false)
				ae.alt_max = maxf(float(ae.alt_max), 251.0)
		"sombreval", "chateau_comte", "comte_dracula":
			_sombreval(id)
		"geants":
			var ge: Node = main.get("geants_v142")
			if ge != null:
				_vrai(ge.state)
				_vus(ge.state, "visites", ["gt_cour"])
				_au_moins(ge.state, "limaces", int(ge.LIMACES_BUT))
				_au_moins(ge.state, "cache", 3)
		"foraine":
			var fo: Node = main.get("foraine_v209")
			if fo != null:
				_vrai(fo.state)
				for k4 in ["billets", "tours", "marteau", "chute", "balancoire"]:
					_au_moins(fo.state, k4, 1)
				var st: Dictionary = fo.state.get("stands", {}) if fo.state.get("stands", {}) is Dictionary else {}
				var parties: Dictionary = st.get("parties", {}) if st.get("parties", {}) is Dictionary else {}
				parties["sagaies"] = maxi(int(parties.get("sagaies", 0)), 1)
				st["parties"] = parties
				_au_moins(st, "lots", 1)
				fo.state["stands"] = st
		"arcanelle":
			_arcanelle()
		"balafre":
			var pi: Node = main.get("pirates_v68")
			if pi != null:
				_vrai(pi.state)
				_vus(pi.state, "champions", pi.CHAMPIONS)
				_au_moins(pi.state, "victoires", 1)
		"moai":
			var mo: Node = main.get("moai_v87")
			if mo != null:
				_vrai(mo.state)
				_vus(mo.state, "visites", ["plateau", "lac", "carriere"])
				_au_moins(mo.state, "toc", 5)
		"pixel":
			var px: Node = main.get("pixel_v90")
			if px != null:
				_vrai(px.state)
				_vus(px.state, "visites", ["volcan", "lac", "cirque"])
				px.state["quete"] = "fini"
		"ombrelac":
			_ombrelac()
		"ys_peuples", "ys_sondeurs", "ys_glaciere", "ys_blobs":
			_ys.append(id)


# =================================================================== le carnet, les habitants

## Les quêtes du carnet (toutes, ou celles d'une île) : finies, avec leurs titres, bonus, remises.
func _carnet(sorte: String) -> void:
	var now: float = float(J._now())
	for q in J.QUETES:
		if sorte != "" and str(q.get("sorte", "Port-Azur")) != sorte:
			continue
		var qid: String = str(q["id"])
		if J.state(qid) == "finie":
			continue
		var rec: Dictionary = q.get("recompense", {})
		var old: Dictionary = J.states.get(qid, {}) if J.states.get(qid, {}) is Dictionary else {}
		J.states[qid] = {"etat": "finie", "etape": (q.get("etapes", []) as Array).size(), "debut": float(old.get("debut", now)), "fin": now}
		if J.is_azur(q):
			J.reputation += int(rec.get("rep", 0))
		var b: Dictionary = rec.get("bonus", {})
		for k in b:
			J.bonus[k] = int(J.bonus.get(k, 0)) + int(b[k])
		if rec.has("titre") and not J.titres.has(str(rec["titre"])):
			J.titres.append(str(rec["titre"]))
		var rm: Dictionary = rec.get("remise", {})
		for k2 in rm:
			J.remises[k2] = float(rm[k2])
		if rec.has("flag"):
			J.flags[str(rec["flag"])] = true
		for o in rec.get("objets", []):
			_objet(str(o[0]))
		for e in q.get("etapes", []):
			if e is Dictionary and (e as Dictionary).has("sort"):
				_sorts.append(str(e["sort"]))
		# (ce que fait le jeu à la fin de certaines quêtes)
		if qid == "bal_perroquet" and main.get("pirates_v68") != null:
			main.pirates_v68.state["perroquet_rendu"] = true
		nb_quetes += 1


## Toutes les fiches d'habitants qui ont une demande : id -> la demande.
func _fiches() -> Dictionary:
	if not _profils.is_empty():
		return _profils
	for p in SOURCES:
		var s: Script = load(str(p))
		if s == null:
			continue
		var cm: Dictionary = s.get_script_constant_map()
		for k in cm:
			_chercher(cm[k], str(p))
	_chercher(Glaciere.fiches(), "res://scripts/pnj/glaciere_habitants_v252.gd")
	for i in range((Fees.FEES as Array).size()):
		_chercher(Fees.fiche(i), "res://scripts/pnj/fees_v44.gd")
	if main != null:
		for n in main.npcs_v31:
			if is_instance_valid(n) and n.get("profile") is Dictionary:
				_chercher(n.profile, "")
	return _profils


func _chercher(v: Variant, src: String) -> void:
	if v is Dictionary:
		var d: Dictionary = v
		if d.has("id") and d.get("quete") is Dictionary and not (d["quete"] as Dictionary).is_empty():
			var id: String = str(d["id"])
			if not _profils.has(id):
				_profils[id] = d["quete"]
				if src != "":
					if not _par_source.has(src):
						_par_source[src] = []
					(_par_source[src] as Array).append(id)
			return
		for k in d:
			if d[k] is Dictionary or d[k] is Array:
				_chercher(d[k], src)
	elif v is Array:
		for x in v:
			if x is Dictionary or x is Array:
				_chercher(x, src)


## La demande d'un habitant : accomplie (dans sa mémoire, qu'il soit là ou pas encore né).
func _demande(id: String) -> void:
	var q: Dictionary = _fiches().get(id, {})
	var n: Node = null
	for x in main.npcs_v31:
		if is_instance_valid(x) and x.get("profile") is Dictionary and str(x.profile.get("id", "")) == id:
			n = x
			break
	if n != null:
		if str(n.brain.memoire.get("quete", "")) == "finie":
			return
		n.brain.memoire["quete"] = "finie"
	else:
		var p: Dictionary = (main.pending_pnj_v31.get(id, {}) as Dictionary).duplicate(true) if main.pending_pnj_v31.get(id, {}) is Dictionary else {}
		var m: Dictionary = p.get("memoire", {}) if p.get("memoire", {}) is Dictionary else {}
		if str(m.get("quete", "")) == "finie":
			return
		m["quete"] = "finie"
		p["memoire"] = m
		main.pending_pnj_v31[id] = p
	for o in q.get("recompense", []):
		if o is Array and not (o as Array).is_empty():
			_objet(str(o[0]))
	nb_demandes += 1


## Un objet de récompense : seulement s'il est unique (un outil, une arme, une clé…).
func _objet(id: String) -> void:
	var inv: Node = main.get("inventory_v28")
	if inv == null:
		return
	var it: Dictionary = inv.ITEMS.get(id, {})
	if int(it.get("max", 0)) == 1 and not _objets.has(id):
		_objets.append(id)


# =================================================================== les îles

func _crayon() -> void:
	var cr: Node = main.get("crayon_v99")
	if cr == null:
		return
	var s: Dictionary = cr.state
	_vrai(s)
	_vus(s, "visites", ["clairiere", "bois", "pres", "village", "belvedere"])
	if cr.village != null:
		var ponts: Array = []
		for i in range((cr.village.ponts as Array).size()):
			ponts.append(str(i))
		_vus(s, "ponts", ponts)
		var portes: Array = []
		for t in cr.village.arbres:
			portes.append(str(t["id"]))
		_vus(s, "portes", portes)
	if cr.vie != null:
		var pots: Dictionary = s.get("pots", {}) if s.get("pots", {}) is Dictionary else {}
		var taches: Array = s.get("taches", []) if s.get("taches", []) is Array else []
		for c in cr.vie.POTS:
			if not pots.has(c):
				pots[c] = true
				var rg: Array = cr.vie.POTS[c][3]
				taches.append([float(rg[0]), float(rg[1]), float(rg[2])])
		s["pots"] = pots
		s["taches"] = taches
	_au_moins(s, "coups", 1)


func _sombreval(id: String) -> void:
	var sv: Node = main.get("sombreval_v121")
	if sv == null:
		return
	var s: Dictionary = sv.state
	_vrai(s)
	_vus(s, "visites", ["butte"])
	var notes: Array = []
	for n in sv.NOTES:
		notes.append(str(n[0]))
	_vus(s, "notes", notes)
	_au_moins(s, "vaincus", 10)
	if id == "sombreval" or sv.castle == null:
		return
	var C: Node = sv.castle
	var cs: Dictionary = C.state
	for k in ["visite", "mortimer", "ilona", "sigismund", "radu", "tour", "biblio_ouverte", "bal_vu", "radu_vu"]:
		cs[k] = true
	_au_moins(cs, "poses", 3)
	if id == "comte_dracula" and cs.has("chambre"):
		for k2 in ["chambre", "comte", "comte_vu", "cle", "grille", "libres"]:
			cs[k2] = true
		var cel: Array = []
		for e in C.CAPTIFS:
			cel.append(str(e[0]))
		_vus(cs, "cellules", cel)
	elif id == "chateau_comte":
		# (le château seulement : le comte n'est pas encore vaincu, la ville pas encore libérée)
		s["libere"] = false
		s["place"] = false


func _arcanelle() -> void:
	var ar: Node = main.get("arcanelle_v67")
	if ar == null:
		return
	var s: Dictionary = ar.state
	for k in ["visite", "chouette", "ceremonie"]:
		s[k] = true
	var lec: Dictionary = s.get("lecons", {}) if s.get("lecons", {}) is Dictionary else {}
	for k2 in ar.SORTS:
		lec[str(k2)] = true
		_sorts.append(str(k2))
	s["lecons"] = lec
	_au_moins(s, "cloche", 1)
	if ar.bourg != null:
		_au_moins(s, "braseros", (ar.bourg.braziers as Array).size())
		for r in ar.bourg.crypt_runes:
			r["lit"] = true


func _ombrelac() -> void:
	var om: Node = main.get("ombrelac_ext")
	if om == null or om.get("quetes") == null or om.quetes == null:
		return
	var Q: Dictionary = om.quetes.Q
	var st: Dictionary = om.quetes.st()
	for qid in Q:
		st["etapes"][qid] = (Q[qid]["etapes"] as Array).size()
	st["indices"] = (om.quetes.INDICES as Array).duplicate()
	# (les autres fils de l'Académie : la berceuse de Lison, les énigmes de Dame Sortelame, les fondateurs
	# d'Ombeline, le repos de Séraphine pour Gaspard Herse, le diplôme de Maîtresse Vespérine)
	for k in ["berceuse", "enigmes", "fondateurs"]:
		var d: Dictionary = _sous(om.state, k)
		d["commencee"] = true
		d["rendue"] = true
	var cr: Dictionary = _sous(om.state, "creatures")
	cr["seraphine"] = maxi(int(cr.get("seraphine", -1)), 3)
	_sous(om.state, "cours")["diplome"] = true


## Ysmara : écrit dans la sauvegarde (ses peuples ne sont là que lorsqu'on y est).
func _ysmara(id: String, y: Dictionary) -> void:
	match id:
		"ys_peuples":
			for p in ["nyctals", "givres", "trognes", "eclats"]:
				var d: Dictionary = _sous(y, p)
				d["visite"] = true
				d["recompense"] = true
				d["allumees" if p == "nyctals" else ("ramasses" if p == "trognes" else "ramassees")] = [true, true, true, true, true]
		"ys_sondeurs":
			var ec: Dictionary = _sous(y, "eclats")
			ec["visite"] = true
			ec["gouffre_vu"] = true
			var gu: Dictionary = _sous(ec, "guilde")
			for k in ["inscrit", "nid_vu", "cordee_vue", "palier1_rendu"]:
				gu[k] = true
			gu["contrat"] = "rendu"
			gu["palier1"] = "ouvert"
			var pa: Dictionary = _sous(gu, "palier")
			_donjon_d(pa, PORTES["palier1"])
			pa["lampes"] = [true, true, true]
			pa["plaque"] = true
		"ys_glaciere":
			var gi: Dictionary = _sous(y, "givres")
			for k2 in ["visite", "visite_glaciere", "grille_ouverte"]:
				gi[k2] = true
			gi["grille_vue"] = maxi(int(gi.get("grille_vue", 0)), 1)
			var ca: Dictionary = _sous(gi, "caves")
			_donjon_d(ca, PORTES["glaciere"])
			for k3 in ["bonnet", "bouchon", "visite2"]:
				ca[k3] = true
			ca["resolu"] = {"sardines": true, "glaces": true, "grande": true, "lac": true, "miroirs": true}
		"ys_blobs":
			var bl: Dictionary = _sous(y, "blobs")
			for k4 in ["visite", "vue", "palais", "passage", "salle", "cercle", "secret", "port"]:
				bl[k4] = true
			bl["plateau"] = "livre"
			bl["pot"] = "fait"
			bl["yeux"] = {"mycelia": true, "pogo": true, "grouillebourg": true, "vertige": true}
			bl["montees"] = maxi(int(bl.get("montees", 0)), 1)
			bl["audiences"] = maxi(int(bl.get("audiences", 0)), 1)
			var cour: Dictionary = _sous(bl, "cour")
			cour["courses"] = maxi(int(cour.get("courses", 0)), 1)
			var pd: Dictionary = _sous(bl, "port_data")
			var vols: Dictionary = pd.get("vols", {}) if pd.get("vols", {}) is Dictionary else {}
			if vols.is_empty():
				vols["pogo"] = 1
			pd["vols"] = vols


# =================================================================== petits outils

## Tous les drapeaux d'un état à vrai (et les rangées de drapeaux), sauf ceux de « sauf ».
static func _vrai(d: Dictionary, sauf: Array = []) -> void:
	for k in d.keys():
		if sauf.has(k):
			continue
		var v: Variant = d[k]
		if v is bool:
			d[k] = true
		elif v is Array and not (v as Array).is_empty():
			var a: Array = v
			var drapeaux: bool = true
			for x in a:
				if not (x is bool):
					drapeaux = false
			if drapeaux:
				for i in range(a.size()):
					a[i] = true


static func _au_moins(d: Dictionary, k: String, n: int) -> void:
	d[k] = maxi(int(d.get(k, 0)), n)


static func _vus(d: Dictionary, k: String, ids: Array) -> void:
	var v: Dictionary = d.get(k, {}) if d.get(k, {}) is Dictionary else {}
	for i in ids:
		v[str(i)] = true
	d[k] = v


static func _sous(d: Dictionary, k: String) -> Dictionary:
	if not (d.get(k) is Dictionary):
		d[k] = {}
	return d[k]


## Un donjon à énigmes (enigmes_v69) : visité, ses portes ouvertes, son boss vaincu, fini.
static func _donjon(dn: Variant, portes: Array) -> void:
	if dn == null or not (dn is Object) or not ((dn as Object).get("state") is Dictionary):
		return
	_donjon_d((dn as Object).get("state"), portes)


static func _donjon_d(s: Dictionary, portes: Array) -> void:
	_vrai(s)
	for k in ["visite", "boss", "fini"]:
		s[k] = true
	_vus(s, "portes", portes)
