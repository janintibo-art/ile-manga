#!/usr/bin/env python3
"""V252 — Les Grelottins (la Glacière, sous Pogo-les-Glaces) : leur rire, un gloussement aigu qui grelotte
(« hi-hi-hi », de petites syllabes en « i » qui montent puis retombent, de l'air entre elles), dans une cave
(une réverbération courte et froide).
V253 — quand on les tape : « ouille » (un couinement qui monte) ; à bout : « pouf » (une bouffée de neige,
un petit coup sourd) ; puis il boude : « hmpf » (par le nez, de l'air qui ressort).
V254 — Gros-Grelot, leur chef (grand comme une armoire) : le même, une octave et demie plus bas, une grande
bouche (« ho-ho-ho », « OUILLE », « HMPF »).
Un son déjà écrit n'est pas réécrit (un .ogg refait change d'octets, pas de son) : effacer le fichier pour le refaire.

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
                "e": [(560.0, 140.0, 1.0), (2600.0, 280.0, 0.7), (3900.0, 400.0, 0.4)],
                "o": [(480.0, 110.0, 1.0), (820.0, 140.0, 0.75), (2600.0, 300.0, 0.25)]}[voyelle]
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


def ouille(A, f0=820.0):
    """Un couinement : « ou » qui glisse vers « i », la hauteur qui monte puis retombe un peu."""
    s = 0.32
    v = voix2(A, s, [(0.0, f0 * 0.85), (0.45, f0 * 1.25), (1.0, f0 * 1.05)],
              [([(0.0, 380.0), (0.5, 330.0), (1.0, 300.0)], 120.0, 1.0), ([(0.0, 850.0), (0.5, 2400.0), (1.0, 2800.0)], 260.0, 0.8),
               (3600.0, 400.0, 0.35)], souffle=0.18, env=[(0.0, 0.0), (0.08, 1.0), (0.7, 0.8), (1.0, 0.0)], gigue=0.03, vibrato=(3.0, 18.0))
    return A.piece(v / (np.max(np.abs(v)) + 1e-9), duree=0.3, humide=0.18, sombre=6000)


def pouf(A):
    """Une bouffée de neige : un souffle filtré qui s'ouvre et retombe, un petit coup sourd dessous."""
    s = 0.45
    n = Atelier.n(s)
    t = np.arange(n) / SR
    souffle = A.passe_bande(A.blanc(s), 250, 3200) * np.exp(-t * 9.0) * (1 - np.exp(-t * 400.0))
    grains = A.passe_haut(A.blanc(s), 3000) * np.exp(-t * 14.0) * 0.25
    coup = np.sin(2 * np.pi * 85.0 * t * (1 - 0.3 * t)) * np.exp(-t * 22.0) * 0.8
    x = souffle + grains + coup
    return A.piece(x / (np.max(np.abs(x)) + 1e-9), duree=0.35, humide=0.15, sombre=5000)


def boude(A, f0=330.0):
    """« Hmpf » : un son fermé, par le nez, qui descend ; l'air qui ressort d'un coup à la fin."""
    s = 0.5
    v = voix2(A, 0.32, [(0.0, f0 * 1.1), (1.0, f0 * 0.82)], [(280.0, 90.0, 1.0), (1100.0, 200.0, 0.25)], souffle=0.05, nez=0.8,
              env=[(0.0, 0.0), (0.15, 1.0), (0.8, 0.7), (1.0, 0.0)], gigue=0.02)
    x = np.zeros(Atelier.n(s))
    x[:v.size] += v / (np.max(np.abs(v)) + 1e-9)
    air = A.passe_bande(A.blanc(0.14), 500, 2500) * np.exp(-np.linspace(0, 5, Atelier.n(0.14)))
    Atelier.place(x, air * 0.45, 0.3)
    return A.piece(x, duree=0.3, humide=0.15, sombre=5000)


def gros(x, A):
    """Un corps plus grand : plus de grave, une pièce plus grande."""
    x = x + 0.5 * A.passe_bas(x, 400)
    return A.piece(x / (np.max(np.abs(x)) + 1e-9), duree=0.5, humide=0.25, sombre=3500)


def _famille(nom, sons, dossier):
    if os.path.exists(os.path.join(dossier, nom + "_1.ogg")):
        return
    ecrire_famille(nom, sons(), dossier, ref=dossier)


def main(dossier=SFX):
    A = Atelier(252)
    rires = [rire(A), rire(A, 840.0, 4, 1.22), rire(A, 700.0, 6, 1.12, 0.1, "e")]
    _famille("grelottin_rire", lambda: rires, dossier)
    A2 = Atelier(253)
    ouilles = [ouille(A2), ouille(A2, 900.0), ouille(A2, 760.0)]
    poufs = [pouf(A2), pouf(A2)]
    boudes = [boude(A2), boude(A2, 300.0)]
    _famille("grelottin_ouille", lambda: ouilles, dossier)
    _famille("grelottin_pouf", lambda: poufs, dossier)
    _famille("grelottin_boude", lambda: boudes, dossier)
    # V254 : Gros-Grelot
    A3 = Atelier(254)
    _famille("gros_grelot_rire", lambda: [gros(rire(A3, 230.0, 4, 1.08, 0.2, "o"), A3), gros(rire(A3, 205.0, 5, 1.1, 0.18, "o"), A3)], dossier)
    _famille("gros_grelot_ouille", lambda: [gros(ouille(A3, 300.0), A3), gros(ouille(A3, 270.0), A3)], dossier)
    _famille("gros_grelot_boude", lambda: [gros(boude(A3, 130.0), A3), gros(boude(A3, 115.0), A3)], dossier)
    print("V252-V254 : les sons des Grelottins (et de Gros-Grelot) écrits dans", dossier)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else SFX)
