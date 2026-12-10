// =============================================================
//  Simon Says · SUPSI MAInD Physical Computing
//  Module: LED button, on our own board (pcb/led-button, v0.3)
//
//  Board 28 x 22: tactile switch in the centre, 4 WS2812B around it,
//  three through-hole Grove sockets underneath (LED IN, BTN, LED OUT).
//  The cap goes into the cover from below, before the board: a flange
//  at its foot stops under the roof, on a 45 deg seat. The switch
//  pushes it up against the seat, so it never rattles; pressing it
//  moves it down by the switch travel. A collar on the roof makes the
//  bore a long rail, so the cap cannot tilt and jam when it is pressed
//  on an edge (as on the simple button). The board sits on a printed
//  frame (pins in its four holes) and two ribs of the cover press its
//  edges from above. Same plinth and rivets as the encoder. Sizes in mm.
//  Board coordinates here have y up: KiCad (x, y) -> (x, -y).
// =============================================================

include <kit_common.scad>

/* [What to show] */
part = "assembly"; // [assembly, section, cover, cap, frame, board, plate, rivets]

/* [Board: pcb/led-button v0.3] */
pcb_w        = 28;
pcb_d        = 22;
pcb_r        = 3;
pcb_holes    = [ for (sx = [-1, 1], sy = [-1, 1]) [sx * 11.8, sy * 8.8] ];
sw_body      = [4.2, 2.8]; // C&K KMR2 (KiCad footprint and 3D model SW_Push_1P1T_NO_CK_KMR2)
sw_h         = 1.9;     // actuator top above the board (KMR2 3D model: 1.9); check on a real part
sw_act_d     = 3.2;
led          = [5, 5, 1.6];
led_pos      = [ for (sx = [-1, 1], sy = [-1, 1]) [sx * 7, sy * 5] ];
pin_tip      = 2.0;     // Grove pins sticking out on top after soldering: MEASURE (or trim)
// Grove sockets underneath, Seeed 110990030, housing 10 x 5 (-2.2..+2.8 from the pins, latch side): [centre, size]
// LED IN latch towards the edge, LED OUT towards the centre (turned like LED IN), BTN towards the edge
con_h        = 6.4;     // housing height under the board: ESTIMATED, as the encoder socket
grove        = [[[-11.3, 0], [5, 10]], [[10.7, 0], [5, 10]], [[0, 8.4], [10, 5]]];
grove_pins   = concat([ for (s = [-1, 1], k = [-3, -1, 1, 3]) [s * 11, k] ], [ for (k = [-3, -1, 1, 3]) [k, 8.1] ]);
pcb_z        = con_h - plate_t;   // the sockets reach the underside of the plate
pcb_top      = pcb_z + pcb_t;
// the real board from KiCad (tools/export_button.sh): bare board and top components, y up, board underside at z 0
board_3d     = "../pcb/led-button/out/3d/";
use_kicad_3d = true;   // false: simple boxes instead (if the KiCad export is missing)

/* [Plate hole: a T around the three sockets] */
hole_clear   = 0.5;
hole_a       = [14.4, 5.6];       // half sizes: LED IN and LED OUT, across
hole_b       = [5.6, 11.5];       // BTN, up to y = 11.5
hole_r       = 1.5;

/* [Cover] */
cover_d      = 28;      // the board is 22 deep: 1 mm each side + walls
plinth_m     = 2.5;     // plinth 28 + 5 = 33, as the encoder (max 34.64)
roof_t       = 3;       // seat cone 1.5 + 1.5 straight
collar_h     = 5;       // collar on the roof: the bore is roof_t - seat_h + collar_h long
collar_w     = 2.4;     // wall of the collar
rib_x        = [12.4, 14.4];      // ribs on the board edges, clear of the Grove pins (x 11.7)

/* [Cap: white or translucent PLA, it lets the light through] */
cap_d        = 20;      // through the roof
cap_clear    = 0.2;     // radial, in the roof hole
flange_d     = 23;      // under the roof: the cavity is 24 deep
funnel_clear = 0.25;    // radial, between the flange and the funnel under the roof
funnel_lift  = 2.5;     // the funnel goes down 5 mm near the corners of its band: the roof is lifted so it stays 1.3 over the board
band_h       = 0.6;     // straight band at the foot of the flange
cap_up       = 2;       // how far the cap stands above the collar
cap_wall     = 1.2;
cap_top_t    = 1.2;     // diffuser
stem_d       = 3;       // on the switch

$fn = 96;

// ---------- derived ----------
sw_top    = pcb_top + sw_h;
flange_z  = pcb_top + pin_tip + 0.6 + funnel_lift;   // foot of the cap: clear of the pins, and room for the funnel over the board
seat_z    = flange_z + band_h;                       // flat underside of the roof
seat_h    = (flange_d - cap_d) / 2;                  // 45 deg cone from flange_d to cap_d
cover_h   = seat_z + roof_t;
collar_top = cover_h + collar_h;
cap_top   = collar_top + cap_up;
echo(pcb_top = pcb_top, sw_top = sw_top, flange_z = flange_z, cover_h = cover_h, rail = roof_t - seat_h + collar_h, cap_top = cap_top);

// ---------- 2D ----------
module pcb2d() {
    difference() {
        rounded_rect2d(pcb_w, pcb_d, pcb_r);
        for (p = pcb_holes) translate(p) circle(d = pcb_hole_d, $fn = 24);
    }
}
module plate_hole2d(grow = 0) {
    offset(delta = grow) union() {
        rounded_rect2d(2 * hole_a[0], 2 * hole_a[1], hole_r);
        translate([0, hole_b[1] / 2]) rounded_rect2d(2 * hole_b[0], hole_b[1], hole_r);
        square([2 * hole_b[0], 2 * hole_a[1]], center = true);
    }
}
function in_hole(x, y, m) = (abs(x) < hole_a[0] + m && abs(y) < hole_a[1] + m)
                         || (abs(x) < hole_b[0] + m && y > 0 && y < hole_b[1] + m);
module cavity2d(d = 0) { offset(delta = d) rounded_rect2d(cover_w - 2 * wall, cover_d - 2 * wall, module_r - wall); }

// ---------- cover ----------
module cover() {
    difference() {
        union() {
            shell(cover_h, seat_z);
            // 45 deg funnel under the roof, from the walls up to the rim of the opening (printable upright)
            roof_funnel(flange_d / 2 + funnel_clear, seat_z);
            // collar: the bore goes on above the roof
            translate([0, 0, cover_h - 0.01]) rotate_extrude() hull() {
                square([cap_d / 2 + cap_clear + 0.5, collar_h + 0.01]);
                translate([cap_d / 2 + cap_clear + collar_w - 1, collar_h + 0.01 - 1]) circle(r = 1);
                square([cap_d / 2 + cap_clear + collar_w, collar_h - 1]);
            }
            // two ribs bridging between the long walls, pressing the board edges
            intersection() {
                for (sx = [-1, 1]) translate([sx > 0 ? rib_x[0] : -rib_x[1], -cover_d / 2, pcb_top - clamp])
                    cube([rib_x[1] - rib_x[0], cover_d, seat_z - pcb_top + clamp + 0.01]);
                linear_extrude(cover_h) cavity2d(wall / 2);
            }
        }
        // bore of the cap through roof and collar, with the 45 deg seat under the roof
        translate([0, 0, seat_z - 0.01]) cylinder(d = cap_d + 2 * cap_clear, h = cover_h + collar_h);
        translate([0, 0, seat_z - 0.01]) cylinder(d1 = flange_d + 0.02, d2 = cap_d - 0.02, h = seat_h + 0.02);
    }
}

// ---------- cap: inserted from below, flange under the roof ----------
module cap() {
    difference() {
        union() {
            translate([0, 0, flange_z]) cylinder(d = flange_d, h = band_h);
            translate([0, 0, seat_z]) cylinder(d1 = flange_d, d2 = cap_d, h = seat_h);
            translate([0, 0, flange_z]) cap_body(cap_d, cap_top - flange_z, edge_r);
        }
        // hollow: the LEDs light it from inside
        translate([0, 0, flange_z - 0.01]) cylinder(d = cap_d - 2 * cap_wall, h = cap_top - cap_top_t - flange_z + 0.01);
        // the flange is hollow too, with the same wall
        translate([0, 0, flange_z - 0.01]) cylinder(d1 = flange_d - 2 * cap_wall, d2 = cap_d - 2 * cap_wall, h = seat_h + band_h);
    }
    // stem on the switch
    translate([0, 0, sw_top]) cylinder(d = stem_d, h = cap_top - cap_top_t - sw_top + 0.01);
}

// ---------- frame: on the plate around the hole, pins in the board holes ----------
module frame() {
    linear_extrude(pcb_z) difference() {
        cavity2d(-0.3);
        plate_hole2d(0.3);
    }
    for (p = pcb_holes) translate([p[0], p[1], 0]) cylinder(d = pcb_hole_d - 0.3, h = pcb_z + pcb_t - 0.4, $fn = 24);
}

// ---------- ghosts ----------
module ghost_board() {
    if (use_kicad_3d) translate([0, 0, pcb_z]) {
        color("#1f4d2c") import(str(board_3d, "pcb.stl"), convexity = 4);
        color("#e9e6dc") import(str(board_3d, "parts.stl"), convexity = 4);
    } else {
        color("#1f4d2c") translate([0, 0, pcb_z]) linear_extrude(pcb_t) pcb2d();
        translate([0, 0, pcb_top]) {
            color("#2b2b2b") translate([-sw_body[0] / 2, -sw_body[1] / 2, 0]) cube([sw_body[0], sw_body[1], sw_h - 0.5]);
            color("#1c1c1b") cylinder(d = sw_act_d, h = sw_h, $fn = 24);
            for (p = led_pos) translate([p[0] - led[0] / 2, p[1] - led[1] / 2, 0]) {
                color("#f4f2ea") cube([led[0], led[1], led[2] - 0.05]);
                color("#fffbe0") translate([led[0] / 2, led[1] / 2, led[2] - 0.05]) cylinder(d = 3.6, h = 0.05, $fn = 24);
            }
            color("#1c1c1b") translate([-1.5, -4 - 1.5, 0]) cube([3, 3, 1.1]);              // U1
        }
    }
    color("#b8b8b0") for (p = grove_pins) translate([p[0] - 0.32, p[1] - 0.32, pcb_top]) cube([0.64, 0.64, pin_tip]);
    color("#f4f1e6") for (g = grove) translate([g[0][0] - g[1][0] / 2, g[0][1] - g[1][1] / 2, pcb_z - con_h]) cube([g[1][0], g[1][1], con_h]);
}
// preview plate with the T hole, only whole grid holes
module ghost_plate_t() {
    m = grid_hole_d / 2 + 2;
    color("#1b1b1a") difference() {
        translate([0, 0, -plate_t]) linear_extrude(plate_t) difference() {
            rounded_rect2d(ghost_plate_w, ghost_plate_d, module_r);
            plate_hole2d();
        }
        for (j = [-4 : 4], i = [-5 : 5]) let (
            x = i * grid_pitch + ((abs(j) % 2) * grid_pitch / 2),
            y = j * grid_pitch * sqrt(3) / 2)
            if (abs(x) <= ghost_plate_w / 2 - m && abs(y) <= ghost_plate_d / 2 - m && !in_hole(x, y, grid_hole_d / 2 + 1.5))
                translate([x, y, -plate_t - 1]) cylinder(d = grid_hole_d, h = plate_t + 2, $fn = 24);
    }
}

// ---------- output ----------
if (part == "assembly") {
    ghost_plate_t();
    ghost_board();
    color("#9c9d98") cover();
    color("#9c9d98") frame();
    ghost_rivets();
    color("#f1efe9", .7) cap();
} else if (part == "section") {
    difference() {
        union() { ghost_plate_t(); ghost_board(); color("#9c9d98") cover(); color("#9c9d98") frame();
                  ghost_rivets(); color("#f1efe9") cap(); }
        translate([-60, 0, -20]) cube([120, 60, 80]);
    }
} else if (part == "cover") {
    cover();                                                   // upright, plinth on the bed
} else if (part == "cap") {
    translate([0, 0, cap_top]) rotate([180, 0, 0]) cap();      // top on the bed
} else if (part == "frame") {
    frame();
} else if (part == "board") {
    ghost_board();
} else if (part == "plate") {
    ghost_plate_t();
} else if (part == "rivets") {
    ghost_rivets();
}
