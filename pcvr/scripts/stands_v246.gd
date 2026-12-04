extends Node3D
## V246 : les six stands de l'allée du Parc du Volcan (l'Île Foraine). Avant, six huttes fermées
## (« les stands ouvriront plus tard ») ; maintenant, de 10 h à 22 h, chacune tenue par un forain :
##  - le Lancer de Sagaies (Ugo Sagaie) : un mammouth de bois glisse sur son rail au fond ; on lance
##    cinq sagaies au bon moment (dans l'œil : 2 points ; dans le mammouth : 1) ;
##  - le Chamboule-Œufs (Tonio Caillou) : six œufs de dinosaure en pyramide, trois galets ; la jauge de
##    force monte et descend, on lance quand l'os est dans le vert ;
##  - la Pêche aux Ammonites (Perle Lagune) : huit ammonites tournent dans le bassin ; on baisse
##    l'hameçon trois fois ; dessous, la couleur dit le lot (or, rouge ou rien) ;
##  - le Comptoir des Trouvailles (Gaston Trouvaille) : on échange les tickets gagnés contre des lots,
##    et l'on achète des souvenirs ;
##  - la Grillade du Mammouth (Bruno Braise) et les Douceurs du Volcan (Lola Caramel) : de quoi manger.
## Les jeux se paient en pièces et ne rendent jamais de pièces : des tickets, puis des lots (« Tout
## public » comme « Public averti »). On parle au forain pour jouer ou acheter (le carnet : ses
## services) ; pendant la partie, E (au casque, la gâchette) lance : la partie passe avant tout le reste
## (foraine_v209 : riding, ride_prompt, ride_interact), et s'arrête si l'on s'éloigne du stand.

const Kit = preload("res://scripts/foraine_kit_v209.gd")
const IleScript = preload("res://scripts/ile_foraine_v209.gd")

const OUVRE: float = 10.0
const FERME: float = 22.0
const PRIX_JEU: int = 3
const TICKET := "ticket_volcan"
## [clé, titre, x, z (repère de l'île), le forain qui le tient, genre]
const STANDS := [
	["sagaies", "LE LANCER DE SAGAIES", -128.0, 9.0, "ugo_fo", "jeu"],
	["oeufs", "LE CHAMBOULE-ŒUFS", -112.0, 9.0, "tonio_fo", "jeu"],
	["peche", "LA PÊCHE AUX AMMONITES", -128.0, 31.0, "perle_fo", "jeu"],
	["comptoir", "LE COMPTOIR DES TROUVAILLES", -112.0, 31.0, "gaston_fo", "lots"],
	["grillade", "LA GRILLADE DU MAMMOUTH", -56.0, 9.0, "bruno_fo", "manger"],
	["douceurs", "LES DOUCEURS DU VOLCAN", -40.0, 9.0, "lola_fo", "manger"],
]
## Ce qui se vend (en pièces)
const CARTE := {
	"grillade": [["brochette_mammouth", 5], ["epi_grille", 2], ["galette_grotte", 3]],
	"douceurs": [["barbe_lave", 2], ["pomme_amour", 2], ["oeuf_chocolat", 3], ["sorbet_glacier", 2]],
	"comptoir": [["carte_volcan", 2], ["boule_cendres", 8]],
}
## Les lots du Comptoir (en tickets)
const LOTS := [["sifflet_os", 2], ["collier_griffes", 3], ["peluche_mammouth", 5], ["dent_platre", 8], ["chapeau_parc", 12]]
const AFFICHES := {
	"sagaies": "5 SAGAIES : 3 PIÈCES\ndans l'œil : 2 points\ndans le mammouth : 1 point",
	"oeufs": "3 GALETS : 3 PIÈCES\ntout par terre : 2 tickets\nd'un seul coup : 3 tickets",
	"peche": "3 COUPS D'HAMEÇON : 3 PIÈCES\nammonite d'or : 3 tickets\nammonite rouge : 1 ticket",
	"comptoir": "LES LOTS CONTRE TICKETS\nLES SOUVENIRS EN PIÈCES",
	"grillade": "BROCHETTE DU MAMMOUTH : 5\nÉPI GRILLÉ : 2\nGALETTE DE LA GROTTE : 3",
	"douceurs": "NUAGE DE LAVE : 2\nPOMME D'AMOUR : 2\nŒUF DE DINO : 3\nSORBET DU GLACIER : 2",
}

var foraine: Node3D
var main: Node
var stands: Array = []          # un Dictionary par stand : cle, titre, gardien, genre, xf (le repère du stand), devant, rideau…
var jeu: Dictionary = {}        # la partie en cours (vide : aucune)
var _rng := RandomNumberGenerator.new()
var _t: float = 0.0
var _registered: bool = false


func setup(foraine_node: Node3D) -> void:
	foraine = foraine_node
	main = foraine.main
	_rng.seed = 246
	for s in STANDS:
		var x: float = float(s[2])
		var z: float = float(s[3])
		var y0: float = foraine.ile.height_l(x, z)
		var vers: float = 1.0 if z < 20.0 else -1.0          # la façade regarde l'allée
		var xf := Transform3D(Basis(Vector3.UP, 0.0 if vers > 0.0 else PI), foraine._a(x, y0, z))
		stands.append({"cle": str(s[0]), "titre": str(s[1]), "gardien": str(s[4]), "genre": str(s[5]), "xf": xf,
			"devant": xf * Vector3(0, 0, 2.95), "ouvert": false})
	_construire()


func st() -> Dictionary:
	if not foraine.state.has("stands") or not (foraine.state["stands"] is Dictionary):
		foraine.state["stands"] = {}
	return foraine.state["stands"]


func stand(cle: String) -> Dictionary:
	for s in stands:
		if str(s["cle"]) == cle:
			return s
	return {}


func heure() -> float:
	return float(main.temps_v56.hour) if main != null and main.get("temps_v56") != null and main.temps_v56 != null else 12.0


func horaires() -> bool:
	var h: float = heure()
	return h >= OUVRE and h < FERME


## Le forain du stand, s'il est à son poste (derrière le comptoir)
func gardien(s: Dictionary) -> Node3D:
	var f: Node = foraine.get("forains")
	if f == null:
		return null
	var n: Node3D = (f.get("by_id") as Dictionary).get(str(s["gardien"]))
	if n == null or not is_instance_valid(n) or bool(n.get("hidden_home")):
		return null
	var sp: Dictionary = f.spot("stand_" + str(s["cle"]))
	if sp.is_empty() or n.global_position.distance_to(sp["pos"]) > 2.5:
		return null
	return n


func ouvert(cle: String) -> bool:
	var s: Dictionary = stand(cle)
	return not s.is_empty() and bool(s["ouvert"])


# =================================================================== la construction

func _P(s: Dictionary, x: float, y: float, z: float) -> Vector3:
	return (s["xf"] as Transform3D) * Vector3(x, y, z)


func _X(s: Dictionary, x: float, y: float, z: float, yaw: float = 0.0) -> Transform3D:
	return (s["xf"] as Transform3D) * Transform3D(Basis(Vector3.UP, yaw), Vector3(x, y, z))


func _construire() -> void:
	var b := Kit.Lot.new()
	var toiles: Array = [["peau_claire", "peau_sombre"], ["peau_sombre", "peau_claire"]]
	for k in range(stands.size()):
		var s: Dictionary = stands[k]
		var t: Array = toiles[k % 2]
		# le plancher, le comptoir, les montants
		b.box("planches", _X(s, 0, 0.04, 0), Vector3(5.5, 0.08, 3.9))
		b.box("planches", _X(s, 0, 0.5, 1.95), Vector3(5.6, 1.0, 0.3))
		b.box("bois_rouge", _X(s, 0, 1.03, 1.98), Vector3(5.8, 0.06, 0.5))
		for cx in [-2.8, 2.8]:
			for cz in [-2.0, 2.0]:
				b.cyl("planches", _X(s, cx, -0.1, cz), 0.12, 0.1, 3.05, 7)
		# le fond et les côtés de peau ; au fond, le rabat qui sert de porte au forain
		b.box(str(t[1]), _X(s, 0, 1.4, -2.0), Vector3(5.6, 2.8, 0.04))
		b.box(str(t[0]), _X(s, 1.5, 1.0, -1.96), Vector3(1.1, 1.95, 0.03))
		b.box(str(t[0]), _X(s, 1.5, 1.0, -2.04), Vector3(1.1, 1.95, 0.03))
		for cx2 in [-2.8, 2.8]:
			b.box(str(t[1]), _X(s, cx2, 1.4, 0), Vector3(0.04, 2.8, 4.0))
		# le toit pointu de chaume
		var top: Vector3 = _P(s, 0, 4.9, 0)
		for bande in range(8):
			var a0: float = TAU * bande / 8.0 + PI / 8.0
			var a1: float = TAU * (bande + 1) / 8.0 + PI / 8.0
			var p0: Vector3 = _P(s, cos(a0) * 4.2, 2.75, sin(a0) * 3.3)
			var p1: Vector3 = _P(s, cos(a1) * 4.2, 2.75, sin(a1) * 3.3)
			var nrm: Vector3 = (p1 - p0).cross(top - p0).normalized()
			if nrm.y < 0.0:
				nrm = -nrm
			b.tri("chaume", [p0, p1, top], [nrm, nrm, nrm], [Vector2(0, 0), Vector2(1, 0), Vector2(0.5, 1)])
		b.blob("ampoule", _P(s, 0, 5.0, 0), Vector3(0.14, 0.14, 0.14), 6)
		# les ampoules sous l'avant-toit, l'enseigne de bois
		for i in range(9):
			b.blob("ampoule", _P(s, -2.4 + i * 0.6, 2.62, 2.1), Vector3(0.055, 0.055, 0.055), 6)
		b.box("planches", _X(s, 0, 2.47, 3.36), Vector3(4.6, 0.5, 0.06))
		for cx3 in [-2.0, 2.0]:
			b.tube("fer", _P(s, cx3, 2.72, 3.36), _P(s, cx3, 2.82, 3.2), 0.012, 4)
		# l'ardoise des prix, sur le côté gauche du comptoir
		b.box("planches", _X(s, -2.35, 1.7, 2.06), Vector3(0.9, 1.1, 0.06))
		b.box("craie", _X(s, -2.35, 1.7, 2.1), Vector3(0.8, 1.0, 0.02))
		match str(s["cle"]):
			"sagaies":
				_decor_sagaies(b, s)
			"oeufs":
				_decor_oeufs(b, s)
			"peche":
				_decor_peche(b, s)
			"comptoir":
				_decor_comptoir(b, s)
			"grillade":
				_decor_grillade(b, s)
			"douceurs":
				_decor_douceurs(b, s)
		# on ne passe pas à travers
		foraine._cols.box(_X(s, 0, 1.4, 0), Vector3(5.6, 2.8, 4.0))
		# l'enseigne, l'ardoise
		var face: Vector3 = (s["xf"] as Transform3D).basis * Vector3(0, 0, 1)
		s["enseigne"] = foraine._etiquette(str(s["titre"]), _P(s, 0, 2.47, 3.4), face, 0.26, Color(1.0, 0.86, 0.5))
		var ard: Label3D = foraine._etiquette(str(AFFICHES[str(s["cle"])]), _P(s, -2.35, 1.7, 2.12), face, 0.048, Color(0.95, 0.95, 0.9))
		ard.outline_size = 4
		ard.outline_modulate = Color(0.1, 0.12, 0.1)
		ard.visibility_range_end = 40.0
		# le score de la partie (au-dessus du comptoir, pendant la partie)
		var sc: Label3D = foraine._etiquette("", _P(s, 0, 2.08, 2.0), face, 0.11, Color(1.0, 0.95, 0.6))
		sc.visibility_range_end = 40.0
		s["score"] = sc
		# une lampe à huile sous le toit (allumée quand le stand est ouvert)
		var lampe := OmniLight3D.new()
		lampe.light_color = Color(1.0, 0.8, 0.55)
		lampe.light_energy = 1.1
		lampe.omni_range = 4.6
		lampe.shadow_enabled = false
		lampe.distance_fade_enabled = true
		lampe.distance_fade_begin = 35.0
		lampe.distance_fade_length = 10.0
		lampe.visible = false
		add_child(lampe)
		lampe.global_position = _P(s, 0, 2.45, 0.4)
		s["lampe"] = lampe
		# le rideau baissé (stand fermé)
		var r := Kit.Lot.new()
		for bande2 in range(8):
			r.box(str(t[bande2 % 2]), _X(s, -2.45 + bande2 * 0.7, 1.9, 1.96), Vector3(0.7, 1.8, 0.03))
		s["rideau"] = r.commit(self, "Rideau_%s_v246" % str(s["cle"]), true, 220.0)
		_dynamique(s)
	b.commit(self, "Stands_v246", true, 380.0)


## Le Lancer de Sagaies : la botte de paille au fond, le rail, les sagaies de rechange
func _decor_sagaies(b: Kit.Lot, s: Dictionary) -> void:
	b.box("chaume", _X(s, 0, 0.9, -1.78), Vector3(5.3, 1.8, 0.35))
	b.tube("fer", _P(s, -2.5, 1.0, -1.42), _P(s, 2.5, 1.0, -1.42), 0.03, 6)
	b.tube("fer", _P(s, -2.5, 2.1, -1.42), _P(s, 2.5, 2.1, -1.42), 0.025, 6)
	for i in range(4):
		var x: float = 2.0 + i * 0.13
		b.tube("planches", _P(s, x, 0.08, -1.0 + i * 0.05), _P(s, x - 0.25, 2.2, -1.55), 0.025, 5)
		b.blob("basalte", _P(s, x - 0.27, 2.28, -1.56), Vector3(0.05, 0.1, 0.05), 6)
	# des sagaies plantées dans la paille (les anciennes parties)
	for p in [[-1.9, 0.6], [-1.2, 1.3], [1.4, 0.4]]:
		b.tube("planches", _P(s, float(p[0]), float(p[1]), -1.6), _P(s, float(p[0]) + 0.05, float(p[1]) + 0.08, -0.5), 0.02, 5)


func _decor_oeufs(b: Kit.Lot, s: Dictionary) -> void:
	# l'estrade rouge et l'étagère où trônent les œufs ; le filet de peau derrière
	b.box("bois_rouge", _X(s, 0, 0.52, -1.45), Vector3(1.8, 1.04, 0.6))
	b.box("planches", _X(s, 0, 1.08, -1.45), Vector3(2.0, 0.08, 0.7))
	b.box("peau_sombre", _X(s, 0, 1.6, -1.9), Vector3(3.6, 2.4, 0.03))
	# la jauge de force (à droite du comptoir) : rouge, jaune, vert, jaune, rouge
	b.box("planches", _X(s, 2.3, 1.75, 2.0), Vector3(0.36, 1.45, 0.08))
	var zones: Array = [["toile_rouge", 0.0, 0.25], ["toile_jaune", 0.25, 0.4], ["toile_feuille", 0.4, 0.6], ["toile_jaune", 0.6, 0.75], ["toile_rouge", 0.75, 1.0]]
	for z in zones:
		var h0: float = 1.1 + float(z[1]) * 1.3
		var h1: float = 1.1 + float(z[2]) * 1.3
		b.box(str(z[0]), _X(s, 2.3, (h0 + h1) * 0.5, 2.05), Vector3(0.24, h1 - h0, 0.02))
	# le panier de galets sur le comptoir
	b.cyl("planches", _X(s, -1.2, 1.06, 1.95), 0.2, 0.24, 0.16, 10)
	for i in range(5):
		b.blob("basalte", _P(s, -1.28 + (i % 3) * 0.08, 1.24, 1.9 + (i / 3) * 0.1), Vector3(0.06, 0.05, 0.06), 6)


func _decor_peche(b: Kit.Lot, s: Dictionary) -> void:
	# le bassin de bois (sans couvercle), l'eau, la potence de la ligne
	b.cyl("planches", _X(s, 0, 0.0, -0.35), 1.3, 1.3, 0.78, 20, false)
	b.cyl("bois_bleu", _X(s, 0, 0.74, -0.35), 1.34, 1.34, 0.06, 20, false)
	b.cyl("eau", _X(s, 0, 0.0, -0.35), 1.24, 1.24, 0.62, 20)
	b.tube("planches", _P(s, 1.7, 0.08, 0.6), _P(s, 1.7, 2.35, 0.6), 0.06, 6)
	b.tube("planches", _P(s, 1.7, 2.3, 0.6), _P(s, -0.15, 2.3, 0.6), 0.045, 6)
	# des filets et des coquillages accrochés au fond
	b.box("toile_os", _X(s, 0, 1.8, -1.95), Vector3(3.2, 1.2, 0.02))
	for i in range(6):
		b.blob("ammonite", _P(s, -1.3 + i * 0.5, 1.55 + (i % 2) * 0.4, -1.92), Vector3(0.1, 0.1, 0.03), 8)


func _decor_comptoir(b: Kit.Lot, s: Dictionary) -> void:
	# trois étagères de lots au fond
	for e in range(3):
		var y: float = 0.9 + e * 0.6
		b.box("planches", _X(s, -0.4, y, -1.72), Vector3(4.2, 0.05, 0.42))
	# en haut : les peluches de mammouth ; au milieu : les dents, les colliers ; en bas : les chapeaux
	for i in range(6):
		var x: float = -2.1 + i * 0.68
		b.blob("peluche", _P(s, x, 2.32, -1.7), Vector3(0.2, 0.17, 0.15), 8)
		b.blob("peluche", _P(s, x + 0.17, 2.36, -1.6), Vector3(0.09, 0.09, 0.09), 6)
		b.tube("os", _P(s, x + 0.2, 2.3, -1.55), _P(s, x + 0.3, 2.38, -1.48), 0.015, 5)
		b.tube("peluche", _P(s, x + 0.25, 2.33, -1.58), _P(s, x + 0.28, 2.2, -1.55), 0.03, 5)
	for i2 in range(7):
		var x2: float = -2.2 + i2 * 0.6
		b.tube("os", _P(s, x2, 1.52, -1.7), _P(s, x2 + 0.05, 1.78, -1.7), 0.035, 6, 0.004)
		b.tube("tache", _P(s, x2 + 0.25, 1.52, -1.7), _P(s, x2 + 0.25, 1.62, -1.68), 0.07, 8)
	for i3 in range(5):
		var x3: float = -2.0 + i3 * 0.85
		b.cyl("noir", _X(s, x3, 0.95, -1.7), 0.17, 0.17, 0.02, 12)
		b.cyl("noir", _X(s, x3, 0.95, -1.7), 0.1, 0.1, 0.24, 12)
	# le présentoir de cartes postales sur le comptoir
	b.tube("fer", _P(s, 1.2, 1.06, 1.95), _P(s, 1.2, 1.6, 1.95), 0.015, 5)
	for i4 in range(4):
		b.box("blanc", _X(s, 1.2, 1.2 + (i4 % 2) * 0.22, 1.95, PI * 0.5 * i4), Vector3(0.14, 0.2, 0.01))


func _decor_grillade(b: Kit.Lot, s: Dictionary) -> void:
	# le foyer de pierre, les braises, la grille, ce qui grille dessus
	b.box("basalte", _X(s, -0.9, 0.45, -0.7), Vector3(2.0, 0.9, 0.9))
	b.box("braises", _X(s, -0.9, 0.92, -0.7), Vector3(1.8, 0.04, 0.72))
	for i in range(9):
		b.tube("fer", _P(s, -1.8 + i * 0.22, 1.02, -1.1), _P(s, -1.8 + i * 0.22, 1.02, -0.3), 0.01, 4)
	for j in range(5):
		var x: float = -1.6 + j * 0.34
		b.tube("planches", _P(s, x, 1.06, -1.15), _P(s, x, 1.06, -0.2), 0.008, 4)
		for k in range(4):
			b.blob("viande", _P(s, x, 1.08, -1.0 + k * 0.2), Vector3(0.06, 0.05, 0.07), 6)
	for j2 in range(3):
		b.blob("mais", _P(s, 0.3 + j2 * 0.17, 1.08, -0.7), Vector3(0.05, 0.05, 0.16), 6)
	# la grande côte de mammouth (en bois peint) accrochée au fond : l'os, la viande
	b.tube("os", _P(s, -0.2, 2.1, -1.92), _P(s, 1.6, 2.1, -1.92), 0.07, 8)
	b.blob("os", _P(s, -0.25, 2.1, -1.92), Vector3(0.14, 0.14, 0.08), 8)
	b.blob("os", _P(s, 1.65, 2.1, -1.92), Vector3(0.14, 0.14, 0.08), 8)
	b.blob("viande", _P(s, 0.7, 2.1, -1.88), Vector3(0.62, 0.32, 0.14), 10)
	# les galettes en pile, sur le comptoir
	for g in range(6):
		b.cyl("galette", _X(s, 1.0, 1.06 + g * 0.025, 1.95), 0.16, 0.16, 0.022, 12)
	var fumee := CPUParticles3D.new()
	fumee.name = "Fumee_grillade_v246"
	fumee.amount = 14
	fumee.lifetime = 3.0
	fumee.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	fumee.emission_box_extents = Vector3(0.8, 0.05, 0.3)
	fumee.direction = Vector3.UP
	fumee.spread = 12.0
	fumee.initial_velocity_min = 0.4
	fumee.initial_velocity_max = 0.7
	fumee.gravity = Vector3(0, 0.15, 0)
	fumee.scale_amount_min = 0.6
	fumee.scale_amount_max = 1.4
	var qm := QuadMesh.new()
	qm.size = Vector2(0.4, 0.4)
	var fm := StandardMaterial3D.new()
	var rond := GradientTexture2D.new()
	rond.fill = GradientTexture2D.FILL_RADIAL
	rond.fill_from = Vector2(0.5, 0.5)
	rond.fill_to = Vector2(0.5, 0.0)
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 1, 1, 1))
	grad.set_color(1, Color(1, 1, 1, 0))
	rond.gradient = grad
	rond.width = 64
	rond.height = 64
	fm.albedo_texture = rond
	fm.albedo_color = Color(0.85, 0.85, 0.85, 0.3)
	fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	qm.material = fm
	fumee.mesh = qm
	fumee.visibility_range_end = 70.0
	add_child(fumee)
	fumee.global_position = _P(s, -0.9, 1.2, -0.7)
	s["fumee"] = fumee


func _decor_douceurs(b: Kit.Lot, s: Dictionary) -> void:
	# la machine à barbe à papa : la cuve d'acier sur son pied, un nuage rose qui en sort
	b.cyl("bois_bleu", _X(s, -1.3, 0.0, -0.6), 0.32, 0.36, 0.9, 12)
	b.cyl("acier", _X(s, -1.3, 0.9, -0.6), 0.45, 0.38, 0.28, 16, false)
	b.blob("sucre_rose", _P(s, -1.3, 1.12, -0.6), Vector3(0.3, 0.1, 0.3), 10)
	# des barbes à papa sur leurs bâtons, plantées dans un pot
	b.cyl("planches", _X(s, -0.2, 1.06, 1.95), 0.13, 0.15, 0.2, 10)
	for i in range(4):
		var a: float = TAU * i / 4.0
		var tete: Vector3 = _P(s, -0.2 + cos(a) * 0.12, 1.62, 1.95 + sin(a) * 0.1)
		b.tube("blanc", _P(s, -0.2, 1.1, 1.95), tete, 0.01, 4)
		b.blob("sucre_rose", tete + Vector3.UP * 0.09, Vector3(0.09, 0.11, 0.09), 12)
	# les pommes d'amour, les œufs en chocolat dans leur nid, le bac à sorbets
	for i2 in range(5):
		var p: Vector3 = _P(s, 0.5 + i2 * 0.16, 1.11, 1.95)
		b.blob("pomme_amour", p, Vector3(0.06, 0.055, 0.06), 8)
		b.tube("planches", p, p + Vector3.UP * 0.16, 0.006, 4)
	b.cyl("chaume", _X(s, 1.45, 1.06, 1.95), 0.2, 0.24, 0.08, 10)
	for i3 in range(4):
		b.blob("chocolat", _P(s, 1.38 + (i3 % 2) * 0.13, 1.16, 1.9 + (i3 / 2) * 0.1), Vector3(0.05, 0.07, 0.05), 8)
	b.box("bois_bleu", _X(s, 1.0, 0.45, -1.2), Vector3(1.6, 0.9, 0.8))
	for i4 in range(4):
		b.blob("sorbet" if i4 % 2 == 0 else "sorbet_vert", _P(s, 0.45 + i4 * 0.37, 0.95, -1.2), Vector3(0.14, 0.08, 0.14), 8)


## Ce qui bouge : la cible, les œufs, la jauge, les ammonites, l'hameçon ; les projectiles
func _dynamique(s: Dictionary) -> void:
	var racine := Node3D.new()
	racine.name = "Jeu_%s_v246" % str(s["cle"])
	add_child(racine)
	racine.global_transform = s["xf"]
	s["racine"] = racine
	match str(s["cle"]):
		"sagaies":
			var cible: Node3D = _mammouth()
			racine.add_child(cible)
			cible.position = Vector3(0, 1.5, -1.42)
			s["cible"] = cible
			s["plantees"] = []
		"oeufs":
			var oeufs: Array = []
			var cols: Array = ["oeuf", "oeuf_vert", "oeuf_bleu"]
			var places: Array = _places_oeufs()
			for i in range(6):
				var o: MeshInstance3D = _forme(_ovale(0.15, 0.2), str(cols[i % 3]))
				racine.add_child(o)
				o.position = places[i]
				# des taches
				for k in range(3):
					var t: MeshInstance3D = _forme(_ovale(0.035, 0.03), "tache")
					o.add_child(t)
					var a: float = TAU * k / 3.0 + i
					t.position = Vector3(cos(a) * 0.13, 0.04 * (k - 1), sin(a) * 0.13)
				oeufs.append(o)
			s["oeufs"] = oeufs
			var marque: MeshInstance3D = _forme(_os_mesh(), "os")
			racine.add_child(marque)
			marque.position = Vector3(2.3, 1.75, 2.1)
			marque.rotation = Vector3(0, 0, PI * 0.5)
			s["marque"] = marque
		"peche":
			var amms: Array = []
			for i2 in range(8):
				var am: Node3D = _ammonite()
				racine.add_child(am)
				amms.append(am)
			s["ammonites"] = amms
			s["angle"] = 0.0
			var ligne := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.006
			cm.bottom_radius = 0.006
			cm.height = 1.0
			ligne.mesh = cm
			ligne.material_override = Kit.mat("blanc")
			racine.add_child(ligne)
			s["ligne"] = ligne
			var hamecon: MeshInstance3D = _forme(_ovale(0.035, 0.05), "fer")
			racine.add_child(hamecon)
			s["hamecon"] = hamecon
			s["descente"] = 0.0
			_ligne(s)
		_:
			pass
	_ranger(s)


func _forme(mesh: Mesh, mat: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = Kit.mat(mat)
	return mi


func _ovale(r: float, h: float) -> SphereMesh:
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = h * 2.0
	sm.radial_segments = 12
	sm.rings = 6
	return sm


func _os_mesh() -> CapsuleMesh:
	var c := CapsuleMesh.new()
	c.radius = 0.035
	c.height = 0.42
	c.radial_segments = 8
	c.rings = 2
	return c


## Le mammouth de bois peint (la cible) : le corps, la tête, la trompe, les défenses, l'œil-cible
func _mammouth() -> Node3D:
	var m := Node3D.new()
	m.name = "Mammouth_cible"
	var b := Kit.Lot.new()
	b.blob("mammouth", Vector3(0, 0, 0), Vector3(0.62, 0.42, 0.07), 12)
	b.blob("mammouth", Vector3(0.6, 0.12, 0.0), Vector3(0.28, 0.3, 0.07), 10)
	b.blob("mammouth", Vector3(-0.1, 0.32, 0.0), Vector3(0.36, 0.18, 0.06), 10)
	b.tube("mammouth", Vector3(0.78, -0.05, 0), Vector3(0.86, -0.55, 0.0), 0.07, 8, 0.045)
	b.tube("os", Vector3(0.7, -0.1, 0.04), Vector3(0.98, -0.3, 0.05), 0.035, 6, 0.01)
	for lx in [-0.4, -0.15, 0.2, 0.42]:
		b.box("mammouth", Transform3D(Basis(), Vector3(lx, -0.48, 0)), Vector3(0.14, 0.32, 0.1))
	# l'œil : la cible rouge et blanche
	b.cyl("blanc", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.66, 0.2, 0.05)), 0.12, 0.12, 0.02, 16)
	b.cyl("rouge", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.66, 0.2, 0.065)), 0.075, 0.075, 0.02, 16)
	b.cyl("noir", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.66, 0.2, 0.08)), 0.03, 0.03, 0.02, 12)
	# le chariot sur le rail
	b.box("fer", Transform3D(Basis(), Vector3(0, -0.5, -0.04)), Vector3(0.3, 0.06, 0.06))
	b.commit(m, "Mammouth_v246", true, 60.0)
	return m


## L'œil du mammouth, dans le repère de la cible
const OEIL := Vector3(0.66, 0.2, 0.08)


func _ammonite() -> Node3D:
	var a := Node3D.new()
	var b := Kit.Lot.new()
	# couchée sur l'eau : la coquille enroulée, ses tours de spirale qui montent un peu
	b.cyl("ammonite", Transform3D(Basis(), Vector3(0, -0.03, 0)), 0.14, 0.13, 0.06, 16)
	for k in range(3):
		var r: float = 0.11 - k * 0.03
		b.cyl("ammonite_strie", Transform3D(Basis(), Vector3(0.02 * k, 0.03 + 0.006 * k, 0.0)), r, r * 0.92, 0.012, 14)
	b.commit(a, "Ammonite", true, 40.0)
	# dessous, la pastille de couleur (cachée tant qu'on ne l'a pas pêchée)
	var dot := MeshInstance3D.new()
	var dm := CylinderMesh.new()
	dm.top_radius = 0.09
	dm.bottom_radius = 0.09
	dm.height = 0.01
	dot.mesh = dm
	dot.name = "Pastille"
	a.add_child(dot)
	dot.position = Vector3(0, -0.045, 0)
	a.set_meta("rang", 0)
	return a


func _places_oeufs() -> Array:
	var y: float = 1.12 + 0.2
	return [Vector3(-0.32, y, -1.45), Vector3(0.0, y, -1.45), Vector3(0.32, y, -1.45),
		Vector3(-0.16, y + 0.39, -1.45), Vector3(0.16, y + 0.39, -1.45), Vector3(0.0, y + 0.78, -1.45)]


## Tout reprend sa place (entre deux parties)
func _ranger(s: Dictionary) -> void:
	match str(s["cle"]):
		"sagaies":
			for p in s["plantees"]:
				if is_instance_valid(p):
					(p as Node).queue_free()
			s["plantees"] = []
		"oeufs":
			var places: Array = _places_oeufs()
			for i in range(6):
				var o: Node3D = s["oeufs"][i]
				o.position = places[i]
				o.rotation = Vector3.ZERO
				o.visible = true
				o.set_meta("tombe", false)
		"peche":
			_melanger_ammonites(s)
		_:
			pass
	(s["score"] as Label3D).text = ""


func _melanger_ammonites(s: Dictionary) -> void:
	# une d'or (3 tickets), trois rouges (1 ticket), quatre sans rien
	var rangs: Array = [2, 1, 1, 1, 0, 0, 0, 0]
	for i in range(rangs.size()):
		var j: int = _rng.randi_range(i, rangs.size() - 1)
		var tmp: Variant = rangs[i]
		rangs[i] = rangs[j]
		rangs[j] = tmp
	for i2 in range(8):
		var am: Node3D = s["ammonites"][i2]
		am.set_meta("rang", int(rangs[i2]))
		am.set_meta("prise", false)
		var dot: MeshInstance3D = am.get_node("Pastille")
		dot.material_override = Kit.mat(["blanc", "rouge", "or"][int(rangs[i2])])


# =================================================================== les services (on parle au forain)

func register_services(journal: Node) -> void:
	if _registered or journal == null:
		return
	_registered = true
	for s in stands:
		var cle: String = str(s["cle"])
		journal.add_service(str(s["gardien"]), func(_npc: Node) -> Array: return _sujets(cle), func(npc: Node, choix: String) -> Dictionary: return _choisir(cle, npc, choix))


func _sid(s: Dictionary, quoi: String) -> String:
	return "q56:service:%s:%s" % [str(s["gardien"]), quoi]


func _sujets(cle: String) -> Array:
	var s: Dictionary = stand(cle)
	if s.is_empty() or not horaires():
		return []
	match str(s["genre"]):
		"jeu":
			var quoi: String = {"sagaies": "cinq sagaies", "oeufs": "trois galets", "peche": "trois coups d'hameçon"}[cle]
			return [{"id": _sid(s, "jouer"), "label": "🎯 Jouer : %s (%d pièces)" % [quoi, PRIX_JEU]},
				{"id": _sid(s, "regles"), "label": "Comment on joue ?"}]
		"lots":
			var n: int = int(main.inventory_v28.count(TICKET))
			return [{"id": _sid(s, "lots"), "label": "🎟 Les lots (tu as %d ticket%s)" % [n, "s" if n > 1 else ""]},
				{"id": _sid(s, "carte"), "label": "Les souvenirs"}]
		"manger":
			return [{"id": _sid(s, "carte"), "label": "Voir ce qu'il y a à manger"}]
	return []


static func nom_objet(id: String) -> String:
	var Inv = load("res://scripts/inventory_v28.gd")
	return str((Inv.ITEMS.get(id, {}) as Dictionary).get("name", id))


func _carte_choix(s: Dictionary) -> Array:
	var out: Array = []
	for e in CARTE.get(str(s["cle"]), []):
		out.append({"id": _sid(s, "achat:" + str(e[0])), "label": "%s — %d pièce%s" % [nom_objet(str(e[0])), int(e[1]), "s" if int(e[1]) > 1 else ""]})
	out.append({"id": _sid(s, "merci"), "label": "Merci, ce sera tout."})
	return out


func _lots_choix(s: Dictionary) -> Array:
	var out: Array = []
	for e in LOTS:
		out.append({"id": _sid(s, "lot:" + str(e[0])), "label": "%s — %d tickets" % [nom_objet(str(e[0])), int(e[1])]})
	out.append({"id": _sid(s, "merci"), "label": "Je repasserai."})
	return out


func _prix_carte(cle: String, id: String) -> int:
	for e in CARTE.get(cle, []):
		if str(e[0]) == id:
			return int(e[1])
	return -1


func _choisir(cle: String, npc: Node, choix: String) -> Dictionary:
	var s: Dictionary = stand(cle)
	var parts: PackedStringArray = choix.split(":")
	var quoi: String = parts[3] if parts.size() > 3 else ""
	var arg: String = parts[4] if parts.size() > 4 else ""
	var inv: Node = main.inventory_v28
	var bourse: int = int(inv.count("piece"))
	match quoi:
		"jouer":
			if not jeu.is_empty():
				return {"texte": "Une partie à la fois ! Finis d'abord celle d'à côté.", "geste": "parle"}
			if bourse < PRIX_JEU:
				return {"texte": "C'est %d pièces la partie, et je vois le fond de ta bourse d'ici. Reviens avec de quoi jouer !" % PRIX_JEU, "geste": "parle"}
			return {"texte": str(_annonce(cle)), "geste": "salut", "fin": true, "prendre": [["piece", PRIX_JEU]], "_stand246": cle}
		"regles":
			return {"texte": str(_regles(cle)), "geste": "parle"}
		"carte":
			var t: String = {"grillade": "Tout est grillé sur la pierre du volcan ! Qu'est-ce qui te ferait plaisir ? (Tu as %d pièces.)",
				"douceurs": "Du sucre, du chocolat, du froid : choisis ! (Tu as %d pièces.)",
				"comptoir": "Les souvenirs du parc, pour ceux qui n'ont pas de tickets… ou qui en veulent encore. (Tu as %d pièces.)"}.get(cle, "%d")
			return {"texte": t % bourse, "geste": "salut", "choix": _carte_choix(s)}
		"achat":
			var p: int = _prix_carte(cle, arg)
			if p < 0:
				return {"texte": "Hmm ?", "geste": "parle", "choix": _carte_choix(s)}
			if bourse < p:
				return {"texte": "Il te manque %d pièce%s pour ça." % [p - bourse, "s" if p - bourse > 1 else ""], "geste": "parle", "choix": _carte_choix(s)}
			st()["achats"] = int(st().get("achats", 0)) + 1
			return {"texte": str(_merci(cle)), "geste": "salut", "prendre": [["piece", p]], "donner": [[arg, 1]], "choix": _carte_choix(s)}
		"lots":
			var n: int = int(inv.count(TICKET))
			var t2: String = "Tu as %d ticket%s. Chaque lot a son histoire, et je les connais toutes. Choisis !" % [n, "s" if n > 1 else ""]
			if n == 0:
				t2 = "Pas encore de ticket ? Va voir Ugo, Tonio ou Perle, à côté : on les gagne à leurs jeux. Les lots t'attendront, ils ne bougent pas. Sauf la peluche, la nuit. Je plaisante."
			return {"texte": t2, "geste": "salut", "choix": _lots_choix(s)}
		"lot":
			var c: int = -1
			for e in LOTS:
				if str(e[0]) == arg:
					c = int(e[1])
			if c < 0:
				return {"texte": "Hmm ?", "geste": "parle", "choix": _lots_choix(s)}
			var n2: int = int(inv.count(TICKET))
			if n2 < c:
				return {"texte": "Il te faut %d tickets pour celui-là, tu en as %d. Encore une ou deux parties, et il est à toi !" % [c, n2], "geste": "parle", "choix": _lots_choix(s)}
			st()["lots"] = int(st().get("lots", 0)) + 1
			return {"texte": str(_histoire_lot(arg)), "geste": "rire", "prendre": [[TICKET, c]], "donner": [[arg, 1]], "choix": _lots_choix(s)}
		"merci":
			return {"texte": {"grillade": "Bon appétit ! Et si quelqu'un te demande, c'était du vrai mammouth.", "douceurs": "Régale-toi ! Et pense à te laver les doigts avant le Grand Frisson.",
				"comptoir": "À bientôt ! Rapporte-moi des tickets, j'ai de la place sur mes étagères."}.get(cle, "À bientôt !"), "geste": "salut"}
	return {}


func _annonce(cle: String) -> String:
	match cle:
		"sagaies":
			return "Voilà tes cinq sagaies ! Le mammouth glisse sur son rail : vise l'œil, lance quand il passe devant toi. Il accélère à chaque coup, il n'aime pas qu'on le chatouille."
		"oeufs":
			return "Trois galets pour six œufs. Regarde la jauge, à droite : lance quand l'os est dans le vert. Plus tu es près du milieu, plus ça tombe !"
		"peche":
			return "Trois coups d'hameçon ! Les ammonites tournent dans le bassin : baisse la ligne quand l'une d'elles passe dessous. Dessous, la couleur dit le lot."
	return ""


func _regles(cle: String) -> String:
	match cle:
		"sagaies":
			return "Cinq sagaies, trois pièces. Dans l'œil du mammouth : deux points. Ailleurs sur le mammouth : un point. Six points, un ticket ; huit, deux tickets ; dix, trois tickets et ma considération éternelle."
		"oeufs":
			return "Trois galets, trois pièces. Fais tomber les six œufs : deux tickets. D'un seul galet : trois tickets ! Quatre œufs ou plus : un ticket. Et ne t'en fais pas, ils sont en bois. Les dinosaures n'ont rien senti."
		"peche":
			return "Trois coups d'hameçon, trois pièces. Sous chaque ammonite, une pastille : l'or, trois tickets ; le rouge, un ticket ; le blanc, rien, mais elle te fait un clin d'œil. Il y a une seule ammonite d'or dans le bassin."
	return ""


func _merci(cle: String) -> String:
	var l: Array = {"grillade": ["Et une brochette… pardon, voilà ! Attention, c'est chaud comme le volcan.", "Tout juste sorti de la braise ! Souffle dessus.", "Voilà ! Grillé à la pierre de lave, comme il y a cent mille ans."],
		"douceurs": ["Et voilà ! Du sucre pour les braves.", "Tiens ! Mange-le avant qu'il ne fonde. Surtout le sorbet.", "Voilà, mon chou ! Un petit bonheur sucré."],
		"comptoir": ["Un joli souvenir ! Tu le montreras à tes amis.", "Et voilà. Emballé avec soin. Enfin, avec ma main."]}.get(cle, ["Voilà !"])
	return str(l[_rng.randi() % l.size()])


func _histoire_lot(id: String) -> String:
	match id:
		"sifflet_os":
			return "Le sifflet en os ! Souffle dedans : on dirait un petit dinosaure qui appelle sa maman. Les chiens adorent. Les chats beaucoup moins."
		"collier_griffes":
			return "Le collier de griffes ! Des griffes en bois sculpté, à la main, par Papy Obsidienne. Avec ça autour du cou, même Brutus te respectera."
		"peluche_mammouth":
			return "La peluche de mammouth ! Douce, poilue, et elle ne mange presque rien. Je l'appelle Pompon, mais tu peux l'appeler comme tu veux."
		"dent_platre":
			return "La dent de Grosse-Dent ! Une copie en plâtre, faite d'après la vraie, par la Professeure Ambre elle-même. Elle est aussi longue que ma main. Ne mords personne avec."
		"chapeau_parc":
			return "Le grand lot : le haut-de-forme du Parc, comme celui de Rocco ! Avec ça, tout le monde croira que c'est toi le directeur. Rocco va être jaloux. J'ai hâte."
	return "Voilà !"


func after_reply(r: Dictionary, _npc: Node) -> void:
	if r.has("_stand246"):
		main._close_dialogue_v31()
		commencer(str(r["_stand246"]))


# =================================================================== les parties

func commencer(cle: String) -> bool:
	var s: Dictionary = stand(cle)
	if s.is_empty() or str(s["genre"]) != "jeu" or not jeu.is_empty():
		return false
	_ranger(s)
	jeu = {"cle": cle, "t": 0.0, "coups": 0, "score": 0, "vol": {}, "fin_t": -1.0}
	match cle:
		"sagaies":
			jeu["max"] = 5
		"oeufs":
			jeu["max"] = 3
			jeu["tombes"] = 0
			jeu["d_un_coup"] = false
		"peche":
			jeu["max"] = 3
	var d: Dictionary = st().get("parties", {})
	d[cle] = int(d.get(cle, 0)) + 1
	st()["parties"] = d
	_afficher_score(s)
	return true


func riding() -> bool:
	return not jeu.is_empty()


func prompt() -> String:
	if jeu.is_empty():
		return ""
	if float(jeu["fin_t"]) >= 0.0:
		return "Partie terminée !"
	var reste: int = int(jeu["max"]) - int(jeu["coups"])
	match str(jeu["cle"]):
		"sagaies":
			return "E : lancer la sagaie (encore %d)" % reste
		"oeufs":
			return "E : lancer le galet quand l'os est dans le vert (encore %d)" % reste
		"peche":
			return "E : baisser l'hameçon (encore %d)" % reste
	return ""


func safe_pos() -> Vector3:
	var s: Dictionary = stand(str(jeu.get("cle", "")))
	return (s["devant"] as Vector3) if not s.is_empty() else foraine.respawn_point()[0]


## E (ou la gâchette) pendant la partie
func action() -> void:
	if jeu.is_empty() or float(jeu["fin_t"]) >= 0.0:
		return
	if not (jeu["vol"] as Dictionary).is_empty():
		return                                     # le coup d'avant n'est pas encore arrivé
	if int(jeu["coups"]) >= int(jeu["max"]):
		return
	var s: Dictionary = stand(str(jeu["cle"]))
	jeu["coups"] = int(jeu["coups"]) + 1
	match str(jeu["cle"]):
		"sagaies":
			_lancer_sagaie(s)
		"oeufs":
			_lancer_galet(s)
		"peche":
			_baisser(s)


## La cible du Lancer de Sagaies : sa position sur le rail (x, de -2 à 2), qui accélère à chaque coup
func pos_cible(t: float, coups: int) -> float:
	var w: float = 1.5 + 0.3 * coups
	return 1.95 * sin(t * w)


func _lancer_sagaie(s: Dictionary) -> void:
	var lance: Node3D = _sagaie()
	(s["racine"] as Node3D).add_child(lance)
	jeu["vol"] = {"obj": lance, "t": 0.0, "duree": 0.34, "de": Vector3(0.0, 1.55, 2.4), "a": Vector3(0.0, 1.7, -1.36)}
	main.sfx("bourrasque", s["devant"], -14.0)


func _sagaie() -> Node3D:
	var n := Node3D.new()
	var b := Kit.Lot.new()
	b.tube("planches", Vector3(0, 0, 0.0), Vector3(0, 0, 1.2), 0.016, 5)
	b.blob("basalte", Vector3(0, 0, -0.06), Vector3(0.028, 0.028, 0.09), 6)
	b.blob("toile_rouge", Vector3(0, 0, 1.12), Vector3(0.03, 0.05, 0.06), 6)
	b.commit(n, "Sagaie", false, 40.0)
	return n


func _lancer_galet(s: Dictionary) -> void:
	var g: MeshInstance3D = _forme(_ovale(0.07, 0.06), "basalte")
	(s["racine"] as Node3D).add_child(g)
	var m: float = jauge(float(jeu["t"]), int(jeu["coups"]) - 1)
	jeu["m"] = m
	jeu["vol"] = {"obj": g, "t": 0.0, "duree": 0.45, "de": Vector3(0.0, 1.5, 2.3), "a": Vector3(0.0, 1.45, -1.45)}
	main.sfx("pierre_glisse", s["devant"], -6.0)


## La jauge de force : de 0 (en bas) à 1 (en haut), aller-retour, de plus en plus vite
func jauge(t: float, coups: int) -> float:
	var periode: float = 1.5 - 0.2 * clampi(coups, 0, 3)
	var u: float = fposmod(t / periode, 2.0)
	return u if u < 1.0 else 2.0 - u


func _baisser(s: Dictionary) -> void:
	jeu["vol"] = {"t": 0.0, "duree": 1.3, "prise": _sous_hamecon(s)}
	main.sfx("plouf", s["devant"], -8.0)


## L'hameçon pend au-dessus du bord du bassin, côté comptoir (angle PI/2 dans le repère du bassin)
const BASSIN := Vector3(0, 0, -0.35)
const R_AMM: float = 0.92
const A_HAMECON: float = PI * 0.5


func _angle_amm(s: Dictionary, i: int) -> float:
	return float(s["angle"]) + TAU * i / 8.0


func _sous_hamecon(s: Dictionary) -> int:
	var best: int = -1
	var bd: float = 0.24
	for i in range(8):
		var am: Node3D = s["ammonites"][i]
		if bool(am.get_meta("prise", false)):
			continue
		var d: float = absf(wrapf(_angle_amm(s, i) - A_HAMECON, -PI, PI))
		if d < bd:
			bd = d
			best = i
	return best


func _ligne(s: Dictionary) -> void:
	var haut := Vector3(0.0, 2.28, BASSIN.z + R_AMM)
	var bas_y: float = 1.25 - float(s["descente"]) * 0.5
	var l: MeshInstance3D = s["ligne"]
	l.position = Vector3(haut.x, (haut.y + bas_y) * 0.5, haut.z)
	l.scale = Vector3(1, maxf(0.05, haut.y - bas_y), 1)
	(s["hamecon"] as Node3D).position = Vector3(haut.x, bas_y - 0.02, haut.z)


func _process(delta: float) -> void:
	if foraine == null or main == null or not main.has_method("_player_pos_v27"):
		return
	_t += delta
	var p: Vector3 = main._player_pos_v27()
	var c: Vector3 = foraine._a(-84.0, p.y, 20.0)
	var pres: bool = Vector2(p.x - c.x, p.z - c.z).length() < 90.0
	# ouvert / fermé (le rideau), une fois par seconde
	if pres and fmod(_t, 1.0) < delta:
		for s in stands:
			var o: bool = horaires() and gardien(s) != null
			if o != bool(s["ouvert"]):
				s["ouvert"] = o
				(s["rideau"] as Node3D).visible = not o
				(s["lampe"] as Node3D).visible = o
			if s.has("fumee"):
				(s["fumee"] as CPUParticles3D).emitting = o
	if not pres and jeu.is_empty():
		return
	# ce qui bouge même sans partie (la cible, les ammonites, la jauge)
	for s2 in stands:
		match str(s2["cle"]):
			"sagaies":
				if jeu.is_empty() or str(jeu["cle"]) != "sagaies":
					(s2["cible"] as Node3D).position.x = pos_cible(_t * 0.5, 0) if bool(s2["ouvert"]) else 0.0
			"peche":
				s2["angle"] = float(s2["angle"]) + delta * 0.62
				_placer_ammonites(s2)
			"oeufs":
				if jeu.is_empty() or str(jeu["cle"]) != "oeufs":
					(s2["marque"] as Node3D).position.y = 1.1 + 1.3 * jauge(_t, 0)
	if not jeu.is_empty():
		_tick_jeu(delta, p)


func _placer_ammonites(s: Dictionary) -> void:
	for i in range(8):
		var am: Node3D = s["ammonites"][i]
		if bool(am.get_meta("prise", false)):
			continue
		var a: float = _angle_amm(s, i)
		am.position = BASSIN + Vector3(cos(a) * R_AMM, 0.66 + sin(_t * 2.0 + i) * 0.012, sin(a) * R_AMM)
		am.rotation = Vector3(0, -a, 0)


func _tick_jeu(delta: float, p: Vector3) -> void:
	var s: Dictionary = stand(str(jeu["cle"]))
	jeu["t"] = float(jeu["t"]) + delta
	# on s'éloigne : la partie s'arrête
	if Vector2(p.x - (s["devant"] as Vector3).x, p.z - (s["devant"] as Vector3).z).length() > 3.2 and float(jeu["fin_t"]) < 0.0:
		main._show_message_v28("Tu quittes le stand : la partie s'arrête.")
		_finir(s, true)
		return
	var t: float = float(jeu["t"])
	match str(jeu["cle"]):
		"sagaies":
			(s["cible"] as Node3D).position.x = pos_cible(t, int(jeu["coups"]) - (1 if not (jeu["vol"] as Dictionary).is_empty() else 0))
		"oeufs":
			if (jeu["vol"] as Dictionary).is_empty():
				(s["marque"] as Node3D).position.y = 1.1 + 1.3 * jauge(t, int(jeu["coups"]))
	var v: Dictionary = jeu["vol"]
	if not v.is_empty():
		v["t"] = float(v["t"]) + delta
		var u: float = clampf(float(v["t"]) / float(v["duree"]), 0.0, 1.0)
		match str(jeu["cle"]):
			"sagaies", "oeufs":
				var o: Node3D = v["obj"]
				var de: Vector3 = v["de"]
				var a: Vector3 = v["a"]
				var q: Vector3 = de.lerp(a, u) + Vector3.UP * sin(u * PI) * 0.25
				o.position = q
				var dir: Vector3 = (a - de) + Vector3.UP * cos(u * PI) * 0.25 * PI
				if dir.length() > 0.01:
					o.look_at(o.global_position + (s["xf"] as Transform3D).basis * dir.normalized(), Vector3.UP)
				if u >= 1.0:
					if str(jeu["cle"]) == "sagaies":
						_impact_sagaie(s, o)
					else:
						_impact_galet(s, o)
					jeu["vol"] = {}
			"peche":
				var dsc: float = sin(u * PI)
				s["descente"] = dsc
				_ligne(s)
				var prise: int = int(v["prise"])
				if prise >= 0:
					var am: Node3D = s["ammonites"][prise]
					if u > 0.5 and not bool(am.get_meta("prise", false)):
						am.set_meta("prise", true)
						_pechee(s, am)
					if bool(am.get_meta("prise", false)):
						am.position = (s["hamecon"] as Node3D).position + Vector3.DOWN * 0.05
						am.rotation = Vector3(PI * minf(1.0, (u - 0.5) * 3.0), 0, 0)
				if u >= 1.0:
					if prise < 0:
						main._show_message_v28("Raté ! L'hameçon n'a rien attrapé. (Il en reste %d.)" % (int(jeu["max"]) - int(jeu["coups"])))
					jeu["vol"] = {}
					s["descente"] = 0.0
					_ligne(s)
	if (jeu["vol"] as Dictionary).is_empty() and int(jeu["coups"]) >= int(jeu["max"]) and float(jeu["fin_t"]) < 0.0:
		jeu["fin_t"] = t
	if float(jeu["fin_t"]) >= 0.0 and t - float(jeu["fin_t"]) > 1.2:
		_finir(s, false)


func _impact_sagaie(s: Dictionary, lance: Node3D) -> void:
	var cible: Node3D = s["cible"]
	# là où la sagaie arrive (le milieu du rail), dans le repère de la cible
	var arrivee: Vector3 = Vector3(0.0, 1.7, -1.36) - cible.position
	var oeil: float = Vector2(arrivee.x - OEIL.x, arrivee.y - OEIL.y).length()
	var pts: int = 0
	if oeil < 0.14:
		pts = 2
	elif absf(arrivee.x) < 0.75 or absf(arrivee.x - 0.62) < 0.3:
		pts = 1
	jeu["score"] = int(jeu["score"]) + pts
	if pts > 0:
		# la sagaie reste plantée dans le mammouth, et le suit
		var gp: Transform3D = lance.global_transform
		lance.get_parent().remove_child(lance)
		cible.add_child(lance)
		lance.global_transform = gp
		main.sfx("touche_bois", s["devant"], -2.0)
	else:
		main.sfx("touche_pierre", s["devant"], -10.0)
	(s["plantees"] as Array).append(lance)
	main._show_message_v28(["Dans la paille ! Raté.", "Touché ! Un point.", "DANS L'ŒIL ! Deux points !"][pts] + " (%d point%s)" % [int(jeu["score"]), "s" if int(jeu["score"]) > 1 else ""])
	_afficher_score(s)


func _impact_galet(s: Dictionary, g: Node3D) -> void:
	g.queue_free()
	var m: float = float(jeu.get("m", 0.0))
	var q: float = 1.0 - absf(m - 0.5) * 2.0           # 1 : en plein milieu du vert
	var debout: Array = []
	# du haut vers le bas : ceux qui restent sont toujours posés sur ceux d'en dessous
	for i in range(5, -1, -1):
		var o: Node3D = s["oeufs"][i]
		if not bool(o.get_meta("tombe", false)):
			debout.append(o)
	var n: int = 0
	if q > 0.9:
		n = debout.size()
	elif q > 0.35:
		n = mini(debout.size(), maxi(1, int(round(debout.size() * (q - 0.3) / 0.7))))
	for k in range(n):
		var o2: Node3D = debout[k]
		o2.set_meta("tombe", true)
		var tw := create_tween()
		var cote: float = -1.0 if o2.position.x < 0.0 else 1.0
		tw.set_parallel(true)
		var sol: Vector3 = Vector3(o2.position.x * 1.6 + cote * 0.25, 0.2, -1.84 + 0.05 * k)
		tw.tween_property(o2, "position", sol, 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		tw.tween_property(o2, "rotation", Vector3(-1.5, 0, cote * 1.2), 0.45)
	var tombes: int = int(jeu["tombes"]) + n
	if n == 6 and int(jeu["coups"]) == 1:
		jeu["d_un_coup"] = true
	jeu["tombes"] = tombes
	jeu["score"] = tombes
	main.sfx("touche_bois" if n > 0 else "touche_pierre", s["devant"], -2.0 if n > 0 else -10.0)
	var t: String = "Raté, le galet passe à côté !" if n == 0 else ("%d œuf%s par terre !" % [n, "s" if n > 1 else ""])
	if tombes >= 6:
		t = "Tous les œufs sont tombés !" + (" D'un seul galet !" if bool(jeu["d_un_coup"]) else "")
		jeu["max"] = int(jeu["coups"])          # plus rien à faire tomber : la partie s'arrête
	main._show_message_v28(t + " (%d sur 6)" % tombes)
	_afficher_score(s)


func _pechee(s: Dictionary, am: Node3D) -> void:
	var rang: int = int(am.get_meta("rang", 0))
	var gain: int = [0, 1, 3][rang]
	jeu["score"] = int(jeu["score"]) + gain
	main.sfx("clochette" if gain > 0 else "pop", s["devant"], -4.0)
	main._show_message_v28(["Une ammonite blanche… rien dessous, mais elle te fait un clin d'œil.", "Une ammonite rouge : un ticket !", "L'AMMONITE D'OR ! Trois tickets !"][rang])
	_afficher_score(s)


func _afficher_score(s: Dictionary) -> void:
	var l: Label3D = s["score"]
	if jeu.is_empty():
		l.text = ""
		return
	match str(jeu["cle"]):
		"sagaies":
			l.text = "%d point%s · sagaie %d/5" % [int(jeu["score"]), "s" if int(jeu["score"]) > 1 else "", int(jeu["coups"])]
		"oeufs":
			l.text = "%d œuf%s sur 6 · galet %d/3" % [int(jeu["score"]), "s" if int(jeu["score"]) > 1 else "", int(jeu["coups"])]
		"peche":
			l.text = "%d ticket%s · hameçon %d/3" % [int(jeu["score"]), "s" if int(jeu["score"]) > 1 else "", int(jeu["coups"])]


## Les tickets gagnés au bout d'une partie
func tickets(cle: String, score: int, d_un_coup: bool = false) -> int:
	match cle:
		"sagaies":
			return 3 if score >= 10 else (2 if score >= 8 else (1 if score >= 6 else 0))
		"oeufs":
			return 3 if d_un_coup else (2 if score >= 6 else (1 if score >= 4 else 0))
		"peche":
			return score
	return 0


func _finir(s: Dictionary, abandon: bool) -> void:
	var cle: String = str(jeu["cle"])
	var score: int = int(jeu["score"])
	var n: int = 0 if abandon else tickets(cle, score, bool(jeu.get("d_un_coup", false)))
	var v: Dictionary = jeu["vol"]
	if v.has("obj") and is_instance_valid(v["obj"]) and not (s.get("plantees", []) as Array).has(v["obj"]):
		(v["obj"] as Node).queue_free()
	jeu = {}
	if cle == "peche":
		for am in s["ammonites"]:
			(am as Node3D).set_meta("prise", false)
		s["descente"] = 0.0
		_ligne(s)
		_melanger_ammonites(s)
	var best: Dictionary = st().get("meilleur", {})
	best[cle] = maxi(int(best.get(cle, 0)), score)
	st()["meilleur"] = best
	var g: Node3D = gardien(s)
	var qui: String = str(g.get("display_name")) if g != null else ""
	if abandon:
		(s["score"] as Label3D).text = ""
		return
	if n > 0:
		var pris: int = int(main.inventory_v28.add(TICKET, n))
		st()["tickets"] = int(st().get("tickets", 0)) + pris
		main.sfx("foule_acclame" if n >= 3 else "clochette", s["devant"], -4.0)
		var bravo: String = "Bravo ! %d ticket%s pour toi. Va les échanger au Comptoir des Trouvailles, chez Gaston !" % [n, "s" if n > 1 else ""]
		if pris < n:
			bravo = "Bravo ! Mais ton sac est plein : je garde tes tickets au chaud… non, je ne peux pas. Fais de la place la prochaine fois !"
		main._show_message_v28((qui + " : « " + bravo + " »") if qui != "" else bravo)
		if g != null and g.has_method("gesture"):
			g.gesture("rire")
	else:
		var encore: String = "Pas de ticket cette fois… Mais tu as le geste ! Encore une ?"
		main._show_message_v28((qui + " : « " + encore + " »") if qui != "" else encore)
		if g != null and g.has_method("gesture"):
			g.gesture("parle")
	(s["score"] as Label3D).text = ("%d ticket%s gagné%s !" % [n, "s" if n > 1 else "", "s" if n > 1 else ""]) if n > 0 else "Perdu !"
	var lbl: Label3D = s["score"]
	get_tree().create_timer(5.0).timeout.connect(func() -> void:
		if is_instance_valid(lbl) and (jeu.is_empty() or str(jeu["cle"]) != cle):
			lbl.text = "")
	if cle == "sagaies":
		var plantees: Array = s["plantees"]
		get_tree().create_timer(5.0).timeout.connect(func() -> void:
			if jeu.is_empty() or str(jeu["cle"]) != "sagaies":
				for p in plantees:
					if is_instance_valid(p):
						(p as Node).queue_free())
		s["plantees"] = []
	if cle == "oeufs":
		get_tree().create_timer(4.0).timeout.connect(func() -> void:
			if jeu.is_empty() or str(jeu["cle"]) != "oeufs":
				_ranger(s))


func trouvailles() -> Dictionary:
	var d: Dictionary = st().get("parties", {})
	var tot: int = 0
	for k in d:
		tot += int(d[k])
	return {"fo_stands": 1 if tot > 0 else 0, "fo_lot": 1 if int(st().get("lots", 0)) > 0 else 0}
