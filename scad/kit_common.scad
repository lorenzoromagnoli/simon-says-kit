// =============================================================
//  Simon Says · SUPSI MAInD Physical Computing
//  kit_common.scad: what every module shares
//
//  Construction system, plinth with four flush rivets, Grove 1U
//  board outline, printed frame under the board, preview plate and
//  rivets. Use it with include <kit_common.scad>, then set the
//  module's own sizes (cover_h, inner_top, board_off, pcb_z...).
// =============================================================

/* [Construction system] */
grid_pitch   = 10;      // hole pitch of the plate grid
plate_t      = 4;       // MDF plate thickness
grid_hole_d  = 5;       // plate grid holes (rivets)
module_r     = 8;       // plan corner radius of every module
edge_r       = 2;       // rounding of the top edge
wall         = 2;       // wall thickness
top_t        = 2;       // top thickness

/* [Fixing: Essentra USR-1131 snap rivets, from the top] */
rivet_hole_d = 5.2;     // hole in the floor (5.0 + print clearance)
rivet_head_d = 12;      // installed head 12 x 3.65 (from the Essentra STEP)
tab_t        = 1.6;     // floor under the head: floor + MDF = 5.6, grip 1.5-6.0
rivets       = 4;       // [2, 4]
// Two modules side by side on the grid: 4 rows apart in y (34.64), 7 pitches in x (70).
cover_w      = 36;      // standard cover, x
cover_d      = 26;      // standard cover, y: a Grove 1U board (20) + 1 mm each side + walls
plinth_m     = 3.5;     // plinth around the cover (y): 26 + 7 = 33
flange_w     = 69;      // plinth width (x)
plinth_h     = 5.4;     // floor 1.6 + rivet head 3.65: heads flush
plinth_er    = 1;
plinth_bev   = 1;       // 45 deg bevel on the bottom edge of the plinth
cover_bev    = 1.2;     // concave 45 deg bevel at the foot of the cover
cbore_d      = 12.4;    // counterbore for the rivet head
plinth_d     = cover_d + 2 * plinth_m;
plinth_r     = module_r + plinth_m;
rivet_holes  = [ for (sx = [-1, 1], sy = [-1, 1]) [sx * 2.5 * grid_pitch, sy * grid_pitch * sqrt(3) / 2] ];
rivet_pos    = rivets == 4 ? rivet_holes : [rivet_holes[3], rivet_holes[0]];

/* [Grove 1U board, ears on x] */
pcb_t        = 1.6;
pcb_hole_d   = 2.2;
pcb_hole_x   = 10;
frame_band   = 1.2;     // frame under the board edge
post_d       = 3.6;     // frame posts under the ears
clamp        = 0.1;     // preload of the ribs on the ears
rib_t        = 3;       // ribs across the cover, on the ears

// Grove 1U outline from the Seeed Eagle files (1U-DIM-W/-DRILL), ears on x
pcb_outline = [[-10.0, 2.2], [-10.05, 2.113], [-10.447, 2.07], [-10.784, 1.979], [-11.1, 1.832], [-11.386, 1.632], [-11.632, 1.386], [-11.832, 1.1], [-11.979, 0.784], [-12.07, 0.447], [-12.1, 0.1], [-12.1, -0.1], [-12.07, -0.447], [-11.979, -0.784], [-11.832, -1.1], [-11.632, -1.386], [-11.386, -1.632], [-11.1, -1.832], [-10.784, -1.979], [-10.447, -2.07], [-10.1, -2.1], [-10.013, -2.15], [-10.0, -9.2], [-9.988, -9.339], [-9.952, -9.474], [-9.893, -9.6], [-9.813, -9.714], [-9.714, -9.813], [-9.6, -9.893], [-9.474, -9.952], [-9.339, -9.988], [-9.2, -10.0], [-2.2, -10.0], [-2.113, -9.95], [-2.07, -9.553], [-1.979, -9.216], [-1.832, -8.9], [-1.632, -8.614], [-1.386, -8.368], [-1.1, -8.168], [-0.784, -8.021], [-0.447, -7.93], [-0.1, -7.9], [0.1, -7.9], [0.447, -7.93], [0.784, -8.021], [1.1, -8.168], [1.386, -8.368], [1.632, -8.614], [1.832, -8.9], [1.979, -9.216], [2.07, -9.553], [2.1, -9.9], [2.15, -9.987], [9.2, -10.0], [9.339, -9.988], [9.474, -9.952], [9.6, -9.893], [9.714, -9.813], [9.813, -9.714], [9.893, -9.6], [9.952, -9.474], [9.988, -9.339], [10.0, -9.2], [10.0, -2.2], [10.05, -2.113], [10.447, -2.07], [10.784, -1.979], [11.1, -1.832], [11.386, -1.632], [11.632, -1.386], [11.832, -1.1], [11.979, -0.784], [12.07, -0.447], [12.1, -0.1], [12.1, 0.1], [12.07, 0.447], [11.979, 0.784], [11.832, 1.1], [11.632, 1.386], [11.386, 1.632], [11.1, 1.832], [10.784, 1.979], [10.447, 2.07], [10.1, 2.1], [10.013, 2.15], [10.0, 9.2], [9.988, 9.339], [9.952, 9.474], [9.893, 9.6], [9.813, 9.714], [9.714, 9.813], [9.6, 9.893], [9.474, 9.952], [9.339, 9.988], [9.2, 10.0], [2.2, 10.0], [2.113, 9.95], [2.07, 9.553], [1.979, 9.216], [1.832, 8.9], [1.632, 8.614], [1.386, 8.368], [1.1, 8.168], [0.784, 8.021], [0.447, 7.93], [0.1, 7.9], [-0.1, 7.9], [-0.447, 7.93], [-0.784, 8.021], [-1.1, 8.168], [-1.386, 8.368], [-1.632, 8.614], [-1.832, 8.9], [-1.979, 9.216], [-2.07, 9.553], [-2.1, 9.9], [-2.15, 9.987], [-9.2, 10.0], [-9.339, 9.988], [-9.474, 9.952], [-9.6, 9.893], [-9.714, 9.813], [-9.813, 9.714], [-9.893, 9.6], [-9.952, 9.474], [-9.988, 9.339], [-10.0, 9.2]];

// ---------- helpers ----------
module rounded_box(w, d, h, r, er) {
    hull() for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * (w / 2 - r), sy * (d / 2 - r), 0]) {
            cylinder(r = r, h = h - er);
            translate([0, 0, h - er]) rotate_extrude() translate([r - er, 0]) circle(r = er);
        }
}
// Round body of a cap or knob, printed face down: straight side, top edge rounded with radius er,
// but the last part of the round (flatter than 45 deg, on the bed when printed) is a 45 deg chamfer.
module cap_body(d, h, er) {
    R = d / 2;
    arc = [ for (a = [0 : 5 : 45]) [R - er + er * cos(a), h - er + er * sin(a)] ];
    e = arc[len(arc) - 1];
    rotate_extrude() polygon(concat([[0, 0], [R, 0]], arc, [[e[0] - (h - e[1]), h], [0, h]]));
}
// Under the roof of a cover with a round opening (the seat of a cap, radius r0 with its clearance):
// a cover printed upright builds its roof as a bridge between the long walls, but the opening breaks
// the bridge, and its rim would hang in the air up to 3.5 mm from the nearest wall. This fills the
// space between rim and walls with a 45 deg funnel that rises from the walls to the rim, so the rim
// grows on something. Only in the band |x| < r0: beyond it the roof bridges from wall to wall.
module roof_funnel(r0, top_z) {
    low = top_z - 30;
    intersection() {
        difference() {
            translate([-r0, -cover_d, low]) cube([2 * r0, 2 * cover_d, top_z - low + 0.01]);
            rotate_extrude($fn = 96) polygon([[0, low - 1], [0, top_z + 1], [r0, top_z + 1], [r0, top_z], [r0 + top_z - low + 1, low - 1]]);
        }
        linear_extrude(top_z + 1) offset(delta = wall / 2) rounded_rect2d(cover_w - 2 * wall, cover_d - 2 * wall, module_r - wall);
    }
}
module rounded_rect2d(w, d, r) {
    hull() for (sx = [-1, 1], sy = [-1, 1]) translate([sx * (w / 2 - r), sy * (d / 2 - r)]) circle(r = r);
}

// ---------- shell: cover + plinth + counterbores, hollow up to inner_top ----------
// The module adds its own inside (ribs, pockets, holes) with union/difference.
module shell(cover_h, inner_top) {
    difference() {
        union() {
            difference() {
                rounded_box(cover_w, cover_d, cover_h, module_r, edge_r);
                translate([0, 0, -0.01]) rounded_box(cover_w - 2 * wall, cover_d - 2 * wall, inner_top + 0.01, module_r - wall, 0.01);
            }
            difference() {
                union() {
                    difference() {
                        rounded_box(flange_w, plinth_d, plinth_h, plinth_r, plinth_er);
                        translate([0, 0, -0.01]) difference() {
                            linear_extrude(plinth_bev + 0.01) offset(delta = 1) rounded_rect2d(flange_w, plinth_d, plinth_r);
                            hull() {
                                linear_extrude(0.01) offset(delta = -plinth_bev) rounded_rect2d(flange_w, plinth_d, plinth_r);
                                translate([0, 0, plinth_bev]) linear_extrude(0.02) rounded_rect2d(flange_w, plinth_d, plinth_r);
                            }
                        }
                    }
                    hull() {
                        translate([0, 0, plinth_h - 0.01]) linear_extrude(0.01) offset(delta = cover_bev) rounded_rect2d(cover_w, cover_d, module_r);
                        translate([0, 0, plinth_h + cover_bev - 0.01]) linear_extrude(0.01) rounded_rect2d(cover_w, cover_d, module_r);
                    }
                }
                translate([0, 0, -0.01]) linear_extrude(plinth_h + cover_bev + 0.02) rounded_rect2d(cover_w - 2 * wall, cover_d - 2 * wall, module_r - wall);
            }
        }
        for (p = rivet_holes) translate([p[0], p[1], 0]) {
            translate([0, 0, tab_t]) cylinder(d = cbore_d, h = plinth_h);
            translate([0, 0, -0.01]) cylinder(d = rivet_hole_d, h = tab_t + 0.02);
        }
    }
}
// ribs on the board ears, bridging between the long walls (printed upright)
module ear_ribs(board_off, pcb_top, inner_top) {
    // kept inside the cover: near the rounded corners a straight rib would poke out
    intersection() {
        for (sx = [-1, 1]) translate([board_off[0] + sx * pcb_hole_x - rib_t / 2, -cover_d / 2 + 0.5, pcb_top - clamp])
            cube([rib_t, cover_d - 1, inner_top - pcb_top + clamp + 0.01]);
        linear_extrude(inner_top + 1) offset(delta = wall / 2) rounded_rect2d(cover_w - 2 * wall, cover_d - 2 * wall, module_r - wall);
    }
}
// frame under a Grove 1U board: band along the edge, posts and locating pins under the ears
module grove_frame(board_off, pcb_z) {
    linear_extrude(pcb_z) difference() {
        offset(r = -0.3) rounded_rect2d(cover_w - 2 * wall, cover_d - 2 * wall, module_r - wall);
        translate(board_off) offset(delta = -frame_band) polygon(pcb_outline);
    }
    for (sx = [-1, 1]) translate([board_off[0] + sx * pcb_hole_x, board_off[1], 0]) {
        cylinder(d = post_d, h = pcb_z);
        cylinder(d = pcb_hole_d - 0.3, h = pcb_z + pcb_t - 0.4);
    }
}

// ---------- ghosts ----------
module ghost_grove_pcb(board_off, pcb_z) {
    color("#2f6b3a") translate([board_off[0], board_off[1], pcb_z]) linear_extrude(pcb_t) difference() {
        polygon(pcb_outline);
        for (sx = [-1, 1]) translate([sx * pcb_hole_x, 0]) circle(d = pcb_hole_d);
        children();
    }
}
// preview plate: rounded corners, only whole grid holes, round Grove hole in the centre
ghost_plate_w = 80;
ghost_plate_d = 50;
module ghost_plate(hole_d) {
    m = grid_hole_d / 2 + 2;
    color("#1b1b1a") difference() {
        translate([0, 0, -plate_t]) linear_extrude(plate_t) rounded_rect2d(ghost_plate_w, ghost_plate_d, module_r);
        for (j = [-4 : 4], i = [-5 : 5]) let (
            x = i * grid_pitch + ((abs(j) % 2) * grid_pitch / 2),
            y = j * grid_pitch * sqrt(3) / 2)
            if (abs(x) <= ghost_plate_w / 2 - m && abs(y) <= ghost_plate_d / 2 - m && norm([x, y]) > hole_d / 2 + 4)
                translate([x, y, -plate_t - 1]) cylinder(d = grid_hole_d, h = plate_t + 2, $fn = 24);
        translate([0, 0, -plate_t - 1]) cylinder(d = hole_d, h = plate_t + 2, $fn = 96);
    }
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
