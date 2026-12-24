#!/usr/bin/env python3
"""Gambar antarmuka The Last Dragon 3.0.0 (logam tempa gelap, emas tua, perkamen), semuanya dihitung sendiri (numpy/PIL).
   python3 ui.py <folder assets/ui>  ->  *.png, ikon/*.png, latar.jpg"""
import sys, os, math
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
OUT = sys.argv[1]; os.makedirs(OUT + "/ikon", exist_ok=True)
R = np.random.default_rng(7)
EMAS = np.array([[58, 36, 12], [122, 82, 32], [196, 150, 70], [240, 208, 136], [255, 243, 206]], float) / 255   # gelap -> kilau

def derau(h, w, sk, ben=1):
    r = np.random.default_rng(ben); o = np.zeros((h, w)); a = 1.0; t = 0
    for k in range(4):
        n = nd.zoom(r.random((max(2, int(h / sk) + 2), max(2, int(w / sk) + 2))), (h / (int(h / sk) + 1), w / (int(w / sk) + 1)), order=3)[:h, :w]
        n = np.pad(n, ((0, h - n.shape[0]), (0, w - n.shape[1])), mode="edge"); o += n * a; t += a; a *= 0.55; sk = max(1.5, sk / 2.1)
    return o / t
def ramp(v, r=EMAS):
    v = np.clip(v, 0, 1) * (len(r) - 1); i = np.minimum(v.astype(int), len(r) - 2); f = (v - i)[..., None]
    return r[i] * (1 - f) + r[i + 1] * f
def simpan(rgb, a, nama, skala=1):
    im = Image.fromarray((np.clip(np.dstack([rgb, a]), 0, 1) * 255).astype(np.uint8), "RGBA")
    if skala != 1: im = im.resize((im.width // skala, im.height // skala), Image.LANCZOS)
    im.save(f"{OUT}/{nama}.png", optimize=True)
def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def grid(w, h): return np.meshgrid(np.arange(w) + .5, np.arange(h) + .5)
def sd_potong(x, y, x0, y0, x1, y1, c):
    """jarak bertanda ke persegi dengan sudut cekung (lingkaran jari c digigit di tiap sudut); negatif = di dalam"""
    d = np.maximum(np.maximum(x0 - x, x - x1), np.maximum(y0 - y, y - y1))
    if c > 0:
        for cx, cy in ((x0, y0), (x1, y0), (x0, y1), (x1, y1)): d = np.maximum(d, c - np.hypot(x - cx, y - cy))
    return d
def sd_serong(x, y, x0, y0, x1, y1, c):
    d = np.maximum(np.maximum(x0 - x, x - x1), np.maximum(y0 - y, y - y1)); cx, cy = (x0 + x1) / 2, (y0 + y1) / 2; hx, hy = (x1 - x0) / 2, (y1 - y0) / 2
    return np.maximum(d, (np.abs(x - cx) - hx + np.abs(y - cy) - hy + c) / math.sqrt(2))
def cahaya(tinggi, k=1.0):
    gy, gx = np.gradient(tinggi); return np.clip(0.5 + (-gx * 0.55 - gy * 0.95) * k, 0, 1)
def bingkai(d, lebar, w, h, ben=3):
    """bilah emas berpenampang bulat di -lebar..0; kembalikan rgb, alfa"""
    t = np.clip(-d / lebar, 0, 1); tg = np.sqrt(np.clip(1 - (2 * t - 1) ** 2, 0, 1)) * lebar * 0.5
    l = cahaya(tg, 0.9) * 0.82 + (derau(h, w, 9, ben) - 0.5) * 0.34 + 0.03
    return ramp(l), smooth(0.8, -0.8, d) * smooth(-lebar - 0.8, -lebar + 0.8, d)
def tumpuk(dst, da, src, sa):
    a = sa + da * (1 - sa); r = (src * sa[..., None] + dst * (da * (1 - sa))[..., None]) / np.maximum(a, 1e-5)[..., None]; return r, a

def panel(nama, n, gigit, tebal, isi, alfa, kedua=True, bayang=10, sudut=True):
    x, y = grid(n, n); m = bayang; d = sd_potong(x, y, m, m, n - m, n - m, gigit)
    rgb = np.zeros((n, n, 3)); a = smooth(bayang, -2, np.maximum(d, 0) + 0.0) * 0.55 * (d > -2)       # bayangan luar
    a = np.where(d > 0, 0.6 * np.clip(1 - d / bayang, 0, 1) ** 2, 0.6)
    tek = derau(n, n, 26, 5); hal = derau(n, n, 3.0, 6)
    dal = np.clip(-d / (n * 0.30), 0, 1)
    c = np.array(isi) / 255; bg = c[None, None] * (0.62 + 0.55 * dal[..., None]) * (0.80 + 0.28 * tek + 0.14 * hal)[..., None]
    rgb, a = tumpuk(rgb, a, bg, smooth(0.8, -0.8, d) * alfa)
    g, ga = bingkai(d, tebal, n, n); rgb, a = tumpuk(rgb, a, np.zeros((n, n, 3)), smooth(-tebal - 5, -tebal, d) * smooth(0, -1, d) * 0.65)
    rgb, a = tumpuk(rgb, a, g, ga)
    if kedua:
        d2 = d + tebal + 5; g, ga = bingkai(d2, 1.6, n, n, 8); rgb, a = tumpuk(rgb, a, g * 0.78, ga * 0.8)
    if sudut:
        for sx in (0, 1):
            for sy in (0, 1):
                cx = m + gigit * 0.36 if not sx else n - m - gigit * 0.36; cy = m + gigit * 0.36 if not sy else n - m - gigit * 0.36
                r = gigit * 0.40; q = r - np.hypot(x - cx, y - cy); tg = np.sqrt(np.clip(r * r - (r - np.maximum(q, 0)) ** 2, 0, None))
                l = cahaya(tg, 0.75) * 0.9; rgb, a = tumpuk(rgb, a, np.zeros((n, n, 3)), smooth(-3, 1, q) * 0.7); rgb, a = tumpuk(rgb, a, ramp(l), smooth(-.7, .7, q))
    simpan(rgb, a, nama)

def tombol(nama, isi, emas=1.0, tekan=False, w=160, h=96):
    s = 1; x, y = grid(w, h); m = 5; d = sd_serong(x, y, m, m, w - m, h - m - 2, 13)
    a = np.where(d > 0, 0.55 * np.clip(1 - np.hypot(np.maximum(d, 0), 0) / 5, 0, 1) ** 2, 0.55); rgb = np.zeros((h, w, 3))
    v = (y - m) / (h - 2 * m); c = np.array(isi) / 255
    g = (1.32 - 0.62 * v) if not tekan else (0.74 + 0.42 * v)
    sik = nd.gaussian_filter1d(np.random.default_rng(4).random((h, w)), 14, axis=1); sik = (sik - sik.mean()) / sik.std()
    bg = c[None, None] * (g * (1 + 0.045 * sik))[..., None] * (0.86 + 0.28 * derau(h, w, 22, 9))[..., None]
    bg += (np.exp(-((v - 0.10) / 0.05) ** 2) * (0.07 if not tekan else 0.0))[..., None]
    rgb, a = tumpuk(rgb, a, bg, smooth(.8, -.8, d))
    rgb, a = tumpuk(rgb, a, np.zeros((h, w, 3)), smooth(-9, -3, d) * smooth(0, -1, d) * 0.5)
    ge, ga = bingkai(d, 3.4, w, h, 11); rgb, a = tumpuk(rgb, a, ge * emas if emas <= 1 else np.clip(ge * emas, 0, 1), ga)
    simpan(rgb, a, nama)

def cakram(nama, n, isi, tebal, tekan=False, gerigi=0, alfa=0.86):
    S = 2; N = n * S; x, y = grid(N, N); c = N / 2; r = np.hypot(x - c, y - c); an = np.arctan2(y - c, x - c); Ra = c - 8 * S
    d = r - Ra; rgb = np.zeros((N, N, 3)); a = np.where(d > 0, 0.5 * np.clip(1 - d / (8 * S), 0, 1) ** 2, 0.0)
    q = np.clip(r / Ra, 0, 1); ci = np.array(isi) / 255; li = 1.15 - 0.55 * (y - c) / Ra * (1 if not tekan else -0.7)
    bg = ci[None, None] * (li * (1.12 - 0.5 * q ** 3) * (0.84 + 0.3 * derau(N, N, 60, 12)))[..., None]
    kil = np.exp(-(((x - c) / (Ra * .62)) ** 2 + ((y - c + Ra * .52) / (Ra * .30)) ** 2) * 1.6) * (0.10 if not tekan else 0.03); bg += kil[..., None]
    rgb, a = tumpuk(rgb, a, bg, smooth(.8, -.8, d) * alfa)
    rgb, a = tumpuk(rgb, a, np.zeros((N, N, 3)), smooth(-(tebal + 9) * S, -tebal * S, d) * smooth(0, -1, d) * 0.6)
    g, ga = bingkai(d, tebal * S, N, N, 14)
    if gerigi: g = g * (1 - 0.42 * smooth(0.55, 0.85, np.cos(an * gerigi))[..., None])          # ukiran takik di cincin
    rgb, a = tumpuk(rgb, a, g, ga); g2, ga2 = bingkai(d + (tebal + 5) * S, 1.3 * S, N, N, 15); rgb, a = tumpuk(rgb, a, g2 * .8, ga2 * .7)
    simpan(rgb, a, nama, S)

def joystik():
    n = 256; S = 2; N = n * S; x, y = grid(N, N); c = N / 2; r = np.hypot(x - c, y - c); Ra = c - 6 * S; d = r - Ra
    rgb = np.zeros((N, N, 3)); a = smooth(.8, -.8, d) * (0.20 + 0.34 * smooth(0.45, 1.0, r / Ra))
    g, ga = bingkai(d, 5 * S, N, N, 21); an = np.arctan2(y - c, x - c); g = g * (1 - 0.35 * smooth(0.6, 0.9, np.cos(an * 48))[..., None])
    rgb, a = tumpuk(rgb, a, g, ga * .92); g, ga = bingkai(d + 11 * S, 1.3 * S, N, N, 22); rgb, a = tumpuk(rgb, a, g, ga * .55)
    for k in range(4):                                                              # empat mata panah
        t = k * math.pi / 2; u = (x - c) * math.cos(t) + (y - c) * math.sin(t); v = -(x - c) * math.sin(t) + (y - c) * math.cos(t)
        dd = np.maximum(np.abs(v) * .82 + (u - Ra * .82) * .57, -(u - Ra * .70)); l = cahaya(np.clip(-dd, 0, 5 * S), .8)
        rgb, a = tumpuk(rgb, a, ramp(l * .9), smooth(1, -1, dd) * .85)
    simpan(rgb, a, "joy_dasar", S)

def bar():
    w, h = 96, 40; x, y = grid(w, h); d = sd_serong(x, y, 3, 3, w - 3, h - 3, 11); rgb = np.zeros((h, w, 3)); a = np.where(d > 0, .5 * np.clip(1 - d / 3, 0, 1), .0)
    rgb, a = tumpuk(rgb, a, np.ones((h, w, 3)) * np.array([.045, .038, .034]) * (0.6 + 1.2 * (y / h))[..., None], smooth(.7, -.7, d) * .9)
    g, ga = bingkai(d, 3.0, w, h, 31); rgb, a = tumpuk(rgb, a, g, ga); simpan(rgb, a, "bar_bingkai")
    w, h = 64, 32; x, y = grid(w, h); d = sd_serong(x, y, 0, 0, w, h, 8); v = y / h
    l = 0.55 + 0.40 * np.exp(-((v - .28) / .20) ** 2) - 0.30 * smooth(.55, 1, v) + .10 * np.exp(-((v - .92) / .06) ** 2)
    simpan(np.repeat(np.clip(l, 0, 1)[..., None], 3, 2), smooth(.6, -.6, d), "bar_isi")

def perkamen():
    n = 288; x, y = grid(n, n); t = derau(n, n, 60, 41); t2 = derau(n, n, 7, 42); s = derau(n, n, 24, 43); m = 12
    d = np.maximum(np.maximum(m - x, x - n + m), np.maximum(m - y, y - n + m)) + (derau(n, n, 16, 44) - .5) * 13 + (derau(n, n, 5, 45) - .5) * 5
    c0 = np.array([216, 193, 150]) / 255.; c1 = np.array([176, 143, 95]) / 255.; k = np.clip((t - .30) * 1.5, 0, 1)[..., None]
    b = (c0 * k + c1 * (1 - k)) * (0.90 + .18 * t2)[..., None]; b *= (1 - .16 * smooth(.56, .74, s))[..., None]
    te = smooth(-34, -2, d)[..., None]; b = b * (1 - te * .62) + np.array([62, 34, 14]) / 255. * te * .62
    simpan_a = np.where(d > 0, .5 * np.clip(1 - d / 9, 0, 1) ** 2, 1.0); al = smooth(1, -1, d); rgb, a = tumpuk(np.zeros((n, n, 3)), np.where(d > 0, simpan_a, .5), b, al)
    simpan(rgb, a, "perkamen")

def kecil():
    # kepala penggeser (permata merah berbingkai emas), saklar, garis hias
    S = 4; n = 44 * S; x, y = grid(n, n); c = n / 2; r = np.hypot(x - c, y - c); d = r - 19 * S; rgb = np.zeros((n, n, 3)); a = np.where(d > 0, .5 * np.clip(1 - d / (3 * S), 0, 1), 0)
    l = np.sqrt(np.clip(1 - (r / (14 * S)) ** 2, 0, 1)); bb = np.array([.50, .05, .05]) * (0.35 + 1.1 * l[..., None]); bb += np.exp(-(((x - c + 4 * S) / (4 * S)) ** 2 + ((y - c + 6 * S) / (3 * S)) ** 2))[..., None] * .55
    rgb, a = tumpuk(rgb, a, bb, smooth(1, -1, d)); g, ga = bingkai(d, 5 * S, n, n, 51); rgb, a = tumpuk(rgb, a, g, ga); simpan(rgb, a, "geser", S)
    for nama, on in (("saklar_ya", 1), ("saklar_tidak", 0)):
        w, h = 84 * S, 46 * S; x, y = grid(w, h); cx = np.clip(x, 21 * S, w - 21 * S); r = np.hypot(x - cx, y - h / 2); d = r - 18 * S
        rgb = np.zeros((h, w, 3)); a = np.where(d > 0, .45 * np.clip(1 - d / (3 * S), 0, 1), 0); ci = np.array([.34, .22, .07]) if on else np.array([.075, .066, .062])
        rgb, a = tumpuk(rgb, a, ci[None, None] * (0.65 + .6 * (y / h))[..., None] * (1.6 if on else 1), smooth(1, -1, d)); g, ga = bingkai(d, 2.6 * S, w, h, 52); rgb, a = tumpuk(rgb, a, g * (1 if on else .55), ga)
        px = (w - 22 * S) if on else 22 * S; r = np.hypot(x - px, y - h / 2); q = 13 * S; tg = np.sqrt(np.clip(q * q - r * r, 0, None)); l = cahaya(tg, .55)
        rgb, a = tumpuk(rgb, a, ramp(l) if on else ramp(l) * np.array([.62, .64, .70]), smooth(1, -1, r - q)); simpan(rgb, a, nama, S)
    S = 3; w, h = 420 * S, 20 * S; x, y = grid(w, h); u = np.abs(x - w / 2) / (w / 2); d = np.abs(y - h / 2) - (1 - u) ** .7 * 1.3 * S; rgb = ramp(np.full((h, w), .62) - .3 * (y - h / 2) / (2 * S)); a = smooth(1, -1, d) * smooth(1, .8, u)
    for px, q in ((0, 7), (-17, 4), (17, 4)):
        dd = np.abs(x - w / 2 - px * S) + np.abs(y - h / 2) - q * S; l = cahaya(np.clip(-dd, 0, q * S) * .8, .8); rgb, a = tumpuk(rgb, a, ramp(l), smooth(1, -1, dd))
    simpan(rgb, a, "hiasan", S)

# ------------------------------------------------------------------ ikon timbul emas (128) dari bentuk hitam-putih
def cetak(nama, gambar, rona=None, n=128):
    S = 6; im = Image.new("L", (n * S, n * S), 0); dr = ImageDraw.Draw(im); f = n * S / 100.0
    def P(*p): return [(a * f, b * f) for a, b in p]
    gambar(dr, P, f); m = np.asarray(im, float) / 255; m = nd.gaussian_filter(m, S * .45); dt = nd.distance_transform_edt(m > .5)
    b = 5.2 * S; tg = np.sqrt(np.clip(1 - (1 - np.clip(dt / b, 0, 1)) ** 2, 0, 1)) * b; tg = nd.gaussian_filter(tg, S * .7)
    l = cahaya(tg, .62) * .95 + (derau(n * S, n * S, 60, 61) - .5) * .20 + .02
    if rona is None: c = ramp(l)
    else:
        w = np.array(rona, float) / 255; c = ramp(l, np.array([w * .16, w * .45, w, w * .5 + .5, np.ones(3)]))
    rgb = np.zeros(c.shape); a = np.clip(nd.gaussian_filter((nd.shift(m, (2 * S, 0)) > .3).astype(float), 1.6 * S) * .75 + nd.gaussian_filter((nd.binary_dilation(m > .5, iterations=int(1.3 * S))).astype(float), S * .5), 0, .85)
    rgb, a = tumpuk(rgb, a, c, m); im = Image.fromarray((np.clip(np.dstack([rgb, a]), 0, 1) * 255).astype(np.uint8), "RGBA").resize((n, n), Image.LANCZOS); im.save(f"{OUT}/ikon/{nama}.png", optimize=True)
def putar(p, sud, c=(50, 50)):
    s, k = math.sin(math.radians(sud)), math.cos(math.radians(sud)); return [((x - c[0]) * k - (y - c[1]) * s + c[0], (x - c[0]) * s + (y - c[1]) * k + c[1]) for x, y in p]
def lingk(P, dr, x, y, r, v=255): dr.ellipse(P((x - r, y - r), (x + r, y + r)), fill=v)
def busur(cx, cy, r0, r1, a0, a1, k=40):
    o = [(cx + r1 * math.cos(math.radians(a0 + (a1 - a0) * i / k)), cy + r1 * math.sin(math.radians(a0 + (a1 - a0) * i / k))) for i in range(k + 1)]
    return o + [(cx + r0 * math.cos(math.radians(a1 + (a0 - a1) * i / k)), cy + r0 * math.sin(math.radians(a1 + (a0 - a1) * i / k))) for i in range(k + 1)]
def bez(*p, k=24):
    o = []
    for i in range(k + 1):
        t = i / k; q = [np.array(z, float) for z in p]
        while len(q) > 1: q = [q[j] * (1 - t) + q[j + 1] * t for j in range(len(q) - 1)]
        o.append(tuple(q[0]))
    return o
I = {}
def ikon(f): I[f.__name__] = f; return f
def pedang(dr, P, sud, c=(50, 50)):
    for p in ([(46, 6 + 8), (50, 4), (54, 14), (55, 64), (45, 64)], [(30, 63), (70, 63), (73, 69), (27, 69)], [(46.5, 69), (53.5, 69), (53, 86), (47, 86)]): dr.polygon(P(*putar(p, sud, c)), fill=255)
    q = putar([(50, 90)], sud, c)[0]; lingk(P, dr, q[0], q[1], 5.5); g = putar([(49.2, 16), (50.8, 16), (50.8, 60), (49.2, 60)], sud, c); dr.polygon(P(*g), fill=0)
@ikon
def tangan(dr, P, f):
    pedang(dr, P, 40); dr.polygon(P(*(bez((8, 60), (14, 20), (52, 8)) + bez((52, 8), (24, 26), (8, 60)))), fill=255)
@ikon
def kaki(dr, P, f):
    dr.polygon(P(*([(28, 10), (58, 10), (56, 34)] + bez((56, 34), (56, 56), (72, 62), (92, 66), (92, 80)) + [(92, 84), (24, 84)] + bez((24, 84), (22, 66), (30, 48), (28, 10)))), fill=255)
    dr.polygon(P((24, 87), (93, 87), (93, 93), (52, 93), (50, 90), (44, 90), (43, 95), (24, 95)), fill=255); dr.polygon(P((24, 18), (62, 18), (62, 22.5), (24, 22.5)), fill=0)
    dr.polygon(P((27, 60), (62, 52), (63, 56), (27, 64.5)), fill=0); dr.polygon(P((6, 74), (22, 70), (22, 76)), fill=255)
@ikon
def perisai(dr, P, f):
    dr.polygon(P(*(bez((12, 14), (32, 18), (50, 6)) + bez((50, 6), (68, 18), (88, 14)) + bez((88, 14), (92, 66), (50, 96)) + bez((50, 96), (8, 66), (12, 14)))), fill=255)
    dr.polygon(P(*(bez((19, 21), (34, 23), (50, 14)) + bez((50, 14), (66, 23), (81, 21)) + bez((81, 21), (83, 62), (50, 87)) + bez((50, 87), (17, 62), (19, 21)))), fill=0)
    dr.polygon(P(*(bez((24, 26), (36, 27), (50, 20)) + bez((50, 20), (64, 27), (76, 26)) + bez((76, 26), (77, 59), (50, 80)) + bez((50, 80), (23, 59), (24, 26)))), fill=255)
    dr.polygon(P((47, 18), (53, 18), (53, 84), (47, 84)), fill=0); dr.polygon(P((20, 42), (80, 42), (80, 48), (20, 48)), fill=0)
@ikon
def boost(dr, P, f):
    dr.polygon(P(*(bez((50, 4), (56, 24), (84, 36), (82, 66)) + bez((82, 66), (78, 94), (50, 96)) + bez((50, 96), (20, 94), (18, 66)) + bez((18, 66), (18, 50), (32, 42), (30, 26)) + bez((30, 26), (40, 32), (42, 44)) + bez((42, 44), (54, 28), (50, 4)))), fill=255)
    dr.polygon(P(*(bez((52, 48), (54, 60), (68, 64), (64, 78)) + bez((64, 78), (60, 89), (50, 89)) + bez((50, 89), (38, 88), (37, 76)) + bez((37, 76), (38, 66), (52, 62), (52, 48)))), fill=0)
@ikon
def lompat(dr, P, f):
    for k in range(3):
        a = 18 + k * 13; dr.polygon(P(*(bez((46, 40 + k * 12), (24, 38 + k * 9), (6 + k * 8, a)) + bez((6 + k * 8, a), (16 + k * 7, 52 + k * 8), (46, 51 + k * 12)))), fill=255); dr.polygon(P(*[(100 - x, y) for x, y in bez((46, 40 + k * 12), (24, 38 + k * 9), (6 + k * 8, a)) + bez((6 + k * 8, a), (16 + k * 7, 52 + k * 8), (46, 51 + k * 12))]), fill=255)
    dr.polygon(P((50, 6), (64, 26), (54.5, 26), (54.5, 90), (45.5, 90), (45.5, 26), (36, 26)), fill=255)
@ikon
def surya(dr, P, f):
    lingk(P, dr, 50, 50, 21)
    for k in range(12): dr.polygon(P(*putar([(45, 25), (50, 4 if k % 2 == 0 else 13), (55, 25)], k * 30)), fill=255)
@ikon
def bulan(dr, P, f):
    lingk(P, dr, 48, 50, 38); lingk(P, dr, 64, 40, 32, 0); dr.polygon(P((74, 26), (77, 36), (87, 39), (77, 42), (74, 52), (71, 42), (61, 39), (71, 36)), fill=255)
@ikon
def gua(dr, P, f):
    dr.polygon(P(*([(6, 90)] + bez((6, 90), (12, 40), (30, 30), (46, 8)) + bez((46, 8), (74, 24), (90, 50), (95, 90)))), fill=255); dr.polygon(P(*([(30, 90)] + bez((30, 90), (28, 48), (50, 44)) + bez((50, 44), (74, 48), (72, 90)))), fill=0)
    for a, b in ((38, 60), (50, 66), (61, 58)): dr.polygon(P((a - 4, 44), (a + 4, 44), (a, b)), fill=255)
@ikon
def koin(dr, P, f):
    lingk(P, dr, 50, 50, 42); lingk(P, dr, 50, 50, 34, 0); lingk(P, dr, 50, 50, 31); pts = bez((38, 70), (30, 40), (52, 28)) + bez((52, 28), (66, 34), (70, 48)) + [(58, 46)] + bez((58, 46), (44, 52), (56, 72)); dr.polygon(P(*pts), fill=0)
@ikon
def hati(dr, P, f): dr.polygon(P(*(bez((50, 92), (4, 58), (4, 14), (34, 10)) + bez((34, 10), (46, 10), (50, 24)) + bez((50, 24), (54, 10), (66, 10)) + bez((66, 10), (96, 14), (96, 58), (50, 92)))), fill=255)
@ikon
def tenaga(dr, P, f): dr.polygon(P((60, 4), (22, 54), (46, 54), (36, 96), (80, 40), (54, 40)), fill=255)
@ikon
def tas(dr, P, f):
    dr.polygon(P(*busur(50, 26, 13, 19, 180, 360)), fill=255); dr.rounded_rectangle(P((16, 26), (84, 92)), 14 * f, fill=255); dr.polygon(P((16, 56), (84, 56), (84, 60), (16, 60)), fill=0); dr.rounded_rectangle(P((42, 50), (58, 70)), 3 * f, fill=0); dr.rounded_rectangle(P((45, 53), (55, 67)), 2 * f, fill=255)
@ikon
def peta(dr, P, f):
    for k, q in enumerate(([(8, 20), (35, 10), (35, 80), (8, 90)], [(37, 10), (63, 20), (63, 90), (37, 80)], [(65, 20), (92, 10), (92, 80), (65, 90)])): dr.polygon(P(*q), fill=255)
    for a, b in ((18, 66), (26, 58), (44, 52), (54, 46), (72, 40)): lingk(P, dr, a, b, 3, 0)
    dr.line(P((76, 24), (86, 34)), fill=0, width=int(3.4 * f)); dr.line(P((86, 22), (76, 36)), fill=0, width=int(3.4 * f))
@ikon
def kabar(dr, P, f):
    dr.rectangle(P((24, 16), (76, 84)), fill=255); lingk(P, dr, 24, 23, 9); lingk(P, dr, 76, 77, 9); dr.rounded_rectangle(P((14, 78), (72, 90)), 6 * f, fill=255); dr.rounded_rectangle(P((28, 10), (86, 22)), 6 * f, fill=255)
    for y in (34, 46, 58): dr.rectangle(P((34, y), (66 - (y == 58) * 14, y + 4)), fill=0)
@ikon
def atribut(dr, P, f):
    dr.polygon(P(*[(50 + (44 if k % 2 == 0 else 18) * math.sin(k * math.pi / 5), 53 - (44 if k % 2 == 0 else 18) * math.cos(k * math.pi / 5)) for k in range(10)]), fill=255)
@ikon
def dagang(dr, P, f):
    dr.rectangle(P((47, 12), (53, 84)), fill=255); dr.rounded_rectangle(P((30, 84), (70, 92)), 3 * f, fill=255); dr.polygon(P((10, 24), (50, 18), (90, 24), (90, 29), (50, 24), (10, 29)), fill=255); lingk(P, dr, 50, 12, 6)
    for c in (18, 82): dr.polygon(P(*busur(c, 58, 0, 17, 0, 180)), fill=255); dr.line(P((c, 27), (c - 15, 58)), fill=255, width=int(2.4 * f)); dr.line(P((c, 27), (c + 15, 58)), fill=255, width=int(2.4 * f))
@ikon
def profil(dr, P, f):
    dr.polygon(P(*(bez((22, 50), (18, 8), (50, 6)) + bez((50, 6), (82, 8), (78, 50)) + [(74, 82), (56, 94), (56, 56), (70, 50), (68, 42), (32, 42), (30, 50), (44, 56), (44, 94), (26, 82)])), fill=255); dr.rectangle(P((48.5, 8), (51.5, 40)), fill=0)
@ikon
def karakter(dr, P, f):
    lingk(P, dr, 50, 28, 19); dr.polygon(P(*([(12, 92)] + bez((12, 92), (12, 56), (40, 54)) + [(50, 64), (60, 54)] + bez((60, 54), (88, 56), (88, 92)))), fill=255)
@ikon
def setelan(dr, P, f):
    lingk(P, dr, 50, 50, 32)
    for k in range(8): dr.polygon(P(*putar([(42, 22), (44, 6), (56, 6), (58, 22)], k * 45)), fill=255)
    lingk(P, dr, 50, 50, 14, 0)
@ikon
def rumah(dr, P, f):
    dr.polygon(P((4, 50), (50, 10), (96, 50), (88, 57), (50, 24), (12, 57)), fill=255); dr.polygon(P((20, 56), (50, 30), (80, 56), (80, 92), (59, 92), (59, 64), (41, 64), (41, 92), (20, 92)), fill=255); dr.rectangle(P((70, 14), (80, 32)), fill=255)
@ikon
def keluar(dr, P, f):
    dr.polygon(P(*([(14, 94), (14, 40)] + bez((14, 40), (16, 10), (42, 8)) + bez((42, 8), (58, 9), (64, 26)) + [(64, 34), (55, 34)] + bez((55, 34), (52, 18), (40, 18)) + bez((40, 18), (24, 20), (24, 42)) + [(24, 84), (55, 84), (55, 74), (64, 74), (64, 94)])), fill=255); dr.polygon(P((38, 48), (72, 48), (72, 34), (96, 54), (72, 74), (72, 60), (38, 60)), fill=255)
@ikon
def lanjut(dr, P, f): dr.polygon(P((24, 10), (86, 50), (24, 90), (34, 50)), fill=255)
@ikon
def kembali(dr, P, f): dr.polygon(P((48, 14), (48, 34), (90, 34), (90, 66), (48, 66), (48, 86), (8, 50)), fill=255)
@ikon
def tujuan(dr, P, f):
    dr.polygon(P(*(bez((50, 96), (14, 56), (14, 36)) + busur(50, 38, 0, 36, 180, 360)[:41] + bez((86, 36), (86, 56), (50, 96)))), fill=255); lingk(P, dr, 50, 38, 15, 0)
@ikon
def tengkorak(dr, P, f):
    dr.ellipse(P((14, 8), (86, 70)), fill=255); dr.rounded_rectangle(P((30, 56), (70, 90)), 5 * f, fill=255); lingk(P, dr, 34, 42, 10, 0); lingk(P, dr, 66, 42, 10, 0); dr.polygon(P((50, 50), (44, 62), (56, 62)), fill=0)
    for a in (40, 50, 60): dr.rectangle(P((a - 1.4, 72), (a + 1.4, 92)), fill=0)
@ikon
def gerbang(dr, P, f):
    dr.polygon(P((6, 20), (6, 10), (16, 10), (16, 16), (24, 16), (24, 10), (34, 10), (34, 30), (66, 30), (66, 10), (76, 10), (76, 16), (84, 16), (84, 10), (94, 10), (94, 92), (72, 92), *bez((72, 92), (72, 44), (50, 44)), *bez((50, 44), (28, 44), (28, 92)), (6, 92)), fill=255)
    for a in (39, 50, 61): dr.rectangle(P((a - 1.8, 46), (a + 1.8, 92)), fill=255)
    dr.rectangle(P((30, 64), (70, 68)), fill=255)
@ikon
def ramuan(dr, P, f):
    dr.rounded_rectangle(P((40, 4), (60, 14)), 2 * f, fill=255); dr.polygon(P(*([(43, 16), (57, 16), (57, 36)] + bez((57, 36), (88, 48), (86, 74)) + bez((86, 74), (84, 96), (50, 96)) + bez((50, 96), (16, 96), (14, 74)) + bez((14, 74), (12, 48), (43, 36)))), fill=255)
    dr.polygon(P(*(bez((22, 66), (50, 58), (78, 66)) + bez((78, 66), (78, 60), (74, 56)) + bez((74, 56), (50, 48), (26, 56)))), fill=0)
@ikon
def kabur(dr, P, f):
    for k in (0, 34): dr.polygon(P((8 + k, 14), (28 + k, 14), (62 + k, 50), (28 + k, 86), (8 + k, 86), (40 + k, 50)), fill=255)
@ikon
def bicara(dr, P, f):
    dr.rounded_rectangle(P((8, 12), (92, 70)), 16 * f, fill=255); dr.polygon(P((26, 66), (52, 66), (24, 94)), fill=255)
    for a in (30, 50, 70): lingk(P, dr, a, 41, 6, 0)
@ikon
def tempa(dr, P, f):
    dr.polygon(P((6, 52), (30, 52), (30, 48), (94, 48), (90, 60), (66, 66), (66, 78), (78, 92), (28, 92), (40, 78), (40, 68), (22, 66)), fill=255); dr.polygon(P(*putar([(40, 8), (66, 8), (66, 26), (40, 26)], 24, (52, 24))), fill=255); dr.polygon(P(*putar([(49, 26), (56, 26), (56, 44), (49, 44)], 24, (52, 24))), fill=255)
@ikon
def bintang(dr, P, f): dr.polygon(P((50, 4), (57, 43), (96, 50), (57, 57), (50, 96), (43, 57), (4, 50), (43, 43)), fill=255)
@ikon
def kunci(dr, P, f):
    dr.polygon(P(*busur(50, 40, 17, 27, 180, 360)), fill=255); dr.rectangle(P((23, 40), (33, 52)), fill=255); dr.rectangle(P((67, 40), (77, 52)), fill=255); dr.rounded_rectangle(P((14, 48), (86, 94)), 6 * f, fill=255); lingk(P, dr, 50, 66, 6, 0); dr.polygon(P((47, 68), (53, 68), (55, 82), (45, 82)), fill=0)

def permata(nama, w):
    def g(dr, P, f):
        for p in ([(28, 14), (48, 14), (40, 34), (12, 34)], [(52, 14), (72, 14), (88, 34), (60, 34)], [(49, 15), (51, 15), (58, 34), (42, 34)], [(12, 37), (40, 37), (47, 90)], [(43, 37), (57, 37), (50, 93)], [(88, 37), (60, 37), (53, 90)]): dr.polygon(P(*p), fill=255)
    cetak(nama, g, w)
def latar():
    B = OUT + "/../bahan/"; w, h = 1600, 900; t = Image.open(B + "batu_dinding_d.jpg").convert("RGB").resize((800, 800)); im = Image.new("RGB", (w, h))
    for i in range(3):
        for j in range(2): im.paste(t, (i * 800, j * 800))
    a = np.asarray(im, float) / 255; a = a.mean(2, keepdims=True) * .55 + a * .45; x, y = np.meshgrid(np.linspace(-1, 1, w), np.linspace(-1, 1, h))
    k = 0.05 + .22 * np.exp(-((x / .75) ** 2 + ((y + .35) / .8) ** 2)); a = a * k[..., None] * np.array([1.18, .96, .74]) * 1.25
    for sx in (-.97, .97): a += (np.exp(-(((x - sx) / .30) ** 2 + ((y + .1) / .75) ** 2)))[..., None] * np.array([.10, .045, .012])
    a = nd.gaussian_filter(a, (1.4, 1.4, 0)); Image.fromarray((np.clip(a + R.normal(0, .004, a.shape), 0, 1) * 255).astype(np.uint8)).save(OUT + "/latar.jpg", quality=88)

panel("panel", 256, 30, 5.5, (52, 42, 35), .965); panel("panel_kecil", 96, 11, 2.6, (40, 33, 28), .80, False, 5, False); panel("panel_baris", 96, 9, 1.8, (66, 53, 43), .72, False, 3, False)
tombol("tombol", (62, 52, 45)); tombol("tombol_tekan", (96, 66, 30), 1.12, True); tombol("tombol_pilih", (118, 40, 26), 1.15); tombol("tombol_mati", (38, 35, 33), .42)
cakram("bulat", 176, (46, 38, 33), 6, False, 40); cakram("bulat_tekan", 176, (112, 72, 28), 6, True, 40); cakram("joy_kepala", 128, (84, 66, 46), 6, False, 0, .96); joystik(); bar(); perkamen(); kecil()
for k, fn in I.items(): cetak(k, fn, {"hati": (214, 40, 34), "tenaga": (246, 190, 52), "tengkorak": (226, 74, 52), "bulan": (176, 196, 236)}.get(k))
permata("berlian", (92, 196, 240)); latar()
