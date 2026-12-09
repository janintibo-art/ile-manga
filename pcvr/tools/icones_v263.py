"""V263 : les icônes des objets neufs de la cour et des jeux de Haute-Gelée (la capitale des Blobs, sur Ysmara),
dessinées ici, versées au domaine public (CC0 1.0) : medaille_goutte, coupe_rebonds.
Lancement (depuis la racine du dépôt) :
    python3 -B pcvr/tools/icones_v263.py
"""
from pathlib import Path
import sys

from PIL import ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
import icones_v92 as i92  # noqa: E402


def medaille_goutte():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    # le ruban bleu roi (liseré blanc au milieu), la médaille d'or, la goutte bleue en relief
    d.polygon([(176, 60), (336, 60), (316, 250), (196, 250)], fill=(40, 56, 170, 255))
    d.polygon([(244, 60), (268, 60), (264, 250), (248, 250)], fill=(244, 240, 228, 255))
    d.polygon([(176, 60), (210, 60), (204, 250), (196, 250)], fill=(30, 42, 130, 255))
    d.ellipse([146, 210, 366, 430], fill=(214, 160, 40, 255))
    d.ellipse([158, 222, 354, 418], fill=(250, 206, 74, 255))
    d.ellipse([176, 240, 336, 400], outline=(214, 160, 40, 255), width=6)
    # la goutte
    d.ellipse([214, 300, 298, 384], fill=(70, 160, 230, 255))
    d.polygon([(220, 330), (292, 330), (256, 250)], fill=(70, 160, 230, 255))
    d.ellipse([232, 318, 254, 340], fill=(200, 236, 255, 255))
    i92.finir(img, "medaille_goutte")


def coupe_rebonds():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    # le socle bleu, le pied d'or, la coupe et ses anses, la boule de gelée rose qui rebondit
    d.rounded_rectangle([166, 412, 346, 458], radius=12, fill=(40, 50, 150, 255))
    d.rounded_rectangle([190, 396, 322, 418], radius=8, fill=(214, 160, 40, 255))
    d.polygon([(236, 400), (276, 400), (266, 310), (246, 310)], fill=(250, 206, 74, 255))
    d.chord([136, 170, 376, 330], 0, 180, fill=(250, 206, 74, 255))
    d.rectangle([136, 244, 376, 252], fill=(250, 206, 74, 255))
    d.chord([150, 220, 362, 280], 180, 360, fill=(214, 160, 40, 255))
    for x0 in (96, 356):
        d.arc([x0, 230, x0 + 60, 300], 0, 360, fill=(250, 206, 74, 255), width=12)
    # la boule de gelée, au-dessus de la coupe
    d.ellipse([196, 92, 316, 200], fill=(240, 110, 160, 255))
    d.ellipse([218, 108, 252, 138], fill=(255, 200, 224, 255))
    for k, y in enumerate((216, 232)):
        d.arc([210 - k * 10, y - 8, 302 + k * 10, y + 8], 200, 340, fill=(240, 110, 160, 255), width=5)
    i92.finir(img, "coupe_rebonds")


if __name__ == "__main__":
    medaille_goutte()
    coupe_rebonds()
    print("2 icônes dans", i92.OUT)
