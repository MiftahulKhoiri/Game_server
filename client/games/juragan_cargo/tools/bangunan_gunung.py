"""Bangunan peta Pegunungan & Kebun Sayur ORISINAL: rumah gunung, pabrik teh, kandang sapi perah, kios tani, saung, rumah plastik, gazebo, jembatan lengkung.
Pakai: blender -b -P bangunan_gunung.py -- <folder> [nama...]. Depan = +Y."""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kd_dasar as k
from bg_dasar import B, BB, T, atap_miring, karung, limasan, m, papan_nama, pelana, poli, reset, sandar, silinder, simpan

a = sys.argv[sys.argv.index("--") + 1:]
OUT, WHICH = a[0], a[1:]
R = random.Random(23)
PUTIH = "polos#f0ece0"


def jdl(x, y, z, w, h, muka=1, warna=PUTIH):
    B((x, y + muka * .02, z), (w + .16, .06, h + .16), warna)
    for s in (-1, 1):
        B((x + s * w / 4, y + muka * .06, z), (w / 2 - .05, .02, h - .04), "jendela_nyala")


def jdl_x(x, y, z, w, h, muka=1, warna=PUTIH):
    B((x + muka * .02, y, z), (.06, w + .16, h + .16), warna)
    for s in (-1, 1):
        B((x + muka * .06, y + s * w / 4, z), (.02, w / 2 - .05, h - .04), "jendela_nyala")


def ptu(x, y, z, warna="papan_tua", w=.9, h=2.05):
    B((x, y + .02, z + h / 2 + .03), (w + .18, .07, h + .06), "kayu")
    B((x, y + .06, z + h / 2), (w, .03, h), warna)


def pot(x, y, z=0):
    k.lathe([(0, 0), (.14, 0), (.20, .30), (.17, .30), (0, .26)], m("polos#a0522d"), 9, 'Z', (x, y, z))
    for i in range(6):
        t = i * 1.05
        k.lathe([(0, -.06), (.07, 0), (0, .08)], m("polos#" + ("d83a6a" if i % 2 else "3f8a34")), 5, 'Z', (x + .13 * math.cos(t), y + .13 * math.sin(t), z + .36 + .05 * (i % 3)))


def rumah_gunung():
    """Rumah dataran tinggi: kaki batu, dinding papan, atap curam bertumpuk, cerobong, jendela berdaun, pot bunga."""
    W, D, H = 3.7, 3.1, 3.0
    BB(-W - .1, W + .1, -D - .1, D + 1.8, 0, .45, "batu")
    BB(-W, W, -D, D, .45, 1.25, "batu#c8c0b0")
    BB(-W, W, -D, D, 1.25, H, "dinding")
    z, nk, t = H, 2.7, .75
    zb = z - nk / W * t
    for s in (-1, 1):                                    # atap curam, muka segitiga menghadap jalan
        atap_miring((0, D + t + .5, z + nk), (0, -D - t, z + nk), (s * (W + t), -D - t, zb), (s * (W + t), D + t + .5, zb), "genteng_tua")
    T([(0, -D - t, z + nk + .02), (0, D + t + .5, z + nk + .02)], .09, "genteng_tua", 6)
    poli([[(W, D, z), (-W, D, z), (0, D, z + nk - .1)], [(-W, -D, z), (W, -D, z), (0, -D, z + nk - .1)]], "papan#c89a62")
    for i in range(5):                                   # bilah kayu pada muka segitiga
        x = -2.4 + i * 1.2
        BB(x - .05, x + .05, D, D + .05, z, z + nk * (1 - abs(x) / W) - .1, "kayu")
    jdl(0, D, z + .85, 1.1, .9)
    ptu(-1.3, D, .45, "papan#5a7a4a")
    jdl(1.4, D, 1.95, 1.7, 1.15)
    for s in (-1, 1):                                    # daun jendela
        B((1.4 + s * 1.15, D + .05, 1.95), (.42, .05, 1.25), "papan#5a7a4a")
        jdl_x(s * W, -.2, 2.0, 1.2, 1.1, s)
    jdl(0, -D, 1.95, 1.4, 1.1, -1)
    BB(-W, W, D, D + 1.75, .45, .52, "papan")
    for x in (-W + .1, -.5, W - .1):
        BB(x - .07, x + .07, D + 1.55, D + 1.69, .5, H - .15, "kayu")
    BB(-W, W, D + 1.55, D + 1.69, H - .28, H - .12, "kayu")
    for x0, x1 in ((-.5, W - .1),):
        BB(x0, x1, D + 1.59, D + 1.65, 1.25, 1.33, "kayu")
        for i in range(9):
            x = x0 + .2 + i * (x1 - x0 - .4) / 8
            BB(x - .025, x + .025, D + 1.60, D + 1.64, .5, 1.25, "kayu")
    BB(-1.9, -.7, D + 1.8, D + 2.3, 0, .24, "batu")
    BB(1.9, 2.6, -1.6, -.9, z + .3, z + nk + .7, "batu#b0a898")          # cerobong
    BB(1.8, 2.7, -1.7, -.8, z + nk + .7, z + nk + .82, "beton")
    pot(-3.1, D + 2.1)
    pot(3.2, D + 2.1)
    pot(2.4, D + 1.2, .52)
    for i in range(12):                                  # kayu bakar
        T([(W + .1 + (i % 4) * .17, -2.4, .10 + (i // 4) * .16), (W + .1 + (i % 4) * .17, -1.2, .10 + (i // 4) * .16)], .08, "kulit_kayu", 6)


def rumah_gunung_j():
    W, D, H = 3.7, 3.1, 3.0
    BB(-W, W, -D, D + 1.7, 0, .45, "batu#a8a49c")
    BB(-W, W, -D, D, .45, H, "dinding")
    z, nk, t = H, 2.7, .75
    zb = z - nk / W * t
    for s in (-1, 1):
        atap_miring((0, D + t + .5, z + nk), (0, -D - t, z + nk), (s * (W + t), -D - t, zb), (s * (W + t), D + t + .5, zb), "genteng_tua")
    poli([[(W, D, z), (-W, D, z), (0, D, z + nk - .1)], [(-W, -D, z), (W, -D, z), (0, -D, z + nk - .1)]], "papan#c89a62")
    for x, w, z0, z1, c in ((-1.3, .9, .45, 2.5, "papan#5a7a4a"), (1.4, 1.7, 1.35, 2.55, "jendela_nyala"), (0, 1.1, 3.4, 4.3, "jendela_nyala")):
        poli([[(x + w / 2, D + .05, z0), (x - w / 2, D + .05, z0), (x - w / 2, D + .05, z1), (x + w / 2, D + .05, z1)]], c)


def pabrik_teh():
    """Pabrik teh lama: tiga lantai berkisi untuk melayukan daun, atap seng panjang, cerobong, peron muat."""
    W, D, H = 14.0, 6.0, 8.4
    BB(-W - .3, W + .3, -D - .3, D + 3.0, 0, .5, "beton")
    BB(-W, W, -D, D, .5, H, "plester#f2f0e4")
    for z in (3.1, 5.8):
        BB(-W - .08, W + .08, -D - .08, D + .08, z - .12, z + .12, "polos#2f7a4a")
    for l, z in enumerate((4.45, 7.05)):                 # jajaran jendela kisi lantai atas
        for i in range(13):
            x = -W + 1.1 + i * (2 * W - 2.2) / 12
            for f in (1, -1):
                B((x, f * (D + .03), z), (1.5, .08, 1.7), "polos#2f7a4a")
                for q in range(4):
                    B((x, f * (D + .09), z - .6 + q * .4), (1.3, .03, .28), "jendela_nyala" if q % 2 else "polos#e8ecd8")
        for f in (1, -1):
            for y in (-3.6, 0, 3.6):
                B((f * (W + .03), y, z), (.08, 2.2, 1.7), "polos#2f7a4a")
                B((f * (W + .09), y, z), (.03, 1.9, 1.4), "jendela_nyala")
    pelana(-W, W, -D, D, H, 2.6, "seng#b8d0b8", .7, "plester#f2f0e4")
    BB(-W + 3, W - 3, -1.0, 1.0, H + 2.2, H + 3.3, "polos#e8ecd8")          # lubang angin di bubungan
    pelana(-W + 2.7, W - 2.7, -1.2, 1.2, H + 3.3, .6, "seng#b8d0b8", .3)
    for x in (-8.5, -2.8, 2.8, 8.5):                                       # pintu muat
        BB(x - 1.6, x + 1.6, D, D + .08, .5, 2.9, "seng#7a9a84")
    sandar(-W, W, D, D + 2.9, 3.7, 3.1, "seng#b8d0b8")
    for x in (-W + .2, -5.6, 0, 5.6, W - .2):
        BB(x - .09, x + .09, D + 2.65, D + 2.83, .5, 3.1, "polos#2f7a4a")
    papan_nama(10, (0, D + .5, 4.55), 10.0, 1.9, False)
    silinder((-W - 2.2, -2.5, 0), .75, 12.5, "bata", 14, .55)
    k.lathe([(.55, 0), (.72, .12), (.72, .4), (.5, .4)], m("beton"), 14, 'Z', (-W - 2.2, -2.5, 12.4))
    for i in range(3):
        for j in range(2):
            karung((W - 2.6 + j * .7, D + .7 + i * .65, .5), "kain#9ab070", 1.0)
    for i in range(6):                                                     # keranjang daun teh
        x = -12.6 + i * .95
        k.lathe([(0, 0), (.28, 0), (.38, .5), (.34, .5), (.26, .08)], m("polos#a8803e"), 10, 'Z', (x, D + 1.2, .5))
        k.lathe([(0, .5), (.34, .44), (.2, .62), (0, .68)], m("polos#5a9a3a"), 8, 'Z', (x, D + 1.2, .5))


def kandang_perah():
    """Kandang sapi perah: lumbung merah beratap patah, kandang terbuka panjang, menara pakan, kaleng susu."""
    W, D, H = 5.2, 5.0, 3.6
    x0 = -6.0
    BB(x0 - W, x0 + W, -D, D, 0, .25, "beton")
    BB(x0 - W, x0 + W, -D, D, .25, H, "papan#c85a44")
    pr = [(-W - .5, H - .5), (-W * .62, H + 2.0), (0, H + 3.2), (W * .62, H + 2.0), (W + .5, H - .5)]
    for (xa, za), (xb, zb) in zip(pr[:-1], pr[1:]):
        hi, lo = ((xa, za), (xb, zb)) if za > zb else ((xb, zb), (xa, za))
        atap_miring((x0 + hi[0], D + .6, hi[1]), (x0 + hi[0], -D - .6, hi[1]), (x0 + lo[0], -D - .6, lo[1]), (x0 + lo[0], D + .6, lo[1]), "seng#8a949c")
    q = [(x0 + W, H), (x0 - W, H), (x0 - W * .62, H + 1.85), (x0, H + 3.05), (x0 + W * .62, H + 1.85)]
    poli([[(x, D, z) for x, z in q], [(x, -D, z) for x, z in reversed(q)]], "papan#c85a44")
    BB(x0 - 1.9, x0 + 1.9, D, D + .10, .25, 3.3, "papan#a84634")
    for s in (-1, 1):
        for c, d in (((x0 + s * .95, D + .13, 1.78), (1.75, .06, .14)), ((x0 + s * .95, D + .13, .40), (1.75, .06, .14)), ((x0 + s * .95, D + .13, 3.15), (1.75, .06, .14)), ((x0 + s * 1.82, D + .13, 1.78), (.14, .06, 2.9)), ((x0 + s * .08, D + .13, 1.78), (.12, .06, 2.9))):
            B(c, d, PUTIH)
        jdl_x(x0 + s * W, 0, 1.9, 1.4, 1.1, s)
    jdl(x0, D, H + 1.4, 1.3, 1.1)
    papan_nama(11, (x0, D + .22, H + .25), 6.6, 1.25, False)
    # kandang terbuka
    for x in (0, 3.4, 6.8, 10.2):
        for y, h in ((-3.4, 2.7), (2.4, 3.3)):
            T([(x + .4, y, 0), (x + .4, y, h)], .10, "kayu", 7)
    BB(0, 11, -3.6, 2.6, 0, .12, "beton")
    atap_miring((-.4, 3.2, 3.55), (11.4, 3.2, 3.55), (11.4, -4.2, 2.55), (-.4, -4.2, 2.55), "seng#a8b4b8", .05)
    for z in (.5, .95, 1.4):
        BB(.4, 10.6, -3.44, -3.36, z - .05, z + .05, "kayu")
        for x in (.4, 10.6):
            BB(x - .04, x + .04, -3.4, 2.4, z - .05, z + .05, "kayu")
    for z in (.55, 1.1):
        BB(.4, 10.6, 2.36, 2.44, z - .05, z + .05, "kayu")
    BB(.7, 10.4, 2.6, 3.2, .1, .55, "papan")
    BB(.8, 10.3, 2.66, 3.14, .55, .64, "polos#7a9a3a")
    # menara pakan dan kaleng susu
    silinder((13.4, -1.6, 0), 1.35, 6.4, "logam#c8ccd0", 18)
    k.lathe([(1.4, 0), (1.1, .6), (.5, 1.0), (0, 1.1)], m("logam#a8504a"), 18, 'Z', (13.4, -1.6, 6.4))
    for z in (1.6, 3.2, 4.8):
        k.lathe([(1.36, -.05), (1.41, 0), (1.36, .05)], m("logam#8a9096"), 18, 'Z', (13.4, -1.6, z))
    for i in range(7):
        kaleng(x0 + 2.8 + (i % 4) * .48, D + .6 + (i // 4) * .48, .0)
    for i in range(5):                                   # gulungan rumput kering
        k.lathe([(0, -.55), (.62, -.55), (.66, 0), (.62, .55), (0, .55)], m("polos#c8ac5a"), 14, 'X', (-14.2 + (i % 3) * 1.35, -2.6 + (i // 3) * .1, .64 + (i // 3) * 1.12))


def kaleng(x, y, z=0, s=1.0):
    k.lathe([(0, 0), (.17 * s, 0), (.18 * s, .05 * s), (.18 * s, .36 * s), (.11 * s, .46 * s), (.105 * s, .54 * s), (.125 * s, .55 * s), (.125 * s, .60 * s), (0, .62 * s)], m("logam#c4c8cc"), 12, 'Z', (x, y, z))


def kios_tani():
    """Kios tani: etalase bibit, karung pupuk, cangkul, pot tanaman."""
    W, D, H = 5.0, 3.2, 3.5
    BB(-W, W, -D, D + 2.2, 0, .18, "beton")
    BB(-W, W, -D, -D + .15, .18, H, "plester#dfe8c8")
    for s in (-1, 1):
        BB(s * W - (.15 if s > 0 else 0), s * W + (.15 if s < 0 else 0), -D, D, .18, H, "plester#dfe8c8")
        jdl_x(s * W, -.4, 1.9, 1.4, 1.1, s)
    BB(-W, W, D - .2, D, 2.7, H + .9, "papan#6a9a48")
    limasan(-W, W, -D, D, H + .8, 1.7, "genteng", .5)
    papan_nama(4, (0, D + .12, H + .25), 6.8, 1.35, False)
    sandar(-W - .1, W + .1, D, D + 2.2, 2.75, 2.3, "seng#a8c49c")
    for x in (-W + .1, 0, W - .1):
        T([(x, D + 2.05, 0), (x, D + 2.05, 2.32)], .05, "logam#5a7a50", 7)
    for z in (.8, 1.45, 2.1):
        BB(-W + .2, W - .2, -D + .15, -D + .7, z, z + .05, "papan")
        for i in range(17):
            x = -W + .5 + i * .56
            BB(x, x + .30, -D + .25, -D + .55, z + .05, z + .30 + .08 * (i % 3), "plastik#" + R.choice(["d8b03a", "c8321e", "3a8a4a", "2a6ab0", "e8e4d8"]))
    for i in range(14):                                  # tumpukan pupuk
        B((-3.6 + (i % 4) * .72, D + .7 + (i // 8) * .5, .28 + ((i // 4) % 2) * .20 + (i // 8) * .0), (.66, .44, .19), "kain#" + ("e8e6da" if i % 3 else "8ab84a"), .05)
    for i in range(12):                                  # rak bibit
        x, y = 1.0 + (i % 6) * .62, D + .7 + (i // 6) * .7
        B((x, y, .32), (.52, .40, .14), "polos#2a2a2c")
        for q in range(4):
            k.lathe([(0, 0), (.10, .05), (.05, .16), (0, .18)], m("polos#" + R.choice(["4f9a34", "7fae3a", "2f7a2a"])), 6, 'Z', (x - .14 + (q % 2) * .28, y - .10 + (q // 2) * .2, .38))
    for i in range(5):
        T([(-W + .3 + i * .2, D + .25, .18), (-W + .2 + i * .2, D + .05, 1.9)], .022, "kayu", 5)
        B((-W + .3 + i * .2, D + .32, .30), (.16, .03, .22), "logam#6a6e74")


def saung_makan():
    """Rumah makan panggung di tepi tebing: lantai kayu menjorok, atap ijuk bertingkat, pagar kayu, lampion."""
    W, D, H = 7.4, 5.0, 3.1
    for x in (-W + .4, -W / 3, W / 3, W - .4):
        for y in (-D - 1.4, -D + .4, D - .4):
            silinder((x, y, -2.2 if y < -D else 0), .16, H + (2.2 if y < -D else 0) - (0 if y > -D else H - .5), "kayu", 8)
    BB(-W, W, -D - 1.8, D, .45, .58, "papan")
    BB(-W, W, -D - 1.85, -D - 1.75, .30, .58, "kayu")
    limasan(-W, W, -D, D, H, 2.6, "kulit_kelapa#d8b888", 1.0)
    limasan(-W * .45, W * .45, -D * .45, D * .45, H + 2.5, 1.9, "kulit_kelapa#c8a878", .7)
    for i in range(15):                                  # pagar pandang di sisi tebing
        x = -W + i * 2 * W / 14
        BB(x - .035, x + .035, -D - 1.78, -D - 1.71, .58, 1.5, "kayu")
    for z in (1.0, 1.5):
        BB(-W, W, -D - 1.79, -D - 1.70, z - .04, z + .04, "kayu")
        for s in (-1, 1):
            BB(s * W - .04, s * W + .04, -D - 1.75, D - 2, z - .04, z + .04, "kayu")
    B((-5.0, -2.6, 1.15), (3.6, .8, 1.1), "papan_tua")
    for x, y in ((-2.4, 2.2), (1.6, 2.2), (5.2, 2.2), (-1.4, -3.8), (2.2, -3.8), (5.6, -3.8), (3.6, -.6)):      # meja rendah dan bantal duduk
        B((x, y, .92), (1.6, .95, .07), "papan")
        for sx in (-1, 1):
            BB(x + sx * .65 - .05, x + sx * .65 + .05, y - .35, y + .35, .58, .9, "kayu")
            for sy in (-1, 1):
                B((x + sx * .4, y + sy * .85, .63), (.55, .5, .10), "kain#" + R.choice(["b8402e", "2f7a5a", "d8a030"]), .03)
        silinder((x - .3, y, .955), .14, .03, "plastik#f0f0ea", 9)
        silinder((x + .3, y + .1, .955), .11, .10, "plastik#8a4a2a", 9)
        B((x, y, 2.5), (.28, .28, .34), "jendela_nyala")
        T([(x, y, 2.67), (x, y, 3.6)], .012, "karet#202024", 4)
    BB(-1.2, 1.2, D, D + .9, 0, .28, "batu")
    papan_nama(13, (4.0, D + 1.9, 2.8), 5.0, 1.2, True, "kayu")


def saung_teh():
    """Pondok pemetik teh: timbangan, keranjang gendong, papan nama."""
    W, D = 3.0, 2.2
    for x in (-W, 0, W):
        for y in (-D, D):
            T([(x, y, 0), (x, y, 2.9)], .08, "kayu", 7)
    BB(-W - .1, W + .1, -D - .1, D + .1, 0, .22, "batu")
    BB(-W, W, -D - .03, -D + .04, .22, 1.3, "papan")
    limasan(-W, W, -D, D, 2.9, 1.7, "genteng_tua", .8)
    BB(-1.0, 1.0, -1.7, -1.1, .22, .95, "kayu")
    BB(-1.1, 1.1, -1.8, -1.0, .95, 1.02, "papan")
    T([(1.9, 0, .22), (1.9, 0, 2.3)], .04, "logam#8a8e94", 6)
    B((1.9, .05, 1.9), (.5, .06, .5), "plastik#f0f0ea", .02)
    for i in range(9):
        x, y = -4.2 - (i % 3) * .85, -1.2 + (i // 3) * .85
        k.lathe([(0, 0), (.26, 0), (.38, .55), (.34, .55), (.24, .08)], m("polos#a8803e"), 10, 'Z', (x, y, 0))
        k.lathe([(0, .55), (.34, .48), (.2, .68), (0, .74)], m("polos#5a9a3a"), 8, 'Z', (x, y, 0))
    for i in range(6):
        karung((4.2 + (i % 3) * .6, -1.2 + (i // 3) * .7, 0), "kain#8aa860", 1.0)
    papan_nama(9, (7.2, 6.0, 2.6), 5.0, 1.25, True, "kayu")


def rumah_plastik():
    """Rumah plastik pembibitan 5 x 12 m, sisi tergulung, deretan bibit di dalam."""
    W, L, H = 2.5, 6.0, 1.7
    n = 9
    p = [(W * math.cos(math.pi * i / n), H + 1.15 * math.sin(math.pi * i / n)) for i in range(n + 1)]
    for (xa, za), (xb, zb) in zip(p[:-1], p[1:]):
        poli([[(xa, -L, za), (xa, L, za), (xb, L, zb), (xb, -L, zb)]], "plastik#d8e8e4")
        poli([[(xb, -L, zb - .03), (xb, L, zb - .03), (xa, L, za - .03), (xa, -L, za - .03)]], "plastik#c8d8d4")
    for y in (-L, -L / 2, 0, L / 2, L):
        T([(-W, y, 0)] + [(x, y, z + .02) for x, z in reversed(p)] + [(W, y, 0)], .035, "logam#a8acb0", 5)
    for x in (-1.4, 0, 1.4):
        BB(x - .5, x + .5, -L + .3, L - .3, 0, .35, "polos#4a3626")
        for i in range(10):
            for s in (-.25, .25):
                k.lathe([(0, 0), (.17, .08), (.09, .24), (0, .26)], m("polos#" + R.choice(["6ab04a", "8ac85a", "4a9a3a", "c83a2a"])), 6, 'Z', (x + s, -L + .8 + i * 1.15, .34))


def gazebo():
    """Gazebo pandang di tepi jalan."""
    for i in range(6):
        t = i * math.pi / 3
        T([(1.9 * math.cos(t), 1.9 * math.sin(t), 0), (1.9 * math.cos(t), 1.9 * math.sin(t), 2.7)], .08, "kayu", 7)
        u = t + math.pi / 3
        if i != 1:
            for z in (.55, 1.0):
                T([(1.9 * math.cos(t), 1.9 * math.sin(t), z), (1.9 * math.cos(u), 1.9 * math.sin(u), z)], .035, "kayu", 5)
            c = (1.55 * (math.cos(t) + math.cos(u)) / 2, 1.55 * (math.sin(t) + math.sin(u)) / 2, .48)
            B(c, (1.5, .36, .06), "papan", 0, (0, 0, (t + u) / 2 + math.pi / 2))
    silinder((0, 0, 0), 2.3, .16, "batu", 12)
    k.lathe([(2.6, 0), (1.3, .75), (.12, 1.5), (0, 1.75)], m("genteng_tua"), 6, 'Z', (0, 0, 2.6))


def tandon():
    """Menara tandon air kebun."""
    for x in (-.9, .9):
        for y in (-.9, .9):
            T([(x * 1.2, y * 1.2, 0), (x, y, 4.0)], .06, "logam#8a8e94", 6)
    for z in (1.4, 2.8):
        for s in (-1, 1):
            T([(-1.08, s * 1.05, z), (1.08, s * 1.05, z)], .03, "logam#8a8e94", 5)
            T([(s * 1.05, -1.08, z), (s * 1.05, 1.08, z)], .03, "logam#8a8e94", 5)
    BB(-1.2, 1.2, -1.2, 1.2, 4.0, 4.12, "papan_tua")
    k.lathe([(0, 0), (.95, 0), (1.0, .15), (1.0, 1.35), (.7, 1.7), (.25, 1.85), (.25, 1.95), (0, 1.95)], m("plastik#e07a1a"), 18, 'Z', (0, 0, 4.12))
    T([(.9, 0, 4.3), (1.25, 0, 4.0), (1.25, 0, 0)], .04, "plastik#3a6ab0", 6)


def lengkung_baja():
    """Lengkung baja jembatan jurang: bentang 60 m sepanjang X, puncak lengkung di z = -1,0 (tepat di bawah lantai jembatan)."""
    L, F = 30.0, 17.0
    n = 16
    z = lambda x: -1.2 - F * (x / L) ** 2
    C = "logam#b8402a"
    for y in (-3.6, 3.6):
        P = [(-L + i * 2 * L / n, y, z(-L + i * 2 * L / n)) for i in range(n + 1)]
        k.sweep(P, k.rrect(.42, .75, .04, 1), m(C))
        for i in range(1, n):
            x, zz = P[i][0], P[i][2]
            if abs(x) > 6:
                BB(x - .14, x + .14, y - .14, y + .14, zz, -.6, C)
        for (a, b) in zip(P[:-1], P[1:]):
            if abs(a[0] + b[0]) > 14:
                T([(a[0], y, -.75), (b[0], y, b[2])], .06, C, 4)
    for i in range(0, n + 1):
        x = -L + i * 2 * L / n
        T([(x, -3.6, z(x)), (x, 3.6, z(x))], .12, C, 5)
        if i < n:
            T([(x, -3.6, z(x)), (x + 2 * L / n, 3.6, z(x + 2 * L / n))], .06, C, 4)
    for s in (-1, 1):
        BB(s * L - 1.6, s * L + 1.6, -5.2, 5.2, -F - 5.5, -F + .4, "beton")


ALL = {n: globals()[n] for n in ("rumah_gunung", "rumah_gunung_j", "pabrik_teh", "kandang_perah", "kios_tani", "saung_makan", "saung_teh", "rumah_plastik", "gazebo", "tandon", "lengkung_baja")}
for n in WHICH or ALL:
    reset()
    ALL[n]()
    simpan(n, OUT)
print("SELESAI")
