extends RefCounted
## V225 : les sensations, choisies au début d'une nouvelle partie (après la version) et dans les Paramètres.
## « Il faut le sentiment de nausée, c'est ce qui est drôle » : au joueur de doser.
##  - douces    : l'horizon reste droit, la tête ne sautille presque pas, les sauts sont courts ;
##  - normales  : l'horizon reste droit, la tête suit les bosses, la pesanteur légère d'Ysmara ;
##  - fortes    : la vue penche à moitié avec le véhicule, l'atterrissage secoue, des sauts plus longs ;
##  - extrêmes  : la vue penche autant que le véhicule, ça secoue fort, des sauts très longs, plus vite.
## Pour l'instant : le Bourlingueur (le 4x4 d'Ysmara). Les autres véhicules suivront.
##
## API (statique) : Sensations.niveau ; Sensations.choisi ; Sensations.choisir("fortes") ;
##   Sensations.p("inclinaison") ; Sensations.libelle() ; Sensations.suivant().

const NIVEAUX := ["douces", "normales", "fortes", "extremes"]
const NOMS := {"douces": "douces", "normales": "normales", "fortes": "fortes", "extremes": "extrêmes"}
const CHOIX := ["Sensations douces  —  l'horizon reste droit, la vue ne bouge presque pas",
	"Sensations normales  —  l'horizon reste droit, on sent les bosses",
	"Sensations fortes  —  la vue penche avec le véhicule, ça secoue",
	"Sensations extrêmes  —  la vue bascule, ça cogne : gare au mal de mer !"]
const FICHIER := "user://sensations_v225.cfg"
## gravite : m/s² (les sauts) ; turbo : m/s ; inclinaison : 0 l'horizon reste droit, 1 la vue penche
## comme le véhicule ; secousse : m (la tête, à l'atterrissage) ; suivi : 0..1, combien la tête suit les
## bosses ; vibre : la force des vibrations des manettes.
const REGLAGES := {
	"douces": {"gravite": 9.0, "turbo": 25.0, "inclinaison": 0.0, "secousse": 0.0, "suivi": 0.25, "vibre": 0.4},
	"normales": {"gravite": 6.5, "turbo": 30.0, "inclinaison": 0.0, "secousse": 0.03, "suivi": 1.0, "vibre": 1.0},
	"fortes": {"gravite": 5.5, "turbo": 33.0, "inclinaison": 0.5, "secousse": 0.08, "suivi": 1.0, "vibre": 1.0},
	"extremes": {"gravite": 4.5, "turbo": 38.0, "inclinaison": 1.0, "secousse": 0.16, "suivi": 1.0, "vibre": 1.0},
}

static var niveau: String = "normales"
static var choisi: bool = false
static var _charge: bool = false


static func charger() -> void:
	_charge = true
	var cf := ConfigFile.new()
	if cf.load(FICHIER) == OK and NIVEAUX.has(str(cf.get_value("sensations", "niveau", ""))):
		niveau = str(cf.get_value("sensations", "niveau", "normales"))
		choisi = true


static func choisir(n: String, garder: bool = true) -> void:
	_charge = true
	if not NIVEAUX.has(n):
		n = "normales"
	niveau = n
	choisi = true
	if garder:
		var cf := ConfigFile.new()
		cf.set_value("sensations", "niveau", n)
		cf.save(FICHIER)


static func p(cle: String) -> float:
	if not _charge:
		charger()
	return float((REGLAGES[niveau] as Dictionary).get(cle, 0.0))


static func suivant() -> String:
	if not _charge:
		charger()
	return NIVEAUX[(NIVEAUX.find(niveau) + 1) % NIVEAUX.size()]


static func libelle() -> String:
	if not _charge:
		charger()
	return "Sensations : " + str(NOMS[niveau])
