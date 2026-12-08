extends RefCounted
## V223 : les Nyctals de Mycélia, la cité-champignon de la jungle lumineuse d'Ysmara. Un peuple de la nuit :
## la peau sombre (indigo, prune, bleu-vert), semée de taches qui luisent, pas d'antennes ; ils parlent par
## images de lumière, de spores et de racines, appellent les visiteurs « Marche-au-Soleil » et veillent sur
## l'Arbre-Mère, dont les lanternes sont des fruits. Chaque soir (21 h – 1 h), la Veillée sous l'arbre.
##  - Sorgho, le gardien de l'Arbre-Mère ; Lueur, l'aubergiste de « La Spore qui chante » ; Ombelle, la
##    marchande de spores, et Luciole, la tailleuse de cristaux (le marché) ; Phosphore, le lanternier (la
##    quête des cinq lanternes éteintes) ; Mousse, la jardinière des spores ; Nacre, la guetteuse du totem ;
##    Tamis, le conteur du bassin ; Braisette, une enfant curieuse.
## Même cerveau et même vie réglée par l'heure que les autres habitants. Leur corps (V224) : chacun emprunte
## celui d'un Lumen d'Astralys (clé « corps »), retouché (« look64 », fabriqué par complete()) : la peau
## sombre de la fiche (« teinte »), pas d'antennes, pieds nus, les étoffes de la fiche ; par-dessus, les
## lueurs et les objets des Lumens (fiche « lumen »). Les lieux : planete_v222/mycelia.gd.

const Azur = preload("res://scripts/pnj/azur_habitants_v56.gd")

const COMMON := {
	"au_revoir": [
		{"t": "Que tes pas trouvent toujours une lueur, {surnom}.", "si": {}, "geste": "salut"},
		{"t": "Reviens à la Veillée : sous l'Arbre-Mère, il y a toujours une place pour une ombre de plus.", "si": {"soir": true}, "geste": "salut"},
	],
	"frappe": [{"t": "Aïe ! Chez nous, on ne secoue que les champignons mûrs. Et je ne suis pas mûr !", "si": {}, "geste": "colere", "humeur": -0.4}],
	"cadeau_neutre": [{"t": "Un présent du monde d'en face ? Je le poserai sur une racine : elle décidera ce que c'est.", "si": {}}],
	"cadeau_aime": [{"t": "Oh ! {dernier_cadeau} ! Mes taches s'allument toutes seules, regarde !", "si": {}, "geste": "rire"}],
	"cadeau_deteste": [{"t": "Ah… C'est très… ensoleillé. Merci quand même, {surnom}.", "si": {}, "humeur": -0.1}],
	"cadeau_refus": [{"t": "Une lame ? Non. Ici, ce qui coupe sert à tailler les lanternes, rien d'autre.", "si": {}}],
	"souvenir": [{"t": "Si je me souviens de toi ? Les racines retiennent tout, {surnom}. Et nous, nous écoutons les racines.", "si": {}}],
	"quete_inconnue": [{"t": "Je ne t'ai rien demandé, Marche-au-Soleil. Demande à Phosphore : il a toujours une lanterne en peine.", "si": {}}],
	"blague": [
		{"t": "Pourquoi les Nyctals ne perdent jamais leurs clés ? Parce qu'elles brillent ! … Sauf celles de Tamis. Lui, il les raconte au lieu de les chercher.", "si": {}, "geste": "rire"},
		{"t": "Que dit un champignon à un autre champignon ? « Tu as un beau chapeau. » C'est tout. Les champignons ne sont pas bavards.", "si": {}, "geste": "rire"},
	],
	"boutique": [{"t": "Choisis à ton aise. Tu as {pieces} de ces petits ronds de métal ; ici, ils font de très jolis poids pour les balances.", "si": {}}],
	"boutique_fermee": [{"t": "Pas maintenant, {surnom}. Mes taches sont encore toutes ternes. Reviens quand elles auront repris.", "si": {}, "geste": "colere"}],
	"achat": [{"t": "Voilà : {objet}, pour {prix} ronds de métal. Que cela t'éclaire.", "si": {}, "geste": "salut"}],
	"achat_pauvre": [{"t": "Il en faut {prix}, et tu en as {pieces}. Reviens quand ta bourse aura poussé.", "si": {}}],
	"achat_deja": [{"t": "Tu en as déjà un. Une lueur suffit pour voir ; deux, c'est pour se vanter.", "si": {}}],
	"achat_plein": [{"t": "Ton sac déborde comme un chapeau après la pluie, {surnom}. Fais de la place.", "si": {}, "geste": "rire"}],
	"vente": [{"t": "Pour cela, je te donne {prix} ronds de métal.", "si": {}}],
	"vente_lot": [{"t": "Tout cela ? Quelle récolte ! {prix} ronds de métal, et mon sourire avec.", "si": {}, "geste": "rire"}],
	"marchande_oui": [{"t": "Tu marchandes comme une racine cherche l'eau : doucement, mais sûrement. Allez, un peu moins.", "si": {}, "geste": "rire"}],
	"marchande_non": [{"t": "Non. Ce prix-là a poussé tout seul, je n'y touche pas.", "si": {}}],
	"marchande_deja": [{"t": "Nous avons déjà pesé ce prix aujourd'hui, petite ombre maligne.", "si": {}}],
}

const BASE := {
	"prefixes": {
		"joie": ["Par l'Arbre-Mère !", "Quelle belle lueur !", "Hi hi !", "Comme ça luit !"],
		"neutre": ["Hmm.", "Voyons…", "Bien.", "Ah."],
		"triste": ["Oh…", "Mes taches s'éteignent…", "Hélas.", "Quelle ombre…"],
		"colere": ["Par la moisissure !", "Ça suffit !", "Tss.", "Pff."],
	},
	"tics": ["Que la nuit te soit douce.", "Comme disent les racines.", "C'est très ensoleillé.", "Mes taches frémissent."],
	"humeur_mots": [[0.6, "tout illuminé"], [0.25, "luisant"], [-0.25, "un peu terne"], [-0.6, "tout éteint"], [-2.0, "noir de colère"]],
	"surnoms": [[0, "Marche-au-Soleil"], [25, "petite ombre"], [50, "ami des lueurs"], [75, "presque-Nyctal"], [95, "enfant de l'Arbre-Mère"]],
}

## La peau des Nyctals (sombre) et leurs étoffes.
const INDIGO := [0.3, 0.24, 0.52]
const PRUNE := [0.44, 0.24, 0.46]
const BLEU_VERT := [0.2, 0.4, 0.46]
const NUIT := [0.22, 0.22, 0.4]
const Y_CYAN := [0.3, 0.95, 0.9]
const Y_AMBRE := [0.95, 0.7, 0.25]
const Y_MAUVE := [0.8, 0.5, 1.0]
const E_MOUSSE := [0.18, 0.4, 0.34]
const E_VIOLET := [0.4, 0.2, 0.5]
const E_OCRE := [0.62, 0.42, 0.2]
const E_NUIT := [0.14, 0.14, 0.3]
const E_ROSE := [0.7, 0.35, 0.55]

## Les lieux de la ville que les agendas peuvent nommer (mycelia.gd), plus « maison ».
const SPOTS := ["place_banc_1", "place_banc_2", "place_banc_3", "bassin_1", "bassin_2", "veillee_1", "veillee_2", "veillee_3",
	"veillee_4", "auberge_comptoir", "auberge_table_1", "auberge_table_1b", "auberge_table_2", "auberge_table_3", "marche_etal_1",
	"marche_etal_2", "marche_etal_3", "marche_client_1", "marche_client_2", "marche_client_3", "atelier", "jardin_1", "jardin_2",
	"entree", "entree_2", "rue_spot_0", "rue_spot_1", "rue_spot_2", "rue_spot_3", "rue_spot_4", "rue_spot_5", "rue_spot_6",
	"rue_spot_7", "rue_spot_8"]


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
	out["groupe"] = "mycelia"
	# (V224) leur corps : celui d'un Lumen d'Astralys (clé « corps »), à la peau sombre des Nyctals, sans
	# antennes ni chaussures, aux étoffes de la fiche
	if out.has("corps") and not out.has("look64"):
		var t: Array = out.get("teinte", INDIGO)
		var az: Dictionary = out.get("azur", {})
		var y: Array = az.get("yeux", Y_CYAN)
		out["look64"] = {"peau": t, "poils": [t[0] * 0.5, t[1] * 0.5, t[2] * 0.5], "sourcils": [t[0] * 0.45, t[1] * 0.45, t[2] * 0.5],
			"levres": [t[0] * 0.75 + 0.08, t[1] * 0.6, t[2] * 0.8], "levres_force": 0.5, "rose": 0.0, "iris": y, "fard_force": 0.0,
			"cils": [0.08, 0.06, 0.12], "sans": ["ch_lumen_antennes", "chaussures", "bottes_hautes"],
			"habits": az.get("haut", E_NUIT), "habits2": y}
	return out


static func all_profiles() -> Array:
	var out: Array = []
	for d in _all():
		out.append(complete(d))
	return out


static func _all() -> Array:
	return [
		{"id": "sorgho", "corps": "quasar", "nom": "Sorgho", "titre": "gardien de l'Arbre-Mère", "maison": "porte_sorgho", "village": "mycelia",
			"agenda": [[7, 12, ["place_banc_1", "veillee_1"]], [12, 14, "auberge_table_1"], [14, 21, ["place_banc_2", "bassin_2", "place_banc_1"]], [21, 1, "veillee_1"], [1, 7, "maison"]],
			"azur": {"cheveux": E_NUIT, "coiffure": "chauve", "yeux": Y_AMBRE, "haut": E_VIOLET, "taille": 1.04, "carrure": 1.0},
			"lumen": {"peau": "lavande", "tenue": "toge", "crete": "cristal", "antennes": false, "bijou": "collier", "objet": "baton_lumiere"}, "teinte": INDIGO,
			"humeur_base": 0.6, "traits": {"bavard": 0.6, "humour": 0.5, "curiosite": 0.7, "susceptible": 0.2, "rancunier": 0.1},
			"aime": {"graine_or": 3.0, "eau_source": 2.0, "fleur_lune": 2.0, "miel": 1.5}, "deteste": {"hache": -2.0, "buche": -1.5},
			"repliques": {
				"accueil": [
					L("Un Marche-au-Soleil, à Mycélia ! Approche sans crainte. Je suis Sorgho, je veille sur l'Arbre-Mère. Il a vu naître chaque maison de cette ville : chez nous, on ne bâtit pas, on plante, et on attend.", {"visites_max": 0}, "salut"),
					L("{surnom}, te revoilà. L'Arbre-Mère a frémi quand tu as passé le totem. Il reconnaît les pas.", {"visites_min": 1}),
				],
				"humeur": [L("Paisible. Les lanternes de l'arbre sont pleines : c'est signe que la ville dort bien et rêve juste.", {})],
				"lui": [
					L("Je garde l'arbre depuis trois cents récoltes. Mon maître le gardait avant moi, et l'arbre nous gardait tous les deux.", {}),
					L("Garder un arbre, c'est surtout se taire à côté de lui. Les plus beaux discours, je les ai entendus sans qu'il dise un mot.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Les Lumens habitent les deux mondes ; nous, nous n'avons que celui-ci, et il nous suffit. Ysmara a quatre visages : la glace, le vide, le cristal, et notre jungle. Le nôtre est le seul qui sourit la nuit.", {}),
					L("Chaque lanterne de l'Arbre-Mère est un fruit. Quand un Nyctal naît, une lanterne s'allume. Je ne te dirai pas laquelle est la mienne : elle est un peu de travers.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [L("Entre deux racines de l'Arbre-Mère, du côté de l'île qui flotte, il y a une pierre ronde que personne ne balaie jamais. Un œil fermé est gravé dessus. Je ne la touche pas : on ne réveille pas ce qui dort sous l'arbre. Mais toi, tu n'es pas d'ici.", {"pas_trouve": "oeil_mycelia"}), L("Tu as réveillé la pierre aux racines ! L'arbre a frissonné toute la nuit. De bonheur, je crois. Je l'espère.", {"a_trouve": "oeil_mycelia"}), L("Phosphore dit que des lanternes s'éteignent dans la jungle. Il a raison de s'inquiéter : une lanterne qui s'éteint, c'est un chemin qui se perd.", {})],
				"interpelle": [L("Marche-au-Soleil ! Viens saluer l'arbre.", {"visites_max": 0}, "salut"), L("{surnom} ! L'arbre demandait de tes nouvelles.", {"visites_min": 1})],
			}},
		{"id": "lueur", "corps": "nebula", "nom": "Lueur", "titre": "aubergiste de « La Spore qui chante »", "maison": "porte_lueur", "village": "mycelia",
			"agenda": [[8, 22, "auberge_comptoir"], [22, 1, ["veillee_2", "auberge_comptoir"]], [1, 8, "maison"]],
			"azur": {"cheveux": E_ROSE, "coiffure": "chauve", "yeux": Y_CYAN, "haut": E_OCRE, "taille": 0.98, "carrure": 1.05},
			"lumen": {"peau": "rose_nacre", "tenue": "robe_longue", "crete": "filaments", "antennes": false, "bijou": "collier", "objet": "plateau"}, "teinte": PRUNE,
			"humeur_base": 0.75, "traits": {"bavard": 0.9, "humour": 0.8, "curiosite": 0.7, "susceptible": 0.3, "rancunier": 0.1},
			"aime": {"miel": 2.5, "champignon_lune": 2.0, "the_menthe": 2.0, "croissant": 2.5}, "deteste": {"vieille_botte": -1.5},
			"boutique": {"vend": {"tisane_lune": 6, "gateau_lune": 9, "hydromel": 12, "pain_miel": 7, "champignon_lune": 5}, "achete": {"miel": 4, "baies": 1, "champignon": 1, "pomme": 1, "noix_coco": 2}},
			"repliques": {
				"accueil": [
					L("Entre, entre ! Enfin… reste dehors : la salle est en train de pousser, elle ne sera mûre qu'à la prochaine pluie. Je suis Lueur, et voici « La Spore qui chante ». Assieds-toi sur une souche, je t'apporte une tisane.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Ta souche t'attend. Elle a gardé ta forme.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Débordée et ravie ! Depuis que le vaisseau des Lumens amène des Marche-au-Soleil, je vends du gâteau de lune avant même qu'il ait refroidi.", {}, "rire")],
				"lui": [
					L("Pourquoi « La Spore qui chante » ? Parce que le jour où j'ai planté l'auberge, une spore s'est posée sur le comptoir et s'est mise à siffler. Elle siffle encore, les soirs de pluie. Faux, mais de bon cœur.", {}, "rire"),
					L("Ma grand-mère tenait déjà une auberge, sous un champignon deux fois plus petit. On y entrait à genoux, on en sortait en chantant.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Si tu vas vers le nord, la jungle s'éclaircit et le froid te mord les taches : c'est la banquise. Emporte une tisane. Deux, même.", {}),
					L("Le bassin de la place ? On y verse la première tasse de chaque nouvelle récolte. Ce n'est pas du gaspillage : c'est de la politesse.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Tamis jure qu'il a vu un poisson de lumière grand comme une maison dans le lac de l'ouest. Tamis a aussi vu un champignon qui lui a parlé. C'était moi, derrière le champignon.", {}, "rire")],
				"interpelle": [L("Marche-au-Soleil ! Tu as l'air d'avoir soif !", {"visites_max": 0}, "salut"), L("{surnom} ! Une tisane ?", {"visites_min": 1})],
				"boutique": [L("Tisane de lune, gâteau de lune, hydromel de la jungle ! J'achète aussi le miel, les baies, les fruits de chez toi. Tu as {pieces} ronds de métal.", {}, "rire")],
			}},
		{"id": "ombelle", "corps": "aurore_lumen", "nom": "Ombelle", "titre": "marchande de spores", "maison": "porte_ombelle", "village": "mycelia",
			"agenda": [[8, 13, "marche_etal_1"], [13, 14, "auberge_table_2"], [14, 20, "marche_etal_1"], [20, 21, "bassin_1"], [21, 1, "veillee_3"], [1, 8, "maison"]],
			"azur": {"cheveux": E_MOUSSE, "coiffure": "chauve", "yeux": Y_MAUVE, "haut": E_MOUSSE, "taille": 1.0, "carrure": 0.9},
			"lumen": {"peau": "turquoise", "tenue": "tunique", "crete": "filaments", "antennes": false, "bijou": "collier", "objet": "aucun"}, "teinte": BLEU_VERT,
			"humeur_base": 0.65, "traits": {"bavard": 0.75, "humour": 0.6, "curiosite": 0.8, "susceptible": 0.35, "rancunier": 0.15},
			"aime": {"graine_or": 2.5, "fleur_lune": 2.0, "poussiere_fee": 2.0}, "deteste": {"caillou": -0.5},
			"boutique": {"vend": {"champignon_magique": 14, "champignon_lune": 5, "poussiere_fee": 16, "potion_seve": 18}, "achete": {"champignon": 2, "champignon_braise": 5, "fleur_lune": 6, "graine_or": 15, "baies": 1}},
			"repliques": {
				"accueil": [
					L("Bonjour, Marche-au-Soleil ! Ombelle, marchande de spores. Tout ce qui pousse ici a commencé dans un de mes sachets. Même l'auberge. Surtout l'auberge.", {"visites_max": 0}, "salut"),
					L("{surnom} ! J'ai mis de côté une spore pour toi. Je ne sais pas encore ce qu'elle deviendra. C'est le charme.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Bien ! Il a plu cette nuit : ce matin, mon étal avait grandi de deux doigts.", {}, "rire")],
				"lui": [
					L("Je reconnais une spore à l'odeur. Celle-ci sent la maison, celle-là le pont, celle-là… le tabouret. On a toujours besoin d'un tabouret.", {}),
					L("Un jour, j'ai vendu une spore de maison à un Lumen. Elle a poussé à l'envers, là-haut, sur leur île. Il y habite quand même. Il dit qu'on s'habitue.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("La jungle luit parce qu'elle se parle. Chaque lueur est un mot. La nuit, écoute avec les yeux : tu verras les arbres bavarder.", {}),
					L("Au sud, c'est le désert de cristal. Rien n'y pousse, mais tout y brille. Les Lumens adorent. Moi, un pays sans champignons, ça me fait de la peine.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Luciole taille ses cristaux la nuit pour que personne ne voie comment elle fait. Tout le monde le voit : elle brille comme un phare quand elle se concentre.", {}, "rire")],
				"interpelle": [L("Des spores, des spores fraîches !", {}, "salut")],
				"boutique": [L("Champignons des fées, champignons de lune, poussière, potion de sève ! J'achète ce qui pousse chez toi. Tu as {pieces} ronds de métal.", {})],
			}},
		{"id": "luciole", "corps": "comete", "nom": "Luciole", "titre": "tailleuse de cristaux", "maison": "porte_luciole", "village": "mycelia",
			"agenda": [[9, 13, "marche_etal_2"], [13, 14, "auberge_table_3"], [14, 19, "marche_etal_2"], [19, 21, ["bassin_1", "place_banc_3"]], [21, 1, "veillee_4"], [1, 9, "maison"]],
			"azur": {"cheveux": E_VIOLET, "coiffure": "chauve", "yeux": Y_CYAN, "haut": E_NUIT, "taille": 0.96, "carrure": 0.85},
			"lumen": {"peau": "bleu_pale", "tenue": "combinaison", "crete": "cristal", "antennes": false, "bijou": "diademe", "objet": "aucun"}, "teinte": NUIT,
			"humeur_base": 0.55, "traits": {"bavard": 0.5, "humour": 0.5, "curiosite": 0.85, "susceptible": 0.5, "rancunier": 0.2},
			"aime": {"rubis": 3.0, "perle": 2.5, "eclat_lune": 2.5, "obsidienne": 2.0}, "deteste": {"caillou": -1.0},
			"boutique": {"vend": {"eclat_cristal": 10, "cristal_astral": 28, "lanterne_fee": 22}, "achete": {"eclat_cristal": 4, "rubis": 30, "perle": 12, "obsidienne": 6, "fragment_meteorite": 7, "minerai_fer": 3}},
			"repliques": {
				"accueil": [
					L("Chut… Une seconde. … Voilà, la facette est faite. Bonjour. Luciole, tailleuse de cristaux. Ne touche pas celui-là : il n'a pas encore décidé de sa couleur.", {"visites_max": 0}),
					L("{surnom}. Regarde ce que j'ai fini cette nuit. Non, ne dis rien. Regarde seulement.", {"visites_min": 1}),
				],
				"humeur": [L("Concentrée. Un cristal, c'est comme une dispute : il faut trouver l'angle.", {})],
				"lui": [
					L("Les cristaux viennent du désert, au sud. Je vais les chercher à pied, de nuit, quand ils chantent. Le jour, ils se taisent et ils sont lourds.", {}),
					L("On dit que je brille quand je travaille. C'est faux. … C'est un peu vrai. C'est très agaçant.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("À l'est du cratère, il y a les récifs du vide : de grandes flèches de cristal bleu au-dessus de rien. Les plus beaux cristaux d'Ysmara. Je n'y vais pas. J'ai le vertige des taches.", {}),
					L("Si tu trouves des pierres dans ton monde, apporte-les-moi. Je n'ai jamais taillé une pierre qui ait vu le soleil d'ailleurs.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Ombelle raconte que tout le monde me voit travailler la nuit. Si c'était vrai, quelqu'un aurait bien copié ma taille en étoile. Personne ne l'a copiée. Donc.", {})],
				"interpelle": [L("Marche-au-Soleil. Tu aimes les pierres ?", {})],
				"boutique": [L("Éclats de cristal, cristaux astraux, lanternes de poche. J'achète les pierres : rubis, perles, obsidienne, fer du ciel. Tu as {pieces} ronds de métal.", {})],
			}},
		{"id": "phosphore", "corps": "volt", "nom": "Phosphore", "titre": "lanternier", "maison": "porte_phosphore", "village": "mycelia",
			"agenda": [[7, 12, "atelier"], [12, 13, "auberge_table_1b"], [13, 20, "atelier"], [20, 21, ["rue_spot_3", "rue_spot_5"]], [21, 1, "veillee_2"], [1, 7, "maison"]],
			"azur": {"cheveux": E_OCRE, "coiffure": "chauve", "yeux": Y_AMBRE, "haut": E_OCRE, "taille": 1.0, "carrure": 1.1},
			"lumen": {"peau": "or_pale", "tenue": "combinaison", "crete": "filaments", "antennes": false, "bijou": "aucun", "objet": "baton_lumiere"}, "teinte": PRUNE,
			"humeur_base": 0.5, "traits": {"bavard": 0.7, "humour": 0.55, "curiosite": 0.7, "susceptible": 0.4, "rancunier": 0.15},
			"aime": {"lanterne_fee": 2.5, "miel": 2.0, "eclat_cristal": 1.5, "poussiere_fee": 1.5}, "deteste": {"eau_source": -0.5},
			"repliques": {
				"accueil": [
					L("Ah ! Des yeux neufs ! J'en ai bien besoin. Phosphore, lanternier. J'allume, je règle, je console les lanternes de Mycélia. Et en ce moment, j'en ai cinq qui ne veulent plus rien savoir, là-bas, dans la jungle.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Alors, mes lanternes ? Elles t'ont fait bon accueil ?", {"visites_min": 1}),
					L("Les cinq lanternes brillent de nouveau, et les chemins avec elles. Tu as la main lumineuse, {surnom}. Je ne dis pas ça à tout le monde. Je ne l'avais jamais dit à personne.", {"a_trouve": "lanternes_mycelia"}, "rire"),
				],
				"humeur": [
					L("Soucieux. Cinq lanternes éteintes autour de la ville : cinq chemins dans le noir. Si tu passes près d'une, pose la main dessus. Elles aiment qu'on les réveille doucement.", {}),
				],
				"lui": [
					L("Une lanterne, ce n'est pas une lampe. Une lampe éclaire. Une lanterne tient compagnie. Toute la différence est là.", {}),
					L("J'ai appris le métier en ratant. Ma première lanterne éclairait vers le bas seulement. On l'a gardée : elle sert à chercher ce qu'on a fait tomber.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Mes cinq lanternes sont sur les sentiers autour de la ville, à deux cents pas d'ici, en rond. Tu les reconnaîtras : un pied de bois, un fruit gris au bout. Gris, c'est éteint.", {}),
					L("La nuit, n'aie pas peur de la jungle : tant que quelque chose luit, tu n'es pas perdu. C'est quand tout est noir qu'il faut rentrer.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("On dit que les lanternes s'éteignent parce qu'elles boudent. C'est ridicule. … Elles boudent un peu. Il a beaucoup plu.", {}, "rire")],
				"interpelle": [L("Hé ! Toi qui as de bonnes jambes ! J'ai un service à te demander !", {"visites_max": 0}, "salut"), L("{surnom} ! Des nouvelles de mes lanternes ?", {"visites_min": 1})],
			}},
		{"id": "mousse", "corps": "nova", "nom": "Mousse", "titre": "jardinière des spores", "maison": "porte_mousse", "village": "mycelia",
			"agenda": [[6, 12, ["jardin_1", "jardin_2"]], [12, 13, "auberge_table_2"], [13, 19, ["jardin_2", "jardin_1", "bassin_1"]], [19, 21, "place_banc_3"], [21, 1, "veillee_3"], [1, 6, "maison"]],
			"azur": {"cheveux": E_MOUSSE, "coiffure": "chauve", "yeux": Y_CYAN, "haut": E_MOUSSE, "taille": 0.94, "carrure": 0.95},
			"lumen": {"peau": "turquoise", "tenue": "tunique", "crete": "filaments", "antennes": false, "bijou": "aucun", "objet": "arrosoir"}, "teinte": BLEU_VERT,
			"humeur_base": 0.7, "traits": {"bavard": 0.65, "humour": 0.6, "curiosite": 0.6, "susceptible": 0.2, "rancunier": 0.05},
			"aime": {"eau_source": 2.5, "goutte_rosee": 2.5, "graine_or": 2.0, "fleur_lune": 2.0}, "deteste": {"pelle": -1.0},
			"repliques": {
				"accueil": [
					L("Attention où tu poses les pieds ! … Là, c'est bon. Bonjour ! Je suis Mousse. Ce carré de petits chapeaux, c'est la ville de demain : chacun deviendra une maison, un banc ou une bêtise.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Regarde, le troisième rang a pris une main de hauteur depuis ta dernière visite.", {"visites_min": 1}),
				],
				"humeur": [L("Contente. J'arrose avec l'eau du bassin : elle garde un peu de la lumière de l'arbre. Les petits la boivent comme du lait.", {})],
				"lui": [
					L("Je parle à mes spores. Ombelle dit que ça ne sert à rien. Les miennes poussent plus droit que les siennes. Je ne dis rien. Je le pense très fort.", {}, "rire"),
					L("Mon rêve ? Faire pousser un champignon assez grand pour toute la ville. On y vivrait tous, on se marcherait sur les pieds, ce serait merveilleux.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Les grands champignons bleus de la jungle sont nos cousins sauvages. On ne les habite pas : ils n'aiment pas ça. Mais on peut s'asseoir dessous quand il pleut. Ils font semblant de ne pas voir.", {}),
					L("L'eau ici n'est jamais profonde : la terre la boit trop vite. Tu peux traverser les lacs à pied. Ils chatouillent un peu, la nuit.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Braisette a planté une spore en cachette derrière l'auberge. Personne ne sait ce que c'était. Ça a déjà des yeux. Enfin, des taches. On espère que ce sont des taches.", {}, "rire")],
				"interpelle": [L("Ne marche pas sur les petits !", {"visites_max": 0}), L("{surnom} ! Viens voir comme ils ont grandi !", {"visites_min": 1}, "salut")],
			}},
		{"id": "nacre", "corps": "ionie", "nom": "Nacre", "titre": "guetteuse du totem", "maison": "porte_nacre", "village": "mycelia",
			"agenda": [[6, 13, "entree"], [13, 14, "auberge_table_3"], [14, 21, ["entree", "entree_2"]], [21, 1, ["entree_2", "veillee_4"]], [1, 6, "maison"]],
			"azur": {"cheveux": E_NUIT, "coiffure": "chauve", "yeux": Y_MAUVE, "haut": E_NUIT, "taille": 1.06, "carrure": 1.0},
			"lumen": {"peau": "argent", "tenue": "cape", "crete": "cristal", "antennes": false, "bijou": "aucun", "objet": "baton_lumiere"}, "teinte": NUIT,
			"humeur_base": 0.5, "traits": {"bavard": 0.45, "humour": 0.4, "curiosite": 0.6, "susceptible": 0.4, "rancunier": 0.2},
			"aime": {"lanterne_fee": 2.0, "boussole": 2.0, "the_menthe": 1.5}, "deteste": {"sifflet_muet": -0.5},
			"repliques": {
				"accueil": [
					L("Halte… non, pardon : bienvenue. On m'a dit de dire bienvenue. Je suis Nacre, je guette au totem. Mycélia est droit devant, au bout de l'allée des lanternes. Tu ne peux pas te tromper : c'est le seul endroit où les champignons ont des portes.", {"visites_max": 0}, "salut"),
					L("{surnom}. Passe. Le totem t'a reconnu : son œil du milieu a cligné.", {"visites_min": 1}),
				],
				"humeur": [L("Vigilante. Rien à signaler depuis quarante récoltes. Je préfère ça. Mais je guette quand même : c'est le jour où l'on ne guette pas que quelque chose arrive.", {})],
				"lui": [
					L("Guetter, ce n'est pas attendre le danger. C'est savoir qui arrive, pour que Lueur mette la tisane à chauffer. La plupart de mes alertes finissent en goûter.", {}, "rire"),
					L("Le totem a trois visages : un pour ceux qui viennent, un pour ceux qui partent, un pour ceux qui hésitent. Le troisième est le plus usé.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("D'ici, en marchant vers le soleil levant, tu retrouves le cratère des Arrivées et le vaisseau des Lumens. Neuf cents pas. Je les ai comptés, un jour où il ne se passait rien.", {}),
					L("Au bord du monde, à l'ouest, la terre s'arrête et le vide commence. N'y va pas en courant. Vas-y en marchant, et arrête-toi avant.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Sorgho dit que l'arbre reconnaît les pas. C'est moi qui lui fais signe avec ma lanterne quand quelqu'un arrive. Ne lui dis pas : il y tient.", {}, "rire")],
				"interpelle": [L("Qui va là ? … Bienvenue, je veux dire.", {"visites_max": 0}, "salut"), L("{surnom}. Rien à signaler.", {"visites_min": 1})],
			}},
		{"id": "tamis", "corps": "vibrato", "nom": "Tamis", "titre": "conteur du bassin", "maison": "porte_tamis", "village": "mycelia",
			"agenda": [[9, 12, ["bassin_1", "bassin_2"]], [12, 14, ["auberge_table_1", "auberge_table_2"]], [14, 18, ["place_banc_2", "marche_client_1", "marche_client_2"]], [18, 21, "bassin_2"], [21, 1, "veillee_1"], [1, 9, "maison"]],
			"azur": {"cheveux": E_VIOLET, "coiffure": "chauve", "yeux": Y_AMBRE, "haut": E_ROSE, "taille": 1.0, "carrure": 0.9},
			"lumen": {"peau": "lavande", "tenue": "robe_longue", "crete": "filaments", "antennes": false, "bijou": "collier", "objet": "livre"}, "teinte": INDIGO,
			"humeur_base": 0.7, "traits": {"bavard": 1.0, "humour": 0.85, "curiosite": 0.8, "susceptible": 0.3, "rancunier": 0.05},
			"aime": {"livre_envole": 3.0, "carte_postale": 2.5, "partition": 2.0, "hydromel": 2.0}, "deteste": {"boite_a_rien": -0.5},
			"repliques": {
				"accueil": [
					L("Assieds-toi, assieds-toi ! Tu arrives au meilleur moment : celui où je n'ai pas encore commencé. Je suis Tamis, conteur. Je raconte ce qui s'est passé, ce qui aurait pu, et ce qui aurait dû.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Je parlais justement de toi. Dans mon histoire, tu es beaucoup plus grand. Ne le prends pas mal.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("En verve ! J'ai une histoire neuve : un Marche-au-Soleil arrive du ciel dans une assiette de lumière. Personne ne voudra y croire. C'est pour ça qu'elle est bonne.", {}, "rire")],
				"lui": [
					L("On m'appelle Tamis parce que je ne retiens que le meilleur des histoires. Le reste passe au travers. Les dates, par exemple. Et les noms. Et la fin, parfois.", {}, "rire"),
					L("Le soir, à la Veillée, je raconte sous l'arbre. Les lanternes se penchent pour écouter. Sorgho dit que c'est le vent. Sorgho n'a aucun sens du spectacle.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("On raconte qu'Ysmara était ronde, autrefois, et qu'un géant s'est assis dessus. Les Lumens disent que c'est faux. Les Lumens n'ont jamais vu le géant. Moi non plus, remarque.", {}, "rire"),
					L("Dans le lac de l'ouest vit un poisson de lumière grand comme une maison. Je l'ai vu. Il m'a vu aussi. Nous avons décidé de n'en parler à personne. J'ai tenu une heure.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [L("Une très vieille histoire dit que quatre yeux de pierre dorment dans les quatre villes d'Ysmara. Quand ils seront tous ouverts, un chemin montera jusqu'à l'île du ciel. Le premier dort chez nous, sous l'Arbre-Mère. Les trois autres… l'histoire ne le dit pas. Elle est vieille, elle a perdu des morceaux.", {"pas_trouve": "yeux_anciens"}), L("Les quatre yeux sont ouverts ? Alors mon histoire était vraie. Je vais devoir la raconter autrement, maintenant. Avec une fin.", {"a_trouve": "yeux_anciens"}, "rire"), L("Lueur prétend que le champignon qui m'a parlé, c'était elle, cachée derrière. Mais alors, qui me répondait quand elle est partie ? Hein ? Elle n'a pas de réponse à ça.", {}, "rire")],
				"interpelle": [L("Toi ! Tu as une tête à aimer les histoires !", {"visites_max": 0}, "salut"), L("{surnom} ! J'en ai une nouvelle !", {"visites_min": 1})],
			}},
		{"id": "braisette", "corps": "pixel", "nom": "Braisette", "titre": "enfant de Mycélia", "maison": "porte_braisette", "village": "mycelia",
			"agenda": [[8, 12, ["jardin_2", "place_banc_3", "bassin_1"]], [12, 13, "auberge_table_3"], [13, 18, ["marche_client_3", "rue_spot_2", "rue_spot_6", "entree_2"]], [18, 20, ["bassin_1", "place_banc_2"]], [20, 22, "veillee_3"], [22, 8, "maison"]],
			"azur": {"cheveux": E_ROSE, "coiffure": "chauve", "yeux": Y_AMBRE, "haut": [0.85, 0.55, 0.25], "enfant": true, "taille": 0.72},
			"lumen": {"peau": "rose_nacre", "tenue": "enfant", "crete": "filaments", "antennes": false, "bijou": "aucun", "objet": "aucun"}, "teinte": PRUNE,
			"humeur_base": 0.8, "traits": {"bavard": 0.95, "humour": 0.7, "curiosite": 1.0, "susceptible": 0.4, "rancunier": 0.1},
			"aime": {"glace": 3.0, "cerf_volant": 2.5, "canard_mecanique": 2.5, "coquillage": 2.0, "pomme": 1.5}, "deteste": {"tisane_lune": -0.5},
			"repliques": {
				"accueil": [
					L("Oh ! Tu viens du ciel ? Pour de vrai ? Tu as le soleil dans tes poches ? Montre ! … Moi c'est Braisette. J'ai onze récoltes et demie. La demie, c'est important.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Tu m'as rapporté quelque chose de chez toi ? Même un caillou, je prends !", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Trop bien ! J'ai planté quelque chose derrière l'auberge. C'est un secret. Ça pousse vite. Ça me suit un peu du regard, je crois.", {}, "rire")],
				"lui": [
					L("Quand je serai grande, je serai guetteuse comme Nacre. Ou conteuse comme Tamis. Ou les deux : je guetterai, et je raconterai ce que j'ai vu en plus grand.", {}),
					L("Mes taches ne luisent pas encore très fort. Phosphore dit que ça vient avec l'âge. Mousse dit que ça vient avec les bêtises. J'essaie les deux.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("C'est vrai que chez toi, la nuit, tout est noir ? Les arbres ne luisent pas ? Mais comment vous faites pour retrouver vos maisons ?", {}),
					L("Tu sais marcher dans le lac ? Ça chatouille ! Tamis dit qu'il y a un poisson géant. Je l'ai cherché trois fois. J'ai trouvé une chaussure. On ne porte pas de chaussures, ici.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [L("Nacre fait semblant d'être sévère, mais elle me laisse monter sur le totem quand personne ne regarde. Ne le dis pas ! … Je viens de te le dire. Zut.", {}, "rire")],
				"interpelle": [L("Hé ! Hé ! Marche-au-Soleil ! Par ici !", {"visites_max": 0}, "salut"), L("{surnom} ! Viens voir un truc !", {"visites_min": 1})],
			}},
	]
