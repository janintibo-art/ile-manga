#!/bin/bash
# Des images d'atelier du Premier Palier du Gouffre (V238) : la Corniche, la Galerie des Lampes, la Salle des
# Échos, le Pont, la salle de la Sentinelle, la plaque.
#     bash tests/outils/rendu_palier.sh DOSSIER
# Il faut xvfb-run (un écran virtuel) : le rendu passe par OpenGL, pas par le moteur du jeu (Forward+).
ICI="$(cd "$(dirname "$0")/../.." && pwd)"
COPIE="${TESTS_COPIE:-/root/t38}"
GODOT="${TESTS_GODOT:-$HOME/gd/godot}"
OUT="$1"
mkdir -p "$OUT"
rm -f "$OUT"/*.png
cp "$ICI/pcvr/scripts/planete_v222/palier1.gd" "$COPIE/pcvr/scripts/planete_v222/"
cp "$ICI/pcvr/scripts/enigmes_v69.gd" "$COPIE/pcvr/scripts/"
cp "$ICI/tests/outils/rendu_palier.gd" "$COPIE/pcvr/rendu_palier.gd"
cd "$COPIE" && flock /tmp/godot77.lock timeout "${DELAI:-600}" xvfb-run -a -s "-screen 0 1280x800x24" "$GODOT" --path pcvr \
  --rendering-method gl_compatibility --rendering-driver opengl3 --resolution "${TAILLE:-1280x720}" --audio-driver Dummy --fixed-fps 30 \
  --script res://rendu_palier.gd -- "$OUT" > "$OUT/journal.txt" 2>&1
grep -E "SCRIPT ERROR|Parse Error|ERROR|at: |RENDU" "$OUT/journal.txt" | grep -v OpenXR | head -30
rm -f "$COPIE/pcvr/rendu_palier.gd"
python3 - "$OUT" <<'PY'
import sys, glob, os
from PIL import Image
out = sys.argv[1]
vis = sorted(glob.glob(os.path.join(out, "0*_*.png")))
if vis:
    ims = [Image.open(f).convert("RGB").resize((640, 360)) for f in vis]
    cols = 2
    rows = (len(ims) + cols - 1) // cols
    sheet = Image.new("RGB", (640 * cols, 360 * rows))
    for i, im in enumerate(ims):
        sheet.paste(im, ((i % cols) * 640, (i // cols) * 360))
    sheet.save(os.path.join(out, "palier.jpg"), quality=88)
    print(os.path.join(out, "palier.jpg"))
PY
