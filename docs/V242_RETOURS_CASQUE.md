# V242 — les retours de la balade au casque (3 décembre au soir)

L'auteur a fait un tour au casque avec la V241 (la sonde des à-coups en marche). Ses retours, et ce qui a
été fait.

## « Je n'arrivais plus à enlever les armes, j'en avais plein dans les mains »
`main._on_equip_v28` retirait l'arme précédente de la main droite avec `queue_free()`, puis ajoutait la
nouvelle sous le même nom (`Arme_VR_v28`). L'ancienne restant dans la scène jusqu'à la fin de l'image, Godot
renommait la nouvelle ; au changement suivant, `get_node("Arme_VR_v28")` ne la trouvait plus, et elle
restait. Chaque changement d'arme en ajoutait une. Maintenant l'ancienne quitte la main tout de suite
(`remove_child`), et toute arme marquée (`arme_vr_v242`) est retirée.
Essai : `35_vr` (quatre armes prises coup sur coup : une seule en main ; mains nues : plus rien).

## « Quand on active le menu, il n'est pas mis en avant, il peut être caché »
Le panneau du menu est posé à 1,8 m devant soi ; un mur, un arbre, un habitant ou le tableau de bord du
rover plus près le cachaient. Chaque morceau du panneau se dessine maintenant par-dessus tout
(`no_depth_test`), dans un ordre fixé (le cadre, le fond, le bandeau et les filets, la ligne choisie, les
textes : le contour puis la lettre ; le rayon et son point). `menu_v8._premier_plan_v242`.
Essai : `35_vr`.

## « La voiture de la nouvelle planète : j'étais beaucoup trop bas, même en mode assis »
Le rover posait l'origine du joueur 0,55 m sous le siège, sans tenir compte de la hauteur du casque dans
la pièce ni du socle du mode assis (qu'il écrase en plaçant l'origine lui-même). Assis dans sa pièce, on
avait les yeux à peine au-dessus du siège. Maintenant la hauteur du casque est prise en montant, et les
yeux sont à 80 cm au-dessus du siège (`YEUX_SIEGE`), au-dessus du volant, quelle que soit la taille ou la
posture ; la tête garde ses vrais mouvements.
Essai : `95_ysmara_rover` (casque à 1,15 m et à 1,75 m dans la pièce : les yeux à 0,80 m du siège).

## « Toujours les rectangles quand on regarde les îles du bas de très haut »
L'océan animé est un carré (1,6 km au casque, 2,4 km au PC) qui suit le joueur. De haut, on voyait son
bord ; au-delà, plus de mer : les sols carrés des îles lointaines (leurs fonds marins, clairs) posés sur du
vide sombre. Quatre bandes de la même eau entourent maintenant le carré jusqu'à environ 12 km, enfants de
l'océan (elles le suivent, se cachent avec lui) ; le long de la couture, leurs sommets tombent sur ceux du
carré, la houle les soulève ensemble. Hors de la carte des rivages, l'eau est celle du large (avant, le
bord de la carte se serait étiré). `main._mer_au_loin_v242`, `shaders/water.gdshader`.
Essai : `79_beaute_mer`. À revoir au casque, de haut (une île flottante, l'aéronef).

## « Je n'ai pas réussi à sauter dans le vide de la ville des jeux »
Pile-ou-Face, sur l'Île Perchée. Le journal montre l'auteur au bord est et sud-est de l'île, sans parachute
(il en a pris un ensuite aux Nuées, et son saut là-bas s'est bien passé). Sans parachute, le bord retient le
joueur : c'est voulu, mais rien ne le disait. Essayé en casque (simulation) depuis quatre directions et
depuis le kiosque : avec un parachute, on saute partout. Maintenant, retenu au bord d'une île flottante sans
parachute, on lit : « Le vide, là, sous vos pieds ! Sans parachute, on ne saute pas. Le kiosque du Saut des
Nuées en prête un : au bord de l'île, côté nord-ouest. » (au plus une fois toutes les 9 s, une petite
vibration). `parachute_v201.retenu_au_bord`.
Essai : `36_parachute` (le message, sa direction, pas de répétition ; en casque, du kiosque de Pile-ou-Face
vers le vide : la chute libre).

## La fluidité de la balade
71 images par seconde en médiane (72 voulues), la carte graphique en retard 24 % du temps ; chiffres et
lieux dans `tests/memoire/fluidite.md`. Le seul gros arrêt (1,4 s, une minute après le chargement) vient de
l'allègement du lointain : il signale désormais à la sonde toute étape de plus de 50 ms (lire ou poser, le
nom du maillage, sa taille). On saura lequel à la prochaine balade.
