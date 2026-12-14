extends RefCounted
## V271 : on entre dans toutes les maisons de Maréa (les dix villages), et dans ses trois phares.
##
## Les portes : villages.gd note chaque maison qu'il bâtit (_info["maisons"] : le centre, la façade, la taille,
## la place de la porte, le mur, la forme, la hauteur) et chaque phare (_info["phares"]) ; noter() les inscrit
## au registre des maisons où l'on entre (azur_kit_v56.PORTES_V81, style « marea »), une fois les habitants
## nés : maisons_v81 retrouve alors seul qui habite où (la porte où un Ondin rentre le soir est la sienne).
##
## La pièce (maisons_v81 la bâtit loin sous la mer, comme toutes les autres) : trois appels en plus pour une
## porte de Maréa (cur["marea"]) :
## - palette(R, cur) juste après R.setup : les murs, le sol, le plafond du village (le comptoir blanc et bleu
##   de Grand-Ponton, le bambou et la natte de Lagon-Clair, les lambris peints de Froidécume, le papier et la
##   laque de Mille-Lanternes, les planches de cabane des Filets-Bleus, le bordage du chantier de Cale-Sèche,
##   le bambou et le chaume de Cordelune, le bois flotté et la tôle de Bois-Flotté, la paille tressée des
##   Roselières, la chaux du phare), deux ou trois variantes par village ; les tableaux de Maréa (les Deux
##   Lunes, la carte des courants, le voilier au couchant, le village sur pilotis, la planche des poissons).
## - person(M, …) : les gens dans la maison sont des Ondins. À Grand-Ponton, des voisins (pas le maître de
##   maison, pas deux fois le même, pas un voisin qu'on vient de croiser dehors) ; ailleurs (et quand il n'y a
##   plus de voisin libre), un Ondin du village, toujours le même pour une maison donnée : son corps, sa peau
##   aux teintes de la mer, ses nageoires, son nom de la mer. Tous des adultes (un rôle d'enfant devient un
##   jeune adulte).
## - habiller(M) après l'habillage ordinaire : la trappe à la mer. Dans le plancher, un panneau ouvert sur
##   l'eau, une échelle qui descend : les Ondins plongent par là pour aller pêcher (ou chez le voisin).
## Le reste (les histoires, les meubles, les objets du quotidien) est celui de toutes les maisons : le style
## « marea » (maisons_pieces_v81, maisons_deco_v86, maisons_scenes_v81) dit la cuisine de la mer, sans alcool.

const Kit = preload("res://scripts/azur_kit_v56.gd")
const Villages = preload("res://scripts/planete_v268/villages.gd")
const Ondins = preload("res://scripts/pnj/ondins_habitants_v270.gd")
const Gens = preload("res://scripts/pnj/maisons_habitants_v81.gd")

## Les murs de chaque village (genre : le style du village, villages.gd STYLES) : des variantes.
const PALETTES := {
	"comptoir": [
		{"mur": ["maisons/lambris_blanc.png", Color(0.96, 0.97, 1.0), 1.8], "bas": ["carene/bordage_int.png", Color(0.62, 0.7, 0.78), 2.0]},
		{"mur": ["maisons/pp_rayures_bleu.png", Color(1, 1, 1), 2.2], "bas": ["maisons/lambris_blanc.png", Color(0.9, 0.92, 0.95), 1.4]},
		{"mur": ["maisons/chaux_bleu.png", Color(1, 1, 1), 3.0], "sol": ["maisons/carreaux_ciment_bleu.png", Color(1, 1, 1), 1.6]},
		{"mur": ["maisons/lambris_blanc.png", Color(0.97, 0.9, 0.7), 1.8], "bas": ["carene/bordage_int.png", Color(0.55, 0.62, 0.7), 2.0]}],
	"lagon": [
		{"mur": ["beau163/bambou.png", Color(1.0, 0.96, 0.9), 1.6], "bas": ["beau171/natte.png", Color(0.85, 0.78, 0.64), 1.4],
			"sol": ["beau171/natte.png", Color(1, 1, 1), 1.6], "plafond": ["pirates/palmes.png", Color(0.85, 0.8, 0.65), 2.0]},
		{"mur": ["beau171/natte.png", Color(1.0, 0.95, 0.86), 1.4], "bas": ["beau163/bambou.png", Color(0.8, 0.74, 0.62), 1.6],
			"sol": ["carene/pont.png", Color(0.95, 0.9, 0.8), 2.0], "plafond": ["pirates/palmes.png", Color(0.8, 0.76, 0.62), 2.0]}],
	"nord": [
		{"mur": ["maisons/lambris_blanc.png", Color(0.97, 0.97, 0.95), 1.8], "bas": ["maisons/lambris_sombre.png", Color(0.8, 0.82, 0.9), 1.4]},
		{"mur": ["maisons/lambris_blanc.png", Color(0.76, 0.87, 0.95), 1.8], "bas": ["maisons/lambris_miel.png", Color(0.9, 0.85, 0.8), 1.4]},
		{"mur": ["maisons/lambris_blanc.png", Color(0.99, 0.9, 0.64), 1.8], "bas": ["maisons/lambris_sombre.png", Color(0.9, 0.85, 0.8), 1.4]},
		{"mur": ["maisons/lambris_blanc.png", Color(0.78, 0.88, 0.78), 1.8], "bas": ["maisons/lambris_miel.png", Color(0.85, 0.45, 0.36), 1.4]}],
	"lanternes": [
		{"mur": ["maisons/chaux_ocre.png", Color(1.0, 0.98, 0.94), 3.0], "bas": ["carene/bordage.png", Color(0.48, 0.2, 0.15), 2.0],
			"sol": ["beau171/natte.png", Color(1, 0.96, 0.86), 1.2], "plafond": ["carene/bordage_int.png", Color(0.42, 0.3, 0.24), 2.0]},
		{"mur": ["beau163/pierre_fine.png", Color(1.0, 0.96, 0.88), 2.5], "bas": ["carene/bordage.png", Color(0.36, 0.16, 0.12), 2.0],
			"sol": ["beau171/natte.png", Color(0.95, 0.9, 0.78), 1.2], "plafond": ["carene/bordage_int.png", Color(0.36, 0.26, 0.2), 2.0]}],
	"peche": [
		{"mur": ["carene/planches_cabane.png", Color(0.95, 0.95, 1.0), 2.0], "bas": ["carene/bordage.png", Color(0.45, 0.6, 0.7), 2.0]},
		{"mur": ["maisons/pp_rayures_bleu.png", Color(0.95, 0.95, 0.95), 2.2], "bas": ["carene/planches_cabane.png", Color(0.7, 0.72, 0.75), 2.0]},
		{"mur": ["maisons/lambris_blanc.png", Color(0.62, 0.76, 0.88), 1.8], "bas": ["carene/bordage.png", Color(0.62, 0.55, 0.48), 2.0]}],
	"chantier": [
		{"mur": ["carene/bordage.png", Color(1.0, 0.95, 0.88), 2.0], "bas": ["carene/bordage_int.png", Color(0.62, 0.55, 0.48), 2.0],
			"sol": ["carene/pont.png", Color(0.9, 0.86, 0.78), 2.0]},
		{"mur": ["carene/planches_cabane.png", Color(0.92, 0.88, 0.82), 2.0], "bas": ["carene/bordage.png", Color(0.7, 0.6, 0.5), 2.0],
			"sol": ["azur/planches.png", Color(0.85, 0.8, 0.72), 2.0]}],
	"hauts": [
		{"mur": ["beau163/bambou.png", Color(1.0, 0.95, 0.86), 1.6], "bas": ["beau163/bois_flotte.png", Color(0.85, 0.82, 0.78), 1.8],
			"sol": ["beau171/natte.png", Color(1, 1, 1), 1.6], "plafond": ["ramure/chaume.png", Color(0.85, 0.78, 0.6), 2.0]},
		{"mur": ["beau163/bois_flotte.png", Color(0.95, 0.93, 0.9), 1.8], "bas": ["beau163/bambou.png", Color(0.8, 0.72, 0.6), 1.6],
			"sol": ["beau171/natte.png", Color(0.95, 0.92, 0.84), 1.6], "plafond": ["ramure/chaume.png", Color(0.8, 0.74, 0.56), 2.0]}],
	"flotte": [
		{"mur": ["beau163/bois_flotte.png", Color(0.95, 0.93, 0.9), 1.8], "bas": ["boucan/tole_rouille.png", Color(0.85, 0.8, 0.78), 2.0],
			"sol": ["beau163/bois_flotte.png", Color(0.85, 0.82, 0.78), 1.8], "plafond": ["boucan/tole_rouille.png", Color(0.7, 0.66, 0.62), 2.0]},
		{"mur": ["carene/planches_cabane.png", Color(0.9, 0.88, 0.85), 2.0], "bas": ["beau163/bois_flotte.png", Color(0.78, 0.75, 0.7), 1.8],
			"sol": ["beau163/bois_flotte.png", Color(0.8, 0.78, 0.74), 1.8], "plafond": ["boucan/tole_rouille.png", Color(0.62, 0.6, 0.58), 2.0]}],
	"roseaux": [
		{"mur": ["beau165/paille_tressee.png", Color(1.0, 0.95, 0.8), 1.6], "bas": ["beau165/paille_tressee.png", Color(0.78, 0.72, 0.58), 1.6],
			"sol": ["beau171/natte.png", Color(0.95, 0.92, 0.8), 1.4], "plafond": ["beau165/paille_tressee.png", Color(0.8, 0.74, 0.58), 1.8]}],
	"phare": [
		{"mur": ["beau163/pierre_fine.png", Color(1.0, 1.0, 1.0), 2.5], "bas": ["montjoie/moellons.png", Color(0.8, 0.8, 0.82), 1.6],
			"sol": ["carene/pont.png", Color(0.9, 0.88, 0.82), 2.0], "plafond": ["carene/bordage_int.png", Color(0.6, 0.55, 0.5), 2.0]}],
}
## Le reste de la pièce, par village : la hauteur, le foyer, les fenêtres, la lampe, le bois des meubles.
const AMBIANCES := {
	"comptoir": {"h": 2.8},
	"lagon": {"h": 2.6, "foyer": "brasero", "bois": Color(0.66, 0.52, 0.34), "poutre": Color(0.42, 0.32, 0.2)},
	"nord": {"h": 2.6, "plafond": ["maisons/lambris_blanc.png", Color(0.9, 0.9, 0.88), 1.8], "sol": ["azur/planches.png", Color(0.9, 0.86, 0.8), 2.0]},
	"lanternes": {"h": 2.8, "fenetre": "rond", "foyer": "irori", "lampe": "lampion", "bois": Color(0.45, 0.24, 0.16), "poutre": Color(0.3, 0.12, 0.1)},
	"peche": {"h": 2.6, "sol": ["azur/planches.png", Color(0.9, 0.86, 0.8), 2.0]},
	"chantier": {"h": 3.0, "bois": Color(0.6, 0.46, 0.3)},
	"hauts": {"h": 2.5, "foyer": "brasero", "bois": Color(0.62, 0.5, 0.34)},
	"flotte": {"h": 2.45, "bois": Color(0.6, 0.55, 0.46), "poutre": Color(0.36, 0.32, 0.28)},
	"roseaux": {"h": 2.4, "foyer": "brasero", "bois": Color(0.68, 0.56, 0.36), "poutre": Color(0.5, 0.42, 0.26)},
	"phare": {"h": 3.2, "fenetre": "hublot"},
}

## Les noms des Ondins (ceux de Grand-Ponton ont déjà les leurs : Nacre, Brume, Varech, Perle…).
const NOMS_H := ["Galet", "Embrun", "Goémon", "Congre", "Grondin", "Récif", "Noroît", "Suroît", "Hauban", "Tangon", "Bosco", "Lançon",
	"Fanal", "Sillage", "Cabestan", "Gravier"]
const NOMS_F := ["Ondine", "Sterne", "Mouette", "Anémone", "Laminaire", "Salicorne", "Calanque", "Marée", "Houle", "Néréide", "Bernique",
	"Aigue", "Grève", "Vaguelette", "Criste", "Pétoncle"]
## Les corps empruntés (ceux des habitants des maisons de trois villes de chez nous : la peau, les cheveux et la
## tenue sont ceux de l'Ondin).
const VILLES_CORPS := [["montjoie", 96], ["azur", 32], ["carene", 64]]

## Les couleurs des hauts (franches : une étoffe pâle, sur une peau gris perle, se voyait mal) et des bas
## (jamais de la couleur du haut : de loin, on aurait dit une combinaison).
const HAUTS := [[0.25, 0.4, 0.6], [0.58, 0.2, 0.14], [0.3, 0.46, 0.42], [0.85, 0.64, 0.14], [0.5, 0.3, 0.5], [0.2, 0.3, 0.42]]
const BAS := [[0.12, 0.18, 0.3], [0.4, 0.42, 0.44], [0.36, 0.24, 0.14], [0.3, 0.46, 0.42], [0.58, 0.2, 0.14]]

const TRAPPE := [
	"Sous le plancher, la mer : verte, claire, qui respire. Les Ondins plongent par là pour aller pêcher… ou rendre visite au voisin.",
	"Une trappe ouverte sur l'eau, et une échelle qui descend. Chez les Ondins, c'est la porte de derrière.",
	"L'eau clapote contre les pilotis, juste sous la maison. Un petit banc de poissons passe, et repart.",
]


# =================================================================== les portes

## Inscrit les portes de Maréa (toutes les maisons, les phares) ; renvoie leur nombre.
static func noter(vi: Node3D) -> int:
	for i in range(Kit.PORTES_V81.size() - 1, -1, -1):
		if bool((Kit.PORTES_V81[i] as Dictionary).get("marea", false)):
			Kit.PORTES_V81.remove_at(i)
	var n: int = 0
	for iv in range(Villages.VILLAGES.size()):
		if iv >= vi.infos.size() or iv >= vi.noeuds.size() or not (vi.noeuds[iv] is Node3D):
			continue
		var v: Dictionary = Villages.VILLAGES[iv]
		var xf: Transform3D = (vi.noeuds[iv] as Node3D).global_transform
		var info: Dictionary = vi.infos[iv]
		for mz in info.get("maisons", []):
			var pl: Vector2 = Villages.devant_porte(mz)
			var vers: Vector2 = (mz[1] as Vector2).normalized()
			_porte(xf, Vector3(pl.x, float(mz[4]) + 0.05, pl.y), vers, float(mz[2]), float(mz[3]), str(v["id"]), str(v["style"]),
				str(mz[7]) if mz.size() > 7 else "")
			n += 1
		for ph in info.get("phares", []):
			var c: Vector2 = ph[0]
			_porte(xf, Vector3(c.x, float(ph[2]) + 0.05, c.y + float(ph[1]) + 0.7), Vector2(0, 1), 6.6, 6.6, str(v["id"]), "phare", "phare")
			n += 1
	return n


static func _porte(xf: Transform3D, local: Vector3, vers: Vector2, w: float, d: float, village: String, genre: String, forme: String) -> void:
	var out: Vector3 = xf.basis * Vector3(vers.x, 0.0, vers.y)
	out.y = 0.0
	Kit.PORTES_V81.append({"door": xf * local, "out": out.normalized(), "w": w, "d": d, "style": "marea", "floors": 1, "owner": "",
		"marea": true, "village": village, "genre": genre, "forme": forme})


# =================================================================== la pièce

## Le numéro de la variante d'une maison : toujours la même pour une porte donnée.
static func variante(cur: Dictionary, n: int) -> int:
	return posmod(hash(str(cur.get("id", "")) + "marea"), maxi(1, n))


## Juste après R.setup : les murs, le sol, le plafond, la hauteur et le foyer du village.
static func palette(R, cur: Dictionary) -> void:
	if not bool(cur.get("marea", false)):
		return
	var genre: String = str(cur.get("genre", "comptoir"))
	var choix: Array = PALETTES.get(genre, PALETTES["comptoir"])
	var pal: Dictionary = (R.pal as Dictionary).duplicate()
	var amb: Dictionary = AMBIANCES.get(genre, {})
	for k in amb:
		pal[k] = amb[k]
	var ov: Dictionary = choix[variante(cur, choix.size())]
	for k2 in ov:
		pal[k2] = ov[k2]
	R.pal = pal
	R.H = float(pal.get("h", 2.7))
	R._materials()


# =================================================================== les gens

## Un habitant de la maison (x, z, yaw : repère de la pièce) : un Ondin. null : maisons_v81 fait comme ailleurs.
static func person(M, role: String, x: float, z: float, yaw: float, pose: String, nom: String = "") -> Node:
	var rng: RandomNumberGenerator = M.ctx["rng"]
	var p: Dictionary = _voisin(M, rng)
	if p.is_empty():
		p = inconnu(str(M.ctx.get("id", "")) + "_%d" % M.people.size(), role, rng, M.people)
	if nom != "":
		p["nom"] = nom
	var face: Vector3 = Basis(Vector3.UP, deg_to_rad(yaw)) * Vector3(0, 0, 1)
	var Fig = load("res://scripts/pnj/figurant_v81.gd")
	var f: Node = Fig.spawn(M.room, M.main, p, M.R.P(x, 0.0, z), face, pose)
	M.people.append(f)
	return f


## Un voisin du village (Grand-Ponton) : ni le maître de maison, ni quelqu'un déjà là, ni un voisin qu'on
## vient de croiser devant la porte. {} s'il n'y en a pas.
static func _voisin(M, rng: RandomNumberGenerator) -> Dictionary:
	var pl: Variant = M.main.get("planete_v222")
	if pl == null or pl.get("eau") == null or pl.eau.get("gens") == null or pl.eau.gens == null:
		return {}
	var village: String = str(M.cur.get("village", ""))
	var pris: Array = [str(M.cur.get("owner", ""))]
	for f0 in M.people:
		if is_instance_valid(f0) and f0.get("npc") != null and is_instance_valid(f0.npc):
			pris.append(str((f0.npc.get("profile") as Dictionary).get("id", "")))
	var door: Vector3 = M.cur["door"]
	var libres: Array = []
	for h in pl.eau.gens.habitants:
		if not is_instance_valid(h):
			continue
		var prof: Dictionary = h.get("profile")
		if str(prof.get("id", "")) in pris or str(prof.get("maison", "")).get_slice(":", 0) != village:
			continue
		if not bool(h.get("hidden_home")) and (h as Node3D).global_position.distance_to(door) < 40.0:
			continue
		libres.append(h)
	if libres.is_empty():
		return {}
	var n: Node = libres[rng.randi() % libres.size()]
	var p: Dictionary = (n.get("profile") as Dictionary).duplicate(true)
	p["classe"] = "lumen"
	return p


## Un Ondin du village (toujours le même pour une même graine) : un adulte (« garcon », « fille » : un jeune
## adulte ; « vieux », « vieille » : un ancien, aux cheveux d'écume).
static func inconnu(graine: String, role: String, rng: RandomNumberGenerator, deja: Array = []) -> Dictionary:
	var r := RandomNumberGenerator.new()
	r.seed = hash(graine + role) ^ int(rng.seed)
	var ro: String = role
	match role:
		"garcon":
			ro = "homme"
		"fille":
			ro = "femme"
		"adulte", "enfant", "":
			ro = "homme" if r.randf() < 0.5 else "femme"
		"ancien":
			ro = "vieux" if r.randf() < 0.5 else "vieille"
	if not ro in ["homme", "femme", "vieux", "vieille"]:
		ro = "homme" if r.randf() < 0.5 else "femme"
	var femme: bool = ro in ["femme", "vieille"]
	var ancien: bool = ro in ["vieux", "vieille"]
	# le corps : pas deux fois le même dans la maison
	var pris: Array = []
	for f0 in deja:
		if is_instance_valid(f0) and f0.get("npc") != null and is_instance_valid(f0.npc):
			pris.append(str((f0.npc.get("profile") as Dictionary).get("corps", "")))
	var cands: Array = []
	for vc in VILLES_CORPS:
		for i in range(int(vc[1])):
			if Gens.role_de(i) == ro:
				var cid: String = "f81_%s_%d" % [str(vc[0]), i]
				if not cid in pris:
					cands.append(cid)
	var corps: String = str(cands[r.randi() % cands.size()]) if not cands.is_empty() else ("f81_montjoie_1" if femme else "f81_montjoie_0")
	var teintes: Array = [Ondins.PERLE, Ondins.ARDOISE, Ondins.VERT_EAU, Ondins.ABYSSE, Ondins.SABLE_BLEU]
	var cheveux: Array = [Ondins.CH_ALGUE, Ondins.CH_ECUME, Ondins.CH_SABLE, Ondins.CH_NUIT, Ondins.CH_CUIVRE]
	var yeux: Array = [Ondins.Y_AQUA, Ondins.Y_GRIS, Ondins.Y_ARGENT, Ondins.Y_NUIT]
	var nag: Array = [Ondins.N_TURQUOISE, Ondins.N_BLEU, Ondins.N_CORAIL, Ondins.N_NACRE, Ondins.N_VERT]
	var etoffes: Array = [Ondins.E_MARINE, Ondins.E_ECRU, Ondins.E_BRIQUE, Ondins.E_VERT, Ondins.E_GRIS, Ondins.E_CIRE]
	var ch: Array = Ondins.CH_ECUME if ancien else cheveux[r.randi() % cheveux.size()]
	var e1: Array = etoffes[r.randi() % etoffes.size()]
	var e2: Array = etoffes[r.randi() % etoffes.size()]
	var tenue: Array = []
	var coif: String
	var barbe: String = ""
	if femme:
		coif = ["chignon", "tresse", "long", "carre", "queue", "boucles"][r.randi() % 6] if not ancien else ["chignon", "chignon", "carre"][r.randi() % 3]
		var haut_f: Array = HAUTS[r.randi() % HAUTS.size()]
		tenue.append(Ondins.T(["corsage", "corsage_long"][r.randi() % 2], haut_f, "lin"))
		tenue.append(Ondins.T("jupe_longue" if r.randf() < 0.65 else "pantalon", _autre(BAS, haut_f, r), "laine"))
		tenue.append(Ondins.T("chaussures", Ondins.E_CUIR, "cuir"))
		var plus_f: float = r.randf()
		if plus_f < 0.3:
			tenue.append(Ondins.T("cape", e2, "laine"))
		elif plus_f < 0.55:
			tenue.append(Ondins.T("tablier_sur_longue" if ancien else "tablier", Ondins.E_ECRU, "lin"))
		elif plus_f < 0.75:
			tenue.append(Ondins.T("ceinture_ample", Ondins.E_CUIR, "cuir"))
	else:
		coif = ["court", "boucles", "queue", "long_b", "court"][r.randi() % 5] if not ancien else ["chauve_couronne", "court"][r.randi() % 2]
		if r.randf() < (0.6 if ancien else 0.35):
			barbe = ["barbe_courte", "barbe_longue"][r.randi() % 2]
		var haut_h: Array = HAUTS[r.randi() % HAUTS.size()]
		tenue.append(Ondins.T(["chemise_courte", "chemise_longue"][r.randi() % 2], haut_h, "lin"))
		tenue.append(Ondins.T("pantalon", _autre(BAS, haut_h, r)))
		tenue.append(Ondins.T(["bottes", "bottes_hautes", "chaussures"][r.randi() % 3], Ondins.E_CUIR if r.randf() < 0.75 else Ondins.E_CIRE, "cuir"))
		var plus_h: float = r.randf()
		if plus_h < 0.3:
			tenue.append(Ondins.T("gilet", e2, "cuir"))
		elif plus_h < 0.5:
			tenue.append(Ondins.T("veste", e2, "laine"))
		elif plus_h < 0.65:
			tenue.append({"v": "ch_bonnet", "c": e2, "tissu": "laine"})
	var costume: Dictionary = {"cheveux": ch, "coiffure": coif, "yeux": yeux[r.randi() % yeux.size()], "tenue": tenue}
	if barbe != "":
		costume["barbe"] = barbe
	if ancien:
		costume["age"] = r.randf_range(0.78, 0.9)
	var noms: Array = NOMS_F if femme else NOMS_H
	var nm: String = str(noms[r.randi() % noms.size()])
	if ancien:
		nm = (["Grand-mère ", "Mère "] if femme else ["Vieux ", "Père "])[r.randi() % 2] + nm
	var d: Dictionary = {"id": "ondin_m271_%d" % absi(hash(graine + corps)), "corps": corps, "nom": nm, "titre": "", "teinte": teintes[r.randi() % teintes.size()],
		"ondin": {"nageoires": nag[r.randi() % nag.size()], "forme": ["eventail", "pointe"][r.randi() % 2], "taille_nageoires": r.randf_range(0.8, 1.1)},
		"costume": costume, "humeur_base": r.randf_range(0.45, 0.8)}
	var p: Dictionary = Ondins.complete(d)
	p["classe"] = "lumen"
	return p


## Une couleur de la liste, autre que « pas_celle ».
static func _autre(liste: Array, pas_celle: Array, r: RandomNumberGenerator) -> Array:
	var ok: Array = liste.filter(func(c): return c != pas_celle)
	return ok[r.randi() % ok.size()]


# =================================================================== l'habillage

## Après l'habillage ordinaire : la trappe à la mer, dans un coin du plancher (loin de la porte).
static func habiller(M) -> void:
	if not bool(M.cur.get("marea", false)):
		return
	var R = M.R
	var hw: float = R.W * 0.5
	var hd: float = R.D * 0.5
	var coins: Array = [[-hw + 0.75, -hd + 0.75], [hw - 0.75, -hd + 0.75], [-hw + 0.75, 0.0], [hw - 0.75, 0.0], [-hw + 0.75, hd - 1.6], [hw - 0.75, hd - 1.6]]
	var inv: Transform3D = R.xf0.affine_inverse()
	var loin: Array = []
	for f in M.people:
		if is_instance_valid(f) and f.get("npc") != null and is_instance_valid(f.npc):
			loin.append(inv * (f.npc.global_position as Vector3))
	for it in M._its:
		loin.append(inv * (it["pos"] as Vector3))
	var debut: int = variante(M.cur, coins.size())
	for k in range(coins.size()):
		var c: Array = coins[(debut + k) % coins.size()]
		var x: float = float(c[0])
		var z: float = float(c[1])
		if absf(x - R.door_x) < 1.4 and z > hd - 2.0:
			continue
		if not R.is_free(x, z, 1.2, 1.2):
			continue
		var ok: bool = true
		for q in loin:
			if Vector2((q as Vector3).x - x, (q as Vector3).z - z).length() < 1.1:
				ok = false
				break
		if not ok:
			continue
		R.reserve(x, z, 1.2, 1.2)
		_trappe(M, R, x, z)
		return


static func _trappe(M, R, x: float, z: float) -> void:
	if not R.kit.mats.has("mer_trappe"):
		var eau: StandardMaterial3D = R._col(Color(0.06, 0.3, 0.33), 0.04, 0.0)
		eau.emission_enabled = true
		eau.emission = Color(0.04, 0.2, 0.22)
		eau.emission_energy_multiplier = 0.6
		R._put("mer_trappe", eau)
		R._put("mer_fond", R._col(Color(0.01, 0.05, 0.07), 0.9))
	var o: float = 0.78
	# l'eau, en bas ; le noir du dessous du plancher autour (l'épaisseur des planches)
	R.kit.box(R.L(x, 0.004, z), Vector3(o, 0.006, o), "mer_trappe", 1.0, 4)
	for s in [-1.0, 1.0]:
		R.kit.box(R.L(x + s * (o * 0.5 + 0.05), 0.03, z), Vector3(0.1, 0.06, o + 0.2), "bois_sombre", 1.0)
		R.kit.box(R.L(x, 0.03, z + s * (o * 0.5 + 0.05)), Vector3(o, 0.06, 0.1), "bois_sombre", 1.0)
	# le panneau, ouvert contre le mur (relevé sur ses charnières)
	var cote: float = -1.0 if z < 0.0 else 1.0
	var pan: Transform3D = R.L(x, 0.06 + o * 0.5 * 0.94, z + cote * (o * 0.5 + 0.14)) * Transform3D(Basis(Vector3.RIGHT, cote * 0.35), Vector3.ZERO)
	R.kit.box(pan, Vector3(o, o, 0.05), "bois", 1.0)
	for b in [-0.25, 0.25]:
		R.kit.box(pan * Transform3D(Basis(), Vector3(0, b, -cote * 0.03)), Vector3(o * 0.9, 0.08, 0.02), "bois_sombre", 1.0)
	R.kit.box(pan * Transform3D(Basis(), Vector3(0, -o * 0.35, -cote * 0.045)), Vector3(0.12, 0.03, 0.03), "fer", 1.0)
	# l'échelle qui descend dans l'eau (les deux montants, les barreaux)
	for sx in [-0.2, 0.2]:
		R.kit.box(R.L(x + sx, 0.25, z - cote * 0.3), Vector3(0.04, 0.5, 0.04), "bois_sombre", 1.0)
	R.kit.box(R.L(x, 0.4, z - cote * 0.3), Vector3(0.44, 0.03, 0.03), "bois_sombre", 1.0)
	# un seau et une épuisette, à côté
	R.kit.cyl(R.L(x + 0.55 * (1.0 if x < 0.0 else -1.0), 0.0, z - cote * 0.5), 0.12, 0.15, 0.26, "metal", 10)
	var pos: Vector3 = R.P(x, 0.0, z)
	M.act(pos, "E : regarder par la trappe", func() -> void:
		var st: Dictionary = M.state()
		var n: int = int(st.get("trappe", 0))
		st["trappe"] = n + 1
		M.say(str(TRAPPE[(variante(M.cur, TRAPPE.size()) + n) % TRAPPE.size()]), 6.0)
		# la première fois : un coquillage coincé sur un barreau de l'échelle
		if n == 0:
			M.give([["coquillage", 1]], "Sur un barreau de l'échelle, un coquillage :")
	, 1.2)
