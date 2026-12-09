#!/usr/bin/env python3
"""Extension « Lunegarde, la cité des hommes-loups » (Ysmara) : fabrique les images de la ville (une seule
fois ; les PNG sont livrés dans www/assets/textures/ext_lunegarde/).

    python3 pcvr/tools/ext_lunegarde_textures.py

- enseignes_lunegarde.png : 16 enseignes au néon (1024 x 128 chacune, l'une sous l'autre) : des lettres
  lumineuses sur fond noir (le noir ne luit pas), un tube qui fait le tour, un halo.
- banniere_lunegarde.png : la bannière de la Meute : une tête de loup qui hurle devant un croissant de lune,
  sur un drap sombre bordé d'un liseré lumineux.
- affiches_lunegarde.png : quatre affiches collées aux murs (512 x 512 chacune, en carré de deux sur deux).
- ecran_lunegarde.png : ce qu'affichent les écrans de la ville (une grille, des lignes, « LUNEGARDE »).
- (v3) lg_tableau_*.png (six tableaux des maisons), lg_tapis_*.png (trois tapis), lg_pp_lunes.png et
  lg_pp_pattes.png (deux papiers peints).
Tout est à graine fixe : on retrouve toujours les mêmes images. Polices : DejaVu Sans et Lora (www/assets/fonts).
"""
from __future__ import annotations

import math
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ICI = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(ICI, "..", "..", "www", "assets", "textures", "ext_lunegarde")
FONTS = os.path.join(ICI, "..", "..", "www", "assets", "fonts")

ENSEIGNES = [
    ("LE CROC ÉLECTRIQUE", (255, 60, 200)),
    ("FORGE-NÉON", (255, 140, 30)),
    ("PIÈCES & PROTHÈSES", (40, 230, 255)),
    ("HERBES & CIRCUITS", (90, 255, 120)),
    ("LE FOURNIL DE LA LUNE", (255, 215, 90)),
    ("ARCHIVES DU CROC", (190, 120, 255)),
    ("ROUAGES DE LUNE", (255, 190, 60)),
    ("TROTTIS & SKATES", (170, 255, 40)),
    ("CUIRS & NÉONS", (255, 90, 150)),
    ("LE TOILETTEUR", (70, 160, 255)),
    ("LUNEGARDE", (60, 240, 255)),
    ("OUVERT", (255, 50, 60)),
    ("LA RAMPE", (255, 120, 20)),
    ("MARCHÉ DE LA PLEINE LUNE", (255, 230, 80)),
    ("PLACE DE LA LUNE", (200, 220, 255)),
    ("ASCENSEUR", (40, 255, 220)),
]


def police(nom: str, taille: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(os.path.join(FONTS, nom), taille)


def neon(img: Image.Image, dessin, couleur: tuple, flou: list) -> Image.Image:
    """Un tracé lumineux : le tracé blanc-coloré au cœur, et des halos de plus en plus larges."""
    w, h = img.size
    masque = Image.new("L", (w, h), 0)
    dessin(ImageDraw.Draw(masque))
    out = np.asarray(img).astype(np.float32)
    c = np.array(couleur, np.float32)
    for rayon, force in flou:
        halo = np.asarray(masque.filter(ImageFilter.GaussianBlur(rayon))).astype(np.float32) / 255.0
        out[..., :3] += halo[..., None] * c * force
    coeur = np.asarray(masque).astype(np.float32)[..., None] / 255.0
    blanc = c * 0.45 + 255.0 * 0.55
    out[..., :3] = out[..., :3] * (1.0 - coeur) + blanc * coeur
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), "RGBA")


def enseignes() -> None:
    W, H = 1024, 128
    atlas = Image.new("RGBA", (W, H * len(ENSEIGNES)), (0, 0, 0, 255))
    for i, (txt, col) in enumerate(ENSEIGNES):
        case = Image.new("RGBA", (W, H), (6, 4, 10, 255))
        taille = 78
        f = police("DejaVuSans.ttf", taille)
        while f.getlength(txt) > W - 120 and taille > 30:
            taille -= 4
            f = police("DejaVuSans.ttf", taille)
        lw = f.getlength(txt)
        x0 = (W - lw) / 2
        y0 = (H - taille) / 2 - taille * 0.12

        def lettres(d, x0=x0, y0=y0, f=f, txt=txt):
            d.text((x0, y0), txt, font=f, fill=255, stroke_width=1, stroke_fill=255)

        case = neon(case, lettres, col, [(10, 0.9), (4, 0.9)])

        def cadre(d):
            d.rounded_rectangle((14, 12, W - 14, H - 12), radius=26, outline=255, width=5)

        case = neon(case, cadre, col, [(8, 0.6)])
        atlas.paste(case, (0, i * H))
    atlas.convert("RGB").save(os.path.join(OUT, "enseignes_lunegarde.png"))


def tete_loup(cx: float, cy: float, s: float) -> list:
    """Le profil d'une tête de loup qui hurle, museau vers le haut à droite (points en unités de « s »)."""
    pts = [(-0.5, 1.0), (-0.58, 0.45), (-0.52, 0.1), (-0.42, -0.12), (-0.38, -0.72), (-0.2, -0.3), (-0.05, -0.36),
           (0.25, -0.62), (0.55, -0.95), (0.66, -0.9), (0.6, -0.8), (0.35, -0.52), (0.47, -0.5), (0.42, -0.4),
           (0.22, -0.22), (0.3, -0.05), (0.18, 0.05), (0.3, 0.2), (0.2, 0.3), (0.28, 0.5), (0.18, 1.0)]
    return [(cx + x * s, cy + y * s) for x, y in pts]


def banniere() -> None:
    W, H = 512, 1024
    rng = np.random.default_rng(31)
    fond = np.zeros((H, W, 3), np.float32)
    y = np.linspace(0, 1, H)[:, None]
    fond[...] = (np.array([28, 22, 46]) * (1 - y) + np.array([12, 10, 24]) * y)[..., None].transpose(0, 2, 1)
    # le tissage
    trame = (np.sin(np.arange(W) * 1.9)[None, :] * 0.5 + np.sin(np.arange(H) * 2.3)[:, None] * 0.5) * 4.0
    fond += trame[..., None] + rng.normal(0, 2.0, (H, W, 1))
    img = Image.fromarray(np.clip(fond, 0, 255).astype(np.uint8), "RGB").convert("RGBA")
    d = ImageDraw.Draw(img)
    # la lune (un croissant pâle) et la tête de loup sombre devant
    d.ellipse((96, 230, 416, 550), fill=(236, 230, 205, 255))
    d.ellipse((150, 205, 470, 525), fill=(26, 20, 42, 255))
    d.polygon(tete_loup(250, 470, 200), fill=(14, 10, 20, 255))
    # le bas en pointes (le drap découpé)
    for k in range(4):
        x0 = k * 128
        d.polygon([(x0, 960), (x0 + 64, 1024), (x0 + 128, 960), (x0 + 128, 1024), (x0, 1024)], fill=(0, 0, 0, 0))

    def liseré(dd):
        dd.rectangle((18, 18, W - 18, 940), outline=255, width=6)
        dd.text((W / 2, 830), "LA MEUTE", font=police("Lora-Bold.ttf", 70), fill=255, anchor="mm")

    img = neon(img, liseré, (60, 230, 255), [(9, 0.7), (3, 0.8)])
    img.save(os.path.join(OUT, "banniere_lunegarde.png"))


AFFICHES = [
    ("COURSE DE SKATE", "chaque soir à la Rampe", "Le plus beau saut gagne\nun bol de soupe de lune", (255, 120, 20)),
    ("RECHERCHÉ", "Qui a volé la Lune ?", "Elle était sur l'horloge hier.\nRécompense : 1 os en or", (255, 60, 80)),
    ("TROTTINETTES", "et skates en libre-service", "Bornes : Place de la Lune,\nla Rampe, la Porte du Sud", (170, 255, 40)),
    ("GRAND HURLEMENT", "Place de la Lune, minuit", "Toute la Meute est invitée.\nApportez vos voix.", (60, 220, 255)),
]


def affiches() -> None:
    S = 512
    atlas = Image.new("RGB", (S * 2, S * 2), (0, 0, 0))
    rng = np.random.default_rng(77)
    for i, (titre, sous, corps, col) in enumerate(AFFICHES):
        papier = np.ones((S, S, 3), np.float32) * np.array([226, 214, 186], np.float32)
        papier += rng.normal(0, 6, (S, S, 1))
        # vieilli sur les bords, des traces de colle
        yy, xx = np.mgrid[0:S, 0:S] / S
        bord = np.clip(1.0 - np.minimum.reduce([xx, yy, 1 - xx, 1 - yy]) * 9.0, 0, 1)
        papier *= (1.0 - bord[..., None] * 0.35)
        img = Image.fromarray(np.clip(papier, 0, 255).astype(np.uint8), "RGB")
        d = ImageDraw.Draw(img)
        d.rectangle((26, 26, S - 26, 150), fill=tuple(int(c * 0.35) for c in col))
        f = police("DejaVuSans.ttf", 56)
        while f.getlength(titre) > S - 80:
            f = police("DejaVuSans.ttf", f.size - 4)
        d.text((S / 2, 90), titre, font=f, fill=tuple(min(255, c + 60) for c in col), anchor="mm")
        d.text((S / 2, 196), sous, font=police("Lora-Bold.ttf", 34), fill=(40, 30, 40), anchor="mm")
        d.polygon(tete_loup(S / 2, 330, 80), fill=(50, 40, 60))
        d.multiline_text((S / 2, 440), corps, font=police("Lora-Italic.ttf", 28), fill=(50, 40, 55), anchor="mm", align="center", spacing=8)
        atlas.paste(img, ((i % 2) * S, (i // 2) * S))
    atlas.save(os.path.join(OUT, "affiches_lunegarde.png"))


def ecran() -> None:
    W, H = 512, 512
    img = Image.new("RGB", (W, H), (4, 10, 18))
    d = ImageDraw.Draw(img)
    for k in range(0, W, 32):
        d.line((k, 0, k, H), fill=(10, 40, 60), width=1)
        d.line((0, k, W, k), fill=(10, 40, 60), width=1)
    rng = np.random.default_rng(5)
    for k in range(14):
        y = 250 + k * 17
        lw = int(rng.uniform(120, 420))
        d.rectangle((40, y, 40 + lw, y + 6), fill=(30, 160, 200))
    d.text((W / 2, 80), "LUNEGARDE", font=police("DejaVuSans.ttf", 64), fill=(120, 240, 255), anchor="mm")
    d.text((W / 2, 150), "la Meute vous salue", font=police("Lora-Italic.ttf", 36), fill=(200, 220, 255), anchor="mm")
    d.ellipse((380, 170, 470, 260), outline=(255, 230, 160), width=5)
    img = img.filter(ImageFilter.GaussianBlur(0.6))
    img.save(os.path.join(OUT, "ecran_lunegarde.png"))


# ------------------------------------------------------------------ (v3) les intérieurs

def _toile(W: int, H: int, haut: tuple, bas: tuple, seed: int) -> np.ndarray:
    """Un fond de toile peinte : un dégradé, le grain de la toile, un vernis un peu jauni."""
    rng = np.random.default_rng(seed)
    y = np.linspace(0, 1, H)[:, None, None]
    f = np.array(haut, np.float32) * (1 - y) + np.array(bas, np.float32) * y
    f = np.repeat(f, W, axis=1)
    f += rng.normal(0, 4.0, (H, W, 1))
    f += (np.sin(np.arange(W) * 2.1)[None, :, None] + np.sin(np.arange(H) * 1.7)[:, None, None]) * 2.0
    return f


def _vernis(img: Image.Image) -> Image.Image:
    a = np.asarray(img.convert("RGB")).astype(np.float32)
    H, W = a.shape[:2]
    yy, xx = np.mgrid[0:H, 0:W]
    v = 1.0 - 0.35 * (((xx / W - 0.5) ** 2 + (yy / H - 0.5) ** 2) * 2.2)
    a = a * v[..., None] * np.array([1.0, 0.97, 0.88])
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGB")


def _silhouette_ville(d, y0: float, W: int, coul: tuple, seed: int) -> None:
    """La ville sur son île : des toits pointus, des tours, des antennes ; l'île en pointe dessous."""
    rng = np.random.default_rng(seed)
    x = 60
    while x < W - 60:
        w = int(rng.uniform(18, 40))
        h = int(rng.uniform(30, 90))
        d.rectangle((x, y0 - h, x + w, y0), fill=coul)
        d.polygon([(x - 3, y0 - h), (x + w / 2, y0 - h - rng.uniform(12, 34)), (x + w + 3, y0 - h)], fill=coul)
        if rng.random() < 0.3:
            d.line((x + w / 2, y0 - h - 30, x + w / 2, y0 - h - 60), fill=coul, width=2)
        x += w + int(rng.uniform(0, 8))
    d.polygon([(50, y0), (W - 50, y0), (W * 0.62, y0 + 70), (W * 0.5, y0 + 130), (W * 0.4, y0 + 66)], fill=coul)


def tableaux() -> None:
    W, H = 512, 384
    out = []
    # 1. la Lune au-dessus de Lunegarde
    img = Image.fromarray(np.clip(_toile(W, H, (24, 30, 70), (70, 50, 90), 1), 0, 255).astype(np.uint8), "RGB")
    d = ImageDraw.Draw(img)
    d.ellipse((300, 40, 440, 180), fill=(240, 232, 200))
    d.ellipse((322, 64, 350, 92), fill=(220, 210, 180))
    d.ellipse((380, 120, 400, 140), fill=(222, 212, 182))
    _silhouette_ville(d, 270, W, (18, 14, 30), 3)
    for k in range(40):
        x, y = np.random.default_rng(k).uniform(0, W), np.random.default_rng(k + 99).uniform(0, 200)
        d.point((x, y), fill=(255, 255, 230))
    for k in range(9):
        xx = 90 + k * 38
        d.rectangle((xx, 240, xx + 4, 246), fill=(255, 210, 90))
    out.append(("lg_tableau_lune.png", img))
    # 2. la Meute qui hurle (trois têtes sur la colline)
    img = Image.fromarray(np.clip(_toile(W, H, (60, 40, 80), (200, 120, 90), 2), 0, 255).astype(np.uint8), "RGB")
    d = ImageDraw.Draw(img)
    d.ellipse((60, 40, 200, 180), fill=(250, 240, 210))
    d.polygon([(0, 300), (140, 250), (300, 270), (512, 230), (512, 384), (0, 384)], fill=(30, 22, 34))
    for cx, cy, s in [(190, 260, 60), (270, 252, 74), (360, 250, 58)]:
        d.polygon(tete_loup(cx, cy, s), fill=(30, 22, 34))
    out.append(("lg_tableau_meute.png", img))
    # 3. le portrait de l'Ancêtre (un loup en pourpoint et fraise, le monocle)
    img = Image.fromarray(np.clip(_toile(W, H, (60, 34, 24), (24, 14, 10), 3), 0, 255).astype(np.uint8), "RGB")
    d = ImageDraw.Draw(img)
    d.ellipse((150, 280, 362, 470), fill=(90, 20, 30))                        # le pourpoint
    d.ellipse((190, 250, 322, 300), fill=(235, 228, 210))                     # la fraise
    d.ellipse((196, 110, 316, 262), fill=(120, 110, 104))                     # la tête
    d.polygon([(206, 140), (214, 60), (244, 122)], fill=(110, 100, 96))       # les oreilles
    d.polygon([(306, 140), (298, 60), (268, 122)], fill=(110, 100, 96))
    d.ellipse((226, 180, 286, 250), fill=(170, 160, 150))                     # le museau
    d.ellipse((246, 186, 266, 200), fill=(20, 16, 16))                        # la truffe
    d.ellipse((222, 150, 240, 164), fill=(240, 200, 60))
    d.ellipse((272, 150, 290, 164), fill=(240, 200, 60))
    d.ellipse((268, 146, 294, 168), outline=(220, 190, 90), width=2)          # le monocle
    d.line((294, 160, 310, 240), fill=(220, 190, 90), width=1)
    d.text((W / 2, 360), "GRAND-PÈRE CROC-D'ARGENT", font=police("Lora-Bold.ttf", 20), fill=(220, 190, 110), anchor="mm")
    out.append(("lg_tableau_ancetre.png", img))
    # 4. le plan de la ville (les cercles, la Rampe, la Place)
    img = Image.new("RGB", (W, H), (214, 200, 160))
    d = ImageDraw.Draw(img)
    cx, cy = W / 2, H / 2 + 10
    for r, c in [(170, (120, 100, 70)), (130, (150, 110, 70)), (80, (90, 120, 150)), (30, (190, 160, 90))]:
        d.ellipse((cx - r, cy - r * 0.95, cx + r, cy + r * 0.95), outline=c, width=4)
    for k in range(8):
        a = k * math.pi / 4
        d.line((cx + 30 * math.cos(a), cy + 30 * math.sin(a), cx + 170 * math.cos(a), cy + 160 * math.sin(a)), fill=(120, 100, 70), width=3)
    d.text((W / 2, 22), "PLAN DE LUNEGARDE", font=police("Lora-Bold.ttf", 26), fill=(70, 50, 30), anchor="mm")
    d.text((cx, cy), "☾", font=police("DejaVuSans.ttf", 30), fill=(70, 50, 30), anchor="mm")
    d.text((cx + 110, cy - 70), "la Rampe", font=police("Lora-Italic.ttf", 18), fill=(70, 50, 30), anchor="mm")
    d.text((cx - 120, cy + 100), "Lisière", font=police("Lora-Italic.ttf", 18), fill=(70, 50, 30), anchor="mm")
    out.append(("lg_tableau_plan.png", img))
    # 5. l'affiche néon des Courses de la Rampe (sur fond noir)
    img = Image.new("RGBA", (W, H), (8, 6, 14, 255))

    def arches(dd):
        for k in range(4):
            x0 = 70 + k * 100
            dd.arc((x0, 120 + k * 8, x0 + 90, 300), 180, 360, fill=255, width=7)
        dd.text((W / 2, 70), "LES COURSES", font=police("DejaVuSans.ttf", 50), fill=255, anchor="mm")
        dd.text((W / 2, 340), "or · argent · bronze", font=police("Lora-Italic.ttf", 30), fill=255, anchor="mm")

    img = neon(img, arches, (255, 60, 200), [(10, 0.8), (3, 0.9)]).convert("RGB")
    out.append(("lg_tableau_courses.png", img))
    # 6. la nature morte (un os, une pomme, une pièce, un engrenage)
    img = Image.fromarray(np.clip(_toile(W, H, (50, 40, 30), (20, 16, 12), 6), 0, 255).astype(np.uint8), "RGB")
    d = ImageDraw.Draw(img)
    d.rectangle((0, 260, W, H), fill=(80, 50, 30))
    d.rounded_rectangle((120, 236, 300, 258), 10, fill=(232, 224, 200))
    for x0 in (110, 300):
        d.ellipse((x0 - 14, 224, x0 + 14, 248), fill=(232, 224, 200))
        d.ellipse((x0 - 14, 246, x0 + 14, 270), fill=(232, 224, 200))
    d.ellipse((320, 190, 400, 268), fill=(170, 30, 30))
    d.line((360, 192, 366, 170), fill=(60, 40, 20), width=4)
    d.ellipse((190, 270, 236, 290), fill=(230, 190, 70))
    for k in range(10):
        a = k * math.pi / 5
        d.line((90, 300, 90 + 44 * math.cos(a), 300 + 44 * math.sin(a)), fill=(120, 120, 130), width=10)
    d.ellipse((60, 270, 120, 330), fill=(130, 130, 140))
    d.ellipse((80, 290, 100, 310), fill=(50, 40, 30))
    out.append(("lg_tableau_nature.png", img))
    for nom, im in out:
        _vernis(im).save(os.path.join(OUT, nom))


def tapis() -> None:
    S = 512
    # le tapis de lune : bleu nuit, une bordure argent, un croissant au milieu, des étoiles
    rng = np.random.default_rng(12)
    img = Image.new("RGB", (S, S), (24, 28, 64))
    d = ImageDraw.Draw(img)
    for m, c in [(14, (190, 190, 210)), (34, (24, 28, 64)), (44, (120, 90, 160)), (54, (24, 28, 64))]:
        d.rectangle((m, m, S - m, S - m), outline=c, width=8)
    d.ellipse((150, 150, 362, 362), fill=(236, 226, 190))
    d.ellipse((190, 130, 400, 340), fill=(24, 28, 64))
    for k in range(60):
        x, y = rng.uniform(70, S - 70, 2)
        d.regular_polygon((x, y, rng.uniform(3, 7)), 4, fill=(230, 220, 170))
    img.save(os.path.join(OUT, "lg_tapis_lune.png"))
    # le tapis aux empreintes : bordeaux, des pattes en diagonale
    img = Image.new("RGB", (S, S), (110, 30, 38))
    d = ImageDraw.Draw(img)
    d.rectangle((16, 16, S - 16, S - 16), outline=(210, 170, 90), width=10)
    for i in range(6):
        for j in range(6):
            x, y = 64 + i * 78 + (j % 2) * 20, 64 + j * 78
            d.ellipse((x - 16, y - 8, x + 16, y + 20), fill=(60, 14, 20))
            for a, b in [(-20, -14), (-7, -24), (7, -24), (20, -14)]:
                d.ellipse((x + a - 6, y + b - 6, x + a + 6, y + b + 6), fill=(60, 14, 20))
    img.save(os.path.join(OUT, "lg_tapis_pattes.png"))
    # le tapis néon : noir, des losanges cyan et rose
    img = Image.new("RGBA", (S, S), (12, 12, 18, 255))

    def losanges(dd):
        for k in range(5):
            m = 40 + k * 44
            dd.polygon([(S / 2, m), (S - m, S / 2), (S / 2, S - m), (m, S / 2)], outline=255)
            dd.polygon([(S / 2, m + 2), (S - m - 2, S / 2), (S / 2, S - m - 2), (m + 2, S / 2)], outline=255)

    img = neon(img, losanges, (40, 230, 255), [(6, 0.6)])

    def bord(dd):
        dd.rectangle((20, 20, S - 20, S - 20), outline=255, width=5)

    img = neon(img, bord, (255, 60, 200), [(6, 0.6)])
    img.convert("RGB").save(os.path.join(OUT, "lg_tapis_neon.png"))


def papiers_peints() -> None:
    """Deux papiers peints qui se répètent sans couture (512 x 512)."""
    S = 512
    rng = np.random.default_rng(41)
    # les croissants d'argent sur bleu nuit, des rayures fines
    base = np.ones((S, S, 3), np.float32) * np.array([44, 52, 92], np.float32)
    base += rng.normal(0, 3.0, (S, S, 1))
    base[:, ::64] += 14
    img = Image.fromarray(np.clip(base, 0, 255).astype(np.uint8), "RGB")
    d = ImageDraw.Draw(img)
    for i in range(4):
        for j in range(4):
            x, y = 64 + i * 128 + (j % 2) * 64 - 32, 64 + j * 128
            x = x % S
            d.ellipse((x - 26, y - 26, x + 26, y + 26), fill=(196, 196, 206))
            d.ellipse((x - 14, y - 32, x + 34, y + 18), fill=(44, 52, 92))
            d.regular_polygon((x + 36, y + 30, 5), 4, fill=(196, 196, 206))
    img.save(os.path.join(OUT, "lg_pp_lunes.png"))
    # les pattes d'or sur lie-de-vin
    base = np.ones((S, S, 3), np.float32) * np.array([98, 34, 44], np.float32)
    base += rng.normal(0, 3.0, (S, S, 1))
    img = Image.fromarray(np.clip(base, 0, 255).astype(np.uint8), "RGB")
    d = ImageDraw.Draw(img)
    for i in range(4):
        for j in range(4):
            x, y = 64 + i * 128 + (j % 2) * 64, 64 + j * 128
            x = x % S
            c = (196, 150, 80)
            d.ellipse((x - 14, y - 6, x + 14, y + 18), fill=c)
            for a, b in [(-18, -12), (-6, -21), (6, -21), (18, -12)]:
                d.ellipse((x + a - 5, y + b - 5, x + a + 5, y + b + 5), fill=c)
    for k in range(0, S, 128):
        d.line((0, k, S, k), fill=(120, 50, 58), width=2)
    img.save(os.path.join(OUT, "lg_pp_pattes.png"))


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    enseignes()
    banniere()
    affiches()
    ecran()
    tableaux()
    tapis()
    papiers_peints()
    print("Lunegarde : images écrites dans", os.path.normpath(OUT))


if __name__ == "__main__":
    main()
