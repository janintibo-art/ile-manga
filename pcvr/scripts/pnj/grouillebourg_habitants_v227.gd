extends RefCounted
## V227 : les Trognes de Grouillebourg, la ville des monstres du désert de cristal d'Ysmara. Des gobelins
## (courts, verts, les oreilles en pointe), une ogresse… non : un ogre cuisinier, une trolle, un orc
## jardinier, un kobold, un cornu. Ils font peur de loin et rire de près : ils récupèrent, rafistolent,
## marchandent, et ne se disputent que pour savoir qui a la plus belle trogne. Ils appellent les visiteurs
## « Sans-Crocs ». Chaque soir (20 h – 1 h), la Grande Soupe autour du Grand Chaudron.
##  - Trogne IV, le Grand Chef (sur son trône du Tas) ; Glouton, l'ogre de la taverne « Le Chaudron qui
##    rote » ; Chipote, la marchande de bric-à-brac, et Mémère Crapaude, l'apothicaire (le marché) ;
##    Bidouille, le ferrailleur de la Grande Bricole (la quête des cinq rouages) ; Verrue, la trolle de la
##    Gueule ; Krok, l'orc jardinier de cactus ; Farfouille, le kobold chercheur de trésors ; Cornu, le
##    porteur.
## Tous sont des adultes. Même cerveau et même vie réglée par l'heure que les autres habitants. Leur
## corps : chacun emprunte celui d'un démon de Pandémonia (clé « corps »), retouché (« look64 », fabriqué
## par complete()) : la peau de la fiche (« teinte »), les étoffes de la fiche ; par-dessus, les cornes et
## la queue des démons (fiche « demon ») et ce qui fait une Trogne (fiche « monstre » : le gabarit, les
## oreilles pointues, les crocs — pnj_trogne_v227.gd). Les lieux : planete_v222/grouillebourg.gd.

const Azur = preload("res://scripts/pnj/azur_habitants_v56.gd")

const COMMON := {
	"au_revoir": [
		{"t": "Que tes poches soient pleines et tes bottes pas trouées, {surnom}.", "si": {}, "geste": "salut"},
		{"t": "Reste pour la Grande Soupe ! Il y en a pour tout le monde. Il y en a même trop : Glouton ne sait pas compter.", "si": {"soir": true}, "geste": "salut"},
	],
	"frappe": [{"t": "Ouille ! Hé ! On est des monstres, pas des brutes ! Nuance !", "si": {}, "geste": "colere", "humeur": -0.4}],
	"cadeau_neutre": [{"t": "Un machin de l'autre monde ? Merci ! Ça ira sur le Tas. Tout finit sur le Tas.", "si": {}}],
	"cadeau_aime": [{"t": "{dernier_cadeau} ! Pour moi ? Regarde mes oreilles : elles frétillent. C'est le bonheur.", "si": {}, "geste": "rire"}],
	"cadeau_deteste": [{"t": "Ah. C'est… propre. Et ça sent bon. Beurk. Merci quand même, {surnom}.", "si": {}, "humeur": -0.1}],
	"cadeau_refus": [{"t": "Une arme ? Remballe. Ici, on se bat à qui fait la plus vilaine grimace. Et je gagne.", "si": {}}],
	"souvenir": [{"t": "Si je me souviens de toi ? Une trogne aussi lisse, ça ne s'oublie pas, {surnom}.", "si": {}}],
	"quete_inconnue": [{"t": "Moi, je n'ai rien perdu. Va voir Bidouille : sa Grande Bricole sème ses rouages comme un vieux troll sème ses dents.", "si": {}}],
	"blague": [
		{"t": "Pourquoi les gobelins ne jouent jamais à cache-cache ? Parce que personne ne les cherche ! … Attends. Elle est triste, celle-là.", "si": {}, "geste": "rire"},
		{"t": "Que fait un ogre devant un livre de cuisine ? Il le mange. C'est la recette de la page un.", "si": {}, "geste": "rire"},
	],
	"boutique": [{"t": "Regarde, touche, renifle ! Tu as {pieces} piécettes. Ici, on dit « brillantes ».", "si": {}}],
	"boutique_fermee": [{"t": "Fermé ! Je boude. Reviens quand j'aurai fini de bouder.", "si": {}, "geste": "colere"}],
	"achat": [{"t": "Tope là : {objet}, pour {prix} brillantes. Ni repris, ni échangé, ni recraché.", "si": {}, "geste": "salut"}],
	"achat_pauvre": [{"t": "Il en faut {prix}, tu en as {pieces}. Même un gobelin sait faire cette soustraction-là.", "si": {}}],
	"achat_deja": [{"t": "Tu en as déjà un ! Deux, c'est une collection. Et les collections, c'est mon métier, pas le tien.", "si": {}}],
	"achat_plein": [{"t": "Ton sac est plus plein que le Tas, {surnom}. Vide-le un peu.", "si": {}, "geste": "rire"}],
	"vente": [{"t": "Pour ça, je te donne {prix} brillantes. Et c'est bien parce que tu as une bonne trogne.", "si": {}}],
	"vente_lot": [{"t": "Tout le lot ? Quelle récolte ! {prix} brillantes, et je ne compte pas la poussière.", "si": {}, "geste": "rire"}],
	"marchande_oui": [{"t": "Tu marchandes comme un gobelin ! Je suis fier de toi. Et un peu vexé. Allez, un peu moins.", "si": {}, "geste": "rire"}],
	"marchande_non": [{"t": "Non ! Ce prix-là, je l'ai inventé moi-même, j'y tiens.", "si": {}}],
	"marchande_deja": [{"t": "On a déjà chipoté aujourd'hui. Une fois par jour, c'est la loi. C'est la seule.", "si": {}}],
}

const BASE := {
	"prefixes": {
		"joie": ["Par mes oreilles !", "Hé hé hé !", "Ça, c'est de la belle trogne !", "Gnihihi !"],
		"neutre": ["Mouais.", "Voyons voir…", "Bon.", "Hmf."],
		"triste": ["Oh, zut…", "Mes oreilles en tombent…", "Misère.", "Snif."],
		"colere": ["Par la rouille !", "Grrr !", "Nom d'un boulon !", "Pfff !"],
	},
	"tics": ["Parole de Trogne.", "Tout finit sur le Tas.", "Foi de gobelin.", "Ça se rafistole."],
	"humeur_mots": [[0.6, "les oreilles toutes droites"], [0.25, "content de sa trogne"], [-0.25, "un peu grognon"], [-0.6, "les oreilles en berne"], [-2.0, "vert de rage"]],
	"surnoms": [[0, "Sans-Crocs"], [25, "petite trogne"], [50, "tête de boulon"], [75, "demi-gobelin"], [95, "Trogne d'honneur"]],
}

## Les peaux des Trognes et leurs étoffes.
const VERT := [0.38, 0.6, 0.24]
const VERT_SOMBRE := [0.28, 0.46, 0.22]
const VERT_JAUNE := [0.56, 0.64, 0.24]
const OLIVE := [0.42, 0.46, 0.22]
const GRIS_BLEU := [0.44, 0.52, 0.56]
const OCRE := [0.72, 0.48, 0.2]
const BRUN := [0.46, 0.3, 0.2]
const Y_JAUNE := [1.0, 0.85, 0.2]
const Y_ROUGE := [1.0, 0.35, 0.2]
const Y_VERT := [0.5, 1.0, 0.35]
const E_CUIR := [0.36, 0.24, 0.15]
const E_ROUGE := [0.55, 0.16, 0.14]
const E_VIOLET := [0.36, 0.2, 0.42]
const E_SAC := [0.5, 0.42, 0.26]
const E_SUIE := [0.2, 0.19, 0.2]
const E_MOUSSE := [0.24, 0.36, 0.2]
const IVOIRE := [0.88, 0.84, 0.72]

## Les lieux de la ville que les agendas peuvent nommer (grouillebourg.gd), plus « maison ».
const SPOTS := ["soupe_1", "soupe_2", "soupe_3", "soupe_4", "soupe_5", "soupe_6", "soupe_7", "soupe_8", "soupe_9", "place_banc_1", "place_banc_2",
	"taverne_comptoir", "taverne_table_1", "taverne_table_1b", "taverne_table_2", "taverne_table_3", "marche_etal_1",
	"marche_etal_2", "marche_etal_3", "marche_client_1", "marche_client_2", "marche_client_3", "bricole", "bricole_2",
	"trone", "tas_1", "tas_2", "boue_1", "boue_2", "jardin_1", "jardin_2", "entree", "entree_2", "rue_spot_0", "rue_spot_1",
	"rue_spot_2", "rue_spot_3", "rue_spot_4", "rue_spot_5", "rue_spot_6", "rue_spot_7", "rue_spot_8"]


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
	out["groupe"] = "grouillebourg"
	# leur corps : celui d'un démon de Pandémonia (clé « corps »), à la peau et aux étoffes de la fiche
	if out.has("corps") and not out.has("look64"):
		var t: Array = out.get("teinte", VERT)
		var az: Dictionary = out.get("azur", {})
		var y: Array = az.get("yeux", Y_JAUNE)
		var look: Dictionary = {"peau": t, "poils": [t[0] * 0.4, t[1] * 0.4, t[2] * 0.4], "sourcils": [t[0] * 0.4, t[1] * 0.4, t[2] * 0.4],
			"levres": [t[0] * 0.7, t[1] * 0.6, t[2] * 0.6], "levres_force": 0.5, "rose": 0.0, "iris": y, "fard_force": 0.0,
			"cils": [0.08, 0.08, 0.06], "habits": az.get("haut", E_CUIR), "habits2": az.get("haut2", E_SAC)}
		if bool(out.get("chauve", false)):
			look["cheveux_style"] = ""
		elif az.has("cheveux"):
			look["cheveux"] = az["cheveux"]
		out["look64"] = look
	return out


static func all_profiles() -> Array:
	var out: Array = []
	for d in _all():
		out.append(complete(d))
	return out


static func _all() -> Array:
	return [
		{"id": "trogne", "corps": "tiburce", "nom": "Trogne IV", "titre": "Grand Chef de Grouillebourg", "maison": "porte_trogne", "village": "grouillebourg", "chauve": true,
			"agenda": [[8, 12, "trone"], [12, 13, "taverne_table_1"], [13, 17, "trone"], [17, 20, ["place_banc_1", "tas_1", "bricole_2"]], [20, 1, "soupe_1"], [1, 8, "maison"]],
			"azur": {"cheveux": E_SUIE, "coiffure": "chauve", "yeux": Y_JAUNE, "haut": E_ROUGE, "haut2": [0.85, 0.7, 0.25], "taille": 1.0},
			"teinte": VERT, "monstre": {"taille": 0.84, "large": 1.14, "oreilles": 1.3, "crocs": true},
			"demon": {"cornes": {"forme": "couronne", "c": [0.85, 0.68, 0.22], "taille": 0.9}, "lueur": Y_JAUNE, "tenue": "noble", "objet": "baton"},
			"humeur_base": 0.6, "traits": {"bavard": 0.9, "humour": 0.5, "curiosite": 0.5, "susceptible": 0.6, "rancunier": 0.2},
			"aime": {"rubis": 3.0, "perle": 2.5, "eclat_cristal": 2.0, "gateau_miel": 2.0}, "deteste": {"champignon": -0.5},
			"repliques": {
				"accueil": [
					L("Halte ! Tu es devant Trogne IV, Grand Chef de Grouillebourg, Seigneur du Tas, Protecteur de la Soupe ! … Tu peux t'approcher. Mais de face : c'est mon meilleur profil.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Tu reviens admirer ton Grand Chef. Je comprends. Je ferais pareil.", {"visites_min": 1}),
					L("La Grande Bricole retourne ! Je l'ai toujours dit : il suffisait que quelqu'un d'autre s'en occupe. Voilà ce que c'est, gouverner.", {"a_trouve": "rouages_grouillebourg"}, "rire"),
				],
				"humeur": [L("Magnifique, comme toujours. Un chef de mauvaise humeur, ça fait tourner la soupe.", {})],
				"lui": [
					L("Je suis le quatrième Trogne. Trogne Ier a fondé la ville en trébuchant sur un tas de ferraille. Il a dit : « Ici ! » Il avait surtout mal au pied.", {}),
					L("Ma couronne ? Des cornes trouvées, polies par mes soins. Un vrai chef ne naît pas couronné : il se bricole.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Grouillebourg est la plus belle ville d'Ysmara. Les Nyctals font pousser leurs maisons, les Givrés les sculptent. Nous, on les cloue. C'est plus rapide, et ça tient presque.", {}),
					L("Le désert de cristal est à nous, du canyon jusqu'au bord du vide. Personne d'autre n'en voulait. C'est ce qu'on appelle une conquête.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("On raconte que je triche aux osselets. C'est faux. Je gagne parce que je suis le chef. C'est dans la règle. Je l'ai écrite.", {}, "rire")],
				"interpelle": [L("Toi, là ! Le Sans-Crocs ! Viens saluer ton Grand Chef !", {"visites_max": 0}, "salut"), L("{surnom} ! Viens, j'ai une décision à prendre et personne à qui la montrer.", {"visites_min": 1})],
			}},
		{"id": "glouton", "corps": "grumbald", "nom": "Glouton", "titre": "ogre de la taverne « Le Chaudron qui rote »", "maison": "porte_glouton", "village": "grouillebourg",
			"agenda": [[9, 20, "taverne_comptoir"], [20, 1, "soupe_2"], [1, 9, "maison"]],
			"azur": {"cheveux": E_SUIE, "coiffure": "chauve", "yeux": Y_JAUNE, "haut": IVOIRE, "haut2": E_CUIR, "taille": 1.0},
			"teinte": OLIVE, "monstre": {"taille": 1.28, "large": 1.12, "oreilles": 0.7, "crocs": true, "crocs_taille": 1.5},
			"demon": {"cornes": {"forme": "petites", "c": IVOIRE, "taille": 0.9}, "lueur": Y_JAUNE, "tenue": "cuisinier"},
			"humeur_base": 0.75, "traits": {"bavard": 0.8, "humour": 0.8, "curiosite": 0.6, "susceptible": 0.2, "rancunier": 0.1},
			"aime": {"miel": 2.5, "piment_infernal": 2.5, "champignon": 2.0, "pomme": 1.5}, "deteste": {"vieille_botte": -0.5},
			"boutique": {"vend": {"pain_miel": 7, "gateau_miel": 9, "hydromel": 12, "sardines_grillees": 8, "champignon_lune": 5}, "achete": {"miel": 4, "baies": 1, "champignon": 1, "pomme": 1, "sardine": 2, "noix_coco": 2}},
			"repliques": {
				"accueil": [
					L("ENTRE ! Pardon. Je parle fort, c'est la taille. Glouton, ogre et cuisinier. N'aie pas peur : je ne mange que ce qui est dans la marmite. Et tu n'y tiendrais pas.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Assieds-toi sur un seau, je te sers. Tu es tout maigre. Tout le monde est tout maigre, à côté de moi.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Heureux ! La soupe a fait « blop » ce matin. Quand elle fait « blop », la journée sera bonne. Quand elle fait « blup », je me recouche.", {}, "rire")],
				"lui": [
					L("Les ogres font peur dans les contes. Moi, j'ai essayé une fois de faire peur. J'ai marché sur ma cuillère, j'ai crié plus fort que le client.", {}, "rire"),
					L("Pourquoi « Le Chaudron qui rote » ? Parce qu'il rote. Tu l'entendras ce soir. C'est sa façon de dire que c'est prêt.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("La Grande Soupe, c'est tous les soirs, sur la place. Chacun jette quelque chose dans le Grand Chaudron. Le goût change chaque jour. La couleur, jamais : verte.", {}),
					L("Les Lumens viennent parfois goûter. Ils disent que c'est « intéressant ». Chez eux, ça doit vouloir dire délicieux.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [L("Krok met des fleurs de cactus dans ma soupe quand j'ai le dos tourné. Je fais semblant de ne rien voir : c'est meilleur avec.", {})],
				"interpelle": [L("HÉ ! Pardon. Hé. Tu as faim ?", {"visites_max": 0}, "salut"), L("{surnom} ! La soupe est chaude !", {"visites_min": 1})],
				"boutique": [L("Pain au miel, gâteau, hydromel, sardines grillées ! J'achète ce qui se mange chez toi. Tu as {pieces} brillantes.", {}, "rire")],
			}},
		{"id": "chipote", "corps": "zebuline", "nom": "Chipote", "titre": "marchande de bric-à-brac", "maison": "porte_chipote", "village": "grouillebourg",
			"agenda": [[8, 13, "marche_etal_1"], [13, 14, "taverne_table_2"], [14, 19, "marche_etal_1"], [19, 20, "place_banc_2"], [20, 1, "soupe_3"], [1, 8, "maison"]],
			"azur": {"cheveux": [0.2, 0.12, 0.3], "coiffure": "court", "yeux": Y_VERT, "haut": E_VIOLET, "haut2": [0.8, 0.65, 0.2], "taille": 1.0},
			"teinte": VERT_JAUNE, "monstre": {"taille": 0.82, "large": 1.08, "oreilles": 1.5, "crocs": false},
			"demon": {"lueur": Y_VERT, "tenue": "marchand"},
			"humeur_base": 0.65, "traits": {"bavard": 0.95, "humour": 0.7, "curiosite": 0.9, "susceptible": 0.4, "rancunier": 0.15},
			"aime": {"coquillage": 2.5, "etoile_mer": 2.5, "perle": 2.5, "rubis": 2.0}, "deteste": {"caillou": -0.5},
			"boutique": {"vend": {"lanterne_fee": 20, "eclat_cristal": 9, "potion_mana": 16, "fragment_meteorite": 14}, "achete": {"coquillage": 3, "etoile_mer": 4, "perle": 12, "obsidienne": 6, "minerai_fer": 3, "corail_rouge": 6, "eclat_cristal": 4}},
			"repliques": {
				"accueil": [
					L("Approche, approche ! Chipote, tout pour rien et rien pour tout ! Tout ce que tu vois a été trouvé, donc c'est presque neuf : ça n'a servi qu'à quelqu'un d'autre.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Mon client préféré ! Je dis ça à tout le monde, mais à toi je le dis plus fort.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Ravie ! J'ai vendu ce matin un truc dont je ne savais pas ce que c'était, à quelqu'un qui ne savait pas pourquoi il le voulait. Le commerce parfait.", {}, "rire")],
				"lui": [
					L("Je ne vole rien, attention ! Je trouve. Parfois je trouve un peu avant que ce soit perdu, c'est tout.", {}, "rire"),
					L("Mon rêve ? Un coquillage de votre monde. Il paraît qu'on entend la mer dedans. Ici, on n'a pas de mer. On a du sable sans l'eau : c'est une plage ratée.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Le désert de cristal recrache des trésors à chaque tempête. Farfouille les déterre, je les vends, et le Grand Chef dit que c'est grâce à lui.", {}),
					L("Si tu vas chez les Givrés, sur la banquise, rapporte-moi un bonnet. J'ai les oreilles qui gèlent rien que d'y penser.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Mémère Crapaude dit que ses potions sont des secrets de famille. Sa famille, c'est moi : je suis sa nièce. C'est de l'eau de boue avec du sucre. Chut.", {}, "rire")],
				"interpelle": [L("Sans-Crocs ! Par ici ! J'ai exactement ce que tu ne cherches pas !", {"visites_max": 0}, "salut"), L("{surnom} ! Du nouveau sur l'étal !", {"visites_min": 1})],
				"boutique": [L("Lanternes, cristaux, potions, cailloux tombés du ciel ! J'achète les coquillages, les perles, tout ce qui brille. Tu as {pieces} brillantes.", {})],
			}},
		{"id": "bidouille", "corps": "zigomar", "nom": "Bidouille", "titre": "ferrailleur de la Grande Bricole", "maison": "porte_bidouille", "village": "grouillebourg",
			"agenda": [[7, 12, "bricole"], [12, 13, "taverne_table_1b"], [13, 20, "bricole"], [20, 1, "soupe_4"], [1, 7, "maison"]],
			"azur": {"cheveux": [0.8, 0.45, 0.15], "coiffure": "boucles", "yeux": Y_JAUNE, "haut": E_CUIR, "haut2": E_SUIE, "taille": 1.0, "lunettes": true},
			"teinte": VERT_SOMBRE, "monstre": {"taille": 0.85, "large": 1.08, "oreilles": 1.4, "crocs": true, "crocs_taille": 0.8},
			"demon": {"lueur": Y_JAUNE, "tenue": "artisan"},
			"humeur_base": 0.45, "traits": {"bavard": 0.7, "humour": 0.6, "curiosite": 0.95, "susceptible": 0.4, "rancunier": 0.15},
			"aime": {"minerai_fer": 2.5, "fragment_meteorite": 2.5, "eclat_cristal": 2.0, "obsidienne": 1.5}, "deteste": {"eau_source": -0.5},
			"repliques": {
				"accueil": [
					L("Ne touche à rien ! … Si, touche, de toute façon elle est en panne. Bidouille, ferrailleur. Voici la Grande Bricole. La tempête de sable lui a arraché cinq rouages. Ils sont quelque part dans le désert, et moi j'ai les jambes courtes.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Alors, mes rouages ? Ils brillent, ils tournent sur eux-mêmes, tu ne peux pas les rater. Enfin… moi, je les ai ratés.", {"visites_min": 1}),
					L("Écoute-la ! Clic, clac, clic, clac ! Les cinq rouages sont rentrés, et elle tourne rond. Je ne sais toujours pas à quoi elle sert, mais elle le fait drôlement bien.", {"a_trouve": "rouages_grouillebourg"}, "rire"),
				],
				"humeur": [
					L("Embêté. Une machine sans ses rouages, c'est un gobelin sans ses oreilles : ça marche, mais ça n'a plus d'allure.", {}),
				],
				"lui": [
					L("Je n'ai pas inventé la Grande Bricole. Je l'ai trouvée en morceaux, et je l'ai remontée. Il me restait onze pièces à la fin. Je les ai cachées.", {}, "rire"),
					L("Ton engin à quatre roues, là, le Bourlingueur… Si un jour tu veux qu'il saute plus haut, tu me le laisses une nuit. Une seule. Promis, je rends presque tout.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Mes cinq rouages sont dans le désert, tout autour de la ville, à deux ou trois cents pas des pieux. À pied, c'est long. Avec des roues, c'est une promenade.", {}),
					L("Le cristal du désert chante quand le vent se lève. C'est joli. Et ça veut dire : rentre tes rouages, la tempête arrive. J'ai compris ça trop tard.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Le Grand Chef dit que la Bricole fait la pluie et le beau temps. C'est faux. Elle fait surtout du bruit. Mais comme il fait toujours beau, personne ne peut prouver le contraire.", {}, "rire")],
				"interpelle": [L("Hé ! Toi, avec tes grandes jambes ! J'ai un service à te demander !", {"visites_max": 0}, "salut"), L("{surnom} ! Des nouvelles de mes rouages ?", {"visites_min": 1})],
			}},
		{"id": "verrue", "corps": "moloka", "nom": "Verrue", "titre": "trolle de la Gueule", "maison": "porte_verrue", "village": "grouillebourg",
			"agenda": [[7, 13, "entree"], [13, 14, "taverne_table_3"], [14, 20, ["entree", "entree_2"]], [20, 1, "soupe_5"], [1, 7, "maison"]],
			"azur": {"cheveux": [0.3, 0.34, 0.3], "coiffure": "tresse", "yeux": Y_ROUGE, "haut": E_MOUSSE, "haut2": E_CUIR, "taille": 1.0},
			"teinte": GRIS_BLEU, "monstre": {"taille": 1.2, "large": 1.1, "oreilles": 0.9, "crocs": true, "crocs_taille": 1.3},
			"demon": {"cornes": {"forme": "droites", "c": [0.5, 0.5, 0.46], "taille": 0.7}, "lueur": Y_ROUGE, "tenue": "garde", "objet": "baton"},
			"humeur_base": 0.4, "traits": {"bavard": 0.45, "humour": 0.6, "curiosite": 0.5, "susceptible": 0.3, "rancunier": 0.2},
			"aime": {"fleur_lune": 2.5, "the_menthe": 2.0, "miel": 1.5}, "deteste": {"epee": -1.5, "hache": -1.5},
			"repliques": {
				"accueil": [
					L("Halte. Pour passer la Gueule, il faut répondre à l'énigme. « Qu'est-ce qui est vert, qui a de grandes oreilles et qui… » Zut. J'ai oublié la fin. Passe.", {"visites_max": 0}, "salut"),
					L("{surnom}. Passe. Toi, je te connais. Et j'ai encore oublié la fin de l'énigme.", {"visites_min": 1}),
				],
				"humeur": [L("Tranquille. Garder une porte ouverte, c'est reposant. Il n'y a que la poussière qui essaie d'entrer sans dire bonjour.", {})],
				"lui": [
					L("Les trolls vivent sous les ponts, d'habitude. Ici, il n'y a pas de pont. Alors on m'a donné une porte. C'est un pont très court.", {}, "rire"),
					L("La Gueule, c'est le crâne d'une bête du désert, grande comme la taverne. Elle est morte de vieillesse, rassure-toi. On l'a trouvée. On trouve tout, ici.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Le cratère des Arrivées est droit devant la Gueule, à mille pas. Si tu te perds dans le désert, cherche les deux grandes cornes : elles dépassent de partout.", {}),
					L("La nuit, les orbites de la Gueule s'allument en vert. Ça éloigne les visiteurs. On se demande bien pourquoi : c'est une veilleuse.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [L("On dit que je cueille des fleurs en cachette derrière la palissade. C'est vrai. Si tu le répètes, je dirai que c'était pour la soupe.", {})],
				"interpelle": [L("Halte ! … Non, rien. L'habitude.", {}, "salut")],
			}},
		{"id": "krok", "corps": "kraxx", "nom": "Krok", "titre": "orc jardinier de cactus", "maison": "porte_krok", "village": "grouillebourg", "chauve": true,
			"agenda": [[6, 12, ["jardin_1", "jardin_2"]], [12, 13, "taverne_table_2"], [13, 18, ["jardin_2", "jardin_1"]], [18, 20, "boue_1"], [20, 1, "soupe_6"], [1, 6, "maison"]],
			"azur": {"cheveux": E_SUIE, "coiffure": "chauve", "yeux": Y_JAUNE, "haut": E_SAC, "haut2": E_MOUSSE, "taille": 1.0},
			"teinte": VERT_SOMBRE, "monstre": {"taille": 1.08, "large": 1.14, "oreilles": 0.8, "crocs": true, "crocs_taille": 1.6},
			"demon": {"lueur": Y_JAUNE, "tenue": "artisan"},
			"humeur_base": 0.55, "traits": {"bavard": 0.4, "humour": 0.5, "curiosite": 0.6, "susceptible": 0.25, "rancunier": 0.1},
			"aime": {"graine_or": 3.0, "fleur_lune": 2.5, "eau_source": 2.0}, "deteste": {"hache": -2.0},
			"repliques": {
				"accueil": [
					L("Chut. Doucement. Ils dorment. … Les cactus. Je suis Krok. J'étais guerrier. Il n'y avait personne à combattre, alors j'ai planté. C'est mieux : les cactus ne se plaignent jamais.", {"visites_max": 0}),
					L("{surnom}. Marche entre les rangs, pas dessus. Merci.", {"visites_min": 1}),
				],
				"humeur": [L("Bien. Le rose du troisième rang a fait une fleur cette nuit. Je ne l'ai dit à personne. Sauf à toi. Et à lui.", {})],
				"lui": [
					L("Un cactus de cristal met dix ans à pousser d'une main. Il faut de la patience. J'en ai : j'ai attendu une bataille pendant vingt ans.", {}, "rire"),
					L("Mes rangs sont droits. C'est la seule chose droite de Grouillebourg. Le Grand Chef trouve que ça fait désordre.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Le soir, je vais au bain de boue. C'est bon pour la peau, ça la garde bien verte. Tu devrais essayer. Tu es tout pâle.", {}),
					L("Dans le désert, les grands cristaux sont sauvages. Les miens sont élevés à la main. Ils brillent moins fort, mais ils sont polis.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Glouton croit que je ne sais pas qu'il sait que je mets des fleurs dans sa soupe. Je sais.", {})],
				"interpelle": [L("Hé. Attention où tu poses les pieds.", {}, "salut")],
			}},
		{"id": "farfouille", "corps": "nox", "nom": "Farfouille", "titre": "kobold chercheur de trésors", "maison": "porte_farfouille", "village": "grouillebourg", "chauve": true,
			"agenda": [[7, 11, ["tas_2", "tas_1"]], [11, 13, "marche_client_2"], [13, 17, ["bricole_2", "rue_spot_4", "tas_2"]], [17, 20, "taverne_table_1"], [20, 1, "soupe_7"], [1, 7, "maison"]],
			"azur": {"cheveux": E_SUIE, "coiffure": "chauve", "yeux": Y_ROUGE, "haut": E_SAC, "haut2": E_CUIR, "taille": 1.0},
			"teinte": OCRE, "monstre": {"taille": 0.84, "large": 1.04, "oreilles": 0.6, "crocs": false},
			"demon": {"cornes": {"forme": "petites", "c": [0.4, 0.26, 0.14], "taille": 0.8}, "queue": {"c": [0.62, 0.4, 0.16], "pointe": "fleche", "long": 1.3}, "lueur": Y_ROUGE, "tenue": "artisan", "objet": "lanterne"},
			"humeur_base": 0.7, "traits": {"bavard": 0.85, "humour": 0.75, "curiosite": 1.0, "susceptible": 0.3, "rancunier": 0.1},
			"aime": {"rubis": 3.0, "fragment_meteorite": 2.5, "perle": 2.0, "obsidienne": 2.0, "eclat_cristal": 1.5}, "deteste": {"caillou": -1.0},
			"repliques": {
				"accueil": [
					L("Un Sans-Crocs ! Tu viens de l'autre monde ? Il y a des trésors, là-bas ? Beaucoup ? Enterrés ? Pardon. Farfouille, kobold, chercheur de trésors. Je ne suis pas un gobelin : regarde, j'ai une queue.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Tu as trouvé quelque chose ? Montre ! Non, ne montre pas, laisse-moi deviner.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Excité ! Le vent a tourné cette nuit : le sable a bougé, il y a du neuf à déterrer. Il y a TOUJOURS du neuf à déterrer.", {}, "rire")],
				"lui": [
					L("Mon plus beau trésor ? Une cuillère. Une vraie, en métal, avec un manche. Glouton m'en a donné dix soupes. J'ai refusé. Puis j'ai eu faim.", {}, "rire"),
					L("Les kobolds voient dans le noir. C'est pratique pour chercher, et très embêtant pour dormir : je vois le plafond toute la nuit.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Au bout du désert, le sol s'arrête et il y a le vide. N'y va pas en courant. J'y ai perdu une pelle. Elle tombe encore, à mon avis.", {}),
					L("Dans le canyon, à l'ouest, les cristaux sont gros comme des maisons. Il y a sûrement un trésor dessous. Il y a toujours un trésor dessous. C'est la règle.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("J'ai trouvé un trésor que je ne peux pas emporter : une dalle avec un œil gravé, sur la place, là où on mange la soupe, du côté de l'île qui flotte. Elle est trop lourde. Et j'ai l'impression qu'elle me regarderait, si elle ouvrait l'œil.", {"pas_trouve": "oeil_grouillebourg"}), L("L'œil de la place s'est ouvert ! J'étais sûr que c'était un trésor. Un trésor qui regarde le ciel. Je n'arrive toujours pas à l'emporter.", {"a_trouve": "oeil_grouillebourg"}, "rire"), L("Bidouille a caché onze pièces de la Bricole quelque part. Je les cherche depuis trois ans. Je crois qu'il a oublié où. Ça ne m'aide pas.", {}, "rire")],
				"interpelle": [L("Hé ! Sans-Crocs ! Tu marches sur un trésor, peut-être !", {"visites_max": 0}, "salut"), L("{surnom} ! Viens voir ce que j'ai déterré !", {"visites_min": 1})],
			}},
		{"id": "crapaude", "corps": "vesperine", "nom": "Mémère Crapaude", "titre": "apothicaire", "maison": "porte_crapaude", "village": "grouillebourg",
			"agenda": [[9, 13, "marche_etal_2"], [13, 15, "boue_2"], [15, 19, "marche_etal_2"], [19, 20, "place_banc_1"], [20, 1, "soupe_8"], [1, 9, "maison"]],
			"azur": {"cheveux": [0.85, 0.85, 0.8], "coiffure": "carre", "yeux": Y_VERT, "haut": E_SUIE, "haut2": E_VIOLET, "taille": 1.0},
			"teinte": OLIVE, "monstre": {"taille": 0.8, "large": 1.1, "oreilles": 1.6, "crocs": true, "crocs_taille": 0.7},
			"demon": {"lueur": Y_VERT, "tenue": "savant", "objet": "baton"},
			"humeur_base": 0.5, "traits": {"bavard": 0.7, "humour": 0.7, "curiosite": 0.6, "susceptible": 0.5, "rancunier": 0.2},
			"aime": {"champignon_magique": 2.5, "champignon_braise": 2.5, "fleur_lune": 2.0, "poussiere_fee": 2.0}, "deteste": {"gateau_miel": -0.5},
			"boutique": {"vend": {"potion_seve": 18, "potion_mana": 16, "elixir_etoile": 30, "tisane_lune": 6}, "achete": {"champignon": 2, "champignon_braise": 5, "champignon_magique": 7, "fleur_lune": 6, "poussiere_fee": 8, "baies": 1}},
			"repliques": {
				"accueil": [
					L("Approche, mon petit lisse. Mémère Crapaude, apothicaire. J'ai une potion pour tout : le hoquet, la rouille, les oreilles molles. Toi, tu as besoin de… laisse-moi te renifler. De soupe.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Tire la langue. … Parfait, toujours aussi rose. C'est inquiétant, mais c'est ta couleur.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Ça bouillonne, ça bouillonne. À mon âge, quand on bouillonne encore, c'est qu'on va bien.", {})],
				"lui": [
					L("J'ai trois cents ans. Ou trente. J'ai arrêté de compter à douze : je n'avais plus assez de doigts.", {}, "rire"),
					L("L'après-midi, je trempe dans la boue. C'est mon secret de beauté. Regarde cette peau : pas un pli de trop. J'ai compté.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Les Nyctals, dans la jungle, m'envoient leurs champignons. Je leur renvoie mes sirops. Ils disent que ça réveille même les lanternes.", {}),
					L("Ne bois jamais l'eau des mares du désert, elle pique. Bois la mienne : elle pique aussi, mais c'est voulu.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [L("Ma grand-mère disait : « Quatre yeux en bas, un œil en haut, et le chemin du ciel s'ouvre. » Elle disait aussi que ma soupe était trop salée. Elle avait raison sur les deux.", {"pas_trouve": "yeux_anciens"}, "rire"), L("Chipote raconte que mes potions, c'est de l'eau de boue sucrée. Petite ingrate. Il y a aussi du sel.", {}, "rire")],
				"interpelle": [L("Toi ! Tu as mauvaise mine ! Enfin, bonne mine. C'est pareil : viens !", {}, "salut")],
				"boutique": [L("Potion de sève, potion de mana, élixir d'étoile, tisane ! J'achète les champignons et les fleurs. Tu as {pieces} brillantes.", {})],
			}},
		{"id": "cornu", "corps": "gorgoth", "nom": "Cornu", "titre": "porteur de Grouillebourg", "maison": "porte_cornu", "village": "grouillebourg", "chauve": true,
			"agenda": [[7, 10, ["marche_client_1", "marche_client_3"]], [10, 12, ["bricole_2", "tas_1"]], [12, 13, "taverne_table_3"], [13, 17, ["rue_spot_2", "rue_spot_6", "marche_client_1", "entree_2"]], [17, 20, "boue_2"], [20, 1, "soupe_9"], [1, 7, "maison"]],
			"azur": {"cheveux": E_SUIE, "coiffure": "chauve", "barbe": "courte", "yeux": Y_ROUGE, "haut": E_CUIR, "haut2": E_ROUGE, "taille": 1.0},
			"teinte": BRUN, "monstre": {"taille": 1.14, "large": 1.1, "oreilles": 0.5, "crocs": false},
			"demon": {"cornes": {"forme": "belier", "c": IVOIRE, "taille": 1.5}, "queue": {"c": [0.36, 0.22, 0.14], "pointe": "touffe", "long": 1.2}, "lueur": Y_ROUGE, "tenue": "gladiateur"},
			"humeur_base": 0.6, "traits": {"bavard": 0.5, "humour": 0.65, "curiosite": 0.5, "susceptible": 0.35, "rancunier": 0.1},
			"aime": {"pomme": 2.5, "baies": 2.0, "pain_miel": 2.0, "dattes": 2.0}, "deteste": {"sardine": -0.5},
			"repliques": {
				"accueil": [
					L("Bonjour ! Cornu, porteur. Je porte tout : les caisses, les tonneaux, les nouvelles. N'aie pas peur des cornes : elles servent surtout à accrocher les paquets.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Tu as quelque chose de lourd ? Non ? Dommage. J'aime bien ce qui est lourd.", {"visites_min": 1}),
				],
				"humeur": [L("En forme ! J'ai porté la marmite de Glouton ce matin. Pleine. Il n'en est presque pas tombé.", {}, "rire")],
				"lui": [
					L("Je suis un cornu. Chez vous, on dit « minotaure », et on nous range dans des labyrinthes. C'est idiot : je me perds déjà dans une ville ronde.", {}, "rire"),
					L("Je ne mange que des fruits et du pain. Les gens sont toujours surpris. Ils me regardent les cornes, puis l'assiette, puis les cornes.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Je fais la route jusqu'à Mycélia une fois par lune, avec les sirops de Mémère Crapaude sur le dos. Les Nyctals m'offrent une tisane. La tasse est toute petite dans ma main.", {}),
					L("Le bain de boue, le soir, il n'y a rien de meilleur après une journée de caisses. Krok y vient aussi. On ne dit rien. C'est parfait.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Il paraît que Verrue a oublié la fin de son énigme. Moi je la connais. Je ne lui dis pas : elle laisse passer tout le monde, c'est bien plus pratique.", {}, "rire")],
				"interpelle": [L("Bonjour ! Tu veux que je te porte quelque chose ?", {}, "salut")],
			}},
	]
