# V285 — La suite du check-up : les lampes au casque, les sièges, l'intérieur des maisons

Les trois points laissés au choix par la V284 ; l'auteur a dit oui aux trois.

- **Au casque, les lampes lointaines sont éteintes par défaut** (`portee_v192.passer_au_casque`, appelé par
  `_init_native_xr` et par le casque simulé). Le casque a son réglage à lui (`lampes_loin_eteintes_casque`), l'écran
  garde le sien ; Paramètres > Image > « Lampes lointaines » les rallume.
- **Chacun s'assied à sa hauteur** : `assises_dessus_v285.gd` donne le dessus de 305 sièges (mesuré par
  `audit_dehors.py --dessus`) ; `assises_v181._hauteur` pose le bassin dessus, qu'on soit petit ou géant. Un siège
  absent de la table garde l'ancien placement.
- **Les maisons, une par une**, à 14 h (toutes les portes) : personne d'assis dans le vide. Réparé : dans les locaux
  fermés ou à louer de Néopolis, l'habitant était planté dans l'escabeau ; Madame Manivelle avait les pieds dans son
  estrade ; un pot de peinture sous les pieds des peintres.
