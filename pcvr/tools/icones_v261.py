"""V261 : les icônes des objets neufs de la Halle de la Gelée (Haute-Gelée, la capitale des Blobs, sur Ysmara),
dessinées ici, versées au domaine public (CC0 1.0) : gelee_royale, bonbon_nuage, bulle_souvenir.
Lancement (depuis la racine du dépôt) :
    python3 -B pcvr/tools/icones_v261.py
"""
from pathlib import Path
import math
import sys

from PIL import ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
import icones_v92 as i92  # noqa: E402


def gelee_royale():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    # le pot de verre, la gelée couleur de miel, le couvercle d'or
    d.rounded_rectangle([132, 150, 380, 450], radius=46, fill=(214, 232, 246, 255))
    d.rounded_rectangle([150, 200, 362, 432], radius=36, fill=(246, 172, 56, 255))
    d.rounded_rectangle([150, 200, 362, 250], radius=24, fill=(252, 200, 96, 255))
    for k in range(5):
        x = 186 + k * 34
        d.ellipse([x - 10, 290 + (k % 2) * 40, x + 10, 310 + (k % 2) * 40], fill=(255, 222, 150, 255))
    d.rounded_rectangle([150, 310, 362, 372], radius=10, fill=(246, 238, 218, 255))
    d.ellipse([236, 326, 276, 358], fill=(246, 172, 56, 255))
    d.rounded_rectangle([118, 112, 394, 170], radius=22, fill=(214, 160, 40, 255))
    d.rounded_rectangle([118, 112, 394, 140], radius=18, fill=(250, 206, 74, 255))
    d.ellipse([236, 76, 276, 116], fill=(250, 206, 74, 255))
    d.line([168, 200, 168, 410], fill=(255, 255, 255, 150), width=10)
    i92.finir(img, "gelee_royale")


def bonbon_nuage():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([244, 300, 268, 470], radius=10, fill=(244, 240, 230, 255))
    for k in range(7):
        a = 2 * math.pi * k / 7
        x, y = 256 + math.cos(a) * 82, 200 + math.sin(a) * 70
        d.ellipse([x - 78, y - 70, x + 78, y + 70], fill=(250, 196, 222, 255))
    d.ellipse([170, 120, 342, 280], fill=(255, 214, 234, 255))
    for k in range(6):
        a = 2 * math.pi * k / 6 + 0.4
        x, y = 256 + math.cos(a) * 90, 200 + math.sin(a) * 76
        d.ellipse([x - 26, y - 20, x + 26, y + 20], fill=(255, 232, 244, 255))
    d.ellipse([200, 140, 250, 180], fill=(255, 250, 252, 255))
    i92.finir(img, "bonbon_nuage")


def bulle_souvenir():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    # le socle d'or
    d.rounded_rectangle([150, 400, 362, 470], radius=20, fill=(214, 160, 40, 255))
    d.rounded_rectangle([150, 400, 362, 424], radius=14, fill=(250, 206, 74, 255))
    # la bulle
    d.ellipse([96, 70, 416, 420], fill=(218, 234, 250, 255))
    d.ellipse([110, 84, 402, 406], fill=(196, 222, 248, 255))
    # la petite île : la montagne renversée, l'herbe, le palais, une cascade
    d.polygon([(170, 250), (342, 250), (290, 330), (256, 372), (222, 330)], fill=(164, 122, 166, 255))
    d.ellipse([160, 226, 352, 272], fill=(116, 190, 128, 255))
    d.ellipse([228, 186, 284, 244], fill=(60, 74, 210, 255))
    d.rectangle([252, 170, 258, 192], fill=(250, 206, 74, 255))
    d.ellipse([196, 220, 214, 238], fill=(250, 180, 206, 255))
    d.ellipse([300, 222, 318, 240], fill=(196, 220, 250, 255))
    d.line([342, 252, 350, 330], fill=(240, 248, 255, 255), width=8)
    # les paillettes de gelée, le reflet
    for k in range(14):
        a = k * 2.399
        r = 60 + (k * 41 % 90)
        x, y = 256 + math.cos(a) * r, 220 + math.sin(a) * r * 0.9
        d.ellipse([x - 5, y - 5, x + 5, y + 5], fill=(255, 236, 160, 255))
    d.ellipse([150, 110, 210, 160], fill=(255, 255, 255, 190))
    i92.finir(img, "bulle_souvenir")


if __name__ == "__main__":
    gelee_royale()
    bonbon_nuage()
    bulle_souvenir()
    print("3 icônes dans", i92.OUT)
