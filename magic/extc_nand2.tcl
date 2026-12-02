drc off
snap lambda
load nand2
select top cell
extract all
ext2spice lvs
ext2spice cthresh 0
ext2spice extresist off
ext2spice -o nand2_C.spice
puts "DONE"
quit -noprompt
