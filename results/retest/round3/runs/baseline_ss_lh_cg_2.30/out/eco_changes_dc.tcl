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
size_cell {U19} {INVX4_LVT}
current_instance
current_instance {cores_0__core_instance/threads_0__alu_instance}
size_cell {U33} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_0__lsu_instance}
size_cell {U22} {OR2X4_LVT}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
size_cell {U118} {AND2X2_LVT}
size_cell {U126} {AND2X2_LVT}
size_cell {U134} {INVX2_LVT}
size_cell {U18} {AOI21X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__alu_instance}
size_cell {U22} {MUX21X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__lsu_instance}
size_cell {U8} {OR2X4_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
size_cell {U119} {AND2X2_LVT}
size_cell {U13} {AOI21X2_LVT}
size_cell {U134} {INVX2_LVT}
size_cell {U21} {AND2X2_LVT}
size_cell {U228} {INVX2_LVT}
size_cell {U26} {AOI21X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__alu_instance}
insert_buffer [get_pins {U470/A1 U117/A U318/A2 U128/A U129/A U510/A U130/A3 U327/A2 U338/A2 U339/A4 U148/A2 U99/A2 U351/A1 U193/A3 U589/A2 U409/A1 U218/A1 U230/A2 U244/A3 U255/A4 U469/A2}] NBUFFX4_LVT -new_net_names {net1} -new_cell_names {U1}
current_instance
current_instance {cores_0__core_instance/threads_1__lsu_instance}
insert_buffer [get_pins {U11/A}] NBUFFX4_LVT -new_net_names {net2} -new_cell_names {U2}
current_instance
current_instance {cores_0__core_instance/threads_2__alu_instance}
size_cell {U31} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__lsu_instance}
size_cell {U20} {OR2X4_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
size_cell {U119} {AND2X2_LVT}
size_cell {U127} {AND2X2_LVT}
size_cell {U135} {INVX2_LVT}
size_cell {U18} {AOI21X2_LVT}
size_cell {U229} {INVX2_LVT}
size_cell {U30} {AOI21X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__alu_instance}
size_cell {U29} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__lsu_instance}
size_cell {U7} {OR2X4_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
size_cell {U121} {AND2X2_LVT}
size_cell {U129} {AND2X2_LVT}
size_cell {U137} {INVX2_LVT}
size_cell {U15} {AOI21X2_LVT}
size_cell {U16} {AOI21X2_LVT}
size_cell {U230} {INVX2_LVT}
size_cell {U29} {AOI21X2_LVT}
current_instance
current_instance {cores_1__core_instance}
size_cell {U13} {INVX8_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__alu_instance}
size_cell {U39} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__lsu_instance}
size_cell {U24} {OR2X4_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
size_cell {U116} {AND2X2_LVT}
size_cell {U122} {AND2X2_LVT}
size_cell {U130} {INVX2_LVT}
size_cell {U20} {INVX2_LVT}
size_cell {U25} {AOI21X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__alu_instance}
size_cell {U112} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__lsu_instance}
size_cell {U22} {OR2X4_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
size_cell {U117} {AND2X2_LVT}
size_cell {U131} {INVX2_LVT}
size_cell {U14} {AOI21X2_LVT}
size_cell {U227} {INVX2_LVT}
size_cell {U27} {AND2X2_LVT}
size_cell {U31} {AOI21X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__alu_instance}
size_cell {U129} {OR3X2_LVT}
size_cell {U276} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__lsu_instance}
size_cell {U19} {OR2X4_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
size_cell {U117} {AND2X2_LVT}
size_cell {U123} {AND2X2_LVT}
size_cell {U131} {INVX2_LVT}
size_cell {U14} {AOI21X2_LVT}
size_cell {U34} {AOI21X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__lsu_instance}
size_cell {U25} {OR2X4_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
size_cell {U122} {AND2X2_LVT}
size_cell {U136} {INVX2_LVT}
size_cell {U17} {AOI21X2_LVT}
size_cell {U20} {AOI21X2_LVT}
size_cell {U228} {INVX2_LVT}
size_cell {U30} {AND2X2_LVT}
size_cell {U35} {AOI21X2_LVT}
size_cell {U8} {INVX4_LVT}
current_instance
current_instance {data_memory_controller}
size_cell {U290} {OR2X2_LVT}
size_cell {U406} {AND2X2_LVT}
size_cell {U407} {OR2X2_LVT}
size_cell {U414} {OR2X2_LVT}
size_cell {U422} {OR2X2_LVT}
size_cell {U439} {OR2X2_LVT}
size_cell {U445} {OR2X2_LVT}
size_cell {U585} {OR2X2_LVT}
size_cell {U910} {AND3X2_LVT}
current_instance
current_instance {dcr_instance}
size_cell {U6} {OR2X2_LVT}
current_instance
current_instance {program_memory_controller}
insert_buffer [get_pins {U8/A}] NBUFFX4_LVT -new_net_names {net3} -new_cell_names {U69}
current_instance
current_instance {dcr_instance}
insert_buffer [get_pins {U3/A1 U6/A1}] NBUFFX4_LVT -new_net_names {net4} -new_cell_names {U70}
current_instance
current_instance {data_memory_controller}
insert_buffer [get_pins {U1185/A}] NBUFFX4_LVT -new_net_names {net5} -new_cell_names {U2820}
current_instance
current_instance {dispatch_instance}
insert_buffer [get_pins {U151/A1 U75/A1 U274/A1 U295/A1 U228/A1 U332/A1 U334/A2 U140/A1 U40/A}] NBUFFX4_LVT -new_net_names {net6} -new_cell_names {U2821}
current_instance
current_instance {cores_0__core_instance/threads_0__alu_instance}
size_cell {U120} {INVX2_LVT}
size_cell {U7} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_0__register_instance}
size_cell {U113} {NOR3X2_LVT}
size_cell {U117} {NOR3X2_LVT}
size_cell {U120} {NOR2X2_LVT}
size_cell {U121} {NOR2X2_LVT}
size_cell {U124} {NOR2X2_LVT}
size_cell {U14} {NOR2X2_LVT}
size_cell {U15} {NOR2X2_LVT}
size_cell {U16} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U19} {NOR2X2_LVT}
size_cell {U20} {NOR2X2_LVT}
size_cell {U208} {NOR3X2_LVT}
size_cell {U210} {NOR2X2_LVT}
size_cell {U212} {NOR3X2_LVT}
size_cell {U213} {NOR2X2_LVT}
size_cell {U215} {NOR2X2_LVT}
size_cell {U216} {NOR2X2_LVT}
size_cell {U219} {NOR2X2_LVT}
size_cell {U22} {NOR2X2_LVT}
size_cell {U27} {NOR2X2_LVT}
size_cell {U30} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_1__register_instance}
size_cell {U10} {NOR2X2_LVT}
size_cell {U11} {NOR2X2_LVT}
size_cell {U113} {NOR3X2_LVT}
size_cell {U116} {NOR2X2_LVT}
size_cell {U118} {NOR3X2_LVT}
size_cell {U12} {NOR2X2_LVT}
size_cell {U121} {NOR2X2_LVT}
size_cell {U122} {NOR2X2_LVT}
size_cell {U125} {NOR2X2_LVT}
size_cell {U14} {NOR2X2_LVT}
size_cell {U15} {NOR2X2_LVT}
size_cell {U16} {NOR2X2_LVT}
size_cell {U209} {NOR3X2_LVT}
size_cell {U212} {NOR3X2_LVT}
size_cell {U213} {NOR2X2_LVT}
size_cell {U216} {NOR2X2_LVT}
size_cell {U219} {NOR2X2_LVT}
size_cell {U22} {NOR2X2_LVT}
size_cell {U220} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_2__register_instance}
size_cell {U113} {NOR3X2_LVT}
size_cell {U116} {NOR2X2_LVT}
size_cell {U118} {NOR3X2_LVT}
size_cell {U121} {NOR2X2_LVT}
size_cell {U122} {NOR2X2_LVT}
size_cell {U125} {NOR2X2_LVT}
size_cell {U13} {NOR2X2_LVT}
size_cell {U14} {NOR2X2_LVT}
size_cell {U15} {NOR2X2_LVT}
size_cell {U16} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U209} {NOR3X2_LVT}
size_cell {U211} {NOR2X2_LVT}
size_cell {U213} {NOR3X2_LVT}
size_cell {U214} {NOR2X2_LVT}
size_cell {U216} {NOR2X2_LVT}
size_cell {U217} {NOR2X2_LVT}
size_cell {U220} {NOR2X2_LVT}
size_cell {U221} {NOR2X2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__alu_instance}
size_cell {U197} {INVX2_LVT}
size_cell {U252} {INVX2_LVT}
current_instance
current_instance {cores_0__core_instance/threads_3__register_instance}
size_cell {U115} {NOR3X2_LVT}
size_cell {U118} {NOR2X2_LVT}
size_cell {U12} {NOR2X2_LVT}
size_cell {U120} {NOR3X2_LVT}
size_cell {U123} {NOR2X2_LVT}
size_cell {U124} {NOR2X2_LVT}
size_cell {U127} {NOR2X2_LVT}
size_cell {U13} {NOR2X2_LVT}
size_cell {U14} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U18} {NOR2X2_LVT}
size_cell {U210} {NOR3X2_LVT}
size_cell {U212} {NOR2X2_LVT}
size_cell {U214} {NOR3X2_LVT}
size_cell {U215} {NOR2X2_LVT}
size_cell {U218} {NOR2X2_LVT}
size_cell {U221} {NOR2X2_LVT}
size_cell {U222} {NOR2X2_LVT}
size_cell {U26} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance}
size_cell {U10} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__alu_instance}
size_cell {U6} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_0__register_instance}
size_cell {U10} {NOR2X2_LVT}
size_cell {U11} {NOR2X2_LVT}
size_cell {U118} {NOR2X2_LVT}
size_cell {U12} {NOR2X2_LVT}
size_cell {U13} {NOR2X2_LVT}
size_cell {U14} {NOR2X2_LVT}
size_cell {U15} {NOR2X2_LVT}
size_cell {U16} {NOR2X2_LVT}
size_cell {U17} {NOR3X2_LVT}
size_cell {U18} {NOR3X2_LVT}
size_cell {U204} {NOR3X2_LVT}
size_cell {U206} {NOR2X2_LVT}
size_cell {U208} {NOR3X2_LVT}
size_cell {U209} {NOR2X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U212} {NOR2X2_LVT}
size_cell {U215} {NOR2X2_LVT}
size_cell {U216} {NOR2X2_LVT}
size_cell {U24} {NOR2X2_LVT}
size_cell {U9} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__alu_instance}
size_cell {U304} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_1__register_instance}
size_cell {U119} {NOR2X2_LVT}
size_cell {U122} {NOR2X2_LVT}
size_cell {U13} {NOR2X2_LVT}
size_cell {U15} {NOR2X2_LVT}
size_cell {U16} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U18} {NOR2X2_LVT}
size_cell {U19} {NOR2X2_LVT}
size_cell {U20} {NOR3X2_LVT}
size_cell {U207} {NOR3X2_LVT}
size_cell {U209} {NOR2X2_LVT}
size_cell {U211} {NOR3X2_LVT}
size_cell {U212} {NOR2X2_LVT}
size_cell {U214} {NOR2X2_LVT}
size_cell {U215} {NOR2X2_LVT}
size_cell {U218} {NOR2X2_LVT}
size_cell {U219} {NOR2X2_LVT}
size_cell {U24} {NOR3X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_2__register_instance}
size_cell {U121} {NOR2X2_LVT}
size_cell {U15} {NOR2X2_LVT}
size_cell {U16} {NOR2X2_LVT}
size_cell {U17} {NOR2X2_LVT}
size_cell {U18} {NOR2X2_LVT}
size_cell {U19} {NOR2X2_LVT}
size_cell {U20} {NOR2X2_LVT}
size_cell {U204} {NOR3X2_LVT}
size_cell {U206} {NOR2X2_LVT}
size_cell {U208} {NOR3X2_LVT}
size_cell {U209} {NOR2X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U212} {NOR2X2_LVT}
size_cell {U213} {NOR2X2_LVT}
size_cell {U216} {NOR2X2_LVT}
size_cell {U217} {NOR2X2_LVT}
size_cell {U23} {NOR2X2_LVT}
size_cell {U24} {NOR3X2_LVT}
size_cell {U26} {NOR3X2_LVT}
size_cell {U29} {NOR2X2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__alu_instance}
size_cell {U121} {INVX2_LVT}
size_cell {U122} {INVX2_LVT}
size_cell {U194} {INVX2_LVT}
current_instance
current_instance {cores_1__core_instance/threads_3__register_instance}
size_cell {U120} {NOR2X2_LVT}
size_cell {U124} {NOR2X2_LVT}
size_cell {U127} {NOR2X2_LVT}
size_cell {U18} {NOR2X2_LVT}
size_cell {U19} {NOR2X2_LVT}
size_cell {U21} {NOR2X2_LVT}
size_cell {U210} {NOR3X2_LVT}
size_cell {U213} {NOR2X2_LVT}
size_cell {U215} {NOR2X2_LVT}
size_cell {U216} {NOR2X2_LVT}
size_cell {U219} {NOR2X2_LVT}
size_cell {U22} {NOR2X2_LVT}
size_cell {U220} {NOR2X2_LVT}
size_cell {U23} {NOR3X2_LVT}
size_cell {U24} {NOR2X2_LVT}
size_cell {U25} {NOR3X2_LVT}
size_cell {U31} {NOR3X2_LVT}
current_instance
current_instance {data_memory_controller}
size_cell {U1160} {NOR2X2_LVT}
size_cell {U2251} {NOR2X2_LVT}
current_instance
