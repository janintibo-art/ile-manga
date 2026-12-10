# Les règles de travail

## Le jeu
- « Les Mondes de Travers », Godot 4.7.2, un EXE pour l'écran et un EXE pour le casque (Quest 3 par
  Link, RTX 4070, 72 Hz, rendu Forward+).
- Graphismes réalistes ; l'île de départ est paisible ; deux versions : Tout public et Public averti.
- La qualité d'abord. Vêtements moulants possibles sur les adultes, jamais sur les enfants ; rien qui
  implique des enfants ; pas de violence gratuite ; les pigeons restent.
- **Ne jamais modifier** la ligne du joystick VR `(right * stick.x + forward * stick.y)` dans
  `main.gd`, fonction `_move_xr` (ne pas toucher `_move_xr`).

## Une livraison
1. Monter le numéro : `pcvr/project.godot`, ligne 5.
2. `bash tests/outils/analyser.sh <scripts changés>` (seulement des scripts sous `pcvr/`).
3. Chaque série neuve ou changée seule : `python3 tests/lancer.py --seul NN_nom`.
4. La base complète en quatre morceaux (depuis la V247 : une moitié entière dépasse la limite de deux
   heures d'une tâche de fond), en arrière-plan, jamais deux dans la même tâche : 01 à 41, 42 à 63,
   64 à 86, 87 à 99 (les séries sont dans `tests/LISEZMOI.md`). Compter 45, 60, 15 et 25 minutes.
5. `timeout 900 python3 tests/outils/verifier_workflow.py` : doit finir par `FAILS 0`, et seulement
   quand aucun Godot ne tourne.
6. Enregistrer : `git fetch`, `git add -A pcvr www tests site .gitignore docs`,
   `git reset --soft origin/main`, `git commit -F message.txt`.
7. **Compléter ce dossier mémoire** (demande de l'auteur : au fur et à mesure, pas en fin de
   chantier) : `en_cours.md` à chaque version, `pieges.md` à chaque erreur qui a coûté du temps,
   `fluidite.md` à chaque mesure, `essais_pc.md` dès qu'un lanceur ou une règle du PC change.
8. `bash tests/outils/zip_livraison.sh N` puis un aperçu `apercu_vN.jpg`.
9. (Depuis la V265, demande de l'auteur : « mis à jour au fur et à mesure ») Refaire le catalogue avant
   d'enregistrer (étape 6) : `python3 tests/outils/catalogue/faire_catalogue.py` (relit le code, un Godot
   sans écran, une minute ; seulement quand aucun Godot ne tourne) ; écrire dans
   `docs/catalogue/donnees/complements.json` ce que le code ne dit pas (une île neuve, ses quêtes, sa photo) ;
   envoyer `docs/catalogue/Catalogue_des_Mondes_de_Travers.html` à l'auteur s'il a changé. Jamais sur le site
   du jeu (il donne toutes les réponses) : seulement le fichier à télécharger.

Séries qui échouent parfois en groupe et passent seules (acceptable) : 41, 43, 44, 46, 48_ombrelac,
50 à 57, 58_corps, 90, 61_coups_spectacle, 01_demarrage, 31_relief_cache.
Depuis la V236, `95_ysmara_eclats` fait partie de la seconde moitié ; depuis la V237, `95_ysmara_guilde`
aussi (juste après) ; depuis la V238, `95_ysmara_palier` (juste après la Guilde).

## Ce que reçoit l'auteur
- Le zip `ile_manga_pcvr_vN.zip` et l'aperçu (dire honnêtement que c'est un rendu d'atelier ; si rien
  ne change à l'image, reprendre l'aperçu précédent et le dire).
- Une explication courte, en français, fichier par fichier.
- Exactement deux blocs de commande, une commande chacun, sans commentaire :
  `bash ~/memo-depot/mise-a-jour.sh ile_manga_pcvr "<message>"` puis
  `gh run watch -R janintibo-art/ile-manga`.
- Jamais de code à recopier depuis la conversation. L'auteur travaille au téléphone (Termux).
- Si l'envoi échoue après l'enregistrement local : `git -C ~/ile_manga_pcvr push`.

## Pendant le travail
- Un seul Godot à la fois (verrou `/tmp/godot77.lock`) ; jamais deux rendus en file.
- Arrêter un processus par son numéro seulement.
- Pas de `git stash` pendant que des tests tournent ; ne pas modifier les fichiers testés pendant une
  base ; ne jamais modifier un `.sh` qu'une instance attend ou exécute.
- Effacer les séries temporaires `00_tmp*` avant une base. Ne pas envelopper `lancer.py` dans `timeout`.
- Le code d'une série est collé à la fin de `main.gd` : types explicites et noms de variables uniques
  (un suffixe par version, par exemple `xxx235`). `_note` prend deux arguments (sinon `print("NOTE …")`).
  `menu.options` est un `Array[String]`.
- Les tests n'ont pas de carte graphique : les transformations, tampons et boîtes des MultiMesh n'y
  sont pas lisibles.
- Traductions : `pcvr/data/langues/en.json` et `es.json`, clé `textes` (et `motifs` pour les textes à
  trous), écrits avec `json.dumps(d, ensure_ascii=False, indent=1)` et le saut de ligne final d'origine.
  Depuis la V237 : `python3 tests/outils/textes_neufs.py scripts… > fr.json`, deux listes alignées, puis
  `python3 tests/outils/textes_fusion.py fr.json en.json es.json`.
- Tout réglage d'image se décide avec l'auteur : montrer avec et sans, mesurer, puis demander.
