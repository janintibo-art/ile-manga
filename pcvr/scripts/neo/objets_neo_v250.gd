extends RefCounted
## V250 : les modèles des objets qu'on achète dans les boutiques de Néopolis (inventory_v28.make_model) :
## l'onigiri, le bento, le pain au melon, le thé vert, le café latte, le gâteau au thé vert, le thé aux
## perles, le jus de mangue, les gyozas, le plateau de sushis, le sirop au miel, les pastilles, le manga,
## le bouquet, le robot de poche, la bague de jade, le foulard. Petits : on les tient dans la main, on les
## pose sur un comptoir. I : l'inventaire (ses aides _part, _cyl, _box_mesh, _sphere, _mat).

const IDS := ["onigiri", "bento", "pain_melon", "the_vert", "cafe_latte", "gateau_matcha", "the_perles", "jus_mangue", "gyoza",
	"plateau_sushi", "sirop_toux", "pastilles_miel", "manga_neo", "bouquet_neo", "robot_poche", "bague_jade", "foulard_neo"]


static func a(id: String) -> bool:
	return IDS.has(id)


static func modele(I, m: Node3D, id: String) -> void:
	match id:
		"onigiri":
			var riz = I._mat("riz250", Color(0.97, 0.96, 0.92), 0.8)
			var algue = I._mat("algue250", Color(0.06, 0.12, 0.08), 0.6)
			I._part(m, I._cyl(0.0, 0.055, 0.075, 3), riz, Vector3(0, 0.038, 0), Vector3(90, 0, 0), Vector3(1.0, 1.0, 0.5))
			I._part(m, I._box_mesh(Vector3(0.05, 0.04, 0.042)), algue, Vector3(0, 0.02, 0))
		"bento":
			var boite = I._mat("bento_boite250", Color(0.12, 0.08, 0.06), 0.4)
			I._part(m, I._box_mesh(Vector3(0.2, 0.045, 0.14)), boite, Vector3(0, 0.022, 0))
			I._part(m, I._box_mesh(Vector3(0.09, 0.012, 0.12)), I._mat("riz250", Color(0.97, 0.96, 0.92), 0.8), Vector3(-0.045, 0.045, 0))
			I._part(m, I._sphere(0.012), I._mat("prune250", Color(0.75, 0.1, 0.15), 0.5), Vector3(-0.045, 0.052, 0))
			I._part(m, I._box_mesh(Vector3(0.08, 0.015, 0.05)), I._mat("poulet250", Color(0.72, 0.42, 0.2), 0.6), Vector3(0.05, 0.047, -0.03))
			I._part(m, I._box_mesh(Vector3(0.08, 0.015, 0.05)), I._mat("oeuf250", Color(0.98, 0.82, 0.3), 0.6), Vector3(0.05, 0.047, 0.03))
		"pain_melon":
			I._part(m, I._sphere(0.06), I._mat("pain_melon250", Color(0.95, 0.78, 0.4), 0.8), Vector3(0, 0.03, 0), Vector3.ZERO, Vector3(1.0, 0.55, 1.0))
		"the_vert", "jus_mangue", "sirop_toux":
			var c: Color = {"the_vert": Color(0.55, 0.72, 0.3), "jus_mangue": Color(1.0, 0.65, 0.15), "sirop_toux": Color(0.85, 0.55, 0.15)}[id]
			var h: float = 0.16 if id != "sirop_toux" else 0.1
			var verre = I._mat("verre_bout_%s" % id, Color(c.r, c.g, c.b), 0.1)
			I._part(m, I._cyl(0.03, 0.03, h, 12), verre, Vector3(0, h * 0.5, 0))
			I._part(m, I._cyl(0.031, 0.031, h * 0.4, 12), I._mat("etiq_%s" % id, Color(0.95, 0.95, 0.9), 0.6), Vector3(0, h * 0.45, 0))
			I._part(m, I._cyl(0.013, 0.013, 0.02, 8), I._mat("bouchon250", Color(0.15, 0.4, 0.2) if id == "the_vert" else Color(0.9, 0.9, 0.9), 0.5), Vector3(0, h + 0.01, 0))
		"cafe_latte", "the_perles":
			var gob = I._mat("gobelet_%s" % id, Color(0.95, 0.94, 0.9) if id == "cafe_latte" else Color(0.85, 0.75, 0.62), 0.5)
			I._part(m, I._cyl(0.04, 0.032, 0.13, 14), gob, Vector3(0, 0.065, 0))
			if id == "cafe_latte":
				I._part(m, I._cyl(0.042, 0.042, 0.012, 14), I._mat("couvercle250", Color(0.15, 0.12, 0.1), 0.5), Vector3(0, 0.135, 0))
				I._part(m, I._cyl(0.041, 0.035, 0.04, 14), I._mat("manchon250", Color(0.6, 0.42, 0.28), 0.9), Vector3(0, 0.07, 0))
			else:
				for k in range(6):
					var aa: float = TAU * k / 6.0
					I._part(m, I._sphere(0.008), I._mat("perle_tapioca250", Color(0.12, 0.07, 0.05), 0.3), Vector3(cos(aa) * 0.018, 0.012, sin(aa) * 0.018))
				I._part(m, I._cyl(0.006, 0.006, 0.2, 6), I._mat("paille250", Color(0.95, 0.4, 0.6), 0.4), Vector3(0.01, 0.12, 0), Vector3(0, 0, 8))
		"gateau_matcha":
			I._part(m, I._cyl(0.06, 0.06, 0.05, 3), I._mat("matcha250", Color(0.45, 0.65, 0.25), 0.8), Vector3(0, 0.025, 0), Vector3(0, 30, 0))
			I._part(m, I._cyl(0.061, 0.061, 0.008, 3), I._mat("sucre250", Color(0.98, 0.98, 0.96), 0.9), Vector3(0, 0.052, 0), Vector3(0, 30, 0))
		"gyoza", "plateau_sushi":
			var plat = I._mat("barquette250", Color(0.1, 0.1, 0.1), 0.4)
			I._part(m, I._box_mesh(Vector3(0.2, 0.015, 0.12)), plat, Vector3(0, 0.008, 0))
			for k2 in range(6):
				var x: float = -0.075 + float(k2 % 3) * 0.075
				var z: float = -0.025 + float(k2 / 3) * 0.05
				if id == "gyoza":
					I._part(m, I._sphere(0.022), I._mat("gyoza250", Color(0.92, 0.82, 0.62), 0.7), Vector3(x, 0.025, z), Vector3.ZERO, Vector3(1.4, 0.6, 0.8))
				else:
					I._part(m, I._box_mesh(Vector3(0.045, 0.02, 0.03)), I._mat("riz250", Color(0.97, 0.96, 0.92), 0.8), Vector3(x, 0.025, z))
					I._part(m, I._box_mesh(Vector3(0.047, 0.008, 0.032)), I._mat(["saumon250", "thon250", "omelette250"][k2 % 3], [Color(0.98, 0.5, 0.35), Color(0.75, 0.12, 0.15), Color(0.98, 0.85, 0.35)][k2 % 3], 0.4), Vector3(x, 0.039, z))
		"pastilles_miel":
			I._part(m, I._cyl(0.035, 0.035, 0.02, 16), I._mat("boite_or250", Color(0.85, 0.66, 0.3), 0.3), Vector3(0, 0.01, 0))
		"manga_neo":
			I._part(m, I._box_mesh(Vector3(0.13, 0.025, 0.18)), I._mat("manga250", Color(0.95, 0.35, 0.3), 0.6), Vector3(0, 0.0125, 0))
			I._part(m, I._box_mesh(Vector3(0.125, 0.022, 0.174)), I._mat("pages250", Color(0.97, 0.95, 0.88), 0.9), Vector3(0.004, 0.0125, 0))
		"bouquet_neo":
			I._part(m, I._cyl(0.06, 0.015, 0.2, 10), I._mat("kraft250", Color(0.72, 0.55, 0.38), 0.9), Vector3(0, 0.1, 0))
			for k3 in range(7):
				var a3: float = TAU * k3 / 7.0
				I._part(m, I._sphere(0.022), I._mat("fleur_b%d_250" % (k3 % 3), [Color(0.95, 0.3, 0.45), Color(0.98, 0.85, 0.25), Color(0.98, 0.97, 0.95)][k3 % 3], 0.6), Vector3(cos(a3) * 0.035, 0.22 + 0.02 * float(k3 % 2), sin(a3) * 0.035))
		"robot_poche":
			var metal = I._mat("robot_poche250", Color(0.75, 0.78, 0.82), 0.3)
			I._part(m, I._box_mesh(Vector3(0.06, 0.06, 0.045)), metal, Vector3(0, 0.035, 0))
			I._part(m, I._box_mesh(Vector3(0.045, 0.035, 0.04)), metal, Vector3(0, 0.083, 0))
			var oeil = I._mat("oeil_poche250", Color(0.3, 0.9, 1.0), 0.3)
			oeil.emission_enabled = true
			oeil.emission = Color(0.3, 0.9, 1.0)
			oeil.emission_energy_multiplier = 2.0
			for sx in [-0.01, 0.01]:
				I._part(m, I._sphere(0.005), oeil, Vector3(sx, 0.087, 0.021))
		"bague_jade":
			I._part(m, I._cyl(0.012, 0.012, 0.004, 16), I._mat("argent250", Color(0.85, 0.86, 0.9), 0.2), Vector3(0, 0.002, 0))
			I._part(m, I._sphere(0.007), I._mat("jade250", Color(0.2, 0.7, 0.4), 0.2), Vector3(0, 0.01, 0))
		"foulard_neo":
			I._part(m, I._box_mesh(Vector3(0.14, 0.02, 0.1)), I._mat("soie250", Color(0.2, 0.3, 0.7), 0.3), Vector3(0, 0.01, 0))
			I._part(m, I._box_mesh(Vector3(0.1, 0.012, 0.06)), I._mat("soie_rose250", Color(0.95, 0.4, 0.6), 0.3), Vector3(0.01, 0.026, 0))
