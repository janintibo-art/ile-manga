#!/usr/bin/env python3
"""Le paquet de photos pour la copie de contrôle : faire_photos.py LISTE.json SORTIE.zip [VR.zip]
jeu/scripts, jeu/shaders, jeu/data du dépôt ; puis main.gd (avec l'outil de photos), project.godot et la liste
fabriqués par tests/outils/photos_pc.py.
V266 : avec VR.zip (le paquet du casque, faire_vr.py), on part de lui : le jeu entier à jour, images et sons
compris (la copie de contrôle peut ne pas avoir déballé le dernier paquet du casque), puis main.gd,
project.godot et la liste des photos par-dessus. Après les photos, redéposer le paquet du casque."""
import os, shutil, subprocess, sys, zipfile
S = "/home/claude/photos_travail"   # V279 : un dossier de travail à soi, plus celui d'une ancienne conversation
liste, out = sys.argv[1], sys.argv[2]
vr = sys.argv[3] if len(sys.argv) > 3 else ""
src = "/root/ile-manga/pcvr"
base = S + "/photos_paquet"
dst = base + "/jeu"
shutil.rmtree(base, ignore_errors=True)
os.makedirs(dst)
if vr:
    with zipfile.ZipFile(vr) as zv:
        zv.extractall(base)
else:
    shutil.copytree(src + "/scripts", dst + "/scripts")
    shutil.copytree(src + "/shaders", dst + "/shaders")
    shutil.copytree(src + "/data/planete_v222", dst + "/data/planete_v222")
    os.makedirs(dst + "/data/langues")
    for f in ("en.json", "es.json"):
        shutil.copy(src + "/data/langues/" + f, dst + "/data/langues/" + f)
tmp = S + "/photos_sortie"
shutil.rmtree(tmp, ignore_errors=True)
subprocess.check_call([sys.executable, "/root/ile-manga/tests/outils/photos_pc.py", tmp, liste])
shutil.copy(tmp + "/main.gd", dst + "/scripts/main.gd")
shutil.copy(tmp + "/project.godot", dst + "/project.godot")
shutil.copy(tmp + "/photos_liste.json", base + "/photos_liste.json")
if os.path.exists(out):
    os.remove(out)
n = 0
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for racine, dossiers, fichiers in os.walk(base):
        dossiers.sort()
        rel = os.path.relpath(racine, base)
        if rel != ".":
            z.write(racine, rel + "/")
        for f in sorted(fichiers):
            if f.endswith(".uid") or f.endswith(".import"):
                continue
            p = os.path.join(racine, f)
            z.write(p, os.path.relpath(p, base))
            n += 1
print(out, n, "fichiers", os.path.getsize(out) // 1024, "Ko")
