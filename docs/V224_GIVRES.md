# V224 — Pogo-les-Glaces, la ville des Givrés : le peuple du héros

Sur la banquise d'Ysmara vit un peuple fait comme le héros : une tête ronde et jaune, une crête, du cuir
clouté. C'est d'ici qu'il vient. Petit, il s'est endormi dans une caisse du vaisseau des Lumens, et il s'est
réveillé dans notre monde. Toute la ville le reconnaît à sa crête noire, celle de la famille de Mémé
Verglas : c'est sa grand-mère. Ils l'appellent « la Crête-Perdue ».

Pourquoi ils sont comme ça : jaunes parce qu'ils dorent au Petit Soleil, ronds parce que tout ce qui a
froid finit par s'arrondir, souriants parce qu'un Givré qui boude gèle sur place — alors on sourit, on
saute, et le soir on fait du bruit.

## Où c'est

À 830 m au nord du cratère des Arrivées, sur la mer gelée. On marche vers le nord, on passe la porte (deux
grands pics de glace croisés, Stalac y guette), puis l'allée des braseros mène à la place. La carte
d'Ysmara a été refaite (`tests/outils/planete_carte.py`, `VILLES` : une assise plate à 1,4 m).

## Les Givrés : le corps du héros (`givres_v224/corps.gd`, `shaders/givres_v224/givre.gdshader`)

Ils ont le maillage, le squelette, la texture et les gestes du héros. La matière reconnaît à la couleur la
peau (jaune), le cuir (sombre) et le métal (clair), et à la place sur le corps la crête et le visage (la
position au repos de chaque sommet voyage dans le maillage). D'un Givré à l'autre changent :

- la teinte de la peau (six jaunes, du citron à l'ambre), la couleur du cuir, la couleur de la crête ;
- la coiffe : la crête, le bonnet (avec ou sans crête qui dépasse), la chapka, les pics, la banane, les
  couettes, les cache-oreilles, la capuche — crâne nu dessous quand il le faut ; l'écharpe ; les lunettes
  noires ; la taille ;
- le visage : celui du héros est effacé (et la tête lissée en boule), puis redessiné pour chacun — six
  sortes d'yeux (ovales, malins comme ceux du héros, rieurs, clin d'œil, ronds, endormis), des sourcils,
  des pommettes. Il vit : les yeux clignent, **la bouche suit l'humeur** (le grand sourire, la bouche
  droite, la moue ; elle tombe et les sourcils se froncent si on le frappe) et **remue quand il parle**.

Deux maillages partagés par toute la ville (avec la crête, sans), une matière par habitant. Les fiches
(clé « givre ») : `pnj/givres_habitants_v224.gd`. Leur classe : `pnj/pnj_givre_v224.gd` (les postures du
Boucan : pogo, chant, guitare, basse, batterie).

## La ville (`planete_v222/pogo.gd`)

- le **Petit Soleil** : une boule jaune de près de six mètres, qui sourit, en haut d'une colonne de glace ;
  il éclaire et « chauffe » la ville ; la place, ses dalles et ses trois bancs de glace ;
- la **Scène**, au nord : une estrade de glace, un mur d'amplis, la batterie, deux pics à projecteurs ;
  devant, la fosse ;
- le bar **« Le Glaçon Pilé »** (le plus gros igloo, un comptoir de glace dehors, trois tabourets), le
  **marché** (trois étals sous des toiles), les **trous de pêche** ;
- **neuf igloos**, chacun avec sa crête de glaçons à la couleur de son habitant, son tunnel, ses hublots ;
- l'**allée des braseros** et la **porte** ; la nuit, vingt lumières (braseros, seuils, projecteurs).

Le sol de la ville est de la glace vive, bleue : elle tranche sur la neige.

## Les neuf habitants

| Qui | Rôle | Où le trouver |
|---|---|---|
| Mémé Verglas | la doyenne, gardienne du Petit Soleil — la grand-mère du héros | au pied du Petit Soleil, sur les bancs (la quête) |
| Riff | guitariste des Engelures | sur la place ; le soir, sur la Scène |
| Tonnerre | batteuse des Engelures | au marché, sur la place ; le soir, à la batterie |
| Rivette | cloutière, la voix des Engelures | à son étal (boutique : flocons de givre, éclats de cristal, fer) ; le soir, au micro |
| Stalac | guetteur de la porte, bassiste | à la porte ; le soir, sur la Scène |
| Blizzard | patron du « Glaçon Pilé » | au comptoir (boutique : chocolat chaud, soupe, pinte, glace, sardines grillées) |
| Bise | tricoteur de bonnets | à son étal ; le soir, dans la fosse |
| Frimas | pêcheur au trou | à son trou (boutique : poissons) ; le soir, dans la fosse |
| Pogo | arrière-petit-fils du premier sauteur | partout, en sautant |

Même cerveau que les habitants de notre monde (mémoire, humeur, amitié, cadeaux, rumeurs, vie réglée par
l'heure). Ils naissent un par image pendant le voyage, après les Nyctals.

## Le concert du soir

De 21 h à 23 h 30, **les Engelures** jouent sur la Scène (Rivette au chant, Riff à la guitare, Stalac à la
basse, Tonnerre à la batterie) et la ville saute dans la fosse, Mémé Verglas au premier rang. À moins de
75 m de la Scène, la musique du jeu passe au concert (`musique_v51`, `planete.musique()`).

## La quête de Mémé Verglas

La dernière tempête a arraché cinq étincelles au Petit Soleil : elles luisent sur la banquise, autour de la
ville (de 150 à 185 m). « E : ramasser l'étincelle » (la gâchette dans le casque) : elle file vers la
ville. À la cinquième, le Petit Soleil brille plus fort, Mémé Verglas fait porter 50 pièces, trois flocons
de givre et deux chocolats chauds, et change de discours. L'avancement est sauvegardé (clé « givres »).

## Les Nyctals ont un vrai corps

Dans la V223, les Nyctals de Mycélia n'avaient pas de corps à eux : ils portaient l'ancien corps des
habitants (celui d'avant la V64), ce qui ne ressemblait à rien. Ils empruntent maintenant chacun le corps
d'un Lumen d'Astralys (fiche : clé « corps »), retouché (clé « look64 ») : la peau sombre des Nyctals
(indigo, prune, bleu-vert), leurs yeux, pas d'antennes, pieds nus, des étoffes à leurs couleurs. C'est
`pnj_v31` qui sait emprunter un corps (`_corps_id`, `_look64`) et `corps_v64.build_full` qui accepte une
apparence retouchée. De vrais corps à eux pourront être fabriqués sur le PC (`tests/outils/corps_pc.py`).

## Essais

- `tests/series/95_ysmara_givres.gd` : la ville, les chemins, les fiches, le corps du héros (même nombre
  de sommets, même texture, CUSTOM0), les matières et les coiffes, le visage qui suit l'humeur et la
  parole, la journée, le concert (sur l'estrade, à la batterie, dans la fosse, la musique), la quête, la
  sauvegarde, le retour.
- Images d'atelier : `bash tests/outils/rendu_givres.sh DOSSIER` (la rangée des Givrés et leurs visages) ;
  `bash tests/outils/rendu_planete.sh DOSSIER pogo` (aussi `pogo_place`, `pogo_scene`, `pogo_haut`,
  `pogo_nuit`, `pogo_gens`).
