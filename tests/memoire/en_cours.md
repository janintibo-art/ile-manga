# Où on en est

*Mis à jour le 2 décembre 2026, pendant la V235.*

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

## À vérifier dans le casque (pas encore vu par l'auteur)
- V234 : la première minute est-elle moins lourde ?
- « Priorité fluidité » choisie, puis quitter et relancer : l'image convient-elle ?
- « Relief qui cache » oui puis non, trente secondes chacun dans une ville.
- Le rover : assis droit, vue stable en sensations extrêmes, bouton A (main droite) pour descendre.
- Le mode testeur depuis Ysmara : les planètes ne se mélangent plus.
- V235 : les teintes d'Astralys, le menu (rubriques, cadre, seconde pression), le panneau du mode
  testeur qui reste en place.
- Le relief qui cache fonctionne-t-il dans le casque ? (lire le journal et la sonde)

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
