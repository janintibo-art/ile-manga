extends RefCounted
## V254 : la Glacière, deuxième étage (sous le premier, derrière le bouchon de glace fondu) : ce qu'on y bâtit.
## Les salles sont celles de glaciere_caves.gd (V : la Glacière, ses outils, son kit) ; les deux grilles de la
## glace qui glisse (le Lac Gelé, la Salle des Miroirs) passent par V._b_grille, comme celles du premier étage.
##  - l'arrivée : le pied de l'escalier (on remonte au premier étage), la cascade gelée (l'eau du bouchon fondu,
##    qui a regelé en coulant), des cristaux ;
##  - la galerie : un couloir de glace polie, quatre Grelottins ;
##  - la salle du trône : haute de sept mètres ; le trône de Gros-Grelot, fait des blocs volés de Grêlon (le
##    premier bloc en haut, gravé d'un G), deux luges retournées pour accoudoirs, des tas de bonnets volés, de
##    cuillères ; quatre tas de neige d'où sortent les renforts ; le passage des Grelottins (on remonte au jour).

const C := 1.25


static func batir(V) -> void:
	_arrivee(V)
	_galerie(V)
	_trone(V)


## L'arrivée : un palier de glace, l'escalier qui remonte, la cascade gelée.
static func _arrivee(V) -> void:
	var x: float = V.X2
	var y: float = V.Y2
	V._in_room("e2_arrivee")
	V.kit.room(V.X(Vector3.ZERO), x - 4.5, x + 4.5, 0.0, 11.0, y, V.HAUT, "glace253b", "", [["n", x, 2.6, V.HAUT + 1.0], ["s", x, C + 0.02, V.PORTE]], "", 0.8, 2.5)
	V._sol(x - 4.5, x + 4.5, 0.0, 11.0, y)
	V._plafond(x - 5.3, x + 5.3, -0.8, 11.0, y)
	for s in [-1.0, 1.0]:
		V.kit.solid(V.X(Vector3(x + s * 1.7, y + V.HAUT * 0.5, -3.6)), Vector3(0.8, V.HAUT, 5.6), "glace253b", 2.5)
	V.kit.stair(V.W(Vector3(x, y, -0.2)), V.W(Vector3(x, y + 3.4, -5.4)), 2.6, "glace253")
	V.kit.box(V.X(Vector3(x, y + V.HAUT + 0.3, -3.6)), Vector3(4.2, 0.6, 5.6), "roche253", 3.0, 8)
	V.kit.box(V.X(Vector3(x, y + 4.0, -5.9)), Vector3(2.6, 1.4, 0.2), "noir253", 1.0, 16)
	V.kit.col_box(V.X(Vector3(x, y + 2.0, -0.9)), Vector3(2.6, 4.0, 0.3))
	# la cascade gelée : l'eau du bouchon a coulé par une fente du plafond, et regelé en route
	var cx: float = x + 3.7
	var rng := RandomNumberGenerator.new()
	rng.seed = 2541
	for k in range(7):
		var h0: float = y + k * 0.66
		var r0: float = 0.55 - 0.05 * k + rng.randf_range(-0.06, 0.06)
		V.kit.cyl(Transform3D(Basis(Vector3.UP, rng.randf() * TAU), V.W(Vector3(cx, h0, 6.0 + rng.randf_range(-0.1, 0.1)))), r0 + 0.08, r0, 0.7, "glacon253", 8, false, 1.0)
	V._ovale(Vector3(cx - 0.4, y, 6.0), Vector3(1.4, 0.12, 1.1), "patin254", 14, 3, true)
	for k2 in range(5):
		V._glacon(Vector3(cx - 0.3 + rng.randf_range(-0.5, 0.5), y + V.HAUT, 6.0 + rng.randf_range(-0.8, 0.8)), rng.randf_range(0.5, 1.3), 0.08)
	V.kit.col_cyl(V.W(Vector3(cx, y, 6.0)), 0.6, V.HAUT)
	V._cristaux(Vector3(x - 4.4, y + 3.0, 8.5), Vector3(1.0, -0.3, 0.0), 0.8, 4, 2542)
	V._cristaux(Vector3(x - 3.9, y, 1.2), Vector3(0.3, 1.0, 0.3), 0.9, 4, 2543)
	V._lumiere("e2_arrivee", Vector3(x - 3.7, y + 2.6, 8.5), Color(0.45, 0.82, 1.0), 0.9, 8.0)
	V._lumiere("e2_arrivee", Vector3(cx - 0.8, y + 1.6, 6.0), Color(0.5, 0.85, 1.0), 0.8, 6.0)
	V._lanterne("e2_arrivee", Vector3(x, y, 4.2), 0.9)
	V._congere(Vector3(x - 3.9, y, 10.2), 0.9, 0.35, 0.8)
	V._glacons(Vector3(x - 4.3, V.HAUT + y, 1.0), Vector3(x - 4.3, V.HAUT + y, 10.0), 9, 2544)
	V._glacons(Vector3(x - 1.2, V.HAUT + y, -0.4), Vector3(x + 1.2, V.HAUT + y, -0.4), 6, 2545)


## La galerie : un couloir de glace polie (ça glisse… pour les Grelottins aussi), des cristaux.
static func _galerie(V) -> void:
	var x: float = V.X2
	var y: float = V.Y2
	V._in_room("e2_galerie")
	V.kit.room(V.X(Vector3.ZERO), x - 3.6, x + 3.6, 21.0, 33.0, y, V.HAUT, "glace253", "", [["n", x, C + 0.02, V.PORTE], ["s", x, C + 0.02, V.PORTE]], "", 0.8, 2.5)
	V._sol(x - 3.6, x + 3.6, 21.0, 33.0, y, "patin254")
	V._plafond(x - 4.4, x + 4.4, 21.0, 33.0, y)
	V.gate("e2_galerie", "e2_galerie", Vector3(x, y, 33.4), C + 0.06, V.PORTE, 0.32, 0.0, "porte253", "flocon253")
	V._congere(Vector3(x - 3.2, y, 23.0), 0.9, 0.45, 1.6)
	V._congere(Vector3(x + 3.1, y, 28.5), 1.0, 0.5, 2.2)
	V._glacons(Vector3(x - 3.4, y + V.HAUT, 21.5), Vector3(x - 3.4, y + V.HAUT, 32.5), 12, 2546)
	V._glacons(Vector3(x + 3.4, y + V.HAUT, 21.5), Vector3(x + 3.4, y + V.HAUT, 32.5), 12, 2547)
	V._cristaux(Vector3(x - 3.55, y + 2.6, 26.0), Vector3(1.0, 0.2, 0.0), 0.8, 4, 2548)
	V._cristaux(Vector3(x + 3.55, y + 1.0, 31.0), Vector3(-1.0, 0.4, 0.0), 0.9, 4, 2549)
	V._lumiere("e2_galerie", Vector3(x - 2.9, y + 2.7, 26.0), Color(0.45, 0.82, 1.0), 0.9, 8.0)
	V._lumiere("e2_galerie", Vector3(x + 2.9, y + 1.5, 31.0), Color(0.45, 0.82, 1.0), 0.9, 8.0)
	# des bulles prises dans la glace du sol, des traces de glissades
	var rng := RandomNumberGenerator.new()
	rng.seed = 2550
	for i in range(18):
		var p: Vector3 = Vector3(x + rng.randf_range(-3.0, 3.0), y + 0.004, rng.randf_range(21.6, 32.4))
		V.kit.disc(Transform3D(Basis(), V.W(p)), rng.randf_range(0.03, 0.08), "bulle254", 8, 1.0)
	for j in range(6):
		var a: Vector3 = Vector3(x + rng.randf_range(-2.6, 2.6), y + 0.005, rng.randf_range(22.0, 31.5))
		V.kit.box(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.4, 0.4)), V.W(a)), Vector3(0.05, 0.002, rng.randf_range(1.2, 2.6)), "trace253", 1.0, 4)


## La salle du trône de Gros-Grelot.
static func _trone(V) -> void:
	var x: float = V.X2
	var y: float = V.Y2
	var h: float = V.HAUT2
	V._in_room("trone")
	V.kit.room(V.X(Vector3.ZERO), x - 8.0, x + 8.0, 44.25, 62.0, y, h, "glace253", "", [["n", x, C + 0.02, V.PORTE], ["e", 52.0, C + 0.02, V.PORTE]], "", 0.8, 2.5)
	V._sol(x - 8.0, x + 8.0, 44.25, 62.0, y)
	V._plafond(x - 8.8, x + 8.8, 44.25, 62.8, y, h)
	# au milieu, un grand rond de glace polie (la piste où il saute)
	V.kit.disc(Transform3D(Basis(), V.W(Vector3(x, y + 0.006, 52.5))), 5.2, "patin254", 40, 3.0)
	# le trône : les blocs de Grêlon, empilés ; le premier bloc, gravé d'un G, tout en haut
	var t: Vector3 = Vector3(x, y, 60.0)
	for k in [-1.0, 0.0, 1.0]:
		V.kit.box(V.X(t + Vector3(k * 1.0, 0.5, 0.0)), Vector3(0.98, 0.98, 0.98), "bloc254", 1.0)
		V.kit.box(V.X(t + Vector3(k * 1.0, 1.5, 0.8)), Vector3(0.98, 0.98, 0.98), "bloc254", 1.0)
		V.kit.box(V.X(t + Vector3(k * 1.0, 2.5, 0.8)), Vector3(0.98, 0.98, 0.98), "bloc254", 1.0)
	V.kit.box(V.X(t + Vector3(0.0, 3.5, 0.8)), Vector3(0.98, 0.98, 0.98), "premier254", 1.0)
	# (le G se lit depuis la salle, face au trône : le côté -x du bloc est à droite pour qui le regarde)
	for g in [[Vector3(0.22, 3.5, 0.29), Vector3(0.05, 0.5, 0.02)], [Vector3(0.0, 3.73, 0.29), Vector3(0.45, 0.05, 0.02)],
			[Vector3(0.0, 3.27, 0.29), Vector3(0.45, 0.05, 0.02)], [Vector3(-0.2, 3.38, 0.29), Vector3(0.05, 0.25, 0.02)], [Vector3(-0.1, 3.5, 0.29), Vector3(0.22, 0.05, 0.02)]]:
		V.kit.box(V.X(t + (g[0] as Vector3)), g[1], "joint253", 1.0)
	V.kit.col_box(V.X(t + Vector3(0.0, 1.5, 0.4)), Vector3(3.2, 3.0, 1.9))
	# les accoudoirs : deux luges retournées
	for s in [-1.0, 1.0]:
		var l: Vector3 = t + Vector3(s * 1.95, 0.0, 0.2)
		V.kit.box(V.X(l + Vector3(0, 0.75, 0)), Vector3(0.6, 0.06, 1.6), "bois253", 1.0)
		for e in [-0.6, 0.0, 0.6]:
			V.kit.box(V.X(l + Vector3(0, 0.38, e)), Vector3(0.5, 0.74, 0.06), "boissombre253", 1.0)
		for sx in [-0.28, 0.28]:
			V.kit.box(V.X(l + Vector3(sx, 0.82, 0)), Vector3(0.05, 0.05, 1.8), "fer253", 1.0)
		V.kit.col_box(V.X(l + Vector3(0, 0.4, 0)), Vector3(0.65, 0.8, 1.7))
	# les tas de bonnets volés, de cuillères ; une lanterne volée de chaque côté du trône
	V._tas_bonnets(Vector3(x - 5.2, y, 59.6), 1.8, 1.4, 0.8, 30, 2551)
	V._tas_bonnets(Vector3(x + 5.4, y, 59.0), 1.6, 1.5, 0.7, 26, 2552)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2553
	for k3 in range(24):
		var c: Vector3 = Vector3(x + 2.9 + rng.randf_range(-0.6, 0.6), y + 0.02 + rng.randf() * 0.1, 61.0 + rng.randf_range(-0.5, 0.4))
		V.kit.box(Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.4, 0.4)), V.W(c)), Vector3(0.03, 0.012, 0.17), "argent254", 1.0)
	V._lanterne("trone", Vector3(x - 2.6, y, 58.4), 2.4, h)
	V._lanterne("trone", Vector3(x + 2.6, y, 58.4), 2.4, h)
	# quatre tas de neige (les renforts en sortent)
	for q in V.TAS_RENFORTS:
		V._ovale(q, Vector3(1.0, 0.65, 0.9), "neige253", 14, 5, true)
		V.kit.col_cyl(V.W(q), 0.75, 0.6)
	# des cristaux géants dans les coins, de grands glaçons
	V._cristaux(Vector3(x - 7.6, y, 45.4), Vector3(0.4, 1.0, 0.3), 1.6, 5, 2554)
	V._cristaux(Vector3(x + 7.6, y, 45.4), Vector3(-0.4, 1.0, 0.3), 1.5, 5, 2555)
	V._lumiere("trone", Vector3(x - 6.6, y + 1.6, 46.3), Color(0.45, 0.82, 1.0), 1.1, 10.0)
	V._lumiere("trone", Vector3(x + 6.6, y + 1.6, 46.3), Color(0.45, 0.82, 1.0), 1.1, 10.0)
	V._lumiere("trone", Vector3(x, y + 5.2, 52.0), Color(0.6, 0.78, 1.0), 1.0, 14.0)
	for s2 in [-1.0, 1.0]:
		V._glacons(Vector3(x + s2 * 7.6, y + h, 45.0), Vector3(x + s2 * 7.6, y + h, 61.5), 16, 2556 + int(s2))
	V._glacons(Vector3(x - 4.0, y + h, 50.0), Vector3(x + 4.0, y + h, 55.0), 14, 2559)
	for k4 in range(6):
		var gp: Vector3 = Vector3(x + (k4 - 2.5) * 2.4, y + h, 47.0 + float(k4 % 3) * 4.5)
		V._glacon(gp, rng.randf_range(1.2, 2.1), 0.16)
	V._congere(Vector3(x - 7.0, y, 52.0), 1.2, 0.6, 2.6)
	V._congere(Vector3(x + 7.2, y, 56.5), 1.0, 0.5, 2.0)
	# le passage des Grelottins (à l'est) : un escalier qui remonte dans le noir, derrière une herse
	var px: float = x + 8.8
	V.kit.solid(V.X(Vector3(px + 1.2, y + V.PORTE * 0.5, 51.1)), Vector3(2.4, V.PORTE, 0.4), "glace253b", 2.0)
	V.kit.solid(V.X(Vector3(px + 1.2, y + V.PORTE * 0.5, 52.9)), Vector3(2.4, V.PORTE, 0.4), "glace253b", 2.0)
	V.kit.box(V.X(Vector3(px + 1.2, y + V.PORTE + 0.2, 52.0)), Vector3(2.4, 0.4, 2.2), "roche253", 2.0, 8)
	V._sol(px - 0.8, px + 2.4, 51.3, 52.7, y)
	V.kit.stair(V.W(Vector3(px + 1.0, y, 52.0)), V.W(Vector3(px + 2.6, y + 1.4, 52.0)), 1.4, "glace253")
	V.kit.box(V.X(Vector3(px + 2.5, y + 1.9, 52.0)), Vector3(0.1, 2.2, 1.4), "noir253", 1.0, 2)
	V.kit.col_box(V.X(Vector3(px + 1.5, y + 1.5, 52.0)), Vector3(0.3, 3.0, 1.4))
	V.gate("passage", "trone", Vector3(x + 8.4, y, 52.0), C + 0.06, V.PORTE, 0.32, PI * 0.5, "porte253", "flocon253")
