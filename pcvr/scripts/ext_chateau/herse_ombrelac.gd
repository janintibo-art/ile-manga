extends "res://scripts/ext_chateau/interieurs_ombrelac.gd"
## Extension « Le Château d'Ombrelac » (v22) : la Chambre de la Herse, la pièce cachée au-dessus de la Porte
## du Viaduc.
##  - Le châtelet entre les deux grosses tours de la porte n'est plus plein (chateau_ombrelac.gd, _porte) : au-
##    dessus de la voûte du passage, la chambre où Barthélemy Herse, le premier portier de l'Académie, vivait
##    avec sa fille Lisette, à côté du treuil de la herse. Le Grand Hiver a gelé la herse à mi-hauteur ; la
##    chambre a été murée, et oubliée.
##  - Dans le passage, au mur ouest : l'axe du treuil, carré au bout. La manivelle (dans le coffre aux rechanges
##    de Maître Rouage, mains_ombrelac.gd la fabrique) s'y emmanche (E, l'objet dans la main) ; on la tourne
##    (E, six tours) : la herse remonte tout en haut, et son sommet libère le loquet de l'assommoir. La trappe
##    de la voûte tombe, une échelle de corde se déroule. On monte (E : un fondu au noir), on redescend.
##  - Dedans : le treuil (le tambour, la grande roue, les chaînes qui tiennent la herse ; on la voit monter par
##    sa fente), le lit de Barthélemy, le berceau de Lisette (E : il se balance), la table et la boîte à musique
##    (E : on la remonte, la petite danseuse tourne, la berceuse joue ; à la fin, un tiroir secret s'ouvre : la
##    lettre de Barthélemy), le dessin de Lisette, le trousseau de clés, le manteau, le coffre (coffres_ombrelac.gd :
##    « herse »), quatre meurtrières.
##  - Les bougies sont « froides » (lumieres_ombrelac.gd) : éteintes depuis cent vingt ans, seul un bougeoir
##    allumé les rallume. Le jour, un peu de lumière passe par les meurtrières.
## La quête qui y mène : berceuse_ombrelac.gd. L'état : ombrelac.state["herse"].
## Repère : celui du château (ce nœud est un enfant du château).

# =================================================================== les mesures (repère château)

const PORTE_Z := 74.0                 # le milieu du passage de la Porte du Viaduc
const PASSAGE_HX := 3.5               # le passage : x de -3.5 à 3.5
const VOUTE := 10.0                   # la voûte du passage (le dessous du plancher de la chambre)
const BLOC := Vector3(13.0, 12.0, 14.0)   # le châtelet (de 10 à 22 m de haut)
const CH_X := 3.3                     # la chambre : x de -3.3 à 3.3
const CH_Z0 := 68.2                   # … z de 68,2 (côté cour) à 79,8 (côté viaduc)
const CH_Z1 := 79.8
const CH_SOL := 10.6                  # son plancher
const CH_PLAFOND := 17.0              # son plafond
const FENTE_Z := 71.0                 # la fente de la herse (la herse est à 3 m du milieu, côté cour)
const FENTE_DZ := 0.2
const FENTE_X := 3.6
const TROU := Vector3(0.0, 0.0, 76.2) # l'assommoir : le trou dans la voûte (1,2 m de côté), sa trappe, l'échelle
const TROU_D := 0.6
const MEURTRIERES := [-2.4, 2.4]      # les meurtrières (x), sur les deux longs murs
const MEURT := Vector3(0.22, 12.4, 14.0)  # leur largeur, leur bas, leur haut
const LEVEE := 3.3                    # m : la herse remonte de tant (le bas des pointes de 6,5 m à 9,8 m)
const TOURS := 6                      # les tours de manivelle
const AXE := Vector3(-3.5, 1.3, 70.2) # l'axe du treuil, au mur ouest du passage
const TAMBOUR := Vector3(0.0, 14.4, 71.0)
const TAMBOUR_R := 0.42
const BOITE := Vector3(-2.62, 0.0, 77.55)  # la boîte à musique (sur la table), x, z
const TABLE := Vector3(-2.55, 0.0, 77.4)
const TABLE_H := 0.78
const LIT := Vector3(2.72, 0.0, 78.25)
const BERCEAU := Vector3(1.25, 0.0, 79.05)
const COFFRE := Vector3(2.72, 0.0, 76.6)
const ARRIVEE := Vector3(0.0, 0.0, 77.55)  # en haut de l'échelle (au plancher de la chambre)
const DEPART := Vector3(0.0, 0.0, 77.45)   # en bas (au sol du passage)

## Les textes
const TXT_AXE := "Dans le mur du passage, un gros axe de fer sort de la pierre, carré au bout, mangé de rouille. Il monte vers la voûte par une rainure. Il manque quelque chose pour le tourner : une manivelle."
const TXT_TREUIL := "Le treuil de la herse : un tambour de chêne cerclé de fer, gros comme un tonneau, et la grande roue à rayons. Les chaînes descendent par la fente du plancher et tiennent la herse. Sur la roue, gravé au couteau : « B. H. — elle monte, elle descend, et moi je veille. »"
const TXT_DESSIN := "Un dessin au fusain, presque effacé, dans un cadre de chêne : une petite fille qui tient une lanterne plus grande qu'elle, sur le viaduc. Dessous, d'une écriture appliquée : « Lisette, six ans, le soir où elle a allumé les quatorze lanternes toute seule. »"
const TXT_CLES := "Le trousseau de Barthélemy, pendu à son clou : la clé de la herse, celle de la poterne, celle de la cave… et une toute petite, en laiton, avec une étiquette : « boîte à musique — ne pas perdre ! »"
const TXT_MANTEAU := "Un manteau de portier, bleu de l'Aube passé, avec ses boutons de cuivre. Dans la poche, un sifflet et un biscuit qui a cent vingt ans. Tu le laisses où il est."
const TXT_LIT := "Le lit de Barthélemy : étroit, bien bordé, comme si le portier allait rentrer de sa ronde. Une couverture de laine, un oreiller, et sur l'oreiller la poussière d'un siècle."
const TXT_BERCEAU := ["Tu berces le berceau. Il grince doucement, d'avant en arrière, comme s'il se souvenait.",
	"Le berceau se balance. Dedans, une couverture brodée de petites lanternes, et un hochet de bois en forme de clé.",
	"Tu fredonnes sans y penser, en le berçant. Tiens… c'est l'air de la boîte à musique."]
const TXT_ARRIVEE := "La Chambre de la Herse. Il fait froid, ça sent la vieille poussière et le bois. Personne n'est monté ici depuis cent vingt ans : tout est resté comme le jour où l'on a muré la porte."
const TXT_ARRIVEE_NOIR := " Il fait bien sombre. Les bougies de Barthélemy n'ont plus brûlé depuis : un claquement de doigts n'y suffira pas, il faudrait un bougeoir allumé."
const LETTRE := "LA LETTRE DE BARTHÉLEMY, pliée en quatre dans le tiroir secret de la boîte : « À ma Lisette. Le Grand Hiver a pris la herse : elle ne monte plus, elle ne descend plus. Le Recteur dit qu'il fait trop froid ici pour une petite fille, que nous logerons en bas, et que l'on murera la chambre. Je te laisse ta boîte à musique. Dame Brumevent l'a enchantée : chaque nuit, elle jouera ta berceuse, jusqu'à ce que quelqu'un monte la remonter et l'entende pour toi. Alors, elle pourra se taire. Dors bien, ma lanterne. Ton papa, qui garde la porte. — Barthélemy Herse, premier portier de l'Académie. »"
const LETTRE_RELIRE := "La lettre de Barthélemy, que tu as remise dans le tiroir de la boîte : « … chaque nuit, elle jouera ta berceuse, jusqu'à ce que quelqu'un monte la remonter et l'entende pour toi. Dors bien, ma lanterne. »"

var main: Node
var ombrelac: Node
var chateau: Node3D
var om_objets: Node
var herse: Node3D                      # la herse (elle monte et descend)
var chaines: Array = []                # les deux chaînes (Node3D : de la herse au tambour)
var col_herse: StaticBody3D            # (la herse, dans la chambre : on ne passe pas au travers)
var tambour: Node3D
var roue: Node3D
var trappe: Node3D                     # la trappe de l'assommoir (sa charnière)
var echelle: Node3D                    # l'échelle de corde (son haut ; elle se déroule vers le bas)
var manivelle: Node3D                  # la manivelle emmanchée sur l'axe (cachée tant qu'elle n'y est pas)
var boite: Node3D                      # la boîte à musique
var couvercle: Node3D
var danseuse: Node3D
var cle: Node3D
var tiroir: Node3D
var berceau: Node3D
var lumiere_jour: OmniLight3D          # le peu de jour qui passe par les meurtrières
var sonde_h: ReflectionProbe
var quete: Node                        # (berceuse_ombrelac.gd) prévenue de ce qui se passe
var _levee: float = 0.0                # là où est la herse (0 : à mi-hauteur, comme depuis le Grand Hiver ; 1 : en haut)
var _trappe_t: float = 0.0             # 0 fermée … 1 ouverte
var _echelle_t: float = 0.0            # 0 roulée … 1 déroulée
var _manivelle_a: float = 0.0          # l'angle de la manivelle
var _tourne: float = 0.0               # s : la manivelle tourne encore
var jeu: float = -1.0                  # s : la boîte joue depuis… (-1 : elle ne joue pas)
var _berce: float = -1.0               # s : le berceau se balance depuis…
var _tiroir_t: float = 0.0
var _couvercle_t: float = 0.0
var _busy: bool = false
var _t_son: float = 0.0
var _rng := RandomNumberGenerator.new()


# =================================================================== construire

func build(the_main: Node, the_ombrelac: Node, the_chateau: Node3D, the_objets: Node) -> void:
	main = the_main
	ombrelac = the_ombrelac
	chateau = the_chateau
	om_objets = the_objets
	name = "Ombrelac_herse"
	piece = "chambre_herse"
	_rng.seed = 2222
	var k := Kit.new()
	_chambre(k)
	_treuil(k)
	_meubles(k)
	_passage(k)
	var mi: MeshInstance3D = k.commit("Ombrelac_chambre_herse")
	mi.visibility_range_end = 160.0
	add_child(mi)
	if not k.shapes.is_empty():
		add_child(k.body("Ombrelac_chambre_herse_col"))
	_herse()
	_chaines()
	_trappe()
	_echelle()
	_manivelle()
	_boite()
	_berceau()
	_lumieres_chambre()
	_objets()
	appliquer()


func _xf() -> Transform3D:
	return chateau.global_transform if chateau.is_inside_tree() else chateau.transform


func monde(p: Vector3) -> Vector3:
	return _xf() * p


## (lumieres_ombrelac.gd) les flammes de la chambre sont froides : seul un bougeoir les rallume
func flamme_froide(l: Vector3) -> bool:
	return dans_chambre(l)


## Un point (repère château) dans la Chambre de la Herse
static func dans_chambre(l: Vector3) -> bool:
	return absf(l.x) < CH_X + 0.05 and l.z > CH_Z0 - 0.05 and l.z < CH_Z1 + 0.05 and l.y > CH_SOL - 0.6 and l.y < CH_PLAFOND + 0.2


## Un point (repère château) dans le passage de la porte, sous la chambre
static func dans_passage(l: Vector3) -> bool:
	return absf(l.x) < PASSAGE_HX + 0.2 and absf(l.z - PORTE_Z) < 7.5 and l.y > -1.0 and l.y < VOUTE - 0.5


# =================================================================== le châtelet creux (appelé par chateau_ombrelac.gd)

## Le châtelet au-dessus du passage, creux : le plancher (troué par la fente de la herse et par l'assommoir),
## les murs (et leurs meurtrières), le plafond. k : le Kit du château ; « at » : son repère (le château).
static func chatelet(k: RefCounted, z: float) -> void:
	var hx: float = BLOC.x * 0.5
	var z0: float = z - BLOC.z * 0.5
	var z1: float = z + BLOC.z * 0.5
	var ep: float = CH_SOL - VOUTE
	var fz0: float = FENTE_Z - FENTE_DZ
	var fz1: float = FENTE_Z + FENTE_DZ
	var tz0: float = TROU.z - TROU_D
	var tz1: float = TROU.z + TROU_D
	# le plancher (le dessous : la voûte du passage)
	_pave(k, "pierre", -hx, hx, z0, fz0, VOUTE, ep)
	_pave(k, "pierre", -hx, -FENTE_X, fz0, fz1, VOUTE, ep)
	_pave(k, "pierre", FENTE_X, hx, fz0, fz1, VOUTE, ep)
	_pave(k, "pierre", -hx, hx, fz1, tz0, VOUTE, ep)
	_pave(k, "pierre", -hx, -TROU_D, tz0, tz1, VOUTE, ep)
	_pave(k, "pierre", TROU_D, hx, tz0, tz1, VOUTE, ep)
	_pave(k, "pierre", -hx, hx, tz1, z1, VOUTE, ep)
	# les murs de côté (dans les grosses tours) et le plafond
	var haut: float = VOUTE + BLOC.y
	_pave(k, "pierre", -hx, -CH_X, CH_Z0, CH_Z1, CH_SOL, haut - CH_SOL)
	_pave(k, "pierre", CH_X, hx, CH_Z0, CH_Z1, CH_SOL, haut - CH_SOL)
	_pave(k, "pierre", -CH_X, CH_X, CH_Z0, CH_Z1, CH_PLAFOND, haut - CH_PLAFOND)
	# les deux longs murs (côté cour, côté viaduc), percés de deux meurtrières chacun
	for e in [[z0, CH_Z0], [CH_Z1, z1]]:
		var a: float = float(e[0])
		var b: float = float(e[1])
		var xs: Array = [-hx]
		for mx in MEURTRIERES:
			xs.append(float(mx) - MEURT.x * 0.5)
			xs.append(float(mx) + MEURT.x * 0.5)
		xs.append(hx)
		for i in range(0, xs.size(), 2):
			_pave(k, "pierre", float(xs[i]), float(xs[i + 1]), a, b, CH_SOL, haut - CH_SOL)
		for mx2 in MEURTRIERES:
			var m0: float = float(mx2) - MEURT.x * 0.5
			var m1: float = float(mx2) + MEURT.x * 0.5
			_pave(k, "pierre", m0, m1, a, b, CH_SOL, MEURT.y - CH_SOL)
			_pave(k, "pierre", m0, m1, a, b, MEURT.z, haut - MEURT.z)


## Un pavé de pierre (avec sa collision) : x de x0 à x1, z de z0 à z1, du bas y sur une hauteur h
static func _pave(k: RefCounted, m: String, x0: float, x1: float, z0: float, z1: float, y: float, h: float) -> void:
	if x1 - x0 < 0.01 or z1 - z0 < 0.01 or h < 0.01:
		return
	k.box(m, Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, y, (z0 + z1) * 0.5)), Vector3(x1 - x0, h, z1 - z0), true)


## La herse, à mi-hauteur depuis le Grand Hiver (le bas des pointes à 6,5 m) : ses barreaux, ses traverses ;
## à part (elle monte), le même dessin qu'avant la v22
static func dessin_herse(k: RefCounted) -> void:
	var w: float = PASSAGE_HX * 2.0
	var z: float = PORTE_Z - 3.0
	for i in range(7):
		var x: float = -w * 0.5 + 0.5 + i * (w - 1.0) / 6.0
		k.box("fer", Transform3D(Basis.IDENTITY, Vector3(x, 6.5, z)), Vector3(0.18, VOUTE - 6.5, 0.18))
	for j in range(3):
		k.box("fer", Transform3D(Basis.IDENTITY, Vector3(0, 7.0 + j * 1.2, z)), Vector3(w, 0.16, 0.16))


# =================================================================== la chambre

func _chambre(k: RefCounted) -> void:
	var y0: float = CH_SOL
	var y1: float = CH_PLAFOND
	var e: float = 0.01
	# le parement du dedans (la pierre des intérieurs), un centimètre devant la maçonnerie du châtelet
	k.quad("pierre_int", Transform3D.IDENTITY, Vector3(-CH_X + e, y0, CH_Z1), Vector3(-CH_X + e, y0, CH_Z0), Vector3(-CH_X + e, y1, CH_Z0), Vector3(-CH_X + e, y1, CH_Z1), Vector3.RIGHT,
		Vector2(CH_Z1, y0) * 0.5, Vector2(CH_Z0, y0) * 0.5, Vector2(CH_Z0, y1) * 0.5, Vector2(CH_Z1, y1) * 0.5)
	k.quad("pierre_int", Transform3D.IDENTITY, Vector3(CH_X - e, y0, CH_Z0), Vector3(CH_X - e, y0, CH_Z1), Vector3(CH_X - e, y1, CH_Z1), Vector3(CH_X - e, y1, CH_Z0), Vector3.LEFT,
		Vector2(CH_Z0, y0) * 0.5, Vector2(CH_Z1, y0) * 0.5, Vector2(CH_Z1, y1) * 0.5, Vector2(CH_Z0, y1) * 0.5)
	for zz in [[CH_Z0 + e, Vector3.BACK], [CH_Z1 - e, Vector3.FORWARD]]:
		var zw: float = float(zz[0])
		var n: Vector3 = zz[1]
		var xs: Array = [-CH_X]
		for mx in MEURTRIERES:
			xs.append(float(mx) - MEURT.x * 0.5)
			xs.append(float(mx) + MEURT.x * 0.5)
		xs.append(CH_X)
		for i in range(0, xs.size(), 2):
			_mur(k, float(xs[i]), float(xs[i + 1]), zw, y0, y1, n)
		for mx2 in MEURTRIERES:
			_mur(k, float(mx2) - MEURT.x * 0.5, float(mx2) + MEURT.x * 0.5, zw, y0, MEURT.y, n)
			_mur(k, float(mx2) - MEURT.x * 0.5, float(mx2) + MEURT.x * 0.5, zw, MEURT.z, y1, n)
			# l'appui de la meurtrière, en pente
			k.quad("pierre_claire", Transform3D.IDENTITY, Vector3(float(mx2) - 0.3, MEURT.y - 0.25, zw + n.z * 0.02), Vector3(float(mx2) + 0.3, MEURT.y - 0.25, zw + n.z * 0.02),
				Vector3(float(mx2) + 0.11, MEURT.y, zw - n.z * 0.4), Vector3(float(mx2) - 0.11, MEURT.y, zw - n.z * 0.4), Vector3(0, 1, 0) + n * 0.5)
	# le plancher de planches (sauf la fente et l'assommoir), au-dessus de la pierre
	var yp: float = y0 + 0.015
	var fz0: float = FENTE_Z - FENTE_DZ
	var fz1: float = FENTE_Z + FENTE_DZ
	var tz0: float = TROU.z - TROU_D
	var tz1: float = TROU.z + TROU_D
	for r in [[-CH_X, CH_X, CH_Z0, fz0], [-CH_X, CH_X, fz1, tz0], [-CH_X, -TROU_D, tz0, tz1], [TROU_D, CH_X, tz0, tz1], [-CH_X, CH_X, tz1, CH_Z1]]:
		var a := Vector3(float(r[0]), yp, float(r[2]))
		var b := Vector3(float(r[1]), yp, float(r[3]))
		k.quad("parquet", Transform3D.IDENTITY, Vector3(a.x, yp, b.z), Vector3(b.x, yp, b.z), Vector3(b.x, yp, a.z), Vector3(a.x, yp, a.z), Vector3.UP,
			Vector2(a.x, b.z), Vector2(b.x, b.z), Vector2(b.x, a.z), Vector2(a.x, a.z))
	# la fente de la herse : ses lèvres de pierre, et sa collision (on marche dessus sans y glisser le pied)
	for s in [-1.0, 1.0]:
		k.box("pierre_claire", Transform3D(Basis.IDENTITY, Vector3(0, y0, FENTE_Z + s * (FENTE_DZ + 0.06))), Vector3(CH_X * 2.0, 0.06, 0.12))
	var cs := BoxShape3D.new()
	cs.size = Vector3(CH_X * 2.0, 0.05, FENTE_DZ * 2.0)
	k.shapes.append([cs, Transform3D(Basis.IDENTITY, Vector3(0, y0 - 0.025, FENTE_Z))])
	# le trou de l'assommoir : son cadre de chêne, la rambarde tout autour (on redescend par l'échelle, avec E)
	var tc: Vector3 = Vector3(TROU.x, y0, TROU.z)
	for s2 in [-1.0, 1.0]:
		k.box("chene", Transform3D(Basis.IDENTITY, tc + Vector3(0, 0, s2 * (TROU_D + 0.07))), Vector3(TROU_D * 2.0 + 0.28, 0.06, 0.14))
		k.box("chene", Transform3D(Basis.IDENTITY, tc + Vector3(s2 * (TROU_D + 0.07), 0, 0)), Vector3(0.14, 0.06, TROU_D * 2.0))
	var rd: float = TROU_D + 0.15
	for cx in [-rd, rd]:
		for cz in [-rd, rd]:
			k.box("chene", Transform3D(Basis.IDENTITY, tc + Vector3(cx, 0, cz)), Vector3(0.08, 1.0, 0.08))
	for s3 in [-1.0, 1.0]:
		for hy in [0.5, 0.95]:
			k.box("chene", Transform3D(Basis.IDENTITY, tc + Vector3(0, hy, s3 * rd)), Vector3(rd * 2.0, 0.05, 0.05))
			k.box("chene", Transform3D(Basis.IDENTITY, tc + Vector3(s3 * rd, hy, 0)), Vector3(0.05, 0.05, rd * 2.0))
		var c1 := BoxShape3D.new()
		c1.size = Vector3(rd * 2.0 + 0.08, 1.0, 0.08)
		k.shapes.append([c1, Transform3D(Basis.IDENTITY, tc + Vector3(0, 0.5, s3 * rd))])
		var c2 := BoxShape3D.new()
		c2.size = Vector3(0.08, 1.0, rd * 2.0 + 0.08)
		k.shapes.append([c2, Transform3D(Basis.IDENTITY, tc + Vector3(s3 * rd, 0.5, 0))])
	# le plafond : des planches sur de grosses poutres
	k.quad("chene", Transform3D.IDENTITY, Vector3(-CH_X, y1 - e, CH_Z0), Vector3(CH_X, y1 - e, CH_Z0), Vector3(CH_X, y1 - e, CH_Z1), Vector3(-CH_X, y1 - e, CH_Z1), Vector3.DOWN,
		Vector2(-CH_X, CH_Z0), Vector2(CH_X, CH_Z0), Vector2(CH_X, CH_Z1), Vector2(-CH_X, CH_Z1))
	var nb: int = 6
	for i2 in range(nb):
		var zb: float = lerpf(CH_Z0 + 0.6, CH_Z1 - 0.6, float(i2) / (nb - 1))
		k.box("chene", Transform3D(Basis.IDENTITY, Vector3(0, y1 - 0.3, zb)), Vector3(CH_X * 2.0, 0.3, 0.26))
		for s4 in [-1.0, 1.0]:
			_poutre(k, "chene", Vector3(s4 * (CH_X - 0.02), y1 - 1.1, zb), Vector3(s4 * (CH_X - 0.62), y1 - 0.3, zb), 0.16, Vector3.BACK)
	# les toiles d'araignée, dans les coins du plafond
	for cn in [[-1.0, CH_Z0], [1.0, CH_Z0], [-1.0, CH_Z1], [1.0, CH_Z1], [1.0, 74.4]]:
		var sx: float = float(cn[0])
		var cz2: float = float(cn[1])
		var sz: float = 1.0 if cz2 < 74.0 else -1.0
		if absf(cz2 - 74.4) < 0.1:
			sz = 0.0
		var p0 := Vector3(sx * (CH_X - 0.02), y1 - 0.62, cz2 + sz * 0.02)
		var p1 := Vector3(sx * (CH_X - 0.02 - 0.7), y1 - 0.62, cz2 + sz * 0.02)
		var p2 := Vector3(sx * (CH_X - 0.02), y1 - 0.62, cz2 + (sz if sz != 0.0 else 1.0) * 0.7)
		var top := Vector3(sx * (CH_X - 0.1), y1 - 0.65, cz2 + (sz if sz != 0.0 else 1.0) * 0.1)
		k.tri("toile", Transform3D.IDENTITY, top, p1 - Vector3(0, 0.25, 0), p2 - Vector3(0, 0.25, 0), Vector3.DOWN)
		k.tri("toile", Transform3D.IDENTITY, p0 + Vector3(0, 0.1, 0), p1 - Vector3(0, 0.25, 0), top, Vector3.DOWN)


## Un pan du parement du dedans (x de x0 à x1, sur le mur z = zw, de y0 à y1), tourné vers n
func _mur(k: RefCounted, x0: float, x1: float, zw: float, y0: float, y1: float, n: Vector3) -> void:
	if x1 - x0 < 0.01 or y1 - y0 < 0.01:
		return
	if n.z > 0.0:
		k.quad("pierre_int", Transform3D.IDENTITY, Vector3(x0, y0, zw), Vector3(x1, y0, zw), Vector3(x1, y1, zw), Vector3(x0, y1, zw), n,
			Vector2(x0, y0) * 0.5, Vector2(x1, y0) * 0.5, Vector2(x1, y1) * 0.5, Vector2(x0, y1) * 0.5)
	else:
		k.quad("pierre_int", Transform3D.IDENTITY, Vector3(x1, y0, zw), Vector3(x0, y0, zw), Vector3(x0, y1, zw), Vector3(x1, y1, zw), n,
			Vector2(x1, y0) * 0.5, Vector2(x0, y0) * 0.5, Vector2(x0, y1) * 0.5, Vector2(x1, y1) * 0.5)


# =================================================================== le treuil

func _treuil(k: RefCounted) -> void:
	var c: Vector3 = TAMBOUR
	# les deux chevalets (en A), de chaque côté du tambour
	for s in [-1.0, 1.0]:
		var x: float = s * 2.85
		for dz in [-0.62, 0.62]:
			_poutre(k, "chene", Vector3(x, CH_SOL, c.z + dz), Vector3(x, c.y + 0.05, c.z + dz * 0.12), 0.14, Vector3.RIGHT)
		_poutre(k, "chene", Vector3(x, CH_SOL + 1.6, c.z - 0.47), Vector3(x, CH_SOL + 1.6, c.z + 0.47), 0.1, Vector3.RIGHT)
		k.box("chene", Transform3D(Basis.IDENTITY, Vector3(x, CH_SOL, c.z)), Vector3(0.2, 0.12, 1.5), true)
		k.cyl("fer", Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(x + 0.12, c.y, c.z)), 0.1, 0.1, 0.24, 10)
	# le tambour et la grande roue tournent (à part)
	tambour = Node3D.new()
	tambour.name = "Tambour"
	tambour.position = c
	add_child(tambour)
	var kt := Kit.new()
	kt.cyl("chene", Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(2.6, 0, 0)), TAMBOUR_R, TAMBOUR_R, 5.2, 16)
	for xr in [-2.45, -1.6, 0.0, 1.6, 2.45]:
		kt.cyl("fer", Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(xr + 0.04, 0, 0)), TAMBOUR_R + 0.015, TAMBOUR_R + 0.015, 0.08, 16, false)
	kt.cyl("fer", Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(3.2, 0, 0)), 0.07, 0.07, 6.4, 8)
	var mt: MeshInstance3D = kt.commit("Tambour_maillage")
	mt.visibility_range_end = 80.0
	tambour.add_child(mt)
	roue = Node3D.new()
	roue.name = "Roue"
	roue.position = c + Vector3(3.08, 0, 0)
	add_child(roue)
	var kr := Kit.new()
	var r: float = 1.05
	var n: int = 16
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		_poutre(kr, "chene", Vector3(0, cos(a0) * r, sin(a0) * r), Vector3(0, cos(a1) * r, sin(a1) * r), 0.1, Vector3.RIGHT)
	for i2 in range(8):
		var a2: float = TAU * i2 / 8.0
		_poutre(kr, "chene", Vector3.ZERO, Vector3(0, cos(a2) * (r - 0.04), sin(a2) * (r - 0.04)), 0.07, Vector3.RIGHT)
		# les poignées des rayons, au bout
		_poutre(kr, "bois", Vector3(0, cos(a2) * r, sin(a2) * r), Vector3(0, cos(a2) * (r + 0.22), sin(a2) * (r + 0.22)), 0.05, Vector3.RIGHT)
	kr.cyl("fer", Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.08, 0, 0)), 0.14, 0.14, 0.16, 10)
	var mr: MeshInstance3D = kr.commit("Roue_maillage")
	mr.visibility_range_end = 80.0
	roue.add_child(mr)
	_objet_h("treuil", Vector3(1.0, CH_SOL, c.z + 1.4), func(): return "regarder le treuil", func(): _dire(TXT_TREUIL, 9.0), 1.3)


# =================================================================== les meubles

func _meubles(k: RefCounted) -> void:
	var y: float = CH_SOL
	# le lit de Barthélemy, contre le mur est
	var lt := Transform3D(Basis.IDENTITY, Vector3(LIT.x, y, LIT.z))
	for ex in [-0.45, 0.45]:
		for ez in [-1.0, 1.0]:
			k.box("chene", lt * Transform3D(Basis.IDENTITY, Vector3(ex, 0, ez)), Vector3(0.08, 0.5 if ez > 0.0 else 0.85, 0.08))
	k.box("chene", lt * Transform3D(Basis.IDENTITY, Vector3(0, 0.22, 0)), Vector3(0.98, 0.14, 2.06), true)
	k.box("drap", lt * Transform3D(Basis.IDENTITY, Vector3(0, 0.36, 0)), Vector3(0.9, 0.12, 1.96))
	k.box("velours_vert", lt * Transform3D(Basis.IDENTITY, Vector3(0, 0.48, 0.25)), Vector3(0.96, 0.05, 1.4))
	for ex2 in [-1.0, 1.0]:
		k.box("velours_vert", lt * Transform3D(Basis.IDENTITY, Vector3(ex2 * 0.48, 0.24, 0.25)), Vector3(0.03, 0.27, 1.4))
	k.cyl("drap", Transform3D(Basis(Vector3.BACK, PI * 0.5), lt * Vector3(0.36, 0.55, -0.78)), 0.09, 0.09, 0.72, 10)
	k.box("chene", lt * Transform3D(Basis.IDENTITY, Vector3(0, 0.5, -1.0)), Vector3(0.98, 0.45, 0.05))
	_objet_h("lit_barthelemy", Vector3(LIT.x - 0.95, CH_SOL, LIT.z), func(): return "regarder le lit du portier", func(): _dire(TXT_LIT, 7.0), 1.0)
	# le coffre au pied du lit (il s'ouvre : coffres_ombrelac.gd, « herse »)
	_coffre_ferre(k, Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(COFFRE.x, y, COFFRE.z)), 0.95, 0.55, 0.5, true, "herse")
	# la table, la chaise, l'encrier
	var tt := Transform3D(Basis.IDENTITY, Vector3(TABLE.x, y, TABLE.z))
	for ex3 in [-0.36, 0.36]:
		for ez3 in [-0.62, 0.62]:
			k.box("chene", tt * Transform3D(Basis.IDENTITY, Vector3(ex3, 0, ez3)), Vector3(0.07, TABLE_H - 0.05, 0.07))
	k.box("chene", tt * Transform3D(Basis.IDENTITY, Vector3(0, TABLE_H - 0.05, 0)), Vector3(0.9, 0.05, 1.4), true)
	_encrier(k, tt * Vector3(0.12, TABLE_H, 0.45))
	k.box("drap", Transform3D(Basis(Vector3.UP, 0.3), tt * Vector3(0.1, TABLE_H, -0.1)), Vector3(0.22, 0.004, 0.3))
	var ch := Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(TABLE.x + 0.75, y, TABLE.z - 0.1))
	for ex4 in [-0.18, 0.18]:
		for ez4 in [-0.18, 0.18]:
			k.box("chene", ch * Transform3D(Basis.IDENTITY, Vector3(ex4, 0, ez4)), Vector3(0.05, 0.45, 0.05))
	k.box("chene", ch * Transform3D(Basis.IDENTITY, Vector3(0, 0.45, 0)), Vector3(0.42, 0.04, 0.42))
	for ex5 in [-0.18, 0.18]:
		k.box("chene", ch * Transform3D(Basis.IDENTITY, Vector3(ex5, 0.49, -0.18)), Vector3(0.05, 0.5, 0.05))
	k.box("chene", ch * Transform3D(Basis.IDENTITY, Vector3(0, 0.82, -0.18)), Vector3(0.42, 0.12, 0.04))
	# le chandelier de la table (deux bougies froides)
	var pc: Vector3 = tt * Vector3(-0.15, TABLE_H, -0.5)
	k.cyl("fer", Transform3D(Basis.IDENTITY, pc), 0.08, 0.06, 0.02, 10)
	k.cyl("fer", Transform3D(Basis.IDENTITY, pc), 0.015, 0.015, 0.22, 6)
	for s in [-1.0, 1.0]:
		_poutre(k, "fer", pc + Vector3(0, 0.2, 0), pc + Vector3(0, 0.26, s * 0.12), 0.015)
		k.cyl("fer", Transform3D(Basis.IDENTITY, pc + Vector3(0, 0.25, s * 0.12)), 0.035, 0.03, 0.02, 8)
		_bougie(k, pc + Vector3(0, 0.27, s * 0.12), 0.13)
	# le dessin de Lisette, au mur au-dessus de la table
	var dz: Vector3 = Vector3(-CH_X + 0.03, y + 1.55, TABLE.z)
	k.box("chene", Transform3D(Basis(Vector3.BACK, PI * 0.5), dz), Vector3(0.64, 0.03, 0.5))
	k.quad("drap", Transform3D.IDENTITY, dz + Vector3(0.035, -0.26, 0.2), dz + Vector3(0.035, -0.26, -0.2), dz + Vector3(0.035, 0.26, -0.2), dz + Vector3(0.035, 0.26, 0.2), Vector3.RIGHT)
	# (le fusain : la fillette, sa lanterne, le viaduc)
	var f: Vector3 = dz + Vector3(0.04, 0, 0)
	k.quad("suie", Transform3D.IDENTITY, f + Vector3(0, -0.2, 0.18), f + Vector3(0, -0.2, -0.18), f + Vector3(0, -0.19, -0.18), f + Vector3(0, -0.19, 0.18), Vector3.RIGHT)
	for i in range(4):
		var zc: float = -0.14 + i * 0.09
		k.quad("suie", Transform3D.IDENTITY, f + Vector3(0, -0.19, zc - 0.035), f + Vector3(0, -0.19, zc + 0.035), f + Vector3(0, -0.15, zc + 0.02), f + Vector3(0, -0.15, zc - 0.02), Vector3.RIGHT)
	k.tri("suie", Transform3D.IDENTITY, f + Vector3(0, -0.12, 0.05), f + Vector3(0, -0.12, -0.03), f + Vector3(0, 0.02, 0.01), Vector3.RIGHT)
	k.quad("suie", Transform3D.IDENTITY, f + Vector3(0, 0.02, 0.0), f + Vector3(0, 0.02, 0.025), f + Vector3(0, 0.07, 0.025), f + Vector3(0, 0.07, 0.0), Vector3.RIGHT)
	k.quad("or", Transform3D.IDENTITY, f + Vector3(0.001, -0.06, -0.08), f + Vector3(0.001, -0.06, -0.04), f + Vector3(0.001, -0.01, -0.04), f + Vector3(0.001, -0.01, -0.08), Vector3.RIGHT)
	_objet_h("dessin", Vector3(TABLE.x + 0.95, CH_SOL, TABLE.z + 0.55), func(): return "regarder le dessin", func(): _vu("dessin"); _dire(TXT_DESSIN, 9.0), 0.85)
	# le trousseau de clés et le manteau, aux patères du mur ouest (près de l'arrivée de l'échelle)
	var pt: Vector3 = Vector3(-CH_X + 0.02, y + 1.75, 75.2)
	k.box("chene", Transform3D(Basis(Vector3.BACK, PI * 0.5), pt + Vector3(0.0, 0, 0)), Vector3(0.12, 0.04, 1.3))
	for zc2 in [-0.4, 0.4]:
		_poutre(k, "fer", pt + Vector3(0.04, 0, zc2), pt + Vector3(0.18, 0.06, zc2), 0.025)
	var cl: Vector3 = pt + Vector3(0.16, -0.06, -0.4)
	k.cyl("fer", Transform3D(Basis(Vector3.BACK, PI * 0.5), cl + Vector3(0.0, 0.0, 0)), 0.06, 0.06, 0.01, 10, false)
	for i2 in range(4):
		var ac: float = -0.5 + i2 * 0.33
		_poutre(k, "fer" if i2 < 3 else "or", cl + Vector3(0, -0.04, sin(ac) * 0.05), cl + Vector3(0, -0.22 + i2 * 0.03, sin(ac) * 0.12), 0.018)
	_objet_h("cles", Vector3(-CH_X + 0.9, CH_SOL, 74.8), func(): return "regarder le trousseau de clés", func(): _dire(TXT_CLES, 8.0), 0.8)
	var mp: Vector3 = pt + Vector3(0.28, -0.05, 0.4)
	k.cyl("velours_bleu", Transform3D(Basis.IDENTITY, mp - Vector3(0, 1.15, 0)), 0.24, 0.12, 1.15, 10, false)
	k.cyl("velours_bleu", Transform3D(Basis.IDENTITY, mp - Vector3(0, 0.05, 0)), 0.12, 0.08, 0.08, 10)
	for i3 in range(4):
		k.cyl("or", Transform3D(Basis(Vector3.BACK, PI * 0.5), mp + Vector3(0.12 + 0.07 * i3 / 3.0, -0.25 - i3 * 0.2, 0)), 0.014, 0.014, 0.01, 6)
	_objet_h("manteau", Vector3(-CH_X + 0.9, CH_SOL, 75.7), func(): return "regarder le manteau du portier", func(): _dire(TXT_MANTEAU, 7.0), 0.8)
	# les appliques (bougies froides) : au-dessus du lit, au mur ouest près du treuil
	_applique_h(k, Vector3(CH_X - 0.02, y + 1.6, LIT.z - 0.35), Vector3.LEFT)
	_applique_h(k, Vector3(-CH_X + 0.02, y + 1.7, 72.8), Vector3.RIGHT)
	# une étagère : le cheval de bois de Lisette, une lanterne, des bols
	var et: Vector3 = Vector3(CH_X - 0.2, y + 1.45, 74.2)
	k.box("chene", Transform3D(Basis.IDENTITY, et), Vector3(0.32, 0.04, 1.2))
	for zc3 in [-0.5, 0.5]:
		_poutre(k, "fer", et + Vector3(0.15, -0.02, zc3), et + Vector3(0.15, -0.25, zc3), 0.02)
	var cv: Vector3 = et + Vector3(-0.02, 0.04, -0.25)
	k.box("chene", Transform3D(Basis.IDENTITY, cv + Vector3(0, 0.08, 0)), Vector3(0.06, 0.07, 0.18))
	for zl in [-0.07, 0.07]:
		for xl in [-0.02, 0.02]:
			k.box("chene", Transform3D(Basis.IDENTITY, cv + Vector3(xl, 0, zl)), Vector3(0.015, 0.08, 0.015))
	k.box("chene", Transform3D(Basis(Vector3.RIGHT, -0.5), cv + Vector3(0, 0.13, -0.1)), Vector3(0.05, 0.09, 0.05))
	for i4 in range(3):
		k.cyl("bois", Transform3D(Basis.IDENTITY, et + Vector3(0, 0.04, 0.12 + i4 * 0.15)), 0.06, 0.045, 0.05, 10)
	# le tapis tressé devant le lit
	k.quad("tapis", Transform3D.IDENTITY, Vector3(1.1, y + 0.02, 77.4), Vector3(2.15, y + 0.02, 77.4), Vector3(2.15, y + 0.02, 79.2), Vector3(1.1, y + 0.02, 79.2), Vector3.UP)


func _applique_h(k: RefCounted, p: Vector3, out: Vector3) -> void:
	_poutre(k, "fer", p, p + out * 0.22, 0.03)
	k.cyl("fer", Transform3D(Basis.IDENTITY, p + out * 0.22 - Vector3(0, 0.02, 0)), 0.06, 0.07, 0.03, 8)
	_bougie(k, p + out * 0.22 + Vector3(0, 0.01, 0), 0.16)


# =================================================================== le passage : l'axe du treuil

func _passage(k: RefCounted) -> void:
	# la plaque de fer au mur, l'axe qui sort de la pierre, la rainure qui monte vers la voûte
	var a: Vector3 = AXE
	k.box("fer", Transform3D(Basis(Vector3.BACK, -PI * 0.5), a), Vector3(0.5, 0.04, 0.5))
	k.cyl("fer", Transform3D(Basis(Vector3.BACK, -PI * 0.5), a + Vector3(0.03, 0, 0)), 0.07, 0.07, 0.16, 10)
	k.box("fer", Transform3D(Basis.IDENTITY, a + Vector3(0.22, -0.04, 0)), Vector3(0.08, 0.08, 0.08))
	for s in [-1.0, 1.0]:
		k.box("fer", Transform3D(Basis.IDENTITY, a + Vector3(0.025, 0, s * 0.18)), Vector3(0.03, VOUTE - a.y, 0.03))
		for j in range(3):
			k._ball(Transform3D(Basis.IDENTITY, a + Vector3(0.045, -0.18 + j * 0.18, s * 0.18)), 0.022)
	k.box("suie", Transform3D(Basis.IDENTITY, a + Vector3(0.006, 0.26, 0)), Vector3(0.012, VOUTE - a.y - 0.26, 0.12))


# =================================================================== ce qui bouge

func _herse() -> void:
	herse = Node3D.new()
	herse.name = "Herse"
	add_child(herse)
	var k := Kit.new()
	dessin_herse(k)
	var mi: MeshInstance3D = k.commit("Herse_maillage")
	mi.visibility_range_end = 400.0
	herse.add_child(mi)
	# dans la chambre (relevée), on ne passe pas au travers de la herse
	col_herse = StaticBody3D.new()
	col_herse.name = "Herse_col"
	col_herse.collision_layer = 1
	col_herse.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(PASSAGE_HX * 2.0, VOUTE - 6.5 - 0.6, 0.18)
	cs.shape = bs
	cs.position = Vector3(0, 6.5 + 0.6 + (VOUTE - 6.5 - 0.6) * 0.5, PORTE_Z - 3.0)
	col_herse.add_child(cs)
	herse.add_child(col_herse)


func _chaines() -> void:
	for s in [-1.0, 1.0]:
		var n := Node3D.new()
		n.name = "Chaine"
		n.position = Vector3(s * 1.6, VOUTE, FENTE_Z)
		add_child(n)
		var k := Kit.new()
		# une chaîne d'un mètre (on l'étire) : des maillons croisés
		for i in range(10):
			var yb: float = i * 0.1
			if i % 2 == 0:
				k.box("fer", Transform3D(Basis.IDENTITY, Vector3(0, yb, 0)), Vector3(0.06, 0.11, 0.015))
			else:
				k.box("fer", Transform3D(Basis.IDENTITY, Vector3(0, yb, 0)), Vector3(0.015, 0.11, 0.06))
		var mi: MeshInstance3D = k.commit("Chaine_maillage")
		mi.visibility_range_end = 80.0
		n.add_child(mi)
		chaines.append(n)


func _trappe() -> void:
	trappe = Node3D.new()
	trappe.name = "Trappe"
	trappe.position = Vector3(TROU.x, VOUTE, TROU.z - TROU_D)
	add_child(trappe)
	var k := Kit.new()
	k.box("chene", Transform3D(Basis.IDENTITY, Vector3(0, -0.06, TROU_D)), Vector3(TROU_D * 2.0 - 0.02, 0.06, TROU_D * 2.0 - 0.02))
	for xs in [-0.35, 0.35]:
		k.box("fer", Transform3D(Basis.IDENTITY, Vector3(xs, -0.075, TROU_D)), Vector3(0.06, 0.016, TROU_D * 2.0 - 0.06))
	k.box("fer", Transform3D(Basis.IDENTITY, Vector3(0, -0.08, TROU_D * 2.0 - 0.12)), Vector3(0.12, 0.02, 0.06))
	var mi: MeshInstance3D = k.commit("Trappe_maillage")
	mi.visibility_range_end = 120.0
	trappe.add_child(mi)


func _echelle() -> void:
	echelle = Node3D.new()
	echelle.name = "Echelle"
	echelle.position = Vector3(TROU.x, CH_SOL, TROU.z + TROU_D - 0.08)
	add_child(echelle)
	var k := Kit.new()
	var h: float = CH_SOL - 0.25
	for s in [-1.0, 1.0]:
		k.cyl("paille", Transform3D(Basis.IDENTITY, Vector3(s * 0.22, -h, 0)), 0.02, 0.02, h, 6, false)
	var n: int = int(h / 0.32)
	for i in range(n):
		var y: float = -h + 0.3 + i * 0.32
		k.cyl("bois", Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.24, y, 0)), 0.022, 0.022, 0.48, 6)
	var mi: MeshInstance3D = k.commit("Echelle_maillage")
	mi.visibility_range_end = 120.0
	echelle.add_child(mi)


func _manivelle() -> void:
	manivelle = Node3D.new()
	manivelle.name = "Manivelle_axe"
	manivelle.position = AXE + Vector3(0.26, -0.04, 0)
	add_child(manivelle)
	var k := Kit.new()
	k.box("fer", Transform3D(Basis.IDENTITY, Vector3(0, -0.045, 0)), Vector3(0.09, 0.09, 0.09))
	k.box("fer", Transform3D(Basis.IDENTITY, Vector3(0.03, -0.02, 0.17)), Vector3(0.04, 0.05, 0.34))
	k.cyl("bois", Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3(0.05, 0.0, 0.34)), 0.024, 0.024, 0.16, 8)
	var mi: MeshInstance3D = k.commit("Manivelle_maillage")
	mi.visibility_range_end = 60.0
	manivelle.add_child(mi)
	manivelle.visible = false


## La boîte à musique : la caisse de bois, le couvercle (sa charnière), le cylindre et le peigne, la petite danseuse
## à la lanterne sur son plateau, la clé sur le côté, le tiroir secret sous le devant
func _boite() -> void:
	boite = Node3D.new()
	boite.name = "Boite_musique"
	boite.position = Vector3(BOITE.x, CH_SOL + TABLE_H, BOITE.z)
	# (le devant de la boîte regarde vers l'est, vers la chaise)
	boite.basis = Basis(Vector3.UP, PI * 0.5)
	add_child(boite)
	var k := Kit.new()
	var w: float = 0.28
	var d: float = 0.19
	var h: float = 0.1
	k.box("bois", Transform3D(Basis.IDENTITY, Vector3(0, 0.035, 0)), Vector3(w, 0.012, d))
	for s in [-1.0, 1.0]:
		k.box("chene", Transform3D(Basis.IDENTITY, Vector3(s * (w * 0.5 - 0.006), 0.0, 0)), Vector3(0.012, h, d))
		k.box("chene", Transform3D(Basis.IDENTITY, Vector3(0, 0.0, s * (d * 0.5 - 0.006))), Vector3(w, h if s < 0.0 else 0.035, 0.012))
		k.box("chene", Transform3D(Basis.IDENTITY, Vector3(0, 0.035 + 0.012, d * 0.5 - 0.006)), Vector3(w, h - 0.047, 0.012))
	k.box("or", Transform3D(Basis.IDENTITY, Vector3(0, 0.072, d * 0.5 + 0.001)), Vector3(0.05, 0.016, 0.004))
	# dedans : le cylindre à picots et le peigne
	k.cyl("or", Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.09, 0.07, -0.05)), 0.018, 0.018, 0.13, 10)
	k.box("fer", Transform3D(Basis.IDENTITY, Vector3(-0.02, 0.05, -0.02)), Vector3(0.12, 0.004, 0.03))
	k.box("velours_bleu", Transform3D(Basis.IDENTITY, Vector3(0, 0.048, 0.04)), Vector3(w - 0.03, 0.002, 0.08))
	var mi: MeshInstance3D = k.commit("Boite_maillage")
	mi.visibility_range_end = 40.0
	boite.add_child(mi)
	# le couvercle (charnière à l'arrière, en haut)
	couvercle = Node3D.new()
	couvercle.name = "Couvercle"
	couvercle.position = Vector3(0, h, -d * 0.5)
	boite.add_child(couvercle)
	var kc := Kit.new()
	kc.box("chene", Transform3D(Basis.IDENTITY, Vector3(0, 0, d * 0.5)), Vector3(w + 0.006, 0.014, d + 0.006))
	kc.box("or", Transform3D(Basis.IDENTITY, Vector3(0, 0.014, d * 0.5)), Vector3(0.11, 0.002, 0.07))
	kc.box("velours_bleu", Transform3D(Basis.IDENTITY, Vector3(0, -0.002, d * 0.5)), Vector3(w - 0.03, 0.002, d - 0.03))
	var mc: MeshInstance3D = kc.commit("Couvercle_maillage")
	mc.visibility_range_end = 40.0
	couvercle.add_child(mc)
	# la danseuse à la lanterne, sur son plateau
	danseuse = Node3D.new()
	danseuse.name = "Danseuse"
	danseuse.position = Vector3(-0.05, 0.05, 0.035)
	boite.add_child(danseuse)
	var kd := Kit.new()
	kd.cyl("or", Transform3D.IDENTITY, 0.035, 0.035, 0.006, 14)
	kd.cyl("velours_bleu", Transform3D(Basis.IDENTITY, Vector3(0, 0.006, 0)), 0.022, 0.006, 0.04, 10)
	kd.cyl("drap", Transform3D(Basis.IDENTITY, Vector3(0, 0.046, 0)), 0.006, 0.005, 0.014, 6)
	kd.cyl("cire", Transform3D(Basis.IDENTITY, Vector3(0, 0.058, 0)), 0.007, 0.007, 0.012, 8)
	_poutre(kd, "drap", Vector3(0.004, 0.044, 0), Vector3(0.022, 0.056, 0), 0.004)
	kd.box("or", Transform3D(Basis.IDENTITY, Vector3(0.024, 0.05, 0)), Vector3(0.01, 0.012, 0.01))
	var md: MeshInstance3D = kd.commit("Danseuse_maillage")
	md.visibility_range_end = 30.0
	danseuse.add_child(md)
	# la clé de remontage, sur le côté droit
	cle = Node3D.new()
	cle.name = "Cle"
	cle.position = Vector3(w * 0.5 + 0.004, 0.05, 0)
	boite.add_child(cle)
	var kk := Kit.new()
	kk.cyl("or", Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.02, 0, 0)), 0.004, 0.004, 0.02, 6)
	kk.box("or", Transform3D(Basis.IDENTITY, Vector3(0.024, -0.02, 0)), Vector3(0.006, 0.04, 0.03))
	var mk: MeshInstance3D = kk.commit("Cle_maillage")
	mk.visibility_range_end = 30.0
	cle.add_child(mk)
	# le tiroir secret, sous le devant (il glisse vers l'avant à la fin de la berceuse) ; la lettre dedans
	tiroir = Node3D.new()
	tiroir.name = "Tiroir"
	tiroir.position = Vector3(0, 0.0, 0)
	boite.add_child(tiroir)
	var kt := Kit.new()
	kt.box("bois", Transform3D(Basis.IDENTITY, Vector3(0, 0.002, -0.004)), Vector3(w - 0.03, 0.004, d - 0.02))
	kt.box("chene", Transform3D(Basis.IDENTITY, Vector3(0, 0.0, d * 0.5 - 0.006)), Vector3(w - 0.026, 0.033, 0.012))
	kt.box("or", Transform3D(Basis.IDENTITY, Vector3(0, 0.016, d * 0.5 + 0.001)), Vector3(0.02, 0.006, 0.004))
	kt.box("drap", Transform3D(Basis(Vector3.UP, 0.15), Vector3(0.01, 0.006, 0.0)), Vector3(0.15, 0.006, 0.1))
	var mtd: MeshInstance3D = kt.commit("Tiroir_maillage")
	mtd.visibility_range_end = 30.0
	tiroir.add_child(mtd)


func _berceau() -> void:
	berceau = Node3D.new()
	berceau.name = "Berceau"
	berceau.position = Vector3(BERCEAU.x, CH_SOL, BERCEAU.z)
	add_child(berceau)
	var k := Kit.new()
	# les deux patins courbes
	for s in [-1.0, 1.0]:
		var prev := Vector3.ZERO
		for i in range(9):
			var t: float = lerpf(-0.5, 0.5, i / 8.0)
			var p := Vector3(t * 0.95, 0.04 + t * t * 0.32, s * 0.24)
			if i > 0:
				_poutre(k, "chene", prev, p, 0.04, Vector3.BACK)
			prev = p
	# la nacelle : le fond, les côtés à barreaux, la tête pleine
	k.box("chene", Transform3D(Basis.IDENTITY, Vector3(0, 0.18, 0)), Vector3(0.82, 0.04, 0.46))
	for s2 in [-1.0, 1.0]:
		k.box("chene", Transform3D(Basis.IDENTITY, Vector3(0, 0.54, s2 * 0.23)), Vector3(0.84, 0.04, 0.04))
		for i2 in range(9):
			k.box("chene", Transform3D(Basis.IDENTITY, Vector3(-0.38 + i2 * 0.095, 0.2, s2 * 0.23)), Vector3(0.025, 0.34, 0.025))
	k.box("chene", Transform3D(Basis.IDENTITY, Vector3(-0.42, 0.2, 0)), Vector3(0.04, 0.5, 0.5))
	k.box("chene", Transform3D(Basis.IDENTITY, Vector3(0.42, 0.2, 0)), Vector3(0.04, 0.36, 0.5))
	k.box("drap", Transform3D(Basis.IDENTITY, Vector3(0, 0.2, 0)), Vector3(0.76, 0.06, 0.42))
	k.box("velours_bleu", Transform3D(Basis(Vector3.UP, 0.1), Vector3(0.08, 0.26, 0)), Vector3(0.5, 0.025, 0.4))
	for i3 in range(3):
		k.box("or", Transform3D(Basis.IDENTITY, Vector3(-0.08 + i3 * 0.14, 0.276, 0.05 - i3 * 0.05)), Vector3(0.03, 0.002, 0.04))
	var mi: MeshInstance3D = k.commit("Berceau_maillage")
	mi.visibility_range_end = 50.0
	berceau.add_child(mi)


func _lumieres_chambre() -> void:
	# les lumières des bougies froides (lumieres_ombrelac.gd les lie à leurs flammes : éteintes au départ)
	_lumiere(Vector3(TABLE.x + 0.2, CH_SOL + 1.6, TABLE.z - 0.5), 6.0, 0.7, 1.1)
	_lumiere(Vector3(CH_X - 0.5, CH_SOL + 2.1, LIT.z - 0.35), 6.0, 0.6, 1.0)
	_lumiere(Vector3(-CH_X + 0.5, CH_SOL + 2.2, 72.8), 6.0, 0.6, 1.0)
	# le jour des meurtrières : un peu de lumière froide, la nuit presque rien
	lumiere_jour = OmniLight3D.new()
	lumiere_jour.name = "Jour_meurtrieres"
	lumiere_jour.position = Vector3(0, CH_SOL + 3.0, 74.0)
	lumiere_jour.light_color = Color(0.62, 0.7, 0.85)
	lumiere_jour.omni_range = 9.0
	lumiere_jour.omni_attenuation = 1.1
	lumiere_jour.light_energy = 0.32
	lumiere_jour.shadow_enabled = false
	lumiere_jour.light_specular = 0.1
	add_child(lumiere_jour)
	sonde_h = ReflectionProbe.new()
	sonde_h.name = "Sonde_chambre_herse"
	sonde_h.position = Vector3(0, (CH_SOL + CH_PLAFOND) * 0.5, (CH_Z0 + CH_Z1) * 0.5)
	sonde_h.size = Vector3(CH_X * 2.0 + 0.2, CH_PLAFOND - CH_SOL + 0.2, CH_Z1 - CH_Z0 + 0.2)
	sonde_h.interior = true
	sonde_h.box_projection = true
	sonde_h.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	sonde_h.ambient_color = Color(0.1, 0.09, 0.08)
	sonde_h.update_mode = ReflectionProbe.UPDATE_ONCE
	sonde_h.max_distance = 20.0
	sonde_h.blend_distance = 0.1
	add_child(sonde_h)


func set_nuit(n: float) -> void:
	super.set_nuit(n)
	if lumiere_jour != null:
		lumiere_jour.light_energy = lerpf(0.32, 0.03, n)
		lumiere_jour.visible = n < 0.95
	if sonde_h != null:
		sonde_h.ambient_color = Color(0.1, 0.09, 0.08).lerp(Color(0.02, 0.02, 0.025), n)


# =================================================================== l'état (enregistré avec la partie)

func st() -> Dictionary:
	if ombrelac == null:
		return {}
	var s: Dictionary = ombrelac.state
	if not (s.get("herse") is Dictionary):
		s["herse"] = {}
	return s["herse"]


func emmanchee() -> bool:
	return bool(st().get("manivelle", false))


func tours() -> int:
	return int(st().get("tours", 0))


func ouverte() -> bool:
	return bool(st().get("ouverte", false))


func boite_jouee() -> bool:
	return bool(st().get("boite", false))


func lettre_lue() -> bool:
	return bool(st().get("lettre", false))


func _vu(cle_vu: String) -> void:
	st()[cle_vu] = true


# =================================================================== le jeu autour

func _dire(txt: String, s: float = 8.0) -> void:
	if om_objets != null and om_objets.has_method("say"):
		om_objets.say(txt, s)
	elif main != null and main.has_method("_show_message_v28"):
		main._show_message_v28(txt)


func _sfx(nom: String, at: Variant = null) -> void:
	if main != null and main.has_method("sfx"):
		main.sfx(nom, at)


func _mains() -> Node:
	return ombrelac.get("mains") if ombrelac != null else null


## Une chose avec laquelle on fait quelque chose (E) ; p : repère château, au sol
func _objet_h(id: String, p: Vector3, verbe: Variant, appel: Callable, portee: float = 1.1, prio: float = 1.0, si: Callable = Callable(), extra: Dictionary = {}) -> void:
	if om_objets == null or not om_objets.has_method("ajouter"):
		return
	var o: Dictionary = {"id": "omh_" + id, "a": monde(p), "portee": portee, "prio": prio, "verbe": verbe, "call": appel}
	if si.is_valid():
		o["si"] = si
	o.merge(extra, true)
	om_objets.ajouter(o)


func _objets() -> void:
	var me = self
	# l'axe du treuil, dans le passage
	_objet_h("axe", Vector3(AXE.x + 0.75, 0.0, AXE.z), func(): return me._verbe_axe(), func(): me.actionner_axe(), 1.1, 1.2,
		Callable(), {"face": _xf().basis * Vector3.RIGHT,
		"avec": func(t: Dictionary): return str(t.get("sorte", "")) == "manivelle" and not me.emmanchee(),
		"verbe_avec": "emmancher la manivelle sur l'axe du treuil", "call_avec": func(t: Dictionary): me.emmancher(t)})
	# l'échelle de corde : en bas (le passage), en haut (la chambre)
	_objet_h("echelle_bas", Vector3(DEPART.x, 0.0, DEPART.z), "monter à l'échelle de corde", func(): me.monter(), 0.95, 1.5,
		func(): return me.ouverte() and me._echelle_t > 0.95)
	_objet_h("echelle_haut", Vector3(ARRIVEE.x, CH_SOL, ARRIVEE.z - 0.1), "redescendre par l'échelle", func(): me.descendre(), 0.9, 1.5,
		func(): return me.ouverte())
	# la boîte à musique, la lettre
	_objet_h("boite", Vector3(TABLE.x + 0.75, CH_SOL, BOITE.z), func(): return me._verbe_boite(), func(): me.actionner_boite(), 0.95, 1.4)
	# le berceau
	_objet_h("berceau", Vector3(BERCEAU.x, CH_SOL, BERCEAU.z - 0.6), "bercer le berceau", func(): me.bercer(), 0.9, 1.0)


func _verbe_axe() -> String:
	if not emmanchee():
		return "regarder l'axe qui sort du mur"
	if tours() < TOURS:
		return "tourner la manivelle"
	return "tourner la manivelle (la herse est tout en haut)"


func _verbe_boite() -> String:
	if jeu >= 0.0:
		return "écouter la berceuse"
	if lettre_lue():
		return "relire la lettre de Barthélemy" if _tiroir_t > 0.5 else "remonter la boîte à musique"
	if boite_jouee():
		return "lire la lettre du tiroir secret"
	return "remonter la boîte à musique"


# =================================================================== la manivelle, la herse, l'assommoir

## E devant l'axe (sans la manivelle dans la main) : regarder, ou tourner
func actionner_axe() -> void:
	if not emmanchee():
		_dire(TXT_AXE, 8.0)
		if quete != null and quete.has_method("vu_axe"):
			quete.vu_axe()
		return
	tourner()


## L'objet tenu (la manivelle) s'emmanche sur l'axe : elle n'est plus un objet qu'on prend
func emmancher(o: Dictionary) -> void:
	if emmanchee() or str(o.get("sorte", "")) != "manivelle":
		return
	var m: Node = _mains()
	if m != null and m.has_method("fixer"):
		m.fixer(o)
	st()["manivelle"] = true
	manivelle.visible = true
	_sfx("serrure", monde(AXE))
	_dire("Clac ! Le carré de la manivelle s'emboîte sur l'axe, comme s'il l'attendait depuis cent vingt ans. (E : tourner.)", 6.0)
	if quete != null and quete.has_method("avance"):
		quete.avance()


## Un tour de manivelle : la herse remonte d'un sixième ; au sixième, l'assommoir s'ouvre
func tourner() -> void:
	if not emmanchee() or _tourne > 0.0:
		return
	_tourne = 0.9
	if tours() >= TOURS:
		_sfx("roue_tic", monde(AXE))
		_dire("La manivelle tourne à vide : la herse est tout en haut, calée. (Elle redescendra toute seule à mi-hauteur… dans un autre Grand Hiver.)", 5.0)
		return
	st()["tours"] = tours() + 1
	_sfx("chaines", monde(Vector3(0, VOUTE - 1.0, FENTE_Z)))
	_sfx("rouage", monde(AXE))
	var n: int = tours()
	if n == 1:
		_dire("Tu pèses de tout ton poids sur la manivelle. Un craquement de glace… et elle tourne ! Là-haut, les chaînes se tendent : la herse remonte d'un cran.", 6.0)
	elif n < TOURS:
		_dire("Un tour de plus : la herse remonte. (%d / %d)" % [n, TOURS], 3.0)
	else:
		_sfx("herse_monte", monde(Vector3(0, VOUTE, PORTE_Z - 3.0)))
		st()["ouverte"] = true
		_sfx("porte_grince", monde(Vector3(TROU.x, VOUTE, TROU.z)))
		_dire("Le dernier tour ! La herse arrive tout en haut avec un grand CLONG… et, au-dessus de toi, quelque chose fait « clic ». La trappe de l'assommoir s'ouvre dans la voûte, et une échelle de corde se déroule jusqu'au sol.", 9.0)
		if quete != null and quete.has_method("avance"):
			quete.avance()


# =================================================================== monter, descendre

func monter() -> void:
	if not ouverte():
		return
	await _voyage(ARRIVEE + Vector3(0, CH_SOL, 0), Vector3(0, 0, -1))
	var premier: bool = not bool(st().get("monte", false))
	st()["monte"] = true
	if premier:
		var noir: bool = _lumieres_eteintes() and (ombrelac.get("_nuit") == null or float(ombrelac.get("_nuit")) > 0.3)
		_dire(TXT_ARRIVEE + (TXT_ARRIVEE_NOIR if noir or _lumieres_eteintes() else ""), 10.0)
	if quete != null and quete.has_method("avance"):
		quete.avance()


func descendre() -> void:
	await _voyage(DEPART + Vector3(0, 0.05, 0.25), Vector3(0, 0, 1))


func _lumieres_eteintes() -> bool:
	var lu: Variant = ombrelac.get("lumieres") if ombrelac != null else null
	if lu == null or not (lu.get("groupes") is Array):
		return true
	for g in lu.groupes:
		if bool(g.get("froid", false)) and float(g["cible"]) > 0.5:
			return false
	return true


## Un fondu au noir, comme pour les caves de la Minuit
func _voyage(cible_l: Vector3, regard_l: Vector3) -> void:
	if _busy or main == null:
		return
	_busy = true
	var d: Variant = main.get("donjon_v35")
	_sfx("pas_bois", monde(cible_l))
	if d != null and d.has_method("_fade_to") and is_inside_tree():
		await d._fade_to(1.0, 0.4)
	if main.has_method("place_player_v35"):
		main.place_player_v35(monde(cible_l), _xf().basis * regard_l)
	if d != null and d.has_method("_fade_to") and is_inside_tree():
		await get_tree().create_timer(0.2).timeout
		await d._fade_to(0.0, 0.5)
	_busy = false


# =================================================================== la boîte à musique, le berceau

func actionner_boite() -> void:
	if jeu >= 0.0:
		_dire("La petite danseuse tourne, tourne, sa lanterne levée. La berceuse remplit toute la chambre.", 4.0)
		return
	if boite_jouee() and not lettre_lue():
		lire_lettre()
		return
	if lettre_lue() and _tiroir_t > 0.5:
		_dire(LETTRE_RELIRE, 9.0)
		st()["tiroir"] = false
		return
	remonter_boite()


## Remonter la boîte : le couvercle s'ouvre, la clé tourne, la danseuse tourne, la berceuse joue (trois fois)
func remonter_boite() -> void:
	if jeu >= 0.0:
		return
	jeu = 0.0
	_t_son = 0.0
	st()["tiroir"] = false
	_sfx("roue_tic", monde(boite.position))
	var n: int = int(st().get("remontee", 0)) + 1
	st()["remontee"] = n
	if not boite_jouee():
		_dire("Tu tournes la petite clé de laiton… crr, crr, crr. Le couvercle se soulève tout seul. Une danseuse minuscule, une lanterne à la main, se met à tourner. Et la berceuse commence : celle que l'on entend la nuit, sous la porte.", 9.0)
	else:
		_dire("Tu remontes la boîte. La danseuse repart, et la berceuse aussi.", 4.0)


func _fin_berceuse() -> void:
	jeu = -1.0
	var premier: bool = not boite_jouee()
	st()["boite"] = true
	st()["tiroir"] = true
	_sfx("serrure", monde(boite.position))
	if premier:
		_dire("La dernière note s'éteint. La danseuse s'arrête, tournée vers toi… et, avec un petit déclic, un tiroir secret glisse hors du devant de la boîte. Dedans, une lettre pliée en quatre.", 9.0)
		if quete != null and quete.has_method("avance"):
			quete.avance()


func lire_lettre() -> void:
	_sfx("carte", monde(boite.position))
	_dire(LETTRE, 16.0)
	st()["lettre"] = true
	if quete != null and quete.has_method("avance"):
		quete.avance()


func bercer() -> void:
	_berce = 0.0
	_sfx("porte_grince", monde(berceau.position))
	var n: int = int(st().get("berce", 0))
	st()["berce"] = n + 1
	_dire(str(TXT_BERCEAU[mini(n, TXT_BERCEAU.size() - 1)]), 6.0)


# =================================================================== chaque image

func _process(delta: float) -> void:
	# la herse suit le nombre de tours (doucement)
	var cible: float = float(tours()) / float(TOURS)
	_levee = move_toward(_levee, cible, delta * 0.22)
	if herse != null:
		herse.position.y = _levee * LEVEE
	var haut: float = VOUTE + _levee * LEVEE
	for c in chaines:
		var n3: Node3D = c
		n3.position.y = haut
		n3.scale = Vector3(1.0, maxf(TAMBOUR.y - TAMBOUR_R * 0.3 - haut, 0.05), 1.0)
	if tambour != null:
		tambour.rotation.x = -_levee * TAU * 1.3
		roue.rotation.x = tambour.rotation.x
	# la manivelle tourne un tour pendant que la herse remonte d'un cran
	if _tourne > 0.0:
		_tourne -= delta
		_manivelle_a += delta * TAU / 0.9
		if _tourne <= 0.0:
			_tourne = 0.0
			_manivelle_a = 0.0
	if manivelle != null:
		manivelle.rotation.x = -_manivelle_a
	# la trappe tombe, l'échelle se déroule
	var ouv: bool = ouverte() and _levee > 0.97
	_trappe_t = move_toward(_trappe_t, 1.0 if ouv else 0.0, delta * 1.6)
	if trappe != null:
		trappe.rotation.x = ease(_trappe_t, 2.2) * PI * 0.5
	_echelle_t = move_toward(_echelle_t, 1.0 if _trappe_t > 0.6 else 0.0, delta * 0.7)
	if echelle != null:
		echelle.visible = _echelle_t > 0.01
		echelle.scale = Vector3(1.0, maxf(_echelle_t, 0.01), 1.0)
	# la boîte à musique
	if jeu >= 0.0:
		jeu += delta
		_t_son -= delta
		if _t_son <= 0.0 and jeu < 18.0:
			_t_son = 6.3
			_sfx("boite_musique", monde(boite.position))
		if jeu > 19.0:
			_fin_berceuse()
	var joue: bool = jeu >= 0.0
	_couvercle_t = move_toward(_couvercle_t, 1.0 if joue else 0.0, delta * 1.5)
	if couvercle != null:
		couvercle.rotation.x = -ease(_couvercle_t, 0.6) * 1.75
	if joue:
		danseuse.rotation.y += delta * 2.4
		cle.rotation.x -= delta * 1.6
	var tir: bool = bool(st().get("tiroir", false)) and not joue
	_tiroir_t = move_toward(_tiroir_t, 1.0 if tir else 0.0, delta * 2.0)
	if tiroir != null:
		tiroir.position.z = _tiroir_t * 0.12
	# le berceau se balance (et s'arrête doucement)
	if _berce >= 0.0:
		_berce += delta
		var amp: float = 0.14 * maxf(0.0, 1.0 - _berce / 7.0)
		berceau.rotation.z = sin(_berce * 2.6) * amp
		if _berce > 7.0:
			_berce = -1.0
			berceau.rotation.z = 0.0


## Tout remettre comme l'état le dit (au chargement, à la construction)
func appliquer() -> void:
	_levee = float(tours()) / float(TOURS)
	var ouv: bool = ouverte() and tours() >= TOURS
	_trappe_t = 1.0 if ouv else 0.0
	_echelle_t = 1.0 if ouv else 0.0
	jeu = -1.0
	_tourne = 0.0
	_manivelle_a = 0.0
	if manivelle != null:
		manivelle.visible = emmanchee()
	_process(0.0)


func apres_chargement() -> void:
	appliquer()
	# la manivelle emmanchée n'est plus un objet qu'on prend
	var m: Node = _mains()
	if emmanchee() and m != null and quete != null and quete.get("manivelle_o") is Dictionary and not (quete.manivelle_o as Dictionary).is_empty():
		m.fixer(quete.manivelle_o)
