extends RefCounted
## V240 — Les chronos des tâches lourdes. Quelques tâches du jeu reviennent régulièrement (la sauvegarde
## automatique, la veille, le cache, l'allègement du lointain, le relief qui cache, le sol d'Ysmara, les
## monstres, les maisons). Chacune note ici le temps qu'elle a pris, quand il dépasse une milliseconde.
## La sonde du casque (tests/memoire/outils/sonde_vr_ecoute.gd) lit ces notes : quand une image arrive en
## retard, elle sait quelle tâche tournait à ce moment. Rien d'autre : ces notes ne changent rien au jeu.

const SEUIL_MS := 1.0
const MAX_NOTES := 64

## [nom, ms, numéro de l'image]
static var notes: Array = []
## Les grands moments (le retour d'Ysmara…) : la sonde les écrit dans son journal puis vide la liste.
static var evenements: PackedStringArray = []


static func t0() -> int:
	return Time.get_ticks_usec()


static func note(nom: String, depuis: int) -> void:
	var ms: float = float(Time.get_ticks_usec() - depuis) / 1000.0
	if ms < SEUIL_MS:
		return
	notes.append([nom, ms, Engine.get_process_frames()])
	if notes.size() > MAX_NOTES:
		notes.pop_front()


## Les notes d'une image (et de la précédente : la physique tourne avant les calculs), puis on vide.
static func de_l_image(image: int) -> String:
	# (une tâche passée plusieurs fois — la physique fait parfois deux pas par image — : additionnée)
	var total: Dictionary = {}
	var fois: Dictionary = {}
	for n in notes:
		if int(n[2]) >= image - 1 and int(n[2]) <= image:
			total[n[0]] = float(total.get(n[0], 0.0)) + float(n[1])
			fois[n[0]] = int(fois.get(n[0], 0)) + 1
	var morceaux: PackedStringArray = []
	for k in total:
		morceaux.append(("%s %.1f ms" % [str(k), float(total[k])]) + ((" (x%d)" % int(fois[k])) if int(fois[k]) > 1 else ""))
	return ", ".join(morceaux)


static func signaler(texte: String) -> void:
	evenements.append(texte)
	if evenements.size() > 16:
		evenements.remove_at(0)


static func prendre_evenements() -> PackedStringArray:
	var e: PackedStringArray = evenements.duplicate()
	evenements.clear()
	return e


static func vider() -> void:
	notes.clear()
	evenements.clear()
