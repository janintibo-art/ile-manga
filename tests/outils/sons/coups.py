#!/usr/bin/env python3
"""V241 — Les coups, refaits. Un coup qui porte, c'est plusieurs couches qui arrivent ensemble :
- le claquement (le premier contact, très bref) ;
- le corps (un coup sourd dont la hauteur chute, c'est lui qui donne le poids) ;
- la matière (la chair qui claque, la pierre qui éclate et ses éclats qui retombent, le bois creux, la
  carapace qui craque, l'acier qui sonne) ;
- un peu d'air autour.
Les lames qui fendent l'air : un souffle dont la hauteur monte quand la lame passe au plus près, et le fin
sifflement du fil de la lame.

    python3 tests/outils/sons/coups.py [DOSSIER]   (par défaut www/assets/sons/sfx)
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from synth import SFX, SR, Atelier, ecrire_famille  # noqa: E402


def souffle_lame(A, s, f_bas, f_haut, sifflement=0.15, pic=0.45):
    """Une lame qui passe : le bruit d'air suit la vitesse (hauteur et force montent, puis retombent)."""
    n = A.n(s)
    u = np.linspace(0, 1, n)
    forme = np.exp(-((u - pic) / (0.17 if u.size else 1)) ** 2)
    forme = np.where(u < pic, forme, np.exp(-((u - pic) / 0.26) ** 2))
    y = A.bande_mobile(A.blanc(s), f_bas + (f_haut - f_bas) * forme, 2.2)
    y = A.passe_bas(y, f_haut * 2.2) * forme
    if sifflement > 0:
        t = A.t(s)
        fs = (f_haut * 1.8) * (0.85 + 0.3 * forme)
        sif = np.sin(2 * np.pi * np.cumsum(fs) / SR) * forme ** 2
        y = y / (np.max(np.abs(y)) + 1e-9) + sifflement * sif
    return y


def corps(A, s, f_debut, f_fin, chute=0.08, force=1.0):
    """Le poids : une onde grave dont la hauteur chute (le coup de poing de cinéma)."""
    t = A.t(s)
    f = f_fin + (f_debut - f_fin) * np.exp(-t / (chute * 0.5))
    y = np.sin(2 * np.pi * np.cumsum(f) / SR) * A.env_exp(s, 0.001, chute)
    return y * force


def claque(A, s=0.012, fb=900, fh=6000, force=1.0):
    return A.passe_bande(A.blanc(s), fb, fh) * A.env_exp(s, 0.0002, s / 4) * force


def eclats(A, s, nb, f1=1500, f2=7000):
    """Des petits morceaux qui retombent après le coup (pierre, carapace)."""
    y = np.zeros(A.n(s))
    for _ in range(nb):
        d = A.rng.uniform(0.004, 0.015)
        g = A.modal("pierre", A.rng.uniform(f1, f2), d * 3, eclat=0.5, amortir=3) * A.rng.uniform(0.1, 0.5)
        A.place(y, g, A.rng.uniform(0.02, s * 0.85) ** 1.0)
    return y


def air(A, y, humide=0.12):
    return A.piece(y, duree=0.25, humide=humide, sombre=3500)


# ------------------------------------------------------------------ les familles
def fendre_air(A):
    s = A.rng.uniform(0.26, 0.36)
    return souffle_lame(A, s, A.rng.uniform(500, 800), A.rng.uniform(2200, 3400), A.rng.uniform(0.05, 0.14), A.rng.uniform(0.4, 0.55))


def fendre_lourd(A):
    s = A.rng.uniform(0.38, 0.5)
    y = souffle_lame(A, s, A.rng.uniform(180, 260), A.rng.uniform(800, 1200), 0.0, 0.5)
    y += 0.4 * A.passe_bas(A.blanc(s), 160) * np.exp(-((np.linspace(0, 1, A.n(s)) - 0.5) / 0.25) ** 2)
    return y


def touche_chair(A):
    s = 0.3
    y = np.zeros(A.n(s))
    A.place(y, claque(A, 0.02, 400, 3500, 0.9), 0.0)
    A.place(y, corps(A, 0.18, A.rng.uniform(130, 170), A.rng.uniform(48, 60), 0.06, 1.0), 0.0)
    gl = A.grains(0.06, 7000, 300, 2500, (0.0005, 0.002), env=A.env_exp(0.06, 0.002, 0.015), aigus=0.0)
    A.place(y, gl, 0.004, 0.5)
    return air(A, y, 0.08)


def touche_lourd(A):
    s = 0.55
    y = np.zeros(A.n(s))
    A.place(y, claque(A, 0.025, 300, 4000, 1.0), 0.0)
    A.place(y, corps(A, 0.4, A.rng.uniform(110, 140), A.rng.uniform(34, 42), 0.14, 1.3), 0.0)
    A.place(y, A.grains(0.12, 5000, 150, 1800, (0.001, 0.004), env=A.env_exp(0.12, 0.003, 0.03), aigus=0.0), 0.003, 0.6)
    return air(A, y, 0.15)


def touche_pierre(A):
    s = 0.6
    y = np.zeros(A.n(s))
    c = claque(A, 0.008, 1500, 9000, 1.0)
    c[0] += 2.0
    A.place(y, A.passe_bas(c, 10000), 0.0)
    A.place(y, A.modal("pierre", A.rng.uniform(380, 650), 0.15, eclat=0.75, amortir=1.4), 0.0, 0.6)
    A.place(y, corps(A, 0.15, 160, 60, 0.05, 0.5), 0.0)
    A.place(y, eclats(A, 0.5, int(A.rng.integers(6, 12))), 0.01, 0.55)
    return air(A, y, 0.12)


def touche_carapace(A):
    s = 0.4
    y = np.zeros(A.n(s))
    A.place(y, claque(A, 0.006, 2000, 9000, 1.0), 0.0)
    A.place(y, A.frappe("bois_creux", A.rng.uniform(550, 850), 0.15, durete=0.85, eclat=0.8, amortir=4.0), 0.0, 0.7)
    A.place(y, A.grains(0.05, 9000, 2500, 9000, (0.0002, 0.0008), env=A.env_exp(0.05, 0.001, 0.012), aigus=0.4), 0.002, 0.5)
    A.place(y, corps(A, 0.12, 150, 70, 0.04, 0.4), 0.0)
    return air(A, y, 0.08)


def touche_bois(A):
    s = 0.4
    y = np.zeros(A.n(s))
    A.place(y, A.frappe("bois", A.rng.uniform(260, 420), 0.3, durete=0.6, eclat=0.7, amortir=1.2), 0.0, 1.0)
    A.place(y, corps(A, 0.12, 180, 80, 0.04, 0.5), 0.0)
    A.place(y, A.grains(0.08, 3000, 1500, 6000, (0.0003, 0.001), env=A.env_exp(0.08, 0.002, 0.02), aigus=0.2), 0.003, 0.25)
    return air(A, y, 0.1)


def parade(A):
    """Lame contre lame : le choc, l'acier qui chante un instant, le frottement et des étincelles."""
    s = 0.6
    y = np.zeros(A.n(s))
    c = claque(A, 0.004, 2500, 12000, 1.0)
    c[0] += 2.5
    A.place(y, c, 0.0)
    A.place(y, A.modal("metal", A.rng.uniform(700, 1150), s, eclat=0.85, amortir=A.rng.uniform(4.0, 6.0)), 0.0, 0.4)
    fr = A.passe_bande(A.blanc(0.07), 3000, 9000) * A.env_exp(0.07, 0.005, 0.02)
    A.place(y, fr, 0.003, 0.35)
    for _ in range(int(A.rng.integers(2, 5))):
        A.place(y, claque(A, 0.002, 5000, 12000, A.rng.uniform(0.15, 0.4)), A.rng.uniform(0.01, 0.08))
    return air(A, y, 0.1)


def impact_acier(A):
    s = 0.9
    y = np.zeros(A.n(s))
    c = claque(A, 0.006, 1500, 10000, 1.0)
    c[0] += 2.0
    A.place(y, c, 0.0)
    A.place(y, A.modal("metal_plaque", A.rng.uniform(280, 480), s, eclat=0.8, amortir=A.rng.uniform(1.4, 2.2)), 0.0, 0.6)
    A.place(y, corps(A, 0.2, 140, 55, 0.07, 0.7), 0.0)
    return air(A, y, 0.15)


def coup_poing(A):
    s = 0.45
    y = np.zeros(A.n(s))
    av = A.rng.uniform(0.05, 0.08)
    A.place(y, souffle_lame(A, av + 0.04, 250, 900, 0.0, 0.8) * 0.35, 0.0)
    A.place(y, claque(A, 0.018, 600, 4500, 1.0), av)
    A.place(y, corps(A, 0.3, A.rng.uniform(120, 150), A.rng.uniform(40, 50), 0.1, 1.2), av)
    return air(A, y, 0.1)


def chute_corps(A):
    s = 0.9
    y = np.zeros(A.n(s))
    A.place(y, corps(A, 0.35, 90, 38, 0.12, 1.2), 0.0)
    A.place(y, A.passe_bande(A.blanc(0.2), 300, 3000) * A.env_exp(0.2, 0.005, 0.05), 0.0, 0.4)
    reb = A.rng.uniform(0.16, 0.24)
    A.place(y, corps(A, 0.2, 80, 40, 0.07, 0.45), reb)
    A.place(y, A.passe_bande(A.blanc(0.3), 400, 2500) * A.env_exp(0.3, 0.03, 0.08), reb, 0.15)
    return air(A, y, 0.12)


def esquive(A):
    s = A.rng.uniform(0.24, 0.32)
    return souffle_lame(A, s, 220, A.rng.uniform(700, 1000), 0.0, 0.45) + 0.15 * A.passe_bande(A.blanc(s), 1500, 5000) * A.env_exp(s, 0.05, 0.06)


FAMILLES = {"fendre_air": (fendre_air, 8), "fendre_lourd": (fendre_lourd, 6), "touche_chair": (touche_chair, 8),
            "touche_lourd": (touche_lourd, 8), "touche_pierre": (touche_pierre, 8), "touche_carapace": (touche_carapace, 8),
            "touche_bois": (touche_bois, 8), "parade": (parade, 8), "impact_acier": (impact_acier, 6),
            "coup_poing": (coup_poing, 6), "chute_corps": (chute_corps, 4), "esquive": (esquive, 4)}


def main():
    dossier = sys.argv[1] if len(sys.argv) > 1 else SFX
    for nom, (f, nb) in FAMILLES.items():
        sons = [f(Atelier(4100 + 53 * k + sum(map(ord, nom)))) for k in range(1, nb + 1)]
        cible = ecrire_famille(nom, sons, dossier)
        print("%s : %d variantes (niveau %s)" % (nom, nb, "%.3f" % cible if cible else "libre"))


if __name__ == "__main__":
    main()
