# Simon Says: a printable construction kit

Printable modules and laser-cut plates for the Physical Computing atelier of the MAInD master at SUPSI (January 2027).
In pairs, the students reinterpret the game *Simon*, working on the quality of tangible interaction.
Every project is built with the same construction system:

- **Plate:** black 4 mm MDF, laser cut, with Ø5 holes on a staggered hexagonal grid (10 mm pitch, rows every 8.66 mm).
- **Modules:** 3D printed in matte PLA (Polymaker PolyTerra, Fossil Grey body), with one accent colour only on what you touch.
- **Fixing:** no screws. Each module has a 69 × 33 plinth with four Essentra USR-1131 snap rivets that land in the plate holes and can be unscrewed from the front.
- **Layers:** plates stack on spacers.

The website, with the module gallery and the plate generator, is published with GitHub Pages from `sito/` (see `.github/workflows/pages.yml`).

## Modules

| Module | Status | Files |
|---|---|---|
| Rotary encoder (Seeed Grove 111020001) | modelled | `scad/grove_encoder_module.scad`, `stl/grove_encoder_*.stl` |
| LED button (our PCB: switch + 4 WS2812B + 3 Grove) | designed, to be tested | `scad/button_led_module.scad`, `stl/button_led_*.stl`, `pcb/led-button/` |

More modules (potentiometer, NeoPixel, OLED, servo, LED rings, touch, ToF…) are listed in `sito/inventario.json`.

## Repository

- `scad/`: OpenSCAD models. All sizes are parameters at the top of each file; `part` selects what to export. `kit_common.scad` holds the parts shared by all modules (plinth, rivets, Grove 1U outline, frame).
- `stl/`: printable parts, already oriented: covers upright, knobs face down, frames flat. No supports needed.
- `pcb/led-button/`: KiCad 10 project of the LED button board (28 × 22 mm).
  - `netlist.json` is the source; `generate.py` rebuilds schematic, footprint and routed board. Run it with KiCad's Python.
  - `out/` has the schematic PDF, renders, STEP and the JLCPCB files (Gerber, BOM, CPL).
- `sito/`: the website.
  - `index.html`: gallery with 3D previews and STL downloads.
  - `generatore.html`: plate generator. Draw the outline, drag modules onto the grid (they only snap where all four rivets find a hole), stack layers, export the SVG for laser cutting.
  - `inventario.json`: data of every module.
- `modelli/`: parts in mounting position as base64 STL, used by the website.
- `viewer/`: standalone three.js viewer of the encoder module.
- `riferimenti/`: measurements extracted from the manufacturers' files (`board.json`, `pcb_outline.json`).
- `tools/`: interference check, export script, local server.

## Working on it

```sh
# website with live reload, then open http://localhost:5500
python3 tools/serve.py

# export a printable part
openscad --export-format=binstl -o stl/grove_encoder_cover.stl -D 'part="cover"' scad/grove_encoder_module.scad

# LED button: printable STLs and website models
./tools/export_button.sh

# interference check of the assembly (expected: board-cover, about 6 mm3 of rib preload)
python3 tools/interference.py          # encoder
python3 tools/interference.py button   # LED button
```

## Sources

Third-party files are used as references but not redistributed here. Download them from the manufacturers:

- Seeed Studio Grove modules (Encoder 111020001, Button, Rotary Angle Sensor, OLED 0.66"): Eagle files on each module's page of the Seeed Studio wiki.
- Adafruit 1558 Breadboard NeoPixel: [adafruit/Adafruit_Breadboard_NeoPixel_PCB](https://github.com/adafruit/Adafruit_Breadboard_NeoPixel_PCB).
- Essentra USR-1131 snap rivet: STEP model from Essentra Components.
- EC11 rotary encoder: manufacturer datasheet.
- TowerPro SG90 servo: [drawing from Rapid Electronics](https://static.rapidonline.com/pdf/37-1330t.pdf).
- C&K KMR2 switch: footprint and 3D model from the KiCad standard libraries.

## License

Our models, board and code are released under [Creative Commons Attribution-ShareAlike 4.0](LICENSE) (CC BY-SA 4.0).
Third-party names and trademarks belong to their owners.
