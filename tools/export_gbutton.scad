// One part of the simple button in mounting position (see tools/export_gbutton.sh)
include <../scad/grove_button_module.scad>
part = "none";
A = "cover"; B = "all";
if (A == "plate") ghost_plate_slot();
if (A == "pcb") ghost_grove_pcb(board_off, pcb_z);
if (A == "switch") ghost_switch();
if (A == "socket") ghost_socket();
if (A == "cable") cable();
if (A == "cover") cover();
if (A == "frame") frame();
if (A == "rivets") ghost_rivets();
if (A == "cap") cap();
