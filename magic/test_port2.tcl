drc off
snap lambda
load tport2
cellname rename UNNAMED tport2
box 0 0 10 4 ; paint metal1
box 20 0 30 4 ; paint metal1
box 32 0 42 4 ; paint metal1
# label net A on first metal
box 2 1 3 2 ; label A
box 22 1 23 2 ; label Y
box 34 1 35 2 ; label VDD
select cell
port makeall
puts "PORTLIST=[port list]"
save tport2
ext2spice lvs
ext2spice -o tport2.spice
quit -noprompt
