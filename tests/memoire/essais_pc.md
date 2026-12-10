# Les essais sur le PC de l'auteur

## Le cadre (à respecter à la lettre)
- Un seul dossier de travail : `Mondes_de_Travers_controle`, sur le Bureau. Ne rien toucher d'autre.
- Le dossier des journaux du vrai jeu est ouvert **en lecture seulement**.
- Ne rien installer, ne rien télécharger, ne changer aucun réglage du système sans demander.
  Ne pas toucher aux pilotes. Ne jamais demander ni accepter de mot de passe.
- Ne pas prendre la main sur le PC : c'est l'auteur qui double-clique les `.bat`. Ne rien lancer à
  distance sans son accord explicite.
- La copie de contrôle a ses propres sauvegardes (`IleManga_controle`) : les vraies parties ne
  risquent rien.
- Le PC s'éteint le soir (vers 22 h 54) : tout déposer avant.

## Dans le casque
- **Jamais de sonde qui met le jeu en pause ou coupe son traitement.**
- **Jamais de sonde qui change un réglage d'image : dans le casque, on lit, on ne règle pas.**
- Changer le lissage (MSAA) ou la taille de la carte des ombres en cours de partie éteint l'image
  (écran noir) : ces deux réglages se choisissent au lancement (`main._configure_quality`).

## Les lanceurs du dossier de contrôle
- `3_photos.bat` : déballe `maj.zip` s'il existe, lance le jeu en mode écran (1280×720), prend les
  photos de `photos_liste.json`, écrit `journaux\photos.txt` et `photos\<dossier>\mesures.csv`.
- `8_vr.bat` (copie : `outils/8_vr.bat`) : déballe `maj.zip`, lance le jeu pour le casque avec `--render-thread separate`, écrit
  `journaux\vr.txt` (les précédents : `vr_1` à `vr_5`). L'auteur lance Quest Link d'abord.
- `9_site.bat` : le site.
- Un `maj.zip` déballé est rangé dans `journaux\maj_appliquee.zip`.

## L'état du PC (relevé le 8 décembre au soir, V259, tout en lecture)
- **La copie de contrôle** (`jeu`) est en **V241** : le dernier paquet déballé date du 3 décembre (19 h 18).
  Le PC n'a pas répondu du 7 au 8 décembre (V255 à V258). Le 8 décembre au soir, il répond de nouveau :
  le `maj.zip` de la **V259** est déposé (21 h 16) ; il sera déballé au prochain `8_vr.bat`.
- **La dernière partie au casque** : le 3 décembre (`journaux\vr.txt`, 15,9 Mo, déjà lue : « Balade au casque
  du 3 décembre » dans `fluidite.md`). Les cinq d'avant : 1er et 2 décembre (`vr_1` à `vr_5`).
- **Les dernières photos** : le 2 décembre (21 h 06), la liste `photos_liste.json` du PC est celle de
  `outils/photos_ysmara.json` (Ysmara la nuit, pour l'écran du saut V239). **Le site** : le 30 novembre.
- **Le vrai jeu installé** (journaux en lecture seule) : lancé pour la dernière fois le 24 novembre (22 h 54,
  marques de version jusqu'à V195) ; rien d'anormal dans ses deux derniers journaux.
- **Les lanceurs** du dossier de contrôle sont recopiés dans `outils/` (les neuf `.bat` et
  `LISEZMOI_du_PC.txt`) : de quoi refaire le dossier si on le perd. Aucun chemin personnel dedans (`%~dp0`).
- `outils/faire_vr.py` est à jour (les images et les sons des V249 à V255) et ne dépend plus d'un dossier
  d'une ancienne conversation : il fabrique le `project.godot` de la copie de contrôle depuis celui du dépôt
  (nom « VR VNNN (controle) », sauvegardes `IleManga_controle`, la sonde en autoload). Vérifié : il donne
  exactement le paquet V259 déposé.

## Fabriquer un paquet
- Casque : `outils/faire_vr.py NNN` (le jeu à jour, plus la sonde `outils/sonde_vr_ecoute.gd`).
- Photos : `outils/faire_photos.py LISTE.json SORTIE.zip [VR.zip]` (s'appuie sur `tests/outils/photos_pc.py`) ;
  V266 : avec le paquet du casque en troisième, on part de lui (le jeu entier, images et sons compris).
- Un seul `maj.zip` à la fois sur le PC : après un paquet de photos, redéposer celui du casque.

## Les clés d'une liste de photos
Voir l'en-tête de `tests/outils/photos_pc.gd`. Les plus utiles pour la fluidité : `relief` (oui/non),
`lissage` (2 ou 4), `ombres` (2048, 4096, 8192), `recoins` (SSAO), `halo` (glow), `fluidite`,
`fov`, `attente`, `mesure` (secondes de mesure avant la photo).

## Lire une séance de photos
- Le code de sortie -1073741819 à la fermeture est le plantage connu en quittant : sans gravité.
- `SERIE_FINIE photos_pc erreurs []` dans le journal : la séance est complète.
- Sur l'écran 1280×720 les temps sont bien plus bas que dans le casque : ce sont les écarts entre
  deux réglages qui comptent, pas les valeurs.
- Une vue prise depuis une plate-forme ne montre pas ce qu'il y a dessous : pour regarder vers le
  bas, placer l'œil en l'air, au-delà du bord.

## La sonde du casque et son bilan (V239)
- La sonde (`outils/sonde_vr_ecoute.gd`, copiée en `sonde_vr_controle.gd`) écrit une ligne ECOUTE par seconde.
  Depuis la V239, à la demande de l'auteur, elle donne aussi le temps de la carte graphique (les deux yeux), le
  temps de préparation du rendu, le budget du casque et un verdict (« la carte freine », « le processeur
  freine », « dans le temps »). Elle allume la mesure du temps de rendu (une mesure, pas un réglage de l'image)
  et la lit une fois par seconde seulement (lire le rendu fait attendre le jeu).
- Bilan d'une séance : `python3 tests/outils/lire_ecoute.py vr.txt [--csv sortie.csv]` (les chiffres, la part
  du temps où la carte freine, les endroits les plus lourds, les moments de crise).
- Le 2 décembre (avant la mesure de la carte) : 37 images par seconde en médiane pour 72, le processeur à
  4,5 ms par image : la carte graphique est la piste.

## La chasse aux à-coups (V240)
- Chaque image de plus d'une fois et demie le temps du casque (20,8 ms à 72 Hz) a sa ligne ACCOUP : sa durée,
  le travail du processeur de cette image (calculs, physique), la cause (le processeur, la physique, ou ni l'un
  ni l'autre : carte, casque, chargement), les tâches lourdes qui tournaient, l'endroit. Quatre lignes au plus
  par seconde, puis un compte.
- Les tâches lourdes notent leur temps au-delà d'une milliseconde (`pcvr/scripts/lourd_v240.gd`) : sauvegarde
  automatique, veille, cache, allègement du lointain, relief qui cache, sol d'Ysmara, monstres, maisons.
- Lignes MOMENT : notre monde qui s'endort (départ pour Ysmara) et se réveille (retour), avec la durée.
- `lire_ecoute.py` en fait le bilan (causes, tâches, endroits, les pires, les grands moments).
