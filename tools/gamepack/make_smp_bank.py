#!/usr/bin/env python3
"""Perakit bank soal "Petualangan Hidup SMP" (kelas 7–9). Deterministik: masukan sama -> berkas sama.

Menggabung tools/gamepack/smp_bank/<mapel>.py (cara menulis: lihat smp_bank/_alat.py) menjadi
client/games/education_smp/data/bank_smp.json dan materi_smp.json, serta keputusan.json bila
smp_bank/keputusan.py ada (variabel ITEMS). Berkas TIDAK ditulis bila ada satu pun galat.
Modul boleh mengekspor M (Mapel) atau TOPICS + LESSONS + QUESTIONS.

    python3 tools/gamepack/make_smp_bank.py                 # semua mapel yang ada
    python3 tools/gamepack/make_smp_bank.py --mapel ips     # periksa satu mapel saja, tidak menulis
    python3 tools/gamepack/make_smp_bank.py --cek           # periksa semua, tidak menulis
    python3 tools/gamepack/make_smp_bank.py --longgar       # jumlah soal/ragam kurang hanya peringatan (draf)
"""
import argparse
import ast
import hashlib
import importlib
import json
import math
import os
import re
import sys
from collections import Counter

DIR = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, DIR)
OUT = os.path.join(DIR, "..", "..", "client", "games", "education_smp", "data")

# Kontrak 1 (docs/SMP_PETUALANGAN_HIDUP.md)
KONTRAK = {
    "matematika": {7: "bilangan_bulat bilangan_rasional rasio aljabar kesebangunan data_diagram",
                   8: "bilangan_berpangkat pythagoras plsv relasi_fungsi garis_lurus statistika",
                   9: "spldv bangun_ruang transformasi peluang"},
    "ipa": {7: "metode_ilmiah zat suhu_kalor gerak_gaya klasifikasi ekologi tata_surya",
            8: "sel tubuh_manusia usaha_energi gelombang_cahaya unsur_campuran struktur_bumi",
            9: "tumbuh_kembang koordinasi tekanan listrik_magnet reaksi_kimia pewarisan_sifat isu_lingkungan"},
    "ips": {7: "sosialisasi peta_ruang kegiatan_ekonomi keberagaman",
            8: "geografi_indonesia kolonialisme kebangsaan perdagangan",
            9: "perubahan_sosial globalisasi ekonomi_kreatif kemerdekaan"},
    "bahasa": {7: "teks_deskripsi cerita_fantasi teks_prosedur berita surat",
               8: "teks_lho iklan_poster artikel_ilmiah puisi ulasan",
               9: "teks_diskusi pidato cerpen teks_eksplanasi"},
    "inggris": {7: "introductions daily_routine places food_recipe",
                8: "past_events comparing invitations asking_help",
                9: "procedures_en narrative report_en advertisement_en"},
    "informatika": {7: "berpikir_komputasional perangkat algoritma_dasar",
                    8: "data_spreadsheet jaringan_internet algoritma_blok",
                    9: "keamanan_digital analisis_data dampak_ti"},
    "pancasila": {7: "sejarah_pancasila norma_aturan bhinneka",
                  8: "kedudukan_pancasila uud_negara gotong_royong",
                  9: "pancasila_kehidupan hak_kewajiban bela_negara"},
}
KELAS = {t: (m, g) for m, d in KONTRAK.items() for g, s in d.items() for t in s.split()}
MIN_SOAL = {"matematika": 30}
MIN_SOAL_UMUM = 24
MIN_TIPE = 5          # ragam tipe per topik
MIN_STIMULUS = 0.30   # bagian soal bernalar per topik
MAKS_TERPANJANG = 0.33  # bagian soal mc per mapel yang jawaban benarnya opsi terpanjang

TYPE_NAMES = {"mc": "Pilihan ganda", "tf": "Benar atau salah", "fill": "Lengkapi yang rumpang",
              "match": "Pasangkan", "classify": "Kelompokkan", "order_words": "Susun urutan",
              "sort_numbers": "Urutkan bilangan", "angka": "Isian angka"}

REGIONS = [
    {"id": "matematika", "name": "Matematika", "subject": "Matematika", "color": "#3f7fd8",
     "npc": "Bu Ratna", "npc_color": "#f0b429", "intro": "Angka bukan untuk ditakuti. Ia cara tercepat memeriksa apakah sebuah keputusan masuk akal."},
    {"id": "ipa", "name": "IPA", "subject": "Ilmu Pengetahuan Alam", "color": "#2fb3a6",
     "npc": "Pak Seno", "npc_color": "#8a6bd8", "intro": "Amati, tanya, uji. Desa, laut, dan kota ini adalah laboratorium kita."},
    {"id": "ips", "name": "IPS", "subject": "Ilmu Pengetahuan Sosial", "color": "#e0813d",
     "npc": "Bu Wening", "npc_color": "#3b5b9a", "intro": "Setiap tempat punya cerita: siapa yang tinggal, apa yang ditukar, dan mengapa semuanya berubah."},
    {"id": "bahasa", "name": "Bahasa Indonesia", "subject": "Bahasa Indonesia", "color": "#3fae63",
     "npc": "Kak Laras", "npc_color": "#c98a4b", "intro": "Kata yang tepat bisa mendamaikan orang, dan kata yang ceroboh bisa sebaliknya."},
    {"id": "inggris", "name": "Bahasa Inggris", "subject": "Bahasa Inggris", "color": "#c25b9c",
     "npc": "Miss Dian", "npc_color": "#5b6fc2", "intro": "Hi there! A little English every day opens a lot of doors."},
    {"id": "informatika", "name": "Informatika", "subject": "Informatika", "color": "#5b6fc2",
     "npc": "Mas Galih", "npc_color": "#2fb3a6", "intro": "Komputer hanya patuh. Yang pintar memecahkan masalahnya tetap kamu."},
    {"id": "pancasila", "name": "Pendidikan Pancasila", "subject": "Pendidikan Pancasila", "color": "#c0392b",
     "npc": "Pak Rahmat", "npc_color": "#c0392b", "intro": "Hidup bersama butuh kesepakatan. Ayo lihat bagaimana kesepakatan itu dijalankan."},
]
BADGES = [
    {"id": "langkah_pertama", "name": "Langkah Pertama", "desc": "Menjawab soal pertama."},
    {"id": "rajin_10", "name": "Mulai Panas", "desc": "Menjawab 10 soal dengan benar."},
    {"id": "pintar_50", "name": "Andalan Kelas", "desc": "Menjawab 50 soal dengan benar."},
    {"id": "jagoan_100", "name": "Seratus Jejak", "desc": "Menjawab 100 soal dengan benar."},
    {"id": "beruntun_5", "name": "Lima Beruntun", "desc": "Menjawab 5 soal benar berturut-turut."},
    {"id": "tujuh_mapel", "name": "Serba Ingin Tahu", "desc": "Berlatih di ketujuh mata pelajaran."},
    {"id": "ujian_lulus", "name": "Lulus Ujian", "desc": "Lulus ujian sebuah mata pelajaran."},
    {"id": "tak_menyerah", "name": "Pantang Menyerah", "desc": "Mencoba lagi setelah jawaban belum tepat."},
    {"id": "kuis_100", "name": "Tanpa Cela", "desc": "Mendapat nilai 100 dalam satu ujian."},
]
SHOP = []  # barang toko dikelola data/toko.json (milik INTI)

# ---------------------------------------------------------------- hitung ulang
_FUNGSI = {"sqrt": math.sqrt, "abs": abs, "min": min, "max": max, "sum": sum, "len": len, "round": round,
           "sorted": sorted, "gcd": math.gcd, "lcm": math.lcm, "pi": math.pi, "int": int, "range": range}
_NODE = (ast.Expression, ast.BinOp, ast.UnaryOp, ast.operator, ast.unaryop, ast.Constant, ast.Call, ast.Name,
         ast.expr_context, ast.List, ast.Tuple, ast.Subscript, ast.Slice, ast.GeneratorExp, ast.ListComp,
         ast.comprehension, ast.Compare, ast.cmpop, ast.IfExp, ast.BoolOp, ast.boolop)


def hitung(ungkapan):
    pohon = ast.parse(str(ungkapan), mode="eval")
    for n in ast.walk(pohon):
        if not isinstance(n, _NODE):
            raise ValueError(f"ungkapan tidak diizinkan: {type(n).__name__}")
    return eval(compile(pohon, "cek", "eval"), {"__builtins__": {}, **_FUNGSI})  # noqa: S307 (simpul sudah disaring)


_BIL = re.compile(r"[−-]?\d+(?:\.\d{3})*(?:,\d+)?")


def _f(s):
    return float(s.replace("−", "-").replace(".", "").replace(",", "."))


def baca_angka(teks):
    """Bilangan pertama pada teks gaya Indonesia ('Rp12.500' -> 12500; '3/4' -> 0,75); None bila tidak ada."""
    m = re.fullmatch(r"\s*([−-]?)(\d+)/(\d+)\s*", teks)
    if m:
        return (-1 if m[1] else 1) * int(m[2]) / int(m[3])
    m = _BIL.search(teks)
    return _f(m[0]) if m else None


def bilangan_dalam(teks):
    return [_f(x) for x in _BIL.findall(teks)]


def dekat(a, b, tol=0.0):
    return abs(a - b) <= max(tol, 1e-6 * max(1.0, abs(a), abs(b)))


def rapi(s):
    """Spasi dirapikan, huruf besar/kecil tetap dibedakan (BB, Bb, dan bb berbeda arti)."""
    return re.sub(r"\s+", " ", str(s)).strip()


def normal(s):
    return re.sub(r"\s+", " ", str(s)).strip().casefold()


# ---------------------------------------------------------------- periksa satu soal
def periksa(s, mid=""):
    """Daftar galat satu soal (jawaban benar masih di indeks 0)."""
    e = []
    ty = s["type"]
    if ty not in TYPE_NAMES:
        return [f"tipe {ty}"]
    for k in ("q", "explain", "hint", "competency"):
        if not isinstance(s.get(k), str) or not s[k].strip():
            e.append(f"{k} kosong")
        elif s[k] != s[k].strip():
            e.append(f"{k}: spasi di tepi")
    if e:
        return e
    if s["difficulty"] not in (1, 2, 3):
        e.append(f"kesulitan {s['difficulty']}")
    if len(s["q"]) > 300:
        e.append(f"pertanyaan {len(s['q'])} huruf (maks 300; pindahkan ke stimulus)")
    if len(s.get("stimulus", "")) > 900:
        e.append(f"stimulus {len(s['stimulus'])} huruf (maks 900)")
    if len(s["explain"]) < 25:
        e.append("penjelasan terlalu pendek")
    if normal(s["hint"]) in normal(s["explain"]):
        e.append("petunjuk hanya menyalin penjelasan")
    petunjuk = normal(s["hint"])
    if ty in ("mc", "fill"):
        o = s["options"]
        if len(o) != 4:
            e.append(f"pilihan {len(o)} (harus 4)")
        if any(not x.strip() for x in o) or len({rapi(x) for x in o}) != len(o):
            e.append("pilihan kosong/kembar")
        if any(len(x) > 140 for x in o):
            e.append("pilihan > 140 huruf")
        if ty == "fill" and "___" not in s["q"]:
            e.append("fill tanpa ___")
        b = normal(o[0])
        soal = normal(s["q"] + " " + s.get("stimulus", ""))
        if len(b) >= 4 and re.search(r"(?<!\w)" + re.escape(b) + r"(?!\w)", petunjuk) \
                and not all(normal(x) in soal for x in o):
            e.append(f"petunjuk membocorkan jawaban '{o[0]}'")
        if any(re.search(r"semua (jawaban )?(benar|salah)|\ba dan b\b", normal(x)) for x in o):
            e.append("pilihan 'semua benar' tidak dipakai (urutan diacak)")
        if "_cek" in s:
            v, w = hitung(s["_cek"]), baca_angka(o[0])
            if w is None or not dekat(v, w):
                e.append(f"hitung ulang {s['_cek']} = {v}, pilihan benar '{o[0]}'")
    elif ty == "tf":
        if not isinstance(s["answer"], bool):
            e.append("jawaban harus True/False")
    elif ty == "match":
        p = s["pairs"]
        if not 3 <= len(p) <= 6:
            e.append(f"pasangan {len(p)} (harus 3–6)")
        if len({rapi(x[0]) for x in p}) != len(p) or len({rapi(x[1]) for x in p}) != len(p):
            e.append("pasangan kembar")
        if any(len(x) > 90 for y in p for x in y):
            e.append("teks pasangan > 90 huruf")
    elif ty == "classify":
        b, i = s["bins"], s["items"]
        if not 2 <= len(b) <= 4 or len(i) < 4:
            e.append("kelompok 2–4 dan benda minimal 4")
        if len({rapi(x[0]) for x in i}) != len(i) or len(set(b)) != len(b):
            e.append("benda/kelompok kembar")
        if {x[1] for x in i} != set(range(len(b))):
            e.append("ada kelompok kosong / indeks salah")
    elif ty == "order_words":
        if not 3 <= len(s["items"]) <= 10 or len({normal(x) for x in s["items"]}) != len(s["items"]):
            e.append("susunan 3–10 tanpa kembar")
        if any(len(x) > 90 for x in s["items"]):
            e.append("butir susunan > 90 huruf")
    elif ty == "sort_numbers":
        n = s["numbers"]
        if any(not isinstance(x, int) or isinstance(x, bool) for x in n):
            e.append("sort_numbers hanya bilangan bulat (pecahan: pakai order_words)")
        if not 3 <= len(n) <= 7 or len(set(n)) != len(n):
            e.append("angka 3–7 tanpa kembar")
        if n == sorted(n, reverse=bool(s.get("desc"))):
            e.append("angka sudah terurut")
    elif ty == "angka":
        a = s["answer"]
        if isinstance(a, bool) or not isinstance(a, (int, float)) or not math.isfinite(a):
            e.append("jawaban angka tidak sah")
        elif s["tolerance"] < 0 or not isinstance(s["unit"], str):
            e.append("tolerance/unit tidak sah")
        elif "_cek" not in s:
            e.append("angka tanpa cek (ungkapan hitung ulang)")
        else:
            v = hitung(s["_cek"])
            if not dekat(v, a, s["tolerance"]):
                e.append(f"hitung ulang {s['_cek']} = {v}, jawaban {a}")
            if not any(dekat(abs(x), abs(a)) for x in bilangan_dalam(s["explain"])):
                e.append(f"jawaban {a} tidak muncul di penjelasan")
            # bilangan yang memang ada di soal boleh disebut lagi pada petunjuk
            if any(dekat(x, a) for x in bilangan_dalam(s["hint"])) and \
                    not any(dekat(x, a) for x in bilangan_dalam(s["q"] + " " + s.get("stimulus", ""))):
                e.append("petunjuk membocorkan jawaban")
    if mid in ("matematika", "ipa", "informatika"):
        for k in ("q", "explain", "hint", "stimulus"):
            # jam (08.30) boleh memakai titik
            teks = re.sub(r"(?<!\d)[0-2]\d\.[0-5]\d(?!\d)", "", s.get(k, ""))
            if re.search(r"(?<![\w.,])\d+\.\d{1,2}(?![\d.])", teks):
                e.append(f"{k}: desimal memakai titik (pakai koma)")
    return e


def periksa_materi(t):
    m, e = t.materi, []
    for k in ("title", "intro", "example", "real_life", "misconception"):
        if not isinstance(m.get(k), str) or len(m[k].strip()) < 5:
            e.append(f"materi.{k} kosong")
    p = m.get("points", [])
    if not 3 <= len(p) <= 6 or any(not str(x).strip() for x in p):
        e.append(f"materi.points {len(p)} (harus 3–6)")
    if set(m) - {"title", "intro", "points", "example", "real_life", "misconception"}:
        e.append(f"materi: kunci tak dikenal {sorted(m)}")
    return e


def panjang_opsi(s):
    """(benar terpanjang?, mencolok?) untuk soal mc; jawaban benar masih di indeks 0."""
    b, lain = len(s["options"][0]), max(map(len, s["options"][1:]), default=0)
    return b > lain, b > 1.3 * lain and b - lain >= 8


# ---------------------------------------------------------------- acak posisi (tetap, seimbang)
def sebar(soal, tid):
    """Letakkan jawaban benar bergiliran rata di 4 posisi; urutan ditentukan hash, bukan random."""
    n = 0
    putar = []
    for s in soal:
        if s["type"] not in ("mc", "fill"):
            continue
        if n % 4 == 0:
            putar = sorted(range(4), key=lambda i: hashlib.sha256(f"{tid}/{n}/{i}".encode()).digest())
        pos = putar[n % 4]
        benar, salah = s["options"][0], s["options"][1:]
        salah.sort(key=lambda x: hashlib.sha256(f"{tid}/{n}/{x}".encode()).digest())
        salah.insert(pos, benar)
        s["options"], s["answer"] = salah, pos
        n += 1


def muat(mid):
    mod = importlib.import_module("smp_bank." + mid)
    if hasattr(mod, "M"):
        return mod.M
    from smp_bank._alat import dari_daftar
    return dari_daftar(mid, mod)


def rakit(mapel_dipilih, longgar):
    galat, ingat, topics, questions, lessons, modul = [], [], [], [], {}, []
    kembar = {}
    for mid in KONTRAK:
        if mapel_dipilih and mid not in mapel_dipilih:
            continue
        if not os.path.exists(os.path.join(DIR, "smp_bank", mid + ".py")):
            ingat.append(f"{mid}: belum ada smp_bank/{mid}.py, dilewati")
            continue
        M = muat(mid)
        modul.append(mid)
        ada = [t.id for t in M.daftar]
        wajib = [t for g in KONTRAK[mid].values() for t in g.split()]
        kurang = galat if not longgar else ingat
        n_mc = n_panjang = 0
        for t in wajib:
            if ada.count(t) != 1:
                kurang.append(f"{mid}: topik {t} ada {ada.count(t)} kali")
        for t in sorted(M.daftar, key=lambda t: wajib.index(t.id) if t.id in wajib else 99):
            if KELAS.get(t.id) != (mid, t.kelas):
                galat.append(f"{t.id}: mapel/kelas {mid}/{t.kelas} tidak sesuai kontrak {KELAS.get(t.id)}")
                continue
            galat += [f"{t.id}: {x}" for x in periksa_materi(t)]
            if len(t.kartu) != 2 or not all(t.kartu):
                galat.append(f"{t.id}: kartu harus (judul, fakta)")
            for i, s in enumerate(t.soal, 1):
                tag = f"{t.id}-{t.kelas}-{i:02d} [{s['type']}] {str(s.get('q'))[:48]!r}"
                try:
                    galat += [f"{tag}: {x}" for x in periksa(s, mid)]
                except Exception as x:  # noqa: BLE001 (galat data apa pun harus terlapor)
                    galat.append(f"{tag}: {type(x).__name__} {x}")
                if s["type"] == "mc" and s.get("options"):
                    terpanjang, mencolok = panjang_opsi(s)
                    n_mc += 1
                    n_panjang += terpanjang
                    if mencolok:
                        galat.append(f"{tag}: jawaban benar mencolok panjangnya (samakan panjang pengecoh)")
                isi = s.get("options") or s.get("items") or s.get("pairs") or s.get("numbers") or []
                k = normal(s["q"] + "|" + s.get("stimulus", "") + "|" + str(sorted(map(str, isi))))
                if k in kembar:
                    galat.append(f"{tag}: soal sama dengan {kembar[k]}")
                kembar[k] = f"{t.id}-{i:02d}"
            n = len(t.soal)
            if n < MIN_SOAL.get(mid, MIN_SOAL_UMUM):
                kurang.append(f"{t.id}: {n} soal (minimal {MIN_SOAL.get(mid, MIN_SOAL_UMUM)})")
            tipe, sulit = Counter(s["type"] for s in t.soal), Counter(s["difficulty"] for s in t.soal)
            if len(tipe) < MIN_TIPE:
                kurang.append(f"{t.id}: hanya {len(tipe)} tipe soal (minimal {MIN_TIPE})")
            for d in (1, 2, 3):
                if sulit[d] < 3:
                    kurang.append(f"{t.id}: kesulitan {d} hanya {sulit[d]} soal (minimal 3)")
            ns = sum("stimulus" in s for s in t.soal)
            if ns < MIN_STIMULUS * n:
                kurang.append(f"{t.id}: {ns}/{n} soal berstimulus (minimal {MIN_STIMULUS:.0%})")
            bs = [s["answer"] for s in t.soal if s["type"] == "tf"]
            if len(bs) >= 2 and len(set(bs)) == 1:
                kurang.append(f"{t.id}: semua soal benar/salah berjawaban {bs[0]}")
            pg = [s for s in t.soal if s["type"] in ("mc", "fill")]
            pj = sum(len(s["options"][0]) > 15 and len(s["options"][0]) > 1.15 * max(map(len, s["options"][1:])) for s in pg)
            if len(pg) >= 6 and pj > 0.35 * len(pg):
                ingat.append(f"{t.id}: jawaban benar paling panjang di {pj}/{len(pg)} soal pilihan (mudah ditebak)")
            if not galat:
                sebar(t.soal, t.id)
            topics.append({"id": t.id, "region": mid, "name": t.nama, "grades": [t.kelas], "story": t.cerita,
                           "card": {"title": t.kartu[0], "fact": t.kartu[1]}})
            lessons[t.id] = {str(t.kelas): t.materi}
            for i, s in enumerate(t.soal, 1):
                questions.append({"id": f"{t.id}-{t.kelas}-{i:02d}", "topic": t.id, "subject": mid, "grade": t.kelas,
                                  **{k: v for k, v in s.items() if not k.startswith("_")},
                                  "points": 10 * s["difficulty"]})
        if n_panjang > MAKS_TERPANJANG * n_mc:
            galat.append(f"{mid}: jawaban benar opsi terpanjang di {n_panjang}/{n_mc} soal mc (maks {MAKS_TERPANJANG:.0%})")
    pos = Counter(q["answer"] for q in questions if q["type"] in ("mc", "fill"))
    if not galat and sum(pos.values()) >= 40 and min(pos[i] for i in range(4)) < 0.2 * sum(pos.values()):
        galat.append(f"posisi jawaban tidak tersebar: {dict(pos)}")
    if len({q["id"] for q in questions}) != len(questions):
        galat.append("ada id soal kembar")
    return galat, ingat, modul, topics, questions, lessons, pos


def rakit_keputusan():
    if not os.path.exists(os.path.join(DIR, "smp_bank", "keputusan.py")):
        return None, []
    items, e, ids = importlib.import_module("smp_bank.keputusan").ITEMS, [], set()
    nilai = {"tabungan", "energi", "kepercayaan", "wawasan"}
    for x in items:
        tag = f"keputusan {x.get('id')}"
        if not x.get("id") or x["id"] in ids:
            e.append(f"{tag}: id kosong/kembar")
        ids.add(x.get("id"))
        if x.get("bab") not in (1, 2, 3):
            e.append(f"{tag}: bab {x.get('bab')}")
        for k in ("judul", "cerita", "pelajaran"):
            if not str(x.get(k, "")).strip():
                e.append(f"{tag}: {k} kosong")
        if not 2 <= len(x.get("pilihan", [])) <= 4:
            e.append(f"{tag}: pilihan harus 2–4")
        for p in x.get("pilihan", []):
            a = p.get("akibat", {})
            if not p.get("teks") or not p.get("hasil") or set(a) != nilai or \
                    any(not isinstance(v, int) or not -2 <= v <= 3 for v in a.values()):
                e.append(f"{tag}: pilihan tidak sah {str(p.get('teks'))[:40]!r}")
    return {"schema": 1, "items": items}, e


def tulis(nama, doc):
    os.makedirs(OUT, exist_ok=True)
    p = os.path.join(OUT, nama)
    with open(p + ".tmp", "w", encoding="utf-8") as f:
        json.dump(doc, f, ensure_ascii=False, separators=(",", ":"))
        f.write("\n")
    os.replace(p + ".tmp", p)
    print("ditulis:", os.path.normpath(p), f"({os.path.getsize(p) // 1024} KB)")


def main():
    ap = argparse.ArgumentParser(description="Perakit bank soal SMP")
    ap.add_argument("--mapel", action="append", choices=list(KONTRAK), help="periksa mapel ini saja (tidak menulis)")
    ap.add_argument("--cek", action="store_true", help="periksa saja")
    ap.add_argument("--longgar", action="store_true", help="kekurangan jumlah/ragam hanya peringatan")
    a = ap.parse_args()
    galat, ingat, modul, topics, questions, lessons, pos = rakit(a.mapel, a.longgar)
    kep, ek = rakit_keputusan() if not a.mapel else (None, [])
    galat += ek
    for x in ingat:
        print("  peringatan:", x)
    if galat:
        print(f"Bank soal SMP TIDAK SAH ({len(galat)} galat):")
        for x in galat:
            print("  -", x)
        sys.exit(1)
    for t in topics:
        qs = [q for q in questions if q["topic"] == t["id"]]
        c = Counter(q["type"] for q in qs)
        print(f"  {t['region']:<12}{t['grades'][0]} {t['id']:<24}{len(qs):>3}  stim {sum('stimulus' in q for q in qs):>2}  "
              f"sulit {'/'.join(str(sum(q['difficulty'] == d for q in qs)) for d in (1, 2, 3)):<9}"
              + " ".join(f"{k}:{v}" for k, v in sorted(c.items())))
    print(f"Sah: {len(questions)} soal, {len(topics)} topik, mapel {', '.join(modul)}; posisi jawaban {dict(sorted(pos.items()))}")
    if a.cek or a.mapel:
        return
    tulis("bank_smp.json", {"schema": 1, "title": "Petualangan Hidup SMP", "regions": [r for r in REGIONS if r["id"] in modul],
                            "topics": topics, "questions": questions, "type_names": TYPE_NAMES, "badges": BADGES, "shop": SHOP})
    tulis("materi_smp.json", {"schema": 1, "lessons": lessons})
    if kep:
        tulis("keputusan.json", kep)


if __name__ == "__main__":
    main()
