"""V262 : les icônes des objets neufs des monuments de Haute-Gelée (la capitale des Blobs, sur Ysmara),
dessinées ici, versées au domaine public (CC0 1.0) : catalogue_dynastie, carte_ciel.
Lancement (depuis la racine du dépôt) :
    python3 -B pcvr/tools/icones_v262.py
"""
from pathlib import Path
import math
import sys

from PIL import ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
import icones_v92 as i92  # noqa: E402


def catalogue_dynastie():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    # le livre bleu roi, ses pages, le titre d'or, une petite couronne, et l'œil
    d.rounded_rectangle([118, 96, 392, 444], radius=18, fill=(34, 46, 150, 255))
    d.rectangle([380, 110, 402, 432], fill=(244, 236, 214, 255))
    d.rounded_rectangle([118, 96, 160, 444], radius=14, fill=(24, 32, 112, 255))
    d.rounded_rectangle([176, 150, 360, 176], radius=8, fill=(250, 206, 74, 255))
    d.rounded_rectangle([196, 190, 340, 206], radius=6, fill=(250, 206, 74, 255))
    # la couronne
    d.rectangle([214, 296, 318, 320], fill=(250, 206, 74, 255))
    for k in range(5):
        x = 218 + k * 24
        d.polygon([(x - 10, 298), (x + 10, 298), (x, 252)], fill=(250, 206, 74, 255))
        d.ellipse([x - 6, 246, x + 6, 258], fill=(255, 236, 160, 255))
    # le petit œil, en haut à gauche
    d.ellipse([170, 226, 206, 246], fill=(246, 246, 252, 255))
    d.ellipse([182, 230, 194, 242], fill=(60, 190, 216, 255))
    d.rounded_rectangle([176, 380, 360, 396], radius=6, fill=(250, 206, 74, 255))
    i92.finir(img, "catalogue_dynastie")


def carte_ciel():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    # la carte déroulée (bleu nuit, des étoiles, deux soleils, le petit point bleu cerclé), le rouleau, le ruban
    d.rectangle([110, 120, 402, 392], fill=(28, 34, 86, 255))
    for k in range(40):
        a = k * 2.399
        r = 20 + (k * 53 % 130)
        x, y = 256 + math.cos(a) * r, 256 + math.sin(a) * r * 0.8
        s = 3 if k % 3 else 5
        d.ellipse([x - s, y - s, x + s, y + s], fill=(250, 240, 200, 255))
    d.ellipse([150, 150, 200, 200], fill=(252, 214, 90, 255))
    d.ellipse([190, 166, 224, 200], fill=(252, 170, 90, 255))
    d.ellipse([318, 300, 334, 316], fill=(90, 150, 250, 255))
    d.ellipse([306, 288, 346, 328], outline=(240, 240, 255, 255), width=4)
    for y0 in (108, 392):
        d.rounded_rectangle([96, y0 - 16, 416, y0 + 16], radius=16, fill=(236, 226, 196, 255))
        d.rounded_rectangle([96, y0 - 16, 416, y0 - 4], radius=10, fill=(250, 244, 226, 255))
    d.rounded_rectangle([236, 380, 276, 470], radius=10, fill=(50, 80, 210, 255))
    i92.finir(img, "carte_ciel")


if __name__ == "__main__":
    catalogue_dynastie()
    carte_ciel()
    print("2 icônes dans", i92.OUT)
