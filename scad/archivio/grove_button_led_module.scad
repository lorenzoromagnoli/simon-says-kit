// =============================================================
//  Simon Says · SUPSI MAInD Physical Computing
//  Module: LED button
//  Seeed Grove - Button (P) 111020000 + Adafruit 1558 NeoPixel
//
//  Like an arcade button. The cover, riveted to the plate, has a
//  round well on top. The cap has a base (a skirt) that slides in
//  the well and two snap tabs that hold it in. The NeoPixel stands
//  still on two posts in the middle of the well: its wires go
//  straight down inside the cover and never move. A leg of the cap
//  presses the tactile switch, which sits off the axis so that the
//  LED can stay in the centre.
//  Same plinth, rivets and footprint as the encoder. Sizes in mm.
// =============================================================

include <kit_common.scad>

/* [What to show] */
part = "assembly"; // [assembly, section, cover, cap, frame, board, plate, rivets]

/* [Grove - Button (P): ESTIMATED] */
// Same board as Grove Button v1.0 with the Grove socket on the back (Seeed wiki:
// the versions differ only in the socket direction). v1.0 positions estimated from
// its PDF (+-0.3), riferimenti/grove-button/board.json. Turned with the ears on x:
// switch at (3.6, 0), socket at (-3.8, 0) on the board.
sw_board     = [3.6, 0];
con_board    = [-3.8, 0];
// The board moves +3.7 in the cover: the switch goes off the axis (7.3), leaving
// the centre to the LED; the ear reaches 15.8, inside the wall at 16.
board_off    = [3.7, 0];
sw_pos       = sw_board + board_off;       // switch in module coordinates
sw_body      = 6;
sw_body_h    = 3.5;
sw_h         = 5;       // actuator top above the board: MEASURE
sw_act_d     = 3.5;
con_body     = [5, 10]; // socket on the back: ESTIMATED
con_h        = 6.4;     // same vertical Grove socket as the encoder
pcb_z        = con_h - plate_t;
pcb_top      = pcb_z + pcb_t;
grove_hole_d = 24;      // socket near the axis + the LED wires along the left edge of the board

/* [NeoPixel: Adafruit 1558, turned 90 deg] */
np_w         = 10.16;   // x (turned)
np_d         = 12.7;    // y
np_hole_x    = 3.81;    // its two holes, on x after the turn
np_pad_y     = 5.08;    // two rows of 3 pads, on y after the turn
np_led_h     = 1.6;

/* [Cover] */
cover_h      = 16;      // taller than the encoder: the cap base needs a long guide
floor_t      = 1.5;     // floor of the well, bridging between the long walls
floor_z      = pcb_top + sw_body_h + 0.3;   // just above the switch body
well_d       = 20.2;    // well for the cap base
lip_h        = 1;       // lip at the top of the well: the snap tabs catch under it
lip_in       = 0.5;     // how far the lip sticks into the well
post_d       = 4;       // NeoPixel posts (pins into its holes)
np_z         = floor_z + floor_t + 4;       // underside of the NeoPixel

/* [Cap: white or translucent PLA, it lets the light through] */
cap_d        = 24;      // as the encoder knob
cap_gap      = 1.2;     // cap edge above the cover, as the knob
cap_top_t    = 1.2;     // thin top: diffuser
diffuse      = 5;       // LED to the inside of the cap top
skirt_t      = 1.0;
skirt_clear  = 0.2;     // skirt in the well
tab_w        = 4;       // snap tabs, two, on y
leg_w        = 2.4;     // clears the NeoPixel posts

$fn = 72;

// ---------- derived ----------
sw_top    = pcb_top + sw_h;
cap_z     = cover_h + cap_gap;
cap_top   = np_z + pcb_t + np_led_h + diffuse + cap_top_t;
cap_h     = cap_top - cap_z;
skirt_d   = well_d - 2 * lip_in - 2 * skirt_clear;   // passes through the lip
tab_out   = well_d / 2 - 0.3 - skirt_d / 2;         // tabs reach out under the lip (square corners clear the well)
skirt_bot = floor_z + floor_t + 1;           // 1 mm above the floor when released
tab_z     = cover_h - lip_h - 0.7;           // tabs rest under the lip
echo(floor_z = floor_z, sw_top = sw_top, np_z = np_z, cap_h = cap_h, guide = cover_h - skirt_bot);

// ---------- cover ----------
module cover() {
    difference() {
        union() {
            shell(cover_h, cover_h - top_t);
            ear_ribs(board_off, pcb_top, floor_z + 0.01);
            // well: tube from the floor to the top, and the floor
            intersection() {
                union() {
                    translate([0, 0, floor_z]) cylinder(d = well_d + 2 * 2, h = cover_h - floor_z);
                    translate([0, 0, floor_z]) linear_extrude(floor_t) offset(delta = 0.5) rounded_rect2d(cover_w - 2 * wall, cover_d - 2 * wall, module_r - wall);
                }
                translate([0, 0, -1]) linear_extrude(cover_h + 2) rounded_rect2d(cover_w - 0.1, cover_d - 0.1, module_r);
            }
            // NeoPixel posts on the floor, with pins in its holes
            for (sx = [-1, 1]) translate([sx * np_hole_x, 0, floor_z + floor_t - 0.01]) {
                cylinder(d = post_d, h = np_z - floor_z - floor_t + 0.01);
                cylinder(d = 1.9, h = np_z - floor_z - floor_t + pcb_t - 0.3);
            }
        }
        // the well, with the lip at the top
        translate([0, 0, floor_z + floor_t]) cylinder(d = well_d, h = cover_h);
        translate([0, 0, cover_h - lip_h]) cylinder(d = well_d - 2 * lip_in, h = lip_h + 1);
        // lead-in chamfer over the lip, for snapping the cap in
        translate([0, 0, cover_h - 0.5]) cylinder(d1 = well_d - 2 * lip_in, d2 = well_d + 0.6, h = 0.51);
        // window in the floor for the leg of the cap and the switch
        translate([sw_pos[0] - sw_body / 2 - 0.4, sw_pos[1] - sw_body / 2 - 0.4, floor_z - 0.01])
            cube([sw_body + 0.8, sw_body + 0.8, floor_t + 0.02]);
        // holes in the floor under the two pad rows: the LED wires go down inside
        for (sy = [-1, 1]) translate([-3.6, sy * np_pad_y - 0.9, floor_z - 0.01]) cube([7.2, 1.8, floor_t + 0.02]);
        // LED wires: from the floor holes over the board, through a notch in the left rib,
        // then down beside the board (frame passage) into the plate hole
        translate([board_off[0] - pcb_hole_x - rib_t, 2.5, pcb_top + 0.6]) cube([rib_t * 2, 6, floor_z - pcb_top - 0.6 + 0.01]);
        // room for the switch body under the floor
        translate([sw_pos[0] - sw_body / 2 - 0.4, sw_pos[1] - sw_body / 2 - 0.4, pcb_top - 0.01])
            cube([sw_body + 0.8, sw_body + 0.8, sw_body_h + 0.3]);
    }
}

// ---------- frame under the board, with a passage for the LED wires ----------
module frame() {
    difference() {
        grove_frame(board_off, pcb_z);
        // wires come down on the left of the board, above y = 2.5 (clear of the ear)
        translate([-cover_w / 2, 2.5, -0.01]) cube([cover_w / 2 + board_off[0] - pcb_hole_x - 2.4, 6, pcb_z + 1]);
    }
}

// ---------- cap: top + base (skirt) that slides in the well + leg on the switch ----------
module cap() {
    difference() {
        union() {
            translate([0, 0, cap_z]) rounded_box(cap_d, cap_d, cap_h, cap_d / 2 - 0.01, edge_r);
            // skirt down into the well
            translate([0, 0, skirt_bot]) cylinder(d = skirt_d, h = cap_top - cap_top_t - skirt_bot + 0.01);
            // two snap tabs under the lip (on y)
            for (sy = [-1, 1]) translate([-tab_w / 2, sy > 0 ? skirt_d / 2 - 0.5 : -skirt_d / 2 - tab_out, tab_z])
                hull() {
                    cube([tab_w, tab_out + 0.5, 0.6]);
                    translate([0, sy > 0 ? 0 : tab_out, -1.2]) cube([tab_w, 0.5, 0.01]);
                }
        }
        // hollow: the NeoPixel and its posts stay inside, still
        translate([0, 0, skirt_bot - 0.01]) cylinder(d = skirt_d - 2 * skirt_t, h = cap_top - cap_top_t - skirt_bot + 0.01);
        // the outer rim is a thin wall too: the cap is a shell, like the knob
        translate([0, 0, cap_z - 0.01]) difference() {
            cylinder(d = cap_d - 2 * skirt_t - 0.2, h = cap_h - cap_top_t + 0.01);
            translate([0, 0, -0.01]) cylinder(d = skirt_d - 0.01, h = cap_h + 1);
        }
        // slits beside the tabs, so they can flex
        for (sy = [-1, 1], sx = [-1, 1]) translate([sx * (tab_w / 2 + 0.3) - 0.3, sy > 0 ? skirt_d / 2 - 2 : -skirt_d / 2 - 1, skirt_bot - 0.01])
            cube([0.6, 3, tab_z + 1 - skirt_bot]);
    }
    // leg from the skirt down to the switch actuator
    translate([sw_pos[0] - leg_w / 2, sw_pos[1] - leg_w / 2, sw_top])
        cube([skirt_d / 2 - sw_pos[0] + leg_w / 2 - 0.3, leg_w, skirt_bot - sw_top + 1]);
}

// ---------- ghosts ----------
module ghost_board() {
    ghost_grove_pcb(board_off, pcb_z);
    translate([board_off[0], board_off[1], 0]) {
        color("#2b2b2b") translate([sw_board[0] - sw_body / 2, sw_board[1] - sw_body / 2, pcb_top]) cube([sw_body, sw_body, sw_body_h]);
        color("#1c1c1b") translate([sw_board[0], sw_board[1], pcb_top + sw_body_h]) cylinder(d = sw_act_d, h = sw_h - sw_body_h);
        color("#f4f1e6") translate([con_board[0] - con_body[0] / 2, con_board[1] - con_body[1] / 2, pcb_z - con_h]) cube([con_body[0], con_body[1], con_h]);
    }
}
module ghost_neopixel() {
    translate([0, 0, np_z]) {
        color("#1f5c34") difference() {
            translate([-np_w / 2, -np_d / 2, 0]) cube([np_w, np_d, pcb_t]);
            for (sx = [-1, 1]) translate([sx * np_hole_x, 0, -1]) cylinder(d = 2.2, h = 4, $fn = 16);
        }
        color("#fffbe8") translate([-2.5, -2.5, pcb_t]) cube([5, 5, np_led_h]);
    }
}

// ---------- output ----------
if (part == "assembly") {
    ghost_plate(grove_hole_d);
    ghost_board();
    color("#9c9d98") cover();
    color("#9c9d98") frame();
    ghost_rivets();
    ghost_neopixel();
    color("#f1efe9", .6) cap();
} else if (part == "section") {
    difference() {
        union() { ghost_plate(grove_hole_d); ghost_board(); color("#9c9d98") cover(); color("#9c9d98") frame();
                  ghost_rivets(); ghost_neopixel(); color("#f1efe9") cap(); }
        translate([-60, 0, -20]) cube([120, 60, 80]);
    }
} else if (part == "cover") {
    cover();                                                   // upright, plinth on the bed
} else if (part == "cap") {
    translate([0, 0, cap_top]) rotate([180, 0, 0]) cap();      // top on the bed, skirt and leg up
} else if (part == "frame") {
    frame();
} else if (part == "board") {
    ghost_board();
} else if (part == "plate") {
    ghost_plate(grove_hole_d);
} else if (part == "rivets") {
    ghost_rivets();
}
