# V265 — Le mode testeur débloque les quêtes

Demande de l'auteur (9 décembre 2026) : « Je veux bien que dans le mode développeur on puisse débloquer toutes
les quêtes. » Ses choix : les deux (rendre disponibles, et tout finir), sur tout le jeu.

## Dans le jeu
Mode testeur (F8 sur PC) → **Les quêtes : toutes disponibles, tout finir** :

- **Toutes les quêtes disponibles : oui / non.** Les quêtes du carnet se proposent sans attendre la quête
  d'avant, le rang de la Guilde de Montjoie ou le niveau de l'aéronef. Les habitants demandent leur service
  dès qu'on leur parle d'eux (avant, il fallait leur avoir parlé d'eux une ou deux fois). Ça se garde avec la
  partie ; « non » remet tout à la normale. Les grandes aventures, elles, se jouent dans l'ordre : pour sauter
  au milieu, il y a le choix suivant.
- **Tout finir : toutes les quêtes du jeu.** Une question d'abord (c'est définitif pour cette sauvegarde),
  puis : les 119 quêtes du carnet (titres, bonus, remises, drapeaux, sorts), les 33 demandes d'habitants, les
  23 grandes aventures, Arcanelle, la Balafre, les Moaïs, l'Île Pixelithique, le Château d'Ombrelac (ses six
  fils de quêtes), et sur Ysmara les quatre peuples, la Guilde des Sondeurs et le Premier Palier, la Glacière,
  Haute-Gelée (les yeux, le cercle, le palais, le secret, le pot, le port).
- **Finir un seul chapitre…** : la même chose pour un seul des 34 chapitres (une aventure, une île, un peuple
  d'Ysmara) : pour ouvrir ce qui vient après, ou voir la fin.

« Finir » écrit l'état de fin dans chaque île (portes ouvertes, boss vaincus, couleurs rendues…), met dans le
sac les objets uniques qui ouvrent la suite (le masque, les palmes, l'épée naine, le trident…), puis
sauvegarde la partie et la recharge aussitôt : chaque île se remet en place comme après un chargement. On
reste invincible si on l'était. Les pièces et les objets ordinaires des récompenses ne sont pas donnés (le
testeur a « + 500 pièces »). Lunegarde n'est pas touchée (elle se construit encore).

## Dans le code
- `pcvr/scripts/testeur_quetes_v265.gd` : les chapitres (`chapitres()`), `rendre_disponibles(on)`,
  `finir(ids)`. Chaque chapitre écrit l'état vivant des îles (`state` des modules, avec `_vrai`, `_vus`,
  `_au_moins`, `_donjon` pour les donjons à énigmes et leurs portes `PORTES`) ; Ysmara est écrite dans la
  sauvegarde (ses peuples ne sont là que lorsqu'on y est) ; puis `main._save_slot`, `main._start_save_slot`.
- Les demandes d'habitants : toutes les fiches qui ont une « quete » (`SOURCES`, la Glacière, les fées, les
  habitants vivants) ; un habitant pas encore né reçoit sa mémoire dans `pending_pnj_v31`.
- `journal_v56.tout_dispo` (enregistré : « dispo ») et `pnj_brain_v31.tout_dispo_v265` (statique) : `_can_offer`
  et la condition « sujet_min » d'une réplique qui demande la quête (`"quete": ""`).
- `nains_v46.quest_state` lit aussi la mémoire des nains de Forgefer pas encore nés (avant, après un
  chargement, les nains aidés de la cité ne comptaient qu'une fois la cité bâtie).
- Série `80_quetes_testeur`.
