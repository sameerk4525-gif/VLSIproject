#!/usr/bin/env python3
"""Convert an X window dump (xwd) to PNG. Handles TrueColor 24/32-bpp."""
import sys, struct
import numpy as np
from PIL import Image

def xwd2png(xwd, png):
    d = open(xwd, "rb").read()
    H = struct.unpack(">25I", d[:100])
    if H[1] != 7:                       # version must be 7; else little-endian
        H = struct.unpack("<25I", d[:100])
        end = "<"
    else:
        end = ">"
    (hsz, ver, pfmt, depth, width, height, xoff, byte_order, bunit, bbo,
     bpad, bpp, bpl, vclass, rmask, gmask, bmask, bpr, cmap_ent, ncolors,
     ww, wh, wx, wy, wbw) = H
    off = hsz + ncolors * 12
    nbytes = bpl * height
    raw = np.frombuffer(d[off:off+nbytes], dtype=np.uint8).reshape(height, bpl)
    Bpp = bpp // 8
    raw = raw[:, :width*Bpp].reshape(height, width, Bpp)
    r32 = raw.astype(np.uint32)   # cast ALL bytes before shifting (avoid uint8 overflow)
    if Bpp == 4:
        if byte_order == 1:   # MSBFirst
            val = (r32[..., 0] << 24) | (r32[..., 1] << 16) | (r32[..., 2] << 8) | r32[..., 3]
        else:
            val = (r32[..., 3] << 24) | (r32[..., 2] << 16) | (r32[..., 1] << 8) | r32[..., 0]
    elif Bpp == 3:
        if byte_order == 1:
            val = (r32[..., 0] << 16) | (r32[..., 1] << 8) | r32[..., 2]
        else:
            val = (r32[..., 2] << 16) | (r32[..., 1] << 8) | r32[..., 0]
    else:
        raise SystemExit("unsupported bpp %d" % bpp)

    def chan(mask):
        if mask == 0:
            return np.zeros_like(val, dtype=np.uint8)
        shift = (mask & -mask).bit_length() - 1
        width_bits = bin(mask >> shift).count("1")
        c = (val & mask) >> shift
        if width_bits < 8:
            c = c << (8 - width_bits)
        elif width_bits > 8:
            c = c >> (width_bits - 8)
        return c.astype(np.uint8)

    img = np.dstack([chan(rmask), chan(gmask), chan(bmask)])
    Image.fromarray(img, "RGB").save(png)
    print("wrote", png, img.shape)

if __name__ == "__main__":
    xwd2png(sys.argv[1], sys.argv[2])
