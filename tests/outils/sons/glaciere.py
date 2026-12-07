#!/usr/bin/env python3
"""V253 — la Glacière (sous Pogo-les-Glaces) : ce qu'on pousse.
- caisse_pousse : une caisse de sardines qu'on pousse sur les dalles givrées : le bois qui accroche et lâche
  (des petits à-coups, chacun fait sonner la caisse, creuse), le frottement des planches sur le givre, et le
  « toc » sourd quand elle s'arrête ;
- bloc_pousse : un bloc de glace taillé qu'on pousse : la glace qui crisse (des milliers de petits grains
  aigus), un grondement sourd dessous, un petit chant de verre, et le bloc qui se pose.
Dans une cave de glace : une réverbération courte et froide.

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


def main(dossier=SFX):
    A = Atelier(2531)
    ecrire_famille("caisse_pousse", [caisse(A), caisse(A, 170.0, 0.38, 52.0), caisse(A, 210.0, 0.45, 40.0)], dossier, ref=dossier)
    ecrire_famille("bloc_pousse", [bloc(A), bloc(A, 1900.0, 0.55), bloc(A, 1450.0, 0.65)], dossier, ref=dossier)
    print("V253 : les sons de la Glacière écrits dans", dossier)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else SFX)
