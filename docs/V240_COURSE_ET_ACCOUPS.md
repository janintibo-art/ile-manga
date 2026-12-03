# V240 — La course dans le casque, la chasse aux à-coups

## La course dans le casque
L'auteur : « quand le personnage court, ça fonctionne au début et après impossible de courir ».
Le souffle (l'endurance) ne se rechargeait que dans le jeu à l'écran (`hero_v28.physics()` → `_regen`).
Dans le casque, le héros passe par `hero_v28.vr_tick()` : la recharge n'y était pas. Une fois à bout de
souffle, le verrou restait mis et la course était refusée pour toujours.
- `hero_v28.vr_regen()` (appelée par `vr_tick`) : au sol et sans courir, le souffle remonte au même rythme
  qu'à l'écran ; à 35 % le verrou saute et l'on peut de nouveau courir.
- `tests/series/35_vr.gd` : à bout de souffle, on marche, le souffle revient (en 1 s environ), on recourt.

## La chasse aux à-coups (mesure seulement)
Après la balade du 2 décembre : 71 images par seconde en médiane, mais une seconde sur cinq contient une
image de plus de 20 ms. Avant de changer quoi que ce soit, on mesure qui les cause.
- `pcvr/scripts/lourd_v240.gd` : les tâches qui reviennent régulièrement notent leur durée quand elle
  dépasse une milliseconde : la sauvegarde automatique (toutes les 90 s), la veille, le cache, l'allègement
  du lointain, le relief qui cache, le sol d'Ysmara, les monstres, les maisons. Ces notes ne changent rien.
- La sonde du casque (`tests/memoire/outils/sonde_vr_ecoute.gd`) écrit une ligne ACCOUP pour chaque image en
  retard (plus d'une fois et demie le temps du casque) : sa durée, le travail du processeur, la cause, les
  tâches lourdes du moment, l'endroit. Et une ligne MOMENT quand notre monde s'endort (départ pour Ysmara) ou
  se réveille (retour), avec sa durée.
- `tests/outils/lire_ecoute.py vr.txt` : le bilan (les causes, les tâches, les endroits, les pires à-coups).

## La suite
Une balade au casque (le village, un aller-retour sur Ysmara) avec la sonde ; le bilan dira quoi alléger
en V241 (le village pour la carte graphique, un réveil plus doux au retour, ou une tâche précise).
