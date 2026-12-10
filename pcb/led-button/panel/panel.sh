#!/bin/sh
# 2 x 3 panel of the LED button board for hand assembly with one stencil (KiKit).
# Mouse-bite tabs placed by hand (tabs.py) so they stay clear of the Grove sockets;
# 5 mm rails top and bottom with 3 fiducials and 3 tooling holes (2.2 mm) for stencil alignment.
# Needs .venv-kikit (KiCad's Python + kikit) in the repository root. Output: ../out/jlcpcb-panel/
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../../.." && pwd)
PY="$ROOT/.venv-kikit/bin/python"
KIKIT="$ROOT/.venv-kikit/bin/kikit"
CLI="$HOME/Applications/KiCad/KiCad.app/Contents/MacOS/kicad-cli"
OUT="$HERE/../out/jlcpcb-panel"
TMP=$(mktemp -d)
mkdir -p "$OUT"

"$PY" "$HERE/tabs.py" "$HERE/../led-button.kicad_pcb" "$TMP/source.kicad_pcb" 2>&1 | grep -v -e assert -e Debug -e "image handler" -e Fontconfig || true
"$KIKIT" panelize \
  --layout 'grid; rows: 2; cols: 3; space: 2mm' \
  --tabs 'annotation' \
  --cuts 'mousebites; drill: 0.5mm; spacing: 0.8mm; offset: 0.2mm; prolong: 0.5mm' \
  --framing 'railstb; width: 5mm; space: 2mm' \
  --tooling '3hole; hoffset: 2.5mm; voffset: 2.5mm; size: 2.2mm' \
  --fiducials '3fid; hoffset: 6mm; voffset: 2.5mm; coppersize: 1mm; opening: 2mm' \
  --text 'simple; text: SIMON SAYS LED BUTTON x6; anchor: mb; voffset: -2.5mm; hjustify: center; vjustify: center' \
  --post 'millradius: 1mm' \
  "$TMP/source.kicad_pcb" "$OUT/led-button-panel.kicad_pcb" 2>&1 | grep -v -e assert -e Debug -e "image handler" -e Fontconfig || true

# same design rules as the single board (KiKit writes its own, stricter defaults)
rm -f "$OUT/led-button-panel.kicad_dru"
python3 - "$HERE/../led-button.kicad_pro" "$OUT/led-button-panel.kicad_pro" <<'PYEOF'
import json, sys
pro = json.load(open(sys.argv[1]))
pro["meta"]["filename"] = "led-button-panel.kicad_pro"
sev = pro["board"]["design_settings"].setdefault("rule_severities", {})
sev["lib_footprint_issues"] = "ignore"     # the kit library is not next to the panel
json.dump(pro, open(sys.argv[2], "w"), indent=2)
PYEOF
"$CLI" pcb drc --refill-zones --save-board -o "$OUT/drc.rpt" "$OUT/led-button-panel.kicad_pcb" >/dev/null 2>&1 || true
rm -rf "$OUT/gerber"; mkdir -p "$OUT/gerber"
"$CLI" pcb export gerbers --layers F.Cu,B.Cu,F.Paste,B.Paste,F.Silkscreen,B.Silkscreen,F.Mask,B.Mask,Edge.Cuts \
  -o "$OUT/gerber/" "$OUT/led-button-panel.kicad_pcb" >/dev/null 2>&1
"$CLI" pcb export drill --format excellon --excellon-separate-th --excellon-units mm \
  --excellon-zeros-format decimal --excellon-oval-format alternate -o "$OUT/gerber/" "$OUT/led-button-panel.kicad_pcb" >/dev/null 2>&1
rm -f "$OUT/led-button-panel-gerber.zip"
(cd "$OUT/gerber" && zip -q ../led-button-panel-gerber.zip *)
rm -rf "$TMP" "$OUT"/*.kicad_prl "$OUT"/~*.lck
grep "Found" "$OUT/drc.rpt" || true
echo "panel: $OUT"
