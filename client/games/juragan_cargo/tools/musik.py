"""Radio Juragan Cargo: enam lagu instrumental ORISINAL + empat melodi domain publik, aransemen sendiri.
Dirender dengan libfluidsynth dan soundfont FluidR3 GM (Frank Wen, lisensi MIT).
Pakai: python3 musik.py <FluidR3_GM.sf2> <folder keluaran .ogg> [id lagu...]

Notasi melodi: angka 1-7 = nada tangga mayor lagu itu, ' = oktaf naik, , = oktaf turun, # = naik setengah, 0 = diam.
Panjang bawaan satu ketuk; /2 = setengah, *2 = dua kali, *1.5 = satu setengah. | hanya pemisah birama.
Lagu dirender dua putaran dan putaran kedua yang diambil, jadi gema akhir menyambung ke awal (pengulangan mulus)."""
import ctypes as ct
import os
import random
import re
import subprocess
import sys
import wave

import numpy as np

SR = 44100
TANGGA = [0, 2, 4, 5, 7, 9, 11]
AKOR = {"1": (0, 4, 7), "2m": (2, 5, 9), "3m": (4, 7, 11), "4": (5, 9, 12), "5": (7, 11, 14), "57": (7, 11, 14, 17), "6m": (9, 12, 16), "2": (2, 6, 9), "4m": (5, 8, 12), "17": (0, 4, 7, 10), "3": (4, 8, 11)}
# nama: (program GM, kanal volume, pan)
ALAT = {"suling": (74, 92, 58), "flute": (73, 84, 60), "okarina": (79, 82, 62), "siul": (78, 66, 62), "pianika": (21, 74, 70), "harmonika": (22, 70, 72), "klarinet": (71, 78, 56),
        "marimba": (12, 96, 44), "gambang": (13, 78, 84), "lonceng": (9, 52, 88), "kotak_musik": (10, 78, 66), "kalimba": (108, 92, 60), "gitar": (24, 82, 40), "ukulele": (24, 74, 92),
        "petik": (45, 84, 78), "bas": (32, 92, 64), "vibra": (11, 74, 80), "gesek": (48, 40, 64)}


def baca(s):
    """-> [(mulai, panjang, semitone relatif nada dasar atau None)]"""
    o, t = [], 0.0
    for k in s.replace("|", " ").split():
        g = re.fullmatch(r"([0-7])(#?)([',]*)(?:/(\d+(?:\.\d+)?)|\*(\d+(?:\.\d+)?))?", k)
        assert g, k
        p = 1.0
        if g[4]:
            p /= float(g[4])
        if g[5]:
            p *= float(g[5])
        if g[1] != "0":
            o.append((t, p, TANGGA[int(g[1]) - 1] + (1 if g[2] else 0) + 12 * (g[3].count("'") - g[3].count(","))))
        t += p
    return o, t


class Lagu:
    def __init__(self, nada, bpm, ketuk=4, ayun=0.0, benih=1):
        self.nada, self.bpm, self.ketuk, self.ayun = nada, bpm, ketuk, ayun
        self.ev = []          # (ketuk mulai, ketuk panjang, alat, midi, keras)
        self.t = 0.0
        self.R = random.Random(benih)
        self.peran = 0        # 1 selama menulis melodi (untuk mengukur imbangan)
        self.batas = []

    def not_(self, t, p, alat, m, v):
        if self.ayun and abs((t * 2) % 2 - 1) < .02:      # ketukan setengah ditunda sedikit
            t += self.ayun
            p = max(.1, p - self.ayun * .5)
        self.ev.append((t, p, alat, m, max(1, min(127, int(v + self.R.uniform(-5, 5)))), self.peran))

    def bagian(self, akor, melodi=None, alat="suling", oktaf=60, lapis=(), keras=92, kedua=None, tirai=None):
        """akor: 'per birama' dipisah spasi; dua akor dalam satu birama ditulis 'a/b'."""
        bar = akor.split()
        n = len(bar) * self.ketuk
        ak = []
        for i, b in enumerate(bar):
            q = b.split("/")
            for j, a in enumerate(q):
                ak.append((self.t + i * self.ketuk + j * self.ketuk / len(q), self.ketuk / len(q), AKOR[a]))

        def di(t):
            return next(a for s, p, a in ak if s - 1e-6 <= t < s + p - 1e-6)
        self.batas.append((self.t, self.t + n, bool(melodi)))
        self.peran = 1
        if melodi:
            q, pj = baca(melodi)
            assert abs(pj - n) < .01, (akor, pj, n)
            for t, p, s in q:
                kuat = keras + (8 if t % self.ketuk < .01 else (3 if t % 1 < .01 else -4)) + 6 * np.sin(np.pi * (t % (4 * self.ketuk)) / (4 * self.ketuk))
                self.not_(self.t + t, p * (.92 if p >= 1 else .86), alat, self.nada + oktaf - 60 + s, kuat)
                if kedua and p >= .5:      # suara kedua: nada akor terdekat di bawah melodi
                    a = [x % 12 for x in di(self.t + t)]
                    h = next(s - d for d in range(3, 10) if (s - d) % 12 in a)
                    self.not_(self.t + t, p * .88, kedua, self.nada + oktaf - 60 + h, kuat - 22)
        if tirai:
            q, pj = baca(tirai[1])
            assert abs(pj - n) < .01, ("tirai", pj, n)
            for t, p, s in q:
                self.not_(self.t + t, p * .9, tirai[0], self.nada + tirai[2] - 60 + s, tirai[3])
        self.peran = 0
        for l in lapis:
            getattr(self, "l_" + l)(ak, n, di)
        self.t += n

    # --- lapisan pengiring ---
    def _suara(self, a, lo):
        return sorted(lo + ((self.nada + x - lo) % 12) + (0) for x in a[:4])

    def _genjreng(self, t, p, alat, ns, v, naik=False):
        for i, m in enumerate(ns[::-1] if naik else ns):
            self.ev.append((t + i * .022 * self.bpm / 60, p, alat, m, max(1, int(v - i * 2 + self.R.uniform(-4, 4))), 0))

    def l_ukulele(self, ak, n, di):
        """Genjrengan ukulele ringan: turun - turun naik - naik turun naik."""
        pola = {4: ((0, 62, 0), (1, 50, 0), (1.5, 40, 1), (2.5, 44, 1), (3, 54, 0), (3.5, 38, 1)), 3: ((0, 60, 0), (1, 44, 0), (2, 46, 0), (2.5, 34, 1))}[self.ketuk]
        for b in range(int(n / self.ketuk)):
            for t, v, u in pola:
                x = self.t + b * self.ketuk + t
                self._genjreng(x + (self.ayun if t % 1 else 0), .55, "ukulele", self._suara(di(x), 64), v, u == 1)

    def l_gitar(self, ak, n, di):
        """Petikan gitar berjalan (jari)."""
        x = 0.0
        i = 0
        while x < n - .01:
            a = self._suara(di(self.t + x), 55)
            u = [a[0], a[2 % len(a)], a[1], a[2 % len(a)] + 0, a[0] + 12, a[2 % len(a)], a[1], a[2 % len(a)]] if self.ketuk == 4 else [a[0], a[1], a[2], a[0] + 12, a[2], a[1]]
            self.not_(self.t + x, 1.1, "gitar", u[i % len(u)], 58 if i % 4 else 68)
            x += .5
            i += 1

    def l_bas(self, ak, n, di):
        for s, p, a in ak:
            r = 36 + (self.nada + a[0]) % 12
            r -= 12 if r > 45 else 0
            if self.ketuk == 3:
                self.not_(s, 1.4, "bas", r, 84)
            elif p >= 4:
                self.not_(s, 1.3, "bas", r, 88)
                self.not_(s + 2, 1.0, "bas", r + 7, 78)
                self.not_(s + 3.5, .4, "bas", r + 7, 62)
            else:
                self.not_(s, 1.2, "bas", r, 86)
                self.not_(s + 1, .8, "bas", r + 7, 70)

    def l_bas_jalan(self, ak, n, di):
        x = 0.0
        while x < n - .01:
            a = di(self.t + x)
            r = 36 + (self.nada + a[0]) % 12
            r -= 12 if r > 45 else 0
            g = [0, a[1] - a[0], a[2] - a[0], a[1] - a[0]][int(x) % 4]
            self.not_(self.t + x, .8, "bas", r + g, 86 if x % 2 == 0 else 74)
            x += 1

    def l_marimba(self, ak, n, di):
        x = 0.0
        i = 0
        while x < n - .01:
            a = self._suara(di(self.t + x), 60)
            self.not_(self.t + x, .4, "marimba", (a[0], a[1], a[2], a[1])[i % 4], 56 if i % 2 else 66)
            x += .5
            i += 1

    def l_angklung(self, ak, n, di):
        """Angklung: nada akor digetarkan cepat (dua gambang kayu beroktaf)."""
        for s, p, a in ak:
            ns = self._suara(a, 67)
            x = 0.0
            while x < p - .3:
                m = ns[int(x) % len(ns)]
                for j in range(5):
                    self.not_(s + x + j * .125, .13, "gambang", m, 40 - j * 3)
                    self.not_(s + x + j * .125 + .03, .13, "marimba", m - 12, 34 - j * 3)
                x += 1.0

    def l_petik(self, ak, n, di):
        x = .5
        while x < n:
            for m in self._suara(di(self.t + x), 60)[:3]:
                self.not_(self.t + x, .3, "petik", m, 58)
            x += 1

    def l_wals(self, ak, n, di):
        for b in range(int(n / 3)):
            for t in (1, 2):
                x = self.t + b * 3 + t
                for m in self._suara(di(x), 60)[:3]:
                    self.not_(x, .4, "petik", m, 50)

    def l_karpet(self, ak, n, di):
        for s, p, a in ak:
            for m in self._suara(a, 55)[:3]:
                self.not_(s, p * .98, "gesek", m, 52)

    def l_tetes(self, ak, n, di):
        """Rintik hujan: kalimba dan lonceng acak dari nada akor."""
        x = 0.0
        while x < n - .01:
            a = self._suara(di(self.t + x), 72)
            if self.R.random() < .72:
                self.not_(self.t + x, .5, "kalimba" if self.R.random() < .7 else "lonceng", self.R.choice(a), self.R.uniform(34, 56))
            x += .5

    def _pukul(self, n, pola):
        for b in range(int(n / self.ketuk)):
            for t, d, v in pola:
                self.not_(self.t + b * self.ketuk + t, .2, "perkusi", d, v)

    def l_kocok(self, ak, n, di):
        self._pukul(n, [(i * .5, 82, 44 if i % 2 else 30) for i in range(self.ketuk * 2)])

    def l_perkusi(self, ak, n, di):
        self._pukul(n, [(0, 36, 62), (1, 37, 44), (2, 36, 54), (2.5, 36, 36), (3, 37, 48)] if self.ketuk == 4 else [(0, 36, 56), (1, 37, 32), (2, 37, 36)])

    def l_kayu(self, ak, n, di):
        self._pukul(n, [(0, 77, 40), (.5, 76, 30), (1.5, 76, 38), (2, 77, 36), (3, 76, 42), (3.5, 76, 28)] if self.ketuk == 4 else [(0, 77, 38), (1, 76, 28), (2, 76, 30)])

    def l_tepuk(self, ak, n, di):
        self._pukul(n, [(1, 39, 46), (3, 39, 50)])

    def l_bongo(self, ak, n, di):
        self._pukul(n, [(0, 61, 48), (.75, 60, 36), (1.5, 60, 46), (2, 61, 42), (2.5, 60, 34), (3, 60, 48), (3.5, 61, 38)])

    def l_kerincing(self, ak, n, di):
        self._pukul(n, [(i, 54, 30 if i % 2 == 0 else 40) for i in range(self.ketuk)])

    def l_segitiga(self, ak, n, di):
        self._pukul(n, [(0, 81, 26)])


# --- Lagu orisinal --------------------------------------------------------------------------------------------------

def berangkat():
    """Berangkat Antar Barang: riang, langkah truk kecil di pagi hari."""
    g = Lagu(62, 116, 4, .07, 3)
    A1 = "1/2 3/2 5/2 3/2 6 5 | 4/2 3/2 2/2 4/2 3*2 | 2/2 4/2 6/2 4/2 7 6 | 5/2 6/2 5/2 4/2 5*2"
    A2 = "1/2 3/2 5/2 3/2 6 5 | 4/2 3/2 2/2 4/2 3*2 | 2/2 4/2 6/2 5/2 4/2 3/2 2/2 7,/2 | 1 3/2 2/2 1*2"
    kA1, kA2 = "1 5/1 2m/5 1/5", "1 5/1 2m/5 1"
    B = "6*1.5 5/2 6 1' | 5/2 3/2 5/2 6/2 5*2 | 4*1.5 3/2 4 6 | 3/2 1/2 3/2 4/2 3*2 | 6*1.5 5/2 6 1' | 7/2 6/2 5/2 3/2 6*2 | 2/2 3/2 4/2 5/2 6/2 5/2 4/2 2/2 | 5*2 5/2 6/2 7"
    kB = "4 1 2m 1 4 3m/6m 2m 5"
    g.bagian("1 1 4 5", None, lapis=("ukulele", "kocok"))
    g.bagian(kA1, A1, "siul", 72, ("ukulele", "kocok", "bas"))
    g.bagian(kA2, A2, "siul", 72, ("ukulele", "kocok", "bas", "perkusi"))
    g.bagian(kB, B, "suling", 60, ("ukulele", "kocok", "bas", "perkusi", "marimba"))
    g.bagian(kA1, A1, "suling", 72, ("ukulele", "bas", "perkusi", "tepuk", "kocok"), kedua="pianika")
    g.bagian(kA2, A2, "suling", 72, ("ukulele", "bas", "perkusi", "tepuk", "kocok"), kedua="pianika")
    g.bagian("6m 3m 4 1 6m 3m 4 5", "1'/2 6/2 0 6/2 5/2 3 | 5/2 3/2 0 3/2 2/2 1 | 4/2 5/2 6/2 4/2 1' 6 | 5*3 0 | 1'/2 6/2 0 6/2 5/2 3 | 5/2 3/2 0 3/2 5/2 7 | 6/2 5/2 4/2 3/2 4/2 5/2 6 | 5*2 0*2", "marimba", 72, ("ukulele", "bas_jalan", "kayu", "kocok"), 104)
    g.bagian(kA1, A1, "suling", 72, ("ukulele", "bas", "perkusi", "tepuk", "marimba", "kerincing"), kedua="siul")
    g.bagian(kA2, A2, "suling", 72, ("ukulele", "bas", "perkusi", "tepuk", "marimba", "kerincing"), kedua="siul")
    return g


def pagi():
    """Pagi di Desa: pentatonis tenang, suling dan angklung."""
    g = Lagu(67, 92, 4, 0, 5)
    A1 = "3 5/2 6/2 5*2 | 3/2 2/2 1 2*2 | 3 5/2 6/2 1' 6 | 5*3 0"
    A2 = "6 1'/2 6/2 5*2 | 3/2 5/2 3/2 2/2 1*2 | 2 3/2 5/2 3 2 | 1*3 0"
    B = "1'*1.5 6/2 1' 2' | 1'/2 6/2 5 6*2 | 5*1.5 3/2 5 6 | 5/2 3/2 2 3*2 | 1'*1.5 6/2 1' 2' | 3'/2 2'/2 1' 6*2 | 5 6/2 5/2 3 2 | 5*3 0"
    kA1, kA2, kB = "1 1/5 1/6m 5", "4/1 1/6m 2m/5 1", "4 4/6m 1 5/6m 4 1/6m 2m 5"
    g.bagian("1 6m 4 5", None, lapis=("angklung", "gitar"))
    g.bagian(kA1, A1, "suling", 60, ("gitar",), 86)
    g.bagian(kA2, A2, "suling", 60, ("gitar", "bas"), 88)
    g.bagian(kA1, A1, "suling", 72, ("gitar", "bas", "angklung", "kocok"), 84)
    g.bagian(kA2, A2, "suling", 72, ("gitar", "bas", "angklung", "kocok"), 84)
    g.bagian(kB, B, "pianika", 60, ("gitar", "bas", "kayu", "karpet"), 88)
    g.bagian(kA1, A1, "marimba", 72, ("gitar", "bas", "kocok", "karpet"), 98, kedua="kalimba")
    g.bagian(kA2, A2, "suling", 72, ("gitar", "bas", "angklung", "kocok", "karpet"), 88, kedua="flute")
    return g


def ombak():
    """Ombak Menari: wals ringan di tepi pantai."""
    g = Lagu(65, 138, 3, 0, 7)
    A = "5*2 3 | 1'*2 7 | 6 5 3 | 5*3 | 4*2 2 | 6*2 5 | 4 3 2 | 3*3 | 5*2 3 | 1'*2 7 | 6 7 1' | 2'*3 | 1' 6 4 | 3*2 2 | 1*3 | 1*2 0"
    kA = "1 1 4 1 2m 2m 5 1 1 1 4 5 4 5 1 1"
    B = "6*2 1' | 6*2 5 | 6 7 1' | 5*3 | 4*2 6 | 4*2 3 | 2 3 4 | 5*3 | 6*2 1' | 2'*2 1' | 7 6 5 | 3*3 | 4 5 6 | 5 4 2 | 1*3 | 5*3"
    kB = "4 4 4 1 2m 2m 5 5 4 4 3m 6m 2m 5 1 5"
    g.bagian("1 4 1 5", None, lapis=("ukulele",))
    g.bagian(kA, A, "okarina", 60, ("ukulele", "bas"), 88)
    g.bagian(kB, B, "pianika", 60, ("ukulele", "bas", "wals", "perkusi"), 86)
    g.bagian(kA, A, "okarina", 72, ("ukulele", "bas", "perkusi", "kocok"), 84, kedua="marimba")
    g.bagian("6m 3m 4 1 6m 3m 2m 5", "1'/2 7/2 6 3 | 7/2 6/2 5 3 | 6/2 5/2 4 1 | 5*3 | 1'/2 7/2 6 3 | 7/2 6/2 5 7 | 6/2 5/2 4 2 | 5*3", "vibra", 60, ("wals", "bas", "segitiga"), 92)
    g.bagian(kA, A, "flute", 72, ("ukulele", "bas", "perkusi", "kocok", "karpet"), 86, kedua="okarina")
    return g


def kota():
    """Kota Ramai: jenaka dan sibuk, klarinet melompat-lompat."""
    g = Lagu(60, 124, 4, .05, 9)
    A1 = "5/2 0/2 5/2 6/2 5 3 | 1/2 2/2 3/2 1/2 2 0 | 4/2 0/2 4/2 5/2 4 2 | 7,/2 1/2 2/2 4/2 3 0"
    A2 = "5/2 0/2 5/2 6/2 5 3 | 1/2 2/2 3/2 5/2 6*2 | 5/2 4/2 3/2 2/2 4 7, | 1/2 5/2 3/2 5/2 1 0"
    kA1, kA2 = "1 1/5 2m 5/1", "1 1/4 5 1"
    B = "3'/2 0/2 1'/2 0/2 6 1' | 7/2 6/2 5/2 6/2 5*2 | 2'/2 0/2 7/2 0/2 5 7 | 6/2 5/2 4#/2 5/2 3*2 | 3'/2 0/2 1'/2 0/2 6 1' | 7/2 1'/2 2'/2 7/2 1'*2 | 6 5/2 4/2 3 2 | 5/2 5/2 6/2 7/2 5 0"
    kB = "6m 3m 5 1 6m 5/1 4/2m 5"
    g.bagian("1 6m 2m 5", None, lapis=("petik", "bas_jalan", "bongo"))
    g.bagian(kA1, A1, "klarinet", 60, ("petik", "bas_jalan", "bongo", "kocok"), 92)
    g.bagian(kA2, A2, "klarinet", 60, ("petik", "bas_jalan", "bongo", "kocok"), 94)
    g.bagian(kB, B, "marimba", 60, ("petik", "bas_jalan", "bongo", "kayu"), 106, kedua="pianika")
    g.bagian(kA1, A1, "suling", 72, ("ukulele", "bas_jalan", "perkusi", "tepuk", "kocok"), 88, kedua="klarinet")
    g.bagian(kA2, A2, "suling", 72, ("ukulele", "bas_jalan", "perkusi", "tepuk", "kocok"), 88, kedua="klarinet")
    g.bagian("4 1 5 6m 4 1 2 5", "6*2 1' 6 | 5/2 3/2 5 3*2 | 2/2 4/2 7 5*2 | 6*3 0 | 6*2 1' 6 | 5/2 6/2 5/2 3/2 1'*2 | 2/2 4#/2 6/2 1'/2 7 6 | 5*3 0", "pianika", 60, ("ukulele", "bas", "perkusi", "karpet"), 88)
    g.bagian(kA1, A1, "klarinet", 72, ("petik", "marimba", "bas_jalan", "perkusi", "tepuk", "kocok"), 86, kedua="pianika")
    g.bagian(kA2, A2, "klarinet", 72, ("petik", "marimba", "bas_jalan", "perkusi", "tepuk", "kocok"), 88, kedua="pianika")
    return g


def hujan():
    """Hujan Rintik: kotak musik dan tetes kalimba, hangat dan pelan."""
    g = Lagu(63, 84, 4, 0, 11)
    A1 = "3*1.5 2/2 3 5 | 6*2 5*2 | 4*1.5 3/2 4 6 | 5*3 0"
    A2 = "3*1.5 2/2 3 5 | 1'*2 6*2 | 5 4/2 3/2 2 3 | 1*3 0"
    kA1, kA2 = "1 6m 4 5", "1 6m/4 2m/5 1"
    B = "6 6/2 7/2 1'*2 | 7 5/2 6/2 7*2 | 6 4/2 5/2 6 1' | 5*3 0 | 4 4/2 5/2 6*2 | 5 3/2 5/2 1'*2 | 2 3/2 4/2 6 4 | 5*3 0"
    kB = "6m 3m 4 1 4 1 2m 5"
    g.bagian("1 6m 4 5", None, lapis=("tetes", "karpet"))
    g.bagian(kA1, A1, "kotak_musik", 72, ("tetes", "karpet"), 90)
    g.bagian(kA2, A2, "kotak_musik", 72, ("tetes", "karpet", "bas"), 90)
    g.bagian(kB, B, "flute", 60, ("gitar", "bas", "karpet", "segitiga"), 86)
    g.bagian(kA1, A1, "kalimba", 72, ("gitar", "bas", "karpet", "kocok"), 100, kedua="vibra")
    g.bagian(kA2, A2, "flute", 72, ("gitar", "bas", "karpet", "tetes"), 80, kedua="kotak_musik")
    return g


def pulang():
    """Pulang ke Garasi: santai, harmonika dan gitar di sore hari."""
    g = Lagu(57, 100, 4, .09, 13)
    A1 = "5,/2 1/2 3 2/2 1/2 3 | 5*2 3*2 | 4/2 4/2 6 5/2 4/2 3 | 2*3 0"
    A2 = "5,/2 1/2 3 2/2 1/2 3 | 5*2 6*2 | 5/2 4/2 3 2/2 3/2 2 | 1*3 0"
    kA1, kA2 = "1 1 4 5", "1 1/4 1/5 1"
    B = "6 6/2 5/2 4 6 | 5 5/2 4/2 3*2 | 4 4/2 3/2 2 4 | 3/2 4/2 5/2 3/2 1*2 | 6 6/2 5/2 4 6 | 5 1'/2 7/2 6*2 | 5/2 3/2 4/2 2/2 3 2 | 5*3 0"
    kB = "4 1 2m 1 4 1/6m 1/2m 5"
    g.bagian("1 4 1 5", None, lapis=("gitar", "kocok"))
    g.bagian(kA1, A1, "harmonika", 72, ("gitar", "bas", "kocok"), 84)
    g.bagian(kA2, A2, "harmonika", 72, ("gitar", "bas", "kocok"), 86)
    g.bagian(kB, B, "suling", 72, ("gitar", "ukulele", "bas", "perkusi", "kocok"), 88)
    g.bagian(kA1, A1, "harmonika", 72, ("gitar", "ukulele", "bas", "perkusi", "tepuk"), 84, kedua="suling")
    g.bagian(kA2, A2, "harmonika", 72, ("gitar", "ukulele", "bas", "perkusi", "tepuk"), 86, kedua="suling")
    g.bagian(kA1, "1'/2 0/2 5/2 6/2 5 3 | 5/2 3/2 2/2 3/2 1*2 | 6/2 0/2 4/2 5/2 6 1' | 7/2 6/2 5/2 4/2 2*2", "gitar", 72, ("ukulele", "bas_jalan", "kayu", "kocok"), 108)
    g.bagian(kA2, A2, "suling", 72, ("gitar", "ukulele", "bas", "perkusi", "tepuk", "kerincing"), 90, kedua="harmonika")
    return g


# --- Melodi domain publik (sumber dan tahun: ASSETS.md) ------------------------------------------------------------------

def bintang():
    """Ah! vous dirai-je, maman (lagu rakyat Prancis abad ke-18)."""
    g = Lagu(60, 104, 4, .06, 15)
    A = "1 1 5 5 | 6 6 5*2 | 4 4 3 3 | 2 2 1*2"
    B = "5 5 4 4 | 3 3 2*2 | 5 5 4 4 | 3 3 2*2"
    V = "1/2 3/2 1/2 3/2 5/2 3/2 5/2 3/2 | 6/2 4/2 6/2 1'/2 5*2 | 4/2 6/2 4/2 6/2 3/2 5/2 3/2 5/2 | 2/2 4/2 7,/2 2/2 1*2"
    kA, kB = "1 4/1 4/1 5/1", "1/4 1/5 1/4 1/5"
    g.bagian("1 5", None, lapis=("ukulele", "kocok"))
    for m, h, l, p in (("kotak_musik", None, ("ukulele", "kocok"), 72), ("suling", "pianika", ("ukulele", "bas", "perkusi", "kocok"), 72)):
        g.bagian(kA, A, m, p, l, 90, h)
        g.bagian(kB, B, m, p, l, 88, h)
        g.bagian(kA, A, m, p, l, 90, h)
    g.bagian(kA, V, "marimba", 72, ("petik", "bas_jalan", "kayu", "kocok"), 104)
    g.bagian(kB, B, "klarinet", 60, ("petik", "bas_jalan", "kayu", "marimba"), 88)
    g.bagian(kA, V, "marimba", 72, ("petik", "bas_jalan", "kayu", "tepuk"), 104, "lonceng")
    g.bagian(kA, A, "suling", 72, ("ukulele", "bas", "perkusi", "tepuk", "marimba"), 92, "siul")
    return g


def jakob():
    """Frère Jacques (kanon rakyat Prancis)."""
    g = Lagu(65, 112, 4, .05, 17)
    M = "1 2 3 1 | 1 2 3 1 | 3 4 5*2 | 3 4 5*2 | 5/2 6/2 5/2 4/2 3 1 | 5/2 6/2 5/2 4/2 3 1 | 1 5, 1*2 | 1 5, 1*2"
    K = "1 1 1 1 1 1 1 1"      # satu akor: kanon tidak pernah sumbang
    T2 = "0*4 | 0*4 | " + " | ".join(M.split(" | ")[:6])      # masuk dua birama kemudian (kanon)
    g.bagian("1/5 1/5", None, lapis=("marimba", "kocok"))
    g.bagian(K, M, "klarinet", 60, ("marimba", "kocok"), 92)
    g.bagian(K, M, "suling", 72, ("ukulele", "bas", "kocok"), 88, tirai=("klarinet", T2, 60, 78))
    g.bagian("6m 3m 4 1 6m 3m 2m 5", "1' 7/2 6/2 3*2 | 7 6/2 5/2 3*2 | 6 5/2 4/2 1 4 | 5*3 0 | 1' 7/2 6/2 3*2 | 7 6/2 5/2 3*2 | 4/2 5/2 6/2 4/2 2 4 | 5*3 0", "pianika", 60, ("petik", "bas", "bongo"), 86)
    g.bagian(K, M, "marimba", 72, ("ukulele", "bas_jalan", "perkusi", "kocok"), 104, tirai=("vibra", T2, 72, 76))
    g.bagian(K, M, "suling", 72, ("ukulele", "bas", "perkusi", "tepuk", "kocok"), 90, "pianika", ("lonceng", T2, 72, 74))
    return g


def gembira():
    """Tema Ode an die Freude (Beethoven, Simfoni No. 9, 1824)."""
    g = Lagu(62, 118, 4, 0, 19)
    A1 = "3 3 4 5 | 5 4 3 2 | 1 1 2 3 | 3*1.5 2/2 2*2"
    A2 = "3 3 4 5 | 5 4 3 2 | 1 1 2 3 | 2*1.5 1/2 1*2"
    B = "2 2 3 1 | 2 3/2 4/2 3 1 | 2 3/2 4/2 3 2 | 1 2 5,*2"
    kA1, kA2, kB = "1 5 1 1/5", "1 5 1 5/1", "5 5/1 5/3 6m/5"
    g.bagian("1 5", None, lapis=("petik", "kocok"))
    g.bagian(kA1, A1, "petik", 60, ("kocok", "bas"), 104)
    g.bagian(kA2, A2, "klarinet", 60, ("petik", "bas", "kocok"), 90)
    g.bagian(kB, B, "suling", 72, ("petik", "bas", "kocok", "marimba"), 88)
    g.bagian(kA2, A2, "suling", 72, ("petik", "bas", "kocok", "marimba"), 90, "klarinet")
    g.bagian(kA1, "3/2 5/2 3/2 5/2 4/2 5/2 5/2 1'/2 | 5/2 7/2 4/2 5/2 3/2 5/2 2/2 5/2 | 1/2 3/2 1/2 5/2 2/2 5/2 3/2 5/2 | 3/2 5/2 3/2 2/2 2*2", "gambang", 72, ("ukulele", "bas_jalan", "kayu"), 88)
    g.bagian(kA2, A2, "pianika", 60, ("ukulele", "bas", "perkusi", "kocok"), 90, "vibra")
    g.bagian(kB, B, "okarina", 72, ("ukulele", "bas", "perkusi", "karpet"), 88, "pianika")
    g.bagian(kA2, A2, "suling", 72, ("ukulele", "bas", "perkusi", "tepuk", "marimba", "karpet"), 94, "pianika")
    return g


def dayung():
    """Row, Row, Row Your Boat (Amerika, 1852; melodi yang dikenal kini: E. O. Lyte, 1881), birama 3/4."""
    g = Lagu(67, 150, 3, 0, 21)
    M = "1*3 | 1*3 | 1*2 2 | 3*3 | 3*2 2 | 3*2 4 | 5*3 | 5*3 | 1' 1' 1' | 5 5 5 | 3 3 3 | 1 1 1 | 5*2 4 | 3*2 2 | 1*3 | 1*2 0"
    K = "1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1"      # satu akor: kanon tidak pernah sumbang
    T2 = "0*3 | 0*3 | 0*3 | 0*3 | " + " | ".join(M.split(" | ")[:12])
    g.bagian("1 1 5 1", None, lapis=("ukulele",))
    g.bagian(K, M, "okarina", 60, ("ukulele", "bas"), 90)
    g.bagian(K, M, "suling", 60, ("ukulele", "bas", "perkusi", "wals"), 88, tirai=("marimba", T2, 60, 84))
    g.bagian("4 1 5 1 4 1 2 5", "6*2 1' | 5*3 | 4 3 2 | 3*3 | 6*2 1' | 5*2 3 | 2 4# 6 | 5*3", "pianika", 60, ("wals", "bas", "kerincing"), 86)
    g.bagian(K, M, "vibra", 72, ("wals", "bas", "perkusi", "kocok"), 90, tirai=("klarinet", T2, 60, 74))
    g.bagian(K, M, "suling", 72, ("ukulele", "bas", "perkusi", "kocok", "karpet"), 86, "okarina", ("marimba", T2, 60, 84))
    return g


LAGU = {f.__name__: f for f in (berangkat, pagi, ombak, kota, hujan, pulang, bintang, jakob, gembira, dayung)}


# --- Perender ---------------------------------------------------------------------------------------------------------------

class Synth:
    def __init__(self, sf2):
        f = self.f = ct.CDLL("libfluidsynth.so.3")
        for n in ("new_fluid_settings", "new_fluid_synth"):
            getattr(f, n).restype = ct.c_void_p
        f.fluid_settings_setnum.argtypes = [ct.c_void_p, ct.c_char_p, ct.c_double]
        f.fluid_settings_setint.argtypes = [ct.c_void_p, ct.c_char_p, ct.c_int]
        f.new_fluid_synth.argtypes = [ct.c_void_p]
        f.fluid_synth_sfload.argtypes = [ct.c_void_p, ct.c_char_p, ct.c_int]
        f.fluid_synth_program_select.argtypes = [ct.c_void_p] + [ct.c_int] * 4
        f.fluid_synth_cc.argtypes = f.fluid_synth_noteon.argtypes = [ct.c_void_p] + [ct.c_int] * 3
        f.fluid_synth_noteoff.argtypes = [ct.c_void_p] + [ct.c_int] * 2
        f.fluid_synth_write_float.argtypes = [ct.c_void_p, ct.c_int, ct.c_void_p, ct.c_int, ct.c_int, ct.c_void_p, ct.c_int, ct.c_int]
        f.delete_fluid_synth.argtypes = f.delete_fluid_settings.argtypes = [ct.c_void_p]
        s = self.set = f.new_fluid_settings()
        for n, v in (("synth.gain", .42), ("synth.sample-rate", float(SR)), ("synth.reverb.room-size", .42), ("synth.reverb.damp", .45), ("synth.reverb.width", .8), ("synth.reverb.level", .34), ("synth.chorus.level", .6)):
            f.fluid_settings_setnum(s, n.encode(), v)
        f.fluid_settings_setint(s, b"synth.midi-channels", 32)
        f.fluid_settings_setint(s, b"synth.polyphony", 512)
        self.y = f.new_fluid_synth(s)
        self.sf = f.fluid_synth_sfload(self.y, sf2.encode(), 1)
        assert self.sf >= 0, "soundfont tidak terbuka"

    def main(self, g, peran=None):
        f, y = self.f, self.y
        kanal = {}
        for e in g.ev:
            if e[2] not in kanal:
                kanal[e[2]] = 9 if e[2] == "perkusi" else [i for i in range(32) if i != 9 and i not in kanal.values()][0]
        for n, c in kanal.items():
            pr, vol, pan = (0, 88, 64) if n == "perkusi" else ALAT[n]
            assert f.fluid_synth_program_select(y, c, self.sf, 128 if n == "perkusi" else 0, pr) == 0, n
            for k, v in ((7, vol), (10, pan), (91, 26 if n == "bas" else 46), (93, 0)):
                f.fluid_synth_cc(y, c, k, v)
        dt = 60.0 / g.bpm
        pj = g.t * dt
        ev = []
        for putar in range(2):
            for t, p, n, mm, v, pr in g.ev:
                if peran is not None and pr != peran:
                    continue
                a = max(0.0, t * dt + putar * pj + g.R.gauss(0, .004))
                ev.append((a, 1, kanal[n], mm, v))
                ev.append((a + max(.05, p * dt), 0, kanal[n], mm, 0))
        ev.sort(key=lambda e: (e[0], e[1]))
        N = int(round(pj * 2 * SR))
        L, Rr = np.zeros(N, "float32"), np.zeros(N, "float32")
        x = 0
        for e in ev + [(pj * 2, -1, 0, 0, 0)]:
            i = min(N, int(e[0] * SR))
            if i > x:
                f.fluid_synth_write_float(y, i - x, L[x:].ctypes.data, 0, 1, Rr[x:].ctypes.data, 0, 1)
                x = i
            if e[1] == 1:
                f.fluid_synth_noteon(y, *e[2:5])
            elif e[1] == 0:
                f.fluid_synth_noteoff(y, e[2], e[3])
        return np.stack([L[N // 2:], Rr[N // 2:]], 1)

    def tutup(self):
        self.f.delete_fluid_synth(self.y)
        self.f.delete_fluid_settings(self.set)


def pulas(x):
    """Untuk speaker HP (melingkar, jadi sambungan tetap mulus): potong bas dalam, angkat sedikit kejernihan, redam di atas 11 kHz."""
    n = len(x)
    f = np.maximum(np.fft.rfftfreq(n, 1 / SR), 1)
    h = 1 / np.sqrt(1 + (65 / f) ** 6)
    h *= 1 + .65 / (1 + (2300 / f) ** 4)
    h *= 1 / np.sqrt(1 + (f / 11000) ** 4)
    return np.fft.irfft(np.fft.rfft(x, axis=0) * h[:, None], n, axis=0)


def ratakan(x):
    """Bagian pelan dinaikkan perlahan (jendela 3 detik, melingkar) supaya tetap terdengar di atas suara mesin."""
    n = len(x)
    f = np.fft.rfftfreq(n, 1 / SR)
    halus = lambda y, d: np.fft.irfft(np.fft.rfft(y) * np.exp(-(f * d) ** 2 * 2), n)
    e = np.sqrt(np.maximum(halus((x ** 2).mean(1), 3.0), 1e-9))
    q = (np.sqrt((x ** 2).mean()) / e) ** .65
    return x * halus(np.clip(q, .6, 3.2), 1.0)[:, None]


def keras(p):
    r = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", p, "-af", "ebur128=peak=true", "-f", "null", "-"], capture_output=True, text=True).stderr
    r = r[r.rindex("Summary"):]
    return tuple(float(re.search(k + r":\s+(-?[\d.]+)", r)[1]) for k in ("I", "LRA", "Peak"))


def tulis(p, x):
    with wave.open(p, "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x.clip(-1, 1) * 32767).astype("<i2").tobytes())


if __name__ == "__main__":
    SF, OUT, PILIH = sys.argv[1], sys.argv[2], sys.argv[3:]
    os.makedirs(OUT, exist_ok=True)
    for n, f in LAGU.items():
        if PILIH and n not in PILIH:
            continue
        s = Synth(SF)
        g = f()
        a, b = [pulas(s.main(g, q)) for q in (1, 0)]      # melodi dan pengiring terpisah
        s.tutup()
        o, naik = [], np.ones(len(a))
        for t0, t1, ada in g.batas:        # melodi dibuat sekitar 4 dB di atas pengiring di tiap bagian
            i0, i1 = [int(t * 60 / g.bpm * SR) for t in (t0, t1)]
            if ada:
                d = 10 * np.log10((a[i0:i1] ** 2).mean() / (b[i0:i1] ** 2).mean())
                naik[i0:i1] = 10 ** (np.clip(4 - d, -6, 9) / 20)
                o.append("%+.0f" % d)
        w = np.exp(-(np.fft.rfftfreq(len(a), 1 / SR) * .25) ** 2 * 2)
        x = ratakan(a * np.fft.irfft(np.fft.rfft(naik) * w, len(a))[:, None] + b)
        if os.environ.get("JC_CEK"):       # imbangan asal melodi terhadap pengiring per bagian (dB)
            print("%-10s melodi-pengiring dB: %s" % (n, " ".join(o)), flush=True)
        t = f"/tmp/jc_musik_{n}.wav"
        tulis(t, x / np.abs(x).max() * .5)
        i0 = keras(t)[0]
        x = x / np.abs(x).max() * .5 * 10 ** ((-18 - i0) / 20)      # -18 LUFS
        y = np.abs(x)
        x = np.where(y > .62, np.sign(x) * (.62 + .17 * np.tanh((y - .62) / .17)), x)      # puncak dibulatkan halus, tidak pernah klip
        tulis(t, x)
        o = f"{OUT}/{n}.ogg"
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", t, "-c:a", "libvorbis", "-q:a", "4", "-map_metadata", "-1", o], check=True)
        os.remove(t)
        i, lra, pk = keras(o)
        sp = np.abs(np.fft.rfft(x.mean(1))) ** 2
        fr = np.fft.rfftfreq(len(x), 1 / SR)
        b = [sp[(fr >= lo) & (fr < hi)].sum() / sp.sum() * 100 for lo, hi in ((0, 200), (200, 800), (800, 2500), (2500, 6000), (6000, 22050))]
        sb = np.abs(x[0] - x[-1]).max() / np.percentile(np.abs(np.diff(x, axis=0)), 99.5)      # < 1,5: loncatan sambungan setara gerak biasa
        print("%-10s %5.1f dtk  %5.1f LUFS  LRA %4.1f  puncak %5.1f dB  pita%% %s  sambungan %.2f  %d KB" % (n, len(x) / SR, i, lra, pk, " ".join("%4.1f" % q for q in b), sb, os.path.getsize(o) // 1024), flush=True)
