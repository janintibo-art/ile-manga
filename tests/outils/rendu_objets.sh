#!/bin/bash
# V284 : des planches des modèles des objets du sac :  bash tests/outils/rendu_objets.sh DOSSIER [id1,id2,…]
ICI="$(cd "$(dirname "$0")/../.." && pwd)"
COPIE="${TESTS_COPIE:-/root/t38}"
GODOT="${TESTS_GODOT:-$HOME/gd/godot}"
mkdir -p "$1"
cp "$ICI"/pcvr/scripts/*.gd "$COPIE/pcvr/scripts/"
cp "$ICI/tests/outils/rendu_objets.gd" "$COPIE/pcvr/rendu_objets.gd"
cd "$COPIE" || exit 1
flock /tmp/godot77.lock timeout 600 xvfb-run -a -s "-screen 0 1600x1000x24" "$GODOT" --path pcvr --rendering-method gl_compatibility \
  --rendering-driver opengl3 --resolution 1500x880 --audio-driver Dummy --script res://rendu_objets.gd -- "--out=$1" ${2:+"--ids=$2"} > "$1/journal.txt" 2>&1
grep -E "VIDE|SCRIPT ERROR|Parse" "$1/journal.txt"
rm -f "$COPIE/pcvr/rendu_objets.gd"
