extends RefCounted
## V262 : les modèles des objets neufs des monuments de Haute-Gelée (inventory_v28.make_model) : le catalogue du
## musée de la dynastie (chez Maître Calisson : un petit livre bleu roi, le titre d'or) et la carte du ciel
## d'Ysmara (chez Dame Bergamote, à l'Académie : un rouleau noué d'un ruban). I : l'inventaire (_part, _cyl,
## _sphere, _mat).

const IDS := ["catalogue_dynastie", "carte_ciel"]


static func a(id: String) -> bool:
	return IDS.has(id)


static func modele(I, m: Node3D, id: String) -> void:
	match id:
		"catalogue_dynastie":
			var couverture = I._mat("catalogue_bleu262", Color(0.16, 0.22, 0.68), 0.5)
			var pages = I._mat("catalogue_pages262", Color(0.96, 0.93, 0.84), 0.8)
			var dore = I._mat("catalogue_or262", Color(1.0, 0.8, 0.3), 0.3)
			var livre := BoxMesh.new()
			livre.size = Vector3(0.05, 0.016, 0.07)
			I._part(m, livre, couverture, Vector3(0, 0.008, 0))
			var tranche := BoxMesh.new()
			tranche.size = Vector3(0.046, 0.012, 0.066)
			I._part(m, tranche, pages, Vector3(0.003, 0.008, 0))
			var titre := BoxMesh.new()
			titre.size = Vector3(0.03, 0.001, 0.008)
			I._part(m, titre, dore, Vector3(0, 0.0165, -0.012))
			I._part(m, I._sphere(0.006), dore, Vector3(0, 0.0165, 0.01))
		"carte_ciel":
			var papier = I._mat("carte_ciel262", Color(0.94, 0.9, 0.8), 0.8)
			var rouleau = I._part(m, I._cyl(0.011, 0.011, 0.09, 12), papier, Vector3(0, 0.011, 0))
			rouleau.rotation_degrees = Vector3(0, 0, 90)
			var ruban = I._part(m, I._cyl(0.0125, 0.0125, 0.01, 12), I._mat("ruban_bleu262", Color(0.2, 0.3, 0.8), 0.5), Vector3(0, 0.011, 0))
			ruban.rotation_degrees = Vector3(0, 0, 90)
