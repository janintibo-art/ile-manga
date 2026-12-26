extends RefCounted
## V282 : les modèles des objets de la grande histoire (inventory_v28.make_model) : l'étiquette de livraison
## tombée du robot collecteur. I : l'inventaire (_part, _cyl, _sphere, _box_mesh, _mat).

const IDS := ["etiquette_lueurs"]


static func a(id: String) -> bool:
	return IDS.has(id)


static func modele(I, m: Node3D, id: String) -> void:
	match id:
		"etiquette_lueurs":
			# une étiquette de carton (coin coupé), une bande rouge « FRAGILE », un œillet, une ficelle
			var carton: StandardMaterial3D = I._mat("carton_etiquette", Color(0.86, 0.76, 0.58), 0.9)
			var rouge: StandardMaterial3D = I._mat("bande_fragile", Color(0.78, 0.12, 0.1), 0.7)
			var bleu: StandardMaterial3D = I._mat("encre_lueurs", Color(0.14, 0.22, 0.48), 0.6)
			var metal: StandardMaterial3D = I._mat("oeillet_laiton", Color(0.78, 0.62, 0.3), 0.35)
			metal.metallic = 0.85
			var ficelle: StandardMaterial3D = I._mat("ficelle", Color(0.82, 0.78, 0.68), 0.95)
			I._part(m, I._box_mesh(Vector3(0.09, 0.003, 0.05)), carton, Vector3(0, 0.0015, 0))
			I._part(m, I._box_mesh(Vector3(0.022, 0.0031, 0.022)), carton, Vector3(-0.045, 0.0015, 0), Vector3(0, 45, 0))
			I._part(m, I._box_mesh(Vector3(0.07, 0.0034, 0.01)), rouge, Vector3(0.008, 0.0016, 0.016))
			for k in range(3):
				I._part(m, I._box_mesh(Vector3(0.05 - k * 0.012, 0.0034, 0.004)), bleu, Vector3(0.004 - k * 0.006, 0.0016, -0.004 - k * 0.008))
			I._part(m, I._cyl(0.005, 0.005, 0.004, 10), metal, Vector3(-0.047, 0.002, 0))
			for k2 in range(6):
				var a6: float = PI * 0.15 + k2 * 0.42
				I._part(m, I._cyl(0.0012, 0.0012, 0.014, 4), ficelle, Vector3(-0.058 - sin(a6) * 0.012, 0.0025, cos(a6) * 0.014), Vector3(90, rad_to_deg(a6), 0))
