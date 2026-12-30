"""Model barang muatan ORISINAL. Titik asal di tengah alas; panjang searah bak = sumbu Y (Godot Z).
Pakai: blender -b -P muatan.py -- <folder>"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mathutils import Matrix

import kd_dasar as k
from bangunan_util import galon
from bg_dasar import B, BB, m, reset, simpan

OUT, *WHICH = sys.argv[sys.argv.index("--") + 1:]
R = random.Random(9)


def buah(x, y, z, r, c):
    k.lathe([(0, -r * .4), (r, 0), (r * .85, r * .6), (r * .3, r * .95), (0, r * .85)], m("plastik#" + c), 8, 'Z', (x, y, z))


def peti(w, d, h, mat="papan"):
    for s in (-1, 1):
        for i in range(3):
            z = h * (i + .5) / 3
            BB(min(s * w / 2, s * (w / 2 - .015)), max(s * w / 2, s * (w / 2 - .015)), -d / 2, d / 2, z - h * .14, z + h * .14, mat)
            BB(-w / 2, w / 2, min(s * d / 2, s * (d / 2 - .015)), max(s * d / 2, s * (d / 2 - .015)), z - h * .14, z + h * .14, mat)
        for t in (-1, 1):
            B((s * (w / 2 - .025), t * (d / 2 - .025), h / 2), (.03, .03, h), "kayu")
    BB(-w / 2, w / 2, -d / 2, d / 2, 0, .015, mat)


def apel():
    peti(.52, .40, .30)
    for i in range(5):
        for j in range(4):
            buah(-.19 + i * .095, -.13 + j * .088, .265 + R.uniform(-.01, .02), .047, R.choice(["b8161a", "c8281c", "a81418", "d0481e"]))


def sayur():
    k.lathe([(0, 0), (.20, 0), (.235, .10), (.255, .26), (.265, .27), (.245, .27), (.225, .20), (0, .19)], m("polos#a8803e"), 18, 'Z').data.transform(Matrix.Diagonal((1.0, .82, 1, 1)))
    for i in range(26):
        a = i * 2.4
        r = .19 * math.sqrt(i / 26)
        B((r * math.cos(a), r * math.sin(a) * .82, .30), (.13, .02, .17), "polos#" + R.choice(["3f8a2a", "5a9a34", "2f6f22", "7fae3a"]), 0, (R.uniform(-.7, .7), R.uniform(-.7, .7), a))
    for i in range(4):
        buah(R.uniform(-.12, .12), R.uniform(-.1, .1), .33, .045, R.choice(["d8481e", "c8241a"]))


def kayu():
    for i in range(3):
        for j in range(4):
            B((-.12 + i * .12, 0, .03 + j * .058), (.108, 1.95 + R.uniform(-.04, .04), .05), R.choice(["papan", "kayu"]))
    for y in (-.6, .6):
        B((0, y, .115), (.375, .03, .245), "polos#2a2a2c")


def bata():
    for l in range(5):
        for i in range(2):
            for j in range(4):
                x, y = (-.105 + i * .21, -.158 + j * .105) if l % 2 == 0 else (-.158 + j * .105, -.105 + i * .21)
                s = (.200, .097, .05) if l % 2 == 0 else (.097, .200, .05)
                B((x, y, .026 + l * .055), s, "polos#" + R.choice(["a8492c", "b8553a", "9a4028", "b04e30"]), .004)


def sembako():
    k.box((0, 0, .10), (.62, .42, .20), m("kain#e6e2d6"), .075, 3)
    B((0, 0, .202), (.30, .20, .004), "polos#2a7a3a")


def semen():
    k.box((0, 0, .08), (.62, .42, .16), m("kain#b4b0a4"), .05, 2)
    B((0, 0, .161), (.36, .22, .004), "polos#b8322a")


def bambu():
    """Seikat bambu panjang 3,6 m dengan kain merah penanda di ujung belakang."""
    from bg_dasar import silinder
    for i, (x, z) in enumerate(((-.12, .045), (0, .045), (.12, .045), (-.06, .13), (.06, .13), (0, .21))):
        w = R.choice(["8a9a3a", "a8a850", "7a8c34"])
        for s in range(6):
            y0 = -1.78 + s * .6 + R.uniform(-.02, .02)
            k.tube([(x, y0, z), (x, y0 + .57, z)], .042, m("polos#" + w), 7)
            k.tube([(x, y0 + .565, z), (x, y0 + .60, z)], .047, m("polos#6a7430"), 7)
    for y in (-1.1, 0, 1.1):
        B((0, y, .125), (.36, .035, .255), "polos#2a2a2c")
    B((0, -1.80, .06), (.16, .01, .22), "polos#d81810")


def ikan():
    """Peti gabus berisi ikan di atas es."""
    B((0, 0, .15), (.56, .38, .30), "plastik#f2f5f5", .02)
    B((0, 0, .302), (.50, .32, .02), "plastik#d8e8ee")
    for i in range(16):
        B((R.uniform(-.22, .22), R.uniform(-.13, .13), .315), (.05, .05, .035), "plastik#f4fafc", 0, (R.random(), R.random(), R.random()))
    for i in range(5):
        y = -.12 + i * .06
        s = 1 if i % 2 else -1
        w = R.choice(["7f98a8", "98a8b0", "b87a6a", "8a9cae"])
        k.lathe([(0, -.19), (.022, -.15), (.034, -.03), (.024, .10), (.010, .15), (.030, .19), (0, .19)], m("plastik#" + w), 8, 'X', (0, y, .335)).data.transform(Matrix.Diagonal((s, 1, 1, 1)))
    B((0, .192, .16), (.30, .004, .12), "polos#1f6f9a")


def garam():
    k.box((0, 0, .10), (.62, .42, .20), m("kain#f4f5f4"), .075, 3)
    B((0, 0, .202), (.34, .22, .004), "polos#1f7a9a")
    B((0, 0, .205), (.20, .08, .004), "polos#f4f5f4")


def kelapa():
    """Kelapa dalam jaring."""
    for l in range(3):
        for i in range(3):
            for j in range(3 - l % 2):
                k.lathe([(0, -.085), (.075, -.05), (.088, 0), (.07, .055), (0, .085)], m("polos#" + R.choice(["8a6a40", "9a7a4a", "7aa044", "6f9a3a"])), 8, 'Z',
                        (-.155 + i * .155 + R.uniform(-.01, .01), -.15 + (j + (l % 2) * .5) * .15, .09 + l * .125))
    for x in (-.24, -.08, .08, .24):
        B((x, 0, .20), (.010, .44, .40), "kain#b8a878")
    for y in (-.2, 0, .2):
        B((0, y, .41), (.49, .010, .010), "kain#b8a878")


def rumput_laut():
    """Bal rumput laut kering diikat tali."""
    k.box((0, 0, .17), (.56, .44, .34), m("polos#5f3a34"), .05, 2)
    for i in range(46):
        s = R.choice([(0, 0, .345), (.285, 0, .17), (-.285, 0, .17), (0, .225, .17), (0, -.225, .17)])
        B((s[0] + (R.uniform(-.24, .24) if s[0] == 0 else 0), s[1] + (R.uniform(-.18, .18) if s[1] == 0 else 0), s[2] + (R.uniform(-.13, .13) if s[2] < .3 else 0)), (.10, .02, .05), "polos#" + R.choice(["6f4038", "7f4a3c", "4f5230", "8a5a48"]), 0, (R.random() * 3, R.random(), R.random() * 3))
    for y in (-.12, .12):
        B((0, y, .175), (.585, .03, .365), "kain#e8e0c8")


def barang():
    """Peti kayu pelabuhan dengan rangka dan pita baja."""
    B((0, 0, .245), (.58, .48, .47), "papan")
    for s in (-1, 1):
        for t in (-1, 1):
            B((s * .28, t * .235, .245), (.05, .05, .49), "kayu")
            B((s * .28, 0, .245 + t * .22), (.05, .50, .05), "kayu")
            B((0, s * .235, .245 + t * .22), (.60, .05, .05), "kayu")
        B((s * .10, 0, .245), (.03, .505, .50), "logam#4a4e54")
    B((0, -.247, .27), (.20, .004, .14), "polos#c83028")
    B((0, .247, .27), (.20, .004, .14), "polos#c83028")


def jaring_ikan():
    """Gulungan jaring dengan pelampung jingga."""
    k.lathe([(0, -.27), (.12, -.27), (.155, -.20), (.16, .20), (.12, .27), (0, .27)], m("kain#2f7f7a"), 14, 'X', (0, 0, .16))
    for i in range(7):
        x = -.24 + i * .08
        k.lathe([(.150, -.012), (.172, 0), (.150, .012)], m("kain#226660"), 14, 'X', (x, 0, .16))
    for i in range(5):
        k.lathe([(0, -.05), (.045, -.02), (.045, .02), (0, .05)], m("plastik#e0641a"), 8, 'X', (-.2 + i * .1, .10 * (1 if i % 2 else -1), .29))
    for x in (-.17, .17):
        k.lathe([(.165, -.015), (.18, 0), (.165, .015)], m("kain#e8e0c8"), 14, 'X', (x, 0, .16))


def perabot():
    """Lemari kecil kayu berlaci."""
    B((0, 0, .31), (.52, .40, .56), "papan#b8804a")
    B((0, 0, .60), (.55, .43, .03), "kayu")
    for s in (-1, 1):
        for t in (-1, 1):
            B((s * .23, t * .17, .015), (.05, .05, .06), "kayu")
    for i in range(3):
        B((0, .203, .13 + i * .17), (.46, .012, .15), "papan#d8a060")
        for s in (-1, 1):
            B((s * .10, .215, .13 + i * .17), (.05, .02, .02), "logam#d8c080")
    for x in (-.16, .16):
        B((x, 0, .32), (.03, .435, .62), "kain#3a6ab0")


def dus(w, d, h, mat, pita="c8a868"):
    B((0, 0, h / 2), (w, d, h), "polos#" + mat, .006)
    B((0, 0, h / 2), (.06, d + .006, h + .006), "plastik#" + pita)


def elektronik():
    """Dus televisi/kipas dengan gambar polos."""
    dus(.58, .34, .44, "c09a68", "e8e4d8")
    for s in (-1, 1):
        B((.13, s * .1725, .23), (.24, .004, .17), "polos#1c3a5a")
        B((.13, s * .1745, .24), (.20, .004, .12), "polos#6ab0d8")
        B((-.18, s * .1725, .24), (.10, .004, .14), "polos#c83028")


def paket():
    dus(.44, .38, .34, "b88a54", "d8b878")
    B((.10, 0, .343), (.16, .12, .004), "polos#f0f0ea")
    for s in (-1, 1):
        B((.11, s * .193, .18), (.15, .004, .11), "polos#e8681a")


def minuman():
    """Krat botol minuman."""
    for s in (-1, 1):
        B((s * .205, 0, .11), (.02, .32, .22), "plastik#c8281c")
        B((0, s * .15, .11), (.43, .02, .22), "plastik#c8281c")
    B((0, 0, .01), (.42, .32, .02), "plastik#c8281c")
    for i in range(4):
        for j in range(3):
            x, y = -.15 + i * .10, -.10 + j * .10
            k.lathe([(0, .02), (.038, .02), (.038, .19), (.014, .25), (.014, .29), (0, .29)], m("plastik#" + ["d87818", "3a8a3a", "6a2a14"][(i + j) % 3]), 8, 'Z', (x, y, 0))
            B((x, y, .30), (.032, .032, .02), "plastik#f0e8d0")


def kol():
    """Karung jaring berisi kol bulat."""
    for l in range(2):
        for i in range(2):
            for j in range(2):
                c = (-.13 + i * .26 + R.uniform(-.02, .02), -.11 + j * .22 + R.uniform(-.02, .02), .12 + l * .19)
                k.lathe([(0, -.12), (.10, -.07), (.135, .01), (.10, .09), (0, .125)], m("polos#" + R.choice(["a8c880", "98bc70", "b8d490"])), 9, 'Z', c)
                for q in range(3):
                    t = q * 2.1 + i
                    B((c[0] + .085 * math.cos(t), c[1] + .085 * math.sin(t), c[2] + .05), (.15, .015, .15), "polos#7fae5a", 0, (.5, .3, t))
    for x in (-.24, -.08, .08, .24):
        B((x, 0, .20), (.009, .43, .39), "kain#d8483a")
    for y in (-.2, -.07, .07, .2):
        B((0, y, .20), (.49, .009, .39), "kain#d8483a")


def kentang():
    """Karung goni kentang terbuka di atas."""
    k.box((0, 0, .15), (.52, .40, .30), m("kain#b8955c"), .09, 3)
    for i in range(13):
        k.lathe([(0, -.05), (.045, -.02), (.05, .02), (0, .055)], m("polos#" + R.choice(["c8a05a", "b88c48", "d4b070"])), 7, 'X', (R.uniform(-.18, .18), R.uniform(-.12, .12), .31 + R.uniform(-.01, .02)))
    B((0, 0, .15), (.535, .03, .06), "polos#4a7a34")


def teh():
    """Karung daun teh ringan dengan pucuk hijau tampak."""
    k.box((0, 0, .21), (.55, .44, .42), m("kain#a8b87a"), .12, 3)
    B((0, 0, .421), (.30, .22, .004), "polos#2f7a4a")
    for i in range(16):
        B((R.uniform(-.14, .14), R.uniform(-.1, .1), .44), (.09, .02, .06), "polos#" + R.choice(["5a9a3a", "7ab84a"]), 0, (R.uniform(-.6, .6), R.uniform(-.6, .6), R.random() * 3))


def susu():
    """Kaleng susu logam bertutup."""
    k.lathe([(0, 0), (.165, 0), (.175, .04), (.175, .36), (.11, .47), (.105, .54), (.13, .55), (.13, .60), (.03, .615), (0, .615)], m("logam#c8ccd0"), 16, 'Z', (0, 0, 0))
    k.lathe([(.176, -.015), (.182, 0), (.176, .015)], m("logam#9aa0a6"), 16, 'Z', (0, 0, .10))
    k.lathe([(.176, -.015), (.182, 0), (.176, .015)], m("logam#9aa0a6"), 16, 'Z', (0, 0, .32))
    B((0, -.176, .21), (.14, .006, .12), "plastik#2a6ab0")
    for s in (-1, 1):
        k.tube([(s * .11, 0, .50), (s * .185, 0, .47), (s * .175, 0, .38)], .012, m("logam#9aa0a6"), 5)


def pupuk():
    k.box((0, 0, .09), (.60, .42, .18), m("kain#eceade"), .06, 3)
    B((0, 0, .181), (.34, .24, .004), "polos#3f8a34")
    B((0, 0, .184), (.18, .08, .004), "polos#f0e8c0")


for n, f in (("kol", kol), ("kentang", kentang), ("teh", teh), ("susu", susu), ("pupuk", pupuk), ("ikan", ikan), ("garam", garam), ("kelapa", kelapa), ("rumput_laut", rumput_laut), ("barang", barang), ("jaring", jaring_ikan), ("perabot", perabot), ("elektronik", elektronik), ("paket", paket), ("minuman", minuman), ("bambu", bambu), ("apel", apel), ("sayur", sayur), ("galon", lambda: galon((0, 0, 0))), ("kayu", kayu), ("bata", bata), ("sembako", sembako), ("semen", semen)):
    if WHICH and n not in WHICH:
        continue
    reset()
    f()
    simpan("muatan_" + n, OUT, .25, .6, False)
