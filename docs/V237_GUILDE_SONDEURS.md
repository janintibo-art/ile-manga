# V237 — La Guilde des Sondeurs et la cordée

Deuxième étape du chantier des aventuriers d'Ysmara (V236 : le peuple et la ville ; V237 : la Guilde et
l'équipe ; V238 et suivantes : les donjons du Grand Gouffre).

## L'inscription (`planete_v222/guilde_sondeurs.gd`)
Chez Opale, à la Guilde de Vertige : « ★ Je voudrais m'inscrire à la Guilde des Sondeurs ». L'épreuve
d'entrée, c'est la quête de la V236 : les cinq plaques de descente perdues dans les récifs (« qui sait lire
les récifs sait remonter »). Les plaques rapportées, Opale grave le nom du joueur dans son registre et lui
donne la **carte de Sondeur** (un nouvel objet du sac) : il est **Première Corde**.

Les rangs sont les **Cordes** : Première, Deuxième, Troisième, Quatrième, Cinquième (0, 40, 120, 250, 450
points de Sondeur). Une montée de Corde se grave sur la carte (un message, Géode improvise un couplet).

## La cordée (`planete_v222/cordee.gd`, `allie_eclat_v237.gd`)
On va chercher les Sondeurs à leur table : « ★ Viens dans ma cordée ! ». Trois au plus. Sans carte, ils
refusent. On en renvoie un à la Guilde par Opale (« ☾ Renvoyer … ») ou en s'approchant de lui (E).

Ce sont les compagnons de Montjoie (`compagnons_v71.gd`, `allie_v71.gd` : suivre, attendre, se battre,
s'asseoir à bout de souffle, ne jamais mourir, bavarder sans couper la parole), avec le vrai corps de l'Éclat
(la crête, les éclats d'épaule, les yeux et les cristaux qui luisent plus fort la nuit) et une arme de
cristal. `allie_v71.gd` a reçu trois fonctions qu'un compagnon peut redéfinir : `_role()` (le comportement de
combat), `_clumsy()` (les maladresses comiques) et `_melee_stats()` (délai et dégâts d'un coup).

| Sondeur | Rôle | Arme | Ce qu'il fait |
|---|---|---|---|
| Onyx | le bouclier | masse et bouclier de basalte | beaucoup de souffle ; dit quand il a pris un coup pour toi |
| Druse | la soigneuse | bâton au cristal blanc | soigne le joueur, le bénit (+1 de force) |
| Fulgurite | la mage | bâton de cristal violet | la foudre en zone, tous les quinze secondes |
| Jais | l'éclaireuse | arc noir aux bouts de cristal | garde ses distances et tire ; prévient quand quelque chose approche |
| Grenat | le bretteur | « Dernière Parole », lame de cristal rouge | charge le plus gros |
| Tuf | le porteur | gros marteau | coups lents et lourds, beaucoup de souffle |
| Géode | le barde | diapason de cristal | chante une bénédiction de cordée (+1 de force), se bat |

Les Sondeurs ne quittent pas Ysmara : la cordée vit sous les Éclats ; quand on rentre chez nous, elle attend à
Vertige, et elle nous retrouve au retour. Pendant que l'on conduit le Bourlingueur, elle attend.
Leurs répliques (`pnj/sondeurs_textes_v237.gd`) : au départ, au retour, au combat, selon le lieu (Vertige, le
bord du Gouffre, les récifs, la nuit) et entre eux (quatorze petits échanges).

## L'épreuve de cordée
Chez Maître Silex, une fois inscrit : un **nid d'araignées de cristal** dans les récifs (`vertige.nid`, à
150 m de la ville), signalé par un fanion rouge. Quand on approche, cinq araignées et un golem en sortent.
Le nid nettoyé, Silex paie 40 pièces et 50 points : la **Deuxième Corde**. Si l'on s'éloigne à plus de 220 m,
le nid se referme (les monstres ressortiront au retour).

Évanoui sur Ysmara, on se réveille sur la place du Fanal (`planete.point_de_reveil()`), et plus jamais chez
nous (avant, le réveil allait chercher le point de départ le plus proche… sur notre planète).

## Le tableau des descentes
Dans la halle (E) : la Corde, les points, la cordée, l'épreuve, et « Premier palier du Gouffre — fermé : la
nacelle est à l'entretien » (la V238 l'ouvrira).

## Les habitants
Silex, Opale et Basalte changent de répliques une fois le joueur inscrit (conditions `a_trouve` /
`pas_trouve` sur `sondeur_inscrit` et `nid_vertige`, deux nouvelles trouvailles).

## Les outils
- `tests/series/95_ysmara_guilde.gd` : tout ce qui précède, et les textes en anglais.
- `tests/outils/rendu_cordee.sh DOSSIER [jour | nuit]` : les sept Sondeurs armés, en atelier.
- `tests/outils/textes_neufs.py` et `textes_fusion.py` : extraire les textes neufs d'un script, puis fusionner
  les traductions (les textes à trous `%s`/`%d` vont dans les « motifs », écrits avec `{}` et `{n}`).

## Ce qui n'est pas vu
Les images viennent de l'atelier (OpenGL). La cordée n'a pas été vue dans le casque : la tenue des armes
pendant la marche, le coût de trois Éclats de plus près du joueur, la lisibilité des bulles.
