extends RefCounted
## V236 : les Éclats de Vertige, le peuple des aventuriers des récifs du vide (Ysmara). Une peau de basalte,
## des cristaux qui poussent sur le crâne et les épaules et qui luisent : dans le noir, un Éclat s'éclaire
## tout seul. On ne naît pas chez eux : on « se détache » de la paroi. Ils descendent dans le Grand Gouffre
## depuis toujours, encordés, et remontent raconter. Ils appellent les visiteurs « Peau-tendre ». Chaque
## soir (20 h – 1 h), la Veillée des Retours autour du Fanal : on compte ceux qui sont remontés.
##  - La Guilde des Sondeurs : Maître Silex (le maître de la Guilde), Opale (la greffière) ;
##  - la ville : Gabbro (la taverne « Le Dernier Piton »), Mamie Scorie (la soupe de la Veillée), Pyrite (la
##    forge aux pitons), Quartz (le cartographe), Mica (l'équipement), Basalte (le Grand Treuil) ;
##  - les Sondeurs qu'on croise à la Guilde : Onyx (le bouclier), Druse (la soigneuse), Fulgurite (la mage),
##    Jais (l'éclaireuse), Grenat (le bretteur), Tuf (le porteur), Géode (le barde).
## Tous sont des adultes. Même cerveau et même vie réglée par l'heure que les autres habitants. Leur corps :
## chacun emprunte celui d'un aventurier de Montjoie (clé « corps »), retouché (« look64 », fabriqué par
## complete()) : la peau de la fiche (« teinte »), les étoffes de la fiche, le crâne nu ; par-dessus, les
## yeux qui luisent (fiche « demon ») et ce qui fait un Éclat (fiche « eclat » : la couleur du cristal, la
## crête, les épaules — pnj_eclat_v236.gd). Les lieux : planete_v222/vertige.gd.

const Azur = preload("res://scripts/pnj/azur_habitants_v56.gd")

const COMMON := {
	"au_revoir": [
		{"t": "Corde tendue, {surnom}. Et que ton cristal luise.", "si": {}, "geste": "salut"},
		{"t": "Reste pour la Veillée ! On compte ceux qui remontent, et on écoute ce qu'ils ont vu.", "si": {"soir": true}, "geste": "salut"},
	],
	"frappe": [{"t": "Hé ! Tu vas t'ébrécher la main, Peau-tendre. C'est du basalte, là-dessous.", "si": {}, "geste": "colere", "humeur": -0.4}],
	"cadeau_neutre": [{"t": "Un objet d'en haut ? Merci. Ça ira dans la vitrine de la Guilde, avec les autres curiosités.", "si": {}}],
	"cadeau_aime": [{"t": "{dernier_cadeau} ! Regarde : mes cristaux en clignotent. Chez nous, c'est rougir.", "si": {}, "geste": "rire"}],
	"cadeau_deteste": [{"t": "Ah. C'est… mou. Merci quand même, {surnom}.", "si": {}, "humeur": -0.1}],
	"cadeau_refus": [{"t": "Garde ta lame. Ici, une arme se prête à celui qui descend avec toi, pas à celui qui reste en haut.", "si": {}}],
	"souvenir": [{"t": "Si je me souviens de toi ? Un Éclat n'oublie pas qui a tenu sa corde, {surnom}.", "si": {}}],
	"quete_inconnue": [{"t": "Rien de perdu pour moi. Va voir à la Guilde : le tableau des descentes est toujours plein.", "si": {}}],
	"blague": [
		{"t": "Pourquoi un Éclat ne se perd jamais dans le noir ? Parce qu'il se suit lui-même. … Elle marche mieux en bas.", "si": {}, "geste": "rire"},
		{"t": "Qu'est-ce qui tombe sans se faire mal ? La nuit. Et Tuf, mais lui, il se plaint après.", "si": {}, "geste": "rire"},
	],
	"boutique": [{"t": "Regarde, soupèse, tire dessus : si ça casse ici, ça ne cassera pas en bas. Tu as {pieces} pièces.", "si": {}}],
	"boutique_fermee": [{"t": "Fermé. Je suis à la Veillée, ou je dors, ou je suis en bas. Reviens.", "si": {}}],
	"achat": [{"t": "{objet}, pour {prix} pièces. Vérifie-le avant de descendre, pas pendant.", "si": {}, "geste": "salut"}],
	"achat_pauvre": [{"t": "Il en faut {prix}, tu en as {pieces}. Descends d'abord, tu remonteras plus riche.", "si": {}}],
	"achat_deja": [{"t": "Tu en as déjà un. Un Sondeur chargé est un Sondeur lent.", "si": {}}],
	"achat_plein": [{"t": "Ton sac déborde, {surnom}. En bas, ce qui déborde tombe.", "si": {}, "geste": "rire"}],
	"vente": [{"t": "Pour ça, {prix} pièces. Prix de la Guilde, le même pour tous.", "si": {}}],
	"vente_lot": [{"t": "Tout le lot ? Belle remontée ! {prix} pièces.", "si": {}, "geste": "rire"}],
	"marchande_oui": [{"t": "Tu tires sur le prix comme sur une corde. Bon. Un peu moins.", "si": {}, "geste": "rire"}],
	"marchande_non": [{"t": "Non. Ce prix-là est gravé, et chez nous on grave dans le basalte.", "si": {}}],
	"marchande_deja": [{"t": "On a déjà discuté aujourd'hui. Une fois par jour.", "si": {}}],
}

const BASE := {
	"prefixes": {
		"joie": ["Par le Fanal !", "Ha ! Corde tendue !", "Ça, c'est une belle remontée !", "Mes cristaux en chantent !"],
		"neutre": ["Voyons…", "Bon.", "Hm.", "Ça dépend de la corde."],
		"triste": ["Mon cristal en pâlit…", "Ah, misère.", "Ça s'éteint, là-dedans…", "Pff."],
		"colere": ["Par le vide !", "Nom d'un piton !", "Tu m'ébrèches !", "Grr."],
	},
	"tics": ["Corde tendue.", "Parole d'Éclat.", "On remonte toujours.", "Que ton cristal luise."],
	"humeur_mots": [[0.6, "le cristal qui luit fort"], [0.25, "le cristal clair"], [-0.25, "un peu terne"], [-0.6, "le cristal pâle"], [-2.0, "prêt à se fendre"]],
	"surnoms": [[0, "Peau-tendre"], [25, "petit caillou"], [50, "tête de piton"], [75, "demi-Éclat"], [95, "Éclat d'honneur"]],
}

## Les peaux de basalte, les cristaux, les étoffes.
const NUIT := [0.11, 0.12, 0.18]
const ANTHRACITE := [0.15, 0.15, 0.17]
const ARDOISE := [0.17, 0.2, 0.27]
const BRUN := [0.2, 0.15, 0.13]
const PRUNE := [0.18, 0.12, 0.21]
const C_CYAN := [0.3, 0.9, 1.0]
const C_VIOLET := [0.72, 0.45, 1.0]
const C_ROSE := [1.0, 0.45, 0.75]
const C_OR := [1.0, 0.78, 0.3]
const C_VERT := [0.4, 1.0, 0.6]
const C_BLANC := [0.85, 0.95, 1.0]
const C_ROUGE := [1.0, 0.36, 0.3]
const E_CUIR := [0.42, 0.27, 0.15]
const E_TOILE := [0.62, 0.53, 0.36]
const E_ROUGE := [0.62, 0.16, 0.13]
const E_BLEU := [0.16, 0.3, 0.46]
const E_VERT := [0.2, 0.38, 0.26]
const E_SUIE := [0.2, 0.19, 0.21]
const E_OCRE := [0.7, 0.5, 0.22]
const E_IVOIRE := [0.86, 0.82, 0.7]

## Les lieux de la ville que les agendas peuvent nommer (vertige.gd), plus « maison ».
const SPOTS := ["fanal_1", "fanal_2", "fanal_3", "fanal_4", "fanal_5", "fanal_6", "fanal_7", "fanal_8", "fanal_9", "fanal_10", "fanal_11", "fanal_12",
	"fanal_13", "fanal_14", "fanal_15", "place_banc_1", "place_banc_2", "place_banc_3", "guilde_comptoir", "guilde_maitre", "guilde_tableau",
	"guilde_table_1", "guilde_table_1b", "guilde_table_2", "guilde_table_2b", "guilde_table_3", "guilde_table_3b", "guilde_perron",
	"taverne_comptoir", "taverne_table_1", "taverne_table_2", "taverne_table_3", "forge", "forge_2", "cartes", "cartes_2", "equipement",
	"equipement_2", "treuil", "treuil_2", "belvedere_1", "belvedere_2", "belvedere_3", "entree", "entree_2", "rue_spot_0", "rue_spot_1",
	"rue_spot_2", "rue_spot_3", "rue_spot_4", "rue_spot_5", "rue_spot_6", "rue_spot_7"]


static func L(t: String, si: Dictionary = {}, geste: String = "") -> Dictionary:
	return Azur.L(t, si, geste)


static func complete(d: Dictionary) -> Dictionary:
	var out: Dictionary = d.duplicate(true)
	var rep: Dictionary = out.get("repliques", {})
	for k in COMMON:
		if not rep.has(k):
			rep[k] = COMMON[k]
	out["repliques"] = rep
	for k in ["prefixes", "tics", "humeur_mots", "surnoms"]:
		if not out.has(k):
			out[k] = BASE[k]
	out = Azur.complete(out)
	out["groupe"] = "vertige"
	out["village"] = "vertige"
	if not out.has("maison"):
		out["maison"] = "porte_" + str(out.get("id", ""))
	var ec: Dictionary = out.get("eclat", {})
	var cr: Array = ec.get("cristal", C_CYAN)
	# les yeux luisent de la couleur du cristal (fiche « demon » : rien d'autre d'un démon)
	if not out.has("demon"):
		out["demon"] = {"lueur": cr}
	elif not (out["demon"] as Dictionary).has("lueur"):
		(out["demon"] as Dictionary)["lueur"] = cr
	# leur corps : celui d'un aventurier de Montjoie (clé « corps »), à la peau de basalte, le crâne nu
	if out.has("corps") and not out.has("look64"):
		var t: Array = out.get("teinte", NUIT)
		var az: Dictionary = out.get("azur", {})
		out["look64"] = {"peau": t, "poils": [t[0] * 0.55, t[1] * 0.55, t[2] * 0.6], "sourcils": [t[0] * 0.5, t[1] * 0.5, t[2] * 0.55],
			"levres": [t[0] * 0.8 + 0.03, t[1] * 0.75, t[2] * 0.85 + 0.03], "levres_force": 0.5, "rose": 0.0, "iris": cr, "fard_force": 0.0,
			"cils": [0.05, 0.05, 0.08], "cheveux_style": "", "crane": 0.0, "cheveux": t, "fard": t,
			"sans": ["ch_cuisinier", "ch_bonnet", "ch_sorcier", "ch_casque", "ch_capuche"]}
		# la tenue de Sondeur : du cuir, de la toile, une couleur à soi (« tenue » : les pièces, dans l'ordre)
		if out.has("tenue"):
			(out["look64"] as Dictionary)["tenue"] = _tenue(out["tenue"], az.get("haut", E_TOILE), az.get("haut2", E_ROUGE))
		else:
			(out["look64"] as Dictionary)["habits"] = az.get("haut", E_CUIR)
			(out["look64"] as Dictionary)["habits2"] = az.get("haut2", E_TOILE)
	return out


## Les pièces d'une tenue, à leurs couleurs : le cuir reste du cuir, la toile prend « haut », ce qui flotte
## (cape, veste, jupe, tunique) prend « accent ».
static func _tenue(noms: Array, haut: Array, accent: Array) -> Array:
	var out: Array = []
	for n in noms:
		var nom: String = str(n)
		var g: Dictionary = {"v": nom, "c": haut, "tissu": "toile"}
		if nom in ["gilet", "ceinture_ample", "bavette"]:
			g["c"] = E_CUIR
			g["tissu"] = "cuir"
		elif nom in ["bottes", "bottes_hautes", "chaussures"]:
			g["c"] = [0.24, 0.16, 0.1]
			g["tissu"] = "cuir"
		elif nom in ["tablier", "tablier_sur_longue"]:
			g["c"] = E_TOILE
			g["tissu"] = "lin"
		elif nom in ["pantalon", "collant"]:
			g["c"] = [0.25, 0.23, 0.21]
			g["poches"] = 1.0
		elif nom in ["cape", "veste", "jupe_longue", "tunique_haut", "tunique_bas"]:
			g["c"] = accent
			g["tissu"] = "laine"
		elif nom in ["chemise_longue", "chemise_courte", "corsage", "corsage_long"]:
			g["tissu"] = "lin"
			g["boutons"] = 1.0
		out.append(g)
	return out


static func all_profiles() -> Array:
	var out: Array = []
	for d in _all():
		out.append(complete(d))
	return out


static func _all() -> Array:
	return [
		# ================================================================ la Guilde des Sondeurs
		{"id": "silex", "corps": "hugues", "nom": "Maître Silex", "titre": "maître de la Guilde des Sondeurs", "tenue": ["chemise_longue", "gilet", "pantalon", "bottes_hautes", "ceinture_ample", "cape"],
			"agenda": [[8, 12, "guilde_maitre"], [12, 13, "taverne_table_1"], [13, 18, "guilde_maitre"], [18, 20, ["belvedere_1", "treuil_2", "place_banc_1"]], [20, 1, "fanal_1"], [1, 8, "maison"]],
			"azur": {"coiffure": "chauve", "haut": E_IVOIRE, "haut2": E_OCRE, "taille": 1.0},
			"teinte": ANTHRACITE, "eclat": {"cristal": C_OR, "crete": "couronne", "epaules": 1.3, "bras": 1.0, "taille": 1.06},
			"humeur_base": 0.4, "traits": {"bavard": 0.5, "humour": 0.4, "curiosite": 0.6, "susceptible": 0.3, "rancunier": 0.2},
			"aime": {"eclat_cristal": 2.5, "obsidienne": 2.5, "carte_tresor": 2.0, "hydromel": 1.5}, "deteste": {"vieille_botte": -0.5},
			"repliques": {
				"accueil": [
					L("Halte, Peau-tendre. Tu es à Vertige, au bord du Grand Gouffre, et devant le maître de la Guilde des Sondeurs. Ici on descend, on regarde, on remonte, on raconte. Dans cet ordre.", {"visites_max": 0}, "salut"),
					L("{surnom}. Tes bottes ont encore de la poussière d'en haut. Ça se corrige.", {"visites_min": 1}),
				],
				"humeur": [L("Mon cristal luit droit. Personne n'est en retard à la remontée : c'est une bonne journée.", {})],
				"lui": [
					L("J'ai sondé le Gouffre quarante ans. J'en ai vu le troisième palier. Personne n'a vu le fond. Certains disent qu'il n'y en a pas : ce sont ceux qui ne sont pas descendus.", {}),
					L("Ma couronne ? Elle a poussé toute seule, l'année où j'ai ramené ma cordée entière d'un éboulement. Les cristaux savent ces choses-là.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Vertige tient au bord par ses pitons, et par l'habitude. Les Trognes clouent, les Givrés sculptent, les Nyctals font pousser. Nous, on s'accroche.", {}),
					L("La Guilde prend qui veut descendre, d'où qu'il vienne. Même une Peau-tendre. Bientôt, le tableau des descentes s'ouvrira aux étrangers : reviens me voir.", {"sujet_min": ["ile", 1], "pas_trouve": "sondeur_inscrit"}),
					L("Tu as ta carte et ta Corde. Le tableau des descentes t'est ouvert : commence par l'épreuve de cordée. Viens me la demander.", {"a_trouve": "sondeur_inscrit", "pas_trouve": "nid_vertige"}),
					L("Ta cordée est revenue entière du nid. Je l'ai dit à la Veillée. Personne n'a applaudi : chez nous, on hoche la tête. Tout le monde a hoché la tête.", {"a_trouve": "nid_vertige"}),
				],
				"rumeur": [L("On raconte que le fond du Gouffre donne sur l'autre côté de la planète. Si c'est vrai, quelqu'un a très mal rangé le monde.", {}, "rire")],
				"interpelle": [L("Toi, la Peau-tendre ! Approche, qu'on voie si tu as le pied sûr.", {"visites_max": 0}, "salut"), L("{surnom} ! Viens, j'ai une carte à te montrer.", {"visites_min": 1})],
			}},
		{"id": "opale", "corps": "eglantine", "nom": "Opale", "titre": "greffière de la Guilde des Sondeurs", "tenue": ["corsage_long", "jupe_longue", "ceinture_ample", "bottes"],
			"agenda": [[8, 19, "guilde_comptoir"], [19, 20, "taverne_table_2"], [20, 1, "fanal_2"], [1, 8, "maison"]],
			"azur": {"coiffure": "chauve", "haut": E_IVOIRE, "haut2": E_BLEU, "taille": 1.0},
			"teinte": ARDOISE, "eclat": {"cristal": C_ROSE, "crete": "touffe", "epaules": 0.6, "taille": 0.97},
			"humeur_base": 0.7, "traits": {"bavard": 0.9, "humour": 0.6, "curiosite": 0.8, "susceptible": 0.2, "rancunier": 0.1},
			"aime": {"carte_postale": 2.5, "fleur_lune": 2.0, "gateau_lune": 2.0, "perle": 1.5}, "deteste": {"caillou": -0.3},
			"repliques": {
				"accueil": [
					L("Bienvenue à la Guilde des Sondeurs ! Je suis Opale, la greffière. Je note qui descend, qui remonte, et ce qu'il a vu. Toi, tu es… nouveau. Je note « nouveau ».", {"visites_max": 0}, "salut"),
					L("{surnom} ! Je t'ai gardé une ligne dans le grand registre. Elle est encore vide, mais elle est à toi.", {"visites_min": 1}, "rire"),
					L("Les cinq plaques ! Cinq lignes que je n'arrivais pas à fermer… Leurs Sondeurs étaient remontés, les étourdis avaient perdu leur plaque. Je vais dormir comme une pierre. Merci, {surnom}.", {"a_trouve": "plaques_vertige"}, "rire"),
				],
				"humeur": [L("Tout le monde est remonté hier soir. J'ai pu fermer le registre sans laisser de ligne ouverte. Je dors bien, ces jours-là.", {})],
				"lui": [
					L("Je ne descends pas. Quelqu'un doit rester en haut pour savoir qui manque. C'est le métier le plus important de la Guilde, et le plus assis.", {}, "rire"),
					L("Mon cristal est rose. Maître Silex dit que c'est parce que je m'attache trop aux gens. Il a raison, mais je ne lui dirai pas.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("J'ai cinq lignes ouvertes dans le registre : cinq Sondeurs descendus, jamais notés remontés. Leurs plaques de descente traînent quelque part dans les récifs, autour de la ville. Si tu en croises une, elle luit comme du laiton neuf : ramasse-la.", {}),
					L("Le tableau des descentes, derrière moi : chaque plaque est un endroit du Gouffre où il reste quelque chose à comprendre. Il y en a plus que de Sondeurs.", {}),
					L("Une cordée, c'est trois ou quatre. Jamais seul : en bas, c'est la corde de l'autre qui te remonte. Quand la Guilde t'inscrira, tu choisiras les tiens ici même.", {"sujet_min": ["ile", 1], "pas_trouve": "sondeur_inscrit"}),
					L("Tu veux ta carte de Sondeur ? L'épreuve d'entrée, ce sont justement ces plaques perdues. Rapporte-les toutes, et je t'inscris.", {"sujet_min": ["ile", 1], "pas_trouve": "plaques_vertige"}),
					L("Ta ligne du registre n'est plus vide ! Choisis bien ta cordée : quelqu'un devant, quelqu'un qui soigne, et quelqu'un qui chante, si tu aimes les chansons.", {"a_trouve": "sondeur_inscrit"}, "rire"),
				],
				"rumeur": [L("Grenat prétend qu'il a vu le quatrième palier. Je n'ai rien dans le registre. Et ce qui n'est pas dans le registre n'a pas eu lieu.", {}, "rire")],
				"interpelle": [L("Excuse-moi ! Tu n'es pas dans mon registre. Viens que je te note.", {"visites_max": 0}, "salut"), L("{surnom} ! Ta ligne t'attend.", {"visites_min": 1})],
			}},
		# ================================================================ la ville
		{"id": "gabbro", "corps": "ulric", "nom": "Gabbro", "titre": "tavernier du « Dernier Piton »", "tenue": ["chemise_courte", "pantalon", "chaussures", "tablier"],
			"agenda": [[9, 20, "taverne_comptoir"], [20, 1, "fanal_3"], [1, 9, "maison"]],
			"azur": {"coiffure": "chauve", "haut": E_IVOIRE, "haut2": E_CUIR, "taille": 1.0},
			"teinte": BRUN, "eclat": {"cristal": C_CYAN, "crete": "court", "epaules": 1.0, "taille": 1.1},
			"humeur_base": 0.75, "traits": {"bavard": 0.8, "humour": 0.8, "curiosite": 0.5, "susceptible": 0.2, "rancunier": 0.1},
			"aime": {"miel": 2.5, "hydromel": 2.0, "biere_naine": 2.5, "sardine": 1.5}, "deteste": {"vieille_botte": -0.5},
			"boutique": {"vend": {"pain_miel": 7, "hydromel": 12, "sardines_grillees": 8, "brochette_poisson": 9, "champignon_lune": 5}, "achete": {"miel": 4, "baies": 1, "champignon": 1, "pomme": 1, "sardine": 2}},
			"repliques": {
				"accueil": [
					L("Entre ! « Le Dernier Piton » : le dernier endroit où l'on mange chaud avant le vide, le premier quand on en revient. Gabbro. Assieds-toi, les tabourets sont vissés.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Ta place est libre. Elle l'est toujours : je la garde aux gens qui remontent.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Solide ! Le toit n'a pas bougé de la nuit. Quand on bâtit au bord, c'est le seul bulletin qui compte.", {}, "rire")],
				"lui": [
					L("J'étais Sondeur. Un jour, au deuxième palier, j'ai compris que ce que j'aimais dans la descente, c'était le repas d'après. J'ai ouvert la taverne.", {}, "rire"),
					L("Pourquoi mes tabourets sont vissés ? Viens un soir de grand vent, tu comprendras.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Les récifs du vide, c'est du basalte, du cristal et des trous. Dans les trous, il y a tout ce que les autres peuples ont perdu depuis mille ans. D'où la Guilde.", {}),
					L("Les Trognes nous vendent leur ferraille pour les pitons. On leur vend des cartes. Ils les tiennent à l'envers, mais ils paient.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [L("Tuf est rang de Première Corde depuis quinze ans. Il dit qu'il aime la vue d'en haut. Moi je dis qu'il aime ma soupe.", {}, "rire")],
				"interpelle": [L("Hé, la Peau-tendre ! Tu as une tête à avoir faim. Entre !", {"visites_max": 0}, "salut"), L("{surnom} ! C'est prêt !", {"visites_min": 1})],
			}},
		{"id": "scorie", "corps": "rissole", "nom": "Mamie Scorie", "titre": "gardienne du Fanal", "tenue": ["corsage", "jupe_longue", "chaussures", "tablier_sur_longue"],
			"agenda": [[9, 12, ["place_banc_1", "place_banc_2"]], [12, 14, "taverne_table_3"], [14, 19, ["belvedere_2", "place_banc_3", "rue_spot_2"]], [19, 1, "fanal_4"], [1, 9, "maison"]],
			"azur": {"coiffure": "chauve", "haut": E_IVOIRE, "haut2": E_ROUGE, "taille": 0.94, "vieux": true},
			"teinte": ANTHRACITE, "eclat": {"cristal": C_BLANC, "crete": "court", "epaules": 0.5, "taille": 0.92},
			"humeur_base": 0.6, "traits": {"bavard": 0.9, "humour": 0.7, "curiosite": 0.4, "susceptible": 0.3, "rancunier": 0.2},
			"aime": {"tisane_lune": 2.5, "pain_miel": 2.0, "fleur_lune": 2.0, "eclat_lune": 2.5}, "deteste": {"caillou": -0.3},
			"repliques": {
				"accueil": [
					L("Approche, que je te voie. Pas un cristal sur la tête… Pauvre petit, tu dois te cogner partout la nuit. Je suis Mamie Scorie. C'est moi qui allume le Fanal.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Tu es remonté. Je dis ça à tout le monde, tu sais. C'est mon bonjour.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Mon cristal a blanchi, mais il tient. Comme moi.", {})],
				"lui": [
					L("Chaque soir j'allume le Fanal, le grand cristal de la place. Ceux qui sont en bas le voient par les failles et savent où est le haut. J'ai soixante ans de soirs.", {}),
					L("J'ai eu trois cordées. Je suis la dernière de chacune. Alors j'allume, pour les suivantes.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("À la Veillée, on ne dit pas « adieu », on dit « corde tendue ». Ça veut dire : je tiens l'autre bout.", {}),
					L("Le Gouffre n'est pas méchant. Il est profond, c'est tout. Ce sont les gens pressés qui sont dangereux.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Au pied du Fanal, entre lui et les tabourets de la Veillée, il y a une dalle grise qui n'est pas du basalte. Un œil fermé est gravé dessus, tourné vers l'île qui flotte, comme s'il attendait qu'on le réveille.", {"pas_trouve": "oeil_vertige"}), L("La dalle du Fanal a ouvert l'œil ! Ce soir, à la Veillée, tout le monde la regardait au lieu de regarder le Fanal. Je ne suis pas jalouse. Un peu.", {"a_trouve": "oeil_vertige"}, "rire"), L("Silex fait le sévère, mais il vient chaque soir compter les lumières avec moi. Il compte deux fois.", {}, "rire")],
				"interpelle": [L("Petit ! Toi, sans lumière ! Viens là.", {"visites_max": 0}, "salut"), L("{surnom} ! Viens t'asseoir une minute.", {"visites_min": 1})],
			}},
		{"id": "pyrite", "corps": "brunehaut", "nom": "Pyrite", "titre": "forgeronne des pitons", "tenue": ["chemise_courte", "pantalon", "bottes", "tablier", "bavette"],
			"agenda": [[8, 12, "forge"], [12, 13, "taverne_table_2"], [13, 19, "forge"], [19, 20, "forge_2"], [20, 1, "fanal_5"], [1, 8, "maison"]],
			"azur": {"coiffure": "chauve", "haut": E_SUIE, "haut2": E_CUIR, "taille": 1.0},
			"teinte": NUIT, "eclat": {"cristal": C_ROUGE, "crete": "pics", "epaules": 1.5, "bras": 1.2, "taille": 1.04},
			"humeur_base": 0.45, "traits": {"bavard": 0.5, "humour": 0.5, "curiosite": 0.5, "susceptible": 0.5, "rancunier": 0.3},
			"aime": {"minerai_fer": 3.0, "obsidienne": 2.0, "coeur_magma": 3.0, "rouage": 1.5}, "deteste": {"fleur_lune": -0.3},
			"boutique": {"vend": {"epee": 60, "hache": 35, "pelle": 20}, "achete": {"minerai_fer": 6, "obsidienne": 8, "rouage": 5, "eclat_cristal": 6}},
			"repliques": {
				"accueil": [
					L("Recule d'un pas, ça gicle. Pyrite, forgeronne. Chaque piton planté dans le Gouffre sort d'ici. S'il lâche, on sait chez qui venir. Il ne lâche pas.", {"visites_max": 0}, "salut"),
					L("{surnom}. Montre tes mains. … Toujours pas de cal. On y travaillera.", {"visites_min": 1}),
				],
				"humeur": [L("Le fer chante juste aujourd'hui. Ne me fais pas perdre la note.", {})],
				"lui": [
					L("Mes cristaux sont rouges parce que je dors près de la forge. Les autres disent que c'est le caractère. Les autres parlent trop.", {}),
					L("Un piton, c'est la vie de quelqu'un au bout d'une corde. Je les essaie tous. Je me pends à chacun. Je suis encore là.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Le basalte d'ici ne se fend pas, il s'ouvre : il faut frapper au bon endroit. Comme les gens.", {}),
					L("Quand la Guilde t'ouvrira ses descentes, passe ici d'abord. On ne descend pas avec une lame d'en haut : elle ne connaît pas la pierre.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Jais rend ses pitons tordus et jure qu'elle ne s'en sert pas comme marchepieds. Les pitons, eux, ne mentent pas.", {}, "rire")],
				"interpelle": [L("Toi ! Ne touche pas à ça, c'est chaud. Viens par ici.", {"visites_max": 0}), L("{surnom} ! J'ai du travail pour deux bras.", {"visites_min": 1})],
			}},
		{"id": "quartz", "corps": "aubin", "nom": "Quartz", "titre": "cartographe du Gouffre", "tenue": ["chemise_longue", "veste", "pantalon", "bottes_hautes"],
			"agenda": [[9, 12, "cartes"], [12, 13, "taverne_table_1"], [13, 17, "cartes"], [17, 20, ["belvedere_3", "treuil", "cartes_2"]], [20, 1, "fanal_6"], [1, 9, "maison"]],
			"azur": {"coiffure": "chauve", "haut": E_IVOIRE, "haut2": E_VERT, "taille": 1.0},
			"teinte": ARDOISE, "eclat": {"cristal": C_VIOLET, "crete": "crete", "epaules": 0.7, "taille": 1.0},
			"humeur_base": 0.5, "traits": {"bavard": 0.8, "humour": 0.5, "curiosite": 1.0, "susceptible": 0.4, "rancunier": 0.2},
			"aime": {"carte_tresor": 3.0, "carte_naine": 3.0, "boussole": 2.0, "plume_corbeau": 1.5, "carte_postale": 1.5}, "deteste": {"vieille_botte": -0.4},
			"repliques": {
				"accueil": [
					L("Ne marche pas là ! … Si, là, tu peux. Tu étais sur le deuxième palier. Quartz, cartographe. Je dessine le Gouffre sans y être allé, d'après ce que les autres racontent. C'est très reposant.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Dis-moi tout ce que tu as vu aujourd'hui. Dans l'ordre. Avec les distances.", {"visites_min": 1}),
				],
				"humeur": [L("Trois cordées m'ont décrit le même couloir de trois façons. Je suis ravi : ça fait trois couloirs.", {}, "rire")],
				"lui": [
					L("Mes cartes ont un défaut : elles sont justes jusqu'à l'endroit où le dernier Sondeur a fait demi-tour. Après, j'écris « probablement ».", {}),
					L("Je n'ai pas le vertige. J'ai le contraire : dès que je vois un trou, je veux savoir ce qu'il y a dedans. C'est pour ça qu'on ne me laisse pas descendre.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Le Gouffre a des paliers, comme une maison a des étages. Sauf qu'on ne sait pas combien, ni qui a bâti la maison.", {}),
					L("Sous les récifs, la roche est creuse comme une éponge : des salles, des galeries, des portes. Des portes, tu entends ? Quelqu'un a fait des portes.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Sur ma plus vieille carte, quelqu'un avant moi a dessiné quatre petits yeux : sous l'Arbre-Mère de Mycélia, derrière le Petit Soleil de Pogo, sur la place du Grand Chaudron de Grouillebourg, au pied de notre Fanal. Et une flèche vers le ciel. J'ai mis un point d'interrogation. Il est très joli.", {"pas_trouve": "yeux_anciens"}), L("Les Nyctals disent que nos galeries rejoignent les racines de leur Arbre-Mère. J'ai mis un point d'interrogation sur la carte. Il est très joli.", {})],
				"interpelle": [L("Toi ! Tu viens de loin, toi. Tu as une carte de chez toi ? Montre !", {"visites_max": 0}), L("{surnom} ! J'ai une question sur ton monde.", {"visites_min": 1})],
			}},
		{"id": "mica", "corps": "olga", "nom": "Mica", "titre": "marchande d'équipement", "tenue": ["corsage_long", "jupe_longue", "pantalon", "chaussures", "ceinture_ample", "cape"],
			"agenda": [[9, 19, "equipement"], [19, 20, "equipement_2"], [20, 1, "fanal_7"], [1, 9, "maison"]],
			"azur": {"coiffure": "chauve", "haut": E_OCRE, "haut2": E_VERT, "taille": 1.0},
			"teinte": PRUNE, "eclat": {"cristal": C_VERT, "crete": "touffe", "epaules": 0.8, "taille": 0.98},
			"humeur_base": 0.65, "traits": {"bavard": 0.9, "humour": 0.7, "curiosite": 0.6, "susceptible": 0.3, "rancunier": 0.2},
			"aime": {"perle": 2.5, "rubis": 3.0, "bague": 2.0, "eclat_cristal": 1.5}, "deteste": {"vieille_botte": -0.6},
			"boutique": {"vend": {"potion_seve": 18, "potion_mana": 22, "pain_miel": 7, "lanterne_fee": 40, "fiole_vide": 6}, "achete": {"eclat_cristal": 7, "obsidienne": 8, "perle": 15, "rubis": 40, "champignon_lune": 3}},
			"repliques": {
				"accueil": [
					L("Bienvenue chez Mica ! Cordes, potions, lanternes pour ceux qui ne luisent pas… Tu ne luis pas. J'ai exactement ce qu'il te faut, et c'est le plus cher.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Mon client préféré. Ne le répète pas aux autres, ils sont trois à le croire.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Une cordée part demain. Une cordée qui part, c'est une cordée qui achète.", {}, "rire")],
				"lui": [
					L("J'ai essayé la descente. Une fois. Au premier palier, j'ai vendu ma corde à un Sondeur qui avait perdu la sienne. Très bon prix. J'ai dû attendre qu'on me remonte.", {}, "rire"),
					L("Tout ce que je vends a été éprouvé en bas. Par d'autres. Je ne suis pas folle.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Ce que les Sondeurs remontent, je l'achète : cristaux, vieilles pièces, choses sans nom. Les choses sans nom, c'est ce qui se vend le mieux.", {}),
					L("Les Lumens paient très cher pour nos cristaux. Ils disent que c'est pour la science. Moi je dis : ça fait joli chez eux.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Gabbro met de l'eau dans son hydromel. Je le sais : c'est moi qui lui vends l'eau.", {}, "rire")],
				"interpelle": [L("Toi, là, sans lanterne ! Viens voir, c'est pour ton bien !", {"visites_max": 0}, "salut"), L("{surnom} ! J'ai reçu du neuf !", {"visites_min": 1})],
			}},
		{"id": "basalte", "corps": "odon", "nom": "Basalte", "titre": "gardien du Grand Treuil", "tenue": ["chemise_longue", "gilet", "pantalon", "bottes_hautes", "ceinture_ample"],
			"agenda": [[7, 12, "treuil"], [12, 13, "taverne_table_3"], [13, 20, "treuil"], [20, 1, "fanal_8"], [1, 7, "maison"]],
			"azur": {"coiffure": "chauve", "haut": E_TOILE, "haut2": E_SUIE, "taille": 1.0},
			"teinte": NUIT, "eclat": {"cristal": C_CYAN, "crete": "pics", "epaules": 1.6, "bras": 1.3, "taille": 1.14},
			"humeur_base": 0.3, "traits": {"bavard": 0.2, "humour": 0.3, "curiosite": 0.3, "susceptible": 0.3, "rancunier": 0.3},
			"aime": {"biere_naine": 2.5, "ragout_nain": 2.5, "sardines_grillees": 1.5}, "deteste": {"fleur_lune": -0.2},
			"repliques": {
				"accueil": [
					L("… Basalte. Le Treuil. Personne ne descend sans moi. Personne ne remonte sans moi. … Toi, tu ne descends pas encore. Ordre de la Guilde.", {"visites_max": 0, "pas_trouve": "sondeur_inscrit"}),
					L("… Basalte. Le Treuil. Personne ne descend sans moi. … Tu as une carte de Sondeur. Bien. Pas encore. Bientôt.", {"visites_max": 0, "a_trouve": "sondeur_inscrit"}),
					L("{surnom}. … La nacelle est en haut. Elle attend. Moi aussi.", {"visites_min": 1}),
				],
				"humeur": [L("… Ça va. La corde ne grince pas.", {})],
				"lui": [
					L("Je tourne la manivelle. Trois cents tours pour le premier palier. Six cents pour le deuxième. Je compte. Je ne me suis jamais trompé.", {}),
					L("… Une fois, la corde a tiré trois coups. Trois coups, c'est « remonte vite ». J'ai remonté six Sondeurs en un quart d'heure. J'ai eu mal au bras. Un peu.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Le Gouffre fait du bruit, la nuit. Les autres disent : le vent. … Le vent ne frappe pas à la porte.", {}),
					L("Quand la Guilde t'inscrira, reviens. Je te descendrai. Doucement, la première fois.", {"sujet_min": ["ile", 1], "pas_trouve": "sondeur_inscrit"}),
					L("… Tu as ta carte. Bien. Je change les cordes du Treuil. Quand Silex ouvrira le premier palier, je te descendrai.", {"a_trouve": "sondeur_inscrit"}),
				],
				"rumeur": [L("… Opale m'apporte de la soupe à midi. Elle note que j'ai mangé. Dans le registre.", {})],
				"interpelle": [L("Hé. Pas si près du bord.", {"visites_max": 0}), L("{surnom}. … Bonjour.", {"visites_min": 1})],
			}},
		# ================================================================ les Sondeurs de la Guilde
		{"id": "onyx", "corps": "tancrede", "nom": "Onyx", "titre": "Sondeur, bouclier de cordée", "tenue": ["tunique_haut", "tunique_bas", "collant", "bottes_hautes", "ceinture_ample", "cape"],
			"agenda": [[8, 12, "guilde_table_1"], [12, 14, "taverne_table_1"], [14, 18, ["guilde_perron", "forge_2", "treuil_2"]], [18, 20, "guilde_table_1"], [20, 1, "fanal_9"], [1, 8, "maison"]],
			"azur": {"coiffure": "chauve", "haut": E_BLEU, "haut2": E_OCRE, "taille": 1.0},
			"teinte": ANTHRACITE, "eclat": {"cristal": C_OR, "crete": "crete", "epaules": 1.7, "bras": 1.2, "taille": 1.1},
			"humeur_base": 0.5, "traits": {"bavard": 0.5, "humour": 0.4, "curiosite": 0.4, "susceptible": 0.4, "rancunier": 0.2},
			"aime": {"epee": 2.0, "ragout_nain": 2.0, "hydromel": 1.5}, "deteste": {"caillou": -0.2},
			"repliques": {
				"accueil": [
					L("Onyx, bouclier de cordée. Je passe devant, je prends les coups, les autres font le reste. C'est un métier simple. Il faut juste ne pas tomber.", {"visites_max": 0}, "salut"),
					L("{surnom}. Tu te tiens mieux qu'hier. Les pieds plus écartés, la prochaine fois.", {"visites_min": 1}),
				],
				"humeur": [L("Droit. Un bouclier de mauvaise humeur, c'est une cordée inquiète.", {})],
				"lui": [
					L("Mes épaules ont poussé d'un coup, l'année de ma première descente. Depuis, je ne passe plus les portes de face. En bas non plus : ça tombe bien, c'est moi qui les ouvre.", {}, "rire"),
					L("Je n'ai jamais lâché une corde. Jamais. Même celle de Grenat, et crois-moi, l'envie ne manque pas.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("En bas, il y a des choses qui gardent. On ne sait pas quoi, on ne sait pas pour qui. Elles gardent quand même.", {}),
					L("Si un jour tu montes une cordée, prends quelqu'un qui passe devant. Moi, par exemple. Je dis ça pour la cordée.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Géode a composé une chanson sur moi. Elle dure le temps de dire « Onyx est large ». C'est tout le premier couplet.", {}, "rire")],
				"interpelle": [L("Toi, la Peau-tendre. Viens, que je voie ta garde.", {"visites_max": 0}), L("{surnom} ! Un mot.", {"visites_min": 1})],
			}},
		{"id": "druse", "corps": "petronille", "nom": "Druse", "titre": "Sondeuse, soigneuse de cordée", "tenue": ["corsage_long", "jupe_longue", "pantalon", "chaussures", "ceinture_ample"],
			"agenda": [[8, 12, "guilde_table_2"], [12, 14, "taverne_table_2"], [14, 18, ["place_banc_2", "belvedere_1", "equipement_2"]], [18, 20, "guilde_table_2"], [20, 1, "fanal_10"], [1, 8, "maison"]],
			"azur": {"coiffure": "chauve", "haut": E_IVOIRE, "haut2": E_BLEU, "taille": 1.0},
			"teinte": ARDOISE, "eclat": {"cristal": C_BLANC, "crete": "couronne", "epaules": 0.6, "taille": 0.98},
			"humeur_base": 0.75, "traits": {"bavard": 0.7, "humour": 0.5, "curiosite": 0.6, "susceptible": 0.2, "rancunier": 0.1},
			"aime": {"fleur_lune": 2.5, "tisane_lune": 2.5, "goutte_rosee": 2.5, "potion_seve": 1.5}, "deteste": {"obsidienne": -0.2},
			"repliques": {
				"accueil": [
					L("Oh ! Tu es tout chaud. C'est normal, chez toi ? … Pardon. Druse, soigneuse de cordée. Je recolle ce qui se fend. Sur toi, je ne sais pas ce qui se fend, mais j'apprendrai.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Fais voir. Pas de fêlure, pas d'éclat perdu… Tu es entier. Bravo.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Lumineuse ! Personne ne s'est ébréché cette semaine. Je m'ennuie un peu. C'est le meilleur ennui du monde.", {}, "rire")],
				"lui": [
					L("Un cristal blanc soigne. On ne sait pas pourquoi. On pose la main, on pense très fort à du solide, et la fêlure se referme. Moi, je pense à de la soupe.", {}, "rire"),
					L("En bas, je marche au milieu. Devant, il y a Onyx. Derrière, quelqu'un qui regarde derrière. Au milieu, on a le temps de s'inquiéter pour tout le monde.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Les Peaux-tendres saignent, il paraît. Du rouge. Ça doit faire un désordre… Je garderai des bandages, au cas où tu descendrais avec nous.", {}),
					L("La première règle des Sondeurs : on remonte à autant qu'on est descendu. La deuxième : voir la première.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Fulgurite s'est brûlé les sourcils. Elle n'en a pas. Elle a réussi quand même.", {}, "rire")],
				"interpelle": [L("Toi ! Tu boites ? Non ? Viens quand même, que je vérifie.", {"visites_max": 0}, "salut"), L("{surnom} ! Tu es tout entier ?", {"visites_min": 1})],
			}},
		{"id": "fulgurite", "corps": "violette", "nom": "Fulgurite", "titre": "Sondeuse, mage de cordée", "tenue": ["corsage_long", "jupe_longue", "pantalon", "chaussures", "ceinture_ample", "cape"],
			"agenda": [[9, 12, "guilde_table_3"], [12, 14, "taverne_table_3"], [14, 18, ["belvedere_3", "cartes_2", "place_banc_3"]], [18, 20, "guilde_table_3"], [20, 1, "fanal_11"], [1, 9, "maison"]],
			"azur": {"coiffure": "chauve", "haut": [0.36, 0.2, 0.46], "haut2": [0.2, 0.12, 0.3], "taille": 1.0},
			"teinte": PRUNE, "eclat": {"cristal": C_VIOLET, "crete": "pics", "epaules": 0.9, "bras": 0.8, "taille": 0.96},
			"demon": {"objet": "baton", "tenue": "savant"},
			"humeur_base": 0.6, "traits": {"bavard": 0.9, "humour": 0.7, "curiosite": 0.9, "susceptible": 0.5, "rancunier": 0.2},
			"aime": {"grimoire": 3.0, "eclat_lune": 2.5, "potion_mana": 2.0, "elixir_etoile": 3.0}, "deteste": {"vieille_botte": -0.4},
			"repliques": {
				"accueil": [
					L("Ne bouge plus. … Voilà. Tu viens de traverser un sort que j'essayais. Tu te sens comment ? Pareil ? Dommage. Fulgurite, mage de cordée.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Parfait, j'avais besoin de quelqu'un qui ne conduit pas la foudre. … Tu ne la conduis pas, hein ?", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Étincelante ! J'ai trouvé comment faire tomber la foudre vers le bas. Avant, elle remontait. Sur moi.", {}, "rire")],
				"lui": [
					L("Mes cristaux gardent la foudre comme une outre garde l'eau. Je la relâche où je veux. Presque où je veux. Près d'où je veux.", {}),
					L("En cordée, on me met derrière. Ce n'est pas par prudence pour moi.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Les portes du Gouffre ne s'ouvrent pas toutes avec les mains. Certaines veulent de la lumière, d'autres un mot. Une m'a demandé de me taire. J'ai échoué.", {}, "rire"),
					L("Votre magie d'en haut, on me l'a décrite : des baguettes, des grimoires… Ici, on est la baguette.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Quartz a noté « probablement » sur la moitié de sa carte. L'autre moitié, c'est « peut-être ». Je l'adore.", {}, "rire")],
				"interpelle": [L("Toi ! Tu veux voir quelque chose de dangereux ? … De presque dangereux ?", {"visites_max": 0}), L("{surnom} ! Viens, tiens-moi ça. Loin de toi.", {"visites_min": 1})],
			}},
		{"id": "jais", "corps": "lison", "nom": "Jais", "titre": "Sondeuse, éclaireuse de cordée", "tenue": ["corsage", "gilet", "pantalon", "bottes_hautes", "ceinture_ample"],
			"agenda": [[7, 11, ["belvedere_1", "belvedere_2", "treuil_2"]], [11, 13, "guilde_table_1b"], [13, 18, ["entree_2", "rue_spot_4", "belvedere_3"]], [18, 20, "taverne_table_1"], [20, 1, "fanal_12"], [1, 7, "maison"]],
			"azur": {"coiffure": "chauve", "haut": E_VERT, "haut2": E_CUIR, "taille": 1.0},
			"teinte": NUIT, "eclat": {"cristal": C_VERT, "crete": "touffe", "epaules": 0.5, "taille": 0.95},
			"humeur_base": 0.6, "traits": {"bavard": 0.6, "humour": 0.8, "curiosite": 0.9, "susceptible": 0.3, "rancunier": 0.2},
			"aime": {"plume_vent": 2.5, "plume_corbeau": 2.0, "baies": 1.5, "boussole": 2.0}, "deteste": {"caillou": -0.2},
			"repliques": {
				"accueil": [
					L("Je t'ai vu arriver depuis le cratère. Tu fais un bruit, en marchant ! Jais, éclaireuse. Je vais voir avant les autres, et je reviens dire si ça vaut le coup.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Quatre-vingt-deux pas depuis l'entrée. Tu en faisais cent hier. Tu apprends.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Légère. J'ai trouvé une corniche que personne n'avait vue. Je ne l'ai dit à personne. Sauf à toi, là.", {}, "rire")],
				"lui": [
					L("J'éteins mon cristal quand je veux. Presque aucun Éclat ne sait faire ça. Dans le noir, je suis un caillou de plus.", {}),
					L("Je tire à l'arc, de loin, parce que de près il y a Onyx et qu'il prend toute la place.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Les récifs, il faut les lire : là où le cristal pousse serré, la roche est pleine. Là où il n'y a rien, c'est creux. Ne marche pas où il n'y a rien.", {}),
					L("Au bord du vide, les rochers flottent. On peut sauter de l'un à l'autre. On peut. Je n'ai pas dit qu'il fallait.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [L("Basalte parle. Si, si. La nuit, à sa corde. Il lui dit bonsoir.", {}, "rire")],
				"interpelle": [L("Psst. Par ici, la Peau-tendre. Non, plus doucement.", {"visites_max": 0}), L("{surnom} ! Je t'ai entendu venir.", {"visites_min": 1})],
			}},
		{"id": "grenat", "corps": "rodrigue", "nom": "Grenat", "titre": "Sondeur, bretteur (le meilleur, d'après lui)", "tenue": ["chemise_longue", "gilet", "pantalon", "bottes_hautes", "ceinture_ample", "cape"],
			"agenda": [[9, 12, "guilde_perron"], [12, 14, "taverne_table_2"], [14, 18, ["forge_2", "place_banc_1", "guilde_table_2b"]], [18, 20, "guilde_tableau"], [20, 1, "fanal_13"], [1, 9, "maison"]],
			"azur": {"coiffure": "chauve", "haut": E_IVOIRE, "haut2": E_ROUGE, "taille": 1.0},
			"teinte": BRUN, "eclat": {"cristal": C_ROUGE, "crete": "crete", "crete_taille": 1.35, "epaules": 1.0, "taille": 1.02},
			"humeur_base": 0.55, "traits": {"bavard": 1.0, "humour": 0.6, "curiosite": 0.4, "susceptible": 0.8, "rancunier": 0.4},
			"aime": {"epee": 2.5, "sabre_corsaire": 3.0, "rubis": 2.5, "hydromel": 1.5}, "deteste": {"baton": -0.4},
			"repliques": {
				"accueil": [
					L("Tu cherches Grenat ? Tu l'as trouvé. Le meilleur bretteur de la Guilde, le seul à avoir vu le quatrième palier. Non, ce n'est pas dans le registre. Le registre est jaloux.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Mon rival. Si, si : j'ai décidé que tu étais mon rival. Il m'en fallait un neuf.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Flamboyant, comme toujours. Regarde cette crête. Elle a encore poussé.", {}, "rire")],
				"lui": [
					L("Ma lame s'appelle « Dernière Parole ». Parce que c'est toujours moi qui l'ai. La dernière parole. … Tu as compris.", {}, "rire"),
					L("Onyx dit que je fonce. Je ne fonce pas : j'arrive avant. Ce n'est pas pareil. Demande aux monstres.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("En bas, il y a des gardiens de pierre grands comme la Guilde. J'en ai fendu un. Un petit. Disons moyen. Il était debout, en tout cas.", {}),
					L("Quand tu auras ta carte de Sondeur, on fera la course jusqu'au premier palier. Je te laisserai dix marches d'avance. Par bonté.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [L("Silex veut me faire passer Deuxième Corde depuis des années. C'est moi qui refuse. Je… préfère la liberté.", {})],
				"interpelle": [L("Hé, l'étranger ! Tu sais te battre ? Non, ne réponds pas : montre.", {"visites_max": 0}), L("{surnom} ! Mon rival ! Approche !", {"visites_min": 1}, "salut")],
			}},
		{"id": "tuf", "corps": "hilaire", "nom": "Tuf", "titre": "Sondeur, porteur (Première Corde depuis quinze ans)", "tenue": ["chemise_longue", "gilet", "pantalon", "bottes_hautes", "ceinture_ample"],
			"agenda": [[9, 12, "taverne_table_3"], [12, 14, "taverne_comptoir"], [14, 18, ["place_banc_2", "guilde_table_3b", "rue_spot_1"]], [18, 20, "taverne_table_3"], [20, 1, "fanal_14"], [1, 9, "maison"]],
			"azur": {"coiffure": "chauve", "haut": E_TOILE, "haut2": E_CUIR, "taille": 1.0},
			"teinte": ANTHRACITE, "eclat": {"cristal": C_CYAN, "crete": "court", "epaules": 0.9, "taille": 1.0},
			"humeur_base": 0.65, "traits": {"bavard": 0.8, "humour": 0.9, "curiosite": 0.4, "susceptible": 0.2, "rancunier": 0.1},
			"aime": {"pain_miel": 2.5, "sardines_grillees": 2.0, "hydromel": 2.5, "gateau_miel": 2.5}, "deteste": {"pelle": -0.3},
			"repliques": {
				"accueil": [
					L("Assieds-toi, je t'en prie, ça me repose de te voir debout. Tuf, porteur. Première Corde. Le rang du bas, oui. J'y suis très bien : on voit monter les autres.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Tu tombes bien, j'allais faire une pause. De ma pause.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Reposé. Enfin, pas encore. Bientôt.", {}, "rire")],
				"lui": [
					L("Je porte les sacs. Tous les sacs. En bas, celui qui porte les sacs est le seul que personne ne laisse derrière. J'ai réfléchi, avant de choisir mon métier.", {}, "rire"),
					L("Quinze ans de Première Corde. Opale dit que c'est un record. J'ai demandé une médaille. Elle a noté « insolent ».", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Le premier palier, je le connais par cœur. Surtout l'endroit où l'on s'assoit. Il y a une pierre plate. C'est moi qui l'ai trouvée.", {}),
					L("Si tu descends un jour, prends un porteur. Les héros oublient toujours le casse-croûte, et un héros qui a faim, ça fait des bêtises.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Gabbro dit que je viens pour sa soupe. C'est faux. Je viens pour le tabouret : il est vissé, on ne peut pas me le prendre.", {}, "rire")],
				"interpelle": [L("Hé ! Toi qui as l'air en forme ! Tu me portes ça jusqu'à la Guilde ? Non ? Ça valait le coup d'essayer.", {"visites_max": 0}, "rire"), L("{surnom} ! Viens t'asseoir !", {"visites_min": 1})],
			}},
		{"id": "geode", "corps": "bertrand", "nom": "Géode", "titre": "barde de la Guilde des Sondeurs", "tenue": ["chemise_longue", "veste", "collant", "bottes_hautes", "cape"],
			"agenda": [[10, 12, "place_banc_3"], [12, 14, "taverne_table_1"], [14, 18, ["guilde_perron", "place_banc_1", "belvedere_2"]], [18, 20, "guilde_table_3b"], [20, 1, "fanal_15"], [1, 10, "maison"]],
			"azur": {"coiffure": "chauve", "haut": E_IVOIRE, "haut2": [0.5, 0.2, 0.4], "taille": 1.0},
			"teinte": ARDOISE, "eclat": {"cristal": C_ROSE, "crete": "couronne", "crete_taille": 1.2, "epaules": 0.7, "taille": 1.0},
			"humeur_base": 0.8, "traits": {"bavard": 1.0, "humour": 0.9, "curiosite": 0.7, "susceptible": 0.4, "rancunier": 0.1},
			"aime": {"partition": 3.0, "clochette_argent": 2.5, "caillou_chantant": 3.0, "hydromel": 1.5}, "deteste": {"sifflet_muet": -0.6},
			"repliques": {
				"accueil": [
					L("Un étranger ! Une Peau-tendre ! Attends, attends… « Il vint d'en haut, sans un cristal, les pieds bruyants, le regard pâle… » Non. « Le regard… » Je cherche. Géode, barde.", {"visites_max": 0}, "salut"),
					L("{surnom} ! J'ai fini ton couplet. Il rime avec « chute ». Ne le prends pas mal.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("En voix ! Écoute comme ça résonne : c'est creux, là-dedans. La tête, je veux dire. C'est voulu.", {}, "rire")],
				"lui": [
					L("Je descends avec les cordées, et je chante ce qu'elles font. Si personne ne chante, les exploits restent en bas. Ce serait du gâchis.", {}),
					L("Mes cristaux vibrent quand je tiens la note. Une fois, j'ai fendu une stalactite. Tout le monde a applaudi. Puis couru.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("À la Veillée, chaque cordée raconte. Moi, j'arrange un peu. Les monstres grandissent d'un mètre par couplet, c'est la tradition.", {}, "rire"),
					L("La plus vieille chanson de Vertige dit que le Gouffre est une bouche, et qu'un jour elle répondra. Personne ne sait à quelle question.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Grenat m'a payé pour ajouter un palier à sa chanson. J'ai pris l'argent. J'ai ajouté une marche.", {}, "rire")],
				"interpelle": [L("Toi ! Ne bouge pas, tu es dans mon couplet !", {"visites_max": 0}, "salut"), L("{surnom} ! Écoute ça !", {"visites_min": 1})],
			}},
	]
