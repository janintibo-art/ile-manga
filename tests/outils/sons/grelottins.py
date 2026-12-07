#!/usr/bin/env python3
"""V252 — Les Grelottins (la Glacière, sous Pogo-les-Glaces) : leur rire, un gloussement aigu qui grelotte
(« hi-hi-hi », de petites syllabes en « i » qui montent puis retombent, de l'air entre elles), dans une cave
(une réverbération courte et froide).

    python3 tests/outils/sons/grelottins.py [DOSSIER]   (par défaut www/assets/sons/sfx)
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from synth import SFX, SR, Atelier, ecrire_famille, voix2  # noqa: E402


def syllabe(A, f0, s=0.085, voyelle="i"):
    """Une syllabe de gloussement : un « hi » (un souffle, puis la voix pincée), formants d'une petite bouche."""
    formants = {"i": [(420.0, 120.0, 1.0), (3100.0, 300.0, 0.8), (4200.0, 400.0, 0.45)],
                "e": [(560.0, 140.0, 1.0), (2600.0, 280.0, 0.7), (3900.0, 400.0, 0.4)]}[voyelle]
    v = voix2(A, s, [(0.0, f0 * 0.92), (0.4, f0 * 1.06), (1.0, f0 * 0.97)], formants, souffle=0.22,
              env=[(0.0, 0.0), (0.12, 1.0), (0.55, 0.8), (1.0, 0.0)], gigue=0.03, chatoiement=0.12, vibrato=(2.5, 23.0))
    h = A.passe_haut(A.blanc(0.03), 2500) * np.exp(-np.linspace(0, 6, Atelier.n(0.03)))
    out = np.zeros(Atelier.n(s + 0.03))
    out[:h.size] += h * 0.35
    out[Atelier.n(0.02):Atelier.n(0.02) + v.size] += v / (np.max(np.abs(v)) + 1e-9)
    return out


def rire(A, f0=760.0, n=5, montee=1.18, ecart=0.115, voyelle="i"):
    """Un gloussement : n syllabes, la hauteur qui monte, retombe ; la dernière traîne."""
    total = Atelier.n(n * ecart + 0.5)
    x = np.zeros(total)
    for k in range(n):
        f = f0 * (montee ** min(k, 2)) * (0.93 if k == n - 1 else 1.0) * A.rng.uniform(0.97, 1.03)
        s = 0.085 if k < n - 1 else 0.17
        y = syllabe(A, f, s, voyelle)
        Atelier.place(x, y * (0.85 + 0.15 * A.rng.uniform()), max(0.0, k * ecart + A.rng.uniform(-0.01, 0.01)))
    x = A.piece(x, duree=0.45, humide=0.22, sombre=6000)
    return x


def main(dossier=SFX):
    A = Atelier(252)
    ecrire_famille("grelottin_rire", [rire(A), rire(A, 840.0, 4, 1.22), rire(A, 700.0, 6, 1.12, 0.1, "e")], dossier, ref=dossier)
    print("V252 : le rire des Grelottins écrit dans", dossier)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else SFX)
