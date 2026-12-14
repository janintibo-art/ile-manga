#!/usr/bin/env python3
"""Le paquet d'essai au casque pour la copie de contrôle : faire_vr.py NNN
jeu/scripts, jeu/shaders du dépôt + la sonde qui écoute (elle ne change aucun réglage) + project.godot de la
copie de contrôle (même réglages que la dernière fois : la comparaison reste propre).
Sortie : /mnt/user-data/outputs/maj.zip (à déposer dans Mondes_de_Travers_controle, puis 8_vr.bat).
V259 : ne dépend plus d'un dossier de travail d'une ancienne conversation : le project.godot de la copie de
contrôle est fabriqué depuis celui du dépôt (le nom « VR VNNN (controle) », les sauvegardes à part
« IleManga_controle », la sonde en autoload) ; c'est exactement ce qu'il y a sur le PC."""
import os
import re
import shutil
import sys
import tempfile
import zipfile

N = sys.argv[1]
src = "/root/ile-manga/pcvr"
base = os.path.join(tempfile.gettempdir(), f"vr{N}")
dst = base + "/jeu"
shutil.rmtree(base, ignore_errors=True)
os.makedirs(dst)
shutil.copytree(src + "/scripts", dst + "/scripts")
shutil.copytree(src + "/shaders", dst + "/shaders")
shutil.copytree(src + "/data/planete_v222", dst + "/data/planete_v222")
os.makedirs(dst + "/data/langues")
for f in ("en.json", "es.json"):
    shutil.copy(src + "/data/langues/" + f, dst + "/data/langues/" + f)
shutil.copy("/root/ile-manga/tests/memoire/outils/sonde_vr_ecoute.gd", dst + "/scripts/sonde_vr_controle.gd")
# V239 : l'image du saut vers Ysmara (lue directement par voyage.gd si elle n'est pas importée)
os.makedirs(dst + "/assets/textures/ui", exist_ok=True)
shutil.copy("/root/ile-manga/www/assets/textures/ui/saut_ysmara.jpg", dst + "/assets/textures/ui/saut_ysmara.jpg")
# V268 : l'image du saut vers Maréa (lue directement par voyage.gd si elle n'est pas importée)
shutil.copy("/root/ile-manga/www/assets/textures/ui/saut_marea.jpg", dst + "/assets/textures/ui/saut_marea.jpg")
# V249 : l'image des enseignes des boutiques de Néopolis (lue directement par neo/boutiques_v249.gd)
os.makedirs(dst + "/assets/textures/neo", exist_ok=True)
shutil.copy("/root/ile-manga/www/assets/textures/neo/boutiques_v249.png", dst + "/assets/textures/neo/boutiques_v249.png")
# V250 : dans les boutiques (textures/neo250) et les icônes des objets neufs (lues directement si pas importées ; V261 : la capitale des Blobs ; V262 : ses monuments)
import glob
os.makedirs(dst + "/assets/textures/neo250", exist_ok=True)
for f in glob.glob("/root/ile-manga/www/assets/textures/neo250/*.png"):
    shutil.copy(f, dst + "/assets/textures/neo250/" + os.path.basename(f))
os.makedirs(dst + "/assets/textures/items", exist_ok=True)
for ic in ("bague_jade", "bento", "bouquet_neo", "cafe_latte", "foulard_neo", "gateau_matcha", "gyoza", "jus_mangue", "manga_neo",
           "onigiri", "pain_melon", "pastilles_miel", "plateau_sushi", "robot_poche", "sirop_toux", "the_perles", "the_vert",
           "beignet_degel", "gel_crete", "disque_glace", "bonnet_glagla", "braise_degel", "couronne_grelot",
           "gelee_royale", "bonbon_nuage", "bulle_souvenir", "catalogue_dynastie", "carte_ciel", "medaille_goutte", "coupe_rebonds", "pot_sans_etiquette", "page_arrachee"):
    shutil.copy(f"/root/ile-manga/www/assets/textures/items/{ic}.png", dst + f"/assets/textures/items/{ic}.png")
# V264 : les images de l'extension Lunegarde (la cité des hommes-loups)
os.makedirs(dst + "/assets/textures/ext_lunegarde", exist_ok=True)
for f in glob.glob("/root/ile-manga/www/assets/textures/ext_lunegarde/*.png"):
    shutil.copy(f, dst + "/assets/textures/ext_lunegarde/" + os.path.basename(f))
# V251 : les sons des voitures flottantes (lus directement par sfx_v50 et neo_auto_v251 s'ils ne sont pas importés)
os.makedirs(dst + "/assets/sons/sfx", exist_ok=True)
for f in glob.glob("/root/ile-manga/www/assets/sons/sfx/*.ogg"):
    b = os.path.basename(f)
    if b.startswith(("glisseur_", "klaxon_neo_", "portiere_neo_", "grelottin_", "caisse_pousse_", "bloc_pousse_", "bloc_glisse_", "grelot_", "gros_grelot_", "aiguille_")):
        shutil.copy(f, dst + "/assets/sons/sfx/" + b)
pg = open(src + "/project.godot", encoding="utf-8").read()
pg, k1 = re.subn(r'config/name="Les Mondes de Travers VR V\d+"', f'config/name="Les Mondes de Travers VR V{N} (controle)"', pg)
pg, k2 = re.subn(r'config/custom_user_dir_name="IleManga"', 'config/custom_user_dir_name="IleManga_controle"', pg)
assert k1 == 1 and k2 == 1 and "[autoload]" not in pg
pg = pg.rstrip("\n") + '\n\n[autoload]\n\nSondeVrControle="*res://scripts/sonde_vr_controle.gd"\n'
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
