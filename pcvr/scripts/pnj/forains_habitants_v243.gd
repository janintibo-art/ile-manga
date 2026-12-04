extends RefCounted
## V243 : les forains du Parc du Volcan (l'Île Foraine). Le parc est « au temps des dinosaures » : les
## forains travaillent costumés en gens des cavernes (des peaux tachetées, rayées, des bandeaux), sauf la
## paléontologue, qui est une vraie savante. Ils arrivent le matin par le ponton, repartent le soir à 23 h.
##  - Rocco Mammouth, le fondateur et directeur du parc (la voix qui porte, le haut-de-forme, la cape de
##    léopard) : il a creusé le parc lui-même, et c'est en creusant qu'il a trouvé les Os du Géant ;
##  - Ida Galet, la guichetière (elle compte les pièces comme des galets, et fait des jeux de mots sur les
##    cailloux) ;
##  - Brutus Basalte, le chef de quai du Grand Frisson : un géant très doux… qui a le vertige ; il n'est
##    jamais monté dans le grand huit ;
##  - Nina Fumerolle, au Marteau : ancienne acrobate, elle ne vit que pour la tête en bas ;
##  - Papy Obsidienne, à la Chute, au sommet du volcan : il vivait là-haut bien avant le parc, et il parle
##    au volcan (qui dort ; il ronfle un peu) ;
##  - Coralie Écume, à la Grande Balançoire, au bord de la mer : nageuse, ramasseuse de coquillages ;
##  - la Professeure Ambre Fossile, paléontologue : elle a dessiné les animaux du parc d'après les os, et
##    elle fouille encore autour des Os du Géant ;
##  - Grégoire Ritournelle, le musicien de la Place du Mât (un luth, des chansons sur les dinosaures) ;
##  - Jojo Balai, le balayeur, qui sait tout ce qui se passe dans le parc.
## V246 : les six forains des stands de l'allée (stands_v246) : Ugo Sagaie (le Lancer de Sagaies), Tonio Caillou
## (le Chamboule-Œufs), Perle Lagune (la Pêche aux Ammonites), Gaston Trouvaille (le Comptoir des Trouvailles),
## Bruno Braise (la Grillade du Mammouth), Lola Caramel (les Douceurs du Volcan).
## Tous des adultes. Leur corps : celui d'un habitant d'une autre île (clé « corps », des corps de
## figurants), retouché (« look64 ») : la peau, les cheveux, la tenue. Identifiants suffixés « _fo ».

const Azur = preload("res://scripts/pnj/azur_habitants_v56.gd")

const COMMON := {
	"au_revoir": [
		{"t": "À plus tard, {surnom} ! Et garde ton billet : il vaut pour toute la journée.", "si": {}, "geste": "salut"},
		{"t": "Bonne soirée ! Regarde les lampions sur la voie du Grand Frisson, la nuit : c'est le plus beau moment.", "si": {"soir": true}, "geste": "salut"},
	],
	"frappe": [
		{"t": "Hé ! Ici, on crie dans les manèges, pas sur les gens. Garde tes forces pour le Marteau.", "si": {}, "geste": "colere", "humeur": -0.4},
	],
	"cadeau_neutre": [{"t": "Pour moi ? Merci ! Je le range dans ma roulotte… enfin, dans ma poche. Je n'ai pas de roulotte.", "si": {}}],
	"cadeau_aime": [{"t": "{dernier_cadeau} ! Oh, tu sais faire plaisir. Si le volcan se réveille, je te garde une place devant.", "si": {}, "geste": "rire"}],
	"cadeau_deteste": [{"t": "Ah… merci. Je vais le donner à Grosse-Dent. Il mange tout, lui. Enfin, il ferait semblant.", "si": {}, "humeur": -0.1}],
	"cadeau_refus": [{"t": "Une arme dans un parc ? Non, non. Ici, les seuls dangers sont en bois et en acier, et ils sont très bien attachés.", "si": {}}],
	"souvenir": [{"t": "Bien sûr que je me souviens de toi ! Tu criais plus fort que tout le monde dans la boucle.", "si": {}, "geste": "rire"}],
	"quete_inconnue": [{"t": "Je n'ai rien perdu, moi. Demande à Jojo, le balayeur : il retrouve tout ce que les gens laissent tomber.", "si": {}}],
	"blague": [
		{"t": "Pourquoi les dinosaures n'allaient jamais dans les manèges ? Ils avaient peur de faire une chute… d'extinction.", "si": {}, "geste": "rire"},
		{"t": "Qu'est-ce qu'un tricératops sur le Marteau ? Un tri-cérato-hop !", "si": {}, "geste": "rire"},
	],
}

const BASE := {
	"prefixes": {
		"joie": ["Ouga ouga !", "Par les os du Géant !", "Ça, c'est du frisson !", "Youpi !"],
		"neutre": ["Voyons…", "Bon.", "Hmm.", "Alors…"],
		"triste": ["Oh là là…", "Pfff…", "Quelle misère…", "Bof."],
		"colere": ["Par le volcan !", "Grr !", "Nom d'un mammouth !", "Ça suffit !"],
	},
	"tics": ["Ouga !", "Accroche-toi bien.", "Ça secoue !", "Par le volcan."],
	"humeur_mots": [[0.6, "en pleine éruption de joie"], [0.25, "de bonne humeur"], [-0.25, "un peu éteint"], [-0.6, "tout refroidi"], [-2.0, "prêt à exploser"]],
	"surnoms": [[0, "visiteur"], [25, "habitué"], [50, "pilier du parc"], [75, "ami des forains"], [95, "forain d'honneur"]],
}

## Les peaux des costumes : [couleur, couleur des taches ou des rayures]
const LEOPARD := [[0.8, 0.6, 0.3], [0.2, 0.12, 0.06]]
const TIGRE := [[0.86, 0.48, 0.14], [0.12, 0.07, 0.04]]
const ZEBRE := [[0.9, 0.88, 0.82], [0.1, 0.09, 0.09]]
const OURS := [[0.4, 0.27, 0.16], [0.3, 0.2, 0.11]]
const LOUP := [[0.55, 0.54, 0.52], [0.38, 0.37, 0.36]]

const PEAU := [[1.0, 0.86, 0.74], [0.98, 0.8, 0.66], [0.92, 0.72, 0.56], [0.82, 0.6, 0.44], [0.66, 0.46, 0.34], [0.5, 0.34, 0.24]]


static func L(t: String, si: Dictionary = {}, geste: String = "") -> Dictionary:
	return Azur.L(t, si, geste)


## Une pièce de costume en peau de bête (taches : motif 4 ; rayures : motif 3)
static func _peau(v: String, p: Array, rayures: bool = false, echelle: float = 0.07) -> Dictionary:
	return {"v": v, "c": p[0], "c2": p[1], "motif": 3 if rayures else 4, "echelle": echelle, "tissu": "laine"}


static func _cuir(v: String, c: Array = [0.3, 0.19, 0.1]) -> Dictionary:
	return {"v": v, "c": c, "tissu": "cuir"}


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
	# (une fiche « azur », même vide : sans elle, le corps reçoit les accessoires de Barnabé, perroquet compris)
	if not out.has("azur"):
		out["azur"] = {}
	out = Azur.complete(out)
	out["groupe"] = "foraine"
	out["village"] = "foraine"
	out["maison"] = "ponton"
	# l'apparence sur le corps emprunté : la peau, les cheveux, la tenue de la fiche ; rien d'autre de l'ancien
	if out.has("corps") and out.has("costume"):
		var c: Dictionary = out["costume"]
		var t: Array = out.get("teinte", PEAU[1])
		var ch: Array = c.get("cheveux", [0.2, 0.13, 0.08])
		var lk: Dictionary = {"peau": t, "cheveux": ch, "poils": ch, "sourcils": [ch[0] * 0.85, ch[1] * 0.85, ch[2] * 0.85],
			"iris": c.get("yeux", [0.3, 0.22, 0.14]), "cheveux_style": str(c.get("coiffure", "court")), "barbe_style": str(c.get("barbe", "")),
			"barbe": ch, "tenue": c.get("tenue", [])}
		if c.has("levres"):
			lk["levres"] = c["levres"]
		if c.has("age"):
			lk["age"] = c["age"]
		out["look64"] = lk
	return out


static func all_profiles() -> Array:
	var out: Array = []
	for d in _all():
		out.append(complete(d))
	return out


static func _all() -> Array:
	return [
		# ================================================================ le directeur, l'entrée
		{"id": "rocco_fo", "nom": "Rocco Mammouth", "titre": "fondateur et directeur du Parc du Volcan", "corps": "f81_boucan_10", "vouvoie": true,
			"agenda": [[9, 12, "portail"], [12, 13, "banc_0"], [13, 19, "place_mat"], [19, 23, "portail"], [23, 9, "maison"]],
			"teinte": PEAU[2], "mj": {"objet": "canne"},
			"costume": {"cheveux": [0.1, 0.07, 0.05], "coiffure": "court", "barbe": "barbe_longue", "yeux": [0.3, 0.2, 0.12],
				"tenue": [_peau("tunique_haut", LEOPARD), _cuir("pantalon", [0.25, 0.16, 0.09]), _cuir("bottes"), _peau("cape", LEOPARD, false, 0.09),
					{"v": "ch_haut_de_forme", "c": [0.08, 0.07, 0.07], "tissu": "laine"}]},
			"humeur_base": 0.8, "traits": {"bavard": 1.0, "humour": 0.8, "curiosite": 0.5, "susceptible": 0.4, "rancunier": 0.2},
			"aime": {"chocolat_chaud": 2.0, "miel": 1.5, "tarte_figue": 2.0}, "deteste": {"gelee_slime": -1.5},
			"tics": ["Mesdames et messieurs !", "Approchez !", "Du jamais vu !", "Par les os du Géant !"],
			"surnoms": [[0, "cher visiteur"], [25, "cher habitué"], [50, "mon fidèle"], [75, "mon associé"], [95, "mon héritier"]],
			"repliques": {
				"accueil": [
					L("Mesdames et messieurs, approchez ! Bienvenue au Parc du Volcan, le seul parc de l'archipel bâti sur un volcan ! Rocco Mammouth, fondateur, directeur, et premier à crier dans le Grand Frisson.", {"visites_max": 1}, "salut"),
					L("{surnom} ! Vous revenez ! Le volcan aussi est content : il a fumé un petit rond, ce matin. Je l'ai pris pour un sourire.", {"visites_min": 2}, "rire"),
				],
				"humeur": [
					L("Formidable ! Trois trains sur la voie, maintenant. Avant, on attendait le train comme on attend une éruption : longtemps, et en regardant le ciel.", {}, "rire"),
					L("Le soir, j'aime regarder les lampions sur la voie. On dirait une rivière de lave, mais une rivière qui fait « wouhou ».", {"soir": true}),
				],
				"lui": [
					L("J'étais terrassier, autrefois. On m'a demandé de creuser une piscine, ici. J'ai creusé, creusé… et j'ai trouvé des os. Des os énormes. Alors j'ai oublié la piscine, et j'ai construit un parc autour des os.", {}),
					L("Le haut-de-forme, c'est pour qu'on me voie de loin. La cape de léopard, c'est pour le style. Les gens des cavernes n'avaient pas de haut-de-forme ? Ils avaient tort.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Le volcan ? Il dort depuis des siècles. La Professeure Ambre dit qu'il ronfle. Papy Obsidienne dit qu'il rêve. Moi, je dis qu'il nous écoute, et qu'il aime les cris de joie.", {}),
					L("Tout ce que vous voyez, les animaux, la Faille, les orgues de basalte, la voie du Grand Frisson : tout tient debout. J'ai vérifié chaque boulon moi-même. Deux fois. Bon, Brutus a vérifié une troisième fois.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Entre nous : Brutus, mon chef de quai, n'est jamais monté dans le Grand Frisson. Le plus grand gaillard de l'archipel a le vertige sur un tabouret.", {}, "rire"),
					L("Ida, au guichet, compte les pièces si vite qu'un jour, elle a compté une pièce qui n'était pas encore arrivée.", {}, "rire"),
				],
				"interpelle": [L("Approchez, approchez ! Les frissons n'attendent pas !", {"visites_max": 0}, "salut"), L("{surnom} ! Un dernier tour avant la fermeture ?", {"visites_min": 1}, "salut")],
			}},
		{"id": "ida_fo", "nom": "Ida Galet", "titre": "guichetière du Parc du Volcan", "corps": "f81_neo_11",
			"agenda": [[8, 23, "guichet"], [23, 8, "maison"]],
			"teinte": PEAU[0], "mj": {},
			"costume": {"cheveux": [0.62, 0.36, 0.16], "coiffure": "chignon", "yeux": [0.3, 0.45, 0.6], "levres": [0.7, 0.35, 0.35],
				"tenue": [_peau("tunique_haut", ZEBRE, true, 0.05), _peau("tunique_bas", ZEBRE, true, 0.05), _cuir("chaussures"),
					{"v": "ch_bandana", "c": [0.85, 0.2, 0.15], "c2": [0.95, 0.92, 0.85], "motif": 4, "echelle": 0.03, "tissu": "coton"}]},
			"humeur_base": 0.6, "traits": {"bavard": 0.8, "humour": 1.0, "curiosite": 0.6, "susceptible": 0.3, "rancunier": 0.2},
			"aime": {"the_menthe": 2.0, "perle": 2.0, "miel": 1.0}, "deteste": {"vieille_botte": -1.0},
			"tics": ["Caillou-caillou !", "Ça roule !", "Et une pièce de plus.", "Sans rancune, sans galet."],
			"surnoms": [[0, "visiteur"], [25, "petit caillou"], [50, "joli galet"], [75, "pierre précieuse"], [95, "mon diamant"]],
			"repliques": {
				"accueil": [
					L("Bonjour bonjour ! Ida Galet, la guichetière. Le billet, c'est vingt-cinq pièces pour toute la journée : tous les manèges, autant de tours que tu veux. Et on ne rend pas la monnaie en cailloux, promis.", {"visites_max": 1}, "salut"),
					L("Re-bonjour, {surnom} ! Tu as encore ton billet d'aujourd'hui ? Alors file, ça roule !", {"visites_min": 2}, "rire"),
				],
				"humeur": [
					L("Très bonne ! J'ai vendu cent billets ce matin. Bon, quatre-vingt-dix-neuf. Le centième, c'était Rocco qui voulait vérifier que la caisse marchait.", {}, "rire"),
					L("Le soir, la caisse est lourde et mes pieds aussi. Mais j'entends les gens crier dans le grand huit, et ça me remonte. Comme un train sur la chaîne.", {"soir": true}),
				],
				"lui": [
					L("Galet, c'est mon vrai nom. Mon père était tailleur de pierre, ma mère ramassait des galets sur la plage. Moi, je compte des pièces. On reste dans les choses rondes, dans la famille.", {}, "rire"),
					L("Le costume de zèbre ? C'est Rocco qui l'a choisi. Il dit que les rayures, ça fait sérieux pour une caisse. Comme un ticket de caisse, mais en poils.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Le parc ouvre à neuf heures et ferme à onze heures du soir. La nuit, on rentre tous à Montjoie par le ponton. Le volcan garde le parc. Il est très bon gardien : personne n'ose le réveiller.", {}),
					L("Les baraques de l'allée ont enfin ouvert : des jeux, de quoi manger, des souvenirs. Les tickets des jeux s'échangent chez Gaston, au Comptoir des Trouvailles. Et moi, je ne vends que des billets. Je suis un peu jalouse.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [
					L("Papy Obsidienne, là-haut, à la Chute, parle au volcan. Et je te jure qu'une fois, le volcan a répondu. Bon, c'était peut-être un rot de la Faille.", {}, "rire"),
					L("Jojo le balayeur a trouvé un dentier dans l'allée, la semaine dernière. Personne ne l'a réclamé. Il est au bureau des objets trouvés. Il sourit, le dentier.", {}, "rire"),
				],
				"interpelle": [L("Billets, billets ! Vingt-cinq pièces la journée de frissons !", {"visites_max": 0}, "salut"), L("{surnom} ! Ton billet de la journée t'attend.", {"visites_min": 1}, "salut")],
			}},
		# ================================================================ les manèges
		{"id": "brutus_fo", "nom": "Brutus Basalte", "titre": "chef de quai du Grand Frisson", "corps": "f81_neo_18",
			"agenda": [[9, 13, "rampe_frisson"], [13, 14, "banc_1"], [14, 23, "rampe_frisson"], [23, 9, "maison"]],
			"teinte": PEAU[4], "mj": {"objet": "cloche"},
			"costume": {"cheveux": [0.08, 0.06, 0.05], "coiffure": "chauve_couronne", "barbe": "barbe_courte", "yeux": [0.25, 0.18, 0.1],
				"tenue": [_peau("tunique_haut", OURS, false, 0.12), _cuir("bermuda", [0.28, 0.18, 0.1]), _cuir("ceinture", [0.2, 0.12, 0.06]), _cuir("chaussures")]},
			"humeur_base": 0.5, "traits": {"bavard": 0.4, "humour": 0.6, "curiosite": 0.4, "susceptible": 0.6, "rancunier": 0.1},
			"aime": {"miel": 2.0, "pomme": 1.5, "chocolat_chaud": 1.5}, "deteste": {"gelee_slime": -1.0},
			"tics": ["Barre baissée ?", "Doucement.", "Hmm hmm.", "Tout va bien."],
			"surnoms": [[0, "passager"], [25, "petit gars"], [50, "casse-cou"], [75, "pilote d'essai"], [95, "mon héros"]],
			"repliques": {
				"accueil": [
					L("Bonjour. Brutus, chef de quai. Tu montes au premier rang, tu baisses la barre sur tes genoux, tu gardes les bras à l'intérieur. Et si tu as peur, tu cries. Ça aide. Il paraît.", {"visites_max": 1}, "salut"),
					L("Ah, {surnom}. Encore un tour ? Tu es plus courageux que moi. Ce n'est pas difficile, remarque.", {"visites_min": 2}, "rire"),
				],
				"humeur": [
					L("Ça va. Les trois trains tournent bien. Je les écoute passer : le cliquetis de la chaîne, le silence en haut… puis les cris. Quand j'entends les cris, je sais que tout va bien.", {}),
					L("Le soir, je vérifie chaque wagon avec ma lampe. Je tapote les roues. Elles me répondent « tong ». Un wagon qui fait « tong », c'est un wagon heureux.", {"soir": true}),
				],
				"lui": [
					L("Tout le monde me demande si je suis déjà monté dedans. … Non. J'ai le vertige. Je monte sur une chaise pour changer une ampoule, et mes genoux font des claquettes.", {}),
					L("Avant, je déchargeais les bateaux au port de Montjoie. Rocco m'a vu porter un tonneau sous chaque bras. Il m'a dit : « Toi, tu tiendras le quai. » Je tiens le quai.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Le Grand Frisson fait le tour de l'île : la montée à la chaîne, cinquante-six mètres, la grande chute, le virage au ras de l'eau, la boucle, la vrille. Je l'ai regardé faire dix mille tours. D'en bas.", {}),
					L("Maintenant, il y a trois trains. Un part quand celui de devant a pris assez d'avance. Jamais deux trains trop près. J'y veille. D'en bas.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Nina, au Marteau, dort la tête en bas, accrochée par les pieds. C'est ce qu'elle dit. Je n'ai pas vérifié. Je n'ose pas.", {}, "rire"),
					L("Il paraît que la Professeure Ambre a trouvé une dent dans les Os du Géant qui ne va avec aucun animal connu. Elle l'appelle « la dent mystère ». Elle dort avec.", {}),
				],
				"interpelle": [L("Par ici pour le Grand Frisson ! Barre baissée, bras dedans !", {"visites_max": 0}), L("{surnom} ! Le prochain train arrive, prends le premier rang !", {"visites_min": 1}, "salut")],
			}},
		{"id": "nina_fo", "nom": "Nina Fumerolle", "titre": "opératrice du Marteau", "corps": "f81_carene_19",
			"agenda": [[9, 12, "manege_marteau"], [12, 13, "banc_2"], [13, 23, "manege_marteau"], [23, 9, "maison"]],
			"teinte": PEAU[1], "mj": {},
			"costume": {"cheveux": [0.7, 0.22, 0.08], "coiffure": "queue", "yeux": [0.3, 0.5, 0.3], "levres": [0.66, 0.3, 0.3],
				"tenue": [_peau("tunique_haut", TIGRE, true, 0.06), {"v": "collant", "c": [0.25, 0.16, 0.09], "tissu": "coton"}, _cuir("bottes"), _cuir("ceinture", [0.2, 0.12, 0.06])]},
			"humeur_base": 0.9, "traits": {"bavard": 0.9, "humour": 0.8, "curiosite": 0.8, "susceptible": 0.2, "rancunier": 0.1},
			"aime": {"chocolat_chaud": 1.5, "baies": 1.5, "pomme": 1.0}, "deteste": {"vieille_botte": -1.0},
			"tics": ["Hop !", "Tête en bas !", "Encore !", "Yaouh !"],
			"surnoms": [[0, "terrien"], [25, "voltigeur"], [50, "acrobate"], [75, "tête-en-bas"], [95, "mon double"]],
			"repliques": {
				"accueil": [
					L("Salut ! Nina, au Marteau. Le bras monte, monte, et hop, tu passes la tête en bas, tout là-haut. Tu sens tes joues qui tombent vers le ciel ? C'est ça, le bonheur.", {"visites_max": 1}, "rire"),
					L("{surnom} ! Tu reviens te mettre la tête à l'envers ? J'adore les gens comme toi.", {"visites_min": 2}, "salut"),
				],
				"humeur": [
					L("Excellente ! J'ai fait cinq tours ce matin avant l'ouverture. Pour vérifier. Les cinq étaient parfaits. Je ferai sans doute une sixième vérification.", {}, "rire"),
					L("Le soir, le Marteau se découpe sur les étoiles. Quand il passe en haut, on dirait qu'il va cueillir la lune.", {"soir": true}),
				],
				"lui": [
					L("J'étais acrobate, avant, dans un cirque qui passait d'île en île. Le trapèze, le fil, la voltige. Puis le cirque a coulé. Le bateau, je veux dire. Tout le monde s'en est sorti, sauf le chapiteau.", {}),
					L("Les rayures de tigre, c'est moi qui les ai voulues. Un tigre, ça bondit. Moi aussi.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Le Marteau, la Chute au sommet du volcan, la Grande Balançoire au bord de la mer : trois façons de laisser son estomac en l'air. Moi, je les ai toutes faites. Le mien est resté là-haut, je crois.", {}, "rire"),
					L("Au sommet, la Chute te lâche d'un coup. Papy Obsidienne appuie sur le bouton avec un grand sourire. Il ne dit jamais quand. C'est sa petite méchanceté.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [
					L("Brutus dit que je dors la tête en bas. C'est faux. Je dors à l'envers dans mon lit, les pieds sur l'oreiller. Ce n'est pas pareil.", {}, "rire"),
					L("Coralie, à la Balançoire, nage tous les matins jusqu'à la bouée. Elle dit qu'un dauphin l'accompagne. Je veux le voir, ce dauphin.", {}),
				],
				"interpelle": [L("Hé, toi ! Envie de voir le monde à l'envers ?", {"visites_max": 0}, "rire"), L("{surnom} ! Le Marteau t'attend, tête en bas !", {"visites_min": 1}, "salut")],
			}},
		{"id": "obsidienne_fo", "nom": "Papy Obsidienne", "titre": "gardien de la Chute, au sommet du volcan", "corps": "f81_boucan_16",
			"agenda": [[9, 22, "manege_chute"], [22, 9, "maison"]],
			"teinte": PEAU[3], "mj": {"objet": "canne"},
			"costume": {"cheveux": [0.9, 0.9, 0.88], "coiffure": "chauve_couronne", "barbe": "barbe_longue", "yeux": [0.4, 0.3, 0.15], "age": 0.9,
				"tenue": [_peau("tunique_haut", LOUP, false, 0.1), _peau("tunique_bas", LOUP, false, 0.1), _peau("chale", OURS, false, 0.12), _cuir("chaussures")]},
			"humeur_base": 0.5, "traits": {"bavard": 0.6, "humour": 0.7, "curiosite": 0.5, "susceptible": 0.3, "rancunier": 0.3},
			"aime": {"the_menthe": 2.0, "miel": 2.0, "tarte_figue": 1.5}, "deteste": {"soda_neon": -1.5},
			"tics": ["Hé hé.", "Le volcan sait.", "Patience…", "Chut, il dort."],
			"surnoms": [[0, "petit"], [25, "gamin"], [50, "fiston"], [75, "mon apprenti"], [95, "mon successeur"]],
			"repliques": {
				"accueil": [
					L("Hé hé… Tu es monté jusqu'ici. Bienvenue au sommet, petit. Je suis Obsidienne. Ici, c'est la Chute : on monte tout en haut de la tour, et puis… je ne te dis pas quand. C'est la surprise.", {"visites_max": 1}, "rire"),
					L("Te revoilà, {surnom}. Le volcan t'a reconnu. Il a soufflé un peu plus chaud. Hé hé.", {"visites_min": 2}, "rire"),
				],
				"humeur": [
					L("Bonne. Le volcan ronfle tranquille. Tant qu'il ronfle, tout va bien. C'est quand il se tait qu'il faut s'inquiéter.", {}),
					L("La nuit, la lave de la Faille luit en bas, comme une braise dans la cheminée. Je reste un peu, avant de descendre. On se tient compagnie, lui et moi.", {"soir": true}),
				],
				"lui": [
					L("J'habitais ce volcan bien avant le parc. Une cabane, là, sur le bord du cratère. Quand Rocco est arrivé avec ses pelles, je lui ai dit : « Pas de bruit, il dort. » Il a fait un parc. Le plus bruyant de l'archipel.", {}, "rire"),
					L("Obsidienne, c'est la pierre noire et brillante que fait le volcan quand la lave refroidit trop vite. Ma mère disait que j'étais né comme ça : vite, et en brillant.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Le volcan dort depuis trois cents ans. Il rêve. Parfois, il fume un rond, comme une pipe. La Professeure dit que c'est le gaz. Moi, je dis qu'il rêve qu'il fume.", {}),
					L("Les orgues de basalte, les arches, la Faille : tout ça, c'est la lave d'autrefois, figée. Le parc est posé sur un très vieux feu. Ça tient chaud aux pieds, l'hiver.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Rocco croit que j'appuie sur le bouton de la Chute au hasard. Non. J'attends que le volcan me fasse signe. Hé hé.", {}, "rire"),
					L("Il y a une grotte, sous le cratère, où la roche chante quand le vent souffle. Je n'en ai jamais parlé à la Professeure. Elle voudrait la mesurer.", {}),
				],
				"interpelle": [L("Psst… Tu veux tomber de très haut ? Gentiment ?", {"visites_max": 0}, "rire"), L("{surnom}… La Chute t'attend. Le volcan aussi.", {"visites_min": 1})],
			}},
		{"id": "coralie_fo", "nom": "Coralie Écume", "titre": "opératrice de la Grande Balançoire", "corps": "f81_boucan_21",
			"agenda": [[9, 12, "manege_balancoire"], [12, 13, "banc_3"], [13, 23, "manege_balancoire"], [23, 9, "maison"]],
			"teinte": PEAU[2], "mj": {},
			"costume": {"cheveux": [0.12, 0.09, 0.07], "coiffure": "queue", "yeux": [0.25, 0.18, 0.1], "levres": [0.6, 0.32, 0.3],
				"tenue": [_peau("tunique_haut", LEOPARD, false, 0.05), {"v": "short", "c": [0.3, 0.2, 0.12], "tissu": "cuir"}, _cuir("chaussures"),
					{"v": "foulard", "c": [0.2, 0.5, 0.55], "tissu": "coton"}]},
			"humeur_base": 0.6, "traits": {"bavard": 0.5, "humour": 0.5, "curiosite": 0.9, "susceptible": 0.3, "rancunier": 0.1},
			"aime": {"perle": 2.5, "coquillage": 2.0, "the_menthe": 1.0}, "deteste": {"vieille_botte": -1.5},
			"tics": ["Ça balance !", "Comme une vague.", "Respire.", "Et hop, l'écume."],
			"surnoms": [[0, "promeneur"], [25, "moussaillon"], [50, "nageur"], [75, "dauphin"], [95, "mon écume"]],
			"repliques": {
				"accueil": [
					L("Bonjour. Coralie, à la Grande Balançoire. Elle va et vient comme une vague, de plus en plus haut, au-dessus de la mer. Le plus beau, c'est le moment où elle s'arrête tout en haut, juste avant de redescendre.", {"visites_max": 1}, "salut"),
					L("{surnom} ! Tu as vu la mer, ce matin ? Lisse comme un coquillage. Parfait pour balancer.", {"visites_min": 2}),
				],
				"humeur": [
					L("Calme. J'ai nagé jusqu'à la bouée avant l'ouverture, avec mon dauphin. Si, si, il existe. Il saute quand la Balançoire passe au plus haut. Il trouve ça drôle, je crois.", {}),
					L("Le soir, la Balançoire va et vient devant le soleil couchant. Les gens se taisent, en haut. C'est le seul manège où l'on entend la mer.", {"soir": true}),
				],
				"lui": [
					L("Je suis née à Port-Azur. J'ai grandi dans l'eau plus que sur terre. Quand Rocco a cherché quelqu'un pour le manège au bord de la mer, j'ai levé la main la première. Et j'avais les cheveux mouillés.", {}),
					L("Je ramasse des coquillages sur la plage, entre deux tours. J'en ai cent quarante-deux. Si tu en trouves un beau, apporte-le-moi.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("La plage fait tout le tour de l'île, sous la voie du Grand Frisson. Quand le train passe au ras de l'eau, il lève une gerbe d'écume. Les mouettes ont appris à s'écarter.", {}),
					L("Au large, l'eau est profonde et bleue. Mais près du bord, elle est claire comme du verre : on voit les crabes marcher.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Nina veut voir mon dauphin. Il ne se montre qu'aux gens patients. Nina n'est pas patiente. Il ne se montrera jamais à Nina.", {}, "rire"),
					L("Jojo le balayeur ramasse aussi des coquillages, en cachette. Il les range dans son chariot. On se fait concurrence.", {}, "rire"),
				],
				"interpelle": [L("Venez balancer au-dessus de la mer !", {"visites_max": 0}, "salut"), L("{surnom} ! La mer est belle, monte !", {"visites_min": 1}, "salut")],
			}},
		# ================================================================ la savante, le musicien, le balayeur
		{"id": "ambre_fo", "nom": "la Professeure Ambre Fossile", "titre": "paléontologue du Parc du Volcan", "corps": "f81_montjoie_25", "vouvoie": true,
			"agenda": [[9, 20, ["statue_squelette", "statue_grosse_dent", "statue_corne"]], [20, 23, "banc_2"], [23, 9, "maison"]],
			"teinte": PEAU[3], "mj": {"objet": "livre"},
			"costume": {"cheveux": [0.3, 0.19, 0.11], "coiffure": "carre", "yeux": [0.4, 0.3, 0.15], "levres": [0.58, 0.36, 0.33],
				"tenue": [{"v": "chemise_courte", "c": [0.72, 0.66, 0.48], "tissu": "lin", "boutons": 1.0}, {"v": "pantalon", "c": [0.6, 0.54, 0.4], "tissu": "toile", "poches": 1.0},
					_cuir("bottes", [0.32, 0.22, 0.12]), _cuir("ceinture", [0.26, 0.16, 0.08]), {"v": "ch_paille", "c": [0.82, 0.72, 0.45], "tissu": "paille"}]},
			"humeur_base": 0.5, "traits": {"bavard": 0.8, "humour": 0.5, "curiosite": 1.0, "susceptible": 0.4, "rancunier": 0.2},
			"aime": {"the_menthe": 1.5, "dent_grosse_dent": 3.0, "dent_requin": 2.0, "rubis": 1.5}, "deteste": {"gelee_slime": -1.0},
			"tics": ["Fascinant.", "Notez bien.", "Hmm, intéressant.", "Selon les os…"],
			"surnoms": [[0, "visiteur"], [25, "curieux"], [50, "assistant"], [75, "collègue"], [95, "cher confrère"]],
			"repliques": {
				"accueil": [
					L("Bonjour ! Professeure Ambre Fossile, paléontologue. Non, je ne suis pas costumée : je suis la seule ici à porter de vrais habits. Les animaux du parc, c'est moi qui les ai dessinés, d'après les os.", {"visites_max": 1}, "salut"),
					L("Ah, {surnom} ! Venez voir : j'ai dégagé une nouvelle vertèbre ce matin. Grande comme une roue de charrette.", {"visites_min": 2}),
				],
				"humeur": [
					L("Excellente ! Chaque jour, le sol du parc me rend un petit morceau du passé. Hier, un éclat de dent. Aujourd'hui, une écaille. Demain, qui sait ?", {}),
					L("Le soir, quand le parc se calme, je relis mes notes sur un banc de la Place du Mât. Les dinosaures dormaient-ils ? Je le crois. Ils devaient ronfler terriblement.", {"soir": true}),
				],
				"lui": [
					L("J'ai étudié les pierres à l'Académie de Montjoie. Quand Rocco a trouvé les Os du Géant, il m'a écrit une lettre de six pages. Avec des dessins. Les dessins étaient faux, mais l'enthousiasme était vrai. Je suis venue.", {}),
					L("Mon nom, Ambre, c'est la résine fossile : elle garde parfois un insecte prisonnier depuis des millions d'années. Mes parents trouvaient ça romantique. Moi, je trouve ça scientifique.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Le Long-Cou, Grosse-Dent, Corne-sur-Nez, le Dos-à-Plaques, les raptors, le Grand-Bec : chaque statue est à la vraie taille. Grosse-Dent, par exemple : cinq mètres de haut. Et des dents comme des couteaux de cuisine.", {}),
					L("Les Os du Géant ne vont avec aucun animal connu. Trop grands pour un Long-Cou, trop lourds pour un Grand-Bec. Je pense à une espèce nouvelle. Je l'appellerai… nous verrons.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Papy Obsidienne prétend que le volcan rêve. C'est absurde, scientifiquement. … Mais je dois avouer que ses fumées ont parfois des formes très précises.", {}),
					L("Grégoire, le musicien, a écrit une chanson sur moi : « La Professeure et la Dent Mystère ». Elle est fausse sur tous les points. Elle est très entraînante.", {}, "rire"),
				],
				"interpelle": [L("Venez voir ! Une vraie fouille, sous vos yeux !", {"visites_max": 0}), L("{surnom} ! Une nouvelle découverte, venez !", {"visites_min": 1}, "salut")],
			}},
		{"id": "gregoire_fo", "nom": "Grégoire Ritournelle", "titre": "musicien de la Place du Mât", "corps": "f81_montjoie_26",
			"agenda": [[10, 13, "place_musique"], [13, 14, "banc_1"], [14, 23, "place_musique"], [23, 10, "maison"]],
			"teinte": PEAU[1], "mj": {"objet": "luth"},
			"costume": {"cheveux": [0.85, 0.7, 0.4], "coiffure": "long", "barbe": "barbe_moustache", "yeux": [0.3, 0.45, 0.6],
				"tenue": [_peau("tunique_haut", LEOPARD, false, 0.06), _peau("tunique_bas", OURS, false, 0.1), _cuir("chaussures"),
					{"v": "ch_bandana", "c": [0.2, 0.4, 0.25], "c2": [0.9, 0.86, 0.7], "motif": 4, "echelle": 0.03, "tissu": "coton"}]},
			"humeur_base": 0.8, "traits": {"bavard": 0.9, "humour": 0.9, "curiosite": 0.6, "susceptible": 0.5, "rancunier": 0.2},
			"aime": {"miel": 2.0, "chocolat_chaud": 1.5, "baies": 1.0}, "deteste": {"gelee_slime": -1.0},
			"tics": ["Tralala.", "Sur un air de…", "Plin plin !", "En do majeur."],
			"surnoms": [[0, "auditeur"], [25, "spectateur"], [50, "fidèle public"], [75, "choriste"], [95, "ma muse"]],
			"repliques": {
				"accueil": [
					L("Plin plin ! Grégoire Ritournelle, musicien du parc. Je chante l'histoire des dinosaures, un peu arrangée. Beaucoup arrangée. Une chanson trop vraie, ça ne se danse pas.", {"visites_max": 1}, "salut"),
					L("{surnom} ! Tu tombes bien, j'ai fini un nouveau couplet. Il rime avec « tricératops ». C'était difficile.", {"visites_min": 2}, "rire"),
				],
				"humeur": [
					L("Superbe ! Un raptor en pierre m'a regardé de travers ce matin. J'en ai fait une chanson. « Le Raptor Jaloux ». Succès garanti.", {}, "rire"),
					L("Le soir, je joue plus doucement. Les cris du grand huit font les chœurs. Ce sont les meilleurs choristes que j'aie jamais eus : ils ne chantent jamais faux, ils crient juste.", {"soir": true}),
				],
				"lui": [
					L("Mon luth est fait d'une carapace de tortue géante. Enfin, d'une coque de noix de coco. Mais dans la chanson, c'est une carapace de tortue géante.", {}, "rire"),
					L("J'ai joué dans toutes les tavernes de l'archipel. Puis Rocco m'a dit : « Ici, le public change toutes les cinq minutes, et il est toujours de bonne humeur. » Il avait raison.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Ma chanson préférée ? « Le Long-Cou qui Voulait Voir la Mer ». Il tend le cou, il tend le cou, et à la fin il voit… le Grand Frisson. Il a très peur. Fin.", {}, "rire"),
					L("Le Mât, au milieu de la place, porte toutes les guirlandes du parc. La nuit, c'est mon projecteur. Je joue dans sa lumière, et les fanions dansent avec moi.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Rocco veut que j'écrive l'hymne du parc. J'ai proposé « Ouga Ouga, Quel Beau Parc ». Il a dit que c'était un peu court. J'ai ajouté un deuxième « Ouga ».", {}, "rire"),
					L("Ida, au guichet, fredonne en comptant les pièces. Elle chante juste. Ne le lui dis pas, elle me demanderait un duo.", {}),
				],
				"interpelle": [L("Une chanson de dinosaure, quelqu'un ?", {"visites_max": 0}, "rire"), L("{surnom} ! Viens, j'ai un couplet pour toi !", {"visites_min": 1}, "salut")],
			}},
		{"id": "jojo_fo", "nom": "Jojo Balai", "titre": "balayeur du Parc du Volcan", "corps": "f81_carene_30",
			"agenda": [[9, 12, ["allee_0", "allee_1", "allee_2", "allee_3"]], [12, 13, "banc_3"], [13, 23, ["allee_4", "allee_5", "allee_6", "allee_2", "allee_0"]], [23, 9, "maison"]],
			"teinte": PEAU[0], "mj": {"objet": "panier"},
			"costume": {"cheveux": [0.45, 0.3, 0.17], "coiffure": "boucles", "yeux": [0.3, 0.5, 0.3],
				"tenue": [_peau("tunique_haut", OURS, false, 0.09), {"v": "pantacourt", "c": [0.36, 0.3, 0.2], "tissu": "toile"}, _cuir("chaussures"),
					{"v": "ch_casquette", "c": [0.25, 0.45, 0.25], "tissu": "coton"}]},
			"humeur_base": 0.7, "traits": {"bavard": 1.0, "humour": 0.7, "curiosite": 1.0, "susceptible": 0.3, "rancunier": 0.1},
			"aime": {"coquillage": 2.0, "pomme": 1.5, "boulon": 1.0}, "deteste": {"gelee_slime": -2.0},
			"tics": ["Ah, tiens.", "Je ramasse.", "Faut que ça brille.", "Ni vu ni connu."],
			"surnoms": [[0, "promeneur"], [25, "copain"], [50, "collègue"], [75, "complice"], [95, "mon meilleur pote"]],
			"repliques": {
				"accueil": [
					L("Salut ! Jojo, le balayeur. Je fais le tour des allées toute la journée. Et comme je passe partout, je sais tout. Demande-moi, pour voir.", {"visites_max": 1}, "salut"),
					L("Tiens, {surnom} ! J'ai trouvé un truc qui va t'intéresser… non, rien. C'était une capsule.", {"visites_min": 2}, "rire"),
				],
				"humeur": [
					L("Bonne ! Allée propre, cœur léger. J'ai trouvé trois pièces, un peigne et une chaussette de bébé. La chaussette, je la mets au bureau des objets trouvés. Les pièces aussi. Bon, une pièce.", {}, "rire"),
					L("Le soir, je fais le dernier tour avec ma lanterne. Le parc vide, les lampions allumés, le volcan qui fume. C'est le moment où je l'aime le plus.", {"soir": true}),
				],
				"lui": [
					L("Le costume d'ours ? Rocco voulait que je sois un homme des cavernes. J'ai dit d'accord, mais avec une casquette. Il a soupiré. J'ai gardé la casquette.", {}, "rire"),
					L("Ce que les gens perdent dans un parc, c'est incroyable. Des lunettes, des chapeaux, des dentiers. Un jour, une poule. Vivante. Elle était venue faire le Grand Frisson, je pense.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Tu sais pourquoi la statue de Grosse-Dent regarde vers la Place du Mât ? Parce que Grégoire y chante. La Professeure dit que c'est un hasard. Moi, je dis qu'il aime la musique.", {}, "rire"),
					L("Les baraques de l'allée ont ouvert. Des jeux, des grillades, de la barbe à papa. Plus de papiers par terre, plus de bâtons qui collent. Plus de travail pour Jojo. Je suis ravi.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [
					L("Brutus n'est jamais monté dans le Grand Frisson. Mais la nuit, quand tout le monde est parti, il s'assoit dans le premier wagon, à quai. Juste assis. Il ferme les yeux. Je l'ai vu.", {}),
					L("La Professeure dort avec une dent de dinosaure sous son oreiller. Elle dit que c'est pour la garder au chaud. Moi, je ne pose pas de questions.", {}, "rire"),
				],
				"interpelle": [L("Pardon, pardon, je balaie ! Oh, bonjour !", {"visites_max": 0}, "salut"), L("{surnom} ! Tu veux un potin tout frais ?", {"visites_min": 1}, "rire")],
			}},
		# ================================================================ V246 : les stands de l'allée
		{"id": "ugo_fo", "nom": "Ugo Sagaie", "titre": "forain du Lancer de Sagaies", "corps": "f81_tazira_8",
			"agenda": [[9, 22, "stand_sagaies"], [22, 23, ["allee_1", "allee_2"]], [23, 9, "maison"]],
			"teinte": PEAU[3], "mj": {},
			"costume": {"cheveux": [0.12, 0.08, 0.05], "coiffure": "queue", "barbe": "barbe_courte", "yeux": [0.3, 0.2, 0.1],
				"tenue": [_peau("tunique_haut", TIGRE, true, 0.07), _cuir("pantalon", [0.3, 0.2, 0.11]), _cuir("bottes"), _cuir("ceinture", [0.2, 0.12, 0.06]),
					{"v": "ch_bandana", "c": [0.2, 0.45, 0.25], "tissu": "coton"}]},
			"humeur_base": 0.7, "traits": {"bavard": 0.8, "humour": 0.8, "curiosite": 0.5, "susceptible": 0.4, "rancunier": 0.1},
			"aime": {"brochette_mammouth": 2.0, "miel": 1.5, "pomme": 1.0}, "deteste": {"gelee_slime": -1.5},
			"tics": ["En plein dans l'œil !", "Vise, souffle, lance.", "Hop !", "Il bouge, hein ?"],
			"surnoms": [[0, "visiteur"], [25, "lanceur"], [50, "bon œil"], [75, "chasseur de mammouth"], [95, "champion du rail"]],
			"repliques": {
				"accueil": [
					L("Approche, approche ! Ugo Sagaie, champion de lancer de l'archipel trois années de suite. Bon, il n'y avait pas de concours les autres années. Cinq sagaies, trois pièces : tu vises l'œil du mammouth !", {"visites_max": 1}, "salut"),
					L("{surnom} ! Le mammouth t'attendait. Il n'a pas l'air, mais il a peur de toi.", {"visites_min": 2}, "rire"),
				],
				"humeur": [
					L("Très bonne ! Ce matin, un petit monsieur a mis les cinq sagaies dans l'œil. Cinq ! J'ai dû vérifier que le mammouth n'était pas aimanté.", {}, "rire"),
					L("Le soir, le mammouth glisse plus doucement sur son rail. Je crois qu'il est fatigué. Moi aussi.", {"soir": true}),
				],
				"lui": [
					L("J'étais lanceur de javelot, avant. Puis Rocco m'a dit : « Ugo, et si tu lançais des sagaies sur un mammouth en bois ? » J'ai dit oui avant qu'il finisse sa phrase.", {}),
					L("Le mammouth, je l'ai peint moi-même. Il s'appelle Gustave. Il a un œil rouge parce que je n'avais plus de noir.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Les stands de l'allée ont ouvert ! Les jeux, la grillade de Bruno, les douceurs de Lola, et Gaston qui échange les tickets contre des lots. Enfin un peu de vie entre deux manèges.", {}),
					L("Tu sais pourquoi les gens des cavernes chassaient le mammouth à la sagaie ? Parce que le grand huit n'existait pas encore. Il fallait bien des frissons.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [
					L("Tonio, au stand d'à côté, s'entraîne la nuit à lancer des galets sur ses propres œufs. Il dit que c'est pour les régler. Moi, je dis qu'il est mauvais perdant.", {}, "rire"),
					L("Bruno, à la grillade, jure que ses brochettes sont du vrai mammouth. Je l'ai vu décharger des caisses de bœuf, ce matin. Chut.", {}, "rire"),
				],
				"interpelle": [L("Cinq sagaies, trois pièces ! Qui veut viser l'œil du mammouth ?", {"visites_max": 0}, "salut"), L("{surnom} ! Gustave le mammouth te défie !", {"visites_min": 1}, "rire")],
			}},
		{"id": "tonio_fo", "nom": "Tonio Caillou", "titre": "forain du Chamboule-Œufs", "corps": "f81_braise_12",
			"agenda": [[9, 22, "stand_oeufs"], [22, 23, ["allee_3", "allee_4"]], [23, 9, "maison"]],
			"teinte": PEAU[1], "mj": {},
			"costume": {"cheveux": [0.4, 0.22, 0.1], "coiffure": "boucles", "barbe": "barbe_moustache", "yeux": [0.25, 0.4, 0.55],
				"tenue": [_peau("tunique_haut", LEOPARD, false, 0.06), {"v": "pantacourt", "c": [0.4, 0.3, 0.18], "tissu": "toile"}, _cuir("chaussures"),
					{"v": "foulard", "c": [0.85, 0.55, 0.15], "tissu": "coton"}]},
			"humeur_base": 0.6, "traits": {"bavard": 1.0, "humour": 0.9, "curiosite": 0.4, "susceptible": 0.5, "rancunier": 0.2},
			"aime": {"galette_grotte": 2.0, "the_menthe": 1.5, "pomme_amour": 1.5}, "deteste": {"gelee_slime": -1.0},
			"tics": ["Patatras !", "Dans le vert !", "Œuf corse !", "Boum !"],
			"surnoms": [[0, "visiteur"], [25, "lanceur de galets"], [50, "chamboule-tout"], [75, "casseur d'œufs"], [95, "roi du patatras"]],
			"repliques": {
				"accueil": [
					L("Bonjour, bonjour ! Tonio Caillou, jongleur à la retraite, chamboulateur en activité. Trois galets, six œufs de dinosaure, une jauge. Quand l'os est dans le vert : boum !", {"visites_max": 1}, "salut"),
					L("Ah, {surnom} ! J'ai recollé les œufs de ta dernière partie. Enfin, ils sont en bois. Mais j'aime dire « recollé ».", {"visites_min": 2}, "rire"),
				],
				"humeur": [
					L("Excellente ! J'ai trouvé un nouveau jeu de mots sur les œufs ce matin. Je te le dirai quand il sera cuit.", {}, "rire"),
					L("Le soir, j'empile les œufs une dernière fois, bien droits. C'est mon moment de calme. Puis Ugo arrive et me parle de son mammouth.", {"soir": true}),
				],
				"lui": [
					L("J'ai jonglé dans tous les cirques de l'archipel. Sept balles, des quilles, une fois une poule. Elle n'était pas d'accord. Maintenant, je fais tomber des choses au lieu de les rattraper. C'est reposant.", {}),
					L("Les œufs, c'est la Professeure Ambre qui les a dessinés : un œuf de chaque espèce du parc. Le bleu, c'est un œuf de Grosse-Dent. Il est plus petit qu'on ne croit.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Les gens croient que c'est facile, le chamboule. Mais l'œuf du haut, il ne tombe que si ceux du bas tombent. C'est de la physique. Et un peu de chance. Surtout de la chance.", {}),
					L("Depuis que les stands sont ouverts, Jojo le balayeur ramasse des bâtons de barbe à papa partout. Il dit qu'il est ravi. Il n'a pas l'air ravi.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [
					L("Ugo, au stand d'à côté, parle à son mammouth en bois. Il l'appelle Gustave. Il lui souhaite bonne nuit. Je ne juge pas. Mais je l'ai entendu.", {}, "rire"),
					L("Lola, aux douceurs, a goûté chaque bonbon du stand. Chaque. Elle dit que c'est le contrôle qualité. Elle contrôle beaucoup.", {}, "rire"),
				],
				"interpelle": [L("Trois galets, six œufs, un seul patatras !", {"visites_max": 0}, "salut"), L("{surnom} ! Les œufs sont empilés, ils n'attendent que toi !", {"visites_min": 1}, "salut")],
			}},
		{"id": "perle_fo", "nom": "Perle Lagune", "titre": "foraine de la Pêche aux Ammonites", "corps": "f81_azur_9",
			"agenda": [[9, 22, "stand_peche"], [22, 23, ["allee_5", "allee_6"]], [23, 9, "maison"]],
			"teinte": PEAU[2], "mj": {},
			"costume": {"cheveux": [0.15, 0.1, 0.07], "coiffure": "long", "yeux": [0.25, 0.4, 0.45], "levres": [0.62, 0.32, 0.32],
				"tenue": [_peau("tunique_haut", ZEBRE, true, 0.05), _peau("tunique_bas", ZEBRE, true, 0.05), _cuir("chaussures"),
					{"v": "ch_paille", "c": [0.85, 0.74, 0.45], "tissu": "paille"}]},
			"humeur_base": 0.6, "traits": {"bavard": 0.6, "humour": 0.6, "curiosite": 0.8, "susceptible": 0.3, "rancunier": 0.1},
			"aime": {"coquillage": 2.0, "perle": 2.0, "sorbet_glacier": 1.5}, "deteste": {"vieille_botte": -1.5},
			"tics": ["Ça mord !", "Doucement…", "Plouf.", "Regarde l'eau."],
			"surnoms": [[0, "visiteur"], [25, "petit pêcheur"], [50, "main sûre"], [75, "pêcheur d'ammonites"], [95, "mon capitaine"]],
			"repliques": {
				"accueil": [
					L("Bonjour ! Perle Lagune. Les ammonites tournent dans le bassin : tu baisses l'hameçon quand l'une d'elles passe dessous, et tu regardes la couleur qu'elle cache. Il n'y en a qu'une d'or. Une seule.", {"visites_max": 1}, "salut"),
					L("Re-bonjour, {surnom}. L'ammonite d'or a changé de place. Elle change toujours de place. C'est une maligne.", {"visites_min": 2}, "rire"),
				],
				"humeur": [
					L("Bonne. L'eau du bassin est claire, les ammonites tournent rond. Une pêcheuse n'en demande pas plus.", {}),
					L("Le soir, les lampions se reflètent dans le bassin. On dirait que les ammonites nagent dans un ciel étoilé. Je reste souvent un peu après la fermeture, juste pour regarder.", {"soir": true}),
				],
				"lui": [
					L("Je pêchais la crevette avec Coralie, au bord de la mer, avant le parc. Quand Rocco a cherché quelqu'un pour la pêche aux ammonites, Coralie a dit : « Perle, elle attrape tout ce qui flotte. » C'est vrai.", {}),
					L("Les vraies ammonites vivaient dans la mer, il y a très, très longtemps. La Professeure Ambre en a trouvé des fossiles sur la plage. Les miennes sont en bois. Elles flottent mieux.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("La mer autour de l'île est pleine de fossiles. À marée basse, on en voit dans les rochers, sous la Grande Balançoire. Des coquillages enroulés, comme mes ammonites.", {}),
					L("Les stands ont ouvert d'un coup, après des mois de rideaux baissés. Maintenant, l'allée sent la grillade et le sucre. Les mouettes sont ravies. Bruno, moins.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [
					L("Gaston, au Comptoir, connaît l'histoire de chaque lot. Même des peluches. Surtout des peluches. Ne lui demande jamais d'où vient Pompon, tu y passeras l'après-midi.", {}, "rire"),
					L("Coralie m'a dit que Brutus était venu pêcher une fois, la nuit, en cachette. Il a attrapé l'ammonite d'or du premier coup. Il n'a rien voulu en échange.", {}),
				],
				"interpelle": [L("La pêche aux ammonites ! Il y a une ammonite d'or dans le bassin !", {"visites_max": 0}, "salut"), L("{surnom} ! Viens tenter l'ammonite d'or.", {"visites_min": 1}, "salut")],
			}},
		{"id": "gaston_fo", "nom": "Gaston Trouvaille", "titre": "marchand du Comptoir des Trouvailles", "corps": "f81_montjoie_16",
			"agenda": [[9, 22, "stand_comptoir"], [22, 23, "banc_2"], [23, 9, "maison"]],
			"teinte": PEAU[1], "mj": {"objet": "canne"},
			"costume": {"cheveux": [0.82, 0.8, 0.76], "coiffure": "chauve_couronne", "barbe": "barbe_moustache", "yeux": [0.35, 0.3, 0.2], "age": 0.85,
				"tenue": [_peau("tunique_haut", OURS, false, 0.1), _cuir("pantalon", [0.32, 0.24, 0.16]), _peau("chale", LEOPARD, false, 0.08), _cuir("chaussures")]},
			"humeur_base": 0.7, "traits": {"bavard": 1.0, "humour": 0.7, "curiosite": 0.9, "susceptible": 0.4, "rancunier": 0.2},
			"aime": {"the_menthe": 2.0, "tarte_figue": 2.0, "carte_volcan": 1.0}, "deteste": {"gelee_slime": -1.0},
			"tics": ["Chaque objet a son histoire.", "Tiens, tiens.", "Une trouvaille !", "Voyons voir…"],
			"surnoms": [[0, "jeune visiteur"], [25, "collectionneur"], [50, "amateur éclairé"], [75, "connaisseur"], [95, "mon successeur"]],
			"repliques": {
				"accueil": [
					L("Bienvenue au Comptoir des Trouvailles ! Gaston Trouvaille, brocanteur depuis cinquante ans. Ici, tes tickets deviennent des lots : un sifflet, un collier, Pompon le mammouth… et le grand lot, tout en haut.", {"visites_max": 1}, "salut"),
					L("{surnom} ! Tu m'apportes des tickets ? Ou juste ta bonne mine ? Les deux me vont.", {"visites_min": 2}, "rire"),
				],
				"humeur": [
					L("Fort bonne ! J'ai rangé mes étagères trois fois ce matin. Une fois par ordre de taille, une fois par couleur, une fois par ordre d'arrivée. La troisième était la bonne.", {}, "rire"),
					L("Le soir, je compte mes lots avant de fermer. Il en manque toujours un ou deux. C'est bon signe : ça veut dire que des gens sont repartis contents.", {"soir": true}),
				],
				"lui": [
					L("J'ai tenu une brocante à Montjoie pendant cinquante ans. Puis mes genoux m'ont dit : « Gaston, assieds-toi derrière un comptoir. » Rocco m'en a construit un. Avec un toit de chaume. Très chic.", {}),
					L("La peluche de mammouth, Pompon ? Je l'ai dessinée d'après un vrai mammouth. Enfin, d'après le dessin de la Professeure, qui l'a dessiné d'après les os. Disons que c'est un portrait de famille éloignée.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Le grand lot, le haut-de-forme du Parc, c'est une idée de Rocco. Il voulait que les visiteurs lui ressemblent. Il a dit « par fierté ». Moi, je crois que c'est pour qu'on ne le repère plus.", {}, "rire"),
					L("Les cartes postales du volcan, c'est Grégoire qui les a peintes. Il peint entre deux chansons. Ou il chante entre deux peintures. On ne sait jamais avec lui.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Entre nous : la dent de Grosse-Dent, la Professeure l'a moulée sur la vraie. Mais elle n'a jamais voulu dire où est la vraie. Je crois qu'elle dort avec.", {}, "rire"),
					L("Lola m'apporte un œuf en chocolat chaque matin. Je ne sais pas si c'est de l'amitié ou si elle veut un lot gratuit. J'accepte les deux.", {}, "rire"),
				],
				"interpelle": [L("Des lots, des souvenirs ! Chaque objet a son histoire !", {"visites_max": 0}, "salut"), L("{surnom} ! Tu as des tickets ? J'ai des trouvailles !", {"visites_min": 1}, "salut")],
			}},
		{"id": "bruno_fo", "nom": "Bruno Braise", "titre": "grilladin de la Grillade du Mammouth", "corps": "f81_carene_14",
			"agenda": [[9, 22, "stand_grillade"], [22, 23, "banc_1"], [23, 9, "maison"]],
			"teinte": PEAU[4], "mj": {},
			"costume": {"cheveux": [0.08, 0.06, 0.05], "coiffure": "court", "barbe": "barbe_longue", "yeux": [0.25, 0.15, 0.08],
				"tenue": [_peau("tunique_haut", OURS, false, 0.12), _cuir("bermuda", [0.3, 0.2, 0.1]), _cuir("ceinture", [0.2, 0.12, 0.06]), _cuir("chaussures"),
					{"v": "ch_bandana", "c": [0.95, 0.92, 0.85], "tissu": "coton"}]},
			"humeur_base": 0.7, "traits": {"bavard": 0.8, "humour": 0.8, "curiosite": 0.4, "susceptible": 0.6, "rancunier": 0.2},
			"aime": {"miel": 2.0, "pain_miel": 1.5, "sorbet_glacier": 1.5}, "deteste": {"gelee_slime": -2.0},
			"tics": ["Ça grésille !", "Pierre de lave !", "Du vrai mammouth.", "Attention, c'est chaud."],
			"surnoms": [[0, "visiteur"], [25, "gourmand"], [50, "fine gueule"], [75, "goûteur officiel"], [95, "mon commis"]],
			"repliques": {
				"accueil": [
					L("Bienvenue à la Grillade du Mammouth ! Bruno Braise. Tout est grillé sur la pierre de lave du volcan, comme il y a cent mille ans. La brochette, c'est du vrai mammouth. Ne demande pas d'où il vient.", {"visites_max": 1}, "salut"),
					L("{surnom} ! Une petite faim ? Les braises sont chaudes, le mammouth aussi.", {"visites_min": 2}, "rire"),
				],
				"humeur": [
					L("Bonne, bonne ! Le vent souffle vers l'allée : tout le parc sent la grillade. C'est ma meilleure publicité. Ugo dit que ça le déconcentre. Tant mieux.", {}, "rire"),
					L("Le soir, je laisse les braises rougir encore un peu après la fermeture. Les forains viennent s'asseoir autour. On raconte la journée. C'est mon moment préféré.", {"soir": true}),
				],
				"lui": [
					L("J'étais cuisinier sur un bateau de pêche, à Carène. Je grillais les sardines sur le pont. Un jour, la mer s'est fâchée, et j'ai décidé de griller sur la terre ferme. Sur un volcan, même. Bien ferme.", {}),
					L("Mammouth, mammouth… Bon. C'est du bœuf. Mais un bœuf très poilu. Ne le dis pas aux enfants des clients, ils adorent l'idée du mammouth.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("La pierre de mon foyer vient des orgues de basalte, au pied du volcan. Elle garde la chaleur toute la journée. Papy Obsidienne dit qu'elle se souvient du feu de la terre.", {}),
					L("Les galettes de la Grotte, c'est une recette des gens des cavernes. Enfin, c'est ce que je raconte. C'est la recette de ma grand-mère. Elle avait un peu l'air d'une femme des cavernes, remarque.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [
					L("Lola, aux douceurs, et moi, on se dispute les clients. Elle dit qu'on commence par le sucré. Je dis qu'on commence par le salé. Les clients font les deux. Tout le monde gagne.", {}, "rire"),
					L("Rocco mange une brochette tous les midis. Il dit que c'est pour vérifier la qualité. Il vérifie avec beaucoup de sérieux. Deux fois, parfois.", {}, "rire"),
				],
				"interpelle": [L("Brochettes du mammouth, épis grillés, galettes chaudes !", {"visites_max": 0}, "salut"), L("{surnom} ! Une brochette bien chaude ?", {"visites_min": 1}, "salut")],
			}},
		{"id": "lola_fo", "nom": "Lola Caramel", "titre": "confiseuse des Douceurs du Volcan", "corps": "f81_astralys_13",
			"agenda": [[9, 22, "stand_douceurs"], [22, 23, "banc_3"], [23, 9, "maison"]],
			"teinte": PEAU[1], "mj": {},
			"costume": {"cheveux": [0.75, 0.32, 0.12], "coiffure": "chignon", "yeux": [0.35, 0.25, 0.15], "levres": [0.75, 0.32, 0.38],
				"tenue": [_peau("tunique_haut", LEOPARD, false, 0.05), _peau("tunique_bas", LEOPARD, false, 0.05), _cuir("chaussures"),
					{"v": "foulard", "c": [0.95, 0.55, 0.7], "tissu": "coton"}]},
			"humeur_base": 0.9, "traits": {"bavard": 0.9, "humour": 0.8, "curiosite": 0.6, "susceptible": 0.3, "rancunier": 0.1},
			"aime": {"miel": 2.0, "chocolat_chaud": 2.0, "pomme_amour": 1.5}, "deteste": {"gelee_slime": -1.5},
			"tics": ["Un peu de sucre ?", "Mmmh !", "Ça colle, c'est normal.", "Douceur !"],
			"surnoms": [[0, "mon chou"], [25, "mon sucre"], [50, "mon caramel"], [75, "ma praline"], [95, "ma barbe à papa"]],
			"repliques": {
				"accueil": [
					L("Bonjour, mon chou ! Lola Caramel, des Douceurs du Volcan. Barbe à papa « nuage de lave », pommes d'amour, œufs de dino en chocolat, sorbets du Glacier : tout est fait ici, avec amour et beaucoup de sucre.", {"visites_max": 1}, "salut"),
					L("{surnom} ! Je t'ai vu passer, j'ai déjà commencé à tourner un nuage rose. Pour toi. Enfin, si tu veux.", {"visites_min": 2}, "rire"),
				],
				"humeur": [
					L("Délicieuse ! J'ai inventé un nouveau parfum de sorbet ce matin. Je l'ai goûté pour vérifier. Puis encore. Il est très bon, je crois. Il en reste un peu.", {}, "rire"),
					L("Le soir, la machine à barbe à papa ronronne doucement. Je fais les derniers nuages pour les forains. Brutus en prend toujours deux. Il dit que c'est pour Ida.", {"soir": true}),
				],
				"lui": [
					L("Ma grand-mère tenait une confiserie à Astralys. Elle disait : « Le sucre, c'est de la joie qu'on peut tenir dans la main. » J'ai gardé sa machine à caramel. Elle a cent ans, et elle chante encore.", {}),
					L("Les œufs de dino en chocolat, c'est mon idée. On dit que si on en garde un très longtemps, un petit dinosaure en sort. Personne n'a jamais attendu assez longtemps pour vérifier.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("La barbe à papa est rose comme la lave au coucher du soleil. Je la regarde chaque soir, la vraie lave… enfin, le volcan dort. Je regarde le coucher du soleil, alors. C'est pareil.", {}),
					L("Les sorbets du Glacier, je les garde au frais dans de la glace qu'on monte de la mer. Brutus la porte. Il dit que c'est son entraînement.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [
					L("Bruno, à la grillade, fait semblant de ne pas aimer le sucre. Mais chaque soir, il vient me prendre une pomme d'amour. « Pour un ami », qu'il dit. Il n'a pas d'ami qui aime les pommes d'amour.", {}, "rire"),
					L("Gaston, au Comptoir, me garde la meilleure place sur le banc à midi. En échange, je lui apporte un œuf en chocolat. C'est un très bon arrangement. Pour lui surtout.", {}, "rire"),
				],
				"interpelle": [L("Nuages de lave, pommes d'amour, œufs en chocolat !", {"visites_max": 0}, "salut"), L("{surnom} ! Un petit nuage rose ?", {"visites_min": 1}, "salut")],
			}},
	]
