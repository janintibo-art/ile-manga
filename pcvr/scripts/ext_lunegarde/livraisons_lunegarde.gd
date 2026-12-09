extends Node3D
## Extension « Lunegarde » (v2) : les Livraisons Éclair de Roquet. Un comptoir au néon sur la Place de la Lune
## (Roquet y est le matin). À pied, E : on prend un colis pour un habitant de la ville ; une colonne de lumière
## marque sa porte ; il faut l'y porter avant la fin du temps (à pied c'est juste : une trottinette de la
## station d'à côté, c'est mieux). Arrivé devant la porte : des pièces (plus si l'on est en avance), et la série
## continue. Trop tard : le colis repart au comptoir. Tout est sauvegardé (livrés, ratés, meilleure série).

const Kit = preload("res://scripts/ext_lunegarde/kit_lunegarde.gd")
const ANGLE := PI * 1.75               # le comptoir, sur la place (entre la rue de l'Est et la rue du Nord)
const RAYON := 13.8

var main: Node
var chef: Node
var ville: Node3D
var comptoir := Vector3.ZERO
var colis: Dictionary = {}            # la livraison en cours : {porte, pos, qui, nom, t, limite} ; {} sinon
var livres: int = 0
var rates: int = 0
var serie: int = 0
var meilleure_serie: int = 0
var _colonne: Node3D
var _annonce: int = -1
var _rng := RandomNumberGenerator.new()


func setup(m: Node, c: Node) -> void:
	main = m
	chef = c
	ville = c.ville
	name = "Livraisons_Lunegarde"
	_rng.seed = 777
	comptoir = ville.A(ANGLE, RAYON)
	var face: Vector3 = -ville.dir(ANGLE)
	var b := Basis(Vector3.UP, atan2(face.x, face.z))
	var bois := Kit.triplanaire("montjoie/bois_planches.png", 0.6, 0.85)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# le comptoir, l'étagère aux colis derrière, l'auvent
	Kit.boite(st, comptoir + b * Vector3(0, 0.55, 0.3), Vector3(2.4, 1.1, 0.6), b, Color(0.45, 0.32, 0.22))
	Kit.boite(st, comptoir + b * Vector3(0, 1.0, -0.6), Vector3(2.4, 2.0, 0.4), b, Color(0.38, 0.27, 0.18))
	for j in range(5):
		Kit.boite(st, comptoir + b * Vector3(-0.9 + j * 0.45, 1.25 + (j % 2) * 0.45, -0.45), Vector3(0.34, 0.28, 0.3), b, Color(0.7, 0.55, 0.35))
	Kit.boite(st, comptoir + b * Vector3(0.6, 1.22, 0.35), Vector3(0.4, 0.24, 0.3), b, Color(0.72, 0.56, 0.36))
	for sx in [-1.0, 1.0]:
		Kit.boite(st, comptoir + b * Vector3(sx * 1.25, 1.35, 0.55), Vector3(0.1, 2.7, 0.1), b, Color(0.3, 0.3, 0.32))
	Kit.boite(st, comptoir + b * Vector3(0, 2.72, 0.2), Vector3(2.8, 0.08, 1.6), b * Basis(Vector3.RIGHT, -0.15), Color(0.9, 0.35, 0.2))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = bois
	add_child(mi)
	# l'enseigne au néon : « LIVRAISONS ÉCLAIR » (une barre de lumière jaune, un éclair)
	var ne := SurfaceTool.new()
	ne.begin(Mesh.PRIMITIVE_TRIANGLES)
	Kit.boite(ne, comptoir + b * Vector3(0, 2.95, 0.95), Vector3(2.4, 0.08, 0.05), b, Color.WHITE)
	Kit.boite(ne, comptoir + b * Vector3(-0.15, 3.25, 0.95), Vector3(0.08, 0.5, 0.05), b * Basis(Vector3.BACK, 0.5), Color.WHITE)
	Kit.boite(ne, comptoir + b * Vector3(0.15, 3.15, 0.95), Vector3(0.08, 0.5, 0.05), b * Basis(Vector3.BACK, 0.5), Color.WHITE)
	var mn := MeshInstance3D.new()
	mn.mesh = ne.commit()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.5, 0.45, 0.1)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.85, 0.2)
	mat.emission_energy_multiplier = 2.4
	mn.material_override = mat
	add_child(mn)
	ville.collision_boite(comptoir + b * Vector3(0, 0.55, 0.0), Vector3(2.4, 1.1, 1.2), atan2(face.x, face.z))
	ville.noter_obstacle(comptoir, 1.8)
	# la place de Roquet, derrière le comptoir (son agenda la nomme)
	ville._spot("livraisons", comptoir - face * 0.2, face, "comptoir", ville.proche_rue(comptoir + face * 3.0))
	# la colonne de lumière (une seule : elle va à la porte du colis)
	_colonne = Node3D.new()
	_colonne.name = "Colonne_livraison"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.35
	cyl.bottom_radius = 0.6
	cyl.height = 60.0
	cyl.radial_segments = 12
	var mc := StandardMaterial3D.new()
	mc.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mc.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mc.albedo_color = Color(1.0, 0.85, 0.2, 0.35)
	mc.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mic := MeshInstance3D.new()
	mic.mesh = cyl
	mic.material_override = mc
	mic.position = Vector3(0, 30.0, 0)
	mic.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_colonne.add_child(mic)
	var tor := TorusMesh.new()
	tor.inner_radius = 1.3
	tor.outer_radius = 1.5
	var mt := MeshInstance3D.new()
	mt.mesh = tor
	mt.material_override = mc
	mt.position = Vector3(0, 0.1, 0)
	_colonne.add_child(mt)
	_colonne.visible = false
	add_child(_colonne)


func _dire(t: String, s: float = 5.0) -> void:
	chef.planete.dire(t, s)


## Où est une porte, en mots (la rue, le Cercle, le chemin de ronde, ou le quartier).
func ou(p: Vector3) -> String:
	var q := Vector2(p.x - ville.centre.x, p.z - ville.centre.z)
	var r: float = q.length()
	var a: float = atan2(q.y, q.x)
	for rue in ville.RUES:
		var d := Vector2(cos(float(rue[1])), sin(float(rue[1])))
		if q.dot(d) > 0.0 and absf(q.dot(Vector2(-d.y, d.x))) < 9.0:
			return {"sud": "rue du Sud", "est": "rue de l'Est", "ouest": "rue de l'Ouest", "nord": "rue du Nord"}.get(str(rue[0]), "dans une rue")
	if absf(r - ville.CERCLE) < 9.0:
		return "sur le Cercle"
	if absf(r - ville.RONDE) < 7.0:
		return "sur le chemin de ronde"
	var quartiers: Array = ["à l'est", "au sud-est", "au sud", "au sud-ouest", "à l'ouest", "au nord-ouest", "au nord", "au nord-est"]
	return "dans le quartier " + str(quartiers[int(round(wrapf(a, 0.0, TAU) / (TAU / 8.0))) % 8]).replace("à l'", "de l'").replace("au ", "du ")


func prendre() -> void:
	if not colis.is_empty():
		_dire("Tu as déjà un colis : pour %s, %s. Il reste %d secondes !" % [colis["nom"], colis["ou"], int(ceil(float(colis["limite"]) - float(colis["t"])))], 4.0)
		return
	# un habitant qui a sa maison (pas une boutique), à plus de 25 m du comptoir
	var choix: Array = []
	for id in chef.maisons_de:
		var porte: String = str(chef.maisons_de[id])
		if not porte.begins_with("porte_") or not ville.points.has(porte):
			continue
		var p: Vector3 = ville.points[porte]
		if p.distance_to(comptoir) > 25.0:
			choix.append([id, porte, p])
	if choix.is_empty():
		return
	var c: Array = choix[_rng.randi() % choix.size()]
	var p2: Vector3 = c[2]
	var h: Node = chef.by_id.get(str(c[0]))
	var nom: String = str((h.get("profile") as Dictionary).get("nom", "un voisin")) if h != null and h.get("profile") is Dictionary else "un voisin"
	var limite: float = ceil(p2.distance_to(comptoir) / 5.0 + 22.0)
	colis = {"qui": str(c[0]), "porte": str(c[1]), "pos": p2, "nom": nom, "ou": ou(p2), "t": 0.0, "limite": limite}
	_annonce = -1
	_colonne.global_position = Vector3(p2.x, ville.centre.y, p2.z)
	_colonne.visible = true
	main.sfx("ui_clic", comptoir, -2.0)
	var roq: Node = chef.by_id.get("roquet_lg")
	if roq != null and is_instance_valid(roq) and (roq as Node3D).global_position.distance_to(comptoir) < 6.0 and roq.has_method("say_bubble"):
		roq.say_bubble("Fonce ! Bip bip !", 3.0)
	_dire("Roquet te tend un colis : pour %s, %s. Une colonne de lumière marque la porte. Tu as %d secondes ! (Une trottinette, juste à côté, ça aide.)" % [nom, colis["ou"], int(limite)], 6.0)


func tick(delta: float, joueur: Vector3) -> void:
	if colis.is_empty():
		return
	colis["t"] = float(colis["t"]) + delta
	var reste: float = float(colis["limite"]) - float(colis["t"])
	var p: Vector3 = colis["pos"]
	if Vector2(joueur.x - p.x, joueur.z - p.z).length() < 3.2 and absf(joueur.y - p.y) < 3.0:
		_livrer(reste)
		return
	if reste <= 0.0:
		rates += 1
		serie = 0
		colis = {}
		_colonne.visible = false
		main.sfx("ui_erreur", joueur, -2.0)
		_dire("Trop tard ! Le colis repart au comptoir de Roquet. (On réessaie ?)", 4.0)
		return
	var palier: int = int(reste) / 10
	if palier != _annonce and int(reste) % 10 == 0 and reste < float(colis["limite"]) - 2.0:
		_annonce = palier
		_dire("Colis pour %s, %s : encore %d secondes." % [colis["nom"], colis["ou"], int(reste)], 2.5)


func _livrer(reste: float) -> void:
	var gain: int = 2
	if reste > float(colis["limite"]) * 0.4:
		gain += 2
	serie += 1
	if serie % 5 == 0:
		gain += 5
	livres += 1
	meilleure_serie = maxi(meilleure_serie, serie)
	var inv: Node = main.get("inventory_v28")
	if inv != null:
		inv.add("piece", gain)
	main.sfx("toc_porte", colis["pos"], 0.0)
	var h: Node = chef.by_id.get(str(colis["qui"]))
	if h != null and is_instance_valid(h) and (h as Node3D).global_position.distance_to(colis["pos"]) < 12.0 and h.has_method("say_bubble"):
		h.say_bubble("Mon colis ! Merci !", 3.0)
	var txt: String = "Livré ! %s ouvre : « Mon colis ! Merci, Sans-Poil ! » (+%d pièces, %d s d'avance)" % [colis["nom"], gain, int(reste)]
	if serie >= 2:
		txt += " Série : %d !" % serie
	if serie % 5 == 0:
		txt += " Roquet ajoute une prime de 5 pièces !"
	colis = {}
	_colonne.visible = false
	_dire(txt, 5.0)


func lacher() -> void:
	pass


func register_interactions(d: Node) -> void:
	if d == null:
		return
	var me = self
	d._interactions.append({"id": "lunegarde_livraisons", "pos": comptoir + Vector3(0, 1.1, 0) - ville.dir(ANGLE) * 1.0, "radius": 2.4,
		"text": "E : prendre un colis à livrer (Livraisons Éclair)", "vr": "Gâchette : prendre un colis à livrer",
		"call": func(): me.prendre(), "when": func(): return me.chef.planete.lieu == "ysmara" and not me.chef.porte()})


func trouvailles() -> Dictionary:
	return {"livraison_lunegarde": 1 if livres > 0 else 0, "dix_livraisons_lunegarde": 1 if livres >= 10 else 0}


func serialize() -> Dictionary:
	return {"livres": livres, "rates": rates, "meilleure_serie": meilleure_serie}


func load_data(d: Dictionary) -> void:
	livres = int(d.get("livres", 0))
	rates = int(d.get("rates", 0))
	meilleure_serie = int(d.get("meilleure_serie", 0))
	serie = 0
	colis = {}
	if _colonne != null:
		_colonne.visible = false
