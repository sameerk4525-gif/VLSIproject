#!/usr/bin/env python3
"""Plot an ngspice wrdata file (time,value column pairs) to a PNG using Pillow.
Usage: wrplot.py <datafile> <out.png> <title> label1 label2 ...
"""
import sys
from PIL import Image, ImageDraw, ImageFont

data, out, title = sys.argv[1], sys.argv[2], sys.argv[3]
labels = sys.argv[4:]

rows = []
with open(data) as f:
    for line in f:
        p = line.split()
        if not p:
            continue
        try:
            rows.append([float(x) for x in p])
        except ValueError:
            continue

ncol = len(rows[0])
npairs = ncol // 2
if not labels:
    labels = [f"v{i}" for i in range(npairs)]
labels = (labels + [f"v{i}" for i in range(npairs)])[:npairs]

# column layout: pair i -> time=2i, value=2i+1 ; time shared, use pair 0's time
t = [r[0] for r in rows]
series = [[r[2 * i + 1] for r in rows] for i in range(npairs)]

W, H = 1200, 700
ml, mr, mt, mb = 90, 220, 60, 70
pw, ph = W - ml - mr, H - mt - mb
img = Image.new("RGB", (W, H), "white")
d = ImageDraw.Draw(img)
try:
    fb = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 22)
    fn = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 15)
except Exception:
    fb = fn = ImageFont.load_default()

tmin, tmax = min(t), max(t)
ymin = min(min(s) for s in series)
ymax = max(max(s) for s in series)
pad = (ymax - ymin) * 0.08 or 0.1
ymin -= pad
ymax += pad

def X(v): return ml + (v - tmin) / (tmax - tmin) * pw
def Y(v): return mt + (1 - (v - ymin) / (ymax - ymin)) * ph

# axes + grid
d.rectangle([ml, mt, ml + pw, mt + ph], outline="#222", width=2)
for i in range(6):
    gx = ml + pw * i / 5
    d.line([gx, mt, gx, mt + ph], fill="#e5e5e5")
    tv = tmin + (tmax - tmin) * i / 5
    d.text((gx - 20, mt + ph + 8), f"{tv*1e9:.1f}ns", font=fn, fill="#333")
for i in range(6):
    gy = mt + ph * i / 5
    d.line([ml, gy, ml + pw, gy], fill="#e5e5e5")
    yv = ymax - (ymax - ymin) * i / 5
    d.text((ml - 70, gy - 8), f"{yv:.2f}", font=fn, fill="#333")

colors = ["#2563eb", "#dc2626", "#16a34a", "#d97706", "#9333ea",
          "#0891b2", "#be185d", "#4d7c0f", "#b45309", "#1e40af"]
for i, s in enumerate(series):
    c = colors[i % len(colors)]
    pts = [(X(t[j]), Y(s[j])) for j in range(len(t))]
    d.line(pts, fill=c, width=2)
    ly = mt + 10 + i * 26
    d.line([ml + pw + 20, ly, ml + pw + 50, ly], fill=c, width=4)
    d.text((ml + pw + 58, ly - 9), labels[i], font=fn, fill="#111")

d.text((ml, 18), title, font=fb, fill="#111")
d.text((ml + pw / 2 - 30, mt + ph + 36), "time", font=fn, fill="#333")
d.text((10, mt - 28), "V / A", font=fn, fill="#333")
img.save(out)
print("wrote", out, f"({npairs} traces, {len(t)} pts)")
