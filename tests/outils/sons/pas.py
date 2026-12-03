#!/usr/bin/env python3
"""V241 — Les pas, refaits (huit variantes par sol). Un pas, c'est deux contacts : le talon puis la pointe,
60 à 100 ms plus tard, plus doux. Chaque sol a sa matière :
- herbe : un coup sourd + des brins qui craquent et frottent ;
- sable : un coup très étouffé + des milliers de grains qui se tassent ;
- pierre : le claquement de la semelle, un peu de gravier qui crisse, aucune résonance grave ;
- bois : la planche qui sonne (creux) et, parfois, qui grince ;
- cendre : un craquement étouffé, comme de la neige sèche ;
- eau : on marche dans l'eau peu profonde : une gerbe et des bulles.

    python3 tests/outils/sons/pas.py [DOSSIER]   (par défaut www/assets/sons/sfx)
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from synth import Atelier, SR  # noqa: E402

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
VARIANTES = 8


def sourd(A, s=0.06, fc=180.0, force=1.0):
    """Le poids du corps qui arrive : un coup sourd, sans ton."""
    return A.passe_bas(A.blanc(s), fc, 2) * A.env_exp(s, 0.002, s / 5) * force


def contact_herbe(A, force):
    s = 0.22
    y = sourd(A, 0.07, A.rng.uniform(150, 230), 0.9 * force)
    env = A.env_exp(s, 0.008, A.rng.uniform(0.04, 0.07))
    y = np.pad(y, (0, A.n(s) - y.size))
    craque = A.grains(s, A.rng.uniform(1800, 3200), 1400, 7500, (0.0004, 0.0018), env=env, aigus=0.4)
    frotte = A.passe_bande(A.blanc(s), 2200, 6500) * A.env_exp(s, 0.02, 0.05)
    return y + craque * 0.55 * force + frotte * 0.12 * force


def contact_sable(A, force):
    s = 0.25
    y = sourd(A, 0.08, A.rng.uniform(110, 160), 0.7 * force)
    env = A.env_exp(s, 0.02, A.rng.uniform(0.06, 0.09))
    y = np.pad(y, (0, A.n(s) - y.size))
    tasse = A.passe_bas(A.grains(s, A.rng.uniform(5000, 8000), 300, 2600, (0.0005, 0.002), env=env, aigus=0.0), 2800)
    glisse = A.passe_bande(A.blanc(s), 600, 2000) * A.env_exp(s, 0.03, 0.06)
    return y + tasse * 0.6 * force + glisse * 0.1 * force


def contact_pierre(A, force):
    s = 0.1
    y = np.zeros(A.n(s))
    # le claquement de la semelle : une impulsion nette et un souffle très bref, clair
    c = 0.0025
    clac = A.passe_haut(A.blanc(c), 700) * A.env_exp(c, 0.0, 0.0006)
    clac[0] += 3.0
    clac = A.passe_bas(clac, 9000)
    A.place(y, clac, 0.0, 0.9 * force)
    # la pierre elle-même : modes aigus, éteints tout de suite
    A.place(y, A.modal("pierre", A.rng.uniform(1100, 1800), 0.04, eclat=0.7, amortir=2.2), 0.0, 0.3 * force)
    # un peu de corps (le talon), étouffé
    A.place(y, sourd(A, 0.025, 300, 0.4 * force), 0.0)
    # le gravier qui crisse, bref
    env = A.env_exp(s, 0.002, A.rng.uniform(0.008, 0.016))
    A.place(y, A.grains(s, A.rng.uniform(1500, 2500), 2500, 8500, (0.0002, 0.0007), env=env, aigus=0.3), 0.001, 0.22 * force)
    return y


def contact_bois(A, force, grince=False):
    s = 0.3
    y = np.zeros(A.n(s))
    A.place(y, sourd(A, 0.05, 220, 0.6 * force), 0.0)
    A.place(y, A.frappe("bois_creux", A.rng.uniform(170, 260), 0.18, durete=0.4, eclat=0.75, amortir=2.6), 0.0, 0.6 * force)
    A.place(y, A.passe_haut(A.blanc(0.004), 1200) * A.env_exp(0.004, 0.0002, 0.0012), 0.0, 0.4 * force)
    if grince:
        # la planche frotte sur son clou : des à-coups rapides (frottement collant) dans des résonances
        d = A.rng.uniform(0.12, 0.2)
        f = A.rng.uniform(25, 45)
        t = A.t(d)
        impulsions = (np.sin(2 * np.pi * np.cumsum(f * (1 + 0.3 * t / d)) / SR) > 0.97).astype(float)
        g = sum(A.resonateur(impulsions, fr, 25) * gg for fr, gg in [(A.rng.uniform(500, 700), 1.0), (A.rng.uniform(1300, 1700), 0.5), (2600, 0.25)])
        g *= A.adsr(d, 0.02, 0.03, 0.8, 0.05)
        A.place(y, g / (np.max(np.abs(g)) + 1e-9), 0.04, 0.25 * force)
    return y


def contact_cendre(A, force):
    s = 0.2
    y = sourd(A, 0.07, 150, 0.6 * force)
    y = np.pad(y, (0, A.n(s) - y.size))
    env = A.env_exp(s, 0.01, A.rng.uniform(0.045, 0.07))
    craque = A.grains(s, A.rng.uniform(2500, 4000), 350, 2600, (0.0006, 0.003), env=env, aigus=0.05)
    return y + A.passe_bas(craque, 3000) * 0.7 * force


def contact_eau(A, force):
    s = 0.4
    y = sourd(A, 0.06, 140, 0.4 * force)
    y = np.pad(y, (0, A.n(s) - y.size))
    gerbe = A.passe_bande(A.blanc(0.05), 800, 6000) * A.env_exp(0.05, 0.002, 0.012)
    A.place(y, gerbe, 0.0, 0.8 * force)
    return y + A.eclaboussure(s, force=force, bulles=int(A.rng.integers(6, 14)))


CONTACTS = {"herbe": contact_herbe, "sable": contact_sable, "pierre": contact_pierre, "bois": contact_bois,
            "cendre": contact_cendre, "eau": contact_eau}


def un_pas(sol, graine):
    A = Atelier(graine)
    ecart = A.rng.uniform(0.055, 0.095)
    if sol == "bois":
        grince = graine % 4 == 2
        talon = contact_bois(A, 1.0, grince)
        pointe = contact_bois(A, A.rng.uniform(0.35, 0.55))
    else:
        talon = CONTACTS[sol](A, 1.0)
        pointe = CONTACTS[sol](A, A.rng.uniform(0.35, 0.6))
    y = np.zeros(talon.size + A.n(ecart) + pointe.size)
    A.place(y, talon, 0.0)
    A.place(y, pointe, ecart)
    return y


def niveau_ancien(dossier, sol):
    """La force (RMS des parties actives) des anciens pas : on garde le même niveau dans le jeu."""
    import subprocess
    vals = []
    for k in range(1, 6):
        p = os.path.join(dossier, "pas_%s_%d.ogg" % (sol, k))
        if not os.path.exists(p):
            continue
        raw = subprocess.run(["ffmpeg", "-v", "error", "-i", p, "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True).stdout
        x = np.frombuffer(raw, dtype=np.float32).astype(np.float64)
        vals.append(rms_actif(x))
    return float(np.median(vals)) if vals else None


def rms_actif(x):
    n = 441
    tr = np.array([np.sqrt(np.mean(x[i:i + n] ** 2)) for i in range(0, max(1, x.size - n), n)])
    fortes = tr[tr > tr.max() * 0.1] if tr.size else tr
    return float(np.sqrt(np.mean(fortes ** 2))) if fortes.size else 0.0


def main():
    dossier = sys.argv[1] if len(sys.argv) > 1 else os.path.join(REPO, "www/assets/sons/sfx")
    ref = os.path.join(REPO, "www/assets/sons/sfx")
    niveaux = {sol: niveau_ancien(ref, sol) for sol in CONTACTS}
    for sol in CONTACTS:
        cible = niveaux[sol]
        for k in range(1, VARIANTES + 1):
            y = Atelier.fini(un_pas(sol, 2410 + 37 * k + sum(map(ord, sol))))
            if cible:
                y = y * cible / max(rms_actif(y), 1e-9)
                y = y / max(1.0, float(np.max(np.abs(y))) / 0.97)
            Atelier.ecrire(os.path.join(dossier, "pas_%s_%d.ogg" % (sol, k)), y, normaliser=False)
        print("pas_%s : %d variantes (niveau %s)" % (sol, VARIANTES, "%.3f" % cible if cible else "libre"))


if __name__ == "__main__":
    main()
