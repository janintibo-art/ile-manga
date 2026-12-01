extends Node
## V192 : la portée des petites choses. La mesure de fluidité (tests/outils/photos_pc.gd) l'a montré : du
## Boulevard des Néons, en regardant vers le quai, le jeu dessinait tout l'archipel jusqu'au moindre banc,
## au moindre caillou, à plus d'un kilomètre : 16 000 pièces, 21 millions de triangles, 33 images/s sur une
## RTX 4070 (le processeur débordé : 11,5 ms pour préparer l'image, contre 1,2 ms ailleurs).
## La règle : un objet de moins de TAILLE_MAX m (sa boîte, en diagonale) n'est plus dessiné au-delà d'une
## distance qui grandit avec lui : PORTEE_MIN m + PAR_METRE m par mètre de taille, PORTEE_MAX m au plus.
## Une poubelle (1,3 m) : 300 m ; un banc (2,2 m) : 340 m ; une maison (12 m) : 730 m ; une tour de 25 m :
## 1 200 m. À ces distances, l'objet tient en quelques points de l'écran. Les grandes masses (les îles, les
## tours, les falaises, les châteaux, les lots fusionnés de Kit.Batch) restent visibles de partout.
## Ce qui a déjà sa propre portée (l'herbe, les fleurs, les arbres des îles…) n'est pas touché. Un objet peut
## y échapper : set_meta("portee_libre", true) avant de l'ajouter à la scène.
## Posé au début de main._ready : il voit passer tout ce qui est construit, au chargement et ensuite.

const TAILLE_MAX := 30.0
const PORTEE_MIN := 250.0
const PAR_METRE := 40.0
const PORTEE_MAX := 1200.0

var reglees: int = 0              # combien d'objets ont reçu une portée


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(_ajoute)


func _ajoute(n: Node) -> void:
	if n is GeometryInstance3D:
		_regler.call_deferred(n)


## La distance au-delà de laquelle un objet de cette taille n'est plus dessiné (0 : toujours dessiné)
static func portee(taille: float) -> float:
	if taille <= 0.01 or taille >= TAILLE_MAX:
		return 0.0
	return clampf(PORTEE_MIN + PAR_METRE * taille, PORTEE_MIN, PORTEE_MAX)


## (V219 : « n » sans type : un objet créé puis détruit dans la même image — un effet de sort, un essai —
## arrivait ici déjà détruit, et le moteur écrivait une erreur dans le journal avant même d'entrer.)
func _regler(n: Variant) -> void:
	if n == null or not is_instance_valid(n) or not (n is GeometryInstance3D) or not (n as Node).is_inside_tree():
		return
	var g := n as GeometryInstance3D
	if g.visibility_range_end > 0.0 or g.visibility_range_begin > 0.0 or g.has_meta("portee_libre"):
		return
	if g is MultiMeshInstance3D:
		_regler_nappe(g as MultiMeshInstance3D)
		return
	var ab: AABB = g.get_aabb()
	if ab.size == Vector3.ZERO:
		return
	var s: Vector3 = g.global_transform.basis.get_scale()
	var p: float = portee((ab.size * s.abs()).length())
	if p <= 0.0:
		return
	g.visibility_range_end = p
	reglees += 1


## V228 : les objets posés par nappes (les enrochements des jetées, les ruines, les guirlandes, les jardins
## des tours… : un seul nœud pour des centaines de pièces). La nappe entière fait plus de TAILLE_MAX m : elle
## n'avait donc aucune portée, et ses milliers de petites pièces étaient dessinées de partout. La règle est
## la même que pour un objet seul, appliquée à UNE pièce de la nappe : la nappe n'est plus dessinée quand
## on est plus loin de son centre que son rayon + la portée d'une de ses pièces. Une nappe de grandes pièces
## (des tours) reste visible de partout.
var nappes_v228: int = 0


func _regler_nappe(g: MultiMeshInstance3D) -> void:
	var mm: MultiMesh = g.multimesh
	if mm == null or mm.mesh == null:
		return
	var nb: int = mm.instance_count
	if nb <= 0:
		# (pas encore remplie : on y revient une fois, un peu plus tard)
		if not g.has_meta("portee_revue_v228"):
			g.set_meta("portee_revue_v228", true)
			get_tree().create_timer(3.0).timeout.connect(_regler.bind(g))
		return
	var boite: AABB = mm.mesh.get_aabb()
	# (V229 : toute la nappe lue en UNE fois — lire les pièces une à une fait attendre le second cœur à
	# chaque appel : des milliers d'attentes au chargement)
	var tampon: PackedFloat32Array = mm.buffer
	var pas_f: int = 12 + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)
	if mm.transform_format != MultiMesh.TRANSFORM_3D or tampon.size() < nb * pas_f:
		return
	var pas: int = maxi(1, nb / 1500)
	var etendue := AABB()
	var premier: bool = true
	var echelle: float = 0.0
	var i: int = 0
	while i < nb:
		var o: int = i * pas_f
		var origine := Vector3(tampon[o + 3], tampon[o + 7], tampon[o + 11])
		echelle = maxf(echelle, maxf(Vector3(tampon[o], tampon[o + 4], tampon[o + 8]).length(), maxf(Vector3(tampon[o + 1], tampon[o + 5], tampon[o + 9]).length(), Vector3(tampon[o + 2], tampon[o + 6], tampon[o + 10]).length())))
		if premier:
			etendue = AABB(origine, Vector3.ZERO)
			premier = false
		else:
			etendue = etendue.expand(origine)
		i += pas
	# (sans carte graphique — les essais — le moteur ne rend pas la place des pièces : on ne règle rien)
	if nb > 1 and etendue.size == Vector3.ZERO:
		return
	var s: Vector3 = g.global_transform.basis.get_scale().abs()
	var piece: float = boite.size.length() * echelle * s[s.max_axis_index()]
	var large: float = (etendue.size * s).length() + piece
	var p: float = 0.0
	if large < TAILLE_MAX:
		p = portee(large)
	else:
		var pp: float = portee(piece)
		if pp > 0.0:
			p = large * 0.55 + pp
	if p <= 0.0:
		return
	g.visibility_range_end = p
	reglees += 1
	nappes_v228 += 1

