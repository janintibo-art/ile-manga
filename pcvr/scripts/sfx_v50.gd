extends Node3D
## V50 : les bruitages d'action.
## play("nom", position) joue une variante au hasard d'un bruitage (www/assets/sons/sfx/
## nom_1.ogg, nom_2.ogg…), placé dans le monde (son 3D) ou non (interface) si on ne donne
## pas de position. Hauteur légèrement variée à chaque fois pour éviter l'effet « disque
## rayé ». Les pas suivent la marche du joueur et changent selon le sol (herbe, sable, pierre,
## bois, cendre, eau) ; la barque fait clapoter l'eau quand elle avance.
## Tous les sons passent par le bus « Bruitages ».

const DIR := "res://assets/sons/sfx/"
## Volume (dB) de chaque famille de bruitages ; 0 par défaut.
const DB := {
	"pas_herbe": -15.0, "pas_sable": -16.0, "pas_pierre": -15.0, "pas_bois": -13.0, "pas_cendre": -14.0, "pas_eau": -14.0,
	"atterrissage": -8.0, "fendre_air": -8.0, "fendre_lourd": -6.0, "touche_chair": -4.0, "touche_lourd": -3.0,
	"touche_pierre": -4.0, "touche_carapace": -4.0, "touche_bois": -5.0, "parade": -4.0, "jarre_casse": -4.0,
	"joueur_blesse": -6.0, "ramasse": -8.0, "ramasse_pieces": -8.0, "ramasse_gemme": -9.0, "ramasse_pierre": -8.0,
	"ramasse_bois": -8.0, "manger": -6.0, "jeter": -8.0, "equiper": -10.0, "coffre": -3.0, "porte_ouvre": -5.0,
	"porte_ferme": -5.0, "grille": -3.0, "pierre_glisse": -2.0, "serrure": -6.0, "hache": -4.0, "arbre_tombe": -2.0,
	"pelle": -6.0, "lancer": -10.0, "plouf": -6.0, "gros_plouf": -5.0, "moulinet": -14.0, "ferrage": -8.0, "rame": -14.0,
	"ui_ouvrir": -12.0, "ui_fermer": -12.0, "ui_choix": -14.0, "ui_clic": -14.0, "ui_dialogue": -12.0, "ui_erreur": -10.0,
	"ui_quete": -8.0, "boss_cri": 0.0,
	# V121 : les morts-vivants de Sombreval
	"zombie_grogne": -3.0, "zombie_cri": -2.0, "zombie_attaque": -3.0, "zombie_mort": -4.0, "coeur_peur": -5.0,
	# V124 : les vampires du château du comte
	"vampire_siffle": -3.0, "vampire_rire": -2.0, "vampire_attaque": -3.0, "vampire_mort": -3.0, "vampire_brume": -5.0,
	"nuee_chauves_souris": -4.0, "murmures": -7.0, "orgue_accord": -3.0, "porte_grince": -4.0, "herse_monte": -2.0,
	"bougies_soufflees": -5.0, "boite_musique": -8.0,
	"plongeon": -4.0, "nage": -8.0, "nage_sous": -9.0, "bulles": -10.0, "respiration": -6.0, "suffoque": -4.0,
	"requin_menace": -3.0, "requin_morsure": -2.0, "requin_mort": -3.0, "meduse_pique": -5.0, "dauphin": -6.0,
	"perle": -4.0, "cristal_eveil": 0.0,
	"cloche": -3.0, "cloche_bateau": -5.0, "corne_brume": -2.0,
	"plante_menace": -4.0, "plante_mort": -5.0, "ronce_menace": -4.0, "teleport": -5.0, "fleur_tourne": -9.0, "racines": -3.0,
	"porte_ygg": -2.0, "vapeur": -6.0, "tesla": -5.0, "boum": -2.0, "bip": -8.0, "confettis": -6.0, "esprit": -4.0, "rune_0": -6.0, "rune_1": -6.0, "rune_2": -6.0, "rune_3": -6.0, "rune_4": -6.0,
	"tambour": -4.0, "clochette": -8.0, "ascenseur": -8.0, "tyrolienne": -6.0, "course_depart": -4.0, "course_arrivee": -3.0,
	# V63 : le héros, les pouvoirs des sceaux, la grande enquête, le Cœur-de-Pierre
	"niveau": -10.0, "double_saut": -10.0, "charge_pret": -8.0, "coup_charge": -5.0, "tournoyante": -6.0, "parade_parfaite": -4.0,
	"esquive": -9.0, "armure_bloque": -6.0, "forge": -4.0, "bourrasque": -4.0, "flamme_lance": -5.0, "flamme_impact": -4.0,
	"rouage": -5.0, "lueur": -6.0, "sceau_eveil": -3.0, "sceau_pose": -2.0, "porte_coeur": 0.0, "feu_ronces": -3.0,
	"mecanisme": -4.0, "eau_vanne": -4.0, "geyser": -4.0, "vague": -3.0, "lame": -6.0, "dard": -5.0, "dalle_clic": -4.0,
	"piston": -3.0, "ombre_mains": -5.0, "onde_choc": -1.0, "rune_brisee": -2.0, "boss_coeur_cri": 0.0,
	# V129 : le combat spectaculaire (l'âme des armes, les coups qui pèsent, la magie)
	"impact_acier": -7.0, "impact_braise": -6.0, "impact_foudre": -7.0, "impact_maree": -6.0, "impact_cristal": -7.0,
	"impact_arcane": -6.0, "coup_critique": -4.0, "onde_lame": -5.0, "cercle_magique": -9.0, "glace_jaillit": -4.0,
	"explosion_feu": -2.0,
	# V132 : la faune sauvage
	"mouette_cri": -8.0, "sanglier_grogne": -5.0, "loup_hurle": -6.0, "bouc_belement": -6.0, "salamandre_crache": -5.0,
	"aurochs_meugle": -5.0, "ours_rugit": -4.0, "boulette_grogne": -6.0, "spaghetti_fouet": -5.0, "tomate_splat": -4.0,
	"singe_hurle": -5.0, "mille_pattes_cliquette": -7.0, "araignee_siffle": -7.0, "crocodile_grogne": -3.0, "scarabee_crisse": -8.0,
	"chacal_glapit": -6.0, "coati_couine": -8.0, "jaguar_feule": -4.0, "coyote_hurle": -6.0, "axolotl_bulle": -10.0,
	"cheval_hennit": -5.0, "fregate_claque": -8.0, "tortue_souffle": -9.0, "varan_siffle": -6.0, "lapin_tape": -8.0,
	"frelon_bourdonne": -7.0, "herisson_renifle": -9.0, "hibou_hulule": -6.0, "renard_glapit": -6.0,
	"cerf_brame": -5.0, "blaireau_grogne": -6.0, "marmotte_siffle": -7.0, "lynx_feule": -5.0,
	"corbeau_croasse": -6.0, "molosse_jappe": -5.0, "macareux_grogne": -9.0, "mouton_bele": -7.0, "effraie_cri": -7.0,
	"chat_crache": -6.0, "rat_couine": -10.0, "canard_cancan": -7.0, "caneton_piaille": -11.0,
	"poule_caquette": -8.0, "coq_chante": -5.0, "heron_croasse": -6.0, "ecureuil_crie": -9.0, "guepier_trille": -11.0,
	"compso_piaille": -8.0, "archeo_cri": -7.0, "meganeura_bourdon": -9.0,
	# V141 : les coups qui pèsent
	"frappe_sol": -3.0, "coup_final": -4.0, "chute_corps": -5.0, "plonge_vent": -7.0,
	# V142 : l'Île des Géants (leurs pas, les limaces, les rires de Pâquerette, la maison qui ronfle)
	"pas_geant": -1.0, "limace_splotch": -4.0, "gloussement": -5.0, "ronflement_geant": -6.0,
	# V143 : la magie élémentaire (la foudre, la vapeur, la glace qui se brise, la brûlure, l'ennemi électrocuté)
	# V145 : la roue des sorts (elle s'ouvre, un sort survolé) et le geste de magie en VR
	"roue_ouvre": -9.0, "roue_tic": -12.0, "geste_magie": -7.0,
	"cloche_chaine": -6.0, "cliquet_roue": -10.0,
	"jetons": -8.0, "gobelet": -6.0, "carte": -6.0, "cartes_battre": -7.0, "banjo": -8.0, "ding_ascenseur": -6.0, "toc_porte": -4.0, "friture_wok": -9.0, "karaoke": -10.0,
	"sort_foudre": -2.0, "vapeur_feu": -4.0, "brise_glace": -3.0, "brulure": -6.0, "electrocute": -4.0,
	"gribouillis_griffe": -7.0, "gomme_couine": -6.0,
	"scorpion_menace": -4.0, "scorpion_mort": -4.0, "automate_menace": -4.0, "automate_mort": -3.0, "spectre_menace": -5.0,
	"spectre_mort": -5.0, "ondin_menace": -4.0, "ondin_mort": -4.0, "loup_menace": -2.0,
	# V66 : objets à casser, coffres fermés à clé, boire
	"caisse_casse": -3.0, "tonneau_casse": -3.0, "panier_casse": -6.0, "coffre_verrou": -6.0, "boire": -7.0, "rot": -8.0, "hoquet": -9.0,
	# V67 : Arcanelle, l'île des sorciers, et ses six sorts
	"sort_lumiere": -7.0, "sort_gel": -6.0, "sort_levitation": -8.0, "sort_telekinesie": -7.0, "sort_soin": -7.0,
	"brasero": -4.0, "rune_arc": -5.0,
	# V68 : l'Île de la Balafre (bagarres, dés, perroquets, crocodiles, squelettes)
	"coup_poing": -4.0, "ko": -5.0, "foule_bagarre": -9.0, "des_roule": -7.0, "perroquet": -8.0,
	"croco_menace": -3.0, "croco_mort": -4.0, "squelette_menace": -5.0, "squelette_mort": -4.0, "os_choc": -1.0,
	# V69 : l'Île des Trois Soleils et ses donjons
	"momie_menace": -4.0, "momie_mort": -4.0, "jaguar_menace": -3.0, "jaguar_mort": -4.0, "chauve_souris_cri": -6.0,
	"ammit_cri": 0.0, "apophis_cri": 0.0, "camazotz_cri": 0.0, "cipactli_cri": 0.0, "chat": -8.0, "balle": -4.0, "conque": -2.0,
	"sistre": -5.0, "battement": -3.0, "pluie_feu": -3.0, "sable_effondre": -3.0, "verser": -6.0, "statue_parle": -2.0,
	"tambour_azteque": -4.0, "flute_maya": -5.0,
	# V70 : l'Île de Braise, Pandémonia, l'Arène, la Fête des Lanternes et les Neuf Cercles
	"lave_bulles": -6.0, "lave_gerbe": -3.0, "feu_souffle": -4.0, "demon_rire": -5.0, "diablotin_cri": -5.0, "diablotin_mort": -5.0,
	"chien_enfer_aboi": -3.0, "chien_enfer_grogne": -4.0, "chien_enfer_mort": -4.0, "gargouille_cri": -3.0, "gargouille_mort": -3.0,
	"ailes_pierre": -5.0, "ombre_murmure": -6.0, "furie_cri": -4.0, "cerbere_aboi": 0.0, "cerbere_ronfle": -2.0, "charon_rame": -6.0,
	"obole": -6.0, "glace_craque": -4.0, "souffle_givre": -3.0, "titan_rugit": 0.0, "titan_pas": -2.0, "chaines": -5.0,
	"grande_porte": -2.0, "cloche_cathedrale": -3.0, "arene_foule": -4.0, "arene_gong": -2.0, "artifice_depart": -5.0,
	"artifice_eclat": -3.0, "lanterne_allume": -6.0, "forge_marteau": -5.0, "geryon_ailes": -3.0, "contrat_signe": -5.0,
	"bain_soufre": -6.0, "automate_pas": -5.0, "gorgoth_cri": -1.0, "spectre_givre_cri": -4.0,
	"cocyte_vent_coup": -4.0,
	# V71 : l'Île de Montjoie (slimes, grenouilles géantes, gobelins, navets fuyards, mimiques) et les compagnons
	"slime_saut": -8.0, "slime_mort": -5.0, "slime_roi_cri": 0.0, "slime_divise": -2.0, "grenouille_coasse": -3.0,
	"grenouille_langue": -4.0, "grenouille_avale": -2.0, "grenouille_recrache": -2.0, "gobelin_cri": -4.0, "gobelin_mort": -4.0,
	"gobelin_chef_cri": -2.0, "navet_cri": -6.0, "navet_attrape": -5.0, "mimique_morsure": -3.0, "mimique_reveil": -3.0,
	"eclair": -1.0, "eclair_rate": -3.0, "charge_chevalier": -3.0, "chute_armure": -3.0,
	"alerte_cloche": -8.0, "guilde_tampon": -2.0, "rang_monte": -3.0, "cristal_mesure": -4.0, "soin": -4.0, "benediction": -4.0,
	"pas_armure": -6.0, "rocher_roule": -2.0, "piege_dalle": -3.0, "fleche_piege": -3.0, "levier": -4.0, "cristal_retour": -3.0,
	"porte_donjon": -3.0, "moulin": -6.0, "coffre_pieces": -4.0, "lit_dodo": -5.0, "luth": -5.0,
	# V75 : l'Île du Boucan (robots de Lisse & Fils, drones-huissiers, la Grande Pelleteuse, champignards, animaux)
	"robot_bip": -8.0, "robot_servo": -7.0, "robot_pas": -8.0, "robot_mort": -3.0, "robot_voix": -5.0, "drone_vol": -9.0, "drone_zap": -4.0, "soudure": -5.0, "pelleteuse_cri": 0.0, "pelleteuse_frappe": -1.0, "durite": -2.0, "champignard_pouf": -5.0, "champignard_rire": -6.0, "eternuement": -4.0, "aboiement": -5.0, "aboiement_petit": -6.0, "chat_miaou": -8.0, "pigeon": -7.0,
	"sirene_alerte": -4.0, "radio_jingle": -6.0, "champi_magie": -5.0, "champi_fin": -7.0, "bombe_peinture": -6.0, "foule_acclame": -6.0, "pogo": -6.0,
	# V76 : Astralys (rayon d'accueil, ponts de lumière, hologrammes, soucoupes, apesanteur, Lumens), les compagnons, le chantier naval, l'aéronef
	"rayon_montee": -5.0, "rayon_descente": -5.0, "pont_lumiere": -8.0, "holo_bip": -10.0, "fontaine_holo": -10.0, "cristal_chante": -8.0, "teleporteur": -5.0, "soucoupe_vol": -9.0, "soucoupe_pose": -5.0, "deltaplane_vent": -10.0, "helice_pedale": -8.0, "aeronef_moteur": -8.0, "aeronef_evolue": -5.0, "bateau_vapeur": -8.0, "bateau_cristal": -10.0, "bateau_evolue": -5.0, "confettis_canon": 0.0, "scie": -3.0, "marteau_chantier": -2.0, "miaou": -7.0, "ronron": -3.0, "couinement_rat": -9.0, "groin": -7.0, "grouik": -6.0, "creuse_cochon": -6.0, "sifflet_compagnons": -9.0, "etoile_filante": -7.0, "meteorite_impact": -4.0, "apesanteur_saut": -8.0, "anneau_passe": -7.0, "glorb_rire": -6.0, "lumen_salut": -8.0,
	"chant_0": -5.0, "chant_1": -5.0, "chant_2": -5.0, "chant_3": -5.0, "chant_4": -5.0,
	# V90 : les dinosaures de l'Île Pixelithique
	"raptor_cri": -6.0, "raptor_fuite": -8.0, "trice_grogne": -4.0, "trice_fuite": -6.0, "anky_grogne": -4.0, "anky_fuite": -6.0,
	"ptero_cri": -7.0, "trex_rugit": 0.0, "trex_ronfle": -6.0, "trex_pas": -3.0, "longcou_cri": -6.0,
	# V91 : l'Île de Larsen (le djembé du Camp des Fleurs, le carillon de la Colline du Feedback, l'effet Larsen)
	"djembe": -4.0, "carillon": -6.0, "larsen": -8.0,
	# V93 : le Festival du Larsen (le feu d'artifice)
	"artifice_sifflet": -10.0, "artifice_boum": -4.0,
	# V94 : Néopolis (les voitures volantes, le monorail, l'ascenseur, les distributeurs, le robot, l'arcade, les hologrammes)
	"voiture_volante": -6.0, "glisseur_passe": -9.0, "klaxon_neo": -8.0, "portiere_neo": -8.0, "monorail": -6.0, "ascenseur_tour": -6.0, "distributeur": -5.0, "robot_nouilles": -6.0, "arcade": -7.0, "hologramme": -7.0,
	# V97 : l'Île Al Dente (l'éruption, les gouttes de sauce, le Couvercle Sacré, la louche)
	"eruption": -2.0, "splotch": -6.0, "couvercle": -4.0, "louche": -6.0,
	# V252 : les Grelottins (la Glacière, sous Pogo-les-Glaces)
	"grelottin_rire": -9.0, "grelottin_ouille": -8.0, "grelottin_pouf": -7.0, "grelottin_boude": -8.0, "caisse_pousse": -8.0, "bloc_pousse": -7.0, "aiguille_brise": 2.0, "aiguille_chute": -2.0, "bloc_glisse": -8.0, "grelot": -6.0, "gros_grelot_rire": -4.0, "gros_grelot_ouille": -4.0, "gros_grelot_boude": -4.0,
}
const STRIDE: float = 0.72          # un pas tous les 72 cm

var main: Node
var variants: Dictionary = {}       # nom -> [AudioStream]
var _pool3d: Array = []
var _pool2d: Array = []
var _i3: int = 0
var _i2: int = 0
var _rng := RandomNumberGenerator.new()
var _walked: float = 0.0
var _last_pos: Vector3 = Vector3.INF
var _paddle: float = 0.0
var last_played: String = ""        # pour les tests
var played: Dictionary = {}         # nom -> nombre de fois joué (pour les tests)
var surface: String = ""


func setup(main_node: Node) -> void:
	main = main_node
	_rng.randomize()
	var bus: int = AudioServer.get_bus_index("Bruitages")
	if bus < 0:
		AudioServer.add_bus()
		bus = AudioServer.bus_count - 1
		AudioServer.set_bus_name(bus, "Bruitages")
		AudioServer.set_bus_send(bus, "Master")
	for i in range(16):
		var p := AudioStreamPlayer3D.new()
		p.name = "Bruitage3D_%d" % i
		p.bus = "Bruitages"
		p.unit_size = 4.0
		p.max_distance = 45.0
		p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		add_child(p)
		_pool3d.append(p)
	for i in range(6):
		var q := AudioStreamPlayer.new()
		q.name = "Bruitage2D_%d" % i
		q.bus = "Bruitages"
		add_child(q)
		_pool2d.append(q)
	for name in DB:
		_variants(str(name))


## V284 : six bruitages demandés n'existaient pas (et play() se taisait) : les portes de la capsule, des cabines et
## d'Ombrelac, l'enclume du phare de Hautefond, les pages, les boutons… Ils prennent un son qui existe.
const ALIAS := {"porte": "porte_ouvre", "enclume": "forge_marteau", "page": "carte", "pop": "confettis", "clic": "dalle_clic", "installe": "equiper"}


func _variants(name: String) -> Array:
	name = str(ALIAS.get(name, name))
	if variants.has(name):
		return variants[name]
	var list: Array = []
	for k in range(1, 9):
		var path: String = DIR + "%s_%d.ogg" % [name, k]
		if not ResourceLoader.exists(path):
			# V251 : un son tout neuf, pas encore importé (la copie de contrôle du casque) : lu directement
			if FileAccess.file_exists(path):
				var brut: AudioStreamOggVorbis = AudioStreamOggVorbis.load_from_file(ProjectSettings.globalize_path(path))
				if brut != null:
					list.append(brut)
					continue
			break
		list.append(load(path))
	variants[name] = list
	return list


## Joue un bruitage. at = position dans le monde (null : son d'interface, sans position).
func play(name: String, at: Variant = null, db: float = 0.0, pitch_spread: float = 0.08) -> void:
	var list: Array = _variants(name)
	if list.is_empty():
		return
	var stream: AudioStream = list[_rng.randi() % list.size()]
	var vol: float = float(DB.get(name, 0.0)) + db
	var pitch: float = 1.0 + _rng.randf_range(-pitch_spread, pitch_spread)
	last_played = name
	played[name] = int(played.get(name, 0)) + 1
	if at == null:
		var q: AudioStreamPlayer = _pool2d[_i2]
		_i2 = (_i2 + 1) % _pool2d.size()
		q.stream = stream
		q.volume_db = vol
		q.pitch_scale = pitch
		q.play()
		return
	var p: AudioStreamPlayer3D = _pool3d[_i3]
	_i3 = (_i3 + 1) % _pool3d.size()
	p.global_position = at
	p.stream = stream
	p.volume_db = vol
	p.pitch_scale = pitch
	var d: Node = main.get("donjon_v35")
	var mv: Node = main.get("maisons_v81")
	var house: bool = mv != null and bool(mv.get("inside"))
	p.bus = "Ambiance_grotte" if d != null and d.is_inside(at) and not house and AudioServer.get_bus_index("Ambiance_grotte") >= 0 else "Bruitages"
	p.play()


## Joué à la position du joueur.
func here(name: String, db: float = 0.0) -> void:
	play(name, main._player_pos_v27() + Vector3.UP * 0.8, db)


# =================================================================== pas et barque

func _process(delta: float) -> void:
	if main == null or not bool(main.game_started):
		_last_pos = Vector3.INF
		return
	# V54 : en vol sur Ventaile, pas de pas (les ailes s'entendent, voir ciel_v54.gd)
	var sky: Node = main.get("ciel_v54")
	if sky != null and bool(sky.riding):
		_last_pos = Vector3.INF
		return
	var ae: Node = main.get("aeronef_v76")
	if ae != null and bool(ae.riding):
		_last_pos = Vector3.INF
		return
	# V55 : en nageant, pas de pas (les brasses s'entendent, voir mer_v55.gd)
	var sea: Node = main.get("mer_v55")
	if sea != null and bool(sea.swimming):
		_last_pos = Vector3.INF
		return
	var boat: Node = main.get("boat_v29")
	if boat != null and bool(boat.driving):
		_last_pos = Vector3.INF
		# La rame : un clapotis à chaque coup de rame, plus rapproché quand on va vite.
		var spd: float = absf(float(boat.speed))
		if spd > 0.4:
			_paddle -= delta * clampf(spd / 3.0, 0.4, 1.4)
			if _paddle <= 0.0:
				_paddle = 1.1
				play("rame", boat.hull.global_position + Vector3.UP * 0.2)
		return
	var body: CharacterBody3D = main.vr_body if bool(main.xr_active) else main.pc_body
	if body == null:
		return
	var pos: Vector3 = body.global_position
	if _last_pos == Vector3.INF or pos.distance_to(_last_pos) > 3.0:
		_last_pos = pos
		return
	var step: float = Vector2(pos.x - _last_pos.x, pos.z - _last_pos.z).length()
	_last_pos = pos
	# L'image peut être plus rapide que la physique : une image sans déplacement ne remet
	# pas le compteur à zéro ; seul le saut (pieds en l'air) le fait.
	if not body.is_on_floor():
		_walked = minf(_walked, STRIDE * 0.5)
		return
	if step < 0.0005:
		return
	_walked += step
	if _walked >= STRIDE:
		_walked = 0.0
		surface = _surface(body)
		play("pas_" + surface, pos + Vector3.UP * 0.05, 0.0, 0.1)


## La matière sous les pieds : d'après le corps physique touché, sinon l'altitude.
func _surface(body: CharacterBody3D) -> String:
	var pos: Vector3 = body.global_position
	var space := body.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(pos + Vector3.UP * 0.4, pos + Vector3.DOWN * 1.2, 1, [body.get_rid()])
	var hit := space.intersect_ray(q)
	var name: String = str(hit.collider.name) if not hit.is_empty() and hit.collider != null else ""
	var d: Node = main.get("donjon_v35")
	if d != null and d.is_inside(pos):
		return "pierre"
	if name.contains("Ponton") or name.begins_with("Interieur_") or name.begins_with("Elfes_collision") or name.contains("Tronc"):
		return "bois"
	# V54 : la Citadelle (pierre), le nid (pierre), la prairie de l'île flottante (herbe)
	if name.begins_with("Ciel_chateau") or name.begins_with("Nid_collision"):
		return "pierre"
	if name.begins_with("Ciel_sol"):
		return "herbe"
	# V55 : sous le dôme de l'Atlantide, tout est marbre et mosaïque
	var sea2: Node = main.get("mer_v55")
	if sea2 != null and sea2.atl != null and sea2.atl.in_dome(pos + Vector3.UP * 0.9):
		return "pierre"
	if name.begins_with("Donjon") or name.begins_with("Nains_collision") or name.begins_with("Falaise") or name.begins_with("Village_collision") or name.begins_with("Royaume"):
		return "pierre"
	var h: float = main._height_at(pos.x, pos.z)
	if h < -0.12:
		return "eau"
	if name.begins_with("Sol_nains"):
		# Le dallage de la terrasse de Forgefer est posé sur le sol de l'île.
		var n: Node = main.get("nains_v46")
		if n != null and n.forge_root != null:
			var c: Vector3 = (n.forge_root as Node3D).global_position
			if Vector2(pos.x - c.x, pos.z - c.z).length() < float(n.ile.TERRACE_SIZE) - 1.0 and absf(pos.y - c.y) < 2.5:
				return "pierre"
		return "sable" if h < 1.2 else "cendre"
	if h < 1.4:
		return "sable"
	return "herbe"
