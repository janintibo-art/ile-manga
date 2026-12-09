extends RefCounted
## V262 : les habitants des monuments de Haute-Gelée (planete_v222/monuments_v262.gd), en plus des Dignitaires
## (blobs_habitants_v257.gd) et des habitants des quartiers (blobs_capitale_v261.gd) :
##  - Maître Calisson, le conservateur du musée de la dynastie ;
##  - Dame Bergamote, la doyenne de l'Académie royale ;
##  - Maître Nonnette, le directeur de l'Opéra de la Gelée (il dirige l'orchestre, qu'on ne voit jamais) ;
##  - Anis, la cartographe de l'Académie.
## Tous sont des adultes. Ils parlent de ce qui vient d'ouvrir (l'Opéra, le musée, l'Académie et son
## observatoire), de la relève et de la fête (V263), de ce qui se prépare (le Port des Nuages, les
## ambassades) et du petit œil peint sur tous les portraits des rois.

const Azur = preload("res://scripts/pnj/azur_habitants_v56.gd")

const BLEU_ROI := [0.2, 0.22, 0.72]
const EMERAUDE := [0.1, 0.6, 0.42]
const CITRON := [0.95, 0.88, 0.3]
const NOIR := [0.1, 0.08, 0.12]
const OR := [1.0, 0.8, 0.3]
const CREME := [0.98, 0.94, 0.84]
const FRAMBOISE := [0.68, 0.14, 0.42]

## Les places que leurs agendas (et ceux des quartiers) nomment.
const SPOTS := ["avenue_1", "avenue_2", "arche", "opera_parvis_1", "opera_parvis_2", "opera_scene", "opera_scene_2", "opera_coulisse",
	"opera_fosse", "opera_foyer", "opera_foyer_2", "opera_fauteuil_1", "opera_fauteuil_2", "opera_fauteuil_3", "opera_fauteuil_4",
	"opera_fauteuil_5", "opera_fauteuil_6", "musee_parvis", "musee_accueil", "musee_galerie", "musee_galerie_2", "musee_toile",
	"musee_statue", "musee_banc_1", "musee_banc_2", "musee_bureau", "academie_parvis", "academie_vestibule", "academie_lecture",
	"academie_lecture_2", "academie_carte", "academie_classe", "academie_eleve_1", "academie_eleve_2", "observatoire",
	"observatoire_terrasse"]


static func L(t: String, si: Dictionary = {}, geste: String = "") -> Dictionary:
	return Azur.L(t, si, geste)


static func _all() -> Array:
	return [
		{"id": "calisson", "nom": "Maître Calisson", "titre": "conservateur du musée de la dynastie",
			"agenda": [[8, 12, "musee_accueil"], [12, 14, "avenue_2"], [14, 19, "musee_galerie"], [19, 22, "musee_statue"], [22, 3, "fete_15"], [3, 8, "musee_bureau"]],
			"blob": {"couleur": CREME, "rayon": 0.6, "haut": 1.16, "chapeau": "perruque", "paupieres": 0.5, "monocle": true, "noeud": true, "accent": BLEU_ROI},
			"humeur_base": 0.6, "traits": {"bavard": 0.8, "humour": 0.4, "curiosite": 0.7, "susceptible": 0.6, "rancunier": 0.2},
			"aime": {"perle": 2.0, "bulle_souvenir": 1.5, "catalogue_dynastie": 1.0}, "deteste": {"vieille_botte": -0.8, "caillou": -0.4},
			"boutique": {"vend": {"catalogue_dynastie": 8}, "achete": {}},
			"repliques": {
				"accueil": [
					L("Bienvenue au musée de la dynastie. Ne touchez à rien, ne secouez rien, et parlez bas : les rois dorment. Enfin, leurs portraits. Maître Calisson, conservateur.", {"visites_max": 0}, "salut"),
					L("{surnom}, notre visiteur le plus assidu. Vous êtes aussi le seul, mais l'assiduité, ça compte.", {"visites_min": 1}),
				],
				"humeur": [L("Comblé. Quatorze rois, quatre vitrines, une statue et une toile pas finie. Un conservateur ne peut pas rêver mieux. Sauf d'une quinzième vitrine.", {})],
				"lui": [
					L("Les portraits d'ici sont les originaux, peints du vivant de chaque roi. Ceux du palais sont des copies de Fondant. Il ne l'avoue pas, mais il a copié jusqu'au petit œil.", {}),
					L("Le petit œil, en haut à gauche… Il est sur tous les originaux. Même sur celui de Gloup Ier, qui a des siècles. Fondant ne l'a pas inventé. Personne ne sait qui l'a peint le premier.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("L'avenue des Processions relie la place au cercle de lumière. Quatorze rois la gardent, sept de chaque côté. Les jours de fête, on la remonte en cortège, au pas, sans secouer.", {}),
					L("Le musée, l'Opéra, l'Académie : tout a été inauguré la même semaine. Le roi a dit « Gloup » trois fois. Un record.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [
					L("Gloup XII a arrêté la Flotte des Nuages. « Il avait ses raisons », dit la plaque. J'ai cherché ses raisons dans toutes nos archives. Il y a une page arrachée. Une seule.", {"pas_trouve": "port_nuages"}),
					L("La page arrachée est revenue ! Gloup XII avait fermé le port à la demande des Anciens. Je l'ai recollée dans le livre, avec une note : « Il avait ses raisons. Elles étaient bonnes. »", {"a_trouve": "port_nuages"}),
					L("La relève de la garde remonte l'avenue deux fois par jour, à dix heures et à seize heures, entre les quatorze rois. Ils ont l'air d'approuver. Ils ont toujours l'air d'approuver : ils sont en or.", {}, "rire"),
					L("Vous êtes descendu sous le palais. Alors vous savez qui a peint le petit œil. Ne me le dites pas : un conservateur doit garder ses mystères. Ça fait venir les visiteurs.", {"a_trouve": "salle_anciens"}),
				],
				"boutique": [L("Le catalogue du musée : les quatorze rois, leurs portraits, leurs plaques, et quelques notes de ma main. Huit pièces. Vous en avez {pieces}.", {})],
				"interpelle": [L("Parlez bas ! … Merci.", {"visites_max": 0}), L("{surnom} ! Gloup VII vous regarde. Enfin, d'un œil.", {"visites_min": 1}, "rire")],
			}},
		{"id": "bergamote", "nom": "Dame Bergamote", "titre": "doyenne de l'Académie royale",
			"agenda": [[8, 10, "academie_vestibule"], [10, 13, "academie_classe"], [13, 15, "academie_parvis"], [15, 18, "academie_classe"], [18, 20, "avenue_1"], [20, 22, "opera_fauteuil_4"], [22, 3, "fete_16"], [3, 8, "academie_vestibule"]],
			"blob": {"couleur": EMERAUDE, "rayon": 0.62, "haut": 1.18, "chapeau": "toque", "paupieres": 0.45, "lunettes": true, "cape": true, "hermine": true, "accent": BLEU_ROI},
			"humeur_base": 0.6, "traits": {"bavard": 0.7, "humour": 0.5, "curiosite": 0.95, "susceptible": 0.5, "rancunier": 0.3},
			"aime": {"eclat_cristal": 2.0, "champignon_lune": 1.5, "perle": 1.5, "carte_ciel": 1.0}, "deteste": {"vieille_botte": -0.6},
			"boutique": {"vend": {"carte_ciel": 12}, "achete": {"eclat_cristal": 6, "champignon_lune": 3}},
			"repliques": {
				"accueil": [
					L("Ah, un esprit curieux ! Dame Bergamote, doyenne de l'Académie royale. Asseyez-vous. Non, pas là, c'est la chaise de Gloup IX. Elle est historique et elle grince.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Vous revenez à l'Académie. C'est le début du savoir : revenir.", {"visites_min": 1}),
				],
				"humeur": [L("Studieuse. J'ai trois cours aujourd'hui, une réunion de doyenne avec moi-même, et une question à laquelle personne n'a répondu : pourquoi Haute-Gelée ne tombe-t-elle pas ?", {})],
				"lui": [
					L("Notre Académie enseigne tout : l'astronomie, la cartographie, la poésie, la gelée appliquée. Sauf la danse. Guimauve dit que ça ne s'enseigne pas. Ça se tremble.", {}),
					L("J'ai donné la coupole à Dragée. « Amatrice », disaient les autres. Elle connaît quatre mille étoiles par leur prénom. Les autres en connaissent trois, par leur numéro.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("De la terrasse de l'observatoire, on voit les trois quartiers, l'avenue, le palais et tout le Dessous. Montez la rampe. Doucement : elle tourne, et vous aussi.", {}),
					L("Il y a des livres sur chaque ville d'en bas, dans notre bibliothèque. Personne ici n'y est jamais allé. On les a écrits quand même. Avec beaucoup d'imagination.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [
					L("Sur le tableau de la salle de cours, quelqu'un a répondu à ma question : « Parce qu'on la tient. » Ce n'est pas l'écriture d'un élève. Ce n'est l'écriture de personne que je connaisse.", {}),
					L("Si les ambassades d'en bas ouvrent, je voudrais un Givré à l'Académie, pour le cours sur le froid, et une Trogne, pour le cours sur la soupe.", {"pas_trouve": "port_nuages"}, "rire"),
					L("Le Givré de l'ambassade a fait un cours sur le froid à l'Académie. Tous les élèves ont attrapé un rhume. C'est un cours très réussi.", {"a_trouve": "port_nuages"}, "rire"),
					L("Vous avez vu les Anciens. Je le vois à votre façon de regarder le plafond. Alors je vous le demande, d'esprit curieux à esprit curieux : est-ce eux qui tiennent l'île ?", {"a_trouve": "salle_anciens"}),
				],
				"boutique": [L("La carte du ciel d'Ysmara, dessinée à l'observatoire : les étoiles, les deux soleils, et un petit point bleu. Douze pièces. Vous en avez {pieces}.", {})],
				"interpelle": [L("Vous ! Une question : combien pèse un nuage ? … Réfléchissez-y.", {"visites_max": 0}), L("{surnom} ! J'ai une nouvelle question pour vous.", {"visites_min": 1})],
			}},
		{"id": "nonnette", "nom": "Maître Nonnette", "titre": "directeur de l'Opéra de la Gelée",
			"agenda": [[10, 14, "opera_fosse"], [14, 18, "opera_foyer"], [18, 20, "opera_parvis_1"], [20, 22, "opera_fosse"], [22, 3, "kiosque_chef"], [3, 10, "opera_foyer_2"]],
			"blob": {"couleur": NOIR, "rayon": 0.58, "haut": 1.2, "chapeau": "haut_de_forme", "paupieres": 0.4, "noeud": true, "fraise": true, "accent": OR},
			"humeur_base": 0.65, "traits": {"bavard": 0.85, "humour": 0.6, "curiosite": 0.4, "susceptible": 0.8, "rancunier": 0.3},
			"aime": {"gateau_lune": 2.0, "perle": 1.5, "bonbon_nuage": 1.5}, "deteste": {"caillou": -0.6, "vieille_botte": -0.6},
			"repliques": {
				"accueil": [
					L("Bienvenue à l'Opéra de la Gelée ! Maître Nonnette, directeur, chef d'orchestre, et souffleur quand il le faut. L'orchestre ? Il est dans la fosse. On ne le voit pas, mais il existe. On l'entend, parfois.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Vous avez votre place pour ce soir ? Vingt heures. Ne soyez pas en retard : Dame Praline ne commence jamais à l'heure, mais elle remarque ceux qui arrivent après elle.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Fébrile. Un opéra tout neuf, un lustre de gelée, une cantatrice qui a attendu quarante ans. Si quelque chose tremble ce soir, j'aimerais que ce soit le public.", {})],
				"lui": [
					L("Le lustre a été coulé par Maître Gélatine en une nuit : quatre-vingts gouttes de gelée bleue. Au contre-ut de Dame Praline, elles tintent toutes ensemble. Nous l'avons découvert à la première répétition. Nous avons eu très peur.", {}),
					L("Les loges sont réservées aux Dignitaires. Ils y bavardent pendant les airs. Lady Glycérine a demandé une loge face à la scène. Il n'y en a pas : la scène, c'est en face.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("L'Opéra regarde l'avenue des Processions, et le musée lui répond, en face. Les jours de fête, le cortège passe entre les deux. On ouvre les portes et la musique sort dans la rue.", {}),
					L("Le décor peint, au fond de la scène, c'est le ciel de Haute-Gelée, deux soleils et une île rose. Fondant l'a peint en une semaine. Il dit que c'est l'œuvre dont il est le moins fier, et c'est celle que tout le monde regarde.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Chaque soir, après l'Opéra, je dirige la fanfare au kiosque, sur la place. Guimauve veut que tout le monde tremble en cadence. Moi, je veux juste que personne ne s'assoie sur le tuba.", {}, "rire"),
					L("Le roi n'est pas venu à l'inauguration : il ne quitte pas son trône. Alors nous irons jouer au palais. La salle du trône a une bonne acoustique, paraît-il. Elle est ronde, comme la nôtre.", {}),
					L("Le soir de la première, une loge du deuxième rang est restée vide, et pourtant les rideaux ont bougé pendant tout l'air de Dame Praline. Je n'ai rien dit. Un directeur ne dit rien.", {"a_trouve": "secret_blobs", "pas_trouve": "pot_anciens"}),
					L("Les rideaux de la loge vide bougent toujours pendant l'air de Dame Praline. Maintenant, je laisse une goutte de gelée sur l'appui. À l'entracte, elle a disparu.", {"a_trouve": "pot_anciens"}),
				],
				"interpelle": [L("Silence dans la salle ! … Ah, c'est vous. Pardon.", {"visites_max": 0}), L("{surnom} ! Ce soir, Dame Praline ! Vingt heures !", {"visites_min": 1})],
			}},
		{"id": "anis", "nom": "Anis", "titre": "cartographe de l'Académie royale",
			"agenda": [[9, 13, "academie_carte"], [13, 15, "belvedere_2"], [15, 19, "academie_eleve_1"], [19, 22, "arche"], [22, 3, "fete_17"], [3, 9, "academie_carte"]],
			"blob": {"couleur": CITRON, "rayon": 0.55, "haut": 1.08, "chapeau": "beret", "paupieres": 0.3, "lunettes": true, "tablier": true, "accent": FRAMBOISE},
			"humeur_base": 0.7, "traits": {"bavard": 0.75, "humour": 0.7, "curiosite": 0.9, "susceptible": 0.3, "rancunier": 0.1},
			"aime": {"carte_postale": 2.0, "eclat_cristal": 1.5, "champignon_lune": 1.0}, "deteste": {"vieille_botte": -0.5},
			"repliques": {
				"accueil": [
					L("Bonjour ! Anis, cartographe de l'Académie. Je dessine les cartes d'Ysmara. Toutes. Sans jamais être descendue. Vous, vous êtes allé en bas ! Ne bougez pas, j'ai des questions.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Alors, Grouillebourg, c'est plutôt carré ou plutôt rond ? J'ai dessiné les deux, au cas où.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Penchée sur mes cartes, comme toujours. Une carte, c'est un monde qu'on peut plier. Le vrai, on ne peut pas. J'ai essayé.", {})],
				"lui": [
					L("La grande carte de la bibliothèque, c'est moi. J'ai mis Haute-Gelée au milieu, sur un fil. Dame Bergamote dit qu'il n'y a pas de fil. Je dis que c'est une convention.", {}),
					L("Gloup IV a dessiné la première carte du Dessous, au retour de son voyage. Quatre villes, chacune marquée d'un petit œil. J'ai recopié les villes. Pas les yeux. Ils me regardaient.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Haute-Gelée, de haut, a la forme d'une goutte. Si, si. Avec les trois quartiers autour, on dirait une goutte entourée de trois petites. J'ai fait la carte. Elle est très jolie.", {}),
					L("L'avenue des Processions va droit du nord au sud, du palais au cercle de lumière. C'est la seule ligne droite de toute l'île. Tout le reste est rond. C'est reposant, les ronds.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Si le Port des Nuages rouvre, je partirai avec la première bulle volante. Une cartographe qui n'a jamais vu ce qu'elle dessine, c'est comme un poète qui n'a jamais rimé. Meringue me comprend.", {"pas_trouve": "port_nuages"}),
					L("J'ai pris la bulle pour Vertige ! J'ai vu ce que je dessine depuis toujours. C'est plus grand que sur ma carte. Et ça penche moins.", {"a_trouve": "port_nuages"}, "rire"),
					L("L'Amiral Nougat garde de vieilles cartes de la Flotte, avec des routes dans le ciel. Il ne veut pas me les prêter. Il dit qu'elles sont « confidentielles ». Pour qui ?", {}),
					L("Vous connaissez le secret des Blobs. Alors, dites-moi juste une chose : sur ma carte, faut-il dessiner les yeux ? … Votre silence est une réponse.", {"a_trouve": "secret_blobs"}),
				],
				"interpelle": [L("Vous venez d'en bas ? Ne partez pas !", {"visites_max": 0}), L("{surnom} ! J'ai refait la carte de Vertige. Elle penche moins.", {"visites_min": 1})],
			}},
	]
