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

const Ile = preload("res://scripts/planete_v222/ile_blobs.gd")
const Palais = preload("res://scripts/planete_v222/palais_v258.gd")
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


func _bille(st: SurfaceTool, c: Vector3, r: float) -> void:
	preload("res://scripts/planete_v222/decor.gd")._boule(st, c, Vector3.ONE * r * 2.0, 8, Color(1, 1, 1))


## Un habitant naît à chaque appel (planete_v222 l'appelle à chaque image tant qu'il en reste).
func pas() -> void:
	if _a_naitre.is_empty() or ville == null:
		return
	var data: Dictionary = _a_naitre.pop_front()
	var P = load(PNJ)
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
	return "Haute-Gelée, l'île des Blobs"


# =================================================================== le cercle de lumière

func register_interactions(d: Node) -> void:
	if d == null:
		return
	var me = self
	d._interactions.append({"id": "blobs_monter", "pos": cercle + Vector3.UP * 0.6, "radius": 4.2,
		"text": "E : entrer dans le cercle de lumière", "vr": "Gâchette : entrer dans le cercle de lumière",
		"call": func(): me.monter(), "when": func(): return me.planete.lieu == "ysmara" and not me._occupe})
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
			"call": func(): me.planete.dire(MIROIR_DIT[vid], 9.0), "when": func(): return me.planete.lieu == "ysmara"})
	for a in pal.anciens:
		var aid: String = str(a.id)
		d._interactions.append({"id": "blobs_ancien_" + aid, "pos": (a as Node3D).global_position, "radius": 2.2,
			"text": ECOUTER[aid][0], "vr": ECOUTER[aid][1],
			"call": func(): me.ancien(aid), "when": func(): return me.planete.lieu == "ysmara"})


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
	var i: int = int(_ancien_i.get(id, 0))
	planete.dire(str(dit[i % dit.size()]), 11.0)
	_ancien_i[id] = i + 1


# =================================================================== chaque image

## Le joueur a-t-il remarqué l'île dans le ciel ? Est-il là-haut ? Est-il tombé ?
func tick(delta: float, joueur: Vector3) -> void:
	if ville == null:
		return
	_t += delta
	ville.tick(delta)
	if _runes != null:
		_runes.emission_energy_multiplier = 0.9 + sin(_t * 1.6) * 0.25
	# V258 : dans une maison (la pièce est bâtie loin d'ici : « joueur » n'est pas là où il est vraiment), ou
	# dans un donjon d'Ysmara : rien à vérifier (avant : on se faisait « repêcher » hors d'une maison de l'île)
	if planete != null and (planete.dedans() or planete.en_gouffre()):
		return
	if ville.palais_v258 != null:
		ville.palais_v258.tick(delta, joueur)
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
		var q := Vector2(joueur.x - ville.centre.x, joueur.z - ville.centre.z)
		if absf(joueur.y - ville.centre.y) < 1.6 and q.length() < Ile.bord(atan2(q.y, q.x)) - 6.0:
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
		planete.dire("Lève les yeux : au-dessus du cratère, une île flotte dans le ciel, des cascades tombent de ses bords et se perdent en nuages. Personne, sur Ysmara, ne sait comment on y monte.", 9.0)


func regler_nuit(n: float) -> void:
	if ville != null:
		ville.regler_nuit(n)


func trouvailles() -> Dictionary:
	return {"haute_gelee": 1 if visite else 0, "plateau_pris": 1 if plateau != "" else 0, "plateau_roi": 1 if plateau == "livre" else 0,
		"palais_blobs": 1 if palais_ouvert else 0, "passage_anciens": 1 if passage else 0, "salle_anciens": 1 if salle_vue else 0}


func serialize() -> Dictionary:
	return {"visite": visite, "vue": vue, "montees": montees, "plateau": plateau, "palais": palais_ouvert, "passage": passage,
		"salle": salle_vue, "chapeaux": chapeaux_souleves}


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
	if ville != null and ville.construite and ville.palais_v258 != null:
		ville.palais_v258.appliquer(palais_ouvert, passage, plateau)
