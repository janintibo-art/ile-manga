# V221 — Les coups spectaculaires

La V219 a refait la magie ; cette version refait les coups d'arme avec la même exigence : rien de droit,
rien de parfaitement rond, rien d'uni.

## Ce qui change à l'écran

| Moment | Avant | Maintenant |
|---|---|---|
| Un coup qui porte | un anneau parfait, des étincelles en traits droits | une **entaille de lumière** dans le sens du coup (un croissant fin, au fil blanc de chaleur, qui se dessine d'un trait puis s'efface par où il a commencé), des éclats que l'air tord, la signature de l'âme de l'arme |
| Un coup critique | un second anneau | une seconde entaille **en croix**, une vague irrégulière au sol |
| Le coup chargé | un croissant uni et pâle | une **lame d'énergie** : deux croissants au fil vif, dont le corps se déchire en filets, et une poussière de lumière semée dans son sillage |
| L'attaque tournoyante | deux disques unis, un cercle parfait au sol, six bouffées carrées | **deux anneaux de deux bras** qui se poursuivent en spirale, la poussière soulevée, une vague au sol |
| Le coup plongeant, le coup final, l'ennemi qui tombe | des cercles parfaits au sol, des pastilles de poussière | des **vagues irrégulières** au sol, une poussière que l'air roule |
| La traînée de la lame | un voile uni | un **ruban vivant** (un coup de pinceau), et une fine poussière de lumière semée par la lame |
| La mort d'un ennemi | il se couche et rapetisse | il **se consume** : un front de braise le parcourt et le change en une forme de lumière (en charbon veiné de braise s'il brûlait, en glace s'il était gelé), puis il s'en va pour de bon, rongé d'un côté d'abord, en poussière que le souffle emporte |

## Comment c'est fait

- `pcvr/scripts/coups_v221.gd` : le module. Il ne calcule rien image par image : des matières animées par
  la carte graphique, des jets de particules de la carte graphique (ceux de `magie_v219.gd`, dont il
  emprunte la boîte à outils : `_gerbe`, `_proc`, `_eclat`, `_onde`, `_lumiere`, le bruit).
- `pcvr/shaders/coups_v221/ruban.gdshader` : **une seule matière** pour l'entaille, la lame d'énergie, les
  bras de la tournoyante et la traînée — le « ruban » : un fil vif d'un côté, un corps de la couleur de l'âme
  de l'arme qui s'assombrit et se déchire en filets de l'autre, que le temps défait. Mélange ordinaire (pas
  additif) : sa couleur tient en plein soleil.
- `consume.gdshader` (posé par-dessus la matière du corps) puis `cendre.gdshader` (qui la remplace) : les
  deux temps de la mort d'un ennemi. Le second ronge vraiment le corps (rien n'est dessiné là où le front
  est passé ; son ombre part avec lui).
- La lame d'énergie et les anneaux sont des bandes dont la coupe est un « V » couché : vues de dessus, de
  côté ou par-derrière (dans le casque, on est derrière sa propre lame), elles gardent de l'épaisseur.
- De tout près (dans le casque, l'ennemi est à un bras), l'entaille est plus petite et plus douce : elle ne
  barre pas la vue.

## Les branchements

- `combat_fx_v129.gd` : `impact`, `slash_wave` et `whirl` passent par le module quand il est prêt ; le poids
  du coup (l'arrêt d'un instant, la secousse, la vibration des manettes) reste là. Sans le module, ou sans
  la magie de la V219, les effets d'avant servent encore.
- `faune_v132.gd`, `monstres_v36.gd`, `sombreval_v121.gd` : préviennent le module quand un ennemi meurt.
- `coups_v141.gd` : l'onde de choc du coup plongeant, la vague du coup final et la poussière d'un ennemi
  qui tombe passent par le module (les éclats de pierre, la fente au sol, la secousse et le bruit restent).
- `trainee_v34.gd` : la traînée prend la matière du module, dure un peu plus (0,36 s au lieu de 0,24) et
  sème sa poussière.
- `hero_v28.gd` : les six bouffées carrées de la tournoyante ne sont plus lancées.

## Juger l'effet sans le jeu

    bash tests/outils/rendu_coups221.sh DOSSIER [tout | impact | ames | lame | tourbillon | sol | mort | trainee] [jour | nuit] [deux | apres | avant]

Des images d'atelier, avant et après, et des planches. Le serveur des tests n'a pas de carte graphique :
ces images passent par le moteur de rendu simplifié, pas par celui du jeu (les couleurs vives y sont un peu
plus ternes, la lueur plus faible).

## Les essais

`tests/series/61_coups_spectacle.gd`.
