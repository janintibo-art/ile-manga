#!/usr/bin/env python3
"""V241 — Les objets, refaits : portes, coffres, serrures, grilles, la pierre qui glisse, ce qui se casse
(caisses, tonneaux, paniers, jarres) et ce qu'on ramasse (pièces, gemmes).

    python3 tests/outils/sons/objets.py [DOSSIER]   (par défaut www/assets/sons/sfx)
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from synth import SFX, SR, Atelier, ecrire_famille  # noqa: E402
from coups import corps, claque  # noqa: E402


# ------------------------------------------------------------------ briques
def grincement(A, s, f_debut, f_fin, resonances=((600, 1.0), (1500, 0.5), (2700, 0.25)), q=22, regularite=0.97):
    """Un gond, une planche : le frottement collant (des à-coups rapides) excite le bois ou le fer.
    f_debut → f_fin : la cadence des à-coups (elle suit la vitesse du mouvement)."""
    t = A.t(s)
    u = t / s
    f = f_debut + (f_fin - f_debut) * u + 4 * np.sin(2 * np.pi * A.rng.uniform(1.5, 3.5) * t)
    ph = np.cumsum(f) / SR
    imp = np.zeros(t.size)
    k = np.nonzero(np.diff(np.floor(ph)) > 0)[0]
    imp[k] = 1 + 0.35 * A.rng.standard_normal(k.size)
    imp *= A.rng.uniform(0, 1, t.size) < regularite + (1 - regularite) * 0.5
    y = sum(A.resonateur(imp, fr * A.rng.uniform(0.95, 1.05), q) * g for fr, g in resonances)
    y = y / (np.max(np.abs(y)) + 1e-9)
    bruit = A.passe_bande(A.blanc(s), 1500, 5000)
    y += 0.05 * bruit / (np.max(np.abs(bruit)) + 1e-9)
    return y * A.adsr(s, min(0.08, s / 4), 0.05, 0.85, min(0.15, s / 3))


def clic_metal(A, f=None, force=1.0):
    """Un loquet, un cliquet : un petit choc métallique très amorti."""
    f = f or A.rng.uniform(2200, 4200)
    y = A.modal("metal", f, 0.06, eclat=0.6, amortir=8) * 0.7
    c = claque(A, 0.002, 3000, 12000, 1.0)
    y[:c.size] += c
    return y * force


def piece(A, f=None, s=0.35):
    """Une pièce : un disque de métal, il chante clair et longtemps."""
    f = f or A.rng.uniform(3200, 5600)
    return A.modal("metal_plaque", f, s, eclat=0.9, amortir=A.rng.uniform(2.5, 4.0))


def bois_casse(A, force=1.0):
    """Une latte qui se rompt : un craquement (des fibres qui lâchent) et le toc du morceau."""
    s = 0.12
    y = np.zeros(A.n(s))
    A.place(y, A.grains(0.05, 12000, 800, 7000, (0.0002, 0.0012), env=A.env_exp(0.05, 0.001, 0.012), aigus=0.3), 0.0, 0.8 * force)
    A.place(y, A.frappe("bois", A.rng.uniform(300, 700), 0.1, durete=0.7, eclat=0.6, amortir=1.5), 0.002, 0.7 * force)
    return y


def rebonds(A, s, nb, fabrique, depart=0.12):
    """Des morceaux qui retombent et rebondissent (de plus en plus près, de plus en plus doux)."""
    y = np.zeros(A.n(s))
    t = depart
    for i in range(nb):
        A.place(y, fabrique(A), t, A.rng.uniform(0.2, 0.6) * (0.85 ** i))
        t += A.rng.uniform(0.03, 0.16) * (0.9 ** i)
        if t > s - 0.1:
            break
    return y


# ------------------------------------------------------------------ portes
def porte_ouvre(A):
    s = 1.0
    y = np.zeros(A.n(s))
    A.place(y, clic_metal(A, A.rng.uniform(1600, 2600)), 0.0, 0.8)
    A.place(y, clic_metal(A, A.rng.uniform(1200, 2000), 0.5), A.rng.uniform(0.04, 0.07))
    d = A.rng.uniform(0.45, 0.7)
    A.place(y, grincement(A, d, A.rng.uniform(35, 60), A.rng.uniform(20, 35), ((A.rng.uniform(450, 700), 1.0), (A.rng.uniform(1100, 1500), 0.5), (2400, 0.2))), 0.1, A.rng.uniform(0.25, 0.5))
    A.place(y, A.passe_bas(A.blanc(0.6), 300) * A.adsr(0.6, 0.15, 0.1, 0.6, 0.3), 0.1, 0.25)
    return A.piece(y, 0.3, 0.15, 3000)


def porte_ferme(A):
    s = 0.9
    y = np.zeros(A.n(s))
    A.place(y, A.passe_bas(A.blanc(0.22), 400) * A.adsr(0.22, 0.12, 0.05, 0.5, 0.05), 0.0, 0.25)
    t = 0.2
    A.place(y, A.frappe("bois_creux", A.rng.uniform(85, 130), 0.5, durete=0.4, eclat=0.6, amortir=1.3), t, 1.0)
    A.place(y, corps(A, 0.25, 110, 50, 0.08, 0.6), t)
    A.place(y, clic_metal(A, A.rng.uniform(1800, 2800)), t + 0.008, 0.6)
    for k in range(int(A.rng.integers(1, 3))):
        A.place(y, clic_metal(A, A.rng.uniform(1500, 2500), 0.3), t + 0.04 + 0.03 * k)
    return A.piece(y, 0.45, 0.25, 2500)


def porte_grince(A):
    s = A.rng.uniform(2.2, 2.8)
    y = grincement(A, s, A.rng.uniform(15, 25), A.rng.uniform(40, 70), ((A.rng.uniform(380, 550), 1.0), (A.rng.uniform(900, 1200), 0.6), (A.rng.uniform(1900, 2300), 0.3), (3300, 0.12)), q=30, regularite=0.9)
    # la porte ralentit et repart : la cadence ondule
    y *= 0.7 + 0.3 * np.sin(2 * np.pi * A.rng.uniform(0.4, 0.8) * A.t(s)) ** 2
    return A.piece(y, 0.6, 0.25, 2500)


def grille(A):
    s = 1.2
    y = np.zeros(A.n(s))
    A.place(y, A.modal("metal", A.rng.uniform(350, 520), 0.9, eclat=0.75, amortir=2.0), 0.0, 0.6)
    c = claque(A, 0.004, 1500, 9000, 1.0)
    c[0] += 2.0
    A.place(y, c, 0.0)
    for k in range(int(A.rng.integers(3, 6))):
        A.place(y, clic_metal(A, A.rng.uniform(900, 1800), A.rng.uniform(0.2, 0.5)), A.rng.uniform(0.04, 0.35))
    A.place(y, grincement(A, 0.5, 50, 30, ((800, 1.0), (1900, 0.5), (3500, 0.2)), q=40), 0.1, 0.2)
    return A.piece(y, 0.6, 0.3, 3000)


def serrure(A):
    s = 0.6
    y = np.zeros(A.n(s))
    t = 0.0
    for k in range(int(A.rng.integers(3, 5))):
        A.place(y, clic_metal(A, A.rng.uniform(2500, 5000), A.rng.uniform(0.3, 0.6)), t)
        t += A.rng.uniform(0.05, 0.1)
    A.place(y, clic_metal(A, A.rng.uniform(1500, 2200), 1.0), t + 0.03)
    A.place(y, A.modal("metal", A.rng.uniform(800, 1100), 0.15, eclat=0.5, amortir=5), t + 0.03, 0.3)
    return A.piece(y, 0.2, 0.12, 4000)


# ------------------------------------------------------------------ coffres
def coffre(A):
    s = 0.9
    y = np.zeros(A.n(s))
    A.place(y, clic_metal(A, A.rng.uniform(1500, 2400)), 0.0, 0.9)
    A.place(y, A.frappe("bois_creux", A.rng.uniform(140, 210), 0.3, durete=0.4, eclat=0.5, amortir=1.8), 0.01, 0.6)
    A.place(y, grincement(A, A.rng.uniform(0.35, 0.5), A.rng.uniform(45, 70), A.rng.uniform(25, 40), ((A.rng.uniform(600, 900), 1.0), (1700, 0.4), (3000, 0.15))), 0.08, 0.3)
    return A.piece(y, 0.25, 0.1, 3500)


def coffre_verrou(A):
    s = 0.8
    y = np.zeros(A.n(s))
    t = 0.0
    for k in range(int(A.rng.integers(2, 4))):
        A.place(y, clic_metal(A, A.rng.uniform(1300, 2200), 0.9), t)
        A.place(y, A.frappe("bois_creux", A.rng.uniform(140, 200), 0.15, durete=0.5, eclat=0.4, amortir=2.5), t + 0.003, 0.5)
        t += A.rng.uniform(0.09, 0.16)
    return A.piece(y, 0.25, 0.12, 3500)


def pierre_glisse(A):
    s = A.rng.uniform(1.0, 1.4)
    env = A.adsr(s, 0.12, 0.1, 0.8, 0.25)
    frotte = A.grains(s, 9000, 150, 1800, (0.001, 0.005), env=env, aigus=0.0)
    gronde = A.passe_bas(A.brun(s), 120) * env
    y = frotte / (np.max(np.abs(frotte)) + 1e-9) * 0.7 + gronde / (np.max(np.abs(gronde)) + 1e-9) * 0.6
    # la fin : la dalle se cale
    y = np.concatenate([y, np.zeros(A.n(0.3))])
    A.place(y, corps(A, 0.25, 90, 45, 0.08, 0.6), s - 0.05)
    A.place(y, A.modal("pierre", A.rng.uniform(250, 400), 0.15, eclat=0.6, amortir=2), s - 0.05, 0.4)
    return A.piece(y, 0.5, 0.25, 2000)


# ------------------------------------------------------------------ ce qui se casse
def caisse_casse(A):
    s = 1.4
    y = np.zeros(A.n(s))
    A.place(y, corps(A, 0.2, 140, 60, 0.06, 0.8), 0.0)
    for k in range(int(A.rng.integers(3, 6))):
        A.place(y, bois_casse(A, A.rng.uniform(0.6, 1.0)), A.rng.uniform(0.0, 0.06))
    A.place(y, rebonds(A, 1.3, 10, lambda B: B.frappe("bois", B.rng.uniform(250, 650), 0.12, durete=0.6, eclat=0.6, amortir=1.5)), 0.0)
    return A.piece(y, 0.35, 0.1, 3500)


def tonneau_casse(A):
    s = 1.6
    y = np.zeros(A.n(s))
    A.place(y, A.frappe("bois_creux", A.rng.uniform(90, 130), 0.4, durete=0.5, eclat=0.6, amortir=1.5), 0.0, 1.0)
    for k in range(int(A.rng.integers(3, 6))):
        A.place(y, bois_casse(A, A.rng.uniform(0.6, 1.0)), A.rng.uniform(0.0, 0.08))
    # le cercle de fer qui tombe et sonne
    t = A.rng.uniform(0.2, 0.35)
    for k in range(3):
        A.place(y, A.modal("metal", A.rng.uniform(300, 420), 0.6, eclat=0.6, amortir=2.5), t, 0.35 * 0.6 ** k)
        t += 0.12 * 0.7 ** k
    A.place(y, rebonds(A, 1.4, 8, lambda B: B.frappe("bois", B.rng.uniform(250, 600), 0.12, durete=0.6, eclat=0.6, amortir=1.5)), 0.0)
    return A.piece(y, 0.35, 0.1, 3500)


def panier_casse(A):
    s = 0.8
    env = A.env_exp(s, 0.005, 0.15)
    y = A.grains(s, 6000, 700, 6000, (0.0004, 0.002), env=env, aigus=0.2)
    y = y / (np.max(np.abs(y)) + 1e-9)
    A.place(y, corps(A, 0.12, 160, 80, 0.04, 0.5), 0.0)
    return A.piece(y, 0.25, 0.08, 3500)


def jarre_casse(A):
    s = 1.0
    y = np.zeros(A.n(s))
    c = claque(A, 0.006, 1500, 10000, 1.0)
    c[0] += 2.0
    A.place(y, c, 0.0)
    A.place(y, A.modal("pierre", A.rng.uniform(700, 1100), 0.2, eclat=0.8, amortir=1.0), 0.0, 0.6)
    A.place(y, corps(A, 0.15, 180, 80, 0.04, 0.5), 0.0)
    A.place(y, rebonds(A, 0.9, 14, lambda B: B.modal("pierre", B.rng.uniform(1500, 4500), 0.05, eclat=0.6, amortir=2.5), depart=0.03), 0.0, 0.8)
    return A.piece(y, 0.3, 0.1, 4000)


# ------------------------------------------------------------------ ce qu'on ramasse
def ramasse(A):
    s = 0.35
    y = A.passe_bande(A.blanc(s), 600, 4000) * A.adsr(s, 0.05, 0.08, 0.3, 0.15) * 0.5
    A.place(y, A.frappe("bois", A.rng.uniform(500, 900), 0.08, durete=0.5, eclat=0.5, amortir=2), 0.1, 0.5)
    return y


def ramasse_pieces(A):
    s = 0.6
    y = np.zeros(A.n(s))
    t = 0.0
    for k in range(int(A.rng.integers(4, 8))):
        A.place(y, piece(A, s=0.4), t, A.rng.uniform(0.3, 1.0))
        t += A.rng.uniform(0.015, 0.05)
    return A.piece(y, 0.2, 0.08, 6000)


def ramasse_gemme(A):
    s = 0.7
    y = np.zeros(A.n(s))
    base = A.rng.uniform(1800, 2600)
    for k, r in enumerate([1.0, 1.5, 2.0][: int(A.rng.integers(2, 4))]):
        A.place(y, A.modal("verre", base * r, 0.6, eclat=0.7, amortir=1.2), 0.035 * k, 0.6 / (1 + k * 0.3))
    return A.piece(y, 0.4, 0.15, 7000)


FAMILLES = {"porte_ouvre": (porte_ouvre, 6), "porte_ferme": (porte_ferme, 6), "porte_grince": (porte_grince, 4),
            "grille": (grille, 4), "serrure": (serrure, 5), "coffre": (coffre, 6), "coffre_verrou": (coffre_verrou, 4),
            "pierre_glisse": (pierre_glisse, 4), "caisse_casse": (caisse_casse, 6), "tonneau_casse": (tonneau_casse, 4),
            "panier_casse": (panier_casse, 4), "jarre_casse": (jarre_casse, 5), "ramasse": (ramasse, 6),
            "ramasse_pieces": (ramasse_pieces, 6), "ramasse_gemme": (ramasse_gemme, 5)}


def main():
    dossier = sys.argv[1] if len(sys.argv) > 1 else SFX
    for nom, (f, nb) in FAMILLES.items():
        sons = [f(Atelier(7300 + 61 * k + sum(map(ord, nom)))) for k in range(1, nb + 1)]
        cible = ecrire_famille(nom, sons, dossier)
        print("%s : %d variantes (niveau %s)" % (nom, nb, "%.3f" % cible if cible else "libre"))


if __name__ == "__main__":
    main()
