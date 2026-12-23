"""Bangunan desa ORISINAL (Blender, prosedural). Pakai: blender -b -P bangunan.py -- <folder> [nama...]
Bahan "dinding" diganti warna per tempat saat peta dibangun."""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kd_dasar as k
from bangunan_util import galon
from bg_dasar import (B, BB, T, atap_miring, jendela, jendela_x, karung, limasan, m, papan_nama, pelana, pintu, poli, reset, sandar, silinder,
                      simpan, tumpuk_bata)

a = sys.argv[sys.argv.index("--") + 1:]
OUT, WHICH = a[0], a[1:]
R = random.Random(5)


def sayur_meja(x, y, w=2.0, d=1.0, z=.75, warna=None):
    """Meja miring berisi keranjang sayur/buah."""
    B((x, y, z / 2), (w, d, .05), "papan")
    for sx in (-1, 1):
        for sy in (-1, 1):
            B((x + sx * (w / 2 - .06), y + sy * (d / 2 - .06), z / 2), (.07, .07, z), "kayu")
    B((x, y, z), (w, d, .05), "papan")
    warna = warna or ["3f8a2a", "c8321e", "e08a1a", "7fae3a", "6a2a6a", "d8c83a"]
    n = int(w / .5)
    for i in range(n):
        for j in range(2):
            cx, cy = x - w / 2 + (i + .5) * w / n, y - d / 4 + j * d / 2
            B((cx, cy, z + .09), (w / n * .9, d * .44, .13), "papan_tua")
            c = R.choice(warna)
            for q in range(5):
                rr = .072 + R.random() * .02
                k.lathe([(0, -rr * .5), (rr, 0), (rr * .7, rr * .7), (0, rr)], m("plastik#" + c), 6, 'Z',
                        (cx + R.uniform(-.16, .16), cy + R.uniform(-.13, .13), z + .19))


def toko(idx, isi):
    W, D, H = 4.6, 3.0, 3.3
    BB(-W, W, -D, D, 0, .18, "beton")
    BB(-W, W, -D, -D + .15, .18, H, "dinding")
    for s in (-1, 1):
        BB(s * W - (.15 if s > 0 else 0), s * W + (.15 if s < 0 else 0), -D, D, .18, H, "dinding")
        BB(min(s * 3.6, s * W), max(s * 3.6, s * W), D - .15, D, .18, H, "dinding")
        jendela_x(s * W, -.6, 1.7, muka=s)
    BB(-3.6, 3.6, D - .15, D, 2.55, H, "dinding")
    BB(-3.6, 3.6, D - .20, D - .06, 2.35, 2.62, "seng")            # gulungan pintu
    BB(-W + .15, W - .15, -D + .15, D - .15, H - .06, H, "plester")
    pelana(-W, W, -D, D, H, 1.35, "genteng", .55, "dinding")
    sandar(-W - .2, W + .2, D + .02, D + 2.3, 2.95, 2.45, "seng")
    for x in (-W + .1, 0, W - .1):
        T([(x, D + 2.15, 0), (x, D + 2.15, 2.44)], .05, "logam#8a8e94")
    BB(-W, W, D, D + 2.2, 0, .10, "ubin")
    papan_nama(idx, (0, D + .62, 3.42), 6.2, 1.35, False)
    BB(-W + .2, W - .2, -D + .16, -D + .62, .18, .30, "papan")
    for z in (.95, 1.55, 2.15):
        BB(-W + .2, W - .2, -D + .16, -D + .58, z, z + .04, "papan")
        x = -W + .4
        while x < W - .5:
            w, h = R.uniform(.12, .32), R.uniform(.18, .42)
            c = R.choice(["d8b03a", "b8322a", "2a6ab0", "e8e4d8", "3a8a4a", "d86a1a", "7a4a2a"])
            BB(x, x + w, -D + .20, -D + .50, z + .04, z + .04 + h, "plastik#" + c)
            x += w + R.uniform(.02, .12)
    BB(1.2, 3.2, .4, 1.0, .18, 1.1, "kayu")                          # meja kasir
    BB(1.1, 3.3, .3, 1.1, 1.1, 1.16, "papan")
    if isi == "sayur":
        for x in (-3.1, -.95, 1.2, 3.3):
            sayur_meja(x, D + 1.05, 1.9, 1.1, .62)
        for i in range(4):
            karung((-2.9 + i * .62, D - .75, .18), "kain#b89a5e")
    elif isi == "kelontong":
        for i in range(5):
            karung((-3.0 + i * .58, D - .8, .18), R.choice(["kain#e4e0d4", "kain#c9b48a"]))
        for i in range(6):
            galon((2.2 + (i % 3) * .36, D + .55 + (i // 3) * .36, .10))
        for i in range(5):
            BB(-3.8 + i * .55, -3.35 + i * .55, D + .4, D + .85, .10, .10 + .3 * (1 + i % 3), "plastik#" + R.choice(["c8321e", "2a6ab0", "d8b03a"]))
        for i in range(9):                                             # renteng gantung
            BB(-3.2 + i * .8, -3.08 + i * .8, D + .25, D + .27, 1.6 + (i % 2) * .15, 2.4, "plastik#" + R.choice(["e08a1a", "c8321e", "3a8a4a", "e8d83a"]))
    elif isi == "depot":
        for r in range(3):
            BB(-3.6, .2, D + .35, D + .85, .5 + r * .62, .54 + r * .62, "logam#c8ccd0")
            for i in range(9):
                galon((-3.4 + i * .42, D + .60, .54 + r * .62))
        for x in (-3.6, .2):
            for y in (D + .35, D + .85):
                T([(x, y, 0), (x, y, 2.4)], .025, "logam#c8ccd0", 6)
        silinder((-2.4, -1.0, .18), .75, 2.3, "plastik#2a5a9a", 20)
        silinder((-.6, -1.0, .18), .75, 2.3, "plastik#2a5a9a", 20)
        T([(-2.4, -.25, 2.2), (-.6, -.25, 2.2), (.6, .3, 2.0), (.6, .3, 1.3)], .04, "plastik#e8e8e8")
        BB(.4, 1.0, .1, .7, .18, 1.25, "logam#c8ccd0")
    else:
        for i in range(12):
            B((-3.4 + (i % 3) * .72, D + .75, .20 + (i // 3) * .16), (.62, .42, .15), "kain#a8a498", .04)
        tumpuk_bata((1.0, D + .8, .10), 6, 8, 14)
        for i in range(8):
            B((3.0 + (i % 4) * .16, D + .9, 1.35), (.10, .05, 2.6), "papan", 0, (-.12, 0, 0))
        for i in range(5):
            T([(-1.1 + i * .09, D + .3, .15), (-1.1 + i * .09, D + .75, 2.3)], .03, "plastik#d8d8d0", 8)


def rumah_a():
    W, D, H = 4.4, 3.4, 3.1
    BB(-W - .2, W + .2, -D - .2, D + 2.2, 0, .35, "beton")
    BB(-W, W, -D, D, .35, .95, "batu")
    BB(-W + .04, W - .04, -D + .04, D - .04, .95, H + .35, "dinding")
    pintu(0, D - .04, 1.0, 2.15, 1, "papan_tua", .35)
    for x in (-2.6, 2.6):
        jendela(x, D - .04, 1.95, 1.3, 1.25)
        jendela(x, -D + .04, 1.95, 1.1, 1.1, -1)
    for s in (-1, 1):
        jendela_x(s * (W - .04), .4, 1.95, muka=s)
    BB(-W - .1, W + .1, D, D + 2.1, .35, .40, "ubin")
    limasan(-W, W, -D, D, H + .35, 2.0, "genteng", .75)
    sandar(-W - .6, W + .6, D + .35, D + 2.45, H + .28, H - .42, "genteng")
    for x in (-W + .1, -1.4, 1.4, W - .1):
        BB(x - .11, x + .11, D + 1.85, D + 2.07, .35, 1.0, "batu")
        BB(x - .08, x + .08, D + 1.88, D + 2.04, 1.0, H - .30, "kayu")
    for s in (-1, 1):
        BB(min(s * 1.4, s * W), max(s * 1.4, s * W), D + 1.92, D + 2.0, .95, 1.02, "kayu")
        for i in range(8):
            x = s * (1.65 + i * .36)
            BB(x - .025, x + .025, D + 1.94, D + 1.98, .4, .97, "kayu")
    BB(-.9, .9, D + 2.2, D + 2.7, 0, .18, "beton")
    BB(-3.4, -2.0, D + .3, D + .8, .75, .80, "kayu")                   # bangku teras
    for x in (-3.3, -2.1):
        BB(x - .03, x + .03, D + .35, D + .75, .40, .75, "kayu")
    for i, x in enumerate((-4.1, 4.1, 3.4)):
        pot((x, D + 2.5, 0))


def pot(c):
    x, y, z = c
    k.lathe([(0, 0), (.14, 0), (.20, .32), (.22, .34), (.19, .34), (0, .30)], m("polos#a0522d"), 12, 'Z', c)
    for i in range(9):
        t = i * 2.4
        poli([[(x, y, z + .3), (x + .10 * math.cos(t + .8), y + .10 * math.sin(t + .8), z + .55), (x + .34 * math.cos(t), y + .34 * math.sin(t), z + .78), (x + .10 * math.cos(t - .8), y + .10 * math.sin(t - .8), z + .55)]], "polos#3f7a2c")


def rumah_b():
    W, D, H = 3.8, 4.0, 3.0
    BB(-W - .2, W + .2, -D - .2, D + .2, 0, .30, "beton")
    BB(-W, W, -D, D, .30, H + .3, "dinding")
    BB(-W - .01, W + .01, -D - .01, D + .01, .30, .75, "bata")
    pintu(-1.7, D, .95, 2.1, 1, "kayu", .30)
    jendela(1.2, D, 1.85, 1.8, 1.25)
    jendela(-1.2, -D, 1.85, 1.1, 1.1, -1)
    for s in (-1, 1):
        for y in (-1.8, 1.6):
            jendela_x(s * W, y, 1.85, muka=s)
    # atap pelana dengan muka segitiga menghadap jalan
    z, nk, t = H + .3, 1.9, .65
    zb = z - nk / W * t
    for s in (-1, 1):
        atap_miring((0, D + t, z + nk), (0, -D - t, z + nk), (s * (W + t), -D - t, zb), (s * (W + t), D + t, zb), "genteng_tua")
    T([(0, -D - t, z + nk + .02), (0, D + t, z + nk + .02)], .09, "genteng_tua", 6)
    poli([[(W, D, z), (-W, D, z), (0, D, z + nk - .1)], [(-W, -D, z), (W, -D, z), (0, -D, z + nk - .1)]], "dinding")
    B((0, D + .03, z + .7), (.7, .05, .5), "papan_tua")
    sandar(-W, .2, D + .02, D + 1.7, 2.95, 2.5, "seng")
    for x in (-W + .1, .1):
        T([(x, D + 1.6, 0), (x, D + 1.6, 2.5)], .05, "kayu")
    BB(-W, .3, D, D + 1.7, 0, .15, "beton")
    pot((2.6, D + .5, 0))
    pot((3.3, D + .5, 0))
    # jemuran samping
    for y in (-2, 1):
        T([(W + 1.3, y, 0), (W + 1.3, y, 1.8)], .03, "papan_tua", 6)
    T([(W + 1.3, -2, 1.75), (W + 1.3, 1, 1.75)], .008, "logam#8a8e94", 4)
    for i, c in enumerate(("c84a3a", "e8e4da", "3a6aa0", "d8b84a")):
        BB(W + 1.29, W + 1.31, -1.7 + i * .65, -1.2 + i * .65, .95, 1.74, "kain#" + c)


def pasar():
    for bx in (-7.2, 7.2):
        BB(bx - 6.2, bx + 6.2, -4.2, 3.2, 0, .15, "beton")
        for x in (-6, -2, 2, 6):
            for y in (-4, 3):
                BB(bx + x - .11, bx + x + .11, y - .11, y + .11, .15, 3.4, "beton")
        for y in (-4, 3):
            BB(bx - 6.1, bx + 6.1, y - .07, y + .07, 3.3, 3.5, "kayu")
        pelana(bx - 6.1, bx + 6.1, -4.1, 3.1, 3.5, 1.7, "seng", .7)
        for i in range(3):
            for j in range(2):
                sayur_meja(bx - 4 + i * 4, -2.3 + j * 3.6, 2.7, 1.2, .72)
        for i in range(8):
            karung((bx - 5.6 + R.random() * 11, -.6 + R.random() * .8, .15), R.choice(["kain#c9b48a", "kain#e0dcd0", "kain#b89a5e"]))
    # tenda warna-warni di muka
    for i, c in enumerate(("c8402a", "2a62a8", "e0a020", "2f8a4a")):
        x = -10.5 + i * 7.0
        poli([[(x - 1.5, 4.3, 2.7), (x + 1.5, 4.3, 2.7), (x + 1.7, 6.6, 2.15), (x - 1.7, 6.6, 2.15)][::-1], [(x - 1.5, 4.3, 2.69), (x + 1.5, 4.3, 2.69), (x + 1.7, 6.6, 2.14), (x - 1.7, 6.6, 2.14)]], "kain#" + c)
        for q in ((x - 1.5, 4.3, 2.7), (x + 1.5, 4.3, 2.7), (x - 1.6, 6.5, 2.15), (x + 1.6, 6.5, 2.15)):
            T([(q[0], q[1], 0), q], .03, "papan_tua", 6)
        sayur_meja(x, 5.4, 2.6, 1.2, .7)
    papan_nama(7, (0, 7.2, 3.6), 7.0, 1.7, True)


def pom():
    for x in (-3.6, 3.6):
        BB(x - .3, x + .3, -.3, .3, 0, 4.6, "plester#e8e4da")
    B((0, 0, 4.95), (12, 7.2, .7), "plastik#e8e6e0", .05)
    B((0, 0, 4.72), (12.06, 7.26, .16), "plastik#d65c10")
    for x in (-3.5, 0, 3.5):
        for y in (-2, 2):
            B((x, y, 4.59), (.9, .5, .04), "jendela_nyala")
    BB(-5.6, 5.6, -.8, .8, 0, .18, "beton")
    for x in (-2.0, 2.0):
        B((x, 0, 1.02), (.9, .55, 1.7), "plastik#d65c10", .04)
        B((x, 0, 1.50), (.72, .57, .5), "kaca_rumah")
        B((x, 0, .75), (.75, .57, .55), "plastik#ece8e0")
        for s in (-1, 1):
            T([(x + s * .47, 0, 1.2), (x + s * .62, .1, .7), (x + s * .60, .2, .45), (x + s * .50, .25, 1.0)], .02, "karet#121214", 6)
            B((x + s * .50, .25, 1.12), (.05, .10, .22), "plastik#2a2a2e")
    # kios
    BB(-9.5 + 14, 14.5 - 2, -9.4, -5.6, 0, 3.3, "dinding")
    BB(4.3, 12.7, -9.6, -5.4, 3.3, 3.6, "beton")
    pintu(6.0, -5.6, 1.1, 2.2)
    jendela(9.3, -5.6, 1.7, 3.6, 1.5, 1, "logam#8a8e94")
    # tiang papan
    BB(-12.4, -12.0, 5.4, 5.8, 0, 6.4, "logam#d0d2d6")
    papan_nama(9, (-10.9, 5.6, 5.4), 4.6, 1.3, False)
    B((-10.9, 5.6, 4.1), (3.0, .14, 1.0), "plastik#ece8e0")


def gudang():
    W, D, H = 9.0, 5.5, 5.0
    BB(-W, W, -D, D, 0, .2, "beton")
    BB(-W, W, -D, -D + .15, .2, H, "seng")
    for s in (-1, 1):
        BB(s * W - (.15 if s > 0 else 0), s * W + (.15 if s < 0 else 0), -D, D, 1.1, H, "seng")
        BB(s * W - (.2 if s > 0 else 0), s * W + (.2 if s < 0 else 0), -D, D, .2, 1.1, "bata")
        BB(min(s * 3.2, s * W), max(s * 3.2, s * W), D - .15, D, .2, H, "seng#b8c4cc")
        BB(min(s * 3.2, s * 6.4), max(s * 3.2, s * 6.4), D + .02, D + .10, .25, 4.0, "seng#7a8a94")      # pintu geser terbuka
    BB(-3.2, 3.2, D - .15, D, 4.05, H, "seng#b8c4cc")
    BB(-6.5, 6.5, D + .10, D + .16, 4.05, 4.18, "logam#8a8e94")
    pelana(-W, W, -D, D, H, 1.7, "seng", .4, "seng")
    for i in range(3):
        for j in range(2):
            for q in range(3 - j):
                karung((-7.5 + i * .7, -4.2 + j * .7, .2 + q * .5), "kain#e0dcd0", 1.05)
    for i in range(14):
        x, y, z = -2.0 + (i % 5) * 1.0, -4.0 + (i // 5) * .0, .2 + (i // 5) * .8
        B((x, y, z + .4), (.9, .9, .78), "papan", .02)
    for i in range(5):
        B((5.0 + i * .02, -3.5 + i * 1.2, .3), (1.2, 1.0, .14), "papan_tua")
        B((5.0, -3.5 + i * 1.2, .85), (1.1, .9, .95), "polos#a8865a", .02)
    papan_nama(3, (0, D + .3, 5.0), 6.4, 1.4, False)
    B((-6, D + .1, 3.2), (1.6, .05, .8), "kaca_rumah")


def tobong():
    BB(-5.0, 5.0, -5.5, .5, 0, .12, "tanah")
    BB(-3.4, 3.4, -5.0, -.6, .1, 2.7, "bata")
    BB(-3.1, 3.1, -4.7, -.9, 2.7, 3.1, "bata")
    for x in (-2, 0, 2):
        BB(x - .4, x + .4, -.75, -.55, .1, .95, "polos#120d0a")
        B((x, -.52, .30), (.55, .1, .22), "papan_tua")
    for x in (-5.2, 5.2):
        for y in (-5.8, .8):
            T([(x, y, 0), (x, y, 4.0)], .09, "papan_tua", 7)
    pelana(-5.2, 5.2, -5.8, .8, 4.0, 1.7, "genteng_tua", .7)
    for i in range(5):                                                 # jajaran bata jemur
        for j in range(3):
            tumpuk_bata((-9.0 + j * 1.7, -5.2 + i * 1.7, 0), 6, 9, 12 + (i * 7 + j * 5) % 9)
    for i in range(3):
        tumpuk_bata((7.6, -4.6 + i * 2.2, 0), 8, 11, 20)
    papan_nama(10, (7.6, 5.8, 2.7), 4.8, 1.25, True, "papan_tua")
    for i in range(10):
        T([(-9.4 + R.random() * .5, 2.2 + i * .13, .1 + (i % 4) * .16), (-6.8 + R.random() * .5, 2.2 + i * .13, .1 + (i % 4) * .16)], .07, "kulit_kayu", 7)


def gergaji():
    BB(-8, 5, -5.5, 1.5, 0, .15, "beton")
    for x in (-7.8, -3.6, .6, 4.8):
        for y in (-5.3, 1.3):
            BB(x - .12, x + .12, y - .12, y + .12, .15, 4.2, "kayu")
    for y in (-5.3, 1.3):
        BB(-8, 5, y - .08, y + .08, 4.1, 4.3, "kayu")
    pelana(-7.9, 4.9, -5.4, 1.4, 4.3, 1.8, "seng", .7)
    # meja gergaji
    BB(-5.4, -1.2, -2.6, -1.6, .75, .85, "logam#8a8e94")
    for x in (-5.2, -3.3, -1.4):
        BB(x - .05, x + .05, -2.5, -1.7, .15, .75, "logam#8a8e94")
    k.lathe([(0, -.006), (.38, -.004), (.38, .004), (0, .006)], m("logam#c8ccd0"), 28, "X", (-3.3, -2.1, .9))
    T([(-5.2, -2.1, 1.02), (-3.5, -2.1, 1.02)], .16, "kulit_kayu", 10)
    for i in range(16):                                                # tumpukan papan
        B((2.6, -3.9, .22 + i * .075), (3.4, 1.2, .055), "papan")
        if i < 11:
            B((2.6, -1.6, .22 + i * .075), (3.4, 1.2, .055), "kayu")
    n = 0
    for lap, jml in enumerate((7, 6, 5, 4, 3)):                        # gelondongan
        for i in range(jml):
            r = .24 + R.random() * .05
            x = 7.5 + (i - jml / 2) * .54 + .27 + 1.6
            z = .27 + lap * .45
            T([(x, -5.6 + R.random() * .3, z), (x, -.8 + R.random() * .3, z)], r, "kulit_kayu", 11)
            for y in (-5.62, -.48):
                pass
            n += 1
    for i in range(30):                                                # serbuk
        pass
    k.lathe([(1.5, 0), (.9, .35), (.3, .62), (0, .66)], m("polos#c9a468"), 14, 'Z', (-6.5, -3.9, .15))
    papan_nama(5, (-9.5, 6.2, 2.9), 5.6, 1.4, True, "kayu")


def pondok():
    W, D = 2.4, 1.8
    for x in (-W, W):
        for y in (-D, D):
            T([(x, y, 0), (x, y, 2.7)], .07, "papan_tua", 7)
    BB(-W, W, -D, D, .55, .62, "papan")
    BB(-W, W, -D - .02, -D + .04, .62, 2.6, "papan_tua")
    for s in (-1, 1):
        BB(s * W - .03, s * W + .03, -D, 0, .62, 2.6, "papan_tua")
    pelana(-W, W, -D, D, 2.7, 1.2, "genteng_tua", .6)
    for i in range(9):
        x, y, z = 3.6 + (i % 3) * .62, -1.2 + (i // 3 % 2) * .5, .18 + (i // 6) * .34
        B((x, y, z), (.56, .42, .30), "papan", .01)
    for i in range(4):
        karung((-3.4 - (i % 2) * .6, -1 + (i // 2) * .6, 0), "kain#b89a5e")
    T([(-1.2, D + .1, .0), (-1.2, D - .1, 1.9)], .02, "papan_tua", 6)


def pondok_apel():
    pondok()
    papan_nama(6, (6.8, 6.4, 2.6), 4.8, 1.25, True, "papan_tua")


def pondok_sayur():
    pondok()
    papan_nama(13, (6.8, 6.4, 2.6), 4.8, 1.25, True, "papan_tua")


def warung():
    W, D, H = 3.6, 2.2, 2.7
    BB(-W, W, -D, D, 0, .2, "beton")
    BB(-W, W, -D, -D + .08, .2, H, "papan")
    for s in (-1, 1):
        BB(s * W - .04, s * W + .04, -D, D, .2, H, "papan")
    BB(-W, W, D - .06, D, .2, 1.0, "papan#7fb0c8")
    BB(-W, W, D - .2, D + .35, 1.0, 1.06, "kayu")
    sandar(-W - .3, W + .3, -D - .4, D + 1.8, H + .75, H - .15, "seng")
    for x in (-W + .1, W - .1):
        T([(x, D + 1.6, 0), (x, D + 1.6, H - .1)], .05, "papan_tua")
    BB(-W + .4, W - .4, D + .75, D + 1.05, .42, .47, "kayu")
    for x in (-2.6, 0, 2.6):
        BB(x - .04, x + .04, D + .8, D + 1.0, 0, .42, "kayu")
    for i in range(10):
        BB(-2.8 + i * .55, -2.62 + i * .55, D - .05, D + .15, 1.06, 1.06 + .15 + (i % 3) * .06, "plastik#" + R.choice(["d8b03a", "b8322a", "2a6ab0", "3a8a4a"]))
    for i in range(12):
        BB(-3.0 + i * .5, -2.88 + i * .5, D + .3, D + .32, 1.75, 2.35, "plastik#" + R.choice(["e08a1a", "c8321e", "3a8a4a", "e8d83a"]))
    papan_nama(11, (0, D + 1.72, 3.05), 4.6, 1.05, False)
    for i in range(3):
        galon((W + .4, -.6 + i * .4, 0))


def proyek():
    W, D = 4.6, 3.6
    BB(-W - .3, W + .3, -D - .3, D + .3, 0, .35, "beton")
    for y, z in ((-D, 3.2), (D, 2.0)):
        for x0, x1 in ((-W, -2.9), (-1.7, .8), (2.0, W)):
            BB(x0, x1, y - .07, y + .07, .35, z, "bata")
        BB(-2.9, -1.7, y - .07, y + .07, .35, 1.15, "bata")
    BB(-W, -W + .14, -D, D, .35, 3.2, "bata")
    BB(W - .14, W, -D, .4, .35, 2.6, "bata")
    BB(W - .14, W, .4, D, .35, 1.4, "bata")
    BB(-.07, .07, -D, 1.0, .35, 2.4, "bata")
    for x in (-W, 0, W):
        for y in (-D, D):
            BB(x - .12, x + .12, y - .12, y + .12, .35, 3.35, "beton")
            for dx in (-.07, .07):
                for dy in (-.07, .07):
                    T([(x + dx, y + dy, 3.3), (x + dx, y + dy, 3.95)], .008, "polos#6a3a22", 4)
    BB(-W, W, -D - .1, -D + .1, 3.2, 3.42, "beton")
    for x in (-4.8, -2.9, -1.0, .9, 2.8, 4.8):                         # perancah bambu
        T([(x, D + .55, 0), (x + .04, D + .55, 4.3)], .045, "polos#b09a58", 6)
        T([(x, D + 1.35, 0), (x - .04, D + 1.35, 4.1)], .045, "polos#b09a58", 6)
    for z in (1.5, 2.9):
        for y in (D + .55, D + 1.35):
            T([(-5.1, y, z), (5.1, y, z + .04)], .042, "polos#b09a58", 6)
        BB(-4.8, 4.8, D + .6, D + 1.3, z + .05, z + .09, "papan")
    k.lathe([(1.7, 0), (1.1, .5), (.4, .95), (0, 1.02)], m("polos#b8a078"), 16, 'Z', (7.6, .5, 0))
    k.lathe([(1.2, 0), (.8, .4), (.3, .7), (0, .74)], m("polos#7a7a7c"), 14, 'Z', (7.6, 3.4, 0))
    tumpuk_bata((-7.4, .2, 0), 8, 10, 18)
    tumpuk_bata((-7.4, 1.7, 0), 8, 10, 11)
    for i in range(9):
        B((-7.4 + (i % 3) * .66 - .5, -1.8, .08 + (i // 3) * .15), (.62, .42, .15), "kain#a8a498", .04)
    papan_nama(12, (0, D + 4.2, 2.1), 3.6, .95, True, "kayu")
    B((3.4, D + 2.6, .55), (.7, 1.0, .5), "logam#d0a020", .05)
    silinder((3.4, D + 2.6, .75), .42, .7, "logam#d07018", 14, .22)


def garasi():
    W, D, H = 7.0, 4.2, 4.2
    BB(-W, W, -D, D + 1.5, 0, .10, "beton")
    BB(-W, W, -D, -D + .15, .1, H, "dinding")
    for s in (-1, 1):
        BB(s * W - (.15 if s > 0 else 0), s * W + (.15 if s < 0 else 0), -D, D, .1, H, "dinding")
    for x in (-W + .1, -2.3, 2.3, W - .1):
        BB(x - .17, x + .17, D - .3, D, .1, H, "beton")
    BB(-W, W, D - .3, D, 3.4, H, "dinding")
    BB(2.3, W, D - .2, D - .1, .1, 3.4, "seng#8a949c")
    pelana(-W, W, -D, D, H, 1.6, "seng", .6, "dinding")
    papan_nama(14, (0, D + .12, 4.35), 7.4, 1.5, False)
    BB(-6.4, -3.0, -3.9, -3.2, .1, 1.0, "kayu")
    BB(-6.5, -2.9, -4.0, -3.1, 1.0, 1.07, "logam#8a8e94")
    BB(-6.6, -2.8, -4.03, -3.98, 1.5, 3.0, "polos#8a6a42")
    for i in range(14):
        B((-6.4 + i * .26, -3.94, 2.3 + (i % 3) * .2), (.05, .03, .34 + (i % 4) * .08), "logam#b8bcc0")
    for i in range(4):
        k.lathe([(.20, -.10), (.36, -.11), (.38, 0), (.36, .11), (.20, .10)], m("karet#121214"), 20, 'Z', (.9 + (i // 4), -3.4, .22 + i * .23))
    BB(4.0, 6.6, -3.9, -3.3, .1, 1.9, "logam#b02018")
    for z in (.5, .9, 1.3):
        BB(4.1, 6.5, -3.3, -3.26, z, z + .03, "logam#d8d8d8")
    silinder((3.1, -3.5, .1), .29, .88, "logam#2a5a9a", 16)
    silinder((3.75, -3.5, .1), .29, .88, "logam#c87018", 16)


def gapura():
    for s in (-1, 1):
        x = s * 5.9
        BB(x - .6, x + .6, -.6, .6, 0, .8, "batu")
        BB(x - .42, x + .42, -.42, .42, .8, 4.6, "bata")
        BB(x - .55, x + .55, -.55, .55, 4.6, 4.85, "plester#d8d0c0")
        BB(x - .38, x + .38, -.38, .38, 4.85, 5.5, "bata")
        BB(x - .48, x + .48, -.48, .48, 5.5, 5.68, "plester#d8d0c0")
        k.lathe([(.34, 0), (.22, .3), (.06, .7), (0, .85)], m("plester#d8d0c0"), 4, 'Z', (x, 0, 5.68))
    BB(-5.5, 5.5, -.13, .13, 5.05, 5.3, "kayu")
    papan_nama(8, (0, 0, 6.1), 6.0, 1.45, False)
    for x in (-3, 3):
        BB(x - .06, x + .06, -.06, .06, 5.3, 6.8, "kayu")


def musholla():
    W, D, H = 4.0, 4.0, 3.6
    BB(-W - .5, W + .5, -D - .5, D + 2.2, 0, .5, "ubin")
    BB(-W, W, -D, D, .5, H + .5, "plester#eef0e8")
    pintu(0, D, 1.5, 2.3, 1, "papan_tua", .5)
    for x in (-2.6, 2.6):
        jendela(x, D, 2.1, .9, 1.7, 1, "polos#2a7a52")
    for s in (-1, 1):
        for y in (-2, 0, 2):
            jendela_x(s * W, y, 2.1, .8, 1.7, s, "polos#2a7a52")
    limasan(-W, W, -D, D, H + .5, 1.6, "genteng", .8)
    k.lathe([(1.15, 0), (1.15, .5), (1.32, .75), (1.30, 1.15), (1.0, 1.65), (.5, 2.0), (.1, 2.2), (.05, 2.7), (0, 2.75)], m("logam#2f8a62"), 24, 'Z', (0, 0, H + 1.7))
    for x in (-W, -1.4, 1.4, W):
        silinder((x, D + 1.9, .5), .14, 2.6, "plester#eef0e8", 12)
    sandar(-W - .7, W + .7, D, D + 2.5, H + .1, H - .45, "genteng")


def pos_ronda():
    for x in (-1.2, 1.2):
        for y in (-1, 1):
            BB(x - .07, x + .07, y - .07, y + .07, 0, 2.5, "kayu")
    BB(-1.3, 1.3, -1.1, 1.1, .5, .58, "papan")
    BB(-1.25, 1.25, -1.05, -.99, .58, 1.4, "papan")
    limasan(-1.2, 1.2, -1.0, 1.0, 2.5, .9, "genteng", .45)
    T([(1.0, 1.05, 1.35), (1.0, 1.05, 2.2)], .09, "kayu", 8)


def tiang_listrik():
    silinder((0, 0, 0), .14, 8.2, "beton", 10, .09)
    B((0, 0, 7.6), (1.7, .09, .11), "kayu")
    for x in (-.75, -.25, .25, .75):
        silinder((x, 0, 7.65), .035, .16, "plastik#7a4a2a", 7)


def lampu_jalan():
    silinder((0, 0, 0), .10, .5, "logam#5a6068", 10)
    T([(0, 0, .3), (0, 0, 5.4), (0, .35, 5.85), (0, 1.5, 6.0)], .05, "logam#7a8088", 8)
    B((0, 1.75, 5.98), (.24, .62, .09), "logam#5a6068", .02)
    B((0, 1.75, 5.925), (.18, .5, .02), "jendela_nyala")


def pagar_bambu():
    for x in (-.9, 0, .9):
        T([(x, 0, 0), (x, 0, 1.15)], .035, "polos#a8904e", 6)
    for z in (.35, .85):
        T([(-1.02, .03, z), (1.02, .03, z)], .025, "polos#b8a05a", 6)
    for i in range(10):
        T([(-.9 + i * .2, -.02, .12), (-.9 + i * .2, -.02, 1.0 + (i % 3) * .05)], .018, "polos#9a8446", 5)


def pagar_besi():
    """Pagar pengaman jalan bukit, panjang 4 m."""
    for x in (-1, 1):
        BB(x - .05, x + .05, -.06, .06, -.6, .78, "logam#7a8088")
    k.sweep([(-2.02, .10, .60), (2.02, .10, .60)], [(-.02, -.15), (.03, -.09), (-.01, 0), (.03, .09), (-.02, .15), (-.035, .15), (.015, .09), (-.025, 0), (.015, -.09), (-.035, -.15)], m("logam#a8aeb4"))


def patok():
    BB(-.07, .07, -.07, .07, 0, .75, "plester#ecebe6")
    BB(-.072, .072, -.072, .072, .50, .62, "polos#c02018")


def rambu():
    T([(0, 0, 0), (0, 0, 2.5)], .035, "logam#8a8e94", 7)
    papan_nama(15, (0, .05, 2.2), 1.7, .5, False)


def karung_satu():
    karung((0, 0, 0), "kain#b89a5e")


def batu_alam():
    import bmesh
    from mathutils import Vector
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=.6)
    for v in bm.verts:
        v.co *= 1 + R.uniform(-.16, .16)
        v.co.z = v.co.z * .7 + .2
    k.new_obj("bt", bm, m("batu"), True, 50)


ALL = {"toko_sayur": lambda: toko(0, "sayur"), "toko_kelontong": lambda: toko(1, "kelontong"), "toko_bangunan": lambda: toko(2, "bangunan"),
       "depot_air": lambda: toko(4, "depot"), "rumah_a": rumah_a, "rumah_b": rumah_b, "pasar": pasar, "pom": pom, "gudang": gudang, "tobong": tobong,
       "gergaji": gergaji, "pondok_apel": pondok_apel, "pondok_sayur": pondok_sayur, "warung": warung, "proyek": proyek, "garasi": garasi, "gapura": gapura,
       "musholla": musholla, "pos_ronda": pos_ronda, "tiang_listrik": tiang_listrik, "lampu_jalan": lampu_jalan, "pagar_bambu": pagar_bambu,
       "pagar_besi": pagar_besi, "patok": patok, "rambu": rambu, "batu_alam": batu_alam}
for n in WHICH or ALL:
    reset()
    ALL[n]()
    simpan(n, OUT)
print("SELESAI")
