#!/usr/bin/env python3
"""Perakit cerita Petualangan Hidup SMP: smp_misi/{desa,pantai,kota}.txt -> client/games/education_smp/data/misi_*.json
serta data/tokoh.json (warga bawaan dibaca dari scripts/dunia/TEMPAT.md). Berhenti dengan galat bila ada rujukan yang salah.

Bentuk naskah:
  == peta | nama bab | ringkasan bab
  # id utama|sampingan | judul
  ringkas: ... / hadiah: uang N xp N jejak N / syarat: id / beri: tokoh [@tempat] / tawar: (dialog sampai ".")
  > jenis argumen | teks tujuan | tambahan...      jenis: bicara pergi ambil foto proyek soal keputusan dialog tunggu duel
  tokoh: ucapan       ("aku" = pemain, "-" = pencerita, {nama} = nama pemain)
  ? pilihan jawaban   (baris menjorok sesudahnya = balasan; "." menutup)
"""
import json
import os
import re
import sys

AKAR = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
GAME = os.path.join(AKAR, "client", "games", "education_smp")
SINI = os.path.join(os.path.dirname(os.path.abspath(__file__)), "smp_misi")
PETA = ["desa", "pantai", "kota"]
PROYEK = {
    "desa": "ekosistem suhu gaya rasio klasifikasi pasar".split(),
    "pantai": "pythagoras garis tuas gelombang campuran pemandu robot".split(),
    "kota": "listrik tekanan peluang genetika mural kemasan hoaks".split(),
}
JENIS = {"bicara", "pergi", "ambil", "foto", "proyek", "soal", "keputusan", "dialog", "tunggu", "duel"}
TAMBAHAN = {
    "raka": ["Raka", "raka"], "naya": ["Naya", "naya"], "bima": ["Bima", "bima"], "tom": ["Tom", "pemuda"],
    "clara": ["Dr. Clara", "ibu_b"], "sasa": ["Sasa", "anak_c"], "lastri": ["Mbah Lastri", "nenek"],
    "darsa": ["Pak Darsa", "petani_b"], "jali": ["Bang Jali", "bapak_b"], "ratna": ["Bu Ratna", "ibu"],
}


def galat(t):
    sys.exit("SALAH: " + t)


def baca_tempat():
    """{peta: {id: {nama, warga, model, jauh}}} dari tabel TEMPAT.md milik agen dunia."""
    out, kini = {}, None
    with open(os.path.join(GAME, "scripts", "dunia", "TEMPAT.md"), encoding="utf-8") as f:
        for b in f:
            m = re.match(r"## (desa|pantai|kota)\b", b)
            if m:
                kini = out.setdefault(m.group(1), {})
                continue
            s = [x.strip() for x in b.strip().strip("|").split("|")]
            if kini is None or len(s) != 4 or not re.fullmatch(r"[a-z0-9_]+", s[0]) or s[0] == "id":
                continue
            w = re.match(r"(.+?) \(([a-z_]+)\)$", s[2])
            kini[s[0]] = {"nama": re.sub(r" \(.*\)$", "", s[1]), "warga": w.group(1) if w else "",
                          "model": w.group(2) if w else "", "jauh": s[3].startswith("jauh")}
    return out


def rakit(peta, tempat, kartu, topik):
    kepala, misi, m, langkah, tujuan, pilihan = None, [], None, None, None, None

    def tokoh_sah(t):
        return t in ("aku", "-") or t in TAMBAHAN or tempat[peta].get(t, {}).get("warga")

    def tempat_sah(t, di):
        if t not in tempat[peta]:
            galat(f"{di}: tempat '{t}' tidak ada di {peta}")
        return t

    for no, baris in enumerate(open(os.path.join(SINI, peta + ".txt"), encoding="utf-8"), 1):
        di = f"{peta}.txt:{no}"
        asli = baris.rstrip("\n")
        b = asli.strip()
        if not b:
            continue
        if b.startswith("== "):
            a = [x.strip() for x in b[3:].split("|")]
            kepala = {"peta": a[0], "nama": a[1], "ringkas": a[2]}
        elif b.startswith("# "):
            kiri, judul = [x.strip() for x in b[2:].split("|", 1)]
            i, jenis = kiri.split()
            m = {"id": i, "jenis": jenis, "judul": judul, "ringkas": "", "hadiah": {}, "syarat": [], "langkah": []}
            sebelum = [x for x in misi if x["jenis"] == "utama"]
            if jenis == "utama" and sebelum:
                m["syarat"] = [sebelum[-1]["id"]]
            misi.append(m)
            langkah = tujuan = pilihan = None
        elif b.startswith("ringkas:"):
            m["ringkas"] = b[8:].strip()
        elif b.startswith("hadiah:"):
            a = b[7:].split()
            m["hadiah"] = {a[k]: int(a[k + 1]) for k in range(0, len(a), 2)}
        elif b.startswith("syarat:"):
            m["syarat"] = b[7:].split()
        elif b.startswith("beri:"):
            a = b[5:].split()
            if not tokoh_sah(a[0]):
                galat(f"{di}: pemberi misi '{a[0]}' tidak dikenal")
            m["beri"] = a[0]
            m["beri_di"] = tempat_sah(a[1][1:], di) if len(a) > 1 else (a[0] if a[0] in tempat[peta] else "garasi")
        elif b == "tawar:":
            tujuan = m["tawar"] = []
            pilihan = None
        elif b.startswith("> "):
            kol = [x.strip() for x in b[2:].split("|")]
            a = kol[0].split()
            j = a[0]
            if j not in JENIS:
                galat(f"{di}: jenis langkah '{j}'")
            langkah = {"j": j, "teks": kol[1]}
            lok = [tempat_sah(x[1:], di) for x in a if x.startswith("@")]
            a = [x for x in a if not x.startswith("@")]
            if j == "bicara":
                if not tokoh_sah(a[1]):
                    galat(f"{di}: tokoh '{a[1]}'")
                langkah.update(ke=a[1], di=lok[0] if lok else (a[1] if a[1] in tempat[peta] else "garasi"))
            elif j == "pergi":
                langkah["di"] = tempat_sah(a[1], di)
            elif j == "ambil":
                if len(lok) != int(a[1]):
                    galat(f"{di}: jumlah tempat ({len(lok)}) tidak sama dengan jumlah barang")
                langkah.update(n=int(a[1]), titik=lok, label=kol[2])
            elif j == "foto":
                if kartu.get(a[1], {}).get("peta") != peta:
                    galat(f"{di}: kartu foto '{a[1]}' tidak ada di {peta}")
                langkah.update(kartu=a[1], di=lok[0])
                if kartu[a[1]]["tempat"] != lok[0]:
                    galat(f"{di}: kartu '{a[1]}' ada di {kartu[a[1]]['tempat']}, bukan {lok[0]}")
            elif j == "proyek":
                if a[1] not in PROYEK[peta]:
                    galat(f"{di}: proyek '{a[1]}' bukan milik {peta}")
                langkah.update(id=a[1], tingkat=int(a[2]))
            elif j == "soal":
                n, lulus = a[2].split("/")
                if topik and a[1] not in topik:
                    galat(f"{di}: topik '{a[1]}'")
                langkah.update(topik=a[1], n=int(n), lulus=int(lulus), judul=kol[1], cerita=kol[2])
            elif j == "keputusan":
                langkah["urut"] = int(a[1])
            elif j == "tunggu":
                langkah["jam"] = float(a[1])
            elif j == "duel":
                langkah.update(mapel=a[1], lawan=a[2])
            m["langkah"].append(langkah)
            tujuan, pilihan = None, None
        elif b == ".":
            pilihan = None
            if m is not None and tujuan is m.get("tawar") and not m["langkah"] and tujuan is not None and not any(isinstance(x, dict) for x in tujuan):
                tujuan = None
        elif b.startswith("? "):
            if tujuan is None:
                tujuan = langkah.setdefault("d", [])
            if pilihan is None:
                pilihan = {"p": []}
                tujuan.append(pilihan)
            pilihan["p"].append([b[2:].strip().strip('"'), []])
        else:
            t = re.match(r"([a-z_0-9]+|-): (.*)$", b)
            if not t or not tokoh_sah(t.group(1)):
                galat(f"{di}: baris tidak dimengerti: {b}")
            if tujuan is None:
                tujuan = langkah.setdefault("d", [])
            isi = [t.group(1), t.group(2)]
            if pilihan is not None and asli.startswith("  "):
                pilihan["p"][-1][1].append(isi)
            else:
                pilihan = None
                tujuan.append(isi)
    kepala["misi"] = misi
    periksa(kepala, peta)
    return kepala


def periksa(bab, peta):
    utama = [m for m in bab["misi"] if m["jenis"] == "utama"]
    samping = [m for m in bab["misi"] if m["jenis"] == "sampingan"]
    ada = {m["id"] for m in bab["misi"]}
    if len(utama) < 8 or len(samping) < 6:
        galat(f"{peta}: misi utama {len(utama)}, sampingan {len(samping)}")
    pakai = {l["id"] for m in utama for l in m["langkah"] if l["j"] == "proyek"}
    if pakai != set(PROYEK[peta]):
        galat(f"{peta}: proyek belum dipakai {set(PROYEK[peta]) - pakai}")
    if sum(l["j"] == "keputusan" for m in utama for l in m["langkah"]) < 2:
        galat(f"{peta}: keputusan hidup kurang dari 2")
    for m in bab["misi"]:
        if not m["langkah"] or not m["hadiah"] or not m["ringkas"]:
            galat(f"{m['id']}: tidak lengkap")
        if set(m["syarat"]) - ada:
            galat(f"{m['id']}: syarat tidak ada")
        if m["jenis"] == "sampingan" and not m.get("tawar"):
            galat(f"{m['id']}: tanpa tawaran")
        for l in m["langkah"]:
            if l["j"] in ("bicara", "dialog") and not l.get("d"):
                galat(f"{m['id']}: langkah {l['teks']} tanpa dialog")


def tulis(nama, isi):
    with open(os.path.join(GAME, "data", nama), "w", encoding="utf-8") as f:
        json.dump(isi, f, ensure_ascii=False, indent=1)
        f.write("\n")


def main():
    tempat = baca_tempat()
    kartu = {k["id"]: k for k in json.load(open(os.path.join(GAME, "data", "album.json"), encoding="utf-8"))["kartu"]}
    for k in kartu.values():
        if k["tempat"] not in tempat[k["peta"]]:
            galat(f"kartu {k['id']}: tempat {k['tempat']}")
    for r in json.load(open(os.path.join(GAME, "data", "rahasia.json"), encoding="utf-8"))["rahasia"]:
        if r["tempat"] not in tempat[r["peta"]]:
            galat(f"rahasia {r['id']}: tempat {r['tempat']}")
    bank = os.path.join(GAME, "data", "bank_smp.json")
    topik = {t["id"] for t in json.load(open(bank, encoding="utf-8"))["topics"]} if os.path.exists(bank) else set()
    if len(topik) < 92 and "--longgar" in sys.argv:
        topik = set()
    tulis("tokoh.json", {"schema": 1, "tokoh": {k: {"nama": v[0], "model": v[1]} for k, v in TAMBAHAN.items()}, "tempat": tempat})
    total = [0, 0, 0]
    for i, peta in enumerate(PETA):
        bab = rakit(peta, tempat, kartu, topik)
        bab["bab"], bab["kelas"] = i + 1, i + 7
        tulis(f"misi_{peta}.json", bab)
        total[0] += sum(m["jenis"] == "utama" for m in bab["misi"])
        total[1] += sum(m["jenis"] == "sampingan" for m in bab["misi"])
        total[2] += sum(len(m["langkah"]) for m in bab["misi"])
    print("Cerita SMP: %d misi utama, %d sampingan, %d langkah" % tuple(total))


if __name__ == "__main__":
    main()
