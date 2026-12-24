extends RefCounted
## V278 : les modèles des objets de Lagon-Clair (inventory_v28.make_model) : le chapeau et le panier de palme
## tressés par Natte, le bouillon d'algues d'Écaille. I : l'inventaire (_part, _cyl, _sphere, _box_mesh, _mat).

const IDS := ["chapeau_palme", "panier_palme", "bouillon_algues"]


static func a(id: String) -> bool:
	return IDS.has(id)


static func modele(I, m: Node3D, id: String) -> void:
	var palme: StandardMaterial3D = I._mat("palme_tressee", Color(0.78, 0.66, 0.42), 0.95)
	var palme_f: StandardMaterial3D = I._mat("palme_foncee", Color(0.6, 0.48, 0.28), 0.95)
	match id:
		"chapeau_palme":
			# un large bord plat, une calotte ronde, deux tresses plus foncées autour
			I._part(m, I._cyl(0.2, 0.21, 0.012, 24), palme, Vector3(0, 0.006, 0))
			I._part(m, I._cyl(0.075, 0.095, 0.09, 18), palme, Vector3(0, 0.055, 0))
			I._part(m, I._sphere(0.075), palme, Vector3(0, 0.1, 0), Vector3.ZERO, Vector3(1.0, 0.45, 1.0))
			I._part(m, I._cyl(0.097, 0.097, 0.018, 18), palme_f, Vector3(0, 0.025, 0))
			I._part(m, I._cyl(0.205, 0.205, 0.006, 24), palme_f, Vector3(0, 0.013, 0), Vector3.ZERO, Vector3(1.0, 1.0, 1.0))
		"panier_palme":
			# un panier rond, évasé, son bord roulé, une anse en arceau
			I._part(m, I._cyl(0.11, 0.085, 0.12, 16), palme, Vector3(0, 0.06, 0))
			I._part(m, I._cyl(0.115, 0.115, 0.016, 16), palme_f, Vector3(0, 0.12, 0))
			for k in range(9):
				var a9: float = PI * k / 8.0
				I._part(m, I._cyl(0.008, 0.008, 0.03, 5), palme_f, Vector3(cos(a9) * 0.105, 0.13 + sin(a9) * 0.1, 0), Vector3(0, 0, rad_to_deg(a9)))
		"bouillon_algues":
			# un bol de bois, le bouillon vert, des brins d'algue qui dépassent
			I._part(m, I._cyl(0.075, 0.045, 0.06, 16), I._mat("bol_bois", Color(0.46, 0.3, 0.18), 0.7), Vector3(0, 0.03, 0))
			I._part(m, I._cyl(0.068, 0.068, 0.004, 16), I._mat("bouillon_vert", Color(0.28, 0.42, 0.16), 0.3), Vector3(0, 0.052, 0))
			for k2 in range(3):
				var a2: float = TAU * k2 / 3.0 + 0.4
				I._part(m, I._box_mesh(Vector3(0.012, 0.05, 0.004)), I._mat("algue_brin", Color(0.14, 0.34, 0.16), 0.6), Vector3(cos(a2) * 0.03, 0.07, sin(a2) * 0.03), Vector3(0, rad_to_deg(a2), 15))
