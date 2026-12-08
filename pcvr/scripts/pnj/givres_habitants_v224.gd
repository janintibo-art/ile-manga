extends RefCounted
## V224 : les Givrés de Pogo-les-Glaces, sur la banquise d'Ysmara — le peuple du héros. Une tête ronde et
## jaune, une crête, du cuir clouté : ils sont faits comme lui (fiche « givre » : givres_v224/corps.gd) et
## c'est d'ici qu'il vient. Petit, il s'est endormi dans une caisse du vaisseau des Lumens, et il s'est
## réveillé dans notre monde. Toute la ville le reconnaît à sa crête noire, celle de la famille de Mémé
## Verglas : c'est sa grand-mère. Ils l'appellent « la Crête-Perdue ».
## Ils sont jaunes parce qu'ils se chauffent au Petit Soleil, ronds parce que ça roule mieux dans la neige,
## et ils sourient parce qu'un Givré qui boude gèle sur place. Chaque soir (21 h – 23 h 30), le groupe de la
## ville, les Engelures, joue sur la Scène, et tout le monde saute dans la fosse.
##  - Mémé Verglas, la doyenne, gardienne du Petit Soleil (la quête des cinq étincelles) ; Riff, le
##    guitariste ; Tonnerre, la batteuse ; Rivette, la cloutière, qui chante ; Stalac, le guetteur de la
##    porte, à la basse ; Blizzard, le patron du « Glaçon Pilé » ; Bise, le tricoteur de bonnets ; Frimas, le
##    pêcheur au trou ; Pogo, qui ne sait pas rester en place.
## Les lieux : planete_v222/pogo.gd. Les clés « rendu_jour » et « rendu_soir » ne servent qu'aux images
## d'atelier (tests/outils/rendu_planete.gd).

const Azur = preload("res://scripts/pnj/azur_habitants_v56.gd")
const Glaciere252 = preload("res://scripts/pnj/glaciere_habitants_v252.gd")   # V252 : le quartier de la Glacière

const COMMON := {
	"au_revoir": [
		{"t": "Garde le sourire, {surnom}. Ici, c'est une question de survie.", "si": {}, "geste": "salut"},
		{"t": "File te chauffer au Petit Soleil. Et reviens ce soir : les Engelures jouent, on saute tous.", "si": {}, "geste": "salut"},
	],
	"frappe": [{"t": "Hé ! On se bouscule dans la fosse, pas sur la place ! Et jamais sans musique !", "si": {}, "geste": "colere", "humeur": -0.4}],
	"cadeau_neutre": [{"t": "Un truc de l'autre monde ? Merci. Je le mettrai sur l'étagère, à côté du reste des trucs.", "si": {}}],
	"cadeau_aime": [{"t": "{dernier_cadeau} ! Regarde ma tête : là, c'est le grand sourire. Celui des jours de dégel !", "si": {}, "geste": "rire"}],
	"cadeau_deteste": [{"t": "Ah. Euh. Tu vois ma bouche ? Elle est toute droite. C'est très mauvais signe.", "si": {}, "humeur": -0.1}],
	"cadeau_refus": [{"t": "Une arme ? Range ça. Ici, ce qui pique, on le porte sur la veste.", "si": {}}],
	"souvenir": [{"t": "Si je me souviens de toi ? Une crête noire, ça ne s'oublie pas, {surnom}. Il n'y en a qu'une famille.", "si": {}}],
	"quete_inconnue": [{"t": "Moi, je n'ai rien perdu. Va voir Mémé Verglas : le Petit Soleil a encore semé ses étincelles.", "si": {}}],
	"blague": [
		{"t": "Pourquoi les Givrés sourient tout le temps ? Parce qu'on a essayé de bouder, une fois. On a mis trois jours à dégeler Stalac.", "si": {}, "geste": "rire"},
		{"t": "Qu'est-ce qui est jaune, rond, et qui saute ? Toute la ville, à partir de neuf heures du soir.", "si": {}, "geste": "rire"},
	],
	"boutique": [{"t": "Regarde, touche, choisis. Tu as {pieces} pièces de l'autre monde : ici, on les perce et on les coud sur les vestes.", "si": {}}],
	"boutique_fermee": [{"t": "Pas maintenant, {surnom}. J'ai la bouche à l'envers. Reviens quand elle sera remontée.", "si": {}}],
	"achat": [{"t": "Tiens : {objet}, pour {prix} pièces. Ça tiendra chaud.", "si": {}}],
	"achat_pauvre": [{"t": "Il en faut {prix}, tu en as {pieces}. Reviens quand ta bourse aura dégelé.", "si": {}}],
	"achat_deja": [{"t": "Tu en as déjà un. Un deuxième, c'est du poids en trop pour sauter.", "si": {}}],
	"achat_plein": [{"t": "Ton sac est plein comme la fosse un soir de concert, {surnom}. Fais de la place.", "si": {}}],
	"vente": [{"t": "Pour ça, je te donne {prix} pièces.", "si": {}}],
	"vente_lot": [{"t": "Tout ça ? Belle pêche ! {prix} pièces, et mon plus grand sourire.", "si": {}}],
	"marchande_oui": [{"t": "Tu marchandes comme la glace fond : lentement, mais on finit par céder. Allez, un peu moins.", "si": {}}],
	"marchande_non": [{"t": "Non. Ce prix-là est gelé. Dur comme la banquise.", "si": {}}],
	"marchande_deja": [{"t": "On a déjà discuté ce prix aujourd'hui, petit malin.", "si": {}}],
}

const BASE := {
	"prefixes": {
		"joie": ["Par le Petit Soleil !", "Ça dégèle !", "Ha ha !", "Quel sourire !"],
		"neutre": ["Hmm.", "Voyons…", "Bien.", "Ah."],
		"triste": ["Oh…", "Ça gèle…", "Hélas.", "J'ai la bouche qui tombe…"],
		"colere": ["Par le verglas !", "Ça suffit !", "Tss.", "Pff."],
	},
	"tics": ["Garde le sourire.", "Qui boude gèle.", "Comme on dit dans la fosse.", "Ça me réchauffe."],
	"humeur_mots": [[0.6, "tout sourire"], [0.25, "de bonne humeur"], [-0.25, "la bouche un peu droite"], [-0.6, "la bouche à l'envers"], [-2.0, "gelé de colère"]],
	"surnoms": [[0, "la Crête-Perdue"], [25, "cousin"], [50, "tête jaune"], [75, "vieux glaçon"], [95, "enfant du Petit Soleil"]],
}

## Les lieux de la ville que les agendas peuvent nommer (pogo.gd), plus « maison ».
const SPOTS := ["place_banc_1", "place_banc_2", "place_banc_3", "soleil_1", "soleil_2", "soleil_3", "halle_scene_1", "halle_scene_2",
	"halle_scene_3", "halle_scene_4", "fosse_1", "fosse_2", "fosse_3", "fosse_4", "fosse_5", "scene_regarde", "bar_comptoir",
	"bar_tabouret_1", "bar_tabouret_2", "bar_tabouret_3", "marche_etal_1", "marche_etal_2", "marche_etal_3", "marche_client_1",
	"marche_client_2", "marche_client_3", "peche_1", "peche_2", "entree", "entree_2", "rue_spot_0", "rue_spot_1", "rue_spot_2",
	"rue_spot_3", "rue_spot_4", "rue_spot_5", "rue_spot_6", "rue_spot_7", "rue_spot_8"]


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
	out["groupe"] = "givres"
	return out


static func all_profiles() -> Array:
	var out: Array = []
	for d in _all() + Glaciere252.fiches():
		out.append(complete(d))
	return out


static func _all() -> Array:
	return [
		{"id": "verglas", "nom": "Mémé Verglas", "titre": "doyenne, gardienne du Petit Soleil", "maison": "porte_verglas", "village": "pogo",
			"agenda": [[7, 12, ["soleil_1", "place_banc_1"]], [12, 13, "bar_tabouret_1"], [13, 21, ["place_banc_2", "soleil_3", "place_banc_1"]], [21, 1, "fosse_1"], [1, 7, "maison"]],
			"givre": {"peau": "miel", "crete": [0.92, 0.93, 1.0], "yeux": "malins", "echarpe": [0.8, 0.15, 0.15], "taille": 0.92},
			"rendu_jour": "soleil_1", "rendu_soir": "fosse_1",
			"humeur_base": 0.7, "traits": {"bavard": 0.8, "humour": 0.7, "curiosite": 0.6, "susceptible": 0.2, "rancunier": 0.05},
			"aime": {"chocolat_chaud": 3.0, "flocon_givre": 2.0, "miel": 2.0, "pain_miel": 2.0}, "deteste": {"hache": -1.5},
			"repliques": {
				"accueil": [
					L("Cette crête… Noire, raide, un peu de travers. Approche, que je te regarde. … C'est toi. Tu étais haut comme trois glaçons, tu t'es endormi dans une caisse du vaisseau des Lumens, et le vaisseau est parti. Je suis ta mémé, grand nigaud. Mémé Verglas. J'ai gardé ton igloo balayé.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Viens là. Tu as mangé ? Tu as froid ? Tu as mangé ET tu as froid, je le vois à ta bouche.", {"visites_min": 1}),
					L("Le Petit Soleil a retrouvé ses cinq étincelles, et moi mon petit-fils. Regarde-le briller ! Je parle du soleil. Toi aussi, remarque.", {"a_trouve": "etincelles_pogo"}, "rire"),
				],
				"humeur": [
					L("Je me fais du souci pour le Petit Soleil. La dernière tempête lui a arraché cinq étincelles : elles sont tombées sur la banquise, autour de la ville. Elles luisent encore. Si tu en vois une, ramasse-la : elle rentrera toute seule.", {"pas_trouve": "etincelles_pogo"}),
					L("Tout sourire ! Le Petit Soleil est entier, la ville a chaud, et ce soir je saute au premier rang.", {"a_trouve": "etincelles_pogo"}, "rire"),
				],
				"lui": [
					L("Pourquoi tu es jaune ? Parce que tu es d'ici, pardi. On naît pâle comme la neige, et on dore au Petit Soleil. Toi, tu as fini de dorer au soleil de l'autre monde. Ça t'a donné un teint un peu fort, mais ça te va.", {}),
					L("Les yeux malins, c'est de famille. Ton grand-père avait les mêmes. Il a séduit la moitié de la banquise avec. L'autre moitié, c'était moi.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Le Petit Soleil est là depuis toujours. Les Lumens disent que c'est une étoile tombée. Nous, on dit que c'est le premier Givré, qui a tellement souri qu'il s'est mis à chauffer. Je préfère notre version.", {}),
					L("Un Givré qui boude gèle sur place : ce n'est pas un proverbe, c'est de la plomberie. Le sourire fait circuler le chaud. Alors on sourit, on saute, et le soir on fait du bruit.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Derrière le Petit Soleil, du côté où personne ne s'assoit, il y a une dalle avec un œil fermé. Elle était là avant le Petit Soleil. Je l'ai balayée toute ma vie, et jamais elle n'a cligné.", {"pas_trouve": "oeil_pogo"}), L("Elle a ouvert l'œil, ma dalle ! Après tout ce temps. Elle regarde l'île, là-haut, sans ciller. Moi qui croyais qu'elle dormait.", {"a_trouve": "oeil_pogo"}), L("Stalac jure qu'il n'a jamais boudé. On l'a retrouvé raide devant la porte, un matin, la bouche à l'envers. Trois jours au pied du Petit Soleil pour le dégeler. Il dit qu'il réfléchissait.", {}, "rire")],
				"interpelle": [L("Toi ! La crête noire ! Viens ici tout de suite !", {"visites_max": 0}, "salut"), L("{surnom} ! Viens embrasser ta mémé !", {"visites_min": 1})],
			}},
		{"id": "riff", "nom": "Riff", "titre": "guitariste des Engelures", "maison": "porte_riff", "village": "pogo",
			"agenda": [[9, 12, "place_banc_3"], [12, 13, "bar_tabouret_2"], [13, 20, ["soleil_2", "rue_spot_1", "place_banc_3"]], [20, 1, "halle_scene_2"], [1, 9, "maison"]],
			"givre": {"peau": "soleil", "coiffe": "pics", "crete": [0.9, 0.15, 0.2], "tenue": [0.5, 0.08, 0.1], "yeux": "rieurs"},
			"punk": {"objet": "guitare"}, "rendu_jour": "place_banc_3", "rendu_soir": "halle_scene_2",
			"humeur_base": 0.75, "traits": {"bavard": 0.8, "humour": 0.8, "curiosite": 0.7, "susceptible": 0.3, "rancunier": 0.1},
			"aime": {"biere_hurlante": 2.5, "chocolat_chaud": 2.0, "eclat_cristal": 1.5}, "deteste": {"vieille_botte": -1.0},
			"repliques": {
				"accueil": [
					L("Non. Attends. La crête noire ? La Crête-Perdue ?! Mémé Verglas parle de toi à chaque concert, entre deux morceaux. Moi c'est Riff, guitare des Engelures. On a une chanson sur toi. Elle est triste. Enfin, elle l'était : faut que je change la fin.", {"visites_max": 0}, "salut"),
					L("{surnom} ! J'ai refait la fin de ta chanson. Maintenant tu reviens, et tout le monde saute. C'est mieux pour la fosse.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Les doigts gelés, le cœur chaud. C'est le métier.", {}, "rire")],
				"lui": [
					L("Ma guitare est taillée dans la glace du vieux glacier. Elle sonne clair tant qu'il gèle. L'été, elle fond d'un demi-ton : on joue plus grave, c'est tout.", {}),
					L("J'ai trois accords. Mémé Verglas dit qu'il y en a d'autres. Je ne veux pas le savoir : avec quatre, on commence à réfléchir, et la fosse s'arrête de sauter.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Chaque soir à neuf heures, on monte sur la Scène et la ville saute jusqu'à minuit moins le quart. Ce n'est pas pour s'amuser : c'est le chauffage. Enfin si, c'est aussi pour s'amuser.", {}),
					L("Les clous sur les vestes, ça vient d'un hiver terrible. On a cloué les peaux pour qu'elles tiennent au vent. On a trouvé ça joli. On n'a jamais arrêté.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Tonnerre a cassé la banquise, une fois, en plein solo de batterie. Une fissure jusqu'aux trous de pêche. Frimas était ravi : trois poissons d'un coup.", {}, "rire")],
				"interpelle": [L("Hé ! La crête noire ! Viens voir !", {"visites_max": 0}, "salut"), L("{surnom} ! Tu viens ce soir ?", {"visites_min": 1})],
			}},
		{"id": "tonnerre", "nom": "Tonnerre", "titre": "batteuse des Engelures", "maison": "porte_tonnerre", "village": "pogo",
			"agenda": [[10, 13, ["marche_client_1", "soleil_3"]], [13, 14, "bar_tabouret_3"], [14, 20, ["rue_spot_2", "place_banc_2", "marche_client_2"]], [20, 1, "halle_scene_4"], [1, 10, "maison"]],
			"givre": {"peau": "or", "coiffe": "couettes", "crete": [0.2, 0.5, 1.0], "coiffe_couleur": [1.0, 0.85, 0.1], "tenue": [0.1, 0.2, 0.5], "yeux": "ronds", "joues": 1.0},
			"punk": {"objet": "baguettes"}, "rendu_jour": "soleil_3", "rendu_soir": "halle_scene_4",
			"humeur_base": 0.8, "traits": {"bavard": 0.7, "humour": 0.7, "curiosite": 0.8, "susceptible": 0.4, "rancunier": 0.1},
			"aime": {"sardines_grillees": 2.5, "chocolat_chaud": 2.0, "minerai_fer": 1.5}, "deteste": {"partition": -1.0},
			"repliques": {
				"accueil": [
					L("Oh ! Oh oh oh ! C'est toi ! C'est LUI ! Je suis Tonnerre, je tape sur des trucs. Dis, c'est vrai que dans l'autre monde il fait chaud SANS sauter ? Comment vous faites pour ne pas vous ennuyer ?", {"visites_max": 0}, "salut"),
					L("{surnom} ! Tape là ! … Plus fort ! … Voilà. Tu ferais un bon batteur.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("En pleine forme ! J'ai cassé deux baguettes ce matin. Sans jouer. En disant bonjour.", {}, "rire")],
				"lui": [
					L("Mes fûts, ce sont des bidons que les Lumens ont laissés derrière leur vaisseau. Ils disent que ce sont des déchets. Ils n'y connaissent rien : ça sonne comme un glacier qui tombe.", {}),
					L("Mes couettes ? Ce sont deux crêtes. Une ne suffisait pas : je penchais.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Au nord, il y a la grande montagne de glace. Quand je tape très fort, elle répond, un moment après. C'est le meilleur public de la banquise.", {}),
					L("Vers le sud, la glace s'arrête et le sol devient mou et violet : la jungle des Nyctals. Ils parlent tout bas et ils luisent dans le noir. On les aime bien. On leur fait un peu peur, je crois.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Riff ne connaît que trois accords. Tout le monde le sait. Ce que personne ne sait, c'est que deux des trois sont le même.", {}, "rire")],
				"interpelle": [L("HÉ ! LA CRÊTE NOIRE ! PAR ICI !", {"visites_max": 0}, "salut"), L("{surnom} ! Viens taper sur quelque chose !", {"visites_min": 1})],
			}},
		{"id": "blizzard", "nom": "Blizzard", "titre": "patron du « Glaçon Pilé »", "maison": "porte_blizzard", "village": "pogo",
			"agenda": [[8, 1, "bar_comptoir"], [1, 8, "maison"]],
			"givre": {"peau": "ambre", "coiffe": "banane", "crete": [0.1, 0.45, 0.25], "tenue": [0.12, 0.35, 0.2], "yeux": "clin"},
			"rendu_jour": "bar_comptoir", "rendu_soir": "scene_regarde",
			"humeur_base": 0.7, "traits": {"bavard": 0.85, "humour": 0.8, "curiosite": 0.6, "susceptible": 0.3, "rancunier": 0.1},
			"aime": {"miel": 2.5, "noix_coco": 2.0, "pomme": 1.5, "croissant": 2.5}, "deteste": {"eau_source": -0.5},
			"boutique": {"vend": {"chocolat_chaud": 8, "soupe_prix_libre": 7, "biere_hurlante": 10, "glace": 5, "sardines_grillees": 9}, "achete": {"miel": 4, "pomme": 1, "noix_coco": 2, "baies": 1}},
			"repliques": {
				"accueil": [
					L("Bienvenue au Glaçon Pilé ! Le seul bar où la salle est dehors et où… attends. Cette crête. Mémé Verglas va pleurer. Elle va geler en pleurant. Je sors la soupe. Blizzard, patron. La première tournée est pour toi, la Crête-Perdue.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Ton tabouret est encore tiède. Façon de parler : c'est de la glace.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Tout sourire, comme toujours. Un patron qui boude, c'est un comptoir qui gèle. Et le mien est déjà en glace : je ne peux pas me le permettre.", {}, "rire")],
				"lui": [
					L("Ma spécialité, c'est le chocolat chaud. Très chaud. Il faut le boire vite : au bout d'une minute, c'est une glace au chocolat. Je vends les deux, remarque.", {}),
					L("Ma banane ? Je la coiffe chaque matin avec de la graisse de poisson. Ça tient par tous les vents. Les chats des Lumens me suivent, mais ça tient.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Les Lumens passent parfois, avec leurs robes et leurs antennes. Ils commandent une eau tiède et ils regardent le concert de loin, sans sauter. Je crois qu'ils prennent des notes.", {}),
					L("L'eau sous la banquise n'est jamais profonde : un Givré debout y a pied partout. C'est pour ça qu'on n'a jamais appris à nager. Ni à avoir peur.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Frimas pêche au même trou depuis vingt ans. Il dit que c'est le meilleur. Il n'a jamais essayé l'autre. Il est à deux pas.", {}, "rire")],
				"interpelle": [L("Hé, toi ! Tu as une tête à boire un chocolat !", {"visites_max": 0}, "salut"), L("{surnom} ! Un chocolat ?", {"visites_min": 1})],
				"boutique": [L("Chocolat chaud, soupe, pinte, glace, sardines grillées ! J'achète le miel et les fruits de l'autre monde : ici, rien ne pousse. Tu as {pieces} pièces.", {}, "rire")],
			}},
		{"id": "rivette", "nom": "Rivette", "titre": "cloutière, la voix des Engelures", "maison": "porte_rivette", "village": "pogo",
			"agenda": [[8, 13, "marche_etal_1"], [13, 14, "bar_tabouret_1"], [14, 20, "marche_etal_1"], [20, 1, "halle_scene_1"], [1, 8, "maison"]],
			"givre": {"peau": "citron", "crete": [0.95, 0.5, 0.1], "tenue": [0.35, 0.12, 0.45], "yeux": "ovales", "lunettes": true},
			"punk": {"objet": "micro"}, "rendu_jour": "marche_etal_1", "rendu_soir": "halle_scene_1",
			"humeur_base": 0.6, "traits": {"bavard": 0.6, "humour": 0.6, "curiosite": 0.7, "susceptible": 0.45, "rancunier": 0.2},
			"aime": {"rubis": 2.5, "perle": 2.0, "obsidienne": 2.0, "minerai_fer": 2.0}, "deteste": {"buche": -1.0},
			"boutique": {"vend": {"flocon_givre": 12, "eclat_cristal": 14, "minerai_fer": 6}, "achete": {"rubis": 20, "perle": 14, "obsidienne": 8, "minerai_fer": 2, "eclat_cristal": 6}},
			"repliques": {
				"accueil": [
					L("Bouge pas. Tourne-toi. … Qui a posé ces clous ? C'est du travail de l'autre monde, ça : trop droit, trop propre. Je te les referai. Rivette, cloutière. Et le soir, je crie dans un micro. Bienvenue chez toi, la Crête-Perdue.", {"visites_max": 0}, "salut"),
					L("{surnom}. Tes clous tiennent ? Montre. … Mouais. Ça ira jusqu'à ce soir.", {"visites_min": 1}),
				],
				"humeur": [L("Ça va. Je ne retire pas mes lunettes pour te le prouver, mais derrière, ça sourit.", {})],
				"lui": [
					L("Un clou, c'est une politesse. Ça dit : « j'ai pris le temps ». Une veste sans clous, c'est quelqu'un qui est parti de chez lui en courant.", {}),
					L("Je chante faux. Exprès. Si je chantais juste, les gens écouteraient au lieu de sauter, et on gèlerait tous avant le refrain.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Le fer vient de la grande montagne, au nord. Les flocons de givre, je les ramasse le matin sur le Petit Soleil : il en fait en dormant.", {}),
					L("Si tu vas chez les Nyctals, dans la jungle, ne porte pas trop de clous. Ils croient que ce sont des yeux. Ils leur disent bonjour.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [L("Bise tricote un bonnet pour le Petit Soleil. Depuis six ans. Il dit qu'il en est à la moitié. Personne n'ose lui demander comment il compte le poser.", {}, "rire")],
				"interpelle": [L("Toi, là. Tes clous sont de travers.", {"visites_max": 0}), L("{surnom}. Viens que je regarde ta veste.", {"visites_min": 1})],
				"boutique": [L("Flocons de givre, éclats de cristal, fer de la montagne. J'achète les pierres de l'autre monde : je les monte en clous. Tu as {pieces} pièces.", {})],
			}},
		{"id": "bise", "nom": "Bise", "titre": "tricoteur de bonnets", "maison": "porte_bise", "village": "pogo",
			"agenda": [[8, 12, "marche_etal_2"], [12, 13, "bar_tabouret_2"], [13, 19, "marche_etal_2"], [19, 21, ["place_banc_1", "soleil_1"]], [21, 1, "fosse_2"], [1, 8, "maison"]],
			"givre": {"peau": "paille", "coiffe": "bonnet", "coiffe_couleur": [0.95, 0.35, 0.7], "tenue": [0.55, 0.15, 0.4], "yeux": "rieurs", "joues": 1.0, "echarpe": [0.2, 0.7, 0.8]},
			"rendu_jour": "marche_etal_2", "rendu_soir": "fosse_2",
			"humeur_base": 0.8, "traits": {"bavard": 0.75, "humour": 0.6, "curiosite": 0.6, "susceptible": 0.25, "rancunier": 0.05},
			"aime": {"flocon_givre": 2.0, "chocolat_chaud": 2.5, "coquillage": 2.0}, "deteste": {"hache": -1.5},
			"repliques": {
				"accueil": [
					L("Bonjour bonjour ! Oh, une crête à l'air libre, par ce froid ! … Mais c'est la crête noire. C'est toi ! Je suis Bise, je tricote. J'ai un bonnet pour toi. Depuis le jour où tu es parti. Il a un trou pour la crête : je me souvenais de la taille.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Tu ne portes pas ton bonnet. Ne dis rien. Je comprends. La crête d'abord.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Tout doux, tout chaud. J'ai fini trois bonnets ce matin et je n'ai perdu qu'une maille. Elle est quelque part sur la place.", {}, "rire")],
				"lui": [
					L("Je tricote avec le poil des yacks de la banquise. Ils sont tout ronds, eux aussi. Ici, tout ce qui a froid finit par s'arrondir.", {}),
					L("Sous mon bonnet, je n'ai pas de crête. Je l'ai dit. Ne le répète pas. Un Givré sans crête, ça fait jaser : alors je fais des bonnets, et plus personne ne regarde.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Le vent d'ici s'appelle comme moi. Ou moi comme lui. Ma mère disait que j'étais arrivé un jour de grand vent, sans prévenir, et que j'avais décoiffé tout le monde.", {}),
					L("À l'est, la banquise tombe dans le vide. Il y a des cristaux bleus qui flottent au-dessus de rien. J'y ai perdu une pelote. Elle se déroule encore.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("On dit que je tricote un bonnet pour le Petit Soleil. C'est vrai. Ne ris pas : il dort la tête nue depuis toujours, le pauvre.", {})],
				"interpelle": [L("Toi ! Tu vas attraper froid à la crête !", {"visites_max": 0}, "salut"), L("{surnom} ! Viens essayer quelque chose !", {"visites_min": 1})],
			}},
		{"id": "frimas", "nom": "Frimas", "titre": "pêcheur au trou", "maison": "porte_frimas", "village": "pogo",
			"agenda": [[6, 12, "peche_1"], [12, 13, "marche_etal_3"], [13, 18, "peche_1"], [18, 21, "marche_etal_3"], [21, 1, "fosse_3"], [1, 6, "maison"]],
			"givre": {"peau": "or", "coiffe": "chapka", "coiffe_couleur": [0.45, 0.25, 0.12], "yeux": "endormis", "echarpe": [0.92, 0.92, 0.9], "sourcils": 0.4},
			"rendu_jour": "peche_1", "rendu_soir": "fosse_3",
			"humeur_base": 0.5, "traits": {"bavard": 0.35, "humour": 0.5, "curiosite": 0.4, "susceptible": 0.2, "rancunier": 0.1},
			"aime": {"sardine": 1.5, "poisson_perroquet": 3.0, "poisson_lune": 3.5, "chocolat_chaud": 2.0}, "deteste": {"vieille_botte": -2.0},
			"boutique": {"vend": {"sardine": 3, "maquereau": 5, "dorade": 8, "bar": 10}, "achete": {"sardine": 1, "maquereau": 2, "dorade": 4, "bar": 5, "poisson_perroquet": 9}},
			"repliques": {
				"accueil": [
					L("Chut. … Ça mord. … Non. Bonjour. Frimas. Je pêche. … Tiens. La crête noire. Tu es revenu. … C'est bien. … Chut.", {"visites_max": 0}),
					L("{surnom}. … Assieds-toi si tu veux. Ne parle pas au trou.", {"visites_min": 1}),
				],
				"humeur": [L("Content. Ça ne se voit pas. C'est dedans.", {})],
				"lui": [
					L("Vingt ans au même trou. Le poisson me connaît. On a un accord : il vient quand il veut, je reste quand même.", {}),
					L("Le soir, je saute dans la fosse comme les autres. Lentement. Mais je saute.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Sous la glace, l'eau luit. Les poissons aussi. La nuit, on voit le fond comme en plein jour. C'est beau. Ça ne se mange pas, mais c'est beau.", {}),
					L("Quand tu marches sur la mer gelée, écoute. Si ça chante, c'est solide. Si ça se tait, c'est solide aussi. Ici, tout est solide. On s'ennuie un peu.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Blizzard dit que je n'ai jamais essayé l'autre trou. … C'est vrai. … Et si c'était le même poisson ?", {})],
				"interpelle": [L("… Hé. … Toi.", {"visites_max": 0}), L("{surnom}. … Ça mord.", {"visites_min": 1})],
				"boutique": [L("Sardines. Maquereaux. Dorades. Un bar, les bons jours. J'achète les poissons de l'autre monde. Pour voir. Tu as {pieces} pièces.", {})],
			}},
		{"id": "stalac", "nom": "Stalac", "titre": "guetteur de la porte, basse des Engelures", "maison": "porte_stalac", "village": "pogo",
			"agenda": [[6, 13, "entree"], [13, 14, "bar_tabouret_3"], [14, 20, ["entree", "entree_2"]], [20, 1, "halle_scene_3"], [1, 6, "maison"]],
			"givre": {"peau": "soleil", "coiffe": "bonnet_crete", "coiffe_couleur": [0.15, 0.2, 0.4], "crete": [0.6, 0.3, 0.9], "tenue": [0.15, 0.15, 0.32], "yeux": "ovales", "sourcils": -0.5, "taille": 1.06},
			"punk": {"objet": "basse"}, "rendu_jour": "entree", "rendu_soir": "halle_scene_3",
			"humeur_base": 0.35, "traits": {"bavard": 0.45, "humour": 0.4, "curiosite": 0.5, "susceptible": 0.6, "rancunier": 0.3},
			"aime": {"biere_hurlante": 2.0, "soupe_prix_libre": 2.0, "boussole": 2.0}, "deteste": {"sifflet_muet": -1.0},
			"repliques": {
				"accueil": [
					L("Halte. Qui va… Une crête noire. Il n'y a qu'une famille. Tu es le petit de Mémé Verglas, celui de la caisse. … Je ne souris pas, je te préviens. Enfin si. Regarde bien : là. C'était un sourire. Stalac, guetteur. Passe : la ville est tout droit, au pied du Petit Soleil.", {"visites_max": 0}, "salut"),
					L("{surnom}. Passe. … Attends. … Non, rien. Passe.", {"visites_min": 1}),
				],
				"humeur": [L("Sérieux. Il en faut un. Si tout le monde sourit, qui surveille ? … Je souris en surveillant. C'est très fatigant.", {})],
				"lui": [
					L("Je garde la porte. Personne n'attaque jamais. Je garde quand même : le jour où quelqu'un viendra, je veux qu'il trouve la porte gardée. Question d'image.", {}),
					L("Le soir, je joue de la basse. Personne ne l'entend. C'est normal : la basse, on ne l'entend pas, on la remarque quand elle s'arrête. Comme moi à la porte.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("D'ici, plein sud, à huit cents pas : le cratère des Arrivées et le vaisseau des Lumens. Celui où tu t'es endormi. Je vérifie les caisses, maintenant. Toutes.", {}),
					L("Les deux pics de la porte se croisent pour dire « bienvenue ». Les Lumens croient que ça veut dire « défense d'entrer ». On ne les a jamais détrompés : ça fait moins de monde au bar.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [L("Mémé Verglas raconte que j'ai gelé trois jours devant la porte en boudant. C'est faux. Je réfléchissais. Lentement. Par grand froid.", {})],
				"interpelle": [L("Halte ! … Approche.", {"visites_max": 0}), L("{surnom}. Rien à signaler. Sauf toi.", {"visites_min": 1})],
			}},
		{"id": "pogo", "nom": "Pogo", "titre": "arrière-petit-fils du premier sauteur", "maison": "porte_pogo", "village": "pogo",
			"agenda": [[9, 12, ["fosse_4", "soleil_2"]], [12, 13, "bar_tabouret_2"], [13, 20, ["scene_regarde", "fosse_5", "rue_spot_6", "marche_client_3"]], [20, 1, "fosse_4"], [1, 9, "maison"]],
			"givre": {"peau": "citron", "coiffe": "cache_oreilles", "coiffe_couleur": [1.0, 0.85, 0.1], "crete": [0.1, 0.8, 0.8], "tenue": [0.08, 0.4, 0.45], "yeux": "ronds", "humeur": 1.0},
			"rendu_jour": "soleil_2", "rendu_soir": "fosse_4",
			"humeur_base": 0.9, "traits": {"bavard": 0.9, "humour": 0.8, "curiosite": 0.9, "susceptible": 0.2, "rancunier": 0.0},
			"aime": {"chocolat_chaud": 2.0, "glace": 2.5, "cerf_volant": 2.5, "canard_mecanique": 2.0}, "deteste": {"partition": -0.5},
			"repliques": {
				"accueil": [
					L("Salut ! Salut ! Je saute pas, là, je m'échauffe ! Moi c'est Pogo ! Comme la ville ! C'est mon arrière-grand-père qui a sauté le premier : il avait froid aux pieds ! Et toi t'es la Crête-Perdue ! Tout le monde le dit ! Tu sautes haut, dans l'autre monde ?", {"visites_max": 0}, "salut"),
					L("{surnom} ! Regarde ! … T'as vu ? … Attends, je recommence !", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Trop bien ! J'ai sauté quatre cent douze fois depuis ce matin ! Quatre cent treize ! Quatre cent quatorze !", {}, "rire")],
				"lui": [
					L("Je porte des cache-oreilles parce que quand je saute, le vent me siffle dedans ! Et pas de bonnet : ça retombe sur les yeux en plein vol !", {}),
					L("Un jour je sauterai jusqu'à la lune ! Celle avec les anneaux ! Mémé Verglas dit que c'est loin ! Mais elle disait ça aussi de l'autre monde, et t'en reviens !", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("La nuit, le ciel fait des rideaux verts et violets ! Les Lumens disent « aurores » ! Nous on dit « le public » : ça bouge quand on joue !", {}),
					L("Si tu sautes sur la mer gelée, elle fait « dong » ! Pas partout ! J'ai fait une carte des « dong » ! Elle est dans ma tête ! Elle bouge un peu !", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [L("Quand je saute très haut, je vois l'île qui flotte ! Mémé Verglas dit qu'un œil de pierre, derrière le Petit Soleil, connaît le chemin pour y monter. Moi je dis qu'il suffit de sauter plus haut !", {"pas_trouve": "oeil_pogo"}, "rire"), L("Frimas saute, le soir ! Si si ! Tout doucement ! Une fois par chanson ! Mais il retombe pile sur le temps ! C'est le meilleur de la fosse !", {}, "rire")],
				"interpelle": [L("Hé ! Hé ! La Crête-Perdue ! Saute avec moi !", {"visites_max": 0}, "salut"), L("{surnom} ! Saute !", {"visites_min": 1})],
			}},
	]
