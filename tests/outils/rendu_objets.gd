extends SceneTree
## V284 : des planches de contrôle des objets du sac (leurs modèles, chacun mis à la taille de sa case).
## Lancé par rendu_objets.sh. --ids=a,b,c (sinon les objets de objets_modeles_v284.gd).
var f: int = 0
var out: String = "/tmp/rendu_objets"
var ids: Array = []
var page: int = 0
var inv: Node
var cadre: Node3D
const COL := 9
const LIG := 5

func _initialize() -> void:
	inv = load("res://scripts/inventory_v28.gd").new()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--ids="):
			ids = Array(a.substr(6).split(","))
	if ids.is_empty():
		var M := load("res://scripts/objets_modeles_v284.gd")
		for i in inv.ITEMS:
			if M.a(str(i)):
				ids.append(str(i))
	DirAccess.make_dir_recursive_absolute(out)

func _process(_d: float) -> bool:
	f += 1
	if f == 2:
		var we := WorldEnvironment.new()
		var e := Environment.new()
		e.background_mode = Environment.BG_COLOR
		e.background_color = Color(0.36, 0.4, 0.46)
		e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		e.ambient_light_color = Color(0.9, 0.93, 1.0)
		e.ambient_light_energy = 0.55
		e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		we.environment = e
		root.add_child(we)
		var l := DirectionalLight3D.new()
		l.rotation_degrees = Vector3(-48, 35, 0)
		l.light_energy = 1.3
		root.add_child(l)
		var c := Camera3D.new()
		c.projection = Camera3D.PROJECTION_ORTHOGONAL
		c.size = LIG * 1.25
		c.rotation_degrees = Vector3(-34, 0, 0)
		c.position = Vector3(0, 0, 0) + c.basis.z * 30.0
		c.far = 80.0
		root.add_child(c)
	elif f > 2 and (f - 3) % 4 == 0:
		if cadre != null:
			cadre.queue_free()
		if page * COL * LIG >= ids.size():
			quit()
			return false
		cadre = Node3D.new()
		cadre.rotation_degrees = Vector3(-34, 0, 0)
		root.add_child(cadre)
		for k in range(COL * LIG):
			var i: int = page * COL * LIG + k
			if i >= ids.size():
				break
			var p := Vector3((k % COL - (COL - 1) * 0.5) * 1.2, ((LIG - 1) * 0.5 - k / COL) * 1.25, 0)
			var m: Node3D = inv.make_model(ids[i])
			var tour := Node3D.new()
			tour.position = p
			tour.rotation_degrees = Vector3(34, 0, 0)
			cadre.add_child(tour)
			tour.add_child(m)
			m.rotation_degrees.y = 28.0
			var b := AABB()
			var n: int = 0
			for mi in m.find_children("*", "MeshInstance3D", true, false):
				var t := Transform3D.IDENTITY
				var q: Node = mi
				while q != tour:
					t = (q as Node3D).transform * t
					q = q.get_parent()
				var bb: AABB = t * (mi as MeshInstance3D).mesh.get_aabb()
				b = bb if n == 0 else b.merge(bb)
				n += 1
			if n == 0:
				print("VIDE ", ids[i])
				continue
			var s: float = 0.86 / maxf(b.size.length() * 0.72, 0.001)
			m.scale = Vector3.ONE * s
			m.position = -b.get_center() * s
			var la := Label3D.new()
			la.text = "%s  %.0f cm" % [ids[i], maxf(b.size.x, maxf(b.size.y, b.size.z)) * 100.0]
			la.font_size = 30
			la.pixel_size = 0.0042
			la.position = p + Vector3(0, -0.57, 1.5)
			la.outline_size = 8
			cadre.add_child(la)
	elif f > 2 and (f - 3) % 4 == 3:
		root.get_texture().get_image().save_png("%s/objets_%d.png" % [out, page + 1])
		page += 1
	return false
