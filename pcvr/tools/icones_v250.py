"""V250 : les icônes des objets des boutiques de Néopolis (dessinées ici, versées au domaine public, CC0 1.0).

  onigiri, bento, pain_melon, the_vert, cafe_latte, gateau_matcha, the_perles, jus_mangue, gyoza,
  plateau_sushi, sirop_toux, pastilles_miel, manga_neo, bouquet_neo, robot_poche, bague_jade, foulard_neo
Lancement (depuis la racine du dépôt) :
    python3 -B pcvr/tools/icones_v250.py
"""
from pathlib import Path
import math
import sys

from PIL import ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
import icones_v92 as i92  # noqa: E402


def onigiri():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    d.polygon([(256, 70), (450, 410), (62, 410)], fill=(248, 246, 238, 255))
    d.rounded_rectangle([60, 330, 452, 440], radius=30, fill=(248, 246, 238, 255))
    d.rectangle([180, 300, 332, 446], fill=(24, 44, 30, 255))
    d.ellipse([228, 230, 284, 270], fill=(250, 120, 90, 255))
    i92.finir(img, "onigiri")


def bento():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([50, 110, 462, 410], radius=24, fill=(40, 26, 20, 255))
    d.rounded_rectangle([70, 130, 250, 390], radius=12, fill=(248, 246, 238, 255))
    d.ellipse([140, 230, 180, 270], fill=(200, 30, 50, 255))
    d.rounded_rectangle([268, 130, 442, 252], radius=12, fill=(190, 110, 50, 255))
    d.rounded_rectangle([268, 268, 442, 390], radius=12, fill=(250, 210, 70, 255))
    for k in range(3):
        d.line([(282, 300 + k * 28), (428, 300 + k * 28)], fill=(230, 180, 50, 255), width=6)
    i92.finir(img, "bento")


def pain_melon():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    d.ellipse([70, 150, 442, 420], fill=(240, 190, 90, 255))
    d.ellipse([90, 150, 422, 360], fill=(250, 214, 120, 255))
    for k in range(-3, 4):
        d.line([(256 + k * 50 - 120, 160), (256 + k * 50 + 120, 360)], fill=(220, 160, 70, 255), width=5)
        d.line([(256 + k * 50 + 120, 160), (256 + k * 50 - 120, 360)], fill=(220, 160, 70, 255), width=5)
    i92.finir(img, "pain_melon")


def bouteille(nom, liquide, bouchon, etiquette, mot):
    img = i92.toile()
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([186, 140, 326, 460], radius=30, fill=liquide)
    d.polygon([(196, 150), (316, 150), (290, 90), (222, 90)], fill=liquide)
    d.rectangle([222, 50, 290, 94], fill=bouchon)
    d.rectangle([186, 250, 326, 360], fill=etiquette)
    d.text((206, 280), mot, fill=(40, 40, 40, 255), font_size=40)
    d.rounded_rectangle([200, 160, 218, 440], radius=8, fill=(255, 255, 255, 90))
    i92.finir(img, nom)


def gobelet(nom, corps, haut, perles):
    img = i92.toile()
    d = ImageDraw.Draw(img)
    d.polygon([(140, 130), (372, 130), (340, 460), (172, 460)], fill=corps)
    d.ellipse([130, 100, 382, 160], fill=haut)
    if perles:
        for k in range(14):
            x = 190 + (k % 7) * 22
            y = 410 + (k // 7) * 22
            d.ellipse([x - 10, y - 10, x + 10, y + 10], fill=(40, 22, 14, 255))
        d.line([(280, 40), (250, 420)], fill=(250, 100, 150, 255), width=24)
    else:
        d.rectangle([148, 230, 364, 320], fill=(150, 105, 70, 255))
        d.text((230, 250), "ᐢ.ᐢ", fill=(255, 255, 255, 255), font_size=40)
    i92.finir(img, nom)


def gateau():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    d.polygon([(80, 330), (430, 380), (430, 250), (80, 210)], fill=(110, 160, 60, 255))
    d.polygon([(80, 210), (430, 250), (300, 120)], fill=(250, 250, 246, 255))
    d.polygon([(80, 330), (80, 210), (300, 120), (300, 240)], fill=(90, 140, 50, 255))
    d.line([(80, 270), (430, 315)], fill=(240, 236, 220, 255), width=8)
    i92.finir(img, "gateau_matcha")


def barquette(nom, sushi):
    img = i92.toile()
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([40, 200, 472, 420], radius=24, fill=(24, 24, 26, 255))
    for k in range(6):
        x = 110 + (k % 3) * 146
        y = 260 + (k // 3) * 92
        if sushi:
            d.rounded_rectangle([x - 55, y - 30, x + 55, y + 30], radius=14, fill=(248, 246, 238, 255))
            c = [(250, 130, 90, 255), (190, 30, 40, 255), (250, 215, 90, 255)][k % 3]
            d.rounded_rectangle([x - 58, y - 38, x + 58, y - 4], radius=14, fill=c)
        else:
            d.chord([x - 60, y - 40, x + 60, y + 40], 180, 360, fill=(236, 210, 160, 255))
            d.rectangle([x - 60, y - 2, x + 60, y + 14], fill=(200, 140, 60, 255))
    i92.finir(img, nom)


def pastilles():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    d.ellipse([90, 140, 422, 400], fill=(210, 160, 70, 255))
    d.ellipse([110, 150, 402, 370], fill=(240, 196, 90, 255))
    for k in range(5):
        a = k * 1.25
        x = 256 + math.cos(a) * 80
        y = 255 + math.sin(a) * 50
        d.ellipse([x - 30, y - 22, x + 30, y + 22], fill=(255, 170, 30, 255), outline=(200, 120, 20, 255), width=4)
    i92.finir(img, "pastilles_miel")


def manga():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    d.rectangle([130, 60, 382, 450], fill=(240, 80, 70, 255))
    d.rectangle([150, 80, 362, 300], fill=(250, 240, 220, 255))
    d.ellipse([220, 120, 292, 192], fill=(60, 50, 50, 255))
    d.polygon([(256, 190), (200, 290), (312, 290)], fill=(50, 90, 160, 255))
    d.text((160, 320), "MONDES", fill=(255, 255, 255, 255), font_size=44)
    d.text((160, 370), "DE TRAVERS", fill=(255, 240, 200, 255), font_size=34)
    d.rectangle([130, 60, 146, 450], fill=(200, 50, 45, 255))
    i92.finir(img, "manga_neo")


def bouquet():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    d.polygon([(256, 470), (150, 230), (362, 230)], fill=(190, 140, 95, 255))
    for k in range(9):
        a = k * 0.7
        x = 256 + math.cos(a) * (60 + 20 * (k % 3))
        y = 190 + math.sin(a) * 50
        c = [(240, 70, 110, 255), (250, 210, 50, 255), (250, 248, 240, 255)][k % 3]
        i92.fleur(d, x, y, 38, petales=c[:3])
    d.rectangle([230, 300, 282, 330], fill=(220, 40, 60, 255))
    i92.finir(img, "bouquet_neo")


def robot():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([150, 240, 362, 440], radius=30, fill=(190, 198, 210, 255))
    d.rounded_rectangle([180, 100, 332, 240], radius=26, fill=(200, 208, 220, 255))
    d.ellipse([205, 145, 245, 185], fill=(70, 230, 255, 255))
    d.ellipse([267, 145, 307, 185], fill=(70, 230, 255, 255))
    d.line([(256, 100), (256, 50)], fill=(90, 90, 100, 255), width=8)
    d.ellipse([240, 34, 272, 66], fill=(250, 80, 80, 255))
    d.rectangle([110, 280, 150, 310], fill=(150, 156, 168, 255))
    d.rectangle([362, 280, 402, 310], fill=(150, 156, 168, 255))
    i92.finir(img, "robot_poche")


def bague():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    d.ellipse([110, 200, 402, 450], outline=(215, 218, 228, 255), width=40)
    d.ellipse([196, 100, 316, 230], fill=(40, 170, 90, 255), outline=(215, 218, 228, 255), width=12)
    d.ellipse([220, 120, 260, 160], fill=(150, 240, 180, 200))
    i92.finir(img, "bague_jade")


def foulard():
    img = i92.toile()
    d = ImageDraw.Draw(img)
    d.polygon([(80, 120), (432, 120), (300, 300), (256, 460), (212, 300)], fill=(50, 80, 180, 255))
    for k in range(4):
        x = 140 + k * 76
        d.ellipse([x - 22, 150, x + 22, 190], fill=(250, 110, 150, 255))
    d.line([(150, 230), (362, 230)], fill=(90, 230, 255, 255), width=10)
    i92.finir(img, "foulard_neo")


if __name__ == "__main__":
    onigiri()
    bento()
    pain_melon()
    bouteille("the_vert", (150, 190, 80, 255), (40, 100, 50, 255), (245, 245, 235, 255), "THÉ")
    bouteille("jus_mangue", (255, 170, 40, 255), (240, 240, 240, 255), (255, 240, 200, 255), "JUS")
    bouteille("sirop_toux", (210, 130, 40, 255), (250, 250, 250, 255), (255, 255, 255, 255), "MIEL")
    gobelet("cafe_latte", (245, 242, 232, 255), (40, 30, 26, 255), False)
    gobelet("the_perles", (215, 185, 150, 255), (240, 225, 200, 255), True)
    gateau()
    barquette("gyoza", False)
    barquette("plateau_sushi", True)
    pastilles()
    manga()
    bouquet()
    robot()
    bague()
    foulard()
    print("V250 : 17 icônes")
