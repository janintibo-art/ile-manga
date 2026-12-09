extends RefCounted
## V261 : les modèles des objets neufs de la Halle de la Gelée, à Haute-Gelée (inventory_v28.make_model) : le
## pot de gelée royale (chez Chantilly), le bonbon de nuage (chez Pistache), la bulle-souvenir (chez Tapioca :
## une bulle de verre de sucre, une toute petite île dedans). I : l'inventaire (_part, _cyl, _sphere, _mat).

const IDS := ["gelee_royale", "bonbon_nuage", "bulle_souvenir"]


static func a(id: String) -> bool:
	return IDS.has(id)


static func modele(I, m: Node3D, id: String) -> void:
	match id:
		"gelee_royale":
			var verre = I._mat("verre_gelee261", Color(0.92, 0.96, 1.0), 0.05)
			verre.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			verre.albedo_color = Color(0.92, 0.96, 1.0, 0.35)
			I._part(m, I._cyl(0.032, 0.03, 0.06, 16), verre, Vector3(0, 0.03, 0))
			var gelee = I._mat("gelee_royale261", Color(1.0, 0.72, 0.25), 0.08)
			gelee.emission_enabled = true
			gelee.emission = Color(1.0, 0.6, 0.2)
			gelee.emission_energy_multiplier = 0.15
			I._part(m, I._cyl(0.028, 0.027, 0.048, 16), gelee, Vector3(0, 0.026, 0))
			I._part(m, I._cyl(0.034, 0.034, 0.012, 16), I._mat("couvercle_or261", Color(1.0, 0.8, 0.3), 0.3), Vector3(0, 0.064, 0))
			I._part(m, I._sphere(0.008), I._mat("couvercle_or261", Color(1.0, 0.8, 0.3), 0.3), Vector3(0, 0.074, 0))
			I._part(m, I._cyl(0.0325, 0.0325, 0.018, 16), I._mat("etiquette261", Color(0.95, 0.92, 0.85), 0.7), Vector3(0, 0.03, 0))
		"bonbon_nuage":
			var rose = I._mat("bonbon_nuage261", Color(1.0, 0.82, 0.92), 0.6)
			for k in range(5):
				var an: float = TAU * k / 5.0
				I._part(m, I._sphere(0.018), rose, Vector3(cos(an) * 0.016, 0.02 + (k % 2) * 0.006, sin(an) * 0.016))
			I._part(m, I._sphere(0.022), rose, Vector3(0, 0.03, 0))
			I._part(m, I._cyl(0.004, 0.004, 0.06, 6), I._mat("baton261", Color(0.98, 0.97, 0.94), 0.8), Vector3(0, -0.012, 0))
		"bulle_souvenir":
			I._part(m, I._cyl(0.03, 0.036, 0.022, 16), I._mat("socle_or261", Color(1.0, 0.8, 0.3), 0.3), Vector3(0, 0.011, 0))
			var bulle = I._mat("bulle_verre261", Color(0.9, 0.95, 1.0), 0.02)
			bulle.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			bulle.albedo_color = Color(0.9, 0.95, 1.0, 0.25)
			bulle.rim_enabled = true
			bulle.rim = 0.8
			I._part(m, I._sphere(0.04), bulle, Vector3(0, 0.06, 0))
			# la petite île dedans : un cône renversé, un disque d'herbe, un dôme bleu
			I._part(m, I._cyl(0.016, 0.0, 0.02, 10), I._mat("roche_ile261", Color(0.62, 0.48, 0.62), 0.8), Vector3(0, 0.05, 0))
			I._part(m, I._cyl(0.017, 0.017, 0.003, 12), I._mat("herbe_ile261", Color(0.45, 0.75, 0.5), 0.8), Vector3(0, 0.061, 0))
			I._part(m, I._sphere(0.006), I._mat("dome_ile261", Color(0.25, 0.3, 0.85), 0.3), Vector3(0, 0.066, -0.004))
