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
current_instance {cores_0__core_instance/fetcher_instance}
size_cell {instruction_reg_6_} {DFFX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_0__alu_instance}
size_cell {U45} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
size_cell {U36} {AOI21X2_LVT}
size_cell {U48} {AOI21X2_LVT}
size_cell {U54} {AOI21X2_LVT}
size_cell {U60} {AOI21X2_LVT}
size_cell {U66} {AOI21X2_LVT}
size_cell {U72} {AOI21X2_LVT}
size_cell {U78} {AOI21X2_LVT}
size_cell {U89} {AOI21X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__alu_instance}
size_cell {U15} {INVX2_LVT}
size_cell {U275} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__lsu_instance}
size_cell {U19} {INVX4_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
size_cell {U33} {AOI21X2_LVT}
size_cell {U44} {AOI21X2_LVT}
size_cell {U50} {AOI21X2_LVT}
size_cell {U56} {AOI21X2_LVT}
size_cell {U61} {AOI21X2_LVT}
size_cell {U67} {AOI21X2_LVT}
size_cell {U73} {AOI21X2_LVT}
size_cell {U84} {AOI21X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__alu_instance}
size_cell {U456} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__lsu_instance}
size_cell {U35} {OR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
size_cell {U28} {AOI21X2_LVT}
size_cell {U29} {AOI21X2_LVT}
size_cell {U45} {AOI21X2_LVT}
size_cell {U51} {AOI21X2_LVT}
size_cell {U57} {AOI21X2_LVT}
size_cell {U63} {AOI21X2_LVT}
size_cell {U69} {AOI21X2_LVT}
size_cell {U75} {AOI21X2_LVT}
size_cell {rs_reg_1_} {DFFX2_LVT}
size_cell {rs_reg_5_} {DFFX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__alu_instance}
size_cell {U47} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
size_cell {U30} {AOI21X2_LVT}
size_cell {U43} {AOI21X2_LVT}
size_cell {U49} {AOI21X2_LVT}
size_cell {U55} {AOI21X2_LVT}
size_cell {U60} {AOI21X2_LVT}
size_cell {U66} {AOI21X2_LVT}
size_cell {U72} {AOI21X2_LVT}
size_cell {U78} {AOI21X2_LVT}
current_instance
current_instance {cores_1__core_instance}
size_cell {U9} {INVX8_LVT}
current_instance
current_instance {cores_1__core_instance/decoder_instance}
size_cell {U12} {INVX8_LVT}
current_instance
current_instance {cores_1__core_instance/scheduler_instance}
insert_buffer [get_pins {U8/A1 U22/A1 U78/A1 U65/A3}] NBUFFX4_LVT -new_net_names {net1} -new_cell_names {U1}
current_instance
current_instance {cores_1__core_instance/threads_2__lsu_instance}
insert_buffer [get_pins {U41/A1}] NBUFFX4_LVT -new_net_names {net2} -new_cell_names {U2}
current_instance
current_instance {cores_1__core_instance/threads_3__pc_instance}
insert_buffer [get_pins {U15/A U18/A2}] NBUFFX4_LVT -new_net_names {net3} -new_cell_names {U64}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
insert_buffer [get_pins {U95/A2}] NBUFFX4_LVT -new_net_names {net4} -new_cell_names {U400}
current_instance
current_instance {cores_1__core_instance/threads_0__alu_instance}
insert_buffer [get_pins {U178/A}] NBUFFX4_LVT -new_net_names {net5} -new_cell_names {U778}
current_instance
current_instance {cores_1__core_instance/threads_3__alu_instance}
insert_buffer [get_pins {U114/A}] NBUFFX4_LVT -new_net_names {net6} -new_cell_names {U779}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
insert_buffer [get_pins {U101/A2}] NBUFFX4_LVT -new_net_names {net7} -new_cell_names {U780}
current_instance
current_instance {cores_1__core_instance/threads_2__pc_instance}
insert_buffer [get_pins {U9/A U14/A2}] NBUFFX4_LVT -new_net_names {net8} -new_cell_names {U781}
current_instance
current_instance {cores_1__core_instance/decoder_instance}
insert_buffer [get_pins {U30/A2}] NBUFFX4_LVT -new_net_names {net9} -new_cell_names {U782}
current_instance
current_instance {cores_1__core_instance/threads_1__pc_instance}
insert_buffer [get_pins {U11/A U13/A2}] NBUFFX4_LVT -new_net_names {net10} -new_cell_names {U783}
current_instance
current_instance {cores_1__core_instance/threads_1__alu_instance}
insert_buffer [get_pins {U131/A}] NBUFFX4_LVT -new_net_names {net11} -new_cell_names {U784}
current_instance
current_instance {cores_1__core_instance/threads_0__lsu_instance}
insert_buffer [get_pins {U42/A1}] NBUFFX4_LVT -new_net_names {net12} -new_cell_names {U785}
current_instance
current_instance {cores_1__core_instance/threads_3__lsu_instance}
insert_buffer [get_pins {U41/A1}] NBUFFX4_LVT -new_net_names {net13} -new_cell_names {U786}
current_instance
current_instance {cores_1__core_instance/threads_0__pc_instance}
insert_buffer [get_pins {U10/A U15/A2}] NBUFFX4_LVT -new_net_names {net14} -new_cell_names {U787}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
insert_buffer [get_pins {U98/A2}] NBUFFX4_LVT -new_net_names {net15} -new_cell_names {U788}
current_instance
current_instance {cores_1__core_instance/threads_1__lsu_instance}
insert_buffer [get_pins {U41/A1}] NBUFFX4_LVT -new_net_names {net16} -new_cell_names {U789}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
insert_buffer [get_pins {U101/A2}] NBUFFX4_LVT -new_net_names {net17} -new_cell_names {U790}
current_instance
current_instance {cores_1__core_instance/fetcher_instance}
insert_buffer [get_pins {U27/A U33/A1}] NBUFFX4_LVT -new_net_names {net18} -new_cell_names {U791}
current_instance
current_instance {cores_1__core_instance/threads_2__alu_instance}
insert_buffer [get_pins {U156/A}] NBUFFX4_LVT -new_net_names {net19} -new_cell_names {U792}
current_instance
current_instance {cores_1__core_instance/threads_0__alu_instance}
size_cell {U311} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
size_cell {U42} {AOI21X2_LVT}
size_cell {U43} {AOI21X2_LVT}
size_cell {U54} {AOI21X2_LVT}
size_cell {U60} {AOI21X2_LVT}
size_cell {U66} {AOI21X2_LVT}
size_cell {U72} {AOI21X2_LVT}
size_cell {U78} {AOI21X2_LVT}
size_cell {U88} {AOI21X2_LVT}
size_cell {rs_reg_5_} {DFFX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
size_cell {U44} {AOI21X2_LVT}
size_cell {U45} {AOI21X2_LVT}
size_cell {U57} {AOI21X2_LVT}
size_cell {U63} {AOI21X2_LVT}
size_cell {U68} {AOI21X2_LVT}
size_cell {U79} {AOI21X2_LVT}
size_cell {U85} {AOI21X2_LVT}
size_cell {U95} {AOI21X2_LVT}
size_cell {rs_reg_5_} {DFFX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__alu_instance}
size_cell {U152} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__lsu_instance}
size_cell {U32} {OR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
size_cell {U42} {AOI21X2_LVT}
size_cell {U53} {AOI21X2_LVT}
size_cell {U59} {AOI21X2_LVT}
size_cell {U65} {AOI21X2_LVT}
size_cell {U71} {AOI21X2_LVT}
size_cell {U76} {AOI21X2_LVT}
size_cell {U82} {AOI21X2_LVT}
size_cell {U93} {AOI21X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
size_cell {U39} {AOI21X2_LVT}
size_cell {U40} {AOI21X2_LVT}
size_cell {U50} {AOI21X2_LVT}
size_cell {U56} {AOI21X2_LVT}
size_cell {U62} {AOI21X2_LVT}
size_cell {U73} {AOI21X2_LVT}
size_cell {U84} {AOI21X2_LVT}
size_cell {U90} {AOI21X2_LVT}
current_instance
current_instance {data_memory_controller}
size_cell {U2174} {OR2X2_LVT}
size_cell {U2177} {OR2X2_LVT}
size_cell {U415} {OR2X2_LVT}
size_cell {U417} {OR2X2_LVT}
size_cell {U419} {OR2X2_LVT}
current_instance
current_instance {dcr_instance}
size_cell {U6} {OR2X2_LVT}
current_instance
current_instance {program_memory_controller}
insert_buffer [get_pins {U8/A}] NBUFFX4_LVT -new_net_names {net20} -new_cell_names {U793}
current_instance
current_instance {dcr_instance}
insert_buffer [get_pins {U3/A1 U6/A1}] NBUFFX4_LVT -new_net_names {net21} -new_cell_names {U794}
current_instance
current_instance {data_memory_controller}
insert_buffer [get_pins {U719/A}] NBUFFX4_LVT -new_net_names {net22} -new_cell_names {U2942}
current_instance
current_instance {dispatch_instance}
insert_buffer [get_pins {U150/A1 U162/A1 U72/A U270/A3 U90/A1 U94/A U302/A1 U317/A1 U327/A2 U328/A1}] NBUFFX4_LVT -new_net_names {net23} -new_cell_names {U2943}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
size_cell {U132} {NOR2X2_LVT}
size_cell {U140} {NOR3X2_LVT}
size_cell {U142} {NOR3X2_LVT}
size_cell {U143} {NOR2X2_LVT}
size_cell {U165} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U173} {NOR2X2_LVT}
size_cell {U175} {NOR3X2_LVT}
size_cell {U19} {NOR2X2_LVT}
size_cell {U21} {NOR3X2_LVT}
size_cell {U32} {NOR2X2_LVT}
size_cell {U33} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
size_cell {U129} {NOR2X2_LVT}
size_cell {U136} {NOR2X2_LVT}
size_cell {U138} {NOR3X2_LVT}
size_cell {U161} {NOR2X2_LVT}
size_cell {U167} {NOR3X2_LVT}
size_cell {U169} {NOR3X2_LVT}
size_cell {U20} {NOR3X2_LVT}
size_cell {U27} {NOR2X2_LVT}
size_cell {U28} {NOR2X2_LVT}
size_cell {U29} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
size_cell {U120} {NOR2X2_LVT}
size_cell {U124} {NOR2X2_LVT}
size_cell {U130} {NOR3X2_LVT}
size_cell {U131} {NOR2X2_LVT}
size_cell {U133} {NOR3X2_LVT}
size_cell {U155} {NOR2X2_LVT}
size_cell {U159} {NOR2X2_LVT}
size_cell {U166} {NOR3X2_LVT}
size_cell {U167} {NOR2X2_LVT}
size_cell {U169} {NOR3X2_LVT}
size_cell {U23} {NOR2X2_LVT}
size_cell {U24} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
size_cell {U134} {NOR2X2_LVT}
size_cell {U141} {NOR2X2_LVT}
size_cell {U143} {NOR3X2_LVT}
size_cell {U144} {NOR2X2_LVT}
size_cell {U15} {NOR2X2_LVT}
size_cell {U16} {NOR2X2_LVT}
size_cell {U160} {NOR2X2_LVT}
size_cell {U168} {NOR2X2_LVT}
size_cell {U170} {NOR3X2_LVT}
size_cell {U20} {NOR3X2_LVT}
size_cell {U21} {NOR3X2_LVT}
size_cell {U28} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
size_cell {U128} {NOR2X2_LVT}
size_cell {U136} {NOR2X2_LVT}
size_cell {U138} {NOR3X2_LVT}
size_cell {U157} {NOR2X2_LVT}
size_cell {U160} {NOR2X2_LVT}
size_cell {U168} {NOR3X2_LVT}
size_cell {U169} {NOR2X2_LVT}
size_cell {U171} {NOR3X2_LVT}
size_cell {U29} {NOR2X2_LVT}
size_cell {U33} {NOR3X2_LVT}
size_cell {U38} {NOR2X2_LVT}
size_cell {U39} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
size_cell {U133} {NOR2X2_LVT}
size_cell {U139} {NOR2X2_LVT}
size_cell {U141} {NOR3X2_LVT}
size_cell {U142} {NOR2X2_LVT}
size_cell {U161} {NOR2X2_LVT}
size_cell {U169} {NOR2X2_LVT}
size_cell {U171} {NOR3X2_LVT}
size_cell {U28} {NOR2X2_LVT}
size_cell {U30} {NOR2X2_LVT}
size_cell {U34} {NOR3X2_LVT}
size_cell {U35} {NOR3X2_LVT}
size_cell {U42} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
size_cell {U132} {NOR2X2_LVT}
size_cell {U141} {NOR3X2_LVT}
size_cell {U142} {NOR2X2_LVT}
size_cell {U144} {NOR3X2_LVT}
size_cell {U145} {NOR2X2_LVT}
size_cell {U165} {NOR2X2_LVT}
size_cell {U169} {NOR2X2_LVT}
size_cell {U174} {NOR3X2_LVT}
size_cell {U175} {NOR2X2_LVT}
size_cell {U177} {NOR3X2_LVT}
size_cell {U27} {NOR2X2_LVT}
size_cell {U39} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
size_cell {U137} {NOR2X2_LVT}
size_cell {U141} {NOR2X2_LVT}
size_cell {U149} {NOR3X2_LVT}
size_cell {U150} {NOR2X2_LVT}
size_cell {U152} {NOR3X2_LVT}
size_cell {U153} {NOR2X2_LVT}
size_cell {U170} {NOR2X2_LVT}
size_cell {U177} {NOR3X2_LVT}
size_cell {U178} {NOR2X2_LVT}
size_cell {U180} {NOR3X2_LVT}
size_cell {U23} {NOR2X2_LVT}
size_cell {U35} {NOR2X2_LVT}
current_instance
current_instance {data_memory_controller}
size_cell {U19} {NAND2X2_LVT}
size_cell {U20} {NAND2X2_LVT}
size_cell {U2180} {NOR2X2_LVT}
size_cell {U2182} {NOR2X2_LVT}
size_cell {U300} {NOR2X2_LVT}
size_cell {U396} {NOR2X2_LVT}
size_cell {U413} {NOR2X2_LVT}
size_cell {U414} {NOR2X2_LVT}
size_cell {U678} {NOR3X2_LVT}
current_instance
