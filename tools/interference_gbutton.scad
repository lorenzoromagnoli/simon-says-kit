include <../scad/grove_button_module.scad>
part = "none";
A = "plate"; B = "cover";
module P(n) {
    if (n == "plate") ghost_plate_slot();
    if (n == "board") ghost_board();
    if (n == "cable") cable();
    if (n == "cover") cover();
    if (n == "frame") frame();
    if (n == "rivets") ghost_rivets();
    if (n == "cap") cap();
}
intersection() { P(A); P(B); }
