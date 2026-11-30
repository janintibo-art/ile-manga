#!/bin/bash
# Des images d'atelier des Givrés, le peuple du héros (V224) : une rangée de personnages et leurs visages.
#     bash tests/outils/rendu_givres.sh DOSSIER
# Il faut xvfb-run (un écran virtuel) : le rendu passe par OpenGL, pas par le moteur du jeu (Forward+).
ICI="$(cd "$(dirname "$0")/../.." && pwd)"
SOURCE="${SOURCE:-$ICI}"
COPIE="${TESTS_COPIE:-/root/t38}"
GODOT="${TESTS_GODOT:-$HOME/gd/godot}"
OUT="$1"
mkdir -p "$OUT"
rm -f "$OUT"/*.png
mkdir -p "$COPIE/pcvr/scripts/givres_v224" "$COPIE/pcvr/shaders/givres_v224"
cp "$SOURCE"/pcvr/scripts/givres_v224/*.gd "$COPIE/pcvr/scripts/givres_v224/"
cp "$SOURCE"/pcvr/shaders/givres_v224/*.gdshader "$COPIE/pcvr/shaders/givres_v224/"
[ -f "$SOURCE/pcvr/scripts/pnj/givres_habitants_v224.gd" ] && cp "$SOURCE/pcvr/scripts/pnj/givres_habitants_v224.gd" "$COPIE/pcvr/scripts/pnj/"
cp "$SOURCE/tests/outils/rendu_givres.gd" "$COPIE/pcvr/rendu_givres.gd"
cd "$COPIE" && flock /tmp/godot77.lock timeout "${DELAI:-600}" xvfb-run -a -s "-screen 0 1280x800x24" "$GODOT" --path pcvr \
  --rendering-method gl_compatibility --rendering-driver opengl3 --resolution "${TAILLE:-1280x720}" --audio-driver Dummy --fixed-fps 30 \
  --script res://rendu_givres.gd -- "$OUT" > "$OUT/journal.txt" 2>&1
grep -E "SCRIPT ERROR|Parse Error|ERROR|SHADER|error|RENDU" "$OUT/journal.txt" | grep -v OpenXR | head -30
rm -f "$COPIE/pcvr/rendu_givres.gd"
python3 - "$OUT" <<'PY'
import sys, glob, os
from PIL import Image
out = sys.argv[1]
vis = sorted(glob.glob(os.path.join(out, "*visage*.png")))
if vis:
    ims = [Image.open(f).convert("RGB").crop((340, 60, 940, 660)).resize((300, 300)) for f in vis]
    cols = 5
    rows = (len(ims) + cols - 1) // cols
    sheet = Image.new("RGB", (300 * cols, 300 * rows))
    for i, im in enumerate(ims):
        sheet.paste(im, ((i % cols) * 300, (i // cols) * 300))
    sheet.save(os.path.join(out, "visages.jpg"), quality=88)
    print(os.path.join(out, "visages.jpg"))
PY
