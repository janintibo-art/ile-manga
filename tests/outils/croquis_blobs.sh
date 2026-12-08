#!/bin/bash
# V257 (croquis) : trois allures possibles pour les Blobs de l'île flottante d'Ysmara (A les Gelées,
# B les Dignitaires, C les Anciens) : pour chacune, le rang (habitant, garde, ministre, souverain), l'habitant
# de près, le souverain de près.
#     bash tests/outils/croquis_blobs.sh DOSSIER
# Il faut xvfb-run (un écran virtuel) : le rendu passe par OpenGL, pas par le moteur du jeu (Forward+).
ICI="$(cd "$(dirname "$0")/../.." && pwd)"
COPIE="${TESTS_COPIE:-/root/t38}"
GODOT="${TESTS_GODOT:-$HOME/gd/godot}"
OUT="$1"
mkdir -p "$OUT"
rm -f "$OUT"/*.png
cp "$ICI/tests/outils/croquis_blobs.gd" "$COPIE/pcvr/croquis_blobs.gd"
cd "$COPIE" && flock /tmp/godot77.lock timeout "${DELAI:-600}" xvfb-run -a -s "-screen 0 1280x800x24" "$GODOT" --path pcvr \
  --rendering-method gl_compatibility --rendering-driver opengl3 --resolution "${TAILLE:-1280x720}" --audio-driver Dummy --fixed-fps 30 \
  --script res://croquis_blobs.gd -- "$OUT" > "$OUT/journal.txt" 2>&1
grep -E "SCRIPT ERROR|Parse Error|ERROR|at: |RENDU " "$OUT/journal.txt" | grep -v OpenXR | head -30
rm -f "$COPIE/pcvr/croquis_blobs.gd"
