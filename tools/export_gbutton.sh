#!/bin/sh
# Export the simple button (standard Grove Button, cable on top): printable STLs (stl/) and the parts
# in mounting position, as base64 binary STL for the website and the plate generator (modelli/pulsante/).
# Run from the project root after every change to scad/grove_button_module.scad.
set -e
cd "$(dirname "$0")/.."
SCAD=scad/grove_button_module.scad
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
mkdir -p modelli/pulsante
for p in cover cap frame; do
    openscad --export-format=binstl -o "stl/grove_button_$p.stl" -D "part=\"$p\"" "$SCAD"
done
for n in plate pcb switch socket cable cover frame rivets cap; do
    openscad --export-format=binstl -o "$TMP/$n.stl" -D "A=\"$n\"" -D 'B="all"' tools/export_gbutton.scad
    base64 -i "$TMP/$n.stl" | tr -d '\n' > "modelli/pulsante/$n.stl.txt"
done
echo "ok: stl/grove_button_*.stl, modelli/pulsante/*.stl.txt"
