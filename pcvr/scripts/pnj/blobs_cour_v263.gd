extends RefCounted
## V263 : Berlingot, le maître des jeux de Haute-Gelée (le Jardin des Jeux : le trampoline de gelée, la course de
## rebonds), en plus des autres habitants de l'île (blobs_habitants_v257.gd les ajoute à sa liste). Un adulte.
## Et les places que la cour et les fêtes donnent aux agendas : la cour dans la salle du trône (de 15 h à 17 h,
## l'heure des audiences), les danseurs du Grand Tremblement autour de la fontaine (la fête, de 22 h à 3 h), le
## chef de la fanfare au kiosque, le Jardin des Jeux.

const Azur = preload("res://scripts/pnj/azur_habitants_v56.gd")

const BERLINGOT := [0.95, 0.35, 0.6]
const BLEU_ROI := [0.2, 0.22, 0.72]

const SPOTS := ["jeux_depart", "jeux_banc", "jeux_trampoline", "kiosque_chef", "cour_1", "cour_2", "cour_3", "cour_4", "cour_5",
	"fete_1", "fete_2", "fete_3", "fete_4", "fete_5", "fete_6", "fete_7", "fete_8", "fete_9", "fete_10", "fete_11", "fete_12",
	"fete_13", "fete_14", "fete_15", "fete_16", "fete_17", "fete_18"]


static func L(t: String, si: Dictionary = {}, geste: String = "") -> Dictionary:
	return Azur.L(t, si, geste)


static func _all() -> Array:
	return [
		{"id": "berlingot", "nom": "Berlingot", "titre": "maître des jeux de Haute-Gelée",
			"agenda": [[9, 19, "jeux_depart"], [19, 22, "jeux_banc"], [22, 3, "fete_18"], [3, 9, "jeux_banc"]],
			"blob": {"couleur": BERLINGOT, "rayon": 0.54, "haut": 1.12, "chapeau": "beret", "paupieres": 0.2, "noeud": true, "medaille": true, "accent": BLEU_ROI},
			"humeur_base": 0.85, "traits": {"bavard": 0.85, "humour": 0.9, "curiosite": 0.5, "susceptible": 0.2, "rancunier": 0.1},
			"aime": {"bonbon_nuage": 2.0, "coupe_rebonds": 1.5, "gelee_royale": 1.5}, "deteste": {"caillou": -0.6},
			"repliques": {
				"accueil": [
					L("Bienvenue au Jardin des Jeux ! Berlingot, maître des jeux. Ici, on rebondit. Le trampoline, pour le plaisir ; la course de rebonds, pour la gloire. Et un peu pour les pièces.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Vous revenez rebondir ? La gelée vous a reconnu, elle frémit.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Élastique ! Je suis toujours élastique. Un maître des jeux qui ne rebondit pas, c'est un caillou avec un sifflet.", {})],
				"lui": [
					L("La course de rebonds : on saute sur la première colonne, puis de colonne en colonne jusqu'au podium. Si l'on touche le bassin, plouf : on recommence. Il faut avancer en l'air, pas seulement monter. Les Blobs montent très bien. Ils avancent très mal.", {}),
					L("Le record, c'est Guimauve : 14,2 secondes. Il a dansé entre les colonnes. Le règlement ne disait pas qu'il était interdit de danser. Je l'ai ajouté depuis, en tout petit.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Le trampoline est encastré dans l'herbe : c'est plus sûr. Avant, il était sur pieds. Gloup VIII y a appris le Grand Tremblement. Il en est tombé, aussi. Beaucoup.", {}),
					L("Du haut de la dernière colonne, on voit tout le Jardin, la place, et même le kiosque le soir. C'est le meilleur endroit pour les feux. Mais on ne peut pas y rester : on rebondit.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Le soir, après l'Opéra, toute la capitale danse sur la place. Moi aussi. Je rebondis plutôt que je ne danse, mais personne ne voit la différence.", {}, "rire"),
					L("La relève de la garde passe deux fois par jour. Les gardes marchent au pas. Enfin, au rebond. Le capitaine dit que c'est un pas militaire. C'est un pas de trampoline.", {}),
					L("Vous avez reçu l'Ordre de la Goutte ! J'ai vu la petite goutte d'or à votre revers. Pour un chevalier, la course de rebonds, c'est une formalité, n'est-ce pas ?", {"a_trouve": "audience_roi"}),
				],
				"interpelle": [L("Vous ! Ça vous dirait de rebondir ?", {"visites_max": 0}), L("{surnom} ! Le record vous attend !", {"visites_min": 1})],
			}},
	]
