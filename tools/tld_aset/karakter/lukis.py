"""Pelukis tekstur PBR busana (numpy): baja, kulit, kain, wol, rantai, lamela, bulu, kayu, emas. Masukan: mesh + UV; keluaran albedo+topeng warna, normal, ORM.
Albedo bagian bertopeng warna = abu 0,5 (dikali 2 x warna di shader); renderer Compatibility bekerja di ruang sRGB."""
import numpy as np
from scipy.ndimage import map_coordinates, distance_transform_edt, gaussian_filter
from inti import segitiga, normal

_L = np.random.default_rng(11).random((48, 48, 48)).astype("f4")


def bising(p, f, okt=4, benih=0.0, geser=.5):
    """Derau 3D halus (-1..1), menyambung di semua jahitan."""
    out, a, s = np.zeros(p.shape[:-1], "f4"), 1.0, 0.0
    for k in range(okt):
        q = np.moveaxis(p * f * 2 ** k + benih + 17.3 * k, -1, 0) % 48
        out += a * map_coordinates(_L, q.reshape(3, -1), order=1, mode="grid-wrap").reshape(out.shape); s += a; a *= geser
    return (out / s - .5) * 2.6


class Kanvas:
    def __init__(self, bg, uk=1024, ao=None):
        T, U = segitiga(bg.f, bg.uv)
        mt = getattr(bg, "mat", None) or ["kain"] * len(bg.f)
        self.nm = sorted(set(mt)); no = {m: i for i, m in enumerate(self.nm)}
        tm = np.array([no[mt[i]] for i, f in enumerate(bg.f) for _ in range(len(f) - 2)])
        self.uk = uk
        self.pos = np.zeros((uk, uk, 3), "f4"); self.n = np.zeros((uk, uk, 3), "f4"); self.ao = np.ones((uk, uk), "f4"); self.id = np.full((uk, uk), -1, int); self.mpt = np.full((uk, uk), .001, "f4")
        N = normal(bg.v, T)
        ao = np.ones(len(bg.v)) if ao is None else ao
        P = U * [uk, -uk] + [0, uk] - .5
        for k in range(len(T)):
            p = P[k]; x0, y0 = np.maximum(np.floor(p.min(0)).astype(int), 0); x1, y1 = np.minimum(np.ceil(p.max(0)).astype(int), uk - 1)
            if x1 < x0 or y1 < y0: continue
            d = (p[1, 1] - p[2, 1]) * (p[0, 0] - p[2, 0]) + (p[2, 0] - p[1, 0]) * (p[0, 1] - p[2, 1])
            if abs(d) < 1e-9: continue
            Y, X = np.mgrid[y0:y1 + 1, x0:x1 + 1]
            a = ((p[1, 1] - p[2, 1]) * (X - p[2, 0]) + (p[2, 0] - p[1, 0]) * (Y - p[2, 1])) / d
            b = ((p[2, 1] - p[0, 1]) * (X - p[2, 0]) + (p[0, 0] - p[2, 0]) * (Y - p[2, 1])) / d
            c = 1 - a - b; m = (a >= -.02) & (b >= -.02) & (c >= -.02)
            if not m.any(): continue
            yy, xx = Y[m], X[m]; B = np.stack([a[m], b[m], c[m]], 1)
            self.pos[yy, xx] = B @ bg.v[T[k]]; self.n[yy, xx] = B @ N[T[k]]; self.ao[yy, xx] = B @ ao[T[k]]; self.id[yy, xx] = tm[k]
            v = bg.v[T[k]]; A3 = np.linalg.norm(np.cross(v[1] - v[0], v[2] - v[0])); self.mpt[yy, xx] = min(max(np.sqrt(A3 / abs(d)), 2.5e-4), 5e-3)
        self.isi = self.id >= 0
        self.h = np.zeros((uk, uk), "f4"); self.rgb = np.full((uk, uk, 3), .5, "f4"); self.kasar = np.full((uk, uk), .8, "f4"); self.logam = np.zeros((uk, uk), "f4"); self.topeng = np.zeros((uk, uk), "f4"); self.pd = np.zeros((uk, uk), "f4")
        self.tepi = np.zeros((uk, uk), "f4")
        for i in range(len(self.nm)):
            m = self.id == i
            self.tepi = np.where(m, distance_transform_edt(np.pad(m, 1))[1:-1, 1:-1] * self.mpt, self.tepi)     # jarak ke tepi panel (m)

    def m(self, nama):
        return self.id == self.nm.index(nama) if nama in self.nm else np.zeros((self.uk, self.uk), bool)

    def isi_(self, m, rgb, kasar, logam=0.0, topeng=0.0, h=None):
        for a, v in ((self.kasar, kasar), (self.logam, logam), (self.topeng, topeng)):
            a[m] = v[m] if isinstance(v, np.ndarray) else v
        self.rgb[m] = rgb[m] if isinstance(rgb, np.ndarray) and rgb.ndim == 3 else rgb
        if h is not None: self.h[m] += h[m]

    # --- bahan ---
    def baja(self, m, warna=(.60, .62, .65), topeng=1.0, kusam=.5, penyok=.0010, bibir=True, goresan=1.0):
        """Baja tempa: penyok lembut, goresan, tepi terpoles, karat gelap di sela. Warna dasar abu 0,5 bila bertopeng."""
        p = self.pos
        d = bising(p, 28, 3, 3); hal = bising(p, 240, 2, 9); ar = p.copy(); ar[..., 1] *= .06
        gr = np.clip(bising(ar, 900, 1, 5) - .55, 0, 1) + np.clip(bising(p * [.05, 1, .05], 700, 1, 6) - .7, 0, 1)
        kot = np.clip(bising(p, 14, 4, 21) * .8 + .15, 0, 1); sela = np.clip(1 - self.ao * 1.15, 0, 1)
        L = .52 + .05 * d + .035 * hal + .16 * gr * goresan - .13 * kot - .26 * sela
        poles = np.exp(-(self.tepi / .0035) ** 2); L += .22 * poles * (1 - sela)
        base = np.array(warna, "f4") / np.mean(warna)
        rgb = L[..., None] * base * (1 - .10 * kot[..., None] * np.array([-.4, .15, .5]))
        self.isi_(m, np.clip(rgb, .04, .98), np.clip(kusam - .10 * poles + .16 * kot + .05 * hal - .05 * d, .2, .95), 1.0, topeng, penyok * d * 1.2 - .00025 * gr)
        if bibir: self.bibir(m)

    def bibir(self, m, lebar=.0075, tinggi=.0022):
        """Bibir gulung di tepi panel."""
        t = self.tepi
        self.h[m] += (tinggi * np.exp(-((t - lebar * .55) / (lebar * .38)) ** 2))[m]
        al = np.exp(-((t - lebar * 1.35) / .0016) ** 2)
        self.rgb[m] *= (1 - .38 * al[m])[:, None]; self.kasar[m] = np.clip(self.kasar[m] + .15 * al[m], 0, 1)

    def garis(self, m, jarak, lebar=.0016, dalam=.0012, warna=None, gelap=.45):
        """Alur gravir pada jarak tertentu dari tepi."""
        g = np.exp(-((self.tepi - jarak) / lebar) ** 2)
        self.h[m] -= dalam * g[m]
        if warna is None: self.rgb[m] *= (1 - gelap * g[m])[:, None]
        else:
            k = np.clip(g * 1.4, 0, 1)[m][:, None]; self.rgb[m] = self.rgb[m] * (1 - k) + np.array(warna) * k; self.topeng[m] *= 1 - k[:, 0]

    def pita(self, m, a, b, warna, logam=1.0, kasar=.35, tinggi=.0012):
        """Lis berwarna antara jarak a..b dari tepi (mis. tepian emas)."""
        k = np.clip((self.tepi - a) / .0012 + .5, 0, 1) * np.clip((b - self.tepi) / .0012 + .5, 0, 1); k = np.where(m, k, 0)
        d = bising(self.pos, 160, 2, 4)
        self.tempel(k, np.array(warna) * (1 + .12 * d[..., None]) * (.6 + .4 * self.ao[..., None]), kasar + .1 * d, logam); self.h += tinggi * k

    def tempel(self, k, rgb, kasar, logam=0.0, topeng=0.0):
        self.rgb = self.rgb * (1 - k[..., None]) + rgb * k[..., None]
        for a, v in ((self.kasar, kasar), (self.logam, logam), (self.topeng, topeng)):
            a[:] = a * (1 - k) + v * k

    def paku(self, titik, r=.0045, warna=None, tinggi=None):
        """Paku keling pada koordinat piksel (x, y); r dalam meter."""
        for x, y in titik:
            xi, yi = int(np.clip(x, 0, self.uk - 1)), int(np.clip(y, 0, self.uk - 1))
            if not self.isi[yi, xi]: continue
            R = r / self.mpt[yi, xi]; n = int(R * 2) + 2
            y0, y1, x0, x1 = max(yi - n, 0), min(yi + n, self.uk), max(xi - n, 0), min(xi + n, self.uk)
            Y, X = np.mgrid[y0:y1, x0:x1]; q = np.hypot(X - x, Y - y) / max(R, 1)
            k = np.clip((1 - q) * R + .5, 0, 1); s = (slice(y0, y1), slice(x0, x1))
            self.h[s] = np.where(q < 1, self.h[yi, xi] + (tinggi or r * .55) * np.sqrt(np.clip(1 - q ** 2, 0, 1)), self.h[s])
            cin = np.exp(-((q - 1.25) / .28) ** 2)
            self.rgb[s] *= (1 - .45 * cin)[..., None]
            if warna is not None:
                self.rgb[s] = self.rgb[s] * (1 - k[..., None]) + np.array(warna) * k[..., None]; self.topeng[s] *= 1 - k; self.logam[s] = np.maximum(self.logam[s], k); self.kasar[s] = self.kasar[s] * (1 - k) + .32 * k
            else: self.rgb[s] = np.clip(self.rgb[s] * (1 + .25 * k)[..., None], 0, 1)

    def kulit(self, m, warna=(.36, .23, .14), topeng=0.0, jahit=True, usang=1.0, tebal=1.0):
        p = self.pos
        g = bising(p, 260, 3, 31); k = np.abs(bising(p, 70, 3, 33)); lb = bising(p, 9, 4, 35); sela = np.clip(1 - self.ao * 1.1, 0, 1)
        L = 1 + .16 * lb * usang + .10 * g - .30 * np.exp(-(k / .06) ** 2) * .6 - .55 * sela + .30 * usang * np.exp(-(self.tepi / .006) ** 2)
        base = np.array([.5, .5, .5] if topeng else warna, "f4")
        self.isi_(m, np.clip(L[..., None] * base, .02, 1), np.clip(.62 - .10 * lb + .08 * g, .3, .95), 0, topeng, (.0004 * g - .0007 * np.exp(-(k / .07) ** 2)) * tebal)
        if jahit: self.jahitan(m)

    def jahitan(self, m, jarak=.009, warna=(.72, .60, .42), langkah=.0085):
        t = self.tepi; g = np.exp(-((t - jarak) / .0013) ** 2)
        gy, gx = np.gradient(gaussian_filter(t, 1.5)); yy, xx = np.mgrid[0:self.uk, 0:self.uk]
        s = (-gy * xx + gx * yy) / (np.hypot(gx, gy) + 1e-9) * self.mpt
        b = (np.sin(s / langkah * 2 * np.pi) > -.35) * g
        self.h[m] += (-.0009 * np.exp(-((t - jarak) / .003) ** 2) + .0012 * b)[m]
        k = np.where(m, np.clip(b * 1.5, 0, 1), 0)
        self.rgb = self.rgb * (1 - .75 * k[..., None]) + np.array(warna) * .75 * k[..., None]; self.topeng *= 1 - .75 * k

    def kain(self, m, warna=None, topeng=1.0, anyam=.0022, lipat=1.0, kasar=.88, wol=0.0, L0=1.0, jahit=True):
        """Kain tenun: anyaman, serat, lipatan halus, debu di bawah, pudar di tonjolan."""
        p = self.pos
        a = 2 * np.pi / anyam; th = np.arctan2(p[..., 0], p[..., 2] + .02); r = .13
        w = np.sin(p[..., 1] * a) * np.sin((th * r) * a)
        sr = bising(p * [1, .25, 1], 320, 2, 41); lb = bising(p, 7, 4, 43); lp = bising(p * [1, .32, 1], 16, 3, 45); wl = bising(p, 420, 3, 47)
        sela = np.clip(1 - self.ao * 1.12, 0, 1)
        kot = np.clip(bising(p, 5, 4, 49) * .9 - .1, 0, 1); L = L0 * (1 + .09 * w * (1 - wol) + .13 * sr + .17 * lb + .22 * lp * lipat + .16 * wl * wol - .22 * kot - .70 * sela + .10 * np.exp(-(self.tepi / .004) ** 2))
        base = np.array([.5, .5, .5] if warna is None else warna, "f4")
        self.isi_(m, np.clip(L[..., None] * base, .02, 1), kasar, 0, topeng if warna is None else 0.0, .00022 * w * (1 - wol) + .0046 * lp * lipat + .0006 * wl * wol + .0002 * sr)
        if jahit:
            g = np.exp(-((self.tepi - .012) / .0014) ** 2)[m]; self.h[m] -= .0010 * g; self.rgb[m] *= (1 - .22 * g)[:, None]

    def tikar(self, m, uv=None, s=.045, dalam=.004):
        """Jahitan belah ketupat (gambeson)."""
        p = self.pos; th = np.arctan2(p[..., 0], p[..., 2] + .02) * .15
        a, b = (th + p[..., 1] * .8) / s, (th - p[..., 1] * .8) / s
        q = np.minimum(np.abs(a - np.round(a)), np.abs(b - np.round(b))) * 2
        self.h[m] += (dalam * np.sqrt(np.clip(q, 0, 1)))[m]; self.rgb[m] *= (1 - .35 * np.exp(-(q / .10) ** 2))[m][:, None]

    def rantai(self, m, s=.0085, warna=(.50, .51, .53), topeng=0.0):
        """Zirah rantai: cincin bertaut."""
        p = self.pos; th = np.arctan2(p[..., 0], p[..., 2] + .02) * .16
        def cin(x, y):
            q = np.hypot((x - np.round(x)) * 1.0, (y - np.round(y)) * 1.0); return np.clip(1 - np.abs(q - .36) / .13, 0, 1)
        sx, sy = self._param_lengan(p, m)
        a, b = sx / s, sy / s; k = np.maximum(cin(a, b), cin(a + .5, b + .5) * .92)
        sela = np.clip(1 - self.ao * 1.1, 0, 1); lb = bising(p, 11, 3, 51)
        L = (.14 + .95 * k) * (1 - .5 * sela) * (1 + .12 * lb)
        self.isi_(m, np.clip(L[..., None] * np.array(warna), .02, 1), .42 + .25 * (1 - k), .25 + .75 * k, topeng, .0014 * k)

    def _param_lengan(self, p, m):
        """Koordinat permukaan kasar (m): melingkar x tegak; lengan memakai sumbu lengan."""
        x, y, z = p[..., 0], p[..., 1], p[..., 2]
        th = np.arctan2(x, z + .02) * .15
        a = np.abs(x); lg = a > .235; e = (a - y * 1.0) / 1.414; f = np.arctan2(z, (a + y - 1.62) / 1.414) * .055
        return np.where(lg, f, th), np.where(lg, e, y)

    def bulu(self, m, warna=(.40, .30, .21), panjang=.02):
        """Bulu hewan: helai menurun."""
        p = self.pos; q = p * np.array([1, .10, 1]) + .006 * np.stack([bising(p, 40, 2, 61)] * 3, -1)
        a = bising(q, 420, 2, 63); b = bising(p * [1, .3, 1], 60, 3, 65); lb = bising(p, 10, 3, 67); sela = np.clip(1 - self.ao * 1.05, 0, 1)
        L = 1 + .55 * a + .25 * b + .20 * lb - .6 * sela
        self.isi_(m, np.clip(L[..., None] * np.array(warna), .02, 1), .92, 0, 0, .0035 * a + .003 * b)

    def kayu(self, m, warna=(.42, .29, .18), sumbu=1):
        p = self.pos; s = np.ones(3); s[sumbu] = .05
        a = bising(p * s, 180, 4, 71); lb = bising(p, 8, 3, 73); sela = np.clip(1 - self.ao * 1.1, 0, 1)
        L = 1 + .30 * a + .14 * lb - .5 * sela
        self.isi_(m, np.clip(L[..., None] * np.array(warna), .02, 1), np.clip(.62 + .12 * a, 0, 1), 0, 0, .0008 * a)

    # --- keluaran ---
    def hasil(self):
        h = self.h.copy()
        iy, ix = distance_transform_edt(~self.isi, return_distances=False, return_indices=True)
        rembes = lambda a: a[iy, ix]
        h, mp = rembes(h), rembes(self.mpt)
        gy, gx = np.gradient(h); gx, gy = gx / mp, gy / mp
        # langkah di batas panel tidak dihitung
        bts = np.zeros_like(self.isi); i2 = np.where(self.isi, self.id, -9)
        n = np.stack([-gx, gy, np.ones_like(h)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True)
        ce = np.clip(gaussian_filter(h, 3.0) - h, 0, None) / .0012
        ao = np.clip(rembes(self.ao) * (1 - .45 * np.clip(ce, 0, 1)), 0, 1)
        A = np.concatenate([np.clip(rembes(self.rgb), 0, 1), np.clip(rembes(self.topeng), 0, 1)[..., None]], -1)
        O = np.stack([ao, np.clip(rembes(self.kasar), .08, 1), np.clip(rembes(self.logam), 0, 1)], -1)
        return A, n * .5 + .5, O
