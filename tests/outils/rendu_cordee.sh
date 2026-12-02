#!/bin/bash
# Des images d'atelier de la cordée de Vertige (V237) : les sept Sondeurs en compagnons, armés.
#     bash tests/outils/rendu_cordee.sh DOSSIER [jour | nuit]
# Il faut xvfb-run (un écran virtuel) : le rendu passe par OpenGL, pas par le moteur du jeu (Forward+).
ICI="$(cd "$(dirname "$0")/../.." && pwd)"
COPIE="${TESTS_COPIE:-/root/t38}"
GODOT="${TESTS_GODOT:-$HOME/gd/godot}"
OUT="$1"
QUOI="${2:-jour}"
mkdir -p "$OUT"
rm -f "$OUT"/*.png
cp "$ICI/pcvr/scripts/pnj/pnj_eclat_v236.gd" "$ICI/pcvr/scripts/pnj/eclats_habitants_v236.gd" "$ICI/pcvr/scripts/pnj/sondeurs_textes_v237.gd" "$COPIE/pcvr/scripts/pnj/"
cp "$ICI/pcvr/scripts/allie_v71.gd" "$ICI/pcvr/scripts/allie_eclat_v237.gd" "$COPIE/pcvr/scripts/"
cp "$ICI/tests/outils/rendu_cordee.gd" "$COPIE/pcvr/rendu_cordee.gd"
cd "$COPIE" && flock /tmp/godot77.lock timeout "${DELAI:-600}" xvfb-run -a -s "-screen 0 1280x800x24" "$GODOT" --path pcvr \
  --rendering-method gl_compatibility --rendering-driver opengl3 --resolution "${TAILLE:-1280x720}" --audio-driver Dummy --fixed-fps 30 \
  --script res://rendu_cordee.gd -- "$OUT" "$QUOI" > "$OUT/journal.txt" 2>&1
grep -E "SCRIPT ERROR|Parse Error|ERROR|at: |RENDU [0-9]+ " "$OUT/journal.txt" | grep -v OpenXR | head -30
rm -f "$COPIE/pcvr/rendu_cordee.gd"
python3 - "$OUT" <<'PY'
import sys, glob, os
from PIL import Image
out = sys.argv[1]
vis = sorted(glob.glob(os.path.join(out, "1*_*.png")))
if vis:
    ims = [Image.open(f).convert("RGB").crop((340, 0, 940, 720)).resize((250, 300)) for f in vis]
    cols = 7
    rows = (len(ims) + cols - 1) // cols
    sheet = Image.new("RGB", (250 * cols, 300 * rows))
    for i, im in enumerate(ims):
        sheet.paste(im, ((i % cols) * 250, (i // cols) * 300))
    sheet.save(os.path.join(out, "sondeurs.jpg"), quality=88)
    print(os.path.join(out, "sondeurs.jpg"))
PY
