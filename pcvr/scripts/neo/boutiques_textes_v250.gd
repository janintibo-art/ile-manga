extends RefCounted
## V250 : ce qu'on dit et ce qu'on lit dans les boutiques de Néopolis (boutiques_dedans_v250) : qui tient
## la boutique, ce qu'il raconte, ce qu'il vend et achète, ce qu'on mange sur place, ses services,
## l'écriteau des boutiques fermées. Pas d'alcool (on est en famille).

const Inv = preload("res://scripts/inventory_v28.gd")

## « E : entrer au Konbini 24 » : la petite préposition de chaque enseigne
const CHEZ := {
	"Konbini 24": "au Konbini 24", "Supérette Lune": "à la Supérette Lune", "Mini-Marché Néo": "au Mini-Marché Néo", "Épicerie de Nuit": "à l'Épicerie de Nuit",
	"Laverie Bulle": "à la Laverie Bulle", "Lavomatic Mousse": "au Lavomatic Mousse", "Lave-Linge Express": "au Lave-Linge Express", "Laverie du Canal": "à la Laverie du Canal",
	"Ramen Kaze": "chez Ramen Kaze", "Ichiban Ramen": "chez Ichiban Ramen", "Nouilles Tonkotsu": "chez Nouilles Tonkotsu", "Ramen Yokocho": "chez Ramen Yokocho", "Le Bol de Minuit": "au Bol de Minuit",
	"Fleurs de Néon": "chez Fleurs de Néon", "Le Jardin Suspendu": "au Jardin Suspendu", "Pétales & Pixels": "chez Pétales & Pixels",
	"Pharmacie du Quai": "à la Pharmacie du Quai", "Pharmacie Néo": "à la Pharmacie Néo", "Pharmacie des Hauts": "à la Pharmacie des Hauts", "Pharmacie Lotus": "à la Pharmacie Lotus",
	"Holo-Tech": "chez Holo-Tech", "Puces & Circuits": "chez Puces & Circuits", "Implants Kobayashi": "chez Implants Kobayashi", "Électro Sakura": "chez Électro Sakura", "Robo-Pièces": "chez Robo-Pièces",
	"Maison Sora": "à la Maison Sora", "Atelier Kimono": "à l'Atelier Kimono", "Néo-Couture": "chez Néo-Couture", "Kaze Mode": "chez Kaze Mode", "Studio Haru": "au Studio Haru",
	"Café Nuage": "au Café Nuage", "Café Pixel": "au Café Pixel", "Le Grain de Riz": "au Grain de Riz", "Café des Lanternes": "au Café des Lanternes", "Kissa Hoshi": "au Kissa Hoshi",
	"Boulangerie Lune": "à la Boulangerie Lune", "Pain d'Or": "au Pain d'Or", "Fournil Néon": "au Fournil Néon",
	"Bulles & Perles": "chez Bulles & Perles", "Thé Pop": "chez Thé Pop", "Tapioca Club": "au Tapioca Club",
	"Manga Mania": "chez Manga Mania", "Les Mille Pages": "aux Mille Pages", "Bouquinerie Kumo": "à la Bouquinerie Kumo",
	"Encre Holo": "chez Encre Holo", "Tatouages Ryu": "chez Tatouages Ryu", "Aiguille d'Or": "à l'Aiguille d'Or",
	"Réparations Robots": "chez Réparations Robots", "Atelier Boulon": "à l'Atelier Boulon", "Docteur Circuit": "chez Docteur Circuit", "Rouages & Fils": "chez Rouages & Fils",
	"Épicerie Tanaka": "à l'Épicerie Tanaka", "Primeur du Port": "au Primeur du Port", "Marché Haruki": "au Marché Haruki", "Fruits du Soleil": "aux Fruits du Soleil",
	"Salle Pixel": "à la Salle Pixel", "Jeux Néo-Rétro": "chez Jeux Néo-Rétro", "Bip-Bip Arcade": "au Bip-Bip Arcade",
	"Karaoké Étoile": "au Karaoké Étoile", "Chante-Chante": "chez Chante-Chante", "Micro d'Argent": "au Micro d'Argent",
	"Sushi Maru": "chez Sushi Maru", "Sushi Tournant": "au Sushi Tournant", "Maki & Co": "chez Maki & Co",
	"Agence Orbite": "à l'Agence Orbite", "Néo-Immobilier": "chez Néo-Immobilier", "Assurances Prisme": "aux Assurances Prisme", "Voyages Comète": "chez Voyages Comète",
	"Ciseaux d'Argent": "aux Ciseaux d'Argent", "Coiffure Comète": "chez Coiffure Comète", "Salon Mirai": "au Salon Mirai",
	"Jus Néon": "chez Jus Néon", "Bar à Jus Mangue": "au Bar à Jus Mangue", "Smoothie Kiwi": "chez Smoothie Kiwi",
	"Poissonnerie du Quai": "à la Poissonnerie du Quai", "La Criée": "à La Criée", "Marée Fraîche": "chez Marée Fraîche",
	"Cybercafé Data": "au Cybercafé Data", "Le Terminal": "au Terminal", "Réseau 404": "au Réseau 404",
	"À LOUER": "dans le local à louer",
	"Quincaillerie": "à la Quincaillerie", "Mercerie": "à la Mercerie", "Vidéo-Club": "au Vidéo-Club",
	"Raviolis Mama Li": "chez Raviolis Mama Li", "Dumplings Lotus": "chez Dumplings Lotus", "Gyoza Hana": "chez Gyoza Hana",
	"Horlogerie Tic-Tac": "à l'Horlogerie Tic-Tac", "Bijoux Lune": "chez Bijoux Lune", "Perles de Jade": "chez Perles de Jade",
}

## Les vendeurs dont la boutique porte le nom : [rôle, nom, androïde]
const PATRONS := {
	"Raviolis Mama Li": ["vieille", "Mama Li", false], "Épicerie Tanaka": ["vieux", "Monsieur Tanaka", false], "Marché Haruki": ["homme", "Haruki", false],
	"Implants Kobayashi": ["homme", "Docteur Kobayashi", false], "Tatouages Ryu": ["homme", "Ryu", false], "Kissa Hoshi": ["vieille", "Madame Hoshi", false],
	"Studio Haru": ["femme", "Haru", false], "Maison Sora": ["femme", "Sora", false], "Gyoza Hana": ["femme", "Hana", false],
	"Docteur Circuit": ["homme", "Docteur Circuit", true], "Robo-Pièces": ["homme", "Pièce-Détachée", true], "Holo-Tech": ["femme", "Holo", true],
	"Réseau 404": ["homme", "Erreur-404", true], "Bouquinerie Kumo": ["vieux", "Papi Kumo", false], "Salon Mirai": ["femme", "Mirai", false],
	"Ramen Kaze": ["homme", "Maître Kaze", false], "Sushi Maru": ["vieux", "Maître Maru", false],
}


static func chez(nom: String) -> String:
	return str(CHEZ.get(nom, "— " + nom))


static func nom_objet(id: String) -> String:
	return str((Inv.ITEMS.get(id, {}) as Dictionary).get("name", id))


## Qui tient la boutique
static func vendeur(met: String, nom: String, rng: RandomNumberGenerator) -> Dictionary:
	if PATRONS.has(nom):
		var p: Array = PATRONS[nom]
		return {"role": p[0], "nom": p[1], "android": p[2]}
	var android: bool = met in ["cybercafe", "electronique", "jeux"] and rng.randf() < 0.5 or met == "konbini" and rng.randf() < 0.3
	var role: String = ["homme", "femme", "femme", "homme", "vieux", "vieille"][rng.randi() % 6]
	if met in ["coiffeur", "fleuriste", "bulles", "mode"]:
		role = "femme" if rng.randf() < 0.65 else "homme"
	return {"role": role, "nom": "", "android": android}


# =================================================================== l'écriteau

static func ferme(nom: String, h0: String, h1: String, met: String) -> String:
	if met == "a_louer":
		return "Sur la porte, une affichette : « À LOUER — visites de %s à %s. » Le local est vide et sombre." % [h0, h1]
	return "La porte est fermée. Sur l'écriteau : « %s — ouvert de %s à %s. » Reviens plus tard !" % [nom, h0, h1]


static func ferme_pour_toujours(nom: String, graine: float) -> String:
	var t: Array = [
		"Le rideau de fer est baissé. Un mot scotché dessus : « %s — fermé pour inventaire. Réouverture… bientôt. »",
		"Le rideau de fer est baissé. Une affichette jaunie : « %s — fermé pour congés. Les chats sont gardés par la voisine. »",
		"Le rideau de fer est baissé, couvert de tags. On devine encore « %s » sur le bandeau. Ça a l'air fermé depuis longtemps.",
	]
	return str(t[int(graine * 997.0) % t.size()]) % nom


# =================================================================== en entrant

static func entree(met: String, nom: String) -> String:
	match met:
		"konbini":
			return "La lumière blanche du konbini, le petit air de la porte qui sonne, les frigos qui ronronnent. On y trouve de tout, à toute heure."
		"laverie":
			return "Une odeur de lessive et de linge chaud. Les hublots tournent, le linge danse. Quelqu'un lit en attendant son tour."
		"ramen", "raviolis":
			return "La vapeur, l'odeur du bouillon et du gingembre. Au comptoir, on mange les nouilles en faisant du bruit : ici, c'est la politesse." if met == "ramen" else "Des paniers de bambou qui fument, l'odeur de la ciboulette et du gingembre. Au fond, on plie les raviolis à la main, un par un."
		"sushi":
			return "Les petites assiettes de couleur tournent sur leur tapis. Le chef tranche le poisson sans même regarder ses mains."
		"cafe":
			return "L'odeur du café qu'on moud, le sifflement de la machine, les tables près de la vitre. On entend la rue, un peu, de loin."
		"boulangerie":
			return "L'odeur du pain chaud t'attrape dès la porte. Les croissants sont alignés comme des soldats dorés."
		"bulles", "jus":
			return "La musique pop, les gobelets qui s'alignent, les couleurs partout. Les perles de tapioca roulent au fond des verres." if met == "bulles" else "Des paniers de fruits jusqu'au plafond, le bruit des mixeurs, une odeur de mangue et d'agrumes."
		"pharmacie":
			return "Le carrelage blanc, la croix verte qui brille. Une petite odeur de menthe et de savon."
		"electronique":
			return "Des écrans partout, des téléphones qui s'allument quand on passe devant, un robot de démonstration qui te fait signe."
		"mode":
			return "Des vêtements bien rangés, une musique douce, un grand miroir. Les mannequins de la vitrine te tournent le dos : ils regardent la rue."
		"librairie":
			return "Des livres du sol au plafond, l'odeur du papier neuf et des vieilles pages. Ici, on parle tout bas."
		"tatoueur":
			return "Le bourdonnement d'une machine, la lumière rose du néon, des centaines de dessins aux murs : des dragons, des carpes, des fleurs de cerisier."
		"reparation":
			return "Des robots en pièces détachées, des fils partout, l'odeur de la soudure. Sur l'établi, un robot attend qu'on lui rende la parole."
		"epicerie":
			return "Les cageots de fruits, les bocaux, les sacs de riz. Ça sent la mandarine et le gingembre."
		"jeux":
			return "Les bornes clignotent dans la pénombre, les bips, les explosions de pixels. Quelqu'un vient de battre son record : on applaudit."
		"karaoke":
			return "Des néons violets, une boule à facettes, et derrière la vitre de la cabine, quelqu'un chante… faux, mais avec tout son cœur."
		"agence":
			return "Des bureaux blancs, des plantes vertes, des affiches de maisons et de voyages. Une hôtesse te sourit."
		"coiffeur":
			return "Le bruit des ciseaux, l'odeur du shampoing, les grands miroirs. On te propose un magazine en attendant."
		"poissonnerie":
			return "La glace pilée, les poissons qui brillent, l'odeur de la mer. Le poissonnier crie les prix comme au marché."
		"cybercafe":
			return "Des rangées d'écrans dans la pénombre, le cliquetis des claviers, quelqu'un qui chuchote « encore une partie »."
		"bijoux":
			return "Le tic-tac de cent horloges, les vitrines qui scintillent. Tout est calme, et tout brille." if nom == "Horlogerie Tic-Tac" else "Les vitrines qui scintillent, le velours noir, une petite musique douce. Tout est calme, et tout brille."
		"fleuriste":
			return "Des seaux de fleurs partout, l'odeur de la terre mouillée et des roses. Il fait frais, comme dans un jardin après la pluie."
		"a_louer":
			return "Un local vide, des bâches, des pots de peinture. Ça sent le plâtre frais. Une affiche : « À LOUER — idéal commerce »."
	return ""


static func bonjour(met: String, _nom: String) -> Array:
	match met:
		"konbini":
			return ["Irasshaimase ! Bienvenue !", "Bonjour ! Les onigiris sont frais de ce matin.", "Bienvenue ! Le micro-ondes est à ta disposition."]
		"ramen", "raviolis":
			return ["Irasshai ! Installe-toi au comptoir !", "Bienvenue ! Une place pour toi, juste là.", "Entre, entre ! Le bouillon mijote depuis l'aube."]
		"sushi":
			return ["Irasshaimase ! Assieds-toi, les assiettes arrivent !", "Bienvenue ! Le thon est magnifique, aujourd'hui."]
		"cafe":
			return ["Bonjour ! Une table près de la vitre ?", "Bienvenue ! Le café du jour vient des Hauts."]
		"boulangerie":
			return ["Bonjour ! Tout sort du four !", "Bienvenue ! Les pains au melon sont encore tièdes."]
		"bulles", "jus":
			return ["Hello ! Qu'est-ce qui te ferait plaisir ?", "Bienvenue ! Avec ou sans perles ?"] if met == "bulles" else ["Salut ! Un jus pressé minute ?", "Bienvenue ! La mangue est parfaite aujourd'hui."]
		"pharmacie":
			return ["Bonjour, je peux vous aider ?", "Bonjour ! Prenez votre temps."]
		"laverie":
			return ["Bonjour ! Les machines du fond sont libres.", "Salut ! N'oublie pas la lessive."]
		"electronique":
			return ["Bienvenue ! Tout est en démonstration, touche à tout !", "Bonjour ! Le dernier modèle vient d'arriver."]
		"mode":
			return ["Bonjour ! La nouvelle collection est arrivée.", "Bienvenue ! La cabine est au fond."]
		"librairie":
			return ["Bonjour… (on chuchote, ici).", "Bienvenue ! Les nouveautés sont sur la table."]
		"tatoueur":
			return ["Salut. Tu viens pour un dessin ?", "Entre. Regarde les planches, prends ton temps."]
		"reparation":
			return ["Salut ! Pose ton robot sur le comptoir.", "Bonjour ! Qu'est-ce qui est cassé ?"]
		"epicerie":
			return ["Bonjour ! Les mandarines sont sucrées comme du miel.", "Bienvenue ! Goûte une prune, c'est offert."]
		"jeux":
			return ["Bienvenue dans la salle ! Les jetons, c'est par ici.", "Salut, joueur ! Le record t'attend."]
		"karaoke":
			return ["Bienvenue ! La cabine est presque libre.", "Bonsoir ! Tu chantes quoi, ce soir ?"]
		"agence":
			return ["Bonjour, asseyez-vous, je vous en prie.", "Bienvenue ! Un projet ?"]
		"coiffeur":
			return ["Bonjour ! Une coupe, un shampoing ?", "Bienvenue ! Le fauteuil est libre."]
		"poissonnerie":
			return ["Bonjour ! Il est frais, mon poisson, il est frais !", "Bienvenue ! Les maquereaux sont arrivés ce matin."]
		"cybercafe":
			return ["Bienvenue au cyber ! Un poste ?", "Bonsoir. Les postes du fond sont libres."]
		"bijoux":
			return ["Bonjour, bienvenue.", "Bonjour ! Puis-je vous montrer quelque chose ?"]
		"fleuriste":
			return ["Bonjour ! Les pivoines viennent d'arriver.", "Bienvenue ! Ça sent bon, hein ?"]
		"a_louer":
			return ["Ah, bonjour ! Vous venez pour la visite ?", "Entrez, entrez ! Regardez-moi ces volumes !"]
	return ["Bonjour !", "Bienvenue !"]


static func bonjour_nuit(met: String) -> Array:
	match met:
		"konbini":
			return ["Bonsoir ! Ici, on ne ferme jamais.", "Encore debout ? Moi aussi. Un onigiri ?"]
		"jeux", "karaoke", "tatoueur", "cybercafe":
			return ["Bonsoir ! La nuit ne fait que commencer.", "Entre ! C'est l'heure où l'on s'amuse."]
		"ramen", "raviolis":
			return ["Bonsoir ! Un bol avant d'aller dormir ?", "Il est tard, mais le bouillon est encore chaud."]
	return ["Bonsoir ! J'allais fermer… mais entre, entre.", "Il se fait tard ! Mais pour toi, c'est encore ouvert."]


# =================================================================== ce qu'ils disent (les bulles)

static func lignes(met: String) -> Array:
	match met:
		"konbini":
			return ["Les onigiris au thon partent toujours les premiers.", "La nuit, je range les rayons. C'est très reposant.", "Le distributeur de billets ? Non, ça c'est le frigo."]
		"laverie":
			return ["La machine trois mange les chaussettes. Personne ne sait où elles vont.", "Plie le linge encore chaud : il ne fait pas de plis."]
		"ramen":
			return ["Le bouillon mijote dix-huit heures. Pas une de moins.", "Mange vite, les nouilles n'attendent pas !", "Aspirer bruyamment, c'est dire merci au cuisinier."]
		"raviolis":
			return ["Dix-huit plis par ravioli. C'est ma grand-mère qui l'a dit.", "Vapeur ou grillés ? Les deux, bien sûr."]
		"sushi":
			return ["Le riz d'abord. Le poisson ensuite. Le riz d'abord.", "Une assiette rouge, c'est du thon. Une jaune, c'est une surprise."]
		"cafe":
			return ["Le latte, je dessine un chat dessus. Ou un nuage. Ça dépend du chat.", "Le café des Hauts, il pousse sur les toits. Si, si."]
		"boulangerie":
			return ["Le pain au melon n'a pas de melon. Mais il a un cœur.", "Je me lève à trois heures. Mon four aussi."]
		"bulles":
			return ["Les perles, c'est du tapioca. Pas des vraies perles. On me le demande souvent.", "Thé au lait, perles, glace : la sainte trinité."]
		"jus":
			return ["Mangue, citron vert, une feuille de menthe. Le secret, c'est la menthe.", "Les fruits arrivent du Marché du Port à l'aube."]
		"pharmacie":
			return ["Un pansement avec des dinosaures ? J'en ai.", "Buvez de l'eau. C'est mon conseil pour tout."]
		"electronique":
			return ["Ce téléphone se plie en quatre. Moi aussi, pour mes clients.", "Les implants, c'est au fond. Les piles, à la caisse."]
		"mode":
			return ["Le jaune, c'est la couleur de la saison. Encore.", "Les manches longues sont revenues. Elles reviennent toujours."]
		"librairie":
			return ["Le tome douze est sorti. Les gens ont fait la queue toute la nuit.", "Un livre, c'est une porte. Et les portes, ici, on aime ça."]
		"tatoueur":
			return ["Le dragon, c'est le plus demandé. Puis la carpe. Puis le chat.", "Mes tatouages éphémères partent au troisième bain. Garanti."]
		"reparation":
			return ["Ce robot a avalé une clé à molette. Ne me demande pas comment.", "Un coup de tournevis, un peu d'huile, et un mot gentil. Ça marche à tous les coups."]
		"epicerie":
			return ["Les mandarines du Sud, elles ont le soleil dedans.", "Le riz, on le pèse à la main. Comme mon père."]
		"jeux":
			return ["Le record de la machine trois ? C'est encore Turbo.", "Ne tape pas sur les boutons. Caresse-les."]
		"karaoke":
			return ["La cabine est insonorisée. Enfin… presque.", "La chanson la plus chantée ici ? « Le Néon de mon cœur »."]
		"agence":
			return ["Un studio au quarantième étage, vue sur la baie : une affaire !", "Les voyages vers les Îles Flottantes sont en promotion."]
		"coiffeur":
			return ["Une frange ? Courageux.", "J'ai coupé les cheveux de la mairesse. Chut, c'est un secret."]
		"poissonnerie":
			return ["Il est frais, mon poisson ! Il nageait encore ce matin !", "Le mérou, c'est pour les grandes occasions."]
		"cybercafe":
			return ["Le wifi, c'est le mot de passe qui est écrit au plafond.", "Poste six, il y a un champion qui ne dort jamais."]
		"bijoux":
			return ["Le jade porte bonheur. Le diamant, il porte surtout le prix.", "Cette montre a cent ans. Elle est encore à l'heure."]
		"fleuriste":
			return ["Les tournesols se tournent vers les néons, la nuit. Je ne sais pas pourquoi.", "Une rose rouge, c'est pour dire je t'aime. Une jaune, merci."]
		"a_louer":
			return ["Imaginez une boulangerie ici. Ou un aquarium. Ou les deux !", "Le loyer ? On en parle après la visite."]
	return ["Bonjour !"]


static func lignes_second(met: String) -> Array:
	match met:
		"ramen", "raviolis":
			return ["Une commande ! Deux bols !", "Attention, c'est chaud !", "Le bouillon a besoin de toi, chef !"]
		"agence":
			return ["Je vous écoute… oui… un trois-pièces avec terrasse…", "Le dossier est presque complet !"]
	return ["J'arrive, j'arrive !"]


static func lignes_client(met: String, rng: RandomNumberGenerator) -> Array:
	var communes: Array = [
		["Il fait bon, ici.", "Je cherche un cadeau pour ma sœur.", "Je passe tous les jours devant. Aujourd'hui, j'entre !"],
		["Les prix ont encore monté, non ?", "Tu as vu les néons de la rue ? Ils ont changé de couleur.", "Ma grand-mère venait déjà ici."],
		["Hm… lequel prendre ?", "Je reviens, j'ai oublié mon portefeuille… ah non, il est là.", "C'est mon endroit préféré du quartier."],
	]
	var propres: Array = []
	match met:
		"konbini":
			propres = ["Un onigiri au saumon et un thé. Le petit-déjeuner des champions.", "Je viens pour les bonbons à la prune. Chut."]
		"ramen", "raviolis":
			propres = ["Le meilleur bol de la ville. Je l'ai noté dans mon carnet.", "Je viens ici depuis vingt ans. Le chef n'a pas changé. Le bol non plus."]
		"sushi":
			propres = ["Encore une assiette jaune ! Je veux savoir ce que c'est.", "Sept assiettes. Mon record, c'est douze."]
		"cafe":
			propres = ["Le chat dessiné dans ma tasse me regarde. Je n'ose pas le boire.", "J'écris mon roman, ici. Chapitre un… depuis trois ans."]
		"laverie":
			propres = ["Encore une chaussette perdue. C'est la machine trois, j'en suis sûr.", "J'adore regarder le linge tourner. C'est mieux que la télé."]
		"librairie":
			propres = ["Chut… j'arrive au moment où le dragon parle.", "Le tome douze ! Enfin !"]
		"jeux":
			propres = ["Encore une partie et je rentre. Promis.", "J'ai battu Turbo ! … Dans mes rêves."]
		"coiffeur":
			propres = ["Juste les pointes. JUSTE les pointes.", "Je ressors toujours avec quinze ans de moins."]
		"pharmacie":
			propres = ["J'ai éternué quatre fois ce matin. C'est grave, docteur ?", "Un sirop au miel, s'il vous plaît."]
		"poissonnerie":
			propres = ["Il me faut le plus beau maquereau. C'est pour un anniversaire.", "Ça sent la mer. J'adore."]
		"karaoke":
			propres = ["Je chante après lui. J'ai le trac !", "Ma chanson, c'est « Le Néon de mon cœur ». Évidemment."]
		"bulles", "jus":
			propres = ["Double perles, sans glace, beaucoup de lait.", "Je les collectionne, les gobelets. J'en ai quarante-deux."]
	return communes[rng.randi() % communes.size()] + propres


# =================================================================== le menu de la boutique

static func menu(met: String, nom: String) -> Dictionary:
	var m := {"bonjour": "Bonjour ! Que puis-je pour toi ?", "vend": {}, "achete": {}, "infos": []}
	match met:
		"konbini":
			m["bonjour"] = "Bienvenue au %s ! Onigiris, bentos, boissons fraîches… On a tout, tout le temps." % nom
			m["vend"] = {"onigiri": 4, "bento": 9, "pain_melon": 4, "soda_neon": 6, "the_vert": 3, "jus_pomme": 5}
			m["infos"] = ["Un konbini, c'est une petite boutique qui ne ferme jamais. Il y en a un à chaque coin de rue, à Néopolis. On y paie ses factures, on y achète son déjeuner, on y attend la pluie.",
				"Les onigiris, c'est du riz en triangle, avec quelque chose dedans : du saumon, du thon, une prune salée. Le plastique s'ouvre en trois coups. Un, deux, trois.",
				"La nuit, ce sont les androïdes qui tiennent la caisse. Ils ne s'ennuient jamais : ils comptent les étoiles par la vitre."]
		"laverie":
			m["bonjour"] = "Bienvenue à la laverie ! Une machine, c'est cinq pièces. La lessive est comprise, le parfum aussi."
			m["vend"] = {"soda_neon": 6}
			m["infos"] = ["La laverie est ouverte jour et nuit. Le soir, des étudiants viennent y réviser : le bruit des machines ne les endort pas, il les berce.",
				"Personne ne sait où vont les chaussettes perdues. Une théorie dit qu'elles partent vivre sur une île à elles."]
		"ramen":
			m["bonjour"] = "Irasshai ! Un bol ? Le tonkotsu est prêt, le bouillon a mijoté toute la nuit."
			m["vend"] = {"nouilles_neo": 12, "the_vert": 3}
			m["infos"] = ["Un bon ramen, c'est quatre choses : le bouillon, les nouilles, la sauce, et ce qu'on pose dessus. Et une cinquième : la patience.",
				"Le tonkotsu, c'est un bouillon d'os qu'on fait mijoter dix-huit heures, jusqu'à ce qu'il devienne blanc comme du lait.",
				"À Néopolis, on mange les nouilles en faisant du bruit. Ça veut dire « c'est délicieux ». Et ça les refroidit."]
		"raviolis":
			m["bonjour"] = "Bienvenue ! Des raviolis vapeur, grillés, à la ciboulette, au porc… Tout est fait main, ici."
			m["vend"] = {"gyoza": 8, "the_vert": 3}
			m["infos"] = ["Les gyozas, on les grille d'un côté et on les cuit à la vapeur de l'autre. Croustillant dessous, fondant dessus.",
				"Ma grand-mère pliait les raviolis les yeux fermés. Moi, je les ouvre encore un peu."]
		"sushi":
			m["bonjour"] = "Irasshaimase ! Assieds-toi au tapis : chaque couleur d'assiette a son prix."
			m["vend"] = {"plateau_sushi": 14, "the_vert": 2}
			m["infos"] = ["Le tapis roulant des sushis, c'est un inventeur de Néopolis qui en a eu l'idée en regardant une usine de bouteilles. Depuis, les sushis font le tour du monde. Enfin, de la salle.",
				"Le riz des sushis, on le lave sept fois. Le chef dit qu'au huitième, il perd son âme."]
		"cafe":
			m["bonjour"] = "Bienvenue au %s ! Un café ? Un latte ? Une part de gâteau au thé vert ?" % nom
			m["vend"] = {"cafe_latte": 5, "gateau_matcha": 6}
			m["infos"] = ["Ici, on prend son temps. Personne ne te pressera de finir ta tasse, même si tu restes jusqu'à la fermeture.",
				"Le dessin sur le latte, c'est de la mousse de lait versée doucement. Un cœur, une feuille, un chat. Les chats, c'est le plus dur."]
		"boulangerie":
			m["bonjour"] = "Bonjour ! Croissants, baguettes, pains au melon… Tout sort du four."
			m["vend"] = {"croissant": 4, "baguette": 4, "pain_melon": 4}
			m["infos"] = ["Le pain au melon, c'est une brioche couverte d'une pâte sablée, quadrillée comme une écorce de melon. Il n'y a pas de melon dedans. Juste de la gourmandise.",
				"On fait la première fournée à quatre heures du matin. La deuxième, quand la première est finie."]
		"bulles":
			m["bonjour"] = "Hello ! Thé au lait, thé aux fruits, avec des perles, sans perles… Qu'est-ce que je te sers ?"
			m["vend"] = {"the_perles": 6}
			m["infos"] = ["Les perles de tapioca, c'est fait avec une racine qui s'appelle le manioc. On les cuit jusqu'à ce qu'elles soient moelleuses, puis on les trempe dans du sirop.",
				"La grosse paille, c'est pour aspirer les perles. Attention : elles arrivent toutes en même temps."]
		"jus":
			m["bonjour"] = "Salut ! Mangue, ananas, citron vert, kiwi… On presse tout devant toi."
			m["vend"] = {"jus_mangue": 5, "jus_pomme": 4}
			m["achete"] = {"pomme": 1, "noix_coco": 3}
			m["infos"] = ["Un jus pressé minute garde toutes ses vitamines. Un jus qui attend, il les perd une par une.",
				"Nos noix de coco viennent de la jungle de l'Île du Départ. Si tu en as, je te les rachète !"]
		"pharmacie":
			m["bonjour"] = "Bonjour ! Un pansement, un sirop, un conseil ?"
			m["vend"] = {"pastilles_miel": 4, "sirop_toux": 8}
			m["infos"] = ["La croix verte, c'est le signe des pharmacies dans tout l'archipel. La nuit, il y en a toujours une ouverte : celle de garde.",
				"Le meilleur médicament, c'est le sommeil. Le deuxième, c'est la soupe de ta grand-mère. Le troisième, c'est moi."]
		"electronique":
			m["bonjour"] = "Bienvenue chez %s ! Robots de poche, gadgets, pièces… Et si tu as des cristaux, je les rachète !" % nom
			m["vend"] = {"robot_poche": 25}
			m["achete"] = {"eclat_cristal": 10, "cristal_astral": 14, "fragment_meteorite": 18}
			m["infos"] = ["Les puces de nos téléphones sont faites avec des éclats de cristal. Plus le cristal est pur, plus le téléphone est rapide. Et plus il chauffe.",
				"Les implants, c'est pour ceux qui veulent voir la nuit, entendre de loin ou se souvenir de tout. Moi, je préfère mon carnet."]
		"mode":
			m["bonjour"] = "Bienvenue à %s ! La nouvelle collection est arrivée : les foulards de soie sont magnifiques." % nom
			m["vend"] = {"foulard_neo": 18}
			m["infos"] = ["La mode de Néopolis, c'est un mélange : un kimono et des baskets, un costume et des lunettes lumineuses. Tout va avec tout, si on le porte avec assurance.",
				"Les mannequins de la vitrine, on les change tous les lundis. Celui de gauche a un prénom : Gustave. Ne me demande pas pourquoi."]
		"librairie":
			m["bonjour"] = "Bonjour… Mangas, romans, beaux livres… Prends ton temps, le fauteuil est libre."
			m["vend"] = {"manga_neo": 7}
			m["achete"] = {"fanzine": 3, "manga_neo": 3}
			m["infos"] = ["Le manga le plus lu de Néopolis, c'est « Les Mondes de Travers ». L'histoire d'un voyageur qui va d'île en île. Il paraît que c'est inspiré d'une histoire vraie.",
				"Les vieux livres, je les rachète. Chaque livre a déjà vécu une vie. Je lui en offre une deuxième."]
		"tatoueur":
			m["bonjour"] = "Salut. Ici, je fais des tatouages éphémères : ils partent au troisième bain. Tu choisis un dessin ?"
			m["infos"] = ["Un tatouage éphémère, c'est une encre douce qui reste quelques jours. Parfait pour essayer. Ou pour une fête.",
				"Les dessins aux murs, je les ai tous faits. Le dragon, c'est mon préféré. Il me ressemble, paraît-il."]
		"reparation":
			m["bonjour"] = "Salut ! Robots, grille-pain, réveils qui parlent… Je répare tout. Et je rachète les boulons, les ressorts, les engrenages !"
			m["vend"] = {"robot_poche": 22}
			m["achete"] = {"boulon": 2, "ressort": 3, "engrenage": 4, "minerai_fer": 3}
			m["infos"] = ["Les robots de Néopolis, il faut leur parler gentiment pendant qu'on les répare. Ils guérissent plus vite.",
				"Mon plus beau travail ? Un robot balayeur qui voulait devenir chanteur. Maintenant, il chante en balayant."]
		"epicerie":
			m["bonjour"] = "Bonjour ! Des fruits frais, du riz, des épices… Et je rachète ce que tu cueilles !"
			m["vend"] = {"pomme": 2, "onigiri": 4}
			m["achete"] = {"pomme": 1, "baies": 1, "champignon": 1, "noix_coco": 3, "tomate_coeur": 2, "miel": 5}
			m["infos"] = ["Les fruits viennent de toutes les îles : les pommes du Départ, les tomates d'Al Dente, le miel des Elfes. Néopolis ne fait pas pousser grand-chose, à part des immeubles.",
				"Si tu cueilles des baies, des champignons, du miel, apporte-les-moi. Je te les rachète au juste prix."]
		"jeux":
			m["bonjour"] = "Bienvenue dans la salle ! Une partie, c'est deux pièces. Le record de la maison est au mur."
			m["infos"] = ["Les bornes, ce sont des jeux d'avant. On les répare, on les garde, on les aime. Certaines ont plus de trente ans.",
				"Le dimanche, il y a un tournoi. Le gagnant a son nom sur le tableau. Pendant une semaine."]
		"karaoke":
			m["bonjour"] = "Bienvenue ! La cabine, c'est six pièces la chanson. Micro, écran, boule à facettes compris."
			m["vend"] = {"soda_neon": 6}
			m["infos"] = ["Le karaoké, ça veut dire « orchestre vide ». La musique est là, les paroles défilent, il ne manque que toi.",
				"La cabine est insonorisée. Enfin, presque : la boulangerie d'à côté connaît toutes nos chansons par cœur."]
		"agence":
			m["bonjour"] = "Bienvenue chez %s ! Asseyez-vous. Un appartement ? Un voyage ? Une assurance contre les pigeons ?" % nom
			m["infos"] = ["À Néopolis, on vit en hauteur. Le plus haut appartement est au cent quatre-vingt-dixième étage de la Tour Axiome. Il y a un ascenseur, heureusement.",
				"L'assurance contre les pigeons, c'est notre meilleure vente. Ils sont partout. Et ils sont malins."]
		"coiffeur":
			m["bonjour"] = "Bonjour ! Une coupe, c'est huit pièces. Assieds-toi dans le fauteuil, je m'occupe de tout."
			m["infos"] = ["La coupe la plus demandée cette année : les cheveux bleus, la mèche sur le côté. L'année dernière, c'était le rose. L'année prochaine… on verra.",
				"Un bon coiffeur écoute. Je connais tous les secrets du quartier. Mais je ne dis rien. Presque rien."]
		"poissonnerie":
			m["bonjour"] = "Bonjour ! Sardines, maquereaux, dorades… Tout est frais du matin. Et si tu pêches, je te rachète ta pêche !"
			m["vend"] = {"sardine": 3, "maquereau": 6, "dorade": 9}
			m["achete"] = {"sardine": 1, "maquereau": 3, "dorade": 4, "bar": 4, "poisson_perroquet": 6, "merou": 10}
			m["infos"] = ["Les bateaux rentrent au Quai avant l'aube. À six heures, tout est déjà sur la glace.",
				"Un poisson frais, ça se voit à l'œil : il doit être brillant et bombé. Comme le tien quand tu as faim."]
		"cybercafe":
			m["bonjour"] = "Bienvenue au cyber ! Un poste, c'est trois pièces. Réseau rapide, chaise confortable, boissons au distributeur."
			m["infos"] = ["Sur le Réseau, on trouve de tout : les nouvelles des îles, des recettes, des jeux, des rumeurs. Surtout des rumeurs.",
				"Le poste six, il y a un garçon qui y joue depuis trois jours. Je lui apporte des onigiris."]
		"bijoux":
			m["bonjour"] = "Bonjour, bienvenue. Bijoux, montres, jade… Et si vous avez des trésors, je les estime et je les rachète."
			m["vend"] = {"bague_jade": 40}
			m["achete"] = {"perle": 12, "bague": 18, "rubis": 30, "piece_or": 15, "pepite_or": 22, "corail_rouge": 8, "coquillage": 3}
			m["infos"] = ["Le jade, c'est la pierre de la chance, à Néopolis. On en offre à la naissance, au mariage, et pour les examens.",
				"Une perle, il faut huit ans à une huître pour la faire. Je les paie comme le mérite le travail."]
		"fleuriste":
			m["bonjour"] = "Bonjour ! Un bouquet ? Les pivoines sont superbes, et les tournesols se tiennent bien droits."
			m["vend"] = {"bouquet_neo": 9}
			m["infos"] = ["À Néopolis, il n'y a pas beaucoup de jardins. Alors on met des fleurs partout : aux fenêtres, sur les toits, dans les boutiques.",
				"Les fleurs, il faut leur changer l'eau tous les deux jours. Et leur parler. Pas trop fort."]
		"a_louer":
			m["bonjour"] = "Bonjour ! Vous visitez ? Soixante mètres carrés, une belle vitrine, une rue passante… Imaginez !"
			m["infos"] = ["Avant, il y avait une boutique de parapluies, ici. Puis un vendeur de bonsaïs. Puis un magasin de chaussettes dépareillées. Ça n'a pas marché.",
				"Le loyer ? Hm. On en parle quand vous aurez signé. Je veux dire : quand vous aurez visité."]
	return m


## Ce qu'on mange (ou boit) sur place : [objet, prix, quand ça arrive, quand c'est fini, soin (99 : tous les cœurs)]
static func plats(met: String) -> Array:
	match met:
		"ramen":
			return [["nouilles_neo", 14, "Le bol arrive, fumant : un bouillon doré, des nouilles, un œuf mollet, du porc fondant, des pousses de bambou. On l'entend presque chanter.",
				"Tu as tout mangé, même le bouillon (c'est un compliment, ici). Le chef hoche la tête, content. Tous tes cœurs sont revenus.", 99],
				["the_vert", 3, "Un petit bol de thé vert, brûlant, posé devant toi.", "Le thé t'a réchauffé jusqu'au bout des doigts.", 2]]
		"raviolis":
			return [["gyoza", 10, "Une assiette de raviolis grillés arrive, dorés dessous, une petite coupelle de sauce à côté.",
				"Il n'en reste plus un. Tu as même saucé l'assiette. Tous tes cœurs sont revenus.", 99],
				["the_vert", 3, "Un petit bol de thé vert, brûlant, posé devant toi.", "Le thé t'a réchauffé jusqu'au bout des doigts.", 2]]
		"sushi":
			return [["plateau_sushi", 16, "Tu attrapes les assiettes au passage : saumon, thon, concombre, une omelette sucrée, un rouleau tout rond…",
				"Six assiettes empilées devant toi. Le chef te salue d'un coup de couteau dans les airs. Tous tes cœurs sont revenus.", 99],
				["the_vert", 2, "Une tasse de thé vert, que tu remplis toi-même au petit robinet du comptoir.", "Le thé chaud fait du bien après le poisson froid.", 2]]
		"konbini":
			return [["bento", 9, "Le vendeur réchauffe ton bento au micro-ondes (bip !) et te l'apporte au comptoir de la vitre : du riz, du poulet, des légumes, un œuf roulé.",
				"Tu as mangé en regardant passer la ville. Tous tes cœurs sont revenus.", 99],
				["onigiri", 4, "Un onigiri au saumon. Tu l'ouvres en trois coups, comme on t'a appris.", "Le riz, l'algue qui craque, le saumon… Simple et parfait.", 3]]
		"cafe":
			return [["cafe_latte", 5, "Un latte arrive, avec un chat dessiné dans la mousse. Il te regarde.", "Tu as bu le chat. Il était délicieux. Tu te sens bien réveillé.", 2],
				["gateau_matcha", 6, "Une part de gâteau au thé vert, verte comme une forêt, et une petite fourchette.", "Il ne reste que des miettes. Tu te sens léger et content.", 4]]
		"bulles":
			return [["the_perles", 6, "Un grand gobelet de thé au lait, les perles au fond, une grosse paille. Ça fait un bruit très drôle quand on aspire.",
				"Tu as aspiré la dernière perle. Victoire !", 3]]
		"jus":
			return [["jus_mangue", 5, "Un grand verre de jus de mangue pressé devant toi, une feuille de menthe dessus.", "Tu as tout bu d'un trait. Tu as le soleil dans la bouche.", 3]]
	return []


## Les services : [id, ce qu'on demande, prix]
static func services(met: String) -> Array:
	match met:
		"laverie":
			return [["lessive", "Faire une lessive", 5]]
		"pharmacie":
			return [["soins", "Faire soigner mes bobos", 10], ["tension", "Prendre ma tension", 0]]
		"electronique":
			return [["casque", "Essayer le casque de réalité virtuelle", 0]]
		"mode":
			return [["essayage", "Passer en cabine d'essayage", 0]]
		"librairie":
			return [["lire", "Feuilleter un livre au hasard", 0]]
		"tatoueur":
			return [["tatouage", "Un tatouage éphémère", 6]]
		"reparation":
			return [["revision", "Faire réviser mon équipement", 4]]
		"jeux":
			return [["partie", "Jouer une partie", 2]]
		"karaoke":
			return [["karaoke", "Louer la cabine et chanter", 6]]
		"agence":
			return [["annonces", "Regarder les annonces", 0], ["voyage", "Rêver d'un voyage", 0]]
		"coiffeur":
			return [["coupe", "Une coupe", 8]]
		"cybercafe":
			return [["poste", "Louer un poste", 3]]
		"fleuriste":
			return [["conseil_fleurs", "Demander quelle fleur offrir", 0]]
		"konbini":
			return [["journal", "Lire le journal du jour", 1]]
		"boulangerie":
			return [["gouter", "Goûter le pain du jour", 0]]
		"poissonnerie":
			return [["peche", "Demander la pêche du jour", 0]]
		"bijoux":
			return [["estimer", "Faire estimer un trésor", 0]]
		"a_louer":
			return [["visite", "Faire le tour du local", 0]]
	return []


## Ce que disent les services : {dit : le vendeur, msg : ce qui se passe}
static func service(id: String, rng: RandomNumberGenerator, st: Dictionary) -> Dictionary:
	match id:
		"lessive":
			return {"dit": "La machine du milieu. Assieds-toi sur le banc, ça tourne vingt secondes… je veux dire vingt minutes.", "msg": "Tu mets ton linge dans le hublot, une dosette de lessive, et la machine se met à tourner. Il n'y a plus qu'à attendre."}
		"lessive_fin":
			return {"msg": "Bip ! Ton linge est propre, chaud, et il sent la lavande. Pas une chaussette perdue. (La machine trois n'a rien mangé, cette fois.)"}
		"soins":
			return {"dit": "Montre-moi ça… Hm. Un peu de désinfectant, un pansement, et un bonbon au miel.", "msg": "La pharmacienne nettoie tes égratignures, pose deux pansements à pois et te donne un bonbon au miel. Tous tes cœurs sont revenus."}
		"tension":
			var t: Array = ["Douze, huit. Parfait. Tu peux repartir à l'aventure.", "Onze, sept. Un peu bas… Mange un onigiri en sortant.", "Treize, huit. Tu as couru ? Respire un peu."]
			return {"dit": str(t[rng.randi() % t.size()]), "msg": "Tu glisses ton bras dans le brassard. Il serre, il serre… puis il souffle. Pfff."}
		"casque":
			return {"dit": "Mets-le… Voilà. Alors ?", "msg": "Tu enfiles le casque. Tu te retrouves… dans une boutique d'électronique, à Néopolis, un casque sur la tête. C'est étrangement familier. Tu le retires très vite."}
		"essayage":
			return {"dit": "La cabine est au fond. Prends ce que tu veux !", "msg": ""}
		"essayage_fin":
			var e: Array = ["Tu ressors de la cabine en kimono à fleurs et baskets lumineuses. La vendeuse applaudit. Tu remets tes habits : tu es très bien comme tu es.",
				"Tu ressors en costume rayé, trop grand de trois tailles. Tout le monde rit, toi aussi. Tu rends le costume.",
				"Tu ressors avec un chapeau de paille et des lunettes en forme d'étoile. Un client prend une photo. Tu reposes tout, un peu à regret."]
			return {"msg": str(e[rng.randi() % e.size()])}
		"lire":
			var l: Array = ["Tu ouvres un manga au hasard : un chat-robot qui veut devenir pâtissier. Tu lis trois pages. Puis dix. Le libraire sourit.",
				"Tu ouvres un vieux livre de voyage : « Les Îles qu'on ne voit qu'une fois ». Une carte tombe de ses pages. Tu la remets en place, soigneusement.",
				"Tu ouvres un livre de recettes : « Cent façons de cuire le riz ». La quatre-vingt-septième a l'air très compliquée.",
				"Tu ouvres un recueil de poèmes. Le premier dit : « La ville dort, ses néons rêvent. » Tu restes un moment à y penser."]
			return {"dit": "Prends ton temps. Les livres ne sont pas pressés.", "msg": str(l[rng.randi() % l.size()])}
		"tatouage":
			var d: Array = ["un petit dragon vert", "une carpe qui saute", "une fleur de cerisier", "un chat qui dort", "une étoile filante"]
			var x: String = d[rng.randi() % d.size()]
			return {"dit": "Ne bouge pas… voilà.", "msg": "Le tatoueur dessine %s sur ton poignet, à l'encre douce. Ça chatouille. Il partira au troisième bain : en attendant, tu le regardes souvent." % x}
		"revision":
			return {"dit": "Un peu d'huile, un coup de chiffon… Tes affaires vont mieux que les miennes !", "msg": "Le réparateur passe tes affaires une à une sous sa loupe, resserre une boucle, graisse une charnière, et te rend tout, brillant comme neuf."}
		"partie":
			var sc: int = rng.randi_range(800, 14000)
			var best: int = int(st.get("record250", 0))
			st["record250"] = maxi(best, sc)
			if sc > best and best > 0:
				return {"dit": "Nouveau record pour toi !", "msg": "Tu glisses le jeton. Pixels, sauts, explosions… %d points ! Ton nouveau record (l'ancien : %d)." % [sc, best]}
			return {"dit": "Pas mal, pas mal !", "msg": "Tu glisses le jeton. Pixels, sauts, explosions… %d points ! Turbo, lui, en fait cinquante mille. Mais Turbo ne dort jamais." % sc}
		"karaoke":
			return {"dit": "La cabine est à toi ! Choisis ta chanson.", "msg": ""}
		"karaoke_fin":
			var k: Array = ["Tu chantes « Le Néon de mon cœur ». Faux, mais avec tout ton cœur. Quand tu ressors, quelqu'un applaudit dans la salle d'attente.",
				"Tu chantes « La Pluie sur les Hauts », une chanson triste qui finit bien. La boule à facettes tourne. Tu as un peu la voix cassée, et un grand sourire.",
				"Tu chantes « Le Robot amoureux ». Au refrain, tu fais même la danse du robot. Le vendeur, derrière la vitre, fait la danse aussi."]
			return {"msg": str(k[rng.randi() % k.size()])}
		"annonces":
			var a: Array = ["« Studio au 140e étage, vue imprenable, ascenseur parfois. Pigeons non compris. »",
				"« Charmante capsule de nuit, 2 m², très lumineuse (néon intégré). Idéal pour dormir. Seulement pour dormir. »",
				"« Maison flottante, Île de la Baie, à rénover. Flotte encore. »",
				"« Loft d'artiste, ancien atelier de robots. Quelques robots encore présents. Ils sont gentils. »"]
			return {"dit": "Regardez celle-ci, une affaire !", "msg": "Tu lis une annonce : %s" % str(a[rng.randi() % a.size()])}
		"voyage":
			var v: Array = ["Les Îles Flottantes, au-dessus des nuages", "le Désert des Trois Soleils", "le Dôme d'Azur, au fond de la mer", "l'Île Crayonnée, où tout est dessiné"]
			return {"dit": "Ah, un rêveur ! Regardez cette brochure…", "msg": "L'hôtesse te montre une brochure : « Une semaine à %s, tout compris ». Tu y es peut-être déjà allé. Tu souris." % str(v[rng.randi() % v.size()])}
		"coupe":
			return {"dit": "Assieds-toi, je m'occupe de tout.", "msg": ""}
		"coupe_fin":
			var c: Array = ["Shampoing, coupe, brushing… Tu te regardes dans le miroir : c'est toi, mais en mieux. Le coiffeur hoche la tête, fier de lui.",
				"Le coiffeur coupe, peigne, coupe encore, en te racontant toute la vie du quartier. Tu ressors coiffé de frais, et au courant de tout.",
				"Une petite coupe, rien de trop. « Juste les pointes », comme tu as dit. Et une mèche bleue, en cadeau, qui partira au premier shampoing."]
			return {"msg": str(c[rng.randi() % c.size()])}
		"poste":
			return {"dit": "Poste quatre. Le mot de passe est écrit au plafond.", "msg": "Tu t'installes devant l'écran. Le Réseau s'ouvre : des nouvelles, des rumeurs, des messages…"}
		"conseil_fleurs":
			var fl: Array = ["Une pivoine, pour dire « tu comptes pour moi ». Une marguerite, pour dire « tu me fais rire ». Un tournesol, pour dire « tu es mon soleil ».",
				"Pour s'excuser : des tulipes blanches. Pour remercier : des roses jaunes. Pour rien du tout : des marguerites. C'est le plus beau des cadeaux, celui pour rien."]
			return {"dit": str(fl[rng.randi() % fl.size()]), "msg": ""}
		"journal":
			var j: Array = ["« La Tour Axiome fête ses dix ans : feu d'artifice samedi sur la Baie. »", "« Un robot balayeur remporte le concours de chant du Quartier des Arcades. »",
				"« Pigeons : la mairie lance une grande enquête. Les pigeons refusent de répondre. »", "« Le monorail aura trois minutes de retard demain. Il s'en excuse d'avance. »"]
			return {"dit": "Voilà ! Encore tout chaud.", "msg": "Tu lis la une du journal : %s" % str(j[rng.randi() % j.size()])}
		"gouter":
			var hero_msg: String = "Le boulanger te tend un petit morceau de pain encore tiède. La croûte craque, la mie fond. Tu en reprendrais bien."
			return {"dit": "Goûte-moi ça ! C'est le pain du jour.", "msg": hero_msg}
		"peche":
			var p: Array = ["Ce matin, les maquereaux sont arrivés par centaines. Ils brillent comme des pièces neuves.", "La dorade est magnifique aujourd'hui. Et j'ai un mérou, un seul, pour les grandes occasions.",
				"Les sardines, il y en a tellement que les mouettes font la queue devant la porte."]
			return {"dit": str(p[rng.randi() % p.size()]), "msg": ""}
		"estimer":
			return {"dit": "Montrez-moi… Les perles, les bagues, les rubis, l'or : je vous en donne un bon prix. Regardez dans le menu, ce que j'achète !", "msg": ""}
		"visite":
			return {"dit": "Ici, la vitrine. Là, le fond. Et là… encore le fond. Voilà, vous avez tout vu !", "msg": "Tu fais le tour du local vide. Ça sent la peinture fraîche. Tu imagines une boutique à toi, ici. Une boutique de quoi ? Tu y penseras."}
	return {"dit": "", "msg": ""}


## Ce qu'on lit sur le Réseau (au cybercafé)
static func reseau(rng: RandomNumberGenerator) -> String:
	var r: Array = [
		"Sur le Réseau : « Quelqu'un a vu le Grand Moaï cligner des yeux ? Ma cousine dit que oui. »",
		"Sur le Réseau : « Recette du jour : les nouilles froides au sésame. Facile, rapide, et on peut les manger au karaoké. »",
		"Sur le Réseau : « Concours : qui trouvera la plus vieille borne d'arcade de Néopolis ? Indice : elle dit encore BIP-BOOP. »",
		"Sur le Réseau : « Les pigeons de la Place ont appris à ouvrir les sacs de chips. La mairie est inquiète. »",
		"Sur le Réseau, un message pour toi ? Non… pour « le voyageur ». Il dit : « Bonne route ! » Signé : un ami.",
		"Sur le Réseau : « Météo : nuit claire, néons brillants, vent léger du Quai. Parfait pour une promenade. »",
		"Sur le Réseau : « Kira a dansé quatre heures sans s'arrêter devant l'Arcade. La foule en redemande. »",
	]
	return str(r[rng.randi() % r.size()])


# =================================================================== ce qu'on dit en commandant

static func pas_assez() -> String:
	return "Oh… il te manque quelques pièces. Reviens quand ta bourse sera plus ronde !"


static func installe_toi() -> String:
	return "Installe-toi, ça arrive tout de suite !"


static func choisis_place() -> String:
	return "Choisis une place libre et assieds-toi : on te sert à ta place."
