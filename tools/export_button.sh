#!/bin/sh
# Export the LED button module: printable STLs (stl/) and the parts in mounting position,
# as base64 binary STL for the website and the plate generator (modelli/pulsante-led/).
# Run from the project root after every change to scad/button_led_module.scad.
set -e
cd "$(dirname "$0")/.."
SCAD=scad/button_led_module.scad
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

for p in cover cap frame; do
    openscad --export-format=binstl -o "stl/button_led_$p.stl" -D "part=\"$p\"" "$SCAD"
done

for n in plate board cover frame rivets cap; do
    openscad --export-format=binstl -o "$TMP/$n.stl" -D "A=\"$n\"" -D 'B="all"' tools/export_button.scad
    base64 -i "$TMP/$n.stl" | tr -d '\n' > "modelli/pulsante-led/$n.stl.txt"
done
echo "ok: stl/button_led_*.stl, modelli/pulsante-led/*.stl.txt"
