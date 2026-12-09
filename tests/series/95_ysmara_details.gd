## V226 : les détails d'Ysmara. Le sol porte les matières du jeu (grain, relief) ; de petites choses poussent
## autour du joueur (cailloux, touffes, éclats, champignons : un dessin par sorte, posées par le shader) ;
## dix sortes de décors de plus (fougères, troncs, fleurs, arches, squelettes, buissons, congères, bulles,
## coraux, cercles de pierres) sans déplacer les premières ; la vie dans l'air (spores, sable, flocons,
## lucioles) selon la région ; la coque du vaisseau a sa matière.
const NOM := "95_ysmara_details"


func _serie() -> void:
	var ys226: Node3D = planete_v222
	ys226.load_data({"lieu": "ysmara", "voyages": 1})
	await _att(1.0)
	_ok(str(ys226.lieu) == "ysmara" and ys226.brins != null and ys226.airs != null, "sur Ysmara : les petites choses du sol et la vie dans l'air existent")

	# --- le sol : ses matières
	var ms226: ShaderMaterial = ys226.sol._mats[0]
	var manque226: Array = []
	for t226 in ys226.sol.MATIERES:
		if not (ms226.get_shader_parameter(t226) is Texture2D):
			manque226.append(t226)
	_ok(manque226.is_empty() and ys226.sol.MATIERES.size() == 13, "le sol porte ses 13 matières (manque : %s)" % str(manque226))
	_ok(ms226.get_shader_parameter("details") == null or float(ms226.get_shader_parameter("details")) > 0.5, "les détails du sol sont allumés")

	# --- les petites choses : quatre sortes, un dessin chacune, elles suivent le joueur sans rien recalculer
	var br226: Node3D = ys226.brins
	_ok(br226.sortes.size() == 4 and br226.find_children("*", "MultiMeshInstance3D", true, false).size() == 4, "quatre sortes, quatre dessins : %s" % str(br226.sortes.keys()))
	_ok(br226.total() > 8000 and br226.total() < 20000, "%d exemplaires en tout" % br226.total())
	var mb226: ShaderMaterial = br226.sortes["Cailloux"][1]
	await _att(0.3)
	var jb226: Vector3 = mb226.get_shader_parameter("joueur")
	_ok(jb226.distance_to(_pos()) < 3.0, "le shader sait où est le joueur (à %.1f m)" % jb226.distance_to(_pos()))
	_ok(mb226.get_shader_parameter("hauteur") == ys226.sol.tex_hauteur and mb226.get_shader_parameter("regions") == ys226.sol.tex_regions, "elles lisent la même carte que le sol (posées sur le relief, par région)")
	var vb226: Variant = mb226.get_shader_parameter("villes")
	# (V252 : neuf ronds : les places des villes, et le quartier de la Glacière à Pogo)
	_ok(vb226 is PackedVector4Array and (vb226 as PackedVector4Array).size() == 9 and (vb226 as PackedVector4Array)[0].z > 50.0, "rien ne pousse sur les places des villes (%d ronds)" % ((vb226 as PackedVector4Array).size() if vb226 is PackedVector4Array else -1))
	var cast226: bool = false
	for mi226 in br226.find_children("*", "MultiMeshInstance3D", true, false):
		if (mi226 as MultiMeshInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			cast226 = true
	_ok(not cast226, "pas d'ombres pour elles")
	var loin226: Vector3 = ys226.CENTRE + Vector3(-700, 0, 100)
	loin226.y = ys226.hauteur(loin226.x, loin226.z) + 0.3
	place_player_v35(loin226, Vector3.FORWARD)
	await _att(1.5)
	jb226 = mb226.get_shader_parameter("joueur")
	_ok(jb226.distance_to(_pos()) < 3.0, "dans la jungle, 700 m plus loin : elles ont suivi")

	# --- la jungle : fougères, troncs, fleurs ; les spores
	ys226.decor.tout_construire(_pos())
	var noms226: Dictionary = {}
	for mmi226 in ys226.decor.find_children("*", "MultiMeshInstance3D", true, false):
		noms226[str(mmi226.name)] = int(noms226.get(str(mmi226.name), 0)) + (mmi226 as MultiMeshInstance3D).multimesh.instance_count
	_ok(int(noms226.get("fougere", 0)) > 100 and int(noms226.get("tronc", 0)) > 5 and int(noms226.get("fleur", 0)) > 50 and int(noms226.get("clochette", 0)) == int(noms226.get("fleur", 0)), "autour : %d fougères, %d troncs tombés, %d fleurs-clochettes" % [int(noms226.get("fougere", 0)), int(noms226.get("tronc", 0)), int(noms226.get("fleur", 0))])
	_ok(int(noms226.get("arbre", 0)) > 100 and int(noms226.get("champi", 0)) > 20, "les arbres et les champignons d'avant sont toujours là (%d, %d)" % [int(noms226.get("arbre", 0)), int(noms226.get("champi", 0))])
	await _att(0.8)
	_ok(float(ys226.airs.forces.get("Spores", 0.0)) > 0.5 and (ys226.airs.nuages["Spores"][0] as GPUParticles3D).emitting, "des spores dans l'air (%.2f)" % float(ys226.airs.forces.get("Spores", 0.0)))
	_ok(not (ys226.airs.nuages["Sable"][0] as GPUParticles3D).emitting and not (ys226.airs.nuages["Flocons"][0] as GPUParticles3D).emitting, "ni sable ni flocons ici")

	# --- le désert : arches, squelettes (rares), buissons ; le sable dans le vent
	var des226: Vector3 = ys226.CENTRE + Vector3(150, 0, 900)
	des226.y = ys226.hauteur(des226.x, des226.z) + 0.3
	place_player_v35(des226, Vector3.FORWARD)
	await _att(1.2)
	ys226.decor.tout_construire(_pos())
	noms226 = {}
	var tuiles226: int = 0
	for mmi226b in ys226.decor.find_children("*", "MultiMeshInstance3D", true, false):
		noms226[str(mmi226b.name)] = int(noms226.get(str(mmi226b.name), 0)) + (mmi226b as MultiMeshInstance3D).multimesh.instance_count
		if str(mmi226b.name) == "bloc":
			tuiles226 += 1
	_ok(int(noms226.get("buisson", 0)) > 100, "%d buissons secs" % int(noms226.get("buisson", 0)))
	_ok(int(noms226.get("arche", 0)) >= 2 and int(noms226.get("arche", 0)) < tuiles226 and int(noms226.get("squelette", 0)) >= 1 and int(noms226.get("squelette", 0)) < tuiles226, "des arches (%d) et de grands squelettes (%d), rares : %d tuiles de désert" % [int(noms226.get("arche", 0)), int(noms226.get("squelette", 0)), tuiles226])
	_ok(float(ys226.airs.forces.get("Sable", 0.0)) > 0.5 and (ys226.airs.nuages["Sable"][0] as GPUParticles3D).emitting and not (ys226.airs.nuages["Spores"][0] as GPUParticles3D).emitting, "le vent chasse le sable (%.2f), plus de spores" % float(ys226.airs.forces.get("Sable", 0.0)))

	# --- la banquise : congères, bulles gelées, flocons
	var gl226: Vector3 = ys226.CENTRE + Vector3(100, 0, -600)
	gl226.y = ys226.hauteur(gl226.x, gl226.z) + 0.3
	place_player_v35(gl226, Vector3.FORWARD)
	await _att(1.2)
	ys226.decor.tout_construire(_pos())
	noms226 = {}
	for mmi226c in ys226.decor.find_children("*", "MultiMeshInstance3D", true, false):
		noms226[str(mmi226c.name)] = int(noms226.get(str(mmi226c.name), 0)) + (mmi226c as MultiMeshInstance3D).multimesh.instance_count
	_ok(int(noms226.get("congere", 0)) > 30 and int(noms226.get("bulle", 0)) > 8 and int(noms226.get("coeur_bulle", 0)) == int(noms226.get("bulle", 0)), "%d congères, %d bulles gelées (une lueur dans chacune)" % [int(noms226.get("congere", 0)), int(noms226.get("bulle", 0))])
	_ok(float(ys226.airs.forces.get("Flocons", 0.0)) > 0.5 and (ys226.airs.nuages["Flocons"][0] as GPUParticles3D).emitting, "il neige doucement (%.2f)" % float(ys226.airs.forces.get("Flocons", 0.0)))

	# --- les récifs : coraux ; les lucioles, la nuit seulement
	var rc226: Vector3 = ys226.CENTRE + Vector3(700, 0, -100)
	rc226.y = ys226.hauteur(rc226.x, rc226.z) + 0.3
	place_player_v35(rc226, Vector3.FORWARD)
	await _att(1.2)
	ys226.decor.tout_construire(_pos())
	noms226 = {}
	for mmi226d in ys226.decor.find_children("*", "MultiMeshInstance3D", true, false):
		noms226[str(mmi226d.name)] = int(noms226.get(str(mmi226d.name), 0)) + (mmi226d as MultiMeshInstance3D).multimesh.instance_count
	_ok(int(noms226.get("corail", 0)) > 40, "%d coraux de cristal" % int(noms226.get("corail", 0)))
	ys226.airs.regler_nuit(0.0)
	ys226.airs._t = 0.0
	ys226.airs.suivre(_pos(), 0.1)
	var jour226: bool = (ys226.airs.nuages["Lucioles"][0] as GPUParticles3D).emitting
	ys226.airs.regler_nuit(1.0)
	ys226.airs._t = 0.0
	ys226.airs.suivre(_pos(), 0.1)
	_ok(not jour226 and (ys226.airs.nuages["Lucioles"][0] as GPUParticles3D).emitting, "les lucioles : la nuit seulement")

	# --- le vaisseau : sa coque a une matière
	var mc226: StandardMaterial3D = ys226.voyage.vaisseau._nacre()
	_ok(mc226 != null and mc226.albedo_texture != null and mc226.normal_texture != null and mc226.uv1_triplanar, "la coque du vaisseau a sa matière (plaques, relief)")

	# --- la fluidité : Ysmara se construit par étapes, les tuiles et les collisions aussi
	# (V257 : deux de plus, Haute-Gelée, l'île des Blobs, et ses Dignitaires)
	# (Extension Lunegarde : deux étapes de plus, la ville et ses habitants)
	_ok(ys226.ETAPES.size() == 19 and ys226.etapes_ms.size() == 19, "Ysmara s'est construite en %d étapes" % ys226.etapes_ms.size())
	var dc226: Node3D = ys226.decor
	var ou226: Vector3 = ys226.CENTRE + Vector3(-1100, 0, -300)
	dc226._centre_vu = Vector2i(99999, 99999)
	var u226: int = Time.get_ticks_usec()
	dc226.suivre(ou226, 0.05)
	var une226: float = float(Time.get_ticks_usec() - u226) / 1000.0
	_ok(dc226.en_attente() > 20 and not dc226._job.is_empty(), "loin de là, une image de décor (budget 0,05 ms) : une sorte d'une tuile, %d tuiles attendent (%.1f ms)" % [dc226.en_attente(), une226])
	var tours226: int = 0
	var cle226: Vector2i = dc226._job["k"]
	while not dc226._job.is_empty() and dc226._job["k"] == cle226 and tours226 < 60:
		dc226.suivre(ou226, 0.002)
		tours226 += 1
	_ok(tours226 >= 3 and tours226 < 60, "la tuile se finit en %d images de plus (une sorte par image, au pire)" % tours226)
	dc226.tout_construire(ou226)
	_ok(dc226.en_attente() == 0, "tout construire : plus rien n'attend")
	var so226: Node3D = ys226.sol
	var ici226: Vector3 = _pos()
	so226.suivre(ici226)
	for k226 in range(6):
		so226.suivre(ici226)
	var c0_226: Vector2 = so226._col_centre
	so226.suivre(ici226 + Vector3(30, 0, 0))
	_ok(so226._col_centre == c0_226 and not so226._col_data.is_empty(), "30 m plus loin : le carré des collisions se recalcule sans à-coup (l'ancien tient encore)")
	for k226b in range(5):
		so226.suivre(ici226 + Vector3(30, 0, 0))
	_ok(so226._col_centre.distance_to(Vector2(ici226.x + 30.0, ici226.z)) < 4.0 and so226._col_data.is_empty(), "cinq images plus tard : il est en place")
	so226.suivre(ici226 + Vector3(400, 0, 0))
	_ok(so226._col_centre.distance_to(Vector2(ici226.x + 400.0, ici226.z)) < 4.0, "une téléportation : d'un coup (on ne passe pas à travers le sol)")
	so226.suivre(ici226)

	# --- le saut : le monde change quand l'éclair couvre tout, et l'éclair tient jusqu'au bout
	ys226.load_data({"lieu": "terre", "voyages": 1})
	await _att(0.5)
	ys226._embarquer(true)
	var ec226: MeshInstance3D = ys226.voyage._eclair
	var alpha_min226: float = 9.0
	var affiche239: float = 0.0
	var images226: int = 0
	var t226v: int = Time.get_ticks_msec()
	while str(ys226.lieu) != "ysmara" and Time.get_ticks_msec() - t226v < 150000:
		await get_tree().process_frame
		if ys226.saut_en_cours():
			images226 += 1
			alpha_min226 = minf(alpha_min226, (ec226.material_override as StandardMaterial3D).albedo_color.a if ec226.visible else 0.0)
			if ys226.voyage.affiche != null and ys226.voyage.affiche.visible:
				affiche239 = maxf(affiche239, (ys226.voyage.affiche.material_override as StandardMaterial3D).albedo_color.a)
	_ok(str(ys226.lieu) == "ysmara", "le voyage arrive (%d s)" % ((Time.get_ticks_msec() - t226v) / 1000))
	_ok(images226 >= 3 and alpha_min226 > 0.98, "pendant le changement de monde (%d images), l'éclair couvre tout (au moins %.2f)" % [images226, alpha_min226])
	_ok(not ys226.voyage.tenir_eclair and not ec226.visible and ys226.saut_ms.size() >= 3, "puis il retombe (%d images mesurées)" % ys226.saut_ms.size())
	var tex239: Texture2D = ys226.voyage.texture_saut()
	_ok(tex239 != null and tex239.get_width() >= 1280 and affiche239 > 0.95, "dans l'éclair, une vraie vue d'Ysmara la nuit (%dx%d), bien visible (%.2f)" % [tex239.get_width() if tex239 != null else 0, tex239.get_height() if tex239 != null else 0, affiche239])
	_ok(not ys226.voyage.affiche.visible, "et elle s'efface avec lui")
	_ok(ys226.nyctals.en_attente() == 0 and ys226.givres.en_attente() == 0 and ys226.trognes.en_attente() == 0 and ys226.sol.visible, "à l'arrivée : tout le monde est né, Ysmara est là")

	# --- de retour chez nous : plus rien de tout ça
	ys226.load_data({"lieu": "terre", "voyages": 1})
	await _att(0.5)
	_ok(not br226.is_visible_in_tree() and not ys226.airs.is_visible_in_tree(), "chez nous : ni brins ni spores")
	ys226.load_data({})
