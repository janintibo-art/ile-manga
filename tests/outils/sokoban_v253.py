#!/usr/bin/env python3
"""V253 : les énigmes de caisses de la Glacière (sous Pogo-les-Glaces). Un solveur (le plus petit nombre de
poussées, en largeur) et un générateur (on part de la salle rangée et l'on TIRE les caisses au hasard : une
énigme ainsi faite a toujours une solution), pour choisir trois salles de plus en plus difficiles.

    python3 tests/outils/sokoban_v253.py verifier        (les salles du jeu : solubles ? combien de poussées ?)
    python3 tests/outils/sokoban_v253.py chercher N L H CAISSES PILIERS MIN MAX GRAINE

Notation : # mur, espace sol, $ caisse, . marque, * caisse sur sa marque, @ l'entrée (le joueur arrive là),
E la sortie (une case de sol, au bord, où la porte s'ouvre). Le haut de la carte est le fond de la salle.
"""
import random
import sys
from collections import deque

DIRS = [(0, 1), (0, -1), (1, 0), (-1, 0)]

# Les trois salles du jeu (recopiées dans pcvr/scripts/planete_v222/glaciere_caves.gd : NIVEAUX)
SALLES = {
    # 1. la Cave aux Sardines (deux caisses : on apprend)
    "sardines": [
        "###E###",
        "#     #",
        "#. . ##",
        "#  #$ #",
        "#  $  #",
        "#  @  #",
        "#######",
    ],
    # 2. la Cave aux Glaces (trois caisses, une salle étroite)
    "glaces": [
        "###E###",
        "# .  ##",
        "#     #",
        "# ..$##",
        "#  #  #",
        "## $$ #",
        "#  @  #",
        "#######",
    ],
    # 3. la Grande Cave (quatre blocs de glace)
    "grande": [
        "####E####",
        "#    .. #",
        "#  # $  #",
        "#   ### #",
        "## $  $ #",
        "#.   $# #",
        "##  @  .#",
        "#########",
    ],
}


def lire(carte):
    murs, caisses, marques = set(), set(), set()
    entree = sortie = None
    for y, ligne in enumerate(carte):
        for x, c in enumerate(ligne):
            p = (x, y)
            if c == "#":
                murs.add(p)
            if c in "$*":
                caisses.add(p)
            if c in ".*":
                marques.add(p)
            if c == "@":
                entree = p
            if c == "E":
                sortie = p
    return murs, frozenset(caisses), frozenset(marques), entree, sortie


def accessibles(murs, caisses, depart):
    vus = {depart}
    pile = [depart]
    while pile:
        x, y = pile.pop()
        for dx, dy in DIRS:
            q = (x + dx, y + dy)
            # (hors de la carte : rien ; par la sortie ouverte, on ne s'en va pas à l'infini)
            if q[0] < 0 or q[1] < 0 or q[0] > 40 or q[1] > 40:
                continue
            if q not in vus and q not in murs and q not in caisses:
                vus.add(q)
                pile.append(q)
    return vus


def coins_morts(murs, marques, cases):
    """Les cases où une caisse ne ressort plus (un coin) et qui ne sont pas des marques."""
    morts = set()
    for (x, y) in cases:
        if (x, y) in marques:
            continue
        h = (x, y - 1) in murs or (x, y + 1) in murs
        v = (x - 1, y) in murs or (x + 1, y) in murs
        if h and v:
            morts.add((x, y))
    return morts


def resoudre(murs, caisses, marques, joueur, limite=2_000_000):
    """Le plus petit nombre de poussées (et la suite des poussées : [(case de la caisse, direction)])."""
    cases = {(x, y) for x in range(-1, 40) for y in range(-1, 40)} - murs
    morts = coins_morts(murs, marques, cases)
    def cle(cs, j):
        reg = accessibles(murs, cs, j)
        return (cs, min(reg)), reg
    k0, reg0 = cle(caisses, joueur)
    file = deque([(caisses, joueur, [])])
    vus = {k0}
    while file:
        cs, j, chemin = file.popleft()
        if cs == marques:
            return chemin
        reg = accessibles(murs, cs, j)
        for c in cs:
            for dx, dy in DIRS:
                derriere = (c[0] - dx, c[1] - dy)
                devant = (c[0] + dx, c[1] + dy)
                if derriere not in reg or devant in murs or devant in cs or devant in morts:
                    continue
                n = frozenset((cs - {c}) | {devant})
                k, _ = cle(n, c)
                if k in vus:
                    continue
                vus.add(k)
                if len(vus) > limite:
                    return None
                file.append((n, c, chemin + [(c, (dx, dy))]))
    return None


def verifier(nom, carte):
    murs, caisses, marques, entree, sortie = lire(carte)
    murs_jeu = murs | {sortie}            # (la porte est fermée tant qu'on n'a pas fini)
    sol = resoudre(murs_jeu, caisses, marques, entree)
    if sol is None:
        print("%s : PAS DE SOLUTION" % nom)
        return False
    # une fois rangée, on va de l'entrée à la sortie (la porte ouverte)
    reg = accessibles(murs, marques, entree)
    ok_sortie = sortie in reg
    virages = sum(1 for a, b in zip(sol, sol[1:]) if a[1] != b[1] or (a[0][0] + a[1][0], a[0][1] + a[1][1]) != b[0])
    print("%s : %d caisses, %d poussées, %d reprises ; la sortie libre une fois rangée : %s" % (nom, len(caisses), len(sol), virages, ok_sortie))
    return ok_sortie


def generer(L, H, n, piliers, graine, tirages=400):
    r = random.Random(graine)
    murs = set()
    for x in range(L + 2):
        murs.add((x, 0))
        murs.add((x, H + 1))
    for y in range(H + 2):
        murs.add((0, y))
        murs.add((L + 1, y))
    entree = ((L + 1) // 2, H)
    sortie = ((L + 1) // 2, 0)
    murs.discard(sortie)
    interieur = [(x, y) for x in range(1, L + 1) for y in range(1, H + 1)]
    libres = [p for p in interieur if p != entree and abs(p[0] - entree[0]) + abs(p[1] - entree[1]) > 1 and p != (sortie[0], 1)]
    pil = set(r.sample(libres, piliers))
    murs |= pil
    murs_jeu = murs | {sortie}
    cases = [p for p in interieur if p not in murs and p != entree and p != (sortie[0], 1)]
    marques = frozenset(r.sample(cases, n))
    # la salle rangée doit laisser passer de l'entrée à la sortie
    if sortie not in accessibles(murs, marques, entree):
        return None
    # tirer les caisses (le joueur part d'une case libre)
    cs = set(marques)
    reg = accessibles(murs_jeu, cs, entree)
    j = entree
    for _ in range(tirages):
        reg = accessibles(murs_jeu, cs, j)
        coups = []
        for c in cs:
            for dx, dy in DIRS:
                p = (c[0] + dx, c[1] + dy)          # le joueur, à côté de la caisse
                q = (p[0] + dx, p[1] + dy)          # là où il recule
                if p in reg and q not in murs_jeu and q not in cs:
                    coups.append((c, p, q))
        if not coups:
            break
        c, p, q = r.choice(coups)
        cs.discard(c)
        cs.add(p)
        j = q
    caisses = frozenset(cs)
    if caisses & marques or entree in caisses or any(c[1] == 1 and c[0] == sortie[0] for c in caisses):
        return None
    sol = resoudre(murs_jeu, caisses, marques, entree)
    if sol is None:
        return None
    carte = []
    for y in range(H + 2):
        ligne = ""
        for x in range(L + 2):
            p = (x, y)
            if p == sortie:
                ligne += "E"
            elif p in murs:
                ligne += "#"
            elif p in caisses and p in marques:
                ligne += "*"
            elif p in caisses:
                ligne += "$"
            elif p in marques:
                ligne += "."
            elif p == entree:
                ligne += "@"
            else:
                ligne += " "
        carte.append(ligne)
    return carte, len(sol)


def generer2(L, H, n, piliers, graine, limite=400_000):
    """Mieux que des tirages au hasard : depuis la salle rangée, TOUTES les positions qu'on atteint en tirant
    (une recherche en largeur, à l'envers) ; on garde la plus éloignée d'où l'on part de l'entrée. Sa distance
    est le plus petit nombre de poussées pour la ranger."""
    r = random.Random(graine)
    murs = set()
    for x in range(L + 2):
        murs.add((x, 0))
        murs.add((x, H + 1))
    for y in range(H + 2):
        murs.add((0, y))
        murs.add((L + 1, y))
    entree = ((L + 1) // 2, H)
    sortie = ((L + 1) // 2, 0)
    murs.discard(sortie)
    interieur = [(x, y) for x in range(1, L + 1) for y in range(1, H + 1)]
    libres = [p for p in interieur if p != entree and abs(p[0] - entree[0]) + abs(p[1] - entree[1]) > 1 and p != (sortie[0], 1)]
    murs |= set(r.sample(libres, piliers))
    murs_jeu = murs | {sortie}
    cases = [p for p in interieur if p not in murs and p != entree and p != (sortie[0], 1)]
    if len(cases) < n + 4:
        return None
    marques = frozenset(r.sample(cases, n))
    if sortie not in accessibles(murs, marques, entree):
        return None
    if len(accessibles(murs_jeu, frozenset(), entree)) != len([p for p in interieur if p not in murs]):
        return None
    # les points de départ : chaque région libre autour de la salle rangée
    debut = []
    vus = {}
    libres2 = [p for p in interieur if p not in murs and p not in marques]
    deja = set()
    for p in libres2:
        if p in deja:
            continue
        reg = accessibles(murs_jeu, marques, p)
        deja |= reg
        k = (marques, min(reg))
        vus[k] = 0
        debut.append((marques, p))
    file = deque(debut)
    meilleur = None
    while file:
        cs, j = file.popleft()
        reg = accessibles(murs_jeu, cs, j)
        d = vus[(cs, min(reg))]
        if entree in reg and not (cs & marques) and entree not in cs and (sortie[0], 1) not in cs:
            if meilleur is None or d > meilleur[0]:
                meilleur = (d, cs)
        for c in cs:
            for dx, dy in DIRS:
                p = (c[0] + dx, c[1] + dy)
                q = (p[0] + dx, p[1] + dy)
                if p in reg and q not in murs_jeu and q not in cs:
                    n2 = frozenset((cs - {c}) | {p})
                    reg2 = accessibles(murs_jeu, n2, q)
                    k = (n2, min(reg2))
                    if k not in vus:
                        vus[k] = d + 1
                        if len(vus) > limite:
                            return None
                        file.append((n2, q))
    if meilleur is None:
        return None
    caisses = meilleur[1]
    carte = []
    for y in range(H + 2):
        ligne = ""
        for x in range(L + 2):
            p = (x, y)
            if p == sortie:
                ligne += "E"
            elif p in murs:
                ligne += "#"
            elif p in caisses and p in marques:
                ligne += "*"
            elif p in caisses:
                ligne += "$"
            elif p in marques:
                ligne += "."
            elif p == entree:
                ligne += "@"
            else:
                ligne += " "
        carte.append(ligne)
    return carte, meilleur[0]


def main():
    if len(sys.argv) > 1 and sys.argv[1] == "chercher":
        N, L, H, n, piliers, mn, mx, graine = (int(v) for v in sys.argv[2:10])
        trouves = []
        for g in range(graine, graine + N):
            res = generer2(L, H, n, piliers, g)
            if res is None:
                continue
            carte, pousses = res
            if mn <= pousses <= mx:
                trouves.append((pousses, g, carte))
        trouves.sort(reverse=True)
        for pousses, g, carte in trouves[:6]:
            print("graine %d : %d poussées" % (g, pousses))
            for ligne in carte:
                print("   ", repr(ligne))
        return
    if len(sys.argv) > 1 and sys.argv[1] == "solutions":
        # pour les essais (tests/series/95_ysmara_caves.gd) : [colonne, ligne de la caisse, dx, dy] par poussée
        for nom, carte in SALLES.items():
            murs, caisses, marques, entree, sortie = lire(carte)
            sol = resoudre(murs | {sortie}, caisses, marques, entree)
            print('\t"%s": [%s],' % (nom, ", ".join("[%d, %d, %d, %d]" % (c[0], c[1], d[0], d[1]) for c, d in sol)))
        return
    ok = True
    for nom, carte in SALLES.items():
        ok = verifier(nom, carte) and ok
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
