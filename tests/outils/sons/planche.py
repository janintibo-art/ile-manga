#!/usr/bin/env python3
"""Planche de spectrogrammes (V241) : voir des sons qu'on ne peut pas écouter ici.

    python3 tests/outils/sons/planche.py SORTIE.jpg fichier1.ogg [fichier2.ogg ...]
Chaque son : sa forme d'onde (en haut) et son spectrogramme (fréquences de 0 à 11 kHz, échelle logarithmique).
"""
import os, subprocess, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont

SR = 22050


def lire(chemin):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", chemin, "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True).stdout
    return np.frombuffer(raw, dtype=np.float32)


def vignette(x, titre, w=520, h=220, police=None):
    im = Image.new("RGB", (w, h), (16, 18, 26))
    d = ImageDraw.Draw(im)
    d.text((6, 4), titre, fill=(240, 220, 170), font=police)
    if x.size < 512:
        return im
    # forme d'onde
    hw = 50
    pas = max(1, x.size // w)
    for i in range(w):
        seg = x[i * pas:(i + 1) * pas]
        if seg.size:
            a, b = float(seg.min()), float(seg.max())
            d.line([(i, 24 + hw // 2 - b * hw / 2), (i, 24 + hw // 2 - a * hw / 2)], fill=(120, 200, 255))
    # spectrogramme log-fréquence
    n = 1024
    hop = max(64, (x.size - n) // w + 1)
    tr = np.array([x[i:i + n] * np.hanning(n) for i in range(0, max(1, x.size - n), hop)])
    S = 20 * np.log10(np.abs(np.fft.rfft(tr, axis=1)) + 1e-6)
    f = np.fft.rfftfreq(n, 1 / SR)
    hs = h - 80
    lf = np.geomspace(60, SR / 2, hs)
    idx = np.clip(np.searchsorted(f, lf), 0, f.size - 1)
    M = S[:, idx].T[::-1]
    M = np.clip((M - (M.max() - 70)) / 70, 0, 1)
    rgb = np.stack([M ** 0.7 * 255, M ** 1.5 * 200, (1 - M) * M * 4 * 160 + 30 * M], -1).astype(np.uint8)
    sp = Image.fromarray(rgb).resize((w, hs))
    im.paste(sp, (0, 78))
    for fr, lab in [(100, "100"), (1000, "1k"), (5000, "5k")]:
        y = 78 + hs - int(np.searchsorted(lf, fr) * hs / lf.size)
        d.text((w - 30, y - 6), lab, fill=(200, 200, 200), font=police)
    d.text((6, h - 14), "%.2f s" % (x.size / SR), fill=(180, 180, 180), font=police)
    return im


def main():
    out, fichiers = sys.argv[1], sys.argv[2:]
    try:
        pol = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 12)
    except OSError:
        pol = None
    cols = 3
    vs = [vignette(lire(f), os.path.basename(f), police=pol) for f in fichiers]
    rows = (len(vs) + cols - 1) // cols
    planche = Image.new("RGB", (cols * 524, rows * 224), (0, 0, 0))
    for i, v in enumerate(vs):
        planche.paste(v, ((i % cols) * 524, (i // cols) * 224))
    planche.save(out, quality=88)
    print(out)


if __name__ == "__main__":
    main()
