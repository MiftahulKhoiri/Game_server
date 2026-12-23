"""Bangunan & perabot jalan peta Kota, ORISINAL (Blender, prosedural). Semua nama dan bentuk fiktif.
Pakai: blender -b -P bangunan_kota.py -- <folder> [nama...]"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kd_dasar as k
from bg_dasar import (B, BB, T, limasan, m, papan_nama, pelana, poli, reset, sandar, silinder, simpan)

a = sys.argv[sys.argv.index("--") + 1:]
OUT, WHICH = a[0], a[1:]
R = random.Random(41)
PUTIH = "polos#f0ede4"
ALU = "logam#b8bcc2"
GELAP = "polos#2c3036"


def jdl(x, y, z, w, h, muka=1, warna=PUTIH, bagi=2):
    B((x, y + muka * .02, z), (w + .14, .06, h + .14), warna)
    for i in range(bagi):
        B((x - w / 2 + w * (i + .5) / bagi, y + muka * .06, z), (w / bagi - .05, .02, h - .04), "jendela_nyala")


def jdl_x(x, y, z, w, h, muka=1, warna=PUTIH):
    B((x + muka * .02, y, z), (.06, w + .14, h + .14), warna)
    for s in (-1, 1):
        B((x + muka * .06, y + s * w / 4, z), (.02, w / 2 - .05, h - .04), "jendela_nyala")


def etalase(x0, x1, y, h=2.7, warna="c8d4d8"):
    """Muka toko kaca berbingkai aluminium; menyala di malam hari."""
    BB(x0, x1, y - .04, y + .02, .15, h, "jendela_nyala")
    n = max(2, int((x1 - x0) / 1.5))
    for i in range(n + 1):
        x = x0 + (x1 - x0) * i / n
        BB(x - .04, x + .04, y - .06, y + .06, .15, h, ALU)
    for z in (.15, 1.05, h):
        BB(x0, x1, y - .06, y + .06, z - .03, z + .04, ALU)


def rolling(x0, x1, y, h=2.7, w="9aa4aa"):
    BB(x0, x1, y - .05, y + .02, .12, h, "seng#" + w)
    BB(x0 - .06, x1 + .06, y - .02, y + .22, h, h + .32, ALU)


def ac(x, y, z):
    B((x, y + .18, z), (.8, .34, .56), "plastik#e8e8e4", .02)
    B((x - .12, y + .36, z), (.42, .02, .42), GELAP)


def tangki(x, y, z, w="d8641a"):
    silinder((x, y, z + .5), .55, 1.2, "plastik#" + w, 12)
    for s in (-1, 1):
        for t in (-1, 1):
            B((x + s * .4, y + t * .4, z + .25), (.08, .08, .5), "logam#6a6e74")


def samping(W, D, T_, mat="samping"):
    """Dinding kiri, kanan, dan belakang bergambar (jendela, talang, kabel, noda) dari atlas."""
    e = .02
    for x, f in ((-W - e, -1), (W + e, 1)):
        v = [(x, -D, .12), (x, D, .12), (x, D, T_), (x, -D, T_)]
        g = 0
        u = [(p[1] + D + g, p[2]) for p in v]
        poli([v if f > 0 else v[::-1]], mat, [u if f > 0 else u[::-1]])
    v = [(W, -D - e, .12), (-W, -D - e, .12), (-W, -D - e, T_), (W, -D - e, T_)]
    poli([v], mat, [[(W - p[0], p[2]) for p in v]])


def ruko(lantai, isi, gaya, atap="dak"):
    """Rumah toko selebar 9,6 m. gaya: 0 jendela biasa, 1 jendela pita, 2 kisi-kisi, 3 lengkung balkon."""
    W, D = 4.8, 5.2
    H = 3.7
    T_ = H + (lantai - 1) * 3.2
    BB(-W, W, -D, D + 1.7, 0, .12, "ubin")
    BB(-W, W, -D, D, .12, T_, "dinding")
    samping(W, D, T_)
    for s in (-1, 1):
        BB(s * W - .16, s * W + .16, D - .3, D + .16, .12, T_ + .5, PUTIH)
    BB(-.12, .12, D - .1, D + .10, .12, T_, PUTIH)
    for i, x in enumerate((-W / 2, W / 2)):
        if (isi + i) % 3 == 0:
            rolling(x - 2.0, x + 2.0, D + .03, 2.75, ["9aa4aa", "7a8a9a", "a89a80"][i % 3])
        else:
            etalase(x - 2.05, x + 2.05, D + .03)
        c = [("d83a2c", "f0ede4"), ("2a6ab0", "f0ede4"), ("e0a020", "7a3a1a"), ("2f8a5a", "f0ede4"), ("7a3a8a", "f0d860"), ("e86a1a", "f0ede4")][(isi * 2 + i) % 6]
        B((x, D + .30, 3.25), (4.3, .16, .75), "plastik#" + c[0], .02)      # papan toko tanpa tulisan: garis warna
        B((x - 1.2, D + .39, 3.25), (1.1, .02, .42), "plastik#" + c[1])
        B((x + .75, D + .39, 3.35), (1.9, .02, .16), "plastik#" + c[1])
        B((x + .45, D + .39, 3.10), (1.3, .02, .10), "plastik#" + c[1])
        q = 8
        for j in range(q):      # tenda belang
            w = "kain#" + (c[0] if j % 2 else "f0ede4")
            x0, x1 = x - 2.2 + j * 4.4 / q, x - 2.2 + (j + 1) * 4.4 / q
            v = [(x0, D + .16, 2.92), (x1, D + .16, 2.92), (x1, D + 1.45, 2.48), (x0, D + 1.45, 2.48)]
            poli([v], w)
            poli([v[::-1]], w)
    for l in range(1, lantai):
        z = H + (l - 1) * 3.2
        BB(-W - .02, W + .02, D - .05, D + .14, z - .12, z + .06, PUTIH)
        if gaya == 0:
            for x in (-3.4, -1.4, 1.4, 3.4):
                jdl(x, D, z + 1.6, 1.3, 1.5)
        elif gaya == 1:
            for x in (-W / 2, W / 2):
                B((x, D + .03, z + 1.6), (4.2, .06, 1.7), "jendela_nyala")
                for j in range(5):
                    B((x - 2.1 + j * 1.05, D + .06, z + 1.6), (.06, .08, 1.7), ALU)
        elif gaya == 2:
            for x in (-W / 2, W / 2):
                jdl(x, D, z + 1.55, 2.6, 1.6, 1, GELAP, 3)
                for j in range(9):
                    B((x - 2.0 + j * .5, D + .24, z + 1.55), (.09, .12, 2.5), "papan#b8804a")
        else:
            for x in (-W / 2, W / 2):
                BB(x - 1.9, x + 1.9, D, D + 1.0, z - .02, z + .12, PUTIH)
                jdl(x, D, z + 1.35, 1.9, 2.2, 1, GELAP, 2)
                for j in range(11):
                    B((x - 1.85 + j * .37, D + .96, z + .55), (.03, .03, .85), GELAP)
                BB(x - 1.9, x + 1.9, D + .93, D + .99, z + .95, z + 1.02, GELAP)
        if l == 1 or R.random() < .6:
            ac(R.choice([-W + .8, 0.0, W - .8]), D, z + .55 if gaya != 3 else z + 2.7)
    if atap == "dak":
        for x0, x1, y0, y1 in ((-W, W, D - .16, D + .04), (-W, W, -D, -D + .16), (-W, -W + .16, -D, D), (W - .16, W, -D, D)):
            BB(x0, x1, y0, y1, T_, T_ + .75, "dinding")
        BB(-W - .06, W + .06, D - .2, D + .12, T_ + .75, T_ + .9, PUTIH)
        BB(-W + .1, W - .1, -D + .1, D - .1, T_ - .02, T_ + .05, "beton")
        tangki(-2.6, -2.8, T_, R.choice(["d8641a", "2a5f9a", "d8d8d4"]))
        BB(1.4, 3.8, -4.4, -1.6, T_, T_ + 2.3, "dinding")
    else:
        pelana(-W, W, -D, D, T_, 2.0, "genteng", .5, "dinding")


def rumah_kota(v=0):
    """Rumah perumahan: garasi mobil, taman kecil, pagar besi."""
    W, D, H = 5.2, 3.8, 3.2
    BB(-W - .1, W + .1, -D - .1, D + .4, 0, .25, "beton")
    BB(-W, 1.4, -D, D, .25, H, "dinding")
    BB(1.4, W, -D, D - 1.4, .25, H, "dinding")
    if v == 0:
        BB(-W, 1.0, -D, D - .3, H, H * 2 - .2, "dinding")
        BB(-W - .05, 1.45, D - .3, D + .5, H - .06, H + .12, PUTIH)
        for x in (-3.7, -1.0):
            jdl(x, D - .3, H + 1.45, 1.5, 1.4, 1, GELAP)
        limasan(-W, 1.0, -D, D - .3, H * 2 - .2, 1.7, "genteng", .6)
        limasan(.9, W, -D, D - 1.4, H, 1.2, "genteng", .5)
    else:
        limasan(-W, W, -D, D - .4, H, 2.2, "genteng_tua", .7)
        pelana(-W + .6, .4, D - 2.4, D + .5, H, 1.2, "genteng_tua", .4, "dinding")
    jdl(-3.4, D, 1.75, 1.9, 1.5, 1, GELAP, 3)
    B((-.4, D + .04, 1.35), (1.1, .08, 2.2), "papan#6a3a1e")
    BB(1.4, W, D - 1.4, D + 1.6, H - .5, H - .32, PUTIH)
    for x in (1.6, W - .1):
        BB(x - .1, x + .1, D + 1.3, D + 1.5, 0, H - .5, PUTIH)
    B((3.3, D - 1.36, 1.4), (3.2, .06, 2.3), "papan#b8804a")
    B((3.3, D + .3, .10), (3.4, 3.4, .16), "ubin")
    # mobil sedan di garasi
    B((3.3, D + .1, .72), (1.65, 3.6, .55), "plastik#" + ("8a1f1a" if v else "4a6a8a"), .12)
    B((3.3, D - .1, 1.18), (1.45, 1.9, .5), "kaca_rumah", .15)
    for s in (-1, 1):
        for t in (-1, 1):
            k.lathe([(0, -.1), (.30, -.1), (.30, .1), (0, .1)], m("karet#131316"), 12, 'X', (3.3 + s * .78, D + .1 + t * 1.15, .48))
    for i in range(26):      # pagar
        x = -W + i * .27
        if x < 1.2:
            B((x, D + 4.4, .65), (.03, .03, 1.1), GELAP)
    BB(-W, 1.2, D + 4.37, D + 4.43, 1.1, 1.15, GELAP)
    BB(-W, 1.2, D + 4.3, D + 4.5, 0, .3, "bata")
    BB(1.1, 1.5, D + 4.2, D + 4.6, 0, 1.5, "bata")


def pasar_induk():
    """Pasar induk: tiga atap besar lengkung bertulang baja, lapak dan tumpukan karung."""
    W, D, H = 24.0, 9.0, 6.0
    BB(-W, W, -D, D, 0, .3, "beton")
    for i in range(7):
        x = -W + .6 + i * (2 * W - 1.2) / 6
        for y in (-D + .5, 0, D - .5):
            BB(x - .16, x + .16, y - .16, y + .16, .3, H, "polos#2f7a5a")
    for y0, y1, z, w in ((-D, 0, H, "seng#a8c8b8"), (0, D, H, "seng#d8c8a0")):
        pelana(-W, W, y0, y1, z, 2.0, w, .7)
    BB(-W, W, -D, -D + .15, .3, 2.8, "plester#dfe8dc")
    BB(-W - .2, W + .2, D - .05, D + .18, H - .9, H + .1, "polos#2f7a5a")
    papan_nama(0, (0, D + .85, H + .95), 12.0, 2.3, False)
    warna = ["3f8a2a", "c8321e", "e08a1a", "7fae3a", "6a2a6a", "d8c83a", "e8e0c8", "a8582a"]
    for y in (-5.8, -2.2, 2.6, 6.0):
        for i in range(12):
            x = -21.5 + i * 3.9
            if (i + int(y)) % 5 == 0:
                for j in range(6):
                    B((x - .8 + (j % 3) * .8, y + (j // 3) * .5, .5 + (j % 2) * .02), (.75, .48, .34), "kain#" + R.choice(["d8ccae", "c8b890", "e0dcd0"]), .06)
                continue
            B((x, y, .75), (3.0, 1.5, .9), "papan_tua")
            for q in range(6):
                c = R.choice(warna)
                B((x - 1.2 + (q % 3) * 1.2, y - .36 + (q // 3) * .72, 1.28), (1.1, .66, .18), "papan")
                for e in range(2):
                    k.lathe([(0, 0), (.30, 0), (.18, .17), (0, .22)], m("plastik#" + c), 6, 'Z', (x - 1.46 + (q % 3) * 1.2 + e * .52, y - .36 + (q // 3) * .72, 1.36))
        for i in range(8):
            B((-20 + i * 5.7, y + 1.7, H - .7), (1.2, .14, .08), "jendela_nyala")


def swalayan():
    """Swalayan kecil: muka kaca lebar, garis merah-putih, pintu geser."""
    W, D, H = 8.4, 5.2, 4.2
    BB(-W, W, -D, D + 2.0, 0, .15, "ubin")
    BB(-W, W, -D, D, .15, H, "keramik")
    etalase(-W + .4, W - .4, D + .05, 3.0)
    BB(-W - .1, W + .1, D - .1, D + .5, 3.1, H + .6, "plastik#f0f0ec")
    BB(-W - .12, W + .12, D - .12, D + .54, 3.1, 3.35, "plastik#ce282c")
    BB(-W - .12, W + .12, D - .12, D + .54, H + .35, H + .6, "plastik#ce282c")
    papan_nama(1, (0, D + .62, 3.86), 7.4, 1.0, False)
    for i in range(6):      # rak di dalam
        B((-6.6 + i * 2.6, 1.0, 1.0), (.7, 6.0, 1.7), "plastik#d8dcdc")
        for j in range(9):
            for z in (.55, 1.05, 1.55):
                B((-6.6 + i * 2.6, -1.6 + j * .65, z), (.76, .5, .36), "plastik#" + R.choice(["d8302a", "e0a020", "2a7ac0", "3a9a4a", "e8e4d8", "d86a1a"]))
    for x in (-5, 0, 5):
        B((x, D - .8, 3.0), (2.2, .3, .06), "jendela_nyala")
    BB(-W, W, -D, D, H, H + .2, "beton")
    ac(-5, -2, H + .6)
    BB(4.0, 7.5, -4.2, -1.0, H + .2, H + 1.6, ALU)
    for x in (-3.0, 3.0):
        silinder((x, D + 1.5, .15), .22, .7, "plastik#3a8a4a", 10)


def toko_elektronik():
    """Toko elektronik dua lantai: etalase layar menyala."""
    W, D, H = 6.4, 4.8, 3.9
    BB(-W, W, -D, D + 1.4, 0, .15, "ubin")
    BB(-W, W, -D, D, .15, H * 2, "plester#e8ecf2")
    samping(W, D, H * 2, "samping#e8ecf2")
    etalase(-W + .3, W - .3, D + .05, 3.0)
    BB(-W - .06, W + .06, D, D + .4, 3.15, 5.0, "plastik#143c96")
    papan_nama(2, (0, D + .48, 4.08), 7.8, 1.5, False)
    for i in range(6):
        x = -4.9 + i * 1.95
        B((x, D - .55, 1.55), (1.35, .10, .82), GELAP)
        B((x, D - .49, 1.55), (1.25, .02, .72), "jendela_nyala")
        B((x, D - .7, .65), (1.5, .6, 1.0), "papan#d8c8a8")
    for i in range(4):
        B((-4.6 + i * 3.1, 0, 1.05), (.9, .8, 1.8), "plastik#e8e8e8", .03)
    BB(-W + .5, W - .5, D + .02, D + .08, 5.5, 7.2, "kaca_gedung")
    BB(-W - .1, W + .1, -D - .1, D + .1, H * 2, H * 2 + .5, "polos#143c96")
    tangki(-3, -2, H * 2 + .4)
    ac(3.5, D, 5.2)


def mebel():
    """Bengkel dan toko mebel: aula kayu terbuka dengan lemari, kursi, dan meja."""
    W, D, H = 9.0, 5.6, 4.0
    BB(-W, W, -D, D, 0, .2, "beton")
    BB(-W, W, -D, -D + .15, .2, H, "papan")
    for s in (-1, 1):
        BB(s * W - .08, s * W + .08, -D, D, .2, H, "papan")
    for x in (-W + .2, -W / 3, W / 3, W - .2):
        BB(x - .14, x + .14, D - .3, D, .2, H, "kayu")
    pelana(-W, W, -D, D, H, 2.6, "genteng", .8, "papan")
    BB(-W, W, D - .2, D, 3.3, H, "papan#8a5a30")
    papan_nama(3, (0, D + .2, 3.95), 7.6, 1.5, False)
    for i in range(5):      # lemari
        x = -7.4 + i * 1.7
        B((x, -4.6, 1.25), (1.3, .7, 2.1), "papan#" + R.choice(["b8804a", "9a5a2a", "d8a868"]))
        for s in (-1, 1):
            B((x + s * .3, -4.23, 1.3), (.54, .03, 1.8), "papan#e0b478")
            B((x + s * .06, -4.2, 1.3), (.04, .04, .2), "logam#d8c080")
    for x, y in ((-6, 1.2), (-2, .4), (2.4, 1.4), (6.4, .2)):      # meja kursi
        B((x, y, .95), (1.8, 1.0, .08), "papan#c08a50")
        for s in (-1, 1):
            for t in (-1, 1):
                B((x + s * .8, y + t * .4, .55), (.09, .09, .75), "kayu")
            B((x + s * 1.3, y, .62), (.5, .5, .07), "papan#9a5a2a")
            B((x + s * 1.53, y, .98), (.06, .5, .72), "papan#9a5a2a")
            B((x + s * 1.3, y, .4), (.4, .4, .4), "kayu")
    for i in range(3):
        B((4.6 + i * .1, -3.4 + i * .34, .32 + i * .12), (3.4, .3, .1), "papan")
    B((7.4, D + 1.3, .55), (1.7, .8, .5), "kain#a83a2a", .08)      # sofa di depan
    B((7.4, D + .98, .95), (1.7, .25, .6), "kain#a83a2a", .08)


def kantor_paket():
    """Kantor paket: muka jingga, loket, rak dus, dan sepeda motor kurir."""
    W, D, H = 7.2, 4.6, 4.2
    BB(-W, W, -D, D + 2.2, 0, .15, "beton")
    BB(-W, W, -D, D, .15, H, "plester#f0ece4")
    BB(-W - .1, W + .1, D - .1, D + .6, 3.0, H + .8, "plastik#e8681a")
    papan_nama(4, (0, D + .70, 3.95), 7.4, 1.45, False)
    etalase(-W + .4, 1.0, D + .05, 2.8)
    rolling(1.8, W - .6, D + .04, 2.8, "b0b4b8")
    for i in range(14):
        B((2.4 + (i % 5) * .85, D + .8 + (i // 5) * .15, .42 + (i // 5) * .55), (.75, .6, .5), "polos#" + R.choice(["b88a54", "a87a48", "c89a64"]), .01)
    for i in range(3):
        B((2.6 + i * 1.6, D + 1.7, .2), (1.2, 1.0, .12), "papan_tua")
    BB(-W, W, -D, D, H, H + .25, "beton")
    ac(-6, D, 2.2)
    tangki(-4, -2, H + .2, "2a5f9a")


def pabrik():
    """Pabrik minuman: atap gergaji, tangki baja, cerobong pendek, krat bertumpuk."""
    W, D, H = 15.0, 7.0, 6.5
    BB(-W, W, -D, D + 1.5, 0, .25, "beton")
    BB(-W, W, -D, D, .25, H, "seng#dce8e0")
    BB(-W - .04, W + .04, -D - .04, D + .04, 1.9, 2.6, "polos#1a8a5c")
    n = 5
    for i in range(n):      # atap gergaji
        x0, x1 = -W + i * 2 * W / n, -W + (i + 1) * 2 * W / n
        v = [(x0, -D, H), (x0, D, H), (x1, D, H + 2.0), (x1, -D, H + 2.0)]
        poli([v[::-1]], "seng#b8c8c0")
        poli([v], "seng#b8c8c0")
        BB(x1 - .08, x1, -D, D, H, H + 2.0, "kaca_gedung")
        for y, f in ((D, 1), (-D, -1)):
            t = [(x0, y, H), (x1, y, H), (x1, y, H + 2.0)]
            poli([t[::-1] if f > 0 else t], "seng#dce8e0")
    papan_nama(5, (-4, D + .15, 5.0), 9.6, 1.8, False)
    for x in (4.5, 10.5):
        rolling(x - 2.2, x + 2.2, D + .04, 4.2, "7a9a8c")
    BB(-W + 1, -8, D + .02, D + .08, 1.0, 1.8, "jendela_nyala")
    for i in range(3):
        x = W + 2.6
        y = -5 + i * 4.4
        silinder((x, y, .8), 1.7, 6.2, "logam#d0d4d8", 18)
        k.lathe([(1.7, 0), (1.2, .6), (0, .9)], m("logam#c0c4c8"), 18, 'Z', (x, y, 7.0))
        for t in range(4):
            an = t * math.pi / 2 + .78
            B((x + 1.3 * math.cos(an), y + 1.3 * math.sin(an), .4), (.18, .18, .9), "logam#7a7e84")
        T([(x - 1.7, y, 5.5), (W, y, 5.5)], .12, "logam#1a8a5c", 6)
    c = ["c8281c", "2a7a3a", "2a5aa0"]
    for i in range(5):
        for j in range(3 - i % 2):
            for q in range(2):
                B((-13.0 + i * 1.25, D + .7 + q * .0, .45 + j * .42), (1.1, .85, .38), "plastik#" + c[(i + j) % 3], .02)
    silinder((-W + 2, -D + 1.6, H), .5, 5.5, "polos#c8c4bc", 12, .42)


def gudang_kota():
    """Gudang besar dua gerbang dengan dok muat."""
    W, D, H = 14.0, 7.5, 7.0
    BB(-W, W, -D, D + 1.4, 0, .3, "beton")
    BB(-W, W, -D, D, .3, H, "seng#c8ccd0")
    BB(-W - .04, W + .04, -D - .04, D + .04, .3, 1.6, "bata")
    pelana(-W, W, -D, D, H, 2.0, "seng#9aa8b4", .4, "seng#c8ccd0")
    for x in (-8.5, 0, 8.5):
        rolling(x - 2.6, x + 2.6, D + .06, 4.6, "4a6a8a")
        B((x, D + .7, 5.6), (1.0, .5, .12), "jendela_nyala")
        for s in (-1, 1):
            B((x + s * 2.95, D + .2, 1.1), (.3, .3, 1.7), "polos#e0b020")
    papan_nama(6, (0, D + .25, H + .4), 9.0, 1.7, False)
    for i in range(9):
        B((-12.6 + (i % 3) * 1.25, D + .8, .85 + (i // 3) * 1.0), (1.1, 1.0, .92), "papan" if i % 2 else "polos#b08850", .01)
    for x in (-6, 6):
        silinder((x, 0, H + 1.4), .5, 1.1, ALU, 12)
        silinder((x, 0, H + 2.4), .75, .14, ALU, 12)


def rm_kota():
    """Rumah makan bertingkat dengan atap melengkung bergaya Nusantara."""
    W, D, H = 7.4, 5.0, 3.8
    BB(-W, W, -D, D + 1.6, 0, .25, "ubin")
    BB(-W, W, -D, D, .25, H, "plester#f4e4c0")
    etalase(-W + .4, W - .4, D + .05, 2.8)
    for x in (-W + .2, -2.6, 2.6, W - .2):
        silinder((x, D + 1.4, .25), .14, H - .4, "polos#a83020", 10)
    BB(-W - .2, W + .2, D - .1, D + 1.7, H - .25, H, "papan#8a3a20")
    n = 8
    for y0, y1, zt, zb in ((0, D + 1.9, 3.2, 0.0), (0, -D - .5, 3.2, 0.0)):      # atap pelana melengkung di bubungan
        for i in range(n):
            f0, f1 = i / n * 2 - 1, (i + 1) / n * 2 - 1
            z0, z1 = H + zt + 1.9 * f0 ** 2, H + zt + 1.9 * f1 ** 2
            v = [(f0 * (W + 1.0), 0, z0), (f1 * (W + 1.0), 0, z1), (f1 * (W + .5), y1, H + .05), (f0 * (W + .5), y1, H + .05)]
            uv = [[(p[0], math.hypot(p[1], p[2] - H)) for p in v]]
            poli([v if y1 < 0 else v[::-1]], "genteng_tua", [uv[0] if y1 < 0 else uv[0][::-1]])
            poli([v[::-1] if y1 < 0 else v], "papan_tua")
    papan_nama(8, (0, D + 1.84, H + .15), 7.2, 1.3, False)
    for i in range(5):
        x = -5.6 + i * 2.8
        B((x, .8, .95), (1.4, 1.0, .06), "papan")
        B((x, .8, .6), (.12, .12, .7), "kayu")
        for s in (-1, 1):
            B((x, .8 + s * .8, .6), (.5, .4, .06), "plastik#c8302a")
        B((x, .8, 2.7), (.3, .3, .2), "jendela_nyala")


def sekolah_kota():
    """Sekolah dua lantai berbentuk panjang dengan selasar dan tiang bendera."""
    W, D, H = 17.0, 3.8, 3.5
    BB(-W - .2, W + .2, -D - .2, D + 2.6, 0, .3, "ubin")
    BB(-W, W, -D, D, .3, H * 2 + .3, "plester#f4ecd0")
    samping(W, D, H * 2 + .3, "samping#f4ecd0")
    BB(-W - .1, W + .1, D, D + 2.4, H + .1, H + .3, "beton")
    for l in range(2):
        z = .3 + l * H
        for i in range(8):
            x = -W + 2.1 + i * 4.26
            if i == 3 and l == 0:
                B((x + 2.0, D + .05, z + 1.4), (2.2, .1, 2.6), "kaca_rumah")
            jdl(x - .8, D, z + 1.75, 1.7, 1.3, 1, "polos#2a6a9a", 3)
            B((x + 1.0, D + .04, z + 1.1), (.95, .07, 2.15), "papan#2a5a86")
            B((x + 2.13, D + 2.25, z + H / 2 - .1), (.28, .28, H - .2), "plester#f0f0e8")
        if l:
            for i in range(68):
                B((-W + .25 + i * .5, D + 2.3, z + .5), (.04, .04, .9), "logam#d8dcdf")
            BB(-W, W, D + 2.26, D + 2.34, z + .95, z + 1.02, "logam#d8dcdf")
    limasan(-W, W, -D, D + 2.0, H * 2 + .3, 2.6, "genteng", .8)
    papan_nama(9, (0, D + 2.55, H + .9), 9.0, 1.6, False)
    T([(11, D + 9.0, 0), (11, D + 9.0, 8.0)], .06, "logam#e0e2e4", 8)
    B((11.6, D + 9.0, 7.5), (1.2, .02, .4), "kain#d8201c")
    B((11.6, D + 9.0, 7.1), (1.2, .02, .4), "kain#f4f4f0")
    B((11, D + 9.0, .25), (1.6, 1.6, .5), "beton")


def terminal_sayur():
    """Terminal sayur: peron panjang beratap baja, keranjang dan karung sayur menunggu truk."""
    W, D, H = 12.0, 5.0, 4.8
    BB(-W, W, -D, D, 0, .9, "beton")
    BB(-W, W, D, D + .12, 0, .9, "polos#e0b020")
    for i in range(6):
        x = -W + .5 + i * (2 * W - 1) / 5
        for y in (-D + .4, D - 1.4):
            BB(x - .13, x + .13, y - .13, y + .13, .9, H + (.5 if y > 0 else 0), "polos#3a6a8a")
    sandar(-W - .5, W + .5, D + 1.0, -D - .6, H + .9, H - .1, "seng#b0c8a8")
    BB(-W, W, -D, -D + .12, .9, 2.4, "seng#c8d0c0")
    hj = ["3f8a2a", "5a9a34", "2f6f22", "7fae3a", "e07a1a", "c8321e"]
    for i in range(26):
        x, y = -W + 1.0 + (i % 13) * 1.75, -3.2 + (i // 13) * 2.4
        if i % 4 == 3:
            for j in range(3):
                B((x, y, 1.05 + j * .28), (.95, .62, .28), "kain#" + R.choice(["d8ccae", "7fa060"]), .08)
            continue
        k.lathe([(0, 0), (.40, 0), (.55, .55), (.50, .55), (.38, .06)], m("polos#a8803e"), 12, 'Z', (x, y, .9))
        c = R.choice(hj)
        for e in range(9):
            an = e * 2.4
            k.lathe([(0, 0), (.15, .03), (.10, .16), (0, .2)], m("polos#" + c), 6, 'Z', (x + .32 * math.sqrt(e / 9) * math.cos(an), y + .32 * math.sqrt(e / 9) * math.sin(an), 1.40))
    for i in range(5):
        B((-9.6 + i * 4.8, 0, H - .5), (1.3, .14, .08), "jendela_nyala")
    BB(W - 3.4, W, -D, -1.0, .9, 3.5, "plester#e8e4d4")
    jdl(W - 1.7, -1.0, 2.4, 1.8, 1.1)


def apotek():
    """Apotek: muka putih-hijau dengan palang hijau menyala."""
    W, D, H = 6.0, 4.4, 4.0
    BB(-W, W, -D, D + 1.4, 0, .15, "ubin")
    BB(-W, W, -D, D, .15, H + .5, "keramik")
    etalase(-W + .4, W - .4, D + .05, 2.9)
    BB(-W - .08, W + .08, D, D + .35, 3.05, H + .55, "plastik#f0f4f2")
    BB(-W - .1, W + .1, D - .02, D + .38, 3.05, 3.25, "plastik#1a9a60")
    papan_nama(15, (-.4, D + .43, 3.85), 6.0, 1.1, False)
    for s in ((1.5, .5), (.5, 1.5)):
        B((W - .7, D + .9, 3.9), (.16, s[0], s[1]), "plastik#1ab868")
    for i in range(5):
        B((-4.4 + i * 2.2, -2.8, 1.2), (1.8, .5, 2.0), "plastik#e8eeec")
        for z in (.7, 1.2, 1.7):
            for j in range(5):
                B((-5.1 + i * 2.2 + j * .34, -2.6, z), (.26, .4, .26), "plastik#" + R.choice(["2a8ac0", "e8e4d8", "d84a3a", "3aa86a"]))
    B((0, .2, .7), (6.4, .8, 1.0), "plastik#d8e8e0")


def rusun():
    """Rumah susun empat lantai dengan balkon berjemuran."""
    W, D, H = 13.0, 4.6, 3.0
    BB(-W - .3, W + .3, -D - .3, D + 1.6, 0, .3, "beton")
    BB(-W, W, -D, D, .3, H * 4 + .3, "plester#e8d8b8")
    samping(W, D, H * 4 + .3, "samping#e8d8b8")
    for x in (-W, -W / 3, W / 3, W):
        BB(x - .22, x + .22, D - .2, D + 1.5, .3, H * 4 + .6, "plester#c87a4a")
    kain = ["d84a3a", "3a7ab0", "e8e4d8", "e0b030", "5a9a6a", "8a4a8a"]
    for l in range(4):
        z = .3 + l * H
        for u in range(3):
            x = -W + W / 3 + u * W * 2 / 3
            BB(x - W / 3 + .2, x + W / 3 - .2, D, D + 1.3, z + H - .16, z + H, "beton")
            for s in (-1, 1):
                jdl(x + s * 2.6, D, z + 1.6, 1.5, 1.3)
                B((x + s * 1.0, D + .04, z + 1.05), (.85, .06, 2.05), "papan#4a7a8a")
            if l:
                BB(x - W / 3 + .2, x + W / 3 - .2, D + 1.22, D + 1.30, z, z + .95, "plester#f0ece0")
                for j in range(7):
                    if R.random() < .6:
                        B((x - 3.4 + j * 1.1, D + 1.36, z + .75), (.7, .02, .8), "kain#" + R.choice(kain))
        for s in (-1, 1):
            jdl_x(s * W, 0, z + 1.6, 1.4, 1.3, s)
    BB(-W - .3, W + .3, -D - .3, D + 1.6, H * 4 + .3, H * 4 + .6, "plester#c87a4a")
    for x in (-8, 0, 8):
        tangki(x, -1, H * 4 + .5, "2a5f9a")


def kantor_kaca():
    """Gedung kantor delapan lantai berkaca."""
    W, D, H = 8.0, 6.4, 29.0
    BB(-W - .5, W + .5, -D - .5, D + .5, 0, .3, "ubin")
    BB(-W, W, -D, D, 4.6, H, "kaca_gedung")
    for x in (-W, -W / 3, W / 3, W):
        for y in (-D, D):
            BB(x - .3, x + .3, y - .3, y + .3, .3, H + .4, "plester#e0e2e4")
    BB(-W + .8, W - .8, -D + .8, D - .8, .3, 4.6, "kaca_rumah")
    for z in (4.4, 12.6, 20.8, H):
        BB(-W - .15, W + .15, -D - .15, D + .15, z, z + .4, "plester#e0e2e4")
    BB(-3.2, 3.2, D, D + 2.6, 3.7, 4.1, "plester#e0e2e4")
    for x in (-3.0, 3.0):
        silinder((x, D + 2.4, .3), .14, 3.5, ALU, 10)
    BB(-4, 3, -4, 1, H + .4, H + 3.2, "seng#c8ccd0")
    T([(5, -3, H + .4), (5, -3, H + 7)], .09, "logam#d83a2c", 6)


def hotel():
    """Hotel tujuh lantai: menara krem dengan balkon dan mahkota lampu."""
    W, D, h = 9.0, 6.0, 3.3
    n = 7
    BB(-W - 1, W + 1, -D - .5, D + 1.0, 0, .3, "ubin")
    BB(-W - .6, W + .6, -D, D + .6, .3, 4.8, "plester#d8c8a8")
    for x in (-6, -2, 2, 6):
        B((x, D + .63, 2.4), (2.6, .08, 3.4), "kaca_rumah")
    BB(-3.5, 3.5, D + .6, D + 4.2, 4.2, 4.6, "plester#a8482a")
    for x in (-3.2, 3.2):
        silinder((x, D + 3.9, .3), .2, 4.0, "plester#f0ece0", 10)
    BB(-W, W, -D, D, 4.8, 4.8 + n * h, "plester#e8dcc0")
    for l in range(n):
        z = 4.8 + l * h
        for i in range(6):
            x = -W + 1.5 + i * 3.0
            B((x, D + .03, z + 1.6), (1.9, .06, 2.0), "jendela_nyala")
            BB(x - 1.15, x + 1.15, D, D + .8, z + .25, z + .4, "plester#f4f0e4")
            BB(x - 1.15, x + 1.15, D + .74, D + .80, z + .4, z + 1.15, "kaca_rumah")
        for s in (-1, 1):
            for y in (-3, 0, 3):
                B((s * (W + .02), y, z + 1.7), (.06, 1.5, 1.6), "jendela_nyala")
    z = 4.8 + n * h
    BB(-W - .4, W + .4, -D - .4, D + .4, z, z + .6, "plester#a8482a")
    BB(-5, 5, -3.5, 3.5, z + .6, z + 3.4, "plester#e8dcc0")
    limasan(-5, 5, -3.5, 3.5, z + 3.4, 2.4, "genteng", .8)


def bank():
    """Gedung bank empat lantai: pilar batu dan kaca."""
    W, D, H = 8.4, 5.8, 14.6
    BB(-W - .6, W + .6, -D - .6, D + 1.8, 0, .45, "ubin")
    BB(-W, W, -D, D, .45, H, "plester#dfe0dc")
    for i in range(5):
        x = -W + .7 + i * (2 * W - 1.4) / 4
        BB(x - .45, x + .45, D, D + .7, .45, H, "batu#e8e4dc")
        if i < 4:
            xc = x + (2 * W - 1.4) / 8
            BB(xc - 1.35, xc + 1.35, D + .02, D + .08, .6, H - .8, "kaca_gedung")
    BB(-W - .3, W + .3, -D - .3, D + .9, H, H + 1.3, "plester#2a4a7a")
    B((0, D + .96, H + .65), (6.0, .06, .5), "jendela_nyala")
    for s in (-1, 1):
        for y in (-3, 0, 3):
            B((s * (W + .02), y, 7.5), (.06, 1.6, 12.0), "kaca_gedung")
    BB(-3, 3, -3, 1, H + 1.3, H + 3.4, "seng#b8bcc0")


def masjid_raya():
    """Masjid raya: ruang utama berkubah hijau besar, empat kubah kecil, dua menara, serambi lengkung."""
    W = 11.0
    BB(-W - 5, W + 5, -W - 3, W + 9, 0, .5, "ubin")
    BB(-W, W, -W, W, .5, 7.6, "plester#f4f2ea")
    BB(-W - .2, W + .2, -W - .2, W + .2, 7.2, 7.9, "plester#d8e4dc")
    HJ = "polos#2a8a6a"

    def kubah(x, y, z, r, w=HJ):
        silinder((x, y, z), r * .92, r * .35, "plester#f4f2ea", 24)
        pr = [(r * .93, 0), (r * 1.04, r * .28), (r * .98, r * .62), (r * .72, r * 1.0), (r * .34, r * 1.28), (r * .06, r * 1.46), (0, r * 1.5)]
        k.lathe(pr, m(w), 24, 'Z', (x, y, z + r * .35))
        T([(x, y, z + r * 1.8), (x, y, z + r * 1.8 + r * .5)], .05 + r * .012, "logam#d8b040", 6)
        k.lathe([(0, -.12 * r), (.12 * r, 0), (0, .12 * r)], m("logam#d8b040"), 8, 'Z', (x, y, z + r * 2.2))
    kubah(0, 0, 7.9, 6.4)
    for sx in (-1, 1):
        for sy in (-1, 1):
            kubah(sx * (W - 2.4), sy * (W - 2.4), 7.9, 1.9)
    for x in range(-4, 5, 2):      # jendela dan pintu lengkung
        z = 3.1
        w = 1.5
        for f, y in ((1, W), (-1, -W)):
            B((x * 2.2, y + f * .03, z), (w, .08, 3.4), "jendela_nyala")
            k.lathe([(0, -.04), (w / 2, -.04), (w / 2, .04), (0, .04)], m("jendela_nyala"), 16, 'Y', (x * 2.2, y + f * .03, z + 1.7))
        for f in (-1, 1):
            B((f * (W + .03), x * 2.2, z), (.08, w, 3.4), "jendela_nyala")
    n = 9
    for i in range(n):      # serambi berpilar
        x = -W - 2 + i * (2 * W + 4) / (n - 1)
        silinder((x, W + 6.0, .5), .26, 4.1, "plester#f4f2ea", 12)
    BB(-W - 2.4, W + 2.4, W, W + 6.5, 4.6, 5.3, "plester#f4f2ea")
    BB(-W - 2.5, W + 2.5, W + 6.3, W + 6.6, 5.0, 5.8, HJ)
    for s in (-1, 1):
        x, y = s * (W + 3.2), W + 4.6
        BB(x - 1.3, x + 1.3, y - 1.3, y + 1.3, .5, 4.5, "plester#f4f2ea")
        silinder((x, y, 4.5), 1.05, 13.0, "plester#f4f2ea", 14, .85)
        for z in (9.5, 15.0):
            silinder((x, y, z), 1.55, .35, "plester#d8e4dc", 14)
        silinder((x, y, 17.5), .75, 2.2, "jendela_nyala", 10)
        silinder((x, y, 19.6), 1.1, .25, "plester#d8e4dc", 14)
        k.lathe([(.95, 0), (1.0, .4), (.6, 1.3), (.1, 2.2), (0, 2.3)], m(HJ), 14, 'Z', (x, y, 19.8))
    for i in range(3):
        BB(-7 - i * .3, 7 + i * .3, W + 9 + i * .35, W + 9.35 + i * .35, 0, .5 - (i + 1) * .13, "ubin")


def tugu():
    """Tugu bundaran: kolam rendah, badan bersusun, dan lidah api keemasan. Bentuk rancangan sendiri."""
    k.lathe([(8.2, 0), (8.2, .45), (7.8, .45), (7.8, .1)], m("batu#d8d4cc"), 36, 'Z')
    k.lathe([(0, .04), (8.0, .04)], m("tanah#8a7a5a"), 36, 'Z')
    k.lathe([(5.4, 0), (5.4, .7), (5.0, .7), (5.0, .3)], m("ubin"), 32, 'Z')
    k.lathe([(0, .5), (5.1, .5)], m("plastik#2f7f9a"), 32, 'Z')
    for i in range(3):
        silinder((0, 0, i * .7), 2.6 - i * .55, .75, "plester#e8e4d8", 8)
    for s in range(4):
        an = s * math.pi / 2
        x, y = math.cos(an), math.sin(an)
        poli([[(x * 1.4 - y * .5, y * 1.4 + x * .5, 2.0), (x * 1.4 + y * .5, y * 1.4 - x * .5, 2.0), (x * .45 + y * .16, y * .45 - x * .16, 11.5), (x * .45 - y * .16, y * .45 + x * .16, 11.5)][::-1]], "plester#f4f2ea")
        for t in (-1, 1):
            q = [(x * 1.4 + t * y * .5, y * 1.4 - t * x * .5, 2.0), (0, 0, 2.0), (0, 0, 11.5), (x * .45 + t * y * .16, y * .45 - t * x * .16, 11.5)]
            poli([q], "plester#e0dcd0")
            poli([q[::-1]], "plester#e0dcd0")
    silinder((0, 0, 11.4), .95, .3, "logam#d8a838", 12)
    k.lathe([(.5, 0), (.75, .5), (.62, 1.1), (.30, 1.8), (.12, 2.4), (0, 2.6)], m("logam#e8b840"), 12, 'Z', (0, 0, 11.7))
    for i in range(8):
        an = i * math.tau / 8
        T([(4.4 * math.cos(an), 4.4 * math.sin(an), .5), (3.7 * math.cos(an), 3.7 * math.sin(an), 1.7), (2.9 * math.cos(an), 2.9 * math.sin(an), 1.4)], .035, "plastik#e0f0f4", 5)
        B((5.9 * math.cos(an), 5.9 * math.sin(an), .5), (.3, .3, .25), "jendela_nyala")


def air_mancur():
    k.lathe([(9.0, 0), (9.0, .06), (0, .06)], m("paving#d8b8a0"), 32, 'Z')
    k.lathe([(5.0, 0), (5.0, .6), (4.5, .6), (4.5, .3)], m("batu#d8d4cc"), 28, 'Z')
    k.lathe([(0, .45), (4.6, .45)], m("plastik#2f7f9a"), 28, 'Z')
    silinder((0, 0, 0), .45, 1.6, "batu#e0dcd4", 12, .3)
    k.lathe([(.2, 0), (1.7, .35), (1.75, .45), (0, .3)], m("batu#e0dcd4"), 20, 'Z', (0, 0, 1.5))
    silinder((0, 0, 1.9), .2, .9, "batu#e0dcd4", 10, .14)
    for i in range(10):
        an = i * math.tau / 10
        c, s = math.cos(an), math.sin(an)
        T([(.1 * c, .1 * s, 2.8), (.7 * c, .7 * s, 3.4), (1.4 * c, 1.4 * s, 2.0)], .025, "plastik#e0f0f4", 4)
        T([(1.7 * c, 1.7 * s, 1.95), (2.5 * c, 2.5 * s, 1.7), (3.1 * c, 3.1 * s, .5)], .025, "plastik#e0f0f4", 4)


def lampu_lalin():
    """Tiang lampu lalu lintas: lengan ke +X, kotak lampu menghadap +Y. Bola lampu digambar terpisah."""
    T([(0, 0, 0), (0, 0, 5.7)], .09, "logam#4a4e54", 8)
    T([(0, 0, 5.55), (3.4, 0, 5.65)], .06, "logam#4a4e54", 7)
    silinder((0, 0, 0), .18, .4, "logam#4a4e54", 8)
    for x, z in ((3.3, 5.15), (0, 2.75)):
        B((x, 0, z), (.44, .26, 1.34), "polos#15171a", .03)
        B((x, .04, z), (.60, .03, 1.52), "polos#0c0d0f")
        for i in range(3):
            v = [(x - .17, .14, z + .62 - i * .42), (x + .17, .14, z + .62 - i * .42), (x + .17, .36, z + .58 - i * .42), (x - .17, .36, z + .58 - i * .42)]
            poli([v, v[::-1]], "polos#15171a")


def lampu_kota():
    T([(0, 0, 0), (0, 0, 5.8), (0, .5, 6.5), (0, 1.9, 6.75)], .07, "logam#3a4048", 7)
    silinder((0, 0, 0), .15, .6, "logam#3a4048", 8)
    B((0, 2.0, 6.74), (.28, .75, .10), "logam#3a4048")
    B((0, 2.0, 6.68), (.22, .62, .03), "jendela_nyala")


def halte():
    """Halte bus kecil."""
    BB(-2.6, 2.6, -.9, .9, 0, .1, "beton")
    for x in (-2.4, 0, 2.4):
        T([(x, -.7, .1), (x, -.7, 2.5)], .05, "logam#2a6ab0", 7)
    BB(-2.8, 2.8, -1.0, 1.2, 2.5, 2.62, "plastik#2a6ab0")
    BB(-2.4, 2.4, -.74, -.70, .5, 2.2, "kaca_rumah")
    BB(-2.1, 2.1, -.6, -.15, .5, .57, "papan")
    for x in (-1.8, 1.8):
        BB(x - .04, x + .04, -.55, -.2, .1, .5, "logam#6a6e74")
    B((2.75, .9, 1.7), (.06, .5, 1.1), "plastik#e0a020")
    T([(2.75, .9, .1), (2.75, .9, 2.5)], .04, "logam#6a6e74", 6)


def reklame(i):
    """Papan reklame bergambar polos (tanpa merek)."""
    for x in (-2.2, 2.2):
        T([(x, 0, 0), (x, 0, 7.4)], .11, "logam#5a6066", 8)
    for f in (1, -1):
        y = f * .10
        c = [("2a7ac0", "f0d040", "f4f4f0"), ("e86a1a", "f4f4f0", "7a2a1a"), ("2f9a5a", "f4f0d0", "d83a2c")][i]
        B((0, y, 6.2), (6.6, .06, 3.2), "plastik#" + c[0])
        y += f * .04
        if i == 0:      # matahari dan bukit
            k.lathe([(0, -.01), (.8, -.01), (.8, .01), (0, .01)], m("plastik#" + c[1]), 18, 'Y', (1.6, y, 6.7))
            for x, r in ((-1.8, 1.5), (0, 1.1), (2.0, 1.3)):
                v = [(x - r * 1.3, y, 4.65), (x + r * 1.3, y, 4.65), (x, y, 4.65 + r)]
                poli([v, v[::-1]], "plastik#3a9a5a")
        elif i == 1:      # gelas minuman
            v = [(-1.0, y, 4.9), (1.0, y, 4.9), (1.3, y, 7.2), (-1.3, y, 7.2)]
            poli([v, v[::-1]], "plastik#" + c[1])
            v = [(-.92, y + f * .02, 5.0), (.92, y + f * .02, 5.0), (1.12, y + f * .02, 6.6), (-1.12, y + f * .02, 6.6)]
            poli([v, v[::-1]], "plastik#" + c[2])
            B((.5, y, 7.3), (.1, .02, 1.0), "plastik#d83a2c", 0, (0, .3, 0))
        else:      # rumah
            v = [(-1.4, y, 6.3), (1.4, y, 6.3), (0, y, 7.4)]
            poli([v, v[::-1]], "plastik#" + c[2])
            B((0, y, 5.6), (2.1, .02, 1.4), "plastik#" + c[1])
            B((0, y + f * .02, 5.35), (.5, .02, .9), "plastik#" + c[2])
    B((0, 0, 6.2), (6.8, .16, 3.4), "logam#5a6066")


def ayunan():
    for x in (-2, 2):
        for y in (-1, 1):
            T([(x, y, 0), (x, 0, 2.6)], .05, "logam#d83a2c", 6)
    T([(-2.1, 0, 2.6), (2.1, 0, 2.6)], .05, "logam#e0b020", 6)
    for x in (-1, 1):
        for s in (-.25, .25):
            T([(x + s, 0, 2.6), (x + s, .1, .6)], .015, "logam#8a8e94", 4)
        B((x, .1, .57), (.6, .3, .05), "papan#2a6ab0")


def perosotan():
    BB(-.6, .6, -1.6, -.6, 1.7, 1.8, "plastik#e0b020")
    for x in (-.55, .55):
        for y in (-1.55, -.65):
            T([(x, y, 0), (x, y, 2.6)], .04, "logam#2a6ab0", 6)
    v = [(-.45, -.6, 1.75), (.45, -.6, 1.75), (.45, 1.9, .25), (-.45, 1.9, .25)]
    poli([v, v[::-1]], "plastik#d83a2c")
    for s in (-1, 1):
        v = [(s * .45, -.6, 1.75), (s * .45, 1.9, .25), (s * .45, 1.9, .5), (s * .45, -.6, 2.0)]
        poli([v, v[::-1]], "plastik#e0b020")
    for i in range(5):
        B((0, -1.7 - i * .12, 1.5 - i * .32), (.9, .1, .05), "logam#2a6ab0")


def jungkat():
    B((0, 0, .3), (.5, .4, .6), "polos#2a6ab0")
    B((0, 0, .68), (3.4, .3, .08), "papan#e0b020", 0, (0, .16, 0))
    for s in (-1, 1):
        T([(s * 1.3, -.2, .72 - s * .2 + .3), (s * 1.3, .2, .72 - s * .2 + .3)], .03, "logam#d83a2c", 5)


D = {"ruko_a": lambda: ruko(2, 0, 0), "ruko_b": lambda: ruko(3, 1, 1), "ruko_c": lambda: ruko(3, 2, 2), "ruko_d": lambda: ruko(2, 4, 3, "genteng"), "ruko_e": lambda: ruko(4, 5, 0),
     "rumah_kota": lambda: rumah_kota(0), "rumah_kota2": lambda: rumah_kota(1)}
for n in ("pasar_induk swalayan toko_elektronik mebel kantor_paket pabrik gudang_kota rm_kota sekolah_kota terminal_sayur apotek rusun kantor_kaca hotel bank masjid_raya tugu air_mancur "
          "lampu_lalin lampu_kota halte ayunan perosotan jungkat").split():
    D[n] = globals()[n]
for i in range(3):
    D["reklame%d" % i] = lambda i=i: reklame(i)
for n, f in D.items():
    if WHICH and n not in WHICH:
        continue
    reset()
    f()
    simpan(n, OUT)
