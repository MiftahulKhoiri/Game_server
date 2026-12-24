"""Pembantu penulisan bank soal MATERI-2 (bahasa, inggris, ips, pancasila).

Penulis selalu menaruh jawaban benar di urutan PERTAMA; Bank mengacak letaknya secara tetap (berbenih dari isi soal)
supaya kunci tidak berpola dan hasil rakitan selalu sama.
"""
import hashlib
import random


class Bank:
    def __init__(self, subject):
        self.subject = subject
        self.topics, self.lessons, self.questions = [], {}, []
        self._t = None

    def topik(self, id, kelas, nama, story, competency, title, intro, points, example, real_life, misconception):
        """Mulai topik baru beserta materinya; soal berikutnya masuk ke topik ini."""
        self._t = {"id": id, "region": self.subject, "subject": self.subject, "name": nama, "grades": [kelas],
                   "story": story, "competency": competency}
        self.topics.append(self._t)
        self.lessons[id] = {str(kelas): {"title": title, "intro": intro, "points": points, "example": example,
                                         "real_life": real_life, "misconception": misconception}}

    def _tambah(self, tipe, d, q, explain, hint, s, isi):
        t = self._t
        n = sum(1 for x in self.questions if x["topic"] == t["id"]) + 1
        soal = {"id": "%s-%d-%02d" % (t["id"], t["grades"][0], n), "topic": t["id"], "subject": self.subject,
                "grade": t["grades"][0], "type": tipe, "q": q}
        if s:
            soal["stimulus"] = s
        soal.update(isi)
        soal.update({"explain": explain, "hint": hint, "difficulty": d, "competency": t["competency"]})
        self.questions.append(soal)

    def _pilihan(self, tipe, d, q, opsi, explain, hint, s):
        benih = int(hashlib.md5((self._t["id"] + q + opsi[0]).encode()).hexdigest()[:8], 16)
        acak = list(opsi)
        random.Random(benih).shuffle(acak)
        self._tambah(tipe, d, q, explain, hint, s, {"options": acak, "answer": acak.index(opsi[0])})

    def mc(self, d, q, opsi, explain, hint, s=None):
        self._pilihan("mc", d, q, opsi, explain, hint, s)

    def fill(self, d, q, opsi, explain, hint, s=None):
        self._pilihan("fill", d, q, opsi, explain, hint, s)

    def tf(self, d, q, benar, explain, hint, s=None):
        self._tambah("tf", d, q, explain, hint, s, {"answer": benar})

    def match(self, d, q, pairs, explain, hint, s=None):
        self._tambah("match", d, q, explain, hint, s, {"pairs": [list(p) for p in pairs]})

    def classify(self, d, q, bins, explain, hint, s=None):
        """bins: {nama kelompok: [anggota, ...]}"""
        nama = list(bins)
        items = [[x, i] for i, b in enumerate(nama) for x in bins[b]]
        self._tambah("classify", d, q, explain, hint, s, {"bins": nama, "items": items})

    def urut(self, d, q, items, explain, hint, s=None):
        self._tambah("order_words", d, q, explain, hint, s, {"items": list(items)})

    def angka(self, d, q, answer, unit, cek, explain, hint, s=None, tolerance=0):
        self._tambah("angka", d, q, explain, hint, s, {"answer": answer, "tolerance": tolerance, "unit": unit, "cek": cek})

    def lanjut(self, id):
        """Kembali ke topik yang sudah ada untuk menambah soal."""
        self._t = next(t for t in self.topics if t["id"] == id)
