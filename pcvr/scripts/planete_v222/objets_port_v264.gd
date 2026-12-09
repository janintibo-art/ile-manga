extends RefCounted
## V264 : les modèles des objets neufs du Port des Nuages (inventory_v28.make_model) : le pot sans étiquette
## (un pot de gelée ambrée, un couvercle d'or, un ruban rose ; pas d'étiquette) et la page arrachée (une
## feuille jaunie pliée en quatre). I : l'inventaire (_part, _cyl, _sphere, _mat).

const IDS := ["pot_sans_etiquette", "page_arrachee"]


static func a(id: String) -> bool:
	return IDS.has(id)


static func modele(I, m: Node3D, id: String) -> void:
	match id:
		"pot_sans_etiquette":
			var verre = I._mat("pot_verre264", Color(0.95, 0.7, 0.35), 0.1)
			I._part(m, I._cyl(0.04, 0.042, 0.075, 16), verre, Vector3(0, 0.0375, 0))
			I._part(m, I._cyl(0.044, 0.044, 0.016, 16), I._mat("pot_or264", Color(1.0, 0.8, 0.3), 0.25), Vector3(0, 0.083, 0))
			I._part(m, I._cyl(0.046, 0.046, 0.01, 16), I._mat("pot_ruban264", Color(1.0, 0.55, 0.72), 0.6), Vector3(0, 0.07, 0))
			I._part(m, I._sphere(0.012), I._mat("pot_ruban264", Color(1.0, 0.55, 0.72), 0.6), Vector3(0.045, 0.07, 0), Vector3.ZERO, Vector3(1.0, 0.7, 1.6))
		"page_arrachee":
			var papier = I._mat("page_papier264", Color(0.9, 0.82, 0.6), 0.9)
			var feuille := BoxMesh.new()
			feuille.size = Vector3(0.07, 0.006, 0.09)
			I._part(m, feuille, papier, Vector3(0, 0.003, 0), Vector3(0, 8.0, 0))
			var pli := BoxMesh.new()
			pli.size = Vector3(0.07, 0.006, 0.045)
			I._part(m, pli, I._mat("page_papier264b", Color(0.85, 0.76, 0.52), 0.9), Vector3(0.004, 0.009, -0.02), Vector3(0, 8.0, 4.0))
			var encre := BoxMesh.new()
			encre.size = Vector3(0.045, 0.001, 0.004)
			for k in range(3):
				I._part(m, encre, I._mat("page_encre264", Color(0.25, 0.2, 0.18), 0.8), Vector3(0, 0.0065, 0.012 + k * 0.011), Vector3(0, 8.0, 0))
