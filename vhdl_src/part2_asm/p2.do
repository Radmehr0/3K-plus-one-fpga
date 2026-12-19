add wave -label reset reset
add wave -label clk clk_1hz
add wave -label state state
add wave -label number_out -radix unsigned number_out
add wave -label term_out -radix unsigned term_out
add wave -label length -radix unsigned length
add wave -label done_out done_out

add wave -label reset_number reset_number
add wave -label inc_number inc_number
add wave -label reset_term reset_term
add wave -label load_term load_term
add wave -label shift_term shift_term
add wave -label sel_3k1 sel_3k1
add wave -label reset_length reset_length
add wave -label inc_length inc_length
add wave -label reset_done reset_done
add wave -label load_done load_done

add wave -label term_eq_1 term_eq_1
add wave -label term_is_even term_is_even
add wave -label length_lt_9 length_lt_9

force clk_in 0 0, 1 {5 ns} -r {10 ns}
force -freeze clk_1hz 0 0, 1 {10 ns} -r {20 ns}

force reset 1
run 25 ns
force reset 0
run 1875 ns

run 5 ns
force reset 1
run 20 ns
force reset 0
run 75 ns
