include <../scad/button_led_module.scad>
part = "none";
A = "plate"; B = "cover";
module P(n) {
    if (n == "plate") ghost_plate_t();
    if (n == "board") ghost_board();
    if (n == "cover") cover();
    if (n == "frame") frame();
    if (n == "rivets") ghost_rivets();
    if (n == "cap") cap();
}
intersection() { P(A); P(B); }
