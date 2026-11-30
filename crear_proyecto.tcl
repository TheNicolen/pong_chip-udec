set root [file dirname [file normalize [info script]]]
set xpr [file join $root Chip_UdeC.xpr]
if {[file exists $xpr]} {
    open_project $xpr
} else {
    create_project Chip_UdeC $root -part xc7a200tsbg484-1
    add_files -norecurse -fileset sources_1 [lsort [glob -directory [file join $root rtl] *.sv]]
    add_files -norecurse -fileset constrs_1 [file join $root constraints NexysVideo.xdc]
}
set_property source_mgmt_mode None [current_project]
set design [get_filesets sources_1]
set_property IS_ENABLED true [get_files -of_objects $design]
set_property TOP nexys_arcade_top $design
set sim [get_filesets sim_1]
if {[llength [get_files -quiet -of_objects $sim *tb_video.sv]] == 0} {
    add_files -norecurse -fileset sim_1 [file join $root sim tb_video.sv]
}
set_property TOP tb_video $sim
set_property xsim.simulate.runtime all $sim
puts "CHIP_PROJECT_OK [get_property PART [current_project]] [get_property TOP $design]"
close_project
