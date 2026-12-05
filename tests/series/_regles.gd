## V248 : le recensement des règles de fluidité, partagé par la série 31_regles (« ## INCLURE: _regles.gd »)
## et par l'outil tests/outils/audit_regles.py. Le jeu a des règles pour rester fluide (tests/memoire/
## regles_fluidite.md) : un petit objet a une portée de vue, une lampe s'éteint de loin, des particules
## lointaines ne sont plus calculées, ce qui est loin ne travaille pas à chaque image, un gros maillage a ses
## paliers de loin, rien n'est dessiné sous terre pour rien, et le relief ne cache pas ce qu'on peut voir.
## Ici, on passe TOUT ce qui existe en revue (chaque nœud du jeu, une fois), et l'on range ce qui échappe à
## une règle par famille (le script qui l'a fabriqué).
var _rg_ex: Dictionary = {}
var _rg_tri: Dictionary = {}
var _rg_liste: Array = []                # les exemples : [passe, règle, famille, chemin, ce qu'on en dit]
var _rg_max_ex: int = 3


func _rg_net(nom: String) -> String:
	var net := ""
	for c in nom:
		if not (c >= "0" and c <= "9") and c != "@":
			net += c
	return net


func _rg_triangles(m: Mesh) -> int:
	if m == null:
		return 0
	if _rg_tri.has(m):
		return _rg_tri[m]
	var t := 0
	for s in m.get_surface_count():
		if m is ArrayMesh:
			var il: int = (m as ArrayMesh).surface_get_array_index_len(s)
			t += (il if il > 0 else (m as ArrayMesh).surface_get_array_len(s)) / 3
		else:
			var arr: Array = m.surface_get_arrays(s)
			if arr.size() > Mesh.ARRAY_INDEX and arr[Mesh.ARRAY_INDEX] != null:
				t += (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
			elif arr.size() > 0 and arr[Mesh.ARRAY_VERTEX] != null:
				t += (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	_rg_tri[m] = t
	return t


## La taille d'un squelette dans le monde (la boîte de ses os), en mètres
var _rg_sk: Dictionary = {}


func _rg_squelette(sk: Skeleton3D) -> float:
	var id: int = sk.get_instance_id()
	if _rg_sk.has(id):
		return _rg_sk[id]
	var boite := AABB()
	var premier: bool = true
	var xf: Transform3D = sk.global_transform
	for b in range(sk.get_bone_count()):
		var p: Vector3 = xf * sk.get_bone_global_pose(b).origin
		if premier:
			boite = AABB(p, Vector3.ZERO)
			premier = false
		else:
			boite = boite.expand(p)
	var t: float = boite.size.length()
	_rg_sk[id] = t
	return t


func _rg_plus(d: Dictionary, regle: String, fam: String, col: int, de: int = 1) -> void:
	var cle: String = regle + "\t" + fam
	if not d.has(cle):
		d[cle] = [0, 0, 0, 0, 0, 0]
	(d[cle] as Array)[col] += de


func _rg_exemple(passe: String, regle: String, fam: String, n: Node, info: String) -> void:
	var cle: String = passe + regle + fam
	var vus: int = int(_rg_ex.get(cle, 0))
	if vus >= _rg_max_ex:
		return
	_rg_ex[cle] = vus + 1
	_rg_liste.append([passe, regle, fam, str(n.get_path()).right(150), info])


## Le recensement : tout le jeu, tel qu'il est, le joueur étant là où il est. Rend {d : règle + tab + famille ->
## six comptes, noeuds, dessin, lampes, ou}. Les exemples s'ajoutent à _rg_liste.
## Avant un recensement : les gardiens ont fini de regarder ce qui vient d'arriver (les objets restés sans
## forme sont revus tout de suite, sans attendre la minute ; le relief qui cache est retaillé au-dessus de ce
## qui est arrivé sous terre)
func _rg_a_jour() -> void:
	if portee_v192 != null and portee_v192.has_method("revoir_les_lents"):
		portee_v192.revoir_les_lents()
	var garde: int = 0
	while garde < 120:
		garde += 1
		await _att(0.25)
		var lents: bool = portee_v192 == null or not portee_v192.has_method("revoir_les_lents") or (portee_v192._lents as Array).is_empty() or (int(portee_v192._lents_i) < 0 and int(portee_v192._lents_heure) > 0)
		var relief: bool = occlusion_v232 == null or not occlusion_v232.has_method("a_jour") or not bool(occlusion_v232.pret) or bool(occlusion_v232.a_jour())
		if lents and relief:
			return


func _rg_recenser(passe: String) -> Dictionary:
	var ou: Vector3 = _player_pos_v27()
	var d: Dictionary = {}
	var connus: Dictionary = {}
	if veille_v218 != null:
		for g in veille_v218.grains:
			if is_instance_valid(g[0]):
				connus[(g[0] as Object).get_instance_id()] = true
	var carres: Dictionary = {}
	if occlusion_v232 != null and occlusion_v232.cache != null and occlusion_v232.cache.occluder is ArrayOccluder3D:
		var v: PackedVector3Array = (occlusion_v232.cache.occluder as ArrayOccluder3D).vertices
		var k := 0
		while k < v.size():
			# (V248 : un carré retiré après la pose est réduit à un point)
			if v[k + 1] != v[k]:
				carres[Vector2i(int(round(v[k].x / 10.0)), int(round(v[k].z / 10.0)))] = minf(minf(v[k].y, v[k + 1].y), minf(v[k + 2].y, v[k + 3].y))
			k += 4
	var sur_terre: bool = planete_v222 == null or planete_v222.sur_terre()
	var noeuds := 0
	var dessin: Array = [0, 0, 0, 0]
	# allumées ; qui comptent d'ici ; dont à plus de 400 m ; rangées « enfermées » par le gardien (son
	# fondu) ; rangées « à l'air libre » (le réglage de l'auteur)
	var lampes: Array = [0, 0, 0, 0, 0]
	var pile: Array = [[self, "main"]]
	while not pile.is_empty():
		var e: Array = pile.pop_back()
		var n: Node = e[0]
		var fam: String = e[1]
		for c in n.get_children():
			var fc: String = fam
			var sc: Script = c.get_script()
			if sc != null and sc.resource_path != "":
				fc = sc.resource_path.get_file().get_basename()
			elif n == self:
				fc = "main/" + _rg_net(str(c.name))
			pile.append([c, fc])
		if n == self:
			continue
		noeuds += 1
		var loin: float = -1.0
		if n is Node3D:
			loin = (n as Node3D).global_position.distance_to(ou)
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			loin = ((n as MeshInstance3D).global_transform * (n as MeshInstance3D).get_aabb()).get_center().distance_to(ou)

		# --- ce qui travaille à chaque image (un script, des calculs allumés, pas mis en veille)
		if n.get_script() != null and (n.is_processing() or n.is_physics_processing()) and n.can_process():
			_rg_plus(d, "calculs", fam, 0)
			if loin > 600.0:
				_rg_plus(d, "calculs", fam, 1)
				_rg_exemple(passe, "calculs", fam, n, "à %d m" % int(loin))
			elif loin < 0.0:
				_rg_plus(d, "calculs", fam, 2)
		if n is AnimationPlayer and (n as AnimationPlayer).is_playing() and n.can_process():
			var pa: Node = n.get_parent()
			var la: float = (pa as Node3D).global_position.distance_to(ou) if pa is Node3D else -1.0
			_rg_plus(d, "animations", fam, 0)
			if la > 600.0:
				_rg_plus(d, "animations", fam, 1)
				_rg_exemple(passe, "animations", fam, n, "à %d m, « %s »" % [int(la), str((n as AnimationPlayer).current_animation)])
		if n is AnimationTree and (n as AnimationTree).active and n.can_process():
			var pt: Node = n.get_parent()
			var lt: float = (pt as Node3D).global_position.distance_to(ou) if pt is Node3D else -1.0
			_rg_plus(d, "animations", fam, 0)
			if lt > 600.0:
				_rg_plus(d, "animations", fam, 1)
				_rg_exemple(passe, "animations", fam, n, "à %d m (arbre d'animation)" % int(lt))
		if n is AudioStreamPlayer3D and (n as AudioStreamPlayer3D).playing:
			var son := n as AudioStreamPlayer3D
			_rg_plus(d, "sons", fam, 0)
			if son.max_distance <= 0.0:
				_rg_plus(d, "sons", fam, 1)
				_rg_exemple(passe, "sons", fam, n, "à %d m, sans distance maximale" % int(loin))
			elif loin > son.max_distance:
				_rg_plus(d, "sons", fam, 2)

		# --- les lampes
		if n is OmniLight3D or n is SpotLight3D:
			var l := n as Light3D
			_rg_plus(d, "lampes", fam, 0)
			if l.has_meta("lampe_enfermee_v248"):
				lampes[3] += 1
			elif l.has_meta("lampe_libre_v248"):
				lampes[4] += 1
			if not l.distance_fade_enabled:
				# enfermée (sous terre, sous la mer) : c'est la règle ; à l'air libre : c'est le réglage de l'auteur
				var enfermee: bool = portee_v192 != null and portee_v192.has_method("lampe_enfermee") and portee_v192.lampe_enfermee(l)
				if enfermee or portee_v192 == null or not portee_v192.has_method("lampe_enfermee"):
					_rg_plus(d, "lampes", fam, 1)
					_rg_exemple(passe, "lampes", fam, n, "enfermée et sans fondu de distance, portée %.0f m, %s" % [float(l.get("omni_range") if n is OmniLight3D else l.get("spot_range")), "visible" if l.is_visible_in_tree() else "éteinte"])
				else:
					_rg_plus(d, "lampes", fam, 5)
			if l.shadow_enabled:
				_rg_plus(d, "lampes", fam, 2)
				_rg_exemple(passe, "lampes_ombre", fam, n, "ombre, fondu %s à %.0f m" % ["oui" if l.distance_fade_enabled else "non", l.distance_fade_begin])
			if l.is_visible_in_tree():
				_rg_plus(d, "lampes", fam, 3)
				lampes[0] += 1
				if not l.distance_fade_enabled or loin <= l.distance_fade_begin + l.distance_fade_length:
					lampes[1] += 1
					_rg_plus(d, "lampes", fam, 4)
					if loin > 400.0:
						lampes[2] += 1

		if not (n is GeometryInstance3D):
			continue
		var gi := n as GeometryInstance3D
		var a_portee: bool = gi.visibility_range_end > 0.0 or gi.visibility_range_begin > 0.0

		# --- les particules
		if n is CPUParticles3D:
			_rg_plus(d, "particules", fam, 0)
			if (n as CPUParticles3D).one_shot:
				_rg_plus(d, "particules", fam, 3)
			elif not connus.has(n.get_instance_id()):
				_rg_plus(d, "particules", fam, 1)
				_rg_exemple(passe, "particules", fam, n, "inconnues de la veille, à %d m, %d grains" % [int(loin), (n as CPUParticles3D).amount])
			if not a_portee and not (n as CPUParticles3D).one_shot:
				# (un grand jeu — un panache de volcan, un feu d'artifice — est toujours dessiné : c'est voulu)
				var et: float = portee_v192.etendue_grains(n as CPUParticles3D) if portee_v192 != null and portee_v192.has_method("etendue_grains") else 0.0
				if portee_v192 == null or not portee_v192.has_method("etendue_grains") or portee_v192.portee(et) > 0.0:
					_rg_plus(d, "particules", fam, 2)
					_rg_exemple(passe, "particules_portee", fam, n, "sans portée, étendue %.0f m, à %d m, %d grains, %s" % [et, int(loin), (n as CPUParticles3D).amount, "en marche" if (n as CPUParticles3D).emitting else "arrêtées"])
				else:
					_rg_plus(d, "particules", fam, 4)
			continue
		if n is GPUParticles3D:
			_rg_plus(d, "particules_carte", fam, 0)
			if not a_portee:
				var et2: float = ((n as GPUParticles3D).visibility_aabb.size * (n as GPUParticles3D).global_transform.basis.get_scale().abs()).length()
				if portee_v192 == null or portee_v192.portee(et2) > 0.0:
					_rg_plus(d, "particules_carte", fam, 1)
					_rg_exemple(passe, "particules_carte", fam, n, "sans portée, étendue %.0f m, à %d m, %d grains" % [et2, int(loin), (n as GPUParticles3D).amount])
				else:
					_rg_plus(d, "particules_carte", fam, 2)
			continue

		# --- la portée de vue
		_rg_plus(d, "portee", fam, 0)
		if n is MultiMeshInstance3D:
			if not a_portee and not gi.has_meta("portee_libre"):
				# (sans carte graphique, on ne sait pas où sont les pièces d'une nappe : on les compte à part)
				_rg_plus(d, "portee", fam, 3)
			continue
		var boite: AABB = gi.global_transform * gi.get_aabb()
		var taille: float = boite.size.length()
		# (une étiquette ou un signe créé sans forme — la bulle d'un habitant, d'une fée, son signe — la reçoit
		# quand il parle, parfois bien après les trois visites du gardien : il suit son personnage, qui n'est
		# plus montré de loin. Le gardien l'a marqué : on le reconnaît.)
		var bulle: bool = (n is Label3D or n is SpriteBase3D) and gi.has_meta("portee_revue_v248")
		if not a_portee and not gi.has_meta("portee_libre") and taille > 0.01 and taille < 30.0 and not bulle:
			_rg_plus(d, "portee", fam, 1)
			_rg_exemple(passe, "portee", fam, n, "taille %.2f m, à %d m, %s" % [taille, int(loin), "visible" if gi.is_visible_in_tree() else "cachée"])
		if gi.visibility_range_end >= 250.0 and taille > 0.01 and taille < 0.6:
			_rg_plus(d, "portee", fam, 2)
		# ce que la carte dessine d'ici (visible, à portée), et ce qu'il en resterait si un tout petit objet
		# (moins de 36 cm) n'était plus dessiné au-delà de 700 fois sa taille (moins de 2 points dans le casque)
		if gi.is_visible_in_tree() and gi.layers != 0 and taille > 0.01 and n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			var dc: float = boite.get_center().distance_to(ou)
			if dc < 4000.0 and (gi.visibility_range_end <= 0.0 or dc <= gi.visibility_range_end):
				var surf: int = (n as MeshInstance3D).mesh.get_surface_count()
				dessin[0] += 1
				dessin[1] += surf
				if taille < 0.36 and dc > maxf(60.0, 700.0 * taille):
					dessin[2] += 1
					dessin[3] += surf
					_rg_plus(d, "petits_loin", fam, 0)
					_rg_plus(d, "petits_loin", fam, 1, surf)
					if gi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
						_rg_plus(d, "petits_loin", fam, 2)
					_rg_exemple(passe, "petits_loin", fam, n, "taille %.2f m, à %d m, portée %.0f m" % [taille, int(dc), gi.visibility_range_end])
		if a_portee and gi.visibility_range_end > 0.0 and taille >= 30.0 and gi.visibility_range_end < taille * 4.0:
			# (un grand lot à portée courte : voulu, le plus souvent — des petites choses réunies en un seul objet)
			_rg_plus(d, "portee", fam, 4)
			# la portée se compte depuis le MILIEU du lot : s'il est plus large que deux fois sa portée, il
			# disparaît alors qu'on se tient à un bout, devant ses pièces (0,8 : les coins sont rarement garnis)
			var demi: float = Vector2(boite.size.x, boite.size.z).length() * 0.5
			if gi.visibility_range_end + gi.visibility_range_end_margin < demi * 0.8:
				_rg_plus(d, "portee", fam, 5)
				_rg_exemple(passe, "portee_courte", fam, n, "large de %.0f m (du milieu au bord : %.0f m), portée %.0f m, %s" % [demi * 2.0, demi, gi.visibility_range_end, "visible" if gi.is_visible_in_tree() else "cachée"])

		if not (n is MeshInstance3D):
			continue
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		var tri: int = _rg_triangles(mi.mesh)

		# --- les grands corps (un géant, un mammouth) : la boîte d'un maillage porté par un squelette est prise
		# au repos, dans le repère des os ; la vraie taille est celle du squelette
		if mi.get_parent() is Skeleton3D:
			var sk := mi.get_parent() as Skeleton3D
			var ext: float = _rg_squelette(sk)
			# (les petites pièces du visage — les cils, les dents, la langue, les yeux — ont leur propre règle
			# depuis la V142 : dessinées de près seulement)
			if ext >= 4.0 and not (str(mi.name) in ["Corps64_cils", "Corps64_dents", "Corps64_langue", "Corps64_yeux"]):
				_rg_plus(d, "grands_corps", fam, 0)
				var voulue: float = portee_v192.portee(ext) if portee_v192 != null else 0.0
				if gi.visibility_range_end > 0.0 and (voulue <= 0.0 or gi.visibility_range_end < voulue * 0.8):
					_rg_plus(d, "grands_corps", fam, 1)
					_rg_exemple(passe, "grands_corps", fam, n, "un corps de %.1f m, portée %.0f m (la règle : %s)" % [ext, gi.visibility_range_end, ("%.0f m" % voulue) if voulue > 0.0 else "toujours dessiné"])

		# --- les gros maillages sans paliers de loin
		if mi.mesh is ArrayMesh and tri >= 1500 and allege_v211 != null and allege_v211.fini:
			var am := mi.mesh as ArrayMesh
			_rg_plus(d, "paliers", fam, 0)
			if am.resource_path != "":
				_rg_plus(d, "paliers", fam, 3)       # importé : il a ses paliers
			elif am.has_meta("allege_v211"):
				_rg_plus(d, "paliers", fam, 4)       # allégé par le jeu
			elif mi.skin != null or am.get_blend_shape_count() > 0 or (am.surface_get_format(0) & (Mesh.ARRAY_FORMAT_BONES | Mesh.ARRAY_FLAG_USE_DYNAMIC_UPDATE)) != 0:
				_rg_plus(d, "paliers", fam, 5)       # un squelette, des formes : on n'y touche pas
			elif am.has_meta("vu_v211"):
				_rg_plus(d, "paliers", fam, 2)       # vu par l'allègement, rien à gagner
			elif taille < 20.0:
				_rg_plus(d, "paliers", fam, 2)       # petit (une poignée d'épée, un coussin) : la portée de vue suffit
			else:
				_rg_plus(d, "paliers", fam, 1)
				_rg_exemple(passe, "paliers", fam, n, "%d triangles, taille %.0f m, à %d m" % [tri, taille, int(loin)])

		# --- ce qui est sous terre (sur notre monde) : dessiné pour rien ? caché par le relief à tort ?
		if not sur_terre:
			continue
		var c2: Vector3 = boite.get_center()
		# (resté au point zéro du monde : créé là et jamais placé — il est sous le sol du village de départ)
		if Vector2(c2.x, c2.z).length() < 4.0 and absf(c2.y) < 4.0 and float(_height_land_v55(c2.x, c2.z)) > boite.end.y + 1.0 and gi.is_visible_in_tree() and gi.layers != 0 and tri > 0 and taille < 30.0:
			_rg_plus(d, "point_zero", fam, 0)
			_rg_plus(d, "point_zero", fam, 1, tri)
			_rg_exemple(passe, "point_zero", fam, n, "au point zéro du monde, %d triangles, portée %.0f m" % [tri, gi.visibility_range_end])
		if absf(c2.x) > 3100.0 or absf(c2.z) > 3100.0 or Vector2(boite.size.x, boite.size.z).length() >= 150.0:
			continue
		var sol: float = float(_height_land_v55(c2.x, c2.z))
		if sol > 0.6 and boite.end.y < sol - 2.0:
			_rg_plus(d, "sous_terre", fam, 0)
			var dessine: bool = gi.is_visible_in_tree() and gi.layers != 0
			if dessine:
				_rg_plus(d, "sous_terre", fam, 1)
				_rg_plus(d, "sous_terre", fam, 2, tri)
			var carre := Vector2i(int(floor(c2.x / 10.0)), int(floor(c2.z / 10.0)))
			if carres.has(carre) and boite.end.y < float(carres[carre]):
				_rg_plus(d, "sous_terre", fam, 3)
				_rg_exemple(passe, "sous_cache", fam, n, "à %.0f m sous le sol, le relief qui cache est au-dessus (%s), %s" % [sol - boite.end.y, str(c2.snapped(Vector3.ONE)), "visible" if dessine else "cachée"])
				if dessine:
					_rg_plus(d, "sous_terre", fam, 3, 1000)      # (visible ET sous le cache : c'est le cas grave ; il pèse mille)
			elif dessine:
				_rg_exemple(passe, "sous_terre", fam, n, "à %.0f m sous le sol, à %d m d'ici, %d triangles, portée %.0f m" % [sol - boite.end.y, int(loin), tri, gi.visibility_range_end])
				if gi.visibility_range_end <= 0.0 or loin <= gi.visibility_range_end:
					_rg_plus(d, "sous_terre", fam, 4)
					_rg_plus(d, "sous_terre", fam, 5, tri)
	return {"d": d, "noeuds": noeuds, "dessin": dessin, "lampes": lampes, "ou": ou}
