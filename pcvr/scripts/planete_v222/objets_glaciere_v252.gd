extends RefCounted
## V252 : les modèles des objets neufs du quartier de la Glacière (inventory_v28.make_model) : le beignet du
## Dégel (chez Fondue), le gel à crête (chez Givrette), le disque de glace gravé (à la Boîte à Chansons).
## Petits : on les tient dans la main, on les pose sur un comptoir. I : l'inventaire (_part, _cyl, _sphere,
## _box_mesh, _mat). V253 : le bonnet de Glagla (trouvé dans le nid des Grelottins, sous la Glacière).

const IDS := ["beignet_degel", "gel_crete", "disque_glace", "bonnet_glagla"]


static func a(id: String) -> bool:
	return IDS.has(id)


static func modele(I, m: Node3D, id: String) -> void:
	match id:
		"beignet_degel":
			var pate = I._mat("beignet252", Color(0.86, 0.56, 0.22), 0.75)
			var t := TorusMesh.new()
			t.inner_radius = 0.014
			t.outer_radius = 0.042
			t.rings = 16
			t.ring_segments = 8
			I._part(m, t, pate, Vector3(0, 0.014, 0), Vector3.ZERO, Vector3(1.0, 1.25, 1.0))
			var sucre = I._mat("sucre252", Color(0.98, 0.97, 0.94), 0.9)
			for k in range(10):
				var an: float = TAU * k / 10.0
				I._part(m, I._sphere(0.0035), sucre, Vector3(cos(an) * 0.029, 0.03, sin(an) * 0.029))
		"gel_crete":
			I._part(m, I._cyl(0.028, 0.03, 0.04, 14), I._mat("pot_gel252", Color(0.75, 0.88, 0.95), 0.15), Vector3(0, 0.02, 0))
			I._part(m, I._cyl(0.031, 0.031, 0.012, 14), I._mat("couvercle_gel252", Color(0.6, 0.28, 0.9), 0.4), Vector3(0, 0.046, 0))
			var pique = I._mat("crete_gel252", Color(0.95, 0.85, 0.2), 0.5)
			for k2 in range(3):
				I._part(m, I._cyl(0.0, 0.005, 0.016, 5), pique, Vector3(-0.008 + k2 * 0.008, 0.06, 0))
		"disque_glace":
			var glace = I._mat("disque252", Color(0.72, 0.88, 1.0), 0.05)
			glace.emission_enabled = true
			glace.emission = Color(0.4, 0.7, 1.0)
			glace.emission_energy_multiplier = 0.25
			I._part(m, I._cyl(0.085, 0.085, 0.005, 32), glace, Vector3(0, 0.003, 0))
			I._part(m, I._cyl(0.03, 0.03, 0.006, 20), I._mat("etiquette252", Color(0.85, 0.2, 0.6), 0.6), Vector3(0, 0.0035, 0))
			I._part(m, I._cyl(0.004, 0.004, 0.008, 8), I._mat("trou252", Color(0.05, 0.05, 0.07), 0.6), Vector3(0, 0.004, 0))
		"bonnet_glagla":
			var bleu = I._mat("laine_bleue253", Color(0.2, 0.42, 0.88), 0.95)
			var blanc = I._mat("laine_blanche253", Color(0.94, 0.95, 0.97), 0.95)
			for k3 in range(5):
				I._part(m, I._cyl(0.075 - (k3 + 1) * 0.012, 0.075 - k3 * 0.012, 0.028, 14), bleu if k3 % 2 == 0 else blanc, Vector3(0, 0.014 + k3 * 0.028, 0))
			I._part(m, I._cyl(0.079, 0.079, 0.026, 14), blanc, Vector3(0, 0.01, 0))
			I._part(m, I._sphere(0.03), blanc, Vector3(0, 0.155, 0))
