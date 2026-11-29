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
size_cell {U23} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/scheduler_instance}
size_cell {U10} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
size_cell {U43} {AOI21X2_LVT}
size_cell {U54} {AOI21X2_LVT}
size_cell {U59} {AOI21X2_LVT}
size_cell {U65} {AOI21X2_LVT}
size_cell {U75} {AOI21X2_LVT}
size_cell {U81} {AOI21X2_LVT}
size_cell {U87} {AOI21X2_LVT}
size_cell {U93} {AOI21X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
size_cell {U34} {AOI21X2_LVT}
size_cell {U35} {AOI21X2_LVT}
size_cell {U48} {AOI21X2_LVT}
size_cell {U54} {AOI21X2_LVT}
size_cell {U60} {AOI21X2_LVT}
size_cell {U66} {AOI21X2_LVT}
size_cell {U72} {AOI21X2_LVT}
size_cell {U78} {AOI21X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
size_cell {U23} {AOI21X2_LVT}
size_cell {U36} {AOI21X2_LVT}
size_cell {U42} {AOI21X2_LVT}
size_cell {U47} {AOI21X2_LVT}
size_cell {U53} {AOI21X2_LVT}
size_cell {U59} {AOI21X2_LVT}
size_cell {U65} {AOI21X2_LVT}
size_cell {U76} {AOI21X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
size_cell {U36} {AOI21X2_LVT}
size_cell {U37} {AOI21X2_LVT}
size_cell {U54} {AOI21X2_LVT}
size_cell {U60} {AOI21X2_LVT}
size_cell {U66} {AOI21X2_LVT}
size_cell {U71} {AOI21X2_LVT}
size_cell {U76} {AOI21X2_LVT}
size_cell {U81} {AOI21X2_LVT}
current_instance
current_instance {cores_1__core_instance}
size_cell {U21} {INVX2_LVT}
size_cell {U23} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/scheduler_instance}
size_cell {U6} {INVX4_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__alu_instance}
size_cell {U58} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
size_cell {U39} {AOI21X2_LVT}
size_cell {U49} {AOI21X2_LVT}
size_cell {U55} {AOI21X2_LVT}
size_cell {U65} {AOI21X2_LVT}
size_cell {U71} {AOI21X2_LVT}
size_cell {U76} {AOI21X2_LVT}
size_cell {U82} {AOI21X2_LVT}
size_cell {U88} {AOI21X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
size_cell {U40} {AOI21X2_LVT}
size_cell {U41} {AOI21X2_LVT}
size_cell {U55} {AOI21X2_LVT}
size_cell {U61} {AOI21X2_LVT}
size_cell {U67} {AOI21X2_LVT}
size_cell {U73} {AOI21X2_LVT}
size_cell {U84} {AOI21X2_LVT}
size_cell {U95} {AOI21X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
size_cell {U20} {AOI21X2_LVT}
size_cell {U21} {AOI21X2_LVT}
size_cell {U22} {AOI21X2_LVT}
size_cell {U23} {AOI21X2_LVT}
size_cell {U24} {AOI21X2_LVT}
size_cell {U25} {AOI21X2_LVT}
size_cell {U26} {AOI21X2_LVT}
size_cell {U27} {AOI21X2_LVT}
size_cell {rs_reg_6_} {DFFX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
size_cell {U18} {AOI21X2_LVT}
size_cell {U19} {AOI21X2_LVT}
size_cell {U20} {AOI21X2_LVT}
size_cell {U21} {AOI21X2_LVT}
size_cell {U22} {AOI21X2_LVT}
size_cell {U23} {AOI21X2_LVT}
size_cell {U24} {AOI21X2_LVT}
size_cell {U25} {AOI21X2_LVT}
current_instance
current_instance {data_memory_controller}
size_cell {U232} {OR2X2_LVT}
size_cell {U281} {INVX8_LVT}
size_cell {U816} {NOR4X1_LVT}
size_cell {U820} {NOR4X1_LVT}
current_instance
current_instance {dcr_instance}
size_cell {U6} {OR2X2_LVT}
current_instance
current_instance {program_memory_controller}
insert_buffer [get_pins {U7/A}] NBUFFX4_LVT -new_net_names {net1} -new_cell_names {U1}
current_instance
current_instance {dcr_instance}
insert_buffer [get_pins {U3/A1 U6/A1}] NBUFFX4_LVT -new_net_names {net2} -new_cell_names {U2}
current_instance
current_instance {data_memory_controller}
insert_buffer [get_pins {U1612/A1 U1695/A1 U300/A1 U1276/A1 U1026/A U177/A1 U1854/A1 U968/A1 U970/A1 U999/A}] NBUFFX4_LVT -new_net_names {net3} -new_cell_names {U1024}
current_instance
current_instance {dispatch_instance}
insert_buffer [get_pins {U46/A}] NBUFFX4_LVT -new_net_names {net4} -new_cell_names {U1025}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
size_cell {U139} {NOR2X2_LVT}
size_cell {U141} {NOR3X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U26} {NOR3X2_LVT}
size_cell {U264} {NOR2X2_LVT}
size_cell {U273} {NOR2X2_LVT}
size_cell {U275} {NOR3X2_LVT}
size_cell {U276} {NOR2X2_LVT}
size_cell {U28} {NOR2X2_LVT}
size_cell {U36} {NOR2X2_LVT}
size_cell {U37} {NOR3X2_LVT}
size_cell {U39} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
size_cell {U13} {NOR2X2_LVT}
size_cell {U137} {NOR2X2_LVT}
size_cell {U15} {NOR2X2_LVT}
size_cell {U16} {NOR2X2_LVT}
size_cell {U17} {NOR3X2_LVT}
size_cell {U19} {NOR2X2_LVT}
size_cell {U20} {NOR3X2_LVT}
size_cell {U264} {NOR2X2_LVT}
size_cell {U269} {NOR2X2_LVT}
size_cell {U271} {NOR3X2_LVT}
size_cell {U272} {NOR2X2_LVT}
size_cell {U31} {NOR3X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
size_cell {U127} {NOR2X2_LVT}
size_cell {U136} {NOR3X2_LVT}
size_cell {U137} {NOR2X2_LVT}
size_cell {U139} {NOR3X2_LVT}
size_cell {U140} {NOR2X2_LVT}
size_cell {U20} {NOR2X2_LVT}
size_cell {U258} {NOR2X2_LVT}
size_cell {U262} {NOR2X2_LVT}
size_cell {U268} {NOR3X2_LVT}
size_cell {U269} {NOR2X2_LVT}
size_cell {U271} {NOR3X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
size_cell {U138} {NOR2X2_LVT}
size_cell {U143} {NOR2X2_LVT}
size_cell {U145} {NOR3X2_LVT}
size_cell {U24} {NOR2X2_LVT}
size_cell {U266} {NOR2X2_LVT}
size_cell {U275} {NOR3X2_LVT}
size_cell {U276} {NOR2X2_LVT}
size_cell {U278} {NOR3X2_LVT}
size_cell {U29} {NOR2X2_LVT}
size_cell {U32} {NOR3X2_LVT}
size_cell {U34} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
size_cell {U131} {NOR2X2_LVT}
size_cell {U18} {NOR2X2_LVT}
size_cell {U20} {NOR2X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U22} {NOR3X2_LVT}
size_cell {U23} {NOR3X2_LVT}
size_cell {U24} {NOR3X2_LVT}
size_cell {U25} {NOR2X2_LVT}
size_cell {U257} {NOR2X2_LVT}
size_cell {U265} {NOR2X2_LVT}
size_cell {U267} {NOR3X2_LVT}
size_cell {U268} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
size_cell {U136} {NOR2X2_LVT}
size_cell {U138} {NOR3X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U259} {NOR2X2_LVT}
size_cell {U263} {NOR2X2_LVT}
size_cell {U269} {NOR3X2_LVT}
size_cell {U270} {NOR2X2_LVT}
size_cell {U272} {NOR3X2_LVT}
size_cell {U273} {NOR2X2_LVT}
size_cell {U34} {NOR2X2_LVT}
size_cell {U36} {NOR2X2_LVT}
size_cell {U37} {NOR3X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
size_cell {U124} {NOR2X2_LVT}
size_cell {U132} {NOR3X2_LVT}
size_cell {U133} {NOR2X2_LVT}
size_cell {U135} {NOR3X2_LVT}
size_cell {U136} {NOR2X2_LVT}
size_cell {U256} {NOR2X2_LVT}
size_cell {U264} {NOR3X2_LVT}
size_cell {U265} {NOR2X2_LVT}
size_cell {U267} {NOR3X2_LVT}
size_cell {U268} {NOR2X2_LVT}
size_cell {U29} {NOR2X2_LVT}
size_cell {U45} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
size_cell {U128} {NOR2X2_LVT}
size_cell {U134} {NOR3X2_LVT}
size_cell {U16} {NOR2X2_LVT}
size_cell {U261} {NOR2X2_LVT}
size_cell {U263} {NOR3X2_LVT}
size_cell {U264} {NOR2X2_LVT}
size_cell {U29} {NOR2X2_LVT}
size_cell {U31} {NOR3X2_LVT}
size_cell {U38} {NOR2X2_LVT}
size_cell {U39} {NOR3X2_LVT}
size_cell {U43} {NOR2X2_LVT}
current_instance
current_instance {data_memory_controller}
size_cell {U1014} {NOR2X2_LVT}
size_cell {U1694} {NOR2X2_LVT}
size_cell {U324} {NOR2X2_LVT}
size_cell {U325} {NOR2X2_LVT}
size_cell {U329} {NOR2X2_LVT}
size_cell {U331} {NOR2X2_LVT}
size_cell {U338} {NOR2X2_LVT}
size_cell {U340} {NOR2X2_LVT}
size_cell {U349} {NOR2X2_LVT}
size_cell {U378} {NOR2X2_LVT}
size_cell {U379} {NOR2X2_LVT}
insert_buffer [get_pins {U2204/A4 U2213/A4 U2222/A4 U2096/A4 U2105/A4 U2114/A4 U2123/A4 U2132/A4 U2141/A4 U2150/A4 U2159/A4 U2168/A4 U2177/A4 U2186/A4 U2195/A4}] NBUFFX4_LVT -new_net_names {net5} -new_cell_names {U2737}
insert_buffer [get_pins {U2204/A1 U2213/A1 U2222/A1 U822/A1 U2096/A1 U2105/A1 U2114/A1 U2123/A1 U2132/A1 U2141/A1 U2150/A1 U2159/A1 U2168/A1 U2177/A1 U2186/A1 U2195/A1}] NBUFFX4_LVT -new_net_names {net6} -new_cell_names {U2738}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
size_cell {registers_reg_15__2_} {DFFX1_LVT}
size_cell {registers_reg_7__6_} {DFFX1_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
size_cell {registers_reg_15__6_} {DFFX1_LVT}
size_cell {registers_reg_2__5_} {DFFX1_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
size_cell {registers_reg_7__3_} {DFFX1_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
size_cell {registers_reg_15__3_} {DFFX1_LVT}
size_cell {registers_reg_2__2_} {DFFX1_LVT}
size_cell {registers_reg_7__7_} {DFFX1_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
size_cell {registers_reg_15__7_} {DFFX1_LVT}
size_cell {registers_reg_2__6_} {DFFX1_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
size_cell {registers_reg_15__0_} {DFFX1_LVT}
size_cell {registers_reg_7__4_} {DFFX1_LVT}
current_instance
