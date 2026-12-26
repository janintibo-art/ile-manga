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

## L'état du PC (relevé le 15 décembre à 20 h 30, pendant la V275, tout en lecture)
- **Rien n'a bougé depuis le 14 au soir** : la copie de contrôle est toujours celle du dernier paquet de photos
  (`VR V272 (controle)`, 22 h 13) ; le `maj.zip` est toujours le paquet du casque V272 (22 h 26), pas déballé ;
  pas de dossier `fonds273` (le paquet de photos des fonds n'a jamais été déposé). `journaux\vr.txt` date
  toujours du 3 décembre ; les journaux du vrai jeu, du 24 novembre.
- **Le soir du 15 décembre** : photos `photos\fonds275` (12 vues : les fonds de Maréa en plongée, deux vues d'une
  chasse du large ; toutes « ok », `SERIE_FINIE photos_pc erreurs []`, 92 s ; 178 « BUG, indexing did not unpair
  geometries from light » seulement en quittant, le plantage connu). Puis le `maj.zip` remis : le paquet du casque
  **V275** (pas encore déballé).
- **Vu sur ces photos (à régler, défaut de la V273)** : sous l'eau, des taches blanches floues et lumineuses
  (1 à 2 m) autour d'une ligne de petits points noirs, près du fond, sur presque toutes les vues. Sans doute les
  bancs autour du plongeur (`vie_ambiante_v202`, poissons `poisson_v55.gdshader`) qui « fleurissent » dans la
  brume et le halo de `mer_v55` (`sous_marin` : brume volumétrique, halo 0,55) — pas prouvé. À faire : une séance
  avec et sans les bancs, avec et sans halo, pour trouver le coupable avant de toucher à quoi que ce soit.
- **Le 16 décembre au soir** : déposé le paquet de photos `photos_soir277.zip` (liste `photos_harpon.json`, dossier
  `soir277` : le tableau du concours, le récif et le large au harpon, et les six vues des taches : normal, sans
  bancs, sans halo, sans brume, sans rien). **Pas encore lancé au 23 décembre** (pas de dossier `photos\soir277`).
  Après la séance : lire les photos, puis remettre le paquet du casque (à refaire pour la dernière version, V278).
- **Le 24 décembre (matin)** : séance `soir277` faite (8 photos). Le tableau du concours, le récif et le large
  (méduse, requin, poissons) vont bien. **Les taches blanches : trouvées** : elles disparaissent sans le halo ;
  agrandies, une ligne de pixels noirs (NaN) sur le sable ; cause : `sqrt(COLOR.r)` du shader du fond, COLOR.r = 0
  sur le sable plat de Maréa. Corrigé en V279. Déposé ensuite `photos_jour279.zip` (dossier `jour279`) pour
  vérifier et voir Lagon-Clair habité ; après : redéposer le paquet du casque `vr279.zip`.
- **Le 24 décembre (après-midi)** : séance `jour279` (7 photos). Lagon-Clair habité : très bien (le Faré à
  10 h, l'étal d'Écaille, la Veillée à 21 h). **Les taches étaient toujours là** : la V279 (le fond) n'était
  pas la cause. Vraie cause : les rayons de soleil (`rayons_v55.gdshader`), reproduite ici puis corrigée en
  V280 ; déposé `photos_jour280.zip` (dossier `jour280`) pour confirmer.
- **Le 25 décembre** : séance `jour280` (3 photos sous l'eau) : **plus aucune tache blanche**, la V280 (les
  rayons de soleil) est confirmée. Déposé ensuite le paquet du casque V280 (`vr280.zip`, avec la sonde) pour une
  balade de mesure de la fluidité (Maréa : Grand-Ponton, Lagon-Clair, sous l'eau ; Ombrelac ; le village).
  Blender : l'état des lieux (`audit_fluidite.py`) dit que les seuls modèles importés lourds ont déjà leur
  version « casque » (V203) ; attendre la balade avant tout chantier.
- **Le 26 décembre** : V281 (le casque simulé). Déposés : `10_casque_simule.bat`, le LISEZMOI.txt à jour, et en
  `maj.zip` le paquet de la tournée `photos_casque281.zip` (dossier `casque281` : 26 vues en casque simulé, avec
  mesures). Le paquet du casque V280 (pas encore utilisé) a été remplacé. Après la tournée : redéposer
  `vr281.zip` (le jeu V281 avec la sonde), pour `10_casque_simule.bat` et `8_vr.bat`. La taille d'image du casque
  n'est pas encore notée (le vrai casque ne l'écrit qu'au premier lancement en V281) : la tournée prend 2064 × 2208.
- **V282 (le prologue de la grande histoire)** : rien de spécial à déposer ; la version se joue telle quelle (la
  quête arrive une douzaine de secondes après le chargement d'une partie). Après la tournée `casque281`, redéposer
  plutôt le paquet du casque de la V282 (`vr282.zip`) que celui de la V281. À voir au PC ou au casque : la soirée
  de la teuf (le robot, les comètes, Mèche de jour et de nuit, sa bulle au casque).
- **V278 (Lagon-Clair)** : à voir au PC ou au casque quand on y passera : les habitants au Faré, le marché, la
  Veillée du soir sous le Faré, le parc à perles et les nasses (les images d'atelier n'ont pas les habitants).

## Relevé du 14 décembre au soir (pendant la V271)
- **La copie de contrôle** (`jeu`) était en **V265** au relevé ; le soir même, les paquets de photos V271 puis V272
  l'ont remplacée (voir plus bas).
- **Le `maj.zip` en attente** : voir « le soir du 14 décembre » plus bas (le paquet du casque V271).
- **Les dernières photos** : le 10 décembre (20 h 22), dossier `photos\catalogue267` (la reprise du catalogue :
  2 vues d'Azur et 74 portraits, tous « ok », `SERIE_FINIE photos_pc erreurs []`, 334 s ; puis le plantage
  connu en quittant). `photos_liste.json` est celle de cette reprise.
- **La dernière partie au casque** : toujours le 3 décembre (`journaux\vr.txt`, 15,9 Mo, déjà lue : « Balade
  au casque du 3 décembre » dans `fluidite.md`). Rien de neuf à lire dans les journaux du casque.
- **Le site** : le 30 novembre (`site.zip`). **Les corps** : `5_corps.bat` passé le 10 décembre (20 h 14), rien à
  copier (« 0 fichier(s) copié(s) »).
- **Le vrai jeu installé** (journaux en lecture seule) : rien de neuf depuis le 24 novembre (22 h 54).
- **Le soir du 14 décembre** : les photos de Maréa V271 (`photos\marea271`, 36 vues et 12 portraits, complètes),
  puis trois séances cheveux et barbes (`photos\poils272`, `poils272b`, `poils272c` : avant / après, V272). Le
  `maj.zip` remis ensuite : le paquet du casque **V272** (22 h 35, pas encore déballé ; la copie de contrôle est
  celle du dernier paquet de photos, V272 « controle »).
- **À faire au prochain branchement** : le paquet de photos des fonds (`photos_fonds.json`, dossier `fonds275`,
  clés `plonge` et `chasse`) pour `3_photos.bat`, puis remettre le paquet du casque (V275). En casque, essayer :
  l'étal d'Hameçon, pêcher du ponton (la pêche dormait sur Maréa jusqu'à la V275), jeter l'ancre au large, la
  traîne, une chasse.
- (Relevé d'avant, le 8 décembre : copie en V241, `maj.zip` V259 déposé ; le PC n'avait pas répondu du 7 au 8.)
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
