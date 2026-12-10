"""Interference check for a module assembly (encoder by default, or: button).

For every pair of parts, OpenSCAD computes the intersection: it must be empty
or have zero volume (parts that only touch). Run from the project folder:

    python3 tools/interference.py          # encoder
    python3 tools/interference.py button   # LED button
    python3 tools/interference.py gbutton  # simple button (standard Grove Button, cable on top)

Expected: only pcb-cover, about 6 mm3 = the 0.1 mm preload of the ribs on the board.
"""
import itertools, os, struct, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
if len(sys.argv) > 1 and sys.argv[1] == "button":
    SCAD = os.path.join(HERE, "interference_button.scad")
    PARTS = ["plate", "board", "cover", "frame", "rivets", "cap"]
elif len(sys.argv) > 1 and sys.argv[1] == "gbutton":
    SCAD = os.path.join(HERE, "interference_gbutton.scad")
    PARTS = ["plate", "board", "cable", "cover", "frame", "rivets", "cap"]
else:
    SCAD = os.path.join(HERE, "interference.scad")
    PARTS = ["plate", "pcb", "encoder", "connector", "cover", "frame", "rivets", "knob"]


def volume(path):
    d = open(path, "rb").read()
    n = struct.unpack("<I", d[80:84])[0]
    v = 0.0
    for i in range(n):
        o = 84 + i * 50 + 12
        a, b, c = (struct.unpack("<3f", d[o + k * 12:o + k * 12 + 12]) for k in range(3))
        v += (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6
    return abs(v)


with tempfile.TemporaryDirectory() as tmp:
    for a, b in itertools.combinations(PARTS, 2):
        out = os.path.join(tmp, f"{a}_{b}.stl")
        r = subprocess.run(["openscad", "--backend=manifold", "--export-format=binstl", "-o", out,
                            "-D", f'A="{a}"', "-D", f'B="{b}"', SCAD], capture_output=True, text=True)
        v = volume(out) if os.path.exists(out) and "empty" not in r.stderr else 0.0
        print(f"{a:10s} {b:10s} {'ok' if v < 0.01 else f'INTERSECT {v:.2f} mm3'}")
