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
size_cell {decoded_immediate_reg_5_} {DFFX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_0__alu_instance}
size_cell {U351} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
size_cell {U181} {AND2X2_LVT}
size_cell {U72} {AND2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
size_cell {U183} {AND2X2_LVT}
size_cell {U71} {AND2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__alu_instance}
size_cell {U22} {INVX2_LVT}
size_cell {U370} {INVX2_LVT}
size_cell {U53} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
size_cell {U25} {AND2X2_LVT}
size_cell {U73} {AND2X2_LVT}
size_cell {rs_reg_1_} {DFFX2_LVT}
size_cell {rt_reg_7_} {DFFX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__alu_instance}
size_cell {U174} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
size_cell {U181} {AND2X2_LVT}
size_cell {U71} {AND2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__alu_instance}
size_cell {U151} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
size_cell {U168} {AND2X2_LVT}
size_cell {U70} {AND2X2_LVT}
size_cell {rs_reg_5_} {DFFX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
size_cell {U169} {AND2X2_LVT}
size_cell {U74} {AND2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__alu_instance}
insert_buffer [get_pins {U32/A3 U36/A2 U41/A1 U42/A2 U302/A2 U119/A U66/A1 U67/A1 U68/A2 U69/A3 U70/A U74/A2 U353/A1 U548/A2 U365/A2 U191/A1 U193/A2 U408/A1 U217/A U237/A1 U269/A1 U23/A3}] NBUFFX4_LVT -new_net_names {net1} -new_cell_names {U1}
current_instance
current_instance {cores_1__core_instance/threads_1__lsu_instance}
insert_buffer [get_pins {U7/A}] NBUFFX4_LVT -new_net_names {net2} -new_cell_names {U2}
current_instance
current_instance {cores_1__core_instance/threads_2__alu_instance}
size_cell {U52} {INVX2_LVT}
size_cell {U54} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
size_cell {U169} {AND2X2_LVT}
size_cell {U72} {AND2X2_LVT}
size_cell {rs_reg_1_} {DFFX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__alu_instance}
size_cell {U249} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
size_cell {U174} {AND2X2_LVT}
size_cell {U78} {AND2X2_LVT}
current_instance
current_instance {data_memory_controller}
size_cell {U438} {OR2X2_LVT}
size_cell {U439} {OR2X2_LVT}
size_cell {U442} {OR2X2_LVT}
size_cell {U497} {OR2X2_LVT}
current_instance
current_instance {dcr_instance}
size_cell {U6} {OR2X2_LVT}
current_instance
current_instance {program_memory_controller}
insert_buffer [get_pins {U8/A}] NBUFFX4_LVT -new_net_names {net3} -new_cell_names {U73}
current_instance
current_instance {dcr_instance}
insert_buffer [get_pins {U3/A1 U6/A1}] NBUFFX4_LVT -new_net_names {net4} -new_cell_names {U74}
current_instance
current_instance {data_memory_controller}
insert_buffer [get_pins {U944/A}] NBUFFX4_LVT -new_net_names {net5} -new_cell_names {U2963}
current_instance
current_instance {dispatch_instance}
insert_buffer [get_pins {U158/A1 U58/A U270/A3 U7/A1 U301/A1 U316/A1 U326/A2 U327/A1 U146/A1 U45/A}] NBUFFX4_LVT -new_net_names {net6} -new_cell_names {U2964}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
size_cell {U12} {NOR2X2_LVT}
size_cell {U13} {NOR2X2_LVT}
size_cell {U14} {NOR2X2_LVT}
size_cell {U15} {NOR2X2_LVT}
size_cell {U16} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U170} {NOR3X2_LVT}
size_cell {U175} {NOR2X2_LVT}
size_cell {U176} {NOR2X2_LVT}
size_cell {U18} {NOR2X2_LVT}
size_cell {U180} {NOR2X2_LVT}
size_cell {U184} {NOR2X2_LVT}
size_cell {U185} {NOR2X2_LVT}
size_cell {U24} {NOR2X2_LVT}
size_cell {U29} {NOR2X2_LVT}
size_cell {U60} {NOR3X2_LVT}
size_cell {U63} {NOR2X2_LVT}
size_cell {U67} {NOR2X2_LVT}
size_cell {U71} {NOR2X2_LVT}
size_cell {U75} {NOR2X2_LVT}
size_cell {U76} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
size_cell {U12} {NOR2X2_LVT}
size_cell {U13} {NOR2X2_LVT}
size_cell {U14} {NOR2X2_LVT}
size_cell {U15} {NOR2X2_LVT}
size_cell {U16} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U170} {NOR3X2_LVT}
size_cell {U173} {NOR2X2_LVT}
size_cell {U176} {NOR2X2_LVT}
size_cell {U178} {NOR2X2_LVT}
size_cell {U18} {NOR2X2_LVT}
size_cell {U182} {NOR2X2_LVT}
size_cell {U186} {NOR2X2_LVT}
size_cell {U26} {NOR2X2_LVT}
size_cell {U58} {NOR3X2_LVT}
size_cell {U61} {NOR2X2_LVT}
size_cell {U64} {NOR2X2_LVT}
size_cell {U66} {NOR2X2_LVT}
size_cell {U70} {NOR2X2_LVT}
size_cell {U74} {NOR2X2_LVT}
size_cell {U75} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
size_cell {U12} {NOR2X2_LVT}
size_cell {U13} {NOR2X2_LVT}
size_cell {U14} {NOR2X2_LVT}
size_cell {U15} {NOR2X2_LVT}
size_cell {U16} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U170} {NOR3X2_LVT}
size_cell {U173} {NOR2X2_LVT}
size_cell {U176} {NOR2X2_LVT}
size_cell {U177} {NOR2X2_LVT}
size_cell {U181} {NOR2X2_LVT}
size_cell {U184} {NOR2X2_LVT}
size_cell {U185} {NOR2X2_LVT}
size_cell {U29} {NOR2X2_LVT}
size_cell {U60} {NOR3X2_LVT}
size_cell {U63} {NOR2X2_LVT}
size_cell {U66} {NOR2X2_LVT}
size_cell {U68} {NOR2X2_LVT}
size_cell {U72} {NOR2X2_LVT}
size_cell {U76} {NOR2X2_LVT}
size_cell {U77} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__alu_instance}
size_cell {U175} {INVX2_LVT}
size_cell {U232} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
size_cell {U14} {NOR2X2_LVT}
size_cell {U15} {NOR2X2_LVT}
size_cell {U16} {NOR2X2_LVT}
size_cell {U169} {NOR3X2_LVT}
size_cell {U172} {NOR2X2_LVT}
size_cell {U175} {NOR2X2_LVT}
size_cell {U176} {NOR2X2_LVT}
size_cell {U180} {NOR2X2_LVT}
size_cell {U184} {NOR2X2_LVT}
size_cell {U185} {NOR2X2_LVT}
size_cell {U23} {NOR2X2_LVT}
size_cell {U29} {NOR2X2_LVT}
size_cell {U32} {NOR2X2_LVT}
size_cell {U36} {NOR2X2_LVT}
size_cell {U39} {NOR2X2_LVT}
size_cell {U59} {NOR3X2_LVT}
size_cell {U61} {NOR2X2_LVT}
size_cell {U64} {NOR2X2_LVT}
size_cell {U66} {NOR2X2_LVT}
size_cell {U70} {NOR2X2_LVT}
size_cell {U74} {NOR2X2_LVT}
size_cell {U75} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
size_cell {U10} {NOR2X2_LVT}
size_cell {U11} {NOR2X2_LVT}
size_cell {U12} {NOR2X2_LVT}
size_cell {U13} {NOR2X2_LVT}
size_cell {U14} {NOR2X2_LVT}
size_cell {U15} {NOR2X2_LVT}
size_cell {U155} {NOR3X2_LVT}
size_cell {U158} {NOR2X2_LVT}
size_cell {U161} {NOR2X2_LVT}
size_cell {U163} {NOR2X2_LVT}
size_cell {U167} {NOR2X2_LVT}
size_cell {U171} {NOR2X2_LVT}
size_cell {U172} {NOR2X2_LVT}
size_cell {U23} {NOR2X2_LVT}
size_cell {U26} {NOR2X2_LVT}
size_cell {U58} {NOR3X2_LVT}
size_cell {U61} {NOR2X2_LVT}
size_cell {U64} {NOR2X2_LVT}
size_cell {U65} {NOR2X2_LVT}
size_cell {U69} {NOR2X2_LVT}
size_cell {U73} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
size_cell {U159} {NOR3X2_LVT}
size_cell {U16} {NOR2X2_LVT}
size_cell {U161} {NOR2X2_LVT}
size_cell {U165} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U172} {NOR2X2_LVT}
size_cell {U173} {NOR2X2_LVT}
size_cell {U18} {NOR2X2_LVT}
size_cell {U19} {NOR2X2_LVT}
size_cell {U20} {NOR2X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U22} {NOR2X2_LVT}
size_cell {U29} {NOR2X2_LVT}
size_cell {U61} {NOR3X2_LVT}
size_cell {U64} {NOR2X2_LVT}
size_cell {U67} {NOR2X2_LVT}
size_cell {U69} {NOR2X2_LVT}
size_cell {U73} {NOR2X2_LVT}
size_cell {U77} {NOR2X2_LVT}
size_cell {U78} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
size_cell {U158} {NOR3X2_LVT}
size_cell {U161} {NOR2X2_LVT}
size_cell {U164} {NOR2X2_LVT}
size_cell {U168} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U172} {NOR2X2_LVT}
size_cell {U173} {NOR2X2_LVT}
size_cell {U26} {NOR2X2_LVT}
size_cell {U28} {NOR2X2_LVT}
size_cell {U30} {NOR2X2_LVT}
size_cell {U32} {NOR2X2_LVT}
size_cell {U34} {NOR2X2_LVT}
size_cell {U36} {NOR2X2_LVT}
size_cell {U39} {NOR2X2_LVT}
size_cell {U59} {NOR3X2_LVT}
size_cell {U62} {NOR2X2_LVT}
size_cell {U65} {NOR2X2_LVT}
size_cell {U67} {NOR2X2_LVT}
size_cell {U71} {NOR2X2_LVT}
size_cell {U75} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__alu_instance}
size_cell {U166} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
size_cell {U15} {NOR2X2_LVT}
size_cell {U16} {NOR2X2_LVT}
size_cell {U163} {NOR3X2_LVT}
size_cell {U166} {NOR2X2_LVT}
size_cell {U169} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U170} {NOR2X2_LVT}
size_cell {U173} {NOR2X2_LVT}
size_cell {U177} {NOR2X2_LVT}
size_cell {U18} {NOR2X2_LVT}
size_cell {U19} {NOR2X2_LVT}
size_cell {U20} {NOR2X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U30} {NOR2X2_LVT}
size_cell {U31} {NOR3X2_LVT}
size_cell {U69} {NOR2X2_LVT}
size_cell {U72} {NOR2X2_LVT}
size_cell {U73} {NOR2X2_LVT}
size_cell {U77} {NOR2X2_LVT}
size_cell {U81} {NOR2X2_LVT}
size_cell {U82} {NOR2X2_LVT}
current_instance
current_instance {data_memory_controller}
size_cell {U204} {NAND2X2_LVT}
size_cell {U2212} {NOR2X2_LVT}
size_cell {U2214} {NOR2X2_LVT}
current_instance
