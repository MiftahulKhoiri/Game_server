"""Bangunan & benda pengisi desa ORISINAL: rumah kecil, kios, sekolah, masjid, jembatan gantung, kandang, motor, dll.
Pakai: blender -b -P bangunan_desa.py -- <folder> [nama...]. Dibuat hemat segitiga karena jumlahnya banyak."""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kd_dasar as k
from bg_dasar import (B, BB, T, atap_miring, limasan, m, pelana, poli, reset, sandar, silinder, simpan)

a = sys.argv[sys.argv.index("--") + 1:]
OUT, WHICH = a[0], a[1:]
R = random.Random(11)
PUTIH = "polos#f0ece0"


def jdl(x, y, z, w, h, muka=1, warna="kayu"):
    """Jendela sederhana: kusen + kaca (muka +Y/-Y)."""
    B((x, y + muka * .02, z), (w + .16, .06, h + .16), warna)
    for s in (-1, 1):
        B((x + s * w / 4, y + muka * .06, z), (w / 2 - .05, .02, h - .04), "jendela_nyala")


def jdl_x(x, y, z, w, h, muka=1, warna="kayu"):
    B((x + muka * .02, y, z), (.06, w + .16, h + .16), warna)
    for s in (-1, 1):
        B((x + muka * .06, y + s * w / 4, z), (.02, w / 2 - .05, h - .04), "jendela_nyala")


def ptu(x, y, z, warna="papan_tua", w=.9, h=2.05):
    B((x, y + .02, z + h / 2 + .03), (w + .18, .07, h + .06), "kayu")
    B((x, y + .06, z + h / 2), (w, .03, h), warna)


def rumah_c():
    """Rumah plester dengan atap pelana melintang dan teras kecil."""
    W, D, H = 3.6, 3.0, 2.9
    BB(-W - .1, W + .1, -D - .1, D + 1.7, 0, .25, "beton")
    BB(-W, W, -D, D, .25, H, "dinding")
    BB(-W - .02, W + .02, -D - .02, D + .02, .25, .65, "batu")
    ptu(-.6, D, .25, "papan_tua#a8c0a0")
    jdl(1.7, D, 1.65, 1.5, 1.15, 1, PUTIH)
    jdl(-2.5, D, 1.65, .9, 1.15, 1, PUTIH)
    for s in (-1, 1):
        jdl_x(s * W, -.4, 1.65, 1.1, 1.1, s, PUTIH)
    pelana(-W, W, -D, D, H, 1.65, "genteng", .6, "dinding")
    sandar(-W - .3, W + .3, D + .3, D + 1.9, H - .02, H - .5, "genteng")
    for x in (-W + .1, -1.2, 1.2, W - .1):
        BB(x - .06, x + .06, D + 1.55, D + 1.67, .25, H - .42, "kayu")
    BB(1.0, 2.3, D + .35, D + .75, .60, .65, "kayu")


def rumah_d():
    """Rumah papan kayu di atas umpak, atap genteng tua."""
    W, D, H = 3.3, 2.8, 3.0
    for x in (-W + .2, 0, W - .2):
        for y in (-D + .2, D - .2, D + 1.4):
            BB(x - .14, x + .14, y - .14, y + .14, 0, .5, "batu")
    BB(-W, W, -D, D + 1.6, .45, .55, "papan")
    BB(-W, W, -D, D, .55, H, "papan#e0cfa8")
    ptu(.2, D, .55, "papan_tua")
    jdl(-1.9, D, 1.85, 1.1, 1.1)
    jdl(2.0, D, 1.85, 1.1, 1.1)
    for s in (-1, 1):
        jdl_x(s * W, .2, 1.85, 1.0, 1.0, s)
    limasan(-W, W, -D, D, H, 2.0, "genteng_tua", .7)
    sandar(-W - .2, W + .2, D + .4, D + 2.0, H - .06, H - .5, "genteng_tua")
    for x in (-W + .1, -.8, 1.2, W - .1):
        BB(x - .06, x + .06, D + 1.42, D + 1.54, .5, H - .42, "kayu")
    BB(-W, -.8, D + 1.46, D + 1.52, 1.15, 1.21, "kayu")
    BB(1.2, W, D + 1.46, D + 1.52, 1.15, 1.21, "kayu")
    for x in (-2.9, -2.4, -1.9, -1.4, 1.7, 2.2, 2.7):
        BB(x - .03, x + .03, D + 1.47, D + 1.51, .55, 1.15, "kayu")
    BB(-.3, .7, D + 1.6, D + 2.2, 0, .28, "papan")


def rumah_e():
    """Rumah dua lantai kecil bercat, dengan balkon."""
    W, D, H = 3.1, 3.0, 2.9
    BB(-W - .1, W + .1, -D - .1, D + 1.6, 0, .2, "beton")
    BB(-W, W, -D, D, .2, H * 2, "dinding")
    BB(-W - .06, W + .06, -D - .06, D + 1.35, H - .1, H + .08, "plester#f2efe6")
    ptu(-1.4, D, .2, "papan#7a4a2a")
    jdl(1.1, D, 1.6, 1.7, 1.2, 1, PUTIH)
    ptu(-1.0, D, H + .08, "papan#7a4a2a")
    jdl(1.4, D, H + 1.5, 1.2, 1.2, 1, PUTIH)
    for s in (-1, 1):
        for z in (1.6, H + 1.5):
            jdl_x(s * W, .3, z, 1.0, 1.1, s, PUTIH)
    for x in (-W + .1, W - .1):
        BB(x - .1, x + .1, D + 1.1, D + 1.3, .2, H - .1, "plester#f2efe6")
    for z in (H + .5, H + .92):
        BB(-W, W, D + 1.27, D + 1.31, z, z + .05, "logam#d8dadd")
    for i in range(13):
        x = -W + .1 + i * (2 * W - .2) / 12
        BB(x - .015, x + .015, D + 1.27, D + 1.30, H + .08, H + .92, "logam#d8dadd")
    pelana(-W, W, -D, D, H * 2, 1.5, "genteng", .55, "dinding")


def kios():
    """Kios kecil pinggir jalan."""
    W, D, H = 1.7, 1.3, 2.4
    BB(-W, W, -D, D, 0, .12, "beton")
    BB(-W, W, -D, -D + .06, .12, H, "plester#a8ccb4")
    for s in (-1, 1):
        BB(s * W - .03, s * W + .03, -D, D, .12, H, "plester#a8ccb4")
    BB(-W, W, D - .05, D, .12, .95, "plester#a8ccb4")
    BB(-W - .05, W + .05, D - .1, D + .3, .95, 1.0, "kayu")
    sandar(-W - .25, W + .25, -D - .3, D + 1.1, H + .5, H - .15, "seng")
    c = ["d8b03a", "b8322a", "2a6ab0", "3a8a4a", "e8e4d8", "d86a1a"]
    for r in range(2):
        BB(-W + .1, W - .1, -D + .06, -D + .36, 1.2 + r * .5, 1.24 + r * .5, "papan")
        for i in range(8):
            BB(-W + .15 + i * .4, -W + .42 + i * .4, -D + .08, -D + .30, 1.24 + r * .5, 1.5 + r * .5 - (i % 3) * .05, "plastik#" + c[(i + r) % 6])
    for i in range(6):
        BB(-1.5 + i * .5, -1.3 + i * .5, D + .05, D + .22, 1.0, 1.2 + (i % 2) * .08, "plastik#" + c[i])
    for i in range(7):
        BB(-1.5 + i * .5, -1.38 + i * .5, D + .32, D + .34, 1.7, 2.15, "plastik#" + c[(i * 2) % 6])


def papan_rambu(idx, c, w, h, dua=True):
    """Papan dari atlas kedua (rambu): bahan 'rambu', 2 kolom x 8 baris."""
    x, y, z = c
    u0, v1 = (idx % 2) * .5, 1 - (idx // 2) / 8
    u1, v0 = u0 + .5, v1 - 1 / 8
    e = .004
    u0, u1, v0, v1 = u0 + e, u1 - e, v0 + e, v1 - e
    a, b = x - w / 2, x + w / 2
    poli([[(b, y + .04, z - h / 2), (a, y + .04, z - h / 2), (a, y + .04, z + h / 2), (b, y + .04, z + h / 2)]], "rambu", [[(u0, v0), (u1, v0), (u1, v1), (u0, v1)]])
    if dua:
        poli([[(a, y - .04, z - h / 2), (b, y - .04, z - h / 2), (b, y - .04, z + h / 2), (a, y - .04, z + h / 2)]], "rambu", [[(u0, v0), (u1, v0), (u1, v1), (u0, v1)]])
    B(c, (w + .08, .07, h + .08), "logam#8a8e94")


def sekolah():
    """Sekolah dasar: tiga ruang kelas berjajar dengan selasar."""
    W, D, H = 11.0, 3.4, 3.4
    BB(-W - .2, W + .2, -D - .2, D + 2.2, 0, .35, "ubin")
    BB(-W, W, -D, D, .35, H + .1, "plester#f0e6c8")
    BB(-W - .02, W + .02, -D - .02, D + .02, .35, 1.1, "plester#b8402e")
    for i in range(3):
        x = -7.3 + i * 7.3
        ptu(x - 2.4, D, .35, "papan#b8402e", 1.0, 2.15)
        for q in (-.6, 1.4):
            jdl(x + q, D, 1.95, 1.5, 1.2, 1, PUTIH)
        for q in (-2, 0, 2):
            jdl(x + q, -D, 1.95, 1.4, 1.2, -1, PUTIH)
    limasan(-W, W, -D, D + 2.0, H + .1, 2.6, "genteng", .7)
    for i in range(7):
        x = -W + .2 + i * (2 * W - .4) / 6
        BB(x - .11, x + .11, D + 1.8, D + 2.02, .35, H + .1, "plester#f4f0e4")
    papan_rambu(10, (0, D + 2.12, H - .28), 4.6, .85)
    for i in range(3):
        BB(-7.4 + i * 7.3, -5.6 + i * 7.3, D + .3, D + .7, .75, .8, "kayu")
        for q in (-7.3, -5.7):
            BB(q + i * 7.3 - .03, q + i * 7.3 + .03, D + .35, D + .65, .35, .75, "kayu")


def masjid():
    """Masjid desa: ruang utama, serambi berpilar, kubah, dan menara."""
    W, D, H = 5.6, 5.2, 4.2
    HJ, PT, KR = "polos#2a7a52", "plester#f2f2ea", "plester#e4e8dc"
    BB(-W - 1, W + 1, -D - .6, D + 3.2, 0, .5, "ubin")
    BB(-W, W, -D, D, .5, H + .5, PT)
    BB(-W - .1, W + .1, -D - .1, D + .1, H + .35, H + .95, KR)
    for x in (-3.4, 0, 3.4):
        ptu(x, D, .5, "papan#2a7a52", 1.5, 2.5)
        B((x, D + .05, 3.45), (1.5, .06, .5), HJ)
    for s in (-1, 1):
        for y in (-3.2, 0, 3.2):
            jdl_x(s * W, y, 2.4, .9, 2.0, s, HJ)
    limasan(-W, W, -D, D, H + .9, 1.5, "genteng", .5)
    k.lathe([(1.7, 0), (1.7, .7), (1.95, 1.0), (1.98, 1.6), (1.6, 2.3), (.85, 2.85), (.15, 3.1), (.07, 3.7), (0, 3.75)], m("logam#2f8a62"), 20, 'Z', (0, 0, H + 1.9))
    for x in (-W - .4, -2.9, 2.9, W + .4):
        silinder((x, D + 2.7, .5), .17, 3.0, PT, 10)
    BB(-W - .7, W + .7, D + .1, D + 3.0, 3.5, 3.7, KR)
    sandar(-W - 1, W + 1, D - .1, D + 3.3, H + .5, 3.62, "genteng")
    x, y = W + 2.4, D + .8
    BB(x - .9, x + .9, y - .9, y + .9, 0, .5, "ubin")
    BB(x - .7, x + .7, y - .7, y + .7, .5, 7.8, PT)
    BB(x - 1.0, x + 1.0, y - 1.0, y + 1.0, 7.8, 8.0, KR)
    for sx in (-1, 1):
        for sy in (-1, 1):
            BB(x + sx * .6 - .1, x + sx * .6 + .1, y + sy * .6 - .1, y + sy * .6 + .1, 8.0, 9.7, PT)
    BB(x - .9, x + .9, y - .9, y + .9, 9.7, 9.9, KR)
    k.lathe([(.7, 0), (.82, .35), (.7, .8), (.3, 1.2), (.05, 1.4), (0, 1.8)], m("logam#2f8a62"), 14, 'Z', (x, y, 9.9))
    papan_rambu(11, (0, D + 3.36, 3.35), 4.4, .75, False)


def tiang_bendera():
    silinder((0, 0, 0), .5, .25, "beton", 12)
    silinder((0, 0, .25), .035, 7.0, "logam#d8dadd", 7)
    for i in range(5):
        x0, x1 = .04 + i * .27, .04 + (i + 1) * .27
        y0, y1 = .05 * math.sin(i * 1.3), .05 * math.sin((i + 1) * 1.3)
        for z0, z1, c in ((6.65, 7.1, "c01018"), (6.2, 6.65, "f4f4f0")):
            q = [(x0, y0, z0), (x1, y1, z0), (x1, y1, z1), (x0, y0, z1)]
            poli([q, q[::-1]], "kain#" + c)


def gawang():
    for x in (-2.5, 2.5):
        T([(x, 0, 0), (x, 0, 2.0)], .05, "plastik#f2f2ee", 7)
        T([(x, -.9, 0), (x, 0, 1.95)], .025, "plastik#c8c8c4", 5)
    T([(-2.5, 0, 2.0), (2.5, 0, 2.0)], .05, "plastik#f2f2ee", 7)
    for i in range(13):
        x = -2.5 + i * 5 / 12
        T([(x, -.9, 0), (x, -.02, 1.95)], .007, "plastik#d8d8d4", 3)
    for i in range(6):
        t = i / 5
        T([(-2.5, -.9 + .88 * t, 1.95 * t), (2.5, -.9 + .88 * t, 1.95 * t)], .007, "plastik#d8d8d4", 3)


def jembatan_gantung():
    """Jembatan gantung pejalan kaki, bentang 34 m sepanjang X, lantai di z=0 (tengah melendut)."""
    L = 17.0

    def lendut(x):
        return -1.1 * (1 - (x / L) ** 2)

    def kabel(x):
        return lendut(0) + 1.15 + 4.6 * (x / L) ** 2
    for s in (-1, 1):
        for y in (-.85, .85):
            BB(s * L - .17, s * L + .17, y - .17, y + .17, -4.5, 5.2, "beton")
        BB(s * L - .14, s * L + .14, -.85, .85, 4.7, 4.95, "beton")
        BB(s * L - .14, s * L + .14, -.85, .85, 3.0, 3.18, "beton")
        BB(min(s * L, s * (L + 3.5)), max(s * L, s * (L + 3.5)), -.75, .75, -.12, 0, "papan_tua")
        for y in (-.85, .85):
            T([(s * L, y, 5.1), (s * (L + 7), y, -.8)], .03, "logam#5a5e64", 4)
    n = 34
    for i in range(n):
        x0 = -L + i * 2 * L / n
        x1 = x0 + 2 * L / n * .86
        z = lendut((x0 + x1) / 2)
        B(((x0 + x1) / 2, 0, z - .04), (x1 - x0, 1.45, .06), "papan_tua")
    for y in (-.8, .8):
        P = [(-L + i * 2 * L / 16, y, kabel(-L + i * 2 * L / 16)) for i in range(17)]
        T(P, .035, "logam#5a5e64", 5)
        T([(p[0], y, lendut(p[0]) + .95) for p in P], .018, "logam#8a8e94", 4)
        T([(p[0], y, lendut(p[0]) - .05) for p in P], .03, "logam#5a5e64", 4)
        for i in range(1, 32):
            x = -L + i * 2 * L / 32
            T([(x, y, lendut(x)), (x, y, kabel(x))], .010, "logam#8a8e94", 3)


def kandang():
    """Kandang sapi terbuka dengan palungan."""
    W, D = 4.6, 2.6
    for x in (-W, 0, W):
        for y, h in ((-D, 2.5), (D, 3.1)):
            T([(x, y, 0), (x, y, h)], .09, "papan_tua", 7)
    BB(-W, W, -D, D, 0, .08, "tanah")
    atap_miring((-W - .5, D + .6, 3.35), (W + .5, D + .6, 3.35), (W + .5, -D - .6, 2.35), (-W - .5, -D - .6, 2.35), "seng#c8b09a", .04)
    for z in (.5, .95, 1.4):
        BB(-W, W, -D - .04, -D + .04, z - .05, z + .05, "papan_tua")
        for s in (-1, 1):
            BB(s * W - .04, s * W + .04, -D, D, z - .05, z + .05, "papan_tua")
    for z in (.55, 1.15):
        BB(-W, W, D - .04, D + .04, z - .05, z + .05, "papan_tua")
    BB(-W + .3, W - .3, D + .15, D + .75, .15, .55, "papan")
    BB(-W + .36, W - .36, D + .2, D + .7, .55, .62, "polos#7a8a3a")
    k.lathe([(1.3, 0), (1.1, .6), (.6, 1.2), (0, 1.5)], m("polos#b8a058"), 12, 'Z', (W + 2.2, -.6, 0))
    papan_rambu(12, (-W - 1.6, D + 1.4, 1.5), 2.6, .55)
    for x in (-W - 2.5, -W - .7):
        T([(x, D + 1.35, 0), (x, D + 1.35, 1.7)], .04, "papan_tua", 6)


def jemuran():
    for x in (-1.6, 1.6):
        T([(x, 0, 0), (x, 0, 1.75)], .03, "papan_tua", 5)
        T([(x, -.35, 1.7), (x, .35, 1.7)], .02, "papan_tua", 4)
    for y in (-.3, .3):
        T([(-1.6, y, 1.7), (1.6, y, 1.7)], .006, "logam#8a8e94", 3)
        x = -1.45
        while x < 1.1:
            w, h = R.uniform(.35, .7), R.uniform(.5, .95)
            c = R.choice(["c84a3a", "e8e4da", "3a6aa0", "d8b84a", "5a8a5a", "9a5a8a", "e8a07a"])
            BB(x, x + w, y - .008, y + .008, 1.68 - h, 1.7, "kain#" + c)
            x += w + R.uniform(.06, .16)


def motor():
    """Motor bebek sederhana buatan sendiri, hadap +Y."""
    for y in (-.62, .62):
        k.lathe([(.18, -.035), (.27, -.05), (.29, 0), (.27, .05), (.18, .035)], m("karet#111113"), 14, 'X', (0, y, .29))
        k.lathe([(0, -.03), (.17, -.02), (.17, .02), (0, .03)], m("logam#a8acb0"), 10, 'X', (0, y, .29))
    c, KR = "plastik#b01818", "karet#1a1a1c"
    B((0, -.32, .66), (.22, .72, .20), c, .05)
    B((0, .02, .46), (.16, .42, .16), c, .04)
    B((0, .36, .62), (.30, .08, .52), c, .03, (.28, 0, 0))
    B((0, -.30, .80), (.24, .74, .09), KR, .03)
    B((0, -.02, .33), (.20, .30, .22), "logam#6a6e74", .03)
    B((0, .47, .95), (.22, .16, .18), c, .04)
    B((0, .555, .95), (.13, .02, .10), "plastik#f0f0e8")
    B((0, -.70, .70), (.12, .04, .07), "plastik#c01010")
    T([(-.30, .38, 1.08), (-.08, .43, 1.03), (.08, .43, 1.03), (.30, .38, 1.08)], .016, KR, 5)
    for s in (-1, 1):
        T([(s * .07, .43, .98), (s * .07, .62, .29)], .022, "logam#b8bcc0", 5)
        T([(s * .22, .40, 1.07), (s * .27, .40, 1.24)], .007, KR, 3)
        B((s * .27, .40, 1.27), (.11, .02, .07), KR)
        T([(s * .08, -.62, .29), (s * .09, -.5, .62)], .02, "logam#8a8e94", 4)
    T([(.10, .1, .24), (.12, -.4, .26), (.12, -.75, .32)], .035, "logam#9a9ea4", 6)
    B((0, .62, .60), (.10, .34, .03), c, .01)
    B((0, -.66, .58), (.12, .30, .03), KR, .01)
    T([(-.05, -.1, .25), (-.20, -.14, .02)], .012, "logam#6a6e74", 3)


def gerobak():
    """Gerobak jajanan dorong."""
    for s in (-1, 1):
        k.lathe([(0, -.03), (.26, -.03), (.30, 0), (.26, .03), (0, .03)], m("karet#1a1a1c"), 14, 'X', (s * .55, -.35, .30))
    BB(-.55, .55, -.8, .8, .45, 1.0, "papan#d8a040")
    BB(-.6, .6, -.85, .85, 1.0, 1.05, "logam#c8ccd0")
    BB(-.5, .5, -.1, .75, 1.05, 1.55, "kaca_rumah")
    for x in (-.55, .55):
        for y in (-.78, .78):
            BB(x - .02, x + .02, y - .02, y + .02, 1.05, 1.95, "kayu")
    BB(-.75, .75, -1.0, 1.0, 1.95, 2.0, "seng#c04030")
    T([(-.4, -.8, .9), (-.4, -1.3, .95), (.4, -1.3, .95), (.4, -.8, .9)], .02, "logam#8a8e94", 5)
    for x in (-.5, .5):
        BB(x - .03, x + .03, .65, .71, 0, .45, "kayu")
    silinder((0, -.45, 1.05), .22, .22, "logam#a8acb0", 10)


def tumpukan_peti():
    """Peti kayu berisi apel, tertata di pinggir kebun."""
    ap = [(0, -.03), (.055, .01), (.04, .05), (0, .05)]
    for i, h in enumerate((3, 4, 2, 3)):
        for j in range(h):
            x, z = -1.0 + i * .66, j * .32
            BB(x - .29, x + .29, -.22, .22, z, z + .30, "papan", 0)
            if j == h - 1:
                for q in range(6):
                    k.lathe(ap, m("plastik#" + ("b8161a" if q % 3 else "d0481e")), 6, 'Z', (x - .19 + (q % 3) * .19, -.10 + (q // 3) * .20, z + .32))
    for i in range(3):
        x = -1.1 + i * .8
        k.lathe([(.18, 0), (.25, .26), (.23, .27), (.20, .20), (0, .20)], m("papan_tua"), 10, 'Z', (x, .75, 0))
        for q in range(5):
            t = q * 1.257
            k.lathe(ap, m("plastik#b8161a"), 6, 'Z', (x + .11 * math.cos(t), .75 + .11 * math.sin(t), .24))


def tumpukan_sayur():
    for i, h in enumerate((2, 3, 2)):
        for j in range(h):
            x, z = -.8 + i * .75, j * .30
            BB(x - .32, x + .32, -.24, .24, z, z + .28, "plastik#2f7a4a")
            if j == h - 1:
                c = ["4f9a34", "e07a1a", "8fbf4a"][i]
                for q in range(6):
                    k.lathe([(0, -.05), (.10, .02), (.07, .10), (0, .12)], m("plastik#" + c), 7, 'Z', (x - .19 + (q % 3) * .19, -.11 + (q // 3) * .22, z + .28))


def bangku_jalan():
    BB(-.8, .8, -.2, .2, .42, .47, "papan")
    BB(-.8, .8, -.24, -.20, .62, .85, "papan")
    for x in (-.65, .65):
        BB(x - .03, x + .03, -.22, .18, 0, .42, "logam#3a3e44")
        BB(x - .03, x + .03, -.24, -.2, .42, .85, "logam#3a3e44")


def umbul():
    """Umbul-umbul bambu merah putih."""
    T([(0, 0, 0), (0, 0, 3.6), (.25, 0, 4.4), (.75, 0, 4.7)], .025, "polos#c8b060", 5)
    q = [(.04, 0, 1.0), (.42, .05, 1.0), (.55, 0, 4.4), (.05, 0, 3.8)]
    poli([q, q[::-1]], "kain#e03828")
    for e in (.006, -.006):
        q = [(.05, e, 2.0), (.45, .05 + e, 2.0), (.48, .03 + e, 2.6), (.05, e, 2.6)]
        poli([q if e < 0 else q[::-1]], "kain#f4f0e0")


ALL = {n: globals()[n] for n in ("rumah_c", "rumah_d", "rumah_e", "kios", "sekolah", "masjid", "tiang_bendera", "gawang", "jembatan_gantung", "kandang", "jemuran",
                                 "motor", "gerobak", "tumpukan_peti", "tumpukan_sayur", "bangku_jalan", "umbul")}
for n in WHICH or ALL:
    reset()
    ALL[n]()
    simpan(n, OUT)
print("SELESAI")
