extends Node3D

## V81 : on peut entrer dans TOUTES les maisons décoratives des villes. Devant une porte :
## « E : entrer » ; un fondu, et l'on est dedans. Chaque maison a son histoire (une famille à
## table qui rit, un bonhomme en pyjama furieux qu'on soit chez lui, une maison abandonnée
## pleine de toiles d'araignée et son coffre oublié, une cave secrète sous le tapis, une
## bibliothèque qui pivote…) : le scénario est tiré au sort une fois pour toutes pour chaque
## maison (la même maison raconte toujours la même chose, et se souvient de notre passage).
##
## Une seule maison est construite à la fois, loin sous la mer (STAGE) : sous terre, le jeu
## éteint le soleil et le ciel (donjon_v35.update_inside), la pièce a ses propres lumières.
## Les portes sont notées par les boîtes à outils des villes (azur_kit_v56.PORTES_V81).

const LOURD_V240 := preload("res://scripts/lourd_v240.gd")
const Kit = preload("res://scripts/azur_kit_v56.gd")
const Pieces = preload("res://scripts/maisons_pieces_v81.gd")
const Scenes = preload("res://scripts/maisons_scenes_v81.gd")
const Deco = preload("res://scripts/maisons_deco_v86.gd")
const Figurant = preload("res://scripts/pnj/figurant_v81.gd")
## V120 : la popularité (portes closes, invitations, bonnes actions)
const Pop120 = preload("res://scripts/popularite_v120.gd")
const Gens = preload("res://scripts/pnj/maisons_habitants_v81.gd")
const Yourtes = preload("res://scripts/maisons_larsen_v92.gd")
const Lieux116 = preload("res://scripts/lieux_hautefond_v116.gd")
const Lieux117 = preload("res://scripts/lieux_nuees_v117.gd")
const Lieux118 = preload("res://scripts/lieux_strates_v118.gd")
const Lieux119 = preload("res://scripts/lieux_dome_v119.gd")
const Lieux147 = preload("res://scripts/lieux_perchee_v147.gd")
const Sud169 = preload("res://scripts/maisons_sud_v169.gd")
const B170 = preload("res://scripts/boutiques_v170.gd")

const STAGE := Vector3(6000.0, -260.0, 6000.0)
const MAREA_V271 := "res://scripts/planete_v268/maisons_marea.gd"   # V271 : les maisons de Maréa
const CAVE_DY: float = -7.0              # la cave, sous la pièce
const SECRET_DX: float = 14.0            # la pièce secrète, à côté

var main: Node
var portes: Array = []                   # {id, door, out, style, w, d, floors, owner}
var etat: Dictionary = {}                # id -> {vu, ...} (sauvegardé)
var inside: bool = false
var busy: bool = false
var cur: Dictionary = {}                 # la porte de la maison où l'on est
var room: Node3D                         # tout ce qui est construit (pièce, cave, gens)
var R                                    # maisons_pieces_v81 (la pièce)
var ctx: Dictionary = {}                 # scénario en cours (voir maisons_scenes_v81)
var people: Array = []                   # Figurant (contrôleurs) de la maison
var annexes: Array = []                  # V248 : [pièce, préfixe] : la cave, la pièce secrète (leurs petits objets se prennent aussi)
var scenario: String = ""
var _its: Array = []                     # interactions de la maison (retirées en sortant)
var _it_door: Dictionary = {}            # « E : entrer » (suit la porte la plus proche)
var _door_reg: bool = false              # V127 : l'invite est-elle branchée (donjon_v35._interactions) ?
var _grid: Dictionary = {}
var _collect_t: float = 1.0
var _n_seen: int = -1
var _near_t: float = 0.0
var _t: float = 0.0
var _talk_with: Node = null              # Figurant qui parle (pour end_talk)
var _exit_cb: Callable
var visits: int = 0                      # maisons visitées pendant la partie (tests)
var force_scenario: String = ""          # mode testeur : imposer l'histoire de la prochaine maison
var pending: Array = []                  # V83 : [[id, n], …] reçus quand le sac était plein (sauvegardé)
var _pending_t: float = 3.0


func setup(main_node: Node) -> void:
	main = main_node
	name = "Maisons_v81"


# =================================================================== les portes

## Récupère les portes notées par les villes (une fois le monde construit) ; les rangs dans une
## grille de 16 m pour trouver vite la plus proche.
func collect() -> void:
	portes.clear()
	_grid.clear()
	var seen: Dictionary = {}
	for e in Kit.PORTES_V81:
		var door: Vector3 = e["door"]
		var id: String = "m81_%d_%d" % [roundi(door.x * 2.0), roundi(door.z * 2.0)]
		if seen.has(id):
			continue
		seen[id] = true
		var p: Dictionary = (e as Dictionary).duplicate()
		p["id"] = id
		portes.append(p)
	for i in range(portes.size()):
		var d: Vector3 = portes[i]["door"]
		var key := Vector2i(floori(d.x / 16.0), floori(d.z / 16.0))
		if not _grid.has(key):
			_grid[key] = []
		(_grid[key] as Array).append(i)
	_owners()
	print("ILE_MANGA_V81: %d maisons où l'on peut entrer" % portes.size())


## Les maisons des habitants connus : la porte où il rentre le soir (son point « maison »).
func _owners() -> void:
	for n in main.get("npcs_v31"):
		if not is_instance_valid(n):
			continue
		var home: Variant = n.get("home")
		var pts: Variant = n.get("points")
		if home == null or str(home) == "" or not (pts is Dictionary) or not (pts as Dictionary).has(str(home)):
			continue
		var hp: Variant = pts[str(home)]
		if not (hp is Vector3):
			continue
		var best: int = -1
		var bd: float = 2.5
		# V250 : par la grille (les 887 boutiques de Néopolis ont leur porte : on ne parcourt plus tout)
		var kh := Vector2i(floori((hp as Vector3).x / 16.0), floori((hp as Vector3).z / 16.0))
		for gx in [-1, 0, 1]:
			for gz in [-1, 0, 1]:
				for i in _grid.get(kh + Vector2i(gx, gz), []):
					var dd: float = (portes[i]["door"] as Vector3).distance_to(hp)
					if dd < bd or (dd == bd and best >= 0 and int(i) < best):
						bd = dd
						best = i
		if best >= 0:
			portes[best]["owner"] = str((n.get("profile") as Dictionary).get("id", ""))
			portes[best]["owner_node"] = n
	# V82 : les maisons dont la ville connaît déjà l'habitant (les fées, Mathurin, Khéti…)
	var by_id: Dictionary = {}
	for n2 in main.get("npcs_v31"):
		if is_instance_valid(n2) and n2.get("profile") is Dictionary:
			by_id[str((n2.get("profile") as Dictionary).get("id", ""))] = n2
	for e in portes:
		var ow: String = str(e.get("owner", ""))
		if ow != "" and e.get("owner_node", null) == null and by_id.has(ow):
			e["owner_node"] = by_id[ow]


func nearest(p: Vector3, radius: float = 1.8) -> int:
	var key := Vector2i(floori(p.x / 16.0), floori(p.z / 16.0))
	var best: int = -1
	var bd: float = radius
	for dx in [-1, 0, 1]:
		for dz in [-1, 0, 1]:
			for i in _grid.get(key + Vector2i(dx, dz), []):
				var d: Vector3 = portes[i]["door"]
				if absf(d.y - p.y) > 2.2:
					continue
				var dist: float = Vector2(d.x - p.x, d.z - p.z).length()
				if dist < bd:
					bd = dist
					best = i
	return best


func _process(delta: float) -> void:
	# V240 : le chrono de la tâche (lu par la sonde du casque ; il ne change rien)
	var t240: int = LOURD_V240.t0()
	_process_corps_v240(delta)
	LOURD_V240.note("maisons", t240)


func _process_corps_v240(delta: float) -> void:
	if main == null or not main.game_started:
		return
	_t += delta
	_pending_tick(delta)
	_collect_t -= delta
	if _collect_t <= 0.0:
		_collect_t = 5.0
		# une ville construite plus tard ajoute ses portes : on recompte
		if Kit.PORTES_V81.size() != _n_seen and not inside:
			_n_seen = Kit.PORTES_V81.size()
			collect()
		# V127 : l'invite « entrer » doit être branchée, même si une ville (Larsen) a recompté
		# les portes avant nous (avant, elle ne l'était jamais : on sortait, on ne rentrait plus)
		if not _door_reg:
			_register_door()
	if portes.is_empty():
		return
	if inside:
		if R != null:
			R.tick(_t)
		# V92 : ce qui bouge dans une maison (le disque qui tourne…)
		var tk: Variant = ctx.get("tick", null)
		if tk is Callable and (tk as Callable).is_valid():
			(tk as Callable).call(delta)
		# on est sorti par un autre chemin (téléportation, mode testeur…) : on démonte
		var pp: Vector3 = main._player_pos_v27()
		if not busy and pp.distance_to(centre()) > (120.0 if not (cur.get("sur_place", null) is Transform3D) else 25.0):
			_teardown()
		return
	_near_t -= delta
	if _near_t <= 0.0:
		_near_t = 0.2
		_update_door_prompt()


func _register_door() -> void:
	var dj: Node = main.get("donjon_v35")
	if dj == null:
		return
	_it_door = {"id": "maisons_v81_porte", "pos": Vector3(0, -9999, 0), "radius": 1.6, "text": "E : entrer", "vr": "Gâchette : entrer",
		"call": func(): enter_nearest(), "when": func(): return not inside and not busy and _door_ok()}
	dj._interactions.append(_it_door)
	_door_reg = true


func _door_ok() -> bool:
	if main.get("aeronef_v76") != null and bool(main.aeronef_v76.get("riding")):
		return false
	return true


func _update_door_prompt() -> void:
	if not _door_reg:
		return
	var p: Vector3 = main._player_pos_v27()
	var i: int = nearest(p, 2.4)
	if i < 0:
		_it_door["pos"] = Vector3(0, -9999, 0)
		return
	var e: Dictionary = portes[i]
	_it_door["pos"] = e["door"]
	_it_door["porte"] = i
	# V250 : une boutique fermée à cette heure (Néopolis) : on lit l'écriteau
	if e.get("ferme_cb") is Callable and str((e["ferme_cb"] as Callable).call()) != "":
		_it_door["text"] = str(e.get("ferme_txt", "E : lire l'écriteau (fermé)"))
		_it_door["vr"] = "Gâchette : lire l'écriteau"
		return
	# V116 : un grand lieu (l'Observatoire, le Phare…) dit ce qu'on y fait en entrant
	if str(e.get("entrer", "")) != "":
		_it_door["text"] = str(e["entrer"])
		_it_door["vr"] = "Gâchette : entrer"
		return
	var who: String = owner_name(e)
	var st: Dictionary = etat.get(str(e["id"]), {})
	# V120 : mauvaise réputation, la porte reste close ; populaire, on est invité
	if Pop120.porte_close(e, who != ""):
		_it_door["text"] = ("E : frapper chez %s (on ne t'ouvre plus…)" % who) if who != "" else "E : frapper (les volets sont fermés…)"
	elif who != "" and Pop120.invite(e):
		_it_door["text"] = "E : entrer chez %s (tu es invité !)" % who
	elif who != "":
		_it_door["text"] = "E : entrer chez %s" % who
	elif bool(st.get("chasse", false)):
		_it_door["text"] = "E : entrer (on t'a déjà mis dehors…)"
	elif bool(st.get("vu", false)):
		_it_door["text"] = "E : entrer (déjà visitée)"
	else:
		_it_door["text"] = "E : frapper et entrer"
	_it_door["vr"] = "Gâchette : entrer"


func owner_name(e: Dictionary) -> String:
	var n: Variant = e.get("owner_node", null)
	if n != null and is_instance_valid(n):
		return nom_court(str(n.get("display_name")))
	return ""


## V117 : sur sa porte aussi, un habitant a son nom court (nom_court, plus bas) : « Monsieur Pascal »,
## « le Docteur Aurèle », « l'Ingénieure Nova », « Grand-Père Séverin », et non plus « Monsieur » ou « le ».
const TITRES_V117 := ["Papi", "Pépé", "Mamie", "Mémé", "Petit", "Petite", "P'tit", "Grand-père", "Grand-mère", "Grand-Père",
	"Grand-Mère", "Maître", "Maîtresse", "Madame", "Monsieur", "Mademoiselle", "Capitaine", "Professeur", "Professeure",
	"Docteur", "Docteure", "Ingénieur", "Ingénieure", "Dame", "Père", "Mère", "Papy", "Frère", "Sœur", "Baron", "Baronne",
	"Lord", "Lady", "Oncle", "Tante"]


# =================================================================== entrer, sortir

func enter_nearest() -> void:
	var i: int = int(_it_door.get("porte", -1))
	if i < 0 or i >= portes.size():
		return
	enter(i)


func enter(i: int) -> void:
	if busy or inside:
		return
	# V120 : mauvaise réputation : on frappe, personne n'ouvre
	if i >= 0 and i < portes.size() and Pop120.porte_close(portes[i], owner_name(portes[i]) != ""):
		var who120: String = owner_name(portes[i])
		say(str(_porte_close_txt(who120)), 5.0)
		return
	# V250 : une boutique fermée à cette heure : l'écriteau dit quand elle ouvre
	if i >= 0 and i < portes.size() and portes[i].get("ferme_cb") is Callable:
		var msg250: String = str((portes[i]["ferme_cb"] as Callable).call())
		if msg250 != "":
			main.sfx("toc_porte", portes[i]["door"])
			say(msg250, 6.0)
			return
	busy = true
	cur = portes[i]
	var dj: Node = main.get("donjon_v35")
	if main.get("fishing_v32") != null:
		main.fishing_v32.cancel("")
	main.sfx("porte_ouvre", cur["door"])
	dj._busy = true
	await dj._fade_to(1.0, 0.4)
	var arrive: Array = _build()
	main.place_player_v35(arrive[0], arrive[1])
	inside = true
	# V176 : l'arrivée encombrée (une table, le tableau de bord d'un bus) : on se pose juste à côté
	if main.get("deblocage_v176") != null:
		main.deblocage_v176.arrivee()
	dj.update_inside(true)
	main.sfx("porte_ferme")
	await get_tree().create_timer(0.3).timeout
	await dj._fade_to(0.0, 0.5)
	dj._busy = false
	busy = false
	visits += 1
	var st: Dictionary = state()
	var first: bool = not bool(st.get("vu", false))
	st["vu"] = true
	Scenes.on_enter(self, first)


## V176 : une attente qui appartient à la pièce (les histoires s'en servent : « dans 2 s, ils sortent
## de leur cachette »). Si l'on ressort avant la fin, la pièce part avec son minuteur et la suite
## n'arrive jamais. Avant, elle reprenait dans la maison suivante, avec des habitants qui n'existaient
## plus : le jeu plantait (sortir de la fête surprise et entrer aussitôt chez le voisin).
func timer(t: float) -> Signal:
	var tm := Timer.new()
	tm.one_shot = true
	tm.wait_time = maxf(t, 0.001)
	tm.process_mode = Node.PROCESS_MODE_ALWAYS
	var host: Node = room if room != null and is_instance_valid(room) else self
	host.add_child(tm)
	tm.timeout.connect(tm.queue_free)
	tm.start()
	return tm.timeout


## Sortir par la porte (ou être mis dehors) : retour devant la porte, dehors.
func leave(text: String = "") -> void:
	if busy or not inside:
		return
	busy = true
	var dj: Node = main.get("donjon_v35")
	if main.dialogue_v31 != null and main.dialogue_v31.opened:
		main._close_dialogue_v31()
	dj._busy = true
	main.sfx("porte_ouvre")
	await dj._fade_to(1.0, 0.4)
	var out: Vector3 = cur["out"]
	var at: Vector3 = (cur["door"] as Vector3) + out * 0.35
	_teardown()
	main.place_player_v35(at + Vector3.UP * 0.1, out)
	if main.get("deblocage_v176") != null:
		main.deblocage_v176.oublier()
	dj.update_inside(true)
	main.sfx("porte_ferme", at)
	await get_tree().create_timer(0.25).timeout
	await dj._fade_to(0.0, 0.5)
	dj._busy = false
	busy = false
	if text != "":
		say(text, 5.0)


## Aller ailleurs dans la maison (descendre à la cave, passer dans la pièce secrète…).
func go(to: Vector3, face: Vector3) -> void:
	if busy:
		return
	busy = true
	var dj: Node = main.get("donjon_v35")
	dj._busy = true
	await dj._fade_to(1.0, 0.35)
	main.place_player_v35(to, face)
	await get_tree().create_timer(0.2).timeout
	await dj._fade_to(0.0, 0.45)
	dj._busy = false
	busy = false


## Là où l'on se réveillera si l'on sauvegarde dans une maison : devant sa porte.
func outside_pos() -> Vector3:
	if cur.is_empty():
		return main._player_pos_v27()
	return (cur["door"] as Vector3) + (cur["out"] as Vector3) * 0.35 + Vector3.UP * 0.1


func inside_stage(p: Vector3) -> bool:
	return inside and p.distance_to(STAGE) < 120.0


func _teardown() -> void:
	var dj: Node = main.get("donjon_v35")
	# V250 : ce que la pièce avait changé dehors (les murs de l'immeuble, coupés pendant la visite)
	var fin250: Variant = ctx.get("fin250", null)
	if fin250 is Callable and (fin250 as Callable).is_valid():
		(fin250 as Callable).call()
	# V247 : les petits objets de la maison partent avec elle (celui qu'on tient sort avec nous)
	if main.get("prises_v247") != null:
		main.prises_v247.fermer_piece()
	Sud169.sortir(self)
	for it in _its:
		if dj != null:
			dj._interactions.erase(it)
	_its.clear()
	for f in people:
		if is_instance_valid(f) and f.get("npc") != null and is_instance_valid(f.npc):
			var rid: RID = (f.npc.get("_body") as AnimatableBody3D).get_rid() if f.npc.get("_body") != null else RID()
			var PnjV31: Script = load("res://scripts/pnj/pnj_v31.gd")
			if rid.is_valid():
				PnjV31._npc_bodies.erase(rid)
	people.clear()
	annexes.clear()
	if room != null and is_instance_valid(room):
		room.queue_free()
	room = null
	R = null
	ctx = {}
	inside = false


# =================================================================== construire

## Construit la pièce et son scénario ; renvoie [où l'on arrive, regard].
func _build() -> Array:
	if room != null:
		_teardown()
		inside = true
	annexes.clear()
	var t0: int = Time.get_ticks_msec()
	room = Node3D.new()
	room.name = "Maison_v81"
	add_child(room)
	var id: String = str(cur["id"])
	var seed_v: int = hash(id)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var style: String = str(cur.get("style", "montjoie"))
	var hour: float = float(main.temps_v56.hour) if main.get("temps_v56") != null else 12.0
	# la taille de la pièce suit (un peu) celle de la maison
	var w: float = clampf(float(cur.get("w", 7.0)) * 0.85, 5.6, 9.5)
	var d: float = clampf(float(cur.get("d", 7.0)) * 0.85, 5.0, 8.5)
	if style == "boucan_conteneur":
		w = 9.0
		d = 3.4
	elif style == "boucan_entrepot":
		w = clampf(w, 8.0, 11.0)
		d = clampf(d, 7.0, 10.0)
	elif Yourtes.is_yourte(style):
		# V92 : une yourte de l'Île de Larsen : une pièce ronde (la porte au milieu de +z)
		w = Yourtes.RI * 2.0
		d = Yourtes.RI * 2.0
	elif Lieux116.is_lieu(style):
		# V116 : un grand lieu de Hautefond (l'Observatoire, le Phare…) : sa taille à lui
		var tl: Vector2 = Lieux116.taille(cur)
		w = tl.x
		d = tl.y
	elif Lieux117.is_lieu(style):
		# V117 : un grand lieu de la Cité des Nuées (le Café Cumulus, la Tour du Zénith…)
		var tl2: Vector2 = Lieux117.taille(cur)
		w = tl2.x
		d = tl2.y
	elif Lieux118.is_lieu(style):
		# V118 : un grand lieu des Strates ou de la Fronde (La Marmite, la Maison de la Guilde, le Troc…)
		var tl3: Vector2 = Lieux118.taille(cur)
		w = tl3.x
		d = tl3.y
	elif Lieux119.is_lieu(style):
		# V119 : un grand lieu du Dôme d'Azur (le Petit Plongeon, la Salle des Marées…)
		var tl4: Vector2 = Lieux119.taille(cur)
		w = tl4.x
		d = tl4.y
	elif Lieux147.is_lieu(style):
		# V147 : un lieu du jeu de Pile-ou-Face (la Fosse aux Dés…)
		var tl5: Vector2 = Lieux147.taille(cur)
		w = tl5.x
		d = tl5.y
	elif Sud169.is_lieu(style):
		# V169 : un arbre-maison de l'Île Crayonnée (une pièce ronde)
		var tl6: Vector2 = Sud169.taille(cur)
		w = tl6.x
		d = tl6.y
	elif B170.is_b170(cur):
		# V170 : une boutique, un bâtiment public : la taille de son métier
		var tl7: Vector2 = B170.taille(cur)
		w = tl7.x
		d = tl7.y
	R = Pieces.new()
	# V250 : une boutique de Néopolis est bâtie à sa vraie place, derrière sa vitrine (comme les étages des
	# tours, tours_v153) : par la vitre, on voit la vraie rue. Son repère : x le long de la vitrine, z vers la rue.
	var place250: Variant = cur.get("sur_place", null)
	R.setup(room, main, (place250 as Transform3D).origin if place250 is Transform3D else STAGE, w, d, style, seed_v, hour)
	if place250 is Transform3D:
		R.xf0 = place250
	# Extension Lunegarde (v3) : chez les hommes-loups, les murs, les sols, les tableaux et les tapis de leur quartier
	if bool(cur.get("lunegarde", false)):
		load("res://scripts/ext_lunegarde/interieurs_lunegarde.gd").palette(R, cur)
	# V271 : chez les Ondins de Maréa, les murs, le sol et le plafond de leur village
	if bool(cur.get("marea", false)):
		load(MAREA_V271).palette(R, cur)
	R.door_x = rng.randf_range(-w * 0.2, w * 0.2) if not Yourtes.is_yourte(style) and not Lieux116.is_lieu(style) and not Lieux117.is_lieu(style) and not Lieux118.is_lieu(style) and not Lieux119.is_lieu(style) and not Lieux147.is_lieu(style) and not Sud169.is_lieu(style) else 0.0
	if B170.is_b170(cur):
		R.door_x = float(cur.get("porte_x250", 0.0))
	ctx = {"id": id, "style": style, "rng": rng, "hour": hour, "owner": str(cur.get("owner", "")), "owner_node": cur.get("owner_node", null),
		"revisite": bool(state().get("vu", false)), "W": w, "D": d}
	# V83 : la maison retient son histoire (ajouter des histoires plus tard ne la change pas)
	var st0: Dictionary = state()
	if force_scenario != "":
		scenario = force_scenario
		# V84 : l'histoire imposée par le testeur reste aussi (on peut tester « ENCORE TOI ?! »)
		if scenario != "chez" and scenario != "fee" and Scenes.has_scenario(scenario):
			st0["scenario"] = scenario
	elif str(cur.get("histoire", "")) != "" and Scenes.has_scenario(str(cur["histoire"])):
		# V88 : une porte qui a son histoire à elle (les maisons des petits Moaïs)
		scenario = str(cur["histoire"])
	elif str(st0.get("scenario", "")) != "" and (Scenes.has_scenario(str(st0["scenario"]))):
		scenario = str(st0["scenario"])
	else:
		scenario = Scenes.pick(self)
		if scenario != "chez" and scenario != "fee":
			st0["scenario"] = scenario
	force_scenario = ""
	ctx["scenario"] = scenario
	if B170.is_b170(cur):
		B170.shell(self)
	elif Yourtes.is_yourte(style):
		Yourtes.shell(self)
	elif Lieux116.is_lieu(style):
		Lieux116.shell(self)
	elif Lieux117.is_lieu(style):
		Lieux117.shell(self)
	elif Lieux118.is_lieu(style):
		Lieux118.shell(self)
	elif Lieux119.is_lieu(style):
		Lieux119.shell(self)
	elif Lieux147.is_lieu(style):
		Lieux147.shell(self)
	elif Sud169.is_lieu(style):
		Sud169.shell(self)
	else:
		R.shell()
	# la porte, de l'intérieur
	var door_in: Vector3 = R.P(R.door_x, 0, d * 0.5 - 0.6)
	act(door_in, "E : sortir", func(): leave(), 1.3)
	Scenes.build(self)
	# V169 : chez les habitants d'Al Dente (et du Capitaine), ce qui dit leur métier
	Sud169.touches(self)
	# V86 : l'habillage (objets du quotidien et de la ville, fêtes du calendrier) ; pas dans les yourtes
	# (V116 : ni dans les grands lieux, qui ont tout leur décor)
	if not Yourtes.is_yourte(style) and not Lieux116.is_lieu(style) and not Lieux117.is_lieu(style) and not Lieux118.is_lieu(style) and not Lieux119.is_lieu(style) and not Lieux147.is_lieu(style) and not Sud169.is_lieu(style) and not B170.is_b170(cur):
		Deco.habiller(self)
	# Extension Lunegarde (v3) : ce qui dit qu'ici vit un loup (néons, panier, terminal, griffoir…)
	if bool(cur.get("lunegarde", false)):
		load("res://scripts/ext_lunegarde/interieurs_lunegarde.gd").habiller(self)
	# V271 : chez les Ondins, la trappe à la mer dans le plancher
	if bool(cur.get("marea", false)):
		load(MAREA_V271).habiller(self)
	R.commit()
	# V250 : une pièce bâtie sur place (une boutique de Néopolis) est sous le vrai soleil : ses murs, son
	# plafond et ses meubles font ombre des deux côtés (sinon le soleil passe au travers des murs, qui ne
	# font ombre que du côté de la pièce, et le mur au-dessus de la vitrine brille, blanc)
	if place250 is Transform3D:
		var pile250: Array = [room]
		while not pile250.is_empty():
			var nd250: Node = pile250.pop_back()
			pile250.append_array(nd250.get_children())
			if nd250 is MeshInstance3D and str(nd250.name).begins_with("Ville_") and (nd250 as MeshInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
				(nd250 as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	# V247 : les petits objets qu'on peut prendre (là où on les a laissés aujourd'hui)
	if main.get("prises_v247") != null:
		main.prises_v247.ouvrir_piece(R, id)
		# V248 : ceux de la cave et de la pièce secrète aussi
		for an in annexes:
			main.prises_v247.ajouter_piece(an[0], str(an[1]))
	# V169 : dans un arbre-maison de l'Île Crayonnée, la pièce est dessinée comme l'île (le coloriage)
	Sud169.apres(self)
	print("ILE_MANGA_V81: maison %s (%s, %s) construite en %d ms" % [id, style, scenario, Time.get_ticks_msec() - t0])
	return [R.P(R.door_x, 0.05, d * 0.5 - 1.1), R.xf0.basis * Vector3(0, 0, -1)]


## V250 : le milieu de la pièce où l'on est (la scène, loin sous la mer, ou la boutique bâtie sur place).
func centre() -> Vector3:
	return R.xf0.origin if R != null and cur.get("sur_place", null) is Transform3D else STAGE


func state() -> Dictionary:
	var id: String = str(cur.get("id", ""))
	if not etat.has(id):
		etat[id] = {}
	return etat[id]


# =================================================================== ce que les scénarios utilisent

## Une interaction dans la maison (pos : dans le monde).
func act(pos: Vector3, text: String, cb: Callable, radius: float = 1.3, when: Callable = Callable(), vr: String = "") -> Dictionary:
	var it := {"id": "m81_%d" % _its.size(), "pos": pos, "radius": radius, "text": text, "vr": vr if vr != "" else text.replace("E : ", "Gâchette : "), "call": cb}
	if when.is_valid():
		it["when"] = when
	_its.append(it)
	var dj: Node = main.get("donjon_v35")
	if dj != null:
		dj._interactions.append(it)
	return it


## Un habitant de la maison. role : "homme", "femme", "vieux", "vieille", "garcon", "fille"
## (ou un id de fiche) ; x, z, yaw en repère de la pièce.
func person(role: String, x: float, z: float, yaw: float, pose: String, nom: String = "") -> Node:
	# V88 : chez les petits Moaïs, les habitants sont des petits Moaïs
	if str(ctx.get("style", "")) == "moai":
		var Mini = load("res://scripts/pnj/mini_moai_v88.gd")
		return person_moai(nom if nom != "" else str(Mini.NOMS[(ctx["rng"] as RandomNumberGenerator).randi() % Mini.NOMS.size()]), x, z, yaw, pose, {"h": 0.75 if role in ["garcon", "fille"] else 1.0})
	# V227 : sur Ysmara, les clients d'une boutique sont des gens de la ville (pas des gens de notre monde)
	if bool(cur.get("ysmara", false)):
		var fy: Node = _person_ysmara(x, z, yaw, pose)
		if fy != null:
			return fy
	# V271 : sur Maréa, les gens dans une maison sont des Ondins (des voisins, ou des gens du village)
	if bool(cur.get("marea", false)):
		var fm: Node = load(MAREA_V271).person(self, role, x, z, yaw, pose, nom)
		if fm != null:
			return fm
	var prof: Dictionary = Gens.pick(str(ctx["style"]), role, ctx["rng"])
	if nom == "":
		nom = Gens.prenom(str(ctx["style"]), role, ctx["rng"])
	prof["nom"] = nom
	var face: Vector3 = Basis(Vector3.UP, deg_to_rad(yaw)) * Vector3(0, 0, 1)
	var y: float = 0.0
	var f: Node = Figurant.spawn(room, main, prof, R.P(x, y, z), face, pose)
	people.append(f)
	return f


## V227 : un habitant de la ville d'Ysmara où est la porte (pas celui qui tient la boutique, pas deux fois
## le même) ; null s'il n'en reste pas.
func _person_ysmara(x: float, z: float, yaw: float, pose: String) -> Node:
	var pl: Variant = main.get("planete_v222")
	if pl == null:
		return null
	var pris: Array = [str(cur.get("proprio", "")), str(cur.get("owner", ""))]
	for f0 in people:
		if is_instance_valid(f0) and f0.get("npc") != null and is_instance_valid(f0.npc):
			pris.append(str((f0.npc.get("profile") as Dictionary).get("id", "")))
	for chef in [pl.get("nyctals"), pl.get("givres"), pl.get("trognes"), pl.get("eclats"), pl.get("lunegarde")]:
		if chef == null or not is_instance_valid(chef) or not chef.contains(cur["door"]):
			continue
		var libres: Array = []
		for h in chef.habitants:
			if is_instance_valid(h) and not (str((h.get("profile") as Dictionary).get("id", "")) in pris):
				libres.append(h)
		if libres.is_empty():
			return null
		var n: Node = libres[(ctx["rng"] as RandomNumberGenerator).randi() % libres.size()]
		var p: Dictionary = (n.get("profile") as Dictionary).duplicate(true)
		var face: Vector3 = Basis(Vector3.UP, deg_to_rad(yaw)) * Vector3(0, 0, 1)
		var f: Node = Figurant.spawn(room, main, p, R.P(x, 0.0, z), face, pose)
		people.append(f)
		return f
	return null


## V88 : un petit Moaï (pnj/mini_moai_v88.gd), à la place d'un habitant ; x, z, yaw en repère de la pièce.
func person_moai(nom: String, x: float, z: float, yaw: float, pose: String = "debout", opts: Dictionary = {}) -> Node:
	var face: Vector3 = Basis(Vector3.UP, deg_to_rad(yaw)) * Vector3(0, 0, 1)
	var Mini = load("res://scripts/pnj/mini_moai_v88.gd")
	var f: Node = Mini.spawn(room, main, nom, R.P(x, 0.0, z), face, pose, opts)
	people.append(f)
	return f


## Parler à un habitant : la fenêtre de dialogue (cb reçoit l'id du choix).
func talk(f: Node, text: String, choices: Array, cb: Callable, mood: String = "de bonne humeur") -> void:
	if _talk_with != null and is_instance_valid(_talk_with) and _talk_with != f:
		_talk_with.end_talk()
	_talk_with = f
	f.begin_talk()
	var who: String = str(f.npc.get("display_name"))
	main.ask_v69(f.npc, who, mood, text, choices, cb)


## Fin de conversation (le bouton « Au revoir » ou un choix qui ferme).
func close_talk() -> void:
	main._close_dialogue_v31()
	if _talk_with != null and is_instance_valid(_talk_with):
		_talk_with.end_talk()
	_talk_with = null


## V116 : le nom pour « parler à » : le prénom ; avec son titre (« Papi Anatole », « Le vieux Émile »,
## « Maître Philémon »), pas « Le » tout seul.
static func nom_court(n: String) -> String:
	var parts: PackedStringArray = n.strip_edges().split(" ", false)
	if parts.size() > 2 and parts[0] in ["Le", "La", "le", "la"]:
		return parts[0] + " " + parts[1] + " " + parts[2]
	if parts.size() > 1 and TITRES_V117.has(parts[0].trim_prefix("l'")):
		return parts[0] + " " + parts[1]
	if parts.size() > 1 and parts[0] in ["le", "la"]:
		return parts[1]
	return parts[0] if parts.size() > 0 else n


## L'interaction « parler » au-dessus d'un habitant.
func talk_spot(f: Node, cb: Callable, text: String = "") -> Dictionary:
	var nm: String = nom_court(str(f.npc.get("display_name")))
	var lab: String = "E : parler à " + nm
	if nm.begins_with("le "):
		lab = "E : parler au " + nm.substr(3)          # V117 : « au Docteur Aurèle », pas « à le »
	var it: Dictionary = act(f.npc.global_position + Vector3.UP * 0.05, text if text != "" else lab, cb, 1.7)
	it["suit"] = f.npc
	return it


func say(text: String, seconds: float = 5.0) -> void:
	var dj: Node = main.get("donjon_v35")
	if dj != null:
		dj._say(text, seconds)
	else:
		main._show_message_v28(text)


## Donner des objets au joueur (avec le message qui va bien).
func give(items: Array, intro: String = "") -> void:
	var inv: Node = main.get("inventory_v28")
	if inv == null:
		return
	var names: Array = []
	var lost: bool = false
	for e in items:
		var id: String = str(e[0])
		var n: int = int(e[1])
		if not inv.ITEMS.has(id):
			continue
		var got: int = int(inv.add(id, n))
		if got < n:
			lost = true
			# V83 : ce qui ne rentre pas dans le sac est gardé de côté (rendu dès qu'il y a de la place)
			pending.append([id, n - got])
		if got <= 0:
			continue
		var nm: String = str(inv.ITEMS[id]["art"]) if got <= 1 else ("%d pièces" % got if id == "piece" else "%d × %s" % [got, str(inv.ITEMS[id]["name"]).to_lower()])
		names.append(nm)
	if names.is_empty() and not lost:
		return
	main.sfx("ramasse")
	var msg: String = intro + ("Tu reçois : " + ", ".join(names) + "." if not names.is_empty() else "")
	if lost:
		msg += " (Ton sac est plein : le reste t'attend, tu le récupéreras dès qu'il y aura de la place.)"
	say(msg.strip_edges(), 6.0)


## Un vrai coffre (il s'ouvre, une fois pour toutes) ; loot : [[id, n], …].
func chest(x: float, z: float, yaw: float, loot: Array, key: String = "coffre", text: String = "E : ouvrir le coffre", piece: Variant = null) -> Node3D:
	# V84 : `piece` = la pièce où poser le coffre (la cave, la pièce secrète) ; sinon la pièce principale
	var PR = piece if piece != null else R
	var ob: Node = main.get("objets_v66")
	var root := Node3D.new()
	root.name = "Coffre_v81"
	room.add_child(root)
	root.global_transform = PR.L(x, 0, z, yaw)
	var body := MeshInstance3D.new()
	var hinge := Node3D.new()
	hinge.position = Vector3(0, 0.46, -0.275)
	root.add_child(hinge)
	var lid := MeshInstance3D.new()
	if ob != null and ob.has_method("_chest_mesh"):
		body.mesh = ob._chest_mesh("corps")
		lid.mesh = ob._chest_mesh("couvercle")
	root.add_child(body)
	hinge.add_child(lid)
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.92, 0.72, 0.57)
	cs.shape = bs
	cs.position = Vector3(0, 0.36, 0)
	sb.add_child(cs)
	root.add_child(sb)
	PR.reserve(x, z, 1.1, 0.8)
	var st: Dictionary = state()
	if bool(st.get(key, false)):
		hinge.rotation.x = -1.95
		return root
	var front: Vector3 = root.global_transform * Vector3(0, 0, 0.95)
	var open_cb := func() -> void:
		if bool(state().get(key, false)):
			return
		state()[key] = true
		main.sfx("coffre", root.global_position)
		var tw := room.create_tween()
		tw.tween_property(hinge, "rotation:x", -1.95, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if main.has_method("jingle"):
			main.jingle("decouverte")
		if ob != null and ob.has_method("_sparkle"):
			ob._sparkle(root.global_transform * Vector3(0, 0.6, 0))
		give(loot, "")
		var pr: Node = main.get("progression_v63")
		if pr != null and pr.has_method("on_chest"):
			pr.on_chest(root.global_position + Vector3.UP * 0.6)
	var still := func() -> bool:
		return not bool(state().get(key, false))
	act(front, text, open_cb, 1.4, still)
	return root


## Le butin d'une maison (toujours le même pour une maison donnée) : des pièces, un objet de
## la région, parfois une petite clé ou un trésor.
func loot(rich: float = 1.0) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(ctx.get("id", "")) + "butin")
	var reg: String = Scenes.region(str(ctx.get("style", "")))
	var ob: Node = main.get("objets_v66")
	var table: Array = [[10, 20], ["pomme", "baies"]]
	if ob != null:
		table = ob.COFFRE_BUTIN.get(reg, ob.COFFRE_BUTIN["village"])
	var out: Array = [["piece", int(rng.randi_range(int(table[0][0]), int(table[0][1])) * rich)]]
	var items: Array = table[1]
	out.append([str(items[rng.randi() % items.size()]), rng.randi_range(1, 2)])
	var r: float = rng.randf()
	if r < 0.18 * rich:
		out.append(["petite_cle", 1])
	elif r < 0.3 * rich:
		out.append([["perle", "rubis", "piece_or", "bague"][rng.randi() % 4], 1])
	return out


## Mis dehors (« Allez, ouste ! ») : on ressort, et la maison s'en souvient.
func expel(text: String = "") -> void:
	state()["chasse"] = true
	# V120 : se faire mettre dehors, ça se sait
	Pop120.gagne(Pop120.region_maison(cur), "dehors")
	await get_tree().create_timer(0.8).timeout
	leave(text)


## V120 : une bonne action dans une maison ou un grand lieu (une quête, un service rendu) :
## la popularité de l'île monte. `quoi` : "bonne_action" (une quête) ou "animal" (soigner une bête).
func bonne_action_v120(quoi: String = "bonne_action") -> void:
	if cur.is_empty():
		return
	Pop120.gagne(Pop120.region_maison(cur), quoi)


func _porte_close_txt(who: String) -> String:
	var r := RandomNumberGenerator.new()
	r.randomize()
	if who != "":
		return [
			"Tu frappes chez %s. Un rideau bouge… puis plus rien. On ne t'ouvrira pas." % who,
			"Toc toc. Derrière la porte, la voix de %s : « Pas toi. Pas après ce que tu as fait. »" % who,
			"Tu frappes. %s entrouvre, te reconnaît, et referme aussitôt. Clac." % who,
		][r.randi() % 3]
	return [
		"Tu frappes. On chuchote derrière la porte : « C'est lui… ne réponds pas. » Personne n'ouvre.",
		"Les volets se ferment au moment où tu approches. Ici, on n'ouvre pas aux gens qui ont mauvaise réputation.",
		"Toc toc. Silence. Puis un verrou qu'on tourne… dans le mauvais sens.",
	][r.randi() % 3]


## Ne fait rien (sert à clore proprement un bloc de lambda avant d'autres arguments).
func noop() -> void:
	pass


func end_talk_hook() -> void:
	if _talk_with != null and is_instance_valid(_talk_with):
		_talk_with.end_talk()
	_talk_with = null


# =================================================================== sauvegarde

## V83 : rendre ce qui attendait (sac plein), dès qu'il y a de la place.
func _pending_tick(delta: float) -> void:
	if pending.is_empty() or busy:
		return
	_pending_t -= delta
	if _pending_t > 0.0:
		return
	_pending_t = 3.0
	var inv: Node = main.get("inventory_v28")
	if inv == null:
		return
	var names: Array = []
	var still: Array = []
	for e in pending:
		var id: String = str(e[0])
		var n: int = int(e[1])
		var got: int = int(inv.add(id, n)) if inv.ITEMS.has(id) else n
		if got > 0 and inv.ITEMS.has(id):
			names.append(str(inv.ITEMS[id]["art"]) if got <= 1 else ("%d pièces" % got if id == "piece" else "%d × %s" % [got, str(inv.ITEMS[id]["name"]).to_lower()]))
		if got < n:
			still.append([id, n - got])
	pending = still
	if not names.is_empty():
		main.sfx("ramasse")
		say("Tu récupères ce que tu n'avais pas pu porter : " + ", ".join(names) + ".", 5.0)


func serialize() -> Dictionary:
	return {"etat": etat.duplicate(true), "en_attente": pending.duplicate(true)}


func load_data(d: Dictionary) -> void:
	etat = (d.get("etat", {}) as Dictionary).duplicate(true)
	pending = (d.get("en_attente", []) as Array).duplicate(true)
