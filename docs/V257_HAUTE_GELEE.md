# V257 — Haute-Gelée, l'île du royaume des Blobs

Demande (8 décembre 2026) : « il restait encore un peuple à mettre sur la nouvelle planète : une grande île
flottante où l'on accède par un point de téléportation, l'île du royaume des Blobs ; c'est eux qui gouvernent
le monde secrètement ».

Les choix de l'auteur : l'île flotte **haut dans le ciel, vue de partout** ; le téléporteur sera **caché,
trouvé grâce à des indices dans les quatre villes** ; l'allure des Blobs : **B et C, en deux castes** (trois
croquis proposés, `tests/outils/croquis_blobs.sh`) — les **Dignitaires** (B : brillants comme des bonbons,
l'air entendu, chapeaux, perruques, cape d'hermine) vivent dans la ville et au palais ; les **Anciens** (C :
nacrés, un seul grand œil, ils flottent, des anneaux de lumière autour), cachés dans la salle secrète,
gouvernent vraiment — même le roi ne le sait pas ; sur l'île : le palais royal, la salle secrète, une ville
de Blobs, une quête sur leur secret.

Le chantier en trois versions :
1. **V257 (celle-ci)** : l'île dans le ciel et la ville des Dignitaires.
2. **V258** : le palais royal et la salle secrète des Anciens.
3. **V259** : la quête du secret (les indices des quatre villes ; le cercle du cratère devient caché).

## L'île (`planete_v222/ile_blobs.gd`)

À 430 m au-dessus du cratère des Arrivées (un peu au nord-ouest du vaisseau) : un plateau d'herbe de 150 m de
rayon posé sur une montagne renversée de 175 m (de la roche mauve en strates, 26 massifs de cristaux qui
luisent la nuit), une couronne de nuages, six îlots qui flottent autour en se balançant. On la voit de Pogo,
de Mycélia, de partout.

- **La place de la Grande Gelée** : la fontaine et la statue d'or du roi Gloup XIV (« Et au-dessus de lui,
  ceux qui voient », en tout petit sous la plaque), quatre bancs, huit réverbères à ampoule.
- **Trois rigoles** partent de la fontaine et tombent dans le vide en **trois cascades** qui deviennent nuage
  (une eau qui coule, dessinée par un petit shader).
- **Douze maisons en goutte** (la forme des Blobs : brillantes, pastel, une porte ronde, des hublots, une
  cheminée, un pompon d'or) : on entre chez chacun.
- **Quatre boutiques** : la confiserie « À la Gelée Royale » (Dame Pectine), la chapellerie (Maître Agar), la
  Poste des Nuages (Gommette), la Bibliothèque des Bulles (le Professeur Colloïde).
- **Le palais** au nord : un grand dôme bleu roi et or, deux petits, des flèches, un balcon, une cour fermée
  par une grille d'or (fermée : ordre du roi ; V258 l'ouvrira). Ses jardins (des haies en boules).
- **Le cercle de lumière** au bord sud (on arrive là, on repart de là), **trois belvédères** avec une
  longue-vue (chacune montre une ville d'en bas… un peu trop bien), une **balustrade** blanche tout autour.
- 120 arbres-pompons en bosquets, 700 fleurs, quatre mares de gelée (rose, menthe, citron, lilas) : dessinés
  en MultiMesh (peu à construire, peu à dessiner).
- La construction : douze morceaux et un maillage par image (212 ms en tout, 27 ms au plus).

## Les Dignitaires (`pnj/pnj_blob_v257.gd`, `pnj/blobs_habitants_v257.gd`)

Pas de squelette : un corps en goutte, verni ; ils glissent en ondulant, sautillent quand ils sont pressés,
respirent, se dandinent en parlant. Douze, tous adultes : le Grand Chambellan Gélon, le Capitaine Gelbert, les
gardes Flan et Mousse, Dame Pectine, Maître Agar, Gommette, le Professeur Colloïde, Son Excellence Glucose
(ministre des Affaires d'en Bas), Lady Glycérine, Nappage (le gardien des cascades), Bulle (le jardinier).
Polis jusqu'au bout de la gelée, ils appellent Ysmara « le Dessous » et laissent échapper des indices
(la lettre au sceau en forme d'œil, la salle sous le palais, « Ce que voient les Anciens »…).

## Le cercle de lumière (`planete_v222/blobs.gd`)

Dans le cratère, à 38 m du vaisseau : des dalles pâles, un anneau de runes, cinq pierres levées. « E : entrer
dans le cercle de lumière » : un fondu, et l'on est sur l'île. Le cercle jumeau redescend. Pour l'instant il
marche dès le début (pour visiter l'île) ; la quête (V259) le cachera.

D'en bas, la première fois qu'on passe dessous : « Lève les yeux… ». Qui tombe de l'île (par-dessus la
balustrade) est rattrapé par un nuage et reposé sur l'herbe.

## Les essais

`95_ysmara_blobs` (quatrième morceau de la base, après `95_ysmara_aiguilles`). Les vues d'atelier « hg_… »
de `rendu_planete.sh`.
