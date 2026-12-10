// One part of the LED button in mounting position (see tools/export_button.sh)
include <../scad/button_led_module.scad>
part = "none";
A = "cover"; B = "all";
if (A == "plate") ghost_plate_t();
if (A == "board") ghost_board();
if (A == "cover") cover();
if (A == "frame") frame();
if (A == "rivets") ghost_rivets();
if (A == "cap") cap();
