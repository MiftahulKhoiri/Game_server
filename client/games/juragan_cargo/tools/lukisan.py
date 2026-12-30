"""Lukisan bak truk sayur Rusa Gunung, digambar sendiri (bukan tiruan lukisan truk nyata).
Pakai: python3 lukisan.py <folder assets/tekstur>
Lembar 1024x1024: 0-282 sisi depan, 282-564 sisi belakang, 564-884 pintu bak, 884-954 topi kabin, 954-1024 pita hias dan penahan lumpur."""
import math
import random
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

S = 3
R = random.Random(12)
im = Image.new("RGB", (1024 * S, 1024 * S), (250, 240, 215))
d = ImageDraw.Draw(im)


def F(n):
    return ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", int(n * S))


def P(pts, c):
    d.polygon([(x * S, y * S) for x, y in pts], fill=c)


def E(x, y, r, c, ry=None):
    ry = ry or r
    d.ellipse(((x - r) * S, (y - ry) * S, (x + r) * S, (y + ry) * S), fill=c)


def langit(x0, y0, x1, y1, a, b):
    for i in range(int((y1 - y0) * S)):
        t = i / ((y1 - y0) * S)
        d.line((x0 * S, y0 * S + i, x1 * S, y0 * S + i), fill=tuple(int(p + (q - p) * t) for p, q in zip(a, b)))


def gunung(x0, x1, dasar, puncak, c, salju=None):
    p = [(x0, dasar)]
    n = 14
    for i in range(1, n):
        t = i / n
        h = 1 - abs(t - .5) * 2
        p.append((x0 + (x1 - x0) * t, dasar - (dasar - puncak) * h ** .85 + R.uniform(-3, 3)))
    p.append((x1, dasar))
    P(p, c)
    if salju:
        m = (x0 + x1) / 2
        w = (x1 - x0) * .12
        P([(m, puncak - 2), (m + w, puncak + (dasar - puncak) * .24), (m + w * .4, puncak + (dasar - puncak) * .19), (m, puncak + (dasar - puncak) * .30), (m - w * .5, puncak + (dasar - puncak) * .18), (m - w, puncak + (dasar - puncak) * .25)], salju)


def bingkai(y0, y1, c=(214, 30, 38)):
    for k, w in ((c, 9), ((255, 205, 40), 5)):
        o = 0 if w == 9 else 9
        d.rectangle((0, (y0 + o) * S, 1024 * S, (y0 + o + w) * S), fill=k)
        d.rectangle((0, (y1 - o - w) * S, 1024 * S, (y1 - o) * S), fill=k)


def bunga(x, y, r, c, t=(255, 214, 60)):
    for i in range(8):
        a = i * math.pi / 4
        E(x + math.cos(a) * r * .62, y + math.sin(a) * r * .62, r * .38, c)
    E(x, y, r * .34, t)


def rusa(x, y, s, c):
    """Siluet rusa berdiri dengan tanduk bercabang."""
    q = lambda pts: P([(x + a * s, y + b * s) for a, b in pts], c)
    q([(-40, -52), (22, -56), (34, -84), (40, -98), (56, -100), (70, -88), (66, -82), (54, -80), (46, -40), (38, -26), (-34, -24), (-48, -34)])
    for a in (-40, -28, 24, 34):
        q([(a, -32), (a + 9, -32), (a + 6, 0), (a + 1, 0)])
    q([(-46, -46), (-56, -38), (-50, -34), (-42, -38)])
    q([(40, -96), (32, -104), (44, -100)])
    for sg in (-1, 1):
        L = [(46, -98), (46 + sg * 10, -118), (46 + sg * 24, -134), (46 + sg * 22, -152)]
        for a, b in zip(L[:-1], L[1:]):
            d.line(((x + a[0] * s) * S, (y + a[1] * s) * S, (x + b[0] * s) * S, (y + b[1] * s) * S), fill=c, width=max(1, int(4.2 * s * S)))
        for a, b in (((46 + sg * 10, -118), (46 - sg * 2, -132)), ((46 + sg * 24, -134), (46 + sg * 38, -142)), ((46 + sg * 16, -126), (46 + sg * 30, -122))):
            d.line(((x + a[0] * s) * S, (y + a[1] * s) * S, (x + b[0] * s) * S, (y + b[1] * s) * S), fill=c, width=max(1, int(3.2 * s * S)))


# --- pintu bak -----------------------------------------------------------------------------------------------
y0, y1 = 564, 884
langit(0, y0, 1024, y1, (150, 16, 30), (246, 128, 30))
for i in range(40):
    a = i * math.pi / 20
    if i % 2:
        P([(512, 724), (512 + 900 * math.cos(a), 724 + 900 * math.sin(a)), (512 + 900 * math.cos(a + .157), 724 + 900 * math.sin(a + .157))], (252, 176, 50))
E(512, 712, 112, (20, 48, 110))
E(512, 712, 103, (255, 240, 190))
gunung(420, 604, 760, 640, (70, 100, 170), (250, 250, 255))
P([(410, 752), (614, 752), (600, 776), (512, 806), (424, 776)], (44, 128, 56))
rusa(500, 772, 1.0, (76, 36, 16))
for s in (-1, 1):
    for k in range(3):
        bunga(512 + s * (190 + k * 74), 690 - k * 8, 34 - k * 4, ((236, 40, 80), (255, 255, 255), (110, 60, 190))[k])
        P([(512 + s * (170 + k * 74), 730), (512 + s * (215 + k * 74), 742), (512 + s * (190 + k * 74), 760)], (30, 130, 60))
im2 = Image.new("RGBA", im.size)
e = ImageDraw.Draw(im2)
for t, y, n, c in (("RUSA GUNUNG", 846, 46, (255, 236, 90)), ("SAYUR SEGAR", 594, 30, (255, 255, 255))):
    e.text((512 * S, y * S), t, font=F(n), fill=c + (255,), anchor="mm", stroke_width=5 * S, stroke_fill=(40, 10, 20, 255))
im.paste(im2, (0, 0), im2)
d = ImageDraw.Draw(im)
bingkai(y0, y1, (20, 60, 150))
PINTU = im.crop((0, 564 * S, 1024 * S, 884 * S))
# --- sisi depan: pegunungan saat matahari terbit --------------------------------------------------------------
y0, y1 = 0, 282
langit(0, y0, 1024, y1, (28, 60, 150), (255, 170, 70))
for i in range(36):
    a = math.pi + i * math.pi / 36
    if i % 2:
        P([(330, 190), (330 + 900 * math.cos(a), 190 + 900 * math.sin(a)), (330 + 900 * math.cos(a + .087), 190 + 900 * math.sin(a + .087))], (255, 196, 84) if i % 4 == 1 else (250, 140, 70))
P([(0, 0), (1024, 0), (1024, 18), (0, 18)], (28, 60, 150))
E(330, 176, 62, (255, 236, 130))
E(330, 176, 50, (255, 250, 205))
gunung(-90, 330, 236, 74, (74, 92, 168), (238, 244, 255))
gunung(360, 760, 236, 60, (58, 78, 152), (238, 244, 255))
gunung(640, 1100, 236, 96, (86, 104, 176), (238, 244, 255))
gunung(150, 420, 240, 186, (40, 104, 96))
gunung(560, 940, 240, 150, (34, 96, 84))
for k in range(9):      # teras kebun
    y = 214 + k * 7
    p = [(x, y + 7 * math.sin(x * .012 + k * .7)) for x in range(0, 1025, 16)]
    P(p + [(1024, 282), (0, 282)], [(70, 160, 60), (46, 128, 48), (112, 186, 70)][k % 3])
for i in range(26):
    E(20 + i * 40 + R.uniform(-8, 8), 262 + R.uniform(-5, 5), 8, (150, 214, 92))
    E(20 + i * 40, 260, 4, (222, 244, 160))
for i, (x, y) in enumerate(((840, 60), (880, 44), (915, 66), (120, 48), (160, 62))):
    d.arc(((x - 14) * S, (y - 6) * S, x * S, (y + 8) * S), 190, 340, fill=(24, 24, 40), width=2 * S)
    d.arc((x * S, (y - 6) * S, (x + 14) * S, (y + 8) * S), 200, 350, fill=(24, 24, 40), width=2 * S)
bingkai(y0, y1)
# --- sisi belakang: rusa di bukit, pita ombak dan bunga -------------------------------------------------------
y0, y1 = 282, 564
langit(0, y0, 1024, y1, (12, 110, 130), (246, 226, 120))
for k, c in enumerate(((214, 30, 38), (255, 205, 40), (30, 92, 190), (255, 255, 255), (232, 96, 24))):
    p = [(x, y0 + 74 + k * 17 + 34 * math.sin(x * .0078 + 1.1)) for x in range(0, 1025, 12)]
    P(p + [(x, y + 17) for x, y in reversed(p)], c)
gunung(560, 1010, 520, 330, (36, 66, 128), (240, 246, 255))
P([(x, 520 + 18 * math.sin(x * .01) - 26 * math.exp(-((x - 690) / 120) ** 2)) for x in range(0, 1025, 16)] + [(1024, 564), (0, 564)], (34, 110, 52))
E(690, 420, 82, (255, 238, 150))
rusa(668, 505, 1.12, (70, 34, 16))
for x, y, r, c in ((90, 480, 40, (226, 40, 70)), (168, 508, 28, (250, 130, 30)), (246, 484, 34, (236, 70, 150)), (330, 510, 24, (255, 255, 255)), (930, 500, 30, (226, 40, 70)), (980, 470, 22, (250, 130, 30)), (410, 494, 30, (150, 60, 190))):
    for s in (-1, 1):
        P([(x, y + r * .4), (x + s * r * 1.5, y + r * .1), (x + s * r * 1.1, y + r * .9)], (40, 140, 60))
    bunga(x, y, r, c)
bingkai(y0, y1)
im.paste(PINTU, (0, 564 * S))
# --- topi kabin -----------------------------------------------------------------------------------------------
d.rectangle((0, 884 * S, 1024 * S, 954 * S), fill=(18, 20, 28))
for i in range(-1, 14):
    for s in (0, 1):
        x = i * 34 if s == 0 else 1024 - i * 34
        if i < 7:
            P([(x, 884), (x + 17 * (1 - 2 * s), 884), (x + 47 * (1 - 2 * s), 954), (x + 30 * (1 - 2 * s), 954)], [(214, 30, 38), (255, 205, 40), (30, 110, 200)][i % 3])
d.text((512 * S, 919 * S), "HATI-HATI DI JALAN", font=F(40), fill=(255, 238, 120), anchor="mm", stroke_width=3 * S, stroke_fill=(150, 20, 20))
# --- pita hias dan penahan lumpur -----------------------------------------------------------------------------
d.rectangle((0, 954 * S, 1024 * S, 1024 * S), fill=(24, 66, 150))
for i in range(16):
    x = i * 64
    P([(x, 989), (x + 32, 958), (x + 64, 989), (x + 32, 1020)], (255, 205, 40) if i % 2 else (214, 30, 38))
    P([(x + 14, 989), (x + 32, 971), (x + 50, 989), (x + 32, 1007)], (255, 255, 255))
    E(x + 32, 989, 7, (24, 66, 150))
im = im.resize((1024, 1024), Image.LANCZOS)
# sedikit guratan kuas dan debu supaya tidak seperti gambar digital
n = Image.effect_noise((1024, 1024), 26).filter(ImageFilter.GaussianBlur(1.2)).convert("L")
im = Image.blend(im, Image.composite(im, Image.new("RGB", im.size, (96, 74, 52)), n.point(lambda v: min(255, 150 + v // 2))), .5)
im.save(sys.argv[1] + "/lukisan_bak.png")
print("lukisan_bak.png")
