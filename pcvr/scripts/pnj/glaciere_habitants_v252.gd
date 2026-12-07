extends RefCounted
## V252 : les Givrés du quartier de la Glacière, à l'ouest de Pogo-les-Glaces (planete_v222/glaciere.gd).
## Comme les autres Givrés (givres_habitants_v224.gd, qui les complète et les ajoute aux siens) : le corps
## du héros, une crête ou une coiffe, la bouche qui suit l'humeur ; le soir, ils sautent dans la fosse.
##  - Grêlon, le vieux maître tailleur de glace, gardien de la Glacière (la cave des ancêtres, où gloussent
##    les Grelottins) ; Banquise, son apprentie, forte comme un pilier (la Taillerie de Glace) ; Fondue, la
##    boulangère (le Four du Dégel) ; Givrette, la coiffeuse de crêtes (le Salon des Crêtes) ; Crécelle, la
##    chansonnière des Engelures (la Boîte à Chansons) ; Névé, le sculpteur de glace ; Glagla, le seul
##    Givré qui a toujours froid (la Patinoire du Dégel) ; Sorbet, le crieur du quartier.
## Des adultes, tous. Les places nouvelles (gl_…) : glaciere.gd.

const Azur = preload("res://scripts/pnj/azur_habitants_v56.gd")

const SPOTS := ["gl_glaciere", "gl_glaciere_banc", "gl_taillerie", "gl_four", "gl_four_client", "gl_four_client2", "gl_chansons",
	"gl_salon", "gl_sculpture_1", "gl_sculpture_2", "gl_sculpture_3", "gl_patin_1", "gl_patin_2", "gl_patin_3", "gl_patin_4",
	"gl_cabane", "gl_banc_1", "gl_banc_2", "gl_banc_3", "gl_banc_4", "gl_crieur_1", "gl_crieur_2", "gl_crieur_3", "gl_crieur_4",
	"gl_crieur_5", "gl_rue_spot_1", "gl_rue_spot_2", "gl_rue_spot_3", "fosse_6", "fosse_7", "fosse_8", "fosse_9", "fosse_10",
	"fosse_11", "fosse_12"]


static func L(t: String, si: Dictionary = {}, geste: String = "") -> Dictionary:
	return Azur.L(t, si, geste)


static func fiches() -> Array:
	return [
		{"id": "grelon", "nom": "Grêlon", "titre": "maître tailleur de glace, gardien de la Glacière", "maison": "porte_grelon", "village": "pogo",
			"agenda": [[7, 12, "gl_glaciere"], [12, 13, "gl_banc_3"], [13, 19, ["gl_glaciere", "gl_glaciere_banc"]], [19, 21, "gl_banc_4"], [21, 7, "maison"]],
			"givre": {"peau": "miel", "crete": [0.92, 0.93, 0.96], "yeux": "endormis", "sourcils": 0.5, "echarpe": [0.45, 0.3, 0.18], "tenue": [0.25, 0.22, 0.2], "taille": 0.95},
			"rendu_jour": "gl_glaciere", "rendu_soir": "gl_banc_4",
			"humeur_base": 0.55, "traits": {"bavard": 0.7, "humour": 0.6, "curiosite": 0.5, "susceptible": 0.3, "rancunier": 0.1},
			"aime": {"chocolat_chaud": 2.5, "pain_miel": 2.0, "soupe_prix_libre": 2.0, "flocon_givre": 1.5}, "deteste": {"hache": -1.5},
			"repliques": {
				"accueil": [
					L("Hé, doucement, pas si près de la grille. Je suis Grêlon, maître tailleur de glace, et gardien de la Glacière. Une crête noire… Alors c'est toi, le petit-fils de Verglas ? Elle a raison : tu as les yeux de ton grand-père. Il taillait de travers, lui aussi.", {"visites_max": 0}, "salut"),
					L("{surnom}. Tu viens écouter les Grelottins glousser ? Moi, ils m'empêchent de dormir depuis trois hivers.", {"visites_min": 1}),
				],
				"humeur": [
					L("Mes genoux craquent comme la banquise au dégel. Mais le sourire tient, regarde.", {}),
					L("La grille a gelé pendant le grand froid. Je la dégèle un peu chaque matin, à l'eau tiède. Encore un peu de patience, et on ira voir ce qu'ils ont fait de mes blocs.", {"sujet_min": ["humeur", 1]}),
				],
				"lui": [
					L("Soixante ans que je taille la glace dans la mer. Un bloc par jour, carré comme un dé. Un bloc bien taillé, ça se pousse, ça ne se tire jamais. Retiens ça : ça te servira.", {}),
					L("Mon apprentie, Banquise, a des bras comme des piliers. Elle soulève un bloc d'une main et s'excuse de l'autre.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("La Glacière, c'est la cave des ancêtres. On y rangeait la glace taillée l'hiver, pour avoir du frais l'été. Oui, du frais. Ici. Les ancêtres étaient des gens prudents.", {}),
					L("Le quartier ? Il y a dix ans, c'était un champ de neige. Puis la ville a eu trop d'igloos et plus assez de place pour sauter. Alors on a ouvert le rempart et on a bâti en briques de glace. Les jeunes disent que c'est moderne.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Les Grelottins ? Des boules de neige qui se sont mises à rire toutes seules. Un hiver, ils sont entrés dans la Glacière, et ils ont tout chamboulé : les caisses, les blocs, tout. Maintenant ils volent les bonnets et ils gloussent dans le noir.", {}),
					# V253 : la grille, le chocolat ; puis le premier étage
					L("La grille ? Je la dégèle à l'eau tiède, mais l'eau tiède regèle avant d'arriver au verrou. Il faudrait quelque chose de bien plus chaud. Et de collant. Un chocolat de chez Fondue, tiens : rien ne résiste à son chocolat.", {"pas_trouve": "glaciere_ouverte"}),
					L("Tu as ouvert ma grille avec un CHOCOLAT ? … Fondue va être insupportable. Descends, mais doucement : une caisse, ça se pousse, ça ne se tire jamais. Et si tu en coinces une, tire la chaînette de la cloche : les ancêtres avaient tout prévu.", {"a_trouve": "glaciere_ouverte", "pas_trouve": "glaciere_etage1"}),
					L("Le premier étage est propre ! Mes blocs sont rangés ! … Le deuxième ? Je n'y suis pas descendu depuis trente hivers. L'escalier est bouché par un bouchon de glace, et derrière, ça ronfle. Pour le faire fondre, il faut une braise du Four du Dégel : Fondue en garde toujours une qui couve, dans un pot de fer. Pose-la contre le bouchon, et recule.", {"a_trouve": "glaciere_etage1", "pas_trouve": "glaciere_bouchon"}),
					# V254 : le deuxième étage, Gros-Grelot ; puis le premier bloc rendu
					L("Le bouchon a fondu ? Alors il est réveillé. Gros-Grelot. Le chef. Grand comme une armoire, un grelot d'or au cou. Quand il s'écrase et que son grelot sonne, il va sauter : écarte-toi, puis tape pendant qu'il a la tête qui tourne.", {"a_trouve": "glaciere_bouchon", "pas_trouve": "glaciere_chef"}),
					L("Mon premier bloc ! Ils me l'ont rendu, gravé d'un G, carré comme au premier jour. … Ils l'avaient poli. Tous les jours, paraît-il. Ils l'aimaient bien, finalement. Les Grelottins.", {"a_trouve": "glaciere_chef"}, "rire"),
				],
				"interpelle": [L("Hé, toi ! Pas trop près de la grille : ils mordent. Pas fort, mais ils mordent.", {"visites_max": 0}), L("{surnom} ! Viens écouter : ils gloussent encore.", {"visites_min": 1})],
			}},
		{"id": "banquise", "nom": "Banquise", "titre": "tailleuse de glace, apprentie de Grêlon", "maison": "porte_banquise", "village": "pogo",
			"agenda": [[7, 12, "gl_taillerie"], [12, 13, "gl_four_client"], [13, 20, "gl_taillerie"], [20, 21, "gl_rue_spot_2"], [21, 1, "fosse_6"], [1, 7, "maison"]],
			"givre": {"peau": "or", "coiffe": "bonnet_crete", "coiffe_couleur": [0.15, 0.4, 0.25], "crete": [0.2, 0.6, 0.35], "tenue": [0.2, 0.3, 0.2], "yeux": "ronds", "joues": 1.0, "taille": 1.08},
			"rendu_jour": "gl_taillerie", "rendu_soir": "fosse_6",
			"humeur_base": 0.75, "traits": {"bavard": 0.6, "humour": 0.6, "curiosite": 0.6, "susceptible": 0.3, "rancunier": 0.05},
			"aime": {"sardines_grillees": 2.5, "pain_miel": 2.0, "minerai_fer": 1.5}, "deteste": {"plume_corbeau": -0.5},
			"boutique": {"vend": {"eclat_givre": 9, "flocon_givre": 12, "eclat_cristal": 14}, "achete": {"minerai_fer": 3, "buche": 1, "corde_chanvre": 3}},
			"repliques": {
				"accueil": [
					L("Oh ! Pardon ! Je ne t'avais pas vu… si, je t'avais vu, mais j'avais un bloc dans les bras. Banquise, tailleuse de glace. Enfin, apprentie. Depuis douze ans. Grêlon dit que je progresse.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Tu veux porter un bloc ? Non ? Personne ne veut. C'est pourtant très reposant.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Ce matin, j'ai taillé quatorze blocs. Grêlon en a taillé un. Le sien est plus carré. Il dit que c'est ça, le métier.", {}, "rire")],
				"lui": [
					L("Pour tailler un bloc, on scie la mer gelée en carré, puis on le pousse jusqu'à la cour. On pousse, toujours. Un bloc qu'on tire, il vous suit, et un jour il vous écrase les orteils.", {}),
					L("Dans la Glacière, il y avait des centaines de blocs bien rangés. Les Grelottins les ont tous poussés dans les coins. Un bloc dans un coin, c'est fichu : on ne le ressort plus. Je déteste les coins.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("La mer, sous Pogo, gèle sur trois mètres. On en prend un peu chaque jour, et chaque nuit elle regèle. C'est une carrière qui se remplit toute seule.", {}),
					L("Les Lumens nous ont offert une machine à couper la glace. Elle faisait des blocs parfaits, et un bruit horrible. On l'a gardée : Tonnerre en a fait une grosse caisse.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [
					L("Glagla dit qu'il a froid. Tout le temps. Il porte trois écharpes, en plein soleil. On pense qu'il est né à l'envers.", {}, "rire"),
					L("Les Grelottins nous ont rendu tous les blocs. Ils sont plus propres qu'avant : ils les ont léchés. Je ne veux pas savoir comment je le sais.", {"a_trouve": "glaciere_chef"}, "rire"),
				],
				"interpelle": [L("Attention, ça glisse ! … Pas toi. Le bloc.", {"visites_max": 0}), L("{surnom} ! Tu as vu ce bloc ? Clair jusqu'au cœur !", {"visites_min": 1})],
				"boutique": [L("Éclats de givre, flocons, cristaux : tout ce que la glace garde dedans quand on la taille. J'achète le fer, les bûches et les cordes. Tu as {pieces} pièces.", {})],
			}},
		{"id": "fondue", "nom": "Fondue", "titre": "boulangère, au Four du Dégel", "maison": "porte_fondue", "village": "pogo",
			"agenda": [[6, 13, "gl_four"], [13, 14, "gl_banc_1"], [14, 20, "gl_four"], [20, 21, "gl_rue_spot_1"], [21, 1, "fosse_7"], [1, 6, "maison"]],
			"givre": {"peau": "ambre", "coiffe": "bonnet", "coiffe_couleur": [0.97, 0.96, 0.92], "crete": [0.95, 0.55, 0.15], "tenue": [0.5, 0.3, 0.15], "yeux": "rieurs", "joues": 1.0, "echarpe": [0.95, 0.6, 0.2]},
			"rendu_jour": "gl_four", "rendu_soir": "fosse_7",
			"humeur_base": 0.8, "traits": {"bavard": 0.9, "humour": 0.7, "curiosite": 0.6, "susceptible": 0.3, "rancunier": 0.05},
			"aime": {"miel": 3.0, "baies": 2.0, "croissant": 1.5, "pomme": 1.5}, "deteste": {"glace": -1.0},
			"boutique": {"vend": {"beignet_degel": 5, "pain_miel": 6, "croissant": 4, "gateau_miel": 9, "chocolat_chaud": 8, "braise_degel": 12}, "achete": {"miel": 5, "baies": 1, "pomme": 1}},
			"repliques": {
				"accueil": [
					L("Approche, approche ! Fondue, boulangère. Mon four est le seul endroit de la banquise où l'on a chaud sans sauter. Les gens viennent pour le pain et restent pour la chaleur. Surtout Glagla.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Ça sort du four, touche… non, ne touche pas, ça brûle. C'est le principe.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Le four ronronne, la pâte lève, et personne n'a encore essayé de manger le comptoir. Belle journée !", {}, "rire")],
				"lui": [
					L("Le pain, ici, gèle en une minute. Alors on le mange en sortant du four, en courant, en criant. C'est une tradition. Enfin, c'est surtout une nécessité.", {}),
					L("On m'appelle Fondue parce qu'un jour, près du four, j'ai eu si chaud que ma crête a ramolli. Elle s'est redressée, hein. Mais le nom est resté.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("La farine vient de chez les Nyctals ; le miel, de l'autre monde, quand un voyageur en apporte. Tu en as ? Je l'achète. Je l'achète même très cher, si tu souris.", {}),
					L("Le soir, je laisse la porte du four ouverte : tout le quartier vient se chauffer les mains avant le concert. C'est le chauffage de la rue.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Sorbet, le crieur, annonce les nouvelles avant qu'elles arrivent. Hier, il a crié qu'il allait neiger. Il a neigé. Bon, ici, il neige tous les jours. Mais quand même.", {}, "rire"),
					L("Grêlon dit que tu as ouvert la Glacière avec mon chocolat. MON chocolat. Je vais l'écrire sur l'ardoise : « Chocolat chaud : ouvre aussi les grilles. » Ça va se vendre.", {"a_trouve": "glaciere_ouverte"}, "rire"),
					L("Une braise pour le bouchon de Grêlon ? J'en ai toujours une qui couve, dans un pot de fer. Douze pièces : c'est le prix du pot. La braise, je la donne.", {"a_trouve": "glaciere_etage1", "pas_trouve": "glaciere_bouchon"}),
				],
				"interpelle": [L("Ça sort du four ! Qui en veut ?", {"visites_max": 0}, "salut"), L("{surnom} ! Un beignet tant qu'il est chaud ?", {"visites_min": 1})],
				"boutique": [L("Beignets du Dégel, pain au miel, croissants, gâteau de miel, chocolat chaud ! Le tout encore chaud. Pas pour longtemps. Et une braise du four, dans son pot de fer, pour qui en a besoin. J'achète le miel et les fruits de l'autre monde. Tu as {pieces} pièces.", {}, "rire")],
			}},
		{"id": "givrette", "nom": "Givrette", "titre": "coiffeuse de crêtes, au Salon des Crêtes", "maison": "porte_givrette", "village": "pogo",
			"agenda": [[9, 12, "gl_salon"], [12, 13, "gl_four_client2"], [13, 20, "gl_salon"], [20, 21, "gl_banc_2"], [21, 1, "fosse_8"], [1, 9, "maison"]],
			"givre": {"peau": "citron", "crete": [0.65, 0.3, 0.95], "tenue": [0.4, 0.15, 0.5], "yeux": "clin", "sourcils": -0.2, "echarpe": [0.95, 0.4, 0.75]},
			"rendu_jour": "gl_salon", "rendu_soir": "fosse_8",
			"humeur_base": 0.7, "traits": {"bavard": 0.95, "humour": 0.7, "curiosite": 0.7, "susceptible": 0.45, "rancunier": 0.15},
			"aime": {"plume_ara": 2.5, "gel_crete": 2.0, "perle": 1.5}, "deteste": {"vieille_botte": -1.0},
			"boutique": {"vend": {"gel_crete": 6, "huile_cornes": 7, "flocon_givre": 12}, "achete": {"plume_corbeau": 3, "plume_ara": 5, "plume_perroquet": 4}},
			"repliques": {
				"accueil": [
					L("Ne bouge pas. … Non, vraiment, ne bouge pas. Cette crête. Noire, raide, et ce petit épi à gauche. Elle n'a jamais vu un peigne, hein ? Givrette, coiffeuse de crêtes. Viens un jour au salon : Mémé Verglas pleurera de joie, et moi de fierté.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Ta crête a encore poussé de travers. À ce niveau-là, c'est un don.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Trois crêtes ce matin, une banane, et un chignon pour Mémé Verglas. Je suis une artiste épuisée et heureuse.", {})],
				"lui": [
					L("Une crête, ça tient au gel et au froid. Un coup de peigne, on sort dehors, et en dix secondes elle a gelé droite pour la journée. Le secret, c'est de ne pas éternuer.", {}),
					L("Je teins aussi : violet, rose, vert, bleu glacier. Le noir, je ne le fais pas. Le noir, c'est ta famille. On ne copie pas une famille.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Chez les Nyctals, ils n'ont pas de crête, juste des cheveux qui tombent. Ils me regardent travailler comme si je faisais de la magie. C'en est un peu, remarque.", {}),
					L("Avant le quartier, je coiffais dans la rue, au vent. On ratait une crête sur deux. Les murs de briques, ça a changé ma vie.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Riff vient se faire coiffer en cachette avant chaque concert. Ses pics, ce n'est pas la nature. Ne le lui dis pas : il croit que personne ne sait.", {}, "rire")],
				"interpelle": [L("Toi ! Ta crête ! Viens ici, c'est une urgence !", {"visites_max": 0}), L("{surnom} ! Un petit coup de peigne ?", {"visites_min": 1})],
				"boutique": [L("Gel à crête, huile, flocons pour la brillance. J'achète les plumes : je les pique dans les crêtes du dimanche. Tu as {pieces} pièces.", {})],
			}},
		{"id": "crecelle", "nom": "Crécelle", "titre": "chansonnière des Engelures, à la Boîte à Chansons", "maison": "porte_crecelle", "village": "pogo",
			"agenda": [[10, 13, "gl_chansons"], [13, 14, "gl_rue_spot_3"], [14, 20, "gl_chansons"], [20, 21, "gl_banc_1"], [21, 1, "fosse_9"], [1, 10, "maison"]],
			"givre": {"peau": "paille", "coiffe": "bonnet", "coiffe_couleur": [0.85, 0.2, 0.6], "crete": [0.85, 0.2, 0.6], "tenue": [0.3, 0.1, 0.35], "yeux": "ovales", "lunettes": true},
			"punk": {"objet": "guitare"}, "rendu_jour": "gl_chansons", "rendu_soir": "fosse_9",
			"humeur_base": 0.65, "traits": {"bavard": 0.8, "humour": 0.6, "curiosite": 0.85, "susceptible": 0.4, "rancunier": 0.1},
			"aime": {"partition": 2.5, "clochette_argent": 2.0, "disque_glace": 2.0, "chocolat_chaud": 1.5}, "deteste": {"sifflet_muet": -1.5},
			"boutique": {"vend": {"disque_glace": 8, "partition": 5}, "achete": {"partition": 2, "coquillage": 2, "clochette_argent": 6}},
			"repliques": {
				"accueil": [
					L("Chut ! … Non, continue, j'écoutais tes pas. Il y a un rythme. Crécelle, chansonnière. J'écris les paroles des Engelures : Riff ne connaît que trois accords, alors les paroles font tout le travail. Une Crête-Perdue qui revient… Tu sais que tu es un refrain ?", {"visites_max": 0}, "salut"),
					L("{surnom} ! J'ai trouvé une rime à « Crête-Perdue » : « revenue ». Je sais, c'est facile. Mais ça marche dans la fosse.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("J'ai trois chansons dans la tête et aucune ne veut sortir. C'est comme un bonnet trop petit.", {})],
				"lui": [
					L("Ma boutique, c'est la Boîte à Chansons. Des partitions, des disques de glace gravés : on les fait tourner sur un caillou chaud, et la chanson sort pendant que le disque fond. Chaque disque ne s'écoute qu'une fois. C'est ça, l'art.", {}),
					L("Ma plus belle chanson s'appelle « Qui boude gèle ». Huit couplets, un seul refrain, et tout le monde le crie. C'est le secret d'un succès, ici : un refrain qu'on peut crier en sautant.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("La nuit, sous la Glacière, les Grelottins chantent. Faux. Très faux. Mais avec un sens du rythme… inquiétant. J'ai noté leurs gloussements. Ça ferait un bon morceau.", {}),
					L("Les Engelures ont un rival, maintenant : les Gerçures, un groupe du quartier. Ils répètent dans le grenier à luges. Ils sont mauvais, mais ils sont fiers. C'est le début du punk.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [L("Névé sculpte une tête sur la place. Il dit que c'est « un Givré, en général ». Moi, je trouve qu'elle a ta crête.", {})],
				"interpelle": [L("Tu as une voix ? Viens, il me faut un chœur !", {"visites_max": 0}, "salut"), L("{surnom} ! Écoute ce couplet !", {"visites_min": 1})],
				"boutique": [L("Des disques de glace gravés, des partitions : la musique de Pogo, à emporter. J'achète les partitions de l'autre monde, les coquillages et les clochettes : tout ce qui sonne. Tu as {pieces} pièces.", {})],
			}},
		{"id": "neve", "nom": "Névé", "titre": "sculpteur de glace", "maison": "porte_neve", "village": "pogo",
			"agenda": [[8, 12, ["gl_sculpture_1", "gl_sculpture_2"]], [12, 13, "gl_banc_4"], [13, 20, ["gl_sculpture_3", "gl_sculpture_1", "gl_sculpture_2"]], [20, 21, "gl_banc_2"], [21, 1, "fosse_10"], [1, 8, "maison"]],
			"givre": {"peau": "soleil", "crete": [0.85, 0.95, 1.0], "tenue": [0.2, 0.25, 0.45], "yeux": "endormis", "sourcils": 0.3, "echarpe": [0.3, 0.5, 0.9]},
			"rendu_jour": "gl_sculpture_1", "rendu_soir": "fosse_10",
			"humeur_base": 0.6, "traits": {"bavard": 0.5, "humour": 0.5, "curiosite": 0.8, "susceptible": 0.5, "rancunier": 0.1},
			"aime": {"eclat_cristal": 2.5, "flocon_givre": 2.0, "eclat_givre": 2.0}, "deteste": {"buche": -1.0},
			"repliques": {
				"accueil": [
					L("Ne parle pas trop fort : la glace écoute. Si on la brusque, elle se fend. Névé, sculpteur. Les statues de la place, c'est moi : la tête, la guitare, le bonhomme qui saute. Tu aimes ? Dis oui. La glace écoute.", {"visites_max": 0}, "salut"),
					L("{surnom}. J'ai ajouté un détail à la tête de la place : une petite mèche de travers. Ne demande pas pourquoi.", {"visites_min": 1}),
				],
				"humeur": [L("La lumière est bonne, aujourd'hui. On voit le bleu dans la glace. Le bleu, c'est l'âme du bloc.", {})],
				"lui": [
					L("Je sculpte au ciseau et au souffle. Le souffle, c'est pour polir : on souffle chaud, la glace brille. Je souffle beaucoup. Fondue dit que je chauffe plus la place que son four.", {}),
					L("Une sculpture de glace ne dure pas. Un été, un coup de soleil trop fort, et elle s'en va. C'est pour ça qu'on la regarde vraiment, tant qu'elle est là.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Banquise me garde les plus beaux blocs, ceux qui sont clairs jusqu'au cœur. Dans la Glacière, il y en avait des centaines. Les Grelottins les ont poussés dans tous les sens. Quel gâchis.", {}),
					L("Je voudrais sculpter le Petit Soleil. Mémé Verglas dit qu'on ne copie pas le Petit Soleil. Alors je sculpte des bonshommes qui sautent : ça, c'est permis.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Grêlon parle aux blocs. Je l'ai entendu. Il leur dit « allez, avance ». Je ne juge pas : moi aussi, je leur parle. Mais moi, ils me répondent.", {})],
				"interpelle": [L("Regarde la lumière dans ce bloc ! Non, plus près !", {"visites_max": 0}), L("{surnom} ! Tu poses pour moi ?", {"visites_min": 1})],
			}},
		{"id": "glagla", "nom": "Glagla", "titre": "gardien de la patinoire, toujours frileux", "maison": "porte_glagla", "village": "pogo",
			"agenda": [[9, 12, ["gl_patin_1", "gl_cabane"]], [12, 13, "gl_four_client2"], [13, 20, ["gl_patin_2", "gl_cabane", "gl_patin_1"]], [20, 21, "gl_cabane"], [21, 1, "fosse_11"], [1, 9, "maison"]],
			"givre": {"peau": "paille", "coiffe": "chapka", "coiffe_couleur": [0.3, 0.6, 0.95], "crete": [0.3, 0.75, 1.0], "tenue": [0.15, 0.3, 0.5], "yeux": "ronds", "sourcils": 0.6, "echarpe": [0.95, 0.3, 0.3], "taille": 0.97},
			"rendu_jour": "gl_patin_1", "rendu_soir": "fosse_11",
			"humeur_base": 0.5, "traits": {"bavard": 0.6, "humour": 0.6, "curiosite": 0.5, "susceptible": 0.4, "rancunier": 0.05},
			"aime": {"chocolat_chaud": 3.0, "soupe_prix_libre": 2.5, "croissant": 2.0, "beignet_degel": 2.0}, "deteste": {"glace": -2.0},
			# V253 : son troisième bonnet, volé par les Grelottins (dans leur nid, sous la Glacière)
			"quete": {"objet": "bonnet_glagla", "nombre": 1, "recompense": [["piece", 30], ["beignet_degel", 2]], "affinite": 25.0,
				"sujet": "Ton bonnet volé…", "note": "m'a parlé de son bonnet volé",
				"souvenir": "Tu m'as rapporté mon troisième bonnet. Celui de dessous. J'ai enfin chaud aux oreilles."},
			"repliques": {
				"accueil": [
					L("B-b-bonjour. Glagla. Je tiens la patinoire. Oui, je sais : un Givré qui a froid, c'est rare. Je suis rare. Tu… tu n'aurais pas un chocolat chaud sur toi ? Non ? Tant pis. Je vais patiner, ça réchauffe.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Tu as l'air d'avoir chaud. C'est contagieux ? Approche.", {"visites_min": 1}),
				],
				"humeur": [L("Trois écharpes, deux bonnets sous la chapka, et j'ai encore les oreilles qui piquent. Mais la piste est belle, aujourd'hui.", {})],
				"lui": [
					L("Je suis né pendant le grand hiver, celui où même le Petit Soleil claquait des dents. Depuis, j'ai froid. Le docteur des Lumens dit que c'est « dans ma tête ». Ma tête a froid aussi.", {}),
					L("Patiner, c'est le seul moment où je n'ai pas froid. On glisse, on tourne, on oublie. Après, je cours chez Fondue.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("La patinoire, c'est la mer gelée, mais polie. Je la polis tous les matins. Les patins se prêtent à la cabane : personne n'a jamais voulu payer pour avoir froid aux pieds.", {}),
					L("Le soir, je saute au concert. Pas pour la musique, hein. Enfin, aussi pour la musique. Mais surtout pour le chaud.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [
					L("Les Grelottins m'ont volé un bonnet. Mon troisième bonnet. Celui de dessous. Comment ils ont fait ? Je ne l'ai pas senti partir. J'ai juste eu plus froid.", {}),
					{"t": "Les Grelottins m'ont volé mon troisième bonnet. Celui de dessous. Si un jour tu descends dans la Glacière… tu me le rapportes ? Il est rayé bleu et blanc, avec un G brodé dedans. G comme Glagla. Ou comme Gelé.", "si": {"quete": ""}, "action": "quete_demande"},
					L("Mon bonnet rayé doit être quelque part sous la Glacière. Les Grelottins entassent tout ce qu'ils volent, paraît-il. Dans un nid. Un nid de bonnets. Ça doit être bien chaud, un nid de bonnets.", {"quete": "demandee"}),
					L("Mes oreilles ont chaud. Pour la première fois depuis trois hivers. Merci, {surnom}.", {"quete": "finie"}, "rire"),
					L("Les Grelottins ont rendu tous les bonnets. J'en ai récupéré deux qui n'étaient même pas à moi. Je les garde. On ne sait jamais.", {"a_trouve": "glaciere_chef"}, "rire"),
				],
				"quete_manque": [L("Tu ne l'as pas ? Il est rayé bleu et blanc, avec un G brodé dedans. Les Grelottins l'ont sûrement caché sous la Glacière.", {})],
				"quete_fin": [{"t": "MON BONNET ! Le troisième ! Celui de dessous ! (Il l'enfile sous les deux autres, sous la chapka.) … Oh. Oh, que c'est bon. Tiens : trente pièces et deux beignets du Dégel. Je les gardais pour l'hiver. Remarque, c'est toujours l'hiver.", "si": {}, "geste": "rire", "humeur": 0.4}],
				"interpelle": [L("Hé ! Tu veux patiner ? C'est gratuit ! Et ça réchauffe !", {"visites_max": 0}, "salut"), L("{surnom} ! Tu… tu as du chocolat ?", {"visites_min": 1})],
			}},
		{"id": "sorbet", "nom": "Sorbet", "titre": "crieur du quartier", "maison": "porte_sorbet", "village": "pogo",
			"agenda": [[8, 21, ["gl_crieur_1", "gl_crieur_2", "gl_crieur_3", "gl_crieur_4", "gl_crieur_5"]], [21, 1, "fosse_12"], [1, 8, "maison"]],
			"givre": {"peau": "or", "coiffe": "bonnet", "coiffe_couleur": [1.0, 0.45, 0.55], "crete": [1.0, 0.45, 0.55], "tenue": [0.45, 0.12, 0.18], "yeux": "rieurs", "echarpe": [1.0, 0.85, 0.2], "taille": 1.02},
			"rendu_jour": "gl_crieur_1", "rendu_soir": "fosse_12",
			"humeur_base": 0.85, "traits": {"bavard": 1.0, "humour": 0.8, "curiosite": 0.9, "susceptible": 0.2, "rancunier": 0.0},
			"aime": {"carte_postale": 2.5, "croissant": 2.0, "chocolat_chaud": 2.0}, "deteste": {"boite_a_rien": -1.0},
			"repliques": {
				"accueil": [
					L("OYEZ, OYEZ ! La Crête-Perdue est revenue ! … C'est toi ? C'est toi ! Formidable : j'ai crié la nouvelle avant de la vérifier, et elle était vraie. Sorbet, crieur du quartier. Je crie les nouvelles. Et les vieilles, quand il n'y en a pas de nouvelles.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Une nouvelle pour toi : tu es revenu ! … Ah, tu le savais. C'est le problème des nouvelles.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("OYEZ ! Sorbet est de bonne humeur ! Fin de l'annonce !", {}, "rire")],
				"lui": [
					L("Crieur, c'est un vrai métier. Il faut une voix, de la mémoire, et ne jamais avoir honte. J'ai les trois. Surtout la troisième.", {}),
					L("Je suis allé crier une nouvelle chez les Nyctals, une fois. Ils m'ont demandé de chuchoter. J'ai crié « D'ACCORD ». Ils ne m'ont plus jamais invité.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("OYEZ ! Les nouvelles du jour ! Fondue a sorti ses beignets ! Glagla a froid ! Les Grelottins gloussent sous la Glacière ! … Ce sont les nouvelles d'hier. Ce sont aussi celles de demain.", {}),
					L("OYEZ ! Ce soir, concert des Engelures ! Comme hier ! Comme demain ! On ne se lasse pas d'une bonne nouvelle !", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [
					L("OYEZ ! Une rumeur ! Grêlon dégèle la grille de la Glacière, un peu chaque matin, à l'eau tiède. Il dit qu'un jour il faudra bien y descendre. Qui ? Mystère ! Fin de la rumeur !", {"pas_trouve": "glaciere_ouverte"}),
					L("OYEZ, OYEZ ! La grille de la Glacière est ouverte ! Au chocolat ! Les Grelottins sont furieux ! … Fin de l'annonce. Ah si : Fondue augmente ses prix.", {"a_trouve": "glaciere_ouverte", "pas_trouve": "glaciere_etage1"}, "rire"),
					L("OYEZ ! Le premier étage de la Glacière est propre ! Les caisses rangées ! Les Grelottins qui boudent ! Et qui a fait ça ? {surnom} ! … Je crie ton nom depuis ce matin. Je n'ai plus de voix. JE N'AI PLUS DE VOIX !", {"a_trouve": "glaciere_etage1", "pas_trouve": "glaciere_chef"}, "rire"),
					L("OYEZ, OYEZ ! Gros-Grelot a rendu les bonnets ! TOUS les bonnets ! Glagla en porte cinq ! Les Grelottins promettent d'arrêter les farces ! … Presque. Fin de l'annonce !", {"a_trouve": "glaciere_chef"}, "rire"),
				],
				"interpelle": [L("OYEZ ! Toi, là ! Approche, j'ai une nouvelle !", {"visites_max": 0}, "salut"), L("OYEZ, {surnom} ! Une nouvelle toute fraîche !", {"visites_min": 1})],
			}},
	]
