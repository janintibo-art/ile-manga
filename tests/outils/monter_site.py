#!/usr/bin/env python3
"""Le site du jeu (V221) : monte un film pris sur le PC par tests/outils/films_pc.gd.

    python3 tests/outils/monter_site.py FILM.avi SORTIE_SANS_EXTENSION [options]

Le film écrit par Godot (60 images par seconde, des images jpg collées bout à bout, très lourd) contient
l'écran de chargement, du noir (l'attente, sous le voile), le plan, puis du noir. On retrouve le plan entre
les deux derniers noirs, et on en tire :
  - SORTIE.mp4 : 1080p, 30 images par seconde (chaque image est la moyenne de deux images du film : le
    flou de mouvement d'une vraie caméra), le son du jeu, un fondu au début et à la fin ;
  - SORTIE_720.mp4 : la même en 720p, sans le son (pour une vidéo de fond qui tourne en boucle) ;
  - SORTIE.jpg : l'affiche (une image du plan), si --affiche INSTANT est donné.
Options : --debut S, --fin S (rogner le plan, en secondes depuis son début), --fondu S (0.5),
--muet (pas de son), --qualite N (crf du 1080p, 20), --affiche S.
Il faut ffmpeg.
"""
import os
import re
import subprocess
import sys


def lancer(args, lire_erreur=False):
    r = subprocess.run(args, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, errors="replace")
    if r.returncode != 0 and not lire_erreur:
        print(r.stderr[-2000:])
        raise SystemExit("ffmpeg a échoué : " + " ".join(args[:6]) + " …")
    return r.stderr if lire_erreur else r.stdout


def duree_de(film):
    out = lancer(["ffprobe", "-v", "error", "-show_entries", "format=duration:stream=codec_type,width,height,r_frame_rate",
                  "-of", "default=nw=1", film])
    d = float(re.search(r"duration=([0-9.]+)", out).group(1))
    return d, out


def noirs(film):
    """Les passages noirs du film : [(début, fin), …] en secondes (le voile est d'un noir pur)."""
    err = lancer(["ffmpeg", "-hide_banner", "-i", film, "-vf", "blackdetect=d=0.08:pix_th=0.03:pic_th=0.995", "-an", "-f", "null", "-"], True)
    l = []
    for m in re.finditer(r"black_start:([0-9.]+) black_end:([0-9.]+)", err):
        l.append((float(m.group(1)), float(m.group(2))))
    return l


def reparer(film):
    """V239 : Godot plante parfois en se fermant, après la dernière image : l'AVI n'a pas son index, et
    ffprobe ne connaît pas sa durée. On le recopie tel quel dans un mkv (sans réencoder), qui l'a."""
    out = lancer(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "default=nw=1", film])
    if re.search(r"duration=[0-9.]+", out):
        return film
    neuf = os.path.splitext(film)[0] + "_repare.mkv"
    lancer(["ffmpeg", "-v", "error", "-y", "-i", film, "-c", "copy", neuf])
    print("film sans index (Godot a planté en sortant) : recopié dans", neuf)
    return neuf


def plan(film):
    """Le plan : (début, fin) en secondes, entre les deux derniers noirs."""
    total, _ = duree_de(film)
    n = noirs(film)
    if not n:
        return 0.0, total
    # le dernier noir va jusqu'à la fin du film (à une image près) : le plan finit où il commence
    if n[-1][1] >= total - 0.2:
        fin = n[-1][0]
        debut = n[-2][1] if len(n) >= 2 else 0.0
    else:
        fin = total
        debut = n[-1][1]
    return debut, fin


def main():
    if len(sys.argv) < 3:
        print(__doc__)
        return 1
    film, sortie = sys.argv[1], sys.argv[2]
    film = reparer(film)
    opt = {"--debut": 0.0, "--fin": 0.0, "--fondu": 0.5, "--qualite": 20.0, "--affiche": -1.0}
    muet = "--muet" in sys.argv
    a = sys.argv[3:]
    for i, k in enumerate(a):
        if k in opt:
            opt[k] = float(a[i + 1])
    total, infos = duree_de(film)
    d0, d1 = plan(film)
    print("film %.2f s ; le plan : de %.2f à %.2f s (%.2f s)" % (total, d0, d1, d1 - d0))
    # (une image de marge de chaque côté : jamais un bout de voile dans le plan)
    d0 += 2.0 / 60.0 + opt["--debut"]
    d1 -= 2.0 / 60.0
    if opt["--fin"] > 0.0:
        d1 = min(d1, d0 - opt["--debut"] + opt["--fin"])
    dur = d1 - d0
    if dur < 0.5:
        raise SystemExit("plan trop court (%.2f s) : le film est-il complet ?" % dur)
    fd = opt["--fondu"]
    son = (not muet) and "codec_type=audio" in infos
    image = "tmix=frames=2:weights='1 1',fps=30,%%s,fade=t=in:st=0:d=%.2f,fade=t=out:st=%.2f:d=%.2f,format=yuv420p" % (fd, dur - fd, fd)
    base = ["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-ss", "%.3f" % d0, "-t", "%.3f" % dur, "-i", film]
    grand = base + ["-vf", image % "scale=1920:1080:flags=lanczos", "-c:v", "libx264", "-preset", "slow", "-crf", "%d" % opt["--qualite"],
                    "-profile:v", "high", "-movflags", "+faststart"]
    if son:
        grand += ["-af", "afade=t=in:d=%.2f,afade=t=out:st=%.2f:d=%.2f" % (fd, dur - fd - 0.3, fd + 0.3), "-c:a", "aac", "-b:a", "128k"]
    else:
        grand += ["-an"]
    lancer(grand + [sortie + ".mp4"])
    lancer(base + ["-vf", image % "scale=1280:720:flags=lanczos", "-c:v", "libx264", "-preset", "slow", "-crf", "24", "-profile:v", "high",
                   "-movflags", "+faststart", "-an", sortie + "_720.mp4"])
    if opt["--affiche"] >= 0.0:
        lancer(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-ss", "%.3f" % (d0 + opt["--affiche"]), "-i", film, "-frames:v", "1",
                "-vf", "scale=1920:1080:flags=lanczos", "-q:v", "2", sortie + ".jpg"])
    for ext in (".mp4", "_720.mp4"):
        print("%s : %.1f Mo" % (sortie + ext, os.path.getsize(sortie + ext) / 1e6))
    return 0


if __name__ == "__main__":
    sys.exit(main())
