# Où on en est

*Mis à jour le 28 décembre 2026 : V285 : les lampes lointaines éteintes par défaut au casque, chacun assis à sa hauteur, les maisons passées une par une (`docs/V285_SIEGES_ET_LAMPES.md`). V284 : le grand check-up demandé par l'auteur (`docs/V284_CHECKUP.md` : 176 objets sans modèle, six bruitages absents, la veille éveillée sur Ysmara et Maréa, le port de Cliquetis, 58 sièges, 1 810 textes traduits). La grande histoire en est au chapitre 1 (V283) ; prochain : « Les cristaux qui se souviennent » (l'Atlantide, le Cœur-de-Pierre, Astralys). Au PC (libre) : la tournée du casque simulé, avec la V284, attend en maj.zip (dossier `casque281`) ; ensuite redéposer le paquet du casque (celui de la V285). Ensuite : les autres villages de Maréa.*

## Les dernières versions
| Version | Contenu |
|---|---|
| V227 | Grouillebourg, des intérieurs sur Ysmara, Pogo |
| V228 | la distance d'affichage des nappes (herbes, arbres) |
| V229 | le rover en casque, le retour d'Ysmara en mode testeur |
| V230 | les boîtes du cache gardées en mémoire, les lignes du menu en casque |
| V231 | le mode « priorité fluidité » |
| V232 | le relief qui cache |
| V233 | la priorité fluidité choisie au lancement (plus d'écran noir) |
| V234 | la première minute plus douce, l'outil de photos mesure relief, lissage, ombres |
| V235 | Astralys et la soucoupe moins blanches, les massifs de glace d'Ysmara, le menu rangé et habillé, le mode testeur sans « Continuer » et à panneau fixe, le bouton menu qui referme, ce dossier |
| V236 | Vertige, la ville des Éclats (le peuple des aventuriers), dans les récifs du vide : quinze habitants, la halle de la Guilde des Sondeurs, le Grand Treuil, la quête d'Opale |
| V237 | la Guilde des Sondeurs : l'inscription (carte de Sondeur, les Cordes), la cordée de deux ou trois Sondeurs armés (sept rôles), l'épreuve du nid d'araignées, le réveil à Vertige |
| V238 | le Premier Palier du Gouffre (le premier donjon : la Corniche, la Galerie des Lampes, la Porte des Échos, le Pont, la Sentinelle, la plaque), les monstres d'Ysmara enfin éveillés |
| V239 | dans le casque : l'ombrage des recoins coupé en « optimisée » et « priorité fluidité » (choix de l'auteur, au lancement) ; l'affiche dans l'écran de chargement, dans une salle sombre ; une vraie vue d'Ysmara la nuit dans l'éclair du saut ; l'outil photo va sur Ysmara |
| V240 | dans le casque, le souffle revient (avant : une fois à bout, plus jamais de course) ; la chasse aux à-coups : chaque image en retard notée par la sonde avec sa cause et les tâches lourdes qui tournaient (`pcvr/scripts/lourd_v240.gd`), la durée de l'endormissement et du réveil de notre monde |
| V241 | les sons, premier lot : les cris des bêtes (calculés avant, des notes trop pures) refaits avec une vraie voix ; l'atelier des sons (`tests/outils/sons/`) ; les enregistrements (pas, coups, objets) gardés |
| V242 | retours de la balade au casque : les armes ne s'empilent plus dans la main, le menu passe devant le décor, les yeux à 80 cm au-dessus du siège du rover, la mer jusqu'à 12 km (fin des « rectangles »), le message « sans parachute » au bord des îles flottantes, l'allègement du lointain signale ses étapes de plus de 50 ms |
| V243 | l'Île Foraine : trois trains dans le Grand Frisson (au plus 44 s d'attente), neuf forains costumés en gens des cavernes (Rocco, Ida, Brutus, Nina, Obsidienne, Coralie, Ambre, Grégoire, Jojo) |
| V244 | les épaules ne se coupent plus quand on lève le bras : os « mi-bras » (corps_v64 : ajouter_demi, demi_poids, Epaules), pour tous les vrais corps |
| V245 | château d'Ombrelac v19 (passages secrets), v20 (quête des Fondateurs), v21 (prendre, éteindre, ouvrir) ; l'épaule se hausse avec le bras (plus de creux à côté du cou) |
| V246 | les six stands de l'allée de l'Île Foraine (stands_v246) : trois jeux à tickets, le Comptoir des lots, la grillade, les douceurs ; six forains de plus ; textes de l'île traduits |
| V247 | prendre, porter, poser, lancer, casser les petits objets (prises_v247) : maisons et boutiques (maisons_pieces_v81.prise), vingt objets sur l'île de départ ; les habitants réagissent ; tout revient à l'aube |
| V248 | le grand check-up (`docs/V248_CHECKUP.md`, `tests/memoire/regles_fluidite.md`) : un outil qui passe tout le jeu en revue (`audit_regles.py`) et une série qui garde les règles (`31_regles`) ; le relief qui cache troué aussi par ce qui arrive sous terre après sa pose ; un objet sans forme revu une fois par minute tant qu'il vit ; les lampes enfermées (sous terre, sous la mer : 325) s'effacent avec la distance ; les 599 à l'air libre attendent le choix de l'auteur (Paramètres > Image > « Lampes lointaines : allumées / éteintes », allumées par défaut : À LUI DEMANDER après une balade de nuit), les particules ont une portée, les paliers de loin pour ce qui est posé après le chargement (les Racines), Forgefer n'est plus dessiné du dehors, 115 objets oubliés au point zéro du monde replacés, les géants visibles à 850 m au lieu de 250 ; trois défauts anciens trouvés et corrigés : la pelle sur Al Dente (la quête de la Râpe d'Or était bloquée), les cinq fleurs de braise (la quête des Jardins de Cendre aussi), les traces de Sombreval ; V247 : les meubles mobiles gardent leurs objets (la pièce en apesanteur), les pots de confiture des caves se prennent, « le plus proche gagne » entre prendre, ramasser et la porte ; la série `40_tresors` |
| V249 | les boutiques de Néopolis en relief (`docs/V249_BOUTIQUES.md`) : 887 boutiques, 26 métiers, 90 enseignes ; la devanture en relief, ce qui dit le métier dehors, la boutique en profondeur derrière la vitre (`vitrine_v249`), ses heures ; les portes, les passants, les bancs respectés |
| V250 | on entre dans les 887 boutiques de Néopolis (`docs/V250_BOUTIQUES_DEDANS.md`) : bâties à leur vraie place derrière la vitrine (la vraie rue au travers), 26 métiers meublés comme leur vitrine, le vendeur (parler, acheter, vendre, services), manger et boire assis, les clients qui entrent et sortent par la porte, les passants dehors qui entrent et sortent ; 17 objets neufs ; textes traduits |
| V252 | le quartier de la Glacière à Pogo-les-Glaces (`docs/V252_GLACIERE.md`) : la Porte des Tailleurs dans le rempart, la Rue des Tailleurs et quinze maisons de briques de glace (on entre partout : huit maisons, quatre boutiques, trois réserves), la Patinoire du Dégel (on y patine), la Place de la Glacière, les sculptures de Névé, la cour de la Taillerie, la Glacière (grille prise dans la glace, un Grelottin qui guette), huit Givrés de plus, trois objets neufs, le rire des Grelottins |
| V254 | la Glacière, deuxième étage (`docs/V254_GLACIERE_ETAGE2.md`, `planete_v222/glaciere_etage2.gd`, `monstre_v254.gd`) : le pot de braise du Dégel (Fondue, 12 pièces) fait fondre le bouchon ; cinq salles seize mètres plus bas ; deux énigmes de glace qui glisse (le Lac Gelé, 8 poussées ; la Salle des Miroirs, 21) ; quatre Grelottins ; Gros-Grelot (boules, sauts, renforts ; vaincu, il boude et rend tout : un cœur, le titre « Ami des Grelottins », sa couronne de cuillères) ; le passage des Grelottins ; sons `bloc_glisse`, `grelot`, `gros_grelot_…` |
| V255 | les aiguilles de glace de la banquise d'Ysmara se brisent (`docs/V255_AIGUILLES.md`, `planete_v222/aiguilles_v255.gd`, `decor.gd`, `rover.gd`) : assez vite (24 à 41 km/h selon leur taille), le Bourlingueur les brise (une souche reste, 14 gros morceaux et 28 petits volent, retombent, fondent ; il ralentit un peu) ; trop lent, elles l'arrêtent (ça craque) ; brisées pour toute la partie ; sons `aiguille_brise`, `aiguille_chute` |
| V256 | le château d'Ombrelac v23 (`ext_chateau/enigmes_ombrelac.gd`, lignes ajoutées dans `ombrelac.gd`, `quetes_ombrelac.gd`, `48_ombrelac.gd`, `docs/EXT_CHATEAU_OMBRELAC.md`) : les Sept Énigmes de l'Étoile, résolues avec les sorts du jeu, quête de Dame Sortelame. Photos d'Ysmara envoyées à l'auteur, numérotées 1 à 25 : 1 cratere, 2 jungle, 3 desert, 4 desert_canyon, 5 banquise, 6 banquise_pres, 7 recifs, 8 bord, 9 haut, 10 vaisseau, 11 rover, 12 voyage_arrivee, 13 mycelia, 14 mycelia_place, 15 mycelia_haut, 16 pogo, 17 pogo_place, 18 pogo_nuit, 19 glaciere_haut, 20 glaciere_rue, 21 glaciere_place, 22 grouille_gueule, 23 grouille_place, 24 vertige_haut, 25 vertige_place (vues de `tests/outils/rendu_planete.gd`, 1280x720) Et le sol d'Ysmara plus calme (`sol.gdshader`, `calme = 1.0`) : l'auteur trouvait la mousse violette et les récifs « un peu fouillis » (photos 7, 8, 14, 15) ; montré en A/B/C (`CALMES=0,0.5,1 bash tests/outils/rendu_planete.sh DOSSIER vues`), il a choisi C pour la mousse ; pas de réponse pour les récifs : C aussi, dit à l'auteur. |
| V257 | Haute-Gelée, l'île du royaume des Blobs (`docs/V257_HAUTE_GELEE.md`, `planete_v222/ile_blobs.gd`, `planete_v222/blobs.gd`, `pnj/pnj_blob_v257.gd`, `pnj/blobs_habitants_v257.gd`) : l'île à 430 m au-dessus du cratère, la place et la fontaine, trois cascades, douze maisons en goutte, quatre boutiques, le palais fermé, le cercle de lumière (au cratère, marche dès le début pour l'instant), douze Dignitaires sans squelette ; série `95_ysmara_blobs` |
| V258 | le palais du roi Gloup XIV et la salle des Anciens (`docs/V258_PALAIS_ANCIENS.md`, `planete_v222/palais_v258.gd`, `planete_v222/ancien_v258.gd`, `blobs.gd`, `ile_blobs.gd`, fiche « gloup ») : la quête du plateau (Dame Pectine, la petite table devant sa porte ; la grille laisse passer le plateau ; le roi le mange : 40 pièces, deux gâteaux de lune), la grille et la grande porte s'ouvrent, la rotonde du trône, douze chapeaux (le chapeau de pierre ouvre la trappe derrière le trône), la salle des Anciens 30 m sous le palais (le Grand Œil, quatre miroirs qui montrent leur ville, cinq Anciens) ; corrigé : « repêché » hors d'une maison de l'île, « parler à Son » ; série `95_ysmara_palais` |
| V259 | les quatre yeux de pierre et le secret des Blobs (`docs/V259_YEUX_SECRET.md`, `planete_v222/oeil_ancien_v259.gd`, `blobs.gd`, les habitants des quatre villes) : le cercle du cratère caché (une vieille partie le garde), un œil par ville (Mycélia : entre deux racines ; Pogo : derrière le Petit Soleil ; Grouillebourg : place du Grand Chaudron ; Vertige : au pied du Fanal), le rayon vers l'île, le compte ; l'Aïeul Agaragar dit le secret (200 pièces, trois perles) ; les miroirs deviennent des portes, les yeux des chemins ; le château d'Ombrelac traduit (1 454 textes) ; série `95_ysmara_yeux` |
| V260 | rien ne change dans le jeu : la mémoire du projet mise à jour depuis le PC rebranché (`essais_pc.md` : l'état du PC le 8 décembre ; les neuf lanceurs `.bat` recopiés dans `outils/` ; `outils/faire_vr.py` à jour et autonome) |
| V261 | la capitale des Blobs (`docs/V261_CAPITALE.md`, `planete_v222/quartiers_v261.gd`, `pnj/blobs_capitale_v261.gd`, `ile_blobs.gd`) : trois îles-quartiers (les Bulles et leur fontaine à bulles, le Marché et la Halle de la Gelée, les Artisans et la Grande Louche), trois ponts en arc avec arches et avenues, dix-huit maisons où l'on entre, trois ateliers, six étals ; dix-huit habitants (31 Blobs) ; le sol de l'île suit le bord (secteurs) ; trois objets (gelée royale, bonbon de nuage, bulle-souvenir) ; 262 textes traduits ; série `95_ysmara_capitale` |
| V262 | les monuments de Haute-Gelée (`docs/V262_MONUMENTS.md`, `planete_v222/monuments_v262.gd`, `pnj/blobs_monuments_v262.gd`) : l'avenue des Processions (14 rois d'or, l'Arche des Quatorze), l'Opéra de la Gelée (loges, scène, lustre de gelée ; Dame Praline chante de 20 h à 22 h), le musée de la dynastie (14 portraits, 4 vitrines, la Grande Toile), l'Académie royale (bibliothèque, salle de cours) et son observatoire (une rampe en spirale qu'on monte à pied, la grande lunette) ; 4 habitants (35 Blobs) ; 2 curiosités ; 147 textes traduits ; série `95_ysmara_monuments` ; `95_ysmara` : la distance « notre monde s'éloigne » se prend au saut |
| V263 | la cour et les fêtes de Haute-Gelée (`docs/V263_COUR_FETES.md`, `planete_v222/cour_v263.gd`, `pnj/blobs_cour_v263.gd`) : la relève de la garde à 10 h et 16 h (le Corps de garde, 12 gardes, la cérémonie devant la grille), la grande fête de 22 h à 3 h (le kiosque, la fanfare, les lampions, les feux, 18 danseurs), l'audience du roi de 15 h à 17 h (l'Ordre de la Goutte), le Jardin des Jeux (trampoline de gelée, course de rebonds, record gardé) ; Berlingot (36 Blobs) ; 2 curiosités ; 56 textes traduits ; série `95_ysmara_cour` |
| V264 | le royaume qui rayonne (`docs/V264_ROYAUME.md`, `planete_v222/port_v264.gd`, `pnj/blobs_port_v264.gd`) : le Port des Nuages (six passerelles, la capitainerie et son phare, l'entrepôt, la grue, le tableau des départs ; fermé sous les ronces de nuage), la quête du pot sans étiquette (Chantilly → l'Aïeul Agaragar → la page arrachée → le roi à l'audience → le port rouvre), les bulles volantes (vers Pogo, Mycélia, Lunegarde, Grouillebourg, Vertige, et le Grand Tour), l'allée des Ambassades (quatre ambassadeurs, chacun de son peuple, qui vendent et achètent) ; **Lunegarde v1 à v3** intégrée (`docs/EXT_LUNEGARDE.md`, série `96_lunegarde` ; ses textes pas encore traduits) ; 121 textes traduits ; série `95_ysmara_port` |
| V285 | **la suite du check-up** (`docs/V285_SIEGES_ET_LAMPES.md`) : `portee_v192.passer_au_casque`, `pnj/assises_dessus_v285.gd` + `assises_v181._hauteur`, `neo/boutiques_metiers_v250._a_louer` ; outil : `audit_dehors.py --dessus` |
| V284 | **le grand check-up** (`docs/V284_CHECKUP.md`) : `objets_modeles_v284.gd` (les 176 objets sans modèle), `sfx_v50.gd` `ALIAS` (porte, enclume, page, pop, clic, installe), `planete.gd` `ENDORMIS_AUSSI` sans la veille, le port de Cliquetis à sa hauteur, le dragon de Ferraille, `assises_table_v181.gd` (58 sièges), en/es + 1 810 textes ; outils : `rendu_objets.sh`, `audit_dehors.py --choix / --noms` |
| V283 | **la grande histoire, chapitre 1 : « Les pannes de Port-Azur »** (`docs/V283_PANNES_DE_PORT_AZUR.md`) : `histoire/chapitre1_v283.gd` (quête `histoire_ch1`, les douze réverbères `VOLES` : lumière coupée, coque sombre, autocollant ; la porte, `monter` / `descendre`, le ciel qui s'accélère `_ciel`, `_pile`) ; `histoire/garde_phare_v283.gd` (la garde : 8 Ramasseurs, le grand collecteur et son bocal, l'éclat ; `tirer`, `vise`, `vr_tick`) ; `port_azur_v56.gd` (la galerie `galerie(angle, r, dy)`, la lentille de Fresnel, la porte et ses marches, les faisceaux doux et à l'endroit, `phare_force`) ; `collecteur_v282` (`echelle`, `boire`, `tomber`, `casser_bocal`, traînes d'un seul tenant) ; `meche_v282` (`etincelle`, `monocle`) ; shaders `faisceau_phare_v283`, `filet_lumiere_v283` ; objet `registre_lueurs` ; F8 « La grande histoire » (`histoire_v282.testeur`) ; 122 textes ; série `98_trame_chapitre1` |
| V282 | **la grande histoire, le prologue** (`docs/TRAME_FIL_DES_LUMIERES.md`, `docs/V282_PROLOGUE.md`) : `histoire_v282.gd` (l'état sauvé « histoire », le démarrage tout seul, la scène de la panne en événements datés, la poursuite sur `ROUTE`, l'étincelle, le résumé `recap`, les `cibles` de la carte, les `trouvailles` prologue_teuf / prologue_robot / meche) ; `histoire/meche_v282.gd` (Mèche : `shaders/meche_v282.gdshader`, halo, yeux, bulle à taille constante, remarques) ; `histoire/collecteur_v282.gd` (le robot, ses comètes) ; quête `histoire_prologue` en tête de QUETES (sorte « Grande histoire », ❂) ; `teuf_v57` (eteints/piste/silence/ralenti/stupeur/panne_v282) ; objet `etiquette_lueurs` ; `_commun.gd` coupe le démarrage ; série `98_trame_prologue` |
| V281 | **le casque simulé** (`docs/V281_CASQUE_SIMULE.md`) : `casque_simule_v281.gd` (`--casque-simule` : deux yeux à la taille du casque, notée par `main._init_native_xr` dans `user://casque_reel.cfg`, réglages du casque, rendu fovéal) ; `main.demarrer_casque_simule_v281` ; `vr_fluidite_v199._vr()` ; la sonde additionne les deux yeux ; `photos_pc.gd` "casque": true ; `10_casque_simule.bat` ; série `97_casque_simule` |
| V280 | **les taches blanches, la vraie cause** (`docs/V280_RAYONS_SOUS_L_EAU.md`) : `rayons_v55.gdshader`, `pow(max(sin(…), 0.0), 2.0)` et `pow(clamp(1.0 - down, 0.0, 1.0), 1.6)` ; `mer_v55.gd` : le bas des rayons 0,8 m plus bas ; contrôle dans `96_marea_fonds` ; reproduit hors du jeu (Forward+ sur Vulkan logiciel) |
| V279 | **les taches blanches sous l'eau** (`docs/V279_TACHES_SOUS_L_EAU.md`) : `fond_marin_v55.gdshader`, `sqrt(max(COLOR.r, 0.0))` (le sable plat de Maréa a COLOR.r = 0 : NaN le long des arêtes, étalé par le halo) ; contrôle dans `96_marea_fonds` ; `faire_photos.py` hors de l'ancien dossier de travail |
| V278 | **les habitants de Lagon-Clair** (`docs/V278_LAGON_CLAIR.md`) : `gens.gd` `PLANS["lagon_clair"]` (l'arc, les passerelles, le tour du Faré, le passage derrière les étals, les pontons) ; `villages.gd` `_vie_lagon` (après les tirages au sort de `_plan_arc`) et `_etal_lagon` ; huit fiches (`LC`, `LC_FARE`, `LC_VEILLEE`) : Mère Anémone, Natte et Écaille (boutiques au Faré), Corallie, Conque, Pagaie, Huître (boutique), Vieux Tortue ; Veillée sous le Faré ; `objets_lagon.gd` (chapeau et panier de palme, bouillon d'algues) ; série `96_marea_lagon` |
| V277 | **les concours de pêche** (`docs/V277_CONCOURS_PECHE.md`, `planete_v268/concours.gd`) : chez Hameçon (sujet « c277:menu », `main._on_dialogue_choice_v31` → `concours.choose`), un par jour de 7 h à 18 h, 10 pièces ; quatre épreuves tournantes (lourd, total, espèces, harpon) ; 15 s puis 5 min ; Mérou, Bigorneau, Amarre (Perle au harpon) tirés par `Peche.tirer` ; `fishing_v32.prise(id, kg, mode)` ; le tableau à côté de l'étal (Label3D), le cadre du PC ; prix 100/40/15 et la coupe ; `stats["concours"]` ; quitter Maréa abandonne ; série `96_marea_concours` |
| V276 | **la chasse sous-marine** (`docs/V276_CHASSE_SOUS_MARINE.md`, `planete_v268/chasse_sous_marine.gd`) : fusil harpon (5 m, 8 kg) et long (7,5 m, 40 kg), combinaison (méduses) chez Hameçon ; 7 proies du coin autour du plongeur (`Peche.poids_especes`, sans sardine ni espadon), qui filent si l'on fonce et approchent si l'on reste immobile ; le tir (flèche au bout du fil, `prise_externe` au carnet, réarmer) ; méduses (lagune, récif), murènes dans leurs trous (récif, tombant ; le harpon les renvoie au fond), requins du large (sang : ils viennent à deux ; ils arrachent la prise ; trois coups : ils partent) ; sang seulement en Public averti ; **correction** : `hero_v28.attack` frappait avec les cannes de la V274 ; série `96_marea_harpon` |
| V275 | **la pêche en bateau** (`docs/V275_PECHE_BATEAU.md`) : l'ancre (`boat_v29` : `ancre`, `jeter_ancre`, `lever_ancre`, la chaîne ; E au large, `main._leave_boat_v29`), la pêche à l'ancre (visée à la caméra), la traîne (`fishing_v32` état « traine » : leurre à 24 m, allure 0,7–4,2 m/s ; ferré : `frein_peche`, `remorquer`), la plume de traîne (Hameçon, 18 pièces), les chasses du large (`planete_v268/chasses.gd` : 9 oiseaux en MultiMesh, gerbes, sauteurs ; touche × 3, chasseurs du large × 4) ; la gâchette du casque à la barre (`gachette_a_bord`) ; **correction** : `Peche_v32` dormait sur Maréa (ajouté aux `EVEILLES` de `planete_v222/planete.gd`) ; série `96_marea_bateau_peche` |
| V274 | **la pêche de Maréa** (`docs/V274_PECHE_MAREA.md`, `planete_v268/peche_marea.gd` : règles en données, marée, zones, carnet ; `objets_peche.gd` : modèles) : l'étal d'Hameçon à Grand-Ponton (`villages._etal_peche`, lieu `peche_etal`, treizième Ondine, porte 10), cannes bambou / lancer / gros, moulinets, fils, leurres ; appâts frais chez Varech par lots (`pnj_brain_v31` : « lots ») ; genre d'objet « appat » (Accrocher / Décrocher, `fishing_v32.choisir_appat`) ; 23 espèces de Maréa (lagune, récif, tombant, large, froid ; jour, nuit, aube) ; la marée de 12 h 25 (montante : ça mord plus vite) ; records par espèce ; onglet Pêche du carnet (touche 6) ; série `96_marea_peche` |
| V273 | **les fonds de Maréa** (`docs/V273_FONDS_MAREA.md`, `planete_v268/fonds.gd`, `villages.gd` : fond_rel, zone_rel, large_rel) : lagune, récif (plateau de 7 à 14 m, patates de corail, chenaux d'herbiers ; laminaires au Nord), tombant, grands fonds vers 60 m ; grand fond grossier bâti pendant le voyage, fond fin 5 × 5 et décor 3 × 3 à la demande (3 ms par image) ; la vie autour du plongeur ; plonger sous 40 m sur Maréa (`mer_v55.plancher`, `main._in_dungeon_v35`) ; plan de la pêche en cinq versions ; série `96_marea_fonds` |
| V272 | **les cheveux et les barbes** (`docs/V272_CHEVEUX_BARBES.md`, `shaders/cheveux_v64.gdshader`, `shaders/peau_v64.gdshader`, `pnj/corps_v64.gd`) : de loin, les mèches gardent leur couverture (plus de « papier déchiré ») et prennent un fil à fil calculé ; de près, les brins de l'atlas restent ; la peau sous une coiffure ou une barbe a la teinte sombre des racines (sauf crête, crâne chauve) ; choisi par l'auteur sur trois séances de photos du PC (avant / après, de près et de loin) ; outils : `rendu_visages.sh` (gros plans en studio), `photos_pc.gd` (« gros_plan », « vise_h », « poils », « suffixe ») ; série `58_poils` |
| V271 | **Maréa : on entre dans toutes les maisons** (`docs/V271_MAISONS_MAREA.md`, `planete_v268/maisons_marea.gd`) : chaque maison des dix villages et les trois phares au registre des maisons (style « marea ») ; les murs de chaque village ; la lanterne de bateau, les poissons qui sèchent, la trappe à la mer (et son coquillage) ; les gens dedans sont des Ondins adultes (des voisins à Grand-Ponton, sinon des gens du village) ; chacun des douze de Grand-Ponton chez lui (Vieux Balise dans son phare) ; cinq tableaux et un tapis de Maréa (`textures/marea`) ; histoires « bouteille » et « aquarium » aussi chez eux ; cuisine de la mer, coffres, sans alcool ; série `96_marea_maisons` |
| V270 | **Maréa : les Ondins** (`docs/V270_ONDINS.md`, `planete_v268/gens.gd`, `pnj/pnj_ondin_v270.gd`, `pnj/ondins_habitants_v270.gd`) : le peuple de la mer (nageoires, ouïes, « Belle eau ! », « Pieds-Secs », la Veillée des Deux Lunes) ; Grand-Ponton peuplé : douze Ondins avec agenda, porte, répliques, trois boutiques (criée, gargote « La Bouée Tiède », perles) ; étals, terrasse, guichet des navettes, bancs, lanterne ; le plancher de fond des barques et des pirogues ; 178 textes traduits ; série `96_marea_ondins` |
| V269 | **Maréa : les navettes et les bateaux qui naviguent** (`docs/V269_NAVETTES.md`, `planete_v268/lignes.gd`, `routes.gd`) : deux lignes (le Levant : Grand-Ponton, Froidécume, Les Roselières, Mille-Lanternes, Cale-Sèche ; le Couchant : Grand-Ponton, Les Filets-Bleus, Cordelune, Tourne-Phare, Lagon-Clair, Bois-Flotté), trois navettes chacune, gratuites ; on monte au bout du ponton (E), on choisit où descendre, on est assis sur le pont ; « quand passe la navette ? » ; vingt-quatre bateaux des habitants qui vont et viennent (le voilier voiles hautes est un nouveau modèle) ; tous s'arrêtent devant le héros, son bateau bute contre eux ; routes qui contournent les villages ; 15 textes traduits ; série `96_marea_navettes` |
| V268 | **Maréa, la planète-océan** (`docs/V268_MAREA.md`, `planete_v268/` : `marea.gd`, `villages.gd`, `bateaux.gd`, `kit.gd`, `ciel.gd`, `bateau_joueur.gd` ; `planete_v222/planete.gd` : `choisir_destination`, `lieu` « aller_eau », « eau », « retour_eau ») : le Vaisseau des Lumens propose Ysmara ou Maréa ; à 8 km au nord, une mer de 1 750 m de rayon, l'Escale des Lumens, dix villages sur pilotis de styles différents (Grand-Ponton, Lagon-Clair, Froidécume, Mille-Lanternes, Les Filets-Bleus, Cale-Sèche, Cordelune, Bois-Flotté, Les Roselières, Tourne-Phare), près de 150 bateaux à quai et à l'ancre (sept modèles), le bateau du héros (le même que chez nous) et un ponton par village, des poteaux indicateurs, un soleil et deux lunes ; la mer, la nage et le bateau de chez nous sont prêtés à Maréa ; mode testeur ; 40 textes traduits ; série `96_marea` |
| V267 | catalogue et outils seulement (le jeu reste V265) : les vraies photos du PC dans le catalogue (`docs/catalogue/images/pc/` : 286 habitants et 7 îles — il ne reste que les deux ambassadeurs ; `photos_catalogue.py` reprise, ranger ravive et recadre) ; `photos_pc.gd` : chaque portrait figé au repos (« v28/idle » : ni le bras levé, ni le géant à genoux), les Givrés de plus loin, les Blobs toujours en entier |
| V266 | outils seulement (le jeu reste V265) : les vraies photos du catalogue sur le PC (`photos_pc.gd` : « portraits », vues en repère « lieu », « ysmara »: « monde », « volcan » ; `tests/outils/catalogue/photos_catalogue.py` liste et ranger ; `faire_photos.py` part du paquet du casque) |
| V265 | le mode testeur débloque les quêtes (`docs/V265_QUETES_TESTEUR.md`, `testeur_quetes_v265.gd`, `testeur_v78.gd`, `journal_v56.tout_dispo`, `pnj_brain_v31.tout_dispo_v265`) : « Toutes les quêtes disponibles » (le carnet sans la quête d'avant ni rang ni aéronef ; les habitants sans « sujet_min » ; gardé avec la partie), « Tout finir » (le carnet, les demandes d'habitants, les 23 grandes aventures, Arcanelle, la Balafre, les Moaïs, Pixelithique, Ombrelac et ses six fils, Ysmara : les quatre peuples, les Sondeurs, la Glacière, Haute-Gelée ; puis sauvegarde et rechargement), « Finir un seul chapitre » (34 chapitres) ; `nains_v46.quest_state` lit aussi la mémoire des nains pas encore nés ; les textures de Lunegarde importées dans la copie de test ; 25 textes traduits ; série `80_quetes_testeur` |
| V253 | la Glacière, premier étage (`docs/V253_GLACIERE_CAVES.md`, `planete_v222/glaciere_caves.gd`, `monstre_v253.gd`) : la grille s'ouvre avec un chocolat chaud ; sept salles sous le quartier (y = −360) ; trois grilles de Sokoban (2, 3, 4 caisses ou blocs ; on pousse en marchant contre ou avec E ; la cloche remet tout en place ; un Grelottin se moque d'une caisse coincée ; coincé, on appelle les Grelottins) ; les Grelottins (ouille, pouf, ils boudent ; les lanceurs) ; le bonnet de Glagla (sa quête) ; le coffre, le titre « Dégeleur de la Glacière » ; le bouchon du deuxième étage ; sons `caisse_pousse`, `bloc_pousse`, `grelottin_ouille/pouf/boude` ; et le château d'Ombrelac v22 (reçu de l'auteur, fait ailleurs sur la V251 : se servir de l'objet tenu, les rideaux des lits, la Chambre de la Herse, la quête « La Berceuse de la Herse » ; le patch s'appliquait tel quel) |
| V251 | les voitures flottantes de Néopolis (`docs/V251_VOITURES.md`) : six modèles sans roues sur leur coussin d'air, une vraie circulation (à droite, les feux qui comptent, sur la même horloge que les lentilles ; les piétons, le joueur, le klaxon), les Néo-Auto en libre-service (cinq stations, on conduit, on la laisse où l'on veut, elle rentre seule), le Boulevard piéton autour de Kira ; l'escalier de la Station du Quai adossé à la Tour Vertex |

## La grande histoire, « Le Fil des Lumières » (demande du 26 décembre)
« On a plein de petites quêtes mais on n'a jamais fait une grande histoire à suivre. » Ses choix (les quatre
recommandés) : le cœur **« Le fil des lumières »**, le ton **aventure et humour**, l'adversaire **un pouvoir
caché** (OPTIMUS-LISSE réveillé, la société fantôme « Lueurs & Cie »), le début **dès le début du jeu**. Il a
aimé le plan ; « pas d'inquiétude pour les joueurs qui ont déjà commencé, je crois que je suis le seul ». La
bible : `docs/TRAME_FIL_DES_LUMIERES.md`. Un chapitre par version.
1. **V282 — fait** : le prologue (`docs/V282_PROLOGUE.md`). Pour un chapitre de plus : une quête en tête de
   QUETES (sorte « Grande histoire », `si.sans_offre`), ses étapes « etat » sur les `trouvailles()` de
   `histoire_v282.gd`, ses `cibles()` pour la carte, son paragraphe dans `recap()` ; les scènes en événements
   datés (`_evts`, des méthodes + `bind`, pas de lambdas multi-lignes au milieu des arguments) ; Mèche parle
   par `meche.dire` ; rien ne prend la caméra.
2. **V283 — fait** : Acte I, chapitre 1, « Les pannes de Port-Azur » (`docs/V283_PANNES_DE_PORT_AZUR.md`). Chaque
   chapitre a maintenant son fichier dans `histoire/` (`setup(main, H)`, `image`, `tick`, `arreter`, `charger`,
   `trouvailles`, `cibles`, `recap`), que `histoire_v282.gd` appelle ; ses clés dans `_neuf()` (`c1_…`) ; il
   s'enchaîne dans `_tick_chapitre1` ; un moment à jouer tout de suite dans `testeur` (F8). L'étiquette et le
   registre restent dans le sac (Entrepôt 9 : le chapitre 4, Néopolis). Rendu d'atelier du vrai Port-Azur :
   `bash tests/outils/rendu_azur.sh DOSSIER [phare | boire | grand | eclat | monocle | loin]`.
3. Ensuite : Acte I, chapitre 2, « Les cristaux qui se souviennent » (le registre donne les trois « lumières
   anciennes » : le Grand Cristal d'Atlantide, le Cœur-de-Pierre, la Flèche d'Astralys).

## Maréa, la planète-océan (demande du 13 décembre)
« J'aimerais faire une nouvelle planète remplie d'eau avec des villages portuaires sur pilotis et beaucoup de
bateaux ; il faudra une dizaine de villages plus ou moins grands. » Ses choix (les quatre recommandés) : on y
va par **le Vaisseau des Lumens** (deux destinations à Astralys) ; **un nouveau peuple marin** ; les bateaux :
**tout** (piloter le sien, des navettes, les bateaux des habitants qui naviguent) ; l'ambiance : **un mélange
par village**.
1. **V268 — fait** : la planète (`docs/V268_MAREA.md`). `planete_v268/marea.gd` est le chef d'orchestre
   (`construire_une_etape`, `montrer`, `tick`, `voyage_tick`, `hauteur`, `pied_ok`, `navigable`,
   `bloque_bateau`, `point_de_retour`, `serialize`) ; `planete_v222/planete.gd` mène le voyage et le sommeil de
   notre monde (`lieu` : « aller_eau », « eau », « retour_eau » ; `eau` = Maréa ; `choisir_destination`,
   `demander_retour_eau`, `testeur_marea_v268`, `avant_chargement_v268`). Maréa **emprunte** à notre monde
   l'océan animé (`main.ocean`, teinté, qui suit le joueur), la nage (`mer_v55.monde_v268`) et le bateau
   (`bateau_joueur.gd` hérite de `boat_v29.gd` et remplace `main.boat_v29` tant qu'on est là ; la sauvegarde
   écrit le bateau de chez nous sous « bateau », celui de Maréa sous `planete.eau.bateau`).
   Bâtir un village : `villages.gd` (`VILLAGES`, `STYLES`, un `_plan_<plan>` par village ; les pièces :
   `_plancher`, `_allee`, `_rond`, `_ponton`, `_echelle`, `_maison`, `_rangee`, `_a_quai`, `_mouillage`,
   `_phare`, `_halle`, `_pagode`, `_chantier`, `_pont_corde`…) avec `kit.gd` (tout par matière, un maillage
   par matière et par village) ; les bateaux : `bateaux.gd` (sept modèles, un MultiMesh par modèle et par
   village). Ce qui arrête le bateau du héros : `_info["rects"]`, `_info["ronds"]` (`villages.bloque`).
   Images d'atelier : `bash tests/outils/rendu_marea.sh DOSSIER [tout | mots]`.
2. **V269 — fait** : les navettes et les bateaux qui naviguent (`docs/V269_NAVETTES.md`). `lignes.gd` : les
   postes des navettes (`postes`, un par village : le long du ponton, du côté opposé au bateau du héros), les
   étapes de chaque ligne (`_etapes_ligne`), les bateaux des habitants (`trafic`, un MultiMesh par modèle),
   monter (`demander`, `monter`, `_porter`, `_debarquer`, `lacher`), `bloque` (pour le bateau du héros) ;
   `routes.gd` : `chemin` (contourner les villages) et le pilote `Coque` (étapes « va », « tourne »,
   « attend » ; `voit` : quelqu'un devant ; `touche`). Une navette tient un poste (`quais`) de l'entrée au
   bout de son chenal de sortie.
3. **V270 — fait** : les Ondins (`docs/V270_ONDINS.md`) ; Grand-Ponton peuplé. Pour peupler un autre
   village : ses lieux dans son `_plan_…` de `villages.gd` (`_lieu`, `_banc_m`, `_table_m`, `_comptoir`,
   `_caisse`…), son plan de marche dans `gens.PLANS` (points, liens, `lieux_par`, portes nommées ou fixes),
   ses habitants dans `ondins_habitants_v270.gd` (lieux préfixés par l'identifiant du village), et
   `96_marea_ondins` vérifie tout (planches sous chaque chemin, aucun mur traversé).
   À faire avec l'auteur : les photos du PC (portraits des Ondins, `photos_marea.json`) pour juger les
   nageoires et les teintes.
4. **V271 — fait** : on entre dans toutes les maisons (`docs/V271_MAISONS_MAREA.md`). Une maison bâtie
   par `villages._maison` est notée dans `_info["maisons"]` ([centre, façade, w, d, y, place de la porte, mur,
   forme, h]) ; `villages.devant_porte(fiche)` donne le point devant la vraie porte (gens.gd s'en sert aussi).
   Les portes sont inscrites par `maisons_marea.noter` une fois les Ondins nés (`marea.portes_notees`).
5. **Ensuite** : les autres villages, un par un (leurs maisons ont déjà leurs portes : un habitant qui y
   rentre le soir en devient le maître) ; des quêtes (la cloche du Grand
   Fond, la troisième lune…). À faire avec lui : de vraies
   photos sur le PC, une balade au casque (la brume, la nuit, la mer se règlent avec et sans, mesurés).

## Le catalogue des Mondes de Travers (demande du 9 décembre)
« J'ai fait une sorte de catalogue du jeu pour m'y repérer et savoir quoi modifier. C'est encore incomplet et
j'aimerais que ce soit mis à jour au fur et à mesure. […] l'ajouter au dépôt GitHub dans un format HTML à
télécharger, améliorer un peu le contenu, remplir ce qu'il manque, mettre de belles photos. » Ses choix : **pas
sur le site du jeu** (ça donne toutes les réponses) : seulement le fichier à télécharger ; les photos : des
rendus d'atelier tout de suite, puis les vraies photos du PC qui les remplacent ; le fichier du code sous
chaque fiche, en petit.
1. **V265 — fait** : `docs/catalogue/` (voir son `LISEZMOI.md`), `tests/outils/catalogue/` ; refait à chaque
   version (`regles.md`, étape 9). Lunegarde, 49 habitants et 6 objets venus du code, les quêtes d'Ysmara et
   d'Ombrelac, 43 monstres décrits, les rendus de Haute-Gelée (île, cinq quartiers), de la Glacière, de l'Île
   Perchée.
2. **V266 — fait** : `photos_pc.gd` sait faire des portraits (« portraits » : une liste de
   fiches ; chaque habitant posé debout sur un plateau nu 120 m au-dessus de chez lui — son île se réveille,
   son corps se construit —, cadré par l'os « Head » de son squelette : la boîte des maillages animés ne dit
   rien de la taille ; un corps sans squelette, un Blob, par sa boîte) et des vues en repère d'un lieu du
   voyage rapide (« lieu »), du monde d'Ysmara (« ysmara »: « monde ») ou du Parc du Volcan (« volcan »).
   Essayé sans écran dans la copie de test : les 286 habitants trouvés et cadrés (têtes de 1,0 à 1,8 m, les
   géants de 6 à 12 m), les 7 vues placées. La liste : `photos_catalogue.py liste` (286 portraits — tous
   sauf les deux ambassadeurs, qui n'arrivent qu'avec le port rouvert — et 7 îles : Port-Azur,
   Pixelithique, Al Dente, Perchée, le Parc du Volcan, Haute-Gelée, Lunegarde). Le paquet :
   `faire_photos.py LISTE maj.zip VR.zip` (le paquet du casque V265 dessous : la copie de contrôle n'a peut-être
   pas déballé le dernier). Puis `photos_catalogue.py ranger`, refaire le catalogue, redéposer le paquet du
   casque.
3. **V267 — fait** : la séance du PC (293 photos en 9 min), regardée photo par photo : ratés l'Île d'Azur
   (un cyprès devant), les 5 Blobs à grand chapeau (cadrés en buste : le chapeau seul), 3 géants (à genoux
   devant le joueur) ; les 17 Givrés trop près (leur grosse tête coupée) ; une cinquantaine qui saluaient le
   bras levé. La reprise (`photos_catalogue.py reprise`, dossier `catalogue267`, 2 vues et 78 portraits,
   2 min) : tous au repos, les Givrés en buste, les Blobs entiers, les géants debout (leur bulle coupée par
   le recadrage de `ranger`) ; Lueur, Mousse, Quartz et Tuf n'ont pas eu leur corps à temps (ils gardent la
   photo où ils saluent). Les photos ravivées (contraste étiré sur la luminosité, teintes gardées : l'auteur
   a choisi sur une comparaison avec et sans). Restent sans portrait : Fongine et Bornite (les ambassadeurs,
   avec le port rouvert).

## Pogo-les-Glaces, la Glacière (demande du 7 décembre)
« J'aimerais agrandir la ville du héros et mettre un donjon souterrain avec des monstres drôles et des énigmes
genre Sokoban. » Ses choix (les quatre recommandés) : Pogo-les-Glaces ; un nouveau quartier ; des farceurs
qu'on bat pour rire (ils tombent dans la neige, font « pouf », reviennent bouder ; pas de sang) ; d'abord des
caisses qu'on pousse d'une case, puis des blocs de glace qui glissent jusqu'au mur, de plus en plus dur.
1. **V252 — fait** : le quartier (`docs/V252_GLACIERE.md`, `planete_v222/glaciere.gd`), l'entrée de la
   Glacière (grille fermée, Grêlon la dégèle), le Grelottin guetteur (`planete_v222/grelottin.gd`).
2. **V253 — fait** : la Glacière, premier étage (`docs/V253_GLACIERE_CAVES.md`). La grille s'ouvre avec un
   chocolat chaud (givres.gd : `degeler`, `_appliquer_grille`) ; `glaciere_caves.gd` (socle `enigmes_v69.gd`,
   repère sous la Glacière, y = −360) ; les énigmes : `_niv[salle]` (la carte, les cases, les caisses) ;
   `pousser(salle, i, sens, instant)`, `bloc_en(salle, case)` ; les grilles vérifiées par
   `tests/outils/sokoban_v253.py` ; les Grelottins : `monstre_v253.gd` (dans la chaîne de `spawn_extra`).
   Les donjons d'Ysmara passent par `planete.donjon_de(p)` (le Palier, la Glacière) : `en_gouffre` (= dans un
   donjon d'Ysmara), `en_glaciere`, `sortie_gouffre`, le réveil (`monstres_v36.respawn_player`), la lumière
   (`donjon_v35`). Images d'atelier : `bash tests/outils/rendu_glaciere.sh DOSSIER`.
3. **V254 — fait** : le deuxième étage (`docs/V254_GLACIERE_ETAGE2.md`). Le bouchon fond avec le pot de
   braise du Dégel ; les salles du deuxième étage sont dans la même Glacière (`rooms`, `_niv` : sorte
   « glisse », champs `x0`, `y`, `neiges`) ; ce qu'on y bâtit : `glaciere_etage2.gd` ; les grilles :
   `tests/outils/sokoban_v254.py` ; Gros-Grelot : `monstre_v254.gd` (dans la chaîne de `spawn_extra`), le
   combat par `enigmes_v69._start_boss` (renforts : `glaciere_caves._tick_chef`). La Glacière se bâtit au noir
   (`enter` passe au noir avant `ensure_built`). La demande du 7 décembre est finie.
Penser au casque : pousser en marchant (le joystick), une flèche ou une lueur sur la caisse qu'on va pousser.

## Néopolis (demande du 6 décembre)
« Beaucoup d'immeubles ont des vitrines trop similaires en bas, et j'aimerais des voitures futuristes qu'on
puisse conduire sur les routes. » Choix de l'auteur (les quatre recommandés) : des boutiques en relief ; des
voitures flottantes au ras du sol (le vieux qui dit « de mon temps, les voitures roulaient par terre » a
toujours raison) ; une vraie circulation (feux rouges, piétons, freiner devant le joueur) ; les vitrines
d'abord.
1. **V249 — fait** : les boutiques (`docs/V249_BOUTIQUES.md`).
2. **V250 — fait** (demande du 6 décembre au soir : « qu'on puisse rentrer dans les boutiques, qu'il y ait des
   vendeurs et des allées et venues de clients » ; choix : un fondu, toutes les boutiques, parler, acheter,
   manger-boire-s'asseoir, services, vendre ; les boutiques avant les voitures) : `docs/V250_BOUTIQUES_DEDANS.md`.
3. **V251 — fait** (le 7 décembre ; choix : des bornes en libre-service, un bout de rue piétonne autour de
   Kira) : `docs/V251_VOITURES.md`. Restes possibles : les passants qui attendent le vert pour traverser (ils
   traversent quand ils veulent ; les voitures freinent), un klaxon pour le joueur, des stations en plus. Modèle de conduite : le Bourlingueur d'Ysmara (`planete_v222/rover.gd` :
   ride_tick, siège, casque, sensations) et le bateau (`boat_v29.gd`). Les rues : `ile_neo_v94` (une rue tous
   les 60 m, ±180 m ; chaussée de 4 m de demi-largeur, 6 m pour le Boulevard et la rue z = 0) ; les feux qui
   marchent (`neo_rue_v161`, `shaders/feux_v161` : la phase). À régler : la piste de Kira au milieu du
   Boulevard (x 0, z 82 : elle danse sur la chaussée), les passages piétons des passants (`neo_ville_v95` :
   ils traversent aux carrefours), les voitures volantes (`neo_v94._voitures`) qui restent en l'air.

## Le nouveau chantier (demandé le 8 décembre, après la V256) : le royaume des Blobs
Le cinquième peuple d'Ysmara : « une grande île flottante où l'on accède par un point de téléportation, l'île du
royaume des Blobs ; c'est eux qui gouvernent le monde secrètement ». Ses choix (8 décembre) :
- l'île flotte **haut dans le ciel, vue de partout** (personne n'y est jamais allé) ;
- le téléporteur est **caché** : des **indices dans les quatre villes** (Mycélia, Pogo, Grouillebourg, Vertige)
  y mènent ;
- l'allure des Blobs : **trois croquis** proposés (`tests/outils/croquis_blobs.sh` : A les Gelées, B les
  Dignitaires, C les Anciens ; habitant, garde, ministre, souverain) ;
- sur l'île : **le palais royal**, **la salle secrète** (d'où ils gouvernent le monde en cachette), **une ville
  de Blobs** (habitants, maisons où l'on entre, boutiques), **une quête sur leur secret**.
Choix suivant (8 décembre) : B et C en **deux castes** : les Dignitaires (B) dans la ville et au palais, les Anciens
(C) cachés dans la salle secrète (ce sont eux qui gouvernent vraiment, même le roi ne le sait pas).
1. **V257 — fait** : l'île et la ville des Dignitaires (`docs/V257_HAUTE_GELEE.md`).
2. **V258 — fait** : le palais royal et la salle des Anciens (`docs/V258_PALAIS_ANCIENS.md`). Annoncé en jeu pour
   la V259 : « Dans chaque ville d'en bas, nous avons laissé un œil » (l'Aïeul Agaragar), la vieille carte du
   bicorne (quatre villes marquées d'un œil), le petit point qui brille au pied de l'Arbre-Mère (miroir de
   Mycélia), « nous y avons posé quelque chose » (le Gouffre, Xanthane).
3. **V259 — fait** : les quatre yeux de pierre et le secret (`docs/V259_YEUX_SECRET.md`). Le chantier des Blobs
   est fini.

## Le chantier en cours (demandé le 8 décembre au soir, après la V260) : le royaume des Blobs, digne d'un grand peuple
« J'aimerais enrichir le royaume des Blobs, il faut que ce soit digne d'un grand peuple. » Ses choix (les quatre
proposés) : **une vraie capitale** (des quartiers sur des îles reliées par des ponts, deux à trois fois plus
d'habitants, des maisons où l'on entre, un marché), **des monuments** (un opéra de la Gelée, une académie et son
observatoire, une avenue des processions, un musée de la dynastie des Gloup), **la cour et les fêtes** (la relève
de la garde, l'audience du roi, une grande fête avec fanfare et feux, des jeux : trampoline de gelée, course de
rebonds), **un royaume qui rayonne** (un port des nuages, bulles volantes et dirigeables, les ambassades des
quatre peuples d'en bas, du commerce). Allure : **un mélange** (les monuments grandioses en marbre blanc, or et
bleu roi ; les quartiers en gelée colorée).
1. **V261 — fait** : la vraie capitale (`docs/V261_CAPITALE.md`). Les habitants annoncent déjà la suite (l'opéra,
   l'académie, la grande fête, le port des nuages, les ambassades) et un mystère : le pot sans étiquette payé en
   perles « qui ont un petit œil dedans » (Chantilly, Gélatine, Grenadine, Réglisse) : à dénouer en V262–V264.
2. **V262 — fait** : les monuments (`docs/V262_MONUMENTS.md`) : l'avenue des Processions et l'Arche des
   Quatorze, l'Opéra de la Gelée, le musée de la dynastie, l'Académie royale et son observatoire. Le mystère
   avance : le petit œil est sur tous les portraits originaux (même Gloup Ier), le carnet de Gloup IV (« Ils
   m'ont vu »), le tableau noir (« Parce qu'on la tient »), la page arrachée sur l'arrêt de la Flotte, une loge
   vide dont les rideaux bougent ; la Grande Toile a un quinzième cadre vide « pour plus tard ».
3. **V263 — fait** : la cour et les fêtes (`docs/V263_COUR_FETES.md`) : la relève (sur l'heure du jeu : on la
   croise où qu'elle en soit), la fête de chaque nuit, l'audience, le Jardin des Jeux. Le roi parle à
   l'audience de la Flotte des Nuages et « des gens d'en bas » (les ambassades) : la V264 s'y raccroche.
4. **V264 — fait** : le royaume qui rayonne (`docs/V264_ROYAUME.md`). Le mystère est dénoué : le pot sans
   étiquette était pour les Anciens, les perles à l'œil sont leurs larmes, la loge vide de l'Opéra a un tube
   d'écoute qui descend jusqu'à eux, la page arrachée (Gloup XII avait fermé le port à leur demande) ; le
   quinzième cadre de la Grande Toile : le visiteur, dans une bulle. **Le chantier est fini.**

## Lunegarde (l'île des hommes-loups, faite par l'auteur dans une autre conversation)
Reçue le 9 décembre (v1 à v3, patchs sur V261/V262), intégrée en V264 (les patchs passent sans conflit sur la
V263). À l'intégration : `pnj_loup_lunegarde.gd` donne une portée de vue aux pièces posées sur la tête après
coup (`_portees_tete`, sinon `31_regles` échoue). **À dire à l'autre conversation** pour la v4 : reprendre cette
retouche, partir de la V264. Les textes de Lunegarde (environ 470) ne sont pas traduits : à faire quand l'île
sera finie. Au Port des Nuages, une bulle mène à Lunegarde (à côté de la gare de l'Ascenseur).

## Le grand chantier en cours : les aventuriers d'Ysmara
Demande de l'auteur : un peuple d'aventuriers explorateurs, des donjons, une guilde où l'on monte une
petite équipe. « C'est un gros morceau, on y va au rythme que vous voulez. » Ses choix : les récifs du
vide ; un peuple nouveau, les Éclats (croquis A sur trois) ; des donjons faits main, un par version ;
une équipe choisie parmi des recrues.
1. **V236 — fait** : le peuple et la ville (`docs/V236_VERTIGE.md`).
2. **V237 — fait** : la Guilde (`docs/V237_GUILDE_SONDEURS.md`). L'inscription (épreuve : les cinq plaques),
   les Cordes (0, 40, 120, 250, 450 points), la cordée (trois au plus, `cordee.gd` hérite de
   `compagnons_v71.gd`, `allie_eclat_v237.gd` de `allie_v71.gd`), l'épreuve du nid chez Silex. Les points
   des paliers du Gouffre viendront avec les donjons.
3. **V238 — fait** : le Premier Palier (`docs/V238_PREMIER_PALIER.md`, `planete_v222/palier1.gd`, hérite de
   `enigmes_v69.gd`). Silex l'ouvre après le nid, Basalte descend (ou E au Treuil), la corde d'appel remonte.
   La plaque donne 70 points (Troisième Corde avec le nid).
4. **V239 et suivantes — à faire** : le deuxième palier (Basalte « change six cents cordes » ; Silex
   l'annonce dans « Et maintenant ? »). Même recette : un fichier `palierN.gd`, ouvert par Silex quand le
   précédent est gravé, points par palier (250 et 450 pour les Cordes suivantes).

## Le site
Refait le 2 décembre (`docs/SITE_FILMS.md`) : les cinq films et 26 photos du vrai jeu, les textes jusqu'à la
V238 ; V239 : quatre vues d'Ysmara la nuit (l'outil photo sait y aller). Reste : un film d'Ysmara (apprendre
à `films_pc.gd` à y aller), un film de la magie mieux cadré.

## À vérifier dans le casque (pas encore vu par l'auteur)
**Dernière partie au casque : le 3 décembre (copie en V241)** : rien de ce qui suit n'a été vu au casque
avec la sonde. La copie de contrôle est en V265 depuis le 10 décembre (photos du catalogue), le `maj.zip` du
casque V265 attend sur le PC (relevé du 14 décembre, `essais_pc.md`).
- V282 : le prologue au casque : Mèche à droite du regard (assez près ? trop ? sa bulle lisible quand elle vient
  devant ?), la parole du robot (assez grande ?), les comètes, les teufeurs qui se figent ; Mèche en plein jour.
- V264 : une bulle volante au casque (assis dans la nacelle, l'horizon droit, le cap fixe : agréable ou pas ?
  la descente vers une ville, le fondu à l'arrivée), le Grand Tour sous l'île ; Lunegarde (l'extension) au casque.
- V263 : la cour au casque : la course de rebonds (sauter de colonne en colonne, le saut est-il agréable ou
  brutal ? 11 m/s sur le trampoline, 9,5 sur les colonnes), la fête la nuit (ce que coûtent les feux : 6 lumières
  qui s'éteignent vite, les 4 musiciens et les 12 gardes ajoutés quand on est près), la relève sur l'avenue.
- V262 : les monuments au casque : monter la rampe de l'observatoire (le vertige, le garde-corps), la salle de
  l'Opéra le soir (le lustre de gelée, les loges, le rideau), le musée (les portraits à hauteur d'yeux) ; ce que
  coûtent les sept lumières des monuments (toujours allumées, effacées au-delà de 45 m).
- V261 : la capitale des Blobs au casque : traverser un pont (le tablier en arc, les parapets), la Halle de la
  Gelée (la voûte dorée vue de dessous), la fontaine à bulles la nuit ; ce que coûtent les trois quartiers (le
  journal : « ILE_MANGA_V257: Haute-Gelée construite en … ms »).
- V259 : les yeux de pierre (le rayon vers l'île, la nuit), le cercle qui sort de terre, passer un miroir.
- V258 : la salle des Anciens (assez sombre ? les miroirs, chaque œil son image), la rotonde du trône, l'escalier.
- V257 : Haute-Gelée : monter par le cercle, les nuages autour de l'île, le coût de la ville (le journal dira).
- V256 : le sol d'Ysmara plus épuré, vu de près et du rover.
- V252 à V255 : la Glacière (pousser une caisse au casque, la glace qui glisse, Gros-Grelot), les aiguilles
  qui se brisent sous le Bourlingueur.
- V251 : la Néo-Auto au casque (assis à la bonne hauteur ? la vue penche-t-elle trop ? le stick et la
  gâchette), la circulation le soir (40 voitures au PC, 26 au casque : le journal dira « circulation_v251 »
  et « neo_auto_v251 » dans les tâches lourdes), le ronron et le klaxon.
- V250 : entrer dans une boutique au casque (le fondu, la gâchette sur la porte), s'asseoir au comptoir des
  nouilles et manger (la vue assise), la vraie rue par la vitre, le coût d'une boutique bâtie (le journal :
  « maisons » dans les tâches lourdes, c'est maisons_v81 qui la bâtit ; « chalands_v250 » dehors) ; les passants qui entrent et sortent dehors.
- V249 : les boutiques de Néopolis : la profondeur des vitrines au casque (chaque œil son angle), leur coût
  (une balade dans les Ruelles et sur le Boulevard, le soir : le journal dira) ; les néons, les stores, les
  flaques de lumière le soir.
- V248 : la nuit, « Lampes lointaines : allumées » puis « éteintes » (Paramètres > Image et fluidité), au
  village et sur le quai de Néopolis : la nuit y perd-elle ? Le journal dira ce que cela rapporte. C'est le
  choix de l'auteur (allumées tant qu'il n'a rien dit).
- V248 : les géants se voient-ils en arrivant sur leur île (850 m au lieu de 250) ? L'Île des Trois Soleils
  après une visite (le relief qui cache y est troué au-dessus des deux donjons) : pas plus lente ?
- V234 : la première minute est-elle moins lourde ?
- « Priorité fluidité » choisie, puis quitter et relancer : l'image convient-elle ?
- « Relief qui cache » oui puis non, trente secondes chacun dans une ville.
- Le rover : assis droit, vue stable en sensations extrêmes, bouton A (main droite) pour descendre.
- Le mode testeur depuis Ysmara : les planètes ne se mélangent plus.
- V235 : les teintes d'Astralys, le menu (rubriques, cadre, seconde pression), le panneau du mode
  testeur qui reste en place.
- Le relief qui cache fonctionne-t-il dans le casque ? (lire le journal et la sonde)
- V239 : le chargement en casque (l'affiche à 2,6 m, la salle sombre, la barre) ; l'image sans les recoins.
- V238 : le Premier Palier dans le casque : la clarté (volontairement sombre), le vide de la Corniche
  (vertige ?), la Sentinelle grandie, le coût des lumières ; les araignées du nid qui attaquent enfin.
- V237 : la cordée dans le casque (les armes pendant la marche, trois Éclats près du joueur, les bulles),
  l'épreuve du nid (les araignées sur le sol d'Ysmara).
- V236 : les Éclats et Vertige n'ont été vus qu'en atelier — les cristaux sur les têtes en mouvement, les
  visages sombres la nuit, le coût de la ville (quinze habitants de plus sur Ysmara).

## Questions ouvertes
- **Les rectangles autour des îles lointaines** : RÉGLÉ en V242. L'océan n'était qu'un carré (1,6 km au
  casque, 2,4 km au PC) qui suit le joueur ; au-delà, les sols carrés des îles (leurs fonds marins) sur du
  vide. Quatre bandes de la même eau jusqu'à 12 km (`main._mer_au_loin_v242`). À revoir au casque, de haut.
- **Plantage en arrivant sur Ysmara** (casque, 2 décembre, V239, journal `vr.txt` de 20 h 51) : juste après
  « 9 Trognes à Grouillebourg », des dizaines de shaders échouent à la compilation (« Reflection of SPIR-V
  shader stage failed parsing shader », « Failed to compile code to native for SPIR-V »), puis le runtime
  du casque ne peut plus créer de fil (« std::thread construction FAILED: resource unavailable ») et le jeu
  s'arrête (-1073740791). Mémoire normale (jeu 3,7 Go, carte 5,5 Go). Vingt minutes avant (`vr_2.txt`,
  20 h 31), un autre plantage moteur au lancement, dans du code inchangé (signal 4 dans
  `teuf_decor_v163._ajoute`). Le 1er décembre (V235), le même voyage passait. Piste : le PC à bout de
  ressources (à revoir après un redémarrage du PC et de Link) ; sinon, étaler la compilation des matières
  d'Ysmara pendant le voyage.
- **Un peu d'écran noir sur les côtés** par moments dans le casque : pas encore expliqué.
- **Impossible de descendre du rover** une fois : pas de cause trouvée.
- **Le plantage en quittant** le jeu (code -1073741819) : sans gravité, non traité.
- **Le relief qui cache** : rapporte peu ; le laisser allumé par défaut ou non ? À décider avec
  l'auteur après l'essai au casque.
- **La pose du relief** se fait en une image (environ 43 600 triangles) : lire le temps dans le
  journal (`ILE_MANGA_V232: le relief qui cache : … en N ms`) avant de l'étaler.

- **Lampes lointaines** (V248) : 599 lampes à l'air libre sans limite de distance ; les effacer de loin
  change la nuit (un peu ?) : allumées ou éteintes par défaut, à décider avec l'auteur après une balade de
  nuit avec chaque réglage.

## En réserve (ne pas lancer sans demande)
- Ombrage des recoins et halo dans le casque : mesure prévue, décision à l'auteur.
- Les ombres des lumières lointaines.
- Les 13 300 brins d'Ysmara (quatre nappes à boîte géante) et les tuiles en voiture rapide.
- Mycélia plus dense ; des intérieurs décorés selon chaque peuple.
- FSR ou résolution réduite : l'auteur ne veut pas de nouveau problème pour l'instant.

## Les deux prochains grands chantiers (demandés le 3 décembre, après la V240)
« On prendra le temps qu'il faudra, c'est le rendu qui compte, pas la rapidité. »
1. **Les sons et bruitages, d'abord.** Refaits par calcul, mieux (pas de téléchargement) ; jugés au casque.
   Aujourd'hui : 1 063 bruitages (`www/assets/sons/sfx`, `sfx_v50.gd`), 70 ambiances, 70 musiques (`musique_v51.gd`),
   faits en V49–V51.
2. **Plus d'interactions avec les objets**, ensuite. Tout ce que l'auteur a coché : prendre avec la main du
   casque (saisir, tourner, poser, lancer) ; ouvrir et fouiller (tiroirs, armoires, livres, lettres) ; des
   objets qui réagissent (chaise poussée, seau renversé, cloche, lampe, instrument) ; utiliser (s'asseoir, se
   coucher, cuisiner, boire, miroir) ; des objets qui se cassent ou prennent feu avec les sorts.

### Le chantier des sons : où on en est (3 décembre)
- Audit (`tests/outils/sons/audit.py`) : 483 familles de bruitages (1 063 fichiers), 117 familles n'ont qu'une
  variante. Les planches de spectres (`tests/outils/sons/planche.py`) montrent des sons trop « purs » : pas sur
  pierre = un bourdon grave, bêtes = des harmoniques parfaites et régulières (pigeon, chat, mouette).
- L'atelier (`tests/outils/sons/synth.py`) : bruits, filtres, synthèse modale (bois, pierre, métal, verre),
  grains, bulles, voix à formants avec gigue, pièce, écriture .ogg.
- Premier essai : les pas (`tests/outils/sons/pas.py`, talon puis pointe, huit variantes, au même niveau que les
  anciens). ERREUR corrigée : pas, coups, objets étaient de vrais enregistrements (CREDITS.txt) ; rendus. Seules les
  bêtes calculées sont refaites en V241. L'auteur a donné carte blanche et testera dans
  le jeu ce week-end (notes de retouches). Page de comparaison : « Banc d'écoute des pas » (artefact).

## Les chantiers demandés le 4 décembre (dans cet ordre)
- V243 (fait) : l'Île Foraine, trois trains et les forains (`docs/V243_FORAINE_FORAINS.md`).
- V244 (fait) : les épaules, l'os mi-bras (`docs/V244_EPAULES.md`) ; V245 : la hausse de l'épaule (même doc).
- Château : les textes d'Ombrelac (~1 100 + ~450 neufs) ne sont pas traduits en/es (à faire, chantier à part). Reste : l'emmanchure en dents de scie des vêtements superposés (Hugues).
- V246 (fait) : les six stands de l'allée (`docs/V246_STANDS.md`).

## Le chantier suivant, PRIORITÉ (demandé le 4 décembre au soir) : les interactions avec les objets
« Après, j'aimerais reprendre ce qu'on n'avait pas fini : l'interaction avec les objets sera la priorité. Pouvoir
prendre, casser ou brûler des choses, ouvrir les placards, s'asseoir sur une chaise, déplacer une échelle, un peu
tout ce qu'on peut faire dans la vraie vie. » (C'est le chantier n° 2 du 3 décembre, voir plus haut ce que l'auteur
avait coché.) Plan annoncé à l'auteur, dans tout le jeu (pas seulement au château), mêmes gestes qu'à Ombrelac v21
(PC : E prend, E tapé pose, E tenu lance ; casque : la poignée prend, on relâche pour lâcher ou lancer) :
1. V247 (FAIT, `docs/V247_PRENDRE.md`) : prendre, porter, poser, lancer les petits objets ; ce qui est fragile se casse.
   L'île de départ et les maisons (les pièces de maisons_pieces_v81 servent partout).
2. V249 (après le grand check-up, V248) : ouvrir et fouiller (placards, armoires, tiroirs, buffets) ; s'asseoir
   (chaises, bancs, tabourets, fauteuils), se coucher.
3. V250 : le feu et la casse (les sorts de feu, la torche : le bois, la paille, le tissu brûlent ; l'eau éteint ;
   l'épée casse caisses, tonneaux, pots).
4. V251 : déplacer les gros objets (l'échelle qu'on porte, qu'on pose contre un mur et qu'on grimpe ; les caisses
   et les chaises qu'on pousse).
Règles : l'île de départ reste paisible ; rien de gratuit : les habitants réagissent si l'on casse chez eux, et
tout revient en place à l'aube (comme Mère Fournil au château). Existant : objets_v66, elements_v143 (feu, gel,
eau sur les ennemis), vr_mains_v199, pnj/assises_v181 (habitants assis), ext_chateau/mains, lumieres, coffres.

## Le grand check-up (demandé le 4 décembre à 21 h 39) : FAIT en V248, voir `docs/V248_CHECKUP.md`
« Une fois cette partie terminée, j'aimerais faire un grand check-up au niveau des objets cachés et de leur
création ; j'aimerais que tout soit impeccable pour ne pas détruire le travail qu'on a fait au fur et à mesure de
l'évolution du jeu. » Précisé par l'auteur (il a tout coché) : ce qui n'est pas dessiné, les nouveaux objets de la
V247, les trésors à trouver, « un peu tout, et voir si la règle s'applique bien à tout ce qu'on fait de nouveau ».
C'est la V248 ; « ouvrir et s'asseoir » passe en V249, « brûler et casser » en V250, « l'échelle » en V251.
Plan :
1. Relire les règles déjà posées (fluidite.md, pieges.md ; V211 paliers de loin, V215 ce qu'on ne peut pas voir
   n'est pas dessiné, V218 la veille, V232 ce que le relief cache, V240 le lourd étalé) et en faire une liste.
2. Un outil qui passe le jeu entier en revue, île par île (les outils existent : audit_fluidite, audit_calculs,
   audit_tri, audit_dehors) : maillages sans portée de vue, lumières sans fondu de distance ou avec ombres,
   particules qui tournent loin, nœuds qui calculent à chaque image loin du joueur, objets dessinés sous terre
   ou derrière le relief, gros maillages sans paliers.
3. Passer tout ce qui est neuf depuis ces règles (V236 à V247 : Ysmara, la Guilde, le Palier, l'Île Foraine et
   ses stands, les forains, le château v19 à v21, les objets de la V247) au même crible, corriger, et mesurer
   avant/après.
4. Les trésors à trouver (coffres, cachettes, trésors enterrés, passages secrets) : qu'ils marchent toujours,
   et que E choisisse bien entre « ramasser », « ouvrir », « creuser » et « prendre » (V247 : un objet à
   ramasser tout près d'un objet à prendre : le plus proche doit gagner).
5. Une série d'essais qui garde la règle pour la suite (tout ce qu'on ajoutera devra la passer).

## La base des essais (depuis V247)
La série `64_prises` s'ajoute à la seconde moitié (après `64_cibles`). La base se lance en quatre morceaux (une
moitié entière dépasse la limite de deux heures d'une tâche de fond) : 01–41, 42–63, 64–86, 87–99.
Depuis la V248 : `31_regles` (après `31_cache`) et `40_tresors` (après `40_lieux_speciaux`) dans le premier morceau.
Depuis la V249 : `49_boutiques` (après `49_rue_vitrine`) dans le deuxième morceau.
Depuis la V250 : `49_boutiques_dedans` (après `49_boutiques`) dans le deuxième morceau ; elle dure environ 8 min.
Depuis la V251 : `49_circulation` (après `49_boutiques_dedans`) dans le deuxième morceau ; environ 2 min.
Depuis la V252 : `95_ysmara_glaciere` (après `95_ysmara_palier`) dans le quatrième morceau ; environ 3 min.
Depuis la V253 : `95_ysmara_caves` (après `95_ysmara_glaciere`) dans le quatrième morceau ; environ 2 min.
Depuis la V254 : `95_ysmara_caves2` (après `95_ysmara_caves`) dans le quatrième morceau ; environ 3 min.
Depuis la V255 : `95_ysmara_aiguilles` (après `95_ysmara_caves2`) dans le quatrième morceau ; environ 2 min.
Depuis la V257 : `95_ysmara_blobs` (après `95_ysmara_aiguilles`) dans le quatrième morceau ; environ 2 min.
Depuis la V258 : `95_ysmara_palais` (après `95_ysmara_blobs`) dans le quatrième morceau ; environ 3 min.
Depuis la V259 : `95_ysmara_yeux` (après `95_ysmara_palais`) dans le quatrième morceau ; environ 3 min.
Depuis la V261 : `95_ysmara_capitale` (après `95_ysmara_yeux`) dans le quatrième morceau ; environ 2 min.
Depuis la V262 : `95_ysmara_monuments` (après `95_ysmara_capitale`) dans le quatrième morceau ; environ 3 min.
Depuis la V263 : `95_ysmara_cour` (après `95_ysmara_monuments`) dans le quatrième morceau ; environ 3 min.
Depuis la V264 : `95_ysmara_port` (après `95_ysmara_cour`) et `96_lunegarde` (après `96_chateau_sable`) dans le quatrième morceau ; environ 6 et 4 min.
Depuis la V265 : `80_quetes_testeur` (après `80_sauvegarde`) dans le troisième morceau ; environ 2 min.
Depuis la V268 : `96_marea` (après `96_lunegarde`) dans le quatrième morceau ; environ 3 min.
Depuis la V269 : `96_marea_navettes` (après `96_marea`) dans le quatrième morceau ; environ 4 min.
Depuis la V270 : `96_marea_ondins` (après `96_marea_navettes`) dans le quatrième morceau ; environ 3 min.
Depuis la V278 : `96_marea_lagon` dans le quatrième morceau ; environ 3 min.
Depuis la V277 : `96_marea_concours` dans le quatrième morceau ; environ 2 min.
Depuis la V276 : `96_marea_harpon` dans le quatrième morceau ; environ 3 min.
Depuis la V275 : `96_marea_bateau_peche` dans le quatrième morceau ; environ 3 min.
Depuis la V274 : `96_marea_peche` dans le quatrième morceau ; environ 2 min.
Depuis la V273 : `96_marea_fonds` dans le quatrième morceau ; environ 2 min.
Depuis la V272 : `58_poils` (après `58_corps`) dans le deuxième morceau ; environ 2 min.
Depuis la V271 : `96_marea_maisons` (après `96_marea_ondins`) dans le quatrième morceau ; environ 3 min.
Depuis la V282 : `98_trame_prologue` (avant `98_bras`) dans le quatrième morceau ; environ 2 min.
Depuis la V283 : `98_trame_chapitre1` (avant `98_trame_prologue`) dans le quatrième morceau ; environ 4 min.
`36_parachute` passe maintenant en groupe (elle échouait depuis la V240, voir `pieges.md`).
`41_chemins` « ne se terminait pas » en groupe depuis longtemps : le système arrêtait le jeu faute de
mémoire (`dmesg` : 6 Go) vers le 46ᵉ détour, parce que la série gardait jusqu'à la fin les triangles de
tous ses détours. Elle les rend maintenant après chaque détour.
