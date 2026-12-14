extends RefCounted
## V269 : les routes de la mer de Maréa et le pilote d'un bateau qui les suit (les navettes, les bateaux des
## habitants).
##
## Les routes : une ligne droite d'un point à un autre, qui contourne les villages (un cercle autour de
## chacun) et l'Escale des Lumens. Tout est sur le plan de l'eau : des Vector2 (x, z) du monde.
##
## Le pilote (« Coque ») : une liste d'étapes (aller à un point, tourner sur place, attendre), suivie image
## par image. Comme L'Hirondelle de Port-Azur (ferry_v56.gd) : le bateau avance droit vers son but et son cap
## tourne vers lui à sa vitesse ; en marche arrière, l'arrière d'abord. Le cap : la rotation autour de y, la
## proue regarde vers -z.

const Villages = preload("res://scripts/planete_v268/villages.gd")
const MARGE: float = 38.0          # autour d'un village : son rayon, plus ça
const ESCALE: float = 46.0         # le rayon de l'Escale des Lumens, plus de la marge


## Les cercles à contourner : [centre (Vector2, monde), rayon]. Les dix villages, puis l'Escale.
static func obstacles(centre: Vector3, aire: Vector3) -> Array:
	var o: Array = []
	for v in Villages.VILLAGES:
		var p: Vector2 = v["pos"]
		o.append([Vector2(centre.x + p.x, centre.z + p.y), float(v["rayon"]) + MARGE])
	o.append([Vector2(aire.x, aire.z), ESCALE])
	return o


## La route de « a » à « b » : une suite de points (b compris, a non) qui ne traverse aucun cercle. Les
## cercles qui contiennent a ou b sont laissés de côté (on part d'un village, on y arrive) ; un point de
## détour n'est jamais dans un autre cercle (on l'en pousse dehors).
static func chemin(a: Vector2, b: Vector2, obs: Array) -> Array:
	var exempts: Array = []
	for i in range(obs.size()):
		var c: Vector2 = obs[i][0]
		if (a - c).length() < float(obs[i][1]) or (b - c).length() < float(obs[i][1]):
			exempts.append(i)
	var r: Array = []
	_chemin(a, b, obs, exempts, r, 0)
	r.append(b)
	return r


static func _chemin(a: Vector2, b: Vector2, obs: Array, exempts: Array, sortie: Array, prof: int) -> void:
	if prof > 6:
		return
	var ab: Vector2 = b - a
	var lg: float = ab.length()
	if lg < 1.0:
		return
	var u: Vector2 = ab / lg
	var gene: int = -1
	var t_gene: float = INF
	for i in range(obs.size()):
		if exempts.has(i):
			continue
		var c: Vector2 = obs[i][0]
		var rr: float = obs[i][1]
		var t: float = clampf((c - a).dot(u), 0.0, lg)
		if (a + u * t - c).length() < rr and t < t_gene:
			gene = i
			t_gene = t
	if gene < 0:
		return
	# on passe à côté du cercle, du côté où la ligne droite le frôle
	var c2: Vector2 = obs[gene][0]
	var r2: float = obs[gene][1]
	var proche: Vector2 = a + u * clampf((c2 - a).dot(u), 0.0, lg)
	var n: Vector2 = proche - c2
	if n.length() < 0.5:
		n = Vector2(-u.y, u.x)
	var w: Vector2 = c2 + n.normalized() * (r2 + 12.0) * 1.12
	# (pas dans un autre cercle : on l'en sort)
	for passe in range(4):
		var bouge: bool = false
		for j in range(obs.size()):
			if exempts.has(j):
				continue
			var cj: Vector2 = obs[j][0]
			var rj: float = obs[j][1]
			if (w - cj).length() < rj + 8.0:
				var dj: Vector2 = w - cj
				if dj.length() < 0.5:
					dj = n
				w = cj + dj.normalized() * (rj + 14.0)
				bouge = true
		if not bouge:
			break
	_chemin(a, w, obs, exempts, sortie, prof + 1)
	sortie.append(w)
	_chemin(w, b, obs, exempts, sortie, prof + 1)


## La distance d'un point à un segment (sur l'eau).
static func au_segment(q: Vector2, a: Vector2, b: Vector2) -> float:
	var ab: Vector2 = b - a
	var t: float = clampf((q - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return (q - (a + ab * t)).length()


## Le cap (rotation y) qui fait regarder la proue dans la direction « d » (sur l'eau).
static func cap_vers(d: Vector2) -> float:
	return atan2(-d.x, -d.y)


static func avant(cap: float) -> Vector2:
	return Vector2(-sin(cap), -cos(cap))


## Le pilote d'un bateau.
class Coque:
	extends RefCounted
	var pos: Vector2 = Vector2.ZERO
	var cap: float = 0.0
	var vitesse: float = 0.0
	var L: float = 10.0
	var B: float = 3.0
	var virage: float = 0.4            # rad/s
	var accel: float = 1.0             # m/s²
	var etapes: Array = []             # {"t": "va"|"tourne"|"attend", …}
	var i: int = 0
	var t_etape: float = 0.0
	var boucle: bool = true
	var gene: bool = false             # quelqu'un devant : on freine, on attend
	var gene_s: float = 0.0            # depuis combien de temps

	func etape() -> Dictionary:
		return etapes[i] if i < etapes.size() else {}

	## Une image : le bateau avance d'une étape. Rend l'étape qu'il vient de finir ({} sinon).
	func avancer(delta: float) -> Dictionary:
		if etapes.is_empty():
			return {}
		var e: Dictionary = etapes[i]
		var fini: bool = false
		t_etape += delta
		gene_s = gene_s + delta if gene else 0.0
		match str(e["t"]):
			"va":
				var to: Vector2 = e["to"]
				var d: Vector2 = to - pos
				var dist: float = d.length()
				var v: float = float(e["v"])
				if bool(e.get("fin", false)):
					v = minf(v, maxf(sqrt(2.0 * accel * 0.7 * dist), 0.5))
				if gene:
					v = 0.0
				# (quelqu'un devant : on freine fort ; sinon, en douceur)
				vitesse = move_toward(vitesse, v, delta * accel * (3.5 if gene else (2.0 if v < vitesse else 1.0)))
				var seuil: float = 0.3 if bool(e.get("fin", false)) else maxf(6.0, vitesse * 1.6)
				if dist < seuil:
					if bool(e.get("fin", false)):
						pos = to
					fini = true
				elif dist > 0.001:
					var rev: bool = bool(e.get("rev", false))
					var veut: float = atan2(-d.x, -d.y) + (PI if rev else 0.0)
					cap = rotate_toward(cap, veut, delta * virage)
					pos += d / dist * minf(vitesse * delta, dist)
			"tourne":
				vitesse = move_toward(vitesse, 0.0, delta * accel * 2.0)
				var but: float = float(e["cap"])
				if not gene:
					cap = rotate_toward(cap, but, delta * virage)
				if absf(angle_difference(cap, but)) < 0.01:
					cap = but
					fini = true
			"attend":
				vitesse = move_toward(vitesse, 0.0, delta * accel * 2.0)
				if t_etape >= float(e["s"]):
					fini = true
		if not fini:
			return {}
		t_etape = 0.0
		i += 1
		if i >= etapes.size():
			i = 0 if boucle else etapes.size() - 1
		return e

	## Le point devant la proue, à « loin » mètres (pour regarder si la voie est libre).
	func devant(loin: float) -> Vector2:
		var e: Dictionary = etape()
		var sens: float = -1.0 if (not e.is_empty() and bool(e.get("rev", false))) else 1.0
		return pos + Routes_avant(cap) * sens * loin

	static func Routes_avant(c: float) -> Vector2:
		return Vector2(-sin(c), -cos(c))

	## « q » est-il sur la route du bateau, dans les « loin » mètres à venir ?
	func voit(q: Vector2, loin: float, large: float) -> bool:
		var e: Dictionary = etape()
		if e.is_empty() or str(e["t"]) == "attend":
			return false
		var sens: float = -1.0 if bool(e.get("rev", false)) else 1.0
		var f: Vector2 = Routes_avant(cap) * sens
		var rel: Vector2 = q - pos
		var long: float = rel.dot(f)
		if long < L * 0.3 or long > L * 0.5 + loin:
			return false
		return absf(rel.dot(Vector2(-f.y, f.x))) < B * 0.5 + large

	## « q » touche-t-il la coque (à « marge » près) ?
	func touche(q: Vector2, marge: float) -> bool:
		var f: Vector2 = Routes_avant(cap)
		var a: Vector2 = pos + f * (L * 0.5 - B * 0.3)
		var b: Vector2 = pos - f * (L * 0.5 - B * 0.3)
		var ab: Vector2 = b - a
		var t: float = clampf((q - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
		return (q - (a + ab * t)).length() < B * 0.5 + marge
