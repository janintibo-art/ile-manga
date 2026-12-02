#!/bin/bash
# Des images d'atelier des Éclats de Vertige (V236) : le rang des habitants et leurs visages.
#     bash tests/outils/rendu_eclats.sh DOSSIER [jour | nuit]
# Il faut xvfb-run (un écran virtuel) : le rendu passe par OpenGL, pas par le moteur du jeu (Forward+).
ICI="$(cd "$(dirname "$0")/../.." && pwd)"
COPIE="${TESTS_COPIE:-/root/t38}"
GODOT="${TESTS_GODOT:-$HOME/gd/godot}"
OUT="$1"
QUOI="${2:-jour}"
mkdir -p "$OUT"
rm -f "$OUT"/*.png
cp "$ICI/pcvr/scripts/pnj/pnj_eclat_v236.gd" "$ICI/pcvr/scripts/pnj/eclats_habitants_v236.gd" "$COPIE/pcvr/scripts/pnj/"
cp "$ICI/tests/outils/rendu_eclats.gd" "$COPIE/pcvr/rendu_eclats.gd"
cd "$COPIE" && flock /tmp/godot77.lock timeout "${DELAI:-600}" xvfb-run -a -s "-screen 0 1280x800x24" "$GODOT" --path pcvr \
  --rendering-method gl_compatibility --rendering-driver opengl3 --resolution "${TAILLE:-1280x720}" --audio-driver Dummy --fixed-fps 30 \
  --script res://rendu_eclats.gd -- "$OUT" "$QUOI" > "$OUT/journal.txt" 2>&1
grep -E "SCRIPT ERROR|Parse Error|ERROR|at: |RENDU [0-9]+ " "$OUT/journal.txt" | grep -v OpenXR | head -30
rm -f "$COPIE/pcvr/rendu_eclats.gd"
python3 - "$OUT" <<'PY'
import sys, glob, os
from PIL import Image
out = sys.argv[1]
vis = sorted(glob.glob(os.path.join(out, "1*_*.png")))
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
