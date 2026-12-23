"""Bangunan & benda peta Pantai & Pelabuhan, ORISINAL (Blender, prosedural).
Pakai: blender -b -P bangunan_pantai.py -- <folder> [nama...]. Papan nama diganti sesuai tempat saat peta dibangun."""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kd_dasar as k
from bg_dasar import (B, BB, T, karung, limasan, m, papan_nama, pelana, poli, reset, sandar, silinder, simpan)

a = sys.argv[sys.argv.index("--") + 1:]
OUT, WHICH = a[0], a[1:]
R = random.Random(23)
PUTIH = "polos#f0ece0"
BIRU = "polos#2f6f9a"
PERAHU = ["1f6fa8", "c8382a", "e0a020", "2a8a5a", "e8e4d8", "d8642a"]


def jdl(x, y, z, w, h, muka=1, warna=PUTIH):
    B((x, y + muka * .02, z), (w + .16, .06, h + .16), warna)
    for s in (-1, 1):
        B((x + s * w / 4, y + muka * .06, z), (w / 2 - .05, .02, h - .04), "jendela_nyala")


def jdl_x(x, y, z, w, h, muka=1, warna=PUTIH):
    B((x + muka * .02, y, z), (.06, w + .16, h + .16), warna)
    for s in (-1, 1):
        B((x + muka * .06, y + s * w / 4, z), (.02, w / 2 - .05, h - .04), "jendela_nyala")


def ptu(x, y, z, warna="papan_tua", w=.9, h=2.05):
    B((x, y + .02, z + h / 2 + .03), (w + .18, .07, h + .06), PUTIH)
    B((x, y + .06, z + h / 2), (w, .03, h), warna)


def tangga(x, y0, y1, z, w=1.1, n=4):
    for i in range(n):
        f = (i + .5) / n
        B((x, y0 + (y1 - y0) * f, z * (1 - f) + .02), (w, abs(y1 - y0) / n + .04, .06), "papan")


def pelampung(c, r=.16, w="d8501a"):
    k.lathe([(0, -r), (r * .7, -r * .7), (r, 0), (r * .7, r * .7), (0, r)], m("plastik#" + w), 8, 'Z', c)


def jaring(x0, x1, y, z0, z1, warna="2f7f7a"):
    """Jaring tergantung: helai tegak dan mendatar tipis."""
    n = max(4, int((x1 - x0) / .28))
    for i in range(n + 1):
        x = x0 + (x1 - x0) * i / n
        z = z0 + .25 * abs(math.sin(i * 1.3))
        B((x, y + .03 * math.sin(i * 2.1), (z + z1) / 2), (.03, .012, z1 - z), "kain#" + warna)
    for j in range(4):
        B(((x0 + x1) / 2, y, z1 - (z1 - z0) * .8 * j / 3), (x1 - x0, .012, .03), "kain#" + warna)


def ikan(c, l=.34, rz=0.0, w="9fb4c0"):
    x, y, z = c
    ca, sa = math.cos(rz), math.sin(rz)

    def p(u, v, h):
        return (x + ca * u - sa * v, y + sa * u + ca * v, z + h)
    r = l * .17
    poli([[p(-l * .5, 0, .01), p(-l * .1, -r, .01), p(-l * .1, 0, r * .8)], [p(-l * .5, 0, .01), p(-l * .1, 0, r * .8), p(-l * .1, r, .01)],
          [p(-l * .1, -r, .01), p(l * .34, -r * .25, .01), p(l * .34, 0, r * .35), p(-l * .1, 0, r * .8)],
          [p(-l * .1, r, .01), p(-l * .1, 0, r * .8), p(l * .34, 0, r * .35), p(l * .34, r * .25, .01)],
          [p(l * .32, 0, .02), p(l * .5, -r * .9, .02), p(l * .5, r * .9, .02)]], "plastik#" + w)


def peti_ikan(c, w=.7, d=.5, h=.26, isi=5, warna="e8ecec"):
    x, y, z = c
    B((x, y, z + h * .5), (w, d, h), "plastik#" + warna)
    B((x, y, z + h * .5 + .005), (w - .08, d - .08, h), "plastik#e4f0f4")
    for i in range(isi):
        ikan((x + R.uniform(-.06, .06), y - d * .32 + i * d * .64 / max(isi - 1, 1), z + h + .005), w * .72, R.uniform(-.2, .2) + (math.pi if i % 2 else 0), R.choice(["8fa8b8", "b8a090", "c87868", "7f98b0"]))


def rumah_n():
    """Rumah panggung nelayan dari papan bercat, atap seng, jaring dijemur di pagar."""
    W, D, Z, H = 3.4, 2.9, .95, 3.65
    for x in (-W + .2, 0, W - .2):
        for y in (-D + .2, 0, D - .2, D + 1.7):
            silinder((x, y, -.3), .11, Z + .3, "kayu", 7)
    BB(-W - .1, W + .1, -D - .1, D + 1.9, Z - .1, Z, "papan")
    BB(-W, W, -D, D, Z, H, "dinding")
    for i in range(9):      # bilah papan
        BB(-W - .015, W + .015, -D - .015, D + .015, Z + .28 + i * .29, Z + .30 + i * .29, "polos#5a6a70")
    ptu(-.5, D, Z, "papan#3a6a80")
    jdl(1.7, D, Z + 1.35, 1.3, 1.1)
    jdl(-2.4, D, Z + 1.35, .9, 1.1)
    for s in (-1, 1):
        jdl_x(s * W, -.2, Z + 1.35, 1.1, 1.0, s)
    pelana(-W, W, -D, D, H, 1.35, "seng#c8b09a", .6, "papan")
    sandar(-W - .3, W + .3, D + .25, D + 2.1, H - .02, H - .5, "seng#c8b09a")
    for x in (-W + .1, -1.4, .6, W - .1):
        BB(x - .05, x + .05, D + 1.72, D + 1.82, Z, H - .42, "kayu")
    for z in (.45, .85):
        BB(-W, -1.4, D + 1.74, D + 1.80, Z + z, Z + z + .06, PUTIH)
        BB(.6, W, D + 1.74, D + 1.80, Z + z, Z + z + .06, PUTIH)
    jaring(.7, W - .1, D + 1.86, Z + .05, Z + .92)
    tangga(-.4, D + 1.9, D + 3.0, Z, 1.2)
    for i in range(4):
        pelampung((-W + .3 + i * .33, D + 1.86, Z + .62 - (i % 2) * .1), .13, R.choice(["d8501a", "e8c020", "e8e4d8"]))


def rumah_p():
    """Rumah pesisir plester berwarna cerah dengan beranda berpagar kayu."""
    W, D, H = 3.5, 3.0, 3.0
    BB(-W - .1, W + .1, -D - .1, D + 1.8, 0, .4, "beton")
    BB(-W, W, -D, D, .4, H, "dinding")
    BB(-W - .02, W + .02, -D - .02, D + .02, .4, .75, "polos#3f7f98")
    ptu(0, D, .4, "papan#2f6a86")
    for x in (-2.1, 2.1):
        jdl(x, D, 1.75, 1.2, 1.2)
        for s in (-1, 1):
            B((x + s * .86, D + .05, 1.75), (.34, .05, 1.3), "papan#2f6a86")
    for s in (-1, 1):
        jdl_x(s * W, 0, 1.75, 1.1, 1.1, s)
    limasan(-W, W, -D, D, H, 1.7, "genteng", .55)
    sandar(-W - .2, W + .2, D + .35, D + 2.0, H - .04, H - .45, "genteng")
    for x in (-W + .1, -1.1, 1.1, W - .1):
        BB(x - .07, x + .07, D + 1.6, D + 1.74, .4, H - .4, PUTIH)
    for s in (-1, 1):
        for i in range(6):
            x = s * (1.25 + i * .4)
            BB(x - .03, x + .03, D + 1.64, D + 1.70, .4, 1.2, PUTIH)
        BB(min(s * 1.1, s * W), max(s * 1.1, s * W), D + 1.63, D + 1.71, 1.2, 1.28, PUTIH)
    BB(-.9, .9, D + 1.8, D + 2.2, 0, .2, "beton")
    for x in (-3.0, 3.0):
        silinder((x, D + 2.15, 0), .2, .35, "polos#b0603a", 9, .26)
        for i in range(5):
            B((x, D + 2.15, .6), (.5, .02, .22), "polos#4f8a3a", 0, (.5, 0, i * 1.26))


def tpi():
    """Tempat pelelangan ikan: aula terbuka, lantai ubin, peti ikan dan timbangan."""
    W, D, H = 10.5, 5.6, 4.2
    BB(-W, W, -D, D, 0, .35, "ubin")
    for x in (-W + .5, -W / 2, 0, W / 2, W - .5):
        for y in (-D + .4, D - .4):
            BB(x - .2, x + .2, y - .2, y + .2, .35, H, "plester#f0ede2")
            BB(x - .22, x + .22, y - .22, y + .22, .35, 1.25, BIRU)
    BB(-W, W, -D, -D + .2, .35, 1.3, "plester#e8e4d8")
    BB(-W, -W + 3.6, -D, -D + 3.4, .35, 3.4, "plester#dfe8ea")
    jdl(-W + 1.8, -D + 3.4, 1.9, 1.7, 1.1)
    limasan(-W, W, -D, D, H, 2.7, "seng#6fa8c8", 1.0)
    BB(-W - .05, W + .05, D - .25, D - .15, H - .35, H, "plester#f0ede2")
    papan_nama(0, (0, D + 1.06, H - .35), 7.2, 1.45, False)
    for r in range(3):
        for i in range(6):
            if (i + r) % 5 == 4:
                continue
            peti_ikan((-4.6 + i * 1.5, -3.2 + r * 2.1, .35), .85, .6, .28, 5, R.choice(["e8ecec", "2f7fb0", "d85020"]))
    for i in range(3):
        for j in range(3 - i):
            B((8.0 + j * .1, -3.6 + j * .85, .55 + i * .32), (.9, .65, .30), "plastik#f0f4f4", .02)
    B((6.4, 2.6, .85), (.8, .8, .10), "logam#9aa0a6")
    T([(6.4, 2.25, .4), (6.4, 2.25, 1.9)], .06, "logam#5a6066")
    silinder((6.4, 2.31, 1.72), .26, .1, "plastik#e8e4d8", 14)
    for s in (-1, 1):
        for i in range(4):
            B((s * 4 - 3 + i * 2, 0, H - .5), (1.1, .12, .08), "jendela_nyala")
    B((-7.8, 3.6, .75), (1.7, .8, .8), "papan")


def pasar_ikan():
    """Pasar ikan: dua deret meja berkeramik di bawah atap seng berwarna, lampu gantung."""
    W, D, H = 13.5, 6.0, 3.7
    BB(-W, W, -D, D, 0, .28, "ubin")
    for x in (-W + .4, -W / 3, W / 3, W - .4):
        for y in (-D + .4, 0, D - .4):
            silinder((x, y, .28), .13, H - .28, "polos#3f7f98", 9)
    for y in (-3.0, 3.0):
        pelana(-W, W, y - 3.0, y + 3.0, H, 1.35, "seng#8fc0d0" if y < 0 else "seng#d8a88a", .45)
    T([(-W - .3, 0, H - .05), (W + .3, 0, H - .05)], .12, "logam#8a8e94", 6)
    tenda = ["2f7fb0", "d85020", "e0b030", "3a9a6a", "c83a5a"]
    for y, f in ((-3.2, -1), (3.4, 1)):
        for i in range(8):
            x = -11.6 + i * 3.3
            B((x, y, .72), (2.7, 1.2, .9), "ubin")
            B((x, y, 1.2), (2.8, 1.3, .06), "plastik#e8f0f2")
            for q in range(4):
                for z in range(2):
                    ikan((x - 1.0 + q * .66, y - .3 + z * .6, 1.23), .52, R.uniform(-.3, .3) + math.pi / 2 * f, R.choice(["8fa8b8", "c87868", "7f98b0", "b8a090", "d8b8a0"]))
            B((x, y + f * .68, 1.0), (2.7, .03, .55), "kain#" + tenda[(i + (f > 0) * 2) % 5])
            B((x, y - .2, H - .95), (.24, .24, .20), "jendela_nyala")
            T([(x, y - .2, H - .85), (x, y - .2, H + .6)], .012, "karet#202024", 4)
    papan_nama(1, (0, D + .32, H + .55), 7.4, 1.5, False)
    for i in range(5):
        peti_ikan((-W + 1.2 + i * 1.0, D - .7, .28), .8, .55, .28, 4, "2f7fb0")


def toko_alat():
    """Toko alat laut: etalase terbuka penuh gulungan tali, jaring, pelampung, dan dayung."""
    W, D, H = 5.2, 3.2, 3.5
    BB(-W, W, -D, D, 0, .2, "beton")
    BB(-W, W, -D, -D + .15, .2, H, "dinding")
    for s in (-1, 1):
        BB(s * W - (.15 if s > 0 else 0), s * W + (.15 if s < 0 else 0), -D, D, .2, H, "dinding")
    BB(-W, W, D - .2, D, 2.7, H + .9, "papan#4f8aa0")
    pelana(-W, W, -D, D, H, 1.2, "seng#b8c4c8", .4, "dinding")
    papan_nama(2, (0, D + .12, H + .25), 6.8, 1.35, False)
    sandar(-W - .1, W + .1, D, D + 1.9, 2.75, 2.3, "seng#b8c4c8")
    for x in (-W + .1, W - .1):
        T([(x, D + 1.75, 0), (x, D + 1.75, 2.35)], .05, "logam#8a8e94")
    for z in (.7, 1.4, 2.1):
        BB(-W + .2, W - .2, -D + .15, -D + .75, z, z + .05, "papan")
        for i in range(12):
            x = -W + .6 + i * .82
            c = R.choice(["d8501a", "e8c020", "2f7fb0", "3a9a6a", "e8e4d8"])
            if (i + int(z * 3)) % 3:
                silinder((x, -D + .45, z + .05), .20, .28, "kain#" + c, 9)
            else:
                pelampung((x, -D + .45, z + .22), .17, c)
    for i in range(6):
        jaring(-W + .5 + i * 1.6, -W + 1.7 + i * 1.6, D - .35 - (i % 2) * .5, 1.2, 2.65, R.choice(["2f7f7a", "3a7ab0", "3a8a4a"]))
    for i in range(5):      # dayung bersandar
        T([(-W + .5 + i * .25, D + .5, .1), (-W + .4 + i * .25, D + .05, 2.2)], .03, "kayu", 6)
        B((-W + .5 + i * .25, D + .5, .35), (.18, .05, .6), "papan")
    for i in range(3):      # gulungan tali tambang
        for r in range(4):
            k.lathe([(.22, 0), (.42, 0), (.42, .13), (.22, .13)], m("kain#c8a868"), 12, 'Z', (2.4 + i * .95, D + .75, .1 + r * .13))
    B((-1.0, 1.0, .65), (2.4, .7, .95), "papan")


def rm_laut():
    """Rumah makan terbuka beratap ijuk tinggi, meja kayu, lampion."""
    W, D, H = 8.6, 5.4, 3.0
    BB(-W, W, -D, D, 0, .4, "papan")
    BB(-W - .1, W + .1, -D - .1, D + .1, 0, .3, "batu")
    for x in (-W + .4, -W / 3, W / 3, W - .4):
        for y in (-D + .4, D - .4):
            silinder((x, y, .4), .15, H - .3, "kayu", 8)
    limasan(-W, W, -D, D, H, 4.0, "kulit_kelapa#d8b888", 1.1)
    for i in range(2):
        BB(-W, -W / 3, -D, -D + .12, .4, 2.6, "papan")
        BB(-W, -W + .12, -D, 0, .4, 2.6, "papan")
    B((-6.0, -2.6, .95), (3.4, .7, 1.05), "papan_tua")
    for x, y in ((-3.6, 2.6), (0, 2.6), (3.6, 2.6), (0, -1.2), (3.6, -1.2), (6.6, .8)):
        B((x, y, 1.12), (1.7, .95, .07), "papan")
        for s in (-1, 1):
            B((x + s * .65, y, .75), (.1, .7, .7), "kayu")
            B((x, y + s * .85, .85), (1.7, .34, .06), "papan")
            for t in (-1, 1):
                B((x + t * .7, y + s * .85, .62), (.08, .28, .44), "kayu")
        B((x, y, 2.55), (.30, .30, .34), "jendela_nyala")
        T([(x, y, 2.7), (x, y, 4.2)], .012, "karet#202024", 4)
        silinder((x - .4, y, 1.155), .15, .03, "plastik#f0f0ea", 10)
        ikan((x + .35, y, 1.16), .4, .4, "c8783a")
    papan_nama(3, (3.9, D + 2.2, 2.9), 5.0, 1.15)
    for i in range(12):      # lampu hias
        x = -W + i * 2 * W / 11
        B((x, D + .9, 2.55 - .16 * math.sin(i * math.pi / 11 * 3) ** 2), (.12, .12, .15), "jendela_nyala")
    tangga(0, D, D + .8, .4, 2.4, 2)


def kantor_pelabuhan():
    """Kantor pelabuhan dua lantai dengan ruang pantau berkaca di atasnya."""
    W, D, H = 7.0, 3.6, 3.3
    BB(-W - .2, W + .2, -D - .2, D + 1.8, 0, .3, "beton")
    BB(-W, W, -D, D, .3, H * 2, "plester#f0efe8")
    BB(-W - .05, W + .05, -D - .05, D + .05, .3, 1.1, "polos#2a6a94")
    BB(-W - .1, W + .1, -D - .1, D + 1.5, H, H + .18, "plester#dfe4e6")
    for x in (-5.4, -3.4, 3.4, 5.4):
        jdl(x, D, 2.0, 1.4, 1.2, 1, "polos#2a6a94")
    for x in (-5.4, -3.2, -1.0, 1.0, 3.2, 5.4):
        jdl(x, D, H + 1.75, 1.5, 1.3, 1, "polos#2a6a94")
    for s in (-1, 1):
        for z in (2.0, H + 1.75):
            for y in (-1.6, 1.6):
                jdl_x(s * W, y, z, 1.3, 1.2, s, "polos#2a6a94")
    B((0, D + .05, 1.45), (2.4, .08, 2.3), "kaca_rumah")
    for x in (-W + .2, -2.0, 2.0, W - .2):
        BB(x - .12, x + .12, D + 1.2, D + 1.44, .3, H, "plester#f0efe8")
    BB(-W - .3, W + .3, -D - .3, D + .3, H * 2, H * 2 + .25, "beton")
    BB(2.2, 6.2, -2.4, 1.8, H * 2 + .25, H * 2 + 1.1, "plester#f0efe8")
    BB(2.1, 6.3, -2.5, 1.9, H * 2 + 1.1, H * 2 + 2.3, "jendela_nyala")
    for x in (2.1, 4.2, 6.3):
        for y in (-2.5, 1.9):
            BB(x - .07, x + .07, y - .07, y + .07, H * 2 + 1.1, H * 2 + 2.3, PUTIH)
    BB(1.7, 6.7, -2.9, 2.3, H * 2 + 2.3, H * 2 + 2.5, "polos#2a6a94")
    T([(4.2, 0, H * 2 + 2.5), (4.2, 0, H * 2 + 6.2)], .06, "logam#d8dadd", 7)
    for i, w in enumerate(("c83028", "e8e4d8", "2a6ab0")):
        B((4.75, 0, H * 2 + 5.8 - i * .42), (1.0, .03, .36), "kain#" + w)
    papan_nama(4, (0, D + 1.62, H + .75), 7.6, 1.35, False)


def gudang_laut():
    """Gudang dingin: panel logam putih-biru, pintu rol besar, landasan bongkar."""
    W, D, H = 11.0, 6.2, 6.2
    BB(-W, W, -D, D + 1.6, 0, .25, "beton")
    BB(-W, W, -D, D, .25, H, "seng#e4eaec")
    BB(-W - .04, W + .04, -D - .04, D + .04, H - 1.3, H - .7, "polos#1f6f9a")
    for x in (-7.2, 0, 7.2):
        B((x, D + .04, 2.35), (4.2, .10, 4.2), "seng#5f8fa8")
        B((x, D + .06, 4.55), (4.6, .24, .28), "logam#8a8e94")
        for s in (-1, 1):
            B((x + s * 2.3, D + .10, 1.0), (.22, .30, 1.6), "polos#e0b020")
        B((x, D + .5, 5.0), (.9, .4, .12), "jendela_nyala")
    pelana(-W, W, -D, D, H, 1.7, "seng#c8d4d8", .35, "seng#e4eaec")
    papan_nama(5, (0, D + .22, H + .15), 7.4, 1.5, False)
    for i in range(4):
        for j in range(3 - i % 2):
            B((-W + 1.2 + i * 1.15, D + 1.0, .62 + j * .72), (1.0, .8, .68), "plastik#eef2f2", .02)
    for x in (-3.4, 3.6):
        B((x, D + .9, .42), (1.3, 1.1, .16), "papan_tua")
        B((x, D + .9, .95), (1.15, 1.0, .9), "papan", .01)
    for x in (-5, 5):
        B((x, 0, H + 1.75), (1.6, 1.6, .9), "logam#b8bcc0")
        silinder((x, 0, H + 2.2), .6, .08, "logam#5a6066", 12)


def koperasi():
    """Koperasi garam: bangunan tembok panjang, karung garam putih bertumpuk di beranda."""
    W, D, H = 7.2, 3.6, 3.6
    BB(-W - .1, W + .1, -D - .1, D + 2.4, 0, .3, "ubin")
    BB(-W, W, -D, D, .3, H, "plester#dcebe6")
    BB(-W - .02, W + .02, -D - .02, D + .02, .3, 1.0, "polos#2f8a7a")
    for x in (-5.2, 2.2, 5.2):
        jdl(x, D, 2.0, 1.6, 1.3)
    B((-1.6, D + .03, 1.6), (3.0, .08, 2.6), "seng#8fb0b0")
    limasan(-W, W, -D, D, H, 2.2, "genteng", .7)
    sandar(-W - .2, W + .2, D + .3, D + 2.7, H - .05, H - .6, "seng#c8d4d0")
    for x in (-W + .2, -3.6, 0, 3.6, W - .2):
        silinder((x, D + 2.3, .3), .09, H - .85, "polos#f0ece0", 8)
    papan_nama(6, (0, D + 2.72, H + .15), 6.8, 1.3, False)
    for i in range(6):
        for j in range(3 - i % 2):
            B((3.0 + (i % 3) * .95, D + .55 + (i // 3) * .75, .44 + j * .24), (.9, .62, .24), "kain#f2f2ee", .08)
    B((-4.6, D + 1.3, .75), (1.0, .7, .9), "papan")
    silinder((-4.6, D + 1.3, 1.2), .22, .06, "logam#9aa0a6", 12)


def tumpuk_garam(c, r=1.1, h=1.0):
    k.lathe([(r, 0), (r * .72, h * .36), (r * .34, h * .78), (0, h)], m("polos#f4f6f6"), 12, 'Z', c)


def gundukan():
    tumpuk_garam((0, 0, 0), 1.2, 1.05)


def pondok_garam():
    """Gubuk petambak: dinding anyaman, atap rumbia, gundukan garam di depan."""
    W, D, H = 4.2, 2.6, 2.7
    BB(-W, W, -D, D, 0, .2, "beton")
    BB(-W, W, -D, -D + .1, .2, H, "papan#e0cfa8")
    for s in (-1, 1):
        BB(s * W - (.1 if s > 0 else 0), s * W + (.1 if s < 0 else 0), -D, D * .4, .2, H, "papan#e0cfa8")
    for x in (-W + .1, 0, W - .1):
        silinder((x, D - .1, 0), .09, H, "kayu", 7)
    pelana(-W, W, -D, D, H, 1.7, "kulit_kelapa#d0b080", .8, "papan#e0cfa8")
    for i in range(8):
        B((-W + .8 + (i % 4) * .95, -1.4 + (i // 4) * .7, .36), (.9, .6, .28), "kain#f2f2ee", .08)
    for i in range(4):
        tumpuk_garam((-6.4 + i * 4.3, D + 2.6 + (i % 2) * .7, 0), 1.25, 1.1)
    for i in range(3):
        T([(W - .4, D - .3 + i * .1, .1), (W - .2 + i * .15, D - .1, 2.1)], .025, "kayu", 6)
        B((W - .4, D - .3 + i * .1, .15), (.7, .05, .22), "papan")
    papan_nama(7, (-W - 1.6, D + 4.4, 2.0), 3.6, .85)


def kelapa_tumpuk(cx, cy, r, h, n, w=("7a5a34", "8a6a3a", "5f8a34", "6a4a2c")):
    for i in range(n):
        t = i / n
        rr = r * (1 - t) ** .6
        an = i * 2.4
        k.lathe([(0, -.13), (.13, 0), (.10, .12), (0, .16)], m("polos#" + R.choice(w)), 7, 'Z', (cx + rr * math.cos(an), cy + rr * math.sin(an), .12 + h * t))


def pondok_kelapa():
    """Pondok kebun kelapa: lumbung terbuka, tumpukan kelapa, keranjang."""
    W, D, H = 4.8, 2.8, 3.0
    BB(-W, W, -D, D, 0, .15, "tanah")
    for x in (-W + .1, 0, W - .1):
        for y in (-D + .1, D - .1):
            silinder((x, y, 0), .11, H, "kulit_kelapa", 8)
    BB(-W, W, -D, -D + .08, .15, 2.2, "papan_tua")
    pelana(-W, W, -D, D, H, 1.8, "kulit_kelapa#d0b080", .9)
    kelapa_tumpuk(-2.4, -.5, 1.7, 1.1, 60)
    kelapa_tumpuk(2.4, -.6, 1.6, .9, 48, ("5f8a34", "7a9a3a", "6a8a30"))
    kelapa_tumpuk(-6.6, 3.4, 1.4, .8, 40)
    for i in range(3):
        k.lathe([(0, 0), (.28, 0), (.36, .34), (.33, .34), (.26, .05)], m("polos#a8803e"), 12, 'Z', (.2 + i * .85, 2.2, .1))
        kelapa_tumpuk(.2 + i * .85, 2.2, .2, .4, 6)
    papan_nama(8, (-W - 1.0, D + 5.4, 2.1), 4.0, .95)


def pondok_rumput():
    """Pondok rumput laut + para-para bambu penjemur berisi rumput laut merah kecokelatan."""
    W, D, H = 4.0, 2.4, 2.8
    BB(-W, W, -D, D, 0, .2, "beton")
    BB(-W, W, -D, D * .3, .2, H, "papan#8fc0c0")
    ptu(-1.2, D * .3, .2, "papan_tua")
    jdl(1.4, D * .3, 1.6, 1.3, 1.0)
    pelana(-W, W, -D, D, H, 1.3, "seng#a8b8bc", .5, "papan#8fc0c0")
    for x in (-W + .1, W - .1):
        silinder((x, D - .1, 0), .08, H, "kayu", 7)
    for q, (x0, y0) in enumerate(((-13.0, -2.4), (-13.0, 1.4), (6.2, -2.4), (6.2, 1.4))):
        for i in range(4):
            for y in (y0, y0 + 2.4):
                silinder((x0 + i * 2.2, y, 0), .05, .85, "polos#a8a050", 6)
        BB(x0 - .2, x0 + 6.8, y0 - .1, y0 + 2.5, .85, .89, "papan#c8b878")
        for i in range(34):
            B((x0 + .1 + R.random() * 6.4, y0 + .15 + R.random() * 2.1, .93), (R.uniform(.4, .8), R.uniform(.3, .6), .10), "polos#" + R.choice(["6a2f34", "7f3a3a", "5a3a2c", "8a4a4a", "4f5a30"]), 0, (0, 0, R.random() * 3))
    for i in range(4):
        karung((2.4 + (i % 2) * .7, D - .5 - (i // 2) * .6, .2), "kain#6f8f7a", 1.0, i)
    papan_nama(9, (0, D + 5.6, 2.1), 4.2, .95)


def rumah_mercusuar():
    """Rumah penjaga mercusuar."""
    rumah_p()
    papan_nama(10, (-6.6, 5.6, 2.0), 3.6, .85)


def mercusuar():
    """Menara suar 24 m bergaris merah-putih dengan ruang lampu kaca."""
    z = 0
    BB(-3.6, 3.6, -3.6, 3.6, -.6, .5, "batu")
    for i in range(6):
        h = 3.2
        r0, r1 = 2.35 - i * .19, 2.35 - (i + 1) * .19
        silinder((0, 0, .5 + z), r0, h, "plester#f4f2ea" if i % 2 == 0 else "plester#c8382c", 20, r1, False)
        if i in (1, 3, 5):
            an = i * 1.3
            B(((r0 - .05) * math.cos(an), (r0 - .05) * math.sin(an), .5 + z + 1.6), (.35, .35, .9), "jendela_nyala", 0, (0, 0, an))
        z += h
    z += .5
    silinder((0, 0, z), 1.95, .25, "beton", 20)
    for i in range(16):
        an = i * math.tau / 16
        T([(1.85 * math.cos(an), 1.85 * math.sin(an), z + .25), (1.85 * math.cos(an), 1.85 * math.sin(an), z + 1.2)], .025, "logam#e8e8e4", 5)
    k.lathe([(1.82, 0), (1.88, 0), (1.88, .06), (1.82, .06)], m("logam#e8e8e4"), 20, 'Z', (0, 0, z + 1.18))
    silinder((0, 0, z + .25), .95, .5, "plester#c8382c", 14)
    silinder((0, 0, z + .75), .85, 1.5, "jendela_nyala", 12)
    for i in range(6):
        an = i * math.tau / 6
        T([(.9 * math.cos(an), .9 * math.sin(an), z + .7), (.9 * math.cos(an), .9 * math.sin(an), z + 2.3)], .04, "logam#c8382c", 5)
    k.lathe([(1.25, 0), (1.05, .25), (.3, .95), (.08, 1.05), (.08, 1.6), (0, 1.6)], m("plastik#b83026"), 16, 'Z', (0, 0, z + 2.25))
    B((0, 2.36, 1.55), (1.0, .2, 2.1), "papan#2f6a86")


WARNA_PETI = ["b8402c", "2a5f8a", "3a7a4a", "c8902a", "7a7e84", "a8562a", "1f7f86"]


def satu_peti(x, y, z, w):
    """Peti kemas 6,1 m sepanjang X, dinding bergelombang."""
    B((x, y, z + 1.3), (6.06, 2.40, 2.5), "seng#" + w)
    for s in (-1, 1):
        for t in (-1, 1):
            B((x + s * 3.0, y + t * 1.17, z + 1.3), (.14, .14, 2.6), "logam#" + w)
            B((x, y + t * 1.17, z + (.07 if s < 0 else 2.53)), (6.1, .12, .14), "logam#" + w)
    for t in (-.55, -.2, .2, .55):
        T([(x + 3.06, y + t, z + .2), (x + 3.06, y + t, z + 2.4)], .025, "logam#d0d2d6", 5)


def peti_kemas(seed):
    r = random.Random(seed)
    c = r.sample(WARNA_PETI, 6)
    n = 0
    for b in range(2):
        for t in range([2, 3, 1][seed % 3] if b == 0 else [1, 2, 1][seed % 3]):
            satu_peti(r.uniform(-.1, .1), b * 2.6 - 1.3, t * 2.6, c[n % 6])
            n += 1


def derek():
    """Derek pelabuhan berkaki empat, lengan condong ke laut (+Y)."""
    K = "polos#e0a020"
    for x in (-4.5, 4.5):
        for y in (-3.5, 3.5):
            BB(x - .35, x + .35, y - .35, y + .35, .5, 12.5, K)
            B((x, y, .45), (.8, 1.8, .7), "polos#3a3e44")
            for s in (-1, 1):
                silinder((x - .2, y + s * .6, .05), .3, .3, "polos#1c1d20", 8)
        T([(x, -3.5, 1.5), (x, 3.5, 7.0)], .14, K, 6)
        T([(x, 3.5, 7.0), (x, -3.5, 12.0)], .14, K, 6)
        BB(x - .3, x + .3, -4.0, 4.0, 11.9, 12.7, K)
    for y in (-3.5, 3.5):
        BB(-4.8, 4.8, y - .3, y + .3, 12.0, 12.8, K)
    for x in (-1.3, 1.3):      # lengan rangka
        BB(x - .16, x + .16, -9.0, 24.0, 13.0, 13.4, K)
        BB(x - .12, x + .12, -8.0, 20.0, 14.8, 15.1, K)
        for i in range(12):
            y = -8.0 + i * 2.4
            T([(x, y, 13.2), (x, y + 1.2, 14.9)], .09, K, 5)
            T([(x, y + 1.2, 14.9), (x, y + 2.4, 13.2)], .09, K, 5)
    for i in range(9):
        BB(-1.4, 1.4, -8.5 + i * 4.0, -8.2 + i * 4.0, 13.0, 13.3, K)
    BB(-2.2, 2.2, -8.8, -4.6, 13.4, 16.2, "seng#e8e4d8")
    BB(-1.0, 1.0, 4.6, 6.6, 10.9, 13.0, "jendela_nyala")
    BB(-1.1, 1.1, 4.5, 6.7, 12.7, 13.1, K)
    T([(0, 0, 15.0), (0, 0, 20.5)], .22, K, 6)
    for y in (-8.5, 20.0):
        for x in (-1.2, 1.2):
            T([(0, 0, 20.4), (x, y, 15.0)], .05, "logam#8a8e94", 5)
    BB(-1.2, 1.2, 14.4, 16.4, 12.3, 13.0, "polos#3a3e44")
    for x in (-.9, .9):
        for y in (14.7, 16.1):
            T([(x, y, 12.4), (x, y, 7.4)], .03, "karet#202024", 4)
    BB(-3.0, 3.0, 14.3, 16.5, 7.1, 7.4, "polos#c83028")


def lambung(L, W, H, warna, garis, dalam="papan", haluan=.55, geladak=None, z0=0.0):
    """Lambung perahu sepanjang Y (haluan +Y): potongan melintang dihubungkan."""
    n = 12
    q = []
    for i in range(n + 1):
        t = i / n * 2 - 1
        f = (1 - abs(t) ** (2.6 if t > 0 else 4.5)) ** .8 if abs(t) < 1 else 0
        f = max(f, .02 if t > 0 else .55)
        zt = H * (1 + haluan * max(0, t) ** 2.4 + .16 * max(0, -t) ** 2)
        zb = H * .62 * max(0, t) ** 5
        y = t * L / 2
        q.append([(-W / 2 * f, y, zt), (-W / 2 * f * .97, y, zt * .74 + zb * .26), (-W / 2 * f * .72, y, zb + H * .22), (0, y, zb), (W / 2 * f * .72, y, zb + H * .22), (W / 2 * f * .97, y, zt * .74 + zb * .26), (W / 2 * f, y, zt)])
    q = [[(x, y, z + z0) for x, y, z in r] for r in q]
    for j in range(6):
        w = garis if j in (0, 5) else warna
        poli([[q[i][j], q[i][j + 1], q[i + 1][j + 1], q[i + 1][j]] for i in range(n)], "plastik#" + w)
    zg = geladak if geladak is not None else .55
    dw = "e8e0cc" if garis != "e8e4d8" else "c8d8dc"
    for i in range(n):      # lantai dalam + sisi dalam
        a, b = q[i], q[i + 1]
        za, zb = z0 + H * zg + (a[0][2] - z0 - H) * .8, z0 + H * zg + (b[0][2] - z0 - H) * .8
        poli([[(a[0][0] * .94, a[0][1], za), (a[6][0] * .94, a[0][1], za), (b[6][0] * .94, b[0][1], zb), (b[0][0] * .94, b[0][1], zb)]], dalam)
        for s in (0, 6):
            v = [(a[s][0], a[s][1], a[s][2]), (b[s][0], b[s][1], b[s][2]), (b[s][0] * .94, b[s][1], zb), (a[s][0] * .94, a[s][1], za)]
            poli([v if s else v[::-1]], "plastik#" + dw)
    t = q[0]
    poli([[t[3], t[2], t[1], t[0]], [t[6], t[5], t[4], t[3]], [t[6], t[3], t[0]]], "plastik#" + warna)
    for s in (0, 6):
        T([q[i][s] for i in range(n + 1)], .045 if L < 9 else .09, "kayu" if L < 9 else "logam#e8e4d8", 5)
    return q


def perahu_a(i=0):
    """Perahu cadik kecil."""
    lambung(6.2, .95, .62, PERAHU[i], PERAHU[(i + 4) % 6], haluan=.7)
    for y in (-1.5, 1.3):
        T([(-2.1, y, .55), (-1.0, y, .86), (1.0, y, .86), (2.1, y, .55)], .04, "polos#a8a050", 6)
    for s in (-1, 1):
        T([(s * 2.1, -2.7, .28), (s * 2.1, 0, .20), (s * 2.1, 2.7, .34)], .075, "polos#c8c070", 7)
    for y in (-1.9, 0, 1.6):
        B((0, y, .60), (.86, .24, .05), "papan")
    T([(.2, -2.6, .7), (.3, 1.9, .82)], .03, "kayu", 6)
    B((-.15, -.7, .45), (.45, .6, .2), "kain#2f7f7a", .06)


def perahu_b(i=0):
    """Kapal ikan 10 m berkabin kecil, tiang, dan lampu."""
    w = PERAHU[(i * 2 + 4) % 6]
    lambung(10.4, 2.9, 1.35, w, PERAHU[(i * 2 + 1) % 6], haluan=.75, geladak=.72)
    BB(-1.0, 1.0, -3.4, -.9, 1.0, 2.9, "papan#f0ece0")
    BB(-1.03, 1.03, -1.0, -.86, 1.9, 2.6, "kaca_rumah")
    for s in (-1, 1):
        B((s * 1.01, -2.1, 2.25), (.05, 1.6, .55), "kaca_rumah")
    BB(-1.3, 1.3, -3.8, -.4, 2.9, 3.02, "papan#" + PERAHU[(i * 2 + 1) % 6])
    T([(0, .4, 1.0), (0, .4, 6.0)], .07, "kayu", 7)
    T([(0, .4, 5.8), (0, 4.6, 2.5)], .015, "karet#202024", 4)
    T([(0, .4, 5.8), (0, -3.8, 3.1)], .015, "karet#202024", 4)
    for j in range(6):
        t = j / 5
        B((0, .4 + 4.0 * t, 5.7 - 3.0 * t), (.02, .35, .28), "kain#" + PERAHU[j % 6])
    for s in (-1, 1):
        T([(s * .5, .6, 1.2), (s * 3.2, 1.6, 4.6)], .035, "polos#a8a050", 5)
    B((.5, 1.9, 1.25), (.9, 1.1, .4), "kain#2f7f7a", .1)
    for j in range(4):
        B((-.6, 1.4 + j * .55, 1.22), (.6, .45, .3), "plastik#" + R.choice(["e8ecec", "2f7fb0"]))
    for s in (-1, 1):
        for j in range(4):
            k.lathe([(.16, -.07), (.30, -.07), (.30, .07), (.16, .07)], m("karet#1c1d20"), 9, 'X', (s * 1.46, -2.6 + j * 1.5, 1.05))


def kapal():
    """Kapal barang kecil 38 m dengan anjungan di belakang dan peti kemas di geladak."""
    lambung(38, 8.4, 4.4, "24506e", "b83a2c", "logam#6a6e74", .42, .80, -1.5)
    BB(-3.4, 3.4, -17.0, -10.8, 2.2, 4.8, "plester#f0efe8")
    BB(-3.0, 3.0, -16.4, -11.2, 4.8, 7.2, "plester#f0efe8")
    BB(-3.5, 3.5, -16.0, -11.0, 7.2, 9.3, "plester#f0efe8")
    BB(-3.55, 3.55, -11.08, -10.92, 8.0, 8.9, "jendela_nyala")
    for s in (-1, 1):
        B((s * 3.52, -13.0, 8.45), (.08, 3.6, .9), "jendela_nyala")
        for i in range(3):
            B((s * 3.42, -15.8 + i * 1.8, 3.6), (.06, .5, .5), "jendela_nyala")
    BB(-4.0, 4.0, -16.6, -10.4, 9.3, 9.55, "polos#b83a2c")
    silinder((0, -15.0, 9.5), .95, 2.6, "polos#b83a2c", 14, .8)
    silinder((0, -15.0, 11.2), .84, .5, "polos#f0efe8", 14)
    T([(0, -12.0, 9.5), (0, -12.0, 13.5)], .08, "logam#d8dadd", 6)
    c = ["b8402c", "3a7a4a", "c8902a", "7a7e84", "1f7f86", "a8562a", "2a5f8a"]
    n = 0
    for iy in range(3):
        for ix in range(2):
            for iz in range([2, 2, 1][iy]):
                w = c[n % 7]
                n += 1
                B((-1.35 + ix * 2.6, -7.4 + iy * 6.4, 3.4 + iz * 2.6), (2.4, 6.0, 2.5), "seng#" + w)
                for s in (-1, 1):
                    B((-1.35 + ix * 2.6 + s * 1.17, -7.4 + iy * 6.4, 2.2 + iz * 2.6), (.1, 6.05, .14), "logam#" + w)
    T([(0, 14.0, 3.0), (0, 14.0, 8.5)], .1, "logam#d8dadd", 6)


def dermaga_kayu():
    """Dermaga kayu 22 m menjorok ke laut (+Y), lantai di z=1,1."""
    for i in range(28):
        B((R.uniform(-.03, .03), .4 + i * .79, 1.05), (2.5, .72, .09), R.choice(["papan_tua", "papan"]))
    for y in range(0, 23, 4):
        for s in (-1, 1):
            silinder((s * 1.15, y, -3.0), .13, 4.0 + (1.0 if y % 8 == 0 else 0), "kulit_kelapa", 7)
        B((0, y, .92), (2.6, .16, .16), "kayu")
    for s in (-1, 1):
        B((s * 1.0, 11, .95), (.14, 22, .14), "kayu")
        for y in (8, 16):
            pelampung((s * 1.35, y + .4, .55), .24, "d8501a")
    T([(1.15, 22, 1.0), (1.15, 22, 3.4)], .06, "kayu", 6)
    B((1.15, 22, 3.45), (.26, .26, .3), "jendela_nyala")


def jaring_jemur():
    for i in range(4):
        silinder((-4.5 + i * 3, 0, 0), .06, 2.0, "kayu", 6)
    T([(-4.6, 0, 1.95), (4.6, 0, 1.95)], .03, "kayu", 5)
    for i, w in enumerate(("2f7f7a", "3a7ab0", "3a8a4a")):
        jaring(-4.4 + i * 3, -1.7 + i * 3, 0, .5, 1.95, w)


def rak_ikan():
    """Para-para ikan asin."""
    for x in (-1.6, 1.6):
        for y in (-.6, .6):
            silinder((x, y, 0), .05, .9, "polos#a8a050", 6)
    BB(-1.8, 1.8, -.8, .8, .9, .94, "papan#c8b878")
    for i in range(11):
        for j in range(3):
            ikan((-1.6 + i * .32, -.55 + j * .55, .95), .42, math.pi / 2 + R.uniform(-.2, .2), R.choice(["c8b8a0", "b8a890", "d0c0a8"]))


def payung():
    """Payung pantai dan dua kursi santai kayu."""
    T([(0, 0, 0), (0, 0, 2.3)], .035, "kayu", 6)
    n = 10
    for i in range(n):
        a0, a1 = math.tau * i / n, math.tau * (i + 1) / n
        p = [(1.5 * math.cos(a0), 1.5 * math.sin(a0), 1.95), (1.5 * math.cos(a1), 1.5 * math.sin(a1), 1.95), (0, 0, 2.45)]
        w = "kain#" + ("d8482a" if i % 2 else "f0ece0")
        poli([p], w)
        poli([p[::-1]], w)
    for s in (-1, 1):
        BB(s * 1.1 - .32, s * 1.1 + .32, -.4, 1.0, .3, .36, "papan")
        B((s * 1.1, -.68, .55), (.64, .72, .06), "papan", 0, (-.7, 0, 0))
        for y in (-.3, .9):
            B((s * 1.1, y, .15), (.6, .06, .3), "kayu")


def kincir():
    """Kincir angin kayu pemompa air tambak."""
    for x in (-.5, .5):
        for y in (-.5, .5):
            T([(x * 1.3, y * 1.3, 0), (x * .2, y * .2, 4.6)], .05, "kayu", 6)
    T([(0, -.5, 4.6), (0, .7, 4.6)], .07, "kayu", 6)
    for i in range(6):
        an = i * math.tau / 6
        c, s = math.cos(an), math.sin(an)
        T([(0, .7, 4.6), (1.9 * c, .7, 4.6 + 1.9 * s)], .025, "kayu", 5)
        p = [(.5 * c, .72, 4.6 + .5 * s), (1.9 * c, .72, 4.6 + 1.9 * s), (1.75 * c - .5 * s, .85, 4.6 + 1.75 * s + .5 * c)]
        poli([p], "kain#e8e4d8")
        poli([p[::-1]], "kain#e8e4d8")
    B((0, -1.3, 4.6), (.04, 1.0, .7), "papan#d85020")


def bolar():
    """Tonggak tambat dermaga."""
    k.lathe([(0, 0), (.26, 0), (.20, .12), (.18, .42), (.30, .52), (.30, .62), (0, .66)], m("polos#2a2c30"), 10, 'Z')


NAMA = ("rumah_n rumah_p tpi pasar_ikan toko_alat rm_laut kantor_pelabuhan gudang_laut koperasi pondok_garam pondok_kelapa pondok_rumput gundukan "
        "rumah_mercusuar mercusuar derek kapal dermaga_kayu jaring_jemur rak_ikan payung kincir bolar").split()
D = {n: globals()[n] for n in NAMA}
for i in range(3):
    D["perahu_a%d" % i] = lambda i=i: perahu_a(i)
    D["perahu_b%d" % i] = lambda i=i: perahu_b(i)
    D["peti_kemas%d" % i] = lambda i=i: peti_kemas(i)
for n, f in D.items():
    if WHICH and n not in WHICH:
        continue
    reset()
    f()
    simpan(n, OUT)
