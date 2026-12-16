extends RefCounted
## V274 : la pêche de Maréa (le cœur des règles ; fishing_v32 s'en sert). L'auteur : « acheter divers
## équipements de pêche, un système de pêche bien plus poussé ». Ici :
##  - les espèces de Maréa (et celles de chez nous qui y vivent aussi) : où elles vivent (la lagune sous les
##    villages, le récif, le tombant, le large ; les eaux froides du Nord), à quelle heure elles mordent, ce
##    qu'elles aiment au bout de l'hameçon, leur poids, leur force, leur prix à la criée ;
##  - le matériel : quatre cannes (portée, sensibilité, solidité), deux moulinets, deux fils, des appâts (on
##    les use) et des leurres (on les garde… sauf si la ligne casse) ;
##  - la marée de Maréa (ses deux lunes, Flux et Reflux) : quand elle monte, ça mord plus vite ;
##  - le tirage d'un poisson selon tout ça.
## V275 : la pêche en bateau (à l'ancre, à la traîne) ; la plume de traîne ; les chasses du large (des oiseaux qui
## plongent sur un banc : les chasseurs du large sont dessous, ça mord bien plus vite — chasses.gd).
## Ailleurs que sur Maréa, la pêche reste celle de chez nous (fishing_v32.FISH), mais le matériel compte aussi.

const Villages = preload("res://scripts/planete_v268/villages.gd")

## Les cannes. portee : la plus longue lancée (m) ; sens : la sensibilité (la touche dure plus longtemps,
## on voit mieux les petites touches) ; solide : la ligne casse moins vite (la tension monte moins) ;
## prise : la vitesse à laquelle on ramène ; petits : les petits poissons plus souvent (bambou).
const CANNES := {
	"canne_peche": {"portee": 16.0, "sens": 1.0, "solide": 1.0, "prise": 1.0, "petits": 1.0},
	"canne_bambou": {"portee": 14.0, "sens": 1.6, "solide": 0.85, "prise": 1.1, "petits": 1.4},
	"canne_lancer": {"portee": 28.0, "sens": 1.0, "solide": 1.1, "prise": 1.0, "petits": 1.0},
	"canne_gros": {"portee": 20.0, "sens": 0.8, "solide": 1.7, "prise": 0.9, "petits": 0.6},
}
## Les moulinets (le meilleur qu'on a sert tout seul) : prise, et ce que la tension monte en moins.
const MOULINETS := {"moulinet_laiton": {"prise": 1.25, "tension": 0.9}, "moulinet_nacre": {"prise": 1.5, "tension": 0.8}}
## Les fils (chacun sert tout seul, s'il est dans le sac) : la tresse tient mieux ; le fluorocarbone, invisible
## dans l'eau claire, fait mordre plus vite.
const FILS := {"fil_tresse": {"tension": 0.8, "attente": 1.0}, "fil_fluoro": {"tension": 1.0, "attente": 0.75}}
## Les appâts (on en use un à chaque touche) et les leurres (on les garde ; perdus si la ligne casse).
const APPATS := {
	"ver_sable": {"leurre": false}, "crevette": {"leurre": false}, "calamar_appat": {"leurre": false},
	"cuiller": {"leurre": true}, "leurre_nageur": {"leurre": true}, "turlutte": {"leurre": true},
	"plume_traine": {"leurre": true},       # V275 : le leurre de la traîne (bonites, thons, coryphènes)
}
## V275 : la traîne : l'allure du bateau (m/s) et la longueur de ligne derrière lui.
const TRAINE_MIN: float = 0.7
const TRAINE_MAX: float = 4.2
const TRAINE_LONG: float = 24.0

## Les espèces. zones : le poids de chaque zone (lagune, recif, tombant, large ; « froid » : le récif et le tombant
## des villages du Nord) ; heures : jour, nuit, aube (et le soir), tout ; appats : ce qui les fait mordre (× ce
## nombre ; sans rien, × 0,5) ; poids (kg) ; force (0..1, le combat) ; prix à la criée (pièces).
const ESPECES := {
	"sardine": {"zones": {"lagune": 4.0, "recif": 2.0}, "heures": "tout", "appats": {"ver_sable": 2.5, "crevette": 1.2}, "poids": [0.08, 0.25], "force": 0.22, "prix": 1},
	"rouget": {"zones": {"lagune": 2.5, "recif": 2.0}, "heures": "jour", "appats": {"ver_sable": 3.0, "crevette": 1.5}, "poids": [0.1, 0.5], "force": 0.3, "prix": 3},
	"girelle": {"zones": {"recif": 3.0, "lagune": 1.0}, "heures": "jour", "appats": {"ver_sable": 2.5, "crevette": 2.0}, "poids": [0.05, 0.3], "force": 0.25, "prix": 2, "chaud": true},
	"mulet": {"zones": {"lagune": 2.5}, "heures": "jour", "appats": {"ver_sable": 2.0}, "poids": [0.4, 2.5], "force": 0.5, "prix": 4},
	"sar": {"zones": {"lagune": 1.5, "recif": 2.0}, "heures": "aube", "appats": {"crevette": 3.0, "ver_sable": 1.5}, "poids": [0.2, 1.5], "force": 0.45, "prix": 5},
	"dorade": {"zones": {"lagune": 1.2, "recif": 1.6}, "heures": "jour", "appats": {"crevette": 3.0, "calamar_appat": 1.2}, "poids": [0.4, 2.2], "force": 0.52, "prix": 4, "chaud": true},
	"seiche": {"zones": {"lagune": 1.5, "recif": 1.5}, "heures": "nuit", "appats": {"turlutte": 6.0}, "poids": [0.3, 2.0], "force": 0.35, "prix": 6},
	"chirurgien": {"zones": {"recif": 2.0}, "heures": "jour", "appats": {"crevette": 2.5}, "poids": [0.2, 0.8], "force": 0.35, "prix": 5, "chaud": true},
	"poisson_perroquet": {"zones": {"recif": 1.2}, "heures": "jour", "appats": {"crevette": 2.0}, "poids": [0.6, 2.5], "force": 0.55, "prix": 7, "village": "lagon_clair"},
	"baliste": {"zones": {"recif": 1.2}, "heures": "jour", "appats": {"crevette": 2.0, "calamar_appat": 2.0}, "poids": [0.5, 2.5], "force": 0.6, "prix": 7, "chaud": true},
	"maquereau": {"zones": {"recif": 1.5, "tombant": 1.5, "large": 2.0}, "heures": "jour", "appats": {"cuiller": 3.5, "plume_traine": 2.5, "ver_sable": 1.0}, "poids": [0.3, 1.0], "force": 0.38, "prix": 2, "chasse": true},
	"bar": {"zones": {"recif": 1.0, "tombant": 1.5}, "heures": "aube", "appats": {"leurre_nageur": 3.0, "crevette": 1.5, "cuiller": 1.5}, "poids": [0.6, 3.0], "force": 0.58, "prix": 5},
	"rascasse": {"zones": {"recif": 1.0, "tombant": 1.5}, "heures": "nuit", "appats": {"calamar_appat": 2.5, "crevette": 1.5}, "poids": [0.2, 1.2], "force": 0.4, "prix": 8},
	"morue": {"zones": {"froid": 6.0}, "heures": "tout", "appats": {"calamar_appat": 2.5, "ver_sable": 1.5}, "poids": [1.0, 8.0], "force": 0.6, "prix": 6},
	"merou": {"zones": {"tombant": 1.2, "recif": 0.3}, "heures": "tout", "appats": {"calamar_appat": 3.0}, "poids": [3.0, 14.0], "force": 0.82, "prix": 12},
	"congre": {"zones": {"tombant": 1.5, "recif": 0.4}, "heures": "nuit", "appats": {"calamar_appat": 3.5}, "poids": [2.0, 15.0], "force": 0.8, "prix": 9},
	"denti": {"zones": {"tombant": 1.2}, "heures": "aube", "appats": {"leurre_nageur": 3.0, "calamar_appat": 1.5}, "poids": [1.0, 8.0], "force": 0.7, "prix": 11},
	"barracuda": {"zones": {"recif": 0.3, "tombant": 1.0, "large": 1.0}, "heures": "jour", "appats": {"cuiller": 2.5, "leurre_nageur": 3.0, "plume_traine": 1.0}, "poids": [1.5, 10.0], "force": 0.75, "prix": 10, "chaud": true},
	"bonite": {"zones": {"large": 2.0, "tombant": 0.5}, "heures": "jour", "appats": {"cuiller": 3.0, "plume_traine": 4.0}, "poids": [1.0, 5.0], "force": 0.65, "prix": 9, "chasse": true},
	"coryphene": {"zones": {"large": 1.2}, "heures": "jour", "appats": {"leurre_nageur": 3.0, "plume_traine": 2.5}, "poids": [3.0, 15.0], "force": 0.8, "prix": 14, "chaud": true, "chasse": true},
	"thon_rouge": {"zones": {"large": 0.35}, "heures": "aube", "appats": {"leurre_nageur": 2.5, "plume_traine": 3.0, "calamar_appat": 1.5}, "poids": [20.0, 120.0], "force": 0.98, "prix": 60, "chasse": true},
	"espadon": {"zones": {"large": 0.08}, "heures": "nuit", "appats": {"calamar_appat": 3.0}, "poids": [50.0, 200.0], "force": 1.0, "prix": 90},
	"lune_argent": {"zones": {"tombant": 0.05, "recif": 0.015}, "heures": "nuit", "appats": {"calamar_appat": 1.5, "turlutte": 1.5}, "poids": [5.0, 12.0], "force": 0.9, "prix": 0, "legende": true},
	"vieille_botte": {"zones": {"lagune": 0.5, "recif": 0.3, "tombant": 0.2, "large": 0.1}, "heures": "tout", "appats": {}, "poids": [0.6, 1.2], "force": 0.08, "prix": 0, "sans_appat": true},
}

## L'ordre du carnet de pêche (de la lagune au large), et les poissons de chez nous qui ne vivent pas ici.
const ORDRE := ["sardine", "rouget", "girelle", "mulet", "sar", "dorade", "seiche", "chirurgien", "poisson_perroquet", "baliste",
	"maquereau", "bar", "rascasse", "morue", "merou", "congre", "denti", "barracuda", "bonite", "coryphene", "thon_rouge", "espadon", "lune_argent"]
const CHEZ_NOUS := ["poisson_lune"]
## Où les chercher (le carnet le dit pour les espèces qu'on n'a pas encore prises).
const INDICES := {
	"lagune": "dans la lagune, sous les villages", "recif": "sur le récif, autour des villages", "tombant": "au tombant, là où le récif plonge",
	"large": "au large, au-dessus des grands fonds", "froid": "dans les eaux froides du Nord",
}
const HEURES_MOTS := {"jour": "le jour", "nuit": "la nuit", "aube": "à l'aube et au crépuscule", "tout": "à toute heure"}


# =================================================================== le matériel

static func canne(id: String) -> Dictionary:
	return CANNES.get(id, CANNES["canne_peche"])


## Le meilleur moulinet du sac (ou rien : {"prise": 1, "tension": 1}).
static func moulinet(inv: Node) -> Dictionary:
	var best: Dictionary = {"prise": 1.0, "tension": 1.0, "id": ""}
	for id in MOULINETS:
		if inv != null and int(inv.count(id)) > 0 and float(MOULINETS[id]["prise"]) > float(best["prise"]):
			best = (MOULINETS[id] as Dictionary).duplicate()
			best["id"] = id
	return best


## Ce que les fils du sac changent : la tension (× ce nombre) et l'attente avant la touche.
static func fils(inv: Node) -> Dictionary:
	var t: float = 1.0
	var a: float = 1.0
	for id in FILS:
		if inv != null and int(inv.count(id)) > 0:
			t *= float(FILS[id]["tension"])
			a *= float(FILS[id]["attente"])
	return {"tension": t, "attente": a}


static func est_appat(id: String) -> bool:
	return APPATS.has(id)


static func est_leurre(id: String) -> bool:
	return APPATS.has(id) and bool(APPATS[id]["leurre"])


# =================================================================== la marée et l'heure

## La marée de Maréa : deux lunes, une marée haute toutes les 12 h 25 environ, décalée de 50 min chaque jour.
## Rend [hauteur 0..1, « montante » / « descendante » / « haute » / « basse »].
static func maree(heure: float, jour: int) -> Array:
	var t: float = float(jour) * 24.0 + heure
	var ph: float = fposmod(t / 12.42, 1.0)
	var h: float = 0.5 + 0.5 * cos(TAU * ph)
	var d: float = -sin(TAU * ph)          # la dérivée : > 0, elle monte
	var mot: String = "montante" if d > 0.35 else ("descendante" if d < -0.35 else ("haute" if h > 0.5 else "basse"))
	return [h, mot]


## La part de la journée : « jour », « nuit », « aube » (l'aube et le crépuscule).
static func moment(heure: float) -> String:
	if (heure >= 5.0 and heure < 8.0) or (heure >= 18.0 and heure < 21.0):
		return "aube"
	if heure >= 8.0 and heure < 18.0:
		return "jour"
	return "nuit"


static func _mult_heure(pref: String, m: String) -> float:
	if pref == "tout" or pref == m:
		return 1.0 if pref == "tout" else 2.2
	if pref == "aube":
		return 0.6
	if pref == "nuit":
		return 0.12 if m == "jour" else 0.5
	if pref == "jour":
		return 0.15 if m == "nuit" else 0.6
	return 1.0


# =================================================================== le tirage

## Le poids de chaque espèce ici et maintenant : la zone (et le froid du Nord), l'heure, l'appât, le village.
## V275 : « chasse » : le flotteur, le leurre est dans une chasse (les chasseurs du large × 4, les bottes bien moins).
static func poids_especes(zone: String, froid: bool, village: String, heure: float, appat: String, chasse: bool = false) -> Dictionary:
	var out: Dictionary = {}
	var m: String = moment(heure)
	for id in ESPECES:
		var e: Dictionary = ESPECES[id]
		var z: Dictionary = e["zones"]
		var w: float = 0.0
		if froid and z.has("froid") and (zone == "recif" or zone == "tombant"):
			w = float(z["froid"])
		elif not z.has("froid") or z.size() > 1:
			w = float(z.get(zone, 0.0))
		if w <= 0.0:
			continue
		if froid and bool(e.get("chaud", false)):
			continue
		if e.has("village") and str(e["village"]) != village:
			continue
		w *= _mult_heure(str(e["heures"]), m)
		var ap: Dictionary = e["appats"]
		if bool(e.get("sans_appat", false)):
			w *= 1.6 if appat == "" else 0.6
		elif appat == "":
			w *= 0.5
		elif ap.has(appat):
			w *= float(ap[appat])
		else:
			w *= 0.25 if est_leurre(appat) else 0.5
		if chasse:
			w *= 4.0 if bool(e.get("chasse", false)) else (0.2 if bool(e.get("sans_appat", false)) else 1.0)
		out[id] = w
	return out


## Tire un poisson : [id, kg, force]. « petits » (la canne de bambou) favorise les petits spécimens.
static func tirer(rng: RandomNumberGenerator, zone: String, froid: bool, village: String, heure: float, appat: String, petits: float = 1.0, chasse: bool = false) -> Array:
	var w: Dictionary = poids_especes(zone, froid, village, heure, appat, chasse)
	var total: float = 0.0
	for id in w:
		total += float(w[id])
	if total <= 0.0:
		return ["vieille_botte", 0.8, 0.08]
	var r: float = rng.randf() * total
	var pris: String = "vieille_botte"
	for id2 in w:
		r -= float(w[id2])
		if r <= 0.0:
			pris = id2
			break
	var e: Dictionary = ESPECES[pris]
	var p: Array = e["poids"]
	var kg: float = snappedf(lerpf(float(p[0]), float(p[1]), pow(rng.randf(), 1.8 * petits)), 0.01)
	return [pris, kg, float(e["force"])]


## Où est le flotteur (monde) sur Maréa : [zone, froid, village, profondeur].
static func ou(centre: Vector3, p: Vector3) -> Array:
	var x: float = p.x - centre.x
	var z: float = p.z - centre.z
	var zr: Array = Villages.zone_rel(x, z)
	var v: Dictionary = Villages.VILLAGES[int(zr[1])]
	return [str(zr[0]), str(v["style"]) == "nord", str(v["id"]), Villages.MER - Villages.fond_rel(x, z)]


static func prix(id: String) -> int:
	return int((ESPECES.get(id, {}) as Dictionary).get("prix", 0))


# =================================================================== le carnet de pêche

const NOMS_MAREE := {"montante": "marée montante : ça mord plus vite", "descendante": "marée descendante", "haute": "marée haute", "basse": "marée basse"}
const NOMS_MOMENT := {"jour": "le jour", "nuit": "la nuit", "aube": "l'aube ou le crépuscule"}


## Le texte de l'onglet Pêche du carnet de voyage (carnet_v56) : ici et maintenant, le matériel, les espèces.
static func texte_carnet(main: Node) -> String:
	var f: Node = main.get("fishing_v32")
	var inv: Node = main.get("inventory_v28")
	var st: Dictionary = f.stats if f != null else {}
	var esp: Dictionary = st.get("especes", {})
	var recs: Dictionary = st.get("records", {})
	var or_c: String = "[color=#ffd27a]"
	var s: String = "[font_size=30]%s[b]Carnet de pêche[/b][/color][/font_size]\n\n" % or_c
	# ici et maintenant
	var t56: Node = main.get("temps_v56")
	var h: float = float(t56.hour) if t56 != null else 12.0
	var j: int = int(t56.day_count) if t56 != null else 1
	var mr: Array = maree(h, j)
	s += "[b]Maintenant[/b] — %s — %s\n" % [str(NOMS_MOMENT[moment(h)]), str(NOMS_MAREE[mr[1]])]
	# le matériel
	var en_main: String = str(inv.equipped) if inv != null else ""
	var canne_txt: String = "aucune canne en main"
	if inv != null and CANNES.has(en_main):
		canne_txt = str(inv.ITEMS[en_main]["name"])
	var ap: String = str(f.get("appat")) if f != null else ""
	var ap_txt: String = str(inv.ITEMS[ap]["name"]) if inv != null and ap != "" and inv.ITEMS.has(ap) else "rien d'accroché"
	s += "[b]Canne[/b] — %s\n" % canne_txt
	s += "[b]À l'hameçon[/b] — %s\n" % ap_txt
	var mo: Dictionary = moulinet(inv)
	var sac: Array = []
	if str(mo.get("id", "")) != "":
		sac.append(str(inv.ITEMS[mo["id"]]["name"]))
	for idf in FILS:
		if inv != null and int(inv.count(idf)) > 0:
			sac.append(str(inv.ITEMS[idf]["name"]))
	s += "[b]Dans le sac[/b] — %s\n\n" % (" • ".join(sac) if not sac.is_empty() else "ni moulinet ni fil de rechange")
	# les chiffres
	var n_esp: int = 0
	for id in ORDRE:
		if int(esp.get(id, 0)) > 0:
			n_esp += 1
	s += "[b]Poissons pêchés[/b] — %d\n" % int(st.get("total", 0))
	if int(st.get("traine", 0)) > 0:
		s += "[b]À la traîne[/b] — %d\n" % int(st.get("traine", 0))
	if int(st.get("harpon", 0)) > 0:
		s += "[b]Au harpon[/b] — %d\n" % int(st.get("harpon", 0))
	# V277 : les concours de Grand-Ponton
	var co: Dictionary = st.get("concours", {}) if st.get("concours", {}) is Dictionary else {}
	if int(co.get("joues", 0)) > 0:
		s += "[b]Concours[/b] — %s\n" % ("%d joués, %d gagnés, %d podiums" % [int(co.get("joues", 0)), int(co.get("gagnes", 0)), int(co.get("podiums", 0))])
	s += "[b]Espèces de Maréa[/b] — %d sur %d\n" % [n_esp, ORDRE.size()]
	if str(st.get("record_id", "")) != "" and inv != null and inv.ITEMS.has(str(st["record_id"])):
		s += "[b]Le plus gros[/b] — %s — %s\n" % [str(inv.ITEMS[str(st["record_id"])]["name"]), _kg(float(st.get("record_kg", 0.0)))]
	s += "\n[font_size=24]%s[b]Les poissons de Maréa[/b][/color][/font_size]\n" % or_c
	for id2 in ORDRE:
		var e: Dictionary = ESPECES[id2]
		var n: int = int(esp.get(id2, 0))
		if n > 0 and inv != null and inv.ITEMS.has(id2):
			s += "[color=#8fd18f]✓[/color] [b]%s[/b] — pris %d fois — record %s\n" % [str(inv.ITEMS[id2]["name"]), n, _kg(float(recs.get(id2, 0.0)))]
		else:
			s += "[color=#9aa7b0]?  %s — %s%s[/color]\n" % [_ou_texte(e), str(HEURES_MOTS[e["heures"]]), " — légende" if bool(e.get("legende", false)) else ""]
	# V275 : en bateau
	s += "\n[font_size=24]%s[b]En bateau[/b][/color][/font_size]\n" % or_c
	s += "%s\n" % "À l'ancre, au large : on lance comme du quai, au-dessus des grands fonds."
	s += "%s\n" % "À la traîne : un leurre au bout de la ligne, une allure douce, le leurre file derrière le bateau."
	s += "%s\n" % "Des oiseaux qui plongent au large : une chasse. Le banc est dessous : ça mord bien plus vite."
	# V276 : sous l'eau
	s += "\n[font_size=24]%s[b]Sous l'eau[/b][/color][/font_size]\n" % or_c
	s += "%s\n" % "Au fusil harpon : approche doucement, reste immobile, les poissons viennent voir. Fonce, ils filent."
	s += "%s\n" % "Les méduses piquent près de la surface (la combinaison protège). Les murènes mordent qui frôle leur trou."
	s += "%s\n" % "Au large, les requins viennent quand un poisson saigne. Un coup de harpon les fait fuir."
	s += "\n[font_size=24]%s[b]Les poissons de chez nous[/b][/color][/font_size]\n" % or_c
	for id3 in ["sardine", "maquereau", "dorade", "bar", "poisson_perroquet", "merou", "poisson_lune"]:
		var n3: int = int(esp.get(id3, 0))
		if inv != null and inv.ITEMS.has(id3):
			s += ("[color=#8fd18f]✓[/color] [b]%s[/b] — pris %d fois — record %s\n" % [str(inv.ITEMS[id3]["name"]), n3, _kg(float(recs.get(id3, 0.0)))]) if n3 > 0 else ("[color=#9aa7b0]?  %s[/color]\n" % str(inv.ITEMS[id3]["name"]))
	return s


static func _ou_texte(e: Dictionary) -> String:
	var z: Dictionary = e["zones"]
	var best: String = ""
	var bw: float = -1.0
	for k in z:
		if float(z[k]) > bw:
			bw = float(z[k])
			best = k
	return str(INDICES.get(best, "quelque part dans la mer"))


static func _kg(kg: float) -> String:
	if kg <= 0.0:
		return "—"
	return ("%.2f kg" % kg).replace(".", ",")
