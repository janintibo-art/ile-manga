## V281 : le casque simulé (casque_simule_v281.gd ; lancé avec « --casque-simule », ou par la tournée des photos
## de contrôle, "casque": true). Ici, sans carte graphique : il se monte (deux yeux à la taille du casque, leurs
## caméras écartées de 6,4 cm qui suivent celle du jeu, le rendu fovéal, les réglages de la fenêtre recopiés,
## la fenêtre qui ne dessine plus le monde elle-même), il additionne le temps des deux yeux, il se démonte ;
## la taille notée par le vrai casque est relue ; le jeu sans l'argument ne le monte pas ; la fluidité VR le
## reconnaît comme un casque.
const NOM := "97_casque_simule"


func _serie() -> void:
	var S281 = load("res://scripts/casque_simule_v281.gd")
	_ok(not S281.demande() and simulateur_v281 == null and not casque_simule_v281, "sans « --casque-simule », pas de casque simulé")
	# la taille d'image notée par le vrai casque
	var cfg281 := ConfigFile.new()
	var avait281: bool = cfg281.load("user://casque_reel.cfg") == OK
	var cfg2_281 := ConfigFile.new()
	cfg2_281.set_value("casque", "largeur", 1832)
	cfg2_281.set_value("casque", "hauteur", 1920)
	cfg2_281.save("user://casque_reel.cfg")
	var sim281: Node = S281.new()
	sim281.setup(self)
	await _images(3)
	var yeux281: Array = sim281.get("yeux")
	_ok(yeux281.size() == 2, "deux yeux")
	if yeux281.size() == 2:
		var g281: SubViewport = yeux281[0]
		var d281: SubViewport = yeux281[1]
		_ok(g281.size == Vector2i(1832, 1920) and d281.size == g281.size, "chaque œil à la taille notée par le casque (%s)" % str(g281.size))
		_ok(g281.vrs_mode == Viewport.VRS_TEXTURE and g281.vrs_texture != null, "le bord de l'image calculé moins finement (rendu fovéal)")
		_ok(g281.msaa_3d == get_viewport().msaa_3d and is_equal_approx(g281.mesh_lod_threshold, get_viewport().mesh_lod_threshold), "les réglages de la fenêtre recopiés (lissage, seuil de détail)")
		var cams281: Array = sim281.get("cameras")
		var cam281: Camera3D = get_viewport().get_camera_3d()
		var ecart281: float = ((cams281[0] as Camera3D).global_position - (cams281[1] as Camera3D).global_position).length()
		var milieu281: Vector3 = ((cams281[0] as Camera3D).global_position + (cams281[1] as Camera3D).global_position) * 0.5
		_ok(absf(ecart281 - 0.064) < 0.002 and cam281 != null and milieu281.distance_to(cam281.global_position) < 0.01, "les deux caméras suivent celle du jeu, écartées de 6,4 cm (%.3f m)" % ecart281)
		_ok(is_equal_approx((cams281[0] as Camera3D).fov, 96.0), "le champ de vision du Quest 3 (96°)")
	_ok(get_viewport().disable_3d, "la fenêtre ne dessine plus le monde elle-même (seulement les deux yeux)")
	_ok(typeof(sim281.call("gpu_ms")) == TYPE_FLOAT and typeof(sim281.call("cpu_ms")) == TYPE_FLOAT, "le temps de la carte pour les deux yeux se lit")
	sim281.call("arreter")
	await _images(2)
	_ok(not get_viewport().disable_3d, "démonté : la fenêtre redessine le monde")
	# la fluidité VR reconnaît le casque simulé
	var flu281: Node = load("res://scripts/vr_fluidite_v199.gd").new()
	flu281.set("main", self)
	casque_simule_v281 = true
	_ok(bool(flu281.call("_vr")), "la fluidité VR traite le casque simulé comme le casque")
	casque_simule_v281 = false
	flu281.free()
	if avait281:
		cfg281.save("user://casque_reel.cfg")
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://casque_reel.cfg"))
