# V244 — les épaules qui se coupaient

Demande de l'auteur (4 décembre) : « il y a encore des personnages qui ont un bug au niveau de l'épaule,
elle se coupe presque lorsqu'ils lèvent le bras, c'est le cas du DJ de l'île de départ ; il faudrait une
grosse vérification là-dessus ».

## Ce qui se passait
Les corps des habitants (corps_v64) sont déformés par « skinning linéaire » : un sommet de l'épaule suit
un mélange de deux os, la clavicule (ou le buste) et le bras. Quand le bras tourne beaucoup (bras levés
de la danse du DJ, poing en l'air : 150 à 170°), le mélange de deux positions très éloignées tombe au
milieu de la corde, près de l'articulation : l'épaule s'écrase, le haut du bras semble détaché du buste,
le tee-shirt se pince en une ligne. Le modificateur Epaules64 (V77), qui monte la clavicule avec le bras,
n'enlevait qu'une partie de l'angle.
Mesure (98_bras, peau recalculée sur le processeur) : bras levés, une quarantaine de sommets de l'épaule
se retrouvaient à moins de la moitié de leur distance à l'articulation (jusqu'à 6 %).

## La correction : l'os mi-bras
- `corps_v64.ajouter_demi` : deux os de plus, LeftArmDemi64 et RightArmDemi64, enfants de la clavicule,
  au repos à la place du bras ; la peau (et les vêtements, les vêtements amples) y est liée comme au bras.
- `corps_v64.demi_poids` : un sommet mélangé buste-bras passe par le mi-bras (à moitié bras : tout
  mi-bras ; entre deux : un mélange buste/mi-bras ou mi-bras/bras). Chaque mélange ne couvre plus que la
  moitié de l'angle. La somme des poids ne change pas ; l'avant-bras et la main ne changent pas. Calculé
  une fois par maillage (gardé avec ses données).
- `Epaules` (le modificateur) : à chaque image, le mi-bras prend la moitié de la rotation du bras.
- `monstre_v121` : les maillages en cache reçoivent aussi leurs os mi-bras.
Tous les habitants, compagnons, figurants et monstres à vrai corps en profitent (tous passent par
corps_v64). Coût : deux os et deux interpolations par personnage proche.

## Essais
98_bras (trois corps : un homme, une femme, un vieil homme ; bras levés et poing levé) : les os mi-bras
existent, la peau y est liée, les poids gardent leur somme, le mi-bras tourne de la moitié du bras,
l'épaule garde son volume (moyenne 1,03 au lieu de 0,98) et plus aucun sommet n'est écrasé de moitié
(0 au lieu de 24 à 41 ; au plus près 0,65 au lieu de 0,06).
Images d'atelier : `tests/outils/rendu_epaules.gd` (argument « sans » : sans Epaules64, pour comparer).

## Reste à voir
Les vêtements superposés (une tunique sans manches sur une chemise, chez Hugues de Montjoie) ont une
emmanchure en dents de scie : la chemise dépasse un peu. C'était déjà là au repos ; ça se voit un peu plus
maintenant que l'épaule a retrouvé son volume.

## V245 — le creux à côté de l'épaule
Retour de l'auteur sur la V244 : « c'est mieux, mais il y a toujours un petit creux en haut à côté de
l'épaule ». Bras levés, la clavicule restait en place : entre le cou et le bras dressé, le haut de l'épaule
formait une vallée. Dans la réalité, l'omoplate monte avec le bras (on hausse un peu les épaules).
- `Epaules` : la clavicule tourne davantage (K 0,6 au lieu de 0,5, jusqu'à 75° au lieu de 55°) et l'épaule
  se hausse (HAUSSE : jusqu'à 4 cm, bras tout en haut ; rien au repos).
- 98_bras : l'épaule se hausse de 2 à 4,5 cm bras levés, pas du tout au repos ; le volume moyen reste entre
  0,9 et 1,25 (la moyenne seule ne départage plus avant et après : la hausse étire aussi les anciens poids) ;
  toujours aucun sommet écrasé de moitié.
