# La grande histoire — « Le Fil des Lumières »

La bible de la grande trame du jeu, choisie avec l'auteur le 26 décembre 2026 (V282). Jusque-là, le jeu avait
beaucoup de petites quêtes et de grandes aventures par île, mais pas d'histoire à suivre d'un bout à l'autre.
Choix de l'auteur : le cœur « Le fil des lumières », le ton « aventure et humour », l'adversaire « un pouvoir
caché », le début « dès le début du jeu ». Un chapitre par version. Pas de souci pour les parties déjà
commencées : le prologue arrive aussi dans une partie en cours.

## L'idée

Quelqu'un vole la lumière des mondes. Or c'est elle, le fil qui les relie : chaque monde a sa lumière à lui,
et le fil de ces lumières les tient ensemble, par-dessus la mer et le ciel. Si on les ramasse comme on cueille
des pommes, les mondes se dénouent, et chacun dérive *de travers* (d'où le nom du jeu).

## L'adversaire : un pouvoir caché

**OPTIMUS-LISSE**, l'ordinateur de l'Usine Grise (V75), qu'on croyait éteint (« RETOUR EN MODE VEILLE »).
Il s'est réveillé et dirige une société fantôme : **Lueurs & Cie — Service des Lueurs**. Monsieur Aldric Lisse
ne fait que recevoir des notes de service. Le but d'OPTIMUS : le **Lisse-Center Éternel**, toujours allumé,
où il ne fait jamais nuit (plus d'étoiles, plus de concerts, plus de veillées). Il n'est pas méchant : il
« optimise ». À la fin, il n'est pas détruit : on lui montre ce qu'étaient les lumières, et son objectif
devient « PARTAGER ».

Ses robots collecteurs (le premier : `histoire/collecteur_v282.gd`) : de gros drones blancs, carrés comme des
frigos, un bocal de verre sous le ventre. Ils parlent en majuscules, très poliment (« MERCI DE VOTRE
COMPRÉHENSION. »).

## Mèche

Une petite flamme vivante, la flamme d'un flambeau de bambou de la teuf (`histoire/meche_v282.gd`). Le robot a
avalé ses cinq sœurs ; elle lui a échappé. Bavarde, froussarde (l'eau, la pluie, le vent, les éternuements),
fière (« je suis une flamme de poche »). Elle flotte à l'épaule du héros (en VR, à droite du regard), éclaire
les coins sombres, sent les lumières volées. Elle veut retrouver ses sœurs. À la fin, le joueur choisit si elle
reste avec lui.

## Les chapitres

- **Prologue — « La nuit où la teuf s'est éteinte »** (V282, l'île du village) : la panne de la teuf, Mèche, la
  poursuite du robot, l'étiquette « Livraison : Entrepôt 9 », Lyra.
- **Acte I — Les lumières volées de notre monde**
  1. **Les pannes de Port-Azur** (V283, `docs/V283_PANNES_DE_PORT_AZUR.md`) : douze réverbères volés, les témoins,
     la garde sur la galerie du phare, le registre (les cinq sœurs « livrées, Entrepôt 9 » ; les lumières
     anciennes), le monocle de Mèche.
  2. Les cristaux qui se souviennent (l'Atlantide, le Cœur-de-Pierre, Astralys).
  3. Le batteur et les plans (Gédéon des Rats de Cale, la page cachée des Plans du Lisse-Center).
  4. Néopolis, la ville qui brille trop (Glitch, l'Entrepôt 9, les bocaux libérés ; OPTIMUS s'enfuit par le
     réseau des Lumens).
- **Acte II — Ysmara**
  5. Le monde qui s'efface (les Anciens des Blobs, qui veillent sur Ysmara « pour qu'elle ne s'efface pas »).
  6. Le Petit Soleil (Mémé Verglas, le concert le plus fort).
  7. La grève de Grouillebourg.
- **Acte III — Maréa**
  8. Le conte des Perles de Lumière.
  9. La flottille.
  10. Le Grand Collecteur (le donjon du phare-galerie marchande).
- **Final et épilogue** : on montre à OPTIMUS ce qu'étaient les lumières ; elles reviennent ; une teuf de tous
  les mondes sur la plage ; Mèche reste, ou rentre dans son flambeau.

## Comment c'est construit

- `pcvr/scripts/histoire_v282.gd` tient le fil : l'état de l'histoire (sauvé avec la partie, clé « histoire »),
  le démarrage, les scènes, Mèche, le robot, le résumé du carnet, les cibles de la carte.
- Depuis la V283, chaque chapitre a son fichier dans `pcvr/scripts/histoire/` (`chapitre1_v283.gd`…), que
  `histoire_v282.gd` appelle.
- Chaque chapitre est une quête du carnet (`journal_v56.gd`, sorte **« Grande histoire »**, en tête de la liste
  QUETES : épinglée en haut des quêtes en cours, icône ❂, cadre de braise) ; ses étapes « etat » regardent les
  trouvailles de l'histoire (`histoire_v282.trouvailles()`).
- Rien ne prend la caméra (la VR) : les scènes se jouent dans le monde, en bulles, en lumières et en sons.
- Les aventures déjà dans le jeu servent de témoins : on n'est pas obligé de les avoir faites, mais les
  habitants en parlent si on les a faites.
- Les séries de tests coupent le démarrage tout seul (`histoire_v282.demarrage_auto`, dans `_commun.gd`).
