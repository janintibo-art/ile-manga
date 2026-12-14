extends RefCounted
## V268 : les bateaux de Maréa (ceux qui sont à quai dans les villages). Sept modèles, bâtis une fois chacun
## avec la boîte à outils (kit.gd), puis répétés par la carte graphique (un lot par modèle et par village).
## La proue regarde vers -z ; y = 0 à la flottaison.
##
## Les surfaces d'un modèle, dans cet ordre : « bois » (la coque, le pont, les mâts), « peinture » (le
## bordé du haut, la cabine : teinté par la couleur de chaque bateau), « voile », « corde », « paille ».

const Kit = preload("res://scripts/planete_v268/kit.gd")
const ORDRE := ["bois", "peinture", "voile", "voile_rouge", "corde", "paille", "vitre", "metal"]
## Le modèle : longueur, largeur, creux (du fond au plat-bord), tirant d'eau.
const MODELES := {
	"barque": {"L": 4.4, "B": 1.55, "D": 0.62, "T": 0.22},
	"peche": {"L": 8.6, "B": 2.9, "D": 1.25, "T": 0.5},
	"pirogue": {"L": 6.8, "B": 0.85, "D": 0.55, "T": 0.2},
	"jonque": {"L": 13.5, "B": 3.8, "D": 1.9, "T": 0.7},
	"voilier": {"L": 9.2, "B": 2.7, "D": 1.15, "T": 0.45},
	"caboteur": {"L": 19.0, "B": 5.2, "D": 2.7, "T": 1.0},
	"roseau": {"L": 5.6, "B": 1.25, "D": 0.5, "T": 0.18},
	# V269 : la navette (bateau de ligne entre les villages) ; le voilier, voiles hautes (il navigue)
	"navette": {"L": 16.0, "B": 4.6, "D": 2.0, "T": 0.8},
	"voilier_voile": {"L": 9.2, "B": 2.7, "D": 1.15, "T": 0.45},
}
## V269 : la navette : le pont arrière (où l'on s'assoit), la place des passagers (repère du bateau).
const NAVETTE_PONT: float = 0.9
## (les passagers s'assoient sur le pont supérieur, au-dessus du salon, derrière la timonerie : la vue est
## dégagée tout autour ; sur le pont arrière, on aurait le dos du salon sous le nez)
const NAVETTE_SIEGES := [Vector3(-1.05, 3.7, -0.75), Vector3(1.05, 3.7, -0.75), Vector3(-1.05, 3.7, 0.75), Vector3(1.05, 3.7, 0.75)]
static var _maillages: Dictionary = {}


static func dims(modele: String) -> Dictionary:
	return MODELES.get(modele, MODELES["barque"])


static func maillage(modele: String) -> ArrayMesh:
	if _maillages.has(modele):
		return _maillages[modele]
	var k: RefCounted = Kit.new()
	var d: Dictionary = dims(modele)
	var L: float = d["L"]
	var B: float = d["B"]
	var D: float = d["D"]
	var T: float = d["T"]
	match modele:
		"barque":
			_coque(k, L, B, D, T, 0.18, 0.0, true, "bois")
			_fond(k, L, B, D, T, 0.18, 0.0, true, 0.05)
			for z in [-0.7, 0.6]:
				k.boite("bois", Vector3(0, D - T - 0.14, z), Vector3(B * 0.86, 0.05, 0.3))
			# les rames, posées dedans
			for s in [-1.0, 1.0]:
				k.pieu("bois", Vector3(s * 0.3, D - T - 0.1, 1.5), Vector3(s * 0.42, D - T - 0.08, -1.2), 0.025, 0.02, 5)
				k.boite("bois", Vector3(s * 0.43, D - T - 0.08, -1.45), Vector3(0.14, 0.02, 0.5))
		"peche":
			_coque(k, L, B, D, T, 0.5, 0.1, true, "bois")
			_pont(k, L, B, D - T - 0.25)
			# la timonerie, à l'arrière
			var py: float = D - T - 0.25
			k.boite("peinture", Vector3(0, py + 1.0, 1.6), Vector3(1.9, 2.0, 2.1), Basis.IDENTITY, 0.5, 1)
			k.boite("bois", Vector3(0, py + 2.05, 1.6), Vector3(2.3, 0.1, 2.5))
			for s in [-1.0, 1.0]:
				k.quad("vitre", Vector3(s * 0.955, py + 1.15, 2.2) if s > 0 else Vector3(s * 0.955, py + 1.15, 1.0), Vector3(s * 0.955, py + 1.15, 1.0) if s > 0 else Vector3(s * 0.955, py + 1.15, 2.2),
					Vector3(s * 0.955, py + 1.75, 1.0) if s > 0 else Vector3(s * 0.955, py + 1.75, 2.2), Vector3(s * 0.955, py + 1.75, 2.2) if s > 0 else Vector3(s * 0.955, py + 1.75, 1.0))
			k.quad("vitre", Vector3(0.75, py + 1.15, 0.545), Vector3(-0.75, py + 1.15, 0.545), Vector3(-0.75, py + 1.75, 0.545), Vector3(0.75, py + 1.75, 0.545))
			# le mât de charge et sa bôme, un feu en tête
			k.pieu("bois", Vector3(0, py, -0.9), Vector3(0, py + 4.6, -0.9), 0.09, 0.06, 6)
			k.pieu("bois", Vector3(0, py + 1.3, -0.9), Vector3(0, py + 2.6, -3.4), 0.05, 0.04, 5)
			k.pieu("corde", Vector3(0, py + 4.5, -0.9), Vector3(0, py + 2.6, -3.4), 0.012, 0.012, 4)
			k.pieu("corde", Vector3(0, py + 4.5, -0.9), Vector3(0, py + 2.1, 0.55), 0.012, 0.012, 4)
			# des caisses à poisson et un tas de filets
			for c in [Vector3(-0.7, py + 0.2, -1.9), Vector3(0.1, py + 0.2, -2.3), Vector3(-0.6, py + 0.6, -2.0)]:
				k.boite("bois", c, Vector3(0.7, 0.4, 0.5), Basis(Vector3.UP, c.x))
			k.tour("corde", Vector3(0.75, py, -0.6), [Vector2(0.55, 0.0), Vector2(0.45, 0.3), Vector2(0.0, 0.42)], 7, 2.0)
		"pirogue":
			_coque(k, L, B, D, T, 0.35, 0.3, false, "bois")
			_fond(k, L, B, D, T, 0.35, 0.3, false, 0.04)
			for z in [-1.6, 0.0, 1.7]:
				k.boite("bois", Vector3(0, D - T - 0.1, z), Vector3(B * 0.8, 0.04, 0.22))
			# le balancier : deux bras, un flotteur
			for z2 in [-1.3, 1.3]:
				k.pieu("bois", Vector3(0, D - T + 0.02, z2), Vector3(2.5, 0.12, z2), 0.04, 0.035, 5)
			k.pieu("peinture", Vector3(2.5, 0.02, -2.3), Vector3(2.5, 0.02, 2.3), 0.13, 0.13, 6)
			# la voile en pince de crabe
			k.pieu("bois", Vector3(0, D - T - 0.1, -0.6), Vector3(0, 3.6, -0.3), 0.045, 0.03, 5)
			k.pieu("bois", Vector3(0, 0.9, -2.6), Vector3(0, 4.3, 1.2), 0.03, 0.02, 5)
			k.pieu("bois", Vector3(0, 0.9, -2.6), Vector3(0, 1.3, 2.4), 0.03, 0.02, 5)
			k.tri("voile", Vector3(0.02, 0.9, -2.6), Vector3(0.25, 1.3, 2.4), Vector3(0.1, 4.3, 1.2), Vector2(0, 1), Vector2(1, 1), Vector2(0.7, 0))
		"jonque":
			_coque(k, L, B, D, T, 0.7, 1.1, true, "bois")
			var pj: float = D - T - 0.3
			_pont(k, L, B, pj)
			# le château arrière et son toit
			k.boite("peinture", Vector3(0, pj + 0.8, 4.2), Vector3(B * 0.72, 1.6, 3.4), Basis.IDENTITY, 0.5, 1)
			k.toit_pans("bois", Vector3(0, pj + 1.6, 4.2), B * 0.72, 3.4, 0.7, Basis.IDENTITY, 0.45, 2.0, 0.25, 0.1)
			# deux mâts et leurs voiles à lattes
			for m in [[-2.8, 9.5, 5.2], [1.6, 7.5, 4.0]]:
				var mz: float = m[0]
				var mh: float = m[1]
				var ml: float = m[2]
				k.pieu("bois", Vector3(0, pj, mz), Vector3(0, pj + mh, mz), 0.13, 0.08, 6)
				var bas: float = pj + 1.6
				var n: int = 6
				for j in range(n):
					var y0: float = bas + (mh - 2.2) * j / n
					var y1: float = bas + (mh - 2.2) * (j + 1) / n
					var av: float = -ml * 0.3
					var ar: float = ml * 0.7 * (1.0 - 0.06 * j)
					k.quad("voile_rouge", Vector3(0.12, y0, mz + ar), Vector3(0.12, y0, mz + av), Vector3(0.12, y1, mz + av), Vector3(0.12, y1, mz + ar * 0.97), Vector2(1, 1.0 - float(j) / n), Vector2(0, 1.0 - float(j) / n), Vector2(0, 1.0 - float(j + 1) / n), Vector2(1, 1.0 - float(j + 1) / n))
					k.pieu("bois", Vector3(0.14, y0, mz + av), Vector3(0.14, y0, mz + ar), 0.03, 0.03, 4)
				k.pieu("bois", Vector3(0.14, bas + mh - 2.2, mz - ml * 0.3), Vector3(0.14, bas + mh - 2.2, mz + ml * 0.7 * 0.66), 0.035, 0.035, 4)
			# des lanternes de papier à la poupe (elles luisent la nuit avec les fenêtres)
			for s in [-1.0, 1.0]:
				k.tour("vitre", Vector3(s * B * 0.3, pj + 2.5, 5.9), [Vector2(0.06, 0.0), Vector2(0.16, 0.12), Vector2(0.16, 0.3), Vector2(0.06, 0.42)], 6, 1.0)
		"voilier":
			_coque(k, L, B, D, T, 0.45, 0.0, true, "bois")
			var pv: float = D - T - 0.2
			_pont(k, L, B, pv)
			k.boite("peinture", Vector3(0, pv + 0.35, 0.3), Vector3(1.7, 0.7, 3.0), Basis.IDENTITY, 0.5, 1)
			k.boite("bois", Vector3(0, pv + 0.73, 0.3), Vector3(1.85, 0.06, 3.15))
			for s in [-1.0, 1.0]:
				k.quad("vitre", Vector3(s * 0.855, pv + 0.3, 1.2) if s > 0 else Vector3(s * 0.855, pv + 0.3, -0.6), Vector3(s * 0.855, pv + 0.3, -0.6) if s > 0 else Vector3(s * 0.855, pv + 0.3, 1.2),
					Vector3(s * 0.855, pv + 0.58, -0.6) if s > 0 else Vector3(s * 0.855, pv + 0.58, 1.2), Vector3(s * 0.855, pv + 0.58, 1.2) if s > 0 else Vector3(s * 0.855, pv + 0.58, -0.6))
			# le mât, la bôme, la voile ferlée sur la bôme, le foc roulé sur son étai
			k.pieu("bois", Vector3(0, pv, -1.4), Vector3(0, pv + 10.5, -1.4), 0.085, 0.05, 6)
			k.pieu("bois", Vector3(0, pv + 1.5, -1.4), Vector3(0, pv + 1.45, 3.3), 0.05, 0.04, 5)
			k.pieu("voile", Vector3(0, pv + 1.68, -1.2), Vector3(0, pv + 1.62, 3.1), 0.15, 0.11, 6, 1.0)
			k.pieu("voile", Vector3(0, pv + 0.4, -4.2), Vector3(0, pv + 9.6, -1.5), 0.07, 0.03, 5, 1.0)
			k.pieu("corde", Vector3(0, pv + 10.4, -1.4), Vector3(0, pv + 0.6, 4.3), 0.012, 0.012, 4)
			for s2 in [-1.0, 1.0]:
				k.pieu("corde", Vector3(0, pv + 9.0, -1.4), Vector3(s2 * B * 0.47, pv + 0.1, -1.0), 0.012, 0.012, 4)
		"caboteur":
			_coque(k, L, B, D, T, 0.9, 0.5, true, "bois")
			var pc: float = D - T - 0.35
			_pont(k, L, B, pc)
			# le rouf arrière (la barre dessus), le rouf avant, la cale et son panneau
			k.boite("peinture", Vector3(0, pc + 1.1, 6.0), Vector3(B * 0.7, 2.2, 4.0), Basis.IDENTITY, 0.5, 1)
			k.boite("bois", Vector3(0, pc + 2.25, 6.0), Vector3(B * 0.78, 0.1, 4.4))
			k.boite("peinture", Vector3(0, pc + 0.6, -5.2), Vector3(B * 0.5, 1.2, 2.2), Basis.IDENTITY, 0.5, 1)
			k.boite("bois", Vector3(0, pc + 1.23, -5.2), Vector3(B * 0.56, 0.08, 2.5))
			k.boite("bois", Vector3(0, pc + 0.25, 0.4), Vector3(2.4, 0.5, 3.2))
			for s in [-1.0, 1.0]:
				for z in [4.8, 6.4]:
					k.quad("vitre", Vector3(s * B * 0.352, pc + 1.2, z + 0.4) if s > 0 else Vector3(s * B * 0.352, pc + 1.2, z - 0.4), Vector3(s * B * 0.352, pc + 1.2, z - 0.4) if s > 0 else Vector3(s * B * 0.352, pc + 1.2, z + 0.4),
						Vector3(s * B * 0.352, pc + 1.8, z - 0.4) if s > 0 else Vector3(s * B * 0.352, pc + 1.8, z + 0.4), Vector3(s * B * 0.352, pc + 1.8, z + 0.4) if s > 0 else Vector3(s * B * 0.352, pc + 1.8, z - 0.4))
			# deux mâts à corne, voiles ferlées ; le beaupré
			for m2 in [[-3.2, 15.0], [3.2, 12.5]]:
				var z3: float = m2[0]
				var h3: float = m2[1]
				k.pieu("bois", Vector3(0, pc, z3), Vector3(0, pc + h3, z3), 0.17, 0.09, 7)
				k.pieu("bois", Vector3(0, pc + 2.2, z3), Vector3(0, pc + 2.1, z3 + 5.4), 0.07, 0.06, 5)
				k.pieu("voile", Vector3(0, pc + 2.45, z3 + 0.3), Vector3(0, pc + 2.35, z3 + 5.2), 0.22, 0.16, 6, 1.0)
				k.pieu("bois", Vector3(0, pc + h3 * 0.72, z3), Vector3(0, pc + h3 * 0.9, z3 + 3.6), 0.05, 0.04, 5)
				for s3 in [-1.0, 1.0]:
					k.pieu("corde", Vector3(0, pc + h3 * 0.8, z3), Vector3(s3 * B * 0.48, pc + 0.4, z3 + 0.8), 0.015, 0.015, 4)
					k.pieu("corde", Vector3(0, pc + h3 * 0.8, z3), Vector3(s3 * B * 0.48, pc + 0.4, z3 - 0.4), 0.015, 0.015, 4)
			k.pieu("bois", Vector3(0, pc + 0.9, -8.6), Vector3(0, pc + 2.2, -13.0), 0.1, 0.06, 6)
			k.pieu("corde", Vector3(0, pc + 14.6, -3.2), Vector3(0, pc + 2.1, -12.8), 0.015, 0.015, 4)
			# des caisses et des tonneaux sur le pont
			for c2 in [Vector3(-1.4, pc + 0.4, -1.6), Vector3(1.3, pc + 0.4, -2.2), Vector3(-1.2, pc + 0.4, 2.8)]:
				k.boite("bois", c2, Vector3(0.9, 0.8, 0.9), Basis(Vector3.UP, c2.z))
			for t in [Vector3(1.5, pc, 2.6), Vector3(1.6, pc, -0.6)]:
				k.tour("bois", t, [Vector2(0.3, 0.0), Vector2(0.37, 0.4), Vector2(0.3, 0.85)], 8)
		"voilier_voile":
			_coque(k, L, B, D, T, 0.45, 0.0, true, "bois")
			var pw: float = D - T - 0.2
			_pont(k, L, B, pw)
			k.boite("peinture", Vector3(0, pw + 0.35, 0.3), Vector3(1.7, 0.7, 3.0), Basis.IDENTITY, 0.5, 1)
			k.boite("bois", Vector3(0, pw + 0.73, 0.3), Vector3(1.85, 0.06, 3.15))
			# le mât, la bôme ; la grand-voile hissée (un peu creusée), le foc
			k.pieu("bois", Vector3(0, pw, -1.4), Vector3(0, pw + 10.5, -1.4), 0.085, 0.05, 6)
			k.pieu("bois", Vector3(0, pw + 1.5, -1.4), Vector3(0.55, pw + 1.45, 3.2), 0.05, 0.04, 5)
			var bas: Array = [Vector3(0, pw + 1.6, -1.35), Vector3(0.3, pw + 1.58, 0.9), Vector3(0.56, pw + 1.55, 3.1)]
			var haut_v: Vector3 = Vector3(0, pw + 10.2, -1.35)
			k.tri("voile", bas[0], bas[1], haut_v + Vector3(0.02, 0, 0), Vector2(0, 1), Vector2(0.5, 1), Vector2(0, 0))
			k.tri("voile", bas[1], bas[2], haut_v + Vector3(0.02, 0, 0), Vector2(0.5, 1), Vector2(1, 1), Vector2(0, 0))
			k.tri("voile", Vector3(0, pw + 0.45, -4.2), Vector3(0.45, pw + 1.1, -0.9), Vector3(0, pw + 9.4, -1.55), Vector2(0, 1), Vector2(1, 1), Vector2(0.3, 0))
			k.pieu("corde", Vector3(0, pw + 10.4, -1.4), Vector3(0, pw + 0.6, 4.3), 0.012, 0.012, 4)
			for s5 in [-1.0, 1.0]:
				k.pieu("corde", Vector3(0, pw + 9.0, -1.4), Vector3(s5 * B * 0.47, pw + 0.1, -1.0), 0.012, 0.012, 4)
		"navette":
			# la coque blanche, le pont de teck
			_coque(k, L, B, D, T, 0.55, 0.12, true, "peinture")
			var pn: float = NAVETTE_PONT
			_pont(k, L, B, pn)
			# le salon vitré, au milieu ; sa bande à la couleur de la ligne ; son toit
			var zs: float = -1.6
			var ls: float = 7.2
			var ws: float = B * 0.72
			k.boite("peinture", Vector3(0, pn + 1.1, zs), Vector3(ws, 2.2, ls), Basis.IDENTITY, 0.5, 1)
			k.boite("voile_rouge", Vector3(0, pn + 0.32, zs), Vector3(ws + 0.03, 0.26, ls + 0.03), Basis.IDENTITY, 0.5, 1)
			k.boite("bois", Vector3(0, pn + 2.26, zs), Vector3(ws + 0.35, 0.12, ls + 0.6))
			for s6 in [-1.0, 1.0]:
				var xw: float = s6 * (ws * 0.5 + 0.006)
				for f in range(5):
					var z0: float = zs - ls * 0.5 + 0.5 + f * 1.3
					var z1: float = z0 + 1.05
					if s6 > 0.0:
						k.quad("vitre", Vector3(xw, pn + 1.0, z1), Vector3(xw, pn + 1.0, z0), Vector3(xw, pn + 1.85, z0), Vector3(xw, pn + 1.85, z1))
					else:
						k.quad("vitre", Vector3(xw, pn + 1.0, z0), Vector3(xw, pn + 1.0, z1), Vector3(xw, pn + 1.85, z1), Vector3(xw, pn + 1.85, z0))
			var zf: float = zs - ls * 0.5 - 0.006
			k.quad("vitre", Vector3(ws * 0.42, pn + 1.05, zf), Vector3(-ws * 0.42, pn + 1.05, zf), Vector3(-ws * 0.42, pn + 1.9, zf), Vector3(ws * 0.42, pn + 1.9, zf))
			var zr: float = zs + ls * 0.5 + 0.006
			k.quad("vitre", Vector3(-0.5, pn + 0.05, zr), Vector3(0.5, pn + 0.05, zr), Vector3(0.5, pn + 1.95, zr), Vector3(-0.5, pn + 1.95, zr))
			# la timonerie, sur le toit, à l'avant
			k.boite("peinture", Vector3(0, pn + 2.9, zs - 2.2), Vector3(2.0, 1.2, 1.8), Basis.IDENTITY, 0.5, 1)
			k.boite("bois", Vector3(0, pn + 3.56, zs - 2.2), Vector3(2.3, 0.1, 2.1))
			k.quad("vitre", Vector3(0.85, pn + 2.95, zs - 3.106), Vector3(-0.85, pn + 2.95, zs - 3.106), Vector3(-0.85, pn + 3.4, zs - 3.106), Vector3(0.85, pn + 3.4, zs - 3.106))
			# (vue du pont supérieur, on voit l'arrière de la timonerie : vitré aussi, et ses côtés)
			k.quad("vitre", Vector3(-0.8, pn + 2.9, zs - 1.294), Vector3(0.8, pn + 2.9, zs - 1.294), Vector3(0.8, pn + 3.4, zs - 1.294), Vector3(-0.8, pn + 3.4, zs - 1.294))
			k.quad("vitre", Vector3(1.006, pn + 2.95, zs - 1.6), Vector3(1.006, pn + 2.95, zs - 2.8), Vector3(1.006, pn + 3.4, zs - 2.8), Vector3(1.006, pn + 3.4, zs - 1.6))
			k.quad("vitre", Vector3(-1.006, pn + 2.95, zs - 2.8), Vector3(-1.006, pn + 2.95, zs - 1.6), Vector3(-1.006, pn + 3.4, zs - 1.6), Vector3(-1.006, pn + 3.4, zs - 2.8))
			# le mât, le fanal en tête, le pavillon de la ligne
			k.pieu("metal", Vector3(0, pn + 2.3, zs + 2.6), Vector3(0, pn + 6.4, zs + 2.6), 0.06, 0.045, 6)
			k.tour("vitre", Vector3(0, pn + 6.4, zs + 2.6), [Vector2(0.06, 0.0), Vector2(0.12, 0.06), Vector2(0.12, 0.26), Vector2(0.0, 0.34)], 6, 1.0)
			k.quad("voile_rouge", Vector3(0, pn + 5.4, zs + 2.65), Vector3(0, pn + 5.45, zs + 4.1), Vector3(0, pn + 5.95, zs + 4.1), Vector3(0, pn + 6.15, zs + 2.65), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0))
			# le pont supérieur : deux rangs de bancs face à la proue, derrière la timonerie, une rambarde tout
			# autour, l'échelle qui y monte depuis le pont arrière
			var ps: float = pn + 2.32
			for zb2 in [-0.75, 0.75]:
				for s11 in [-1.0, 1.0]:
					k.boite("bois", Vector3(s11 * 1.05, ps + 0.43, zb2), Vector3(1.5, 0.07, 0.46))
					k.boite("bois", Vector3(s11 * 1.05, ps + 0.76, zb2 + 0.26), Vector3(1.5, 0.5, 0.06))
					for xb2 in [-0.6, 0.6]:
						k.boite("metal", Vector3(s11 * 1.05 + xb2, ps + 0.2, zb2), Vector3(0.06, 0.4, 0.4))
			var xh: float = (ws + 0.35) * 0.5 - 0.08
			var z_av: float = zs - 1.15
			var z_ar: float = zs + (ls + 0.6) * 0.5 - 0.08
			for s12 in [-1.0, 1.0]:
				k.pieu("metal", Vector3(s12 * xh, ps + 1.0, z_av), Vector3(s12 * xh, ps + 1.0, z_ar), 0.03, 0.03, 4)
				var zq: float = z_av
				while zq <= z_ar + 0.01:
					k.pieu("metal", Vector3(s12 * xh, ps, zq), Vector3(s12 * xh, ps + 1.0, zq), 0.025, 0.025, 4)
					zq += 1.45
			k.pieu("metal", Vector3(-xh, ps + 1.0, z_ar), Vector3(0.55, ps + 1.0, z_ar), 0.03, 0.03, 4)
			k.pieu("metal", Vector3(-xh, ps + 1.0, z_av), Vector3(xh, ps + 1.0, z_av), 0.03, 0.03, 4)
			for s13 in [-1.0, 1.0]:
				k.pieu("metal", Vector3(1.25 + s13 * 0.22, pn, zr + 0.12), Vector3(1.25 + s13 * 0.22, ps + 1.0, zr + 0.12), 0.025, 0.025, 4)
			var yb: float = pn + 0.3
			while yb < ps + 0.1:
				k.pieu("metal", Vector3(1.03, yb, zr + 0.12), Vector3(1.47, yb, zr + 0.12), 0.02, 0.02, 4)
				yb += 0.3
			# le pont arrière : deux rangs de bancs face à la proue, la rambarde
			for zb in [3.05, 4.75]:
				for s7 in [-1.0, 1.0]:
					k.boite("bois", Vector3(s7 * 1.05, pn + 0.45, zb), Vector3(1.6, 0.07, 0.48))
					k.boite("bois", Vector3(s7 * 1.05, pn + 0.78, zb + 0.27), Vector3(1.6, 0.5, 0.06))
					for xb in [-0.65, 0.65]:
						k.boite("metal", Vector3(s7 * 1.05 + xb, pn + 0.21, zb), Vector3(0.06, 0.42, 0.4))
			for s8 in [-1.0, 1.0]:
				var xr: float = s8 * (B * 0.46 - 0.12)
				k.pieu("metal", Vector3(xr, pn + 1.0, 2.0), Vector3(xr * 0.82, pn + 1.0, L * 0.5 - 0.35), 0.03, 0.03, 4)
				for zp in [2.0, 3.9, 5.8, 7.5]:
					var xp: float = lerpf(xr, xr * 0.82, (zp - 2.0) / (L * 0.5 - 2.35))
					k.pieu("metal", Vector3(xp, pn, zp), Vector3(xp, pn + 1.0, zp), 0.025, 0.025, 4)
			k.pieu("metal", Vector3(-B * 0.37, pn + 1.0, L * 0.5 - 0.35), Vector3(B * 0.37, pn + 1.0, L * 0.5 - 0.35), 0.03, 0.03, 4)
			# une bouée de chaque côté du salon, à l'arrière
			for s9 in [-1.0, 1.0]:
				var cb := Vector3(s9 * (ws * 0.5 + 0.06), pn + 1.25, zs + ls * 0.5 - 0.6)
				var avant_b: Vector3 = Vector3.ZERO
				for j in range(13):
					var ab: float = TAU * j / 12.0
					var pb: Vector3 = cb + Vector3(0, sin(ab) * 0.3, cos(ab) * 0.3)
					if j > 0:
						k.pieu("voile_rouge" if j % 3 != 0 else "peinture", avant_b, pb, 0.07, 0.07, 5)
					avant_b = pb
			# des défenses le long du bord
			for zd in [-4.5, -1.5, 1.5, 4.5]:
				for s10 in [-1.0, 1.0]:
					k.pieu("corde", Vector3(s10 * B * 0.5, pn + 0.2, zd), Vector3(s10 * B * 0.52, pn - 0.5, zd), 0.13, 0.13, 6)
		"roseau":
			# un bateau de roseaux : deux gros boudins liés, relevés aux deux bouts
			var n2: int = 10
			for s in [-1.0, 1.0]:
				var avant: Vector3 = Vector3.ZERO
				for i in range(n2 + 1):
					var f: float = -1.0 + 2.0 * i / n2
					var r: float = 0.3 * (1.0 - 0.75 * pow(absf(f), 2.5))
					var p := Vector3(s * B * 0.24 * (1.0 - 0.8 * pow(absf(f), 2.0)), -T + 0.3 + 0.75 * pow(absf(f), 2.6), f * L * 0.5)
					if i > 0:
						k.pieu("paille", avant, p, r * 1.02, r, 6, 1.0)
					avant = p
			k.boite("paille", Vector3(0, 0.02, 0.0), Vector3(B * 0.5, 0.08, L * 0.6), Basis.IDENTITY, 1.0)
			for z4 in [-1.9, -0.8, 0.8, 1.9]:
				k.pieu("corde", Vector3(-B * 0.42, 0.1, z4), Vector3(B * 0.42, 0.1, z4), 0.02, 0.02, 4)
			# un petit abri de roseaux au milieu
			k.toit_pignon("paille", "", Vector3(0, 0.1, 0.3), 0.9, 1.5, 0.75, Basis.IDENTITY, 0.05, 1.0)
	var am: ArrayMesh = k.maillage_unique(ORDRE)
	_maillages[modele] = am
	return am


## La coque : des couples d'un bout à l'autre, le bordé entre eux. « tonture » : le plat-bord se relève à
## l'avant ; « poupe » : à l'arrière aussi (les jonques) ; « tableau » : un arrière plat. Le haut du bordé
## est en « peinture ».
static func _coque(k: RefCounted, L: float, B: float, D: float, T: float, tonture: float, poupe: float, tableau: bool, mat: String) -> void:
	var ns: int = 10
	var nc: int = 5
	var couples: Array = []
	for i in range(ns + 1):
		var s: float = -1.0 + 2.0 * i / ns                       # -1 : l'arrière ; 1 : l'étrave
		var demi: float = B * 0.5 * (1.0 - pow(maxf(s, 0.0), 2.2) if s >= 0.0 else (1.0 - (0.18 if tableau else 0.85) * pow(-s, 2.4)))
		demi = maxf(demi, 0.02)
		var quille: float = -T + D * 0.9 * pow(maxf(0.0, s - 0.55) / 0.45, 2.0) + (0.0 if tableau else D * 0.8 * pow(maxf(0.0, -s - 0.6) / 0.4, 2.0))
		var haut: float = D - T + tonture * pow(maxf(s, 0.0), 2.0) + poupe * pow(maxf(-s, 0.0), 2.0)
		var pts: Array = []
		for j in range(nc + 1):
			var t: float = float(j) / nc
			pts.append(Vector3(demi * pow(t, 0.5), quille + (haut - quille) * pow(t, 1.7), -s * L * 0.5))
		couples.append(pts)
	for i2 in range(ns):
		for j2 in range(nc):
			var m: String = "peinture" if j2 == nc - 1 else mat
			var a: Vector3 = couples[i2][j2]
			var b: Vector3 = couples[i2 + 1][j2]
			var c: Vector3 = couples[i2 + 1][j2 + 1]
			var d: Vector3 = couples[i2][j2 + 1]
			var u0: float = float(i2) / ns * L * 0.5
			var u1: float = float(i2 + 1) / ns * L * 0.5
			var v0: float = float(j2) / nc
			var v1: float = float(j2 + 1) / nc
			# tribord (x > 0) puis bâbord
			k.quad(m, a, b, c, d, Vector2(u0, 1.0 - v0), Vector2(u1, 1.0 - v0), Vector2(u1, 1.0 - v1), Vector2(u0, 1.0 - v1))
			k.quad(m, Vector3(-b.x, b.y, b.z), Vector3(-a.x, a.y, a.z), Vector3(-d.x, d.y, d.z), Vector3(-c.x, c.y, c.z), Vector2(u1, 1.0 - v0), Vector2(u0, 1.0 - v0), Vector2(u0, 1.0 - v1), Vector2(u1, 1.0 - v1))
	if tableau:
		var ar: Array = couples[0]
		for j3 in range(nc):
			var p0: Vector3 = ar[j3]
			var p1: Vector3 = ar[j3 + 1]
			k.quad("peinture" if j3 == nc - 1 else mat, Vector3(-p0.x, p0.y, p0.z), Vector3(p0.x, p0.y, p0.z), Vector3(p1.x, p1.y, p1.z), Vector3(-p1.x, p1.y, p1.z))
	# le plat-bord : une lisse le long du haut
	for i3 in range(ns):
		for s2 in [-1.0, 1.0]:
			var q0: Vector3 = couples[i3][nc]
			var q1: Vector3 = couples[i3 + 1][nc]
			k.pieu("bois", Vector3(q0.x * s2, q0.y, q0.z), Vector3(q1.x * s2, q1.y, q1.z), 0.035, 0.035, 4)


## V270 : le plancher du fond d'un bateau ouvert (barque, pirogue), à la hauteur « y » au-dessus de la
## flottaison : sans lui, on voit l'eau de la mer dans le bateau. Il épouse la coque (mêmes couples que
## _coque), un peu en retrait.
static func _fond(k: RefCounted, L: float, B: float, D: float, T: float, tonture: float, poupe: float, tableau: bool, y: float) -> void:
	var ns: int = 20
	var avant: Array = []
	for i in range(ns + 1):
		var s: float = -1.0 + 2.0 * i / ns
		var demi: float = B * 0.5 * (1.0 - pow(maxf(s, 0.0), 2.2) if s >= 0.0 else (1.0 - (0.18 if tableau else 0.85) * pow(-s, 2.4)))
		demi = maxf(demi, 0.02)
		var quille: float = -T + D * 0.9 * pow(maxf(0.0, s - 0.55) / 0.45, 2.0) + (0.0 if tableau else D * 0.8 * pow(maxf(0.0, -s - 0.6) / 0.4, 2.0))
		var haut: float = D - T + tonture * pow(maxf(s, 0.0), 2.0) + poupe * pow(maxf(-s, 0.0), 2.0)
		var w: float = 0.0
		if quille < y - 0.005 and haut > y:
			var t: float = pow((y - quille) / (haut - quille), 1.0 / 1.7)
			w = maxf(demi * pow(t, 0.5) - 0.02, 0.0)
		var cour: Array = [w, -s * L * 0.5]
		if i > 0 and (float(avant[0]) > 0.0 or w > 0.0):
			var w0: float = avant[0]
			var z0: float = avant[1]
			var z1: float = cour[1]
			k.quad("bois", Vector3(-w0, y, z0), Vector3(w0, y, z0), Vector3(w, y, z1), Vector3(-w, y, z1),
				Vector2(-w0, z0) * 0.6, Vector2(w0, z0) * 0.6, Vector2(w, z1) * 0.6, Vector2(-w, z1) * 0.6)
		avant = cour


## Le pont : des planches à la hauteur « y », de la largeur de la coque à cette hauteur (à peu près).
static func _pont(k: RefCounted, L: float, B: float, y: float) -> void:
	var ns: int = 8
	var avant_demi: float = 0.0
	var avant_z: float = 0.0
	for i in range(ns + 1):
		var s: float = -0.96 + 1.9 * i / ns
		var demi: float = B * 0.46 * (1.0 - pow(maxf(s, 0.0), 2.2) if s >= 0.0 else (1.0 - 0.18 * pow(-s, 2.4)))
		var z: float = -s * L * 0.5
		if i > 0:
			k.quad("bois", Vector3(-avant_demi, y, avant_z), Vector3(avant_demi, y, avant_z), Vector3(demi, y, z), Vector3(-demi, y, z),
				Vector2(-avant_demi, avant_z) * 0.6, Vector2(avant_demi, avant_z) * 0.6, Vector2(demi, z) * 0.6, Vector2(-demi, z) * 0.6)
		avant_demi = demi
		avant_z = z
