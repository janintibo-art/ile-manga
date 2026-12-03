# V241 — Les sons, première partie : les cris des bêtes, et l'atelier des sons

Premier lot du grand chantier des sons (demandé le 3 décembre : « les sons et bruitages d'abord ; on prendra
le temps qu'il faudra, c'est le rendu qui compte »). Tout est fait par calcul, sans rien télécharger, dans un
atelier rangé dans `tests/outils/sons/`. Les volumes du jeu ne changent pas : chaque nouvelle famille est réglée
au niveau de l'ancienne.

## Une erreur corrigée en route
L'audit avait conclu que tous les bruitages étaient faits par calcul. C'était faux : `www/assets/sons/CREDITS.txt`
le dit, les pas, les coups, les portes, les coffres, ce qu'on ramasse (V50), et une partie des chats et des
chiens sont de **vrais enregistrements** (CC0 : Kenney, recueils de lavenderdotpet, Ben Burnes…), découpés et
filtrés. Les refaire par calcul aurait été un recul : ces familles ont été rendues telles qu'elles étaient.
Les scripts `pas.py`, `coups.py`, `objets.py` restent dans l'atelier : ils serviront aux sons qui n'existent pas
encore (le chantier des objets : tiroirs, chaises, seaux…). **Avant de refaire un son, lire CREDITS.txt et le
script d'origine (`pcvr/tools/generate_*`).**

Restent refaites les bêtes dont les cris étaient déjà calculés (V75, V76, V132–V140 : des notes trop pures).

## Ce qui a été trouvé (l'audit)
- 483 familles de bruitages, 1 063 fichiers ; 117 familles n'avaient qu'un seul son (toujours le même).
- Les spectres montraient des bêtes trop pures : des notes parfaitement régulières (on entendait un synthétiseur).

## L'atelier (`tests/outils/sons/`)
| Fichier | Rôle |
|---|---|
| `synth.py` | les briques : bruits, filtres (dont un passe-bande qui glisse sans à-coups), synthèse modale (bois, bois creux, pierre, métal, plaque, verre), grains, bulles, éclaboussures, voix vivante (source glottique avec gigue, chatoiement, rugosité, vibrato, dans des formants qui bougent), pièce (réverbération), écriture .ogg au niveau des anciens sons |
| `audit.py` | les mesures de tous les sons (durée, force, brillance, part de bruit, usages) |
| `planche.py` | des planches de spectrogrammes, pour voir les sons qu'on ne peut pas écouter ici |
| `pas.py` | les pas : talon puis pointe ; herbe, sable, pierre, bois (qui grince une fois sur quatre), cendre, eau ; 8 variantes chacun |
| `coups.py` | les coups : claquement + poids (un grave qui chute) + matière + air ; lames qui fendent l'air (le souffle suit la vitesse, le fil siffle) ; 12 familles |
| `objets.py` | portes, grille, serrure, coffres, dalle qui glisse, caisse/tonneau/panier/jarre qui se brisent (les morceaux rebondissent), ramasser (pièces, gemmes) ; 15 familles |
| `betes.py` | 30 familles de cris (les quatre qui contenaient des enregistrements — miaou, chat_miaou, aboiement, grenouille_coasse — sont gardées) : oiseaux (mouette, pigeon, corbeau, hibou, effraie, poule, coq, canard, caneton, perroquet, macareux, héron), mammifères (chat, ronron, chien, molosse, mouton, bouc, aurochs, cheval, cochon, sanglier, ours, loup, renard, cerf, rat), grenouille ; et les mouettes de l'ambiance |

Relancer un script refait ses sons à l'identique (graines fixes).

## Pour juger
La page « Banc d'écoute des sons » (un artefact) joue l'ancien et le nouveau côte à côte. L'auteur écoutera dans
le jeu ce week-end et notera les retouches.

## Les tests
`tests/series/59_pieds.gd` : toutes les variantes des cris refaits sont trouvées, un pigeon roucoule. Les nouveaux fichiers doivent être importés dans la copie de test (voir `tests/memoire/pieges.md`).

## La suite (V242)
Les monstres (menaces, morts), la magie, l'interface, puis les ambiances des lieux et les oiseaux de fond.
