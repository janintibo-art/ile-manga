#!/usr/bin/env python3
"""Le catalogue des Mondes de Travers (V266) : un seul fichier HTML, images comprises, qui s'ouvre sans Internet.

    python3 tests/outils/catalogue/faire_catalogue.py            relit le code (Godot sans écran), puis écrit le HTML
    python3 tests/outils/catalogue/faire_catalogue.py --sans-godot   reprend la dernière lecture du code

Ce qu'il assemble (tout est dans docs/catalogue/) :
  - donnees/auteur.json : le catalogue de départ de l'auteur (îles, habitants, bâtiments, quêtes, monstres,
    donjons, objets, armes, sorts) ;
  - donnees/extrait.json : ce que le code du jeu dit de lui-même (extraire.gd : les fiches d'habitants et leur
    fichier, les quêtes du carnet, les aventures, les objets), relu à chaque version : les nouveaux habitants, les
    nouvelles quêtes, les nouveaux objets entrent tout seuls ;
  - donnees/complements.json : ce qu'on écrit à la main (Lunegarde, les quêtes d'Ysmara, les descriptions qui
    manquaient, les photos à utiliser, le fichier de chaque île) ;
  - images/ : les portraits (p/), les lieux (l/), l'atlas des objets, les rendus d'atelier (r/) et les photos du
    PC (pc/, qui passent devant tout le reste).
Sortie : docs/catalogue/Catalogue_des_Mondes_de_Travers.html (et un bilan de ce qui manque encore).
"""
import base64
import collections
import datetime
import glob
import json
import os
import re
import subprocess
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
DEPOT = os.path.abspath(os.path.join(ICI, "..", "..", ".."))
CAT = os.path.join(DEPOT, "docs", "catalogue")
DON = os.path.join(CAT, "donnees")
IMG = os.path.join(CAT, "images")
SORTIE = os.path.join(CAT, "Catalogue_des_Mondes_de_Travers.html")
COPIE = os.environ.get("TESTS_COPIE", "/root/t38")
GODOT = os.environ.get("TESTS_GODOT", os.path.expanduser("~/gd/godot"))


def lire(p, defaut=None):
    if not os.path.exists(p):
        return defaut
    return json.load(open(p, encoding="utf-8"))


def version_du_jeu():
    t = open(os.path.join(DEPOT, "pcvr", "project.godot"), encoding="utf-8").read()
    m = re.search(r'config/name="[^"]* V(\d+)"', t)
    return int(m.group(1)) if m else 0


def version_du_fichier(src):
    m = re.search(r"_v(\d+)\.gd$", src or "")
    return int(m.group(1)) if m else None


def extraire():
    """Godot lit les scripts du jeu (copie de test à jour) et écrit donnees/extrait.json."""
    sys.path.insert(0, os.path.join(DEPOT, "tests"))
    import lancer  # noqa: E402
    lancer.synchroniser()
    dst = os.path.join(COPIE, "pcvr", "extraire_catalogue.gd")
    open(dst, "w", encoding="utf-8").write(open(os.path.join(ICI, "extraire.gd"), encoding="utf-8").read())
    out = os.path.join(DON, "extrait.json")
    try:
        r = subprocess.run(["flock", "/tmp/godot77.lock", "timeout", "900", GODOT, "--headless", "--path", "pcvr", "--audio-driver", "Dummy",
                            "--script", "res://extraire_catalogue.gd", "--", out], cwd=COPIE, capture_output=True, text=True)
    finally:
        os.remove(dst)
    fin = [x for x in r.stdout.splitlines() if x.startswith("CATALOGUE_FINI")]
    print(fin[0] if fin else "extraction : pas de fin\n" + r.stdout[-2000:] + r.stderr[-2000:])
    return bool(fin)


# ======================================================================= les images

def image_fichier(chemin_base):
    """« img/v2/village_loin_jour.jpg » (le catalogue de l'auteur) -> le fichier webp de images/l/."""
    if not chemin_base:
        return None
    nom = chemin_base.replace("/", "_").rsplit(".", 1)[0] + ".webp"
    for cand in [os.path.join(IMG, "l", nom), os.path.join(IMG, "l", "img_" + nom.removeprefix("img_"))]:
        if os.path.exists(cand):
            return cand
    return None


def data_uri(p):
    ext = p.rsplit(".", 1)[-1].lower()
    mime = {"webp": "image/webp", "jpg": "image/jpeg", "jpeg": "image/jpeg", "png": "image/png"}[ext]
    return "data:%s;base64,%s" % (mime, base64.b64encode(open(p, "rb").read()).decode("ascii"))


def photo(sorte, cle):
    """La meilleure image d'une chose : la photo du PC, sinon l'image de l'auteur, sinon le rendu d'atelier."""
    for d in ["pc", "p" if sorte == "p" else "l", "r"]:
        for ext in ["webp", "jpg", "png"]:
            f = os.path.join(IMG, d, "%s.%s" % (cle, ext)) if d != "l" else None
            if f and os.path.exists(f):
                return f, d
    return None, None


# ======================================================================= l'assemblage

def assembler():
    A = lire(os.path.join(DON, "auteur.json"))
    X = lire(os.path.join(DON, "extrait.json"), {"fiches": [], "quetes": [], "aventures": [], "objets": {}, "sorts": {}})
    C = lire(os.path.join(DON, "complements.json"), {})
    V = version_du_jeu()
    bilan = collections.OrderedDict()

    planets = A["planets"] + C.get("planets", [])
    islands = [dict(i) for i in A["islands"]]
    ile_ids = {i["id"] for i in islands}
    for i in C.get("islands", []):
        if i["id"] in ile_ids:
            next(x for x in islands if x["id"] == i["id"]).update(i)
        else:
            islands.append(dict(i))
            ile_ids.add(i["id"])
    fichiers_iles = C.get("fichiers_iles", {})
    for i in islands:
        i.setdefault("src", fichiers_iles.get(i["id"], []))
        if isinstance(i["src"], str):
            i["src"] = [i["src"]]
        i["v"] = min([v for v in (version_du_fichier(s) for s in i["src"]) if v] or [None]) if i["src"] else None

    # --- les habitants : l'auteur, puis le code (le fichier, la version, les nouveaux)
    chars = collections.OrderedDict((c["id"], dict(c)) for c in A["chars"])
    fiches = {f["id"]: f for f in X.get("fiches", [])}
    ile_par_src = collections.defaultdict(collections.Counter)
    for cid, c in chars.items():
        f = fiches.get(cid)
        if f:
            c["src"] = f["src"]
            ile_par_src[f["src"]][c["island"]] += 1
    iles_fichiers = C.get("iles_par_fichier", {})
    nouveaux = []
    for fid, f in fiches.items():
        if fid in chars or fid in C.get("pas_des_habitants", []) or f["src"] in C.get("fichiers_ignores", []):
            continue
        ile = iles_fichiers.get(f["src"]) or (ile_par_src[f["src"]].most_common(1)[0][0] if ile_par_src[f["src"]] else None)
        if not ile:
            continue
        nom = f["nom"]
        chars[fid] = {"id": fid, "name": nom, "title": f["titre"], "island": ile, "town": None, "img": False,
                      "shop": bool(f["boutique"]), "src": f["src"], "nouveau": True}
        nouveaux.append(fid)
    for c in C.get("chars", []):
        chars.setdefault(c["id"], {}).update(c)
    for c in chars.values():
        c["v"] = version_du_fichier(c.get("src"))
        f = fiches.get(c["id"])
        if f and f.get("quete"):
            c["demande"] = f["quete"].get("sujet", "")
    bilan["habitants ajoutés depuis le code"] = len(nouveaux)

    # --- les quêtes
    quests = collections.OrderedDict((q["id"], dict(q)) for q in A["quests"])
    ile_par_sorte = collections.defaultdict(collections.Counter)
    xq = {str(q["id"]): q for q in X.get("quetes", [])}
    for qid, q in quests.items():
        if qid in xq:
            ile_par_sorte[xq[qid].get("sorte", "Port-Azur")][q["island"]] += 1
            q["src"] = "journal_v56.gd"
            si = xq[qid].get("si", {})
            if si.get("apres"):
                q["apres"] = si["apres"]
    for qid, xqq in xq.items():
        if qid in quests:
            continue
        sorte = xqq.get("sorte", "Port-Azur")
        ile = (ile_par_sorte[sorte].most_common(1)[0][0] if ile_par_sorte[sorte] else None) or "azur"
        quests[qid] = {"id": qid, "title": xqq.get("titre", qid), "island": ile, "town": None, "giver": xqq.get("donneur"),
                       "where": xqq.get("lieu", ""), "sum": xqq.get("resume", ""),
                       "steps": [str(e.get("objectif", "")) for e in xqq.get("etapes", [])], "reward": "", "kind": "quete",
                       "src": "journal_v56.gd", "nouveau": True}
    for a in X.get("aventures", []):
        k = "av_" + a["id"]
        if k in quests:
            quests[k]["src"] = "journal_v56.gd"
    for f in fiches.values():
        k = "pq_" + f["id"]
        if f.get("quete") and k not in quests and f["id"] in chars and f["src"].startswith("pnj/"):
            q = f["quete"]
            obj = q.get("objets") or {q.get("objet", ""): q.get("nombre", 1)}
            noms = [("%s × %s" % (n, X["objets"].get(o, {}).get("name", o)) if int(n) > 1 else X["objets"].get(o, {}).get("name", o)) for o, n in obj.items() if o]
            quests[k] = {"id": k, "title": q.get("sujet", "La demande de " + chars[f["id"]]["name"]).replace("…", ""),
                         "island": chars[f["id"]]["island"], "town": None, "giver": f["id"], "where": "",
                         "sum": "Apporter : " + ", ".join(noms) if noms else "", "steps": [], "reward": "", "kind": "habitant",
                         "src": f["src"], "nouveau": True}
    for q in C.get("quests", []):
        quests.setdefault(q["id"], {}).update(q)
    for q in quests.values():
        q.setdefault("src", "")
        if q["id"].startswith("pq_") and q["giver"] in chars:
            q["src"] = chars[q["giver"]].get("src", q["src"])
        # (journal_v56.gd tient toutes les quêtes du carnet : sa version n'est pas celle de la quête)
        q["v"] = q.get("v") or (None if q.get("src") == "journal_v56.gd" else version_du_fichier(q.get("src")))

    # --- les objets
    items = collections.OrderedDict((i["id"], dict(i)) for i in A["items"])
    weapons = collections.OrderedDict((i["id"], dict(i)) for i in A["weapons"])
    kl = {i["kind"]: i["kl"] for i in A["items"] + A["weapons"]}
    for oid, o in X.get("objets", {}).items():
        if oid in items or oid in weapons:
            continue
        e = {"id": oid, "name": o.get("name", oid), "kind": o.get("kind", ""), "kl": kl.get(o.get("kind", ""), o.get("sorte", "")),
             "desc": o.get("desc", ""), "icon": oid in A["atlas"]["pos"], "quests": [], "island": "", "nouveau": True}
        (weapons if o.get("kind") == "arme" else items)[oid] = e
    bilan["objets ajoutés depuis le code"] = sum(1 for i in list(items.values()) + list(weapons.values()) if i.get("nouveau"))
    for i in list(items.values()) + list(weapons.values()):
        i["src"] = "inventory_v28.gd"

    monsters = [dict(m) for m in A["monsters"]]
    md = C.get("monstres_desc", {})
    for m in monsters:
        if not m.get("desc") and m["id"] in md:
            m["desc"] = md[m["id"]]
        m["v"] = version_du_fichier(m.get("src"))
    monsters += C.get("monsters", [])
    dungeons = [dict(d) for d in A["dungeons"]] + C.get("dungeons", [])
    for d in dungeons:
        d["v"] = version_du_fichier(d.get("src"))
    buildings = [dict(b) for b in A["buildings"]] + C.get("buildings", [])
    spells = [dict(s) for s in A["spells"]]

    # --- les images
    images = {}
    for i in islands:
        f, d = photo("l", "ile_" + i["id"])
        if not f:
            f = image_fichier(i.get("img"))
            d = "auteur" if f else None
        if f:
            images["ile_" + i["id"]] = data_uri(f)
            i["photo"] = d
        for t in i.get("towns", []):
            f2, d2 = photo("l", "ville_" + t["id"])
            if not f2:
                f2 = image_fichier(t.get("img"))
                d2 = "auteur" if f2 else None
            if f2:
                images["ville_" + t["id"]] = data_uri(f2)
                t["photo"] = d2
    for p in planets:
        f, d = photo("l", "planete_" + p["id"])
        if not f:
            f = image_fichier(p.get("img"))
            d = "auteur" if f else None
        if f:
            images["planete_" + p["id"]] = data_uri(f)
            p["photo"] = d
    for cid, c in chars.items():
        f, d = photo("p", cid)
        c["photo"] = d
        if f:
            images["p_" + cid] = data_uri(f)
    atlas = os.path.join(IMG, "items.webp")
    if os.path.exists(atlas):
        images["atlas"] = data_uri(atlas)

    sans_portrait = [c for c in chars.values() if not c.get("photo")]
    bilan["habitants sans portrait"] = len(sans_portrait)
    bilan["îles sans photo"] = sum(1 for i in islands if not i.get("photo"))
    bilan["monstres sans description"] = sum(1 for m in monsters if not m.get("desc"))

    versions = lire_versions()
    D = {"meta": {"version": V, "date": datetime.date.today().isoformat(), "bilan": bilan, "versions": versions},
         "intro": C.get("intro", A["intro"]), "planets": planets, "islands": islands, "chars": list(chars.values()),
         "buildings": buildings, "quests": list(quests.values()), "monsters": monsters, "dungeons": dungeons,
         "items": list(items.values()), "weapons": list(weapons.values()), "spells": spells, "atlas": A["atlas"]}
    return D, images, bilan, sans_portrait


def lire_versions():
    """Les dernières versions (tests/memoire/en_cours.md), les plus récentes d'abord."""
    p = os.path.join(DEPOT, "tests", "memoire", "en_cours.md")
    out = []
    for x in open(p, encoding="utf-8").read().splitlines():
        m = re.match(r"\| V(\d+) \| (.*) \|$", x)
        if m:
            t = re.sub(r"\(`[^)]*`\)\s*", "", m.group(2))
            t = re.sub(r"`([^`]*)`", r"\1", t).replace("**", "")
            out.append({"v": int(m.group(1)), "t": t})
    out.sort(key=lambda e: -e["v"])
    return out[:14]


# ======================================================================= le HTML

def ecrire(D, images):
    gabarit = open(os.path.join(ICI, "gabarit.html"), encoding="utf-8").read()
    donnees = json.dumps(D, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")
    imgs = json.dumps(images, separators=(",", ":"))
    html = gabarit.replace("/*DONNEES*/null", donnees).replace("/*IMAGES*/null", imgs)
    html = html.replace("{{VERSION}}", "V%d" % D["meta"]["version"])
    open(SORTIE, "w", encoding="utf-8").write(html)
    return os.path.getsize(SORTIE)


def main():
    if "--sans-godot" not in sys.argv:
        if not extraire():
            sys.exit(1)
    D, images, bilan, sans = assembler()
    n = ecrire(D, images)
    print("catalogue V%d : %s (%.1f Mo)" % (D["meta"]["version"], SORTIE, n / 1e6))
    for k, v in bilan.items():
        print("  %s : %s" % (k, v))
    par_ile = collections.Counter(c["island"] for c in sans)
    print("  sans portrait, par île : " + ", ".join("%s %d" % kv for kv in par_ile.most_common()))


if __name__ == "__main__":
    main()
