## V199 : la VR, sans casque (les tests tournent sans OpenXR : on monte les pièces à la main).
##   - les mains : une paume, quatre doigts de trois phalanges, un pouce ; la gâchette et la poignée
##     ferment les doigts autour du manche (vers la paume : -X pour la main droite, +X pour la gauche) ;
##     une arme en main : le poing reste fermé ;
##   - le menu VR est posé dans le monde, devant la tête (il ne la suit plus) ; un rayon part de la
##     manette (pose « aim ») : la ligne visée devient le choix en cours ; si on perd le panneau de vue,
##     il revient devant soi ;
##   - la vue de dehors : une seconde origine XR, derrière la tête (2,6 m) et au-dessus (75 cm) ; contre un
##     mur, elle se rapproche ; le héros est dessiné là où est le joueur, tourné vers où il marche ; on
##     revient dans la peau quand un menu est ouvert.
const NOM := "35_vr"


func _bout(art: Array) -> Vector3:
	var j: Node3D = art[2]
	return j.to_global(Vector3(0, -0.02, 0))


func _serie() -> void:
	# ------------------------------------------------------------------ les mains
	var o := XROrigin3D.new()
	o.name = "Origine_essai_v199"
	add_child(o)
	o.global_position = Vector3(5000, 200, 5000)
	var cd := XRController3D.new()
	o.add_child(cd)
	var cg := XRController3D.new()
	cg.position = Vector3(-0.3, 0, 0)
	o.add_child(cg)
	var md: Node3D = load("res://scripts/vr_mains_v199.gd").new()
	md.setup(cd, false)
	var mg: Node3D = load("res://scripts/vr_mains_v199.gd").new()
	mg.setup(cg, true)
	await _images(3)
	var dd: Dictionary = md._doigts
	_ok(dd.size() == 4 and (dd["index"] as Array).size() == 3 and md._pouce.size() == 3, "la main : quatre doigts de trois phalanges et un pouce")
	var meshes: int = md.find_children("*", "MeshInstance3D", true, false).size()
	_ok(meshes >= 20, "la main est dessinée (%d morceaux)" % meshes)
	var ouvert_d: Vector3 = cd.to_local(_bout(dd["index"]))
	var ouvert_g: Vector3 = cg.to_local(_bout(mg._doigts["index"]))
	md.essai_ferme = 1.0
	mg.essai_ferme = 1.0
	await _images(30)
	var ferme_d: Vector3 = cd.to_local(_bout(dd["index"]))
	var ferme_g: Vector3 = cg.to_local(_bout(mg._doigts["index"]))
	# fermé, le bout de l'index revient près de la paume (il fait le tour du manche, côté paume : -X à droite)
	var paume_d := Vector3(0.032, -0.002, 0.0)
	var paume_g := Vector3(-0.032, -0.002, 0.0)
	_ok(ferme_d.distance_to(paume_d) < ouvert_d.distance_to(paume_d) - 0.02 and ferme_d.x < 0.0, "main droite : l'index se ferme autour du manche, vers la paume (%.3f m -> %.3f m de la paume)" % [ouvert_d.distance_to(paume_d), ferme_d.distance_to(paume_d)])
	_ok(ferme_g.distance_to(paume_g) < ouvert_g.distance_to(paume_g) - 0.02 and ferme_g.x > 0.0, "main gauche : de même, de l'autre côté (%.3f m -> %.3f m)" % [ouvert_g.distance_to(paume_g), ferme_g.distance_to(paume_g)])
	md.essai_ferme = -1.0
	md.tient = true
	await _images(30)
	var tenu: Vector3 = cd.to_local(_bout(dd["majeur"]))
	_ok(tenu.x < 0.0, "une arme en main : le poing reste fermé (x %.3f)" % tenu.x)
	o.queue_free()
	# ------------------------------------------------------------------ le menu VR et son rayon
	var o2 := XROrigin3D.new()
	add_child(o2)
	o2.global_position = Vector3(5000, 200, 5000)
	var tete := XRCamera3D.new()
	o2.add_child(tete)
	tete.position = Vector3(0, 1.65, 0)
	var droite := XRController3D.new()
	o2.add_child(droite)
	var visee := XRController3D.new()
	o2.add_child(visee)
	var m: Node = load("res://scripts/menu_v8.gd").new()
	add_child(m)
	m.visee = visee
	m.setup(true, tete, droite)
	m.open_menu()
	await _images(3)
	var p: Node3D = m.vr_panel
	var devant: Vector3 = p.global_position - tete.global_position
	_ok(p.get_parent() == o2 and absf(Vector2(devant.x, devant.z).length() - 1.8) < 0.1 and devant.z < 0.0, "le menu est posé dans le monde, devant la tête (à %.2f m)" % Vector2(devant.x, devant.z).length())
	_ok(m.options.size() >= 4 and (m.vr_rangees[0] as Label3D).visible and (m.vr_rangees[0] as Label3D).text != "", "une ligne par choix (%d choix)" % m.options.size())
	# on vise la troisième ligne
	var cible: Vector3 = p.to_global(Vector3(0.1, m.RANGEE_HAUT - m.RANGEE_H * 2, 0))
	visee.global_position = tete.global_position + Vector3(0.2, -0.3, -0.2)
	visee.look_at(cible, Vector3.UP)
	await _images(3)
	_ok(m.selection == 2, "la ligne visée par le rayon devient le choix en cours (%d)" % m.selection)
	_ok(m.vr_rayon.visible and m.vr_point.visible, "le rayon et son point sont visibles")
	_ok(absf(m.vr_surbrillance.position.y - (m.RANGEE_HAUT - m.RANGEE_H * 2)) < 0.001, "la barre dorée est derrière la ligne visée")
	# on tourne la tête : au bout d'un moment, le panneau revient devant
	tete.rotation_degrees = Vector3(0, 120, 0)
	await _att(1.6)
	var devant2: Vector3 = p.global_position - tete.global_position
	var regard: Vector3 = -tete.global_basis.z
	_ok(Vector2(devant2.x, devant2.z).normalized().dot(Vector2(regard.x, regard.z).normalized()) > 0.9, "on tourne la tête : le panneau revient devant soi")
	m._close()
	await _images(2)
	_ok(not m.vr_rayon.visible and not p.visible, "menu fermé : plus de rayon ni de panneau")
	# V230 : les Paramètres (14 lignes dans le casque) tiennent dans le panneau, « Retour » compris
	m.open_menu()
	m._show_view("settings")
	await _images(2)
	var n230: int = m.options.size()
	var der230: Label3D = m.vr_rangees[n230 - 1]
	_ok(n230 <= m.vr_rangees.size() and der230.visible and str(m.options[n230 - 1]) == "Retour", "Paramètres dans le casque : %d lignes, toutes affichées, « Retour » la dernière" % n230)
	_ok(der230.position.y > -0.62, "« Retour » est dans le panneau, au-dessus de l'aide (à %.2f m)" % der230.position.y)
	# V235 : les Paramètres sont rangés par rubrique ; le bouton menu referme le menu
	_ok(n230 <= 5 and m.options.has("Son") and m.options.has("Jeu") and m.options.has("Image et fluidité") and m.options.has("Confort VR"), "les Paramètres : des rubriques (%d lignes) au lieu d'une longue liste" % n230)
	m._activate(m.options.find("Image et fluidité"))
	var lum235: bool = false
	for o235 in m.options:
		if str(o235).begins_with("Luminosité : "):
			lum235 = true
	_ok(str(m.view) == "set_image" and lum235 and str(m.options[m.options.size() - 1]) == "Retour", "la rubrique Image et fluidité : la luminosité, puis « Retour » (%d lignes)" % m.options.size())
	m._activate(m.options.size() - 1)
	_ok(str(m.view) == "settings" and int(m.selection) == 2, "« Retour » revient aux rubriques, sur la ligne d'où l'on vient")
	m._show_view("set_jeu")
	var sens235: bool = false
	for o235b in m.options:
		if str(o235b).begins_with("Sensations : "):
			sens235 = true
	_ok(sens235 and m.options.size() == 4, "la rubrique Jeu : langue, version, sensations")
	m._show_view("set_vr")
	_ok(m.options.size() >= 2 and str(m.options[m.options.size() - 1]) == "Retour" and not m.options.has("Son"), "la rubrique Confort VR : les réglages du casque, puis « Retour » (%d lignes)" % m.options.size())
	m.playing = true
	m.fermer_v235()
	await _images(2)
	_ok(not m.opened and not p.visible and not m.vr_rayon.visible, "le bouton menu une seconde fois : le menu se referme")
	m.open_menu()
	_ok(m.vr_titre != null and str(m.vr_titre.text).contains("MONDES DE TRAVERS") and str(m.vr_text.text).contains("mille histoires"), "le panneau : le nom du jeu en or, le titre de la page dessous")
	var faux230: Array[String] = []
	for i230 in range(15):
		faux230.append("Choix %d" % i230)
	faux230.append("Retour")
	m.options = faux230
	m._redraw()
	var bas230: Label3D = m.vr_rangees[15]
	_ok(bas230.visible and bas230.position.y > -0.62 and bas230.text.ends_with("Retour"), "avec 16 lignes, elles se resserrent : la dernière reste dans le panneau (à %.2f m)" % bas230.position.y)
	_ok(absf(float(m.vr_rangees[1].position.y) - float(m.vr_rangees[2].position.y) - float(m.rangee_h())) < 0.001 and float(m.rangee_h()) < 0.075, "le rayon vise les lignes resserrées (%.3f m par ligne)" % float(m.rangee_h()))
	m._close()
	m.queue_free()
	o2.queue_free()
	# V235 : les panneaux du mode testeur : pas de « Continuer », et ils ne suivent plus le regard
	var d235: Node3D = load("res://scripts/pnj/dialogue_v31.gd").new()
	add_child(d235)
	d235.setup(true)
	var anc235 := Node3D.new()
	add_child(anc235)
	anc235.global_position = xr_camera.global_position + Vector3.DOWN * 1.4
	var ch235: Array = [{"id": "a", "label": "Aller sur une île"}, {"id": "b", "label": "(Retour)"}]
	d235.open(anc235)
	d235.show_line("Mode testeur", "malin", "Où veux-tu aller ?  (page 1 / 6)", ch235, true)
	_ok(not d235._gate and d235._shown_choices().size() == 2, "mode testeur : les choix tout de suite, sans « Continuer »")
	d235.show_line("Mode testeur", "malin", "Où veux-tu aller ?  (page 1 / 6)", ch235)
	_ok(d235._gate, "ailleurs, un vrai texte se lit toujours avant de répondre")
	var pos235: Vector3 = d235._vr_panel.global_position
	var cap235: float = xr_camera.rotation.y
	xr_camera.rotation.y = cap235 + 0.6
	d235.show_line("Mode testeur", "malin", "Où veux-tu aller ?  (page 2 / 6)", ch235, true)
	_ok(d235._vr_panel.global_position.distance_to(pos235) < 0.01, "on regarde de côté et on change de page : le panneau reste où il est")
	xr_camera.rotation.y = cap235 + 2.6
	d235.show_line("Mode testeur", "malin", "Où veux-tu aller ?  (page 3 / 6)", ch235, true)
	_ok(d235._vr_panel.global_position.distance_to(pos235) > 0.5, "on lui tourne le dos : il revient devant soi")
	xr_camera.rotation.y = cap235
	d235.close()
	d235.queue_free()
	anc235.queue_free()
	# ------------------------------------------------------------------ la vue de dehors
	var v: Node = load("res://scripts/vr_vue_v199.gd").new()
	v.setup(self)
	await _images(2)
	_ok(v.origine2 != null and v.tete2 != null and v.origine2.get_parent() == self, "la seconde origine XR (la vue de dehors) existe")
	# à découvert, au-dessus de la mer
	var lieu := Vector3(60.0, 0.0, 140.0)
	vr_body.global_position = Vector3(lieu.x, 80.0, lieu.z)
	xr_origin.global_position = Vector3(lieu.x, 80.0, lieu.z)
	xr_origin.global_basis = Basis()
	xr_camera.position = Vector3(0, 1.6, 0)
	v._recul = v.RECUL
	v._suivre(0.016)
	var ecart: Vector3 = v.origine2.global_position - xr_origin.global_position
	_ok(absf(ecart.z - v.RECUL) < 0.05 and absf(ecart.y - v.HAUT) < 0.05, "la vue de dehors : derrière (%.2f m) et au-dessus (%.2f m)" % [ecart.z, ecart.y])
	# un mur juste derrière : la vue se rapproche
	var mur := StaticBody3D.new()
	var forme := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(6, 6, 0.3)
	forme.shape = bx
	mur.add_child(forme)
	mur.collision_layer = 1
	add_child(mur)
	mur.global_position = Vector3(lieu.x, 81.6, lieu.z + 1.2)
	await get_tree().physics_frame
	await get_tree().physics_frame
	v._suivre(0.016)
	var ecart2: Vector3 = v.origine2.global_position - xr_origin.global_position
	_ok(ecart2.z < 1.1 and ecart2.z > 0.1, "contre un mur : la vue se rapproche du héros (%.2f m)" % ecart2.z)
	mur.queue_free()
	# le héros, là où est le joueur, tourné vers où il marche
	vr_body.velocity = Vector3(1.5, 0, 0)
	for i in range(30):
		v._heros(0.016)
	var h: Node3D = pc_hero
	_ok(h.visible and Vector2(h.global_position.x - vr_body.global_position.x, h.global_position.z - vr_body.global_position.z).length() < 0.01, "le héros est dessiné là où est le joueur")
	var face: Vector3 = h.global_basis.z
	_ok(face.x > 0.8, "il est tourné vers où il marche (%.2f)" % face.x)
	vr_body.velocity = Vector3.ZERO
	h.visible = false
	# de dehors, les mains VR se cachent (on voit celles du héros) ; elles reviennent dans la peau
	v._montrer_mains(false)
	var mv: Node3D = right_hand.get_node_or_null("Manette_visible")
	_ok(mv != null and not mv.visible, "de dehors : les mains VR ne flottent plus sur la tête du héros")
	v._montrer_mains(true)
	_ok(mv.visible, "dans la peau : les mains reviennent")
	# la rotation au joystick : continue par défaut, par crans au choix (gardé dans les réglages)
	var r0: String = v.libelle_rotation()
	v.basculer_rotation()
	var r1: String = v.libelle_rotation()
	v.basculer_rotation()
	_ok(r0 == "Rotation VR : continue" and r1 == "Rotation VR : par crans" and not v.crans, "la rotation : continue, ou par crans au choix (%s / %s)" % [r0, r1])
	v.queue_free()
	v.origine2.queue_free()
	# ------------------------------------------------------------------ les conversations : le rayon aussi
	var dl: Node = load("res://scripts/pnj/dialogue_v31.gd").new()
	add_child(dl)
	dl.setup(true)
	var visee_avant: Variant = visee_droite_v199
	var vis := XRController3D.new()
	xr_origin.add_child(vis)
	visee_droite_v199 = vis
	xr_origin.global_position = Vector3(5000, 200, 5000)
	xr_origin.global_basis = Basis()
	xr_camera.position = Vector3(0, 1.6, 0)
	xr_camera.rotation = Vector3.ZERO
	var hab := Node3D.new()
	add_child(hab)
	hab.global_position = xr_camera.global_position + Vector3(0, -1.6, -2.2)
	dl.open(hab)
	dl.show_line("Essai", "de bonne humeur", "Bonjour.", [{"id": "a", "label": "Première réponse"}, {"id": "b", "label": "Deuxième réponse"}, {"id": "c", "label": "Troisième réponse, un peu plus longue que les autres pour voir"}])
	await _images(2)
	var pn: Node3D = dl._vr_panel
	_ok(dl._vr_choix.size() >= 3 and (dl._vr_choix[2] as Label3D).visible, "en VR, une ligne par réponse")
	var cib: Vector3 = pn.to_global(Vector3(0.1, (float(dl._vr_y[2][0]) + float(dl._vr_y[2][1])) * 0.5, 0))
	vis.global_position = xr_camera.global_position + Vector3(0.2, -0.3, -0.2)
	vis.look_at(cib, Vector3.UP)
	await _images(3)
	_ok(dl.selection == 2, "le rayon vise une réponse : elle devient le choix (%d)" % dl.selection)
	_ok(dl.vr_rayon.visible and dl.vr_point.visible and dl._vr_barre.visible, "le rayon, son point et la barre dorée sont là")
	var choisi: Array = []
	dl.chosen.connect(func(id): choisi.append(id))
	dl._vr_trigger_ready = true
	dl.vr_tick(0.0, 1.0, false)
	_ok(choisi == ["c"], "la gâchette répond (%s)" % str(choisi))
	# sans habitant en face (le mode testeur) : le panneau se pose devant soi
	hab.global_position = xr_camera.global_position + Vector3(0, -1.4, 0)
	dl.show_line("Mode testeur", "malin", "Que veux-tu faire ?", [{"id": "x", "label": "Voyager"}, {"id": "y", "label": "(Fermer)"}])
	await _images(2)
	var dv: Vector3 = pn.global_position - xr_camera.global_position
	_ok(dv.z < -1.0 and absf(dv.x) < 0.2, "le mode testeur s'ouvre devant soi (%.2f m)" % -dv.z)
	dl.close()
	await _images(1)
	_ok(not dl.vr_rayon.visible, "conversation finie : plus de rayon")
	visee_droite_v199 = visee_avant
	vis.queue_free()
	hab.queue_free()
	dl.queue_free()
	# ------------------------------------------------------------------ courir (clic du joystick gauche)
	_ok(is_equal_approx(_vitesse_xr_v199(0.016), WALK_SPEED), "en VR, on marche au départ")
	course_v199 = true
	hero_v28.stamina_lock = false
	hero_v28.stamina = hero_v28.STAMINA_MAX
	var vc: float = _vitesse_xr_v199(0.016)
	_ok(vc > WALK_SPEED * 1.4 and course_v199, "un clic : on court (%.1f m/s au lieu de %.1f)" % [vc, WALK_SPEED])
	hero_v28.stamina_lock = true
	var vl: float = _vitesse_xr_v199(0.016)
	_ok(is_equal_approx(vl, WALK_SPEED) and not course_v199, "à bout de souffle : on remarche")
	# V240 : dans le casque, l'endurance remonte (avant, à bout de souffle une fois, on ne pouvait plus jamais courir)
	hero_v28.stamina = 0.0
	hero_v28.stamina_lock = true
	var sol240: bool = false
	# au-dessus de la mer : on glisse une dalle sous les pieds, le temps du test
	var dalle240 := StaticBody3D.new()
	var forme240 := CollisionShape3D.new()
	var boite240 := BoxShape3D.new()
	boite240.size = Vector3(20.0, 1.0, 20.0)
	forme240.shape = boite240
	dalle240.add_child(forme240)
	add_child(dalle240)
	dalle240.global_position = vr_body.global_position + Vector3(0, -1.0, 0)
	await _images(2)
	for i240 in range(40):
		vr_body.velocity = Vector3(0, -2.0, 0)
		vr_body.move_and_slide()
		if vr_body.is_on_floor():
			sol240 = true
			break
		await _images(1)
	var t240: float = 0.0
	while hero_v28.stamina_lock and t240 < 8.0:
		vr_body.velocity = Vector3(0, -2.0, 0)
		vr_body.move_and_slide()
		hero_v28.vr_tick(0.1)
		t240 += 0.1
	_ok(sol240 and not hero_v28.stamina_lock and t240 < 6.0, "dans le casque, le souffle revient en marchant (%.1f s ; au sol %s/%s ; souffle %.1f ; course %s ; y %.1f)" % [t240, str(sol240), str(vr_body.is_on_floor()), hero_v28.stamina, str(course_v199), vr_body.global_position.y])
	dalle240.queue_free()
	course_v199 = false
	_clic_course_v199 = false
	var v240: float = 0.0
	course_v199 = true
	v240 = _vitesse_xr_v199(0.016)
	_ok(v240 > WALK_SPEED * 1.4 and course_v199, "et on peut de nouveau courir (%.1f m/s)" % v240)
	course_v199 = false
	hero_v28.stamina = hero_v28.STAMINA_MAX
	hero_v28.stamina_lock = false
	hero_v28.stamina = hero_v28.STAMINA_MAX
	# ------------------------------------------------------------------ la fluidité
	var fl: Node = load("res://scripts/vr_fluidite_v199.gd").new()
	fl.setup(self)
	await _images(2)
	fl.fluide = true
	fl.appliquer()
	var maison: MeshInstance3D = null
	for mi in find_child("Maison_village", true, false).find_children("*", "MeshInstance3D", true, false):
		maison = mi
	_ok(fl.lourds.size() >= 5 and fl.lourds.has(maison), "les modèles lourds sont trouvés (%d), la maison du village en est" % fl.lourds.size())
	_ok(is_equal_approx(maison.lod_bias, fl.BIAIS_LOURD) and is_equal_approx(get_viewport().mesh_lod_threshold, fl.SEUIL_FLUIDE), "fluidité optimisée : les versions allégées arrivent plus tôt")
	var tri_casque: int = fl._triangles(maison.mesh)
	_ok(fl.casques.size() == 7 and fl.casques.has(maison) and maison.mesh == fl.casques[maison] and tri_casque < 300000, "les sept modèles lourds ont leur version casque (%d), la maison : %d k triangles au lieu de 1923 k" % [fl.casques.size(), tri_casque / 1000])
	_ok(maison.mesh.surface_get_material(0) == (fl.entiers[maison] as Mesh).surface_get_material(0) and maison.mesh.get_aabb().size.distance_to((fl.entiers[maison] as Mesh).get_aabb().size) < 0.02, "la version casque garde la matière et la taille de l'original")
	var basse: GeometryInstance3D = fl.basses[0] if not fl.basses.is_empty() else null
	_ok(basse != null and basse.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "l'herbe rase ne fait plus d'ombre (%d nappes)" % fl.basses.size())
	var grand := 0
	for mm in find_children("*", "MultiMeshInstance3D", true, false):
		var g: MultiMeshInstance3D = mm
		if g.multimesh != null and g.multimesh.mesh != null and g.multimesh.mesh.get_aabb().size.y > 2.0 and g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
			grand += 1
	_ok(grand > 20, "les arbres et les grandes plantes gardent leur ombre (%d nappes)" % grand)
	fl.fluide = false
	fl.appliquer()
	_ok(is_equal_approx(maison.lod_bias, 1.0) and is_equal_approx(get_viewport().mesh_lod_threshold, fl.SEUIL_MAX) and basse.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON and maison.mesh == fl.entiers[maison], "détail maximum : tout revient comme avant")
	_ok(fl.libelle() == "Fluidité VR : détail maximum", "le réglage se lit dans les Paramètres (%s)" % fl.libelle())
	# V231 : le troisième choix, « priorité fluidité » (optimisée → priorité → détail maximum → optimisée)
	var cfg231 := ConfigFile.new()
	cfg231.load(fl.REGLAGES)
	var avant231: Array = [cfg231.get_value("vr", "fluide", null), cfg231.get_value("vr", "priorite", null)]
	fl.basculer()
	_ok(fl.fluide and not fl.priorite and fl.libelle() == "Fluidité VR : optimisée", "le menu : du détail maximum on passe à optimisée")
	fl.basculer()
	_ok(fl.fluide and fl.priorite and fl.libelle() == "Fluidité VR : priorité fluidité", "puis à priorité fluidité")
	_ok(is_equal_approx(maison.lod_bias, fl.BIAIS_LOURD) and maison.mesh == fl.casques[maison], "priorité fluidité garde tout ce que fait optimisée")
	var lissage233: int = get_viewport().msaa_3d
	_ok(get_viewport().msaa_3d == lissage233 and not fl.priorite_lancee, "le lissage ne change pas en cours de partie (il se choisit au lancement)")
	var xr233: bool = xr_active
	xr_active = true
	_ok(fl.libelle() == "Fluidité VR : priorité fluidité (au prochain lancement)", "dans le casque, le menu l'annonce : « %s »" % fl.libelle())
	xr_active = xr233
	fl.basculer()
	_ok(not fl.fluide and not fl.priorite and fl.libelle() == "Fluidité VR : détail maximum", "puis au détail maximum")
	for c231 in [["fluide", avant231[0]], ["priorite", avant231[1]]]:
		if c231[1] == null:
			if cfg231.has_section_key("vr", c231[0]):
				cfg231.erase_section_key("vr", c231[0])
		else:
			cfg231.set_value("vr", c231[0], c231[1])
	cfg231.save(fl.REGLAGES)
	fl.queue_free()
	# V239 : l'ombrage des recoins (SSAO) coupé dans le casque en « optimisée » et « priorité fluidité », au lancement
	var env239: Environment = null
	for c239 in get_children():
		if c239 is WorldEnvironment:
			env239 = (c239 as WorldEnvironment).environment
	var ssao239: bool = env239.ssao_enabled if env239 != null else true
	var cfg239 := ConfigFile.new()
	cfg239.load(fl.REGLAGES)
	cfg239.set_value("vr", "fluide", true)
	cfg239.set_value("vr", "priorite", false)
	cfg239.save(fl.REGLAGES)
	var xr239: bool = xr_active
	xr_active = true
	var fl239: Node = load("res://scripts/vr_fluidite_v199.gd").new()
	fl239.setup(self)
	_ok(env239 != null and not env239.ssao_enabled and not bool(fl239.recoins_lances) and env239.glow_enabled, "dans le casque, en fluidité optimisée : l'ombrage des recoins est coupé, le halo reste")
	_ok(fl239.libelle() == "Fluidité VR : optimisée", "le menu ne l'annonce pas (rien à relancer) : « %s »" % fl239.libelle())
	fl239.basculer()
	fl239.basculer()
	_ok(fl239.libelle() == "Fluidité VR : détail maximum (au prochain lancement)" and not env239.ssao_enabled, "détail maximum : les recoins reviendront au prochain lancement (« %s »)" % fl239.libelle())
	xr_active = xr239
	env239.ssao_enabled = ssao239
	for c239b in [["fluide", avant231[0]], ["priorite", avant231[1]]]:
		if c239b[1] == null:
			if cfg239.has_section_key("vr", c239b[0]):
				cfg239.erase_section_key("vr", c239b[0])
		else:
			cfg239.set_value("vr", c239b[0], c239b[1])
	cfg239.save(fl.REGLAGES)
	fl239.queue_free()
	# ------------------------------------------------------------------ V239 : l'affiche dans le chargement en casque
	var ch239: CanvasLayer = load("res://scripts/chargement_v131.gd").new()
	ch239.setup(self)
	add_child(ch239)
	var xr239b: bool = xr_active
	xr_active = true
	ch239._panneau()
	xr_active = xr239b
	var toile239: MeshInstance3D = null
	if ch239._panneau_vr != null:
		for c239c in ch239._panneau_vr.get_children():
			if c239c is MeshInstance3D and (c239c as MeshInstance3D).mesh is QuadMesh and ((c239c as MeshInstance3D).mesh as QuadMesh).material is StandardMaterial3D and (((c239c as MeshInstance3D).mesh as QuadMesh).material as StandardMaterial3D).albedo_texture != null:
				toile239 = c239c
	var cam239: Node3D = xr_camera
	var d239: float = toile239.global_position.distance_to(cam239.global_position) if toile239 != null and cam239 != null else -1.0
	_ok(toile239 != null and d239 > 2.0 and d239 < 3.2, "en casque, le chargement montre l'affiche, à %.1f m devant soi" % d239)
	_ok(ch239._salle_vr != null and (ch239._salle_vr.mesh as SphereMesh).flip_faces and ch239._salle_vr.layers == ch239.CALQUE_VIDE, "dans une salle sombre qui cache le ciel")
	_ok(ch239._vr_label != null and ch239._vr_label.global_position.y < toile239.global_position.y and ch239._vr_barre != null, "ce qui se construit et la barre, sous l'affiche")
	ch239._panneau_vr.queue_free()
	ch239._salle_vr.queue_free()
	ch239.queue_free()
	await _images(2)
	# ------------------------------------------------------------------ V205 : debout ou assis
	var po205: Node = load("res://scripts/vr_posture_v205.gd").new()
	po205.setup(self)
	po205.assis = false
	po205.appliquer()
	_ok(socle_v205 != null and xr_origin.get_parent() == socle_v205 and is_zero_approx(socle_v205.position.y), "le joueur VR est sur son socle, au sol quand on joue debout")
	xr_origin.position = Vector3(2, 5, 8)
	var tete205: float = xr_camera.global_position.y
	var main205: float = right_hand.global_position.y
	_ok(is_equal_approx(po205.mesurer(1.2), 0.45) and is_zero_approx(po205.mesurer(1.75)) and is_equal_approx(po205.mesurer(0.5), po205.REHAUSSE_MAX) and is_equal_approx(po205.mesurer(0.0), po205.REHAUSSE_DEFAUT), "la rehausse se mesure au casque : 45 cm pour des yeux à 1,20 m, rien pour quelqu'un debout")
	po205.assis = true
	po205.rehausse = po205.mesurer(1.2)
	po205.appliquer()
	_ok(is_equal_approx(xr_camera.global_position.y - tete205, 0.45) and is_equal_approx(right_hand.global_position.y - main205, 0.45), "assis : la tête et les mains montent de 45 cm")
	_ok(is_equal_approx(xr_origin.position.y, 5.0) and po205.libelle().begins_with("Posture VR : assis"), "… et le jeu règle toujours les pieds au même endroit")
	po205.assis = false
	po205.appliquer()
	_ok(is_equal_approx(xr_camera.global_position.y, tete205) and po205.libelle() == "Posture VR : debout", "debout : tout revient comme avant")
	po205.queue_free()
	# V240 : la chasse aux à-coups. Les chronos des tâches lourdes et la sonde qui les lit (elle ne change rien).
	var lourd240: GDScript = load("res://scripts/lourd_v240.gd")
	lourd240.call("vider")
	var t0_240: int = Time.get_ticks_usec() - 3000
	lourd240.call("note", "essai_v240", t0_240)
	lourd240.call("note", "trop_court_v240", Time.get_ticks_usec())
	var txt240: String = str(lourd240.call("de_l_image", Engine.get_process_frames()))
	_ok(txt240.begins_with("essai_v240 3.") and not txt240.contains("trop_court"), "un chrono de tâche lourde est noté, pas les tâches rapides (%s)" % txt240)
	lourd240.call("signaler", "moment_v240")
	var ev240: PackedStringArray = lourd240.call("prendre_evenements")
	_ok(ev240.size() == 1 and ev240[0] == "moment_v240" and (lourd240.call("prendre_evenements") as PackedStringArray).is_empty(), "un grand moment est rendu une fois à la sonde")
	# (la sonde vit dans tests/memoire/outils : la copie de test n'a que pcvr, on la cherche à côté ou dans le dépôt)
	var sonde240: Node = null
	var chemin240: String = ""
	for c240 in [ProjectSettings.globalize_path("res://").path_join("../tests/memoire/outils/sonde_vr_ecoute.gd"), "/root/ile-manga/tests/memoire/outils/sonde_vr_ecoute.gd"]:
		if chemin240 == "" and FileAccess.file_exists(str(c240)):
			chemin240 = str(c240)
	if chemin240 != "":
		var scr240 := GDScript.new()
		scr240.source_code = FileAccess.get_file_as_string(chemin240)
		var err240: int = scr240.reload()
		_ok(err240 == OK, "la sonde du casque se lit sans erreur (%s)" % chemin240)
		if err240 == OK:
			sonde240 = Node.new()
			sonde240.set_script(scr240)
	else:
		print("(sonde du casque introuvable ici : essai sauté)")
	if sonde240 != null:
		add_child(sonde240)
		await _images(3)
		lourd240.call("note", "essai_v240", Time.get_ticks_usec() - 2000)
		sonde240.call("_accoup", 40.0)
		_ok(int(sonde240.get("_accoups")) >= 1 and sonde240.get("_lourd") != null, "la sonde note une image en retard et lit les chronos")
		await _images(2)
		sonde240.queue_free()
	var monstres240: Node = get("monstres_v36")
	_ok(monstres240 == null or monstres240.has_method("_process_corps_v240"), "les monstres ont leur chrono")
	# ------------------------------------------------------------------ V242 : les armes ne s'accumulent plus dans la main
	for id242 in ["epee_bois", "epee", "epee_naine", "epee"]:
		_on_equip_v28(str(id242))
	var armes242: int = 0
	for c242 in right_hand.get_children():
		if c242.has_meta("arme_vr_v242"):
			armes242 += 1
	_ok(armes242 == 1, "quatre armes prises coup sur coup : une seule dans la main (%d)" % armes242)
	_on_equip_v28("")
	var armes242b: int = 0
	for c242b in right_hand.get_children():
		if c242b.has_meta("arme_vr_v242") or str(c242b.name).begins_with("Arme_VR"):
			armes242b += 1
	_ok(armes242b == 0, "mains nues : plus rien dans la main (%d)" % armes242b)
	if inventory_v28 != null:
		_on_equip_v28(str(inventory_v28.equipped))
	# ------------------------------------------------------------------ V242 : le menu du casque passe devant tout
	var menu242: Node = load("res://scripts/menu_v8.gd").new()
	add_child(menu242)
	menu242.setup(true, xr_camera, right_hand)
	var devant242: bool = true
	var nb242: int = 0
	for n242 in (menu242.get("vr_panel") as Node3D).get_children():
		if n242 is Label3D:
			nb242 += 1
			devant242 = devant242 and (n242 as Label3D).no_depth_test and (n242 as Label3D).render_priority > (n242 as Label3D).outline_render_priority
		elif n242 is MeshInstance3D:
			nb242 += 1
			var m242: StandardMaterial3D = (n242 as MeshInstance3D).material_override as StandardMaterial3D
			devant242 = devant242 and m242 != null and m242.no_depth_test and m242.render_priority >= 99
	_ok(devant242 and nb242 > 10, "le menu du casque se dessine par-dessus le décor (%d morceaux)" % nb242)
	var fond242: StandardMaterial3D = ((menu242.get("vr_panel") as Node3D).get_child(0) as MeshInstance3D).material_override
	var barre242: StandardMaterial3D = (menu242.get("vr_surbrillance") as MeshInstance3D).material_override
	_ok(fond242.render_priority < barre242.render_priority, "dans l'ordre : le fond, puis la ligne choisie, puis les textes")
	menu242.get("vr_rayon").queue_free()
	menu242.get("vr_point").queue_free()
	menu242.get("vr_panel").queue_free()
	menu242.queue_free()
	await _images(2)
