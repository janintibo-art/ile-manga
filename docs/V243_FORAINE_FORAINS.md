# V243 — l'Île Foraine : trois trains, et les forains

Demande de l'auteur (4 décembre) : « l'île foraine est à moitié terminée, il n'y a aucun habitant » ; « plus
de wagons dans le grand huit pour que l'attente soit moins longue » ; les forains d'abord ; les stands
ensuite (V245), des jeux et de quoi manger.

## Le Grand Frisson : trois trains
Un seul train faisait le tour (146 s de manège, 22 s à quai) : on attendait jusqu'à deux minutes et demie.
Des wagons en plus n'y changent rien pour celui qui attend ; des trains en plus, si.
`grand_huit_v209.gd` : une classe `Rame` (pos, vitesse, état, attente, wagons, vitesse maximale du tour) ;
trois rames, réparties sur la voie au départ. Une rame ne quitte le quai que si celle de devant est à plus
de 150 m ; aux freins et au quai, une rame s'arrête 10 m derrière celle qui attend devant elle, puis avance
au pas sur les pneus (les zones « freins » et « quai » savent repartir de l'arrêt). Les anciens noms
(`pos`, `vitesse`, `etat`, `attente`, `wagons`, `vmax_tour`) désignent la rame « principale » : celle où l'on
est assis, sinon celle qui est à quai, sinon la prochaine à arriver ; le reste du jeu n'a pas changé. Le
roulement s'entend sur la rame en marche la plus proche. Essai (39_foraine) : quinze minutes de marche, jamais
deux rames l'une dans l'autre (au plus près 65 m), les trois passent au quai, au plus 44 s sans train à quai.

## Les forains du Parc du Volcan
`forains_v243.gd` (le gestionnaire, créé par `foraine_v209.build_town`) : le réseau des allées de l'île
(un nœud tous les 8 m, 85 nœuds), un point propre à chaque lieu relié à l'allée la plus proche (debout,
un habitant se tient sur le point de son lieu), les lieux : le guichet (derrière la vitre), le portail, le
pied de la rampe du Grand Frisson, à côté de chaque manège, devant les Os du Géant, Grosse-Dent et
Corne-sur-Nez, la Place du Mât (le musicien, le mât, quatre bancs), les tournées du balayeur. Le ponton est
leur « maison » : ils arrivent le matin, repartent à 23 h (vers Montjoie).
`pnj/forains_habitants_v243.gd` : neuf adultes, costumés en gens des cavernes (peaux tachetées ou rayées,
motifs 4 et 3 du tissu), sur des corps de figurants d'autres îles (clé « corps », retouchés par « look64 ») :
Rocco Mammouth (le fondateur, haut-de-forme et cape de léopard), Ida Galet (la guichetière, en zèbre), Brutus
Basalte (le chef de quai, qui a le vertige), Nina Fumerolle (le Marteau, l'ancienne acrobate), Papy
Obsidienne (la Chute, qui parle au volcan), Coralie Écume (la Grande Balançoire, et son dauphin), la
Professeure Ambre Fossile (la paléontologue, en vrais habits), Grégoire Ritournelle (le musicien, au luth),
Jojo Balai (le balayeur qui sait tout). Chacun : accueil, humeur, lui, l'île, les potins, interpeller ; une
fiche « azur » vide (sans elle, un corps reçoit les accessoires de Barnabé, perroquet compris).
Ils naissent avec les autres habitants (`main._spawn_azur_v56`). Textes en anglais et en espagnol.
Essais (39_foraine) : le réseau tient d'un seul morceau, chaque lieu des agendas existe, sur le sol, près
d'une allée ; des adultes, un corps et un costume chacun ; à 10 h 30 Ida au guichet (on lui parle), Brutus au
pied de la rampe, les neuf dans le parc ; à minuit, tous repartis.
Image d'atelier : `bash tests/outils/rendu_forains.sh DOSSIER` (le rang, les visages).

## Ensuite
V244 : les épaules qui se coupent quand on lève le bras (tous les personnages). V245 : les six stands de
l'allée (des jeux, de quoi manger, des souvenirs), tenus par de nouveaux forains.
