#!/bin/sh
# Export the LED button module: printable STLs (stl/) and the parts in mounting position,
# as base64 binary STL for the website and the plate generator (modelli/pulsante-led/).
# Run from the project root after every change to scad/button_led_module.scad.
set -e
cd "$(dirname "$0")/.."
SCAD=scad/button_led_module.scad
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# the real board from KiCad (bare board and top components, separately so they can be coloured):
# the cover model imports them. The Grove sockets have no 3D model: the .scad draws them.
CLI="$HOME/Applications/KiCad/KiCad.app/Contents/MacOS/kicad-cli"
B3D=pcb/led-button/out/3d
mkdir -p "$B3D"
"$CLI" pcb export stl -f --user-origin 100x100mm --board-only -o "$TMP/pcb.stl" pcb/led-button/led-button.kicad_pcb >/dev/null 2>&1
"$CLI" pcb export stl -f --user-origin 100x100mm --no-board-body --subst-models -o "$TMP/parts.stl" pcb/led-button/led-button.kicad_pcb >/dev/null 2>&1
for n in pcb parts; do
    echo "import(\"$TMP/$n.stl\");" > "$TMP/$n.scad"
    openscad --export-format=binstl -o "$B3D/$n.stl" "$TMP/$n.scad" 2>/dev/null
done

for p in cover cap frame; do
    openscad --export-format=binstl -o "stl/button_led_$p.stl" -D "part=\"$p\"" "$SCAD"
done

for n in plate board cover frame rivets cap; do
    openscad --export-format=binstl -o "$TMP/$n.stl" -D "A=\"$n\"" -D 'B="all"' tools/export_button.scad
    base64 -i "$TMP/$n.stl" | tr -d '\n' > "modelli/pulsante-led/$n.stl.txt"
done
echo "ok: stl/button_led_*.stl, modelli/pulsante-led/*.stl.txt"
