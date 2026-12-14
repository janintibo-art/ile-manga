#!/bin/bash
# Des images d'atelier de Maréa, la planète-océan (V268) : ses villages sur pilotis, ses bateaux, son ciel.
#     bash tests/outils/rendu_marea.sh DOSSIER [tout | un mot du nom d'une vue : haut, nuit, lagon, lanternes…]
# Il faut xvfb-run (un écran virtuel) : le rendu passe par OpenGL, pas par le moteur du jeu (Forward+).
ICI="$(cd "$(dirname "$0")/../.." && pwd)"
SOURCE="${SOURCE:-$ICI}"
COPIE="${TESTS_COPIE:-/root/t38}"
GODOT="${TESTS_GODOT:-$HOME/gd/godot}"
OUT="$1"
QUOI="${2:-tout}"
mkdir -p "$OUT"
rm -f "$OUT"/*.png
mkdir -p "$COPIE/pcvr/scripts/planete_v268" "$COPIE/pcvr/shaders/planete_v268"
cp "$SOURCE"/pcvr/scripts/planete_v268/*.gd "$COPIE/pcvr/scripts/planete_v268/"
cp "$SOURCE"/pcvr/shaders/planete_v268/*.gdshader "$COPIE/pcvr/shaders/planete_v268/"
cp "$SOURCE/tests/outils/rendu_marea.gd" "$COPIE/pcvr/rendu_marea.gd"
cd "$COPIE" && flock /tmp/godot77.lock timeout "${DELAI:-900}" xvfb-run -a -s "-screen 0 1280x800x24" "$GODOT" --path pcvr \
  --rendering-method gl_compatibility --rendering-driver opengl3 --resolution "${TAILLE:-960x540}" --audio-driver Dummy --fixed-fps 30 \
  --script res://rendu_marea.gd -- "$OUT" "$QUOI" > "$OUT/journal.txt" 2>&1
grep -E "SCRIPT ERROR|Parse Error|ERROR|SHADER|error|RENDU :" "$OUT/journal.txt" | grep -v OpenXR | head -40
rm -f "$COPIE/pcvr/rendu_marea.gd"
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
for s in range(0, len(files), 9):
    lot = files[s:s + 9]
    rows = (len(lot) + cols - 1) // cols
    sheet = Image.new("RGB", (w * cols, h * rows), (0, 0, 0))
    d = ImageDraw.Draw(sheet)
    for i, f in enumerate(lot):
        sheet.paste(Image.open(f).convert("RGB"), ((i % cols) * w, (i // cols) * h))
        d.rectangle(((i % cols) * w, (i // cols) * h, (i % cols) * w + 220, (i // cols) * h + 18), fill=(0, 0, 0))
        d.text(((i % cols) * w + 6, (i // cols) * h + 3), os.path.basename(f)[3:-4], fill=(255, 255, 255))
    p = os.path.join(out, "planche_marea_%d.jpg" % (s // 9 + 1))
    sheet.save(p, quality=88)
    print(p)
PY
