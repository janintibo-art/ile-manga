# Où on en est

*Mis à jour le 2 décembre 2026, pendant la V237.*

## Les dernières versions
| Version | Contenu |
|---|---|
| V227 | Grouillebourg, des intérieurs sur Ysmara, Pogo |
| V228 | la distance d'affichage des nappes (herbes, arbres) |
| V229 | le rover en casque, le retour d'Ysmara en mode testeur |
| V230 | les boîtes du cache gardées en mémoire, les lignes du menu en casque |
| V231 | le mode « priorité fluidité » |
| V232 | le relief qui cache |
| V233 | la priorité fluidité choisie au lancement (plus d'écran noir) |
| V234 | la première minute plus douce, l'outil de photos mesure relief, lissage, ombres |
| V235 | Astralys et la soucoupe moins blanches, les massifs de glace d'Ysmara, le menu rangé et habillé, le mode testeur sans « Continuer » et à panneau fixe, le bouton menu qui referme, ce dossier |
| V236 | Vertige, la ville des Éclats (le peuple des aventuriers), dans les récifs du vide : quinze habitants, la halle de la Guilde des Sondeurs, le Grand Treuil, la quête d'Opale |
| V237 | la Guilde des Sondeurs : l'inscription (carte de Sondeur, les Cordes), la cordée de deux ou trois Sondeurs armés (sept rôles), l'épreuve du nid d'araignées, le réveil à Vertige |

## Le grand chantier en cours : les aventuriers d'Ysmara
Demande de l'auteur : un peuple d'aventuriers explorateurs, des donjons, une guilde où l'on monte une
petite équipe. « C'est un gros morceau, on y va au rythme que vous voulez. » Ses choix : les récifs du
vide ; un peuple nouveau, les Éclats (croquis A sur trois) ; des donjons faits main, un par version ;
une équipe choisie parmi des recrues.
1. **V236 — fait** : le peuple et la ville (`docs/V236_VERTIGE.md`).
2. **V237 — fait** : la Guilde (`docs/V237_GUILDE_SONDEURS.md`). L'inscription (épreuve : les cinq plaques),
   les Cordes (0, 40, 120, 250, 450 points), la cordée (trois au plus, `cordee.gd` hérite de
   `compagnons_v71.gd`, `allie_eclat_v237.gd` de `allie_v71.gd`), l'épreuve du nid chez Silex. Les points
   des paliers du Gouffre viendront avec les donjons.
3. **V238 et suivantes — à faire** : les donjons. On y descend par la nacelle du Grand Treuil (Basalte ;
   dans la V237, il « change les cordes » et le tableau dit « premier palier fermé ») : ouvrir la descente
   chez Silex une fois la Deuxième Corde atteinte, donner des points de Sondeur par palier.
   Outils existants : `donjon_kit_v69.gd` (salles, rampes, colonnes, torches), `donjon_v35.gd`,
   `monstre_v71.gd`. Le Gouffre a des « paliers » dans les répliques : un donjon par palier.

## À vérifier dans le casque (pas encore vu par l'auteur)
- V234 : la première minute est-elle moins lourde ?
- « Priorité fluidité » choisie, puis quitter et relancer : l'image convient-elle ?
- « Relief qui cache » oui puis non, trente secondes chacun dans une ville.
- Le rover : assis droit, vue stable en sensations extrêmes, bouton A (main droite) pour descendre.
- Le mode testeur depuis Ysmara : les planètes ne se mélangent plus.
- V235 : les teintes d'Astralys, le menu (rubriques, cadre, seconde pression), le panneau du mode
  testeur qui reste en place.
- Le relief qui cache fonctionne-t-il dans le casque ? (lire le journal et la sonde)
- V237 : la cordée dans le casque (les armes pendant la marche, trois Éclats près du joueur, les bulles),
  l'épreuve du nid (les araignées sur le sol d'Ysmara).
- V236 : les Éclats et Vertige n'ont été vus qu'en atelier — les cristaux sur les têtes en mouvement, les
  visages sombres la nuit, le coût de la ville (quinze habitants de plus sur Ysmara).

## Questions ouvertes
- **Les rectangles autour des îles lointaines**, vus depuis Astralys en regardant en bas. Hypothèse :
  les socles carrés des îles vus à travers l'eau de très haut. Des vues en l'air au-delà du bord
  sont prêtes (`outils/photos_effets.json`, les quatre `rectangles_*`). Arrive-t-il seulement en
  revenant d'Ysmara ? L'auteur doit le dire.
- **Un peu d'écran noir sur les côtés** par moments dans le casque : pas encore expliqué.
- **Impossible de descendre du rover** une fois : pas de cause trouvée.
- **Le plantage en quittant** le jeu (code -1073741819) : sans gravité, non traité.
- **Le relief qui cache** : rapporte peu ; le laisser allumé par défaut ou non ? À décider avec
  l'auteur après l'essai au casque.
- **La pose du relief** se fait en une image (environ 43 600 triangles) : lire le temps dans le
  journal (`ILE_MANGA_V232: le relief qui cache : … en N ms`) avant de l'étaler.

## En réserve (ne pas lancer sans demande)
- Ombrage des recoins et halo dans le casque : mesure prévue, décision à l'auteur.
- Les ombres des lumières lointaines.
- Les 13 300 brins d'Ysmara (quatre nappes à boîte géante) et les tuiles en voiture rapide.
- Mycélia plus dense ; des intérieurs décorés selon chaque peuple.
- FSR ou résolution réduite : l'auteur ne veut pas de nouveau problème pour l'instant.
