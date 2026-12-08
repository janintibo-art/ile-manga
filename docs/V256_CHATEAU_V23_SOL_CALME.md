# V256 — le château d'Ombrelac v23, et le sol d'Ysmara plus calme

## Le château d'Ombrelac v23 : les Sept Énigmes de l'Étoile

Le zip de l'auteur (`ext_chateau_ombrelac_v23.zip`), appliqué tel quel (`git apply` du patch ; identique au
dossier `fichiers/` du zip). Rien d'autre du jeu n'est touché. Le détail : `docs/EXT_CHATEAU_OMBRELAC.md`
(section v23).

- Dans la Salle des Cercles, l'étoile à sept branches : chaque rune dit une énigme en vers ; chacune se résout
  avec un sort qui existe déjà (Lumière, Boule de feu, Gel, Lévitation, Télékinésie, Soin, Foudre), à un
  endroit du château (la table du Conseil, les vasques de la Cour des Épreuves, la fontaine à la gargouille,
  la colonne de la chouette, la volière, la rose de lune, la sphère d'orage).
- La quête « Les Sept Énigmes de l'Étoile » chez Dame Sortelame ; tout est sauvegardé.
- Les textes du château (v19 à v23) ne sont pas encore traduits en anglais et en espagnol.

## Le sol d'Ysmara plus calme

L'auteur, sur les photos 7 (les récifs), 8 (le bord), 14 et 15 (Mycelia) : « la texture du sol fait un peu
fouillis et casse le côté un peu épuré de la planète ».

Le fouillis venait du grain fin de deux sols : la mousse violette (la forêt, Mycelia) et le basalte des
récifs : un petit bruit (des taches d'un demi-mètre), les matières ajoutées à la V226 (leur grain, leurs
paillettes, leurs bosses), et, aux récifs, un second réseau de veines fines et un éclat blanc de près.

`sol.gdshader` reçoit `calme` (0 : comme avant ; 1 : épuré) : ce grain fin se calme ; il reste les grandes
taches douces de la mousse, ses plaques turquoise, les grandes veines bleues des récifs (qui luisent la nuit).
Le cratère, le désert et la banquise ne changent pas.

Montré en trois versions (A comme avant, B adouci, C épuré) sur les quatre photos : l'auteur a choisi **C**
pour la mousse. Pour les récifs, pas de réponse : C aussi (c'est lui qui avait montré la photo 7) ; une seule
valeur à changer s'il préfère autre chose.
