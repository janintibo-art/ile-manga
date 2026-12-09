extends RefCounted
## Extension « Lunegarde » (v3) : les intérieurs des maisons des hommes-loups.
##
## maisons_v81 bâtit la pièce comme pour toute maison (le style de la ville : montjoie, perchee, nain,
## braise, cliquetis…) ; pour une porte de Lunegarde (cur["lunegarde"]), deux appels en plus :
## - palette(R, cur) juste après R.setup : les murs, le sol, le soubassement et le plafond du quartier
##   (papier peint aux croissants, aux pattes, pierre bleutée, tôle rivetée…), trois variantes par
##   quartier ; les tableaux et les tapis de Lunegarde (la Lune sur la ville, la Meute, l'Ancêtre…).
## - habiller(M) après l'habillage ordinaire (maisons_deco_v86) : ce qui dit qu'ici vit un loup.
##   Au plafond, un filet de néon (un interrupteur près de la porte, on s'en souvient) ; au sol, contre les
##   murs, deux à quatre objets parmi : le panier-lit (et sa balle), la gamelle et son os, le terminal
##   (les nouvelles de Lunegarde : les records des Courses, les Livraisons, qui habite là, l'heure de la
##   lune), le griffoir, la lampe-lune, la radio Croc FM, le râtelier à skates ; aux murs : un croissant
##   ou une patte en néon, des griffures, l'écran, la bannière de la Meute, l'étagère à trophées.
##   Dans une boutique : le filet de néon seulement.
## Toujours les mêmes objets pour une maison donnée (graine : l'id de la porte).

const PALETTES := {
	"colombage": [
		{"mur": ["ext_lunegarde/lg_pp_lunes.png", Color(1, 1, 1), 1.6], "bas": ["maisons/lambris_sombre.png", Color(0.7, 0.72, 0.85), 1.4],
			"sol": ["montjoie/bois_planches.png", Color(0.62, 0.55, 0.52), 2.0]},
		{"mur": ["ext_lunegarde/lg_pp_pattes.png", Color(1, 1, 1), 1.6], "bas": ["maisons/lambris_miel.png", Color(0.75, 0.65, 0.6), 1.4],
			"sol": ["maisons/parquet_chevron.png", Color(0.7, 0.62, 0.58), 2.4]},
		{"mur": ["montjoie/enduit.png", Color(0.62, 0.66, 0.82), 2.5], "bas": ["montjoie/moellons.png", Color(0.6, 0.62, 0.72), 1.6],
			"sol": ["montjoie/bois_planches.png", Color(0.55, 0.5, 0.5), 2.0]}],
	"haute": [
		{"mur": ["ext_lunegarde/lg_pp_pattes.png", Color(0.9, 0.9, 0.95), 1.6], "bas": ["maisons/lambris_sombre.png", Color(1, 1, 1), 1.4],
			"sol": ["maisons/parquet_chevron.png", Color(0.62, 0.56, 0.6), 2.4]},
		{"mur": ["maisons/pp_damas_bleu.png", Color(0.62, 0.62, 0.8), 1.8], "bas": ["maisons/lambris_sombre.png", Color(0.8, 0.8, 0.9), 1.4],
			"sol": ["maisons/damier_noir_blanc.png", Color(0.7, 0.7, 0.78), 2.4]},
		{"mur": ["ext_lunegarde/lg_pp_lunes.png", Color(0.95, 0.9, 1.0), 1.6], "bas": ["maisons/lambris_miel.png", Color(0.62, 0.55, 0.62), 1.4],
			"sol": ["montjoie/bois_planches.png", Color(0.58, 0.5, 0.5), 2.0]}],
	"tour": [
		{"mur": ["montjoie/pierre_donjon.png", Color(0.66, 0.7, 0.86), 2.5], "bas": ["montjoie/moellons.png", Color(0.55, 0.58, 0.7), 1.6],
			"sol": ["montjoie/dalles_donjon.png", Color(0.62, 0.64, 0.74), 2.0], "plafond": ["montjoie/bois_planches.png", Color(0.4, 0.36, 0.42), 2.0]},
		{"mur": ["ext_lunegarde/lg_pp_lunes.png", Color(1, 1, 1), 1.6], "bas": ["montjoie/pierre_donjon.png", Color(0.55, 0.58, 0.7), 2.0],
			"sol": ["montjoie/dalles_donjon.png", Color(0.6, 0.6, 0.66), 2.0]},
		{"mur": ["boucan/brique_peinte.png", Color(0.58, 0.6, 0.78), 2.2], "bas": ["boucan/metal_rivete.png", Color(0.6, 0.62, 0.7), 2.0],
			"sol": ["boucan/carrelage_usine.png", Color(0.55, 0.56, 0.62), 2.0]}],
	"pierre": [
		{"mur": ["montjoie/pierre_rempart.png", Color(0.7, 0.7, 0.8), 2.5], "bas": ["montjoie/moellons.png", Color(0.6, 0.58, 0.64), 1.6],
			"sol": ["montjoie/dalles_donjon.png", Color(0.66, 0.62, 0.66), 2.0]},
		{"mur": ["boucan/brique.png", Color(0.75, 0.62, 0.66), 2.2], "bas": ["boucan/beton_brut.png", Color(0.6, 0.6, 0.66), 2.4],
			"sol": ["montjoie/dalles_donjon.png", Color(0.55, 0.55, 0.6), 2.0]},
		{"mur": ["ext_lunegarde/lg_pp_pattes.png", Color(0.85, 0.85, 0.95), 1.6], "bas": ["montjoie/pierre_donjon.png", Color(0.58, 0.56, 0.62), 2.0],
			"sol": ["maisons/tomettes.png", Color(0.6, 0.5, 0.55), 2.2]}],
	"conteneur": [
		{"mur": ["boucan/metal_rivete.png", Color(0.62, 0.66, 0.8), 2.0], "bas": ["boucan/tole_peinte.png", Color(0.5, 0.52, 0.62), 2.0],
			"sol": ["boucan/beton.png", Color(0.55, 0.55, 0.6), 3.0], "plafond": ["boucan/tole_rouille.png", Color(0.5, 0.48, 0.52), 2.0]},
		{"mur": ["boucan/bardage.png", Color(0.55, 0.6, 0.78), 2.0], "bas": ["boucan/metal_rivete.png", Color(0.5, 0.5, 0.58), 2.0],
			"sol": ["boucan/carrelage_usine.png", Color(0.55, 0.56, 0.62), 2.0]},
		{"mur": ["boucan/beton_brut.png", Color(0.62, 0.62, 0.72), 2.5], "bas": ["boucan/tole_rouille.png", Color(0.6, 0.55, 0.58), 2.0],
			"sol": ["boucan/beton_usine.png", Color(0.5, 0.5, 0.56), 3.0]}],
}
const TABLEAUX := ["ext_lunegarde/lg_tableau_lune.png", "ext_lunegarde/lg_tableau_meute.png", "ext_lunegarde/lg_tableau_ancetre.png",
	"ext_lunegarde/lg_tableau_plan.png", "ext_lunegarde/lg_tableau_courses.png", "ext_lunegarde/lg_tableau_nature.png"]
const TAPIS := ["ext_lunegarde/lg_tapis_lune.png", "ext_lunegarde/lg_tapis_pattes.png", "ext_lunegarde/lg_tapis_neon.png"]
## Les couleurs des néons (une par maison)
const NEONS := [Color(0.2, 0.9, 1.0), Color(1.0, 0.25, 0.8), Color(0.65, 0.4, 1.0), Color(0.45, 1.0, 0.4), Color(1.0, 0.55, 0.15)]

## Au sol, contre un mur : [nom, largeur, profondeur]
const SOL := [["panier_loup", 1.0, 0.85], ["gamelle", 0.6, 0.45], ["terminal", 1.0, 0.6], ["griffoir", 0.55, 0.55],
	["lampe_lune", 0.5, 0.5], ["radio", 0.6, 0.45], ["skates", 0.9, 0.4]]
## Sur un mur : [nom, demi-largeur]
const MUR := [["neon_lune", 0.35], ["neon_patte", 0.3], ["griffures", 0.3], ["ecran", 0.4], ["banniere", 0.3], ["trophees", 0.5]]

const RADIO := [
	"Radio Croc FM : « …et la météo de Lunegarde : pleine lune ce soir, poils qui frisent, prévoyez un peigne. »",
	"Radio Croc FM : « Petite annonce : skate cherche loup soigneux. Roulements neufs, aucune morsure. »",
	"Radio Croc FM : « La chanson de la semaine : Hurle-moi doucement, par les Crocs d'Argent. Aoouuu ! »",
	"Radio Croc FM : « Rappel de la mairie : on ne creuse pas dans les jardins suspendus. Même pour un os. »",
	"Radio Croc FM : « Info trafic : bouchon de trottinettes sous la grande arche rose. Klaxonnez en grognant. »",
	"Radio Croc FM : « Le conseil du docteur : une sieste en boule après le repas, et la queue sur le museau. »",
]


static func est_lunegarde(cur: Dictionary) -> bool:
	return bool(cur.get("lunegarde", false))


## Le numéro de la palette (0 à 2) d'une maison : toujours le même pour une porte donnée.
static func variante(cur: Dictionary) -> int:
	return posmod(hash(str(cur.get("id", ""))) + 3, 3)


## Juste après R.setup : la palette du quartier (seulement dans une maison : une boutique garde la sienne).
static func palette(R, cur: Dictionary) -> void:
	if not est_lunegarde(cur) or str(cur.get("proprio", "")) != "" or not cur.has("lg_genre"):
		return
	var genre: String = str(cur.get("lg_genre", "colombage"))
	var choix: Array = PALETTES.get(genre, PALETTES["colombage"])
	var ov: Dictionary = choix[variante(cur) % choix.size()]
	var pal: Dictionary = (R.pal as Dictionary).duplicate()
	for k in ov:
		pal[k] = ov[k]
	pal["tableaux"] = TABLEAUX
	pal["tapis"] = TAPIS
	R.pal = pal
	for k2 in ["sol", "mur", "bas", "plafond"]:
		var e: Array = pal[k2]
		R._put(k2, R._texmat(str(e[0]), e[1], {"sol": 0.75, "mur": 0.92, "bas": 0.9, "plafond": 0.95}[k2]))
	for i in range(TAPIS.size()):
		R._put("tapis_%d" % i, R._texmat(TAPIS[i], Color(1, 1, 1), 1.0))
	for i2 in range(TABLEAUX.size()):
		R._put("tableau_%d" % i2, R._texmat(TABLEAUX[i2], Color(1, 1, 1), 0.7))


# =================================================================== l'habillage

static func habiller(M) -> void:
	var cur: Dictionary = M.cur
	if not est_lunegarde(cur):
		return
	var R = M.R
	var r := RandomNumberGenerator.new()
	r.seed = hash(str(M.ctx.get("id", "")) + "lunegarde")
	var neon: Color = NEONS[r.randi() % NEONS.size()]
	_mats(R, neon)
	_filet(M, R, neon)
	if str(cur.get("proprio", "")) != "":
		return
	var hw: float = R.W * 0.5
	var hd: float = R.D * 0.5
	var inv: Transform3D = R.xf0.affine_inverse()
	var avoid: Array = []
	for f in M.people:
		if is_instance_valid(f) and f.get("npc") != null and is_instance_valid(f.npc):
			avoid.append(inv * (f.npc.global_position as Vector3))
	for it in M._its:
		avoid.append(inv * (it["pos"] as Vector3))
	# --- au sol, contre les murs
	var slots: Array = []
	var nx: int = int((R.W - 1.2) / 0.9)
	var nz: int = int((R.D - 1.2) / 0.9)
	for i in range(nx + 1):
		var x: float = -hw + 0.6 + i * (R.W - 1.2) / maxf(1.0, nx)
		slots.append([x, -hd + 0.34, 0.0])
		if absf(x - R.door_x) > 1.4:
			slots.append([x, hd - 0.34, 180.0])
	for j in range(nz + 1):
		var z: float = -hd + 0.6 + j * (R.D - 1.2) / maxf(1.0, nz)
		slots.append([-hw + 0.34, z, 90.0])
		slots.append([hw - 0.34, z, -90.0])
	_shuffle(slots, r)
	var pool: Array = SOL.duplicate()
	_shuffle(pool, r)
	var voulu: int = clampi(int(R.W * R.D / 14.0), 2, 4)
	var poses: Array = []
	for e in pool:
		if poses.size() >= voulu:
			break
		for s in slots:
			var x2: float = float(s[0])
			var z2: float = float(s[1])
			if _near(avoid, x2, z2, 1.0):
				continue
			var along_x: bool = absf(float(s[2])) < 1.0 or absf(float(s[2]) - 180.0) < 1.0
			var sx: float = float(e[1]) if along_x else float(e[2])
			var sz: float = float(e[2]) if along_x else float(e[1])
			if not R.is_free(x2, z2, sx, sz):
				continue
			R.reserve(x2, z2, sx, sz)
			_sol(M, R, str(e[0]), x2, z2, float(s[2]), r)
			avoid.append(Vector3(x2, 0, z2))
			poses.append(str(e[0]))
			break
	# --- sur les murs
	var wslots: Array = []
	for i3 in range(nx + 1):
		var x3: float = -hw + 0.6 + i3 * (R.W - 1.2) / maxf(1.0, nx)
		wslots.append([x3, -hd + 0.02, 0.0])
		if absf(x3 - R.door_x) > 1.5:
			wslots.append([x3, hd - 0.02, 180.0])
	for j3 in range(nz + 1):
		var z3: float = -hd + 0.6 + j3 * (R.D - 1.2) / maxf(1.0, nz)
		wslots.append([-hw + 0.02, z3, 90.0])
		wslots.append([hw - 0.02, z3, -90.0])
	_shuffle(wslots, r)
	var wpool: Array = MUR.duplicate()
	_shuffle(wpool, r)
	var wy: float = minf(1.75, R.H - 0.9)
	var nmur: int = 2 + (1 if R.W * R.D > 40.0 else 0)
	var accroches: Array = []
	for e2 in wpool:
		if accroches.size() >= nmur:
			break
		var half: float = float(e2[1])
		var fait: bool = false
		# à hauteur d'yeux ; sinon plus haut, au-dessus des tableaux et des meubles (les néons y sont bien)
		var haut_ok: bool = R.H > 2.75 and str(e2[0]) in ["neon_lune", "neon_patte", "ecran", "trophees"]
		for hy in ([wy, R.H - 0.45] if haut_ok else [wy]):
			if fait:
				break
			for ws in wslots:
				var x4: float = float(ws[0])
				var z4: float = float(ws[1])
				if not (R.wall_free(x4, hy, z4, half) if hy == wy else _haut_libre(R, x4, hy, z4, half)):
					continue
				var fx: float = x4 + sin(deg_to_rad(float(ws[2]))) * 0.25
				var fz: float = z4 + cos(deg_to_rad(float(ws[2]))) * 0.25
				var along: bool = absf(float(ws[2])) < 1.0 or absf(float(ws[2]) - 180.0) < 1.0
				if hy == wy and not R.is_free(fx, fz, half * 2.0 if along else 0.3, 0.3 if along else half * 2.0):
					continue
				R.mark_wall(x4, hy, z4, half)
				_mur(M, R, str(e2[0]), x4, hy, z4, float(ws[2]), r)
				accroches.append(str(e2[0]))
				fait = true
				break
	M.ctx["lunegarde_sol"] = poses
	M.ctx["lunegarde_mur"] = accroches


## Tout en haut du mur : libre si rien n'y est déjà, ni une fenêtre dessous (les fenêtres sont notées à
## 1,55 m ou plus bas, et montent jusqu'à 2,2 m ; un tableau, une horloge, notés à 1,6 m, restent dessous).
static func _haut_libre(R, x: float, y: float, z: float, half: float) -> bool:
	for m in R.wall_marks:
		if Vector2(float(m[0]) - x, float(m[2]) - z).length() >= float(m[3]) + half:
			continue
		if float(m[1]) < 1.58 or absf(float(m[1]) - y) < 0.6:
			return false
	return true


static func _shuffle(a: Array, r: RandomNumberGenerator) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j: int = r.randi() % (i + 1)
		var t: Variant = a[i]
		a[i] = a[j]
		a[j] = t


static func _near(avoid: Array, x: float, z: float, d: float) -> bool:
	for p in avoid:
		if Vector2((p as Vector3).x - x, (p as Vector3).z - z).length() < d:
			return true
	return false


# =================================================================== matériaux

static func _lum(c: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = energy
	return m


## Une image qui luit (l'écran) : sans ombre, l'image telle quelle (pas d'emission_texture : en
## gl_compatibility, elle sortirait blanche).
static func _image(path: String, alpha: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var p: String = "res://assets/textures/" + path
	m.albedo_texture = load(p) if ResourceLoader.exists(p) else null
	if alpha:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.5
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


static func _mats(R, neon: Color) -> void:
	R._put("lg_neon", _lum(neon, 3.2))
	R._put("lg_neon_eteint", R._col(neon.darkened(0.7), 0.4))
	R._put("lg_lune", _lum(Color(1.0, 0.95, 0.78), 2.2))
	R._put("lg_ecran", _image("ext_lunegarde/ecran_lunegarde.png"))
	R._put("lg_banniere", _image("ext_lunegarde/banniere_lunegarde.png", true))
	R._put("lg_metal", R._col(Color(0.32, 0.34, 0.4), 0.35, 0.7))
	R._put("lg_noir", R._col(Color(0.06, 0.06, 0.08), 0.5))
	R._put("lg_os", R._col(Color(0.92, 0.88, 0.78), 0.6))
	R._put("lg_griffe", R._col(Color(0.12, 0.08, 0.06), 0.9))
	R._put("lg_corde", R._col(Color(0.72, 0.6, 0.42), 0.95))
	R._put("lg_osier", R._col(Color(0.5, 0.36, 0.22), 0.95))
	R._put("lg_coussin", R._col(Color(0.36, 0.18, 0.42), 0.95))
	R._put("lg_rose", _lum(Color(1.0, 0.3, 0.75), 2.2))
	R._put("lg_cyan", _lum(Color(0.2, 0.9, 1.0), 2.2))
	R._put("lg_or", R._col(Color(0.95, 0.75, 0.25), 0.25, 0.8))
	R._put("lg_argent", R._col(Color(0.8, 0.82, 0.86), 0.25, 0.8))
	R._put("lg_bronze", R._col(Color(0.72, 0.45, 0.25), 0.3, 0.8))


static func _x(T: Transform3D, p: Vector3, rot: Vector3 = Vector3.ZERO) -> Transform3D:
	return T * Transform3D(Basis.from_euler(rot * (PI / 180.0)), p)


static func _b(R, T: Transform3D, p: Vector3, s: Vector3, k: String, rot: Vector3 = Vector3.ZERO) -> void:
	R.kit.box(_x(T, p, rot), s, k, 1.0)


static func _c(R, T: Transform3D, p: Vector3, r0: float, r1: float, h: float, k: String, seg: int = 12, rot: Vector3 = Vector3.ZERO) -> void:
	R.kit.cyl(_x(T, p, rot), r0, r1, h, k, seg)


## Un objet à part (un maillage à lui : on peut l'allumer, l'éteindre).
static func _a_part(R, mesh: Mesh, xf: Transform3D, k: String, nom: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nom
	mi.mesh = mesh
	mi.material_override = R.kit.mat(k)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	R.root.add_child(mi)
	mi.global_transform = xf
	return mi


# =================================================================== le filet de néon

## Un tube de néon qui court sous le plafond, le long des quatre murs ; l'interrupteur est près de la porte.
static func _filet(M, R, neon: Color) -> void:
	var hw: float = R.W * 0.5
	var hd: float = R.D * 0.5
	var y: float = R.H - 0.12
	var filet := Node3D.new()
	filet.name = "Neons_Lunegarde"
	R.root.add_child(filet)
	var tubes: Array = []
	for c in [[Vector3(0, y, -hd + 0.06), Vector3(R.W - 0.3, 0.035, 0.035)], [Vector3(0, y, hd - 0.06), Vector3(R.W - 0.3, 0.035, 0.035)],
			[Vector3(-hw + 0.06, y, 0), Vector3(0.035, 0.035, R.D - 0.3)], [Vector3(hw - 0.06, y, 0), Vector3(0.035, 0.035, R.D - 0.3)]]:
		var bm := BoxMesh.new()
		bm.size = c[1]
		var mi: MeshInstance3D = _a_part(R, bm, R.L((c[0] as Vector3).x, (c[0] as Vector3).y, (c[0] as Vector3).z), "lg_neon", "Tube")
		mi.reparent(filet)
		tubes.append(mi)
	if str(M.cur.get("proprio", "")) != "":
		return
	# l'interrupteur, à côté de la porte (à droite en entrant)
	var sx: float = clampf(R.door_x - 0.85, -hw + 0.3, hw - 0.3)
	var T: Transform3D = R.L(sx, 1.25, hd - 0.02, 180.0)
	_b(R, T, Vector3(0, 0, 0.01), Vector3(0.09, 0.13, 0.02), "lg_metal")
	_b(R, T, Vector3(0, 0.02, 0.025), Vector3(0.025, 0.05, 0.02), "lg_neon")
	var st: Dictionary = M.state()
	var allume: bool = bool(st.get("lg_neons", true))
	for t in tubes:
		(t as MeshInstance3D).material_override = R.kit.mat("lg_neon" if allume else "lg_neon_eteint")
	M.act(R.P(sx, 1.0, hd - 0.4), "E : allumer ou éteindre les néons", func() -> void:
		var on: bool = not bool(M.state().get("lg_neons", true))
		M.state()["lg_neons"] = on
		for t2 in tubes:
			if is_instance_valid(t2):
				(t2 as MeshInstance3D).material_override = R.kit.mat("lg_neon" if on else "lg_neon_eteint")
		M.main.sfx("ui_clic")
		M.say("Les néons s'allument dans un bourdonnement." if on else "Les néons s'éteignent. Il fait nuit comme dans une forêt.", 3.0), 0.9)


# =================================================================== au sol

static func _sol(M, R, nom: String, x: float, z: float, yaw: float, r: RandomNumberGenerator) -> void:
	var T: Transform3D = R.L(x, 0, z, yaw)
	var devant: Vector3 = R.P(x, 0, z) + R.xf0.basis * (Basis(Vector3.UP, deg_to_rad(yaw)) * Vector3(0, 0, 0.55))
	match nom:
		"panier_loup":
			# un grand panier d'osier, un coussin violet, une couverture, la balle à côté
			_c(R, T, Vector3(0, 0, 0.05), 0.46, 0.48, 0.24, "lg_osier", 18)
			_c(R, T, Vector3(0, 0.05, 0.05), 0.4, 0.4, 0.14, "lg_coussin", 18)
			_b(R, T, Vector3(0.12, 0.2, 0.0), Vector3(0.36, 0.03, 0.5), "tissu_" + ["gris", "brun", "rouge"][r.randi() % 3], Vector3(0, 20, 6))
			R.prise("ballon", _x(T, Vector3(0.42, 0, 0.4)), 0.1, 0.2, func() -> void:
				var sm := SphereMesh.new()
				sm.radius = 0.1
				sm.height = 0.2
				var mi := MeshInstance3D.new()
				mi.mesh = sm
				mi.material_override = R.kit.mat("tissu_rouge")
				R.root.add_child(mi)
				mi.global_transform = _x(T, Vector3(0.42, 0.1, 0.4)))
			M.act(devant + Vector3(0, 0.6, 0), "E : te rouler en boule dans le panier", func() -> void:
				M.main.sfx("ramasse")
				M.say("Tu tournes trois fois sur toi-même avant de te coucher en boule. Ça sent le loup… et la sieste.", 5.0), 1.2)
		"gamelle":
			for k in [-1.0, 1.0]:
				_c(R, T, Vector3(k * 0.15, 0, 0), 0.13, 0.11, 0.08, "lg_metal", 16)
				_c(R, T, Vector3(k * 0.15, 0.06, 0), 0.1, 0.1, 0.012, "eau" if k > 0 and R.kit.mats.has("eau") else "lg_noir", 14)
			_b(R, T, Vector3(-0.15, 0.1, 0), Vector3(0.24, 0.035, 0.035), "lg_os", Vector3(0, 30, 0))
			# les deux bouts de l'os (des nœuds), de part et d'autre
			for k2 in [-1.0, 1.0]:
				_c(R, T, Vector3(-0.15 + k2 * 0.104, 0.085, -k2 * 0.06), 0.025, 0.025, 0.035, "lg_os", 8)
			_b(R, T, Vector3(0, 0.003, 0), Vector3(0.55, 0.006, 0.32), "tissu_rouge")
			M.act(devant + Vector3(0, 0.5, 0), "E : ronger l'os", func() -> void:
				M.main.sfx("manger")
				M.say("Crrr… crrr… Un os de la Boucherie de la Lune : on comprend pourquoi les loups en raffolent.", 4.0), 1.0)
		"terminal":
			# un bureau de métal, l'écran qui luit, le clavier, une bouteille de lait de lune
			_b(R, T, Vector3(0, 0.72, 0), Vector3(0.95, 0.04, 0.55), "lg_metal")
			for sx in [-0.43, 0.43]:
				_b(R, T, Vector3(sx, 0.36, 0), Vector3(0.04, 0.72, 0.5), "lg_metal")
			_b(R, T, Vector3(0, 1.0, -0.17), Vector3(0.6, 0.38, 0.04), "lg_noir", Vector3(-8, 0, 0))
			_b(R, T, Vector3(0, 1.0, -0.145), Vector3(0.54, 0.32, 0.01), "lg_ecran", Vector3(-8, 0, 0))
			_b(R, T, Vector3(0, 0.755, 0.08), Vector3(0.44, 0.02, 0.15), "lg_noir")
			_b(R, T, Vector3(0, 0.767, 0.08), Vector3(0.4, 0.006, 0.11), "lg_cyan")
			R.prise("bouteille", _x(T, Vector3(0.34, 0.74, 0.1)), 0.05, 0.24, func() -> void:
				_c(R, T, Vector3(0.34, 0.74, 0.1), 0.04, 0.04, 0.17, "verre" if R.kit.mats.has("verre") else "lg_argent", 10)
				_c(R, T, Vector3(0.34, 0.91, 0.1), 0.04, 0.015, 0.05, "lg_os", 10))
			M.act(devant + Vector3(0, 0.9, 0), "E : lire les nouvelles de Lunegarde", func() -> void:
				M.main.sfx("bip")
				M.say(nouvelles(M), 10.0), 1.2)
		"griffoir":
			_b(R, T, Vector3(0, 0.03, 0), Vector3(0.5, 0.06, 0.5), "bois_sombre")
			_c(R, T, Vector3(0, 0.06, 0), 0.1, 0.1, 1.2, "lg_corde", 12)
			_b(R, T, Vector3(0, 1.26, 0), Vector3(0.42, 0.05, 0.42), "bois_sombre")
			for k3 in range(4):
				_b(R, T, Vector3(-0.03 + k3 * 0.02, 0.75 + k3 * 0.03, 0.098), Vector3(0.008, 0.3, 0.006), "lg_griffe", Vector3(0, 0, 8))
			M.act(devant + Vector3(0, 0.6, 0), "E : te faire les griffes", func() -> void:
				M.main.sfx("gribouillis_griffe")
				M.say("Scritch scritch ! Voilà des griffes bien aiguisées. (Le propriétaire préfère ça au canapé.)", 4.0), 1.0)
		"lampe_lune":
			_c(R, T, Vector3(0, 0, 0), 0.14, 0.16, 0.05, "lg_metal", 14)
			_c(R, T, Vector3(0, 0.05, 0), 0.02, 0.02, 0.85, "lg_metal", 8)
			var sm2 := SphereMesh.new()
			sm2.radius = 0.17
			sm2.height = 0.34
			sm2.radial_segments = 20
			sm2.rings = 10
			var globe: MeshInstance3D = _a_part(R, sm2, _x(T, Vector3(0, 1.05, 0)), "lg_lune", "Lampe_Lune")
			var on2: bool = bool(M.state().get("lg_lampe", true))
			globe.material_override = R.kit.mat("lg_lune" if on2 else "lg_os")
			M.act(devant + Vector3(0, 0.8, 0), "E : allumer ou éteindre la lampe-lune", func() -> void:
				var on3: bool = not bool(M.state().get("lg_lampe", true))
				M.state()["lg_lampe"] = on3
				if is_instance_valid(globe):
					globe.material_override = R.kit.mat("lg_lune" if on3 else "lg_os")
				M.main.sfx("ui_clic")
				M.say("La pleine lune se lève… dans le salon." if on3 else "Nouvelle lune. Les loups se calment.", 3.0), 1.0)
		"radio":
			_b(R, T, Vector3(0, 0.3, 0), Vector3(0.55, 0.6, 0.4), "bois_sombre")
			_b(R, T, Vector3(0, 0.75, 0), Vector3(0.42, 0.28, 0.22), "lg_metal")
			_c(R, T, Vector3(-0.09, 0.75, 0.111), 0.08, 0.08, 0.01, "lg_noir", 16, Vector3(90, 0, 0))
			_b(R, T, Vector3(0.1, 0.8, 0.112), Vector3(0.14, 0.05, 0.005), "lg_rose")
			_c(R, T, Vector3(0.1, 0.69, 0.115), 0.025, 0.025, 0.02, "lg_noir", 10, Vector3(90, 0, 0))
			_c(R, T, Vector3(0.16, 0.89, -0.05), 0.005, 0.005, 0.45, "lg_argent", 4, Vector3(0, 0, -20))
			M.act(devant + Vector3(0, 0.7, 0), "E : allumer la radio", func() -> void:
				var n: int = int(M.state().get("lg_radio", 0))
				M.state()["lg_radio"] = n + 1
				M.main.sfx("tesla")
				M.say(RADIO[n % RADIO.size()], 7.0), 1.0)
		"skates":
			# le râtelier : deux planches debout contre le mur, roues vers la pièce
			_b(R, T, Vector3(0, 0.05, -0.08), Vector3(0.85, 0.1, 0.22), "lg_metal")
			for k4 in range(2):
				var sx2: float = -0.2 + k4 * 0.4
				var col: String = ["lg_rose", "lg_cyan"][k4]
				_b(R, T, Vector3(sx2, 0.45, -0.12), Vector3(0.21, 0.8, 0.02), "lg_noir", Vector3(-8, 0, 0))
				_b(R, T, Vector3(sx2, 0.45, -0.105), Vector3(0.17, 0.7, 0.008), col, Vector3(-8, 0, 0))
				for wy in [0.2, 0.7]:
					for wx in [-0.07, 0.07]:
						_c(R, T, Vector3(sx2 + wx, wy, -0.07), 0.025, 0.025, 0.03, "tissu_blanc", 8, Vector3(0, 0, 90))
			M.act(devant + Vector3(0, 0.6, 0), "E : regarder les planches", func() -> void:
				M.main.sfx("ui_clic")
				M.say("Deux planches de skate, griffées sur toute la longueur : ici, on freine avec les pattes. Les bornes de la ville en prêtent.", 5.0), 1.1)


# =================================================================== sur les murs

static func _mur(M, R, nom: String, x: float, y: float, z: float, yaw: float, r: RandomNumberGenerator) -> void:
	var T: Transform3D = R.L(x, y, z, yaw)
	match nom:
		"neon_lune":
			# un croissant de néon : un arc de petits tubes, et le fond noir de l'enseigne
			_b(R, T, Vector3(0, 0, 0.01), Vector3(0.62, 0.62, 0.015), "lg_noir")
			# le grand arc (le dos du croissant) et le petit arc (son creux), décalé vers la droite
			for k in range(13):
				var a: float = deg_to_rad(-120.0 + (k + 0.5) * 20.0)
				_b(R, T, Vector3(sin(a) * 0.24 - 0.03, cos(a) * 0.24, 0.03), Vector3(0.09, 0.025, 0.02), "lg_neon", Vector3(0, 0, rad_to_deg(-a)))
				if k < 9:
					var b: float = deg_to_rad(-80.0 + k * 20.0)
					_b(R, T, Vector3(sin(b) * 0.16 + 0.06, cos(b) * 0.16, 0.03), Vector3(0.06, 0.02, 0.02), "lg_neon", Vector3(0, 0, rad_to_deg(-b)))
		"neon_patte":
			_b(R, T, Vector3(0, 0, 0.01), Vector3(0.52, 0.52, 0.015), "lg_noir")
			_c(R, T, Vector3(0, -0.06, 0.02), 0.11, 0.11, 0.02, "lg_neon", 16, Vector3(90, 0, 0))
			for p in [Vector2(-0.15, 0.08), Vector2(-0.06, 0.16), Vector2(0.06, 0.16), Vector2(0.15, 0.08)]:
				_c(R, T, Vector3(p.x, p.y, 0.02), 0.045, 0.045, 0.02, "lg_neon", 12, Vector3(90, 0, 0))
		"griffures":
			for k2 in range(4):
				_b(R, T, Vector3(-0.12 + k2 * 0.08, -0.05 + absf(k2 - 1.5) * -0.03, 0.004), Vector3(0.018, 0.5, 0.008), "lg_griffe", Vector3(0, 0, 12))
			M.act(R.P(x, 0, z) + R.xf0.basis * (Basis(Vector3.UP, deg_to_rad(yaw)) * Vector3(0, 1.1, 0.5)), "E : regarder les griffures", func() -> void:
				M.say("Quatre griffures profondes dans le mur, à hauteur de loup debout. Un soir de pleine lune un peu agité…", 4.0), 0.9)
		"ecran":
			_b(R, T, Vector3(0, 0, 0.02), Vector3(0.78, 0.48, 0.04), "lg_noir")
			_b(R, T, Vector3(0, 0, 0.042), Vector3(0.72, 0.42, 0.005), "lg_ecran")
			M.act(R.P(x, 0, z) + R.xf0.basis * (Basis(Vector3.UP, deg_to_rad(yaw)) * Vector3(0, 1.2, 0.6)), "E : regarder l'écran", func() -> void:
				M.main.sfx("bip")
				M.say(nouvelles(M), 10.0), 1.0)
		"banniere":
			var q := QuadMesh.new()
			q.size = Vector2(0.5, 1.0)
			_a_part(R, q, _x(T, Vector3(0, -0.15, 0.015)), "lg_banniere", "Banniere_Meute")
			_c(R, T, Vector3(-0.3, 0.36, 0.03), 0.012, 0.012, 0.6, "bois_sombre", 6, Vector3(0, 0, 90))
		"trophees":
			_b(R, T, Vector3(0, -0.3, 0.1), Vector3(0.95, 0.04, 0.2), "bois_sombre")
			var k3: int = 0
			for m in ["lg_bronze", "lg_argent", "lg_or"]:
				var px: float = -0.3 + k3 * 0.3
				_c(R, T, Vector3(px, -0.28, 0.1), 0.04, 0.05, 0.04, "lg_noir", 10)
				_c(R, T, Vector3(px, -0.24, 0.1), 0.015, 0.015, 0.08, m, 8)
				_c(R, T, Vector3(px, -0.16, 0.1), 0.03, 0.07, 0.11, m, 12)
				k3 += 1
			M.act(R.P(x, 0, z) + R.xf0.basis * (Basis(Vector3.UP, deg_to_rad(yaw)) * Vector3(0, 1.1, 0.6)), "E : lire les trophées", func() -> void:
				M.say("« Bronze : Course du Cercle. Argent : Ronde des Toits. Or : Grand Hurlement de l'an dernier (catégorie : le plus long). »", 6.0), 1.0)


# =================================================================== le terminal

## Les nouvelles de Lunegarde : qui habite ici, l'heure et la lune, les records des Courses, les Livraisons.
static func nouvelles(M) -> String:
	var lignes: Array = ["LUNEGARDE-NET"]
	var pl: Variant = M.main.get("planete_v222")
	var chef: Variant = pl.get("lunegarde") if pl != null else null
	var qui: String = str(M.cur.get("owner", ""))
	if chef != null and is_instance_valid(chef) and qui != "" and (chef.by_id as Dictionary).has(qui):
		var n: Node = chef.by_id[qui]
		if is_instance_valid(n):
			lignes.append("Bienvenue chez %s." % str((n.get("profile") as Dictionary).get("nom", "?")))
	var h: float = float(chef.hour()) if chef != null and is_instance_valid(chef) else 12.0
	lignes.append("Il est %dh%02d. %s" % [int(h), int(fmod(h, 1.0) * 60.0), "La lune est levée : bonne chasse !" if h >= 20.0 or h < 6.0 else "La lune dort encore."])
	if chef != null and is_instance_valid(chef) and chef.get("courses") != null:
		var c: Node = chef.courses
		var rec: Array = []
		for ci in c.CIRCUITS:
			var id: String = str(ci[0])
			if (c.records as Dictionary).has(id):
				rec.append("%s %s" % [str(ci[1]), c.temps(float((c.records[id] as Dictionary).get("t", 0.0)))])
		lignes.append("Courses : " + (", ".join(rec) if not rec.is_empty() else "aucun record encore. À toi de jouer !"))
	if chef != null and is_instance_valid(chef) and chef.get("livraisons") != null:
		var lv: Node = chef.livraisons
		lignes.append("Livraisons Éclair : %d colis livrés, meilleure série %d. Roquet cherche des coursiers !" % [int(lv.livres), int(lv.meilleure_serie)])
	return "\n".join(lignes)
