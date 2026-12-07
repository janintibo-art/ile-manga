#!/bin/bash
# V251 : les voitures flottantes de Néopolis, seules, au studio (OpenGL, approché) et une planche.
#     bash tests/outils/rendu_voitures.sh DOSSIER
DEPOT="$(cd "$(dirname "$0")/../.." && pwd)"
COPIE="${TESTS_COPIE:-/root/t38}"
GODOT="${TESTS_GODOT:-$HOME/gd/godot}"
OUT="$1"
mkdir -p "$OUT"
rm -f "$OUT"/*.png
(cd "$DEPOT" && git ls-files -m -o --exclude-standard pcvr www) | while read -r r; do
  [ -f "$DEPOT/$r" ] || continue
  mkdir -p "$(dirname "$COPIE/$r")"
  cmp -s "$DEPOT/$r" "$COPIE/$r" || cp "$DEPOT/$r" "$COPIE/$r"
done
cp "$DEPOT/tests/outils/rendu_voitures.gd" "$COPIE/pcvr/rendu_voitures.gd"
cd "$COPIE" && flock /tmp/godot77.lock timeout 900 xvfb-run -a -s "-screen 0 1280x800x24" "$GODOT" --path pcvr \
  --rendering-method gl_compatibility --rendering-driver opengl3 --resolution 1280x720 --audio-driver Dummy \
  --script res://rendu_voitures.gd -- "$OUT" 2>&1 | grep -E "SCRIPT ERROR|SHADER ERROR|Parse Error|ERROR: .*\.gd|ERROR: .*shader|RENDU|at: .*\.gd" | head -40
rm -f "$COPIE/pcvr/rendu_voitures.gd"
