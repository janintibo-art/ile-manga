"""V250 : les images des boutiques de Néopolis, dedans (dessinées ici, versées au domaine public, CC0 1.0).

  textures/neo250/etiquettes.png   2048 × 2048, 16 × 16 cases de 128 : les étiquettes des produits
      0-31 biscuits et sachets, 32-47 bouteilles, 48-63 canettes, 64-79 pots de nouilles, 80-95 pharmacie,
      96-111 soins et cosmétiques, 112-127 électronique, 128-143 dos de livres, 144-159 planchettes du menu
      des nouilles, 160-175 jeux, 176-191 bocaux et épicerie, 192-207 thé, 208-223 couvertures de
      magazines et de mangas, 224-239 sachets de graines, 240-255 bacs de pièces et machines
  textures/neo250/affiches.png     2048 × 2048 : les menus, les affiches, les annonces (en français)
  textures/neo250/carreaux_terre.png, lattes_sombres.png, lattes_claires.png, terrazzo.png,
      faience_metro.png (et leurs reliefs _n)
Polices : Inter (SIL OFL), Lora et DejaVu (www/assets/fonts) ; tout est inventé (aucune marque).
Lancement (depuis la racine du dépôt) :
    python3 -B pcvr/tools/neo_dedans_v250.py
"""
from pathlib import Path
import math
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "www" / "assets" / "textures" / "neo250"
FONTS = ROOT / "www" / "assets" / "fonts"
INTER = "/usr/share/fonts/opentype/inter/"


def police(nom, taille):
    for p in [INTER + nom, str(FONTS / nom), str(FONTS / "DejaVuSans.ttf")]:
        try:
            return ImageFont.truetype(p, taille)
        except OSError:
            continue
    return ImageFont.load_default()


def gras(t):
    return police("Inter-Bold.otf", t)


def demi(t):
    return police("Inter-SemiBold.otf", t)


def normal(t):
    return police("Inter-Regular.otf", t)


def serif(t):
    return police("Lora-Bold.ttf", t)


PAL = [(214, 40, 40), (245, 150, 30), (250, 210, 50), (70, 160, 60), (40, 110, 200), (140, 60, 165), (240, 120, 160),
       (235, 235, 228), (40, 40, 46), (140, 90, 50), (50, 175, 175), (205, 50, 115)]
MOTS_SNACK = ["BISCUITS", "CHIPS", "RIZ SOUFFLÉ", "SÉSAME", "WAFFLES", "PRUNE", "CRACKERS", "CHOCO", "ALGUES", "BONBONS", "CARAMEL", "CITRON"]
MOTS_BOISSON = ["THÉ", "EAU", "SODA", "CAFÉ", "LAIT", "YUZU", "PÊCHE", "MELON", "COLA", "LIMONADE", "PECHE", "CALPIS"]
MOTS_MED = ["SIROP", "PASTILLES", "VITAMINES", "BAUME", "GOUTTES", "PANSEMENTS", "TISANE", "COTON"]
MOTS_COSM = ["CRÈME", "SAVON", "SHAMPOING", "LOTION", "GEL", "PARFUM", "BAUME"]
MOTS_ELEC = ["CÂBLE", "BATTERIE", "CASQUE", "SOURIS", "HOLO", "CHARGEUR", "MANETTE", "LAMPE"]
MOTS_EPI = ["RIZ", "MISO", "SOJA", "THÉ", "NOUILLES", "SEL", "SUCRE", "FARINE", "SÉSAME", "GINGEMBRE"]
PLATS = [("Shōyu", "9"), ("Miso", "9"), ("Tonkotsu", "11"), ("Shio", "9"), ("Épicé", "10"), ("Gyozas", "6"), ("Riz", "3"), ("Œuf", "2"),
         ("Porc", "4"), ("Algues", "2"), ("Thé vert", "3"), ("Maïs", "2"), ("Bambou", "2"), ("Végé", "9"), ("Kimchi", "3"), ("Dessert", "4")]


def bruit(n, echelle, graine):
    rng = np.random.default_rng(graine)
    g = rng.random((n // echelle + 2, n // echelle + 2))
    img = Image.fromarray((g * 255).astype(np.uint8)).resize((n, n), Image.BICUBIC)
    return np.asarray(img).astype(np.float32) / 255.0


def relief(img, force=2.0):
    a = np.asarray(img.convert("L")).astype(np.float32) / 255.0
    dx = (np.roll(a, -1, 1) - np.roll(a, 1, 1)) * force
    dy = (np.roll(a, -1, 0) - np.roll(a, 1, 0)) * force
    nz = np.ones_like(a)
    l = np.sqrt(dx * dx + dy * dy + nz * nz)
    rgb = np.stack([(-dx / l) * 0.5 + 0.5, (dy / l) * 0.5 + 0.5, nz / l * 0.5 + 0.5], axis=-1)
    return Image.fromarray((rgb * 255).astype(np.uint8))


# =================================================================== les étiquettes

def case(img, i):
    cx, cy = (i % 16) * 128, (i // 16) * 128
    return cx, cy


def etiquettes():
    img = Image.new("RGB", (2048, 2048), (230, 228, 220))
    d = ImageDraw.Draw(img)
    rnd = random.Random(250)
    for i in range(256):
        x, y = case(img, i)
        fond = PAL[rnd.randrange(len(PAL))]
        acc = PAL[rnd.randrange(len(PAL))]
        if i < 32:
            # biscuits, sachets : un fond vif, une bande, une forme ronde, un mot
            d.rectangle([x, y, x + 127, y + 127], fill=fond)
            d.rectangle([x, y + 70, x + 127, y + 96], fill=acc)
            d.ellipse([x + 70, y + 12, x + 118, y + 60], fill=(250, 240, 220))
            d.ellipse([x + 80, y + 22, x + 108, y + 50], fill=acc)
            d.text((x + 6, y + 74), MOTS_SNACK[i % len(MOTS_SNACK)], fill=(255, 255, 255), font=gras(15))
            d.text((x + 8, y + 10), "★" if i % 3 == 0 else "NÉO", fill=(255, 255, 255), font=gras(18))
        elif i < 48:
            d.rectangle([x, y, x + 127, y + 127], fill=(245, 242, 232))
            d.rectangle([x, y + 20, x + 127, y + 108], fill=fond)
            d.text((x + 10, y + 46), MOTS_BOISSON[i % len(MOTS_BOISSON)], fill=(255, 255, 255), font=gras(24))
            d.ellipse([x + 90, y + 28, x + 118, y + 56], fill=acc)
        elif i < 64:
            d.rectangle([x, y, x + 127, y + 127], fill=fond)
            for k in range(5):
                d.line([(x, y + 20 + k * 22), (x + 127, y + 10 + k * 22)], fill=acc, width=6)
            d.text((x + 12, y + 50), MOTS_BOISSON[(i * 3) % len(MOTS_BOISSON)], fill=(255, 255, 255), font=gras(26))
        elif i < 80:
            d.rectangle([x, y, x + 127, y + 127], fill=(250, 248, 240))
            d.rectangle([x, y, x + 127, y + 40], fill=fond)
            d.text((x + 8, y + 8), "NOUILLES", fill=(255, 255, 255), font=gras(20))
            d.ellipse([x + 24, y + 52, x + 104, y + 112], fill=(240, 200, 120))
            for k in range(5):
                d.arc([x + 30 + k * 10, y + 60, x + 70 + k * 10, y + 100], 200, 340, fill=(250, 230, 160), width=4)
        elif i < 96:
            d.rectangle([x, y, x + 127, y + 127], fill=(248, 250, 248))
            d.rectangle([x, y + 90, x + 127, y + 127], fill=(30, 150, 90) if i % 2 == 0 else fond)
            d.rectangle([x + 14, y + 14, x + 34, y + 54], fill=(30, 170, 90))
            d.rectangle([x + 4, y + 24, x + 44, y + 44], fill=(30, 170, 90))
            d.text((x + 52, y + 20), MOTS_MED[i % len(MOTS_MED)][:7], fill=(40, 60, 50), font=gras(15))
            d.text((x + 52, y + 44), "%d mg" % (100 + (i * 37) % 400), fill=(90, 100, 95), font=normal(13))
        elif i < 112:
            pastel = tuple(int(c * 0.35 + 255 * 0.65) for c in fond)
            d.rectangle([x, y, x + 127, y + 127], fill=pastel)
            d.ellipse([x + 34, y + 20, x + 94, y + 80], outline=acc, width=5)
            d.text((x + 10, y + 92), MOTS_COSM[i % len(MOTS_COSM)], fill=(60, 50, 60), font=demi(17))
        elif i < 128:
            d.rectangle([x, y, x + 127, y + 127], fill=(25, 25, 30) if i % 2 == 0 else (240, 240, 245))
            fg = (240, 240, 245) if i % 2 == 0 else (25, 25, 30)
            d.rounded_rectangle([x + 30, y + 16, x + 98, y + 80], radius=10, outline=(80, 200, 255), width=4)
            d.text((x + 10, y + 92), MOTS_ELEC[i % len(MOTS_ELEC)], fill=fg, font=gras(16))
        elif i < 144:
            # des dos de livres (le titre couché, des filets dorés)
            d.rectangle([x, y, x + 127, y + 127], fill=fond)
            d.rectangle([x, y + 10, x + 127, y + 16], fill=(230, 190, 90))
            d.rectangle([x, y + 110, x + 127, y + 116], fill=(230, 190, 90))
            tit = Image.new("RGBA", (110, 40), (0, 0, 0, 0))
            ImageDraw.Draw(tit).text((4, 6), ["LE VOYAGE", "NÉON", "LA BAIE", "KUMO", "LES CARPES", "TOME 12", "POÈMES", "LA TOUR"][i % 8], fill=(255, 250, 235), font=serif(18))
            tit = tit.rotate(90, expand=True)
            img.paste(tit, (x + 44, y + 14), tit)
        elif i < 160:
            # les planchettes du menu des nouilles : le bois, le nom du plat, le prix
            bois = (196, 152, 98) if i % 2 == 0 else (184, 140, 88)
            d.rectangle([x, y, x + 127, y + 127], fill=bois)
            for k in range(8):
                d.line([(x + 10 + k * 15, y), (x + 14 + k * 15, y + 127)], fill=tuple(c - 14 for c in bois), width=2)
            p = PLATS[i - 144]
            d.text((x + 8, y + 12), p[0], fill=(40, 24, 14), font=serif(22 if len(p[0]) < 8 else 17))
            d.text((x + 40, y + 70), p[1], fill=(170, 30, 20), font=gras(36))
        elif i < 176:
            d.rectangle([x, y, x + 127, y + 127], fill=(20, 20, 26))
            d.rectangle([x, y, x + 127, y + 30], fill=fond)
            d.polygon([(x + 30, y + 110), (x + 64, y + 44), (x + 98, y + 110)], fill=acc)
            d.text((x + 8, y + 6), ["DRAGON", "KART", "CARPE", "PIXEL", "ROBO", "NINJA"][i % 6], fill=(255, 255, 255), font=gras(17))
        elif i < 192:
            d.rectangle([x, y, x + 127, y + 127], fill=(250, 246, 232))
            d.ellipse([x + 14, y + 14, x + 114, y + 114], fill=fond)
            d.text((x + 26, y + 50), MOTS_EPI[i % len(MOTS_EPI)][:6], fill=(255, 255, 255), font=gras(19))
        elif i < 208:
            d.rectangle([x, y, x + 127, y + 127], fill=(60, 110, 60) if i % 2 == 0 else (120, 70, 40))
            d.rectangle([x + 10, y + 10, x + 117, y + 117], outline=(230, 200, 120), width=3)
            d.text((x + 30, y + 46), "THÉ", fill=(240, 220, 160), font=serif(30))
        elif i < 224:
            # des couvertures (magazines, mangas) : une grande image, un titre
            d.rectangle([x, y, x + 127, y + 127], fill=fond)
            d.rectangle([x + 8, y + 30, x + 119, y + 119], fill=tuple(int(c * 0.6 + 100) for c in acc))
            d.ellipse([x + 40, y + 46, x + 86, y + 92], fill=(250, 220, 190))
            d.rectangle([x + 34, y + 92, x + 92, y + 119], fill=acc)
            d.text((x + 8, y + 4), ["NÉO MAG", "CUISINE", "MANGA", "ROBOTS", "MODE", "VOYAGE"][i % 6], fill=(255, 255, 255), font=gras(20))
        elif i < 240:
            d.rectangle([x, y, x + 127, y + 127], fill=(240, 236, 220))
            for k in range(4):
                fx = x + 30 + (k % 2) * 60
                fy = y + 30 + (k // 2) * 46
                for j in range(6):
                    a = j * math.pi / 3
                    d.ellipse([fx + math.cos(a) * 14 - 9, fy + math.sin(a) * 14 - 9, fx + math.cos(a) * 14 + 9, fy + math.sin(a) * 14 + 9], fill=fond)
                d.ellipse([fx - 7, fy - 7, fx + 7, fy + 7], fill=(250, 200, 40))
            d.text((x + 8, y + 104), "GRAINES", fill=(60, 80, 50), font=gras(14))
        else:
            d.rectangle([x, y, x + 127, y + 127], fill=(245, 245, 240))
            d.text((x + 10, y + 30), ["VIS M4", "ÉCROUS", "RESSORTS", "PUCES", "FUSIBLES", "DIODES", "ROUAGES", "CÂBLES", "N° 1", "N° 2", "N° 3", "N° 4", "N° 5", "N° 6", "N° 7", "N° 8"][i - 240], fill=(30, 30, 40), font=gras(20))
            d.rectangle([x, y + 80, x + 127, y + 127], fill=fond)
    img.save(OUT / "etiquettes.png", optimize=True)


# =================================================================== les affiches et les menus

def cadre(d, r, fond, bord=None, rayon=18):
    d.rounded_rectangle(r, radius=rayon, fill=fond, outline=bord, width=6 if bord else 0)


def affiches():
    img = Image.new("RGB", (2048, 2048), (40, 40, 44))
    d = ImageDraw.Draw(img)
    rnd_ardoise = random.Random(1784)
    # (0, 0, 1024, 680) : des affiches du konbini, de la salle de jeux, du cybercafé
    cadre(d, [0, 0, 500, 330], (250, 90, 40))
    d.text((30, 30), "ONIGIRI", fill=(255, 255, 255), font=gras(70))
    d.text((30, 120), "2 achetés,\nle 3e offert !", fill=(255, 245, 210), font=demi(44))
    d.polygon([(380, 250), (460, 110), (300, 110)], fill=(250, 250, 245))
    cadre(d, [512, 0, 1012, 330], (20, 20, 30))
    d.text((540, 30), "TOURNOI", fill=(120, 230, 255), font=gras(66))
    d.text((540, 120), "Dimanche, 18 h\nRecord à battre :\nTURBO — 51 200", fill=(255, 220, 90), font=demi(38))
    cadre(d, [0, 340, 500, 670], (10, 20, 40))
    d.text((30, 370), "RÉSEAU 24/24", fill=(80, 170, 255), font=gras(52))
    d.text((30, 450), "1 heure ......... 3 p.\nNuit entière .. 12 p.\nBoissons au\ndistributeur", fill=(220, 230, 255), font=normal(36))
    cadre(d, [512, 340, 1012, 670], (240, 235, 220))
    d.text((540, 370), "LE NÉON DE MON CŒUR", fill=(200, 40, 120), font=gras(36))
    d.text((540, 430), "Les chansons les plus\nchantées cette semaine :\n1. Le Néon de mon cœur\n2. La Pluie sur les Hauts\n3. Le Robot amoureux", fill=(50, 40, 60), font=normal(30))
    # (1024, 0, 2048, 680) : les menus lumineux du bubble tea (y 0) et du bar à jus (y 340)
    for k, (titre, lignes, fond, enc) in enumerate([
            ("THÉ AU LAIT", ["Classique ...... 6", "Taro ............. 6", "Matcha ......... 7", "Fraise .......... 7"], (255, 225, 235), (220, 40, 110)),
            ("THÉS DE FRUITS", ["Mangue ......... 6", "Pêche ............ 6", "Litchi ............ 7", "+ perles ......... 1"], (225, 250, 240), (30, 150, 110)),
            ("JUS PRESSÉS", ["Mangue ......... 5", "Orange .......... 4", "Pomme ........... 4", "Ananas .......... 5"], (255, 245, 200), (240, 120, 20)),
            ("SMOOTHIES", ["Kiwi-banane .. 6", "Fruits rouges . 6", "Coco ............. 7", "Vert détox ..... 7"], (230, 250, 210), (60, 150, 40))]):
        x0 = 1024 + (k % 2) * 512
        y0 = (k // 2) * 340
        cadre(d, [x0, y0, x0 + 500, y0 + 330], fond, enc)
        d.text((x0 + 26, y0 + 20), titre, fill=enc, font=gras(44))
        for j, ln in enumerate(lignes):
            d.text((x0 + 30, y0 + 96 + j * 52), ln, fill=(60, 50, 50), font=demi(36))
            d.ellipse([x0 + 440, y0 + 104 + j * 52, x0 + 470, y0 + 134 + j * 52], fill=enc)
    # (0, 680, 1024, 1020) : quatre annonces d'agence (250 × 340)
    for k in range(4):
        x0 = k * 256
        cadre(d, [x0, 680, x0 + 250, 1020], (250, 250, 248), rayon=6)
        ciel = [(150, 200, 240), (250, 190, 150), (180, 220, 200), (200, 190, 240)][k]
        d.rectangle([x0 + 12, 692, x0 + 238, 860], fill=ciel)
        if k % 2 == 0:
            for j in range(4):
                h = 60 + (j * 37) % 90
                d.rectangle([x0 + 24 + j * 52, 860 - h, x0 + 64 + j * 52, 860], fill=(90, 100, 120))
                for w in range(int(h / 18)):
                    d.rectangle([x0 + 30 + j * 52, 850 - h + 8 + w * 18, x0 + 40 + j * 52, 858 - h + 8 + w * 18], fill=(250, 230, 150))
        else:
            d.ellipse([x0 + 150, 700, x0 + 220, 770], fill=(250, 230, 120))
            d.polygon([(x0 + 12, 860), (x0 + 120, 760), (x0 + 238, 860)], fill=(80, 140, 90))
        d.text((x0 + 14, 870), ["STUDIO 140e", "VOYAGE", "LOFT", "ÎLES"][k], fill=(30, 40, 60), font=gras(30))
        d.text((x0 + 14, 912), ["Vue sur la baie", "Tout compris", "Ancien atelier", "Dès 99 pièces"][k], fill=(90, 100, 110), font=normal(24))
        d.text((x0 + 14, 960), ["950 p./mois", "7 jours", "1 200 p.", "Promo !"][k], fill=(200, 40, 60), font=gras(30))
    # (1024, 680, 2048, 1020) : quatre planches de dessins du tatoueur (250 × 300)
    for k in range(4):
        x0 = 1024 + k * 256
        cadre(d, [x0, 680, x0 + 250, 980], (236, 230, 214), rayon=4)
        if k == 0:
            for j in range(9):
                a = j * 0.7
                d.ellipse([x0 + 60 + j * 14, 760 + math.sin(a) * 30, x0 + 100 + j * 14, 800 + math.sin(a) * 30], fill=(60, 140, 70), outline=(20, 20, 20), width=3)
            d.ellipse([x0 + 170, 740, x0 + 220, 790], fill=(60, 140, 70), outline=(20, 20, 20), width=4)
        elif k == 1:
            d.ellipse([x0 + 60, 740, x0 + 200, 840], fill=(240, 120, 40), outline=(20, 20, 20), width=5)
            d.polygon([(x0 + 60, 790), (x0 + 20, 750), (x0 + 20, 830)], fill=(240, 120, 40), outline=(20, 20, 20))
        elif k == 2:
            for j in range(5):
                a = j * 2 * math.pi / 5
                d.ellipse([x0 + 125 + math.cos(a) * 45 - 32, 810 + math.sin(a) * 45 - 32, x0 + 125 + math.cos(a) * 45 + 32, 810 + math.sin(a) * 45 + 32], fill=(250, 170, 200), outline=(20, 20, 20), width=3)
            d.ellipse([x0 + 110, 795, x0 + 140, 825], fill=(250, 220, 90))
        else:
            d.ellipse([x0 + 60, 760, x0 + 190, 880], fill=(50, 50, 55), outline=(20, 20, 20), width=4)
            d.polygon([(x0 + 70, 780), (x0 + 90, 720), (x0 + 110, 770)], fill=(50, 50, 55))
            d.polygon([(x0 + 140, 770), (x0 + 160, 720), (x0 + 180, 780)], fill=(50, 50, 55))
        d.text((x0 + 16, 930), ["DRAGON", "CARPE", "SAKURA", "CHAT"][k], fill=(30, 30, 30), font=gras(30))
    # (0, 1024, 512, 1364) : les consignes de la laverie
    cadre(d, [0, 1024, 512, 1364], (230, 245, 255), (30, 110, 200))
    d.text((24, 1040), "MODE D'EMPLOI", fill=(30, 110, 200), font=gras(44))
    d.text((30, 1110), "1. Le linge dans le hublot\n2. Une dosette de lessive\n3. Cinq pièces dans la fente\n4. Patience… (pas de\n    chaussettes dans le 3)", fill=(30, 50, 80), font=demi(32))
    # (512, 1024, 812, 1444) : l'affiche de la pharmacie
    cadre(d, [512, 1024, 812, 1444], (245, 252, 248), (30, 150, 90))
    d.rectangle([622, 1050, 702, 1210], fill=(30, 170, 90))
    d.rectangle([582, 1090, 742, 1170], fill=(30, 170, 90))
    d.text((540, 1240), "Buvez de l'eau,\ndormez bien,\nmangez des fruits.", fill=(30, 80, 60), font=demi(30))
    # (0, 1400, 600, 1860) : l'ardoise du café
    cadre(d, [0, 1400, 600, 1860], (34, 40, 36), (140, 100, 60), rayon=8)
    d.text((40, 1420), "AU MENU", fill=(245, 245, 235), font=serif(64))
    for j, ln in enumerate(["Expresso ............ 3", "Café latte .......... 5", "Thé matcha ........ 5", "Chocolat ............ 4", "Gâteau au thé vert . 6", "Pain au melon ...... 4"]):
        d.text((50, 1520 + j * 52), ln, fill=(235, 235, 225), font=police("Lora-Italic.ttf", 34))
    # (1024, 1024, 1424, 1584) : l'affiche du karaoké
    cadre(d, [1024, 1024, 1424, 1584], (40, 10, 50), (240, 80, 200))
    d.text((1050, 1050), "KARAOKÉ", fill=(255, 120, 220), font=gras(64))
    d.ellipse([1144, 1150, 1304, 1310], fill=(250, 210, 90))
    d.rectangle([1210, 1300, 1238, 1430], fill=(200, 200, 210))
    d.text((1050, 1460), "La cabine : 6 pièces\nla chanson", fill=(240, 220, 255), font=demi(34))
    # (1430, 1024, 1730, 1444) : les tarifs du coiffeur
    cadre(d, [1430, 1024, 1730, 1444], (252, 246, 246), (40, 40, 50))
    d.text((1452, 1040), "TARIFS", fill=(40, 40, 50), font=gras(48))
    for j, ln in enumerate(["Coupe ........ 8", "Shampoing .. 3", "Brushing .... 5", "Couleur ...... 12", "Barbe ......... 4"]):
        d.text((1456, 1120 + j * 56), ln, fill=(70, 60, 60), font=demi(30))
    # (0, 1880, 1000, 2040) : les couleurs des assiettes de sushis
    cadre(d, [0, 1880, 1000, 2040], (250, 246, 236), rayon=8)
    for j, (c, prix) in enumerate([((250, 250, 250), "2"), ((220, 40, 40), "3"), ((240, 190, 40), "4"), ((40, 100, 210), "5"), ((30, 30, 30), "7")]):
        d.ellipse([30 + j * 195, 1900, 130 + j * 195, 2000], fill=c, outline=(60, 60, 60), width=3)
        d.text((140 + j * 195, 1920), prix, fill=(40, 30, 30), font=gras(56))
    # (1024, 1600, 2024, 1760) : le bandeau de la poissonnerie
    cadre(d, [1024, 1600, 2024, 1760], (30, 70, 140), rayon=8)
    d.text((1060, 1620), "ARRIVAGE DU JOUR", fill=(255, 255, 255), font=gras(56))
    d.text((1060, 1690), "Sardines · Maquereaux · Dorades", fill=(200, 230, 255), font=demi(36))
    # (1024, 1784, 2018, 1894) : les ardoises de l'étal (140 × 110 chacune, dans l'ordre des espèces de
    # boutiques_metiers_v250._etal_poissons), écrites à la craie
    for j, (nom, sous) in enumerate([("DORADE", "de la Baie"), ("MAQUEREAU", "de ligne"), ("SARDINES", "du Quai"), ("ROUGET", "de roche"),
                                     ("BAR", "de ligne"), ("SAUMON", "en pavés"), ("CREVETTES", "roses")]):
        x0 = 1024 + j * 142
        d.rectangle([x0, 1784, x0 + 139, 1893], fill=(118, 86, 52))
        d.rectangle([x0 + 6, 1790, x0 + 133, 1887], fill=(36, 40, 38))
        for k in range(14):
            d.line([(x0 + 10 + rnd_ardoise.randint(0, 110), 1796 + rnd_ardoise.randint(0, 80)), (x0 + 20 + rnd_ardoise.randint(0, 100), 1796 + rnd_ardoise.randint(0, 80))],
                   fill=(52, 57, 54), width=1)
        f = police("Lora-Italic.ttf", 26 if len(nom) <= 7 else (21 if len(nom) <= 8 else 18))
        w = d.textlength(nom, font=f)
        d.text((x0 + 70 - w / 2, 1800), nom, fill=(240, 240, 232), font=f)
        f2 = police("Lora-Italic.ttf", 19)
        w2 = d.textlength(sous, font=f2)
        d.text((x0 + 70 - w2 / 2, 1846), sous, fill=(220, 222, 214), font=f2)
    img.save(OUT / "affiches.png", optimize=True)


# =================================================================== les matières (carreaux, lattes, faïence)

def carreaux_terre():
    n = 512
    img = Image.new("RGB", (n, n))
    d = ImageDraw.Draw(img)
    rnd = random.Random(7)
    t = 128
    for i in range(4):
        for j in range(4):
            c = (178 + rnd.randint(-14, 14), 96 + rnd.randint(-10, 10), 64 + rnd.randint(-8, 8))
            d.rectangle([i * t + 3, j * t + 3, i * t + t - 3, j * t + t - 3], fill=c)
    d2 = np.asarray(img).astype(np.float32)
    b = bruit(n, 8, 3)[..., None]
    d2 = d2 * (0.88 + 0.2 * b)
    joints = np.zeros((n, n), np.float32)
    for k in range(5):
        joints[:, max(0, k * t - 3):k * t + 3] = 1
        joints[max(0, k * t - 3):k * t + 3, :] = 1
    d2 = d2 * (1 - joints[..., None]) + np.array([150, 140, 130]) * joints[..., None]
    out = Image.fromarray(np.clip(d2, 0, 255).astype(np.uint8))
    out.save(OUT / "carreaux_terre.png")
    relief(Image.fromarray(((1 - joints) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.2)), 3.0).save(OUT / "carreaux_terre_n.png")


def lattes(nom, base, graine):
    n = 512
    rnd = random.Random(graine)
    a = np.zeros((n, n, 3), np.float32)
    w = 32
    h_mask = np.zeros((n, n), np.float32)
    for k in range(n // w):
        c = np.array(base) * (0.85 + 0.25 * rnd.random())
        a[:, k * w:(k + 1) * w] = c
        h_mask[:, k * w + w - 4:(k + 1) * w] = 1
    fil = bruit(n, 4, graine)
    fil = np.repeat(fil[:, :1], n, axis=1) * 0.5 + bruit(n, 32, graine + 1) * 0.5
    a = a * (0.82 + 0.3 * fil[..., None])
    a = a * (1 - 0.6 * h_mask[..., None])
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(OUT / f"{nom}.png")
    relief(Image.fromarray(((1 - h_mask) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.0)), 3.0).save(OUT / f"{nom}_n.png")


def terrazzo():
    n = 512
    img = Image.new("RGB", (n, n), (232, 228, 220))
    d = ImageDraw.Draw(img)
    rnd = random.Random(11)
    cols = [(200, 90, 80), (240, 180, 80), (90, 150, 140), (60, 60, 70), (250, 250, 245), (180, 170, 160), (230, 140, 160)]
    for k in range(900):
        x, y = rnd.randrange(n), rnd.randrange(n)
        r = rnd.choice([2, 3, 3, 4, 5, 7, 9])
        pts = [(x + math.cos(a) * r * (0.6 + rnd.random() * 0.6), y + math.sin(a) * r * (0.6 + rnd.random() * 0.6)) for a in [j * 2 * math.pi / 6 for j in range(6)]]
        d.polygon(pts, fill=rnd.choice(cols))
    img.save(OUT / "terrazzo.png")


def faience():
    n = 512
    a = np.full((n, n, 3), 242.0, np.float32)
    mask = np.zeros((n, n), np.float32)
    th, tw = 64, 128
    for j in range(n // th):
        dec = (tw // 2) if j % 2 else 0
        mask[j * th:j * th + 4, :] = 1
        for i in range(-1, n // tw + 1):
            x = i * tw + dec
            if 0 <= x < n:
                mask[j * th:(j + 1) * th, max(0, x - 2):x + 2] = 1
    a = a * (0.95 + 0.08 * bruit(n, 64, 5)[..., None])
    a = a * (1 - mask[..., None]) + np.array([170, 172, 175]) * mask[..., None]
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(OUT / "faience_metro.png")
    relief(Image.fromarray(((1 - mask) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.5)), 4.0).save(OUT / "faience_metro_n.png")


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    etiquettes()
    affiches()
    carreaux_terre()
    lattes("lattes_sombres", (92, 58, 36), 1)
    lattes("lattes_claires", (210, 178, 132), 2)
    terrazzo()
    faience()
    print("V250 : les images des boutiques, dedans")
