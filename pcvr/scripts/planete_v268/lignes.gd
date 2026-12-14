extends Node3D
## V269 : la vie sur la mer de Maréa : les navettes et les bateaux des habitants qui naviguent.
##
## Les navettes : deux lignes, trois bateaux chacune, qui tournent de village en village (une escale au
## bout du ponton de chacun, du côté opposé à celui où le héros amarre son bateau). On attend au ponton ;
## quand une navette est à quai, on monte (E ou la gâchette) et on choisit où descendre ; on est assis sur
## le pont arrière (comme dans L'Hirondelle de Port-Azur, ferry_v56.gd) ; à l'escale choisie, on se
## retrouve sur le ponton. Les navettes sont gratuites. Sans navette à quai : « quand passe la navette ? ».
##
## Les bateaux des habitants : une vingtaine, de chaque village, qui vont à un autre village ou à un coin
## de pêche, s'y arrêtent, puis rentrent. Un lot (MultiMesh) par modèle pour toute la mer.
##
## Les uns et les autres suivent des routes qui contournent les villages (routes.gd) ; ils s'arrêtent si le
## bateau du héros (ou le héros à la nage) est devant eux, et donnent un coup de corne s'il y reste. Le
## bateau du héros bute sur eux (bloque).

const Villages = preload("res://scripts/planete_v268/villages.gd")
const Bateaux = preload("res://scripts/planete_v268/bateaux.gd")
const Routes = preload("res://scripts/planete_v268/routes.gd")
const MER: float = -0.42
const LIGNES := [
	{"id": "levant", "arrets": ["grand_ponton", "froidecume", "roselieres", "mille_lanternes", "cale_seche"],
		"couleur": Color(0.74, 0.14, 0.1), "bateaux": ["La Mouette", "Le Cormoran", "La Sterne"],
		"texte": "E : prendre la navette du Levant", "vr": "Gâchette : prendre la navette du Levant",
		"passe": "La navette du Levant passe dans %d min environ.", "la": "La navette du Levant est à quai."},
	{"id": "couchant", "arrets": ["grand_ponton", "filets_bleus", "cordelune", "tourne_phare", "lagon_clair", "bois_flotte"],
		"couleur": Color(0.12, 0.3, 0.68), "bateaux": ["L'Albatros", "Le Goéland", "Le Pétrel"],
		"texte": "E : prendre la navette du Couchant", "vr": "Gâchette : prendre la navette du Couchant",
		"passe": "La navette du Couchant passe dans %d min environ.", "la": "La navette du Couchant est à quai."},
]
const CROISIERE: float = 13.0      # m/s (25 nœuds : une navette rapide)
const ESCALE_S: float = 22.0       # l'arrêt à chaque ponton
const NB_TRAFIC: int = 24
const VITESSES := {"barque": 1.6, "pirogue": 3.2, "roseau": 1.3, "peche": 4.6, "voilier_voile": 4.2, "jonque": 3.4, "caboteur": 5.6}
const GITE := {"voilier_voile": 0.13, "jonque": 0.05, "pirogue": 0.07}
const LOIN: float = 1300.0         # au-delà, un bateau des habitants n'est pas dessiné

var main: Node
var marea: Node3D
var villages: Node3D
var obs: Array = []
var postes: Array = []             # par village : où s'arrête la navette (voir _poste)
var navettes: Array = []           # {ligne, nom, coque, noeud, corps, sillage, moteur, retenue}
var trafic: Array = []             # {modele, coque, gite, teinte, idx}
var quais: Dictionary = {}         # village -> la navette qui y est (ou qui y entre)
var a_bord: int = -1               # la navette qui nous porte
var descente: int = -1             # le village où l'on descend
var construit: bool = false
var _mm: Dictionary = {}           # modèle -> MultiMesh (les bateaux des habitants)
var _klaxon: Array = []
var _cam_avant: float = -1.0
var _bob: float = 0.0
var _inter_fait: bool = false


# =================================================================== construire

func construire(m: Node, ma: Node3D, vi: Node3D) -> void:
	main = m
	marea = ma
	villages = vi
	obs = Routes.obstacles(ma.CENTRE, ma.AIRE)
	postes.clear()
	for i in range(Villages.VILLAGES.size()):
		postes.append(_poste(i))
	_construire_navettes()
	_construire_trafic()
	construit = true


static func indice(id: String) -> int:
	for i in range(Villages.VILLAGES.size()):
		if str(Villages.VILLAGES[i]["id"]) == id:
			return i
	return -1


func _centre_village(i: int) -> Vector2:
	var p: Vector2 = Villages.VILLAGES[i]["pos"]
	return Vector2(marea.CENTRE.x + p.x, marea.CENTRE.z + p.y)


## Le poste de la navette au ponton du village « i » : le long du ponton, du côté opposé au bateau du héros,
## la proue vers le village ; « passerelle » : où l'on monte, sur le ponton ; « recul » : où elle va en
## marche arrière avant de virer ; « sortie » : le bout de son chenal, hors du village ; « attente » : où
## elle attend que le poste se libère, avant d'entrer.
func _poste(i: int) -> Dictionary:
	var d: Dictionary = villages.pontons[i]
	var axe := Vector2((d["axis"] as Vector3).x, (d["axis"] as Vector3).z).normalized()
	var cote := Vector2((d["side"] as Vector3).x, (d["side"] as Vector3).z).normalized()
	var bout := Vector2((d["end"] as Vector3).x, (d["end"] as Vector3).z)
	var dm: Dictionary = Bateaux.dims("navette")
	var L: float = dm["L"]
	var B: float = dm["B"]
	var off: float = 1.2 + B * 0.5 + 0.35
	var c: Vector2 = bout - axe * (L * 0.5 - 3.5) - cote * off
	var libre: bool = false
	for decal in [0.0, 3.0, 6.0, 9.0, 12.0]:
		c = bout - axe * (L * 0.5 - 3.5 - decal) - cote * off
		if _coque_libre(c, axe, L, B):
			libre = true
			break
	var cv: Vector2 = _centre_village(i)
	var rv: float = float(Villages.VILLAGES[i]["rayon"]) + Routes.MARGE + 3.0
	var k: float = L + 12.0
	while (c + axe * k - cv).length() < rv and k < 220.0:
		k += 4.0
	var pas_libre: Array = []
	var t: float = L * 0.5
	while t < k + 30.0:
		var q: Vector2 = c + axe * t
		if villages.bloque(Vector3(q.x, 0.0, q.y), B * 0.5):
			pas_libre.append(int(t))
		t += 4.0
	var pa: Vector2 = bout - axe * 1.0 - cote * 0.55
	return {"centre": c, "axe": axe, "cote": cote, "cap": Routes.cap_vers(-axe), "libre": libre, "chenal_gene": pas_libre,
		"passerelle": Vector3(pa.x, 1.25, pa.y), "recul": c + axe * (L + 4.0), "sortie": c + axe * k, "attente": c + axe * (k + 30.0)}


func _coque_libre(c: Vector2, axe: Vector2, L: float, B: float) -> bool:
	var t: float = -L * 0.5
	while t <= L * 0.5 + 0.01:
		var q: Vector2 = c + axe * t
		if villages.bloque(Vector3(q.x, 0.0, q.y), B * 0.5 - 0.3):
			return false
		t += 2.0
	return true


## Les étapes d'une navette, pour tout le tour de sa ligne.
func _etapes_ligne(l: int) -> Array:
	var arrets: Array = LIGNES[l]["arrets"]
	var n: int = arrets.size()
	var e: Array = []
	for j in range(n):
		var v: int = indice(str(arrets[j]))
		var w: int = indice(str(arrets[(j + 1) % n]))
		var P: Dictionary = postes[v]
		var Pn: Dictionary = postes[w]
		e.append({"t": "attend", "s": ESCALE_S, "quai": v})
		e.append({"t": "va", "to": P["recul"], "v": 3.0, "rev": true, "fin": true, "part": v})
		e.append({"t": "tourne", "cap": Routes.cap_vers(P["axe"])})
		var route: Array = Routes.chemin(P["sortie"], Pn["attente"], obs)
		var vers: Vector2 = (route[0] as Vector2) - (P["sortie"] as Vector2)
		var droit: bool = absf(angle_difference(Routes.cap_vers(P["axe"]), Routes.cap_vers(vers))) < 0.8
		e.append({"t": "va", "to": P["sortie"], "v": CROISIERE * 0.6, "fin": not droit, "libere": v})
		if not droit:
			e.append({"t": "tourne", "cap": Routes.cap_vers(vers)})
		for k in range(route.size()):
			e.append({"t": "va", "to": route[k], "v": CROISIERE, "fin": k == route.size() - 1})
		e.append({"t": "tourne", "cap": Routes.cap_vers(-(Pn["axe"] as Vector2)), "reserve": w})
		e.append({"t": "va", "to": Pn["centre"], "v": 7.0, "fin": true, "accoste": w})
	return e


func _construire_navettes() -> void:
	var am: ArrayMesh = Bateaux.maillage("navette")
	var mats: Dictionary = Villages.matieres()
	for s in range(am.get_surface_count()):
		if am.surface_get_material(s) == null:
			am.surface_set_material(s, mats.get(am.surface_get_name(s), null))
	var dm: Dictionary = Bateaux.dims("navette")
	# une peinture blanche bien entretenue (les bateaux des villages gardent leur bois peint usé)
	var blanc := StandardMaterial3D.new()
	blanc.albedo_color = Color(0.9, 0.91, 0.9)
	blanc.roughness = 0.42
	var nrm: String = "res://assets/textures/beau161/bois_peint_n.png"
	if ResourceLoader.exists(nrm):
		blanc.normal_enabled = true
		blanc.normal_texture = load(nrm)
		blanc.normal_scale = 0.25
	blanc.uv1_scale = Vector3(0.5, 0.5, 0.5)
	for l in range(LIGNES.size()):
		var ligne: Dictionary = LIGNES[l]
		var bande := StandardMaterial3D.new()
		bande.albedo_color = ligne["couleur"]
		bande.roughness = 0.6
		bande.cull_mode = BaseMaterial3D.CULL_DISABLED
		var etapes: Array = _etapes_ligne(l)
		var n: int = (ligne["arrets"] as Array).size()
		for b in range(3):
			var noeud := MeshInstance3D.new()
			noeud.name = "Navette_%s_%d" % [str(ligne["id"]), b]
			noeud.mesh = am
			for s2 in range(am.get_surface_count()):
				if am.surface_get_name(s2) == "voile_rouge":
					noeud.set_surface_override_material(s2, bande)
				elif am.surface_get_name(s2) == "peinture":
					noeud.set_surface_override_material(s2, blanc)
			noeud.visibility_range_end = 2400.0
			noeud.set_meta("vu_v211", true)
			add_child(noeud)
			# le nom sur la coque, de chaque côté, à l'arrière
			for cote in [1.0, -1.0]:
				var nom := Label3D.new()
				nom.text = str((ligne["bateaux"] as Array)[b])
				nom.font_size = 48
				nom.pixel_size = 0.006
				nom.modulate = ligne["couleur"]
				nom.outline_size = 0
				nom.double_sided = false
				nom.position = Vector3(cote * (float(dm["B"]) * 0.47 + 0.02), 0.62, 5.2)
				nom.rotation.y = PI * 0.5 * cote
				noeud.add_child(nom)
			# on peut marcher dessus, on bute contre (le joueur à la nage, à pied)
			var corps := AnimatableBody3D.new()
			corps.sync_to_physics = false
			var forme := CollisionShape3D.new()
			var boite := BoxShape3D.new()
			boite.size = Vector3(float(dm["B"]) * 0.9, 1.2, float(dm["L"]) * 0.9)
			forme.shape = boite
			forme.position = Vector3(0, 0.3, 0)
			corps.add_child(forme)
			add_child(corps)
			var sillage: GPUParticles3D = _sillage(float(dm["B"]))
			sillage.position = Vector3(0, 0.35, float(dm["L"]) * 0.5)
			noeud.add_child(sillage)
			var moteur := AudioStreamPlayer3D.new()
			var snd: String = "res://assets/sons/sfx/moteur_bateau_1.ogg"
			if ResourceLoader.exists(snd):
				var st: AudioStream = load(snd)
				if st is AudioStreamOggVorbis:
					st = (st as AudioStreamOggVorbis).duplicate()
					(st as AudioStreamOggVorbis).loop = true
				moteur.stream = st
				moteur.unit_size = 8.0
				moteur.volume_db = -9.0
				moteur.max_distance = 80.0
				moteur.bus = "Bruitages" if AudioServer.get_bus_index("Bruitages") >= 0 else "Master"
			noeud.add_child(moteur)
			var c := Routes.Coque.new()
			c.L = dm["L"]
			c.B = dm["B"]
			c.virage = 0.32
			c.accel = 1.1
			c.etapes = etapes
			# elles partent bien réparties sur la ligne, chacune à quai à une escale différente
			var j0: int = (b * n) / 3 + (1 if l == 1 else 0)
			var v0: int = indice(str(ligne["arrets"][j0 % n]))
			for k in range(etapes.size()):
				if str(etapes[k]["t"]) == "attend" and int(etapes[k]["quai"]) == v0:
					c.i = k
					break
			c.pos = postes[v0]["centre"]
			c.cap = postes[v0]["cap"]
			c.t_etape = ESCALE_S * 0.3 * b
			quais[v0] = navettes.size()
			navettes.append({"ligne": l, "nom": str((ligne["bateaux"] as Array)[b]), "coque": c, "noeud": noeud, "corps": corps,
				"sillage": sillage, "moteur": moteur, "retenue": false})
			_klaxon.append(0.0)
	for n2 in range(navettes.size()):
		_appliquer_navette(n2)


func _sillage(largeur: float) -> GPUParticles3D:
	var w := GPUParticles3D.new()
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 0.3, 1)
	pm.spread = 25.0
	pm.initial_velocity_min = 1.0
	pm.initial_velocity_max = 2.5
	pm.gravity = Vector3(0, -1.5, 0)
	pm.scale_min = 0.6
	pm.scale_max = 1.6
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(largeur * 0.4, 0.1, 0.5)
	w.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.8, 0.8)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(1, 1, 1, 0.6)
	fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var tex: Texture2D = main._soft_dot_v24() if main != null and main.has_method("_soft_dot_v24") else null
	if tex != null:
		fm.albedo_texture = tex
	qm.material = fm
	w.draw_pass_1 = qm
	w.amount = 70
	w.lifetime = 2.0
	w.local_coords = false
	w.emitting = false
	w.visibility_range_end = 260.0
	return w


## Les bateaux des habitants : de chaque village (selon sa taille), des modèles de son style. Chacun fait
## l'aller-retour entre un point au large de son village et un autre village ou un coin de pêche.
func _construire_trafic() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 269
	var chenaux: Array = []
	for i in range(postes.size()):
		chenaux.append([postes[i]["centre"], postes[i]["attente"]])
	var poids: Array = []
	var total: float = 0.0
	for v in Villages.VILLAGES:
		poids.append(float(v["rayon"]))
		total += float(v["rayon"])
	var lots: Dictionary = {}
	var essais: int = 0
	while trafic.size() < NB_TRAFIC and essais < NB_TRAFIC * 20:
		essais += 1
		# le village de ce bateau : les grands en ont plus
		var tirage: float = rng.randf() * total
		var a: int = 0
		while a < poids.size() - 1 and tirage > float(poids[a]):
			tirage -= float(poids[a])
			a += 1
		var style: Dictionary = Villages.STYLES[str(Villages.VILLAGES[a]["style"])]
		var modele: String = str((style["bateaux"] as Array)[rng.randi() % (style["bateaux"] as Array).size()])
		if modele == "voilier":
			modele = "voilier_voile"
		var maison: Vector2 = _point_au_large(a, rng, chenaux)
		if maison == Vector2.INF:
			continue
		var but: Vector2
		if rng.randf() < 0.55:
			var b: int = rng.randi() % Villages.VILLAGES.size()
			if b == a:
				continue
			but = _point_au_large(b, rng, chenaux)
		else:
			but = _coin_de_peche(a, rng, chenaux)
		if but == Vector2.INF:
			continue
		var dm: Dictionary = Bateaux.dims(modele)
		var vit: float = float(VITESSES.get(modele, 3.0)) * rng.randf_range(0.85, 1.15)
		var c := Routes.Coque.new()
		c.L = dm["L"]
		c.B = dm["B"]
		c.virage = 0.5 if float(dm["L"]) < 10.0 else 0.3
		c.accel = 0.5
		var e: Array = []
		e.append({"t": "attend", "s": rng.randf_range(25.0, 80.0)})
		var aller: Array = Routes.chemin(maison, but, obs)
		for k in range(aller.size()):
			e.append({"t": "va", "to": aller[k], "v": vit, "fin": k == aller.size() - 1})
		e.append({"t": "attend", "s": rng.randf_range(30.0, 110.0)})
		var retour: Array = Routes.chemin(but, maison, obs)
		for k2 in range(retour.size()):
			e.append({"t": "va", "to": retour[k2], "v": vit, "fin": k2 == retour.size() - 1})
		c.etapes = e
		# chacun à un moment de son trajet : chez lui, en route, ou là-bas
		var r: float = rng.randf()
		if r < 0.35:
			c.pos = maison
			c.i = 0
			c.t_etape = rng.randf() * 20.0
		elif r < 0.55:
			c.pos = but
			c.i = aller.size() + 1
			c.t_etape = rng.randf() * 20.0
		else:
			var k3: int = rng.randi() % aller.size()
			var depuis: Vector2 = maison if k3 == 0 else aller[k3 - 1]
			c.pos = depuis.lerp(aller[k3], rng.randf_range(0.1, 0.9))
			c.i = 1 + k3
			c.vitesse = vit
		var vers: Vector2 = (c.etape().get("to", c.pos + Vector2(0, -1)) as Vector2) - c.pos
		c.cap = Routes.cap_vers(vers) if vers.length() > 0.5 else rng.randf() * TAU
		if not lots.has(modele):
			lots[modele] = 0
		trafic.append({"modele": modele, "coque": c, "gite": float(GITE.get(modele, 0.0)) * (1.0 if rng.randf() < 0.5 else -1.0),
			"teinte": Villages.TEINTES[rng.randi() % Villages.TEINTES.size()], "idx": int(lots[modele]), "phase": rng.randf() * TAU, "village": a})
		lots[modele] = int(lots[modele]) + 1
	var mats: Dictionary = Villages.matieres()
	for modele2 in lots:
		var am: ArrayMesh = Bateaux.maillage(str(modele2))
		for s in range(am.get_surface_count()):
			if am.surface_get_material(s) == null:
				am.surface_set_material(s, mats.get(am.surface_get_name(s), null))
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = am
		mm.instance_count = int(lots[modele2])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Trafic_%s" % str(modele2)
		mmi.multimesh = mm
		mmi.set_meta("vu_v211", true)
		mmi.set_meta("portee_libre", true)
		mmi.custom_aabb = AABB(Vector3(marea.CENTRE.x - 2000.0, -5.0, marea.CENTRE.z - 2000.0), Vector3(4000.0, 30.0, 4000.0))
		add_child(mmi)
		_mm[modele2] = mm
	for t in trafic:
		(_mm[t["modele"]] as MultiMesh).set_instance_color(int(t["idx"]), t["teinte"])
	_poser_trafic(Vector3(marea.CENTRE.x, 0.0, marea.CENTRE.z))


## Un point au large d'un village (là où ses bateaux attendent) : hors de son cercle, loin des chenaux des
## navettes, des autres villages, dans la mer.
func _point_au_large(v: int, rng: RandomNumberGenerator, chenaux: Array) -> Vector2:
	var cv: Vector2 = _centre_village(v)
	var r: float = float(Villages.VILLAGES[v]["rayon"]) + Routes.MARGE + 10.0
	for essai in range(20):
		var a: float = rng.randf() * TAU
		var q: Vector2 = cv + Vector2(cos(a), sin(a)) * rng.randf_range(r, r + 30.0)
		if _point_ok(q, chenaux):
			return q
	return Vector2.INF


func _coin_de_peche(v: int, rng: RandomNumberGenerator, chenaux: Array) -> Vector2:
	var cv: Vector2 = _centre_village(v)
	for essai in range(20):
		var a: float = rng.randf() * TAU
		var q: Vector2 = cv + Vector2(cos(a), sin(a)) * rng.randf_range(160.0, 480.0)
		if _point_ok(q, chenaux):
			return q
	return Vector2.INF


func _point_ok(q: Vector2, chenaux: Array) -> bool:
	var m := Vector2(marea.CENTRE.x, marea.CENTRE.z)
	if (q - m).length() > marea.RAYON - 120.0:
		return false
	for o in obs:
		if (q - (o[0] as Vector2)).length() < float(o[1]) + 4.0:
			return false
	for ch in chenaux:
		if Routes.au_segment(q, ch[0], ch[1]) < 28.0:
			return false
	if marea.hauteur(q.x, q.y) > MER - 2.0:
		return false
	return true


# =================================================================== chaque image

## Marea.tick l'appelle (on est sur Maréa) : les navettes et les bateaux avancent ; celui qui nous porte
## nous porte.
func tick(delta: float, p: Vector3) -> void:
	if not construit:
		return
	_bob += delta
	var heros: Vector2 = Vector2.INF
	var nage: Vector2 = Vector2.INF
	var b: Node3D = marea.bateau
	if b != null and b.get("hull") != null and a_bord < 0:
		var hp: Vector3 = (b.hull as Node3D).global_position
		heros = Vector2(hp.x, hp.z)
	if a_bord < 0 and p.y < 0.4:
		nage = Vector2(p.x, p.z)
	for n in range(navettes.size()):
		_avancer_navette(n, delta, heros, nage)
	for t in trafic:
		var c: RefCounted = t["coque"]
		var e: Dictionary = c.etape()
		var gene: bool = false
		if not e.is_empty() and str(e["t"]) == "va":
			var loin: float = 5.0 + float(c.vitesse) * 3.0
			gene = (heros != Vector2.INF and c.voit(heros, loin, 2.0)) or (nage != Vector2.INF and c.voit(nage, loin, 1.5))
			if not gene:
				for nv in navettes:
					var cn: RefCounted = nv["coque"]
					if c.voit(cn.pos, loin + 6.0, float(cn.B) * 0.5 + 1.0):
						gene = true
						break
		c.gene = gene
		c.avancer(delta)
	_poser_trafic(p)
	if a_bord >= 0:
		_porter()


func _avancer_navette(n: int, delta: float, heros: Vector2, nage: Vector2) -> void:
	var nv: Dictionary = navettes[n]
	var c: RefCounted = nv["coque"]
	var e: Dictionary = c.etape()
	var gene: bool = false
	match str(e.get("t", "")):
		"va":
			# (on voit loin devant : à pleine vitesse, il faut une vingtaine de mètres pour s'arrêter)
			var loin: float = 12.0 + float(c.vitesse) * 4.0
			gene = (heros != Vector2.INF and c.voit(heros, loin, 2.5)) or (nage != Vector2.INF and c.voit(nage, loin, 2.0))
		"tourne":
			# avant d'entrer au port : le poste est-il libre ?
			if e.has("reserve"):
				var w: int = int(e["reserve"])
				var qui: int = int(quais.get(w, -1))
				if qui >= 0 and qui != n:
					gene = true
				else:
					quais[w] = n
		"attend":
			# on retient la navette pendant qu'on choisit où descendre
			if bool(nv["retenue"]) and float(c.t_etape) > float(e["s"]) - 1.0:
				c.t_etape = float(e["s"]) - 1.0
	c.gene = gene
	_klaxon[n] = maxf(float(_klaxon[n]) - delta, 0.0)
	if gene and float(c.gene_s) > 3.0 and float(_klaxon[n]) <= 0.0 and str(e.get("t", "")) == "va":
		_klaxon[n] = 14.0
		if main != null and main.has_method("sfx"):
			main.sfx("corne_brume", Vector3(c.pos.x, 4.0, c.pos.y))
	var fini: Dictionary = c.avancer(delta)
	if not fini.is_empty():
		if fini.has("libere") and int(quais.get(int(fini["libere"]), -1)) == n:
			quais.erase(int(fini["libere"]))
		if fini.has("part"):
			(nv["sillage"] as GPUParticles3D).emitting = true
			var mo: AudioStreamPlayer3D = nv["moteur"]
			if mo.stream != null and mo.is_inside_tree():
				mo.play()
		if fini.has("accoste"):
			var w2: int = int(fini["accoste"])
			quais[w2] = n
			(nv["sillage"] as GPUParticles3D).emitting = false
			(nv["moteur"] as AudioStreamPlayer3D).stop()
			if a_bord == n:
				if w2 == descente:
					_debarquer(w2)
				elif main != null and main.has_method("_show_message_v28"):
					main._show_message_v28("Escale : %s" % str(Villages.VILLAGES[w2]["nom"]))
	_appliquer_navette(n)


func _appliquer_navette(n: int) -> void:
	var nv: Dictionary = navettes[n]
	var c: RefCounted = nv["coque"]
	var ph: float = float(n) * 1.7
	var houle: float = sin(_bob * 0.8 + ph) * 0.05
	var roulis: float = sin(_bob * 0.6 + ph) * 0.012
	var tangage: float = sin(_bob * 0.47 + ph) * 0.008 - float(c.vitesse) * 0.0018
	var bas := Basis(Vector3.UP, float(c.cap)) * Basis(Vector3.RIGHT, tangage) * Basis(Vector3.BACK, roulis)
	var xf := Transform3D(bas, Vector3(c.pos.x, MER + houle, c.pos.y))
	(nv["noeud"] as Node3D).global_transform = xf
	(nv["corps"] as Node3D).global_transform = Transform3D(Basis(Vector3.UP, float(c.cap)), xf.origin)


func _poser_trafic(p: Vector3) -> void:
	var p2 := Vector2(p.x, p.z)
	for t in trafic:
		var c: RefCounted = t["coque"]
		var mm: MultiMesh = _mm[t["modele"]]
		if (c.pos - p2).length() > LOIN:
			mm.set_instance_transform(int(t["idx"]), Transform3D(Basis().scaled(Vector3.ZERO), Vector3(c.pos.x, MER - 30.0, c.pos.y)))
			continue
		var ph: float = float(t["phase"])
		var en_route: float = clampf(float(c.vitesse) / 3.0, 0.0, 1.0)
		var gite: float = float(t["gite"]) * en_route + sin(_bob * 0.9 + ph) * 0.025
		var houle: float = sin(_bob * 1.1 + ph) * 0.06
		var bas := Basis(Vector3.UP, float(c.cap)) * Basis(Vector3.RIGHT, sin(_bob * 0.7 + ph) * 0.02) * Basis(Vector3.BACK, gite)
		mm.set_instance_transform(int(t["idx"]), Transform3D(bas, Vector3(c.pos.x, MER + houle, c.pos.y)))


# =================================================================== les obstacles

## Le bateau du héros bute-t-il sur une navette ou un bateau des habitants, à ce point ?
func bloque(p: Vector3, marge: float = 0.6) -> bool:
	if not construit:
		return false
	var q := Vector2(p.x, p.z)
	for nv in navettes:
		if (nv["coque"] as RefCounted).touche(q, marge):
			return true
	for t in trafic:
		var c: RefCounted = t["coque"]
		if (c.pos - q).length() < float(c.L) and c.touche(q, marge):
			return true
	return false


# =================================================================== monter, descendre

## La navette de la ligne « l » à quai au village « v » (son indice), ou -1.
func a_quai(l: int, v: int) -> int:
	for n in range(navettes.size()):
		if int(navettes[n]["ligne"]) != l:
			continue
		var e: Dictionary = (navettes[n]["coque"] as RefCounted).etape()
		if str(e.get("t", "")) == "attend" and int(e.get("quai", -1)) == v:
			return n
	return -1


func porte() -> bool:
	return a_bord >= 0


## Dans combien de secondes la navette « n » sera à quai au village « v » (à peu près).
func attente(n: int, v: int) -> float:
	var c: RefCounted = navettes[n]["coque"]
	var et: Array = c.etapes
	var t: float = 0.0
	var p: Vector2 = c.pos
	for k in range(et.size() + 1):
		var e: Dictionary = et[(int(c.i) + k) % et.size()]
		match str(e["t"]):
			"attend":
				if int(e["quai"]) == v:
					return t
				t += float(e["s"]) - (float(c.t_etape) if k == 0 else 0.0)
			"va":
				t += p.distance_to(e["to"]) / maxf(float(e["v"]) * 0.75, 1.0)
				p = e["to"]
			"tourne":
				t += 6.0
	return t


## Les lignes qui s'arrêtent au village « v ».
func lignes_de(v: int) -> Array:
	var r: Array = []
	for l in range(LIGNES.size()):
		if (LIGNES[l]["arrets"] as Array).has(str(Villages.VILLAGES[v]["id"])):
			r.append(l)
	return r


## Les arrêts d'une ligne après le village « v », dans l'ordre du tour.
func suivants(l: int, v: int) -> Array:
	var arrets: Array = LIGNES[l]["arrets"]
	var j: int = arrets.find(str(Villages.VILLAGES[v]["id"]))
	var r: Array = []
	for k in range(1, arrets.size()):
		r.append(indice(str(arrets[(j + k) % arrets.size()])))
	return r


## On parle au matelot de la navette « l » à quai à « v » : où descends-tu ?
func demander(l: int, v: int) -> void:
	var n: int = a_quai(l, v)
	if n < 0 or a_bord >= 0 or main == null:
		return
	navettes[n]["retenue"] = true
	var ch: Array = []
	var t: float = 0.0
	var p: Vector2 = (navettes[n]["coque"] as RefCounted).pos
	for w in suivants(l, v):
		t += (p.distance_to(postes[w]["centre"]) / (CROISIERE * 0.8)) + 50.0
		p = postes[w]["centre"]
		ch.append({"id": "d:%d" % w, "label": "%s  (%d min)" % [str(Villages.VILLAGES[w]["nom"]), maxi(1, int(round(t / 60.0)))]})
	ch.append({"id": "rester", "label": "(Rester sur le ponton)"})
	var nn: int = n
	var vv: int = v
	main.ask_v69(navettes[n]["noeud"], str(navettes[n]["nom"]), "serein",
		"Bienvenue à bord ! Les navettes de Maréa ne coûtent rien : les Lumens y veillent. Où descends-tu ?", ch,
		func(id: String): _choisi(nn, vv, id), true)


func _choisi(n: int, v: int, id: String) -> void:
	if main != null and main.has_method("_close_dialogue_v31"):
		main._close_dialogue_v31()
	navettes[n]["retenue"] = false
	if not id.begins_with("d:"):
		return
	var e: Dictionary = (navettes[n]["coque"] as RefCounted).etape()
	if str(e.get("t", "")) != "attend" or int(e.get("quai", -1)) != v:
		if main != null and main.has_method("_show_message_v28"):
			main._show_message_v28("La navette est partie sans toi.")
		return
	monter(n, int(id.substr(2)))


## On s'assoit à bord de la navette « n », jusqu'au village « w ».
func monter(n: int, w: int) -> void:
	if a_bord >= 0 or n < 0 or n >= navettes.size():
		return
	a_bord = n
	descente = w
	if main == null:
		return
	var inv: Node = main.get("inventory_v28")
	if inv != null and bool(inv.get("opened")):
		inv.close()
	var h: Node = main.get("hero_v28")
	if h != null and not bool(main.get("xr_active")):
		_cam_avant = float(h.get("cam_distance"))
		h.set("cam_distance", maxf(_cam_avant, 3.0))
	if main.has_method("_show_message_v28"):
		main._show_message_v28("Tu t'assois sur le pont de %s. Tu descendras à %s." % [str(navettes[n]["nom"]), str(Villages.VILLAGES[w]["nom"])])
	_porter()


## Le passager, assis sur le premier banc du pont arrière, face à la proue.
func _porter() -> void:
	if a_bord < 0 or main == null:
		return
	var noeud: Node3D = navettes[a_bord]["noeud"]
	var siege: Transform3D = noeud.global_transform * Transform3D(Basis.IDENTITY, Bateaux.NAVETTE_SIEGES[0])
	if bool(main.get("xr_active")):
		var cam_local: Vector3 = main.xr_camera.position
		var off: Vector3 = Basis(Vector3.UP, main.xr_origin.rotation.y) * Vector3(cam_local.x, 0.0, cam_local.z)
		main.xr_origin.position = Vector3(siege.origin.x - off.x, siege.origin.y - 0.3, siege.origin.z - off.z)
		main.vr_body.global_position = siege.origin + Vector3.UP * 0.4
		main.vr_body.velocity = Vector3.ZERO
	else:
		main.pc_root.position = siege.origin
		main.pc_body.global_position = siege.origin + Vector3.UP * 0.4
		main.pc_body.velocity = Vector3.ZERO
		var h: Node = main.get("hero_v28")
		if h != null and h.has_method("ride"):
			h.ride(Transform3D(Basis(Vector3.UP, (navettes[a_bord]["coque"] as RefCounted).cap), siege.origin))
	if main.get("autosave_clock") != null:
		main.autosave_clock = 0.0


func ride_tick(_delta: float) -> void:
	_porter()


## Arrivé : on se retrouve sur le ponton, face au village.
func _debarquer(w: int) -> void:
	var n: int = a_bord
	lacher()
	if main == null:
		return
	var P: Dictionary = postes[w]
	var face := Vector3(-(P["axe"] as Vector2).x, 0.0, -(P["axe"] as Vector2).y)
	if main.has_method("place_player_v35"):
		main.place_player_v35(P["passerelle"], face)
	if main.get("last_ok_v29") != null:
		main.last_ok_v29.clear()
	if main.has_method("_show_message_v28"):
		main._show_message_v28("%s : %s !" % [str(navettes[n]["nom"]), str(Villages.VILLAGES[w]["nom"])])
	if main.has_method("sfx"):
		main.sfx("corne_brume", Vector3((navettes[n]["coque"] as RefCounted).pos.x, 4.0, (navettes[n]["coque"] as RefCounted).pos.y))


## On quitte la navette (on est arrivé, ou envoyé ailleurs) : on se relève.
func lacher() -> void:
	if a_bord < 0:
		return
	a_bord = -1
	descente = -1
	if main == null:
		return
	if bool(main.get("xr_active")):
		return
	var h: Node = main.get("hero_v28")
	if h != null:
		if h.has_method("leave_ride"):
			h.leave_ride()
		h.set("state", "sol")
		if _cam_avant > 0.0:
			h.set("cam_distance", _cam_avant)
	_cam_avant = -1.0


## Pour la sauvegarde : où l'on se réveillera si l'on sauve à bord (sur le ponton où l'on descend).
func point_sur() -> Vector3:
	if a_bord >= 0 and descente >= 0:
		return postes[descente]["passerelle"]
	return Vector3.INF


## Quand une navette n'est pas à quai : dans combien de temps passent-elles ici ?
func horaires(v: int) -> String:
	var lignes: Array = []
	for l in lignes_de(v):
		if a_quai(l, v) >= 0:
			lignes.append(str(LIGNES[l]["la"]))
			continue
		var t: float = INF
		for n in range(navettes.size()):
			if int(navettes[n]["ligne"]) == l:
				t = minf(t, attente(n, v))
		lignes.append(str(LIGNES[l]["passe"]) % maxi(1, int(ceil(t / 60.0))))
	return "\n".join(lignes)


## Les interactions des pontons : monter dans une navette à quai ; sinon, demander quand elle passe.
func inscrire(d: Node, planete: Node) -> void:
	if _inter_fait or d == null:
		return
	_inter_fait = true
	var moi: Node3D = self
	for v in range(postes.size()):
		var ls: Array = lignes_de(v)
		if ls.is_empty():
			continue
		var pa: Vector3 = postes[v]["passerelle"]
		for l in ls:
			var ll: int = l
			var vv: int = v
			d._interactions.append({"id": "navette_%s_%d" % [str(LIGNES[l]["id"]), v], "pos": pa, "radius": 4.5,
				"text": str(LIGNES[l]["texte"]), "vr": str(LIGNES[l]["vr"]),
				"call": func(): moi.demander(ll, vv),
				"when": func(): return str(planete.lieu) == "eau" and moi.a_bord < 0 and moi.a_quai(ll, vv) >= 0})
		var v2: int = v
		d._interactions.append({"id": "navette_quand_%d" % v, "pos": pa, "radius": 4.5,
			"text": "E : quand passe la navette ?", "vr": "Gâchette : quand passe la navette ?",
			"call": func(): moi._dire_horaires(v2),
			"when": func(): return str(planete.lieu) == "eau" and moi.a_bord < 0 and moi._aucune_a_quai(v2)})


func _aucune_a_quai(v: int) -> bool:
	for l in lignes_de(v):
		if a_quai(l, v) >= 0:
			return false
	return true


func _dire_horaires(v: int) -> void:
	if main != null and main.has_method("_show_message_v28"):
		main._show_message_v28(horaires(v))
