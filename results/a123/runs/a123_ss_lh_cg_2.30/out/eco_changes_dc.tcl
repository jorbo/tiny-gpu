###############################################################################
# Change list, formatted for dc_shell -tcl
#
# NOTE - Assumes dc_shell is already in incremental mode
#
#
# 
#
###############################################################################
current_instance
current_instance {cores_0__core_instance}
size_cell {U10} {NBUFFX4_LVT}
size_cell {U11} {NBUFFX4_LVT}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
size_cell {U123} {OR2X2_LVT}
size_cell {U126} {OR3X2_LVT}
size_cell {U128} {OR2X2_LVT}
size_cell {U131} {NOR2X2_LVT}
size_cell {U21} {OR3X2_LVT}
size_cell {U23} {NAND2X2_LVT}
size_cell {U26} {AO22X2_LVT}
size_cell {U271} {OR2X2_LVT}
size_cell {U276} {OR2X2_LVT}
size_cell {U279} {NOR3X2_LVT}
size_cell {U280} {NOR2X2_LVT}
size_cell {U35} {NOR3X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__alu_instance}
size_cell {U99} {AO22X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
size_cell {U143} {NOR2X2_LVT}
size_cell {U158} {NOR3X2_LVT}
size_cell {U159} {NOR2X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U22} {INVX2_LVT}
size_cell {U25} {OR3X2_LVT}
size_cell {U26} {OR2X2_LVT}
size_cell {U288} {NOR3X2_LVT}
size_cell {U289} {NOR2X2_LVT}
size_cell {U33} {AND2X2_LVT}
size_cell {U40} {OR2X2_LVT}
size_cell {U56} {OR3X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
size_cell {U136} {OR2X2_LVT}
size_cell {U138} {OR3X2_LVT}
size_cell {U140} {OR2X2_LVT}
size_cell {U143} {NOR3X2_LVT}
size_cell {U144} {NOR2X2_LVT}
size_cell {U182} {AND2X2_LVT}
size_cell {U19} {OR3X2_LVT}
size_cell {U282} {OR2X2_LVT}
size_cell {U287} {OR2X2_LVT}
size_cell {U290} {NOR3X2_LVT}
size_cell {U52} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
size_cell {U139} {NOR2X2_LVT}
size_cell {U147} {OR2X2_LVT}
size_cell {U150} {OR3X2_LVT}
size_cell {U153} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U22} {OR2X2_LVT}
size_cell {U275} {OR2X2_LVT}
size_cell {U280} {OR2X2_LVT}
size_cell {U283} {NOR2X2_LVT}
size_cell {U30} {INVX2_LVT}
size_cell {U42} {OR3X2_LVT}
size_cell {U421} {AND2X2_LVT}
size_cell {U43} {NOR3X2_LVT}
size_cell {U46} {INVX4_LVT}
current_instance
current_instance {cores_1__core_instance}
size_cell {U11} {NBUFFX4_LVT}
size_cell {U14} {NBUFFX4_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__alu_instance}
insert_buffer [get_pins {U164/A}] NBUFFX4_LVT -new_net_names {net1} -new_cell_names {U1}
current_instance
current_instance {cores_1__core_instance/threads_3__alu_instance}
insert_buffer [get_pins {U487/A U491/A1 U504/A3 U512/A4 U146/A3 U723/A1 U738/A3 U554/A1 U183/A1 U589/A3}] NBUFFX4_LVT -new_net_names {net2} -new_cell_names {U786}
current_instance
current_instance {cores_1__core_instance/threads_2__alu_instance}
insert_buffer [get_pins {U497/A4 U110/A1 U343/A3 U359/A2 U455/A2}] NBUFFX4_LVT -new_net_names {net3} -new_cell_names {U787}
current_instance
current_instance {cores_1__core_instance/threads_3__pc_instance}
insert_buffer [get_pins {U4/A2}] NBUFFX4_LVT -new_net_names {net4} -new_cell_names {U788}
current_instance
current_instance {cores_1__core_instance/threads_2__pc_instance}
insert_buffer [get_pins {U46/A2}] NBUFFX4_LVT -new_net_names {net5} -new_cell_names {U789}
current_instance
current_instance {cores_1__core_instance/threads_1__pc_instance}
insert_buffer [get_pins {U47/A2}] NBUFFX4_LVT -new_net_names {net6} -new_cell_names {U790}
current_instance
current_instance {cores_1__core_instance/threads_1__alu_instance}
insert_buffer [get_pins {U504/A U508/A1 U520/A3 U733/A3 U565/A3 U388/A1 U601/A3 U238/A4}] NBUFFX4_LVT -new_net_names {net7} -new_cell_names {U791}
current_instance
current_instance {cores_1__core_instance/threads_0__pc_instance}
insert_buffer [get_pins {U46/A2}] NBUFFX4_LVT -new_net_names {net8} -new_cell_names {U792}
current_instance
current_instance {cores_1__core_instance/threads_0__lsu_instance}
size_cell {U7} {OR2X4_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
size_cell {U120} {OR2X2_LVT}
size_cell {U123} {OR3X2_LVT}
size_cell {U125} {OR2X2_LVT}
size_cell {U128} {NOR3X2_LVT}
size_cell {U129} {NOR2X2_LVT}
size_cell {U17} {NAND2X2_LVT}
size_cell {U272} {OR2X2_LVT}
size_cell {U275} {OR3X2_LVT}
size_cell {U277} {OR2X2_LVT}
size_cell {U280} {NOR3X2_LVT}
size_cell {U281} {NOR2X2_LVT}
size_cell {U45} {OA21X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__alu_instance}
size_cell {U104} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__lsu_instance}
size_cell {U86} {OR2X4_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
size_cell {U130} {OR2X2_LVT}
size_cell {U140} {NOR3X2_LVT}
size_cell {U16} {OR2X2_LVT}
size_cell {U17} {OR3X2_LVT}
size_cell {U24} {INVX2_LVT}
size_cell {U268} {NOR2X2_LVT}
size_cell {U279} {OR3X2_LVT}
size_cell {U28} {NOR2X2_LVT}
size_cell {U281} {OR2X2_LVT}
size_cell {U284} {NOR3X2_LVT}
size_cell {U285} {NOR2X2_LVT}
size_cell {U9} {AND2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__lsu_instance}
size_cell {U5} {OR2X4_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
size_cell {U138} {OR2X2_LVT}
size_cell {U141} {OR3X2_LVT}
size_cell {U143} {OR2X2_LVT}
size_cell {U146} {NOR2X2_LVT}
size_cell {U273} {NOR2X2_LVT}
size_cell {U280} {OR2X2_LVT}
size_cell {U283} {OR3X2_LVT}
size_cell {U285} {OR2X2_LVT}
size_cell {U36} {NOR3X2_LVT}
size_cell {U43} {NOR2X2_LVT}
size_cell {U44} {NOR3X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__alu_instance}
size_cell {U144} {NBUFFX4_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__lsu_instance}
size_cell {U92} {OR2X4_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
size_cell {U142} {OR2X2_LVT}
size_cell {U145} {OR3X2_LVT}
size_cell {U148} {NOR2X2_LVT}
size_cell {U20} {OR2X2_LVT}
size_cell {U263} {NOR2X2_LVT}
size_cell {U272} {OR2X2_LVT}
size_cell {U275} {OR3X2_LVT}
size_cell {U277} {OR2X2_LVT}
size_cell {U280} {NOR3X2_LVT}
size_cell {U281} {NOR2X2_LVT}
size_cell {U43} {NOR3X2_LVT}
current_instance
current_instance {data_memory_controller}
size_cell {U2227} {NOR2X2_LVT}
size_cell {U2235} {OR2X2_LVT}
size_cell {U2337} {OR2X2_LVT}
size_cell {U2341} {OR2X2_LVT}
size_cell {U2350} {NOR2X2_LVT}
size_cell {U297} {OR2X2_LVT}
size_cell {U300} {OR2X2_LVT}
size_cell {U338} {OR2X2_LVT}
size_cell {U619} {NOR2X2_LVT}
current_instance
current_instance {dispatch_instance}
size_cell {U68} {AND2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
size_cell {U114} {NOR2X2_LVT}
size_cell {U119} {NOR2X2_LVT}
size_cell {U20} {NOR2X2_LVT}
size_cell {U33} {NOR2X2_LVT}
size_cell {U34} {NAND2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
size_cell {U148} {NOR2X2_LVT}
size_cell {U23} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__alu_instance}
size_cell {U412} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
size_cell {U128} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U20} {NOR2X2_LVT}
size_cell {U22} {NOR2X2_LVT}
size_cell {U23} {NOR2X2_LVT}
size_cell {U24} {NOR2X2_LVT}
size_cell {U26} {NAND2X2_LVT}
size_cell {U27} {NAND2X2_LVT}
size_cell {U98} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
size_cell {U142} {NOR2X2_LVT}
size_cell {U193} {NOR2X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U25} {NAND2X2_LVT}
size_cell {U27} {NOR2X2_LVT}
size_cell {U40} {NAND2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
size_cell {U117} {NOR2X2_LVT}
size_cell {U261} {NOR2X2_LVT}
size_cell {U34} {NOR2X2_LVT}
size_cell {U35} {NAND2X2_LVT}
size_cell {U37} {NOR2X2_LVT}
size_cell {U92} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
size_cell {U131} {NOR2X2_LVT}
size_cell {U273} {NOR2X2_LVT}
size_cell {U36} {NOR2X2_LVT}
size_cell {U38} {NAND2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
size_cell {U134} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U20} {NOR2X2_LVT}
size_cell {U24} {NAND2X2_LVT}
size_cell {U34} {NOR2X2_LVT}
size_cell {U35} {NAND2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
size_cell {U137} {NOR2X2_LVT}
size_cell {U18} {NOR2X2_LVT}
size_cell {U23} {NAND2X2_LVT}
size_cell {U268} {NOR2X2_LVT}
size_cell {U31} {NOR2X2_LVT}
size_cell {U42} {NAND2X2_LVT}
size_cell {U46} {NOR2X2_LVT}
current_instance
current_instance {data_memory_controller}
size_cell {U2239} {NOR2X2_LVT}
size_cell {U2241} {NOR2X2_LVT}
size_cell {U2933} {NOR3X2_LVT}
size_cell {U364} {NOR2X2_LVT}
size_cell {U368} {NOR2X2_LVT}
size_cell {U422} {NOR2X2_LVT}
current_instance
