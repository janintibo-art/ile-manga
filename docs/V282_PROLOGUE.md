# V282 — La grande histoire, le prologue : « La nuit où la teuf s'est éteinte »

Demandé par l'auteur : « on a plein de petites quêtes mais on n'a jamais fait une grande histoire à suivre ».
La trame choisie ensemble : `docs/TRAME_FIL_DES_LUMIERES.md`. Cette version en pose le système et le
prologue.

## Ce qui se passe

1. **La quête arrive toute seule**, une douzaine de secondes après le début d'une partie (ou après le
   chargement d'une partie déjà commencée) : « Nouvelle quête : La nuit où la teuf s'est éteinte », puis
   « Ce soir, DJ Mistral fait la teuf sur la plage. Tout le village y sera ! ». Dans le carnet, elle est
   épinglée en tête des quêtes en cours (sorte « Grande histoire », icône ❂, cadre de braise, « Le Fil des
   Lumières ») ; son texte est le résumé de l'histoire jusqu'ici.
2. **La nuit, à la teuf** (les lampes allumées, à moins de 28 m de la piste) : un robot collecteur de « Lueurs
   & Cie » arrive de la mer. Les teufeurs le voient (« Là-haut ! Un frigo volant ! »). Il annonce « COLLECTE
   N° 4812. LUEURS DÉTECTÉES : BEAUCOUP. » et aspire les lumières une à une : les quatre projecteurs, la
   lumière de la piste, les guirlandes (elles clignotent avant de s'éteindre), les flambeaux. Chaque lumière
   file en comète jusqu'à son bocal, où elle tourne. La musique ralentit comme un disque qu'on freine, puis
   se tait ; les teufeurs s'arrêtent de danser et regardent le robot.
3. **Mèche** : la flamme du dernier flambeau (le plus proche du joueur) file vers le bocal, fait un crochet et
   tombe dans le sable devant le joueur, où elle s'allume d'un coup : « Pfiou ! … Hé ! HÉ ! Toi ! Il a avalé
   mes sœurs ! ». Le robot remarque l'« ANOMALIE : UNE LUEUR MANQUANTE », s'en moque et repart.
4. **La poursuite** : le robot file le long de la plage vers le ponton de L'Hirondelle, sa lumière éclaire le
   sable sous lui. Il attend à chaque point qu'on arrive à moins de 13 m (il se retourne, nous nargue :
   « VEUILLEZ NE PAS SUIVRE LE VÉHICULE. ») ; serré de près, il accélère (« FUITE OPTIMISÉE. ») ; si on le
   perd, Mèche s'impatiente. La carte montre où il est.
5. **L'étincelle** : au bout de la plage, il calcule son itinéraire tout bas ; à 8,5 m, Mèche lui fonce dessus
   (« À moi ! Prends ça, boîte de conserve ! »). Il hoquette (étincelles, fumée, « HIC ! ») ; les lumières de
   la sono s'échappent du bocal et rentrent chez elles, la musique repart, les teufeurs crient de joie. Mais il
   referme le couvercle sur les flammes des flambeaux : **les six flambeaux restent éteints** jusqu'à la fin
   de l'histoire. Une étiquette tombe en tourbillonnant dans le sable ; le robot s'enfuit au sud-est.
6. **L'étiquette** (« LUEURS & CIE — Service des Lueurs. Collecte n° 4812. Livraison : Entrepôt 9. Fragile :
   contient de la lumière. ») : Mèche envoie le joueur chez Lyra, l'elfe. Lyra la lit, raconte que la lumière
   de chaque monde est le fil qui les relie tous, et envoie le joueur à Port-Azur, au phare. Récompense : 30
   pièces, le titre « Ami de Mèche ». On garde l'étiquette (elle servira à Néopolis).

## Mèche

`pcvr/scripts/histoire/meche_v282.gd`. Une flamme qui danse (`shaders/meche_v282.gdshader` : la flamme des
flambeaux, mais mélangée au lieu d'ajoutée, pour qu'on la voie aussi en plein jour sur le sable), un cœur plus
clair, un halo rond la nuit, deux yeux qui clignent, une bouche quand elle parle, une petite lumière sans
ombre (plus forte la nuit et dans le noir). Au PC, à l'épaule du héros ; en VR, à droite du regard, un peu plus
bas, plus petite ; elle vient devant pour parler. Sa bulle garde la même taille à l'œil de près (casque) comme
de loin (PC).
Ses remarques à elle : sous l'eau, elle se cache dans la poche ; à la nage, elle monte sur la tête ; en barque,
en vol, quand la nuit tombe, dans le noir, quand on prend un coup ; et toutes les quatre à sept minutes, une
idée qui lui passe par la tête.

## Le robot collecteur

`pcvr/scripts/histoire/collecteur_v282.gd`. Un gros drone blanc carré comme un frigo (avec une poignée chromée
à l'arrière), une bande jaune, l'enseigne « LUEURS & CIE / Service des Lueurs », un œil rouge, un suceur annelé
sous le nez, quatre hélices, des feux de position, et le bocal de verre où tournent les lumières volées (elles
l'éclairent). Il parle en majuscules, poliment, au-dessus de lui.

## La teuf

`teuf_v57.gd` reçoit de l'histoire : les projecteurs éteints un à un, la lumière de la piste, la musique qui
ralentit et se tait, les teufeurs qui ne dansent plus (`pnj/pnj_teuf_v57.gd` : la pose de repos, tournés vers
le robot), pas de bavardages pendant la panne. Les flammes des flambeaux sont cachées par l'histoire (elles le
restent après le prologue). DJ Mistral, Zoé et Momo en parlent (`pnj/teufeurs_v57.gd`).

## Sauvegarde

Clé « histoire » : la panne, l'étincelle, Mèche, les flambeaux éteints, ce que Mèche a déjà dit. Une partie
sauvée pendant la poursuite reprend avec le robot qui attend au-dessus de la piste, son bocal plein, la teuf
dans le noir. Un prologue fini d'un coup (le mode testeur) donne quand même Mèche et les flambeaux éteints.

## Traductions

Anglais et espagnol. Les noms suivent le choix « Traduire les noms » : Mèche → Wick / Mecha ; Lueurs & Cie →
Glimmer & Co / Destellos & Cía ; Entrepôt 9 → Warehouse 9 / Almacén 9 ; « Le Fil des Lumières » → The Thread of
Lights / El Hilo de las Luces.

## Tests

`tests/series/98_trame_prologue.gd` : toute la soirée (le démarrage, le jour sans rien, la panne pas à pas, Mèche,
la poursuite, l'étincelle, l'étiquette, Lyra), puis la sauvegarde et le rechargement, une partie reprise en
pleine poursuite, un prologue fini d'un coup, une partie neuve. Pendant les séries, le prologue ne démarre pas
tout seul (`_commun.gd`).
