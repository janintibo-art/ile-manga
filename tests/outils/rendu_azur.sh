#!/bin/bash
# Des images d'atelier du vrai Port-Azur, la nuit (V283) : le phare, sa galerie, la garde du chapitre 1.
#     bash tests/outils/rendu_azur.sh DOSSIER [phare | boire | grand | eclat | monocle | loin …]
# Forward+ (comme le jeu) sur le Vulkan logiciel : apt-get install -y mesa-vulkan-drivers xvfb. Une minute à
# quatre par scène (la première image compile les shaders). Un seul Godot à la fois (le verrou).
ICI="$(cd "$(dirname "$0")/../.." && pwd)"
COPIE="${TESTS_COPIE:-/root/t38}"
GODOT="${TESTS_GODOT:-$HOME/gd/godot}"
OUT="$1"
shift
mkdir -p "$OUT"
cp "$ICI"/pcvr/scripts/*.gd "$COPIE/pcvr/scripts/"
cp "$ICI"/pcvr/scripts/histoire/*.gd "$COPIE/pcvr/scripts/histoire/"
cp "$ICI"/pcvr/shaders/*.gdshader "$COPIE/pcvr/shaders/"
cp "$ICI/tests/outils/rendu_azur.gd" "$COPIE/pcvr/rendu_azur.gd"
cd "$COPIE" || exit 1
for sc in "${@:-phare}"; do
  flock /tmp/godot77.lock timeout "${DELAI:-1500}" xvfb-run -a -s "-screen 0 1280x800x24" "$GODOT" --path pcvr \
    --rendering-method forward_plus --rendering-driver vulkan --resolution "${TAILLE:-1280x720}" --fixed-fps 10 --audio-driver Dummy \
    --script res://rendu_azur.gd -- "--out=$OUT" "--scene=$sc" > "$OUT/journal_$sc.txt" 2>&1
  grep -E "PHOTO|SCRIPT ERROR|Parse Error|SHADER" "$OUT/journal_$sc.txt"
done
rm -f "$COPIE/pcvr/rendu_azur.gd"
