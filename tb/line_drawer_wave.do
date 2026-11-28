onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /line_drawer_tb/clk
add wave -noupdate -radix unsigned /line_drawer_tb/x0
add wave -noupdate -radix unsigned /line_drawer_tb/y0
add wave -noupdate -radix unsigned /line_drawer_tb/x1
add wave -noupdate -radix unsigned /line_drawer_tb/y1
add wave -noupdate /line_drawer_tb/done
add wave -noupdate -radix unsigned /line_drawer_tb/x
add wave -noupdate -radix unsigned /line_drawer_tb/y
add wave -noupdate /line_drawer_tb/dut/ldd/error
add wave -noupdate /line_drawer_tb/dut/ldc/ps
add wave -noupdate /line_drawer_tb/dut/ldc/ns
add wave -noupdate /line_drawer_tb/dut/is_steep
add wave -noupdate /line_drawer_tb/dut/swap_s
add wave -noupdate /line_drawer_tb/dut/swap_ns
add wave -noupdate /line_drawer_tb/dut/swap
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {136 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 105
configure wave -valuecolwidth 173
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 50
configure wave -gridperiod 100
configure wave -griddelta 2
configure wave -timeline 0
configure wave -timelineunits ps
update
WaveRestoreZoom {56 ps} {341 ps}
