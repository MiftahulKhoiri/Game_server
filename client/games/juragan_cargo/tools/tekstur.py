"""Siapkan tekstur game dari sumber CC0 (Poly Haven, ambientCG) + tekstur gambar sendiri.
Pakai: python3 tekstur.py <folder_sumber_mentah> <folder_assets/tekstur>"""
import math
import os
import random
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter, ImageFont

RAW, OUT = sys.argv[1], sys.argv[2]
os.makedirs(OUT, exist_ok=True)
rnd = random.Random(7)
npr = np.random.default_rng(7)

# nama keluaran: (sumber, ukuran, pengali rgb, saturasi, pakai normal, pakai orm)
PBR = {
    "aspal": ("asphalt_04", 1024, (.50, .51, .53), .8, 1, 1), "tanah_jalan": ("gravel_road", 1024, (1.0, .95, .9), 1.0, 1, 1),
    "rumput": ("leafy_grass", 1024, (.60, .78, .42), 1.05, 1, 0), "tanah": ("farm_soil", 512, (1.25, 1.15, 1.05), 1.0, 0, 0),
    "batu": ("rock_face_03", 512, (.72, .70, .68), .7, 0, 0), "hutan": ("forest_leaves_03", 512, (.9, .95, .75), .9, 0, 0),
    "genteng": ("clay_roof_tiles_02", 512, (.82, .80, .80), .85, 1, 1), "genteng_tua": ("roof_07", 512, (.95, .92, .9), .9, 1, 1),
    "seng": ("corrugated_iron_02", 512, (1.5, 1.5, 1.55), .5, 1, 1), "plester": ("white_plaster_02", 512, (1.35, 1.35, 1.35), .6, 1, 1),
    "bata": ("red_brick_plaster_patch_02", 512, (1, 1, 1), 1.0, 1, 1), "papan": ("raw_plank_wall", 512, (.85, .82, .8), .9, 1, 1),
    "papan_tua": ("weathered_planks", 512, (1.25, 1.2, 1.15), 1.0, 1, 1), "kayu": ("wood_planks", 512, (1, 1, 1), .9, 1, 1),
    "beton": ("concrete_floor_worn_001", 512, (1.65, 1.62, 1.55), .7, 1, 1), "kulit_kayu": ("bark_brown_02", 512, (.95, .9, .85), .8, 1, 0),
    "kulit_kelapa": ("palm_tree_bark", 512, (.9, .9, .88), .8, 0, 0), "ubin": ("floor_tiles_06", 512, (1, 1, 1), .8, 0, 1),
    "pasir": ("aerial_beach_01", 512, (1.42, 1.34, 1.16), 1.1, 0, 0), "pasir_jalan": ("aerial_beach_01", 512, (.88, .82, .69), 1.1, 0, 0), "paving": ("concrete_pavers", 512, (1.30, 1.32, 1.36), .35, 0, 0),
}


def pbr():
    for n, (src, sz, mul, sat, nor, orm) in PBR.items():
        im = Image.open(f"{RAW}/{src}_d.jpg").convert("RGB")
        w, h = im.size
        if w != h:
            im = im.crop((0, 0, min(w, h), min(w, h))) if n != "kulit_kelapa" else im
        im = im.resize((sz, sz), Image.LANCZOS)
        im = ImageEnhance.Color(im).enhance(sat)
        a = np.asarray(im).astype(float) * np.array(mul)
        Image.fromarray(a.clip(0, 255).astype("uint8")).save(f"{OUT}/{n}_d.jpg", quality=90)
        if nor:
            Image.open(f"{RAW}/{src}_n.jpg").convert("RGB").resize((sz, sz), Image.LANCZOS).save(f"{OUT}/{n}_n.jpg", quality=92)
        if orm:
            r = Image.open(f"{RAW}/{src}_r.jpg").convert("L").resize((sz // 2, sz // 2), Image.LANCZOS)
            ao = Image.open(f"{RAW}/{src}_a.jpg").convert("L").resize((sz // 2, sz // 2), Image.LANCZOS) if os.path.exists(f"{RAW}/{src}_a.jpg") else Image.new("L", r.size, 255)
            Image.merge("RGB", (ao, r, Image.new("L", r.size, 0))).save(f"{OUT}/{n}_orm.jpg", quality=90)


def leaves(name):
    """Potong tiap daun dari lembar LeafSet menjadi gambar RGBA (ujung daun ke atas)."""
    d = f"{RAW}/leaf/{name}"
    c = Image.open(f"{d}/{name}_1K-JPG_Color.jpg").convert("RGB")
    o = Image.open(f"{d}/{name}_1K-JPG_Opacity.jpg").convert("L").resize(c.size)
    c.putalpha(o)
    return c


def sel(im, cols, rows, i, j):
    w, h = im.width / cols, im.height / rows
    q = im.crop((int(i * w), int(j * h), int((i + 1) * w), int((j + 1) * h)))
    return q.crop(q.getbbox() or (0, 0, 1, 1))


def bleed(im):
    """Isi warna di luar alfa supaya tepi tidak putih saat diperkecil."""
    a = np.asarray(im).astype(float)
    al = a[..., 3:] / 255
    acc, wt = a[..., :3] * al, al.copy()
    for r in (2, 5, 12, 30):
        k = Image.merge("RGBA", [Image.fromarray((acc[..., i] / np.maximum(wt[..., 0], 1e-4)).clip(0, 255).astype("uint8")) for i in range(3)] + [Image.fromarray((wt[..., 0].clip(0, 1) * 255).astype("uint8"))])
        b = np.asarray(k).astype(float)
        pm = b[..., :3] * b[..., 3:] / 255
        blur = np.stack([np.asarray(Image.fromarray(pm[..., i].clip(0, 255).astype("uint8")).filter(ImageFilter.GaussianBlur(r))) for i in range(3)], -1).astype(float)
        bw = np.asarray(Image.fromarray(b[..., 3].astype("uint8")).filter(ImageFilter.GaussianBlur(r))).astype(float)[..., None] / 255
        m = wt[..., :1] < .5
        acc = np.where(m, blur, acc)
        wt = np.where(m, bw, wt)
    rgb = acc / np.maximum(wt, 1e-3)
    return Image.fromarray(np.concatenate([rgb.clip(0, 255), a[..., 3:]], -1).astype("uint8"), "RGBA")


def cluster(out, ls, n, size, spread, tint, fruit=None, S=1024):
    """Rumpun daun pada ranting untuk kartu pohon."""
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    dr = ImageDraw.Draw(im)
    tips = []
    for b in range(9):
        a = math.radians(rnd.uniform(-75, 75) if b else 0)
        L = S * rnd.uniform(.32, .47) if b else S * .45
        x0, y0 = S / 2, S * .92 - (0 if b == 0 else rnd.uniform(.1, .5) * S * .6)
        pts = [(x0 + math.sin(a) * L * t, y0 - math.cos(a) * L * t - 40 * t * t) for t in np.linspace(0, 1, 9)]
        dr.line(pts, fill=(70, 55, 38, 255), width=9 if b == 0 else 5)
        tips += [(p, a) for p in pts[2:]] * 2
    order = [(rnd.random(), t) for t in (rnd.choices(tips, k=n))]
    order.sort(key=lambda q: q[0])
    for dep, ((x, y), a) in order:
        lf = rnd.choice(ls)
        h = int(S * size * rnd.uniform(.75, 1.2))
        w = max(4, int(h * lf.width / lf.height * rnd.uniform(.7, 1.0)))
        q = lf.resize((w, h), Image.LANCZOS)
        k = .50 + .55 * dep
        A = np.asarray(q).astype(float)
        A[..., :3] *= np.array(tint) * k * rnd.uniform(.88, 1.12)
        q = Image.fromarray(A.clip(0, 255).astype("uint8"), "RGBA")
        c = Image.new("RGBA", (h * 2, h * 2))
        c.paste(q, (h - w // 2, 0))
        c = c.rotate(-math.degrees(a) + rnd.uniform(-80, 80), Image.BICUBIC)
        jx, jy = rnd.gauss(0, spread * S), rnd.gauss(0, spread * S)
        im.alpha_composite(c, (int(min(max(x + jx - h, -h + 60), S - h - 60)) if False else max(0, min(S - 2 * h, int(x + jx - h))), max(0, min(S - 2 * h, int(y + jy - h)))))
    if fruit:
        for _ in range(fruit):
            x, y = rnd.uniform(.22, .78) * S, rnd.uniform(.25, .8) * S
            r = S * .040
            for i in range(int(r), 0, -1):
                t = 1 - i / r
                col = (int(120 + 110 * t), int(18 + 60 * t * t), int(16 + 25 * t), 255)
                ox = -r * .25 * t
                ImageDraw.Draw(im).ellipse((x + ox - i, y + ox - i, x + ox + i, y + ox + i), fill=col)
    bleed(im.resize((512, 512), Image.LANCZOS)).save(f"{OUT}/{out}.png")


def frond():
    """Pelepah kelapa (sumbu tegak, pangkal di bawah)."""
    W, H = 512, 1536
    im = Image.new("RGBA", (W, H))
    d = ImageDraw.Draw(im)
    for i in range(120):
        t = i / 119
        y = H * (.97 - .92 * t)
        ln = W * .47 * math.sin(math.pi * min(1, .16 + t * .93)) ** .6
        for s in (-1, 1):
            an = math.radians(38 + 30 * t + rnd.uniform(-5, 5))
            l2 = ln * rnd.uniform(.85, 1.05)
            x1, y1 = W / 2 + s * l2 * math.sin(an) * 1.0, y - l2 * math.cos(an) * .75 + rnd.uniform(0, 14)
            g = rnd.uniform(.75, 1.1)
            col = (int(74 * g), int(112 * g), int(38 * g), 255)
            mx, my = (W / 2 + x1) / 2, (y + y1) / 2 - 8
            d.polygon([(W / 2, y - 6), (mx, my - 7), (x1, y1), (mx, my + 7), (W / 2, y + 6)], fill=col)
            d.line([(W / 2, y), (mx, my), (x1, y1)], fill=(int(120 * g), int(150 * g), int(70 * g), 255), width=2)
    d.line([(W / 2, H), (W / 2, H * .05)], fill=(150, 140, 80, 255), width=12)
    bleed(im.resize((256, 768), Image.LANCZOS)).resize((256, 512), Image.LANCZOS).save(f"{OUT}/daun_kelapa.png")


def banana():
    W, H = 512, 1024
    im = Image.new("RGBA", (W, H))
    d = ImageDraw.Draw(im)
    L, R = [], []
    for i in range(60):
        t = i / 59
        w = W * .42 * math.sin(math.pi * min(1, .10 + .90 * t)) ** .55
        y = H * (.95 - .92 * t)
        L.append((W / 2 - w, y))
        R.append((W / 2 + w, y))
    d.polygon(L + R[::-1], fill=(92, 138, 44, 255))
    for i in range(150):
        t = i / 149
        y = H * (.95 - .92 * t)
        g = rnd.uniform(.82, 1.14)
        for s in (-1, 1):
            d.line([(W / 2, y), (W / 2 + s * W * .45, y - 60)], fill=(int(92 * g), int(138 * g), int(44 * g), 255), width=5)
    m = Image.new("L", (W, H))
    dm = ImageDraw.Draw(m)
    dm.polygon(L + R[::-1], fill=255)
    for _ in range(9):      # sobekan
        s = rnd.choice((-1, 1))
        y = rnd.uniform(.15, .85) * H
        dm.polygon([(W / 2 + s * W * .08, y), (W / 2 + s * W * .5, y - 78), (W / 2 + s * W * .5, y - 52)], fill=0)
    im.putalpha(m)
    d = ImageDraw.Draw(im)
    d.line([(W / 2, H), (W / 2, H * .04)], fill=(172, 180, 96, 255), width=12)
    bleed(im.resize((256, 512), Image.LANCZOS)).save(f"{OUT}/daun_pisang.png")


def tuft(out, n, cols, hmin, bend, W=512, H=512, grain=False, spread=.42, S2=256):
    im = Image.new("RGBA", (W, H))
    d = ImageDraw.Draw(im)
    for i in range(n):
        x0 = W * (.5 + rnd.uniform(-spread, spread))
        h = H * rnd.uniform(hmin, .97)
        dx = (x0 - W / 2) * .35 + rnd.gauss(0, bend) * W
        c = np.array(rnd.choice(cols)) * rnd.uniform(.75, 1.1)
        w = rnd.uniform(5, 10)
        P = [(x0 + dx * t * t, H - h * (t - .12 * t * t * abs(dx) / W)) for t in np.linspace(0, 1, 10)]
        poly = [(p[0] - w * (1 - k / 9.5) * .8, p[1]) for k, p in enumerate(P)] + [(p[0] + w * (1 - k / 9.5) * .8, p[1]) for k, p in reversed(list(enumerate(P)))]
        d.polygon(poly, fill=tuple(int(v) for v in c) + (255,))
        if grain and rnd.random() < .5:
            gx, gy = P[-1]
            for k in range(12):
                yy = gy + k * 7
                xx = gx + math.copysign(k * 1.6, dx)
                d.ellipse((xx - 5, yy - 4, xx + 5, yy + 4), fill=(196, 170, 84, 255))
    a = np.asarray(im).astype(float)
    shade = np.linspace(1.08, .55, H)[:, None, None]
    a[..., :3] *= shade
    bleed(Image.fromarray(a.clip(0, 255).astype("uint8"), "RGBA").resize((S2, S2), Image.LANCZOS)).save(f"{OUT}/{out}.png")


def noise_tex():
    """Derau mulus berulang (awan, variasi tanah, genangan): R,G,B = skala berbeda."""
    N = 512
    ch = []
    for seed, beta in ((1, 1.75), (2, 1.45), (3, 1.0)):
        g = np.random.default_rng(seed)
        f = np.fft.fftfreq(N) * N
        r = np.hypot(*np.meshgrid(f, f))
        r[0, 0] = 1
        s = np.fft.ifft2(np.exp(2j * np.pi * g.random((N, N))) * r ** -beta * (r > 1.5)).real
        s = np.argsort(np.argsort(s.ravel())).reshape(N, N) / (N * N)   # sebaran rata
        ch.append(Image.fromarray((s * 255).astype("uint8")))
    Image.merge("RGB", ch).save(f"{OUT}/derau.png")


def font(sz):
    for p in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf"):
        if os.path.exists(p):
            return ImageFont.truetype(p, sz)
    return ImageFont.load_default(sz)


PAPAN = [   # atlas papan nama 2 kolom x 8 baris (semua nama fiktif)
    ("TOKO SAYUR BU SARI", "segar tiap pagi", (28, 110, 52), (255, 255, 240)), ("TOKO KELONTONG PAK DARMO", "sembako - air galon", (176, 32, 30), (255, 238, 120)),
    ("TOKO BANGUNAN BATU KUAT", "semen - pasir - bata - kayu", (24, 62, 128), (255, 255, 255)), ("GUDANG LUMBUNG RAYA", "bongkar muat barang", (70, 74, 80), (255, 214, 70)),
    ("DEPOT AIR TIRTA LERENG", "isi ulang galon", (18, 122, 172), (255, 255, 255)), ("PENGGERGAJIAN RIMBA RAPI", "kayu olahan", (92, 58, 28), (255, 232, 190)),
    ("KEBUN APEL LERENG BIRU", "petik langsung", (150, 24, 34), (255, 255, 255)), ("PASAR SUKAJATI", "buka pagi sampai sore", (20, 96, 88), (255, 246, 210)),
    ("SELAMAT DATANG", "DESA SUKAJATI", (22, 84, 44), (255, 255, 255)), ("POM JURAGAN", "isi bensin di sini", (214, 92, 16), (255, 255, 255)),
    ("PEMBAKARAN BATA PAK GITO", "bata merah kering", (140, 60, 36), (255, 240, 220)), ("WARUNG PUNCAK", "kopi - mi - gorengan", (190, 140, 20), (40, 24, 10)),
    ("PROYEK RUMAH", "awas ada pekerjaan", (240, 190, 20), (20, 20, 20)), ("KEBUN SAYUR PAK WIRYO", "bayam - kol - wortel", (60, 120, 30), (255, 255, 230)),
    ("GARASI JURAGAN CARGO", "bengkel dan servis", (30, 34, 42), (255, 150, 40)), ("HATI-HATI", "tikungan tajam", (240, 190, 20), (20, 20, 20)),
]


PAPAN_PANTAI = [
    ("TPI MINA RAHAYU", "tempat pelelangan ikan", (16, 78, 128), (255, 255, 255)), ("PASAR IKAN SEGARA", "segar langsung dari laut", (18, 118, 128), (255, 246, 210)),
    ("TOKO ALAT LAUT JANGKAR", "jaring - tali - pelampung", (24, 54, 92), (255, 208, 80)), ("RUMAH MAKAN BU TIRTA", "ikan bakar - sambal - kelapa muda", (150, 52, 24), (255, 240, 200)),
    ("PELABUHAN TELUK BIRU", "kantor - bongkar muat", (14, 62, 110), (255, 255, 255)), ("GUDANG DINGIN SAMUDRA", "penyimpanan ikan", (232, 238, 240), (20, 88, 132)),
    ("KOPERASI GARAM RAKYAT", "garam bersih - harga pas", (30, 112, 100), (255, 255, 255)), ("TAMBAK GARAM PAK KARTO", "panen tiap kemarau", (240, 238, 226), (40, 80, 110)),
    ("KEBUN KELAPA NYIUR INDAH", "kelapa muda - kelapa tua", (48, 104, 42), (255, 250, 220)), ("RUMPUT LAUT BU WATI", "jemur - timbang - kirim", (112, 40, 54), (255, 236, 220)),
    ("MERCUSUAR TANJUNG CAMAR", "penjaga cahaya laut", (190, 44, 34), (255, 255, 255)), ("POM JURAGAN PESISIR", "isi bensin di sini", (214, 92, 16), (255, 255, 255)),
    ("TOKO KELONTONG PAK HASAN", "sembako - air galon", (176, 32, 30), (255, 238, 120)), ("WARUNG PANDANG LAUT", "kopi - pisang goreng", (190, 140, 20), (40, 24, 10)),
    ("GARASI JURAGAN CARGO", "cabang Tanjung Camar", (30, 34, 42), (255, 150, 40)), ("PENGINAPAN BUKIT BIRU", "sedang dibangun - awas", (240, 190, 20), (20, 20, 20)),
]
PAPAN_KOTA = [
    ("PASAR INDUK SUMBER PANGAN", "buka 24 jam", (22, 100, 60), (255, 246, 200)), ("SWALAYAN SERBA ADA", "belanja hemat tiap hari", (206, 40, 44), (255, 255, 255)),
    ("TOKO ELEKTRONIK CAHAYA", "tv - kipas - kulkas", (20, 60, 150), (255, 224, 60)), ("MEBEL JATI MAKMUR", "lemari - kursi - meja", (98, 58, 26), (255, 232, 190)),
    ("KANTOR PAKET KILAT", "antar cepat dan aman", (232, 104, 18), (255, 255, 255)), ("PABRIK MINUMAN SARI SEGAR", "teh - jeruk - air mineral", (18, 130, 90), (255, 255, 255)),
    ("GUDANG KOTA SENTOSA", "bongkar muat barang", (58, 66, 78), (255, 206, 70)), ("BANGUNAN JAYA KOTA", "semen - bata - kayu", (24, 62, 128), (255, 255, 255)),
    ("RUMAH MAKAN SELERA KOTA", "nasi - soto - es teh", (168, 34, 30), (255, 236, 130)), ("SEKOLAH TUNAS KOTA", "belajar dengan gembira", (24, 84, 120), (255, 255, 245)),
    ("PERUMAHAN GRIYA ASRI", "blok A - B - C", (46, 104, 52), (255, 255, 240)), ("POM JURAGAN KOTA", "isi bensin di sini", (214, 92, 16), (255, 255, 255)),
    ("PROYEK RUKO BARU", "awas ada pekerjaan", (240, 190, 20), (20, 20, 20)), ("TAMAN MERDEKA", "jaga kebersihan", (30, 96, 60), (255, 255, 240)),
    ("GARASI JURAGAN CARGO", "cabang Kota", (30, 34, 42), (255, 150, 40)), ("APOTEK SEHAT SELALU", "obat - vitamin", (240, 246, 244), (16, 130, 90)),
]


PAPAN_GUNUNG = [
    ("TERMINAL SAYUR PUNCAK SARI", "panen pagi - kirim pagi", (24, 104, 56), (255, 246, 200)), ("PASAR KABUT PAGI", "sayur - buah - bunga", (20, 92, 104), (255, 246, 210)),
    ("KOPERASI SUSU LEMBAH HIJAU", "susu segar tiap hari", (236, 242, 246), (24, 92, 150)), ("TOKO BANGUNAN LERENG KOKOH", "semen - pasir - bata - kayu", (24, 62, 128), (255, 255, 255)),
    ("KIOS TANI SUBUR MAKMUR", "bibit - pupuk - alat kebun", (62, 122, 36), (255, 240, 130)), ("GUDANG SEJUK CEMARA", "simpan sayur tetap segar", (70, 82, 96), (255, 214, 70)),
    ("TOKO SAYUR BU LINA", "segar dari kebun", (28, 110, 52), (255, 255, 240)), ("KEBUN KOL PAK ENGKOS", "kol - selada - wortel", (54, 118, 44), (255, 255, 226)),
    ("KEBUN KENTANG BU IMAS", "kentang gunung pilihan", (120, 78, 36), (255, 238, 196)), ("KEBUN TEH EMBUN PAGI", "petik pucuk muda", (26, 96, 62), (240, 255, 220)),
    ("PABRIK TEH EMBUN PAGI", "teh hijau - teh hitam", (238, 240, 226), (30, 96, 56)), ("PETERNAKAN LEMBAH HIJAU", "sapi perah sehat", (150, 52, 36), (255, 250, 236)),
    ("WARUNG NEGERI AWAN", "teh hangat - jagung bakar", (190, 140, 20), (40, 24, 10)), ("SAUNG MAKAN TEPI TEBING", "nasi liwet - sup hangat", (110, 58, 26), (255, 236, 190)),
    ("GARASI JURAGAN CARGO", "cabang Pegunungan", (30, 34, 42), (255, 150, 40)), ("POM JURAGAN PEGUNUNGAN", "isi bensin di sini", (214, 92, 16), (255, 255, 255)),
]


def signs():
    for n, d in (("papan_nama", PAPAN), ("papan_pantai", PAPAN_PANTAI), ("papan_kota", PAPAN_KOTA), ("papan_gunung", PAPAN_GUNUNG)):
        atlas_papan(n, d)
    pelat()


def atlas_papan(nama, daftar):
    W, H = 1024, 1024
    im = Image.new("RGB", (W, H))
    for i, (a, b, bg, fg) in enumerate(daftar):
        x, y = (i % 2) * 512, (i // 2) * 128
        t = Image.new("RGB", (1024, 256), bg)
        d = ImageDraw.Draw(t)
        d.rectangle((10, 10, 1013, 245), outline=fg, width=6)
        s = 104
        while d.textlength(a, font=font(s)) > 950:
            s -= 2
        d.text((512, 104), a, font=font(s), fill=fg, anchor="mm")
        d.text((512, 200), b, font=font(48), fill=fg, anchor="mm")
        q = np.asarray(t.resize((512, 128), Image.LANCZOS)).astype(float)
        q *= (.86 + .14 * npr.random((16, 64)).repeat(8, 0).repeat(8, 1))[..., None]
        im.paste(Image.fromarray(q.clip(0, 255).astype("uint8")), (x, y))
    im.save(f"{OUT}/{nama}.png")


def pelat():
    p = Image.new("RGB", (256, 80), (236, 236, 232))     # pelat nomor fiktif
    d = ImageDraw.Draw(p)
    d.rectangle((3, 3, 252, 76), outline=(20, 20, 20), width=3)
    d.text((128, 34), "JC 2026 GO", font=font(38), fill=(15, 15, 15), anchor="mm")
    d.text((128, 65), "12 - 30", font=font(14), fill=(15, 15, 15), anchor="mm")
    p.save(f"{OUT}/pelat.png")


RAMBU = [   # atlas kedua: penunjuk arah di simpang (kiri/kanan) + nama tempat umum (semua fiktif)
    ("DUSUN SEKARWANGI", "sekolah - masjid - lapangan", -1), ("DUSUN SEKARWANGI", "sekolah - masjid - lapangan", 1), ("GUDANG", "Lumbung Raya", -1), ("GUDANG", "Lumbung Raya", 1),
    ("PENGGERGAJIAN", "Rimba Rapi", -1), ("PENGGERGAJIAN", "Rimba Rapi", 1), ("KEBUN APEL", "Lereng Biru", -1), ("KEBUN APEL", "Lereng Biru", 1),
    ("KEBUN SAYUR", "Pak Wiryo - sawah", -1), ("KEBUN SAYUR", "Pak Wiryo - sawah", 1), ("SD NEGERI SUKAJATI", "belajar - bermain - berbagi", 0), ("MASJID NURUL FALAH", "Dusun Sekarwangi", 0),
    ("KANDANG PAK WARSO", "sapi - kambing", 0), ("LAPANGAN SEKARWANGI", "ayo olahraga", 0), ("AWAS HEWAN", "kurangi kecepatan", 2), ("AWAS ANAK", "kurangi kecepatan", 2),
]


RAMBU_PANTAI = [
    ("KAMPUNG NELAYAN", "TPI - rumah panggung", -1), ("KAMPUNG NELAYAN", "TPI - rumah panggung", 1), ("PELABUHAN", "Teluk Biru", -1), ("PELABUHAN", "Teluk Biru", 1),
    ("MERCUSUAR", "Tanjung Camar", -1), ("MERCUSUAR", "Tanjung Camar", 1), ("TAMBAK GARAM", "Pak Karto", -1), ("TAMBAK GARAM", "Pak Karto", 1),
    ("KEBUN KELAPA", "Nyiur Indah", -1), ("KEBUN KELAPA", "Nyiur Indah", 1), ("SD NEGERI TANJUNG CAMAR", "belajar - bermain - berbagi", 0), ("MASJID AL BAHRI", "Kampung Tanjung Camar", 0),
    ("SELAMAT DATANG", "PANTAI TANJUNG CAMAR", 0), ("LAPANGAN PANTAI", "ayo olahraga", 0), ("AWAS HEWAN", "kurangi kecepatan", 2), ("AWAS ANAK", "kurangi kecepatan", 2),
]
RAMBU_KOTA = [
    ("KAWASAN GUDANG", "pabrik - gudang", -1), ("KAWASAN GUDANG", "pabrik - gudang", 1), ("PERUMAHAN", "Griya Asri", -1), ("PERUMAHAN", "Griya Asri", 1),
    ("PASAR INDUK", "Sumber Pangan", -1), ("PASAR INDUK", "Sumber Pangan", 1), ("PUSAT KOTA", "taman - pertokoan", -1), ("PUSAT KOTA", "taman - pertokoan", 1),
    ("JALAN LINGKAR", "gudang - pasar", -1), ("JALAN LINGKAR", "gudang - pasar", 1), ("SEKOLAH TUNAS KOTA", "belajar dengan gembira", 0), ("MASJID RAYA AN NUR", "Alun-alun Kota", 0),
    ("SELAMAT DATANG", "KOTA HARAPAN JAYA", 0), ("LAPANGAN KOTA", "ayo olahraga", 0), ("LAMPU LALU LINTAS", "siap berhenti", 2), ("AWAS ANAK", "kurangi kecepatan", 2),
]


RAMBU_GUNUNG = [
    ("KAMPUNG CEMARA", "sekolah - masjid - lapangan", -1), ("KAMPUNG CEMARA", "sekolah - masjid - lapangan", 1), ("KEBUN SAYUR", "Pak Engkos", -1), ("KEBUN SAYUR", "Pak Engkos", 1),
    ("KEBUN TEH", "Embun Pagi", -1), ("KEBUN TEH", "Embun Pagi", 1), ("LEMBAH TERNAK", "sapi perah", -1), ("LEMBAH TERNAK", "sapi perah", 1),
    ("BUKIT AWAN", "kebun kentang - vila", -1), ("BUKIT AWAN", "kebun kentang - vila", 1), ("SD NEGERI CEMARA", "belajar - bermain - berbagi", 0), ("MASJID AL HIKMAH", "Kampung Cemara", 0),
    ("SELAMAT DATANG", "DATARAN TINGGI CEMARA", 0), ("LAPANGAN CEMARA", "ayo olahraga", 0), ("AWAS HEWAN", "kurangi kecepatan", 2), ("AWAS KABUT", "nyalakan lampu - pelan", 2),
]


def daun_teh():
    """Permukaan perdu teh rapat dilihat dari atas/samping, bisa diulang."""
    N = 1024
    im = Image.new("RGB", (N, N), (22, 52, 22))
    d = ImageDraw.Draw(im)
    r = random.Random(31)
    for i in range(9000):
        t = i / 9000
        x, y, a, l = r.uniform(0, N), r.uniform(0, N), r.uniform(0, 6.283), r.uniform(15, 27)
        g = (.42 + .62 * t) * r.uniform(.82, 1.14)
        c = (70, 124, 44) if r.random() < .80 else ((128, 172, 62) if t > .5 else (52, 98, 40))
        c = tuple(int(min(255, v * g)) for v in c)
        for dx in (-N, 0, N):
            for dy in (-N, 0, N):
                if -40 < x + dx < N + 40 and -40 < y + dy < N + 40:
                    X, Y = x + dx, y + dy
                    ux, uy = math.cos(a) * l, math.sin(a) * l
                    vx, vy = -math.sin(a) * l * .34, math.cos(a) * l * .34
                    d.polygon([(X - ux, Y - uy), (X - ux * .2 + vx, Y - uy * .2 + vy), (X + ux, Y + uy), (X - ux * .2 - vx, Y - uy * .2 - vy)], fill=c)
                    d.line([(X - ux, Y - uy), (X + ux, Y + uy)], fill=tuple(int(min(255, v * 1.25)) for v in c), width=1)
    return im


def kebun_petak():
    """Guludan sayur dilihat dari atas: 5 baris x 8 tanaman per 4 m, tanah gembur gelap di antaranya. Bisa diulang."""
    N = 1024
    y, x = np.mgrid[0:N, 0:N] / N
    baris = np.abs((y * 5) % 1 - .5) * 2
    n = np.asarray(Image.open(f"{RAW}/farm_soil_d.jpg").convert("RGB").resize((N, N), Image.LANCZOS)).astype(float)
    n = n * (1.05 - .5 * np.clip((baris - .62) * 3, 0, 1))[..., None] * np.array([1.0, .86, .74])
    im = Image.fromarray(n.clip(0, 255).astype("uint8"))
    d = ImageDraw.Draw(im)
    r = random.Random(8)
    for b in range(5):
        for k in range(8):
            cx, cy = (k + .5) * 128 + r.uniform(-8, 8), (b + .5) * 204.8 + r.uniform(-7, 7)
            R0 = r.uniform(62, 78)
            for ring, (f, w) in enumerate(((1.0, (74, 124, 58)), (.80, (96, 150, 72)), (.58, (126, 178, 92)), (.36, (160, 204, 120)))):
                m = 9 - ring
                for q in range(m):
                    a = q * 6.283 / m + ring * .5 + r.uniform(-.15, .15)
                    g = r.uniform(.86, 1.12)
                    x0, y0 = cx + math.cos(a) * R0 * f * .52, cy + math.sin(a) * R0 * f * .52
                    rr = R0 * f * .50
                    d.ellipse((x0 - rr, y0 - rr, x0 + rr, y0 + rr), fill=tuple(int(min(255, v * g)) for v in w), outline=tuple(int(v * .62) for v in w), width=2)
                    d.line((cx, cy, cx + math.cos(a) * R0 * f * .95, cy + math.sin(a) * R0 * f * .95), fill=tuple(int(min(255, v * 1.22)) for v in w), width=3)
            d.ellipse((cx - 13, cy - 13, cx + 13, cy + 13), fill=(196, 226, 150))
    return im


def rambu(daftar=None):
    im = Image.new("RGB", (1024, 1024))
    for i, (a, b, j) in enumerate(daftar or RAMBU):
        bg, fg = ((16, 92, 52), (255, 255, 255)) if abs(j) == 1 else (((240, 190, 20), (20, 20, 20)) if j == 2 else ((24, 84, 120), (255, 255, 245)))
        t = Image.new("RGB", (1024, 256), bg)
        d = ImageDraw.Draw(t)
        d.rectangle((10, 10, 1013, 245), outline=fg, width=7)
        x0, x1 = (230, 990) if j == -1 else ((34, 794) if j == 1 else (30, 994))
        s = 112
        while d.textlength(a, font=font(s)) > x1 - x0:
            s -= 2
        d.text(((x0 + x1) / 2, 100), a, font=font(s), fill=fg, anchor="mm")
        s = 54
        while d.textlength(b, font=font(s)) > x1 - x0:
            s -= 2
        d.text(((x0 + x1) / 2, 196), b, font=font(s), fill=fg, anchor="mm")
        if abs(j) == 1:
            c = 126 if j < 0 else 898
            d.polygon([(c + j * 84, 128), (c, 46), (c, 98), (c - j * 80, 98), (c - j * 80, 158), (c, 158), (c, 210)], fill=fg)
        im.paste(t.resize((512, 128), Image.LANCZOS), ((i % 2) * 512, (i // 2) * 128))
    return im


def dash():
    """Panel jarum: spidometer & rpm (skala), jarum digambar terpisah di game."""
    W, H = 1024, 280
    im = Image.new("RGB", (W, H), (8, 9, 11))
    d = ImageDraw.Draw(im)
    for cx, mx, st, un in ((330, 160, 20, "km/j"), (694, 8, 1, "x1000 rpm")):
        d.ellipse((cx - 132, 8, cx + 132, 272), outline=(90, 94, 100), width=5)
        n = mx // st * 2
        for i in range(n + 1):
            a = math.radians(-225 + 270 * i / n)
            r0 = 100 if i % 2 == 0 else 110
            d.line((cx + r0 * math.cos(a), 140 + r0 * math.sin(a), cx + 122 * math.cos(a), 140 + 122 * math.sin(a)), fill=(240, 240, 240) if i < n * .85 else (240, 60, 40), width=4)
            if i % 2 == 0:
                d.text((cx + 80 * math.cos(a), 140 + 80 * math.sin(a)), str(i // 2 * st), font=font(20), fill=(235, 235, 235), anchor="mm")
        d.text((cx, 205), un, font=font(18), fill=(150, 180, 200), anchor="mm")
    for cx, t in ((96, "BENSIN"), (928, "SUHU")):
        d.arc((cx - 66, 80, cx + 66, 212), 200, 340, fill=(220, 220, 220), width=5)
        d.text((cx, 190), t, font=font(18), fill=(150, 180, 200), anchor="mm")
    im.save(f"{OUT}/panel.png")


def kaca_gedung():
    """Muka gedung berkaca: 4x4 bidang kaca kebiruan memantulkan langit, bingkai aluminium."""
    y, x = np.mgrid[0:1024, 0:1024] / 256.0
    lang = np.clip(1.0 - (y % 1.0) * .55 + .18 * np.sin(x * 1.7 + np.floor(y) * 2.1), 0, 1.2)[..., None]
    c = np.array([88, 122, 146.]) * lang
    r = npr.random((4, 4)).repeat(256, 0).repeat(256, 1)[..., None]
    c = c * (.80 + .32 * r)
    t = (((x % 1) < .05) | ((x % 1) > .95) | ((y % 1) < .05) | ((y % 1) > .95) | (np.abs(x % 1 - .5) < .012))[..., None]
    c = np.where(t, np.array([176, 180, 184.]), c)
    return Image.fromarray(c.clip(0, 255).astype("uint8"))


def samping():
    """Dinding samping/belakang ruko 9,6 x 9,6 m: jendela berteralis, pipa talang, AC, kabel, noda air, cat iklan pudar (fiktif)."""
    N = 1024
    s = N / 9.6
    im = Image.new("RGB", (N, N), (232, 230, 226))
    d = ImageDraw.Draw(im)
    f = lambda x0, z0, x1, z1: (x0 * s, N - z1 * s, x1 * s, N - z0 * s)
    for l in range(3):
        z = l * 3.2
        d.rectangle(f(0, z - .06, 9.6, z + .08), fill=(206, 204, 198))
        for x, w in ((1.3, 1.1), (4.2, .8), (7.4, 1.3)):
            if (l, x) in ((0, 4.2), (2, 7.4)):
                continue
            d.rectangle(f(x - .1, z + .95, x + w + .1, z + 2.35), fill=(246, 245, 240))
            d.rectangle(f(x, z + 1.05, x + w, z + 2.25), fill=(52, 62, 70))
            for k in range(1, 5):
                q = x + w * k / 5
                d.rectangle(f(q - .015, z + 1.05, q + .015, z + 2.25), fill=(170, 172, 172))
            d.rectangle(f(x, z + 1.62, x + w, z + 1.66), fill=(170, 172, 172))
            d.rectangle(f(x - .2, z + 2.42, x + w + .2, z + 2.52), fill=(190, 186, 178))
    for x, z in ((3.0, 4.1), (6.4, 7.4), (6.3, 1.0)):      # AC
        d.rectangle(f(x, z, x + .85, z + .6), fill=(222, 222, 218), outline=(120, 120, 118), width=3)
        d.ellipse(f(x + .12, z + .06, x + .6, z + .54), fill=(96, 98, 100))
    d.rectangle(f(.35, 0, .47, 9.6), fill=(150, 156, 160))      # talang
    d.rectangle(f(9.0, 0, 9.08, 9.6), fill=(130, 132, 134))
    for k in range(4):      # kabel
        y0 = (2.9 + k * .12 + (3.2 if k > 1 else 0)) * s
        d.line([(x * N / 24, N - y0 + 9 * math.sin(x * .9 + k)) for x in range(25)], fill=(40, 40, 42), width=4)
    ik = Image.new("RGBA", (int(4.4 * s), int(1.9 * s)), (196, 74, 56, 150))      # iklan cat dinding pudar
    e = ImageDraw.Draw(ik)
    e.text((ik.width / 2, ik.height * .36), "TEH HANGAT", font=font(74), fill=(250, 244, 226, 210), anchor="mm")
    e.text((ik.width / 2, ik.height * .74), "CAP GUNUNG BIRU", font=font(44), fill=(250, 244, 226, 200), anchor="mm")
    im.paste(ik, (int(1.9 * s), int(N - 9.25 * s)), ik)
    a = np.asarray(im).astype(float)
    kb = np.asarray(Image.fromarray((npr.random((16, 48)) * 255).astype("uint8")).resize((N, N), Image.BICUBIC)).astype(float) / 255
    kh = np.asarray(Image.fromarray((npr.random((128, 128)) * 255).astype("uint8")).resize((N, N), Image.BICUBIC)).astype(float) / 255
    y = np.mgrid[0:N, 0:N][0] / N
    noda = 1 - .26 * np.clip(kb * 1.5 - .55, 0, 1) * (.35 + .65 * ((y * 3) % 1)) - .20 * np.clip((y - .90) * 10, 0, 1) * (.4 + .6 * kh)
    a = a * (noda * (.95 + .08 * kh))[..., None] * np.array([1.0, .995, .98])
    return Image.fromarray(a.clip(0, 255).astype("uint8"))


def keramik():
    """Keramik dinding toko 8x8 petak dengan nat halus."""
    y, x = np.mgrid[0:1024, 0:1024] / 128.0
    r = npr.random((8, 8)).repeat(128, 0).repeat(128, 1)[..., None]
    c = np.full((1024, 1024, 3), 236.) * (.93 + .07 * r)
    n = (((x % 1) < .02) | ((x % 1) > .98) | ((y % 1) < .02) | ((y % 1) > .98))[..., None]
    c = np.where(n, 168., c) * (.985 + .03 * npr.random((1024, 1024, 1)))
    return Image.fromarray(c.clip(0, 255).astype("uint8"))


def susun():
    """Semua tekstur bangunan (4x4 @1024) menjadi satu Texture2DArray (urutan = LAPIS di scripts/gabung.gd)."""
    L = ["polos", "plester", "bata", "beton", "genteng", "genteng_tua", "seng", "papan", "papan_tua", "kayu", "ubin", "tanah", "batu", "kulit_kayu", "kulit_kelapa", "papan_nama",
         "papan_pantai", "rambu_pantai", "papan_kota", "rambu_kota", "paving", "kaca_gedung", "keramik", "samping",
         "papan_gunung", "rambu_gunung", "daun_teh", "kebun_petak"]
    im = Image.new("RGB", (4096, 7168), "white")
    im.paste(rambu(), (0, 0))      # lapisan 0: atlas rambu
    for i, n in enumerate(L[1:], 1):
        if n in PBR:
            src, _, mul, sat, _, _ = PBR[n]
            q = Image.open(f"{RAW}/{src}_d.jpg").convert("RGB")
            if q.width != q.height and n != "kulit_kelapa":
                q = q.crop((0, 0, min(q.size), min(q.size)))
            q = ImageEnhance.Color(q.resize((1024, 1024), Image.LANCZOS)).enhance(sat)
            q = Image.fromarray((np.asarray(q).astype(float) * np.array(mul)).clip(0, 255).astype("uint8"))
        elif n == "rambu_pantai":
            q = rambu(RAMBU_PANTAI)
        elif n == "rambu_kota":
            q = rambu(RAMBU_KOTA)
        elif n == "rambu_gunung":
            q = rambu(RAMBU_GUNUNG)
        elif n == "daun_teh":
            q = daun_teh()
        elif n == "kebun_petak":
            q = kebun_petak()
        elif n == "kaca_gedung":
            q = kaca_gedung()
        elif n == "samping":
            q = samping()
        elif n == "keramik":
            q = keramik()
        else:
            q = Image.open(f"{OUT}/{n}.png").convert("RGB").resize((1024, 1024), Image.LANCZOS)
        im.paste(q, (i % 4 * 1024, i // 4 * 1024))
    im.save(f"{OUT}/susun_d.jpg", quality=92)


def bambu():
    """Rumpun daun bambu: ranting halus melengkung, daun lancip menggantung."""
    S = 1024
    im = Image.new("RGBA", (S, S))
    d = ImageDraw.Draw(im)
    for r in range(30):
        x0, y0 = S * .5 + rnd.gauss(0, 40), S * .97
        a = math.radians(rnd.uniform(-72, 72))
        L = S * rnd.uniform(.5, .95)
        P = [(x0 + math.sin(a) * L * t, y0 - math.cos(a) * L * t + 210 * t * t * abs(math.sin(a))) for t in np.linspace(0, 1, 16)]
        d.line(P, fill=(118, 124, 60, 255), width=4)
        k = .55 + .5 * r / 30
        for q in P[4:]:
            for _ in range(5):
                b = math.radians(rnd.uniform(60, 300)) if rnd.random() < .8 else math.radians(rnd.uniform(-60, 60))
                h = rnd.uniform(60, 120)
                x1, y1 = q[0] + math.sin(b) * h, q[1] - math.cos(b) * h
                nx, ny = math.cos(b) * 7, math.sin(b) * 7
                mx, my = q[0] + (x1 - q[0]) * .4, q[1] + (y1 - q[1]) * .4
                g = k * rnd.uniform(.85, 1.15)
                d.polygon([q, (mx + nx, my + ny), (x1, y1), (mx - nx, my - ny)], fill=(int(112 * g), int(146 * g), int(54 * g), 255))
    m = np.asarray(im).copy()
    m[:10] = 0; m[:, :10] = 0; m[:, -10:] = 0
    return bleed(Image.fromarray(m, "RGBA").resize((512, 512), Image.LANCZOS))


def flora():
    """Atlas 4x4 @512 semua daun/rumput/kulit batang (satu bahan untuk seluruh tumbuhan). Urutan: UBIN di tools/tumbuhan.gd."""
    at = Image.new("RGBA", (2048, 2048), (70, 90, 40, 0))
    def t(i, im):
        at.paste(im.convert("RGBA").resize((512, 512), Image.LANCZOS) if im.size != (512, 512) else im.convert("RGBA"), (i % 4 * 512, i // 4 * 512))
    la = [sel(leaves("LeafSet024"), 3, 3, i, j) for i in range(3) for j in range(3)]
    lb = [sel(leaves("LeafSet022"), 3, 2, i, j) for i in (1, 2) for j in (0, 1)]
    def c(n, *a, **k):
        cluster("_" + n, *a, **k)
        im = Image.open(f"{OUT}/_{n}.png")
        im.load()
        os.remove(f"{OUT}/_{n}.png")
        return im
    t(0, c("a", la, 620, .080, .055, (.66, .84, .50)))
    t(1, c("b", lb, 520, .095, .050, (.58, .74, .50)))
    t(2, c("c", la, 420, .078, .050, (.78, .92, .55), fruit=11))
    t(3, bambu())
    frond(); banana()
    k = Image.new("RGBA", (512, 512))
    k.paste(Image.open(f"{OUT}/daun_kelapa.png").resize((256, 512)), (0, 0))
    k.paste(Image.open(f"{OUT}/daun_pisang.png").resize((256, 512)), (256, 0))
    t(4, k)
    os.remove(f"{OUT}/daun_kelapa.png"); os.remove(f"{OUT}/daun_pisang.png")
    for i, n, a, kw in ((5, "padi", (150, [(104, 146, 44), (124, 160, 52), (150, 168, 62)], .62, .06), {"grain": False}),
                        (6, "sayur", (60, [(78, 140, 48), (104, 164, 66), (60, 118, 44)], .3, .18), {"spread": .26}),
                        (7, "rumput", (170, [(104, 128, 58), (122, 138, 66), (92, 116, 50), (142, 142, 82)], .30, .09), {"spread": .46}),
                        (8, "bunga", (120, [(100, 128, 56), (118, 136, 64), (90, 114, 50)], .25, .10), {"spread": .44}),
                        (13, "padi_tua", (150, [(150, 150, 60), (176, 164, 74), (190, 170, 84)], .62, .08), {"grain": True})):
        tuft("_" + n, *a, S2=512, **kw)
        q = Image.open(f"{OUT}/_{n}.png"); q.load(); os.remove(f"{OUT}/_{n}.png")
        if n == "bunga":
            d = ImageDraw.Draw(q)
            for _ in range(26):
                x, y, r = rnd.uniform(40, 470), rnd.uniform(120, 400), rnd.uniform(5, 9)
                w = rnd.choice([(240, 236, 220), (236, 200, 60), (214, 120, 170)])
                d.ellipse((x - r, y - r, x + r, y + r), fill=w + (255,))
                d.ellipse((x - r * .4, y - r * .4, x + r * .4, y + r * .4), fill=(200, 140, 30, 255))
        t(i, q)
    for i, n in ((9, "kulit_kayu"), (10, "kulit_kelapa")):
        t(i, Image.open(f"{OUT}/{n}_d.jpg"))
    t(11, Image.new("RGBA", (512, 512), (255, 255, 255, 255)))
    sm = c("s", la, 520, .070, .070, (.62, .84, .46))
    t(12, sm)
    km = sm.copy()
    d = ImageDraw.Draw(km)
    for _ in range(70):
        x, y = rnd.gauss(256, 95), rnd.gauss(250, 90)
        if km.getpixel((int(min(511, max(0, x))), int(min(511, max(0, y)))))[3] > 200:
            r = rnd.uniform(6, 11)
            w = rnd.choice([(196, 40, 96), (214, 60, 120), (226, 90, 140)])
            for b in range(5):
                a = b * 1.257
                d.ellipse((x + math.cos(a) * r * .6 - r * .6, y + math.sin(a) * r * .6 - r * .6, x + math.cos(a) * r * .6 + r * .6, y + math.sin(a) * r * .6 + r * .6), fill=w + (255,))
    t(14, km)
    at.save(f"{OUT}/flora.png")


if sys.argv[3:] == ["jauh"]:      # setelah tools/bangun_pohon.gd: isi warna di luar daun
    q = Image.open(f"{OUT}/pohon_jauh.png").convert("RGBA")
    h = Image.new("RGBA", q.size)
    for i in range(8):
        h.paste(bleed(q.crop((i * 256, 0, i * 256 + 256, 512))), (i * 256, 0))
    h.save(f"{OUT}/pohon_jauh.png")
    sys.exit()
if sys.argv[3:4] == ["tambah_gunung"]:      # tambah baris ke-7 tanpa mengubah lapisan lama: argumen ke-4 = susun_d.jpg asal (24 lapisan)
    a = Image.open(sys.argv[4]).convert("RGB").crop((0, 0, 4096, 6144))
    h = Image.new("RGB", (4096, 7168))
    h.paste(a, (0, 0))
    atlas_papan("papan_gunung", PAPAN_GUNUNG)
    for i, q in enumerate((Image.open(f"{OUT}/papan_gunung.png").convert("RGB"), rambu(RAMBU_GUNUNG), daun_teh(), kebun_petak())):
        h.paste(q, (i * 1024, 6144))
        q.resize((512, 512)).save(f"/tmp/lapis{i}.png")
    os.remove(f"{OUT}/papan_gunung.png")
    h.save(f"{OUT}/susun_d.jpg", quality=93)
    sys.exit()
pbr()
noise_tex()
signs()
dash()
susun()
flora()
PAKAI = {"lukisan_bak", "pasir_d", "pasir_jalan_d", "paving_d", "aspal_d", "aspal_n", "batu_d", "beton_d", "beton_n", "beton_orm", "derau", "flora", "hutan_d", "panel", "pelat", "pohon_jauh", "rumput_d", "rumput_n", "susun_d", "tanah_d", "tanah_jalan_d", "tanah_jalan_n"}
for f in os.listdir(OUT):      # BUANG: bahan antara yang sudah masuk susun_d / flora, supaya paket kecil
    if f.split(".")[0] not in PAKAI:
        os.remove(f"{OUT}/{f}")
print("SELESAI", len(os.listdir(OUT)), sum(os.path.getsize(f"{OUT}/{f}") for f in os.listdir(OUT)) // 1024, "KB")
