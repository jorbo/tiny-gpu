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
current_instance {cores_0__core_instance/threads_1__pc_instance}
insert_buffer [get_pins {U15/A2}] NBUFFX4_LVT -new_net_names {net1} -new_cell_names {U1}
current_instance
current_instance {cores_0__core_instance/threads_2__pc_instance}
insert_buffer [get_pins {U19/A2}] NBUFFX4_LVT -new_net_names {net2} -new_cell_names {U2}
current_instance
current_instance {cores_0__core_instance/threads_3__pc_instance}
insert_buffer [get_pins {U19/A2}] NBUFFX4_LVT -new_net_names {net3} -new_cell_names {U64}
current_instance
current_instance {cores_0__core_instance/threads_0__pc_instance}
insert_buffer [get_pins {U20/A2}] NBUFFX4_LVT -new_net_names {net4} -new_cell_names {U65}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
insert_buffer [get_pins {U324/A U334/A1 U337/A1 U348/A1 U350/A1 U360/A2}] NBUFFX4_LVT -new_net_names {net5} -new_cell_names {U365}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
insert_buffer [get_pins {U334/A1 U336/A U339/A1 U353/A1 U355/A1 U361/A2}] NBUFFX4_LVT -new_net_names {net6} -new_cell_names {U368}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
insert_buffer [get_pins {U5/A1 U334/A U339/A1 U349/A1 U353/A1 U359/A2}] NBUFFX4_LVT -new_net_names {net7} -new_cell_names {U369}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
insert_buffer [get_pins {U322/A U333/A1 U337/A1 U348/A1 U352/A1 U358/A2}] NBUFFX4_LVT -new_net_names {net8} -new_cell_names {U370}
current_instance
current_instance {cores_0__core_instance/scheduler_instance}
insert_buffer [get_pins {U9/A1 U24/A1 U79/A1 U66/A3}] NBUFFX4_LVT -new_net_names {net9} -new_cell_names {U371}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
insert_buffer [get_pins {U328/A1}] NBUFFX4_LVT -new_net_names {net10} -new_cell_names {U372}
current_instance
current_instance {cores_0__core_instance/threads_1__pc_instance}
insert_buffer [get_pins {U7/A U13/A2}] NBUFFX4_LVT -new_net_names {net11} -new_cell_names {U373}
current_instance
current_instance {cores_0__core_instance/threads_3__lsu_instance}
insert_buffer [get_pins {U42/A1}] NBUFFX4_LVT -new_net_names {net12} -new_cell_names {U374}
current_instance
current_instance {cores_0__core_instance/threads_0__lsu_instance}
insert_buffer [get_pins {U42/A1}] NBUFFX4_LVT -new_net_names {net13} -new_cell_names {U375}
current_instance
current_instance {cores_0__core_instance/threads_1__alu_instance}
insert_buffer [get_pins {U134/A}] NBUFFX4_LVT -new_net_names {net14} -new_cell_names {U728}
current_instance
current_instance {cores_0__core_instance/threads_2__pc_instance}
insert_buffer [get_pins {U8/A U17/A2}] NBUFFX4_LVT -new_net_names {net15} -new_cell_names {U729}
current_instance
current_instance {cores_0__core_instance/threads_3__alu_instance}
insert_buffer [get_pins {U129/A}] NBUFFX4_LVT -new_net_names {net16} -new_cell_names {U752}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
insert_buffer [get_pins {U330/A1}] NBUFFX4_LVT -new_net_names {net17} -new_cell_names {U753}
current_instance
current_instance {cores_0__core_instance/threads_0__alu_instance}
insert_buffer [get_pins {U139/A}] NBUFFX4_LVT -new_net_names {net18} -new_cell_names {U754}
current_instance
current_instance {cores_0__core_instance/fetcher_instance}
insert_buffer [get_pins {U6/A U35/A2}] NBUFFX4_LVT -new_net_names {net19} -new_cell_names {U755}
current_instance
current_instance {cores_0__core_instance/threads_3__pc_instance}
insert_buffer [get_pins {U15/A U17/A2}] NBUFFX4_LVT -new_net_names {net20} -new_cell_names {U756}
current_instance
current_instance {cores_0__core_instance/threads_2__alu_instance}
insert_buffer [get_pins {U175/A}] NBUFFX4_LVT -new_net_names {net21} -new_cell_names {U757}
current_instance
current_instance {cores_0__core_instance/decoder_instance}
insert_buffer [get_pins {U25/A2}] NBUFFX4_LVT -new_net_names {net22} -new_cell_names {U758}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
insert_buffer [get_pins {U328/A1}] NBUFFX4_LVT -new_net_names {net23} -new_cell_names {U759}
current_instance
current_instance {cores_0__core_instance/threads_2__lsu_instance}
insert_buffer [get_pins {U43/A1}] NBUFFX4_LVT -new_net_names {net24} -new_cell_names {U760}
current_instance
current_instance {cores_0__core_instance/threads_0__pc_instance}
insert_buffer [get_pins {U10/A U19/A2}] NBUFFX4_LVT -new_net_names {net25} -new_cell_names {U761}
current_instance
current_instance {cores_0__core_instance/threads_1__lsu_instance}
insert_buffer [get_pins {U40/A1}] NBUFFX4_LVT -new_net_names {net26} -new_cell_names {U762}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
insert_buffer [get_pins {U326/A1}] NBUFFX4_LVT -new_net_names {net27} -new_cell_names {U763}
current_instance
current_instance {cores_0__core_instance/threads_0__lsu_instance}
size_cell {U22} {INVX4_LVT}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
size_cell {U67} {AND2X2_LVT}
size_cell {U98} {AND2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__lsu_instance}
size_cell {U54} {INVX4_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
size_cell {U103} {AND2X2_LVT}
size_cell {U72} {AND2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__alu_instance}
size_cell {U32} {INVX2_LVT}
size_cell {U34} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
size_cell {U102} {AND2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__alu_instance}
size_cell {U150} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__lsu_instance}
size_cell {U23} {INVX4_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
size_cell {U101} {AND2X2_LVT}
size_cell {U71} {AND2X2_LVT}
current_instance
current_instance {cores_1__core_instance/scheduler_instance}
size_cell {U7} {INVX4_LVT}
insert_buffer [get_pins {U9/A1 U22/A1 U78/A1 U65/A3}] NBUFFX4_LVT -new_net_names {net28} -new_cell_names {U764}
current_instance
current_instance {cores_1__core_instance/threads_2__lsu_instance}
insert_buffer [get_pins {U38/A1}] NBUFFX4_LVT -new_net_names {net29} -new_cell_names {U765}
current_instance
current_instance {cores_1__core_instance/threads_3__pc_instance}
insert_buffer [get_pins {U15/A U17/A2}] NBUFFX4_LVT -new_net_names {net30} -new_cell_names {U766}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
insert_buffer [get_pins {U333/A1}] NBUFFX4_LVT -new_net_names {net31} -new_cell_names {U767}
current_instance
current_instance {cores_1__core_instance/threads_0__alu_instance}
insert_buffer [get_pins {U139/A}] NBUFFX4_LVT -new_net_names {net32} -new_cell_names {U768}
current_instance
current_instance {cores_1__core_instance/threads_3__alu_instance}
insert_buffer [get_pins {U168/A}] NBUFFX4_LVT -new_net_names {net33} -new_cell_names {U769}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
insert_buffer [get_pins {U330/A1}] NBUFFX4_LVT -new_net_names {net34} -new_cell_names {U770}
current_instance
current_instance {cores_1__core_instance/threads_2__pc_instance}
insert_buffer [get_pins {U15/A U18/A2}] NBUFFX4_LVT -new_net_names {net35} -new_cell_names {U771}
current_instance
current_instance {cores_1__core_instance/decoder_instance}
insert_buffer [get_pins {U30/A2}] NBUFFX4_LVT -new_net_names {net36} -new_cell_names {U772}
current_instance
current_instance {cores_1__core_instance/threads_1__pc_instance}
insert_buffer [get_pins {U4/A U10/A2}] NBUFFX4_LVT -new_net_names {net37} -new_cell_names {U773}
current_instance
current_instance {cores_1__core_instance/threads_1__alu_instance}
insert_buffer [get_pins {U157/A}] NBUFFX4_LVT -new_net_names {net38} -new_cell_names {U778}
current_instance
current_instance {cores_1__core_instance/threads_0__lsu_instance}
insert_buffer [get_pins {U42/A1}] NBUFFX4_LVT -new_net_names {net39} -new_cell_names {U779}
current_instance
current_instance {cores_1__core_instance/threads_3__lsu_instance}
insert_buffer [get_pins {U37/A1}] NBUFFX4_LVT -new_net_names {net40} -new_cell_names {U780}
current_instance
current_instance {cores_1__core_instance/threads_0__pc_instance}
insert_buffer [get_pins {U12/A U14/A2}] NBUFFX4_LVT -new_net_names {net41} -new_cell_names {U781}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
insert_buffer [get_pins {U327/A1}] NBUFFX4_LVT -new_net_names {net42} -new_cell_names {U782}
current_instance
current_instance {cores_1__core_instance/threads_1__lsu_instance}
insert_buffer [get_pins {U42/A1}] NBUFFX4_LVT -new_net_names {net43} -new_cell_names {U783}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
insert_buffer [get_pins {U327/A1}] NBUFFX4_LVT -new_net_names {net44} -new_cell_names {U784}
current_instance
current_instance {cores_1__core_instance/fetcher_instance}
insert_buffer [get_pins {U5/A U31/A2}] NBUFFX4_LVT -new_net_names {net45} -new_cell_names {U785}
current_instance
current_instance {cores_1__core_instance/threads_2__alu_instance}
insert_buffer [get_pins {U156/A}] NBUFFX4_LVT -new_net_names {net46} -new_cell_names {U786}
current_instance
current_instance {cores_1__core_instance/threads_0__alu_instance}
size_cell {U30} {INVX2_LVT}
size_cell {U32} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
size_cell {U97} {AND2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
size_cell {U103} {AND2X2_LVT}
size_cell {U72} {AND2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__alu_instance}
size_cell {U160} {INVX2_LVT}
size_cell {U161} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__lsu_instance}
size_cell {U18} {INVX4_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
size_cell {U69} {AND2X2_LVT}
size_cell {U99} {AND2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__lsu_instance}
size_cell {U53} {INVX4_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
size_cell {U106} {AND2X2_LVT}
size_cell {U77} {AND2X2_LVT}
size_cell {rs_reg_1_} {DFFX2_LVT}
current_instance
current_instance {data_memory_controller}
size_cell {U402} {INVX2_LVT}
size_cell {U498} {OR2X2_LVT}
size_cell {U505} {OR2X2_LVT}
size_cell {U511} {OR2X2_LVT}
current_instance
current_instance {dcr_instance}
size_cell {U13} {OR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
size_cell {U14} {NOR2X2_LVT}
size_cell {U15} {NOR2X2_LVT}
size_cell {U16} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U18} {NOR2X2_LVT}
size_cell {U19} {NOR2X2_LVT}
size_cell {U20} {NOR2X2_LVT}
size_cell {U25} {NOR2X2_LVT}
size_cell {U27} {NOR2X2_LVT}
size_cell {U56} {NOR3X2_LVT}
size_cell {U61} {NOR3X2_LVT}
size_cell {U66} {NOR2X2_LVT}
size_cell {U86} {NOR3X2_LVT}
size_cell {U90} {NOR2X2_LVT}
size_cell {U92} {NOR3X2_LVT}
size_cell {U94} {NOR2X2_LVT}
size_cell {U97} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
size_cell {U102} {NOR2X2_LVT}
size_cell {U16} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U18} {NOR2X2_LVT}
size_cell {U19} {NOR2X2_LVT}
size_cell {U20} {NOR2X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U22} {NOR2X2_LVT}
size_cell {U61} {NOR3X2_LVT}
size_cell {U64} {NOR2X2_LVT}
size_cell {U66} {NOR3X2_LVT}
size_cell {U68} {NOR2X2_LVT}
size_cell {U71} {NOR2X2_LVT}
size_cell {U91} {NOR3X2_LVT}
size_cell {U95} {NOR2X2_LVT}
size_cell {U97} {NOR3X2_LVT}
size_cell {U99} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
size_cell {U16} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U18} {NOR2X2_LVT}
size_cell {U28} {NOR2X2_LVT}
size_cell {U38} {NOR2X2_LVT}
size_cell {U40} {NOR2X2_LVT}
size_cell {U44} {NOR2X2_LVT}
size_cell {U61} {NOR3X2_LVT}
size_cell {U65} {NOR2X2_LVT}
size_cell {U67} {NOR3X2_LVT}
size_cell {U69} {NOR2X2_LVT}
size_cell {U72} {NOR2X2_LVT}
size_cell {U91} {NOR3X2_LVT}
size_cell {U95} {NOR2X2_LVT}
size_cell {U97} {NOR3X2_LVT}
size_cell {U99} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
size_cell {U14} {NOR2X2_LVT}
size_cell {U15} {NOR2X2_LVT}
size_cell {U16} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U18} {NOR2X2_LVT}
size_cell {U19} {NOR2X2_LVT}
size_cell {U20} {NOR2X2_LVT}
size_cell {U24} {NOR2X2_LVT}
size_cell {U27} {NOR2X2_LVT}
size_cell {U59} {NOR3X2_LVT}
size_cell {U63} {NOR2X2_LVT}
size_cell {U65} {NOR3X2_LVT}
size_cell {U67} {NOR2X2_LVT}
size_cell {U70} {NOR2X2_LVT}
size_cell {U89} {NOR3X2_LVT}
size_cell {U93} {NOR2X2_LVT}
size_cell {U95} {NOR3X2_LVT}
size_cell {U98} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
size_cell {U13} {NOR2X2_LVT}
size_cell {U14} {NOR2X2_LVT}
size_cell {U15} {NOR2X2_LVT}
size_cell {U16} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U18} {NOR2X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U56} {NOR3X2_LVT}
size_cell {U60} {NOR2X2_LVT}
size_cell {U62} {NOR3X2_LVT}
size_cell {U65} {NOR2X2_LVT}
size_cell {U68} {NOR2X2_LVT}
size_cell {U86} {NOR3X2_LVT}
size_cell {U90} {NOR2X2_LVT}
size_cell {U92} {NOR3X2_LVT}
size_cell {U94} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
size_cell {U100} {NOR2X2_LVT}
size_cell {U23} {NOR2X2_LVT}
size_cell {U31} {NOR2X2_LVT}
size_cell {U33} {NOR2X2_LVT}
size_cell {U35} {NOR2X2_LVT}
size_cell {U37} {NOR2X2_LVT}
size_cell {U40} {NOR2X2_LVT}
size_cell {U42} {NOR2X2_LVT}
size_cell {U62} {NOR3X2_LVT}
size_cell {U65} {NOR2X2_LVT}
size_cell {U67} {NOR3X2_LVT}
size_cell {U71} {NOR2X2_LVT}
size_cell {U91} {NOR3X2_LVT}
size_cell {U95} {NOR2X2_LVT}
size_cell {U97} {NOR3X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
size_cell {U16} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U18} {NOR2X2_LVT}
size_cell {U19} {NOR2X2_LVT}
size_cell {U29} {NOR3X2_LVT}
size_cell {U42} {NOR2X2_LVT}
size_cell {U44} {NOR2X2_LVT}
size_cell {U46} {NOR2X2_LVT}
size_cell {U61} {NOR2X2_LVT}
size_cell {U63} {NOR3X2_LVT}
size_cell {U65} {NOR2X2_LVT}
size_cell {U68} {NOR2X2_LVT}
size_cell {U87} {NOR3X2_LVT}
size_cell {U91} {NOR2X2_LVT}
size_cell {U93} {NOR3X2_LVT}
size_cell {U98} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__alu_instance}
size_cell {U190} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
size_cell {U100} {NOR3X2_LVT}
size_cell {U102} {NOR2X2_LVT}
size_cell {U105} {NOR2X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U22} {NOR2X2_LVT}
size_cell {U23} {NOR2X2_LVT}
size_cell {U24} {NOR2X2_LVT}
size_cell {U25} {NOR2X2_LVT}
size_cell {U26} {NOR2X2_LVT}
size_cell {U31} {NOR2X2_LVT}
size_cell {U34} {NOR2X2_LVT}
size_cell {U65} {NOR3X2_LVT}
size_cell {U69} {NOR2X2_LVT}
size_cell {U71} {NOR3X2_LVT}
size_cell {U73} {NOR2X2_LVT}
size_cell {U76} {NOR2X2_LVT}
size_cell {U95} {NOR3X2_LVT}
current_instance
current_instance {data_memory_controller}
size_cell {U21} {NAND2X2_LVT}
size_cell {U22} {NAND2X2_LVT}
size_cell {U2370} {NOR2X2_LVT}
size_cell {U2372} {NOR2X2_LVT}
size_cell {U481} {NOR2X2_LVT}
size_cell {U491} {NOR2X2_LVT}
size_cell {U492} {NOR2X2_LVT}
size_cell {U550} {NOR2X2_LVT}
size_cell {U551} {NOR2X2_LVT}
current_instance
