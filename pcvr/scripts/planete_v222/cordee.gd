extends "res://scripts/compagnons_v71.gd"
## V237 : la cordée du joueur sur Ysmara — deux ou trois Sondeurs de Vertige choisis parmi les sept de la
## Guilde (Onyx, Druse, Fulgurite, Jais, Grenat, Tuf, Géode). Même gestionnaire que les compagnons de
## Montjoie (compagnons_v71 : recruter, renvoyer, la sauvegarde, l'évanouissement, les bavardages, jamais
## deux bulles à la fois), mais :
##  - les compagnons sont des Éclats (allie_eclat_v237.gd), pris dans eclats.gd (« island » : by_id) ;
##  - ce nœud vit sous les Éclats : quand on rentre chez nous, la cordée attend à Vertige (endormie avec
##    Ysmara), et elle nous retrouve au retour ;
##  - les lieux qui font parler : Vertige, le bord du Gouffre, les récifs, la nuit, le Premier Palier (V238).

const AllieEclat = preload("res://scripts/allie_eclat_v237.gd")
const HABITANTS := "res://scripts/pnj/eclats_habitants_v236.gd"
const RECRUES := ["onyx", "druse", "fulgurite", "jais", "grenat", "tuf", "geode"]

var planete: Node
var saluer: bool = true                # faux : la réplique du départ est dite dans la conversation
var _profils: Dictionary = {}


func setup_cordee(main_node: Node, chef: Node, pl: Node) -> void:
	main = main_node
	island = chef
	planete = pl
	name = "Cordee_v237"
	_rng.randomize()
	add_to_group("cordee_v237")
	var hero: Node = main.get("hero_v28")
	if hero != null and hero.has_signal("fainted") and not hero.fainted.is_connected(on_faint):
		hero.fainted.connect(on_faint)


## La fiche d'un Sondeur : celle de l'habitant s'il est né, sinon celle du fichier des habitants.
func _profile_of(id: String) -> Dictionary:
	var n: Node3D = _npc_of(id)
	if n != null and n.get("profile") is Dictionary:
		return n.get("profile")
	if _profils.is_empty() and ResourceLoader.exists(HABITANTS):
		for p in load(HABITANTS).all_profiles():
			_profils[str(p["id"])] = p
	return _profils.get(id, {"id": id, "nom": id.capitalize()})


func nom_de(id: String) -> String:
	return str(_profile_of(id).get("nom", id.capitalize()))


func _spawn(id: String, from_npc: bool, greet: bool) -> void:
	var prof: Dictionary = _profile_of(id)
	var a: Node3D = AllieEclat.new()
	add_child(a)
	a.setup(main, self, id, prof, order.find(id))
	allies[id] = a
	var n: Node3D = _npc_of(id)
	if from_npc and n != null and n.visible and n.global_position.distance_to(_player_feet()) < 30.0:
		a.global_position = n.global_position
		a.rotation.y = n.rotation.y
	else:
		a.teleport_near_player()
	_hide_npc(n)
	if greet and saluer:
		a.say("recruter", true)


func _place_key() -> String:
	var p: Vector3 = _player_feet()
	var keys: Array = []
	if planete != null and planete.has_method("en_gouffre") and bool(planete.en_gouffre(p)):
		keys.append("donjon")
	elif planete != null and planete.has_method("dedans") and bool(planete.dedans()):
		keys.append("vertige")
	elif island != null and island.has_method("contains") and bool(island.call("contains", p)):
		var v: Node = island.get("ville")
		if v != null and v.has_method("zone_at") and str(v.zone_at(p)) == "ve_gouffre":
			keys.append("gouffre")
		else:
			keys.append("vertige")
	else:
		keys.append("recifs")
	if planete != null and planete.get("ciel") != null and planete.ciel != null and float(planete.ciel.get("jour")) < 0.35:
		keys.append("nuit")
	return keys[_rng.randi() % keys.size()]


func _process(delta: float) -> void:
	# la cordée ne vit que sur Ysmara, la ville construite (pas pendant le voyage)
	if planete == null or str(planete.get("lieu")) != "ysmara" or island == null or island.get("ville") == null or not bool(island.ville.construite):
		return
	super._process(delta)


func _dungeon_check() -> void:
	pass


## Les Sondeurs ne sortent pas d'Ysmara : on ne les recrute que là-bas, et ce nœud dort avec Ysmara.
func recruit(id: String) -> bool:
	if not RECRUES.has(id):
		return false
	return super.recruit(id)
