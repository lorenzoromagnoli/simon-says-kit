// =============================================================
//  Simon Says · SUPSI MAInD Physical Computing
//  Module: simple button, standard Seeed Grove Button (101020003)
//
//  The standard Grove Button has its socket on top, next to the switch:
//  the cable plugs in from above. Inside the cover it goes up, bends
//  90 deg towards -x, away from the switch, and 90 deg down into a
//  channel between the left ear and the wall, then through a slot in
//  the frame and in the plate. To open that channel the board is moved
//  only 1 mm to -x: the switch stays 2.6 mm off the axis.
//  The cap is the one of the LED button: it goes into the cover from
//  below, before the board, and a flange at its foot stops under the
//  roof on a 45 deg seat; the switch spring keeps it there. A collar
//  on the roof makes the bore a long rail, so the cap cannot tilt and
//  jam when it is pressed on an edge. Its stem is off the axis, over
//  the switch: a rib on the cap, in a groove of the bore, keeps it
//  from turning. The board is pressed near its corners by four
//  brackets on the long walls, out of the way of the flange; their
//  45 deg underside lets the cover print upright without supports.
//  Same plinth and four rivets as the encoder. Sizes in mm.
//
//  Board sizes are ESTIMATED from the PDF of the Grove Button v1.0
//  (riferimenti/grove-button/board.json, +-0.3), turned so the ears
//  are on x: switch at (+3.6, 0), socket at (-3.8, 0).
//  To measure on a real board: switch height, socket and plug height.
// =============================================================

include <kit_common.scad>

/* [What to show] */
part = "assembly"; // [assembly, section, cover, cap, frame, board, cable, plate, rivets]

/* [Board: Grove Button, turned with the ears on x] */
board_off    = [-1, 0];     // just enough for the cable channel on the left: the switch is 2.6 mm off the axis
pcb_z        = 3;       // frame under the board: clears the through-hole pins underneath
sw_pos       = [3.6, 0];    // on the board
sw_body      = [6, 6, 3.5];   // 6 x 6 tactile switch
sw_act_d     = 3.5;
sw_h         = 11;      // MEASURED: underside of the board to the top of the switch, not pressed
con_pos      = [-3.8, 0];   // on the board
con_size     = [5, 10, 6];    // vertical 4P 2.0 socket: x, y (pin row), height (estimate)
plug_h       = 10;      // MEASURED: socket with the plug in, above the board

/* [Cable: Grove 4-wire flat cable] */
cable_t      = 1.4;     // thickness (x)
cable_w      = 5.2;     // width (y), along the pin row
cable_h      = 13;      // MEASURED on a real module: underside of the board to the top of the cable bend (it bends by itself)
bend_r       = 3;       // the two 90 deg bends in the cover (centreline): gentler than the cable does by itself
chan_x       = -14.55;  // centre of the descending leg: between the left ear (-13.1) and the wall (-16)

/* [Plate slot: the plug passes through it from below] */
slot_c       = [-14.55, 0];
slot_size    = [6, 11.4];
slot_r       = 2;

/* [Cover: 2 mm deeper than the standard, for the flange of the cap] */
cover_d      = 28;
plinth_m     = 2.5;     // plinth stays 69 x 33

/* [Cap: as on the LED button, in a rail] */
cap_d        = 20;      // through the roof
cap_clear    = 0.2;     // radial, in the bore
flange_d     = 23;      // under the roof: the cavity is 24 deep
funnel_clear = 0.25;    // radial, between the flange and the funnel under the roof
band_h       = 0.6;     // straight band at the foot of the flange
roof_t       = 3;       // seat cone 1.5 + 1.5 straight
collar_h     = 5;       // collar on the roof: the bore is roof_t - seat_h + collar_h long
collar_w     = 2.4;     // wall of the collar
cap_up       = 2;       // how far the cap stands above the collar
cap_wall     = 1.2;
cap_top_t    = 1.6;
stem_d       = 3;       // on the switch
cable_gap    = 0.8;     // between the cable and the foot of the cap
key_w        = 2;       // rib on the cap (y), in a groove of the bore, at +x: the cap cannot turn
key_d        = 0.8;     // how far the rib stands out of the cap
key_clear    = 0.2;

/* [Brackets on the long walls, pressing the board near its corners] */
brk_tip      = 9.2;     // |y| of the inner edge: 0.8 over the board (edge at 10)
brk_foot     = 3.1;     // lowest point, at the wall: just over the frame
brk_x_in     = 7.8;     // |x| of the inner end: out of the circle of the flange

$fn = 72;

// ---------- derived ----------
pcb_top    = pcb_z + pcb_t;
sw_x       = board_off[0] + sw_pos[0];                 // 0: on the axis
con_x      = board_off[0] + con_pos[0];
sw_top     = pcb_z + sw_h;
plug_top   = pcb_top + plug_h;                         // where the cable leaves the plug
run_z      = plug_top + bend_r;                        // centreline of the run towards the channel
cable_top  = run_z + cable_t / 2;
flange_z   = cable_top + cable_gap;                    // foot of the cap, over the cable
seat_z     = flange_z + band_h;                        // flat underside of the roof
seat_h     = (flange_d - cap_d) / 2;                   // 45 deg cone from flange_d to cap_d
inner_top  = seat_z;
cover_h    = seat_z + roof_t;
collar_top = cover_h + collar_h;
cap_top    = collar_top + cap_up;
echo(pcb_top = pcb_top, sw_top = sw_top, plug_top = plug_top, cable_top = cable_top, flange_z = flange_z, cover_h = cover_h,
     rail = roof_t - seat_h + collar_h, cap_top = cap_top);

// ---------- 2D ----------
module cavity2d(d = 0) { offset(delta = d) rounded_rect2d(cover_w - 2 * wall, cover_d - 2 * wall, module_r - wall); }
module slot2d(grow = 0) { translate(slot_c) offset(delta = grow) rounded_rect2d(slot_size[0], slot_size[1], slot_r); }
function in_slot(x, y, m) = abs(x - slot_c[0]) < slot_size[0] / 2 + m && abs(y - slot_c[1]) < slot_size[1] / 2 + m;

// ---------- brackets: on the long walls, near the corners of the board ----------
// Section across the wall: 45 deg underside from the wall (printable upright), then 1.4 flat over the board.
module brackets() {
    yw = cover_d / 2 - wall;                 // inner face of the long wall
    zc = pcb_top - clamp;                    // pressing face
    intersection() {
        for (sx = [-1, 1], sy = [-1, 1]) let (
            xe = sx < 0 ? board_off[0] - 10 - 0.5 : board_off[0] + 10 + 0.5,       // just past the board edge
            x0 = min(sx * brk_x_in, xe), x1 = max(sx * brk_x_in, xe))
            translate([x0, 0, 0]) mirror([0, sy < 0 ? 1 : 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0)
                polygon([[yw + wall, brk_foot], [yw + wall, zc + 2.5], [brk_tip, zc + 2.5], [brk_tip, zc],
                         [yw - (zc - brk_foot), zc], [yw, brk_foot]]);
        linear_extrude(cover_h) offset(delta = wall / 2) rounded_rect2d(cover_w - 2 * wall, cover_d - 2 * wall, module_r - wall);
    }
}

// ---------- cover ----------
module cover() {
    difference() {
        union() {
            shell(cover_h, seat_z);
            // 45 deg funnel under the roof, from the walls up to the rim of the opening (printable upright)
            roof_funnel(flange_d / 2 + funnel_clear, seat_z);
            // collar: the bore goes on above the roof
            translate([0, 0, cover_h - 0.01]) rotate_extrude() hull() {
                square([cap_d / 2 + cap_clear + collar_w, 0.01]);
                square([cap_d / 2 + cap_clear + 0.5, collar_h + 0.01]);
                translate([cap_d / 2 + cap_clear + collar_w - 1, collar_h + 0.01 - 1]) circle(r = 1);
                translate([0, 0]) square([cap_d / 2 + cap_clear + collar_w, collar_h - 1]);
            }
            brackets();
        }
        // bore of the cap through roof and collar, with the 45 deg seat under the roof
        translate([0, 0, seat_z - 0.01]) cylinder(d = cap_d + 2 * cap_clear, h = cover_h + collar_h);
        translate([0, 0, seat_z - 0.01]) cylinder(d1 = flange_d + 0.02, d2 = cap_d - 0.02, h = seat_h + 0.02);
        // groove for the rib of the cap: open below (the cap comes from there), closed 1 mm under the top of the collar
        translate([cap_d / 2 - 0.5, -key_w / 2 - key_clear, seat_z - 0.01]) cube([key_d + key_clear + 0.5, key_w + 2 * key_clear, collar_top - 1 - seat_z + 0.01]);
    }
}

// ---------- cap: inserted from below, flange under the roof, stem on the switch ----------
module cap() {
    difference() {
        union() {
            translate([0, 0, flange_z]) cylinder(d = flange_d, h = band_h);
            translate([0, 0, seat_z]) cylinder(d1 = flange_d, d2 = cap_d, h = seat_h);
            translate([0, 0, flange_z]) cap_body(cap_d, cap_top - flange_z, edge_r);
        }
        translate([0, 0, flange_z - 0.01]) cylinder(d = cap_d - 2 * cap_wall, h = cap_top - cap_top_t - flange_z + 0.01);
        translate([0, 0, flange_z - 0.01]) cylinder(d1 = flange_d - 2 * cap_wall, d2 = cap_d - 2 * cap_wall, h = seat_h + band_h);
    }
    // rib in the groove of the bore: from the flange up to 1.5 under the top of the collar
    translate([cap_d / 2 - 0.5, -key_w / 2, flange_z]) cube([key_d + 0.5, key_w, collar_top - 1.5 - flange_z]);
    // stem on the switch, off the axis
    translate([sw_x, 0, sw_top]) cylinder(d = stem_d, h = cap_top - cap_top_t - sw_top + 0.01, $fn = 32);
}

// ---------- frame: band under the board, posts and pins under the ears, open on the left for the cable ----------
module frame() {
    difference() {
        grove_frame(board_off, pcb_z);
        // the cable slides in from the left side, up to the ear post, before the cover goes on
        translate([-cover_w, -(cable_w / 2 + 0.8), -0.01]) cube([cover_w / 2 + cover_w / 2 + board_off[0] - pcb_hole_x - post_d / 2 - 0.3, cable_w + 1.6, pcb_z + 0.02]);
    }
}

// ---------- ghosts ----------
module ghost_switch() {
    translate([board_off[0], board_off[1], pcb_top]) {
        color("#2b2b2b") translate([sw_pos[0] - sw_body[0] / 2, sw_pos[1] - sw_body[1] / 2, 0]) cube(sw_body);
        color("#1c1c1b") translate([sw_pos[0], sw_pos[1], sw_body[2] - 0.01]) cylinder(d = sw_act_d, h = sw_top - pcb_top - sw_body[2] + 0.01, $fn = 32);
    }
}
// vertical socket and the plug in it
module ghost_socket() {
    translate([board_off[0], board_off[1], pcb_top]) {
        color("#f4f1e6") translate([con_pos[0] - con_size[0] / 2, con_pos[1] - con_size[1] / 2, 0]) difference() {
            cube(con_size);
            translate([0.6, 0.6, 1]) cube([con_size[0] - 1.2, con_size[1] - 1.2, con_size[2]]);
        }
        color("#e9e4d4") translate([con_pos[0] - con_size[0] / 2 + 0.7, con_pos[1] - con_size[1] / 2 + 0.7, 1.2])
            cube([con_size[0] - 1.4, con_size[1] - 1.4, plug_top - pcb_top - 1.2]);
    }
}
module ghost_board() {
    ghost_grove_pcb(board_off, pcb_z);
    ghost_switch();
    ghost_socket();
}
// cable centreline: up from the plug, U towards -x, down the channel and through the plate
module cable() {
    x1 = con_x - bend_r; x2 = chan_x + bend_r;
    color("#c63b2b") {
        for (b = [[x1, 0], [x2, 90]])
            translate([b[0], 0, run_z - bend_r]) rotate([90, 0, 0]) rotate([0, 0, b[1]]) rotate_extrude(angle = 90, $fn = 48)
                translate([bend_r, 0]) square([cable_t, cable_w], center = true);
        translate([x2 - 0.01, -cable_w / 2, run_z - cable_t / 2]) cube([x1 - x2 + 0.02, cable_w, cable_t]);
        translate([chan_x - cable_t / 2, -cable_w / 2, -plate_t - 6]) cube([cable_t, cable_w, run_z - bend_r + plate_t + 6 + 0.01]);
    }
}
// preview plate with the cable slot, only whole grid holes
module ghost_plate_slot() {
    m = grid_hole_d / 2 + 2;
    color("#1b1b1a") difference() {
        translate([0, 0, -plate_t]) linear_extrude(plate_t) difference() {
            rounded_rect2d(ghost_plate_w, ghost_plate_d, module_r);
            slot2d();
        }
        for (j = [-4 : 4], i = [-5 : 5]) let (
            x = i * grid_pitch + ((abs(j) % 2) * grid_pitch / 2),
            y = j * grid_pitch * sqrt(3) / 2)
            if (abs(x) <= ghost_plate_w / 2 - m && abs(y) <= ghost_plate_d / 2 - m && !in_slot(x, y, grid_hole_d / 2 + 1.5))
                translate([x, y, -plate_t - 1]) cylinder(d = grid_hole_d, h = plate_t + 2, $fn = 24);
    }
}

// ---------- output ----------
if (part == "assembly") {
    ghost_plate_slot();
    ghost_board();
    cable();
    color("#9c9d98") cover();
    color("#9c9d98") frame();
    ghost_rivets();
    color("#2a2a29") cap();
} else if (part == "section") {
    difference() {
        union() { ghost_plate_slot(); ghost_board(); cable(); color("#9c9d98") cover(); color("#9c9d98") frame();
                  ghost_rivets(); color("#2a2a29") cap(); }
        translate([-60, 0, -20]) cube([120, 60, 80]);
    }
} else if (part == "cover") {
    cover();                                                   // upright, plinth on the bed
} else if (part == "cap") {
    translate([0, 0, cap_top]) rotate([180, 0, 0]) cap();      // top on the bed, pin up
} else if (part == "frame") {
    frame();
} else if (part == "board") {
    ghost_board();
} else if (part == "cable") {
    cable();
} else if (part == "plate") {
    ghost_plate_slot();
} else if (part == "rivets") {
    ghost_rivets();
}
