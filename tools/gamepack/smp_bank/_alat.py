"""Alat tulis bank soal SMP.

    from ._alat import Mapel, angka, rp, pilih
    M = Mapel("ipa")                              # perakit mencari variabel bernama M
    t = M.topik("zat", 7, "Zat dan Perubahannya", cerita="...", kartu=("Judul", "Fakta."),
                kompetensi="...", materi=dict(title=, intro=, points=[3-6], example=, real_life=, misconception=))
    t.mc(1, "Soal?", ["BENAR", "salah", "salah", "salah"], "mengapa", "petunjuk")   # jawaban benar SELALU pertama
    t.fill(1, "Kalimat ___ rumpang", ["BENAR", ...], "mengapa", "petunjuk")
    t.tf(1, "Pernyataan.", True, "mengapa", "petunjuk")
    t.match(2, "Pasangkan", [("kiri", "kanan"), ...], "mengapa", "petunjuk")
    t.classify(2, "Kelompokkan", {"Kelompok A": ["x", "y"], "Kelompok B": ["z"]}, "mengapa", "petunjuk")
    t.urut(2, "Susun", ["pertama", "kedua", "ketiga"], "mengapa", "petunjuk")        # order_words
    t.sort(1, "Urutkan", [3, -1, 7], "mengapa", "petunjuk", desc=False)              # bilangan bulat saja
    t.angka(2, "Berapa?", 12.5, "cm", "mengapa ... 12,5 ...", "petunjuk", cek="5*2.5", tol=0)

Argumen pertama = kesulitan 1–3. Semua menerima stim="teks/tabel" (baris tabel dipisah "\\n", kolom " | ")
dan comp="kompetensi khusus". `cek` = ungkapan Python yang dihitung ulang perakit (wajib untuk angka;
pada mc/fill dibandingkan dengan pilihan benar bila berupa bilangan).
"""
from fractions import Fraction


def angka(x, maks=6):
    """Bilangan gaya Indonesia: 1234567.5 -> '1.234.567,5'; minus memakai '−'."""
    if isinstance(x, Fraction):
        x = int(x) if x.denominator == 1 else float(x)
    s = f"{abs(round(x, maks)):,.{maks}f}"
    a, _, b = s.partition(".")
    b = b.rstrip("0")
    t = a.replace(",", ".") + ("," + b if b else "")
    return ("−" if x < 0 and t != "0" else "") + t


def rp(x):
    return ("−" if x < 0 else "") + "Rp" + angka(abs(x))


def pec(a, b=None):
    """Pecahan paling sederhana sebagai teks."""
    f = Fraction(a, b) if b is not None else Fraction(a)
    s = f"{abs(f.numerator)}/{f.denominator}" if f.denominator != 1 else str(abs(f.numerator))
    return ("−" if f < 0 else "") + s


def pilih(benar, *salah, f=angka, n=3):
    """[benar, 3 pengecoh pertama yang berbeda] sebagai teks; galat bila pengecoh kurang."""
    out = [f(benar)]
    for s in salah:
        v = f(s)
        if v not in out:
            out.append(v)
        if len(out) == n + 1:
            return out
    raise ValueError(f"pengecoh kurang untuk {benar}: {salah}")


class Topik:
    def __init__(self, mapel, tid, kelas, nama, cerita, kartu, kompetensi, materi):
        self.id, self.mapel, self.kelas, self.nama = tid, mapel, kelas, nama
        self.cerita, self.kartu, self.kompetensi, self.materi = cerita, kartu, kompetensi, materi
        self.soal = []

    def _tambah(self, tipe, d, q, ex, hint, stim=None, comp=None, cek=None, **isi):
        s = {"type": tipe, "difficulty": d, "q": q, **isi, "explain": ex, "hint": hint,
             "competency": comp or self.kompetensi}
        if stim:
            s["stimulus"] = stim
        if cek is not None:
            s["_cek"] = cek
        self.soal.append(s)

    def mc(self, d, q, opsi, ex, hint, **k):
        self._tambah("mc", d, q, ex, hint, options=[str(o) for o in opsi], answer=0, **k)

    def fill(self, d, q, opsi, ex, hint, **k):
        self._tambah("fill", d, q, ex, hint, options=[str(o) for o in opsi], answer=0, **k)

    def tf(self, d, q, benar, ex, hint, **k):
        self._tambah("tf", d, q, ex, hint, answer=benar, **k)

    def match(self, d, q, pasangan, ex, hint, **k):
        self._tambah("match", d, q, ex, hint, pairs=[[str(a), str(b)] for a, b in pasangan], **k)

    def classify(self, d, q, kelompok, ex, hint, **k):
        bins = list(kelompok)
        # selang-seling agar urutan tampil tidak membocorkan kelompok
        antre = [[(x, i) for x in kelompok[b]] for i, b in enumerate(bins)]
        items = []
        while any(antre):
            for a in antre:
                if a:
                    items.append(list(a.pop(0)))
        self._tambah("classify", d, q, ex, hint, bins=bins, items=items, **k)

    def urut(self, d, q, items, ex, hint, **k):
        self._tambah("order_words", d, q, ex, hint, items=[str(i) for i in items], **k)

    def sort(self, d, q, numbers, ex, hint, desc=False, **k):
        isi = {"numbers": list(numbers)}
        if desc:
            isi["desc"] = True
        self._tambah("sort_numbers", d, q, ex, hint, **isi, **k)

    def angka(self, d, q, jawab, unit, ex, hint, cek, tol=0, **k):
        self._tambah("angka", d, q, ex, hint, answer=jawab, tolerance=tol, unit=unit, cek=cek, **k)


class Mapel:
    def __init__(self, mid):
        self.id, self.daftar = mid, []

    def topik(self, tid, kelas, nama, cerita, kartu, kompetensi, materi):
        t = Topik(self.id, tid, kelas, nama, cerita, kartu, kompetensi, materi)
        self.daftar.append(t)
        return t


def dari_daftar(mid, mod):
    """Ubah modul bergaya TOPICS/LESSONS/QUESTIONS (MATERI-2) menjadi Mapel. Jawaban benar dipindah ke indeks 0;
    kunci `cek` (bila ada) menjadi `_cek`."""
    M = Mapel(mid)
    for d in mod.TOPICS:
        g = d.get("grade") or d["grades"][0]
        c = d.get("card") or {}
        t = M.topik(d["id"], g, d["name"], d["story"],
                    (c.get("title") or d["name"], c.get("fact") or mod.LESSONS[d["id"]][str(g)]["points"][0]),
                    d.get("competency", ""), mod.LESSONS[d["id"]][str(g)])
        for q in mod.QUESTIONS:
            if q["topic"] != d["id"]:
                continue
            if q["grade"] != g:
                raise ValueError(f"{q.get('id')}: kelas soal {q['grade']}, kelas topik {g}")
            s = {k: v for k, v in q.items() if k not in ("id", "topic", "subject", "grade", "points", "cek", "_cek")}
            s.setdefault("competency", t.kompetensi)
            for k in ("cek", "_cek"):
                if k in q:
                    s["_cek"] = q[k]
            if s["type"] in ("mc", "fill"):
                o = list(s["options"])
                if not 0 <= s["answer"] < len(o):
                    raise ValueError(f"{q.get('id')}: indeks jawaban {s['answer']}")
                o.insert(0, o.pop(s["answer"]))
                s["options"], s["answer"] = o, 0
            if s["type"] == "angka":
                s.setdefault("tolerance", 0)
                s.setdefault("unit", "")
            t.soal.append(s)
    return M
