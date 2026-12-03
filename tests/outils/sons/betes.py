#!/usr/bin/env python3
"""V241 — Les bêtes, refaites. Avant : des notes pures, parfaitement régulières (on entendait un synthétiseur).
Maintenant, chaque cri passe par une vraie voix : des bouffées d'air (la source glottique) avec ce qui fait
le vivant (la hauteur et la force qui tremblent, la voix éraillée), puis la gorge et la bouche (des formants
qui bougent : le « mi-a-ou » du chat, c'est la bouche qui s'ouvre puis s'arrondit), un peu de souffle.

    python3 tests/outils/sons/betes.py [DOSSIER_SFX] [DOSSIER_PONCTUELS]
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from synth import SFX, SR, Atelier, courbe, ecrire_famille, voix2  # noqa: E402

PONCTUELS = os.path.join(os.path.dirname(SFX), "ponctuels")


def u(A, a, b):
    return A.rng.uniform(a, b)


def suite(A, cris, ecarts, total=None):
    """Plusieurs cris à la suite (les « ha-ha-ha » d'une mouette, le « cot-cot » d'une poule)."""
    t = 0.0
    morceaux = []
    for c, e in zip(cris, ecarts):
        morceaux.append((t, c))
        t += c.size / SR + e
    y = np.zeros(int((t + 0.05) * SR) if total is None else int(total * SR))
    for t0, c in morceaux:
        Atelier.place(y, c, t0)
    return y


def plein_air(A, y, humide=0.06):
    return A.piece(y, duree=0.4, humide=humide, sombre=5000)


# ------------------------------------------------------------------ oiseaux
def cri_mouette(A, long=False):
    s = u(A, 0.28, 0.4) if long else u(A, 0.11, 0.17)
    f = u(A, 1000, 1400)
    return voix2(A, s, [(0, f * 0.8), (0.25, f * 1.08), (1, f * 0.7)],
                 [([1700, 2300, 1900], 300, 1.0), ([3300, 3700, 3200], 500, 0.5), (5200, 900, 0.2)],
                 souffle=0.15, rugosite=0.35, gigue=0.03, chatoiement=0.1, env=[(0, 0), (0.08, 1), (0.6, 0.8), (1, 0)])


def mouette(A):
    nb = int(A.rng.integers(3, 6))
    cris = [cri_mouette(A, long=(i == 0)) for i in range(nb)]
    for i, c in enumerate(cris):
        cris[i] = c * (0.95 ** i)
    return plein_air(A, suite(A, cris, [u(A, 0.04, 0.1) for _ in cris]), 0.1)


def pigeon(A):
    """« Rrou-hou-hou » : une voix grave, ronde, le gosier qui roule (une modulation rapide)."""
    def rou(s, f):
        y = voix2(A, s, [(0, f * 0.9), (0.4, f * 1.12), (1, f * 0.85)], [(f * 1.1, 80, 1.0), (f * 2.2, 200, 0.25), (1100, 300, 0.05)],
                  souffle=0.12, rugosite=0.1, gigue=0.02, env=[(0, 0), (0.2, 1), (0.7, 0.8), (1, 0)])
        roule = 1 + 0.6 * np.sin(2 * np.pi * u(A, 22, 30) * A.t(s))
        return y * roule
    f = u(A, 240, 300)
    return plein_air(A, suite(A, [rou(u(A, 0.45, 0.6), f), rou(u(A, 0.25, 0.32), f * 0.97), rou(u(A, 0.25, 0.32), f * 0.95)], [0.12, 0.1, 0]), 0.05)


def corbeau(A):
    def kra():
        s = u(A, 0.25, 0.38)
        f = u(A, 380, 520)
        return voix2(A, s, [(0, f), (0.3, f * 1.1), (1, f * 0.85)], [(u(A, 900, 1200), 200, 1.0), (2200, 400, 0.6), (3600, 700, 0.25)],
                     souffle=0.25, rugosite=0.9, gigue=0.05, chatoiement=0.2, env=[(0, 0), (0.06, 1), (0.7, 0.7), (1, 0)])
    nb = int(A.rng.integers(1, 4))
    return plein_air(A, suite(A, [kra() for _ in range(nb)], [u(A, 0.15, 0.3) for _ in range(nb)]), 0.12)


def hibou(A):
    def hou(s, f):
        return voix2(A, s, [(0, f * 0.97), (0.3, f), (1, f * 0.93)], [(f, 50, 1.0), (f * 2, 150, 0.08)],
                     souffle=0.2, gigue=0.01, ouverture=0.8, env=[(0, 0), (0.25, 1), (0.6, 0.9), (1, 0)])
    f = u(A, 330, 420)
    return plein_air(A, suite(A, [hou(0.35, f), hou(0.18, f * 1.03), hou(0.55, f)], [0.18, 0.25, 0]), 0.2)


def effraie(A):
    """La chouette effraie ne hulule pas : elle chuinte, un cri soufflé et râpeux."""
    s = u(A, 0.8, 1.1)
    bruit = A.passe_bande(A.blanc(s), 2500, 8000)
    bruit = A.bande_mobile(bruit, courbe([(0, 3500), (0.5, 4200), (1, 3000)], A.n(s)), 2.5)
    env = courbe([(0, 0), (0.1, 1), (0.8, 0.8), (1, 0)], A.n(s))
    return plein_air(A, bruit * env * (1 + 0.3 * np.sin(2 * np.pi * 37 * A.t(s))), 0.15)


def poule(A):
    def kot(s, f):
        return voix2(A, s, [(0, f * 1.1), (1, f * 0.9)], [(1000, 250, 1.0), (2400, 400, 0.6), (3600, 600, 0.2)],
                     souffle=0.15, rugosite=0.4, gigue=0.03, env=[(0, 0), (0.15, 1), (1, 0)])
    f = u(A, 380, 460)
    nb = int(A.rng.integers(3, 6))
    cris = [kot(u(A, 0.07, 0.1), f * u(A, 0.95, 1.05)) for _ in range(nb)]
    cris.append(kot(u(A, 0.3, 0.4), f * 1.5))
    return plein_air(A, suite(A, cris, [u(A, 0.08, 0.16) for _ in cris]))


def coq(A):
    f = u(A, 650, 800)
    syl = [voix2(A, s, [(0, f * a), (1, f * b)], [(1300, 300, 1.0), (2700, 500, 0.6), (4000, 800, 0.2)],
                 souffle=0.15, rugosite=0.55, gigue=0.03, vibrato=(1.5, 9), env=[(0, 0), (0.1, 1), (0.85, 0.9), (1, 0)])
           for s, a, b in [(0.15, 0.9, 1.0), (0.12, 1.1, 1.15), (0.14, 1.15, 1.2), (0.7, 1.2, 0.85)]]
    return plein_air(A, suite(A, syl, [0.03, 0.03, 0.04, 0]), 0.1)


def canard(A):
    def coin(s):
        f = u(A, 260, 330)
        return voix2(A, s, [(0, f * 1.1), (1, f * 0.85)], [(u(A, 1100, 1300), 250, 1.0), (2500, 400, 0.7), (3500, 600, 0.3)],
                     souffle=0.2, rugosite=0.8, nez=0.5, gigue=0.03, env=[(0, 0), (0.08, 1), (0.6, 0.85), (1, 0)])
    nb = int(A.rng.integers(2, 5))
    cris = [coin(u(A, 0.14, 0.22)) * (0.9 ** i) for i in range(nb)]
    return plein_air(A, suite(A, cris, [u(A, 0.06, 0.12) for _ in cris]))


def caneton(A):
    def pi():
        s = u(A, 0.08, 0.12)
        f = u(A, 2800, 3600)
        return voix2(A, s, [(0, f), (0.4, f * 1.15), (1, f * 0.9)], [(f, 400, 1.0), (f * 2, 800, 0.2)], souffle=0.05, gigue=0.02,
                     env=[(0, 0), (0.2, 1), (1, 0)])
    nb = int(A.rng.integers(3, 6))
    return plein_air(A, suite(A, [pi() for _ in range(nb)], [u(A, 0.04, 0.1) for _ in range(nb)]))


def perroquet(A):
    s = u(A, 0.35, 0.6)
    f = u(A, 900, 1300)
    y = voix2(A, s, [(0, f), (0.3, f * 1.4), (0.6, f * 0.9), (1, f * 1.2)], [([1500, 2500, 1800, 2200], 400, 1.0), (3400, 600, 0.6), (5000, 900, 0.2)],
              souffle=0.2, rugosite=0.7, gigue=0.05, chatoiement=0.15, env=[(0, 0), (0.05, 1), (0.85, 0.8), (1, 0)])
    return plein_air(A, y, 0.08)


def macareux(A):
    s = u(A, 0.6, 0.9)
    f = u(A, 120, 160)
    return plein_air(A, voix2(A, s, [(0, f), (1, f * 0.8)], [(500, 120, 1.0), (1200, 250, 0.4)], souffle=0.2, rugosite=0.9,
                              gigue=0.05, env=[(0, 0), (0.2, 1), (0.8, 0.8), (1, 0)]))


def heron(A):
    s = u(A, 0.4, 0.6)
    f = u(A, 300, 380)
    return plein_air(A, voix2(A, s, [(0, f), (1, f * 0.8)], [(900, 250, 1.0), (2000, 400, 0.6), (3200, 700, 0.3)], souffle=0.35,
                              rugosite=1.0, gigue=0.06, chatoiement=0.25, env=[(0, 0), (0.04, 1), (0.7, 0.6), (1, 0)]), 0.12)


# ------------------------------------------------------------------ mammifères
def miaou(A, court=False):
    """« Mi-a-ou » : la hauteur monte puis descend, la bouche s'ouvre (i → a) puis s'arrondit (ou)."""
    s = u(A, 0.45, 0.6) if court else u(A, 0.6, 0.9)
    f = u(A, 520, 700)
    return plein_air(A, voix2(A, s, [(0, f * 0.72), (0.3, f * 1.3), (0.6, f * 1.15), (1, f * 0.62)],
                              [([350, 800, 750, 420], 120, 1.0), ([2400, 1600, 1300, 850], 220, 0.55), ([3300, 2800, 2600, 2300], 400, 0.25)],
                              souffle=0.1, rugosite=0.15, gigue=0.025, vibrato=(1.2, 7), env=[(0, 0), (0.1, 0.9), (0.4, 1), (0.85, 0.7), (1, 0)]), 0.05)


def ronron(A):
    s = 3.6
    t = A.t(s)
    f = u(A, 24, 28)
    souffle = A.passe_bas(A.blanc(s), 600)
    imp = (np.sin(2 * np.pi * f * t) > 0.6).astype(float) * (1 + 0.2 * A.passe_bas(A.blanc(s), 5) / 0.05)
    corps = A.passe_bas(imp, 300) + 0.3 * souffle * imp
    # inspiration (plus douce) et expiration, chacune ~1,2 s
    respir = 0.65 + 0.35 * np.sin(2 * np.pi * t / u(A, 1.6, 2.0)) ** 2
    return corps * respir


def chat_crache(A):
    s = u(A, 0.6, 0.8)
    b = A.passe_bande(A.blanc(s), 1500, 9000)
    return b * courbe([(0, 0), (0.05, 1), (0.4, 0.7), (1, 0)], A.n(s)) + 0.3 * voix2(A, s, 300, [(900, 300, 1), (2500, 500, 0.5)], rugosite=1.0, souffle=0.4)


def aboiement(A, petit=False):
    def ouaf():
        s = u(A, 0.1, 0.16) if petit else u(A, 0.14, 0.22)
        f = u(A, 750, 1000) if petit else u(A, 380, 520)
        y = voix2(A, s, [(0, f * 0.9), (0.2, f * 1.15), (1, f * 0.7)],
                  [([500, 900, 600], 200, 1.0), ([1200, 1700, 1300], 300, 0.6), (2800, 600, 0.3)] if not petit else
                  [([800, 1300, 900], 250, 1.0), ([2000, 2600, 2100], 400, 0.6), (4000, 800, 0.25)],
                  souffle=0.3, rugosite=0.8, gigue=0.05, chatoiement=0.2, env=[(0, 0), (0.04, 1), (0.5, 0.6), (1, 0)])
        return y
    nb = int(A.rng.integers(1, 4))
    return plein_air(A, suite(A, [ouaf() for _ in range(nb)], [u(A, 0.1, 0.22) for _ in range(nb)]), 0.1)


def molosse(A):
    def wouf():
        s = u(A, 0.2, 0.28)
        f = u(A, 220, 300)
        return voix2(A, s, [(0, f * 0.9), (0.2, f * 1.1), (1, f * 0.7)], [([400, 700, 450], 150, 1.0), (1100, 250, 0.5), (2300, 500, 0.2)],
                     souffle=0.3, rugosite=1.0, gigue=0.05, env=[(0, 0), (0.05, 1), (0.6, 0.5), (1, 0)])
    nb = int(A.rng.integers(1, 3))
    return plein_air(A, suite(A, [wouf() for _ in range(nb)], [u(A, 0.15, 0.25) for _ in range(nb)]), 0.15)


def mouton(A, bouc=False):
    s = u(A, 0.6, 0.9)
    f = u(A, 300, 380) if not bouc else u(A, 380, 470)
    return plein_air(A, voix2(A, s, [(0, f), (0.2, f * 1.08), (1, f * 0.9)], [([500, 750, 700], 150, 1.0), ([1800, 1500, 1400], 250, 0.6), (2800, 500, 0.3)],
                              souffle=0.15, rugosite=0.3, nez=0.3 if bouc else 0.0, gigue=0.02, vibrato=(9.0, u(A, 7, 9)),
                              env=[(0, 0), (0.06, 1), (0.8, 0.85), (1, 0)]))


def vache(A):
    """« Mmm-ooo » : la bouche fermée (mmm) qui s'ouvre (ooo), très grave."""
    s = u(A, 1.2, 1.6)
    f = u(A, 120, 150)
    return plein_air(A, voix2(A, s, [(0, f * 0.9), (0.3, f * 1.1), (0.8, f), (1, f * 0.8)], [([250, 600, 650, 500], 100, 1.0), ([900, 1100, 1050, 900], 200, 0.5), (2400, 500, 0.15)],
                              souffle=0.12, rugosite=0.35, gigue=0.02, env=[(0, 0), (0.1, 0.8), (0.4, 1), (0.85, 0.8), (1, 0)]), 0.12)


def cheval(A):
    """Le hennissement : un cri aigu qui trille en descendant, puis l'ébrouement (les naseaux)."""
    s = u(A, 1.0, 1.3)
    f = u(A, 900, 1100)
    y = voix2(A, s, [(0, f * 0.7), (0.1, f * 1.2), (0.5, f), (1, f * 0.45)], [([1400, 1600, 1200], 300, 1.0), ([2600, 2900, 2400], 500, 0.5), (4000, 900, 0.2)],
              souffle=0.2, rugosite=0.4, gigue=0.03, vibrato=(7.0, u(A, 10, 13)), env=[(0, 0), (0.08, 1), (0.7, 0.7), (1, 0)])
    ebroue = A.passe_bande(A.blanc(0.35), 200, 3000) * (1 + np.sin(2 * np.pi * 30 * A.t(0.35))) * A.env_exp(0.35, 0.02, 0.1)
    return plein_air(A, suite(A, [y, ebroue * 0.5], [0.08, 0]), 0.1)


def cochon(A, cri=False):
    if cri:
        s = u(A, 0.5, 0.8)
        f = u(A, 900, 1200)
        return plein_air(A, voix2(A, s, [(0, f), (0.3, f * 1.3), (1, f * 0.9)], [(1500, 300, 1.0), (3000, 600, 0.5), (4500, 900, 0.2)],
                                  souffle=0.3, rugosite=1.0, nez=0.4, gigue=0.06, env=[(0, 0), (0.05, 1), (0.8, 0.8), (1, 0)]))
    def groin():
        s = u(A, 0.12, 0.2)
        f = u(A, 90, 130)
        return voix2(A, s, [(0, f), (1, f * 0.85)], [(450, 150, 1.0), (1100, 250, 0.5), (2300, 500, 0.2)], souffle=0.35, rugosite=1.0, nez=0.6,
                     gigue=0.06, env=[(0, 0), (0.1, 1), (1, 0)])
    nb = int(A.rng.integers(1, 4))
    return plein_air(A, suite(A, [groin() for _ in range(nb)], [u(A, 0.06, 0.15) for _ in range(nb)]))


def sanglier(A):
    def g():
        s = u(A, 0.2, 0.35)
        f = u(A, 70, 100)
        return voix2(A, s, [(0, f), (1, f * 0.8)], [(380, 120, 1.0), (900, 250, 0.5), (2000, 500, 0.2)], souffle=0.4, rugosite=1.0, nez=0.5,
                     gigue=0.08, env=[(0, 0), (0.1, 1), (1, 0)])
    nb = int(A.rng.integers(2, 4))
    return plein_air(A, suite(A, [g() for _ in range(nb)], [u(A, 0.05, 0.12) for _ in range(nb)]), 0.1)


def ours(A):
    s = u(A, 1.0, 1.4)
    f = u(A, 90, 120)
    y = voix2(A, s, [(0, f * 0.8), (0.2, f * 1.2), (1, f * 0.7)], [([400, 650, 450], 150, 1.0), (1000, 250, 0.6), (2200, 600, 0.3)],
              souffle=0.5, rugosite=1.0, gigue=0.08, chatoiement=0.25, env=[(0, 0), (0.1, 1), (0.7, 0.8), (1, 0)])
    return plein_air(A, y + 0.25 * A.passe_bas(A.blanc(s), 1500) * courbe([(0, 0), (0.1, 1), (1, 0)], A.n(s)), 0.2)


def loup(A):
    """Le hurlement : une longue note qui monte doucement, tient, et retombe ; la bouche en « ou »."""
    s = u(A, 2.6, 3.4)
    f = u(A, 330, 420)
    return A.piece(voix2(A, s, [(0, f * 0.75), (0.25, f * 1.25), (0.7, f * 1.2), (1, f * 0.8)], [([400, 700, 650, 450], 120, 1.0), ([900, 1300, 1200, 900], 200, 0.35), (2500, 500, 0.08)],
                         souffle=0.12, gigue=0.012, vibrato=(1.2, 5), env=[(0, 0), (0.15, 0.9), (0.5, 1), (0.85, 0.8), (1, 0)]), 1.2, 0.35, 3000)


def renard(A):
    def wah():
        s = u(A, 0.2, 0.3)
        f = u(A, 700, 950)
        return voix2(A, s, [(0, f * 0.8), (0.3, f * 1.3), (1, f * 0.7)], [([900, 1500, 1000], 300, 1.0), (2800, 600, 0.5)], souffle=0.3,
                     rugosite=0.7, gigue=0.05, env=[(0, 0), (0.05, 1), (0.7, 0.6), (1, 0)])
    nb = int(A.rng.integers(1, 4))
    return plein_air(A, suite(A, [wah() for _ in range(nb)], [u(A, 0.12, 0.3) for _ in range(nb)]), 0.15)


def cerf(A):
    s = u(A, 1.0, 1.4)
    f = u(A, 75, 95)
    return plein_air(A, voix2(A, s, [(0, f), (0.3, f * 1.2), (1, f * 0.85)], [([350, 600, 400], 120, 1.0), (1000, 250, 0.5), (2200, 500, 0.2)],
                              souffle=0.5, rugosite=1.0, gigue=0.06, env=[(0, 0), (0.15, 1), (0.8, 0.8), (1, 0)]), 0.25)


def rat(A):
    def ii():
        s = u(A, 0.05, 0.1)
        f = u(A, 3000, 4200)
        return voix2(A, s, [(0, f), (0.5, f * 1.15), (1, f * 0.9)], [(f, 500, 1.0), (f * 1.9, 900, 0.2)], souffle=0.1, gigue=0.03,
                     env=[(0, 0), (0.2, 1), (1, 0)])
    nb = int(A.rng.integers(2, 5))
    return suite(A, [ii() for _ in range(nb)], [u(A, 0.03, 0.08) for _ in range(nb)])


# ------------------------------------------------------------------ batraciens
def grenouille(A):
    """Le coassement : un train d'impulsions (la gorge qui claque 25 à 40 fois par seconde) dans le sac vocal."""
    def croa():
        s = u(A, 0.25, 0.45)
        t = A.t(s)
        rate = u(A, 25, 40)
        imp = np.zeros(t.size)
        k = np.nonzero(np.diff(np.floor(np.cumsum(np.full(t.size, rate) * (1 + 0.05 * A.rng.standard_normal(t.size))) / SR)) > 0)[0]
        imp[k] = 1.0
        y = sum(A.resonateur(imp, fr, q) * g for fr, q, g in [(u(A, 500, 700), 8, 1.0), (u(A, 1300, 1700), 10, 0.6), (2600, 12, 0.2)])
        return y * courbe([(0, 0), (0.1, 1), (0.8, 0.9), (1, 0)], t.size)
    nb = int(A.rng.integers(2, 4))
    return plein_air(A, suite(A, [croa() for _ in range(nb)], [u(A, 0.1, 0.25) for _ in range(nb)]), 0.1)


FAMILLES = {
    "mouette_cri": (mouette, 5), "pigeon": (pigeon, 5), "corbeau_croasse": (corbeau, 4), "hibou_hulule": (hibou, 4),
    "effraie_cri": (effraie, 3), "poule_caquette": (poule, 4), "coq_chante": (coq, 3), "canard_cancan": (canard, 4),
    "caneton_piaille": (caneton, 4), "perroquet": (perroquet, 5), "macareux_grogne": (macareux, 3), "heron_croasse": (heron, 3),
    "miaou": (miaou, 6), "chat_miaou": (lambda A: miaou(A, True), 4), "chat": (miaou, 4), "ronron": (ronron, 2),
    "chat_crache": (chat_crache, 3), "aboiement": (aboiement, 5), "aboiement_petit": (lambda A: aboiement(A, True), 4),
    "molosse_jappe": (molosse, 3), "mouton_bele": (mouton, 4), "bouc_belement": (lambda A: mouton(A, True), 3),
    "aurochs_meugle": (vache, 3), "cheval_hennit": (cheval, 3), "groin": (cochon, 4), "grouik": (lambda A: cochon(A, True), 3),
    "sanglier_grogne": (sanglier, 4), "ours_rugit": (ours, 3), "loup_hurle": (loup, 3), "renard_glapit": (renard, 3),
    "cerf_brame": (cerf, 3), "rat_couine": (rat, 3), "couinement_rat": (rat, 4), "grenouille_coasse": (grenouille, 4),
}
PONCT = {"mouette": (mouette, 3)}


def main():
    dossier = sys.argv[1] if len(sys.argv) > 1 else SFX
    ponct = sys.argv[2] if len(sys.argv) > 2 else PONCTUELS
    for nom, (f, nb) in FAMILLES.items():
        sons = [f(Atelier(9100 + 71 * k + sum(map(ord, nom)))) for k in range(1, nb + 1)]
        cible = ecrire_famille(nom, sons, dossier)
        print("%s : %d variantes (niveau %s)" % (nom, nb, "%.3f" % cible if cible else "libre"))
    for nom, (f, nb) in PONCT.items():
        sons = [f(Atelier(9900 + 71 * k)) for k in range(1, nb + 1)]
        ecrire_famille(nom, sons, ponct, ref=PONCTUELS)
        print("ponctuels/%s : %d" % (nom, nb))


if __name__ == "__main__":
    main()
