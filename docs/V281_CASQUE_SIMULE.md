# V281 — Le casque simulé (mesurer la fluidité sans le casque)

Demandé par l'auteur : « un simulateur de casque, le jeu se lance en double, pour réaliser des tests sans le
casque ».

## Ce que c'est

`pcvr/scripts/casque_simule_v281.gd`. Lancé avec l'argument `--casque-simule` (jamais dans le jeu PC), le jeu
sur l'écran dessine ce que dessinerait le casque :
- **deux images, une par œil**, chacune à la taille d'image du casque : celle que le vrai casque a demandée la
  dernière fois qu'il a lancé cette copie du jeu (notée dans `user://casque_reel.cfg` par
  `main._init_native_xr`, V281), sinon 2064 × 2208 (l'écran d'un œil du Quest 3) ; les yeux écartés de 6,4 cm,
  le champ de vision du Quest 3 (96° en hauteur) ;
- **avec les réglages du casque** : le lissage et les ombres choisis au lancement (`main._configure_quality`),
  la fluidité VR (`vr_fluidite_v199.gd` : modèles « casque », seuil de détail, ombrage des recoins coupé ;
  elle traite le casque simulé comme le casque), le rendu fovéal (le bord calculé un point sur quatre, tout au
  bord un sur seize, comme le réglage du casque de la V199) ;
- la fenêtre montre les deux yeux côte à côte ; elle ne dessine plus le monde elle-même ; on joue au clavier et
  à la souris.

La sonde (`tests/memoire/outils/sonde_vr_ecoute.gd`) additionne le temps de la carte graphique des deux yeux :
le journal (`journaux\casque_simule.txt`) se lit avec `tests/outils/lire_ecoute.py`, comme une balade au
casque.

## Les deux façons de s'en servir (Mondes_de_Travers_controle)

- **`10_casque_simule.bat`** : on joue soi-même, sans le casque ; la sonde écoute.
- **La tournée** : un paquet de photos avec `"casque": true` (`photos_pc.gd` appelle
  `main.demarrer_casque_simule_v281`), lancé par `3_photos.bat` : le jeu passe tout seul aux endroits de la
  liste et mesure à chacun le temps de la carte pour les deux yeux. `photos_casque281.json` : le village,
  Montjoie, Ombrelac, Hautefond (le port), les Nuées (quatre directions chacun), Maréa (Grand-Ponton, le Faré
  de Lagon-Clair le jour et à la Veillée, Mille-Lanternes, sous l'eau).

## Ce qui diffère du vrai casque

Le casque dessine les deux yeux d'une seule passe (le tri des objets une fois) ; ici, deux passes : le
processeur de rendu travaille un peu plus, la carte à peu près autant. Pas de transmission vers le casque
(Link), pas de déformation des lentilles. Les chiffres se recalent sur une vraie balade au casque.

## Aussi

- `tests/series/97_casque_simule.gd` : il se monte (deux yeux à la taille notée, caméras écartées de 6,4 cm
  qui suivent celle du jeu, rendu fovéal, réglages recopiés, fenêtre sans monde), il additionne le temps des
  deux yeux, il se démonte ; la fluidité VR le reconnaît.
- Les conseils de casque d'un article sur DCS (relus avec l'auteur le 26 décembre) : seule la résolution de
  rendu de Meta Quest Link changerait la fluidité ; le rendu fovéal est déjà allumé (V199) ; bloquer les
  images à 72 dans le panneau NVIDIA ne sert à rien avec OpenXR.
