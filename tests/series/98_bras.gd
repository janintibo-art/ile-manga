## Le grand contrôle des bugs visuels, V179 : les bras des personnages. Les poses construites (bras
## croisés, assis, en colère, les mains dans le dos, au comptoir…) s'écrivaient en angles qui, sur ce
## squelette (au repos les bras en A, l'avant-bras qui part en dehors), envoyaient les bras sur les côtés :
## les bras croisés de Clovis au moulin étaient des bras levés, paumes au ciel. Elles posent maintenant le
## poignet à un endroit du corps (hero_v28._main) ou les bras par directions (hero_v28._bras).
## Un habitant (trois corps : un homme, une femme, un garçon) prend chaque pose ; on regarde où sont ses
## coudes et ses poignets, dans le repère de son corps, en longueurs de haut du bras (L) :
##   - les bras croisés : chaque poignet de l'autre côté de la poitrine, devant elle, entre la taille et
##     les épaules ;
##   - assis : les mains au-dessus des cuisses ;
##   - en colère : les poings sur les hanches ; les mains dans le dos : derrière le dos ;
##   - applaudir : les mains l'une contre l'autre, devant soi ; au comptoir : devant soi, sous les épaules ;
##   - aucune pose (toutes celles des habitants) n'a plus le défaut d'avant : le coude pendant le long du
##     corps, la main remontée au-dessus du coude et partie en dehors.
const NOM := "bras179"
const Fig98 = preload("res://scripts/pnj/figurant_v81.gd")
const Gens98 = preload("res://scripts/pnj/maisons_habitants_v81.gd")
const POSES98 := ["debout", "bras_croises", "colere", "rire", "comptoir", "mains_dos", "applaudir", "pointer",
	"peindre", "bricoler", "cuisiner", "danse", "violon", "cache", "mime", "boire", "guitare_bo",
	"basse_bo", "leviter", "mediter", "forger", "jardiner", "enseigner", "observer", "holo", "crier", "moudre",
	"prier", "chanter", "assis", "manger", "rire_assis", "tricot", "bain", "lire", "guitare",
	"dormir_assis"]


## Les os du corps (dans le repère du squelette : X vers sa gauche, Y vers le haut, Z vers l'avant).
func _os98(sk: Skeleton3D, nom: String) -> Vector3:
	return sk.get_bone_global_pose(sk.find_bone(nom)).origin


func _serie() -> void:
	var lieu := Node3D.new()
	lieu.name = "Bras98"
	add_child(lieu)
	lieu.global_position = _pos() + Vector3(0, 0, 4)
	for corps in ["montjoie:0", "montjoie:1", "montjoie:4"]:
		var p: Dictionary = Gens98.profile("f81_%s_%d" % [str(corps).get_slice(":", 0), int(str(corps).get_slice(":", 1))])
		var gens: Array = []
		for k in POSES98.size():
			var f: Node = Fig98.spawn(lieu, self, p.duplicate(true), lieu.global_position + Vector3(k * 2.5 - 40.0, 0, 0), Vector3(0, 0, 1), str(POSES98[k]))
			f.follow = false
			f.lines = []
			gens.append(f)
		await _att(1.6)
		var defaut: Array = []
		for k in POSES98.size():
			var pose: String = str(POSES98[k])
			var sk: Skeleton3D = gens[k].npc.get("skel")
			if not _note(sk != null and sk.find_bone("LeftHand") >= 0, "%s %s : le squelette" % [corps, pose]):
				continue
			var l: float = (sk.get_bone_rest(sk.find_bone("LeftForeArm")).origin).length()
			var m: Dictionary = {}
			for c in ["Left", "Right"]:
				m[c + "S"] = _os98(sk, c + "Arm")
				m[c + "E"] = _os98(sk, c + "ForeArm")
				m[c + "W"] = _os98(sk, c + "Hand")
			var ch: Vector3 = _os98(sk, "Spine")
			var ve: Vector3 = _os98(sk, "Spine02")
			var hi: Vector3 = _os98(sk, "Hips")
			# le défaut d'avant : le coude le long du corps, la main au-dessus du coude et en dehors
			for c2 in ["Left", "Right"]:
				var s: Vector3 = m[c2 + "S"]
				var e: Vector3 = m[c2 + "E"]
				var w: Vector3 = m[c2 + "W"]
				if e.y < s.y - 0.5 * l and w.y > e.y + 0.4 * l and absf(w.x - ch.x) > absf(e.x - ch.x) + 0.3 * l:
					defaut.append("%s (%s)" % [pose, c2])
			var wl: Vector3 = m["LeftW"]
			var wr: Vector3 = m["RightW"]
			match pose:
				"bras_croises":
					_ok(wl.x < ch.x - 0.1 * l and wr.x > ch.x + 0.1 * l, "%s, bras croisés : chaque main de l'autre côté de la poitrine (%.2f, %.2f L)" % [corps, (wl.x - ch.x) / l, (wr.x - ch.x) / l])
					_ok(wl.z > ch.z + 0.3 * l and wr.z > ch.z + 0.3 * l, "%s, bras croisés : devant la poitrine (%.2f, %.2f L)" % [corps, (wl.z - ch.z) / l, (wr.z - ch.z) / l])
					_ok(wl.y < m["LeftS"].y and wl.y > m["LeftS"].y - 1.3 * l and wr.y < m["RightS"].y and wr.y > m["RightS"].y - 1.3 * l, "%s, bras croisés : entre la taille et les épaules" % corps)
				"assis":
					var ok_a: bool = true
					for c3 in ["Left", "Right"]:
						var cu: Vector3 = _os98(sk, c3 + "UpLeg")
						var w3: Vector3 = m[c3 + "W"]
						ok_a = ok_a and w3.z > cu.z + 0.4 * l and w3.y > cu.y - 0.15 * l and w3.y < cu.y + 0.9 * l and absf(w3.x - cu.x) < 0.5 * l
					_ok(ok_a, "%s, assis : les mains sur les cuisses" % corps)
				"colere":
					var ok_c: bool = absf(wl.y - hi.y) < 0.6 * l and absf(wr.y - hi.y) < 0.6 * l and absf(wl.z - hi.z) < 0.45 * l and absf(wr.z - hi.z) < 0.45 * l
					ok_c = ok_c and wl.x - hi.x > 0.35 * l and hi.x - wr.x > 0.35 * l
					_ok(ok_c, "%s, en colère : les poings sur les hanches (gauche %s L)" % [corps, str(((wl - hi) / l).snapped(Vector3.ONE * 0.01))])
				"mains_dos":
					_ok(wl.z < ve.z - 0.3 * l and wr.z < ve.z - 0.3 * l and absf(wl.x - ve.x) < 0.6 * l and absf(wr.x - ve.x) < 0.6 * l, "%s, les mains dans le dos (%.2f, %.2f L)" % [corps, (wl.z - ve.z) / l, (wr.z - ve.z) / l])
				"applaudir":
					_ok(wl.distance_to(wr) < 0.8 * l and wl.z > ch.z + 0.5 * l, "%s, applaudir : les mains ensemble devant soi (%.2f L)" % [corps, wl.distance_to(wr) / l])
				"comptoir":
					_ok(wl.z > ch.z + 0.5 * l and wr.z > ch.z + 0.5 * l and wl.y < m["LeftS"].y and wr.y < m["RightS"].y, "%s, au comptoir : les avant-bras devant soi" % corps)
		_ok(defaut.is_empty(), "%s : aucune pose n'a le bras pendant et la main levée en dehors (%s)" % [corps, str(defaut)])
		for f2 in gens:
			f2.npc.queue_free()
		await _images(3)
	await _heros98(lieu)
	await _epaules98(lieu)
	lieu.queue_free()


## V244 : l'épaule qui « se coupe » quand on lève le bras (DJ Mistral à l'île de départ). Le skinning
## linéaire écrasait les sommets mélangés buste-bras ; ils passent maintenant par l'os mi-bras (corps_v64 :
## ajouter_demi, demi_poids, Epaules). On lève les deux bras (comme la danse du DJ) et le poing, puis on
## recalcule la peau sur le processeur, avec les poids d'avant et ceux d'aujourd'hui : la distance des
## sommets de l'épaule à l'articulation, rapportée à celle du repos (1 : l'épaule garde son volume).
func _epaules98(lieu: Node3D) -> void:
	var poses244: Dictionary = {
		"bras levés": {"RightArm": Vector3(-172, 0, 6), "LeftArm": Vector3(-172, 0, -6)},
		"poing levé": {"LeftArm": Vector3(-155, 0, -10), "LeftForeArm": Vector3(-30, 0, 0)},
	}
	for corps244 in ["montjoie:0", "montjoie:1", "montjoie:2"]:
		var p244: Dictionary = Gens98.profile("f81_%s_%d" % [str(corps244).get_slice(":", 0), int(str(corps244).get_slice(":", 1))])
		var fig244: Node = Fig98.spawn(lieu, self, p244.duplicate(true), lieu.global_position + Vector3(6, 0, -6), Vector3(0, 0, 1), "debout")
		fig244.follow = false
		fig244.lines = []
		if fig244.npc.has_method("body64_build"):
			fig244.npc.call("body64_build")
		await _images(3)
		var sk244: Skeleton3D = fig244.npc.get("skel")
		if not _note(sk244 != null, "%s : le squelette" % corps244):
			fig244.npc.queue_free()
			continue
		_ok(sk244.find_bone("LeftArmDemi64") >= 0 and sk244.get_bone_parent(sk244.find_bone("LeftArmDemi64")) == sk244.find_bone("LeftShoulder") and sk244.find_bone("RightArmDemi64") >= 0, "%s : les os mi-bras, enfants des clavicules" % corps244)
		var peau244: MeshInstance3D = sk244.get_node_or_null("Corps64_peau") as MeshInstance3D
		if not _note(peau244 != null and peau244.skin != null, "%s : la peau" % corps244):
			fig244.npc.queue_free()
			continue
		var sk_bind244: Skin = peau244.skin
		var noms244: Array = []
		for bi244 in sk_bind244.get_bind_count():
			noms244.append(str(sk_bind244.get_bind_name(bi244)))
		_ok(noms244.has("LeftArmDemi64") and noms244.has("RightArmDemi64"), "%s : la peau est liée aux os mi-bras" % corps244)
		var arr244: Array = peau244.mesh.surface_get_arrays(0)
		var vx244: PackedVector3Array = arr244[Mesh.ARRAY_VERTEX]
		var bo244: PackedInt32Array = arr244[Mesh.ARRAY_BONES]
		var we244: PackedFloat32Array = arr244[Mesh.ARRAY_WEIGHTS]
		var bo_av244: PackedInt32Array = Corps98.base()["b_peau"]
		var we_av244: PackedFloat32Array = Corps98.base()["p_peau"]
		var demi_g244: int = noms244.find("LeftArmDemi64")
		# les sommets de l'épaule gauche (ceux qui passent par le mi-bras) ; les poids gardent leur somme
		var ids244: Array = []
		var somme_ok244: bool = true
		for v244 in vx244.size():
			var s_av244: float = 0.0
			var s_ap244: float = 0.0
			var lie244: bool = false
			for k244 in 4:
				s_av244 += we_av244[v244 * 4 + k244]
				s_ap244 += we244[v244 * 4 + k244]
				if bo244[v244 * 4 + k244] == demi_g244 and we244[v244 * 4 + k244] > 0.0:
					lie244 = true
			if absf(s_av244 - s_ap244) > 0.002:
				somme_ok244 = false
			if lie244:
				ids244.append(v244)
		_ok(somme_ok244, "%s : chaque sommet garde la somme de ses poids" % corps244)
		_ok(ids244.size() > 40, "%s : des sommets de l'épaule passent par le mi-bras (%d)" % [corps244, ids244.size()])
		var an244: AnimationPlayer = fig244.npc.get("anim")
		if an244 != null:
			an244.stop()
			an244.active = false
		fig244.set_process(false)
		fig244.npc.set_process(false)
		fig244.npc.set_physics_process(false)
		for nom244 in poses244:
			_poser98(sk244, poses244[nom244])
			# le modificateur des épaules (Epaules64), appliqué ici à la main : ce qu'il pose pendant
			# l'image n'est pas relu par get_bone_pose
			var ep244: Node = sk244.get_node_or_null("Epaules64")
			if not _note(ep244 != null, "%s : le modificateur des épaules" % corps244):
				continue
			ep244.call("_process_modification_with_delta", 0.0)
			var arm244: int = sk244.find_bone("LeftArm")
			var dm244: int = sk244.find_bone("LeftArmDemi64")
			var r_arm244: float = sk244.get_bone_rest(arm244).basis.get_rotation_quaternion().angle_to(sk244.get_bone_pose_rotation(arm244))
			var r_dm244: float = sk244.get_bone_rest(arm244).basis.get_rotation_quaternion().angle_to(sk244.get_bone_pose_rotation(dm244))
			_ok(absf(r_dm244 - r_arm244 * 0.5) < 0.05, "%s, %s : le mi-bras tourne de la moitié du bras (%.0f° / %.0f°)" % [corps244, nom244, rad_to_deg(r_dm244), rad_to_deg(r_arm244)])
			# l'épaule se hausse avec le bras (plus de creux entre le cou et le bras levé)
			var sh245: int = sk244.find_bone("LeftShoulder")
			var hausse245: float = sk244.get_bone_global_pose(sh245).origin.y - sk244.get_bone_global_rest(sh245).origin.y
			_ok(hausse245 > 2.0 and hausse245 < 4.5, "%s, %s : l'épaule se hausse (%.1f cm)" % [corps244, nom244, hausse245])
			var av244: Array = _volume98(sk244, sk_bind244, vx244, bo_av244, we_av244, ids244, arm244)
			var ap244: Array = _volume98(sk244, sk_bind244, vx244, bo244, we244, ids244, arm244)
			print("EPAULES244 %s %s : avant moy %.2f min %.2f écrasés %d, après moy %.2f min %.2f écrasés %d" % [corps244, nom244, av244[0], av244[1], av244[2], ap244[0], ap244[1], ap244[2]])
			# (la moyenne seule ne départage plus : l'épaule haussée étire aussi les anciens poids)
			_ok(ap244[0] > 0.9 and ap244[0] < 1.25, "%s, %s : l'épaule garde son volume, sans gonfler (%.2f, avant %.2f)" % [corps244, nom244, ap244[0], av244[0]])
			_ok(ap244[2] == 0 and av244[2] > 10 and ap244[1] > 0.5, "%s, %s : plus aucun sommet de l'épaule écrasé de moitié (%d, avant %d ; au plus près %.2f, avant %.2f)" % [corps244, nom244, ap244[2], av244[2], ap244[1], av244[1]])
		_poser98(sk244, {})
		var ep245: Node = sk244.get_node_or_null("Epaules64")
		if ep245 != null:
			ep245.call("_process_modification_with_delta", 0.0)
			var sh246: int = sk244.find_bone("LeftShoulder")
			_ok(absf(sk244.get_bone_global_pose(sh246).origin.y - sk244.get_bone_global_rest(sh246).origin.y) < 0.01, "%s : au repos, l'épaule ne se hausse pas" % corps244)
		fig244.npc.queue_free()
		await _images(1)


const Corps98 = preload("res://scripts/pnj/corps_v64.gd")


## Pose quelques os (angles dans le repère du buste au repos), les autres au repos
func _poser98(sk: Skeleton3D, pose: Dictionary) -> void:
	for b in sk.get_bone_count():
		sk.set_bone_pose_rotation(b, sk.get_bone_rest(b).basis.get_rotation_quaternion())
		sk.set_bone_pose_position(b, sk.get_bone_rest(b).origin)
	for nom in pose:
		var b2: int = sk.find_bone(str(nom))
		if b2 < 0:
			continue
		var rest: Quaternion = sk.get_bone_rest(b2).basis.orthonormalized().get_rotation_quaternion()
		var gp := Quaternion.IDENTITY
		if sk.get_bone_parent(b2) >= 0:
			gp = sk.get_bone_global_rest(sk.get_bone_parent(b2)).basis.orthonormalized().get_rotation_quaternion()
		var r := Quaternion.from_euler((pose[nom] as Vector3) * (PI / 180.0))
		sk.set_bone_pose_rotation(b2, (gp.inverse() * r * gp * rest).normalized())


## La peau calculée sur le processeur (skinning linéaire) : pour les sommets ids, la distance à
## l'articulation du bras posé, rapportée à celle du repos. Renvoie [moyenne, minimum, nombre sous 0,5].
func _volume98(sk: Skeleton3D, skin: Skin, vx: PackedVector3Array, bo: PackedInt32Array, we: PackedFloat32Array, ids: Array, arm: int) -> Array:
	var mats: Array = []
	var rests: Array = []
	for i in skin.get_bind_count():
		var b: int = sk.find_bone(skin.get_bind_name(i))
		mats.append(sk.get_bone_global_pose(b) * skin.get_bind_pose(i))
		rests.append(sk.get_bone_global_rest(b) * skin.get_bind_pose(i))
	var j: Vector3 = sk.get_bone_global_pose(arm).origin
	var j0: Vector3 = sk.get_bone_global_rest(arm).origin
	var tot: float = 0.0
	var mn: float = INF
	var ecr: int = 0
	for v0 in ids:
		var v: int = int(v0)
		var p := Vector3.ZERO
		var p0 := Vector3.ZERO
		for k in 4:
			var w: float = we[v * 4 + k]
			if w <= 0.0:
				continue
			p += ((mats[bo[v * 4 + k]] as Transform3D) * vx[v]) * w
			p0 += ((rests[bo[v * 4 + k]] as Transform3D) * vx[v]) * w
		var r: float = p.distance_to(j) / maxf(0.001, p0.distance_to(j0))
		tot += r
		mn = minf(mn, r)
		if r < 0.5:
			ecr += 1
	return [tot / maxf(1.0, float(ids.size())), mn, ecr]


## V180 : les poses du héros (hero_v28 : sauter, tomber, se recevoir, grimper, se hisser, pousser une
## porte, être touché, parer, les trois coups d'épée, le coup plongeant, pêcher, creuser), sur le héros
## lui-même (hero.glb, la grosse tête, les bras courts) et sur un habitant (un vrai corps : les compagnons,
## les monstres, les habitants touchés jouent ces clips). Avant V180, des bras en croix (touché, saut,
## chute), levés au ciel (parade, escalade), la lame vers le sol à la fin d'un coup.
const CLIPS98 := ["v28/hurt:0.12", "v28/block:0.1", "v28/slash1:0.12", "v28/slash1:0.17", "v28/slash1:0.22", "v28/slash2:0.12",
	"v28/slash2:0.17", "v28/slash2:0.22", "v28/slash3:0.16", "v28/slash3:0.27", "v28/plonge_frappe:0.1", "v28/fall:0", "v28/fall:0.45", "v28/jump:0", "v28/jump:0.4",
	"v28/land:0", "v28/climb:0", "v28/climb:0.55", "v28/mantle:0", "v28/mantle:0.35", "v28/mantle:0.62", "v28/push:0.3",
	"v28/roll:0.155", "v28/peche_tenir:0", "v28/peche_armer:0.35", "v28/peche_lancer:0.16", "v28/creuser:0.55", "v28/creuser:0.85"]


func _heros98(lieu: Node3D) -> void:
	var HL = load("res://scripts/hero_v28.gd")
	var p: Dictionary = Gens98.profile("f81_montjoie_0")
	for qui in ["heros", "habitant"]:
		var defaut: Array = []
		for k in CLIPS98.size():
			var clip: String = str(CLIPS98[k]).get_slice(":", 0)
			var t: float = float(str(CLIPS98[k]).get_slice(":", 1))
			var sk: Skeleton3D = null
			var ap: AnimationPlayer = null
			var corps: Node3D = null
			if qui == "heros":
				corps = (load("res://assets/models/characters/hero.glb") as PackedScene).instantiate()
				lieu.add_child(corps)
				corps.global_position = lieu.global_position + Vector3(0, 0, -6)
				ap = corps.find_child("AnimationPlayer", true, false) as AnimationPlayer
				sk = corps.find_children("*", "Skeleton3D", true, false)[0]
				var lib = HL.new()
				lib.hero = corps
				lib.anim = ap
				lib.skel = sk
				lib._build_animations()
				ap.play(clip, 0.0)
			else:
				var fig: Node = Fig98.spawn(lieu, self, p.duplicate(true), lieu.global_position + Vector3(0, 0, -6), Vector3(0, 0, 1), "debout")
				fig.follow = false
				fig.lines = []
				if fig.npc.has_method("body64_build"):
					fig.npc.call("body64_build")
				await _images(2)
				fig._gest = 9999.0
				fig._play(clip, 0.0)
				sk = fig.npc.get("skel")
				ap = fig.npc.get("anim")
				corps = fig.npc
			await _images(2)
			ap.seek(t, true)
			ap.pause()
			await _images(3)
			if not _note(sk != null and sk.find_bone("RightHand") >= 0, "%s %s : le squelette" % [qui, CLIPS98[k]]):
				corps.queue_free()
				continue
			var l: float = (sk.get_bone_rest(sk.find_bone("LeftForeArm")).origin).length()
			var m: Dictionary = {}
			for c in ["Left", "Right"]:
				m[c + "S"] = _os98(sk, c + "Arm")
				m[c + "E"] = _os98(sk, c + "ForeArm")
				m[c + "W"] = _os98(sk, c + "Hand")
			var ch: Vector3 = _os98(sk, "Spine")
			var hi: Vector3 = _os98(sk, "Hips")
			var lame: Vector3 = sk.get_bone_global_pose(sk.find_bone("RightHand")).basis.orthonormalized().z
			var wl: Vector3 = m["LeftW"]
			var wr: Vector3 = m["RightW"]
			var nom: String = "%s, %s" % [qui, CLIPS98[k]]
			# les bras en croix : les deux poignets loin sur les côtés, à hauteur d'épaules
			if absf(wl.x - ch.x) > 1.6 * l and absf(wr.x - ch.x) > 1.6 * l and absf(wl.y - m["LeftS"].y) < 0.5 * l and absf(wr.y - m["RightS"].y) < 0.5 * l:
				defaut.append(str(CLIPS98[k]))
			match str(CLIPS98[k]):
				"v28/hurt:0.12", "v28/jump:0.4":
					_ok(wl.z > ch.z + 0.5 * l and wr.z > ch.z + 0.5 * l and absf(wl.x - ch.x) < 1.3 * l and absf(wr.x - ch.x) < 1.3 * l, "%s : les mains devant la poitrine" % nom)
				"v28/block:0.1":
					_ok(wl.z > ch.z + 0.6 * l and wr.z > ch.z + 0.6 * l and wr.y > m["RightS"].y - 0.3 * l and absf(wr.x - ch.x) < 1.2 * l, "%s : les avant-bras levés devant le visage" % nom)
					_ok(lame.x > 0.4 and lame.y > 0.1, "%s : l'épée en travers, la pointe en haut à gauche %s" % [nom, str(lame.snapped(Vector3.ONE * 0.01))])
				"v28/slash1:0.12", "v28/slash3:0.16":
					_ok(wr.y > m["RightS"].y + 0.3 * l, "%s : l'épée armée, la main au-dessus de l'épaule" % nom)
				"v28/slash1:0.22":
					_ok(wr.z > hi.z + 0.6 * l and lame.x > 0.5 and absf(lame.y) < 0.5, "%s : le coup droit balaie vers la gauche, la lame à plat %s" % [nom, str(lame.snapped(Vector3.ONE * 0.01))])
				"v28/slash2:0.22":
					_ok(wr.x < ch.x - 0.8 * l and lame.x < -0.5 and absf(lame.y) < 0.5, "%s : le revers balaie vers la droite, la lame à plat %s" % [nom, str(lame.snapped(Vector3.ONE * 0.01))])
				"v28/slash1:0.17", "v28/slash2:0.17":
					# V181 : au milieu du coup, la lame devant soi, à plat (avant : dressée au ciel)
					_ok(wr.z > ch.z + 0.8 * l and lame.z > 0.6 and absf(lame.y) < 0.5, "%s : au milieu du coup, la lame devant soi, à plat %s" % [nom, str(lame.snapped(Vector3.ONE * 0.01))])
				"v28/slash3:0.27":
					# V181 : le coup final finit à hauteur de l'adversaire (avant : la lame plantée vers le sol)
					_ok(wr.z > hi.z + 0.6 * l and wr.y > hi.y and lame.z > 0.6 and absf(lame.y) < 0.5, "%s : le coup de haut en bas finit devant soi, la lame à hauteur de l'adversaire %s" % [nom, str(lame.snapped(Vector3.ONE * 0.01))])
				"v28/climb:0":
					_ok(wl.y > m["LeftS"].y + 0.8 * l and wl.z > m["LeftS"].z + 0.2 * l and wr.z > m["RightS"].z + 0.5 * l, "%s : les mains sur la paroi devant soi, la gauche en haut" % nom)
				"v28/mantle:0":
					_ok(wl.y > m["LeftS"].y + 1.2 * l and wr.y > m["RightS"].y + 1.2 * l, "%s : suspendu, les bras tendus vers le rebord" % nom)
				"v28/land:0", "v28/fall:0":
					_ok(wl.z > m["LeftS"].z + 0.4 * l and wr.z > m["RightS"].z + 0.4 * l, "%s : les mains devant soi" % nom)
				"v28/push:0.3":
					_ok(wr.z > m["RightS"].z + 1.3 * l and absf(wr.y - m["RightS"].y) < 0.6 * l, "%s : le bras droit tendu devant soi, à hauteur d'épaule" % nom)
				"v28/peche_tenir:0":
					_ok(wl.z > m["LeftS"].z + 0.8 * l and wr.z > m["RightS"].z + 0.8 * l and lame.z > 0.4 and lame.y > 0.2, "%s : la canne tenue devant soi, qui monte %s" % [nom, str(lame.snapped(Vector3.ONE * 0.01))])
				"v28/peche_armer:0.35":
					_ok(lame.z < -0.5, "%s : la canne par-dessus l'épaule, vers l'arrière %s" % [nom, str(lame.snapped(Vector3.ONE * 0.01))])
				"v28/creuser:0.55":
					_ok(lame.y < -0.6, "%s : la pelle enfoncée vers le sol %s" % [nom, str(lame.snapped(Vector3.ONE * 0.01))])
			corps.queue_free()
			await _images(1)
		_ok(defaut.is_empty(), "%s : aucune pose n'a les bras en croix (%s)" % [qui, str(defaut)])
