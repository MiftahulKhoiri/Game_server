"""Versi jauh (puluhan segitiga) bangunan yang jumlahnya banyak; ditampilkan mulai puluhan meter. Nama = model asli + "_j".
Pakai: blender -b -P bangunan_jauh.py -- <folder>"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bg_dasar import B, BB, atap_miring, poli, reset, simpan

OUT = sys.argv[sys.argv.index("--") + 1:][0]
PUTIH = "polos#f0ede4"


def bidang(x0, x1, y, z0, z1, mat, muka=1):
    v = [(x1, y, z0), (x0, y, z0), (x0, y, z1), (x1, y, z1)]
    poli([v if muka > 0 else v[::-1]], mat)


def pelana_j(W, D0, D1, z, naik, mat, t=.6, dinding="dinding"):
    ym, zb = (D0 + D1) / 2, z - naik / ((D1 - D0) / 2) * t
    for y in (D1 + t, D0 - t):
        atap_miring((-W - t, ym, z + naik), (W + t, ym, z + naik), (W + t, y, zb), (-W - t, y, zb), mat)
    for x, f in ((-W, -1), (W, 1)):
        q = [(x, D0, z), (x, D1, z), (x, ym, z + naik - .1)]
        poli([q if f > 0 else q[::-1]], dinding)


def limas_j(W, D, z, naik, mat, t=.7):
    r, X, Y, zb, zt = max(W - D * .85, .1), W + t, D + t, z - naik / D * t, z + naik
    atap_miring((-r, 0, zt), (r, 0, zt), (X, Y, zb), (-X, Y, zb), mat)
    atap_miring((-r, 0, zt), (r, 0, zt), (X, -Y, zb), (-X, -Y, zb), mat)
    for s in (-1, 1):
        atap_miring((s * r, 0, zt), (s * r, 0, zt), (s * X, -Y, zb), (s * X, Y, zb), mat)


def rumah(W, D, z0, H, atap, naik, limas, teras=1.9, dinding="dinding", jdl=((-2.0, 1.5), (2.0, 1.5)), kusen=PUTIH, melintang=False):
    if z0 > .1:
        BB(-W, W, -D, D, 0, z0, "batu#a8a49c")
    BB(-W, W, -D, D, z0, H, dinding)
    for x, w in jdl:
        bidang(x - w / 2 - .1, x + w / 2 + .1, D + .02, z0 + .8, z0 + 2.2, kusen)
        bidang(x - w / 2, x + w / 2, D + .05, z0 + .9, z0 + 2.1, "jendela_nyala")
    bidang(-.45, .45, D + .03, z0, z0 + 2.1, "papan_tua")
    if melintang:
        zb = H - naik / W * .6
        for s in (-1, 1):
            atap_miring((0, D + .6, H + naik), (0, -D - .6, H + naik), (s * (W + .6), -D - .6, zb), (s * (W + .6), D + .6, zb), atap)
        poli([[(W, D, H), (-W, D, H), (0, D, H + naik - .1)]], dinding)
    elif limas:
        limas_j(W, D, H, naik, atap)
    else:
        pelana_j(W, -D, D, H, naik, atap, .6, dinding)
    if teras:
        atap_miring((-W - .3, D + .2, H - .02), (W + .3, D + .2, H - .02), (W + .3, D + teras, H - .5), (-W - .3, D + teras, H - .5), atap)
        for x in (-W + .1, W - .1):
            BB(x - .07, x + .07, D + teras - .25, D + teras - .12, z0, H - .45, kusen)


def ruko(lantai, isi, gaya, atap="dak"):
    W, D, H = 4.8, 5.2, 3.7
    T = H + (lantai - 1) * 3.2
    BB(-W, W, -D, D, 0, T, "dinding")
    for x, f in ((-W - .02, -1), (W + .02, 1)):
        v = [(x, -D, .12), (x, D, .12), (x, D, T), (x, -D, T)]
        u = [(p[1] + D + 0, p[2]) for p in v]
        poli([v if f > 0 else v[::-1]], "samping", [u if f > 0 else u[::-1]])
    v = [(W, -D - .02, .12), (-W, -D - .02, .12), (-W, -D - .02, T), (W, -D - .02, T)]
    poli([v], "samping", [[(W - p[0], p[2]) for p in v]])
    if atap == "dak":
        BB(-W - .04, W + .04, -D - .04, D + .1, T, T + .85, "dinding")
        BB(1.4, 3.8, -4.4, -1.6, T + .85, T + 2.3, "dinding")
    else:
        pelana_j(W, -D, D, T, 2.0, "genteng", .5)
    for i, x in enumerate((-W / 2, W / 2)):
        bidang(x - 2.05, x + 2.05, D + .02, .15, 2.75, "seng#9aa4aa" if (isi + i) % 3 == 0 else "jendela_nyala")
        c = ("d83a2c", "2a6ab0", "e0a020", "2f8a5a", "7a3a8a", "e86a1a")[(isi * 2 + i) % 6]
        bidang(x - 2.15, x + 2.15, D + .2, 2.9, 3.62, "plastik#" + c)
        v = [(x - 2.2, D + .16, 2.92), (x + 2.2, D + .16, 2.92), (x + 2.2, D + 1.45, 2.48), (x - 2.2, D + 1.45, 2.48)]
        poli([v, v[::-1]], "kain#" + "".join("%02x" % ((int(c[j:j + 2], 16) + 238) // 2) for j in (0, 2, 4)))
    for l in range(1, lantai):
        z = H + (l - 1) * 3.2
        bidang(-W, W, D + .1, z - .12, z + .06, PUTIH)
        if gaya == 1:
            for x in (-W / 2, W / 2):
                bidang(x - 2.1, x + 2.1, D + .05, z + .75, z + 2.45, "jendela_nyala")
        elif gaya == 0:
            for x in (-3.4, -1.4, 1.4, 3.4):
                bidang(x - .72, x + .72, D + .03, z + .78, z + 2.42, PUTIH)
                bidang(x - .62, x + .62, D + .06, z + .88, z + 2.32, "jendela_nyala")
        else:
            for x in (-W / 2, W / 2):
                bidang(x - 1.35, x + 1.35, D + .05, z + .5, z + 2.4, "jendela_nyala")
                if gaya == 2:
                    for j in range(5):
                        bidang(x - 2.0 + j * .98, x - 1.88 + j * .98, D + .24, z + .3, z + 2.8, "papan#b8804a")
    for x in (-W, 0, W):
        bidang(x - .15, x + .15, D + .15, 0, T, PUTIH)


D = {
    "ruko_a": lambda: ruko(2, 0, 0), "ruko_b": lambda: ruko(3, 1, 1), "ruko_c": lambda: ruko(3, 2, 2), "ruko_d": lambda: ruko(2, 4, 3, "genteng"), "ruko_e": lambda: ruko(4, 5, 0),
    "rumah_a": lambda: rumah(4.4, 3.4, .35, 3.45, "genteng", 2.0, True, 2.4, jdl=((-2.6, 1.3), (2.6, 1.3)), kusen="kayu"),
    "rumah_b": lambda: rumah(3.8, 4.0, .30, 3.3, "genteng_tua", 1.9, False, 0, jdl=((1.7, 1.8),), kusen="kayu", melintang=True),
    "rumah_d": lambda: rumah(3.3, 2.8, .5, 3.0, "genteng_tua", 2.0, True, 2.0, "papan#e0cfa8", ((-1.9, 1.1), (2.0, 1.1)), "kayu"),
    "rumah_n": lambda: rumah(3.4, 2.9, .95, 3.65, "seng#c8b09a", 1.35, False, 2.1, jdl=((1.7, 1.3), (-2.4, .9))),
    "rumah_p": lambda: rumah(3.5, 3.0, .4, 3.0, "genteng", 1.7, True, 2.0, jdl=((-2.1, 1.2), (2.1, 1.2))),
}
for n, f in D.items():
    reset()
    f()
    simpan(n + "_j", OUT, .8, .4)
