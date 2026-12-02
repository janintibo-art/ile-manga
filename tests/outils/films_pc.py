#!/usr/bin/env python3
"""Le site du jeu (V221) : prépare ce qu'on dépose dans le dossier Mondes_de_Travers_controle du PC de
l'auteur pour prendre les photos et les films du site avec le vrai jeu.

    python3 tests/outils/films_pc.py LISTE.json [SORTIE]

SORTIE (par défaut /mnt/user-data/outputs) reçoit :
  - site.zip : jeu/scripts et jeu/shaders du dépôt ; jeu/scripts/main.gd (celui du dépôt, puis
    tests/series/_commun.gd et tests/outils/films_pc.gd, comme une série) ; jeu/project.godot (sauvegardes
    à part, fenêtre sans bord, réglages du film) ; site_liste.json (la liste) ;
  - 9_site.bat : sur le PC, il déballe site.zip, lance le jeu une fois pour les photos, puis une fois par
    film (Godot écrit le film lui-même, image par image), et remet la copie du jeu comme avant.
Sur le PC : les photos dans films/<dossier> (et toutes ensemble dans films/<dossier>.zip), les films dans
films/<nom>.avi, le journal dans journaux/site.txt. Le montage : tests/outils/monter_site.py.
"""
import json
import os
import re
import sys
import zipfile

ICI = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(ICI))
GODOT = r'"%~dp0..\Godot_v4.7.2-stable_win64_console.exe"'


def lire(p):
    return open(p, encoding="utf-8").read()


def main_gd():
    commun = lire(os.path.join(REPO, "tests/series/_commun.gd"))
    # le voile noir dès le lancement de la partie : les images d'attente ne pèsent rien dans le film
    avant = "\t_t_serie = Time.get_ticks_msec()\n"
    assert commun.count(avant) == 1
    commun = commun.replace(avant, avant + "\t_fp_voiler(true)\n")
    return lire(os.path.join(REPO, "pcvr/scripts/main.gd")) + "\n\n" + commun + "\n\n" + lire(os.path.join(ICI, "films_pc.gd"))


def projet(qualite):
    p = lire(os.path.join(REPO, "pcvr/project.godot"))
    p = re.sub(r'config/custom_user_dir_name="[^"]*"', 'config/custom_user_dir_name="IleManga_controle"', p)
    p = re.sub(r'config/name="([^"]*)"', r'config/name="\1 (controle)"', p, count=1)
    # une fenêtre sans bord : elle tient tout entière dans un écran de sa taille
    assert p.count('window/stretch/mode="canvas_items"\n') == 1
    p = p.replace('window/stretch/mode="canvas_items"\n', 'window/stretch/mode="canvas_items"\nwindow/size/borderless=true\n')
    assert "\n[editor]\n" not in p
    p += "\n[editor]\n\nmovie_writer/mjpeg_quality=%s\nmovie_writer/disable_vsync=true\n" % qualite
    return p


def bat(films, taille, ips, dossier):
    # (les photos en une seule archive : le pont vers le PC ne prend que cinquante fichiers à la fois)
    archive = '"%SystemRoot%\\System32\\tar.exe" -a -c -f films\\' + dossier + ".zip -C films " + dossier + " >> journaux\\site_maj.txt 2>&1"
    l = ["@echo off", 'cd /d "%~dp0"', "if not exist journaux mkdir journaux", "if not exist films mkdir films",
         "if not exist site.zip (", "  echo Il manque site.zip dans ce dossier.", "  pause", "  exit /b 1", ")",
         "echo Mise en place de l'outil du site...",
         r'"%SystemRoot%\System32\tar.exe" -xf site.zip -C . > journaux\site_maj.txt 2>&1',
         r"> journaux\site.txt echo debut %date% %time%",
         "echo.",
         "echo Les photos du site : le jeu passe d'un endroit a l'autre tout seul, puis se ferme. Ne touchez a rien.",
         GODOT + r' --path "%~dp0jeu" --xr-mode off --audio-driver Dummy --resolution ' + taille
         + r" --position 0,0 -- plan=photos >> journaux\site.txt 2>&1",
         r">> journaux\site.txt echo PHOTOS_FIN %errorlevel% %date% %time%", archive]
    if films:
        l += ["for %%p in (" + " ".join(films) + ") do (",
              "  echo Le film %%p : le jeu se relance, filme, puis se ferme...",
              "  " + GODOT + r' --path "%~dp0jeu" --xr-mode off --resolution ' + taille + " --position 0,0 --fixed-fps "
              + str(ips) + r' --write-movie "%~dp0films\%%p.avi" -- plan=%%p >> journaux\site.txt 2>&1',
              r"  >> journaux\site.txt echo FILM_FIN %%p %errorlevel% %date% %time%",
              ")"]
        l += [archive]
    l += ["rem la copie du jeu redevient ce qu'elle etait (le dernier paquet applique), sauf si un paquet attend deja",
          r'if not exist maj.zip if exist journaux\maj_appliquee.zip "%SystemRoot%\System32\tar.exe" -xf journaux\maj_appliquee.zip -C . >> journaux\site_maj.txt 2>&1',
          r">> journaux\site.txt echo FINI %date% %time%",
          "echo.", "echo C'est fini. Vous pouvez fermer cette fenetre.", "pause", ""]
    return "\r\n".join(l)


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 1
    liste = json.load(open(sys.argv[1], encoding="utf-8"))
    sortie = sys.argv[2] if len(sys.argv) > 2 else "/mnt/user-data/outputs"
    os.makedirs(sortie, exist_ok=True)
    films = [str(f["nom"]) for f in liste.get("films", [])]
    for nom in films:
        assert re.fullmatch(r"[a-z0-9_]+", nom), nom
    z = os.path.join(sortie, "site.zip")
    if os.path.exists(z):
        os.remove(z)
    n = 0
    with zipfile.ZipFile(z, "w", zipfile.ZIP_DEFLATED) as zf:
        for dossier in ("scripts", "shaders"):
            base = os.path.join(REPO, "pcvr", dossier)
            for racine, dossiers, fichiers in os.walk(base):
                dossiers.sort()
                for f in sorted(fichiers):
                    if f.endswith(".uid") or f.endswith(".import"):
                        continue
                    rel = os.path.relpath(os.path.join(racine, f), os.path.join(REPO, "pcvr"))
                    if rel == os.path.join("scripts", "main.gd"):
                        continue
                    zf.write(os.path.join(racine, f), os.path.join("jeu", rel))
                    n += 1
        zf.writestr("jeu/scripts/main.gd", main_gd())
        zf.writestr("jeu/project.godot", projet(liste.get("qualite_film", 0.8)))
        zf.writestr("site_liste.json", json.dumps(liste, ensure_ascii=False, indent=1))
    with open(os.path.join(sortie, "9_site.bat"), "w", encoding="ascii", newline="") as f:
        dossier = str(liste.get("dossier", "site"))
        assert re.fullmatch(r"[a-z0-9_]+", dossier), dossier
        f.write(bat(films, str(liste.get("taille", "1920x1080")), int(liste.get("images_par_seconde", 60)), dossier))
    print("%s : %d fichiers, %d Ko ; %d photos, %d films (%s) ; %s" % (
        z, n + 3, os.path.getsize(z) // 1024, len(liste.get("photos", [])), len(films), " ".join(films),
        os.path.join(sortie, "9_site.bat")))
    return 0


if __name__ == "__main__":
    sys.exit(main())
