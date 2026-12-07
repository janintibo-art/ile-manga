extends Node3D
## Extension « Le Château d'Ombrelac » (v21) : allumer et éteindre les lumières du château.
##  - Toutes les flammes du château (bougies, chandeliers des tables, lanternes, lustres, cheminées, poêles)
##    se regroupent par endroit : la bougie d'une table de chevet, le chandelier à trois branches, le
##    lustre, le feu de la cheminée… Devant (E, la gâchette) : « souffler la bougie », « éteindre le
##    lustre » (on claque des doigts : il est trop haut), « éteindre le feu » ; puis « rallumer ».
##  - La flamme meurt en s'affaissant, un filet de fumée monte ; la lumière qui va avec baisse d'autant
##    (une lumière qui sert plusieurs chandeliers baisse d'un chandelier à la fois) : la pièce s'assombrit
##    vraiment, surtout la nuit.
##  - Au crépuscule, Gaspard Herse, le portier, fait sa ronde : tout ce qui était éteint se rallume.
##  - Ce qui est éteint est enregistré avec la partie (ombrelac.state["lumieres"]).
##  - (v22) Un bougeoir allumé dans la main : on allume à sa flamme (« allumer la bougie au bougeoir »). Les
##    flammes « froides » (la Chambre de la Herse, herse_ombrelac.gd : son constructeur a flamme_froide()) n'ont
##    pas brûlé depuis cent vingt ans : éteintes au départ, un claquement de doigts n'y suffit pas, il faut le
##    bougeoir ; la ronde du portier ne les connaît pas. Allumées : ombrelac.state["lumieres_froides"].
## Comment : chaque flamme porte son numéro (interieurs_ombrelac.gd, _flamme : UV2.y) ; une petite image
## (une case par numéro) dit au shader des flammes (ombrelac_flamme) lesquelles brûlent.

const Kit = preload("res://scripts/ext_chateau/archi_ombrelac.gd")
const LUMIERE := Color(1.0, 0.7, 0.42)     # la couleur des lumières des bougies (interieurs_ombrelac.gd)
const GROUPE: float = 0.7                   # m : deux flammes plus proches sont du même groupe
const HAUT: float = 2.3                     # m au-dessus du sol : un lustre, une lanterne
const VITESSE: float = 2.2                  # (par seconde) une flamme meurt ou prend en un peu moins d'une demi-seconde
const PORTEES := {"bougie": 1.2, "chandelier": 1.25, "lanterne": 1.4, "lustre": 1.7, "feu": 2.3}

var main: Node
var ombrelac: Node
var chateau: Node3D
var objets: Node
var groupes: Array = []        # {n, cle, sorte, flammes: [numéros], centre (monde), sol, niveau, cible, lumieres: [i…], fumees: [monde]}
var lumieres: Array = []       # {l: OmniLight3D, jour, nuit, noeud (le constructeur), feu: bool, groupes: [n…], avant: float}
var _img: Image
var _tex: ImageTexture
var _n_ids: int = 1
var _par_id: Dictionary = {}   # numéro de flamme → groupe
var _bouge: bool = false
var _ronde_jour: int = -1
var _t: float = 0.0
var _rng := RandomNumberGenerator.new()
var pret: bool = false         # les groupes sont faits (à la première image physique : il faut le décor)


# =================================================================== construire

func build(the_main: Node, the_ombrelac: Node, the_chateau: Node3D, the_objets: Node) -> void:
	main = the_main
	ombrelac = the_ombrelac
	chateau = the_chateau
	objets = the_objets
	name = "Ombrelac_lumieres"
	# (après les constructeurs, qui règlent les lumières à chaque image : le feu)
	process_priority = 100
	_rng.seed = 2112


func _physics_process(_delta: float) -> void:
	if not pret and main != null and is_inside_tree() and chateau != null and chateau.is_inside_tree():
		preparer()


## Les groupes de flammes, leurs lumières, l'image du shader, les invites
func preparer() -> void:
	if pret:
		return
	pret = true
	var flamme: Material = Kit.mat("flamme")
	var toutes: Array = []         # [numéro, centre (monde), hauteur, constructeur]
	for b in chateau.get_children():
		if not (b.get("lumieres") is Array):
			continue
		var acc: Dictionary = {}   # numéro → [somme, n, ymin, ymax]
		for mi in b.get_children():
			if not (mi is MeshInstance3D) or (mi as MeshInstance3D).mesh == null:
				continue
			if not (mi as Node3D).transform.is_equal_approx(Transform3D.IDENTITY):
				continue
			var mesh: Mesh = (mi as MeshInstance3D).mesh
			var gt: Transform3D = (mi as Node3D).global_transform
			for s in range(mesh.get_surface_count()):
				if mesh.surface_get_material(s) != flamme:
					continue
				var arr: Array = mesh.surface_get_arrays(s)
				var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				var u2: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV2] if arr[Mesh.ARRAY_TEX_UV2] != null else PackedVector2Array()
				if u2.size() != vs.size():
					continue
				for i in range(vs.size()):
					var id: int = int(u2[i].y + 0.5)
					if id <= 0:
						continue
					var w: Vector3 = gt * vs[i]
					if not acc.has(id):
						acc[id] = [Vector3.ZERO, 0, INF, -INF]
					var e: Array = acc[id]
					e[0] = (e[0] as Vector3) + w
					e[1] = int(e[1]) + 1
					e[2] = minf(float(e[2]), w.y)
					e[3] = maxf(float(e[3]), w.y)
		for id2 in acc:
			var e2: Array = acc[id2]
			toutes.append([int(id2), (e2[0] as Vector3) / float(e2[1]), float(e2[3]) - float(e2[2]), b])
			_n_ids = maxi(_n_ids, int(id2) + 1)
	_regrouper(toutes)
	_lier_lumieres()
	_image()
	_inscrire()
	apres_chargement()


## Les flammes proches (et du même constructeur) font un groupe
func _regrouper(toutes: Array) -> void:
	var pris: Dictionary = {}
	for i in range(toutes.size()):
		if pris.has(i):
			continue
		var membres: Array = [i]
		pris[i] = true
		var k: int = 0
		while k < membres.size():
			var a: Array = toutes[membres[k]]
			for j in range(toutes.size()):
				if pris.has(j) or toutes[j][3] != a[3]:
					continue
				if (toutes[j][1] as Vector3).distance_to(a[1]) < GROUPE:
					pris[j] = true
					membres.append(j)
			k += 1
		var c := Vector3.ZERO
		var hmax: float = 0.0
		var ids: Array = []
		var fumees: Array = []
		for m in membres:
			c += toutes[m][1]
			hmax = maxf(hmax, float(toutes[m][2]))
			ids.append(int(toutes[m][0]))
			fumees.append(toutes[m][1])
		c /= float(membres.size())
		var sol: float = _sol(c)
		var sorte: String = "bougie"
		if hmax > 0.18:
			sorte = "feu"
		elif c.y - sol > HAUT:
			sorte = "lustre" if ids.size() >= 4 else "lanterne"
		elif ids.size() > 1:
			sorte = "chandelier"
		var l: Vector3 = chateau.global_transform.affine_inverse() * c
		var g: Dictionary = {"n": groupes.size(), "cle": "%d,%d,%d" % [roundi(l.x * 10.0), roundi(l.y * 10.0), roundi(l.z * 10.0)],
			"sorte": sorte, "flammes": ids, "centre": c, "sol": sol, "niveau": 1.0, "cible": 1.0, "lumieres": [], "fumees": fumees,
			"noeud": toutes[membres[0]][3]}
		for id in ids:
			_par_id[id] = g
		# (v22) une flamme froide (la Chambre de la Herse) : éteinte, et seul un bougeoir la rallume
		var nd: Node = toutes[membres[0]][3]
		if nd != null and nd.has_method("flamme_froide") and bool(nd.flamme_froide(l)):
			g["froid"] = true
		groupes.append(g)


## Le sol sous un groupe : en descendant, le premier dessus qui n'a pas un autre dessus juste en dessous
## (une table, une table de chevet : on descend jusqu'au plancher)
func _sol(c: Vector3) -> float:
	var hits: Array = []
	var from: Vector3 = c + Vector3(0, 0.05, 0)
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state if is_inside_tree() else null
	if space == null:
		return c.y - 1.0
	for i in range(6):
		var q := PhysicsRayQueryParameters3D.create(from, c - Vector3(0, 9.0, 0), 1)
		var r: Dictionary = space.intersect_ray(q)
		if r.is_empty():
			break
		hits.append((r["position"] as Vector3).y)
		from = (r["position"] as Vector3) - Vector3(0, 0.02, 0)
	if hits.is_empty():
		return c.y - 1.0
	for i in range(hits.size()):
		if i == hits.size() - 1 or float(hits[i]) - float(hits[i + 1]) > 1.5:
			return float(hits[i])
	return float(hits[0])


## Chaque lumière de bougie suit les groupes les plus proches d'elle (dans sa pièce : même constructeur)
func _lier_lumieres() -> void:
	for b in chateau.get_children():
		var ls: Variant = b.get("lumieres")
		if not (ls is Array):
			continue
		var feu: Variant = b.get("feu")
		for e in ls:
			var l: OmniLight3D = e[0]
			if not is_instance_valid(l) or not l.light_color.is_equal_approx(LUMIERE):
				continue
			lumieres.append({"l": l, "jour": float(e[1]), "nuit": float(e[2]), "noeud": b, "feu": feu == l, "groupes": [], "avant": 1.0})
	for g in groupes:
		var best: int = -1
		var bd: float = INF
		for i in range(lumieres.size()):
			var L: Dictionary = lumieres[i]
			if L["noeud"] != g["noeud"]:
				continue
			# (le feu ne suit que le feu ; les bougies, les lumières des bougies)
			if bool(L["feu"]) != (str(g["sorte"]) == "feu"):
				continue
			var lp: Vector3 = (L["l"] as OmniLight3D).global_position
			var c: Vector3 = g["centre"]
			if absf(lp.y - c.y) > 3.5:
				continue
			var d: float = lp.distance_to(c)
			if d < bd and d < (3.0 if bool(L["feu"]) else 6.5):
				bd = d
				best = i
		if best >= 0:
			(lumieres[best]["groupes"] as Array).append(g["n"])
			(g["lumieres"] as Array).append(best)
	lumieres = lumieres.filter(func(L): return not (L["groupes"] as Array).is_empty())
	# (les indices ont changé : on refait le lien)
	for g in groupes:
		g["lumieres"] = []
	for i in range(lumieres.size()):
		for gn in lumieres[i]["groupes"]:
			(groupes[gn]["lumieres"] as Array).append(i)


func _image() -> void:
	var rows: int = maxi(1, int(ceil(float(_n_ids) / 256.0)))
	_img = Image.create(256, rows, false, Image.FORMAT_R8)
	_img.fill(Color(1, 1, 1))
	_tex = ImageTexture.create_from_image(_img)
	var m: Material = Kit.mat("flamme")
	if m is ShaderMaterial:
		(m as ShaderMaterial).set_shader_parameter("etats", _tex)
		(m as ShaderMaterial).set_shader_parameter("etats_n", _n_ids)


func _inscrire() -> void:
	if objets == null or not objets.has_method("ajouter"):
		return
	var me = self
	for g in groupes:
		var c: Vector3 = g["centre"]
		var a := Vector3(c.x, float(g["sol"]), c.z)
		objets.ajouter({"id": "oml_%d" % int(g["n"]), "a": a, "portee": float(PORTEES[str(g["sorte"])]), "prio": -0.15,
			"second": str(g["sorte"]) in ["lustre", "lanterne"],
			"verbe": func(): return me.verbe(g), "call": func(): me.basculer(g),
			# (v22) un bougeoir allumé dans la main : on allume à sa flamme (pas les lustres : trop haut)
			"avec": func(t: Dictionary): return str(t.get("sorte", "")) == "bougeoir" and not me.allume(g) and not (str(g["sorte"]) in ["lustre", "lanterne"]),
			"verbe_avec": func(_t: Dictionary): return me.verbe_bougeoir(g),
			"call_avec": func(_t: Dictionary): me.allumer_au_bougeoir(g)})


# =================================================================== allumer, éteindre

func allume(g: Dictionary) -> bool:
	return float(g["cible"]) > 0.5


func verbe(g: Dictionary) -> String:
	var on: bool = allume(g)
	match str(g["sorte"]):
		"feu":
			return "éteindre le feu" if on else "rallumer le feu"
		"lustre":
			return "éteindre le lustre" if on else "rallumer le lustre"
		"lanterne":
			return "éteindre la lanterne" if on else "rallumer la lanterne"
		"chandelier":
			return "souffler les bougies" if on else "rallumer les bougies"
	return "souffler la bougie" if on else "rallumer la bougie"


## E devant un groupe : l'éteindre s'il brûle, le rallumer sinon
func basculer(g: Dictionary) -> void:
	if allume(g):
		eteindre(g)
	elif bool(g.get("froid", false)):
		# (v22) cent vingt ans de poussière : il faut une vraie flamme
		_sfx("lueur", g["centre"])
		_dire("Tu claques des doigts… une étincelle, puis rien. La mèche est pleine de poussière, la cire a durci. Il faudrait une vraie flamme : un bougeoir allumé, par exemple.", 6.0)
	else:
		allumer(g)


## (v22) Le verbe, un bougeoir à la main
func verbe_bougeoir(g: Dictionary) -> String:
	match str(g["sorte"]):
		"feu":
			return "allumer le feu au bougeoir"
		"chandelier":
			return "allumer les bougies au bougeoir"
	return "allumer la bougie au bougeoir"


## (v22) Allumer un groupe à la flamme du bougeoir qu'on tient (les flammes froides aussi)
func allumer_au_bougeoir(g: Dictionary) -> void:
	if allume(g):
		return
	g["cible"] = 1.0
	_bouge = true
	_noter()
	var c: Vector3 = g["centre"]
	_sfx("lanterne_allume", c)
	if bool(g.get("froid", false)):
		_dire_une("froid", "Tu approches la flamme du bougeoir : la vieille mèche grésille, crache un peu de poussière… et prend. Une lumière qui n'avait pas brillé ici depuis cent vingt ans.")
	else:
		_dire_une("bougeoir", "Tu allumes à la flamme de ton bougeoir. À l'ancienne, sans claquer des doigts.")


func eteindre(g: Dictionary, bruit: bool = true) -> void:
	if not allume(g):
		return
	g["cible"] = 0.0
	_bouge = true
	_noter()
	if not bruit:
		return
	var c: Vector3 = g["centre"]
	match str(g["sorte"]):
		"feu":
			_sfx("vapeur", c)
			_fumee(g, 2.0)
			_dire_une("feu_eteint", "Tu étouffes le feu sous les cendres. Il fait tout de suite plus sombre… et plus froid.")
		"lustre", "lanterne":
			_sfx("bougies_soufflees", c)
			_fumee(g, 1.0)
			_dire_une("lustre", "Trop haut pour souffler : tu claques des doigts, comme les maîtres de l'Académie, et les flammes s'éteignent toutes ensemble. (Un tour qu'on apprend en première année.)")
		_:
			_sfx("bougies_soufflees", c)
			_fumee(g, 1.0)
			_dire_une("bougie", "Fff… la flamme s'éteint, un filet de fumée monte. (E pour la rallumer.)")


func allumer(g: Dictionary, bruit: bool = true) -> void:
	if allume(g):
		return
	g["cible"] = 1.0
	_bouge = true
	_noter()
	if not bruit:
		return
	var c: Vector3 = g["centre"]
	if str(g["sorte"]) == "feu":
		_sfx("flamme_lance", c)
		_dire_une("feu_rallume", "Tu souffles sur les braises : le feu reprend en crépitant.")
	else:
		_sfx("lueur", c)
		_dire_une("rallume", "Un claquement de doigts, et la flamme reprend. À l'Académie, même les élèves de première année savent faire ça.")


## Ce qui est éteint (enregistré)
func _noter() -> void:
	if ombrelac == null:
		return
	var l: Array = []
	var fr: Array = []
	for g in groupes:
		if bool(g.get("froid", false)):
			# (v22) les flammes froides : on note celles qui brûlent
			if allume(g):
				fr.append(str(g["cle"]))
		elif not allume(g):
			l.append(str(g["cle"]))
	ombrelac.state["lumieres"] = l
	if fr.is_empty():
		ombrelac.state.erase("lumieres_froides")
	else:
		ombrelac.state["lumieres_froides"] = fr


func nb_eteints() -> int:
	return groupes.filter(func(g): return not allume(g) and not bool(g.get("froid", false))).size()


# =================================================================== chaque image

func _process(delta: float) -> void:
	if main == null or not pret:
		return
	if _bouge:
		_bouge = false
		var change: bool = false
		for g in groupes:
			var n0: float = g["niveau"]
			var n1: float = move_toward(n0, float(g["cible"]), VITESSE * delta)
			if n1 != n0:
				g["niveau"] = n1
				change = true
				for id in g["flammes"]:
					_img.set_pixel(int(id) % 256, int(id) / 256, Color(n1, n1, n1))
			if n1 != float(g["cible"]):
				_bouge = true
		if change:
			_tex.update(_img)
	_lumieres()
	_t += delta
	if _t > 1.0:
		_t = 0.0
		_ronde()


## Les lumières suivent leurs groupes (le feu, chaque image : son constructeur le fait danser avant nous)
func _lumieres() -> void:
	for L in lumieres:
		var f: float = 0.0
		for gn in L["groupes"]:
			f += float(groupes[gn]["niveau"])
		f /= float((L["groupes"] as Array).size())
		var l: OmniLight3D = L["l"]
		if f >= 0.999 and float(L["avant"]) >= 0.999:
			continue
		var base: float
		if bool(L["feu"]):
			# (son constructeur vient de la régler, comme chaque image)
			base = l.light_energy
		else:
			var nuit: float = float(L["noeud"].get("nuit")) if L["noeud"].get("nuit") != null else 0.0
			base = lerpf(float(L["jour"]), float(L["nuit"]), nuit)
		l.light_energy = base * f
		l.visible = f > 0.01
		L["avant"] = f


## Au crépuscule, le portier fait sa ronde : tout se rallume
func _ronde() -> void:
	var tps: Variant = main.get("temps_v56") if main != null else null
	if tps == null:
		return
	var h: float = float(tps.hour)
	var j: int = int(tps.day_count)
	if h < 18.5 or h > 19.5 or j == _ronde_jour:
		return
	_ronde_jour = j
	if nb_eteints() == 0:
		return
	for g in groupes:
		if not bool(g.get("froid", false)):
			allumer(g, false)
	var p: Vector3 = main._player_pos_v27() if main.has_method("_player_pos_v27") else Vector3.ZERO
	if ombrelac != null and ombrelac.has_method("owns_point") and ombrelac.owns_point(p):
		_dire("Le soir tombe : Gaspard Herse fait sa ronde avec sa longue mèche, et toutes les bougies de l'Académie se rallument.", 6.0)


func _fumee(g: Dictionary, force: float) -> void:
	if not is_inside_tree():
		return
	for p in g["fumees"]:
		var c := CPUParticles3D.new()
		c.one_shot = true
		c.amount = int(10 * force)
		c.lifetime = 1.6 * force
		c.explosiveness = 0.3
		c.direction = Vector3.UP
		c.spread = 12.0
		c.initial_velocity_min = 0.15
		c.initial_velocity_max = 0.35 * force
		c.gravity = Vector3(0, 0.12, 0)
		c.scale_amount_min = 0.6
		c.scale_amount_max = 1.4 * force
		var qm := QuadMesh.new()
		qm.size = Vector2(0.06, 0.06)
		var mat := StandardMaterial3D.new()
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(0.75, 0.75, 0.75, 0.35)
		mat.vertex_color_use_as_albedo = true
		qm.material = mat
		c.mesh = qm
		var grad := Gradient.new()
		grad.set_color(0, Color(1, 1, 1, 0.9))
		grad.set_color(1, Color(1, 1, 1, 0.0))
		c.color_ramp = grad
		add_child(c)
		c.global_position = (p as Vector3) + Vector3(0, 0.08, 0)
		c.emitting = true
		get_tree().create_timer(c.lifetime + 0.5).timeout.connect(c.queue_free)


func _dire(txt: String, s: float = 4.0) -> void:
	if objets != null and objets.has_method("say"):
		objets.say(txt, s)


## Une explication, la première fois seulement
func _dire_une(cle: String, txt: String) -> void:
	if ombrelac == null:
		return
	var vus: Array = ombrelac.state.get("lumieres_vus", []) if ombrelac.state.get("lumieres_vus") is Array else []
	if vus.has(cle):
		return
	vus.append(cle)
	ombrelac.state["lumieres_vus"] = vus
	_dire(txt, 6.0)


func _sfx(nom: String, at: Variant = null) -> void:
	if main != null and main.has_method("sfx"):
		main.sfx(nom, at)


# =================================================================== la partie

func apres_chargement() -> void:
	if not pret:
		return
	var l: Array = ombrelac.state.get("lumieres", []) if ombrelac != null and ombrelac.state.get("lumieres") is Array else []
	var fr: Array = ombrelac.state.get("lumieres_froides", []) if ombrelac != null and ombrelac.state.get("lumieres_froides") is Array else []
	for g in groupes:
		var on: bool = not l.has(str(g["cle"]))
		if bool(g.get("froid", false)):
			on = fr.has(str(g["cle"]))
		g["cible"] = 1.0 if on else 0.0
		g["niveau"] = g["cible"]
		for id in g["flammes"]:
			_img.set_pixel(int(id) % 256, int(id) / 256, Color(float(g["niveau"]), 0, 0))
	if _tex != null:
		_tex.update(_img)
	for L in lumieres:
		L["avant"] = 0.0
	_ronde_jour = -1


## (pour les tests) le groupe le plus proche d'un point, de cette sorte ("" : toutes)
func proche(p: Vector3, sorte: String = "") -> Dictionary:
	var best: Dictionary = {}
	var bd: float = INF
	for g in groupes:
		if sorte != "" and str(g["sorte"]) != sorte:
			continue
		var d: float = (g["centre"] as Vector3).distance_to(p)
		if d < bd:
			bd = d
			best = g
	return best


func nombre(sorte: String) -> int:
	return groupes.filter(func(g): return str(g["sorte"]) == sorte).size()


## (pour les tests) l'état d'une flamme dans l'image du shader
func etat_flamme(id: int) -> float:
	return _img.get_pixel(id % 256, id / 256).r if _img != null else 1.0
