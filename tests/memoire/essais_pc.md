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
- `8_vr.bat` : déballe `maj.zip`, lance le jeu pour le casque avec `--render-thread separate`, écrit
  `journaux\vr.txt` (les précédents : `vr_1` à `vr_5`). L'auteur lance Quest Link d'abord.
- `9_site.bat` : le site.
- Un `maj.zip` déballé est rangé dans `journaux\maj_appliquee.zip`.

## Fabriquer un paquet
- Casque : `outils/faire_vr.py NNN` (le jeu à jour, plus la sonde `outils/sonde_vr_ecoute.gd`).
- Photos : `outils/faire_photos.py LISTE.json SORTIE.zip` (s'appuie sur `tests/outils/photos_pc.py`).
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
