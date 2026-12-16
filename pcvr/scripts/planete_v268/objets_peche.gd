extends RefCounted
## V274 : les modèles des objets de la pêche de Maréa (inventory_v28.make_model) : les trois cannes (le long
## de +Y, la poignée en bas, une « Pointe » au bout du scion, d'où part la ligne), les moulinets, les bobines de
## fil, les appâts (le ver, la crevette, la lanière de calamar), les leurres (la cuiller, le poisson nageur, la
## turlutte) et les poissons de Maréa. I : l'inventaire (_part, _cyl, _sphere, _box_mesh, _mat).

const CANNES := ["canne_bambou", "canne_lancer", "canne_gros"]
const AUTRES := ["moulinet_laiton", "moulinet_nacre", "fil_tresse", "fil_fluoro", "ver_sable", "crevette", "calamar_appat", "cuiller", "leurre_nageur", "turlutte", "plume_traine", "fusil_harpon", "fusil_harpon_long", "combinaison", "coupe_peche"]
## Les poissons : [dos, ventre, longueur (m), hauteur (× longueur), forme : « fuseau », « haut », « long », « plat »]
const POISSONS := {
	"rouget": [Color(0.86, 0.36, 0.3), Color(0.96, 0.82, 0.6), 0.24, 0.3, "fuseau"],
	"girelle": [Color(0.2, 0.62, 0.5), Color(0.95, 0.6, 0.25), 0.18, 0.26, "fuseau"],
	"mulet": [Color(0.42, 0.48, 0.52), Color(0.86, 0.88, 0.88), 0.42, 0.26, "fuseau"],
	"sar": [Color(0.66, 0.68, 0.7), Color(0.92, 0.92, 0.9), 0.3, 0.46, "haut"],
	"seiche": [Color(0.62, 0.5, 0.42), Color(0.86, 0.78, 0.68), 0.3, 0.42, "seiche"],
	"chirurgien": [Color(0.16, 0.36, 0.82), Color(0.25, 0.5, 0.9), 0.26, 0.5, "haut"],
	"baliste": [Color(0.44, 0.4, 0.3), Color(0.82, 0.74, 0.46), 0.36, 0.52, "haut"],
	"rascasse": [Color(0.78, 0.26, 0.18), Color(0.92, 0.6, 0.45), 0.3, 0.4, "haut"],
	"morue": [Color(0.5, 0.46, 0.34), Color(0.88, 0.86, 0.78), 0.62, 0.26, "fuseau"],
	"congre": [Color(0.26, 0.28, 0.3), Color(0.6, 0.62, 0.62), 1.1, 0.1, "long"],
	"denti": [Color(0.72, 0.52, 0.58), Color(0.9, 0.84, 0.86), 0.6, 0.36, "fuseau"],
	"barracuda": [Color(0.5, 0.56, 0.6), Color(0.9, 0.92, 0.92), 0.95, 0.15, "long"],
	"bonite": [Color(0.14, 0.26, 0.42), Color(0.86, 0.88, 0.9), 0.55, 0.28, "fuseau"],
	"coryphene": [Color(0.25, 0.6, 0.35), Color(0.95, 0.82, 0.25), 0.9, 0.28, "fuseau"],
	"thon_rouge": [Color(0.1, 0.16, 0.3), Color(0.82, 0.84, 0.86), 1.6, 0.28, "fuseau"],
	"espadon": [Color(0.16, 0.2, 0.3), Color(0.78, 0.8, 0.84), 2.0, 0.16, "epee"],
	"lune_argent": [Color(0.82, 0.86, 0.92), Color(0.95, 0.96, 1.0), 0.45, 0.9, "plat"],
}


static func a(id: String) -> bool:
	return CANNES.has(id) or AUTRES.has(id) or POISSONS.has(id)


static func modele(I, m: Node3D, id: String) -> void:
	if POISSONS.has(id):
		_poisson(I, m, id)
		return
	match id:
		"canne_bambou":
			var bam = I._mat("bambou274", Color(0.78, 0.66, 0.38), 0.55)
			var noeud = I._mat("bambou_noeud274", Color(0.55, 0.44, 0.22), 0.6)
			I._part(m, I._cyl(0.016, 0.02, 0.36, 10), I._mat("ficelle274", Color(0.62, 0.5, 0.34), 0.9), Vector3(0, 0.0, 0))
			I._part(m, I._cyl(0.006, 0.016, 2.1, 8), bam, Vector3(0, 1.2, 0))
			for k in range(6):
				var y: float = 0.35 + k * 0.33
				I._part(m, I._cyl(0.017 - k * 0.0018, 0.017 - k * 0.0018, 0.02, 8), noeud, Vector3(0, y, 0))
			_pointe(m, 2.25)
		"canne_lancer":
			var fibre = I._mat("fibre274", Color(0.08, 0.16, 0.22), 0.25)
			fibre.metallic = 0.3
			I._part(m, I._cyl(0.017, 0.02, 0.42, 10), I._mat("liege274", Color(0.72, 0.58, 0.4), 0.9), Vector3(0, 0.0, 0))
			I._part(m, I._cyl(0.005, 0.014, 2.35, 8), fibre, Vector3(0, 1.37, 0))
			var met = I._mat("chrome274", Color(0.8, 0.8, 0.84), 0.2)
			met.metallic = 0.9
			I._part(m, I._cyl(0.04, 0.04, 0.05, 16), met, Vector3(0.045, 0.16, 0), Vector3(0, 0, 90))
			I._part(m, I._cyl(0.004, 0.004, 0.06, 6), met, Vector3(0.03, 0.16, 0), Vector3(0, 0, 90))
			for k in range(5):
				I._part(m, I._cyl(0.012 - k * 0.0015, 0.012 - k * 0.0015, 0.004, 10), met, Vector3(0.014, 0.6 + k * 0.38, 0), Vector3(0, 0, 90))
			_pointe(m, 2.55)
		"canne_gros":
			var noir = I._mat("canne_gros274", Color(0.1, 0.1, 0.11), 0.35)
			I._part(m, I._cyl(0.024, 0.028, 0.5, 10), I._mat("poignee_gros274", Color(0.16, 0.14, 0.12), 0.85), Vector3(0, 0.0, 0))
			I._part(m, I._cyl(0.009, 0.022, 1.55, 8), noir, Vector3(0, 1.0, 0))
			var laiton = I._mat("laiton274", Color(0.8, 0.62, 0.28), 0.25)
			laiton.metallic = 0.9
			I._part(m, I._cyl(0.06, 0.06, 0.08, 16), laiton, Vector3(0.06, 0.2, 0), Vector3(0, 0, 90))
			I._part(m, I._cyl(0.028, 0.028, 0.03, 12), laiton, Vector3(0.0, -0.27, 0))
			for k in range(4):
				I._part(m, I._cyl(0.014, 0.014, 0.006, 10), laiton, Vector3(0.018, 0.55 + k * 0.33, 0), Vector3(0, 0, 90))
			_pointe(m, 1.78)
		"moulinet_laiton", "moulinet_nacre":
			var c: Color = Color(0.8, 0.62, 0.28) if id == "moulinet_laiton" else Color(0.9, 0.9, 0.96)
			var mt = I._mat(id + "274", c, 0.2)
			mt.metallic = 0.85 if id == "moulinet_laiton" else 0.3
			I._part(m, I._cyl(0.045, 0.045, 0.04, 18), mt, Vector3(0, 0.045, 0), Vector3(90, 0, 0))
			I._part(m, I._cyl(0.03, 0.03, 0.05, 14), I._mat("bobine274", Color(0.85, 0.85, 0.8), 0.6), Vector3(0, 0.045, 0.03), Vector3(90, 0, 0))
			I._part(m, I._box_mesh(Vector3(0.05, 0.008, 0.008)), mt, Vector3(0.03, 0.045, -0.03))
			I._part(m, I._sphere(0.01), I._mat("manivelle274", Color(0.2, 0.15, 0.1), 0.6), Vector3(0.055, 0.045, -0.035))
			I._part(m, I._box_mesh(Vector3(0.012, 0.04, 0.012)), mt, Vector3(0, 0.0, 0.0))
		"fil_tresse", "fil_fluoro":
			var fil_c: Color = Color(0.25, 0.55, 0.3) if id == "fil_tresse" else Color(0.75, 0.9, 0.95)
			I._part(m, I._cyl(0.035, 0.035, 0.012, 16), I._mat("bobine_flasque274", Color(0.15, 0.15, 0.16), 0.5), Vector3(0, 0.006, 0))
			I._part(m, I._cyl(0.028, 0.028, 0.03, 16), I._mat(id + "274", fil_c, 0.4), Vector3(0, 0.027, 0))
			I._part(m, I._cyl(0.035, 0.035, 0.012, 16), I._mat("bobine_flasque274", Color(0.15, 0.15, 0.16), 0.5), Vector3(0, 0.048, 0))
		"ver_sable":
			var rose = I._mat("ver274", Color(0.85, 0.5, 0.48), 0.6)
			for k in range(6):
				I._part(m, I._sphere(0.008), rose, Vector3(-0.025 + k * 0.01, 0.006 + sin(k * 1.1) * 0.004, cos(k * 0.9) * 0.008))
		"crevette":
			var cr = I._mat("crevette274", Color(0.95, 0.55, 0.42), 0.5)
			I._part(m, I._sphere(0.014), cr, Vector3(0, 0.012, 0), Vector3.ZERO, Vector3(2.2, 0.9, 0.9))
			I._part(m, I._box_mesh(Vector3(0.02, 0.004, 0.018)), cr, Vector3(0.035, 0.01, 0), Vector3(0, 0, -20))
			for k in range(2):
				I._part(m, I._cyl(0.0008, 0.0008, 0.04, 4), cr, Vector3(-0.035, 0.016, -0.004 + k * 0.008), Vector3(0, 0, 70))
		"calamar_appat":
			I._part(m, I._box_mesh(Vector3(0.08, 0.006, 0.022)), I._mat("calamar274", Color(0.94, 0.9, 0.86), 0.5), Vector3(0, 0.004, 0), Vector3(0, 12, 0))
		"cuiller":
			var ch = I._mat("cuiller274", Color(0.88, 0.88, 0.9), 0.12)
			ch.metallic = 1.0
			I._part(m, I._sphere(0.02), ch, Vector3(0, 0.006, 0), Vector3.ZERO, Vector3(1.8, 0.3, 1.0))
			I._part(m, I._sphere(0.006), I._mat("cuiller_rouge274", Color(0.85, 0.15, 0.1), 0.4), Vector3(-0.025, 0.008, 0))
			I._part(m, I._cyl(0.003, 0.001, 0.02, 6), ch, Vector3(0.045, 0.006, 0), Vector3(0, 0, 90))
		"leurre_nageur":
			I._part(m, I._sphere(0.03), I._mat("nageur_dos274", Color(0.15, 0.5, 0.35), 0.3), Vector3(0, 0.014, 0), Vector3.ZERO, Vector3(2.4, 0.8, 0.7))
			I._part(m, I._sphere(0.028), I._mat("nageur_ventre274", Color(0.95, 0.9, 0.7), 0.3), Vector3(0, 0.008, 0), Vector3.ZERO, Vector3(2.3, 0.6, 0.66))
			I._part(m, I._box_mesh(Vector3(0.02, 0.003, 0.018)), I._mat("nageur_bavette274", Color(0.85, 0.9, 0.95), 0.1), Vector3(-0.08, 0.004, 0), Vector3(0, 0, 25))
			I._part(m, I._sphere(0.006), I._mat("oeil", Color(0.05, 0.05, 0.06), 0.2), Vector3(-0.055, 0.02, 0.015))
		"fusil_harpon", "fusil_harpon_long":
			# V276 : le fût de bois, la poignée, les sandows, la flèche par-dessus (vers -Z, la poignée sous le fût)
			var lg: float = 0.75 if id == "fusil_harpon" else 1.1
			var bois = I._mat("fusil_bois276", Color(0.36, 0.22, 0.12), 0.5)
			var noir = I._mat("fusil_noir276", Color(0.08, 0.08, 0.09), 0.6)
			var acier = I._mat("fusil_acier276", Color(0.72, 0.74, 0.76), 0.3)
			acier.metallic = 0.8
			I._part(m, I._box_mesh(Vector3(0.035, 0.04, lg)), bois, Vector3(0, 0.0, -lg * 0.5 + 0.12))
			I._part(m, I._box_mesh(Vector3(0.03, 0.11, 0.035)), noir, Vector3(0, -0.07, 0.04), Vector3(-12, 0, 0))
			I._part(m, I._box_mesh(Vector3(0.01, 0.03, 0.05)), noir, Vector3(0, -0.035, -0.02))
			for k in range(1 if id == "fusil_harpon" else 2):
				I._part(m, I._box_mesh(Vector3(0.012, 0.012, 0.32)), I._mat("sandow276", Color(0.55, 0.12, 0.08), 0.6), Vector3(-0.025 + k * 0.05, 0.02, -lg + 0.25))
			I._part(m, I._box_mesh(Vector3(0.007, 0.007, lg + 0.12)), acier, Vector3(0, 0.03, -lg * 0.5 + 0.06))
			I._part(m, I._box_mesh(Vector3(0.02, 0.02, 0.04)), acier, Vector3(0, 0.03, -lg - 0.01))
		"coupe_peche":
			# V277 : la coupe de laiton : le pied, la vasque, deux anses en nageoires, le poisson d'argent dessus
			var laiton = I._mat("coupe_laiton277", Color(0.85, 0.66, 0.3), 0.28)
			laiton.metallic = 0.85
			var argent = I._mat("coupe_argent277", Color(0.85, 0.87, 0.9), 0.25)
			argent.metallic = 0.85
			I._part(m, I._cyl(0.05, 0.065, 0.025), laiton, Vector3(0, 0.0125, 0))
			I._part(m, I._cyl(0.012, 0.016, 0.08), laiton, Vector3(0, 0.065, 0))
			I._part(m, I._cyl(0.06, 0.03, 0.09), laiton, Vector3(0, 0.15, 0))
			for sx in [-1.0, 1.0]:
				I._part(m, I._box_mesh(Vector3(0.035, 0.05, 0.008)), laiton, Vector3(sx * 0.075, 0.16, 0), Vector3(0, 0, sx * 25.0))
			I._part(m, I._sphere(0.018), argent, Vector3(0, 0.21, 0), Vector3.ZERO, Vector3(1.8, 0.8, 0.7))
			I._part(m, I._box_mesh(Vector3(0.012, 0.018, 0.004)), argent, Vector3(0.035, 0.215, 0))
		"combinaison":
			# V276 : la combinaison pliée : un torse plat noir, bandes bleues
			var neo = I._mat("neo276", Color(0.07, 0.07, 0.08), 0.75)
			var bleu = I._mat("neo_bleu276", Color(0.15, 0.35, 0.7), 0.7)
			I._part(m, I._box_mesh(Vector3(0.36, 0.05, 0.42)), neo, Vector3(0, 0.025, 0))
			I._part(m, I._box_mesh(Vector3(0.37, 0.052, 0.05)), bleu, Vector3(0, 0.026, -0.1))
			I._part(m, I._box_mesh(Vector3(0.12, 0.05, 0.3)), neo, Vector3(-0.2, 0.06, 0.05), Vector3(0, 0, 18))
			I._part(m, I._box_mesh(Vector3(0.12, 0.05, 0.3)), neo, Vector3(0.2, 0.06, 0.05), Vector3(0, 0, -18))
		"plume_traine":
			# V275 : la tête de plomb nacrée, l'œil, la jupe de plumes blanches (vers +X)
			var nacre = I._mat("plume_tete275", Color(0.86, 0.9, 0.95), 0.15)
			nacre.metallic = 0.7
			I._part(m, I._sphere(0.014), nacre, Vector3(-0.04, 0.012, 0), Vector3.ZERO, Vector3(1.5, 1.0, 1.0))
			I._part(m, I._sphere(0.004), I._mat("oeil", Color(0.05, 0.05, 0.06), 0.2), Vector3(-0.05, 0.016, 0.011))
			for k in range(10):
				var a: float = TAU * k / 10.0
				I._part(m, I._box_mesh(Vector3(0.07, 0.002, 0.008)), (I._mat("plume275", Color(0.97, 0.96, 0.92), 0.8) if k % 3 != 0 else I._mat("plume_bleue275", Color(0.35, 0.6, 0.85), 0.8)), Vector3(0.0, 0.012 + sin(a) * 0.009, cos(a) * 0.009), Vector3(a * 57.3, 0, -4))
		"turlutte":
			I._part(m, I._sphere(0.012), I._mat("turlutte274", Color(0.95, 0.45, 0.2), 0.4), Vector3(0, 0.01, 0), Vector3.ZERO, Vector3(3.0, 0.9, 0.9))
			for k in range(8):
				var a: float = TAU * k / 8.0
				I._part(m, I._cyl(0.0007, 0.0007, 0.012, 4), I._mat("aiguille274", Color(0.85, 0.85, 0.85), 0.3), Vector3(0.038, 0.01 + sin(a) * 0.006, cos(a) * 0.006), Vector3(0, 0, 60))


static func _pointe(m: Node3D, y: float) -> void:
	var tip := Marker3D.new()
	tip.name = "Pointe"
	tip.position = Vector3(0, y, 0)
	m.add_child(tip)


## Un poisson : un corps à sa forme (fuseau, haut, long, plat), la nageoire de queue, une dorsale, les yeux.
static func _poisson(I, m: Node3D, id: String) -> void:
	var l: Array = POISSONS[id]
	var lg: float = float(l[2])
	var h: float = float(l[3])
	var forme: String = str(l[4])
	var dos = I._mat("poisson274_" + id, l[0], 0.35)
	var ventre = I._mat("ventre274_" + id, l[1], 0.35)
	var ep: float = 0.38 if forme != "plat" else 0.18
	if forme == "seiche":
		I._part(m, I._sphere(lg * 0.5), dos, Vector3(0, lg * h * 0.5, 0), Vector3.ZERO, Vector3(1.0, h, 0.6))
		I._part(m, I._sphere(lg * 0.48), ventre, Vector3(0, lg * h * 0.4, 0), Vector3.ZERO, Vector3(0.96, h * 0.7, 0.62))
		for k in range(8):
			I._part(m, I._cyl(lg * 0.02, lg * 0.006, lg * 0.3, 5), dos, Vector3(-lg * 0.58, lg * h * 0.42, -lg * 0.12 + k * lg * 0.034), Vector3(0, 0, 90))
		for sz in [-1.0, 1.0]:
			I._part(m, I._sphere(lg * 0.05), I._mat("oeil", Color(0.05, 0.05, 0.06), 0.2), Vector3(-lg * 0.3, lg * h * 0.62, sz * lg * 0.2))
		return
	I._part(m, I._sphere(lg * 0.5), dos, Vector3(0, lg * h * 0.5, 0), Vector3.ZERO, Vector3(1, h, ep))
	I._part(m, I._sphere(lg * 0.45), ventre, Vector3(0, lg * h * 0.38, 0), Vector3.ZERO, Vector3(0.95, h * 0.7, ep * 0.9))
	# la queue (fourchue pour les nageurs du large), la dorsale
	var q: float = lg * (0.2 if forme != "long" else 0.12)
	I._part(m, I._box_mesh(Vector3(q, lg * maxf(h, 0.22) * 0.9, 0.01)), dos, Vector3(lg * 0.56, lg * h * 0.5, 0))
	I._part(m, I._box_mesh(Vector3(lg * (0.3 if forme != "long" else 0.5), lg * maxf(h, 0.2) * 0.35, 0.008)), dos, Vector3(0.02 * lg, lg * h * 1.0, 0), Vector3(0, 0, -12))
	if forme == "epee":
		I._part(m, I._cyl(lg * 0.012, lg * 0.002, lg * 0.45, 6), dos, Vector3(-lg * 0.7, lg * h * 0.55, 0), Vector3(0, 0, 90))
	for sz in [-1.0, 1.0]:
		I._part(m, I._sphere(lg * 0.045), I._mat("oeil", Color(0.05, 0.05, 0.06), 0.2), Vector3(-lg * 0.36, lg * h * 0.58, sz * lg * ep * 0.45))
