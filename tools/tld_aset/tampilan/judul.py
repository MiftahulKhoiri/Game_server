#!/usr/bin/env python3
"""Gambar judul & ikon The Last Dragon 2: render adegan game (judul_adegan.gd) + gradasi sinematik + tulisan emas (Cinzel).
   python3 judul.py <render besar> <render kepala> <folder game> <mata x> <mata y>  (letak mata di ikon, 0..1)"""
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage as nd
A, B, G = sys.argv[1:4]; MX, MY = (float(v) for v in sys.argv[4:6]); F = G + "/assets/fonts/Cinzel.ttf"
R = np.array([[46, 24, 8], [120, 72, 22], [214, 158, 66], [250, 218, 140], [255, 248, 220]], float) / 255
def ramp(v): v = np.clip(v, 0, 1) * 4; i = np.minimum(v.astype(int), 3); f = (v - i)[..., None]; return R[i] * (1 - f) + R[i + 1] * f
def emas(a, teks, uk, x, y, jarak=0, tebal=9):
    """tulisan emas timbul berpusat di (x, y)"""
    H, W = a.shape[:2]; m = Image.new("L", (W, H)); d = ImageDraw.Draw(m); f = ImageFont.truetype(F, uk); L = sum(d.textlength(c, font=f) + jarak for c in teks) - jarak; px = x - L / 2
    for c in teks: d.text((px, y), c, font=f, fill=255, anchor="ls"); px += d.textlength(c, font=f) + jarak
    k = np.asarray(m, float) / 255; dt = nd.gaussian_filter(np.clip(nd.distance_transform_edt(k > .5) / tebal, 0, 1), 1.0); gy, gx = np.gradient(np.sqrt(np.clip(1 - (1 - dt) ** 2, 0, 1)) * tebal)
    yy = np.mgrid[0:H, 0:W][0]; v = np.clip((yy - (y - uk * .72)) / (uk * .72), 0, 1); l = .60 - .30 * v + .14 * np.exp(-((v - .42) / .06) ** 2) + (-gx * .35 - gy * .65) * .62
    pen = nd.gaussian_filter(k, uk * .20)[..., None]; a = a * (1 - np.clip(nd.gaussian_filter(k, uk * .07) * 2.2, 0, .82)[..., None]) + pen * np.array([.85, .36, .08]) * .42
    tepi = np.clip(nd.gaussian_filter(nd.binary_dilation(k > .5, iterations=max(2, uk // 40)).astype(float), 1), 0, 1)[..., None]; a = a * (1 - tepi) + np.array([.09, .035, .015]) * tepi; return a * (1 - k[..., None]) + ramp(l) * k[..., None]
def gradasi(im, vig=.62, pusat=(.5, .46)):
    a = np.asarray(im.convert("RGB"), float) / 255; l = a.mean(2, keepdims=True); a = l + (a - l) * 1.06; a = np.clip(a, 0, 1) ** 1.22
    a = a * (1 - l) * np.array([.84, .92, 1.16]) + a * l * np.array([1.18, 1.0, .82]); t = nd.gaussian_filter(np.clip(a - .62, 0, 1), (a.shape[0] / 45,) * 2 + (0,)); a = a + t * 1.1
    y, x = np.mgrid[0:a.shape[0], 0:a.shape[1]]; r = np.hypot((x / a.shape[1] - pusat[0]) / .62, (y / a.shape[0] - pusat[1]) / .66); return a * (1 - vig * np.clip(r - .45, 0, 1) ** 1.3)[..., None]
def simpan(a, w, h, f, **k): Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).resize((w, h), Image.LANCZOS).save(f, **k)
a = gradasi(Image.open(A)); H, W = a.shape[:2]; y = np.mgrid[0:H, 0:W][0] / H; a = a * (1 - .60 * np.clip((y - .66) / .3, 0, 1))[..., None]
a = emas(a, "THE LAST", 176, W * .655, H * .775, 26, 11); a = emas(a, "DRAGON", 330, W * .60, H * .945, 14, 18); a = emas(a, "2", 470, W * .905, H * .955, 0, 24)
simpan(a, 1672, 941, G + "/assets/ui/judul.jpg", quality=92)
ik = Image.open(B).convert('RGB'); q = ik.width; ik = ik.crop((int(q * .17), int(q * .10), int(q * .95), int(q * .88))).resize((q, q), Image.LANCZOS).point(lambda v: int(255 * (v / 255) ** .72)); m0 = np.asarray(ik, float) / 255; yy, xx = np.mgrid[0:q, 0:q]; dm = np.hypot(xx - MX * q, yy - MY * q)      # mata naga: putih datar -> nyala ungu
sel = np.clip((m0.min(2) - .50) / .2, 0, 1) * (dm < .036 * q); sel = nd.gaussian_filter(sel, 1.5)[..., None]; m0 = m0 * (1 - sel) + sel * (np.array([.62, .16, 1.]) * (1 - np.exp(-(dm / (.011 * q)) ** 2)[..., None] * .0) + np.array([.5, .7, 0]) * np.exp(-(dm / (.008 * q)) ** 2)[..., None])
m0 = m0 + np.exp(-(dm / (.030 * q)) ** 2)[..., None] * np.array([.42, .08, .85]) * .75; ik = Image.fromarray((np.clip(m0, 0, 1) * 255).astype(np.uint8)); b = gradasi(ik, .7); h = b.shape[0]; y, x = np.mgrid[0:h, 0:h] / h; b = b * (1 - .55 * np.clip((y - .62) / .35, 0, 1))[..., None]; b = emas(b, "2", 560, h * .27, h * .93, 0, 26)
d = np.maximum(abs(x - .5), abs(y - .5)); t = np.clip((d - .466) / .034, 0, 1); br = ramp(.25 + .6 * np.sin(np.pi * t)); mk = (d > .466)[..., None]; b = b * (1 - mk) + br * mk
simpan(b, 512, 512, G + "/assets/icon/last_dragon_512.png", optimize=True)
