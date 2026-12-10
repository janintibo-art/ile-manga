#!/usr/bin/env python3
"""Les vraies photos du catalogue, prises sur le PC de l'auteur (V266).

    python3 tests/outils/catalogue/photos_catalogue.py liste SORTIE.json
        la liste des photos (photos_pc.gd) : les habitants sans portrait, les îles sans photo ;
        puis : python3 tests/memoire/outils/faire_photos.py SORTIE.json maj.zip (3_photos.bat sur le PC)
    python3 tests/outils/catalogue/photos_catalogue.py ranger DOSSIER
        range les photos revenues du PC (DOSSIER = photos/catalogue266) dans docs/catalogue/images/pc/ :
        les portraits en carré (192 px), les îles et les quartiers en large (1100 px), en webp
        (de catalogue266, sans celles de RATEES : elles attendent la reprise) ; ravivées (V267 : le contraste
        étiré, les couleurs gardées).
    python3 tests/outils/catalogue/photos_catalogue.py reprise SORTIE.json
        V267 : la liste de la reprise (dossier catalogue267) : les photos ratées de la première séance, et les
        habitants qui saluaient (le bras levé) ; puis ranger photos/catalogue267, qui passe par-dessus.
"""
import glob
import json
import os
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
DEPOT = os.path.abspath(os.path.join(ICI, "..", "..", ".."))
CAT = os.path.join(DEPOT, "docs", "catalogue")
DOSSIER = "catalogue266"
DOSSIER_REPRISE = "catalogue267"

# Les îles sans photo : [nom de la photo, la vue]
VUES = [
    ["ile_azur", {"lieu": "azur", "oeil": [0, 60, -110], "cible": [0, 5, 20]}],
    ["ile_pixel", {"lieu": "pixel", "oeil": [0, 60, -110], "cible": [0, 5, 20]}],
    ["ile_pasta", {"lieu": "pasta", "oeil": [0, 60, -110], "cible": [0, 5, 20]}],
    ["ile_perchee", {"lieu": "perchee", "oeil": [0, 70, -150], "cible": [0, 0, 20]}],
    ["ile_volcan", {"volcan": True, "oeil": [45, 28, -70], "cible": [0, 4, 0]}],
    # Ysmara : Haute-Gelée (430 m au-dessus du cratère), Lunegarde (300 m, au sud-ouest)
    ["ile_hautegelee", {"ysmara": "monde", "oeil": [230, 500, 8230], "cible": [0, 430, 8000]}],
    ["ile_lunegarde", {"ysmara": "monde", "oeil": [-400, 370, 8900], "cible": [-620, 305, 8700]}],
]


# V267 : la première séance (catalogue266), regardée photo par photo. Ratées : l'Île d'Azur derrière un
# cyprès ; les Blobs à grand chapeau (cadrés en buste : le chapeau seul) ; les géants à genoux devant le
# joueur (le haut du crâne). Les Givrés, trop près (leur grosse tête coupée), et les habitants qui saluaient
# sont gardés en attendant la reprise, qui les refait.
RATEES = ["ile_azur", "agar", "flan", "gelbert", "guimauve", "nonnette", "mathurine_gt", "paquerette_gt", "theophile_gt"]
GIVRES = ["banquise", "bise", "blizzard", "crecelle", "fondue", "frimas", "givrette", "glagla", "grelon", "neve", "pogo",
          "riff", "rivette", "sorbet", "stalac", "tonnerre", "verglas"]
SALUENT = ["aiko", "arc_en_ciel", "bartholome_pp", "bourrasque", "bruno_fo", "buis_om", "celeste_nu", "clapotis", "coralie_fo",
           "druse", "equerre_om", "fil", "flanelle", "flora", "gamelle", "gedeon_tic_pp", "glouton", "griotte_lg", "heloise_hf",
           "icare", "ida_fo", "krok", "lanterne_lg", "linguini", "lueur", "malo_om", "mamie_kiku", "mantra", "mila", "mireille",
           "mousse", "ombeline_om", "ondine_da", "pelage_lg", "pimprenelle_hf", "plumeau", "quartz", "ravioli", "ressort",
           "rosalie_gomme", "rosalie_hf", "rosemonde_pp", "rouage_om", "sauge_lg", "tortellini", "tuf", "ugo_fo", "yolande",
           "youssef", "yuna", "zip_lg", "ernestine_gt", "eustache_gt"]
# l'Île d'Azur, de plus haut (deux essais : on garde le meilleur)
VUES_REPRISE = [
    ["ile_azur", {"lieu": "azur", "oeil": [0, 140, -200], "cible": [0, 0, 30]}],
    ["ile_azur_b", {"lieu": "azur", "oeil": [160, 120, -110], "cible": [0, 0, 40]}],
]


def manquants():
    """Les habitants du catalogue sans portrait : [ceux de notre monde], [ceux d'Ysmara]."""
    sys.path.insert(0, ICI)
    import faire_catalogue as fc  # noqa: E402
    D, images, bilan, sans = fc.assembler()
    ysm = {i["id"] for i in D["islands"] if i.get("planet") == "ysmara"}
    terre, ysmara = [], []
    for c in sans:
        if c.get("id") in ("fongine", "bornite"):
            continue        # les ambassadeurs : ils ne viennent qu'une fois le port rouvert
        (ysmara if c.get("island") in ysm else terre).append(c["id"])
    return terre, ysmara


def liste(sortie):
    terre, ysmara = manquants()
    photos = []
    for nom, v in VUES:
        if v.get("ysmara"):
            continue
        e = {"nom": nom, "heure": 10.5, "attente": 6.0}
        e.update(v)
        photos.append(e)
    photos.append({"nom": "portraits_terre", "portraits": terre, "heure": 14.3})
    photos.append({"nom": "portraits_ysmara", "portraits": ysmara, "ysmara": True, "heure": 14.3})
    for nom, v in VUES:
        if v.get("ysmara"):
            e = {"nom": nom, "heure": 10.5, "attente": 6.0}
            e.update(v)
            photos.append(e)
    d = {"dossier": DOSSIER, "mesure": 0, "photos": photos}
    json.dump(d, open(sortie, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print("%s : %d vues, %d portraits (notre monde %d, Ysmara %d)" % (sortie, len(VUES), len(terre) + len(ysmara), len(terre), len(ysmara)))


def reprise(sortie):
    sys.path.insert(0, ICI)
    import faire_catalogue as fc  # noqa: E402
    D, images, bilan, sans = fc.assembler()
    ysm = {i["id"] for i in D["islands"] if i.get("planet") == "ysmara"}
    ile = {c["id"]: c.get("island") for c in D["chars"]}
    ids = [i for i in RATEES if not i.startswith("ile_")] + GIVRES + SALUENT
    terre = [i for i in ids if ile.get(i) not in ysm]
    ysmara = [i for i in ids if ile.get(i) in ysm]
    photos = []
    for nom, v in VUES_REPRISE:
        e = {"nom": nom, "heure": 10.5, "attente": 6.0}
        e.update(v)
        photos.append(e)
    photos.append({"nom": "portraits_terre", "portraits": terre, "heure": 14.3})
    photos.append({"nom": "portraits_ysmara", "portraits": ysmara, "ysmara": True, "heure": 14.3})
    d = {"dossier": DOSSIER_REPRISE, "mesure": 0, "photos": photos}
    json.dump(d, open(sortie, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print("%s : %d vues, %d portraits (notre monde %d, Ysmara %d)" % (sortie, len(VUES_REPRISE), len(terre) + len(ysmara), len(terre), len(ysmara)))


# V267 : des deux essais de l'Île d'Azur, on garde le premier (le second, plus près, a de la pluie en haut)
ECARTEES = ["ile_azur_b"]


def raviver(im):
    """V267 (choix de l'auteur, sur la comparaison avec et sans) : les photos du jeu sont voilées par la brume ;
    on étire leur contraste sur la luminosité (0,5 % des points coupés de chaque côté), la même droite pour les
    trois couleurs : les teintes ne bougent pas. Le catalogue seulement, pas le jeu."""
    import numpy as np
    from PIL import Image
    a = np.asarray(im).astype(np.float32)
    lum = 0.299 * a[..., 0] + 0.587 * a[..., 1] + 0.114 * a[..., 2]
    bas, haut = np.percentile(lum, 0.5), np.percentile(lum, 99.5)
    a = np.clip((a - bas) * 255.0 / max(haut - bas, 1.0), 0, 255)
    return Image.fromarray(a.astype(np.uint8))


def carre(nom, w, h):
    """Le carré d'un portrait dans la photo (1280 x 720) : celui du milieu (le visage y est). V267 : un Givré
    (pris de loin, pour toute sa grosse tête) d'un peu plus près ; un géant sans sa bulle (en haut de la photo)."""
    c = min(w, h)
    cx, cy = w / 2, h / 2
    if nom in GIVRES:
        c, cy = 0.75 * h, 0.58 * h
    elif nom.endswith("_gt"):
        c = 0.83 * h
        cy = h - c / 2
    x, y = int(round(cx - c / 2)), int(round(cy - c / 2))
    return x, y, x + int(round(c)), y + int(round(c))


def ranger(dossier):
    from PIL import Image
    dst = os.path.join(CAT, "images", "pc")
    os.makedirs(dst, exist_ok=True)
    n = 0
    premiere = os.path.basename(os.path.normpath(dossier)) == DOSSIER
    for f in sorted(glob.glob(os.path.join(dossier, "*.jpg"))):
        nom = os.path.basename(f)[:-4]
        if premiere and nom in RATEES:
            print("  %s : ratée, pas rangée (voir la reprise)" % nom)
            continue
        if nom in ECARTEES:
            print("  %s : écartée" % nom)
            continue
        im = Image.open(f).convert("RGB")
        if nom.startswith(("ile_", "ville_", "planete_")):
            im = im.resize((1100, int(1100 * im.height / im.width)), Image.LANCZOS)
        else:
            # un portrait : un carré (le visage au milieu), en 192 px
            im = im.crop(carre(nom, im.width, im.height)).resize((192, 192), Image.LANCZOS)
        raviver(im).save(os.path.join(dst, nom + ".webp"), "WEBP", quality=82)
        n += 1
    print("%d photos rangées dans %s" % (n, dst))

if __name__ == "__main__":
    if len(sys.argv) >= 3 and sys.argv[1] == "liste":
        liste(sys.argv[2])
    elif len(sys.argv) >= 3 and sys.argv[1] == "reprise":
        reprise(sys.argv[2])
    elif len(sys.argv) >= 3 and sys.argv[1] == "ranger":
        ranger(sys.argv[2])
    else:
        print(__doc__)
