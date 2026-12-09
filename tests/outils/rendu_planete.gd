extends SceneTree
## V222 : des images d'atelier d'Ysmara, la nouvelle planète, sans le reste du jeu : son sol (planete_v222/
## sol.gd), son ciel (ciel.gd), vus de près dans chaque région, le jour et la nuit, de haut, et de l'espace.
## Arguments : DOSSIER [tout | le nom d'une vue].
## Le rendu passe par OpenGL (xvfb) : c'est une approximation du jeu (Forward+ sur le PC).

const Sol = preload("res://scripts/planete_v222/sol.gd")
const Ciel = preload("res://scripts/planete_v222/ciel.gd")
const Decor = preload("res://scripts/planete_v222/decor.gd")
const Voyage = preload("res://scripts/planete_v222/voyage.gd")
const Ville = preload("res://scripts/planete_v222/mycelia.gd")
const Pogo = preload("res://scripts/planete_v222/pogo.gd")
const CorpsG = preload("res://scripts/givres_v224/corps.gd")
const FICHES_G := "res://scripts/pnj/givres_habitants_v224.gd"


## Un faux « main » pour l'atelier : notre monde n'est pas chargé, on lui invente un relief d'îles (pour
## l'image de notre monde vu de l'espace).
class FauxMain:
	extends Node
	var fn := FastNoiseLite.new()

	func _height_at(x: float, z: float) -> float:
		var d: float = Vector2(x - 311.0, z - 495.0).length()
		return fn.get_noise_2d(x * 0.6, z * 0.6) * 160.0 + 40.0 - d * 0.03
const CENTRE := Vector3(0, 0, 8000)

var out: String = ""
var quoi: String = "tout"
var n_img: int = 0
var sol: Node3D
var ciel: Node3D
var decor: Node3D
var brins: Node3D
var voyage: Node3D
var ville: Node3D
var pogo: Node3D
var grouille: Node3D
var vertige: Node3D
var ile: Node3D
var cam: Camera3D

## [nom, œil (par rapport au centre ; y : au-dessus du sol, ou absolu si > 900), cible, heure, espace]
var VUES: Array = [
	["cratere", Vector3(30, 14, 150), Vector3(0, 6, -40), 10.0, 0.0],
	["jungle", Vector3(-880, 4, 120), Vector3(-1100, 10, 40), 10.5, 0.0],
	["jungle_nuit", Vector3(-880, 4, 120), Vector3(-1100, 10, 40), 22.5, 0.0],
	["desert", Vector3(150, 6, 880), Vector3(380, 30, 1250), 16.0, 0.0],
	["desert_canyon", Vector3(-300, 3, 1100), Vector3(-200, 20, 1400), 9.0, 0.0],
	["banquise", Vector3(60, 5, -760), Vector3(180, 150, -1350), 11.0, 0.0],
	["banquise_pres", Vector3(46, 2.2, -792), Vector3(70, 5, -840), 11.0, 0.0],
	["banquise_nuit", Vector3(60, 5, -760), Vector3(180, 150, -1350), 23.5, 0.0],
	["recifs", Vector3(1000, 4, -80), Vector3(1500, -40, -150), 18.2, 0.0],
	["bord", Vector3(-1900, 8, 300), Vector3(-2400, -200, 400), 14.0, 0.0],
	["haut", Vector3(0, 1600, 2900), Vector3(0, 0, 0), 10.0, 0.0],
	["espace", Vector3(0, 5200, 7200), Vector3(0, 0, 0), 10.0, 1.0],
	["sol_cratere", Vector3(60, 1.7, 60), Vector3(72, 0.3, 48), 15.0, 0.0],
	["sol_jungle", Vector3(-700, 1.7, 100), Vector3(-712, 0.3, 90), 15.0, 0.0],
	["sol_desert", Vector3(150, 1.7, 700), Vector3(162, 0.3, 712), 15.0, 0.0],
	["sol_glace", Vector3(100, 1.7, -600), Vector3(112, 0.3, -612), 15.0, 0.0],
	["sol_recifs", Vector3(700, 1.7, -100), Vector3(712, 0.3, -110), 15.0, 0.0],
	["sol_recifs_nuit", Vector3(700, 1.7, -100), Vector3(712, 0.3, -110), 23.0, 0.0],
	["vaisseau", Vector3(14, 3, 16), Vector3(0, 3, 0), 16.5, 0.0],
	["vaisseau_dedans", Vector3(0, 0, 0), Vector3(0, 0, 0), 16.5, 0.0],
	["vaisseau_dessous", Vector3(0, 0, 0), Vector3(0, 0, 0), 10.5, 0.0],
	["rover", Vector3(0, 0, 0), Vector3(0, 0, 0), 15.5, 0.0],
	["rover_arriere", Vector3(0, 0, 0), Vector3(0, 0, 0), 10.5, 0.0],
	["rover_volant", Vector3(0, 0, 0), Vector3(0, 0, 0), 11.0, 0.0],
	["rover_nuit", Vector3(0, 0, 0), Vector3(0, 0, 0), 23.0, 0.0],
	["voyage_terre", Vector3(0, 14000, -3500), Vector3(311, 0, -7505), 10.0, 1.0],
	["voyage_arrivee", Vector3(0, 2400, 1100), Vector3(0, 0, 0), 10.0, 0.0],
	["mycelia", Vector3(-865, 5, 84), Vector3(-950, 9, 80), 17.5, 0.0],
	["mycelia_place", Vector3(-938, 2.2, 108), Vector3(-955, 6, 70), 11.0, 0.0],
	["mycelia_haut", Vector3(-900, 60, 170), Vector3(-950, 5, 80), 10.0, 0.0],
	["mycelia_nuit", Vector3(-915, 3, 100), Vector3(-950, 10, 78), 23.0, 0.0],
	["pogo", Vector3(-114, 5.0, -768), Vector3(-120, 5, -822), 15.0, 0.0],
	["pogo_place", Vector3(-108, 1.8, -796), Vector3(-121, 4.5, -822), 11.0, 0.0],
	["pogo_scene", Vector3(-115.5, 2.3, -850.5), Vector3(-120.5, 2.3, -865), 20.3, 0.0],
	["pogo_haut", Vector3(-85, 55, -745), Vector3(-120, 0, -825), 10.0, 0.0],
	["pogo_nuit", Vector3(-104, 2.4, -790), Vector3(-121, 5.0, -824), 23.0, 0.0],
	# V252 : le quartier de la Glacière (à l'ouest de Pogo)
	["glaciere_haut", Vector3(-200, 70, -740), Vector3(-290, 0, -822), 10.0, 0.0],
	["glaciere_rue", Vector3(-223, 1.8, -821.5), Vector3(-330, 3.5, -820), 15.0, 0.0],
	["glaciere_place", Vector3(-322, 1.8, -814), Vector3(-357, 3.5, -820), 13.0, 0.0],
	["glaciere_patinoire", Vector3(-268, 2.4, -817), Vector3(-276, 1.5, -797), 14.0, 0.0],
	["glaciere_maisons", Vector3(-246, 1.8, -817), Vector3(-256, 3.5, -828), 11.0, 0.0],
	["glaciere_nuit", Vector3(-226, 1.8, -818), Vector3(-330, 3.5, -820), 23.0, 0.0],
	["glaciere_grille", Vector3(-350.5, 1.8, -820.5), Vector3(-357, 1.4, -820), 12.0, 0.0],
	["glaciere_grelottin", Vector3(-358.2, 1.25, -819.9), Vector3(-360.4, 1.0, -819.6), 12.0, 0.0],
	["grouille_gueule", Vector3(478, 3.0, 652), Vector3(550, 8, 750), 15.0, 0.0],
	["grouille_place", Vector3(520, 3.0, 720), Vector3(556, 4.0, 760), 11.0, 0.0],
	["grouille_haut", Vector3(470, 60, 660), Vector3(550, 0, 750), 10.0, 0.0],
	["grouille_bricole", Vector3(551, 2.6, 766), Vector3(548, 4.2, 786), 14.0, 0.0],
	["grouille_nuit", Vector3(533, 3.0, 728), Vector3(552, 4.5, 753), 23.0, 0.0],
	["vertige_haut", Vector3(955, 80, 130), Vector3(900, 22, 255), 10.0, 0.0],
	["vertige_place", Vector3(881.7, 2.2, 221.4), Vector3(904, 27, 232), 11.0, 0.0],
	["vertige_guilde", Vector3(902.8, 1.8, 217.5), Vector3(916, 26, 192), 14.0, 0.0],
	["vertige_gouffre", Vector3(882, 2.0, 290.8), Vector3(887.5, 30, 314.4), 15.0, 0.0],
	["vertige_entree", Vector3(787.6, 2.0, 212.8), Vector3(904, 27, 232), 10.0, 0.0],
	["vertige_maisons", Vector3(937.3, 2.0, 218.3), Vector3(962.2, 25, 205.3), 16.0, 0.0],
	["vertige_nuit", Vector3(881.7, 2.2, 221.4), Vector3(904, 27, 232), 23.0, 0.0],
	["pogo_gens", Vector3(-120.5, 1.5, -809.5), Vector3(-121.5, 1.25, -816), 13.0, 0.0],
	["anneaux", Vector3(0, 950, 300), Vector3(0, 0, 0), 12.0, 0.0],
	# V255 : le Bourlingueur brise une aiguille de glace (quatre images : avant, le choc, les éclats, après)
	["aiguille", Vector3(46, 2.2, -792), Vector3(70, 5, -840), 11.0, 0.0],
	["anneaux_pres", Vector3(150, 25, 880), Vector3(380, 30, 1250), 12.0, 0.0],
	# V257 : Haute-Gelée, l'île des Blobs (« hg_ » : l'œil et la cible tels quels, au-dessus du centre)
	["hg_cratere", Vector3(25, 3.5, 40), Vector3(-70, 400, -150), 10.5, 0.0],
	["hg_pogo", Vector3(-108, 3.0, -760), Vector3(-70, 330, -150), 15.0, 0.0],
	["hg_haut", Vector3(170, 620, 110), Vector3(-70, 420, -150), 10.0, 0.0],
	["hg_cascade", Vector3(150, 330, 40), Vector3(60, 330, -150), 16.0, 0.0],
	["hg_place", Vector3(-55, 431.8, -128), Vector3(-72, 434.0, -152), 10.5, 0.0],
	["hg_palais", Vector3(-70, 431.8, -203), Vector3(-70, 440, -250), 15.5, 0.0],
	["hg_maisons", Vector3(-32, 431.8, -126), Vector3(-6, 433.5, -150), 9.5, 0.0],
	["hg_tele", Vector3(-63, 432.2, -16), Vector3(-70, 434, -120), 17.5, 0.0],
	["hg_nuit", Vector3(-62, 431.8, -106), Vector3(-70, 434.5, -170), 23.0, 0.0],
	["hg_cercle", Vector3(-20, 2.2, -12), Vector3(-30, 0.6, -24), 11.0, 0.0],
	# V258 : le palais (ouvert), la salle du trône, le roi, ses chapeaux ; la salle des Anciens
	["hg_portail", Vector3(-63, 432.9, -207), Vector3(-70, 436.2, -232), 10.5, 0.0],
	["hg_trone", Vector3(-67.8, 432.9, -241), Vector3(-70, 434.2, -256), 11.0, 0.0],
	["hg_roi", Vector3(-68.6, 433.8, -250.6), Vector3(-70, 433.6, -255.3), 11.0, 0.0],
	["hg_chapeaux", Vector3(-68.5, 432.9, -250.5), Vector3(-61, 432.6, -253.5), 11.0, 0.0],
	["hg_salle", Vector3(-71.4, 401.8, -228.1), Vector3(-70, 403.8, -236), 11.0, 0.0],
	["hg_miroir", Vector3(-74.2, 402.0, -232.5), Vector3(-81.6, 402.4, -233.0), 11.0, 0.0],
	["hg_salle_haut", Vector3(-67, 408.0, -232), Vector3(-70, 400.5, -236), 11.0, 0.0],
	["hg_salle_dessus", Vector3(-70, 410.5, -235.5), Vector3(-70, 400, -236), 11.0, 0.0],
	# V261 : la capitale des Blobs (les trois îles-quartiers, les ponts, la Halle, la Grande Louche)
	["hg_capitale", Vector3(60, 700, 200), Vector3(-70, 415, -150), 10.0, 0.0],
	# V262 : les monuments (l'avenue des Processions, l'Arche, l'Opéra, le musée, l'Académie, l'observatoire)
	["hg_monuments", Vector3(-10, 520, 40), Vector3(-90, 430, -80), 12.0, 0.0],
	["hg_avenue", Vector3(-70, 433.5, -108), Vector3(-70, 437, -36), 10.0, 0.0],
	["hg_arche", Vector3(-70, 431.8, -24), Vector3(-70, 438, -90), 17.0, 0.0],
	["hg_opera", Vector3(-74, 432, -50), Vector3(-36, 440, -52), 11.0, 0.0],
	["hg_opera_salle", Vector3(-47, 433.5, -52), Vector3(-28, 434, -52), 20.5, 0.0],
	["hg_musee", Vector3(-65, 432, -46), Vector3(-99, 436, -53), 15.0, 0.0],
	["hg_musee_salle", Vector3(-92.5, 432.2, -53), Vector3(-107, 433, -53), 11.0, 0.0],
	["hg_academie", Vector3(-131, 434, -124.7), Vector3(-168, 438, -109.5), 16.0, 0.0],
	["hg_academie_salle", Vector3(-152.97, 432.3, -111.2), Vector3(-156.84, 431.6, -102.24), 15.0, 0.0],
	["hg_observatoire", Vector3(-172.6, 439, -107.6), Vector3(-70, 432, -150), 18.0, 0.0],
	["hg_tour", Vector3(-161.4, 433, -88.5), Vector3(-180.9, 439, -104.2), 16.0, 0.0],
	["hg_coupole", Vector3(-181.9, 444.6, -106.6), Vector3(-180.5, 445.5, -103.3), 22.0, 0.0],
	["hg_opera_loin", Vector3(-76, 435, -78), Vector3(-36, 440, -52), 11.0, 0.0],
	["hg_arche_loin", Vector3(-75, 431.7, -52), Vector3(-70, 439, -33.5), 17.0, 0.0],
	["hg_capitale_nuit", Vector3(60, 560, 250), Vector3(-70, 425, -150), 22.0, 0.0],
	["hg_pont_bulles", Vector3(32.3, 431.8, -212.7), Vector3(112.3, 431.0, -262.0), 10.0, 0.0],
	["hg_bulles", Vector3(97.8, 428.8, -253.1), Vector3(112.3, 430.5, -262.0), 10.5, 0.0],
	["hg_marche", Vector3(-182.7, 429.7, 35.4), Vector3(-194.7, 431.0, 55.0), 11.0, 0.0],
	["hg_marche_dehors", Vector3(-166.5, 429.8, 9.0), Vector3(-189.5, 434.0, 46.5), 17.5, 0.0],
	["hg_pont_marche", Vector3(-137.5, 431.8, -38.9), Vector3(-189.5, 433.0, 46.5), 18.0, 0.0],
	["hg_artisans", Vector3(-217.4, 426.8, -300.9), Vector3(-240.7, 428.0, -324.3), 10.0, 0.0],
	# V263 : la cour et les fêtes (la relève sur l'avenue, la fête et le kiosque la nuit, le Jardin des Jeux)
	["hg_releve", Vector3(-65.5, 433.2, -101.0), Vector3(-70.5, 431.0, -76.0), 10.45, 0.0],
	["hg_ceremonie", Vector3(-62.0, 434.0, -195.0), Vector3(-70.0, 431.5, -210.0), 10.0, 0.0],
	["hg_fete", Vector3(-48.0, 444.0, -128.0), Vector3(-78.0, 431.0, -146.0), 22.5, 0.0],
	["hg_kiosque", Vector3(-77.6, 433.4, -141.4), Vector3(-84.2, 431.8, -135.9), 22.5, 0.0],
	["hg_jeux", Vector3(5.0, 439.0, -115.0), Vector3(24.1, 431.0, -105.7), 11.0, 0.0],
	["hg_jeux_course", Vector3(14.0, 433.5, -103.0), Vector3(30.0, 432.5, -108.0), 11.0, 0.0],
	# V264 : le Port des Nuages (ouvert ; fermé sous les ronces), l'allée des Ambassades, le port la nuit
	["hg_port", Vector3(-173.5, 433.0, -197.7), Vector3(-204.4, 432.0, -211.9), 11.0, 0.0],
	["hg_port_loin", Vector3(-237.5, 445.0, -254.7), Vector3(-193.5, 431.0, -206.9), 16.0, 0.0],
	["hg_port_ronces", Vector3(-173.5, 433.0, -197.7), Vector3(-204.4, 432.0, -211.9), 11.0, 0.0],
	["hg_ambassades", Vector3(-129.9, 432.6, -177.6), Vector3(-161.7, 431.5, -192.2), 10.0, 0.0],
	["hg_port_nuit", Vector3(-237.5, 445.0, -254.7), Vector3(-193.5, 431.0, -206.9), 21.5, 0.0],
	# V259 : les yeux de pierre (Mycélia : ouvert ; Vertige : fermé) ; « oeil_ » : l'œil et la cible par rapport à l'œil
	["oeil_mycelia", Vector3(2.6, 1.6, 0.9), Vector3(-0.4, 0, 0), 11.0, 0.0],
	["oeil_mycelia_nuit", Vector3(3.0, 1.5, 1.7), Vector3(0, 0.2, 0), 22.5, 0.0],
	["oeil_mycelia_rayon", Vector3(-1.0, 2.0, 10.0), Vector3(14, 7, -2), 18.5, 0.0],
	["oeil_vertige", Vector3(1.4, 1.6, -1.6), Vector3(0, 0, 0), 10.0, 0.0],
]


class FaussePlanete extends Node3D:
	var sol: Node3D
	var decor: Node3D
	var CENTRE: Vector3
	var construite: bool = true
	func hauteur(x: float, z: float) -> float:
		return sol.hauteur(x, z)
	func dire(_t: String, _s: float = 0.0) -> void:
		pass


var rover: Node3D
var yeux_rendu: Dictionary = {}
var calmes: Array = []


func _initialize() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	out = a[0] if a.size() > 0 else "/tmp/rendu_planete"
	quoi = a[1] if a.size() > 1 else "tout"
	# V256 : « calmes » (0,0.5,1) : chaque vue une fois par réglage du grain du sol (la mousse, les récifs)
	if a.size() > 2 and a[2] != "":
		calmes = Array(a[2].split(","))
	DirAccess.make_dir_recursive_absolute(out)
	var monde := Node3D.new()
	root.add_child(monde)
	sol = Sol.new()
	monde.add_child(sol)
	var t0: int = Time.get_ticks_msec()
	if not sol.charger(CENTRE):
		print("RENDU la carte ne se charge pas")
		quit(1)
		return
	print("RENDU carte chargée en %d ms" % (Time.get_ticks_msec() - t0))
	t0 = Time.get_ticks_msec()
	sol.construire()
	print("RENDU sol construit en %d ms" % (Time.get_ticks_msec() - t0))
	decor = Decor.new()
	monde.add_child(decor)
	decor.setup(sol)
	ville = Ville.new()
	monde.add_child(ville)
	ville.construire(sol)
	decor.zones_libres.append([Vector2(ville.centre.x, ville.centre.z), 74.0])
	print("RENDU Mycélia : %d points, %d places, %d portes" % [ville.points.size(), ville.spots.size(), ville.doors.size()])
	pogo = Pogo.new()
	monde.add_child(pogo)
	pogo.construire(sol)
	decor.zones_libres.append([Vector2(pogo.centre.x, pogo.centre.z), 103.0])
	decor.zones_libres.append_array(pogo.zones_glaciere())
	# V252 : le Grelottin qui guette derrière la grille de la Glacière (sorti de sa cachette, pour l'image)
	var grel: Node3D = load("res://scripts/planete_v222/grelottin.gd").new()
	monde.add_child(grel)
	grel.construire(Color(0.9, 0.15, 0.2))
	grel.guetter(null, pogo.glaciere["glaciere_xf"], float(pogo.glaciere["grille_b"]))
	grel.set("_etat", "regarde")
	grel.tick(0.1, (pogo.glaciere["glaciere_xf"] as Transform3D) * Vector3(0.0, 1.5, 4.0))
	grouille = load("res://scripts/planete_v222/grouillebourg.gd").new()
	monde.add_child(grouille)
	grouille.construire(sol)
	decor.zones_libres.append([Vector2(grouille.centre.x, grouille.centre.z), 96.0])
	print("RENDU Grouillebourg : %d points, %d places, %d portes, relief %s" % [grouille.points.size(), grouille.spots.size(), grouille.doors.size(), str(grouille.rouages_perdus)])
	vertige = load("res://scripts/planete_v222/vertige.gd").new()
	monde.add_child(vertige)
	var tv: int = Time.get_ticks_msec()
	vertige.construire(sol)
	decor.zones_libres.append([Vector2(vertige.centre.x, vertige.centre.z), 104.0])
	print("RENDU Vertige : %d points, %d places, %d portes, bord à %.0f m, plaques %s, en %d ms" % [vertige.points.size(), vertige.spots.size(), vertige.doors.size(), vertige.bord_treuil, str(vertige.plaques_perdues), Time.get_ticks_msec() - tv])
	# V257 : Haute-Gelée (et quelques Dignitaires posés sur la place, pour les images)
	ile = load("res://scripts/planete_v222/ile_blobs.gd").new()
	monde.add_child(ile)
	var ti: int = Time.get_ticks_msec()
	ile.construire(sol)
	print("RENDU Haute-Gelée : %d points, %d places, %d maisons, %d boutiques, en %d ms" % [ile.points.size(), ile.spots.size(), ile.maisons.size(), ile.portes_v257.size(), Time.get_ticks_msec() - ti])
	# (le cercle de lumière du cratère, que blobs.gd pose)
	var bl: Node3D = load("res://scripts/planete_v222/blobs.gd").new()
	monde.add_child(bl)
	bl._cercle_cratere(sol)
	# V259 : les yeux de pierre de Mycélia (ouvert, son rayon vers l'île) et de Vertige (fermé)
	var Oeil = load("res://scripts/planete_v222/oeil_ancien_v259.gd")
	for yv in [[ville, 5.6, true, Color(0.55, 0.4, 0.65)], [vertige, 3.3, false, Color(0.25, 0.25, 0.32)]]:
		var vc: Node3D = yv[0]
		var vi := Vector3(ile.centre.x - vc.centre.x, 0, ile.centre.z - vc.centre.z).normalized()
		var interdits: Array = []
		if vc == ville:
			for k in range(7):
				interdits.append(rad_to_deg(TAU * k / 7.0 + 0.3))
		var po: Vector3 = Oeil.placer(vc.centre, vc.spots, float(yv[1]), rad_to_deg(atan2(vi.z, vi.x)), interdits)
		po.y = sol.hauteur(po.x, po.z)
		var oe: Node3D = Oeil.new()
		monde.add_child(oe)
		oe.position = po
		oe.construire("essai", yv[3], vi, ile.centre + Vector3(0, -60.0, 0))
		if bool(yv[2]):
			oe.ouvrir(false)
			oe._ouv = 1.0
			oe._poser()
			oe._rayon_t = 2.0
			oe.tick(0.01)
		yeux_rendu["mycelia" if vc == ville else "vertige"] = po
		print("RENDU œil de pierre à %s" % str(po - CENTRE))
	var fiches: Array = load("res://scripts/pnj/blobs_habitants_v257.gd").all_profiles()
	var Pb = load("res://scripts/pnj/pnj_blob_v257.gd")
	var poses: Array = ["fontaine_1", "fontaine_3", "fontaine_6", "place_banc_2", "garde_1", "garde_2", "garde_3", "palais_perron", "confiserie", "rue_spot_1", "teleporteur", "fontaine_8"]
	for i in range(fiches.size()):
		var b: Node3D = Pb.new()
		b.profile = fiches[i]
		b.display_name = str(fiches[i]["nom"])
		b._build_body()
		monde.add_child(b)
		var nom_sp: String = "trone" if str(fiches[i]["id"]) == "gloup" else poses[i % poses.size()]
		# (V261 : les habitants des quartiers, à leur place de onze heures ; V262 : HEURE_BLOBS=20.5 pour le soir,
		# l'Opéra)
		var h_pose: float = float(OS.get_environment("HEURE_BLOBS")) if OS.get_environment("HEURE_BLOBS") != "" else 11.0
		if i >= 13:
			for ag in fiches[i].get("agenda", []):
				# (V263 : les tranches qui passent minuit, la fête de 22 h à 3 h)
				var dans_h: bool = (float(ag[0]) <= h_pose and h_pose < float(ag[1])) if float(ag[0]) < float(ag[1]) else (h_pose >= float(ag[0]) or h_pose < float(ag[1]))
				if dans_h:
					nom_sp = str(ag[2][0]) if ag[2] is Array else str(ag[2])
		var sp: Dictionary = ile.spots.get(nom_sp, {})
		if not sp.is_empty():
			b.global_position = sp["pos"] + (Vector3(0, 0.44, 0) if str(sp.get("pose", "")) == "assis" else Vector3.ZERO)
			b.set_process(false)
			b.rotation.y = atan2((sp["face"] as Vector3).x, (sp["face"] as Vector3).z)
	brins = load("res://scripts/planete_v222/brins.gd").new()
	monde.add_child(brins)
	brins.construire(sol)
	var zv: Array = [Vector4(ville.centre.x, ville.centre.z, 74.0, 0.0), Vector4(pogo.centre.x, pogo.centre.z, 103.0, 0.0), Vector4(CENTRE.x, CENTRE.z, 9.0, 0.0), Vector4(grouille.centre.x, grouille.centre.z, 96.0, 0.0), Vector4(vertige.centre.x, vertige.centre.z, 100.0, 0.0)]
	for zg in pogo.zones_glaciere():
		zv.append(Vector4((zg[0] as Vector2).x, (zg[0] as Vector2).y, float(zg[1]), 0.0))
	brins.villes(zv)
	print("RENDU Pogo-les-Glaces : %d points, %d places, %d portes" % [pogo.points.size(), pogo.spots.size(), pogo.doors.size()])
	_givres(monde)
	ciel = Ciel.new()
	monde.add_child(ciel)
	ciel.construire(null, null, sol.bruit)
	var fm := FauxMain.new()
	monde.add_child(fm)
	voyage = Voyage.new()
	monde.add_child(voyage)
	voyage.setup(fm)
	voyage.vaisseau.global_position = CENTRE + Vector3(0, 8, 0)
	while not voyage.carte_terre_prete:
		voyage.preparer_terre(50.0)
	voyage.terre.visible = true
	var fp := FaussePlanete.new()
	fp.sol = sol
	fp.decor = decor
	fp.CENTRE = CENTRE
	monde.add_child(fp)
	rover = load("res://scripts/planete_v222/rover.gd").new()
	monde.add_child(rover)
	rover.setup(fp, fm)
	rover.poser(CENTRE.x + 13.0, CENTRE.z - 6.0, 0.5)
	var we := WorldEnvironment.new()
	we.environment = ciel.env
	monde.add_child(we)
	cam = Camera3D.new()
	cam.far = 40000.0
	cam.fov = 68.0
	monde.add_child(cam)
	cam.current = true
	_vues.call_deferred()


## Les Givrés, immobiles, à leur place de la journée (ou du soir : la scène, la fosse), pour les images.
func _givres(monde: Node3D) -> void:
	if not ResourceLoader.exists(FICHES_G) or not ResourceLoader.exists("res://assets/models/characters/hero.glb"):
		return
	var packed: PackedScene = load("res://assets/models/characters/hero.glb")
	var soir: bool = quoi == "pogo_scene"
	var i: int = 0
	for p in load(FICHES_G).all_profiles():
		var lieu: String = str(p.get("rendu_soir" if soir else "rendu_jour", ""))
		if not (pogo.spots as Dictionary).has(lieu):
			continue
		var sp: Dictionary = pogo.spots[lieu]
		var h: Node3D = packed.instantiate()
		monde.add_child(h)
		h.global_position = sp["pos"]
		var f: Vector3 = sp["face"]
		h.rotation.y = atan2(f.x, f.z)
		var look: Dictionary = (p.get("givre", {}) as Dictionary).duplicate()
		look["phase"] = float(i) * 0.37
		CorpsG.habiller(h, look)
		var sk: Array = h.find_children("*", "Skeleton3D", true, false)
		if not sk.is_empty():
			CorpsG.coiffer(sk[0], look)
		var ap: AnimationPlayer = h.find_child("AnimationPlayer", true, false)
		if ap != null and ap.has_animation("Talk_with_Right_Hand_Open") and i % 2 == 0:
			ap.play("Talk_with_Right_Hand_Open")
			ap.seek(0.4 + i * 0.3, true)
			ap.pause()
		i += 1
	print("RENDU %d Givrés posés" % i)


func _vues() -> void:
	for i in 5:
		await process_frame
	for v in VUES:
		if quoi != "tout" and not (str(v[0]) in quoi.split(",")):
			continue
		# (les vues « anneaux » : un diagnostic, chaque anneau du sol d'une couleur ; seulement sur demande)
		if quoi == "tout" and (str(v[0]).begins_with("anneaux") or str(v[0]) == "aiguille"):
			continue
		if str(v[0]) == "aiguille":
			await _aiguille(CENTRE + (v[1] as Vector3), float(v[3]))
			continue
		var oeil: Vector3 = v[1]
		var cible: Vector3 = v[2]
		var p: Vector3 = CENTRE + oeil
		if oeil.y < 900.0 and not str(v[0]).begins_with("hg_") or str(v[0]) in ["hg_cratere", "hg_pogo", "hg_cercle"]:
			p.y = maxf(sol.hauteur(p.x, p.z), 0.0) + oeil.y
		if str(v[0]).begins_with("voyage"):
			# (on regarde depuis le dôme : le vaisseau est là, autour de l'œil)
			voyage.vaisseau.global_transform = Transform3D(Basis(Vector3.UP, 0.3), p - Vector3(0, 2.4, 0))
		var c: Vector3 = CENTRE + cible
		if str(v[0]).begins_with("oeil_"):
			var po2: Vector3 = yeux_rendu["vertige" if str(v[0]).begins_with("oeil_vertige") else "mycelia"]
			p = po2 + oeil
			c = po2 + cible
		if str(v[0]) == "vaisseau":
			voyage.vaisseau.global_transform = Transform3D(Basis(Vector3.UP, 0.6), CENTRE + Vector3(0, 8, 0))
		var nom: String = str(v[0])
		if nom.begins_with("vaisseau_"):
			var vt := Transform3D(Basis(Vector3.UP, 0.6), CENTRE + Vector3(0, 8, 0))
			voyage.vaisseau.global_transform = vt
			voyage.vaisseau.puissance = 0.2
			voyage.vaisseau.animer(0.4)
			if nom == "vaisseau_dedans":
				p = vt * Vector3(0.5, 3.35, 2.2)
				c = vt * Vector3(-0.1, 2.5, -1.5)
			else:
				p = vt * Vector3(5.0, -0.1, 12.5)
				c = vt * Vector3(0, 1.2, 2.0)
		if nom.begins_with("rover"):
			var rt: Transform3D = rover.global_transform
			if nom == "rover_volant":
				p = rt * Vector3(-0.48, 1.95, 0.5)
				c = rt * Vector3(-0.2, 1.3, -6.0)
			elif nom == "rover_arriere":
				p = rt * Vector3(-4.2, 2.4, 5.2)
				c = rt * Vector3(0, 1.1, 0)
			else:
				p = rt * Vector3(4.6, 2.0, -5.0)
				c = rt * Vector3(0, 1.0, 0)
			rover.tick(0.03, 1.0 if nom == "rover_nuit" else 0.0)
			rover.lampe.visible = nom == "rover_nuit"
		ciel.espace = float(v[4])
		ciel.regler(float(v[3]))
		sol.regler_nuit(1.0 - ciel.jour)
		cam.global_position = p
		cam.look_at(c, Vector3.UP)
		sol.suivre(p)
		if str(v[0]).begins_with("anneaux"):
			var tt: Array = [Color.RED, Color.ORANGE, Color.YELLOW, Color.GREEN, Color.CYAN, Color.BLUE, Color.MAGENTA, Color.WHITE]
			for l in range(sol._anneaux.size()):
				var cc: Color = tt[l]
				(sol._anneaux[l][1] as ShaderMaterial).set_shader_parameter("teinte_essai", Vector3(cc.r, cc.g, cc.b))
		# V258 : le palais ouvert (la grille, la porte, la trappe) ; la salle des Anciens : les miroirs
		# prennent leur image au soleil, puis les soleils s'éteignent (comme dans le jeu)
		var pal: Node3D = ile.palais_v258
		if nom.begins_with("hg_") and pal != null:
			pal.appliquer(true, true, "livre")
			if pal.dans_salle(p):
				for m in pal.miroirs:
					var vc: Dictionary = {"pogo": pogo, "mycelia": ville, "vertige": vertige, "grouillebourg": grouille}
					pal.viser(m, (vc[str(m["id"])] as Node3D).centre)
					await process_frame
					await process_frame
				for k2 in 30:
					pal.tick(0.1, p - Vector3(0, 1.6, 0))
		var t1: int = Time.get_ticks_msec()
		decor.tout_construire(p)
		decor.regler_nuit(1.0 - ciel.jour)
		brins.suivre(p)
		brins.regler_nuit(1.0 - ciel.jour)
		ville.regler_nuit(1.0 - ciel.jour)
		pogo.regler_nuit(1.0 - ciel.jour)
		grouille.regler_nuit(1.0 - ciel.jour)
		vertige.regler_nuit(1.0 - ciel.jour)
		ile.regler_nuit(1.0 - ciel.jour)
		print("RENDU décor : %d tuiles, %d choses, %d ms" % [decor.construites, decor.instances, Time.get_ticks_msec() - t1])
		# V264 : le Port des Nuages ouvert (ses vues, sauf « ronces ») ou fermé ; ses bulles dans le ciel
		var port_r: Node3D = ile.get("port_v264")
		if port_r != null and nom.begins_with("hg_"):
			port_r.appliquer((nom.begins_with("hg_port") or nom.begins_with("hg_amb")) and nom != "hg_port_ronces")
			for k4 in 3:
				port_r.tick(1.0 / 30.0, p)
		# V263 : la cour à l'heure de la vue (la relève sur son trajet, la fanfare, les feux) : quelques secondes
		var cour_v: Node3D = ile.get("cour_v263")
		var cour_n: int = 60 if nom in ["hg_releve", "hg_ceremonie", "hg_fete", "hg_kiosque"] else 0
		if cour_v != null and nom.begins_with("hg_"):
			if nom == "hg_ceremonie":
				cour_v.set("_t", 0.0)
				# (devant la grille : la fin du trajet de la relève)
				var fin_c: Vector3 = cour_v.chemin[cour_v.chemin.size() - 1]
				cam.global_position = fin_c + Vector3(7.0, 3.2, 13.0)
				cam.look_at(fin_c + Vector3(0, 1.2, -3.0), Vector3.UP)
			for k3 in max(cour_n, 1):
				var h_c: float = float(v[3])
				if nom == "hg_ceremonie":
					h_c = 10.0 + (float(cour_v.longueur) / 2.0 + 2.2 + k3 / 30.0) / 60.0
				cour_v.tick(1.0 / 30.0, p, h_c)
				if nom == "hg_releve" and not cour_v._defile.is_empty():
					# (la caméra marche devant le détachement, un peu de côté)
					var cap_n: Node3D = cour_v._defile[0][0]
					var fw: Vector3 = Vector3(sin(cap_n.rotation.y), 0, cos(cap_n.rotation.y))
					var dr: Vector3 = fw.cross(Vector3.UP)
					cam.global_position = cap_n.global_position + fw * 6.5 + dr * 2.2 + Vector3(0, 1.7, 0)
					cam.look_at(cap_n.global_position - fw * 3.5 + Vector3(0, 0.9, 0), Vector3.UP)
				if cour_n > 0:
					ciel.avancer(1.0 / 30.0)
					await process_frame
		for k in 8:
			ciel.avancer(1.0 / 30.0)
			await process_frame
		var dans_salle: bool = ile.palais_v258 != null and ile.palais_v258.dans_salle(p)
		ciel.vespa.visible = ciel.vespa.visible and not dans_salle
		ciel.ilo.visible = ciel.ilo.visible and not dans_salle
		if dans_salle:
			ciel.env.ambient_light_energy *= 0.2
		if calmes.is_empty():
			await _shot(str(v[0]))
		for cv in calmes:
			for m in sol.materiaux():
				(m as ShaderMaterial).set_shader_parameter("calme", float(cv))
			for k in 2:
				await process_frame
			await _shot("%s_calme%s" % [str(v[0]), str(cv).replace(".", "")])
	quit()


func _shot(nom: String) -> void:
	await process_frame
	n_img += 1
	var img: Image = root.get_texture().get_image()
	img.save_png("%s/%02d_%s.png" % [out, n_img, nom])
	print("RENDU ", nom, " ", sol.nom_region(cam.global_position.x, cam.global_position.z))


## V255 : une aiguille de glace près de « p0 » (de taille moyenne, avec un chemin dégagé pour y foncer) ;
## le Bourlingueur fonce dessus à 15 m/s ; quatre images, la caméra au bord du chemin.
func _aiguille(p0: Vector3, heure: float) -> void:
	ciel.espace = 0.0
	ciel.regler(heure)
	sol.regler_nuit(1.0 - ciel.jour)
	sol.suivre(p0)
	decor.tout_construire(p0)
	var choix: Dictionary = {}
	var dir := Vector3.ZERO
	var meilleur: float = INF
	for k in decor.aiguilles_v255:
		for a in decor.aiguilles_v255[k]:
			var e: float = float(a["ech"])
			var ap: Vector3 = a["p"]
			var d0: float = Vector2(ap.x - p0.x, ap.z - p0.z).length()
			if e < 0.9 or e > 1.5 or d0 > meilleur:
				continue
			for j in range(8):
				var dj := Vector3(cos(j * TAU / 8.0), 0.0, sin(j * TAU / 8.0))
				var libre: bool = true
				for u in range(-30, 16, 2):
					var q: Vector3 = ap + dj * float(u)
					if absf(sol.hauteur(q.x, q.z) - ap.y) > 3.0 or sol.dans_le_vide(q.x, q.z):
						libre = false
						break
					var b: Dictionary = decor.aiguille_touchee(Vector3(q.x, ap.y, q.z), 3.0)
					if not b.is_empty() and b != a:
						libre = false
						break
				if libre:
					choix = a
					dir = dj
					meilleur = d0
					break
	if choix.is_empty():
		print("RENDU pas d'aiguille avec un chemin dégagé près de ", p0)
		return
	var ap2: Vector3 = choix["p"]
	var e2: float = float(choix["ech"])
	print("RENDU aiguille de taille %.2f à %.0f m de l'œil" % [e2, meilleur])
	var depart: Vector3 = ap2 - dir * 34.0
	rover.poser(depart.x, depart.z, atan2(-dir.x, -dir.z))
	rover.vitesse = 15.0
	var cote: Vector3 = dir.cross(Vector3.UP)
	cam.global_position = ap2 + cote * 19.0 - dir * 6.0
	cam.global_position.y = sol.hauteur(cam.global_position.x, cam.global_position.z) + 4.5
	cam.look_at(ap2 + Vector3.UP * 3.0 * e2 - dir * 2.0, Vector3.UP)
	var n0: int = int(decor.brisees_v255)
	var pris: Array = []
	var apres: int = -1
	for i in range(400):
		rover.gaz = 1.0 if apres < 0 or apres < 40 else 0.0
		rover.avancer(1.0 / 30.0)
		rover.tick(1.0 / 30.0, 0.0)
		ciel.avancer(1.0 / 30.0)
		var dd: float = Vector2(rover.global_position.x - ap2.x, rover.global_position.z - ap2.z).length()
		if apres < 0 and int(decor.brisees_v255) > n0:
			apres = 0
			print("RENDU brisée à %.1f m/s, il roule à %.1f m/s" % [15.0, float(rover.vitesse)])
		if apres < 0 and dd < 11.5 and not "avant" in pris:
			pris.append("avant")
			await _shot("aiguille_avant")
			continue
		if apres >= 0:
			apres += 1
			if apres == 4:
				await _shot("aiguille_choc")
				continue
			if apres == 22:
				await _shot("aiguille_eclats")
				# (la suite sans images : cinq secondes d'un coup, le 4x4 freine)
				var debs: Array = decor.find_children("Eclats_*", "", true, false)
				for k in range(150):
					rover.gaz = 0.0
					rover.avancer(1.0 / 30.0)
					for d in debs:
						d.avancer_v255(1.0 / 30.0)
				await _shot("aiguille_apres")
				cam.global_position = ap2 + cote * 6.5 - dir * 4.0
				cam.global_position.y = sol.hauteur(cam.global_position.x, cam.global_position.z) + 2.4
				cam.look_at(ap2 + Vector3.UP * 0.6 + dir * 5.0, Vector3.UP)
				await _shot("aiguille_souche")
				break
		await process_frame
	if apres < 0:
		print("RENDU le Bourlingueur n'a rien brisé (bloqué : %s)" % str(rover.bloque))
