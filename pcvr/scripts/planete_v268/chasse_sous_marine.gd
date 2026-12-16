extends Node3D
## V276 : la chasse sous-marine de Maréa (le fusil harpon, en plongée) et les dangers de la mer.
##  - Les proies : autour du plongeur, des poissons du coin (ceux que la ligne prendrait là : lagune, récif, tombant,
##    large, eaux froides du Nord ; l'heure compte). Ils nagent tranquilles ; si l'on fonce sur eux, ils filent ;
##    si l'on reste immobile, ils approchent (l'agachon des chasseurs). Un tir raté les effraie.
##  - Le fusil harpon (court : 5 m, poissons jusqu'à 8 kg ; long : 7,5 m, jusqu'à 40 kg). Clic (la gâchette au
##    casque) : la flèche part où l'on vise, au bout de son fil ; touché, le poisson revient avec elle et rejoint
##    le sac et le carnet (fishing_v32.prise_externe). Trop gros pour le fusil : il arrache la flèche et file.
##    Recharger prend un moment (on tend les sandows).
##  - Les dangers, légers près des villages, sérieux au large :
##     · les méduses (lagune, récif, près de la surface) piquent si on les frôle ; la combinaison protège ;
##     · les murènes, dans leurs trous du récif et du tombant : la tête dehors, elles ouvrent et ferment la gueule ;
##       qui passe trop près se fait mordre ; un harpon les renvoie au fond du trou (on ne les tue pas) ;
##     · les requins du large : ils viennent quand on chasse longtemps au large, et vite quand un poisson saigne ;
##       ils tournent, approchent, chargent et mordent ; un coup de harpon ou de poing les fait fuir ; un requin
##       qui charge arrache la prise qui revient au bout du fil.
##  - Le sang : seulement en « Public averti » (un nuage rouge) ; en « Tout public », des écailles et des bulles.

const Peche = preload("res://scripts/planete_v268/peche_marea.gd")
const Public = preload("res://scripts/public_v111.gd")
const ObjetsPeche = preload("res://scripts/planete_v268/objets_peche.gd")

const FUSILS := {
	"fusil_harpon": {"portee": 5.0, "max_kg": 8.0, "recharge": 1.6},
	"fusil_harpon_long": {"portee": 7.5, "max_kg": 40.0, "recharge": 2.4},
}
const VITESSE_FLECHE: float = 22.0
const NB_PROIES: int = 7
const NB_MEDUSES: int = 4
const NB_MURENES: int = 3
## (pas de proie de cette espèce : trop petite pour le harpon, trop rare, ou ce n'est pas un poisson)
const PAS_AU_HARPON := ["sardine", "vieille_botte", "lune_argent", "espadon"]

var main: Node
var monde: Node3D                      # marea.gd
var centre: Vector3
var proies: Array = []                 # {node, id, kg, lg, pos, dir, vit, peur, t, prise}
var meduses: Array = []                # {node, mat, base, t}
var murenes: Array = []                # {node, tete, gueule, trou, dir, cache, cd, t}
var requins: Array = []                # {node, mat, pos, dir, state, timer, cd}
var tir: Dictionary = {}               # {etat, pos, dir, dist, portee, proie, fusil}
var recharge: float = 0.0
var sang_t: float = 0.0                # un poisson saigne (attire les requins)
var sang_pos: Vector3 = Vector3.INF
var au_large_t: float = 0.0            # depuis quand le plongeur chasse au large
var stats := {"harpon": 0, "piqures": 0, "morsures": 0, "requins": 0}
var dernier_nuage: Color = Color(0, 0, 0, 0)  # (les tests : la couleur du dernier nuage, sang ou écailles)
var _rng := RandomNumberGenerator.new()
var _clock: float = 0.0
var _fleche: Node3D
var _fil: MeshInstance3D
var _tips: Dictionary = {}
var _meduse_cd: float = 0.0
var _peuple_clock: float = 0.0


func setup(m: Node, mo: Node3D, c: Vector3) -> void:
	main = m
	monde = mo
	centre = c
	name = "Chasse_sous_marine_v276"
	_rng.seed = 2760
	_fleche = _modele_fleche()
	_fleche.visible = false
	add_child(_fleche)
	_fil = MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = 0.004
	cy.bottom_radius = 0.004
	cy.height = 1.0
	cy.radial_segments = 4
	_fil.mesh = cy
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.85, 0.85, 0.8)
	_fil.material_override = fm
	_fil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_fil.top_level = true
	_fil.visible = false
	add_child(_fil)


# =================================================================== où en est le plongeur

func _mer() -> Node:
	return main.get("mer_v55") if main != null else null


## Le plongeur est sous l'eau, sur Maréa.
func plonge() -> bool:
	var m: Node = _mer()
	return visible and m != null and bool(m.swimming) and bool(m.under)


func _joueur() -> Vector3:
	return main._player_pos_v27() + Vector3.UP * 0.9


func _fond(x: float, z: float) -> float:
	return monde.hauteur(x, z) if monde != null else -30.0


func _mer_y() -> float:
	var m: Node = _mer()
	return float(m.eau) if m != null else -0.42


## Le fusil tenu en main (ou "").
func fusil() -> String:
	var inv: Node = main.get("inventory_v28") if main != null else null
	if inv == null:
		return ""
	var e: String = str(inv.equipped)
	return e if FUSILS.has(e) else ""


func _combinaison() -> bool:
	var inv: Node = main.get("inventory_v28")
	return inv != null and int(inv.count("combinaison")) > 0


func _dire(t: String, duree: float = 3.0) -> void:
	if main != null and main.has_method("_show_message_v28"):
		main._show_message_v28(t)
		main.message_clock_v28 = duree


func _astuce(cle: String, t: String) -> void:
	if _tips.has(cle):
		return
	_tips[cle] = true
	_dire(t, 6.0)


# =================================================================== chaque image

func tick(delta: float) -> void:
	if not visible or main == null:
		return
	_clock += delta
	recharge = maxf(recharge - delta, 0.0)
	sang_t = maxf(sang_t - delta, 0.0)
	_meduse_cd = maxf(_meduse_cd - delta, 0.0)
	if not plonge():
		# hors de l'eau : la flèche revient, les bêtes se dispersent doucement
		if not tir.is_empty():
			_fin_tir()
		au_large_t = 0.0
		_vider_requins()
		return
	var p: Vector3 = _joueur()
	var ici: Array = Peche.ou(centre, p)
	var zone: String = str(ici[0])
	if fusil() != "":
		_astuce("fusil", "Le fusil harpon : vise et tire (clic ; la gâchette au casque). Approche doucement : les poissons filent si tu fonces, ils s'approchent si tu restes immobile." if not bool(main.xr_active) else "Le fusil harpon : vise avec la main droite, la gâchette tire. Approche doucement : les poissons filent si tu fonces.")
	au_large_t = au_large_t + delta if zone == "large" else maxf(au_large_t - delta * 2.0, 0.0)
	_peuple_clock -= delta
	if _peuple_clock <= 0.0:
		_peuple_clock = 0.5
		_peupler(p, ici)
	_tick_proies(delta, p)
	_tick_meduses(delta, p)
	_tick_murenes(delta, p)
	_tick_requins(delta, p, zone)
	_tick_tir(delta, p)


# =================================================================== peupler autour du plongeur

func _peupler(p: Vector3, ici: Array) -> void:
	var zone: String = str(ici[0])
	# les proies trop loin s'en vont ; d'autres arrivent
	for i in range(proies.size() - 1, -1, -1):
		var f: Dictionary = proies[i]
		if (f["pos"] as Vector3).distance_to(p) > 40.0 and not bool(f["prise"]):
			(f["node"] as Node).queue_free()
			proies.remove_at(i)
	if proies.size() < NB_PROIES:
		var t56: Node = main.get("temps_v56")
		var h: float = float(t56.hour) if t56 != null else 12.0
		var w: Dictionary = Peche.poids_especes(zone, bool(ici[1]), str(ici[2]), h, "")
		for k in PAS_AU_HARPON:
			w.erase(k)
		var total: float = 0.0
		for id in w:
			total += float(w[id])
		if total > 0.0:
			var r: float = _rng.randf() * total
			var choisi: String = ""
			for id2 in w:
				r -= float(w[id2])
				if r <= 0.0:
					choisi = id2
					break
			if choisi == "":
				choisi = w.keys()[0]
			var q: Vector3 = _point_autour(p, 12.0, 24.0)
			if q != Vector3.INF:
				_nouvelle_proie(choisi, q)
	# les méduses : près de la surface, dans la lagune et sur le récif
	for i2 in range(meduses.size() - 1, -1, -1):
		var m: Dictionary = meduses[i2]
		if (m["base"] as Vector3).distance_to(p) > 45.0:
			(m["node"] as Node).queue_free()
			meduses.remove_at(i2)
	if meduses.size() < NB_MEDUSES and (zone == "lagune" or zone == "recif"):
		var q2: Vector3 = _point_autour(p, 14.0, 30.0)
		if q2 != Vector3.INF:
			q2.y = _mer_y() - _rng.randf_range(0.8, 3.5)
			if q2.y > _fond(q2.x, q2.z) + 1.0:
				_nouvelle_meduse(q2)
	# les murènes : dans des trous, au fond du récif et du tombant
	for i3 in range(murenes.size() - 1, -1, -1):
		var mu: Dictionary = murenes[i3]
		if (mu["trou"] as Vector3).distance_to(p) > 45.0:
			(mu["node"] as Node).queue_free()
			murenes.remove_at(i3)
	if murenes.size() < NB_MURENES and (zone == "recif" or zone == "tombant"):
		for essai in range(6):
			var a: float = _rng.randf() * TAU
			var d: float = _rng.randf_range(10.0, 26.0)
			var x: float = p.x + cos(a) * d
			var z: float = p.z + sin(a) * d
			var y: float = _fond(x, z)
			if y < _mer_y() - 3.0 and y > _mer_y() - 40.0 and str(Peche.ou(centre, Vector3(x, y, z))[0]) in ["recif", "tombant"]:
				_nouvelle_murene(Vector3(x, y, z))
				break


## Un point d'eau libre autour du plongeur (entre le fond et la surface), ou INF.
func _point_autour(p: Vector3, dmin: float, dmax: float) -> Vector3:
	for essai in range(8):
		var a: float = _rng.randf() * TAU
		var d: float = _rng.randf_range(dmin, dmax)
		var x: float = p.x + cos(a) * d
		var z: float = p.z + sin(a) * d
		var bas: float = _fond(x, z) + 0.8
		var haut: float = _mer_y() - 1.0
		if haut - bas < 0.6:
			continue
		var y: float = clampf(p.y + _rng.randf_range(-3.0, 3.0), bas, haut)
		return Vector3(x, y, z)
	return Vector3.INF


# =================================================================== les proies

func _nouvelle_proie(id: String, q: Vector3) -> void:
	var e: Dictionary = Peche.ESPECES.get(id, {})
	var pw: Array = e.get("poids", [0.5, 2.0])
	var kg: float = snappedf(_rng.randf_range(float(pw[0]), float(pw[1])), 0.05)
	var n: Node3D = main.inventory_v28.make_model(id)
	if n == null:
		return
	n.name = "Proie_" + id
	# (les modèles des poissons ont la tête vers -X : on les tourne pour nager vers -Z)
	var pivot := Node3D.new()
	pivot.name = "Proie_v276"
	pivot.add_child(n)
	n.rotation = Vector3(0, -PI * 0.5, 0)
	var lg: float = clampf(0.42 * pow(maxf(kg, 0.05), 1.0 / 3.0), 0.15, 1.8)
	n.scale = Vector3.ONE * (lg / maxf(_longueur_modele(id), 0.1))
	pivot.top_level = true
	add_child(pivot)
	pivot.global_position = q
	var a: float = _rng.randf() * TAU
	proies.append({"node": pivot, "id": id, "kg": kg, "lg": lg, "pos": q, "dir": Vector3(cos(a), 0.0, sin(a)), "vit": 0.6,
		"peur": 0.0, "t": _rng.randf() * 10.0, "prise": false})


func _longueur_modele(id: String) -> float:
	if ObjetsPeche.POISSONS.has(id):
		return float(ObjetsPeche.POISSONS[id][2])
	return 0.3


func _tick_proies(delta: float, p: Vector3) -> void:
	var m: Node = _mer()
	var vit_plongeur: float = (m._vel as Vector3).length() if m != null else 0.0
	for f in proies:
		if bool(f["prise"]):
			continue
		var pos: Vector3 = f["pos"]
		var dir: Vector3 = f["dir"]
		f["t"] = float(f["t"]) + delta
		f["peur"] = maxf(float(f["peur"]) - delta, 0.0)
		var loin: float = pos.distance_to(p)
		var vit: float = 0.55
		var voulu: Vector3 = dir
		if loin < 3.5 and vit_plongeur > 1.3:
			f["peur"] = 2.5
		if float(f["peur"]) > 0.0:
			# il file, à l'opposé du plongeur
			voulu = (pos - p).normalized()
			vit = 3.6
		elif loin < 7.0 and vit_plongeur < 0.35:
			# le plongeur ne bouge pas : il vient voir, puis tourne autour
			var vers: Vector3 = (p - pos).normalized()
			voulu = (vers * (1.0 if loin > 3.0 else -0.3) + vers.cross(Vector3.UP) * 0.8).normalized()
			vit = 0.45
		else:
			# il flâne
			var a: float = sin(float(f["t"]) * 0.37) * 0.8
			voulu = dir.rotated(Vector3.UP, a * delta)
		dir = dir.slerp(voulu, clampf(delta * 2.5, 0.0, 1.0)).normalized()
		dir.y = clampf(dir.y, -0.35, 0.35)
		dir = dir.normalized()
		pos += dir * vit * delta
		pos.y = clampf(pos.y, _fond(pos.x, pos.z) + 0.5, _mer_y() - 0.6)
		f["pos"] = pos
		f["dir"] = dir
		var node: Node3D = f["node"]
		if Vector2(dir.x, dir.z).length() > 0.05:
			node.global_transform = Transform3D(Basis.looking_at(dir, Vector3.UP), pos)
		else:
			node.global_position = pos


## Un tir (raté ou non) près d'eux : les poissons voisins s'effraient.
func _effrayer(q: Vector3, r: float) -> void:
	for f in proies:
		if not bool(f["prise"]) and (f["pos"] as Vector3).distance_to(q) < r:
			f["peur"] = 2.5


# =================================================================== le fusil harpon

## Viser : d'où part la flèche, et vers où.
func _visee() -> Array:
	if bool(main.xr_active) and main.get("right_hand") != null:
		var rh: Node3D = main.right_hand
		return [rh.global_position, -rh.global_basis.z]
	var cam: Camera3D = get_viewport().get_camera_3d()
	var dir: Vector3 = -cam.global_basis.z if cam != null else Vector3.FORWARD
	return [_joueur() + Vector3.UP * 0.25 + dir * 0.4, dir]


## Tirer (le clic, la gâchette). Vrai si la flèche est partie.
func tirer() -> bool:
	var fu: String = fusil()
	if fu == "" or not plonge():
		return false
	if not tir.is_empty():
		return false
	if recharge > 0.0:
		_dire("Tu tends les sandows… le fusil n'est pas encore armé.", 1.5)
		return false
	var v: Array = _visee()
	tir = {"etat": "vol", "pos": v[0], "dir": (v[1] as Vector3).normalized(), "dist": 0.0, "portee": float(FUSILS[fu]["portee"]), "proie": {}, "fusil": fu, "depart": v[0]}
	_fleche.visible = true
	if main.has_method("sfx"):
		main.sfx("fleche_piege", v[0], -2.0)
	return true


func _tick_tir(delta: float, p: Vector3) -> void:
	if tir.is_empty():
		_fil.visible = false
		return
	var arme: Vector3 = (_visee()[0] as Vector3)
	match str(tir["etat"]):
		"vol":
			var a: Vector3 = tir["pos"]
			var pas: float = minf(VITESSE_FLECHE * delta, float(tir["portee"]) - float(tir["dist"]))
			var b: Vector3 = a + (tir["dir"] as Vector3) * pas
			tir["dist"] = float(tir["dist"]) + pas
			# une proie sur le trajet ?
			for f in proies:
				if bool(f["prise"]):
					continue
				if _dist_segment(f["pos"], a, b) < 0.1 + float(f["lg"]) * 0.32:
					_touche_proie(f, b)
					break
			if str(tir["etat"]) == "vol":
				for mu in murenes:
					if not bool(mu["cache"]) and _dist_segment((mu["tete"] as Node3D).global_position, a, b) < 0.28:
						_touche_murene(mu)
						tir["etat"] = "retour"
						break
			if str(tir["etat"]) == "vol":
				for r in requins:
					if str(r["state"]) != "parti" and _dist_segment(r["pos"], a, b) < 0.7:
						_touche_requin(r, a)
						tir["etat"] = "retour"
						break
			tir["pos"] = b
			if str(tir["etat"]) == "vol":
				if b.y < _fond(b.x, b.z) + 0.05:
					tir["etat"] = "retour"
					if main.has_method("sfx"):
						main.sfx("touche_pierre", b, -6.0)
					_effrayer(b, 6.0)
				elif float(tir["dist"]) >= float(tir["portee"]) - 0.01:
					tir["etat"] = "retour"
					_effrayer(b, 5.0)
		"retour":
			var pos: Vector3 = tir["pos"]
			var vers: Vector3 = arme - pos
			var pas2: float = (5.0 if (tir["proie"] as Dictionary).is_empty() else 3.0) * delta
			if vers.length() <= pas2 + 0.3:
				_fin_tir()
				return
			pos += vers.normalized() * pas2
			tir["pos"] = pos
			var f2: Dictionary = tir["proie"]
			if not f2.is_empty():
				f2["pos"] = pos
				(f2["node"] as Node3D).global_position = pos
				# un requin qui charge, tout près : il arrache la prise
				for r2 in requins:
					if str(r2["state"]) == "charge" and (r2["pos"] as Vector3).distance_to(pos) < 2.5:
						_dire("Le requin t'arrache ta prise !", 3.0)
						(f2["node"] as Node).queue_free()
						proies.erase(f2)
						tir["proie"] = {}
						r2["state"] = "fuite"
						r2["timer"] = 4.0
						if main.has_method("sfx"):
							main.sfx("requin_morsure", pos)
						_nuage(pos)
						break
	# la flèche et son fil
	var dirf: Vector3 = tir["dir"] if str(tir["etat"]) == "vol" else ((tir["pos"] as Vector3) - arme).normalized()
	if dirf.length() < 0.1:
		dirf = Vector3.FORWARD
	_fleche.global_transform = Transform3D(Basis.looking_at(dirf, Vector3.UP if absf(dirf.y) < 0.95 else Vector3.RIGHT), tir["pos"])
	_poser_fil(arme, tir["pos"])


func _poser_fil(a: Vector3, b: Vector3) -> void:
	var d: Vector3 = b - a
	if d.length() < 0.05:
		_fil.visible = false
		return
	var up: Vector3 = d.normalized()
	var side: Vector3 = up.cross(Vector3.RIGHT if absf(up.x) < 0.9 else Vector3.FORWARD).normalized()
	_fil.global_transform = Transform3D(Basis(up.cross(side).normalized(), up * d.length(), side), (a + b) * 0.5)
	_fil.visible = true


func _touche_proie(f: Dictionary, ou: Vector3) -> void:
	var fu: Dictionary = FUSILS[str(tir["fusil"])]
	var nom: String = str(main.inventory_v28.ITEMS.get(f["id"], {}).get("name", f["id"]))
	if main.has_method("sfx"):
		main.sfx("touche_chair", ou, -2.0)
	_nuage(f["pos"])
	sang_t = 25.0
	sang_pos = f["pos"]
	_effrayer(f["pos"], 7.0)
	if float(f["kg"]) > float(fu["max_kg"]):
		# trop gros : il arrache la flèche et file
		f["peur"] = 4.0
		tir["etat"] = "retour"
		_dire("%s : trop gros pour ce fusil, il arrache la flèche et file (le fusil long tient les grosses pièces)." % nom, 3.5)
		return
	f["prise"] = true
	tir["proie"] = f
	tir["etat"] = "retour"
	_dire("Touché ! %s, au bout du fil." % nom, 2.0)


func _fin_tir() -> void:
	var f: Dictionary = tir.get("proie", {})
	if not f.is_empty():
		var id: String = f["id"]
		var kg: float = f["kg"]
		(f["node"] as Node).queue_free()
		proies.erase(f)
		if main.inventory_v28.can_accept([[id, 1]]):
			main.inventory_v28.add(id, 1)
			stats["harpon"] = int(stats["harpon"]) + 1
			var fi: Node = main.get("fishing_v32")
			var extra: String = fi.prise_externe(id, kg, "harpon") if fi != null and fi.has_method("prise_externe") else ""
			var nom: String = str(main.inventory_v28.ITEMS.get(id, {}).get("name", id))
			_dire("Au harpon : %s de %.1f kg !%s" % [nom, kg, extra], 3.0)
		else:
			_dire("Ton sac est plein : tu relâches le poisson.", 2.5)
	tir = {}
	recharge = float(FUSILS.get(fusil(), {"recharge": 1.6})["recharge"])
	_fleche.visible = false
	_fil.visible = false


static func _dist_segment(q: Vector3, a: Vector3, b: Vector3) -> float:
	var ab: Vector3 = b - a
	var l2: float = ab.length_squared()
	if l2 < 0.000001:
		return q.distance_to(a)
	var t: float = clampf((q - a).dot(ab) / l2, 0.0, 1.0)
	return q.distance_to(a + ab * t)


## Un poisson touché, un requin qui mord : du sang en « Public averti », des écailles et des bulles sinon.
func _nuage(q: Vector3) -> void:
	dernier_nuage = Color(0.55, 0.03, 0.04) if Public.averti() else Color(0.85, 0.92, 0.95)
	if main.get("combat_v28") == null:
		return
	if Public.averti():
		main.combat_v28.puff(q, Color(0.55, 0.03, 0.04))
		main.combat_v28.puff(q + Vector3(0.15, 0.1, 0.0), Color(0.42, 0.02, 0.03))
	else:
		main.combat_v28.puff(q, Color(0.85, 0.92, 0.95))


# =================================================================== les méduses

func _nouvelle_meduse(q: Vector3) -> void:
	var vie: Node = _mer().get("vie") if _mer() != null else null
	var root := Node3D.new()
	root.name = "Meduse_v276"
	root.top_level = true
	add_child(root)
	root.global_position = q
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/meduse_v55.gdshader")
	var teintes := [Color(0.85, 0.45, 0.8), Color(0.7, 0.5, 0.95), Color(0.95, 0.6, 0.55)]
	m.set_shader_parameter("tint", teintes[_rng.randi() % teintes.size()])
	m.set_shader_parameter("seed", _rng.randf() * 10.0)
	var bell := SphereMesh.new()
	bell.radius = 0.32
	bell.height = 0.38
	bell.is_hemisphere = true
	bell.radial_segments = 16
	bell.rings = 6
	var bi := MeshInstance3D.new()
	bi.mesh = bell
	bi.material_override = m
	root.add_child(bi)
	if vie != null and vie.has_method("_tentacle_mesh"):
		var tm: ShaderMaterial = m.duplicate()
		tm.set_shader_parameter("tentacle", 1.0)
		var ti := MeshInstance3D.new()
		ti.mesh = vie._tentacle_mesh()
		ti.material_override = tm
		ti.scale = Vector3.ONE * 0.65
		root.add_child(ti)
	meduses.append({"node": root, "mat": m, "base": q, "t": _rng.randf() * 10.0})


func _tick_meduses(delta: float, p: Vector3) -> void:
	for j in meduses:
		j["t"] = float(j["t"]) + delta
		var t: float = j["t"]
		var pulse: float = pow(maxf(sin(t * 1.7), 0.0), 3.0)
		(j["mat"] as ShaderMaterial).set_shader_parameter("pulse", pulse)
		var b: Vector3 = j["base"]
		# elles dérivent avec le courant, en pulsant
		b += Vector3(0.12, 0.0, 0.05) * delta
		j["base"] = b
		var q: Vector3 = b + Vector3(0.0, sin(t * 0.3) * 0.5 + pulse * 0.1, 0.0)
		(j["node"] as Node3D).global_position = q
		if _meduse_cd > 0.0:
			continue
		var rel: Vector3 = p - q
		var horiz: float = Vector2(rel.x, rel.z).length()
		if horiz < 0.75 and rel.y < 0.6 and rel.y > -1.5:
			_meduse_cd = 2.0
			if _combinaison() and _rng.randf() < 0.75:
				_dire("Une méduse glisse sur ta combinaison : rien senti.", 2.0)
				continue
			stats["piqures"] = int(stats["piqures"]) + 1
			if main.has_method("sfx"):
				main.sfx("meduse_pique", q)
			_dire("Une méduse ! Ça brûle. (Une combinaison protège.)", 2.5)
			if main.get("monstres_v36") != null and main.monstres_v36 != null:
				main.monstres_v36.hurt_player(1, q)
			if _mer() != null and _mer().has_method("push_player"):
				_mer().push_player(Vector3(rel.x, 0.2, rel.z).normalized() * 2.5)


# =================================================================== les murènes

func _nouvelle_murene(q: Vector3) -> void:
	var root := Node3D.new()
	root.name = "Murene_v276"
	root.top_level = true
	add_child(root)
	root.global_position = q
	var a: float = _rng.randf() * TAU
	root.rotation = Vector3(0, a, 0)
	# le trou : des blocs de récif de chaque côté et derrière, un bloc posé dessus ; l'ouverture devant (-Z)
	var roche := StandardMaterial3D.new()
	roche.albedo_color = Color(0.62, 0.58, 0.52)
	roche.roughness = 0.95
	if ResourceLoader.exists("res://assets/textures/mer/roche_recif.png"):
		roche.albedo_texture = load("res://assets/textures/mer/roche_recif.png")
		roche.uv1_triplanar = true
		roche.uv1_scale = Vector3(1.6, 1.6, 1.6)
	var blocs := [[Vector3(-0.5, 0.25, 0.1), Vector3(0.75, 0.6, 0.9)], [Vector3(0.52, 0.22, 0.15), Vector3(0.7, 0.55, 0.85)],
		[Vector3(0.0, 0.3, 0.62), Vector3(1.1, 0.7, 0.7)], [Vector3(0.0, 0.66, 0.2), Vector3(1.05, 0.45, 0.95)]]
	for bl in blocs:
		var s := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.5
		sm.height = 1.0
		sm.radial_segments = 9
		sm.rings = 6
		s.mesh = sm
		s.material_override = roche
		s.position = bl[0]
		s.scale = (bl[1] as Vector3) * _rng.randf_range(0.9, 1.1)
		s.rotation = Vector3(_rng.randf() * 0.4, _rng.randf() * TAU, _rng.randf() * 0.3)
		root.add_child(s)
	var ombre := MeshInstance3D.new()
	var om0 := SphereMesh.new()
	om0.radius = 0.2
	om0.height = 0.3
	ombre.mesh = om0
	var noir0 := StandardMaterial3D.new()
	noir0.albedo_color = Color(0.02, 0.03, 0.03)
	noir0.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ombre.material_override = noir0
	ombre.position = Vector3(0, 0.3, 0.05)
	ombre.scale = Vector3(1.2, 1.0, 0.5)
	root.add_child(ombre)
	# la murène : le corps sort du trou (vers -Z), la tête au bout, la mâchoire du bas qui s'ouvre
	var peau := StandardMaterial3D.new()
	peau.albedo_color = Color(0.26, 0.2, 0.12)
	peau.roughness = 0.55
	var tache := StandardMaterial3D.new()
	tache.albedo_color = Color(0.78, 0.7, 0.36)
	tache.roughness = 0.55
	var tete := Node3D.new()
	tete.name = "Tete"
	tete.position = Vector3(0, 0.3, -0.25)
	root.add_child(tete)
	var cou := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.08
	cm.height = 0.8
	cou.mesh = cm
	cou.material_override = peau
	cou.rotation = Vector3(PI * 0.5, 0, 0)
	cou.scale = Vector3(0.8, 1.0, 1.12)
	cou.position = Vector3(0, -0.02, 0.36)
	tete.add_child(cou)
	var crane := MeshInstance3D.new()
	var crm := SphereMesh.new()
	crm.radius = 0.085
	crm.height = 0.15
	crane.mesh = crm
	crane.material_override = peau
	crane.scale = Vector3(0.72, 1.08, 1.75)      # (une tête haute et étroite)
	tete.add_child(crane)
	for k2 in range(12):
		var t := MeshInstance3D.new()
		var tsm := SphereMesh.new()
		tsm.radius = 0.018
		tsm.height = 0.03
		t.mesh = tsm
		t.material_override = tache
		var cote: float = -1.0 if k2 % 2 == 0 else 1.0
		t.position = Vector3(cote * (0.052 if k2 % 3 != 0 else 0.03), 0.01 + (k2 % 3) * 0.03, 0.04 + k2 * 0.045)
		tete.add_child(t)
	var oeil := StandardMaterial3D.new()
	oeil.albedo_color = Color(0.9, 0.8, 0.3)
	oeil.roughness = 0.2
	for sx in [-1.0, 1.0]:
		var o := MeshInstance3D.new()
		var om := SphereMesh.new()
		om.radius = 0.012
		om.height = 0.024
		o.mesh = om
		o.material_override = oeil
		o.position = Vector3(sx * 0.045, 0.035, -0.05)
		tete.add_child(o)
	var gueule := Node3D.new()
	gueule.name = "Machoire"
	gueule.position = Vector3(0, -0.025, 0.02)
	tete.add_child(gueule)
	var mach := MeshInstance3D.new()
	var mm := BoxMesh.new()
	mm.size = Vector3(0.09, 0.025, 0.14)
	mach.mesh = mm
	mach.material_override = peau
	mach.position = Vector3(0, 0, -0.06)
	gueule.add_child(mach)
	murenes.append({"node": root, "tete": tete, "gueule": gueule, "trou": q, "dir": -root.global_basis.z, "cache": false, "cache_t": 0.0, "cd": 0.0, "t": _rng.randf() * 5.0, "mord": 0.0})


func _tick_murenes(delta: float, p: Vector3) -> void:
	for mu in murenes:
		mu["t"] = float(mu["t"]) + delta
		mu["cd"] = maxf(float(mu["cd"]) - delta, 0.0)
		mu["mord"] = maxf(float(mu["mord"]) - delta, 0.0)
		var tete: Node3D = mu["tete"]
		var gueule: Node3D = mu["gueule"]
		if bool(mu["cache"]):
			mu["cache_t"] = float(mu["cache_t"]) - delta
			tete.position = tete.position.lerp(Vector3(0, 0.3, 0.3), clampf(delta * 4.0, 0.0, 1.0))
			if float(mu["cache_t"]) <= 0.0:
				mu["cache"] = false
			continue
		# elle respire : la gueule s'ouvre et se ferme ; elle se balance un peu
		var t: float = mu["t"]
		var sortie: float = float(mu["mord"])
		tete.position = tete.position.lerp(Vector3(sin(t * 0.7) * 0.04, 0.3, -0.25 - sortie), clampf(delta * 8.0, 0.0, 1.0))
		gueule.rotation.x = 0.15 + 0.25 * maxf(sin(t * 1.9), 0.0) + (0.6 if float(mu["mord"]) > 0.0 else 0.0)
		var hd: Vector3 = tete.global_position
		var dist: float = hd.distance_to(p)
		if dist < 2.6:
			_astuce("murene", "Une murène, dans son trou : elle ouvre la gueule pour respirer. Ne passe pas trop près…")
		if dist < 1.3 and float(mu["cd"]) <= 0.0:
			mu["cd"] = 4.0
			mu["mord"] = 0.4
			stats["morsures"] = int(stats["morsures"]) + 1
			if main.has_method("sfx"):
				main.sfx("mimique_morsure", hd)
			_dire("La murène mord ! Ne passe pas si près des trous.", 2.5)
			_nuage(p)
			if main.get("monstres_v36") != null and main.monstres_v36 != null:
				main.monstres_v36.hurt_player(1, hd)


func _touche_murene(mu: Dictionary) -> void:
	mu["cache"] = true
	mu["cache_t"] = 15.0
	if main.has_method("sfx"):
		main.sfx("touche_chair", (mu["tete"] as Node3D).global_position, -4.0)
	_dire("La murène se retire au fond de son trou. Laisse-la tranquille.", 2.5)


# =================================================================== les requins du large

func _vider_requins() -> void:
	for r in requins:
		(r["node"] as Node).queue_free()
	requins.clear()


func _tick_requins(delta: float, p: Vector3, zone: String) -> void:
	# ils viennent : au large, après un moment de chasse, ou vite si un poisson saigne
	var voulus: int = 0
	if zone == "large":
		if sang_t > 0.0 and sang_pos.distance_to(p) < 40.0:
			voulus = 2
		elif au_large_t > 20.0:
			voulus = 1
	var actifs: int = 0
	for r0 in requins:
		if str(r0["state"]) != "parti":
			actifs += 1
	if actifs < voulus:
		var a: float = _rng.randf() * TAU
		var q: Vector3 = p + Vector3(cos(a) * 32.0, _rng.randf_range(-3.0, 2.0), sin(a) * 32.0)
		q.y = clampf(q.y, _fond(q.x, q.z) + 2.0, _mer_y() - 1.5)
		_nouveau_requin(q)
		_astuce("requin", "Un requin, au large… Il tourne autour de toi. S'il charge : un coup de harpon ou de poing le fait fuir.")
	for i in range(requins.size() - 1, -1, -1):
		var r: Dictionary = requins[i]
		var pos: Vector3 = r["pos"]
		var dist: float = pos.distance_to(p)
		r["timer"] = float(r["timer"]) - delta
		r["cd"] = maxf(float(r["cd"]) - delta, 0.0)
		var st: String = r["state"]
		var voulu: Vector3 = r["dir"]
		var vit: float = 2.6
		match st:
			"ronde":
				var to: Vector3 = p - pos
				var side: Vector3 = to.cross(Vector3.UP).normalized()
				voulu = (side + to.normalized() * (0.4 if dist > 14.0 else -0.2)).normalized()
				if float(r["timer"]) <= 0.0:
					r["state"] = "approche"
					r["timer"] = _rng.randf_range(4.0, 7.0) * (0.5 if sang_t > 0.0 else 1.0)
					if main.has_method("sfx"):
						main.sfx("requin_menace", pos)
			"approche":
				var to2: Vector3 = p - pos
				var side2: Vector3 = to2.cross(Vector3.UP).normalized()
				voulu = (to2.normalized() * 0.5 + side2 * 0.85).normalized()
				vit = 3.2
				if float(r["timer"]) <= 0.0:
					r["state"] = "charge"
					r["timer"] = 2.5
			"charge":
				voulu = (p - pos).normalized()
				vit = 8.0
				if dist < 1.8 and float(r["cd"]) <= 0.0:
					r["cd"] = 3.0
					stats["morsures"] = int(stats["morsures"]) + 1
					if main.has_method("sfx"):
						main.sfx("requin_morsure", p)
					_nuage(p)
					_dire("Le requin mord !", 2.0)
					if main.get("monstres_v36") != null and main.monstres_v36 != null:
						main.monstres_v36.hurt_player(2, pos)
					r["state"] = "fuite"
					r["timer"] = 3.5
				elif float(r["timer"]) <= 0.0:
					r["state"] = "ronde"
					r["timer"] = _rng.randf_range(5.0, 9.0)
			"fuite":
				voulu = (pos - p).normalized()
				vit = 6.0
				if float(r["timer"]) <= 0.0:
					r["state"] = "ronde"
					r["timer"] = _rng.randf_range(6.0, 10.0)
			"parti":
				voulu = (pos - p).normalized()
				vit = 7.0
				if dist > 60.0:
					(r["node"] as Node).queue_free()
					requins.remove_at(i)
					continue
		if st != "parti" and zone != "large" and au_large_t <= 0.0 and sang_t <= 0.0:
			r["state"] = "parti"
		var cur: Vector3 = r["dir"]
		cur = cur.slerp(voulu, clampf(delta * (3.0 if st == "charge" else 1.4), 0.0, 1.0))
		cur.y = clampf(cur.y, -0.5, 0.5)
		cur = cur.normalized()
		pos += cur * vit * delta
		pos.y = clampf(pos.y, _fond(pos.x, pos.z) + 1.0, _mer_y() - 0.9)
		r["dir"] = cur
		r["pos"] = pos
		(r["node"] as Node3D).global_transform = Transform3D(Basis.looking_at(cur, Vector3.UP), pos)
		var mat: ShaderMaterial = r["mat"]
		if mat != null:
			mat.set_shader_parameter("freq", 2.2 if st == "charge" else 1.1)


func _nouveau_requin(q: Vector3) -> void:
	var vie: Node = _mer().get("vie") if _mer() != null else null
	var root := Node3D.new()
	root.name = "Requin_v276"
	root.top_level = true
	add_child(root)
	root.global_position = q
	var mat: ShaderMaterial = null
	if vie != null and vie.has_method("_shark_mesh"):
		var mi := MeshInstance3D.new()
		mi.mesh = vie._shark_mesh()
		mat = vie._swimmer_mat(2.6, 0.0, 0.1, 1.1, 0.5)
		mi.material_override = mat
		root.add_child(mi)
		vie._eyes(mi, -1.05, 0.17, 0.06, 0.025)
	# (une cible pour les coups : un coup de poing ou d'arme le fait fuir)
	var cible: Node3D = preload("res://scripts/cible_v54.gd").new()
	cible.name = "Cible_requin"
	cible.hit_radius = 1.1
	cible.hit_height = 0.55
	cible.position = Vector3(0, -0.55, 0)
	root.add_child(cible)
	var a: float = _rng.randf() * TAU
	var r := {"node": root, "mat": mat, "pos": q, "dir": Vector3(cos(a), 0.0, sin(a)), "state": "ronde", "timer": _rng.randf_range(6.0, 10.0), "cd": 0.0, "coups": 0}
	cible.touched.connect(func(_dmg: int, from: Vector3): _touche_requin(r, from))
	requins.append(r)


## Un coup de harpon (ou de poing) : il fuit ; au troisième, il s'en va pour de bon. (On ne le tue pas.)
func _touche_requin(r: Dictionary, from: Vector3) -> void:
	if str(r["state"]) == "parti":
		return
	r["coups"] = int(r["coups"]) + 1
	if main.has_method("sfx"):
		main.sfx("touche_chair", r["pos"], -2.0)
	if int(r["coups"]) >= 3:
		r["state"] = "parti"
		stats["requins"] = int(stats["requins"]) + 1
		_dire("Le requin renonce et file vers le large.", 3.0)
	else:
		r["state"] = "fuite"
		r["timer"] = 5.0
		_dire("Touché : le requin s'écarte… pour l'instant.", 2.0)


# =================================================================== la flèche

func _modele_fleche() -> Node3D:
	var n := Node3D.new()
	n.name = "Fleche_harpon_v276"
	n.top_level = true
	var acier := StandardMaterial3D.new()
	acier.albedo_color = Color(0.72, 0.74, 0.76)
	acier.metallic = 0.8
	acier.roughness = 0.3
	var tige := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = 0.0035
	cy.bottom_radius = 0.0035
	cy.height = 1.1
	cy.radial_segments = 6
	tige.mesh = cy
	tige.material_override = acier
	tige.rotation = Vector3(PI * 0.5, 0, 0)
	tige.position = Vector3(0, 0, 0.55)
	n.add_child(tige)
	var pointe := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.0
	pm.bottom_radius = 0.008
	pm.height = 0.06
	pm.radial_segments = 6
	pointe.mesh = pm
	pointe.material_override = acier
	pointe.rotation = Vector3(-PI * 0.5, 0, 0)
	pointe.position = Vector3(0, 0, -0.02)
	n.add_child(pointe)
	return n


# =================================================================== les commandes

func _unhandled_input(event: InputEvent) -> void:
	if main == null or bool(main.xr_active):
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if fusil() != "" and plonge():
			if main.inventory_v28.opened:
				return
			if tirer() or not tir.is_empty() or recharge > 0.0:
				get_viewport().set_input_as_handled()


var _gachette_prete: bool = true


## Le casque : la gâchette droite tire (main.gd l'appelle quand on plonge, fusil en main). Vrai si elle a servi.
func vr_tick(trigger: float) -> bool:
	if fusil() == "" or not plonge():
		_gachette_prete = trigger < 0.3
		return false
	if trigger > 0.6 and _gachette_prete:
		_gachette_prete = false
		tirer()
	elif trigger < 0.3:
		_gachette_prete = true
	return true

