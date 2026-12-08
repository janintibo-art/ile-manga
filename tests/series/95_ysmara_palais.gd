## V258 : le palais du roi Gloup XIV, à Haute-Gelée, et la salle des Anciens dessous. Le palais se construit
## avec l'île (le pavillon, la grande porte, la salle du trône, la salle des Anciens, ses quatre miroirs tournés
## vers les quatre villes, cinq Anciens) ; le roi est sur son trône ; le dôme arrête (dehors, dedans) sauf par
## le couloir ; la grille et la porte sont fermées ; la quête du plateau (le guichet de la confiserie, la grille
## qui laisse passer le plateau, le roi qui le mange) ; les chapeaux (le bon ouvre la trappe) ; l'escalier
## secret (les miroirs voient leur ville, l'œil suit du regard, on n'est pas « repêché », les soleils ne
## l'éclairent pas, un Ancien se tourne vers nous) ; on remonte ; on entre chez un Dignitaire sans être
## « repêché » ; les noms pour parler ; la sauvegarde.
const NOM := "95_ysmara_palais"
const Pal258 = preload("res://scripts/planete_v222/palais_v258.gd")


func _rayon258(a: Vector3, b: Vector3) -> Dictionary:
	var esp: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(a, b, 1)
	var sauf: Array = []
	if pc_body != null:
		sauf.append(pc_body.get_rid())
	if vr_body != null:
		sauf.append(vr_body.get_rid())
	q.exclude = sauf
	return esp.intersect_ray(q)


func _porte258(p: Vector3) -> int:
	for i in range(maisons_v81.portes.size()):
		if (maisons_v81.portes[i]["door"] as Vector3).distance_to(p) < 0.6:
			return i
	return -1


func _serie() -> void:
	var ys258: Node3D = planete_v222
	ys258.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	temps_v56.set_hour(11.0)
	var bl258: Node3D = ys258.blobs
	bl258.load_data({})
	bl258.tous_nes()
	var il258: Node3D = bl258.ville
	var pa258: Node3D = il258.palais_v258
	_ok(pa258 != null and pa258.p0 != Vector3.ZERO and pa258.salle != Vector3.ZERO, "le palais et la salle des Anciens sont construits avec l'île")
	_ok(pa258.chapeaux.size() == 12 and pa258.portraits.size() == 4 and pa258.miroirs.size() == 4 and pa258.anciens.size() == 5, "douze chapeaux, quatre portraits, quatre miroirs, cinq Anciens")
	# les miroirs regardent bien vers leur ville (la même que celle de leurs scripts)
	var villes258: Dictionary = {"pogo": ys258.givres, "mycelia": ys258.nyctals, "vertige": ys258.eclats, "grouillebourg": ys258.trognes}
	var bien258: int = 0
	for m258 in pa258.miroirs:
		var chef258: Node3D = villes258[str(m258["id"])]
		var vers258: Vector3 = chef258.ville.centre - il258.centre
		vers258.y = 0.0
		if vers258.normalized().dot(m258["dir"]) > 0.999:
			bien258 += 1
	_ok(bien258 == 4, "chaque miroir est tourné vers sa ville (%d / 4)" % bien258)
	var face258: int = 0
	for m4_258 in pa258.miroirs:
		var nd258: Node3D = m4_258["noeud"]
		var vm258: Vector3 = pa258.salle - nd258.global_position
		vm258.y = 0.0
		if nd258.global_basis.z.normalized().dot(vm258.normalized()) > 0.95:
			face258 += 1
		else:
			print("NOTE miroir %s : face %s, vers le milieu %s" % [str(m4_258["id"]), str(nd258.global_basis.z), str(vm258.normalized())])
	_ok(face258 == 4, "chaque miroir fait face au milieu de la salle (%d / 4)" % face258)
	# aucun nuage (qui se tourne vers nous) ne traverse la salle des Anciens
	var nuage258: int = 0
	for n258 in il258.nuages:
		var mn258: MeshInstance3D = n258
		var pn258: Vector3 = mn258.global_position
		var sc258: float = mn258.scale.y
		if Vector2(pn258.x - pa258.salle.x, pn258.z - pa258.salle.z).length() < sc258 * 0.8 + Pal258.SALLE_R + 1.0 and pn258.y + sc258 * 0.5 > pa258.salle.y - 1.0:
			nuage258 += 1
	_ok(nuage258 == 0, "aucun nuage ne traverse la salle des Anciens (%d)" % nuage258)
	# la salle des Anciens : sous le palais, dans la roche de l'île (loin du bord de la montagne renversée)
	var s258: Vector3 = pa258.salle
	_ok(s258.y < il258.centre.y - 25.0 and Vector2(s258.x - il258.centre.x, s258.z - il258.centre.z).length() + Pal258.SALLE_R < 102.0, "la salle des Anciens est creusée dans la roche, sous le palais (%.0f m sous l'herbe)" % (il258.centre.y - s258.y))
	# le roi, sur son trône
	await _att(1.0)
	var roi258: Node3D = bl258.by_id.get("gloup")
	_ok(roi258 != null and Vector2(roi258.global_position.x - pa258.trone.x, roi258.global_position.z - pa258.trone.z).length() < 1.0 and absf(roi258.global_position.y - pa258.trone.y) < 0.35, "le roi Gloup XIV est sur son trône (à %.2f m)" % (roi258.global_position.distance_to(pa258.trone) if roi258 != null else -1.0))
	_ok(roi258 != null and roi258.vr_label.text == "Gâchette droite : parler à Sa Majesté" and talk_label_v126(roi258.display_name) == "parler à Sa Majesté", "pour lui parler : « %s »" % talk_label_v126(roi258.display_name if roi258 != null else ""))
	_ok(talk_label_v126("Capitaine Gelbert") == "parler au Capitaine Gelbert" and talk_label_v126("Son Excellence Glucose") == "parler à Son Excellence" and talk_label_v126("Le Grand Chambellan Gélon") == "parler au Grand Chambellan Gélon" and talk_label_v126("Gommette") == "parler à Gommette", "les titres : « parler au Capitaine Gelbert », « parler à Son Excellence »")
	# le dôme arrête, de dehors (sauf le couloir, fermé par la grande porte) et de dedans
	var p258: Vector3 = pa258.p0
	var dehors258: int = 0
	for deg258 in [0.0, 60.0, 130.0, 180.0, 230.0, 233.0, 290.0]:
		var d258 := Vector3(cos(deg_to_rad(deg258)), 0, sin(deg_to_rad(deg258)))
		var h258: Dictionary = _rayon258(p258 + d258 * 26.0 + Vector3(0, 1.6, 0), p258 + d258 * 8.0 + Vector3(0, 1.6, 0))
		if not h258.is_empty() and Vector2(h258.position.x - p258.x, h258.position.z - p258.z).length() > 17.5:
			dehors258 += 1
		else:
			print("NOTE dehors, vers %.0f° : %s" % [deg258, ("arrêté à %.2f m par %s" % [Vector2(h258.position.x - p258.x, h258.position.z - p258.z).length(), str(h258.collider)]) if not h258.is_empty() else "rien"])
	_ok(dehors258 == 7, "de dehors, le dôme arrête avant sa goutte (%d / 7)" % dehors258)
	var dedans258: int = 0
	for deg2_258 in [33.75, 123.75, 146.25, 168.75, 191.25, 236.25]:
		var d2_258 := Vector3(cos(deg_to_rad(deg2_258)), 0, sin(deg_to_rad(deg2_258)))
		var h2_258: Dictionary = _rayon258(p258 + Vector3(0, 1.6, 0), p258 + d2_258 * 16.0 + Vector3(0, 1.6, 0))
		var r2_258: float = Vector2(h2_258.position.x - p258.x, h2_258.position.z - p258.z).length() if not h2_258.is_empty() else -1.0
		if r2_258 > 11.3 and r2_258 < 12.2:
			dedans258 += 1
		else:
			print("NOTE dedans, vers %.0f° : arrêté à %.2f m" % [deg2_258, r2_258])
	_ok(dedans258 == 6, "dedans, la rotonde arrête à la colonnade (%d / 6)" % dedans258)
	var couloir_a258: Vector3 = pa258.L(0, 1.2, Pal258.PAV_Z1 + 3.0)
	var couloir_b258: Vector3 = pa258.L(0, 1.2, Pal258.PAV_Z0 - 1.0)
	var h3_258: Dictionary = _rayon258(couloir_a258, couloir_b258)
	_ok(not h3_258.is_empty() and absf(h3_258.position.z - pa258.L(0, 0, Pal258.PAV_Z1 - 0.25).z) < 0.4, "la grande porte est fermée")
	var g258: Vector3 = il258.grille
	_ok(not _rayon258(g258 + Vector3(0, 1.0, 3.0), g258 + Vector3(0, 1.0, -3.0)).is_empty(), "la grille d'or est fermée")
	# la quête du plateau : le guichet de la confiserie
	var out258 := Vector3.ZERO
	for b258 in il258.portes_v257:
		if str(b258["proprio"]) == "pectine":
			out258 = b258["out"]
	place_player_v35(pa258.guichet + out258 * 1.1 + Vector3(0, 0.2, 0), -out258)
	await _att(0.6)
	_ok("plateau du roi" in donjon_v35.prompt(_pos()), "devant la confiserie : « %s »" % donjon_v35.prompt(_pos()))
	_ok(int(ys258.trouvailles().get("plateau_pris", 0)) == 0, "le plateau n'est pas encore pris")
	bl258.prendre_plateau()
	_ok(bl258.plateau == "porte" and not pa258._plateau_guichet.visible and "plateau" in str(message.text), "on prend le plateau du roi : « %s »" % str(message.text).left(60))
	_ok(int(ys258.trouvailles().get("plateau_pris", 0)) == 1, "les habitants le savent (trouvaille : plateau_pris)")
	# la grille laisse passer le plateau ; la porte s'ouvre
	place_player_v35(g258 + Vector3(0, 0.2, 3.0), Vector3(0, 0, -1))
	await _att(0.4)
	bl258.grille()
	_ok(bool(bl258.palais_ouvert) and "plateau" in str(message.text), "la grille : « %s »" % str(message.text).left(70))
	await _att(3.6)
	_ok(pa258.ouv_grille > 0.99 and pa258.ouv_porte > 0.99, "la grille et la porte s'ouvrent (%.2f, %.2f)" % [pa258.ouv_grille, pa258.ouv_porte])
	await _images(3)
	_ok(_rayon258(g258 + Vector3(0, 1.0, 3.0), g258 + Vector3(0, 1.0, -3.0)).is_empty(), "on passe la grille")
	_ok(_rayon258(couloir_a258, couloir_b258).is_empty(), "on passe la grande porte, le couloir mène à la salle du trône")
	# la salle du trône : le roi reçoit le plateau
	place_player_v35(pa258.L(0, 0.2, 6.0), Vector3(0, 0, -1))
	await _att(0.8)
	_ok(il258.zone_at(_pos()) == "hg_trone" and "trône" in bl258.place_name(_pos()) and bl258.contains(_pos()), "dans la salle du trône : « %s »" % bl258.place_name(_pos()))
	var pieces258: int = inventory_v28.count("piece")
	place_player_v35(pa258.L(0, 0.2, -0.5), Vector3(0, 0, -1))
	await _att(1.0)
	_ok(bl258.plateau == "livre" and pa258._plateau_roi.visible and "gloup" in str(message.text), "le roi engloutit la gelée de lune : « %s »" % str(message.text).left(70))
	_ok(inventory_v28.count("piece") == pieces258 + 40, "le roi donne 40 pièces (%d)" % (inventory_v28.count("piece") - pieces258))
	_ok(int(ys258.trouvailles().get("plateau_roi", 0)) == 1 and int(ys258.trouvailles().get("palais_blobs", 0)) == 1, "trouvailles : plateau_roi, palais_blobs")
	# les chapeaux : un mauvais (rien ne s'ouvre), le bon (la trappe)
	var c0_258: Vector3 = pa258.chapeaux[0][3]
	place_player_v35(c0_258 + Vector3(0, 0.2, 0), Vector3(1, 0, 0))
	await _att(0.5)
	_ok("chapeau" in donjon_v35.prompt(_pos()), "devant le portemanteau : « %s »" % donjon_v35.prompt(_pos()))
	bl258.chapeau(0)
	await _att(0.3)
	_ok(not bool(bl258.passage) and "melon" in str(message.text) and (pa258.chapeaux[0][0] as Node3D).position.y > float(pa258.chapeaux[0][1]) + 0.05, "le melon se soulève : « %s »" % str(message.text).left(50))
	_ok(Pal258.CHAPEAUX[Pal258.BON_CHAPEAU] == "pierre", "le bon chapeau : le vieux chapeau de pierre")
	bl258.chapeau(Pal258.BON_CHAPEAU)
	await _att(2.5)
	_ok(bool(bl258.passage) and pa258.ouv_trappe > 0.99 and pa258._dalle.global_position.distance_to(pa258.trappe) > 2.0, "le chapeau de pierre ouvre la trappe derrière le trône : « %s »" % str(message.text).left(60))
	place_player_v35(pa258.trappe + Vector3(1.8, 0.2, 0.0), Vector3(-1, 0, 0))
	await _att(0.5)
	_ok("escalier secret" in donjon_v35.prompt(_pos()), "à la trappe : « %s »" % donjon_v35.prompt(_pos()))
	# l'escalier secret : la salle des Anciens
	await bl258.descendre_salle()
	await _att(1.2)
	_ok(bl258.dans_salle(_pos()) and pa258.rendus >= 1 and bool(bl258.salle_vue), "on descend dans la salle des Anciens (les miroirs ont pris leur image : %d)" % pa258.rendus)
	_ok("salle ronde" in str(message.text), "la première fois : « %s »" % str(message.text).left(60))
	var vise258: int = 0
	for m2_258 in pa258.miroirs:
		var cam258: Camera3D = m2_258["cam"]
		var chef2_258: Node3D = villes258[str(m2_258["id"])]
		var cible258: Vector3 = chef2_258.ville.centre + Vector3(0, 5, 0)
		if (-cam258.global_basis.z).dot((cible258 - cam258.global_position).normalized()) > 0.99 and cam258.global_position.distance_to(cible258) < 140.0:
			vise258 += 1
	_ok(vise258 == 4, "chaque miroir montre sa ville, vue d'en haut (%d / 4)" % vise258)
	_ok(not ys258.ciel.vespa.visible and not ys258.ciel.ilo.visible, "les soleils d'Ysmara n'éclairent pas la salle")
	_ok(il258.zone_at(_pos()) == "hg_salle" and "Anciens" in bl258.place_name(_pos()), "« %s »" % bl258.place_name(_pos()))
	var ici258: Vector3 = _pos()
	await _att(1.5)
	_ok(_pos().distance_to(ici258) < 1.0 and bool(bl258.sur_ile), "on reste dans la salle (personne ne nous « repêche »)")
	# le Grand Œil suit du regard
	var oe258: Node3D = pa258._oeil_pivot
	var tete258: Vector3 = _pos() + Vector3(0, 1.6, 0)
	_ok((-oe258.global_basis.z).dot((tete258 - oe258.global_position).normalized()) > 0.9, "le Grand Œil nous regarde")
	# un Ancien se tourne vers nous ; on l'écoute
	var an258: Node3D = null
	for a258 in pa258.anciens:
		if str(a258.id) == "carraghene":
			an258 = a258
	var dir258: Vector3 = Vector3.ZERO
	for m3_258 in pa258.miroirs:
		if str(m3_258["id"]) == "pogo":
			dir258 = m3_258["dir"]
	place_player_v35(an258.global_position - dir258 * 1.6 + Vector3(0, 0.2, 0), dir258)
	await _att(2.5)
	_ok(an258.regarde(_pos()), "Carraghène se tourne vers nous")
	_ok("Ancien" in donjon_v35.prompt(_pos()) or "Carraghène" in donjon_v35.prompt(_pos()), "devant lui : « %s »" % donjon_v35.prompt(_pos()))
	bl258.ancien("carraghene")
	_ok("Pogo" in str(message.text), "Carraghène : « %s »" % str(message.text).left(60))
	_ok(int(ys258.trouvailles().get("salle_anciens", 0)) == 1, "trouvaille : salle_anciens")
	# on remonte
	place_player_v35(pa258.remonter + Vector3(0, 0.2, 0), Vector3(0, 0, -1))
	await _att(0.4)
	_ok("remonter" in donjon_v35.prompt(_pos()), "au pied de l'escalier : « %s »" % donjon_v35.prompt(_pos()))
	await bl258.remonter_palais()
	await _att(0.8)
	_ok(pa258.dans_trone(_pos()) and _pos().distance_to(pa258.trappe) < 4.0 and ys258.ciel.vespa.visible, "on remonte dans la salle du trône, derrière le trône (le soleil revient dehors)")
	# chez un Dignitaire, on reste chez lui (V257 : on se faisait « repêcher » hors de la maison)
	maisons_v81.collect()
	var seuil258: Vector3 = il258.points["porte_gelon"]
	place_player_v35(seuil258 + Vector3(0, 0.2, 0), Vector3.FORWARD)
	await _att(0.8)
	var i258: int = _porte258(seuil258)
	_ok(i258 >= 0, "la maison de Gélon a sa porte")
	if i258 >= 0:
		maisons_v81.enter(i258)
		await _att(0.3)
		for k258 in range(60):
			if not maisons_v81.busy:
				break
			await _att(0.1)
		await _att(1.6)
		_ok(maisons_v81.inside and ys258.dedans() and _pos().distance_to(maisons_v81.STAGE) < 40.0, "chez Gélon, on reste dans la pièce (l'île ne nous « repêche » pas)")
		maisons_v81.leave()
		await _att(0.3)
		for k2_258 in range(60):
			if not maisons_v81.busy:
				break
			await _att(0.1)
		await _att(0.8)
		_ok(not maisons_v81.inside and _pos().distance_to(seuil258) < 3.0 and il258.contains(_pos()), "on ressort devant la porte, sur l'île")
	# la construction : par morceaux
	var pire258: Array = ["", 0.0]
	for e258 in il258.etapes_ms:
		if float(e258[1]) > float(pire258[1]):
			pire258 = e258
	print("NOTE Haute-Gelée (avec le palais) : le plus long morceau %s, %.0f ms" % [str(pire258[0]), float(pire258[1])])
	_ok(float(pire258[1]) < 60.0, "le palais se construit par morceaux (le plus long : %s, %.0f ms)" % [str(pire258[0]), float(pire258[1])])
	# la sauvegarde
	var sv258: Dictionary = ys258.serialize()
	var b258: Dictionary = sv258.get("blobs", {})
	_ok(str(b258.get("plateau", "")) == "livre" and bool(b258.get("palais", false)) and bool(b258.get("passage", false)) and bool(b258.get("salle", false)), "la sauvegarde garde le plateau, le palais ouvert, le passage, la salle")
	bl258.load_data({})
	await _images(3)
	_ok(not bool(bl258.palais_ouvert) and pa258.ouv_grille < 0.01 and pa258._plateau_guichet.visible and not pa258._plateau_roi.visible, "une nouvelle partie : la grille fermée, le plateau sur sa table")
	_ok(not _rayon258(g258 + Vector3(0, 1.0, 3.0), g258 + Vector3(0, 1.0, -3.0)).is_empty(), "une nouvelle partie : la grille arrête de nouveau")
	bl258.load_data(b258)
	_ok(pa258.ouv_grille > 0.99 and pa258.ouv_trappe > 0.99, "on recharge : le palais ouvert, la trappe ouverte")
	bl258.load_data({})
	place_player_v35(il258.W(0, 30, 0.2), Vector3(0, 0, -1))
	await _att(0.5)
	ys258.load_data({})
	await _att(0.5)
