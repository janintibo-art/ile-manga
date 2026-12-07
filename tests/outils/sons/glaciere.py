#!/usr/bin/env python3
"""V253 — la Glacière (sous Pogo-les-Glaces) : ce qu'on pousse.
- caisse_pousse : une caisse de sardines qu'on pousse sur les dalles givrées : le bois qui accroche et lâche
  (des petits à-coups, chacun fait sonner la caisse, creuse), le frottement des planches sur le givre, et le
  « toc » sourd quand elle s'arrête ;
- bloc_pousse : un bloc de glace taillé qu'on pousse : la glace qui crisse (des milliers de petits grains
  aigus), un grondement sourd dessous, un petit chant de verre, et le bloc qui se pose.
Dans une cave de glace : une réverbération courte et froide.
V254 — bloc_glisse : un bloc de glace qui file sur la glace polie (un chuintement lisse qui s'éteint, un léger
chant) ; grelot : le gros grelot d'or de Gros-Grelot (une coque de laiton, une bille qui roule dedans : des
petits coups rapides). Un son déjà écrit n'est pas réécrit.

    python3 tests/outils/sons/glaciere.py [DOSSIER]   (par défaut www/assets/sons/sfx)
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from synth import SFX, SR, Atelier, ecrire_famille  # noqa: E402


def caisse(A, f_bois=190.0, duree=0.42, cadence=46.0):
    n = Atelier.n(duree + 0.25)
    x = np.zeros(n)
    t = np.arange(n) / SR
    # l'enveloppe du glissement : ça démarre, ça glisse, ça ralentit
    env = np.interp(t, [0.0, 0.05, duree * 0.75, duree], [0.0, 1.0, 0.8, 0.0])
    # le frottement des planches sur le givre
    fr = A.passe_bande(A.rose(duree + 0.25), 350, 2600) * env * 0.35
    x += fr
    # les à-coups (le bois accroche, lâche) : chacun fait sonner la caisse
    tt = 0.02
    while tt < duree:
        g = A.frappe("bois_creux", f_bois * A.rng.uniform(0.93, 1.07), 0.09, durete=0.35, eclat=0.5, amortir=1.3)
        Atelier.place(x, g * float(np.interp(tt, t, env)) * A.rng.uniform(0.35, 0.8), tt)
        tt += 1.0 / (cadence * A.rng.uniform(0.6, 1.4))
    # elle s'arrête : un toc sourd
    toc = A.frappe("bois_creux", f_bois * 0.62, 0.22, durete=0.25, eclat=0.35, amortir=0.9)
    Atelier.place(x, toc * 0.9, duree * 0.97)
    x = A.passe_haut(x, 60)
    return A.piece(x, duree=0.4, humide=0.2, sombre=5500)


def bloc(A, f_verre=1650.0, duree=0.6):
    n = Atelier.n(duree + 0.3)
    x = np.zeros(n)
    t = np.arange(n) / SR
    env = np.interp(t, [0.0, 0.08, duree * 0.8, duree], [0.0, 1.0, 0.85, 0.0])
    # la glace qui crisse
    cr = A.grains(duree + 0.3, 2600, 1800, 9000, duree_grain=(0.0004, 0.0018), env=env, aigus=0.4)
    x += cr / (np.max(np.abs(cr)) + 1e-9) * 0.55
    # le grondement dessous
    gr = A.passe_bas(A.brun(duree + 0.3), 260) * env
    x += gr / (np.max(np.abs(gr)) + 1e-9) * 0.5
    # un petit chant de verre, deux ou trois fois
    for k in range(3):
        v = A.modal("verre", f_verre * A.rng.uniform(0.85, 1.2), 0.25, eclat=0.6, amortir=1.6) * 0.12
        Atelier.place(x, v, A.rng.uniform(0.05, duree * 0.8))
    # il se pose
    pose = A.frappe("pierre", 95.0, 0.3, durete=0.6, eclat=0.4, amortir=0.8)
    Atelier.place(x, pose * 0.8, duree * 0.96)
    x = A.passe_haut(x, 45)
    return A.piece(x, duree=0.5, humide=0.25, sombre=6500)


def glisse(A, duree=1.1, f=900.0):
    n = Atelier.n(duree + 0.3)
    t = np.arange(n) / SR
    env = np.interp(t, [0.0, 0.04, duree * 0.35, duree], [0.0, 1.0, 0.7, 0.0])
    x = A.passe_bande(A.rose(duree + 0.3), 500, 5000) * env * 0.5
    # un léger chant : la glace polie qui résonne sous le bloc (le ton baisse quand il ralentit)
    ph = 2 * np.pi * np.cumsum(f * (1.0 - 0.25 * t / duree)) / SR
    x += np.sin(ph) * env * 0.12 + np.sin(ph * 2.03) * env * 0.05
    x += A.grains(duree + 0.3, 300, 2500, 8000, env=env, aigus=0.3) * 0.15
    x = A.passe_haut(x, 120)
    return A.piece(x, duree=0.6, humide=0.25, sombre=7000)


def grelot(A, f0=2100.0, coups=6):
    x = np.zeros(Atelier.n(0.9))
    tt = 0.0
    for k in range(coups):
        g = A.frappe("metal", f0 * A.rng.uniform(0.97, 1.03), 0.5, durete=0.85, eclat=0.6, amortir=2.5)
        Atelier.place(x, g * (1.0 - 0.1 * k) * A.rng.uniform(0.6, 1.0), tt)
        tt += A.rng.uniform(0.035, 0.08)
    x = A.passe_haut(x, 600)
    return A.piece(x, duree=0.4, humide=0.2, sombre=8000)


def _famille(nom, sons, dossier):
    import os
    if os.path.exists(os.path.join(dossier, nom + "_1.ogg")):
        return
    ecrire_famille(nom, sons(), dossier, ref=dossier)


def main(dossier=SFX):
    A = Atelier(2531)
    caisses = [caisse(A), caisse(A, 170.0, 0.38, 52.0), caisse(A, 210.0, 0.45, 40.0)]
    blocs = [bloc(A), bloc(A, 1900.0, 0.55), bloc(A, 1450.0, 0.65)]
    _famille("caisse_pousse", lambda: caisses, dossier)
    _famille("bloc_pousse", lambda: blocs, dossier)
    A2 = Atelier(2541)
    _famille("bloc_glisse", lambda: [glisse(A2), glisse(A2, 0.9, 1050.0), glisse(A2, 1.3, 820.0)], dossier)
    _famille("grelot", lambda: [grelot(A2), grelot(A2, 1900.0, 7), grelot(A2, 2300.0, 5)], dossier)
    print("V253-V254 : les sons de la Glacière écrits dans", dossier)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else SFX)
