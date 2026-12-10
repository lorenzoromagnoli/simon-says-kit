"""Re-route the LED button board while it is open in KiCad, over the KiCad API (no reload needed).

Needs the KiCad API on (Preferences > Plugins > Enable KiCad API) and kicad-python (kipy), e.g. the
venv of the KiCad MCP server:
  ~/MCP/KiCAD-MCP-Server/venv/bin/python pcb/led-button/live.py [pull|diff|push|all] [--force]

  pull  read placement and silkscreen texts from the open board, write PLACE and SILK in layout.py
  diff  compare tracks and vias of the open board with routes() in layout.py
  push  replace tracks, vias and silkscreen texts of the open board with layout.py,
        refill the zones, save, then run DRC on a copy of the saved file
  all   pull, then push (default)

push refuses to run when tracks or vias were edited by hand in KiCad since the last push
(it compares with .live_state.json): bring the edits into routes() first, or pass --force.
push is a single commit: one Ctrl+Z in KiCad undoes it.
"""
import os, re, json, shutil, subprocess, sys, tempfile, importlib

from kipy import KiCad
from kipy.board_types import BoardLayer, BoardText, Track, Via
from kipy.geometry import Vector2

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import layout

O = (100.0, 100.0)   # same origin as generate.py
NM = 1e6
CLI = os.path.expanduser("~/Applications/KiCad/KiCad.app/Contents/MacOS/kicad-cli")
STATE = os.path.join(HERE, ".live_state.json")
SILK_LAYERS = {BoardLayer.BL_F_SilkS: "F", BoardLayer.BL_B_SilkS: "B"}


def board():
    b = KiCad().get_board()
    name = os.path.basename(b.name)
    if name != "led-button.kicad_pcb":
        sys.exit("the board open in KiCad is %s, not led-button.kicad_pcb" % name)
    return b


def footprints(b):
    return {f.reference_field.text.value: f for f in b.get_footprints()}


def local(v):
    return (round(v.x / NM - O[0], 4), round(v.y / NM - O[1], 4))


def rewrite(name, start, body):
    """Replace the block 'name = [' / 'name = {' ... closing bracket at column 0 in layout.py."""
    path = os.path.join(HERE, "layout.py")
    src = open(path).read()
    a = src.index(start)
    close = "\n]\n" if start.endswith("[") else "\n}\n"
    e = src.index(close, a) + len(close)
    open(path, "w").write(src[:a] + body + src[e:])


# ------------------------------------------------------------------ pull
def pull(b):
    place = {}
    for ref, f in sorted(footprints(b).items()):
        x, y = local(f.position)
        side = "B" if f.layer == BoardLayer.BL_B_Cu else "F"
        rot = round(f.orientation.degrees) % 360
        if side == "B":
            rot = (180 - rot) % 360   # generate.py rotates, then flips: KiCad reports the flipped angle
        place[ref] = (x, y, rot, side)
    changed = []
    for ref, p in place.items():
        old = layout.PLACE.get(ref)
        if old is None or any(abs(a - c) > 1e-3 for a, c in zip(old[:2], p[:2])) or old[2] % 360 != p[2] or old[3] != p[3]:
            changed.append("  %-5s %s -> %s" % (ref, old, p))
    print("placement: %d changed" % len(changed))
    if changed:
        print("\n".join(changed))
        order = ["J1", "J2", "J3", "SW1", "LED1", "LED2", "LED3", "LED4", "U1", "C5", "C6", "R1", "C1", "C2", "C3", "C4"]
        refs = [r for r in order if r in place] + [r for r in sorted(place) if r not in order]
        body = "".join('    "%s": (%g, %g, %d, "%s"),\n' % ((r,) + place[r]) for r in refs)
        rewrite("PLACE", "PLACE = {", "PLACE = {   # written by live.py pull from the board open in KiCad\n" + body + "}\n")

    silk = [silk_tuple(t) for t in board_silk(b)]
    if sorted(silk) != sorted(layout.SILK):
        added = [t for t in silk if t not in layout.SILK]
        gone = [t for t in layout.SILK if t not in silk]
        print("silkscreen texts: %d new or changed, %d removed" % (len(added), len(gone)))
        for t in added:
            print("  +", t)
        for t in gone:
            print("  -", t)
        body = "".join("    %r,\n" % (t,) for t in silk)
        rewrite("SILK", "SILK = [", "SILK = [\n" + body + "]\n")
    else:
        print("silkscreen texts: unchanged")
    importlib.reload(layout)


def board_silk(b):
    return [t for t in b.get_text() if isinstance(t, BoardText) and t.layer in SILK_LAYERS]


def silk_tuple(t):
    a = t.attributes
    x, y = local(t.position)
    return (t.value, round(x, 3), round(y, 3), round(a.angle) % 360, SILK_LAYERS[t.layer],
            (round(a.size.x / NM, 3), round(a.size.y / NM, 3)), round(a.stroke_width / NM, 3),
            a.font_name or "", a.bold, t.knockout)


# ------------------------------------------------------------------ routes from layout.py
def wanted(b):
    """Tracks and vias from layout.routes() on the pads of the open board, as plain tuples."""
    pads = {}
    for ref, f in footprints(b).items():
        for p in f.definition.pads:
            pads.setdefault((ref, p.number), []).append(p)

    def pad(spec):
        ref, n = spec.split(".")
        side = n[-1] if n[-1] in "LR" else ""
        n = n.rstrip("LR")
        c = sorted(pads[(ref, n)], key=lambda p: p.position.x)
        p = (c[0] if side != "R" else c[-1]) if side else c[0]
        return local(p.position)

    tracks, vias = [], []
    def track(n, layer, w, pts):
        pts = [pad(p) if isinstance(p, str) else p for p in pts]
        for a, c in zip(pts, pts[1:]):
            tracks.append((layer, a, c, w, n))
    def via(n, x, y):
        vias.append((x, y, n))
    layout.routes(track, via, pad, layout.S, layout.W)
    return tracks, vias


def key_track(layer, a, c, n):
    a, c = tuple(round(v, 3) for v in a), tuple(round(v, 3) for v in c)
    return (layer, min(a, c), max(a, c), n.lstrip("/"))


def key_via(x, y, n):
    return (round(x, 3), round(y, 3), n.lstrip("/"))


def board_state(b):
    t = sorted(key_track("F" if t.layer == BoardLayer.BL_F_Cu else "B", local(t.start), local(t.end), t.net.name)
               for t in b.get_tracks())
    v = sorted(key_via(*local(v.position), v.net.name) for v in b.get_vias())
    return {"tracks": [repr(x) for x in t], "vias": [repr(x) for x in v]}


def show_diff(have, want, what):
    extra, missing = sorted(set(have) - set(want)), sorted(set(want) - set(have))
    for x in missing:
        print("  %s only in layout.py: %s" % (what, x))
    for x in extra:
        print("  %s only in KiCad:     %s" % (what, x))
    return bool(extra or missing)


def diff(b, quiet=False):
    tracks, vias = wanted(b)
    want = {"tracks": sorted(repr(key_track(l, a, c, n)) for l, a, c, w, n in tracks),
            "vias": sorted(repr(key_via(*v)) for v in vias)}
    have = board_state(b)
    d1 = show_diff(have["tracks"], want["tracks"], "track")
    d2 = show_diff(have["vias"], want["vias"], "via")
    if not (d1 or d2):
        print("tracks and vias: the open board matches layout.py")
    return d1 or d2


# ------------------------------------------------------------------ push
def push(b, force=False):
    if os.path.exists(STATE) and not force:
        last = json.load(open(STATE))
        now = board_state(b)
        if now != last:
            print("Tracks or vias were edited in KiCad since the last push:")
            show_diff(now["tracks"], last["tracks"], "track")
            show_diff(now["vias"], last["vias"], "via")
            sys.exit("Not pushed: bring these edits into routes() in layout.py, or run push --force.")

    nets = {n.name: n for n in b.get_nets()}
    def net(n):
        return nets[n if n in ("+5V", "GND") else "/" + n]

    def xy(p):
        return Vector2.from_xy(int(round((O[0] + p[0]) * NM)), int(round((O[1] + p[1]) * NM)))

    tracks, vias = wanted(b)
    new = []
    for layer, a, c, w, n in tracks:
        t = Track()
        t.start, t.end, t.width = xy(a), xy(c), int(w * NM)
        t.layer = BoardLayer.BL_F_Cu if layer == "F" else BoardLayer.BL_B_Cu
        t.net = net(n)
        new.append(t)
    for x, y, n in vias:
        v = Via()
        v.position = xy((x, y))
        v.diameter, v.drill_diameter = int(layout.VIA[0] * NM), int(layout.VIA[1] * NM)
        v.net = net(n)
        new.append(v)
    for s, x, y, rot, side, (w, h), stroke, font, bold, knockout in layout.SILK:
        t = BoardText()
        t.value, t.position, t.knockout = s, xy((x, y)), knockout
        t.layer = BoardLayer.BL_F_SilkS if side == "F" else BoardLayer.BL_B_SilkS
        a = t.attributes
        a.size = Vector2.from_xy(int(w * NM), int(h * NM))
        a.stroke_width, a.angle, a.mirrored, a.bold = int(stroke * NM), rot, side == "B", bold
        a.line_spacing = 1.0   # the API default is 0: multi-line texts would collapse
        if font:
            a.font_name = font
        t.attributes = a
        new.append(t)

    old = list(b.get_tracks()) + list(b.get_vias()) + board_silk(b)
    c = b.begin_commit()
    if old:
        b.remove_items(old)
    b.create_items(new)
    b.push_commit(c, "live.py: routes and silkscreen from layout.py")
    b.refill_zones()
    b.save()
    json.dump(board_state(b), open(STATE, "w"), indent=0)
    print("pushed: %d tracks, %d vias, %d texts; zones refilled, board saved" % (len(tracks), len(vias), len(layout.SILK)))
    drc()


def drc():
    tmp = tempfile.mkdtemp()
    for f in ("led-button.kicad_pcb", "led-button.kicad_pro", "led-button.kicad_sch", "fp-lib-table"):
        shutil.copy(os.path.join(HERE, f), tmp)
    shutil.copytree(os.path.join(HERE, "kit.pretty"), os.path.join(tmp, "kit.pretty"))
    rpt = os.path.join(HERE, "drc.rpt")
    subprocess.run([CLI, "pcb", "drc", "--schematic-parity", "--refill-zones", "-o", rpt,
                    os.path.join(tmp, "led-button.kicad_pcb")], capture_output=True)
    shutil.rmtree(tmp)
    text = open(rpt).read()
    print("DRC:", "; ".join(m.strip("* ") for m in re.findall(r"\*\* Found [^*]+\*\*", text)))
    if re.search(r"Found [1-9]", text):
        print(text[text.index("** Found"):text.index("** Ignored") if "** Ignored" in text else None])


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    cmd = args[0] if args else "all"
    b = board()
    if cmd in ("pull", "all"):
        pull(b)
    if cmd == "diff":
        diff(b)
    if cmd in ("push", "all"):
        push(b, force="--force" in sys.argv)
