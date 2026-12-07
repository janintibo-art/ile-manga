"""V254 : les icônes des objets neufs de la Glacière (Pogo-les-Glaces, sur Ysmara), dessinées ici, versées au
domaine public (CC0 1.0) : braise_degel (le pot de braise du Four du Dégel), couronne_grelot (la couronne de
cuillères de Gros-Grelot).
Lancement (depuis la racine du dépôt) :
    python3 -B pcvr/tools/icones_v254.py
"""
from pathlib import Path
import math
import sys

from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent))
import icones_v92 as i92  # noqa: E402


def braise_degel():
    img = i92.toile()
    # la lueur de la braise, derrière
    lueur = Image.new("RGBA", img.size, (0, 0, 0, 0))
    dl = ImageDraw.Draw(lueur)
    dl.ellipse([136, 70, 376, 250], fill=(255, 140, 40, 150))
    lueur = lueur.filter(ImageFilter.GaussianBlur(28))
    img.alpha_composite(lueur)
    d = ImageDraw.Draw(img)
    # le pot de fer
    d.polygon([(130, 200), (382, 200), (360, 430), (152, 430)], fill=(58, 58, 64, 255))
    d.polygon([(150, 210), (210, 210), (196, 420), (168, 420)], fill=(86, 86, 94, 255))
    d.rounded_rectangle([112, 176, 400, 222], radius=16, fill=(44, 44, 50, 255))
    d.rounded_rectangle([140, 420, 372, 450], radius=10, fill=(40, 40, 46, 255))
    # le couvercle entrouvert, la braise qui rougeoie
    d.ellipse([150, 150, 362, 206], fill=(30, 22, 18, 255))
    for k in range(9):
        x = 180 + (k * 37) % 150
        y = 168 + (k * 13) % 26
        d.ellipse([x - 16, y - 9, x + 16, y + 9], fill=(255, 110 + (k * 17) % 90, 30, 255))
        d.ellipse([x - 7, y - 4, x + 7, y + 4], fill=(255, 230, 140, 255))
    # l'anse
    d.arc([176, 60, 336, 220], 200, 340, fill=(70, 70, 78, 255), width=14)
    i92.finir(img, "braise_degel")


def couronne_grelot():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    # l'anneau
    d.ellipse([70, 300, 442, 440], outline=(150, 156, 168, 255), width=26)
    d.ellipse([80, 300, 432, 424], outline=(214, 218, 228, 255), width=10)
    # neuf cuillères tordues, debout autour
    for k in range(9):
        a = math.pi * (0.05 + 0.9 * k / 8)
        x = 256 - math.cos(a) * 170
        y = 360 - math.sin(a) * 40
        pench = (k % 3 - 1) * 14
        d.line([(x, y), (x + pench, y - 150)], fill=(176, 182, 194, 255), width=14)
        d.line([(x - 3, y), (x + pench - 3, y - 150)], fill=(226, 230, 238, 255), width=5)
        d.ellipse([x + pench - 22, y - 200, x + pench + 22, y - 136], fill=(196, 202, 214, 255))
        d.ellipse([x + pench - 13, y - 190, x + pench + 9, y - 150], fill=(236, 240, 246, 255))
    i92.finir(img, "couronne_grelot")


if __name__ == "__main__":
    braise_degel()
    couronne_grelot()
    print("V254 : deux icônes écrites dans", i92.OUT)
