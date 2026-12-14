extends RefCounted
## V268 : la boîte à outils de Maréa (les villages sur pilotis, les bateaux). Des pièces simples — une
## planche, un pieu, un toit — sont rangées par matière dans de grands tableaux ; à la fin, un maillage par
## matière (maillages()), et les boîtes où l'on marche (collisions()). Rien n'est créé nœud par nœud : un
## village entier tient en une dizaine de maillages.
##
## Les repères : x à droite, y en haut, z vers soi. Les textures se répètent tous les « 1 / k » mètres.

var lots: Dictionary = {}            # matière -> [sommets, normales, uv, indices]
var boites: Array = []               # [Transform3D, taille] : les boîtes de collision
var origine := Transform3D()         # tout ce qu'on ajoute passe par ce repère (un village, une maison)


func _lot(mat: String) -> Array:
	if not lots.has(mat):
		lots[mat] = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array(), PackedInt32Array()]
	return lots[mat]


## Un quadrilatère : a, b, c, d dans le sens inverse des aiguilles d'une montre quand on le regarde de face
## (en bas à gauche, en bas à droite, en haut à droite, en haut à gauche) ; sa normale est calculée.
func quad(mat: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, ua := Vector2(0, 0), ub := Vector2(1, 0), uc := Vector2(1, 1), ud := Vector2(0, 1)) -> void:
	var l: Array = _lot(mat)
	var v: PackedVector3Array = l[0]
	var n: PackedVector3Array = l[1]
	var uv: PackedVector2Array = l[2]
	var ix: PackedInt32Array = l[3]
	var a2: Vector3 = origine * a
	var b2: Vector3 = origine * b
	var c2: Vector3 = origine * c
	var d2: Vector3 = origine * d
	var nn: Vector3 = (b2 - a2).cross(c2 - a2).normalized()
	var i0: int = v.size()
	v.append(a2)
	v.append(b2)
	v.append(c2)
	v.append(d2)
	n.append(nn)
	n.append(nn)
	n.append(nn)
	n.append(nn)
	uv.append(ua)
	uv.append(ub)
	uv.append(uc)
	uv.append(ud)
	ix.append(i0)
	ix.append(i0 + 2)
	ix.append(i0 + 1)
	ix.append(i0)
	ix.append(i0 + 3)
	ix.append(i0 + 2)
	l[0] = v
	l[1] = n
	l[2] = uv
	l[3] = ix


func tri(mat: String, a: Vector3, b: Vector3, c: Vector3, ua := Vector2(0, 0), ub := Vector2(1, 0), uc := Vector2(0.5, 1)) -> void:
	var l: Array = _lot(mat)
	var v: PackedVector3Array = l[0]
	var n: PackedVector3Array = l[1]
	var uv: PackedVector2Array = l[2]
	var ix: PackedInt32Array = l[3]
	var a2: Vector3 = origine * a
	var b2: Vector3 = origine * b
	var c2: Vector3 = origine * c
	var nn: Vector3 = (b2 - a2).cross(c2 - a2).normalized()
	var i0: int = v.size()
	v.append(a2)
	v.append(b2)
	v.append(c2)
	n.append(nn)
	n.append(nn)
	n.append(nn)
	uv.append(ua)
	uv.append(ub)
	uv.append(uc)
	ix.append(i0)
	ix.append(i0 + 2)
	ix.append(i0 + 1)
	l[0] = v
	l[1] = n
	l[2] = uv
	l[3] = ix


## Une boîte : son centre, sa taille, son orientation. « k » : répétitions de la texture par mètre ;
## « sans » : les faces qu'on ne dessine pas (1 dessous, 2 dessus).
func boite(mat: String, centre: Vector3, taille: Vector3, base := Basis.IDENTITY, k: float = 0.5, sans: int = 0) -> void:
	var hx: Vector3 = base.x * taille.x * 0.5
	var hy: Vector3 = base.y * taille.y * 0.5
	var hz: Vector3 = base.z * taille.z * 0.5
	var sx: float = taille.x * k
	var sy: float = taille.y * k
	var sz: float = taille.z * k
	# devant (+z), derrière, droite (+x), gauche
	quad(mat, centre - hx - hy + hz, centre + hx - hy + hz, centre + hx + hy + hz, centre - hx + hy + hz, Vector2(0, sy), Vector2(sx, sy), Vector2(sx, 0), Vector2(0, 0))
	quad(mat, centre + hx - hy - hz, centre - hx - hy - hz, centre - hx + hy - hz, centre + hx + hy - hz, Vector2(0, sy), Vector2(sx, sy), Vector2(sx, 0), Vector2(0, 0))
	quad(mat, centre + hx - hy + hz, centre + hx - hy - hz, centre + hx + hy - hz, centre + hx + hy + hz, Vector2(0, sy), Vector2(sz, sy), Vector2(sz, 0), Vector2(0, 0))
	quad(mat, centre - hx - hy - hz, centre - hx - hy + hz, centre - hx + hy + hz, centre - hx + hy - hz, Vector2(0, sy), Vector2(sz, sy), Vector2(sz, 0), Vector2(0, 0))
	if sans & 2 == 0:
		quad(mat, centre - hx + hy + hz, centre + hx + hy + hz, centre + hx + hy - hz, centre - hx + hy - hz, Vector2(0, sz), Vector2(sx, sz), Vector2(sx, 0), Vector2(0, 0))
	if sans & 1 == 0:
		quad(mat, centre - hx - hy - hz, centre + hx - hy - hz, centre + hx - hy + hz, centre - hx - hy + hz, Vector2(0, sz), Vector2(sx, sz), Vector2(sx, 0), Vector2(0, 0))


## Un pieu, un mât, une corde : un cylindre de « a » à « b » (rayons ra en bas, rb en haut), sans fonds.
func pieu(mat: String, a: Vector3, b: Vector3, ra: float, rb: float = -1.0, cotes: int = 6, k: float = 0.5) -> void:
	if rb < 0.0:
		rb = ra
	var axe: Vector3 = b - a
	var long: float = axe.length()
	if long < 0.001:
		return
	axe /= long
	var u: Vector3 = axe.cross(Vector3.RIGHT if absf(axe.x) < 0.9 else Vector3.FORWARD).normalized()
	var w: Vector3 = axe.cross(u)
	var tour: float = TAU * maxf(ra, rb) * k
	for i in range(cotes):
		var a0: float = TAU * i / cotes
		var a1: float = TAU * (i + 1) / cotes
		var d0: Vector3 = u * cos(a0) + w * sin(a0)
		var d1: Vector3 = u * cos(a1) + w * sin(a1)
		quad(mat, a + d0 * ra, a + d1 * ra, b + d1 * rb, b + d0 * rb,
			Vector2(tour * i / cotes, long * k), Vector2(tour * (i + 1) / cotes, long * k), Vector2(tour * (i + 1) / cotes, 0), Vector2(tour * i / cotes, 0))


## Une forme tournée autour de l'axe vertical : « profil » est une liste de (rayon, hauteur), du bas vers le
## haut (un phare, un tonneau, un toit de chaume, une jarre).
func tour(mat: String, pied: Vector3, profil: Array, cotes: int = 12, k: float = 0.5) -> void:
	for j in range(profil.size() - 1):
		var p0: Vector2 = profil[j]
		var p1: Vector2 = profil[j + 1]
		var rm: float = maxf(p0.x, p1.x)
		var v0: float = float(j) / (profil.size() - 1)
		var v1: float = float(j + 1) / (profil.size() - 1)
		var lon: float = maxf(1.0, round(TAU * rm * k))
		var haut: float = maxf(1.0, round((p1 - p0).length() * k)) if profil.size() <= 2 else (p1 - p0).length() * k
		for i in range(cotes):
			var a0: float = TAU * i / cotes
			var a1: float = TAU * (i + 1) / cotes
			var d0 := Vector3(cos(a0), 0, sin(a0))
			var d1 := Vector3(cos(a1), 0, sin(a1))
			var u0: float = lon * i / cotes
			var u1: float = lon * (i + 1) / cotes
			if p1.x < 0.001:
				tri(mat, pied + d1 * p0.x + Vector3.UP * p0.y, pied + d0 * p0.x + Vector3.UP * p0.y, pied + Vector3.UP * p1.y, Vector2(u1, haut), Vector2(u0, haut), Vector2((u0 + u1) * 0.5, 0))
			elif p0.x < 0.001:
				tri(mat, pied + Vector3.UP * p0.y, pied + d0 * p1.x + Vector3.UP * p1.y, pied + d1 * p1.x + Vector3.UP * p1.y, Vector2((u0 + u1) * 0.5, haut), Vector2(u0, 0), Vector2(u1, 0))
			else:
				quad(mat, pied + d1 * p0.x + Vector3.UP * p0.y, pied + d0 * p0.x + Vector3.UP * p0.y, pied + d0 * p1.x + Vector3.UP * p1.y, pied + d1 * p1.x + Vector3.UP * p1.y,
					Vector2(u1, (1.0 - v0) * haut if profil.size() > 2 else haut), Vector2(u0, (1.0 - v0) * haut if profil.size() > 2 else haut), Vector2(u0, (1.0 - v1) * haut if profil.size() > 2 else 0.0), Vector2(u1, (1.0 - v1) * haut if profil.size() > 2 else 0.0))


## Un toit à deux pentes posé sur un rectangle (larg selon x, prof selon z, le faîte le long de z), haut de
## « h », qui déborde de « bord » ; les deux pignons en « mur ». « centre » : le milieu du haut des murs.
## (Les toits n'ont pas de dessous : leur matière se voit des deux côtés.)
func toit_pignon(mat: String, mur: String, centre: Vector3, larg: float, prof: float, h: float, base := Basis.IDENTITY, bord: float = 0.4, k: float = 0.5) -> void:
	var x: Vector3 = base.x
	var z: Vector3 = base.z
	var up: Vector3 = base.y
	var hl: float = larg * 0.5 + bord
	var hp: float = prof * 0.5 + bord
	var bas: float = -bord * h / (larg * 0.5)                 # le bas du débord descend sous le haut du mur
	var pente: float = Vector2(hl, h - bas).length()
	var faite: Vector3 = centre + up * h
	for s in [-1.0, 1.0]:
		var e0: Vector3 = centre + x * hl * s + up * bas
		if s > 0.0:
			quad(mat, e0 + z * hp, e0 - z * hp, faite - z * hp, faite + z * hp, Vector2(0, pente * k), Vector2(hp * 2.0 * k, pente * k), Vector2(hp * 2.0 * k, 0), Vector2(0, 0))
		else:
			quad(mat, e0 - z * hp, e0 + z * hp, faite + z * hp, faite - z * hp, Vector2(0, pente * k), Vector2(hp * 2.0 * k, pente * k), Vector2(hp * 2.0 * k, 0), Vector2(0, 0))
	if mur != "":
		for s2 in [-1.0, 1.0]:
			var g: Vector3 = centre + z * prof * 0.5 * s2
			if s2 > 0.0:
				tri(mur, g - x * larg * 0.5, g + x * larg * 0.5, g + up * h, Vector2(0, h * k), Vector2(larg * k, h * k), Vector2(larg * 0.5 * k, 0))
			else:
				tri(mur, g + x * larg * 0.5, g - x * larg * 0.5, g + up * h, Vector2(0, h * k), Vector2(larg * k, h * k), Vector2(larg * 0.5 * k, 0))


## Un toit à quatre pans sur un rectangle : « h » sa hauteur, « faite » la longueur du faîte (0 : une pointe),
## « bord » le débord, « retrousse » : le bord se relève d'autant (les toits des Mille-Lanternes), « creux » :
## les pans se creusent (0 : droits).
func toit_pans(mat: String, centre: Vector3, larg: float, prof: float, h: float, base := Basis.IDENTITY, bord: float = 0.5, faite: float = 0.0, retrousse: float = 0.0, creux: float = 0.0, k: float = 0.5) -> void:
	var x: Vector3 = base.x
	var z: Vector3 = base.z
	var up: Vector3 = base.y
	var hl: float = larg * 0.5 + bord
	var hp: float = prof * 0.5 + bord
	var hf: float = minf(faite * 0.5, hp - 0.05)
	var coins: Array = [centre + x * hl + z * hp, centre - x * hl + z * hp, centre - x * hl - z * hp, centre + x * hl - z * hp]
	var hauts: Array = [centre + z * hf + up * h, centre + z * hf + up * h, centre - z * hf + up * h, centre - z * hf + up * h]
	var pas: int = 4 if (retrousse > 0.0 or creux > 0.0) else 1
	for c in range(4):
		var a: Vector3 = coins[c]
		var b: Vector3 = coins[(c + 1) % 4]
		var ha: Vector3 = hauts[c]
		var hb: Vector3 = hauts[(c + 1) % 4]
		var lg: float = (b - a).length()
		for j in range(pas):
			var t0: float = float(j) / pas
			var t1: float = float(j + 1) / pas
			var p0a: Vector3 = _pan(a, ha, t0, retrousse, creux, up)
			var p0b: Vector3 = _pan(b, hb, t0, retrousse, creux, up)
			var p1a: Vector3 = _pan(a, ha, t1, retrousse, creux, up)
			var p1b: Vector3 = _pan(b, hb, t1, retrousse, creux, up)
			var pente: float = (ha - a).length()
			if (p1a - p1b).length() < 0.01:
				tri(mat, p0b, p0a, p1a, Vector2(lg * (1.0 - t0) * k, (1.0 - t0) * pente * k), Vector2(0, (1.0 - t0) * pente * k), Vector2(lg * 0.5 * (1.0 - t0) * k, (1.0 - t1) * pente * k))
			else:
				quad(mat, p0b, p0a, p1a, p1b, Vector2(lg * k, (1.0 - t0) * pente * k), Vector2(0, (1.0 - t0) * pente * k), Vector2(0, (1.0 - t1) * pente * k), Vector2(lg * k, (1.0 - t1) * pente * k))


static func _pan(bas: Vector3, haut: Vector3, t: float, retrousse: float, creux: float, up: Vector3) -> Vector3:
	var p: Vector3 = bas.lerp(haut, t)
	# le bord relevé (au tout début de la pente), et le creux au milieu
	return p + up * (retrousse * pow(1.0 - t, 3.0) - creux * sin(t * PI))


## Une boîte où l'on marche et contre laquelle on bute (dans le repère courant).
func collision(centre: Vector3, taille: Vector3, base := Basis.IDENTITY) -> void:
	boites.append([origine * Transform3D(base, centre), taille])


## Les maillages : un par matière. « matieres » : clé -> Material.
func maillages(parent: Node3D, matieres: Dictionary, nom: String, ombres: Array = []) -> Array:
	var faits: Array = []
	for mat in lots:
		var l: Array = lots[mat]
		if (l[0] as PackedVector3Array).is_empty():
			continue
		var arr: Array = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = l[0]
		arr[Mesh.ARRAY_NORMAL] = l[1]
		arr[Mesh.ARRAY_TEX_UV] = l[2]
		arr[Mesh.ARRAY_INDEX] = l[3]
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var mi := MeshInstance3D.new()
		mi.name = "%s_%s" % [nom, mat]
		mi.mesh = am
		mi.material_override = matieres.get(mat, null)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if (ombres.is_empty() or mat in ombres) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(mi)
		faits.append(mi)
	lots.clear()
	return faits


## Un seul maillage à plusieurs surfaces (pour une forme répétée : un bateau), dans l'ordre de « ordre ».
func maillage_unique(ordre: Array) -> ArrayMesh:
	var am := ArrayMesh.new()
	for mat in ordre:
		if not lots.has(mat) or (lots[mat][0] as PackedVector3Array).is_empty():
			continue
		var l: Array = lots[mat]
		var arr: Array = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = l[0]
		arr[Mesh.ARRAY_NORMAL] = l[1]
		arr[Mesh.ARRAY_TEX_UV] = l[2]
		arr[Mesh.ARRAY_INDEX] = l[3]
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		am.surface_set_name(am.get_surface_count() - 1, str(mat))
	lots.clear()
	return am


func collisions(parent: Node3D, nom: String) -> StaticBody3D:
	if boites.is_empty():
		return null
	var corps := StaticBody3D.new()
	corps.name = nom
	corps.collision_layer = 1
	corps.collision_mask = 0
	for b in boites:
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = b[1]
		cs.shape = bx
		cs.transform = b[0]
		corps.add_child(cs)
	parent.add_child(corps)
	boites.clear()
	return corps
