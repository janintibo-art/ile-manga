#!/usr/bin/env python3
"""V255 — la banquise d'Ysmara : les aiguilles de glace que le Bourlingueur brise en fonçant dessus.
- aiguille_brise : le choc et l'éclatement : un claquement sec (la glace qui cède), le coup sourd du 4x4,
  le chant grave de la grande lame qui se fend, l'éclatement (des milliers de grains de glace), puis la pluie
  d'éclats qui retombent et tintent, de plus en plus rares ; un grondement dessous. Dehors : peu d'écho.
- aiguille_chute : un gros morceau qui retombe sur la neige : un coup mat, la neige tassée qui crisse, deux
  ou trois éclats qui tintent.
Un son déjà écrit n'est pas réécrit.

    python3 tests/outils/sons/banquise.py [DOSSIER]   (par défaut www/assets/sons/sfx)
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from synth import SFX, SR, Atelier, ecrire_famille  # noqa: E402


def brise(A, f_lame=820.0, duree=1.9, eclats=34):
    n = Atelier.n(duree + 0.4)
    x = np.zeros(n)
    t = np.arange(n) / SR
    # le claquement : la glace qui cède d'un coup (un bruit blanc très bref, très aigu)
    clac_s = 0.012
    clac = A.passe_haut(A.blanc(clac_s), 2500) * A.env_exp(clac_s, 0.0002, 0.003)
    Atelier.place(x, clac * 1.1, 0.0)
    # le coup sourd du 4x4 sur le pied
    coup = A.frappe("pierre", A.rng.uniform(85.0, 120.0), 0.35, durete=0.7, eclat=0.35, amortir=0.7)
    Atelier.place(x, coup * 0.9, 0.002)
    # la grande lame qui se fend : un chant de verre grave, qui s'éteint vite
    lame = A.modal("verre", f_lame * A.rng.uniform(0.92, 1.08), 0.9, eclat=0.55, amortir=2.2)
    Atelier.place(x, lame * 0.32, 0.006)
    # l'éclatement : une averse de grains de glace, dense au début
    env = np.interp(t, [0.0, 0.01, 0.12, 0.7, duree], [0.0, 1.0, 0.55, 0.12, 0.0])
    gr = A.grains(duree + 0.4, 5200, 1500, 11000, duree_grain=(0.0003, 0.0016), env=env, aigus=0.5)
    x += gr / (np.max(np.abs(gr)) + 1e-9) * 0.75
    # le craquement plus grave des gros morceaux qui se séparent
    env2 = np.interp(t, [0.0, 0.02, 0.25, 0.5], [0.0, 1.0, 0.3, 0.0])
    gr2 = A.grains(duree + 0.4, 900, 250, 2600, duree_grain=(0.001, 0.005), env=env2, aigus=0.0)
    x += gr2 / (np.max(np.abs(gr2)) + 1e-9) * 0.45
    # la pluie d'éclats qui retombent et tintent (de plus en plus rares)
    for k in range(eclats):
        quand = 0.05 + (A.rng.uniform(0.0, 1.0) ** 1.7) * (duree - 0.25)
        f = A.rng.uniform(2300.0, 6500.0)
        ping = A.modal("verre", f, 0.22, eclat=0.5, amortir=A.rng.uniform(2.5, 5.0))
        Atelier.place(x, ping * A.rng.uniform(0.04, 0.16) * (1.0 - 0.55 * quand / duree), quand)
    # le grondement dessous
    gd = A.passe_bas(A.brun(duree + 0.4), 180) * np.interp(t, [0.0, 0.02, 0.9, duree], [0.0, 1.0, 0.25, 0.0])
    x += gd / (np.max(np.abs(gd)) + 1e-9) * 0.5
    x = A.passe_haut(x, 35)
    return A.piece(x, duree=0.5, humide=0.12, sombre=6500)


def chute(A, f_coup=80.0, duree=0.75):
    n = Atelier.n(duree + 0.3)
    x = np.zeros(n)
    t = np.arange(n) / SR
    coup = A.frappe("pierre", f_coup * A.rng.uniform(0.9, 1.1), 0.3, durete=0.35, eclat=0.3, amortir=0.9)
    Atelier.place(x, coup, 0.0)
    # la neige tassée qui crisse sous le morceau
    env = np.interp(t, [0.0, 0.01, 0.18, duree * 0.6], [0.0, 1.0, 0.35, 0.0])
    cr = A.grains(duree + 0.3, 2400, 350, 4200, duree_grain=(0.0006, 0.003), env=env, aigus=0.2)
    x += cr / (np.max(np.abs(cr)) + 1e-9) * 0.5
    # deux ou trois éclats qui tintent
    for k in range(int(A.rng.integers(2, 5))):
        ping = A.modal("verre", A.rng.uniform(1800.0, 4800.0), 0.2, eclat=0.5, amortir=3.0)
        Atelier.place(x, ping * A.rng.uniform(0.05, 0.14), A.rng.uniform(0.01, duree * 0.6))
    x = A.passe_haut(x, 40)
    return A.piece(x, duree=0.4, humide=0.1, sombre=6000)


def _famille(nom, sons, dossier):
    if os.path.exists(os.path.join(dossier, nom + "_1.ogg")):
        return
    ecrire_famille(nom, sons(), dossier, ref=dossier)


def main(dossier=SFX):
    A = Atelier(2551)
    _famille("aiguille_brise", lambda: [brise(A), brise(A, 700.0, 2.1, 40), brise(A, 960.0, 1.7, 30)], dossier)
    A2 = Atelier(2552)
    _famille("aiguille_chute", lambda: [chute(A2), chute(A2, 68.0, 0.85), chute(A2, 95.0, 0.65)], dossier)
    print("V255 : les sons de la banquise écrits dans", dossier)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else SFX)
