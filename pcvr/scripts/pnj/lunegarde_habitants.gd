extends RefCounted
## Extension « Lunegarde » : la Meute, les hommes-loups de Lunegarde, la cité flottante d'Ysmara (l'île du
## Croc-de-Lune). Des loups debout, poilus, de grandes oreilles, des yeux qui luisent ; des artisans du Moyen
## Âge qui ont trouvé le néon : on forge à l'ancienne, mais l'enclume est branchée ; on lit des grimoires,
## mais sur écran. Ils appellent les visiteurs « Sans-Poil », et le sont de moins en moins à mesure qu'on les
## connaît. Ils hurlent à la lune (quand on sonne le Cor, à minuit, ou de joie), ils roulent en trottinette et
## en skate, et la Rampe est leur fierté.
##  - Hurlevent, le Grand Loup de la Meute ; Croc-d'Acier, capitaine de la Garde ; Lanterne, le veilleur de nuit ;
##  - les boutiques : Griotte (la taverne « Le Croc Électrique »), Tison (la Forge-Néon), Boulon (Pièces &
##    Prothèses), Ollie (Trottis & Skates), Sauge (Herbes & Circuits), Grimoire (les Archives du Croc), Tictac
##    (les Rouages de Lune), Miche (le Fournil de la Lune), Zip (Cuirs & Néons), Frange (le Toiletteur) ;
##  - et Pelage (au Marché de la Pleine Lune), Vibra (la violoniste de la place), Manivelle (le liftier de
##    l'Ascenseur), Mère-Grise (la doyenne, qui raconte sur les bancs de la Lisière).
## Tous sont des adultes. Même cerveau et même vie réglée par l'heure que les autres habitants. Leur corps :
## chacun emprunte celui d'un habitant (clé « corps »), au poil de la fiche (« teinte ») ; par-dessus, la tête
## de loup, la crinière, la queue et les pièces cyber (fiche « loup » : pnj_loup_lunegarde.gd). Les lieux :
## ext_lunegarde/ile_lunegarde.gd. « maison » : « auto » (lunegarde.gd leur donne une maison de la ville).

const Azur = preload("res://scripts/pnj/azur_habitants_v56.gd")

const COMMON := {
	"au_revoir": [
		{"t": "Que la lune éclaire ta route, {surnom}. Et si elle ne l'éclaire pas, prends une trottinette : elles ont des phares.", "si": {}, "geste": "salut"},
		{"t": "Ce soir, la lune est belle. Reste un peu : à minuit, toute la ville hurle. C'est très émouvant. Et très bruyant.", "si": {"soir": true}, "geste": "salut"},
	],
	"frappe": [{"t": "Grrr ! Attention, Sans-Poil : je mords. Pas fort. Mais je mords.", "si": {}, "geste": "colere", "humeur": -0.4}],
	"cadeau_neutre": [{"t": "Pour moi ? Ça sent le voyage. Merci, je le mettrai près de la fenêtre, côté lune.", "si": {}}],
	"cadeau_aime": [{"t": "{dernier_cadeau} ! Regarde ma queue : elle remue toute seule. Je n'y peux rien, c'est de la joie.", "si": {}, "geste": "rire"}],
	"cadeau_deteste": [{"t": "Ah. Ça… pique le nez. Un nez de loup, c'est sensible, tu sais. Merci quand même.", "si": {}, "humeur": -0.1}],
	"cadeau_refus": [{"t": "Une arme ? Range ça. À Lunegarde, on règle nos disputes au skate : le premier qui tombe a tort.", "si": {}}],
	"souvenir": [{"t": "Si je me souviens de toi ? Je me souviens de ton odeur, {surnom}. C'est mieux qu'un visage.", "si": {}}],
	"quete_inconnue": [{"t": "Moi, je n'ai rien perdu. Demande à Hurlevent : un Grand Loup a toujours un souci quelque part.", "si": {}}],
	"blague": [
		{"t": "Comment appelle-t-on un loup qui fait du skate ? Un loup-roulant ! … Ne fais pas cette tête, ici elle fait un malheur.", "si": {}, "geste": "rire"},
		{"t": "Pourquoi les loups n'ont pas de montre ? Parce qu'ils ont la lune. Et Tictac. Surtout Tictac, il ne veut pas qu'on l'oublie.", "si": {}, "geste": "rire"},
		{"t": "Un loup entre dans une boutique de néons. Il demande : « Vous avez quelque chose qui brille moins que mes yeux ? » On n'a rien trouvé.", "si": {}, "geste": "rire"},
	],
	"boutique": [{"t": "Renifle, regarde, choisis. Tu as {pieces} pièces : ici, on dit des « croquettes ».", "si": {}}],
	"boutique_fermee": [{"t": "Fermé ! Même les loups dorment. Le jour, surtout.", "si": {}}],
	"achat": [{"t": "Marché conclu : {objet}, pour {prix} croquettes. Prends-en soin, la Meute te regarde.", "si": {}, "geste": "salut"}],
	"achat_pauvre": [{"t": "Il en faut {prix}, tu en as {pieces}. Même un louveteau sait compter jusque-là.", "si": {}}],
	"achat_deja": [{"t": "Tu en as déjà un. Les loups chassent en meute, pas les objets.", "si": {}}],
	"achat_plein": [{"t": "Ton sac déborde, {surnom}. Vide-le un peu, je t'attends.", "si": {}, "geste": "rire"}],
	"vente": [{"t": "Pour ça, je te donne {prix} croquettes. Parole de loup.", "si": {}}],
	"vente_lot": [{"t": "Tout le lot ? Belle chasse ! {prix} croquettes, et une caresse derrière l'oreille si tu veux. Non ? Comme tu veux.", "si": {}, "geste": "rire"}],
	"marchande_oui": [{"t": "Tu marchandes comme un vieux loup. D'accord, un peu moins. Mais tu ne le dis à personne.", "si": {}, "geste": "rire"}],
	"marchande_non": [{"t": "Non. Ce prix-là, je l'ai flairé moi-même, il est juste.", "si": {}}],
	"marchande_deja": [{"t": "On a déjà discuté le bout de gras aujourd'hui. Reviens demain, la lune aura tourné.", "si": {}}],
}

const BASE := {
	"prefixes": {
		"joie": ["Ahouuu !", "Par la pleine lune !", "Haha, quelle belle soirée !", "Ma queue remue !"],
		"neutre": ["Hm.", "Voyons…", "Bon.", "Je flaire…"],
		"triste": ["Oh… mes oreilles tombent.", "Misère de lune…", "Snif.", "Quelle nuit sans étoiles…"],
		"colere": ["Grrr !", "Par mes crocs !", "Nom d'un néon !", "Wouf !"],
	},
	"tics": ["Parole de loup.", "La Meute est une famille.", "Que la lune t'éclaire.", "On ne court jamais seul."],
	"humeur_mots": [[0.6, "la queue qui remue"], [0.25, "les oreilles dressées"], [-0.25, "un peu grognon"], [-0.6, "les oreilles en arrière"], [-2.0, "les crocs dehors"]],
	"surnoms": [[0, "Sans-Poil"], [25, "petit louveteau"], [50, "jeune loup"], [75, "loup de la Meute"], [95, "Grand Loup d'honneur"]],
}

## Les poils, les yeux, les étoffes.
const GRIS := [0.46, 0.46, 0.5]
const GRIS_CLAIR := [0.66, 0.66, 0.68]
const ARGENT := [0.78, 0.78, 0.82]
const BRUN := [0.42, 0.3, 0.2]
const ROUX := [0.62, 0.36, 0.18]
const NOIR := [0.16, 0.15, 0.17]
const SABLE := [0.72, 0.6, 0.42]
const BLANC := [0.9, 0.9, 0.9]
const CREME := [0.92, 0.86, 0.74]
const Y_AMBRE := [1.0, 0.7, 0.2]
const Y_CYAN := [0.3, 0.9, 1.0]
const Y_ROSE := [1.0, 0.35, 0.75]
const Y_VERT := [0.45, 1.0, 0.45]
const Y_OR := [1.0, 0.85, 0.3]
const N_CYAN := [0.2, 0.9, 1.0]
const N_ROSE := [1.0, 0.25, 0.7]
const N_AMBRE := [1.0, 0.65, 0.15]
const N_VERT := [0.4, 1.0, 0.45]
const N_VIOLET := [0.65, 0.35, 1.0]
const E_CUIR := [0.32, 0.2, 0.13]
const E_NUIT := [0.12, 0.14, 0.24]
const E_ROUGE := [0.55, 0.12, 0.15]
const E_VERT := [0.2, 0.34, 0.22]
const E_VIOLET := [0.32, 0.18, 0.4]
const E_GRIS := [0.3, 0.3, 0.33]
const E_LIN := [0.82, 0.78, 0.68]
const E_OR := [0.8, 0.62, 0.2]
const E_NOIR := [0.08, 0.08, 0.1]

## Les lieux de la ville que les agendas peuvent nommer (ile_lunegarde.gd), plus « maison ».
const SPOTS := ["place_banc_1", "place_banc_2", "place_banc_3", "place_banc_4", "place_banc_5", "place_banc_6", "place_banc_7", "place_banc_8",
	"place_1", "place_2", "place_3", "place_4", "place_5", "place_6", "crieur", "donjon_garde_1", "donjon_garde_2",
	"etal_1", "etal_2", "etal_3", "etal_4", "etal_5", "etal_6", "marche_client_1", "marche_client_2", "marche_client_3", "marche_client_4",
	"marche_client_5", "marche_client_6", "rampe_1", "rampe_2", "rampe_3", "rampe_4", "lisiere_banc_1", "lisiere_banc_3",
	"lisiere_banc_4", "lisiere_banc_5", "lisiere_banc_6", "livraisons",
	"ascenseur", "terrasse_1", "terrasse_2", "terrasse_3", "terrasse_4", "devant_taverne", "devant_forge", "devant_atelier", "devant_location",
	"devant_apothicaire", "devant_archives", "devant_horloger", "devant_boulangerie", "devant_couture", "devant_barbier"]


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
	out["groupe"] = "lunegarde"
	out["village"] = "lunegarde"
	# le gabarit d'un loup (pas d'oreilles d'elfe : les siennes sont sur le crâne)
	var mo: Dictionary = out.get("monstre", {})
	if not mo.has("oreilles"):
		mo["oreilles"] = 0.0
	if not mo.has("taille"):
		mo["taille"] = 1.08
	out["monstre"] = mo
	if not out.has("loup"):
		out["loup"] = {}
	# le corps emprunté : la peau prend la couleur du poil, les étoffes celles de la fiche, pas de cheveux
	if out.has("corps") and not out.has("look64"):
		var t: Array = out.get("teinte", GRIS)
		var az: Dictionary = out.get("azur", {})
		var y: Array = az.get("yeux", Y_AMBRE)
		var look: Dictionary = {"peau": t, "poils": [t[0] * 0.6, t[1] * 0.6, t[2] * 0.6], "sourcils": [t[0] * 0.5, t[1] * 0.5, t[2] * 0.5],
			"levres": [0.12, 0.1, 0.1], "levres_force": 0.6, "rose": 0.0, "iris": y, "fard_force": 0.0,
			"cils": [0.08, 0.08, 0.06], "habits": az.get("haut", E_CUIR), "habits2": az.get("haut2", E_LIN), "cheveux_style": ""}
		out["look64"] = look
	return out


static func all_profiles() -> Array:
	var out: Array = []
	for d in _all() + _voisins():
		out.append(complete(d))
	return out


static func ids() -> Array:
	var out: Array = []
	for d in _all() + _voisins():
		out.append(str(d["id"]))
	return out


static func _all() -> Array:
	return [
		{"id": "hurlevent_lg", "corps": "ulric", "nom": "Hurlevent", "titre": "Grand Loup de la Meute", "maison": "auto", "chauve": true,
			"agenda": [[8, 12, "place_1"], [12, 14, "terrasse_1"], [14, 18, ["crieur", "donjon_garde_2", "place_4"]], [18, 23, "place_banc_1"], [23, 8, "maison"]],
			"azur": {"yeux": Y_OR, "haut": E_ROUGE, "haut2": E_OR, "taille": 1.0},
			"teinte": ARGENT, "monstre": {"taille": 1.14, "large": 1.1},
			"loup": {"museau": 1.1, "oreilles": 1.1, "poil2": BLANC, "cyber": ["collier"], "neon": N_AMBRE, "queue_long": 1.2},
			"demon": {"lueur": Y_OR, "tenue": "noble", "objet": "baton"},
			"humeur_base": 0.55, "traits": {"bavard": 0.7, "humour": 0.4, "curiosite": 0.6, "susceptible": 0.4, "rancunier": 0.2},
			"aime": {"gateau_lune": 3.0, "biscuit_lunaire": 2.5, "eclat_lune": 3.0, "perle": 2.0}, "deteste": {"vieille_botte": -0.5},
			"repliques": {
				"accueil": [
					L("Un Sans-Poil, sur l'île du Croc-de-Lune ! Approche. Je suis Hurlevent, Grand Loup de la Meute. Ici, on t'accueille… à condition que tu ne marches pas sur les queues.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Tu reviens. La Meute t'a flairé dès la sortie de l'Ascenseur. Bienvenue chez toi.", {"visites_min": 1}),
				],
				"humeur": [L("La ville tourne, les néons brillent, la Rampe est pleine : un Grand Loup ne demande rien de plus. Sauf peut-être un gâteau de lune.", {})],
				"lui": [
					L("Grand Loup, ce n'est pas un titre : c'est une promesse. Celle de hurler le premier quand tout va bien, et le dernier quand tout va mal.", {}),
					L("Dans ma jeunesse, je descendais la rue du Sud en trottinette sans freins. Aujourd'hui, je la descends à pied. Avec dignité. Et des freins.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Nos ancêtres ont trouvé ce rocher qui flottait seul au-dessus de la jungle. Ils ont dit : « Ici, on est plus près de la lune. » Et ils ont bâti.", {}),
					L("Les murs sont du Moyen Âge, les lumières du futur. Nous, on est entre les deux : on aime les vieilles pierres et les choses qui clignotent.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("On raconte qu'une nuit, quelqu'un a volé la lune holographique de l'Horloge. Les affiches « Recherché » sont encore partout. Moi, je pense qu'elle est partie se promener.", {}, "rire")],
				"interpelle": [L("Toi, le Sans-Poil ! Viens donc saluer le Grand Loup.", {"visites_max": 0}, "salut"), L("{surnom} ! Viens t'asseoir près de moi, la soirée est douce.", {"visites_min": 1})],
			}},
		{"id": "griotte_lg", "corps": "brunehaut", "nom": "Griotte", "titre": "tavernière du « Croc Électrique »", "maison": "auto", "chauve": true,
			"agenda": [[10, 1, "devant_taverne"], [1, 10, "maison"]],
			"azur": {"yeux": Y_ROSE, "haut": E_VIOLET, "haut2": E_LIN, "taille": 1.0},
			"teinte": ROUX, "monstre": {"taille": 1.04, "large": 1.05},
			"loup": {"museau": 0.9, "oreilles": 1.0, "poil2": CREME, "cyber": ["anneaux"], "neon": N_ROSE},
			"demon": {"lueur": Y_ROSE, "tenue": "cuisinier"},
			"humeur_base": 0.75, "traits": {"bavard": 0.9, "humour": 0.8, "curiosite": 0.7, "susceptible": 0.2, "rancunier": 0.1},
			"aime": {"fraise_geante": 2.5, "miel": 2.0, "chocolat_chaud": 2.0}, "deteste": {"champignon_braise": -0.5},
			"boutique": {"vend": {"soda_neon": 6, "chocolat_chaud": 7, "gateau_lune": 9, "nouilles_neo": 10, "brochette_poisson": 8, "sirop_menthe": 5},
				"achete": {"miel": 4, "baies": 1, "pomme": 1, "sardine": 2, "champignon": 1}},
			"repliques": {
				"accueil": [
					L("Entre, entre, au Croc Électrique ! Soda de néon, chocolat qui fume, gâteau de lune. Tout ce qu'il faut pour bien hurler après.", {"visites_max": 0}, "salut"),
					L("Ma cliente préférée ! Ne le dis pas aux autres, je le dis à tout le monde.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Ça fourmille ce soir. Quand la taverne est pleine, mes oreilles chantent.", {})],
				"lui": [L("J'ai ouvert le Croc Électrique avec trois tonneaux et un seul néon. Le néon grésillait. Les clients ont cru que c'était fait exprès. Depuis, ils grésillent tous.", {}, "rire")],
				"ile": [L("Ici, tout le monde passe : les gardes après leur ronde, les skateurs après leurs chutes, et Hurlevent après ses discours.", {})],
				"rumeur": [L("Il paraît que Tictac a réglé l'Horloge-Lune avec une minute d'avance pour que la taverne ferme plus tôt. Je le surveille.", {}, "rire")],
				"boutique": [L("Soda de néon, chocolat chaud, gâteau de lune, nouilles, brochettes. Et j'achète ce qui se mange. Tu as {pieces} croquettes.", {}, "rire")],
				"interpelle": [L("Hé, toi ! Tu as l'air d'avoir soif. Viens au Croc Électrique !", {}, "salut")],
			}},
		{"id": "tison_lg", "corps": "grumbald", "nom": "Tison", "titre": "forgeron de la Forge-Néon", "maison": "auto", "chauve": true,
			"agenda": [[8, 19, "devant_forge"], [19, 22, ["terrasse_2", "place_banc_2"]], [22, 8, "maison"]],
			"azur": {"yeux": Y_AMBRE, "haut": E_CUIR, "haut2": E_GRIS, "taille": 1.0},
			"teinte": NOIR, "monstre": {"taille": 1.16, "large": 1.18},
			"loup": {"museau": 1.0, "oreilles": 0.9, "poil2": GRIS, "cyber": ["bras"], "neon": N_AMBRE},
			"demon": {"lueur": Y_AMBRE, "tenue": "forgeron", "objet": "marteau"},
			"humeur_base": 0.4, "traits": {"bavard": 0.3, "humour": 0.4, "curiosite": 0.4, "susceptible": 0.5, "rancunier": 0.3},
			"aime": {"minerai_fer": 2.5, "obsidienne": 2.5, "coeur_magma": 3.0}, "deteste": {"bonbon_nuage": -0.5},
			"boutique": {"vend": {"epee": 40, "hache": 30, "epee_naine": 60, "pelle": 12}, "achete": {"minerai_fer": 4, "obsidienne": 6, "boulon": 2, "ressort": 2}},
			"repliques": {
				"accueil": [
					L("Hm. Un Sans-Poil. Tu veux une lame ? Ici, on les trempe dans l'eau froide et dans la lumière bleue. Elles coupent mieux. Et elles brillent.", {"visites_max": 0}),
					L("Te revoilà. Ton épée tient toujours ? Bien.", {"visites_min": 1}),
				],
				"humeur": [L("Le feu est bon, l'enclume chante. Je ne demande rien d'autre.", {})],
				"lui": [L("Ce bras de métal ? Un coup de marteau raté, il y a longtemps. Boulon m'en a fait un neuf. Il frappe plus fort que l'ancien. Je ne me plains pas.", {})],
				"ile": [L("On forge comme nos ancêtres. Mais l'enclume est branchée sur le réseau de la ville : quand je tape, les lampadaires clignotent. Les voisins ont l'habitude.", {}, "rire")],
				"rumeur": [L("Ollie dit que ses planches sont plus solides que mes épées. On verra le jour où il essaiera de couper du pain avec.", {})],
				"boutique": [L("Lames, haches, pelles. J'achète le fer, l'obsidienne, les boulons, les ressorts. Tu as {pieces} croquettes.", {})],
				"interpelle": [L("Toi. Tes armes ont l'air fatiguées. Viens voir.", {})],
			}},
		{"id": "boulon_lg", "corps": "zigomar", "nom": "Boulon", "titre": "prothésiste de « Pièces & Prothèses »", "maison": "auto", "chauve": true,
			"agenda": [[9, 18, "devant_atelier"], [18, 20, "rampe_2"], [20, 23, "terrasse_3"], [23, 9, "maison"]],
			"azur": {"yeux": Y_CYAN, "haut": E_GRIS, "haut2": E_NUIT, "taille": 1.0},
			"teinte": GRIS, "monstre": {"taille": 1.0, "large": 1.0},
			"loup": {"museau": 0.85, "oreilles": 1.15, "poil2": GRIS_CLAIR, "cyber": ["visiere", "bras", "anneaux"], "neon": N_CYAN},
			"demon": {"lueur": Y_CYAN, "tenue": "savant"},
			"humeur_base": 0.6, "traits": {"bavard": 0.8, "humour": 0.6, "curiosite": 0.95, "susceptible": 0.3, "rancunier": 0.1},
			"aime": {"engrenage": 2.5, "ressort": 2.0, "fragment_meteorite": 3.0, "robot_poche": 2.5}, "deteste": {"vieille_botte": -0.5},
			"boutique": {"vend": {"robot_poche": 30, "canard_mecanique": 18, "lunettes_kaleido": 22, "grille_pain_solaire": 26}, "achete": {"boulon": 3, "engrenage": 5, "ressort": 3, "fragment_meteorite": 12}},
			"repliques": {
				"accueil": [
					L("Bienvenue chez Pièces & Prothèses ! Une patte qui grince ? Une oreille qui capte mal ? Une queue qui ne remue plus ? Je répare tout ce qui bouge.", {"visites_max": 0}, "salut"),
					L("Ah, {surnom} ! Tu as encore tous tes morceaux d'origine ? Dommage. Je plaisante. À moitié.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("J'ai réparé trois pattes, une horloge et un grille-pain aujourd'hui. Le grille-pain était le plus bavard.", {}, "rire")],
				"lui": [L("Ma visière ? Elle me montre la chaleur des choses. Les loups voient bien la nuit, mais moi, je vois aussi si ton chocolat est encore chaud.", {})],
				"ile": [L("Lunegarde a cent ans de vieilles pierres et dix ans de néons. Le mélange tient avec des boulons. Beaucoup de boulons. C'est pour ça qu'on m'appelle comme ça.", {})],
				"rumeur": [L("Quelqu'un a branché un haut-parleur dans la cloche de l'Horloge. Je ne dis pas que c'est moi. Mais c'est moi.", {}, "rire")],
				"boutique": [L("Robots de poche, canards mécaniques, lunettes qui font des étoiles, grille-pain au soleil. J'achète les boulons, les engrenages, les ressorts. Tu as {pieces} croquettes.", {})],
				"interpelle": [L("Hé ! Tu as quelque chose qui grince ? Je l'entends d'ici.", {})],
			}},
		{"id": "ollie_lg", "corps": "pixel", "nom": "Ollie", "titre": "loueur de « Trottis & Skates »", "maison": "auto", "chauve": true,
			"agenda": [[9, 17, "devant_location"], [17, 23, ["rampe_1", "rampe_3"]], [23, 9, "maison"]],
			"azur": {"yeux": Y_VERT, "haut": [0.2, 0.55, 0.35], "haut2": E_NOIR, "taille": 1.0},
			"teinte": SABLE, "monstre": {"taille": 1.0, "large": 0.96},
			"loup": {"museau": 0.8, "oreilles": 1.2, "poil2": CREME, "cyber": ["anneaux", "collier"], "neon": N_VERT, "queue_long": 1.1},
			"demon": {"lueur": Y_VERT},
			"humeur_base": 0.85, "traits": {"bavard": 0.9, "humour": 0.9, "curiosite": 0.6, "susceptible": 0.1, "rancunier": 0.0},
			"aime": {"soda_neon": 2.5, "bombe_peinture": 2.5, "badge_visiteur": 1.5}, "deteste": {"tisane_lune": -0.3},
			"boutique": {"vend": {"bombe_peinture": 6, "badge_visiteur": 4, "chapeau_parc": 9, "sifflet_os": 5}, "achete": {"boulon": 2, "ressort": 2, "bombe_peinture": 3}},
			"repliques": {
				"accueil": [
					L("Yo, Sans-Poil ! Bienvenue chez Trottis & Skates ! Les trottinettes et les planches sont en libre-service sur les stations, tu en prends une, tu roules, tu la poses. Facile.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Alors, tu as tenté le grand saut de la Rampe ? Non ? Il faut prendre de l'élan. Beaucoup d'élan.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Une journée sans chute, c'est une journée où on n'a rien appris. Aujourd'hui, j'ai beaucoup appris.", {}, "rire")],
				"lui": [
					L("On m'appelle Ollie parce que mon premier mot, c'était « hop ». Et parce que je saute par-dessus tout. Les bancs, les tonneaux, Croc-d'Acier une fois. Il n'a pas aimé.", {}, "rire"),
					L("Le skate, c'est simple : élan, Espace pour sauter, et Maj pour la vitesse. Dans le casque, la gâchette pour pousser, le bouton du dessous pour sauter.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [L("La Rampe, c'est le cœur de la ville. Les vieux disent que c'est la place. Les vieux se trompent, mais ils ont le droit.", {}, "rire")],
				"rumeur": [L("Il paraît que quelqu'un a fait le tour du chemin de ronde en skate sans poser le pied. Ce quelqu'un, c'est moi. Personne ne m'a vu. C'est dommage.", {}, "rire")],
				"boutique": [L("Les engins, c'est gratuit, sur les stations. Ici, je vends les bombes de peinture, les badges, les casquettes et les sifflets. Tu as {pieces} croquettes.", {})],
				"interpelle": [L("Hé ! Tu veux essayer une planche ? Il y en a sur la station juste là !", {}, "salut")],
			}},
		{"id": "sauge_lg", "corps": "eglantine", "nom": "Sauge", "titre": "apothicaire de « Herbes & Circuits »", "maison": "auto", "chauve": true,
			"agenda": [[8, 18, "devant_apothicaire"], [18, 20, "lisiere_banc_1"], [20, 8, "maison"]],
			"azur": {"yeux": Y_VERT, "haut": E_VERT, "haut2": E_LIN, "taille": 1.0},
			"teinte": GRIS_CLAIR, "monstre": {"taille": 1.02, "large": 0.98},
			"loup": {"museau": 0.95, "oreilles": 1.0, "poil2": BLANC, "neon": N_VERT},
			"demon": {"lueur": Y_VERT, "tenue": "savant", "objet": "livre"},
			"humeur_base": 0.5, "traits": {"bavard": 0.6, "humour": 0.4, "curiosite": 0.8, "susceptible": 0.4, "rancunier": 0.2},
			"aime": {"fleur_lune": 3.0, "champi_lune": 2.5, "the_menthe": 2.0, "graines": 1.5}, "deteste": {"soda_neon": -0.3},
			"boutique": {"vend": {"potion_seve": 14, "tisane_lune": 6, "potion_mana": 16, "sirop_toux": 5, "pastilles_miel": 4}, "achete": {"champignon": 1, "baies": 1, "champi_lune": 6, "miel": 3}},
			"repliques": {
				"accueil": [
					L("Herbes & Circuits, bonjour. Ici, on soigne les loups avec des plantes, et les machines avec… des plantes aussi, parfois. Ça marche mieux qu'on ne croit.", {"visites_max": 0}),
					L("Te revoilà, {surnom}. Tu as bonne mine. Enfin, pour quelqu'un qui n'a pas de poil.", {"visites_min": 1}),
				],
				"humeur": [L("Les herbes de la Lisière ont bien poussé cette semaine. Je suis d'humeur verte.", {})],
				"lui": [L("Je cueille au clair de lune, comme ma mère, et je range mes bocaux par ordre de couleur… sous des néons. Ma mère n'aurait pas aimé les néons.", {})],
				"ile": [L("Sous l'île, il y a des cristaux qui luisent la nuit. On dit qu'ils la font flotter. Moi, je dis qu'ils font surtout de très jolies tisanes.", {})],
				"rumeur": [L("Frange a teint la crinière de Hurlevent en bleu, une fois, par erreur. Hurlevent a dit que c'était voulu. Personne n'a osé le contredire.", {}, "rire")],
				"boutique": [L("Potions de sève et de magie, tisanes de lune, sirops, pastilles. J'achète ce qui pousse. Tu as {pieces} croquettes.", {})],
				"interpelle": [L("Toi, tu tousses ? Non ? Alors tu tousseras. Viens voir mes sirops.", {})],
			}},
		{"id": "grimoire_lg", "corps": "hilaire", "nom": "Grimoire", "titre": "archiviste des Archives du Croc", "maison": "auto", "chauve": true,
			"agenda": [[9, 19, "devant_archives"], [19, 22, "place_banc_3"], [22, 9, "maison"]],
			"azur": {"yeux": Y_CYAN, "haut": E_NUIT, "haut2": E_OR, "taille": 1.0},
			"teinte": BRUN, "monstre": {"taille": 1.0, "large": 0.95},
			"loup": {"museau": 1.05, "oreilles": 0.9, "poil2": GRIS_CLAIR, "cyber": ["visiere"], "neon": N_VIOLET},
			"demon": {"lueur": Y_CYAN, "tenue": "savant", "objet": "livre"},
			"humeur_base": 0.45, "traits": {"bavard": 0.85, "humour": 0.3, "curiosite": 0.95, "susceptible": 0.6, "rancunier": 0.3},
			"aime": {"grimoire": 3.0, "papyrus_thot": 2.5, "manga_neo": 2.0, "plume_corbeau": 1.5}, "deteste": {"bombe_peinture": -0.6},
			"boutique": {"vend": {"grimoire": 35, "fanzine": 6, "manga_neo": 8, "boussole_nuages": 20}, "achete": {"plume_corbeau": 2, "papyrus_thot": 10, "manga_neo": 3}},
			"repliques": {
				"accueil": [
					L("Chut. Bienvenue aux Archives du Croc. Ici dorment tous les livres de la Meute : la moitié sur papier, la moitié sur écran, et un troisième quart que personne ne retrouve.", {"visites_max": 0}),
					L("Ah, {surnom}. Tu viens lire ? Ou tu viens me demander où sont les toilettes ? Les deux sont permis.", {"visites_min": 1}),
				],
				"humeur": [L("J'ai classé quatre cents rouleaux aujourd'hui. Puis Ollie est entré en skate. Il faudra recommencer.", {})],
				"lui": [L("Ma visière lit les vieux grimoires à ma place, quand mes yeux fatiguent. Elle a un petit défaut : elle lit à voix haute.", {}, "rire")],
				"ile": [
					L("D'après les Annales, la Meute est arrivée ici par une nuit de pleine lune, en suivant une odeur de pain chaud. C'était sûrement le Fournil. Il n'existait pas encore. Les Annales ne sont pas parfaites.", {}),
					L("Le Donjon du Croc est fermé depuis cent ans. Les Annales disent qu'il garde un secret. Les Annales disent beaucoup de choses.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("On murmure qu'un passage relie les caves du Donjon au dessous de l'île, là où luisent les cristaux. Je n'y crois pas. Mais je l'ai noté.", {})],
				"boutique": [L("Grimoires, fanzines, mangas, boussoles des nuages. J'achète les plumes et les papyrus. Tu as {pieces} croquettes.", {})],
				"interpelle": [L("Psst. Tu aimes les histoires ? Les Archives en sont pleines.", {})],
			}},
		{"id": "tictac_lg", "corps": "odon", "nom": "Tictac", "titre": "horloger des Rouages de Lune", "maison": "auto", "chauve": true,
			"agenda": [[8, 18, "devant_horloger"], [18, 20, "place_banc_5"], [20, 8, "maison"]],
			"azur": {"yeux": Y_OR, "haut": E_GRIS, "haut2": E_OR, "taille": 1.0},
			"teinte": GRIS_CLAIR, "monstre": {"taille": 0.98, "large": 1.0},
			"loup": {"museau": 0.9, "oreilles": 1.0, "poil2": BLANC, "cyber": ["visiere"], "neon": N_AMBRE},
			"demon": {"lueur": Y_OR, "tenue": "savant"},
			"humeur_base": 0.5, "traits": {"bavard": 0.5, "humour": 0.5, "curiosite": 0.7, "susceptible": 0.7, "rancunier": 0.4},
			"aime": {"engrenage_or": 3.0, "engrenage": 2.0, "ressort": 1.5, "montre_envers": 2.0}, "deteste": {"vieille_botte": -0.5},
			"boutique": {"vend": {"montre_envers": 25, "boussole": 12, "boussole_sud": 14, "canard_mecanique": 18}, "achete": {"engrenage": 5, "ressort": 3, "boulon": 2}},
			"repliques": {
				"accueil": [
					L("Bienvenue aux Rouages de Lune. Tu arrives à 7 secondes près à l'heure de mon thé. Je te pardonne.", {"visites_max": 0}),
					L("{surnom}. Tu es en avance. Ou en retard. Ça dépend de quelle horloge on écoute. Moi, j'écoute la mienne.", {"visites_min": 1}),
				],
				"humeur": [L("Tout tourne rond aujourd'hui. Les engrenages, les aiguilles, et même mon humeur.", {})],
				"lui": [L("C'est moi qui remonte l'Horloge-Lune chaque matin. Cent quarante-quatre tours de manivelle. Je les compte à voix haute. Les voisins aussi.", {}, "rire")],
				"ile": [L("La lune de l'Horloge tourne sur elle-même. Elle ne sert à rien. C'est la plus belle chose que j'aie fabriquée.", {})],
				"rumeur": [L("Griotte dit que je mets l'Horloge en avance pour fermer sa taverne. C'est faux. Je la mets en retard, pour avoir plus de temps pour le thé.", {}, "rire")],
				"boutique": [L("Montres qui tournent à l'envers, boussoles, canards mécaniques. J'achète engrenages, ressorts, boulons. Tu as {pieces} croquettes.", {})],
				"interpelle": [L("Toi ! Quelle heure est-il ? … Non, ne réponds pas, je le sais. Je vérifiais.", {})],
			}},
		{"id": "miche_lg", "corps": "olga", "nom": "Miche", "titre": "boulangère du Fournil de la Lune", "maison": "auto", "chauve": true,
			"agenda": [[5, 14, "devant_boulangerie"], [14, 18, "etal_1"], [18, 21, "terrasse_4"], [21, 5, "maison"]],
			"azur": {"yeux": Y_AMBRE, "haut": E_LIN, "haut2": E_ROUGE, "taille": 1.0},
			"teinte": CREME, "monstre": {"taille": 1.0, "large": 1.12},
			"loup": {"museau": 0.85, "oreilles": 0.95, "poil2": BLANC, "neon": N_AMBRE},
			"demon": {"lueur": Y_AMBRE, "tenue": "cuisinier"},
			"humeur_base": 0.8, "traits": {"bavard": 0.85, "humour": 0.7, "curiosite": 0.5, "susceptible": 0.2, "rancunier": 0.0},
			"aime": {"miel": 2.5, "baies": 1.5, "fraise_geante": 2.5, "chocolat_mineur": 2.0}, "deteste": {"sauce_volcan": -0.4},
			"boutique": {"vend": {"croissant": 4, "baguette": 3, "pain_miel": 6, "gateau_lune": 9, "biscuit_lunaire": 5, "chouquettes": 5}, "achete": {"miel": 4, "baies": 1, "pomme": 1}},
			"repliques": {
				"accueil": [
					L("Bonjour, bonjour ! Sens-moi ça : le pain de lune sort du four. Il est rond comme elle, et doré comme elle les bons soirs.", {"visites_max": 0}, "salut"),
					L("Ah, {surnom} ! J'ai gardé un croissant pour toi. Bon, je l'ai mangé. Mais j'en refais.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Le four ronronne, la pâte lève, les clients sourient. Une boulangère n'a pas besoin de plus.", {})],
				"lui": [L("Je me lève à quatre heures, avant les néons. La ville est noire, le four est rouge. C'est mon moment préféré.", {})],
				"ile": [L("Tout Lunegarde passe chez moi le matin. Même les gardes de nuit, avant d'aller dormir. Surtout eux.", {}, "rire")],
				"rumeur": [L("Lanterne, le veilleur, dit qu'il entend des pas dans le Donjon la nuit. Moi, je dis qu'il a faim. Je lui donne un croissant et il n'entend plus rien.", {}, "rire")],
				"boutique": [L("Croissants, baguettes, pain au miel, gâteau de lune, biscuits lunaires, chouquettes. Tu as {pieces} croquettes.", {}, "rire")],
				"interpelle": [L("Hé, toi ! Tu sens ça ? C'est chez moi. Viens !", {}, "salut")],
			}},
		{"id": "zip_lg", "corps": "nebula", "nom": "Zip", "titre": "couturière de « Cuirs & Néons »", "maison": "auto", "chauve": true,
			"agenda": [[9, 18, "devant_couture"], [18, 21, "terrasse_3"], [21, 9, "maison"]],
			"azur": {"yeux": Y_ROSE, "haut": E_NOIR, "haut2": [0.9, 0.2, 0.6], "taille": 1.0},
			"teinte": NOIR, "monstre": {"taille": 1.02, "large": 0.95},
			"loup": {"museau": 0.85, "oreilles": 1.1, "poil2": GRIS, "cyber": ["anneaux", "collier"], "neon": N_ROSE},
			"demon": {"lueur": Y_ROSE},
			"humeur_base": 0.6, "traits": {"bavard": 0.7, "humour": 0.6, "curiosite": 0.6, "susceptible": 0.6, "rancunier": 0.2},
			"aime": {"foulard_neo": 2.5, "toile_voile": 2.0, "perle": 2.0, "plume_perroquet": 2.0}, "deteste": {"vieille_botte": -0.6},
			"boutique": {"vend": {"foulard_neo": 12, "collier_griffes": 14, "chaussettes_vapeur": 9, "oreilles_renard": 15}, "achete": {"toile_voile": 4, "plume_corbeau": 2, "plume_perroquet": 3}},
			"repliques": {
				"accueil": [
					L("Cuirs & Néons, bonsoir. Tu as un style… « sans poil ». C'est audacieux. Je peux arranger ça.", {"visites_max": 0}, "rire"),
					L("{surnom} ! Tu portes encore ça ? On va devoir parler.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("J'ai cousu des fils de lumière dans une cape aujourd'hui. Quand on la porte, on brille dans le noir. Hurlevent en veut une. Je fais semblant de ne pas l'avoir entendu.", {})],
				"lui": [L("Je coupe le cuir comme ma grand-mère, et je le brode de fibres qui s'allument. Ma grand-mère disait : « La mode, c'est ce qui se voit de loin. » Maintenant, ça se voit de très loin.", {})],
				"ile": [L("Lunegarde, c'est la plus belle ville d'Ysmara la nuit. Le jour, elle a l'air d'une vieille ville. La nuit, elle a l'air d'un rêve.", {})],
				"rumeur": [L("Ollie a déchiré trois pantalons cette semaine sur la Rampe. Je lui ai proposé des genouillères. Il a dit que les vrais loups n'en portent pas. Les vrais loups portent des pantalons troués, alors.", {}, "rire")],
				"boutique": [L("Foulards, colliers de griffes, chaussettes à vapeur, oreilles de renard pour les jours où l'on veut changer. Tu as {pieces} croquettes.", {})],
				"interpelle": [L("Toi ! Tourne-toi. … Oui. Il faut qu'on parle de ta tenue.", {}, "rire")],
			}},
		{"id": "frange_lg", "corps": "volt", "nom": "Frange", "titre": "toiletteur du « Toiletteur »", "maison": "auto", "chauve": true,
			"agenda": [[9, 18, "devant_barbier"], [18, 20, "place_2"], [20, 9, "maison"]],
			"azur": {"yeux": Y_CYAN, "haut": [0.2, 0.4, 0.6], "haut2": E_LIN, "taille": 1.0},
			"teinte": ROUX, "monstre": {"taille": 1.0, "large": 1.0},
			"loup": {"museau": 0.95, "oreilles": 1.0, "poil2": CREME, "cyber": ["anneaux"], "neon": N_CYAN},
			"demon": {"lueur": Y_CYAN},
			"humeur_base": 0.7, "traits": {"bavard": 0.95, "humour": 0.7, "curiosite": 0.8, "susceptible": 0.3, "rancunier": 0.1},
			"aime": {"gel_crete": 2.5, "huile_cornes": 2.0, "perle_azur": 2.0}, "deteste": {"cuisse_grenouille": -0.4},
			"boutique": {"vend": {"gel_crete": 7, "huile_cornes": 9, "collier_griffes": 14}, "achete": {"coquillage": 2, "perle": 10}},
			"repliques": {
				"accueil": [
					L("Bienvenue au Toiletteur ! Brossage, coupe, poil lustré, reflets néon. Ah… tu n'as pas de poil. Bon. On peut quand même discuter.", {"visites_max": 0}, "rire"),
					L("{surnom} ! Assieds-toi, je te raconte tout ce que j'ai entendu cette semaine. C'est-à-dire tout.", {"visites_min": 1}),
				],
				"humeur": [L("Trois brushings, deux toilettages et une tresse de queue. Belle journée.", {})],
				"lui": [L("Un toiletteur, c'est le journal de la ville. Tout le monde parle quand on lui brosse les oreilles.", {}, "rire")],
				"ile": [L("Le mieux, à Lunegarde, c'est la nuit du Grand Hurlement. Tout le monde sur la place, la tête en l'air, et ahouuuu ! On en a des frissons jusqu'au bout de la queue.", {})],
				"rumeur": [
					L("Il paraît que Croc-d'Acier a peur des trottinettes. Il dit que non. Il traverse quand même la rue en courant.", {}, "rire"),
					L("La lune de l'Horloge n'a pas été volée. Elle a été prêtée. À qui ? Ça, c'est un secret de toiletteur.", {"sujet_min": ["rumeur", 1]}),
				],
				"boutique": [L("Gel à crête, huile pour cornes (pour les visiteurs), colliers de griffes. Tu as {pieces} croquettes.", {})],
				"interpelle": [L("Toi ! Tu as entendu la dernière ? Non ? Viens, viens.", {}, "salut")],
			}},
		{"id": "crocdacier_lg", "corps": "brutus", "nom": "Croc-d'Acier", "titre": "capitaine de la Garde de Lunegarde", "maison": "auto", "chauve": true,
			"agenda": [[6, 12, "donjon_garde_1"], [12, 13, "terrasse_2"], [13, 18, "donjon_garde_1"], [18, 22, "ascenseur"], [22, 6, "maison"]],
			"azur": {"yeux": Y_AMBRE, "haut": E_NUIT, "haut2": E_GRIS, "taille": 1.0},
			"teinte": GRIS, "monstre": {"taille": 1.18, "large": 1.15},
			"loup": {"museau": 1.15, "oreilles": 0.95, "poil2": GRIS_CLAIR, "cyber": ["visiere", "collier"], "neon": [1.0, 0.25, 0.25], "queue_long": 1.15},
			"demon": {"lueur": Y_AMBRE, "tenue": "garde", "objet": "baton"},
			"humeur_base": 0.3, "traits": {"bavard": 0.3, "humour": 0.2, "curiosite": 0.4, "susceptible": 0.6, "rancunier": 0.5},
			"aime": {"brochette_poisson": 2.5, "croc_cerbere": 2.5, "epee": 1.5}, "deteste": {"bonbon_nuage": -0.4},
			"repliques": {
				"accueil": [
					L("Halte. Un Sans-Poil. … Tu n'as pas l'air dangereux. Tu peux passer. Mais je t'ai à l'œil. J'ai de très bons yeux. Ils brillent.", {"visites_max": 0}),
					L("{surnom}. Rien à signaler ? Bien. Moi non plus. C'est le meilleur des rapports.", {"visites_min": 1}),
				],
				"humeur": [L("Les remparts tiennent, les portes sont gardées, le Donjon est fermé. Je suis… satisfait. Ne le répète pas.", {})],
				"lui": [L("Vingt ans de Garde. Je connais chaque pierre du chemin de ronde. Et chaque skateur qui l'emprunte en douce. Ollie, surtout.", {})],
				"ile": [
					L("Le Donjon du Croc est fermé, et il le restera tant que Hurlevent ne dira pas autrement. Ordre du Grand Loup.", {}),
					L("Si tu tombes de l'île, ne t'inquiète pas : la Garde a tendu des filets sous le bord. On te ramènera. Mouillé, peut-être. Mais entier.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Les trottinettes ? Je n'en ai pas peur. Je les respecte. De loin.", {})],
				"interpelle": [L("Toi. Viens ici. … Rien. Je voulais juste savoir si tu obéissais.", {})],
			}},
		{"id": "lanterne_lg", "corps": "aubin", "nom": "Lanterne", "titre": "veilleur de nuit", "maison": "auto", "chauve": true,
			"agenda": [[20, 23, "crieur"], [23, 3, ["place_5", "donjon_garde_2"]], [3, 6, "place_banc_7"], [6, 20, "maison"]],
			"azur": {"yeux": Y_OR, "haut": E_NUIT, "haut2": E_CUIR, "taille": 1.0},
			"teinte": NOIR, "monstre": {"taille": 1.06, "large": 1.0},
			"loup": {"museau": 1.0, "oreilles": 1.05, "poil2": GRIS, "neon": N_AMBRE},
			"demon": {"lueur": Y_OR, "objet": "lanterne"},
			"humeur_base": 0.5, "traits": {"bavard": 0.6, "humour": 0.5, "curiosite": 0.6, "susceptible": 0.3, "rancunier": 0.1},
			"aime": {"croissant": 2.5, "chocolat_chaud": 2.5, "tisane_lune": 2.0}, "deteste": {"soda_neon": -0.2},
			"repliques": {
				"accueil": [
					L("Bonsoir, voyageur. Je suis Lanterne, le veilleur. Quand tout le monde dort, moi je compte les étoiles. Il en manque une ce soir. Je cherche encore.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Encore debout ? La nuit est aux loups, mais elle est aussi un peu à toi.", {"visites_min": 1}),
				],
				"humeur": [L("La nuit est calme. Juste le bourdonnement des néons et, de temps en temps, un skate qui roule au loin.", {})],
				"lui": [L("Ma lanterne a une vraie flamme. Dans une ville de néons, c'est la seule. On me dit démodé. Je dis : c'est la seule qui ne grésille pas.", {})],
				"ile": [L("La nuit, tu vois le pylône de l'Ascenseur descendre dans le noir, ses lampes rouges comme un collier. Et tout en bas, la jungle qui brille. C'est beau, d'ici.", {})],
				"rumeur": [L("J'entends des pas dans le Donjon, certaines nuits. Miche dit que c'est la faim. Mais quand j'ai mangé, je les entends encore.", {})],
				"interpelle": [L("Psst, voyageur ! Ne reste pas au bord de l'île la nuit. Viens près de la lumière.", {})],
			}},
		{"id": "pelage_lg", "corps": "violette", "nom": "Pelage", "titre": "marchande du Marché de la Pleine Lune", "maison": "auto", "chauve": true,
			"agenda": [[7, 17, "etal_2"], [17, 20, "place_banc_6"], [20, 7, "maison"]],
			"azur": {"yeux": Y_AMBRE, "haut": E_VERT, "haut2": E_OR, "taille": 1.0},
			"teinte": BRUN, "monstre": {"taille": 1.0, "large": 1.04},
			"loup": {"museau": 0.9, "oreilles": 1.0, "poil2": SABLE, "neon": N_AMBRE},
			"demon": {"lueur": Y_AMBRE},
			"humeur_base": 0.65, "traits": {"bavard": 0.9, "humour": 0.6, "curiosite": 0.7, "susceptible": 0.3, "rancunier": 0.2},
			"aime": {"pomme": 1.5, "mandarine_lampes": 2.5, "fraise_geante": 2.0, "piece_or": 2.0}, "deteste": {"gelee_slime": -0.5},
			"boutique": {"vend": {"pomme": 2, "jus_pomme": 4, "fraise_geante": 6, "graines": 3, "miel": 6}, "achete": {"baies": 1, "champignon": 1, "noix_coco": 2, "coquillage": 2}},
			"repliques": {
				"accueil": [
					L("Approchez, approchez ! Pommes de la Lisière, fraises géantes, miel des ruches du rempart ! Tout pousse ici, même là-haut.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Ta pomme de la semaine ? Je te l'ai gardée. Celle-là, avec la tache en forme de lune.", {"visites_min": 1}),
				],
				"humeur": [L("Le marché est plein, les paniers aussi. Je suis aux anges. Aux loups, pardon.", {}, "rire")],
				"lui": [L("Ma famille vend des fruits sur ce marché depuis que l'île flotte. On dit même que la première pomme de Lunegarde venait de chez nous. On le dit surtout chez nous.", {}, "rire")],
				"ile": [L("Le Marché de la Pleine Lune s'appelle comme ça parce que les soirs de pleine lune, tout est à moitié prix. Les autres soirs aussi, mais on ne le dit pas.", {}, "rire")],
				"rumeur": [L("Il paraît que des voleurs de pommes rôdent sur la Lisière. Des voleurs à plumes. Des corbeaux, quoi.", {})],
				"boutique": [L("Pommes, jus de pomme, fraises géantes, graines, miel ! J'achète baies, champignons, noix de coco. Tu as {pieces} croquettes.", {}, "rire")],
				"interpelle": [L("Hé, Sans-Poil ! Une pomme ? Elle est toute fraîche, tombée de l'arbre ce matin. Enfin, ramassée.", {}, "salut")],
			}},
		{"id": "vibra_lg", "corps": "vesperine", "nom": "Vibra", "titre": "violoniste de la place", "maison": "auto", "chauve": true,
			"agenda": [[11, 14, "place_3"], [14, 17, "terrasse_1"], [17, 23, "place_3"], [23, 11, "maison"]],
			"azur": {"yeux": [0.7, 0.45, 1.0], "haut": E_VIOLET, "haut2": E_NOIR, "taille": 1.0},
			"teinte": GRIS_CLAIR, "monstre": {"taille": 1.0, "large": 0.94},
			"loup": {"museau": 0.85, "oreilles": 1.1, "poil2": BLANC, "cyber": ["anneaux", "visiere"], "neon": N_VIOLET, "queue_long": 1.15},
			"demon": {"lueur": [0.7, 0.45, 1.0], "objet": "violon"},
			"humeur_base": 0.7, "traits": {"bavard": 0.6, "humour": 0.6, "curiosite": 0.7, "susceptible": 0.4, "rancunier": 0.1},
			"aime": {"partition": 3.0, "coquillage_chanteur": 2.5, "the_vert": 1.5}, "deteste": {"sifflet_muet": -0.5},
			"repliques": {
				"accueil": [
					L("Chut… écoute. Mon violon a des cordes de nuit et un archet branché. Quand je joue, les néons de la place suivent la musique.", {"visites_max": 0}),
					L("{surnom} ! Tu veux un air ? J'en ai un qui parle d'un voyageur sans poil. Il finit bien. Presque.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("La place sonne bien ce soir. La pierre aime la musique.", {})],
				"lui": [L("Je jouais du violon dans les tavernes. Puis Boulon m'a fixé un petit cristal sur l'archet, et maintenant les lumières dansent. Les tavernes ne veulent plus me laisser partir.", {})],
				"ile": [L("Quand on sonne le Cor de la Lune, à l'Horloge, tout Lunegarde hurle en même temps. Moi, je joue la note juste en dessous. Ça fait frissonner les pierres.", {})],
				"rumeur": [L("On dit que la lune de l'Horloge chante, les nuits sans vent. Je l'ai entendue. Elle chante faux. Ne le dis pas à Tictac.", {}, "rire")],
				"interpelle": [L("Toi, là ! Tu as l'air d'avoir besoin d'une chanson.", {}, "salut")],
			}},
		{"id": "manivelle_lg", "corps": "cogne", "nom": "Manivelle", "titre": "liftier de l'Ascenseur à chaînes", "maison": "auto", "chauve": true,
			"agenda": [[6, 22, "ascenseur"], [22, 6, "maison"]],
			"azur": {"yeux": Y_AMBRE, "haut": [0.5, 0.35, 0.15], "haut2": E_GRIS, "taille": 1.0},
			"teinte": SABLE, "monstre": {"taille": 1.1, "large": 1.14},
			"loup": {"museau": 1.0, "oreilles": 0.85, "poil2": CREME, "cyber": ["bras"], "neon": N_AMBRE},
			"demon": {"lueur": Y_AMBRE, "tenue": "garde"},
			"humeur_base": 0.6, "traits": {"bavard": 0.8, "humour": 0.7, "curiosite": 0.5, "susceptible": 0.2, "rancunier": 0.1},
			"aime": {"boulon": 2.0, "chocolat_chaud": 2.0, "graines": 1.0}, "deteste": {"parapluie_ascenseur": -0.3},
			"repliques": {
				"accueil": [
					L("Bienvenue à Lunegarde ! Tu es monté avec l'Ascenseur à chaînes ? Trois cents mètres de chaîne, et je graisse chaque maillon à la patte. Pour redescendre, monte dans la cabine, sur le quai.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Alors, ce vertige ? Il passe avec l'habitude. Moi, ça fait trente ans, et il passe toujours.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("La chaîne chante, la cabine glisse. Pas un grincement aujourd'hui. Je suis fier.", {})],
				"lui": [L("Mon bras de métal tient la manivelle de secours. Si l'Ascenseur tombe en panne, c'est moi qui tourne. Trois cents mètres à la main. C'est arrivé une fois. Une seule.", {})],
				"ile": [L("Du quai, par temps clair, on voit la jungle lumineuse à l'est et le désert de cristal au sud. Et tout en bas, ceux qui attendent la cabine, tout petits.", {})],
				"rumeur": [L("Quelqu'un est descendu un jour en tenant la chaîne, sans la cabine. Je ne te dis pas qui. Il a très mal aux pattes depuis. C'était Ollie.", {}, "rire")],
				"interpelle": [L("Hé ! Tu montes, tu descends ? La cabine est là, sur le quai.", {}, "salut")],
			}},
		{"id": "meregrise_lg", "corps": "petronille", "nom": "Mère-Grise", "titre": "doyenne de la Meute", "maison": "auto", "chauve": true,
			"agenda": [[9, 12, "lisiere_banc_4"], [12, 15, "place_banc_4"], [15, 19, "lisiere_banc_3"], [19, 9, "maison"]],
			"azur": {"yeux": Y_OR, "haut": E_VIOLET, "haut2": E_LIN, "taille": 1.0},
			"teinte": BLANC, "monstre": {"taille": 0.95, "large": 1.02},
			"loup": {"museau": 0.95, "oreilles": 0.9, "poil2": ARGENT, "neon": N_VIOLET},
			"demon": {"lueur": Y_OR, "objet": "baton"},
			"humeur_base": 0.6, "traits": {"bavard": 0.9, "humour": 0.6, "curiosite": 0.5, "susceptible": 0.3, "rancunier": 0.2},
			"aime": {"tisane_lune": 2.5, "the_menthe": 2.0, "gateau_lune": 2.0, "pastilles_miel": 2.0}, "deteste": {"soda_neon": -0.4},
			"repliques": {
				"accueil": [
					L("Assieds-toi, petit. Je suis Mère-Grise. J'ai vu cette île sans un seul néon. Si, si. Tout était noir, la nuit. On voyait les étoiles jusqu'au fond.", {"visites_max": 0}),
					L("Te revoilà, {surnom}. Viens, j'ai une histoire. J'en ai toujours une.", {"visites_min": 1}),
				],
				"humeur": [L("Mes vieux os aiment le soleil de l'après-midi. Et les jeunes qui écoutent mes histoires. Les deux sont rares.", {})],
				"lui": [L("Quand j'étais louvette, on montait sur l'île par une échelle de corde. Trois cents mètres ! L'Ascenseur, c'est pour les paresseux. Je le prends tous les jours.", {}, "rire")],
				"ile": [
					L("Le Croc-de-Lune flotte parce qu'il est amoureux de la lune. C'est ce que disait ma grand-mère. Il monte un peu chaque pleine lune. D'un cheveu. D'un poil, pardon.", {}),
					L("Au fond du Donjon, il y a la Pierre-Lune, la première pierre de la ville. Personne ne l'a vue depuis cent ans. Moi si. J'avais six ans. Elle brillait.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Les jeunes croient que les néons ont toujours été là. Ils ont été installés par mon cousin, avec une échelle et beaucoup de jurons.", {}, "rire")],
				"interpelle": [L("Toi, petit ! Viens t'asseoir près de la vieille. Elle ne mord plus.", {}, "salut")],
			}},
	]


## Les voisins : les familles des autres maisons de la ville (une maison, un loup : on entre partout, et
## chacun est chez lui la nuit). Moins bavards que les dix-sept du dessus, mais chacun a son poil, ses
## yeux, ses prothèses, ses sorties et trois choses à dire.
## [id, nom, titre, corps, teinte, poil2, yeux, neon, cyber, étoffe, sortie du matin, sortie du soir, accueil, lui, rumeur]
const VOISINS := [
	["cardabelle_lg", "Cardabelle", "tisserande de tapis", "myrtille", BRUN, CREME, Y_AMBRE, N_ROSE, [], E_ROUGE, "marche_client_1", "place_banc_5",
		"Bonjour, Sans-Poil. Tu as vu mes tapis aux fenêtres ? Des lunes, rien que des lunes. Je n'ai jamais su tisser autre chose.",
		"Je tisse le jour et je dors la nuit. Une louve à l'envers, disent les voisins.",
		"Le tapis du Donjon a un trou. C'est Hurlevent. Il dit que c'est la Garde. C'est Hurlevent."],
	["roquet_lg", "Roquet", "coursier sur trottinette", "galet", GRIS, BLANC, Y_CYAN, N_CYAN, ["visiere"], E_NUIT, "livraisons", "place_2",
		"Bip bip ! Pardon, l'habitude. Je livre tout, partout, en trottinette. Toi, je te livre un bonjour. Et si tu veux m'aider, mon comptoir est sur la place : Livraisons Éclair !",
		"Mon record : de la porte est à la porte ouest en cinquante secondes. Par les remparts. Ne le dis pas à Croc-d'Acier.",
		"La trottinette numéro trois freine mal. Je le sais. Je ne l'ai dit à personne. Sauf à toi."],
	["perce_neige_lg", "Perce-Neige", "louve des remparts", "ombeline", BLANC, GRIS_CLAIR, Y_VERT, N_VERT, [], E_LIN, "lisiere_banc_5", "place_banc_6",
		"Tu sens la terre d'en bas. Bienvenue là-haut. Ici on sent le vent et la friture de la taverne.",
		"Je compte les nuages, du rempart sud. Il en passe trois cent douze par jour. En moyenne.",
		"Mère-Grise dit qu'elle a vu la Pierre-Lune. Elle dit aussi qu'elle a dansé avec la lune. Fais ton tri."],
	["bourrache_lg", "Bourrache", "retraité de la Garde", "bourru", GRIS, GRIS_CLAIR, Y_AMBRE, N_AMBRE, ["bras"], E_GRIS, "donjon_garde_1", "terrasse_3",
		"Halte ! … Non, je plaisante, je ne suis plus de garde. Mais les réflexes, Sans-Poil, les réflexes.",
		"Ce bras de métal, c'est une chute du rempart, il y a vingt ans. Il serre mieux que l'ancien. Il grince l'hiver.",
		"Les filets sous l'île, c'est moi qui les ai posés. Tous. Personne ne m'a jamais dit merci. Toi, peut-être ?"],
	["noisette_lg", "Noisette", "jardinière des toits", "rosa", ROUX, CREME, Y_VERT, N_VERT, [], E_VERT, "place_3", "lisiere_banc_6",
		"Tu marches sur mes plates-bandes ! … Non, rien, c'est une façon de parler, elles sont sur les toits.",
		"Je fais pousser des tomates entre les paraboles. Le signal passe mieux, et les tomates aussi.",
		"Les jardinières aux fenêtres, c'est moi. Celles avec des néons dedans, c'est Zip. On ne se parle plus."],
	["fumeron_lg", "Fumeron", "ramoneur", "edmond", NOIR, GRIS, Y_OR, N_AMBRE, ["anneaux"], E_NOIR, "terrasse_4", "place_banc_7",
		"Ne m'approche pas trop, j'ai de la suie jusqu'aux oreilles. Littéralement : regarde mes oreilles.",
		"Je ramone les cheminées et je dépoussière les climatiseurs. Les deux me font tousser pareil.",
		"Dans la cheminée de la tour ronde, il y a un nid. Un nid de quoi, je ne sais pas. Ça grogne."],
	["bergamote_lg", "Bergamote", "conteuse pour louveteaux", "prudence", SABLE, BLANC, Y_ROSE, N_ROSE, [], E_VIOLET, "place_banc_8", "place_4",
		"Il était une fois un Sans-Poil qui monta jusqu'à Lunegarde… Oh, c'est toi ! L'histoire commence bien.",
		"Je raconte des histoires aux louveteaux, sous l'Horloge. Les loups-garous, chez nous, ce sont des humains qui se changent en loups la nuit. Ça leur fait très peur.",
		"Vibra joue faux le mardi. Elle dit que c'est exprès. Personne ne sait pourquoi le mardi."],
	["octane_lg", "Octane", "mécano de trottinettes", "octave", GRIS, NOIR, Y_CYAN, N_CYAN, ["visiere", "bras"], E_NUIT, "devant_location", "rampe_2",
		"Tu as les pattes fines pour un pilote. Tiens-toi bien sur le guidon et ne freine jamais dans un virage.",
		"Je règle les roues des trottinettes d'Ollie. Lui casse, moi je répare. On s'entend bien.",
		"Il existe une figure qu'on appelle « le Hurlement » : trois tours en l'air et on hurle à l'atterrissage. Essaie."],
	["clochette_lg", "Clochette", "sonneuse de l'Horloge", "celeste", GRIS_CLAIR, BLANC, Y_OR, N_VIOLET, ["anneaux"], E_OR, "place_5", "place_banc_1",
		"Ding ! Ah, ça me reste. Je sonne les heures depuis si longtemps que je dis « ding » au lieu de bonjour.",
		"La cloche de l'Horloge-Lune sonne toutes les heures. C'est moi qui la remonte, à la clé, chaque matin.",
		"Une nuit, l'Horloge a sonné treize coups. Tictac jure que non. J'ai compté."],
	["tancrede_lg", "Tancrède", "ancien champion de skate", "tancrede", BRUN, ROUX, Y_AMBRE, N_AMBRE, ["collier"], E_CUIR, "rampe_3", "terrasse_1",
		"Tu fais du skate ? Tu as la tête de quelqu'un qui va tomber. C'est bien : on apprend en tombant.",
		"J'ai gagné la Course de la Rampe sept années de suite. Puis Ollie est né. Je ne lui en veux pas. Un peu.",
		"Sur la Rampe, si tu sautes du rebord en tournant deux fois, toute la ville hurle. C'est la règle."],
	["aubepine_lg", "Aubépine", "fleuriste", "rosalie", ROUX, BLANC, Y_ROSE, N_ROSE, [], E_LIN, "marche_client_3", "lisiere_banc_1",
		"Une fleur pour toi, Sans-Poil ? Elles sentent bon pour toi. Pour moi, elles sentent… beaucoup trop.",
		"Je vends des fleurs à un peuple qui a l'odorat cent fois plus fin que toi. Je vends surtout des fleurs sans odeur.",
		"Croc-d'Acier achète un bouquet chaque vendredi. Pour qui ? Personne ne le sait. Moi, j'ai mon idée."],
	["anatole_lg", "Anatole", "cartographe des nuages", "anatole", GRIS, CREME, Y_CYAN, N_CYAN, ["visiere"], E_NUIT, "lisiere_banc_3", "place_6",
		"Ne bouge pas ! … Voilà, le nuage est passé. Je le dessinais. Bonjour.",
		"Je dessine les nuages qui passent sous l'île. J'en ai deux mille. Aucun n'est revenu.",
		"Par la longue-vue de la gare, on voit le vaisseau d'Ysmara. Et parfois, quelqu'un qui fait de grands gestes dessus."],
	["berthe_lg", "Berthe", "lavandière", "berthe", SABLE, CREME, Y_AMBRE, N_VERT, [], E_LIN, "marche_client_5", "place_banc_2",
		"Les pattes sur le paillasson ! Ah, on est dehors. Pardon, l'habitude.",
		"Je lave les capes de la Garde. Dix-huit capes, quarante poils par cape et par jour. J'ai compté une fois.",
		"Les draps de Hurlevent ont des petits loups brodés dessus. Tu ne tiens pas ça de moi."],
	["sergent_lg", "Ferraille", "veilleur du rempart est", "sergent", NOIR, GRIS, Y_OR, N_AMBRE, ["bras", "collier"], E_GRIS, "donjon_garde_2", "place_banc_3",
		"Circule, Sans-Poil. … Ou reste, c'est pareil, il ne se passe jamais rien sur le rempart est.",
		"Je surveille le rempart est. Il est très bien surveillé. Il n'a jamais bougé.",
		"Un jour, une chèvre volante est passée au-dessus de l'île. J'ai fait mon rapport. On ne m'a pas cru."],
	["clovis_lg", "Clovis", "apprenti de la forge", "clovis", ROUX, NOIR, Y_AMBRE, N_AMBRE, ["anneaux"], E_CUIR, "devant_forge", "rampe_4",
		"Salut ! Tu as vu mes anneaux aux oreilles ? Je les ai forgés moi-même. Ils clignotent. Pas exprès.",
		"J'apprends la forge chez Tison. Il dit que je tape trop fort. Je dis qu'il tape trop doucement.",
		"Tison chante en forgeant. Mal. Très mal. Mais il ne faut surtout pas le lui dire."],
	["fanny_lg", "Fanchon", "joueuse d'arcade", "fanny", GRIS_CLAIR, ARGENT, Y_ROSE, N_ROSE, ["visiere"], E_VIOLET, "place_1", "terrasse_2",
		"Tu as joué à « Loup-Garou Rush » ? Mon score est en haut. Tout en haut. Essaie de le battre, pour voir.",
		"Je joue à l'arcade de la place depuis l'ouverture. Je connais chaque pixel. Certains par leur prénom.",
		"Il y a un niveau secret dans « Loup-Garou Rush ». Il faut hurler devant l'écran. Personne n'ose."],
	["aristide_lg", "Aristide", "philosophe du banc", "aristide", BLANC, GRIS, Y_OR, N_VIOLET, [], E_ROUGE, "place_banc_4", "lisiere_banc_4",
		"Pourquoi la lune ? Pourquoi le néon ? Pourquoi toi, ici, maintenant ? … Bonjour, sinon.",
		"Je réfléchis sur ce banc depuis quarante ans. J'ai presque trouvé. Presque.",
		"Si l'île flotte parce qu'elle aime la lune, que se passera-t-il le jour où elle aimera quelqu'un d'autre ?"],
	["prunelle_lg", "Prunelle", "colleuse d'affiches", "ambroise", BRUN, SABLE, Y_VERT, N_VIOLET, ["anneaux"], E_VERT, "crieur", "marche_client_2",
		"Tu as vu les affiches de la Course de la Rampe ? C'est moi. Les graffitis à côté, ce n'est pas moi. Officiellement.",
		"Je colle les affiches sur les murs. La pluie les décolle. Je les recolle. C'est un travail sans fin. J'adore.",
		"Les écrans des façades, la nuit, montrent parfois un message caché. Un seul mot. Je ne sais pas qui l'écrit."],
	["galopin_lg", "Galopin", "facteur des toits", "bricole", ROUX, BLANC, Y_CYAN, N_CYAN, ["visiere"], E_NUIT, "place_banc_5", "rampe_1",
		"Courrier ! … Non, rien pour toi. Personne n'écrit aux Sans-Poil. Ce n'est pas méchant, c'est l'adresse.",
		"Je distribue le courrier par les câbles tendus entre les toits. Avec une poulie. Et beaucoup de courage.",
		"Les câbles entre les toits chantent quand il y a du vent. Mère-Grise dit que ce sont les ancêtres. C'est le vent."],
	["clotaire_lg", "Clotaire", "marchand de lanternes à la retraite", "clotaire", GRIS, CREME, Y_AMBRE, N_AMBRE, [], E_OR, "lisiere_banc_6", "place_banc_8",
		"Approche, approche. Tu vois cette lanterne, là-bas ? Je l'ai vendue en l'an dix. Elle marche encore.",
		"J'ai vendu des lanternes toute ma vie. Puis les néons sont arrivés. Je ne leur en veux pas. Ils ont du charme. Un peu.",
		"Chaque lanterne du Sentier de la Lisière a un nom. Celle près de la gare s'appelle Bertrand."],
	["myrtille_lg", "Myrtille", "louve des tuyaux", "fernand", NOIR, GRIS_CLAIR, Y_VERT, N_VERT, ["bras", "visiere"], E_GRIS, "terrasse_3", "place_2",
		"Tu entends ce sifflement ? C'est un tuyau qui fuit, rue est. Je le sens d'ici. Bonjour, au fait.",
		"Je répare les tuyaux et les climatiseurs sur les façades. Tous les tuyaux de la ville, je les connais par leur bruit.",
		"Il y a un tuyau sur la tour ronde qui ne va nulle part. Je l'ai suivi. Il ne va vraiment nulle part."],
]


static func _voisins() -> Array:
	var out: Array = []
	var k: int = 0
	for v in VOISINS:
		var cyber: Array = v[8]
		out.append({"id": v[0], "corps": v[3], "nom": v[1], "titre": v[2], "maison": "auto", "chauve": true,
			"agenda": [[8 + k % 3, 12, v[10]], [12, 14, "maison"], [14, 18 + k % 4, v[11]], [18 + k % 4, 8 + k % 3, "maison"]],
			"azur": {"yeux": v[6], "haut": v[9], "haut2": E_LIN if k % 2 == 0 else E_GRIS, "taille": 1.0},
			"teinte": v[4], "monstre": {"taille": 1.0 + 0.03 * (k % 5) - 0.04, "large": 1.0 + 0.04 * (k % 4)},
			"loup": {"museau": 0.9 + 0.05 * (k % 4), "oreilles": 0.85 + 0.07 * (k % 5), "poil2": v[5], "cyber": cyber, "neon": v[7],
				"queue_long": 0.9 + 0.1 * (k % 3)},
			"demon": {"lueur": v[6]},
			"humeur_base": 0.45 + 0.05 * (k % 4), "traits": {"bavard": 0.4 + 0.1 * (k % 5), "humour": 0.5, "curiosite": 0.5, "susceptible": 0.3, "rancunier": 0.2},
			"aime": {"gateau_lune": 2.0, "chocolat_chaud": 1.5}, "deteste": {"vieille_botte": -0.5},
			"repliques": {
				"accueil": [L(v[12], {"visites_max": 0}, "salut"), L("Re-bonjour, {surnom}. " + v[13], {"visites_min": 1})],
				"lui": [L(v[13], {})],
				"rumeur": [L(v[14], {}, "rire")],
				"ile": [L("Lunegarde ? C'est petit, tout le monde se connaît. Et tout le monde se renifle. C'est pareil.", {})],
			}})
		k += 1
	return out
