extends Node3D
## V259 : un œil des Anciens, caché dans une ville d'en bas (Mycélia, Pogo-les-Glaces, Grouillebourg, Vertige).
## Une dalle ronde de pierre grise (la même que la trappe du palais de Haute-Gelée), posée à plat près du
## cœur de la ville, un œil fermé gravé dessus, tourné vers l'île qui flotte. On le touche : la paupière de
## pierre glisse, l'iris s'allume, un rayon de lumière file jusqu'à l'île, puis s'efface ; l'œil reste
## ouvert, il luit doucement. Quand les quatre sont ouverts, le cercle de lumière du cratère sort de terre
## (blobs.gd). Une fois le secret des Anciens connu, l'œil est un chemin : on y monte à Haute-Gelée.

const Blob = preload("res://scripts/pnj/pnj_blob_v257.gd")
const LUEUR := Color(0.35, 0.95, 1.0)

var ville: String = ""
var ouvert: bool = false
var cible_ile := Vector3.ZERO        # le milieu de l'île (là où file le rayon)
var _oeil: Node3D
var _paupiere: MeshInstance3D
var _iris_m: StandardMaterial3D
var _rayon: MeshInstance3D
var _rayon_m: StandardMaterial3D
var _lampe: OmniLight3D
var _ouv: float = 0.0
var _rayon_t: float = -1.0
var _t: float = 0.0


## Là où poser l'œil dans une ville : à « r » mètres de son cœur, dans la direction la plus proche de
## « vers_deg » (degrés, 0 : l'est, 90 : le sud) qui reste loin des places des habitants (on ne veut pas qu'un
## habitant soit plus près de nous que l'œil quand on le touche) et hors des « interdits » (des angles, ±13°).
static func placer(centre: Vector3, spots: Dictionary, r: float, vers_deg: float, interdits: Array = []) -> Vector3:
	var best := Vector3.INF
	var best_note: float = -INF
	for k in range(72):
		var deg: float = vers_deg + floorf(k * 0.5) * 2.5 * (1.0 if k % 2 == 0 else -1.0)
		var bon: bool = true
		for a in interdits:
			if absf(wrapf(deg - float(a), -180.0, 180.0)) < 13.0:
				bon = false
		if not bon:
			continue
		var p := Vector3(centre.x + cos(deg_to_rad(deg)) * r, centre.y, centre.z + sin(deg_to_rad(deg)) * r)
		var loin: float = INF
		for s in spots:
			var q: Vector3 = (spots[s] as Dictionary).get("pos", Vector3.INF)
			loin = minf(loin, Vector2(q.x - p.x, q.z - p.z).length())
		# (au moins 3,4 m de toute place ; à égalité, le plus près de la direction voulue)
		var note: float = minf(loin, 3.4) * 100.0 - absf(wrapf(deg - vers_deg, -180.0, 180.0))
		if note > best_note:
			best_note = note
			best = p
	return best


func _mi(parent: Node3D, mesh: Mesh, m: Material, p: Vector3, s: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = p
	mi.scale = s
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


## « teinte » : la pierre de la ville (mousse, givre, sable, basalte) ; « vers » : la direction de l'île.
func construire(nom_ville: String, teinte: Color, vers: Vector3, ile: Vector3) -> void:
	ville = nom_ville
	name = "Oeil_anciens_" + ville
	cible_ile = ile
	var pierre := Blob.mat257(Color(0.56, 0.56, 0.62).lerp(teinte, 0.35), 0.9)
	var sombre := Blob.mat257(Color(0.3, 0.3, 0.36).lerp(teinte, 0.25), 0.95)
	var dalle := CylinderMesh.new()
	dalle.top_radius = 0.62
	dalle.bottom_radius = 0.66
	dalle.height = 0.14
	dalle.radial_segments = 28
	_mi(self, dalle, pierre, Vector3(0, 0.02, 0))
	var bord := TorusMesh.new()
	bord.inner_radius = 0.55
	bord.outer_radius = 0.62
	bord.rings = 28
	bord.ring_segments = 6
	_mi(self, bord, sombre, Vector3(0, 0.09, 0), Vector3(1, 0.4, 1))
	# l'œil gravé (son « haut » regarde l'île)
	_oeil = Node3D.new()
	add_child(_oeil)
	_oeil.position.y = 0.09
	var h := Vector3(vers.x, 0, vers.z)
	_oeil.rotation.y = atan2(h.x, h.z) if h.length() > 0.01 else 0.0
	var bo := Blob.boule()
	_mi(_oeil, bo, sombre, Vector3(0, 0.0, 0), Vector3(0.84, 0.03, 0.4))
	_iris_m = StandardMaterial3D.new()
	_iris_m.albedo_color = LUEUR
	_iris_m.emission_enabled = true
	_iris_m.emission = LUEUR
	_iris_m.emission_energy_multiplier = 0.0
	_mi(_oeil, bo, _iris_m, Vector3(0, 0.006, 0), Vector3(0.3, 0.03, 0.3))
	_mi(_oeil, bo, Blob.mat257(Color(0.04, 0.03, 0.08), 0.3), Vector3(0, 0.012, 0), Vector3(0.1, 0.03, 0.16))
	# la paupière de pierre (elle glisse vers le haut de l'œil quand il s'ouvre)
	_paupiere = _mi(_oeil, bo, pierre, Vector3(0, 0.016, 0), Vector3(0.8, 0.035, 0.37))
	# le rayon qui file vers l'île (une fois, quand l'œil s'ouvre)
	_rayon_m = StandardMaterial3D.new()
	_rayon_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_rayon_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_rayon_m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_rayon_m.albedo_color = Color(0.4, 0.9, 1.0, 0.0)
	_rayon_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_rayon = MeshInstance3D.new()
	_rayon.material_override = _rayon_m
	_rayon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rayon.visible = false
	add_child(_rayon)
	_lampe = OmniLight3D.new()
	_lampe.light_color = LUEUR
	_lampe.omni_range = 5.0
	_lampe.light_energy = 0.0
	_lampe.shadow_enabled = false
	_lampe.visible = false
	_lampe.distance_fade_enabled = true
	_lampe.distance_fade_begin = 40.0
	_lampe.distance_fade_length = 10.0
	_lampe.position = Vector3(0, 0.6, 0)
	add_child(_lampe)


## L'œil s'ouvre (« tout_de_suite » : au chargement, sans rayon).
func ouvrir(tout_de_suite: bool = false) -> void:
	ouvert = true
	if tout_de_suite:
		_ouv = 1.0
		_poser()
		return
	_rayon_t = 0.0
	var depuis: Vector3 = global_position + Vector3(0, 0.1, 0) if is_inside_tree() else position
	var d: Vector3 = cible_ile - depuis
	var cy := CylinderMesh.new()
	cy.top_radius = 0.35
	cy.bottom_radius = 0.18
	cy.height = d.length()
	cy.radial_segments = 10
	cy.rings = 1
	_rayon.mesh = cy
	# (un cylindre est debout : on le couche le long de « d », son milieu à mi-chemin)
	var y: Vector3 = d.normalized()
	var x: Vector3 = y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	var z: Vector3 = x.cross(y).normalized()
	_rayon.basis = Basis(x, y, z)
	_rayon.position = Vector3(0, 0.1, 0) + d * 0.5
	_rayon.visible = true


## Refermé (une nouvelle partie).
func fermer() -> void:
	ouvert = false
	_ouv = 0.0
	_rayon_t = -1.0
	_rayon.visible = false
	_poser()


func _poser() -> void:
	var u: float = _ouv * _ouv * (3.0 - 2.0 * _ouv)
	_paupiere.scale = Vector3(0.8, 0.035, lerpf(0.37, 0.05, u))
	_paupiere.position.z = lerpf(0.0, 0.17, u)
	_iris_m.emission_energy_multiplier = 2.2 * u
	_lampe.visible = u > 0.01
	_lampe.light_energy = 0.9 * u


func tick(delta: float) -> void:
	_t += delta
	if ouvert and _ouv < 1.0:
		_ouv = minf(1.0, _ouv + delta * 0.8)
		_poser()
	if _rayon_t >= 0.0:
		_rayon_t += delta
		# (il jaillit, brille, puis s'efface en huit secondes)
		var a: float = clampf(_rayon_t / 0.6, 0.0, 1.0) * clampf((8.0 - _rayon_t) / 3.0, 0.0, 1.0)
		_rayon_m.albedo_color.a = 0.55 * a
		if _rayon_t > 8.0:
			_rayon_t = -1.0
			_rayon.visible = false
	elif ouvert:
		# (ouvert, il respire doucement)
		_iris_m.emission_energy_multiplier = 1.8 + sin(_t * 1.3) * 0.4
