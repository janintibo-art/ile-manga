#!/usr/bin/env python3
"""Le paquet d'essai au casque pour la copie de contrôle : faire_vr.py NNN
jeu/scripts, jeu/shaders du dépôt + la sonde qui écoute (elle ne change aucun réglage) + project.godot de la
copie de contrôle (même réglages que la dernière fois : la comparaison reste propre)."""
import os
import shutil
import sys
import zipfile

S = "/tmp/claude-0/-home-claude/c04ef94c-736f-5d07-973d-ac07388850cd/scratchpad"
N = sys.argv[1]
src = "/root/ile-manga/pcvr"
base = f"{S}/vr{N}"
dst = base + "/jeu"
shutil.rmtree(base, ignore_errors=True)
os.makedirs(dst)
shutil.copytree(src + "/scripts", dst + "/scripts")
shutil.copytree(src + "/shaders", dst + "/shaders")
shutil.copytree(src + "/data/planete_v222", dst + "/data/planete_v222")
os.makedirs(dst + "/data/langues")
for f in ("en.json", "es.json"):
    shutil.copy(src + "/data/langues/" + f, dst + "/data/langues/" + f)
shutil.copy(S + "/sonde_vr_ecoute.gd", dst + "/scripts/sonde_vr_controle.gd")
# V239 : l'image du saut vers Ysmara (lue directement par voyage.gd si elle n'est pas importée)
os.makedirs(dst + "/assets/textures/ui", exist_ok=True)
shutil.copy("/root/ile-manga/www/assets/textures/ui/saut_ysmara.jpg", dst + "/assets/textures/ui/saut_ysmara.jpg")
pg = open(S + "/vr217/jeu/project.godot", encoding="utf-8").read()
assert pg.count("VR V217 (controle)") == 1
pg = pg.replace("VR V217 (controle)", f"VR V{N} (controle)")
assert 'custom_user_dir_name="IleManga_controle"' in pg and "SondeVrControle" in pg
open(dst + "/project.godot", "w", encoding="utf-8").write(pg)
os.makedirs("/mnt/user-data/outputs", exist_ok=True)
out = "/mnt/user-data/outputs/maj.zip"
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
            z.write(os.path.join(racine, f), os.path.join(rel, f))
            n += 1
print(out, n, "fichiers", os.path.getsize(out) // 1024, "Ko")
