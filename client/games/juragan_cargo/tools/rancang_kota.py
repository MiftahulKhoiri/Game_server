"""Rancangan peta Kota Harapan Jaya (fiktif) -> data/peta_kota.json. Pakai: python3 rancang_kota.py <folder game>
Jaringan: Jalan Raya (memutar) memotong Jalan Merdeka (memutar) di empat simpang berlampu; Jalan Tengah menyeberangi keduanya,
berawal di bundaran timur dan lewat di bawah jalan layang barat."""
import json
import math
import sys

Y = 5.0
A = sys.argv[1]


def lengkung(p, r, tutup, langkah=9.0):
    """Garis patah [x,z] -> titik rapat dengan sudut membulat."""
    o = []
    n = len(p)
    for i in range(n):
        if not tutup and i in (0, n - 1):
            o.append(tuple(map(float, p[i])))
            continue
        a, b, c = p[i - 1], p[i], p[(i + 1) % n]
        u = (a[0] - b[0], a[1] - b[1])
        v = (c[0] - b[0], c[1] - b[1])
        lu, lv = math.hypot(*u), math.hypot(*v)
        u, v = (u[0] / lu, u[1] / lu), (v[0] / lv, v[1] / lv)
        s = math.acos(max(-1, min(1, u[0] * v[0] + u[1] * v[1])))
        d = r / math.tan(s / 2)
        p0, p1 = (b[0] + u[0] * d, b[1] + u[1] * d), (b[0] + v[0] * d, b[1] + v[1] * d)
        bs = (u[0] + v[0], u[1] + v[1])
        lb = math.hypot(*bs)
        m = (b[0] + bs[0] / lb * r / math.sin(s / 2), b[1] + bs[1] / lb * r / math.sin(s / 2))
        a0, a1 = math.atan2(p0[1] - m[1], p0[0] - m[0]), math.atan2(p1[1] - m[1], p1[0] - m[0])
        da = (a1 - a0 + math.pi) % (2 * math.pi) - math.pi
        k = max(3, int(abs(da) * r / langkah))
        for j in range(k + 1):
            t = a0 + da * j / k
            o.append((m[0] + r * math.cos(t), m[1] + r * math.sin(t)))
    q = []
    for i in range(len(o) if tutup else len(o) - 1):      # isi ruas lurus
        a, b = o[i], o[(i + 1) % len(o)]
        l = math.hypot(b[0] - a[0], b[1] - a[1])
        k = max(1, round(l / langkah))
        q += [(a[0] + (b[0] - a[0]) * j / k, a[1] + (b[1] - a[1]) * j / k) for j in range(k)]
    if not tutup:
        q.append(o[-1])
    return q


def layang(x, z):
    """Jalan Raya naik di atas Jalan Tengah di sisi barat."""
    if abs(x + 250) > 1:
        return 0.0
    t = (abs(z) - 16) / 92
    return 6.3 * (1 if t <= 0 else (0 if t >= 1 else 1 - t * t * (3 - 2 * t)))


raya = lengkung([(250, 150), (250, -150), (-250, -150), (-250, 150)], 36, True)
raya = raya[raya.index(min(raya, key=lambda p: math.hypot(p[0] + 60, p[1] - 150))):] + raya[:raya.index(min(raya, key=lambda p: math.hypot(p[0] + 60, p[1] - 150)))]
merdeka = lengkung([(90, 250), (90, -250), (-90, -250), (-90, 250)], 30, True)
C = [
    {"id": "merdeka", "nama": "Jalan Merdeka", "tutup": True, "lebar": 10.4, "titik": merdeka},
    {"id": "tengah", "bundar_awal": True, "nama": "Jalan Tengah", "tembus": False, "lebar": 9.8, "titik": lengkung([(250, 0), (-356, 0), (-378, -110)], 24, False)},
    {"id": "griya", "nama": "Jalan Griya Asri", "lebar": 8.8, "titik": lengkung([(0, 250), (0, 318), (120, 326)], 20, False)},
    {"id": "kenanga", "nama": "Jalan Kenanga", "tembus": True, "lebar": 9.4, "titik": lengkung([(170, -150), (170, 0)], 20, False)},
    {"id": "melati", "nama": "Jalan Melati", "tembus": True, "lebar": 9.4, "titik": lengkung([(-170, 150), (-170, 0)], 20, False)},
]
for c in C:
    c["aspal"] = True
    c["titik"] = [[round(x, 2), round(z, 2), Y] for x, z in c["titik"]]


def T(id, nama, npc_nama, npc, jenis, bangunan, jalan, di, papan=-1, uk=None, **k):
    d = {"id": id, "nama": nama, "npc_nama": npc_nama, "npc": npc, "jenis": jenis, "bangunan": bangunan, "jalan": jalan, "di": di}
    if papan >= 0:
        d["papan"] = papan
    if uk:
        d["uk"] = uk
    d.update(k)
    return d


tempat = [
    T("garasi", "Garasi Juragan Cargo", "Mang Ujang", "", "garasi", "garasi", 0, [-20, 172], 14),
    T("pom", "Pom Juragan Kota", "Mbak Rini", "petugas", "pom", "pom", 0, [276, 88], 11, [36, 26]),
    T("pasar_induk", "Pasar Induk Sumber Pangan", "Bu Haji Rohmah", "bu_pasar", "pasar_induk", "pasar_induk", 0, [0, -176], 0, [58, 38]),
    T("swalayan", "Swalayan Serba Ada", "Mbak Dewi", "ibu", "swalayan", "swalayan", 0, [36, 130], 1, [32, 26]),
    T("elektronik", "Toko Elektronik Cahaya", "Koh Afung", "bapak_c", "toko_elektronik", "toko_elektronik", 2, [34, 18], 2, [26, 24]),
    T("mebel", "Mebel Jati Makmur", "Pak Broto", "tukang_b", "toko_mebel", "mebel", 0, [-200, 176], 3, [34, 28]),
    T("kantor_paket", "Kantor Paket Kilat", "Mas Bayu", "pemuda", "kantor_paket", "kantor_paket", 1, [-114, 82], 4, [30, 26]),
    T("pabrik_minuman", "Pabrik Minuman Sari Segar", "Pak Gunawan", "mandor", "pabrik_minuman", "pabrik", 2, [-404, -82], 5, [46, 38]),
    T("gudang_kota", "Gudang Kota Sentosa", "Pak Somad", "penjaga", "gudang", "gudang_kota", 2, [-316, 26], 6, [44, 36]),
    T("bangunan_kota", "Toko Bangunan Jaya Kota", "Pak Rudi", "bapak", "toko_bangunan", "toko", 0, [-176, -174], 7, None, warna="c9ccd2"),
    T("rm_kota", "Rumah Makan Selera Kota", "Uda Zul", "bapak_b", "rumah_makan", "rm_kota", 0, [206, 128], 8, [28, 24]),
    T("sekolah_kota", "Sekolah Tunas Kota", "Bu Guru Lina", "ibu_b", "sekolah", "sekolah_kota", 1, [-118, -200], 9, [48, 34]),
    T("terminal_sayur", "Terminal Sayur Lestari", "Pak Tarno", "petani", "terminal_sayur", "terminal_sayur", 0, [276, -84], -1, [38, 30]),
    T("proyek_ruko", "Proyek Ruko Baru", "Mandor Hadi", "mandor_b", "rumah_dibangun", "proyek", 0, [206, -174], 12),
    T("apotek", "Apotek Sehat Selalu", "Bu Apoteker Sinta", "ibu", "apotek", "apotek", 1, [114, -76], 15, [26, 24]),
    T("kelontong_kota", "Toko Kelontong Pak Eko", "Pak Eko", "bapak_b", "toko_kelontong", "toko", 5, [-190, 76], -1, None, warna="f0d9a0"),
    T("rumah_griya1", "Rumah Keluarga Wijaya", "Bu Wijaya", "ibu_b", "rumah_warga", "rumah_kota", 3, [-19, 292], -1, None, warna="d8e4e8"),
    T("rumah_griya2", "Rumah Kakek Surya", "Kakek Surya", "bapak", "rumah_warga", "rumah_kota", 3, [84, 344], -1, None, warna="f0e0c0"),
    T("rusun", "Rumah Susun Harapan", "Pak RT Dodi", "bapak_c", "rumah_warga", "rusun", 1, [114, 202], -1, [40, 28]),
]
umum = [
    T("taman", "Taman Merdeka", "", "", "taman", "", 2, [30, -66], 13, [104, 118]),
    T("masjid", "Masjid Raya An Nur", "", "", "masjid", "masjid_raya", 2, [-52, -36], -1, [46, 58]),
]
gedung = [      # gedung tinggi pengisi [jalan, di, model, lapak]
    [0, [-122, -174], "kantor_kaca", [26, 24]], [0, [132, -174], "hotel", [28, 24]], [1, [114, -204], "kantor_kaca", [26, 24]], [0, [118, 126], "hotel", [28, 24]],
    [2, [-126, 20], "kantor_kaca", [26, 24]], [1, [66, 60], "bank", [26, 24]], [2, [206, 20], "bank", [26, 24]], [1, [-66, -204], "bank", [26, 22]], [0, [-60, 128], "kantor_kaca", [26, 22]], [0, [66, 174], "bank", [26, 24]],
]
S = [      # simpang: x, z, jalan a, jalan b, lampu, bundaran
    [90, 150, 0, 1, 1, 0], [90, -150, 0, 1, 1, 0], [-90, -150, 0, 1, 1, 0], [-90, 150, 0, 1, 1, 0], [90, 0, 1, 2, 1, 0], [-90, 0, 1, 2, 1, 0], [250, 0, 0, 2, 0, 1],
    [0, 250, 1, 3, 0, 0], [170, -150, 0, 4, 0, 0], [170, 0, 2, 4, 0, 0], [-170, 150, 0, 5, 0, 0], [-170, 0, 2, 5, 0, 0]]
P = {
    "id": "kota", "isi": "isi_kota", "papan_bahan": "papan_kota", "rambu_bahan": "rambu_kota", "nama_utama": "Jalan Raya",
    "batas": [-470, -372, 400, 400], "lebar_jalan": 10.4, "lebar_cabang": 9.4, "trotoar": 2.6,
    "tanah": "paving_d", "rona": {"rona_rumput": [.92, .96, .90], "rona_tanah": [.95, .95, .95]}, "gelombang": 1.2, "bukit_tepi": .35, "gunung": .45,
    "wajah": {"atas": [1.05, .98, .95], "kaki": [1.05, 1.0, .95], "surya": [1.0, .98, .94], "kabut": 1.5, "malam": .80, "awan": .50},
    "titik": [[round(x, 2), round(z, 2), round(Y + layang(x, z), 2), "aspal"] for x, z in raya],
    "layang": {"x": -250, "z": 0, "setengah": 112, "datar": 17},
    "cabang": C, "simpang": S, "tempat": tempat, "umum": umum, "gedung": gedung,
    "awal": {"tempat": "garasi"}, "air": {"tinggi": -60.0, "lebar": 1.0},
    "mundur": {"pasar_induk": 5.0, "swalayan": 5.5, "toko_elektronik": 5.0, "mebel": 6.5, "kantor_paket": 6.0, "pabrik": 7.0, "gudang_kota": 9.0, "rm_kota": 5.5, "sekolah_kota": 9.5, "terminal_sayur": 6.0, "apotek": 5.0,
               "rusun": 7.0, "masjid_raya": 6.0, "rumah_kota": 6.0, "kantor_kaca": 3.5, "hotel": 3.5, "bank": 3.5},
    "kavling": [10.0, 15.0], "langkah_rumah": 2,
    "rumah": ["ruko_a", "ruko_b", "ruko_c", "ruko_a", "ruko_d", "ruko_b", "ruko_e"],
    "rumah_jalan": {"3": ["rumah_kota", "rumah_kota2", "rumah_kota"]}, "kavling_jalan": {"3": [15.0, 16.0]},
    "warna_rumah": ["e8dcc0", "d8b8a0", "b8d0c8", "e8e4d8", "c8c0d8", "e0c890", "c0d0e0", "d8a890", "d8e0b8", "f0e8d8"],
    "orang": [["pasar_induk", -9, 1.6, "ibu", 2.8], ["pasar_induk", -4, 1.0, "bapak", 3.4], ["pasar_induk", 9, 1.4, "nenek", 3.0], ["pasar_induk", 14, 2.0, "pemuda", 1.2], ["pasar_induk", 2, 1.8, "ibu_b", 3.1], ["pasar_induk", 19, 2.6, "tukang", 2.0],
              ["swalayan", -6, 2.5, "ibu", .6], ["swalayan", -4.6, 3.2, "anak_a", 2.4], ["kantor_paket", -6, 2.0, "pemuda", 1.0], ["rm_kota", -5, 2.6, "bapak_c", .8], ["rm_kota", -3.6, 2.2, "ibu_b", 4.0], ["sekolah_kota", -8, 4, "anak_c", .4],
              ["sekolah_kota", -6.4, 5, "anak_a", 3.6], ["sekolah_kota", -9.4, 5.6, "anak_b", 5.0], ["elektronik", -5.5, 2.4, "bapak_b", 1.0], ["terminal_sayur", -7, 2, "tukang_b", 1.8], ["apotek", -5, 2.6, "nenek", .6]],
    "taman_orang": 1, "campur": ["hatch", "sepedamotor", "minibus", "sepedamotor", "truk", "sepedamotor", "hatch", "sepedamotor"],
    "petak": {"besar": 93.0, "rumah": 54.0, "rumahj": 54.0, "kecil": 72.0, "dekat": 60.0},
    "pejalan_lain": [[1, 120.0], [2, 60.0], [1, 420.0], [2, 330.0], [4, 60.0], [1, 760.0], [5, 80.0], [1, 1010.0], [2, 200.0], [3, 70.0]],
    "pejalan": [70.0, 150.0, 330.0, 560.0, 900.0, 1130.0, 1330.0], "ayam": ["kelontong_kota"], "kucing": ["pasar_induk", "rumah_griya2"], "unggas": "burung",
}
baris = ",\n".join('\t"%s": %s' % (k, json.dumps(v, ensure_ascii=False)) for k, v in P.items())
open(A + "/data/peta_kota.json", "w").write("{\n" + baris + "\n}\n")
print("titik raya", len(raya), "merdeka", len(merdeka))
