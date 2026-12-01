# V227 — Grouillebourg, la ville des monstres ; on entre partout sur Ysmara ; Pogo étoffée

Une troisième ville sur Ysmara, dans le désert de cristal, à 930 m au sud-est du cratère des Arrivées :
**Grouillebourg, la ville des Trognes**. Des gobelins, un ogre, une trolle, un orc, un kobold, un cornu.
Ils font peur de loin et rire de près : une ville paisible, de bric et de broc, où rien n'est droit.

## La ville (`planete_v222/grouillebourg.gd`)
- **La Gueule** : l'entrée, côté cratère — le crâne d'une bête géante, ses crocs, ses deux cornes qu'on
  voit de loin, ses orbites qui luisent en vert la nuit. L'allée des lanternes mène à la place.
- **La place du Grand Chaudron** : la marmite sur son feu vert, neuf places pour la Grande Soupe du soir,
  deux bancs, trois totems.
- **Neuf cabanes** de travers sur pilotis (planches, tôles, cheminée qui penche, échelle), une par habitant.
- **« Le Chaudron qui rote »** : la taverne, une marmite grande comme une maison ; son comptoir, ses tables.
- **Le marché** : trois tentes rapiécées. **La Grande Bricole** : la machine de Bidouille et sa grande roue.
- **Le Tas** : la colline de ferraille et le trône du Grand Chef. **Le bain de boue**. **Le jardin de
  cactus de cristal**. Une **palissade** de pieux tout autour.
Tout est fait de quelques maillages (un par matière), comme Mycélia et Pogo.

## Les habitants (`pnj/grouillebourg_habitants_v227.gd`, `pnj/pnj_trogne_v227.gd`)
Neuf, tous adultes : Trogne IV (le Grand Chef), Glouton (l'ogre de la taverne), Chipote (la marchande de
bric-à-brac), Bidouille (le ferrailleur), Verrue (la trolle de la Gueule), Krok (l'orc jardinier), Farfouille
(le kobold chercheur de trésors), Mémère Crapaude (l'apothicaire), Cornu (le porteur).
Leur corps : celui d'un démon de Pandémonia, emprunté et retouché (la peau verte, olive, grise, ocre ou
brune ; les étoffes), avec les cornes et la queue des démons, et en plus le gabarit de chacun (un gobelin
court et râblé, un ogre d'une tête de plus que tout le monde), de longues oreilles pointues, des crocs.
Trois tiennent boutique. Chaque soir, de 20 h à 1 h, toute la ville mange la Grande Soupe sur la place.

## La quête de Bidouille (`planete_v222/trognes.gd`)
La tempête de sable a arraché cinq rouages à la Grande Bricole. Ils brillent et tournent sur eux-mêmes
dans le désert, à 190–250 m de la ville : une course pour le Bourlingueur. Le cinquième ramassé, la grande
roue se remet à tourner ; Bidouille donne 60 pièces, trois éclats de cristal, une potion de sève.

## On entre partout sur Ysmara
Les trois villes notent leurs portes pour le système d'intérieurs de notre monde (`maisons_v81`), par
`planete.noter_portes()` : même invite « E : entrer », même fondu.
- **Les 27 maisons** : on entre chez leur habitant (son portrait au mur ; la nuit, il est là).
- **Dix boutiques** tenues par leur vrai habitant, avec son corps à lui : à Mycélia « La Spore qui chante » ;
  à Pogo « Le Glaçon Pilé », « Les Bonnets de Bise », « La Clouterie de Rivette », « Le local des
  Engelures », « La Poissonnerie de Frimas » ; à Grouillebourg « Le Chaudron qui rote », « Le Bric-à-Brac
  de Chipote », « L'Antre de Mémère Crapaude », « L'atelier de Bidouille ». Les clients sont des gens de
  la ville (`maisons_v81._person_ysmara`).
- **Dix réserves et remises** (cinq par ville, à Pogo et à Grouillebourg) : personne dedans.
- Les pièces reprennent des styles existants : « ramure » (Mycélia), « boucan » (Pogo), « cliquetis » et
  « boucan_entrepot » (Grouillebourg). Elles ne sont pas encore décorées à la mode de chaque peuple.
- Dedans, Ysmara attend (`planete.dedans()`) : ni le sol ni le ciel ne bougent, on n'est pas « repêché ».

## Des villes plus fournies
- **Grouillebourg** : trois boutiques à enseigne, cinq remises, des chemins de terre battue, douze
  bannières, des clôtures le long de l'allée, des charrettes, des piles de caisses, des tas d'os, des
  tonneaux, des guirlandes de lampions, deux tours de guet. Elle se construit en six images.
- **Pogo-les-Glaces** : quatre boutiques à enseigne, cinq réserves, un rempart de neige et de pics de
  glace ouvert sur la porte, des chemins de neige tassée, des guirlandes d'igloo en igloo et autour de la
  place, des mâts à fanions, des bonshommes de neige à crête, des luges, des congères, des sculptures de
  glace, des tas de bûches. Elle se construit en six images au lieu d'une.

## Le reste
- Ysmara se construit en treize étapes au lieu de onze (`grouille_ville`, `grouille_gens`).
- Rien ne pousse dans la ville (ni cristaux, ni brins). La sauvegarde retient les rouages et la visite.
- Tous les textes sont traduits (anglais, espagnol).
- Essais : `95_ysmara_gobelins`, `95_ysmara_dedans`.

## À vérifier dans le casque
Les intérieurs sur Ysmara (aucun n'a été vu à l'image). L'allure des habitants (oreilles, crocs, gabarit) n'a été vue que dans l'atelier ; les images par seconde
dans la ville.
