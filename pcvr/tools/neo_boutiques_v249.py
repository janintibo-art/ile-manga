"""V249 : les enseignes des boutiques de Néopolis (dessinées ici, versées au domaine public, CC0 1.0).

  textures/neo/boutiques_v249.png   2048 x 4096, une seule image pour toutes les boutiques :
      - jusqu'à 120 noms (deux colonnes de 60 cases de 1024 x 64), écrits en blanc ;
      - 32 pictogrammes (deux rangées de 16 cases de 128 x 128), en bas de l'image.
    Les canaux : R le tracé net (les lettres, le pictogramme), G sa lueur (le même tracé, flouté : le halo
    d'un néon), A le plus grand des deux. Le jeu choisit la couleur et la manière (néon, lettres peintes,
    caisson lumineux) : voir shaders/enseigne_v249.gdshader.
  scripts/neo/boutiques_atlas_v249.gd  où est chaque nom (sa case, la largeur de ses lettres) et chaque
      pictogramme dans l'image.

Toutes les marques sont inventées. Les polices (Inter, Lora : SIL OFL ; DejaVu : libre) servent à
dessiner ; seule l'image est livrée.
Lancement (depuis la racine du dépôt) :
    python3 -B pcvr/tools/neo_boutiques_v249.py
"""
from pathlib import Path
import math

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "www" / "assets" / "textures" / "neo" / "boutiques_v249.png"
GD = ROOT / "pcvr" / "scripts" / "neo" / "boutiques_atlas_v249.gd"
INTER = Path("/usr/share/fonts/opentype/inter")
FONTS = ROOT / "www" / "assets" / "fonts"
DEJAVU = Path("/usr/share/fonts/truetype/dejavu")

POLICES = {
    "moderne": INTER / "Inter-Black.otf",
    "gras": INTER / "Inter-ExtraBold.otf",
    "fin": INTER / "Inter-Light.otf",
    "large": INTER / "InterDisplay-Black.otf",
    "serif": FONTS / "Lora-Bold.ttf",
    "italique": FONTS / "Lora-BoldItalic.ttf",
    "classique": DEJAVU / "DejaVuSerif-Bold.ttf",
    "etroit": DEJAVU / "DejaVuSansCondensed-Bold.ttf",
}

## Les noms, et la police de chacun (dans l'ordre des cases)
NOMS = [
    ("Konbini 24", "moderne"), ("Supérette Lune", "gras"), ("Mini-Marché Néo", "moderne"), ("Épicerie de Nuit", "gras"),
    ("Laverie Bulle", "gras"), ("Lavomatic Mousse", "etroit"), ("Lave-Linge Express", "moderne"), ("Laverie du Canal", "gras"),
    ("Ramen Kaze", "large"), ("Ichiban Ramen", "moderne"), ("Nouilles Tonkotsu", "etroit"), ("Ramen Yokocho", "large"), ("Le Bol de Minuit", "serif"),
    ("Fleurs de Néon", "italique"), ("Le Jardin Suspendu", "serif"), ("Pétales & Pixels", "italique"),
    ("Pharmacie du Quai", "gras"), ("Pharmacie Néo", "gras"), ("Pharmacie des Hauts", "gras"), ("Pharmacie Lotus", "gras"),
    ("Holo-Tech", "large"), ("Puces & Circuits", "moderne"), ("Implants Kobayashi", "etroit"), ("Électro Sakura", "large"), ("Robo-Pièces", "moderne"),
    ("Maison Sora", "fin"), ("Atelier Kimono", "italique"), ("Néo-Couture", "fin"), ("Kaze Mode", "fin"), ("Studio Haru", "fin"),
    ("Café Nuage", "italique"), ("Café Pixel", "moderne"), ("Le Grain de Riz", "serif"), ("Café des Lanternes", "italique"), ("Kissa Hoshi", "serif"),
    ("Boulangerie Lune", "classique"), ("Pain d'Or", "italique"), ("Fournil Néon", "classique"),
    ("Bulles & Perles", "gras"), ("Thé Pop", "large"), ("Tapioca Club", "gras"),
    ("Manga Mania", "large"), ("Les Mille Pages", "serif"), ("Bouquinerie Kumo", "classique"),
    ("Encre Holo", "large"), ("Tatouages Ryu", "etroit"), ("Aiguille d'Or", "italique"),
    ("Réparations Robots", "etroit"), ("Atelier Boulon", "moderne"), ("Docteur Circuit", "moderne"), ("Rouages & Fils", "classique"),
    ("Épicerie Tanaka", "gras"), ("Primeur du Port", "classique"), ("Marché Haruki", "gras"), ("Fruits du Soleil", "italique"),
    ("Salle Pixel", "large"), ("Jeux Néo-Rétro", "moderne"), ("Bip-Bip Arcade", "large"),
    ("Karaoké Étoile", "italique"), ("Chante-Chante", "large"), ("Micro d'Argent", "italique"),
    ("Sushi Maru", "large"), ("Sushi Tournant", "gras"), ("Maki & Co", "large"),
    ("Agence Orbite", "fin"), ("Néo-Immobilier", "fin"), ("Assurances Prisme", "fin"), ("Voyages Comète", "fin"),
    ("Ciseaux d'Argent", "italique"), ("Coiffure Comète", "serif"), ("Salon Mirai", "fin"),
    ("Jus Néon", "large"), ("Bar à Jus Mangue", "gras"), ("Smoothie Kiwi", "large"),
    ("Poissonnerie du Quai", "classique"), ("La Criée", "serif"), ("Marée Fraîche", "classique"),
    ("Cybercafé Data", "moderne"), ("Le Terminal", "etroit"), ("Réseau 404", "large"),
    ("Raviolis Mama Li", "gras"), ("Dumplings Lotus", "italique"), ("Gyoza Hana", "large"),
    ("Horlogerie Tic-Tac", "classique"), ("Bijoux Lune", "fin"), ("Perles de Jade", "italique"),
    ("À LOUER", "moderne"), ("Quincaillerie", "classique"), ("Mercerie", "classique"), ("Vidéo-Club", "large"),
]
assert len(NOMS) <= 120, len(NOMS)

ICONES = ["24", "machine", "bol", "fleur", "croix", "puce", "cintre", "tasse", "croissant", "gobelet", "livre",
          "encre", "cle", "pomme", "manette", "micro", "sushi", "maison", "ciseaux", "agrume", "poisson", "ecran",
          "ravioli", "diamant", "ouvert", "etoile"]
assert len(ICONES) <= 32

W = 2048
H = 4096
LIGNES = 60                            # les lignes de noms (deux par ligne) ; les pictogrammes dessous
CW, CH = 1024, 64
IC = 128


def police(nom: str, taille: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(POLICES[nom]), taille)


def nom_case(texte: str, pol: str) -> tuple[Image.Image, float]:
    """Le nom, en blanc sur fond noir, dans une case de 1024 x 64 (dessiné en double puis réduit)."""
    s = 2
    img = Image.new("L", (CW * s, CH * s), 0)
    d = ImageDraw.Draw(img)
    taille = 48 * s
    while True:
        f = police(pol, taille)
        x0, y0, x1, y1 = d.textbbox((0, 0), texte, font=f)
        if x1 - x0 <= (CW - 40) * s and y1 - y0 <= (CH - 14) * s:
            break
        taille -= 2
    largeur = x1 - x0
    hauteur = y1 - y0
    ox = (CW * s - largeur) // 2 - x0
    oy = (CH * s - hauteur) // 2 - y0
    d.text((ox, oy), texte, font=f, fill=255)
    img = img.resize((CW, CH), Image.LANCZOS)
    # la part de la case qu'occupent les lettres (avec un peu de marge pour la lueur)
    return img, min(1.0, (largeur / s + 28) / CW)


def icone(nom: str) -> Image.Image:
    """Un pictogramme blanc sur fond noir, 128 x 128 (dessiné à 512 puis réduit)."""
    s = 4
    n = IC * s
    img = Image.new("L", (n, n), 0)
    d = ImageDraw.Draw(img)
    c = n / 2
    lw = int(9 * s)

    def cercle(cx, cy, r, plein=False, ep=lw):
        if plein:
            d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=255)
        else:
            d.ellipse((cx - r, cy - r, cx + r, cy + r), outline=255, width=ep)

    def texte(t, pol="moderne", taille=60):
        f = police(pol, taille * s)
        x0, y0, x1, y1 = d.textbbox((0, 0), t, font=f)
        d.text((c - (x1 - x0) / 2 - x0, c - (y1 - y0) / 2 - y0), t, font=f, fill=255)

    if nom == "24":
        cercle(c, c, 52 * s)
        texte("24", "large", 54)
    elif nom == "ouvert":
        d.rounded_rectangle((8 * s, 34 * s, 120 * s, 94 * s), radius=14 * s, outline=255, width=lw)
        texte("OUVERT", "large", 25)
    elif nom == "machine":
        d.rounded_rectangle((18 * s, 10 * s, 110 * s, 118 * s), radius=10 * s, outline=255, width=lw)
        d.line((18 * s, 34 * s, 110 * s, 34 * s), fill=255, width=lw // 2)
        cercle(c, 76 * s, 30 * s)
        cercle(c, 76 * s, 16 * s, ep=lw // 2)
        cercle(34 * s, 22 * s, 5 * s, True)
    elif nom == "bol":
        d.chord((14 * s, 30 * s, 114 * s, 120 * s), 0, 180, fill=255)
        d.line((30 * s, 12 * s, 96 * s, 64 * s), fill=255, width=lw // 2 + s * 2)
        d.line((48 * s, 6 * s, 104 * s, 58 * s), fill=255, width=lw // 2 + s * 2)
        for k in range(3):
            x = (38 + 22 * k) * s
            d.arc((x - 8 * s, 30 * s, x + 8 * s, 56 * s), 90, 270, fill=255, width=lw // 2)
    elif nom == "fleur":
        cy = 50 * s
        for k in range(6):
            a = k * math.tau / 6 - math.pi / 2
            px, py = c + math.cos(a) * 26 * s, cy + math.sin(a) * 26 * s
            d.ellipse((px - 15 * s, py - 15 * s, px + 15 * s, py + 15 * s), fill=255)
        cercle(c, cy, 15 * s, True)
        d.ellipse((c - 9 * s, cy - 9 * s, c + 9 * s, cy + 9 * s), fill=0)
        d.line((c, 84 * s, c, 124 * s), fill=255, width=lw)
        d.pieslice((c, 86 * s, c + 40 * s, 126 * s), 180, 270, fill=255)
    elif nom == "croix":
        e = 22 * s
        d.rectangle((c - e, 12 * s, c + e, 116 * s), fill=255)
        d.rectangle((12 * s, c - e, 116 * s, c + e), fill=255)
    elif nom == "puce":
        d.rectangle((30 * s, 30 * s, 98 * s, 98 * s), outline=255, width=lw)
        d.rectangle((48 * s, 48 * s, 80 * s, 80 * s), fill=255)
        for k in range(4):
            t = (38 + 17 * k) * s
            for a, b2 in ((t, 8 * s), (t, 104 * s)):
                d.line((a, b2, a, b2 + 16 * s), fill=255, width=lw // 2 + s)
            for a, b2 in ((8 * s, t), (104 * s, t)):
                d.line((a, b2, a + 16 * s, b2), fill=255, width=lw // 2 + s)
    elif nom == "cintre":
        d.arc((50 * s, 8 * s, 78 * s, 36 * s), 180, 90, fill=255, width=lw // 2 + s * 2)
        d.line((c, 36 * s, c, 46 * s), fill=255, width=lw // 2 + s * 2)
        d.line((c, 46 * s, 10 * s, 96 * s), fill=255, width=lw)
        d.line((c, 46 * s, 118 * s, 96 * s), fill=255, width=lw)
        d.line((10 * s, 96 * s, 118 * s, 96 * s), fill=255, width=lw)
    elif nom == "tasse":
        d.rounded_rectangle((18 * s, 52 * s, 88 * s, 116 * s), radius=16 * s, fill=255)
        d.arc((78 * s, 60 * s, 114 * s, 96 * s), 270, 90, fill=255, width=lw)
        for k in range(3):
            x = (34 + 18 * k) * s
            d.arc((x - 7 * s, 10 * s, x + 7 * s, 44 * s), 90, 270, fill=255, width=lw // 2)
    elif nom == "croissant":
        d.pieslice((10 * s, 20 * s, 118 * s, 128 * s), 200, 340, fill=255)
        d.pieslice((30 * s, 50 * s, 98 * s, 118 * s), 200, 340, fill=0)
        for k in range(3):
            x = (40 + 24 * k) * s
            d.line((x, 34 * s, x - 6 * s, 56 * s), fill=0, width=lw // 2)
    elif nom == "gobelet":
        d.polygon([(28 * s, 40 * s), (100 * s, 40 * s), (90 * s, 122 * s), (38 * s, 122 * s)], fill=255)
        d.line((70 * s, 40 * s, 88 * s, 4 * s), fill=255, width=lw)
        for x, y in ((50, 100), (64, 108), (78, 98), (58, 86), (74, 84)):
            cercle(x * s, y * s, 6 * s, True)
        for x, y in ((50, 100), (64, 108), (78, 98), (58, 86), (74, 84)):
            d.ellipse((x * s - 3 * s, y * s - 3 * s, x * s + 3 * s, y * s + 3 * s), fill=0)
    elif nom == "livre":
        d.polygon([(c, 34 * s), (8 * s, 22 * s), (8 * s, 104 * s), (c, 116 * s)], outline=255, width=lw)
        d.polygon([(c, 34 * s), (120 * s, 22 * s), (120 * s, 104 * s), (c, 116 * s)], outline=255, width=lw)
        for k in range(3):
            y = (50 + 16 * k) * s
            d.line((22 * s, y - 4 * s, 52 * s, y + 2 * s), fill=255, width=lw // 3)
            d.line((76 * s, y + 2 * s, 106 * s, y - 4 * s), fill=255, width=lw // 3)
    elif nom == "encre":
        d.polygon([(c, 6 * s), (30 * s, 74 * s), (98 * s, 74 * s)], fill=255)
        cercle(c, 80 * s, 36 * s, True)
    elif nom == "cle":
        d.line((24 * s, 104 * s, 84 * s, 44 * s), fill=255, width=lw + 6 * s)
        cercle(90 * s, 38 * s, 26 * s, True)
        d.polygon([(90 * s, 38 * s), (124 * s, 8 * s), (124 * s, 40 * s)], fill=0)
        cercle(24 * s, 104 * s, 12 * s, True)
    elif nom == "pomme":
        cercle(46 * s, 74 * s, 38 * s, True)
        cercle(82 * s, 74 * s, 38 * s, True)
        d.line((c, 36 * s, 70 * s, 10 * s), fill=255, width=lw)
        d.ellipse((70 * s, 12 * s, 108 * s, 30 * s), fill=255)
    elif nom == "manette":
        d.rounded_rectangle((8 * s, 40 * s, 120 * s, 100 * s), radius=28 * s, fill=255)
        d.rectangle((26 * s, 64 * s, 50 * s, 74 * s), fill=0)
        d.rectangle((33 * s, 57 * s, 43 * s, 81 * s), fill=0)
        cercle(88 * s, 62 * s, 7 * s, True)
        d.ellipse((81 * s, 55 * s, 95 * s, 69 * s), fill=0)
        d.ellipse((95 * s, 69 * s, 109 * s, 83 * s), fill=0)
    elif nom == "micro":
        d.rounded_rectangle((44 * s, 6 * s, 84 * s, 78 * s), radius=20 * s, fill=255)
        d.arc((28 * s, 40 * s, 100 * s, 100 * s), 0, 180, fill=255, width=lw)
        d.line((c, 100 * s, c, 122 * s), fill=255, width=lw)
        d.line((40 * s, 122 * s, 88 * s, 122 * s), fill=255, width=lw)
    elif nom == "sushi":
        # un nigiri : le riz, la tranche de poisson (ses rayures), vu de côté
        d.rounded_rectangle((14 * s, 66 * s, 114 * s, 112 * s), radius=20 * s, outline=255, width=lw)
        d.chord((6 * s, 24 * s, 122 * s, 104 * s), 180, 360, fill=255)
        for k in range(4):
            x = (30 + 22 * k) * s
            d.line((x, 36 * s, x - 10 * s, 62 * s), fill=0, width=lw // 2)
    elif nom == "maison":
        d.polygon([(c, 10 * s), (8 * s, 60 * s), (120 * s, 60 * s)], fill=255)
        d.rectangle((24 * s, 60 * s, 104 * s, 118 * s), fill=255)
        d.rectangle((54 * s, 82 * s, 74 * s, 118 * s), fill=0)
    elif nom == "ciseaux":
        cercle(30 * s, 96 * s, 18 * s)
        cercle(98 * s, 96 * s, 18 * s)
        d.line((40 * s, 82 * s, 104 * s, 8 * s), fill=255, width=lw)
        d.line((88 * s, 82 * s, 24 * s, 8 * s), fill=255, width=lw)
    elif nom == "agrume":
        cercle(c, c, 54 * s)
        for k in range(8):
            a = k * math.tau / 8
            d.line((c, c, c + math.cos(a) * 46 * s, c + math.sin(a) * 46 * s), fill=255, width=lw // 2)
        cercle(c, c, 8 * s, True)
    elif nom == "poisson":
        d.ellipse((10 * s, 34 * s, 96 * s, 94 * s), fill=255)
        d.polygon([(86 * s, 64 * s), (122 * s, 32 * s), (122 * s, 96 * s)], fill=255)
        cercle(32 * s, 58 * s, 6 * s, True)
        d.ellipse((26 * s, 52 * s, 38 * s, 64 * s), fill=0)
    elif nom == "ecran":
        d.rounded_rectangle((8 * s, 14 * s, 120 * s, 90 * s), radius=8 * s, outline=255, width=lw)
        d.line((c, 90 * s, c, 110 * s), fill=255, width=lw)
        d.line((32 * s, 114 * s, 96 * s, 114 * s), fill=255, width=lw)
        d.line((30 * s, 64 * s, 52 * s, 40 * s), fill=255, width=lw // 2)
        d.line((52 * s, 40 * s, 70 * s, 58 * s), fill=255, width=lw // 2)
        d.line((70 * s, 58 * s, 98 * s, 30 * s), fill=255, width=lw // 2)
    elif nom == "ravioli":
        d.chord((10 * s, 30 * s, 118 * s, 138 * s), 180, 360, fill=255)
        for k in range(5):
            x = (28 + 18 * k) * s
            d.line((x, 40 * s, x + 4 * s, 66 * s), fill=0, width=lw // 2)
    elif nom == "diamant":
        d.polygon([(28 * s, 22 * s), (100 * s, 22 * s), (122 * s, 50 * s), (c, 118 * s), (6 * s, 50 * s)], outline=255, width=lw)
        d.line((6 * s, 50 * s, 122 * s, 50 * s), fill=255, width=lw // 2)
        d.line((44 * s, 50 * s, c, 118 * s), fill=255, width=lw // 2)
        d.line((84 * s, 50 * s, c, 118 * s), fill=255, width=lw // 2)
    elif nom == "etoile":
        pts = []
        for k in range(10):
            a = k * math.tau / 10 - math.pi / 2
            r = (56 if k % 2 == 0 else 24) * s
            pts.append((c + math.cos(a) * r, c + 4 * s + math.sin(a) * r))
        d.polygon(pts, fill=255)
    return img.resize((IC, IC), Image.LANCZOS)


def main() -> None:
    coeur = Image.new("L", (W, H), 0)
    table_noms = []
    for i, (texte, pol) in enumerate(NOMS):
        col, lig = i % 2, i // 2
        img, part = nom_case(texte, pol)
        coeur.paste(img, (col * CW, lig * CH))
        table_noms.append((texte, i, part))
    y_ic = LIGNES * CH
    table_icones = []
    for k, nom in enumerate(ICONES):
        x = (k % 16) * IC
        y = y_ic + (k // 16) * IC
        coeur.paste(icone(nom), (x, y))
        table_icones.append((nom, k))
    a = np.asarray(coeur, np.float32) / 255.0
    halo = np.asarray(coeur.filter(ImageFilter.GaussianBlur(7)), np.float32) / 255.0
    halo = np.clip(halo * 2.4, 0.0, 1.0)
    rgba = np.zeros((H, W, 4), np.float32)
    rgba[..., 0] = a
    rgba[..., 1] = halo
    rgba[..., 2] = 0.0
    rgba[..., 3] = np.maximum(a, halo)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray((rgba * 255.0 + 0.5).astype(np.uint8), "RGBA").save(OUT, optimize=True)
    lignes = [
        "extends RefCounted",
        "## V249 : où est chaque enseigne dans l'image des boutiques (textures/neo/boutiques_v249.png).",
        "## Écrit par pcvr/tools/neo_boutiques_v249.py : ne pas modifier à la main.",
        "## NOMS : le nom -> [sa case (deux colonnes de 1024 x 64, ligne par ligne), la part de la case",
        "## qu'occupent ses lettres (centrées)] ; ICONES : le pictogramme -> sa case (128 x 128, en bas).",
        "",
        "const IMAGE := \"res://assets/textures/neo/boutiques_v249.png\"",
        "const NOMS := {",
    ]
    for texte, i, part in table_noms:
        lignes.append("\t\"%s\": [%d, %.3f]," % (texte.replace("\"", "\\\""), i, part))
    lignes.append("}")
    lignes.append("const ICONES := {")
    for nom, k in table_icones:
        lignes.append("\t\"%s\": %d," % (nom, k))
    lignes.append("}")
    lignes.append("")
    lignes.append("")
    lignes.append("## Le rectangle d'un nom dans l'image (UV de 0 à 1) : [coin, taille]")
    lignes.append("static func uv_nom(nom: String) -> Rect2:")
    lignes.append("\tvar e: Array = NOMS[nom]")
    lignes.append("\tvar i: int = int(e[0])")
    lignes.append("\tvar part: float = float(e[1])")
    lignes.append("\tvar x0: float = (float(i % 2) + 0.5 - part * 0.5) * 0.5")
    lignes.append("\tvar y0: float = float(int(i / 2.0)) * 64.0 / %d.0" % H)
    lignes.append("\treturn Rect2(x0, y0, part * 0.5, 64.0 / %d.0)" % H)
    lignes.append("")
    lignes.append("")
    lignes.append("## Le rectangle d'un pictogramme dans l'image (UV de 0 à 1)")
    lignes.append("static func uv_icone(nom: String) -> Rect2:")
    lignes.append("\tvar k: int = int(ICONES[nom])")
    lignes.append("\treturn Rect2(float(k %% 16) * 128.0 / 2048.0, (%d.0 + float(int(k / 16.0)) * 128.0) / %d.0, 128.0 / 2048.0, 128.0 / %d.0)" % (LIGNES * CH, H, H))
    lignes.append("")
    lignes.append("")
    lignes.append("## La largeur d'un nom pour une hauteur de lettres donnée (m)")
    lignes.append("static func largeur_nom(nom: String, haut: float) -> float:")
    lignes.append("\treturn float((NOMS[nom] as Array)[1]) * 16.0 * haut")
    lignes.append("")
    GD.write_text("\n".join(lignes), encoding="utf-8")
    print(OUT, GD)


if __name__ == "__main__":
    main()
