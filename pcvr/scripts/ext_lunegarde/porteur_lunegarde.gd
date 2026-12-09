extends RefCounted
## Extension « Lunegarde » : porter le joueur (la cabine de l'Ascenseur, une trottinette, un skate). Chaque
## image, main appelle planete_v222.ride_tick (planete_v222.nous_porte() : vrai), qui appelle Lunegarde ; on
## place alors le joueur nous-mêmes, debout (pas assis comme au volant du Bourlingueur) :
##  - au casque : l'origine XR suit le pied (la tête garde sa hauteur réelle, ses mouvements), le corps VR
##    aussi ; « tourner » fait tourner l'origine avec l'engin (cap_vr : l'écart entre le regard et l'engin) ;
##  - à l'écran : le corps, la racine de la caméra et le héros (debout, l'animation choisie).


static func xr(main: Node) -> bool:
	return main != null and bool(main.get("xr_active"))


## Place le joueur debout à « pied », le héros tourné vers « avant » (et penché comme l'engin : « penche »).
## « anim » : l'animation du héros (écran). « cam_yaw » : la caméra (écran) ou la vue (casque) prend ce cap
## (NAN : on n'y touche pas) ; au casque, « cap_vr » est l'écart gardé entre le regard et l'engin.
static func placer(main: Node, pied: Vector3, avant: Vector3, anim: String, cam_yaw: float = NAN, cap_vr: float = 0.0, penche: Basis = Basis.IDENTITY) -> void:
	avant.y = 0.0
	avant = avant.normalized() if avant.length() > 0.01 else Vector3.FORWARD
	if xr(main):
		var org: Node3D = main.xr_origin
		var cam: Node3D = main.xr_camera
		if not is_nan(cam_yaw):
			org.global_transform = Transform3D(Basis(Vector3.UP, cam_yaw + cap_vr), org.global_position)
		var off: Vector3 = org.global_transform.basis * Vector3(cam.position.x, 0.0, cam.position.z)
		org.global_position = Vector3(pied.x - off.x, pied.y, pied.z - off.z)
		main.vr_body.global_position = pied + Vector3.UP * 0.05
		main.vr_body.velocity = Vector3.ZERO
		return
	main.pc_root.position = pied
	if not is_nan(cam_yaw):
		main.pc_root.rotation.y = cam_yaw
	main.pc_body.global_position = pied + Vector3.UP * 0.05
	main.pc_body.velocity = Vector3.ZERO
	var h: Node = main.get("hero_v28")
	if h == null:
		return
	h.state = "bateau"
	if anim != "" and str(h.get("current_anim")) != anim and h.has_method("_play"):
		h._play(anim, 0.2)
	var modele: Node3D = h.get("hero")
	if modele != null:
		var off: Variant = main.get("hero_mesh_floor_offset_v11")
		var dy: float = float(off) if off != null else 0.0
		modele.global_transform = Transform3D(penche * Basis(Vector3.UP, atan2(avant.x, avant.z)), pied + Vector3.UP * dy)
	h.facing = avant
	if h.has_method("_update_camera"):
		h._update_camera()


## Le joueur reprend pied (le héros se redresse, la marche reprend).
static func lacher(main: Node) -> void:
	if main == null or xr(main):
		return
	var h: Node = main.get("hero_v28")
	if h != null:
		if str(h.get("state")) == "bateau" and h.has_method("leave_ride"):
			h.leave_ride()


## La vue droite au casque (après un engin qui a tourné l'origine).
static func redresser(main: Node) -> void:
	if xr(main) and main.get("xr_origin") != null:
		var org: Node3D = main.xr_origin
		org.rotation = Vector3(0.0, org.rotation.y, 0.0)
