#!/bin/bash
# Des images d'atelier de la Glacière de Pogo-les-Glaces, premier étage (V253), sans le reste du jeu.
#     bash tests/outils/rendu_glaciere.sh DOSSIER [tout | caves_palier | caves_escalier | caves_sardines | caves_sardines_haut | caves_sardines_resolu | caves_couloir | caves_glaces | caves_nid | caves_bonnets | caves_grande | caves_fond | caves_bouchon | caves2_arrivee | caves2_lac | caves2_lac_haut | caves2_galerie | caves2_miroirs | caves2_trone | caves2_trone_haut]
# Il faut xvfb-run (un écran virtuel) : le rendu passe par OpenGL, pas par le moteur du jeu (Forward+).
# La copie de travail (TESTS_COPIE, /root/t38) doit être à jour (python3 tests/lancer.py la recopie).
ICI="$(cd "$(dirname "$0")/../.." && pwd)"
COPIE="${TESTS_COPIE:-/root/t38}"
GODOT="${TESTS_GODOT:-$HOME/gd/godot}"
OUT="$1"
QUOI="${2:-tout}"
mkdir -p "$OUT"
rm -f "$OUT"/*.png
cp "$ICI/tests/outils/rendu_glaciere.gd" "$COPIE/pcvr/rendu_glaciere.gd"
cd "$COPIE" && flock /tmp/godot77.lock timeout "${DELAI:-600}" xvfb-run -a -s "-screen 0 1280x800x24" "$GODOT" --path pcvr \
  --rendering-method gl_compatibility --rendering-driver opengl3 --resolution "${TAILLE:-960x540}" --audio-driver Dummy --fixed-fps 30 \
  --script res://rendu_glaciere.gd -- "$OUT" "$QUOI" > "$OUT/journal.txt" 2>&1
grep -E "SCRIPT ERROR|Parse Error|ERROR|SHADER|RENDU" "$OUT/journal.txt" | grep -v OpenXR | head -40
rm -f "$COPIE/pcvr/rendu_glaciere.gd"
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
    d.rectangle(((i % cols) * w, (i // cols) * h, (i % cols) * w + 220, (i // cols) * h + 18), fill=(0, 0, 0))
    d.text(((i % cols) * w + 6, (i // cols) * h + 3), os.path.basename(f)[3:-4], fill=(255, 255, 255))
p = os.path.join(out, "planche_glaciere.jpg")
sheet.save(p, quality=88)
print(p)
PY
