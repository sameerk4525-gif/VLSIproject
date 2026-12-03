#!/usr/bin/env python3
# Decode an XWD screen dump (magic window, TrueColor 32bpp) to a cropped PNG.
import struct, sys, numpy as np
from PIL import Image
def decode(xwd, png, crop_bg=True):
    d=open(xwd,'rb').read()
    H=struct.unpack('>25I', d[:100])
    hdr,depth,w,h,bpp,bpl,ncolors=H[0],H[3],H[4],H[5],H[11],H[12],H[19]
    off=hdr + ncolors*12
    rows=np.frombuffer(d[off:off+h*bpl],dtype=np.uint8).reshape(h,bpl)
    px=rows[:,:w*4].reshape(h,w,4)          # memory order B,G,R,X (LSBFirst, R mask 0xff0000)
    rgb=np.dstack([px[:,:,2],px[:,:,1],px[:,:,0]])
    if crop_bg:
        # crop away the uniform background border (colour of the top-left corner)
        bg=rgb[0,0].astype(int)
        mask=(np.abs(rgb.astype(int)-bg).sum(2)>30)
        if mask.any():
            ys,xs=np.where(mask); m=12
            y0,y1=max(0,ys.min()-m),min(h,ys.max()+m); x0,x1=max(0,xs.min()-m),min(w,xs.max()+m)
            rgb=rgb[y0:y1,x0:x1]
    Image.fromarray(rgb,'RGB').save(png)
    print("wrote",png,rgb.shape[1],"x",rgb.shape[0])
if __name__=="__main__": decode(sys.argv[1],sys.argv[2])
