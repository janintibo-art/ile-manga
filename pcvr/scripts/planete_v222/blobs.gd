extends Node3D
## V257 : les Blobs de Haute-Gelée — le chef d'orchestre de l'île qui flotte haut dans le ciel d'Ysmara, au-
## dessus du cratère des Arrivées. Il construit l'île (ile_blobs.gd), fait naître ses douze Dignitaires (un
## par image, pendant le voyage), tient leurs places, et le cercle de lumière : un téléporteur dans le
## cratère (un cercle de pierres pâles et de runes), qui monte à l'île, et son jumeau au bord de l'île, qui
## redescend. Pour l'instant, le cercle du cratère marche dès le début (pour visiter l'île) ; la quête du
## secret des Blobs (V259) le cachera derrière des indices dans les quatre villes.
## Les habitants vivent sous ce nœud : quand on rentre chez nous, ils s'endorment avec Ysmara.

const Ile = preload("res://scripts/planete_v222/ile_blobs.gd")
const HABITANTS := "res://scripts/pnj/blobs_habitants_v257.gd"
const PNJ := "res://scripts/pnj/pnj_blob_v257.gd"
const CERCLE_LOCAL := Vector3(-30.0, 0.0, -24.0)   # le cercle de lumière du cratère (par rapport au centre d'Ysmara)

var main: Node
var planete: Node
var ville: Node3D
var habitants: Array = []
var by_id: Dictionary = {}
var visite: bool = false             # monté sur l'île au moins une fois
var vue: bool = false                # remarqué l'île dans le ciel, d'en bas
var montees: int = 0
var cercle := Vector3.ZERO           # le cercle de lumière du cratère (monde, au sol)
var sur_ile: bool = false            # le joueur est là-haut (depuis la dernière montée)
var _sur := Vector3.INF              # le dernier endroit sûr de l'île
var _a_naitre: Array = []
var _claims: Dictionary = {}
var _runes: StandardMaterial3D
var _occupe: bool = false
var _t: float = 0.0
var _verif_t: float = 0.0
var _ms: float = 0.0


func setup(m: Node, p: Node) -> void:
	main = m
	planete = p
	name = "Blobs_v257"


## Construit l'île (une fois, en plusieurs appels : un morceau à chaque fois), le cercle du cratère, et
## prépare la naissance des habitants. Vrai quand tout est fini.
func construire(sol: Node, decor: Node) -> bool:
	if ville != null and ville.construite:
		return true
	var t0: int = Time.get_ticks_usec()
	if ville == null:
		ville = Ile.new()
		ville.name = "HauteGelee"
		add_child(ville)
	if not ville.construire_etape(sol):
		_ms += float(Time.get_ticks_usec() - t0) / 1000.0
		return false
	_cercle_cratere(sol)
	# rien ne pousse sur le cercle du cratère
	decor.zones_libres.append([Vector2(cercle.x, cercle.z), 12.0])
	# on entre chez chacun, et dans les quatre boutiques
	planete.noter_portes(ville, "azur", ville.portes_v257, "azur")
	if ResourceLoader.exists(HABITANTS) and ResourceLoader.exists(PNJ):
		_a_naitre = load(HABITANTS).all_profiles()
	_ms += float(Time.get_ticks_usec() - t0) / 1000.0
	var pire: Array = ["", 0.0]
	for e in ville.etapes_ms:
		if float(e[1]) > float(pire[1]):
			pire = e
	print("ILE_MANGA_V257: Haute-Gelée construite en %d ms (le plus long morceau : %s, %d ms)" % [int(_ms), str(pire[0]), int(pire[1])])
	return true


## Le cercle de lumière du cratère : des dalles pâles, un anneau de runes, cinq petites pierres levées.
func _cercle_cratere(sol: Node) -> void:
	cercle = Vector3(sol.centre.x + CERCLE_LOCAL.x, 0.0, sol.centre.z + CERCLE_LOCAL.z)
	cercle.y = sol.hauteur(cercle.x, cercle.z)
	var n := Node3D.new()
	n.name = "Cercle_cratere"
	add_child(n)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	var pierre := Color(0.86, 0.82, 0.9)
	st.set_color(pierre)
	preload("res://scripts/planete_v222/rover.gd").tube(st, Vector3(0, -0.6, 0), Vector3(0, 0.18, 0), 6.2, 6.0, 36)
	for i in range(36):
		var a0: float = TAU * i / 36.0
		var a1: float = TAU * (i + 1) / 36.0
		st.set_color(Color(0.92, 0.88, 0.95))
		st.add_vertex(Vector3(0, 0.19, 0))
		st.add_vertex(Vector3(cos(a1) * 6.0, 0.19, sin(a1) * 6.0))
		st.add_vertex(Vector3(cos(a0) * 6.0, 0.19, sin(a0) * 6.0))
	for k in range(5):
		var b: float = TAU * k / 5.0 + 0.3
		var p := Vector3(cos(b) * 5.3, 0.1, sin(b) * 5.3)
		st.set_color(pierre.darkened(0.1))
		preload("res://scripts/planete_v222/rover.gd").tube(st, p, p + Vector3(0, 2.2, 0), 0.35, 0.18, 6)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = preload("res://scripts/planete_v222/decor.gd")._mat(Color(1, 1, 1), 0.7)
	n.add_child(mi)
	# les runes (elles luisent, plus fort la nuit)
	_runes = StandardMaterial3D.new()
	_runes.albedo_color = Color(0.6, 0.95, 1.0)
	_runes.emission_enabled = true
	_runes.emission = Color(0.45, 0.9, 1.0)
	_runes.emission_energy_multiplier = 1.0
	_runes.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var sr := SurfaceTool.new()
	sr.begin(Mesh.PRIMITIVE_TRIANGLES)
	sr.set_normal(Vector3.UP)
	for r in [[3.9, 4.25], [1.7, 1.85]]:
		for i in range(40):
			var a0: float = TAU * i / 40.0
			var a1: float = TAU * (i + 1) / 40.0
			var p0 := Vector3(cos(a0) * r[0], 0.21, sin(a0) * r[0])
			var p1 := Vector3(cos(a1) * r[0], 0.21, sin(a1) * r[0])
			var q0 := Vector3(cos(a0) * r[1], 0.21, sin(a0) * r[1])
			var q1 := Vector3(cos(a1) * r[1], 0.21, sin(a1) * r[1])
			for v in [p0, q1, q0, p0, p1, q1]:
				sr.add_vertex(v)
	for k in range(5):
		var b2: float = TAU * k / 5.0 + 0.3
		var p2 := Vector3(cos(b2) * 5.3, 2.42, sin(b2) * 5.3)
		_bille(sr, p2, 0.26)
	var mr := MeshInstance3D.new()
	mr.mesh = sr.commit()
	mr.material_override = _runes
	mr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mr)
	n.position = cercle


func _bille(st: SurfaceTool, c: Vector3, r: float) -> void:
	preload("res://scripts/planete_v222/decor.gd")._boule(st, c, Vector3.ONE * r * 2.0, 8, Color(1, 1, 1))


## Un habitant naît à chaque appel (planete_v222 l'appelle à chaque image tant qu'il en reste).
func pas() -> void:
	if _a_naitre.is_empty() or ville == null:
		return
	var data: Dictionary = _a_naitre.pop_front()
	var P = load(PNJ)
	var home: String = str(data.get("maison", ""))
	var start: String = home if ville.points.has(home) else "place_0"
	var npc: Node3D = P.new()
	add_child(npc)
	npc.setup(main, data, ville.points, ville.graph, start)
	npc.setup_azur(self, data)
	var saved: Variant = main.pending_pnj_v31.get(str(data["id"]), {})
	if saved is Dictionary and not (saved as Dictionary).is_empty():
		npc.load_data(saved)
	main.npcs_v31.append(npc)
	habitants.append(npc)
	by_id[str(data["id"])] = npc
	if _a_naitre.is_empty():
		print("ILE_MANGA_V257: %d Dignitaires à Haute-Gelée" % habitants.size())


func tous_nes() -> void:
	while not _a_naitre.is_empty():
		pas()


func en_attente() -> int:
	return _a_naitre.size()


# =================================================================== ce que les habitants demandent

func spot(nom: String) -> Dictionary:
	if ville != null and (ville.spots as Dictionary).has(nom):
		return ville.spots[nom]
	return {}


func spot_free(nom: String, who: Node) -> bool:
	var c: Variant = _claims.get(nom, null)
	return c == null or c == who or not is_instance_valid(c)


func claim_spot(nom: String, who: Node) -> void:
	_claims[nom] = who


func release_spot(nom: String, who: Node) -> void:
	if _claims.get(nom, null) == who:
		_claims.erase(nom)


func concert_on() -> bool:
	return false


func hour() -> float:
	var tp: Node = main.get("temps_v56")
	return float(tp.hour) if tp != null else 10.0


func contains(p: Vector3) -> bool:
	return ville != null and ville.contains(p)


func place_name(p: Vector3) -> String:
	if ville != null:
		match ville.zone_at(p):
			"hg_place":
				return "Haute-Gelée, la place de la Grande Gelée"
			"hg_palais":
				return "Haute-Gelée, devant le palais du roi Gloup XIV"
			"hg_teleporteur":
				return "Haute-Gelée, le cercle de lumière"
	return "Haute-Gelée, l'île des Blobs"


# =================================================================== le cercle de lumière

func register_interactions(d: Node) -> void:
	if d == null:
		return
	var me = self
	d._interactions.append({"id": "blobs_monter", "pos": cercle + Vector3.UP * 0.6, "radius": 4.2,
		"text": "E : entrer dans le cercle de lumière", "vr": "Gâchette : entrer dans le cercle de lumière",
		"call": func(): me.monter(), "when": func(): return me.planete.lieu == "ysmara" and not me._occupe})
	d._interactions.append({"id": "blobs_descendre", "pos": (ville.objets["teleporteur"] as Vector3) + Vector3.UP * 0.4, "radius": 4.6,
		"text": "E : redescendre sur Ysmara (le cercle de lumière)", "vr": "Gâchette : redescendre sur Ysmara",
		"call": func(): me.descendre(), "when": func(): return me.planete.lieu == "ysmara" and not me._occupe})
	d._interactions.append({"id": "blobs_grille", "pos": ville.objets["grille"], "radius": 3.6,
		"text": "E : la grille du palais", "vr": "Gâchette : la grille du palais",
		"call": func(): me.grille(), "when": func(): return me.planete.lieu == "ysmara"})
	d._interactions.append({"id": "blobs_statue", "pos": ville.objets["statue"], "radius": 9.5,
		"text": "E : lire la plaque de la statue", "vr": "Gâchette : lire la plaque de la statue",
		"call": func(): me.planete.dire("« Sa Majesté Gloup XIV, qui règne sur Haute-Gelée. Et un peu au-delà. » Sous la plaque, en tout petit : « Et au-dessus de lui, ceux qui voient. »", 8.0),
		"when": func(): return me.planete.lieu == "ysmara"})
	var vues: Array = [
		"Dans la longue-vue : Pogo-les-Glaces, au nord, sur la banquise. On voit la place, le Petit Soleil, et même ce qu'on mange au Four du Dégel. Un peu trop bien.",
		"Dans la longue-vue : Mycélia, à l'ouest, dans la jungle lumineuse. Les Nyctals dorment encore. Quelqu'un a noté l'heure de leur réveil au crayon, sur le bord de la lunette.",
		"Dans la longue-vue : Vertige, à l'est, au bord du Grand Gouffre, et Grouillebourg, au sud, dans le désert. La lunette est réglée exactement sur leurs places. Elle n'a pas bougé depuis longtemps.",
	]
	for i in range(3):
		var idx: int = i
		d._interactions.append({"id": "blobs_longue_vue_%d" % i, "pos": (ville.objets["belvedere_%d" % (i + 1)] as Vector3) + Vector3.UP * 1.0, "radius": 3.2,
			"text": "E : regarder dans la longue-vue", "vr": "Gâchette : regarder dans la longue-vue",
			"call": func(): me.planete.dire(vues[idx], 8.0), "when": func(): return me.planete.lieu == "ysmara"})


## On monte à l'île : un éclair de lumière, et l'on est au bord de Haute-Gelée, au cercle jumeau.
func monter() -> void:
	if _occupe or ville == null:
		return
	montees += 1
	await _sauter(ville.arrivee, Vector3(0, 0, -1))
	sur_ile = true
	_sur = ville.arrivee
	if not visite:
		visite = true
		planete.dire("Le cercle de lumière t'a soulevé… Tu es sur l'île qui flotte au-dessus du cratère : Haute-Gelée, la ville des Blobs. Des Dignitaires brillants comme des bonbons te regardent arriver, l'air de quelqu'un qui savait que tu viendrais.", 10.0)


## On redescend : on se retrouve au cercle du cratère.
func descendre() -> void:
	if _occupe:
		return
	sur_ile = false
	_sur = Vector3.INF
	await _sauter(cercle + Vector3(0, 0.35, 7.5), Vector3(0, 0, 1))
	sur_ile = false
	_sur = Vector3.INF


func _sauter(vers: Vector3, face: Vector3) -> void:
	_occupe = true
	if main != null and main.has_method("sfx"):
		main.sfx("teleporteur", main._player_pos_v27(), 0.0)
	var d: Node = main.get("donjon_v35") if main != null else null
	var fondu: bool = d != null and d.has_method("_fade_to") and is_inside_tree()
	if fondu:
		await d._fade_to(1.0, 0.3)
	main.place_player_v35(vers, face)
	if main.has_method("sfx"):
		main.sfx("rayon_montee", vers, -4.0)
	if fondu:
		await d._fade_to(0.0, 0.45)
	_occupe = false


func grille() -> void:
	var gardes: int = 0
	for id in ["flan", "mousse", "gelbert"]:
		var g: Node = by_id.get(id)
		if g != null and is_instance_valid(g) and (g as Node3D).global_position.distance_to(ville.grille) < 14.0:
			gardes += 1
	if gardes > 0:
		planete.dire("La grille d'or est fermée. « Le palais n'est pas ouvert aux visiteurs, ordre de Sa Majesté », dit un garde sans bouger un seul poil de son bonnet.", 7.0)
	else:
		planete.dire("La grille d'or est fermée à clé. Derrière, la cour, le grand escalier, la porte du palais. Pas un bruit. Juste, très loin dessous, comme un bourdonnement.", 7.0)


# =================================================================== chaque image

## Le joueur a-t-il remarqué l'île dans le ciel ? Est-il là-haut ? Est-il tombé ?
func tick(delta: float, joueur: Vector3) -> void:
	if ville == null:
		return
	_t += delta
	ville.tick(delta)
	if _runes != null:
		_runes.emission_energy_multiplier = 0.9 + sin(_t * 1.6) * 0.25
	_verif_t += delta
	if _verif_t < 0.25 or _occupe:
		return
	_verif_t = 0.0
	var dedans: bool = ville.contains(joueur)
	if dedans:
		sur_ile = true
		var q := Vector2(joueur.x - ville.centre.x, joueur.z - ville.centre.z)
		if absf(joueur.y - ville.centre.y) < 1.6 and q.length() < Ile.bord(atan2(q.y, q.x)) - 6.0:
			_sur = joueur
	elif sur_ile and _sur != Vector3.INF:
		# tombé de l'île (ou passé par-dessus la balustrade) : un nuage le rattrape
		var q2 := Vector2(joueur.x - ville.centre.x, joueur.z - ville.centre.z)
		if joueur.y < ville.centre.y - 25.0 and q2.length() < Ile.RAYON + 400.0:
			main.place_player_v35(_sur, Vector3(0, 0, -1))
			planete.dire("Un nuage t'a rattrapé et t'a reposé sur l'île, tout doucement. Les nuages de Haute-Gelée sont très bien élevés.", 6.0)
		elif joueur.y < ville.centre.y - 25.0 or q2.length() > Ile.RAYON + 400.0:
			sur_ile = false
	if not vue and not dedans and Vector2(joueur.x - ville.centre.x, joueur.z - ville.centre.z).length() < 700.0 and joueur.y < ville.centre.y - 200.0:
		vue = true
		planete.dire("Lève les yeux : au-dessus du cratère, une île flotte dans le ciel, des cascades tombent de ses bords et se perdent en nuages. Personne, sur Ysmara, ne sait comment on y monte.", 9.0)


func regler_nuit(n: float) -> void:
	if ville != null:
		ville.regler_nuit(n)


func trouvailles() -> Dictionary:
	return {"haute_gelee": 1 if visite else 0}


func serialize() -> Dictionary:
	return {"visite": visite, "vue": vue, "montees": montees}


func load_data(d: Dictionary) -> void:
	visite = bool(d.get("visite", false))
	vue = bool(d.get("vue", false))
	montees = int(d.get("montees", 0))
