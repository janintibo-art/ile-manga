#!/usr/bin/env python3
"""V254 : les énigmes de la glace qui glisse (le deuxième étage de la Glacière, sous Pogo-les-Glaces).
Un bloc de glace qu'on pousse glisse sur la glace polie jusqu'à ce qu'il bute (un mur, un autre bloc) ou
qu'il entre dans un tas de neige (il s'y arrête). Les flocons gravés sont sur des tas de neige : un bloc qui
glisse s'y arrête aussi. Un solveur (le plus petit nombre de poussées, en largeur) et un générateur (des
salles au hasard, gardées si elles demandent assez de poussées et pas trop).

    python3 tests/outils/sokoban_v254.py verifier        (les salles du jeu : solubles ? combien de poussées ?)
    python3 tests/outils/sokoban_v254.py solutions       (les poussées, à recopier dans les essais)
    python3 tests/outils/sokoban_v254.py chercher N L H BLOCS PILIERS NEIGES MIN MAX GRAINE

Notation : # mur, espace glace, $ bloc, . flocon (sur un tas de neige), , tas de neige, * bloc sur son flocon,
@ l'entrée (le joueur arrive là, la porte est juste dessous), E la sortie. Le haut de la carte est le fond.
"""
import random
import sys
from collections import deque

DIRS = [(0, 1), (0, -1), (1, 0), (-1, 0)]

# Les salles du jeu (recopiées dans pcvr/scripts/planete_v222/glaciere_caves.gd : NIVEAUX)
SALLES = {
    # 1. le Lac Gelé (deux blocs : on apprend que ça glisse)
    "lac": [
        "###E###",
        "# #   #",
        "# $ , #",
        "# $ #.#",
        "#    .#",
        "##    #",
        "#  @  #",
        "#######",
    ],
    # 2. la Salle des Miroirs (trois blocs, des piliers, de la neige)
    "miroirs": [
        "####E####",
        "#     ###",
        "#  #  , #",
        "#     . #",
        "# #   $ #",
        "#   $$  #",
        "# .  . ,#",
        "#   @#  #",
        "#########",
    ],
}


def lire(carte):
    murs, blocs, cibles, neiges = set(), set(), set(), set()
    entree = sortie = None
    for y, ligne in enumerate(carte):
        for x, c in enumerate(ligne):
            p = (x, y)
            if c in "#E":
                murs.add(p)
            if c == "E":
                sortie = p
            if c in "$*":
                blocs.add(p)
            if c in ".*":
                cibles.add(p)
                neiges.add(p)
            if c == ",":
                neiges.add(p)
            if c == "@":
                entree = p
    return murs, frozenset(blocs), frozenset(cibles), frozenset(neiges), entree, sortie


def accessibles(murs, blocs, depart):
    vu = {depart}
    f = deque([depart])
    while f:
        c = f.popleft()
        for d in DIRS:
            n = (c[0] + d[0], c[1] + d[1])
            if n in vu or n in murs or n in blocs:
                continue
            vu.add(n)
            f.append(n)
    return vu


def glisser(murs, blocs, neiges, c, d):
    """Où s'arrête le bloc poussé de c dans le sens d (c s'il ne bouge pas)."""
    p = c
    while True:
        n = (p[0] + d[0], p[1] + d[1])
        if n in murs or n in blocs:
            return p
        p = n
        if p in neiges:
            return p


def resoudre(murs, blocs, cibles, neiges, joueur, limite=3_000_000):
    """Le plus petit nombre de poussées : [(x, y, dx, dy), …] ou None."""
    def cle(bl, j):
        acc = accessibles(murs, bl, j)
        return (bl, min(acc)), acc
    k0, acc0 = cle(blocs, joueur)
    prec = {k0: None}
    f = deque([(blocs, joueur, acc0, k0)])
    while f and len(prec) < limite:
        bl, j, acc, k = f.popleft()
        if bl == cibles:
            chemin = []
            while prec[k] is not None:
                k, coup = prec[k]
                chemin.append(coup)
            return chemin[::-1]
        for c in bl:
            for d in DIRS:
                derriere = (c[0] - d[0], c[1] - d[1])
                if derriere not in acc:
                    continue
                reste = bl - {c}
                fin = glisser(murs, reste, neiges, c, d)
                if fin == c:
                    continue
                nb = frozenset(reste | {fin})
                nk, nacc = cle(nb, derriere)
                if nk in prec:
                    continue
                prec[nk] = (k, (c[0], c[1], d[0], d[1]))
                f.append((nb, derriere, nacc, nk))
    return None


def verifier(nom, carte):
    murs, blocs, cibles, neiges, entree, sortie = lire(carte)
    h = len(carte)
    w = len(carte[0])
    libres = {(x, y) for y in range(h) for x in range(w) if (x, y) not in murs and (x, y) not in blocs}
    acc = accessibles(murs, blocs, entree)
    sol = resoudre(murs, blocs, cibles, neiges, entree)
    ok = sol is not None
    fin_ok = False
    if ok:
        bl = set(blocs)
        for x, y, dx, dy in sol:
            bl.remove((x, y))
            bl.add(glisser(murs, bl, neiges, (x, y), (dx, dy)))
        # à la fin, de l'entrée, on rejoint la porte de la sortie (la case sous elle)
        devant = (sortie[0], sortie[1] + 1)
        fin_ok = devant in accessibles(murs, frozenset(bl), entree)
    print("%-8s %d blocs, %d flocons, %d tas de neige : %s ; cases libres atteintes au départ %d/%d ; la sortie à la fin : %s"
          % (nom, len(blocs), len(cibles), len(neiges) - len(cibles), ("%d poussées" % len(sol)) if ok else "SANS SOLUTION",
             len(libres & acc), len(libres), "oui" if fin_ok else "NON"))
    return ok and fin_ok and len(libres & acc) == len(libres)


def chercher(n, L, H, nb, piliers, neiges_n, mini, maxi, graine):
    """Des salles au hasard (une entrée en bas au milieu, la sortie en haut au milieu) : on garde les plus longues
    qui restent sous maxi poussées."""
    rng = random.Random(graine)
    gardees = []
    essais = 0
    while len(gardees) < n and essais < 20000:
        essais += 1
        carte = [["#"] * L for _ in range(H)]
        for y in range(1, H - 1):
            for x in range(1, L - 1):
                carte[y][x] = " "
        cx = L // 2
        carte[0][cx] = "E"
        joueur = (cx, H - 2)
        interieur = [(x, y) for y in range(1, H - 1) for x in range(1, L - 1) if (x, y) != joueur and (x, y) != (cx, 1)]
        rng.shuffle(interieur)
        i = 0
        for _ in range(piliers):
            x, y = interieur[i]
            i += 1
            carte[y][x] = "#"
        for _ in range(nb):
            x, y = interieur[i]
            i += 1
            carte[y][x] = "."
        for _ in range(neiges_n):
            x, y = interieur[i]
            i += 1
            carte[y][x] = ","
        for _ in range(nb):
            x, y = interieur[i]
            i += 1
            carte[y][x] = "$"
        carte[joueur[1]][joueur[0]] = "@"
        lignes = ["".join(r) for r in carte]
        murs, blocs, cibles, neiges, entree, sortie = lire(lignes)
        libres = {(x, y) for y in range(H) for x in range(L) if (x, y) not in murs and (x, y) not in blocs}
        if len(libres & accessibles(murs, blocs, entree)) != len(libres):
            continue
        sol = resoudre(murs, blocs, cibles, neiges, entree, limite=400_000)
        if sol is None or not (mini <= len(sol) <= maxi):
            continue
        bl = set(blocs)
        for x, y, dx, dy in sol:
            bl.remove((x, y))
            bl.add(glisser(murs, bl, neiges, (x, y), (dx, dy)))
        if (sortie[0], sortie[1] + 1) not in accessibles(murs, frozenset(bl), entree):
            continue
        gardees.append((len(sol), lignes))
        print("# %d poussées (essai %d)" % (len(sol), essais))
        for ligne in lignes:
            print('        "%s",' % ligne)
        sys.stdout.flush()
    return gardees


def main():
    a = sys.argv[1:]
    if not a or a[0] == "verifier":
        ok = all(verifier(n, c) for n, c in SALLES.items())
        print("TOUT VA BIEN" if ok else "À REVOIR")
        sys.exit(0 if ok else 1)
    if a[0] == "solutions":
        for n, c in SALLES.items():
            murs, blocs, cibles, neiges, entree, sortie = lire(c)
            sol = resoudre(murs, blocs, cibles, neiges, entree)
            print('\t"%s": %s,' % (n, [list(s) for s in sol] if sol else None))
        return
    if a[0] == "chercher":
        n, L, H, nb, piliers, neiges_n, mini, maxi, graine = (int(x) for x in a[1:10])
        chercher(n, L, H, nb, piliers, neiges_n, mini, maxi, graine)


if __name__ == "__main__":
    main()
