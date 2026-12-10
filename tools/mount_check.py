#!/usr/bin/env python3
"""Can the parts be put together, and printed without supports?

    python3 tools/mount_check.py            # all modules
    python3 tools/mount_check.py gbutton    # one: encoder, button, gbutton

Mounting: every part that goes on last is moved along its way in, 0.5 mm at a time, and must never
meet what is already there (OpenSCAD writes nothing when the intersection is empty).
  - cap: from below into the cover (the cover is alone on the bench, upside down);
  - cover (with the cap in it): from above onto board, cable and frame on the plate;
  - knob (encoder): from above onto the shaft.
Printing: in each printable part, as it is exported (already turned for the bed), every height where
faces look down more steeply than 45 deg is cut just above and just below (OpenSCAD sections, rastered
at 0.2 mm). Each cell that has nothing under it is either
  - bridged: in x or in y it reaches material underneath on both sides without crossing a gap, or
  - hanging: then its distance to the nearest material underneath is measured.
Hanging more than 2 mm is reported as a problem (OVERHANG); bridges are listed with their longest span.
interference.py checks the assembled module; this one checks the way to get there.
"""
import collections, math, os, re, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
SCAD = os.path.join(HERE, "..", "scad")

MODULES = {
    "encoder": {
        "file": "grove_encoder_module.scad",
        "sweeps": [
            ("cover from above", "union() { ghost_board(); frame(); }", "cover();", +1),
            ("knob from above", "union() { ghost_board(); cover(); }",
             "translate([shaft_x + board_off[0], shaft_y + board_off[1], knob_z]) knob();", +1),
        ],
        "print": ["cover", "knob", "frame"],
    },
    "button": {
        "file": "button_led_module.scad",
        "sweeps": [
            ("cap from below", "cover();", "cap();", -1),
            ("cover from above", "union() { ghost_board(); frame(); }", "union() { cover(); cap(); }", +1),
        ],
        "print": ["cover", "cap", "frame"],
    },
    "gbutton": {
        "file": "grove_button_module.scad",
        "sweeps": [
            ("cap from below", "cover();", "cap();", -1),
            ("cover from above", "union() { ghost_board(); cable(); frame(); }", "union() { cover(); cap(); }", +1),
        ],
        "print": ["cover", "cap", "frame"],
    },
}


def openscad(args, out):
    if os.path.exists(out):
        os.remove(out)
    subprocess.run(["openscad", "--backend=manifold"] + args + ["-o", out],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return os.path.exists(out) and os.path.getsize(out) > 0


def sweep(tmp, path, fixed, moving, sign, travel=30, step=0.5):
    scad = os.path.join(tmp, "sweep.scad")
    with open(scad, "w") as f:
        f.write(f'include <{path}>\npart = "none";\n'
                f'intersection() {{ {fixed} union() for (d = [{step} : {step} : {travel}]) '
                f'translate([0, 0, {sign} * d]) {moving} }}\n')
    return not openscad([scad], os.path.join(tmp, "sweep.stl"))


STEP = 0.2       # raster, mm
FORGIVE = 0.4   # a 45 deg wall steps out this much between the two cuts
HANG_MAX = 2.0  # hanging more than this is a problem


def down_levels(stl):
    """heights (0.1 mm) of faces that look down more steeply than 45 deg, off the bed"""
    acc = collections.defaultdict(float)
    for t in open(stl).read().split("facet normal")[1:]:
        a = t.split()
        n = list(map(float, a[:3]))
        v = [list(map(float, a[i + 1:i + 4])) for i, x in enumerate(a) if x == "vertex"]
        if len(v) < 3 or min(p[2] for p in v) < 0.05:
            continue
        L = math.sqrt(sum(x * x for x in n)) or 1
        if n[2] / L < -0.72:
            u = [v[1][k] - v[0][k] for k in range(3)]
            w = [v[2][k] - v[0][k] for k in range(3)]
            c = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]]
            acc[round(sum(p[2] for p in v) / 3, 1)] += math.sqrt(sum(x * x for x in c)) / 2
    return sorted(z for z, a in acc.items() if a >= 0.3)


def section(tmp, stl, z):
    """polygons (lists of (x, y)) of the cut of stl at height z"""
    scad = os.path.join(tmp, "cut.scad")
    with open(scad, "w") as f:
        f.write(f'projection(cut = true) translate([0, 0, {-z}]) import("{stl}");\n')
    out = os.path.join(tmp, "cut.svg")
    if not openscad([scad], out):
        return []
    polys = []
    for d in re.findall(r' d="([^"]+)"', open(out).read()):
        for sub in re.split(r"[Zz]", d):
            pts = [tuple(map(float, m)) for m in re.findall(r"(-?[\d.]+),(-?[\d.]+)", sub)]
            if len(pts) >= 3:
                polys.append(pts)
    return polys


def raster(polys, x0, y0, nx, ny):
    """even-odd fill, cell centres"""
    g = [[False] * nx for _ in range(ny)]
    edges = [(p[i], p[(i + 1) % len(p)]) for p in polys for i in range(len(p))]
    for j in range(ny):
        y = y0 + (j + 0.5) * STEP
        xs = sorted(a[0] + (y - a[1]) * (b[0] - a[0]) / (b[1] - a[1])
                    for a, b in edges if (a[1] <= y) != (b[1] <= y))
        for k in range(0, len(xs) - 1, 2):
            i0 = max(0, int(math.ceil((xs[k] - x0) / STEP - 0.5)))
            i1 = min(nx - 1, int(math.floor((xs[k + 1] - x0) / STEP - 0.5)))
            for i in range(i0, i1 + 1):
                g[j][i] = True
    return g


def distance(src, nx, ny):
    """chamfer distance (mm) from the True cells of src"""
    INF = 1e9
    d = [[0.0 if src[j][i] else INF for i in range(nx)] for j in range(ny)]
    a, b = STEP, STEP * math.sqrt(2)
    for j in range(ny):
        for i in range(nx):
            v = d[j][i]
            if i > 0: v = min(v, d[j][i - 1] + a)
            if j > 0:
                v = min(v, d[j - 1][i] + a)
                if i > 0: v = min(v, d[j - 1][i - 1] + b)
                if i < nx - 1: v = min(v, d[j - 1][i + 1] + b)
            d[j][i] = v
    for j in range(ny - 1, -1, -1):
        for i in range(nx - 1, -1, -1):
            v = d[j][i]
            if i < nx - 1: v = min(v, d[j][i + 1] + a)
            if j < ny - 1:
                v = min(v, d[j + 1][i] + a)
                if i < nx - 1: v = min(v, d[j + 1][i + 1] + b)
                if i > 0: v = min(v, d[j + 1][i - 1] + b)
            d[j][i] = v
    return d


def overhangs(tmp, path, part):
    stl = os.path.join(tmp, part + ".stl")
    openscad(["--export-format=asciistl", "-D", f'part="{part}"', path], stl)
    pts = [tuple(map(float, l.split()[1:4])) for l in open(stl) if l.strip().startswith("vertex")]
    x0, y0 = min(p[0] for p in pts) - 1, min(p[1] for p in pts) - 1
    nx = int((max(p[0] for p in pts) + 1 - x0) / STEP) + 1
    ny = int((max(p[1] for p in pts) + 1 - y0) / STEP) + 1
    res = []
    for z in down_levels(stl):
        if z - 0.15 <= 0:
            continue                   # on the bed
        above = raster(section(tmp, stl, z + 0.15), x0, y0, nx, ny)
        below = raster(section(tmp, stl, z - 0.15), x0, y0, nx, ny)
        dist = distance(below, nx, ny)
        hang = bridge = 0.0
        for j in range(ny):
            for i in range(nx):
                if not above[j][i] or dist[j][i] <= FORGIVE:
                    continue
                spans = []
                for di, dj in ((1, 0), (0, 1)):
                    ends = []
                    for s in (1, -1):
                        ii, jj, n = i, j, 0
                        while 0 <= ii < nx and 0 <= jj < ny and above[jj][ii] and not below[jj][ii]:
                            ii += s * di; jj += s * dj; n += 1
                        ends.append(n if (0 <= ii < nx and 0 <= jj < ny and below[jj][ii]) else None)
                    if None not in ends:
                        spans.append((ends[0] + ends[1]) * STEP)
                if spans:
                    bridge = max(bridge, min(spans))
                else:
                    hang = max(hang, dist[j][i])
        res.append((z, hang, bridge))
    return res


def main():
    names = sys.argv[1:] or list(MODULES)
    with tempfile.TemporaryDirectory() as tmp:
        for name in names:
            m = MODULES[name]
            path = os.path.abspath(os.path.join(SCAD, m["file"]))
            print(f"== {name} ({m['file']})")
            for label, fixed, moving, sign in m["sweeps"]:
                print(f"  {label:18} {'free' if sweep(tmp, path, fixed, moving, sign) else 'BLOCKED'}")
            for part in m["print"]:
                res = overhangs(tmp, path, part)
                bad = [r for r in res if r[1] > HANG_MAX]
                txt = "; ".join(f"z {z}: " + (f"hangs {h:.1f}" if h > 0.05 else "") + (", " if h > 0.05 and b else "")
                                + (f"bridge {b:.0f}" if b else "") for z, h, b in res if h > 0.05 or b) or "nothing"
                print(f"  print {part:7} {'OVERHANG' if bad else 'ok':8} {txt}")


if __name__ == "__main__":
    main()
