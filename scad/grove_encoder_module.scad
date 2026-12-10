// =============================================================
//  Simon Says · SUPSI MAInD Physical Computing
//  Module cover: Grove Encoder (Seeed 111020001)
//
//  A white cover that sits on the black MDF plate and holds
//  the Grove Encoder board, plus a knob for the shaft.
//  All sizes in mm. Change the parameters below, then
//  render one part at a time (set `part`) and export STL.
// =============================================================

/* [What to show] */
// assembly = everything in place (with ghost board and plate)
// cover / knob = single part, already oriented for printing
part = "assembly"; // [assembly, section, cover, knob, frame, board, plate, rivets, pcb, encoder, connector]

/* [Construction system] */
grid_pitch   = 10;      // hole pitch of the plate grid
plate_t      = 4;       // MDF plate thickness
module_r     = 8;       // plan corner radius of every white module
edge_r       = 2;       // rounding of the top edge
layer_h      = 0.2;     // print layer height (stepped bridges over the bushing hole)
wall         = 2;       // wall thickness
top_t        = 2;       // top thickness (sits on the encoder body)

/* [Fixing to the plate] */
// "rivet": Essentra USR-1131 unscrewing snap rivet, pushed in FROM THE TOP
//   through a plinth around the cover; the legs snap under the plate.
//   The plinth is as high as the rivet head: the heads sit in counterbores,
//   flush with its top, one in each corner.
//   Hole 5.0, head 12 x 3.9, length 11, grip 1.5-6.0 (Essentra catalogue).
//   Grip used: tab (1.6) + MDF (4) = 5.6. The cover clamps the board:
//   pillars press it from above, a printed frame holds it from below,
//   so the board needs no screws.
// "screw": M3 from under the plate into bosses, board on M2 screws (old version)
fixing       = "rivet"; // [rivet, screw]
grid_hole_d  = 5;       // plate grid holes: 5 for the rivets, 3.2 for M3
rivet_hole_d = 5.2;     // hole in the tab (5.0 + print clearance)
rivet_head_d = 12;      // installed head: 12 wide, 3.65 high (sleeve 1.25 + pin 2.4), from the STEP
tab_t        = 1.6;     // floor under the rivet head: floor + MDF must stay inside the grip 1.5-6.0
rivets       = 4;       // [2, 4] rivets: one in each corner, or 2 on a diagonal
// Two modules must fit side by side on the grid: 4 rows apart in y (34.64 mm),
// 7 pitches apart in x (70 mm). So the plinth stays under 34.64 x 70.
plinth_m     = 3.5;     // the plinth sticks out this much around the cover (y): 26 + 7 = 33
flange_w     = 69;      // plinth width (x): rivets at +-25, 1 mm gap to the next module
plinth_h     = 5.4;     // floor 1.6 + installed rivet head 3.65 (+0.15): heads flush
plinth_er    = 1;       // top edge radius of the plinth
plinth_bev   = 1;       // 45 deg bevel on the bottom edge of the plinth (on the MDF)
cover_bev    = 1.2;     // 45 deg concave bevel where the cover rises from the plinth
cbore_d      = 12.4;    // counterbore for the 12 mm rivet head
frame_band   = 1.2;     // width of the frame that holds the board edge from below (clears the 0603 under the board)
clamp        = 0.1;     // preload: pillars stop this much below the board top
post_d       = 3.6;     // frame posts under the ears (clear the encoder pins at x = -7.6)
boss_hole_d  = 2.5;
boss_d       = 6;
boss_depth   = 10;

/* [Grove Encoder board: from Seeed Eagle file v0.9b] */
// Board outline, holes and part positions are taken from the Eagle file.
// Board: 20 x 20 with two ears (holes at x = +-10) and two notches (y = +-10).
pcb_t        = 1.6;
pcb_hole_d   = 2.2;
pcb_hole_x   = 10;
enc_pos      = [-0.635, 0];  // encoder (shaft axis) on the board, rotated 90 deg
con_pos      = [-1.016, 0];  // Grove connector, on the underside, rotated 270 deg
shaft_x      = enc_pos[0];
shaft_y      = enc_pos[1];
// Modules are always symmetric and centred: the board moves inside the cover
// so that the shaft sits on the module axis (0, 0).
board_off    = [-shaft_x, -shaft_y];

/* [Grove connector: vertical SMD HY2.0-4P] */
// Housing footprint from the Eagle package (12.2 wide). Height from the
// bounding box of the Seeed SolidWorks model: the back of the module ends
// 7.99 mm behind the front of the board, so 7.99 - 1.6 = 6.4 mm.
con_w        = 12.2;     // pad span (used for clearances)
con_body_w   = 10;      // housing body: 4 pins at 2 mm + walls
con_d        = 6.1;
con_h        = 6.4;
// The board floats so that the connector ends flush with the underside of
// the plate: the plug goes in from below, through a slot in the plate.
pcb_z        = con_h - plate_t;
slot_clear   = 0.4;
// Round hole in the plate under every module, on the module axis: lets the board
// connector sink into the plate and the plug + cable pass from below.
// The connector footprint + clearance reaches r = 8.5 from the axis, so 18.
grove_hole_d = 18;
pin_len      = 1.5;   // encoder pins below the board after soldering

/* [Encoder EC11 type: from the encoder spec sheet] */
enc_body_w   = 11.7;
enc_body_d   = 13.4;
enc_body_h   = 6.5;     // body height above the board
bush_d       = 7;       // M7 x 0.75 threaded bushing
bush_h       = 7;       // bushing length above the body
shaft_d      = 6;
shaft_flat   = 4.5;     // D-cut: 6 mm with a flat at 4.5
shaft_len    = 16.1;    // shaft tip 22.6 mm above the board in the Seeed model, minus the 6.5 body
                        // (the datasheet variant with L20 would be 20)
shaft_flat_len = 10;

/* [Board support] */
// M2 self-tapping screws through the board holes (x = +-10) into two pillars
pillar_d     = 5;
pillar_hole_d = 1.8;
rib_t        = 3;       // ribs on the board ears (rivet version)

/* [Cover size] */
cover_w      = 36;      // x
cover_d      = 26;      // y: board 20 + 1 mm each side + walls

/* [Knob] */
knob_d       = 24;      // stays inside the cover depth
knob_min_h   = 15;     // the knob grows to cover the whole shaft (+2 mm)
knob_gap     = 1.2;     // gap between cover top and knob
knob_recess_d = 12;     // clears bushing and nut
knob_recess_h = 5.5;
bore_clear   = 0.2;     // printing tolerance on the D bore
marker       = true;    // small groove showing the knob position

$fn = 72;

// ---------- derived heights ----------
pcb_top   = pcb_z + pcb_t;
inner_top = pcb_top + enc_body_h;     // encoder body touches the inside of the top
cover_h   = inner_top + top_t;
shaft_top = inner_top + shaft_len;
knob_z    = cover_h + knob_gap;
knob_h    = max(knob_min_h, shaft_top - knob_z + 2);
echo(pcb_z = pcb_z, cover_h = cover_h, knob_z = knob_z, knob_h = knob_h);

// Board outline from the Eagle file (mm, board centre = 0,0)
pcb_outline = [[-10.0, 2.2], [-10.05, 2.113], [-10.447, 2.07], [-10.784, 1.979], [-11.1, 1.832], [-11.386, 1.632], [-11.632, 1.386], [-11.832, 1.1], [-11.979, 0.784], [-12.07, 0.447], [-12.1, 0.1], [-12.1, -0.1], [-12.07, -0.447], [-11.979, -0.784], [-11.832, -1.1], [-11.632, -1.386], [-11.386, -1.632], [-11.1, -1.832], [-10.784, -1.979], [-10.447, -2.07], [-10.1, -2.1], [-10.013, -2.15], [-10.0, -9.2], [-9.988, -9.339], [-9.952, -9.474], [-9.893, -9.6], [-9.813, -9.714], [-9.714, -9.813], [-9.6, -9.893], [-9.474, -9.952], [-9.339, -9.988], [-9.2, -10.0], [-2.2, -10.0], [-2.113, -9.95], [-2.07, -9.553], [-1.979, -9.216], [-1.832, -8.9], [-1.632, -8.614], [-1.386, -8.368], [-1.1, -8.168], [-0.784, -8.021], [-0.447, -7.93], [-0.1, -7.9], [0.1, -7.9], [0.447, -7.93], [0.784, -8.021], [1.1, -8.168], [1.386, -8.368], [1.632, -8.614], [1.832, -8.9], [1.979, -9.216], [2.07, -9.553], [2.1, -9.9], [2.15, -9.987], [9.2, -10.0], [9.339, -9.988], [9.474, -9.952], [9.6, -9.893], [9.714, -9.813], [9.813, -9.714], [9.893, -9.6], [9.952, -9.474], [9.988, -9.339], [10.0, -9.2], [10.0, -2.2], [10.05, -2.113], [10.447, -2.07], [10.784, -1.979], [11.1, -1.832], [11.386, -1.632], [11.632, -1.386], [11.832, -1.1], [11.979, -0.784], [12.07, -0.447], [12.1, -0.1], [12.1, 0.1], [12.07, 0.447], [11.979, 0.784], [11.832, 1.1], [11.632, 1.386], [11.386, 1.632], [11.1, 1.832], [10.784, 1.979], [10.447, 2.07], [10.1, 2.1], [10.013, 2.15], [10.0, 9.2], [9.988, 9.339], [9.952, 9.474], [9.893, 9.6], [9.813, 9.714], [9.714, 9.813], [9.6, 9.893], [9.474, 9.952], [9.339, 9.988], [9.2, 10.0], [2.2, 10.0], [2.113, 9.95], [2.07, 9.553], [1.979, 9.216], [1.832, 8.9], [1.632, 8.614], [1.386, 8.368], [1.1, 8.168], [0.784, 8.021], [0.447, 7.93], [0.1, 7.9], [-0.1, 7.9], [-0.447, 7.93], [-0.784, 8.021], [-1.1, 8.168], [-1.386, 8.368], [-1.632, 8.614], [-1.832, 8.9], [-1.979, 9.216], [-2.07, 9.553], [-2.1, 9.9], [-2.15, 9.987], [-9.2, 10.0], [-9.339, 9.988], [-9.474, 9.952], [-9.6, 9.893], [-9.714, 9.813], [-9.813, 9.714], [-9.893, 9.6], [-9.952, 9.474], [-9.988, 9.339], [-10.0, 9.2]];

// ---------- helpers ----------
module rounded_box(w, d, h, r, er) {
    // plan radius r, top edge radius er, flat bottom
    hull() for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * (w / 2 - r), sy * (d / 2 - r), 0]) {
            cylinder(r = r, h = h - er);
            translate([0, 0, h - er])
                rotate_extrude() translate([r - er, 0]) circle(r = er);
        }
}

module d_shaft(d, flat, len) {
    intersection() {
        cylinder(d = d, h = len);
        translate([-d / 2, -d / 2, 0]) cube([flat, d, len]);
    }
}

// Grid holes that fall inside the cover footprint, used for the bosses.
// Hex-staggered grid: rows every pitch*sqrt(3)/2, odd rows shifted half a pitch.
boss_pos = [ for (sx = [-1, 1], sy = [-1, 1])
                [sx * 1.5 * grid_pitch, sy * grid_pitch * sqrt(3) / 2] ];

// Rivets: first staggered grid holes outside the cover with room for the 12 mm head
// (x = 2.5 pitches, y = one row)
// Four holes, symmetric; two rivets on a diagonal are enough (rivets = 4 for all)
rivet_holes = [ for (sx = [-1, 1], sy = [-1, 1]) [sx * 2.5 * grid_pitch, sy * grid_pitch * sqrt(3) / 2] ];
rivet_pos = rivets == 4 ? rivet_holes : [rivet_holes[3], rivet_holes[0]];
// plinth: on y it sticks out plinth_m around the cover; width is flange_w
plinth_d = cover_d + 2 * plinth_m;
plinth_r = module_r + plinth_m;

// Frame under the board: fills the inside of the cover up to the board, and
// leaves the board free except a band along its edge (pins, parts, connector)
module frame() {
    linear_extrude(pcb_z) difference() {
        offset(r = -0.3) rounded_rect2d(cover_w - 2 * wall, cover_d - 2 * wall, module_r - wall);
        translate(board_off) offset(delta = -frame_band) polygon(pcb_outline);
    }
    // posts right under the pillars: the board ears are pinched between post and pillar
    for (sx = [-1, 1]) translate([board_off[0] + sx * pcb_hole_x, board_off[1], 0]) {
        cylinder(d = post_d, h = pcb_z);
        // locating pin in the ear hole (shorter than the board)
        cylinder(d = pcb_hole_d - 0.3, h = pcb_z + pcb_t - 0.4);
    }
}
module rounded_rect2d(w, d, r) {
    hull() for (sx = [-1, 1], sy = [-1, 1]) translate([sx * (w / 2 - r), sy * (d / 2 - r)]) circle(r = r);
}

// Encoder and connector in their own package coordinates, placed like the Eagle file
module at_board() { translate([board_off[0], board_off[1], 0]) children(); }
module at_encoder() { translate([enc_pos[0], enc_pos[1], 0]) rotate([0, 0, 90]) children(); }
module at_connector() { translate([con_pos[0], con_pos[1], 0]) rotate([0, 0, 270]) mirror([1, 0, 0]) children(); }
// connector housing footprint in package coordinates
module con_footprint(c = 0) { translate([-con_w / 2 - c, -0.6 - c]) square([con_w + 2 * c, con_d + 2 * c]); }

// ---------- cover ----------
module cover() {
    difference() {
        union() {
            difference() {
                rounded_box(cover_w, cover_d, cover_h, module_r, edge_r);
                // hollow
                translate([0, 0, -0.01])
                    rounded_box(cover_w - 2 * wall, cover_d - 2 * wall,
                                inner_top + 0.01, module_r - wall, 0.01);
            }
            // fixing to the plate: tabs outside the cover, or bosses for screws
            if (fixing == "rivet") {
                // plinth around the cover, symmetric, only outside the cavity
                difference() {
                    union() {
                        difference() {
                            rounded_box(flange_w, plinth_d, plinth_h, plinth_r, plinth_er);
                            // bevel on the bottom edge
                            translate([0, 0, -0.01]) difference() {
                                linear_extrude(plinth_bev + 0.01) offset(delta = 1) rounded_rect2d(flange_w, plinth_d, plinth_r);
                                hull() {
                                    linear_extrude(0.01) offset(delta = -plinth_bev) rounded_rect2d(flange_w, plinth_d, plinth_r);
                                    translate([0, 0, plinth_bev]) linear_extrude(0.02) rounded_rect2d(flange_w, plinth_d, plinth_r);
                                }
                            }
                        }
                        // concave bevel at the foot of the cover
                        hull() {
                            translate([0, 0, plinth_h - 0.01]) linear_extrude(0.01) offset(delta = cover_bev) rounded_rect2d(cover_w, cover_d, module_r);
                            translate([0, 0, plinth_h + cover_bev - 0.01]) linear_extrude(0.01) rounded_rect2d(cover_w, cover_d, module_r);
                        }
                    }
                    // the cavity goes through the bevel too (it was left as a 1.2 mm slab inside the cover)
                    translate([0, 0, -0.01]) linear_extrude(plinth_h + cover_bev + 0.02)
                        rounded_rect2d(cover_w - 2 * wall, cover_d - 2 * wall, module_r - wall);
                }
            } else {
                for (p = boss_pos) translate([p[0], p[1], 0])
                    cylinder(d = boss_d, h = inner_top);
            }
            // on the board ears: with rivets, ribs across the cover clamp the board
            // (printed upright they bridge between the long walls: no supports);
            // with screws, pillars that take M2
            if (fixing == "rivet") {
                for (sx = [-1, 1]) translate([board_off[0] + sx * pcb_hole_x - rib_t / 2, -cover_d / 2 + 0.5, pcb_top - clamp])
                    cube([rib_t, cover_d - 1, inner_top - pcb_top + clamp + 0.01]);
            } else {
                for (sx = [-1, 1]) translate([board_off[0] + sx * pcb_hole_x, board_off[1], pcb_top])
                    cylinder(d = pillar_d, h = inner_top - pcb_top + 0.01);
            }
        }
        // bushing hole
        translate([shaft_x + board_off[0], shaft_y + board_off[1], inner_top - 1])
            cylinder(d = bush_d + 0.4, h = top_t + 2);
        // printed upright the roof is a bridge across y, and the hole would break it: stepped bridges
        // (first layer: a slot along y from wall to wall, second: a square, then the round hole)
        translate([shaft_x + board_off[0], shaft_y + board_off[1], inner_top - 1]) {
            translate([-(bush_d + 0.4) / 2, -(cover_d / 2 - wall), 0]) cube([bush_d + 0.4, cover_d - 2 * wall, 1 + layer_h]);
            translate([-(bush_d + 0.4) / 2, -(bush_d + 0.4) / 2, 0]) cube([bush_d + 0.4, bush_d + 0.4, 1 + 2 * layer_h]);
        }
        // rivet holes in the tabs, or screw holes in the bosses and pillars
        if (fixing == "rivet") {
            for (p = rivet_holes) translate([p[0], p[1], 0]) {
                // counterbore for the head, flush with the top of the plinth
                translate([0, 0, tab_t]) cylinder(d = cbore_d, h = plinth_h);
                // hole through the floor
                translate([0, 0, -0.01]) cylinder(d = rivet_hole_d, h = tab_t + 0.02);
            }
        } else {
            for (p = boss_pos) translate([p[0], p[1], -0.01]) cylinder(d = boss_hole_d, h = boss_depth);
            for (sx = [-1, 1]) translate([board_off[0] + sx * pcb_hole_x, board_off[1], pcb_top - 0.01])
                cylinder(d = pillar_hole_d, h = inner_top - pcb_top - 0.5);
        }
        // room for the encoder body (package outline from the Eagle file)
        translate([0, 0, pcb_top - 0.01]) at_board() at_encoder()
            translate([-5.85 - 0.3, -6.5 - 0.3, 0]) cube([11.7 + 0.6, 13.75 + 0.6, enc_body_h + 0.02]);
    }
}

// ---------- knob ----------
// round body, printed face down: the last part of the top rounding (flatter than 45 deg, on the bed) is a 45 deg chamfer
module knob_body() {
    R = knob_d / 2;
    arc = [ for (a = [0 : 5 : 45]) [R - edge_r + edge_r * cos(a), knob_h - edge_r + edge_r * sin(a)] ];
    e = arc[len(arc) - 1];
    rotate_extrude() polygon(concat([[0, 0], [R, 0]], arc, [[e[0] - (knob_h - e[1]), knob_h], [0, knob_h]]));
}
module knob() {
    difference() {
        knob_body();
        // underside recess over bushing and nut
        translate([0, 0, -0.01]) cylinder(d = knob_recess_d, h = knob_recess_h);
        // D bore up to the shaft tip (+0.5 clearance)
        translate([0, 0, -0.01])
            rotate([0, 0, 90]) d_shaft(shaft_d + bore_clear, shaft_flat + bore_clear, shaft_top - knob_z + 0.5);  // flat as on the encoder (at_encoder turns it 90 deg)
        // position marker on top
        if (marker)
            translate([knob_d / 2 - 7, -0.75, knob_h - 0.8])
                cube([5, 1.5, 1]);
    }
}

// ---------- ghosts (for the assembly view only) ----------
// Preview plate: rounded corners, only whole grid holes (none cut by the edge)
ghost_plate_w = 80;
ghost_plate_d = 50;
ghost_plate_r = module_r;
module ghost_plate() {
    m = grid_hole_d / 2 + 2;   // at least 2 mm of MDF around every hole
    color("#1b1b1a") difference() {
        translate([0, 0, -plate_t]) linear_extrude(plate_t)
            rounded_rect2d(ghost_plate_w, ghost_plate_d, ghost_plate_r);
        for (j = [-4 : 4], i = [-5 : 5]) let (
            x = i * grid_pitch + ((abs(j) % 2) * grid_pitch / 2),
            y = j * grid_pitch * sqrt(3) / 2)
            if (abs(x) <= ghost_plate_w / 2 - m && abs(y) <= ghost_plate_d / 2 - m
                && norm([x, y]) > grove_hole_d / 2 + 4)
                translate([x, y, -plate_t - 1]) cylinder(d = grid_hole_d, h = plate_t + 2, $fn = 24);
        // round hole for the Grove connector, plug and cable
        translate([0, 0, -plate_t - 1]) cylinder(d = grove_hole_d, h = plate_t + 2, $fn = 96);
    }
}
module ghost_pcb() {
    // board
    color("#2f6b3a") at_board() translate([0, 0, pcb_z]) linear_extrude(pcb_t) difference() {
        polygon(pcb_outline);
        for (sx = [-1, 1]) translate([sx * pcb_hole_x, 0]) circle(d = pcb_hole_d);
        // plated holes for the encoder pins and lugs (Eagle package 5P-13.75X11.7X6.5H)
        at_encoder() {
            for (p = [[-2.5, -7.5], [0, -7.5], [2.5, -7.5], [2.5, 7], [-2.5, 7]]) translate(p) circle(d = 1.2, $fn = 16);
            for (sx = [-1, 1]) translate([sx * 5.5, 0]) square([1.5, 2], center = true);
        }
    }
}
module ghost_encoder() {
    // encoder, package coordinates: body 11.7 x 13.75, shaft at 0,0
    at_board() translate([0, 0, pcb_top]) at_encoder() {
        color("#9a9a96") translate([-5.85, -6.5, 0]) cube([11.7, 13.75, enc_body_h - 1]);
        color("#c9c9c6") translate([-5.85, -6.5, enc_body_h - 1]) cube([11.7, 13.75, 1]);
        color("#c9c9c6") translate([0, 0, enc_body_h]) cylinder(d = bush_d, h = bush_h);
        color("#d8d8d5") translate([0, 0, enc_body_h]) d_shaft(shaft_d, shaft_flat, shaft_len);
        // pins through the board
        color("#b8b8b4") for (p = [[-2.5, -7.5], [0, -7.5], [2.5, -7.5], [2.5, 7], [-2.5, 7]])
            translate([p[0], p[1], -pcb_t - pin_len]) cylinder(d = 0.8, h = pin_len + pcb_t + 1, $fn = 12);
        color("#b8b8b4") for (sx = [-1, 1])
            translate([sx * 5.5 - 0.4, -0.7, -pcb_t - pin_len]) cube([0.8, 1.4, pin_len + pcb_t + 1]);
    }
}
module ghost_connector() {
    // Grove connector, vertical, on the underside: opening faces down
    color("#f4f1e6") at_board() translate([0, 0, pcb_z]) mirror([0, 0, 1]) at_connector() difference() {
        linear_extrude(con_h) translate([-con_body_w / 2, -0.6]) square([con_body_w, con_d]);   // housing body, narrower than the pads
        translate([0, 0, con_h - 5.5]) linear_extrude(6) translate([-10 / 2, 0.4]) square([10, 4.4]);
    }
    // small parts on the underside (0603)
    color("#3a3a38") at_board() for (p = [[4.445, -7.62], [4.445, 7.62], [4.445, -5.08], [4.445, 5.207], [-6.985, -8.255], [3.683, -1.778]])
        translate([p[0] - 0.8, p[1] - 0.4, pcb_z - 0.5]) cube([1.6, 0.8, 0.5]);
}
// Essentra USR-1131, only for the assembly view, rebuilt from the Essentra STEP
// (parts/USR-1131.stp: cylinders, cones and planes read from the file).
// Installed state: the pin is pushed down 2 mm from the "as supplied" STEP
// and its head rests on the sleeve. z = 0 is the underside of the sleeve head.
//  sleeve: head 12 (0.25 edge + 65 deg cone up to 7.7, 1.25 high), legs 11 long:
//          5 under the head, barbs out to 6.2, tip 3.3, four slots
//  pin:    head 7.95 x 2.4 with chamfered top and Phillips recess, shank 3
module rivet_sleeve() {
    difference() {
        // legs drawn as installed: squeezed straight through floor + plate (grip g),
        // then the barbs open under the plate; tip as in the STEP
        let (g = tab_t + plate_t) rotate_extrude($fn = 72) polygon([
            [1.5, 1.25], [3.86, 1.25], [6.0, 0.25], [6.0, 0], [2.45, 0],
            [2.45, -g], [3.11, -g - 1.4], [2.43, -8.88], [1.66, -11.0], [1.5, -11.0]
        ]);
        // four slots that split the legs
        for (a = [0, 90]) rotate([0, 0, a + 45])
            translate([-0.4, -4, -11.1]) cube([0.8, 8, 10.1]);
    }
}
module rivet_pin() {
    drop = 2.0;
    translate([0, 0, -drop]) difference() {
        rotate_extrude($fn = 72) polygon([
            [0, -7.55], [0.94, -7.55], [1.5, -7.04], [1.5, 3.25], [3.975, 3.25],
            [3.975, 4.65], [3.0, 5.65], [0, 5.65]
        ]);
        // Phillips recess: four arms (0.8 wide at the centre, 0.6 at the ends, 0.6 deep)
        // and a central pyramid 1.2 deep
        translate([0, 0, 5.65]) {
            for (a = [0, 90]) rotate([0, 0, a]) hull() {
                translate([-2.5, -0.3, -0.6]) cube([5, 0.6, 0.61]);
                translate([-0.6, -0.4, -0.6]) cube([1.2, 0.8, 0.61]);
            }
            rotate([0, 0, 45]) cylinder(r1 = 0.15, r2 = 1.9, h = 1.21, center = false, $fn = 4);
            translate([0, 0, -1.2]) rotate([0, 0, 45]) cylinder(r1 = 0.1, r2 = 1.9, h = 1.21, $fn = 4);
        }
    }
}
module ghost_rivets() {
    for (p = rivet_pos) translate([p[0], p[1], tab_t]) {
        color("#262625") rivet_sleeve();
        color("#1c1c1b") rivet_pin();
    }
}
module ghost_board() { ghost_pcb(); ghost_encoder(); ghost_connector(); }

// ---------- output ----------
if (part == "assembly") {
    ghost_plate();
    ghost_board();
    color("#f2f2ee") cover();
    if (fixing == "rivet") { color("#f2f2ee") frame(); ghost_rivets(); }
    color("#f2f2ee") translate([shaft_x + board_off[0], shaft_y + board_off[1], knob_z]) knob();
} else if (part == "cover") {
    // printed upright, plinth on the bed: the roof bridges the 22 mm cavity,
    // the ribs bridge between the long walls, the counterbores open upwards
    cover();
} else if (part == "board") {
    ghost_board();
} else if (part == "pcb") {
    ghost_pcb();
} else if (part == "encoder") {
    ghost_encoder();
} else if (part == "connector") {
    ghost_connector();
} else if (part == "section") {
    // half section on y = 0, to check the clamping of the board
    difference() {
        union() { ghost_plate(); ghost_board(); color("#f2f2ee") cover(); color("#dcdcd6") frame(); ghost_rivets(); }
        translate([-60, 0, -20]) cube([120, 60, 60]);
    }
} else if (part == "frame") {
    // prints as it is
    frame();
} else if (part == "rivets") {
    ghost_rivets();
} else if (part == "plate") {
    ghost_plate();
} else if (part == "knob") {
    // print upside down: top face on the bed
    translate([0, 0, knob_h]) rotate([180, 0, 0]) knob();
}
