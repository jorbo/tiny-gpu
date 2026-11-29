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
current_instance {cores_0__core_instance/decoder_instance}
size_cell {U17} {INVX8_LVT}
size_cell {U59} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/scheduler_instance}
insert_buffer [get_pins {U70/A2 U22/S0 U32/A1 U15/A1}] NBUFFX4_LVT -new_net_names {net1} -new_cell_names {U1}
current_instance
current_instance {cores_0__core_instance/threads_2__lsu_instance}
insert_buffer [get_pins {U45/A1 U24/A}] NBUFFX4_LVT -new_net_names {net2} -new_cell_names {U2}
current_instance
current_instance {cores_0__core_instance/threads_3__pc_instance}
insert_buffer [get_pins {U22/A1}] NBUFFX4_LVT -new_net_names {net3} -new_cell_names {U49}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
insert_buffer [get_pins {U97/A2 U373/A}] NBUFFX4_LVT -new_net_names {net4} -new_cell_names {U51}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
insert_buffer [get_pins {U7/A2 U358/A}] NBUFFX4_LVT -new_net_names {net5} -new_cell_names {U362}
current_instance
current_instance {cores_0__core_instance/threads_2__pc_instance}
insert_buffer [get_pins {U17/A1}] NBUFFX4_LVT -new_net_names {net6} -new_cell_names {U363}
current_instance
current_instance {cores_0__core_instance/decoder_instance}
insert_buffer [get_pins {U23/A2}] NBUFFX4_LVT -new_net_names {net7} -new_cell_names {U364}
current_instance
current_instance {cores_0__core_instance/threads_1__pc_instance}
insert_buffer [get_pins {U47/A1}] NBUFFX4_LVT -new_net_names {net8} -new_cell_names {U365}
current_instance
current_instance {cores_0__core_instance/threads_0__lsu_instance}
insert_buffer [get_pins {U43/A U45/A1}] NBUFFX4_LVT -new_net_names {net9} -new_cell_names {U366}
current_instance
current_instance {cores_0__core_instance/threads_3__lsu_instance}
insert_buffer [get_pins {U44/A1 U20/A}] NBUFFX4_LVT -new_net_names {net10} -new_cell_names {U367}
current_instance
current_instance {cores_0__core_instance/threads_0__pc_instance}
insert_buffer [get_pins {U47/A1}] NBUFFX4_LVT -new_net_names {net11} -new_cell_names {U368}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
insert_buffer [get_pins {U74/A2 U404/A}] NBUFFX4_LVT -new_net_names {net12} -new_cell_names {U374}
current_instance
current_instance {cores_0__core_instance/threads_1__lsu_instance}
insert_buffer [get_pins {U46/A U48/A1}] NBUFFX4_LVT -new_net_names {net13} -new_cell_names {U375}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
insert_buffer [get_pins {U64/A2 U402/A}] NBUFFX4_LVT -new_net_names {net14} -new_cell_names {U403}
current_instance
current_instance {cores_0__core_instance/fetcher_instance}
insert_buffer [get_pins {U32/A U36/A2}] NBUFFX4_LVT -new_net_names {net15} -new_cell_names {U404}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
size_cell {U124} {NOR2X2_LVT}
size_cell {U128} {NOR2X2_LVT}
size_cell {U132} {OR2X2_LVT}
size_cell {U135} {OR3X2_LVT}
size_cell {U137} {OR2X2_LVT}
size_cell {U140} {NOR3X2_LVT}
size_cell {U263} {OR2X2_LVT}
size_cell {U266} {NOR2X2_LVT}
size_cell {U269} {NOR2X2_LVT}
size_cell {U272} {OR2X2_LVT}
size_cell {U274} {OR3X2_LVT}
size_cell {U276} {NOR3X2_LVT}
size_cell {U277} {NOR2X2_LVT}
size_cell {U321} {NOR2X2_LVT}
size_cell {U33} {NOR2X2_LVT}
size_cell {U36} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__alu_instance}
size_cell {U30} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
size_cell {U12} {AND2X2_LVT}
size_cell {U128} {NOR2X2_LVT}
size_cell {U135} {OR3X2_LVT}
size_cell {U137} {OR2X2_LVT}
size_cell {U140} {OR3X2_LVT}
size_cell {U142} {OR2X2_LVT}
size_cell {U247} {NOR2X2_LVT}
size_cell {U250} {NOR2X2_LVT}
size_cell {U251} {NOR2X2_LVT}
size_cell {U253} {OR3X2_LVT}
size_cell {U255} {OR2X2_LVT}
size_cell {U258} {OR2X2_LVT}
size_cell {U259} {OR3X2_LVT}
size_cell {U41} {OR2X2_LVT}
size_cell {U89} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
size_cell {U128} {NOR2X2_LVT}
size_cell {U132} {NOR2X2_LVT}
size_cell {U136} {NOR2X2_LVT}
size_cell {U138} {NOR2X2_LVT}
size_cell {U139} {OR3X2_LVT}
size_cell {U141} {OR2X2_LVT}
size_cell {U144} {NOR3X2_LVT}
size_cell {U266} {OR2X2_LVT}
size_cell {U269} {NOR2X2_LVT}
size_cell {U272} {NOR2X2_LVT}
size_cell {U275} {OR2X2_LVT}
size_cell {U277} {OR3X2_LVT}
size_cell {U279} {NOR3X2_LVT}
size_cell {U38} {NOR2X2_LVT}
size_cell {U39} {NOR2X2_LVT}
size_cell {U420} {OA21X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
size_cell {U152} {NOR2X2_LVT}
size_cell {U159} {OR3X2_LVT}
size_cell {U161} {OR2X2_LVT}
size_cell {U164} {OR3X2_LVT}
size_cell {U166} {OR2X2_LVT}
size_cell {U271} {NOR2X2_LVT}
size_cell {U272} {AND2X2_LVT}
size_cell {U275} {NOR2X2_LVT}
size_cell {U276} {NOR2X2_LVT}
size_cell {U278} {OR3X2_LVT}
size_cell {U280} {OR2X2_LVT}
size_cell {U282} {OR2X2_LVT}
size_cell {U283} {OR3X2_LVT}
size_cell {U47} {OR2X2_LVT}
size_cell {U78} {INVX2_HVT}
current_instance
current_instance {cores_1__core_instance/scheduler_instance}
insert_buffer [get_pins {U40/A1 U61/S0 U16/A2 U19/A1}] NBUFFX4_LVT -new_net_names {net16} -new_cell_names {U405}
current_instance
current_instance {cores_1__core_instance/threads_2__lsu_instance}
insert_buffer [get_pins {U46/A1 U21/A}] NBUFFX4_LVT -new_net_names {net17} -new_cell_names {U406}
current_instance
current_instance {cores_1__core_instance/threads_3__pc_instance}
insert_buffer [get_pins {U47/A1}] NBUFFX4_LVT -new_net_names {net18} -new_cell_names {U407}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
insert_buffer [get_pins {U92/A2 U373/A}] NBUFFX4_LVT -new_net_names {net19} -new_cell_names {U408}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
insert_buffer [get_pins {U39/A U74/A2}] NBUFFX4_LVT -new_net_names {net20} -new_cell_names {U409}
current_instance
current_instance {cores_1__core_instance/threads_2__pc_instance}
insert_buffer [get_pins {U9/A1}] NBUFFX4_LVT -new_net_names {net21} -new_cell_names {U410}
current_instance
current_instance {cores_1__core_instance/decoder_instance}
insert_buffer [get_pins {U50/A1}] NBUFFX4_LVT -new_net_names {net22} -new_cell_names {U411}
current_instance
current_instance {cores_1__core_instance/threads_1__pc_instance}
insert_buffer [get_pins {U46/A1}] NBUFFX4_LVT -new_net_names {net23} -new_cell_names {U412}
current_instance
current_instance {cores_1__core_instance/threads_0__lsu_instance}
insert_buffer [get_pins {U46/A U11/A1}] NBUFFX4_LVT -new_net_names {net24} -new_cell_names {U413}
current_instance
current_instance {cores_1__core_instance/threads_3__lsu_instance}
insert_buffer [get_pins {U51/A1 U79/A}] NBUFFX4_LVT -new_net_names {net25} -new_cell_names {U414}
current_instance
current_instance {cores_1__core_instance/threads_0__pc_instance}
insert_buffer [get_pins {U47/A1}] NBUFFX4_LVT -new_net_names {net26} -new_cell_names {U415}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
insert_buffer [get_pins {U72/A2 U405/A}] NBUFFX4_LVT -new_net_names {net27} -new_cell_names {U431}
current_instance
current_instance {cores_1__core_instance/threads_1__lsu_instance}
insert_buffer [get_pins {U45/A U48/A1}] NBUFFX4_LVT -new_net_names {net28} -new_cell_names {U432}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
insert_buffer [get_pins {U63/A2 U399/A}] NBUFFX4_LVT -new_net_names {net29} -new_cell_names {U433}
current_instance
current_instance {cores_1__core_instance/fetcher_instance}
insert_buffer [get_pins {U31/A U36/A2}] NBUFFX4_LVT -new_net_names {net30} -new_cell_names {U434}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
size_cell {U101} {NOR2X2_LVT}
size_cell {U121} {NOR2X2_LVT}
size_cell {U129} {OR2X2_LVT}
size_cell {U132} {OR3X2_LVT}
size_cell {U134} {OR2X2_LVT}
size_cell {U137} {NOR3X2_LVT}
size_cell {U138} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U19} {NOR2X2_LVT}
size_cell {U259} {OR2X2_LVT}
size_cell {U263} {NOR2X2_LVT}
size_cell {U266} {OR2X2_LVT}
size_cell {U267} {OR3X2_LVT}
size_cell {U269} {NOR3X2_LVT}
size_cell {U270} {NOR2X2_LVT}
size_cell {U4} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
size_cell {U10} {NOR2X2_LVT}
size_cell {U11} {OR2X2_LVT}
size_cell {U113} {NOR2X2_LVT}
size_cell {U138} {OR3X2_LVT}
size_cell {U140} {OR2X2_LVT}
size_cell {U143} {OR3X2_LVT}
size_cell {U251} {NOR2X2_LVT}
size_cell {U252} {AND2X2_LVT}
size_cell {U255} {NOR2X2_LVT}
size_cell {U257} {OR3X2_LVT}
size_cell {U258} {OR2X2_LVT}
size_cell {U260} {OR2X2_LVT}
size_cell {U261} {OR3X2_LVT}
size_cell {U38} {OR2X2_LVT}
size_cell {U9} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
size_cell {U135} {NOR2X2_LVT}
size_cell {U139} {OR2X2_LVT}
size_cell {U142} {OR3X2_LVT}
size_cell {U144} {OR2X2_LVT}
size_cell {U147} {NOR3X2_LVT}
size_cell {U181} {INVX2_HVT}
size_cell {U199} {NOR2X2_LVT}
size_cell {U267} {OR2X2_LVT}
size_cell {U272} {NOR2X2_LVT}
size_cell {U275} {OR2X2_LVT}
size_cell {U277} {OR3X2_LVT}
size_cell {U279} {NOR3X2_LVT}
size_cell {U33} {NOR2X2_LVT}
size_cell {U35} {NOR2X2_LVT}
size_cell {U417} {OA21X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
size_cell {U146} {NOR2X2_LVT}
size_cell {U150} {NOR2X2_LVT}
size_cell {U157} {OR3X2_LVT}
size_cell {U159} {OR2X2_LVT}
size_cell {U163} {OR2X2_LVT}
size_cell {U269} {NOR2X2_LVT}
size_cell {U270} {AND2X2_LVT}
size_cell {U273} {NOR2X2_LVT}
size_cell {U274} {NOR2X2_LVT}
size_cell {U276} {OR3X2_LVT}
size_cell {U278} {OR2X2_LVT}
size_cell {U280} {OR3X2_LVT}
size_cell {U34} {OR2X2_LVT}
size_cell {U35} {OR2X2_LVT}
size_cell {U36} {OR3X2_LVT}
current_instance
current_instance {data_memory_controller}
size_cell {U1122} {OR2X2_LVT}
size_cell {U124} {AND2X2_LVT}
size_cell {U1702} {AND2X2_LVT}
size_cell {U2244} {OR2X2_LVT}
size_cell {U2248} {NOR2X2_LVT}
size_cell {U2250} {NOR2X2_LVT}
size_cell {U258} {NOR2X2_LVT}
size_cell {U440} {AND2X2_LVT}
size_cell {U579} {OR2X2_LVT}
size_cell {U674} {AND2X2_LVT}
current_instance
current_instance {dcr_instance}
size_cell {U12} {OR2X2_LVT}
current_instance
current_instance {dispatch_instance}
size_cell {U135} {AND2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
size_cell {U18} {NAND2X2_LVT}
size_cell {U19} {NAND2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
size_cell {U125} {NOR2X2_LVT}
size_cell {U131} {NAND2X2_LVT}
size_cell {U22} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
size_cell {U322} {NAND2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
size_cell {U148} {NOR2X2_LVT}
size_cell {U155} {NAND2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
size_cell {U21} {NAND2X2_LVT}
size_cell {U34} {NAND2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
size_cell {U129} {NOR2X2_LVT}
size_cell {U134} {NAND2X2_LVT}
size_cell {U385} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
size_cell {U270} {NOR2X2_LVT}
size_cell {U297} {NAND2X2_LVT}
size_cell {U34} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
size_cell {U153} {NAND2X2_LVT}
current_instance
current_instance {dispatch_instance}
size_cell {U37} {INVX2_LVT}
current_instance
