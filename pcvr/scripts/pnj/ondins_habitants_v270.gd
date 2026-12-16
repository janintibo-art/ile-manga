extends RefCounted
## V270 : les Ondins, le peuple de la mer de Maréa. Ils naissent sur l'eau, vivent sur les planchers de leurs
## villages, et ne touchent la terre qu'une fois dans leur vie : à Tourne-Phare, le seul rocher de la planète.
## Une peau aux teintes de la mer (gris perle, bleu ardoise, vert d'eau), de fines nageoires derrière les
## oreilles, trois ouïes de chaque côté du cou (ils nagent longtemps sous l'eau), des cheveux couleur d'algue
## ou d'écume. Ils se saluent par « Belle eau ! », se quittent par « Bon vent ! », et appellent les visiteurs
## « Pieds-Secs ». Deux lunes règlent leurs marées, Flux et Reflux : chaque soir (20 h – 23 h), la Veillée
## des Deux Lunes sur la grand-place de Grand-Ponton, autour de la lanterne, pour voir les lunes se lever et
## se dire les nouvelles du jour (« la marée des nouvelles »).
##
## V270 : Grand-Ponton, le grand port. La capitainerie : Capitaine Nacre (la capitaine du port), Brume (la
## cartographe des courants) ; la criée : Varech (le poissonnier), Perle (perles et coquillages) ; la gargote
## « La Bouée Tiède » : Mère Écume ; le guichet des navettes : Corail ; le phare : Vieux Balise ; les pêcheurs
## Mérou et Bigorneau ; Amarre, le docker du grand quai ; Ressac, le musicien ; Grand-mère Lagune, la conteuse.
## V274 : Hameçon, la marchande d'articles de pêche (son étal au coin du grand quai).
## Les autres villages se peupleront dans les versions suivantes.
##
## Tous sont des adultes. Même cerveau et même vie réglée par l'heure que les autres habitants. Leur corps :
## celui d'un aventurier de Montjoie (clé « corps »), à la peau, aux cheveux et à la tenue de la fiche
## (« teinte », « costume ») ; par-dessus, ce qui fait un Ondin (fiche « ondin » : pnj_ondin_v270.gd).
## Les lieux : villages.gd (_plan_croix : les lieux de Grand-Ponton) et gens.gd (le plan de marche).

const Azur = preload("res://scripts/pnj/azur_habitants_v56.gd")

const COMMON := {
	"au_revoir": [
		{"t": "Bon vent, {surnom} !", "si": {}, "geste": "salut"},
		{"t": "Reste pour la Veillée ! Flux se lève la première, Reflux la suit toujours. Comme les nouvelles.", "si": {"soir": true}, "geste": "salut"},
	],
	"frappe": [{"t": "Hé ! Chez nous, on ne cogne que les vagues, et encore, elles le méritent.", "si": {}, "geste": "colere", "humeur": -0.4}],
	"cadeau_neutre": [{"t": "Un objet de chez les Pieds-Secs ? Merci. Je le poserai sur ma fenêtre, côté mer.", "si": {}}],
	"cadeau_aime": [{"t": "{dernier_cadeau} ! Mes nageoires en frémissent. Chez nous, c'est rougir.", "si": {}, "geste": "rire"}],
	"cadeau_deteste": [{"t": "Ah. C'est… sec. Merci quand même, {surnom}.", "si": {}, "humeur": -0.1}],
	"cadeau_refus": [{"t": "Garde ta lame, {surnom}. Sur nos planchers, on ne se bat pas : on se pousse à l'eau, et on rit.", "si": {}}],
	"souvenir": [{"t": "Si je me souviens de toi ? Un Ondin n'oublie jamais un visage qu'il a vu à marée haute.", "si": {}}],
	"quete_inconnue": [{"t": "Je n'ai rien perdu, moi. Va voir Capitaine Nacre, à la capitainerie : tout ce qui flotte passe par elle.", "si": {}}],
	"blague": [
		{"t": "Pourquoi les Pieds-Secs ont-ils deux jambes ? Parce qu'ils n'ont jamais trouvé mieux. … Elle fait rire à Froidécume.", "si": {}, "geste": "rire"},
		{"t": "Qu'est-ce qui monte et descend sans jamais bouger ? La marée. Et Vieux Balise, dans son escalier.", "si": {}, "geste": "rire"},
	],
	"boutique": [{"t": "Regarde, touche, sens : ici tout vient de la mer, et la mer ne ment pas. Tu as {pieces} pièces.", "si": {}}],
	"boutique_fermee": [{"t": "Fermé. Je suis à la Veillée, ou je dors, ou je nage. Reviens à la marée du matin.", "si": {}}],
	"achat": [{"t": "{objet}, pour {prix} pièces. Belle eau !", "si": {}, "geste": "salut"}],
	"achat_pauvre": [{"t": "Il en faut {prix}, tu en as {pieces}. La mer est patiente : reviens.", "si": {}}],
	"achat_deja": [{"t": "Tu en as déjà un. Un bateau trop chargé, ça coule, {surnom}.", "si": {}}],
	"achat_plein": [{"t": "Ton sac déborde, {surnom}. Ce qui déborde, chez nous, part avec la vague.", "si": {}, "geste": "rire"}],
	"vente": [{"t": "Pour ça, {prix} pièces. Le prix du port, le même pour tous.", "si": {}}],
	"vente_lot": [{"t": "Tout le lot ? Belle pêche ! {prix} pièces.", "si": {}, "geste": "rire"}],
	"marchande_oui": [{"t": "Tu marchandes comme un pêcheur de Froidécume. Bon. Un peu moins.", "si": {}, "geste": "rire"}],
	"marchande_non": [{"t": "Non. Ce prix-là est écrit à la craie, et la craie, chez nous, c'est sacré : il pleut peu.", "si": {}}],
	"marchande_deja": [{"t": "On a déjà discuté aujourd'hui. Une fois par marée.", "si": {}}],
}

const BASE := {
	"prefixes": {
		"joie": ["Belle eau !", "Ha ! Par les deux lunes !", "Ça, c'est une belle marée !", "Mes nageoires en chantent !"],
		"neutre": ["Voyons…", "Bon.", "Hm.", "Ça dépend du courant."],
		"triste": ["Mon eau est trouble…", "Ah, misère.", "C'est la marée basse, là-dedans…", "Pff."],
		"colere": ["Par le Grand Fond !", "Nom d'une ancre !", "Tu me fais des vagues !", "Grr."],
	},
	"tics": ["Belle eau.", "Parole d'Ondin.", "La mer décide.", "Bon vent."],
	"humeur_mots": [[0.6, "l'eau claire"], [0.25, "l'eau calme"], [-0.25, "l'eau un peu trouble"], [-0.6, "l'eau grise"], [-2.0, "la tempête au ventre"]],
	"surnoms": [[0, "Pied-Sec"], [25, "petit mousse"], [50, "matelot"], [75, "presque-Ondin"], [95, "ami des marées"]],
}

## Les peaux aux teintes de la mer, les cheveux, les yeux, les nageoires, les étoffes.
const PERLE := [0.76, 0.8, 0.82]
const ARDOISE := [0.5, 0.6, 0.67]
const VERT_EAU := [0.56, 0.68, 0.64]
const ABYSSE := [0.36, 0.45, 0.52]
const SABLE_BLEU := [0.68, 0.71, 0.68]
const CH_ALGUE := [0.09, 0.17, 0.13]
const CH_ECUME := [0.86, 0.88, 0.86]
const CH_SABLE := [0.6, 0.53, 0.38]
const CH_NUIT := [0.06, 0.08, 0.12]
const CH_CUIVRE := [0.36, 0.22, 0.12]
const Y_AQUA := [0.5, 0.78, 0.8]
const Y_GRIS := [0.68, 0.74, 0.62]
const Y_ARGENT := [0.78, 0.84, 0.9]
const Y_NUIT := [0.2, 0.32, 0.48]
const N_TURQUOISE := [0.38, 0.68, 0.7]
const N_BLEU := [0.3, 0.45, 0.68]
const N_CORAIL := [0.82, 0.45, 0.38]
const N_NACRE := [0.82, 0.84, 0.86]
const N_VERT := [0.38, 0.6, 0.44]
const E_MARINE := [0.12, 0.18, 0.3]
const E_ECRU := [0.84, 0.79, 0.67]
const E_CIRE := [0.85, 0.64, 0.14]
const E_BRIQUE := [0.58, 0.2, 0.14]
const E_VERT := [0.3, 0.46, 0.42]
const E_GRIS := [0.4, 0.42, 0.44]
const E_CUIR := [0.36, 0.24, 0.14]

## Les places de Grand-Ponton (villages.gd, _plan_croix ; gens.gd ajoute le nom du village devant).
const GP := "grand_ponton:"
const TERRASSE := ["grand_ponton:terrasse_1_a", "grand_ponton:terrasse_1_b", "grand_ponton:terrasse_2_a", "grand_ponton:terrasse_2_b"]
const QUAI := ["grand_ponton:quai_1", "grand_ponton:quai_2", "grand_ponton:ponton_2"]


static func L(t: String, si: Dictionary = {}, geste: String = "") -> Dictionary:
	return Azur.L(t, si, geste)


## Une pièce de tenue : son nom, sa couleur, son étoffe.
static func T(v: String, c: Array, tissu: String = "toile") -> Dictionary:
	return {"v": v, "c": c, "tissu": tissu}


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
	out["groupe"] = "marea"
	out["village"] = "marea"
	# le corps emprunté : la peau, les cheveux, les yeux, la tenue de la fiche ; rien d'autre de l'ancien
	if out.has("corps") and out.has("costume"):
		var c: Dictionary = out["costume"]
		var t: Array = out.get("teinte", PERLE)
		var ch: Array = c.get("cheveux", CH_ALGUE)
		var lk: Dictionary = {"peau": t, "cheveux": ch, "poils": ch, "sourcils": [ch[0] * 0.85, ch[1] * 0.85, ch[2] * 0.85],
			"iris": c.get("yeux", Y_AQUA), "cheveux_style": str(c.get("coiffure", "court")), "barbe_style": str(c.get("barbe", "")),
			"barbe": ch, "tenue": c.get("tenue", []), "levres": [t[0] * 0.82 + 0.06, t[1] * 0.7, t[2] * 0.74], "levres_force": 0.45, "rose": 0.0}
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
		# ================================================================ la capitainerie
		{"id": "nacre_ma", "corps": "aurore", "nom": "Capitaine Nacre", "titre": "capitaine du port de Grand-Ponton", "maison": GP + "porte_capitainerie", "depart": GP + "e_8",
			"agenda": [[7, 12, GP + "capitainerie"], [12, 13, TERRASSE], [13, 18, [GP + "quai_1", GP + "quai_2", GP + "ponton_2", GP + "capitainerie"]], [18, 20, GP + "capitainerie"], [20, 23, GP + "veillee_1"], [23, 7, "maison"]],
			"teinte": ARDOISE, "ondin": {"nageoires": N_BLEU, "forme": "pointe", "taille_nageoires": 1.1},
			"costume": {"cheveux": CH_NUIT, "coiffure": "chignon", "yeux": Y_ARGENT,
				"tenue": [T("chemise_longue", E_ECRU, "lin"), T("veste", E_MARINE, "laine"), T("pantalon", E_MARINE, "laine"), T("bottes_hautes", E_CUIR, "cuir"), T("ceinture_ample", E_CUIR, "cuir")]},
			"humeur_base": 0.45, "traits": {"bavard": 0.5, "humour": 0.4, "curiosite": 0.6, "susceptible": 0.3, "rancunier": 0.2},
			"aime": {"boussole": 2.5, "carte_tresor": 2.0, "perle": 1.5, "the_vert": 1.5}, "deteste": {"vieille_botte": -0.5},
			"repliques": {
				"accueil": [
					L("Belle eau, Pied-Sec. Tu es à Grand-Ponton, le grand port de Maréa, et devant sa capitaine. Tout ce qui flotte ici passe par moi : les navettes, les pêcheurs, et maintenant toi.", {"visites_max": 0}, "salut"),
					L("{surnom}. Ton bateau est bien amarré ? Je vérifie toujours. C'est le métier.", {"visites_min": 1}),
				],
				"humeur": [L("Mer calme, navettes à l'heure, personne à l'eau sans l'avoir voulu. Une bonne journée de capitaine.", {})],
				"lui": [
					L("Je tiens le registre du port : chaque bateau qui entre, chaque bateau qui sort, et le temps qu'il fait. Mes aïeules le tenaient avant moi. Il ne manque pas une marée depuis quatre cents ans.", {}),
					L("Les Pieds-Secs croient que capitaine, c'est commander. Ici, c'est écouter : la mer, les lunes, et les pêcheurs qui râlent. Surtout les pêcheurs.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Maréa, c'est de l'eau jusqu'au bout du ciel, et dix villages posés dessus. Nos maisons tiennent sur des pieux plantés dans les hauts-fonds. Entre les hauts-fonds, le Grand Fond : là, on ne plante rien.", {}),
					L("Les Lumens ont bâti l'Escale, la plate-forme ronde au bout de l'allée du sud. Ils payent aussi les navettes. On ne sait pas trop pourquoi ils nous aiment bien. On ne pose pas la question : ça porte malheur.", {"sujet_min": ["ile", 1]}),
					L("Au large, au-delà des dix villages, la brume ne se lève jamais. Mon registre a une page pour les bateaux qui y sont entrés. Elle est vide. Tant mieux.", {"sujet_min": ["ile", 2]}),
				],
				"rumeur": [L("Vieux Balise dit qu'il a vu une troisième lune, une nuit, très basse sur l'eau. Je l'ai notée dans le registre. Avec un point d'interrogation.", {}, "rire")],
				"interpelle": [L("Pied-Sec ! Par ici. Les nouveaux venus se présentent à la capitainerie.", {"visites_max": 0}, "salut"), L("{surnom} ! Un mot, si tu as une marée.", {"visites_min": 1})],
			}},
		{"id": "brume_ma", "corps": "violette", "nom": "Brume", "titre": "cartographe des courants", "maison": GP + "porte_4", "depart": GP + "e_7",
			"agenda": [[8, 12, GP + "banc_3"], [12, 13, TERRASSE], [13, 18, [GP + "phare", GP + "banc_3", GP + "quai_2"]], [18, 20, GP + "place"], [20, 23, TERRASSE], [23, 8, "maison"]],
			"teinte": VERT_EAU, "ondin": {"nageoires": N_TURQUOISE, "forme": "eventail", "taille_nageoires": 0.9},
			"costume": {"cheveux": CH_ECUME, "coiffure": "long", "yeux": Y_GRIS,
				"tenue": [T("corsage_long", E_ECRU, "lin"), T("jupe_longue", E_VERT, "laine"), T("chaussures", E_CUIR, "cuir"), T("cape", E_GRIS, "laine")]},
			"humeur_base": 0.55, "traits": {"bavard": 0.8, "humour": 0.5, "curiosite": 1.0, "susceptible": 0.4, "rancunier": 0.2},
			"aime": {"boussole": 3.0, "carte_tresor": 2.5, "carte_postale": 2.0, "coquillage_chanteur": 2.0}, "deteste": {"caillou": -0.3},
			"repliques": {
				"accueil": [
					L("Ne bouge pas… Voilà. Tu étais dans mon courant. Brume, cartographe. Je dessine ce que l'eau fait quand on ne la regarde pas.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Tu as vu des courants, aujourd'hui ? Dis-moi tout. Avec les directions.", {"visites_min": 1}),
				],
				"humeur": [L("Le courant du Couchant a tourné d'un quart cette nuit. Personne ne l'a remarqué, sauf moi. Je suis ravie.", {}, "rire")],
				"lui": [
					L("Mes cartes ne montrent pas les villages : tout le monde sait où ils sont. Elles montrent les chemins de l'eau. Ce sont eux qui bougent.", {}),
					L("Je nage les yeux ouverts depuis toujours. C'est comme lire, mais en mouillé.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Entre Grand-Ponton et Tourne-Phare, il y a un courant qui fait le tour de la planète. Si tu y lâches une bouteille, elle revient au bout d'un an. Je l'ai fait. Elle est revenue. Vide : quelqu'un avait bu ma tisane.", {}, "rire"),
					L("Les navettes suivent mes cartes. Les pêcheurs, non : ils disent qu'ils sentent l'eau. Ils sentent surtout la soupe de Mère Écume.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [L("Au-dessus du Grand Fond, entre trois villages, l'eau est toujours tiède. Même la nuit. Même l'hiver. Ma carte a un trou à cet endroit-là : je n'ose pas y mettre un mot.", {})],
				"interpelle": [L("Toi ! Tu viens d'un monde sec, toi. Il y a des courants, là-bas ? Dans l'air ?", {"visites_max": 0}), L("{surnom} ! J'ai une question sur ton monde.", {"visites_min": 1})],
			}},
		# ================================================================ la criée
		{"id": "varech_ma", "corps": "yvon", "nom": "Varech", "titre": "poissonnier de la criée", "maison": GP + "porte_0", "depart": GP + "halle_o",
			"agenda": [[6, 13, GP + "criee_1"], [13, 14, TERRASSE], [14, 18, GP + "criee_1"], [18, 20, GP + "quai_2"], [20, 23, GP + "veillee_2"], [23, 6, "maison"]],
			"teinte": ABYSSE, "ondin": {"nageoires": N_TURQUOISE, "forme": "eventail", "taille_nageoires": 1.2},
			"costume": {"cheveux": CH_ALGUE, "coiffure": "court", "barbe": "barbe_courte", "yeux": Y_AQUA,
				"tenue": [T("chemise_courte", E_ECRU, "lin"), T("pantalon", E_GRIS), T("bottes", E_CUIR, "cuir"), T("tablier", E_CIRE, "toile"), {"v": "ch_bonnet", "c": E_BRIQUE, "tissu": "laine"}]},
			"humeur_base": 0.65, "traits": {"bavard": 1.0, "humour": 0.8, "curiosite": 0.4, "susceptible": 0.3, "rancunier": 0.1},
			"aime": {"dorade": 2.0, "bar": 2.5, "poisson_perroquet": 2.5, "galette_algue": 1.5}, "deteste": {"vieille_botte": -0.6},
			# (V274 : la criée achète toute la pêche de Maréa, au prix du port : peche_marea.ESPECES)
			# (V274 : et les appâts frais, par lots : dix vers de sable, dix crevettes, cinq lanières de calamar)
			"boutique": {"vend": {"sardine": 3, "maquereau": 5, "dorade": 9, "bar": 11, "ver_sable": 8, "crevette": 15, "calamar_appat": 16}, "lots": {"ver_sable": 10, "crevette": 10, "calamar_appat": 5}, "achete": {"sardine": 1, "maquereau": 2, "dorade": 4, "bar": 5, "poisson_perroquet": 7,
				"rouget": 3, "girelle": 2, "mulet": 4, "sar": 5, "seiche": 6, "chirurgien": 5, "baliste": 7, "rascasse": 8, "morue": 6, "merou": 12, "congre": 9, "denti": 11,
				"barracuda": 10, "bonite": 9, "coryphene": 14, "thon_rouge": 60, "espadon": 90}},
			"repliques": {
				"accueil": [
					L("Approchez, approchez ! Du frais, du brillant, du qui frétille encore ! Varech, poissonnier de la criée. Pied-Sec, toi ? Alors je te fais le prix des Pieds-Secs : le même, mais avec un sourire.", {"visites_max": 0}, "salut"),
					L("{surnom} ! La dorade est belle ce matin. Elle te regarde. Tu ne peux pas lui dire non.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Belle pêche ! Mérou a ramené un bar long comme mon bras. Bon, comme mon bras à moi. J'ai les bras courts.", {}, "rire")],
				"lui": [
					L("Je crie depuis l'aube. À la criée, celui qui crie le moins vend le moins. J'ai la voix la plus forte de Grand-Ponton, après la corne de brume.", {}, "rire"),
					L("Je ne pêche pas : j'ai le mal de mer. Un Ondin qui a le mal de mer, oui. On en parle à chaque Veillée. Ça me fait de la publicité.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Ce que tu manges à Maréa sort de l'eau. Le poisson, les algues, le sel. Le reste, les Lumens nous l'apportent, et ils repartent avec des sardines. Bon échange.", {}),
					L("Le poisson-perroquet ne vit qu'autour de Lagon-Clair. Si tu m'en rapportes un, je te le paie bien. C'est mon préféré. À regarder. Pas à manger.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Bigorneau dit qu'un poisson lui a parlé, la semaine dernière. Je lui ai demandé ce qu'il avait dit. Il a dit : « Bonjour ». Poli, ce poisson.", {}, "rire")],
				"interpelle": [L("Hé, le Pied-Sec ! Tu as une tête à aimer le maquereau !", {"visites_max": 0}, "salut"), L("{surnom} ! Du frais !", {"visites_min": 1})],
			}},
		{"id": "perle_ma", "corps": "colombe", "nom": "Perle", "titre": "marchande de perles et de coquillages", "maison": GP + "porte_1", "depart": GP + "halle_o",
			"agenda": [[9, 19, GP + "criee_3"], [19, 20, TERRASSE], [20, 23, GP + "veillee_7"], [23, 9, "maison"]],
			"teinte": PERLE, "ondin": {"nageoires": N_NACRE, "forme": "eventail", "taille_nageoires": 0.85},
			"costume": {"cheveux": CH_SABLE, "coiffure": "tresse", "yeux": Y_ARGENT,
				"tenue": [T("corsage", E_ECRU, "lin"), T("jupe_longue", E_MARINE, "laine"), T("chaussures", E_CUIR, "cuir"), T("ceinture_ample", E_BRIQUE, "cuir")]},
			"humeur_base": 0.7, "traits": {"bavard": 0.9, "humour": 0.6, "curiosite": 0.7, "susceptible": 0.3, "rancunier": 0.1},
			"aime": {"perle": 3.0, "perle_azur": 3.0, "coquillage_chanteur": 2.5, "corail_rouge": 2.0}, "deteste": {"caillou": -0.4},
			"boutique": {"vend": {"coquillage": 12, "corail_rouge": 18, "perle": 30, "coquillage_chanteur": 40}, "achete": {"coquillage": 5, "corail_rouge": 8, "perle": 15, "perle_azur": 25}},
			"repliques": {
				"accueil": [
					L("Belle eau ! Perle, comme ce que je vends. Mes parents n'avaient pas beaucoup d'imagination, mais ils avaient bon goût. Regarde : chaque coquillage a été trouvé, aucun n'a été pris à quelqu'un qui l'habitait encore.", {"visites_max": 0}, "salut"),
					L("{surnom} ! J'ai mis de côté un coquillage qui chante. Approche l'oreille. … Tu entends ? Il dit ton nom. Enfin, il dit « houuu ». Mais avec ton accent.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Une perle rose, ce matin, dans une huître de Lagon-Clair. Rose ! Je n'en ai vu que trois dans ma vie, et j'ai vendu les deux premières trop tôt.", {})],
				"lui": [
					L("Je plonge jusqu'à vingt brasses avec un seul souffle. Les ouïes aident, mais c'est surtout de l'entêtement.", {}, "rire"),
					L("Je garde la plus belle perle de chaque année dans une boîte, sous mon lit. Un jour, j'en ferai un collier pour la Veillée. Quand j'en aurai cent. J'en ai quarante et une.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Les coquillages qui chantent viennent des Roselières. Les gens des roseaux les cultivent, entre les racines. Ils ne veulent pas dire comment : ils disent que les coquillages chantent mieux quand on ne les regarde pas.", {}),
					L("Le corail rouge pousse sous Mille-Lanternes. Les Lanterniers le coupent avec des ciseaux d'argent, une branche par an, pas plus. Le corail le sait, et il repousse.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("On dit qu'au fond du Grand Fond, il y a une perle grosse comme une maison. Personne ne l'a vue. Tout le monde en a peur. Moi, j'en rêve.", {})],
				"interpelle": [L("Pied-Sec ! Viens voir ce qui brille !", {"visites_max": 0}, "salut"), L("{surnom} ! Une nouvelle perle !", {"visites_min": 1})],
			}},
		# ================================================================ la gargote
		{"id": "ecume_ma", "corps": "rissole", "nom": "Mère Écume", "titre": "tenancière de la gargote « La Bouée Tiède »", "maison": GP + "porte_2", "depart": GP + "place_e",
			"agenda": [[7, 22, GP + "gargote"], [22, 7, "maison"]],
			"azur": {"vieux": true},
			"teinte": SABLE_BLEU, "ondin": {"nageoires": N_CORAIL, "forme": "eventail", "taille_nageoires": 1.0},
			"costume": {"cheveux": CH_ECUME, "coiffure": "chignon", "yeux": Y_GRIS, "age": 0.75,
				"tenue": [T("corsage", E_ECRU, "lin"), T("jupe_longue", E_BRIQUE, "laine"), T("chaussures", E_CUIR, "cuir"), T("tablier_sur_longue", E_ECRU, "lin")]},
			"humeur_base": 0.75, "traits": {"bavard": 0.9, "humour": 0.7, "curiosite": 0.4, "susceptible": 0.3, "rancunier": 0.2},
			"aime": {"galette_algue": 2.0, "tisane_brume": 2.5, "the_vert": 2.0, "pain_miel": 2.0}, "deteste": {"vieille_botte": -0.6},
			"boutique": {"vend": {"soupe_salicorne": 6, "galette_algue": 4, "sardines_grillees": 8, "brochette_poisson": 9, "tisane_brume": 5, "the_vert": 4}, "achete": {"sardine": 2, "maquereau": 3, "dorade": 5}},
			"repliques": {
				"accueil": [
					L("Assieds-toi, assieds-toi ! « La Bouée Tiède » : la soupe est chaude, la tisane aussi, et la bouée, on ne l'a jamais trouvée. Mère Écume. Tu es tout sec, mon pauvre : il te faut une soupe.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Ta place à la terrasse est libre. Elle l'est toujours pour toi : je pousse les autres.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("La salicorne est tendre, cette saison. Une soupe de salicorne, et même un Pied-Sec se sent un peu Ondin.", {})],
				"lui": [
					L("J'ai nourri trois générations de pêcheurs. Ils reviennent tous ici, après la mer. Certains disent que c'est pour ma soupe. Les autres le pensent.", {}, "rire"),
					L("Pourquoi « La Bouée Tiède » ? Mon premier comptoir, c'était une vieille bouée retournée. Elle était tiède, au soleil. On s'asseyait autour. Elle a coulé un soir de tempête. Le nom est resté.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Ici, on ne boit pas ce qui monte à la tête : la tête, on en a besoin sur l'eau. Tisane de brume, thé vert, eau de pluie. Et de la soupe. Beaucoup de soupe.", {}),
					L("Chaque soir, à la Veillée, je porte une marmite sur la place. Les deux lunes se lèvent, on mange, on se dit les nouvelles. Si tu restes, il y a un bol pour toi.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Ressac joue la même chanson depuis vingt ans. Il dit qu'elle n'est pas finie. Moi je crois qu'il a oublié la fin, et qu'il n'ose pas le dire.", {}, "rire")],
				"interpelle": [L("Toi, le Pied-Sec ! Tu as une tête à avoir faim. Assieds-toi !", {"visites_max": 0}, "salut"), L("{surnom} ! La soupe est prête !", {"visites_min": 1})],
			}},
		# ================================================================ les navettes
		{"id": "corail_ma", "corps": "eglantine", "nom": "Corail", "titre": "guichetière des navettes", "maison": GP + "porte_5", "depart": GP + "e_3",
			"agenda": [[7, 19, GP + "guichet"], [19, 20, TERRASSE], [20, 23, GP + "veillee_3"], [23, 7, "maison"]],
			"teinte": PERLE, "ondin": {"nageoires": N_CORAIL, "forme": "pointe", "taille_nageoires": 0.9},
			"costume": {"cheveux": CH_CUIVRE, "coiffure": "carre", "yeux": Y_AQUA,
				"tenue": [T("chemise_longue", E_ECRU, "lin"), T("veste", E_BRIQUE, "laine"), T("pantalon", E_MARINE, "laine"), T("chaussures", E_CUIR, "cuir")]},
			"humeur_base": 0.7, "traits": {"bavard": 0.9, "humour": 0.6, "curiosite": 0.8, "susceptible": 0.2, "rancunier": 0.1},
			"aime": {"carte_postale": 2.5, "the_vert": 2.0, "coquillage": 1.5}, "deteste": {"caillou": -0.3},
			"repliques": {
				"accueil": [
					L("Belle eau ! Guichet des navettes, Corail à votre service. Les navettes sont gratuites, les horaires sont approximatifs, et le sourire est obligatoire. Pour moi, pas pour toi.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Une navette ? Le Levant à droite, le Couchant à gauche. Enfin, ça dépend d'où on regarde.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Toutes les navettes sont passées à l'heure, ce matin. Enfin, presque. Le Pétrel a attendu un pêcheur qui finissait son histoire.", {}, "rire")],
				"lui": [
					L("Je connais le nom de chaque navette, de chaque matelot, et de chaque mouette qui les suit. Ce sont toujours les mêmes mouettes. Elles ont leurs habitudes.", {}),
					L("Mon rêve ? Prendre la navette jusqu'au bout de la ligne, et ne pas revenir pour le guichet. Une fois. Juste pour voir l'effet que ça fait.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Deux lignes : le Levant, bande rouge, vers Froidécume, les Roselières, Mille-Lanternes et Cale-Sèche ; le Couchant, bande bleue, vers les Filets-Bleus, Cordelune, Tourne-Phare, Lagon-Clair et Bois-Flotté. Tu montes au bout du ponton, tu dis où tu descends, et tu regardes la mer.", {}),
					L("Les navettes s'arrêtent si un bateau est devant elles. Même un bateau de Pied-Sec. Surtout un bateau de Pied-Sec, en fait.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [L("Le matelot de La Sterne parle à son moteur. Il dit que le moteur répond. Moi, je l'ai entendu tousser, le moteur. C'est une réponse.", {}, "rire")],
				"interpelle": [L("Pied-Sec ! Tu cherches une navette ? Par ici !", {"visites_max": 0}, "salut"), L("{surnom} ! La prochaine arrive bientôt !", {"visites_min": 1})],
			}},
		# ================================================================ le phare
		{"id": "balise_ma", "corps": "gaubert", "nom": "Vieux Balise", "titre": "gardien du phare de Grand-Ponton", "maison": GP + "porte_phare", "depart": GP + "phare",
			"agenda": [[6, 10, "maison"], [10, 12, TERRASSE], [12, 17, GP + "phare"], [17, 19, GP + "banc_1"], [19, 6, GP + "phare"]],
			"azur": {"vieux": true},
			"teinte": ABYSSE, "ondin": {"nageoires": N_BLEU, "forme": "pointe", "taille_nageoires": 1.3},
			"costume": {"cheveux": CH_ECUME, "coiffure": "chauve_couronne", "barbe": "barbe_longue", "yeux": Y_NUIT, "age": 0.85,
				"tenue": [T("chemise_longue", E_GRIS, "lin"), T("veste", E_MARINE, "laine"), T("pantalon", E_GRIS), T("bottes", E_CUIR, "cuir")]},
			"humeur_base": 0.4, "traits": {"bavard": 0.4, "humour": 0.6, "curiosite": 0.5, "susceptible": 0.4, "rancunier": 0.3},
			"aime": {"tisane_brume": 2.5, "boussole": 2.0, "lanterne_fee": 3.0}, "deteste": {"vieille_botte": -0.4},
			"repliques": {
				"accueil": [
					L("Hm. Un Pied-Sec. Balise. Je garde le phare depuis plus longtemps que tu marches. La nuit, je l'allume. Le jour, je dors. Tu me prends entre les deux.", {"visites_max": 0}),
					L("{surnom}. Tu es revenu. Le phare aussi : il revient chaque soir. On a ça en commun.", {"visites_min": 1}),
				],
				"humeur": [L("Pas de brume cette nuit. Le faisceau est allé jusqu'à Tourne-Phare, et l'autre phare m'a répondu. On se fait signe, lui et moi. Depuis cinquante ans.", {})],
				"lui": [
					L("Mon père gardait le phare. Son père aussi. On dit que le premier Balise a allumé la lanterne avec une étoile tombée dans l'eau. On dit beaucoup de choses, la nuit, en haut d'un phare.", {}),
					L("Deux cent douze marches. Je les compte chaque soir. Le jour où il y en aura deux cent treize, je saurai que je suis devenu vieux. Ou que quelqu'un a ajouté une marche.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Les deux lunes : Flux, la grande, la blanche ; Reflux, la petite, la bleue, qui la suit. Quand elles sont pleines ensemble, la mer monte jusqu'aux planchers. Ces nuits-là, on dort les pieds mouillés.", {}),
					L("Tourne-Phare, c'est le seul rocher de Maréa. Chaque Ondin y pose le pied une fois dans sa vie. Une seule. Moi, j'y suis allé à seize ans. J'ai trouvé ça dur. Et sec.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Une nuit, j'ai vu une troisième lune, très basse, sur l'eau. Elle ne montait pas. Elle attendait. Nacre l'a notée avec un point d'interrogation. Moi, je l'ai vue.", {})],
				"interpelle": [L("Toi. Le Pied-Sec. Approche.", {"visites_max": 0}), L("{surnom}. Viens voir le large.", {"visites_min": 1})],
			}},
		# ================================================================ les pêcheurs, le quai
		{"id": "merou_ma", "corps": "ulric", "nom": "Mérou", "titre": "pêcheur de Grand-Ponton", "maison": GP + "porte_6", "depart": GP + "e_4",
			"agenda": [[4, 11, GP + "peche_1"], [11, 12, GP + "quai_1"], [12, 13, TERRASSE], [13, 16, "maison"], [16, 20, [GP + "ponton_2", GP + "quai_2", GP + "peche_1"]], [20, 23, GP + "veillee_5"], [23, 4, "maison"]],
			"teinte": ARDOISE, "ondin": {"nageoires": N_VERT, "forme": "eventail", "taille_nageoires": 1.25, "taille": 1.08},
			"costume": {"cheveux": CH_ALGUE, "coiffure": "court", "barbe": "barbe_longue", "yeux": Y_GRIS,
				"tenue": [T("chemise_courte", E_GRIS, "lin"), T("pantalon", E_MARINE), T("bottes_hautes", E_CIRE, "cuir"), {"v": "ch_bonnet", "c": E_MARINE, "tissu": "laine"}]},
			"humeur_base": 0.5, "traits": {"bavard": 0.4, "humour": 0.6, "curiosite": 0.3, "susceptible": 0.4, "rancunier": 0.2},
			"aime": {"bar": 2.0, "galette_algue": 2.0, "corde_chanvre": 2.5}, "deteste": {"caillou": -0.3},
			"repliques": {
				"accueil": [
					L("Chut. Ça mord. … Non, ça ne mord plus. Tu l'as fait fuir, Pied-Sec. Mérou. Pêcheur. Assieds-toi, mais ne parle pas aux poissons.", {"visites_max": 0}),
					L("{surnom}. Tu reviens voir comment on pêche sans bateau ? Avec de la patience. Beaucoup.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Un bar. Un vrai. Varech l'a pesé deux fois, pour être sûr. Moi, je n'ai pas eu besoin.", {}, "rire")],
				"lui": [
					L("Je pêche au bout du ponton depuis que je sais tenir une ligne. J'ai un bateau. Je ne m'en sers pas. Le poisson vient à moi : c'est plus poli.", {}),
					L("On m'appelle Mérou parce que je ne bouge pas beaucoup, et que je mange beaucoup. C'est vrai pour les deux.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Les gens des Filets-Bleus pêchent au filet. Ceux de Froidécume, à la morue. Moi, à la ligne. Chacun sa manière de parler à la mer.", {}),
					L("Les jours où l'eau sent l'orage, les poissons descendent au Grand Fond. Ce jour-là, je rentre faire la sieste. Eux aussi, je crois.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Bigorneau parle aux poissons. Le pire, c'est qu'il en attrape plus que moi.", {}, "rire")],
				"interpelle": [L("Psst. Pied-Sec. Doucement, les planches.", {"visites_max": 0}), L("{surnom}. Viens. Ça va mordre.", {"visites_min": 1})],
			}},
		{"id": "bigorneau_ma", "corps": "hilaire", "nom": "Bigorneau", "titre": "pêcheur de Grand-Ponton", "maison": GP + "porte_7", "depart": GP + "e_6",
			"agenda": [[4, 11, GP + "peche_2"], [11, 13, GP + "criee_2"], [13, 17, [GP + "quai_2", TERRASSE[2], TERRASSE[3]]], [17, 20, GP + "peche_2"], [20, 23, GP + "veillee_6"], [23, 4, "maison"]],
			"teinte": VERT_EAU, "ondin": {"nageoires": N_TURQUOISE, "forme": "pointe", "taille_nageoires": 1.0},
			"costume": {"cheveux": CH_SABLE, "coiffure": "boucles", "yeux": Y_AQUA,
				"tenue": [T("chemise_courte", E_ECRU, "lin"), T("pantalon", E_VERT), T("bottes", E_CUIR, "cuir"), T("gilet", E_CIRE, "cuir")]},
			"humeur_base": 0.8, "traits": {"bavard": 0.9, "humour": 0.9, "curiosite": 0.7, "susceptible": 0.2, "rancunier": 0.1},
			"aime": {"sardine": 1.5, "coquillage_chanteur": 2.5, "the_vert": 1.5}, "deteste": {"vieille_botte": -0.5},
			"repliques": {
				"accueil": [
					L("Belle eau ! Bigorneau ! Comme le coquillage, mais en plus bavard. Tu es le Pied-Sec dont tout le monde parle ? Non ? Tant pis, je parlerai de toi quand même.", {"visites_max": 0}, "rire"),
					L("{surnom} ! Les poissons demandaient de tes nouvelles. Je leur ai dit que tu allais bien.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Trois sardines, un maquereau, et une botte. La botte, je la garde : elle a l'air d'aimer l'eau.", {}, "rire")],
				"lui": [
					L("Oui, je parle aux poissons. Non, ils ne répondent pas. Enfin, un seul, une fois. Il a dit « Bonjour ». Varech ne me croit pas, mais Varech ne croit qu'aux prix.", {}, "rire"),
					L("Je pêche le matin, je vends à midi, je raconte l'après-midi, et le soir, je raconte ce que j'ai raconté. C'est une vie pleine.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Tu as pris la navette ? Assieds-toi en haut, à côté du mât : on voit trois villages d'un coup. Et on a le vent dans les nageoires. Bon, toi, dans les oreilles.", {}),
					L("À Bois-Flotté, ils bâtissent avec ce que la mer apporte. Une fois, la mer leur a apporté une porte. Juste une porte. Ils ont construit une maison autour.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [L("Il paraît qu'à Mille-Lanternes, chaque lampion porte le nom de quelqu'un. Quand on meurt, on l'allume une dernière fois, et on le laisse partir sur l'eau. C'est triste. C'est beau aussi.", {})],
				"interpelle": [L("Hé ! Pied-Sec ! Tu veux entendre une histoire de poisson ?", {"visites_max": 0}, "salut"), L("{surnom} ! J'en ai une nouvelle !", {"visites_min": 1}, "rire")],
			}},
		# V274 : l'étal des articles de pêche, au coin du grand quai
		{"id": "hamecon_ma", "corps": "babette", "nom": "Hameçon", "titre": "marchande d'articles de pêche", "maison": GP + "porte_10", "depart": GP + "e_5",
			"agenda": [[5, 12, GP + "peche_etal"], [12, 13, TERRASSE], [13, 20, GP + "peche_etal"], [20, 23, TERRASSE], [23, 5, "maison"]],
			"teinte": SABLE_BLEU, "ondin": {"nageoires": N_CORAIL, "forme": "pointe", "taille_nageoires": 1.0},
			"costume": {"cheveux": CH_CUIVRE, "coiffure": "tresse", "yeux": Y_AQUA,
				"tenue": [T("chemise_courte", E_ECRU, "lin"), T("pantalon", E_VERT), T("bottes", E_CIRE, "cuir"), T("tablier", E_BRIQUE, "toile"), {"v": "ch_bonnet", "c": E_CIRE, "tissu": "laine"}]},
			"humeur_base": 0.7, "traits": {"bavard": 0.9, "humour": 0.7, "curiosite": 0.6, "susceptible": 0.3, "rancunier": 0.1},
			"aime": {"lune_argent": 3.0, "corde_chanvre": 2.0, "barracuda": 2.0, "the_vert": 1.5}, "deteste": {"vieille_botte": -0.3},
			# (les appâts frais : chez Varech, à la criée)
			"boutique": {"vend": {"canne_bambou": 25, "canne_lancer": 60, "canne_gros": 140, "moulinet_laiton": 40, "moulinet_nacre": 110, "fil_tresse": 35, "fil_fluoro": 45,
				"cuiller": 15, "leurre_nageur": 30, "turlutte": 12, "plume_traine": 18, "fusil_harpon": 70, "fusil_harpon_long": 160, "combinaison": 50}, "achete": {"vieille_botte": 1}},
			# V277 : les concours de pêche (planete_v268/concours.gd)
			"sujets_speciaux": [{"id": "c277:menu", "label": "Le concours de pêche ?", "si": {}}],
			"repliques": {
				"accueil": [
					L("Belle eau ! Hameçon, articles de pêche : cannes, moulinets, fils, appâts, leurres. Tout ce qu'il faut pour parler aux poissons, sauf la patience. Celle-là, je ne la vends pas : personne n'en a assez pour m'en céder.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Ça mord ? Raconte. Avec les poids. Je saurai si tu mens : tout le monde ment sur les poids.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("J'ai vendu trois turluttes ce matin. Ce soir, les seiches vont avoir une drôle de surprise.", {}, "rire")],
				"lui": [
					L("Je fabrique tout moi-même : les cannes de bambou viennent de Lagon-Clair, les moulinets de Cale-Sèche, et les leurres… de mes nuits sans sommeil. Chaque poisson nageur a un nom. Je ne te dirai pas lesquels.", {}),
					L("Ma grand-mère disait : un pêcheur sans appât, c'est un Ondin qui regarde l'eau. Ça repose, mais ça ne nourrit pas.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Retiens ça, Pied-Sec : le ver de sable pour les petits de la lagune, la crevette pour le récif, le calamar pour les gros du fond — les appâts frais, c'est chez Varech, à la criée. La cuiller brille pour les chasseurs du jour ; la turlutte, c'est pour les seiches, la nuit. Accroche-les depuis ton sac.", {}),
					L("Quand la marée monte, ça mord plus vite : les poissons montent avec elle pour manger. Regarde ton carnet, il te dit la marée. Moi, je la sens dans mes nageoires.", {"sujet_min": ["ile", 1]}),
					L("Sous l'eau, au fusil harpon ? Approche sans bruit, et si tu restes immobile, ils viennent te voir. Mais garde l'œil : les murènes dans les trous du récif, les méduses près de la surface. Et au large… un poisson qui saigne, et les requins arrivent.", {"sujet_min": ["ile", 1]}),
					L("En bateau, deux façons. Jette l'ancre au-dessus des grands fonds et lance comme d'ici. Ou fais de la traîne : un leurre derrière toi, au ralenti, au large. Une plume de traîne, et les bonites deviennent folles. Et si tu vois des oiseaux plonger au loin : fonce. C'est une chasse, le banc est dessous.", {"sujet_min": ["ile", 1]}),
					L("Au Nord, à Froidécume, pas de coraux : des forêts d'algues et des morues. Le poisson-perroquet, lui, ne vit qu'autour de Lagon-Clair. Et la Lune d'argent… ne monte du tombant que la nuit. On dit. Moi, je ne l'ai jamais vue.", {"sujet_min": ["ile", 2]}),
				],
				"rumeur": [L("Mérou a cassé trois lignes sur le même congre. Il dit que c'est le même. Il l'appelle Grand-Père. Je lui ai vendu du fil tressé. Grand-Père n'a qu'à bien se tenir.", {}, "rire")],
				"interpelle": [L("Hé, Pied-Sec ! Tu pêches avec quoi, toi ? Viens voir une vraie canne !", {"visites_max": 0}, "salut"), L("{surnom} ! J'ai reçu des leurres neufs !", {"visites_min": 1})],
			}},
		{"id": "amarre_ma", "corps": "rodrigue", "nom": "Amarre", "titre": "docker du grand quai", "maison": GP + "porte_8", "depart": GP + "e_5",
			"agenda": [[6, 12, QUAI], [12, 13, TERRASSE], [13, 19, QUAI], [19, 20, GP + "place"], [20, 23, GP + "veillee_8"], [23, 6, "maison"]],
			"teinte": ABYSSE, "ondin": {"nageoires": N_BLEU, "forme": "eventail", "taille_nageoires": 1.1, "taille": 1.06},
			"costume": {"cheveux": CH_NUIT, "coiffure": "queue", "yeux": Y_AQUA,
				"tenue": [T("chemise_courte", E_ECRU, "lin"), T("pantalon", E_GRIS), T("bottes", E_CUIR, "cuir"), T("ceinture_ample", E_CUIR, "cuir"), T("gilet", E_CUIR, "cuir")]},
			"humeur_base": 0.6, "traits": {"bavard": 0.5, "humour": 0.7, "curiosite": 0.4, "susceptible": 0.4, "rancunier": 0.2},
			"aime": {"corde_chanvre": 3.0, "sardines_grillees": 2.0, "brochette_poisson": 2.0}, "deteste": {"caillou": -0.3},
			"repliques": {
				"accueil": [
					L("Attention aux cordages ! … Belle eau. Amarre, docker du grand quai. Je charge, je décharge, j'attache, je détache. Tu as besoin d'une main ? J'en ai deux, et elles sont libres. Pour une minute.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Ton bateau tient bien ? J'ai refait ton nœud, l'autre jour. Il était… original.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Un caboteur de Cale-Sèche à décharger, deux navettes à amarrer, et le soleil. Ça me va.", {})],
				"lui": [
					L("Je connais quarante nœuds. Trente-neuf servent. Le quarantième, je l'ai inventé ; il ne tient rien, mais il est joli.", {}, "rire"),
					L("Mon nom ? Ma mère m'a eu sur le quai, entre deux bateaux. Elle a regardé autour d'elle, elle a vu une amarre. Voilà.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Les caboteurs vont de village en village avec ce que chacun fabrique : les filets des Filets-Bleus, la morue de Froidécume, les lampions de Mille-Lanternes. Tout passe par ce quai.", {}),
					L("Ici, on ne se bat pas. Quand deux Ondins ne sont pas d'accord, ils se poussent à l'eau. Le premier qui remonte a perdu : il avait froid.", {"sujet_min": ["ile", 1]}, "rire"),
				],
				"rumeur": [L("Capitaine Nacre fait semblant d'être sévère, mais elle donne des sardines aux mouettes quand personne ne regarde. Moi, je regarde.", {}, "rire")],
				"interpelle": [L("Pied-Sec ! Pousse-toi un peu, j'ai une caisse !", {"visites_max": 0}), L("{surnom} ! Un coup de main ?", {"visites_min": 1})],
			}},
		# ================================================================ la place
		{"id": "ressac_ma", "corps": "bertrand", "nom": "Ressac", "titre": "musicien de Grand-Ponton", "maison": GP + "porte_9", "depart": GP + "place_so",
			"agenda": [[10, 13, "maison"], [13, 17, GP + "banc_2"], [17, 20, TERRASSE], [20, 23, GP + "banc_2"], [23, 10, "maison"]],
			"teinte": VERT_EAU, "ondin": {"nageoires": N_TURQUOISE, "forme": "eventail", "taille_nageoires": 1.0},
			"costume": {"cheveux": CH_ALGUE, "coiffure": "long_b", "yeux": Y_GRIS,
				"tenue": [T("chemise_longue", E_ECRU, "lin"), T("gilet", E_BRIQUE, "cuir"), T("pantalon", E_MARINE), T("chaussures", E_CUIR, "cuir")]},
			"humeur_base": 0.7, "traits": {"bavard": 0.7, "humour": 0.7, "curiosite": 0.6, "susceptible": 0.4, "rancunier": 0.1},
			"aime": {"coquillage_chanteur": 3.0, "tisane_brume": 2.0, "pain_miel": 1.5}, "deteste": {"vieille_botte": -0.4},
			"repliques": {
				"accueil": [
					L("Belle eau… attends, je finis la mesure. … Voilà. Ressac. Je joue pour la Veillée, et pour ceux qui passent. Tu passes, donc je joue pour toi.", {"visites_max": 0}, "salut"),
					L("{surnom} ! J'ai ajouté un couplet. Sur un Pied-Sec qui tombe d'une navette. Ce n'est pas toi. Enfin, pas encore.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Le vent est dans le bon sens : il emporte ma musique jusqu'aux pontons. Les pêcheurs disent que ça fait fuir les poissons. Les poissons ne se sont jamais plaints.", {}, "rire")],
				"lui": [
					L("Ma chanson parle des deux lunes : Flux qui court devant, Reflux qui la suit sans jamais la rattraper. Elle n'est pas finie. Elle ne le sera jamais : c'est le sujet.", {}),
					L("Mère Écume dit que j'ai oublié la fin. C'est faux. Je ne l'ai jamais connue. C'est différent.", {"sujet_min": ["lui", 1]}, "rire"),
				],
				"ile": [
					L("Chaque village a sa musique. À Lagon-Clair, des tambours d'eau. À Froidécume, des chants de travail. À Mille-Lanternes, des clochettes. Ici, il y a moi. Ils ont eu de la chance, là-bas.", {}, "rire"),
					L("La Veillée commence quand Flux sort de l'eau, à l'est. Je joue jusqu'à ce que Reflux la rejoigne. Certains soirs, c'est long. Je connais beaucoup de couplets.", {"sujet_min": ["ile", 1]}),
				],
				"rumeur": [L("Grand-mère Lagune raconte qu'il y a une cloche sous l'eau, quelque part au Grand Fond. Les nuits de double pleine lune, on l'entend sonner. J'ai essayé de jouer la même note. Les mouettes sont parties.", {}, "rire")],
				"interpelle": [L("Pied-Sec ! Une chanson ? Elle est gratuite, et presque finie.", {"visites_max": 0}, "salut"), L("{surnom} ! J'ai un nouveau couplet !", {"visites_min": 1})],
			}},
		{"id": "lagune_ma", "corps": "philomene", "nom": "Grand-mère Lagune", "titre": "conteuse de Grand-Ponton", "maison": GP + "porte_3", "depart": GP + "place_n",
			"agenda": [[9, 12, GP + "banc_1"], [12, 14, TERRASSE], [14, 19, GP + "banc_1"], [19, 20, GP + "place"], [20, 23, GP + "veillee_4"], [23, 9, "maison"]],
			"azur": {"vieux": true},
			"teinte": PERLE, "ondin": {"nageoires": N_NACRE, "forme": "eventail", "taille_nageoires": 0.9},
			"costume": {"cheveux": CH_ECUME, "coiffure": "chignon", "yeux": Y_ARGENT, "age": 0.9,
				"tenue": [T("corsage_long", E_GRIS, "lin"), T("jupe_longue", E_MARINE, "laine"), T("chaussures", E_CUIR, "cuir"), T("cape", E_VERT, "laine")]},
			"humeur_base": 0.65, "traits": {"bavard": 1.0, "humour": 0.6, "curiosite": 0.6, "susceptible": 0.3, "rancunier": 0.2},
			"aime": {"tisane_brume": 2.5, "pain_miel": 2.0, "coquillage_chanteur": 2.5, "carte_postale": 2.0}, "deteste": {"caillou": -0.3},
			"repliques": {
				"accueil": [
					L("Approche, approche. Un Pied-Sec ! Assieds-toi. Je suis Lagune. Je raconte. Les jeunes disent que je raconte trop. Les jeunes n'ont rien à raconter.", {"visites_max": 0}, "salut"),
					L("{surnom} ! Tu tombes bien : j'en ai une nouvelle. Enfin, une vieille, mais tu ne la connais pas.", {"visites_min": 1}, "rire"),
				],
				"humeur": [L("Mes vieilles nageoires sentent la pluie. Elle viendra cette nuit. Ou demain. Ou la semaine prochaine. Elles sont vieilles.", {}, "rire")],
				"lui": [
					L("Je suis née pendant une tempête, sur un radeau, entre deux villages. Ma mère disait que c'est pour ça que je ne tiens pas en place. Je tiens en place. C'est ma langue qui ne tient pas.", {}, "rire"),
					L("Je suis allée à Tourne-Phare il y a soixante-dix ans. J'ai posé le pied sur la roche, et j'ai pleuré. Tout le monde pleure, la première fois. La terre, c'est si dur.", {"sujet_min": ["lui", 1]}),
				],
				"ile": [
					L("Au commencement, il n'y avait que l'eau. Flux est tombée du ciel et a fait des vagues ; Reflux est tombée après elle, pour la consoler. Les vagues ont poussé du sable, le sable a fait les hauts-fonds, et nos aïeux ont planté les premiers pieux. Voilà Maréa.", {}),
					L("Sous le Grand Fond, il y a une cloche. Personne ne l'a mise là. Les nuits de double pleine lune, elle sonne. Je l'ai entendue deux fois. La troisième, j'irai voir.", {"sujet_min": ["ile", 1]}),
					L("Les Lumens sont venus du ciel, avec leurs vaisseaux de lumière. Ils ont regardé la mer longtemps, sans rien dire. Puis ils ont bâti l'Escale. Je crois qu'ils cherchaient quelque chose. Je crois qu'ils cherchent encore.", {"sujet_min": ["ile", 2]}),
				],
				"rumeur": [L("Vieux Balise a vu une troisième lune. Il ne ment jamais. Il oublie, mais il ne ment pas.", {})],
				"interpelle": [L("Petit ! Toi, le Pied-Sec ! Viens que je te raconte.", {"visites_max": 0}, "salut"), L("{surnom} ! Assieds-toi une minute.", {"visites_min": 1})],
			}},
	]
