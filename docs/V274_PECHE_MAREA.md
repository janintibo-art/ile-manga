# V274 — La pêche de Maréa : le magasin, le matériel, les espèces, le carnet

Deuxième des cinq versions de la pêche de Maréa (V273 les fonds, **V274 le magasin et le matériel**, V275 la pêche en bateau, V276 le harpon en apnée et les dangers, V277 les concours).

## Ce qui change pour le joueur

- **L'étal d'Hameçon**, à Grand-Ponton (à l'est de la grand-place, sur un plancher neuf) : un comptoir sous un auvent rouge, un râtelier de cannes, un filet, des bouées, des paniers d'appâts, une enseigne en poisson de bois. Hameçon, une Ondine, y tient boutique le jour et rentre chez elle (porte 10) le soir.
  - Cannes : bambou (25 pièces : légère, sent les touches, bonne pour les petits), lancer (60 : lance deux fois plus loin), gros (140 : solide, pour les grosses pièces).
  - Moulinets : laiton (40), nacre (110) : on ramène plus vite, la ligne tire moins.
  - Fils : tressé (35 : casse moins), fluorocarbone (45 : invisible, ça mord plus vite).
  - Leurres : cuiller (15), leurre nageur (30), turlutte à seiches (12). Un leurre se perd quand la ligne casse.
- **Les appâts frais chez Varech** (la criée) : vers de sable (8 pièces les 10), crevettes (15 les 10), calamar (16 les 5). Varech rachète toutes les prises de Maréa.
- **Accrocher un appât** : dans le sac, un appât ou un leurre a le bouton « Accrocher » (« Décrocher » s'il est déjà au bout de la ligne). Un appât s'use à la touche, un leurre reste.
- **Une vingtaine d'espèces propres à Maréa**, chacune avec son coin, son heure et son appât préféré :
  - lagune (sous les villages) : sardine, rouget, mulet, sar, dorade, seiche (la nuit, à la turlutte) ;
  - récif : girelle, chirurgien, baliste, poisson-perroquet (à Lagon-Clair), rascasse (la nuit) ;
  - tombant : mérou, congre (la nuit), denti (à l'aube), bar ;
  - large : maquereau, bonite, barracuda, coryphène, thon rouge (à l'aube), espadon (la nuit, très rare) ;
  - eaux froides du Nord (Froidécume) : la morue ; pas de poissons des mers chaudes ;
  - une légende : le poisson-lune d'argent, la nuit au tombant ;
  - et la vieille botte, sans appât.
- **La marée** : Flux et Reflux font une marée de 12 h 25. À marée montante, ça mord plus vite.
- **Le carnet** a un sixième onglet, « 🎣 Pêche » (touche 6) : la marée du moment, les espèces prises (combien de fois, le record), des indices pour celles qui manquent, le total.
- **Les records** : « record de l'espèce » quand on bat son plus gros, « nouvelle espèce dans ton carnet » la première fois.
- Chez nous, la pêche ne change pas (mêmes poissons, même canne) ; les nouvelles cannes y marchent aussi.

## Comment c'est fait

- `planete_v268/peche_marea.gd` (nouveau) : toutes les règles en données (CANNES, MOULINETS, FILS, APPATS, ESPECES avec zones, heures, appâts, poids, force, prix), `maree()`, `moment()`, `poids_especes()`, `tirer()`, `ou()` (la zone d'un point : lagune, récif, tombant, large ; froid au Nord) et le texte du carnet.
- `planete_v268/objets_peche.gd` (nouveau) : les modèles 3D des cannes (avec leur « Pointe » pour la ligne), moulinets, fils, appâts, leurres et poissons de Maréa (six silhouettes : fuseau, haut, long, plat, seiche, épée).
- `fishing_v32.gd` : la portée vient de la canne, la zone de Maréa se lit au point de chute, l'appât se choisit et s'use, la fenêtre de touche suit la sensibilité de la canne, la tension et la prise suivent le moulinet et le fil ; records par espèce ; sauvegardés.
- `inventory_v28.gd` : 32 objets neufs, le genre « appât » et son bouton.
- `carnet_v56.gd` : l'onglet Pêche.
- `villages.gd` : le plancher et l'étal (`_etal_peche`), le lieu `peche_etal`.
- `pnj/ondins_habitants_v270.gd` : Hameçon (treizième habitante de Grand-Ponton), les appâts de Varech.
- `pnj/pnj_brain_v31.gd` : les « lots » d'une boutique (on achète 10 vers d'un coup : « Acheter : %s ×%d — %d pièces »).
- Les textes sont traduits (anglais, espagnol).

## Tests

- Nouvelle série `96_marea_peche`.
- `96_marea_ondins` et `96_marea_maisons` comptent maintenant treize Ondins.
- Vue studio de l'étal : `rendu_marea.sh DIR gp_peche` (vues `gp_peche_etal`, `gp_peche_haut`).
