extends Node3D
## Extension « Lunegarde » : ce qu'on touche dans la ville (dehors ; dedans, les maisons et les boutiques ont
## les leurs : maisons_v81, prises_v247).
##  - des objets à prendre, à poser, à lancer (prises_v247) : les fruits, les bocaux, les pains, les livres, les
##    bougies et les pots des six étals du Marché ; les chopes, les gobelets et la bouteille de la terrasse du
##    Croc Électrique ; un ballon et un livre sur la Place ; des bûches et un panier sur la Lisière ;
##  - s'asseoir sur tous les bancs (la Place, la Lisière) : à l'écran (au casque, on s'assied pour de vrai) ;
##  - deux bornes holographiques (le plan de la ville) ; un distributeur de sodas de néon ; la borne d'arcade
##    « Loup-Garou Rush » (le meilleur score est gardé) ; le juke-box de la terrasse ; la longue-vue de la
##    Lisière ; la porte close du Donjon du Croc ; et l'Horloge-Lune qui sonne les heures.

const Kit = preload("res://scripts/ext_lunegarde/kit_lunegarde.gd")

## Ce qu'il y a sur chaque étal (prises_v247.SORTES)
const ETALS := [["pomme", "pomme", "pomme", "panier"], ["bocal", "pot", "flacon"], ["pain", "pain", "panier"], ["livre", "liasse", "rouleau"],
	["bougie", "bougie", "bibelot"], ["pot_fleurs", "pot_fleurs", "seau"]]
const JUKEBOX := ["« Hurle à la lune » (le grand succès de Vibra)", "« Néon sur les remparts »", "« La Rampe, la Rampe ! » (une chanson d'Ollie, il chante faux)",
	"« Trois cents mètres de chaîne » (la complainte du liftier)", "« Le Croc Électrique » (l'hymne de la taverne)", "« Louveteau, dors » (une berceuse de Mère-Grise)"]

var main: Node
var chef: Node
var ville: Node3D
var prises: Array = []               # les objets à prendre posés ici (leurs clés)
var bornes: Array = []               # [pos, face]
var distributeur := Vector3.ZERO
var arcade := Vector3.ZERO
var jukebox := Vector3.ZERO
var longue_vue := Vector3.ZERO
var assis: Dictionary = {}
var meilleur_score: int = 0
var parties: int = 0
var sodas: int = 0
var chansons: int = 0
var vu_loin: bool = false
var donjon_frappe: int = 0
var _chanson: int = 0
var _heure_sonnee: int = -1
var _mats: Dictionary = {}


func setup(m: Node, c: Node) -> void:
	main = m
	chef = c
	ville = c.ville
	_mats = {"metal": Kit.triplanaire("boucan/metal_rivete.png", 0.55, 0.5, 0.6), "neon": Kit.neon(), "holo": Kit.holo(), "sombre": Kit.uni(0.6), "bois": Kit.triplanaire("montjoie/bois_planches.png", 0.6, 0.85)}
	_meubles()
	_prises()


func _st() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


## Les bornes, le distributeur, l'arcade, le juke-box, la longue-vue (quelques maillages, une collision chacun).
func _meubles() -> void:
	var sm := _st()
	var sn := _st()
	var sh := _st()
	var sb := _st()
	var c: Vector3 = ville.centre
	# deux bornes holographiques : la Place, la porte Sud
	for e in [[ville.A(PI * 0.5 + PI / 8.0, 13.6), -ville.dir(PI * 0.5 + PI / 8.0)], [ville.A(PI * 0.5 - 0.1, 86.5), Vector3(0, 0, -1)]]:
		var p: Vector3 = e[0]
		var f: Vector3 = e[1]
		var b := Basis(Vector3.UP, atan2(f.x, f.z))
		Kit.boite(sm, p + Vector3(0, 0.6, 0), Vector3(0.5, 1.2, 0.4), b, Color(0.2, 0.2, 0.24))
		Kit.boite(sn, p + Vector3(0, 1.21, 0), Vector3(0.52, 0.04, 0.42), b, Color(0.3, 0.9, 1.0))
		Kit.boite(sh, p + Vector3(0, 1.9, 0), Vector3(1.0, 1.0, 0.02), b, Color(0.3, 0.8, 1.0))
		Kit.anneau(sh, p + Vector3(0, 1.25, 0), 0.3, 0.36, Color(0.3, 0.9, 1.0), 16)
		bornes.append([p, f])
		ville.collision_boite(p + Vector3(0, 0.6, 0), Vector3(0.5, 1.2, 0.4), atan2(f.x, f.z))
	# le distributeur de sodas de néon (la Place)
	var ad: float = PI * 1.125
	distributeur = ville.A(ad, 13.8)
	var fd: Vector3 = -ville.dir(ad)
	var bd := Basis(Vector3.UP, atan2(fd.x, fd.z))
	Kit.boite(sm, distributeur + Vector3(0, 1.0, 0), Vector3(1.0, 2.0, 0.7), bd, Color(0.55, 0.1, 0.25))
	Kit.boite(sn, distributeur + Vector3(0, 1.3, 0) + fd * 0.36, Vector3(0.7, 0.9, 0.02), bd, Color(1.0, 0.35, 0.7))
	Kit.boite(sn, distributeur + Vector3(0, 2.02, 0), Vector3(1.02, 0.06, 0.72), bd, Color(0.3, 0.9, 1.0))
	Kit.boite(sm, distributeur + Vector3(0, 0.35, 0) + fd * 0.36, Vector3(0.5, 0.2, 0.04), bd, Color(0.1, 0.1, 0.1))
	ville.collision_boite(distributeur + Vector3(0, 1.0, 0), Vector3(1.0, 2.0, 0.7), atan2(fd.x, fd.z))
	# la borne d'arcade « Loup-Garou Rush »
	var aa: float = PI * 1.375
	arcade = ville.A(aa, 13.8)
	var fa: Vector3 = -ville.dir(aa)
	var ba := Basis(Vector3.UP, atan2(fa.x, fa.z))
	Kit.boite(sm, arcade + Vector3(0, 0.85, 0), Vector3(0.8, 1.7, 0.8), ba, Color(0.12, 0.1, 0.2))
	Kit.boite(sn, arcade + Vector3(0, 1.35, 0) + fa * 0.41, Vector3(0.6, 0.5, 0.02), ba, Color(0.45, 1.0, 0.4))
	Kit.boite(sm, arcade + Vector3(0, 1.0, 0) + fa * 0.5, Vector3(0.7, 0.08, 0.3), ba * Basis(Vector3.RIGHT, -0.3), Color(0.2, 0.2, 0.25))
	Kit.boite(sn, arcade + Vector3(0, 1.82, 0), Vector3(0.82, 0.18, 0.1), ba, Color(1.0, 0.7, 0.15))
	for k in range(3):
		Kit.boule(sn, arcade + Vector3(0, 1.06, 0) + fa * 0.5 + ba * Vector3(-0.2 + k * 0.2, 0, 0), Vector3.ONE * 0.035, [Color(1, 0.2, 0.2), Color(0.2, 0.6, 1), Color(1, 0.9, 0.2)][k], 6)
	ville.collision_boite(arcade + Vector3(0, 0.85, 0), Vector3(0.8, 1.7, 0.8), atan2(fa.x, fa.z))
	# le juke-box, contre la façade du Croc Électrique, entre la porte et les tonneaux
	for l in ville.lots:
		if str(l.get("metier", "")) == "cafe" and l.has("porte"):
			var f2: Vector3 = (l["face"] as Vector3).normalized()
			var x2: Vector3 = Vector3.UP.cross(f2).normalized()
			jukebox = (l["porte"] as Vector3) - x2 * 1.4 - f2 * 0.35
			var bj := Basis(Vector3.UP, atan2(f2.x, f2.z))
			Kit.boite(sb, jukebox + Vector3(0, 0.7, 0), Vector3(0.8, 1.4, 0.5), bj, Color(0.5, 0.32, 0.2))
			Kit.boite(sn, jukebox + Vector3(0, 1.0, 0) + f2 * 0.26, Vector3(0.6, 0.6, 0.02), bj, Color(1.0, 0.6, 0.2))
			Kit.boule(sn, jukebox + Vector3(0, 1.45, 0), Vector3(0.4, 0.15, 0.25), Color(1.0, 0.3, 0.6), 10)
			ville.collision_boite(jukebox + Vector3(0, 0.7, 0), Vector3(0.8, 1.4, 0.5), atan2(f2.x, f2.z))
			break
	# la longue-vue, sur la Lisière, à côté de la gare (tournée vers le large)
	longue_vue = (ville.objets["gare"] as Vector3) + Vector3(-8.0, 0, 2.0)
	Kit.tube(sm, longue_vue, longue_vue + Vector3(0, 1.15, 0), 0.05, 0.05, Color(0.3, 0.3, 0.32), 6)
	Kit.tube(sb, longue_vue + Vector3(0, 1.25, -0.35), longue_vue + Vector3(0, 1.45, 0.45), 0.07, 0.1, Color(0.7, 0.55, 0.2), 10)
	ville.collision_cylindre(longue_vue, 0.12, 1.3)
	for e2 in [[sm, "metal"], [sn, "neon"], [sh, "holo"], [sb, "bois"]]:
		var mi := MeshInstance3D.new()
		mi.mesh = (e2[0] as SurfaceTool).commit()
		mi.material_override = _mats[e2[1]]
		add_child(mi)


## Les objets à prendre (si le jeu en a : prises_v247 ; éveillé sur Ysmara).
func _prises() -> void:
	var pr: Node = main.get("prises_v247") if main != null else null
	if pr == null or not pr.has_method("dehors"):
		return
	for k in range(6):
		if not ville.objets.has("etal_%d" % (k + 1)):
			continue
		var p: Vector3 = ville.objets["etal_%d" % (k + 1)]
		var f: Vector3 = ville.objets["etal_%d_face" % (k + 1)]
		var x: Vector3 = Vector3.UP.cross(f).normalized()
		var liste: Array = ETALS[k]
		for j in range(liste.size()):
			var off: float = (j - (liste.size() - 1) * 0.5) * 0.62
			_poser(pr, "etal%d_%d" % [k + 1, j], str(liste[j]), p + x * off + f * 0.12 + Vector3(0, 0.06, 0), float(j) * 0.7)
	for l in ville.lots:
		if l.has("terrasse"):
			var n: int = 0
			for tp in l["terrasse"]:
				var t: Vector3 = tp
				_poser(pr, "terrasse_%d_chope" % n, "chope", t + Vector3(0.15, 0.82, 0.1), 0.3)
				_poser(pr, "terrasse_%d_gobelet" % n, "gobelet", t + Vector3(-0.2, 0.82, -0.05), 0.0)
				if n == 0:
					_poser(pr, "terrasse_bouteille", "bouteille", t + Vector3(0.0, 0.82, -0.25), 0.0)
				n += 1
	if not ville.bancs.is_empty():
		var b0: Array = ville.bancs[0]
		_poser(pr, "place_livre", "livre", (b0[0] as Vector3) + Vector3(0.5, 0.56, 0), 0.4)
	_poser(pr, "place_ballon", "ballon", ville.A(PI * 0.5 + 0.6, 12.4) + Vector3(0, 0.3, 0), 0.0)
	var lis: Array = []
	for b in ville.bancs:
		if Vector2((b[0] as Vector3).x - ville.centre.x, (b[0] as Vector3).z - ville.centre.z).length() > ville.REMPART:
			lis.append(b)
	for i in range(mini(lis.size(), 3)):
		var bp: Vector3 = lis[i][0]
		var bf: Vector3 = lis[i][1]
		_poser(pr, "lisiere_buche_%d" % i, "buche", bp + Vector3.UP.cross(bf).normalized() * 1.4 + Vector3(0, 0.2, 0), float(i))
	if not lis.is_empty():
		_poser(pr, "lisiere_panier", "panier", (lis[0][0] as Vector3) + Vector3(0.0, 0.56, 0) + Vector3.UP.cross(lis[0][1]).normalized() * 0.5, 0.0)


func _poser(pr: Node, k: String, sorte: String, pos: Vector3, lacet: float) -> void:
	if pr.get("SORTES") != null and not (pr.SORTES as Dictionary).has(sorte):
		return
	pr.dehors("lunegarde_" + k, sorte, pos, lacet)
	prises.append("lunegarde_" + k)


# =================================================================== les interactions

func _ici() -> bool:
	return chef.planete.lieu == "ysmara" and not chef.porte() and assis.is_empty()


func _xr() -> bool:
	return main != null and bool(main.get("xr_active"))


func register_interactions(d: Node) -> void:
	if d == null:
		return
	var me = self
	for i in range(bornes.size()):
		d._interactions.append({"id": "lunegarde_borne_%d" % i, "pos": (bornes[i][0] as Vector3) + Vector3(0, 1.2, 0), "radius": 2.0,
			"text": "E : consulter la borne (le plan de la ville)", "vr": "Gâchette : consulter la borne",
			"call": func(): me.borne(), "when": func(): return me._ici()})
	d._interactions.append({"id": "lunegarde_distributeur", "pos": distributeur + Vector3(0, 1.0, 0), "radius": 1.9,
		"text": "E : acheter un soda de néon (3 pièces)", "vr": "Gâchette : acheter un soda de néon (3 pièces)",
		"call": func(): me.soda(), "when": func(): return me._ici()})
	d._interactions.append({"id": "lunegarde_arcade", "pos": arcade + Vector3(0, 1.0, 0), "radius": 1.8,
		"text": "E : jouer à « Loup-Garou Rush »", "vr": "Gâchette : jouer à « Loup-Garou Rush »",
		"call": func(): me.jouer_arcade(), "when": func(): return me._ici()})
	if jukebox != Vector3.ZERO:
		d._interactions.append({"id": "lunegarde_jukebox", "pos": jukebox + Vector3(0, 1.0, 0), "radius": 1.8,
			"text": "E : changer de chanson (le juke-box)", "vr": "Gâchette : changer de chanson",
			"call": func(): me.juke(), "when": func(): return me._ici()})
	d._interactions.append({"id": "lunegarde_longue_vue", "pos": longue_vue + Vector3(0, 1.3, 0), "radius": 1.8,
		"text": "E : regarder dans la longue-vue", "vr": "Gâchette : regarder dans la longue-vue",
		"call": func(): me.regarder(), "when": func(): return me._ici()})
	if ville.objets.has("donjon_porte"):
		d._interactions.append({"id": "lunegarde_donjon", "pos": (ville.objets["donjon_porte"] as Vector3) + Vector3(0, 1.2, 0), "radius": 2.6,
			"text": "E : frapper à la porte du Donjon", "vr": "Gâchette : frapper à la porte",
			"call": func(): me.frapper(), "when": func(): return me._ici()})
	for j in range(ville.bancs.size()):
		var idx: int = j
		d._interactions.append({"id": "lunegarde_banc_%d" % j, "pos": (ville.bancs[j][0] as Vector3) + Vector3(0, 0.6, 0), "radius": 1.3,
			"text": "E : s'asseoir", "vr": "",
			"call": func(): me.asseoir(idx), "when": func(): return me._ici() and not me._xr()})


func _dire(t: String, s: float = 6.0) -> void:
	chef.planete.dire(t, s)


func borne() -> void:
	main.sfx("holo_bip", bornes[0][0], -4.0)
	_dire("LUNEGARDE — la cité de la Meute. Au milieu : la Place de la Lune et l'Horloge-Lune (le Cor y est pendu). Au nord : le Donjon du Croc (fermé). Au nord-est : la Rampe. Au sud-ouest : le Marché de la Pleine Lune. Sur le Cercle : le Croc Électrique, Pièces & Prothèses, Trottis & Skates, Herbes & Circuits. Rue du Nord : les Rouages de Lune. Rue du Sud : le Fournil. Rue de l'Ouest : Cuirs & Néons, le Toiletteur. Sur le chemin de ronde : la Forge-Néon, les Archives. Trottinettes et skates : six stations, en libre-service. Sur la place : les Livraisons Éclair de Roquet. Trois courses (les arches de néon, départ sous l'arche rose) : le Grand Cercle, la Ronde des Remparts, le Tour de la Lisière.", 14.0)


func soda() -> void:
	var inv: Node = main.get("inventory_v28")
	if inv == null:
		return
	if int(inv.count("piece")) < 3:
		main.sfx("ui_erreur", distributeur, -4.0)
		_dire("Le distributeur clignote : « 3 pièces, s'il vous plaît ». Tu n'en as que %d." % int(inv.count("piece")), 4.0)
		return
	if int(inv.add("soda_neon", 1)) <= 0:
		_dire("Ton sac est plein : le soda de néon reste dans la machine.", 3.0)
		return
	inv.remove("piece", 3)
	sodas += 1
	main.sfx("distributeur", distributeur, -2.0)
	_dire("Klonk ! Un soda de néon tombe dans le bac. Il brille un peu dans le noir." if sodas > 1 else "Klonk ! Un soda de néon tombe dans le bac, tout froid, tout pétillant. Il brille un peu dans le noir.", 4.0)


func jouer_arcade() -> void:
	parties += 1
	main.sfx("arcade", arcade, -2.0)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var score: int = rng.randi_range(8, 120) * 100 + rng.randi_range(0, 99)
	if parties >= 3 and rng.randf() < 0.35:
		score += rng.randi_range(40, 80) * 100
	var txt: String = "« LOUP-GAROU RUSH » : tu sautes de toit en toit, tu évites les projecteurs, tu ramasses des os de néon… GAME OVER. Score : %d." % score
	if score > meilleur_score:
		meilleur_score = score
		txt += " Nouveau record de la borne !"
		if score >= 10000:
			txt += " Le nom qui clignote en haut de l'écran, c'est le tien. Ollie va être jaloux."
	else:
		txt += " Le record reste à %d." % meilleur_score
	_dire(txt, 7.0)


func juke() -> void:
	_chanson = (_chanson + 1) % JUKEBOX.size()
	chansons += 1
	main.sfx("radio_jingle", jukebox, -2.0)
	_dire("Le juke-box avale une pièce imaginaire et joue %s." % JUKEBOX[_chanson], 5.0)


func regarder() -> void:
	vu_loin = true
	main.sfx("ui_clic", longue_vue, -6.0)
	var h: float = chef.hour()
	if h >= 20.0 or h < 6.0:
		_dire("Dans la longue-vue : la jungle lumineuse brille comme un tapis d'étoiles, le désert de cristal scintille au sud, et loin au nord, le cercle de lumière du cratère. Juste en dessous, les lampes rouges du pylône descendent dans le noir.", 9.0)
	else:
		_dire("Dans la longue-vue : la jungle d'Ysmara, les champignons géants, le désert de cristal au sud, le cratère au loin… et, tout en bas, la petite gare de l'Ascenseur. Quelqu'un fait signe. C'est peut-être un Nyctal.", 9.0)


func frapper() -> void:
	donjon_frappe += 1
	main.sfx("toc_porte", ville.objets["donjon_porte"], 0.0)
	var r: Array = ["Toc, toc, toc… Une voix rauque derrière la porte : « Le Donjon du Croc est fermé. Ordre du Grand Loup. » Puis un bâillement.",
		"Toc, toc. « Toujours fermé ! » Un silence. « … Tu n'aurais pas un croissant ? »",
		"Toc. Rien. Puis, très loin dans le Donjon, quelque chose qui ressemble à un hurlement… ou à un ronflement.",
		"Tu frappes encore. Le heurtoir en tête de loup te regarde d'un drôle d'air. Un jour, peut-être, cette porte s'ouvrira."]
	_dire(str(r[mini(donjon_frappe - 1, r.size() - 1)]), 6.0)


# =================================================================== s'asseoir (à l'écran)

func _hero() -> Node:
	return main.get("hero_v28") if main != null else null


## La hauteur du bassin au-dessus des pieds, dans la pose assise (comme pour les bancs du château)
func _bassin_heros() -> float:
	var hero: Node = _hero()
	if hero == null:
		return 0.45
	var anim: AnimationPlayer = hero.get("anim")
	var skel: Skeleton3D = hero.get("skel")
	var vis: Node3D = hero.get("hero")
	if anim == null or skel == null or vis == null or not anim.has_animation("v28/sit") or not skel.is_inside_tree():
		return 0.45
	var a: Animation = anim.get_animation("v28/sit")
	for t in range(a.get_track_count()):
		if a.track_get_type(t) == Animation.TYPE_POSITION_3D and str(a.track_get_path(t)).ends_with(":Hips"):
			var v: Vector3 = a.position_track_interpolate(t, 0.0) * skel.motion_scale
			var h: float = (skel.global_transform * v).y - vis.global_position.y
			if h > 0.1 and h < 1.2:
				return h
	return 0.45


func asseoir(i: int) -> void:
	var hero: Node = _hero()
	if hero == null or _xr() or not assis.is_empty() or i < 0 or i >= ville.bancs.size():
		return
	var c: Vector3 = ville.bancs[i][0]
	var f: Vector3 = ville.bancs[i][1]
	f.y = 0.0
	f = f.normalized()
	var x: Vector3 = Vector3.UP.cross(f).normalized()
	var p: Vector3 = main._player_pos_v27()
	var lx: float = -0.45 if (p - c).dot(x) < 0.0 else 0.45
	var s: Vector3 = c + x * lx + Vector3(0, 0.51, 0) - f * 0.02
	# un habitant y est déjà ?
	for npc in chef.habitants:
		if is_instance_valid(npc) and (npc as Node3D).visible and Vector2(npc.global_position.x - s.x, npc.global_position.z - s.z).length() < 0.45:
			lx = -lx
			s = c + x * lx + Vector3(0, 0.51, 0) - f * 0.02
			break
	for npc2 in chef.habitants:
		if is_instance_valid(npc2) and (npc2 as Node3D).visible and Vector2(npc2.global_position.x - s.x, npc2.global_position.z - s.z).length() < 0.45:
			_dire("Le banc est complet : deux loups y bavardent.", 3.0)
			return
	var hh: float = _bassin_heros()
	var b := Basis(Vector3.UP, atan2(-f.x, -f.z))
	var xf := Transform3D(b, s + Vector3.UP * (0.37 + 0.1 - hh))
	var corps: Node3D = main.get("pc_body")
	assis = {"siege": xf, "pied": corps.global_position if corps != null else p, "racine": main.pc_root.global_position if main.get("pc_root") != null else p, "regard": f}
	hero.ride(xf)


func lever(silence: bool = false) -> void:
	if assis.is_empty():
		return
	var hero: Node = _hero()
	if hero != null and str(hero.get("state")) == "bateau":
		hero.leave_ride()
	var r: Vector3 = assis["racine"]
	var reg: Vector3 = assis["regard"]
	assis = {}
	if not silence:
		main.place_player_v35(r, reg)


func _assis_tick() -> void:
	var hero: Node = _hero()
	var corps: CharacterBody3D = main.get("pc_body")
	if hero == null or corps == null or _xr():
		lever(true)
		return
	if corps.global_position.distance_to(assis["pied"]) > 2.5 or str(hero.get("state")) not in ["bateau", "sol", "air"]:
		lever(true)
		return
	var ax: Vector2 = hero._axis() if hero.has_method("_axis") else Vector2.ZERO
	if ax.length() > 0.3 or Input.is_key_pressed(KEY_SPACE):
		lever()
		return
	corps.global_position = assis["pied"]
	corps.velocity = Vector3.ZERO
	hero.ride(assis["siege"])


# =================================================================== chaque image

func tick(_delta: float, joueur: Vector3) -> void:
	if not assis.is_empty():
		_assis_tick()
	# l'Horloge-Lune sonne les heures (si l'on est dans la ville)
	var h: float = chef.hour()
	var hi: int = int(floor(h))
	if hi != _heure_sonnee:
		var avant: int = _heure_sonnee
		_heure_sonnee = hi
		if avant >= 0 and ville.contains(joueur) and h - float(hi) < 0.05:
			main.sfx("cloche_lune", ville.objets.get("horloge", ville.centre) + Vector3(0, 16, 0), -2.0)


func trouvailles() -> Dictionary:
	return {"arcade_lunegarde": 1 if meilleur_score >= 10000 else 0, "soda_neon_lunegarde": 1 if sodas > 0 else 0, "longue_vue_lunegarde": 1 if vu_loin else 0}


func serialize() -> Dictionary:
	return {"score": meilleur_score, "parties": parties, "sodas": sodas, "chansons": chansons, "vu_loin": vu_loin, "donjon": donjon_frappe}


func load_data(d: Dictionary) -> void:
	meilleur_score = int(d.get("score", 0))
	parties = int(d.get("parties", 0))
	sodas = int(d.get("sodas", 0))
	chansons = int(d.get("chansons", 0))
	vu_loin = bool(d.get("vu_loin", false))
	donjon_frappe = int(d.get("donjon", 0))
