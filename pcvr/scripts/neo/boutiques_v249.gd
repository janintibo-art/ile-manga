extends Node3D
## V249 : les boutiques de Néopolis, en relief. Avant, le pied de chaque immeuble était peint par le shader des
## tours (gratte_ciel_v94) : une travée de 4 m sur trois était une vitrine, toujours la même boutique d'étagères
## derrière ; de près, toutes les rues se ressemblaient. Maintenant, chaque façade qui donne sur une rue (ou
## sur une ruelle, dans les Ruelles) a ses boutiques, chacune son métier :
##   - sa largeur (étroite dans les Ruelles, large dans les Hauts), ses piliers, sa corniche ;
##   - sa devanture : le cadre (métal peint, bois), l'allège, la vitrine et ses montants, la porte (son cadre,
##     sa barre, son seuil, l'imposte au-dessus), le bandeau et son enseigne (au néon, en lettres peintes ou
##     dorées, en caisson lumineux) ; parfois une enseigne en drapeau, un store (uni ou rayé, son lambrequin
##     festonné) ;
##   - ce qui dit le métier, dehors : les lanternes rouges et le noren du restaurant de nouilles, les seaux du
##     fleuriste, les cageots du primeur, la croix verte de la pharmacie, l'enseigne tournante du barbier, le
##     chevalet du café, l'étal de glace de la poissonnerie… ;
##   - derrière la vitre, la boutique elle-même, en profondeur (shaders/vitrine_v249 : les rayons du konbini,
##     les machines de la laverie qui tournent, le comptoir et les tabourets du restaurant, le mur d'écrans…) ;
##   - ses heures : le soir, la boutique ouverte allume le trottoir devant elle ; fermée, elle s'éteint, ou
##     baisse son rideau de fer.
## Ce qui est déjà au pied des tours est respecté : les portes des tours (tours_v153), les distributeurs, les
## bancs et les bacs à cerisiers du Boulevard, les feux, les bornes, et les chemins des passants (neo_ville :
## rien n'est posé sur un trottoir là où quelqu'un passe ou s'arrête). Les immeubles faits à la main (Kumo,
## Vertex, Hikari, Orion) gardent les leurs.
## De loin (au-delà de PRES m), le shader des tours reprend la main, comme avant : les boutiques ne sont plus
## dessinées (chaque îlot a sa portée).
## Repère : celui du monde ; une façade : son départ (le coin à gauche, vu de la rue, au pied), « le long »
## (vers la droite), sa normale (vers la rue).

const IleScript = preload("res://scripts/ile_neo_v94.gd")
const Kit = preload("res://scripts/neo_kit_v94.gd")
const Atlas = preload("res://scripts/neo/boutiques_atlas_v249.gd")

## Au-delà, le shader des tours peint le pied des immeubles comme avant
const PRES := 150.0
## Les hauteurs (au-dessus du trottoir)
const Y_VITRE := 2.86
const Y_TRAVERSE := 3.0
const Y_BANDEAU0 := 3.02
const Y_BANDEAU1 := 3.82
const Y_CORNICHE0 := 3.86
const Y_CORNICHE1 := 4.0
const Y_PORTE := 2.4
const PILIER := 0.34
const SAILLIE := 0.14                   # la collision du rez-de-chaussée (les piliers dépassent de 0,18 m :
										# un chemin de passant longe parfois un mur à 0,4 m)

## Les métiers. id : leur numéro pour shaders/vitrine_v249 ; h : leurs heures (0 le jour, 1 jusque tard,
## 2 toujours, 3 la nuit, 4 jamais, 5 tôt le matin) ; rideau : un rideau de fer, fermé ; D : la profondeur de la
## boutique ; cadre / cadre_mat : la devanture ; allege : la hauteur de l'allège (0 : vitrée jusqu'au sol) ;
## bandeau : « neon », « peinte », « caisson », « or », « vide » ; f : la couleur du bandeau ; e : celle des
## lettres (ou du néon) ; store : « », « uni », « raye » (s : sa couleur) ; drapeau : une enseigne en drapeau ;
## acc : ce qui est dehors ; lum : la lumière de la boutique ; porte : sa largeur ; milieu : la porte au milieu.
const METIERS := {
	"konbini": {"id": 0, "noms": ["Konbini 24", "Supérette Lune", "Mini-Marché Néo", "Épicerie de Nuit"], "icone": "24", "h": 2, "rideau": false, "D": 6.5,
		"cadre": Color(0.9, 0.91, 0.93), "cadre_mat": "cadre", "allege": 0.3, "bandeau": "caisson", "f": Color(0.95, 0.97, 1.0), "e": Color(0.08, 0.28, 0.7),
		"store": "", "drapeau": false, "acc": ["parapluies"], "lum": Color(0.88, 0.95, 1.0), "porte": 1.6},
	"laverie": {"id": 1, "noms": ["Laverie Bulle", "Lavomatic Mousse", "Lave-Linge Express", "Laverie du Canal"], "icone": "machine", "h": 2, "rideau": false, "D": 5.0,
		"cadre": Color(0.82, 0.88, 0.95), "cadre_mat": "cadre", "allege": 0.0, "bandeau": "caisson", "f": Color(0.75, 0.9, 1.0), "e": Color(0.05, 0.22, 0.5),
		"store": "", "drapeau": true, "acc": [], "lum": Color(0.9, 0.96, 1.0), "porte": 1.0},
	"ramen": {"id": 2, "noms": ["Ramen Kaze", "Ichiban Ramen", "Nouilles Tonkotsu", "Ramen Yokocho", "Le Bol de Minuit"], "icone": "bol", "h": 1, "rideau": true, "D": 5.5,
		"cadre": Color(0.3, 0.18, 0.1), "cadre_mat": "bois", "allege": 0.55, "bandeau": "peinte", "f": Color(0.25, 0.14, 0.08), "e": Color(0.96, 0.9, 0.78),
		"store": "", "drapeau": false, "acc": ["lanternes", "noren", "chevalet"], "lum": Color(1.0, 0.72, 0.45), "porte": 1.0},
	"fleuriste": {"id": 3, "noms": ["Fleurs de Néon", "Le Jardin Suspendu", "Pétales & Pixels"], "icone": "fleur", "h": 0, "rideau": true, "D": 5.0,
		"cadre": Color(0.12, 0.3, 0.18), "cadre_mat": "cadre", "allege": 0.4, "bandeau": "peinte", "f": Color(0.13, 0.32, 0.19), "e": Color(0.95, 0.92, 0.8),
		"store": "raye", "s": Color(0.1, 0.38, 0.2), "drapeau": false, "acc": ["fleurs"], "lum": Color(1.0, 0.96, 0.88), "porte": 1.1},
	"pharmacie": {"id": 4, "noms": ["Pharmacie du Quai", "Pharmacie Néo", "Pharmacie des Hauts", "Pharmacie Lotus"], "icone": "croix", "h": 1, "rideau": false, "D": 6.0,
		"cadre": Color(0.93, 0.94, 0.95), "cadre_mat": "cadre", "allege": 0.3, "bandeau": "caisson", "f": Color(0.93, 1.0, 0.95), "e": Color(0.0, 0.45, 0.2),
		"store": "", "drapeau": false, "acc": ["croix"], "lum": Color(0.95, 1.0, 0.97), "porte": 1.4},
	"electronique": {"id": 5, "noms": ["Holo-Tech", "Puces & Circuits", "Implants Kobayashi", "Électro Sakura", "Robo-Pièces"], "icone": "puce", "h": 1, "rideau": true, "D": 6.0,
		"cadre": Color(0.05, 0.05, 0.06), "cadre_mat": "cadre", "allege": 0.25, "bandeau": "neon", "f": Color(0.04, 0.04, 0.05), "e": Color(0.15, 0.85, 1.0),
		"store": "", "drapeau": true, "acc": [], "lum": Color(0.6, 0.8, 1.0), "porte": 1.2},
	"mode": {"id": 6, "noms": ["Maison Sora", "Atelier Kimono", "Néo-Couture", "Kaze Mode", "Studio Haru"], "icone": "cintre", "h": 0, "rideau": false, "D": 6.0,
		"cadre": Color(0.06, 0.06, 0.07), "cadre_mat": "cadre", "allege": 0.0, "bandeau": "or", "f": Color(0.05, 0.05, 0.06), "e": Color(0.85, 0.68, 0.32),
		"store": "", "drapeau": false, "acc": ["plantes"], "lum": Color(1.0, 0.9, 0.78), "porte": 1.4, "milieu": true},
	"cafe": {"id": 7, "noms": ["Café Nuage", "Café Pixel", "Le Grain de Riz", "Café des Lanternes", "Kissa Hoshi"], "icone": "tasse", "h": 1, "rideau": false, "D": 6.0,
		"cadre": Color(0.35, 0.22, 0.12), "cadre_mat": "bois", "allege": 0.45, "bandeau": "peinte", "f": Color(0.12, 0.22, 0.16), "e": Color(0.95, 0.88, 0.7),
		"store": "raye", "s": Color(0.1, 0.25, 0.17), "drapeau": false, "acc": ["chevalet"], "lum": Color(1.0, 0.76, 0.5), "porte": 1.0},
	"boulangerie": {"id": 8, "noms": ["Boulangerie Lune", "Pain d'Or", "Fournil Néon"], "icone": "croissant", "h": 5, "rideau": true, "D": 5.0,
		"cadre": Color(0.45, 0.28, 0.15), "cadre_mat": "cadre", "allege": 0.5, "bandeau": "peinte", "f": Color(0.88, 0.82, 0.68), "e": Color(0.42, 0.22, 0.08),
		"store": "raye", "s": Color(0.55, 0.3, 0.14), "drapeau": false, "acc": ["chevalet"], "lum": Color(1.0, 0.82, 0.55), "porte": 1.0},
	"bulles": {"id": 9, "noms": ["Bulles & Perles", "Thé Pop", "Tapioca Club"], "icone": "gobelet", "h": 1, "rideau": true, "D": 5.0,
		"cadre": Color(0.98, 0.72, 0.8), "cadre_mat": "cadre", "allege": 0.4, "bandeau": "caisson", "f": Color(1.0, 0.86, 0.9), "e": Color(0.82, 0.18, 0.45),
		"store": "uni", "s": Color(0.45, 0.82, 0.72), "drapeau": false, "acc": ["comptoir"], "lum": Color(1.0, 0.9, 0.95), "porte": 1.0},
	"librairie": {"id": 10, "noms": ["Manga Mania", "Les Mille Pages", "Bouquinerie Kumo"], "icone": "livre", "h": 0, "rideau": false, "D": 6.0,
		"cadre": Color(0.12, 0.22, 0.16), "cadre_mat": "cadre", "allege": 0.45, "bandeau": "or", "f": Color(0.12, 0.22, 0.16), "e": Color(0.88, 0.72, 0.36),
		"store": "uni", "s": Color(0.12, 0.22, 0.16), "drapeau": false, "acc": ["livres"], "lum": Color(1.0, 0.82, 0.6), "porte": 1.0},
	"tatoueur": {"id": 11, "noms": ["Encre Holo", "Tatouages Ryu", "Aiguille d'Or"], "icone": "encre", "h": 3, "rideau": true, "D": 5.0,
		"cadre": Color(0.05, 0.05, 0.05), "cadre_mat": "cadre", "allege": 0.5, "bandeau": "neon", "f": Color(0.04, 0.04, 0.04), "e": Color(1.0, 0.25, 0.75),
		"store": "", "drapeau": true, "acc": [], "lum": Color(1.0, 0.5, 0.85), "porte": 0.95},
	"reparation": {"id": 12, "noms": ["Réparations Robots", "Atelier Boulon", "Docteur Circuit", "Rouages & Fils"], "icone": "cle", "h": 0, "rideau": true, "D": 6.0,
		"cadre": Color(0.4, 0.42, 0.45), "cadre_mat": "cadre", "allege": 0.6, "bandeau": "peinte", "f": Color(0.95, 0.55, 0.1), "e": Color(0.08, 0.08, 0.1),
		"store": "", "drapeau": true, "acc": ["caisses"], "lum": Color(1.0, 0.75, 0.5), "porte": 1.4},
	"epicerie": {"id": 13, "noms": ["Épicerie Tanaka", "Primeur du Port", "Marché Haruki", "Fruits du Soleil"], "icone": "pomme", "h": 1, "rideau": true, "D": 6.0,
		"cadre": Color(0.6, 0.1, 0.1), "cadre_mat": "cadre", "allege": 0.45, "bandeau": "peinte", "f": Color(0.62, 0.1, 0.1), "e": Color(0.98, 0.95, 0.85),
		"store": "raye", "s": Color(0.72, 0.08, 0.1), "drapeau": false, "acc": ["fruits"], "lum": Color(1.0, 0.95, 0.85), "porte": 1.0},
	"jeux": {"id": 14, "noms": ["Salle Pixel", "Jeux Néo-Rétro", "Bip-Bip Arcade"], "icone": "manette", "h": 3, "rideau": true, "D": 5.5,
		"cadre": Color(0.05, 0.05, 0.06), "cadre_mat": "cadre", "allege": 0.3, "bandeau": "neon", "f": Color(0.04, 0.04, 0.05), "e": Color(0.6, 0.35, 1.0),
		"store": "", "drapeau": true, "acc": [], "lum": Color(0.8, 0.5, 1.0), "porte": 1.4},
	"karaoke": {"id": 15, "noms": ["Karaoké Étoile", "Chante-Chante", "Micro d'Argent"], "icone": "micro", "h": 3, "rideau": true, "D": 5.0,
		"cadre": Color(0.25, 0.08, 0.3), "cadre_mat": "cadre", "allege": 0.5, "bandeau": "neon", "f": Color(0.08, 0.03, 0.1), "e": Color(1.0, 0.3, 0.85),
		"store": "", "drapeau": true, "acc": [], "lum": Color(0.75, 0.45, 1.0), "porte": 1.0},
	"sushi": {"id": 16, "noms": ["Sushi Maru", "Sushi Tournant", "Maki & Co"], "icone": "sushi", "h": 1, "rideau": false, "D": 6.0,
		"cadre": Color(0.75, 0.6, 0.42), "cadre_mat": "bois_clair", "allege": 0.5, "bandeau": "peinte", "f": Color(0.93, 0.9, 0.84), "e": Color(0.08, 0.12, 0.32),
		"store": "", "drapeau": false, "acc": ["noren", "lanternes"], "lum": Color(1.0, 0.92, 0.8), "porte": 1.0},
	"agence": {"id": 17, "noms": ["Agence Orbite", "Néo-Immobilier", "Assurances Prisme", "Voyages Comète"], "icone": "maison", "h": 0, "rideau": false, "D": 6.0,
		"cadre": Color(0.15, 0.16, 0.18), "cadre_mat": "cadre", "allege": 0.0, "bandeau": "peinte", "f": Color(0.15, 0.16, 0.18), "e": Color(0.95, 0.95, 0.97),
		"store": "", "drapeau": false, "acc": ["plantes"], "lum": Color(0.92, 0.96, 1.0), "porte": 1.2, "milieu": true},
	"coiffeur": {"id": 18, "noms": ["Ciseaux d'Argent", "Coiffure Comète", "Salon Mirai"], "icone": "ciseaux", "h": 0, "rideau": false, "D": 5.5,
		"cadre": Color(0.95, 0.95, 0.95), "cadre_mat": "cadre", "allege": 0.35, "bandeau": "peinte", "f": Color(0.95, 0.95, 0.95), "e": Color(0.15, 0.15, 0.2),
		"store": "uni", "s": Color(0.1, 0.12, 0.28), "drapeau": false, "acc": ["barbier"], "lum": Color(1.0, 0.94, 0.9), "porte": 1.0},
	"jus": {"id": 19, "noms": ["Jus Néon", "Bar à Jus Mangue", "Smoothie Kiwi"], "icone": "agrume", "h": 1, "rideau": true, "D": 5.0,
		"cadre": Color(0.98, 0.55, 0.08), "cadre_mat": "cadre", "allege": 0.4, "bandeau": "caisson", "f": Color(1.0, 0.9, 0.4), "e": Color(0.12, 0.45, 0.12),
		"store": "raye", "s": Color(0.95, 0.5, 0.05), "drapeau": false, "acc": ["comptoir"], "lum": Color(1.0, 0.95, 0.8), "porte": 1.0},
	"poissonnerie": {"id": 20, "noms": ["Poissonnerie du Quai", "La Criée", "Marée Fraîche"], "icone": "poisson", "h": 5, "rideau": true, "D": 5.5,
		"cadre": Color(0.1, 0.25, 0.5), "cadre_mat": "cadre", "allege": 0.5, "bandeau": "peinte", "f": Color(0.1, 0.25, 0.5), "e": Color(0.97, 0.97, 0.97),
		"store": "raye", "s": Color(0.1, 0.3, 0.6), "drapeau": false, "acc": ["glace"], "lum": Color(0.88, 0.95, 1.0), "porte": 1.2},
	"cybercafe": {"id": 21, "noms": ["Cybercafé Data", "Le Terminal", "Réseau 404"], "icone": "ecran", "h": 2, "rideau": false, "D": 6.0,
		"cadre": Color(0.05, 0.06, 0.1), "cadre_mat": "cadre", "allege": 0.4, "bandeau": "neon", "f": Color(0.04, 0.05, 0.08), "e": Color(0.2, 0.6, 1.0),
		"store": "", "drapeau": true, "acc": [], "lum": Color(0.55, 0.7, 1.0), "porte": 1.0},
	"a_louer": {"id": 22, "noms": ["À LOUER"], "icone": "maison", "h": 4, "rideau": false, "D": 5.0,
		"cadre": Color(0.4, 0.4, 0.42), "cadre_mat": "cadre", "allege": 0.4, "bandeau": "vide", "f": Color(0.55, 0.55, 0.56), "e": Color(0.75, 0.1, 0.1),
		"store": "", "drapeau": false, "acc": [], "lum": Color(0.9, 0.9, 0.9), "porte": 1.0},
	"ferme": {"id": 23, "noms": ["Quincaillerie", "Mercerie", "Vidéo-Club"], "icone": "etoile", "h": 4, "rideau": true, "D": 4.0,
		"cadre": Color(0.3, 0.3, 0.32), "cadre_mat": "cadre", "allege": 0.3, "bandeau": "peinte", "f": Color(0.45, 0.42, 0.38), "e": Color(0.62, 0.58, 0.5),
		"store": "", "drapeau": false, "acc": [], "lum": Color(0.9, 0.9, 0.9), "porte": 1.2},
	"raviolis": {"id": 24, "noms": ["Raviolis Mama Li", "Dumplings Lotus", "Gyoza Hana"], "icone": "ravioli", "h": 1, "rideau": true, "D": 5.0,
		"cadre": Color(0.55, 0.08, 0.08), "cadre_mat": "cadre", "allege": 0.5, "bandeau": "or", "f": Color(0.55, 0.07, 0.07), "e": Color(0.95, 0.78, 0.35),
		"store": "uni", "s": Color(0.6, 0.08, 0.08), "drapeau": false, "acc": ["lanternes", "chevalet"], "lum": Color(1.0, 0.72, 0.45), "porte": 1.0},
	"bijoux": {"id": 25, "noms": ["Horlogerie Tic-Tac", "Bijoux Lune", "Perles de Jade"], "icone": "diamant", "h": 0, "rideau": true, "D": 5.0,
		"cadre": Color(0.05, 0.05, 0.06), "cadre_mat": "cadre", "allege": 0.6, "bandeau": "or", "f": Color(0.05, 0.05, 0.06), "e": Color(0.88, 0.72, 0.36),
		"store": "", "drapeau": false, "acc": ["plantes"], "lum": Color(1.0, 0.9, 0.75), "porte": 1.0, "milieu": true},
}

## Les quartiers : la largeur des boutiques (m), et les métiers qu'on y trouve (leur poids)
const QUARTIERS := {
	"ruelles": {"l": [3.2, 5.6], "m": {"ramen": 3, "raviolis": 2, "reparation": 3, "epicerie": 2, "tatoueur": 2, "laverie": 2, "electronique": 2,
		"cybercafe": 1, "bulles": 1, "coiffeur": 1, "a_louer": 1, "ferme": 2, "karaoke": 1}},
	"arcades": {"l": [4.5, 7.5], "m": {"jeux": 3, "karaoke": 2, "bulles": 2, "electronique": 3, "librairie": 2, "cybercafe": 2, "ramen": 1, "raviolis": 1,
		"konbini": 1, "mode": 1, "sushi": 1}},
	"residences": {"l": [4.8, 8.0], "m": {"konbini": 2, "laverie": 2, "boulangerie": 2, "pharmacie": 2, "fleuriste": 2, "coiffeur": 2, "cafe": 2,
		"epicerie": 2, "agence": 1, "librairie": 1, "a_louer": 1, "jus": 1}},
	"quai": {"l": [5.5, 9.0], "m": {"poissonnerie": 2, "sushi": 2, "cafe": 2, "konbini": 1, "ramen": 1, "agence": 1, "jus": 1, "epicerie": 1, "ferme": 1,
		"pharmacie": 1}},
	"hauts": {"l": [7.0, 11.5], "m": {"mode": 3, "cafe": 2, "agence": 3, "bijoux": 2, "electronique": 2, "pharmacie": 1, "fleuriste": 1, "sushi": 1,
		"librairie": 1, "bulles": 1, "boulangerie": 1}},
}
## Dans une ruelle des Ruelles (3,5 m de large) : de petites boutiques, rien sur le pavé
const RUELLE := {"l": [2.8, 4.4], "m": {"ramen": 2, "raviolis": 2, "reparation": 3, "tatoueur": 2, "electronique": 2, "laverie": 1, "a_louer": 1, "ferme": 3,
	"epicerie": 1}}


# =================================================================== le lot (un maillage par îlot et par matière)

## Des triangles rassemblés par matière : la position, la normale, la tangente, les deux UV, la couleur
class Lot:
	var surfaces: Dictionary = {}

	## (des Array ordinaires pendant la construction : on y ajoute sans les recopier ; tassés à la fin)
	func _s(cle: String) -> Array:
		if not surfaces.has(cle):
			surfaces[cle] = [[], [], [], [], [], [], []]
		return surfaces[cle]

	## Un triangle ; nrm : la normale qu'il doit montrer (le sens est remis d'après elle)
	func tri(cle: String, a: Vector3, b: Vector3, c: Vector3, nrm: Vector3, tg: Vector3, ua: Vector2, ub: Vector2, uc: Vector2, col: Color, uv2: Vector2) -> void:
		var s: Array = _s(cle)
		var v: Array = s[0]
		var nn: Array = s[1]
		var tt: Array = s[2]
		var u1: Array = s[3]
		var u2: Array = s[4]
		var cc: Array = s[5]
		if (b - a).cross(c - a).dot(nrm) > 0.0:
			# (Godot : la face avant tourne dans le sens des aiguilles d'une montre, vue de devant)
			var t: Vector3 = b
			b = c
			c = t
			var tu: Vector2 = ub
			ub = uc
			uc = tu
		var ind: Array = s[6]
		var i0: int = v.size()
		ind.append(i0)
		ind.append(i0 + 1)
		ind.append(i0 + 2)
		v.append(a)
		v.append(b)
		v.append(c)
		for _k in range(3):
			nn.append(nrm)
			tt.append(tg.x)
			tt.append(tg.y)
			tt.append(tg.z)
			tt.append(1.0)
			cc.append(col)
			u2.append(uv2)
		u1.append(ua)
		u1.append(ub)
		u1.append(uc)

	## Un rectangle (a b c d dans l'ordre du tour) : quatre sommets, deux triangles
	func quad(cle: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, nrm: Vector3, tg: Vector3, ua: Vector2, ub: Vector2, uc: Vector2, ud: Vector2,
			col: Color = Color.WHITE, uv2: Vector2 = Vector2.ZERO) -> void:
		var s: Array = _s(cle)
		var v: Array = s[0]
		var nn: Array = s[1]
		var tt: Array = s[2]
		var u1: Array = s[3]
		var u2: Array = s[4]
		var cc: Array = s[5]
		var ind: Array = s[6]
		var i0: int = v.size()
		v.append(a)
		v.append(b)
		v.append(c)
		v.append(d)
		u1.append(ua)
		u1.append(ub)
		u1.append(uc)
		u1.append(ud)
		for _k in range(4):
			nn.append(nrm)
			tt.append(tg.x)
			tt.append(tg.y)
			tt.append(tg.z)
			tt.append(1.0)
			cc.append(col)
			u2.append(uv2)
		# (Godot : la face avant tourne dans le sens des aiguilles d'une montre, vue de devant)
		if (b - a).cross(c - a).dot(nrm) > 0.0:
			ind.append_array([i0, i0 + 2, i0 + 1, i0, i0 + 3, i0 + 2])
		else:
			ind.append_array([i0, i0 + 1, i0 + 2, i0, i0 + 2, i0 + 3])

	## Une boîte (xf : son milieu et son orientation ; taille ; UV en mètres). faces : les faces à garder
	## (bits : 1 -x, 2 +x, 4 -y, 8 +y, 16 -z, 32 +z, dans le repère de la boîte).
	func boite(cle: String, xf: Transform3D, taille: Vector3, col: Color = Color.WHITE, faces: int = 63, uv2: Vector2 = Vector2.ZERO) -> void:
		var h: Vector3 = taille * 0.5
		for ax in range(3):
			for sg in [-1, 1]:
				if (faces & (1 << (ax * 2 + (1 if sg > 0 else 0)))) == 0:
					continue
				var n := Vector3.ZERO
				n[ax] = float(sg)
				var u: Vector3 = Vector3(0, 0, 1) if ax == 0 else Vector3(1, 0, 0)
				var w: Vector3 = Vector3(0, 0, 1) if ax == 1 else Vector3(0, 1, 0)
				var c0: Vector3 = n * h
				var hu: float = absf(h.dot(u))
				var hv: float = absf(h.dot(w))
				var nw: Vector3 = (xf.basis * n).normalized()
				var tg: Vector3 = (xf.basis * u).normalized()
				var p0: Vector3 = xf * (c0 - u * hu - w * hv)
				var p1: Vector3 = xf * (c0 + u * hu - w * hv)
				var p2: Vector3 = xf * (c0 + u * hu + w * hv)
				var p3: Vector3 = xf * (c0 - u * hu + w * hv)
				quad(cle, p0, p1, p2, p3, nw, tg, Vector2(0, 0), Vector2(2.0 * hu, 0), Vector2(2.0 * hu, 2.0 * hv), Vector2(0, 2.0 * hv), col, uv2)

	## Un cylindre dressé (sa base en « at »), sans le fond
	func cyl(cle: String, at: Vector3, r0: float, r1: float, haut: float, cotes: int, col: Color = Color.WHITE, uv2: Vector2 = Vector2.ZERO) -> void:
		var circ: float = TAU * maxf(r0, r1)
		for i in range(cotes):
			var a0: float = TAU * i / cotes
			var a1: float = TAU * (i + 1) / cotes
			var d0 := Vector3(cos(a0), 0, sin(a0))
			var d1 := Vector3(cos(a1), 0, sin(a1))
			var nm: Vector3 = ((d0 + d1) * 0.5).normalized()
			var tg: Vector3 = Vector3.UP.cross(nm)
			quad(cle, at + d0 * r0, at + d1 * r0, at + d1 * r1 + Vector3.UP * haut, at + d0 * r1 + Vector3.UP * haut, nm, tg,
				Vector2(circ * i / cotes, 0), Vector2(circ * (i + 1) / cotes, 0), Vector2(circ * (i + 1) / cotes, haut), Vector2(circ * i / cotes, haut), col, uv2)
			if r1 > 0.001:
				tri(cle, at + Vector3.UP * haut, at + d0 * r1 + Vector3.UP * haut, at + d1 * r1 + Vector3.UP * haut, Vector3.UP, Vector3.RIGHT,
					Vector2.ZERO, Vector2(d0.x, d0.z) * r1, Vector2(d1.x, d1.z) * r1, col, uv2)

	## Une petite boule (un fruit, une fleur, une lanterne, un buisson) ; anneaux, côtés : sa finesse
	func boule(cle: String, c: Vector3, r: Vector3, col: Color = Color.WHITE, anneaux: int = 3, cotes: int = 6) -> void:
		for j in range(anneaux):
			var t0: float = PI * j / anneaux
			var t1: float = PI * (j + 1) / anneaux
			for i in range(cotes):
				var a0: float = TAU * i / cotes
				var a1: float = TAU * (i + 1) / cotes
				var q: Array = []
				for tc in [[t0, a0], [t0, a1], [t1, a1], [t1, a0]]:
					q.append(Vector3(sin(tc[0]) * cos(tc[1]), cos(tc[0]), sin(tc[0]) * sin(tc[1])))
				var nm: Vector3 = ((q[0] as Vector3) + (q[1] as Vector3) + (q[2] as Vector3) + (q[3] as Vector3)).normalized()
				var tg: Vector3 = Vector3.UP.cross(nm).normalized() if absf(nm.y) < 0.99 else Vector3.RIGHT
				quad(cle, c + (q[0] as Vector3) * r, c + (q[1] as Vector3) * r, c + (q[2] as Vector3) * r, c + (q[3] as Vector3) * r, nm, tg,
					Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN, col)

	func vide() -> bool:
		return surfaces.is_empty()

	func triangles() -> int:
		var t: int = 0
		for k in surfaces:
			t += int(((surfaces[k] as Array)[6] as Array).size() / 3.0)
		return t

	## Le maillage (une surface par matière)
	func maillage(mats: Dictionary) -> ArrayMesh:
		var m := ArrayMesh.new()
		for k in surfaces:
			var s: Array = surfaces[k]
			if (s[0] as Array).is_empty():
				continue
			var arr: Array = []
			arr.resize(Mesh.ARRAY_MAX)
			arr[Mesh.ARRAY_VERTEX] = PackedVector3Array(s[0])
			arr[Mesh.ARRAY_NORMAL] = PackedVector3Array(s[1])
			arr[Mesh.ARRAY_TANGENT] = PackedFloat32Array(s[2])
			arr[Mesh.ARRAY_TEX_UV] = PackedVector2Array(s[3])
			arr[Mesh.ARRAY_TEX_UV2] = PackedVector2Array(s[4])
			arr[Mesh.ARRAY_COLOR] = PackedColorArray(s[5])
			arr[Mesh.ARRAY_INDEX] = PackedInt32Array(s[6])
			# (compressés : positions et UV sur 16 bits, normales et tangentes repliées : deux fois moins de mémoire)
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
			m.surface_set_material(m.get_surface_count() - 1, mats[str(k)])
		surfaces.clear()
		return m


# =================================================================== la construction

var N: Node3D
var boutiques: Array = []                 # {metier, nom, centre, n, s0, s1, porte, ilot, quartier, ruelle}
var facades: Array = []                   # {depart, le_long, n, L, quartier, ruelle, intervalles}
var stats: Dictionary = {}
var mats: Dictionary = {}
var _lots: Dictionary = {}                # Vector2i (îlot) -> [lot du relief, lot des vitres, lot des flaques, centre (monde)]
var _rng := RandomNumberGenerator.new()
var _obst: Array = []                     # AABB (monde) des choses posées près des façades
var _obst_grille: Dictionary = {}         # Vector2i -> [indices]
var _segs: Array = []                     # [a, b] (monde, x z) : les chemins des passants
var _segs_grille: Dictionary = {}
var _arrets: Array = []                   # Vector3 : là où quelqu'un s'arrête (un lieu, un objet qu'on utilise)
var _arrets_grille: Dictionary = {}
var _rects: Array = []                    # les emprises des immeubles (repère de l'île) [x0, z0, x1, z1]
var _rects_grille: Dictionary = {}        # (repère de l'île) Vector2i -> [indices]
var _places: Dictionary = {}              # Vector2i -> [[métier, position]] : pour ne pas répéter un métier trop près
var _noms_faits: Dictionary = {}          # métier -> combien de fois
var _noms_pos: Dictionary = {}            # nom -> [là où il est déjà]
var _lumieres: Array = []                 # les matières qui suivent la nuit
var nb_collisions: int = 0
const CASE := 12.0


func build(neo: Node3D) -> Dictionary:
	var t0: int = Time.get_ticks_msec()
	var mem0: float = Performance.get_monitor(Performance.MEMORY_STATIC)
	N = neo
	name = "Neo_boutiques_v249"
	_rng.seed = 24949
	_matieres()
	_recenser_obstacles()
	_recenser_chemins()
	for bt in N.batiments:
		var i: int = _rects.size()
		_rects.append(bt["rect"])
		var rr: Array = bt["rect"]
		for kx in range(int(floor(float(rr[0]) / CASE)), int(floor(float(rr[2]) / CASE)) + 1):
			for kz in range(int(floor(float(rr[1]) / CASE)), int(floor(float(rr[3]) / CASE)) + 1):
				var k := Vector2i(kx, kz)
				if not _rects_grille.has(k):
					_rects_grille[k] = []
				(_rects_grille[k] as Array).append(i)
	var t1: int = Time.get_ticks_msec()
	_trouver_facades()
	var t2: int = Time.get_ticks_msec()
	for f in facades:
		_remplir(f)
	var t3: int = Time.get_ticks_msec()
	var tri: int = 0
	for cle in _lots:
		tri += _poser_ilot(cle)
	stats = {"boutiques": boutiques.size(), "facades": facades.size(), "triangles": tri, "ms": Time.get_ticks_msec() - t0,
		"ilots": _lots.size(), "obstacles": _obst.size(), "chemins": _segs.size(), "collisions": nb_collisions,
		"ms_recensement": t1 - t0, "ms_facades": t2 - t1, "ms_boutiques": t3 - t2, "ms_maillages": Time.get_ticks_msec() - t3,
		"mo": snappedf((Performance.get_monitor(Performance.MEMORY_STATIC) - mem0) / 1048576.0, 0.1)}
	_lots.clear()
	# (ce qui n'a servi qu'à poser : rendu à la mémoire)
	for g in [_obst, _segs, _arrets, _rects]:
		(g as Array).clear()
	for g2 in [_obst_grille, _segs_grille, _arrets_grille, _rects_grille, _places, _noms_pos]:
		(g2 as Dictionary).clear()
	print("ILE_MANGA_V249: les boutiques de Néopolis : %d boutiques sur %d façades, %d triangles, %d îlots, %d ms" % [boutiques.size(), facades.size(), tri, int(stats["ilots"]), int(stats["ms"])])
	# V250 : on entre dans chacune (sa porte, pour maisons_v81 ; la boutique est bâtie derrière sa vitrine)
	var t4: int = Time.get_ticks_msec()
	stats["portes"] = int(load("res://scripts/neo/boutiques_dedans_v250.gd").portes(self))
	stats["ms_portes"] = Time.get_ticks_msec() - t4
	return stats


func _matieres() -> void:
	var image: Texture2D = _image_enseignes()
	var vit := ShaderMaterial.new()
	vit.shader = load("res://shaders/vitrine_v249.gdshader")
	vit.set_shader_parameter("atlas", image)
	mats["vitrine"] = vit
	var toile := ShaderMaterial.new()
	toile.shader = load("res://shaders/toile_v249.gdshader")
	mats["toile"] = toile
	var lettres := ShaderMaterial.new()
	lettres.shader = load("res://shaders/lettres_v249.gdshader")
	lettres.set_shader_parameter("atlas", image)
	mats["lettres"] = lettres
	var neon := ShaderMaterial.new()
	neon.shader = load("res://shaders/neon_v249.gdshader")
	neon.set_shader_parameter("atlas", image)
	mats["neon"] = neon
	var flaque := ShaderMaterial.new()
	flaque.shader = load("res://shaders/flaque_v249.gdshader")
	mats["flaque"] = flaque
	_lumieres = [vit, toile, lettres, neon, flaque]
	var peint := StandardMaterial3D.new()
	peint.vertex_color_use_as_albedo = true
	peint.roughness = 0.6
	mats["peint"] = peint
	var cadre := StandardMaterial3D.new()
	cadre.vertex_color_use_as_albedo = true
	cadre.roughness = 0.32
	cadre.metallic = 0.45
	mats["cadre"] = cadre
	var lueur := StandardMaterial3D.new()
	lueur.vertex_color_use_as_albedo = true
	lueur.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mats["lueur"] = lueur
	var granit := StandardMaterial3D.new()
	granit.albedo_color = Color(0.15, 0.15, 0.16)
	granit.roughness = 0.42
	granit.metallic = 0.05
	mats["granit"] = granit
	for k in ["bois", "bois_clair", "metal_noir", "chrome", "beton_clair", "metal", "herbe", "terre_bac"]:
		mats[k] = Kit.mat(k)


## L'image des enseignes : importée (le jeu exporté), ou lue directement (une copie d'essai pas encore importée,
## comme celle du casque) ; null si elle manque (les lettres ne sont alors pas dessinées)
static func _image_enseignes() -> Texture2D:
	if ResourceLoader.exists(Atlas.IMAGE):
		var t: Variant = load(Atlas.IMAGE)
		if t is Texture2D:
			return t
	var chemin: String = ProjectSettings.globalize_path(Atlas.IMAGE)
	if not FileAccess.file_exists(chemin):
		return null
	var img := Image.load_from_file(chemin)
	if img == null or img.is_empty():
		return null
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## La nuit, l'heure (neo_v94._lights_tick)
func regler(nuit: float, heure: float) -> void:
	for m in _lumieres:
		(m as ShaderMaterial).set_shader_parameter("nuit", nuit)
	(mats["vitrine"] as ShaderMaterial).set_shader_parameter("heure", heure)
	(mats["flaque"] as ShaderMaterial).set_shader_parameter("heure", heure)
	var k: float = lerpf(1.0, 2.6, nuit)
	(mats["lueur"] as StandardMaterial3D).albedo_color = Color(k, k, k)


# =================================================================== ce qui est déjà là

static func _cle(x: float, z: float) -> Vector2i:
	return Vector2i(int(floor(x / CASE)), int(floor(z / CASE)))


func _recenser_obstacles() -> void:
	var pile: Array = [N]
	while not pile.is_empty():
		var n: Node = pile.pop_back()
		for c in n.get_children():
			if c == self:
				continue
			pile.append(c)
		if not (n is CollisionShape3D) or (n as CollisionShape3D).shape == null:
			continue
		var cs := n as CollisionShape3D
		var b := AABB()
		if cs.shape is BoxShape3D:
			var sz: Vector3 = (cs.shape as BoxShape3D).size
			b = AABB(-sz * 0.5, sz)
		elif cs.shape is CylinderShape3D:
			var cy := cs.shape as CylinderShape3D
			b = AABB(Vector3(-cy.radius, -cy.height * 0.5, -cy.radius), Vector3(cy.radius * 2.0, cy.height, cy.radius * 2.0))
		elif cs.shape is CapsuleShape3D:
			var cp := cs.shape as CapsuleShape3D
			b = AABB(Vector3(-cp.radius, -cp.height * 0.5, -cp.radius), Vector3(cp.radius * 2.0, cp.height, cp.radius * 2.0))
		elif cs.shape is SphereShape3D:
			var r: float = (cs.shape as SphereShape3D).radius
			b = AABB(Vector3(-r, -r, -r), Vector3(r, r, r) * 2.0)
		else:
			continue
		if not cs.is_inside_tree():
			continue
		b = cs.global_transform * b
		# (les immeubles eux-mêmes, et ce qui est loin au-dessus du trottoir, ne comptent pas)
		if b.size.y > 7.5 or b.size.x > 12.0 or b.size.z > 12.0 or b.position.y > IleScript.Y0 + 3.0:
			continue
		var i: int = _obst.size()
		_obst.append(b)
		var k0: Vector2i = _cle(b.position.x, b.position.z)
		var k1: Vector2i = _cle(b.end.x, b.end.z)
		for kx in range(k0.x, k1.x + 1):
			for kz in range(k0.y, k1.y + 1):
				var k := Vector2i(kx, kz)
				if not _obst_grille.has(k):
					_obst_grille[k] = []
				(_obst_grille[k] as Array).append(i)


func _recenser_chemins() -> void:
	var v: Node = N.get("ville")
	if v != null and v.get("points") != null:
		var pts: Dictionary = v.points
		var gr: Dictionary = v.graph
		for a in gr:
			for b in gr[a]:
				if str(a) < str(b) and pts.has(a) and pts.has(b):
					_ajouter_seg(pts[a], pts[b])
		for nm in v.spots:
			var sp: Dictionary = v.spots[nm]
			if sp.has("pos"):
				_ajouter_arret(sp["pos"])
	for it in N.get("_interactions"):
		_ajouter_arret((it as Dictionary)["pos"])
	# (les portes qu'on ouvre : les tours, et celles faites à la main)
	var tr: Node = N.get("tours")
	if tr != null and tr.get("tours") != null:
		for t in tr.tours:
			_ajouter_arret((t as Dictionary)["sortie"])


func _ajouter_seg(a: Vector3, b: Vector3) -> void:
	var i: int = _segs.size()
	_segs.append([Vector2(a.x, a.z), Vector2(b.x, b.z)])
	var l: float = Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z))
	var n: int = int(ceil(l / 4.0)) + 1
	var vus: Dictionary = {}
	for k in range(n + 1):
		var p: Vector3 = a.lerp(b, float(k) / n)
		var c: Vector2i = _cle(p.x, p.z)
		if vus.has(c):
			continue
		vus[c] = true
		if not _segs_grille.has(c):
			_segs_grille[c] = []
		(_segs_grille[c] as Array).append(i)


func _ajouter_arret(p: Vector3) -> void:
	var i: int = _arrets.size()
	_arrets.append(p)
	var c: Vector2i = _cle(p.x, p.z)
	if not _arrets_grille.has(c):
		_arrets_grille[c] = []
	(_arrets_grille[c] as Array).append(i)


## Un objet posé là (rayon r, sur le trottoir) gênerait-il un passant, quelqu'un qui s'arrête, ou ce qui est
## déjà posé ?
func gene(p: Vector3, r: float) -> bool:
	var c: Vector2i = _cle(p.x, p.z)
	var q := Vector2(p.x, p.z)
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var k := Vector2i(c.x + dx, c.y + dz)
			for i in _segs_grille.get(k, []):
				var s: Array = _segs[i]
				if Geometry2D.get_closest_point_to_segment(q, s[0], s[1]).distance_to(q) < r + 0.55:
					return true
			for i in _arrets_grille.get(k, []):
				var a: Vector3 = _arrets[i]
				if Vector2(a.x, a.z).distance_to(q) < r + 0.9:
					return true
			for i in _obst_grille.get(k, []):
				var b: AABB = _obst[i]
				var g: AABB = b.grow(r + 0.15)
				if q.x > g.position.x and q.x < g.end.x and q.y > g.position.z and q.y < g.end.z:
					return true
	return false


## Ce qui est posé contre la façade, entre s0 et s1 (m le long), à moins de « prof » m d'elle : [début, fin]
func _occupe(f: Dictionary, prof: float) -> Array:
	var out: Array = []
	var dep: Vector3 = f["depart"]
	var le_long: Vector3 = f["le_long"]
	var n: Vector3 = f["n"]
	var L: float = f["L"]
	var vus: Dictionary = {}
	var k0: Vector2i = _cle(minf(dep.x, (dep + le_long * L).x) - 2.0, minf(dep.z, (dep + le_long * L).z) - 2.0)
	var k1: Vector2i = _cle(maxf(dep.x, (dep + le_long * L).x) + 2.0, maxf(dep.z, (dep + le_long * L).z) + 2.0)
	for kx in range(k0.x, k1.x + 1):
		for kz in range(k0.y, k1.y + 1):
			for i in _obst_grille.get(Vector2i(kx, kz), []):
				if vus.has(i):
					continue
				vus[i] = true
				var b: AABB = _obst[i]
				var lo: float = INF
				var hi: float = -INF
				var dmin: float = INF
				for cx in [b.position.x, b.end.x]:
					for cz in [b.position.z, b.end.z]:
						var p := Vector3(cx, dep.y, cz) - dep
						var s: float = p.dot(le_long)
						lo = minf(lo, s)
						hi = maxf(hi, s)
						dmin = minf(dmin, p.dot(n))
				if dmin < prof and dmin > -1.0 and hi > 0.0 and lo < L:
					out.append([lo, hi])
	return out


# =================================================================== les façades

func _trouver_facades() -> void:
	var portes: Array = []
	var tr: Node = N.get("tours")
	if tr != null and tr.get("tours") != null:
		for t in tr.tours:
			portes.append([(t as Dictionary)["face"], (t as Dictionary)["n"]])
	for bt in N.batiments:
		var q: String = str(bt["quartier"])
		var arcade: bool = q == "arcade"
		if bt.has("unique") or (not arcade and (not bt.has("segs") or (bt["segs"] as Array).is_empty())):
			continue
		if not (q in ["ruelles", "arcades", "residences", "quai", "hauts", "centre", "arcade"]):
			continue
		if not arcade:
			var seg0: Array = (bt["segs"] as Array)[0]
			if float(seg0[5]) - float(seg0[4]) < 4.4:
				continue
		else:
			q = "arcades"
		var r: Array = bt["rect"]
		var x0: float = r[0]
		var z0: float = r[1]
		var x1: float = r[2]
		var z1: float = r[3]
		var cotes: Array = [[Vector2((x0 + x1) * 0.5, z0), Vector2(0, -1), x1 - x0], [Vector2((x0 + x1) * 0.5, z1), Vector2(0, 1), x1 - x0],
			[Vector2(x0, (z0 + z1) * 0.5), Vector2(-1, 0), z1 - z0], [Vector2(x1, (z0 + z1) * 0.5), Vector2(1, 0), z1 - z0]]
		for cd in cotes:
			var mid: Vector2 = cd[0]
			var n2: Vector2 = cd[1]
			var L: float = cd[2]
			if L < 4.0:
				continue
			# (l'Arcade du Dragon-Pixel a sa façade sur le Boulevard : on n'y touche pas)
			if arcade and n2.x > 0.5:
				continue
			var le2 := Vector2(n2.y, -n2.x)
			var devant: float = _devant(mid, n2, le2, L, r)
			var ruelle: bool = false
			if devant < 7.0:
				if q == "ruelles" and devant >= 3.0:
					ruelle = true
				else:
					continue
			var d2: Vector2 = mid - le2 * L * 0.5
			var pied: Vector3 = N._ground(d2.x + n2.x * 0.5, d2.y + n2.y * 0.5)
			var dep: Vector3 = IleScript.W(d2.x, d2.y, pied.y)
			var f := {"depart": dep, "le_long": Vector3(le2.x, 0, le2.y), "n": Vector3(n2.x, 0, n2.y), "L": L, "quartier": "hauts" if q == "centre" else q,
				"ruelle": ruelle, "bt": bt, "ilot": Vector2i(int(floor((x0 + x1) * 0.5 / IleScript.PAS)), int(floor((z0 + z1) * 0.5 / IleScript.PAS))),
				"style": int(bt.get("style", 1)), "reserve": []}
			# la porte de la tour, si elle est de ce côté
			for pt in portes:
				var fp: Vector3 = pt[0]
				var fn: Vector3 = pt[1]
				if fn.dot(f["n"]) > 0.9 and absf((fp - dep).dot(f["n"])) < 0.6:
					var s: float = (fp - dep).dot(f["le_long"])
					if s > -2.5 and s < L + 2.5:
						(f["reserve"] as Array).append([s - 2.45, s + 2.45])
			for lp in (N.get_script() as Script).get_script_constant_map().get("PORTES_LIBRES", []):
				var pw: Vector3 = IleScript.W((lp as Vector2).x, (lp as Vector2).y, dep.y)
				if absf((pw - dep).dot(f["n"])) < 1.0:
					var s2: float = (pw - dep).dot(f["le_long"])
					if s2 > -1.0 and s2 < L + 1.0:
						(f["reserve"] as Array).append([s2 - 1.6, s2 + 1.6])
			# ce qui est déjà contre le mur (un distributeur, une borne…) : on n'y met pas de devanture
			for o in _occupe(f, 0.45):
				(f["reserve"] as Array).append([float(o[0]) - 0.15, float(o[1]) + 0.15])
			facades.append(f)


## La place libre devant un côté d'immeuble (m) : jusqu'au prochain immeuble, ou 99
func _devant(mid: Vector2, n2: Vector2, le2: Vector2, L: float, soi: Array) -> float:
	var best: float = 99.0
	for t in [0.15, 0.5, 0.85]:
		var p0: Vector2 = mid + le2 * (t - 0.5) * L
		var d: float = 0.4
		while d < 14.0:
			var p: Vector2 = p0 + n2 * d
			var dedans: bool = false
			for i in _rects_grille.get(Vector2i(int(floor(p.x / CASE)), int(floor(p.y / CASE))), []):
				var r: Array = _rects[i]
				if r == soi:
					continue
				if p.x > float(r[0]) and p.x < float(r[2]) and p.y > float(r[1]) and p.y < float(r[3]):
					dedans = true
					break
			if dedans:
				best = minf(best, d)
				break
			d += 0.5
	return best


# =================================================================== les boutiques d'une façade

func _remplir(f: Dictionary) -> void:
	var L: float = f["L"]
	var res: Array = f["reserve"]
	res.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	# les morceaux libres
	var libres: Array = []
	var s: float = 0.35
	for r in res:
		if float(r[0]) > s:
			libres.append([s, minf(float(r[0]), L - 0.35)])
		s = maxf(s, float(r[1]))
	if s < L - 0.35:
		libres.append([s, L - 0.35])
	f["intervalles"] = []
	var reg: Dictionary = RUELLE if bool(f["ruelle"]) else QUARTIERS[f["quartier"]]
	var lmin: float = float((reg["l"] as Array)[0])
	var lmax: float = float((reg["l"] as Array)[1])
	var prec: String = ""
	for lb in libres:
		var a: float = lb[0]
		var b: float = lb[1]
		var lg: float = b - a
		if lg < 2.4:
			continue
		(f["intervalles"] as Array).append([a, b])
		var nb: int = maxi(1, int(round(lg / ((lmin + lmax) * 0.5))))
		while nb > 1 and lg / nb < lmin * 0.85:
			nb -= 1
		var parts: Array = []
		var total: float = 0.0
		for k in range(nb):
			var w: float = _rng.randf_range(0.8, 1.2)
			parts.append(w)
			total += w
		var x: float = a
		_morceau_mur(f, a, b)
		for k in range(nb):
			var w2: float = lg * float(parts[k]) / total
			# (dans une ruelle, une fois sur deux, le mur reste nu : les boutiques donnent sur la rue)
			if bool(f["ruelle"]) and _rng.randf() < 0.5:
				if x > a + 0.5:
					_boite(_lot(f)[0], str(f.get("pilier", "granit")), f, x - PILIER * 0.5, x + PILIER * 0.5, 0.0, Y_CORNICHE0, 0.0, 0.18)
				x += w2
				prec = ""
				continue
			var met: String = _choisir(f, reg, x + w2 * 0.5, prec)
			prec = met
			_boutique(f, x, x + w2, met)
			x += w2


func _choisir(f: Dictionary, reg: Dictionary, s: float, prec: String) -> String:
	var p: Vector3 = (f["depart"] as Vector3) + (f["le_long"] as Vector3) * s
	var poids: Dictionary = reg["m"]
	var total: float = 0.0
	var cand: Array = []
	for m in poids:
		var w: float = float(poids[m])
		if m == prec:
			continue
		# un métier déjà là, tout près (en face, dans la même rue), compte moins ; juste à côté, pas du tout
		var kc: Vector2i = _cle(p.x, p.z)
		for dx in range(-4, 5):
			for dz in range(-4, 5):
				for e in _places.get(Vector2i(kc.x + dx, kc.y + dz), []):
					if str(e[0]) == m:
						var dd: float = (e[1] as Vector3).distance_to(p)
						if dd < 13.0:
							w = 0.0
						elif dd < 45.0:
							w *= 0.12
		if w <= 0.0:
			continue
		cand.append([m, w])
		total += w
	if cand.is_empty():
		cand = [["a_louer", 1.0]]
		total = 1.0
	var t: float = _rng.randf() * total
	var choix: String = str(cand[0][0])
	for c in cand:
		t -= float(c[1])
		if t <= 0.0:
			choix = str(c[0])
			break
	var kp: Vector2i = _cle(p.x, p.z)
	if not _places.has(kp):
		_places[kp] = []
	(_places[kp] as Array).append([choix, p])
	return choix


## Le nom : celui du métier qui n'a pas servi tout près (sinon, celui qui a servi le plus loin)
func _nommer(met: String, p: Vector3) -> String:
	var best: String = ""
	var best_d: float = -1.0
	var noms: Array = (METIERS[met] as Dictionary)["noms"]
	var depart: int = int(_noms_faits.get(met, 0))
	_noms_faits[met] = depart + 1
	for k in range(noms.size()):
		var nom: String = str(noms[(depart + k) % noms.size()])
		var d: float = INF
		for q in _noms_pos.get(nom, []):
			d = minf(d, (q as Vector3).distance_to(p))
		if d > 70.0:
			best = nom
			break
		if d > best_d:
			best_d = d
			best = nom
	if not _noms_pos.has(best):
		_noms_pos[best] = []
	(_noms_pos[best] as Array).append(p)
	return best


## Le lot d'un îlot : [relief (ombres), devantures (sans ombre), flaques]
func _lot(f: Dictionary) -> Array:
	var k: Vector2i = f["ilot"]
	if not _lots.has(k):
		_lots[k] = [Lot.new(), Lot.new(), Lot.new(), IleScript.W((k.x + 0.5) * IleScript.PAS, (k.y + 0.5) * IleScript.PAS, IleScript.Y0)]
	return _lots[k]


## Un point de la façade : s le long, y en hauteur (au-dessus du trottoir), d devant le mur
static func P(f: Dictionary, s: float, y: float, d: float) -> Vector3:
	return (f["depart"] as Vector3) + (f["le_long"] as Vector3) * s + Vector3.UP * y + (f["n"] as Vector3) * d


## Une boîte dans le repère de la façade (de s0 à s1, de y0 à y1, de d0 à d1 devant le mur) ; sans sa face
## contre le mur, sauf si « dos »
func _boite(l: Lot, cle: String, f: Dictionary, s0: float, s1: float, y0: float, y1: float, d0: float, d1: float, col: Color = Color.WHITE,
		dos: bool = false, uv2: Vector2 = Vector2.ZERO) -> void:
	var c: Vector3 = P(f, (s0 + s1) * 0.5, (y0 + y1) * 0.5, (d0 + d1) * 0.5)
	var xf := Transform3D(Basis(f["le_long"], Vector3.UP, f["n"]), c)
	var faces: int = 63 if dos else 47
	if y0 <= 0.001:
		faces &= ~4                   # (posée au sol : on ne voit jamais son dessous)
	l.boite(cle, xf, Vector3(s1 - s0, y1 - y0, d1 - d0), col, faces, uv2)


## Le pied de la façade entre a et b : les piliers des bouts, la corniche, la collision
func _morceau_mur(f: Dictionary, a: float, b: float) -> void:
	var lots: Array = _lot(f)
	var rel: Lot = lots[0]
	var pil: String = "granit" if int(f["style"]) in [0, 2] else ("metal_noir" if _rng.randf() < 0.3 else "beton_clair")
	f["pilier"] = pil
	_boite(rel, pil, f, a - PILIER * 0.5, a + PILIER * 0.5, 0.0, Y_CORNICHE0, 0.0, 0.18)
	_boite(rel, pil, f, b - PILIER * 0.5, b + PILIER * 0.5, 0.0, Y_CORNICHE0, 0.0, 0.18)
	_boite(rel, pil, f, a - PILIER * 0.5, b + PILIER * 0.5, Y_CORNICHE0, Y_CORNICHE1, 0.0, 0.24)
	# la collision : on ne marche pas dans les devantures
	var c: Vector3 = P(f, (a + b) * 0.5, 1.5, SAILLIE * 0.5)
	_col(Transform3D(Basis(f["le_long"], Vector3.UP, f["n"]), c), Vector3(b - a + PILIER, 3.0, SAILLIE))


# =================================================================== une boutique

func _boutique(f: Dictionary, s0: float, s1: float, met: String) -> void:
	var m: Dictionary = METIERS[met]
	var lots: Array = _lot(f)
	var rel: Lot = lots[0]
	var dev: Lot = lots[1]
	var fl: Lot = lots[2]
	var ruelle: bool = f["ruelle"]
	var nom: String = _nommer(met, P(f, (s0 + s1) * 0.5, 0.0, 0.0))
	var graine: float = _rng.randf()
	# le pilier entre deux boutiques (celui des bouts est posé avec le mur)
	var pil: String = str(f.get("pilier", "granit"))
	if s0 > 0.5:
		_boite(rel, pil, f, s0 - PILIER * 0.5, s0 + PILIER * 0.5, 0.0, Y_CORNICHE0, 0.0, 0.18)
	var a: float = s0 + PILIER * 0.5
	var b: float = s1 - PILIER * 0.5
	var W: float = b - a
	var cadre_mat: String = str(m["cadre_mat"])
	var cadre: Color = m["cadre"]
	# --- la porte : de côté (le plus souvent), ou au milieu ; pas devant ce qui est posé dehors
	var pw: float = minf(float(m["porte"]), maxf(W - 1.1, 0.9))
	var cotes: Array = []
	if bool(m.get("milieu", false)) and W > pw + 2.0:
		cotes = [(a + b) * 0.5]
	else:
		var gauche: bool = _rng.randf() < 0.5
		cotes = [a + 0.15 + pw * 0.5, b - 0.15 - pw * 0.5] if gauche else [b - 0.15 - pw * 0.5, a + 0.15 + pw * 0.5]
		cotes.append((a + b) * 0.5)
	var pc: float = INF
	for c in cotes:
		if not gene(P(f, float(c), 0.0, 0.9), 0.35) or not gene(P(f, float(c), 0.0, 0.5), 0.2):
			pc = float(c)
			break
	if pc == INF:
		pc = float(cotes[0])
	var p0: float = pc - pw * 0.5
	var p1: float = pc + pw * 0.5
	var al: float = float(m["allege"])
	var id: int = int(m["id"])
	var bits: int = int(m["h"]) | (8 if bool(m["rideau"]) else 0)
	var D: float = float(m["D"])
	var uv2 := Vector2(W, D)
	# --- la vitrine (de part et d'autre de la porte), son allège, ses montants
	for part in [[a, p0 - 0.06], [p1 + 0.06, b]]:
		var u0: float = part[0]
		var u1: float = part[1]
		if u1 - u0 < 0.25:
			continue
		if al > 0.01:
			var al_col: Color = cadre.darkened(0.15)
			_boite(rel, "peint" if cadre_mat == "cadre" else cadre_mat, f, u0, u1, 0.0, al, 0.0, 0.13, al_col)
			_boite(rel, "cadre", f, u0, u1, al - 0.02, al + 0.05, 0.0, 0.16, cadre.lightened(0.1))
		# (V250 : chaque vitre sait où est la porte : la boutique peinte derrière est rangée comme la vraie)
		_vitre(dev, f, a, u0, u1, al, Y_VITRE, Color(id / 255.0, graine, bits / 255.0, (pc - a) / 16.0), uv2)
		# les montants : un tous les 1,6 m au plus
		var nm: int = int(floor((u1 - u0) / 1.6))
		for k in range(1, nm + 1):
			var x: float = lerpf(u0, u1, float(k) / (nm + 1))
			_boite(rel, cadre_mat, f, x - 0.03, x + 0.03, al, Y_VITRE, 0.0, 0.1, cadre)
	# --- la porte : son cadre, sa vitre, sa barre, son seuil, l'imposte au-dessus
	_boite(rel, cadre_mat, f, p0 - 0.06, p0, 0.0, Y_VITRE, 0.0, 0.11, cadre)
	_boite(rel, cadre_mat, f, p1, p1 + 0.06, 0.0, Y_VITRE, 0.0, 0.11, cadre)
	_boite(rel, cadre_mat, f, p0, p1, Y_PORTE, Y_PORTE + 0.07, 0.0, 0.11, cadre)
	_vitre(dev, f, a, p0, p1, 0.02, Y_PORTE, Color(id / 255.0, graine, (bits | 16) / 255.0, (pc - a) / 16.0), uv2)
	_vitre(dev, f, a, p0, p1, Y_PORTE + 0.07, Y_VITRE, Color(id / 255.0, graine, bits / 255.0, (pc - a) / 16.0), uv2)
	_boite(rel, "chrome", f, pc - 0.32, pc + 0.32, 1.0, 1.04, 0.09, 0.12, Color.WHITE, true)
	for e in [-0.28, 0.28]:
		_boite(rel, "chrome", f, pc + e - 0.015, pc + e + 0.015, 1.0, 1.04, 0.04, 0.09, Color.WHITE)
	_boite(dev, "metal_noir", f, p0, p1, 0.0, 0.012, 0.0, 0.32, Color.WHITE, true)
	# le pictogramme du métier, en vinyle blanc sur la vitre de la porte
	if met != "ferme" and met != "a_louer":
		_quad_image(dev, "lettres", f, pc, 1.55, 0.052, 0.3, 0.3, Atlas.uv_icone(str(m["icone"])), Color(0.93, 0.93, 0.92), Vector2(1.0, 0.0))
	# --- la traverse, le bandeau, l'enseigne
	_boite(rel, cadre_mat, f, a, b, Y_VITRE, Y_TRAVERSE, 0.0, 0.12, cadre)
	_bandeau(rel, dev, f, a, b, m, nom, graine)
	# --- dehors : le store, l'enseigne en drapeau, ce qui dit le métier
	var store: String = str(m.get("store", ""))
	if store != "" and not ruelle:
		_store(rel, f, a, b, m, store)
	if bool(m.get("drapeau", false)) and (not ruelle or _rng.randf() < 0.7):
		_drapeau(rel, dev, f, (a + 0.45) if pc > (a + b) * 0.5 else (b - 0.45), m, graine)
	for acc in m["acc"]:
		_accessoire(rel, dev, f, str(acc), a, b, p0, p1, m)
	# --- la lumière sur le trottoir, le soir
	var lum: Color = m["lum"]
	if int(m["h"]) != 4:
		var prof: float = 1.6 if ruelle else 2.5
		var y: float = 0.016
		fl.quad("flaque", P(f, a, y, 0.15), P(f, b, y, 0.15), P(f, b, y, prof), P(f, a, y, prof), Vector3.UP, f["le_long"],
			Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), Color(lum.r, lum.g, lum.b, int(m["h"]) / 255.0), Vector2(graine, 0.0))
	# (V250 : ce qu'il faut pour bâtir la boutique derrière sa vitrine : la façade, le début de la vitrine,
	# le milieu et la largeur de la porte, l'allège, la profondeur, la graine des heures)
	boutiques.append({"metier": met, "nom": nom, "centre": P(f, (a + b) * 0.5, 1.5, 0.0), "n": f["n"], "s0": s0, "s1": s1, "porte": P(f, pc, 0.0, 0.0),
		"ilot": f["ilot"], "quartier": f["quartier"], "ruelle": ruelle, "largeur": W,
		"f": f, "a": a, "pc": pc - a, "pw": pw, "al": al, "D": D, "graine": graine})


## Une vitre (de u0 à u1 le long, de y0 à y1), la boutique derrière commence en « a »
func _vitre(l: Lot, f: Dictionary, a: float, u0: float, u1: float, y0: float, y1: float, col: Color, uv2: Vector2) -> void:
	var d: float = 0.045
	l.quad("vitrine", P(f, u0, y0, d), P(f, u1, y0, d), P(f, u1, y1, d), P(f, u0, y1, d), f["n"], f["le_long"],
		Vector2(u0 - a, y0), Vector2(u1 - a, y0), Vector2(u1 - a, y1), Vector2(u0 - a, y1), col, uv2)


## Un rectangle de l'image des enseignes posé à plat sur la façade (centre s, y ; largeur, hauteur ; d devant)
func _quad_image(l: Lot, cle: String, f: Dictionary, s: float, y: float, d: float, w: float, h: float, r: Rect2, col: Color, uv2: Vector2,
		n_signe: float = 1.0) -> void:
	var le_long: Vector3 = (f["le_long"] as Vector3) * n_signe
	var c: Vector3 = P(f, s, y, d)
	var hw: Vector3 = le_long * w * 0.5
	var hh: Vector3 = Vector3.UP * h * 0.5
	l.quad(cle, c - hw - hh, c + hw - hh, c + hw + hh, c - hw + hh, (f["n"] as Vector3) * n_signe, le_long,
		Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.end.y), Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.position.y), col, uv2)


func _bandeau(rel: Lot, dev: Lot, f: Dictionary, a: float, b: float, m: Dictionary, nom: String, graine: float) -> void:
	var st: String = m["bandeau"]
	var fc: Color = m["f"]
	var ec: Color = m["e"]
	var W: float = b - a
	var yc: float = (Y_BANDEAU0 + Y_BANDEAU1) * 0.5
	if st == "caisson":
		# un caisson lumineux : le cadre, la face qui brille, les lettres sombres dessus
		_boite(rel, "cadre", f, a, b, Y_BANDEAU0, Y_BANDEAU1, 0.0, 0.16, Color(0.85, 0.86, 0.88))
		_boite(dev, "lueur", f, a + 0.06, b - 0.06, Y_BANDEAU0 + 0.06, Y_BANDEAU1 - 0.06, 0.16, 0.168, fc)
	elif st in ["peinte", "or", "vide"]:
		_boite(rel, "bois" if str(m["cadre_mat"]) == "bois" else "peint", f, a, b, Y_BANDEAU0, Y_BANDEAU1, 0.0, 0.15, fc)
	else:
		_boite(rel, "peint", f, a, b, Y_BANDEAU0, Y_BANDEAU1, 0.0, 0.15, fc)
	if st == "vide":
		# à louer : un panneau blanc dans la vitrine, les lettres rouges
		var pw: float = minf(1.4, W * 0.6)
		_boite(dev, "peint", f, a + W * 0.5 - pw * 0.5, a + W * 0.5 + pw * 0.5, 1.5, 1.86, 0.05, 0.06, Color(0.95, 0.95, 0.93))
		var r0: Rect2 = Atlas.uv_nom(nom)
		var lw: float = minf(pw - 0.1, Atlas.largeur_nom(nom, 0.32))
		_quad_image(dev, "lettres", f, a + W * 0.5, 1.68, 0.062, lw, lw / Atlas.largeur_nom(nom, 1.0), r0, ec, Vector2(0.0, 0.0))
		return
	var hl: float = 0.6
	var lw2: float = Atlas.largeur_nom(nom, hl)
	if lw2 > W - 0.35:
		lw2 = W - 0.35
		hl = lw2 / Atlas.largeur_nom(nom, 1.0)
	var r: Rect2 = Atlas.uv_nom(nom)
	var ds: float = 0.172 if st == "caisson" else 0.155
	if st == "neon":
		var clig: float = _rng.randf_range(0.05, 1.0) if (_rng.randf() < 0.12) else 0.0
		_quad_image(dev, "neon", f, (a + b) * 0.5, yc, ds, lw2, hl, r, ec, Vector2(0.0, clig))
	else:
		_quad_image(dev, "lettres", f, (a + b) * 0.5, yc, ds, lw2, hl, r, ec, Vector2(0.0, 1.0 if st == "or" else 0.0))
	if st in ["peinte", "or"] and W > 2.6:
		# deux petites lampes col-de-cygne qui l'éclairent
		for t in [0.25, 0.75]:
			var x: float = lerpf(a, b, t)
			rel.boite("metal_noir", Transform3D(Basis(f["le_long"], Vector3.UP, f["n"]), P(f, x, Y_CORNICHE0 + 0.02, 0.35)), Vector3(0.03, 0.03, 0.5))
			_boite(rel, "metal_noir", f, x - 0.08, x + 0.08, Y_CORNICHE0 - 0.06, Y_CORNICHE0, 0.52, 0.66, Color.WHITE, true)
			_boite(dev, "lueur", f, x - 0.06, x + 0.06, Y_CORNICHE0 - 0.065, Y_CORNICHE0 - 0.058, 0.54, 0.64, Color(1.0, 0.9, 0.7))


func _store(rel: Lot, f: Dictionary, a: float, b: float, m: Dictionary, store: String) -> void:
	var col: Color = m["s"]
	var A: float = 1.35 if str(f["quartier"]) != "ruelles" else 1.0
	# pas plus loin que ce qui est posé devant (un mât, un arbre) : on le raccourcit, ou il n'y en a pas
	for k in range(5):
		var t: float = (k + 0.5) / 5.0
		var p: Vector3 = P(f, lerpf(a, b, t), 0.0, 0.0)
		for d in [0.6, 0.9, 1.2, 1.5]:
			if d > A:
				break
			var q: Vector3 = p + (f["n"] as Vector3) * d
			var c: Vector2i = _cle(q.x, q.z)
			for dx in range(-1, 2):
				for dz in range(-1, 2):
					for i in _obst_grille.get(Vector2i(c.x + dx, c.y + dz), []):
						var bb: AABB = (_obst[i] as AABB).grow(0.9)
						if q.x > bb.position.x and q.x < bb.end.x and q.z > bb.position.z and q.z < bb.end.z:
							A = minf(A, d - 0.35)
	if A < 0.7:
		return
	var y0: float = Y_TRAVERSE - 0.02
	var y1: float = y0 - A * 0.42
	var uv2 := Vector2(1.0 if store == "raye" else 0.0, 0.0)
	var w: float = b - a
	var hp: float = sqrt(A * A + (y0 - y1) * (y0 - y1))
	var pa: Vector3 = P(f, a + 0.05, y0, 0.12)
	var pb: Vector3 = P(f, b - 0.05, y0, 0.12)
	var pc: Vector3 = P(f, b - 0.05, y1, A)
	var pd: Vector3 = P(f, a + 0.05, y1, A)
	var nrm: Vector3 = ((f["n"] as Vector3) * (y0 - y1) + Vector3.UP * A).normalized()
	rel.quad("toile", pa, pb, pc, pd, nrm, f["le_long"], Vector2(0, 0), Vector2(w, 0), Vector2(w, hp), Vector2(0, hp), col, uv2)
	# le lambrequin, devant
	var lam := Vector2(3.0 if store == "raye" else 2.0, 0.0)
	rel.quad("toile", pd, pc, pc + Vector3.DOWN * 0.27, pd + Vector3.DOWN * 0.27, f["n"], f["le_long"], Vector2(0, 0), Vector2(w, 0), Vector2(w, 0.27), Vector2(0, 0.27), col, lam)
	# les joues, de chaque côté
	for e in [[a + 0.05, -1.0], [b - 0.05, 1.0]]:
		var x: float = e[0]
		var nn: Vector3 = (f["le_long"] as Vector3) * float(e[1])
		rel.tri("toile", P(f, x, y0, 0.12), P(f, x, y1, A), P(f, x, y0, A * 0.35), nn, f["n"], Vector2(0, 0), Vector2(A, 0.5), Vector2(A * 0.35, 0), col, Vector2.ZERO)
	# les bras du store
	for x2 in [a + 0.1, b - 0.1]:
		var q0: Vector3 = P(f, x2, y0 - 0.9, 0.05)
		var q1: Vector3 = P(f, x2, y1 + 0.02, A - 0.05)
		_tube(rel, "metal_noir", q0, q1, 0.018)


func _tube(l: Lot, cle: String, a: Vector3, b: Vector3, r: float) -> void:
	var d: Vector3 = b - a
	var ln: float = d.length()
	if ln < 0.001:
		return
	var y: Vector3 = d / ln
	var x: Vector3 = y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized()
	var z: Vector3 = x.cross(y)
	l.boite(cle, Transform3D(Basis(x, y, z), (a + b) * 0.5), Vector3(r * 2.0, ln, r * 2.0), Color.WHITE, 51)


func _drapeau(rel: Lot, dev: Lot, f: Dictionary, s: float, m: Dictionary, graine: float) -> void:
	# la potence, et le panneau qui pend dessous, perpendiculaire au mur (on le lit de toute la rue)
	var y: float = 3.32
	rel.boite("metal_noir", Transform3D(Basis(f["le_long"], Vector3.UP, f["n"]), P(f, s, y, 0.5)), Vector3(0.04, 0.04, 1.0))
	var col: Color = (m["cadre"] as Color) if str(m["bandeau"]) != "neon" else Color(0.06, 0.06, 0.07)
	var xf := Transform3D(Basis(f["n"], Vector3.UP, -(f["le_long"] as Vector3)), P(f, s, y - 0.4, 0.62))
	rel.boite("peint", xf, Vector3(0.6, 0.6, 0.06), col)
	var r: Rect2 = Atlas.uv_icone(str(m["icone"]))
	var ec: Color = m["e"]
	for sg in [1.0, -1.0]:
		var nrm: Vector3 = -(f["le_long"] as Vector3) * sg
		var c: Vector3 = P(f, s, y - 0.4, 0.62) + nrm * 0.033
		var u: Vector3 = (f["n"] as Vector3) * sg
		var hw: Vector3 = u * 0.22
		var hh: Vector3 = Vector3.UP * 0.22
		var cle: String = "neon" if str(m["bandeau"]) == "neon" else "lettres"
		var c2: Color = ec if cle == "neon" else (ec if ec.get_luminance() > 0.5 or col.get_luminance() < 0.4 else Color(0.95, 0.95, 0.93))
		if cle == "lettres" and col.get_luminance() > 0.6:
			c2 = ec
		dev.quad(cle, c - hw - hh, c + hw - hh, c + hw + hh, c - hw + hh, nrm, u,
			Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.end.y), Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.position.y), c2, Vector2(0.0, 0.0))


# =================================================================== ce qui dit le métier, dehors

func _accessoire(rel: Lot, dev: Lot, f: Dictionary, acc: String, a: float, b: float, p0: float, p1: float, m: Dictionary) -> void:
	var ruelle: bool = f["ruelle"]
	var bas: Basis = Basis(f["le_long"], Vector3.UP, f["n"])
	match acc:
		"lanternes":
			for x in [p0 - 0.35, p1 + 0.35]:
				if x < a + 0.2 or x > b - 0.2:
					continue
				var c: Vector3 = P(f, x, 2.55, 0.42)
				_tube(rel, "metal_noir", P(f, x, Y_TRAVERSE, 0.42), c + Vector3.UP * 0.27, 0.008)
				dev.boule("lueur", c, Vector3(0.2, 0.26, 0.2), Color(1.0, 0.16, 0.08), 6, 10)
				rel.cyl("metal_noir", c + Vector3.DOWN * 0.27, 0.075, 0.075, 0.04, 10)
				rel.cyl("metal_noir", c + Vector3.UP * 0.23, 0.075, 0.075, 0.04, 10)
		"noren":
			# trois bandes de tissu en haut de la porte
			var w: float = (p1 - p0 - 0.06) / 3.0
			var col: Color = Color(0.08, 0.12, 0.32) if str(m["noms"][0]).begins_with("Sushi") else Color(0.12, 0.1, 0.12)
			_boite(rel, "bois", f, p0, p1, Y_PORTE - 0.04, Y_PORTE, 0.12, 0.17, Color.WHITE, true)
			for k in range(3):
				var x0: float = p0 + 0.03 + k * w + 0.012
				var x1: float = x0 + w - 0.024
				rel.quad("toile", P(f, x0, Y_PORTE - 0.04, 0.15), P(f, x1, Y_PORTE - 0.04, 0.15), P(f, x1, Y_PORTE - 0.68, 0.15), P(f, x0, Y_PORTE - 0.68, 0.15),
					f["n"], f["le_long"], Vector2(0, 0), Vector2(w, 0), Vector2(w, 0.64), Vector2(0, 0.64), col, Vector2.ZERO)
			_quad_image(rel, "lettres", f, (p0 + p1) * 0.5, Y_PORTE - 0.36, 0.152, 0.3, 0.3, Atlas.uv_icone(str(m["icone"])), Color(0.95, 0.94, 0.9), Vector2.ZERO)
		"croix":
			var s: float = a + 0.5 if (p0 + p1) * 0.5 > (a + b) * 0.5 else b - 0.5
			rel.boite("metal_noir", Transform3D(bas, P(f, s, 3.35, 0.35)), Vector3(0.05, 0.05, 0.7))
			var c2: Vector3 = P(f, s, 3.35, 0.78)
			var bc := Basis(f["n"], Vector3.UP, -(f["le_long"] as Vector3))
			dev.boite("lueur", Transform3D(bc, c2), Vector3(0.66, 0.2, 0.08), Color(0.1, 0.95, 0.35))
			dev.boite("lueur", Transform3D(bc, c2), Vector3(0.2, 0.66, 0.08), Color(0.1, 0.95, 0.35))
		"barbier":
			var s2: float = p1 + 0.25 if p1 + 0.35 < b else p0 - 0.25
			var at: Vector3 = P(f, s2, 1.75, 0.16)
			_boite(rel, "chrome", f, s2 - 0.06, s2 + 0.06, 1.71, 1.75, 0.08, 0.24, Color.WHITE, true)
			rel.cyl("toile", at, 0.075, 0.075, 0.7, 10, Color.WHITE, Vector2(4.0, 0.0))
			rel.cyl("chrome", at + Vector3.UP * 0.7, 0.085, 0.05, 0.08, 10)
		_:
			if ruelle:
				return
			_dehors(rel, dev, f, acc, a, b, p0, p1, m)


## Ce qui est posé sur le trottoir (sa collision ; seulement là où personne ne passe)
func _dehors(rel: Lot, dev: Lot, f: Dictionary, acc: String, a: float, b: float, p0: float, p1: float, m: Dictionary) -> void:
	# la place : devant la vitrine, du côté opposé à la porte, sinon à côté de la porte
	var larg: float = {"chevalet": 0.6, "fleurs": 1.5, "fruits": 1.5, "plantes": 0.5, "parapluies": 0.9, "caisses": 0.9, "livres": 1.0, "glace": 1.3, "comptoir": 1.2}.get(acc, 0.8)
	var prof: float = {"chevalet": 0.5, "fleurs": 0.65, "fruits": 0.7, "plantes": 0.5, "parapluies": 0.55, "caisses": 0.6, "livres": 0.5, "glace": 0.6, "comptoir": 0.35}.get(acc, 0.6)
	var places: Array = []
	if p0 - a > larg + 0.4:
		places.append((a + p0) * 0.5)
	if b - p1 > larg + 0.4:
		places.append((p1 + b) * 0.5)
	if places.is_empty():
		return
	var s: float = places[_rng.randi() % places.size()] if acc != "plantes" else 0.0
	var d: float = 0.25 + prof * 0.5 if acc != "chevalet" else 0.75
	if acc == "plantes":
		# deux bacs, de chaque côté de la porte
		for x in [p0 - 0.45, p1 + 0.45]:
			if x - 0.25 < a or x + 0.25 > b or gene(P(f, x, 0.0, 0.5), 0.3):
				continue
			_boite(rel, "peint", f, x - 0.23, x + 0.23, 0.0, 0.55, 0.27, 0.73, Color(0.1, 0.1, 0.11), true)
			_boite(rel, "terre_bac", f, x - 0.2, x + 0.2, 0.55, 0.57, 0.3, 0.7, Color.WHITE, true)
			for j in range(3):
				var o := Vector3(_rng.randf_range(-0.08, 0.08), _rng.randf_range(0.0, 0.18), _rng.randf_range(-0.08, 0.08))
				rel.boule("herbe", P(f, x, 0.85, 0.5) + o, Vector3(0.24, 0.27, 0.24) * _rng.randf_range(0.8, 1.1), Color.WHITE, 4, 8)
			_col(Transform3D(Basis(f["le_long"], Vector3.UP, f["n"]), P(f, x, 0.45, 0.5)), Vector3(0.46, 0.9, 0.46))
		return
	var centre: Vector3 = P(f, s, 0.0, d)
	if gene(centre, maxf(larg, prof) * 0.5):
		return
	var bas: Basis = Basis(f["le_long"], Vector3.UP, f["n"])
	var h_col: float = 1.0
	match acc:
		"chevalet":
			# l'ardoise en A (ses deux panneaux se rejoignent en haut), le pictogramme à la craie des deux côtés
			for sg in [-1.0, 1.0]:
				var xf := Transform3D(bas.rotated(f["le_long"], -0.2 * sg), centre + Vector3.UP * 0.47 + (f["n"] as Vector3) * 0.12 * sg)
				rel.boite("bois", xf, Vector3(0.52, 0.92, 0.03))
				var nrm: Vector3 = (xf.basis.z * sg).normalized()
				var u: Vector3 = (xf.basis.x * sg).normalized()
				var up: Vector3 = xf.basis.y.normalized()
				var cc: Vector3 = xf.origin + nrm * 0.017 + up * 0.04
				var hw: Vector3 = u * 0.21
				var hh: Vector3 = up * 0.37
				rel.quad("peint", cc - hw - hh, cc + hw - hh, cc + hw + hh, cc - hw + hh, nrm, u, Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN, Color(0.07, 0.09, 0.08))
				var r: Rect2 = Atlas.uv_icone(str(m["icone"]))
				var c3: Vector3 = cc + nrm * 0.003 + up * 0.15
				var hw2: Vector3 = u * 0.13
				var hh2: Vector3 = up * 0.13
				rel.quad("lettres", c3 - hw2 - hh2, c3 + hw2 - hh2, c3 + hw2 + hh2, c3 - hw2 + hh2, nrm, u,
					Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.end.y), Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.position.y),
					Color(0.92, 0.92, 0.88), Vector2(1.0, 0.0))
				# trois lignes à la craie (le menu du jour)
				for k in range(3):
					var yk: Vector3 = cc + nrm * 0.003 - up * (0.06 + 0.09 * k)
					var lg: float = 0.1 + 0.06 * float(k % 2)
					rel.quad("peint", yk - u * 0.15, yk + u * lg, yk + u * lg + up * 0.018, yk - u * 0.15 + up * 0.018, nrm, u,
						Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN, Color(0.85, 0.85, 0.82))
			h_col = 0.95
		"fleurs":
			# l'étagère à gradins et ses seaux de fleurs
			_boite(rel, "bois", f, s - 0.72, s + 0.72, 0.0, 0.35, d - 0.3, d + 0.3, Color.WHITE, true)
			_boite(rel, "bois", f, s - 0.72, s + 0.72, 0.35, 0.65, d - 0.3, d, Color.WHITE, true)
			for k in range(6):
				var x: float = s - 0.55 + (k % 3) * 0.55
				var haut: bool = k < 3
				var at: Vector3 = P(f, x, 0.65 if haut else 0.35, d - 0.15 if haut else d + 0.15)
				rel.cyl("metal", at, 0.12, 0.14, 0.24, 8)
				var cf: Color = Color.from_hsv(_rng.randf(), _rng.randf_range(0.5, 0.85), _rng.randf_range(0.75, 1.0))
				for j in range(3):
					var o := Vector3(_rng.randf_range(-0.07, 0.07), 0.0, _rng.randf_range(-0.07, 0.07))
					rel.boule("peint", at + Vector3.UP * (0.32 + 0.05 * j) + o, Vector3(0.09, 0.08, 0.09), cf)
				rel.boule("herbe", at + Vector3.UP * 0.25, Vector3(0.14, 0.1, 0.14))
			h_col = 0.9
		"fruits":
			_boite(rel, "bois", f, s - 0.72, s + 0.72, 0.0, 0.62, d - 0.32, d + 0.32, Color(0.6, 0.45, 0.3), true)
			for k in range(3):
				var x: float = s - 0.48 + k * 0.48
				var xf := Transform3D(bas.rotated(f["le_long"], -0.25), P(f, x, 0.75, d))
				rel.boite("bois", xf, Vector3(0.44, 0.16, 0.56))
				var fc: Color = [Color(0.95, 0.5, 0.05), Color(0.75, 0.08, 0.08), Color(0.45, 0.7, 0.12), Color(0.95, 0.85, 0.15), Color(0.5, 0.15, 0.4)][_rng.randi() % 5]
				for j in range(6):
					var o := Vector3(float((j % 3) - 1) * 0.13, 0.11, (-0.12 if j < 3 else 0.12))
					rel.boule("peint", xf * o, Vector3(0.065, 0.06, 0.065), fc.lightened(_rng.randf_range(-0.1, 0.1)))
			h_col = 0.9
		"parapluies":
			# le porte-parapluies et le congélateur des glaces
			rel.cyl("metal", P(f, s - 0.25, 0.0, d), 0.14, 0.14, 0.55, 8)
			for k in range(4):
				var o2 := Vector3(_rng.randf_range(-0.06, 0.06), 0, _rng.randf_range(-0.06, 0.06))
				_tube(rel, "peint", P(f, s - 0.25, 0.1, d) + o2, P(f, s - 0.25, 0.95, d) + o2 * 1.8, 0.022)
			_boite(rel, "peint", f, s + 0.05, s + 0.55, 0.0, 0.85, d - 0.27, d + 0.27, Color(0.92, 0.93, 0.95), true)
			_boite(dev, "lueur", f, s + 0.07, s + 0.53, 0.86, 0.88, d - 0.25, d + 0.25, Color(0.45, 0.8, 1.0), true)
			h_col = 0.95
		"caisses":
			for k in range(3):
				var x: float = s - 0.25 + (k % 2) * 0.5
				var y: float = 0.0 if k < 2 else 0.42
				var xf2 := Transform3D(bas.rotated(Vector3.UP, _rng.randf_range(-0.15, 0.15)), P(f, x if k < 2 else s, y + 0.21, d))
				rel.boite("bois", xf2, Vector3(0.46, 0.42, 0.5))
			_boite(rel, "peint", f, s + 0.35, s + 0.7, 0.0, 0.22, d - 0.12, d + 0.12, Color(0.75, 0.1, 0.08), true)
			h_col = 0.85
		"livres":
			_boite(rel, "bois", f, s - 0.5, s + 0.5, 0.0, 0.72, d - 0.25, d + 0.25, Color.WHITE, true)
			for k in range(9):
				var x: float = s - 0.42 + k * 0.105
				var cf2: Color = Color.from_hsv(_rng.randf(), 0.55, _rng.randf_range(0.35, 0.8))
				_boite(rel, "peint", f, x - 0.045, x + 0.045, 0.72, 0.72 + _rng.randf_range(0.2, 0.27), d - 0.15, d + 0.15, cf2, true)
			h_col = 1.0
		"glace":
			_boite(rel, "peint", f, s - 0.65, s + 0.65, 0.0, 0.82, d - 0.3, d + 0.3, Color(0.9, 0.92, 0.94), true)
			_boite(rel, "peint", f, s - 0.62, s + 0.62, 0.82, 0.86, d - 0.27, d + 0.27, Color(0.82, 0.9, 0.97), true)
			for k in range(6):
				var x: float = s - 0.45 + (k % 3) * 0.45
				var z: float = d + (0.1 if k < 3 else -0.1)
				rel.boule("chrome", P(f, x, 0.89, z), Vector3(0.18, 0.04, 0.06))
			for k in range(3):
				rel.boule("peint", P(f, s - 0.5 + k * 0.5, 0.9, d + 0.2), Vector3(0.04, 0.035, 0.04), Color(0.98, 0.88, 0.15))
			h_col = 0.95
		"comptoir":
			# un comptoir sous la vitrine : on y sert dehors
			_boite(rel, "peint", f, s - 0.6, s + 0.6, 1.0, 1.05, 0.0, 0.35, (m["cadre"] as Color).darkened(0.2), true)
			for x in [s - 0.5, s + 0.5]:
				_boite(rel, "metal_noir", f, x - 0.02, x + 0.02, 0.75, 1.0, 0.0, 0.3, Color.WHITE)
			_col(Transform3D(bas, P(f, s, 1.02, 0.18)), Vector3(1.2, 0.1, 0.35))
			_ajouter_arret_local(centre)
			return
	_col(Transform3D(bas, centre + Vector3.UP * h_col * 0.5), Vector3(larg, h_col, prof))
	_ajouter_arret_local(centre)


## Une collision (avec celles de Néopolis), marquée pour les essais
func _col(xf: Transform3D, taille: Vector3) -> void:
	var cs: CollisionShape3D = N._col(xf, taille)
	cs.set_meta("boutique_v249", true)
	nb_collisions += 1


## (ce qu'on vient de poser compte aussi pour la suite : rien ne se chevauche)
func _ajouter_arret_local(p: Vector3) -> void:
	var b := AABB(p - Vector3(0.5, 0.0, 0.5), Vector3(1.0, 1.0, 1.0))
	var i: int = _obst.size()
	_obst.append(b)
	var k: Vector2i = _cle(p.x, p.z)
	if not _obst_grille.has(k):
		_obst_grille[k] = []
	(_obst_grille[k] as Array).append(i)


# =================================================================== les maillages, îlot par îlot

func _poser_ilot(cle: Vector2i) -> int:
	var lots: Array = _lots[cle]
	var tri: int = 0
	var noms: Array = ["relief", "devantures", "flaques"]
	for k in range(3):
		var l: Lot = lots[k]
		if l.vide():
			continue
		tri += l.triangles()
		var mi := MeshInstance3D.new()
		mi.name = "Boutiques_%d_%d_%s" % [cle.x, cle.y, noms[k]]
		mi.mesh = l.maillage(mats)
		# (des boîtes : rien à simplifier pour les paliers de loin ; c'est la portée qui les allège)
		mi.mesh.set_meta("vu_v211", true)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if k == 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		var b: AABB = mi.get_aabb()
		var demi: float = Vector2(b.size.x, b.size.z).length() * 0.5
		mi.visibility_range_end = PRES + demi + 20.0
		mi.visibility_range_end_margin = 15.0
		mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	return tri
