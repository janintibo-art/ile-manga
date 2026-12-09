extends RefCounted
## V261 : les habitants des trois quartiers de la capitale des Blobs (planete_v222/quartiers_v261.gd), en plus des
## Dignitaires de la ville (blobs_habitants_v257.gd, qui les ajoute à sa liste) :
##  - le Quartier des Bulles : Dame Praline (l'ancienne cantatrice), Maître Caramel (l'allumeur de réverbères),
##    Meringue (la poétesse de la cour), l'Amiral Nougat (la Flotte des Nuages, à la retraite), Fondant (le
##    peintre des portraits du palais), Guimauve (le maître à danser), Dragée (l'astronome), Sirop (le
##    fontainier) ;
##  - le Quartier du Marché, à la Halle de la Gelée : Dame Cassonade (les fruits des nuages), Pistache (les
##    bonbons), Chantilly (les gelées), Tapioca (les souvenirs) ; et deux marchandes qui logent chez les
##    Artisans : Réglisse (les bijoux), Muscade (les choses d'en bas) ;
##  - le Quartier des Artisans : Maître Gélatine (la Gelière royale), Sucre-d'Orge (l'Atelier des Bulles), Dame
##    Velours (les Capes de Velours), Grenadine (la porteuse : elle est partout).
## Tous sont des adultes. Ils parlent de la grande fête (V263, chaque nuit sur la place) et annoncent ce que la capitale attend encore : le Port des Nuages et
## les ambassades d'en bas. V262 : l'Opéra, le musée et l'Académie sont ouverts (monuments_v262.gd) ; leurs
## répliques et leurs journées en tiennent compte (Dame Praline chante le soir, Dragée monte à la coupole…).

const Azur = preload("res://scripts/pnj/azur_habitants_v56.gd")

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
const OR := [1.0, 0.8, 0.3]
const CREME := [0.98, 0.94, 0.84]
const AMBRE := [0.95, 0.62, 0.28]
const FRAMBOISE := [0.68, 0.14, 0.42]
const CANNELLE := [0.62, 0.38, 0.22]

## Les places que leurs agendas nomment (en plus de celles de la ville).
const SPOTS := ["bulles_fontaine_1", "bulles_fontaine_2", "bulles_fontaine_3", "bulles_fontaine_4", "bulles_banc_1", "bulles_banc_2",
	"bulles_banc_3", "bulles_banc_4", "bulles_rue_1", "bulles_rue_2", "bulles_rue_3", "marche_etal_1", "marche_etal_2", "marche_etal_3",
	"marche_etal_4", "marche_etal_5", "marche_etal_6", "marche_allee_1", "marche_allee_2", "marche_allee_3", "marche_allee_4",
	"marche_parvis_1", "marche_parvis_2", "artisans_place_1", "artisans_place_2", "artisans_place_3", "artisans_cour_1", "geliere",
	"geliere_2", "atelier_bulles", "atelier_bulles_2", "capes", "capes_2", "pont_bulles", "pont_marche", "pont_artisans"]


static func L(t: String, si: Dictionary = {}, geste: String = "") -> Dictionary:
	return Azur.L(t, si, geste)


static func _all() -> Array:
	return [
		# ================================================================ le Quartier des Bulles
		{"id": "praline", "nom": "Dame Praline", "titre": "cantatrice de l'Opéra de la Gelée",
			"agenda": [[9, 12, "bulles_fontaine_1"], [12, 14, "marche_allee_1"], [14, 18, "opera_scene"], [18, 20, ["bulles_banc_1", "opera_foyer"]], [20, 22, "opera_scene"], [22, 3, "fete_1"], [3, 9, "maison"]],
			"blob": {"couleur": ROSE, "rayon": 0.64, "haut": 1.14, "chapeau": "aucun", "paupieres": 0.35, "noeud": true, "fraise": true, "accent": OR},
			"humeur_base": 0.6, "traits": {"bavard": 0.9, "humour": 0.6, "curiosite": 0.5, "susceptible": 0.7, "rancunier": 0.3},
			"aime": {"perle": 2.5, "gateau_lune": 2.0, "bulle_souvenir": 2.0, "fleur_lune": 1.5}, "deteste": {"caillou": -0.5, "vieille_botte": -0.6},
			"repliques": {
				"accueil": [
					L("Oh ! Un public ! Enfin. Dame Praline, première voix de la cour pendant quarante saisons. Vous avez peut-être entendu parler de mon contre-ut ? Non ? On l'entendait jusqu'au Dessous, pourtant.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Revenez-vous pour mes vocalises ? Elles commencent à neuf heures, au bord de la fontaine. Les bulles éclatent en mesure.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Ma voix est en pleine forme. Mes oreilles un peu moins : les bulles de Sirop éclatent en ré bémol, et rien n'est plus agaçant que le ré bémol.", {})],
				"lui": [
					L("J'ai chanté pour Gloup XII, pour Gloup XIII, et pour notre roi actuel, le jour de son couronnement. Il a dit « Gloup ». C'est le plus beau compliment qu'on m'ait fait.", {}),
					L("Quarante ans sans scène. On m'avait promis un opéra. Il est là, enfin, sur l'avenue des Processions, avec un lustre de gelée qui tinte à mon contre-ut. J'ai attendu. J'étais patiente. Je suis une gelée.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Le Quartier des Bulles, c'est le quartier des artistes. Le peintre, la poétesse, le maître à danser, et moi. Les autres habitent ici aussi, mais ils ne le savent pas.", {}),
					L("Les trois quartiers flottent autour de la grande île comme des choristes autour d'une soliste. Je trouve la comparaison très juste.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [
					L("Ce soir, à vingt heures, je chante à l'Opéra de la Gelée. « L'Air de la Goutte », en entier. Venez. Asseyez-vous près de l'allée : au contre-ut, il vaut mieux pouvoir sortir vite.", {}, "rire"),
					L("Guimauve prépare une danse pour la grande fête. Il me demande de chanter dessus. Je lui ai répondu : « Dansez sur moi, et je ne réponds de rien. »", {}, "rire"),
					L("Vous êtes entré au palais ! Avez-vous vu le roi ? A-t-il fredonné ? Il fredonnait mes airs, autrefois, sur son trône. Faux, mais avec cœur.", {"a_trouve": "palais_blobs"}),
				],
				"interpelle": [L("Vous ! Do, ré, mi ! … Non ? Personne ne répond jamais. Le public d'aujourd'hui.", {"visites_max": 0}, "rire"), L("{surnom} ! Écoutez cette note.", {"visites_min": 1})],
			}},
		{"id": "caramel", "nom": "Maître Caramel", "titre": "allumeur de réverbères de Haute-Gelée",
			"agenda": [[10, 16, "bulles_rue_1"], [16, 18, "marche_parvis_1"], [18, 21, ["pont_bulles", "pont_marche", "pont_artisans", "rue_spot_2", "rue_spot_5", "avenue_1", "arche"]], [21, 3, "place_banc_3"], [3, 10, "maison"]],
			"blob": {"couleur": MIEL, "rayon": 0.58, "haut": 1.2, "chapeau": "casquette", "paupieres": 0.45, "lunettes": true, "medaille": true},
			"humeur_base": 0.5, "traits": {"bavard": 0.6, "humour": 0.6, "curiosite": 0.4, "susceptible": 0.3, "rancunier": 0.2},
			"aime": {"lanterne_fee": 3.0, "miel": 2.0, "gateau_lune": 1.5}, "deteste": {"vieille_botte": -0.4},
			"repliques": {
				"accueil": [
					L("Maître Caramel, allumeur de réverbères. Cent soixante-trois réverbères, trois ponts, une halle. Tous les soirs. Je les connais par leur prénom.", {"visites_max": 0}, "salut"),
					L("Ah, {surnom}. Vous tombez bien : il me reste quarante réverbères avant la nuit. Vous n'êtes pas un réverbère, mais vous éclairez la conversation.", {"visites_min": 1}),
				],
				"humeur": [L("Content. Le soir, quand le dernier réverbère s'allume, toute la capitale se met à briller. Et personne ne sait que c'est moi. C'est ça, le métier.", {})],
				"lui": [
					L("Mon père allumait les réverbères avant moi. Il y en avait douze. Puis on a bâti les quartiers, les ponts, la Halle… Je ne me plains pas. Je marche beaucoup. C'est bon pour la gelée.", {}),
					L("Mes réverbères ont des prénoms : Albert, Bertille, Clothilde… Le numéro quatre-vingt-sept s'appelle Gloup, comme le roi. Il clignote quand on dit du mal de lui.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Les trois ponts, la nuit, c'est mon chef-d'œuvre. Les réverbères se reflètent dans la gelée des parapets. D'en bas, on croirait trois rivières de lumière accrochées au ciel.", {}),
					L("D'en bas, on voit nos lumières, le soir. Ils croient que ce sont des étoiles qui volent bas. On ne les détrompe pas.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Avec l'Opéra, le musée, l'Académie et l'avenue des Processions, j'ai quarante réverbères de plus. J'ai dû leur trouver des prénoms. L'Arche a eu le plus beau : Majestueuse.", {}),
					L("Le réverbère quatre-vingt-sept a clignoté toute la nuit, la semaine dernière. Quelqu'un a dû dire du mal du roi. Je soupçonne Lady Glycérine. Elle dit du mal de tout le monde, mais avec tant de grâce.", {}, "rire"),
				],
				"interpelle": [L("Attention, l'échelle ! … Pardon. Bonsoir.", {}), L("{surnom} ! Vous n'auriez pas vu passer une flamme ? J'en ai perdu une.", {"visites_min": 1}, "rire")],
			}},
		{"id": "meringue", "nom": "Meringue", "titre": "poétesse de la cour",
			"agenda": [[8, 11, "bulles_banc_2"], [11, 13, "bibliotheque_2"], [13, 17, "academie_lecture"], [17, 20, "bulles_fontaine_2"], [20, 22, "opera_fauteuil_1"], [22, 3, "fete_2"], [3, 8, "maison"]],
			"blob": {"couleur": LILAS, "rayon": 0.55, "haut": 1.08, "chapeau": "beret", "paupieres": 0.55, "noeud": true},
			"humeur_base": 0.45, "traits": {"bavard": 0.7, "humour": 0.5, "curiosite": 0.8, "susceptible": 0.8, "rancunier": 0.2},
			"aime": {"fleur_lune": 2.5, "carte_postale": 2.0, "plume_corbeau": 1.5}, "deteste": {"caillou": -0.3},
			"repliques": {
				"accueil": [
					L("Chut… je cherche une rime. Meringue, poétesse de la cour. Vous savez ce qui rime avec « Gloup » ? Rien. Rien ne rime avec Gloup. C'est tout le drame de ma vie.", {"visites_max": 0}),
					L("{surnom} ! J'ai trouvé une rime ! « Loupe ». Le roi n'a pas aimé. « Soupe » non plus. Je cherche encore.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Inspirée. Ce matin, la brume du Dessous avait la couleur d'un regret qui sourit. Je l'ai notée. Je ne sais pas encore ce que ça veut dire.", {})],
				"lui": [
					L("J'écris une ode au roi chaque année, pour son anniversaire. Elle fait quatre cents vers. Il en écoute deux, puis il dit « Gloup ». C'est une critique très complète.", {}),
					L("Mon plus beau poème, c'est un poème sur le Dessous. Je ne l'ai jamais lu à la cour. Ici, on n'aime pas trop qu'on trouve le Dessous beau.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Haute-Gelée en vers : « Elle flotte, et nous avec, / Fière comme un œuf sur un bec. » … Je travaille encore la deuxième ligne.", {}, "rire"),
					L("Les ponts, c'est une idée de poète : relier ce qui flotte à ce qui flotte. Les ingénieurs ont dit que c'était impossible. Les ingénieurs ne lisent pas de poésie.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("L'Académie royale a enfin une salle de lecture. J'y vais tous les après-midi. Il y a un livre de neuf cents pages sur une seule loi. Je l'ai trouvé trop court.", {}),
					L("On dit que vous avez parlé aux Anciens. Les vrais. Est-ce qu'ils aiment la poésie ? Non, ne répondez pas. Je ne veux pas savoir. Si c'est non, je ne m'en remettrai pas.", {"a_trouve": "secret_blobs"}),
				],
				"interpelle": [L("Vous, là ! Un mot qui rime avec Gloup ?", {}), L("{surnom}, j'ai écrit sur vous. Trois vers. Ils sont très flatteurs. Enfin, deux.", {"visites_min": 2}, "rire")],
			}},
		{"id": "nougat", "nom": "l'Amiral Nougat", "court": "l'Amiral Nougat", "titre": "amiral de la Flotte des Nuages (à la retraite)",
			"agenda": [[7, 12, "pont_bulles"], [12, 14, "marche_allee_2"], [14, 19, "belvedere_3"], [19, 20, "bulles_banc_3"], [20, 22, "opera_fauteuil_2"], [22, 3, "fete_3"], [3, 7, "maison"]],
			"blob": {"couleur": BLEU_ROI, "rayon": 0.66, "haut": 1.25, "chapeau": "haut_de_forme", "paupieres": 0.5, "monocle": true, "medaille": true, "accent": OR},
			"humeur_base": 0.45, "traits": {"bavard": 0.8, "humour": 0.5, "curiosite": 0.5, "susceptible": 0.5, "rancunier": 0.4},
			"aime": {"boussole": 3.0, "perle": 1.5, "gateau_lune": 1.5}, "deteste": {"vieille_botte": -0.5},
			"repliques": {
				"accueil": [
					L("Garde-à-vous ! … Repos. L'Amiral Nougat, de la Flotte des Nuages. À la retraite, mais l'œil toujours sur l'horizon. Vous avez la démarche de quelqu'un qui vient de loin. De très bas, même.", {"visites_max": 0}, "salut"),
					L("{surnom}, matelot ! Le vent est bon aujourd'hui. Pour les bulles, je veux dire.", {"visites_min": 1}),
				],
				"humeur": [L("Le ciel est dégagé. Un temps à faire sortir la flotte. Hélas, il n'y a plus de flotte. Juste moi, sur mon pont, tous les matins.", {})],
				"lui": [
					L("J'ai commandé douze bulles volantes. De grandes bulles de gelée, avec une nacelle dessous. On descendait au Dessous, on remontait chargés de fruits, de cristaux, de nouvelles. C'était le bon temps.", {}),
					L("Pourquoi la flotte s'est arrêtée ? Ordre du palais. On n'a jamais su pourquoi. Moi, je crois que quelqu'un, très haut ou très bas, n'aimait pas qu'on fasse des allers et retours.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("De mon pont, je vois les trois quartiers, le palais, le Dessous tout entier. Un amiral sans flotte, c'est un homme qui regarde très loin.", {}),
					L("Le vieux Port des Nuages est au bord de l'île, sous les ronces de nuage. Un jour, on le rouvrira. Les bulles volantes reviendront. Je serai le premier à bord.", {"sujet_min": ["ile", 1], "pas_trouve": "port_nuages"}),
					L("Capitaine du Port des Nuages, à mon âge ! Je surveille les départs depuis la capitainerie. Les bulles partent à l'heure. Enfin, à l'heure des bulles : quand elles sont prêtes.", {"a_trouve": "port_nuages"}, "rire"),
				],
				"rumeur": [
					L("On dit que le roi pense à rouvrir le Port des Nuages, et même à recevoir des ambassadeurs d'en bas. Des Givrés au palais ! Des Trognes à la Halle ! Ça va secouer la gelée.", {"pas_trouve": "port_nuages"}),
					L("Les quatre ambassadeurs sont arrivés par les premières bulles. Le Givré a salué tout le monde. La Trogne a salué le buffet.", {"a_trouve": "port_nuages"}, "rire"),
					L("Muscade vend des choses d'en bas, à la Halle. Comment les fait-elle monter, sans flotte ? Je pose la question. Personne ne répond. Ici, c'est souvent la réponse.", {}),
					L("Vous passez par les miroirs, maintenant ? Pfff. De mon temps, on prenait la bulle, avec le vent dans la figure. C'était plus long, mais c'était un voyage.", {"a_trouve": "secret_blobs"}, "rire"),
				],
				"interpelle": [L("Moussaillon ! Oui, vous !", {"visites_max": 0}), L("{surnom} ! À l'abordage ! … Pardon, l'habitude.", {"visites_min": 1}, "rire")],
			}},
		{"id": "fondant", "nom": "Fondant", "titre": "peintre de la cour",
			"agenda": [[9, 13, "musee_toile"], [13, 17, ["jardin_3", "cascade_2", "bulles_rue_2"]], [17, 22, "bulles_fontaine_3"], [22, 3, "fete_4"], [3, 9, "maison"]],
			"blob": {"couleur": TURQUOISE, "rayon": 0.57, "haut": 1.12, "chapeau": "beret", "paupieres": 0.4, "tablier": true, "lunettes": true},
			"humeur_base": 0.55, "traits": {"bavard": 0.6, "humour": 0.7, "curiosite": 0.7, "susceptible": 0.5, "rancunier": 0.1},
			"aime": {"fleur_lune": 2.0, "carte_postale": 2.0, "eclat_cristal": 1.5}, "deteste": {"caillou": -0.4},
			"repliques": {
				"accueil": [
					L("Ne bougez pas ! … Si, bougez, je plaisante. Fondant, peintre de la cour. Vous avez une tête intéressante. Pas jolie, intéressante. C'est mieux, en peinture.", {"visites_max": 0}, "rire"),
					L("{surnom} ! J'ai fait un croquis de vous, l'autre jour. De dos. Vous avez un dos très expressif.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("La lumière est belle, ce matin. Trop belle : elle fond sur la toile avant que je la peigne. C'est le problème quand on peint en gelée.", {})],
				"lui": [
					L("C'est moi qui ai peint les quatre portraits du palais : Gloup Ier, VII, XI et XIII. De mémoire, d'après les gravures. Gloup VII avait un œil plus grand que l'autre. Je l'ai peint tel quel. Il paraît qu'il me remercie, de là où il est.", {}),
					L("Dans le coin de chaque portrait, j'ai peint un petit œil. On me l'a demandé. Qui ? Une lettre, sans signature, avec un sceau en forme d'œil. Je n'ai pas posé de question. Un peintre ne pose pas de questions : il regarde.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Je peins la capitale depuis les ponts. D'un pont, on voit un quartier entier en un seul regard. C'est pour ça que j'aime les ponts : ils cadrent.", {}),
					L("Les couleurs, ici : pastel pour les maisons, or pour le pouvoir, et le bleu du Dessous tout autour. Je n'ai jamais eu besoin d'un autre tube.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("La Grande Toile, au musée de la dynastie : tous les Gloup en rang, du premier au quatorzième. J'en suis au huitième. Les autres sont au fusain. Il me faudra beaucoup de jaune, et un peu de courage.", {}),
					L("Vous êtes descendu sous le palais, vous. Ça se voit : vous avez le regard de quelqu'un qu'on a peint sans le lui dire. Ne vous inquiétez pas, ça passe.", {"a_trouve": "salle_anciens"}),
				],
				"interpelle": [L("Restez là, la lumière vous va bien !", {}), L("{surnom} ! Un profil, juste un profil !", {"visites_min": 1})],
			}},
		{"id": "guimauve", "nom": "Guimauve", "titre": "maître à danser de la cour",
			"agenda": [[9, 12, "fontaine_5"], [12, 14, "marche_allee_3"], [14, 18, "opera_scene_2"], [18, 20, ["place_banc_4", "bulles_fontaine_4"]], [20, 22, "opera_scene_2"], [22, 3, "fete_5"], [3, 9, "maison"]],
			"blob": {"couleur": [1.0, 0.62, 0.7], "rayon": 0.54, "haut": 1.18, "chapeau": "haut_de_forme", "paupieres": 0.3, "noeud": true, "accent": OR},
			"humeur_base": 0.75, "traits": {"bavard": 0.8, "humour": 0.8, "curiosite": 0.6, "susceptible": 0.4, "rancunier": 0.1},
			"aime": {"gateau_lune": 2.0, "bonbon_nuage": 2.5, "fleur_lune": 1.0}, "deteste": {"vieille_botte": -0.6},
			"repliques": {
				"accueil": [
					L("Et un, et deux, et trem-ble ! Bonjour ! Guimauve, maître à danser de la cour. Vous avez de très jolis pieds. Enfin, des pieds. Nous n'en avons pas, nous : nous dansons du ventre.", {"visites_max": 0}, "rire"),
					L("{surnom} ! Vous avez répété ? Non ? Je le voyais à votre démarche. Un pas, un tremblement, un pas…", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Je déborde ! J'ai inventé un pas cette nuit : le double tremblement en arrière. Personne ne peut le faire sans tomber. C'est pour ça qu'il est beau.", {})],
				"lui": [
					L("J'enseigne le Grand Tremblement, la danse de la cour. On ondule, on se balance, on frémit en mesure. Quand toute la cour le danse ensemble, l'île entière tremble un peu. Les Anciens adorent. Enfin, je suppose.", {}),
					L("Le roi ne danse pas. Il ne quitte pas son trône. Mais quand la fanfare joue, il fait un petit gloup en rythme. C'est déjà de la danse.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Les ponts sont parfaits pour danser : ils ont du ressort. Le Capitaine Gelbert dit que c'est interdit. Le Capitaine Gelbert n'a jamais dansé de sa vie, ça se voit à sa hallebarde.", {}, "rire"),
					L("Haute-Gelée est faite pour les fêtes : une place, une fontaine, trois quartiers tout autour. Et maintenant, chaque nuit, une fanfare au kiosque et des feux dans le ciel. Il ne manquait que ça.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("La grande fête, c'est chaque nuit, de dix heures du soir à trois heures, sur la place : la fanfare, les lampions, les feux dans le ciel, et le Grand Tremblement. Vous viendrez ? Il faut que vous veniez. Je vous montrerai le pas.", {}),
					L("Dame Praline veut chanter sur ma danse. Je l'adore, mais sa voix fait trembler les parapets. Quand elle chante, on danse le Grand Tremblement sans le vouloir.", {}, "rire"),
				],
				"interpelle": [L("Vous ! En mesure, s'il vous plaît !", {}, "rire"), L("{surnom} ! Un petit tremblement avec moi ?", {"visites_min": 1}, "rire")],
			}},
		{"id": "dragee", "nom": "Dragée", "titre": "astronome (amateur)",
			"agenda": [[11, 15, "bulles_banc_4"], [15, 19, "academie_lecture_2"], [19, 24, "observatoire"], [0, 3, "observatoire_terrasse"], [3, 11, "maison"]],
			"blob": {"couleur": PRUNE, "rayon": 0.55, "haut": 1.1, "chapeau": "melon", "paupieres": 0.6, "lunettes": true},
			"humeur_base": 0.4, "traits": {"bavard": 0.5, "humour": 0.4, "curiosite": 0.95, "susceptible": 0.4, "rancunier": 0.1},
			"aime": {"eclat_lune": 3.0, "eclat_cristal": 2.0, "boussole": 1.5}, "deteste": {"caillou": -0.2},
			"repliques": {
				"accueil": [
					L("Hmm ? Oh, pardon, je regardais les deux soleils. On ne doit jamais les regarder. Je les regarde quand même, avec un verre fumé. Dragée, astronome. Amateur, mais très sérieuse.", {"visites_max": 0}),
					L("{surnom}. Cette nuit, j'ai vu une étoile filer vers le Dessous. Elle est tombée du côté de Vertige. Vous n'auriez rien remarqué ?", {"visites_min": 1}),
				],
				"humeur": [L("Fatiguée. J'ai compté les étoiles toute la nuit. J'en suis à quatre mille douze. Il en reste. Beaucoup.", {})],
				"lui": [
					L("J'ai enfin une vraie lunette, dans une vraie tour : l'observatoire de l'Académie, tout en haut de la rampe. La nuit, j'y suis. Montez me voir, il y a de la place pour deux sous la coupole. Pour trois, si on respire peu.", {}),
					L("D'ici, on voit le ciel d'Ysmara comme personne : pas de brume, pas de lumières, pas d'arbres. Rien entre nous et les étoiles. Même pas les Anciens. Enfin, je crois.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Haute-Gelée flotte à quatre cent trente mètres. J'ai mesuré moi-même, avec une ficelle. Très longue, la ficelle. Le Capitaine Gelbert l'a confisquée.", {}, "rire"),
					L("Votre monde, celui d'où vous venez, je l'ai vu ! Un petit point bleu, très loin, juste après le coucher du second soleil. Il clignote un peu. Il a l'air gentil.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Dame Bergamote m'a confié la coupole. Les autres ont dit : « Elle est amatrice. » Les étoiles aussi sont amatrices. Elles brillent pour rien. Moi, je les regarde pour rien. Nous nous entendons très bien.", {}),
					L("La nuit, les Anciens regardent le Dessous. Moi, je regarde le ciel. À nous tous, on regarde à peu près tout. C'est rassurant, non ?", {"a_trouve": "secret_blobs"}),
				],
				"interpelle": [L("Pas un bruit ! … Ah, c'était une comète. Tant pis.", {}), L("{surnom}, levez les yeux. Non, plus haut.", {"visites_min": 1})],
			}},
		{"id": "sirop", "nom": "Sirop", "titre": "fontainier de Haute-Gelée",
			"agenda": [[7, 11, "bulles_fontaine_1"], [11, 13, ["cascade_1", "cascade_2", "cascade_3"]], [13, 17, "bulles_rue_3"], [17, 22, "fontaine_7"], [22, 3, "fete_6"], [3, 7, "maison"]],
			"blob": {"couleur": CIEL, "rayon": 0.6, "haut": 1.15, "chapeau": "casquette", "paupieres": 0.4, "tablier": true},
			"humeur_base": 0.6, "traits": {"bavard": 0.6, "humour": 0.7, "curiosite": 0.5, "susceptible": 0.2, "rancunier": 0.1},
			"aime": {"sirop_menthe": 2.5, "jus_pomme": 1.5, "eclat_cristal": 1.0}, "deteste": {"vieille_botte": -0.8},
			"repliques": {
				"accueil": [
					L("Attention, ça éclabousse ! Sirop, fontainier. Je m'occupe de la fontaine de la place, des trois cascades, et de celle-ci, la fontaine à bulles. C'est la plus difficile : elle n'aime pas qu'on la regarde.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Les bulles montent bien, aujourd'hui. Regardez celle-là. Pop. Elle était belle.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Mouillé, mais content. Une fontaine qui coule, c'est une île qui respire. Le jour où elle s'arrête, il faut s'inquiéter. Et m'appeler.", {})],
				"lui": [
					L("L'eau de Haute-Gelée vient d'en dessous, de la roche, par des veines de cristal. Je ne sais pas comment elle monte. Personne ne le sait. Je fais semblant, c'est ça le métier.", {}),
					L("Les bulles, c'est un mélange secret : de l'eau, un peu de gelée, et un rire. Il faut rire dans le bassin tous les matins. Si on oublie, elles ne montent pas.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Les trois cascades tombent dans le vide et deviennent des nuages. Ces nuages pleuvent sur le Dessous. Donc, quelque part, les gens d'en bas boivent notre eau. Ils pourraient dire merci.", {}),
					L("Vous voulez un conseil ? Ne jetez rien dans la fontaine à bulles. La dernière fois, quelqu'un y a jeté une pièce. Elle est remontée dans une bulle et elle est partie vers le Dessous. On ne l'a jamais revue.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Guimauve veut une fontaine qui danse, pour la grande fête. Une fontaine qui danse ! Je lui ai dit que l'eau, ça ne danse pas, ça coule. Il m'a répondu que moi non plus, je ne dansais pas. Ce n'est pas faux.", {}, "rire"),
					L("Il y a quelque chose sous le palais. Les veines d'eau font un détour autour, comme si elles ne voulaient pas déranger.", {"pas_trouve": "salle_anciens"}),
					L("Vous êtes descendu sous le palais ? Alors vous savez pourquoi l'eau fait un détour. Ne me dites rien. Je préfère réparer des fuites que porter des secrets.", {"a_trouve": "salle_anciens"}),
				],
				"interpelle": [L("Pas trop près du bassin !", {}), L("{surnom} ! Vous voulez rire dans la fontaine ? Ça aide les bulles.", {"visites_min": 1}, "rire")],
			}},
		# ================================================================ le Quartier du Marché (la Halle de la Gelée)
		{"id": "cassonade", "nom": "Dame Cassonade", "titre": "marchande des fruits des nuages, à la Halle",
			"agenda": [[7, 18, "marche_etal_1"], [18, 22, "marche_parvis_2"], [22, 3, "fete_7"], [3, 7, "maison"]],
			"blob": {"couleur": ORANGE, "rayon": 0.65, "haut": 1.08, "chapeau": "beret", "paupieres": 0.3, "tablier": true, "noeud": true},
			"humeur_base": 0.75, "traits": {"bavard": 0.95, "humour": 0.7, "curiosite": 0.6, "susceptible": 0.3, "rancunier": 0.1},
			"aime": {"pomme": 2.0, "miel": 2.0, "baies": 1.5}, "deteste": {"vieille_botte": -0.6},
			"boutique": {"vend": {"pomme": 2, "baies": 2, "jus_pomme": 4, "jus_soleil": 4, "miel": 6}, "achete": {"pomme": 1, "baies": 1, "champignon": 1}},
			"repliques": {
				"accueil": [
					L("Approchez, approchez ! Dame Cassonade, les plus beaux fruits de la Halle ! Des pommes, des baies, du miel des fleurs du bord, et mon jus de soleil, pressé ce matin. Goûtez, c'est offert. Enfin, regardez, c'est offert.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Mon meilleur client d'en bas ! Mon seul client d'en bas, d'accord, mais le meilleur.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Débordée ! Le mardi, toute la capitale vient à la Halle. Le mercredi aussi. Et les autres jours. En fait, je suis tout le temps débordée. J'adore.", {})],
				"lui": [
					L("Mes pommes poussent sur les arbres-pompons du bord de l'île, là où il y a le plus de soleil. Elles ont un petit goût de nuage. Les gens d'en bas ne connaissent pas ça.", {}),
					L("Mon étal est le premier de la Halle, à gauche en entrant. Ma grand-mère l'avait déjà. On dit « l'étal Cassonade », même quand ce n'est pas moi qui le tiens. Ce n'est jamais arrivé.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("La Halle de la Gelée, c'est le cœur de la capitale. Le palais, c'est la tête. Les Anciens, c'est… non, rien. Je vends des pommes.", {}),
					L("Regardez la voûte : de la vraie gelée dorée, coulée en une seule nuit par les Géliers. Quand le soleil passe à travers, tout le marché devient couleur de miel.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Muscade vend des champignons de Mycélia et des beignets de Pogo. Moi, je dis qu'il faut acheter ce qui pousse ici. Mais ses beignets sont bons. Je lui en achète. Ne le répétez pas.", {}, "rire"),
					L("Si le Port des Nuages rouvre, je vendrai mes pommes jusqu'en bas. Des pommes de nuage à Grouillebourg ! Les Trognes en feraient une soupe, je les connais.", {"pas_trouve": "port_nuages"}),
					L("Mes pommes de nuage partent par la bulle de Grouillebourg. Les Trognes en font une soupe. Je le savais.", {"a_trouve": "port_nuages"}, "rire"),
				],
				"boutique": [L("Des pommes, des baies, du miel, du jus de soleil. Tout est frais du matin. Vous avez {pieces} pièces : faites-vous plaisir.", {})],
				"interpelle": [L("Des pommes ! Des pommes de nuage !", {}), L("{surnom} ! J'ai mis de côté les plus belles pour vous.", {"visites_min": 1})],
			}},
		{"id": "pistache", "nom": "Pistache", "titre": "confiseur de la Halle",
			"agenda": [[8, 19, "marche_etal_2"], [19, 22, "confiserie_2"], [22, 3, "fete_8"], [3, 8, "maison"]],
			"blob": {"couleur": MENTHE, "rayon": 0.58, "haut": 1.1, "chapeau": "toque", "paupieres": 0.35, "tablier": true},
			"humeur_base": 0.65, "traits": {"bavard": 0.7, "humour": 0.8, "curiosite": 0.4, "susceptible": 0.4, "rancunier": 0.2},
			"aime": {"bonbon_nuage": 2.0, "miel": 2.0, "sirop_menthe": 2.0}, "deteste": {"caillou": -0.5},
			"boutique": {"vend": {"bonbon_nuage": 3, "gateau_lune": 9, "sirop_menthe": 4, "pain_miel": 6}, "achete": {"miel": 4, "baies": 1, "fleur_lune": 8}},
			"repliques": {
				"accueil": [
					L("Bienvenue au plus sucré des étals ! Pistache, confiseur. Mes bonbons de nuage fondent sur la langue comme un nuage fond dans le ciel. C'est-à-dire lentement, en faisant pouf.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Un bonbon ? Le premier est gratuit. Le deuxième aussi, si personne ne regarde.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Sucré ! Je suis toujours sucré, c'est le métier. Le soir, je vais aider Dame Pectine à la confiserie. Elle me dit que je suis trop sucré. Venant d'elle, c'est un compliment.", {})],
				"lui": [
					L("J'ai appris chez Dame Pectine, à la Gelée Royale. Puis j'ai voulu mon étal à moi, à la Halle, au milieu des gens. Les bonbons, c'est fait pour être mangés en marchant.", {}),
					L("Mon secret, c'est la pistache. Il n'y en a pas dans mes bonbons. Mais je m'appelle Pistache, alors les gens en sentent quand même.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("La Halle sent le sucre le matin, le fruit à midi, et l'épice le soir, quand Muscade ouvre ses sacs du Dessous. On pourrait dire l'heure les yeux fermés.", {}),
					L("D'ici, on voit le Pont du Marché tout entier. Le matin, c'est une procession de paniers. Le soir, c'est une procession de ventres pleins.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [
					L("Pour la grande fête, on m'a commandé un gâteau de gelée haut comme le roi. Haut comme le roi assis, heureusement.", {}, "rire"),
					L("On dit que vous avez porté le plateau au roi. Ma gelée de lune était dessus ? Non, c'était celle de Dame Pectine. Bon. La prochaine fois, ce sera la mienne.", {"a_trouve": "plateau_roi"}),
				],
				"boutique": [L("Des bonbons de nuage, des gâteaux de lune, du sirop de menthe, du pain au miel. Vous avez {pieces} pièces. Un conseil : commencez par les bonbons.", {})],
				"interpelle": [L("Un bonbon de nuage ? Ça fait pouf !", {}, "rire"), L("{surnom} ! Il m'en reste des roses, vos préférés.", {"visites_min": 1})],
			}},
		{"id": "chantilly", "nom": "Chantilly", "titre": "crémière en gelées, à la Halle",
			"agenda": [[7, 17, "marche_etal_3"], [17, 20, "bulles_banc_2"], [20, 22, "opera_fauteuil_3"], [22, 3, "fete_9"], [3, 7, "maison"]],
			"blob": {"couleur": CREME, "rayon": 0.62, "haut": 1.05, "chapeau": "toque", "paupieres": 0.45, "tablier": true, "noeud": true, "accent": ROSE},
			"humeur_base": 0.55, "traits": {"bavard": 0.6, "humour": 0.5, "curiosite": 0.5, "susceptible": 0.6, "rancunier": 0.2},
			"aime": {"fleur_lune": 2.5, "miel": 2.0, "gelee_royale": 1.5}, "deteste": {"vieille_botte": -0.5},
			"boutique": {"vend": {"gelee_royale": 14, "gateau_lune": 9, "tisane_lune": 6}, "achete": {"fleur_lune": 10, "miel": 4}},
			"repliques": {
				"accueil": [
					L("Doucement, ça tremble. Chantilly, crémière en gelées. La gelée royale, la vraie, en pot de verre, celle que le roi mange au petit déjeuner. Enfin, celle qu'il mangerait s'il se levait avant midi.", {"visites_max": 0}, "salut"),
					L("{surnom}. Vous revenez pour la gelée royale. Tout le monde revient pour la gelée royale.", {"visites_min": 1}),
				],
				"humeur": [L("Bien prise. Une gelée, ça se respecte : pas trop chaud, pas trop froid, et surtout, on ne la secoue pas. Moi non plus, d'ailleurs.", {})],
				"lui": [
					L("Ma gelée royale vient de la Gelière de Maître Gélatine. Je la parfume moi-même : fleur de lune, miel des bords, et une goutte de rosée du matin. La recette est dans ma tête. Et dans celle de ma mère. Et c'est tout.", {}),
					L("Un pot de gelée royale, et on se sent comme un roi. Pas comme Gloup XIV, je veux dire : comme un roi qui se lève, qui marche, qui voit du monde.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Le soir, je m'assois dans le Quartier des Bulles, au bord de la fontaine. Les bulles montent, éclatent, et le marché s'éloigne. On devrait vendre ça en pot, aussi.", {}),
					L("La Halle de la Gelée est la plus belle halle du monde. C'est la seule halle du monde, d'après Tapioca. Il exagère toujours, Tapioca. Mais là, il a peut-être raison.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Ce mois-ci, mon client du pot sans étiquette n'est pas venu. Vous connaissez le chemin sous le palais, vous, d'après ce qu'on dit. Passez à mon étal, entre sept heures et cinq heures. J'ai quelque chose à vous confier.", {"a_trouve": "passage_anciens", "pas_trouve": "pot_anciens"}),
					L("Les Anciens mangent de la gelée, d'après vous ? Moi, je crois que oui. Quelqu'un vient chercher un pot sans étiquette, tous les premiers du mois, avant l'aube. Je ne vois jamais son visage. Il paie en perles.", {"pas_trouve": "pot_anciens"}),
					L("Le pot sans étiquette, c'était pour les Anciens ! Ils mangent de la gelée : un pot par mois. J'avais raison. Je ne sais pas ce que je gagne à avoir raison, mais j'avais raison.", {"a_trouve": "pot_anciens"}, "rire"),
					L("Pistache dit que ses bonbons sont plus populaires que ma gelée. Pistache dit beaucoup de choses. Pistache est sucré, ça lui monte à la tête.", {}, "rire"),
				],
				"boutique": [L("Gelée royale, gâteau de lune, tisane de lune. Le pot de gelée royale rend des forces à un géant. Vous avez {pieces} pièces.", {})],
				"interpelle": [L("Ne courez pas devant mon étal : ça fait trembler les gelées !", {}), L("{surnom}, il m'en reste un pot. Je vous l'ai gardé.", {"visites_min": 1})],
			}},
		{"id": "tapioca", "nom": "Tapioca", "titre": "marchand de souvenirs, à la Halle",
			"agenda": [[8, 19, "marche_etal_4"], [19, 22, "marche_allee_4"], [22, 3, "fete_10"], [3, 8, "maison"]],
			"blob": {"couleur": [0.92, 0.84, 0.62], "rayon": 0.6, "haut": 1.12, "chapeau": "casquette", "paupieres": 0.3, "medaille": true},
			"humeur_base": 0.7, "traits": {"bavard": 0.95, "humour": 0.8, "curiosite": 0.7, "susceptible": 0.2, "rancunier": 0.1},
			"aime": {"carte_postale": 2.5, "coquillage": 2.0, "bulle_souvenir": 1.0}, "deteste": {"caillou": -0.3},
			"boutique": {"vend": {"bulle_souvenir": 25, "carte_postale": 2}, "achete": {"coquillage": 2, "carte_postale": 1}},
			"repliques": {
				"accueil": [
					L("Un visiteur ! Un vrai ! Tapioca, souvenirs de Haute-Gelée. J'attends un touriste depuis vingt ans. Vous êtes le premier. Je vais pleurer. Non, je vais vendre. Je pleurerai après.", {"visites_max": 0}, "rire"),
					L("{surnom}, mon touriste préféré ! Vous voulez une bulle-souvenir ? Avec l'île dedans, qui flotte, et la neige de gelée quand on la secoue.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Excellent ! J'ai vendu une carte postale ce matin. À Gommette, de la Poste. Pour l'envoyer à moi. Elle dit que je n'en reçois jamais.", {})],
				"lui": [
					L("Mes bulles-souvenirs, c'est Sucre-d'Orge qui les souffle, à l'Atelier des Bulles. Moi, je mets l'île dedans. Une toute petite île, peinte à la main. Avec une loupe et beaucoup de patience.", {}),
					L("Je rêve d'ouvrir une vraie boutique de souvenirs, près du Port des Nuages, le jour où les bulles volantes reviendront. Avec une enseigne : « Vous êtes monté ! ». Les gens adorent ce genre de chose.", {"sujet_min": ["lui", 1], "pas_trouve": "port_nuages"}),
					L("Mon étal du port est ouvert ! L'enseigne dit : « Vous êtes monté ! ». Les gens rient. Puis ils achètent. C'est exactement l'ordre que j'espérais.", {"a_trouve": "port_nuages"}, "rire"),
				],
				"ile": [
					L("La Halle de la Gelée est la plus belle halle du monde. C'est aussi la seule. J'ai vérifié : à Pogo, ils ont un four ; à Grouillebourg, un chaudron ; à Vertige, un fanal. Pas de halle. Nous avons gagné.", {}, "rire"),
					L("Le plus beau souvenir de Haute-Gelée ? Le coucher de soleil depuis le Pont du Marché. Je ne peux pas le vendre. J'ai essayé. Il ne tient pas dans une bulle.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Si les ambassades d'en bas ouvrent, j'aurai des touristes givrés, des touristes trognes, des touristes nyctals. Il me faudra des bulles plus grandes. Les Trognes ont de grandes mains.", {"pas_trouve": "port_nuages"}, "rire"),
					L("Les touristes sont arrivés : un Givré, une Nyctal, une Trogne, une Éclat. Ce sont des ambassadeurs, pas des touristes. Ils achètent quand même.", {"a_trouve": "port_nuages"}, "rire"),
					L("Le roi m'a acheté une bulle-souvenir, un jour. Enfin, Gélon est venu l'acheter pour lui. Le roi l'a regardée longtemps, paraît-il. Une île dans une bulle, regardée par un roi dans une île. C'est vertigineux.", {}),
				],
				"boutique": [L("Bulles-souvenirs et cartes postales de Haute-Gelée ! Vous avez {pieces} pièces. Pour un premier touriste, c'est très honorable.", {})],
				"interpelle": [L("Souvenirs ! Souvenirs de là-haut !", {}), L("{surnom} ! J'ai une nouvelle bulle, avec les trois ponts dedans !", {"visites_min": 1}, "rire")],
			}},
		# ================================================================ le Quartier des Artisans
		{"id": "gelatine", "nom": "Maître Gélatine", "titre": "maître gélier de la Gelière royale",
			"agenda": [[6, 18, "geliere"], [18, 21, "artisans_place_1"], [21, 6, "maison"]],
			"blob": {"couleur": CITRON, "rayon": 0.68, "haut": 1.18, "chapeau": "toque", "paupieres": 0.5, "tablier": true, "medaille": true},
			"humeur_base": 0.5, "traits": {"bavard": 0.5, "humour": 0.5, "curiosite": 0.4, "susceptible": 0.5, "rancunier": 0.3},
			"aime": {"fleur_lune": 2.5, "miel": 2.0, "eclat_cristal": 1.5}, "deteste": {"vieille_botte": -0.7, "caillou": -0.3},
			"repliques": {
				"accueil": [
					L("On n'entre pas dans la Gelière sans ôter son chapeau. Vous n'en avez pas ? Bien. Maître Gélatine, maître gélier. Toute la gelée de la capitale sort de mes cuves. Toute.", {"visites_max": 0}, "salut"),
					L("{surnom}. Les cuves sont chaudes. Ne touchez à rien, et tout ira bien.", {"visites_min": 1}),
				],
				"humeur": [L("Concentré. La gelée de ce matin a pris trop vite. Trop vite, c'est cassant. Trop lent, c'est mou. Une bonne gelée, c'est comme un bon roi : ça tient, mais ça tremble un peu.", {})],
				"lui": [
					L("Les Géliers fabriquent tout ici : la gelée qu'on mange, la gelée des parapets, la voûte de la Halle. Coulée en une nuit, la voûte. Douze Géliers, sans dormir. J'étais le plus jeune.", {}),
					L("La Grande Louche, sur la place, c'est notre emblème. Le premier Gélier a tourné la première gelée avec une louche d'or. On dit que c'était un Ancien. On dit beaucoup de choses.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Les maisons de la capitale ont la forme d'une goutte. Ce n'est pas un hasard : c'est la forme que prend la gelée quand on la laisse tranquille. Les Blobs aussi, d'ailleurs.", {}),
					L("Le Quartier des Artisans, c'est le quartier où l'on fait. Les autres quartiers parlent, chantent, vendent. Nous, on fait. Et on écoute ce qu'ils disent de ce qu'on fait.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Le lustre de l'Opéra, c'est moi : quatre-vingts gouttes de gelée bleue, coulées en une nuit. Maintenant, on me demande des bulles assez grandes pour porter quelqu'un. Je ne dors plus beaucoup.", {}),
					L("Un pot de gelée sans étiquette sort de chez moi tous les mois, pour Chantilly, qui le donne à quelqu'un qui paie en perles. Je ne pose pas de question. Une bonne gelée ne pose pas de question.", {"pas_trouve": "pot_anciens"}),
					L("Les Anciens aiment ma gelée. Ils me l'ont fait savoir : une petite perle à l'œil, au fond du pot rendu. Je l'ai gardée. Elle me regarde travailler. Je travaille mieux.", {"a_trouve": "pot_anciens"}),
					L("Vous connaissez le secret, vous. Alors vous savez qui a tourné la première gelée. Je l'ai toujours su, au fond. Une louche d'or, ça ne s'invente pas.", {"a_trouve": "secret_blobs"}),
				],
				"interpelle": [L("Pas trop près des cuves !", {}), L("{surnom}. Vous sentez ? C'est la gelée de fleur de lune. Elle est presque prête.", {"visites_min": 1})],
			}},
		{"id": "sucre_orge", "nom": "Sucre-d'Orge", "titre": "souffleuse de bulles, à l'Atelier des Bulles",
			"agenda": [[8, 19, "atelier_bulles"], [19, 22, "artisans_place_3"], [22, 3, "fete_11"], [3, 8, "maison"]],
			"blob": {"couleur": AMBRE, "rayon": 0.56, "haut": 1.14, "chapeau": "aucun", "paupieres": 0.25, "lunettes": true, "tablier": true},
			"humeur_base": 0.65, "traits": {"bavard": 0.6, "humour": 0.7, "curiosite": 0.8, "susceptible": 0.3, "rancunier": 0.1},
			"aime": {"eclat_cristal": 2.5, "flocon_givre": 2.0, "obsidienne": 1.5}, "deteste": {"caillou": -0.6},
			"repliques": {
				"accueil": [
					L("Ffffffffff… pop. Raté. Bonjour ! Sucre-d'Orge, souffleuse de bulles. Des bulles de verre de sucre, pour les souvenirs de Tapioca, les lanternes de Caramel, et les rêves de l'Amiral.", {"visites_max": 0}, "rire"),
					L("{surnom} ! Vous voulez souffler ? Il faut souffler comme on soupire : longtemps, doucement, sans regret.", {"visites_min": 1}),
				],
				"humeur": [L("Bien ! Le four est chaud, le sucre est clair, et je n'ai cassé que trois bulles depuis ce matin. Trois, c'est un bon jour.", {})],
				"lui": [
					L("Je souffle le sucre d'orge, chauffé jusqu'à ce qu'il devienne du verre. On en fait des bulles qui ne s'envolent pas et qui n'éclatent pas. Les seules bulles sérieuses de l'île.", {}),
					L("L'Amiral Nougat me demande toujours si je pourrais souffler une bulle assez grande pour un Blob. Je pourrais. Il me faudrait un four grand comme la Halle et des poumons grands comme le palais.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Les éclats de cristal de Vertige font des bulles bleues magnifiques. Muscade m'en vend. Je ne sais pas comment elle les a. Je fais comme tout le monde : je ne demande pas.", {}),
					L("La nuit, mes bulles de la vitrine attrapent la lumière des réverbères. On dirait que l'atelier rêve. Caramel dit que c'est son œuvre. C'est un peu vrai.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Si le Port des Nuages rouvre, les bulles volantes devront être neuves. On ne les fera pas en verre, rassurez-vous. En gelée. Maître Gélatine et moi, on y pense déjà. On n'en dort plus.", {"pas_trouve": "port_nuages"}),
					L("Les bulles volantes sont en gelée, comme promis. Elles rebondissent sur les nuages. Les passagers aussi, un peu.", {"a_trouve": "port_nuages"}, "rire"),
					L("Pour la grande fête, Guimauve veut des bulles qui jouent de la musique quand elles éclatent. J'y travaille. Pour l'instant, elles font « pop ». C'est une note, mais c'est la seule.", {}, "rire"),
				],
				"interpelle": [L("Attention, c'est chaud !", {}), L("{surnom} ! Regardez celle-ci, elle a la couleur de vos yeux. Enfin, presque.", {"visites_min": 1})],
			}},
		{"id": "velours", "nom": "Dame Velours", "titre": "tailleuse de capes, aux Capes de Velours",
			"agenda": [[9, 19, "capes"], [19, 22, "opera_coulisse"], [22, 3, "fete_12"], [3, 9, "maison"]],
			"blob": {"couleur": FRAMBOISE, "rayon": 0.6, "haut": 1.12, "chapeau": "aucun", "paupieres": 0.5, "cape": true, "noeud": true, "accent": OR},
			"humeur_base": 0.5, "traits": {"bavard": 0.7, "humour": 0.5, "curiosite": 0.6, "susceptible": 0.7, "rancunier": 0.3},
			"aime": {"perle": 2.5, "plume_ara": 2.0, "fleur_lune": 1.5}, "deteste": {"vieille_botte": -0.8},
			"repliques": {
				"accueil": [
					L("Tournez-vous. Encore. Hmm. Dame Velours, tailleuse. Vous n'avez pas de cape. Personne ne devrait vivre sans cape. Même en bas. Surtout en bas.", {"visites_max": 0}, "salut"),
					L("{surnom}. J'ai pris vos mesures, la dernière fois. Discrètement. Votre cape est presque prête. Il ne manque que vous.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Inspirée. Une nouvelle couleur est arrivée du Dessous : un violet de Mycélia qui luit la nuit. Je vais en faire une cape pour Lady Glycérine. Elle ne passera plus jamais inaperçue. Elle ne l'est déjà jamais.", {})],
				"lui": [
					L("C'est moi qui ai coupé la cape d'hermine du roi. Douze mètres de tissu. Il ne s'est jamais levé pour l'essayer. Je l'ai ajustée sur le trône, avec lui dedans. Il a dit « Gloup ». J'ai pris ça pour un merci.", {}),
					L("Une cape, chez nous, ça se porte comme une goutte : elle tombe d'elle-même, sans pli. Les gens d'en bas plient tout. C'est pour ça qu'ils ont l'air pressés.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Le Quartier des Artisans sent la gelée chaude, le sucre brûlé et le tissu neuf. Le meilleur parfum de l'île. Lady Glycérine dit que ça sent le travail. Elle dit ça comme une insulte.", {}, "rire"),
					L("Mes rouleaux de tissu viennent de partout : du lin de nuage, de la soie de Mycélia, de la laine de Pogo. Comment ils montent ? Demandez à Muscade. Elle ne vous répondra pas.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("J'avais cousu des costumes pour un opéra qui n'existait pas. Il existe. Les costumes étaient prêts. C'est comme ça qu'on fait venir les choses : on coud d'abord, on bâtit ensuite.", {}, "rire"),
					L("J'ai cousu les uniformes de la relève de la garde. Rouge et or, avec des plumets. Le Capitaine Gelbert voulait un plumet plus haut que les autres. Je le lui ai fait. Un peu plus bas qu'il ne croit.", {}, "rire"),
				],
				"interpelle": [L("Votre manche ! Elle tire !", {}), L("{surnom} ! Venez essayer : ça ne prend qu'une minute. Enfin, une heure.", {"visites_min": 1})],
			}},
		{"id": "reglisse", "nom": "Réglisse", "titre": "bijoutière de la Halle",
			"agenda": [[9, 18, "marche_etal_5"], [18, 22, "artisans_place_2"], [22, 3, "fete_13"], [3, 9, "maison"]],
			"blob": {"couleur": NOIR, "rayon": 0.57, "haut": 1.16, "chapeau": "melon", "paupieres": 0.55, "monocle": true, "accent": OR},
			"humeur_base": 0.4, "traits": {"bavard": 0.4, "humour": 0.5, "curiosite": 0.7, "susceptible": 0.5, "rancunier": 0.4},
			"aime": {"perle": 3.0, "rubis": 3.0, "eclat_cristal": 2.0}, "deteste": {"caillou": -0.8},
			"boutique": {"vend": {"perle": 45, "bague": 60}, "achete": {"perle": 28, "rubis": 40, "eclat_cristal": 6, "obsidienne": 7}},
			"repliques": {
				"accueil": [
					L("Ne touchez qu'avec les yeux. Réglisse, bijoutière. Perles, bagues, et tout ce qui brille assez pour qu'un Dignitaire s'arrête de parler. C'est très rare.", {"visites_max": 0}),
					L("{surnom}. Vous avez quelque chose qui brille dans votre sac. Je le sens d'ici. Montrez.", {"visites_min": 1}),
				],
				"humeur": [L("Brillante. C'est le seul mot qu'on peut employer, à mon étal. Les autres mots ternissent.", {})],
				"lui": [
					L("Mon monocle me sert à juger les perles. Une vraie perle a un petit ciel dedans, si on regarde bien. Une fausse a juste un reflet. Comme certaines personnes.", {}),
					L("Je loge chez les Artisans, mais je vends à la Halle. Les Artisans font, la Halle vend. Moi, je regarde. Une bijoutière, c'est surtout un œil.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Les perles de Haute-Gelée viennent des nuages. On les trouve après l'orage, dans les rigoles. Le fontainier en ramasse. Il ne m'en vend jamais. Il les jette dans la fontaine à bulles. Sentimental.", {}),
					L("Le roi porte une couronne sans pierre. Une couronne d'or tout simple. Les vrais trésors de Haute-Gelée ne se portent pas sur la tête, d'après lui. Je me demande où il les porte.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Quelqu'un paie Chantilly en perles, tous les mois, pour un pot de gelée sans étiquette. Ces perles-là, je les ai vues. Elles n'ont pas un petit ciel dedans. Elles ont un petit œil.", {"pas_trouve": "pot_anciens"}),
					L("Les perles à l'œil sont des larmes des Anciens. Je ne les sertis plus : on ne met pas en bague quelque chose qui vous regarde.", {"a_trouve": "pot_anciens"}),
					L("Vous savez ce que regardent les Anciens, vous. Moi, je sais ce que regardent les perles. Nous devrions comparer nos notes, un jour.", {"a_trouve": "secret_blobs"}),
				],
				"boutique": [L("Perles et bagues. Je rachète aussi les rubis, les perles, les éclats de cristal et l'obsidienne. Vous avez {pieces} pièces.", {})],
				"interpelle": [L("Vous ! Votre sac brille.", {}), L("{surnom}. J'ai une perle pour vous. Elle a un très joli ciel.", {"visites_min": 1})],
			}},
		{"id": "muscade", "nom": "Muscade", "titre": "épicière des choses d'en bas, à la Halle",
			"agenda": [[7, 17, "marche_etal_6"], [17, 22, "pont_marche"], [22, 3, "fete_14"], [3, 7, "maison"]],
			"blob": {"couleur": CANNELLE, "rayon": 0.6, "haut": 1.1, "chapeau": "beret", "paupieres": 0.6, "tablier": true},
			"humeur_base": 0.45, "traits": {"bavard": 0.5, "humour": 0.6, "curiosite": 0.7, "susceptible": 0.4, "rancunier": 0.2},
			"aime": {"champignon_lune": 2.5, "flocon_givre": 2.0, "eclat_cristal": 2.0, "galette_rouages": 1.5}, "deteste": {"vieille_botte": -0.3},
			"boutique": {"vend": {"champignon_lune": 6, "beignet_degel": 6, "galette_rouages": 6, "eclat_cristal": 12}, "achete": {"champignon_lune": 3, "flocon_givre": 4, "eclat_cristal": 7, "obsidienne": 6, "beignet_degel": 2}},
			"repliques": {
				"accueil": [
					L("Psst. Par ici. Muscade, épicière des choses d'en bas. Champignons de lune de Mycélia, beignets du Dégel de Pogo, galettes des Rouages de Grouillebourg, éclats de cristal de Vertige. Tout le Dessous, sur un seul étal.", {"visites_max": 0}),
					L("{surnom}. Vous montez souvent. Moi aussi, je fais monter souvent. Nous avons beaucoup en commun.", {"visites_min": 1}),
				],
				"humeur": [L("Épicée. Comme toujours. Le Dessous a du goût, voyez-vous. Ici, tout est sucré. Il faut un peu de Dessous dans le sucre, sinon on s'ennuie.", {})],
				"lui": [
					L("Comment je fais monter mes marchandises sans la Flotte des Nuages ? C'est une très bonne question. Prochaine question.", {"pas_trouve": "port_nuages"}, "rire"),
					L("Maintenant, mes caisses montent par la bulle de Grouillebourg et descendent par celle de Pogo. Je ne porte plus rien. Je m'ennuie. Je porte des bulles.", {"a_trouve": "port_nuages"}, "rire"),
					L("Je n'ai jamais mis les pieds en bas. Je n'ai pas de pieds, d'ailleurs. Mais je connais chaque ville par ses épices. Pogo sent la braise, Mycélia la mousse, Grouillebourg la soupe, Vertige le vide. Le vide a une odeur. Froide.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Au Pont du Marché, le soir, je regarde le Dessous s'allumer. Chaque ville a sa couleur de lumière. On dirait mon étal, vu d'en haut.", {}),
					L("Les Dignitaires disent « nos amis d'en bas ». Moi, je dis « mes fournisseurs ». C'est plus honnête.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [
					L("On parle d'ambassades : un Givré, un Nyctal, une Trogne et un Éclat, logés à Haute-Gelée, avec leur drapeau. Ce jour-là, j'aurai de la concurrence. Ou des clients. Je n'ai pas encore décidé.", {"pas_trouve": "port_nuages"}),
					L("La Trogne de l'ambassade vend des gâteaux au miel ; moi, des gâteaux de gelée. Nous avons décidé que ce n'était pas de la concurrence. C'est un buffet.", {"a_trouve": "port_nuages"}, "rire"),
					L("Les miroirs de sous le palais… On dit que vous les traversez. Si un jour vous pouviez m'y faire passer une caisse ou deux… Non, je plaisante. Presque.", {"a_trouve": "secret_blobs"}, "rire"),
				],
				"boutique": [L("Champignons de lune, beignets du Dégel, galettes des Rouages, éclats de cristal. Je rachète ce qui vient d'en bas. Vous avez {pieces} pièces.", {})],
				"interpelle": [L("Psst ! Vous venez d'en bas ?", {}), L("{surnom}. J'ai reçu des beignets. Encore tièdes. Ne demandez pas comment.", {"visites_min": 1}, "rire")],
			}},
		{"id": "grenadine", "nom": "Grenadine", "titre": "porteuse de la Halle (et de tout le reste)",
			"agenda": [[6, 9, ["geliere_2", "marche_allee_1"]], [9, 12, ["confiserie_2", "marche_allee_2", "poste_2"]], [12, 14, "marche_parvis_1"],
				[14, 18, ["atelier_bulles_2", "capes_2", "marche_allee_3"]], [18, 21, "artisans_cour_1"], [21, 6, "maison"]],
			"blob": {"couleur": CERISE, "rayon": 0.52, "haut": 1.05, "chapeau": "casquette", "paupieres": 0.2},
			"humeur_base": 0.7, "traits": {"bavard": 0.8, "humour": 0.7, "curiosite": 0.6, "susceptible": 0.2, "rancunier": 0.1},
			"aime": {"bonbon_nuage": 2.5, "jus_soleil": 2.0, "gateau_lune": 1.5}, "deteste": {"caillou": -0.4},
			"repliques": {
				"accueil": [
					L("Pardon, pardon, je passe ! Grenadine, porteuse. Je porte les gelées de la Gelière à la Halle, les bulles de l'Atelier à Tapioca, les capes chez les Dignitaires, et les nouvelles à tout le monde. Surtout les nouvelles.", {"visites_max": 0}, "rire"),
					L("{surnom} ! Je n'ai pas le temps ! … Bon, j'ai un peu le temps. Qu'est-ce que vous voulez savoir ?", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Pressée ! Je suis toujours pressée. Si je m'arrête, la capitale s'arrête. Enfin, c'est ce que je me dis, pour courir plus vite.", {})],
				"lui": [
					L("Je traverse les trois ponts vingt fois par jour. J'ai compté : ça fait le tour de l'île quatre fois. Le jour où les bulles volantes reviendront, je ferai la course avec elles. Je les battrai.", {}),
					L("Je sautille quand je suis pressée. Tous les Blobs sautillent quand ils sont pressés. Moi, je suis tout le temps pressée, alors je sautille tout le temps. Ça use les ponts, d'après Caramel.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Le Pont des Bulles est le plus long, le Pont du Marché le plus fréquenté, le Pont des Artisans le plus bancal. Ne le dites pas à Maître Gélatine : c'est lui qui l'a coulé.", {}, "rire"),
					L("Si vous cherchez quelqu'un, demandez-moi. Je sais où est tout le monde, à toute heure. C'est mon métier. Et ma passion. Et mon défaut, d'après Lady Glycérine. Elle peut parler.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Je porte des caisses pour la fête de ce soir : des lampions, des fusées de gelée, des drapeaux. Tous les soirs, les mêmes caisses. Tous les matins, vides. Ils dansent beaucoup, à Haute-Gelée.", {}, "rire"),
					L("Tous les premiers du mois, avant l'aube, je porte un pot sans étiquette de la Gelière à l'étal de Chantilly. Je ne vois jamais qui vient le chercher. Pourtant, je vois tout le monde. C'est vexant.", {"pas_trouve": "pot_anciens"}),
					L("Le client des premiers du mois ? Les Anciens. J'ai porté des pots aux Anciens pendant des années sans le savoir. Je suis une porteuse historique.", {"a_trouve": "pot_anciens"}, "rire"),
					L("Vous avez parlé aux Anciens ! Tout le monde le sait. Enfin, moi je le sais, donc bientôt tout le monde le saura. Désolée, c'est plus fort que moi.", {"a_trouve": "secret_blobs"}, "rire"),
				],
				"interpelle": [L("Attention, chaud devant !", {}, "rire"), L("{surnom} ! Vous avez une minute ? Moi non !", {"visites_min": 1}, "rire")],
			}},
	]
