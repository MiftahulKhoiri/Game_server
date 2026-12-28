"""Zirah & kain buatan sendiri: panel kisi mengikuti badan (sinar ke permukaan), petak UV persegi per panel, tebal dan bibir tepi."""
from orang_dasar import *
from mathutils.bvhtree import BVHTree
from mathutils import Vector


class Kulitan:
    """Permukaan badan (atau badan + pakaian) untuk ditembak sinar."""

    def __init__(self, *bg):
        V, F = [], []
        for q in bg:
            k = len(V); V += [tuple(p) for p in q.v]; F += [tuple(i + k for i in f) for f in q.f]
        self.t = BVHTree.FromPolygons(V, F)

    def luar(self, c, d, R):
        """Jari-jari permukaan terluar dari pusat c ke arah d (ditembak dari luar)."""
        h = self.t.ray_cast(Vector(c + d * R), Vector(-d), R)
        return R - h[3] if h[0] else np.nan


def bagian_badan(b, tulang, amb=.5):
    ix = [IDX[t] for t in tulang]
    return b.kulit(lambda c, f: b.W[list(f)][:, ix].sum(1).mean() > amb)


def isi_bolong(r):
    """Isi nan pada kisi jari-jari dari tetangga."""
    r = r.copy()
    if np.isnan(r).all():
        return np.full_like(r, .1)
    for _ in range(200):
        m = np.isnan(r)
        if not m.any():
            break
        p = np.pad(r, 1, mode="edge")
        t = np.stack([p[:-2, 1:-1], p[2:, 1:-1], p[1:-1, :-2], p[1:-1, 2:]])
        with np.errstate(all="ignore"):
            import warnings
            with warnings.catch_warnings():
                warnings.simplefilter("ignore"); a = np.nanmean(t, 0)
        r[m] = a[m]
    return r


def ratakan(r, n, lingkar=False):
    for _ in range(n):
        p = np.pad(r, ((1, 1), (0, 0)), mode="edge")
        q = np.concatenate([r[:, -1:], r, r[:, :1]], 1) if lingkar else np.pad(r, ((0, 0), (1, 1)), mode="edge")
        r = r * .4 + (p[:-2] + p[2:]) * .15 + (q[:, :-2] + q[:, 2:]) * .15
    return r


class Panel:
    """Kumpulan panel satu set; semua petak UV disusun ke satu lapisan tekstur."""

    def __init__(self, b, dasar):
        self.b, self.dasar, self.isi, self.petak = b, dasar, [], {}

    def tabung(self, kulit, P0, P1, depan, ts, ph0, ph1, nu, lepas=.01, bentuk=None, tebal=.004, mat="baja", nama="", R=.45, halus=3, bobot=None, lingkar=False, maks=None, pusat=None, cermin=False, info=None, tepi=.006, bbahan=None):
        """Kisi mengelilingi sumbu P0->P1. ts: posisi sepanjang sumbu (0..1, boleh di luar); ph0/ph1: sudut (derajat; 0 = arah `depan`), angka atau fungsi(v).
        bentuk(u -1..1, v 0..1, sudut) -> tambahan jari-jari (m)."""
        P0, P1 = np.asarray(P0, float), np.asarray(P1, float)
        ax = u(P1 - P0); dp = u(np.asarray(depan, float) - ax * (np.asarray(depan, float) @ ax)); sm = np.cross(ax, dp)
        nv = len(ts)
        r, D, C = np.zeros((nv, nu)), np.zeros((nv, nu, 3)), np.zeros((nv, 3))
        SU = np.zeros((nv, nu))
        for i, t in enumerate(ts):
            v = i / (nv - 1)
            c = P0 + (P1 - P0) * t
            if pusat is not None:
                c = pusat(c)
            C[i] = c
            a0, a1 = (ph0(v) if callable(ph0) else ph0), (ph1(v) if callable(ph1) else ph1)
            for j in range(nu):
                s = math.radians(a0 + (a1 - a0) * j / (nu - 1)); SU[i, j] = s
                d = dp * math.cos(s) + sm * math.sin(s)
                D[i, j] = d; r[i, j] = kulit.luar(c, d, R)
        if maks is not None:
            r[r > maks] = np.nan
        r = ratakan(isi_bolong(r), halus, lingkar) + lepas
        if bentuk is not None:
            for i in range(nv):
                for j in range(nu):
                    r[i, j] += bentuk(2 * j / (nu - 1) - 1, i / (nv - 1), SU[i, j])
        P = C[:, None] + D * r[..., None]
        return self.kisi(P, tebal, mat, nama, bobot, lingkar, cermin, info, tepi)

    def kisi(self, P, tebal=.004, mat="baja", nama="", bobot=None, lingkar=False, cermin=False, info=None, tepi=.006, dua_sisi=False):
        """P[nv, nu, 3] -> panel. Petak UV sesuai ukuran nyata; bibir ke dalam setebal `tebal`."""
        nv, nu = P.shape[:2]
        W = np.linalg.norm(np.diff(P, axis=1), axis=2).sum(1).max(); H = np.linalg.norm(np.diff(P, axis=0), axis=2).sum(0).max()
        su = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=1), axis=2).mean(0))]); su /= su[-1]
        sv = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=2).mean(1))]); sv /= max(sv[-1], 1e-9)
        v = list(P.reshape(-1, 3)); f, uv = [], []
        g = lambda i, j: i * nu + j
        q = lambda i, j: (su[j], 1 - sv[i])
        # arah luar
        ct = P.reshape(-1, 3).mean(0)
        n = np.cross(P[1:, :-1] - P[:-1, :-1], P[:-1, 1:] - P[:-1, :-1])
        ref = P - (P.mean(1, keepdims=True) - 0)
        balik = getattr(self, "_balik", None)
        luar = (n * (P[:-1, :-1] - self._pusat(P))).sum() > 0
        if balik is not None:
            luar = balik
        for i in range(nv - 1):
            for j in range(nu - 1):
                k = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]
                if not luar:
                    k = k[::-1]
                f.append(tuple(g(*x) for x in k)); uv.append([q(*x) for x in k])
        if tebal:
            bg = Bagian(P.reshape(-1, 3), f, uv, None)
            N = normal(bg.v, segitiga(f)[0], True)
            tp = [(0, j) for j in range(nu)] + [(i, nu - 1) for i in range(1, nv)] + [(nv - 1, j) for j in range(nu - 2, -1, -1)] + [(i, 0) for i in range(nv - 2, 0, -1)]
            if lingkar:
                tp = None
            putar_ = [tp + [tp[0]]] if tp else [[(0, j) for j in range(nu)], [(nv - 1, j) for j in range(nu - 1, -1, -1)]]
            for lp in putar_:
                a = len(v); bas = len(v)
                for (i, j) in lp:
                    v.append(P[i, j] - N[g(i, j)] * tebal)
                e = .004
                for k in range(len(lp) - 1):
                    A, B_ = lp[k], lp[k + 1]
                    sudut = [g(*A), g(*B_), bas + k + 1, bas + k]
                    dalam = lambda x: (x[0] + (.5 - x[0]) * .03, x[1] + (.5 - x[1]) * .03)
                    t = [q(*A), q(*B_), dalam(q(*B_)), dalam(q(*A))]
                    if luar:
                        sudut, t = sudut[::-1], t[::-1]
                    f.append(tuple(sudut)); uv.append(t)
        bg = Bagian(np.array(v), f, uv, None)
        ikat(bg, self.dasar)
        if bobot is not None:
            w = np.zeros((len(bg.v), NB))
            if callable(bobot):
                for i in range(len(bg.v)):
                    for t, x in bobot(bg.v[i], i // nu / (nv - 1) if i < nv * nu else .5).items():
                        w[i, IDX[t]] = x
            else:
                for t, x in bobot.items():
                    w[:, IDX[t]] = x
            bg.w = w / w.sum(1, keepdims=True)
        bg.mat = [mat] * len(bg.f)
        bg.nama = nama
        self.isi.append((bg, max(W, .01), max(H, .01), nama, mat, info or {}))
        return bg

    def _pusat(self, P):
        return P[:-1, :].mean(1, keepdims=True) * 1.0 if np.linalg.norm(P[0].mean(0) - P[0, 0]) > .004 else P.reshape(-1, 3).mean(0)

    def cerminkan(self, bg, nama):
        """Panel kiri -> kanan, memakai petak yang sama."""
        i = next(k for k, x in enumerate(self.isi) if x[0] is bg)
        q = Bagian(bg.v * [-1, 1, 1], [f[::-1] for f in bg.f], [t[::-1] for t in bg.uv], tukar(bg.w))
        q.morf = {m: d * [-1, 1, 1] for m, d in bg.morf.items()}
        q.mat, q.nama = bg.mat, nama
        self.isi.append((q, None, None, nama, i, None))
        return q

    def susun(self, uk=1024, pinggir=3, tata=None, kunci=None):
        """Rak petak: semua panel ke satu lapisan persegi. -> daftar petak piksel (nama, x, y, w, h, W, H, mat, info)."""
        it = [(k, x[1], x[2]) for k, x in enumerate(self.isi) if x[1] is not None]
        lo, hi = 50, 6000
        def coba(s):
            y = x = tinggi = 0; ht = {}
            for k, W, H in sorted(it, key=lambda q: -q[2]):
                w, h = int(W * s) + 2 * pinggir, int(H * s) + 2 * pinggir
                if w > uk: return None
                if x + w > uk: x, y, tinggi = 0, y + tinggi, 0
                if y + h > uk: return None
                ht[k] = (x + pinggir, y + pinggir, w - 2 * pinggir, h - 2 * pinggir); x += w; tinggi = max(tinggi, h)
            return ht
        for _ in range(26):
            m = (lo + hi) / 2
            if coba(m): lo = m
            else: hi = m
        ht = coba(lo); self.skala = lo
        if tata is not None:            # tata letak pria dipakai lagi untuk wanita: satu lapisan tekstur untuk keduanya
            if tata.get(kunci): ht = tata[kunci]
            else: tata[kunci] = ht
        out = []
        for k, x in enumerate(self.isi):
            bg = x[0]
            j = k if x[1] is not None else x[4]
            X, Y, w, h = ht[j]
            bg.uv = [[((X + .5 + a * (w - 1)) / uk, 1 - (Y + .5 + (1 - c) * (h - 1)) / uk) for a, c in t] for t in bg.uv]
            if j == k:
                out.append((x[3], X, Y, w, h, x[1], x[2], x[4], x[5]))
        return gabung_mat([x[0] for x in self.isi]), out


def tukar(w):
    w = w.copy()
    for t in TULANG:
        if t.endswith(".l"):
            a, b = IDX[t], IDX[t[:-1] + "r"]; w[:, [a, b]] = w[:, [b, a]]
    return w


def gabung_mat(bg):
    q = gabung(*bg); q.mat = [m for b in bg for m in b.mat]
    return q
