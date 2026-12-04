## La beauté de la mer et de la jungle (V162) : l'Atlantide (les colonnes ioniques sculptées, la
## mosaïque romaine, les portes de bronze des maisons, l'or patiné, la tour cannelée et ses
## arcs-boutants, les caustiques qui ondulent sur le sol) ; l'île de la jungle
## (le calcaire des pitons : les cannelures de la pluie, les coulures noires, les lichens).
const NOM := "beaute_mer"


func _serie() -> void:
	# --- l'Atlantide
	var A: Node = mer_v55.atl if mer_v55 != null else null
	_ok(A != null, "l'Atlantide est là")
	if A != null:
		var cols: Array = A.find_children("Colonne_sculptee_*", "MeshInstance3D", true, false)
		_ok(cols.size() >= 20, "les colonnes sculptées (%d)" % cols.size())
		var brisees: int = 0
		for c in cols:
			if (c as MeshInstance3D).mesh.get_surface_count() == 1:
				brisees += 1
		_ok(brisees >= 2, "des colonnes brisées le long de l'avenue (%d)" % brisees)
		var mo: StandardMaterial3D = A.mat("mosaique")
		_ok(mo.albedo_texture != null and mo.albedo_texture.resource_path.ends_with("beau162/mosaique.png"), "la mosaïque romaine de la place")
		_ok(A.mat("or").roughness_texture != null and A.mat("bronze_porte").roughness_texture != null, "l'or patiné, les portes de bronze")
		var ca: MeshInstance3D = A.get_node_or_null("Caustiques_v162")
		_ok(ca != null and (ca.material_override as ShaderMaterial).get_shader_parameter("caustic_tex") != null, "les caustiques qui ondulent sur le sol")
	# --- la jungle
	var J: Node = jungle_v29
	_ok(J != null, "l'île de la jungle est là")
	if J != null:
		var sol: ShaderMaterial = null
		for ch2 in J.get_children():
			if ch2 is MeshInstance3D and str(ch2.name).begins_with("Jungle_sol"):
				sol = (ch2 as MeshInstance3D).material_override
				break
		var rt: Texture2D = sol.get_shader_parameter("rock_tex") if sol != null else null
		_ok(sol != null and bool(sol.get_shader_parameter("karst")) and rt != null and rt.resource_path.ends_with("beau162/karst.png"), "le calcaire des pitons (les cannelures, les coulures, les lichens)")
	# --- V242 : la mer jusqu'à l'horizon (plus de rectangles vus de haut)
	var bandes242: Array = []
	for c242 in ocean.get_children():
		if str(c242.name).begins_with("Mer_au_loin_v242"):
			bandes242.append(c242)
	_ok(bandes242.size() == 4, "quatre bandes de mer autour du carré de l'océan (%d)" % bandes242.size())
	var carre242: PlaneMesh = ocean.mesh as PlaneMesh
	var demi242: float = carre242.size.x * 0.5
	var pas242: float = carre242.size.x / float(carre242.subdivide_width + 1)
	var loin242: float = 1e9
	var couture242: bool = true
	var meme242: bool = true
	for b242 in bandes242:
		var mi242: MeshInstance3D = b242
		var pm242: PlaneMesh = mi242.mesh as PlaneMesh
		var bb242: AABB = AABB(mi242.position - Vector3(pm242.size.x, 0, pm242.size.y) * 0.5, Vector3(pm242.size.x, 0, pm242.size.y))
		loin242 = minf(loin242, maxf(absf(bb242.position.x), absf(bb242.end.x)) if absf(mi242.position.x) > 1.0 else maxf(absf(bb242.position.z), absf(bb242.end.z)))
		# le bord intérieur touche le carré, ni fente ni recouvrement
		var interieur242: float = (minf(absf(bb242.position.x), absf(bb242.end.x)) if absf(mi242.position.x) > 1.0 else minf(absf(bb242.position.z), absf(bb242.end.z)))
		couture242 = couture242 and absf(interieur242 - demi242) < 0.01
		# les sommets de la couture au même pas que ceux du carré
		var pas_b242: float = pm242.size.x / float(pm242.subdivide_width + 1) if absf(mi242.position.x) < 1.0 else pm242.size.y / float(pm242.subdivide_depth + 1)
		couture242 = couture242 and absf(pas_b242 - pas242) < 0.001
		meme242 = meme242 and mi242.material_override == ocean.material_override and mi242.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ok(loin242 > 10000.0, "la mer s'étend à plus de 10 km du joueur dans toutes les directions (%.0f m)" % loin242)
	_ok(couture242, "les bandes touchent le carré bord à bord, leurs sommets au même pas (%.2f m)" % pas242)
	_ok(meme242, "la même eau que le carré (même matière), sans ombre")
