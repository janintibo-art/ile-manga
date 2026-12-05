#!/bin/bash
# Une image d'atelier des petits objets de dehors (V247, prises_v247) et la planche qui les rassemble.
#     bash tests/outils/rendu_prises.sh DOSSIER
# Il faut xvfb-run (un écran virtuel) : le rendu passe par OpenGL, pas par le moteur du jeu (Forward+).
ICI="$(cd "$(dirname "$0")/../.." && pwd)"
COPIE="${TESTS_COPIE:-/root/t38}"
GODOT="${TESTS_GODOT:-$HOME/gd/godot}"
OUT="$1"
mkdir -p "$OUT"
rm -f "$OUT"/*.png
cp "$ICI/pcvr/scripts/prises_v247.gd" "$COPIE/pcvr/scripts/prises_v247.gd"
cp "$ICI/tests/outils/rendu_prises.gd" "$COPIE/pcvr/rendu_prises.gd"
cd "$COPIE" && flock /tmp/godot77.lock timeout 600 xvfb-run -a -s "-screen 0 1280x800x24" "$GODOT" --path pcvr \
  --rendering-method gl_compatibility --rendering-driver opengl3 --resolution 1280x720 --audio-driver Dummy --fixed-fps 30 \
  --script res://rendu_prises.gd -- "$OUT" > "$OUT/journal.txt" 2>&1
grep -E "SCRIPT ERROR|Parse Error|RENDU" "$OUT/journal.txt" | head
rm -f "$COPIE/pcvr/rendu_prises.gd"
python3 - "$OUT" <<'PY'
import sys, glob, os
from PIL import Image
out = sys.argv[1]
fs = sorted(f for f in glob.glob(os.path.join(out, "*.png")) if not f.endswith("00_tous.png"))
if fs:
    ims = [Image.open(f).convert("RGB").resize((426, 240)) for f in fs]
    sheet = Image.new("RGB", (426 * 4, 240 * ((len(ims) + 3) // 4)))
    for i, im in enumerate(ims):
        sheet.paste(im, ((i % 4) * 426, (i // 4) * 240))
    sheet.save(os.path.join(out, "planche.jpg"), quality=88)
    print(os.path.join(out, "planche.jpg"))
PY
