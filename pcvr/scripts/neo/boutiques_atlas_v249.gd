extends RefCounted
## V249 : où est chaque enseigne dans l'image des boutiques (textures/neo/boutiques_v249.png).
## Écrit par pcvr/tools/neo_boutiques_v249.py : ne pas modifier à la main.
## NOMS : le nom -> [sa case (deux colonnes de 1024 x 64, ligne par ligne), la part de la case
## qu'occupent ses lettres (centrées)] ; ICONES : le pictogramme -> sa case (128 x 128, en bas).

const IMAGE := "res://assets/textures/neo/boutiques_v249.png"
const NOMS := {
	"Konbini 24": [0, 0.281],
	"Supérette Lune": [1, 0.379],
	"Mini-Marché Néo": [2, 0.435],
	"Épicerie de Nuit": [3, 0.346],
	"Laverie Bulle": [4, 0.324],
	"Lavomatic Mousse": [5, 0.466],
	"Lave-Linge Express": [6, 0.489],
	"Laverie du Canal": [7, 0.411],
	"Ramen Kaze": [8, 0.307],
	"Ichiban Ramen": [9, 0.374],
	"Nouilles Tonkotsu": [10, 0.446],
	"Ramen Yokocho": [11, 0.389],
	"Le Bol de Minuit": [12, 0.397],
	"Fleurs de Néon": [13, 0.345],
	"Le Jardin Suspendu": [14, 0.465],
	"Pétales & Pixels": [15, 0.364],
	"Pharmacie du Quai": [16, 0.463],
	"Pharmacie Néo": [17, 0.379],
	"Pharmacie des Hauts": [18, 0.518],
	"Pharmacie Lotus": [19, 0.416],
	"Holo-Tech": [20, 0.258],
	"Puces & Circuits": [21, 0.411],
	"Implants Kobayashi": [22, 0.494],
	"Électro Sakura": [23, 0.364],
	"Robo-Pièces": [24, 0.327],
	"Maison Sora": [25, 0.299],
	"Atelier Kimono": [26, 0.351],
	"Néo-Couture": [27, 0.313],
	"Kaze Mode": [28, 0.274],
	"Studio Haru": [29, 0.284],
	"Café Nuage": [30, 0.267],
	"Café Pixel": [31, 0.262],
	"Le Grain de Riz": [32, 0.370],
	"Café des Lanternes": [33, 0.426],
	"Kissa Hoshi": [34, 0.289],
	"Boulangerie Lune": [35, 0.497],
	"Pain d'Or": [36, 0.232],
	"Fournil Néon": [37, 0.372],
	"Bulles & Perles": [38, 0.369],
	"Thé Pop": [39, 0.210],
	"Tapioca Club": [40, 0.330],
	"Manga Mania": [41, 0.333],
	"Les Mille Pages": [42, 0.371],
	"Bouquinerie Kumo": [43, 0.524],
	"Encre Holo": [44, 0.273],
	"Tatouages Ryu": [45, 0.373],
	"Aiguille d'Or": [46, 0.299],
	"Réparations Robots": [47, 0.496],
	"Atelier Boulon": [48, 0.360],
	"Docteur Circuit": [49, 0.385],
	"Rouages & Fils": [50, 0.421],
	"Épicerie Tanaka": [51, 0.349],
	"Primeur du Port": [52, 0.455],
	"Marché Haruki": [53, 0.367],
	"Fruits du Soleil": [54, 0.357],
	"Salle Pixel": [55, 0.258],
	"Jeux Néo-Rétro": [56, 0.394],
	"Bip-Bip Arcade": [57, 0.370],
	"Karaoké Étoile": [58, 0.339],
	"Chante-Chante": [59, 0.381],
	"Micro d'Argent": [60, 0.348],
	"Sushi Maru": [61, 0.285],
	"Sushi Tournant": [62, 0.380],
	"Maki & Co": [63, 0.250],
	"Agence Orbite": [64, 0.341],
	"Néo-Immobilier": [65, 0.366],
	"Assurances Prisme": [66, 0.446],
	"Voyages Comète": [67, 0.398],
	"Ciseaux d'Argent": [68, 0.391],
	"Coiffure Comète": [69, 0.396],
	"Salon Mirai": [70, 0.269],
	"Jus Néon": [71, 0.238],
	"Bar à Jus Mangue": [72, 0.438],
	"Smoothie Kiwi": [73, 0.358],
	"Poissonnerie du Quai": [74, 0.587],
	"La Criée": [75, 0.213],
	"Marée Fraîche": [76, 0.408],
	"Cybercafé Data": [77, 0.393],
	"Le Terminal": [78, 0.301],
	"Réseau 404": [79, 0.300],
	"Raviolis Mama Li": [80, 0.413],
	"Dumplings Lotus": [81, 0.396],
	"Gyoza Hana": [82, 0.296],
	"Horlogerie Tic-Tac": [83, 0.510],
	"Bijoux Lune": [84, 0.282],
	"Perles de Jade": [85, 0.324],
	"À LOUER": [86, 0.229],
	"Quincaillerie": [87, 0.369],
	"Mercerie": [88, 0.265],
	"Vidéo-Club": [89, 0.288],
}
const ICONES := {
	"24": 0,
	"machine": 1,
	"bol": 2,
	"fleur": 3,
	"croix": 4,
	"puce": 5,
	"cintre": 6,
	"tasse": 7,
	"croissant": 8,
	"gobelet": 9,
	"livre": 10,
	"encre": 11,
	"cle": 12,
	"pomme": 13,
	"manette": 14,
	"micro": 15,
	"sushi": 16,
	"maison": 17,
	"ciseaux": 18,
	"agrume": 19,
	"poisson": 20,
	"ecran": 21,
	"ravioli": 22,
	"diamant": 23,
	"ouvert": 24,
	"etoile": 25,
}


## Le rectangle d'un nom dans l'image (UV de 0 à 1) : [coin, taille]
static func uv_nom(nom: String) -> Rect2:
	var e: Array = NOMS[nom]
	var i: int = int(e[0])
	var part: float = float(e[1])
	var x0: float = (float(i % 2) + 0.5 - part * 0.5) * 0.5
	var y0: float = float(int(i / 2.0)) * 64.0 / 4096.0
	return Rect2(x0, y0, part * 0.5, 64.0 / 4096.0)


## Le rectangle d'un pictogramme dans l'image (UV de 0 à 1)
static func uv_icone(nom: String) -> Rect2:
	var k: int = int(ICONES[nom])
	return Rect2(float(k % 16) * 128.0 / 2048.0, (3840.0 + float(int(k / 16.0)) * 128.0) / 4096.0, 128.0 / 2048.0, 128.0 / 4096.0)


## La largeur d'un nom pour une hauteur de lettres donnée (m)
static func largeur_nom(nom: String, haut: float) -> float:
	return float((NOMS[nom] as Array)[1]) * 16.0 * haut
