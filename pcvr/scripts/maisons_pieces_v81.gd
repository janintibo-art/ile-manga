extends RefCounted
## V81 : les pièces des maisons qu'on visite (une seule construite à la fois, loin sous la mer,
## voir maisons_v81.gd). Ce fichier bâtit la pièce : sol, murs, plafond et poutres, fenêtres qui
## montrent le jour ou la nuit, la porte d'entrée, et tout le mobilier (tables, lits, armoires,
## bibliothèques, cheminée, cuisine…), dans les matériaux de la ville d'où l'on vient.
## Repère de la pièce : origine au milieu du sol, la porte d'entrée dans le mur +Z (z = D/2),
## le mur du fond en z = -D/2 ; x de -W/2 (gauche quand on entre… à droite pour qui regarde la
## porte) à +W/2. La géométrie est regroupée par matériau (une boîte à outils azur_kit_v56).

const Kit = preload("res://scripts/azur_kit_v56.gd")
const TX := "res://assets/textures/"

## Les ambiances des villes : sol, murs, plafond, poutres, bois des meubles, tapis, tableaux.
## [texture, teinte, taille d'un motif en m]
const STYLES := {
	# V169 : les maisons du Borgo d'Al Dente : les tomettes, la chaux couleur terre cuite au-dessus d'un
	# soubassement de moellons, le plafond de planches sur ses poutres, le four de terre ; aux murs,
	# l'icône du Grand Spaghetti Volant, une nature morte, le Mont Bolognaise
	"pasta": {"sol": ["maisons/tomettes.png", Color(1, 1, 1), 2.2], "mur": ["maisons/chaux_terracotta.png", Color(1, 1, 1), 3.0],
		"bas": ["azur/moellons.png", Color(0.95, 0.9, 0.84), 1.6], "plafond": ["montjoie/bois_planches.png", Color(0.78, 0.62, 0.48), 2.0],
		"poutre": Color(0.34, 0.22, 0.13), "bois": Color(0.6, 0.42, 0.28), "h": 3.0,
		"tapis": ["tazira/tapis_2.png"], "tableaux": ["beau169/pa_icone.png", "beau169/pa_nature_morte.png", "beau169/pa_volcan.png"],
		"fenetre": "volets", "foyer": "four"},
	# V169 : les arbres-maisons de l'Île Crayonnée : une pièce ronde (maisons_sud_v169 bâtit sa coque), le
	# plancher, les lambris de bois miel, le plafond en cône sur ses chevrons, les fenêtres rondes, le poêle
	"crayon": {"sol": ["montjoie/bois_planches.png", Color(0.92, 0.82, 0.68), 1.8], "mur": ["maisons/lambris_miel.png", Color(1, 1, 1), 1.4],
		"bas": ["maisons/lambris_miel.png", Color(0.85, 0.8, 0.72), 1.4], "plafond": ["montjoie/bois_planches.png", Color(0.74, 0.62, 0.5), 1.6],
		"poutre": Color(0.36, 0.24, 0.15), "bois": Color(0.62, 0.45, 0.3), "h": 2.5,
		"tapis": ["tazira/tapis_2.png", "tazira/tapis_3.png"], "tableaux": ["beau169/cr_affiche.png", "beau169/cr_dessin.png", "azur/tableau_2.png"],
		"fenetre": "rond", "foyer": "poele"},
	# V169 : les appartements abandonnés de Sombreval : le parquet terni, le papier peint damassé passé
	# (il se décolle par plaques), le lambris sombre, le plafond de plâtre taché ; aux murs, Sombreval
	# avant le comte, un vieux portrait de famille
	"sombreval": {"sol": ["maisons/parquet_chevron.png", Color(0.64, 0.6, 0.54), 2.4], "mur": ["maisons/pp_damas_bordeaux.png", Color(0.7, 0.67, 0.64), 1.8],
		"bas": ["maisons/lambris_sombre.png", Color(0.72, 0.7, 0.68), 1.4], "plafond": ["boucan/beton.png", Color(0.62, 0.62, 0.6), 3.0],
		"poutre": Color(0.22, 0.18, 0.15), "bois": Color(0.42, 0.32, 0.24), "h": 3.1, "sans_poutres": true,
		"tapis": ["chateau/tapis.png"], "tableaux": ["beau169/sv_avant.png", "beau169/sv_portrait.png", "azur/tableau_2.png"],
		"fenetre": "plomb", "foyer": "cheminee"},
	# V146 : les maisons de Pile-ou-Face (l'Île Perchée, le Far West) : un plancher de planches, le papier
	# peint damassé au-dessus d'un lambris sombre, des poutres, un poêle de fonte, les volets de bois ;
	# aux murs, l'avis de recherche, les affiches des tables de jeu
	"perchee": {"sol": ["montjoie/bois_planches.png", Color(0.82, 0.68, 0.54), 1.8], "mur": ["maisons/pp_damas_bordeaux.png", Color(1, 0.95, 0.9), 1.8],
		"bas": ["maisons/lambris_sombre.png", Color(1, 1, 1), 1.4], "plafond": ["montjoie/bois_planches.png", Color(0.62, 0.52, 0.42), 2.0],
		"poutre": Color(0.32, 0.22, 0.14), "bois": Color(0.55, 0.38, 0.24), "h": 3.0,
		"tapis": ["tazira/tapis_1.png", "tazira/tapis_3.png"], "tableaux": ["montjoie/affiche_recherche.png", "montjoie/tableau_liege.png", "strates/affiche_soupapes_1.png", "azur/tableau_2.png"],
		"fenetre": "volets_bois", "foyer": "poele"},
	# V147 : les lieux du jeu de Pile-ou-Face (lieux_perchee_v147 bâtit leur coque : une cave voûtée)
	"perchee_lieu": {"sol": ["montjoie/dalles_donjon.png", Color(0.78, 0.7, 0.62), 2.0], "mur": ["montjoie/moellons.png", Color(0.9, 0.8, 0.7), 1.8],
		"bas": ["montjoie/moellons.png", Color(0.68, 0.58, 0.5), 1.4], "plafond": ["montjoie/bois_planches.png", Color(0.42, 0.32, 0.24), 2.0],
		"poutre": Color(0.26, 0.17, 0.1), "bois": Color(0.5, 0.32, 0.18), "h": 4.2,
		"tapis": ["tazira/tapis_1.png"], "tableaux": ["montjoie/affiche_recherche.png"], "fenetre": "aucune", "foyer": "poele"},
	"montjoie": {"sol": ["montjoie/bois_planches.png", Color(0.95, 0.88, 0.8), 2.0], "mur": ["montjoie/enduit.png", Color(0.98, 0.94, 0.84), 2.5],
		"bas": ["montjoie/moellons.png", Color(0.9, 0.88, 0.84), 1.6], "plafond": ["montjoie/bois_planches.png", Color(0.7, 0.6, 0.5), 2.0],
		"poutre": Color(0.36, 0.25, 0.16), "bois": Color(0.62, 0.45, 0.3), "colombage": true, "h": 2.9,
		"tapis": ["tazira/tapis_2.png", "tazira/tapis_3.png"], "tableaux": ["montjoie/tableau_liege.png", "montjoie/vitrail_aube.png", "azur/tableau_2.png"],
		"fenetre": "plomb", "foyer": "cheminee"},
	"braise": {"sol": ["braise/dalles_palais.png", Color(0.9, 0.86, 0.86), 2.4], "mur": ["braise/enduit_rouge.png", Color(0.95, 0.8, 0.78), 2.5],
		"bas": ["braise/pierre_gothique.png", Color(0.7, 0.68, 0.7), 2.0], "plafond": ["braise/pierre_gothique.png", Color(0.45, 0.42, 0.45), 2.4],
		"poutre": Color(0.12, 0.1, 0.1), "bois": Color(0.3, 0.18, 0.16), "h": 3.4,
		"tapis": ["tazira/tapis_1.png"], "tableaux": ["braise/fresque_cerbere.png", "braise/fresque_charon.png", "braise/affiche_fete.png", "braise/plan_ville.png"],
		"fenetre": "gothique", "foyer": "cheminee"},
	"boucan": {"sol": ["boucan/carrelage_bureau.png", Color(0.95, 0.95, 0.95), 1.6], "mur": ["boucan/brique_peinte.png", Color(1, 1, 1), 2.5],
		"bas": ["boucan/beton.png", Color(0.85, 0.85, 0.85), 2.0], "plafond": ["boucan/beton.png", Color(0.8, 0.8, 0.8), 3.0],
		"poutre": Color(0.25, 0.25, 0.27), "bois": Color(0.68, 0.55, 0.38), "h": 2.9, "poutres_metal": true,
		"tapis": ["tazira/tapis_3.png"], "tableaux": ["boucan/affiche_concert_1.png", "boucan/affiche_concert_2.png", "boucan/affiche_concert_3.png", "boucan/affiche_concert_4.png", "boucan/fanzine_couverture.png", "boucan/fresque_3.png"],
		"fenetre": "atelier", "foyer": "poele"},
	"boucan_entrepot": {"sol": ["boucan/beton_usine.png", Color(0.9, 0.9, 0.9), 3.0], "mur": ["boucan/brique.png", Color(0.95, 0.9, 0.88), 2.5],
		"bas": ["boucan/beton.png", Color(0.8, 0.8, 0.8), 2.0], "plafond": ["boucan/tole_rouille.png", Color(0.8, 0.8, 0.8), 3.0],
		"poutre": Color(0.3, 0.2, 0.15), "bois": Color(0.68, 0.55, 0.38), "h": 4.2, "poutres_metal": true,
		"tapis": ["tazira/tapis_3.png"], "tableaux": ["boucan/graffiti_3.png", "boucan/graffiti_7.png", "boucan/affiche_concert_2.png", "boucan/fresque_5.png"],
		"fenetre": "atelier", "foyer": "poele"},
	"boucan_conteneur": {"sol": ["boucan/moquette_bureau.png", Color(0.9, 0.9, 0.95), 1.6], "mur": ["boucan/panneau_lisse.png", Color(0.95, 0.95, 0.95), 2.0],
		"bas": ["boucan/tole_peinte.png", Color(0.85, 0.85, 0.85), 1.5], "plafond": ["boucan/tole_peinte.png", Color(0.75, 0.75, 0.75), 2.0],
		"poutre": Color(0.3, 0.3, 0.32), "bois": Color(0.7, 0.58, 0.4), "h": 2.4, "poutres_metal": true,
		"tapis": ["tazira/tapis_3.png"], "tableaux": ["boucan/affiche_concert_3.png", "boucan/affiche_concert_4.png", "boucan/fanzine_couverture.png"],
		"fenetre": "atelier", "foyer": "poele"},
	"tazira": {"sol": ["tazira/zellige.png", Color(1, 1, 1), 1.2], "mur": ["tazira/chaux.png", Color(1, 0.98, 0.94), 2.5],
		"bas": ["tazira/zellige.png", Color(0.9, 0.95, 1.0), 0.9], "plafond": ["tazira/canisse.png", Color(0.85, 0.75, 0.6), 1.5],
		"poutre": Color(0.42, 0.28, 0.16), "bois": Color(0.6, 0.38, 0.22), "h": 3.0,
		"tapis": ["tazira/tapis_1.png", "tazira/tapis_2.png", "tazira/tapis_3.png"], "tableaux": ["tazira/tapis_2.png", "azur/tableau_3.png"],
		"fenetre": "moucharabieh", "foyer": "brasero"},
	"azur": {"sol": ["azur/dalles.png", Color(1.0, 0.88, 0.78), 1.2], "mur": ["azur/enduit.png", Color(0.98, 0.93, 0.85), 2.5],
		"bas": ["azur/calcaire.png", Color(0.95, 0.92, 0.86), 2.0], "plafond": ["azur/enduit.png", Color(0.96, 0.95, 0.92), 3.0],
		"poutre": Color(0.45, 0.32, 0.22), "bois": Color(0.7, 0.52, 0.36), "h": 3.0,
		"tapis": ["tazira/tapis_2.png", "tazira/tapis_3.png"], "tableaux": ["azur/tableau_1.png", "azur/tableau_2.png", "azur/tableau_3.png", "azur/affiche_ferry.png"],
		"fenetre": "volets", "foyer": "cuisiniere"},
	"cliquetis": {"sol": ["azur/planches.png", Color(0.75, 0.6, 0.45), 2.0], "mur": ["cliquetis/brique.png", Color(1, 0.95, 0.9), 2.5],
		"bas": ["cliquetis/cuivre.png", Color(0.9, 0.8, 0.7), 1.5], "plafond": ["azur/planches.png", Color(0.5, 0.42, 0.34), 2.0],
		"poutre": Color(0.2, 0.18, 0.17), "bois": Color(0.55, 0.38, 0.24), "h": 3.1, "poutres_metal": true, "tuyaux": true,
		"tapis": ["tazira/tapis_1.png"], "tableaux": ["cliquetis/affiche_dirigeable.png", "cliquetis/affiche_foire.png", "cliquetis/affiche_telepherique.png", "cliquetis/cadran.png"],
		"fenetre": "hublot", "foyer": "poele"},
	"ramure": {"sol": ["ramure/planches.png", Color(0.95, 0.88, 0.75), 1.8], "mur": ["ramure/rondins.png", Color(1, 0.95, 0.88), 2.0],
		"bas": ["ramure/rondins.png", Color(0.85, 0.8, 0.72), 2.0], "plafond": ["ramure/chaume.png", Color(0.85, 0.78, 0.6), 2.0],
		"poutre": Color(0.4, 0.28, 0.18), "bois": Color(0.66, 0.5, 0.34), "h": 2.6, "rond": true,
		"tapis": ["tazira/tapis_2.png"], "tableaux": ["ramure/banniere_lune.png", "ramure/records.png", "ramure/papier.png"],
		"fenetre": "rond", "foyer": "irori"},
	"arcanelle": {"sol": ["arcanelle/dalles_arc.png", Color(0.95, 0.95, 1.0), 2.0], "mur": ["arcanelle/colombage.png", Color(1, 0.97, 0.92), 2.5],
		"bas": ["arcanelle/pierre_arc.png", Color(0.9, 0.9, 0.95), 1.8], "plafond": ["azur/planches.png", Color(0.45, 0.38, 0.4), 2.0],
		"poutre": Color(0.25, 0.18, 0.15), "bois": Color(0.45, 0.3, 0.22), "colombage": true, "h": 2.8,
		"tapis": ["tazira/tapis_2.png", "tazira/tapis_1.png"], "tableaux": ["arcanelle/carte_ciel.png", "arcanelle/runes.png", "arcanelle/banniere.png", "arcanelle/vitrail.png"],
		"fenetre": "plomb", "foyer": "cheminee"},
	"pirate": {"sol": ["pirates/planchesp.png", Color(0.95, 0.88, 0.8), 2.0], "mur": ["pirates/planchesp.png", Color(0.85, 0.75, 0.65), 2.0],
		"bas": ["pirates/rondins.png", Color(0.8, 0.7, 0.6), 2.0], "plafond": ["pirates/palmes.png", Color(0.8, 0.75, 0.6), 2.0],
		"poutre": Color(0.32, 0.22, 0.14), "bois": Color(0.5, 0.35, 0.22), "h": 2.6,
		"tapis": ["tazira/tapis_1.png"], "tableaux": ["pirates/carte_tresor.png", "pirates/avis_lestrange.png", "pirates/avis_malaterre.png", "pirates/pavillon_morue.png"],
		"fenetre": "volets_bois", "foyer": "brasero"},
	"carene": {"sol": ["carene/pont.png", Color(0.95, 0.92, 0.85), 2.0], "mur": ["carene/bordage_int.png", Color(1, 0.95, 0.9), 2.0],
		"bas": ["carene/bordage_int.png", Color(0.7, 0.65, 0.6), 2.0], "plafond": ["carene/bordage_int.png", Color(0.6, 0.55, 0.5), 2.0],
		"poutre": Color(0.28, 0.2, 0.14), "bois": Color(0.52, 0.38, 0.26), "h": 2.5,
		"tapis": ["tazira/tapis_3.png"], "tableaux": ["carene/voile.png", "pirates/carte_tresor.png", "azur/tableau_3.png"],
		"fenetre": "hublot", "foyer": "poele"},
	"egypte": {"sol": ["soleils/dalles_soleil.png", Color(1, 0.95, 0.88), 2.0], "mur": ["soleils/enduit.png", Color(1.0, 0.92, 0.78), 2.5],
		"bas": ["soleils/hieroglyphes.png", Color(1, 1, 1), 1.2], "plafond": ["soleils/limon.png", Color(0.8, 0.7, 0.55), 2.0],
		"poutre": Color(0.5, 0.36, 0.2), "bois": Color(0.6, 0.42, 0.24), "h": 3.0,
		"tapis": ["tazira/tapis_3.png"], "tableaux": ["soleils/fresque_nil.png", "soleils/fresque_barque.png", "soleils/papyrus_thot.png", "soleils/fresque_pesee.png"],
		"fenetre": "fente", "foyer": "four"},
	"maya": {"sol": ["soleils/pierre_maya.png", Color(0.95, 0.95, 0.9), 2.0], "mur": ["soleils/enduit.png", Color(0.98, 0.95, 0.88), 2.5],
		"bas": ["soleils/glyphes_maya.png", Color(1, 1, 1), 1.2], "plafond": ["pirates/palmes.png", Color(0.75, 0.7, 0.5), 2.0],
		"poutre": Color(0.36, 0.26, 0.15), "bois": Color(0.55, 0.38, 0.22), "h": 2.6,
		"tapis": ["tazira/tapis_1.png"], "tableaux": ["soleils/fresque_kukulkan.png", "soleils/codex_soleils.png", "soleils/fresque_jumeaux.png"],
		"fenetre": "fente", "foyer": "foyer_pierres"},
	"azteque": {"sol": ["soleils/tezontle.png", Color(0.95, 0.9, 0.88), 2.0], "mur": ["soleils/stuc_rouge.png", Color(1, 0.95, 0.92), 2.5],
		"bas": ["soleils/frise_azteque.png", Color(1, 1, 1), 1.2], "plafond": ["soleils/limon.png", Color(0.75, 0.65, 0.55), 2.0],
		"poutre": Color(0.36, 0.24, 0.14), "bois": Color(0.55, 0.36, 0.22), "h": 2.8,
		"tapis": ["tazira/tapis_3.png"], "tableaux": ["soleils/fresque_huitzilopochtli.png", "soleils/fresque_tlaloc.png", "soleils/pierre_soleil.png"],
		"fenetre": "fente", "foyer": "foyer_pierres"},
	"elfe": {"sol": ["azur/planches.png", Color(0.95, 0.85, 0.65), 2.0], "mur": ["temple/temple_wall.png", Color(1.0, 0.97, 0.9), 2.5],
		"bas": ["ramure/rondins.png", Color(0.9, 0.8, 0.62), 2.0], "plafond": ["fees/cernes.png", Color(0.9, 0.82, 0.62), 3.0],
		"poutre": Color(0.55, 0.4, 0.22), "bois": Color(0.78, 0.62, 0.4), "h": 3.0, "rond": true,
		"tapis": ["tazira/tapis_2.png"], "tableaux": ["elfes/elfe_lyra.png", "elfes/elfe_azur.png", "arcanelle/carte_ciel.png"],
		"fenetre": "rond", "foyer": "cristal"},
	"fee": {"sol": ["fees/cernes.png", Color(1.0, 0.92, 0.8), 2.0], "mur": ["fees/ecorce_ygg.png", Color(1.0, 0.95, 0.9), 2.0],
		"bas": ["fees/ecorce_ygg.png", Color(0.8, 0.72, 0.65), 2.0], "plafond": ["fees/fleurs_arbre.png", Color(1.0, 0.9, 0.95), 2.0],
		"poutre": Color(0.45, 0.32, 0.22), "bois": Color(0.7, 0.52, 0.36), "h": 3.0, "rond": true,
		"tapis": ["tazira/tapis_2.png"], "tableaux": ["fees/runes_porte.png", "fees/fleurs_arbre.png"],
		"fenetre": "rond", "foyer": "cristal"},
	"atlante": {"sol": ["atlantide/mosaique.png", Color(1, 1, 1), 2.0], "mur": ["atlantide/marbre.png", Color(0.96, 0.98, 1.0), 2.5],
		"bas": ["atlantide/frise.png", Color(1, 1, 1), 1.2], "plafond": ["atlantide/cuivre_vert.png", Color(0.8, 0.9, 0.9), 2.5],
		"poutre": Color(0.75, 0.62, 0.35), "bois": Color(0.75, 0.68, 0.55), "h": 3.2, "rond": true, "poutres_metal": true,
		"tapis": ["tazira/tapis_2.png"], "tableaux": ["atlantide/fresque.png", "temple/fresque.png", "temple/glyph_vague.png"],
		"fenetre": "hublot", "foyer": "cristal"},
	# V85 : les maisons des nains, creusées dans la roche de la Grande Halle de Forgefer
	"nain": {"sol": ["temple/temple_floor.png", Color(0.8, 0.74, 0.68), 2.0], "mur": ["temple/temple_wall.png", Color(0.84, 0.76, 0.68), 2.5],
		"bas": ["montjoie/moellons.png", Color(0.62, 0.56, 0.5), 1.6], "plafond": ["temple/temple_wall.png", Color(0.52, 0.47, 0.44), 2.5],
		"poutre": Color(0.22, 0.2, 0.2), "bois": Color(0.52, 0.37, 0.24), "h": 3.0, "poutres_metal": true,
		"tapis": ["tazira/tapis_3.png", "tazira/tapis_2.png"], "tableaux": ["pirates/carte_tresor.png", "temple/glyph_soleil.png"],
		"fenetre": "aucune", "foyer": "cheminee"},
	# V88 : chez les petits Moaïs : la pièce creusée dans le tuf, le sable, les gravures
	"moai": {"sol": ["terrain/sand.jpg", Color(0.92, 0.86, 0.74), 2.5], "mur": ["moai/pierre_moai.png", Color(0.95, 0.9, 0.82), 2.0],
		"bas": ["moai/ahu.png", Color(0.9, 0.88, 0.84), 1.6], "plafond": ["moai/pierre_moai.png", Color(0.7, 0.65, 0.6), 2.0],
		"poutre": Color(0.42, 0.3, 0.2), "bois": Color(0.62, 0.46, 0.3), "h": 2.8,
		"tapis": ["tazira/tapis_1.png"], "tableaux": ["moai/fresque_tortue.png", "moai/fresque_oiseau.png", "moai/fresque_poissons.png", "moai/fresque_soleil.png"],
		"fenetre": "rond", "foyer": "brasero"},
	# V92 : les yourtes de l'Île de Larsen (la pièce ronde est construite par maisons_larsen_v92)
	"yourte_fleurs": {"sol": ["montjoie/bois_planches.png", Color(0.95, 0.82, 0.66), 1.6], "mur": ["maisons/chaux_ocre.png", Color(0.98, 0.94, 0.86), 2.0],
		"bas": ["maisons/lambris_miel.png", Color(1, 1, 1), 1.4], "plafond": ["tazira/chaux.png", Color(0.96, 0.93, 0.86), 2.0],
		"poutre": Color(0.92, 0.45, 0.15), "bois": Color(0.78, 0.6, 0.4), "h": 3.45,
		"tapis": ["tazira/tapis_1.png", "tazira/tapis_2.png"], "tableaux": ["moai/fresque_soleil.png"], "fenetre": "aucune", "foyer": "brasero"},
	"yourte_rainville": {"sol": ["montjoie/bois_planches.png", Color(0.62, 0.55, 0.48), 1.6], "mur": ["maisons/chaux_ocre.png", Color(0.5, 0.47, 0.44), 2.0],
		"bas": ["maisons/lambris_sombre.png", Color(1, 1, 1), 1.4], "plafond": ["tazira/chaux.png", Color(0.4, 0.38, 0.36), 2.0],
		"poutre": Color(0.45, 0.4, 0.34), "bois": Color(0.5, 0.4, 0.3), "h": 3.45,
		"tapis": ["tazira/tapis_3.png", "tazira/tapis_2.png"], "tableaux": ["boucan/affiche_concert_2.png"], "fenetre": "aucune", "foyer": "brasero"},
	# V116 : Hautefond (fantastique-vapeur) : parquet à chevrons, papier peint damassé, lambris sombre,
	# poutres de fer, tuyaux de cuivre, un poêle ; des affiches de dirigeables, des cadrans
	"hautefond": {"sol": ["maisons/parquet_chevron.png", Color(0.96, 0.9, 0.84), 2.4], "mur": ["maisons/pp_damas_bordeaux.png", Color(1, 1, 1), 1.8],
		"bas": ["maisons/lambris_sombre.png", Color(1, 1, 1), 1.4], "plafond": ["maisons/lambris_blanc.png", Color(0.92, 0.9, 0.86), 2.0],
		"poutre": Color(0.3, 0.22, 0.16), "bois": Color(0.5, 0.33, 0.21), "h": 3.1, "poutres_metal": true, "tuyaux": true,
		"tapis": ["tazira/tapis_2.png", "tazira/tapis_3.png"], "tableaux": ["cliquetis/affiche_dirigeable.png", "cliquetis/cadran.png", "hautefond/banniere_hautefond.png", "cliquetis/affiche_telepherique.png", "azur/tableau_2.png"],
		"fenetre": "plomb", "foyer": "poele"},
	# V116 : les grands lieux de Hautefond (lieux_hautefond_v116 bâtit leur coque) : pierre blonde
	"hautefond_lieu": {"sol": ["maisons/parquet_chevron.png", Color(0.92, 0.86, 0.8), 2.4], "mur": ["hautefond/pierre_blonde.png", Color(1, 1, 1), 2.5],
		"bas": ["maisons/lambris_sombre.png", Color(1, 1, 1), 1.4], "plafond": ["maisons/lambris_blanc.png", Color(0.9, 0.88, 0.84), 2.0],
		"poutre": Color(0.28, 0.2, 0.15), "bois": Color(0.5, 0.33, 0.21), "h": 3.4, "poutres_metal": true,
		"tapis": ["tazira/tapis_2.png", "tazira/tapis_3.png"], "tableaux": ["cliquetis/affiche_dirigeable.png", "cliquetis/cadran.png", "hautefond/banniere_hautefond.png", "pirates/carte_tresor.png", "arcanelle/carte_ciel.png"],
		"fenetre": "plomb", "foyer": "poele"},
	# V117 : les appartements de la Cité des Nuées (futuristes et lumineux) : parquet de bois blond, murs
	# blancs, ni poutres ni cimaise, de grandes baies vitrées sur le ciel, un plafonnier rond et plat,
	# une cheminée à l'éthanol ; aux murs, les couchers de soleil d'Ombeline et le plan de l'île
	"nuees": {"sol": ["nuees/bois_blond.png", Color(1, 1, 1), 2.6], "mur": ["nuees/enduit_blanc.png", Color(1, 1, 1), 3.0],
		"bas": ["nuees/enduit_blanc.png", Color(1, 1, 1), 3.0], "plafond": ["nuees/enduit_blanc.png", Color(1, 1, 1), 3.0],
		"poutre": Color(0.92, 0.92, 0.9), "bois": Color(0.8, 0.66, 0.5), "h": 3.0, "sans_poutres": true, "sans_cimaise": true,
		"tapis": ["nuees/tapis_laine.png", "nuees/tapis_ciel.png"], "tableaux": ["nuees/tableau_coucher.png", "nuees/tableau_nuages.png", "nuees/affiche_ligne.png", "nuees/plan_ile.png", "nuees/tableau_cascade.png"],
		"fenetre": "baie", "foyer": "ethanol", "porte": "blanche"},
	# V117 : les grands lieux de la Cité des Nuées (lieux_nuees_v117 bâtit leur coque) : béton blanc, dalles claires
	"nuees_lieu": {"sol": ["nuees/dalle_claire.png", Color(1, 1, 1), 2.4], "mur": ["nuees/beton_blanc.png", Color(1, 1, 1), 3.0],
		"bas": ["nuees/beton_blanc.png", Color(1, 1, 1), 3.0], "plafond": ["nuees/enduit_blanc.png", Color(1, 1, 1), 3.0],
		"poutre": Color(0.9, 0.9, 0.9), "bois": Color(0.8, 0.66, 0.5), "h": 3.6, "sans_poutres": true, "sans_cimaise": true,
		"tapis": ["nuees/tapis_laine.png", "nuees/tapis_ciel.png"], "tableaux": ["nuees/tableau_coucher.png", "nuees/tableau_nuages.png", "nuees/affiche_ligne.png", "nuees/plan_ile.png", "nuees/tableau_cascade.png"],
		"fenetre": "baie", "foyer": "ethanol", "porte": "verre"},
	# V118 : les maisons creusées dans le grès des Strates : le grès en couches aux murs, des dalles de
	# grès au sol, des poutres de bois sombre, des lampes à cristal ; les fenêtres donnent sur la caverne
	"strates": {"sol": ["strates/dalles_gres.png", Color(0.95, 0.9, 0.84), 2.2], "mur": ["strates/gres.png", Color(1, 1, 1), 2.6],
		"bas": ["strates/gres.png", Color(0.9, 0.88, 0.85), 2.6], "plafond": ["montjoie/bois_planches.png", Color(0.6, 0.5, 0.42), 2.0],
		"poutre": Color(0.34, 0.25, 0.18), "bois": Color(0.6, 0.44, 0.3), "h": 2.9, "sans_cimaise": true,
		"tapis": ["tazira/tapis_2.png", "tazira/tapis_3.png"], "tableaux": ["montjoie/tableau_liege.png", "azur/tableau_2.png", "strates/affiche_soupapes_3.png"],
		"fenetre": "plomb", "foyer": "poele", "porte": "acier"},
	# V118 : les grands lieux des Strates (lieux_strates_v118 bâtit leur coque) : du grès, de grandes dalles
	"strates_lieu": {"sol": ["strates/dalles_gres.png", Color(0.9, 0.86, 0.8), 2.6], "mur": ["strates/gres.png", Color(1, 1, 1), 3.0],
		"bas": ["strates/gres.png", Color(0.9, 0.88, 0.85), 3.0], "plafond": ["montjoie/bois_planches.png", Color(0.55, 0.46, 0.38), 2.0],
		"poutre": Color(0.34, 0.25, 0.18), "bois": Color(0.6, 0.44, 0.3), "h": 3.6, "sans_cimaise": true,
		"tapis": ["tazira/tapis_2.png"], "tableaux": ["montjoie/tableau_liege.png", "azur/tableau_2.png"],
		"fenetre": "plomb", "foyer": "poele", "porte": "acier"},
	# V118 : les conteneurs et les chaudières de la Fronde : de la tôle peinte, écaillée, des planches de
	# palette au sol, des poutrelles, un poêle, des affiches de concert partout
	"fronde": {"sol": ["montjoie/bois_planches.png", Color(0.72, 0.62, 0.5), 1.8], "mur": ["strates/tole_fronde.png", Color(1, 1, 1), 2.0],
		"bas": ["boucan/metal_rivete.png", Color(0.7, 0.68, 0.64), 1.5], "plafond": ["boucan/tole_peinte.png", Color(0.7, 0.7, 0.7), 2.0],
		"poutre": Color(0.3, 0.3, 0.32), "bois": Color(0.62, 0.5, 0.36), "h": 2.5, "poutres_metal": true, "sans_cimaise": true,
		"tapis": ["tazira/tapis_3.png", "tazira/tapis_1.png"], "tableaux": ["strates/affiche_soupapes_1.png", "strates/affiche_soupapes_2.png", "strates/affiche_soupapes_3.png", "boucan/affiche_concert_1.png", "boucan/fanzine_couverture.png"],
		"fenetre": "atelier", "foyer": "poele", "porte": "acier"},
	# V118 : les lieux de la Fronde (l'Atelier Libre, le Troc, la loge des Soupapes)
	"fronde_lieu": {"sol": ["boucan/beton_usine.png", Color(0.85, 0.84, 0.82), 2.0], "mur": ["strates/tole_fronde.png", Color(1, 1, 1), 2.0],
		"bas": ["boucan/metal_rivete.png", Color(0.7, 0.68, 0.64), 1.5], "plafond": ["boucan/tole_peinte.png", Color(0.7, 0.7, 0.7), 2.0],
		"poutre": Color(0.3, 0.3, 0.32), "bois": Color(0.62, 0.5, 0.36), "h": 2.6, "poutres_metal": true, "sans_cimaise": true,
		"tapis": ["tazira/tapis_3.png"], "tableaux": ["strates/affiche_soupapes_1.png", "strates/affiche_soupapes_2.png", "boucan/affiche_concert_2.png"],
		"fenetre": "atelier", "foyer": "poele", "porte": "acier"},
	# V119 : les maisons-bulles et les tours-coquillages du Dôme d'Azur : de la nacre aux murs, du terrazzo
	# au sol, du titane, des diodes aigue-marine ; les hublots donnent sur la mer profonde
	"dome": {"sol": ["dome115/terrazzo.png", Color(0.96, 0.97, 1.0), 2.4], "mur": ["astralys/nacre_mur.png", Color(1, 1, 1), 3.0],
		"bas": ["astralys/nacre_mur.png", Color(0.86, 0.92, 0.96), 3.0], "plafond": ["astralys/nacre_mur.png", Color(0.95, 0.97, 1.0), 3.0],
		"poutre": Color(0.82, 0.86, 0.9), "bois": Color(0.78, 0.7, 0.6), "h": 2.9, "sans_poutres": true, "sans_cimaise": true,
		"tapis": ["nuees/tapis_laine.png", "nuees/tapis_ciel.png"], "tableaux": ["dome119/affiche_chanteuse.png", "dome119/affiche_plongeon.png", "dome119/affiche_perle.png", "azur/tableau_2.png"],
		"fenetre": "hublot", "foyer": "ethanol", "porte": "verre"},
	# V119 : les grands lieux du Dôme (lieux_dome_v119 bâtit leur coque)
	"dome_lieu": {"sol": ["dome115/terrazzo.png", Color(0.94, 0.96, 1.0), 2.6], "mur": ["astralys/nacre_mur.png", Color(1, 1, 1), 3.2],
		"bas": ["astralys/metal_lumen.png", Color(0.85, 0.9, 0.95), 2.0], "plafond": ["astralys/nacre_mur.png", Color(0.95, 0.97, 1.0), 3.2],
		"poutre": Color(0.82, 0.86, 0.9), "bois": Color(0.78, 0.7, 0.6), "h": 3.4, "sans_poutres": true, "sans_cimaise": true,
		"tapis": ["nuees/tapis_ciel.png"], "tableaux": ["dome119/affiche_chanteuse.png", "dome119/affiche_plongeon.png", "dome119/affiche_perle.png"],
		"fenetre": "hublot", "foyer": "ethanol", "porte": "verre"},
	"cave": {"sol": ["montjoie/dalles_donjon.png", Color(0.85, 0.82, 0.78), 2.0], "mur": ["montjoie/pierre_donjon.png", Color(0.85, 0.82, 0.78), 2.5],
		"bas": ["montjoie/moellons.png", Color(0.7, 0.68, 0.64), 1.6], "plafond": ["montjoie/bois_planches.png", Color(0.45, 0.38, 0.32), 2.0],
		"poutre": Color(0.28, 0.2, 0.14), "bois": Color(0.5, 0.36, 0.24), "h": 2.6,
		"tapis": ["tazira/tapis_2.png"], "tableaux": ["pirates/carte_tresor.png"], "fenetre": "aucune", "foyer": "brasero"},
	"astralys": {"sol": ["astralys/cristal_sol.png", Color(1, 1, 1), 2.0], "mur": ["astralys/nacre_mur.png", Color(1, 1, 1), 3.0],
		"bas": ["astralys/metal_lumen.png", Color(0.9, 0.92, 1.0), 2.0], "plafond": ["astralys/nacre_mur.png", Color(0.85, 0.88, 0.95), 3.0],
		"poutre": Color(0.8, 0.82, 0.9), "bois": Color(0.85, 0.88, 0.95), "h": 3.0, "rond": true, "poutres_metal": true,
		"tapis": ["tazira/tapis_2.png"], "tableaux": ["astralys/holo_1.png", "astralys/holo_2.png", "astralys/holo_3.png", "astralys/holo_4.png", "astralys/fresque_lumen_1.png"],
		"fenetre": "hublot", "foyer": "cristal"},
	# V271 : chez les Ondins de Maréa (les maisons sur pilotis) : des planches de pont, des lambris peints, des volets
	# de bois sur la mer ; la lanterne de bateau au plafond. Chaque village a ses murs à lui (maisons_marea.gd).
	"marea": {"sol": ["carene/pont.png", Color(0.95, 0.92, 0.86), 2.0], "mur": ["maisons/lambris_blanc.png", Color(0.96, 0.97, 1.0), 1.8],
		"bas": ["carene/bordage_int.png", Color(0.62, 0.7, 0.78), 2.0], "plafond": ["carene/bordage_int.png", Color(0.72, 0.66, 0.58), 2.0],
		"poutre": Color(0.3, 0.22, 0.15), "bois": Color(0.55, 0.42, 0.3), "h": 2.7,
		"tapis": ["marea/tapis_corde.png", "tazira/tapis_3.png"],
		"tableaux": ["marea/tableau_lunes.png", "marea/carte_courants.png", "marea/tableau_voilier.png", "marea/tableau_pilotis.png", "marea/planche_poissons.png"],
		"fenetre": "volets_bois", "foyer": "poele"},
}

## V86 : d'une maison à l'autre, dans la même ville, les murs et les sols changent (papiers
## peints, chaux colorée, lambris, parquet à chevrons, tomettes, carreaux de ciment, damier…).
## Chaque entrée remplace une partie de la palette de la ville ; la variante 0 est l'originale.
const VARIANTES := {
	"pasta": [{"mur": ["maisons/chaux_ocre.png", Color(1, 1, 1), 3.0]},
		{"mur": ["maisons/chaux_vert.png", Color(1, 1, 1), 3.0], "sol": ["maisons/carreaux_ciment_vert.png", Color(1, 1, 1), 1.6]},
		{"mur": ["maisons/chaux_bleu.png", Color(1, 1, 1), 3.0], "sol": ["maisons/carreaux_ciment_bleu.png", Color(1, 1, 1), 1.6]}],
	"sombreval": [{"mur": ["maisons/pp_damas_bleu.png", Color(0.66, 0.67, 0.68), 1.8]},
		{"mur": ["maisons/pp_fleurs_creme.png", Color(0.7, 0.67, 0.6), 2.0], "sol": ["maisons/damier_noir_blanc.png", Color(0.68, 0.66, 0.62), 2.4]},
		{"mur": ["maisons/pp_rayures_sauge.png", Color(0.66, 0.66, 0.6), 2.2], "sol": ["maisons/carreaux_ciment_vert.png", Color(0.7, 0.7, 0.66), 1.6]},
		{"mur": ["maisons/pp_rayures_rose.png", Color(0.68, 0.64, 0.62), 2.2], "bas": ["maisons/lambris_blanc.png", Color(0.62, 0.62, 0.6), 1.4]}],
	"perchee": [{"mur": ["maisons/pp_rayures_sauge.png", Color(1, 1, 1), 2.2], "bas": ["maisons/lambris_miel.png", Color(1, 1, 1), 1.4]},
		{"mur": ["maisons/chaux_ocre.png", Color(1, 1, 1), 3.0], "sol": ["maisons/tomettes.png", Color(1, 1, 1), 2.2]},
		{"mur": ["maisons/pp_fleurs_creme.png", Color(1, 1, 1), 2.0], "sol": ["maisons/parquet_chevron.png", Color(0.9, 0.85, 0.8), 2.4]},
		{"mur": ["boucan/bardage.png", Color(1.1, 0.95, 0.85), 2.0], "bas": ["boucan/bardage.png", Color(0.8, 0.7, 0.62), 2.0]}],
	"montjoie": [{"mur": ["maisons/pp_fleurs_creme.png", Color(1, 1, 1), 2.0], "sol": ["maisons/parquet_chevron.png", Color(1, 1, 1), 2.4]},
		{"mur": ["maisons/chaux_ocre.png", Color(1, 1, 1), 3.0], "bas": ["maisons/lambris_sombre.png", Color(1, 1, 1), 1.4], "sol": ["maisons/tomettes.png", Color(1, 1, 1), 2.2]},
		{"mur": ["maisons/pp_damas_bordeaux.png", Color(1, 1, 1), 1.8], "bas": ["maisons/lambris_miel.png", Color(1, 1, 1), 1.4]},
		{"mur": ["maisons/pp_rayures_sauge.png", Color(1, 1, 1), 2.2], "sol": ["montjoie/dalles.png", Color(0.95, 0.92, 0.88), 2.0]}],
	"azur": [{"mur": ["maisons/chaux_ocre.png", Color(1, 1, 1), 3.0], "sol": ["maisons/tomettes.png", Color(1, 1, 1), 2.2]},
		{"mur": ["maisons/chaux_bleu.png", Color(1, 1, 1), 3.0], "sol": ["maisons/carreaux_ciment_bleu.png", Color(1, 1, 1), 1.6]},
		{"mur": ["maisons/pp_rayures_bleu.png", Color(1, 1, 1), 2.2], "bas": ["maisons/lambris_blanc.png", Color(1, 1, 1), 1.4]},
		{"mur": ["maisons/chaux_terracotta.png", Color(1, 1, 1), 3.0], "sol": ["maisons/damier_noir_blanc.png", Color(1, 1, 1), 2.4]}],
	"tazira": [{"mur": ["maisons/chaux_ocre.png", Color(1, 1, 1), 3.0], "sol": ["maisons/carreaux_ciment_vert.png", Color(1, 1, 1), 1.6]},
		{"mur": ["maisons/chaux_bleu.png", Color(1, 1, 1), 3.0], "bas": ["tazira/zellige.png", Color(1, 1, 1), 1.2]},
		{"mur": ["maisons/chaux_terracotta.png", Color(1, 1, 1), 3.0], "sol": ["maisons/tomettes.png", Color(1, 1, 1), 2.2]}],
	"carene": [{"mur": ["maisons/lambris_blanc.png", Color(1, 1, 1), 1.8], "sol": ["carene/bordage_int.png", Color(1, 1, 1), 2.0]},
		{"mur": ["maisons/pp_rayures_bleu.png", Color(1, 1, 1), 2.2], "bas": ["maisons/lambris_blanc.png", Color(1, 1, 1), 1.4]},
		{"mur": ["maisons/chaux_bleu.png", Color(1, 1, 1), 3.0], "sol": ["maisons/damier_noir_blanc.png", Color(1, 1, 1), 2.4]}],
	"cliquetis": [{"mur": ["maisons/pp_damas_bleu.png", Color(1, 1, 1), 1.8], "bas": ["maisons/lambris_sombre.png", Color(1, 1, 1), 1.4]},
		{"mur": ["maisons/pp_rayures_sauge.png", Color(1, 1, 1), 2.2], "sol": ["maisons/parquet_chevron.png", Color(1, 1, 1), 2.4]},
		{"mur": ["cliquetis/brique.png", Color(1, 1, 1), 2.0], "sol": ["maisons/damier_noir_blanc.png", Color(1, 1, 1), 2.4]}],
	"arcanelle": [{"mur": ["maisons/pp_damas_bordeaux.png", Color(1, 1, 1), 1.8], "sol": ["maisons/parquet_chevron.png", Color(1, 1, 1), 2.4]},
		{"mur": ["maisons/pp_fleurs_vert.png", Color(1, 1, 1), 2.0], "bas": ["maisons/lambris_sombre.png", Color(1, 1, 1), 1.4]},
		{"mur": ["arcanelle/pierre_arc.png", Color(1, 1, 1), 2.5], "sol": ["maisons/damier_noir_blanc.png", Color(1, 1, 1), 2.4]}],
	"boucan": [{"mur": ["boucan/brique_peinte.png", Color(1, 1, 1), 2.5], "sol": ["maisons/damier_rouge_creme.png", Color(1, 1, 1), 2.4]},
		{"mur": ["boucan/beton.png", Color(1, 1, 1), 2.5], "sol": ["boucan/carrelage_bureau.png", Color(1, 1, 1), 2.0]},
		{"mur": ["maisons/chaux_vert.png", Color(1, 1, 1), 3.0], "sol": ["maisons/parquet_chevron_clair.png", Color(1, 1, 1), 2.4]}],
	"braise": [{"mur": ["braise/enduit_rouge.png", Color(1, 1, 1), 2.5], "sol": ["braise/dalles_palais.png", Color(1, 1, 1), 2.2]},
		{"mur": ["braise/brique_noire.png", Color(1, 1, 1), 2.2]},
		{"mur": ["maisons/pp_damas_bordeaux.png", Color(1, 1, 1), 1.8], "bas": ["maisons/lambris_sombre.png", Color(1, 1, 1), 1.4]}],
	"pirate": [{"mur": ["pirates/planchesp.png", Color(1, 1, 1), 2.0]},
		{"mur": ["maisons/chaux_terracotta.png", Color(1, 1, 1), 3.0], "sol": ["maisons/tomettes.png", Color(1, 1, 1), 2.2]}],
	"ramure": [{"mur": ["ramure/papier.png", Color(1, 1, 1), 2.0], "sol": ["ramure/planches.png", Color(1, 1, 1), 2.0]},
		{"mur": ["maisons/chaux_vert.png", Color(1, 1, 1), 3.0]}],
	"egypte": [{"mur": ["maisons/chaux_ocre.png", Color(1, 1, 1), 3.0], "sol": ["maisons/tomettes.png", Color(1, 1, 1), 2.2]},
		{"mur": ["maisons/chaux_terracotta.png", Color(1, 1, 1), 3.0]}],
	"maya": [{"mur": ["maisons/chaux_terracotta.png", Color(1, 1, 1), 3.0], "sol": ["maisons/tomettes.png", Color(1, 1, 1), 2.2]},
		{"mur": ["maisons/chaux_vert.png", Color(1, 1, 1), 3.0]}],
	"azteque": [{"mur": ["maisons/chaux_ocre.png", Color(1, 1, 1), 3.0], "sol": ["maisons/tomettes.png", Color(1, 1, 1), 2.2]},
		{"mur": ["maisons/chaux_bleu.png", Color(1, 1, 1), 3.0]}],
	"elfe": [{"mur": ["maisons/pp_fleurs_vert.png", Color(1, 1, 1), 2.0], "bas": ["maisons/lambris_miel.png", Color(1, 1, 1), 1.4]},
		{"mur": ["maisons/chaux_vert.png", Color(1, 1, 1), 3.0], "sol": ["maisons/parquet_chevron_clair.png", Color(1, 1, 1), 2.4]}],
	"atlante": [{"mur": ["maisons/chaux_bleu.png", Color(1, 1, 1), 3.0]}],
	"astralys": [{"mur": ["astralys/lumiere_motif.png", Color(1, 1, 1), 2.5]}],
	"hautefond": [{"mur": ["maisons/pp_rayures_sauge.png", Color(1, 1, 1), 2.2], "sol": ["maisons/parquet_chevron_clair.png", Color(1, 1, 1), 2.4]},
		{"mur": ["maisons/pp_damas_bleu.png", Color(1, 1, 1), 1.8], "bas": ["maisons/lambris_miel.png", Color(1, 1, 1), 1.4]},
		{"mur": ["hautefond/pierre_blonde.png", Color(1, 1, 1), 2.5], "sol": ["maisons/damier_noir_blanc.png", Color(1, 1, 1), 2.4]},
		{"mur": ["maisons/pp_fleurs_creme.png", Color(1, 1, 1), 2.0], "sol": ["maisons/tomettes.png", Color(1, 1, 1), 2.2]},
		{"mur": ["maisons/pp_rayures_rose.png", Color(1, 1, 1), 2.2], "bas": ["maisons/lambris_blanc.png", Color(1, 1, 1), 1.4]}],
	"nuees": [{"mur": ["maisons/chaux_bleu.png", Color(1, 1, 1), 3.0], "bas": ["maisons/chaux_bleu.png", Color(1, 1, 1), 3.0]},
		{"mur": ["maisons/chaux_vert.png", Color(1, 1, 1), 3.0], "bas": ["maisons/chaux_vert.png", Color(1, 1, 1), 3.0], "sol": ["maisons/parquet_chevron_clair.png", Color(1, 1, 1), 2.4]},
		{"sol": ["nuees/dalle_claire.png", Color(1, 1, 1), 2.4]},
		{"mur": ["nuees/beton_blanc.png", Color(1, 1, 1), 3.0], "bas": ["nuees/beton_blanc.png", Color(1, 1, 1), 3.0]}],
	"strates": [{"mur": ["strates/gres.png", Color(0.9, 0.86, 0.82), 2.6], "bas": ["strates/gres.png", Color(0.85, 0.82, 0.8), 2.6]},
		{"sol": ["montjoie/bois_planches.png", Color(0.9, 0.82, 0.72), 2.0]},
		{"mur": ["montjoie/enduit.png", Color(0.96, 0.9, 0.78), 2.5], "bas": ["strates/gres.png", Color(1, 1, 1), 2.6]}],
	"fronde": [{"mur": ["strates/tole_fronde.png", Color(0.8, 0.9, 1.0), 2.0]},
		{"mur": ["strates/tole_fronde.png", Color(1.0, 0.85, 0.75), 2.0], "sol": ["boucan/moquette_bureau.png", Color(0.8, 0.5, 0.45), 1.6]},
		{"mur": ["boucan/metal_rivete.png", Color(0.75, 0.72, 0.68), 1.5], "bas": ["boucan/metal_rivete.png", Color(0.6, 0.58, 0.56), 1.5], "tuyaux": true},
		{"mur": ["strates/tole_fronde.png", Color(0.85, 1.0, 0.85), 2.0], "sol": ["montjoie/bois_planches.png", Color(0.6, 0.52, 0.42), 1.8]}],
	"dome": [{"mur": ["astralys/nacre_mur.png", Color(0.92, 0.97, 1.0), 3.0]},
		{"mur": ["astralys/nacre_mur.png", Color(1.0, 0.94, 0.94), 3.0], "sol": ["nuees/bois_blond.png", Color(1, 1, 1), 2.6]},
		{"mur": ["astralys/nacre_mur.png", Color(0.96, 0.95, 0.88), 3.0], "bas": ["astralys/metal_lumen.png", Color(0.85, 0.9, 0.95), 2.0]}],
	"nain": [{"mur": ["montjoie/pierre_donjon.png", Color(0.9, 0.82, 0.74), 2.5], "sol": ["montjoie/dalles_donjon.png", Color(0.9, 0.85, 0.8), 2.0]},
		{"bas": ["maisons/lambris_sombre.png", Color(1, 1, 1), 1.4], "sol": ["maisons/parquet_chevron.png", Color(0.85, 0.75, 0.65), 2.4]}],
}

var kit
var root: Node3D
var main: Node
var xf0: Transform3D
var origin: Vector3
var W: float = 7.0
var D: float = 6.0
var H: float = 2.9
var style: String = "montjoie"
var pal: Dictionary = {}
var rng := RandomNumberGenerator.new()
var rideaux: bool = true                 # V116 : pas de rideaux aux fenêtres d'un moulin, d'un abri de jardin
var hour: float = 12.0
var pc: bool = true
var day: bool = true
var door_x: float = 0.0
var lights: Array = []                    # OmniLight3D de la pièce
var flames: Array = []                    # [OmniLight3D, énergie] qui vacillent
var occupied: Array = []                  # [Rect2] déjà meublés (repère de la pièce)
var variante: int = 0                     # V86 : 0 = la palette de la ville, sinon une variante
var wall_marks: Array = []                # V86 : [x, y, z, demi-largeur] déjà pris sur les murs
var prises: Array = []                    # V247 : les petits objets qu'on peut prendre : {sorte, noeud, r, h}
var _dans_mobile: int = 0                 # V248 : on est en train de bâtir un meuble mobile (movable)
var _mats: Dictionary = {}
static var sondes: bool = true            # V158 : la sonde de reflets (l'outil d'images, sans carte graphique, s'en passe)
static var _cobweb: Texture2D
static var _dot: Texture2D


func setup(parent: Node3D, main_node: Node, at: Vector3, w: float, d: float, style_name: String, seed_v: int, hour_now: float) -> void:
	main = main_node
	root = parent
	origin = at
	xf0 = Transform3D(Basis(), at)
	style = style_name if STYLES.has(style_name) else "montjoie"
	pal = STYLES[style]
	# V86 : la variante de cette maison (toujours la même pour une maison donnée)
	var vs: Array = VARIANTES.get(style, [])
	var vi: int = posmod(seed_v * 31 + 7, vs.size() + 1)
	variante = vi
	if vi > 0:
		pal = (STYLES[style] as Dictionary).duplicate()
		var ov: Dictionary = vs[vi - 1]
		for k in ov:
			pal[k] = ov[k]
	W = w
	D = d
	H = float(pal.get("h", 2.9))
	rng.seed = seed_v
	hour = hour_now
	day = hour >= 7.0 and hour < 19.5
	pc = OS.has_feature("ile_manga_pc")
	kit = Kit.new()
	kit.setup(root, null)
	kit.rng.seed = seed_v
	_materials()


# =================================================================== repères

func L(x: float, y: float, z: float, yaw_deg: float = 0.0) -> Transform3D:
	return xf0 * Transform3D(Basis(Vector3.UP, deg_to_rad(yaw_deg)), Vector3(x, y, z))


func P(x: float, y: float, z: float) -> Vector3:
	return xf0 * Vector3(x, y, z)


## Une place libre (repère de la pièce) pour un meuble de taille (sx, sz) ; marque la place.
func reserve(x: float, z: float, sx: float, sz: float) -> void:
	occupied.append(Rect2(x - sx * 0.5, z - sz * 0.5, sx, sz))


## V86 : une place prise sur un mur (repère de la pièce), pour ne rien accrocher par-dessus.
func mark_wall(x: float, y: float, z: float, half: float) -> void:
	wall_marks.append([x, y, z, half])


func wall_free(x: float, y: float, z: float, half: float) -> bool:
	for m in wall_marks:
		if absf(float(m[1]) - y) < 1.1 and Vector2(float(m[0]) - x, float(m[2]) - z).length() < float(m[3]) + half:
			return false
	return true


func is_free(x: float, z: float, sx: float, sz: float) -> bool:
	var r := Rect2(x - sx * 0.5, z - sz * 0.5, sx, sz)
	for o in occupied:
		if (o as Rect2).intersects(r):
			return false
	return true


# =================================================================== matériaux

func _tex(path: String) -> Texture2D:
	var p: String = TX + path
	return load(p) if ResourceLoader.exists(p) else null


func _texmat(path: String, tint: Color, rough: float = 0.85) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = _tex(path)
	m.albedo_color = tint
	m.roughness = rough
	var n: String = path.get_basename() + "_n.png"            # V158 : aussi pour les .jpg
	if ResourceLoader.exists(TX + n):
		m.normal_enabled = true
		m.normal_texture = _tex(n)
		m.normal_scale = 0.8
	return m


func _col(c: Color, rough: float = 0.8, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


## V158 : un tissu de couleur c (la texture de tissage est claire, de valeur 0,9 en moyenne).
func _tissu(c: Color, tt: Texture2D, tn: Texture2D, rough: float) -> StandardMaterial3D:
	var m := _col(c, rough)
	if tt == null:
		return m
	m.albedo_texture = tt
	m.albedo_color = Color(minf(c.r / 0.9, 1.0), minf(c.g / 0.9, 1.0), minf(c.b / 0.9, 1.0))
	m.uv1_scale = Vector3(2, 2, 1)
	if tn != null:
		m.normal_enabled = true
		m.normal_texture = tn
		m.normal_scale = 0.5
	return m


func _put(key: String, m: Material) -> void:
	_mats[key] = m
	kit.mats[key] = m


func _materials() -> void:
	var s: Array = pal["sol"]
	_put("sol", _texmat(str(s[0]), s[1], 0.75))
	var mu: Array = pal["mur"]
	_put("mur", _texmat(str(mu[0]), mu[1], 0.92))
	var b: Array = pal["bas"]
	_put("bas", _texmat(str(b[0]), b[1], 0.9))
	var pl: Array = pal["plafond"]
	_put("plafond", _texmat(str(pl[0]), pl[1], 0.95))
	var wood: Color = pal["bois"]
	# V158 : le bois des meubles a son fil, ses pores et son relief (même teinte moyenne qu'avant)
	var wt: Texture2D = _tex("maisons/bois_meuble.png")
	var wn: Texture2D = _tex("maisons/bois_meuble_n.png")
	if wt == null:
		wt = load("res://assets/textures/doors/wood_plain.png")
	for k in [["bois", wood], ["bois_clair", wood.lightened(0.3)], ["bois_sombre", wood.darkened(0.45)], ["poutre", pal["poutre"]]]:
		var m := StandardMaterial3D.new()
		m.albedo_texture = wt
		m.albedo_color = k[1]
		m.roughness = 0.72
		if wn != null:
			m.normal_enabled = true
			m.normal_texture = wn
			m.normal_scale = 0.7
		if bool(pal.get("poutres_metal", false)) and str(k[0]) == "poutre":
			m.albedo_texture = null
			m.metallic = 0.6
			m.roughness = 0.45
		_put(str(k[0]), m)
	# des tissus de toutes les couleurs (literie, rideaux, coussins, nappes, vêtements suspendus)
	var tissus := {"rouge": Color(0.7, 0.16, 0.14), "bleu": Color(0.2, 0.32, 0.62), "vert": Color(0.25, 0.5, 0.3), "jaune": Color(0.92, 0.75, 0.25),
		"blanc": Color(0.95, 0.94, 0.9), "creme": Color(0.94, 0.88, 0.74), "violet": Color(0.45, 0.25, 0.55), "rose": Color(0.92, 0.6, 0.66),
		"brun": Color(0.45, 0.3, 0.2), "gris": Color(0.5, 0.5, 0.52), "orange": Color(0.92, 0.5, 0.18), "turquoise": Color(0.2, 0.62, 0.62), "noir": Color(0.08, 0.08, 0.09)}
	# V158 : un tissage (la texture est claire et neutre : on la teinte), et son relief
	var tt: Texture2D = _tex("maisons/tissu.png")
	var tn: Texture2D = _tex("maisons/tissu_n.png")
	for c in tissus:
		_put("tissu_" + c, _tissu(tissus[c], tt, tn, 0.95))
	var drap := _tissu(Color(0.92, 0.91, 0.87), tt, tn, 1.0)
	_put("drap", drap)
	_put("metal", _col(Color(0.35, 0.36, 0.38), 0.4, 0.8))
	_put("fer", _col(Color(0.08, 0.08, 0.09), 0.55, 0.6))
	_put("cuivre", _col(Color(0.78, 0.45, 0.25), 0.35, 0.9))
	_put("or", _col(Color(0.95, 0.75, 0.3), 0.3, 1.0))
	_put("argent", _col(Color(0.85, 0.86, 0.88), 0.25, 1.0))
	_put("pierre", _texmat("montjoie/moellons.png", Color(0.8, 0.78, 0.74), 0.9))
	_put("pierre_lisse", _texmat("azur/calcaire.png", Color(0.9, 0.88, 0.84), 0.85))
	_put("brique", _texmat("cliquetis/brique.png", Color(0.9, 0.8, 0.75), 0.9))
	_put("ceramique", _col(Color(0.96, 0.95, 0.92), 0.2))
	_put("terre_cuite", _col(Color(0.72, 0.4, 0.26), 0.85))
	var cu := _col(Color(0.42, 0.24, 0.14), 0.6)
	var ct: Texture2D = _tex("neo156/cuir.png")
	if ct != null:
		# V158 : un cuir grainé (la texture est presque neutre, plus claire : on éclaircit la teinte)
		cu.albedo_texture = ct
		cu.albedo_color = Color(0.68, 0.39, 0.23)
		cu.uv1_scale = Vector3(2, 2, 1)
		var cn: Texture2D = _tex("neo156/cuir_n.png")
		if cn != null:
			cu.normal_enabled = true
			cu.normal_texture = cn
			cu.normal_scale = 0.6
	_put("cuir", cu)
	_put("papier", _col(Color(0.95, 0.92, 0.82), 0.95))
	_put("livres", _texmat("arcanelle/livres.png", Color(1, 1, 1), 0.8))
	_put("feuillage", _col(Color(0.22, 0.48, 0.2), 0.8))
	_put("terreau", _col(Color(0.22, 0.15, 0.1), 1.0))
	_put("fromage", _col(Color(0.98, 0.82, 0.38), 0.6))
	_put("pain", _col(Color(0.8, 0.55, 0.28), 0.8))
	_put("pomme", _col(Color(0.75, 0.12, 0.1), 0.4))
	_put("gateau", _col(Color(0.98, 0.9, 0.92), 0.6))
	_put("chocolat", _col(Color(0.3, 0.16, 0.1), 0.5))
	_put("soupe", _col(Color(0.85, 0.55, 0.2), 0.2))
	_put("confiture", _col(Color(0.6, 0.08, 0.15), 0.15))
	_put("carton", _col(Color(0.68, 0.52, 0.34), 0.95))
	_put("noir", _col(Color(0.03, 0.03, 0.035), 0.9))
	var v := StandardMaterial3D.new()
	v.albedo_color = Color(0.7, 0.85, 0.95, 0.25)
	v.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	v.roughness = 0.05
	v.metallic_specular = 0.9
	_put("verre", v)
	# les vitres : elles montrent le jour (ou la nuit) dehors
	var f := StandardMaterial3D.new()
	f.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	f.albedo_color = _window_color()
	_put("vitre", f)
	var fl := StandardMaterial3D.new()
	fl.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fl.albedo_color = Color(1.0, 0.75, 0.35)
	fl.emission_enabled = true
	_put("flamme", fl)
	var lu := StandardMaterial3D.new()
	lu.albedo_color = Color(1.0, 0.93, 0.75)
	lu.emission_enabled = true
	lu.emission = Color(1.0, 0.85, 0.55)
	lu.emission_energy_multiplier = 2.0
	_put("lumiere", lu)
	var cr := StandardMaterial3D.new()
	cr.albedo_color = Color(0.6, 0.85, 1.0, 0.8)
	cr.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cr.emission_enabled = true
	cr.emission = Color(0.45, 0.75, 1.0)
	cr.emission_energy_multiplier = 1.6
	_put("cristal", cr)
	var web := StandardMaterial3D.new()
	web.albedo_texture = cobweb_texture()
	web.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	web.cull_mode = BaseMaterial3D.CULL_DISABLED
	web.albedo_color = Color(1, 1, 1, 0.75)
	web.roughness = 1.0
	_put("toile", web)
	var dust := _col(Color(0.62, 0.6, 0.55), 1.0)
	_put("poussiere", dust)
	for i in range((pal["tapis"] as Array).size()):
		_put("tapis_%d" % i, _texmat(str(pal["tapis"][i]), Color(1, 1, 1), 1.0))
	for i in range((pal["tableaux"] as Array).size()):
		_put("tableau_%d" % i, _texmat(str(pal["tableaux"][i]), Color(1, 1, 1), 0.7))


func mat(key: String) -> Material:
	return _mats.get(key, null)


func _window_color() -> Color:
	if style == "atlante":
		return Color(0.12, 0.42, 0.55)          # la mer, derrière le hublot
	if style == "fee":
		return Color(0.55, 0.4, 0.75)           # la lueur de la caverne des fées
	if style.begins_with("dome"):
		# la mer profonde, derrière le hublot (un peu plus claire le jour, sous la Grande Perle)
		if hour >= 6.5 and hour < 20.5:
			return Color(0.06, 0.24, 0.36)
		return Color(0.02, 0.07, 0.14)
	if style == "sombreval":
		# V169 : la brume gris-vert de Sombreval, derrière les carreaux sales (la nuit : noire)
		if hour >= 7.0 and hour < 19.0:
			return Color(0.5, 0.56, 0.54)
		if hour >= 6.0 and hour < 20.5:
			return Color(0.3, 0.3, 0.34)
		return Color(0.025, 0.03, 0.04)
	if style.begins_with("strates") or style.begins_with("fronde"):
		# la caverne des Strates, sous le Soleil de Laiton : ambrée le jour, braise la nuit
		if hour >= 6.5 and hour < 20.5:
			return Color(0.66, 0.5, 0.32)
		return Color(0.2, 0.12, 0.07)
	if hour >= 7.5 and hour < 18.5:
		return Color(0.78, 0.88, 1.0)
	if hour >= 6.0 and hour < 7.5:
		return Color(1.0, 0.72, 0.5)
	if hour >= 18.5 and hour < 20.5:
		return Color(1.0, 0.55, 0.35)
	return Color(0.05, 0.07, 0.16)


## Une toile d'araignée dessinée une fois (rayons et spirale), fond transparent.
static func cobweb_texture() -> Texture2D:
	if _cobweb != null:
		return _cobweb
	var n: int = 256
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0))
	var c := Vector2(0, 0)            # coin : la toile part du coin haut-gauche
	var rays: int = 9
	for k in range(rays):
		var a: float = (PI * 0.5) * float(k) / float(rays - 1)
		for t in range(0, n * 14 / 10):
			var p: Vector2 = c + Vector2(cos(a), sin(a)) * float(t)
			if p.x >= 0 and p.y >= 0 and p.x < n and p.y < n:
				img.set_pixel(int(p.x), int(p.y), Color(1, 1, 1, 0.85))
	var r: float = 14.0
	while r < float(n) * 1.35:
		for s in range(0, 400):
			var a2: float = (PI * 0.5) * float(s) / 399.0
			var sag: float = 1.0 - 0.08 * sin(a2 * float(rays - 1) * 2.0)
			var p2: Vector2 = c + Vector2(cos(a2), sin(a2)) * r * sag
			if p2.x >= 0 and p2.y >= 0 and p2.x < n and p2.y < n:
				img.set_pixel(int(p2.x), int(p2.y), Color(1, 1, 1, 0.7))
		r += 16.0 + r * 0.06
	_cobweb = ImageTexture.create_from_image(img)
	return _cobweb


# =================================================================== la pièce

## Sol, murs (la porte en +Z, à door_x), plafond, poutres, plinthes, fenêtres, porte d'entrée,
## lumière du plafond. Les collisions : sol, murs, plafond (la caméra s'y règle).
func shell(with_door: bool = true) -> void:
	var hw: float = W * 0.5
	var hd: float = D * 0.5
	var t: float = 0.25
	door_x = clampf(door_x, -hw + 1.0, hw - 1.0)
	# le sol (une dalle épaisse) et le plafond
	var ts: float = float((pal["sol"] as Array)[2])
	kit.box(L(0, -0.1, 0), Vector3(W, 0.2, D), "sol", ts, 4)
	kit.col_box(L(0, -0.25, 0), Vector3(W + 1.0, 0.5, D + 1.0))
	var tp: float = float((pal["plafond"] as Array)[2])
	kit.box(L(0, H + 0.1, 0), Vector3(W, 0.2, D), "plafond", tp, 8)
	kit.col_box(L(0, H + 0.35, 0), Vector3(W + 1.0, 0.5, D + 1.0))
	# les murs : un soubassement (bas) et l'enduit au-dessus
	var tm: float = float((pal["mur"] as Array)[2])
	var bh: float = 0.9 if style != "astralys" else 0.35
	# fond (-Z) et côtés
	_wall(L(0, 0, -hd, 0), W, bh, tm)
	_wall(L(-hw, 0, 0, 90), D, bh, tm)
	_wall(L(hw, 0, 0, -90), D, bh, tm)
	# devant (+Z) : de part et d'autre de la porte, et le linteau
	var dw: float = 1.1
	var dh: float = 2.2
	var left_w: float = (door_x - dw * 0.5) + hw
	var right_w: float = hw - (door_x + dw * 0.5)
	if left_w > 0.05:
		_wall(L(-hw + left_w * 0.5, 0, hd, 180), left_w, bh, tm)
	if right_w > 0.05:
		_wall(L(hw - right_w * 0.5, 0, hd, 180), right_w, bh, tm)
	kit.box(L(door_x, dh + (H - dh) * 0.5, hd - 0.01, 180), Vector3(dw, H - dh, 0.02), "mur", tm, 16)
	for c in [[0, -hd - t * 0.5, W + 2 * t, t], [0, hd + t * 0.5, W + 2 * t, t]]:
		kit.col_box(L(float(c[0]), H * 0.5, float(c[1])), Vector3(float(c[2]), H + 0.4, float(c[3])))
	for sx in [-1.0, 1.0]:
		kit.col_box(L(sx * (hw + t * 0.5), H * 0.5, 0), Vector3(t, H + 0.4, D + 2 * t))
	if not with_door:
		kit.box(L(door_x, dh * 0.5, hd - 0.01, 180), Vector3(dw, dh, 0.02), "mur", tm, 16)
	# la porte d'entrée (fermée derrière nous), son cadre, la poignée
	if with_door:
		_entry_door(dw, dh, hd)
	_after_door(hw, hd)


func _entry_door(dw: float, dh: float, hd: float) -> void:
	var porte: String = str(pal.get("porte", ""))
	if porte == "verre" or porte == "blanche" or porte == "acier":
		# V117 (la Cité des Nuées) : une porte de verre (les grands lieux) ou laquée blanche (les
		# appartements), dans un cadre fin d'acier, et sa poignée en barre
		if porte == "verre":
			# derrière le verre : le ciel (le panorama, vu de la porte)
			vue(L(door_x, dh * 0.5, hd - 0.06, 180.0), Vector2(dw, dh), dh * 0.5, rng.randf(), 2.5)
		elif porte == "acier":
			kit.box(L(door_x, dh * 0.5, hd - 0.05), Vector3(dw, dh, 0.06), "argent", 1.0)
			for k3 in range(3):
				kit.box(L(door_x, 0.45 + k3 * 0.65, hd - 0.085), Vector3(dw - 0.16, 0.03, 0.01), "noir", 1.0)
		else:
			kit.box(L(door_x, dh * 0.5, hd - 0.05), Vector3(dw, dh, 0.06), "ceramique", 1.0)
		for sx3 in [-1.0, 1.0]:
			kit.box(L(door_x + sx3 * (dw * 0.5 + 0.03), dh * 0.5, hd - 0.04), Vector3(0.06, dh + 0.06, 0.08), "argent", 1.0)
		kit.box(L(door_x, dh + 0.03, hd - 0.04), Vector3(dw + 0.12, 0.06, 0.08), "argent", 1.0)
		kit.box(L(door_x, 0.05, hd - 0.075), Vector3(dw, 0.1, 0.02), "argent", 1.0)
		kit.box(L(door_x + dw * 0.33, 1.05, hd - 0.13), Vector3(0.03, 0.8, 0.03), "argent", 1.0)
		for sy in [-1.0, 1.0]:
			kit.box(L(door_x + dw * 0.33, 1.05 + sy * 0.3, hd - 0.09), Vector3(0.025, 0.025, 0.07), "argent", 1.0)
		return
	kit.box(L(door_x, dh * 0.5, hd - 0.05), Vector3(dw, dh, 0.06), "bois_sombre", 1.0)
	for sx2 in [-1.0, 1.0]:
		kit.box(L(door_x + sx2 * (dw * 0.5 + 0.06), dh * 0.5, hd - 0.04), Vector3(0.12, dh + 0.12, 0.1), "poutre", 1.0)
	kit.box(L(door_x, dh + 0.06, hd - 0.04), Vector3(dw + 0.24, 0.12, 0.1), "poutre", 1.0)
	for k in range(3):
		kit.box(L(door_x, 0.35 + k * 0.75, hd - 0.085), Vector3(dw - 0.1, 0.06, 0.02), "bois", 1.0)
	kit.cyl(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), P(door_x + dw * 0.35, 1.0, hd - 0.09)), 0.035, 0.035, 0.06, "or", 8)


func _after_door(hw: float, hd: float) -> void:
	# les poutres du plafond
	var nb: int = maxi(2, int(W / 1.6))
	for i in range(nb):
		if bool(pal.get("sans_poutres", false)):
			break
		var bx: float = -hw + W * (i + 0.5) / nb
		kit.box(L(bx, H - 0.12, 0), Vector3(0.18, 0.24, D), "poutre", 1.0)
	if bool(pal.get("colombage", false)):
		_colombage(hw, hd)
	if bool(pal.get("tuyaux", false)):
		for k2 in range(2):
			kit.cyl(Transform3D(Basis(Vector3.BACK, PI * 0.5), P(hw - 0.15, H - 0.45 - k2 * 0.25, -hd + 0.2 + k2 * 0.18)), 0.07, 0.07, W - 0.3, "cuivre", 10, false)
	# les fenêtres : une ou deux sur les côtés, une au fond si la pièce est large
	_windows(hw, hd)
	# la lumière de la pièce : une lampe au plafond (ou la lumière du jour)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.86, 0.66) if not day else Color(1.0, 0.95, 0.88)
	l.light_energy = 1.25 if not day else 1.0
	l.omni_range = maxf(W, D) * 1.15
	l.omni_attenuation = 0.9
	l.shadow_enabled = pc and not main.xr_active
	l.light_specular = 0.3
	root.add_child(l)
	l.global_position = P(0, H - 0.95, 0)
	lights.append(l)
	# V173 : sans lampe suspendue (un lieu qui pose ses lumières lui-même : la fauconnerie, le moulin…)
	if not bool(pal.get("sans_lampe", false)):
		ceiling_lamp(0, 0)
	if day and str(pal.get("fenetre", "")) != "aucune":
		# un peu de jour qui entre par les fenêtres, d'un côté
		var sl := OmniLight3D.new()
		sl.light_color = Color(0.85, 0.92, 1.0)
		sl.light_energy = 0.6
		sl.omni_range = maxf(W, D)
		sl.shadow_enabled = false
		root.add_child(sl)
		sl.global_position = P(-hw + 0.6, H * 0.6, 0)
		lights.append(sl)


## La lampe suspendue (le mobilier qu'on voit ; la lumière est posée à part).
func ceiling_lamp(x: float, z: float) -> void:
	var y: float = H - 0.55
	match style:
		"montjoie", "arcanelle", "braise", "cave", "nain":
			# une couronne de bois et ses bougies
			kit.cyl(L(x, y + 0.25, z), 0.006, 0.006, H - y - 0.25, "fer", 4, false)
			kit.ring(L(x, y, z), 0.42, 0.48, 0.06, "bois_sombre" if style not in ["braise", "nain"] else "fer", 16)
			for k in range(6):
				var a: float = TAU * k / 6.0
				kit.cyl(L(x + cos(a) * 0.45, y + 0.06, z + sin(a) * 0.45), 0.02, 0.02, 0.1, "ceramique", 6)
				kit.cyl(L(x + cos(a) * 0.45, y + 0.16, z + sin(a) * 0.45), 0.008, 0.0, 0.03, "flamme", 5, false)
			for k2 in range(3):
				var a2: float = TAU * k2 / 3.0
				kit.box(Transform3D(Basis(Vector3.UP, -a2) * Basis(Vector3.BACK, 0.62), P(x + cos(a2) * 0.22, y + 0.17, z + sin(a2) * 0.22)), Vector3(0.012, 0.52, 0.012), "fer", 1.0)
		"boucan", "boucan_entrepot", "boucan_conteneur", "cliquetis", "fronde", "fronde_lieu":
			kit.cyl(L(x, y + 0.2, z), 0.008, 0.008, H - y - 0.2, "noir", 4, false)
			kit.cyl(L(x, y, z), 0.28, 0.06, 0.2, "metal", 14, false)
			kit.cyl(L(x, y - 0.04, z), 0.06, 0.06, 0.08, "lumiere", 8)
		"astralys":
			kit.cyl(L(x, y, z), 0.35, 0.35, 0.05, "lumiere", 20)
			kit.ring(L(x, y + 0.02, z), 0.35, 0.4, 0.06, "argent", 20)
		"nuees", "nuees_lieu", "dome", "dome_lieu":
			# V117 : un plafonnier rond et plat, sa couronne de lumière (V119 : au Dôme aussi)
			kit.cyl(L(x, H - 0.05, z), 0.5, 0.5, 0.05, "argent", 28)
			kit.cyl(L(x, H - 0.08, z), 0.44, 0.44, 0.02, "lumiere", 28)
		"hautefond", "hautefond_lieu", "strates", "strates_lieu":
			# V116 : un lustre de laiton à globes de verre (le gaz de Hautefond ; V119 : aux Strates aussi)
			kit.cyl(L(x, y + 0.2, z), 0.01, 0.01, H - y - 0.2, "or", 4, false)
			kit.ring(L(x, y, z), 0.34, 0.39, 0.04, "or", 18)
			kit.cyl(L(x, y - 0.14, z), 0.02, 0.06, 0.34, "or", 8)
			for k3 in range(4):
				var a3: float = TAU * k3 / 4.0 + 0.4
				kit.box(Transform3D(Basis(Vector3.UP, -a3), P(x + cos(a3) * 0.19, y + 0.02, z + sin(a3) * 0.19)), Vector3(0.38, 0.02, 0.02), "or", 1.0)
				kit.cyl(L(x + cos(a3) * 0.365, y + 0.04, z + sin(a3) * 0.365), 0.03, 0.03, 0.04, "or", 6)
				kit.cyl(L(x + cos(a3) * 0.365, y + 0.08, z + sin(a3) * 0.365), 0.05, 0.075, 0.14, "lumiere", 10)
		"tazira":
			# V172 : une lanterne marocaine de cuivre ajouré, ses verres qui luisent
			kit.cyl(L(x, y + 0.44, z), 0.006, 0.006, H - y - 0.44, "fer", 4, false)
			kit.cyl(L(x, y - 0.06, z), 0.04, 0.13, 0.08, "cuivre", 6)
			kit.cyl(L(x, y + 0.02, z), 0.14, 0.14, 0.28, "lumiere", 6)
			for k6 in range(6):
				var a6: float = TAU * k6 / 6.0
				kit.box(L(x + cos(a6) * 0.145, y + 0.16, z + sin(a6) * 0.145), Vector3(0.025, 0.3, 0.025), "cuivre", 1.0)
			kit.cyl(L(x, y + 0.3, z), 0.16, 0.03, 0.14, "cuivre", 6)
			kit.cyl(L(x, y + 0.3, z), 0.16, 0.16, 0.02, "cuivre", 6)
		"egypte", "maya", "azteque":
			# V171 : une lampe à huile de bronze, pendue à trois chaînettes ; trois mèches allumées
			kit.cyl(L(x, y + 0.42, z), 0.006, 0.006, H - y - 0.42, "fer", 4, false)
			kit.cyl(L(x, y + 0.4, z), 0.03, 0.03, 0.04, "cuivre", 8)
			for k5 in range(3):
				var a5: float = TAU * k5 / 3.0
				kit.box(Transform3D(Basis(Vector3.UP, -a5) * Basis(Vector3.BACK, 0.38), P(x + cos(a5) * 0.1, y + 0.23, z + sin(a5) * 0.1)), Vector3(0.008, 0.38, 0.008), "fer", 1.0)
				kit.cyl(L(x + cos(a5 + 0.5) * 0.19, y + 0.05, z + sin(a5 + 0.5) * 0.19), 0.006, 0.0, 0.035, "flamme", 5, false)
			kit.cyl(L(x, y - 0.06, z), 0.05, 0.21, 0.11, "cuivre", 16)
			kit.ring(L(x, y + 0.04, z), 0.19, 0.22, 0.015, "cuivre", 16)
		"marea":
			# V271 : chez les Ondins, une lanterne de bateau (un fanal de cuivre, sa flamme derrière le verre) ;
			# à Mille-Lanternes, la lanterne de papier
			if str(pal.get("lampe", "fanal")) == "fanal":
				kit.cyl(L(x, y + 0.3, z), 0.006, 0.006, H - y - 0.3, "fer", 4, false)
				kit.cyl(L(x, y + 0.24, z), 0.022, 0.022, 0.07, "cuivre", 6)
				kit.cyl(L(x, y + 0.15, z), 0.13, 0.035, 0.1, "cuivre", 10)
				kit.cyl(L(x, y - 0.09, z), 0.085, 0.085, 0.24, "lumiere", 10)
				for k7 in range(4):
					var a7: float = TAU * k7 / 4.0 + 0.785
					kit.box(L(x + cos(a7) * 0.105, y + 0.03, z + sin(a7) * 0.105), Vector3(0.018, 0.25, 0.018), "cuivre", 1.0)
				kit.cyl(L(x, y - 0.13, z), 0.125, 0.115, 0.045, "cuivre", 10)
				kit.ring(L(x, y + 0.02, z), 0.1, 0.12, 0.02, "cuivre", 12)
				return
			kit.cyl(L(x, y + 0.3, z), 0.006, 0.006, H - y - 0.3, "fer", 4, false)
			kit.cyl(L(x, y - 0.15, z), 0.18, 0.25, 0.22, "papier", 12)
			kit.cyl(L(x, y + 0.07, z), 0.25, 0.16, 0.22, "papier", 12)
			kit.cyl(L(x, y - 0.05, z), 0.05, 0.05, 0.08, "lumiere", 8)
		_:
			# une lanterne de papier / de tissu, ronde
			kit.cyl(L(x, y + 0.3, z), 0.006, 0.006, H - y - 0.3, "fer", 4, false)
			kit.cyl(L(x, y - 0.15, z), 0.18, 0.25, 0.22, "papier", 12)
			kit.cyl(L(x, y + 0.07, z), 0.25, 0.16, 0.22, "papier", 12)
			kit.cyl(L(x, y - 0.05, z), 0.05, 0.05, 0.08, "lumiere", 8)


func _wall(xf: Transform3D, len: float, bh: float, tm: float) -> void:
	# xf : le pied du mur, au milieu ; le mur regarde -Z local vers l'intérieur… on construit
	# des boîtes fines dont seule la face tournée vers l'intérieur est utile (faces 32 = -Z).
	kit.box(xf * Transform3D(Basis(), Vector3(0, bh * 0.5, 0.01)), Vector3(len, bh, 0.02), "bas", float((pal["bas"] as Array)[2]), 16)
	kit.box(xf * Transform3D(Basis(), Vector3(0, bh + (H - bh) * 0.5, 0.01)), Vector3(len, H - bh, 0.02), "mur", tm, 16)
	# plinthe et cimaise (V117 : dans les Nuées, une plinthe blanche, pas de cimaise)
	var moderne: bool = bool(pal.get("sans_cimaise", false))
	if not moderne:
		kit.box(xf * Transform3D(Basis(), Vector3(0, bh, 0.035)), Vector3(len, 0.06, 0.05), "bois_sombre", 1.0, 16 + 4 + 8)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.06, 0.03)), Vector3(len, 0.12, 0.04), "ceramique" if moderne else "bois_sombre", 1.0, 16 + 4)


func _colombage(hw: float, hd: float) -> void:
	# des pans de bois sur les murs (montants et une écharpe)
	for side in [[L(0, 0, -hd + 0.03, 0), W], [L(-hw + 0.03, 0, 0, 90), D], [L(hw - 0.03, 0, 0, -90), D]]:
		var xf: Transform3D = side[0]
		var len: float = float(side[1])
		var n: int = maxi(2, int(len / 1.8))
		for i in range(n + 1):
			var x: float = -len * 0.5 + len * float(i) / n
			kit.box(xf * Transform3D(Basis(), Vector3(x, (H + 0.9) * 0.5, 0.0)), Vector3(0.14, H - 0.9, 0.05), "poutre", 1.0, 16 + 1 + 2)
		kit.box(xf * Transform3D(Basis(), Vector3(0, 0.95, 0.0)), Vector3(len, 0.12, 0.05), "poutre", 1.0, 16 + 4 + 8)


func _windows(hw: float, hd: float) -> void:
	var kind: String = str(pal.get("fenetre", "plomb"))
	if kind == "aucune":
		return
	var wy: float = 1.55 if H > 2.7 else 1.4
	if kind == "baie":
		wy = 1.22
	var spots: Array = []
	# côtés : au milieu de la profondeur (ou deux si c'est profond)
	var nz: int = 1 if D < 7.0 else 2
	for k in range(nz):
		var z: float = -hd + D * (k + 0.5) / nz
		spots.append([L(-hw + 0.02, wy, z, 90), "g"])
		spots.append([L(hw - 0.02, wy, z, -90), "d"])
	if W > 7.5:
		spots.append([L(-W * 0.25, wy, -hd + 0.02, 0), "f"])
	for s in spots:
		window(s[0], kind)


## V117 : le panorama vu de la Cité des Nuées (textures_nuees_v117 : un ruban de 360° en largeur, de
## +25° à -45° en hauteur) : son matériau, cadré (u0, du : la part de l'azimut ; v0, v1 : de haut en bas).
const PANO_HAUT: float = 25.0
const PANO_BAS: float = 45.0


func vue_mat(u0: float, du: float, v0: float, v1: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	# (V119 : sous la mer, au Dôme, le verre ne montre que l'eau profonde)
	m.albedo_texture = null if style.begins_with("dome") else _tex("nuees/panorama_jour.png" if day else "nuees/panorama_nuit.png")
	if m.albedo_texture == null:
		m.albedo_color = _window_color()
	m.uv1_scale = Vector3(du, v1 - v0, 1.0)
	m.uv1_offset = Vector3(u0, v0, 0.0)
	return m


## La hauteur dans le ruban (0 en haut, 1 en bas) d'un point vu sous l'angle « el » (en degrés).
func vue_v(el: float) -> float:
	return clampf((PANO_HAUT - el) / (PANO_HAUT + PANO_BAS), 0.0, 1.0)


## Une vue (un rectangle de taille « s », posé en xf, qui regarde +Z) : ce qu'on voit par la fenêtre
## depuis à peu près « d » mètres, les yeux à 1,6 m ; « y » : la hauteur du centre, dans la pièce.
func vue(xf: Transform3D, s: Vector2, y: float, u0: float, d: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = s
	mi.mesh = q
	var top: float = rad_to_deg(atan((y + s.y * 0.5 - 1.6) / d))
	var bot: float = rad_to_deg(atan((y - s.y * 0.5 - 1.6) / d))
	mi.material_override = vue_mat(u0, rad_to_deg(2.0 * atan(s.x * 0.5 / d)) / 360.0, vue_v(top), vue_v(bot))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	mi.global_transform = xf
	return mi


## Une fenêtre (xf : son centre, posée sur le mur, qui regarde l'intérieur = +Z local).
func window(xf: Transform3D, kind: String) -> void:
	var lp: Vector3 = xf0.affine_inverse() * xf.origin
	mark_wall(lp.x, lp.y, lp.z, 1.1 if kind == "baie" else 0.75)
	var w: float = 0.9
	var h: float = 1.15
	match kind:
		"hublot", "rond":
			var r: float = 0.42
			var qx: Transform3D = xf * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.01))
			kit.cyl(qx, r, r, 0.005, "vitre", 20, true)
			kit.ring(qx, r, r + 0.08, 0.06, "cuivre" if kind == "hublot" else "bois_sombre", 20)
			return
		"fente":
			w = 0.35
			h = 0.9
		"gothique":
			w = 0.8
			h = 1.6
		"moucharabieh":
			w = 0.85
			h = 1.2
		"baie":
			# V117 : une baie vitrée (presque du sol au plafond), un cadre fin d'aluminium ; derrière,
			# le ciel de la Cité des Nuées (le panorama, cadré selon la place de la baie)
			w = 1.8
			h = 2.1
	if kind == "baie":
		vue(xf * Transform3D(Basis(), Vector3(0, 0, 0.006)), Vector2(w, h), lp.y, rng.randf(), 2.4)
	else:
		kit.box(xf * Transform3D(Basis(), Vector3(0, 0, 0.005)), Vector3(w, h, 0.01), "vitre", 1.0, 16)
	# le cadre
	var fk: String = "bois_sombre" if kind != "atelier" else "fer"
	if kind == "baie":
		for sx3 in [-1.0, 1.0]:
			kit.box(xf * Transform3D(Basis(), Vector3(sx3 * (w * 0.5 + 0.025), 0, 0.02)), Vector3(0.05, h + 0.05, 0.04), "argent", 1.0)
			kit.box(xf * Transform3D(Basis(), Vector3(0, sx3 * (h * 0.5 + 0.025), 0.02)), Vector3(w + 0.1, 0.05, 0.04), "argent", 1.0)
		kit.box(xf * Transform3D(Basis(), Vector3(0, 0, 0.015)), Vector3(0.035, h, 0.02), "argent", 1.0, 16)
		kit.box(xf * Transform3D(Basis(), Vector3(0, -h * 0.5 + 0.45, 0.015)), Vector3(w, 0.03, 0.02), "argent", 1.0, 16)
		if rideaux and rng.randf() < 0.5:
			var tb: String = ["blanc", "creme", "gris"][rng.randi() % 3]
			for sx4 in [-1.0, 1.0]:
				kit.box(xf * Transform3D(Basis(), Vector3(sx4 * (w * 0.5 + 0.2), -0.02, 0.08)), Vector3(0.32, h + 0.25, 0.03), "tissu_" + tb, 1.0)
		return
	for sx in [-1.0, 1.0]:
		kit.box(xf * Transform3D(Basis(), Vector3(sx * (w * 0.5 + 0.04), 0, 0.03)), Vector3(0.08, h + 0.16, 0.06), fk, 1.0)
	for sy in [-1.0, 1.0]:
		kit.box(xf * Transform3D(Basis(), Vector3(0, sy * (h * 0.5 + 0.04), 0.03)), Vector3(w + 0.16, 0.08, 0.06), fk, 1.0)
	# l'appui
	kit.box(xf * Transform3D(Basis(), Vector3(0, -h * 0.5 - 0.1, 0.1)), Vector3(w + 0.3, 0.06, 0.2), "bois", 1.0)
	match kind:
		"plomb", "gothique":
			for i in range(1, 4):
				kit.box(xf * Transform3D(Basis(), Vector3(0, -h * 0.5 + h * i / 4.0, 0.012)), Vector3(w, 0.015, 0.01), "fer", 1.0, 16)
			kit.box(xf * Transform3D(Basis(), Vector3(0, 0, 0.012)), Vector3(0.015, h, 0.01), "fer", 1.0, 16)
		"moucharabieh":
			for i2 in range(1, 7):
				kit.box(xf * Transform3D(Basis(), Vector3(-w * 0.5 + w * i2 / 7.0, 0, 0.015)), Vector3(0.03, h, 0.02), "bois_sombre", 1.0, 16)
				kit.box(xf * Transform3D(Basis(), Vector3(0, -h * 0.5 + h * i2 / 7.0, 0.015)), Vector3(w, 0.03, 0.02), "bois_sombre", 1.0, 16)
		"atelier":
			for i3 in range(1, 3):
				kit.box(xf * Transform3D(Basis(), Vector3(-w * 0.5 + w * i3 / 3.0, 0, 0.012)), Vector3(0.025, h, 0.01), "fer", 1.0, 16)
			kit.box(xf * Transform3D(Basis(), Vector3(0, 0, 0.012)), Vector3(w, 0.025, 0.01), "fer", 1.0, 16)
		_:
			kit.box(xf * Transform3D(Basis(), Vector3(0, 0, 0.012)), Vector3(0.03, h, 0.01), "bois_sombre", 1.0, 16)
			kit.box(xf * Transform3D(Basis(), Vector3(0, 0, 0.012)), Vector3(w, 0.03, 0.01), "bois_sombre", 1.0, 16)
	# des rideaux de part et d'autre (souvent)
	if rideaux and rng.randf() < 0.6 and kind != "fente":
		var tc: String = ["rouge", "bleu", "vert", "jaune", "creme", "rose", "violet"][rng.randi() % 7]
		for sx2 in [-1.0, 1.0]:
			kit.box(xf * Transform3D(Basis(), Vector3(sx2 * (w * 0.5 + 0.22), -0.1, 0.08)), Vector3(0.3, h + 0.6, 0.04), "tissu_" + tc, 1.0)
		kit.cyl(xf * Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(w * 0.5 + 0.45, h * 0.5 + 0.22, 0.09)), 0.015, 0.015, w + 0.9, "fer", 6, false)


# =================================================================== les meubles
## Tous en repère de la pièce : (x, z) le centre au sol, yaw en degrés (0 : le meuble regarde +Z,
## vers la porte d'entrée).

func table(x: float, z: float, yaw: float, w: float = 1.4, d: float = 0.85, h: float = 0.76, nappe: String = "") -> void:
	var xf: Transform3D = L(x, 0, z, yaw)
	kit.box(xf * Transform3D(Basis(), Vector3(0, h - 0.03, 0)), Vector3(w, 0.06, d), "bois", 1.0)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			kit.box(xf * Transform3D(Basis(), Vector3(sx * (w * 0.5 - 0.07), (h - 0.06) * 0.5, sz * (d * 0.5 - 0.07))), Vector3(0.07, h - 0.06, 0.07), "bois_sombre", 1.0)
	if nappe != "":
		kit.box(xf * Transform3D(Basis(), Vector3(0, h + 0.005, 0)), Vector3(w * 0.8, 0.01, d + 0.1), "tissu_" + nappe, 1.0, 4 + 16 + 32)
	kit.col_box(xf * Transform3D(Basis(), Vector3(0, h * 0.5, 0)), Vector3(w, h, d))
	reserve(x, z, w + 0.2, d + 0.2)


func table_ronde(x: float, z: float, r: float = 0.6, h: float = 0.75) -> void:
	var xf: Transform3D = L(x, 0, z)
	kit.cyl(xf * Transform3D(Basis(), Vector3(0, h - 0.05, 0)), r, r, 0.05, "bois", 20)
	kit.cyl(xf * Transform3D(Basis(), Vector3(0, 0.0, 0)), 0.06, 0.06, h - 0.05, "bois_sombre", 8, false)
	kit.cyl(xf, 0.3, 0.25, 0.05, "bois_sombre", 12)
	kit.col_box(xf * Transform3D(Basis(), Vector3(0, h * 0.5, 0)), Vector3(r * 1.5, h, r * 1.5))
	reserve(x, z, r * 2.0, r * 2.0)


func chaise(x: float, z: float, yaw: float, coussin: String = "") -> void:
	var xf: Transform3D = L(x, 0, z, yaw)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.45, 0)), Vector3(0.44, 0.05, 0.42), "bois", 1.0)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			kit.box(xf * Transform3D(Basis(), Vector3(sx * 0.18, 0.22, sz * 0.17)), Vector3(0.04, 0.45, 0.04), "bois_sombre", 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.75, -0.19)), Vector3(0.44, 0.55, 0.04), "bois", 1.0)
	if coussin != "":
		kit.box(xf * Transform3D(Basis(), Vector3(0, 0.49, 0)), Vector3(0.38, 0.05, 0.36), "tissu_" + coussin, 1.0)


func tabouret(x: float, z: float) -> void:
	var xf: Transform3D = L(x, 0, z, rng.randf_range(0, 90))
	kit.cyl(xf * Transform3D(Basis(), Vector3(0, 0.42, 0)), 0.18, 0.18, 0.04, "bois", 12)
	for k in range(3):
		var a: float = TAU * k / 3.0
		kit.box(xf * Transform3D(Basis(Vector3(cos(a + PI * 0.5), 0, sin(a + PI * 0.5)), 0.12), Vector3(cos(a) * 0.12, 0.21, sin(a) * 0.12)), Vector3(0.035, 0.44, 0.035), "bois_sombre", 1.0)


func banc(x: float, z: float, yaw: float, w: float = 1.4) -> void:
	var xf: Transform3D = L(x, 0, z, yaw)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.44, 0)), Vector3(w, 0.06, 0.34), "bois", 1.0)
	for sx in [-1.0, 1.0]:
		kit.box(xf * Transform3D(Basis(), Vector3(sx * (w * 0.5 - 0.12), 0.21, 0)), Vector3(0.06, 0.42, 0.3), "bois_sombre", 1.0)


## Un lit (xf : la tête contre le mur, yaw : le lit regarde +Z local = le pied).
func lit(x: float, z: float, yaw: float, w: float = 1.0, couverture: String = "bleu", superpose: bool = false) -> void:
	var xf: Transform3D = L(x, 0, z, yaw)
	var len: float = 2.0
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.25, 0)), Vector3(w + 0.08, 0.2, len), "bois", 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.42, 0)), Vector3(w, 0.16, len - 0.06), "drap", 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.52, 0.2)), Vector3(w + 0.04, 0.06, len - 0.5), "tissu_" + couverture, 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.56, -len * 0.5 + 0.28)), Vector3(w * 0.75, 0.12, 0.36), "drap", 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.6, -len * 0.5 - 0.02)), Vector3(w + 0.12, 1.2, 0.08), "bois_sombre", 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.35, len * 0.5 + 0.02)), Vector3(w + 0.12, 0.7, 0.06), "bois_sombre", 1.0)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			kit.box(xf * Transform3D(Basis(), Vector3(sx * (w * 0.5 + 0.02), 0.08, sz * (len * 0.5 - 0.02))), Vector3(0.08, 0.16, 0.08), "bois_sombre", 1.0)
	if superpose:
		kit.box(xf * Transform3D(Basis(), Vector3(0, 1.45, 0)), Vector3(w + 0.08, 0.16, len), "bois", 1.0)
		kit.box(xf * Transform3D(Basis(), Vector3(0, 1.6, 0)), Vector3(w, 0.14, len - 0.06), "drap", 1.0)
		kit.box(xf * Transform3D(Basis(), Vector3(0, 1.68, 0.2)), Vector3(w + 0.04, 0.06, len - 0.5), "tissu_" + ["rouge", "vert", "jaune"][rng.randi() % 3], 1.0)
		for sx2 in [-1.0, 1.0]:
			kit.box(xf * Transform3D(Basis(), Vector3(sx2 * (w * 0.5 + 0.02), 1.0, len * 0.5 - 0.04)), Vector3(0.07, 2.0, 0.07), "bois_sombre", 1.0)
		for k in range(4):
			kit.box(xf * Transform3D(Basis(), Vector3(w * 0.25, 0.7 + k * 0.25, len * 0.5 + 0.03)), Vector3(0.4, 0.04, 0.04), "bois_sombre", 1.0)
	kit.col_box(xf * Transform3D(Basis(), Vector3(0, 0.3, 0)), Vector3(w + 0.1, 0.6, len))
	reserve(x, z, (w + 0.3) if absf(sin(deg_to_rad(yaw))) < 0.5 else 2.3, 2.3 if absf(sin(deg_to_rad(yaw))) < 0.5 else (w + 0.3))


func armoire(x: float, z: float, yaw: float, w: float = 1.1, h: float = 2.0) -> void:
	var xf: Transform3D = L(x, 0, z, yaw)
	kit.box(xf * Transform3D(Basis(), Vector3(0, h * 0.5, 0)), Vector3(w, h, 0.55), "bois", 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, h + 0.04, 0)), Vector3(w + 0.1, 0.08, 0.62), "bois_sombre", 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, h * 0.5 + 0.05, 0.28)), Vector3(0.02, h - 0.3, 0.02), "bois_sombre", 1.0)
	for sx in [-1.0, 1.0]:
		kit.box(xf * Transform3D(Basis(), Vector3(sx * w * 0.25, h * 0.5 + 0.05, 0.285)), Vector3(w * 0.38, h * 0.7, 0.01), "bois_clair", 1.0, 16)
		kit.cyl(Transform3D(xf.basis * Basis(Vector3.RIGHT, PI * 0.5), xf * Vector3(sx * 0.07, h * 0.5, 0.3)), 0.025, 0.025, 0.04, "or", 6)
	kit.col_box(xf * Transform3D(Basis(), Vector3(0, h * 0.5, 0)), Vector3(w, h, 0.55))
	reserve(x, z, w + 0.2, 0.8)


## Une étagère (ou une bibliothèque si livres) contre un mur.
func etagere(x: float, z: float, yaw: float, w: float = 1.2, h: float = 1.9, livres: bool = true, rows: int = 4) -> void:
	var xf: Transform3D = L(x, 0, z, yaw)
	var dp: float = 0.36
	kit.box(xf * Transform3D(Basis(), Vector3(0, h * 0.5, -dp * 0.5 + 0.01)), Vector3(w, h, 0.02), "bois_sombre", 1.0)
	for sx in [-1.0, 1.0]:
		kit.box(xf * Transform3D(Basis(), Vector3(sx * (w * 0.5 - 0.02), h * 0.5, 0)), Vector3(0.04, h, dp), "bois", 1.0)
	for i in range(rows + 1):
		var y: float = 0.08 + (h - 0.12) * float(i) / rows
		kit.box(xf * Transform3D(Basis(), Vector3(0, y, 0)), Vector3(w, 0.03, dp), "bois", 1.0)
		if livres and i < rows:
			var bx: float = -w * 0.5 + 0.06
			while bx < w * 0.5 - 0.12:
				var bw: float = rng.randf_range(0.03, 0.07)
				var bh: float = rng.randf_range(0.2, 0.32)
				var col: String = ["rouge", "bleu", "vert", "brun", "jaune", "violet", "noir", "creme"][rng.randi() % 8]
				if rng.randf() < 0.08:
					bx += 0.1
					continue
				kit.box(xf * Transform3D(Basis(Vector3.BACK, rng.randf_range(-0.04, 0.04)), Vector3(bx + bw * 0.5, y + 0.015 + bh * 0.5, 0.0)), Vector3(bw, bh, 0.24), "tissu_" + col, 0.5)
				bx += bw + 0.004
	kit.col_box(xf * Transform3D(Basis(), Vector3(0, h * 0.5, 0)), Vector3(w, h, dp))
	reserve(x, z, w + 0.1, 0.6)


## Une petite étagère murale chargée de bocaux / pots / objets (key des objets).
func etagere_murale(x: float, y: float, z: float, yaw: float, w: float, key: String = "ceramique", n: int = 5) -> void:
	mark_wall(x, y, z, w * 0.5 + 0.1)
	var xf: Transform3D = L(x, y, z, yaw)
	kit.box(xf, Vector3(w, 0.03, 0.25), "bois", 1.0)
	for sx in [-1.0, 1.0]:
		kit.box(xf * Transform3D(Basis(), Vector3(sx * (w * 0.4), -0.08, -0.08)), Vector3(0.03, 0.16, 0.08), "bois_sombre", 1.0)
	for i in range(n):
		var px: float = -w * 0.5 + w * (i + 0.5) / n
		var r: float = rng.randf_range(0.04, 0.07)
		var hp: float = rng.randf_range(0.1, 0.2)
		var bx: Transform3D = xf * Transform3D(Basis(), Vector3(px, 0.015, 0))
		# V247 : chaque pot se prend
		prise(sorte_de(key), bx, r, hp, func() -> void: kit.cyl(bx, r, r * 0.9, hp, key, 10))


func coffre_deco(x: float, z: float, yaw: float) -> void:
	var xf: Transform3D = L(x, 0, z, yaw)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.25, 0)), Vector3(0.9, 0.5, 0.5), "bois", 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.52, 0)), Vector3(0.94, 0.06, 0.54), "bois_sombre", 1.0)
	for sx in [-1.0, 1.0]:
		kit.box(xf * Transform3D(Basis(), Vector3(sx * 0.3, 0.27, 0)), Vector3(0.05, 0.54, 0.52), "fer", 1.0)
	kit.col_box(xf * Transform3D(Basis(), Vector3(0, 0.27, 0)), Vector3(0.9, 0.54, 0.5))
	reserve(x, z, 1.0, 0.7)


func tonneau(x: float, z: float, couche: bool = false) -> void:
	var xf: Transform3D = L(x, 0, z, rng.randf_range(0, 180))
	if couche:
		xf = xf * Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.45, 0.32, 0))
	kit.cyl(xf, 0.3, 0.34, 0.45, "bois", 14, false)
	kit.cyl(xf * Transform3D(Basis(), Vector3(0, 0.45, 0)), 0.34, 0.3, 0.45, "bois", 14, true)
	kit.cyl(xf, 0.3, 0.3, 0.02, "bois_sombre", 14, true)
	for y in [0.1, 0.45, 0.8]:
		kit.cyl(xf * Transform3D(Basis(), Vector3(0, y - 0.02, 0)), 0.32 + (0.02 if y == 0.45 else 0.0), 0.32 + (0.02 if y == 0.45 else 0.0), 0.05, "fer", 14, false)
	if not couche:
		kit.col_box(L(x, 0.45, z), Vector3(0.6, 0.9, 0.6))
	reserve(x, z, 0.75, 0.75)


func caisse(x: float, z: float, s: float = 0.6, y: float = 0.0) -> void:
	var xf: Transform3D = L(x, y, z, rng.randf_range(-12, 12))
	kit.box(xf * Transform3D(Basis(), Vector3(0, s * 0.5, 0)), Vector3(s, s, s), "bois_clair", 0.6)
	for sy in [0.08, s - 0.08]:
		kit.box(xf * Transform3D(Basis(), Vector3(0, sy, 0)), Vector3(s + 0.02, 0.06, s + 0.02), "bois_sombre", 1.0)
	if y < 0.1:
		kit.col_box(xf * Transform3D(Basis(), Vector3(0, s * 0.5, 0)), Vector3(s, s, s))
		reserve(x, z, s + 0.15, s + 0.15)


func tapis(x: float, z: float, yaw: float, w: float, d: float, idx: int = -1) -> void:
	var n: int = (pal["tapis"] as Array).size()
	var k: int = idx if idx >= 0 else rng.randi() % n
	kit.box(L(x, 0.006, z, yaw), Vector3(w, 0.012, d), "tapis_%d" % (k % n), maxf(w, d), 4)


## Un tableau sur un mur (xf du mur : yaw tel que le tableau regarde l'intérieur).
func tableau(x: float, y: float, z: float, yaw: float, w: float = 0.8, h: float = 0.6, idx: int = -1) -> void:
	mark_wall(x, y, z, w * 0.5 + 0.15)
	var n: int = (pal["tableaux"] as Array).size()
	var k: int = idx if idx >= 0 else rng.randi() % n
	var xf: Transform3D = L(x, y, z, yaw)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0, 0.02)), Vector3(w, h, 0.02), "tableau_%d" % (k % n), maxf(w, h), 16)
	for s in [-1.0, 1.0]:
		kit.box(xf * Transform3D(Basis(), Vector3(s * (w * 0.5 + 0.03), 0, 0.03)), Vector3(0.06, h + 0.12, 0.04), "or" if rng.randf() < 0.4 else "bois_sombre", 1.0)
		kit.box(xf * Transform3D(Basis(), Vector3(0, s * (h * 0.5 + 0.03), 0.03)), Vector3(w + 0.12, 0.06, 0.04), "or" if rng.randf() < 0.4 else "bois_sombre", 1.0)


## La cheminée (contre un mur) : un vrai feu (flammes, lumière qui vacille) si allume.
func cheminee(x: float, z: float, yaw: float, allume: bool = true) -> Vector3:
	var xf: Transform3D = L(x, 0, z, yaw)
	var key: String = "pierre" if style not in ["braise", "boucan", "astralys"] else ("brique" if style == "boucan" else "pierre_lisse")
	kit.box(xf * Transform3D(Basis(), Vector3(-0.65, 0.55, 0)), Vector3(0.3, 1.1, 0.6), key, 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0.65, 0.55, 0)), Vector3(0.3, 1.1, 0.6), key, 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 1.2, 0)), Vector3(1.7, 0.2, 0.7), "bois_sombre", 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 1.3 + (H - 1.3) * 0.5, -0.12)), Vector3(1.2, H - 1.3, 0.4), key, 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.55, -0.22)), Vector3(1.0, 1.1, 0.1), "noir", 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.03, 0.15)), Vector3(1.6, 0.06, 0.9), key, 1.0)
	for k in range(3):
		kit.cyl(Transform3D(xf.basis * Basis(Vector3.BACK, PI * 0.5) * Basis(Vector3.UP, 0.3 * k), xf * Vector3(-0.3, 0.12 + k * 0.05, -0.05 + k * 0.05)), 0.06, 0.06, 0.6, "bois_sombre", 6, true)
	kit.col_box(xf * Transform3D(Basis(), Vector3(0, 0.6, -0.05)), Vector3(1.6, 1.2, 0.6))
	reserve(x, z, 1.9, 1.3)
	# sur le manteau : des petites choses
	for i in range(3):
		kit.cyl(xf * Transform3D(Basis(), Vector3(-0.55 + i * 0.5, 1.3, 0.05)), 0.05, 0.04, 0.16 + 0.05 * i, ["ceramique", "cuivre", "terre_cuite"][i], 10)
	var fire_at: Vector3 = xf * Vector3(0, 0.3, 0.0)
	if allume:
		fire(fire_at, 0.9)
	return xf * Vector3(0, 0, 0.9)


## Le foyer de la maison, selon la ville (cheminée, poêle, brasero, irori, four de terre,
## pierres du foyer, lampe de cristal…), contre le mur, qui regarde +Z local.
func foyer(x: float, z: float, yaw: float, allume: bool = true) -> void:
	var kind: String = str(pal.get("foyer", "cheminee"))
	var xf: Transform3D = L(x, 0, z, yaw)
	match kind:
		"cheminee":
			cheminee(x, z, yaw, allume)
		"poele", "cuisiniere":
			kit.cyl(xf, 0.32, 0.32, 0.85, "fer", 14)
			kit.cyl(xf * Transform3D(Basis(), Vector3(0, 0.85, 0)), 0.36, 0.36, 0.06, "fer", 14)
			for k in range(4):
				var a: float = TAU * k / 4.0 + 0.6
				kit.box(xf * Transform3D(Basis(), Vector3(cos(a) * 0.26, -0.0, sin(a) * 0.26)), Vector3(0.05, 0.12, 0.05), "fer", 1.0)
			kit.cyl(xf * Transform3D(Basis(), Vector3(0, 0.9, -0.1)), 0.08, 0.08, H - 0.9, "fer", 10, false)
			kit.box(xf * Transform3D(Basis(), Vector3(0, 0.35, 0.3)), Vector3(0.3, 0.22, 0.02), "noir" if not allume else "flamme", 1.0, 16)
			kit.cyl(xf * Transform3D(Basis(), Vector3(0.12, 0.91, 0.05)), 0.12, 0.1, 0.16, "cuivre", 10)
			kit.col_box(xf * Transform3D(Basis(), Vector3(0, 0.45, 0)), Vector3(0.7, 0.9, 0.7))
			reserve(x, z, 1.1, 1.1)
			if allume:
				var l := OmniLight3D.new()
				l.light_color = Color(1.0, 0.55, 0.25)
				l.light_energy = 1.0
				l.omni_range = 4.0
				root.add_child(l)
				l.global_position = xf * Vector3(0, 0.4, 0.5)
				flames.append([l, 1.0])
		"brasero", "foyer_pierres":
			if kind == "brasero":
				kit.cyl(xf, 0.12, 0.2, 0.5, "cuivre", 12)
				kit.cyl(xf * Transform3D(Basis(), Vector3(0, 0.5, 0)), 0.42, 0.28, 0.2, "cuivre", 16)
				if allume:
					fire(xf * Vector3(0, 0.68, 0), 0.7)
			else:
				for k2 in range(9):
					var a2: float = TAU * k2 / 9.0
					kit.box(Transform3D(xf.basis * Basis(Vector3.UP, a2), xf * Vector3(cos(a2) * 0.5, 0.1, sin(a2) * 0.5)), Vector3(0.22, 0.2, 0.18), "pierre", 0.5)
				kit.cyl(xf * Transform3D(Basis(), Vector3(0, 0.0, 0)), 0.4, 0.4, 0.04, "noir", 14)
				if allume:
					fire(xf * Vector3(0, 0.15, 0), 0.8)
			kit.col_box(xf * Transform3D(Basis(), Vector3(0, 0.3, 0)), Vector3(1.0, 0.6, 1.0))
			reserve(x, z, 1.4, 1.4)
		"irori":
			kit.box(xf * Transform3D(Basis(), Vector3(0, 0.06, 0)), Vector3(1.3, 0.12, 1.3), "bois_sombre", 1.0)
			kit.box(xf * Transform3D(Basis(), Vector3(0, 0.07, 0)), Vector3(1.0, 0.12, 1.0), "noir", 1.0, 4)
			kit.box(xf * Transform3D(Basis(), Vector3(0, H * 0.5 + 0.6, 0)), Vector3(0.03, H - 1.3, 0.03), "fer", 1.0)
			kit.cyl(xf * Transform3D(Basis(), Vector3(0, 0.55, 0)), 0.2, 0.24, 0.26, "fer", 12)
			if allume:
				fire(xf * Vector3(0, 0.15, 0), 0.6)
			kit.col_box(xf * Transform3D(Basis(), Vector3(0, 0.1, 0)), Vector3(1.3, 0.2, 1.3))
			reserve(x, z, 1.6, 1.6)
		"four":
			if style == "pasta":
				_four169(xf, x, z, allume)
				return
			kit.cyl(xf, 0.65, 0.55, 0.6, "terre_cuite", 16)
			kit.cyl(xf * Transform3D(Basis(), Vector3(0, 0.6, 0)), 0.55, 0.05, 0.7, "terre_cuite", 16)
			kit.box(xf * Transform3D(Basis(), Vector3(0, 0.35, 0.58)), Vector3(0.4, 0.35, 0.02), "flamme" if allume else "noir", 1.0, 16)
			kit.col_box(xf * Transform3D(Basis(), Vector3(0, 0.6, 0)), Vector3(1.2, 1.2, 1.2))
			reserve(x, z, 1.5, 1.5)
			if allume:
				var l2 := OmniLight3D.new()
				l2.light_color = Color(1.0, 0.55, 0.25)
				l2.light_energy = 1.0
				l2.omni_range = 4.0
				root.add_child(l2)
				l2.global_position = xf * Vector3(0, 0.4, 0.9)
				flames.append([l2, 1.0])
		"ethanol":
			# V117 : une cheminée à l'éthanol : un long caisson blanc, sa vitre, deux petites flammes
			kit.box(xf * Transform3D(Basis(), Vector3(0, 0.42, 0)), Vector3(1.5, 0.84, 0.4), "ceramique", 1.0)
			kit.box(xf * Transform3D(Basis(), Vector3(0, 0.4, 0.17)), Vector3(1.2, 0.34, 0.08), "noir", 1.0)
			kit.box(xf * Transform3D(Basis(), Vector3(0, 0.4, 0.212)), Vector3(1.22, 0.36, 0.006), "verre", 1.0)
			kit.box(xf * Transform3D(Basis(), Vector3(0, 0.86, 0.02)), Vector3(1.56, 0.04, 0.46), "bois", 1.0)
			if allume:
				for k4 in [-0.3, 0.3]:
					fire(xf * Vector3(k4, 0.26, 0.15), 0.32)
			kit.col_box(xf * Transform3D(Basis(), Vector3(0, 0.42, 0)), Vector3(1.5, 0.84, 0.4))
			reserve(x, z, 1.8, 0.8)
		"cristal":
			kit.cyl(xf, 0.3, 0.2, 0.5, "argent", 12)
			for k3 in range(5):
				var a3: float = TAU * k3 / 5.0
				kit.cyl(Transform3D(xf.basis * Basis(Vector3(cos(a3), 0, sin(a3)).cross(Vector3.UP).normalized(), 0.25), xf * Vector3(cos(a3) * 0.08, 0.5, sin(a3) * 0.08)), 0.07, 0.0, 0.6 + 0.1 * k3, "cristal", 6)
			var l3 := OmniLight3D.new()
			l3.light_color = Color(0.55, 0.8, 1.0)
			l3.light_energy = 1.4
			l3.omni_range = 6.0
			root.add_child(l3)
			l3.global_position = xf * Vector3(0, 1.0, 0.2)
			lights.append(l3)
			kit.col_box(xf * Transform3D(Basis(), Vector3(0, 0.5, 0)), Vector3(0.6, 1.0, 0.6))
			reserve(x, z, 0.9, 0.9)


## V169 : le four à pain des maisons d'Al Dente : le socle de moellons et sa niche à bois, la coupole de
## terre cuite (une vraie demi-sphère), la bouche en arc et son cintre de briques, la suie, la petite
## cheminée, la pelle appuyée ; le feu dans la bouche quand il est allumé.
func _four169(xf: Transform3D, x: float, z: float, allume: bool) -> void:
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.36, 0)), Vector3(1.45, 0.72, 1.3), "pierre", 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.74, 0)), Vector3(1.55, 0.06, 1.38), "pierre_lisse", 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.3, 0.6)), Vector3(0.9, 0.42, 0.12), "noir", 1.0, 16)
	for k in range(4):
		kit.cyl(Transform3D(xf.basis * Basis(Vector3.BACK, PI * 0.5), xf * Vector3(0.38, 0.14 + (k % 2) * 0.13, 0.48 - (k / 2) * 0.14)), 0.06, 0.06, 0.76, "bois_sombre", 7)
	var r0: float = 0.64
	var n: int = 9
	for i in range(n):
		var a0: float = PI * 0.5 * i / n
		var a1: float = PI * 0.5 * (i + 1) / n
		var y0: float = 0.77 + r0 * sin(a0) * 0.92
		var y1: float = 0.77 + r0 * sin(a1) * 0.92
		kit.cyl(xf * Transform3D(Basis(), Vector3(0, y0, -0.05)), r0 * cos(a0), r0 * cos(a1) + (0.0 if i < n - 1 else 0.0), y1 - y0, "terre_cuite", 24, i == n - 1)
	# la bouche : un arc sombre, son cintre de briques, la suie au-dessus
	var mz: float = 0.6
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.93, mz - 0.02)), Vector3(0.4, 0.3, 0.06), "flamme" if allume else "noir", 1.0, 16)
	kit.cyl(Transform3D(xf.basis * Basis(Vector3.RIGHT, PI * 0.5), xf * Vector3(0, 1.08, mz - 0.05)), 0.2, 0.2, 0.06, "flamme" if allume else "noir", 16)
	for s in range(11):
		var aa: float = PI * s / 10.0
		kit.box(Transform3D(xf.basis * Basis(Vector3.BACK, aa - PI * 0.5), xf * Vector3(cos(aa) * 0.26, 1.08 + sin(aa) * 0.26, mz)), Vector3(0.09, 0.12, 0.14), "brique", 1.0)
	for sx in [-0.26, 0.26]:
		kit.box(xf * Transform3D(Basis(), Vector3(sx, 0.93, mz)), Vector3(0.12, 0.32, 0.14), "brique", 1.0)
	kit.box(xf * Transform3D(Basis(Vector3.RIGHT, -0.5), Vector3(0, 1.36, mz - 0.1)), Vector3(0.36, 0.22, 0.01), "noir", 1.0, 16)
	kit.cyl(xf * Transform3D(Basis(), Vector3(0, 1.28, 0.22)), 0.09, 0.08, 0.55, "terre_cuite", 12)
	kit.ring(xf * Transform3D(Basis(), Vector3(0, 1.8, 0.22)), 0.07, 0.11, 0.05, "terre_cuite", 12)
	# la pelle à pain, appuyée
	kit.box(xf * Transform3D(Basis(Vector3.BACK, 0.22), Vector3(0.82, 0.95, 0.5)), Vector3(0.035, 1.8, 0.035), "bois_clair", 1.0)
	kit.box(xf * Transform3D(Basis(Vector3.BACK, 0.22), Vector3(0.62, 0.1, 0.5)), Vector3(0.26, 0.2, 0.015), "bois_clair", 1.0)
	kit.col_box(xf * Transform3D(Basis(), Vector3(0, 0.7, 0)), Vector3(1.45, 1.4, 1.3))
	reserve(x, z, 1.7, 1.6)
	if allume:
		var l2 := OmniLight3D.new()
		l2.light_color = Color(1.0, 0.55, 0.25)
		l2.light_energy = 1.1
		l2.omni_range = 4.5
		root.add_child(l2)
		l2.global_position = xf * Vector3(0, 1.0, 1.0)
		flames.append([l2, 1.1])


## Un petit feu : des flammes en particules et une lumière chaude qui vacille.
func fire(at: Vector3, s: float = 1.0) -> void:
	var p := CPUParticles3D.new()
	p.amount = 26
	p.lifetime = 0.7
	p.direction = Vector3.UP
	p.spread = 12.0
	p.initial_velocity_min = 0.3 * s
	p.initial_velocity_max = 0.7 * s
	p.gravity = Vector3(0, 0.6, 0)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.18 * s
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.2
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0.6))
	curve.add_point(Vector2(0.3, 1.0))
	curve.add_point(Vector2(1, 0.0))
	p.scale_amount_curve = curve
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.85, 0.4, 1.0))
	grad.set_color(1, Color(0.9, 0.25, 0.05, 0.0))
	p.color_ramp = grad
	var q := QuadMesh.new()
	q.size = Vector2(0.22, 0.3) * s
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = dot_texture()
	q.material = m
	p.mesh = q
	root.add_child(p)
	p.global_position = at
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.6, 0.3)
	l.light_energy = 1.8 * s
	l.omni_range = 5.5 * s
	l.shadow_enabled = false
	root.add_child(l)
	l.global_position = at + Vector3.UP * 0.4
	flames.append([l, 1.8 * s])


func bougie(x: float, y: float, z: float, lumiere: bool = true) -> void:
	# V247 : la bougie se prend (sa lumière la suit)
	prise("bougie", L(x, y, z), 0.03, 0.175, func() -> void:
		kit.cyl(L(x, y, z), 0.025, 0.025, 0.14, "ceramique", 8)
		kit.cyl(L(x, y + 0.14, z), 0.008, 0.0, 0.035, "flamme", 6, false)
		if lumiere:
			var l := OmniLight3D.new()
			l.light_color = Color(1.0, 0.7, 0.4)
			l.light_energy = 0.7
			l.omni_range = 3.2
			root.add_child(l)
			l.global_position = P(x, y + 0.25, z)
			flames.append([l, 0.7]))


static func dot_texture() -> Texture2D:
	if _dot != null:
		return _dot
	var g := GradientTexture2D.new()
	var gr := Gradient.new()
	gr.set_color(0, Color(1, 1, 1, 1))
	gr.set_color(1, Color(1, 1, 1, 0))
	g.gradient = gr
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 0.5)
	g.width = 64
	g.height = 64
	_dot = g
	return _dot


## La cuisine : un plan de travail, un fourneau (ou un four), des casseroles, des bocaux.
func cuisine(x: float, z: float, yaw: float, w: float = 2.4) -> void:
	var xf: Transform3D = L(x, 0, z, yaw)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.45, 0)), Vector3(w, 0.9, 0.6), "bois", 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.92, 0.02)), Vector3(w + 0.04, 0.05, 0.66), "pierre_lisse", 1.0)
	for i in range(int(w / 0.6)):
		kit.box(xf * Transform3D(Basis(), Vector3(-w * 0.5 + 0.3 + i * 0.6, 0.45, 0.305)), Vector3(0.52, 0.75, 0.01), "bois_clair", 1.0, 16)
	# le fourneau, à gauche
	kit.box(xf * Transform3D(Basis(), Vector3(-w * 0.5 - 0.4, 0.45, 0)), Vector3(0.75, 0.9, 0.62), "fer", 1.0)
	kit.cyl(xf * Transform3D(Basis(), Vector3(-w * 0.5 - 0.4, 0.9, 0.0)), 0.18, 0.2, 0.22, "cuivre", 12)
	kit.box(xf * Transform3D(Basis(), Vector3(-w * 0.5 - 0.4, 0.45, 0.315)), Vector3(0.5, 0.35, 0.01), "noir", 1.0, 16)
	# des casseroles pendues, des bocaux, une miche
	# V247 : les casseroles, les bocaux et la miche se prennent
	for i2 in range(3):
		var cb: Transform3D = xf * Transform3D(Basis(), Vector3(-w * 0.3 + i2 * 0.35, 1.55, -0.2))
		var cr: float = 0.1 + i2 * 0.02
		prise("casserole", cb, cr, 0.1, func() -> void: kit.cyl(cb, cr, cr, 0.1, "cuivre", 10))
	kit.box(xf * Transform3D(Basis(), Vector3(0, 1.7, -0.28)), Vector3(w, 0.04, 0.04), "fer", 1.0)
	for i3 in range(4):
		var jb: Transform3D = xf * Transform3D(Basis(), Vector3(w * 0.15 + i3 * 0.16, 0.945, -0.15))
		var jm: String = ["verre", "confiture", "ceramique", "terre_cuite"][i3]
		prise(sorte_de(jm), jb, 0.05, 0.16, func() -> void: kit.cyl(jb, 0.05, 0.05, 0.16, jm, 10))
	var pb: Transform3D = xf * Transform3D(Basis(Vector3.UP, 0.4), Vector3(-w * 0.15, 0.95, 0.0))
	prise("pain", pb, 0.15, 0.1, func() -> void: kit.box(pb * Transform3D(Basis(), Vector3(0, 0.05, 0)), Vector3(0.3, 0.1, 0.16), "pain", 1.0))
	kit.col_box(xf * Transform3D(Basis(), Vector3(-0.2, 0.45, 0)), Vector3(w + 0.8, 0.9, 0.6))
	reserve(x, z, w + 1.0, 0.9)


## Un fauteuil (assise basse, accoudoirs).
## V178 : l'assise basse (0,38, celle d'un fauteuil de salon) et moins profonde (le bord à 0,3 du milieu) :
## celui qu'on y assoit (au milieu ; la pose « assis » met le bassin à 0,46 du sol) avait les cuisses dans
## le coussin, et les jambes qui ressortaient par-devant.
func fauteuil(x: float, z: float, yaw: float, c: String = "rouge") -> void:
	var xf: Transform3D = L(x, 0, z, yaw)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.18, -0.04)), Vector3(0.8, 0.2, 0.67), "tissu_" + c, 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.33, 0.0)), Vector3(0.6, 0.1, 0.56), "tissu_" + c, 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.7, -0.32)), Vector3(0.8, 0.84, 0.15), "tissu_" + c, 1.0)
	for sx in [-1.0, 1.0]:
		kit.box(xf * Transform3D(Basis(), Vector3(sx * 0.36, 0.46, -0.04)), Vector3(0.12, 0.36, 0.67), "tissu_" + c, 1.0)
	kit.col_box(xf * Transform3D(Basis(), Vector3(0, 0.4, 0)), Vector3(0.8, 0.8, 0.75))
	reserve(x, z, 1.0, 1.0)


## V178 : comme le fauteuil, l'assise basse (0,39) et moins profonde (le bord à 0,3 du milieu) : les
## jambes de ceux qu'on y assoit ressortaient par le devant.
func canape(x: float, z: float, yaw: float, c: String = "vert", w: float = 1.9) -> void:
	var xf: Transform3D = L(x, 0, z, yaw)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.17, -0.06)), Vector3(w, 0.2, 0.73), "tissu_" + c, 1.0)
	for i in range(2):
		kit.box(xf * Transform3D(Basis(), Vector3(-w * 0.25 + i * w * 0.5, 0.33, -0.01)), Vector3(w * 0.48, 0.12, 0.6), "tissu_" + c, 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.63, -0.36)), Vector3(w, 0.72, 0.16), "tissu_" + c, 1.0)
	for sx in [-1.0, 1.0]:
		kit.box(xf * Transform3D(Basis(), Vector3(sx * (w * 0.5 - 0.06), 0.45, -0.06)), Vector3(0.14, 0.36, 0.73), "tissu_" + c, 1.0)
	kit.box(xf * Transform3D(Basis(Vector3.BACK, 0.2), Vector3(w * 0.3, 0.6, -0.15)), Vector3(0.35, 0.3, 0.12), "tissu_" + ["jaune", "rose", "creme", "orange"][rng.randi() % 4], 1.0)
	kit.col_box(xf * Transform3D(Basis(), Vector3(0, 0.4, 0)), Vector3(w, 0.8, 0.85))
	reserve(x, z, w + 0.2, 1.1)


## Une plante en pot (y : posée sur un meuble à cette hauteur).
func plante(x: float, z: float, y: float = 0.0, s: float = 1.0) -> void:
	var xf: Transform3D = L(x, y, z)
	var fn := func() -> void:
		kit.cyl(xf, 0.14 * s, 0.18 * s, 0.28 * s, "terre_cuite", 12)
		kit.cyl(xf * Transform3D(Basis(), Vector3(0, 0.27 * s, 0)), 0.15 * s, 0.15 * s, 0.01, "terreau", 12)
		for k in range(6):
			var a: float = TAU * k / 6.0 + rng.randf()
			var lx: Transform3D = xf * Transform3D(Basis(Vector3.UP, -a) * Basis(Vector3.RIGHT, rng.randf_range(0.4, 0.9)), Vector3(0, 0.28 * s, 0))
			kit.box(lx * Transform3D(Basis(), Vector3(0, 0.22 * s, 0)), Vector3(0.12 * s, 0.45 * s, 0.02), "feuillage", 1.0)
	# V247 : un pot de fleurs se prend (pas les grandes plantes)
	if s <= 1.2:
		prise("pot_fleurs", xf, 0.18 * s, 0.3 * s, fn)
	else:
		fn.call()
	if y < 0.1:
		reserve(x, z, 0.5 * s, 0.5 * s)


## Une horloge comtoise contre un mur.
func horloge(x: float, z: float, yaw: float) -> Vector3:
	var xf: Transform3D = L(x, 0, z, yaw)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.95, 0)), Vector3(0.45, 1.9, 0.32), "bois", 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 2.0, 0)), Vector3(0.55, 0.25, 0.36), "bois_sombre", 1.0)
	kit.cyl(Transform3D(xf.basis * Basis(Vector3.RIGHT, PI * 0.5), xf * Vector3(0, 1.55, 0.17)), 0.17, 0.17, 0.01, "ceramique", 18)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.8, 0.165)), Vector3(0.22, 0.8, 0.01), "verre", 1.0, 16)
	kit.cyl(xf * Transform3D(Basis(), Vector3(0, 0.45, 0.14)), 0.07, 0.07, 0.02, "or", 12)
	kit.col_box(xf * Transform3D(Basis(), Vector3(0, 1.0, 0)), Vector3(0.5, 2.0, 0.35))
	reserve(x, z, 0.7, 0.6)
	return xf * Vector3(0, 0, 0.6)


## Un drap blanc posé sur un meuble (maison abandonnée).
func drape(x: float, z: float, yaw: float, w: float, d: float, h: float) -> void:
	var xf: Transform3D = L(x, 0, z, yaw)
	kit.box(xf * Transform3D(Basis(), Vector3(0, h * 0.5, 0)), Vector3(w, h, d), "drap", 1.0, 63 - 8)
	kit.box(xf * Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, h * 0.2, d * 0.5 + 0.04)), Vector3(w + 0.04, h * 0.45, 0.02), "drap", 1.0)
	kit.col_box(xf * Transform3D(Basis(), Vector3(0, h * 0.5, 0)), Vector3(w, h, d))
	reserve(x, z, w + 0.2, d + 0.2)


## Des toiles d'araignée dans les coins du plafond.
func toiles(n: int = 4) -> void:
	var hw: float = W * 0.5
	var hd: float = D * 0.5
	var corners: Array = [[-hw, -hd, 45.0], [hw, -hd, -45.0], [-hw, hd, 135.0], [hw, hd, -135.0]]
	for i in range(mini(n, 4)):
		var c: Array = corners[i]
		var s: float = rng.randf_range(0.7, 1.1)
		var xf: Transform3D = L(float(c[0]), H - 0.02, float(c[1]), float(c[2]) + 180.0)
		var q := xf * Transform3D(Basis(Vector3.RIGHT, -PI * 0.25), Vector3(0, -s * 0.35, -s * 0.35))
		kit.quad(q, s * 1.2, s * 1.0, "toile", Vector2(0, 0), Vector2(1, 1), true)


## De la poussière qui danse dans la lumière (particules lentes).
func poussiere(n: int = 40) -> void:
	var p := CPUParticles3D.new()
	p.amount = n
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = 0.01
	p.initial_velocity_max = 0.05
	p.gravity = Vector3(0, -0.005, 0)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(W * 0.45, H * 0.4, D * 0.45)
	p.scale_amount_min = 0.3
	p.scale_amount_max = 0.8
	var q := QuadMesh.new()
	q.size = Vector2(0.03, 0.03)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(1.0, 0.95, 0.85, 0.5)
	m.albedo_texture = dot_texture()
	q.material = m
	p.mesh = q
	root.add_child(p)
	p.global_position = P(0, H * 0.5, 0)


## Une trappe dans le sol (la descente vers la cave). Renvoie son centre.
func trappe(x: float, z: float) -> Vector3:
	kit.box(L(x, 0.01, z), Vector3(1.1, 0.03, 1.1), "bois_sombre", 1.0, 4)
	for k in range(5):
		kit.box(L(x - 0.44 + k * 0.22, 0.03, z), Vector3(0.2, 0.02, 1.0), "bois", 1.0, 4)
	kit.box(L(x, 0.04, z - 0.25), Vector3(0.9, 0.02, 0.06), "fer", 1.0, 4)
	kit.box(L(x, 0.04, z + 0.25), Vector3(0.9, 0.02, 0.06), "fer", 1.0, 4)
	kit.ring(L(x + 0.35, 0.03, z), 0.05, 0.07, 0.02, "fer", 10)
	return P(x, 0, z)


## Une échelle posée contre un mur.
func echelle(x: float, z: float, yaw: float, h: float = 2.4) -> void:
	var xf: Transform3D = L(x, 0, z, yaw) * Transform3D(Basis(Vector3.RIGHT, -0.22), Vector3.ZERO)
	for sx in [-1.0, 1.0]:
		kit.box(xf * Transform3D(Basis(), Vector3(sx * 0.22, h * 0.5, 0)), Vector3(0.05, h, 0.05), "bois_clair", 1.0)
	for i in range(int(h / 0.3)):
		kit.box(xf * Transform3D(Basis(), Vector3(0, 0.25 + i * 0.3, 0)), Vector3(0.44, 0.035, 0.035), "bois_clair", 1.0)


## Des assiettes, des verres et un plat au milieu d'une table (hauteur y).
func couverts(x: float, z: float, y: float, places: Array, plat: String = "soupe") -> void:
	# V247 : les assiettes, les verres et le plat se prennent
	for pp in places:
		var p: Vector2 = pp
		prise("assiette", L(x + p.x, y, z + p.y), 0.13, 0.02, func() -> void: kit.cyl(L(x + p.x, y, z + p.y), 0.13, 0.12, 0.02, "ceramique", 14))
		prise("verre", L(x + p.x * 1.3 + 0.12, y, z + p.y * 1.3), 0.035, 0.1, func() -> void: kit.cyl(L(x + p.x * 1.3 + 0.12, y, z + p.y * 1.3), 0.035, 0.03, 0.1, "verre", 8, false))
	prise("plat", L(x, y, z), 0.2, 0.125, func() -> void:
		kit.cyl(L(x, y, z), 0.2, 0.17, 0.12, "ceramique", 16)
		kit.cyl(L(x, y + 0.11, z), 0.19, 0.19, 0.005, plat, 16))


## Un gâteau d'anniversaire (avec des bougies allumées).
func gateau(x: float, y: float, z: float) -> void:
	kit.cyl(L(x, y, z), 0.22, 0.22, 0.02, "argent", 18)
	kit.cyl(L(x, y + 0.02, z), 0.18, 0.18, 0.12, "gateau", 18)
	kit.cyl(L(x, y + 0.14, z), 0.13, 0.13, 0.09, "chocolat", 18)
	for k in range(5):
		var a: float = TAU * k / 5.0
		bougie(x + cos(a) * 0.08, y + 0.23, z + sin(a) * 0.08, k == 0)


## Une guirlande de fanions d'un mur à l'autre.
func guirlande(a: Vector3, b: Vector3, n: int = 12) -> void:
	var colors: Array = ["rouge", "jaune", "bleu", "vert", "rose", "orange", "violet", "turquoise"]
	for i in range(n):
		var t: float = (i + 0.5) / n
		var p: Vector3 = a.lerp(b, t) + Vector3.DOWN * sin(t * PI) * 0.35
		var dir: Vector3 = (b - a).normalized()
		var xf := Transform3D(Basis(Vector3.UP, atan2(dir.x, dir.z) + PI * 0.5), p)
		kit.tri("tissu_" + colors[i % colors.size()], xf * Vector3(-0.1, 0, 0), xf * Vector3(0.1, 0, 0), xf * Vector3(0, -0.22, 0), xf.basis * Vector3(0, 0, 1), Vector2(0, 0), Vector2(1, 0), Vector2(0.5, 1))
		kit.tri("tissu_" + colors[i % colors.size()], xf * Vector3(-0.1, 0, 0), xf * Vector3(0.1, 0, 0), xf * Vector3(0, -0.22, 0), xf.basis * Vector3(0, 0, -1), Vector2(0, 0), Vector2(1, 0), Vector2(0.5, 1))


## Un ballon de baudruche (une sphère et sa ficelle).
func ballon(x: float, y: float, z: float, c: String) -> void:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.16
	sm.height = 0.38
	sm.radial_segments = 16
	sm.rings = 8
	mi.mesh = sm
	var m := StandardMaterial3D.new()
	m.albedo_color = (mat("tissu_" + c) as StandardMaterial3D).albedo_color.lightened(0.15)
	m.roughness = 0.25
	m.metallic_specular = 0.8
	mi.material_override = m
	root.add_child(mi)
	mi.global_position = P(x, y, z)
	kit.box(L(x, y - 0.6, z), Vector3(0.006, 0.84, 0.006), "papier", 1.0)


## Une pile de livres, de papiers, ou d'objets posés au sol.
func pile(x: float, z: float, key: String = "livres", n: int = 5) -> void:
	var y: float = 0.0
	for i in range(n):
		var t: float = rng.randf_range(0.04, 0.08)
		var dx: float = rng.randf_range(-0.03, 0.03)
		var rot: float = rng.randf_range(-20, 20)
		var bw: float = rng.randf_range(0.22, 0.3)
		var bd: float = rng.randf_range(0.16, 0.22)
		var m: String = key if key != "livres" else "tissu_" + ["rouge", "bleu", "vert", "brun", "creme"][rng.randi() % 5]
		var cx: Transform3D = L(x + dx, y + t * 0.5, z, rot)
		# V247 : chaque livre de la pile se prend (ceux du dessus retombent)
		prise("livre" if key == "livres" else "liasse", L(x + dx, y, z, rot), maxf(bw, bd) * 0.5, t, func() -> void: kit.box(cx, Vector3(bw, t, bd), m, 0.4))
		y += t


## Un établi d'inventeur (plateau, étau, outils, une machine bizarre dessus).
func etabli(x: float, z: float, yaw: float, w: float = 2.0) -> void:
	var xf: Transform3D = L(x, 0, z, yaw)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.88, 0)), Vector3(w, 0.08, 0.8), "bois", 1.0)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			kit.box(xf * Transform3D(Basis(), Vector3(sx * (w * 0.5 - 0.08), 0.42, sz * 0.32)), Vector3(0.09, 0.84, 0.09), "bois_sombre", 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.25, 0)), Vector3(w - 0.2, 0.04, 0.7), "bois_sombre", 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(w * 0.4, 0.98, 0.3)), Vector3(0.18, 0.12, 0.12), "fer", 1.0)
	for i in range(4):
		kit.box(xf * Transform3D(Basis(Vector3.UP, rng.randf_range(-0.5, 0.5)), Vector3(-w * 0.35 + i * 0.18, 0.93, 0.2)), Vector3(0.04, 0.02, 0.25), ["fer", "cuivre", "bois_clair", "metal"][i], 1.0)
	kit.col_box(xf * Transform3D(Basis(), Vector3(0, 0.45, 0)), Vector3(w, 0.9, 0.8))
	reserve(x, z, w + 0.2, 1.0)


## Une machine farfelue (chaudière, engrenages, tuyaux, voyants) ; renvoie son bouton.
func machine(x: float, z: float, yaw: float) -> Vector3:
	var xf: Transform3D = L(x, 0, z, yaw)
	kit.cyl(xf * Transform3D(Basis(), Vector3(0, 0, 0)), 0.45, 0.45, 1.3, "cuivre", 16)
	kit.cyl(xf * Transform3D(Basis(), Vector3(0, 1.3, 0)), 0.45, 0.15, 0.4, "cuivre", 16)
	kit.cyl(xf * Transform3D(Basis(), Vector3(0, 1.7, 0)), 0.06, 0.06, 0.6, "fer", 8)
	for k in range(3):
		var g: Transform3D = xf * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-0.3 + k * 0.3, 0.6 + k * 0.25, 0.46))
		kit.cyl(g, 0.12 + k * 0.03, 0.12 + k * 0.03, 0.03, "or" if k == 1 else "fer", 12)
	kit.box(xf * Transform3D(Basis(), Vector3(0.55, 0.9, 0.0)), Vector3(0.4, 0.6, 0.4), "metal", 1.0)
	kit.cyl(Transform3D(xf.basis * Basis(Vector3.RIGHT, PI * 0.5), xf * Vector3(0.55, 0.95, 0.2)), 0.06, 0.06, 0.04, "pomme", 10)
	for k2 in range(3):
		kit.cyl(Transform3D(xf.basis * Basis(Vector3.RIGHT, PI * 0.5), xf * Vector3(0.45 + k2 * 0.1, 1.12, 0.2)), 0.02, 0.02, 0.02, "lumiere", 6)
	kit.col_box(xf * Transform3D(Basis(), Vector3(0.1, 0.8, 0)), Vector3(1.4, 1.6, 1.0))
	reserve(x, z, 1.6, 1.2)
	return xf * Vector3(0.55, 0.0, 0.8)


## Un piano droit.
func piano(x: float, z: float, yaw: float) -> void:
	var xf: Transform3D = L(x, 0, z, yaw)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.62, -0.1)), Vector3(1.5, 1.24, 0.5), "bois_sombre", 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.74, 0.22)), Vector3(1.4, 0.06, 0.24), "ceramique", 1.0)
	for i in range(14):
		kit.box(xf * Transform3D(Basis(), Vector3(-0.6 + i * 0.093, 0.79, 0.2)), Vector3(0.03, 0.03, 0.12), "noir", 1.0)
	kit.col_box(xf * Transform3D(Basis(), Vector3(0, 0.62, -0.05)), Vector3(1.5, 1.24, 0.6))
	reserve(x, z, 1.7, 1.0)


## Une baignoire sabot (les baignoires, c'est drôle dans un salon).
func baignoire(x: float, z: float, yaw: float) -> void:
	var xf: Transform3D = L(x, 0, z, yaw)
	# une vraie cuve : le fond, quatre bords, l'eau (on peut s'y asseoir)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.1, 0)), Vector3(0.8, 0.12, 1.6), "ceramique", 1.0)
	for sx in [-1.0, 1.0]:
		kit.box(xf * Transform3D(Basis(), Vector3(sx * 0.36, 0.33, 0)), Vector3(0.08, 0.5, 1.6), "ceramique", 1.0)
	for sz in [-1.0, 1.0]:
		kit.box(xf * Transform3D(Basis(), Vector3(0, 0.33, sz * 0.76)), Vector3(0.8, 0.5, 0.08), "ceramique", 1.0)
	kit.box(xf * Transform3D(Basis(), Vector3(0, 0.42, 0)), Vector3(0.64, 0.01, 1.44), "verre", 1.0, 4)
	# de la mousse
	for k in range(9):
		kit.cyl(xf * Transform3D(Basis(), Vector3(rng.randf_range(-0.25, 0.25), 0.41, rng.randf_range(-0.6, 0.6))), rng.randf_range(0.06, 0.12), 0.0, 0.08, "drap", 8)
	for sx2 in [-1.0, 1.0]:
		for sz2 in [-1.0, 1.0]:
			kit.cyl(xf * Transform3D(Basis(), Vector3(sx2 * 0.32, 0, sz2 * 0.7)), 0.05, 0.04, 0.08, "or", 8)
	# le canard en bois
	kit.cyl(xf * Transform3D(Basis(), Vector3(0.12, 0.42, 0.45)), 0.05, 0.04, 0.06, "fromage", 8)
	kit.cyl(xf * Transform3D(Basis(), Vector3(0.12, 0.48, 0.49)), 0.03, 0.025, 0.04, "fromage", 8)
	for sx3 in [-1.0, 1.0]:
		kit.col_box(xf * Transform3D(Basis(), Vector3(sx3 * 0.36, 0.3, 0)), Vector3(0.08, 0.6, 1.6))
	reserve(x, z, 1.0, 1.8)


## Un chat (petit, simple : corps, tête, oreilles, queue), assis ou couché.
func chat(x: float, z: float, yaw: float, c: Color, couche: bool = false, y: float = 0.0) -> Node3D:
	var n := Node3D.new()
	n.name = "Chat"
	root.add_child(n)
	n.global_transform = L(x, y, z, yaw)
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.95
	var add := func(mesh: Mesh, pos: Vector3, scl: Vector3, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = m
		mi.position = pos
		mi.scale = scl
		mi.rotation = rot
		n.add_child(mi)
		return mi
	var sph := SphereMesh.new()
	sph.radius = 0.5
	sph.height = 1.0
	sph.radial_segments = 12
	sph.rings = 6
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.5
	cone.height = 1.0
	cone.radial_segments = 4
	var tube := CylinderMesh.new()
	tube.top_radius = 0.5
	tube.bottom_radius = 0.5
	tube.height = 1.0
	tube.radial_segments = 6
	if couche:
		add.call(sph, Vector3(0, 0.1, 0), Vector3(0.28, 0.18, 0.4))
		add.call(sph, Vector3(0, 0.15, 0.2), Vector3(0.17, 0.15, 0.16))
		add.call(cone, Vector3(-0.05, 0.25, 0.2), Vector3(0.06, 0.08, 0.05))
		add.call(cone, Vector3(0.05, 0.25, 0.2), Vector3(0.06, 0.08, 0.05))
		add.call(tube, Vector3(0.12, 0.06, -0.12), Vector3(0.05, 0.3, 0.05), Vector3(PI * 0.5, 0, 0.6))
	else:
		add.call(sph, Vector3(0, 0.16, 0), Vector3(0.22, 0.3, 0.26))
		add.call(sph, Vector3(0, 0.36, 0.08), Vector3(0.17, 0.15, 0.16))
		add.call(cone, Vector3(-0.05, 0.46, 0.08), Vector3(0.06, 0.08, 0.05))
		add.call(cone, Vector3(0.05, 0.46, 0.08), Vector3(0.06, 0.08, 0.05))
		add.call(tube, Vector3(0.0, 0.05, -0.18), Vector3(0.05, 0.3, 0.05), Vector3(PI * 0.42, 0, 0))
	var eye := StandardMaterial3D.new()
	eye.albedo_color = Color(0.9, 0.8, 0.2)
	eye.emission_enabled = true
	eye.emission = Color(0.5, 0.45, 0.1)
	for sx in [-1.0, 1.0]:
		var e := MeshInstance3D.new()
		var es := SphereMesh.new()
		es.radius = 0.018
		es.height = 0.036
		e.mesh = es
		e.material_override = eye
		e.position = Vector3(sx * 0.045, (0.17 if couche else 0.38), (0.33 if couche else 0.22))
		if not couche or rng.randf() < 0.3:
			n.add_child(e)
	return n


## Construit dans un nœud à part (qu'on peut ensuite déplacer : une bibliothèque qui glisse, un
## tapis qu'on soulève, des meubles au plafond…). fn : les appels de meubles, en repère de pièce.
func movable(fn: Callable) -> Node3D:
	var n := Node3D.new()
	n.name = "Mobile"
	root.add_child(n)
	var saved = kit
	kit = Kit.new()
	kit.setup(n, null)
	kit.mats = saved.mats
	_dans_mobile += 1
	fn.call()
	_dans_mobile -= 1
	kit.commit()
	kit = saved
	return n


## V247 : un petit objet qu'on peut prendre, poser, lancer (prises_v247) : ce que « fn » construit part dans
## un nœud à lui, posé en « base » (le milieu de son pied, son axe vers le haut). r : son rayon ; h : sa
## hauteur. Le reste de la pièce reste regroupé par matériau.
func prise(sorte: String, base: Transform3D, r: float, h: float, fn: Callable) -> Node3D:
	# V248 : dans un meuble mobile (movable : la pile de livres et la plante qui flottent dans la maison sans
	# pesanteur, la plante qui pousse quand on chante, les blocs qui bougent des grands lieux), l'objet reste
	# un morceau du meuble, comme avant la V247 : il bouge avec lui, et on ne le prend pas. (En V247, il
	# partait dans son propre nœud : le meuble bougeait, lui restait par terre.)
	if _dans_mobile > 0:
		fn.call()
		return null
	var n := Node3D.new()
	n.name = "Prise_%s_%d" % [sorte, prises.size()]
	root.add_child(n)
	n.global_transform = base
	var dedans := Node3D.new()
	dedans.name = "Dedans"
	n.add_child(dedans)
	dedans.transform = base.affine_inverse()
	var kit0 = kit
	var root0: Node3D = root
	kit = Kit.new()
	kit.root = dedans
	kit.mats = kit0.mats
	root = dedans
	fn.call()
	kit.commit()
	kit = kit0
	root = root0
	prises.append({"sorte": sorte, "noeud": n, "r": r, "h": h})
	return n


## V247 : la sorte d'un petit objet d'étagère d'après sa matière
static func sorte_de(key: String) -> String:
	if key in ["verre", "confiture", "fu_sirop"]:
		return "bocal"
	if key in ["cuivre", "or", "argent", "fer", "metal"]:
		return "bibelot"
	if key == "papier":
		return "rouleau"
	return "pot"


## Toute la géométrie regroupée part dans la scène (un maillage par matériau).
func commit() -> void:
	kit.commit()
	for c in root.get_children():
		if c is MeshInstance3D:
			(c as MeshInstance3D).visibility_range_end = 0.0
	if sondes:
		_sonde()


## V158 : une sonde de reflets pour la pièce : le carrelage, la faïence, le cuivre, les vitres
## reflètent la pièce et non plus le ciel ; dedans, la lumière d'ambiance est celle de la pièce
## (douce le jour, plus chaude et plus basse le soir).
func _sonde() -> void:
	var s := ReflectionProbe.new()
	s.name = "Sonde_v158"
	s.size = Vector3(W + 0.4, H + 0.6, D + 0.4)
	s.box_projection = true
	s.interior = true
	s.update_mode = ReflectionProbe.UPDATE_ONCE
	s.max_distance = maxf(W, D) * 1.5
	s.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	s.ambient_color = Color(0.66, 0.63, 0.58) if day else Color(0.55, 0.45, 0.36)
	s.ambient_color_energy = 0.6 if day else 0.4
	if style == "sombreval":
		# V169 : une lumière grise et froide (la brume, les volets fermés)
		s.ambient_color = Color(0.44, 0.48, 0.48) if day else Color(0.3, 0.32, 0.38)
		s.ambient_color_energy = 0.38 if day else 0.22
	root.add_child(s)
	# (V250 : une boutique de Néopolis, bâtie sur place, peut être tournée : la sonde tourne avec elle)
	s.global_transform = Transform3D(xf0.basis, P(0, H * 0.5, 0))


## Les flammes vacillent (appelé par maisons_v81 à chaque image).
func tick(t: float) -> void:
	for f in flames:
		var l: OmniLight3D = f[0]
		if is_instance_valid(l):
			l.light_energy = float(f[1]) * (0.85 + 0.12 * sin(t * 9.0 + l.get_instance_id() % 7) + 0.08 * sin(t * 23.0))
