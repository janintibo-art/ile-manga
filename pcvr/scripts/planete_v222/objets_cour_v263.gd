extends RefCounted
## V263 : les modèles des objets neufs de la cour et des jeux de Haute-Gelée (inventory_v28.make_model) : la
## médaille de l'Ordre de la Goutte (le roi la donne à la première audience : une goutte d'or sur un ruban bleu
## roi) et la coupe des rebonds (la première course de rebonds finie : une petite coupe d'or, une boule de gelée
## rose dedans). I : l'inventaire (_part, _cyl, _sphere, _mat).

const IDS := ["medaille_goutte", "coupe_rebonds"]


static func a(id: String) -> bool:
	return IDS.has(id)


static func modele(I, m: Node3D, id: String) -> void:
	match id:
		"medaille_goutte":
			var ruban = I._mat("ruban_ordre263", Color(0.18, 0.24, 0.72), 0.6)
			var lisere = I._mat("lisere_ordre263", Color(0.95, 0.92, 0.85), 0.7)
			var dore = I._mat("or_ordre263", Color(1.0, 0.8, 0.3), 0.25)
			var bande := BoxMesh.new()
			bande.size = Vector3(0.03, 0.003, 0.05)
			I._part(m, bande, ruban, Vector3(0, 0.0015, -0.02))
			var bord := BoxMesh.new()
			bord.size = Vector3(0.006, 0.0032, 0.05)
			I._part(m, bord, lisere, Vector3(0, 0.0016, -0.02))
			I._part(m, I._cyl(0.022, 0.022, 0.004, 20), dore, Vector3(0, 0.002, 0.02))
			# la goutte, en relief sur la médaille
			I._part(m, I._sphere(0.009), I._mat("goutte_ordre263", Color(0.4, 0.75, 0.95), 0.1), Vector3(0, 0.006, 0.024), Vector3.ZERO, Vector3(1.0, 0.5, 1.0))
			I._part(m, I._cyl(0.0, 0.007, 0.012, 10), I._mat("goutte_ordre263", Color(0.4, 0.75, 0.95), 0.1), Vector3(0, 0.006, 0.013), Vector3(-90, 0, 0), Vector3(1.0, 1.0, 0.5))
		"coupe_rebonds":
			var dore_c = I._mat("or_coupe263", Color(1.0, 0.8, 0.3), 0.2)
			I._part(m, I._cyl(0.03, 0.034, 0.012, 20), I._mat("socle_coupe263", Color(0.2, 0.22, 0.6), 0.5), Vector3(0, 0.006, 0))
			I._part(m, I._cyl(0.008, 0.012, 0.045, 12), dore_c, Vector3(0, 0.034, 0))
			I._part(m, I._cyl(0.04, 0.012, 0.05, 20), dore_c, Vector3(0, 0.08, 0))
			I._part(m, I._sphere(0.03), I._mat("gelee_coupe263", Color(0.95, 0.45, 0.65), 0.15), Vector3(0, 0.11, 0), Vector3.ZERO, Vector3(1.0, 0.8, 1.0))
			for cx in [-1.0, 1.0]:
				I._part(m, I._cyl(0.004, 0.004, 0.03, 8), dore_c, Vector3(cx * 0.045, 0.085, 0), Vector3(0, 0, -cx * 30.0))
