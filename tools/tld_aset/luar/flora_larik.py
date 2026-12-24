"""Susun larik flora (RGBA 1024, 4x4): kulit batang + kartu daun hasil kartu.py. Pakai: python3 flora_larik.py <bahan antara> <assets/bahan> <assets/alam>"""
import sys
import numpy as np
from PIL import Image, ImageFilter
B, BHN, ALM = sys.argv[1:4]
N = 1024
def k(n): return Image.open(f"{B}/kartu/{n}.png").convert("RGBA")
def warna(im, mul, sat=1.0):
    a = np.asarray(im).astype(float); l = (a[..., :3] @ [.3, .59, .11])[..., None]
    a[..., :3] = (l + (a[..., :3] - l) * sat) * np.array(mul); return Image.fromarray(a.clip(0, 255).astype("uint8"), "RGBA")
def isi(im): return im.crop(im.getbbox())
def tumpuk(daftar):
    """rumpun padat: beberapa kartu diputar & digeser, yang di bawah lebih gelap"""
    W = Image.new("RGBA", (N, N))
    for im, sudut, sk, dx, dy, g in daftar:
        s = int(N * sk); q = warna(im, (g, g, g)).resize((s, s), Image.LANCZOS).rotate(sudut, Image.BICUBIC)
        L = Image.new("RGBA", (N, N)); L.paste(q, (int((N - s) / 2 + dx * N), int((N - s) / 2 + dy * N))); W.alpha_composite(L)
    # pudarkan alfa di tepi lingkar supaya tidak terpotong lurus
    return W
def kabur(x, r, ax):
    c = np.cumsum(np.concatenate([np.zeros_like(np.take(x, [0], ax)), np.concatenate([np.take(x, [0] * r, ax) * 0, x, np.take(x, [0] * r, ax) * 0], ax)], ax), ax, dtype="float64")
    n = x.shape[ax]; return (np.take(c, range(2 * r, n + 2 * r), ax) - np.take(c, range(0, n), ax)) / (2 * r)
def bleed(im):
    a = np.asarray(im).astype(float); al = a[..., 3:] / 255; acc = a[..., :3] * al; wt = al.copy(); out = a[..., :3].copy(); sudah = al[..., 0] > .5
    for r in (3, 9, 27, 80):
        f = lambda x: kabur(kabur(x, r, 0), r, 1)
        bw = f(wt[..., 0]); m = (~sudah) & (bw > .01)
        for i in range(3): out[..., i][m] = (f(acc[..., i]) / np.maximum(bw, 1e-4))[m]
        sudah |= m
    out[~sudah] = a[..., :3][a[..., 3] > 128].mean(0)
    return np.concatenate([out, a[..., 3:]], -1).clip(0, 255).astype("uint8")
def kulit(n): return np.dstack([np.asarray(Image.open(f"{BHN}/{n}_d.jpg").convert("RGB")), np.full((N, N), 255, "uint8")])
a, b, c = k("ek_a"), k("ek_b"), k("ek_c"); r, bi = k("rimbun"), k("birch")
F = Image.FLIP_LEFT_RIGHT
H = (1.25, 1.25, 1.12)
ek = tumpuk([(b, 40, .85, 0, .02, .62), (a.transpose(F), 0, .8, .10, -.06, .75), (a, 200, .72, .02, .12, .85), (c, 20, .72, -.1, -.1, 1.0), (b, 150, .6, .12, .05, 1.05), (c, 120, .5, -.12, .14, 1.05)])
ek2 = tumpuk([(b, 250, .9, 0, 0, .62), (a, 90, .8, -.05, .05, .78), (b.transpose(F), 20, .72, .08, -.1, .92), (c, 300, .62, -.12, .08, 1.05), (a, 330, .5, .14, .12, 1.0)])
rim = tumpuk([(r, 0, .9, .03, .02, .7), (r.transpose(F), 60, .8, .02, .05, .85), (r, 200, .7, -.05, -.06, 1.0), (r, 110, .55, .12, .08, 1.08)])
bir = tumpuk([(bi, 0, .92, 0, 0, .8), (bi.transpose(F), 90, .8, .03, .04, 1.0), (bi, 200, .6, .05, .0, 1.15)])
def alas(im, w=N, h=N, tepi=2):
    """isi kartu berdiri: potong ke isinya, rentang penuh, pangkal di tepi bawah"""
    return isi(im).resize((w, h), Image.LANCZOS)
def bagi(*q):
    W = Image.new("RGBA", (N, N))
    for im, x, y, w, h in q: W.paste(im.resize((w - 12, h - 8), Image.LANCZOS), (x + 6, y + 8))
    return W
R, RT = warna(isi(k("rumput")), (1.25, 1.32, 1.05), .85), warna(isi(k("rumput_tinggi")), (1.25, 1.32, 1.05), .85)
rumput = bagi((RT, 0, 0, N, 560), (R, 0, 560, N, 464))
bunga = bagi((isi(k("bunga_kuning")), 0, 0, 512, 512), (isi(k("bunga_ungu")), 512, 0, 512, 512), (isi(k("semanggi")), 0, 512, 512, 512), (isi(k("jelatang")), 512, 512, 512, 512))
semak = tumpuk([(b, 0, .95, 0, .02, .6), (c, 0, .9, -.05, .05, .8), (a, 30, .8, .05, .08, .9), (c, 180, .7, .1, -.02, 1.05), (b, 100, .6, -.12, .1, 1.05)])
g = np.asarray(RT).astype(float); l = g[..., :3].mean(-1, keepdims=True); g[..., :3] = l * np.array([2.3, 1.75, .85]); gandum = Image.fromarray(g.clip(0, 255).astype("uint8"), "RGBA").resize((N, N), Image.LANCZOS)
def berdiri(im):   # jaga nisbah, pangkal di bawah tengah
    im = isi(im); s = min(N / im.width, N / im.height); im = im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS); W = Image.new("RGBA", (N, N)); W.paste(im, ((N - im.width) // 2, N - im.height)); return W
P = (1.2, 1.2, 1.1)
L = [kulit("kulit_ek"), kulit("kulit_pinus"), kulit("kulit_birch"), bleed(warna(ek, H, .9)), bleed(warna(ek2, H, .9)), bleed(warna(rim, (1.35, 1.35, 1.2), .95)), bleed(warna(bir, (1.5, 1.45, .95), .9)),
     bleed(warna(berdiri(k("cemara")), (1.15, 1.2, 1.1), .9)), bleed(warna(berdiri(k("cemara_b")), (1.15, 1.2, 1.1), .9)), bleed(warna(berdiri(k("pinus")), (1.35, 1.4, 1.2), .95)),
     bleed(warna(berdiri(k("pakis")), P, .9)), bleed(warna(berdiri(k("pakis_b")), P, .9)), bleed(rumput), bleed(warna(bunga, P, .95)), bleed(warna(semak, H, .85)), bleed(gandum)]
W = np.zeros((4 * N, 4 * N, 4), "uint8")
for i, q in enumerate(L): W[(i // 4) * N:(i // 4 + 1) * N, (i % 4) * N:(i % 4 + 1) * N] = q
im = Image.fromarray(W, "RGBA"); im.save(f"{ALM}/flora.webp", quality=93, method=4, exact=True)
p = Image.new("RGB", im.size, (120, 130, 140)); p.paste(im, (0, 0), im); p.resize((1400, 1400)).save("/tmp/kartu/flora.jpg")
