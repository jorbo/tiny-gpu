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
size_cell {U13} {INVX4_LVT}
current_instance
current_instance {cores_0__core_instance/decoder_instance}
size_cell {decoded_immediate_reg_5_} {DFFX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
size_cell {U177} {AND2X2_LVT}
size_cell {U72} {AND2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__alu_instance}
size_cell {U392} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
size_cell {U166} {AND2X2_LVT}
size_cell {U67} {AND2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
size_cell {U180} {AND2X2_LVT}
size_cell {U71} {AND2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__alu_instance}
size_cell {U145} {INVX2_LVT}
size_cell {U357} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
size_cell {U170} {AND2X2_LVT}
size_cell {U72} {AND2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
size_cell {U170} {AND2X2_LVT}
size_cell {U72} {AND2X2_LVT}
size_cell {U8} {INVX4_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
size_cell {U167} {AND2X2_LVT}
size_cell {U69} {AND2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__alu_instance}
size_cell {U45} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
size_cell {U169} {AND2X2_LVT}
size_cell {U72} {AND2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__alu_instance}
size_cell {U54} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
size_cell {U171} {AND2X2_LVT}
size_cell {U74} {AND2X2_LVT}
current_instance
current_instance {data_memory_controller}
size_cell {U1410} {OR2X2_LVT}
size_cell {U1549} {INVX2_LVT}
size_cell {U2092} {AND2X2_LVT}
size_cell {U289} {AND2X2_LVT}
size_cell {U404} {AND2X2_LVT}
size_cell {U571} {OR2X2_LVT}
size_cell {U575} {OR3X2_LVT}
size_cell {U602} {AND2X2_LVT}
size_cell {U612} {OR2X2_LVT}
size_cell {U613} {OR2X2_LVT}
size_cell {U622} {OR2X2_LVT}
current_instance
current_instance {dcr_instance}
size_cell {U6} {OR2X2_LVT}
current_instance
current_instance {program_memory_controller}
insert_buffer [get_pins {U8/A}] NBUFFX4_LVT -new_net_names {net1} -new_cell_names {U1}
current_instance
current_instance {dcr_instance}
insert_buffer [get_pins {U3/A1 U6/A1}] NBUFFX4_LVT -new_net_names {net2} -new_cell_names {U2}
current_instance
current_instance {data_memory_controller}
insert_buffer [get_pins {U1072/A}] NBUFFX4_LVT -new_net_names {net3} -new_cell_names {U2898}
current_instance
current_instance {dispatch_instance}
insert_buffer [get_pins {U158/A1 U61/A U263/A3 U82/A1 U86/A U296/A1 U312/A1 U322/A2 U323/A1 U146/A1}] NBUFFX4_LVT -new_net_names {net4} -new_cell_names {U2899}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
size_cell {U166} {NOR3X2_LVT}
size_cell {U171} {NOR2X2_LVT}
size_cell {U172} {NOR2X2_LVT}
size_cell {U176} {NOR2X2_LVT}
size_cell {U180} {NOR2X2_LVT}
size_cell {U181} {NOR2X2_LVT}
size_cell {U20} {NOR2X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U22} {NOR2X2_LVT}
size_cell {U23} {NOR2X2_LVT}
size_cell {U24} {NOR2X2_LVT}
size_cell {U25} {NOR2X2_LVT}
size_cell {U26} {NOR2X2_LVT}
size_cell {U30} {NOR2X2_LVT}
size_cell {U33} {NOR2X2_LVT}
size_cell {U60} {NOR3X2_LVT}
size_cell {U62} {NOR2X2_LVT}
size_cell {U65} {NOR2X2_LVT}
size_cell {U67} {NOR2X2_LVT}
size_cell {U71} {NOR2X2_LVT}
size_cell {U75} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
size_cell {U156} {NOR2X2_LVT}
size_cell {U159} {NOR2X2_LVT}
size_cell {U16} {NOR2X2_LVT}
size_cell {U161} {NOR2X2_LVT}
size_cell {U165} {NOR2X2_LVT}
size_cell {U169} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U170} {NOR2X2_LVT}
size_cell {U18} {NOR2X2_LVT}
size_cell {U19} {NOR2X2_LVT}
size_cell {U20} {NOR2X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U22} {NOR2X2_LVT}
size_cell {U27} {NOR3X2_LVT}
size_cell {U31} {NOR2X2_LVT}
size_cell {U55} {NOR3X2_LVT}
size_cell {U57} {NOR2X2_LVT}
size_cell {U60} {NOR2X2_LVT}
size_cell {U62} {NOR2X2_LVT}
size_cell {U66} {NOR2X2_LVT}
size_cell {U70} {NOR2X2_LVT}
size_cell {U71} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
size_cell {U16} {NOR2X2_LVT}
size_cell {U169} {NOR3X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U174} {NOR2X2_LVT}
size_cell {U175} {NOR2X2_LVT}
size_cell {U179} {NOR2X2_LVT}
size_cell {U18} {NOR2X2_LVT}
size_cell {U183} {NOR2X2_LVT}
size_cell {U184} {NOR2X2_LVT}
size_cell {U19} {NOR2X2_LVT}
size_cell {U20} {NOR2X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U26} {NOR2X2_LVT}
size_cell {U29} {NOR2X2_LVT}
size_cell {U30} {NOR2X2_LVT}
size_cell {U58} {NOR3X2_LVT}
size_cell {U61} {NOR2X2_LVT}
size_cell {U64} {NOR2X2_LVT}
size_cell {U66} {NOR2X2_LVT}
size_cell {U70} {NOR2X2_LVT}
size_cell {U74} {NOR2X2_LVT}
size_cell {U75} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
size_cell {U159} {NOR3X2_LVT}
size_cell {U162} {NOR2X2_LVT}
size_cell {U165} {NOR2X2_LVT}
size_cell {U169} {NOR2X2_LVT}
size_cell {U173} {NOR2X2_LVT}
size_cell {U174} {NOR2X2_LVT}
size_cell {U19} {NOR2X2_LVT}
size_cell {U20} {NOR2X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U22} {NOR2X2_LVT}
size_cell {U23} {NOR2X2_LVT}
size_cell {U24} {NOR2X2_LVT}
size_cell {U25} {NOR2X2_LVT}
size_cell {U30} {NOR2X2_LVT}
size_cell {U34} {NOR2X2_LVT}
size_cell {U60} {NOR3X2_LVT}
size_cell {U62} {NOR2X2_LVT}
size_cell {U65} {NOR2X2_LVT}
size_cell {U67} {NOR2X2_LVT}
size_cell {U71} {NOR2X2_LVT}
size_cell {U75} {NOR2X2_LVT}
size_cell {U76} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
size_cell {U158} {NOR3X2_LVT}
size_cell {U163} {NOR2X2_LVT}
size_cell {U165} {NOR2X2_LVT}
size_cell {U169} {NOR2X2_LVT}
size_cell {U173} {NOR2X2_LVT}
size_cell {U174} {NOR2X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U22} {NOR2X2_LVT}
size_cell {U23} {NOR2X2_LVT}
size_cell {U24} {NOR2X2_LVT}
size_cell {U25} {NOR2X2_LVT}
size_cell {U26} {NOR2X2_LVT}
size_cell {U30} {NOR2X2_LVT}
size_cell {U34} {NOR2X2_LVT}
size_cell {U61} {NOR3X2_LVT}
size_cell {U64} {NOR2X2_LVT}
size_cell {U67} {NOR2X2_LVT}
size_cell {U71} {NOR2X2_LVT}
size_cell {U75} {NOR2X2_LVT}
size_cell {U76} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
size_cell {U157} {NOR2X2_LVT}
size_cell {U160} {NOR2X2_LVT}
size_cell {U162} {NOR2X2_LVT}
size_cell {U166} {NOR2X2_LVT}
size_cell {U170} {NOR2X2_LVT}
size_cell {U171} {NOR2X2_LVT}
size_cell {U18} {NOR2X2_LVT}
size_cell {U19} {NOR2X2_LVT}
size_cell {U20} {NOR2X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U22} {NOR2X2_LVT}
size_cell {U23} {NOR2X2_LVT}
size_cell {U28} {NOR3X2_LVT}
size_cell {U31} {NOR2X2_LVT}
size_cell {U56} {NOR3X2_LVT}
size_cell {U59} {NOR2X2_LVT}
size_cell {U62} {NOR2X2_LVT}
size_cell {U64} {NOR2X2_LVT}
size_cell {U68} {NOR2X2_LVT}
size_cell {U72} {NOR2X2_LVT}
size_cell {U73} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
size_cell {U159} {NOR3X2_LVT}
size_cell {U163} {NOR2X2_LVT}
size_cell {U164} {NOR2X2_LVT}
size_cell {U168} {NOR2X2_LVT}
size_cell {U172} {NOR2X2_LVT}
size_cell {U19} {NOR2X2_LVT}
size_cell {U20} {NOR2X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U22} {NOR2X2_LVT}
size_cell {U23} {NOR2X2_LVT}
size_cell {U24} {NOR2X2_LVT}
size_cell {U25} {NOR2X2_LVT}
size_cell {U30} {NOR2X2_LVT}
size_cell {U59} {NOR3X2_LVT}
size_cell {U62} {NOR2X2_LVT}
size_cell {U65} {NOR2X2_LVT}
size_cell {U67} {NOR2X2_LVT}
size_cell {U71} {NOR2X2_LVT}
size_cell {U75} {NOR2X2_LVT}
size_cell {U76} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
size_cell {U160} {NOR3X2_LVT}
size_cell {U163} {NOR2X2_LVT}
size_cell {U166} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U170} {NOR2X2_LVT}
size_cell {U174} {NOR2X2_LVT}
size_cell {U175} {NOR2X2_LVT}
size_cell {U18} {NOR2X2_LVT}
size_cell {U19} {NOR2X2_LVT}
size_cell {U20} {NOR2X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U22} {NOR2X2_LVT}
size_cell {U28} {NOR2X2_LVT}
size_cell {U33} {NOR2X2_LVT}
size_cell {U62} {NOR3X2_LVT}
size_cell {U65} {NOR2X2_LVT}
size_cell {U68} {NOR2X2_LVT}
size_cell {U69} {NOR2X2_LVT}
size_cell {U73} {NOR2X2_LVT}
size_cell {U77} {NOR2X2_LVT}
size_cell {U78} {NOR2X2_LVT}
current_instance
current_instance {data_memory_controller}
size_cell {U2091} {NOR2X2_LVT}
current_instance
