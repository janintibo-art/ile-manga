## Site (V221) : les photos et les films du site du jeu, pris sur le PC de l'auteur avec le vrai jeu (le
## serveur des tests n'a pas de carte graphique : ses images sont des approximations). Collé à la fin de
## main.gd, après _commun.gd, comme une série (tests/outils/films_pc.py fabrique ce main.gd, la liste et
## 9_site.bat). Sur le PC, 9_site.bat lance le jeu une première fois pour les photos, puis une fois par
## film : Godot écrit alors lui-même le film, image par image (--write-movie : chaque image compte pour un
## soixantième de seconde, quelle que soit la vitesse du PC ; le son du jeu est pris avec). Les photos et les
## films arrivent dans le dossier « films », à côté du dossier du jeu.
##
## La liste (site_liste.json, à côté du dossier du jeu) :
##   {"dossier": "site1", "finesse": 1.5, "photos": [ … ], "films": [ … ]}
## « finesse » : l'image est calculée d'autant plus grande que l'écran, puis réduite (des bords plus doux).
##
## Une vue se donne dans un repère :
##   rien : les coordonnées du monde ;
##   "lieu": "neo" : un lieu du voyage rapide (teleport_v58.PLACES) : [à droite, en haut, en avant], en mètres
##           depuis le point d'arrivée, tourné comme on arrive ; le joueur (caché) se tient au point d'arrivée ;
##   "neo": true : Néopolis : [x, hauteur au-dessus du sol, z] dans le repère de la ville ;
##   "ombrelac": "cour" : un lieu du château d'Ombrelac : en décalage de ce lieu ;
##   "repere": "heros" (film avec "heros": true) : [à droite, en haut, en avant] depuis les pieds du héros,
##           tourné comme lui (là où on l'a posé au début du plan).
##
## Une photo : {"nom", "oeil": [x, y, z], "cible": [x, y, z], "heure", "fov", "attente" (s)}.
## Un film : {"nom", "duree" (s), "heure", "fov", "attente", "allure": "douce" (par défaut) ou "reguliere",
##   "trajet": [[œil x, y, z, cible x, y, z], …] : au moins deux étapes ; la caméra passe par toutes, sans
##             à-coup ;
##   ou "orbite": {"centre": [x, y, z], "rayon": r ou [de, à], "haut": h ou [de, à], "angle": [de, à] (degrés ;
##             0 : la caméra est du côté des z négatifs du centre — dans un lieu : derrière le point
##             d'arrivée — ; 90 : du côté des x positifs — dans un lieu : à droite), "vise": [x, y, z] (sinon : le centre)} ;
##   "joueur": [x, y, z] et "face": [x, y, z] : où poser le joueur (sinon : au lieu, ou sous la caméra) ;
##   "heros": true : le héros reste visible, posé sur le sol en "joueur" (ou au lieu) ; "plat": true : on
##             cherche d'abord, autour de là, un coin plat et dégagé devant lui (pour la magie) ;
##   "betes": [["sanglier", en avant, de côté], …] : des bêtes devant le héros ;
##   "actions": [[instant, "feu" | "gel" | "foudre"], …] : les sorts qu'il lance ;
##   "photos": [instants] : des photos prises à ces instants du film (seules, quand on ne filme pas)}.
##
## Pendant qu'on attend (le monde se construit autour du joueur), l'écran est noir : dans le film, ces images
## ne pèsent rien, et le montage (tests/outils/monter_site.py) retrouve le plan entre deux noirs.
const NOM := "films_pc"
var _fp_cam: Camera3D
var _fp_dossier: String = ""
var _fp_voile: CanvasLayer
var _fp_plancher: StaticBody3D
var _fp_caches: Array = []
var _fp_filme: bool = false
var _fp_finesse: float = 1.5
var _fp_lieu: String = ""
var _fp_n: int = 0
var _fp_fin_ms: int = 0
var _fp_h_o := Vector3.ZERO              # le héros d'un plan : ses pieds, vers où il regarde
var _fp_h_av := Vector3.FORWARD


func _serie() -> void:
	var base: String = ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir()
	var plan: String = "photos"
	for a in OS.get_cmdline_user_args():
		if str(a).begins_with("plan="):
			plan = str(a).substr(5)
	# le garde-fou : si quelque chose se bloque (une erreur arrête l'outil sans fermer le jeu), le jeu se ferme
	# de lui-même — une heure pour les photos, quatre minutes de film (en temps du jeu) pour un plan
	get_tree().create_timer(3600.0 if plan == "photos" else 240.0).timeout.connect(_fp_garde)
	_fp_filme = Engine.get_write_movie_path() != ""
	_fp_voiler(true)
	var f := FileAccess.open(base.path_join("site_liste.json"), FileAccess.READ)
	if f == null:
		print("FILMS pas de liste dans ", base)
		return
	var liste: Variant = JSON.parse_string(f.get_as_text())
	if not (liste is Dictionary):
		print("FILMS liste illisible")
		return
	var L: Dictionary = liste
	_fp_dossier = base.path_join("films").path_join(str(L.get("dossier", "site")))
	DirAccess.make_dir_recursive_absolute(_fp_dossier)
	_fp_finesse = float(L.get("finesse", 1.5))
	var ecran: Vector2i = DisplayServer.screen_get_size()
	var fenetre: Vector2i = DisplayServer.window_get_size()
	var image: Vector2i = get_viewport().get_visible_rect().size
	print("FILMS_MACHINE carte « %s », écran %dx%d, fenêtre %dx%d, image %dx%d, film « %s », plan « %s », finesse %.2f" % [
		RenderingServer.get_video_adapter_name(), ecran.x, ecran.y, fenetre.x, fenetre.y, image.x, image.y,
		Engine.get_write_movie_path(), plan, _fp_finesse])
	temps_v56.frozen = true
	# (pas l'heure pile, où les habitants changent de lieu)
	temps_v56.set_hour(14.3)
	_fp_cam = Camera3D.new()
	_fp_cam.name = "Camera_films"
	add_child(_fp_cam)
	if pc_camera != null:
		_fp_cam.cull_mask = pc_camera.cull_mask
		_fp_cam.attributes = pc_camera.attributes
		_fp_cam.environment = pc_camera.environment
	_fp_cam.fov = 50.0
	_fp_cam.near = 0.05
	_fp_cam.far = 4000.0
	# la plus belle image : calculée plus grande que l'écran, les modèles les plus fins
	if DisplayServer.get_name() != "headless":
		get_viewport().scaling_3d_scale = _fp_finesse
		get_viewport().mesh_lod_threshold = 0.0
	await _att(2.0)
	var films: Array = L.get("films", [])
	if plan == "photos":
		# (jamais plus de quarante-cinq minutes de photos)
		_fp_fin_ms = Time.get_ticks_msec() + 45 * 60 * 1000
		for p in L.get("photos", []):
			if p is Dictionary:
				await _fp_photo(p)
		for fl in films:
			if fl is Dictionary and not (fl as Dictionary).get("photos", []).is_empty():
				await _fp_film(fl, false)
	else:
		var trouve: bool = false
		for fl in films:
			if fl is Dictionary and str((fl as Dictionary).get("nom", "")) == plan:
				trouve = true
				await _fp_film(fl, true)
		if not trouve:
			print("FILMS pas de film « %s » dans la liste" % plan)
	_fp_voiler(true)
	print("FILMS_FINIS %s : %d images rangées dans %s" % [plan, _fp_n, _fp_dossier])
	await _images(4)


func _fp_garde() -> void:
	print("FILMS_GARDE : trop long, le jeu se ferme")
	get_tree().quit()


# =================================================================== le voile, l'écran du jeu, le joueur

## Un voile noir devant tout (pendant qu'on attend, quand Godot écrit un film).
func _fp_voiler(oui: bool) -> void:
	# (appelé dès le lancement de la partie, avant _serie : on ne se fie pas à _fp_filme)
	if Engine.get_write_movie_path() == "":
		return
	if _fp_voile == null:
		_fp_voile = CanvasLayer.new()
		_fp_voile.name = "Voile_films"
		# (devant tout : la couche la plus haute)
		_fp_voile.layer = 128
		var r := ColorRect.new()
		r.color = Color(0, 0, 0, 1)
		r.set_anchors_preset(Control.PRESET_FULL_RECT)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_fp_voile.add_child(r)
		add_child(_fp_voile)
	_fp_voile.visible = oui


## L'écran du jeu (messages, boussole, barres) caché le temps d'une vue.
func _fp_ecran(cacher: bool) -> void:
	if cacher:
		for cl in get_tree().root.find_children("*", "CanvasLayer", true, false):
			if (cl as CanvasLayer).visible and cl != _fp_voile:
				(cl as CanvasLayer).visible = false
				_fp_caches.append(cl)
	else:
		for cl in _fp_caches:
			if is_instance_valid(cl):
				(cl as CanvasLayer).visible = true
		_fp_caches.clear()


## Le joueur (caché) tout près de la caméra : le monde se construit autour de lui. Il se tient sur un
## plancher invisible, deux mètres sous la caméra (jamais dans l'eau : on entendrait la nage).
func _fp_joueur_sous(camera: Vector3, face: Vector3) -> void:
	var y: float = maxf(camera.y - 2.0, 1.0)
	if _fp_plancher == null:
		_fp_plancher = StaticBody3D.new()
		_fp_plancher.name = "Plancher_films"
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(8.0, 0.2, 8.0)
		cs.shape = bx
		_fp_plancher.add_child(cs)
		add_child(_fp_plancher)
	_fp_plancher.global_position = Vector3(camera.x, y - 0.1, camera.z)
	place_player_v35(Vector3(camera.x, y + 0.15, camera.z), face)
	_fp_lieu = ""
	if pc_hero != null:
		pc_hero.visible = false


## Le joueur au point d'arrivée d'un lieu du voyage rapide (une seule fois tant qu'on reste dans ce lieu).
## Rend vrai s'il vient d'y arriver (il faut alors attendre que le lieu se construise).
func _fp_joueur_au_lieu(id: String) -> bool:
	if id == _fp_lieu:
		return false
	var sp: Array = teleport_v58.spot(id)
	if sp.is_empty():
		print("FILMS le lieu « %s » n'existe pas" % id)
		return false
	if _fp_plancher != null:
		_fp_plancher.global_position = Vector3(0.0, -2000.0, 0.0)
	testeur_v78._land(sp[0], sp[1])
	_fp_lieu = id
	if pc_hero != null:
		pc_hero.visible = false
	return true


# =================================================================== les repères

## Un point d'une vue, dans le monde.
func _fp_point(d: Dictionary, a: Variant) -> Vector3:
	var t: Array = a
	var v := Vector3(float(t[0]), float(t[1]), float(t[2]))
	if str(d.get("repere", "")) == "heros":
		return _fp_h_o + _fp_h_av.cross(Vector3.UP) * v.x + Vector3.UP * v.y + _fp_h_av * v.z
	if d.has("lieu"):
		var sp: Array = teleport_v58.spot(str(d["lieu"]))
		if sp.is_empty():
			return v
		var o: Vector3 = sp[0]
		var av: Vector3 = (sp[1] as Vector3) * Vector3(1, 0, 1)
		av = av.normalized() if av.length() > 0.01 else Vector3.FORWARD
		var dr: Vector3 = av.cross(Vector3.UP)
		return o + dr * v.x + Vector3.UP * v.y + av * v.z
	if bool(d.get("neo", false)) and neo_v94 != null:
		var s: Vector3 = neo_v94._ground(v.x, v.z)
		return Vector3(s.x, s.y + v.y, s.z)
	if d.has("ombrelac") and ombrelac_ext != null and ombrelac_ext.chateau != null:
		return v + ombrelac_ext.chateau.position + (ombrelac_ext.chateau.lieux.get(str(d["ombrelac"]), Vector3.ZERO) as Vector3)
	return v


## Les deux directions à plat du repère d'une vue, dans le monde : celle des x, celle des z.
func _fp_axes(d: Dictionary) -> Array:
	var o: Vector3 = _fp_point(d, [0.0, 0.0, 0.0])
	var x: Vector3 = (_fp_point(d, [1.0, 0.0, 0.0]) - o) * Vector3(1, 0, 1)
	var z: Vector3 = (_fp_point(d, [0.0, 0.0, 1.0]) - o) * Vector3(1, 0, 1)
	return [x.normalized() if x.length() > 0.001 else Vector3.RIGHT, z.normalized() if z.length() > 0.001 else Vector3.BACK]


func _fp_paire(v: Variant, defaut: float) -> Vector2:
	if v is Array and (v as Array).size() >= 2:
		return Vector2(float(v[0]), float(v[1]))
	if v is float or v is int:
		return Vector2(float(v), float(v))
	return Vector2(defaut, defaut)


## Un point sur une courbe lisse qui passe par tous les points (s de 0 à nombre de points - 1).
func _fp_courbe(pts: Array, s: float) -> Vector3:
	var n: int = pts.size()
	if n == 1:
		return pts[0]
	if n == 2:
		return (pts[0] as Vector3).lerp(pts[1], clampf(s, 0.0, 1.0))
	var i: int = clampi(int(floor(s)), 0, n - 2)
	var t: float = clampf(s - float(i), 0.0, 1.0)
	var p0: Vector3 = pts[maxi(i - 1, 0)]
	var p1: Vector3 = pts[i]
	var p2: Vector3 = pts[i + 1]
	var p3: Vector3 = pts[mini(i + 2, n - 1)]
	return 0.5 * ((2.0 * p1) + (p2 - p0) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t * t + (3.0 * p1 - p0 - 3.0 * p2 + p3) * t * t * t)


## Où est la caméra, et ce qu'elle regarde, à la fraction u du film (de 0 à 1) : [œil, cible].
func _fp_vue(fl: Dictionary, u: float) -> Array:
	u = clampf(u, 0.0, 1.0)
	var e: float = u
	if str(fl.get("allure", "douce")) != "reguliere":
		# (un départ et une arrivée en douceur, sans jamais s'arrêter tout à fait)
		e = 0.5 * u + 0.5 * (u * u * (3.0 - 2.0 * u))
	if fl.has("orbite"):
		var ob: Dictionary = fl["orbite"]
		var c: Vector3 = _fp_point(fl, ob.get("centre", [0.0, 0.0, 0.0]))
		var axes: Array = _fp_axes(fl)
		var ang: Vector2 = _fp_paire(ob.get("angle", [0.0, 40.0]), 0.0)
		var ray: Vector2 = _fp_paire(ob.get("rayon", 30.0), 30.0)
		var haut: Vector2 = _fp_paire(ob.get("haut", 10.0), 10.0)
		var a: float = deg_to_rad(lerpf(ang.x, ang.y, e))
		var r: float = lerpf(ray.x, ray.y, e)
		var oeil: Vector3 = c + (axes[0] as Vector3) * (sin(a) * r) - (axes[1] as Vector3) * (cos(a) * r) + Vector3.UP * lerpf(haut.x, haut.y, e)
		var vise: Vector3 = _fp_point(fl, ob["vise"]) if ob.has("vise") else c
		return [oeil, vise]
	var tr: Array = fl.get("trajet", [])
	if tr.is_empty():
		return [_fp_point(fl, fl.get("oeil", [0.0, 2.0, 0.0])), _fp_point(fl, fl.get("cible", [0.0, 2.0, 10.0]))]
	var yeux: Array = []
	var cibles: Array = []
	for k in tr:
		yeux.append(_fp_point(fl, [k[0], k[1], k[2]]))
		cibles.append(_fp_point(fl, [k[3], k[4], k[5]]))
	var s: float = e * float(yeux.size() - 1) if yeux.size() > 2 else e
	return [_fp_courbe(yeux, s), _fp_courbe(cibles, s)]


func _fp_viser(oeil: Vector3, cible: Vector3) -> void:
	_fp_cam.global_position = oeil
	var d: Vector3 = cible - oeil
	if d.length() > 0.01:
		_fp_cam.look_at(cible, Vector3.UP if absf(d.normalized().y) < 0.98 else Vector3.FORWARD)
	_fp_cam.current = true


# =================================================================== les images

## L'image qui vient d'être dessinée, rangée en jpg. Rend vrai si elle est rangée.
func _fp_cliche(nom: String) -> bool:
	if DisplayServer.get_name() == "headless":
		print("CLICHE %s : pas d'image (sans écran) œil %s" % [nom, str(_fp_cam.global_position.snapped(Vector3.ONE * 0.1))])
		return false
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	if img == null or img.is_empty():
		print("CLICHE %s : pas d'image" % nom)
		return false
	var err: int = img.save_jpg(_fp_dossier.path_join(nom + ".jpg"), 0.93)
	print("CLICHE %s %s (%dx%d)" % [nom, "ok" if err == OK else "erreur %d" % err, img.get_width(), img.get_height()])
	if err == OK:
		_fp_n += 1
	return err == OK


func _fp_reglages(d: Dictionary) -> void:
	if d.has("heure"):
		temps_v56.set_hour(float(d["heure"]))
	if d.has("public"):
		load("res://scripts/public_v111.gd").choisir(str(d["public"]), false)
	_fp_cam.fov = float(d.get("fov", 50.0))


## Une photo.
func _fp_photo(p: Dictionary) -> void:
	if _fp_fin_ms > 0 and Time.get_ticks_msec() > _fp_fin_ms:
		return
	var nom: String = str(p.get("nom", "photo"))
	if not (p.has("oeil") and p.has("cible")):
		return
	if p.has("lieu") and teleport_v58.spot(str(p["lieu"])).is_empty():
		print("PHOTO %s : le lieu « %s » n'existe pas" % [nom, str(p["lieu"])])
		return
	_fp_reglages(p)
	var oeil: Vector3 = _fp_point(p, p["oeil"])
	var cible: Vector3 = _fp_point(p, p["cible"])
	var arrive: bool = true
	if p.has("lieu"):
		arrive = _fp_joueur_au_lieu(str(p["lieu"]))
	else:
		_fp_joueur_sous(oeil, cible - oeil)
	_fp_viser(oeil, cible)
	await _att(float(p.get("attente", 5.0)) if arrive else float(p.get("attente_vue", 0.8)))
	_close_dialogue_v31()
	if pc_hero != null:
		pc_hero.visible = false
	_fp_ecran(true)
	await _images(5)
	await _fp_cliche(nom)
	_fp_ecran(false)


## Un film (filmer : Godot écrit le film, le voile se lève le temps du plan ; sinon : seulement ses photos).
func _fp_film(fl: Dictionary, filmer: bool) -> void:
	var nom: String = str(fl.get("nom", "film"))
	if fl.has("lieu") and teleport_v58.spot(str(fl["lieu"])).is_empty():
		print("FILM %s : le lieu « %s » n'existe pas" % [nom, str(fl["lieu"])])
		return
	print("FILM_PREPARE ", nom)
	_fp_reglages(fl)
	var duree: float = maxf(float(fl.get("duree", 10.0)), 0.5)
	var heros: bool = bool(fl.get("heros", false))
	if heros:
		# le héros sur le vrai sol : au point donné, ou au lieu ; puis, si on le demande, un coin plat et dégagé
		if _fp_plancher != null:
			_fp_plancher.global_position = Vector3(0.0, -2000.0, 0.0)
		_fp_lieu = ""
		var sans_repere: Dictionary = fl.duplicate()
		sans_repere.erase("repere")
		if fl.has("joueur"):
			var pj: Vector3 = _fp_point(sans_repere, fl["joueur"])
			var face: Vector3 = (_fp_point(sans_repere, fl["face"]) - pj) if fl.has("face") else Vector3.FORWARD
			testeur_v78._land(Vector3(pj.x, _height_at(pj.x, pj.z) + 0.1, pj.z), face)
		elif fl.has("lieu"):
			_fp_joueur_au_lieu(str(fl["lieu"]))
			_fp_lieu = ""
		await _att(float(fl.get("attente", 6.0)))
		_close_dialogue_v31()
		if bool(fl.get("plat", false)):
			var plat: bool = _fp_plat()
			print("FILM_PLAT %s %s en %s" % [nom, "trouvé" if plat else "pas vraiment plat", str(_pos().snapped(Vector3.ONE * 0.1))])
			await _att(1.0)
		await _fp_scene(fl)
		_fp_h_o = _pos()
		_fp_h_av = hero_v28.facing * Vector3(1, 0, 1)
		_fp_h_av = _fp_h_av.normalized() if _fp_h_av.length() > 0.01 else Vector3.FORWARD
	var v0: Array = _fp_vue(fl, 0.0)
	var vm: Array = _fp_vue(fl, 0.5)
	if heros:
		pass
	elif fl.has("joueur"):
		var pj2: Vector3 = _fp_point(fl, fl["joueur"])
		_fp_joueur_sous(pj2 + Vector3.UP * 2.0, (vm[1] as Vector3) - (vm[0] as Vector3))
	elif fl.has("lieu"):
		_fp_lieu = ""
		_fp_joueur_au_lieu(str(fl["lieu"]))
	else:
		_fp_joueur_sous(vm[0], (vm[1] as Vector3) - (vm[0] as Vector3))
	_fp_viser(v0[0], v0[1])
	if not heros:
		await _att(float(fl.get("attente", 6.0)))
		_close_dialogue_v31()
	if pc_hero != null:
		pc_hero.visible = heros
	_fp_ecran(true)
	await _images(4)
	var photos: Array = fl.get("photos", [])
	if not filmer:
		for i in range(photos.size()):
			var vp: Array = _fp_vue(fl, float(photos[i]) / duree)
			_fp_viser(vp[0], vp[1])
			await _images(6)
			await _fp_cliche("%s_%d" % [nom, i + 1])
		_fp_ecran(false)
		return
	# le plan : le voile se lève
	_fp_viser(v0[0], v0[1])
	await _images(2)
	_fp_voiler(false)
	print("FILM_DEBUT %s image %d" % [nom, Engine.get_frames_drawn()])
	var actions: Array = fl.get("actions", [])
	var faites: Dictionary = {}
	var prises: Dictionary = {}
	var t: float = 0.0
	var garde: int = int(duree * 240.0) + 600
	while t < duree and garde > 0:
		garde -= 1
		var vue: Array = _fp_vue(fl, t / duree)
		_fp_viser(vue[0], vue[1])
		for i in range(actions.size()):
			if not faites.has(i) and t >= float(actions[i][0]):
				faites[i] = true
				_fp_sort(str(actions[i][1]))
		for i in range(photos.size()):
			if not prises.has(i) and t >= float(photos[i]):
				prises[i] = true
				await _fp_cliche("%s_%d" % [nom, i + 1])
		await get_tree().process_frame
		t += get_process_delta_time()
	print("FILM_FIN %s image %d (%.2f s)" % [nom, Engine.get_frames_drawn(), t])
	_fp_voiler(true)
	await _images(10)
	_fp_ecran(false)


# =================================================================== la magie (le héros visible)

## Le héros a tous ses sorts, les mains nues ; des bêtes devant lui.
func _fp_scene(fl: Dictionary) -> void:
	testeur_v78._pick("h_tout")
	await _att(0.3)
	_close_dialogue_v31()
	await _att(0.2)
	inventory_v28.equip_item(str(fl.get("arme", "")))
	if faune_v132 != null:
		faune_v132.enabled = false
		for b in faune_v132.betes.duplicate():
			if is_instance_valid(b):
				b.queue_free()
		faune_v132.betes.clear()
		await _images(2)
		var f: Vector3 = hero_v28.facing
		for e in fl.get("betes", []):
			var q: Vector3 = _pos() + f * float(e[1]) + f.cross(Vector3.UP) * float(e[2])
			q.y = _height_at(q.x, q.z) + 0.1
			var bete: Node3D = faune_v132.spawn(str(e[0]), q)
			if bete != null and bool(fl.get("betes_sages", false)):
				bete.set_physics_process(false)
	await _att(0.4)


## Un coin bien plat et dégagé autour du héros (treize mètres libres devant lui, vers le nord) : on l'y pose.
## (Comme la série 63_magie.) Rend vrai si le coin est vraiment plat.
func _fp_plat() -> bool:
	var o: Vector3 = _pos()
	var best: Vector3 = o
	var bd: float = INF
	var libre: Vector3 = Vector3.INF
	var ld: float = 0.5
	for r in range(0, 90, 3):
		for k in range(16):
			var a: float = TAU * k / 16.0 + r * 0.37
			var c := Vector3(o.x + cos(a) * r, 0, o.z + sin(a) * r)
			var h0: float = _height_at(c.x, c.z)
			if h0 < 1.0:
				continue
			var d: float = 0.0
			for dz in [0.0, -3.0, -6.0, -9.0, -12.0]:
				for dx in [-3.0, 0.0, 3.0]:
					d = maxf(d, absf(_height_at(c.x + dx, c.z + dz) - h0))
			if d < bd:
				bd = d
				best = Vector3(c.x, h0, c.z)
			if d < ld and _fp_degage(Vector3(c.x, h0, c.z)):
				ld = d
				libre = Vector3(c.x, h0, c.z)
		if libre != Vector3.INF and ld < 0.3:
			break
	if libre != Vector3.INF:
		best = libre
		bd = ld
	_poser(best + Vector3.UP * 0.2, Vector3.FORWARD)
	return bd < 0.5


func _fp_degage(c: Vector3) -> bool:
	var space := get_world_3d().direct_space_state
	var sauf: Array = []
	if pc_body != null:
		sauf.append(pc_body.get_rid())
	for h in [0.7, 1.3]:
		for vers in [Vector3(0, 0, -13.0), Vector3(-2.2, 0, -12.0), Vector3(2.2, 0, -12.0)]:
			var b: Vector3 = c + vers
			b.y = _height_at(b.x, b.z) + h
			var q := PhysicsRayQueryParameters3D.create(c + Vector3.UP * h, b, 1)
			q.exclude = sauf
			if not space.intersect_ray(q).is_empty():
				return false
	return true


func _fp_sort(id: String) -> void:
	sorts_v67.mana = float(sorts_v67.mana_max())
	sorts_v67._cd.clear()
	pouvoirs_v63._cd.clear()
	var ok: bool = bool(sorts_v67.cast(id))
	print("FILM_SORT %s %s" % [id, "ok" if ok else "refusé"])
