# P&R design specifications (top-lambda coordinates, pad applied).
# place: (inst, cell, ox, oy, orient)   nets: {net:[(inst,pin)...]}
# io:   {pin:(net, DIRECTION, x, y)}    die: (xl,yl,xh,yh) lambda

def _dff():
    xoff=[20,63,106,149,192,235,278,321,364]
    cells=["inv","tg","inv","inv","tg","tg","inv","inv","tg"]
    names=["inv_0","tg_0","inv_1","inv_2","tg_1","tg_2","inv_3","inv_4","tg_3"]
    place=[(names[i],cells[i],xoff[i],40,"N") for i in range(9)]
    nets={
      "clk":[("inv_0","a"),("tg_0","pg"),("tg_1","ng"),("tg_2","ng"),("tg_3","pg")],
      "clkb":[("inv_0","y"),("tg_0","ng"),("tg_1","pg"),("tg_2","pg"),("tg_3","ng")],
      "d":[("tg_0","in")],
      "mi":[("tg_0","out"),("inv_1","a"),("tg_1","out")],
      "mo":[("inv_1","y"),("inv_2","a"),("tg_2","in")],
      "mfb":[("inv_2","y"),("tg_1","in")],
      "si":[("tg_2","out"),("inv_3","a"),("tg_3","out")],
      "q":[("inv_3","y"),("inv_4","a")],
      "sfb":[("inv_4","y"),("tg_3","in")],
      "VDD":[(n,"vdd") for n in names],
      "GND":[(n,"gnd") for n in names],
    }
    # IO pins in the clear channel above the cell row (cells occupy y~26..96),
    # on metal2, track-aligned.
    io={
      "clk":("clk","INPUT",25,115),
      "d":("d","INPUT",65,115),
      "q":("q","OUTPUT",305,115),
    }
    die=(5,5,405,135)
    return {"place":place,"nets":nets,"io":io,"die":die}

DESIGNS={"dff":_dff()}
