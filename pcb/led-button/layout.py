"""Simon Says LED button board: placement and routing, shared by generate.py and live.py.

Plain Python (no pcbnew), so it can be used both by KiCad's own Python (generate.py, builds the
files from scratch) and by kicad-python over the KiCad API (live.py, edits the board open in KiCad).
Board coordinates: local mm, board centre at (0, 0), y down (KiCad).
"""

S, W = 0.25, 0.4   # signal, power track widths
VIA = (0.6, 0.3)   # via diameter, drill

# placement: ref -> (x, y, rotation, side)
# Board 28 x 22 (v0.3): Grove sockets on the back at three edges, latches towards the edge:
# LED IN on the left, LED OUT on the right, BTN on top. Switch in the centre, 4 LEDs around it.
BW, BD, BR = 28.0, 22.0, 3.0          # board size and corner radius
HOLES = [(sx * 11.8, sy * 8.8) for sx in (-1, 1) for sy in (-1, 1)]   # 2.2 holes for the frame pins
LX, LY = 6.5, 5.0
PLACE = {   # written by live.py pull from the board open in KiCad
    "J1": (-11, 0, 90, "B"),
    "J2": (0, -8.1, 180, "B"),
    "J3": (11, 0, 90, "B"),
    "SW1": (0, 0, 0, "F"),
    "LED1": (-7, 5, 90, "F"),
    "LED2": (-7, -5, 90, "F"),
    "LED3": (7, -5, 90, "F"),
    "LED4": (7, 5, 90, "F"),
    "U1": (0, 4, 90, "F"),
    "C5": (0, 7.5, 0, "F"),
    "C6": (0, 9.5, 0, "F"),
    "R1": (0, -5.175, 90, "F"),
    "C1": (-6.5, 9.5, 0, "F"),
    "C2": (-6.5, -0.5, 0, "F"),
    "C3": (6.5, -0.5, 0, "F"),
    "C4": (6.5, 9.5, 0, "F"),
}

# Silkscreen texts, as set by Lorenzo in KiCad (live.py pull reads them back from the open board).
# GND labels as on Arduino boards: knockout box next to pin 4 of every Grove, on both sides.
# (text, x, y, angle, layer, (width, height), stroke, font, bold, knockout); the back ones are mirrored.
SILK = [
    ('NEOPIXELBTN v0.1', 0.0, 9.0, 0, 'B', (1.0, 1.0), 0.25, 'MichromaPF', True, False),
    ('BUTTON', 0.0, -4.2, 0, 'B', (0.7, 1.0), 0.125, 'MichromaPF', True, True),
    ('LED OUT', 7.5, 0.0, 90, 'B', (0.7, 1.0), 0.125, 'MichromaPF', True, True),
    ('LED IN', -8.0, 0.0, 90, 'B', (0.7, 1.0), 0.125, 'MichromaPF', True, True),
    ('GND', 3.5, -10.0, 0, 'B', (0.7, 1.0), 0.125, 'MichromaPF', True, True),
    ('GND', 13.0, -3.5, 90, 'B', (0.7, 1.0), 0.125, 'MichromaPF', True, True),
    ('GND', -13.0, -3.5, 270, 'B', (0.7, 1.0), 0.125, 'MichromaPF', True, True),
    ('GND', 4.0, -9.5, 0, 'F', (0.7, 1.0), 0.125, 'MichromaPF', True, True),
    ('GND', 13.0, -4.0, 90, 'F', (0.7, 1.0), 0.125, 'MichromaPF', True, True),
    ('GND', -12.5, -4.0, 90, 'F', (0.7, 1.0), 0.125, 'MichromaPF', True, True),
]

def routes(track, via, pad, S, W):
    # Top: +5V trunk on the left, a +5V link along the bottom edge, the LED chain except D1, the button.
    # Back (ground pour): DIN along the edge, D1 as a vertical run, BTN and VCC_BTN from J2,
    # +5V from J3 to LED3/C3 and LED4/C4.
    # --- input: J1 (left) -> under the board, along the bottom edge -> buffer U1, between U1 and C5
    track("DIN", "B", S, ["J1.1", (-9.6, 4.4), (-9.6, 8.9), (-8.6, 9.9), (3.0, 9.9), (3.0, 7.1), (2.2, 6.3)]); via("DIN", 2.2, 6.3)
    track("DIN", "F", S, [(2.2, 6.3), (0.0, 6.3), "U1.2"])
    # D0 goes up from U1, under the switch, then under LED1 into its outer pad
    track("D0", "F", S, ["U1.4", (0.95, 1.85), (-2.9, 1.85), (-3.45, 1.3), (-7.9, 1.3), (-8.65, 2.05), "LED1.4"])
    # --- LED chain: BL -> TL -> TR -> BR -> J3 (right)
    track("D1", "F", S, ["LED1.2", (-4.4, 8.9)]); via("D1", -4.4, 8.9)
    track("D1", "B", S, [(-4.4, 8.9), (-4.4, -9.3)]); via("D1", -4.4, -9.3)
    track("D1", "F", S, [(-4.4, -9.3), (-8.1, -9.3), (-8.65, -8.75), "LED2.4"])
    track("D2", "F", S, ["LED2.2", (-5.1, -2.3), (4.0, -2.3), (4.0, -6.6), (4.6, -7.2), "LED3.4"])
    track("D3", "F", S, ["LED3.2", (8.65, 0.4), (8.1, 0.95), (6.0, 0.95), (5.35, 1.6), "LED4.4"])
    track("DOUT", "F", S, ["LED4.2", (9.6, 6.5), (9.6, 3.5), (10.1, 3.0), "J3.1"])
    # --- button: J2 (top) -> 10k pull-down on top; to the switch underneath
    track("BTN", "F", S, ["J2.1", (-3.0, -5.6), (-1.75, -4.35), "R1.1"])
    track("BTN", "B", S, ["J2.1", (-3.0, -1.576), (-3.076, -1.5)]); via("BTN", -3.076, -1.5)
    track("BTN", "F", S, [(-3.076, -1.5), (-3.076, -0.226), "SW1.2L", "SW1.2R"])
    track("VCC_BTN", "B", S, ["J2.3", (1.0, -1.725)]); via("VCC_BTN", 1.0, -1.725)
    track("VCC_BTN", "F", S, [(1.0, -1.725), (1.0, -0.8)])
    track("VCC_BTN", "F", S, ["SW1.1L", "SW1.1R"])
    # --- ground: both layers are ground pours; every ground pad also gets its own via
    for p, x, y in (("R1.2", 0.0, -7.0), ("U1.1", -0.95, 4.0), ("U1.3", 0.95, 4.0),
                    ("LED1.3", -6.1, 3.9), ("LED2.3", -6.1, -6.0), ("LED3.3", 8.65, -5.9), ("LED4.3", 8.65, 4.0),
                    ("C1.2", -6.5, 8.55), ("C2.2", -5.725, 0.5), ("C4.2", 8.5, 9.5),
                    ("C5.2", 2.0, 7.9), ("C6.2", 1.9, 8.9)):
        track("GND", "F", S, [p, (x, y)]); via("GND", x, y)
    track("GND", "F", S, ["C3.2", (7.275, -4.725), (7.0, -5.0)])   # C3 shares the stitching via in LED3
    for x, y in ((0.0, -3.2), (-7.0, 5.0), (7.0, -5.0)):
        via("GND", x, y)   # stitching between the two ground pours
    # --- +5V, on top: left trunk from J1 to LED2/C2 and LED1/C1
    track("+5V", "F", W, ["J1.3", (-9.7, -1.0)])
    track("+5V", "F", W, [(-9.7, -2.55), (-9.7, 6.6), "LED1.1", "C1.1"])
    track("+5V", "F", W, [(-9.7, -2.55), "LED2.1"])
    track("+5V", "F", W, [(-9.7, -0.5), "C2.1"])
    #     the two sides joined along the bottom edge (the supply passes through to the next button), tap to C6
    track("+5V", "F", W, ["C4.1", (5.725, 10.4), (-6.85, 10.4), "C1.1"])
    track("+5V", "F", W, ["C6.1", (-0.775, 10.4)])
    track("+5V", "F", W, ["C6.1", "C5.1"])
    track("+5V", "F", W, ["U1.5", (-1.9, 3.9), (-1.9, 7.5), "C5.1"])
    #     right: LED3/C3 and LED4/C4 each with a via, joined to J3 underneath
    track("+5V", "F", W, ["LED3.1", (5.5, -1.75), (5.5, -3.5), (6.47, -4.47)]); via("+5V", 6.47, -4.47)
    track("+5V", "F", W, [(5.5, -1.75), "C3.1"])
    track("+5V", "F", W, ["LED4.1", "C4.1"])
    track("+5V", "F", W, ["LED4.1", (6.5, 7.45)]); via("+5V", 6.5, 7.45)
    track("+5V", "B", W, [(6.47, -4.47), (6.5, -4.439), (6.5, 7.45)])
    track("+5V", "B", W, ["J3.3", (8.5, -1.0), (7.5, 0.0), (6.5, 0.0)])
