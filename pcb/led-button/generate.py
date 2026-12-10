"""Simon Says LED button board: schematic + PCB generator.

Run with KiCad's own Python (it needs pcbnew):
  ~/Applications/KiCad/KiCad.app/Contents/Frameworks/Python.framework/Versions/Current/bin/python3 pcb/led-button/generate.py

netlist.json is the single source: the schematic gets a label on every pin,
the board gets the same references, nets and symbol links (schematic parity).
Board coordinates: local mm, board centre at (0, 0), y down (KiCad), shifted by O.
"""
import json, os, re, uuid

import pcbnew as P

HERE = os.path.dirname(os.path.abspath(__file__))
NAME = "led-button"
KI = os.path.expanduser("~/Applications/KiCad/KiCad.app/Contents/SharedSupport")
NET = json.load(open(os.path.join(HERE, "netlist.json")))["parts"]
O = (100.0, 100.0)
U = lambda: str(uuid.uuid4())
ROOT = "5e3f7a52-1c1b-4d0e-9a51-6a0d2f1b7c01"
SYM_UUID = {ref: str(uuid.uuid5(uuid.NAMESPACE_URL, "simon-led-button/" + ref)) for ref in NET}

# ---------------------------------------------------------------- parts
PARTS = {
    # ref: (symbol, footprint)
    "J1": ("Connector_Generic:Conn_01x04", "kit:Grove_4P_2.0_TH_Vertical"),
    "J2": ("Connector_Generic:Conn_01x04", "kit:Grove_4P_2.0_TH_Vertical"),
    "J3": ("Connector_Generic:Conn_01x04", "kit:Grove_4P_2.0_TH_Vertical"),
    "SW1": ("Switch:SW_Push", "Button_Switch_SMD:SW_Push_1P1T_NO_CK_KMR2"),
    "R1": ("Device:R", "Resistor_SMD:R_0603_1608Metric"),
    "U1": ("74xGxx:74LVC1G125", "Package_TO_SOT_SMD:SOT-23-5"),
    "C1": ("Device:C", "Capacitor_SMD:C_0603_1608Metric"),
    "C2": ("Device:C", "Capacitor_SMD:C_0603_1608Metric"),
    "C3": ("Device:C", "Capacitor_SMD:C_0603_1608Metric"),
    "C4": ("Device:C", "Capacitor_SMD:C_0603_1608Metric"),
    "C5": ("Device:C", "Capacitor_SMD:C_0805_2012Metric"),
    "C6": ("Device:C", "Capacitor_SMD:C_0603_1608Metric"),
    "LED1": ("LED:WS2812B", "LED_SMD:LED_WS2812B_PLCC4_5.0x5.0mm_P3.2mm"),
    "LED2": ("LED:WS2812B", "LED_SMD:LED_WS2812B_PLCC4_5.0x5.0mm_P3.2mm"),
    "LED3": ("LED:WS2812B", "LED_SMD:LED_WS2812B_PLCC4_5.0x5.0mm_P3.2mm"),
    "LED4": ("LED:WS2812B", "LED_SMD:LED_WS2812B_PLCC4_5.0x5.0mm_P3.2mm"),
}

# placement: ref -> (x, y, rotation, side)
# Board 28 x 22 (v0.3): Grove sockets on the back at three edges, latches towards the edge:
# LED IN on the left, LED OUT on the right, BTN on top. Switch in the centre, 4 LEDs around it.
BW, BD, BR = 28.0, 22.0, 3.0          # board size and corner radius
HOLES = [(sx * 11.8, sy * 8.8) for sx in (-1, 1) for sy in (-1, 1)]   # 2.2 holes for the frame pins
LX, LY = 6.5, 5.0
PLACE = {
    "J1": (-11.0, 0, 90, "B"), "J3": (11.0, 0, 270, "B"), "J2": (0, -8.1, 180, "B"),
    "SW1": (0, 0, 0, "F"),
    "LED1": (-LX, LY, 270, "F"), "LED2": (-LX, -LY, 270, "F"),
    "LED3": (LX, -LY, 90, "F"), "LED4": (LX, LY, 90, "F"),
    "U1": (-1.5, 7.0, 180, "F"), "C6": (-1.5, 9.6, 0, "F"), "C5": (2.5, 9.6, 0, "F"),
    "R1": (-2.9, -4.6, 90, "F"), "C2": (-1.4, -4.6, 90, "F"), "C3": (2.4, -4.6, 90, "F"),
    "C1": (-6.5, 9.5, 180, "F"), "C4": (6.5, 9.5, 0, "F"),
}

# ---------------------------------------------------------------- schematic
def sexpr_block(text, start):
    depth = 0
    for i in range(start, len(text)):
        if text[i] == "(":
            depth += 1
        elif text[i] == ")":
            depth -= 1
            if depth == 0:
                return text[start:i + 1]
    raise ValueError("unbalanced")

_libcache = {}
def lib_symbol(lib_id):
    lib, name = lib_id.split(":")
    if lib not in _libcache:
        _libcache[lib] = open(os.path.join(KI, "symbols", lib + ".kicad_sym")).read()
    t = _libcache[lib]
    m = re.search(r'\n\t\(symbol "%s"\n' % re.escape(name), t)
    block = sexpr_block(t, m.start() + 2)
    assert "(extends" not in block[:200], lib_id
    return block.replace('(symbol "%s"' % name, '(symbol "%s"' % lib_id, 1)

def pins_of(block):
    out = {}
    for m in re.finditer(r'\(pin \w+ \w+\s*\(at ([-\d.]+) ([-\d.]+) (\d+)\)', block):
        tail = block[m.end():m.end() + 400]
        num = re.search(r'\(number "([^"]+)"', tail).group(1)
        out[num] = (float(m.group(1)), float(m.group(2)), int(m.group(3)))
    return out

def fx(s):
    return "(effects (font (size 1.27 1.27))%s)" % s

def schematic():
    """Readable schematic: signals drawn as wires left to right, power with +5V / GND symbols."""
    used = sorted({PARTS[r][0] for r in PARTS} | {"power:PWR_FLAG", "power:+5V", "power:GND"})
    blocks = {l: lib_symbol(l) for l in used}
    out = ['(kicad_sch (version 20250114) (generator "eeschema") (generator_version "9.0")',
           '(uuid "%s") (paper "A4")' % ROOT,
           '(title_block (title "Simon Says - LED button") (company "SUPSI MAInD Physical Computing") (rev "0.2")'
           ' (comment 1 "Grove BTN + 4x WS2812B, chainable: LED IN -> LED OUT"))',
           "(lib_symbols", *blocks.values(), ")"]
    pwr = [0]

    def sym(ref, lib_id, value, fp, x, y, mirror=False, rot=0, sym_uuid=None, ref_at=None, val_at=None, hide_ref=False):
        pins = pins_of(blocks[lib_id])
        power = ref.startswith("#")
        ra = ref_at or (x + 2.54, y - 6.35)
        va = val_at or (x + 2.54, y + 6.35)
        s = ['(symbol (lib_id "%s") (at %.2f %.2f %d)%s (unit 1) (exclude_from_sim no) (in_bom %s) (on_board %s) (dnp no) (uuid "%s")'
             % (lib_id, x, y, rot, " (mirror y)" if mirror else "", "no" if power else "yes", "no" if power else "yes", sym_uuid or U())]
        s.append('(property "Reference" "%s" (at %.2f %.2f 0) %s)' % (ref, ra[0], ra[1], fx(" (hide yes)" if hide_ref or power else "")))
        s.append('(property "Value" "%s" (at %.2f %.2f 0) %s)' % (value, va[0], va[1], fx("")))
        s.append('(property "Footprint" "%s" (at %.2f %.2f 0) %s)' % (fp, x, y, fx(" (hide yes)")))
        s.append('(property "Datasheet" "~" (at %.2f %.2f 0) %s)' % (x, y, fx(" (hide yes)")))
        for n in pins:
            s.append('(pin "%s" (uuid "%s"))' % (n, U()))
        s.append('(instances (project "%s" (path "/%s" (reference "%s") (unit 1)))))' % (NAME, ROOT, ref))
        out.append(" ".join(s))
        res = {}
        for n, (px, py, a) in pins.items():
            if mirror:
                px = -px
            if rot == 180:
                px, py = -px, -py
            res[n] = (round(x + px, 2), round(y - py, 2))
        return res

    def part(ref, x, y, **kw):
        lib_id, fp = PARTS[ref]
        return sym(ref, lib_id, NET[ref]["value"], fp, x, y, sym_uuid=SYM_UUID[ref], **kw)

    def power(kind, x, y, rot=0):
        pwr[0] += 1
        va = (x, y - 3.81) if kind == "+5V" and rot == 0 else (x, y + 5.08) if rot == 0 else (x, y - 5.08)
        sym("#PWR%02d" % pwr[0], "power:" + kind, kind, "", x, y, rot=rot, val_at=va)

    def flag(x, y):
        pwr[0] += 1
        sym("#FLG%02d" % pwr[0], "power:PWR_FLAG", "PWR_FLAG", "", x, y, val_at=(x, y - 3.81))

    def wire(*pts):
        for a, b in zip(pts, pts[1:]):
            out.append('(wire (pts (xy %.2f %.2f) (xy %.2f %.2f)) (stroke (width 0) (type default)) (uuid "%s"))' % (a + b + (U(),)))

    def label(net, x, y):
        out.append('(label "%s" (at %.2f %.2f 0) %s (uuid "%s"))' % (net, x, y, fx(" (justify left bottom)"), U()))

    def junction(x, y):
        out.append('(junction (at %.2f %.2f) (diameter 0) (color 0 0 0 0) (uuid "%s"))' % (x, y, U()))

    def nc(p):
        out.append('(no_connect (at %.2f %.2f) (uuid "%s"))' % (p[0], p[1], U()))

    def note(t, x, y, size=1.8):
        out.append('(text "%s" (exclude_from_sim no) (at %.2f %.2f 0) (effects (font (size %.2f %.2f) (bold yes)) (justify left bottom)) (uuid "%s"))'
                   % (t, x, y, size, size, U()))

    # ---------------- LED data chain
    YD = 76.2
    note("LED chain: data in -> buffer (3.3 V or 5 V in, 5 V out) -> 4 LEDs -> data out to the next button", 25.4, 50.8)
    j1 = part("J1", 30.48, YD + 2.54, mirror=True, ref_at=(27.94, YD - 2.54), val_at=(22.86, YD + 10.16))
    nc(j1["2"])
    wire(j1["3"], (40.64, j1["3"][1])); power("+5V", 40.64, j1["3"][1])
    wire(j1["4"], (45.72, j1["4"][1])); power("GND", 45.72, j1["4"][1])
    u1 = part("U1", 66.04, YD, ref_at=(71.12, 63.5), val_at=(71.12, 90.17))
    wire(j1["1"], u1["2"]); label("DIN", 40.64, YD)
    vtop = (u1["5"][0], 60.96)
    c6 = part("C6", 50.8, 64.77, ref_at=(46.74, 63.5), val_at=(46.74, 66.04))
    wire(u1["5"], vtop, c6["1"]); power("+5V", *vtop); power("GND", *c6["2"])
    c5 = part("C5", 55.88, 95.25, ref_at=(51.82, 93.98), val_at=(51.82, 96.52))
    power("+5V", *c5["1"]); power("GND", *c5["2"])
    power("GND", *u1["3"])
    wire(u1["1"], (u1["1"][0], 63.5)); power("GND", u1["1"][0], 63.5, rot=180)
    note("OE = GND: always on", 68.58, 60.96, 1.27)
    note("100 nF on every LED, 10 uF bulk at the input", 86.36, 55.88, 1.27)
    prev = u1["4"]
    nets = ["D0", "D1", "D2", "D3", "DOUT"]
    for k in range(4):
        x = 96.52 + 30.48 * k
        p = part("LED%d" % (k + 1), x, YD, ref_at=(x + 7.62, YD - 6.35), val_at=(x + 7.62, YD + 6.35))
        wire(prev, p["4"]); label(nets[k], prev[0] + 2.54, YD)
        top = (x, YD - 15.24)
        c = part("C%d" % (k + 1), x - 10.16, YD - 11.43, ref_at=(x - 14.22, YD - 12.7), val_at=(x - 14.22, YD - 10.16))
        wire(p["1"], top, c["1"]); power("+5V", *top)
        power("GND", *c["2"]); power("GND", *p["3"])
        prev = p["2"]
    j3 = part("J3", 228.6, YD + 2.54, ref_at=(231.14, YD - 2.54), val_at=(231.14, YD + 10.16))
    wire(prev, j3["1"]); label("DOUT", prev[0] + 2.54, YD)
    nc(j3["2"])
    wire(j3["3"], (218.44, j3["3"][1])); power("+5V", 218.44, j3["3"][1])
    wire(j3["4"], (213.36, j3["4"][1])); power("GND", 213.36, j3["4"][1])
    note("to the next button", 233.68, YD + 15.24, 1.27)

    # ---------------- button
    YB = 127.0
    note("Button: powered by its own Grove cable (VCC_BTN), active HIGH, 10k pull-down", 25.4, 109.22)
    j2 = part("J2", 30.48, YB, mirror=True, ref_at=(27.94, YB - 5.08), val_at=(22.86, YB + 7.62))
    nc(j2["2"])
    wire(j2["4"], (43.18, j2["4"][1])); power("GND", 43.18, j2["4"][1])
    sw = part("SW1", 60.96, 139.7, ref_at=(60.96, 134.62), val_at=(60.96, 144.78))
    wire(j2["3"], (50.8, j2["3"][1]), (50.8, sw["1"][1]), sw["1"]); label("VCC_BTN", 38.1, j2["3"][1])
    flag(50.8, j2["3"][1])
    r1 = part("R1", 83.82, YB + 1.27, ref_at=(86.36, YB), val_at=(86.36, YB + 2.54))
    wire(j2["1"], (73.66, j2["1"][1]), r1["1"]); label("BTN", 38.1, j2["1"][1])
    wire((73.66, j2["1"][1]), (73.66, sw["2"][1]), sw["2"]); junction(73.66, j2["1"][1])
    power("GND", *r1["2"])

    # power flags: the supply comes in through the connectors
    wire((147.32, 132.08), (160.02, 132.08)); power("+5V", 147.32, 132.08); flag(160.02, 132.08)
    wire((147.32, 142.24), (160.02, 142.24)); power("GND", 147.32, 142.24); flag(160.02, 142.24)
    note("power comes in through the Grove cables", 134.62, 124.46, 1.27)

    out.append('(sheet_instances (path "/" (page "1"))) (embedded_fonts no))')
    open(os.path.join(HERE, NAME + ".kicad_sch"), "w").write("\n".join(out))

# ---------------------------------------------------------------- Grove footprint (from Seeed Eagle 4P-SMD-2.0)
def grove_footprint():
    # Seeed Eagle package 4P-2.0 ("DIP - Grove", e.g. Seeed 110990030): 4 pins, 2.0 pitch, drill 0.8.
    # Housing 10 x 5; in KiCad coordinates it spans y -2.2..+2.8, latch windows on the +y side.
    os.makedirs(os.path.join(HERE, "kit.pretty"), exist_ok=True)
    pads = "".join('(pad "%d" thru_hole %s (at %.3f 0) (size 1.4 1.4) (drill 0.8) (layers "*.Cu" "*.Mask"))\n'
                   % (i + 1, "rect" if i == 0 else "circle", -3 + 2 * i) for i in range(4))
    t = """(footprint "Grove_4P_2.0_TH_Vertical" (version 20241229) (generator "simon") (layer "F.Cu")
(descr "Grove 4 pin 2.0 mm vertical through-hole socket (Seeed 110990030), from Seeed Eagle package 4P-2.0. Latch on +y.")
(attr through_hole)
(property "Reference" "REF**" (at 0 -3.2 0) (layer "F.SilkS") (hide yes) (effects (font (size 0.8 0.8) (thickness 0.12))))
(property "Value" "Grove" (at 0 3.6 0) (layer "F.Fab") (effects (font (size 0.8 0.8) (thickness 0.12))))
(fp_rect (start -5 -2.2) (end 5 2.8) (stroke (width 0.1) (type solid)) (fill no) (layer "F.Fab"))
(fp_rect (start -3.2 2.2) (end 3.2 2.8) (stroke (width 0.1) (type solid)) (fill no) (layer "F.Fab"))
(fp_rect (start -5.1 -2.3) (end 5.1 2.9) (stroke (width 0.05) (type solid)) (fill no) (layer "F.CrtYd"))
""" + pads + ")\n"
    for old in os.listdir(os.path.join(HERE, "kit.pretty")):
        os.remove(os.path.join(HERE, "kit.pretty", old))
    open(os.path.join(HERE, "kit.pretty", "Grove_4P_2.0_TH_Vertical.kicad_mod"), "w").write(t)
    open(os.path.join(HERE, "fp-lib-table"), "w").write(
        '(fp_lib_table (version 7)\n (lib (name "kit")(type "KiCad")(uri "${KIPRJMOD}/kit.pretty")(options "")(descr "Simon Says kit"))\n)\n')

# ---------------------------------------------------------------- board
mm = lambda x, y: P.VECTOR2I_MM(O[0] + x, O[1] + y)

def outline():
    import math
    pts = []
    for cx, cy, a0 in ((BW / 2 - BR, -BD / 2 + BR, -90), (BW / 2 - BR, BD / 2 - BR, 0),
                       (-BW / 2 + BR, BD / 2 - BR, 90), (-BW / 2 + BR, -BD / 2 + BR, 180)):
        for k in range(7):
            a = math.radians(a0 + 15 * k)
            pts.append((round(cx + BR * math.cos(a), 4), round(cy + BR * math.sin(a), 4)))
    return pts

def routes(track, via, pad, S, W):
    # --- input: J1 (left) -> under the board -> buffer U1 -> LED1 (bottom left)
    track("DIN", "B", S, ["J1.1", (-9.7, 4.3), (-1.6, 4.3), (1.2, 7.0)]); via("DIN", 1.2, 7.0)
    track("DIN", "F", S, [(1.2, 7.0), "U1.2"])
    track("D0", "F", S, ["U1.4", (-3.9, 6.05), "LED1.4"])
    # --- LED chain, clockwise: BL -> TL -> TR -> BR -> J3 (right)
    track("D1", "F", S, ["LED1.2", (-6.5, 0.9), (-6.5, -0.9), "LED2.4"])
    track("D2", "F", S, ["LED2.2", (-8.15, -9.2), (-7.45, -9.9), (4.15, -9.9), (4.85, -9.2), "LED3.4"])
    track("D3", "F", S, ["LED3.2", (6.5, -0.9), (6.5, 0.9), "LED4.4"])
    track("DOUT", "F", S, ["LED4.2", (9.45, 6.15), (9.45, -2.3), (10.15, -3.0), "J3.1"])
    # --- button: J2 (top) -> switch, 10k pull-down
    track("BTN", "F", S, ["J2.1", (-4.0, -6.4), (-4.0, 0.8), "SW1.2L", "SW1.2R"])
    track("BTN", "F", S, ["R1.1", (-4.0, -3.775)])
    track("VCC_BTN", "B", S, ["J2.3", (1.0, -6.9), (2.05, -5.85), (2.05, -2.1)])   # underneath: the +5V pour on top stays whole
    track("VCC_BTN", "F", S, ["SW1.1R", (2.05, -2.1)]); via("VCC_BTN", 2.05, -2.1)
    track("VCC_BTN", "F", S, ["SW1.1L", (-2.05, -2.1)]); via("VCC_BTN", -2.05, -2.1)
    track("VCC_BTN", "B", S, [(-2.05, -2.1), (2.05, -2.1)])   # twin pads linked underneath, so the +5V pour stays whole
    # --- ground: top pads to the bottom pour
    track("GND", "F", S, ["R1.2", "C2.2"]); track("GND", "F", S, [(-2.15, -5.425), (-2.15, -6.5)]); via("GND", -2.15, -6.5)
    track("GND", "F", S, ["C3.2", "J2.4"])
    track("GND", "F", S, ["U1.3", (0.6, 5.6)]); via("GND", 0.6, 5.6)
    track("GND", "F", S, ["U1.1", (0.6, 8.6), "C6.2"]); via("GND", 0.6, 8.6)
    track("GND", "F", S, ["C1.2", "LED1.3", (-9.3, 8.3)]); via("GND", -9.3, 8.3)
    track("GND", "F", S, ["LED2.3", (-9.4, -2.0)]); via("GND", -9.4, -2.0)
    track("GND", "F", S, ["LED3.3", (9.4, -8.2)]); via("GND", 9.4, -8.2)
    track("GND", "F", S, ["LED4.3", (7.6, 1.5)]); via("GND", 7.6, 1.5)
    track("GND", "F", S, ["C4.2", (8.3, 9.9)]); via("GND", 8.3, 9.9)
    track("GND", "F", S, ["C5.2", (3.45, 8.3)]); via("GND", 3.45, 8.3)
    # --- 5 V: top pour, plus short links for the caps
    track("+5V", "F", S, ["C6.1", "U1.5"])
    track("+5V", "F", S, ["C4.1", "LED4.1"])

def build():
    b = P.BOARD()
    ds = b.GetDesignSettings()
    ds.SetCopperLayerCount(2)
    nets = {}
    def net(n):
        n = n if n.startswith("unconnected-") or n in ("+5V", "GND") else "/" + n
        if n not in nets:
            nets[n] = P.NETINFO_ITEM(b, n)
            b.Add(nets[n])
        return nets[n]

    # edge and the two ear holes
    pts = outline()
    for a, c in zip(pts, pts[1:] + pts[:1]):
        s = P.PCB_SHAPE(b); s.SetShape(P.SHAPE_T_SEGMENT); s.SetLayer(P.Edge_Cuts); s.SetWidth(P.FromMM(0.05))
        s.SetStart(mm(*a)); s.SetEnd(mm(*c)); b.Add(s)
    for hx, hy in HOLES:
        s = P.PCB_SHAPE(b); s.SetShape(P.SHAPE_T_CIRCLE); s.SetLayer(P.Edge_Cuts); s.SetWidth(P.FromMM(0.05))
        s.SetCenter(mm(hx, hy)); s.SetEnd(mm(hx + 1.1, hy)); b.Add(s)

    fps = {}
    for ref, (sym, fpid) in PARTS.items():
        lib, name = fpid.split(":")
        path = os.path.join(HERE, "kit.pretty") if lib == "kit" else os.path.join(KI, "footprints", lib + ".pretty")
        f = P.FootprintLoad(path, name)
        f.SetFPIDAsString(fpid)
        f.SetReference(ref); f.SetValue(NET[ref]["value"])
        f.SetPath(P.KIID_PATH("/" + SYM_UUID[ref]))
        f.SetProperty("Sheetfile", NAME + ".kicad_sch") if hasattr(f, "SetProperty") else None
        x, y, rot, side = PLACE[ref]
        b.Add(f)
        f.SetPosition(mm(x, y))
        f.SetOrientationDegrees(rot)
        if side == "B":
            f.Flip(f.GetPosition(), P.FLIP_DIRECTION_LEFT_RIGHT)
        for pad in f.Pads():
            n = NET[ref]["pins"].get(pad.GetNumber(), "")
            if n == "" and pad.GetNumber():
                n = "unconnected-(%s-Pin_%s-Pad%s)" % (ref, pad.GetNumber(), pad.GetNumber())
            if n:
                pad.SetNet(net(n))
        f.Reference().SetTextSize(P.VECTOR2I_MM(0.6, 0.6)); f.Reference().SetTextThickness(P.FromMM(0.1))
        f.Reference().SetVisible(False)
        for g in list(f.GraphicalItems()):
            if g.GetClass() == "PCB_TEXT" and g.GetLayer() in (P.F_SilkS, P.B_SilkS):
                f.Remove(g)
        fps[ref] = f

    def pad(spec):
        # "REF.n" or "REF.nL"/"REF.nR" for twin pads (switch)
        ref, n = spec.split(".")
        side = n[-1] if n[-1] in "LR" else ""
        n = n.rstrip("LR")
        cands = [p for p in fps[ref].Pads() if p.GetNumber() == n]
        if side:
            cands.sort(key=lambda p: p.GetPosition().x)
            cands = [cands[0] if side == "L" else cands[-1]]
        q = cands[0].GetPosition()
        return (P.ToMM(q.x) - O[0], P.ToMM(q.y) - O[1])

    def track(n, layer, w, pts):
        pts = [pad(p) if isinstance(p, str) else p for p in pts]
        for a, c in zip(pts, pts[1:]):
            t = P.PCB_TRACK(b); t.SetStart(mm(*a)); t.SetEnd(mm(*c)); t.SetWidth(P.FromMM(w))
            t.SetLayer(P.F_Cu if layer == "F" else P.B_Cu); t.SetNet(net(n)); b.Add(t)

    def via(n, x, y):
        v = P.PCB_VIA(b); v.SetPosition(mm(x, y)); v.SetDrill(P.FromMM(0.3)); v.SetWidth(P.FromMM(0.6))
        v.SetNet(net(n)); b.Add(v)

    S, W = 0.25, 0.4   # signal, power widths
    routes(track, via, pad, S, W)
    if os.environ.get("DUMP"):
        for ref, f in sorted(fps.items()):
            for q in f.Pads():
                x, y = P.ToMM(q.GetPosition().x) - O[0], P.ToMM(q.GetPosition().y) - O[1]
                print("%-5s %-2s %7.3f %7.3f  %s" % (ref, q.GetNumber(), x, y, q.GetNetname()))

    # pours: +5V on top, GND underneath
    for layer, n in ((P.F_Cu, "+5V"), (P.B_Cu, "GND")):
        z = P.ZONE(b); z.SetLayer(layer); z.SetNet(net(n))
        z.SetLocalClearance(P.FromMM(0.25)); z.SetMinThickness(P.FromMM(0.2))
        z.SetIslandRemovalMode(P.ISLAND_REMOVAL_MODE_ALWAYS)
        z.SetThermalReliefGap(P.FromMM(0.25)); z.SetThermalReliefSpokeWidth(P.FromMM(0.3))
        ol = z.Outline(); ol.NewOutline()
        for x, y in [(-15, -12), (15, -12), (15, 12), (-15, 12)]:
            ol.Append(P.FromMM(O[0] + x), P.FromMM(O[1] + y))
        b.Add(z)
    # drop footprint silk lines that would land on another part's pads
    pads = [q for f in fps.values() for q in f.Pads()]
    for f in fps.values():
        for g in list(f.GraphicalItems()):
            if g.GetLayer() not in (P.F_SilkS, P.B_SilkS):
                continue
            ax, ay, bx, by = (P.ToMM(v) for v in (g.GetStart().x, g.GetStart().y, g.GetEnd().x, g.GetEnd().y))
            for q in pads:
                if q.GetParentFootprint().GetReference() == f.GetReference():
                    continue
                px, py = P.ToMM(q.GetPosition().x), P.ToMM(q.GetPosition().y)
                r = max(P.ToMM(q.GetSize(P.F_Cu).x), P.ToMM(q.GetSize(P.F_Cu).y)) / 2 + 0.25
                dx, dy = bx - ax, by - ay
                t = max(0, min(1, ((px - ax) * dx + (py - ay) * dy) / ((dx * dx + dy * dy) or 1)))
                if (ax + t * dx - px) ** 2 + (ay + t * dy - py) ** 2 < r * r:
                    f.Remove(g); break
    P.ZONE_FILLER(b).Fill(b.Zones())

    # silkscreen
    def text(s, x, y, layer, size=0.8, rot=0):
        t = P.PCB_TEXT(b); t.SetText(s); t.SetPosition(mm(x, y)); t.SetLayer(layer)
        t.SetTextSize(P.VECTOR2I_MM(size, size)); t.SetTextThickness(P.FromMM(0.13)); t.SetTextAngleDegrees(rot)
        if layer == P.B_SilkS:
            t.SetMirrored(True)
        b.Add(t)
    text("IN", -11.0, 7.0, P.B_SilkS)
    text("OUT", 11.0, 7.0, P.B_SilkS)
    text("BTN", 8.0, -8.1, P.B_SilkS)
    text("SIMON v0.3", 0, 2.0, P.B_SilkS)

    P.SaveBoard(os.path.join(HERE, NAME + ".kicad_pcb"), b)

def project():
    pro = {"board": {"design_settings": {"rules": {
        "min_clearance": 0.15, "min_track_width": 0.15, "min_via_diameter": 0.5, "min_through_hole_diameter": 0.3,
        "min_copper_edge_clearance": 0.3, "min_hole_to_hole": 0.25, "min_silk_clearance": 0.0},
        "rule_severities": {"lib_footprint_mismatch": "ignore"}}},
        "net_settings": {"classes": [{"name": "Default", "clearance": 0.15, "track_width": 0.25,
                                      "via_diameter": 0.6, "via_drill": 0.3, "priority": 2147483647}]},
        "meta": {"filename": NAME + ".kicad_pro", "version": 3}}
    json.dump(pro, open(os.path.join(HERE, NAME + ".kicad_pro"), "w"), indent=2)

if __name__ == "__main__":
    grove_footprint()
    project()
    schematic()
    build()
    print("ok")
