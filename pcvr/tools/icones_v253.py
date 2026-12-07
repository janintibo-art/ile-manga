"""V253 : l'icône de l'objet neuf de la Glacière (Pogo-les-Glaces, sur Ysmara), dessinée ici, versée au
domaine public (CC0 1.0) : bonnet_glagla (le troisième bonnet de Glagla, rayé bleu et blanc, un pompon).
Lancement (depuis la racine du dépôt) :
    python3 -B pcvr/tools/icones_v253.py
"""
from pathlib import Path
import sys

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
import icones_v92 as i92  # noqa: E402

BLEU = (44, 104, 222, 255)
BLEU_OMBRE = (30, 74, 170, 255)
BLANC = (244, 246, 250, 255)
BLANC_OMBRE = (206, 214, 228, 255)


def bonnet_glagla():
    img = i92.toile()
    # le bonnet : un dôme rayé (on dessine les rayures dans un calque, découpé par la forme du dôme)
    forme = Image.new("L", img.size, 0)
    df = ImageDraw.Draw(forme)
    df.chord([86, 96, 426, 460], 180, 360, fill=255)
    df.rectangle([86, 276, 426, 372], fill=255)
    rayures = Image.new("RGBA", img.size, (0, 0, 0, 0))
    dr = ImageDraw.Draw(rayures)
    for k in range(8):
        y0 = 92 + k * 36
        dr.rectangle([60, y0, 452, y0 + 36], fill=BLEU if k % 2 == 0 else BLANC)
    # un peu d'ombre à droite : le volume
    ombre = Image.new("RGBA", img.size, (0, 0, 0, 0))
    do = ImageDraw.Draw(ombre)
    do.ellipse([300, 100, 520, 470], fill=(0, 0, 40, 60))
    rayures.alpha_composite(ombre)
    img.paste(rayures, (0, 0), forme)
    d = ImageDraw.Draw(img)
    # le revers, côtelé
    d.rounded_rectangle([66, 352, 446, 432], radius=26, fill=BLANC)
    for k in range(13):
        x = 86 + k * 28
        d.line([(x, 362), (x, 422)], fill=BLANC_OMBRE, width=6)
    # le G brodé, sur le revers
    d.arc([226, 362, 286, 422], 40, 330, fill=BLEU_OMBRE, width=10)
    d.line([(258, 394), (284, 394)], fill=BLEU_OMBRE, width=10)
    # le pompon
    d.ellipse([196, 34, 316, 150], fill=BLANC)
    for k in range(9):
        a = k * 0.7
        x, y = 256 + (k % 3 - 1) * 30, 92 + (k // 3 - 1) * 28
        d.ellipse([x - 12, y - 10, x + 12, y + 10], fill=BLANC_OMBRE if (k + int(a)) % 2 else BLANC)
    i92.finir(img, "bonnet_glagla")


if __name__ == "__main__":
    bonnet_glagla()
    print("V253 : une icône écrite dans", i92.OUT)
