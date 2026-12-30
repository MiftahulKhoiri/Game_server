"""Rancangan peta Pegunungan & Kebun Sayur (fiktif) -> data/peta_gunung.json. Pakai: python3 rancang_gunung.py <folder game> [gambar.png]
Jalan memutar: kota kecil di lembah selatan, tanjakan berkelok timur, dataran puncak kebun teh, jembatan baja di atas jurang air
terjun, lalu turunan berkelok barat. Memeriksa kemiringan, jari-jari tikungan, dan jarak antarjalan."""
import json
import math
import sys

A = sys.argv[1]
T = [      # x, z, tinggi
    [-210, 270, 14], [-90, 292, 13.5], [40, 284, 13.5], [160, 292, 14], [276, 262, 17], [352, 184, 25], [322, 92, 34], [222, 70, 43], [122, 84, 50], [92, 10, 57], [190, -26, 64], [306, -30, 72],
    [374, -98, 80], [310, -170, 86], [215, -207, 90], [120, -196, 91], [20, -228, 90], [-90, -262, 88], [-200, -238, 83], [-305, -264, 78], [-378, -190, 70], [-322, -104, 61], [-214, -98, 52], [-146, -30, 44],
    [-222, 32, 36], [-332, 40, 29], [-388, 132, 22], [-318, 224, 17]]
CB = [
    ["kampung", "Kampung Cemara", .55, [[-150, 246, 14.6], [-142, 206, 17], [-112, 178, 19], [-70, 164, 20], [-32, 166, 20]]],
    ["kebun", "Kebun Sayur", 3.35, [[198, 250, 16.5], [188, 214, 20], [160, 188, 23], [120, 176, 25], [86, 170, 25]]],
    ["teh", "Kebun Teh", 13.6, [[238, -166, 86], [208, -138, 81.5], [162, -126, 78], [112, -128, 76.5]]],
    ["ternak", "Lembah Ternak", 18.5, [[-246, -216, 78], [-226, -186, 75], [-186, -174, 72], [-136, -176, 71]]],
    ["villa", "Bukit Awan", 24.45, [[-272, 68, 31], [-262, 104, 28], [-232, 130, 26], [-192, 136, 25]]],
]


def catmull(p0, p1, p2, p3, t):
    return tuple(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3) for a, b, c, d in zip(p0, p1, p2, p3))


def jalur(tutup, kp):
    o = []
    n = len(kp)
    for i in range(n if tutup else n - 1):
        q = [kp[(i + k) % n] if tutup else (kp[i + k] if 0 <= i + k < n else [2 * kp[max(0, min(n - 1, i + k + (1 if k < 0 else -1)))][e] - kp[max(0, min(n - 1, i + k + (2 if k < 0 else -2)))][e] for e in range(3)]) for k in (-1, 0, 1, 2)]
        for j in range(20):
            x, z, _ = catmull(*q, j / 20)
            o.append((x, z, q[1][2] + (q[2][2] - q[1][2]) * j / 20))
    if not tutup:
        o.append(tuple(kp[-1]))
    return o


utama = jalur(True, T)
cab = []
for c in CB:
    i = int(c[2])
    f = c[2] - i
    a = utama[i * 20 + round(f * 20)]
    cab.append(jalur(False, [list(a)] + c[3]))


def periksa(nama, p, tutup):
    n = len(p)
    r, g = 1e9, 0
    L = 0
    for i in range(n if tutup else n - 1):
        a, b = p[i], p[(i + 1) % n]
        L += math.hypot(b[0] - a[0], b[1] - a[1])
    for i in range(0 if tutup else 2, n if tutup else n - 2):
        a, b, c = p[(i - 2) % n], p[i], p[(i + 2) % n]
        u, v = (b[0] - a[0], b[1] - a[1]), (c[0] - b[0], c[1] - b[1])
        lu, lv = math.hypot(*u), math.hypot(*v)
        s = abs(u[0] * v[1] - u[1] * v[0]) / (lu * lv)
        th = math.atan2(s, (u[0] * v[0] + u[1] * v[1]) / (lu * lv))
        rr = (lu + lv) / 2 / max(th, 1e-4)
        if rr < r:
            r, di = rr, (round(b[0]), round(b[1]))
        g = max(g, abs(c[2] - a[2]) / (lu + lv))
    print("%-8s %5.0f m  jari-jari min %4.1f di %s  tanjakan maks %.1f%%" % (nama, L, r, di, g * 100))


periksa("utama", utama, True)
for c, p in zip(CB, cab):
    periksa(c[0], p, False)


def T_(id, nama, npc_nama, npc, jenis, bangunan, jalan, di, papan=-1, uk=None, **k):
    d = {"id": id, "nama": nama, "npc_nama": npc_nama, "npc": npc, "jenis": jenis, "bangunan": bangunan, "jalan": jalan, "di": di}
    if papan >= 0:
        d["papan"] = papan
    if uk:
        d["uk"] = uk
    d.update(k)
    return d


tempat = [
    T_("garasi", "Garasi Juragan Cargo", "Mang Ujang", "", "garasi", "garasi", 0, [-160, 306], 14),
    T_("pom", "Pom Juragan Pegunungan", "Teh Neneng", "petugas", "pom", "pom", 0, [226, 304], 15, [36, 26]),
    T_("terminal", "Terminal Sayur Puncak Sari", "Pak Dadang", "mandor", "terminal_sayur", "terminal_sayur", 0, [106, 316], 0, [42, 30]),
    T_("pasar", "Pasar Kabut Pagi", "Bu Euis", "bu_pasar", "pasar", "pasar", 0, [-32, 318], 1, [40, 32]),
    T_("koperasi", "Koperasi Susu Lembah Hijau", "Bu Yanti", "ibu", "koperasi", "koperasi", 0, [-72, 262], 2, [32, 26]),
    T_("bangunan", "Toko Bangunan Lereng Kokoh", "Pak Asep", "bapak_c", "toko_bangunan", "toko", 0, [122, 262], 3, None, warna="c9d2cc"),
    T_("kios_tani", "Kios Tani Subur Makmur", "Mas Fajar", "pemuda", "kios_tani", "kios_tani", 0, [326, 244], 4, [30, 26]),
    T_("gudang", "Gudang Sejuk Cemara", "Pak Oman", "penjaga", "gudang", "gudang", 0, [-284, 276], 5, [38, 32]),
    T_("toko_sayur", "Toko Sayur Bu Lina", "Bu Lina", "bu_sayur", "toko_sayur", "toko", 0, [-14, 258], 6, [26, 24], warna="d8e4c0"),
    T_("kebun_kol", "Kebun Kol Pak Engkos", "Pak Engkos", "petani", "kebun_sayur", "pondok", 2, [128, 200], 7, [34, 26]),
    T_("kebun_kentang", "Kebun Kentang Bu Imas", "Bu Imas", "ibu_b", "kebun_sayur", "pondok", 5, [-246, 104], 8, [32, 26]),
    T_("kebun_teh", "Kebun Teh Embun Pagi", "Pak Wahyu", "petani_b", "kebun_teh", "saung_teh", 3, [170, -104], 9, [34, 26]),
    T_("pabrik_teh", "Pabrik Teh Embun Pagi", "Bu Ratih", "ibu", "pabrik_teh", "pabrik_teh", 0, [138, -226], 10, [48, 36]),
    T_("peternakan", "Peternakan Sapi Perah Lembah Hijau", "Pak Harun", "tukang", "peternakan", "kandang_perah", 4, [-186, -200], 11, [42, 32]),
    T_("warung_kabut", "Warung Negeri Awan", "Mak Icih", "nenek", "toko_kelontong", "warung", 0, [-104, -288], 12),
    T_("saung", "Saung Makan Tepi Tebing", "Kang Deden", "bapak", "rumah_makan", "saung_makan", 0, [396, -92], 13, [34, 28]),
    T_("proyek_villa", "Proyek Vila Bukit Awan", "Mandor Ucup", "mandor_b", "rumah_dibangun", "proyek", 5, [-214, 158], 212),
    T_("rumah_ijah", "Rumah Nenek Ijah", "Nenek Ijah", "nenek", "rumah_warga", "rumah_gunung", 1, [-116, 204], -1, [26, 22], warna="e8d2b0"),
]
umum = [
    T_("sekolah", "SD Negeri Cemara", "", "", "sekolah", "sekolah", 1, [-176, 216], -1, [36, 26]),
    T_("masjid", "Masjid Al Hikmah", "", "", "masjid", "masjid", 1, [-74, 190], -1, [30, 26]),
    T_("lapangan", "Lapangan Cemara", "", "", "lapangan", "", 1, [-68, 138], -1, [44, 27]),
    T_("kandang", "Kandang Lembah Hijau", "", "", "kandang", "kandang", 4, [-152, -148], -1, [24, 18]),
]
KB = [      # kebun: pusat tepi atas [x, z], arah turun (derajat, 0 = +X, 90 = +Z), lebar, banyak teras, lebar teras, jenis
    {"di": [262, 100], "arah": 102, "lebar": 78, "jumlah": 13, "langkah": 5.4, "jenis": "kol"},
    {"di": [160, 98], "arah": 92, "lebar": 104, "jumlah": 11, "langkah": 5.2, "jenis": "wortel"},
    {"di": [246, 206], "arah": 112, "lebar": 60, "jumlah": 7, "langkah": 5.2, "jenis": "selada"},
    {"di": [-316, 56], "arah": 82, "lebar": 58, "jumlah": 10, "langkah": 5.6, "jenis": "kentang"},
    {"di": [-108, -4], "arah": 92, "lebar": 60, "jumlah": 13, "langkah": 5.8, "jenis": "kol"},
    {"di": [-258, -82], "arah": 88, "lebar": 98, "jumlah": 16, "langkah": 5.6, "jenis": "wortel"},
    {"di": [-44, 30], "arah": 84, "lebar": 54, "jumlah": 11, "langkah": 5.8, "jenis": "selada"},
    {"di": [236, -10], "arah": 92, "lebar": 134, "jumlah": 11, "langkah": 5.0, "jenis": "kentang"},
    {"di": [-352, 150], "arah": 20, "lebar": 74, "jumlah": 9, "langkah": 5.4, "jenis": "selada"},
    {"di": [92, 40], "arah": 160, "lebar": 60, "jumlah": 6, "langkah": 5.4, "jenis": "kol"},
]
TEH = [      # kebun teh: baris perdu mengikuti lereng [pusat atas, arah turun, lebar, panjang]
    {"di": [240, -116], "arah": 92, "lebar": 160, "panjang": 74}, {"di": [118, -112], "arah": 96, "lebar": 84, "panjang": 88}, {"di": [262, -224], "arah": -84, "lebar": 150, "panjang": 104},
    {"di": [150, -180], "arah": 88, "lebar": 130, "panjang": 42}, {"di": [312, -150], "arah": 122, "lebar": 80, "panjang": 40}, {"di": [-66, -240], "arah": 92, "lebar": 84, "panjang": 98},
    {"di": [-18, -282], "arah": -90, "lebar": 60, "panjang": 70}, {"di": [-196, -262], "arah": -90, "lebar": 130, "panjang": 64}, {"di": [-300, -186], "arah": 56, "lebar": 74, "panjang": 62}, {"di": [76, -232], "arah": -80, "lebar": 60, "panjang": 70},
]
P = {
    "id": "gunung", "isi": "isi_gunung", "papan_bahan": "papan_gunung", "rambu_bahan": "rambu_gunung",
    "batas": [-520, -430, 520, 420], "lebar_jalan": 9.4, "lebar_cabang": 7.4,
    "tanah": "tanah_d", "rona": {"rona_rumput": [.86, 1.02, .82], "rona_tanah": [.74, .68, .62]}, "gelombang": 12.0, "pagar_turun": 1.2, "bukit_tepi": 1.5, "gunung": 1.9,
    "titik": [t + ["aspal"] for t in T],
    "cabang": [{"id": c[0], "nama": c[1], "t": c[2], "papan": i * 2, "titik": c[3]} for i, c in enumerate(CB)],
    "wajah": {"atas": [.92, 1.0, 1.10], "kaki": [1.02, 1.04, 1.06], "surya": [1.0, .98, .95], "kabut": 1.0, "awan": .56, "kabut_pagi": 1.0},
    "air": {"tinggi": -80.0, "lebar": 1.0},
    "jembatan": {"t": 15.98, "panjang": 74}, "jembatan_lain": [{"t": 2.04, "panjang": 30}],
    "jurang": [[34, -430, 114, 5], [28, -350, 108, 5], [24, -308, 103, 5.5], [22, -292, 68, 9], [18, -262, 63, 7.5], [12, -224, 59, 7], [-2, -150, 52, 6.5], [-10, -70, 42, 6.5], [4, 10, 32, 6.5], [18, 90, 22, 6.5], [30, 170, 14, 6.5], [36, 240, 9.5, 6.5], [40, 286, 7.8, 7.5], [50, 350, 6, 8], [60, 430, 4, 9]],
    "kebun": KB, "teh": [t for t in TEH if t["lebar"]],
    "tempat": tempat, "umum": umum, "awal": {"tempat": "garasi"},
    "mundur": {"terminal_sayur": 6.0, "koperasi": 5.5, "kios_tani": 5.0, "pabrik_teh": 7.5, "kandang_perah": 7.0, "saung_makan": 6.0, "saung_teh": 7.0, "rumah_gunung": 5.0},
    "kavling": [15.0, 16.0], "rumah": ["rumah_gunung", "rumah_d", "rumah_gunung", "rumah_c", "rumah_gunung", "rumah_b"],
    "warna_rumah": ["e8dcc0", "c8d8c8", "e0b8a0", "d8e0e8", "e8e0b8", "b8ccd8", "d8c0b0", "f0e8d8", "c0d0b0", "e0c8a8"],
    "rumah_hias": [[1.5, -1], [4.55, -1], [5.4, 1], [7.4, 1], [9.6, 1], [12.4, -1], [16.9, 1], [19.4, -1], [21.5, 1], [23.2, -1], [25.5, 1], [26.4, -1]],
    "kampung": [[0, 4.3], [26.0, 99]], "cabang_rumah": [1, 5], "lampu_t": [[0, 4.6], [25.6, 99]], "listrik_t": [[0, 5.4], [24.6, 99]],
    "keping_jalan": 135, "keping_medan": 54,      # lembah terbuka: potongan lebih besar supaya hemat panggilan gambar
    "petak": {"dekat": 54.0, "besar": 78.0, "kecil": 62.0},
    "orang": [["pasar", -7, 1.0, "ibu", 2.8], ["pasar", -3, .4, "bapak", 3.4], ["pasar", 8, .6, "nenek", 3.0], ["pasar", 10.5, 1.4, "pemuda", 1.2], ["pasar", .5, 1.2, "ibu_b", 3.1], ["terminal", -8, 7.4, "tukang_b", 1.8], ["terminal", -3, 7.0, "petani", 2.6],
              ["terminal", 9, 7.6, "bapak_b", .8], ["toko_sayur", -6.5, 2.0, "ibu", .9], ["koperasi", -6, 2.0, "anak_b", .4], ["saung", -5, 3.0, "ibu_b", 1.0], ["saung", -3.4, 3.4, "anak_a", 4.0], ["pabrik_teh", -9, 4.0, "tukang", 1.0],
              ["kebun_teh", -7, 1.0, "bu_sayur", 2.2], ["kebun_teh", -9, -1.0, "ibu", 5.0], ["warung_kabut", -4, 1.5, "tukang_b", 2.4], ["kios_tani", -5, 2.4, "petani_b", 1.0]],
    "pejalan": [120.0, 260.0, 330.0, 60.0, 460.0, 200.0, 420.0], "ayam": ["rumah_ijah", "kebun_kol", "kebun_kentang", "warung_kabut"], "kucing": ["saung", "pasar"], "unggas": "burung",
    "rambu_awas": [[14, 6.6], [14, 19.5], [15, .92], [15, 14.6], [15, 17.5]], "lintas": [19.5, 6.6],
    "gembala": [[-120, -138, 22, "sapi"], [-84, -168, 20, "sapi"], [-250, -140, 18, "kambing"], [80, 122, 14, "kambing"], [-180, 80, 16, "kambing"], [318, 20, 16, "kambing"]],
}
baris = ",\n".join('\t"%s": %s' % (k, json.dumps(v, ensure_ascii=False)) for k, v in P.items())
open(A + "/data/peta_gunung.json", "w").write("{\n" + baris + "\n}\n")
if len(sys.argv) > 2:
    from PIL import Image, ImageDraw
    S = 1.3
    im = Image.new("RGB", (int(1040 * S), int(850 * S)), (60, 100, 60))
    d = ImageDraw.Draw(im)
    f = lambda x, z: ((x + 520) * S, (z + 430) * S)
    for k in KB:
        a = math.radians(k["arah"])
        V, U = (math.cos(a), math.sin(a)), (-math.sin(a), math.cos(a))
        w, l = k["lebar"] / 2, k["jumlah"] * k["langkah"]
        d.polygon([f(k["di"][0] + U[0] * s * w + V[0] * t, k["di"][1] + U[1] * s * w + V[1] * t) for s, t in ((-1, 0), (1, 0), (1, l), (-1, l))], fill=(150, 200, 90))
    for k in P["teh"]:
        a = math.radians(k["arah"])
        V, U = (math.cos(a), math.sin(a)), (-math.sin(a), math.cos(a))
        w, l = k["lebar"] / 2, k["panjang"]
        d.polygon([f(k["di"][0] + U[0] * s * w + V[0] * t, k["di"][1] + U[1] * s * w + V[1] * t) for s, t in ((-1, 0), (1, 0), (1, l), (-1, l))], fill=(30, 130, 60))
    d.line([f(q[0], q[1]) for q in P["jurang"]], fill=(80, 140, 220), width=8)
    d.line([f(q[0], q[1]) for q in utama + utama[:1]], fill=(230, 230, 230), width=int(9.4 * S))
    for p in cab:
        d.line([f(q[0], q[1]) for q in p], fill=(200, 160, 110), width=int(7.4 * S))
    for i, t in enumerate(T):
        d.text(f(t[0], t[1]), "%d:%g" % (i, t[2]), fill=(255, 40, 40))
    for t in tempat + umum:
        x, z = f(*t["di"])
        d.ellipse((x - 4, z - 4, x + 4, z + 4), fill=(255, 200, 0))
        d.text((x + 5, z - 5), t["id"], fill=(255, 255, 0))
    im.save(sys.argv[2])
