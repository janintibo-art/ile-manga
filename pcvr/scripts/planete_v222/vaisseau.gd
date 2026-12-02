extends Node3D
## V222 : le Vaisseau des Lumens — la grande soucoupe qui relie notre monde à Ysmara. Une coque de nacre
## (13 m de large), un dôme de verre où l'on se tient debout (ou assis dans le casque), sur un plancher de
## verre : on voit le monde défiler sous ses pieds. Une couronne de feux, un anneau de lumière dessous. Pas
## de collision : le voyage porte le joueur.

const RAYON := 6.5
const SOL := 1.0                    # le plancher sous le dôme (par rapport au bas de la soucoupe)

var feux: Array = []
var lentille: MeshInstance3D
var lumiere: OmniLight3D
var _t: float = 0.0
var puissance: float = 0.2          # 0 éteint, 1 plein vol : les feux, la lentille
var rampe: Node3D                   # V225 : la passerelle (sortie quand le vaisseau est posé)
var hologramme: Node3D              # V225 : Ysmara en lumière, au-dessus du pupitre
var tuyeres: Array = []             # V225 : les matières des tuyères (elles s'embrasent en vol)
var ecrans: Array = []
const Outils = preload("res://scripts/planete_v222/rover.gd")       # (ses boîtes et ses tubes)


func _init() -> void:
	name = "Vaisseau_des_Lumens"


func _ready() -> void:
	_construire()


static func _nacre() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.6, 0.62, 0.72)
	m.metallic = 0.75
	m.roughness = 0.22
	m.rim_enabled = true
	m.rim = 0.25
	m.rim_tint = 0.7
	m.clearcoat_enabled = true
	m.clearcoat = 0.35
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	# V226 : la coque reçoit sa matière (des plaques rivetées, leur relief, leurs petits voyants) : elle
	# attendait dans le jeu depuis Astralys. Posée par les trois axes : pas besoin de dépliage.
	var t: String = "res://assets/textures/astralys/coque_soucoupe"
	if ResourceLoader.exists(t + ".png"):
		m.albedo_texture = load(t + ".png")
		m.albedo_color = Color(0.56, 0.59, 0.7)   # V235 : une coque gris perle, plus un blanc qui éblouit
		m.uv1_triplanar = true
		m.uv1_scale = Vector3(0.3, 0.3, 0.3)
		if ResourceLoader.exists(t + "_n.png"):
			m.normal_enabled = true
			m.normal_texture = load(t + "_n.png")
			m.normal_scale = 0.8
		if ResourceLoader.exists(t + "_e.png"):
			m.emission_enabled = true
			m.emission_texture = load(t + "_e.png")
			m.emission = Color(1, 1, 1)
			m.emission_energy_multiplier = 1.0
	return m


static func _lumineux(c: Color, force: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = force
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


## Un tour (lathe) : le profil [rayon, hauteur] tourne autour de l'axe vertical.
static func tour(profil: Array, n: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(n):
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		for k in range(profil.size() - 1):
			var p0: Vector2 = profil[k]
			var p1: Vector2 = profil[k + 1]
			var q := [Vector3(cos(a0) * p0.x, p0.y, sin(a0) * p0.x), Vector3(cos(a1) * p0.x, p0.y, sin(a1) * p0.x),
				Vector3(cos(a0) * p1.x, p1.y, sin(a0) * p1.x), Vector3(cos(a1) * p1.x, p1.y, sin(a1) * p1.x)]
			for idx in [0, 2, 1, 1, 2, 3]:
				st.set_uv(Vector2(float(i) / n, float(k) / profil.size()))
				st.add_vertex(q[idx])
	st.generate_normals()
	return st.commit()


func _construire() -> void:
	var nacre: StandardMaterial3D = _nacre()
	# la coque : dessous bombé, un rebord fin, le dessus qui monte vers le dôme
	var coque := MeshInstance3D.new()
	coque.name = "Coque"
	# (le milieu est évidé : sous le plancher de verre, le vide et le monde)
	coque.mesh = tour([Vector2(2.1, 1.6), Vector2(2.1, 0.05), Vector2(3.6, 0.25), Vector2(5.6, 0.62), Vector2(6.5, 0.95),
		Vector2(6.35, 1.08), Vector2(5.2, 1.35), Vector2(3.6, 1.62), Vector2(2.75, 1.7), Vector2(2.7, 1.72), Vector2(2.1, 1.72)], 48)
	coque.material_override = nacre
	add_child(coque)
	# le plancher sous le dôme (un disque clair, des cercles de lumière)
	var plancher := MeshInstance3D.new()
	plancher.name = "Plancher"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 2.65
	cyl.bottom_radius = 2.65
	cyl.height = 0.06
	cyl.radial_segments = 40
	plancher.mesh = cyl
	var mp := StandardMaterial3D.new()
	mp.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mp.albedo_color = Color(0.75, 0.9, 1.0, 0.14)
	mp.roughness = 0.08
	mp.metallic = 0.1
	mp.cull_mode = BaseMaterial3D.CULL_DISABLED
	plancher.material_override = mp
	plancher.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plancher.position = Vector3(0, SOL + 0.72, 0)
	add_child(plancher)
	for r in [1.1, 2.2]:
		var anneau := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = r - 0.035
		tm.outer_radius = r + 0.035
		tm.rings = 48
		anneau.mesh = tm
		anneau.material_override = _lumineux(Color(0.35, 1.0, 0.95), 3.0)
		anneau.position = Vector3(0, SOL + 0.76, 0)
		anneau.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(anneau)
	# le pupitre (une colonne, un plateau de lumière) devant le pilote
	var pied := MeshInstance3D.new()
	var pc := CylinderMesh.new()
	pc.top_radius = 0.12
	pc.bottom_radius = 0.22
	pc.height = 1.0
	pied.mesh = pc
	pied.material_override = nacre
	pied.position = Vector3(0, SOL + 1.25, -1.6)
	add_child(pied)
	var plateau := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.1, 0.04, 0.5)
	plateau.mesh = bm
	plateau.material_override = _lumineux(Color(0.55, 0.85, 1.0), 2.0)
	plateau.position = Vector3(0, SOL + 1.78, -1.55)
	plateau.rotation.x = 0.45
	add_child(plateau)
	# le dôme de verre
	var dome := MeshInstance3D.new()
	dome.name = "Dome"
	var profil: Array = []
	for k in range(13):
		var a: float = PI * 0.5 * k / 12.0
		profil.append(Vector2(cos(a) * 2.72, 1.72 + sin(a) * 2.45))
	dome.mesh = tour(profil, 40)
	var verre := StandardMaterial3D.new()
	verre.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	verre.albedo_color = Color(0.7, 0.85, 1.0, 0.12)
	verre.roughness = 0.05
	verre.metallic = 0.2
	verre.rim_enabled = true
	verre.rim = 0.4
	verre.cull_mode = BaseMaterial3D.CULL_DISABLED
	dome.material_override = verre
	dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dome)
	# la couronne de feux, sur le rebord
	for i in range(24):
		var a2: float = TAU * i / 24.0
		var f := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.13
		sm.height = 0.26
		sm.radial_segments = 8
		sm.rings = 4
		f.mesh = sm
		f.material_override = _lumineux(Color(0.4, 1.0, 0.95) if i % 2 == 0 else Color(1.0, 0.55, 0.9), 3.0)
		f.position = Vector3(cos(a2) * 6.42, 1.0, sin(a2) * 6.42)
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(f)
		feux.append(f)
	# la lentille, dessous
	lentille = MeshInstance3D.new()
	var lm := TorusMesh.new()
	lm.inner_radius = 1.95
	lm.outer_radius = 2.25
	lm.rings = 48
	lentille.mesh = lm
	lentille.material_override = _lumineux(Color(0.4, 0.95, 1.0), 2.0)
	lentille.position = Vector3(0, -0.02, 0)
	lentille.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(lentille)
	# trois pieds
	for k in range(3):
		var a3: float = TAU * k / 3.0 + 0.5
		var p := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.1
		pm.bottom_radius = 0.28
		pm.height = 0.7
		p.mesh = pm
		p.material_override = nacre
		p.position = Vector3(cos(a3) * 3.6, -0.3, sin(a3) * 3.6)
		add_child(p)
	lumiere = OmniLight3D.new()
	lumiere.light_color = Color(0.6, 0.9, 1.0)
	lumiere.omni_range = 6.0
	lumiere.light_energy = 0.6
	lumiere.shadow_enabled = false
	lumiere.position = Vector3(0, SOL + 3.2, 0)
	add_child(lumiere)
	_details()


func _st() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _piece(nom: String, st: SurfaceTool, mat: Material, parent: Node3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nom
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(parent if parent != null else self).add_child(mi)
	return mi


## V225 : « le décor de la soucoupe n'est pas trop travaillé ». La coque reçoit ses nervures, ses joints,
## ses hublots, ses tuyères, de vrais pieds et une passerelle ; le dôme, ses arceaux ; le poste, une
## banquette, un fauteuil de pilote, un pupitre en arc couvert d'écrans, et Ysmara en hologramme.
## Chaque matière fait un seul dessin (huit de plus en tout).
func _details() -> void:
	# (la nacre du dedans : moins miroir que la coque, pour qu'on lise les formes sous le dôme)
	var nacre := StandardMaterial3D.new()
	nacre.albedo_color = Color(0.62, 0.64, 0.73)
	nacre.metallic = 0.3
	nacre.roughness = 0.42
	var sombre := StandardMaterial3D.new()
	sombre.albedo_color = Color(0.1, 0.11, 0.16)
	sombre.metallic = 0.6
	sombre.roughness = 0.4
	var coussin := StandardMaterial3D.new()
	coussin.albedo_color = Color(0.36, 0.16, 0.5)
	coussin.roughness = 0.85
	var fy: float = SOL + 0.76          # le plancher

	# --- la nacre : nervures de la coque, arceaux du dôme, banquette, fauteuil, pupitre, pieds, passerelle
	var st := _st()
	for i in range(12):
		var b := Basis(Vector3.UP, TAU * i / 12.0)
		# une nervure du rebord au dôme, dessus ; une autre dessous
		Outils.tube(st, b * Vector3(6.3, 1.1, 0), b * Vector3(5.2, 1.38, 0), 0.07, 0.06, 6)
		Outils.tube(st, b * Vector3(5.2, 1.38, 0), b * Vector3(3.6, 1.65, 0), 0.06, 0.06, 6)
		Outils.tube(st, b * Vector3(3.6, 1.65, 0), b * Vector3(2.8, 1.74, 0), 0.06, 0.05, 6)
		Outils.tube(st, b * Vector3(6.3, 0.9, 0), b * Vector3(5.6, 0.6, 0), 0.06, 0.06, 6)
		Outils.tube(st, b * Vector3(5.6, 0.6, 0), b * Vector3(3.6, 0.23, 0), 0.06, 0.06, 6)
	for i2 in range(6):
		# les arceaux du dôme (six méridiens)
		var b2 := Basis(Vector3.UP, TAU * i2 / 6.0 + 0.26)
		var avant := Vector3.ZERO
		for k in range(9):
			var a: float = PI * 0.5 * k / 8.0
			var pt: Vector3 = b2 * Vector3(cos(a) * 2.74, 1.72 + sin(a) * 2.47, 0)
			if k > 0:
				Outils.tube(st, avant, pt, 0.035, 0.035, 5)
			avant = pt
	# la couronne du dôme et son antenne
	Outils.tube(st, Vector3(0, 4.13, 0), Vector3(0, 4.25, 0), 0.34, 0.2, 12)
	Outils.tube(st, Vector3(0, 4.25, 0), Vector3(0, 5.0, 0), 0.03, 0.012, 5)
	# la banquette, en arc derrière le passager (cinq tronçons), et son dossier
	for k2 in range(5):
		var a2: float = PI * 0.5 + (k2 - 2) * 0.42
		var b3 := Basis(Vector3.UP, -a2 + PI * 0.5)
		var c: Vector3 = Vector3(cos(a2) * 2.2, fy + 0.2, sin(a2) * 2.2)
		Outils.boite(st, c, Vector3(0.94, 0.4, 0.5), b3)
		Outils.boite(st, Vector3(cos(a2) * 2.47, fy + 0.62, sin(a2) * 2.47), Vector3(0.94, 0.5, 0.08), b3 * Basis(Vector3.RIGHT, 0.2))
	# le fauteuil du pilote (un pied, une coque)
	Outils.tube(st, Vector3(0, fy, -0.75), Vector3(0, fy + 0.4, -0.75), 0.16, 0.08, 8)
	Outils.boite(st, Vector3(0, fy + 0.43, -0.75), Vector3(0.6, 0.08, 0.56))
	Outils.boite(st, Vector3(0, fy + 0.85, -0.45), Vector3(0.58, 0.85, 0.08), Basis(Vector3.RIGHT, -0.18))
	for cx in [-0.33, 0.33]:
		Outils.boite(st, Vector3(cx, fy + 0.6, -0.78), Vector3(0.07, 0.07, 0.5))
	# le pupitre en arc (sept pans), devant le pilote
	for k3 in range(7):
		var a3: float = -PI * 0.5 + (k3 - 3) * 0.27
		var b4 := Basis(Vector3.UP, -a3 - PI * 0.5)
		Outils.boite(st, Vector3(cos(a3) * 2.05, fy + 0.45, sin(a3) * 2.05), Vector3(0.56, 0.9, 0.3), b4)
	# les trois pieds : une jambe, une contrefiche, un patin
	for k4 in range(3):
		var b5 := Basis(Vector3.UP, -(TAU * k4 / 3.0 + 0.5))
		Outils.tube(st, b5 * Vector3(3.2, 0.25, 0), b5 * Vector3(4.3, -0.6, 0), 0.09, 0.07, 8)
		Outils.tube(st, b5 * Vector3(4.6, 0.42, 0), b5 * Vector3(4.3, -0.55, 0), 0.05, 0.05, 6)
		Outils.tube(st, b5 * Vector3(4.3, -0.6, 0), b5 * Vector3(4.3, -0.66, 0), 0.42, 0.46, 12)
	_piece("Details_nacre", st, nacre)

	# --- le sombre : les joints de la coque, les faces des pans du pupitre, le socle de l'hologramme
	st = _st()
	for r in [[4.4, 1.5], [5.9, 1.2], [4.6, 0.42]]:
		for i3 in range(36):
			var a4: float = TAU * i3 / 36.0
			var a5: float = TAU * (i3 + 1) / 36.0
			Outils.tube(st, Vector3(cos(a4) * float(r[0]), float(r[1]), sin(a4) * float(r[0])), Vector3(cos(a5) * float(r[0]), float(r[1]), sin(a5) * float(r[0])), 0.025, 0.025, 4)
	Outils.tube(st, Vector3(0, fy, -1.6), Vector3(0, fy + 0.06, -1.6), 0.5, 0.45, 14)
	for i4 in range(6):
		# les tuyères, sous la coque
		var b6 := Basis(Vector3.UP, TAU * i4 / 6.0)
		Outils.tube(st, b6 * Vector3(4.7, 0.42, 0), b6 * Vector3(4.75, 0.12, 0), 0.26, 0.4, 10)
	_piece("Details_sombres", st, sombre)

	# --- les coussins de la banquette et du fauteuil
	st = _st()
	for k5 in range(5):
		var a6: float = PI * 0.5 + (k5 - 2) * 0.42
		var b7 := Basis(Vector3.UP, -a6 + PI * 0.5)
		Outils.boite(st, Vector3(cos(a6) * 2.2, fy + 0.44, sin(a6) * 2.2), Vector3(0.86, 0.1, 0.44), b7)
		Outils.boite(st, Vector3(cos(a6) * 2.41, fy + 0.66, sin(a6) * 2.41), Vector3(0.86, 0.36, 0.06), b7 * Basis(Vector3.RIGHT, 0.2))
	Outils.boite(st, Vector3(0, fy + 0.5, -0.75), Vector3(0.52, 0.07, 0.48))
	Outils.boite(st, Vector3(0, fy + 0.9, -0.5), Vector3(0.48, 0.7, 0.05), Basis(Vector3.RIGHT, -0.18))
	_piece("Coussins", st, coussin)

	# --- les écrans du pupitre (trois teintes : chacune clignote à son rythme), les hublots, les rais du sol
	var teintes := [Color(0.3, 1.0, 0.9), Color(1.0, 0.55, 0.9), Color(1.0, 0.8, 0.35)]
	for t in range(3):
		st = _st()
		for k6 in range(7):
			if k6 % 3 != t:
				continue
			var a7: float = -PI * 0.5 + (k6 - 3) * 0.27
			var b8 := Basis(Vector3.UP, -a7 - PI * 0.5)
			# l'écran incliné sur le dessus du pan, et une rangée de touches
			Outils.boite(st, Vector3(cos(a7) * 2.0, fy + 0.93, sin(a7) * 2.0), Vector3(0.46, 0.02, 0.24), b8 * Basis(Vector3.RIGHT, 0.5))
			for q in range(4):
				Outils.boite(st, Vector3(cos(a7) * 1.89, fy + 0.72, sin(a7) * 1.89) + b8 * Vector3((q - 1.5) * 0.11, 0, 0), Vector3(0.07, 0.05, 0.02), b8)
		if t == 0:
			for i5 in range(24):
				# les hublots, sur le haut de la coque
				var b9 := Basis(Vector3.UP, TAU * (i5 + 0.5) / 24.0)
				Outils.tube(st, b9 * Vector3(4.95, 1.42, 0), b9 * Vector3(4.93, 1.47, 0), 0.16, 0.14, 8)
			for i6 in range(8):
				# huit rais de lumière dans le plancher
				var b10 := Basis(Vector3.UP, TAU * i6 / 8.0 + 0.39)
				Outils.boite(st, b10 * Vector3(1.65, fy + 0.005, 0), Vector3(1.0, 0.012, 0.035), b10)
		var m: StandardMaterial3D = _lumineux(teintes[t], 1.8)
		_piece("Ecrans_%d" % t, st, m)
		ecrans.append(m)

	# --- le feu des tuyères
	st = _st()
	for i7 in range(6):
		var b11 := Basis(Vector3.UP, TAU * i7 / 6.0)
		Outils.tube(st, b11 * Vector3(4.75, 0.13, 0), b11 * Vector3(4.75, 0.1, 0), 0.34, 0.3, 10)
	var feu: StandardMaterial3D = _lumineux(Color(0.45, 0.85, 1.0), 1.0)
	_piece("Tuyeres", st, feu)
	tuyeres.append(feu)

	# --- Ysmara en hologramme au-dessus du pupitre : un disque (la planète est plate), ses anneaux, sa lune
	hologramme = Node3D.new()
	hologramme.name = "Hologramme"
	hologramme.position = Vector3(0, fy + 1.55, -1.6)
	add_child(hologramme)
	st = _st()
	Outils.tube(st, Vector3(0, -0.012, 0), Vector3(0, 0.012, 0), 0.3, 0.3, 20)
	Outils.tube(st, Vector3(0, -0.012, 0), Vector3(0, -0.2, 0), 0.26, 0.02, 12)
	for rr in [0.4, 0.46]:
		for i8 in range(24):
			var c0: float = TAU * i8 / 24.0
			var c1: float = TAU * (i8 + 1) / 24.0
			Outils.tube(st, Vector3(cos(c0) * rr, 0, sin(c0) * rr), Vector3(cos(c1) * rr, 0, sin(c1) * rr), 0.006, 0.006, 3)
	Outils.tube(st, Vector3(0.52, 0.11, 0), Vector3(0.52, 0.17, 0), 0.03, 0.03, 8)
	var holo := StandardMaterial3D.new()
	holo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	holo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	holo.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	holo.albedo_color = Color(0.45, 0.75, 1.0, 0.55)
	holo.cull_mode = BaseMaterial3D.CULL_DISABLED
	_piece("Ysmara_en_lumiere", st, holo, hologramme)
	hologramme.rotation.z = 0.3

	# --- la passerelle : du rebord au sol, du côté où l'on descend (elle rentre pendant le vol)
	rampe = Node3D.new()
	rampe.name = "Passerelle"
	add_child(rampe)
	st = _st()
	var haut := Vector3(0, 1.05, 6.1)
	var bas := Vector3(0, -0.6, 9.6)
	var pente: float = atan2(haut.y - bas.y, bas.z - haut.z)
	Outils.boite(st, (haut + bas) * 0.5, Vector3(1.7, 0.08, haut.distance_to(bas)), Basis(Vector3.RIGHT, pente))
	for cx2 in [-0.85, 0.85]:
		Outils.tube(st, haut + Vector3(cx2, 0.06, 0), bas + Vector3(cx2, 0.06, 0), 0.05, 0.05, 6)
	_piece("Passerelle_nacre", st, nacre, rampe)
	st = _st()
	for k7 in range(7):
		var f: float = (k7 + 0.5) / 7.0
		Outils.boite(st, haut.lerp(bas, f) + Vector3(0, 0.05, 0), Vector3(1.5, 0.02, 0.06), Basis(Vector3.RIGHT, pente))
	_piece("Passerelle_lumieres", st, _lumineux(Color(0.35, 1.0, 0.95), 2.0), rampe)


## Les feux tournent et respirent ; « puissance » (0 à 1) les rend plus vifs.
func animer(delta: float) -> void:
	_t += delta
	for i in range(feux.size()):
		var f: MeshInstance3D = feux[i]
		var v: float = 0.5 + 0.5 * sin(_t * (2.0 + puissance * 6.0) - i * 0.52)
		(f.material_override as StandardMaterial3D).emission_energy_multiplier = 0.6 + v * (1.5 + puissance * 4.0)
	(lentille.material_override as StandardMaterial3D).emission_energy_multiplier = 0.8 + puissance * 5.0 + sin(_t * 9.0) * 0.3 * puissance
	# V225 : les tuyères s'embrasent en vol, les écrans vivent, l'hologramme tourne, la passerelle rentre
	for m in tuyeres:
		(m as StandardMaterial3D).emission_energy_multiplier = 0.5 + puissance * 7.0 + sin(_t * 23.0) * 0.6 * puissance
	for i2 in range(ecrans.size()):
		(ecrans[i2] as StandardMaterial3D).emission_energy_multiplier = 1.5 + 0.6 * sin(_t * (1.1 + i2 * 0.7) + i2 * 2.0)
	if hologramme != null:
		hologramme.rotation.y = _t * 0.5
	if rampe != null:
		rampe.visible = puissance < 0.24


## Là où se tient le passager (monde) : debout au milieu du plancher, un peu en arrière du pupitre.
func place_passager() -> Vector3:
	return global_transform * Vector3(0, SOL + 0.76, 0.4)
