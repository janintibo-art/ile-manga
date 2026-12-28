extends Node3D
## V28 : inventaire (24 cases + arme en main), objets à ramasser dans l'île, sauvegarde.
## Pensé pour grandir : chaque objet est décrit dans ITEMS (catégorie, pile max, effets) ;
## il suffit d'ajouter une ligne pour un nouvel objet (artisanat, quêtes, marchands…).
## PC : I ou Tab ouvre la fenêtre, clic sur une case pour voir l'objet, puis Utiliser /
## Équiper / Jeter. VR : bouton Y, stick droit pour choisir, gâchette pour utiliser.

signal changed
signal equipped_changed(item_id: String)
signal notify(text: String)

const SLOT_COUNT: int = 90               # V151 : les cases du sac (on n'en ouvre qu'une partie : capacite())
const SAC_BASE: int = 32                 # V151 : la taille du sac au niveau 1…
const SAC_PAR_NIVEAU: int = 2            # … et ce qu'il gagne à chaque niveau (90 cases au niveau 30)
const PICK_RADIUS: float = 1.7
const Langue = preload("res://scripts/langue_v104.gd")

## kind : nourriture, materiau, tresor, arme. heal en demi-cœurs, damage en points.
const ITEMS := {
	"pomme": {"name": "Pomme", "art": "une pomme", "kind": "nourriture", "max": 20, "heal": 2,
		"desc": "Une pomme bien rouge tombée d'un arbre. Rend un cœur."},
	"champignon": {"name": "Champignon des bois", "art": "un champignon", "kind": "nourriture", "max": 20, "heal": 1,
		"desc": "Il pousse à l'ombre des grands arbres. Rend un demi-cœur."},
	"baies": {"name": "Baies sauvages", "art": "des baies", "kind": "nourriture", "max": 30, "heal": 1,
		"desc": "Petites baies sucrées des buissons. Rend un demi-cœur."},
	"baton": {"name": "Bâton", "art": "un bâton", "kind": "materiau", "max": 30,
		"desc": "Une branche solide. Servira à fabriquer des outils."},
	"caillou": {"name": "Caillou", "art": "un caillou", "kind": "materiau", "max": 30,
		"desc": "Un caillou lisse. Servira à fabriquer des outils."},
	"coquillage": {"name": "Coquillage nacré", "art": "un coquillage nacré", "kind": "tresor", "max": 50,
		"desc": "Il brille au soleil. Un marchand en voudra peut-être."},
	"piece": {"name": "Pièce de cuivre", "art": "une pièce", "kind": "tresor", "max": 999,
		"desc": "La monnaie de l'île."},
	"epee_bois": {"name": "Épée en bois", "art": "une épée en bois", "kind": "arme", "max": 1, "damage": 3,
		"desc": "Une épée d'entraînement taillée à la forge. Dégâts : 3."},
	# V32 : pêche
	"canne_peche": {"name": "Canne à pêche", "art": "une canne à pêche", "kind": "canne", "max": 1,
		"desc": "La vieille canne de Barnabé. Équipe-la, approche-toi de l'eau et maintiens le clic pour lancer."},
	"sardine": {"name": "Sardine", "art": "une sardine", "kind": "nourriture", "max": 30, "heal": 1,
		"desc": "Petit poisson argenté des côtes. Rend un demi-cœur."},
	"maquereau": {"name": "Maquereau", "art": "un maquereau", "kind": "nourriture", "max": 20, "heal": 2,
		"desc": "Rayé de bleu, vif et nerveux. Rend un cœur."},
	"dorade": {"name": "Dorade", "art": "une dorade", "kind": "nourriture", "max": 20, "heal": 3,
		"desc": "Le bandeau doré entre les yeux ne trompe pas. Rend un cœur et demi."},
	"bar": {"name": "Bar", "art": "un bar", "kind": "nourriture", "max": 20, "heal": 3,
		"desc": "Un poisson noble qui se défend bien. Rend un cœur et demi."},
	"poisson_perroquet": {"name": "Poisson-perroquet", "art": "un poisson-perroquet", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Couleurs de Gaston, en poisson. On ne le trouve que dans la baie de la jungle. Rend deux cœurs."},
	"merou": {"name": "Mérou", "art": "un mérou", "kind": "nourriture", "max": 10, "heal": 6,
		"desc": "Un colosse des eaux profondes, au bout des pontons. Rend trois cœurs."},
	"poisson_lune": {"name": "Poisson-lune doré", "art": "un poisson-lune doré", "kind": "tresor", "max": 5,
		"desc": "Légendaire. Barnabé dit qu'il n'en existe qu'un. Il se trompait."},
	"vieille_botte": {"name": "Vieille botte", "art": "une vieille botte", "kind": "materiau", "max": 10,
		"desc": "Gorgée d'eau, avec une algue en prime. Quelqu'un, quelque part, a froid au pied."},
	# V33 : chez Octave Taillefer (cabane dans l'arbre, côté est de la jungle)
	"pelle": {"name": "Pelle", "art": "une pelle", "kind": "outil", "equip": true, "max": 1, "damage": 2,
		"desc": "Fer forgé par Octave. En main, clic (gâchette en VR) pour creuser le sable ou la terre : coquillages, pièces… et parfois un trésor."},
	"hache": {"name": "Hache", "art": "une hache", "kind": "arme", "max": 1, "damage": 5,
		"desc": "Lourde et bien équilibrée. Elle abat les jeunes arbres (une entaille claire sur le tronc) et les cocotiers : bûches, noix de coco, miel… Dégâts : 5."},
	"epee": {"name": "Épée d'acier", "art": "une épée d'acier", "kind": "arme", "max": 1, "damage": 6,
		"desc": "Le chef-d'œuvre d'Octave : acier trempé, garde en laiton. Dégâts : 6, et le troisième coup d'un enchaînement frappe moitié plus fort. Prête pour les combats à venir."},
	# V34 : le bois (hache) et les petits trésors (pelle)
	"buche": {"name": "Bûche", "art": "une bûche", "kind": "materiau", "max": 30,
		"desc": "Du bon bois, coupé à la hache. Octave en rachète pour sa forge."},
	"noix_coco": {"name": "Noix de coco", "art": "une noix de coco", "kind": "nourriture", "max": 20, "heal": 2,
		"desc": "Tombée d'un cocotier abattu. Son lait rend un cœur."},
	"miel": {"name": "Miel sauvage", "art": "du miel", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Un rayon de miel trouvé dans un arbre creux. Rend deux cœurs."},
	"perle": {"name": "Perle", "art": "une perle", "kind": "tresor", "max": 50,
		"desc": "Une perle bien ronde, sortie d'un trésor enfoui. Octave la rachète 10 pièces."},
	"bague": {"name": "Bague d'argent", "art": "une bague", "kind": "tresor", "max": 20,
		"desc": "Une bague de marin, avec une pierre bleue. Octave la rachète 18 pièces."},
	"rubis": {"name": "Rubis", "art": "un rubis", "kind": "tresor", "max": 20,
		"desc": "Une pierre rouge qui brille comme une braise. Octave la rachète 30 pièces."},
	"piece_or": {"name": "Pièce d'or", "art": "une pièce d'or", "kind": "tresor", "max": 99,
		"desc": "Une vieille pièce d'or frappée d'une couronne. Octave en donne 12 pièces de cuivre."},
	# V35 : le Temple englouti
	"fragment_amulette": {"name": "Fragment d'amulette", "art": "un fragment d'amulette", "kind": "quete", "max": 3,
		"desc": "Un morceau d'amulette en jade, gravé d'un symbole ancien. Il en faut trois pour ouvrir la Porte du Serpent, au fond du Temple englouti."},
	# V38
	"amulette_serpent": {"name": "Amulette du Serpent", "art": "l'Amulette du Serpent", "kind": "quete", "max": 1,
		"desc": "Les trois fragments de jade, soudés autour d'un œil vert. Sous terre, elle éclaire les ténèbres autour de toi. Elle vibre près du sceau des Abysses."},
	# V41 : la quête de Lyra et l'île des elfes
	"fiole_vide": {"name": "Fiole de cristal", "art": "une fiole de cristal", "kind": "quete", "max": 1,
		"desc": "Une fiole elfique, fine comme une bulle. Lyra te l'a confiée pour y puiser l'eau de la source, au bassin de la grande chute (nord-est de l'île du village)."},
	"eau_source": {"name": "Eau de la source", "art": "l'eau de la source", "kind": "quete", "max": 1,
		"desc": "L'eau du bassin de la grande chute, dans la fiole de cristal. Elle scintille un peu, comme si elle gardait des étoiles."},
	"fleur_lune": {"name": "Fleur de lune", "art": "une fleur de lune", "kind": "quete", "max": 3,
		"desc": "Une fleur blanche aux pétales lumineux, cueillie au sommet d'un piton de la jungle. Elle ne se fane pas."},
	"graine_or": {"name": "Graine d'or", "art": "une graine d'or", "kind": "quete", "max": 1,
		"desc": "Une graine dorée, lourde et tiède. Barnabé l'avait trouvée sur une plage il y a vingt ans. Elle vient de l'Arbre-Mère des elfes."},
	"boussole_elfique": {"name": "Boussole elfique", "art": "la boussole elfique", "kind": "outil", "max": 1,
		"desc": "Le cadeau de Lyra : son aiguille de cristal pointe vers l'Arbre-Mère, à l'est. Avec elle, le bateau traverse la brume du Bois-Doré."},
	# V42 : le marché du Bois-Doré
	"potion_seve": {"name": "Potion de sève", "art": "une potion de sève", "kind": "nourriture", "max": 10, "heal": 6,
		"desc": "La potion d'Aëlwen, l'herboriste du Bois-Doré : de la sève dorée et des herbes de lune. Rend trois cœurs."},
	"tisane_lune": {"name": "Tisane de lune", "art": "une tisane de lune", "kind": "nourriture", "max": 10, "heal": 3,
		"desc": "Une tisane parfumée aux fleurs de nuit, encore tiède. Rend un cœur et demi."},
	"pain_miel": {"name": "Pain de miel", "art": "un pain de miel", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Le pain doré de Sylwen, la boulangère du Bois-Doré. Il sent le miel et le soleil. Rend deux cœurs."},
	# V43 : le Royaume des Racines
	"lanterne_fee": {"name": "Lanterne de fée", "art": "la lanterne de fée", "kind": "quete", "max": 1,
		"desc": "Une petite lanterne d'argent et de verre, confiée par Faelar. Les esprits-lucioles du Bois-Doré peuvent s'y abriter. Ramène-les à la porte de l'Arbre-Mère."},
	"poussiere_fee": {"name": "Poussière de fée", "art": "de la poussière de fée", "kind": "quete", "max": 10,
		"desc": "Une bourse de poussière qui scintille de toutes les couleurs, trouvée dans le coffre du Jardin des Fées. Lumi dit qu'il en faudra beaucoup pour passer les ronces."},
	# V44 : le Village des Fées
	"goutte_rosee": {"name": "Goutte de rosée de lune", "art": "une goutte de rosée de lune", "kind": "quete", "max": 10,
		"desc": "Une goutte de rosée qui ne s'évapore jamais et brille comme une petite lune. La fée Brindille en cherche cinq."},
	"baguette_fee": {"name": "Baguette de Pimprenelle", "art": "la baguette de Pimprenelle", "kind": "quete", "max": 1,
		"desc": "Une baguette de fée en bois de sureau, terminée par une étoile de cristal. Pimprenelle l'a perdue dans la Grotte des Champignons Sauteurs."},
	"eclat_cristal": {"name": "Éclat de cristal", "art": "un éclat de cristal", "kind": "tresor", "max": 30,
		"desc": "Un éclat rose et tiède, laissé par une araignée de cristal. Le lutin Grommelot en collectionne ; Mélisse en rachète."},
	"nectar_fee": {"name": "Nectar de fée", "art": "un nectar de fée", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Le nectar doré de Mélisse, cueilli au cœur des fleurs géantes. Rend quatre cœurs."},
	# V46 : la carte de l'île des nains
	"carte_naine": {"name": "Carte des Récifs de Feu", "art": "la carte des Récifs de Feu", "kind": "quete", "max": 1,
		"desc": "Un vieux parchemin offert par Églantine, la Reine des Ronces délivrée. Il montre la passe à travers les récifs et les cendres, à l'ouest, jusqu'à l'île volcanique des nains."},
	# V47 : l'île des nains
	"minerai_fer": {"name": "Minerai de fer", "art": "du minerai de fer", "kind": "materiau", "max": 30,
		"desc": "Une pierre lourde veinée de rouille, ramassée sur les pentes du volcan. Borin le forgeron en fait de l'acier."},
	"obsidienne": {"name": "Éclat d'obsidienne", "art": "un éclat d'obsidienne", "kind": "materiau", "max": 30,
		"desc": "Du verre de volcan, noir et tranchant, qu'on trouve près du cratère. Nori le runiste y grave ses runes."},
	"champignon_braise": {"name": "Champignon de braise", "art": "un champignon de braise", "kind": "nourriture", "max": 20, "heal": 2,
		"desc": "Un champignon rouge et tiède qui pousse dans la cendre, près des fumerolles. Dagna en met dans son ragoût. Rend un cœur."},
	"plume_corbeau": {"name": "Plume de corbeau", "art": "une plume de corbeau", "kind": "materiau", "max": 30,
		"desc": "Une longue plume noire aux reflets bleus, perdue par un corbeau des cendres. Hilda en fait des flèches… et des chapeaux."},
	"coeur_magma": {"name": "Cœur de magma", "art": "un cœur de magma", "kind": "tresor", "max": 20,
		"desc": "Le noyau encore chaud d'un élémentaire de magma. Grimli le mineur s'en sert pour éclairer ses galeries."},
	"rune_golem": {"name": "Rune de golem", "art": "une rune de golem", "kind": "tresor", "max": 20,
		"desc": "La pierre gravée qui animait un golem des hauteurs. Bramm, le garde de la porte, en demande la preuve de ta valeur."},
	"epee_naine": {"name": "Épée naine", "art": "une épée naine", "kind": "arme", "max": 1, "damage": 9,
		"desc": "Forgée par Borin Barbe-de-Fer dans l'acier du volcan : lame courte et large, garde d'or, un rubis au pommeau. Dégâts : 9, et le troisième coup d'un enchaînement frappe moitié plus fort."},
	"ragout_nain": {"name": "Ragoût de Dagna", "art": "un ragoût de Dagna", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Un bol fumant de ragoût aux champignons de braise. Ça brûle la langue et ça rend quatre cœurs."},
	"fromage_chevre": {"name": "Fromage de chèvre", "art": "un fromage de chèvre", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Le fromage des chèvres des cendres de Hilda. Il sent fort. Rend deux cœurs."},
	"biere_naine": {"name": "Bière de Forgefer", "art": "une bière de Forgefer", "kind": "nourriture", "max": 10, "heal": 3,
		"desc": "Une chope de bière brune et mousseuse brassée sous la montagne. Rend un cœur et demi… et donne chaud aux oreilles."},
	# V40
	"ecaille_naga": {"name": "Écaille de Nâga", "art": "une écaille de Nâga", "kind": "tresor", "max": 5,
		"desc": "Une écaille du Serpent des Abysses, verte et dure comme du jade, large comme une main. La preuve de ta victoire. Octave en donnerait une fortune."},
	# V54 : le ciel
	"selle_aigle": {"name": "Selle naine", "art": "la selle naine", "kind": "quete", "max": 1,
		"desc": "Une selle de cuir et de bronze, forgée à Forgefer pour les chevaucheurs d'aigles d'autrefois. Le roi Thorgal te l'a confiée : Ventaile, la dernière des grands aigles, niche au bord du cratère."},
	"plume_ventaile": {"name": "Plume de Ventaile", "art": "la plume de Ventaile", "kind": "outil", "max": 1,
		"desc": "Une grande plume dorée. Utilise-la (ou G au PC, bouton X en VR) pour appeler Ventaile : elle arrive et se pose près de toi. Puis E (gâchette) pour monter sur son dos."},
	"parachute": {"name": "Parachute", "art": "un parachute", "kind": "outil", "max": 1,
		"desc": "Le sac du Saut des Nuées. Avec lui, saute du bord d'une île flottante : la chute libre, puis la voile s'ouvre toute seule près du sol. Sous la voile, tourne avec le joystick ; en avant tu accélères, en arrière tu freines. Il se replie tout seul : il sert à chaque saut."},
	"cristal_levant": {"name": "Cristal du Levant", "art": "le Cristal du Levant", "kind": "quete", "max": 1,
		"desc": "Un cristal doré, tiède comme le soleil du matin, gagné en sonnant le beffroi de la Citadelle. Il s'emboîte dans le Sceau des Vents."},
	"cristal_couchant": {"name": "Cristal du Couchant", "art": "le Cristal du Couchant", "kind": "quete", "max": 1,
		"desc": "Un cristal bleu, froid comme le soir, gardé par les armures de la salle d'armes. Il s'emboîte dans le Sceau des Vents."},
	"couronne_nuees": {"name": "Couronne des Nuées", "art": "la Couronne des Nuées", "kind": "tresor", "max": 1,
		"desc": "La couronne des Rois-Ciel : or blanc, saphirs et perles de nuage. La preuve que tu as vaincu Sire Orage. Elle vaut une fortune… mais qui oserait la vendre ?"},
	"epee_nuees": {"name": "Épée des Nuées", "art": "l'Épée des Nuées", "kind": "arme", "max": 1, "damage": 12,
		"desc": "L'épée des Rois-Ciel, trouvée dans le trésor de la Tour des Tempêtes. Sa lame crépite de petits éclairs bleus. Dégâts : 12, et le troisième coup d'un enchaînement frappe moitié plus fort."},
	# V55 : la mer et l'Atlantide
	"masque_plongee": {"name": "Masque de plongée", "art": "le masque de plongée", "kind": "outil", "max": 1,
		"desc": "Le masque des Rois-Ciel, trouvé dans le trésor de Sire Orage : verres de cristal cerclés de laiton. Tant que tu l'as dans ton sac, tu respires sous l'eau. Les Rois-Ciel s'en servaient pour rendre visite… à une cité engloutie ?"},
	"palmes_atlante": {"name": "Palmes atlantes", "art": "les palmes atlantes", "kind": "outil", "max": 1,
		"desc": "Taillées par Coralin dans du corail et des dents de requin, nervurées de nacre. Tant que tu les as dans ton sac, tu nages une fois et demie plus vite."},
	"perle_lumiere": {"name": "Perle de Lumière", "art": "une Perle de Lumière", "kind": "quete", "max": 3,
		"desc": "Une perle grosse comme une prune, qui luit d'une lumière bleue. Le Grand Cristal de l'Atlantide s'en nourrit. La reine Néréa en attend trois."},
	"trident_marees": {"name": "Trident des Marées", "art": "le Trident des Marées", "kind": "arme", "max": 1, "damage": 14,
		"desc": "Le trident des rois de l'Atlantide, offert par la reine Néréa. Or, nacre et une pierre de mer qui luit. Dégâts : 14, et le troisième coup d'un enchaînement frappe moitié plus fort. Sous l'eau, il frappe loin."},
	"dent_requin": {"name": "Dent de requin", "art": "une dent de requin", "kind": "tresor", "max": 10,
		"desc": "Une dent triangulaire, coupante comme un rasoir, perdue par un requin du Jardin de corail. Coralin, l'artisan de l'Atlantide, en fait des palmes."},
	"galette_algue": {"name": "Galette d'algues", "art": "une galette d'algues", "kind": "nourriture", "max": 20, "heal": 4,
		"desc": "La spécialité de Marée : des algues du dôme, séchées sous le cristal et pressées. Ça a un goût de mer. Beaucoup. Rend deux cœurs."},
	"boussole": {"name": "Boussole de Barnabé", "art": "une boussole", "kind": "outil", "max": 1,
		"desc": "La vieille boussole de marine de Barnabé. Elle montre ce que tu cherches vraiment. En général, le nord."},
	# V56 : Port-Azur
	"croissant": {"name": "Croissant", "art": "un croissant", "kind": "nourriture", "max": 20, "heal": 3,
		"desc": "Un croissant doré du Pain Doré, encore tiède, qui laisse des miettes partout. Rend un cœur et demi."},
	"baguette": {"name": "Baguette", "art": "une baguette", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Une baguette croustillante de Margaux. On en mange la moitié avant d'arriver à la maison. Rend deux cœurs."},
	"glace": {"name": "Glace de Bruno", "art": "une glace", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Vanille, fraise et coco : la spéciale Bruno. Elle fond plus vite qu'on ne la mange. Rend un cœur."},
	"punch_coco": {"name": "Punch coco", "art": "un punch coco", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Lait de coco, jus de mangue et une ombrelle en papier. La recette de Toni (ou de Kiki, selon à qui on demande). Rend deux cœurs."},
	"bouillabaisse": {"name": "Bouillabaisse de Paulo", "art": "une bouillabaisse", "kind": "nourriture", "max": 5, "heal": 20,
		"desc": "Dix poissons, du safran et le secret de la nonna de Paulo. Rend tous les cœurs."},
	# V282 : la grande histoire (le prologue : l'étiquette tombée du robot collecteur ; modèle : histoire/objets_histoire_v282.gd)
	"etiquette_lueurs": {"name": "Étiquette de livraison", "art": "une étiquette de livraison", "kind": "quete", "max": 1,
		"desc": "Une étiquette de carton tombée du robot voleur de lumières. Imprimé dessus : « LUEURS & CIE — Service des Lueurs. Collecte n° 4812. Livraison : Entrepôt 9. Fragile : contient de la lumière. »"},
	# V283 : le chapitre 1 (la garde du phare de Port-Azur)
	"registre_lueurs": {"name": "Registre des collectes", "art": "le registre des collectes", "kind": "quete", "max": 1,
		"desc": "Le registre du grand robot de « Lueurs & Cie », tombé sur la galerie du phare. Des colonnes, des numéros, des tampons « MERCI ». Collecte n° 4812 : flammes de bambou, cinq. Livrées : Entrepôt 9. À la dernière page : « Objectifs prioritaires : les lumières anciennes. »"},
	"carte_postale": {"name": "Carte postale", "art": "une carte postale", "kind": "quete", "max": 10,
		"desc": "Une carte postale de Port-Azur : le phare, la baie, et au dos, l'écriture ronde de Nadine."},
	"partition": {"name": "Page de partition", "art": "une page de partition", "kind": "quete", "max": 3,
		"desc": "Une page de « La Valse d'Azur », la chanson de Django. Les notes sont un peu délavées par les embruns."},
	"cerf_volant": {"name": "Cerf-volant", "art": "un cerf-volant", "kind": "quete", "max": 1,
		"desc": "Rouge, jaune, bleu et vert, avec une longue queue à nœuds. Celui du petit Théo."},
	"alliance": {"name": "Alliance d'Hugo", "art": "une alliance", "kind": "quete", "max": 1,
		"desc": "Un anneau d'or fin avec un petit diamant, gravé à l'intérieur : « H & L, pour toujours »."},
	"cochonnet": {"name": "Cochonnet", "art": "un cochonnet", "kind": "quete", "max": 1,
		"desc": "La petite boule de buis de Raymond et Marcel. Sans elle, pas de pétanque sur la place."},
	"rouage": {"name": "Rouage de bronze", "art": "un rouage", "kind": "quete", "max": 1,
		"desc": "Un rouage neuf forgé par Hector pour l'horloge de la mairie. Il brille comme une pièce d'or."},
	"lentille_phare": {"name": "Éclat de lentille", "art": "un éclat de lentille", "kind": "quete", "max": 1,
		"desc": "Un anneau de verre taillé de la grande lentille du phare. Il concentre la lumière comme une loupe géante."},
	"etoile_mer": {"name": "Étoile de mer", "art": "une étoile de mer", "kind": "tresor", "max": 10,
		"desc": "Une étoile de mer orange du fond de la baie de Port-Azur. Elle chatouille un peu."},
	"cle_ville": {"name": "Clé de Port-Azur", "art": "la clé de la ville", "kind": "tresor", "max": 1,
		"desc": "La clé d'or de la ville, remise par le maire au citoyen d'honneur. Elle n'ouvre aucune porte, mais tous les cœurs."},
	"appareil_photo": {"name": "Appareil photo", "art": "un appareil photo", "kind": "quete", "max": 1,
		"desc": "Le vieil appareil photo de Gérard Dupuis. Trois cents photos de couchers de soleil à l'intérieur."},
	"corail_rouge": {"name": "Corail rouge", "art": "un corail rouge", "kind": "materiau", "max": 5,
		"desc": "Une branche de corail rouge du fond de la baie. Broyé, il donne un pigment éclatant."},
	"panier_pain": {"name": "Panier de pain", "art": "un panier de pain", "kind": "quete", "max": 1,
		"desc": "Le panier de livraison de Margaux, rempli de baguettes et de croissants. Interdit de se servir."},
	"lettre_azur": {"name": "Lettre de Port-Azur", "art": "une lettre", "kind": "tresor", "max": 10,
		"desc": "Une enveloppe cachetée de cire rouge, achetée à la poste. Parfaite pour une déclaration."},
	"sabre_corsaire": {"name": "Sabre corsaire", "art": "un sabre corsaire", "kind": "arme", "max": 1, "damage": 10,
		"desc": "Forgé par Hector à l'Enclume Bleue : lame courbe en acier bleui, garde en coquille de laiton. Dégâts : 10, et le troisième coup d'un enchaînement frappe moitié plus fort."},
	# V58 : le royaume des fées
	"champignon_magique": {"name": "Champignon des fées", "art": "un champignon des fées", "kind": "outil", "max": 3,
		"desc": "Un champignon au chapeau violet, constellé de points qui brillent comme des étoiles. Lulu dit qu'il emmène au royaume des fées, au-dessus des nuages. « Croquer » pour faire le voyage ; là-haut, le cercle de champignons te ramènera sur la plage."},
	"graine_yggdrasil": {"name": "Graine d'Yggdrasil", "art": "la graine d'Yggdrasil", "kind": "quete", "max": 1,
		"desc": "Une graine dorée, grosse comme un œuf, veinée de lumière : la première graine de l'Arbre-Monde depuis cent ans. L'esprit de l'arbre te l'a confiée pour les fées. Elle est tiède, et on dirait qu'elle respire."},
	# V59 : Carène, le port dans l'épave
	"galette_sarrasin": {"name": "Galette de sarrasin", "art": "une galette de sarrasin", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "La galette complète de Mère Gwenola : sarrasin, beurre salé, un œuf au milieu, cuite sur le billig de La Dernière Bordée. Rend deux cœurs."},
	"grog_bordee": {"name": "Grog de la Bordée", "art": "un grog", "kind": "nourriture", "max": 5, "heal": 3,
		"desc": "Rhum ambré, eau chaude, miel et citron, servi fumant dans une chope d'étain. Corentin jure qu'il guérit tout. Rend un cœur et demi."},
	"cidre_carene": {"name": "Cidre de Carène", "art": "une bouteille de cidre", "kind": "nourriture", "max": 5, "heal": 2,
		"desc": "Un cidre brut des pommiers de la côte ouest, qui pétille comme la mer un jour de vent. Rend un cœur."},
	# V60 : Tazira, le port des sables
	"carte_tresor": {"name": "Carte au trésor", "art": "une carte au trésor", "kind": "quete", "max": 1,
		"desc": "Un vieux parchemin taché de rhum : une côte, des pointillés, une croix rouge. Le capitaine Salazar Croc-de-Sel y tient plus qu'à sa jambe de bois."},
	"rhum_murene": {"name": "Rhum de la Murène", "art": "une bouteille de rhum", "kind": "nourriture", "max": 5, "heal": 2,
		"desc": "Le rhum noir de La Murène Ivre. Les pirates disent qu'il réchauffe le cœur ; Anouk dirait autre chose. Rend un cœur."},
	"sardines_grillees": {"name": "Sardines grillées", "art": "des sardines grillées", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Six sardines de l'aube grillées sur la braise, au cumin et au citron, sur le quai de Tazira. Rend deux cœurs."},
	"the_menthe": {"name": "Thé à la menthe", "art": "un thé à la menthe", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Versé de haut, mousseux, très sucré, à la menthe fraîche du jardin du Fondouk. Rend un cœur."},
	"dattes": {"name": "Dattes", "art": "une poignée de dattes", "kind": "nourriture", "max": 20, "heal": 2,
		"desc": "Des dattes de l'oasis, apportées par la caravane de Mbarek : brunes, luisantes, sucrées comme du miel. Rend un cœur."},
	# V61 : Cliquetis, la cité des ingénieurs fous
	"engrenage_or": {"name": "Engrenage d'or", "art": "un engrenage d'or", "kind": "quete", "max": 1,
		"desc": "Un engrenage de quatorze dents, en or massif, gravé « F. Cogne ». Il manque au moteur perpétuel de la Foire."},
	"cafe_vapeur": {"name": "Café à vapeur", "art": "un café à vapeur", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Le café du Café de la Bielle, passé sous pression dans une chaudière de cuivre. Il réveille un mort, et rend un cœur."},
	"biscuit_engrenage": {"name": "Biscuit-engrenage", "art": "un biscuit-engrenage", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Un sablé en forme d'engrenage, au beurre et à la cannelle. Les dents croquent. Rend deux cœurs."},
	"parapluie_helice": {"name": "Parapluie à hélice", "art": "un parapluie à hélice", "kind": "curiosite", "max": 1,
		"desc": "Un parapluie rouge surmonté d'une hélice. Quand on ouvre le parapluie, l'hélice tourne. Ça ne sert à rien, mais c'est très joli.",
		"effet": "Vous ouvrez le parapluie. L'hélice se met à tourner, vos cheveux s'envolent… et vous, non."},
	"chapeau_ventilateur": {"name": "Chapeau-ventilateur", "art": "un chapeau-ventilateur", "kind": "curiosite", "max": 1,
		"desc": "Un haut-de-forme équipé d'un petit ventilateur à manivelle. Pour avoir les idées fraîches.",
		"effet": "Vous tournez la manivelle. Une brise délicieuse vous rafraîchit le crâne. Vous avez une idée ! … Non, elle est partie."},
	"montre_envers": {"name": "Montre qui tourne à l'envers", "art": "une montre qui tourne à l'envers", "kind": "curiosite", "max": 1,
		"desc": "Une montre de gousset dont les aiguilles tournent dans l'autre sens. Elle est parfaitement juste, mais à l'envers.",
		"effet": "Vous regardez l'heure. Il est… dans un moment. Ou tout à l'heure. Vous rangez la montre."},
	"boite_a_rien": {"name": "Boîte à rien", "art": "une boîte à rien", "kind": "curiosite", "max": 1,
		"desc": "Une jolie boîte de bois marquée « RIEN ». Elle contient exactement ce qui est écrit dessus.",
		"effet": "Vous ouvrez la boîte. Il n'y a rien dedans. Le fabricant a tenu parole."},
	"canard_mecanique": {"name": "Canard mécanique", "art": "un canard mécanique", "kind": "curiosite", "max": 1,
		"desc": "Un canard de laiton à remontoir. Il nage, il cancane, il ne pond pas.",
		"effet": "Vous remontez le canard. Il fait « coin-coin-clic » et se dandine dans votre main."},
	"tasse_tourneuse": {"name": "Tasse tourneuse", "art": "une tasse tourneuse", "kind": "curiosite", "max": 1,
		"desc": "Une tasse de porcelaine qui remue son thé toute seule, grâce à un petit moteur caché dans l'anse.",
		"effet": "La petite cuillère se met à tourner. Puis plus vite. Puis la tasse tourne aussi. Vous la posez, prudemment."},
	"lunettes_kaleido": {"name": "Lunettes kaléidoscope", "art": "des lunettes kaléidoscope", "kind": "curiosite", "max": 1,
		"desc": "Des lunettes dont les verres sont des kaléidoscopes. Le monde entier devient une rosace.",
		"effet": "Vous chaussez les lunettes. Tout devient des étoiles de couleurs. Vous vous cognez dans un arbre. Vous les enlevez."},
	"chaussettes_vapeur": {"name": "Chaussettes à vapeur", "art": "des chaussettes à vapeur", "kind": "curiosite", "max": 1,
		"desc": "Des chaussettes chauffées par une mini-chaudière à la cheville. Idéales pour les hautes terres.",
		"effet": "Pfffft ! Un petit nuage sort de vos chevilles. Vos orteils vous remercient."},
	"sifflet_muet": {"name": "Sifflet muet", "art": "un sifflet muet", "kind": "curiosite", "max": 1,
		"desc": "Un sifflet qui ne fait aucun bruit. L'inventeur assure qu'il est parfait pour appeler les poissons.",
		"effet": "Vous soufflez de toutes vos forces. Silence absolu. Quelque part, un poisson lève la tête."},
	"boussole_sud": {"name": "Boussole du sud", "art": "une boussole du sud", "kind": "curiosite", "max": 1,
		"desc": "Une boussole qui indique le sud. Des deux côtés. Pour ne jamais se perdre en allant au sud.",
		"effet": "L'aiguille tremble, hésite, puis indique le sud. Les deux bouts de l'aiguille. Vous voilà rassuré."},
	"tajine_poisson": {"name": "Tajine de poisson", "art": "un tajine de poisson", "kind": "nourriture", "max": 5, "heal": 8,
		"desc": "Le tajine de Lalla Zohra : dorade, olives, citron confit et safran, cuit trois heures sur la braise. Rend quatre cœurs."},
	# V62 : Ramure, le village des oreilles
	"champignon_lune": {"name": "Champignon de lune", "art": "un champignon de lune", "kind": "quete", "max": 5,
		"desc": "Un petit champignon des mares de Ramure, au chapeau bleu pâle, qui luit doucement la nuit. Mère-Lune en garnit les lanternes des ponts."},
	"caillou_chantant": {"name": "Caillou-qui-chante", "art": "un caillou-qui-chante", "kind": "quete", "max": 1,
		"desc": "Un galet percé de petits trous. Quand le vent passe dedans, il siffle une note claire. Le début du Grand Troc de Bedaine."},
	"gland_dore": {"name": "Gland d'or", "art": "un gland d'or", "kind": "quete", "max": 1,
		"desc": "Un gland doré, tout brillant, trouvé à la cime du Chêne-Mère. Les chouettes de Ramure en raffolent."},
	"plume_lune": {"name": "Plume de lune", "art": "une plume de lune", "kind": "quete", "max": 3,
		"desc": "Une plume de chouette argentée, tombée une nuit de pleine lune. À Ramure, toutes les nuits sont de pleine lune."},
	"fiole_brume": {"name": "Fiole de brume", "art": "une fiole de brume", "kind": "quete", "max": 1,
		"desc": "De la brume du matin, cueillie sur la grande mare et mise en bouteille par Pivoine. Elle tourne doucement derrière le verre."},
	"clochette_argent": {"name": "Clochette d'argent", "art": "une clochette d'argent", "kind": "quete", "max": 1,
		"desc": "Une petite clochette forgée par Ursule et trempée dans la brume. Elle sonne plus clair que toutes les cloches de l'île."},
	"oreilles_renard": {"name": "Oreilles de renard", "art": "des oreilles de renard", "kind": "curiosite", "sorte": "Curiosité de Ramure", "max": 1,
		"desc": "Un serre-tête avec deux oreilles de renard en feutre roux, au bout noir. Cadeau de Mère-Lune : à Ramure, on vous prend pour un des leurs.",
		"effet": "Vous mettez les oreilles de renard. Vous avez l'impression d'entendre un peu mieux. Quelque part, un lapin rit."},
	"coupe_course": {"name": "Coupe de la Grande Course", "art": "la coupe de la Grande Course", "kind": "curiosite", "sorte": "Curiosité de Ramure", "max": 1,
		"desc": "Une coupe sculptée dans le bois du Chêne-Mère, gravée d'un lapin qui court. Bondi l'a gardée trois ans. Maintenant, elle est à vous.",
		"effet": "Vous levez la coupe bien haut. On croit entendre, au loin, toute la Clairière des Jeux applaudir."},
	"grelot_tanuki": {"name": "Grelot de tanuki", "art": "un grelot de tanuki", "kind": "curiosite", "sorte": "Curiosité de Ramure", "max": 1,
		"desc": "Un grelot de cuivre au bout d'un cordon rouge, que les tanukis accrochent à leur ceinture. Signe d'un vrai maître du troc.",
		"effet": "Vous secouez le grelot : ding-ding ! Vous avez soudain très envie d'échanger quelque chose contre autre chose."},
	"pain_carotte": {"name": "Pain de carotte", "art": "un pain de carotte", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Le pain de Trèfle, la boulangère de Ramure : moelleux, doré, aux carottes du potager des lapins. Rend deux cœurs."},
	"gateau_lune": {"name": "Gâteau de lune", "art": "un gâteau de lune", "kind": "nourriture", "max": 10, "heal": 6,
		"desc": "Un gâteau rond à la châtaigne et au miel, une lune dessinée dessus. À Ramure, on le mange tous les soirs de fête. Rend trois cœurs."},
	"tisane_brume": {"name": "Tisane de brume", "art": "une tisane de brume", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "La tisane de Pivoine, à la sauge et à la reine-des-prés. On dit qu'elle fait dormir comme un loir. Rend un cœur."},
	"brochette_poisson": {"name": "Brochette de poisson", "art": "une brochette de poisson", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Des perches des mares grillées sur une baguette de bambou par Caramel, la poissonnière. Croustillantes. Rend deux cœurs."},
	# V63 : la grande enquête des Quatre Sceaux
	"journal_bord": {"name": "Journal de bord du Léviathan", "art": "le journal de bord du Léviathan", "kind": "quete", "sorte": "Objet de quête : les Quatre Sceaux", "max": 1,
		"desc": "Le journal du dernier capitaine du Léviathan, relié d'un cuir qui sent encore le sel. Des pages entières sont blanches… De l'encre de lune, disait Ba Sidi : elle ne se lit qu'au clair d'une lune que l'on porte avec soi."},
	"sceau_sables": {"name": "Sceau des Sables", "art": "le Sceau des Sables", "kind": "quete", "sorte": "L'un des quatre sceaux", "max": 1,
		"desc": "Un disque d'or rouge, chaud comme une pierre au soleil, gravé d'un soleil levant au-dessus d'une dune. Le sceau du désert. Il a éveillé en toi la Flamme."},
	"sceau_airain": {"name": "Sceau d'Airain", "art": "le Sceau d'Airain", "kind": "quete", "sorte": "L'un des quatre sceaux", "max": 1,
		"desc": "Un disque de bronze aux bords dentés, qui tourne tout seul quand on le pose à plat. Le sceau des hautes terres. Il a éveillé en toi le Rouage."},
	"sceau_brumes": {"name": "Sceau des Brumes", "art": "le Sceau des Brumes", "kind": "quete", "sorte": "L'un des quatre sceaux", "max": 1,
		"desc": "Un disque d'argent pâle où dort un croissant de lune ; une brume légère s'en échappe toujours. Le sceau de Ramure. Il a éveillé en toi la Lueur de lune."},
	"lame_coeur": {"name": "Lame du Cœur", "art": "la Lame du Cœur", "kind": "arme", "max": 1, "damage": 9,
		"desc": "Une épée taillée dans un éclat du cristal du Cœur-de-Pierre, offerte par le Gardien apaisé. Elle est tiède, et bat doucement, comme un cœur. Dégâts : 9."},
	"sceau_embruns": {"name": "Sceau des Embruns", "art": "le Sceau des Embruns", "kind": "quete", "sorte": "L'un des quatre sceaux", "max": 1,
		"desc": "Un disque de nacre bleu-vert, frais comme une vague, gravé d'une rose des vents. Le sceau de Carène. Il a éveillé en toi la Bourrasque."},
	# V66 : les coffres fermés à clé
	"petite_cle": {"name": "Petite clé", "art": "une petite clé", "kind": "curiosite", "sorte": "Clé de coffre", "max": 20,
		"desc": "Une petite clé de fer à l'anneau en trèfle. Elle ouvre un coffre fermé à clé (une seule fois : elle reste dans la serrure).",
		"effet": "Une petite clé : approche-toi d'un coffre fermé à clé et ouvre-le, elle fera le reste."},
	# V67 : Arcanelle, l'île des sorciers
	"grimoire": {"name": "Grimoire d'apprenti", "art": "un grimoire", "kind": "curiosite", "sorte": "Curiosité d'Arcanelle", "max": 1,
		"desc": "Un gros livre de cuir violet, une étoile d'or sur la couverture. Ses pages étaient blanches : chaque sort appris d'un maître d'Arcanelle s'y est écrit tout seul, à l'encre violette.",
		"effet": "Tu ouvres le grimoire. L'encre violette frémit, et les sorts que tu connais brillent un instant sur la page."},
	"eclat_lune": {"name": "Éclat de lune", "art": "un éclat de lune", "kind": "quete", "sorte": "Objet de quête : Arcanelle", "max": 3,
		"desc": "Un morceau de lumière tombé du ciel une nuit claire, pâle et tiède. Aurélien Lumen en a besoin pour enseigner le sort de lumière."},
	"flocon_givre": {"name": "Flocon de givre éternel", "art": "un flocon de givre éternel", "kind": "quete", "sorte": "Objet de quête : Arcanelle", "max": 3,
		"desc": "Un flocon tombé sur les falaises du nord d'Arcanelle. Il ne fond pas, même au creux de la main. Borée Givrelin en fait la clé du sort de gel."},
	"plume_vent": {"name": "Plume du vent", "art": "une plume du vent", "kind": "quete", "sorte": "Objet de quête : Arcanelle", "max": 3,
		"desc": "Une longue plume blanche aux reflets bleus, perdue par le vent quand il tourne trop vite. Elle ne pèse presque rien. Zéphyrine Plume en a besoin pour enseigner la lévitation."},
	"livre_envole": {"name": "Livre envolé", "art": "un livre envolé", "kind": "quete", "sorte": "Objet de quête : Arcanelle", "max": 4,
		"desc": "Un des livres de la bibliothèque d'Arcanelle, envolé pendant la grande tempête. Ses pages battent encore un peu, comme des ailes. Théophraste les attend."},
	"potion_mana": {"name": "Potion de magie", "art": "une potion de magie", "kind": "nourriture", "max": 10, "heal": 0,
		"desc": "La fierté de Gustave Fiole, à L'Alambic : de la rosée de lune, trois gouttes de miel et une pensée gentille. Elle rend six points de magie."},
	"elixir_etoile": {"name": "Élixir d'étoile", "art": "un élixir d'étoile", "kind": "nourriture", "max": 5, "heal": 4,
		"desc": "Un élixir doré qui pétille comme un ciel d'été. Il rend toute la magie, et deux cœurs. Gustave ne dit pas ce qu'il y met."},
	"baton_sorcier": {"name": "Bâton d'Arcanelle", "art": "le bâton d'Arcanelle", "kind": "arme", "max": 1, "damage": 6,
		"desc": "Le bâton des sorciers d'Arcanelle, remis au Cercle des Pierres-Lunes : du bois du Bois Tors et un cristal violet. En main, chaque sort coûte un point de magie de moins. Dégâts : 6."},
	"hydromel": {"name": "Hydromel", "art": "une chope d'hydromel", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "L'hydromel de Berthe, au Chaudron Fumant : du miel des ruches de Mère Sauge, doux et doré. Rend un cœur."},
	"tarte_potiron": {"name": "Tarte au potiron", "art": "une part de tarte au potiron", "kind": "nourriture", "max": 10, "heal": 6,
		"desc": "La tarte de Berthe Chaudron, qui « ensorcelle tout le monde ». Fondante, épicée, encore tiède. Rend trois cœurs."},
	"chouette_plume": {"name": "Plume de chouette", "art": "une plume de chouette", "kind": "curiosite", "sorte": "Curiosité d'Arcanelle", "max": 1,
		"desc": "Une plume brune et douce, laissée sur le toit de Mère Sauge par la chouette du Bois Tors que tu as soignée.",
		"effet": "Tu fais tourner la plume entre tes doigts. Quelque part dans le Bois Tors, une chouette hulule."},
	# V68 : l'Île de la Balafre, ses pirates et ses trésors
	"dent_croco": {"name": "Dent de crocodile", "art": "une dent de crocodile", "kind": "materiau", "max": 30,
		"desc": "Une dent jaune et pointue, dure comme l'acier, prise à un crocodile du Marais des Noyés. Brutus en sertit ses poings de fer ; Isaac Cinq-Doigts les rachète six pièces."},
	# V90 : l'Île Pixelithique
	"dent_grosse_dent": {"name": "Dent de Grosse-Dent", "art": "la dent de Grosse-Dent", "kind": "tresor", "max": 1,
		"desc": "Une dent de tyrannosaure longue comme un bras… en petits carrés, comme tout ce qui vient de l'Île Pixelithique. Grosse-Dent l'a perdue en tombant endormi. Le Clan dit qu'elle porte bonheur (à condition de ne pas la rendre)."},
	# V92 : l'Île de Larsen
	"bouquet_tournesols": {"name": "Bouquet de tournesols", "art": "un bouquet de tournesols", "kind": "quete", "sorte": "Objet de quête : Île de Larsen", "max": 1,
		"desc": "Trois grands tournesols du jardin de Mamie Tournesol, noués d'un ruban jaune. Ils tournent la tête vers toi, comme vers le soleil."},
	"parapluie_rainville": {"name": "Parapluie aux tournesols", "art": "le parapluie aux tournesols", "kind": "quete", "sorte": "Objet de quête : Île de Larsen", "max": 1,
		"desc": "Un parapluie noir, comme tous ceux de Rainville… mais dessous, quand on l'ouvre, il y a des tournesols peints. Mère Averse l'a fait il y a cinquante ans, pour sa meilleure amie."},
	# V93 : le Festival du Larsen
	"cordes_scene": {"name": "Rouleau de cordes de Galet", "art": "le rouleau de cordes de Galet", "kind": "quete", "sorte": "Objet de quête : Île de Larsen", "max": 1,
		"desc": "Cinq cents mètres de corde de chanvre, enroulés serré. Chaque bout est fermé par un drôle de nœud : le nœud d'amitié, dit Galet. Plus on tire, plus ça tient."},
	"toile_scene": {"name": "Toile de la Grande Scène", "art": "la toile de la Grande Scène", "kind": "quete", "sorte": "Objet de quête : Île de Larsen", "max": 1,
		"desc": "La grande toile que Lune a mis trois ans à tisser, roulée comme un tapis. Dedans, on devine un soleil, un nuage et un arc-en-ciel. Elle est lourde comme un âne qui dort."},
	"corde_chanvre": {"name": "Corde de chanvre", "art": "une corde de chanvre", "kind": "curiosite", "sorte": "Curiosité de Larsen", "max": 5,
		"desc": "Une corde solide, tordue à la main à la Corderie de Galet, avec le chanvre des champs de l'île. Elle sent la paille et le soleil.",
		"effet": "Tu fais un nœud de marin, comme Galet. Puis tu le défais. Puis tu le refais. C'est étrangement apaisant."},
	# V94 : Néopolis
	"soda_neon": {"name": "Synthé-Soda", "art": "un Synthé-Soda", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Une canette glacée sortie d'un distributeur de Néopolis. « Pétillant aux fruits de la Lune » : personne ne sait quel goût ont les fruits de la Lune, mais c'est bon. Elle brille un peu dans le noir. Rend un cœur."},
	# V95 : la quête « La voix de Zéro »
	"puce_vocale": {"name": "Puce vocale Série Z", "art": "la puce vocale Série Z", "kind": "quete", "sorte": "Objet de quête : Néopolis", "max": 1,
		"desc": "Une vieille puce vocale, grosse comme un timbre, avec des pattes dorées et une étiquette jaunie : « SÉRIE Z — VOIX N° 0 ». On n'en fabrique plus depuis trente ans. Cargo l'avait gardée, au cas où."},
	"nouilles_neo": {"name": "Bol de néo-ramen", "art": "un bol de néo-ramen", "kind": "nourriture", "max": 10, "heal": 5,
		"desc": "Le bol fumant du robot des nouilles du Marché de Nuit : des nouilles, un bouillon doré, un œuf, des légumes, et un smiley dessiné à la sauce. Rend deux cœurs et demi."},
	# V252 : ce qu'on achète dans le quartier de la Glacière (Pogo-les-Glaces, sur Ysmara)
	# V261 : à la Halle de la Gelée (Haute-Gelée, la capitale des Blobs)
	"gelee_royale": {"name": "Pot de gelée royale", "art": "un pot de gelée royale", "kind": "nourriture", "max": 10, "heal": 8,
		"desc": "Un pot de verre fermé d'un couvercle d'or, plein d'une gelée couleur de miel qui tremble au moindre geste. La recette de Chantilly : fleur de lune, miel des bords, une goutte de rosée. Rend quatre cœurs."},
	"bonbon_nuage": {"name": "Bonbon de nuage", "art": "un bonbon de nuage", "kind": "nourriture", "max": 20, "heal": 2,
		"desc": "Une boule rose et moelleuse sur un bâton, de chez Pistache. Elle fond sur la langue en faisant « pouf ». Rend un cœur."},
	"bulle_souvenir": {"name": "Bulle-souvenir", "art": "une bulle-souvenir", "kind": "curiosite", "sorte": "Souvenir de Haute-Gelée", "max": 3,
		"desc": "Une bulle de verre de sucre sur un socle d'or, soufflée à l'Atelier des Bulles. Dedans, Haute-Gelée en tout petit, peinte à la main par Tapioca : l'île, le palais, une cascade.",
		"effet": "Tu secoues la bulle. Des paillettes de gelée tourbillonnent autour de la petite île, puis retombent doucement sur le palais. Quelque part, très haut, on t'a peut-être vu faire."},
	# V262 : au musée de la dynastie et à l'Académie royale (Haute-Gelée)
	"catalogue_dynastie": {"name": "Catalogue du musée", "art": "un catalogue du musée de la dynastie", "kind": "curiosite", "sorte": "Souvenir de Haute-Gelée", "max": 3,
		"desc": "Un petit livre relié de bleu roi, le titre en lettres d'or : les quatorze rois de Haute-Gelée, leurs portraits, leurs plaques, et des notes de la main de Maître Calisson dans les marges.",
		"effet": "Tu feuillettes le catalogue. En marge de chaque portrait, Maître Calisson a recopié, tout petit, le même œil. Sous le dernier, il a écrit : « Je ne l'ai pas inventé. Il était déjà là. »"},
	"carte_ciel": {"name": "Carte du ciel d'Ysmara", "art": "une carte du ciel d'Ysmara", "kind": "curiosite", "sorte": "Souvenir de Haute-Gelée", "max": 3,
		"desc": "Une carte roulée, nouée d'un ruban bleu, dessinée à l'observatoire de l'Académie royale : quatre mille douze étoiles, les deux soleils, et un petit point bleu entouré d'un cercle d'encre.",
		"effet": "Tu déroules la carte du ciel. Près du petit point bleu, Dragée a écrit : « Le monde du visiteur d'en bas. Il a l'air sympathique. »"},
	# V263 : la cour et les jeux de Haute-Gelée
	"medaille_goutte": {"name": "Ordre de la Goutte", "art": "la médaille de l'Ordre de la Goutte", "kind": "curiosite", "sorte": "Souvenir de Haute-Gelée", "max": 1,
		"desc": "Une goutte d'or sur un ruban bleu roi, de la main même de Sa Majesté Gloup XIV, à ta première audience. On ne la donne qu'aux amis de la couronne. Il y en a très peu. Il y en a une.",
		"effet": "Tu accroches la médaille à ton revers. La petite goutte d'or brille. Quelque part dans la salle du trône, un roi fait un petit gloup content."},
	"coupe_rebonds": {"name": "Coupe des rebonds", "art": "la coupe des rebonds", "kind": "curiosite", "sorte": "Souvenir de Haute-Gelée", "max": 1,
		"desc": "Une petite coupe d'or sur un socle bleu, une boule de gelée rose dedans : le prix de ta première course de rebonds au Jardin des Jeux, des mains de Berlingot, le maître des jeux.",
		"effet": "Tu lèves la coupe au-dessus de ta tête. La boule de gelée rebondit une fois, deux fois, et retombe dans la coupe. Elle aussi, elle a gagné."},
	# V264 : le pot des Anciens et la page arrachée (Haute-Gelée)
	"pot_sans_etiquette": {"name": "Pot sans étiquette", "art": "le pot sans étiquette", "kind": "quete", "max": 1,
		"desc": "Un pot de gelée de la Halle, fermé d'un ruban, sans étiquette. Chantilly te l'a confié pour son client des premiers du mois, celui qui paie en perles qui ont un petit œil. Il attend quelque part sous le palais."},
	"page_arrachee": {"name": "La page arrachée", "art": "la page arrachée", "kind": "quete", "max": 1,
		"desc": "Une page jaunie, pliée en quatre : le chapitre arraché du livre de la Flotte des Nuages. « Dernière traversée, sous Gloup XII. » L'Aïeul Agaragar l'a gardée trois cents ans. Elle est pour le roi, à l'heure des audiences."},
	"beignet_degel": {"name": "Beignet du Dégel", "art": "un beignet du Dégel", "kind": "nourriture", "max": 10, "heal": 3,
		"desc": "Un beignet tout rond, doré, roulé dans le sucre, du Four du Dégel de Fondue. À manger vite : au bout d'une minute dehors, c'est un beignet glacé. Rend un cœur et demi."},
	"gel_crete": {"name": "Gel à crête", "art": "un pot de gel à crête", "kind": "curiosite", "sorte": "Curiosité de Pogo", "max": 3,
		"desc": "Un petit pot de gel du Salon des Crêtes, qui sent la banquise et la menthe. Une noisette, un coup de peigne, et la crête tient droite par tous les vents.",
		"effet": "Tu te passes un peu de gel sur la crête. Elle se dresse, raide et brillante. Quelque part, Givrette serait fière."},
	"disque_glace": {"name": "Disque de glace gravé", "art": "un disque de glace gravé", "kind": "curiosite", "sorte": "Curiosité de Pogo", "max": 3,
		"desc": "Un disque de glace claire, gravé d'un sillon en spirale : une chanson des Engelures, « Qui boude gèle ». On le fait tourner sur un caillou chaud, et la chanson sort pendant qu'il fond.",
		"effet": "Tu fais tourner le disque sur ta paume. Une petite musique monte de la glace : trois accords et un refrain qu'on a envie de crier. Le disque tiédit ; tu le ranges avant qu'il ne fonde."},
	# V253 : ce qu'on trouve dans la Glacière (sous Pogo-les-Glaces)
	# V254 : la Glacière, deuxième étage
	"braise_degel": {"name": "Pot de braise du Dégel", "art": "un pot de braise du Dégel", "kind": "quete", "max": 3,
		"desc": "Un petit pot de fer fermé, tout chaud, qui sent le pain grillé : une braise du Four du Dégel couve dedans. Fondue dit qu'elle tient des heures. Grêlon dit qu'elle fait fondre n'importe quoi."},
	"couronne_grelot": {"name": "Couronne de Gros-Grelot", "art": "la couronne de Gros-Grelot", "kind": "curiosite", "sorte": "Curiosité de Pogo", "max": 1,
		"desc": "Neuf cuillères tordues, soudées en rond par le gel, et un anneau d'argent. La couronne du chef des Grelottins, qu'il t'a donnée en boudant. Elle tinte quand on marche.",
		"effet": "Tu poses la couronne de cuillères sur ta tête. Elle tinte. Quelque part sous Pogo, un Grelottin glousse."},
	"bonnet_glagla": {"name": "Bonnet de Glagla", "art": "le bonnet de Glagla", "kind": "quete", "max": 1,
		"desc": "Un bonnet de laine rayé bleu et blanc, un pompon, et un G brodé à l'intérieur. Le troisième bonnet de Glagla, celui de dessous, volé par les Grelottins. Il le cherche partout."},
	# V250 : ce qu'on achète dans les boutiques de Néopolis
	"onigiri": {"name": "Onigiri", "art": "un onigiri", "kind": "nourriture", "max": 10, "heal": 3,
		"desc": "Un triangle de riz enveloppé d'une feuille d'algue qui craque, avec du saumon au milieu. Il s'ouvre en trois coups : un, deux, trois. Rend un cœur et demi."},
	"bento": {"name": "Bento", "art": "un bento", "kind": "nourriture", "max": 5, "heal": 6,
		"desc": "Une boîte à compartiments : du riz, du poulet, des légumes, un œuf roulé, une prune salée. Encore meilleur réchauffé. Rend trois cœurs."},
	"pain_melon": {"name": "Pain au melon", "art": "un pain au melon", "kind": "nourriture", "max": 10, "heal": 3,
		"desc": "Une brioche ronde sous une croûte sablée quadrillée, comme une écorce de melon. Il n'y a pas de melon dedans. Rend un cœur et demi."},
	"the_vert": {"name": "Thé vert", "art": "un thé vert", "kind": "nourriture", "max": 10, "heal": 1,
		"desc": "Une bouteille de thé vert, léger, un peu amer. Ça réveille doucement. Rend un demi-cœur."},
	"cafe_latte": {"name": "Café latte", "art": "un café latte", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Un café au lait dans un gobelet à emporter, un chat dessiné sur le couvercle. Ça réveille tout à fait. Rend un cœur."},
	"gateau_matcha": {"name": "Gâteau au thé vert", "art": "une part de gâteau au thé vert", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Une part de gâteau moelleux, verte comme une forêt, saupoudrée de sucre glace. Rend deux cœurs."},
	"the_perles": {"name": "Thé aux perles", "art": "un thé aux perles", "kind": "nourriture", "max": 10, "heal": 3,
		"desc": "Un grand gobelet de thé au lait sucré, des perles de tapioca au fond, une grosse paille. Rend un cœur et demi."},
	"jus_mangue": {"name": "Jus de mangue", "art": "un jus de mangue", "kind": "nourriture", "max": 10, "heal": 3,
		"desc": "Un jus de mangue pressé minute, une feuille de menthe sur le dessus. Le soleil en bouteille. Rend un cœur et demi."},
	"gyoza": {"name": "Gyozas", "art": "une barquette de gyozas", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Six raviolis grillés dessous, cuits à la vapeur dessus, et un petit sachet de sauce. Rend deux cœurs."},
	"plateau_sushi": {"name": "Plateau de sushis", "art": "un plateau de sushis", "kind": "nourriture", "max": 5, "heal": 6,
		"desc": "Un plateau à emporter : saumon, thon, concombre, omelette sucrée, gingembre rose. Rend trois cœurs."},
	"sirop_toux": {"name": "Sirop au miel", "art": "un sirop au miel", "kind": "nourriture", "max": 10, "heal": 3,
		"desc": "Un petit flacon de sirop au miel et au citron, de la pharmacie. Doux, sucré, et ça calme la gorge. Rend un cœur et demi."},
	"pastilles_miel": {"name": "Pastilles au miel", "art": "des pastilles au miel", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Une petite boîte de pastilles dorées au miel, de la pharmacie. Rend un cœur."},
	"manga_neo": {"name": "Manga « Les Mondes de Travers »", "art": "un manga", "kind": "curiosite", "sorte": "Curiosité de Néopolis", "max": 5,
		"desc": "Le tome 1 du manga le plus lu de Néopolis : un voyageur qui va d'île en île. Sur la couverture, il te ressemble un peu.",
		"effet": "Tu lis quelques pages. Le voyageur du manga arrive dans une ville de néons et entre dans une boutique… Tu refermes le livre, un peu troublé."},
	"bouquet_neo": {"name": "Bouquet de fleurs", "art": "un bouquet de fleurs", "kind": "curiosite", "sorte": "Curiosité de Néopolis", "max": 3,
		"desc": "Des pivoines, des tournesols et des marguerites, noués d'un ruban, dans du papier kraft.",
		"effet": "Tu respires le bouquet. Ça sent le jardin après la pluie. Tu as envie de l'offrir à quelqu'un."},
	"robot_poche": {"name": "Robot de poche", "art": "un robot de poche", "kind": "curiosite", "sorte": "Curiosité de Néopolis", "max": 3,
		"desc": "Un petit robot grand comme la main, avec des yeux qui clignotent. Il dit « bip » quand il est content, et « bip » quand il ne l'est pas.",
		"effet": "Tu poses le robot dans ta main. Il fait trois petits pas, te regarde, et dit « bip ». Il a l'air content."},
	"bague_jade": {"name": "Bague de jade", "art": "une bague de jade", "kind": "curiosite", "sorte": "Curiosité de Néopolis", "max": 3,
		"desc": "Un anneau d'argent serti d'une pierre de jade, verte comme une feuille au printemps. À Néopolis, le jade porte bonheur.",
		"effet": "Tu fais tourner la bague à ton doigt. La pierre attrape la lumière. Tu te sens chanceux."},
	"foulard_neo": {"name": "Foulard de soie", "art": "un foulard de soie", "kind": "curiosite", "sorte": "Curiosité de Néopolis", "max": 3,
		"desc": "Un foulard de soie imprimé de carpes et de néons, doux comme l'eau.",
		"effet": "Tu noues le foulard autour de ton cou. Très chic. Puis tu le ranges, pour les grandes occasions."},
	# V97 : l'Île Al Dente
	"sauce_volcan": {"name": "Pot de sauce du volcan", "art": "un pot de sauce du volcan", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Un petit pot de sauce tomate, puisé à la louche géante dans la Marmite du Mont Bolognaise : de la tomate, de l'ail, du basilic, une pointe de sucre. Encore tiède. Rend deux cœurs."},
	"tomate_coeur": {"name": "Tomate cœur-de-bœuf", "art": "une tomate cœur-de-bœuf", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Une grosse tomate de la Tomateraie de l'Île Al Dente, lourde, côtelée, chaude de soleil. Rend un cœur."},
	"spaghettis_secs": {"name": "Botte de spaghettis", "art": "une botte de spaghettis", "kind": "curiosite", "sorte": "Curiosité d'Al Dente", "max": 5,
		"desc": "Une botte de spaghettis séchés au Séchoir de l'Île Al Dente, faits avec le blé dur de ses champs. Liés d'un ruban vert, blanc et rouge.",
		"effet": "Tu tiens la botte bien droite, comme une baguette de chef d'orchestre. (Recommandation n° 3 : tu ne la casses pas en deux.)"},
	# V101 : l'Île Crayonnée : le Pinceau de l'île et les neuf pots de couleur de la Palette de pierre
	"pinceau": {"name": "Pinceau de l'île", "art": "le Pinceau de l'île", "kind": "outil", "equip": true, "max": 1, "damage": 1,
		"desc": "Le pinceau des doyens du Village des Arbres-Maisons, confié par Grand-Mère Aquarelle. Il ne peint qu'avec les couleurs de la Palette de pierre : trempe-le dans la Palette (20 coups), puis, en main, E (gâchette en VR) pour poser une tache de couleur devant toi, sur l'Île Crayonnée."},
	"pot_bleu": {"name": "Pot de bleu (n° 1)", "art": "le pot de bleu", "kind": "quete", "sorte": "Objet de quête : l'Île Crayonnée", "max": 1,
		"desc": "Un petit pot de peinture en fer-blanc, cabossé par la Grande Averse, une étiquette : « 1 ». Dedans, le bleu de l'Île Crayonnée (l'Étang Gommé, le ciel dans l'eau, les ruisseaux). À verser dans le godet n° 1 de la Palette de pierre, au milieu de la Clairière des Géants."},
	"pot_vert": {"name": "Pot de vert (n° 2)", "art": "le pot de vert", "kind": "quete", "sorte": "Objet de quête : l'Île Crayonnée", "max": 1,
		"desc": "Un petit pot de peinture en fer-blanc, cabossé par la Grande Averse, une étiquette : « 2 ». Dedans, le vert de l'Île Crayonnée (les feuilles, l'herbe, la mousse du Bois des Hachures). À verser dans le godet n° 2 de la Palette de pierre, au milieu de la Clairière des Géants."},
	"pot_rouge": {"name": "Pot de rouge (n° 3)", "art": "le pot de rouge", "kind": "quete", "sorte": "Objet de quête : l'Île Crayonnée", "max": 1,
		"desc": "Un petit pot de peinture en fer-blanc, cabossé par la Grande Averse, une étiquette : « 3 ». Dedans, le rouge de l'Île Crayonnée (les coquelicots des Prés Blancs). À verser dans le godet n° 3 de la Palette de pierre, au milieu de la Clairière des Géants."},
	"pot_jaune": {"name": "Pot de jaune (n° 4)", "art": "le pot de jaune", "kind": "quete", "sorte": "Objet de quête : l'Île Crayonnée", "max": 1,
		"desc": "Un petit pot de peinture en fer-blanc, cabossé par la Grande Averse, une étiquette : « 4 ». Dedans, le jaune de l'Île Crayonnée (le sable de la Grève Blanche). À verser dans le godet n° 4 de la Palette de pierre, au milieu de la Clairière des Géants."},
	"pot_brun": {"name": "Pot de brun (n° 5)", "art": "le pot de brun", "kind": "quete", "sorte": "Objet de quête : l'Île Crayonnée", "max": 1,
		"desc": "Un petit pot de peinture en fer-blanc, cabossé par la Grande Averse, une étiquette : « 5 ». Dedans, le brun de l'Île Crayonnée (le bois du village, la terre de la clairière). À verser dans le godet n° 5 de la Palette de pierre, au milieu de la Clairière des Géants."},
	"pot_violet": {"name": "Pot de violet (n° 6)", "art": "le pot de violet", "kind": "quete", "sorte": "Objet de quête : l'Île Crayonnée", "max": 1,
		"desc": "Un petit pot de peinture en fer-blanc, cabossé par la Grande Averse, une étiquette : « 6 ». Dedans, le violet de l'Île Crayonnée (la bruyère du Mont Fusain). À verser dans le godet n° 6 de la Palette de pierre, au milieu de la Clairière des Géants."},
	"pot_orange": {"name": "Pot d'orange (n° 7)", "art": "le pot d'orange", "kind": "quete", "sorte": "Objet de quête : l'Île Crayonnée", "max": 1,
		"desc": "Un petit pot de peinture en fer-blanc, cabossé par la Grande Averse, une étiquette : « 7 ». Dedans, l'orange de l'Île Crayonnée (la Cascade d'Encre au coucher du soleil). À verser dans le godet n° 7 de la Palette de pierre, au milieu de la Clairière des Géants."},
	"pot_turquoise": {"name": "Pot de turquoise (n° 8)", "art": "le pot de turquoise", "kind": "quete", "sorte": "Objet de quête : l'Île Crayonnée", "max": 1,
		"desc": "Un petit pot de peinture en fer-blanc, cabossé par la Grande Averse, une étiquette : « 8 ». Dedans, le turquoise de l'Île Crayonnée (le Ruisseau Pointillé, jusqu'à la mer). À verser dans le godet n° 8 de la Palette de pierre, au milieu de la Clairière des Géants."},
	"pot_rose": {"name": "Pot de rose (n° 9)", "art": "le pot de rose", "kind": "quete", "sorte": "Objet de quête : l'Île Crayonnée", "max": 1,
		"desc": "Un petit pot de peinture en fer-blanc, cabossé par la Grande Averse, une étiquette : « 9 ». Dedans, le rose de l'Île Crayonnée (les fleurs des prairies du sud-ouest). À verser dans le godet n° 9 de la Palette de pierre, au milieu de la Clairière des Géants."},
	# V98 : les adeptes de l'Île Al Dente et la quête « Le Grand Spaghetti boude »
	"focaccia": {"name": "Focaccia au romarin", "art": "une focaccia au romarin", "kind": "nourriture", "max": 10, "heal": 3,
		"desc": "Une galette de pain moelleuse, dorée au four du Borgo, piquée de romarin et de gros sel, luisante d'huile d'olive. Mamma Lasagna en fait trois fournées par jour. Rend un cœur et demi."},
	"spaghettis_bolo": {"name": "Assiette de spaghettis bolognaise", "art": "une assiette de spaghettis bolognaise", "kind": "nourriture", "max": 6, "heal": 6,
		"desc": "Une grande assiette de spaghettis de Mamma Lasagna, nappés de sauce du volcan, trois boulettes et une neige de parmesan. Bénie (un peu) par les Nouilles. Rend trois cœurs."},
	"pates_benites": {"name": "Nid de tagliatelles fraîches", "art": "le nid de tagliatelles de Mamma Lasagna", "kind": "quete", "sorte": "Objet de quête : l'Île Al Dente", "max": 1,
		"desc": "Un nid de tagliatelles dorées, faites à la main ce matin par Mamma Lasagna, « en chantant ». Pour le Plat de la Grande Réconciliation. Ne pas écraser, ne pas casser, ne pas manger en route."},
	"rape_or": {"name": "Râpe d'Or du Capitaine", "art": "la Râpe d'Or du Capitaine Rigatoni", "kind": "quete", "sorte": "Objet de quête : l'Île Al Dente", "max": 1,
		"desc": "Une râpe à fromage en laiton doré, gravée d'une fourchette et d'une cuillère croisées. Le Capitaine Rigatoni l'avait enterrée sur la plage il y a trente ans, « pour que personne ne la vole ». Elle sent encore un peu le parmesan."},
	"plat_sacre": {"name": "Plat de la Grande Réconciliation", "art": "le Plat de la Grande Réconciliation", "kind": "quete", "sorte": "Objet de quête : l'Île Al Dente", "max": 1,
		"desc": "Un grand plat doré : les tagliatelles de Mamma Lasagna, la sauce sacrée de la Marmite, trois boulettes, et une neige de parmesan râpé à la Râpe d'Or. À poser sur l'autel du Temple-Passoire, pour que le Grand Spaghetti arrête de bouder."},
	"chocolat_chaud": {"name": "Chocolat chaud", "art": "un chocolat chaud", "kind": "nourriture", "max": 10, "heal": 3,
		"desc": "Le chocolat chaud du Café Feedback, avec un nuage de crème. Ça réchauffe les mains, le ventre et le cœur. Rend un cœur et demi."},
	"attrape_reves": {"name": "Attrape-rêves", "art": "un attrape-rêves", "kind": "curiosite", "sorte": "Curiosité de Larsen", "max": 1,
		"desc": "Un cercle de bois tressé d'un filet de chanvre, avec des perles et des plumes. Le filet attrape les mauvais rêves ; les beaux glissent le long des plumes.",
		"effet": "Tu fais tourner l'attrape-rêves. Les perles tintent doucement. Tu bâilles."},
	"galette_fougere": {"name": "Galette de fougère", "art": "une galette de fougère", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "La recette de Mamie Silex : des crosses de fougère écrasées, grillées sur une pierre plate au bord du feu. Bien croustillante, un peu fumée. Rend deux cœurs (et « des carrés en plus », dit Mamie)."},
	"peinture_clan": {"name": "Ton portrait par Ocre", "art": "ton portrait par Ocre", "kind": "tresor", "max": 1,
		"desc": "Une pierre plate peinte à l'ocre rouge et à la craie : c'est toi, vu par Ocre, la peintre du Clan. Tu es tout carré. Ocre a mis du jaune autour de ta tête, « parce que toi brille »."},
	"croc_geant": {"name": "Croc de Vieille-Dent", "art": "le croc de Vieille-Dent", "kind": "tresor", "max": 1,
		"desc": "Une dent longue comme un avant-bras, jaunie par cent ans de marais : celle de Vieille-Dent, le crocodile géant. Isaac Cinq-Doigts en offre quarante pièces."},
	"des_pipes": {"name": "Dés pipés", "art": "des dés pipés", "kind": "curiosite", "sorte": "Curiosité de la Balafre", "max": 1,
		"desc": "Trois dés d'os qui roulent un peu… mieux que les autres, vendus sous le manteau par Isaac Cinq-Doigts. Aux dés, on peut jouer avec. Mais si le pirate d'en face s'en aperçoit (une fois sur trois), c'est la bagarre.",
		"effet": "Tu fais rouler les dés dans ta main. Six, six, six. Encore. Six, six, cinq. Pas mal. Personne n'a rien vu."},
	"carte_morceau": {"name": "Morceau de carte", "art": "un morceau de carte", "kind": "quete", "sorte": "Objet de quête : la Balafre", "max": 3,
		"desc": "Un tiers de parchemin jauni, déchiré en zigzag, couvert de pointillés, de flèches et de taches de rhum : un morceau de la carte de Barbe-Sanglante."},
	"carte_barbe": {"name": "Carte de Barbe-Sanglante", "art": "la carte de Barbe-Sanglante", "kind": "quete", "sorte": "Objet de quête : la Balafre", "max": 1,
		"desc": "Les trois morceaux recousus au fil de soie par Philémon Lunette : le Pic du Borgne, la Balafre, et au bout du ravin un crâne marqué d'une croix rouge. Dans la marge, d'une écriture tremblée : « Mon second veille. »"},
	"bourse_lestrange": {"name": "Bourse de Jambe-de-Bois", "art": "la bourse de Jambe-de-Bois", "kind": "quete", "sorte": "Objet de quête : la Balafre", "max": 1,
		"desc": "Une bourse de cuir rouge brodée d'une veuve noire, lourde de quarante pièces : la dette de Gontran Lestrange envers Mama Grog."},
	"herbe_fievre": {"name": "Herbe à fièvre", "art": "une touffe d'herbe à fièvre", "kind": "quete", "sorte": "Objet de quête : la Balafre", "max": 3,
		"desc": "Une touffe d'herbe argentée, cueillie au bord de l'eau du Marais des Noyés. Le Doc en fait son remède contre la fièvre des marais."},
	"graines": {"name": "Sachet de graines", "art": "un sachet de graines", "kind": "curiosite", "sorte": "Curiosité de la Balafre", "max": 5,
		"desc": "Des graines de tournesol grillées au sel, dans un petit sachet de toile. Perroquet-Joe jure qu'aucun perroquet n'y résiste.",
		"effet": "Tu secoues le sachet. Quelque part, un perroquet tourne la tête."},
	"poing_fer": {"name": "Poing de fer", "art": "un poing de fer", "kind": "curiosite", "sorte": "Curiosité de la Balafre", "max": 1,
		"desc": "Forgé par Brutus, trois dents de crocodile serties dans le fer. Tant qu'il est dans ton sac, tes coups de poing frappent plus fort dans les bagarres (+1). Aux poings seulement.",
		"effet": "Tu enfiles le poing de fer et tu frappes ta paume. Clang ! Ça va faire mal. À quelqu'un."},
	"ceinture_champion": {"name": "Ceinture du Roi de la Bagarre", "art": "la ceinture du Roi de la Bagarre", "kind": "curiosite", "sorte": "Curiosité de la Balafre", "max": 1,
		"desc": "Une large ceinture de cuir clouté, à la boucle de laiton en forme de poing. Personne ne l'avait portée depuis quarante ans, avant que tu mettes au tapis les trois champions de Port-Coutelas.",
		"effet": "Tu boucles la ceinture et tu bombes le torse. Quelque part, Tom le Violoneux attaque le dernier couplet de sa chanson."},
	"tricorne_or": {"name": "Tricorne de Barbe-Sanglante", "art": "le tricorne de Barbe-Sanglante", "kind": "curiosite", "sorte": "Curiosité de la Balafre", "max": 1,
		"desc": "Un tricorne de feutre noir galonné d'or, une plume rouge piquée sur le côté : celui de Barbe-Sanglante, que le Vieux Silas a gardé cent ans pour l'héritier du trésor.",
		"effet": "Tu poses le tricorne sur ta tête. Il est un peu grand. Tu te sens capable de tenir tête à tout l'océan."},
	"plume_perroquet": {"name": "Plume de Rhubarbe", "art": "une plume de perroquet", "kind": "curiosite", "sorte": "Curiosité de la Balafre", "max": 1,
		"desc": "Une longue plume rouge vif au bout bleu, offerte par la capitaine Anne-Rose Corbeau : celle que Rhubarbe a perdue le jour où elle l'a trouvé.",
		"effet": "Tu agites la plume. « MILLE SABORDS ! » crie une voix au loin. Ou c'est toi qui l'as dit ?"},
	"rhum_balafre": {"name": "Rhum de la Balafre", "art": "une bouteille de rhum", "kind": "nourriture", "max": 5, "heal": 2,
		"desc": "Le rhum brun du Crâne Fendu, vieilli dans des fûts de navire coulé. Il sent le bois, la mélasse et un peu la poudre. Rend un cœur."},
	"ragout_pirate": {"name": "Ragoût de pirate", "art": "un ragoût de pirate", "kind": "nourriture", "max": 5, "heal": 6,
		"desc": "Le ragoût de Mama Grog : poisson, bananes plantain, haricots rouges, piment et une louche de rhum. On ne demande pas ce qu'il y a d'autre dedans. Rend trois cœurs."},
	"remontant_doc": {"name": "Remontant du Doc", "art": "un remontant", "kind": "nourriture", "max": 5, "heal": 8,
		"desc": "Le flacon brun du Doc Saignée : rhum, miel, herbe à fièvre et un secret. Une gorgée, et l'on se relève de presque n'importe quelle bagarre. Rend quatre cœurs."},
	# V69 : l'Île des Trois Soleils (Égyptiens, Mayas, Aztèques) et ses trois grands donjons
	"oeil_horus": {"name": "Œil d'Horus", "art": "l'Œil d'Horus", "kind": "quete", "sorte": "Relique des Trois Soleils", "max": 1,
		"desc": "Un œil d'or et de lapis-lazuli, l'œil que le dieu Horus perdit en combattant Seth et que Thot guérit : le signe de la lumière qui revient toujours. Rapporté du fond de la Pyramide de Rê. Sa place est sur l'Autel des Trois Soleils."},
	"masque_jade": {"name": "Masque de Jade", "art": "le Masque de Jade", "kind": "quete", "sorte": "Relique des Trois Soleils", "max": 1,
		"desc": "Un visage de roi fait de centaines de petits carrés de jade, les yeux de nacre et d'obsidienne. Le masque des rois de Yaxché, gardé au fond de Xibalba. Sa place est sur l'Autel des Trois Soleils."},
	"plume_quetzal": {"name": "Plume de Quetzalcóatl", "art": "la Plume de Quetzalcóatl", "kind": "quete", "sorte": "Relique des Trois Soleils", "max": 1,
		"desc": "Une plume longue comme un bras, d'un vert qui change en bleu et en or : une plume du Serpent à plumes, le dieu du vent et du savoir. Rapportée de sous le Grand Temple d'Aztlán. Sa place est sur l'Autel des Trois Soleils."},
	"fragment_osiris": {"name": "Morceau d'Osiris", "art": "un morceau d'Osiris", "kind": "quete", "sorte": "Objet de quête : la Pyramide de Rê", "max": 4,
		"desc": "Une amulette de pierre verte en forme de visage, tiède sous les doigts : un morceau du corps d'Osiris, que Seth avait dispersé. Il en faut quatre pour le sarcophage d'Osiris."},
	"plume_ara": {"name": "Plume d'ara rouge", "art": "une plume d'ara rouge", "kind": "materiau", "max": 10,
		"desc": "Une longue plume rouge vif, d'un ara de la jungle de Yaxché. Ix Sak, la tisseuse de plumes, en vend. On dit qu'en Xibalba, une plume rouge brille comme une flamme qui ne brûle pas."},
	"viande_cerf": {"name": "Cuissot de cerf", "art": "un cuissot de cerf", "kind": "quete", "sorte": "Offrande", "max": 3,
		"desc": "Un cuissot de cerf enveloppé dans une feuille de bananier, de la chasse de Balam. Pas pour toi : pour une offrande. Les Jumeaux du Popol Vuh savaient à qui la donner."},
	"os_jaguar": {"name": "Os de jaguar", "art": "des os de jaguar", "kind": "materiau", "max": 20,
		"desc": "Deux gros os, rongés et luisants. Les jaguars des collines s'en disputent ; jette-les à un jaguar, et il oubliera de te mordre."},
	"copal": {"name": "Copal", "art": "un morceau de copal", "kind": "quete", "sorte": "Offrande", "max": 6,
		"desc": "Une résine d'arbre jaune pâle, qui brûle avec une fumée blanche et parfumée : l'encens des Aztèques, l'offrande au soleil Huitzilopochtli. Tochtli en vend au marché d'Aztlán."},
	"jarre_pluie": {"name": "Jarre de Tlaloc", "art": "une jarre de Tlaloc", "kind": "quete", "sorte": "Offrande", "max": 1,
		"desc": "Une jarre bleue au visage de Tlaloc, le dieu de la pluie : de grands yeux ronds, des crocs, une moustache. Coyotl, le potier d'Aztlán, l'a façonnée et remplie d'eau du lac pour l'offrande."},
	"conque": {"name": "Conque d'Ehécatl", "art": "la conque d'Ehécatl", "kind": "quete", "sorte": "Objet de quête : les Cinq Soleils", "max": 1,
		"desc": "Un grand coquillage rose et blanc, coupé en spirale : la conque du dieu du vent, Ehécatl. Quand on souffle dedans, on entend la mer, et le vent se lève."},
	"moustique": {"name": "Xan le moustique", "art": "Xan le moustique", "kind": "quete", "sorte": "Objet de quête : Xibalba", "max": 1,
		"desc": "Un moustique dans une petite calebasse fermée par un bouchon de feuille. Kinich jure qu'il s'appelle Xan, comme celui des Jumeaux, et qu'il pique les menteurs."},
	"glyphe_jaguar": {"name": "Glyphe du Jaguar", "art": "le Glyphe du Jaguar", "kind": "quete", "sorte": "Objet de quête : les Cinq Soleils", "max": 1,
		"desc": "Une tablette de pierre gravée d'une tête de jaguar et de quatre points : 4 Jaguar, le Soleil des Jaguars, le premier des cinq soleils."},
	"glyphe_vent": {"name": "Glyphe du Vent", "art": "le Glyphe du Vent", "kind": "quete", "sorte": "Objet de quête : les Cinq Soleils", "max": 1,
		"desc": "Une tablette de pierre gravée du masque d'Ehécatl, le bec de vent, et de quatre points : 4 Vent, le Soleil du Vent."},
	"glyphe_feu": {"name": "Glyphe de la Pluie de feu", "art": "le Glyphe de la Pluie de feu", "kind": "quete", "sorte": "Objet de quête : les Cinq Soleils", "max": 1,
		"desc": "Une tablette de pierre gravée de flammes qui tombent du ciel et de quatre points : 4 Pluie, le Soleil de Pluie de feu."},
	"glyphe_eau": {"name": "Glyphe de l'Eau", "art": "le Glyphe de l'Eau", "kind": "quete", "sorte": "Objet de quête : les Cinq Soleils", "max": 1,
		"desc": "Une tablette de pierre gravée de vagues et de quatre points : 4 Eau, le Soleil de l'Eau, celui du grand déluge."},
	"scarabee": {"name": "Scarabée de faïence", "art": "un scarabée de faïence", "kind": "curiosite", "sorte": "Curiosité de Per-Hâpy", "max": 5,
		"desc": "Une amulette de faïence bleue en forme de scarabée, le dessous gravé de petits signes. Le scarabée, c'est Khépri, le soleil du matin qui renaît. Ptahmose les taille ; on dit qu'ils portent chance.",
		"effet": "Tu frottes le scarabée entre tes doigts. Il est tiède, comme un matin d'été."},
	"papyrus_thot": {"name": "Papyrus de Thot", "art": "un papyrus de Thot", "kind": "curiosite", "sorte": "Curiosité de Per-Hâpy", "max": 1,
		"desc": "Une copie, faite par Amenemhat le scribe, du papyrus qui dort dans la pyramide : Thot, le dieu à tête d'ibis, montre un cartouche royal. Trois signes, l'un sous l'autre : un ibis, un œil, un soleil.",
		"effet": "Tu déroules le papyrus. Thot montre le cartouche du doigt : l'ibis, l'œil d'Horus, le soleil. De haut en bas."},
	"pain_egypte": {"name": "Pain de Per-Hâpy", "art": "un pain de Per-Hâpy", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Un pain rond et plat, cuit contre la paroi du four de Mérit, avec un peu de sable dedans (tout le monde a du sable dans son pain, à Per-Hâpy). Rend deux cœurs."},
	"galette_mais": {"name": "Galettes de maïs", "art": "des galettes de maïs", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Trois galettes de maïs encore chaudes, cuites sur la plaque de terre d'Ix Chab, pliées autour d'un peu de haricots et de piment. Rend deux cœurs."},
	"cacao": {"name": "Cacao mousseux", "art": "un bol de cacao", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Du cacao battu jusqu'à mousser, avec un peu de piment et de vanille : la boisson des rois mayas, amère et réveillante. Rend un cœur."},
	"biere_heqet": {"name": "Bière d'orge", "art": "une jarre de bière d'orge", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "La bière épaisse et douce de Mérit, faite avec du pain d'orge et des dattes. Les Égyptiens la buvaient comme du pain liquide. Rend un cœur."},
	"cempasuchil": {"name": "Bouquet de cempasúchil", "art": "un bouquet de cempasúchil", "kind": "quete", "sorte": "Objet de quête : Aztlán", "max": 5,
		"desc": "Des fleurs d'œillet d'Inde, orange comme le soleil couchant, cueillies sur les chinampas. Leur parfum, dit-on, guide les âmes. Xóchitl en a besoin."},
	# V70 : l'Île de Braise, Pandémonia (la cité des démons gentils) et les Neuf Cercles
	"obole": {"name": "Obole de Charon", "art": "une obole", "kind": "quete", "sorte": "Objet de quête : les Neuf Cercles", "max": 3,
		"desc": "Une petite pièce de bronze, usée, une barque gravée dessus. Le prix du passage de l'Achéron : Charon, le passeur, n'accepte rien d'autre (et il compte)."},
	"cle_brasier": {"name": "Clé du Brasier", "art": "la Clé du Brasier", "kind": "quete", "sorte": "Objet de quête : les Neuf Cercles", "max": 1,
		"desc": "Une grosse clé de fer noir, tiède, une flamme d'or dans l'anneau. Frère Cendrin, le gardien du Cœur-Brasier, la garde : elle ouvre la porte des Neuf Cercles, au fond de la Cathédrale-Forge."},
	"gateau_miel": {"name": "Gâteau de miel", "art": "un gâteau de miel", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Un gros gâteau rond du Four Éternel de Bobor, nappé de miel de feu, qui coule sur les côtés. On dit que Cerbère, le chien à trois têtes, en raffole : un par tête. Rend deux cœurs (si tu ne le gardes pas pour le chien)."},
	"flamme_eternelle": {"name": "Flamme Éternelle", "art": "la Flamme Éternelle", "kind": "quete", "sorte": "Relique de Pandémonia", "max": 1,
		"desc": "Une flamme d'or qui danse dans une coupe de cristal, sans bois ni huile. Elle ne brûle pas les doigts : elle réchauffe le cœur. Volée par le Titan de Givre ; sa place est dans le Cœur-Brasier de la Cathédrale-Forge."},
	"corne_or": {"name": "Corne d'or", "art": "la Corne d'or", "kind": "tresor", "max": 1,
		"desc": "Le trophée du Tournoi des Cornes : une corne de bélier en or massif, gravée du nom de tous les champions. Le tien est tout en bas, en lettres encore brillantes."},
	"lanterne_braise": {"name": "Lanterne de braise", "art": "la lanterne de braise", "kind": "quete", "sorte": "Objet de quête : la Nuit des Lanternes", "max": 1,
		"desc": "La petite lanterne de Lumina, la lanternière : une flamme de braise vivante, qui ne s'éteint jamais. Avec elle, on allume les sept Grandes Lanternes de Pandémonia."},
	"diplome_infernal": {"name": "Diplôme de l'Académie Infernale", "art": "le Diplôme de l'Académie Infernale", "kind": "curiosite", "sorte": "Curiosité de Pandémonia", "max": 1,
		"desc": "Un parchemin roussi aux coins, scellé de cire rouge : « Bachelier des Flammes, avec les félicitations (un peu brûlées) du jury ». Signé : Professeur Malachar.",
		"effet": "Tu déroules ton diplôme. Le sceau de cire fume encore un peu. Tu es bachelier des flammes, c'est écrit."},
	"piment_infernal": {"name": "Piment infernal", "art": "un piment infernal", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Un petit piment rouge et luisant, du marché de Zébuline. Les démons le croquent comme une cerise. Toi, tu vas pleurer. Rend un cœur (et la fumée par les oreilles est offerte)."},
	"cafe_brasier": {"name": "Café du Brasier", "art": "un café du Brasier", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Un café noir comme la lave refroidie, torréfié sur le Cœur-Brasier lui-même, servi brûlant au Diable Repu. Rend un cœur, et les yeux grands ouverts."},
	"lave_glacee": {"name": "Lave glacée", "art": "une lave glacée", "kind": "nourriture", "max": 10, "heal": 3,
		"desc": "Un sorbet de fruits rouges et de cannelle de feu, servi dans une coupe d'obsidienne : chaud dedans, glacé dehors (ou l'inverse, personne n'est d'accord). Rend un cœur et demi."},
	"grog_soufre": {"name": "Grog de soufre", "art": "un grog de soufre", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "La boisson du Diable Repu, sans alcool : du miel, de la cannelle de feu, une pincée de soufre des sources (pour la couleur). Ça sent l'œuf, ça réchauffe tout. Rend un cœur."},
	"fleur_braise": {"name": "Fleur de braise", "art": "une fleur de braise", "kind": "quete", "sorte": "Objet de quête : les Jardins de Cendre", "max": 5,
		"desc": "Une fleur aux pétales de flamme, jaune au cœur, rouge au bout, qui ne pousse que sur les pentes du Grand Brasier. Elle reste tiède dans la main. Mère Brasille en a besoin pour ses massifs."},
	"cristal_soufre": {"name": "Cristal de soufre", "art": "un cristal de soufre", "kind": "materiau", "max": 10,
		"desc": "Un cristal d'un jaune vif, en aiguilles, ramassé au bord des sources chaudes. Il sent l'œuf et l'allumette. Zigomar, l'artificier, en fait ses plus belles fusées."},
	"lettre": {"name": "Lettre de Brindille", "art": "une lettre de Brindille", "kind": "quete", "sorte": "Objet de quête : le courrier de Brindille", "max": 3,
		"desc": "Une enveloppe épaisse, cachetée de cire rouge, avec le nom du destinataire écrit en lettres rondes et appliquées. Brindille, la factrice ailée, compte sur toi."},
	"plume_furie": {"name": "Plume de Furie", "art": "une plume de Furie", "kind": "materiau", "max": 10,
		"desc": "Une longue plume noire aux reflets rouges, perdue par une Furie à la porte de Dité. Elle sent la fumée et la colère, mais elle est très jolie."},
	"croc_cerbere": {"name": "Croc de chien d'enfer", "art": "un croc de chien d'enfer", "kind": "materiau", "max": 10,
		"desc": "Un croc blanc, long comme un doigt, encore tiède. Kraxx, l'armurier, dit qu'on en fait de très bonnes pointes de flèches (et de très bons cure-dents)."},
	"eclat_givre": {"name": "Éclat de givre", "art": "un éclat de givre", "kind": "materiau", "max": 10,
		"desc": "Un éclat de glace bleue qui ne fond jamais, même dans la main, même à Pandémonia. Il vient du Cocyte, le lac gelé du Neuvième Cercle."},
	"huile_cornes": {"name": "Huile à cornes", "art": "une fiole d'huile à cornes", "kind": "curiosite", "sorte": "Curiosité de Pandémonia", "max": 5,
		"desc": "Une petite fiole d'huile ambrée, à l'odeur de bois brûlé et de vanille : Tiburce, le polisseur, en frotte les cornes de ses clients jusqu'à ce qu'elles brillent comme des miroirs.",
		"effet": "Tu débouches la fiole. Ça sent la vanille et le feu de bois. Tu n'as pas de cornes… mais tu te frottes un peu les tempes, pour voir."},
	"brioche_braise": {"name": "Brioche de braise", "art": "une brioche de braise", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "La brioche du Four Éternel de Bobor, dorée, fendue sur le dessus, cuite sur la braise qui ne s'éteint jamais. Encore chaude, à toute heure. Rend deux cœurs."},
	# V71 : l'Île de Montjoie, la Guilde des Aventuriers et le Donjon des Mille Marches
	"carte_aventurier": {"name": "Carte d'aventurier", "art": "ta Carte d'aventurier", "kind": "quete", "sorte": "Guilde des Aventuriers de Montjoie", "max": 1,
		"desc": "Une carte de cuir épais, à ton nom, avec ton portrait (très ressemblant, sauf le nez) et la lettre de ton rang dans un rond rouge. Églantine la tamponne à chaque contrat rendu. Clac, le tampon, y a laissé sa marque.",
		"effet": "Tu regardes ta carte d'aventurier. Ton portrait te regarde aussi. Le nez, vraiment, ce n'est pas ça."},
	# V237 : la carte de Sondeur de la Guilde de Vertige (Ysmara)
	"carte_sondeur": {"name": "Carte de Sondeur", "art": "ta carte de Sondeur", "kind": "quete", "sorte": "Guilde des Sondeurs de Vertige", "max": 1,
		"desc": "Une plaque de laiton gravée à ton nom par Opale, percée pour la porter à la ceinture. Une encoche par Corde gagnée. Au dos, la devise des Sondeurs : « On remonte toujours. »",
		"effet": "Tu fais tourner ta carte de Sondeur entre tes doigts. Elle est froide, lourde, et un peu fière d'elle."},
	"chapelet_soleil": {"name": "Chapelet du soleil", "art": "le chapelet du soleil", "kind": "quete", "sorte": "Objet de quête : Sœur Pétronille", "max": 1,
		"desc": "Un chapelet de perles de bois clair, avec un petit soleil d'or au bout. Celui de Sœur Pétronille, avalé par la Grenouille Reine du lac. Il sent un peu la vase (et beaucoup la grenouille)."},
	"cristal_orage": {"name": "Cristal d'orage", "art": "un cristal d'orage", "kind": "quete", "sorte": "Objet de quête : Violette", "max": 3,
		"desc": "Un cristal violet, cueilli au sommet des Crocs, là où la foudre tombe le plus souvent. Un petit éclair jaune court à l'intérieur ; il grésille quand on le serre. Violette en a besoin pour son grand sort."},
	"chapeau_baron": {"name": "Chapeau à plume du Baron", "art": "le chapeau à plume du Baron", "kind": "quete", "sorte": "Objet de quête : le Baron Barthélemy", "max": 1,
		"desc": "Un grand feutre violet, un galon d'or, et une plume blanche longue comme un bras. Le chapeau préféré du Baron Barthélemy. Il s'envole au moindre coup de vent, et le Baron le cherche dans toute l'île."},
	"page_grimoire": {"name": "Page de grimoire", "art": "une page de grimoire", "kind": "quete", "sorte": "Objet de quête : Madame Olga", "max": 3,
		"desc": "Une page arrachée au grand grimoire de Madame Olga : un cercle magique tracé à l'encre violette, des notes dans la marge (« ne pas lire à voix haute », « ni à voix basse »). Elle brille un peu dans le noir."},
	"coeur_gelee": {"name": "Cœur de gelée royale", "art": "le Cœur de gelée royale", "kind": "quete", "sorte": "Relique de Montjoie", "max": 1,
		"desc": "Le cœur du Roi Gélatineux : une grosse gelée verte qui luit doucement, avec une toute petite couronne d'or plantée dessus. Il bat encore un peu, comme un pudding content. Maître Hugues en rêve depuis vingt ans."},
	"navet_dore": {"name": "Navet doré", "art": "un navet doré", "kind": "materiau", "max": 20,
		"desc": "Un navet fuyard des Champs du Sud, attrapé pendant une alerte : il est doré, il a de petits bras, et il boude. La Guilde le rachète ; Babette et Ulric aussi (pour la soupe)."},
	"cuisse_grenouille": {"name": "Cuisse de grenouille géante", "art": "une cuisse de grenouille géante", "kind": "nourriture", "max": 10, "heal": 3,
		"desc": "Une cuisse de grenouille géante du lac, grande comme un jambon. Ulric la grille à l'ail à « La Grenouille Repue ». Rend un cœur et demi (et un goût de poulet, paraît-il)."},
	"gelee_slime": {"name": "Gelée de slime", "art": "un pot de gelée de slime", "kind": "materiau", "max": 20,
		"desc": "Un pot de gelée verte, tremblotante, qui fait « bloup » quand on le secoue. Aubin, l'apothicaire, en fait des onguents ; Madame Olga, des potions ; les enfants, des bêtises."},
	"croc_gobelin": {"name": "Croc de gobelin", "art": "un croc de gobelin", "kind": "materiau", "max": 20,
		"desc": "Un petit croc jaune, perdu par un gobelin du Bois des Lutins (il en a d'autres, et une chaussette volée dans chaque poche). Maître Hugues en fait des colliers."},
	"cle_cuivre": {"name": "Clé de cuivre", "art": "la clé de cuivre", "kind": "quete", "sorte": "Objet de quête : le Donjon des Mille Marches", "max": 1,
		"desc": "Une clé de cuivre vert-de-grisé, un peu gluante : elle était dans le ventre d'une grenouille géante du Lac Souterrain. Elle ouvre la grille du troisième étage du donjon."},
	"cle_souterrains": {"name": "Clé des souterrains", "art": "la clé des souterrains", "kind": "quete", "sorte": "Objet de quête : le château du comte", "max": 1,
		"desc": "Une grosse clé de fer noir, froide comme la glace, que le comte Dracula portait à son cou, au bout d'une chaîne. Elle ouvre la grille des souterrains, au fond de la salle d'armes du château."},
	"cle_argent": {"name": "Clé d'argent", "art": "la clé d'argent", "kind": "quete", "sorte": "Objet de quête : le Donjon des Mille Marches", "max": 1,
		"desc": "Une clé d'argent ciselée de petits hiboux, trouvée dans le seul coffre de la Bibliothèque des Mimiques qui ne mord pas. Elle ouvre l'escalier du dernier étage."},
	"cidre_montjoie": {"name": "Cidre de Montjoie", "art": "un cidre de Montjoie", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Le cidre doux du verger de Père Gaubert, sans alcool, pétillant, servi bien frais à « La Grenouille Repue ». Les bulles chatouillent le nez. Rend un cœur."},
	"tourte_montjoie": {"name": "Tourte de Mamie Rissole", "art": "une tourte de Mamie Rissole", "kind": "nourriture", "max": 10, "heal": 6,
		"desc": "La fameuse tourte de Mamie Rissole, la cuisinière de la Guilde : une croûte dorée, des légumes, des champignons, du fromage fondu, et un secret qu'elle n'a dit à personne. Maître Hugues en mange trois par jour. Rend trois cœurs."},
	"pain_montjoie": {"name": "Pain de Montjoie", "art": "un pain de Montjoie", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Une miche ronde, croustillante, fendue en croix et farinée, de la boulangerie d'Honorine. Encore tiède. Rend un cœur."},
	# ================================================================ V75 : l'Île du Boucan (Port-Boucan)
	"affiche_concert": {"name": "Affiche du Grand Boucan", "art": "une affiche du Grand Boucan", "kind": "quete", "sorte": "Objet de quête : Port-Boucan", "max": 3,
		"desc": "Une affiche sérigraphiée, encore odorante d'encre : un rat à crête verte hurle dans un micro, et en lettres qui dansent : « LE GRAND BOUCAN — LES RATS DE CALE — GRATUIT, FORT, ET PLEIN D'AMOUR ». À porter sur les autres îles."},
	"guitare_rouille": {"name": "Germaine-la-Terrible", "art": "Germaine-la-Terrible, la guitare de Clou", "kind": "quete", "sorte": "Objet de quête : Port-Boucan", "max": 1,
		"desc": "La guitare électrique de Clou, rouge cerise, couverte d'autocollants et de cicatrices. Une corde est un peu rouillée ; c'est voulu. Clou ne parle presque pas. Mais à elle, si."},
	"ampli": {"name": "Ampli à lampes", "art": "l'ampli à lampes des Rats de Cale", "kind": "quete", "sorte": "Objet de quête : Port-Boucan", "max": 1,
		"desc": "Un vieil ampli à lampes, lourd comme un âne, aux boutons qui vont jusqu'à onze. Quand on l'allume, il ronronne. Quand Clou joue, il rugit."},
	"baguettes": {"name": "Baguettes de batterie", "art": "des baguettes de batterie", "kind": "quete", "sorte": "Objet de quête : Port-Boucan", "max": 1,
		"desc": "Une paire de baguettes de batterie en érable, mâchouillées au bout, avec « RATS DE CALE » gravé au couteau. Elles attendent quelqu'un qui sait taper juste."},
	"champi_ressort": {"name": "Bolet-Ressort", "art": "un Bolet-Ressort", "kind": "outil", "max": 10,
		"desc": "Un champignon féerique au chapeau orange, sur un pied en spirale qui rebondit tout seul. « Croquer » : on saute trois fois plus haut, et on retombe en douceur (pendant un moment). Un champignon de conte : dans la vraie forêt, on ne mange JAMAIS un champignon qu'on ne connaît pas."},
	"champi_lune": {"name": "Lunaire", "art": "une Lunaire", "kind": "outil", "max": 10,
		"desc": "Un champignon féerique pâle et argenté qui luit comme un petit bout de lune. « Croquer » : on voit l'invisible (des cachettes lumineuses apparaissent dans toute l'île). Un champignon de conte : dans la vraie forêt, on ne mange JAMAIS un champignon qu'on ne connaît pas."},
	"champi_babil": {"name": "Babillard", "art": "un Babillard", "kind": "outil", "max": 10,
		"desc": "Un champignon féerique violet aux lamelles en forme de petite bouche, qui fait « blablabla » quand on l'approche de l'oreille. « Croquer » : on comprend les animaux. Un champignon de conte : dans la vraie forêt, on ne mange JAMAIS un champignon qu'on ne connaît pas."},
	"champi_arcenciel": {"name": "Arc-en-ciel", "art": "un Arc-en-ciel", "kind": "outil", "max": 10,
		"desc": "Un champignon féerique aux lamelles de toutes les couleurs. « Croquer » : le monde ondule de couleurs, on court plus vite, et on laisse une traînée arc-en-ciel. Un champignon de conte : dans la vraie forêt, on ne mange JAMAIS un champignon qu'on ne connaît pas."},
	"champi_geant": {"name": "Petit-Géant", "art": "un Petit-Géant", "kind": "outil", "max": 10,
		"desc": "Un minuscule champignon féerique bleu, très fier, qui bombe le chapeau. « Croquer » : on grandit d'un coup et on frappe plus fort (pendant un moment). Un champignon de conte : dans la vraie forêt, on ne mange JAMAIS un champignon qu'on ne connaît pas."},
	"panier_legumes": {"name": "Panier de légumes", "art": "un panier de légumes", "kind": "quete", "sorte": "Objet de quête : Port-Boucan", "max": 3,
		"desc": "Un panier d'osier des Jardins Partagés : des poireaux, des courges, des pommes de terre, et une carotte avec un tout petit bout croqué. Pour la soupe de tout le monde."},
	"pieces_velo": {"name": "Pièces de vélo", "art": "un lot de pièces de vélo", "kind": "quete", "sorte": "Objet de quête : Port-Boucan", "max": 3,
		"desc": "Un sac de toile plein de chaînes, de pédales, de rayons, de patins de frein, et d'une sonnette en forme de rat. Ferraille les avait cachés pour Rustine."},
	"antenne_radio": {"name": "Antenne de Radio Boucan", "art": "l'antenne de Radio Boucan", "kind": "quete", "sorte": "Objet de quête : Port-Boucan", "max": 1,
		"desc": "Une antenne de radio tordue, faite d'un vieux râteau, d'un cintre et de beaucoup de ruban adhésif. Elle capte tout : les ondes, le vent, et parfois les conversations des mouettes."},
	"bombe_peinture": {"name": "Bombe de peinture", "art": "une bombe de peinture", "kind": "materiau", "max": 20,
		"desc": "Une bombe de peinture faite maison par Pigment (à la betterave, à l'épinard ou à la myrtille : elle sent un peu la soupe). Devant un mur peignable de Port-Boucan (le Mur d'Expression, des murs nus) : E pour peindre un graffiti."},
	"fanzine": {"name": "« Le Boucanier »", "art": "un numéro du Boucanier", "kind": "curiosite", "sorte": "Curiosité du Boucan", "max": 5,
		"desc": "Le fanzine de Port-Boucan, imprimé par Agrafe à l'imprimerie de la Filature : des dessins de Pigment, la recette de soupe de Lentille, les potins de Radio Boucan, et une page entière sur le batteur de remplacement de la semaine.",
		"effet": "Tu feuillettes « Le Boucanier ». Page 3 : « UN ROBOT DE LISSE S'EXCUSE PENDANT QUARANTE MINUTES. » Page 4 : un mot croisé dont toutes les réponses sont « BOUCAN »."},
	"badge_usine": {"name": "Badge de l'Usine Grise", "art": "le badge de l'Usine Grise", "kind": "quete", "sorte": "Objet de quête : l'Usine Grise", "max": 1,
		"desc": "Un badge en plastique gris, avec une photo de quelqu'un qui ne sourit pas et la mention « ACCÈS : TOUT. SOURIRE : INTERDIT. » Il ouvre les portes du bas de l'Usine Grise."},
	"plans_lisse": {"name": "Plans du Lisse-Center", "art": "les plans du Lisse-Center", "kind": "quete", "sorte": "Objet de quête : Port-Boucan", "max": 1,
		"desc": "Un grand rouleau de plans tout gris : quatre cents boutiques, deux mille places de parking, une fontaine qui joue un hymne, et à la place de la Halle Hurlante… un parking. À rapporter à Mamie Barricade."},
	"soupe_prix_libre": {"name": "Soupe de Lentille", "art": "un bocal de soupe de Lentille", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Un bocal de « soupe de tout le monde », fumante, avec un couvercle en bois de palette fait par Copeau. On ne sait jamais exactement ce qu'il y a dedans, mais c'est toujours bon. Rend deux cœurs."},
	# V193 : Public averti (Port-Boucan, la nuit)
	"biere_hurlante": {"name": "Pinte de la Hurlante", "art": "une pinte de la Hurlante", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "La bière blonde de Sirène, brassée dans une cuve de la Conserverie qui servait autrefois aux sardines (on l'a bien lavée, elle jure). Mousse épaisse, goût de miel et d'agrumes, un fond d'amertume. Rend un cœur… et fait tourner la tête si on enchaîne."},
	"champi_rieur": {"name": "Rieur", "art": "un Rieur", "kind": "outil", "max": 5,
		"desc": "Un petit champignon de Mère Morille au chapeau pointu, mauve tacheté d'or, qui pousse seulement dans le coin le plus sombre de la Cathédrale des Spores. « Croquer » : le monde respire, les couleurs coulent, les sons s'étirent et tout devient très, très drôle (pendant une minute et demie). Mère Morille : « Un à la fois, assis quelque part de doux, avec des amis. Et jamais dans la vraie forêt. »"},
	"limonade_boucan": {"name": "Limonade de Sirène", "art": "une limonade de Sirène", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "La limonade maison de Sirène, au bar de la Halle Hurlante : citron, gingembre, et un secret (des bulles très bavardes). Sans alcool. Rend un cœur."},
	"sirop_menthe": {"name": "Sirop de menthe", "art": "un sirop de menthe", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Un grand verre de sirop de menthe à l'eau, vert comme la crête de Pigment, avec une paille en papier. La boisson préférée de Tornade (et du Sergent, en secret). Rend un cœur."},
	"boulon": {"name": "Boulon", "art": "un boulon", "kind": "materiau", "max": 30,
		"desc": "Un gros boulon gris, tombé d'un robot déménageur de Monsieur Lisse. Rustine, Ferraille et Fusible les rachètent pour fabriquer des choses bien plus utiles que des robots."},
	"ressort": {"name": "Ressort", "art": "un ressort", "kind": "materiau", "max": 30,
		"desc": "Un ressort tout brillant, tombé d'un robot de Lisse. Il fait « boïng » quand on le lâche. Ferraille en met dans ses sculptures ; Cradoc dans ses chaussures."},
	"patch_rat": {"name": "Patch des Rats de Cale", "art": "un patch des Rats de Cale", "kind": "curiosite", "sorte": "Curiosité du Boucan", "max": 5,
		"desc": "Un écusson brodé : un rat à crête verte qui hurle, et « RATS DE CALE » en lettres rouges. Velours les coud elle-même, un par un, pour les vrais fans.",
		"effet": "Tu frottes le patch des Rats de Cale. Quelque part dans le Boucan, une guitare fait « BRRRANG ». Ce n'est sûrement pas un hasard."},
	"os_sardine": {"name": "Os à mâcher", "art": "un os à mâcher", "kind": "outil", "max": 10,
		"desc": "Un os à mâcher qui sent bon le jambon, de la boutique de Chaussette. Pour Sardine, le chien au bandana rouge : « Donner » quand il est avec toi."},
	"bail_collectif": {"name": "Bail collectif de Port-Boucan", "art": "le Bail collectif de Port-Boucan", "kind": "curiosite", "sorte": "Souvenir de Port-Boucan", "max": 1,
		"desc": "Une grande feuille signée par Monsieur Aldric Lisse (en tout petit) et par tout Port-Boucan (en très grand, avec des dessins) : « Le vieux port appartient à ceux qui l'habitent, le font vivre et le partagent. Pour toujours. »",
		"effet": "Tu déplies le Bail collectif. Trente et une signatures, un rat à crête, une empreinte de patte (Sardine) et, tout en bas, une toute petite signature grise qui tremble un peu."},
	# ================================================================ V76 : Astralys (les Lumens), les compagnons, le chantier naval, l'aéronef
	"cristal_astral": {"name": "Cristal astral", "art": "un cristal astral", "kind": "materiau", "max": 20,
		"desc": "Un cristal bleu-violet qui pousse sous l'île flottante d'Astralys et qui bourdonne tout bas, comme s'il fredonnait. Les Lumens en font des moteurs, des lampes et des boîtes à musique."},
	"toile_voile": {"name": "Toile à voile", "art": "un rouleau de toile à voile", "kind": "materiau", "max": 20,
		"desc": "Un rouleau de toile épaisse, tissée serré, qui sent le sel et le chanvre. Pour les voiles des bateaux… et les ailes des machines volantes."},
	"engrenage": {"name": "Engrenage", "art": "un engrenage", "kind": "materiau", "max": 30,
		"desc": "Un engrenage de laiton aux dents bien taillées, venu des ateliers de Cliquetis. Il tourne tout seul si on souffle dessus (non, c'est faux, mais c'est joli à dire)."},
	"fragment_meteorite": {"name": "Fragment de météorite", "art": "un fragment de météorite", "kind": "materiau", "max": 20,
		"desc": "Un caillou noir et lourd, encore un peu tiède, tombé du ciel une nuit d'étoiles filantes sur Astralys. Il a des reflets de fer et sent la pluie d'orage."},
	"sifflet_compagnons": {"name": "Sifflet des compagnons", "art": "le sifflet des compagnons", "kind": "outil", "max": 1,
		"desc": "Un petit sifflet en os sculpté, avec un chien, un chat, un rat et un cochon gravés tout autour. « Utiliser » : choisir quel compagnon vient avec toi."},
	"truffe": {"name": "Truffe", "art": "une truffe", "kind": "nourriture", "max": 20, "heal": 4,
		"desc": "Une truffe noire et parfumée, déterrée par Truffe le cochon (oui, il porte bien son nom). Ça sent la forêt après la pluie. Rend deux cœurs."},
	"pelote_laine": {"name": "Pelote de laine", "art": "une pelote de laine rouge", "kind": "quete", "sorte": "Objet de quête : un compagnon", "max": 3,
		"desc": "Une pelote de laine rouge vif, un peu défaite. Aucun chat au monde ne peut y résister. Même les chats très dignes."},
	"fromage_affine": {"name": "Fromage affiné", "art": "un morceau de fromage affiné", "kind": "quete", "sorte": "Objet de quête : un compagnon", "max": 3,
		"desc": "Un morceau de fromage qui a beaucoup voyagé, à la croûte dorée et à l'odeur… courageuse. Pour un rat, c'est un trésor."},
	"clochette_cochon": {"name": "Clochette de cochon", "art": "une clochette de cochon", "kind": "quete", "sorte": "Objet de quête : un compagnon", "max": 1,
		"desc": "Une petite clochette de laiton au bout d'un ruban vert. Quand on la secoue, quelque part, un petit cochon dresse les oreilles."},
	"carte_stellaire": {"name": "Carte stellaire", "art": "une carte stellaire", "kind": "quete", "sorte": "Objet de quête : Astralys", "max": 1,
		"desc": "Une carte du ciel dessinée à l'encre de lumière : les étoiles bougent doucement dessus, au rythme des vraies."},
	"graine_lumineuse": {"name": "Graine lumineuse", "art": "une graine lumineuse", "kind": "quete", "sorte": "Objet de quête : Astralys", "max": 10,
		"desc": "Une graine ronde et tiède qui luit comme une veilleuse. Photon dit qu'elle donne une fleur qui chante quand le soleil se lève."},
	"puce_holo": {"name": "Puce holographique", "art": "une puce holographique", "kind": "quete", "sorte": "Objet de quête : Astralys", "max": 5,
		"desc": "Un minuscule carré de cristal. Quand on souffle dessus, un petit hologramme en sort et fait la révérence."},
	"fleur_nebuleuse": {"name": "Fleur de nébuleuse", "art": "une fleur de nébuleuse", "kind": "curiosite", "sorte": "Curiosité d'Astralys", "max": 5,
		"desc": "Une fleur aux pétales translucides dans lesquels tournent de minuscules galaxies.",
		"effet": "Tu regardes au fond de la fleur. Une toute petite galaxie tourne, tourne… Tu as un peu le vertige. Elle sent la vanille."},
	"badge_visiteur": {"name": "Badge de visiteur d'Astralys", "art": "le badge de visiteur d'Astralys", "kind": "curiosite", "sorte": "Souvenir d'Astralys", "max": 1,
		"desc": "Un badge rond qui brille, avec ton nom écrit en lettres lumens (qui ressemblent à des petites étoiles qui dansent) : « VISITEUR TRÈS APPRÉCIÉ — PIEDS-LOURDS, MAIS GENTIL ».",
		"effet": "Tu frottes ton badge. Il fait « bip-bip » et affiche, en tout petit : « Bonjour ! »"},
	"appareil_holo": {"name": "Holo-photo de Glorb", "art": "l'holo-photo de Glorb", "kind": "quete", "sorte": "Objet de quête : Astralys", "max": 1,
		"desc": "Un appareil photo holographique, un peu gluant (Glorb est gélatineux). Il prend des photos en trois dimensions, et parfois en quatre."},
	"the_stellaire": {"name": "Thé stellaire", "art": "un thé stellaire", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Un thé bleu nuit où flottent des paillettes d'or, servi au Café Nébuleuse. Il a le goût de la menthe, de la pluie et d'autre chose que personne n'arrive à nommer. Rend un cœur."},
	"gelee_cosmique": {"name": "Gelée cosmique", "art": "une gelée cosmique", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Une gelée violette qui tremble toute seule et qui scintille, spécialité de Gloubi. Elle chatouille la langue. Rend deux cœurs."},
	"biscuit_lunaire": {"name": "Biscuit lunaire", "art": "un biscuit lunaire", "kind": "nourriture", "max": 20, "heal": 2,
		"desc": "Un biscuit en forme de croissant de lune, saupoudré de sucre argenté. Croustillant d'un côté, moelleux de l'autre (les Lumens ne savent pas choisir). Rend un cœur."},
	"coeur_fleche": {"name": "Éclat du Cœur de la Flèche", "art": "un éclat du Cœur de la Flèche", "kind": "quete", "sorte": "Objet de quête : Astralys", "max": 3,
		"desc": "Un éclat de cristal qui bat doucement, comme un cœur. Il est chaud, et il chante une seule note, très pure."},
	"cle_baleine": {"name": "Clé de la Baleine Rouillée", "art": "la clé de la Baleine Rouillée", "kind": "quete", "sorte": "Objet de Port-Boucan", "max": 1,
		"desc": "Une grosse clé de laiton, accrochée à un bouchon de liège (pour qu'elle flotte). Elle ouvre la cabine du capitaine de la Baleine Rouillée, le vieux cargo de Radio Boucan."},
	"titre_propriete": {"name": "Titre de propriété", "art": "le titre de propriété de la Chaumière", "kind": "quete", "sorte": "Ta maison à Montjoie", "max": 1,
		"desc": "Un parchemin roulé, un sceau rouge, une petite chaumière dessinée dans le coin : « La Chaumière des Glycines, Haute-Ville de Montjoie, appartient désormais à son nouveau propriétaire. Glycine incluse. » Signé : Monsieur Prosper.",
		"effet": "Tu relis ton titre de propriété. Tu as une maison ! Avec une glycine ! Et un lit !"},
	"jus_pomme": {"name": "Jus de pomme", "art": "un jus de pomme", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Un grand verre de jus de pomme du verger de la ferme, trouble et doux, pressé le matin même. Rend un cœur."},
	"banniere_gobelin": {"name": "Bannière du chef gobelin", "art": "la bannière du chef gobelin", "kind": "quete", "sorte": "Objet de quête : Sire Tancrède", "max": 1,
		"desc": "Un chiffon rouge troué, cloué sur un bâton, avec une grosse dent peinte dessus (de travers). La bannière du chef gobelin du Bois des Lutins. Sire Tancrède veut la rapporter comme preuve de son premier vrai exploit."},
	# V113 : la Cité des Nuées (le Café Cumulus, les Serres d'Altitude, l'Atelier des Inventeurs)
	"lait_nuage": {"name": "Lait de nuage", "art": "un lait de nuage", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "La spécialité du Café Cumulus : du lait, de la vanille et une pointe de miel, battus au fouet dans le vent des Nuées jusqu'à devenir aussi léger qu'un cumulus. Laisse une moustache blanche. Rend un cœur."},
	"the_sommets": {"name": "Thé des sommets", "art": "un thé des sommets", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Un thé blond et parfumé, aux fleurs des Serres d'Altitude. Là-haut, l'eau bout si vite qu'il est prêt avant qu'on l'ait commandé. Rend un cœur."},
	"jus_soleil": {"name": "Jus de soleil", "art": "un jus de soleil", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Un grand verre doré de fraises géantes, d'oranges et de pommes des Serres, mûries au soleil éternel. Gustave dit que la recette est secrète. Le secret, ce sont les fraises de Flora. Rend un cœur."},
	"chouquettes": {"name": "Chouquettes", "art": "un sachet de chouquettes", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Des petits choux tout légers, constellés de grains de sucre, sortis du four solaire du Café Cumulus. Si légers qu'il faut les tenir pour qu'ils ne s'envolent pas. Rend deux cœurs."},
	"fraise_geante": {"name": "Fraise géante", "art": "une fraise géante", "kind": "nourriture", "max": 20, "heal": 4,
		"desc": "Une fraise grosse comme le poing, mûrie jour et nuit au soleil éternel des Serres d'Altitude. Flora Verdine lui a sûrement donné un prénom. Rend deux cœurs."},
	"parapluie_ascenseur": {"name": "Parapluie-ascenseur", "art": "un parapluie-ascenseur", "kind": "curiosite", "sorte": "Invention de Mireille Volta", "max": 1,
		"desc": "Un parapluie blanc à baleines solaires, inventé par Mireille Volta. Il monte. Très bien, même. C'est la descente qui est encore en cours d'invention.",
		"effet": "Vous ouvrez le parapluie. Il tire doucement vers le ciel… vos talons se soulèvent… Vous le refermez très vite. Vous êtes redescendu de trois centimètres. Ouf."},
	"grille_pain_solaire": {"name": "Grille-pain solaire", "art": "un grille-pain solaire", "kind": "curiosite", "sorte": "Invention de Mireille Volta", "max": 1,
		"desc": "Un petit grille-pain blanc couvert de panneaux solaires. Il grille une tartine parfaite. Et un peu tout ce qu'il y a autour.",
		"effet": "Vous tournez le grille-pain vers le soleil. Ding ! Une odeur de pain grillé… et de table grillée. Vous soufflez sur votre manche, par précaution."},
	"boussole_nuages": {"name": "Boussole à nuages", "art": "une boussole à nuages", "kind": "curiosite", "sorte": "Invention de Mireille Volta", "max": 1,
		"desc": "Une boussole de verre dont l'aiguille, en forme de petit nuage, indique toujours le nuage le plus proche. Très utile pour les météorologues. Un peu moins pour les autres.",
		"effet": "L'aiguille tourne, hésite, puis pointe fièrement vers le ciel. Il y a bien un nuage, là-haut. Il ressemble à un mouton. Le Docteur Aurèle lui a sûrement donné un nom."},
	"bocal_nuage": {"name": "Nuage en bocal", "art": "un nuage en bocal", "kind": "curiosite", "sorte": "Souvenir de la Cité des Nuées", "max": 3,
		"desc": "Un bocal de verre fermé par un bouchon de liège, avec un tout petit nuage blanc dedans, cueilli au bord de la Cascade des Nuées. Il fait parfois une minuscule averse.",
		"effet": "Vous secouez doucement le bocal. Le petit nuage se gonfle, devient gris… et fait pleuvoir trois gouttes sur le fond. Puis il redevient blanc, l'air satisfait."},
	# V114 : les Strates (La Marmite d'Honorine) et la Fronde (la Cantine Libre de Gamelle, le Troc de Lumi)
	"chocolat_mineur": {"name": "Chocolat du mineur", "art": "un chocolat du mineur", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Le chocolat d'Honorine, à La Marmite : cacao, lait, miel et une pincée de sel, tourné jusqu'à ce que la cuillère tienne debout. Firmin, en haut, dit que c'est une soupe. Rend deux cœurs."},
	"bouillon_strates": {"name": "Bouillon des Strates", "art": "un bol de bouillon des Strates", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Le bouillon de La Marmite : des champignons bruns des Jardins de Bertille (jamais ceux qui brillent), des légumes d'en haut et l'eau de la cascade. Il tient chaud jusqu'au fond de la mine. Rend deux cœurs."},
	"galette_rouages": {"name": "Galette des Rouages", "art": "une galette des Rouages", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Une grosse galette dorée, cuite sur la plaque de La Marmite, découpée en forme de roue dentée. Les forgerons en mangent une à chaque pause. Brunehaut en mange deux. Rend deux cœurs."},
	"sirop_cascade": {"name": "Sirop de la Cascade", "art": "un sirop de la Cascade", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "L'eau fraîche de la cascade des Jardins des Champignons (la pluie de Hautefond, venue à travers la roche), avec un trait de sirop de menthe. Sans une goutte d'alcool. Rend un cœur."},
	"potee_gamelle": {"name": "Potée de Mémé Gamelle", "art": "un bol de potée de Mémé Gamelle", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Une potée fumante de la Cantine Libre : des champignons des Jardins de Bertille, des pommes de terre, des carottes un peu étourdies (elles arrivent en skate), servie d'un seul coup de louche par Excalibur. Prix libre : on laisse ce qu'on peut. Rend deux cœurs."},
	"limonade_gouffre": {"name": "Limonade du Gouffre", "art": "une limonade du Gouffre", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "L'eau de la rivière du Gouffre, filtrée par les cristaux de la Fronde, avec du citron d'en haut et des bulles faites à la chaudière par Bricole. Elle pétille comme un rail qui chante. Sans alcool, comme tout à la Cantine Libre. Rend un cœur."},
	"pain_chaudiere": {"name": "Pain de chaudière", "art": "un pain de chaudière", "kind": "nourriture", "max": 20, "heal": 2,
		"desc": "Une grosse miche ronde, cuite dans la moitié d'une vieille chaudière de locomotive (l'autre moitié, c'est la baignoire de Brasero). La croûte est noire comme du charbon, l'intérieur doux comme un coussin de l'Assemblée. Rend un cœur."},
	"bague_boulon": {"name": "Bague de boulon", "art": "une bague de boulon", "kind": "curiosite", "sorte": "Souvenir de la Fronde", "max": 3,
		"desc": "Un petit boulon de laiton poli, ouvert et arrondi par Lumi, avec un éclat de cristal bleu du Gouffre serti dessus. C'est avec ces bagues-là qu'Ysaé a appris le métier, assise sur la caisse aux boulons du Troc.",
		"effet": "Tu fais tourner la bague à ton doigt. Le petit cristal attrape la lumière et lance un reflet bleu sur ta main. Quelque part, Lumi dirait : « Ça brille, hein ? »"},
	# V115 : le Dôme d'Azur (La Conque de Josette, le Comptoir des Courants d'Ernest, l'étal des Serres de Mélisande)
	"soupe_salicorne": {"name": "Soupe de salicorne", "art": "un bol de soupe de salicorne", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "La soupe de Josette, à La Conque : de la salicorne des bacs d'eau salée des Serres, revenue avec un oignon, un bouillon de poisson du Bassin et une pointe de citron des Lampes. Elle a le goût de la mer, mais en gentil. Rend deux cœurs."},
	"limonade_bleue": {"name": "Limonade bleue", "art": "une limonade bleue", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Du citron du Verger des Lampes, l'eau fraîche de la Cheminée d'Air et une cuillère de spiruline du mur des algues : elle devient bleue comme le Bassin des Bathyscaphes, et elle laisse la langue bleue toute la journée. Sans une goutte d'alcool. Rend un cœur."},
	"chocolat_abysses": {"name": "Chocolat des abysses", "art": "un chocolat des abysses", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Le chocolat de La Conque : noir comme le fond de la Fosse, avec une pincée de sel de mer et une écume blanche dessus, comme une petite vague. Firmin, Gustave et Honorine l'ont goûté ; ils ont dit « pas mal » tous les trois en même temps. Rend deux cœurs."},
	"fraises_lampes": {"name": "Fraises des Lampes", "art": "une barquette de fraises des Lampes", "kind": "nourriture", "max": 20, "heal": 2,
		"desc": "De petites fraises mûries sous les lampes roses des tours hydroponiques du Dôme des Serres. Elles ont toutes une joue plus rouge : celle qui regardait la lampe. Mélisande leur a parlé tous les matins. Rend un cœur."},
	"mandarine_lampes": {"name": "Mandarine des Lampes", "art": "une mandarine des Lampes", "kind": "nourriture", "max": 20, "heal": 2,
		"desc": "Une petite mandarine du Verger des Lampes, mûrie sous un soleil artificiel au fond de la mer. Elle rougit d'un seul côté. Ernest en mange une par jour, sur le banc de Mélisande. Rend un cœur."},
	"spiruline": {"name": "Spiruline des Serres", "art": "un sachet de spiruline", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Des paillettes bleu-vert récoltées au filet sur le mur des algues, le cœur des Serres, là où les algues font l'air du Dôme. Un petit goût d'herbe et de mer. Le Dôme en envoie maintenant aux quatre mondes. Rend un cœur."},
	"perle_azur": {"name": "Perle d'Azur", "art": "une perle d'Azur", "kind": "curiosite", "sorte": "Souvenir du Dôme d'Azur", "max": 3,
		"desc": "Une perle bleu nuit montée en pendentif sur un fil d'argent par Ernest Coquillard. Les huîtres des falaises de la Fosse la font très lentement, dans le noir ; Lou n'en rapporte qu'une par semaine. Elle garde un reflet de la Grande Perle.",
		"effet": "Tu fais tourner la perle entre tes doigts. Au fond, un petit reflet doré passe, puis violet, comme la Grande Perle quand vient le soir."},
	"coquillage_chanteur": {"name": "Coquillage qui chante", "art": "un coquillage qui chante", "kind": "curiosite", "sorte": "Souvenir du Dôme d'Azur", "max": 3,
		"desc": "Un grand coquillage de nacre en spirale, du Comptoir des Courants. Quand on le porte à l'oreille, on entend… la Grande Chanteuse, dit Ernest. Ton sang qui bouge, dit le Professeur Benthos, qui en a acheté trois.",
		"effet": "Tu portes le coquillage à ton oreille. Tout au fond, très loin, une voix immense et lente chante trois notes graves, puis une aiguë. « Bonjour, le Dôme », dirait le Professeur."},
	# V142 : l'Île des Géants
	"bague_geante": {"name": "Alliance de Mère Mathurine", "art": "l'alliance de Mère Mathurine", "kind": "quete", "sorte": "Objet de quête : Mère Mathurine", "max": 1,
		"desc": "Un anneau d'or si grand qu'on le porte à deux bras, comme une roue de brouette. Pour Mère Mathurine, la géante, c'est une toute petite bague : son alliance, perdue entre les choux."},
	"miette_geante": {"name": "Miette de pain des géants", "art": "une miette de pain des géants", "kind": "nourriture", "max": 5, "heal": 10,
		"desc": "Une miette du pain de Mère Mathurine. Pour elle, une miette ; pour nous, une miche entière, dorée, encore tiède. Rend cinq cœurs."},
	"pomme_geante": {"name": "Pomme des géants", "art": "une pomme des géants", "kind": "nourriture", "max": 5, "heal": 6,
		"desc": "Une pomme du verger des Grandpré, grosse comme un ballon. On en a pour la semaine. Rend trois cœurs."},
	"bille_geante": {"name": "Gustave, la bille de Pâquerette", "art": "Gustave, la bille de Pâquerette", "kind": "curiosite", "sorte": "Souvenir de l'Île des Géants", "max": 1,
		"desc": "Une bille de verre des géants, grosse comme un melon, avec une spirale bleue dedans. Pâquerette l'appelle Gustave. C'était sa plus belle ; elle te l'a donnée, pour être amis pour toujours.",
		"effet": "Tu fais rouler Gustave dans l'herbe. La spirale bleue tourne, tourne… et quelque part, très loin au sud-est, une petite géante rit."},
	# V146 : l'Île Perchée (Pile-ou-Face)
	"haricots_ranch": {"name": "Haricots du ranch", "art": "une gamelle de haricots du ranch", "kind": "nourriture", "max": 10, "heal": 6,
		"desc": "Les haricots de Rosemonde, mijotés trois jours dans un pot de fonte avec du sirop d'érable. Les joueurs en mangent avant une partie : ça porte chance, et ça tient au ventre. Rend trois cœurs."},
	"salsepareille": {"name": "Salsepareille", "art": "une bouteille de salsepareille", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "La boisson des saloons de Pile-ou-Face : des racines, des bulles, du sucre et un soupçon d'amertume. Sans une goutte d'alcool (la Shérif goûte chaque tonneau). Rend un cœur."},
	"tarte_figue": {"name": "Tarte aux figues de Barbarie", "art": "une part de tarte aux figues de Barbarie", "kind": "nourriture", "max": 10, "heal": 8,
		"desc": "La tarte de Rosemonde Confiture, avec les figues des cactus de la terre rouge et une pointe de piment doux. Ça pique, puis ça console. Rend quatre cœurs."},
	"pepite_or": {"name": "Pépite d'or", "art": "une pépite d'or", "kind": "tresor", "max": 99,
		"desc": "Une pépite d'or du ruisseau de l'Orpailleur, sur l'Île Perchée. Le vieil Abélard Pépite, au Comptoir des Prospecteurs, l'achète huit pièces."},
	"chapeau_stetson": {"name": "Stetson de Fanchon", "art": "un stetson de Fanchon", "kind": "curiosite", "sorte": "Curiosité de Pile-ou-Face", "max": 1,
		"desc": "Un grand chapeau de feutre aux bords relevés, cousu par Fanchon Fil-d'Or, la chapelière de Pile-ou-Face. Un ruban de cuir, une plume de corbeau. « Le stetson, c'est l'aventure. »",
		"effet": "Tu poses le stetson sur ta tête et tu le pousses du bout du doigt. Quelque part, une porte de saloon grince, et un harmonica joue trois notes."},
	# V147 : les jeux de Pile-ou-Face
	"jeton": {"name": "Jeton de la Fosse", "art": "un jeton de la Fosse", "kind": "tresor", "max": 9999,
		"desc": "Un jeton de bois peint, rouge et crème, frappé d'un dé. On le mise aux tables de Pile-ou-Face ; la Caisse de la Fosse aux Dés en donne chaque jour, et l'échange contre des lots. Il ne s'achète pas et ne se vend pas."},
	"de_or": {"name": "Dé d'or de Grand-Dé", "art": "un dé d'or", "kind": "curiosite", "sorte": "Curiosité de Pile-ou-Face", "max": 1,
		"desc": "Le plus beau lot de la Caisse de la Fosse aux Dés : un dé d'or massif (enfin, presque massif), aux points d'ébène. Grand-Dé jure qu'il ne tombe que sur six. Il ment.",
		"effet": "Tu lances le dé d'or. Il roule, hésite… et tombe sur six. Quelque part, Grand-Dé éclate de rire."},
	# V246 : les stands de l'Île Foraine (les tickets des jeux, les lots, les souvenirs, la grillade, les douceurs)
	"ticket_volcan": {"name": "Ticket du Parc du Volcan", "art": "un ticket du Parc du Volcan", "kind": "tresor", "max": 999,
		"desc": "Un ticket de carton orange, imprimé d'un volcan qui sourit. On le gagne aux jeux de l'allée de l'Île Foraine (les sagaies, les œufs, la pêche aux ammonites), et on l'échange contre des lots au Comptoir des Trouvailles. Il ne s'achète pas et ne se vend pas."},
	"sifflet_os": {"name": "Sifflet en os", "art": "un sifflet en os", "kind": "curiosite", "sorte": "Lot du Parc du Volcan", "max": 1,
		"desc": "Un petit sifflet taillé dans un os (de bœuf, assure Gaston). Il fait le cri d'un bébé dinosaure qui appelle sa maman.",
		"effet": "Tu souffles dans le sifflet : « Couiii-ouiii ! » Quelque part, un chien dresse l'oreille. Un chat, non."},
	"collier_griffes": {"name": "Collier de griffes", "art": "un collier de griffes", "kind": "curiosite", "sorte": "Lot du Parc du Volcan", "max": 1,
		"desc": "Des griffes de bois sculptées à la main par Papy Obsidienne, enfilées sur une lanière de cuir. Le bijou préféré des gens des cavernes.",
		"effet": "Tu mets le collier. Tu te sens soudain capable de chasser le mammouth. Ou au moins d'en commander un en brochette."},
	"peluche_mammouth": {"name": "Peluche de mammouth", "art": "une peluche de mammouth", "kind": "curiosite", "sorte": "Lot du Parc du Volcan", "max": 1,
		"desc": "Un mammouth en peluche, brun et tout doux, avec deux défenses de feutre blanc. Gaston l'appelle Pompon.",
		"effet": "Tu serres la peluche contre toi. Elle sent la barbe à papa et la fête foraine. Tout va bien."},
	"dent_platre": {"name": "Dent de Grosse-Dent en plâtre", "art": "une dent de Grosse-Dent en plâtre", "kind": "curiosite", "sorte": "Lot du Parc du Volcan", "max": 1,
		"desc": "La copie en plâtre d'une dent du grand dinosaure du parc, moulée par la Professeure Ambre Fossile. Elle est aussi longue qu'une main.",
		"effet": "Tu brandis la dent de Grosse-Dent. Grrr. Tu fais un peu peur. Surtout à toi-même."},
	"chapeau_parc": {"name": "Haut-de-forme du Parc", "art": "un haut-de-forme du Parc", "kind": "curiosite", "sorte": "Lot du Parc du Volcan", "max": 1,
		"desc": "Le grand lot du Comptoir des Trouvailles : un haut-de-forme noir comme celui de Rocco Mammouth, avec un ruban de peau de léopard.",
		"effet": "Tu poses le haut-de-forme sur ta tête. « Mesdames et messieurs, approchez ! » Ça sort tout seul."},
	"carte_volcan": {"name": "Carte postale du volcan", "art": "une carte postale du volcan", "kind": "curiosite", "sorte": "Souvenir du Parc du Volcan", "max": 5,
		"desc": "Le volcan de l'Île Foraine sous un ciel rose, le Grand Frisson dans sa boucle. Au dos : « Bons baisers du Parc du Volcan ! »",
		"effet": "Tu regardes la carte. Le volcan fume, le grand huit plonge. Tu entends presque les cris de joie."},
	"boule_cendres": {"name": "Boule à cendres", "art": "une boule à cendres", "kind": "curiosite", "sorte": "Souvenir du Parc du Volcan", "max": 1,
		"desc": "Une boule à neige, mais avec un petit volcan dedans. Quand on la secoue, ce sont des cendres qui tombent. Des paillettes grises, en fait.",
		"effet": "Tu secoues la boule. Les cendres tourbillonnent autour du petit volcan, puis retombent doucement. C'est apaisant, pour une éruption."},
	"brochette_mammouth": {"name": "Brochette du Mammouth", "art": "une brochette du Mammouth", "kind": "nourriture", "max": 10, "heal": 6,
		"desc": "De gros morceaux grillés sur la pierre de lave par Bruno Braise. Il jure que c'est du mammouth. C'est du bœuf. Rend trois cœurs."},
	"epi_grille": {"name": "Épi de maïs grillé", "art": "un épi de maïs grillé", "kind": "nourriture", "max": 10, "heal": 3,
		"desc": "Un épi doré, un peu noirci par la braise, avec une noisette de beurre salé. Rend un cœur et demi."},
	"galette_grotte": {"name": "Galette de la Grotte", "art": "une galette de la Grotte", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Une galette de céréales cuite sur une pierre chaude, comme au temps des cavernes, avec du miel. Rend deux cœurs."},
	"barbe_lave": {"name": "Nuage de lave", "art": "un nuage de lave", "kind": "nourriture", "max": 10, "heal": 1,
		"desc": "La barbe à papa de Lola Caramel, rose comme la lave au coucher du soleil, sur son bâton. Ça colle aux doigts. Rend un demi-cœur."},
	"pomme_amour": {"name": "Pomme d'amour", "art": "une pomme d'amour", "kind": "nourriture", "max": 10, "heal": 3,
		"desc": "Une pomme croquante dans sa coque de caramel rouge et brillant. Rend un cœur et demi."},
	"oeuf_chocolat": {"name": "Œuf de dino en chocolat", "art": "un œuf de dino en chocolat", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Un gros œuf de chocolat moucheté, garni de praliné. Lola dit qu'il en sortira un dinosaure si on attend assez longtemps. Personne n'attend. Rend un cœur."},
	"sorbet_glacier": {"name": "Sorbet du Glacier", "art": "un sorbet du Glacier", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Une boule de sorbet aux fruits, abricot ou pomme verte, « tout droit venue de l'ère glaciaire ». Rend un cœur."},
	# V274 : la pêche de Maréa (planete_v268/peche_marea.gd ; modèles : planete_v268/objets_peche.gd)
	"canne_bambou": {"name": "Canne de bambou", "art": "une canne de bambou", "kind": "canne", "max": 1,
		"desc": "Légère et souple, taillée à Lagon-Clair. On sent la moindre touche, et les petits poissons l'adorent. Les gros, un peu moins : elle plie vite."},
	"canne_lancer": {"name": "Canne de lancer", "art": "une canne de lancer", "kind": "canne", "max": 1,
		"desc": "Longue, nerveuse, son moulinet chante. Elle envoie l'appât presque deux fois plus loin que la vieille canne : jusqu'au récif, depuis les planchers."},
	"canne_gros": {"name": "Canne à gros", "art": "une canne à gros", "kind": "canne", "max": 1,
		"desc": "Courte et épaisse comme un bras d'Ondin. Elle ne casse pas, elle ne plie presque pas : pour les mérous, les congres, et ce qui vit plus loin."},
	"moulinet_laiton": {"name": "Moulinet de laiton", "art": "un moulinet de laiton", "kind": "outil", "max": 1,
		"desc": "Il ramène plus vite, et son frein soulage la ligne. Il sert tout seul, dans le sac, sur n'importe quelle canne."},
	"moulinet_nacre": {"name": "Moulinet de nacre", "art": "un moulinet de nacre", "kind": "outil", "max": 1,
		"desc": "Le meilleur de Maréa : on ramène moitié plus vite, et la ligne tient mieux. Il sert tout seul, dans le sac."},
	"fil_tresse": {"name": "Fil tressé", "art": "une bobine de fil tressé", "kind": "outil", "max": 1,
		"desc": "Huit brins tressés : la ligne casse bien moins vite. Il sert tout seul, dans le sac."},
	"fil_fluoro": {"name": "Fil invisible", "art": "une bobine de fil invisible", "kind": "outil", "max": 1,
		"desc": "Dans l'eau claire de Maréa, les poissons ne le voient pas : ils mordent plus vite. Il sert tout seul, dans le sac."},
	"ver_sable": {"name": "Ver de sable", "art": "un ver de sable", "kind": "appat", "max": 50,
		"desc": "L'appât des petits : sardines, rougets, girelles, mulets. On l'accroche depuis le sac ; il part à chaque touche."},
	"crevette": {"name": "Crevette", "art": "une crevette", "kind": "appat", "max": 50,
		"desc": "Les poissons du récif ne lui résistent pas : dorades, sars, chirurgiens, balistes. On l'accroche depuis le sac ; elle part à chaque touche."},
	"calamar_appat": {"name": "Lanière de calamar", "art": "une lanière de calamar", "kind": "appat", "max": 30,
		"desc": "Ce qu'aiment les gros du fond : mérous, congres, rascasses, morues. On l'accroche depuis le sac ; elle part à chaque touche."},
	"cuiller": {"name": "Cuiller tournante", "art": "une cuiller tournante", "kind": "appat", "max": 5,
		"desc": "Un leurre de métal qui brille en tournant : maquereaux, bonites, barracudas. Il reste au bout de la ligne… tant qu'elle ne casse pas."},
	"leurre_nageur": {"name": "Poisson nageur", "art": "un poisson nageur", "kind": "appat", "max": 5,
		"desc": "Un faux poisson peint qui frétille comme un vrai : bars, dentis, coryphènes, et les grands chasseurs du large. Perdu si la ligne casse."},
	# V278 : Lagon-Clair (l'étal de Natte, celui d'Écaille ; modèles : planete_v268/objets_lagon.gd)
	"chapeau_palme": {"name": "Chapeau de palme", "art": "un chapeau de palme", "kind": "curiosite", "sorte": "Tressé à Lagon-Clair", "max": 1,
		"desc": "Un large chapeau tressé par Natte, à Lagon-Clair, dans des palmes venues de par-delà la brume. Double bord : contre le soleil, et contre les mouettes.",
		"effet": "Tu mets le chapeau de palme. L'ombre est fraîche, le bord est large. Une mouette passe au-dessus de toi, hésite, et renonce."},
	"panier_palme": {"name": "Panier de palme", "art": "un panier de palme", "kind": "curiosite", "sorte": "Tressé à Lagon-Clair", "max": 3,
		"desc": "Un panier rond tressé par Natte, avec une anse. Une natte bien faite flotte une heure ; ce panier-là, deux. Natte a compté.",
		"effet": "Tu regardes au fond du panier. Il est vide, mais il sent bon la palme et le lagon."},
	"bouillon_algues": {"name": "Bouillon d'algues", "art": "un bouillon d'algues", "kind": "nourriture", "max": 10, "heal": 6,
		"desc": "Le bouillon d'Écaille, la guérisseuse de Lagon-Clair : sept algues du lagon cueillies à marée basse, et rien d'autre. Ça réchauffe jusqu'aux nageoires. Rend trois cœurs."},
	"coupe_peche": {"name": "Coupe du concours de Grand-Ponton", "art": "la coupe du concours de Grand-Ponton", "kind": "tresor", "max": 1,
		"desc": "Une coupe de laiton martelé, deux anses en nageoires, un poisson d'argent sur le couvercle. Gravé dessous : « Au meilleur pêcheur du jour. Les Ondins de Grand-Ponton. »"},
	"fusil_harpon": {"name": "Fusil harpon", "art": "un fusil harpon", "kind": "outil", "equip": true, "max": 1, "sorte": "Chasse sous-marine",
		"desc": "Un fusil de 75 cm à sandows et sa flèche au bout d'un fil. En plongée : vise et tire. Portée 5 m, pour les poissons jusqu'à 8 kg."},
	"fusil_harpon_long": {"name": "Fusil harpon long", "art": "un fusil harpon long", "kind": "outil", "equip": true, "max": 1, "sorte": "Chasse sous-marine",
		"desc": "Un fusil de 110 cm, deux sandows : il porte à 7,5 m et tient les grosses pièces (jusqu'à 40 kg). Plus long à réarmer."},
	"combinaison": {"name": "Combinaison néoprène", "art": "une combinaison néoprène", "kind": "outil", "max": 1, "sorte": "Chasse sous-marine",
		"desc": "Une combinaison de plongée, noire et bleue. Dans le sac, elle protège : les méduses glissent dessus (le plus souvent)."},
	"plume_traine": {"name": "Plume de traîne", "art": "une plume de traîne", "kind": "appat", "max": 5,
		"desc": "Une tête de plomb nacrée et une jupe de plumes blanches. Tirée derrière un bateau, au large : bonites, thons et coryphènes la prennent pour un poisson volant. Perdue si la ligne casse."},
	"turlutte": {"name": "Turlutte", "art": "une turlutte", "kind": "appat", "max": 5,
		"desc": "Une petite crevette de bois couronnée d'aiguilles. La nuit, les seiches s'y jettent. Perdue si la ligne casse."},
	"rouget": {"name": "Rouget", "art": "un rouget", "kind": "nourriture", "max": 20, "heal": 2,
		"desc": "Rose et doré, deux barbillons sous le menton pour fouiller le sable. Rend un cœur."},
	"girelle": {"name": "Girelle", "art": "une girelle", "kind": "nourriture", "max": 20, "heal": 1,
		"desc": "Un petit poisson du récif peint de toutes les couleurs. Il dort enfoui dans le sable. Rend un demi-cœur."},
	"mulet": {"name": "Mulet", "art": "un mulet", "kind": "nourriture", "max": 20, "heal": 3,
		"desc": "Il broute les algues des pieux, sous les villages, et saute hors de l'eau quand il est content. Rend un cœur et demi."},
	"sar": {"name": "Sar", "art": "un sar", "kind": "nourriture", "max": 20, "heal": 3,
		"desc": "Argenté, rayé de noir, il mord à l'aube et au crépuscule. Rend un cœur et demi."},
	"seiche": {"name": "Seiche", "art": "une seiche", "kind": "nourriture", "max": 10, "heal": 3,
		"desc": "Elle change de couleur quand on la regarde, et crache son encre quand on la sort de l'eau. On la pêche la nuit, à la turlutte. Rend un cœur et demi."},
	"chirurgien": {"name": "Poisson-chirurgien", "art": "un poisson-chirurgien", "kind": "nourriture", "max": 10, "heal": 2,
		"desc": "Bleu vif, une queue jaune, et deux scalpels cachés près de la queue. Attention aux doigts. Rend un cœur."},
	"baliste": {"name": "Baliste", "art": "un baliste", "kind": "nourriture", "max": 10, "heal": 3,
		"desc": "Il défend son trou de récif comme un chien sa niche, et ses dents coupent le fil. Rend un cœur et demi."},
	"rascasse": {"name": "Rascasse", "art": "une rascasse", "kind": "nourriture", "max": 10, "heal": 3,
		"desc": "Rouge, hérissée d'épines, laide à faire peur et délicieuse en soupe. On la pêche la nuit. Rend un cœur et demi."},
	"morue": {"name": "Morue", "art": "une morue", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Le poisson des eaux froides du Nord. À Froidécume, on la sèche sur des claies. Rend deux cœurs."},
	"congre": {"name": "Congre", "art": "un congre", "kind": "nourriture", "max": 5, "heal": 5,
		"desc": "Long comme un homme, gris comme une ombre, il sort de son trou la nuit. Il tire très fort. Rend deux cœurs et demi."},
	"denti": {"name": "Denti", "art": "un denti", "kind": "nourriture", "max": 5, "heal": 5,
		"desc": "Un chasseur du tombant, rose et bleu, aux grandes dents. Il mord à l'aube. Rend deux cœurs et demi."},
	"barracuda": {"name": "Barracuda", "art": "un barracuda", "kind": "nourriture", "max": 5, "heal": 5,
		"desc": "Une flèche d'argent qui sourit avec toutes ses dents. Il chasse ce qui brille. Rend deux cœurs et demi."},
	"bonite": {"name": "Bonite", "art": "une bonite", "kind": "nourriture", "max": 10, "heal": 4,
		"desc": "Une cousine du thon, rayée de bleu, qui chasse en bande au large. Rend deux cœurs."},
	"coryphene": {"name": "Coryphène", "art": "une coryphène", "kind": "nourriture", "max": 5, "heal": 6,
		"desc": "Vert et or, le front haut, elle saute derrière les bateaux au large. Rend trois cœurs."},
	"thon_rouge": {"name": "Thon rouge", "art": "un thon rouge", "kind": "nourriture", "max": 3, "heal": 10,
		"desc": "Le seigneur du large : il peut peser plus qu'un Ondin et tirer une barque. Il faut une canne à gros. Rend cinq cœurs."},
	"espadon": {"name": "Espadon", "art": "un espadon", "kind": "tresor", "max": 2,
		"desc": "Son épée fend la nuit au-dessus des grands fonds. Les pêcheurs de Maréa en parlent à voix basse."},
	"lune_argent": {"name": "Lune d'argent", "art": "une Lune d'argent", "kind": "tresor", "max": 3,
		"desc": "Légendaire. Ronde et plate comme la lune Flux, elle ne monte du tombant que les nuits où les deux lunes brillent. Bigorneau dit qu'elle lui a parlé."},
}
const KIND_LABEL := {"nourriture": "Nourriture", "materiau": "Matériau", "tresor": "Trésor", "arme": "Arme", "outil": "Outil", "canne": "Outil de pêche", "appat": "Appât, leurre", "quete": "Objet de quête", "curiosite": "Curiosité de Cliquetis"}

var main: Node
var xr_mode: bool = false
var opened: bool = false
var slots: Array = []                   # [{id, n}] ; id "" = case vide
var equipped: String = ""
var taken: Dictionary = {}              # objets du monde déjà ramassés (uid -> true)
var pickups: Array = []                 # {uid, id, n, node, pos}
var drop_counter: int = 0
var selected: int = -1
var _icons: Dictionary = {}
var _materials: Dictionary = {}
var _clock: float = 0.0

## Fournis par main.gd
var use_food: Callable                  # (demi-cœurs) -> bool : soigne, false si déjà plein
var drop_point: Callable                # () -> Vector3 : où poser un objet jeté
var use_tool: Callable                  # V54 : (objet) -> bool : un outil qui agit (la plume de Ventaile)
var use_bait: Callable                  # V274 : (objet) -> bool : accrocher (ou décrocher) un appât, un leurre (fishing_v32)
var on_drink: Callable                  # V66 : (objet, soigné) -> bool : vrai si c'est une boisson (bue pour de bon)

# Fenêtre PC
var _layer: CanvasLayer
var _buttons: Array = []
var _counts: Array = []
var _detail_icon: TextureRect
var _detail_name: Label
var _detail_kind: Label
var _detail_desc: Label
var _use_button: Button
var _drop_button: Button
var _equip_label: Label
# Panneau VR
var _vr_panel: Node3D
var _grille: GridContainer
var _grille_cote: float = 108.0
var _grille_cap: int = -1
var _vr_text: Label3D
var _vr_sel: int = 0
var _vr_neutral: bool = true
var _vr_trigger_ready: bool = false
var _vr_labels: Array = []
var carnet: Node                        # V56 : carnet_v56.gd


func setup(main_node: Node, use_xr: bool) -> void:
	main = main_node
	xr_mode = use_xr
	_clear_slots()
	for id in ITEMS:
		var path: String = "res://assets/textures/items/%s.png" % id
		if ResourceLoader.exists(path):
			_icons[id] = load(path)
		elif FileAccess.file_exists(path):
			# (V250 : une image pas encore importée — la copie du casque : lue telle quelle)
			var im: Image = Image.load_from_file(ProjectSettings.globalize_path(path))
			if im != null and not im.is_empty():
				_icons[id] = ImageTexture.create_from_image(im)
	# V56 : le carnet de voyage (inventaire, quêtes, carte, personnages, héros)
	carnet = preload("res://scripts/carnet_v56.gd").new()
	carnet.name = "Carnet_v56"
	add_child(carnet)
	carnet.build(main, self, xr_mode)
	_layer = carnet.layer


func _clear_slots() -> void:
	slots.clear()
	for i in range(SLOT_COUNT):
		slots.append({"id": "", "n": 0})


# =================================================================== données

func count(id: String) -> int:
	var total: int = 0
	for s in slots:
		if s["id"] == id:
			total += int(s["n"])
	return total


## V151 : le nombre de cases ouvertes du sac : il grandit avec le niveau du personnage.
func capacite() -> int:
	var lv: int = 1
	var pr: Node = main.get("progression_v63") if main != null else null
	if pr != null:
		lv = int(pr.level)
	return clampi(SAC_BASE + SAC_PAR_NIVEAU * (lv - 1), SAC_BASE, SLOT_COUNT)


## Les cases ouvertes.
func _ouvertes() -> Array:
	return slots.slice(0, capacite())


func cases_libres() -> int:
	var n: int = 0
	for s in _ouvertes():
		if str(s["id"]) == "":
			n += 1
	return n


## Ajoute n objets ; renvoie combien ont vraiment trouvé place.
func add(id: String, n: int = 1) -> int:
	if not ITEMS.has(id) or n <= 0:
		return 0
	var cap: int = int(ITEMS[id]["max"])
	var left: int = n
	for s in slots:
		if left <= 0:
			break
		if s["id"] == id and int(s["n"]) < cap:
			var put: int = mini(cap - int(s["n"]), left)
			s["n"] = int(s["n"]) + put
			left -= put
	for s in _ouvertes():
		if left <= 0:
			break
		if s["id"] == "":
			var put2: int = mini(cap, left)
			s["id"] = id
			s["n"] = put2
			left -= put2
	if left < n:
		changed.emit()
		_refresh()
	return n - left


## V48 : l'échange tient-il dans le sac ? On simule : d'abord ce qui sort (takes), puis ce
## qui entre (gives), exactement comme add(). Rien n'est modifié.
func can_accept(gives: Array, takes: Array = []) -> bool:
	var sim: Array = []
	for s in _ouvertes():
		sim.append({"id": str(s["id"]), "n": int(s["n"])})
	for t in takes:
		var left: int = int(t[1])
		for s in sim:
			if left <= 0:
				break
			if s["id"] == str(t[0]):
				var k: int = mini(int(s["n"]), left)
				s["n"] = int(s["n"]) - k
				left -= k
				if int(s["n"]) <= 0:
					s["id"] = ""
					s["n"] = 0
	for g in gives:
		var id: String = str(g[0])
		var left2: int = int(g[1])
		if not ITEMS.has(id) or left2 <= 0:
			continue
		var cap: int = int(ITEMS[id]["max"])
		for s in sim:
			if left2 <= 0:
				break
			if s["id"] == id and int(s["n"]) < cap:
				var put: int = mini(cap - int(s["n"]), left2)
				s["n"] = int(s["n"]) + put
				left2 -= put
		for s in sim:
			if left2 <= 0:
				break
			if s["id"] == "":
				var put2: int = mini(cap, left2)
				s["id"] = id
				s["n"] = put2
				left2 -= put2
		if left2 > 0:
			return false
	return true


## V33 : combien d'objets de ce type peuvent encore entrer (piles entamées + cases vides).
func space_for(id: String) -> int:
	if not ITEMS.has(id):
		return 0
	var cap: int = int(ITEMS[id]["max"])
	var room: int = 0
	var have: int = 0
	for s in slots:
		if s["id"] == id:
			room += cap - int(s["n"])
			have += int(s["n"])
		elif s["id"] == "":
			room += cap
	# « max » vaut aussi pour le total des objets uniques (une seule pelle, une seule épée…).
	if cap == 1:
		return 0 if have >= 1 else mini(room, 1)
	return room


## V31 : retire n objets d'un type (dons aux personnages, quêtes). Renvoie le nombre retiré.
func remove(id: String, n: int) -> int:
	var left: int = n
	for i in range(slots.size()):
		if left <= 0:
			break
		if slots[i]["id"] == id:
			var take: int = mini(int(slots[i]["n"]), left)
			left -= take
			remove_from_slot(i, take)
	return n - left


func counts() -> Dictionary:
	var out := {}
	for s in slots:
		if s["id"] != "":
			out[s["id"]] = int(out.get(s["id"], 0)) + int(s["n"])
	return out


func remove_from_slot(i: int, n: int = 1) -> void:
	if i < 0 or i >= slots.size() or slots[i]["id"] == "":
		return
	var id: String = slots[i]["id"]
	slots[i]["n"] = int(slots[i]["n"]) - n
	if int(slots[i]["n"]) <= 0:
		slots[i] = {"id": "", "n": 0}
		if equipped == id and count(id) == 0:
			equip_item("")
	changed.emit()
	_refresh()


## V66 : une boisson (objets_v66.BOISSONS) ?
func is_drink(id: String) -> bool:
	var ob: Variant = main.get("objets_v66") if main != null else null
	return ob != null and (ob.BOISSONS as Dictionary).has(id)


## Utiliser (manger) ou équiper / ranger l'arme selon l'objet.
func use_slot(i: int) -> void:
	if i < 0 or i >= slots.size() or slots[i]["id"] == "":
		return
	var id: String = slots[i]["id"]
	var info: Dictionary = ITEMS[id]
	match str(info["kind"]):
		"nourriture":
			var healed: bool = use_food.is_valid() and bool(use_food.call(int(info.get("heal", 1))))
			# V66 : une boisson se boit même les cœurs pleins (objets_v66 : glouglou, effets)
			var drank: bool = on_drink.is_valid() and bool(on_drink.call(id, healed))
			if healed or drank:
				remove_from_slot(i, 1)
				if not drank:
					_sfx("manger")
					notify.emit(str(info["name"]) + " mangé(e).")
			else:
				_sfx("ui_erreur")
				notify.emit("Vos cœurs sont déjà pleins.")
		"arme", "canne":
			equip_item("" if equipped == id else id)
		"outil":
			if use_tool.is_valid() and bool(use_tool.call(id)):
				return
			if bool(info.get("equip", false)):
				equip_item("" if equipped == id else id)
			else:
				notify.emit(str(info["desc"]))
		"curiosite":
			_sfx("equiper")
			notify.emit(str(info.get("effet", info["desc"])))
		"appat":
			if not (use_bait.is_valid() and bool(use_bait.call(id))):
				notify.emit(str(info["desc"]))
		_:
			notify.emit("Cet objet servira plus tard.")


## V274 : l'appât ou le leurre accroché à la ligne (fishing_v32), « » sinon.
func bait_now() -> String:
	var f: Variant = main.get("fishing_v32") if main != null else null
	return str(f.get("appat")) if f != null else ""


func equip_item(id: String) -> void:
	if id != "" and id != equipped and opened:
		_sfx("equiper")
	equipped = id
	equipped_changed.emit(id)
	if id != "":
		notify.emit(str(ITEMS[id]["name"]) + " en main.")
	_refresh()


func drop_slot(i: int) -> void:
	if i < 0 or i >= slots.size() or slots[i]["id"] == "":
		return
	var id: String = slots[i]["id"]
	var where: Vector3 = drop_point.call() if drop_point.is_valid() else Vector3.ZERO
	remove_from_slot(i, 1)
	drop_counter += 1
	spawn_pickup("jete_%d" % drop_counter, id, 1, where)
	_sfx("jeter")


## V50 : bruitages (via main.sfx).
func _sfx(name: String, at: Variant = null) -> void:
	if main != null and main.has_method("sfx"):
		main.sfx(name, at)


## Le bruit d'un objet ramassé : pièces, gemmes, pierres, bois, ou un bruit d'objet ordinaire.
static func pickup_sound(id: String) -> String:
	if id in ["piece", "piece_or"]:
		return "ramasse_pieces"
	if id in ["rubis", "perle", "eclat_cristal", "obsidienne", "coeur_magma", "rune_golem", "poussiere_fee", "goutte_rosee", "eclat_lune", "flocon_givre", "oeil_horus", "masque_jade", "scarabee"]:
		return "ramasse_gemme"
	if id in ["caillou", "minerai_fer", "fragment_amulette", "petite_cle", "fragment_osiris", "glyphe_jaguar", "glyphe_vent", "glyphe_feu", "glyphe_eau"]:
		return "ramasse_pierre"
	if id in ["baton", "buche"]:
		return "ramasse_bois"
	return "ramasse"


func serialize() -> Dictionary:
	var list: Array = []
	for s in slots:
		list.append([s["id"], int(s["n"])])
	var loose: Array = []
	var kept: Array = []
	for p in pickups:
		var uid: String = str(p["uid"])
		if uid.begins_with("jete_"):
			loose.append([p["id"], int(p["n"]), p["pos"].x, p["pos"].y, p["pos"].z])
		elif not _regen_uids.has(uid) and not uid.begins_with("q56_") and not taken.has(uid):
			# V72 : une récompense posée au sol (sac plein) : elle n'est recréée par personne, on la garde
			kept.append([uid, p["id"], int(p["n"]), p["pos"].x, p["pos"].y, p["pos"].z])
	return {"cases": list, "main": equipped, "ramasses": taken.keys(), "poses": loose, "poses_uid": kept}


func load_data(d: Dictionary) -> void:
	_clear_slots()
	var list: Array = d.get("cases", [])
	for i in range(mini(list.size(), SLOT_COUNT)):
		var e: Array = list[i]
		if e.size() == 2 and ITEMS.has(str(e[0])) and int(e[1]) > 0:
			slots[i] = {"id": str(e[0]), "n": int(e[1])}
	taken.clear()
	for uid in d.get("ramasses", []):
		taken[str(uid)] = true
	_respawn_world()
	for e2 in d.get("poses", []):
		if e2 is Array and e2.size() == 5 and ITEMS.has(str(e2[0])):
			drop_counter += 1
			spawn_pickup("jete_%d" % drop_counter, str(e2[0]), int(e2[1]), Vector3(float(e2[2]), float(e2[3]), float(e2[4])))
	for e3 in d.get("poses_uid", []):
		if e3 is Array and e3.size() == 6 and ITEMS.has(str(e3[1])) and not taken.has(str(e3[0])):
			spawn_pickup(str(e3[0]), str(e3[1]), int(e3[2]), Vector3(float(e3[3]), float(e3[4]), float(e3[5])))
	var eq: String = str(d.get("main", ""))
	equip_item(eq if count(eq) > 0 else "")
	changed.emit()
	_refresh()


func reset() -> void:
	_clear_slots()
	taken.clear()
	_respawn_world()
	equip_item("")


# =================================================================== objets dans le monde

## Placement déterministe : les mêmes objets aux mêmes endroits à chaque partie, ce qui
## permet de mémoriser dans la sauvegarde ceux qui ont déjà été ramassés.
func _world_plan() -> Array:
	var plan: Array = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 2828
	var spots := [
		["pomme", 12, 9.0, 34.0, 1.2, 7.5],
		["baies", 10, 12.0, 46.0, 1.2, 8.0],
		["champignon", 10, 18.0, 52.0, 2.0, 10.0],
		["baton", 12, 8.0, 44.0, 1.0, 9.0],
		["caillou", 12, 8.0, 50.0, 0.4, 7.0],
		["coquillage", 14, 38.0, 62.0, 0.12, 1.4],
	]
	for s in spots:
		var made: int = 0
		var tries: int = 0
		while made < int(s[1]) and tries < 400:
			tries += 1
			var a: float = rng.randf() * TAU
			var r: float = rng.randf_range(float(s[2]), float(s[3]))
			var x: float = cos(a) * r
			var z: float = 4.0 + sin(a) * r
			var y: float = main._height_at(x, z)
			if y < float(s[4]) or y > float(s[5]):
				continue
			if Vector2(x - 9.0, z - 4.0).length() < 6.5 or Vector2(x + 11.0, z - 9.0).length() < 5.5 or Vector2(x, z - 4.0).length() < 2.5:
				continue
			plan.append({"uid": "%s_%d" % [s[0], made], "id": s[0], "n": 1, "x": x, "z": z})
			made += 1
	return plan


func spawn_world() -> void:
	_respawn_world()


## V72 : les objets que le monde recrée tout seul à chaque chargement (le plan de l'île, l'île des
## nains, l'épée de la forge) ; les autres objets posés au sol sont gardés dans la sauvegarde.
var _regen_uids: Dictionary = {}

func _respawn_world() -> void:
	for p in pickups:
		if is_instance_valid(p["node"]):
			p["node"].queue_free()
	pickups.clear()
	_regen_uids.clear()
	_regen_uids["epee_forge"] = true
	if main == null or not main.is_inside_tree():
		return
	var space: PhysicsDirectSpaceState3D = main.get_world_3d().direct_space_state
	for e in _world_plan():
		_regen_uids[str(e["uid"])] = true
		if taken.has(e["uid"]):
			continue
		var x: float = e["x"]
		var z: float = e["z"]
		var h: float = main._height_at(x, z)
		# On pose l'objet sur le sol réel, et seulement si rien d'autre n'est là (rocher, buisson…).
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, h + 8.0, z), Vector3(x, h - 2.0, z), 1))
		if hit.is_empty() or str(hit.collider.name) != "Sol_collision_v11":
			continue
		spawn_pickup(e["uid"], e["id"], int(e["n"]), hit.position)
	# V47 : minerai, obsidienne, champignons de braise et plumes de l'île des nains.
	if main.get("nains_v46") != null and main.nains_v46 != null:
		for e2 in main.nains_v46.pickup_plan():
			_regen_uids[str(e2["uid"])] = true
			if not taken.has(str(e2["uid"])):
				spawn_pickup(str(e2["uid"]), str(e2["id"]), 1, e2["pos"])
	# L'épée d'entraînement repose sur l'établi de la forge.
	if not taken.has("epee_forge") and main.houses_v27 != null:
		var bench: Node3D = main.houses_v27.find_child("Etabli_v27", true, false) as Node3D
		if bench != null:
			spawn_pickup("epee_forge", "epee_bois", 1, bench.global_position + Vector3.UP * 0.46, bench.global_rotation.y)


func spawn_pickup(uid: String, id: String, n: int, pos: Vector3, yaw: float = INF) -> void:
	# V72 : jamais deux fois le même objet (un échange annulé, une sauvegarde rechargée)
	for p0 in pickups:
		if str(p0["uid"]) == uid and is_instance_valid(p0["node"]):
			return
	var node := Node3D.new()
	node.name = "Objet_" + uid
	add_child(node)
	node.global_position = pos
	var model: Node3D = make_model(id)
	if id == "epee_bois":
		model.rotation_degrees = Vector3(0, 0, 90)   # couchée
		model.position.y = 0.03
	node.add_child(model)
	node.rotation.y = yaw if not is_inf(yaw) else float(hash(uid) % 628) / 100.0
	# Petit éclat lumineux pour repérer l'objet dans l'herbe.
	var glint := MeshInstance3D.new()
	glint.name = "Eclat"
	var quad := QuadMesh.new()
	quad.size = Vector2(0.16, 0.16)
	glint.mesh = quad
	glint.material_override = _glint_material()
	glint.position = Vector3(0, 0.22, 0)
	glint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(glint)
	var label := Label3D.new()
	label.name = "Aide_VR"
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 40
	label.pixel_size = 0.0022
	label.outline_size = 10
	label.position = Vector3(0, 0.55, 0)
	label.no_depth_test = true
	label.visible = false
	label.text = "Gâchette : ramasser\n" + str(ITEMS[id]["name"])
	node.add_child(label)
	pickups.append({"uid": uid, "id": id, "n": n, "node": node, "pos": pos})


func _glint_material() -> StandardMaterial3D:
	if _materials.has("glint"):
		return _materials["glint"]
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 1, 0.9, 1))
	grad.set_color(1, Color(1, 1, 0.8, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_texture = tex
	m.albedo_color = Color(1, 1, 1, 0.0)
	_materials["glint"] = m
	return m


func _mat(key: String, color: Color, rough: float = 0.7) -> StandardMaterial3D:
	if _materials.has(key):
		return _materials[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	_materials[key] = m
	return m


func _part(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scl
	parent.add_child(mi)
	return mi


func _sphere(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 16
	s.rings = 10
	return s


func _cyl(r_top: float, r_bottom: float, h: float, seg: int = 12) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = r_top
	c.bottom_radius = r_bottom
	c.height = h
	c.radial_segments = seg
	return c


func _box_mesh(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b


const Armes129 := preload("res://scripts/armes_v129.gd")
const ObjetsNeo250 := preload("res://scripts/neo/objets_neo_v250.gd")
const ObjetsGlaciere252 := preload("res://scripts/planete_v222/objets_glaciere_v252.gd")
const ObjetsCapitale261 := preload("res://scripts/planete_v222/objets_capitale_v261.gd")
const ObjetsMonuments262 := preload("res://scripts/planete_v222/objets_monuments_v262.gd")
const ObjetsCour263 := preload("res://scripts/planete_v222/objets_cour_v263.gd")
const ObjetsPort264 := preload("res://scripts/planete_v222/objets_port_v264.gd")
const ObjetsModeles284 := preload("res://scripts/objets_modeles_v284.gd")
const ObjetsPeche274 := preload("res://scripts/planete_v268/objets_peche.gd")
const ObjetsLagon278 := preload("res://scripts/planete_v268/objets_lagon.gd")
const ObjetsHistoire282 := preload("res://scripts/histoire/objets_histoire_v282.gd")


## Maillage 3D d'un objet (au sol, dans la main ou à la ceinture). Taille réelle, en mètres.
func make_model(id: String) -> Node3D:
	# V129 : les armes ont leurs vrais modèles détaillés (armes_v129.gd)
	if Armes129.has(id):
		return Armes129.build(id)
	var m := Node3D.new()
	m.name = "Modele_" + id
	match id:
		"sceau_sables", "sceau_airain", "sceau_brumes", "sceau_embruns":
			# V63 : un sceau : disque épais de métal, emblème lumineux au milieu
			var base_c: Color = {"sceau_sables": Color(0.85, 0.5, 0.2), "sceau_airain": Color(0.72, 0.52, 0.26), "sceau_brumes": Color(0.78, 0.8, 0.86), "sceau_embruns": Color(0.5, 0.78, 0.78)}[id]
			var glow_c: Color = {"sceau_sables": Color(1.0, 0.6, 0.2), "sceau_airain": Color(1.0, 0.8, 0.35), "sceau_brumes": Color(0.7, 0.8, 1.0), "sceau_embruns": Color(0.35, 0.95, 0.9)}[id]
			var metal := _mat(id + "_metal", base_c, 0.32)
			metal.metallic = 0.9
			var glow := _mat(id + "_glow", glow_c, 0.3)
			glow.emission_enabled = true
			glow.emission = glow_c
			glow.emission_energy_multiplier = 2.2
			_part(m, _cyl(0.1, 0.1, 0.028, 24), metal, Vector3(0, 0.014, 0))
			_part(m, _cyl(0.07, 0.07, 0.032, 24), glow, Vector3(0, 0.014, 0))
			if id == "sceau_airain":
				for k in range(12):
					var a2: float = TAU * k / 12.0
					_part(m, _box_mesh(Vector3(0.03, 0.024, 0.025)), metal, Vector3(cos(a2) * 0.108, 0.014, sin(a2) * 0.108), Vector3(0, -rad_to_deg(a2), 0))
		"lame_coeur":
			# V63 : la lame de cristal du Cœur : garde d'or, lame rouge et or qui luit
			var cristal := _mat("lame_coeur_cristal", Color(1.0, 0.45, 0.2), 0.08)
			cristal.metallic = 0.3
			cristal.emission_enabled = true
			cristal.emission = Color(1.0, 0.42, 0.12)
			cristal.emission_energy_multiplier = 1.8
			var or_m := _mat("lame_coeur_or", Color(1.0, 0.78, 0.35), 0.25)
			or_m.metallic = 1.0
			_part(m, _cyl(0.018, 0.022, 0.2, 8), _mat("lame_coeur_cuir", Color(0.25, 0.12, 0.08), 0.8), Vector3(0, 0.1, 0))
			_part(m, _box_mesh(Vector3(0.22, 0.035, 0.05)), or_m, Vector3(0, 0.21, 0))
			_part(m, _box_mesh(Vector3(0.05, 0.74, 0.016)), cristal, Vector3(0, 0.6, 0))
			_part(m, _cyl(0.0, 0.025, 0.1, 4), cristal, Vector3(0, 1.0, 0), Vector3(0, 45, 0), Vector3(1, 1, 0.32))
			_part(m, _sphere(0.03), or_m, Vector3(0, -0.01, 0))
		"journal_bord":
			_part(m, _box_mesh(Vector3(0.2, 0.04, 0.27)), _mat("cuir_journal", Color(0.36, 0.2, 0.12), 0.7), Vector3(0, 0.02, 0))
			_part(m, _box_mesh(Vector3(0.188, 0.032, 0.258)), _mat("pages_journal", Color(0.92, 0.88, 0.76), 0.9), Vector3(0.008, 0.02, 0))
			_part(m, _box_mesh(Vector3(0.21, 0.012, 0.03)), _mat("fermoir_journal", Color(0.72, 0.56, 0.3), 0.35), Vector3(0, 0.02, 0.06))
		"bague_geante":
			# V142 : l'alliance d'une géante : un anneau d'or posé à plat, un peu de biais (1,3 m de large)
			var or_g := _mat("or_geant", Color(1.0, 0.78, 0.32), 0.22)
			or_g.metallic = 0.95
			for k in range(24):
				var a0: float = TAU * k / 24.0
				var a1: float = TAU * (k + 1) / 24.0
				var c0 := Vector3(cos(a0), 0, sin(a0)) * 0.62
				var c1 := Vector3(cos(a1), 0, sin(a1)) * 0.62
				var mid: Vector3 = (c0 + c1) * 0.5
				var seg: MeshInstance3D = _part(m, _cyl(0.075, 0.075, c0.distance_to(c1) * 1.08, 10), or_g, mid + Vector3(0, 0.09 + mid.x * 0.12, 0))
				seg.basis = Basis.looking_at((c1 - c0).normalized(), Vector3.UP) * Basis(Vector3.RIGHT, -PI * 0.5)
		# V246 : les stands de l'Île Foraine
		"ticket_volcan":
			_part(m, _box_mesh(Vector3(0.12, 0.004, 0.06)), _mat("ticket_volcan", Color(0.98, 0.55, 0.12), 0.8), Vector3(0, 0.003, 0))
			_part(m, _cyl(0.018, 0.026, 0.02, 8), _mat("volcan_ticket", Color(0.45, 0.22, 0.12), 0.8), Vector3(0, 0.012, 0))
		"sifflet_os":
			_part(m, _cyl(0.012, 0.016, 0.11, 8), _mat("os_lot", Color(0.93, 0.89, 0.78), 0.6), Vector3(0, 0.016, 0), Vector3(0, 0, 90))
			_part(m, _sphere(0.02), _mat("os_lot", Color(0.93, 0.89, 0.78), 0.6), Vector3(0.06, 0.016, 0))
		"collier_griffes":
			for k in range(7):
				var a7: float = PI * 0.15 + PI * 0.7 * k / 6.0
				_part(m, _cyl(0.002, 0.009, 0.035, 5), _mat("griffe_bois", Color(0.62, 0.42, 0.22), 0.7), Vector3(cos(a7) * 0.06, 0.01, sin(a7) * 0.06), Vector3(90, 0, -rad_to_deg(a7) - 90))
			_part(m, _cyl(0.065, 0.065, 0.004, 20), _mat("lanière", Color(0.3, 0.18, 0.1), 0.8), Vector3(0, 0.003, 0))
		"peluche_mammouth":
			var pel := _mat("peluche_lot", Color(0.55, 0.36, 0.22), 0.98)
			_part(m, _sphere(0.09), pel, Vector3(0, 0.09, 0), Vector3.ZERO, Vector3(1.3, 1.0, 1.0))
			_part(m, _sphere(0.06), pel, Vector3(0.11, 0.12, 0))
			_part(m, _cyl(0.025, 0.015, 0.09, 8), pel, Vector3(0.16, 0.07, 0), Vector3(0, 0, 20))
			for lx in [-0.05, 0.05]:
				for lz in [-0.04, 0.04]:
					_part(m, _cyl(0.025, 0.025, 0.05, 8), pel, Vector3(lx, 0.025, lz))
			for tz in [-0.03, 0.03]:
				_part(m, _cyl(0.006, 0.01, 0.06, 6), _mat("feutre_blanc", Color(0.96, 0.95, 0.9), 0.9), Vector3(0.15, 0.1, tz), Vector3(0, 0, 70))
		"dent_platre":
			_part(m, _cyl(0.004, 0.03, 0.16, 10), _mat("platre", Color(0.95, 0.92, 0.84), 0.8), Vector3(0, 0.03, 0), Vector3(0, 0, 80))
		"chapeau_parc":
			var noir := _mat("feutre_noir", Color(0.07, 0.06, 0.06), 0.7)
			_part(m, _cyl(0.11, 0.11, 0.01, 20), noir, Vector3(0, 0.005, 0))
			_part(m, _cyl(0.07, 0.07, 0.13, 20), noir, Vector3(0, 0.075, 0))
			_part(m, _cyl(0.072, 0.072, 0.025, 20), _mat("ruban_leopard", Color(0.8, 0.6, 0.3), 0.7), Vector3(0, 0.025, 0))
		"carte_volcan":
			_part(m, _box_mesh(Vector3(0.14, 0.003, 0.09)), _mat("carte_ciel", Color(0.95, 0.62, 0.62), 0.8), Vector3(0, 0.002, 0))
			_part(m, _cyl(0.015, 0.04, 0.003, 8), _mat("carte_volcan", Color(0.35, 0.25, 0.22), 0.8), Vector3(0, 0.004, 0.01))
		"boule_cendres":
			var vb := _mat("verre_boule", Color(0.85, 0.9, 0.95), 0.05)
			vb.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			vb.albedo_color = Color(0.85, 0.9, 0.95, 0.35)
			_part(m, _cyl(0.05, 0.055, 0.03, 14), _mat("socle_boule", Color(0.3, 0.18, 0.1), 0.6), Vector3(0, 0.015, 0))
			_part(m, _cyl(0.008, 0.03, 0.04, 8), _mat("volcan_boule", Color(0.4, 0.26, 0.2), 0.8), Vector3(0, 0.05, 0))
			_part(m, _sphere(0.055), vb, Vector3(0, 0.08, 0))
		"brochette_mammouth":
			_part(m, _cyl(0.004, 0.004, 0.28, 5), _mat("pique", Color(0.75, 0.6, 0.4), 0.8), Vector3(0, 0.03, 0), Vector3(0, 0, 90))
			for k2 in range(4):
				_part(m, _box_mesh(Vector3(0.04, 0.035, 0.04)), _mat("viande_grillee", Color(0.5, 0.22, 0.12), 0.55), Vector3(-0.07 + k2 * 0.045, 0.03, 0), Vector3(k2 * 17, k2 * 31, 0))
		"epi_grille":
			_part(m, _sphere(0.03), _mat("mais_grille", Color(0.95, 0.72, 0.2), 0.5), Vector3(0, 0.03, 0), Vector3(0, 0, 90), Vector3(1, 3.2, 1))
		"galette_grotte":
			_part(m, _cyl(0.07, 0.07, 0.015, 14), _mat("galette_grotte", Color(0.82, 0.6, 0.32), 0.75), Vector3(0, 0.008, 0))
		"barbe_lave":
			_part(m, _cyl(0.004, 0.004, 0.18, 5), _mat("baton_blanc", Color(0.96, 0.95, 0.92), 0.7), Vector3(0, 0.09, 0))
			_part(m, _sphere(0.06), _mat("sucre_rose", Color(1.0, 0.64, 0.8), 0.98), Vector3(0, 0.2, 0), Vector3.ZERO, Vector3(1, 1.2, 1))
		"pomme_amour":
			_part(m, _sphere(0.04), _mat("pomme_amour", Color(0.72, 0.03, 0.05), 0.08), Vector3(0, 0.04, 0))
			_part(m, _cyl(0.004, 0.004, 0.09, 5), _mat("pique", Color(0.75, 0.6, 0.4), 0.8), Vector3(0, 0.11, 0))
		"oeuf_chocolat":
			_part(m, _sphere(0.04), _mat("chocolat", Color(0.3, 0.17, 0.09), 0.32), Vector3(0, 0.05, 0), Vector3.ZERO, Vector3(1, 1.3, 1))
		"sorbet_glacier":
			_part(m, _cyl(0.03, 0.005, 0.08, 10), _mat("cornet", Color(0.85, 0.65, 0.35), 0.8), Vector3(0, 0.04, 0))
			_part(m, _sphere(0.032), _mat("sorbet", Color(0.96, 0.7, 0.42), 0.8), Vector3(0, 0.09, 0))
		"miette_geante":
			_part(m, _sphere(0.28), _mat("croute_geante", Color(0.78, 0.5, 0.22), 0.8), Vector3(0, 0.2, 0), Vector3.ZERO, Vector3(1.3, 0.8, 1))
			_part(m, _sphere(0.2), _mat("mie_geante", Color(0.96, 0.9, 0.74), 0.9), Vector3(0.2, 0.22, 0.05), Vector3.ZERO, Vector3(0.7, 0.8, 0.9))
		"pomme_geante":
			_part(m, _sphere(0.33), _mat("pomme", Color(0.72, 0.08, 0.07), 0.45), Vector3(0, 0.3, 0), Vector3.ZERO, Vector3(1, 0.9, 1))
			_part(m, _cyl(0.025, 0.035, 0.22, 6), _mat("tige", Color(0.3, 0.2, 0.1)), Vector3(0, 0.66, 0), Vector3(0, 0, 12))
			_part(m, _sphere(0.12), _mat("feuille", Color(0.25, 0.5, 0.18)), Vector3(0.1, 0.7, 0), Vector3(0, 0, -30), Vector3(1.4, 0.25, 0.7))
		"haricots_ranch":
			_part(m, _cyl(0.085, 0.07, 0.07, 14), _mat("gamelle", Color(0.5, 0.52, 0.55), 0.35), Vector3(0, 0.035, 0))
			_part(m, _cyl(0.08, 0.08, 0.01, 14), _mat("haricots", Color(0.55, 0.22, 0.12), 0.6), Vector3(0, 0.068, 0))
			_part(m, _box_mesh(Vector3(0.012, 0.012, 0.14)), _mat("cuillere", Color(0.75, 0.75, 0.78), 0.3), Vector3(0.03, 0.09, 0), Vector3(25, 0, 0))
		"salsepareille":
			_part(m, _cyl(0.035, 0.04, 0.14, 12), _mat("verre_brun", Color(0.35, 0.18, 0.08), 0.12), Vector3(0, 0.07, 0))
			_part(m, _cyl(0.015, 0.03, 0.06, 10), _mat("verre_brun", Color(0.35, 0.18, 0.08), 0.12), Vector3(0, 0.17, 0))
			_part(m, _cyl(0.017, 0.017, 0.012, 10), _mat("capsule", Color(0.8, 0.12, 0.1), 0.4), Vector3(0, 0.205, 0))
			_part(m, _cyl(0.041, 0.041, 0.05, 12), _mat("etiquette", Color(0.92, 0.86, 0.68), 0.8), Vector3(0, 0.07, 0))
		"tarte_figue":
			_part(m, _cyl(0.1, 0.09, 0.03, 18), _mat("pate", Color(0.85, 0.62, 0.32), 0.8), Vector3(0, 0.015, 0))
			_part(m, _cyl(0.088, 0.088, 0.008, 18), _mat("figue", Color(0.72, 0.12, 0.28), 0.5), Vector3(0, 0.031, 0))
		"pepite_or":
			var or_p := _mat("pepite", Color(1.0, 0.78, 0.28), 0.3)
			or_p.metallic = 0.95
			_part(m, _sphere(0.035), or_p, Vector3(0, 0.03, 0), Vector3.ZERO, Vector3(1.3, 0.8, 1.0))
			_part(m, _sphere(0.022), or_p, Vector3(0.028, 0.025, 0.01), Vector3.ZERO, Vector3(1.0, 0.9, 1.2))
		"jeton":
			_part(m, _cyl(0.03, 0.03, 0.008, 18), _mat("jeton_rouge", Color(0.72, 0.1, 0.08), 0.5), Vector3(0, 0.004, 0))
			_part(m, _cyl(0.02, 0.02, 0.0085, 18), _mat("jeton_creme", Color(0.94, 0.88, 0.74), 0.5), Vector3(0, 0.0045, 0))
		"de_or":
			var or_d := _mat("de_or", Color(1.0, 0.78, 0.3), 0.28)
			or_d.metallic = 0.9
			_part(m, _box_mesh(Vector3(0.06, 0.06, 0.06)), or_d, Vector3(0, 0.03, 0))
			for k in range(6):
				_part(m, _sphere(0.007), _mat("point_ebene", Color(0.08, 0.05, 0.03), 0.4), Vector3(-0.015 + (k % 2) * 0.03, 0.0605, -0.018 + (k / 2) * 0.018), Vector3.ZERO, Vector3(1, 0.3, 1))
		"chapeau_stetson":
			var feutre := _mat("feutre", Color(0.42, 0.3, 0.18), 0.85)
			_part(m, _cyl(0.17, 0.18, 0.012, 18), feutre, Vector3(0, 0.006, 0))
			_part(m, _cyl(0.08, 0.1, 0.1, 14), feutre, Vector3(0, 0.06, 0))
			_part(m, _cyl(0.102, 0.102, 0.02, 14), _mat("ruban_cuir", Color(0.16, 0.09, 0.05), 0.5), Vector3(0, 0.02, 0))
		"bille_geante":
			var verre := _mat("bille_verre", Color(0.75, 0.88, 0.95), 0.05)
			verre.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			verre.albedo_color = Color(0.75, 0.88, 0.95, 0.6)
			_part(m, _sphere(0.2), verre, Vector3(0, 0.2, 0))
			_part(m, _sphere(0.12), _mat("bille_spirale", Color(0.15, 0.38, 0.85), 0.2), Vector3(0, 0.2, 0), Vector3(0, 0, 30), Vector3(1.2, 0.3, 0.9))
		"pomme":
			_part(m, _sphere(0.075), _mat("pomme", Color(0.72, 0.08, 0.07), 0.45), Vector3(0, 0.07, 0), Vector3.ZERO, Vector3(1, 0.9, 1))
			_part(m, _cyl(0.006, 0.008, 0.05, 6), _mat("tige", Color(0.3, 0.2, 0.1)), Vector3(0, 0.15, 0), Vector3(0, 0, 12))
			_part(m, _sphere(0.03), _mat("feuille", Color(0.25, 0.5, 0.18)), Vector3(0.025, 0.16, 0), Vector3(0, 0, -30), Vector3(1.4, 0.25, 0.7))
		"champignon":
			_part(m, _cyl(0.025, 0.032, 0.1, 10), _mat("pied", Color(0.9, 0.86, 0.78)), Vector3(0, 0.05, 0))
			_part(m, _sphere(0.075), _mat("chapeau", Color(0.55, 0.26, 0.12), 0.6), Vector3(0, 0.1, 0), Vector3.ZERO, Vector3(1, 0.55, 1))
		"champignon_lune":
			# V62 : le champignon des mares de Ramure, qui luit (bleu pâle)
			var lune := _mat("chapeau_lune", Color(0.62, 0.78, 0.95), 0.4)
			lune.emission_enabled = true
			lune.emission = Color(0.45, 0.7, 1.0)
			lune.emission_energy_multiplier = 1.6
			_part(m, _cyl(0.02, 0.026, 0.12, 10), _mat("pied_lune", Color(0.88, 0.9, 0.95)), Vector3(0, 0.06, 0))
			_part(m, _sphere(0.065), lune, Vector3(0, 0.12, 0), Vector3.ZERO, Vector3(1, 0.5, 1))
			_part(m, _cyl(0.012, 0.016, 0.07, 8), _mat("pied_lune", Color(0.88, 0.9, 0.95)), Vector3(0.06, 0.035, 0.02))
			_part(m, _sphere(0.035), lune, Vector3(0.06, 0.07, 0.02), Vector3.ZERO, Vector3(1, 0.5, 1))
		"baies":
			for k in range(7):
				var a: float = k * 0.9
				_part(m, _sphere(0.022), _mat("baie", Color(0.22, 0.1, 0.38), 0.35), Vector3(cos(a) * 0.04 * (k % 3), 0.025 + (k % 2) * 0.03, sin(a) * 0.04 * (k % 3)))
			_part(m, _sphere(0.04), _mat("feuille", Color(0.25, 0.5, 0.18)), Vector3(0, 0.02, 0.04), Vector3.ZERO, Vector3(1.5, 0.2, 1))
		"baton":
			_part(m, _cyl(0.018, 0.024, 0.7, 8), _mat("bois_brut", Color(0.42, 0.28, 0.16), 0.9), Vector3(0, 0.024, 0), Vector3(0, 0, 90))
			_part(m, _cyl(0.008, 0.012, 0.18, 6), _mat("bois_brut", Color(0.42, 0.28, 0.16), 0.9), Vector3(0.12, 0.05, 0.04), Vector3(40, 0, 70))
		"caillou":
			_part(m, _sphere(0.09), _mat("caillou", Color(0.5, 0.5, 0.48), 0.95), Vector3(0, 0.05, 0), Vector3(0, 0, 8), Vector3(1.2, 0.65, 0.9))
		"coquillage":
			_part(m, _sphere(0.07), _mat("nacre", Color(0.93, 0.8, 0.74), 0.3), Vector3(0, 0.02, 0), Vector3.ZERO, Vector3(1, 0.3, 0.9))
			for k in range(5):
				_part(m, _box_mesh(Vector3(0.006, 0.006, 0.12)), _mat("strie", Color(0.8, 0.6, 0.55)), Vector3(-0.04 + k * 0.02, 0.04, 0), Vector3(0, (k - 2) * 12, 0))
		"piece":
			_part(m, _cyl(0.035, 0.035, 0.008, 16), _mat("cuivre", Color(0.78, 0.5, 0.25), 0.3), Vector3(0, 0.004, 0))
		"canne_peche":
			# Construite le long de +Y : poignée en bas, scion vers le haut (2 m).
			var cork := _mat("liege", Color(0.72, 0.58, 0.4), 0.9)
			var rod := _mat("canne", Color(0.32, 0.2, 0.1), 0.45)
			_part(m, _cyl(0.018, 0.02, 0.32, 10), cork, Vector3(0, 0.0, 0))
			_part(m, _cyl(0.006, 0.014, 1.75, 8), rod, Vector3(0, 1.03, 0))
			_part(m, _cyl(0.035, 0.035, 0.03, 14), _mat("moulinet", Color(0.6, 0.6, 0.64), 0.3), Vector3(0.035, 0.12, 0), Vector3(0, 0, 90))
			for k in range(4):
				_part(m, _cyl(0.008, 0.008, 0.004, 8), _mat("anneau", Color(0.8, 0.8, 0.82), 0.2), Vector3(0.012, 0.5 + k * 0.38, 0), Vector3(0, 0, 90))
			var tip := Marker3D.new()
			tip.name = "Pointe"
			tip.position = Vector3(0, 1.9, 0)
			m.add_child(tip)
		"vieille_botte":
			_part(m, _box_mesh(Vector3(0.1, 0.26, 0.12)), _mat("cuir", Color(0.36, 0.24, 0.14), 0.9), Vector3(0, 0.13, 0))
			_part(m, _box_mesh(Vector3(0.1, 0.08, 0.24)), _mat("cuir", Color(0.36, 0.24, 0.14), 0.9), Vector3(0, 0.04, 0.06))
		"sardine", "maquereau", "dorade", "bar", "poisson_perroquet", "merou", "poisson_lune":
			_fish_model(m, id)
		"boussole":
			_part(m, _cyl(0.05, 0.05, 0.022, 20), _mat("laiton", Color(0.72, 0.56, 0.24), 0.25), Vector3(0, 0.011, 0))
			_part(m, _cyl(0.042, 0.042, 0.004, 20), _mat("cadran", Color(0.92, 0.88, 0.78), 0.5), Vector3(0, 0.023, 0))
			_part(m, _box_mesh(Vector3(0.006, 0.003, 0.07)), _mat("aiguille", Color(0.75, 0.1, 0.08), 0.4), Vector3(0, 0.027, 0), Vector3(0, 30, 0))
		"pelle":
			# Le long de +Y : poignée en T en bas (dans la main), fer en haut.
			var handle := _mat("manche", Color(0.5, 0.34, 0.2), 0.75)
			var iron := _mat("fer", Color(0.3, 0.31, 0.33), 0.55)
			iron.metallic = 0.4
			_part(m, _box_mesh(Vector3(0.13, 0.03, 0.03)), handle, Vector3(0, -0.06, 0))
			_part(m, _cyl(0.016, 0.018, 0.95, 8), handle, Vector3(0, 0.42, 0))
			_part(m, _cyl(0.024, 0.02, 0.1, 8), iron, Vector3(0, 0.93, 0))
			_part(m, _box_mesh(Vector3(0.21, 0.24, 0.012)), iron, Vector3(0, 1.08, 0.01), Vector3(-8, 0, 0))
			_part(m, _box_mesh(Vector3(0.15, 0.06, 0.012)), iron, Vector3(0, 1.215, 0.03), Vector3(-8, 0, 0))
			_tip(m, 1.2)
		"pinceau":
			# V101 : le Pinceau de l'île, le long de +Y : le manche (dans la main), la virole, les soies
			var manche := _mat("pinceau_manche", Color(0.42, 0.24, 0.12), 0.35)
			var virole := _mat("pinceau_virole", Color(0.86, 0.7, 0.36), 0.25)
			virole.metallic = 0.9
			_part(m, _cyl(0.012, 0.016, 0.42, 10), manche, Vector3(0, 0.16, 0))
			_part(m, _cyl(0.019, 0.016, 0.07, 10), virole, Vector3(0, 0.4, 0))
			_part(m, _cyl(0.024, 0.019, 0.07, 10), _mat("pinceau_soies", Color(0.9, 0.84, 0.7), 0.9), Vector3(0, 0.47, 0))
			_part(m, _cyl(0.004, 0.024, 0.05, 10), _mat("pinceau_bout", Color(0.2, 0.45, 0.85), 0.4), Vector3(0, 0.53, 0))
			_tip(m, 0.55)
		"pot_bleu", "pot_vert", "pot_rouge", "pot_jaune", "pot_brun", "pot_violet", "pot_orange", "pot_turquoise", "pot_rose":
			# V101 : un pot de peinture en fer-blanc, sa couleur qui déborde un peu, son numéro
			var cols := {"pot_bleu": Color(0.16, 0.38, 0.78), "pot_vert": Color(0.2, 0.55, 0.22), "pot_rouge": Color(0.84, 0.13, 0.11), "pot_jaune": Color(0.98, 0.82, 0.18),
				"pot_brun": Color(0.5, 0.31, 0.16), "pot_violet": Color(0.5, 0.27, 0.66), "pot_orange": Color(0.97, 0.52, 0.12), "pot_turquoise": Color(0.14, 0.68, 0.68), "pot_rose": Color(0.95, 0.5, 0.66)}
			var tin := _mat("fer_blanc", Color(0.78, 0.79, 0.8), 0.35)
			tin.metallic = 0.85
			var paint := _mat(id + "_peinture", cols[id], 0.15)
			_part(m, _cyl(0.07, 0.07, 0.13, 18), tin, Vector3(0, 0.065, 0))
			_part(m, _cyl(0.072, 0.072, 0.012, 18), tin, Vector3(0, 0.128, 0))
			_part(m, _cyl(0.066, 0.066, 0.006, 18), paint, Vector3(0, 0.133, 0))
			_part(m, _cyl(0.0715, 0.0715, 0.05, 18), _mat("pot_etiquette", Color(0.95, 0.93, 0.86), 0.9), Vector3(0, 0.06, 0))
			_part(m, _box_mesh(Vector3(0.03, 0.04, 0.006)), paint, Vector3(0.0, 0.095, 0.07), Vector3(0, 0, 8))
			_part(m, _cyl(0.003, 0.003, 0.15, 6), _mat("anse", Color(0.6, 0.6, 0.62), 0.4), Vector3(0, 0.17, 0), Vector3(0, 0, 90))
		"hache":
			var haft := _mat("manche_hache", Color(0.56, 0.38, 0.22), 0.7)
			var head := _mat("fer_hache", Color(0.4, 0.42, 0.45), 0.3)
			head.metallic = 0.8
			_part(m, _cyl(0.017, 0.021, 0.72, 8), haft, Vector3(0, 0.3, 0))
			_part(m, _cyl(0.024, 0.024, 0.09, 8), _mat("cuir", Color(0.36, 0.24, 0.14), 0.9), Vector3(0, 0.0, 0))
			_part(m, _box_mesh(Vector3(0.05, 0.07, 0.05)), head, Vector3(0, 0.62, 0))
			_part(m, _box_mesh(Vector3(0.012, 0.13, 0.17)), head, Vector3(0, 0.62, 0.1))
			_part(m, _box_mesh(Vector3(0.008, 0.17, 0.02)), _mat("fil_hache", Color(0.8, 0.82, 0.85), 0.15), Vector3(0, 0.62, 0.19))
			_tip(m, 0.66, 0.19)
		"epee":
			var steel := _mat("acier", Color(0.78, 0.8, 0.83), 0.18)
			steel.metallic = 0.9
			var brass := _mat("laiton", Color(0.72, 0.56, 0.24), 0.25)
			brass.metallic = 0.8
			_part(m, _cyl(0.015, 0.017, 0.15, 8), _mat("cuir", Color(0.36, 0.24, 0.14), 0.9), Vector3(0, 0.0, 0))
			_part(m, _box_mesh(Vector3(0.2, 0.025, 0.04)), brass, Vector3(0, 0.09, 0))
			_part(m, _box_mesh(Vector3(0.045, 0.7, 0.008)), steel, Vector3(0, 0.45, 0))
			_part(m, _box_mesh(Vector3(0.032, 0.032, 0.008)), steel, Vector3(0, 0.8, 0), Vector3(0, 0, 45))
			_part(m, _sphere(0.022), brass, Vector3(0, -0.09, 0))
			_tip(m, 0.8)
		"buche":
			var bark := _mat("ecorce_buche", Color(0.4, 0.27, 0.16), 0.95)
			_part(m, _cyl(0.09, 0.1, 0.45, 12), bark, Vector3(0, 0.1, 0), Vector3(0, 0, 90))
			for sx in [-1.0, 1.0]:
				_part(m, _cyl(0.085, 0.085, 0.01, 12), _mat("tranche", Color(0.82, 0.66, 0.44), 0.8), Vector3(sx * 0.226, 0.1, 0), Vector3(0, 0, 90))
		"noix_coco":
			_part(m, _sphere(0.08), _mat("coco", Color(0.38, 0.25, 0.14), 0.95), Vector3(0, 0.075, 0), Vector3.ZERO, Vector3(1, 0.92, 1))
		"miel":
			_part(m, _sphere(0.07), _mat("pot", Color(0.62, 0.36, 0.18), 0.6), Vector3(0, 0.07, 0), Vector3.ZERO, Vector3(1, 1.1, 1))
			_part(m, _cyl(0.05, 0.05, 0.03, 12), _mat("tissu", Color(0.86, 0.78, 0.58), 0.9), Vector3(0, 0.15, 0))
		"perle":
			_part(m, _sphere(0.025), _mat("nacre_perle", Color(0.96, 0.94, 0.92), 0.15), Vector3(0, 0.025, 0))
		"bague":
			_part(m, _cyl(0.03, 0.03, 0.012, 16), _mat("argent", Color(0.82, 0.84, 0.88), 0.2), Vector3(0, 0.006, 0))
			_part(m, _sphere(0.012), _mat("saphir", Color(0.2, 0.5, 0.85), 0.1), Vector3(0, 0.03, 0))
		"rubis":
			_part(m, _cyl(0.0, 0.035, 0.05, 6), _mat("rubis", Color(0.75, 0.05, 0.12), 0.1), Vector3(0, 0.025, 0))
			_part(m, _cyl(0.035, 0.0, 0.025, 6), _mat("rubis", Color(0.75, 0.05, 0.12), 0.1), Vector3(0, 0.0625, 0))
		"piece_or":
			_part(m, _cyl(0.04, 0.04, 0.01, 16), _mat("or", Color(0.95, 0.75, 0.2), 0.25), Vector3(0, 0.005, 0))
		"fragment_amulette":
			_part(m, _cyl(0.07, 0.07, 0.012, 3), _mat("jade", Color(0.25, 0.62, 0.42), 0.25), Vector3(0, 0.006, 0))
		"fleur_lune":
			_part(m, _cyl(0.004, 0.005, 0.12, 6), _mat("tige_fleur", Color(0.3, 0.55, 0.3)), Vector3(0, 0.06, 0))
			for k in range(6):
				var a: float = TAU * k / 6.0
				_part(m, _sphere(0.025), _mat("petale_lune", Color(0.92, 0.95, 1.0), 0.3), Vector3(cos(a) * 0.03, 0.125, sin(a) * 0.03), Vector3.ZERO, Vector3(1.0, 0.4, 1.0))
		"graine_or":
			_part(m, _sphere(0.03), _mat("or", Color(0.95, 0.75, 0.2), 0.25), Vector3(0, 0.03, 0), Vector3.ZERO, Vector3(0.8, 1.2, 0.8))
		"fiole_vide", "eau_source":
			_part(m, _sphere(0.045), _mat("verre", Color(0.75, 0.88, 0.95), 0.1), Vector3(0, 0.045, 0))
			_part(m, _cyl(0.012, 0.012, 0.05, 8), _mat("verre", Color(0.75, 0.88, 0.95), 0.1), Vector3(0, 0.1, 0))
		"boussole_elfique":
			_part(m, _cyl(0.045, 0.045, 0.015, 20), _mat("argent", Color(0.82, 0.84, 0.88), 0.2), Vector3(0, 0.008, 0))
		"goutte_rosee":
			_part(m, _sphere(0.035), _mat("rosee", Color(0.75, 0.95, 1.0), 0.05), Vector3(0, 0.035, 0), Vector3.ZERO, Vector3(1.0, 1.2, 1.0))
		"baguette_fee":
			_part(m, _cyl(0.006, 0.009, 0.32, 8), _mat("sureau", Color(0.75, 0.6, 0.4), 0.7), Vector3(0, 0.16, 0))
			_part(m, _sphere(0.03), _mat("etoile_fee", Color(1.0, 0.9, 0.6), 0.1), Vector3(0, 0.34, 0))
		"eclat_cristal":
			_part(m, _cyl(0.0, 0.03, 0.08, 6), _mat("cristal_rose", Color(0.9, 0.55, 0.9), 0.1), Vector3(0, 0.04, 0))
		"minerai_fer":
			_part(m, _sphere(0.05), _mat("roche_fer", Color(0.42, 0.38, 0.36), 0.9), Vector3(0, 0.04, 0), Vector3.ZERO, Vector3(1.2, 0.8, 1.0))
			for k in 4:
				_part(m, _sphere(0.014), _mat("rouille", Color(0.72, 0.36, 0.2), 0.6), Vector3(cos(k * 1.6) * 0.04, 0.06, sin(k * 1.6) * 0.035))
		"obsidienne":
			var obs := _mat("obsidienne", Color(0.08, 0.07, 0.11), 0.05)
			obs.metallic = 0.3
			_part(m, _cyl(0.0, 0.035, 0.11, 5), obs, Vector3(0, 0.055, 0), Vector3(8, 20, 5))
		"champignon_braise":
			_part(m, _cyl(0.012, 0.016, 0.06, 8), _mat("pied_braise", Color(0.35, 0.25, 0.22), 0.8), Vector3(0, 0.03, 0))
			var cap := _mat("braise_champi", Color(0.95, 0.35, 0.12), 0.5)
			cap.emission_enabled = true
			cap.emission = Color(1.0, 0.4, 0.1)
			cap.emission_energy_multiplier = 0.8
			_part(m, _sphere(0.045), cap, Vector3(0, 0.065, 0), Vector3.ZERO, Vector3(1.0, 0.55, 1.0))
		"plume_corbeau":
			_part(m, _box_mesh(Vector3(0.04, 0.004, 0.22)), _mat("plume", Color(0.06, 0.06, 0.09), 0.4), Vector3(0, 0.004, 0), Vector3(0, 25, 0))
		"coeur_magma":
			var lava := _mat("magma", Color(1.0, 0.45, 0.1), 0.4)
			lava.emission_enabled = true
			lava.emission = Color(1.0, 0.45, 0.1)
			lava.emission_energy_multiplier = 2.0
			_part(m, _sphere(0.045), lava, Vector3(0, 0.045, 0))
		"rune_golem":
			_part(m, _box_mesh(Vector3(0.1, 0.03, 0.13)), _mat("pierre_golem", Color(0.55, 0.53, 0.5), 0.9), Vector3(0, 0.015, 0))
			var rn := _mat("rune_bleue", Color(0.35, 0.8, 1.0), 0.3)
			rn.emission_enabled = true
			rn.emission = Color(0.35, 0.8, 1.0)
			rn.emission_energy_multiplier = 2.0
			_part(m, _box_mesh(Vector3(0.012, 0.004, 0.09)), rn, Vector3(0, 0.032, 0))
		"epee_nuees":
			var steel3 := _mat("acier_nuees", Color(0.82, 0.86, 0.94), 0.12)
			steel3.metallic = 0.95
			var gold3 := _mat("or_nuees", Color(0.95, 0.78, 0.35), 0.2)
			gold3.metallic = 0.9
			var bolt := _mat("eclair_nuees", Color(0.55, 0.8, 1.0), 0.1)
			bolt.emission_enabled = true
			bolt.emission = Color(0.45, 0.75, 1.0)
			bolt.emission_energy_multiplier = 2.5
			_part(m, _cyl(0.016, 0.018, 0.17, 8), _mat("cuir_bleu", Color(0.12, 0.16, 0.38), 0.85), Vector3(0, 0.0, 0))
			_part(m, _box_mesh(Vector3(0.26, 0.03, 0.045)), gold3, Vector3(0, 0.1, 0))
			_part(m, _box_mesh(Vector3(0.05, 0.86, 0.008)), steel3, Vector3(0, 0.55, 0))
			_part(m, _box_mesh(Vector3(0.012, 0.8, 0.01)), bolt, Vector3(0, 0.55, 0))
			_part(m, _box_mesh(Vector3(0.036, 0.036, 0.008)), steel3, Vector3(0, 0.98, 0), Vector3(0, 0, 45))
			_part(m, _sphere(0.025), _mat("saphir", Color(0.2, 0.5, 0.85), 0.1), Vector3(0, -0.1, 0))
			_tip(m, 0.98)
		"couronne_nuees":
			var gold4 := _mat("or_blanc", Color(0.95, 0.88, 0.62), 0.2)
			gold4.metallic = 0.9
			_part(m, _cyl(0.09, 0.09, 0.06, 20), gold4, Vector3(0, 0.03, 0))
			for k in range(5):
				var a4: float = TAU * k / 5.0
				_part(m, _cyl(0.0, 0.018, 0.06, 6), gold4, Vector3(cos(a4) * 0.085, 0.09, sin(a4) * 0.085))
				_part(m, _sphere(0.012), _mat("perle_nuage", Color(0.95, 0.96, 1.0), 0.1), Vector3(cos(a4) * 0.085, 0.125, sin(a4) * 0.085))
		"cristal_levant", "cristal_couchant":
			var cc := _mat(id, Color(1.0, 0.75, 0.35) if id == "cristal_levant" else Color(0.45, 0.65, 1.0), 0.1)
			cc.emission_enabled = true
			cc.emission = cc.albedo_color
			cc.emission_energy_multiplier = 1.8
			_part(m, _cyl(0.0, 0.04, 0.09, 6), cc, Vector3(0, 0.045, 0))
			_part(m, _cyl(0.04, 0.0, 0.05, 6), cc, Vector3(0, 0.115, 0))
		"masque_plongee":
			var rub := _mat("caoutchouc", Color(0.08, 0.09, 0.1), 0.6)
			var brass := _mat("laiton", Color(0.78, 0.6, 0.28), 0.3)
			brass.metallic = 0.9
			_part(m, _box_mesh(Vector3(0.2, 0.08, 0.05)), rub, Vector3(0, 0.04, 0))
			for sx in [-1.0, 1.0]:
				_part(m, _cyl(0.042, 0.042, 0.03, 16), brass, Vector3(sx * 0.05, 0.045, 0.02), Vector3(90, 0, 0))
				_part(m, _cyl(0.034, 0.034, 0.032, 16), _mat("verre_masque", Color(0.55, 0.85, 1.0), 0.05), Vector3(sx * 0.05, 0.045, 0.024), Vector3(90, 0, 0))
		"palmes_atlante":
			for sx in [-1.0, 1.0]:
				_part(m, _box_mesh(Vector3(0.11, 0.02, 0.36)), _mat("palme", Color(0.2, 0.55, 0.6), 0.5), Vector3(sx * 0.07, 0.01, 0.05))
				_part(m, _box_mesh(Vector3(0.09, 0.06, 0.12)), _mat("chausson", Color(0.1, 0.25, 0.3), 0.7), Vector3(sx * 0.07, 0.04, -0.09))
		"perle_lumiere":
			var pl := _mat("perle_lumiere", Color(0.95, 0.97, 1.0), 0.1)
			pl.emission_enabled = true
			pl.emission = Color(0.6, 0.95, 1.0)
			pl.emission_energy_multiplier = 1.8
			_part(m, _sphere(0.05), pl, Vector3(0, 0.05, 0))
		"trident_marees":
			var gold5 := _mat("or_atlante", Color(0.94, 0.76, 0.36), 0.25)
			gold5.metallic = 0.92
			var gem5 := _mat("pierre_mer", Color(0.35, 0.9, 1.0), 0.1)
			gem5.emission_enabled = true
			gem5.emission = Color(0.35, 0.9, 1.0)
			gem5.emission_energy_multiplier = 1.6
			_part(m, _cyl(0.016, 0.018, 1.1, 8), gold5, Vector3(0, 0.35, 0))
			_part(m, _box_mesh(Vector3(0.22, 0.03, 0.03)), gold5, Vector3(0, 0.9, 0))
			for t5 in [-1.0, 0.0, 1.0]:
				var hh5: float = 0.24 if t5 == 0.0 else 0.18
				_part(m, _cyl(0.01, 0.013, hh5, 6), gold5, Vector3(t5 * 0.1, 0.9 + hh5 * 0.5, 0))
				_part(m, _cyl(0.0, 0.026, 0.07, 6), gold5, Vector3(t5 * 0.1, 0.9 + hh5 + 0.035, 0))
			_part(m, _sphere(0.03), gem5, Vector3(0, 0.84, 0))
			_tip(m, 1.18)
		"dent_requin":
			_part(m, _cyl(0.0, 0.03, 0.06, 3), _mat("dent", Color(0.95, 0.93, 0.86), 0.4), Vector3(0, 0.03, 0))
		"galette_algue":
			_part(m, _cyl(0.06, 0.06, 0.02, 14), _mat("galette_algue", Color(0.3, 0.38, 0.16), 0.9), Vector3(0, 0.01, 0))
		"champignon_magique":
			var cap6 := _mat("chapeau_fee", Color(0.42, 0.3, 0.85), 0.4)
			cap6.emission_enabled = true
			cap6.emission = Color(0.35, 0.25, 0.9)
			cap6.emission_energy_multiplier = 0.8
			var dot6 := _mat("point_fee", Color(0.8, 0.95, 1.0), 0.2)
			dot6.emission_enabled = true
			dot6.emission = Color(0.65, 0.95, 1.0)
			dot6.emission_energy_multiplier = 3.0
			_part(m, _cyl(0.022, 0.03, 0.1, 10), _mat("pied_fee", Color(0.92, 0.93, 0.98)), Vector3(0, 0.05, 0))
			_part(m, _sphere(0.075), cap6, Vector3(0, 0.1, 0), Vector3.ZERO, Vector3(1, 0.55, 1))
			for k6 in range(6):
				var a6: float = TAU * k6 / 6.0
				_part(m, _sphere(0.012), dot6, Vector3(cos(a6) * 0.05, 0.13, sin(a6) * 0.05))
			_part(m, _sphere(0.014), dot6, Vector3(0, 0.142, 0))
		"graine_yggdrasil":
			var seed7 := _mat("graine_ygg", Color(0.85, 0.6, 0.25), 0.35)
			seed7.emission_enabled = true
			seed7.emission = Color(1.0, 0.75, 0.3)
			seed7.emission_energy_multiplier = 1.2
			_part(m, _sphere(0.05), seed7, Vector3(0, 0.06, 0), Vector3.ZERO, Vector3(0.8, 1.2, 0.8))
			_part(m, _sphere(0.02), _mat("germe_ygg", Color(0.4, 0.7, 0.25), 0.5), Vector3(0.01, 0.12, 0), Vector3(0, 0, -30), Vector3(1.4, 0.4, 0.8))
		"plume_ventaile":
			_part(m, _box_mesh(Vector3(0.06, 0.004, 0.32)), _mat("plume_or", Color(0.55, 0.4, 0.2), 0.6), Vector3(0, 0.004, 0), Vector3(0, 25, 0))
		"parachute":
			# V201 : le sac du parachute, couché sur le dos
			var sac: Node3D = load("res://scripts/parachute_v201.gd")._sac()
			sac.rotation_degrees = Vector3(-90, 0, 0)
			sac.position.y = 0.08
			m.add_child(sac)
		"selle_aigle":
			_part(m, _box_mesh(Vector3(0.42, 0.08, 0.5)), _mat("cuir", Color(0.36, 0.24, 0.14), 0.9), Vector3(0, 0.04, 0))
			_part(m, _sphere(0.06), _mat("cuir_fonce", Color(0.22, 0.13, 0.07), 0.8), Vector3(0, 0.1, -0.2))
		"epee_naine":
			var steel2 := _mat("acier_nain", Color(0.72, 0.74, 0.78), 0.15)
			steel2.metallic = 0.9
			var gold := _mat("or_nain", Color(0.9, 0.7, 0.25), 0.25)
			gold.metallic = 0.9
			_part(m, _cyl(0.018, 0.02, 0.14, 8), _mat("cuir", Color(0.36, 0.24, 0.14), 0.9), Vector3(0, 0.0, 0))
			_part(m, _box_mesh(Vector3(0.24, 0.035, 0.05)), gold, Vector3(0, 0.09, 0))
			_part(m, _box_mesh(Vector3(0.075, 0.55, 0.012)), steel2, Vector3(0, 0.38, 0))
			_part(m, _box_mesh(Vector3(0.053, 0.053, 0.012)), steel2, Vector3(0, 0.655, 0), Vector3(0, 0, 45))
			_part(m, _sphere(0.028), _mat("rubis_pommeau", Color(0.85, 0.1, 0.1), 0.1), Vector3(0, -0.09, 0))
			_tip(m, 0.67)
		"ragout_nain":
			_part(m, _cyl(0.07, 0.05, 0.05, 14), _mat("bol", Color(0.4, 0.27, 0.17), 0.8), Vector3(0, 0.025, 0))
			_part(m, _cyl(0.064, 0.064, 0.01, 14), _mat("ragout", Color(0.6, 0.3, 0.15), 0.6), Vector3(0, 0.048, 0))
		"fromage_chevre":
			_part(m, _cyl(0.06, 0.065, 0.05, 16), _mat("fromage", Color(0.95, 0.92, 0.8), 0.8), Vector3(0, 0.025, 0))
		"biere_naine":
			_part(m, _cyl(0.04, 0.04, 0.1, 12), _mat("chope", Color(0.5, 0.33, 0.18), 0.7), Vector3(0, 0.05, 0))
			_part(m, _cyl(0.042, 0.042, 0.02, 12), _mat("mousse", Color(0.98, 0.96, 0.9), 0.9), Vector3(0, 0.105, 0))
		"carte_naine":
			_part(m, _box_mesh(Vector3(0.2, 0.006, 0.14)), _mat("parchemin", Color(0.86, 0.76, 0.56), 0.9), Vector3(0, 0.003, 0))
			_part(m, _cyl(0.012, 0.012, 0.15, 8), _mat("parchemin", Color(0.86, 0.76, 0.56), 0.9), Vector3(-0.1, 0.012, 0), Vector3(90, 0, 0))
			_part(m, _cyl(0.012, 0.012, 0.15, 8), _mat("parchemin", Color(0.86, 0.76, 0.56), 0.9), Vector3(0.1, 0.012, 0), Vector3(90, 0, 0))
			_part(m, _sphere(0.015), _mat("cire_rouge", Color(0.7, 0.1, 0.08), 0.4), Vector3(0.04, 0.01, 0.03), Vector3.ZERO, Vector3(1, 0.4, 1))
		"nectar_fee":
			_part(m, _sphere(0.04), _mat("verre_nectar", Color(1.0, 0.8, 0.3), 0.1), Vector3(0, 0.04, 0))
			_part(m, _cyl(0.012, 0.012, 0.04, 8), _mat("verre", Color(0.75, 0.88, 0.95), 0.1), Vector3(0, 0.09, 0))
		"lanterne_fee":
			_part(m, _cyl(0.035, 0.04, 0.012, 12), _mat("argent", Color(0.82, 0.84, 0.88), 0.2), Vector3(0, 0.006, 0))
			_part(m, _sphere(0.035), _mat("verre_fee", Color(0.85, 1.0, 0.7), 0.1), Vector3(0, 0.045, 0), Vector3.ZERO, Vector3(1.0, 1.2, 1.0))
			_part(m, _cyl(0.0, 0.04, 0.03, 12), _mat("argent", Color(0.82, 0.84, 0.88), 0.2), Vector3(0, 0.095, 0))
		"poussiere_fee":
			_part(m, _sphere(0.04), _mat("bourse", Color(0.55, 0.35, 0.6), 0.9), Vector3(0, 0.035, 0), Vector3.ZERO, Vector3(1.0, 0.9, 1.0))
			_part(m, _sphere(0.012), _mat("paillette", Color(1.0, 0.85, 0.95), 0.1), Vector3(0, 0.075, 0))
		"potion_seve":
			_part(m, _sphere(0.045), _mat("verre_seve", Color(0.3, 0.75, 0.4), 0.1), Vector3(0, 0.045, 0))
			_part(m, _cyl(0.012, 0.012, 0.05, 8), _mat("verre", Color(0.75, 0.88, 0.95), 0.1), Vector3(0, 0.1, 0))
			_part(m, _cyl(0.014, 0.014, 0.02, 8), _mat("bouchon", Color(0.5, 0.34, 0.2), 0.8), Vector3(0, 0.13, 0))
		"tisane_lune":
			_part(m, _cyl(0.045, 0.035, 0.06, 14), _mat("porcelaine", Color(0.9, 0.88, 0.95), 0.25), Vector3(0, 0.03, 0))
			_part(m, _cyl(0.04, 0.04, 0.004, 14), _mat("tisane", Color(0.62, 0.52, 0.8), 0.1), Vector3(0, 0.058, 0))
		"pain_miel":
			_part(m, _sphere(0.08), _mat("croute", Color(0.78, 0.5, 0.22), 0.7), Vector3(0, 0.04, 0), Vector3.ZERO, Vector3(1.3, 0.55, 1.0))
			_part(m, _sphere(0.025), _mat("miel_goutte", Color(0.98, 0.75, 0.2), 0.2), Vector3(0, 0.085, 0))
		"ecaille_naga":
			_part(m, _sphere(0.07), _mat("ecaille", Color(0.2, 0.5, 0.36), 0.2), Vector3(0, 0.012, 0), Vector3.ZERO, Vector3(1.0, 0.16, 1.25))
		"amulette_serpent":
			_part(m, _cyl(0.08, 0.08, 0.016, 24), _mat("jade", Color(0.25, 0.62, 0.42), 0.25), Vector3(0, 0.008, 0))
			_part(m, _sphere(0.022), _mat("oeil_vert", Color(0.3, 0.95, 0.5), 0.1), Vector3(0, 0.02, 0))
		"epee_bois":
			# Construite le long de +Y : poignée en bas, lame vers le haut.
			var wood := _mat("lame_bois", Color(0.72, 0.56, 0.36), 0.6)
			var dark := _mat("poignee", Color(0.32, 0.2, 0.11), 0.8)
			_part(m, _cyl(0.016, 0.018, 0.16, 8), dark, Vector3(0, 0.0, 0))
			_part(m, _box_mesh(Vector3(0.17, 0.03, 0.045)), dark, Vector3(0, 0.095, 0))
			_part(m, _box_mesh(Vector3(0.05, 0.62, 0.018)), wood, Vector3(0, 0.42, 0))
			_part(m, _box_mesh(Vector3(0.035, 0.035, 0.018)), wood, Vector3(0, 0.735, 0), Vector3(0, 0, 45))
			_part(m, _sphere(0.022), dark, Vector3(0, -0.09, 0))
		# V56 : Port-Azur
		"croissant":
			var dough := _mat("croissant", Color(0.82, 0.55, 0.22), 0.6)
			for k in range(5):
				var a: float = PI * (0.1 + 0.8 * k / 4.0)
				var r: float = 0.045 - absf(k - 2) * 0.008
				_part(m, _sphere(r), dough, Vector3(cos(a) * 0.07, 0.035, sin(a) * 0.05), Vector3(0, -rad_to_deg(a), 0), Vector3(1.3, 0.8, 1.0))
		"baguette":
			_part(m, _cyl(0.035, 0.035, 0.6, 10), _mat("croute", Color(0.82, 0.55, 0.24), 0.65), Vector3(0, 0.035, 0), Vector3(0, 0, 90))
		"glace":
			_part(m, _cyl(0.04, 0.0, 0.13, 10), _mat("cornet", Color(0.82, 0.6, 0.32), 0.7), Vector3(0, 0.065, 0), Vector3(180, 0, 0))
			_part(m, _sphere(0.045), _mat("glace_rose", Color(0.98, 0.72, 0.78), 0.4), Vector3(0, 0.15, 0))
			_part(m, _sphere(0.035), _mat("glace_vanille", Color(0.98, 0.95, 0.82), 0.4), Vector3(0, 0.205, 0))
		"punch_coco":
			_part(m, _sphere(0.07), _mat("coque_coco", Color(0.42, 0.28, 0.16), 0.9), Vector3(0, 0.05, 0), Vector3.ZERO, Vector3(1, 0.8, 1))
			_part(m, _cyl(0.058, 0.058, 0.01, 14), _mat("punch", Color(0.98, 0.65, 0.3), 0.3), Vector3(0, 0.1, 0))
			_part(m, _cyl(0.005, 0.005, 0.16, 6), _mat("paille", Color(0.9, 0.2, 0.3), 0.5), Vector3(0.02, 0.15, 0), Vector3(0, 0, 18))
		"bouillabaisse":
			_part(m, _cyl(0.1, 0.06, 0.06, 18), _mat("faience", Color(0.95, 0.95, 0.92), 0.25), Vector3(0, 0.03, 0))
			_part(m, _cyl(0.095, 0.095, 0.004, 18), _mat("soupe", Color(0.85, 0.45, 0.15), 0.3), Vector3(0, 0.058, 0))
		"carte_postale", "lettre_azur":
			_part(m, _box_mesh(Vector3(0.15, 0.004, 0.1)), _mat("carton", Color(0.95, 0.92, 0.84), 0.8), Vector3(0, 0.003, 0))
			_part(m, _box_mesh(Vector3(0.07, 0.005, 0.06)), _mat("photo_bleue", Color(0.35, 0.6, 0.85), 0.5) if id == "carte_postale" else _mat("cire", Color(0.7, 0.1, 0.12), 0.4), Vector3(-0.03 if id == "carte_postale" else 0.0, 0.004, 0))
		"partition":
			_part(m, _box_mesh(Vector3(0.21, 0.003, 0.29)), _mat("papier", Color(0.96, 0.93, 0.84), 0.85), Vector3(0, 0.002, 0), Vector3(0, 12, 0))
		"cerf_volant":
			_part(m, _box_mesh(Vector3(0.38, 0.008, 0.38)), _mat("toile_cv", Color(0.9, 0.3, 0.2), 0.7), Vector3(0, 0.02, 0), Vector3(0, 45, 0), Vector3(1.0, 1.0, 1.4))
			_part(m, _cyl(0.004, 0.004, 0.6, 4), _mat("ficelle", Color(0.8, 0.75, 0.6)), Vector3(0, 0.01, 0.4), Vector3(90, 0, 0))
		"alliance":
			var tm := TorusMesh.new()
			tm.inner_radius = 0.009
			tm.outer_radius = 0.013
			_part(m, tm, _mat("or", Color(0.95, 0.78, 0.35), 0.2), Vector3(0, 0.003, 0))
		"cochonnet":
			_part(m, _sphere(0.017), _mat("buis", Color(0.85, 0.6, 0.3), 0.5), Vector3(0, 0.017, 0))
		"rouage":
			_part(m, _cyl(0.06, 0.06, 0.012, 16), _mat("bronze", Color(0.78, 0.55, 0.25), 0.3), Vector3(0, 0.006, 0))
			for k in range(12):
				var a2: float = TAU * k / 12.0
				_part(m, _box_mesh(Vector3(0.014, 0.012, 0.02)), _mat("bronze", Color(0.78, 0.55, 0.25), 0.3), Vector3(cos(a2) * 0.065, 0.006, sin(a2) * 0.065), Vector3(0, -rad_to_deg(a2), 0))
		"lentille_phare":
			_part(m, _cyl(0.1, 0.1, 0.03, 20), _mat("verre_lentille", Color(0.75, 0.9, 0.95), 0.05), Vector3(0, 0.015, 0))
			_part(m, _cyl(0.105, 0.105, 0.01, 20), _mat("laiton", Color(0.72, 0.56, 0.24), 0.25), Vector3(0, 0.031, 0))
		"etoile_mer":
			for k in range(5):
				var a3: float = TAU * k / 5.0
				_part(m, _sphere(0.03), _mat("etoile", Color(0.92, 0.45, 0.2), 0.7), Vector3(cos(a3) * 0.04, 0.01, sin(a3) * 0.04), Vector3(0, -rad_to_deg(a3), 0), Vector3(2.2, 0.35, 0.8))
		"petite_cle":
			var fer := _mat("fer_cle", Color(0.42, 0.4, 0.38), 0.45)
			fer.metallic = 0.8
			_part(m, _box_mesh(Vector3(0.11, 0.01, 0.012)), fer, Vector3(0.035, 0.008, 0))
			for k in range(3):
				var tk2 := TorusMesh.new()
				tk2.inner_radius = 0.008
				tk2.outer_radius = 0.016
				var a: float = TAU * k / 3.0
				_part(m, tk2, fer, Vector3(-0.035 + cos(a) * 0.014, 0.008, sin(a) * 0.014))
			_part(m, _box_mesh(Vector3(0.008, 0.01, 0.022)), fer, Vector3(0.08, 0.008, 0.012))
			_part(m, _box_mesh(Vector3(0.008, 0.01, 0.016)), fer, Vector3(0.068, 0.008, 0.009))
		"cle_ville":
			_part(m, _box_mesh(Vector3(0.2, 0.012, 0.018)), _mat("or", Color(0.95, 0.78, 0.35), 0.2), Vector3(0.05, 0.01, 0))
			var tk := TorusMesh.new()
			tk.inner_radius = 0.025
			tk.outer_radius = 0.038
			_part(m, tk, _mat("or", Color(0.95, 0.78, 0.35), 0.2), Vector3(-0.08, 0.01, 0))
			_part(m, _box_mesh(Vector3(0.012, 0.012, 0.04)), _mat("or", Color(0.95, 0.78, 0.35), 0.2), Vector3(0.13, 0.01, 0.02))
		"appareil_photo":
			_part(m, _box_mesh(Vector3(0.14, 0.09, 0.06)), _mat("cuir_noir", Color(0.12, 0.11, 0.1), 0.6), Vector3(0, 0.045, 0))
			_part(m, _cyl(0.03, 0.03, 0.05, 14), _mat("chrome", Color(0.75, 0.75, 0.78), 0.2), Vector3(0, 0.045, 0.045), Vector3(90, 0, 0))
		# V67 : Arcanelle
		"grimoire":
			_part(m, _box_mesh(Vector3(0.2, 0.06, 0.26)), _mat("cuir_grimoire", Color(0.34, 0.16, 0.46), 0.6), Vector3(0, 0.03, 0))
			_part(m, _box_mesh(Vector3(0.188, 0.05, 0.25)), _mat("pages_journal", Color(0.92, 0.88, 0.76), 0.9), Vector3(0.01, 0.03, 0))
			var etoile := _mat("etoile_or", Color(0.95, 0.78, 0.3), 0.3)
			etoile.metallic = 0.8
			_part(m, _cyl(0.04, 0.04, 0.005, 5), etoile, Vector3(0, 0.062, 0))
		"eclat_lune":
			var lune := _mat("eclat_lune", Color(0.8, 0.88, 1.0), 0.1)
			lune.emission_enabled = true
			lune.emission = Color(0.65, 0.78, 1.0)
			lune.emission_energy_multiplier = 2.2
			_part(m, _cyl(0.0, 0.05, 0.12, 5), lune, Vector3(0, 0.1, 0))
			_part(m, _cyl(0.05, 0.0, 0.06, 5), lune, Vector3(0, 0.03, 0))
		"flocon_givre":
			var givre := _mat("givre", Color(0.85, 0.95, 1.0), 0.05)
			givre.emission_enabled = true
			givre.emission = Color(0.55, 0.8, 1.0)
			givre.emission_energy_multiplier = 1.2
			for k in range(3):
				_part(m, _box_mesh(Vector3(0.16, 0.012, 0.018)), givre, Vector3(0, 0.08, 0), Vector3(0, k * 60, 0))
			_part(m, _sphere(0.02), givre, Vector3(0, 0.08, 0))
		"plume_vent":
			_part(m, _sphere(0.06), _mat("plume_vent", Color(0.94, 0.97, 1.0), 0.6), Vector3(0, 0.012, 0), Vector3(0, 30, 0), Vector3(0.6, 0.12, 2.6))
			_part(m, _cyl(0.003, 0.003, 0.3, 4), _mat("tige_plume", Color(0.85, 0.82, 0.7), 0.5), Vector3(0, 0.014, 0), Vector3(90, 30, 0))
		"livre_envole":
			_part(m, _box_mesh(Vector3(0.18, 0.04, 0.24)), _mat("cuir_livre", Color(0.55, 0.14, 0.12), 0.6), Vector3(0, 0.03, 0), Vector3(0, 0, 0))
			_part(m, _box_mesh(Vector3(0.17, 0.03, 0.23)), _mat("pages_journal", Color(0.92, 0.88, 0.76), 0.9), Vector3(0.008, 0.035, 0))
			_part(m, _box_mesh(Vector3(0.16, 0.004, 0.22)), _mat("pages_journal", Color(0.92, 0.88, 0.76), 0.9), Vector3(0.0, 0.07, 0.0), Vector3(0, 0, 18))
		"potion_mana", "elixir_etoile":
			var liq := _mat("liq_" + id, Color(0.35, 0.5, 1.0) if id == "potion_mana" else Color(1.0, 0.82, 0.3), 0.1)
			liq.emission_enabled = true
			liq.emission = Color(0.3, 0.45, 1.0) if id == "potion_mana" else Color(1.0, 0.75, 0.25)
			liq.emission_energy_multiplier = 1.4
			_part(m, _sphere(0.048), liq, Vector3(0, 0.048, 0))
			_part(m, _cyl(0.013, 0.013, 0.05, 8), _mat("verre", Color(0.75, 0.88, 0.95), 0.1), Vector3(0, 0.105, 0))
			_part(m, _cyl(0.015, 0.015, 0.02, 8), _mat("bouchon", Color(0.5, 0.34, 0.2), 0.8), Vector3(0, 0.135, 0))
		"baton_sorcier":
			# Le long de +Y : la poignée en bas, le cristal en haut.
			var bois := _mat("bois_tordu", Color(0.4, 0.27, 0.16), 0.85)
			_part(m, _cyl(0.02, 0.026, 1.15, 8), bois, Vector3(0, 0.45, 0))
			_part(m, _sphere(0.04), bois, Vector3(0, 1.03, 0), Vector3.ZERO, Vector3(1.2, 0.8, 1.2))
			var cris := _mat("cristal_baton", Color(0.72, 0.55, 1.0), 0.1)
			cris.emission_enabled = true
			cris.emission = Color(0.65, 0.45, 1.0)
			cris.emission_energy_multiplier = 2.0
			_part(m, _cyl(0.0, 0.045, 0.14, 6), cris, Vector3(0, 1.15, 0))
			_part(m, _cyl(0.045, 0.0, 0.07, 6), cris, Vector3(0, 1.045, 0))
			_tip(m, 1.2)
		"oeil_horus":
			# V69 : un œil d'or (une amande) et sa pupille de lapis
			var gold := _mat("oeil_or", Color(1.0, 0.78, 0.32), 0.25)
			gold.metallic = 0.9
			_part(m, _sphere(0.06), gold, Vector3(0, 0.03, 0), Vector3.ZERO, Vector3(1.6, 0.35, 0.9))
			_part(m, _cyl(0.026, 0.026, 0.02, 14), _mat("lapis", Color(0.12, 0.2, 0.62), 0.3), Vector3(0, 0.05, 0))
		"masque_jade":
			_part(m, _sphere(0.09), _mat("jade", Color(0.2, 0.55, 0.38), 0.22), Vector3(0, 0.03, 0), Vector3.ZERO, Vector3(1.0, 0.35, 1.25))
			for sx in [-0.035, 0.035]:
				_part(m, _box_mesh(Vector3(0.03, 0.006, 0.014)), _mat("nacre", Color(0.95, 0.94, 0.9), 0.2), Vector3(sx, 0.062, 0.02))
		"plume_quetzal":
			var qz := _mat("quetzal", Color(0.1, 0.62, 0.38), 0.3)
			qz.metallic_specular = 0.9
			_part(m, _sphere(0.05), qz, Vector3(0, 0.01, 0), Vector3(0, 15, 0), Vector3(0.5, 0.1, 4.5))
		"cempasuchil":
			# V69 : un bouquet d'œillets d'Inde orange sur leurs tiges
			var tige := _mat("tige_cempa", Color(0.25, 0.45, 0.18), 0.8)
			var fleur := _mat("fleur_cempa", Color(1.0, 0.55, 0.08), 0.7)
			for k in range(5):
				var a: float = TAU * k / 5.0
				_part(m, _cyl(0.006, 0.008, 0.28, 5), tige, Vector3(cos(a) * 0.03, 0.14, sin(a) * 0.03), Vector3(cos(a) * 12.0, 0, sin(a) * 12.0))
				_part(m, _sphere(0.045), fleur, Vector3(cos(a) * 0.06, 0.3, sin(a) * 0.06), Vector3.ZERO, Vector3(1, 0.7, 1))
			_part(m, _sphere(0.05), fleur, Vector3(0, 0.33, 0), Vector3.ZERO, Vector3(1, 0.7, 1))
		"fragment_osiris", "glyphe_jaguar", "glyphe_vent", "glyphe_feu", "glyphe_eau":
			_part(m, _box_mesh(Vector3(0.12, 0.03, 0.12)), _mat("pierre_verte" if id == "fragment_osiris" else "pierre_glyphe", Color(0.3, 0.55, 0.4) if id == "fragment_osiris" else Color(0.62, 0.6, 0.56), 0.6), Vector3(0, 0.015, 0))
		"hydromel":
			_part(m, _cyl(0.05, 0.045, 0.12, 14), _mat("chope_bois", Color(0.5, 0.34, 0.2), 0.8), Vector3(0, 0.06, 0))
			_part(m, _cyl(0.046, 0.046, 0.004, 14), _mat("hydromel", Color(0.95, 0.68, 0.2), 0.2), Vector3(0, 0.118, 0))
		"tarte_potiron":
			_part(m, _cyl(0.1, 0.09, 0.03, 18), _mat("pate", Color(0.78, 0.55, 0.28), 0.7), Vector3(0, 0.015, 0))
			_part(m, _cyl(0.088, 0.088, 0.004, 18), _mat("potiron", Color(0.92, 0.5, 0.16), 0.5), Vector3(0, 0.031, 0))
		"chouette_plume":
			_part(m, _sphere(0.05), _mat("plume_chouette", Color(0.55, 0.42, 0.3), 0.7), Vector3(0, 0.01, 0), Vector3(0, 20, 0), Vector3(0.6, 0.12, 2.2))
		"corail_rouge":
			for k in range(4):
				_part(m, _cyl(0.008, 0.014, 0.12, 6), _mat("corail", Color(0.85, 0.2, 0.18), 0.6), Vector3(0, 0.05, 0), Vector3(0, k * 90, -25 + k * 15))
		"panier_pain":
			_part(m, _cyl(0.13, 0.1, 0.12, 14), _mat("osier", Color(0.68, 0.5, 0.28), 0.9), Vector3(0, 0.06, 0))
			for k in range(3):
				_part(m, _cyl(0.025, 0.025, 0.36, 8), _mat("croute", Color(0.82, 0.55, 0.24), 0.65), Vector3(-0.04 + k * 0.04, 0.16, 0), Vector3(70, 0, 0))
		"sabre_corsaire":
			# Le long de +Y : poignée en bas, lame courbe vers le haut.
			var steel := _mat("acier_bleui", Color(0.62, 0.66, 0.74), 0.25)
			steel.metallic = 0.85
			var brass := _mat("laiton", Color(0.78, 0.6, 0.26), 0.3)
			brass.metallic = 0.8
			_part(m, _cyl(0.016, 0.018, 0.15, 8), _mat("poignee", Color(0.25, 0.14, 0.08), 0.8), Vector3(0, 0.0, 0))
			_part(m, _sphere(0.06), brass, Vector3(0, 0.1, 0.01), Vector3.ZERO, Vector3(1.2, 0.35, 1.0))
			for k in range(8):
				var t: float = float(k) / 8.0
				var y0: float = 0.14 + t * 0.66
				var bend: float = t * t * 0.09
				_part(m, _box_mesh(Vector3(0.045 - t * 0.012, 0.09, 0.008)), steel, Vector3(bend, y0, 0), Vector3(0, 0, -t * 14.0))
			_tip(m, 0.82)
	# V92 : les objets de l'Île de Larsen (le bouquet, le parapluie)
	if id == "bouquet_tournesols":
		var tige := _mat("tournesol_tige", Color(0.2, 0.42, 0.14), 0.8)
		var jaune := _mat("tournesol_jaune", Color(0.98, 0.78, 0.12), 0.7)
		var brun := _mat("tournesol_coeur", Color(0.28, 0.16, 0.06), 0.9)
		for k in range(3):
			var dx: float = -0.06 + k * 0.06
			_part(m, _cyl(0.008, 0.01, 0.5, 6), tige, Vector3(dx, 0.25, 0), Vector3(0, 0, -12.0 + k * 12.0))
			_part(m, _cyl(0.08, 0.08, 0.015, 14), jaune, Vector3(dx * 2.2, 0.5, 0.02), Vector3(70, 0, -12.0 + k * 12.0))
			_part(m, _cyl(0.04, 0.04, 0.02, 12), brun, Vector3(dx * 2.2, 0.505, 0.025), Vector3(70, 0, -12.0 + k * 12.0))
		_part(m, _cyl(0.025, 0.025, 0.04, 10), _mat("ruban_jaune", Color(0.98, 0.9, 0.3), 0.6), Vector3(0, 0.12, 0))
	elif id == "cordes_scene":
		var chanvre := _mat("corde_chanvre_m", Color(0.72, 0.58, 0.36), 0.95)
		for k in range(5):
			_part(m, _cyl(0.17 - k * 0.022, 0.17 - k * 0.022, 0.05, 16), chanvre, Vector3(0, 0.03 + k * 0.05, 0))
		_part(m, _cyl(0.05, 0.05, 0.26, 10), _mat("corde_coeur", Color(0.5, 0.38, 0.22), 0.9), Vector3(0, 0.13, 0))
	elif id == "toile_scene":
		var rouleau := _mat("toile_rouleau", Color(0.88, 0.8, 0.6), 0.9)
		_part(m, _cyl(0.11, 0.11, 1.1, 14), rouleau, Vector3(0, 0.11, 0), Vector3(0, 0, 90))
		for dx in [-0.35, 0.35]:
			_part(m, _cyl(0.115, 0.115, 0.04, 14), _mat("toile_lien", Color(0.85, 0.3, 0.35), 0.7), Vector3(dx, 0.11, 0), Vector3(0, 0, 90))
	elif id == "soda_neon":
		_part(m, _cyl(0.033, 0.033, 0.12, 16), _mat("soda_canette", Color(1.0, 0.24, 0.66), 0.25), Vector3(0, 0.06, 0))
		_part(m, _cyl(0.0335, 0.0335, 0.04, 16), _mat("soda_bande", Color(0.15, 0.85, 1.0), 0.25), Vector3(0, 0.065, 0))
		_part(m, _cyl(0.028, 0.033, 0.008, 16), _mat("soda_couvercle", Color(0.8, 0.8, 0.84), 0.2), Vector3(0, 0.124, 0))
	elif id == "puce_vocale":
		_part(m, _box_mesh(Vector3(0.07, 0.008, 0.05)), _mat("puce_corps", Color(0.08, 0.3, 0.12), 0.35), Vector3(0, 0.006, 0))
		_part(m, _box_mesh(Vector3(0.03, 0.006, 0.03)), _mat("puce_coeur", Color(0.06, 0.06, 0.07), 0.25), Vector3(0, 0.012, 0))
		var or_m := _mat("puce_pattes", Color(0.95, 0.75, 0.3), 0.2)
		or_m.metallic = 1.0
		for k in range(6):
			for sz in [-1.0, 1.0]:
				_part(m, _box_mesh(Vector3(0.004, 0.002, 0.012)), or_m, Vector3(-0.025 + k * 0.01, 0.003, sz * 0.03))
		_part(m, _box_mesh(Vector3(0.05, 0.001, 0.012)), _mat("puce_etiquette", Color(0.92, 0.86, 0.6), 0.8), Vector3(0, 0.0105, 0.012))
	elif id == "nouilles_neo":
		_part(m, _cyl(0.1, 0.055, 0.075, 18), _mat("ramen_bol", Color(0.92, 0.9, 0.86), 0.3), Vector3(0, 0.038, 0))
		_part(m, _cyl(0.092, 0.092, 0.006, 18), _mat("ramen_bouillon", Color(0.86, 0.6, 0.25), 0.15), Vector3(0, 0.07, 0))
		_part(m, _sphere(0.022), _mat("ramen_oeuf", Color(0.98, 0.95, 0.88), 0.4), Vector3(0.03, 0.074, 0.01), Vector3.ZERO, Vector3(1.0, 0.4, 1.0))
		_part(m, _cyl(0.004, 0.004, 0.24, 6), _mat("ramen_baguette", Color(0.55, 0.36, 0.2), 0.7), Vector3(-0.02, 0.1, 0), Vector3(0, 0, 75))
	elif id == "sauce_volcan":
		_part(m, _cyl(0.05, 0.045, 0.09, 16), _mat("pot_verre", Color(0.62, 0.08, 0.04), 0.15), Vector3(0, 0.045, 0))
		_part(m, _cyl(0.052, 0.052, 0.025, 16), _mat("pot_couvercle", Color(0.85, 0.75, 0.35), 0.3), Vector3(0, 0.1, 0))
		_part(m, _cyl(0.0505, 0.0505, 0.035, 16), _mat("pot_etiquette", Color(0.95, 0.92, 0.84), 0.8), Vector3(0, 0.05, 0))
	elif id == "tomate_coeur":
		_part(m, _sphere(0.055), _mat("tomate_rouge", Color(0.78, 0.1, 0.05), 0.25), Vector3(0, 0.05, 0), Vector3.ZERO, Vector3(1.1, 0.85, 1.1))
		_part(m, _cyl(0.004, 0.006, 0.02, 6), _mat("tomate_queue", Color(0.2, 0.42, 0.1), 0.7), Vector3(0, 0.097, 0))
		_part(m, _cyl(0.025, 0.0, 0.006, 5), _mat("tomate_queue", Color(0.2, 0.42, 0.1), 0.7), Vector3(0, 0.094, 0))
	elif id == "spaghettis_secs":
		for k in range(14):
			var a: float = TAU * k / 14.0
			_part(m, _cyl(0.0025, 0.0025, 0.26, 4), _mat("spaghetti_sec", Color(0.95, 0.8, 0.42), 0.55), Vector3(cos(a) * 0.012 * (1 + k % 2), 0.025, sin(a) * 0.012 * (1 + k % 2)), Vector3(0, 0, 90))
		for c in [[-0.03, Color(0.1, 0.45, 0.22)], [0.0, Color(0.93, 0.91, 0.86)], [0.03, Color(0.72, 0.1, 0.1)]]:
			_part(m, _cyl(0.03, 0.03, 0.028, 12), _mat("ruban_%s" % str(c[0]), c[1], 0.8), Vector3(float(c[0]) - 0.014, 0.025, 0), Vector3(0, 0, 90))
	elif id == "focaccia":
		_part(m, _cyl(0.085, 0.09, 0.03, 20), _mat("focaccia_pate", Color(0.9, 0.7, 0.36), 0.55), Vector3(0, 0.015, 0), Vector3.ZERO, Vector3(1.25, 1.0, 0.9))
		_part(m, _cyl(0.08, 0.085, 0.004, 20), _mat("focaccia_croute", Color(0.82, 0.55, 0.22), 0.35), Vector3(0, 0.032, 0), Vector3.ZERO, Vector3(1.25, 1.0, 0.9))
		for k in range(9):
			var a3: float = TAU * k / 9.0
			_part(m, _box_mesh(Vector3(0.025, 0.002, 0.004)), _mat("romarin", Color(0.2, 0.36, 0.18), 0.7), Vector3(cos(a3) * 0.05 * (1 + k % 2) * 0.7, 0.035, sin(a3) * 0.04), Vector3(0, k * 40, 0))
	elif id == "spaghettis_bolo" or id == "plat_sacre":
		var gold: bool = id == "plat_sacre"
		var am := _mat("assiette_or" if gold else "assiette", Color(0.9, 0.72, 0.3) if gold else Color(0.95, 0.94, 0.9), 0.25)
		if gold:
			am.metallic = 1.0
		_part(m, _cyl(0.12, 0.09, 0.02, 24), am, Vector3(0, 0.01, 0))
		_part(m, _sphere(0.075), _mat("spaghettis_plat", Color(0.96, 0.82, 0.48), 0.4), Vector3(0, 0.035, 0), Vector3.ZERO, Vector3(1.0, 0.45, 1.0))
		_part(m, _sphere(0.05), _mat("sauce_plat", Color(0.62, 0.08, 0.03), 0.3), Vector3(0, 0.055, 0), Vector3.ZERO, Vector3(1.0, 0.4, 1.0))
		for k2 in range(3):
			var a4: float = TAU * k2 / 3.0
			_part(m, _sphere(0.016), _mat("boulette_plat", Color(0.35, 0.18, 0.09), 0.6), Vector3(cos(a4) * 0.03, 0.068, sin(a4) * 0.03))
		_part(m, _sphere(0.03), _mat("parmesan_plat", Color(0.98, 0.94, 0.75), 0.9), Vector3(0, 0.078, 0), Vector3.ZERO, Vector3(1.0, 0.3, 1.0))
	elif id == "pates_benites":
		for ring in range(4):
			var tm := TorusMesh.new()
			tm.inner_radius = 0.026 - ring * 0.005
			tm.outer_radius = 0.04 - ring * 0.005
			tm.rings = 16
			tm.ring_segments = 6
			_part(m, tm, _mat("tagliatelle", Color(0.97, 0.84, 0.46), 0.5), Vector3(0, 0.008 + ring * 0.009, 0), Vector3.ZERO, Vector3(1.0, 0.6, 1.0))
	elif id == "rape_or":
		var laiton := _mat("rape_laiton", Color(0.9, 0.72, 0.3), 0.22)
		laiton.metallic = 1.0
		for k3 in range(4):
			var a5: float = TAU * k3 / 4.0
			_part(m, _box_mesh(Vector3(0.07, 0.16, 0.003)), laiton, Vector3(sin(a5) * 0.035, 0.08, cos(a5) * 0.035), Vector3(0, rad_to_deg(a5), 0))
		_part(m, _box_mesh(Vector3(0.074, 0.004, 0.074)), laiton, Vector3(0, 0.162, 0))
		_part(m, _cyl(0.008, 0.008, 0.07, 8), _mat("rape_manche", Color(0.32, 0.18, 0.08), 0.5), Vector3(0, 0.19, 0), Vector3(0, 0, 90))
	elif id == "biere_hurlante":
		# V193 : une pinte : le verre (légèrement évasé), la bière ambrée, une mousse épaisse
		var verre := _mat("pinte_verre", Color(0.85, 0.9, 0.92, 0.35), 0.05)
		verre.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var blonde := _mat("pinte_biere", Color(0.86, 0.52, 0.12), 0.15)
		blonde.emission_enabled = true
		blonde.emission = Color(0.45, 0.22, 0.03)
		blonde.emission_energy_multiplier = 0.25
		_part(m, _cyl(0.04, 0.034, 0.15, 18), verre, Vector3(0, 0.075, 0))
		_part(m, _cyl(0.037, 0.031, 0.12, 18), blonde, Vector3(0, 0.064, 0))
		_part(m, _cyl(0.039, 0.037, 0.026, 18), _mat("pinte_mousse", Color(0.98, 0.95, 0.86), 0.85), Vector3(0, 0.135, 0))
	elif id == "champi_rieur":
		# V193 : le Rieur : un chapeau pointu mauve tacheté d'or, un pied fin et tordu
		var mauve := _mat("rieur_chapeau", Color(0.62, 0.3, 0.78), 0.45)
		mauve.emission_enabled = true
		mauve.emission = Color(0.55, 0.2, 0.8)
		mauve.emission_energy_multiplier = 0.6
		_part(m, _cyl(0.007, 0.011, 0.09, 8), _mat("rieur_pied", Color(0.93, 0.9, 0.82), 0.8), Vector3(0, 0.045, 0), Vector3(0, 0, 8))
		_part(m, _cyl(0.0, 0.032, 0.05, 14), mauve, Vector3(0.006, 0.105, 0))
		for k4 in range(5):
			var a6: float = TAU * k4 / 5.0
			_part(m, _sphere(0.004), _mat("rieur_or", Color(1.0, 0.82, 0.3), 0.3), Vector3(0.006 + cos(a6) * 0.018, 0.1, sin(a6) * 0.018))
	elif ObjetsNeo250.a(id):
		# V250 : ce qu'on achète dans les boutiques de Néopolis
		ObjetsNeo250.modele(self, m, id)
	elif ObjetsGlaciere252.a(id):
		# V252 : ce qu'on achète dans le quartier de la Glacière (Pogo-les-Glaces)
		ObjetsGlaciere252.modele(self, m, id)
	elif ObjetsCapitale261.a(id):
		# V261 : ce qu'on achète à la Halle de la Gelée (Haute-Gelée)
		ObjetsCapitale261.modele(self, m, id)
	elif ObjetsMonuments262.a(id):
		# V262 : au musée de la dynastie, à l'Académie royale (Haute-Gelée)
		ObjetsMonuments262.modele(self, m, id)
	elif ObjetsCour263.a(id):
		# V263 : la cour et les jeux de Haute-Gelée (l'audience du roi, la course de rebonds)
		ObjetsCour263.modele(self, m, id)
	elif ObjetsPort264.a(id):
		# V264 : le pot des Anciens, la page arrachée (Haute-Gelée)
		ObjetsPort264.modele(self, m, id)
	elif ObjetsLagon278.a(id):
		# V278 : Lagon-Clair (le chapeau et le panier de palme de Natte, le bouillon d'Écaille)
		ObjetsLagon278.modele(self, m, id)
	elif ObjetsHistoire282.a(id):
		# V282 : la grande histoire (l'étiquette tombée du robot collecteur)
		ObjetsHistoire282.modele(self, m, id)
	elif ObjetsModeles284.a(id):
		# V284 : les 176 objets qui n'avaient pas de modèle (le grand check-up)
		ObjetsModeles284.modele(self, m, id)
	elif ObjetsPeche274.a(id):
		# V274 : la pêche de Maréa (les cannes, les moulinets, les fils, les appâts, les leurres, les poissons)
		ObjetsPeche274.modele(self, m, id)
	elif id == "parapluie_rainville":
		var toile := _mat("parapluie_noir", Color(0.06, 0.06, 0.07), 0.5)
		_part(m, _cyl(0.008, 0.008, 0.75, 6), _mat("parapluie_manche", Color(0.3, 0.18, 0.1), 0.6), Vector3(0, 0.375, 0))
		_part(m, _cyl(0.03, 0.09, 0.42, 8), toile, Vector3(0, 0.62, 0))
		_part(m, _sphere(0.02), _mat("parapluie_bout", Color(0.75, 0.75, 0.78), 0.3), Vector3(0, 0.86, 0))
	for c in m.get_children():
		if c is MeshInstance3D:
			(c as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return m


## V34 : repère au bout de la lame (traînée des coups d'épée et de hache).
func _tip(m: Node3D, y: float, z: float = 0.0) -> void:
	var tip := Marker3D.new()
	tip.name = "Pointe"
	tip.position = Vector3(0, y, z)
	m.add_child(tip)


## V32 : poisson en volume (corps fuselé, queue, nageoire dorsale), couleurs de l'espèce.
const FISH_LOOK := {
	"sardine": [Color(0.5, 0.6, 0.7), Color(0.88, 0.9, 0.92), 0.2, 0.32],
	"maquereau": [Color(0.18, 0.42, 0.46), Color(0.88, 0.9, 0.88), 0.28, 0.32],
	"dorade": [Color(0.68, 0.7, 0.72), Color(0.92, 0.92, 0.9), 0.34, 0.44],
	"bar": [Color(0.45, 0.48, 0.5), Color(0.86, 0.87, 0.86), 0.42, 0.34],
	"poisson_perroquet": [Color(0.16, 0.74, 0.66), Color(0.94, 0.55, 0.66), 0.36, 0.42],
	"merou": [Color(0.46, 0.33, 0.22), Color(0.74, 0.62, 0.47), 0.62, 0.46],
	"poisson_lune": [Color(0.9, 0.74, 0.24), Color(0.98, 0.9, 0.6), 0.4, 0.75],
}


func _fish_model(m: Node3D, id: String) -> void:
	var look: Array = FISH_LOOK.get(id, FISH_LOOK["sardine"])
	var length: float = float(look[2])
	var tall: float = float(look[3])
	var body_mat := _mat("poisson_" + id, look[0], 0.35)
	var belly_mat := _mat("ventre_" + id, look[1], 0.35)
	_part(m, _sphere(length * 0.5), body_mat, Vector3(0, length * tall * 0.5, 0), Vector3.ZERO, Vector3(1, tall, 0.38))
	_part(m, _sphere(length * 0.45), belly_mat, Vector3(0, length * tall * 0.38, 0), Vector3.ZERO, Vector3(0.95, tall * 0.7, 0.34))
	_part(m, _box_mesh(Vector3(length * 0.22, length * tall * 0.9, 0.01)), body_mat, Vector3(length * 0.56, length * tall * 0.5, 0), Vector3(0, 0, 0))
	_part(m, _box_mesh(Vector3(length * 0.3, length * tall * 0.35, 0.008)), body_mat, Vector3(0.02, length * tall * 1.0, 0), Vector3(0, 0, -12))
	for sz in [-1.0, 1.0]:
		_part(m, _sphere(length * 0.045), _mat("oeil", Color(0.05, 0.05, 0.06), 0.2), Vector3(-length * 0.36, length * tall * 0.58, sz * length * 0.17))


## Objet ramassable le plus proche (index dans pickups), ou -1.
func nearest_pickup(pos: Vector3, radius: float = PICK_RADIUS) -> int:
	var best: int = -1
	var best_d: float = radius
	for i in range(pickups.size()):
		var p: Vector3 = pickups[i]["pos"]
		if absf(p.y - pos.y) > 2.2:
			continue
		var d: float = Vector2(p.x - pos.x, p.z - pos.z).length()
		if d < best_d:
			best_d = d
			best = i
	return best


func pickup_distance(i: int, pos: Vector3) -> float:
	if i < 0 or i >= pickups.size():
		return INF
	var p: Vector3 = pickups[i]["pos"]
	return Vector2(p.x - pos.x, p.z - pos.z).length()


func collect(i: int) -> bool:
	if i < 0 or i >= pickups.size():
		return false
	var p: Dictionary = pickups[i]
	var got: int = add(p["id"], int(p["n"]))
	if got <= 0:
		_sfx("ui_erreur")
		notify.emit("Inventaire plein.")
		return false
	_sfx(pickup_sound(str(p["id"])), p["pos"])
	var name: String = str(ITEMS[p["id"]]["name"])
	notify.emit("+ " + name + ("" if got == 1 else " ×%d" % got))
	if got < int(p["n"]):
		p["n"] = int(p["n"]) - got
		return true
	if not str(p["uid"]).begins_with("jete_"):
		taken[p["uid"]] = true
	if is_instance_valid(p["node"]):
		p["node"].queue_free()
	pickups.remove_at(i)
	# Une arme ramassée sans rien en main est équipée tout de suite.
	if str(ITEMS[p["id"]]["kind"]) == "arme" and equipped == "":
		equip_item(p["id"])
	return true


func prompt_text(pos: Vector3) -> String:
	var i: int = nearest_pickup(pos)
	if i < 0:
		return ""
	return "E : ramasser " + str(ITEMS[pickups[i]["id"]]["name"])


## Étiquettes VR au-dessus de l'objet à portée de main.
func update_vr_labels(hand_pos: Vector3) -> int:
	var i: int = nearest_pickup(hand_pos, 1.3)
	for k in range(pickups.size()):
		var lbl: Label3D = pickups[k]["node"].get_node_or_null("Aide_VR")
		if lbl != null:
			lbl.visible = k == i
	return i


func _process(delta: float) -> void:
	_clock += delta
	# L'éclat scintille doucement, chaque objet à son rythme.
	var m: StandardMaterial3D = _materials.get("glint")
	if m != null:
		m.albedo_color.a = 0.12 + 0.3 * maxf(0.0, sin(_clock * 2.3))


# =================================================================== fenêtre PC

func _style(bg: Color, border: Color, radius: int = 12, width: int = 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(8)
	return s


## V56 : le sac, dans la première page du carnet.
func _build_inventory_page(col: Control) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 30)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(row)
	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	# V151 : le sac grandit avec le niveau : la grille se resserre pour tout montrer (pas d'ascenseur,
	# qui ne se manie pas au laser en VR)
	row.add_child(grid)
	_grille = grid
	_grille_cote = 108.0
	for i in range(SLOT_COUNT):
		var b := Button.new()
		b.custom_minimum_size = Vector2(108, 108)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(_select.bind(i))
		b.gui_input.connect(_slot_input.bind(i))
		grid.add_child(b)
		var c := Label.new()
		c.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		c.offset_left = -44
		c.offset_top = -28
		c.offset_right = -6
		c.offset_bottom = -2
		c.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		c.add_theme_font_size_override("font_size", 19)
		c.add_theme_color_override("font_outline_color", Color.BLACK)
		c.add_theme_constant_override("outline_size", 5)
		b.add_child(c)
		_buttons.append(b)
		_counts.append(c)
	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(420, 0)
	side.add_theme_constant_override("separation", 12)
	row.add_child(side)
	_equip_label = Label.new()
	_equip_label.add_theme_font_size_override("font_size", 20)
	_equip_label.add_theme_color_override("font_color", Color(0.74, 0.92, 1.0))
	side.add_child(_equip_label)
	side.add_child(HSeparator.new())
	_detail_icon = TextureRect.new()
	_detail_icon.custom_minimum_size = Vector2(150, 150)
	_detail_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_detail_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	side.add_child(_detail_icon)
	_detail_name = Label.new()
	_detail_name.add_theme_font_size_override("font_size", 27)
	_detail_name.add_theme_color_override("font_color", Color(1.0, 0.9, 0.7))
	side.add_child(_detail_name)
	_detail_kind = Label.new()
	_detail_kind.add_theme_font_size_override("font_size", 17)
	_detail_kind.add_theme_color_override("font_color", Color(0.98, 0.76, 0.32))
	side.add_child(_detail_kind)
	_detail_desc = Label.new()
	_detail_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_desc.custom_minimum_size = Vector2(420, 110)
	_detail_desc.add_theme_font_size_override("font_size", 18)
	side.add_child(_detail_desc)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	side.add_child(buttons)
	_use_button = Button.new()
	_use_button.custom_minimum_size = Vector2(170, 48)
	_use_button.pressed.connect(func(): use_slot(selected))
	buttons.add_child(_use_button)
	_drop_button = Button.new()
	_drop_button.text = "Jeter"
	_drop_button.custom_minimum_size = Vector2(120, 48)
	_drop_button.pressed.connect(func(): drop_slot(selected))
	buttons.add_child(_drop_button)
	for btn in [_use_button, _drop_button]:
		var gold := Color(0.98, 0.76, 0.32)
		(btn as Button).add_theme_stylebox_override("normal", _style(Color(0.06, 0.17, 0.24, 0.95), Color(0.75, 0.6, 0.3), 9, 1))
		(btn as Button).add_theme_stylebox_override("hover", _style(Color(0.1, 0.25, 0.33, 0.98), gold, 9, 2))
		(btn as Button).add_theme_stylebox_override("pressed", _style(Color(0.16, 0.3, 0.36, 1.0), gold, 9, 2))
		(btn as Button).add_theme_stylebox_override("disabled", _style(Color(0.05, 0.1, 0.14, 0.7), Color(0.3, 0.32, 0.34), 9, 1))
		(btn as Button).add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		(btn as Button).add_theme_color_override("font_color", Color(1.0, 0.9, 0.7))
		(btn as Button).add_theme_color_override("font_hover_color", Color(1.0, 0.95, 0.8))
		(btn as Button).add_theme_font_size_override("font_size", 19)
	var help := Label.new()
	help.text = "Clic : choisir  •  double-clic : utiliser" if not xr_mode else "Visez un objet et appuyez sur la gâchette, puis « Utiliser » ou « Jeter »"
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.add_theme_font_size_override("font_size", 16)
	help.add_theme_color_override("font_color", Color(0.7, 0.8, 0.88))
	col.add_child(help)
	_refresh_pc()


func _build_pc_window() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 11
	_layer.visible = false
	add_child(_layer)
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.0, 0.02, 0.05, 0.5)
	_layer.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.add_child(center)
	var card := PanelContainer.new()
	var cs := _style(Color(0.025, 0.095, 0.145, 0.95), Color(0.98, 0.76, 0.32), 18, 2)
	cs.set_content_margin_all(22)
	card.add_theme_stylebox_override("panel", cs)
	center.add_child(card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	card.add_child(col)
	var title := Label.new()
	title.text = "✦  INVENTAIRE  ✦"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.47))
	col.add_child(title)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	col.add_child(row)
	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	row.add_child(grid)
	if _grille == null:
		_grille = grid
		_grille_cote = 78.0
	for i in range(SLOT_COUNT):
		var b := Button.new()
		b.custom_minimum_size = Vector2(78, 78)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(_select.bind(i))
		b.gui_input.connect(_slot_input.bind(i))
		grid.add_child(b)
		var c := Label.new()
		c.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		c.offset_left = -40
		c.offset_top = -24
		c.offset_right = -6
		c.offset_bottom = -2
		c.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		c.add_theme_font_size_override("font_size", 16)
		c.add_theme_color_override("font_outline_color", Color.BLACK)
		c.add_theme_constant_override("outline_size", 5)
		b.add_child(c)
		_buttons.append(b)
		_counts.append(c)
	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(300, 0)
	side.add_theme_constant_override("separation", 10)
	row.add_child(side)
	_equip_label = Label.new()
	_equip_label.add_theme_font_size_override("font_size", 17)
	_equip_label.add_theme_color_override("font_color", Color(0.74, 0.92, 1.0))
	side.add_child(_equip_label)
	side.add_child(HSeparator.new())
	_detail_icon = TextureRect.new()
	_detail_icon.custom_minimum_size = Vector2(96, 96)
	_detail_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_detail_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	side.add_child(_detail_icon)
	_detail_name = Label.new()
	_detail_name.add_theme_font_size_override("font_size", 22)
	_detail_name.add_theme_color_override("font_color", Color(1.0, 0.9, 0.7))
	side.add_child(_detail_name)
	_detail_kind = Label.new()
	_detail_kind.add_theme_font_size_override("font_size", 14)
	_detail_kind.add_theme_color_override("font_color", Color(0.98, 0.76, 0.32))
	side.add_child(_detail_kind)
	_detail_desc = Label.new()
	_detail_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_desc.custom_minimum_size = Vector2(300, 70)
	_detail_desc.add_theme_font_size_override("font_size", 15)
	side.add_child(_detail_desc)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	side.add_child(buttons)
	_use_button = Button.new()
	_use_button.custom_minimum_size = Vector2(140, 40)
	_use_button.pressed.connect(func(): use_slot(selected))
	buttons.add_child(_use_button)
	_drop_button = Button.new()
	_drop_button.text = "Jeter"
	_drop_button.custom_minimum_size = Vector2(100, 40)
	_drop_button.pressed.connect(func(): drop_slot(selected))
	buttons.add_child(_drop_button)
	# V53 : boutons aux couleurs de la fenêtre (fond bleu nuit, liseré doré).
	for btn in [_use_button, _drop_button]:
		var gold := Color(0.98, 0.76, 0.32)
		(btn as Button).add_theme_stylebox_override("normal", _style(Color(0.06, 0.17, 0.24, 0.95), Color(0.75, 0.6, 0.3), 9, 1))
		(btn as Button).add_theme_stylebox_override("hover", _style(Color(0.1, 0.25, 0.33, 0.98), gold, 9, 2))
		(btn as Button).add_theme_stylebox_override("pressed", _style(Color(0.16, 0.3, 0.36, 1.0), gold, 9, 2))
		(btn as Button).add_theme_stylebox_override("disabled", _style(Color(0.05, 0.1, 0.14, 0.7), Color(0.3, 0.32, 0.34), 9, 1))
		(btn as Button).add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		(btn as Button).add_theme_color_override("font_color", Color(1.0, 0.9, 0.7))
		(btn as Button).add_theme_color_override("font_hover_color", Color(1.0, 0.95, 0.8))
		(btn as Button).add_theme_font_size_override("font_size", 16)
	var help := Label.new()
	help.text = "Clic : choisir  •  double-clic : utiliser  •  I / Tab / Échap : fermer"
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.add_theme_font_size_override("font_size", 14)
	help.add_theme_color_override("font_color", Color(0.7, 0.8, 0.88))
	col.add_child(help)
	_refresh()


func _slot_input(event: InputEvent, i: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.double_click and event.button_index == MOUSE_BUTTON_LEFT:
		use_slot(i)


func _select(i: int) -> void:
	selected = i
	_refresh()


func toggle(tab: int = 0) -> void:
	if opened and (carnet == null or carnet.current == tab):
		close()
	else:
		open(tab)


func open(tab: int = 0) -> void:
	if not opened:
		_sfx("ui_ouvrir")
	opened = true
	_vr_sel = clampi(_vr_sel, 0, SLOT_COUNT - 1)
	_vr_trigger_ready = false
	if selected < 0 or slots[selected]["id"] == "":
		selected = _first_filled()
	if carnet != null:
		carnet.show_menu(tab)
	_refresh()


func close() -> void:
	if opened:
		_sfx("ui_fermer")
	opened = false
	if carnet != null:
		carnet.hide_menu()


func _first_filled() -> int:
	for i in range(slots.size()):
		if slots[i]["id"] != "":
			return i
	return -1


func _refresh() -> void:
	if not _buttons.is_empty():
		_refresh_pc()
	if _vr_panel != null:
		_refresh_vr()
	if carnet != null and opened and carnet.current != 0:
		carnet.refresh()


func _refresh_pc() -> void:
	var cap_v: int = capacite()
	if cap_v != _grille_cap and _grille != null:
		# la place de quatre rangées de six grandes cases ; plus de cases, plus petites
		_grille_cap = cap_v
		var larg: float = 6.0 * (_grille_cote + 10.0)
		var haut: float = 5.0 * (_grille_cote + 10.0)
		var cols: int = 6 if cap_v <= 24 else (8 if cap_v <= 48 else 10)
		var rangs: int = int(ceil(float(cap_v) / float(cols)))
		var cote: float = floorf(minf(larg / cols, haut / rangs) - 10.0)
		_grille.columns = cols
		for j in range(_buttons.size()):
			(_buttons[j] as Button).custom_minimum_size = Vector2(cote, cote)
	for i in range(mini(SLOT_COUNT, _buttons.size())):
		var b: Button = _buttons[i]
		b.visible = i < cap_v
		var s: Dictionary = slots[i]
		var id: String = s["id"]
		b.icon = _icons.get(id) if id != "" else null
		var n: int = int(s["n"])
		_counts[i].text = str(n) if n > 1 else ""
		var is_eq: bool = id != "" and id == equipped
		var border := Color(1.0, 0.85, 0.45) if i == selected else (Color(0.45, 0.85, 1.0) if is_eq else Color(0.3, 0.42, 0.52))
		var st := _style(Color(0.06, 0.16, 0.22, 0.95), border, 10, 3 if i == selected or is_eq else 1)
		b.add_theme_stylebox_override("normal", st)
		b.add_theme_stylebox_override("hover", _style(Color(0.1, 0.22, 0.3, 0.95), border, 10, 3))
		b.add_theme_stylebox_override("pressed", st)
		b.tooltip_text = str(ITEMS[id]["name"]) if id != "" else ""
	_equip_label.text = "En main : " + (str(ITEMS[equipped]["name"]) if equipped != "" else "mains nues")
	# V151 : la place dans le sac
	var cap: int = capacite()
	_equip_label.text += "\n" + Langue.t("Sac : %d cases libres sur %d" % [cases_libres(), cap])
	var has: bool = selected >= 0 and slots[selected]["id"] != ""
	_use_button.visible = has
	_drop_button.visible = has
	if not has:
		_detail_icon.texture = null
		_detail_name.text = "Rien de choisi"
		_detail_kind.text = ""
		_detail_desc.text = "Ramassez des objets dans l'île avec E." if _first_filled() < 0 else "Cliquez sur un objet."
		return
	var sid: String = slots[selected]["id"]
	var info: Dictionary = ITEMS[sid]
	_detail_icon.texture = _icons.get(sid)
	_detail_name.text = str(info["name"]) + ("" if int(slots[selected]["n"]) <= 1 else "  ×" + str(slots[selected]["n"]))
	_detail_kind.text = str(info.get("sorte", KIND_LABEL.get(info["kind"], "")))
	_detail_desc.text = str(info["desc"])
	match str(info["kind"]):
		"nourriture":
			_use_button.text = "Boire" if is_drink(sid) else "Manger"
		"arme", "canne":
			_use_button.text = "Ranger" if equipped == sid else "Équiper"
		"outil":
			_use_button.text = ("Ranger" if equipped == sid else "Équiper") if bool(info.get("equip", false)) else ("Croquer" if sid == "champignon_magique" or sid.begins_with("champi_") else ("Donner" if sid == "os_sardine" else ("Siffler" if sid == "sifflet_compagnons" else "Examiner")))
		"curiosite":
			_use_button.text = "Essayer"
		"appat":
			_use_button.text = "Décrocher" if bait_now() == sid else "Accrocher"
		_:
			_use_button.text = "Examiner"


# =================================================================== panneau VR

func _build_vr_panel() -> void:
	_vr_panel = Node3D.new()
	_vr_panel.name = "Inventaire_VR"
	_vr_panel.visible = false
	add_child(_vr_panel)
	var back := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.9, 0.62)
	back.mesh = q
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.025, 0.095, 0.145, 0.9)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	back.mesh.material = m
	_vr_panel.add_child(back)
	_vr_text = Label3D.new()
	_vr_text.font_size = 34
	_vr_text.pixel_size = 0.0011
	_vr_text.position = Vector3(0, 0, 0.005)
	_vr_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_vr_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_vr_text.width = 760
	_vr_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_vr_text.offset = Vector2(-380, 260)
	_vr_text.no_depth_test = true
	_vr_panel.add_child(_vr_text)


func _place_vr_panel() -> void:
	if main == null or main.xr_camera == null:
		return
	var head: Transform3D = main.xr_camera.global_transform
	var fwd: Vector3 = -head.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length() > 0.01 else Vector3.FORWARD
	_vr_panel.global_position = head.origin + fwd * 0.85 + Vector3.DOWN * 0.12
	_vr_panel.look_at(head.origin, Vector3.UP)
	_vr_panel.rotate_object_local(Vector3.UP, PI)


func _filled_indices() -> Array:
	var list: Array = []
	for i in range(slots.size()):
		if slots[i]["id"] != "":
			list.append(i)
	return list


func _refresh_vr() -> void:
	var list: Array = _filled_indices()
	var lines: Array = ["INVENTAIRE      En main : " + (str(ITEMS[equipped]["name"]) if equipped != "" else "mains nues"), ""]
	if list.is_empty():
		lines.append("Vide. Gâchette près d'un objet pour le ramasser.")
	_vr_sel = clampi(_vr_sel, 0, maxi(list.size() - 1, 0))
	for k in range(list.size()):
		var s: Dictionary = slots[list[k]]
		var mark: String = "> " if k == _vr_sel else "   "
		var eq: String = "  [en main]" if s["id"] == equipped else ""
		lines.append(mark + str(ITEMS[s["id"]]["name"]) + "  x" + str(s["n"]) + eq)
	if not list.is_empty():
		lines.append("")
		lines.append(str(ITEMS[slots[list[_vr_sel]]["id"]]["desc"]))
	lines.append("")
	lines.append("Stick droit : choisir   Gâchette : utiliser   Poignée : jeter   Y : fermer")
	_vr_text.text = "\n".join(lines)


## Appelé chaque image physique en VR quand le panneau est ouvert.
func vr_tick(stick_y: float, trigger: float, grip: float) -> void:
	# V56 : le carnet se manie au laser (carnet_v56.gd)
	if carnet != null:
		return
	var list: Array = _filled_indices()
	if absf(stick_y) < 0.3:
		_vr_neutral = true
	elif _vr_neutral and not list.is_empty():
		_vr_sel = wrapi(_vr_sel + (1 if stick_y < 0.0 else -1), 0, list.size())
		_vr_neutral = false
		_refresh_vr()
	var pressed: bool = trigger > 0.7 or grip > 0.8
	if pressed and _vr_trigger_ready and not list.is_empty():
		if trigger > 0.7:
			use_slot(list[_vr_sel])
		else:
			drop_slot(list[_vr_sel])
	_vr_trigger_ready = not pressed
