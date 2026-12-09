extends Node3D
## V257 : les Blobs de Haute-Gelée — le chef d'orchestre de l'île qui flotte haut dans le ciel d'Ysmara, au-
## dessus du cratère des Arrivées. Il construit l'île (ile_blobs.gd), fait naître ses douze Dignitaires (un
## par image, pendant le voyage), tient leurs places, et le cercle de lumière : un téléporteur dans le
## cratère (un cercle de pierres pâles et de runes), qui monte à l'île, et son jumeau au bord de l'île, qui
## redescend. Pour l'instant, le cercle du cratère marche dès le début (pour visiter l'île) ; la quête du
## secret des Blobs (V259) le cachera derrière des indices dans les quatre villes.
## Les habitants vivent sous ce nœud : quand on rentre chez nous, ils s'endorment avec Ysmara.
## V258 : le palais s'ouvre (la quête du plateau : Dame Pectine confie le plateau du roi ; les gardes laissent
## toujours passer le plateau ; on le porte au roi Gloup XIV, sur son trône) ; les douze chapeaux du roi (le
## vieux chapeau de pierre ouvre la trappe derrière le trône) ; l'escalier secret descend à la salle des
## Anciens (le Grand Œil, les quatre miroirs, les cinq Anciens). La salle compte comme « sur l'île » (on n'y
## est pas « tombé ») ; les soleils d'Ysmara ne l'éclairent pas (planete.gd).
## V259 : la quête du secret. Le cercle de lumière du cratère est caché sous terre ; quatre yeux de pierre
## (oeil_ancien_v259.gd), un dans chaque ville d'en bas, l'ouvrent quand on les a tous réveillés (des habitants
## de chaque ville en parlent). Là-haut, l'Aïeul Agaragar dit le secret des Blobs ; ensuite, les miroirs de la
## salle des Anciens sont des portes vers les quatre villes, et les yeux, des chemins jusqu'à l'île. (Une partie
## où l'on est déjà monté garde son cercle ouvert.)

const Ile = preload("res://scripts/planete_v222/ile_blobs.gd")
const Palais = preload("res://scripts/planete_v222/palais_v258.gd")
const Oeil = preload("res://scripts/planete_v222/oeil_ancien_v259.gd")
## V259 : les quatre yeux : la ville, son chef (planete_v222), à quelle distance de son cœur, vers où (degrés ;
## -1 : vers l'île), la pierre, le nom.
const YEUX := [
	["mycelia", "nyctals", 5.6, -1.0, Color(0.55, 0.4, 0.65), "Mycélia"],
	["pogo", "givres", 3.6, 270.0, Color(0.75, 0.88, 1.0), "Pogo-les-Glaces"],
	["grouillebourg", "trognes", 8.5, -1.0, Color(0.78, 0.58, 0.38), "Grouillebourg"],
	["vertige", "eclats", 3.3, -1.0, Color(0.25, 0.25, 0.32), "Vertige"],
]
const HABITANTS := "res://scripts/pnj/blobs_habitants_v257.gd"
const PNJ := "res://scripts/pnj/pnj_blob_v257.gd"
const CERCLE_LOCAL := Vector3(-30.0, 0.0, -24.0)   # le cercle de lumière du cratère (par rapport au centre d'Ysmara)

var main: Node
var planete: Node
var ville: Node3D
var habitants: Array = []
var by_id: Dictionary = {}
var visite: bool = false             # monté sur l'île au moins une fois
var vue: bool = false                # remarqué l'île dans le ciel, d'en bas
var montees: int = 0
var cercle := Vector3.ZERO           # le cercle de lumière du cratère (monde, au sol)
var sur_ile: bool = false            # le joueur est là-haut (depuis la dernière montée)
var _sur := Vector3.INF              # le dernier endroit sûr de l'île
var _a_naitre: Array = []
var _claims: Dictionary = {}
var _runes: StandardMaterial3D
var _occupe: bool = false
var _t: float = 0.0
var _verif_t: float = 0.0
var _ms: float = 0.0
# V258 : la quête du plateau, le palais, le passage, la salle des Anciens
var plateau: String = ""             # "" : sur la table de la confiserie ; "porte" : on le porte ; "livre" : le roi l'a mangé
var palais_ouvert: bool = false
var passage: bool = false            # la trappe derrière le trône est ouverte
var salle_vue: bool = false          # descendu dans la salle des Anciens au moins une fois
var chapeaux_souleves: int = 0
var _ancien_i: Dictionary = {}       # où l'on en est de ce que dit chaque Ancien
var _oeil_i: int = 0
var _roi_a_vu: bool = false
# V259 : la quête du secret
var yeux: Dictionary = {}            # ville -> vrai quand son œil est ouvert
var cercle_ouvert: bool = false      # le cercle de lumière du cratère est sorti de terre
var secret: bool = false             # l'Aïeul Agaragar a dit le secret
var yeux_n: Dictionary = {}          # ville -> l'œil (nœud)
var yeux_pos: Dictionary = {}        # ville -> où il est (monde)
var _cercle_n: Node3D
var _cercle_ouv: float = 0.0
var _ancien_oeil_dit: Dictionary = {}
var _agaragar_compte: int = 0
var _sol: Node                       # (le sol d'Ysmara : planete.hauteur rend 0 tant qu'Ysmara se construit)
# V263 : la cour et les fêtes (ville.cour_v263 : la relève, la fête, les rebonds)
var audiences: int = 0               # combien de fois le roi nous a reçus (la première : l'Ordre de la Goutte)
var _cour_data: Dictionary = {}      # (le record de la course, à rendre à la cour quand l'île est bâtie)
var _cour_appliquee: bool = false
var _releve_dite: String = ""        # la relève dont on a déjà parlé (« jour:heure ») ; le départ, la cérémonie
var _releve_sortie: String = ""
var _fete_dite: int = -1             # le jour (temps_v56.day_count) dont on a déjà annoncé la fête
var _cour_dedans: Dictionary = {}    # les places de la cour dans la salle du trône (quand le palais est fermé : devant)
# V264 : le royaume qui rayonne (le Port des Nuages, les bulles, les ambassades)
var port_ouvert: bool = false
var pot: String = ""                 # le pot sans étiquette : "" ; "porte" (Chantilly l'a confié) ; "page" (l'Aïeul a donné la page) ; "fait"
var _port_data: Dictionary = {}
var _port_applique: bool = false
var _amb_nes: bool = false
var _agendas_ok: int = -1
var _agendas_avant: Dictionary = {}
var _atterrit: bool = false

const ANCIENS_DIT := {
	"agaragar": [
		"L'Aïeul Agaragar se tourne vers toi, lentement : « Tu es monté. Tu as porté le plateau. Tu as soulevé le bon chapeau. Nous savions que ce serait toi. Nous savons beaucoup de choses. Pas tout. C'est pour cela que nous regardons. »",
		"L'Aïeul Agaragar : « Le roi croit qu'il règne. Les Dignitaires croient qu'ils gouvernent. Ici, personne ne croit rien : nous voyons. Voir, c'est la seule chose qui ne se trompe pas. »",
		"L'Aïeul Agaragar : « Dans chaque ville d'en bas, nous avons laissé un œil. Ils ne le savent pas. Si tu les trouves tous les quatre, reviens. Nous aurons à parler, toi et nous. »",
		"L'Aïeul Agaragar ferme son grand œil, un instant : « Nous étions là avant l'île. Avant Ysmara aussi, peut-être. Nous ne nous souvenons plus très bien. C'est long, avant. »",
	],
	"carraghene": [
		"Carraghène ne quitte pas son miroir des yeux : « Je regarde Pogo-les-Glaces, au nord. Depuis toujours. Les Givrés croient que le Petit Soleil s'est allumé tout seul. Nous l'avons un peu aidé. Juste un peu. »",
		"Carraghène : « Leur Glacière descend plus bas qu'ils ne le pensent. Nous le savons : c'est nous qui l'avons creusée en premier. »",
		"Carraghène : « Un Givré a levé les yeux vers notre île, hier. Longtemps. Il n'a rien vu, bien sûr. Mais il a levé les yeux. Ça arrive de plus en plus souvent, depuis que tu es là. »",
	],
	"alginate": [
		"Alginate, tourné vers son miroir : « Je regarde Mycélia, à l'ouest. Mycélia dort le jour et rêve la nuit. J'écoute ses rêves. Depuis quelque temps, ils parlent souvent de toi. »",
		"Alginate : « L'Arbre-Mère est plus vieux que les Nyctals. Pas plus vieux que nous. Il le sait : il se tient toujours un peu plus droit quand je le regarde. »",
		"Alginate : « Il y a, au pied de l'Arbre-Mère, quelque chose que les Nyctals n'ont jamais vu. Ils marchent dessus tous les soirs. »",
	],
	"xanthane": [
		"Xanthane, sans se retourner : « Je regarde Vertige, à l'est, au bord du Grand Gouffre. Les Éclats croient que le Gouffre n'a pas de fond. Il en a un. Nous y avons posé quelque chose. »",
		"Xanthane : « Ils ont ouvert une guilde pour descendre dans le Gouffre. Très bien. Chaque palier qu'ils trouvent, nous l'avons laissé là pour eux. »",
		"Xanthane : « Le Fanal de Vertige ne s'éteint jamais. Nous non plus, nous ne nous éteignons jamais. C'est peut-être pour cela qu'on se regarde, lui et moi. »",
	],
	"guar": [
		"Guar, tourné vers son miroir : « Je regarde Grouillebourg, au sud, dans le désert. Grouillebourg fait du bruit. Beaucoup. C'est pratique : quand on fait du bruit, on n'entend pas ceux qui écoutent. »",
		"Guar : « Les Trognes croient avoir inventé la soupe. Nous leur avons laissé croire. Croire, ça occupe. Et la soupe est bonne : nous la regardons souvent. »",
		"Guar : « Tu as rendu ses rouages à la Grande Bricole ? Ou pas encore ? Peu importe. Nous l'avons vu, ou nous le verrons. Pour nous, c'est un peu pareil. »",
	],
}
const ECOUTER := {
	"agaragar": ["E : écouter l'Aïeul Agaragar", "Gâchette : écouter l'Aïeul Agaragar"],
	"carraghene": ["E : écouter Carraghène", "Gâchette : écouter Carraghène"],
	"alginate": ["E : écouter Alginate", "Gâchette : écouter Alginate"],
	"xanthane": ["E : écouter Xanthane", "Gâchette : écouter Xanthane"],
	"guar": ["E : écouter Guar", "Gâchette : écouter Guar"],
}
const OUVRIR_DIT := {
	"mycelia": "Tu poses la main sur la pierre, entre deux racines de l'Arbre-Mère. La paupière de pierre glisse : l'œil s'ouvre, et un rayon de lumière file jusqu'à l'île qui flotte dans le ciel.",
	"pogo": "Tu balaies le givre de la dalle, derrière le Petit Soleil. L'œil de pierre s'ouvre, et un rayon de lumière file jusqu'à l'île qui flotte dans le ciel.",
	"grouillebourg": "Tu poses la main sur la dalle, sur la place du Grand Chaudron. Personne n'entend le déclic, dans tout ce bruit : l'œil s'ouvre, et un rayon de lumière file jusqu'à l'île qui flotte.",
	"vertige": "Tu touches la dalle grise, au pied du Fanal. L'œil de pierre s'ouvre, le Fanal scintille, et un rayon de lumière file jusqu'à l'île qui flotte dans le ciel.",
}
const COMPTE_DIT := ["", "Un œil sur quatre est ouvert.", "Deux yeux sur quatre sont ouverts.", "Trois yeux sur quatre sont ouverts. Plus qu'un."]
const QUATRE_DIT := "Les quatre yeux sont ouverts ! Au cratère des Arrivées, près du vaisseau, la terre tremble : un cercle de pierres pâles sort du sol, ses runes s'allument. Le chemin de l'île est ouvert."
const QUATRE_DIT_DEJA := "Les quatre yeux sont ouverts. Là-haut, dans la salle sous le palais, quelqu'un t'attend."
const AGARAGAR_COMPTE := ["",
	"L'Aïeul Agaragar : « Un œil s'est ouvert, en bas. Nous l'avons senti, comme un courant d'air frais. Encore trois. »",
	"L'Aïeul Agaragar : « Deux yeux ouverts. La moitié du chemin. Les Dignitaires n'ont rien remarqué : c'est bien. »",
	"L'Aïeul Agaragar : « Trois yeux. Il n'en manque qu'un. Ne te presse pas : nous avons attendu si longtemps, nous savons attendre encore un peu. »"]
const SECRET_DIT := [
	"L'Aïeul Agaragar ferme son grand œil, longtemps. Puis : « Les quatre yeux sont ouverts. Écoute donc le secret de Haute-Gelée. Nous ne gouvernons pas Ysmara pour la posséder : nous la regardons pour qu'elle ne s'efface pas. Un monde que personne ne regarde finit par s'oublier lui-même. Depuis toujours, nous regardons seuls. Et nous sommes fatigués. »",
	"L'Aïeul Agaragar : « Il fallait un regard venu d'ailleurs. Le tien. C'est nous qui avons demandé aux Lumens de t'amener. Désormais, tu regardes avec nous : nos miroirs sont des portes pour toi, et nos yeux, des chemins jusqu'ici. » Les cinq Anciens s'inclinent. Sur la vasque du Grand Œil, tu trouves 200 pièces et trois perles.",
]
const APRES_SECRET_DIT := [
	"L'Aïeul Agaragar : « Va, regarde, reviens. Un monde, ça se regarde comme une soupe sur le feu : souvent, et sans se presser. »",
	"L'Aïeul Agaragar : « Le roi ne sait toujours rien. Laisse-le ainsi. Il dort si bien. »",
	"L'Aïeul Agaragar : « Passe par les miroirs quand tu veux. Ils te reconnaissent, maintenant. Ils te trouvent un peu petit, mais ils te reconnaissent. »",
]
const ANCIEN_OEIL_DIT := {
	"carraghene": ["pogo", "Carraghène se retourne enfin : « Tu as ouvert l'œil de Pogo. Je l'ai senti, comme une main fraîche sur le front. Le Petit Soleil brille un peu plus fort, depuis. »"],
	"alginate": ["mycelia", "Alginate te regarde : « L'œil des racines est ouvert. Mycélia a rêvé de toi, cette nuit-là : je l'ai entendu. Un très beau rêve. Avec des lanternes. »"],
	"xanthane": ["vertige", "Xanthane se tourne vers toi : « L'œil du Fanal est ouvert. Le Fanal et moi, nous nous regardons enfin dans les yeux. C'est plus facile, à deux yeux. »"],
	"guar": ["grouillebourg", "Guar : « L'œil de la place est ouvert. Grouillebourg n'a rien remarqué : trop de bruit. C'est parfait. »"],
}
const PORTE_DIT := {
	"pogo": ["E : traverser le miroir vers Pogo-les-Glaces", "Gâchette : traverser le miroir vers Pogo-les-Glaces"],
	"mycelia": ["E : traverser le miroir vers Mycélia", "Gâchette : traverser le miroir vers Mycélia"],
	"vertige": ["E : traverser le miroir vers Vertige", "Gâchette : traverser le miroir vers Vertige"],
	"grouillebourg": ["E : traverser le miroir vers Grouillebourg", "Gâchette : traverser le miroir vers Grouillebourg"],
}
const OEIL_DIT := [
	"Le Grand Œil te regarde. Rien que toi. Tu as l'impression qu'il te connaît depuis bien avant que le vaisseau des Lumens ne se pose sur Ysmara.",
	"Dans l'iris du Grand Œil passent des images : le vaisseau des Lumens qui se pose, toi qui en descends, le Bourlingueur qui file sur la banquise, et des villes que tu ne connais pas encore.",
	"Le Grand Œil cligne. Une seule fois, lentement. Les cinq Anciens cessent de murmurer, puis reprennent, plus bas.",
]
const MIROIR_DIT := {
	"pogo": "Dans le miroir du nord : Pogo-les-Glaces, vu d'en haut, comme si l'on flottait au-dessus. La banquise, le Petit Soleil, les toits ronds… L'image tremble un peu, comme de l'eau, puis se fige.",
	"mycelia": "Dans le miroir de l'ouest : Mycélia, au cœur de la jungle lumineuse, vue d'en haut. L'Arbre-Mère, les lanternes, les chapeaux des champignons. Un petit point brille au pied de l'arbre, et semble te regarder.",
	"vertige": "Dans le miroir de l'est : Vertige, au bord du Grand Gouffre, vu d'en haut. Le Fanal, les cristaux, et le Gouffre, noir, qui descend plus loin que le miroir ne peut voir.",
	"grouillebourg": "Dans le miroir du sud : Grouillebourg, vu d'en haut, dans son désert. Le Grand Chaudron fume. Tu crois entendre le bruit de la ville. Tu crois seulement.",
}
const CHAPEAU_DIT := [
	"Sous le melon : un bonbon à la menthe, très vieux, dans un papier doré. Le roi le garde « pour les grandes occasions ». Il n'y en a jamais eu. Tu le remets en place.",
	"Dans le haut-de-forme : un petit lapin en gelée. Il te regarde, il tremble, il ne dit rien. Tu reposes le chapeau sur lui, doucement.",
	"Le bonnet à poil est si lourd que tu le reposes tout de suite. Un mot est cousu dedans : « Pour les parades. Ne pas éternuer. »",
	"La perruque poudrée te fait éternuer. Un petit nuage blanc. Le roi fait semblant de ne rien voir.",
	"Sous la toque : une recette. « Gelée de lune : de la lune, de la gelée. » Signé : Pectine. C'est tout.",
	"Une casquette de facteur, « Poste des Nuages ». Le roi l'a empruntée à Gommette pour savoir ce qu'on ressent à porter des lettres. Il ne l'a jamais rendue.",
	"Un béret mauve. Dedans, en lettres brodées : « Pour les jours où je veux qu'on me laisse tranquille. » Il est usé jusqu'à la trame.",
	"Une tiare de cristal. Elle chante tout bas quand on la soulève : une seule note, longue, un peu triste.",
	"Un bicorne de capitaine. Dedans, plié en quatre, une très vieille carte d'Ysmara : quatre villes y sont marquées d'un petit œil. Tu la remets avec soin.",
	"",
	"Un grand chapeau à plume. La plume se dresse toute seule, te chatouille le nez, puis se recouche, satisfaite.",
	"Une petite couronne de voyage, pliante. Le roi ne voyage jamais. Elle est toute neuve.",
]
const PORTRAIT_DIT := [
	"Gloup Ier, le Fondateur. Sur la plaque : « Il posa la première gelée. » En haut à gauche du tableau, tout petit, un œil peint. Personne ne l'a jamais remarqué. Sauf toi.",
	"Gloup VII, le Distrait. Il a régné quarante ans sans s'en apercevoir. Le peintre l'a représenté demandant où il était. Dans le coin, le même petit œil.",
	"Gloup XI, l'Immobile. Il n'a jamais quitté son trône, même pour le portrait : le peintre est venu à lui, et n'est jamais reparti. Le petit œil, encore, en haut à gauche.",
	"Gloup XIII, qui ne voulait pas. Sur la plaque : « Il voulait être jardinier. » Il a quand même régné. Dans le coin, le petit œil a l'air désolé pour lui.",
]


func setup(m: Node, p: Node) -> void:
	main = m
	planete = p
	name = "Blobs_v257"


## Construit l'île (une fois, en plusieurs appels : un morceau à chaque fois), le cercle du cratère, et
## prépare la naissance des habitants. Vrai quand tout est fini.
func construire(sol: Node, decor: Node) -> bool:
	if ville != null and ville.construite:
		return true
	var t0: int = Time.get_ticks_usec()
	if ville == null:
		ville = Ile.new()
		ville.name = "HauteGelee"
		add_child(ville)
	if not ville.construire_etape(sol):
		_ms += float(Time.get_ticks_usec() - t0) / 1000.0
		return false
	_cercle_cratere(sol)
	_sol = sol
	_yeux_construire()
	_poser_cercle()
	if ville.palais_v258 != null:
		ville.palais_v258.appliquer(palais_ouvert, passage, plateau)
	# rien ne pousse sur le cercle du cratère
	decor.zones_libres.append([Vector2(cercle.x, cercle.z), 12.0])
	# on entre chez chacun, et dans les quatre boutiques
	planete.noter_portes(ville, "azur", ville.portes_v257, "azur")
	if ResourceLoader.exists(HABITANTS) and ResourceLoader.exists(PNJ):
		_a_naitre = load(HABITANTS).all_profiles()
	_ms += float(Time.get_ticks_usec() - t0) / 1000.0
	var pire: Array = ["", 0.0]
	for e in ville.etapes_ms:
		if float(e[1]) > float(pire[1]):
			pire = e
	print("ILE_MANGA_V257: Haute-Gelée construite en %d ms (le plus long morceau : %s, %d ms)" % [int(_ms), str(pire[0]), int(pire[1])])
	return true


## Le cercle de lumière du cratère : des dalles pâles, un anneau de runes, cinq petites pierres levées.
func _cercle_cratere(sol: Node) -> void:
	cercle = Vector3(sol.centre.x + CERCLE_LOCAL.x, 0.0, sol.centre.z + CERCLE_LOCAL.z)
	cercle.y = sol.hauteur(cercle.x, cercle.z)
	var n := Node3D.new()
	n.name = "Cercle_cratere"
	add_child(n)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	var pierre := Color(0.86, 0.82, 0.9)
	st.set_color(pierre)
	preload("res://scripts/planete_v222/rover.gd").tube(st, Vector3(0, -0.6, 0), Vector3(0, 0.18, 0), 6.2, 6.0, 36)
	for i in range(36):
		var a0: float = TAU * i / 36.0
		var a1: float = TAU * (i + 1) / 36.0
		st.set_color(Color(0.92, 0.88, 0.95))
		st.add_vertex(Vector3(0, 0.19, 0))
		st.add_vertex(Vector3(cos(a1) * 6.0, 0.19, sin(a1) * 6.0))
		st.add_vertex(Vector3(cos(a0) * 6.0, 0.19, sin(a0) * 6.0))
	for k in range(5):
		var b: float = TAU * k / 5.0 + 0.3
		var p := Vector3(cos(b) * 5.3, 0.1, sin(b) * 5.3)
		st.set_color(pierre.darkened(0.1))
		preload("res://scripts/planete_v222/rover.gd").tube(st, p, p + Vector3(0, 2.2, 0), 0.35, 0.18, 6)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = preload("res://scripts/planete_v222/decor.gd")._mat(Color(1, 1, 1), 0.7)
	n.add_child(mi)
	# les runes (elles luisent, plus fort la nuit)
	_runes = StandardMaterial3D.new()
	_runes.albedo_color = Color(0.6, 0.95, 1.0)
	_runes.emission_enabled = true
	_runes.emission = Color(0.45, 0.9, 1.0)
	_runes.emission_energy_multiplier = 1.0
	_runes.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var sr := SurfaceTool.new()
	sr.begin(Mesh.PRIMITIVE_TRIANGLES)
	sr.set_normal(Vector3.UP)
	# (V258 : une couleur dès le départ : les billes en posent une — avant, un millier d'erreurs au chargement)
	sr.set_color(Color(1, 1, 1))
	for r in [[3.9, 4.25], [1.7, 1.85]]:
		for i in range(40):
			var a0: float = TAU * i / 40.0
			var a1: float = TAU * (i + 1) / 40.0
			var p0 := Vector3(cos(a0) * r[0], 0.21, sin(a0) * r[0])
			var p1 := Vector3(cos(a1) * r[0], 0.21, sin(a1) * r[0])
			var q0 := Vector3(cos(a0) * r[1], 0.21, sin(a0) * r[1])
			var q1 := Vector3(cos(a1) * r[1], 0.21, sin(a1) * r[1])
			for v in [p0, q1, q0, p0, p1, q1]:
				sr.add_vertex(v)
	for k in range(5):
		var b2: float = TAU * k / 5.0 + 0.3
		var p2 := Vector3(cos(b2) * 5.3, 2.42, sin(b2) * 5.3)
		_bille(sr, p2, 0.26)
	var mr := MeshInstance3D.new()
	mr.mesh = sr.commit()
	mr.material_override = _runes
	mr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mr)
	n.position = cercle
	_cercle_n = n


## V259 : les quatre yeux de pierre, un par ville (les villes sont bâties avant l'île).
func _yeux_construire() -> void:
	if planete == null:
		return
	for y in YEUX:
		var chef: Variant = planete.get(str(y[1]))
		if chef == null or (chef as Node).get("ville") == null:
			continue
		var v: Node3D = (chef as Node).ville
		var c: Vector3 = v.centre
		var vers_ile := Vector3(ville.centre.x - c.x, 0, ville.centre.z - c.z).normalized()
		var deg: float = float(y[3])
		if deg < 0.0:
			deg = rad_to_deg(atan2(vers_ile.z, vers_ile.x))
		var interdits: Array = []
		if str(y[0]) == "mycelia":
			# (pas sur une racine de l'Arbre-Mère : sept racines, mycelia.gd)
			for k in range(7):
				interdits.append(rad_to_deg(TAU * k / 7.0 + 0.3))
		var p: Vector3 = Oeil.placer(c, v.spots, float(y[2]), deg, interdits)
		p.y = _sol.hauteur(p.x, p.z)
		var o: Node3D = Oeil.new()
		add_child(o)
		o.position = p - global_position
		o.construire(str(y[0]), y[4], vers_ile, ville.centre + Vector3(0, -60.0, 0))
		if bool(yeux.get(str(y[0]), false)):
			o.ouvrir(true)
		yeux_n[str(y[0])] = o
		yeux_pos[str(y[0])] = p


func nb_yeux() -> int:
	var n: int = 0
	for k in yeux:
		if bool(yeux[k]):
			n += 1
	return n


## Le cercle du cratère : sous terre tant qu'il est caché.
func _poser_cercle() -> void:
	if _cercle_n == null:
		return
	var u: float = _cercle_ouv * _cercle_ouv * (3.0 - 2.0 * _cercle_ouv)
	_cercle_n.position = cercle + Vector3(0, -2.9 * (1.0 - u), 0) - global_position
	_cercle_n.visible = u > 0.001


func _bille(st: SurfaceTool, c: Vector3, r: float) -> void:
	preload("res://scripts/planete_v222/decor.gd")._boule(st, c, Vector3.ONE * r * 2.0, 8, Color(1, 1, 1))


## Un habitant naît à chaque appel (planete_v222 l'appelle à chaque image tant qu'il en reste).
func pas() -> void:
	if _a_naitre.is_empty() or ville == null:
		return
	var data: Dictionary = _a_naitre.pop_front()
	var P = load(str(data.get("classe", PNJ)))
	var home: String = str(data.get("maison", ""))
	var start: String = home if ville.points.has(home) else "place_0"
	var npc: Node3D = P.new()
	add_child(npc)
	npc.setup(main, data, ville.points, ville.graph, start)
	npc.setup_azur(self, data)
	var saved: Variant = main.pending_pnj_v31.get(str(data["id"]), {})
	if saved is Dictionary and not (saved as Dictionary).is_empty():
		npc.load_data(saved)
	main.npcs_v31.append(npc)
	habitants.append(npc)
	by_id[str(data["id"])] = npc
	if _a_naitre.is_empty():
		print("ILE_MANGA_V257: %d Dignitaires à Haute-Gelée" % habitants.size())


func tous_nes() -> void:
	while not _a_naitre.is_empty():
		pas()


func en_attente() -> int:
	return _a_naitre.size()


# =================================================================== ce que les habitants demandent

func spot(nom: String) -> Dictionary:
	if ville != null and (ville.spots as Dictionary).has(nom):
		return ville.spots[nom]
	return {}


func spot_free(nom: String, who: Node) -> bool:
	var c: Variant = _claims.get(nom, null)
	return c == null or c == who or not is_instance_valid(c)


func claim_spot(nom: String, who: Node) -> void:
	_claims[nom] = who


func release_spot(nom: String, who: Node) -> void:
	if _claims.get(nom, null) == who:
		_claims.erase(nom)


func concert_on() -> bool:
	return false


func hour() -> float:
	var tp: Node = main.get("temps_v56")
	return float(tp.hour) if tp != null else 10.0


func contains(p: Vector3) -> bool:
	return ville != null and ville.contains(p)


## V258 : dans la salle des Anciens (creusée sous le palais) ?
func dans_salle(p: Vector3) -> bool:
	return ville != null and ville.palais_v258 != null and ville.palais_v258.dans_salle(p)


func place_name(p: Vector3) -> String:
	if ville != null:
		match ville.zone_at(p):
			"hg_place":
				return "Haute-Gelée, la place de la Grande Gelée"
			"hg_palais":
				return "Haute-Gelée, devant le palais du roi Gloup XIV"
			"hg_teleporteur":
				return "Haute-Gelée, le cercle de lumière"
			"hg_trone":
				return "Haute-Gelée, la salle du trône du roi Gloup XIV"
			"hg_salle":
				return "Haute-Gelée, sous le palais : la salle des Anciens"
			"hg_bulles":
				return "Haute-Gelée, le Quartier des Bulles"
			"hg_marche":
				return "Haute-Gelée, le Quartier du Marché"
			"hg_artisans":
				return "Haute-Gelée, le Quartier des Artisans"
			"hg_pont_bulles":
				return "Haute-Gelée, le Pont des Bulles"
			"hg_pont_marche":
				return "Haute-Gelée, le Pont du Marché"
			"hg_pont_artisans":
				return "Haute-Gelée, le Pont des Artisans"
			"hg_opera":
				return "Haute-Gelée, l'Opéra de la Gelée"
			"hg_musee":
				return "Haute-Gelée, le musée de la dynastie"
			"hg_academie":
				return "Haute-Gelée, l'Académie royale"
			"hg_observatoire":
				return "Haute-Gelée, l'observatoire de l'Académie"
			"hg_avenue":
				return "Haute-Gelée, l'avenue des Processions"
			"hg_jeux":
				return "Haute-Gelée, le Jardin des Jeux"
			"hg_port":
				return "Haute-Gelée, le Port des Nuages"
			"hg_ambassades":
				return "Haute-Gelée, l'allée des Ambassades"
			"hg_amb_givres":
				return "Haute-Gelée, l'ambassade des Givrés"
			"hg_amb_nyctals":
				return "Haute-Gelée, l'ambassade des Nyctals"
			"hg_amb_trognes":
				return "Haute-Gelée, l'ambassade de Grouillebourg"
			"hg_amb_eclats":
				return "Haute-Gelée, l'ambassade de Vertige"
			"hg_corps_garde":
				return "Haute-Gelée, le Corps de garde"
	return "Haute-Gelée, l'île des Blobs"


# =================================================================== le cercle de lumière

func register_interactions(d: Node) -> void:
	if d == null:
		return
	var me = self
	d._interactions.append({"id": "blobs_monter", "pos": cercle + Vector3.UP * 0.6, "radius": 4.2,
		"text": "E : entrer dans le cercle de lumière", "vr": "Gâchette : entrer dans le cercle de lumière",
		"call": func(): me.monter(), "when": func(): return me.planete.lieu == "ysmara" and not me._occupe and me.cercle_ouvert})
	d._interactions.append({"id": "blobs_descendre", "pos": (ville.objets["teleporteur"] as Vector3) + Vector3.UP * 0.4, "radius": 4.6,
		"text": "E : redescendre sur Ysmara (le cercle de lumière)", "vr": "Gâchette : redescendre sur Ysmara",
		"call": func(): me.descendre(), "when": func(): return me.planete.lieu == "ysmara" and not me._occupe})
	d._interactions.append({"id": "blobs_grille", "pos": ville.objets["grille"], "radius": 3.6,
		"text": "E : la grille du palais", "vr": "Gâchette : la grille du palais",
		"call": func(): me.grille(), "when": func(): return me.planete.lieu == "ysmara" and not me.palais_ouvert})
	d._interactions.append({"id": "blobs_statue", "pos": ville.objets["statue"], "radius": 9.5,
		"text": "E : lire la plaque de la statue", "vr": "Gâchette : lire la plaque de la statue",
		"call": func(): me.planete.dire("« Sa Majesté Gloup XIV, qui règne sur Haute-Gelée. Et un peu au-delà. » Sous la plaque, en tout petit : « Et au-dessus de lui, ceux qui voient. »", 8.0),
		"when": func(): return me.planete.lieu == "ysmara"})
	_interactions_palais(d)
	_interactions_yeux(d)
	_interactions_monuments(d)
	_interactions_cour(d)
	_interactions_port(d)
	var vues: Array = [
		"Dans la longue-vue : Pogo-les-Glaces, au nord, sur la banquise. On voit la place, le Petit Soleil, et même ce qu'on mange au Four du Dégel. Un peu trop bien.",
		"Dans la longue-vue : Mycélia, à l'ouest, dans la jungle lumineuse. Les Nyctals dorment encore. Quelqu'un a noté l'heure de leur réveil au crayon, sur le bord de la lunette.",
		"Dans la longue-vue : Vertige, à l'est, au bord du Grand Gouffre, et Grouillebourg, au sud, dans le désert. La lunette est réglée exactement sur leurs places. Elle n'a pas bougé depuis longtemps.",
	]
	for i in range(3):
		var idx: int = i
		d._interactions.append({"id": "blobs_longue_vue_%d" % i, "pos": (ville.objets["belvedere_%d" % (i + 1)] as Vector3) + Vector3.UP * 1.0, "radius": 3.2,
			"text": "E : regarder dans la longue-vue", "vr": "Gâchette : regarder dans la longue-vue",
			"call": func(): me.planete.dire(vues[idx], 8.0), "when": func(): return me.planete.lieu == "ysmara"})


const MonumentsV262 = preload("res://scripts/planete_v222/monuments_v262.gd")
## V262 : les plaques des portraits du musée de la dynastie (les originaux), dans l'ordre des rois.
const CARTELS := [
	"Gloup Ier, le Fondateur. Sur la plaque : « Il posa la première gelée. » En haut à gauche, le petit œil peint. Le même que sur la copie du palais. Fondant ne l'a donc pas inventé.",
	"Gloup II, l'Architecte. Sur la plaque : « Il dessina la place, la fontaine, et le palais en forme de goutte. » On dit qu'il dessinait tout en goutte, même les escaliers. Ses escaliers n'ont jamais été construits.",
	"Gloup III, le Gourmand. Sur la plaque : « Il goûta chaque pot de la Gelière, un par un, pendant trente ans. » Le peintre l'a représenté une cuillère à la main. Il n'a pas voulu la poser.",
	"Gloup IV, le Navigateur. Sur la plaque : « Il fit souffler les premières bulles volantes et descendit lui-même voir le Dessous. » Il en revint sans rien dire, et fit construire la balustrade. Son carnet de bord est dans une vitrine.",
	"Gloup V, le Sage. Sur la plaque : « Il écrivit les Lois de la Gelée. » Il n'y en a qu'une. Elle est dans une vitrine, elle aussi.",
	"Gloup VI, le Bref. Sur la plaque : « Il régna trois jours, puis abdiqua pour devenir pâtissier. » Ses gâteaux de lune sont encore vendus à la Halle. Le portrait sent un peu le sucre.",
	"Gloup VII, le Distrait. Sur la plaque : « Il régna quarante ans sans s'en apercevoir. » Un œil plus gros que l'autre, comme sur la copie du palais. Fondant n'avait pas exagéré.",
	"Gloup VIII, le Danseur. Sur la plaque : « Il inventa le Grand Tremblement. » Le peintre a dû s'y reprendre neuf fois : le roi ne tenait pas en place.",
	"Gloup IX, l'Astronome. Sur la plaque : « Il compta les étoiles jusqu'à mille, puis il s'endormit. » Sa chaise est à l'Académie. Elle grince.",
	"Gloup X, le Grand. Sur la plaque : « Il était très grand. » C'est tout. Au crayon, sous la plaque, quelqu'un a ajouté : « et très gentil ».",
	"Gloup XI, l'Immobile. Sur la plaque : « Il ne quitta jamais son trône. » Le peintre est venu à lui, et n'est jamais reparti : il s'est peint lui-même dans le coin, tout petit, son pinceau à la main. Le petit œil le regarde.",
	"Gloup XII, le Prudent. Sur la plaque : « Il arrêta la Flotte des Nuages. Il avait ses raisons. » Lesquelles ? La plaque ne le dit pas. Dans le coin, le petit œil non plus.",
	"Gloup XIII, qui ne voulait pas. Sur la plaque : « Il voulait être jardinier. » Il a quand même régné. Sur ce portrait-ci, il tient un arrosoir.",
	"Sa Majesté Gloup XIV. Sur la plaque : « Il règne. » La toile est presque vide : le roi n'est jamais venu poser. On a peint le trône, et une couronne qui flotte au-dessus, en attendant. Le petit œil, lui, est déjà là.",
]
const VITRINES_DIT := [
	"La Louche d'or. Le cartel dit : « Copie. L'originale, celle du premier Gélier, a été égarée le jour du couronnement de Gloup II. » Au crayon, quelqu'un a barré « égarée » et écrit « empruntée ».",
	"La première couronne, celle de Gloup Ier. Elle tiendrait sur une prune. Le cartel dit : « Les rois grandissent. Les couronnes, non. »",
	"Le carnet de bord de Gloup IV, ouvert sur une page : quatre villes dessinées à l'encre, tout en bas, et sur chacune, un petit œil. Au bas de la page, d'une écriture qui tremble : « Ils m'ont vu. »",
	"Les Lois de la Gelée, écrites par Gloup V. Le rouleau est long. Il n'y a qu'une ligne, tout en haut : « Ne secouez pas. »",
]
const LIVRES_DIT := [
	"Tu prends un livre : « Les Lois de la Gelée, commentées », tome IV. Neuf cents pages sur la seule loi. Tu le remets en place, sans le secouer.",
	"Tu prends un livre : « Grouillebourg, la ville où l'on mange de la soupe », écrit par quelqu'un qui n'y est jamais allé. La soupe y est décrite comme « une gelée qui a renoncé ».",
	"Tu prends un livre : « Quatre mille étoiles et leurs prénoms », par Dragée. Il en manque. Elle a laissé des pages blanches, pour plus tard.",
	"Tu prends un livre : « Pourquoi Haute-Gelée ne tombe pas ». Toutes les pages sont blanches, sauf la dernière : « À suivre. »",
	"Tu prends un livre : « La Flotte des Nuages, ses bulles, ses routes ». Le chapitre sur la dernière traversée a été arraché.",
	"Tu prends un livre : « Danser sans pieds », par Guimauve. Il n'y a que des dessins. Les Blobs y tremblent avec beaucoup de grâce.",
	"Tu prends un livre : « Mycélia, Pogo, Vertige : petit guide d'en bas ». Une carte y est pliée. Quatre villes, et sur chacune, un petit œil, gommé à moitié.",
]


## V262 : les monuments de Haute-Gelée : les socles des rois, les portraits et les vitrines du musée, la
## Grande Toile, la scène de l'Opéra, les livres et le tableau de l'Académie, la grande lunette, l'Arche.
func _interactions_monuments(d: Node) -> void:
	if ville == null or ville.monuments_v262 == null:
		return
	var mon: Node3D = ville.monuments_v262
	var me = self
	for st in mon.statues:
		var k: int = int(st[1])
		var txt: String
		if k == 100:
			txt = "Gloup Ier, le Fondateur, en or, au milieu du musée. Il lève la Louche d'or. Le sculpteur lui a fait les yeux mi-clos, l'air entendu, comme à tous les Blobs. Sur le socle : « Il posa la première gelée. Quelqu'un la lui avait tendue. »"
		else:
			txt = "Sur le socle : « %s ». Son portrait est au musée de la dynastie, juste à côté." % str(MonumentsV262.ROIS[k])
		var t2: String = txt
		d._interactions.append({"id": "blobs_statue_roi_%d" % k, "pos": (st[0] as Vector3) + Vector3.UP * 0.8, "radius": 1.8,
			"text": "E : lire le socle", "vr": "Gâchette : lire le socle",
			"call": func(): me.planete.dire(t2, 8.0), "when": func(): return me.planete.lieu == "ysmara"})
	for pt in mon.portraits:
		var k2: int = int(pt[1])
		d._interactions.append({"id": "blobs_cartel_%d" % k2, "pos": (pt[0] as Vector3) + Vector3.UP * 0.8, "radius": 1.4,
			"text": "E : lire la plaque du portrait", "vr": "Gâchette : lire la plaque du portrait",
			"call": func(): me.planete.dire(CARTELS[k2], 10.0), "when": func(): return me.planete.lieu == "ysmara"})
	for vt in mon.vitrines:
		var k3: int = int(vt[1])
		d._interactions.append({"id": "blobs_vitrine_%d" % k3, "pos": (vt[0] as Vector3) + Vector3.UP * 0.8, "radius": 1.3,
			"text": "E : regarder la vitrine", "vr": "Gâchette : regarder la vitrine",
			"call": func(): me.planete.dire(VITRINES_DIT[k3], 9.0), "when": func(): return me.planete.lieu == "ysmara"})
	var toile_dit: Array = [
		"La Grande Toile de Fondant, à gauche de la porte : Gloup Ier à Gloup VII, en rang, chacun dans sa couleur, tous avec le même air entendu. La peinture est encore fraîche par endroits. Ça sent le jaune.",
		"La Grande Toile, à droite de la porte : Gloup VIII est peint ; les six suivants sont encore au fusain. Au bout, un quinzième cadre, à peine esquissé, vide. Fondant dit que c'est « pour plus tard ». Pour qui ?",
	]
	for i in range(mon.toiles.size()):
		var idx: int = i
		d._interactions.append({"id": "blobs_toile_%d" % i, "pos": (mon.toiles[i] as Vector3) + Vector3.UP * 0.8, "radius": 2.4,
			"text": "E : regarder la Grande Toile", "vr": "Gâchette : regarder la Grande Toile",
			"call": func(): me.planete.dire(TOILE_PORT_DIT if idx == 1 and me.port_ouvert else toile_dit[idx], 9.0), "when": func(): return me.planete.lieu == "ysmara"})
	d._interactions.append({"id": "blobs_scene_opera", "pos": mon.scene + Vector3.UP * 0.8, "radius": 3.2,
		"text": "E : regarder la scène", "vr": "Gâchette : regarder la scène",
		"call": func(): me.scene_opera(), "when": func(): return me.planete.lieu == "ysmara"})
	for j in range(mon.livres.size()):
		var idx2: int = j
		d._interactions.append({"id": "blobs_livre_%d" % j, "pos": (mon.livres[j] as Vector3) + Vector3.UP * 0.8, "radius": 1.2,
			"text": "E : prendre un livre", "vr": "Gâchette : prendre un livre",
			"call": func(): me.planete.dire(LIVRES_DIT[idx2 % LIVRES_DIT.size()], 8.0), "when": func(): return me.planete.lieu == "ysmara"})
	d._interactions.append({"id": "blobs_tableau", "pos": mon.tableau + Vector3.UP * 0.8, "radius": 2.0,
		"text": "E : lire le tableau", "vr": "Gâchette : lire le tableau",
		"call": func(): me.planete.dire("Au tableau, à la craie : deux soleils, une flèche qui descend, et la question du jour : « Pourquoi Haute-Gelée ne tombe-t-elle pas ? » Dessous, d'une autre écriture : « Parce qu'on la tient. » Quelqu'un a essayé de l'effacer. Ça n'a pas marché.", 9.0),
		"when": func(): return me.planete.lieu == "ysmara"})
	d._interactions.append({"id": "blobs_carte_ysmara", "pos": mon.carte + Vector3.UP * 0.8, "radius": 1.8,
		"text": "E : regarder la carte d'Ysmara", "vr": "Gâchette : regarder la carte d'Ysmara",
		"call": func(): me.planete.dire("La carte d'Ysmara, la planète plate : Pogo-les-Glaces au nord, Mycélia à l'ouest, Vertige à l'est, Grouillebourg au sud. Au milieu, sur un fil, une petite goutte de gelée : Haute-Gelée. Anis a écrit « à l'échelle ». Ce n'est pas à l'échelle.", 9.0),
		"when": func(): return me.planete.lieu == "ysmara"})
	d._interactions.append({"id": "blobs_lunette", "pos": mon.lunette + Vector3.UP * 0.6, "radius": 1.5,
		"text": "E : regarder dans la grande lunette", "vr": "Gâchette : regarder dans la grande lunette",
		"call": func(): me.grande_lunette(), "when": func(): return me.planete.lieu == "ysmara"})
	d._interactions.append({"id": "blobs_arche", "pos": mon.arche + Vector3(0, 1.0, -3.0), "radius": 5.0,
		"text": "E : lire l'inscription de l'arche", "vr": "Gâchette : lire l'inscription de l'arche",
		"call": func(): me.planete.dire("Tout en haut de l'arche, en lettres d'or : « Aux Quatorze, qui ont tenu l'île en l'air. » Dessous, plus petit, d'une autre main : « Et à ceux qui la tiennent encore. »", 8.0),
		"when": func(): return me.planete.lieu == "ysmara"})


## L'Opéra : le soir (de 20 h à 22 h), Dame Praline chante ; le reste du temps, la scène attend.
func scene_opera() -> void:
	var h: float = hour()
	if h >= 20.0 and h < 22.0:
		planete.dire("Dame Praline chante « l'Air de la Goutte ». Maître Nonnette bat la mesure devant la fosse, Guimauve tremble en cadence à côté d'elle. Au contre-ut, les gouttes du lustre tintent toutes ensemble. Au premier rang, quelqu'un essuie une larme de gelée.", 10.0)
	else:
		planete.dire("Le rideau bleu et or est tiré. Le décor peint montre le ciel de Haute-Gelée : deux soleils, une île rose, des nuages. Un panneau, au bord de la scène : « Ce soir, vingt heures, Dame Praline. Enfin. »", 9.0)


## La grande lunette de l'observatoire : la nuit, le ciel (et un petit point bleu) ; le jour, les deux soleils.
func grande_lunette() -> void:
	var h: float = hour()
	if h >= 20.0 or h < 6.0:
		planete.dire("Dans la grande lunette : le ciel noir, plein d'étoiles. Et là, juste au-dessus de l'horizon, un petit point bleu qui clignote un peu. Ton monde. Il a l'air tout petit, et très loin. Il a l'air sympathique.", 9.0)
	else:
		planete.dire("Dans la grande lunette, en plein jour : le verre est fumé. Les deux soleils, l'un derrière l'autre, comme deux pièces d'or. Sur le bord de la lunette, au crayon : « Ne pas regarder sans le verre. D. »", 9.0)


## On monte à l'île : un éclair de lumière, et l'on est au bord de Haute-Gelée, au cercle jumeau.
func monter() -> void:
	if _occupe or ville == null:
		return
	montees += 1
	await _sauter(ville.arrivee, Vector3(0, 0, -1))
	sur_ile = true
	_sur = ville.arrivee
	if not visite:
		visite = true
		planete.dire("Le cercle de lumière t'a soulevé… Tu es sur l'île qui flotte au-dessus du cratère : Haute-Gelée, la ville des Blobs. Des Dignitaires brillants comme des bonbons te regardent arriver, l'air de quelqu'un qui savait que tu viendrais.", 10.0)


## On redescend : on se retrouve au cercle du cratère.
func descendre() -> void:
	if _occupe:
		return
	sur_ile = false
	_sur = Vector3.INF
	await _sauter(cercle + Vector3(0, 0.35, 7.5), Vector3(0, 0, 1))
	sur_ile = false
	_sur = Vector3.INF


func _sauter(vers: Vector3, face: Vector3) -> void:
	_occupe = true
	if main != null and main.has_method("sfx"):
		main.sfx("teleporteur", main._player_pos_v27(), 0.0)
	var d: Node = main.get("donjon_v35") if main != null else null
	var fondu: bool = d != null and d.has_method("_fade_to") and is_inside_tree()
	if fondu:
		await d._fade_to(1.0, 0.3)
	main.place_player_v35(vers, face)
	if main.has_method("sfx"):
		main.sfx("rayon_montee", vers, -4.0)
	if fondu:
		await d._fade_to(0.0, 0.45)
	_occupe = false


func grille() -> void:
	if palais_ouvert:
		return
	var gardes: int = 0
	for id in ["flan", "mousse", "gelbert"]:
		var g: Node = by_id.get(id)
		if g != null and is_instance_valid(g) and (g as Node3D).global_position.distance_to(ville.grille) < 14.0:
			gardes += 1
	if plateau == "porte":
		# V258 : le plateau passe toujours
		palais_ouvert = true
		ville.palais_v258.ouvrir_palais()
		if main != null and main.has_method("sfx"):
			main.sfx("grille", ville.grille + Vector3(0, 1.5, 0), 0.0)
			main.sfx("grande_porte", ville.palais_v258.porte_dehors + Vector3(0, 3.0, 0), -6.0)
		if gardes > 0:
			planete.dire("Le garde regarde le plateau. Puis toi. Puis le plateau. « Le plateau passe toujours », dit-il enfin, et il ouvre la grille d'or. Au fond de la cour, la grande porte rouge du palais s'ouvre toute seule.", 9.0)
		else:
			planete.dire("Sur la cloche d'argent, le sceau royal se met à briller : la grille d'or le reconnaît et s'ouvre toute seule, en chantant. Au fond de la cour, la grande porte rouge du palais s'ouvre à son tour.", 9.0)
		return
	if gardes > 0:
		planete.dire("La grille d'or est fermée. « Le palais n'est pas ouvert aux visiteurs, ordre de Sa Majesté », dit un garde sans bouger un seul poil de son bonnet. « Sauf le plateau du roi, évidemment. Le plateau passe toujours. »", 8.0)
	else:
		planete.dire("La grille d'or est fermée à clé. Derrière, la cour, le grand escalier, la porte du palais. Pas un bruit. Juste, très loin dessous, comme un bourdonnement.", 7.0)


# =================================================================== V258 : le plateau, le palais, la salle des Anciens

func _interactions_palais(d: Node) -> void:
	var me = self
	var pal: Node3D = ville.palais_v258
	if pal == null:
		return
	d._interactions.append({"id": "blobs_plateau", "pos": pal.guichet + Vector3.UP * 0.5, "radius": 1.8,
		"text": "E : prendre le plateau du roi", "vr": "Gâchette : prendre le plateau du roi",
		"call": func(): me.prendre_plateau(), "when": func(): return me.planete.lieu == "ysmara" and me.plateau == ""})
	for k in range(pal.chapeaux.size()):
		var idx: int = k
		d._interactions.append({"id": "blobs_chapeau_%d" % k, "pos": pal.chapeaux[k][3], "radius": 0.62,
			"text": "E : soulever le chapeau", "vr": "Gâchette : soulever le chapeau",
			"call": func(): me.chapeau(idx), "when": func(): return me.planete.lieu == "ysmara"})
	for k in range(pal.portraits.size()):
		var idx2: int = k
		d._interactions.append({"id": "blobs_portrait_%d" % k, "pos": pal.portraits[k], "radius": 1.3,
			"text": "E : lire la plaque du portrait", "vr": "Gâchette : lire la plaque du portrait",
			"call": func(): me.planete.dire(PORTRAIT_DIT[idx2], 9.0), "when": func(): return me.planete.lieu == "ysmara"})
	d._interactions.append({"id": "blobs_dalle", "pos": pal.trappe, "radius": 2.3,
		"text": "E : regarder la dalle", "vr": "Gâchette : regarder la dalle",
		"call": func(): me.planete.dire("Derrière le trône, une dalle de pierre grise, bien plus vieille que le marbre autour. Un œil y est gravé. Il est du même gris que… quelque chose que tu as déjà vu, ici, dans la salle du trône.", 8.0),
		"when": func(): return me.planete.lieu == "ysmara" and not me.passage})
	d._interactions.append({"id": "blobs_trappe", "pos": pal.trappe, "radius": 2.3,
		"text": "E : descendre l'escalier secret", "vr": "Gâchette : descendre l'escalier secret",
		"call": func(): me.descendre_salle(), "when": func(): return me.planete.lieu == "ysmara" and me.passage and not me._occupe})
	d._interactions.append({"id": "blobs_remonter", "pos": pal.remonter, "radius": 1.8,
		"text": "E : remonter l'escalier", "vr": "Gâchette : remonter l'escalier",
		"call": func(): me.remonter_palais(), "when": func(): return me.planete.lieu == "ysmara" and not me._occupe})
	d._interactions.append({"id": "blobs_oeil", "pos": pal.salle + Vector3.UP * 0.2, "radius": 2.6,
		"text": "E : regarder le Grand Œil", "vr": "Gâchette : regarder le Grand Œil",
		"call": func(): me.regarder_oeil(), "when": func(): return me.planete.lieu == "ysmara"})
	for m in pal.miroirs:
		var vid: String = str(m["id"])
		d._interactions.append({"id": "blobs_miroir_" + vid, "pos": m["devant"], "radius": 1.4,
			"text": "E : regarder dans le miroir", "vr": "Gâchette : regarder dans le miroir",
			"call": func(): me.planete.dire(MIROIR_DIT[vid], 9.0), "when": func(): return me.planete.lieu == "ysmara" and not me.secret})
	for a in pal.anciens:
		var aid: String = str(a.id)
		d._interactions.append({"id": "blobs_ancien_" + aid, "pos": (a as Node3D).global_position, "radius": 2.2,
			"text": ECOUTER[aid][0], "vr": ECOUTER[aid][1],
			"call": func(): me.ancien(aid), "when": func(): return me.planete.lieu == "ysmara"})


func _interactions_yeux(d: Node) -> void:
	var me = self
	for y in YEUX:
		var vid: String = str(y[0])
		if not yeux_pos.has(vid):
			continue
		d._interactions.append({"id": "blobs_oeil_" + vid, "pos": (yeux_pos[vid] as Vector3) + Vector3.UP * 0.2, "radius": 1.7,
			"text": "E : toucher l'œil de pierre", "vr": "Gâchette : toucher l'œil de pierre",
			"call": func(): me.toucher_oeil(vid), "when": func(): return me.planete.lieu == "ysmara" and not bool(me.yeux.get(vid, false))})
		d._interactions.append({"id": "blobs_oeil_monter_" + vid, "pos": (yeux_pos[vid] as Vector3) + Vector3.UP * 0.2, "radius": 1.7,
			"text": "E : monter à Haute-Gelée par l'œil", "vr": "Gâchette : monter à Haute-Gelée par l'œil",
			"call": func(): me.monter(), "when": func(): return me.planete.lieu == "ysmara" and me.secret and not me._occupe})
	var pal: Node3D = ville.palais_v258
	if pal == null:
		return
	for m in pal.miroirs:
		var mid: String = str(m["id"])
		d._interactions.append({"id": "blobs_porte_" + mid, "pos": m["devant"], "radius": 1.4,
			"text": PORTE_DIT[mid][0], "vr": PORTE_DIT[mid][1],
			"call": func(): me.traverser(mid), "when": func(): return me.planete.lieu == "ysmara" and me.secret and not me._occupe})


## V259 : on réveille l'œil de pierre d'une ville.
func toucher_oeil(vid: String) -> void:
	if bool(yeux.get(vid, false)) or not yeux_n.has(vid):
		return
	yeux[vid] = true
	(yeux_n[vid] as Node3D).call("ouvrir", false)
	if main != null and main.has_method("sfx"):
		main.sfx("pierre_glisse", yeux_pos[vid], 0.0)
		main.sfx("sceau_eveil", yeux_pos[vid], -3.0)
	var n: int = nb_yeux()
	if n < 4:
		planete.dire(str(OUVRIR_DIT[vid]) + "\n" + str(COMPTE_DIT[n]), 10.0)
		return
	if cercle_ouvert:
		planete.dire(str(OUVRIR_DIT[vid]) + "\n" + QUATRE_DIT_DEJA, 11.0)
		return
	cercle_ouvert = true
	if main != null and main.has_method("sfx"):
		main.sfx("rayon_montee", cercle, 0.0)
	planete.dire(str(OUVRIR_DIT[vid]) + "\n" + QUATRE_DIT, 12.0)


## V259 : par un miroir de la salle des Anciens, on descend à côté de l'œil d'une ville.
func traverser(vid: String) -> void:
	if _occupe or not yeux_pos.has(vid):
		return
	var p: Vector3 = yeux_pos[vid]
	var chef: Variant = null
	for y in YEUX:
		if str(y[0]) == vid:
			chef = planete.get(str(y[1]))
	var c: Vector3 = (chef as Node).ville.centre if chef != null else p
	var dehors := Vector3(p.x - c.x, 0, p.z - c.z)
	dehors = dehors.normalized() if dehors.length() > 0.01 else Vector3(0, 0, 1)
	var arrivee: Vector3 = p + dehors * 1.4
	arrivee.y = _sol.hauteur(arrivee.x, arrivee.z) + 0.2
	sur_ile = false
	_sur = Vector3.INF
	await _sauter(arrivee, -dehors)
	sur_ile = false
	_sur = Vector3.INF
	planete.dire("Tu traverses le miroir comme on traverse de l'eau froide… et te voilà en bas, à côté de l'œil de pierre. Il te fait un clin d'œil.", 7.0)


## On prend le plateau du roi sur la petite table de la confiserie.
func prendre_plateau() -> void:
	if plateau != "":
		return
	plateau = "porte"
	ville.palais_v258.plateau_pris()
	if main != null and main.has_method("sfx"):
		main.sfx("clochette", ville.palais_v258.guichet + Vector3(0, 1.0, 0), 0.0)
	var pe: Node = by_id.get("pectine")
	if pe != null and is_instance_valid(pe) and (pe as Node3D).global_position.distance_to(ville.palais_v258.guichet) < 9.0:
		planete.dire("« Ah, mon petit, merci ! » Dame Pectine te tend le plateau d'argent : la gelée de lune du roi, sous sa cloche. « Au palais, vite ! Les gardes laissent toujours passer le plateau. »", 9.0)
	else:
		planete.dire("Sur la petite table, un mot : « Pour le palais. Porteur, ne traînez pas ! — P. » Tu prends le plateau d'argent : la gelée de lune du roi, sous sa cloche. Les gardes laissent toujours passer le plateau, dit-on.", 9.0)


## Le plateau arrive au trône : le roi l'engloutit.
func livrer() -> void:
	if plateau != "porte":
		return
	plateau = "livre"
	ville.palais_v258.plateau_livre()
	var inv: Node = main.get("inventory_v28") if main != null else null
	if inv != null:
		inv.add("piece", 40)
		inv.add("gateau_lune", 2)
	if main != null and main.has_method("sfx"):
		main.sfx("glorb_rire", ville.palais_v258.trone + Vector3(0, 2.0, 0), 0.0)
	planete.dire("Tu poses le plateau devant le trône. Le roi Gloup XIV soulève la cloche, renifle, et engloutit la gelée de lune d'un seul « gloup ». « Ah, Pectine. Toujours parfaite. Restez donc, visiteur : vous êtes le premier d'en bas à entrer ici. Et ne touchez pas à nos chapeaux. » Il te fait donner 40 pièces et deux gâteaux de lune.", 11.0)


## On soulève le chapeau « k » ; le chapeau de pierre ouvre la trappe derrière le trône.
func chapeau(k: int) -> void:
	var pal: Node3D = ville.palais_v258
	pal.soulever(k)
	chapeaux_souleves += 1
	var roi: Node = by_id.get("gloup")
	var roi_la: bool = roi != null and is_instance_valid(roi) and (roi as Node3D).global_position.distance_to(main._player_pos_v27()) < 16.0
	if k == Palais.BON_CHAPEAU:
		if passage:
			planete.dire("Le vieux chapeau de pierre. Sous lui, l'œil gravé sur la patère te regarde. La trappe, derrière le trône, est ouverte.", 6.0)
			return
		passage = true
		pal.ouvrir_passage()
		if main != null and main.has_method("sfx"):
			main.sfx("pierre_glisse", pal.trappe + Vector3(0, 0.5, 0), 0.0)
			main.sfx("sceau_eveil", pal.trappe + Vector3(0, 0.5, 0), -4.0)
		if roi_la:
			roi.call("say_bubble", "Pas celui-là !… Oh. Trop tard.", 4.0)
		planete.dire("Tu soulèves le vieux chapeau de pierre. Dessous, sur la patère, un œil gravé s'ouvre… Clac ! Derrière le trône, la dalle grise glisse sur le côté : un escalier descend dans le noir, très loin sous le palais.", 10.0)
		return
	if roi_la and not _roi_a_vu:
		_roi_a_vu = true
		roi.call("say_bubble", "Nos chapeaux ! … Bon. Mais vous les remettez en place.", 4.0)
	planete.dire(CHAPEAU_DIT[k], 8.0)


## L'escalier secret : on descend (longtemps) jusqu'à la salle des Anciens. Les miroirs montrent leur ville.
func descendre_salle() -> void:
	if _occupe or not passage:
		return
	_occupe = true
	var pal: Node3D = ville.palais_v258
	var d: Node = main.get("donjon_v35") if main != null else null
	var fondu: bool = d != null and d.has_method("_fade_to") and is_inside_tree()
	if main != null and main.has_method("sfx"):
		main.sfx("pierre_glisse", main._player_pos_v27(), -6.0)
	if fondu:
		await d._fade_to(1.0, 0.4)
	# (dans le noir, encore au palais, au soleil : les miroirs prennent leur image, l'un après l'autre)
	await pal.rafraichir_miroirs(planete)
	main.place_player_v35(pal.arrivee_salle, (pal.salle - pal.arrivee_salle) * Vector3(1, 0, 1))
	if main.has_method("sfx"):
		main.sfx("murmures", pal.salle + Vector3(0, 3.0, 0), -6.0)
	if fondu:
		await d._fade_to(0.0, 0.8)
	_occupe = false
	if not salle_vue:
		salle_vue = true
		planete.dire("L'escalier tourne, tourne, descend longtemps dans la roche de l'île… Il débouche dans une salle ronde, creusée sous le palais. Au milieu flotte un œil immense, qui se tourne vers toi. Autour, quatre miroirs, et dans chaque miroir, une ville d'en bas. Cinq silhouettes nacrées flottent devant eux.", 12.0)
	else:
		planete.dire("La salle des Anciens. Le Grand Œil se tourne vers toi, comme s'il t'attendait.", 5.0)


## On remonte : derrière le trône, à côté de la trappe.
func remonter_palais() -> void:
	if _occupe:
		return
	var pal: Node3D = ville.palais_v258
	await _sauter(pal.sortie_trappe, Vector3(0, 0, 1))
	planete.dire("Tu remontes l'escalier en colimaçon… et te revoilà dans la salle du trône, derrière le grand trône d'or.", 6.0)


func regarder_oeil() -> void:
	planete.dire(OEIL_DIT[_oeil_i % OEIL_DIT.size()], 9.0)
	_oeil_i += 1


func ancien(id: String) -> void:
	var dit: Array = ANCIENS_DIT.get(id, [])
	if dit.is_empty():
		return
	# V259 : l'Aïeul compte les yeux ouverts, puis dit le secret ; les autres saluent l'œil de leur ville
	if id == "agaragar" and pot == "porte":
		await donner_pot()
		return
	if id == "agaragar":
		var n: int = nb_yeux()
		if secret:
			var j: int = int(_ancien_i.get("agaragar_secret", 0))
			planete.dire(str(APRES_SECRET_DIT[j % APRES_SECRET_DIT.size()]), 10.0)
			_ancien_i["agaragar_secret"] = j + 1
			return
		if n >= 4:
			await dire_secret()
			return
		if n > _agaragar_compte:
			_agaragar_compte = n
			planete.dire(str(AGARAGAR_COMPTE[n]), 9.0)
			return
	elif ANCIEN_OEIL_DIT.has(id):
		var od: Array = ANCIEN_OEIL_DIT[id]
		if bool(yeux.get(str(od[0]), false)) and not bool(_ancien_oeil_dit.get(id, false)):
			_ancien_oeil_dit[id] = true
			planete.dire(str(od[1]), 10.0)
			return
	var i: int = int(_ancien_i.get(id, 0))
	planete.dire(str(dit[i % dit.size()]), 11.0)
	_ancien_i[id] = i + 1


## V259 : le secret des Blobs (en deux temps), la récompense ; les miroirs et les yeux deviennent des chemins.
func dire_secret() -> void:
	if secret:
		return
	secret = true
	var inv: Node = main.get("inventory_v28") if main != null else null
	if inv != null:
		inv.add("piece", 200)
		inv.add("perle", 3)
	if main != null and main.has_method("sfx"):
		main.sfx("murmures", main._player_pos_v27(), -2.0)
	planete.dire(str(SECRET_DIT[0]), 14.0)
	if is_inside_tree():
		await get_tree().create_timer(13.0).timeout
	if main != null and main.has_method("sfx"):
		main.sfx("cristal_chante", main._player_pos_v27(), -4.0)
	planete.dire(str(SECRET_DIT[1]), 14.0)


# =================================================================== chaque image

## Le joueur a-t-il remarqué l'île dans le ciel ? Est-il là-haut ? Est-il tombé ?
func tick(delta: float, joueur: Vector3) -> void:
	if ville == null:
		return
	_t += delta
	ville.tick(delta)
	# V259 : les yeux de pierre ; le cercle du cratère sort de terre quand ils sont tous ouverts
	for o in yeux_n.values():
		(o as Node3D).call("tick", delta)
	var c_cible: float = 1.0 if cercle_ouvert else 0.0
	if absf(_cercle_ouv - c_cible) > 0.0001:
		_cercle_ouv = move_toward(_cercle_ouv, c_cible, delta * 0.22)
		_poser_cercle()
	if _runes != null:
		_runes.emission_energy_multiplier = (0.9 + sin(_t * 1.6) * 0.25) * _cercle_ouv
	# V258 : dans une maison (la pièce est bâtie loin d'ici : « joueur » n'est pas là où il est vraiment), ou
	# dans un donjon d'Ysmara : rien à vérifier (avant : on se faisait « repêcher » hors d'une maison de l'île)
	if planete != null and (planete.dedans() or planete.en_gouffre()):
		return
	if ville.palais_v258 != null:
		ville.palais_v258.tick(delta, joueur)
	# V263 : la relève de la garde, la fête, les rebonds du Jardin des Jeux
	_tick_cour(delta, joueur)
	# V264 : le Port des Nuages (ouvert ou fermé, les bulles, les ambassadeurs) ; en bulle, on n'est plus sur l'île
	_tick_port(delta, joueur)
	if en_bulle():
		return
	_verif_t += delta
	if _verif_t < 0.25 or _occupe:
		return
	_verif_t = 0.0
	# V258 : le plateau arrive au trône
	if plateau == "porte" and ville.palais_v258 != null and joueur.distance_to(ville.palais_v258.trone) < 5.5:
		livrer()
	var dedans: bool = ville.contains(joueur)
	if dedans:
		sur_ile = true
		# (V261 : sur l'herbe, loin du bord ; ou sur un quartier, ou au milieu d'un pont)
		if ville.sur_sol(joueur):
			_sur = joueur
	elif sur_ile and _sur != Vector3.INF:
		# tombé de l'île (ou passé par-dessus la balustrade) : un nuage le rattrape
		var q2 := Vector2(joueur.x - ville.centre.x, joueur.z - ville.centre.z)
		if joueur.y < ville.centre.y - 25.0 and q2.length() < Ile.RAYON + 400.0:
			main.place_player_v35(_sur, Vector3(0, 0, -1))
			planete.dire("Un nuage t'a rattrapé et t'a reposé sur l'île, tout doucement. Les nuages de Haute-Gelée sont très bien élevés.", 6.0)
		elif joueur.y < ville.centre.y - 25.0 or q2.length() > Ile.RAYON + 400.0:
			sur_ile = false
	if not vue and not dedans and Vector2(joueur.x - ville.centre.x, joueur.z - ville.centre.z).length() < 700.0 and joueur.y < ville.centre.y - 200.0:
		vue = true
		if cercle_ouvert:
			planete.dire("Lève les yeux : au-dessus du cratère, une île flotte dans le ciel, des cascades tombent de ses bords et se perdent en nuages. Personne, sur Ysmara, ne sait comment on y monte.", 9.0)
		else:
			planete.dire("Lève les yeux : au-dessus du cratère, une île flotte dans le ciel, des cascades tombent de ses bords et se perdent en nuages. Personne, sur Ysmara, ne sait comment on y monte. Les conteurs parlent de quatre yeux de pierre, cachés dans les quatre villes.", 10.0)


# =================================================================== V263 : la cour et les fêtes

const CourV263 = preload("res://scripts/planete_v222/cour_v263.gd")
const ROI_DIT := [
	"« Gloup. » Gélon traduit : « Sa Majesté a entendu dire que la Flotte des Nuages pourrait revoler. Sa Majesté n'a rien contre. Sa Majesté n'a jamais rien contre. »",
	"« Gloup, gloup. » Gélon traduit : « Sa Majesté souhaite que vous dansiez le Grand Tremblement ce soir, sur la place. Elle regardera par la fenêtre. Elle n'a pas de fenêtre. Elle regardera quand même. »",
	"« Glouuup. » Gélon traduit : « Sa Majesté se demande à quoi ressemblent les gens d'en bas, ceux qui ne sont pas vous. Des ambassadeurs, peut-être. Un jour. »",
	"« Gloup ? » Gélon traduit : « Sa Majesté demande si vous avez vu son portrait au musée. Elle le trouve très ressemblant, surtout là où il n'y a rien. »",
	"Le roi ne dit rien. Il dort. Gélon chuchote : « C'est une audience très réussie. Sa Majesté vous fait confiance : elle dort devant vous. »",
]


func _tick_cour(delta: float, joueur: Vector3) -> void:
	var cr: Node3D = ville.cour_v263
	if cr == null or cr.chemin.is_empty():
		return
	if cr.blobs == null:
		cr.blobs = self
	if not _cour_appliquee:
		cr.load_data(_cour_data)
		_cour_appliquee = true
	var h: float = hour()
	cr.tick(delta, joueur, h)
	var corps: CharacterBody3D = null
	if main != null:
		corps = main.vr_body if bool(main.get("xr_active")) else main.pc_body
	var msg: String = cr.rebondir(corps)
	if msg != "":
		dire_court(msg)
	_verif_cour_t += delta
	if _verif_cour_t < 0.5:
		return
	_verif_cour_t = 0.0
	_cour_places()
	# la relève : la sortie du Corps de garde, la cérémonie devant la grille (une fois chaque) ; ces annonces
	# attendent qu'aucun texte ne soit à l'écran (elles ne coupent pas une lecture, une réponse)
	var libre: bool = main == null or main.get("message_clock_v28") == null or float(main.message_clock_v28) <= 0.3
	var s: float = cr.releve_t(h)
	var jour: int = int(main.temps_v56.day_count) if main != null and main.get("temps_v56") != null else 0
	if s >= 0.0:
		var cle: String = "%d:%d" % [jour, int(h - s / 60.0 + 0.5)]
		var aller: float = cr.longueur / CourV263.PAS
		if s < 25.0 and _releve_sortie != cle and joueur.distance_to(cr.porte_cg) < 45.0 and libre:
			_releve_sortie = cle
			planete.dire("Tambours ! Le détachement de la Garde royale sort du Corps de garde : le capitaine, le drapeau bleu roi, deux tambours, huit gardes à bonnet à poil. Ils remontent l'avenue des Processions, au pas. Enfin, au rebond.", 9.0)
		elif s > aller and s < aller + CourV263.CEREMONIE and _releve_dite != cle and joueur.distance_to(ville.grille) < 40.0 and libre:
			_releve_dite = cle
			planete.dire("La relève de la garde. Les tambours roulent, le capitaine salue la grille du palais, et tout le détachement saute trois fois sur place, ensemble. Derrière la grille, Flan et Mousse sautent aussi, un peu en retard.", 9.0)
	# la fête : annoncée une fois par soir, si l'on est sur l'île
	if cr.fete_active(h) and sur_ile and ville.contains(joueur) and libre:
		var nuit: int = jour if h >= 12.0 else jour - 1
		if _fete_dite != nuit:
			_fete_dite = nuit
			planete.dire("Dix heures du soir : sur la place de la Grande Gelée, la fanfare s'installe au kiosque, les lampions s'allument, et toute la capitale vient danser le Grand Tremblement autour de la fontaine. Bientôt, des feux dans le ciel.", 10.0)


var _verif_cour_t: float = 0.0


func dire_court(msg: String) -> void:
	planete.dire(msg, 6.0)


## Les places de la cour : dans la salle du trône si le palais est ouvert ; sinon, devant la grille.
func _cour_places() -> void:
	if not ville.spots.has("cour_1"):
		return
	if _cour_dedans.is_empty():
		for k in range(1, 6):
			_cour_dedans["cour_%d" % k] = (ville.spots["cour_%d" % k] as Dictionary).duplicate()
	var perron: Dictionary = ville.spots.get("palais_perron", {})
	for k2 in range(1, 6):
		var nom: String = "cour_%d" % k2
		if palais_ouvert or perron.is_empty():
			ville.spots[nom] = _cour_dedans[nom]
		else:
			var p: Vector3 = ville.grille + Vector3(-8.5 + k2 * 2.2, 0, 4.5)
			ville.spots[nom] = {"pos": Vector3(p.x, ville.centre.y, p.z), "face": Vector3(0, 0, -1), "pose": "debout", "node": str(perron.get("node", "grille"))}


func _interactions_cour(d: Node) -> void:
	if ville == null or ville.cour_v263 == null:
		return
	var cr: Node3D = ville.cour_v263
	var me = self
	if ville.palais_v258 != null:
		var pal: Node3D = ville.palais_v258
		d._interactions.append({"id": "blobs_audience", "pos": pal.p0 + Vector3(0, 0.9, -0.6), "radius": 2.4,
			"text": "E : demander audience au roi", "vr": "Gâchette : demander audience au roi",
			"call": func(): me.audience(), "when": func(): return me.planete.lieu == "ysmara" and me.palais_ouvert and me.plateau != "porte" and not me._occupe})
	var vers: Vector3 = Vector3(ville.centre.x - cr.kiosque.x, 0, ville.centre.z - cr.kiosque.z).normalized()
	d._interactions.append({"id": "blobs_danse", "pos": cr.kiosque + vers * 5.0 + Vector3.UP, "radius": 3.6,
		"text": "E : danser le Grand Tremblement", "vr": "Gâchette : danser le Grand Tremblement",
		"call": func(): me.danser(), "when": func(): return me.planete.lieu == "ysmara" and cr.fete_active(me.hour())})
	d._interactions.append({"id": "blobs_records", "pos": cr.tableau + Vector3.UP, "radius": 1.8,
		"text": "E : lire le tableau des records", "vr": "Gâchette : lire le tableau des records",
		"call": func(): me.tableau_records(), "when": func(): return me.planete.lieu == "ysmara"})


## L'audience du roi (de 15 h à 17 h, la cour assemblée) : la première fois, l'Ordre de la Goutte.
func audience() -> void:
	if _occupe:
		return
	var h: float = hour()
	if h < 15.0 or h >= 17.0:
		planete.dire("Le roi ne reçoit qu'à l'heure des audiences, de 15 h à 17 h, quand la cour est là. Sur son trône, il fait semblant de ne pas t'avoir vu. Il est très bon à ce jeu-là.", 8.0)
		return
	_occupe = true
	audiences += 1
	var pal: Node3D = ville.palais_v258
	if main != null and main.has_method("sfx"):
		main.sfx("arene_gong", pal.trone + Vector3(0, 2.0, 0), -6.0)
	planete.dire("Le Grand Chambellan Gélon frappe trois coups de sa canne sur le marbre : « Sa Majesté Gloup XIV reçoit le visiteur d'en bas ! » La cour s'écarte. Tout le monde se tait. Le lustre aussi.", 6.0)
	await _attendre(6.0)
	if audiences == 1:
		planete.dire("Le roi te regarde longtemps, les yeux mi-clos. Puis il dit : « Gloup. » Gélon traduit : « Sa Majesté vous remercie. Pour tout ce que vous avez fait sur son île, et pour tout ce que vous ne lui avez pas dit, surtout. »", 8.0)
		await _attendre(8.0)
		var inv: Node = main.get("inventory_v28") if main != null else null
		if inv != null:
			inv.add("medaille_goutte", 1)
		if main != null and main.has_method("jingle"):
			main.jingle("victoire")
		if main != null and main.has_method("sfx"):
			main.sfx("foule_acclame", pal.trone + Vector3(0, 1.0, 6.0), -8.0)
		planete.dire("« En conséquence, Sa Majesté vous fait Chevalier de l'Ordre de la Goutte. » Gélon t'accroche une petite goutte d'or au revers. La cour applaudit. Enfin, elle tremble. C'est pareil.", 9.0)
		if pot == "page":
			await _attendre(9.0)
	elif pot != "page":
		planete.dire(ROI_DIT[(audiences - 2) % ROI_DIT.size()], 9.0)
	if pot == "page":
		await _page_au_roi()
	_occupe = false


func _attendre(s: float) -> void:
	if is_inside_tree():
		await get_tree().create_timer(s).timeout


## Danser le Grand Tremblement, à la fête.
func danser() -> void:
	if main != null and main.has_method("sfx"):
		main.sfx("foule_acclame", ville.cour_v263.kiosque + Vector3(0, 1.0, 0), -10.0)
	planete.dire("Tu ondules, tu te balances, tu trembles en mesure avec toute la capitale. Guimauve passe en sautillant : « Pas mal, pour quelqu'un qui a des pieds ! » La fanfare accélère. Toi aussi.", 8.0)


## Le tableau des records du Jardin des Jeux.
func tableau_records() -> void:
	var cr: Node3D = ville.cour_v263
	if float(cr.record) > 0.0:
		planete.dire("Le tableau des records du Jardin des Jeux. À la craie : « Course de rebonds. Guimauve : 14,2 s (il a dansé entre les colonnes). » Et dessous, ton nom, avec %d,%d s. Berlingot l'a souligné deux fois." % CourV263.dixiemes(float(cr.record)), 9.0)
	else:
		planete.dire("Le tableau des records du Jardin des Jeux. À la craie : « Course de rebonds : de la première colonne au podium, sans toucher le bassin. Record : Guimauve, 14,2 s (il a dansé entre les colonnes). » Il reste de la place dessous.", 9.0)


## La musique (planete.musique la demande) : la fête, près de la place ; la relève, près du détachement (les
## tambours, rien d'autre).
func musique(prevue: String) -> String:
	if ville == null or ville.cour_v263 == null or ville.cour_v263.chemin.is_empty() or main == null:
		return prevue
	var j: Vector3 = main._player_pos_v27()
	var cr: Node3D = ville.cour_v263
	var h: float = hour()
	if cr.fete_active(h) and Vector2(j.x - ville.centre.x, j.z - ville.centre.z).length() < 85.0 and absf(j.y - ville.centre.y) < 40.0:
		return "fete_lanternes"
	if cr.releve_en_cours() and not cr._defile.is_empty() and j.distance_to((cr._defile[0][0] as Node3D).global_position) < 45.0:
		return ""
	return prevue


# =================================================================== V264 : le royaume qui rayonne

const PortV264 = preload("res://scripts/planete_v222/port_v264.gd")
const AmbV264 = preload("res://scripts/pnj/blobs_port_v264.gd")
## Les rayons des villes d'en bas (là où la bulle s'arrête, au bord, avant de se poser).
const RAYONS_VILLES := {"mycelia": 74.0, "pogo": 103.0, "grouillebourg": 96.0, "vertige": 100.0}
const TOILE_PORT_DIT := "La Grande Toile, à droite de la porte : Gloup VIII est peint ; les six suivants sont encore au fusain. Dans le quinzième cadre, Fondant a commencé un portrait au fusain : quelqu'un qui a des pieds, debout dans une bulle volante. En haut à gauche, le petit œil a l'air content."
const DEPART_DIT := {
	"pogo": "La bulle se détache du quai avec un « plop » de gelée. Haute-Gelée s'éloigne, tourne lentement autour de toi… Au nord, sur la banquise, Pogo-les-Glaces et son Petit Soleil.",
	"mycelia": "La bulle se détache du quai avec un « plop » de gelée. Haute-Gelée s'éloigne… À l'ouest, la jungle lumineuse : Mycélia, et l'Arbre-Mère.",
	"lunegarde": "La bulle se détache du quai avec un « plop » de gelée. Au sud-ouest, une autre île flotte, plus bas : Lunegarde, la cité des hommes-loups, ses remparts et ses néons.",
	"grouillebourg": "La bulle se détache du quai avec un « plop » de gelée. Haute-Gelée s'éloigne… Au sud-est, dans le désert, une fumée de soupe : Grouillebourg.",
	"vertige": "La bulle se détache du quai avec un « plop » de gelée. Elle fait le tour de l'île par le large… À l'est, au bord du Grand Gouffre, le Fanal de Vertige.",
	"tour": "Le Grand Tour : la bulle quitte le quai, file au large, et fait le tour de l'île. Les cascades, les trois quartiers, les îlots, et tout en bas, Ysmara.",
}
const ARRIVEE_DIT := "La bulle descend au bord de %s et se pose dans un « plop » de gelée. Tu descends par l'échelle de corde, à côté de l'œil de pierre. Pour remonter : l'œil, ou le cercle du cratère."
const ARRIVEE_LUNEGARDE_DIT := "La bulle se pose au bord de Lunegarde, à côté de la gare de l'Ascenseur. Deux loups de la Garde la regardent passer, les oreilles droites. Tu descends par l'échelle de corde. Pour redescendre : l'Ascenseur."
const ARRIVEE_TOUR_DIT := "La bulle revient se poser au quai, toute tremblante. Pistache t'attend au bout de la passerelle avec un tampon : « Vous êtes monté ! » Elle te tamponne la main. C'est gratuit. Le tampon, non : il est à vendre."
const PLAQUES_DIT := {
	"givres": "Sur la plaque : « Ambassade des Givrés de Pogo-les-Glaces. Ici, on sourit : c'est le chauffage. »",
	"nyctals": "Sur la plaque : « Ambassade des Nyctals de Mycélia. Ouverte la nuit. Le jour aussi, mais on dort. »",
	"trognes": "Sur la plaque : « Ambassade de Grouillebourg. Soupe à toute heure. Ne pas toucher au chaudron (il mord). »",
	"eclats": "Sur la plaque : « Ambassade de Vertige et de la Guilde des Sondeurs. Corde de secours devant la porte. Ne pas en avoir besoin. »",
}


func _tick_port(delta: float, joueur: Vector3) -> void:
	var pt: Node3D = ville.port_v264 if ville != null else null
	if pt == null:
		return
	if pt.blobs == null:
		pt.blobs = self
	if not _port_applique and ville.construite:
		pt.load_data(_port_data)
		pt.appliquer(port_ouvert)
		_port_applique = true
	if port_ouvert and not _amb_nes and ville.construite:
		_amb_nes = true
		for f in AmbV264.all_profiles():
			if not by_id.has(str(f["id"])):
				_a_naitre.append(f)
	if by_id.has("nougat") and _agendas_ok != int(port_ouvert):
		_agendas_ok = int(port_ouvert)
		_agendas_port(port_ouvert)
	pt.tick(delta, joueur)


## Les journées de l'Amiral Nougat et de Pistache, port ouvert (le port) ou fermé (celles d'avant).
func _agendas_port(ouvert: bool) -> void:
	for id in AmbV264.AGENDAS_PORT:
		var n: Node = by_id.get(id, null)
		if n == null:
			continue
		if not _agendas_avant.has(id):
			_agendas_avant[id] = (n.profile["agenda"] as Array).duplicate(true)
		n.profile["agenda"] = (AmbV264.AGENDAS_PORT[id] as Array).duplicate(true) if ouvert else (_agendas_avant[id] as Array).duplicate(true)


## Le port refermé (une autre partie) : les ambassadeurs repartent.
func _amb_retirer() -> void:
	for id in AmbV264.IDS:
		var n: Node = by_id.get(id, null)
		if n == null:
			continue
		habitants.erase(n)
		by_id.erase(id)
		if main != null and main.get("npcs_v31") != null:
			(main.npcs_v31 as Array).erase(n)
		n.queue_free()
	var reste: Array = []
	for f in _a_naitre:
		if not AmbV264.IDS.has(str(f.get("id", ""))):
			reste.append(f)
	_a_naitre = reste
	_amb_nes = false


func _interactions_port(d: Node) -> void:
	if ville == null or ville.port_v264 == null:
		return
	var pt: Node3D = ville.port_v264
	var me = self
	# le pot sans étiquette, à l'étal de Chantilly (la Halle), de 7 h à 17 h, quand on connaît le Dessous
	var etal: Dictionary = ville.spots.get("marche_etal_3", {})
	if not etal.is_empty():
		d._interactions.append({"id": "blobs_pot", "pos": (etal["pos"] as Vector3) + (etal["face"] as Vector3) * 1.1 + Vector3.UP * 0.8, "radius": 2.0,
			"text": "E : demander à Chantilly le pot sans étiquette", "vr": "Gâchette : demander à Chantilly le pot sans étiquette",
			"call": func(): me.prendre_pot(), "when": func(): return me.planete.lieu == "ysmara" and me.passage and me.pot == "" and me.hour() >= 7.0 and me.hour() < 17.0})
	for p in pt.postes:
		var id: String = p["id"]
		var t: String = "E : monter dans la bulle du Grand Tour" if id == "tour" else "E : monter dans la bulle pour %s" % str(PortV264.VILLES[id])
		var tv: String = "Gâchette : monter dans la bulle du Grand Tour" if id == "tour" else "Gâchette : monter dans la bulle pour %s" % str(PortV264.VILLES[id])
		d._interactions.append({"id": "blobs_bulle_" + id, "pos": (p["quai"] as Vector3) + Vector3.UP * 0.6, "radius": 1.6,
			"text": t, "vr": tv,
			"call": func(): me.partir_bulle(id), "when": func(): return me.planete.lieu == "ysmara" and me.port_ouvert and not me.en_bulle() and not me._occupe})
	d._interactions.append({"id": "blobs_port_tableau", "pos": pt.tableau + Vector3.UP, "radius": 2.0,
		"text": "E : lire le tableau des départs", "vr": "Gâchette : lire le tableau des départs",
		"call": func(): me.tableau_departs(), "when": func(): return me.planete.lieu == "ysmara" and not me.en_bulle()})
	d._interactions.append({"id": "blobs_capitainerie", "pos": pt.capitainerie + Vector3.UP, "radius": 1.8,
		"text": "E : lire le registre de la capitainerie", "vr": "Gâchette : lire le registre de la capitainerie",
		"call": func(): me.registre(), "when": func(): return me.planete.lieu == "ysmara" and not me.en_bulle()})
	d._interactions.append({"id": "blobs_ronces", "pos": pt.M(0, 1.0, PortV264.QUAI_Z - 1.0), "radius": 3.0,
		"text": "E : regarder les ronces de nuage", "vr": "Gâchette : regarder les ronces de nuage",
		"call": func(): me.planete.dire("Les ronces de nuage piquent comme du sucre gelé. Dessous, on devine les passerelles, les mâts d'amarrage… et une bulle dégonflée. Le Port des Nuages dort depuis Gloup XII.", 8.0),
		"when": func(): return me.planete.lieu == "ysmara" and not me.port_ouvert})
	for k in pt.ambassades:
		var aid: String = str(k)
		d._interactions.append({"id": "blobs_ambassade_" + aid, "pos": (pt.ambassades[aid]["plaque"] as Vector3) + Vector3.UP * 0.9, "radius": 1.4,
			"text": "E : lire la plaque de l'ambassade", "vr": "Gâchette : lire la plaque de l'ambassade",
			"call": func(): me.plaque_ambassade(aid), "when": func(): return me.planete.lieu == "ysmara"})


## Chantilly confie le pot sans étiquette (on connaît le chemin du Dessous).
func prendre_pot() -> void:
	if pot != "" or not passage:
		return
	pot = "porte"
	var inv: Node = main.get("inventory_v28") if main != null else null
	if inv != null:
		inv.add("pot_sans_etiquette", 1)
	if main != null and main.has_method("sfx"):
		main.sfx("clochette", main._player_pos_v27(), -4.0)
	planete.dire("Chantilly regarde à droite, à gauche, puis sort de sous son comptoir un pot de gelée sans étiquette, fermé d'un ruban : « Mon client des premiers du mois n'est pas venu. Il paie en perles, des perles qui ont un petit œil. Vous connaissez le chemin sous le palais, vous. Portez-le-lui. Je ne veux pas savoir. Enfin si. Racontez-moi après. »", 11.0)


## L'Aïeul Agaragar reçoit le pot ; il dit les perles, la loge de l'Opéra, et donne la page arrachée.
func donner_pot() -> void:
	if pot != "porte":
		return
	pot = "page"
	var inv: Node = main.get("inventory_v28") if main != null else null
	if inv != null:
		inv.remove("pot_sans_etiquette", 1)
	if main != null and main.has_method("sfx"):
		main.sfx("murmures", main._player_pos_v27(), -4.0)
	planete.dire("L'Aïeul Agaragar soulève le pot, et son grand œil se plisse : « Notre gelée du mois. Chantilly ne sait pas pour qui elle est ; elle le devine, et elle a raison. Nous mangeons peu : un pot par mois, depuis trois cents ans. Les perles qui ont un petit œil, ce sont les nôtres : quand nous regardons trop longtemps, nos yeux pleurent des perles. Nous regardons beaucoup. »", 13.0)
	await _attendre(12.0)
	if inv != null:
		inv.add("page_arrachee", 1)
	planete.dire("« Et la loge vide de l'Opéra, au deuxième rang ? Un vieux tube d'écoute descend jusqu'ici : nous écoutons Dame Praline. Les rideaux bougent quand nous applaudissons. » Puis il te tend une page jaunie, pliée en quatre : « C'est moi qui l'ai arrachée. Gloup XII nous avait demandé conseil. Porte-la au roi, à l'heure des audiences. Il est temps que les bulles revolent. »", 13.0)


## À l'audience, la page arrachée : le roi rouvre le Port des Nuages.
func _page_au_roi() -> void:
	planete.dire("Tu tends la page jaunie. Gélon la lit à voix haute : « Dernière traversée, sous Gloup XII. Les Anciens demandent le calme : chaque bulle qui descend, il faut la regarder, et ils sont fatigués. Le Port des Nuages restera fermé jusqu'à ce que quelqu'un d'en bas monte de lui-même. » Gélon se tait. Le roi te regarde. Quelqu'un d'en bas est monté.", 12.0)
	await _attendre(12.0)
	ouvrir_port()
	planete.dire("« Gloup ! » Pour une fois, Gélon n'a pas besoin de traduire. Sa Majesté rouvre le Port des Nuages : les ronces de nuage s'en vont, les bulles volantes reviennent à quai, et les quatre peuples d'en bas sont invités à envoyer leurs ambassadeurs. Le port est au bord ouest de l'île, au bout de l'allée des Ambassades.", 12.0)


func ouvrir_port() -> void:
	if port_ouvert:
		return
	port_ouvert = true
	pot = "fait"
	var inv: Node = main.get("inventory_v28") if main != null else null
	if inv != null:
		inv.remove("page_arrachee", 1)
	if main != null and main.has_method("jingle"):
		main.jingle("victoire")
	if main != null and main.has_method("sfx") and ville != null and ville.palais_v258 != null:
		main.sfx("foule_acclame", ville.palais_v258.trone + Vector3(0, 1.0, 6.0), -6.0)
	if ville != null and ville.port_v264 != null and _port_applique:
		ville.port_v264.appliquer(true)


func _vols_faits() -> int:
	var vd: Dictionary = ville.port_v264.vols if ville != null and ville.port_v264 != null and _port_applique else _port_data.get("vols", {})
	var n: int = 0
	for k in vd:
		n += int(vd[k])
	return n


func en_bulle() -> bool:
	return ville != null and ville.port_v264 != null and ville.port_v264.en_vol()


## Où la bulle « id » s'arrête : au-dessus du bord de la ville (Vector3.INF : la ville n'est pas là).
func _but_bulle(id: String) -> Vector3:
	if id == "tour":
		return Vector3.ZERO
	if id == "lunegarde":
		var lg: Variant = planete.get("lunegarde")
		if lg == null or (lg as Node).get("ville") == null:
			return Vector3.INF
		var c: Vector3 = (lg as Node).ville.centre
		return PortV264.survol(c, 118.0, ville.centre, c.y - 25.0)
	for y in YEUX:
		if str(y[0]) == id:
			var chef: Variant = planete.get(str(y[1]))
			if chef == null or (chef as Node).get("ville") == null:
				return Vector3.INF
			var c2: Vector3 = (chef as Node).ville.centre
			return PortV264.survol(c2, float(RAYONS_VILLES.get(id, 100.0)), ville.centre, _sol.hauteur(c2.x, c2.z) if _sol != null else c2.y)
	return Vector3.INF


## On monte dans la bulle « id » (au bout de sa passerelle).
func partir_bulle(id: String) -> void:
	if _occupe or not port_ouvert or en_bulle() or ville == null or ville.port_v264 == null:
		return
	var but: Vector3 = _but_bulle(id)
	if but == Vector3.INF:
		planete.dire("Le capitaine de la bulle secoue la tête : la route n'est pas encore tracée. Reviens plus tard.", 5.0)
		return
	var inv: Node = main.get("inventory_v28") if main != null else null
	if inv != null and bool(inv.get("opened")):
		inv.close()
	if not ville.port_v264.partir(id, but, main):
		return
	sur_ile = false
	_sur = Vector3.INF
	_atterrit = false
	if main != null and main.has_method("sfx"):
		main.sfx("cloche_bateau", main._player_pos_v27(), -2.0)
		main.sfx("bulles", main._player_pos_v27(), 0.0)
	planete.dire(str(DEPART_DIT.get(id, "")), 9.0)


## planete.ride_tick : un pas du voyage ; à l'arrivée, on se pose.
func bulle_tick(delta: float) -> void:
	var pt: Node3D = ville.port_v264
	if pt.vol_tick(delta, main) and not _atterrit:
		_atterrit = true
		_atterrir()


func _atterrir() -> void:
	var pt: Node3D = ville.port_v264
	var id: String = str(pt.vol.get("id", ""))
	var d: Node = main.get("donjon_v35") if main != null else null
	var fondu: bool = d != null and d.has_method("_fade_to") and is_inside_tree()
	if fondu:
		await d._fade_to(1.0, 0.5)
	pt.finir(main)
	var ou: Vector3
	var face := Vector3(0, 0, -1)
	var dit: String
	if id == "tour":
		ou = (pt.poste(id)["quai"] as Vector3) - pt.f * 1.2
		face = -pt.f
		sur_ile = true
		_sur = ou
		dit = ARRIVEE_TOUR_DIT
	elif id == "lunegarde":
		var lg: Node = planete.get("lunegarde")
		ou = (lg.ville.objets["gare"] as Vector3) + Vector3(0, 0.1, -3.0)
		lg.set("_sur", ou)
		dit = ARRIVEE_LUNEGARDE_DIT
	else:
		var p: Vector3 = yeux_pos.get(id, Vector3.ZERO)
		var c: Vector3 = p
		for y in YEUX:
			if str(y[0]) == id:
				var chef: Variant = planete.get(str(y[1]))
				if chef != null:
					c = (chef as Node).ville.centre
		var dehors := Vector3(p.x - c.x, 0, p.z - c.z)
		dehors = dehors.normalized() if dehors.length() > 0.01 else Vector3(0, 0, 1)
		ou = p + dehors * 1.4
		ou.y = _sol.hauteur(ou.x, ou.z) + 0.2
		face = -dehors
		dit = ARRIVEE_DIT % str(PortV264.VILLES.get(id, ""))
	main.place_player_v35(ou, face)
	if main.has_method("sfx"):
		main.sfx("atterrissage", ou, -8.0)
	if fondu:
		await d._fade_to(0.0, 0.6)
	_atterrit = false
	planete.dire(dit, 9.0)


## Envoyé ailleurs pendant un voyage (une téléportation, un réveil, un chargement) : la bulle rentre seule.
func bulle_lacher() -> void:
	if ville != null and ville.port_v264 != null:
		ville.port_v264.finir(main)
	_atterrit = false


func tableau_departs() -> void:
	if port_ouvert:
		planete.dire("Le tableau des départs : « Pogo-les-Glaces, Mycélia, Lunegarde, Grouillebourg, Vertige : une bulle à chaque passerelle, départ quand vous montez. Le Grand Tour : le tour de l'île, retour au quai. » En bas, à la craie : « Les bulles sont offertes par Sa Majesté. Ne pas taquiner l'hélice. »", 10.0)
	else:
		planete.dire("Le tableau des départs est couvert de givre de nuage. On lit encore, en lettres d'or écaillées : « Pogo-les-Glaces, Mycélia, Grouillebourg, Vertige… » Et, cloué dessous : « Port fermé par ordre de Sa Majesté Gloup XII. Il avait ses raisons. »", 10.0)


func registre() -> void:
	if port_ouvert:
		planete.dire("Le registre de la capitainerie. De la main de l'Amiral Nougat : « Réouverture du port, par ordre de Sa Majesté Gloup XIV. Premières bulles : les ambassadeurs. » Et dessous : « Le visiteur d'en bas, voyages : %d. »" % _vols_faits(), 9.0)
	else:
		planete.dire("Le registre de la capitainerie, ouvert à la dernière page : « Dernière traversée, sous Gloup XII. » La suite a été arrachée. Une seule page.", 8.0)


func plaque_ambassade(id: String) -> void:
	if port_ouvert:
		planete.dire(str(PLAQUES_DIT.get(id, "")), 8.0)
	else:
		planete.dire("Une plaque neuve, encore sous un voile. On devine : « Ambassade des… ». La porte est fermée. On attend quelqu'un.", 7.0)


func regler_nuit(n: float) -> void:
	if ville != null:
		ville.regler_nuit(n)


func trouvailles() -> Dictionary:
	return {"haute_gelee": 1 if visite else 0, "plateau_pris": 1 if plateau != "" else 0, "plateau_roi": 1 if plateau == "livre" else 0,
		"palais_blobs": 1 if palais_ouvert else 0, "passage_anciens": 1 if passage else 0, "salle_anciens": 1 if salle_vue else 0,
		"oeil_mycelia": 1 if bool(yeux.get("mycelia", false)) else 0, "oeil_pogo": 1 if bool(yeux.get("pogo", false)) else 0,
		"oeil_grouillebourg": 1 if bool(yeux.get("grouillebourg", false)) else 0, "oeil_vertige": 1 if bool(yeux.get("vertige", false)) else 0,
		"yeux_anciens": 1 if nb_yeux() >= 4 else 0, "cercle_cratere": 1 if cercle_ouvert else 0, "secret_blobs": 1 if secret else 0,
		"audience_roi": 1 if audiences > 0 else 0, "course_rebonds": 1 if _courses_finies() > 0 else 0,
		"pot_anciens": 1 if pot in ["page", "fait"] else 0, "port_nuages": 1 if port_ouvert else 0, "bulle_volante": 1 if _vols_faits() > 0 else 0}


func _courses_finies() -> int:
	if ville != null and ville.cour_v263 != null and _cour_appliquee:
		return int(ville.cour_v263.courses_finies)
	return int(_cour_data.get("courses", 0))


func serialize() -> Dictionary:
	return {"visite": visite, "vue": vue, "montees": montees, "plateau": plateau, "palais": palais_ouvert, "passage": passage,
		"salle": salle_vue, "chapeaux": chapeaux_souleves, "yeux": yeux.duplicate(), "cercle": cercle_ouvert, "secret": secret,
		"agaragar_compte": _agaragar_compte, "audiences": audiences,
		"cour": ville.cour_v263.serialize() if ville != null and ville.cour_v263 != null and _cour_appliquee else _cour_data,
		"port": port_ouvert, "pot": pot, "port_data": ville.port_v264.serialize() if ville != null and ville.port_v264 != null and _port_applique else _port_data}


func load_data(d: Dictionary) -> void:
	visite = bool(d.get("visite", false))
	vue = bool(d.get("vue", false))
	montees = int(d.get("montees", 0))
	plateau = str(d.get("plateau", ""))
	if not plateau in ["", "porte", "livre"]:
		plateau = ""
	palais_ouvert = bool(d.get("palais", false))
	passage = bool(d.get("passage", false))
	salle_vue = bool(d.get("salle", false))
	chapeaux_souleves = int(d.get("chapeaux", 0))
	# V259 : les yeux, le cercle (une partie d'avant la V259 où l'on est déjà monté le garde ouvert), le secret
	yeux = {}
	var yd: Variant = d.get("yeux", {})
	if yd is Dictionary:
		for k in yd:
			yeux[str(k)] = bool(yd[k])
	cercle_ouvert = bool(d.get("cercle", visite or nb_yeux() >= 4))
	secret = bool(d.get("secret", false))
	_agaragar_compte = int(d.get("agaragar_compte", 0))
	audiences = int(d.get("audiences", 0))
	var cd: Variant = d.get("cour", {})
	_cour_data = cd if cd is Dictionary else {}
	_cour_appliquee = false
	# (une partie chargée : la relève et la fête s'annoncent de nouveau)
	_releve_sortie = ""
	_releve_dite = ""
	_fete_dite = -1
	# V264 : le port, le pot, les voyages ; port fermé : pas d'ambassadeurs
	if en_bulle():
		bulle_lacher()
	port_ouvert = bool(d.get("port", false))
	pot = str(d.get("pot", ""))
	if not pot in ["", "porte", "page", "fait"]:
		pot = ""
	var pd: Variant = d.get("port_data", {})
	_port_data = pd if pd is Dictionary else {}
	_port_applique = false
	_agendas_ok = -1
	if not port_ouvert:
		_amb_retirer()
	_cercle_ouv = 1.0 if cercle_ouvert else 0.0
	_poser_cercle()
	for k2 in yeux_n:
		if bool(yeux.get(k2, false)):
			(yeux_n[k2] as Node3D).call("ouvrir", true)
		else:
			(yeux_n[k2] as Node3D).call("fermer")
	if ville != null and ville.construite and ville.palais_v258 != null:
		ville.palais_v258.appliquer(palais_ouvert, passage, plateau)
