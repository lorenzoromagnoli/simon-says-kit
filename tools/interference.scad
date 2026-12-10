include <../scad/grove_encoder_module.scad>
part = "none";
A = "plate"; B = "cover";
module P(n) {
    if (n == "plate") ghost_plate();
    if (n == "pcb") ghost_pcb();
    if (n == "encoder") ghost_encoder();
    if (n == "connector") ghost_connector();
    if (n == "cover") cover();
    if (n == "frame") frame();
    if (n == "rivets") ghost_rivets();
    if (n == "knob") translate([shaft_x + board_off[0], shaft_y + board_off[1], knob_z]) knob();
}
intersection() { P(A); P(B); }
