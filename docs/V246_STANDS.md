# V246 — les six stands de l'allée (l'Île Foraine)

Demande de l'auteur (4 décembre) : ouvrir les baraques de l'allée, « des jeux, et de quoi manger ».
Avant : six huttes de chaume au rideau baissé (`foraine_v209._baraques`, « les stands ouvriront plus tard »).

## Les stands (`stands_v246.gd`)
Ouverts de 10 h à 22 h, quand leur forain est derrière le comptoir (sinon le rideau de peau est baissé) :

| Stand | Forain | Ce qu'on y fait |
|---|---|---|
| Le Lancer de Sagaies | Ugo Sagaie | 5 sagaies (3 pièces) sur un mammouth de bois qui glisse sur son rail et accélère ; dans l'œil 2 points, dans le mammouth 1 ; 6 points : 1 ticket, 8 : 2, 10 : 3 |
| Le Chamboule-Œufs | Tonio Caillou | 3 galets (3 pièces), 6 œufs de dinosaure en pyramide ; la jauge de force monte et descend, on lance quand l'os est dans le vert ; tout par terre : 2 tickets, d'un seul galet : 3, quatre œufs : 1 |
| La Pêche aux Ammonites | Perle Lagune | 3 coups d'hameçon (3 pièces) ; huit ammonites tournent dans le bassin ; dessous : or (3 tickets, une seule), rouge (1 ticket, trois), blanc (rien) |
| Le Comptoir des Trouvailles | Gaston Trouvaille | les lots contre tickets (sifflet en os 2, collier de griffes 3, peluche de mammouth 5, dent de Grosse-Dent en plâtre 8, haut-de-forme du Parc 12) ; souvenirs en pièces (carte postale 2, boule à cendres 8) |
| La Grillade du Mammouth | Bruno Braise | brochette du Mammouth (5 pièces, 3 cœurs), épi grillé (2), galette de la Grotte (3) ; le foyer fume |
| Les Douceurs du Volcan | Lola Caramel | nuage de lave (barbe à papa, 2), pomme d'amour (2), œuf de dino en chocolat (3), sorbet du Glacier (2) |

Les jeux se paient en pièces et ne rendent jamais de pièces : des tickets, puis des lots (pareil en « Tout
public » et en « Public averti »).

## Comment ça marche
- On parle au forain : ses services passent par le carnet (`journal_v56.add_service`) : « Jouer », « Comment on
  joue ? », « Voir ce qu'il y a à manger », « Les lots ». Les achats passent par le dialogue (prendre / donner :
  le sac plein annule tout, comme ailleurs).
- « Jouer » ferme le dialogue (`main` appelle maintenant `foraine_v209.after_reply`) et commence la partie.
- Pendant la partie, E (au casque, la gâchette) lance : la partie passe par `riding()` / `ride_prompt()` /
  `ride_interact()` de l'Île Foraine, comme un manège, donc avant les habitants et le reste. On s'éloigne de
  plus de 3 m : la partie s'arrête.
- Les forains arrivent par le rabat du fond de leur hutte (un chemin fait le tour : `forains_v243._lieux`).
- Sauvegarde : `state["stands"]` (les parties, les meilleurs scores, les tickets gagnés, les lots).
- Le carnet : deux étapes de plus à « La fête foraine » (jouer à un stand, gagner un lot).
- Les textes de l'Île Foraine (les nouveaux et ceux de V209 qui manquaient) sont traduits en anglais et en espagnol.

## Essais
39_foraine : les quinze forains (six de plus) ; à 10 h 30 les six stands ouverts, chacun son forain ; sans
pièces pas de partie ; la partie coûte 3 pièces, le dialogue se ferme ; cinq sagaies lancées au bon moment
(10 points, 3 tickets) ; les barèmes ; un galet dans le jaune fait tomber une partie des œufs (ceux du haut
d'abord, aucun ne flotte) ; on s'éloigne : la partie s'arrête ; l'ammonite d'or pêchée : 3 tickets ; Gaston
donne la peluche contre 5 tickets ; Bruno vend une brochette ; le carnet ; la sauvegarde ; la nuit, les rideaux.
Images d'atelier : `bash tests/outils/rendu_foraine.sh DOSSIER stands`.
