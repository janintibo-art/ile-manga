#!/bin/bash
# Des images d'atelier d'Ysmara, la nouvelle planète (V222) : son sol et son ciel, sans le reste du jeu.
#     bash tests/outils/rendu_planete.sh DOSSIER [tout | cratere | jungle | jungle_nuit | desert | desert_canyon | banquise | banquise_nuit | recifs | bord | haut | espace | mycelia… | pogo | pogo_place | pogo_scene | pogo_haut | pogo_nuit | pogo_gens | glaciere_haut | glaciere_rue | glaciere_place | glaciere_patinoire | glaciere_maisons | glaciere_nuit | glaciere_grille]
# V256 : CALMES=0,0.5,1 : chaque vue une fois par réglage du grain du sol (la mousse, les récifs : `calme` de sol.gdshader).
# Il faut xvfb-run (un écran virtuel) : le rendu passe par OpenGL, pas par le moteur du jeu (Forward+).
# SOURCE : le dossier où prendre les scripts, les shaders et la carte de la planète (par défaut : le dépôt).
ICI="$(cd "$(dirname "$0")/../.." && pwd)"
SOURCE="${SOURCE:-$ICI}"
COPIE="${TESTS_COPIE:-/root/t38}"
GODOT="${TESTS_GODOT:-$HOME/gd/godot}"
OUT="$1"
QUOI="${2:-tout}"
mkdir -p "$OUT"
rm -f "$OUT"/*.png
mkdir -p "$COPIE/pcvr/scripts/planete_v222" "$COPIE/pcvr/shaders/planete_v222" "$COPIE/pcvr/data/planete_v222"
cp "$SOURCE"/pcvr/scripts/planete_v222/*.gd "$COPIE/pcvr/scripts/planete_v222/"
cp "$SOURCE"/pcvr/shaders/planete_v222/*.gdshader "$COPIE/pcvr/shaders/planete_v222/"
cp "$SOURCE"/pcvr/data/planete_v222/*.bin "$COPIE/pcvr/data/planete_v222/"
mkdir -p "$COPIE/pcvr/scripts/givres_v224" "$COPIE/pcvr/shaders/givres_v224"
cp "$SOURCE"/pcvr/scripts/givres_v224/*.gd "$COPIE/pcvr/scripts/givres_v224/"
cp "$SOURCE"/pcvr/shaders/givres_v224/*.gdshader "$COPIE/pcvr/shaders/givres_v224/"
[ -f "$SOURCE/pcvr/scripts/pnj/givres_habitants_v224.gd" ] && cp "$SOURCE/pcvr/scripts/pnj/givres_habitants_v224.gd" "$COPIE/pcvr/scripts/pnj/"
cp "$SOURCE/pcvr/scripts/sensations_v225.gd" "$COPIE/pcvr/scripts/"
# V257 : les Dignitaires de Haute-Gelée (leur corps, leurs fiches)
for f in pnj_blob_v257.gd blobs_habitants_v257.gd blobs_capitale_v261.gd blobs_monuments_v262.gd blobs_cour_v263.gd blobs_port_v264.gd pnj_azur_v56.gd pnj_v31.gd; do cp "$SOURCE/pcvr/scripts/pnj/$f" "$COPIE/pcvr/scripts/pnj/"; done
cp "$SOURCE/tests/outils/rendu_planete.gd" "$COPIE/pcvr/rendu_planete.gd"
cd "$COPIE" && flock /tmp/godot77.lock timeout "${DELAI:-900}" xvfb-run -a -s "-screen 0 1280x800x24" "$GODOT" --path pcvr \
  --rendering-method gl_compatibility --rendering-driver opengl3 --resolution "${TAILLE:-960x540}" --audio-driver Dummy --fixed-fps 30 \
  --script res://rendu_planete.gd -- "$OUT" "$QUOI" "${CALMES:-}" > "$OUT/journal.txt" 2>&1
grep -E "SCRIPT ERROR|Parse Error|ERROR|SHADER|error|RENDU" "$OUT/journal.txt" | grep -v OpenXR | head -40
rm -f "$COPIE/pcvr/rendu_planete.gd"
python3 - "$OUT" <<'PY'
import sys, glob, os
from PIL import Image, ImageDraw
out = sys.argv[1]
files = sorted(glob.glob(os.path.join(out, "*.png")))
if not files:
    print("aucune image")
    sys.exit(0)
w, h = Image.open(files[0]).size
cols = 3
rows = (len(files) + cols - 1) // cols
sheet = Image.new("RGB", (w * cols, h * rows), (0, 0, 0))
d = ImageDraw.Draw(sheet)
for i, f in enumerate(files):
    sheet.paste(Image.open(f).convert("RGB"), ((i % cols) * w, (i // cols) * h))
    d.rectangle(((i % cols) * w, (i // cols) * h, (i % cols) * w + 200, (i // cols) * h + 18), fill=(0, 0, 0))
    d.text(((i % cols) * w + 6, (i // cols) * h + 3), os.path.basename(f)[3:-4], fill=(255, 255, 255))
p = os.path.join(out, "planche_planete.jpg")
sheet.save(p, quality=88)
print(p)
PY
