"""V264 : les icônes des objets neufs du Port des Nuages (Haute-Gelée, sur Ysmara), dessinées ici, versées au
domaine public (CC0 1.0) : pot_sans_etiquette, page_arrachee.
Lancement (depuis la racine du dépôt) :
    python3 -B pcvr/tools/icones_v264.py
"""
from pathlib import Path
import sys

from PIL import ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
import icones_v92 as i92  # noqa: E402


def pot_sans_etiquette():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    # le pot de verre (la gelée ambrée dedans, un reflet), le couvercle d'or, le ruban rose et son nœud
    d.rounded_rectangle([146, 170, 366, 440], radius=46, fill=(236, 170, 84, 255))
    d.rounded_rectangle([166, 196, 346, 420], radius=36, fill=(246, 192, 104, 255))
    d.rounded_rectangle([190, 214, 214, 392], radius=12, fill=(255, 236, 196, 255))
    d.rounded_rectangle([132, 120, 380, 176], radius=18, fill=(214, 160, 40, 255))
    d.rounded_rectangle([140, 112, 372, 150], radius=16, fill=(250, 206, 74, 255))
    d.rectangle([140, 182, 372, 206], fill=(240, 120, 170, 255))
    d.ellipse([352, 168, 408, 216], fill=(240, 120, 170, 255))
    d.polygon([(380, 200), (420, 262), (392, 258), (370, 210)], fill=(220, 96, 150, 255))
    i92.finir(img, "pot_sans_etiquette")


def page_arrachee():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    # une feuille jaunie au bord déchiré, pliée en quatre (les plis), quelques lignes d'encre
    bord = [(120, 96), (392, 96), (392, 440), (120, 440)]
    dents = [(120 + i * 17, 96 + (12 if i % 2 else 0)) for i in range(17)]
    d.polygon(dents + [(392, 96), (392, 440), (120, 440)], fill=(232, 212, 156, 255))
    d.line([(256, 104), (256, 440)], fill=(196, 172, 118, 255), width=6)
    d.line([(120, 268), (392, 268)], fill=(196, 172, 118, 255), width=6)
    for k in range(5):
        y = 140 + k * 24
        d.line([(146, y), (236 - (k % 2) * 30, y)], fill=(90, 72, 60, 255), width=6)
        d.line([(276, y), (366 - (k % 3) * 20, y)], fill=(90, 72, 60, 255), width=6)
    d.ellipse([300, 330, 360, 390], fill=(200, 60, 70, 255))
    d.ellipse([316, 346, 344, 374], fill=(240, 110, 110, 255))
    del bord
    i92.finir(img, "page_arrachee")


if __name__ == "__main__":
    pot_sans_etiquette()
    page_arrachee()
    print("2 icônes dans", i92.OUT)
