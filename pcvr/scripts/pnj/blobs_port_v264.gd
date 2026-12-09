extends RefCounted
## V264 : les quatre ambassadeurs d'en bas, logés à Haute-Gelée quand le Port des Nuages rouvre (blobs.gd les
## fait naître à la réouverture ; avant, ils n'existent pas). Chacun est un habitant de son peuple, avec le corps,
## la façon de parler et les manières de son peuple (la fiche passe par le « complete » de sa ville), et sa classe
## (« classe ») : Grésil le Givré (Pogo-les-Glaces), Fongine la Nyctal (Mycélia : elle vit la nuit), Mâchefer la
## Trogne (Grouillebourg, et sa soupe), Bornite l'Éclat (Vertige, la Guilde des Sondeurs). Tous des adultes.
## Ils vendent ce que leur ville fait de mieux et achètent ce que fait Haute-Gelée : le commerce.
## AGENDAS_PORT : les journées de l'Amiral Nougat (capitaine du port) et de Pistache (son étal du port), une fois
## le port rouvert.

const Azur = preload("res://scripts/pnj/azur_habitants_v56.gd")
const Givres = preload("res://scripts/pnj/givres_habitants_v224.gd")
const Mycelia = preload("res://scripts/pnj/mycelia_habitants_v223.gd")
const Grouille = preload("res://scripts/pnj/grouillebourg_habitants_v227.gd")
const Eclats = preload("res://scripts/pnj/eclats_habitants_v236.gd")

const SPOTS := ["port_capitainerie", "port_quai_1", "port_quai_2", "port_quai_3", "port_banc_1", "port_banc_2", "port_etal", "port_tableau",
	"port_grue", "ambassade_givres", "ambassade_nyctals", "ambassade_trognes", "ambassade_eclats"]

const AGENDAS_PORT := {
	"nougat": [[7, 14, "port_capitainerie"], [14, 19, "port_quai_2"], [19, 20, "bulles_banc_3"], [20, 22, "opera_fauteuil_2"], [22, 3, "fete_3"], [3, 7, "maison"]],
	"pistache": [[8, 13, "port_etal"], [13, 19, "marche_etal_2"], [19, 22, "confiserie_2"], [22, 3, "fete_8"], [3, 8, "maison"]],
}

const IDS := ["gresil", "fongine", "machefer", "bornite"]


static func L(t: String, si: Dictionary = {}, geste: String = "") -> Dictionary:
	return Azur.L(t, si, geste)


static func all_profiles() -> Array:
	var a: Array = _all()
	return [Givres.complete(a[0]), Mycelia.complete(a[1]), Grouille.complete(a[2]), Eclats.complete(a[3])]


static func _all() -> Array:
	return [
		{"id": "gresil", "nom": "Grésil", "titre": "ambassadeur des Givrés à Haute-Gelée", "maison": "porte_ambassade_givres", "village": "haute_gelee",
			"classe": "res://scripts/pnj/pnj_givre_v224.gd",
			"agenda": [[8, 13, "ambassade_givres"], [13, 15, "port_banc_1"], [15, 20, "ambassade_givres"], [20, 23, "port_quai_1"], [23, 8, "maison"]],
			"givre": {"peau": "ambre", "coiffe": "chapka", "coiffe_couleur": [0.2, 0.28, 0.6], "crete": [0.85, 0.92, 1.0], "tenue": [0.16, 0.22, 0.6], "yeux": "ovales", "echarpe": [1.0, 0.78, 0.3], "sourcils": 0.2, "taille": 1.04},
			"humeur_base": 0.8, "traits": {"bavard": 0.85, "humour": 0.75, "curiosite": 0.6, "susceptible": 0.25, "rancunier": 0.1},
			"aime": {"chocolat_chaud": 3.0, "gelee_royale": 2.0, "flocon_givre": 2.0}, "deteste": {"hache": -1.0},
			"boutique": {"vend": {"chocolat_chaud": 8, "flocon_givre": 12, "glace": 5}, "achete": {"gelee_royale": 6, "bonbon_nuage": 2}},
			"repliques": {
				"accueil": [
					L("Une crête noire ! Toi, tu es le petit-fils de Mémé Verglas : tout Pogo le sait, elle le raconte à chaque concert, entre deux morceaux. Grésil, ambassadeur des Givrés à Haute-Gelée. Le premier. Le seul, aussi : nous sommes quatre, mais chacun le sien.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Tu as froid ? Non, bien sûr : ici, il fait doux. Trop doux. Je garde mon écharpe par principe.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Je souris tout le temps. À Haute-Gelée, un Givré qui boude ne gèle pas : il fond. C'est pire.", {}, "rire")],
				"lui": [
					L("Ambassadeur, c'est simple : je dis du bien de Pogo aux Blobs, et du bien des Blobs à Pogo. Le soir, je dis la vérité à mon écharpe.", {}),
					L("Mon igloo est monté par trois bulles volantes, bloc par bloc. Il a fondu un peu en route ; les Blobs l'ont recollé à la gelée. Il tient. Il tremble, mais il tient.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Avec la longue-vue du belvédère, on voit le Petit Soleil. Je lui fais signe le matin. Il ne répond pas. C'est un soleil.", {}),
					L("Les Blobs m'ont demandé ce qu'est la neige. Je leur ai dit : de la gelée qui a froid. Ils ont été très émus.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [
					L("Mémé Verglas m'envoie un pot de chocolat chaud par chaque bulle. Il arrive froid. Je le bois quand même : c'est l'intention qui réchauffe.", {}),
					L("Riff veut faire un concert des Engelures sur le kiosque de la place. Maître Nonnette a demandé combien de décibels. Riff a demandé ce que c'est, un décibel.", {}, "rire"),
				],
				"interpelle": [L("Hé ! La crête noire !", {"visites_max": 0}, "salut"), L("{surnom} ! Des nouvelles de Pogo ?", {"visites_min": 1})],
				"boutique": [L("Chocolat chaud, flocons de givre, glace de la banquise : un petit morceau de Pogo, ici, tout en haut. J'achète la gelée royale et les bonbons de nuage : à Pogo, on en raffole. Tu as {pieces} pièces.", {})],
			}},
		{"id": "fongine", "corps": "comete", "nom": "Fongine", "titre": "ambassadrice des Nyctals (Mycélia)", "maison": "porte_ambassade_nyctals", "village": "haute_gelee",
			"classe": "res://scripts/pnj/pnj_lumen_v76.gd",
			"agenda": [[15, 23, "ambassade_nyctals"], [23, 4, "port_quai_3"], [4, 15, "maison"]],
			"azur": {"cheveux": [0.4, 0.2, 0.5], "coiffure": "chauve", "yeux": [0.55, 1.0, 0.8], "haut": [0.32, 0.18, 0.5], "taille": 1.0, "carrure": 0.95},
			"lumen": {"peau": "lavande", "tenue": "cape", "crete": "filaments", "antennes": false, "bijou": "diademe", "objet": "aucun"}, "teinte": [0.3, 0.2, 0.45],
			"humeur_base": 0.7, "traits": {"bavard": 0.7, "humour": 0.65, "curiosite": 0.8, "susceptible": 0.3, "rancunier": 0.1},
			"aime": {"champignon_lune": 2.5, "lanterne_fee": 2.0, "gelee_royale": 1.5}, "deteste": {"caillou": -0.5},
			"boutique": {"vend": {"tisane_lune": 6, "champignon_lune": 5, "lanterne_fee": 22}, "achete": {"gelee_royale": 6, "bulle_souvenir": 8}},
			"repliques": {
				"accueil": [
					L("Bonsoir. Ou bonjour : pour moi, c'est toujours le soir quand je me lève. Fongine, ambassadrice des Nyctals. Je représente Mycélia, ses lanternes et l'Arbre-Mère, qui te salue. Enfin, je crois : il a frémi quand je suis partie.", {"visites_max": 0}, "salut"),
					L("{surnom}… Tu brilles moins que nous, mais tu brilles quand même. C'est un compliment.", {"visites_min": 1}),
				],
				"humeur": [L("Un peu ensommeillée. Les audiences sont à trois heures de l'après-midi : pour une Nyctal, c'est l'aube. Le roi ne s'en rend pas compte. Il dort aussi.", {}, "rire")],
				"lui": [
					L("Mon ambassade est un champignon. On l'a fait pousser ici, avec une spore de Mycélia et beaucoup de patience. Les Blobs l'arrosent de gelée. Il pousse en tremblant.", {}),
					L("La nuit, je m'assois au bout du quai et je regarde en bas : on voit Mycélia luire, toute petite, comme une poignée de lucioles oubliées.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Haute-Gelée, la nuit, c'est presque Mycélia : des lampions partout, des gens qui dansent. Sauf que chez nous, ce sont les champignons qui dansent.", {}, "rire"),
					L("Le phare de la capitainerie clignote toutes les sept secondes. À Mycélia, sept, c'est le nombre des racines de l'Arbre-Mère. Je ne dis pas que c'est voulu. Je dis que c'est joli.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Les Anciens d'ici et notre Arbre-Mère se ressemblent : ils regardent tout, ils ne disent presque rien, et ils ont l'air très vieux. Je ne dis pas qu'ils sont cousins. Je le pense.", {"a_trouve": "secret_blobs"}),
					L("Sorgho m'a confié une spore de l'Arbre-Mère pour le roi. Le roi l'a posée sur son chapeau. Elle y a poussé. Il a maintenant un chapeau qui pousse.", {}, "rire"),
				],
				"interpelle": [L("Psst… Marche-au-Soleil !", {"visites_max": 0}, "salut"), L("{surnom} ! Tu veilles tard, toi aussi ?", {"visites_min": 1})],
				"boutique": [L("Tisane de lune, champignons de lune, lanternes des fées : de quoi éclairer tes nuits. J'achète la gelée royale et les bulles-souvenirs : Mycélia adore ce qui brille. Tu as {pieces} pièces.", {})],
			}},
		{"id": "machefer", "corps": "kraxx", "nom": "Mâchefer", "titre": "ambassadeur de Grouillebourg", "maison": "porte_ambassade_trognes", "village": "haute_gelee",
			"classe": "res://scripts/pnj/pnj_trogne_v227.gd",
			"agenda": [[8, 12, "ambassade_trognes"], [12, 14, "port_banc_2"], [14, 20, "ambassade_trognes"], [20, 23, "port_quai_2"], [23, 8, "maison"]],
			"azur": {"cheveux": [0.15, 0.1, 0.08], "coiffure": "court", "yeux": [1.0, 0.85, 0.2], "haut": [0.55, 0.16, 0.14], "haut2": [0.85, 0.65, 0.25], "taille": 1.05},
			"teinte": [0.42, 0.46, 0.22], "monstre": {"taille": 1.1, "large": 1.2, "oreilles": 1.1, "crocs": true},
			"demon": {"lueur": [1.0, 0.85, 0.2], "tenue": "marchand"},
			"humeur_base": 0.8, "traits": {"bavard": 0.9, "humour": 0.85, "curiosite": 0.5, "susceptible": 0.3, "rancunier": 0.2},
			"aime": {"gateau_lune": 2.5, "bonbon_nuage": 2.0, "sardines_grillees": 2.0}, "deteste": {"bulle_souvenir": -0.4},
			"boutique": {"vend": {"gateau_miel": 9, "sardines_grillees": 8, "fragment_meteorite": 14}, "achete": {"bonbon_nuage": 2, "gateau_lune": 4}},
			"repliques": {
				"accueil": [
					L("Ah ! Un visiteur ! Mâchefer, ambassadeur de Grouillebourg, de Trogne IV et de sa soupe. Surtout de sa soupe. J'ai apporté le Grand Chaudron. Enfin, un petit : le grand ne passait pas dans la bulle.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Tu tombes bien : la soupe aussi. Elle tombe toujours bien, la soupe.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Content ! Les Blobs mangent de tout. Ils ont goûté ma soupe aux cailloux. Ils ont dit : « Gloup ». Je l'ai pris pour un oui.", {}, "rire")],
				"lui": [
					L("Chez nous, l'ambassadeur, c'est celui qui a la plus grosse voix. Je l'ai. Mais ici, je chuchote : la dernière fois que j'ai parlé fort, le lustre de l'Opéra a sonné.", {}),
					L("Ma cheminée fume du bouillon. C'est voulu : à Grouillebourg, une maison qui ne sent pas la soupe, c'est une maison vide.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Pas un caillou par terre, dans cette ville ! Pas un ! Où est-ce qu'on se cogne les pieds, ici ? Je trouve ça louche.", {}, "rire"),
					L("Les ponts sont mous. On marche dessus, ils se tortillent. Chez nous, un pont qui se tortille, c'est qu'il veut manger quelqu'un.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [
					L("Crapaude dit que sa grand-mère avait un dicton : « Quand l'œil d'en bas s'ouvrira, la soupe montera là-haut. » La voilà, la soupe. C'était moi.", {"a_trouve": "oeil_grouillebourg"}, "rire"),
					L("Trogne IV veut venir voir le roi. Il demande si le trône est assez large pour deux. Je n'ai pas osé demander.", {}, "rire"),
				],
				"interpelle": [L("Hé, toi ! Tu as faim ?", {"visites_max": 0}, "salut"), L("{surnom} ! Il reste de la soupe !", {"visites_min": 1})],
				"boutique": [L("Gâteaux au miel, sardines grillées, et un bout de météorite tombée sur Grouillebourg (pas sur moi, heureusement). J'achète les bonbons de nuage et les gâteaux de lune : chez nous, on les trempe dans la soupe. Tu as {pieces} pièces.", {})],
			}},
		{"id": "bornite", "corps": "petronille", "nom": "Bornite", "titre": "ambassadrice de Vertige (la Guilde des Sondeurs)", "maison": "porte_ambassade_eclats", "village": "haute_gelee",
			"classe": "res://scripts/pnj/pnj_eclat_v236.gd",
			"tenue": ["chemise_longue", "veste", "pantalon", "bottes_hautes", "ceinture_ample"],
			"agenda": [[8, 12, "ambassade_eclats"], [12, 14, "port_grue"], [14, 21, "ambassade_eclats"], [21, 24, "port_tableau"], [0, 8, "maison"]],
			"azur": {"coiffure": "chauve", "haut": [0.2, 0.3, 0.45], "haut2": [0.85, 0.7, 0.35], "taille": 1.0},
			"teinte": [0.17, 0.2, 0.27], "eclat": {"cristal": [0.3, 0.9, 1.0], "crete": "pics", "epaules": 0.9, "taille": 1.0},
			"humeur_base": 0.75, "traits": {"bavard": 0.75, "humour": 0.6, "curiosite": 0.95, "susceptible": 0.2, "rancunier": 0.1},
			"aime": {"carte_ciel": 2.5, "eclat_cristal": 2.0, "perle": 1.5}, "deteste": {"caillou": -0.3},
			"boutique": {"vend": {"eclat_cristal": 9, "fiole_vide": 6, "potion_seve": 18}, "achete": {"carte_ciel": 10, "gelee_royale": 6}},
			"repliques": {
				"accueil": [
					L("Bornite, de la Guilde des Sondeurs, ambassadrice de Vertige. Maître Silex m'a envoyée ici avec une corde de cent mètres, « au cas où ». Au cas où quoi ? Il n'a pas dit. Je la garde enroulée devant la porte.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Tu as gardé ta carte de Sondeur ? Ici, même les ponts sont des paliers.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Ravie. Vertige regarde le vide d'en haut ; Haute-Gelée, c'est le vide par en dessous. Pour une Sondeuse, c'est un rêve à l'envers.", {})],
				"lui": [
					L("Les cristaux de mon toit viennent du Premier Palier. Ils chantent quand il y a du vent. Les Blobs croient que c'est la fanfare qui répète.", {}, "rire"),
					L("Je suis la première Éclat à voler sans corde. J'en avais une quand même. On ne sait jamais, avec les bulles.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Quand la bulle a fait le tour de l'île, j'ai vu le dessous : de la roche mauve, des cristaux, et tout en bas, une lueur. Comme un œil qui regarde vers le bas. Je ne l'ai dit qu'à toi.", {}),
					L("Le Fanal de Vertige et le phare de la capitainerie se font des signaux, la nuit. Personne ne le leur a appris. Ils ont commencé tout seuls.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Quartz a refait sa vieille carte : il a ajouté l'île du ciel, et un pointillé jusqu'à Vertige. Le pointillé, c'est ma bulle. Il m'a dessinée dedans. Je suis un point.", {}, "rire"),
					L("Maître Silex dit que la Guilde ouvrira un comptoir ici, un jour : « le Palier du Ciel ». Il n'y a rien à creuser. Il dit qu'on creusera vers le haut.", {}),
				],
				"interpelle": [L("Toi ! Tu as le pied sûr ?", {"visites_max": 0}, "salut"), L("{surnom} ! Une corde ?", {"visites_min": 1})],
				"boutique": [L("Éclats de cristal, fioles, potions de sève : l'équipement du Sondeur, en petit. J'achète les cartes du ciel de Dame Bergamote : à Vertige, on n'a jamais vu le ciel d'en haut. Tu as {pieces} pièces.", {})],
			}},
	]
