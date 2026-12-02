drc off
snap lambda
cellname rename UNNAMED tport
select top cell
box 0 0 10 4 ; paint metal1
box 1 1 2 2 ; label vdd metal1
port vdd 1 nsew
box 20 0 30 4 ; paint metal1
box 21 1 22 2 ; label y metal1
port y 2 nsew
puts "PORTS=[port list]"
ext2spice lvs
ext2spice -o tport.spice
quit -noprompt
