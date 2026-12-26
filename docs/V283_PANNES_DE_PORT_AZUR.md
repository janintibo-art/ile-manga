# V283 — La grande histoire, chapitre 1 : « Les pannes de Port-Azur »

La trame : `docs/TRAME_FIL_DES_LUMIERES.md`. Le prologue : `docs/V282_PROLOGUE.md`.

## Ce qui se passe

La quête arrive toute seule dès que le prologue est fini (et que Mèche a dit son mot sur Port-Azur).

1. **Anselme**, le gardien du phare, compte les lumières chaque nuit depuis quarante ans. Depuis neuf nuits, il en
   manque : douze réverbères, de la plage jusqu'au bout du quai. Pendant tout le chapitre, ils sont vraiment
   éteints : le verre vide, un autocollant « LUEURS & CIE — COLLECTÉ » sur le poteau ; et le phare éclaire deux
   fois moins loin.
2. **Le dernier réverbère éteint**, au bout du quai : on l'examine, Mèche lit l'autocollant (« Merci de votre
   compréhension. Notez-nous ! »).
3. **Les témoins** : le brigadier Lefort (il a mis une étoile sur cinq, et un commentaire), Toni (ses cent vingt
   ampoules), Hortense (« Vingt-deux heures. Pas vingt-deux heures une. » : c'est une machine, et ce soir, elle
   vient pour le phare).
4. **La garde du phare** : le soir, à partir de dix-huit heures, on monte à la galerie (en parlant à Anselme, ou
   par la porte : un fondu, « Trois cent vingt marches plus tard… »). Là-haut, on attend quelques secondes, puis
   **le ciel s'accélère** jusqu'à vingt-deux heures pile, et la cloche sonne.
   - **Huit Ramasseurs**, de petits robots, trois à la fois : ils tournent autour de la lanterne et boivent sa
     lumière. On en regarde un (en VR : on le montre de la main droite), il est entouré d'un cercle, et Mèche
     lui lance une étincelle (E, le clic, la gâchette) : il vrille et tombe à l'eau (« JE SAIS NAGER. … NON. »).
     Le phare retrouve un peu de force à chaque robot touché.
   - **Le grand collecteur** revient, avec un « bocal familial » : il boit le phare tout entier. Les étincelles
     rebondissent (« CE BOCAL EST GARANTI DEUX ANS. ») jusqu'à ce que le bocal soit plein : là, il clignote cinq
     secondes, Mèche crie « MAINTENANT ! », et une étincelle le fait éclater. Trop tard : il se vide un peu et
     recommence.
   - **L'éclat** : toutes les lumières sortent d'un coup et rentrent chez elles en longues comètes au-dessus du
     port ; les réverbères se rallument un par un ; le phare éblouit ; le robot tombe à l'eau et perd son registre.
   - Si le phare s'éteint, Anselme allume la lampe de secours et on recommence (ils boivent moins vite à chaque
     essai). Si l'on redescend, tout s'arrête, et l'on peut revenir. L'heure est arrêtée pendant la garde.
5. **Le registre**, tombé sur la galerie. Anselme le lit : « Flammes de bambou : cinq. État : neuf. Livrées :
   Entrepôt 9 » (les sœurs de Mèche sont entières) ; et « Objectifs prioritaires : les lumières anciennes. Le
   Grand Cristal d'Atlantide. Le Cœur-de-Pierre. La Flèche d'Astralys » (le chapitre 2).

Récompenses : 40 pièces, 15 de réputation à Port-Azur, + 1 d'endurance, le titre « Veilleur de Port-Azur ». On garde le
registre. **Mèche reçoit un monocle** (l'œilleton de l'ancienne lentille) : elle éclaire plus loin. Et le phare porte
plus loin qu'avant.

Après, la galerie reste ouverte : Anselme propose d'y monter le soir, la porte s'ouvre aussi le jour.

Neuf habitants parlent des pannes pendant le chapitre et des lumières revenues après (Lucas, Rosalie, Bruno, Léon,
Nina, Lefort, Toni, Hortense, Anselme).

## Le phare

`port_azur_v56.gd`, `_headland`. On y monte, et on le voit de près :

- une vraie galerie de 1,60 m de large, dallée, portée par des corbeaux de pierre, un garde-corps à deux lisses, la
  trappe de l'escalier ; la lanterne et ses montants ; la **lentille de Fresnel** qui tourne avec le feu ;
- quatre marches jusqu'à la porte (elle était à un mètre au-dessus du sol), son encadrement de pierre, sa lanterne ;
- corrigé : la porte et les petites fenêtres étaient à moitié dans l'épaisseur du mur ; **les faisceaux étaient à
  l'envers** (larges à la lanterne, pointus au loin) et d'une couleur unie : ce sont maintenant deux cônes de lumière
  douce, de la lanterne vers le large (`shaders/faisceau_phare_v283.gdshader`), qui s'effacent tout près de nous
  pour ne pas mettre de voile devant les yeux, sur la galerie ;
- Anselme se tient au pied des marches (avant : à un mètre en l'air, devant la porte).

`phare_force` : 1 comme d'habitude, 0,55 pendant les pannes, 1,2 après ; la garde le fait varier.

## Comment c'est construit

- `histoire/chapitre1_v283.gd` : les étapes, les réverbères volés (`VOLES`), la porte, monter et redescendre, le
  ciel qui s'accélère (`_ciel`, `_pile`), les répliques de Mèche, le résumé, les cibles de la carte.
- `histoire/garde_phare_v283.gd` : la garde (phases ramasseurs, entracte, grand, éclat, fini, raté), la visée
  (`vise`), l'étincelle (`tirer`), le mur invisible au-dessus du garde-corps, les comètes vers les réverbères.
- `histoire/collecteur_v282.gd` : la taille, le bocal plus gros, `boire` (un filet de lumière doux,
  `shaders/filet_lumiere_v283.gdshader`), `tomber`, `casser_bocal` ; les comètes des longs vols ont une traîne d'un
  seul tenant.
- `histoire/meche_v282.gd` : `etincelle`, `monocle`.
- `histoire_v282.gd` : le chapitre s'enchaîne au prologue ; E, le clic et la gâchette passent par `capte_tir` et
  `vr_tick` pendant la garde (`main._interact_v28`, `hero_v28.attack`, `main._vr_actions_v28`) ; `testeur`.

## Le mode testeur

F8, « Les quêtes », « La grande histoire : jouer un moment, tout de suite » : le prologue ce soir à la teuf ; le
chapitre 1 au pied du phare ; la garde du phare tout de suite ; le chapitre 1 fini. L'histoire de la partie repart du
moment choisi.

## Traductions

Anglais et espagnol (122 textes). Ramasseurs → Gatherers / Recolectores.

## Tests

`tests/series/98_trame_chapitre1.gd` : le démarrage tout seul, les douze réverbères éteints (et qui le restent la nuit
suivante), les témoins, la porte fermée le jour, monter, le ciel, les huit Ramasseurs (E, le clic, la gâchette), le
bocal (trop tôt, plein), l'éclat, les réverbères rallumés, le registre, redescendre, Anselme, le monocle ; puis la
galerie au calme, la sauvegarde et le rechargement (fini, et en pleine enquête), le mode testeur, le phare qui
s'éteint et le deuxième essai, la garde abandonnée, une partie neuve.
