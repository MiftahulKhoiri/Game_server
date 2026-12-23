"""Enam foto sisi kubus (tests/juragan_foto.gd mode panorama) -> panorama melingkar untuk latar ruang pamer.
Pakai: python3 panorama.py <folder foto> <keluaran.jpg>"""
import sys

import numpy as np
from PIL import Image

F, OUT = sys.argv[1:3]
S = {n: np.asarray(Image.open(f"{F}/pano_{n}.png").convert("RGB")).astype(float) for n in ("depan", "kanan", "belakang", "kiri", "atas", "bawah")}
W, H = 3072, 1536
v, u = np.mgrid[0:H, 0:W]
lon = (u + .5) / W * 2 * np.pi - np.pi          # 0 = -Z (tengah gambar), positif ke +X
lat = np.pi / 2 - (v + .5) / H * np.pi
d = np.stack([np.sin(lon) * np.cos(lat), np.sin(lat), -np.cos(lon) * np.cos(lat)], -1)
o = np.zeros((H, W, 3))
B = {"depan": ((0, 0, -1), (1, 0, 0), (0, 1, 0)), "belakang": ((0, 0, 1), (-1, 0, 0), (0, 1, 0)), "kanan": ((1, 0, 0), (0, 0, 1), (0, 1, 0)),
     "kiri": ((-1, 0, 0), (0, 0, -1), (0, 1, 0)), "atas": ((0, 1, 0), (1, 0, 0), (0, 0, 1)), "bawah": ((0, -1, 0), (1, 0, 0), (0, 0, -1))}
best = np.full((H, W), -1.0)
for n, (f, r, a) in B.items():
    z = d @ np.array(f, float)
    m = z > best
    best = np.where(m, z, best)
    N = S[n].shape[0]
    x = ((d @ np.array(r, float)) / np.maximum(z, 1e-6) * .5 + .5) * N - .5
    y = (.5 - (d @ np.array(a, float)) / np.maximum(z, 1e-6) * .5) * N - .5
    x, y = np.clip(x, 0, N - 1.001), np.clip(y, 0, N - 1.001)
    x0, y0 = x.astype(int), y.astype(int)
    fx, fy = (x - x0)[..., None], (y - y0)[..., None]
    g = S[n]
    x1, y1 = np.minimum(x0 + 1, N - 1), np.minimum(y0 + 1, N - 1)
    c = g[y0, x0] * (1 - fx) * (1 - fy) + g[y0, x1] * fx * (1 - fy) + g[y1, x0] * (1 - fx) * fy + g[y1, x1] * fx * fy
    o[m] = c[m]
o = 255 * (o / 255) ** .80 * np.array([1.10, 1.03, .92])      # sore yang hangat dan terang
Image.fromarray(o.clip(0, 255).astype("uint8")).save(OUT, quality=91)
print("PANORAMA", OUT)
