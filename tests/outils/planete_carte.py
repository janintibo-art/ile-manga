#!/usr/bin/env python3
"""V222 : la carte de la nouvelle planète (Ysmara), calculée une fois pour toutes et livrée avec le jeu.

    python3 tests/outils/planete_carte.py [SORTIE]      (par défaut : pcvr/data/planete_v222/)

Ysmara est un disque plat de 4 km (rayon 2000 m), comme notre monde. On écrit (compressé, zlib) :
  - hauteur.bin : le relief, 1024 x 1024 nombres à virgule (float32, 4 m par point, en mètres ; le vide :
    BAS) ;
  - regions.bin : les régions, 1024 x 1024 x 4 octets : R la jungle lumineuse (ouest), G le désert de
    cristal (sud), B la banquise (nord), A les récifs du vide (est) ; aucune : le cratère du centre ;
  - carte.bin : l'image du disque vu de l'espace, 512 x 512 x 4 octets (RGBA) ;
  et carte.png, un aperçu pour les yeux (pas emporté par le jeu).
Le jeu lit ces fichiers (planete_v222/sol.gd) : la même hauteur pour l'image, les collisions, la pose des
plantes et des villes. Tout est déterministe (graine fixe).
"""
import os
import sys
import numpy as np
from PIL import Image

N = 1024
R = 2000.0                      # le rayon du disque (m)
TAILLE = 4096.0                 # le carré couvert par la carte (m) : de -2048 à +2048
BAS, HAUT = -120.0, 520.0       # l'échelle des hauteurs du 16 bits
MER = 0.0
rng = np.random.default_rng(222)

xs = (np.arange(N) + 0.5) / N * TAILLE - TAILLE / 2
X, Z = np.meshgrid(xs, xs)      # X vers l'est, Z vers le sud (le -Z de Godot est le nord)
D = np.sqrt(X * X + Z * Z)
A = np.arctan2(X, -Z)           # 0 au nord, pi/2 à l'est


def bruit(cellules, graine, octaves=1, persistance=0.5):
    """Un bruit de gradient, lisse, entre -1 et 1 environ, sur toute la carte."""
    r = np.random.default_rng(graine)
    total = np.zeros((N, N))
    amp = 1.0
    norme = 0.0
    c = cellules
    for _ in range(octaves):
        g = r.normal(size=(c + 1, c + 1, 2))
        g /= np.linalg.norm(g, axis=2, keepdims=True)
        u = (np.arange(N) + 0.5) / N * c
        x, y = np.meshgrid(u, u)
        x0 = np.floor(x).astype(int)
        y0 = np.floor(y).astype(int)
        fx = x - x0
        fy = y - y0

        def dot(ix, iy, dx, dy):
            gg = g[iy, ix]
            return gg[..., 0] * dx + gg[..., 1] * dy

        def fade(t):
            return t * t * t * (t * (t * 6 - 15) + 10)

        a = dot(x0, y0, fx, fy)
        b = dot(x0 + 1, y0, fx - 1, fy)
        cc = dot(x0, y0 + 1, fx, fy - 1)
        d = dot(x0 + 1, y0 + 1, fx - 1, fy - 1)
        uu = fade(fx)
        vv = fade(fy)
        total += amp * ((a * (1 - uu) + b * uu) * (1 - vv) + (cc * (1 - uu) + d * uu) * vv) * 1.6
        norme += amp
        amp *= persistance
        c *= 2
    return total / norme


def lisse(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


# ------------------------------------------------------------------ les régions
# quatre secteurs (nord, est, sud, ouest), aux frontières tordues par un bruit ; le centre : le cratère
tord = bruit(4, 1, 3) * 0.55
ang = A + tord
def secteur(centre, largeur=0.62):
    d = np.angle(np.exp(1j * (ang - centre)))
    return np.clip(1.0 - (np.abs(d) - largeur) / 0.28, 0, 1)

w_glace = secteur(0.0)
w_recifs = secteur(np.pi / 2)
w_desert = secteur(np.pi)
w_jungle = secteur(-np.pi / 2)
somme = w_glace + w_recifs + w_desert + w_jungle + 1e-6
w_glace, w_recifs, w_desert, w_jungle = (w / somme for w in (w_glace, w_recifs, w_desert, w_jungle))
# le cratère du centre (rayon ~ 330 m, bord tordu)
centre = 1.0 - lisse(280.0, 420.0, D + bruit(6, 2, 2) * 60.0)
for w in (w_glace, w_recifs, w_desert, w_jungle):
    w *= (1.0 - centre)

# ------------------------------------------------------------------ le relief de chaque région
base = bruit(6, 3, 5) * 0.5 + 0.5          # 0..1, de grandes formes

# la jungle : des collines rondes, des vallées où dorment des lacs (sous la mer : 0 m)
coll = bruit(10, 4, 4)
h_jungle = 22.0 + coll * 34.0 + (base - 0.5) * 50.0
vallees = np.abs(bruit(5, 5, 3))
h_jungle -= (1.0 - lisse(0.0, 0.05, vallees)) * 30.0          # des rivières, étroites
lacs = lisse(0.74, 0.86, bruit(7, 17, 2) * 0.5 + 0.5)
h_jungle = h_jungle * (1.0 - lacs) + lacs * -0.9                # des lacs phosphorescents (on y marche dans l'eau)
champi = lisse(0.55, 0.75, bruit(3, 6, 2) * 0.5 + 0.5)        # un grand plateau aux champignons
h_jungle = np.where(champi > 0.01, np.maximum(h_jungle, champi * 95.0), h_jungle)

# le désert : des mesas en terrasses, des canyons, des dunes
mesa = bruit(5, 7, 4) * 0.5 + 0.5
terr = np.floor(lisse(0.45, 0.8, mesa) * 4.0) / 4.0
h_desert = 20.0 + terr * 140.0 + (mesa - 0.5) * 18.0
canyon = np.abs(bruit(4, 8, 4))
h_desert -= (1.0 - lisse(0.0, 0.06, canyon)) * (h_desert - 6.0) * 0.85   # des canyons au lit sec
dunes = np.sin((X * 0.8 + Z * 0.3) / 34.0 + bruit(12, 9, 2) * 4.0) * 3.0
h_desert += dunes * (1.0 - lisse(0.3, 0.6, terr))

# la banquise : une mer gelée plate, des falaises de glace, des glaciers et une grande montagne
banq = bruit(6, 10, 3)
h_glace = np.where(banq > 0.05, 6.0 + lisse(0.05, 0.12, banq) * 22.0, 0.6)   # la mer gelée et ses plateaux
mont = np.clip(1.0 - np.hypot(X - 180.0, Z + 1350.0) / 520.0, 0, 1)
h_glace += mont ** 1.6 * 470.0 * (0.8 + 0.2 * (bruit(16, 11, 3) * 0.5 + 0.5))
h_glace += np.abs(bruit(14, 12, 3)) * 18.0 * lisse(0.1, 0.4, mont)

# les récifs du vide : un plateau de basalte, fendu, qui se défait vers le bord en îlots
recif = bruit(8, 13, 4)
h_recifs = 30.0 + recif * 40.0 + np.abs(bruit(20, 14, 2)) * 12.0
fentes = np.abs(bruit(6, 15, 3))
VIDE = BAS
gouffre = fentes < 0.045                                         # des gouffres jusqu'au vide

# le cratère : une cuvette (l'aire d'atterrissage au centre), un lac en anneau, un rebord
h_centre = 8.0 + lisse(120.0, 300.0, D) * 26.0
h_centre -= np.exp(-((D - 200.0) / 40.0) ** 2) * 16.0         # le lac en anneau
h_centre = np.where(D < 60.0, 8.0, h_centre)                  # l'aire d'atterrissage, plate

h = (w_jungle * h_jungle + w_desert * h_desert + w_glace * h_glace + w_recifs * h_recifs + centre * h_centre)
# le rebord du cratère
h += np.exp(-((D - 360.0) / 50.0) ** 2) * 40.0 * (1.0 - centre * 0.5)

# ------------------------------------------------------------------ le bord du disque
# le sol s'arrête net au bord (une falaise vers le vide) ; à l'est, le bord se défait en îlots
bord = R + bruit(10, 16, 3) * 40.0 - w_recifs * 180.0
dedans = (D < bord) & ~(gouffre & (w_recifs > 0.5))
# ------------------------------------------------------------------ les villes
# chaque ville a son assise : un plateau doux (le relief moyen du lieu), raccordé en pente au reste
# nom, x, z (par rapport au centre), rayon du plateau, niveau imposé (None : le relief moyen, 7 m au moins)
VILLES = [("Mycélia", -950.0, 80.0, 120.0, None),
          ("Pogo-les-Glaces", -120.0, -820.0, 115.0, 1.4)]     # V224 : sur la mer gelée, à peine au-dessus
for nom_v, vx, vz, vr, niv_v in VILLES:
    dv = np.hypot(X - vx, Z - vz)
    niveau = max(float(h[dv < vr * 0.6].mean()), 7.0) if niv_v is None else niv_v
    k = 1.0 - lisse(vr, vr + 90.0, dv)
    h = h * (1.0 - k) + niveau * k
    print("%s : assise à %.1f m" % (nom_v, niveau))

# l'eau n'est jamais profonde : on y marche (lacs et rivières ont un fond plat, à 1 m sous la surface)
h = np.maximum(h, -1.1)
h = np.where(dedans, h, BAS)
# une petite lèvre au bord (on ne tombe pas sans le vouloir)
h += np.where(dedans, np.exp(-((bord - D) / 18.0) ** 2) * 6.0, 0)
h = np.clip(h, BAS, HAUT)

# ------------------------------------------------------------------ les images
import zlib
os.makedirs(SORTIE := (sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), "../../pcvr/data/planete_v222")), exist_ok=True)


def ecrire(nom, tableau):
    with open(os.path.join(SORTIE, nom), "wb") as f:
        f.write(zlib.compress(np.ascontiguousarray(tableau).tobytes(), 9))


ecrire("hauteur.bin", h.astype("<f4"))
dehors = ~dedans
reg = np.stack([w_jungle, w_desert, w_glace, w_recifs], axis=2)
reg[dehors] = 0
ecrire("regions.bin", np.round(reg * 255).astype(np.uint8))

# l'aperçu : la couleur de chaque région, ombrée par la pente
cj = np.array([0.22, 0.12, 0.42]); cd = np.array([0.78, 0.33, 0.18]); cg = np.array([0.86, 0.92, 0.98])
cr = np.array([0.16, 0.13, 0.2]); cc = np.array([0.55, 0.5, 0.62]); ceau = np.array([0.12, 0.35, 0.55])
col = (w_jungle[..., None] * cj + w_desert[..., None] * cd + w_glace[..., None] * cg + w_recifs[..., None] * cr + centre[..., None] * cc)
gz, gx = np.gradient(h, TAILLE / N)
ombre = np.clip(0.75 + (-gx * 0.7 - gz * 0.7) * 0.9, 0.35, 1.25)
col = col * ombre[..., None]
eau = (h < MER) & dedans & (w_recifs < 0.5)
col[eau] = ceau * np.where(w_jungle[eau] > 0.5, 1.4, 1.0)[..., None] if eau.any() else col[eau]
col[eau & (w_glace > 0.5)] = np.array([0.8, 0.88, 0.95])
col[dehors] = 0
img = Image.fromarray(np.round(np.clip(col, 0, 1) * 255).astype(np.uint8), "RGB").resize((512, 512), Image.LANCZOS)
alpha = Image.fromarray((dedans * 255).astype(np.uint8)).resize((512, 512), Image.LANCZOS)
img.putalpha(alpha)
ecrire("carte.bin", np.asarray(img, dtype=np.uint8))
img.save(os.environ.get("APERCU", "/tmp/planete_carte.png"))
print("hauteur de %.0f à %.0f m ; eau %.0f %% ; écrit dans %s" % (h[dedans].min(), h[dedans].max(), eau.sum() / dedans.sum() * 100, SORTIE))
