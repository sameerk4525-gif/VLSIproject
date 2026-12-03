Sameer-2025102012-PartI-OutputInverter-VTC
*======================================================================
.include ../models/TSMC_180nm.txt
.include ../subckts/stdcells.sp
.param VDD=1.8
Vdd vdd 0 DC {VDD}
Vin a 0 DC 0
Xi a y vdd 0 invout
Cl y 0 5f

.control
* ---- DC voltage transfer characteristic ----
dc Vin 0 1.8 0.005
meas dc vm FIND v(a) WHEN v(y)=v(a)        $ switching threshold VM
meas dc voh MAX v(y)
meas dc vol MIN v(y)
plot v(y)
set hcopydevtype=postscript
set hcopypscolor=1
hardcopy invout_vtc.ps v(y)
wrdata invout_vtc.dat v(y)
.endc
.end
