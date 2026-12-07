#!/usr/bin/env python3
"""V251 — Les voitures flottantes de Néopolis : le souffle d'une voiture qui passe (effet Doppler), le
ronron du coussin d'air (une boucle, pour la Néo-Auto qu'on conduit), le klaxon (deux notes polies), la
portière (un souffle pneumatique et un clac doux).

    python3 tests/outils/sons/glisseurs.py [DOSSIER]   (par défaut www/assets/sons/sfx)
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from synth import SFX, SR, Atelier, ecrire_famille  # noqa: E402


def ronron(A, s, f0, doppler=None, souffle=0.35):
    """Le coussin d'air : un bourdon grave (quelques harmoniques qui battent), un sifflement électrique, de
    l'air filtré. doppler : la courbe du rapport de fréquence (None : constant)."""
    t = A.t(s)
    r = np.ones(t.size) if doppler is None else doppler
    ph = 2 * np.pi * np.cumsum(f0 * r) / SR
    y = np.zeros(t.size)
    for k, g in ((1, 1.0), (2, 0.55), (3, 0.3), (4, 0.16), (6, 0.07)):
        y += g * np.sin(k * ph + 0.3 * np.sin(2 * np.pi * 0.7 * k * t))
    whine = 0.05 * np.sin(2 * np.pi * np.cumsum(1180.0 * r) / SR) * (1 + 0.3 * np.sin(2 * np.pi * 5.2 * t))
    air = A.passe_bande(A.rose(s), 300, 2600) * souffle
    return y * 0.6 + whine + air


def passe(A, s=1.9, f0=82.0):
    t = A.t(s)
    m = s * 0.48
    # le Doppler : plus aigu en arrivant, plus grave en repartant (14 m/s)
    dop = 1.0 + 0.045 * np.tanh(-(t - m) * 3.2)
    env = np.exp(-((t - m) / (s * 0.24)) ** 2)
    y = ronron(A, s, f0 * A.rng.uniform(0.92, 1.08), dop, souffle=0.55) * env
    # le souffle de l'air déplacé, juste au passage
    y += A.passe_bande(A.blanc(s), 500, 4000) * np.exp(-((t - m) / 0.18) ** 2) * 0.35
    return y


def boucle(A, s=2.0, f0=70.0):
    """Une boucle sans couture : des fréquences entières sur la durée, l'air fondu sur lui-même."""
    y = ronron(A, s, f0, souffle=0.0)
    air = A.passe_bande(A.rose(s + 0.5), 300, 2400)
    n = A.n(0.5)
    tete = air[:n]
    corps = air[n:n + A.n(s)].copy()
    fondu = np.linspace(0, 1, n)
    corps[-n:] = corps[-n:] * (1 - fondu) + tete * fondu
    return y + corps * 0.3


def klaxon(A, notes=(880.0, 698.5)):
    s = 0.46
    y = np.zeros(A.n(s))
    for i, f in enumerate(notes):
        d = 0.17
        t = A.t(d)
        ph = 2 * np.pi * f * t
        # un son de trompe douce : impair (presque carré), adouci, une pointe de vibrato
        x = np.sin(ph) + 0.33 * np.sin(3 * ph) + 0.18 * np.sin(5 * ph) + 0.1 * np.sin(7 * ph)
        x *= 1 + 0.02 * np.sin(2 * np.pi * 9 * t)
        x = A.passe_bas(x, 2600)
        x *= A.adsr(d, 0.008, 0.04, 0.8, 0.05)
        A.place(y, x, i * 0.21)
    return A.piece(y, 0.12, 0.1, 5000)


def portiere(A, ferme=True):
    s = 0.7
    y = np.zeros(A.n(s))
    # le souffle pneumatique
    pf = A.passe_haut(A.blanc(0.32), 2200) * A.env_exp(0.32, 0.005, 0.12) * 0.5
    A.place(y, pf, 0.0 if not ferme else 0.12)
    # le clac doux (un panneau léger qui se cale)
    if ferme:
        c = A.frappe("metal", 190.0, 0.3, durete=0.25, eclat=0.3, amortir=2.5) * 0.8
        A.place(y, c, 0.36)
    return A.piece(y, 0.2, 0.1, 4500)


def main(dossier=SFX):
    A = Atelier(251)
    ecrire_famille("glisseur_passe", [passe(A), passe(A, 2.1, 76.0)], dossier, ref=dossier)
    Atelier.ecrire(os.path.join(dossier, "glisseur_moteur_1.ogg"), boucle(A))
    ecrire_famille("klaxon_neo", [klaxon(A), klaxon(A, (784.0, 659.3))], dossier, ref=dossier)
    ecrire_famille("portiere_neo", [portiere(A, True), portiere(A, False)], dossier, ref=dossier)
    print("V251 : les sons des voitures flottantes écrits dans", dossier)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else SFX)
