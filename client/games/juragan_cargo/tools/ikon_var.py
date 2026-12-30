"""Ikon gambar untuk menu modifikasi, servis, dan peningkatan, digambar sendiri (PIL, 4x lalu diperkecil).
Pakai: python3 ikon_var.py <folder assets/ikon/var> . Gambar model (ban, pelek, bumper, ...) dibuat tests/juragan_foto.gd mode ikonvar."""
import math, os, sys
from PIL import Image, ImageDraw

OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)
S = 4
W, H = 240, 176
PUTIH, ABU, GELAP, ORANYE, KUNING, MERAH, BIRU, HIJAU = "#f2f4f6", "#aab3bd", "#2b333d", "#e07a1f", "#ffc33a", "#d9402f", "#3b8fd6", "#3aa257"


class G:
    def __init__(s):
        s.im = Image.new("RGBA", (W * S, H * S), (0, 0, 0, 0))
        s.d = ImageDraw.Draw(s.im)

    def k(s, x0, y0, x1, y1, w, r=0, t=None, lt=3):
        s.d.rounded_rectangle([x0 * S, y0 * S, x1 * S, y1 * S], r * S, fill=w, outline=t, width=lt * S if t else 0)

    def o(s, x, y, r, w, t=None, lt=3):
        s.d.ellipse([(x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S], fill=w, outline=t, width=lt * S if t else 0)

    def p(s, q, w):
        s.d.polygon([(x * S, y * S) for x, y in q], fill=w)

    def g(s, q, w, t):
        s.d.line([(x * S, y * S) for x, y in q], fill=w, width=int(t * S), joint="curve")
        for x, y in (q[0], q[-1]):
            s.o(x, y, t / 2, w)

    def lengkung(s, x, y, r, a, b, w, t):
        s.d.arc([(x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S], a, b, fill=w, width=int(t * S))

    def simpan(s, n):
        s.im.resize((W, H), Image.LANCZOS).save(f"{OUT}/{n}.png")


def gigi(g, x, y, r, n, w, lub):
    for i in range(n):
        a = 2 * math.pi * i / n
        u, v = (math.cos(a), math.sin(a)), (-math.sin(a), math.cos(a))
        b = r * .20
        g.p([(x + u[0] * r * .8 + v[0] * b, y + u[1] * r * .8 + v[1] * b), (x + u[0] * r * 1.12 + v[0] * b * .7, y + u[1] * r * 1.12 + v[1] * b * .7),
             (x + u[0] * r * 1.12 - v[0] * b * .7, y + u[1] * r * 1.12 - v[1] * b * .7), (x + u[0] * r * .8 - v[0] * b, y + u[1] * r * .8 - v[1] * b)], w)
    g.o(x, y, r * .88, w)
    g.o(x, y, r * .36, lub)


def ban(g, x, y, r):
    g.o(x, y, r, "#17191c", "#4a5058", 2)
    for i in range(16):
        a = 2 * math.pi * i / 16
        g.g([(x + math.cos(a) * r * .88, y + math.sin(a) * r * .88), (x + math.cos(a) * r * .98, y + math.sin(a) * r * .98)], "#5a616a", 3)
    g.o(x, y, r * .62, ABU)
    for i in range(5):
        a = 2 * math.pi * i / 5 - math.pi / 2
        g.p([(x + math.cos(a - .28) * r * .54, y + math.sin(a - .28) * r * .54), (x + math.cos(a + .28) * r * .54, y + math.sin(a + .28) * r * .54), (x, y)], GELAP)
    g.o(x, y, r * .17, PUTIH)


def truk(g, x, y, s, miring=0.0, w=MERAH):
    """Truk dari belakang, bak miring (derajat)."""
    c, n = math.cos(math.radians(miring)), math.sin(math.radians(miring))
    f = lambda a, b: (x + (a * c - b * n) * s, y + (a * n + b * c) * s)
    for q in (-26, 14):
        g.k(x + q * s, y - 8 * s, x + (q + 12) * s, y + 14 * s, "#17191c", 3 * s)
    g.p([f(-30, -58), f(30, -58), f(30, -8), f(-30, -8)], w)
    g.p([f(-34, -58), f(0, -78), f(34, -58)], BIRU)
    g.p([f(-24, -50), f(24, -50), f(24, -16), f(-24, -16)], KUNING)
    q = f(0, -33); g.o(q[0], q[1], 9 * s, HIJAU)


g = G()      # mesin: blok, tutup katup, kipas, sabuk
g.k(62, 66, 176, 136, "#8b95a1", 8); g.k(74, 40, 164, 72, ORANYE, 8)
for i in range(4): g.k(82 + i * 20, 28, 94 + i * 20, 46, "#d6dbe0", 3)
g.k(176, 78, 202, 122, "#6b7580", 4); g.k(84, 136, 154, 152, "#59626c", 5)
for i in range(3): g.k(80, 84 + i * 15, 152, 91 + i * 15, "#6b7580", 3)
gigi(g, 50, 102, 31, 9, KUNING, GELAP); g.simpan("mesin")
g = G(); ban(g, 120, 88, 72); g.simpan("roda")
g = G()      # per dan bak
g.k(28, 26, 212, 74, ORANYE, 5)
for i in range(1, 5): g.k(28 + i * 37 - 2, 26, 28 + i * 37 + 2, 74, "#a9540f")
g.k(20, 74, 220, 86, "#59626c", 3)
for x in (64, 176):
    q = [(x + (20 if i % 2 else -20), 90 + i * 10) for i in range(8)]
    g.g(q, PUTIH, 7)
g.k(30, 162, 210, 172, "#59626c", 3); g.simpan("bak")
g = G()      # rem: cakram dan kaliper
g.o(112, 88, 70, "#c2c9d0", "#8b95a1", 3); g.o(112, 88, 30, GELAP); g.o(112, 88, 12, ABU)
for i in range(14):
    a = 2 * math.pi * i / 14; g.o(112 + math.cos(a) * 50, 88 + math.sin(a) * 50, 4, GELAP)
g.lengkung(112, 88, 78, -52, 52, MERAH, 30); g.simpan("rem")
g = G()      # per
g.k(76, 8, 164, 22, ABU, 5); g.k(76, 154, 164, 168, ABU, 5); g.k(112, 20, 128, 156, "#59626c")
g.g([(120 + (40 if i % 2 else -40), 30 + i * 13) for i in range(10)], ORANYE, 11); g.simpan("per")
g = G()      # servis: kunci pas dan obeng menyilang
g.g([(70, 142), (150, 50)], PUTIH, 20); g.o(160, 40, 30, PUTIH); g.p([(160, 40), (176, 0), (206, 28)], (0, 0, 0, 0))
g.d.polygon([(158 * S, 42 * S), (166 * S, -6 * S), (212 * S, 34 * S)], fill=(0, 0, 0, 0)); g.o(64, 148, 18, PUTIH); g.o(64, 148, 7, GELAP)
g.g([(82, 36), (150, 116)], "#8b95a1", 9); g.g([(150, 116), (182, 154)], ORANYE, 24); g.simpan("servis")
g = G()      # bensin
g.k(56, 22, 142, 158, MERAH, 10); g.k(70, 38, 128, 78, PUTIH, 5); g.k(46, 152, 152, 168, "#59626c", 4)
g.g([(142, 66), (172, 84), (172, 134), (188, 142), (198, 126), (198, 60), (176, 36)], ABU, 9); g.p([(99, 92), (116, 122), (82, 122)], KUNING); g.o(99, 124, 17, KUNING); g.simpan("bensin")
g = G()      # warna: ember cat dan kuas
g.k(48, 62, 142, 156, ABU, 8); g.d.ellipse([48 * S, 46 * S, 142 * S, 80 * S], fill="#7f8993"); g.d.ellipse([56 * S, 51 * S, 134 * S, 75 * S], fill=MERAH)
g.p([(60, 66), (84, 66), (84, 112), (72, 122), (60, 108)], MERAH); g.lengkung(95, 62, 46, 180, 360, PUTIH, 5)
g.g([(208, 20), (170, 92)], ORANYE, 13); g.k(148, 92, 186, 110, ABU, 3); g.p([(150, 110), (184, 110), (176, 150), (158, 152)], BIRU); g.simpan("warna")
g = G()      # corak
g.k(34, 36, 206, 140, MERAH, 18)
for i in range(3): g.p([(60 + i * 46, 36), (84 + i * 46, 36), (62 + i * 46, 140), (38 + i * 46, 140)], PUTIH)
g.simpan("corak")
g = G()      # hiasan: bendera dan bintang
g.g([(62, 24), (62, 160)], ABU, 8); g.p([(66, 28), (150, 28), (150, 58), (66, 58)], MERAH); g.p([(66, 58), (150, 58), (150, 88), (66, 88)], PUTIH)
g.p([(168 + math.cos(-math.pi / 2 + i * math.pi / 5) * (34 if i % 2 == 0 else 14), 122 + math.sin(-math.pi / 2 + i * math.pi / 5) * (34 if i % 2 == 0 else 14)) for i in range(10)], KUNING); g.simpan("hiasan")
g = G()      # lampu
g.p([(110, 34), (150, 30), (150, 146), (110, 142), (84, 116), (84, 60)], ABU); g.d.ellipse([132 * S, 30 * S, 168 * S, 146 * S], fill=KUNING)
for y0, y1 in ((52, 40), (76, 71), (100, 105), (124, 136)): g.g([(180, y0), (222, y1)], KUNING, 7)
g.simpan("lampu")
for n, m in (("goyang_0", 0), ("goyang_1", 5), ("goyang_2", 12)):
    g = G(); truk(g, 120, 146, 1.55, m)
    if m:
        for s in (-1, 1): g.lengkung(120, 80, 84 + 0, *((155, 205) if s < 0 else (-25, 25)), PUTIH, 5 if m < 9 else 8)
    g.simpan(n)
g = G(); [g.o(48 + i * 48, 88, 19, KUNING) for i in range(4)]; g.simpan("gaya_0")
g = G()
for i, w in enumerate(("#6b5a24", "#b38a2c", KUNING, "#b38a2c")): g.o(48 + i * 48, 88, 19, KUNING if i % 2 == 0 else "#6b5a24")
g.g([(30, 140), (70, 124), (120, 146), (170, 124), (210, 140)], PUTIH, 5); g.simpan("gaya_1")
g = G()
for i, w in enumerate(("#4d431f", "#8c7029", "#d0a030", "#ffd45a")): g.o(48 + i * 48, 78, 12 + i * 3, w)
g.g([(48, 134), (184, 134)], PUTIH, 7); g.p([(184, 116), (214, 134), (184, 152)], PUTIH); g.simpan("gaya_2")
g = G(); g.k(70, 78, 170, 156, KUNING, 12); g.lengkung(120, 78, 34, 180, 360, ABU, 13); g.o(120, 110, 11, GELAP); g.k(115, 112, 125, 138, GELAP, 3); g.simpan("kunci")
g = G(); g.o(120, 88, 74, HIJAU); g.g([(82, 92), (110, 120), (160, 62)], PUTIH, 17); g.simpan("centang")
for i, n in enumerate(("motif_0", "motif_1", "motif_2", "motif_3")):
    g = G(); g.k(30, 28, 210, 148, BIRU, 12)
    if i == 1: g.k(30, 62, 210, 80, "#ece2c4"); g.k(30, 96, 210, 114, "#ece2c4")
    if i == 2: [g.k(54 + j * 40, 28, 72 + j * 40, 148, "#ece2c4") for j in range(4)]
    if i == 3: [g.p([(64 + j * 38, 58), (82 + j * 38, 88), (64 + j * 38, 118), (46 + j * 38, 88)], "#ece2c4") for j in range(4)]
    g.simpan(n)
g = G(); g.p([(120, 20), (162, 98), (78, 98)], PUTIH); g.o(120, 112, 44, PUTIH); g.lengkung(120, 112, 30, 100, 170, "#c9d0d8", 7); g.simpan("tetes")
g = G()      # klakson: satu corong besar dan gelombang suara
g.k(14, 72, 44, 104, MERAH, 8); g.p([(40, 76), (84, 70), (142, 22), (142, 154), (84, 106), (40, 100)], KUNING)
g.d.ellipse([124 * S, 20 * S, 162 * S, 156 * S], fill="#e8982a"); g.d.ellipse([132 * S, 36 * S, 156 * S, 140 * S], fill="#8a4f12")
for r, t in ((34, 9), (58, 9), (82, 9)): g.lengkung(140, 88, r, -42, 42, PUTIH, t)
g.simpan("klakson")
g = G()      # cengkeraman ban: ban mencengkeram jalan, panah naik
g.k(14, 150, 226, 166, "#59626c", 4)
for i in range(6): g.k(26 + i * 34, 156, 44 + i * 34, 160, PUTIH, 1)
ban(g, 92, 88, 62)
for x in (40, 144): g.g([(x, 138), (x + (-20 if x < 90 else 20), 126)], KUNING, 7)
g.p([(188, 24), (222, 70), (201, 70), (201, 126), (175, 126), (175, 70), (154, 70)], HIJAU); g.simpan("cengkeram")
g = G()      # main: truk samping dan tanda mulai
g.k(18, 44, 138, 112, MERAH, 6); g.k(28, 54, 128, 100, KUNING, 4); g.p([(144, 58), (184, 58), (212, 88), (212, 124), (144, 124)], BIRU); g.p([(156, 68), (180, 68), (196, 90), (156, 90)], PUTIH)
g.k(18, 112, 212, 126, GELAP, 3)
for x in (56, 100, 180): g.o(x, 132, 20, "#17191c", ABU, 3); g.o(x, 132, 8, ABU)
g.p([(62, 58), (62, 98), (100, 78)], PUTIH); g.simpan("main")
g = G()      # garasi
g.p([(16, 70), (120, 14), (224, 70)], ORANYE); g.k(28, 68, 212, 160, "#d6dbe0", 3); g.k(56, 84, 184, 160, "#59626c", 3)
for i in range(4): g.k(60, 90 + i * 11, 180, 97 + i * 11, ABU, 1)
g.k(82, 128, 158, 154, MERAH, 8); g.o(98, 155, 8, "#17191c"); g.o(142, 155, 8, "#17191c"); g.simpan("garasi")
g = G()      # toko: tenda bergaris dan kantong harga
g.k(34, 66, 206, 160, "#d6dbe0", 3); g.k(48, 92, 112, 160, "#59626c", 3); g.k(126, 92, 192, 134, BIRU, 3)
for i in range(6):
    x = 22 + i * 33; g.p([(x + 8, 20), (x + 38, 20), (x + 33, 72), (x, 72)], MERAH if i % 2 == 0 else PUTIH); g.o(x + 16.5, 72, 16.5, MERAH if i % 2 == 0 else PUTIH)
g.simpan("toko")
g = G()      # hadiah
g.k(44, 74, 196, 160, MERAH, 8); g.k(34, 52, 206, 82, "#e8604f", 6); g.k(108, 52, 132, 160, KUNING, 2)
for s in (-1, 1): g.d.ellipse([(120 + (0 if s > 0 else -56)) * S, 14 * S, (120 + (56 if s > 0 else 0)) * S, 54 * S], outline=KUNING, width=10 * S)
g.simpan("hadiah")
g = G(); gigi(g, 120, 88, 66, 9, ABU, GELAP); g.simpan("atur")
g = G()      # keluar: pintu dan panah
g.k(40, 14, 136, 162, "#59626c", 5); g.p([(52, 26), (112, 40), (112, 168), (52, 150)], ORANYE); g.o(100, 104, 6, PUTIH)
g.g([(134, 90), (190, 90)], PUTIH, 15); g.p([(182, 62), (224, 90), (182, 118)], PUTIH); g.simpan("keluar")
print(len(os.listdir(OUT)), "ikon")
