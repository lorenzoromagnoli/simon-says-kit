"""Copy the board and add KiKit tab annotations (kikit:Tab) where the mouse bites may go.

Tabs are kept away from the Grove sockets (J1/J3 bodies span y -5..5 on the sides, J2 x -5..5 on
top), from the rounded corners (straight edges only within x +-11, y +-8) and from the +5V link
along the bottom edge. Board centre is (100, 100) mm in the file; 28 x 22 board.
"""
import os, sys
import pcbnew as P

src, dst = sys.argv[1], sys.argv[2]
LIB = os.path.join(os.path.dirname(__import__("kikit").__file__), "resources", "kikit.pretty")
W = 2.5   # tab width, mm
TABS = [  # (x, y) on the board edge, arrow angle (0 = +x, 90 = up): the arrow points INTO the board,
          # KiKit grows the tab outwards to the partition line and puts the mouse bites on this edge
    (14.0, -7.25, 180), (14.0, 7.25, 180),    # right edge (clear of the Grove courtyards, y +-5.1)
    (-14.0, -7.25, 0), (-14.0, 7.25, 0),    # left edge
    (-9.0, -11.0, 270), (9.0, -11.0, 270),    # top edge
    (-9.5, 11.0, 90), (9.5, 11.0, 90),        # bottom edge (clear of the +5V link at y 10.4)
]
b = P.LoadBoard(src)
for i, (x, y, a) in enumerate(TABS):
    f = P.FootprintLoad(LIB, "Tab")
    f.SetFPIDAsString("kikit:Tab")
    f.SetReference("KIKIT_TAB%d" % (i + 1))
    for g in f.GraphicalItems():
        if isinstance(g, P.PCB_TEXT) and g.GetText().startswith("KIKIT:"):
            g.SetText("KIKIT: width: %gmm" % W)
    b.Add(f)
    f.SetPosition(P.VECTOR2I_MM(100 + x, 100 + y))
    f.SetOrientationDegrees(a)
P.SaveBoard(dst, b)
