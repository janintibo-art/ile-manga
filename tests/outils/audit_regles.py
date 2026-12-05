#!/usr/bin/env python3
"""V248 : le grand contrôle des règles (voir audit_regles.gd). Tout ce qui existe dans le jeu est passé en
revue, et ce qui échappe à une règle de fluidité est rangé par famille (le script qui l'a fabriqué).

    python3 tests/outils/audit_regles.py                    notre monde (de jour, de nuit), puis Ysmara
    python3 tests/outils/audit_regles.py --sans-ysmara --sans-nuit
    python3 tests/outils/audit_regles.py --lieux "foraine:1750,6,300;@geants;@nains"      (@nom : un lieu du voyage rapide)
    python3 tests/outils/audit_regles.py --journal tests/sorties/audit_regles.log     relire un journal

Le journal : tests/sorties/audit_regles.log ; le relevé : tests/sorties/audit_regles.txt.
"""
import argparse
import collections
import json
import os
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(ICI))
import lancer  # noqa: E402

ap = argparse.ArgumentParser()
ap.add_argument("--lieux", default="foraine:1750,6,300")
ap.add_argument("--sans-ysmara", action="store_true")
ap.add_argument("--sans-nuit", action="store_true")
ap.add_argument("--sans-maison", action="store_true")
ap.add_argument("--attente", type=float, default=4.0)
ap.add_argument("--exemples", type=int, default=3)
ap.add_argument("--heure", type=float, default=14.0)
ap.add_argument("--delai", type=int, default=2400)
ap.add_argument("--sortie", default="audit_regles")
ap.add_argument("--journal", default="")
ap.add_argument("--top", type=int, default=25)
args = ap.parse_args()

lieux = []
for bout in [b for b in args.lieux.split(";") if b]:
    if bout.startswith("@"):
        # un lieu du voyage rapide, par son nom (@geants, @neo, @tazira…)
        lieux.append([bout[1:]])
        continue
    nom, xyz = bout.split(":")
    lieux.append([nom] + [float(v) for v in xyz.split(",")])
params = {"lieux": lieux, "ysmara": not args.sans_ysmara, "nuit": not args.sans_nuit, "maison": not args.sans_maison, "attente": args.attente,
          "exemples": args.exemples, "heure": args.heure}
if args.journal:
    journal = args.journal
else:
    main = open(lancer.MAIN_SRC, encoding="utf-8").read()
    main += "\n\n" + open(os.path.join(lancer.SERIES, "_commun.gd"), encoding="utf-8").read()
    main += "\n\n" + open(os.path.join(lancer.SERIES, "_regles.gd"), encoding="utf-8").read()
    main += "\n\n" + open(os.path.join(ICI, "audit_regles.gd"), encoding="utf-8").read()
    lancer.synchroniser()
    with open(os.path.join(lancer.COPIE, "pcvr", "audit_args.json"), "w", encoding="utf-8") as f:
        json.dump(params, f)
    journal = os.path.join(lancer.SORTIES, args.sortie + ".log")
    lancer.godot(main, journal, args.delai)
    os.remove(os.path.join(lancer.COPIE, "pcvr", "audit_args.json"))

# ce que disent les colonnes de chaque règle, et celle qui compte comme « échappe à la règle »
REGLES = collections.OrderedDict([
    ("portee", ("LA PORTÉE DE VUE (V192) : un objet de moins de 30 m n'est plus dessiné au-delà d'une distance qui dépend de sa taille",
                ["objets", "SANS PORTÉE", "petits (< 60 cm) vus à 250 m et plus", "nappes sans portée (place inconnue sans carte)", "grands lots à portée courte", "LOTS QUI DISPARAISSENT DE PRÈS"], 1)),
    ("lampes", ("LES LAMPES : une lampe enfermée (sous terre, sous la mer) s'efface avec la distance ; à l'air libre, c'est le réglage « Lampes lointaines »",
                ["lampes", "ENFERMÉES SANS FONDU", "avec ombre", "allumées", "qui comptent d'ici", "à l'air libre, sans fondu (le réglage)"], 1)),
    ("particules", ("LES PARTICULES DU PROCESSEUR (V218) : loin, elles sont calculées moins souvent, puis plus du tout",
                    ["jeux", "INCONNUS DE LA VEILLE", "SANS PORTÉE DE VUE", "effets d'un instant", "grands jeux (toujours dessinés)"], 2)),
    ("particules_carte", ("LES PARTICULES DE LA CARTE GRAPHIQUE", ["jeux", "SANS PORTÉE", "grands jeux (toujours dessinés)"], 1)),
    ("calculs", ("CE QUI TRAVAILLE À CHAQUE IMAGE (V218) : loin du joueur, on ne calcule plus",
                 ["nœuds", "À PLUS DE 600 m", "sans place (les chefs d'orchestre)"], 1)),
    ("animations", ("LES ANIMATIONS QUI TOURNENT", ["en cours", "À PLUS DE 600 m"], 1)),
    ("sons", ("LES SONS QUI JOUENT", ["en cours", "SANS DISTANCE MAXIMALE", "hors de portée"], 1)),
    ("paliers", ("LES PALIERS DE LOIN (V211) : un gros maillage (1 500 triangles et plus) a ses versions allégées",
                 ["gros maillages", "INCONNUS DE L'ALLÈGEMENT", "vus, rien à gagner", "importés (ont leurs paliers)", "allégés par le jeu", "à squelette (on n'y touche pas)"], 1)),
    ("petits_loin", ("LES TOUT PETITS OBJETS VUS DE LOIN : moins de 36 cm, dessinés à plus de 700 fois leur taille (moins de 2 points)",
                     ["OBJETS", "leurs appels", "avec ombre"], 0)),
    ("grands_corps", ("LES GRANDS CORPS (un géant, un mammouth : 4 m et plus) : leur portée de vue doit suivre leur vraie taille",
                      ["maillages", "PORTÉE TROP COURTE"], 1)),
    ("point_zero", ("RESTÉS AU POINT ZÉRO DU MONDE : créés là, jamais placés, visibles sous le sol du village de départ",
                    ["OBJETS", "leurs triangles"], 0)),
    ("sous_terre", ("SOUS TERRE (V215, V232) : ce qui est sous le sol ; le relief qui cache ne doit pas être au-dessus",
                    ["objets", "visibles", "leurs triangles", "SOUS LE RELIEF QUI CACHE", "dessinés d'ici", "leurs triangles d'ici"], 3)),
])

passes, compte, exemples, pret = [], {}, collections.defaultdict(list), None
relief, relief_qui, lents = None, [], None
dessin = {}
lampes = {}
fini = False
for x in open(journal, encoding="utf-8", errors="replace"):
    c = x.rstrip("\n").split("\t")
    if c[0] == "REG_PASSE":
        passes.append(c[1:])
    elif c[0] == "REG" and len(c) >= 10:
        compte[(c[1], c[2], c[3])] = [int(v) for v in c[4:10]]
    elif c[0] == "REG_EX" and len(c) >= 6:
        exemples[(c[1], c[2], c[3])].append((c[4], c[5]))
    elif c[0] == "REG_DESSIN":
        dessin[c[1]] = [int(v) for v in c[2:6]]
    elif c[0] == "REG_LAMPES":
        lampes[c[1]] = ([int(v) for v in c[2:7]] + [0, 0])[:5]
    elif c[0] == "REG_PRET":
        pret = c[1:]
    elif c[0] == "REG_RELIEF":
        relief = [int(v) for v in c[1:5]]
    elif c[0] == "REG_RELIEF_QUI":
        relief_qui.append(c[1])
    elif c[0] == "REG_LENTS":
        lents = int(c[1])
    elif c[0] == "REG_FIN":
        fini = True

sortie = os.path.join(lancer.SORTIES, args.sortie + ".txt")
bilan = {}
with open(sortie, "w", encoding="utf-8") as f:
    f.write("LE GRAND CONTRÔLE DES RÈGLES%s\n" % ("" if fini else "  (ATTENTION : le contrôle ne s'est pas terminé)"))
    for p in passes:
        f.write("passe « %s » : le joueur en (%s, %s, %s), %s nœuds\n" % tuple(p[:5]))
    if relief:
        f.write("le relief qui cache : %d objets sous terre à sa pose ; depuis, %d objets arrivés sous terre l'ont troué (%d carrés retirés) ; il en reste %d triangles\n" % tuple(relief))
        for q in relief_qui:
            f.write("    %s\n" % q)
    if lents is not None:
        f.write("objets restés sans forme, revus une fois par minute : %d\n" % lents)
    for p in [p[0] for p in passes]:
        f.write("\n" + "=" * 100 + "\nPASSE « %s »\n" % p)
        if p in dessin:
            o, a, po, pa = dessin[p]
            f.write("d'ici, à portée de vue : %d objets, %d appels ; dont %d tout petits vus de trop loin (%d appels, %.0f %%)\n"
                    % (o, a, po, pa, 100.0 * pa / max(1, a)))
        if p in lampes:
            f.write("lampes allumées : %d ; qui comptent d'ici (pas éteintes par leur fondu) : %d, dont %d à plus de 400 m\n" % tuple(lampes[p][:3]))
            f.write("lampes rangées par le gardien : %d enfermées (elles ont son fondu), %d à l'air libre (le réglage de l'auteur)\n" % tuple(lampes[p][3:5]))
        for regle, (titre, colonnes, fautive) in REGLES.items():
            lignes = [(fam, v) for (pp, r, fam), v in compte.items() if pp == p and r == regle]
            if not lignes:
                continue
            tot = [sum(v[i] for _, v in lignes) for i in range(len(colonnes))]
            bilan[(p, regle)] = tot
            f.write("\n%s\n  en tout : %s\n" % (titre, " ; ".join("%s %d" % (colonnes[i], tot[i]) for i in range(len(colonnes)))))
            lignes.sort(key=lambda fv: (-fv[1][fautive], -fv[1][5 if regle in ("sous_terre", "portee") else 0], -fv[1][0]))
            for fam, v in lignes[:args.top]:
                if v[fautive] == 0 and regle not in ("lampes", "calculs", "sous_terre", "paliers", "portee"):
                    continue
                if regle == "paliers" and v[1] == 0:
                    continue
                if regle == "portee" and v[1] == 0 and v[5] == 0:
                    continue
                if regle == "sous_terre" and v[3] == 0 and v[4] == 0:
                    continue
                f.write("  %-34s %s\n" % (fam, " ; ".join("%s %d" % (colonnes[i], v[i]) for i in range(len(colonnes)) if v[i])))
                cles = [regle] + {"lampes": ["lampes_ombre"], "portee": ["portee_courte"], "sous_terre": ["sous_cache"], "particules": ["particules_portee"]}.get(regle, [])
                for cle in cles:
                    for chemin, info in exemples.get((p, cle, fam), []):
                        f.write("      %s  (%s)\n" % (chemin, info))
    f.write("\n" + "=" * 100 + "\nLE BILAN (ce qui échappe à chaque règle, par passe)\n")
    for regle, (titre, colonnes, fautive) in REGLES.items():
        f.write("%-18s %s\n" % (regle, " | ".join("%s : %d %s" % (p[0], bilan.get((p[0], regle), [0] * 6)[fautive], colonnes[fautive].lower()) for p in passes)))
print("relevé :", sortie)
for p in passes:
    if p[0] in lampes:
        print("lampes %-14s allumées %d ; qui comptent d'ici %d ; dont à plus de 400 m %d ; enfermées %d ; à l'air libre %d" % ((p[0],) + tuple(lampes[p[0]])))
for regle, (titre, colonnes, fautive) in REGLES.items():
    print("%-18s %s" % (regle, " | ".join("%s %d" % (p[0], bilan.get((p[0], regle), [0] * 6)[fautive]) for p in passes)))
if not fini:
    print("ATTENTION : le contrôle ne s'est pas terminé (voir le journal)")
    sys.exit(1)
