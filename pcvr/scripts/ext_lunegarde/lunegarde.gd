extends Node3D
## Extension « Lunegarde, la cité des hommes-loups » : le chef d'orchestre (comme les Trognes, les Blobs…).
## planete_v222 le crée et l'appelle : construire (la ville, en plusieurs images), pas / tous_nes (les
## habitants, un par image), tick, regler_nuit, register_interactions, trouvailles, serialize / load_data ;
## et, quand il nous porte (la cabine de l'Ascenseur, une trottinette, un skate) : porte(), ride_tick,
## descendre (E), lacher (on est envoyé ailleurs).
## Il fait :
##  - la ville (ile_lunegarde.gd) et ses portes : on entre dans toutes les maisons (maisons_v81, chacune selon
##    sa sorte : à colombages, tour, maison de pierre, conteneurs…) et dans les dix boutiques (boutiques_v170) ;
##  - les dix-sept hommes-loups de la Meute (lunegarde_habitants.gd, pnj_loup_lunegarde.gd), chacun sa maison ;
##  - l'Ascenseur à chaînes : une cabine qui monte et descend le long du pylône (on l'appelle, on monte, elle
##    glisse 300 m en 18 s, on voit tout) ;
##  - les filets de la Garde : qui tombe de l'île est rattrapé et reposé sur la Lisière (sauf en parachute) ;
##  - le Cor de la Lune (au pied de l'Horloge) : on souffle, toute la Meute hurle ; et à minuit, la ville
##    hurle d'elle-même ;
##  - les engins (engins_lunegarde.gd : trottinettes et skates) et les objets de la ville (objets_lunegarde.gd).
## Les habitants vivent sous ce nœud : quand on rentre chez nous, ils s'endorment avec Ysmara.

const Ville = preload("res://scripts/ext_lunegarde/ile_lunegarde.gd")
const Kit = preload("res://scripts/ext_lunegarde/kit_lunegarde.gd")
const Porteur = preload("res://scripts/ext_lunegarde/porteur_lunegarde.gd")
const Engins = preload("res://scripts/ext_lunegarde/engins_lunegarde.gd")
const Objets = preload("res://scripts/ext_lunegarde/objets_lunegarde.gd")
const Courses = preload("res://scripts/ext_lunegarde/courses_lunegarde.gd")      # (v2)
const Livraisons = preload("res://scripts/ext_lunegarde/livraisons_lunegarde.gd")  # (v2)
const HABITANTS := "res://scripts/pnj/lunegarde_habitants.gd"
const PNJ := "res://scripts/pnj/pnj_loup_lunegarde.gd"

## L'intérieur de chaque sorte de maison (maisons_pieces_v81.STYLES) : deux au choix, selon la parcelle.
const STYLES := {"colombage": ["montjoie", "sombreval"], "haute": ["arcanelle", "perchee"], "tour": ["nain", "astralys"],
	"pierre": ["braise", "strates"], "conteneur": ["boucan_conteneur", "cliquetis"]}
const DUREE_ASCENSEUR := 18.0

var main: Node
var planete: Node
var ville: Node3D
var engins: Node3D
var objets: Node3D
var courses: Node3D                      # (v2) les Courses de la Rampe
var livraisons: Node3D                   # (v2) les Livraisons Éclair de Roquet
var habitants: Array = []
var by_id: Dictionary = {}
var maisons_de: Dictionary = {}          # id d'habitant -> nom de sa porte
var visite: bool = false
var hurlements: int = 0                  # combien de fois on a sonné le Cor
var ascenseur_pris: int = 0
var rattrape: int = 0                    # combien de fois les filets de la Garde nous ont rattrapé
var cabine: Node3D
var cabine_haut: bool = true             # où attend la cabine
var dans_cabine: bool = false
var _cab: Dictionary = {}                # le trajet en cours : {t, de, a, avec_nous}
var _cab_bas := Vector3.ZERO
var _cab_haut := Vector3.ZERO
var _a_naitre: Array = []
var _profils: Array = []
var _fin: int = 0                        # (v2) la fin de la construction, un morceau par image
var _claims: Dictionary = {}
var _data: Dictionary = {}
var _ms: float = 0.0
var _sur := Vector3.ZERO                 # le dernier endroit sûr sur l'île
var _sur_t: float = 0.0
var _sur_age: float = 999.0              # depuis quand on a quitté l'île (s)
var _visite_t: float = 0.0
var _minuit_jour: int = -1
var _hurle_t: float = -1.0


func setup(m: Node, p: Node) -> void:
	main = m
	planete = p
	name = "Lunegarde"


## Construit la ville (une fois, en plusieurs appels : un morceau à chaque fois) et prépare la naissance des
## habitants. Vrai quand tout est fini.
func construire(sol: Node, decor: Node) -> bool:
	if ville != null and ville.construite and _fin >= 6:
		return true
	var t0: int = Time.get_ticks_usec()
	if ville == null:
		ville = Ville.new()
		ville.name = "Ile_Lunegarde"
		add_child(ville)
	# (plusieurs petits morceaux par image tant qu'ils sont courts : le saut vers Ysmara n'en dure pas plus)
	if not ville.construite:
		while not ville.construire_etape(sol):
			if Time.get_ticks_usec() - t0 > 4000:
				_ms += float(Time.get_ticks_usec() - t0) / 1000.0
				return false
		_ms += float(Time.get_ticks_usec() - t0) / 1000.0
		return false
	# (v2) le reste, un morceau par image : les maisons et les portes, la cabine, les engins, les objets, les
	# courses, les livraisons
	match _fin:
		0:
			# (rien ne pousse autour du pied du pylône)
			if decor != null and decor.get("zones_libres") != null:
				decor.zones_libres.append([Vector2(ville.bas_pylone.x, ville.bas_pylone.z), 12.0])
			_profils = []
			if ResourceLoader.exists(HABITANTS) and ResourceLoader.exists(PNJ):
				_profils = load(HABITANTS).all_profiles()
			_donner_maisons(_profils)
			_noter_portes()
			_cabine()
		1:
			engins = Engins.new()
			engins.name = "Engins_Lunegarde"
			add_child(engins)
			engins.setup(main, self)
		2:
			objets = Objets.new()
			objets.name = "Objets_Lunegarde"
			add_child(objets)
			objets.setup(main, self)
		3:
			courses = Courses.new()
			add_child(courses)
			courses.setup(main, self)
		4:
			livraisons = Livraisons.new()
			add_child(livraisons)
			livraisons.setup(main, self)
		5:
			_a_naitre = _profils
			load_data(_data)
			_sur = ville.objets["gare"] + Vector3(0, 0.1, -3.0)
	_fin += 1
	_ms += float(Time.get_ticks_usec() - t0) / 1000.0
	if _fin < 6:
		return false
	print("ILE_MANGA_LUNEGARDE: Lunegarde construite en %d ms (%d bâtisses)" % [int(_ms), ville.maisons.size()])
	return true


## Chacun sa maison (« maison » : « auto ») : les marchands vivent au-dessus de leur boutique ; les autres dans
## une maison de la ville, prises une sur trois (toujours les mêmes : la ville est toujours la même).
func _donner_maisons(profils: Array) -> void:
	var libres: Array = []
	var boutiques: Dictionary = {}
	for m in ville.maisons:
		if str(m["proprio"]) != "":
			boutiques[str(m["proprio"])] = str(m["nom"])
		else:
			libres.append(str(m["nom"]))
	var k: int = 0
	for p in profils:
		var id: String = str(p["id"])
		var porte: String
		if boutiques.has(id):
			porte = boutiques[id]
		else:
			porte = libres[(k * 3 + 1) % libres.size()]
			k += 1
		p["maison"] = porte
		maisons_de[id] = porte


## Les portes : on entre dans toutes les maisons (maisons_v81) et dans les boutiques (boutiques_v170).
func _noter_portes() -> void:
	var KitV = load("res://scripts/azur_kit_v56.gd")
	var B170 = load("res://scripts/boutiques_v170.gd")
	var habitant_de: Dictionary = {}
	for id in maisons_de:
		habitant_de[maisons_de[id]] = id
	for m in ville.maisons:
		var nom: String = str(m["nom"])
		if not (ville.points as Dictionary).has(nom):
			continue
		var door: Vector3 = ville.points[nom]
		var out: Vector3 = (m["face"] as Vector3)
		out.y = 0.0
		out = out.normalized()
		if str(m["proprio"]) != "":
			var style_b: String = "cliquetis" if str(m["genre"]) == "atelier" else "montjoie"
			if B170.porte(door, out, style_b, str(m["metier"]), str(m["proprio"]), str(m["entrer"]), str(m["enseigne"])):
				(KitV.PORTES_V81[KitV.PORTES_V81.size() - 1] as Dictionary)["ysmara"] = true
				(KitV.PORTES_V81[KitV.PORTES_V81.size() - 1] as Dictionary)["lunegarde"] = true
			continue
		var choix: Array = STYLES.get(str(m["genre"]), ["montjoie"])
		var n: int = int(nom.trim_prefix("porte_lg_")) if nom.begins_with("porte_lg_") else 0
		var style: String = str(choix[n % choix.size()])
		var w: float = clampf(float(m["w"]) - 1.4, 6.2, 8.6)
		var d: float = clampf(float(m["d"]) - 0.8, 5.8, 7.8)
		KitV.PORTES_V81.append({"door": door, "out": out, "w": w, "d": d, "style": style, "floors": 1,
			"owner": habitant_de.get(nom, ""), "ysmara": true, "lunegarde": true, "lg_genre": str(m["genre"])})


# =================================================================== l'Ascenseur à chaînes

## La cabine : un plancher, quatre montants, un toit, des barreaux, des filets de néon ; elle pend aux chaînes.
func _cabine() -> void:
	var py: Vector3 = ville.haut_pylone
	_cab_haut = Vector3(py.x, ville.centre.y, py.z + 4.0)
	_cab_bas = Vector3(py.x, ville.bas_pylone.y + 0.3, py.z + 4.0)
	cabine = Node3D.new()
	cabine.name = "Cabine_ascenseur"
	add_child(cabine)
	var mats: Dictionary = {"metal": Kit.triplanaire("boucan/metal_rivete.png", 0.55, 0.5, 0.6), "neon": Kit.neon(), "bois": Kit.triplanaire("montjoie/bois_planches.png", 0.6, 0.85)}
	var st_m := SurfaceTool.new()
	st_m.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_n := SurfaceTool.new()
	st_n.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_b := SurfaceTool.new()
	st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
	var I := Basis.IDENTITY
	Kit.boite(st_b, Vector3(0, 0.05, 0), Vector3(2.6, 0.1, 2.6), I, Color(0.6, 0.45, 0.3))
	Kit.boite(st_m, Vector3(0, -0.1, 0), Vector3(2.7, 0.2, 2.7), I, Color(0.4, 0.4, 0.44))
	Kit.boite(st_m, Vector3(0, 2.55, 0), Vector3(2.8, 0.14, 2.8), I, Color(0.4, 0.4, 0.44))
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			Kit.boite(st_m, Vector3(sx * 1.3, 1.25, sz * 1.3), Vector3(0.1, 2.5, 0.1), I, Color(0.3, 0.3, 0.33))
	# les barreaux (à l'est et à l'ouest ; au nord, le quai d'en haut ; au sud, la gare d'en bas : ouverts)
	for side in [[Vector3(1, 0, 0), Vector3(0, 0, 1)], [Vector3(-1, 0, 0), Vector3(0, 0, 1)]]:
		var n: Vector3 = side[0]
		var t: Vector3 = side[1]
		Kit.boite(st_m, n * 1.3 + Vector3(0, 1.05, 0), (t * 2.6 + Vector3(0, 0.06, 0) + n.abs() * 0.06), I, Color(0.3, 0.3, 0.33))
		for k in range(9):
			Kit.boite(st_m, n * 1.3 + t * (-1.2 + k * 0.3) + Vector3(0, 1.25, 0), Vector3(0.04, 2.5, 0.04), I, Color(0.3, 0.3, 0.33))
		Kit.boite(st_n, n * 1.33 + Vector3(0, 2.45, 0), t * 2.6 + Vector3(0, 0.05, 0) + n.abs() * 0.05, I, Color(0.2, 1.0, 0.85))
	# les deux attaches des chaînes, sur le toit
	for sx2 in [-1.0, 1.0]:
		Kit.tube(st_m, Vector3(sx2 * 0.9, 2.6, -1.0), Vector3(sx2 * 0.9, 3.4, -1.0), 0.08, 0.08, Color(0.5, 0.5, 0.55), 6)
	var lampe_c := OmniLight3D.new()
	lampe_c.light_color = Color(0.4, 1.0, 0.9)
	lampe_c.omni_range = 6.0
	lampe_c.light_energy = 0.8
	lampe_c.position = Vector3(0, 2.2, 0)
	cabine.add_child(lampe_c)
	for e in [[st_m, "metal"], [st_n, "neon"], [st_b, "bois"]]:
		var mi := MeshInstance3D.new()
		mi.mesh = (e[0] as SurfaceTool).commit()
		mi.material_override = mats[e[1]]
		mi.set_meta("portee_libre", true)
		cabine.add_child(mi)
	# le plancher porte qui s'y tient (et la cabine ne laisse pas tomber)
	var corps := AnimatableBody3D.new()
	corps.sync_to_physics = false
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(2.6, 0.2, 2.6)
	cs.shape = bx
	cs.position = Vector3(0, 0.0, 0)
	corps.add_child(cs)
	cabine.add_child(corps)
	cabine.global_transform = Transform3D(Basis.IDENTITY, _cab_haut if cabine_haut else _cab_bas)


func cabine_ici(p: Vector3) -> String:
	if not _cab.is_empty():
		return ""
	var c: Vector3 = cabine.global_position
	if Vector2(p.x - c.x, p.z - c.z).length() < 1.6 and absf(p.y - c.y) < 2.0:
		return "dedans"
	return ""


## Appeler la cabine (elle vient vers nous, vide) ou partir avec (on est dedans).
func appeler_ou_partir(haut: bool) -> void:
	if not _cab.is_empty():
		return
	var p: Vector3 = main._player_pos_v27() if main.has_method("_player_pos_v27") else Vector3.ZERO
	if cabine_haut != haut:
		# la cabine est à l'autre bout : elle vient
		_cab = {"t": 0.0, "de": cabine.global_position, "a": _cab_haut if haut else _cab_bas, "avec": false}
		main.sfx("monte_charge", p, -4.0)
		planete.dire("Manivelle actionne le levier : la cabine arrive. (Il lui faut un moment : trois cents mètres de chaîne.)" if not haut else "La cabine remonte vers le quai…", 5.0)
		return
	# on monte dedans, elle part
	dans_cabine = true
	_cab = {"t": 0.0, "de": cabine.global_position, "a": _cab_bas if haut else _cab_haut, "avec": true}
	ascenseur_pris += 1
	main.sfx("ding_ascenseur", p, -2.0)
	main.sfx("chaines", p, -6.0)
	var inv: Node = main.get("inventory_v28")
	if inv != null and bool(inv.get("opened")):
		inv.close()
	planete.dire("L'Ascenseur à chaînes descend vers Ysmara… Regarde autour de toi !" if haut else "L'Ascenseur à chaînes monte vers Lunegarde, la cité de la Meute…", 5.0)


func _cabine_tick(delta: float) -> void:
	if _cab.is_empty():
		return
	_cab["t"] = float(_cab["t"]) + delta
	var u: float = clampf(float(_cab["t"]) / DUREE_ASCENSEUR, 0.0, 1.0)
	var e: float = u * u * (3.0 - 2.0 * u)
	var de: Vector3 = _cab["de"]
	var a: Vector3 = _cab["a"]
	cabine.global_position = de.lerp(a, e) + Vector3(sin(float(_cab["t"]) * 1.3) * 0.04 * sin(u * PI), 0, 0)
	if u >= 1.0:
		cabine.global_position = a
		cabine_haut = a.is_equal_approx(_cab_haut)
		var avec: bool = bool(_cab["avec"])
		_cab = {}
		main.sfx("ding_ascenseur", a, -2.0)
		if avec:
			dans_cabine = false
			Porteur.lacher(main)
			# on sort de la cabine, sur le quai (vers le nord en haut, vers le sud en bas)
			var sortie: Vector3 = a + (Vector3(0, 0, -2.6) if cabine_haut else Vector3(0, 0, 3.2)) + Vector3(0, 0.15, 0)
			main.place_player_v35(sortie, Vector3(0, 0, -1) if cabine_haut else Vector3(0, 0, 1))
			if cabine_haut:
				_sur = sortie
				planete.dire("Bienvenue à Lunegarde ! (la porte sud de la ville est au bout de la passerelle)" if not visite else "Lunegarde.", 4.0)


# =================================================================== ce qui nous porte

func porte() -> bool:
	return dans_cabine or (engins != null and engins.conduit)


func ride_tick(delta: float) -> void:
	if dans_cabine:
		_cabine_tick(delta)
		if dans_cabine:
			Porteur.placer(main, cabine.global_position + Vector3(0, 0.1, 0), cabine.global_transform.basis.z * -1.0, "v28/idle")
		return
	if engins != null and engins.conduit:
		engins.ride_tick(delta)


## E (à l'écran) : descendre de l'engin.
func descendre() -> void:
	if engins != null and engins.conduit:
		engins.descendre()


## On est envoyé ailleurs (téléportation, réveil, chargement) : on lâche l'engin ; la cabine finit seule.
func lacher() -> void:
	if engins != null and engins.conduit:
		engins.lacher()
	if courses != null:
		courses.lacher()
	if dans_cabine:
		dans_cabine = false
		if not _cab.is_empty():
			_cab["avec"] = false
		Porteur.lacher(main)


# =================================================================== ce que les habitants demandent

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
	var saved: Variant = main.pending_pnj_v31.get(str(data["id"]), {}) if main.get("pending_pnj_v31") != null else {}
	if saved is Dictionary and not (saved as Dictionary).is_empty():
		npc.load_data(saved)
	if main.get("npcs_v31") != null:
		main.npcs_v31.append(npc)
	habitants.append(npc)
	by_id[str(data["id"])] = npc
	if _a_naitre.is_empty():
		print("ILE_MANGA_LUNEGARDE: %d hommes-loups à Lunegarde" % habitants.size())


func tous_nes() -> void:
	while not _a_naitre.is_empty():
		pas()


func en_attente() -> int:
	return _a_naitre.size()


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
	var tp: Node = main.get("temps_v56") if main != null else null
	return float(tp.hour) if tp != null else 10.0


func contains(p: Vector3) -> bool:
	return ville != null and ville.contains(p)


func place_name(p: Vector3) -> String:
	if ville == null:
		return "Lunegarde"
	match ville.zone_at(p):
		"lg_place":
			return "Lunegarde, la Place de la Lune"
		"lg_marche":
			return "Lunegarde, le Marché de la Pleine Lune"
		"lg_rampe":
			return "Lunegarde, la Rampe"
		"lg_donjon":
			return "Lunegarde, au pied du Donjon du Croc"
		"lg_lisiere":
			return "Lunegarde, la Lisière"
	return "Lunegarde, la cité de la Meute"


# =================================================================== les interactions

func register_interactions(d: Node) -> void:
	if d == null or ville == null:
		return
	var me = self
	d._interactions.append({"id": "lunegarde_ascenseur_haut", "pos": _cab_haut + Vector3(0, 1.0, -1.0), "radius": 3.2,
		"text": "E : prendre l'Ascenseur (descendre)", "vr": "Gâchette : prendre l'Ascenseur",
		"call": func(): me.appeler_ou_partir(true), "when": func(): return me.planete.lieu == "ysmara" and not me.porte() and me._cab.is_empty() and me.cabine_haut})
	d._interactions.append({"id": "lunegarde_ascenseur_appel_haut", "pos": _cab_haut + Vector3(0, 1.0, -1.0), "radius": 3.2,
		"text": "E : appeler la cabine", "vr": "Gâchette : appeler la cabine",
		"call": func(): me.appeler_ou_partir(true), "when": func(): return me.planete.lieu == "ysmara" and not me.porte() and me._cab.is_empty() and not me.cabine_haut})
	d._interactions.append({"id": "lunegarde_ascenseur_bas", "pos": _cab_bas + Vector3(0, 1.0, 1.0), "radius": 3.4,
		"text": "E : prendre l'Ascenseur (monter à Lunegarde)", "vr": "Gâchette : monter à Lunegarde",
		"call": func(): me.appeler_ou_partir(false), "when": func(): return me.planete.lieu == "ysmara" and not me.porte() and me._cab.is_empty() and not me.cabine_haut})
	d._interactions.append({"id": "lunegarde_ascenseur_appel_bas", "pos": _cab_bas + Vector3(0, 1.0, 1.0), "radius": 3.4,
		"text": "E : appeler la cabine (Lunegarde, la cité flottante)", "vr": "Gâchette : appeler la cabine",
		"call": func(): me.appeler_ou_partir(false), "when": func(): return me.planete.lieu == "ysmara" and not me.porte() and me._cab.is_empty() and me.cabine_haut})
	# le Cor de la Lune, au pied de l'Horloge
	var cor: Vector3 = ville.objets.get("horloge", ville.centre) + Vector3(0, 1.2, 3.4)
	d._interactions.append({"id": "lunegarde_cor", "pos": cor, "radius": 2.6,
		"text": "E : souffler dans le Cor de la Lune", "vr": "Gâchette : souffler dans le Cor",
		"call": func(): me.hurler(true), "when": func(): return me.planete.lieu == "ysmara" and not me.porte()})
	if engins != null:
		engins.register_interactions(d)
	if objets != null:
		objets.register_interactions(d)
	if courses != null:
		courses.register_interactions(d)
	if livraisons != null:
		livraisons.register_interactions(d)


## Toute la Meute hurle (le Cor, minuit, une grande victoire sur la Rampe).
func hurler(par_nous: bool) -> void:
	if _hurle_t > 0.0:
		return
	_hurle_t = 6.0
	var p: Vector3 = main._player_pos_v27() if main.has_method("_player_pos_v27") else ville.centre
	if par_nous:
		hurlements += 1
		main.sfx("corne_brume", ville.objets.get("horloge", ville.centre), 2.0)
	main.sfx("loup_hurle", ville.centre + Vector3(0, 10, 0), 0.0)
	var n: int = 0
	for h in habitants:
		if not is_instance_valid(h) or not (h as Node3D).visible:
			continue
		if (h as Node3D).global_position.distance_to(p) > 160.0:
			continue
		n += 1
		if h.has_method("say_bubble"):
			h.say_bubble(["Ahouuuuuu !", "Ahouuu-ouuu !", "Aaaahouuuuuh !", "Ouuuuuh !"][n % 4], 4.0)
		if h.has_method("_play") and h.get("anim") != null and (h.anim as AnimationPlayer).has_animation("v102/etirer"):
			h._play("v102/etirer", 0.3)
	if par_nous:
		var txt: String = "Tu souffles dans le Cor de la Lune. Un long son grave roule sur les toits… et toute la Meute lève le museau : AHOUUUUU !"
		if hurlements == 1:
			txt += " Hurlevent sourit : « Bien soufflé, Sans-Poil. »"
		planete.dire(txt, 7.0)
	if n > 0:
		get_tree().create_timer(1.2).timeout.connect(func(): if is_instance_valid(self): main.sfx("loup_hurle", ville.centre + Vector3(30, 6, 20), -4.0))
		get_tree().create_timer(2.1).timeout.connect(func(): if is_instance_valid(self): main.sfx("loup_hurle", ville.centre + Vector3(-25, 6, -30), -6.0))


func trouvailles() -> Dictionary:
	var t: Dictionary = {"lunegarde": 1 if visite else 0, "cor_lune": 1 if hurlements > 0 else 0, "ascenseur_lunegarde": 1 if ascenseur_pris > 0 else 0}
	if engins != null:
		t.merge(engins.trouvailles())
	if objets != null:
		t.merge(objets.trouvailles())
	if courses != null:
		t.merge(courses.trouvailles())
	if livraisons != null:
		t.merge(livraisons.trouvailles())
	return t


# =================================================================== chaque image

func tick(delta: float, joueur: Vector3) -> void:
	if ville == null or not ville.construite:
		return
	ville.tick(delta, hour())
	if _hurle_t > 0.0:
		_hurle_t -= delta
	if not dans_cabine:
		_cabine_tick(delta)
	if engins != null:
		engins.tick(delta, joueur)
	if objets != null:
		objets.tick(delta, joueur)
	if courses != null:
		courses.tick(delta, joueur)
	if livraisons != null:
		livraisons.tick(delta, joueur)
	# minuit : la ville hurle d'elle-même (si l'on est là pour l'entendre)
	var h: float = hour()
	var tp: Node = main.get("temps_v56")
	var jour: int = int(tp.get("day")) if tp != null and tp.get("day") != null else 0
	if h < 0.1 and _minuit_jour != jour and ville.contains(joueur):
		_minuit_jour = jour
		hurler(false)
		planete.dire("Minuit à l'Horloge-Lune : de toutes les fenêtres, de toutes les rues, la Meute hurle à la lune.", 6.0)
	_filets(delta, joueur)
	if visite:
		return
	_visite_t += delta
	if _visite_t > 0.5:
		_visite_t = 0.0
		if ville.contains(joueur) and Vector2(joueur.x - ville.centre.x, joueur.z - ville.centre.z).length() < Ville.REMPART:
			visite = true
			planete.dire("Lunegarde, la cité de la Meute : des remparts, des colombages… et des néons partout. Les hommes-loups te regardent passer, la queue qui remue.", 9.0)


## Les filets de la Garde : on était sur l'île, on tombe (pas en parachute, pas dans la cabine) : on est reposé
## au dernier endroit sûr.
func _filets(delta: float, joueur: Vector3) -> void:
	if porte():
		return
	_sur_t += delta
	if _sur_t > 0.5:
		_sur_t = 0.0
		if ville.sur_sol(joueur):
			_sur = joueur + Vector3(0, 0.1, 0)
			_sur_age = 0.0
	_sur_age += delta
	if _sur_age > 30.0:
		return
	if joueur.y < ville.centre.y - 25.0 and joueur.y > ville.centre.y - Ville.ALT + 20.0:
		var h: Node = main.get("hero_v28")
		if h != null and str(h.get("state")) == "parachute":
			_sur_age = 999.0
			return
		_sur_age = 999.0
		rattrape += 1
		main.place_player_v35(_sur, (ville.centre - _sur).normalized())
		main.sfx("tyrolienne", _sur, -4.0)
		planete.dire("Les filets de la Garde, tendus sous le bord de l'île, te rattrapent… et deux gardes te remontent sur la Lisière en grognant.", 6.0)


func regler_nuit(n: float) -> void:
	if ville != null:
		ville.regler_nuit(n)
	if engins != null:
		engins.regler_nuit(n)


# =================================================================== la sauvegarde

func serialize() -> Dictionary:
	var d: Dictionary = {"visite": visite, "hurlements": hurlements, "ascenseur": ascenseur_pris, "rattrape": rattrape, "cabine_haut": cabine_haut}
	if engins != null:
		d["engins"] = engins.serialize()
	elif _data.has("engins"):
		d["engins"] = _data["engins"]
	if objets != null:
		d["objets"] = objets.serialize()
	elif _data.has("objets"):
		d["objets"] = _data["objets"]
	for cle in ["courses", "livraisons"]:
		var mod: Node = get(cle)
		if mod != null:
			d[cle] = mod.serialize()
		elif _data.has(cle):
			d[cle] = _data[cle]
	return d


func load_data(d: Dictionary) -> void:
	_data = d.duplicate(true)
	visite = bool(d.get("visite", false))
	hurlements = int(d.get("hurlements", 0))
	ascenseur_pris = int(d.get("ascenseur", 0))
	rattrape = int(d.get("rattrape", 0))
	if cabine != null and _cab.is_empty() and not dans_cabine:
		cabine_haut = bool(d.get("cabine_haut", true))
		cabine.global_position = _cab_haut if cabine_haut else _cab_bas
	if engins != null:
		var e: Variant = d.get("engins", {})
		engins.load_data(e if e is Dictionary else {})
	if objets != null:
		var o: Variant = d.get("objets", {})
		objets.load_data(o if o is Dictionary else {})
	for cle in ["courses", "livraisons"]:
		var mod: Node = get(cle)
		if mod != null:
			var dm: Variant = d.get(cle, {})
			mod.load_data(dm if dm is Dictionary else {})
