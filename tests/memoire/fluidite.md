# La fluidité : ce qu'on a mesuré

## Le constat de fond
Dans le casque, sur la Terre du jeu, **c'est la carte graphique qui limite** : 36 images par seconde
au village alors que le fil principal ne prend que 4 ms. Le processeur tourne à 10 % : lui donner
plus de travail ne soulage pas la carte, sauf à lui faire trier ce qu'elle n'a pas à dessiner.
Ysmara est jugée assez fluide par l'auteur.

## Dans le casque (Quest 3 par Link, 72 Hz)
| Version | Endroit | Réglage | Résultat |
|---|---|---|---|
| V229-V230 | village | lissage ×4, ombres 4096 | 36 i/s |
| V231 | village | « priorité fluidité » : lissage ×2, ombres 2048 | 73 i/s |
| V232 + priorité | promenade | relief qui cache allumé | « nettement mieux, encore des petits sauts » (ressenti) |
| avant V234 | première minute | préparation des modèles lointains | environ 25 i/s, à revérifier |

## Sur l'écran du PC (1280×720, vrai moteur), V234, vue du village
| Lissage | Ombres | Temps de la carte graphique |
|---|---|---|
| ×4 | 8192 | 11,5 ms |
| ×2 | 8192 | 10,6 ms |
| ×4 | 4096 | environ 9,5 ms |
| ×4 | 2048 | 8,8 ms |
| ×2 | 2048 | 7,8 ms |

À cette taille d'écran, les ombres pèsent plus que le lissage (environ 3 ms contre 1 ms). Dans le
casque le lissage pèse davantage, parce qu'il y a bien plus de points.

## Le relief qui cache (V232), mesuré en V234 sur 24 vues
- Objets dessinés : de 0 à 25 % de moins selon l'endroit (village 5 478 → 4 058 ; grande île
  1 245 → 654 ; la plupart des vues ne changent pas).
- Carte graphique : presque rien (village 9,95 → 9,52 ms).
- Processeur de rendu : 0,3 à 1 ms **de plus** sur plusieurs vues.
- Rien ne disparaît à tort (paires de photos comparées : seuls bougent nuages, eau, herbe, bêtes).
- Conclusion : tel qu'il est (le sol seulement), il rapporte peu. Les bâtiments ne cachent rien.
- La vue du village dessine 22 à 27 millions de triangles en mode écran (les modèles lourds n'y sont
  pas remplacés par leur version « casque »).

Relevés bruts : `mesures_relief_v234.csv`.

## Balade au casque du 3 décembre (V241, paquet avec la sonde des à-coups V240), 19 min
- 71 images/s en médiane (72 voulues) ; processeur 4,4 ms ; carte 10,7 ms en médiane, 17,9 ms au pire 5 %
  (budget 13,9) ; la carte freine 24 % du temps, le processeur 8 %. L'auteur : « pas mal niveau fluidité ».
- Lieux les plus lourds pour la carte : (0, −1250) 17,3 ms et 36 i/s, 7,4 M triangles ; le village (0, 0)
  14,2 ms ; (−750, 1250) 15,6 M triangles ; les Nuées (−1000, 1500) 13,6 ms.
- À-coups : 1 335 sur 1 829 détaillés viennent de la carte, du casque ou d'un chargement (ni calculs ni
  physique) ; 492 du processeur. Tâches présentes : le cache (329 fois, pire 247 ms), l'allègement du
  lointain (272 fois, pire 1 435 ms, une fois, une minute après le chargement), le relief qui cache (84).
- V242 : l'allègement signale désormais ses étapes de plus de 50 ms (lire / poser, nom, triangles) : lire
  « Grands moments » au prochain `lire_ecoute.py`.

## Les leviers, du plus sûr au plus incertain
1. Lissage et taille des ombres, choisis au lancement (fait : « priorité fluidité »).
2. L'ombrage des recoins (SSAO) et le halo (glow) sont allumés aussi dans le casque. **Mesurés le 2 décembre
   (V238, mode écran 1280×720, RTX 4070, `mesures_effets_v238.csv`)** : temps de la carte graphique, les
   recoins coûtent 0,6 à 0,7 ms au village et à Montjoie (0,35 ms sur la grande île), le halo 0,05 à 0,1 ms.
   Le casque calcule environ huit fois plus de points (deux yeux, haute définition) : de l'ordre de 4 à 5 ms
   pour les recoins sur 13,9 ms à 72 Hz, moins de 1 ms pour le halo. Les photos avec et sans se
   ressemblent beaucoup (les recoins assombrissent un peu les pavés). Attention : « avec tout » passe en premier
   après chaque voyage, ses temps médians (processeur, scripts) sont gonflés par l'arrivée ; lire la colonne
   de la carte graphique. Décision (couper les recoins dans le casque ?) : à l'auteur.
3. Les ombres des lumières lointaines (six lumières à ombre) : en attente de mesures.
4. Résolution de rendu réduite ou FSR : possible, non essayé, l'auteur ne veut pas de nouveau
   chantier pour l'instant.
5. Rendu « Mobile » à la place de Forward+ : reprendre tous les shaders ; écarté.
6. Ray tracing : coûte des images, n'en donne pas ; écarté.

## Ce que font déjà les scripts
(Les règles, leurs gardiens et leur contrôle : `regles_fluidite.md`. Le grand check-up de la V248 a compté ce
qui leur échappait — 924 lampes sans limite de distance (325 enfermées, corrigées ; 599 à l'air libre : le
réglage « Lampes lointaines », au choix de l'auteur), 454 jeux de particules sans portée, Forgefer dessiné
du dehors, 115 objets oubliés sous le village — et l'a corrigé ; ce sont des comptes faits sans carte
graphique : le gain en temps d'image reste à mesurer au casque, surtout la nuit et sur l'île des nains.
À surveiller au casque : l'Île des Trois Soleils, où le relief qui cache est maintenant troué au-dessus des
deux donjons (375 carrés de moins sur 21 777, une fois l'île visitée).)
- `portee_v192.gd` : la distance d'affichage selon la taille de l'objet (et des nappes depuis V228) ; V248 :
  le fondu des lampes enfermées et le réglage des lampes à l'air libre, la portée des particules, les objets
  sans forme (revus à 3 s, 15 s, 60 s, puis une fois par minute), les grands corps.
- `vr_fluidite_v199.gd` : les trois modes (détail maximum, optimisée, priorité fluidité), les
  modèles « casque » plus légers de `res://allege/`.
- `allege_loin_v211.gd` : les modèles simplifiés de loin, fabriqués après le chargement.
- `cache_v215.gd` : ce que cachent les Racines et le dessus des îles flottantes.
- `veille_v218.gd` : la mise en veille de ce qui est loin.
- `occlusion_v232.gd` : le relief qui cache ; V248 : troué aussi par ce qui arrive sous terre après sa pose.

## Le casque simulé (V281) et l'état des lieux du 25 décembre
- `audit_fluidite.py` (sans carte graphique) : 55 à 68 millions de triangles « autour du joueur » partout,
  parce qu'il compte la végétation de toutes les îles sans savoir ce que la distance cache : il ne tranche pas.
- Les seuls modèles importés lourds (huit .glb faits par une IA, 0,6 à 2,1 millions de triangles chacun, au
  village) ont déjà leur version « casque » (V203, `res://allege/`). Blender n'aiderait que la version PC et le
  chargement ; tout le reste est bâti par le code (son poids vient du nombre, pas du détail).
- Pour mesurer sans le casque : le casque simulé (`10_casque_simule.bat`, ou la tournée `photos_casque281.json`).
  Ses chiffres de carte graphique sont proches du casque ; le processeur de rendu travaille un peu plus (deux
  passes au lieu d'une). Le recaler sur une vraie balade au casque.
- (V282) Mèche ajoute une OmniLight sans ombre qui suit le joueur dès le prologue (portée 3 à 6,5 m) ; le robot
  du prologue une autre, et ses comètes une petite lampe chacune le temps de leur vol (au plus 5 à la fois).
  À surveiller au casque, mais c'est le prix d'une lumière éclairée : pas d'ombre, peu de pixels couverts.
- (V284) La veille (V218) reste éveillée sur Ysmara et Maréa : 117 habitants au ralenti là-bas, aucun habitant lointain
  à chaque image (avant : tous). Pas encore mesuré au casque.
