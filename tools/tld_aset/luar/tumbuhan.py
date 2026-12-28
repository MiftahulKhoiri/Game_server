"""Pohon, semak, pakis, rumput -> .bin (larik flora). Pakai: python3 tumbuhan.py <keluar>"""
import sys, math, os
import numpy as np
from bentuk import *
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True)


def selesai(m, nama):
    """UV2.y = jari tajuk (untuk menyingkirkan pohon penghalang kamera); 0 untuk tumbuhan rendah"""
    A = np.concatenate([b[0] for b in m.b]); r = float(np.percentile(np.hypot(A[:, 0], A[:, 2]), 90)) if A[:, 1].max() > 1.05 else 0
    for b in m.b: b[4][:, 1] = r
    m.simpan(f"{OUT}/{nama}.bin")
    if r > 0 and len(m.idx) > 12:      # mesh bayangan: batang utama + seperempat kartu yang dibesarkan
        q = M(True); k = 0; ada = False
        for b, i in zip(m.b, m.idx):
            n = len(b[0]); lo = i - i.min()
            if n > 8 and not ada: q.b.append(b); q.idx.append(lo + q.n); q.n += n; ada = True
            elif n in (4, 6):
                k += 1
                if k % 4: continue
                c = [x.copy() for x in b]; t = c[0].mean(0); c[0] = t + (c[0] - t) * (1.75 if n == 4 else 1.5); q.b.append(c); q.idx.append(lo + q.n); q.n += n
        q.simpan(f"{OUT}/{nama}_bayang.bin")
def dahan(m, a, b, r0, r1, kulit, rg, seg=5, ruas=4, lengkung=.25, gelap=(1, 1, 1)):
    a, b = np.asarray(a, float), np.asarray(b, float); L = np.linalg.norm(b - a); T = []
    j = rg.normal(size=3) * lengkung * L * .35 + V(0, lengkung * L * .4, 0)
    for i in range(ruas + 1): t = i / ruas; T.append(a + (b - a) * t + j * math.sin(math.pi * t))
    m.pipa(T, np.linspace(r0, r1, ruas + 1), seg, kulit, gelap); return T


def batang(m, h, r, kulit, rg, akar=5, miring=.12, seg=9, r1=.55, rona=(1, 1, 1), tebar=1.75):
    ys = np.array([-.25, 0, .10, .28, .6, 1.1] + list(np.linspace(1.1, h, 5)[1:])); q = ys / h; ph = rg.uniform(0, 6); dx, dz = rg.normal(size=2) * miring
    T = np.stack([dx * q * h * .5 + .05 * np.sin(q * 7 + ph), ys, dz * q * h * .5 + .05 * np.cos(q * 6 + ph)], 1); T[:2, [0, 2]] = 0
    R = r * (1 + (r1 - 1) * np.clip(q, 0, 1)) * (1 + (tebar - 1) * np.exp(-np.clip(ys, 0, 9) / .20)); a0 = rg.uniform(0, 6)
    def g(i, w): k = math.exp(-max(ys[i], 0) / .30); return 1 + .30 * k * max(0, math.cos(akar * w + a0)) ** 2 * tebar / 1.75 + .05 * math.sin(3 * w + i) + .04 * math.sin(7 * w)
    c = np.clip(.62 + .5 * np.clip(ys, 0, 1), .6, 1)[:, None] * np.array(rona); m.pipa(T, R, seg, kulit, c, gelombang=g); return T, R


def rumpun(m, c, R, n, uk, lapis, rg, pusat, lo, hi, tint=(1, 1, 1), var=.12, skala=(1, .8, 1), bawah=-.75):
    for i in range(n):
        y = 1 - (1 - bawah) * (i + .5) / n; a = i * 2.39996 + rg.uniform(-.4, .4); q = math.sqrt(max(0, 1 - y * y)); d = V(math.cos(a) * q, y, math.sin(a) * q); dl = rg.uniform(.6, 1.0)
        p = c + d * R * np.array(skala) * dl; hd = sat(d + rg.uniform(-.55, .55, 3) + V(0, .35, 0)); kn = np.cross(V(0, 1, 0), hd); kn = V(1, 0, 0) if np.linalg.norm(kn) < .2 else sat(kn); at = np.cross(hd, kn)
        Q = putar(hd, rg.uniform(-3.1, 3.1)); ao = np.clip(.50 + .42 * (p[1] - lo) / (hi - lo) + .30 * (dl - .6) / .4 * .8, .42, 1.12); w = uk * rg.uniform(.82, 1.18)
        t = np.array(tint) * ao * (1 + rg.normal() * var * np.array([1.2, .7, .5])); L = lapis[rg.integers(len(lapis))] if isinstance(lapis, (list, tuple)) else lapis
        m.kartu(p, Q @ kn, Q @ at, w, w, L, pusat, t, .55 + .3 * dl)


def berdaun(nama, h, r, kulit, cabang, tajuk, uk, lapis, benih, cb=2.6, tint=(1, 1, 1), akar=5, jatah=9, miring=.12, tinggi=.8, kr=(1, 1, 1), pipih=.8):
    """cabang: jumlah dahan utama; tajuk: (jari mendatar, tengah y, jari rumpun)"""
    rg = np.random.default_rng(benih); m = M(True); T, R = batang(m, h, r, kulit, rg, akar, miring, rona=kr); jr, yc, rr = tajuk; pusat = V(T[-1][0], yc - .6, T[-1][2]); gum = []
    for i in range(cabang):
        a = i * 2 * math.pi / cabang + rg.uniform(-.35, .35); y0 = rg.uniform(cb, h * .9); t = np.interp(y0, T[:, 1], range(len(T))); k = int(t); p0 = T[k] + (T[min(k + 1, len(T) - 1)] - T[k]) * (t - k)
        d = jr * rg.uniform(.72, 1.0); p1 = V(math.cos(a) * d, yc + rg.uniform(-.35, .5) * tinggi, math.sin(a) * d) + V(T[-1][0], 0, T[-1][2])
        q = dahan(m, p0, p1, R[-1] * rg.uniform(.55, .75), .05, kulit, rg, 5, 3, .28, np.array(kr) * .85); gum.append((p1, rr * rg.uniform(.85, 1.1)))
        if rg.random() < .7: e = q[2] + V(rg.uniform(-.8, .8), rg.uniform(.5, 1.1), rg.uniform(-.8, .8)); dahan(m, q[2], e, .06, .025, kulit, rg, 3, 2, .2, np.array(kr) * .8); gum.append((e, rr * .8))
    at = V(T[-1][0], yc + tinggi, T[-1][2]); dahan(m, T[-1], at, R[-1], .05, kulit, rg, 6, 3, .1, np.array(kr) * .85); gum.append((at, rr * 1.1)); gum.append((V(at[0], yc + .1, at[2]), rr * 1.15))
    lo = min(g[0][1] - g[1] for g in gum); hi = max(g[0][1] + g[1] for g in gum)
    for c, q in gum: rumpun(m, c, q, jatah, uk, lapis, rg, pusat, lo, hi, tint, skala=(1, pipih, 1))
    selesai(m, nama)


def cemara(nama, h, r, y0, lebar, benih, tingkat, per, kulit="kulit_pinus", kartu=("cemara", "cemara_b"), tint=(1, 1, 1), turun=.35, nib=.8, tajam=1.0, miring=.05, mati=0):
    rg = np.random.default_rng(benih); m = M(True); T, R = batang(m, h, r, kulit, rg, 5, miring, 9, .06, (.9, .85, .8), 1.5)
    for i in range(tingkat):
        t = i / (tingkat - 1); y = y0 + (h - y0) * (t ** .92) * .97; L = lebar * (1 - t) ** tajam * rg.uniform(.85, 1.12) + .34; n = max(3, int(round(per * (1 - .45 * t)))); k = np.interp(y, T[:, 1], range(len(T))); k0 = min(int(k), len(T) - 2); p = T[k0] + (T[k0 + 1] - T[k0]) * (k - k0)
        for j in range(n):
            a = 2 * math.pi * (j + rg.uniform(-.2, .2)) / n + i * 1.3; d = V(math.cos(a), 0, math.sin(a)); s = V(-d[2], 0, d[0]); tu = turun * (1 - t * 1.4) + rg.uniform(-.08, .08)
            ar = sat(d - V(0, tu, 0)); q = sat(np.cross(s, ar)); s2 = sat(s + q * (.75 if (i + j) % 2 else -.75) * rg.uniform(.3, 1)); w = L * nib; ao = .55 + .45 * t; c = np.array(tint) * (1 + rg.normal() * .08); lp = kartu[rg.integers(len(kartu))]
            # dahan melengkung: dua ruas, ujung terkulai lalu naik
            P = [p + ar * L * .0, p + ar * L * .55 + V(0, .05 * L, 0), p + ar * L - V(0, .10 * L, 0)]; e = .006; B = []; N = []; U = []; A = []; C = []
            for z, pp in enumerate(P):
                for sx in (-.5, .5): B.append(pp + s2 * w * sx - V(0, abs(sx) * .28 * w * (.3 + z * .35), 0)); N.append(sat(q * (1 if q[1] > 0 else -1) + d * .55 + V(0, .35, 0) + s * sx)); U.append((e + (sx + .5) * (1 - 2 * e), 1 - e - z / 2 * (1 - 2 * e))); A.append(.6 * z / 2); C.append(c * ao * (.62 + .24 * z))
            m.tambah(B, N, U, lp, np.array(C), np.array(A), 0, [0, 3, 1, 0, 2, 3, 2, 5, 3, 2, 4, 5], [s2] * 6)
    for j in range(mati):   # ranting kering di bawah tajuk
        y = rg.uniform(.9, y0); a = rg.uniform(0, 6.3); p = V(np.interp(y, T[:, 1], T[:, 0]), y, np.interp(y, T[:, 1], T[:, 2])); dahan(m, p, p + V(math.cos(a), -.1, math.sin(a)) * rg.uniform(.35, .8), .03, .008, kulit, rg, 3, 2, .15, (.7, .7, .7))
    for j in range(2): a = j * math.pi / 2 + .4; m.kartu(V(T[-1][0], h - .55, T[-1][2]), V(math.cos(a), 0, math.sin(a)), V(0, 1, 0), .8, 1.1, kartu[0], None, np.array(tint) * 1.02, .5, berdiri=True)
    selesai(m, nama)


def semak(nama, benih, n, R, uk, lapis, tint, tinggi=.8, ranting=3, sk=(1, .85, 1)):
    rg = np.random.default_rng(benih); m = M(True); c = V(0, tinggi * .55, 0)
    for i in range(ranting): a = rg.uniform(0, 6.3); dahan(m, (0, -.05, 0), V(math.cos(a) * R * .6, tinggi * .8, math.sin(a) * R * .6), .05, .02, "kulit_ek", rg, 4, 2, .2, (.7, .7, .7))
    rumpun(m, c, R, n, uk, lapis, rg, c - V(0, .3, 0), 0, tinggi * 1.2, tint, skala=sk, bawah=-.35); selesai(m, nama)


def silang(nama, daftar, benih=1):
    """daftar: (lapis, uv, n kartu, lebar, tinggi, jari sebar, condong, rona)"""
    rg = np.random.default_rng(benih); m = M(True)
    for lp, uv, n, w, h, sb, cd, ro in daftar:
        for i in range(n):
            a = math.pi * i / n + rg.uniform(-.25, .25); o = V(math.cos(a + 1.5), 0, math.sin(a + 1.5)) * sb * (rg.uniform(.3, 1) if n > 2 else (i - .5)); kn = V(math.cos(a), 0, math.sin(a)); at = sat(V(0, 1, 0) + np.cross(kn, V(0, 1, 0)) * rg.uniform(-cd, cd)); s = rg.uniform(.85, 1.15)
            m.kartu(o - V(0, .02, 0), kn, at, w * s, h * s, lp, None, np.array([np.array(ro) * .62, np.array(ro) * .62, np.array(ro) * 1.05, np.array(ro) * 1.05]), .8, uv, berdiri=True)
    selesai(m, nama)


D = ("ek", "ek2")
berdaun("ek_tua", 3.6, .36, "kulit_ek", 7, (2.35, 4.9, 1.3), 1.4, D, 11, cb=2.3, jatah=15, tinggi=1.3)
berdaun("ek_tua_b", 3.4, .42, "kulit_ek", 6, (2.6, 4.6, 1.35), 1.45, D, 23, cb=2.0, jatah=16, miring=.3, tinggi=1.1, tint=(1.04, .98, .9))
berdaun("ek_sedang", 3.2, .20, "kulit_ek", 5, (1.35, 4.2, 1.0), 1.15, D, 31, cb=2.2, jatah=13, tinggi=1.0, tint=(.98, 1.03, 1))
berdaun("rimbun", 3.9, .24, "kulit_ek", 6, (1.6, 5.3, 1.15), 1.35, "rimbun", 41, cb=2.8, jatah=14, tinggi=1.2, tint=(1, 1, .95))
berdaun("birch", 4.0, .13, "kulit_birch", 7, (1.0, 3.9, .85), 1.0, "birch", 51, cb=1.7, jatah=12, tinggi=1.6, miring=.18, akar=3, kr=(1, 1, 1))
berdaun("birch_b", 3.6, .11, "kulit_birch", 6, (.9, 3.4, .8), .95, "birch", 57, cb=1.5, jatah=12, tinggi=1.4, miring=.2, akar=3, tint=(1.1, 1.02, .8))
berdaun("ek_muda", 1.5, .07, "kulit_ek", 4, (.5, 1.75, .55), .7, D, 61, cb=.8, jatah=9, tinggi=.5, akar=3, tint=(1.08, 1.08, .95))
cemara("cemara", 8.2, .25, 1.4, 1.75, 71, 16, 7, mati=4, tajam=.85, nib=.95, turun=.5)
cemara("cemara_b", 6.8, .20, 1.0, 1.6, 73, 14, 7, tajam=.85, nib=.95, turun=.5, tint=(.95, 1, 1.05), mati=4)
cemara("cemara_muda", 3.0, .07, .2, 1.0, 77, 9, 6, tint=(1.1, 1.12, 1), nib=.95, tajam=.85, turun=.45)
cemara("pinus", 7.6, .24, 4.0, 1.5, 81, 7, 6, kartu=("pinus",), turun=-.15, tajam=.55, nib=1.0, miring=.12, mati=7, tint=(1.1, 1.08, 1))
semak("semak", 91, 20, .55, .7, ("semak", "ek"), (1, 1, 1))
semak("semak_b", 93, 18, .5, .72, ("semak", "rimbun"), (.95, 1.02, .95), 1.0)
silang("pakis", [("pakis", (0, .42, 1, 1), 2, 1.05, .62, .05, .25, (1, 1, 1)), ("pakis_b", (0, .42, 1, 1), 1, 1.0, .58, .1, .3, (1.05, 1, .9))])
silang("rumput", [("rumput", (.12, .547, .88, 1), 3, .56, .34, .10, .22, (1.25, 1.25, 1.15))])
def helai(nama, n, benih):
    """rumpun helai rumput: segitiga tunggal melengkung keluar; lapis 99 = tanpa tekstur"""
    rg = np.random.default_rng(benih); m = M(True)
    for i in range(n):
        a = i * 2.4 + rg.uniform(-.4, .4); r = .17 * math.sqrt((i + .3) / n); o = V(math.cos(a), 0, math.sin(a)); b = o * r; h = rg.uniform(.16, .36) * (1.1 - r * 1.6); t = b + o * h * rg.uniform(.15, .55) + V(rg.normal() * .04, h, rg.normal() * .04); q = a + rg.uniform(-1.2, 1.2) + 1.57; s = V(math.cos(q), 0, math.sin(q)) * rg.uniform(.011, .019); g = rg.uniform(.82, 1.15)
        m.tambah([b - s, b + s, t], [sat(o * .5 + V(0, 1, 0))] * 3, [(0, 1), (1, 1), (.5, 0)], 99, np.array([(.30, .36, .17), (.30, .36, .17), (.80, .86, .42)]) * g, np.array([0, 0, .8]))
    selesai(m, nama)
helai("helai", 15, 5)
silang("rumput_tebal", [("rumput", (.12, .547, .88, 1), 3, .6, .36, .14, .2, (1.2, 1.2, 1.1)), ("rumput", (.2, 0, .8, .547), 2, .5, .50, .06, .12, (1.2, 1.15, 1.05))])
silang("rumput_tinggi", [("rumput", (.2, 0, .8, .547), 4, .52, .58, .15, .2, (1.2, 1.12, .95))])
silang("bunga_kuning", [("bunga", (0, 0, .5, .5), 2, .36, .30, .05, .15, (1.05, 1.05, 1.05))])
silang("bunga_ungu", [("bunga", (.5, 0, 1, .5), 2, .48, .50, .05, .15, (1.1, 1.1, 1.1))])
silang("semanggi", [("bunga", (0, .5, .5, 1), 2, .55, .34, .1, .4, (1.05, 1.05, 1.05))])
silang("jelatang", [("bunga", (.5, .5, 1, 1), 2, .6, .62, .1, .15, (1, 1, 1))])
silang("gandum", [("gandum", (0, 0, 1, 1), 3, .95, .80, .24, .12, (1, 1, 1))])
silang("gandum_hijau", [("rumput", (.2, 0, .8, .547), 4, .50, .72, .22, .1, (1.25, 1.3, .75))])
silang("ilalang", [("rumput", (.22, 0, .78, .547), 4, .42, .85, .14, .14, (1.25, 1.1, .8))])
