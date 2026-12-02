# Où on en est

*Mis à jour le 2 décembre 2026 : V237 livrée (commit 3a64c78). Paquet casque V237 prêt, non déposé.*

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
| V238 | le Premier Palier du Gouffre (le premier donjon : la Corniche, la Galerie des Lampes, la Porte des Échos, le Pont, la Sentinelle, la plaque), les monstres d'Ysmara enfin éveillés |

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
3. **V238 — fait** : le Premier Palier (`docs/V238_PREMIER_PALIER.md`, `planete_v222/palier1.gd`, hérite de
   `enigmes_v69.gd`). Silex l'ouvre après le nid, Basalte descend (ou E au Treuil), la corde d'appel remonte.
   La plaque donne 70 points (Troisième Corde avec le nid).
4. **V239 et suivantes — à faire** : le deuxième palier (Basalte « change six cents cordes » ; Silex
   l'annonce dans « Et maintenant ? »). Même recette : un fichier `palierN.gd`, ouvert par Silex quand le
   précédent est gravé, points par palier (250 et 450 pour les Cordes suivantes).

## Le site : à finir (rappelé par l'auteur le 2 décembre)
Le site en ligne (`site/index.html`) s'est arrêté à la V152. Le 30 novembre, le PC a pris 364 photos du vrai
jeu (`films\site1.zip` dans le dossier de contrôle, 60 lieux × jour, nuit, vues) et tourné cinq films de
11 à 12 s (`films\archipel.avi`, `ombrelac.avi`, `neopolis_avenue.avi`, `neopolis_tours.avi`,
`magie.avi` ; Godot plante en sortant, signal 11, après `FILM_FIN` : les films sont écrits). Les films ne sont
pas encore rapatriés. Outils : `films_pc.py`/`films_pc.gd` (le paquet `site.zip` et `9_site.bat`),
`monter_site.py` (le mp4 du site). À faire : rapatrier les films, les monter, refaire la page (la
galerie, les films, les textes de la V153 à aujourd'hui : Ysmara, l'Île Foraine, Ombrelac, la magie, la VR),
et des photos d'Ysmara (l'outil photo ne sait pas encore y aller).

## À vérifier dans le casque (pas encore vu par l'auteur)
- V234 : la première minute est-elle moins lourde ?
- « Priorité fluidité » choisie, puis quitter et relancer : l'image convient-elle ?
- « Relief qui cache » oui puis non, trente secondes chacun dans une ville.
- Le rover : assis droit, vue stable en sensations extrêmes, bouton A (main droite) pour descendre.
- Le mode testeur depuis Ysmara : les planètes ne se mélangent plus.
- V235 : les teintes d'Astralys, le menu (rubriques, cadre, seconde pression), le panneau du mode
  testeur qui reste en place.
- Le relief qui cache fonctionne-t-il dans le casque ? (lire le journal et la sonde)
- V238 : le Premier Palier dans le casque : la clarté (volontairement sombre), le vide de la Corniche
  (vertige ?), la Sentinelle grandie, le coût des lumières ; les araignées du nid qui attaquent enfin.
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
