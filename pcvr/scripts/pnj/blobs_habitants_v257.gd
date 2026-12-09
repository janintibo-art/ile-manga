extends RefCounted
## V257 : les Dignitaires de Haute-Gelée, la ville des Blobs, sur l'île qui flotte haut dans le ciel d'Ysmara.
## Brillants comme des bonbons, polis jusqu'au bout de la gelée, l'air entendu : ils savent quelque chose que
## le reste de la planète ne sait pas. Ils appellent Ysmara « le Dessous » et ses peuples « nos amis d'en
## bas ». Ils ne le disent pas, mais ce sont eux qui gouvernent le monde, en secret (la quête viendra : V259).
## Même les Dignitaires ne savent pas tout : au-dessus d'eux, cachés dans la salle secrète, les Anciens (V258).
## V258 : le roi Gloup XIV lui-même (il ne quitte jamais son trône), la quête du plateau (Dame Pectine), et ce
## que chacun dit une fois le palais ouvert, une fois la salle des Anciens trouvée (les trouvailles de blobs.gd :
## plateau_pris, plateau_roi, palais_blobs, passage_anciens, salle_anciens).
##  - le palais : le Grand Chambellan Gélon, le Capitaine Gelbert et les gardes Flan et Mousse (le palais est
##    fermé aux visiteurs : ordre du roi Gloup XIV, qu'on ne voit pas) ;
##  - la ville : Dame Pectine (la confiserie « À la Gelée Royale »), Maître Agar (la chapellerie), Gommette
##    (la Poste des Nuages), le Professeur Colloïde (la Bibliothèque des Bulles), Son Excellence Glucose (le
##    ministre des Affaires d'en Bas), Lady Glycérine (la ville entière passe par ses oreilles), Nappage (le
##    gardien des cascades), Bulle (le jardinier).
## Tous sont des adultes. Leur corps : pnj_blob_v257.gd (fiche « blob »). Les lieux : planete_v222/ile_blobs.gd.

const Azur = preload("res://scripts/pnj/azur_habitants_v56.gd")
const Capitale = preload("res://scripts/pnj/blobs_capitale_v261.gd")
const Monuments = preload("res://scripts/pnj/blobs_monuments_v262.gd")
const CourV263 = preload("res://scripts/pnj/blobs_cour_v263.gd")
const PortV264 = preload("res://scripts/pnj/blobs_port_v264.gd")   # V264 : les places du port (les ambassadeurs naissent à part)

const COMMON := {
	"au_revoir": [
		{"t": "Au plaisir, {surnom}. Et pas un mot en bas, n'est-ce pas ?", "si": {}, "geste": "salut"},
		{"t": "Rentrez bien. Le soir, d'ici, on voit toutes les lumières du Dessous. Toutes.", "si": {"soir": true}, "geste": "salut"},
	],
	"frappe": [{"t": "Oh ! Quelle vulgarité. Vous m'avez cabossé la gelée, {surnom}.", "si": {}, "geste": "colere", "humeur": -0.4}],
	"cadeau_neutre": [{"t": "Comme c'est… original. Je le rangerai avec les présents d'en bas.", "si": {}}],
	"cadeau_aime": [{"t": "{dernier_cadeau} ! Ma gelée en frémit. Vous avez un goût exquis, pour quelqu'un d'en bas.", "si": {}, "geste": "rire"}],
	"cadeau_deteste": [{"t": "Ah. C'est… rugueux. Merci tout de même, {surnom}.", "si": {}, "humeur": -0.1}],
	"cadeau_refus": [{"t": "Une arme ? Ici ? Remettez-la dans votre sac, voyons. Haute-Gelée n'a jamais eu besoin d'armes. Elle a des gens bien placés.", "si": {}}],
	"souvenir": [{"t": "Si je me souviens de vous ? Nous nous souvenons de tout le monde, {surnom}. C'est un peu notre métier.", "si": {}}],
	"quete_inconnue": [{"t": "Je n'ai rien perdu. Ici, rien ne se perd : tout est classé.", "si": {}}],
	"blague": [
		{"t": "Pourquoi un Blob ne tombe jamais de l'île ? Parce qu'il colle. … Ce n'est pas tout à fait une blague, d'ailleurs.", "si": {}, "geste": "rire"},
		{"t": "Qu'est-ce qui tremble mais ne tombe jamais ? Une gelée bien élevée.", "si": {}, "geste": "rire"},
	],
	"boutique": [{"t": "Entrez, entrez. Tout est de première qualité : nous ne connaissons pas l'autre. Vous avez {pieces} pièces.", "si": {}}],
	"boutique_fermee": [{"t": "C'est fermé. Les Dignitaires ont des horaires, voyez-vous. Les autres aussi, mais ils ne les respectent pas.", "si": {}}],
	"achat": [{"t": "{objet}, pour {prix} pièces. Un excellent choix, je l'aurais fait moi-même.", "si": {}, "geste": "salut"}],
	"achat_pauvre": [{"t": "Il en faut {prix}, vous en avez {pieces}. Ce n'est pas grave : ce n'est pas tout le monde qui peut.", "si": {}}],
	"achat_deja": [{"t": "Vous en avez déjà un. Deux, ce serait ostentatoire.", "si": {}}],
	"achat_plein": [{"t": "Votre sac déborde, {surnom}. Un Dignitaire ne déborde jamais.", "si": {}, "geste": "rire"}],
	"vente": [{"t": "Pour ceci, {prix} pièces. C'est le cours officiel. Nous fixons les cours officiels.", "si": {}}],
	"vente_lot": [{"t": "Tout le lot ? Voilà qui est généreux. {prix} pièces.", "si": {}, "geste": "rire"}],
	"marchande_oui": [{"t": "Vous marchandez ? Comme c'est… terrestre. Soit, un peu moins.", "si": {}, "geste": "rire"}],
	"marchande_non": [{"t": "Non. Un prix, à Haute-Gelée, c'est comme une gelée : ça tremble, mais ça ne bouge pas.", "si": {}}],
	"marchande_deja": [{"t": "Nous avons déjà discuté aujourd'hui. Une fois par jour, c'est l'usage.", "si": {}}],
}

const BASE := {
	"prefixes": {
		"joie": ["Gloup !", "Quelle délicatesse !", "Ma gelée en frémit !", "Exquis, vraiment !"],
		"neutre": ["Hmm-hmm.", "Voyons, voyons…", "Certes.", "Naturellement."],
		"triste": ["Ma gelée retombe…", "Quelle tristesse, vraiment.", "Hélas.", "Je suis tout fondu."],
		"colere": ["Grumeau !", "Quelle vulgarité !", "Par la Grande Gelée !", "Hmpf."],
	},
	"tics": ["Entre nous.", "Cela va de soi.", "Mais chut.", "Comme il se doit."],
	"humeur_mots": [[0.6, "la gelée qui pétille"], [0.25, "bien pris"], [-0.25, "un peu mou"], [-0.6, "tout fondu"], [-2.0, "au bord de couler"]],
	"surnoms": [[0, "visiteur d'en bas"], [25, "cher grumeau"], [50, "très cher"], [75, "presque gélatineux"], [95, "Dignitaire d'honneur"]],
}

## Les couleurs des Dignitaires (brillants comme des bonbons) et de ce qu'ils portent.
const BLEU_ROI := [0.2, 0.22, 0.72]
const CIEL := [0.45, 0.7, 1.0]
const CERISE := [0.72, 0.12, 0.2]
const EMERAUDE := [0.1, 0.6, 0.42]
const MENTHE := [0.4, 0.86, 0.66]
const ROSE := [1.0, 0.5, 0.72]
const PRUNE := [0.48, 0.2, 0.6]
const MIEL := [0.98, 0.7, 0.2]
const CITRON := [0.95, 0.88, 0.3]
const ORANGE := [1.0, 0.5, 0.2]
const LILAS := [0.72, 0.6, 1.0]
const TURQUOISE := [0.2, 0.75, 0.8]
const NOIR := [0.1, 0.08, 0.12]
const BORDEAUX := [0.45, 0.06, 0.12]
const OR := [1.0, 0.8, 0.3]

## Les lieux de la ville que les agendas peuvent nommer (ile_blobs.gd), plus « maison ».
const SPOTS := ["fontaine_1", "fontaine_2", "fontaine_3", "fontaine_4", "fontaine_5", "fontaine_6", "fontaine_7", "fontaine_8",
	"place_banc_1", "place_banc_2", "place_banc_3", "place_banc_4", "confiserie", "confiserie_2", "chapellerie", "chapellerie_2",
	"poste", "poste_2", "bibliotheque", "bibliotheque_2", "garde_1", "garde_2", "garde_3", "palais_perron", "palais_jardin",
	"teleporteur", "belvedere_1", "belvedere_2", "belvedere_3", "jardin_1", "jardin_2", "jardin_3", "cascade_1", "cascade_2",
	"cascade_3", "rue_spot_0", "rue_spot_1", "rue_spot_2", "rue_spot_3", "rue_spot_4", "rue_spot_5", "trone"] + Capitale.SPOTS + Monuments.SPOTS + CourV263.SPOTS + PortV264.SPOTS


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
	out["groupe"] = "haute_gelee"
	out["village"] = "haute_gelee"
	if not out.has("maison"):
		out["maison"] = "porte_" + str(out.get("id", ""))
	return out


static func all_profiles() -> Array:
	var out: Array = []
	for d in _all():
		out.append(complete(d))
	# V261 : les habitants des trois îles-quartiers de la capitale (pnj/blobs_capitale_v261.gd)
	for d2 in Capitale._all():
		out.append(complete(d2))
	# V262 : les habitants des monuments (pnj/blobs_monuments_v262.gd)
	for d3 in Monuments._all():
		out.append(complete(d3))
	# V263 : le maître des jeux (pnj/blobs_cour_v263.gd)
	for d4 in CourV263._all():
		out.append(complete(d4))
	return out


static func _all() -> Array:
	return [
		# ================================================================ le palais
		{"id": "gelon", "nom": "Le Grand Chambellan Gélon", "titre": "Grand Chambellan du roi Gloup XIV",
			"agenda": [[8, 12, "palais_perron"], [12, 14, "fontaine_1"], [14, 15, "palais_perron"], [15, 17, "cour_1"], [17, 19, "palais_perron"], [19, 22, ["place_banc_1", "belvedere_1"]], [22, 8, "maison"]],
			"blob": {"couleur": BLEU_ROI, "rayon": 0.62, "haut": 1.3, "chapeau": "perruque", "paupieres": 0.55, "monocle": true, "fraise": true, "accent": OR},
			"humeur_base": 0.4, "traits": {"bavard": 0.6, "humour": 0.3, "curiosite": 0.7, "susceptible": 0.6, "rancunier": 0.3},
			"aime": {"perle": 2.5, "gateau_lune": 2.0, "carte_postale": 1.5}, "deteste": {"vieille_botte": -0.6, "caillou": -0.3},
			"repliques": {
				"accueil": [
					L("Ah. Un visiteur d'en bas. Personne ne monte jamais ici, et pourtant vous voilà. Je suis Gélon, Grand Chambellan de Sa Majesté Gloup XIV. Bienvenue à Haute-Gelée. Essuyez-vous les pieds.", {"visites_max": 0}, "salut"),
					L("{surnom}. Vous revenez. Le roi en sera informé. Il est informé de tout, voyez-vous.", {"visites_min": 1}),
				],
				"humeur": [L("Le palais tourne comme une horloge. Une horloge en gelée : elle tremble, mais elle est toujours à l'heure.", {})],
				"lui": [
					L("Je tiens le protocole, les clés et les secrets du palais. Surtout les secrets. Les clés, c'est pour la forme.", {}),
					L("Ma fraise ? Elle est réglementaire. Tout ce que je porte est réglementaire. J'ai écrit le règlement.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Haute-Gelée flotte au-dessus d'Ysmara depuis toujours. D'en bas, on nous voit, mais personne ne sait comment monter. C'est très bien ainsi.", {}),
					L("Le palais est fermé aux visiteurs. Ordre de Sa Majesté. Non, vous ne pouvez pas le voir. Non, personne ne peut. Enfin… presque personne.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("On me dit que vous passez désormais par les miroirs. Je vais devoir réécrire le protocole des portes. Toutes. Merci beaucoup.", {"a_trouve": "secret_blobs"}),
					L("On dit que le roi ne sort jamais de sa salle du trône. On dit beaucoup de choses. Je ne confirme rien, je n'infirme rien : je chambellane.", {}),
					L("Vous êtes entré au palais. Avec un plateau. C'est la seule faille de notre protocole : personne ne contrôle jamais le plateau. Je vais rédiger une note. Pour moi-même.", {"a_trouve": "palais_blobs"}),
					L("Vous êtes descendu. Ne niez pas : vous avez l'air de quelqu'un qu'on a regardé longtemps. Moi, en quarante ans de service, je n'ai jamais eu le droit. Je ne suis pas jaloux. Je chambellane.", {"a_trouve": "salle_anciens"}),
				],
				"interpelle": [L("Vous, là ! Oui, vous, l'étranger ! On ne traverse pas la place sans saluer la fontaine.", {"visites_max": 0}, "salut"), L("{surnom} ! Un mot, je vous prie.", {"visites_min": 1})],
			}},
		{"id": "gelbert", "nom": "Capitaine Gelbert", "titre": "capitaine de la Garde royale",
			"agenda": [[7, 12, "garde_3"], [12, 13, "confiserie_2"], [13, 20, "garde_3"], [20, 23, "place_banc_2"], [23, 7, "maison"]],
			"blob": {"couleur": CERISE, "rayon": 0.6, "haut": 1.28, "chapeau": "bonnet_poil", "paupieres": 0.5, "hallebarde": true, "medaille": true},
			"humeur_base": 0.3, "traits": {"bavard": 0.3, "humour": 0.2, "curiosite": 0.4, "susceptible": 0.5, "rancunier": 0.4},
			"aime": {"gateau_lune": 2.0, "eclat_cristal": 1.5}, "deteste": {"caillou": -0.4},
			"repliques": {
				"accueil": [
					L("Halte. Capitaine Gelbert, de la Garde royale. Vous êtes sur une île privée, visiteur d'en bas. Tenez-vous droit. Enfin, autant que vous pouvez.", {"visites_max": 0}),
					L("Repos, {surnom}. Je vous ai à l'œil. C'est un compliment.", {"visites_min": 1}),
				],
				"humeur": [L("Rien à signaler. Rien n'est jamais à signaler. C'est pour ça qu'on monte la garde.", {})],
				"lui": [
					L("Mon bonnet ? Du poil de nuage peigné. Il a fallu trois saisons pour le faire tenir. Un garde sans bonnet, c'est juste un Blob debout.", {}),
					L("Ma médaille ? Pour une mission que je ne peux pas raconter, dans un endroit que je ne peux pas nommer, chez des gens qui ne savent pas qu'on y était.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Le palais est fermé. Ordre du roi. Mes gardes ne vous laisseront pas passer, et moi non plus. Ce n'est pas personnel.", {}),
					L("D'ici, on surveille le Dessous. Pour sa sécurité, bien sûr. Pour quoi d'autre ?", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Les Trognes de Grouillebourg croient qu'ils ont inventé la soupe. Laissez-les croire. Croire, ça occupe.", {}, "rire"),
					L("Le plateau passe toujours. C'est la règle. J'ai toujours trouvé que c'était une mauvaise règle. Maintenant, j'en suis sûr.", {"a_trouve": "palais_blobs"}),
				],
				"interpelle": [L("Visiteur ! Pas de course sur la place.", {"visites_max": 0}), L("{surnom}. Toujours au garde-à-vous ?", {"visites_min": 1})],
			}},
		{"id": "flan", "nom": "Flan", "titre": "garde du palais",
			"agenda": [[6, 14, "garde_1"], [14, 16, "jardin_1"], [16, 22, "garde_1"], [22, 6, "maison"]],
			"blob": {"couleur": BORDEAUX, "rayon": 0.55, "haut": 1.2, "chapeau": "bonnet_poil", "paupieres": 0.2, "hallebarde": true},
			"humeur_base": 0.5, "traits": {"bavard": 0.7, "humour": 0.7, "curiosite": 0.5, "susceptible": 0.2, "rancunier": 0.1},
			"aime": {"gateau_lune": 2.5, "fleur_lune": 1.0}, "deteste": {"vieille_botte": -0.3},
			"repliques": {
				"accueil": [
					L("On ne passe pas ! … Pardon, c'est la seule phrase qu'on m'a apprise. Bonjour, je suis Flan. Vous ne passez quand même pas.", {"visites_max": 0}, "rire"),
					L("Toujours pas, {surnom}. Mais c'est gentil d'essayer.", {"visites_min": 1}, "rire"),
				],
				"humeur": [
					L("Je tremble un peu. C'est normal, c'est ma nature. Mais je ne recule pas. Enfin, presque pas.", {}),
					L("Vous êtes passé ! Avec le plateau ! Ne le dites pas au Capitaine : il croit que c'est moi qui ai ouvert. … C'est moi qui ai ouvert.", {"a_trouve": "palais_blobs"}, "rire"),
				],
				"lui": [L("Garde au palais, c'est un beau métier : on est debout, on est beau, et on ne sait rien. Mousse dit que c'est exprès.", {})],
				"ile": [
					L("Derrière la grille, il y a la cour, le grand escalier, et la salle du trône. Et en dessous… non, rien. Il n'y a rien en dessous. Pourquoi y aurait-il quelque chose en dessous ?", {}),
				],
				"rumeur": [L("Parfois, la nuit, la grille chante toute seule. Le Capitaine dit que c'est le vent. Il n'y a pas de vent, ici.", {})],
				"interpelle": [L("Ohé ! Vous voulez un tour de garde ? Non ? Dommage.", {}, "rire")],
			}},
		{"id": "mousse", "nom": "Mousse", "titre": "garde du palais",
			"agenda": [[6, 14, "garde_2"], [14, 16, "fontaine_6"], [16, 22, "garde_2"], [22, 6, "maison"]],
			"blob": {"couleur": [0.62, 0.1, 0.32], "rayon": 0.57, "haut": 1.22, "chapeau": "bonnet_poil", "paupieres": 0.6, "hallebarde": true},
			"humeur_base": 0.2, "traits": {"bavard": 0.3, "humour": 0.4, "curiosite": 0.8, "susceptible": 0.4, "rancunier": 0.3},
			"aime": {"carte_postale": 2.0, "perle": 1.5}, "deteste": {"caillou": -0.5},
			"repliques": {
				"accueil": [
					L("Mousse, garde du palais. Je vous préviens : Flan est gentil, moi je suis attentif.", {"visites_max": 0}),
					L("{surnom}. Vous regardez beaucoup la grille. Moi aussi, je regarde beaucoup. Vous.", {"visites_min": 1}),
				],
				"humeur": [L("Ça va. Ça irait mieux si on me disait pourquoi certains ministres entrent au palais à minuit, mais ça va.", {})],
				"lui": [L("Avant, j'étais à la Poste des Nuages. J'ai lu une lettre que je n'aurais pas dû lire. Depuis, je garde une grille. On ne m'a jamais dit pourquoi.", {})],
				"ile": [L("Tout le monde ici a l'air de savoir quelque chose. Moi aussi, j'ai l'air. C'est ce qui compte, à Haute-Gelée : l'air.", {})],
				"rumeur": [
					L("Il y a une salle sous le palais. Je ne l'ai jamais vue. Personne ne l'a jamais vue. C'est bien la preuve qu'elle existe.", {}),
					L("Vous l'avez vue, la salle. Je le sais. Vous avez le même air que les ministres, à minuit. Un air de quelqu'un qui a été regardé de très près.", {"a_trouve": "salle_anciens"}),
				],
				"interpelle": [L("Vous. Oui, vous. Vous n'avez rien vu, d'accord ?", {})],
			}},
		# ================================================================ la ville
		{"id": "pectine", "nom": "Dame Pectine", "titre": "confiseuse, « À la Gelée Royale »",
			"agenda": [[7, 12, "confiserie"], [12, 13, "fontaine_3"], [13, 19, "confiserie"], [19, 22, ["place_banc_3", "fontaine_4"]], [22, 7, "maison"]],
			"blob": {"couleur": ROSE, "rayon": 0.62, "haut": 1.08, "chapeau": "toque", "paupieres": 0.25, "tablier": true, "noeud": true, "accent": CERISE},
			"humeur_base": 0.8, "traits": {"bavard": 0.9, "humour": 0.7, "curiosite": 0.6, "susceptible": 0.3, "rancunier": 0.1},
			"aime": {"gateau_lune": 2.5, "fleur_lune": 2.0, "perle": 1.0}, "deteste": {"caillou": -0.4},
			"repliques": {
				"accueil": [
					L("Oh ! Un visiteur ! Entrez, entrez, mon petit. Je suis Dame Pectine, de la confiserie « À la Gelée Royale ». Goûtez, goûtez, c'est la maison qui offre ! Enfin, la première fois.", {"visites_max": 0}, "rire"),
					L("{surnom} ! J'ai fait des gelées aux nuages ce matin. Elles flottent un peu, il faut les attraper.", {"visites_min": 1}, "rire"),
				],
				"humeur": [
					L("La gelée a bien pris, le sucre a bien chanté. Une journée parfaite.", {}),
					# V258 : la quête du plateau
					L("Mon petit, vous tombez bien ! Le porteur du palais s'est fondu de trac ce matin. Le plateau du roi attend sur la petite table, devant ma porte : la gelée de lune, sous sa cloche d'argent. Portez-le au palais ! Les gardes laissent toujours passer le plateau.", {"pas_trouve": "plateau_pris"}),
					L("Vous avez le plateau ? Alors au palais, vite, avant que la gelée ne fonde ! Les gardes ne vous arrêteront pas : le plateau passe toujours.", {"a_trouve": "plateau_pris", "pas_trouve": "plateau_roi"}),
					L("Le roi a tout mangé ? Évidemment. Il mange toujours tout. Merci, mon petit. Le porteur s'est remis de son trac, mais je crois que je vous préfère.", {"a_trouve": "plateau_roi"}, "rire"),
				],
				"lui": [
					L("Je fais les douceurs du palais depuis trois règnes. Le roi aime la gelée de lune. Il en commande tous les jours. Je ne le vois jamais, mais l'assiette revient vide.", {}),
					L("Le porteur du palais s'est fondu de trac, ce matin. Le plateau du roi attend devant ma porte. Si quelqu'un d'aimable voulait bien le porter… Les gardes laissent toujours passer le plateau.", {"pas_trouve": "plateau_pris"}),
					L("Ma toque ? Elle a été bénie par le Grand Chambellan. Il bénit tout ce qui sort du four. Il goûte, surtout.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Haute-Gelée, c'est la plus belle ville du monde. Je le sais : on voit toutes les autres d'ici.", {}),
					L("Les Givrés de Pogo font de bons beignets. Je le sais parce que Gommette m'en rapporte, de la Poste. Elle rapporte beaucoup de choses d'en bas, Gommette.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Il paraît que, sous le palais, il y a des Blobs si vieux qu'ils ne mangent plus de sucre. Vous imaginez ? Pas de sucre. Quelle horreur.", {})],
				"interpelle": [L("Youhou ! Mon petit ! Vous avez une mine de quelqu'un qui n'a pas goûté ma gelée.", {}, "rire")],
			}},
		{"id": "agar", "nom": "Maître Agar", "titre": "chapelier",
			"agenda": [[9, 13, "chapellerie"], [13, 14, "fontaine_2"], [14, 15, "chapellerie"], [15, 17, "cour_5"], [17, 19, "chapellerie"], [19, 22, ["place_banc_4", "belvedere_2"]], [22, 9, "maison"]],
			"blob": {"couleur": EMERAUDE, "rayon": 0.55, "haut": 1.12, "chapeau": "haut_de_forme", "paupieres": 0.5, "monocle": true, "noeud": true, "accent": NOIR},
			"humeur_base": 0.5, "traits": {"bavard": 0.6, "humour": 0.5, "curiosite": 0.5, "susceptible": 0.7, "rancunier": 0.2},
			"aime": {"perle": 2.0, "fleur_lune": 1.5}, "deteste": {"vieille_botte": -0.7},
			"repliques": {
				"accueil": [
					L("Maître Agar, chapelier. Je vois tout de suite que vous n'avez pas de chapeau à votre taille. Personne d'en bas n'en a. C'est très triste.", {"visites_max": 0}),
					L("{surnom}. Toujours tête nue ? Ma porte vous est ouverte.", {"visites_min": 1}),
				],
				"humeur": [L("J'ai fini un haut-de-forme si haut qu'il touche presque le ciel. Je vais devoir l'agrandir.", {}, "rire")],
				"lui": [
					L("Un Blob n'a pas de tête, voyez-vous. Il a un haut. Mon métier, c'est d'habiller le haut. C'est le plus noble des métiers : on est au-dessus de tout.", {}),
					L("Mon monocle ne sert à rien, je vois très bien. Mais sans lui, personne ne me croirait.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Chaque Dignitaire a son chapeau, et chaque chapeau dit qui on est. Le roi en a douze. Personne ne sait lequel il porte aujourd'hui.", {}),
					L("Le roi a douze chapeaux. Onze sortent de mon atelier. Le douzième, je ne l'ai jamais fait : il est en pierre, il est plus vieux que l'île, et il a un œil. Je n'aime pas qu'un chapeau me regarde.", {"a_trouve": "palais_blobs"}),
				],
				"rumeur": [L("Les Éclats de Vertige se laissent pousser des cristaux sur le crâne. Aucun chapeau ne tient dessus. Un marché perdu, quel dommage.", {})],
				"interpelle": [L("Vous ! Votre tête me fait de la peine. Entrez donc.", {})],
			}},
		{"id": "gommette", "nom": "Gommette", "titre": "factrice de la Poste des Nuages",
			"agenda": [[7, 11, "poste"], [11, 13, ["teleporteur", "belvedere_3"]], [13, 18, "poste"], [18, 21, "fontaine_5"], [21, 7, "maison"]],
			"blob": {"couleur": MIEL, "rayon": 0.5, "haut": 1.0, "chapeau": "casquette", "paupieres": 0.15, "accent": BLEU_ROI},
			"humeur_base": 0.7, "traits": {"bavard": 0.9, "humour": 0.6, "curiosite": 0.9, "susceptible": 0.2, "rancunier": 0.1},
			"aime": {"carte_postale": 2.5, "gateau_lune": 1.5}, "deteste": {"caillou": -0.3},
			"repliques": {
				"accueil": [
					L("Bonjour bonjour ! Gommette, de la Poste des Nuages ! Vous êtes nouveau ? Je n'ai pas de courrier pour vous. Pas encore.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Toujours pas de courrier. Mais je garde l'œil ouvert. Les deux, même.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Douze lettres pour en bas ce matin ! Quatre pour Mycélia, trois pour Pogo, trois pour Grouillebourg, deux pour Vertige. C'est une bonne journée.", {})],
				"lui": [
					L("Je porte les lettres du palais aux quatre villes d'en bas. Non, je ne vous dirai pas comment je descends. Et non, les destinataires ne savent pas d'où elles viennent.", {}),
					L("Ce que disent les lettres ? Je ne les lis pas. Mousse les lisait, avant. Maintenant il garde une grille.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [L("Haute-Gelée écrit beaucoup au Dessous. Des conseils, surtout. Les gens d'en bas suivent très bien les conseils, quand ils ne savent pas qui les donne.", {})],
				"rumeur": [
					L("Il y a une lettre qui revient toujours, sans destinataire, avec un œil dessiné sur le sceau. Je la pose devant la grille du palais. Le lendemain, elle n'est plus là.", {}),
					L("La lettre à l'œil… elle venait d'en dessous du palais, alors ? Je ne la poserai plus devant la grille. Je crois que je la poserai devant vous.", {"a_trouve": "salle_anciens"}),
				],
				"interpelle": [L("Youhou ! Rien pour vous ! Mais bonjour quand même !", {}, "rire")],
			}},
		{"id": "colloide", "nom": "Professeur Colloïde", "titre": "bibliothécaire de la Bibliothèque des Bulles",
			"agenda": [[8, 12, "bibliotheque"], [12, 14, "jardin_2"], [14, 15, "bibliotheque"], [15, 17, "cour_4"], [17, 20, "bibliotheque"], [20, 23, "belvedere_1"], [23, 8, "maison"]],
			"blob": {"couleur": PRUNE, "rayon": 0.6, "haut": 1.15, "chapeau": "aucun", "paupieres": 0.35, "lunettes": true, "noeud": true, "accent": MIEL},
			"humeur_base": 0.5, "traits": {"bavard": 0.8, "humour": 0.3, "curiosite": 1.0, "susceptible": 0.4, "rancunier": 0.1},
			"aime": {"carte_tresor": 2.5, "carte_postale": 1.5, "eclat_cristal": 1.5}, "deteste": {"vieille_botte": -0.4},
			"repliques": {
				"accueil": [
					L("Un esprit d'en bas ! Fascinant. Professeur Colloïde, de la Bibliothèque des Bulles. Nous avons ici un livre sur chaque peuple du Dessous. Et un sur vous, depuis tout à l'heure.", {"visites_max": 0}),
					L("{surnom} ! J'ai ajouté une page à votre livre. Vous avez marché vite, ce matin.", {"visites_min": 1}),
				],
				"humeur": [L("J'ai classé quatre siècles d'histoire d'Ysmara. Il reste quatre siècles à classer. Le travail ne manque pas, c'est rassurant.", {})],
				"lui": [
					L("Chaque bulle de ma bibliothèque contient un livre. Quand on veut le lire, on crève la bulle. Les livres importants ont des bulles très, très solides.", {}),
					L("Il y a une bulle que je n'ai jamais pu crever. Le titre est « Ce que voient les Anciens ». Je ne sais pas qui sont les Anciens. Personne ne m'a répondu.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("D'après mes livres, Haute-Gelée flottait déjà quand les Nyctals ont planté le premier champignon. Nous les avons regardés pousser. Avec beaucoup d'attention.", {}),
					L("Les quatre peuples d'en bas croient qu'ils se sont choisi leurs coutumes. C'est touchant.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Ma bulle « Ce que voient les Anciens » a éclaté ce matin. Toute seule. Dedans, il n'y avait qu'une page, avec un seul mot : votre nom. Je ne sais pas quoi en penser. Je l'ai classée.", {"a_trouve": "secret_blobs"}),
					L("On dit que le roi Gloup XIV n'a jamais pris une décision lui-même. Je l'ai noté dans la colonne « rumeurs ». Puis je l'ai déplacé dans la colonne « probable ».", {}),
					L("Vous avez vu les Anciens ?! … Non, ne me dites rien. Si vous me dites quelque chose, ma bulle « Ce que voient les Anciens » va éclater, je le sens. Elle tremble déjà.", {"a_trouve": "salle_anciens"}),
				],
				"interpelle": [L("Vous ! Vous avez l'air d'un livre que je n'ai pas encore lu.", {})],
			}},
		{"id": "glucose", "nom": "Son Excellence Glucose", "titre": "ministre des Affaires d'en Bas",
			"agenda": [[9, 12, "palais_perron"], [12, 14, "confiserie_2"], [14, 15, ["belvedere_2", "fontaine_7"]], [15, 17, "cour_2"], [17, 18, "fontaine_7"], [18, 23, "palais_jardin"], [23, 9, "maison"]],
			"blob": {"couleur": TURQUOISE, "rayon": 0.65, "haut": 1.2, "chapeau": "haut_de_forme", "paupieres": 0.7, "medaille": true, "cape": true, "accent": PRUNE},
			"humeur_base": 0.4, "traits": {"bavard": 0.5, "humour": 0.4, "curiosite": 0.6, "susceptible": 0.5, "rancunier": 0.6},
			"aime": {"perle": 2.5, "eclat_cristal": 2.0}, "deteste": {"caillou": -0.6},
			"repliques": {
				"accueil": [
					L("Tiens, tiens. Un visiteur qui a trouvé le chemin. Son Excellence Glucose, ministre des Affaires d'en Bas. Je m'occupe… de vous, en quelque sorte. De vous tous.", {"visites_max": 0}),
					L("{surnom}. Comment vont les affaires, en bas ? Non, ne répondez pas : je le sais déjà.", {"visites_min": 1}),
				],
				"humeur": [L("Tout se passe exactement comme prévu. C'est ce qui me rend nerveux : c'est moi qui ai prévu.", {}, "rire")],
				"lui": [
					L("Les Affaires d'en Bas, c'est un petit ministère. Quatre villes, un Bourlingueur, quelques Lumens. Je ne m'en occupe qu'à plein temps.", {}),
					L("Je rends compte au roi. Le roi rend compte à… Non. Oubliez. Le roi ne rend compte à personne.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Le vaisseau des Lumens qui vous a amené ? Charmant engin. Il atterrit toujours au même endroit, au centre. Nous aimons que les choses arrivent au centre.", {}),
					L("Les Éclats ont ouvert une guilde, les Givrés ont une Glacière, les Trognes une soupe. Tout cela est très bien. Tout cela était prévu.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Mes Affaires d'en Bas viennent de changer de ministre, on dirait. Vous. Ne vous inquiétez pas : je vous laisse le bureau du coin.", {"a_trouve": "secret_blobs"}),
					L("Une rumeur ? J'en fabrique trois par jour, je n'en écoute aucune.", {}, "rire"),
					L("Vous êtes descendu. Bien. Ils vous attendaient. Moi, je ne vous attendais pas. C'est très inhabituel, pour moi.", {"a_trouve": "salle_anciens"}),
				],
				"interpelle": [L("Approchez, visiteur. Je voudrais voir de près à quoi ressemble quelqu'un d'imprévu.", {})],
			}},
		{"id": "glycerine", "nom": "Lady Glycérine", "titre": "dame de la haute société",
			"agenda": [[10, 13, "fontaine_8"], [13, 15, "confiserie_2"], [15, 17, "cour_3"], [17, 18, ["jardin_3", "place_banc_1"]], [18, 22, "palais_jardin"], [22, 10, "maison"]],
			"blob": {"couleur": LILAS, "rayon": 0.58, "haut": 1.18, "chapeau": "tiare", "paupieres": 0.6, "fraise": true, "accent": TURQUOISE},
			"humeur_base": 0.6, "traits": {"bavard": 1.0, "humour": 0.6, "curiosite": 0.9, "susceptible": 0.6, "rancunier": 0.4},
			"aime": {"perle": 2.5, "fleur_lune": 2.0, "gateau_lune": 1.5}, "deteste": {"vieille_botte": -0.8, "caillou": -0.5},
			"repliques": {
				"accueil": [
					L("Oh. Mon. Gloup. Un étranger ! Il faut absolument que je le raconte à tout le monde. Lady Glycérine, enchantée. Vous êtes au courant de rien, n'est-ce pas ? C'est adorable.", {"visites_max": 0}, "rire"),
					L("{surnom} ! Vous savez ce qu'on dit de vous ? Non ? Moi si. Tout est flatteur. Presque.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("J'ai trois nouvelles ce matin, dont deux vraies. C'est un très bon ratio.", {}, "rire")],
				"lui": [L("Je ne fais rien, très chère âme. C'est un travail à plein temps. Il faut être partout, tout entendre, et avoir l'air de rien.", {})],
				"ile": [
					L("Tout le monde à Haute-Gelée a un secret. Le Chambellan cache ses clés, le ministre cache ses lettres, et le roi… le roi cache le roi.", {}),
					L("Le soir, Son Excellence Glucose entre au palais par la petite porte du jardin. Je ne l'ai pas dit. Vous ne l'avez pas entendu.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("On dit que des yeux de pierre se sont ouverts en bas, dans les quatre villes. Tout le monde le dit. Enfin, moi je le dis, et après tout le monde le dit.", {"a_trouve": "yeux_anciens"}, "rire"),
					L("Il paraît que le roi a douze chapeaux et aucun avis. Ce n'est pas de moi. Enfin, si.", {}, "rire"),
					L("Vous avez vu le roi ! Alors, quel chapeau portait-il ? … La couronne ? Quel manque d'imagination. Il fait ça pour recevoir, voyez-vous.", {"a_trouve": "palais_blobs"}, "rire"),
				],
				"interpelle": [L("Ohé, l'étranger ! Venez, venez, j'ai des choses à ne pas vous dire.", {}, "rire")],
			}},
		{"id": "nappage", "nom": "Nappage", "titre": "gardien des cascades",
			"agenda": [[6, 10, "cascade_1"], [10, 13, "cascade_2"], [13, 15, "fontaine_4"], [15, 19, "cascade_3"], [19, 22, "belvedere_3"], [22, 6, "maison"]],
			"blob": {"couleur": CIEL, "rayon": 0.52, "haut": 1.05, "chapeau": "beret", "paupieres": 0.3, "accent": [0.2, 0.4, 0.7]},
			"humeur_base": 0.6, "traits": {"bavard": 0.5, "humour": 0.5, "curiosite": 0.6, "susceptible": 0.2, "rancunier": 0.1},
			"aime": {"fleur_lune": 2.0, "perle": 1.5}, "deteste": {"caillou": -0.3},
			"repliques": {
				"accueil": [
					L("Nappage, gardien des cascades. L'eau de la fontaine fait le tour de la ville et tombe dans le vide, par les trois bouches. Elle ne touche jamais le sol : elle devient nuage en chemin.", {"visites_max": 0}),
					L("{surnom}. Écoutez : la cascade de l'est chante plus haut aujourd'hui. Il va faire beau.", {"visites_min": 1}),
				],
				"humeur": [L("L'eau coule, les nuages se font, le Dessous reste à l'ombre quand il faut. Tout va bien.", {})],
				"lui": [L("Je règle les cascades. Un peu plus d'eau, un nuage de plus sur Mycélia. Un peu moins, du soleil sur Pogo. On me dit quand. Je ne demande pas pourquoi.", {})],
				"ile": [L("La fontaine ne s'arrête jamais. Le roi l'a dit. Enfin, c'est ce qu'on m'a dit que le roi avait dit.", {})],
				"rumeur": [
					L("Au fond de la fontaine, il y a une grille, et sous la grille, une lumière qui ne s'éteint jamais. Je la nettoie tous les jours. Elle me regarde.", {}),
					L("La lumière sous la fontaine… c'était eux, n'est-ce pas ? Je le savais. Demain, je la nettoierai avec plus d'égards.", {"a_trouve": "salle_anciens"}),
				],
				"interpelle": [L("Attention à l'eau, visiteur : elle est vieille et elle a mauvais caractère.", {}, "rire")],
			}},
		{"id": "bulle", "nom": "Bulle", "titre": "jardinier du palais",
			"agenda": [[6, 11, "jardin_1"], [11, 13, "jardin_2"], [13, 15, "fontaine_2"], [15, 19, "jardin_3"], [19, 21, "place_banc_2"], [21, 6, "maison"]],
			"blob": {"couleur": MENTHE, "rayon": 0.54, "haut": 1.02, "chapeau": "melon", "paupieres": 0.1, "accent": [0.35, 0.25, 0.18]},
			"humeur_base": 0.9, "traits": {"bavard": 0.6, "humour": 0.8, "curiosite": 0.5, "susceptible": 0.1, "rancunier": 0.0},
			"aime": {"fleur_lune": 2.5, "gateau_lune": 1.5}, "deteste": {"vieille_botte": -0.2},
			"repliques": {
				"accueil": [
					L("Oh, bonjour ! Bulle, jardinier. Faites attention aux arbres-pompons : si on les chatouille, ils rient, et après ils perdent leurs pompons.", {"visites_max": 0}, "rire"),
					L("{surnom} ! Les pompons ont repoussé. Ne les chatouillez pas.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Tout pousse ! Même ce que je n'ai pas planté. Surtout ce que je n'ai pas planté.", {}, "rire")],
				"lui": [L("Je suis le seul Dignitaire sans secret. Les autres disent que c'est mon secret. Je n'ai pas compris.", {}, "rire")],
				"ile": [L("La terre de l'île vient d'en bas, un peu de chaque région. Mycélia, le désert, la banquise, les récifs. Ça pousse mieux quand on mélange tout le monde.", {})],
				"rumeur": [
					L("Dans le jardin du palais, il y a une fleur qui se tourne toujours vers le bas. Vers le Dessous. Comme si elle surveillait quelque chose.", {}),
					L("Vous êtes entré au palais ? C'est beau, dedans ? Je n'y suis jamais allé. Je taille les haies de dehors. Ça me suffit : elles ne posent pas de questions.", {"a_trouve": "palais_blobs"}),
				],
				"interpelle": [L("Coucou ! Vous voulez voir un pompon tout neuf ?", {}, "rire")],
			}},
		# ================================================================ V258 : le roi
		{"id": "gloup", "nom": "Sa Majesté Gloup XIV", "court": "Sa Majesté", "titre": "roi de Haute-Gelée", "maison": "s_trone",
			"agenda": [[0, 24, "trone"]],
			"blob": {"couleur": [0.46, 0.22, 0.8], "rayon": 1.0, "haut": 2.1, "chapeau": "couronne", "paupieres": 0.45, "cape": true, "hermine": true, "medaille": true, "sceptre": true, "accent": [0.62, 0.06, 0.14]},
			"humeur_base": 0.5, "traits": {"bavard": 0.7, "humour": 0.6, "curiosite": 0.4, "susceptible": 0.7, "rancunier": 0.2},
			"aime": {"gateau_lune": 3.0, "perle": 2.0, "fleur_lune": 1.5}, "deteste": {"caillou": -0.6, "vieille_botte": -0.8},
			"prefixes": {
				"joie": ["Gloup-gloup !", "Royal !", "Délicieux !", "Ma couronne en frémit !"],
				"neutre": ["Hmm. Royalement.", "Voyons, voyons…", "Nous disions donc…", "Certes, certes."],
				"triste": ["Ma gelée royale retombe…", "Hélas, trois fois hélas.", "Nous sommes tout fondu."],
				"colere": ["Grumeau royal !", "Par ma couronne !", "Insolence !"],
			},
			"surnoms": [[0, "visiteur d'en bas"], [25, "cher porteur"], [50, "ami de la couronne"], [75, "presque noble"], [95, "Dignitaire d'honneur"]],
			"repliques": {
				"accueil": [
					L("Hmm ? Qui… Ah ! Le plateau ! Posez, posez. Nous sommes Gloup XIV, roi de Haute-Gelée. Et d'un peu plus que ça, entre nous. Enfin, c'est ce qu'on nous dit.", {"visites_max": 0}),
					L("{surnom} ! Vous revenez voir votre roi. C'est bien. Personne ne vient jamais. Ils ont tous peur de déranger. Nous ne faisons rien, pourtant.", {"visites_min": 1}),
				],
				"humeur": [
					L("Nous allons bien. Nous allons toujours bien. C'est écrit dans le règlement, et Gélon a écrit le règlement.", {}),
					L("La gelée de lune était parfaite. Pectine ne rate jamais rien. C'est peut-être elle qui devrait régner. Ne lui dites pas.", {"a_trouve": "plateau_roi"}, "rire"),
				],
				"lui": [
					L("Régner, c'est surtout signer. Chaque matin, des décisions arrivent sous notre porte. Nous les signons. Elles sont toujours très bonnes. Nous ne savons pas qui les écrit.", {}),
					L("Nous avons douze chapeaux. Un pour chaque humeur. Nous avons beaucoup d'humeurs. Mais pour recevoir, toujours la couronne : c'est l'usage.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Haute-Gelée gouverne le Dessous. Gélon gouverne Haute-Gelée. Et nous, nous gouvernons Gélon. Du moins, il nous le laisse croire. C'est très aimable de sa part.", {}),
					L("Les treize rois avant nous ont tous régné sur ce trône. Aucun n'a jamais su ce qu'il y a sous le palais. Nous non plus. Nous préférons ne pas savoir. Savoir, c'est fatigant.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Il paraît que vous savez quelque chose que nous ne savons pas. Gardez-le. Nous avons déjà douze chapeaux à porter : nous n'avons pas la place pour un secret.", {"a_trouve": "secret_blobs"}, "rire"),
					L("Le chapeau de pierre, sur le portemanteau ? Nous ne le portons jamais. Il n'est pas à nous. Il était là avant nous, avant notre père, avant le palais. Personne n'ose y toucher.", {}),
					L("Vous êtes descendu ?! Ne nous dites rien. Nous ne voulons pas savoir ce qu'ils pensent de nous. Ils nous regardent, c'est tout. Depuis quatorze règnes.", {"a_trouve": "passage_anciens"}),
					L("Alors ? Ils vous ont parlé ? À nous, jamais. Pas un mot en quatorze règnes. Nous sommes un peu vexé. Royalement vexé.", {"a_trouve": "salle_anciens"}),
				],
				"interpelle": [L("Vous, là ! Approchez du trône. Nous ne mordons pas. Nous n'avons pas de dents.", {}, "rire")],
				"au_revoir": [L("Allez, allez. Et repassez : personne ne vient jamais nous voir. Les chapeaux, ce n'est pas une compagnie.", {}, "salut")],
			}},
	]
