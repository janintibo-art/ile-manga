# V223 — Mycélia, la cité-champignon des Nyctals

Le premier peuple d'Ysmara et sa ville, dans la jungle lumineuse. Les autres peuples (désert de cristal,
banquise, récifs du vide) viendront ensuite, région par région.

## Où c'est

À l'ouest du cratère des Arrivées, à neuf cents pas : on marche vers le soleil couchant, on passe le
**totem** (Nacre y guette), puis l'**allée des lanternes** mène à la place. La ville est posée sur un
plateau dessiné dans la carte d'Ysmara (`tests/outils/planete_carte.py`, `VILLES`) : la carte livrée avec
le jeu a été refaite. Un message accueille la première visite.

## La ville (`planete_v222/mycelia.gd`)

- l'**Arbre-Mère**, au centre : 38 m de haut, ses lanternes sont des fruits ; la place pavée, trois bancs,
  le bassin ;
- **neuf maisons-champignons** en arc de cercle, une par habitant, chacune avec sa porte, ses hublots qui
  luisent et sa lanterne sur pied ;
- l'auberge **« La Spore qui chante »** (un comptoir, trois tables-souches, dehors : la salle « pousse
  encore »), le **marché** (trois étals), l'**atelier** du lanternier, le **jardin des spores** ;
- la nuit, les lamelles, les hublots et les lanternes luisent plus fort et les lanternes sur pied
  éclairent le sol (de petites lumières sans ombre, éteintes le jour).

Toute la ville tient en quelques maillages (un par matière) et se construit pendant le voyage (une cinquantaine de millisecondes).
Les arbres sauvages ne poussent ni dans la ville ni sur l'allée.

## Les Nyctals (`pnj/mycelia_habitants_v223.gd`, `planete_v222/nyctals.gd`)

Un peuple de la nuit : la peau sombre (indigo, prune, bleu-vert), pas d'antennes. Ils appellent le
visiteur « Marche-au-Soleil », comptent en récoltes et parlent par images de lumière, de spores et de
racines. Neuf habitants, avec le même cerveau que ceux de notre monde (mémoire, humeur, amitié, cadeaux,
rumeurs, vie réglée par l'heure) :

| Qui | Rôle | Où le trouver |
|---|---|---|
| Sorgho | gardien de l'Arbre-Mère | sur les bancs de la place |
| Lueur | aubergiste | au comptoir (boutique : tisane de lune, gâteau de lune, hydromel) |
| Ombelle | marchande de spores | au marché (boutique : champignons, poussière, potion de sève) |
| Luciole | tailleuse de cristaux | au marché (boutique : éclats de cristal, cristaux astraux, lanterne) |
| Phosphore | lanternier | à l'atelier (la quête) |
| Mousse | jardinière des spores | au jardin |
| Nacre | guetteuse | au totem, à l'entrée |
| Tamis | conteur | au bassin, à l'auberge à midi |
| Braisette | une enfant curieuse | un peu partout (elle se couche à 22 h) |

Chaque soir, de 21 h à 1 h, la **Veillée** : ils se retrouvent sous l'Arbre-Mère. Ils naissent un par
image pendant le voyage (pas de saccade) et s'endorment avec Ysmara quand on rentre chez nous.

## La quête du lanternier

Cinq lanternes éteintes (un fruit gris au bout d'un pied de bois) sur les sentiers autour de la ville, en
rond, à deux cents pas. « E : rallumer la lanterne » (la gâchette dans le casque) : elle s'allume, ambre,
et éclaire le sentier. À la cinquième : 40 pièces, une lanterne de fée, trois éclats de cristal, et
Phosphore change de discours. L'avancement est sauvegardé (clé « nyctals » de la sauvegarde d'Ysmara).

## Technique

- Chaque place (banc, étal, comptoir…) a son propre point de chemin : un habitant s'arrête exactement à
  sa place, debout comme assis.
- `planete.gd` crée le chef d'orchestre des Nyctals quand Ysmara se construit, le montre et le cache avec
  elle, et lui donne la main à chaque image.
- `main._trouvailles_v218()` reçoit `mycelia` (ville visitée) et `lanternes_mycelia` (quête finie).
- Tous les textes sont traduits (anglais, espagnol) : 153 entrées.

## Essais

`tests/series/95_ysmara_mycelia.gd` (32 contrôles) : la ville après le voyage, son plateau, ses points
reliés, ses portes, les neuf habitants, leurs places à 10 h et à la Veillée, les boutiques, la quête des
cinq lanternes et sa récompense, la sauvegarde, le retour. Images d'atelier :
`bash tests/outils/rendu_planete.sh DOSSIER mycelia` (aussi `mycelia_place`, `mycelia_haut`,
`mycelia_nuit`).
