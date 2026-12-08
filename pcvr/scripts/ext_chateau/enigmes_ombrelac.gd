extends Node3D
## Extension « Le Château d'Ombrelac » (v23) : les Sept Énigmes de l'Étoile, qui se résolvent avec les sorts
## du jeu (les sept sorts d'Arcanelle, sorts_v67.gd ; la Flamme et la Lueur de lune des sceaux, pouvoirs_v63.gd).
##  - Dans la Salle des Cercles, au pied de la Tour des Sortilèges, l'étoile à sept branches du grand cercle :
##    au bout de chaque branche, une rune. On marche dessus, E : elle dit son énigme (en vers). Chaque énigme
##    mène à un endroit du château, et ne se résout qu'avec un sort. Résolue : la branche s'allume (le signe du
##    sort et une flamme de sa couleur) ; les sept : toute l'étoile brille d'or.
##  - Les sept énigmes :
##     1. Lumière (ou Lueur de lune) : la table ronde de la Salle du Conseil (Grosse Tour). Sous une clarté
##        magique, des lettres d'or apparaissent dans l'étoile de la table ;
##     2. Boule de feu (ou Flamme) : les quatre vasques de la Cour des Épreuves (la cour, au pied de la Tour des
##        Sortilèges), à allumer dans l'ordre du soleil : le levant, midi, le couchant, la nuit ;
##     3. Gel : la fontaine à la gargouille : un rideau d'eau tombe devant une niche. Gelée, la gargouille se
##        tait quarante secondes : le temps de prendre ce qu'il y a dans la niche ;
##     4. Lévitation : la colonne de la chouette, haute de cinq mètres ; en haut, le nid de la chouette de pierre ;
##     5. Télékinésie : la grande volière vide : un rubis sur le perchoir, trop loin derrière les barreaux ;
##     6. Soin : la rose de lune fanée de Firmin Buis, dans la première serre ;
##     7. Foudre : la sphère d'orage, sur le balcon du Cabinet des Sortilèges.
##  - La quête « Les Sept Énigmes de l'Étoile », chez Dame Sortelame (on peut aussi tout résoudre sans elle) :
##    elle explique, elle donne un indice par énigme (où, quel sort, qui l'enseigne), et la récompense à la fin.
##  - Un sort qu'on ne connaît pas encore : en examinant l'endroit (E), on apprend quel maître d'Arcanelle
##    l'enseigne.
## Rien n'est changé dans les sorts : les énigmes s'inscrivent comme les cibles d'Arcanelle (register).
## L'état : ombrelac.state["enigmes"]. Repère : celui du château (ce nœud est un enfant du château).

const Kit = preload("res://scripts/ext_chateau/archi_ombrelac.gd")
const Chateau = preload("res://scripts/ext_chateau/chateau_ombrelac.gd")
const GrosseTour = preload("res://scripts/ext_chateau/grosse_tour_ombrelac.gd")
const Societe = preload("res://scripts/pnj/societe_v65.gd")
const FLAMME_SH := "res://shaders/ext_chateau/ombrelac_flamme.gdshader"

const QUI := "sortelame_om"
const TITRE := "Les Sept Énigmes de l'Étoile"
const RECOMPENSE := [["piece_or", 7], ["potion_mana", 2]]
const ORDRE := ["lumiere", "feu", "gel", "levitation", "telekinesie", "soin", "foudre"]
const COULEURS := {"lumiere": Color(1.0, 0.86, 0.45), "feu": Color(1.0, 0.45, 0.12), "gel": Color(0.55, 0.85, 1.0),
	"levitation": Color(0.78, 1.0, 0.92), "telekinesie": Color(0.76, 0.55, 1.0), "soin": Color(0.5, 1.0, 0.55),
	"foudre": Color(0.7, 0.78, 1.0)}
const NOMS := {"lumiere": "Lumière", "feu": "Boule de feu", "gel": "Gel", "levitation": "Lévitation",
	"telekinesie": "Télékinésie", "soin": "Soin", "foudre": "Foudre"}

## Les énigmes, gravées au bout des branches de l'étoile
const ENIGMES := {
	"lumiere": "« Autour d'une table, les maîtres parlent en rond ; au cœur de leur étoile dort une leçon. Aucune chandelle ne la réveillera : il lui faut une clarté qui vient de toi. »",
	"feu": "« Au pied de ma tour, quatre coupes ont froid. Réveille-les comme le soleil fait sa ronde : d'abord où il se lève, puis où il est le plus haut, puis où il se couche… et la nuit garde la dernière braise. Ce n'est pas avec un briquet qu'on réveille une coupe d'Ombrelac. »",
	"gel": "« Une gargouille pleure sans jamais s'arrêter ; derrière ses larmes, mon secret est caché. Les mains n'y peuvent rien : l'eau les repousse. Arrête ses larmes, mais sans les sécher. »",
	"levitation": "« Sur sa colonne, la chouette de pierre couve un trésor que seuls les oiseaux ont vu. Ni échelle, ni corde, ni aile : monte comme une plume. »",
	"telekinesie": "« Dans la grande volière, plus un oiseau ne chante ; il ne reste qu'un œil rouge sur le perchoir. Les barreaux sont trop serrés pour ta main. Alors, ne tends pas la main : appelle-le. »",
	"soin": "« Dans la maison de verre, une rose de lune se meurt. Ni l'eau, ni le soleil, ni la chanson du jardinier n'y peuvent plus rien : seulement ce qui guérit les cœurs. »",
	"foudre": "« Tout en haut de ma tour, une sphère de verre attend l'orage. L'orage ne vient jamais. Sois l'orage. »",
}
## Les indices de Dame Sortelame (où, quel sort)
const INDICES := {
	"lumiere": "La table ronde de la Salle du Conseil, au pied de la Grosse Tour. Approchez-vous de son étoile d'or avec le sort de Lumière — ou la Lueur de lune, si un sceau vous l'a donnée.",
	"feu": "Les quatre vasques de la cour, au pied de ma tour. Une Boule de feu dans chacune, ou la Flamme des sceaux : le levant à l'est, midi au sud, le couchant à l'ouest, la nuit au nord. Regardez les signes sur leurs socles.",
	"gel": "La fontaine à la gargouille, dans la cour. Gelez son eau avec le sort de Gel, et dépêchez-vous : la glace ne tient pas longtemps.",
	"levitation": "La colonne de la chouette, dans la cour. Cinq mètres. La Lévitation vous y monte ; posez-vous dessus pendant que vous planez.",
	"telekinesie": "La volière, dans la cour. Le rubis du perchoir : visez-le avec la Télékinésie, il viendra tout seul.",
	"soin": "La rose de lune de Firmin, dans la première serre. Le sort de Soin, tout près d'elle.",
	"foudre": "La sphère d'orage, sur le balcon de mon Cabinet, en haut de la tour. Frappez-la avec la Foudre.",
}
## Ce qu'on voit quand l'énigme est résolue
const RESOLUES := {
	"lumiere": "Sous la clarté, des lettres d'or montent du bois, dans l'étoile de la table : « QUI CHERCHE LA LUMIÈRE LA PORTE DÉJÀ EN SOI. » Elles brillent un instant, puis se couchent dans le bois.",
	"feu": "Les quatre vasques flambent ensemble, du levant à la nuit, et leurs flammes se penchent toutes vers la Tour des Sortilèges.",
	"gel": "Dans la niche, derrière l'eau gelée : une petite plaque d'argent, froide comme la glace. Elle porte un flocon gravé.",
	"levitation": "Dans le nid de la chouette de pierre : une plume d'or, qui ne pèse rien. Elle s'envole de ta main et file vers la Tour des Sortilèges.",
	"telekinesie": "Le rubis traverse les barreaux et vient se poser dans ta main. Dans la volière, la chouette de bronze du perchoir tourne la tête vers toi.",
	"soin": "La rose de lune se redresse, ses feuilles reverdissent, et ses fleurs s'ouvrent l'une après l'autre, d'un blanc d'argent. Au cœur de la plus grande, une goutte de lumière.",
	"foudre": "L'éclair frappe la sphère. Elle se remplit d'orage : de petits éclairs bleus s'y tordent, et ne s'éteignent plus.",
}
## Les maîtres d'Arcanelle (pour qui ne connaît pas encore le sort)
const MAITRES := {"lumiere": "Aurélien Lumen", "feu": "Pyra Flammèche", "gel": "Borée Givrelin", "levitation": "Zéphyrine Plume",
	"telekinesie": "Théophraste Filandre", "soin": "Mère Sauge", "foudre": "l'archimage (après le diplôme d'Arcanelle)"}

## Les mesures (repère château)
const COUR := Vector3(-16.0, 0.0, 43.0)            # le milieu de la Cour des Épreuves
const VASQUES_C := Vector3(-15.0, 0.0, 31.0)       # le carré des quatre vasques
const VASQUES_R := 4.0
## les quatre vasques : la direction, le nom, le signe gravé sur le socle
const VASQUES := [[Vector3(1, 0, 0), "le levant", "un soleil à moitié sorti de l'horizon, et ses rayons qui montent"],
	[Vector3(0, 0, 1), "midi", "un soleil tout rond, au plus haut, avec douze rayons"],
	[Vector3(-1, 0, 0), "le couchant", "un soleil qui s'enfonce sous l'horizon, ses rayons qui descendent"],
	[Vector3(0, 0, -1), "la nuit", "un croissant de lune et trois étoiles"]]
const VASQUE_H := 1.0                              # le haut du socle
const VOLIERE := Vector3(-23.0, 0.0, 35.0)       # au sud-ouest des vasques, loin de l'allée qui va à la tour
const VOLIERE_R := 2.0
const PERCHOIR_H := 1.35
const FONTAINE := Vector3(-23.0, 0.0, 51.0)        # la stèle (le dos à l'ouest ; la gargouille regarde l'est)
const FONTAINE_GEL := 40.0                         # s : la glace tient tant
const COLONNE := Vector3(-13.0, 0.0, 55.0)
const COLONNE_H := 5.0
const COLONNE_TOP := 0.95                          # la moitié du chapiteau
const SERRE_ROSE := Vector3(57.5, 0.8, 30.0)       # dans la première serre (son sol est à 0,8)
const CERCLE_R := 2.05                             # les branches de l'étoile (Salle des Cercles)

var main: Node
var ombrelac: Node
var chateau: Node3D
var objets: Node
var vasques: Array = []                 # {dir, feu (Node3D), haut (Vector3)}
var pierres: Array = []                 # les sept branches : {sort, p (repère château), signe (Node3D), flamme (Node3D)}
var etoile_or: Node3D                   # l'étoile d'or (les sept résolues)
var pilier: MeshInstance3D              # la colonne de lumière, quand la septième s'allume
var eau: MeshInstance3D                 # le rideau d'eau de la gargouille
var glace: Node3D                       # la gargouille gelée (le bouchon, l'eau du bassin prise, les glaçons)
var bassin_eau: MeshInstance3D
var plaque_niche: Node3D                # la plaque d'argent de la niche
var plume: Node3D                       # la plume d'or du nid
var rose: Node3D                        # la rose de lune (elle se redresse)
var rose_fleurs: Array = []
var mat_feuille: StandardMaterial3D
var mat_fleur: StandardMaterial3D
var sphere_coeur: MeshInstance3D        # le cœur d'orage de la sphère
var sphere_mat: StandardMaterial3D
var lettres: Label3D                    # les lettres d'or de la table du Conseil
var table_c := Vector3.ZERO             # le milieu de la table du Conseil (repère château)
var sphere_p := Vector3.ZERO            # la sphère d'orage (repère château)
var rubis_uid: String = "omz_rubis_voliere"
var gel_t: float = 0.0                  # s : la gargouille est gelée encore tant
var suite: Array = []                   # les vasques allumées, dans l'ordre (l'énigme en cours)
var _inscrit: bool = false
var _t: float = 0.0
var _lettres_t: float = -1.0
var _pilier_t: float = -1.0
var _rose_t: float = -1.0
var _clock: float = 0.0
var _endormi: Timer
var _rng := RandomNumberGenerator.new()


# =================================================================== construire

func build(the_main: Node, the_ombrelac: Node, the_chateau: Node3D, the_objets: Node) -> void:
	main = the_main
	ombrelac = the_ombrelac
	chateau = the_chateau
	objets = the_objets
	name = "Ombrelac_enigmes"
	_rng.seed = 2323
	var k := Kit.new()
	_vasques(k)
	_voliere(k)
	_fontaine(k)
	_colonne(k)
	_serre(k)
	_sphere(k)
	_table()
	_etoile(k)
	var mi: MeshInstance3D = k.commit("Ombrelac_enigmes")
	mi.visibility_range_end = 220.0
	add_child(mi)
	if not k.shapes.is_empty():
		add_child(k.body("Ombrelac_enigmes_col"))
	_objets()
	if the_objets != null:
		var q: Node = ombrelac.get("quetes") if ombrelac != null else null
		if q != null:
			q.set("enigmes", self)
	# (loin du château, rien ne travaille : une minuterie regarde de temps en temps si l'on revient)
	_endormi = Timer.new()
	_endormi.wait_time = 2.0
	_endormi.timeout.connect(_reveil)
	add_child(_endormi)
	appliquer()


func _xf() -> Transform3D:
	return chateau.global_transform if chateau.is_inside_tree() else chateau.transform


func monde(p: Vector3) -> Vector3:
	return _xf() * p


func _local(p: Vector3) -> Vector3:
	return _xf().affine_inverse() * p


static func _dir(a: float) -> Vector3:
	return Vector3(cos(a), 0, sin(a))


static func _at(p: Vector3, yaw: float = 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw), p)


## Une matière simple (pour ce qui change : les feuilles, les fleurs, le cœur de la sphère)
static func _mat(c: Color, emission: float = 0.0, unshaded: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.8
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = Color(c.r, c.g, c.b)
		m.emission_energy_multiplier = emission
	return m


## Une flamme (deux quads croisés, le dessin des flammes du château), de la couleur voulue
func _flamme_noeud(p: Vector3, w: float, h: float, c: Color) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var g: float = _rng.randf()
	for d in [Vector3.RIGHT, Vector3.BACK]:
		var e: Vector3 = d * w * 0.5
		var n: Vector3 = d.cross(Vector3.UP)
		var q: Array = [[-e, Vector2(0, 0)], [e, Vector2(1, 0)], [e + Vector3(0, h, 0), Vector2(1, 1)], [-e + Vector3(0, h, 0), Vector2(0, 1)]]
		for i in [0, 1, 2, 0, 2, 3]:
			st.set_normal(n)
			st.set_uv(q[i][1])
			st.set_uv2(Vector2(g, 0.0))
			st.add_vertex(q[i][0])
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var sm := ShaderMaterial.new()
	sm.shader = load(FLAMME_SH)
	sm.set_shader_parameter("couleur", c)
	sm.set_shader_parameter("coeur", c.lerp(Color(1, 1, 0.92), 0.6))
	mi.material_override = sm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 90.0
	mi.position = p
	add_child(mi)
	return mi


## Un trait plat (de a à b, à plat, de largeur w) dans un SurfaceTool
static func _trait(st: SurfaceTool, a: Vector3, b: Vector3, w: float) -> void:
	var d: Vector3 = (b - a)
	d.y = 0.0
	d = d.normalized()
	var n := Vector3(-d.z, 0, d.x) * w * 0.5
	for p in [a - n, b - n, b + n, a - n, b + n, a + n]:
		st.set_normal(Vector3.UP)
		st.add_vertex(p)


# =================================================================== la Cour des Épreuves : les vasques

func _vasques(k: RefCounted) -> void:
	# le carré : quatre dalles claires en croix, un disque de pierre au milieu
	k.cyl("pierre_claire", _at(VASQUES_C), 1.0, 1.0, 0.03, 24)
	for i in range(4):
		var d: Vector3 = VASQUES[i][0]
		var c: Vector3 = VASQUES_C + d * VASQUES_R
		var yaw: float = atan2(d.x, d.z)
		k.box("pierre", _at(c, yaw), Vector3(0.62, VASQUE_H - 0.1, 0.62), true)
		k.box("pierre_claire", _at(c + Vector3(0, VASQUE_H - 0.1, 0), yaw), Vector3(0.78, 0.08, 0.78))
		k.box("pierre_claire", _at(c, yaw), Vector3(0.8, 0.12, 0.8))
		# la coupe de bronze, les braises froides
		k.cyl("bronze", _at(c + Vector3(0, VASQUE_H - 0.02, 0)), 0.18, 0.12, 0.12, 16)
		k.cyl("bronze", _at(c + Vector3(0, VASQUE_H + 0.1, 0)), 0.2, 0.56, 0.26, 20)
		k.cyl("bronze", _at(c + Vector3(0, VASQUE_H + 0.34, 0)), 0.6, 0.6, 0.04, 20, false)
		k.cyl("suie", _at(c + Vector3(0, VASQUE_H + 0.3, 0)), 0.5, 0.5, 0.02, 16)
		# le signe d'or, sur la face du socle tournée vers le dehors
		var face: Vector3 = c + d * 0.315 + Vector3(0, 0.58, 0)
		var bz := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, PI * 0.5)
		match i:
			0, 2:
				var dy: float = 0.03 if i == 0 else -0.05
				k.cyl("or", Transform3D(bz, face + Vector3(0, dy, 0)), 0.1, 0.1, 0.012, 14)
				k.box("or", _at(face + Vector3(0, -0.02, 0), yaw) * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.004)), Vector3(0.4, 0.025, 0.012))
				for r in range(5):
					var a: float = PI * (0.15 + 0.175 * r)
					var s: float = 1.0 if i == 0 else -1.0
					var o: Vector3 = Basis(Vector3.UP, yaw) * Vector3(cos(a) * 0.17, s * sin(a) * 0.17 + dy, 0.004)
					k.box("or", Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, a - PI * 0.5), face + o), Vector3(0.018, 0.07, 0.012))
			1:
				k.cyl("or", Transform3D(bz, face), 0.09, 0.09, 0.012, 14)
				for r2 in range(12):
					var a2: float = TAU * r2 / 12.0
					var o2: Vector3 = Basis(Vector3.UP, yaw) * Vector3(cos(a2) * 0.15, sin(a2) * 0.15, 0.004)
					k.box("or", Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, a2 - PI * 0.5), face + o2), Vector3(0.016, 0.05, 0.012))
			3:
				k.cyl("or", Transform3D(bz, face), 0.11, 0.11, 0.012, 16)
				k.cyl("pierre", Transform3D(bz, face + Basis(Vector3.UP, yaw) * Vector3(0.05, 0.03, 0.006)), 0.095, 0.095, 0.014, 16)
				for e in [Vector2(-0.17, 0.12), Vector2(0.16, 0.15), Vector2(0.19, -0.1)]:
					k.box("or", Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, PI * 0.25), face + Basis(Vector3.UP, yaw) * Vector3(e.x, e.y, 0.004)), Vector3(0.035, 0.035, 0.012))
		var haut: Vector3 = c + Vector3(0, VASQUE_H + 0.3, 0)
		var f: MeshInstance3D = _flamme_noeud(haut, 0.9, 1.15, Color(1.0, 0.45, 0.12))
		f.visible = false
		vasques.append({"dir": d, "feu": f, "haut": haut, "c": c})


# =================================================================== la volière

func _voliere(k: RefCounted) -> void:
	var c: Vector3 = VOLIERE
	var r: float = VOLIERE_R
	var h: float = 2.7
	k.cyl("pierre", _at(c), r + 0.15, r + 0.2, 0.28, 32)
	k.cyl("pierre_claire", _at(c + Vector3(0, 0.28, 0)), r + 0.1, r + 0.12, 0.05, 32)
	var n: int = 40
	for i in range(n):
		var a: float = TAU * i / n
		k.cyl("fer", _at(c + _dir(a) * r + Vector3(0, 0.33, 0)), 0.018, 0.018, h - 0.33, 6, false)
	for y in [0.4, 1.6, h]:
		for i2 in range(n):
			var a0: float = TAU * i2 / n
			var a1: float = TAU * (i2 + 1) / n
			_barre(k, c + _dir(a0) * r + Vector3(0, y, 0), c + _dir(a1) * r + Vector3(0, y, 0), 0.03)
	# le dôme : seize arceaux jusqu'au bouton du haut
	for j in range(16):
		var a3: float = TAU * j / 16.0
		var prev: Vector3 = c + _dir(a3) * r + Vector3(0, h, 0)
		for s in range(1, 7):
			var t: float = float(s) / 6.0
			var q: Vector3 = c + _dir(a3) * r * cos(t * PI * 0.5) + Vector3(0, h + sin(t * PI * 0.5) * 1.3, 0)
			_barre(k, prev, q, 0.024)
			prev = q
	k._ball(_at(c + Vector3(0, h + 1.3, 0)), 0.1)
	k.cyl("fer", _at(c + Vector3(0, h + 1.38, 0)), 0.015, 0.015, 0.3, 6)
	k.cyl("fer", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), c + Vector3(0, h + 1.72, -0.06)), 0.08, 0.08, 0.02, 12, false)
	# dedans : le perchoir (le poteau, la barre), la petite coupe d'or du rubis, la chouette de bronze
	k.cyl("chene", _at(c + Vector3(0, 0.33, 0)), 0.05, 0.06, PERCHOIR_H - 0.33, 8)
	k.box("chene", _at(c + Vector3(0, PERCHOIR_H - 0.04, 0), 0.4), Vector3(0.9, 0.05, 0.05))
	k.cyl("or", _at(c + Vector3(0, PERCHOIR_H, 0)), 0.07, 0.04, 0.05, 10)
	var chouette: Vector3 = c + Basis(Vector3.UP, 0.4) * Vector3(0.34, PERCHOIR_H, 0)
	_chouette(k, "bronze", chouette, 0.55, 0.7)
	# la mangeoire, l'abreuvoir vides, des plumes
	k.cyl("bronze", _at(c + Vector3(1.1, 0.33, 0.6)), 0.16, 0.12, 0.08, 12)
	k.cyl("bois", _at(c + Vector3(-1.0, 0.33, -0.7)), 0.14, 0.14, 0.1, 10)
	# on n'y entre pas
	var cs := CylinderShape3D.new()
	cs.radius = r + 0.05
	cs.height = h + 1.4
	k.shapes.append([cs, _at(c + Vector3(0, (h + 1.4) * 0.5, 0))])


## Une barre de fer de a à b
func _barre(k: RefCounted, a: Vector3, b: Vector3, s: float) -> void:
	var d: Vector3 = b - a
	var l: float = d.length()
	if l < 0.001:
		return
	var y: Vector3 = d / l
	var x: Vector3 = y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized()
	var z: Vector3 = x.cross(y)
	k.box("fer", Transform3D(Basis(x, y, z), a), Vector3(s, l, s))


## Une chouette assise (une statuette) : le corps, la tête, les oreilles, les yeux
func _chouette(k: RefCounted, m: String, p: Vector3, h: float, yaw: float) -> void:
	var t: Transform3D = _at(p, yaw)
	k.cyl(m, t, h * 0.3, h * 0.22, h * 0.55, 10)
	k.cyl(m, t * Transform3D(Basis.IDENTITY, Vector3(0, h * 0.55, 0)), h * 0.24, h * 0.22, h * 0.32, 10)
	for e in [-1.0, 1.0]:
		k.cyl(m, t * Transform3D(Basis(Vector3.BACK, e * 0.3), Vector3(e * h * 0.13, h * 0.86, 0)), h * 0.06, 0.0, h * 0.14, 5)
		k.cyl("or", t * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(e * h * 0.09, h * 0.73, h * 0.2)), h * 0.055, h * 0.055, h * 0.03, 10)
	k.cyl(m, t * Transform3D(Basis(Vector3.RIGHT, PI * 0.6), Vector3(0, h * 0.66, h * 0.22)), h * 0.035, 0.0, h * 0.08, 5)


# =================================================================== la fontaine à la gargouille

func _fontaine(k: RefCounted) -> void:
	var c: Vector3 = FONTAINE
	# la stèle (son dos à l'ouest), son fronton, la gargouille qui regarde l'est
	k.box("pierre", _at(c), Vector3(0.7, 3.0, 1.9), true)
	k.box("pierre_claire", _at(c + Vector3(0, 3.0, 0)), Vector3(0.82, 0.14, 2.02))
	k.tri("pierre", Transform3D.IDENTITY, c + Vector3(0.36, 3.14, -0.95), c + Vector3(0.36, 3.14, 0.95), c + Vector3(0.36, 3.7, 0), Vector3(1, 0, 0))
	k.tri("pierre", Transform3D.IDENTITY, c + Vector3(-0.36, 3.14, 0.95), c + Vector3(-0.36, 3.14, -0.95), c + Vector3(-0.36, 3.7, 0), Vector3(-1, 0, 0))
	for e in [-1.0, 1.0]:
		var a: Vector3 = c + Vector3(-0.36, 3.14, e * 0.95)
		var b: Vector3 = c + Vector3(0.36, 3.14, e * 0.95)
		k.quad("pierre", Transform3D.IDENTITY, a, b, c + Vector3(0.36, 3.7, 0), c + Vector3(-0.36, 3.7, 0), Vector3(0, 1, e))
	# la gargouille : la tête, le mufle, les cornes, les yeux
	var g: Vector3 = c + Vector3(0.55, 2.45, 0)
	k.box("pierre_claire", _at(g), Vector3(0.45, 0.42, 0.42))
	k.box("pierre_claire", _at(g + Vector3(0.28, -0.05, 0)), Vector3(0.25, 0.22, 0.28))
	k.box("suie", _at(g + Vector3(0.41, -0.06, 0)), Vector3(0.02, 0.09, 0.16))
	for e2 in [-1.0, 1.0]:
		k.cyl("pierre_claire", Transform3D(Basis(Vector3.RIGHT, e2 * -0.5), g + Vector3(-0.05, 0.2, e2 * 0.15)), 0.06, 0.0, 0.26, 6)
		k.cyl("suie", Transform3D(Basis(Vector3.BACK, -PI * 0.5), g + Vector3(0.23, 0.08, e2 * 0.1)), 0.035, 0.035, 0.02, 8)
	# la niche (derrière le rideau d'eau) : l'encadrement, le fond sombre
	var nz: Vector3 = c + Vector3(0.355, 1.3, 0)
	k.quad("suie", Transform3D.IDENTITY, nz + Vector3(0.002, -0.3, 0.26), nz + Vector3(0.002, -0.3, -0.26), nz + Vector3(0.002, 0.3, -0.26), nz + Vector3(0.002, 0.3, 0.26), Vector3(1, 0, 0))
	for e3 in [-1.0, 1.0]:
		k.box("pierre_claire", _at(nz + Vector3(0.03, -0.31, e3 * 0.29)), Vector3(0.06, 0.68, 0.07))
	k.box("pierre_claire", _at(nz + Vector3(0.03, 0.31, 0)), Vector3(0.06, 0.07, 0.65))
	k.box("pierre_claire", _at(nz + Vector3(0.05, -0.33, 0)), Vector3(0.1, 0.05, 0.65))
	# le bassin : la cuve, la margelle
	var bc: Vector3 = c + Vector3(0.95, 0.0, 0)
	k.box("pierre", _at(bc + Vector3(0, 0, -0.95)), Vector3(1.2, 0.55, 0.14), true)
	k.box("pierre", _at(bc + Vector3(0, 0, 0.95)), Vector3(1.2, 0.55, 0.14), true)
	k.box("pierre", _at(bc + Vector3(0.6, 0, 0)), Vector3(0.14, 0.55, 2.04), true)
	k.box("pierre", _at(bc), Vector3(1.2, 0.2, 1.9), true)
	for q in [[Vector3(0, 0.55, -0.95), Vector3(1.32, 0.06, 0.24)], [Vector3(0, 0.55, 0.95), Vector3(1.32, 0.06, 0.24)], [Vector3(0.6, 0.55, 0), Vector3(0.24, 0.06, 2.14)]]:
		k.box("pierre_claire", _at(bc + (q[0] as Vector3)), q[1])
	bassin_eau = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(1.08, 1.78)
	bassin_eau.mesh = pm
	bassin_eau.material_override = Kit.mat("eau_fontaine")
	bassin_eau.position = bc + Vector3(-0.02, 0.45, 0)
	bassin_eau.visibility_range_end = 80.0
	bassin_eau.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bassin_eau)
	# le rideau d'eau : de la gueule, il tombe en arc devant la niche jusqu'au bassin
	eau = MeshInstance3D.new()
	eau.name = "Rideau_gargouille"
	eau.mesh = _rideau(g + Vector3(0.42, -0.06, 0), bc + Vector3(-0.25, 0.45, 0))
	var sh := Shader.new()
	sh.code = "shader_type spatial;\nrender_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;\nvoid fragment() {\n\tfloat s = fract(UV.y * 3.0 - TIME * 2.2 + sin(UV.x * 31.0) * 0.3);\n\tfloat f = 0.55 + 0.45 * sin(UV.x * 57.0 + s * 6.2832);\n\tfloat bord = smoothstep(0.0, 0.18, UV.x) * smoothstep(1.0, 0.82, UV.x);\n\tALBEDO = mix(vec3(0.42, 0.62, 0.68), vec3(0.85, 0.95, 1.0), f * 0.6);\n\tALPHA = (0.38 + 0.3 * f) * bord;\n}\n"
	var smw := ShaderMaterial.new()
	smw.shader = sh
	eau.material_override = smw
	eau.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eau.visibility_range_end = 80.0
	add_child(eau)
	# gelée : le bouchon de glace de la gueule, l'eau du bassin prise, des glaçons
	glace = Node3D.new()
	glace.name = "Glace_gargouille"
	add_child(glace)
	var mg := _mat(Color(0.75, 0.9, 1.0), 0.35)
	mg.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mg.albedo_color = Color(0.78, 0.92, 1.0, 0.75)
	mg.roughness = 0.08
	mg.metallic_specular = 1.0
	var bouchon := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.13
	sm.height = 0.2
	bouchon.mesh = sm
	bouchon.material_override = mg
	bouchon.position = g + Vector3(0.45, -0.06, 0)
	glace.add_child(bouchon)
	for i in range(5):
		var gl := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.035
		cm.bottom_radius = 0.0
		cm.height = 0.18 + 0.08 * (i % 3)
		gl.mesh = cm
		gl.material_override = mg
		gl.position = g + Vector3(0.48 + (i % 2) * 0.03, -0.15 - cm.height * 0.5, -0.1 + i * 0.05)
		glace.add_child(gl)
	var banquise := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.08, 0.05, 1.78)
	banquise.mesh = bm
	banquise.material_override = mg
	banquise.position = bc + Vector3(-0.02, 0.47, 0)
	glace.add_child(banquise)
	for n0 in glace.get_children():
		(n0 as MeshInstance3D).visibility_range_end = 80.0
		(n0 as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glace.visible = false
	# la plaque d'argent, dans la niche
	plaque_niche = MeshInstance3D.new()
	var pb := BoxMesh.new()
	pb.size = Vector3(0.02, 0.2, 0.16)
	(plaque_niche as MeshInstance3D).mesh = pb
	(plaque_niche as MeshInstance3D).material_override = _mat(Color(0.85, 0.88, 0.95), 0.25)
	plaque_niche.position = nz + Vector3(0.03, -0.12, 0)
	(plaque_niche as MeshInstance3D).visibility_range_end = 40.0
	add_child(plaque_niche)


## Le rideau d'eau : un ruban qui part de la gueule (a) et tombe en arc dans le bassin (b)
func _rideau(a: Vector3, b: Vector3) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n: int = 14
	var prev: Array = []
	for i in range(n + 1):
		var t: float = float(i) / n
		var x: float = lerpf(a.x, b.x, t) + sin(t * PI) * 0.12
		var y: float = lerpf(a.y, b.y, t * t)
		var w: float = lerpf(0.13, 0.5, t)
		var l := Vector3(x, y, a.z - w)
		var r := Vector3(x, y, a.z + w)
		if not prev.is_empty():
			for q in [[prev[0], Vector2(0, (t - 1.0 / n))], [l, Vector2(0, t)], [r, Vector2(1, t)], [prev[0], Vector2(0, t - 1.0 / n)], [r, Vector2(1, t)], [prev[1], Vector2(1, t - 1.0 / n)]]:
				st.set_normal(Vector3(1, 0, 0))
				st.set_uv(q[1])
				st.add_vertex(q[0])
		prev = [l, r]
	return st.commit()


# =================================================================== la colonne de la chouette

func _colonne(k: RefCounted) -> void:
	var c: Vector3 = COLONNE
	var h: float = COLONNE_H
	var w: float = COLONNE_TOP * 2.0
	k.box("pierre", _at(c), Vector3(1.3, 0.35, 1.3), true)
	k.box("pierre_claire", _at(c + Vector3(0, 0.35, 0)), Vector3(1.1, 0.12, 1.1), true)
	k.cyl("pierre_claire", _at(c + Vector3(0, 0.47, 0)), 0.45, 0.42, h - 0.85, 20, false)
	# des cannelures (des filets de pierre plus sombre)
	for i in range(10):
		var a: float = TAU * i / 10.0
		k.box("pierre", _at(c + _dir(a) * 0.43 + Vector3(0, 0.6, 0), -a), Vector3(0.04, h - 1.15, 0.05))
	k.cyl("pierre_claire", _at(c + Vector3(0, h - 0.38, 0)), 0.42, 0.62, 0.18, 20)
	k.box("pierre_claire", _at(c + Vector3(0, h - 0.2, 0)), Vector3(w, 0.2, w), true)
	# un petit muret autour du dessus (on ne tombe pas trop vite)
	for e in [-1.0, 1.0]:
		k.box("pierre_claire", _at(c + Vector3(e * (COLONNE_TOP - 0.05), h, 0)), Vector3(0.1, 0.14, w))
		k.box("pierre_claire", _at(c + Vector3(0, h, e * (COLONNE_TOP - 0.05))), Vector3(w, 0.14, 0.1))
	# la chouette de pierre, au nord ; son nid, devant elle
	_chouette(k, "pierre_claire", c + Vector3(0, h, -0.45), 0.9, PI)
	var nid: Vector3 = c + Vector3(0.1, h, 0.25)
	for j in range(14):
		var a2: float = TAU * j / 14.0
		var b2: float = a2 + 1.3
		k.box("paille", Transform3D(Basis(Vector3.UP, a2) * Basis(Vector3.RIGHT, 0.3), nid + _dir(a2) * 0.2 + Vector3(0, 0.05, 0)), Vector3(0.3, 0.04, 0.05))
		k.box("paille", Transform3D(Basis(Vector3.UP, b2) * Basis(Vector3.BACK, 0.2), nid + _dir(a2) * 0.16 + Vector3(0, 0.09, 0)), Vector3(0.26, 0.035, 0.04))
	# la plume d'or (dans le nid, tant qu'on ne l'a pas prise)
	var pl := MeshInstance3D.new()
	var bx := BoxMesh.new()
	bx.size = Vector3(0.04, 0.012, 0.26)
	pl.mesh = bx
	pl.material_override = _mat(Color(1.0, 0.82, 0.35), 0.8)
	pl.position = nid + Vector3(0, 0.1, 0)
	pl.rotation = Vector3(0.2, 0.6, 0.0)
	pl.visibility_range_end = 60.0
	add_child(pl)
	plume = pl
	# le corps du dessus (le chapiteau porte le joueur) ; le fût
	var cs := CylinderShape3D.new()
	cs.radius = 0.46
	cs.height = h - 0.4
	k.shapes.append([cs, _at(c + Vector3(0, (h - 0.4) * 0.5, 0))])


# =================================================================== la rose de lune (la première serre)

func _serre(k: RefCounted) -> void:
	var c: Vector3 = SERRE_ROSE
	# le grand pot de terre cuite, sa terre ; un petit écriteau de Firmin
	k.cyl("moellons", _at(c), 0.32, 0.42, 0.5, 16)
	k.cyl("suie", _at(c + Vector3(0, 0.48, 0)), 0.4, 0.4, 0.02, 16)
	k.cyl("chene", _at(c + Vector3(-0.55, 0, 0.1)), 0.015, 0.015, 0.55, 5)
	k.box("chene", _at(c + Vector3(-0.55, 0.55, 0.1), PI * 0.5), Vector3(0.24, 0.13, 0.015))
	mat_feuille = _mat(Color(0.33, 0.27, 0.18))
	mat_fleur = _mat(Color(0.36, 0.3, 0.28))
	var mat_tige := _mat(Color(0.25, 0.22, 0.15))
	rose = Node3D.new()
	rose.name = "Rose_de_lune"
	rose.position = c + Vector3(0, 0.5, 0)
	add_child(rose)
	var tige := CylinderMesh.new()
	tige.top_radius = 0.012
	tige.bottom_radius = 0.02
	tige.height = 1.0
	tige.radial_segments = 5
	var feuille := SphereMesh.new()
	feuille.radius = 0.06
	feuille.height = 0.03
	feuille.radial_segments = 6
	feuille.rings = 3
	var fleur := SphereMesh.new()
	fleur.radius = 0.07
	fleur.height = 0.1
	fleur.radial_segments = 8
	fleur.rings = 4
	for i in range(7):
		var a: float = TAU * i / 7.0 + 0.3
		var penche: float = 0.25 + 0.1 * (i % 3)
		var t := Node3D.new()
		t.rotation = Vector3(penche * sin(a), 0, -penche * cos(a))
		rose.add_child(t)
		var hh: float = 0.75 + 0.2 * ((i * 3) % 4) / 3.0
		var mi := MeshInstance3D.new()
		var tm: CylinderMesh = tige.duplicate()
		tm.height = hh
		mi.mesh = tm
		mi.material_override = mat_tige
		mi.position = Vector3(0, hh * 0.5, 0)
		t.add_child(mi)
		for j in range(3):
			var f := MeshInstance3D.new()
			f.mesh = feuille
			f.material_override = mat_feuille
			f.position = Vector3(0.05 * cos(a + j * 2.1), hh * (0.3 + 0.2 * j), 0.05 * sin(a + j * 2.1))
			f.rotation = Vector3(0.4, a + j * 2.1, 0.3)
			t.add_child(f)
		var fl := MeshInstance3D.new()
		fl.mesh = fleur
		fl.material_override = mat_fleur
		fl.position = Vector3(0, hh + 0.03, 0)
		fl.scale = Vector3.ONE * 0.55
		t.add_child(fl)
		rose_fleurs.append(fl)
	for n in rose.find_children("*", "MeshInstance3D", true, false):
		(n as MeshInstance3D).visibility_range_end = 60.0
		(n as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## La rose, de fanée (0) à guérie (1)
func _rose_etat(k: float) -> void:
	if rose == null:
		return
	mat_feuille.albedo_color = Color(0.33, 0.27, 0.18).lerp(Color(0.16, 0.42, 0.18), k)
	mat_fleur.albedo_color = Color(0.36, 0.3, 0.28).lerp(Color(0.92, 0.95, 1.0), k)
	mat_fleur.emission_enabled = k > 0.01
	mat_fleur.emission = Color(0.75, 0.85, 1.0)
	mat_fleur.emission_energy_multiplier = 0.6 * k
	rose.rotation = Vector3(0.0, 0.0, lerpf(0.42, 0.0, k))
	rose.scale = Vector3.ONE * lerpf(0.82, 1.0, k)
	for i in range(rose_fleurs.size()):
		var kk: float = clampf(k * 1.6 - i * 0.09, 0.0, 1.0)
		(rose_fleurs[i] as Node3D).scale = Vector3.ONE * lerpf(0.55, 1.35, kk)


# =================================================================== la sphère d'orage (le balcon du Cabinet)

func _sphere(k: RefCounted) -> void:
	var po: Array = Chateau.SORT_PORTES[1]
	var dp: float = TAU * (float(po[0]) + 0.5 * float(po[2])) / 28.0
	var dd := Vector3(cos(dp), 0, sin(dp))
	var tg := Vector3(-dd.z, 0, dd.x)
	var y: float = float(po[1])
	var bout: Vector3 = Chateau.SORT + dd * (Chateau.SORT_R * 0.98 + 2.4) + Vector3(0, y, 0)
	var pied: Vector3 = bout - tg * 1.62 - dd * 0.02 + Vector3(0, 0.97, 0)
	# le pied de cuivre sur la main courante, la tige torsadée, les anneaux, la sphère
	k.cyl("cuivre_neuf", _at(pied), 0.12, 0.14, 0.08, 12)
	k.cyl("cuivre_neuf", _at(pied + Vector3(0, 0.08, 0)), 0.03, 0.04, 2.1, 8)
	for i in range(18):
		var a: float = i * 0.9
		k.cyl("cuivre_neuf", _at(pied + Vector3(0, 0.3 + i * 0.1, 0) + _dir(a) * 0.05), 0.012, 0.012, 0.1, 5)
	sphere_p = pied + Vector3(0, 2.5, 0)
	k.cyl("cuivre_neuf", Transform3D(Basis(Vector3.BACK, PI * 0.5), sphere_p), 0.34, 0.34, 0.025, 24, false)
	k.cyl("cuivre_neuf", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), sphere_p), 0.34, 0.34, 0.025, 24, false)
	k.cyl("cuivre_neuf", _at(sphere_p + Vector3(0, 0.28, 0)), 0.025, 0.0, 0.4, 6)
	var verre := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.28
	sm.height = 0.56
	verre.mesh = sm
	verre.material_override = Kit.mat("cristal")
	verre.position = sphere_p
	verre.visibility_range_end = 150.0
	verre.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(verre)
	sphere_coeur = MeshInstance3D.new()
	var sc := SphereMesh.new()
	sc.radius = 0.16
	sc.height = 0.32
	sc.radial_segments = 10
	sc.rings = 6
	sphere_coeur.mesh = sc
	sphere_mat = _mat(Color(0.2, 0.22, 0.3), 0.0)
	sphere_coeur.material_override = sphere_mat
	sphere_coeur.position = sphere_p
	sphere_coeur.visibility_range_end = 150.0
	sphere_coeur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sphere_coeur)


# =================================================================== les lettres de la table du Conseil

func _table() -> void:
	var tc: Vector3 = -_dir(GrosseTour.A_VIS) * 1.4
	table_c = Chateau.GROSSE + Vector3(tc.x, 0.812, tc.z)
	lettres = Label3D.new()
	lettres.name = "Lettres_conseil"
	lettres.text = "QUI CHERCHE LA LUMIÈRE\nLA PORTE DÉJÀ EN SOI"
	lettres.font_size = 48
	lettres.pixel_size = 0.0026
	lettres.outline_size = 0
	lettres.modulate = Color(1.0, 0.82, 0.38, 0.0)
	lettres.shaded = false
	lettres.double_sided = false
	lettres.alpha_cut = Label3D.ALPHA_CUT_DISABLED
	# couchées sur la table, lisibles du côté de la porte
	var vers_porte: Vector3 = _dir(GrosseTour.A_PORTE)
	var yaw: float = atan2(vers_porte.x, vers_porte.z)
	lettres.transform = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -PI * 0.5), table_c + Vector3(0, 0.004, 0))
	lettres.visibility_range_end = 30.0
	lettres.visible = false
	add_child(lettres)


# =================================================================== l'étoile de la Salle des Cercles

func _point(i: int) -> Vector3:
	return Chateau.SORT + _dir(TAU * i / 7.0 - PI * 0.5) * CERCLE_R


func _etoile(k: RefCounted) -> void:
	var y: float = 0.036
	for i in range(7):
		var s: String = ORDRE[i]
		var p: Vector3 = _point(i)
		var out: Vector3 = _dir(TAU * i / 7.0 - PI * 0.5)
		# la rune de la branche : un disque de bronze, toujours là
		k.cyl("bronze", _at(p + Vector3(0, 0.03, 0)), 0.2, 0.2, 0.008, 20)
		# le signe du sort : dessiné en lumière, il n'apparaît que l'énigme résolue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_signe(st, s, p + Vector3(0, y + 0.004, 0), out, 0.15)
		var mi := MeshInstance3D.new()
		mi.name = "Signe_" + s
		mi.mesh = st.commit()
		mi.material_override = _mat(COULEURS[s], 2.0, true)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 60.0
		mi.visible = false
		add_child(mi)
		var fl: MeshInstance3D = _flamme_noeud(p + Vector3(0, 0.55, 0), 0.22, 0.34, COULEURS[s])
		fl.visible = false
		pierres.append({"sort": s, "p": p, "signe": mi, "flamme": fl, "dehors": out})
	# l'étoile d'or : les sept traits par-dessus ceux du dallage, quand tout est résolu
	var st2 := SurfaceTool.new()
	st2.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i2 in range(7):
		_trait(st2, _point(i2) + Vector3(0, y + 0.003, 0), _point((i2 + 3) % 7) + Vector3(0, y + 0.003, 0), 0.07)
	etoile_or = MeshInstance3D.new()
	etoile_or.name = "Etoile_or"
	(etoile_or as MeshInstance3D).mesh = st2.commit()
	(etoile_or as MeshInstance3D).material_override = _mat(Color(1.0, 0.82, 0.4), 2.2, true)
	(etoile_or as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(etoile_or as MeshInstance3D).visibility_range_end = 60.0
	etoile_or.visible = false
	add_child(etoile_or)
	# la colonne de lumière (quelques secondes, à la septième)
	pilier = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.6
	cm.bottom_radius = 2.0
	cm.height = 22.0
	cm.cap_top = false
	cm.cap_bottom = false
	pilier.mesh = cm
	var pm := _mat(Color(1.0, 0.85, 0.5, 0.0), 1.5, true)
	pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	pm.cull_mode = BaseMaterial3D.CULL_DISABLED
	pilier.material_override = pm
	pilier.position = Chateau.SORT + Vector3(0, 11.0, 0)
	pilier.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pilier.visibility_range_end = 80.0
	pilier.visible = false
	add_child(pilier)


## Le signe d'un sort, dessiné à plat autour de c (le « haut » du signe vers « out »), de taille s
func _signe(st: SurfaceTool, sort: String, c: Vector3, out: Vector3, s: float) -> void:
	var u: Vector3 = out.normalized()
	var r := Vector3(-u.z, 0, u.x)
	var P := func(x: float, y: float) -> Vector3: return c + r * x * s + u * y * s
	var w: float = 0.022
	match sort:
		"lumiere":
			for i in range(10):
				var a0: float = TAU * i / 10.0
				var a1: float = TAU * (i + 1) / 10.0
				_trait(st, P.call(cos(a0) * 0.42, sin(a0) * 0.42), P.call(cos(a1) * 0.42, sin(a1) * 0.42), w)
			for j in range(8):
				var a: float = TAU * j / 8.0
				_trait(st, P.call(cos(a) * 0.62, sin(a) * 0.62), P.call(cos(a) * 0.95, sin(a) * 0.95), w)
		"feu":
			var f: Array = [[0.0, 1.0], [0.38, 0.2], [0.45, -0.35], [0.2, -0.8], [-0.2, -0.8], [-0.45, -0.35], [-0.38, 0.2], [0.0, 1.0]]
			for i2 in range(f.size() - 1):
				_trait(st, P.call(f[i2][0], f[i2][1]), P.call(f[i2 + 1][0], f[i2 + 1][1]), w)
			_trait(st, P.call(0.0, 0.25), P.call(0.18, -0.5), w)
			_trait(st, P.call(0.0, 0.25), P.call(-0.18, -0.5), w)
		"gel":
			for i3 in range(3):
				var a3: float = PI * i3 / 3.0 + PI * 0.5
				var d := Vector2(cos(a3), sin(a3))
				_trait(st, P.call(-d.x, -d.y), P.call(d.x, d.y), w)
				for e in [-1.0, 1.0]:
					var m: Vector2 = d * float(e) * 0.6
					var n := Vector2(-d.y, d.x)
					_trait(st, P.call(m.x, m.y), P.call(m.x + (d.x * e + n.x) * 0.25, m.y + (d.y * e + n.y) * 0.25), w)
					_trait(st, P.call(m.x, m.y), P.call(m.x + (d.x * e - n.x) * 0.25, m.y + (d.y * e - n.y) * 0.25), w)
		"levitation":
			_trait(st, P.call(0.0, -0.9), P.call(0.0, 0.9), w)
			_trait(st, P.call(0.0, 0.9), P.call(-0.45, 0.4), w)
			_trait(st, P.call(0.0, 0.9), P.call(0.45, 0.4), w)
			_trait(st, P.call(-0.55, -0.9), P.call(0.55, -0.9), w)
		"telekinesie":
			for i4 in range(8):
				var a4: float = TAU * i4 / 8.0
				var a5: float = TAU * (i4 + 1) / 8.0
				_trait(st, P.call(cos(a4) * 0.22, sin(a4) * 0.22 - 0.55), P.call(cos(a5) * 0.22, sin(a5) * 0.22 - 0.55), w)
			_trait(st, P.call(0.0, 0.95), P.call(0.0, -0.2), w)
			_trait(st, P.call(0.0, -0.2), P.call(-0.3, 0.12), w)
			_trait(st, P.call(0.0, -0.2), P.call(0.3, 0.12), w)
		"soin":
			var h: Array = [[0.0, -0.85], [-0.75, 0.05], [-0.62, 0.55], [-0.3, 0.7], [0.0, 0.42], [0.3, 0.7], [0.62, 0.55], [0.75, 0.05], [0.0, -0.85]]
			for i5 in range(h.size() - 1):
				_trait(st, P.call(h[i5][0], h[i5][1]), P.call(h[i5 + 1][0], h[i5 + 1][1]), w)
		"foudre":
			var z: Array = [[0.25, 1.0], [-0.3, 0.1], [0.2, 0.05], [-0.25, -1.0], [0.4, -0.05], [-0.1, 0.0], [0.45, 1.0]]
			for i6 in range(z.size() - 1):
				_trait(st, P.call(z[i6][0], z[i6][1]), P.call(z[i6 + 1][0], z[i6 + 1][1]), w)


# =================================================================== les objets (E)

func _objets() -> void:
	if objets == null or not objets.has_method("ajouter"):
		return
	var xf: Transform3D = _xf()
	var me = self
	# les sept branches de l'étoile
	for i in range(7):
		var s: String = ORDRE[i]
		objets.ajouter({"id": "ome_branche_" + s, "a": xf * (_point(i) + Vector3(0, 0.03, 0)), "portee": 0.75, "prio": 0.3,
			"verbe": func() -> String: return "lire la rune de la branche" if not me.resolue(s) else "regarder la branche allumée",
			"call": func(): me.lire(s)})
	# les vasques, la volière, la fontaine, la colonne, la rose, la sphère, la table
	for j in range(4):
		var jj: int = j
		objets.ajouter({"id": "ome_vasque_%d" % j, "a": xf * ((vasques[j]["c"] as Vector3) + Vector3(0, 0.1, 0)), "portee": 1.1,
			"verbe": "examiner la vasque", "call": func(): me.examiner_vasque(jj)})
	objets.ajouter({"id": "ome_voliere", "a": xf * (VOLIERE + Vector3(0, 0.3, 0)), "portee": VOLIERE_R + 0.9, "rmin": VOLIERE_R - 0.1,
		"verbe": "regarder dans la volière", "call": func(): me.examiner("telekinesie")})
	objets.ajouter({"id": "ome_niche", "a": xf * (FONTAINE + Vector3(0.6, 0.3, 0)), "portee": 1.6, "prio": 0.2,
		"face": Vector3(1, 0, 0),
		"verbe": func() -> String: return "prendre ce qu'il y a dans la niche" if me.gel_t > 0.0 and not me.resolue("gel") else "regarder la fontaine",
		"call": func(): me.niche()})
	objets.ajouter({"id": "ome_colonne", "a": xf * (COLONNE + Vector3(0, 0.2, 0)), "portee": 1.6,
		"verbe": "regarder la colonne", "call": func(): me.examiner("levitation")})
	objets.ajouter({"id": "ome_nid", "a": xf * (COLONNE + Vector3(0.1, COLONNE_H, 0.25)), "portee": 1.2, "prio": 0.4,
		"si": func() -> bool: return not me.resolue("levitation"),
		"verbe": "fouiller le nid de la chouette", "call": func(): me.nid()})
	objets.ajouter({"id": "ome_rose", "a": xf * SERRE_ROSE, "portee": 1.3,
		"verbe": "regarder la rose", "call": func(): me.examiner("soin")})
	objets.ajouter({"id": "ome_sphere", "a": xf * (sphere_p + Vector3(0, -3.5, 0)), "portee": 1.6,
		"verbe": "regarder la sphère d'orage", "call": func(): me.examiner("foudre")})
	objets.ajouter({"id": "ome_table", "a": xf * (table_c + Vector3(0, -0.8, 0)), "portee": 2.6, "rmin": 1.6, "second": true,
		"verbe": "regarder l'étoile de la table", "call": func(): me.examiner("lumiere")})


## Les cibles des sorts et des pouvoirs (une fois le jeu prêt)
func _inscrire() -> void:
	var so: Node = main.get("sorts_v67") if main != null else null
	var pw: Node = main.get("pouvoirs_v63") if main != null else null
	if so == null or pw == null:
		return
	_inscrit = true
	var me = self
	# la Lumière (sort) et la Lueur de lune (pouvoir) : la table du Conseil
	so.register({"id": "ome_table", "sort": "lumiere", "pos": func() -> Vector3: return me.monde(me.table_c), "radius": 6.0,
		"call": func(): me.reveler(), "when": func() -> bool: return not me.resolue("lumiere")})
	pw.register({"id": "ome_table_lune", "power": "lune", "pos": func() -> Vector3: return me.monde(me.table_c), "radius": -6.0,
		"call": func(on: bool): me.reveler_si(on), "when": func() -> bool: return not me.resolue("lumiere")})
	# la Flamme (et la Boule de feu, qui la lance) : les vasques
	for i in range(4):
		var ii: int = i
		pw.register({"id": "ome_vasque_%d" % i, "power": "flamme", "pos": func() -> Vector3: return me.monde(me.vasques[ii]["haut"]),
			"radius": 0.9, "call": func(): me.allumer_vasque(ii), "when": func() -> bool: return not me.resolue("feu") and not (me.vasques[ii]["feu"] as Node3D).visible})
	# le Gel : la gargouille
	so.register({"id": "ome_gargouille", "sort": "gel", "pos": func() -> Vector3: return me.monde(FONTAINE + Vector3(0.9, 1.0, 0)), "radius": 6.0,
		"call": func(): me.geler(), "when": func() -> bool: return not me.resolue("gel")})
	# le Soin : la rose
	so.register({"id": "ome_rose", "sort": "soin", "pos": func() -> Vector3: return me.monde(SERRE_ROSE + Vector3(0, 0.8, 0)), "radius": 3.5,
		"call": func(): me.guerir(), "when": func() -> bool: return not me.resolue("soin")})
	# la Foudre : la sphère
	so.register({"id": "ome_sphere", "sort": "foudre", "pos": func() -> Vector3: return me.monde(me.sphere_p), "radius": 2.5,
		"call": func(): me.foudroyer(), "when": func() -> bool: return not me.resolue("foudre")})


# =================================================================== l'état

func st() -> Dictionary:
	if ombrelac == null:
		return {}
	var s: Dictionary = ombrelac.state
	if not (s.get("enigmes") is Dictionary):
		s["enigmes"] = {}
	var e: Dictionary = s["enigmes"]
	if not (e.get("ok") is Dictionary):
		e["ok"] = {}
	if not (e.get("lues") is Dictionary):
		e["lues"] = {}
	return e


func resolue(s: String) -> bool:
	return bool((st()["ok"] as Dictionary).get(s, false))


func nombre() -> int:
	var n: int = 0
	for s in ORDRE:
		if resolue(s):
			n += 1
	return n


func commencee() -> bool:
	return bool(st().get("commencee", false))


func rendue() -> bool:
	return bool(st().get("rendue", false))


## Où en est la quête : -1 pas commencée ; 0 les énigmes ; 1 tout raconter à Dame Sortelame ; 2 accomplie
func etape() -> int:
	if rendue():
		return 2
	if not commencee():
		return -1
	return 1 if nombre() >= ORDRE.size() else 0


func objectif() -> String:
	match etape():
		0:
			return "Résoudre les énigmes de l'étoile de la Salle des Cercles (%d / 7)" % nombre()
		1:
			return "Dire à Dame Sortelame que les sept branches brillent"
	return TITRE


# =================================================================== le jeu autour

func _dire(txt: String, s: float = 8.0) -> void:
	if objets != null and objets.has_method("say"):
		objets.say(txt, s)
	elif main != null and main.has_method("_show_message_v28"):
		main._show_message_v28(txt)


func _sfx(nom: String, at: Variant = null, db: float = 0.0) -> void:
	if main != null and main.has_method("sfx"):
		main.sfx(nom, at, db)


func _so() -> Node:
	return main.get("sorts_v67") if main != null else null


func _sait(s: String) -> bool:
	var so: Node = _so()
	if so == null:
		return false
	if s == "feu":
		var pr: Node = main.get("progression_v63")
		if pr != null and pr.has_method("power_owned") and bool(pr.power_owned("flamme")):
			return true
	if s == "lumiere":
		var pr2: Node = main.get("progression_v63")
		if pr2 != null and pr2.has_method("power_owned") and bool(pr2.power_owned("lune")):
			return true
	return bool(so.knows(s))


func _inv() -> Node:
	return main.get("inventory_v28") if main != null else null


func _npc(id: String) -> Node:
	var vie: Node = ombrelac.get("vie") if ombrelac != null else null
	if vie == null or vie.get("by_id") == null:
		return null
	var n: Variant = (vie.by_id as Dictionary).get(id)
	return n if n != null and is_instance_valid(n) else null


func _joueur() -> Vector3:
	return main._player_pos_v27() if main != null and main.has_method("_player_pos_v27") else Vector3(0, -9999, 0)


func _etincelles(p: Vector3, c: Color, n: int = 30) -> void:
	var so: Node = _so()
	if so != null and so.has_method("_sparkle"):
		so._sparkle(monde(p), c, n)


## (sans le sort) : qui l'enseigne
func _manque(s: String) -> String:
	if _sait(s):
		return ""
	return " Il te faudrait le sort de %s : %s l'enseigne, à Arcanelle, l'île des sorciers." % [str(NOMS[s]), str(MAITRES[s])]


## Une énigme résolue : la branche s'allume dans la Salle des Cercles
func resoudre(s: String, txt: String = "") -> void:
	if resolue(s):
		return
	(st()["ok"] as Dictionary)[s] = true
	var n: int = nombre()
	var pr: Node = main.get("progression_v63") if main != null else null
	if pr != null and pr.has_method("gain"):
		pr.gain(15, "quetes", monde(_joueur_local()))
	_sfx("cristal_eveil", null)
	var fin: String = ""
	if n >= ORDRE.size():
		fin = " Les sept branches brillent ! Toute l'étoile de la Salle des Cercles s'embrase d'or. Dame Sortelame voudra le savoir."
		_pilier_t = 0.0
		_sfx("orgue_accord", monde(Chateau.SORT + Vector3(0, 1, 0)))
	else:
		fin = " Dans la Salle des Cercles, la branche de l'étoile s'allume : %s (%d / 7)." % [str(NOMS[s]), n]
	_dire((txt if txt != "" else str(RESOLUES[s])) + fin, 10.0)
	appliquer()
	_sync()


func _joueur_local() -> Vector3:
	return _local(_joueur()) if chateau != null else Vector3.ZERO


## Ce qui se voit d'après l'état (au chargement, après une énigme)
func appliquer() -> void:
	for p in pierres:
		var ok: bool = resolue(str(p["sort"]))
		(p["signe"] as Node3D).visible = ok
		(p["flamme"] as Node3D).visible = ok
	if etoile_or != null:
		etoile_or.visible = nombre() >= ORDRE.size()
	var feu_ok: bool = resolue("feu")
	for i in range(vasques.size()):
		(vasques[i]["feu"] as Node3D).visible = feu_ok or suite.has(i)
	if plume != null:
		plume.visible = not resolue("levitation")
	if plaque_niche != null:
		plaque_niche.visible = not resolue("gel")
	if eau != null:
		eau.visible = gel_t <= 0.0
		glace.visible = gel_t > 0.0
	if _rose_t < 0.0:
		_rose_etat(1.0 if resolue("soin") else 0.0)
	if sphere_mat != null:
		var orage: bool = resolue("foudre")
		sphere_mat.albedo_color = Color(0.55, 0.7, 1.0) if orage else Color(0.2, 0.22, 0.3)
		sphere_mat.emission_enabled = orage
		sphere_mat.emission = Color(0.55, 0.7, 1.0)
		sphere_mat.emission_energy_multiplier = 2.5
	if lettres != null and _lettres_t < 0.0:
		lettres.visible = false


# =================================================================== les énigmes

## E sur une branche de l'étoile : son énigme
func lire(s: String) -> void:
	(st()["lues"] as Dictionary)[s] = true
	_sfx("rune_%d" % (ORDRE.find(s) % 5), monde(_point(ORDRE.find(s))))
	if resolue(s):
		_dire("La branche brille : le signe de %s, et sa petite flamme. L'énigme : %s" % [str(NOMS[s]), str(ENIGMES[s])], 9.0)
		return
	var lues: int = (st()["lues"] as Dictionary).size()
	var debut: String = "Tu poses le pied sur la rune ; elle s'éclaire, et une voix douce récite : "
	if lues == 1 and not commencee():
		debut = "Tu poses le pied sur la rune, au bout de la branche ; elle s'éclaire, et une voix douce récite : "
	_dire(debut + str(ENIGMES[s]), 12.0)


## E sur ce qui garde une énigme : ce qu'on voit, et le sort qui manque
func examiner(s: String) -> void:
	var txt: String = ""
	match s:
		"telekinesie":
			txt = "Une grande volière de fer forgé, vide depuis longtemps. Sur le perchoir, au milieu, une chouette de bronze et une petite coupe d'or" + (" — vide, maintenant." if resolue(s) else " où brille un rubis, comme un œil rouge. Les barreaux sont trop serrés pour y passer la main, et le perchoir est bien trop loin.")
		"levitation":
			txt = "Une colonne de pierre claire, haute de cinq mètres, sans une prise. Tout en haut, une chouette de pierre couve un nid de paille." + (" La plume d'or n'y est plus." if resolue(s) else " Quelque chose y brille.")
		"soin":
			if resolue(s):
				txt = "La rose de lune de Firmin, bien droite, couverte de fleurs d'argent. Sur l'écriteau : « Rose de lune. Ne fleurit que pour qui la soigne. »"
			else:
				txt = "Une rose dans un grand pot, toute grise et penchée, les feuilles qui craquent. Sur l'écriteau, de la main de Firmin : « Rose de lune. J'ai tout essayé. — F. B. »"
		"foudre":
			txt = "Sur la main courante du balcon, une tige de cuivre torsadée porte une sphère de verre cerclée de cuivre." + (" Dedans, l'orage tourne sans fin." if resolue(s) else " Elle est vide et froide, comme si elle attendait quelque chose du ciel.")
		"lumiere":
			txt = "La grande table ronde du Conseil, et son étoile d'or incrustée." + (" Les lettres d'or s'y lisent encore, à peine, quand on sait où regarder." if resolue(s) else " Le bois est lisse, mais on dirait qu'il y a quelque chose d'écrit dessous, trop pâle pour être lu à la lumière des bougies.")
	_dire(txt + ("" if resolue(s) else _manque(s)), 9.0)


func examiner_vasque(i: int) -> void:
	var v: Array = VASQUES[i]
	var txt: String = "Une vasque de bronze sur son socle. Sur le socle, un signe d'or : %s — %s." % [str(v[2]), str(v[1])]
	if resolue("feu"):
		txt += " Elle brûle, et sa flamme se penche vers la Tour des Sortilèges."
	elif (vasques[i]["feu"] as Node3D).visible:
		txt += " Elle brûle."
	else:
		txt += " Les braises sont froides. Une étincelle n'y suffirait pas." + _manque("feu")
	_dire(txt, 8.0)


## Une boule de feu dans une vasque
func allumer_vasque(i: int) -> void:
	if resolue("feu") or suite.has(i):
		return
	suite.append(i)
	(vasques[i]["feu"] as Node3D).visible = true
	_sfx("brasero", monde(vasques[i]["haut"]))
	# le bon ordre : le levant, midi, le couchant, la nuit (0, 1, 2, 3)
	var bon: bool = true
	for k in range(suite.size()):
		if int(suite[k]) != k:
			bon = false
	if not bon:
		_dire("La vasque de %s s'allume… puis toutes les flammes vacillent et s'éteignent d'un coup, avec un soupir de fumée. Ce n'était pas le bon ordre." % str(VASQUES[i][1]), 7.0)
		_sfx("bougies_soufflees", monde(VASQUES_C + Vector3(0, 1.2, 0)))
		var me = self
		get_tree().create_timer(0.6).timeout.connect(func(): me._eteindre_vasques())
		suite = []
		return
	if suite.size() >= 4:
		suite = []
		resoudre("feu")
	else:
		_dire("La vasque de %s s'allume. (%d / 4)" % [str(VASQUES[i][1]), suite.size()], 4.0)


func _eteindre_vasques() -> void:
	if resolue("feu"):
		return
	for i in range(vasques.size()):
		if not suite.has(i):
			(vasques[i]["feu"] as Node3D).visible = false


## Le Gel sur la gargouille : l'eau se fige, la niche se découvre (quarante secondes)
func geler() -> void:
	if resolue("gel"):
		return
	var nouveau: bool = gel_t <= 0.0
	gel_t = FONTAINE_GEL
	appliquer()
	_sfx("glace_craque", monde(FONTAINE + Vector3(0.9, 1.2, 0)))
	if nouveau:
		_dire("Le rideau d'eau se fige, se fendille… et tombe en éclats dans le bassin gelé. La gargouille a un glaçon dans la gueule. Derrière, la niche est à découvert ! Vite : la glace ne tiendra pas.", 7.0)


func niche() -> void:
	if resolue("gel"):
		_dire("La fontaine à la gargouille. La niche est vide : la plaque d'argent est partie rejoindre l'étoile.", 6.0)
		return
	if gel_t > 0.0:
		_sfx("ramasse_gemme", monde(FONTAINE + Vector3(0.4, 1.2, 0)))
		resoudre("gel")
		return
	_dire("Une fontaine : une gargouille crache un rideau d'eau qui tombe dans un bassin. Derrière l'eau, une niche, et quelque chose qui brille d'argent. Tu tends la main : l'eau glacée la repousse si fort que tu recules." + _manque("gel"), 9.0)


## En haut de la colonne : le nid
func nid() -> void:
	if resolue("levitation"):
		return
	_sfx("ramasse_gemme", monde(COLONNE + Vector3(0, COLONNE_H + 0.2, 0)))
	_etincelles(COLONNE + Vector3(0, COLONNE_H + 0.3, 0), Color(1.0, 0.85, 0.4), 30)
	resoudre("levitation")


## La Télékinésie a fait venir le rubis (il est dans le sac)
func _rubis() -> void:
	var inv: Node = _inv()
	if inv == null or resolue("telekinesie"):
		return
	if bool((inv.taken as Dictionary).has(rubis_uid)):
		resoudre("telekinesie")
		return
	if not bool(main.get("game_started")):
		return
	for p in inv.pickups:
		if str(p["uid"]) == rubis_uid:
			return
	# le rubis sur sa coupe, au milieu de la volière
	inv.spawn_pickup(rubis_uid, "rubis", 1, monde(VOLIERE + Vector3(0, PERCHOIR_H + 0.05, 0)), 0.0)


func reveler_si(on: bool) -> void:
	if on:
		reveler()


## La Lumière ou la Lueur de lune près de la table : les lettres d'or
func reveler() -> void:
	if resolue("lumiere"):
		return
	_lettres_t = 0.0
	lettres.visible = true
	_sfx("sort_lumiere", monde(table_c))
	resoudre("lumiere")


## Le Soin près de la rose : elle se redresse
func guerir() -> void:
	if resolue("soin"):
		return
	_rose_t = 0.0
	_sfx("fleur_tourne", monde(SERRE_ROSE + Vector3(0, 1, 0)))
	_etincelles(SERRE_ROSE + Vector3(0, 1.0, 0), Color(0.6, 1.0, 0.7), 40)
	resoudre("soin")


## La Foudre sur la sphère
func foudroyer() -> void:
	if resolue("foudre"):
		return
	_sfx("tesla", monde(sphere_p))
	_etincelles(sphere_p, Color(0.6, 0.75, 1.0), 40)
	resoudre("foudre")


# =================================================================== chaque image

func _reveil() -> void:
	if main == null or chateau == null:
		return
	if monde(COUR).distance_to(_joueur()) < 450.0:
		_endormi.stop()
		set_process(true)


func _process(delta: float) -> void:
	if main == null:
		return
	_clock += delta
	# la gargouille dégèle
	if gel_t > 0.0:
		gel_t = maxf(gel_t - delta, 0.0)
		if gel_t <= 0.0:
			_sfx("eau_vanne", monde(FONTAINE + Vector3(0.9, 1.2, 0)))
			if not resolue("gel"):
				_dire("Crac ! Le glaçon saute de la gueule de la gargouille : l'eau coule de nouveau devant la niche.", 5.0)
			appliquer()
	# les lettres d'or : elles montent, brillent, puis s'effacent
	if _lettres_t >= 0.0:
		_lettres_t += delta
		var a: float = clampf(_lettres_t / 2.0, 0.0, 1.0) * (1.0 - clampf((_lettres_t - 14.0) / 3.0, 0.0, 1.0))
		lettres.modulate = Color(1.0, 0.82, 0.38, a)
		if _lettres_t > 17.0:
			_lettres_t = -1.0
			lettres.visible = false
	# la rose se redresse (quatre secondes)
	if _rose_t >= 0.0:
		_rose_t += delta
		_rose_etat(smoothstep(0.0, 4.0, _rose_t))
		if _rose_t > 4.0:
			_rose_t = -1.0
	# la colonne de lumière de la septième branche
	if _pilier_t >= 0.0 and pilier != null:
		_pilier_t += delta
		pilier.visible = _pilier_t < 7.0
		var pm: StandardMaterial3D = pilier.material_override
		pm.albedo_color.a = 0.35 * sin(clampf(_pilier_t / 7.0, 0.0, 1.0) * PI)
		if _pilier_t >= 7.0:
			_pilier_t = -1.0
	# la sphère d'orage palpite
	if sphere_mat != null and resolue("foudre"):
		sphere_mat.emission_energy_multiplier = 1.8 + 1.4 * absf(sin(_clock * 7.3) * sin(_clock * 2.1))
	_t += delta
	if _t < 0.5:
		return
	_t = 0.0
	if not _inscrit:
		_inscrire()
	_rubis()
	# loin du château : on dort
	if monde(COUR).distance_to(_joueur()) > 500.0 and gel_t <= 0.0 and _lettres_t < 0.0 and _rose_t < 0.0 and _pilier_t < 0.0:
		set_process(false)
		_endormi.start()


# =================================================================== Dame Sortelame : la conversation

func _id(action: String) -> String:
	return "q56:service:ome_" + action


func sujets(npc: Node) -> Array:
	var out: Array = []
	if str(npc.profile.get("id", "")) != QUI:
		return out
	var e: int = etape()
	if e < 0 and not rendue():
		if nombre() >= ORDRE.size():
			out.append({"id": _id("fin"), "label": "★ Les sept branches de l'étoile brillent, Dame Sortelame !"})
		else:
			out.append({"id": _id("offre"), "label": "★ L'étoile de la Salle des Cercles… pourquoi a-t-elle des runes au bout des branches ?"})
	elif e == 0:
		out.append({"id": _id("indice"), "label": "★ Un indice, pour les énigmes de l'étoile ?"})
	elif e == 1:
		out.append({"id": _id("fin"), "label": "★ Les sept branches de l'étoile brillent, Dame Sortelame !"})
	return out


func choisir(npc: Node, quoi: String) -> Dictionary:
	match quoi:
		"offre":
			if commencee():
				return {}
			st()["commencee"] = true
			if npc.get("brain") != null and npc.brain.has_method("_bond"):
				npc.brain._bond(3.0)
			if main != null and main.has_method("_show_message_v28"):
				main._show_message_v28("Nouvelle quête : " + TITRE)
			_sfx("ui_quete")
			_sync()
			var deja: String = "" if nombre() == 0 else " Je vois d'ici que vous en avez déjà allumé %d. Hm. Pas mal." % nombre()
			return {"texte": "Vous avez remarqué. Peu d'élèves regardent leurs pieds. Le cercle de ma salle a sept branches, une par sort qu'on apprend à Arcanelle, et au bout de chacune, une rune garde une énigme. Je les ai écrites moi-même, il y a longtemps, pour mes meilleurs élèves. Chaque énigme vous mènera quelque part dans le château, et ne s'y résout qu'avec un sortilège. Le bon. Posez le pied sur une rune, écoutez-la. Quand une énigme est résolue, sa branche s'allume. Les sept allumées… venez me voir. Et si un sort vous manque, les maîtres d'Arcanelle vous l'apprendront." + deja, "geste": "parle"}
		"indice":
			if etape() != 0:
				return {}
			for s in ORDRE:
				if not resolue(s):
					var sait: String = "" if _sait(s) else " Vous ne savez pas encore lancer ce sort ? %s l'enseigne, à Arcanelle." % str(MAITRES[s]).capitalize()
					return {"texte": "L'énigme de la branche %s, alors. %s%s" % [_branche(s), str(INDICES[s]), sait], "geste": "parle"}
			return {}
		"fin":
			if nombre() < ORDRE.size() or rendue():
				return {}
			return _finir(npc)
	return {}


func _branche(s: String) -> String:
	return {"lumiere": "du soleil", "feu": "de la flamme", "gel": "du flocon", "levitation": "de la flèche qui monte",
		"telekinesie": "de l'objet qu'on appelle", "soin": "du cœur", "foudre": "de l'éclair"}.get(s, "")


func _finir(npc: Node) -> Dictionary:
	var inv: Node = _inv()
	if inv != null and inv.has_method("can_accept") and not bool(inv.can_accept(RECOMPENSE)):
		return {"texte": "Votre sac déborde. Faites-y de la place : j'ai quelque chose pour vous.", "geste": "parle"}
	st()["commencee"] = true
	st()["rendue"] = true
	var pr: Variant = main.get("progression_v63") if main != null else null
	var xp: String = ""
	if pr != null and pr.has_method("quest_xp"):
		xp = "  (+%d XP)" % int(pr.quest_xp("om_enigmes", 7))
	if pr != null and pr.has_method("on_quest"):
		pr.on_quest("om_enigmes", 7)
	if main != null and main.has_method("_show_message_v28"):
		main._show_message_v28("Quête accomplie : " + TITRE + xp)
	if main != null and main.has_method("jingle"):
		main.jingle("victoire")
	if npc != null and npc.get("brain") != null and npc.brain.has_method("_bond"):
		npc.brain._bond(12.0)
	var j: Variant = main.get("journal_v56") if main != null else null
	var now: float = float(j._now()) if j != null and j.has_method("_now") else 0.0
	Societe.noter("quete", QUI, now, {"titre": TITRE})
	_sync()
	return {"texte": "Les sept ? Je l'ai senti. Toute ma tour a frémi, et l'étoile s'est mise à briller d'or : personne ne l'avait vue ainsi depuis trente ans. Les vasques, la gargouille, la chouette, la volière, la rose de Firmin, ma sphère d'orage, et la table de ces messieurs du Conseil… Vous n'avez pas seulement appris des sorts, vous avez appris où les dire. C'est toute la différence entre un sorcier et un pétard. Tenez : sept pièces d'or, une par branche, et deux potions de magie. Vous en aurez besoin. En garde.", "geste": "salut", "donner": RECOMPENSE}


## Le carnet : Dame Sortelame porte « Les Sept Énigmes de l'Étoile »
func _sync() -> void:
	var n: Node = _npc(QUI)
	if n == null or not (n.get("profile") is Dictionary) or n.get("brain") == null:
		return
	var pr: Dictionary = n.profile
	var e: int = etape()
	if e < 0 and nombre() == 0:
		return
	pr["quete"] = {"sujet": TITRE, "objets": {objectif(): 1}, "note": "m'a parlé des énigmes de l'étoile",
		"souvenir": "Les sept branches de l'étoile brillent d'or.", "affinite": 0.0}
	var rep: Dictionary = pr.get("repliques", {})
	var rappel: String = "Les runes au bout des branches de l'étoile. Écoutez-les. Puis le bon sort, au bon endroit." if e <= 0 else "Les sept ? Venez me le dire, alors."
	rep["quete_manque"] = [{"t": rappel, "si": {}}]
	rep["quete_fin"] = [{"t": "L'étoile brille encore. Mes élèves la regardent bouche bée. Je leur dis que c'est vous. Ils ne me croient pas.", "si": {}}]
	pr["repliques"] = rep
	n.brain.memoire["quete"] = "" if e < 0 else ("finie" if e >= 2 else "demandee")


func apres_chargement() -> void:
	suite = []
	gel_t = 0.0
	_lettres_t = -1.0
	_rose_t = -1.0
	_pilier_t = -1.0
	appliquer()
	_sync()
	set_process(true)
