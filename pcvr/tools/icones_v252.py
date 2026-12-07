"""V252 : les icônes des objets neufs du quartier de la Glacière (Pogo-les-Glaces, sur Ysmara), dessinées ici,
versées au domaine public (CC0 1.0) : beignet_degel, gel_crete, disque_glace.
Lancement (depuis la racine du dépôt) :
    python3 -B pcvr/tools/icones_v252.py
"""
from pathlib import Path
import math
import sys

from PIL import ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
import icones_v92 as i92  # noqa: E402


def beignet_degel():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    d.ellipse([60, 120, 452, 420], fill=(176, 104, 38, 255))
    d.ellipse([78, 110, 434, 392], fill=(222, 146, 58, 255))
    d.ellipse([110, 130, 402, 360], fill=(236, 170, 80, 255))
    d.ellipse([196, 205, 316, 285], fill=(150, 86, 30, 255))
    d.ellipse([204, 210, 308, 276], fill=(0, 0, 0, 0))
    for k in range(70):
        a = k * 2.399
        r = 70 + (k * 37 % 90)
        x, y = 256 + math.cos(a) * r * 1.25, 248 + math.sin(a) * r * 0.8
        if (x - 256) ** 2 / 1.6 + (y - 242) ** 2 < 2600:
            continue
        d.ellipse([x - 6, y - 4, x + 6, y + 4], fill=(252, 250, 244, 255))
    i92.finir(img, "beignet_degel")


def gel_crete():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([120, 200, 392, 450], radius=40, fill=(176, 220, 240, 255))
    d.rounded_rectangle([140, 220, 372, 430], radius=30, fill=(206, 236, 250, 255))
    d.rounded_rectangle([104, 150, 408, 220], radius=24, fill=(150, 70, 225, 255))
    d.rounded_rectangle([104, 150, 408, 176], radius=20, fill=(180, 110, 240, 255))
    for k in range(5):
        x = 176 + k * 40
        h = 70 - abs(k - 2) * 18
        d.polygon([(x - 16, 150), (x + 16, 150), (x + 4, 150 - h)], fill=(245, 214, 50, 255))
    d.rounded_rectangle([170, 280, 342, 380], radius=14, fill=(250, 250, 246, 255))
    for k in range(4):
        x = 206 + k * 34
        d.polygon([(x - 12, 362), (x + 12, 362), (x + 2, 300)], fill=(150, 70, 225, 255))
    i92.finir(img, "gel_crete")


def disque_glace():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    d.ellipse([46, 46, 466, 466], fill=(150, 205, 245, 255))
    d.ellipse([62, 62, 450, 450], fill=(196, 230, 252, 255))
    for r in range(80, 190, 9):
        d.ellipse([256 - r, 256 - r, 256 + r, 256 + r], outline=(140, 196, 236, 255), width=3)
    d.ellipse([186, 186, 326, 326], fill=(216, 50, 150, 255))
    d.ellipse([200, 200, 312, 312], fill=(236, 90, 175, 255))
    d.ellipse([244, 244, 268, 268], fill=(20, 22, 30, 255))
    d.pieslice([90, 90, 422, 422], 200, 232, fill=(226, 243, 255, 255))
    d.ellipse([186, 186, 326, 326], fill=(216, 50, 150, 255))
    d.ellipse([200, 200, 312, 312], fill=(236, 90, 175, 255))
    d.ellipse([244, 244, 268, 268], fill=(20, 22, 30, 255))
    i92.finir(img, "disque_glace")


if __name__ == "__main__":
    beignet_degel()
    gel_crete()
    disque_glace()
    print("V252 : trois icônes écrites dans", i92.OUT)
