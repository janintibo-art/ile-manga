## Extension « Lunegarde » : la cité flottante des hommes-loups, au-dessus d'Ysmara (ext_lunegarde/).
## Elle se construit avec Ysmara, par morceaux ; elle flotte (rien ne touche le sol) et le pied de son pylône est
## posé sur le sol d'Ysmara ; tout se rejoint par les rues ; les agendas ne nomment que des places qui existent ;
## les dix-sept hommes-loups naissent et vivent là-haut ; on entre dans toutes les bâtisses (maisons et
## boutiques) ; l'Ascenseur à chaînes descend et remonte ; les filets de la Garde rattrapent ; on roule en skate
## (et on en descend) ; les objets à prendre ; le Cor de la Lune ; la sauvegarde.
const NOM := "96_lunegarde"


func _serie() -> void:
	var ys_lg96: Node3D = planete_v222
	ys_lg96.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	var lg96: Node3D = ys_lg96.get("lunegarde")
	_ok(str(ys_lg96.lieu) == "ysmara" and lg96 != null and lg96.ville != null and lg96.ville.construite and lg96.engins != null and lg96.objets != null, "sur Ysmara, Lunegarde est construite")
	if lg96 == null or lg96.ville == null:
		return
	var il_lg96: Node3D = lg96.ville
	var c_lg96: Vector3 = il_lg96.centre
	_ok(absf(c_lg96.y - (ys_lg96.CENTRE.y + 300.0)) < 0.01, "elle flotte à 300 m au-dessus du centre d'Ysmara")
	# rien de l'île ne touche le sol (la pointe de la roche reste en l'air)
	var sol_max_lg96: float = -INF
	for k_lg96 in range(48):
		var a_lg96: float = TAU * k_lg96 / 48.0
		for r_lg96 in [0.0, 40.0, 80.0, 118.0]:
			sol_max_lg96 = maxf(sol_max_lg96, ys_lg96.hauteur(c_lg96.x + cos(a_lg96) * r_lg96, c_lg96.z + sin(a_lg96) * r_lg96))
	_ok(c_lg96.y - il_lg96.FOND - sol_max_lg96 > 20.0, "elle flotte : %.0f m entre la pointe de la roche et le plus haut du sol dessous" % (c_lg96.y - il_lg96.FOND - sol_max_lg96))
	var bp_lg96: Vector3 = il_lg96.bas_pylone
	_ok(absf(bp_lg96.y - ys_lg96.hauteur(bp_lg96.x, bp_lg96.z)) < 0.6, "le pied du pylône est posé sur le sol d'Ysmara (%.2f m)" % (bp_lg96.y - ys_lg96.hauteur(bp_lg96.x, bp_lg96.z)))
	_ok(il_lg96.maisons.size() >= 30, "%d bâtisses dans la ville" % il_lg96.maisons.size())
	var genres_lg96: Dictionary = {}
	for m_lg96 in il_lg96.maisons:
		genres_lg96[str(m_lg96["genre"])] = true
	_ok(genres_lg96.size() >= 6, "des bâtisses de %d genres : %s" % [genres_lg96.size(), str(genres_lg96.keys())])
	# les rues : tout se rejoint depuis la place
	var vu_lg96: Dictionary = {"place_0": true}
	var file_lg96: Array = ["place_0"]
	while not file_lg96.is_empty():
		var n_lg96: String = file_lg96.pop_front()
		for v_lg96 in il_lg96.graph.get(n_lg96, []):
			if not vu_lg96.has(v_lg96):
				vu_lg96[v_lg96] = true
				file_lg96.append(v_lg96)
	_ok(vu_lg96.size() == il_lg96.points.size(), "tous les points de la ville se rejoignent par les rues (%d / %d)" % [vu_lg96.size(), il_lg96.points.size()])
	# les agendas
	var H_lg96 = load("res://scripts/pnj/lunegarde_habitants.gd")
	var manq_lg96: Array = []
	for f_lg96 in H_lg96.all_profiles():
		for ag_lg96 in f_lg96["agenda"]:
			var lx_lg96: Array = ag_lg96[2] if ag_lg96[2] is Array else [ag_lg96[2]]
			for l_lg96 in lx_lg96:
				if str(l_lg96) != "maison" and not il_lg96.spots.has(str(l_lg96)):
					manq_lg96.append(str(l_lg96))
	_ok(manq_lg96.is_empty(), "les agendas ne nomment que des places de la ville %s" % str(manq_lg96))
	var sans_lg96: Array = []
	for id_lg96 in lg96.maisons_de:
		if not il_lg96.points.has(str(lg96.maisons_de[id_lg96])):
			sans_lg96.append(id_lg96)
	_ok(lg96.maisons_de.size() == 38 and sans_lg96.is_empty(), "chacun des 38 habitants a sa maison dans la ville %s" % str(sans_lg96))
	var occupees_lg96: Dictionary = {}
	for id2_lg96 in lg96.maisons_de:
		occupees_lg96[str(lg96.maisons_de[id2_lg96])] = true
	_ok(occupees_lg96.size() == il_lg96.maisons.size(), "chaque maison, chaque boutique a son habitant (%d / %d)" % [occupees_lg96.size(), il_lg96.maisons.size()])
	# les portes : on entre partout
	var KitV_lg96 = load("res://scripts/azur_kit_v56.gd")
	var portes_lg96: int = 0
	var bout_lg96: int = 0
	for e_lg96 in KitV_lg96.PORTES_V81:
		if bool((e_lg96 as Dictionary).get("lunegarde", false)):
			portes_lg96 += 1
			if (e_lg96 as Dictionary).has("metier") or (e_lg96 as Dictionary).has("boutique"):
				bout_lg96 += 1
	_ok(portes_lg96 == il_lg96.maisons.size(), "on entre dans toutes les bâtisses : %d portes pour %d bâtisses (%d boutiques)" % [portes_lg96, il_lg96.maisons.size(), bout_lg96])
	# les hommes-loups
	lg96.tous_nes()
	await _att(0.5)
	_ok(lg96.habitants.size() == 38 and lg96.by_id.has("hurlevent_lg") and lg96.by_id.has("ollie_lg") and lg96.by_id.has("manivelle_lg") and lg96.by_id.has("roquet_lg"), "trente-huit hommes-loups à Lunegarde : les dix-sept de la ville et leurs vingt et un voisins (%d)" % lg96.habitants.size())
	var hv_lg96: Node3D = lg96.by_id.get("hurlevent_lg")
	_ok(hv_lg96 != null and hv_lg96.get_script() != null and "pnj_loup_lunegarde" in str((hv_lg96.get_script() as Script).resource_path), "un homme-loup : le corps de pnj_loup_lunegarde")
	_ok(hv_lg96 != null and hv_lg96.get("_queue_loup") != null, "il a une queue (qui remue)")
	_ok(hv_lg96 != null and hv_lg96.find_child("CacheTete_loup", true, false) != null and hv_lg96.find_child("Tete_loup", true, false) != null and hv_lg96.find_child("Museau_loup", true, false) != null, "(v3) une vraie tête de loup : la tête du corps est cachée, le crâne et le museau de loup la remplacent")
	# les interactions
	var ids_lg96: Array = []
	for it_lg96 in donjon_v35._interactions:
		ids_lg96.append(str(it_lg96.get("id", "")))
	var n_eng_lg96: int = 0
	for s_lg96 in ids_lg96:
		if s_lg96.begins_with("lunegarde_engin_"):
			n_eng_lg96 += 1
	_ok("lunegarde_ascenseur_bas" in ids_lg96 and "lunegarde_ascenseur_haut" in ids_lg96 and "lunegarde_cor" in ids_lg96, "l'Ascenseur (en bas, en haut) et le Cor de la Lune")
	_ok(n_eng_lg96 == lg96.engins.engins.size() and n_eng_lg96 >= 20, "%d trottinettes et skates à prendre" % n_eng_lg96)
	var n_lg_ids: int = 0
	for s2_lg96 in ids_lg96:
		if s2_lg96.begins_with("lunegarde_"):
			n_lg_ids += 1
	print("NOTE Lunegarde : %d interactions" % n_lg_ids)
	_ok(n_lg_ids >= 45, "beaucoup d'interactions dans la ville (%d)" % n_lg_ids)
	# les objets à prendre
	var pr_n_lg96: int = 0
	for o_lg96 in prises_v247.liste:
		if str((o_lg96 as Dictionary).get("k", "")).begins_with("lunegarde_"):
			pr_n_lg96 += 1
	_ok(pr_n_lg96 >= 15, "des objets à prendre (étals, terrasse, place, lisière) : %d" % pr_n_lg96)
	# l'Ascenseur : en bas, on monte
	if lg96.cabine_haut:
		lg96.cabine_haut = false
		lg96.cabine.global_position = lg96._cab_bas
	place_player_v35(lg96._cab_bas + Vector3(0, 0.3, 0), Vector3(0, 0, -1))
	await _att(0.6)
	lg96.appeler_ou_partir(false)
	_ok(lg96.dans_cabine and ys_lg96.nous_porte(), "dans la cabine, l'Ascenseur monte")
	await _att(6.0)
	var mi_lg96: Vector3 = _pos()
	_ok(mi_lg96.y > lg96._cab_bas.y + 20.0 and mi_lg96.y < lg96._cab_haut.y - 20.0, "à mi-chemin, on est dans la cabine (%.0f m au-dessus du sol)" % (mi_lg96.y - lg96._cab_bas.y))
	await _att(14.0)
	var haut_lg96: Vector3 = _pos()
	_ok(not lg96.dans_cabine and lg96.cabine_haut and haut_lg96.distance_to(lg96._cab_haut) < 5.0, "arrivé en haut, sur le quai (à %.1f m)" % haut_lg96.distance_to(lg96._cab_haut))
	await _debout("sur le quai de Lunegarde")
	# dans la ville : la première visite
	place_player_v35(il_lg96.W(0, 20) + Vector3(0, 0.3, 0), Vector3(0, 0, -1))
	await _att(1.5)
	_ok(bool(lg96.visite), "la première visite est notée")
	await _debout("sur la place de Lunegarde")
	var sur_lg96: int = 0
	for h_lg96 in lg96.habitants:
		if il_lg96.contains((h_lg96 as Node3D).global_position):
			sur_lg96 += 1
	_ok(sur_lg96 == 38, "les hommes-loups vivent là-haut : %d / 38" % sur_lg96)
	# le Cor
	lg96._hurle_t = -1.0
	lg96.hurler(true)
	_ok(int(lg96.hurlements) == 1 and "Cor" in str(message.text), "le Cor de la Lune : « %s »" % str(message.text).left(60))
	# un skate
	var ski_lg96: int = -1
	for i_lg96 in range(lg96.engins.engins.size()):
		if str(lg96.engins.engins[i_lg96]["sorte"]) == "skate" and Vector2((lg96.engins.engins[i_lg96]["pos"] as Vector3).x - c_lg96.x, (lg96.engins.engins[i_lg96]["pos"] as Vector3).z - c_lg96.z).length() < 40.0:
			ski_lg96 = i_lg96
			break
	_ok(ski_lg96 >= 0, "un skate près de la place")
	if ski_lg96 >= 0:
		var e_sk_lg96: Dictionary = lg96.engins.engins[ski_lg96]
		var p0_lg96: Vector3 = e_sk_lg96["pos"]
		place_player_v35(p0_lg96 + Vector3(0, 0.3, 1.0), Vector3(0, 0, -1))
		await _att(0.4)
		lg96.engins.monter(ski_lg96)
		_ok(lg96.engins.conduit and ys_lg96.nous_porte(), "on monte sur le skate")
		_touche(KEY_Z, true)
		await _att(1.6)
		_touche(KEY_Z, false)
		var p1_lg96: Vector3 = e_sk_lg96["pos"]
		_ok(p1_lg96.distance_to(p0_lg96) > 2.0, "il roule : %.1f m en 1,6 s" % p1_lg96.distance_to(p0_lg96))
		_ok(_pos().distance_to(p1_lg96) < 2.5, "le héros est dessus")
		_ok(il_lg96.sur_sol(p1_lg96 + Vector3(0, 0.2, 0)), "il roule sur le sol de la ville")
		await _appui(KEY_SPACE)
		await _att(1.2)
		await _att(0.6)
		_interact_v28()
		await _att(0.3)
		_ok(not lg96.engins.conduit and not ys_lg96.nous_porte(), "E : on en descend")
		await _debout("descendu du skate")
		_ok(int(lg96.engins.pris.get("skate", 0)) >= 1 and lg96.engins.trouvailles().has("skate_lunegarde"), "la trouvaille du skate")
	# les filets de la Garde
	place_player_v35(il_lg96.W(0, 20) + Vector3(0, 0.3, 0), Vector3(0, 0, -1))
	await _att(1.0)
	var r0_lg96: int = int(lg96.rattrape)
	place_player_v35(c_lg96 + Vector3(160.0, -60.0, 0.0), Vector3(0, 0, -1))
	await _att(1.0)
	_ok(int(lg96.rattrape) == r0_lg96 + 1 and il_lg96.contains(_pos()), "tombé de l'île : les filets de la Garde le rattrapent")
	# on redescend par l'Ascenseur
	place_player_v35(lg96._cab_haut + Vector3(0, 0.3, 0), Vector3(0, 0, 1))
	await _att(0.5)
	lg96.appeler_ou_partir(true)
	await _att(19.5)
	var bas_lg96: Vector3 = _pos()
	_ok(not lg96.dans_cabine and not lg96.cabine_haut and absf(bas_lg96.y - ys_lg96.hauteur(bas_lg96.x, bas_lg96.z)) < 1.5, "l'Ascenseur redescend au pied du pylône")
	# (v2) les Courses de la Rampe
	await _courses_lg96(lg96, il_lg96)
	# (v2) les Livraisons Éclair
	await _livraisons_lg96(lg96, il_lg96)
	# (v3) les intérieurs
	await _interieurs_lg96(lg96)
	# la construction, par morceaux
	var pire_lg96: float = 0.0
	for e2_lg96 in ys_lg96.etapes_ms:
		if str(e2_lg96[0]) in ["lunegarde_ville", "lunegarde_gens"]:
			pire_lg96 = maxf(pire_lg96, float(e2_lg96[2]))
	print("NOTE Lunegarde : la plus longue image de sa construction %.0f ms" % pire_lg96)
	_ok(pire_lg96 < 120.0, "sa construction se fait par morceaux (la plus longue image : %.0f ms)" % pire_lg96)
	# la sauvegarde
	var sv_lg96: Dictionary = ys_lg96.serialize()
	var d_lg96: Dictionary = sv_lg96.get("lunegarde", {})
	_ok(bool(d_lg96.get("visite", false)) and int(d_lg96.get("hurlements", 0)) == 1 and int(d_lg96.get("ascenseur", 0)) >= 2, "la sauvegarde garde la visite, le Cor, l'Ascenseur")
	var tr_lg96: Dictionary = ys_lg96.trouvailles()
	_ok(int(tr_lg96.get("lunegarde", 0)) == 1 and int(tr_lg96.get("cor_lune", 0)) == 1, "les trouvailles de Lunegarde")
	lg96.load_data({})
	_ok(not bool(lg96.visite) and int(lg96.hurlements) == 0, "une nouvelle partie : tout est à découvrir")
	lg96.load_data(d_lg96)
	_ok(bool(lg96.visite), "on recharge : déjà venu")
	ys_lg96.load_data({})
	await _att(0.5)


## (v2) Les Courses : trois circuits, leurs arches ; on part sous l'arche rose, on passe les arches dans l'ordre
## (deux tours du Cercle), l'arrivée : le record, la médaille, les pièces ; descendre arrête la course.
func _courses_lg96(lg96: Node3D, il_lg96: Node3D) -> void:
	var co_lg96: Node3D = lg96.get("courses")
	_ok(co_lg96 != null and co_lg96.arches.size() == 3 and co_lg96.arches["cercle"].size() == 8 and co_lg96.arches["ronde"].size() == 12 and co_lg96.arches["lisiere"].size() == 14, "trois circuits : 8, 12 et 14 arches")
	if co_lg96 == null:
		return
	var ids_lg96: Array = []
	for it_lg96 in donjon_v35._interactions:
		ids_lg96.append(str(it_lg96.get("id", "")))
	_ok("lunegarde_course_cercle" in ids_lg96 and "lunegarde_course_ronde" in ids_lg96 and "lunegarde_course_lisiere" in ids_lg96 and "lunegarde_livraisons" in ids_lg96, "les bornes des courses et le comptoir des livraisons")
	# les arches au-dessus des rues : leurs poteaux ne sont dans aucune maison, rien n'arrête sous l'arche
	var dans_lg96: Array = []
	var esp_lg96 := get_world_3d().direct_space_state
	var bloque_lg96: Array = []
	for id_lg96 in co_lg96.arches:
		var ci_lg96: Array = co_lg96._circuit_de(id_lg96)
		for k_lg96 in range(co_lg96.arches[id_lg96].size()):
			var a_lg96: Dictionary = co_lg96.arches[id_lg96][k_lg96]
			var x_lg96: Vector3 = Vector3.UP.cross(a_lg96["face"]).normalized()
			for s_lg96 in [-1.0, 1.0]:
				var po_lg96: Vector3 = (a_lg96["pos"] as Vector3) + x_lg96 * s_lg96 * float(ci_lg96[6]) * 0.5
				for m_lg96 in il_lg96.maisons:
					var q_lg96: Vector3 = po_lg96 - (m_lg96["pos"] as Vector3)
					var f_lg96: Vector3 = m_lg96["face"]
					var xm_lg96: Vector3 = Vector3.UP.cross(f_lg96).normalized()
					if absf(q_lg96.dot(xm_lg96)) < float(m_lg96["w"]) * 0.5 - 0.2 and absf(q_lg96.dot(f_lg96)) < float(m_lg96["d"]) * 0.5 - 0.2:
						dans_lg96.append("%s_%d" % [id_lg96, k_lg96])
			var r_lg96 := PhysicsRayQueryParameters3D.create((a_lg96["pos"] as Vector3) - (a_lg96["face"] as Vector3) * 3.0 + Vector3(0, 0.8, 0), (a_lg96["pos"] as Vector3) + (a_lg96["face"] as Vector3) * 3.0 + Vector3(0, 0.8, 0))
			if pc_body != null:
				r_lg96.exclude = [pc_body.get_rid()]
			if not esp_lg96.intersect_ray(r_lg96).is_empty():
				bloque_lg96.append("%s_%d" % [id_lg96, k_lg96])
	_ok(dans_lg96.is_empty(), "les poteaux des arches ne sont dans aucune maison %s" % str(dans_lg96))
	_ok(bloque_lg96.is_empty(), "rien ne barre la route sous les arches %s" % str(bloque_lg96))
	# une course du Grand Cercle, sur un skate
	var en_lg96: Node3D = lg96.engins
	var i_lg96: int = -1
	for j_lg96 in range(en_lg96.engins.size()):
		if str(en_lg96.engins[j_lg96]["sorte"]) == "skate":
			i_lg96 = j_lg96
			break
	place_player_v35((en_lg96.engins[i_lg96]["pos"] as Vector3) + Vector3(0, 0.3, 1.0), Vector3(0, 0, -1))
	await _att(0.4)
	en_lg96.monter(i_lg96)
	var p0_lg96: int = int(inventory_v28.count("piece"))
	var ar_lg96: Array = co_lg96.arches["cercle"]
	en_lg96.v = 5.0
	co_lg96.tick(0.016, (ar_lg96[0]["pos"] as Vector3) + Vector3(0, 0.3, 0))
	_ok(co_lg96.en_course == "cercle" and co_lg96._prochaine == 1, "sous l'arche rose, sur le skate : la course du Grand Cercle part")
	var ordre_lg96: Array = [1, 2, 3, 4, 5, 6, 7, 0, 1, 2, 3, 4, 5, 6, 7]
	co_lg96.tick(0.5, (ar_lg96[3]["pos"] as Vector3) + Vector3(0, 0.3, 0))
	_ok(co_lg96._prochaine == 1, "une arche passée dans le désordre ne compte pas")
	for k2_lg96 in ordre_lg96:
		co_lg96.tick(1.5, (ar_lg96[k2_lg96]["pos"] as Vector3) + Vector3(0, 0.3, 0))
	_ok(co_lg96.en_course == "cercle" and co_lg96._prochaine == 0 and co_lg96._tour == 2, "deux tours : il reste la ligne")
	co_lg96.tick(1.5, (ar_lg96[0]["pos"] as Vector3) + Vector3(0, 0.3, 0))
	_ok(co_lg96.en_course == "" and co_lg96.records.has("cercle") and str(co_lg96.medailles.get("cercle", "")) == "or" and int(co_lg96.courses_finies) == 1, "l'arrivée : le record (%s) et la médaille d'or" % co_lg96.temps(float(co_lg96.records.get("cercle", {}).get("t", 0.0))))
	_ok(int(inventory_v28.count("piece")) - p0_lg96 == 19, "les pièces des trois médailles, la première fois (+%d)" % (int(inventory_v28.count("piece")) - p0_lg96))
	# on repart (la Ronde) puis on descend : la course s'arrête
	co_lg96._sous_depart.clear()
	en_lg96.v = 5.0
	co_lg96.tick(0.016, (co_lg96.arches["ronde"][0]["pos"] as Vector3) + Vector3(0, 0.3, 0))
	_ok(co_lg96.en_course == "ronde", "la Ronde des Remparts part")
	_interact_v28()
	await _att(0.3)
	_ok(co_lg96.en_course == "" and not en_lg96.conduit, "descendu de l'engin : la course s'arrête")
	co_lg96.borne("cercle")
	_ok("record" in str(message.text) and "or" in str(message.text), "la borne dit le record et la médaille")
	var tr_lg96: Dictionary = lg96.trouvailles()
	_ok(int(tr_lg96.get("course_lunegarde", 0)) == 1 and int(tr_lg96.get("or_lunegarde", 0)) == 1, "les trouvailles des courses")


## (v2) Les Livraisons : un colis, la colonne de lumière sur la porte, on livre (des pièces) ; trop tard : raté.
func _livraisons_lg96(lg96: Node3D, il_lg96: Node3D) -> void:
	var lv_lg96: Node3D = lg96.get("livraisons")
	_ok(lv_lg96 != null and il_lg96.spots.has("livraisons"), "le comptoir des Livraisons Éclair et la place de Roquet")
	if lv_lg96 == null:
		return
	place_player_v35(lv_lg96.comptoir - il_lg96.dir(lv_lg96.ANGLE) * 2.2 + Vector3(0, 0.3, 0), il_lg96.dir(lv_lg96.ANGLE))
	await _att(0.5)
	var p0_lg96: int = int(inventory_v28.count("piece"))
	lv_lg96.prendre()
	_ok(not lv_lg96.colis.is_empty() and lv_lg96._colonne.visible and "colis" in str(message.text), "un colis : « %s »" % str(message.text).left(90))
	if lv_lg96.colis.is_empty():
		return
	var dest_lg96: Vector3 = lv_lg96.colis["pos"]
	_ok(float(lv_lg96.colis["limite"]) > 25.0 and il_lg96.contains(dest_lg96), "pour une porte de la ville, en %d s" % int(lv_lg96.colis["limite"]))
	place_player_v35(dest_lg96 + Vector3(0, 0.3, 0), Vector3(0, 0, -1))
	await _att(0.6)
	_ok(lv_lg96.colis.is_empty() and int(lv_lg96.livres) == 1 and not lv_lg96._colonne.visible, "livré : « %s »" % str(message.text).left(80))
	_ok(int(inventory_v28.count("piece")) - p0_lg96 == 4, "des pièces (en avance : 4)")
	place_player_v35(lv_lg96.comptoir - il_lg96.dir(lv_lg96.ANGLE) * 2.2 + Vector3(0, 0.3, 0), il_lg96.dir(lv_lg96.ANGLE))
	await _att(0.4)
	lv_lg96.prendre()
	lv_lg96.colis["t"] = float(lv_lg96.colis["limite"]) + 1.0
	await _att(0.3)
	_ok(lv_lg96.colis.is_empty() and int(lv_lg96.rates) == 1 and int(lv_lg96.serie) == 0, "trop tard : raté, la série repart à zéro")
	var sv_lg96: Dictionary = lg96.serialize()
	_ok(int((sv_lg96.get("livraisons", {}) as Dictionary).get("livres", 0)) == 1 and (sv_lg96.get("courses", {}) as Dictionary).has("records"), "la sauvegarde garde les livraisons et les records")


func _entrer_lg96(i_lg96: int) -> bool:
	maisons_v81.enter(i_lg96)
	await _att(0.3)
	for k_lg96 in range(60):
		if not maisons_v81.busy:
			break
		await _att(0.1)
	return maisons_v81.inside and maisons_v81.room != null and is_instance_valid(maisons_v81.room)


func _sortir_lg96() -> void:
	maisons_v81.leave()
	await _att(0.3)
	for k_lg96 in range(60):
		if not maisons_v81.busy:
			break
		await _att(0.1)


## (v3) Les intérieurs : dans chaque quartier, la palette des loups (murs, sols, tableaux, tapis), le filet de
## néon et son interrupteur (dont on se souvient), les objets des loups et leurs interactions ; le terminal
## donne les nouvelles ; dans une boutique, le néon seulement.
func _interieurs_lg96(lg96: Node3D) -> void:
	var IntLG = load("res://scripts/ext_lunegarde/interieurs_lunegarde.gd")
	maisons_v81.collect()
	var par_genre_lg96: Dictionary = {}
	var boutique_lg96: int = -1
	var palettes_lg96: Dictionary = {}
	for i_lg96 in range(maisons_v81.portes.size()):
		var e_lg96: Dictionary = maisons_v81.portes[i_lg96]
		if not bool(e_lg96.get("lunegarde", false)):
			continue
		if str(e_lg96.get("proprio", "")) != "" or e_lg96.has("metier"):
			if boutique_lg96 < 0:
				boutique_lg96 = i_lg96
			continue
		var g_lg96: String = str(e_lg96.get("lg_genre", ""))
		palettes_lg96["%s_%d" % [g_lg96, IntLG.variante(e_lg96)]] = true
		if not par_genre_lg96.has(g_lg96):
			par_genre_lg96[g_lg96] = i_lg96
	_ok(par_genre_lg96.size() == 5, "des maisons dans les cinq quartiers : %s" % str(par_genre_lg96.keys()))
	_ok(palettes_lg96.size() >= 12, "des intérieurs variés : %d palettes différentes sur 15" % palettes_lg96.size())
	var vus_lg96: Dictionary = {}
	var nb_ok_lg96: int = 0
	for g2_lg96 in par_genre_lg96:
		var i2_lg96: int = par_genre_lg96[g2_lg96]
		var dedans_lg96: bool = await _entrer_lg96(i2_lg96)
		if not dedans_lg96:
			_ok(false, "on entre dans une maison du quartier %s" % g2_lg96)
			continue
		var R_lg96 = maisons_v81.R
		var cur_lg96: Dictionary = maisons_v81.cur
		var attendu_lg96: Dictionary = (IntLG.PALETTES[g2_lg96] as Array)[IntLG.variante(cur_lg96)]
		var bon_lg96: bool = R_lg96.pal["tableaux"] == IntLG.TABLEAUX and R_lg96.pal["tapis"] == IntLG.TAPIS and R_lg96.pal["mur"] == attendu_lg96["mur"]
		var mur_lg96: StandardMaterial3D = R_lg96.kit.mats["mur"]
		bon_lg96 = bon_lg96 and mur_lg96.albedo_texture != null and str(attendu_lg96["mur"][0]).get_file() in mur_lg96.albedo_texture.resource_path
		var filet_lg96: Node = maisons_v81.room.find_child("Neons_Lunegarde", true, false)
		var sol_lg96: Array = maisons_v81.ctx.get("lunegarde_sol", [])
		var murs_lg96: Array = maisons_v81.ctx.get("lunegarde_mur", [])
		for o_lg96 in sol_lg96 + murs_lg96:
			vus_lg96[str(o_lg96)] = true
		var inter_lg96: Dictionary = {}
		for it_lg96 in maisons_v81._its:
			if "néons" in str(it_lg96["text"]):
				inter_lg96 = it_lg96
		if bon_lg96 and filet_lg96 != null and sol_lg96.size() >= 2 and murs_lg96.size() >= 2 and not inter_lg96.is_empty():
			nb_ok_lg96 += 1
		else:
			print("NOTE Lunegarde %s : palette %s, néons %s, sol %s, murs %s" % [g2_lg96, str(bon_lg96), str(filet_lg96 != null), str(sol_lg96), str(murs_lg96)])
		if g2_lg96 == "colombage" and not inter_lg96.is_empty() and filet_lg96 != null:
			# l'interrupteur
			(inter_lg96["call"] as Callable).call()
			var tube_lg96: MeshInstance3D = filet_lg96.get_child(0)
			_ok(not bool(maisons_v81.state().get("lg_neons", true)) and tube_lg96.material_override == R_lg96.kit.mats["lg_neon_eteint"], "l'interrupteur éteint les néons")
			await _sortir_lg96()
			await _entrer_lg96(i2_lg96)
			var filet2_lg96: Node = maisons_v81.room.find_child("Neons_Lunegarde", true, false)
			_ok(filet2_lg96 != null and (filet2_lg96.get_child(0) as MeshInstance3D).material_override == maisons_v81.R.kit.mats["lg_neon_eteint"], "on revient : ils sont toujours éteints")
			var nv_lg96: String = IntLG.nouvelles(maisons_v81)
			_ok("LUNEGARDE-NET" in nv_lg96 and "Livraisons" in nv_lg96 and "Courses" in nv_lg96, "le terminal : « %s »" % nv_lg96.replace("\n", " / ").left(120))
		await _sortir_lg96()
	_ok(nb_ok_lg96 == par_genre_lg96.size(), "dans les cinq quartiers, un intérieur de loup : palette, néons, objets au sol et aux murs (%d / %d)" % [nb_ok_lg96, par_genre_lg96.size()])
	print("NOTE Lunegarde : objets vus %s" % str(vus_lg96.keys()))
	_ok(vus_lg96.size() >= 7, "des objets de loups variés (%d sortes)" % vus_lg96.size())
	_ok(not maisons_v81.inside, "on ressort")
	if boutique_lg96 >= 0:
		var bdedans_lg96: bool = await _entrer_lg96(boutique_lg96)
		_ok(bdedans_lg96 and maisons_v81.room.find_child("Neons_Lunegarde", true, false) != null and (maisons_v81.ctx.get("lunegarde_sol", []) as Array).is_empty() and maisons_v81.ctx.has("marchand"), "dans une boutique : les néons, le marchand, pas de panier-lit")
		await _sortir_lg96()
