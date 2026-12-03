#!/usr/bin/env python3
"""Audit des sons du jeu (V241). Pour chaque famille (nom sans _N) : nombre de variantes, durée, volume (RMS,
crête), brillance (centroïde spectral), part de bruit (planéité spectrale), et combien de fois le code la joue.

    python3 tests/outils/sons/audit.py [--csv sortie.csv]
"""
import collections, csv, glob, os, re, subprocess, sys
import numpy as np

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
SONS = os.path.join(REPO, "www/assets/sons")


def lire(chemin, sr=22050):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", chemin, "-ac", "1", "-ar", str(sr), "-f", "f32le", "-"],
                         capture_output=True).stdout
    return np.frombuffer(raw, dtype=np.float32)


def mesures(x, sr=22050):
    if x.size == 0:
        return None
    rms = float(np.sqrt(np.mean(x ** 2)) + 1e-12)
    crete = float(np.max(np.abs(x)) + 1e-12)
    n = 2048
    if x.size < n:
        x = np.pad(x, (0, n - x.size))
    fen = np.hanning(n)
    trames = [x[i:i + n] * fen for i in range(0, x.size - n + 1, n // 2)][:400]
    S = np.abs(np.fft.rfft(np.array(trames), axis=1)) + 1e-9
    f = np.fft.rfftfreq(n, 1 / sr)
    e = S.sum(axis=1)
    fortes = S[e > e.max() * 0.05]
    cent = float(np.mean((fortes * f).sum(axis=1) / fortes.sum(axis=1)))
    plat = float(np.mean(np.exp(np.mean(np.log(fortes), axis=1)) / np.mean(fortes, axis=1)))
    return {"duree": x.size / sr, "rms_db": 20 * np.log10(rms), "crete_db": 20 * np.log10(crete),
            "centroide": cent, "bruit": plat}


def usages():
    compte = collections.Counter()
    for f in glob.glob(os.path.join(REPO, "pcvr/scripts/**/*.gd"), recursive=True):
        for m in re.findall(r'"([a-z][a-z0-9_]+)"', open(f, encoding="utf-8").read()):
            compte[m] += 1
    return compte


def main():
    u = usages()
    lignes = []
    for dossier in ["sfx", "ambiance", "emetteurs", "ponctuels", "musique"]:
        fam = collections.defaultdict(list)
        for f in sorted(glob.glob(os.path.join(SONS, dossier, "*.ogg"))):
            nom = os.path.basename(f)[:-4]
            fam[re.sub(r"_\d+$", "", nom) if dossier == "sfx" else nom].append(f)
        for nom, fichiers in fam.items():
            ms = [m for m in (mesures(lire(f)) for f in fichiers[:3]) if m]
            if not ms:
                continue
            moy = {k: float(np.mean([m[k] for m in ms])) for k in ms[0]}
            lignes.append({"dossier": dossier, "famille": nom, "variantes": len(fichiers), "usages": u.get(nom, 0), **moy})
    print("%d familles" % len(lignes))
    for d in ["sfx", "ambiance", "emetteurs", "ponctuels", "musique"]:
        ls = [l for l in lignes if l["dossier"] == d]
        if ls:
            print("%-10s %4d familles, %5d fichiers, durée médiane %.2f s, bruit médian %.2f, brillance médiane %d Hz" % (
                d, len(ls), sum(l["variantes"] for l in ls), np.median([l["duree"] for l in ls]),
                np.median([l["bruit"] for l in ls]), np.median([l["centroide"] for l in ls])))
    if "--csv" in sys.argv:
        out = sys.argv[sys.argv.index("--csv") + 1]
        with open(out, "w", newline="", encoding="utf-8") as fh:
            w = csv.DictWriter(fh, fieldnames=list(lignes[0].keys()), delimiter=";")
            w.writeheader()
            for l in lignes:
                w.writerow({k: (round(v, 3) if isinstance(v, float) else v) for k, v in l.items()})
        print(out)


if __name__ == "__main__":
    main()
