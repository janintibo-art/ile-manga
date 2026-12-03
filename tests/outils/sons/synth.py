#!/usr/bin/env python3
"""L'atelier des sons (V241) : de quoi fabriquer des bruitages par calcul, sans rien télécharger.

Les briques :
- bruits (blanc, rose, brun), filtres (passe-bas, passe-haut, passe-bande, résonateurs) ;
- enveloppes (attaque/chute exponentielle, ADSR) ;
- synthèse modale : un objet frappé sonne sur ses modes propres (bois, pierre, métal, verre), chacun avec son
  amortissement ; l'excitation (un clic, un frottement) passe dans ces modes ;
- grains : des milliers de micro-impacts au hasard (herbe qui craque, sable, gravier, cendre) ;
- voix : une source glottique (impulsions avec gigue et chatoiement) dans des formants (les bêtes, les cris) ;
- bulles (fréquence de Minnaert), souffle, frottement ;
- pièce : une réverbération courte (bruit filtré qui décroît) ;
- écriture en .ogg (Vorbis, 44,1 kHz mono) par ffmpeg, avec volume normalisé.

Tout est déterministe pour une graine donnée : on peut refaire exactement les mêmes sons.
"""
import os
import subprocess
import tempfile

import numpy as np
from scipy import signal

SR = 44100


class Atelier:
    def __init__(self, graine=0):
        self.rng = np.random.default_rng(graine)

    # ------------------------------------------------------------------ temps, bruits
    @staticmethod
    def n(secondes):
        return max(1, int(round(secondes * SR)))

    @staticmethod
    def t(secondes):
        return np.arange(Atelier.n(secondes)) / SR

    def blanc(self, s):
        return self.rng.standard_normal(self.n(s))

    def rose(self, s):
        x = self.blanc(s)
        X = np.fft.rfft(x)
        f = np.fft.rfftfreq(x.size, 1 / SR)
        f[0] = f[1] if f.size > 1 else 1.0
        y = np.fft.irfft(X / np.sqrt(f), x.size)
        return y / (np.std(y) + 1e-12)

    def brun(self, s):
        y = np.cumsum(self.blanc(s))
        y = signal.lfilter([1, -1], [1, -0.995], y)
        return y / (np.std(y) + 1e-12)

    # ------------------------------------------------------------------ filtres
    @staticmethod
    def passe_bas(x, fc, ordre=2):
        fc = min(fc, SR * 0.45)
        b, a = signal.butter(ordre, fc / (SR / 2), "low")
        return signal.lfilter(b, a, x)

    @staticmethod
    def passe_haut(x, fc, ordre=2):
        b, a = signal.butter(ordre, max(fc, 10) / (SR / 2), "high")
        return signal.lfilter(b, a, x)

    @staticmethod
    def passe_bande(x, f1, f2, ordre=2):
        f2 = min(f2, SR * 0.45)
        b, a = signal.butter(ordre, [max(f1, 10) / (SR / 2), f2 / (SR / 2)], "band")
        return signal.lfilter(b, a, x)

    @staticmethod
    def resonateur(x, f, q):
        """Un résonateur à deux pôles (un formant, un mode)."""
        w = 2 * np.pi * f / SR
        r = np.exp(-np.pi * f / (q * SR))
        a = [1, -2 * r * np.cos(w), r * r]
        b = [(1 - r * r) * 0.5]
        return signal.lfilter(b, a, x)

    @staticmethod
    def balayage(x, f_debut, f_fin, q=4.0, pas=256):
        """Un passe-bande qui glisse (le vent, un frottement qui change)."""
        y = np.zeros_like(x)
        zi = None
        nb = int(np.ceil(x.size / pas))
        fs = np.geomspace(max(f_debut, 20), max(f_fin, 20), nb)
        for i in range(nb):
            f = min(fs[i], SR * 0.45)
            bw = f / q
            b, a = signal.butter(2, [max(f - bw / 2, 10) / (SR / 2), min(f + bw / 2, SR * 0.45) / (SR / 2)], "band")
            seg = x[i * pas:(i + 1) * pas]
            if zi is None:
                zi = signal.lfilter_zi(b, a) * 0
            y[i * pas:(i + 1) * pas], zi = signal.lfilter(b, a, seg, zi=zi)
        return y

    @staticmethod
    def bande_mobile(x, fc, q=2.0):
        """Un passe-bande à fréquence variable (tableau fc, un par échantillon), sans à-coups (filtre à
        variables d'état, échantillon par échantillon)."""
        y = np.zeros_like(x)
        lp = bp = 0.0
        damp = 1.0 / q
        fcs = np.clip(np.asarray(fc, dtype=float), 20, SR * 0.2)
        g = 2 * np.sin(np.pi * fcs / SR)
        for i in range(x.size):
            hp = x[i] - lp - damp * bp
            bp += g[i] * hp
            lp += g[i] * bp
            y[i] = bp
        return y

    # ------------------------------------------------------------------ enveloppes
    @staticmethod
    def env_exp(s, attaque, chute):
        t = Atelier.t(s)
        e = np.exp(-t / max(chute, 1e-4))
        if attaque > 0:
            e *= np.clip(t / attaque, 0, 1) ** 0.6
        return e

    @staticmethod
    def adsr(s, a, d, sus, r):
        n = Atelier.n(s)
        e = np.zeros(n)
        na, nd, nr = Atelier.n(a), Atelier.n(d), Atelier.n(r)
        ns = max(0, n - na - nd - nr)
        e[:na] = np.linspace(0, 1, na)
        e[na:na + nd] = np.linspace(1, sus, nd)[: max(0, min(nd, n - na))]
        e[na + nd:na + nd + ns] = sus
        reste = n - (na + nd + ns)
        if reste > 0:
            e[-reste:] = np.linspace(sus, 0, reste)
        return e

    # ------------------------------------------------------------------ objets frappés
    MATIERES = {
        # ratios de modes, amortissement (s) du premier mode, chute du temps avec la fréquence
        "bois": ([1.0, 2.62, 4.13, 5.9, 8.1], 0.035, 1.4),
        "bois_creux": ([1.0, 1.58, 2.4, 3.3, 4.7, 6.2], 0.09, 1.2),
        "pierre": ([1.0, 1.73, 2.9, 4.3, 6.1, 8.8], 0.012, 1.1),
        "metal": ([1.0, 2.76, 5.4, 8.93, 13.34], 0.9, 0.6),
        "metal_plaque": ([1.0, 1.59, 2.14, 2.3, 2.65, 2.92, 3.16, 3.5], 0.6, 0.5),
        "verre": ([1.0, 2.32, 4.25, 6.63, 9.38], 0.5, 0.8),
        "terre": ([1.0, 1.9, 3.1], 0.01, 1.5),
    }

    def modal(self, matiere, f0, s, eclat=1.0, desaccord=0.03, amortir=1.0):
        """Les modes d'un objet frappé. eclat : force des modes aigus ; amortir : < 1 sonne plus longtemps."""
        ratios, tau, pente = self.MATIERES[matiere]
        t = self.t(s)
        y = np.zeros_like(t)
        for k, r in enumerate(ratios):
            f = f0 * r * (1 + self.rng.uniform(-desaccord, desaccord))
            if f > SR * 0.45:
                break
            tk = tau / amortir / (r ** pente)
            amp = (eclat ** k) / (1 + 0.4 * k) * self.rng.uniform(0.6, 1.0)
            y += amp * np.sin(2 * np.pi * f * t + self.rng.uniform(0, 2 * np.pi)) * np.exp(-t / tk)
        return y

    def frappe(self, matiere, f0, s, durete=0.5, eclat=0.7, amortir=1.0):
        """Un coup sur un objet : le clic de contact (plus bref si c'est dur) + les modes."""
        clic_s = 0.004 + (1 - durete) * 0.012
        clic = self.passe_bas(self.blanc(clic_s), 2000 + 9000 * durete) * self.env_exp(clic_s, 0.0003, clic_s / 3)
        corps = self.modal(matiere, f0, s, eclat=eclat, amortir=amortir)
        y = corps * 0.6
        y[:clic.size] += clic * (0.5 + durete)
        return y

    # ------------------------------------------------------------------ grains
    def grains(self, s, densite, f1, f2, duree_grain=(0.0008, 0.004), env=None, aigus=0.5):
        """Des micro-impacts au hasard. densite : grains par seconde (peut suivre une enveloppe)."""
        n = self.n(s)
        y = np.zeros(n)
        if env is None:
            env = np.ones(n)
        nb = int(densite * s * float(np.mean(env)) * 1.5) + 1
        pos = self.rng.uniform(0, 1, nb * 3)
        pos = pos[self.rng.uniform(0, 1, pos.size) < np.interp(pos, np.linspace(0, 1, n), env / max(env.max(), 1e-9))][:nb]
        for p in pos:
            d = self.rng.uniform(*duree_grain)
            g = self.blanc(d) * self.env_exp(d, d * 0.05, d / 3) * self.rng.uniform(0.2, 1.0) ** 2
            i = int(p * (n - g.size))
            y[i:i + g.size] += g
        y = self.passe_bande(y, f1, f2)
        if aigus > 0:
            y += aigus * self.passe_haut(y, f2 * 0.7)
        return y

    # ------------------------------------------------------------------ eau
    def bulle(self, rayon_mm, s=0.08, monte=0.15):
        """Une bulle qui naît : sa fréquence (Minnaert, ~3,26 kHz/mm de rayon) monte un peu en mourant."""
        f0 = 3260.0 / max(rayon_mm, 0.3)
        t = self.t(s)
        f = f0 * (1 + monte * t / s)
        ph = 2 * np.pi * np.cumsum(f) / SR
        return np.sin(ph) * np.exp(-t / (s / 4))

    def eclaboussure(self, s, force=1.0, bulles=12):
        n = self.n(s)
        y = self.passe_bande(self.blanc(s), 400, 9000) * self.env_exp(s, 0.004, s / 5) * 0.6 * force
        for _ in range(bulles):
            b = self.bulle(self.rng.uniform(0.8, 4.0), self.rng.uniform(0.03, 0.12))
            i = int(self.rng.uniform(0, 0.6) * (n - b.size)) if n > b.size else 0
            y[i:i + b.size] += b[: n - i] * self.rng.uniform(0.05, 0.25) * force
        return y

    # ------------------------------------------------------------------ voix (bêtes, cris)
    def voix(self, s, f0_courbe, formants, gigue=0.02, chatoiement=0.08, souffle=0.15, rugosite=0.0):
        """Une voix : des impulsions glottiques à la hauteur f0_courbe (tableau ou nombre) dans des formants
        [(fréquence, largeur de bande, gain)]. gigue/chatoiement : les petites irrégularités du vivant."""
        n = self.n(s)
        f0 = np.interp(np.linspace(0, 1, n), np.linspace(0, 1, np.size(f0_courbe)), np.atleast_1d(f0_courbe)) if np.size(f0_courbe) > 1 else np.full(n, float(f0_courbe))
        # gigue lente (vibrato naturel) + gigue rapide
        lente = self.passe_bas(self.blanc(s), 6) * 8
        f0 = f0 * (1 + gigue * (lente / (np.std(lente) + 1e-9)) * 0.5)
        ph = np.cumsum(f0) / SR
        src = np.zeros(n)
        k_prec = 0
        for i in np.nonzero(np.diff(np.floor(ph)) > 0)[0]:
            a = 1 + chatoiement * self.rng.standard_normal()
            src[i] += a
            k_prec = i
        # forme d'impulsion glottique (adoucie)
        src = signal.lfilter([1, -0.95], [1, -1.6, 0.66], src)
        if rugosite > 0:
            src *= 1 + rugosite * self.passe_bas(self.blanc(s), 80)
        src += souffle * self.passe_haut(self.blanc(s), 1500) * 0.3
        y = np.zeros(n)
        for f, bw, g in formants:
            y += g * self.resonateur(src, f, max(f / max(bw, 1), 0.5))
        return y

    # ------------------------------------------------------------------ espace
    def piece(self, x, duree=0.35, humide=0.15, sombre=4000):
        """Une réverbération courte : la réponse d'une pièce (bruit qui décroît, assombri)."""
        ir = self.passe_bas(self.blanc(duree), sombre) * self.env_exp(duree, 0.002, duree / 6)
        ir[0] = 0
        nf = min(int(0.003 * SR), x.size // 4)
        if nf > 1:
            x = np.array(x, dtype=np.float64)
            x[-nf:] *= np.linspace(1, 0, nf)
        w = signal.fftconvolve(x, ir)[: x.size + ir.size]
        w = w / (np.max(np.abs(w)) + 1e-9) * np.max(np.abs(x))
        y = np.zeros(w.size)
        y[: x.size] = x
        return y + humide * w

    @staticmethod
    def place(dest, x, a_seconde, gain=1.0):
        i = int(a_seconde * SR)
        if i >= dest.size:
            return dest
        # (la fin de chaque couche s'éteint en 3 ms : une couche coupée net claquerait)
        x = np.array(x, dtype=np.float64)
        nf = min(int(0.003 * SR), x.size // 4)
        if nf > 1:
            x[-nf:] *= np.linspace(1, 0, nf)
        j = min(dest.size, i + x.size)
        dest[i:j] += x[: j - i] * gain
        return dest

    # ------------------------------------------------------------------ écriture
    @staticmethod
    def fini(x, crete_db=-1.0, fondu=0.004):
        """Coupe le silence de fin, fondus, crête à crete_db."""
        x = np.asarray(x, dtype=np.float64)
        x = x - np.mean(x)
        seuil = np.max(np.abs(x)) * 10 ** (-60 / 20)
        fin = np.nonzero(np.abs(x) > seuil)[0]
        if fin.size:
            x = x[: fin[-1] + 1]
        nf = min(Atelier.n(fondu), x.size // 4)
        if nf > 1:
            # (l'entrée en fondu très court : un fondu long effacerait le claquement d'attaque)
            ni = min(Atelier.n(0.0003), nf)
            x[:ni] *= np.linspace(0, 1, ni)
            x[-nf:] *= np.linspace(1, 0, nf)
        x = x / (np.max(np.abs(x)) + 1e-12) * 10 ** (crete_db / 20)
        return x

    @staticmethod
    def ecrire(chemin, x, qualite=6, normaliser=True):
        """normaliser=False : le niveau a déjà été réglé (accordé à un ancien son, par exemple)."""
        x = Atelier.fini(x) if normaliser else np.clip(np.asarray(x, dtype=np.float64), -1.0, 1.0)
        os.makedirs(os.path.dirname(chemin), exist_ok=True)
        with tempfile.NamedTemporaryFile(suffix=".f32") as tmp:
            tmp.write(x.astype(np.float32).tobytes())
            tmp.flush()
            subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", "1", "-i", tmp.name,
                            "-c:a", "libvorbis", "-q:a", str(qualite), chemin], check=True)
        return chemin


# ---------------------------------------------------------------------- familles du jeu
SFX = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))), "www/assets/sons/sfx")


def lire(chemin):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", chemin, "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True).stdout
    return np.frombuffer(raw, dtype=np.float32).astype(np.float64)


def rms_actif(x):
    """La force d'un son là où il sonne (les fenêtres de 10 ms au-dessus du dixième de la plus forte)."""
    n = 441
    if x.size < n:
        return float(np.sqrt(np.mean(x ** 2))) if x.size else 0.0
    tr = np.sqrt(np.convolve(x ** 2, np.ones(n) / n, "valid")[::n])
    fortes = tr[tr > tr.max() * 0.1]
    return float(np.sqrt(np.mean(fortes ** 2))) if fortes.size else 0.0


def niveau_famille(nom, dossier=SFX):
    vals = [rms_actif(lire(os.path.join(dossier, "%s_%d.ogg" % (nom, k)))) for k in range(1, 9)
            if os.path.exists(os.path.join(dossier, "%s_%d.ogg" % (nom, k)))]
    return float(np.median(vals)) if vals else None


def ecrire_famille(nom, sons, dossier, ref=SFX):
    """Écrit nom_1.ogg … nom_N.ogg au même niveau que l'ancienne famille (le volume du jeu ne bouge pas)."""
    cible = niveau_famille(nom, ref)
    for k, y in enumerate(sons, 1):
        y = Atelier.fini(y)
        if cible:
            y = y * cible / max(rms_actif(y), 1e-9)
            y = y / max(1.0, float(np.max(np.abs(y))) / 0.97)
        Atelier.ecrire(os.path.join(dossier, "%s_%d.ogg" % (nom, k)), y, normaliser=False)
    return cible


# ---------------------------------------------------------------------- voix vivantes (V241)
def courbe(pts, n):
    """Une courbe par points [(0..1, valeur), …] ou un nombre → un tableau de n valeurs (interpolées)."""
    if np.isscalar(pts):
        return np.full(n, float(pts))
    pts = list(pts)
    if not isinstance(pts[0], (tuple, list)):
        xs = np.linspace(0, 1, len(pts))
        ys = np.array(pts, dtype=float)
    else:
        xs = np.array([p[0] for p in pts], dtype=float)
        ys = np.array([p[1] for p in pts], dtype=float)
    return np.interp(np.linspace(0, 1, n), xs, ys)


def source_glottique(A, s, f0, gigue=0.015, chatoiement=0.06, rugosite=0.0, ouverture=0.55, vibrato=(0.0, 5.0)):
    """La voix à sa source : des bouffées d'air (impulsions de Rosenberg), avec ce qui fait le vivant :
    la gigue (la hauteur qui tremble), le chatoiement (la force qui tremble), la rugosité (une voix éraillée :
    une période sur deux plus forte, le grain des grognements), le vibrato (profondeur en %, vitesse en Hz)."""
    n = A.n(s)
    f = courbe(f0, n)
    lente = A.passe_bas(A.blanc(s), 12)
    lente = lente / (np.std(lente) + 1e-9)
    t = np.arange(n) / SR
    f = f * (1 + gigue * lente) * (1 + vibrato[0] / 100 * np.sin(2 * np.pi * vibrato[1] * t))
    ph_tot = np.cumsum(f) / SR
    ph = ph_tot % 1.0
    tp, tn = ouverture * 0.65, ouverture * 0.35
    g = np.where(ph < tp, 0.5 * (1 - np.cos(np.pi * ph / tp)), np.where(ph < tp + tn, np.cos(0.5 * np.pi * (ph - tp) / tn), 0.0))
    amp = 1 + chatoiement * A.passe_bas(A.blanc(s), 60) / 0.1
    if rugosite > 0:
        periode = np.floor(ph_tot).astype(int)
        amp *= 1 + rugosite * np.where(periode % 2 == 0, 1.0, -1.0) * (0.6 + 0.4 * A.rng.uniform(0, 1, n))
        amp *= 1 + 0.5 * rugosite * A.passe_bas(A.blanc(s), 40) / 0.1
    y = np.diff(g * amp, prepend=0.0)
    return y


def voix2(A, s, f0, formants, souffle=0.08, nez=0.0, env=None, **src):
    """Une voix complète : la source glottique passe dans des formants qui peuvent bouger
    (formants : [(fréquences, largeur de bande, gain)], fréquences = nombre ou courbe). souffle : l'air qui
    passe avec la voix ; nez : un creux nasal (le canard, le cochon)."""
    n = A.n(s)
    x = source_glottique(A, s, f0, **src)
    x = x / (np.max(np.abs(x)) + 1e-9)
    if souffle > 0:
        x = x + souffle * A.passe_haut(A.blanc(s), 800) * 0.3
    y = np.zeros(n)
    for fr, bw, g in formants:
        fc = courbe(fr, n)
        q = np.maximum(fc / max(bw, 1.0), 0.7)
        y += g * Atelier.bande_mobile(x, fc, float(np.median(q)))
    if nez > 0:
        y = y - nez * Atelier.resonateur(y, 900, 6) * 4
    if env is not None:
        y = y * courbe(env, n)
    return y
