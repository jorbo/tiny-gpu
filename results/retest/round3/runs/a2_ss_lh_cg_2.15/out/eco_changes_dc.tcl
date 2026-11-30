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
size_cell {U12} {INVX4_LVT}
current_instance
current_instance {cores_0__core_instance/scheduler_instance}
size_cell {U11} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
size_cell {U66} {AND2X2_LVT}
size_cell {U96} {AND2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__lsu_instance}
size_cell {U54} {INVX4_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
size_cell {U102} {AND2X2_LVT}
size_cell {U73} {AND2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
size_cell {U106} {AND2X2_LVT}
size_cell {U76} {AND2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__lsu_instance}
size_cell {U18} {INVX4_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
size_cell {U106} {AND2X2_LVT}
size_cell {U76} {AND2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__pc_instance}
insert_buffer [get_pins {U18/A2}] NBUFFX4_LVT -new_net_names {net1} -new_cell_names {U1}
current_instance
current_instance {cores_1__core_instance/threads_2__pc_instance}
insert_buffer [get_pins {U20/A2}] NBUFFX4_LVT -new_net_names {net2} -new_cell_names {U2}
current_instance
current_instance {cores_1__core_instance/threads_3__pc_instance}
insert_buffer [get_pins {U23/A2}] NBUFFX4_LVT -new_net_names {net3} -new_cell_names {U64}
current_instance
current_instance {cores_1__core_instance/threads_0__pc_instance}
insert_buffer [get_pins {U22/A2}] NBUFFX4_LVT -new_net_names {net4} -new_cell_names {U65}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
insert_buffer [get_pins {U328/A U336/A1 U340/A1 U349/A1 U353/A1 U359/A2}] NBUFFX4_LVT -new_net_names {net5} -new_cell_names {U366}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
insert_buffer [get_pins {U324/A U333/A1 U337/A1 U349/A1 U353/A1 U357/A2}] NBUFFX4_LVT -new_net_names {net6} -new_cell_names {U367}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
insert_buffer [get_pins {U332/A1 U334/A U339/A1 U352/A1 U354/A1 U359/A2}] NBUFFX4_LVT -new_net_names {net7} -new_cell_names {U368}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
insert_buffer [get_pins {U5/A1 U336/A U341/A1 U353/A1 U355/A1 U358/A2}] NBUFFX4_LVT -new_net_names {net8} -new_cell_names {U369}
current_instance
current_instance {cores_1__core_instance/threads_0__lsu_instance}
size_cell {U8} {INVX4_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
size_cell {U106} {AND2X2_LVT}
size_cell {U75} {AND2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
size_cell {U101} {AND2X2_LVT}
size_cell {U72} {AND2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__alu_instance}
size_cell {U39} {INVX2_LVT}
size_cell {U414} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
size_cell {U100} {AND2X2_LVT}
size_cell {U69} {AND2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__alu_instance}
size_cell {U71} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__lsu_instance}
size_cell {U55} {INVX4_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
size_cell {U104} {AND2X2_LVT}
size_cell {U74} {AND2X2_LVT}
size_cell {rs_reg_1_} {DFFX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__lsu_instance}
insert_buffer [get_pins {U22/A}] NBUFFX4_LVT -new_net_names {net9} -new_cell_names {U370}
current_instance
current_instance {cores_1__core_instance/threads_3__alu_instance}
insert_buffer [get_pins {U286/A1 U116/A1 U328/A1 U329/A1 U139/A2 U334/A0 U335/A0 U349/A1 U352/A2 U548/A2 U549/A1 U374/A1 U375/A2 U184/A4 U379/A U392/A2 U394/A2 U405/A1 U233/A2 U466/A1}] NBUFFX4_LVT -new_net_names {net10} -new_cell_names {U701}
current_instance
current_instance {data_memory_controller}
size_cell {U1146} {OR2X2_LVT}
size_cell {U1147} {OR2X2_LVT}
size_cell {U2100} {INVX2_LVT}
size_cell {U462} {OR2X2_LVT}
size_cell {U633} {INVX2_LVT}
size_cell {U634} {INVX2_LVT}
current_instance
current_instance {dcr_instance}
size_cell {U6} {OR2X2_LVT}
current_instance
current_instance {program_memory_controller}
insert_buffer [get_pins {U11/A}] NBUFFX4_LVT -new_net_names {net11} -new_cell_names {U702}
current_instance
current_instance {dcr_instance}
insert_buffer [get_pins {U3/A1 U6/A1}] NBUFFX4_LVT -new_net_names {net12} -new_cell_names {U703}
current_instance
current_instance {data_memory_controller}
insert_buffer [get_pins {U56/A}] NBUFFX4_LVT -new_net_names {net13} -new_cell_names {U3002}
current_instance
current_instance {dispatch_instance}
insert_buffer [get_pins {U56/A3 U175/A1 U76/A1 U277/A3 U106/A1 U110/A U13/A1 U317/A1 U327/A2 U328/A1}] NBUFFX4_LVT -new_net_names {net14} -new_cell_names {U3003}
current_instance
current_instance {cores_0__core_instance/threads_0__alu_instance}
size_cell {U52} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
size_cell {U20} {NOR2X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U22} {NOR2X2_LVT}
size_cell {U23} {NOR2X2_LVT}
size_cell {U24} {NOR2X2_LVT}
size_cell {U25} {NOR2X2_LVT}
size_cell {U26} {NOR2X2_LVT}
size_cell {U27} {NOR2X2_LVT}
size_cell {U28} {NOR3X2_LVT}
size_cell {U29} {NOR2X2_LVT}
size_cell {U55} {NOR3X2_LVT}
size_cell {U60} {NOR3X2_LVT}
size_cell {U62} {NOR2X2_LVT}
size_cell {U65} {NOR2X2_LVT}
size_cell {U85} {NOR3X2_LVT}
size_cell {U89} {NOR2X2_LVT}
size_cell {U95} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__alu_instance}
size_cell {U122} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
size_cell {U101} {NOR2X2_LVT}
size_cell {U23} {NOR2X2_LVT}
size_cell {U24} {NOR2X2_LVT}
size_cell {U25} {NOR2X2_LVT}
size_cell {U26} {NOR2X2_LVT}
size_cell {U27} {NOR2X2_LVT}
size_cell {U28} {NOR2X2_LVT}
size_cell {U29} {NOR2X2_LVT}
size_cell {U30} {NOR3X2_LVT}
size_cell {U36} {NOR2X2_LVT}
size_cell {U37} {NOR2X2_LVT}
size_cell {U61} {NOR3X2_LVT}
size_cell {U65} {NOR2X2_LVT}
size_cell {U67} {NOR3X2_LVT}
size_cell {U69} {NOR2X2_LVT}
size_cell {U72} {NOR2X2_LVT}
size_cell {U91} {NOR3X2_LVT}
size_cell {U95} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__alu_instance}
size_cell {U212} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
size_cell {U100} {NOR3X2_LVT}
size_cell {U102} {NOR2X2_LVT}
size_cell {U105} {NOR2X2_LVT}
size_cell {U25} {NOR2X2_LVT}
size_cell {U26} {NOR2X2_LVT}
size_cell {U27} {NOR2X2_LVT}
size_cell {U28} {NOR2X2_LVT}
size_cell {U29} {NOR2X2_LVT}
size_cell {U36} {NOR2X2_LVT}
size_cell {U44} {NOR2X2_LVT}
size_cell {U63} {NOR3X2_LVT}
size_cell {U67} {NOR2X2_LVT}
size_cell {U69} {NOR3X2_LVT}
size_cell {U72} {NOR2X2_LVT}
size_cell {U75} {NOR2X2_LVT}
size_cell {U95} {NOR3X2_LVT}
size_cell {U98} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__alu_instance}
size_cell {U148} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
size_cell {U100} {NOR3X2_LVT}
size_cell {U103} {NOR2X2_LVT}
size_cell {U22} {NOR2X2_LVT}
size_cell {U23} {NOR2X2_LVT}
size_cell {U24} {NOR2X2_LVT}
size_cell {U25} {NOR2X2_LVT}
size_cell {U26} {NOR2X2_LVT}
size_cell {U27} {NOR2X2_LVT}
size_cell {U28} {NOR2X2_LVT}
size_cell {U36} {NOR2X2_LVT}
size_cell {U40} {NOR2X2_LVT}
size_cell {U64} {NOR3X2_LVT}
size_cell {U68} {NOR2X2_LVT}
size_cell {U70} {NOR3X2_LVT}
size_cell {U72} {NOR2X2_LVT}
size_cell {U75} {NOR2X2_LVT}
size_cell {U95} {NOR3X2_LVT}
size_cell {U98} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
size_cell {U102} {NOR2X2_LVT}
size_cell {U105} {NOR2X2_LVT}
size_cell {U28} {NOR2X2_LVT}
size_cell {U29} {NOR2X2_LVT}
size_cell {U30} {NOR2X2_LVT}
size_cell {U31} {NOR2X2_LVT}
size_cell {U32} {NOR2X2_LVT}
size_cell {U33} {NOR2X2_LVT}
size_cell {U39} {NOR2X2_LVT}
size_cell {U64} {NOR3X2_LVT}
size_cell {U67} {NOR2X2_LVT}
size_cell {U69} {NOR3X2_LVT}
size_cell {U72} {NOR2X2_LVT}
size_cell {U93} {NOR3X2_LVT}
size_cell {U97} {NOR2X2_LVT}
size_cell {U99} {NOR3X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
size_cell {U100} {NOR2X2_LVT}
size_cell {U23} {NOR2X2_LVT}
size_cell {U24} {NOR2X2_LVT}
size_cell {U25} {NOR2X2_LVT}
size_cell {U26} {NOR2X2_LVT}
size_cell {U27} {NOR2X2_LVT}
size_cell {U32} {NOR3X2_LVT}
size_cell {U34} {NOR2X2_LVT}
size_cell {U45} {NOR2X2_LVT}
size_cell {U60} {NOR3X2_LVT}
size_cell {U63} {NOR2X2_LVT}
size_cell {U65} {NOR3X2_LVT}
size_cell {U68} {NOR2X2_LVT}
size_cell {U71} {NOR2X2_LVT}
size_cell {U90} {NOR3X2_LVT}
size_cell {U94} {NOR2X2_LVT}
size_cell {U97} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
size_cell {U22} {NOR2X2_LVT}
size_cell {U23} {NOR2X2_LVT}
size_cell {U24} {NOR2X2_LVT}
size_cell {U25} {NOR2X2_LVT}
size_cell {U26} {NOR2X2_LVT}
size_cell {U27} {NOR2X2_LVT}
size_cell {U32} {NOR2X2_LVT}
size_cell {U33} {NOR2X2_LVT}
size_cell {U57} {NOR3X2_LVT}
size_cell {U61} {NOR2X2_LVT}
size_cell {U63} {NOR3X2_LVT}
size_cell {U66} {NOR2X2_LVT}
size_cell {U68} {NOR2X2_LVT}
size_cell {U88} {NOR3X2_LVT}
size_cell {U92} {NOR2X2_LVT}
size_cell {U94} {NOR3X2_LVT}
size_cell {U99} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
size_cell {U100} {NOR2X2_LVT}
size_cell {U103} {NOR2X2_LVT}
size_cell {U29} {NOR2X2_LVT}
size_cell {U30} {NOR2X2_LVT}
size_cell {U31} {NOR2X2_LVT}
size_cell {U32} {NOR2X2_LVT}
size_cell {U33} {NOR2X2_LVT}
size_cell {U34} {NOR2X2_LVT}
size_cell {U40} {NOR2X2_LVT}
size_cell {U64} {NOR3X2_LVT}
size_cell {U67} {NOR2X2_LVT}
size_cell {U69} {NOR3X2_LVT}
size_cell {U73} {NOR2X2_LVT}
size_cell {U92} {NOR3X2_LVT}
size_cell {U96} {NOR2X2_LVT}
size_cell {U98} {NOR3X2_LVT}
current_instance
current_instance {data_memory_controller}
size_cell {U205} {NOR2X2_LVT}
size_cell {U2335} {NOR2X2_LVT}
size_cell {U2336} {NOR2X2_LVT}
size_cell {U29} {NAND2X2_LVT}
size_cell {U448} {NOR2X2_LVT}
size_cell {U451} {NOR2X2_LVT}
size_cell {U454} {NOR2X2_LVT}
size_cell {U455} {NOR2X2_LVT}
size_cell {U492} {NOR2X2_LVT}
size_cell {U498} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
size_cell {U32} {INVX4_LVT}
current_instance
