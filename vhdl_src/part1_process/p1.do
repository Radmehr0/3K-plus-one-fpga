add wave -label reset reset
add wave -label clk clk_1hz
add wave -label number_out -radix unsigned number_out
add wave -label term_out -radix unsigned term_out
add wave -label length -radix unsigned length
add wave -label done_out done_out

force clk_in 0 0, 1 {5 ns} -r {10 ns}

force reset 1
run 5 ns
force reset 0
run 25 ns

force -freeze clk_1hz 0 0, 1 {10 ns} -r {20 ns}
run 620

run 5 ns
force reset 1
run 20 ns 
force reset 0
run 100 ns
