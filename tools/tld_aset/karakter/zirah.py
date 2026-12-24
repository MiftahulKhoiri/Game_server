"""Zirah pelat per tingkat (ksatria bawaan, zirah_besi, zirah_berat, zirah_legenda) sebagai panel."""
from panel import *
from lukis import Kanvas, bising


class Ukur:
    """Letak & permukaan dasar satu badan, dipakai semua pembuat pakaian."""

    def __init__(self, b):
        self.b = b; k = b.kepala; s = self.s = b.ukur
        self.badan = b.kulit(lambda c, f: True)
        for n, V in b.VB.items():
            self.badan.morf[n] = b.morf_V(self.badan, V)
        self.torso = Kulitan(bagian_badan(b, ["hips", "spine", "spine2", "chest", "neck", "clavicle.l", "clavicle.r"], .35))
        self.torso_kaki = Kulitan(bagian_badan(b, ["hips", "spine", "spine2", "chest", "neck", "clavicle.l", "clavicle.r", "upperleg.l", "upperleg.r"], .35))
        self.semua = Kulitan(self.badan)
        self.lgn = Kulitan(bagian_badan(b, ["upperarm.l", "lowerarm.l", "hand.l", "clavicle.l"], .3))
        self.kaki = Kulitan(bagian_badan(b, ["upperleg.l", "lowerleg.l", "foot.l"], .5))
        self.kepala = Kulitan(bagian_badan(b, ["head"], .5))
        v = self.badan.v; w = self.badan.w[:, [IDX[t] for t in ("hips", "spine", "spine2", "chest", "neck")]].sum(1) > .6
        ys = np.linspace(.40 * 1.8 * s, k["neck"][1] + .08, 40)
        self.ys, self.zc = ys, np.array([np.mean([v[w & (abs(v[:, 1] - y) < .03)][:, 2].min(), v[w & (abs(v[:, 1] - y) < .03)][:, 2].max()]) if (w & (abs(v[:, 1] - y) < .03)).any() else np.nan for y in ys])
        m = np.isnan(self.zc); self.zc[m] = np.interp(ys[m], ys[~m], self.zc[~m])
        self.zc = np.convolve(np.pad(self.zc, 4, mode="edge"), np.ones(9) / 9, "valid")
        self.ypg, self.ybh = k["spine"][1] + .035 * s, k["upperarm.l"][1]          # pinggang, bahu
        self.wanita = b.jk == "f"

    def pusat(self, c):
        return np.array([c[0], c[1], np.interp(c[1], self.ys, self.zc)])

    def lingkar(self, P, y0, y1, n, ph0, ph1, nu, **k):
        """Panel mendatar mengelilingi badan dari tinggi y0 ke y1 (0 derajat = depan, + = kiri tokoh)."""
        kl = k.pop("kulit", self.torso)
        a, c = np.array([0, y0, 0.]), np.array([0, y1, 0.])
        return P.tabung(kl, a, c, [0, 0, 1.], np.linspace(0, 1, n), ph0, ph1, nu, pusat=self.pusat, **k)


g_ = lambda x, l: math.exp(-(x / l) ** 2)


def zirah(U, gaya="ksatria"):
    """-> Panel berisi semua pelat. gaya: besi | berat | legenda | ksatria."""
    b, s, k, Pn = U.b, U.s, U.b.kepala, Panel(U.b, U.badan)
    berat = gaya in ("berat", "legenda", "ksatria")
    w = U.wanita
    yb, yp = U.ybh, U.ypg
    of = .017
    # --- pelat dada & punggung ---
    top = yb + .030 * s; bwh = yp - .012 * s
    ket = lambda v: bwh + (top - bwh) * v
    ya = yb - .115 * s            # tinggi ketiak
    def lebar_d(v):
        y = ket(v); return 96 - 44 * smooth_((y - ya) / (top - ya)) ** .8
    lunas = .014 if not w else .004
    def btk_d(u_, v, a):
        y = ket(v)
        x = lunas * g_(math.degrees(a), 9) * smooth_((y - yp) / .10) + (.006 if not w else .0) * g_(y - (yp + .20 * s), .09)
        return x + .012 * smooth_((bwh + .030 - y) / .03)                      # bibir pinggang mengembang
    dd = U.lingkar(Pn, bwh, top, 15, lambda v: -lebar_d(v), lambda v: lebar_d(v), 25, lepas=of, bentuk=btk_d, halus=7 if not w else 5, nama="dada", tebal=.007, R=.4, maks=.30)
    def lebar_p(v):
        y = ket(v); return 98 - 52 * smooth_((y - ya) / (top - ya)) ** .8
    U.lingkar(Pn, bwh, top + .02 * s, 13, lambda v: 180 - lebar_p(v), lambda v: 180 + lebar_p(v), 19, lepas=of - .003, bentuk=lambda u_, v, a: .012 * smooth_((bwh + .03 - ket(v)) / .03), halus=8, nama="punggung", tebal=.007, R=.4, maks=.30)
    # leher
    if berat:
        yl = k["neck"][1]
        for i, (y0, y1, o0, o1) in enumerate(((yl - .058 * s, yl - .012 * s, .030, .017), (yl - .020 * s, yl + .030 * s, .019, .024))):
            U.lingkar(Pn, y0, y1, 4, -180, 180, 25, lepas=0, bentuk=lambda u_, v, a, o0=o0, o1=o1: o0 + (o1 - o0) * v, halus=6, nama=f"leher{i}", tebal=.005, lingkar=True, maks=.17, R=.3)
    # fauld: lingkar pinggul bertumpuk
    n = {"besi": 0, "berat": 4, "legenda": 3, "ksatria": 3}[gaya]
    for i in range(n):
        y1 = bwh - .004 - i * .040 * s; y0 = y1 - .052 * s
        U.lingkar(Pn, y1, y0, 4, -180, 180, 29, kulit=U.torso_kaki, lepas=0, bentuk=lambda u_, v, a, i=i: .024 + .005 * i + .010 * v, halus=9, nama=f"pinggul{i}", tebal=.005, lingkar=True, maks=.30, bobot=lambda p, v, i=i: {"hips": 1.0})
    # tasset: dua pelat paha
    if berat:
        H, Kn = k["upperleg.l"], k["lowerleg.l"]
        y0 = bwh - .004 - (n - 1) * .040 * s - .035 * s
        t0 = (H[1] - y0) / (H[1] - Kn[1])
        q = Pn.tabung(U.kaki, H, Kn, [.28, 0, 1.], np.linspace(t0, t0 + .40, 9), lambda v: -62 + 14 * v, lambda v: 72 - 14 * v, 13, lepas=.036, halus=10, nama="paha_tasset", R=.35, tebal=.006,
                      bentuk=lambda u_, v, a: .006 * g_(u_, .18) - .022 * smooth_((v - .86) / .14) * abs(u_) ** 2, bobot=lambda p, v: {"hips": .72, "upperleg.l": .28})
        Pn.cerminkan(q, "paha_tasset_r")
    # --- bahu ---
    A, E, Ha = k["upperarm.l"], k["lowerarm.l"], k["hand.l"]
    ax = u(E - A); L = np.linalg.norm(E - A)
    luar = np.array([.70, .72, .0])
    nb = 4 if berat else 3
    P0 = A - ax * .062 * s
    besar = {"besi": 0, "ksatria": .010, "berat": .020, "legenda": .016}[gaya]
    kub = lambda t: .066 * s + besar + .020 * s * math.sin(min(1, max(0, t)) * math.pi * .5)
    # kubah utama + lame bertumpuk
    def titik_bahu(t, a, r):
        c = P0 + ax * t * s; dp = u(luar - ax * (luar @ ax)); sm = np.cross(ax, dp)
        return c + (dp * math.cos(a) + sm * math.sin(a)) * r
    rl = []
    nu = 17
    for i in range(nb):
        a0 = -.018 + i * .036; a1 = a0 + (.080 if i == 0 else .052)
        nv = 6 if i == 0 else 4
        G = np.zeros((nv, nu, 3))
        for iv in range(nv):
            v = iv / (nv - 1); t = a0 + (a1 - a0) * v
            for j in range(nu):
                ph = math.radians((-104 + 8 * i) + (208 - 16 * i) * j / (nu - 1))
                r = (.094 + besar) * s * (1 - .085 * i) + .006 * v * s
                if i == 0:
                    r *= math.sin(max(.22, .30 + v * 1.27)) ** .75         # kubah menutup ke arah leher
                r *= 1 + .05 * math.cos(ph) - .06 * abs(math.sin(ph))
                G[iv, j] = titik_bahu(t, ph, r)
        c = Pn.kisi(G, .005, "baja", f"bahu{i}", bobot={"upperarm.l": .45 + .15 * i, "clavicle.l": .55 - .15 * i})
        Pn.cerminkan(c, f"bahu{i}_r")
    if gaya in ("legenda", "berat"):      # sirip pelindung leher di bahu
        G = np.zeros((4, 11, 3))
        for iv in range(4):
            for j in range(11):
                ph = math.radians(-58 + 116 * j / 10); v = iv / 3
                G[iv, j] = titik_bahu(-.012 - .010 * v, ph, (.062 + besar + (.052 if gaya == "legenda" else .036) * v * (1 - .5 * (2 * j / 10 - 1) ** 2)) * s)
        c = Pn.kisi(G, .005, "baja", "sirip", bobot={"upperarm.l": .35, "clavicle.l": .65}); Pn.cerminkan(c, "sirip_r")
    # --- lengan ---
    if berat:
        c = Pn.tabung(U.lgn, A, E, [0, 0, 1.], np.linspace(.42, .80, 5), -180, 180, 15, lepas=.014, halus=8, lingkar=True, nama="lengan_atas", bobot={"upperarm.l": 1}, R=.2, maks=.10); Pn.cerminkan(c, "lengan_atas_r")
        # siku: kubah + kipas
        el = E; d_ = u(np.array([.45, .10, -.95])); y_ = u(np.cross(d_, ax)); G = np.zeros((7, 13, 3)); xx = u(Ha - A)
        for iv in range(7):
            for j in range(13):
                th = math.radians(-100 + 200 * j / 12); al = math.radians(-62 + 124 * iv / 6)
                r = (.058 + besar * .5) * s * (1 + .10 * math.cos(al) * math.cos(th))
                G[iv, j] = el + xx * r * math.sin(al) * 1.0 + (d_ * math.cos(th) + np.cross(xx, d_) * math.sin(th)) * r * math.cos(al) ** .7
        c = Pn.kisi(G, .005, "baja", "siku", bobot={"upperarm.l": .5, "lowerarm.l": .5}); Pn.cerminkan(c, "siku_r")
    ax2 = Ha - E
    c = Pn.tabung(U.lgn, E, Ha, [0, .3, 1.], np.linspace(.26 if berat else .30, .97, 8), -180, 180, 15, lepas=.013, halus=6, lingkar=True, nama="lengan_bawah", bobot={"lowerarm.l": 1}, R=.18, maks=.09,
                  bentuk=lambda u_, v, a: .012 * (1 - v) ** 3 + .010 * smooth_((v - .82) / .18)); Pn.cerminkan(c, "lengan_bawah_r")
    # --- kaki ---
    if berat:
        H, Kn, An = k["upperleg.l"], k["lowerleg.l"], k["foot.l"]
        c = Pn.tabung(U.kaki, H, Kn, [.25, 0, 1.], np.linspace(.42, .90, 7), -128, 150, 15, lepas=.014, halus=7, nama="paha", bobot={"upperleg.l": 1}, R=.3, bentuk=lambda u_, v, a: .005 * g_(u_, .2)); Pn.cerminkan(c, "paha_r")
        G = np.zeros((7, 13, 3)); d_ = u([.06, .02, 1.]); xx = u(An - H)
        zk = U.kaki.luar(Kn, d_, .2); zk = .055 if zk != zk else zk
        for iv in range(7):
            for j in range(13):
                th = math.radians(-105 + 210 * j / 12); al = math.radians(-66 + 132 * iv / 6)
                r = (zk + .014) * (1 + .16 * g_(math.degrees(th), 22) * math.cos(al))
                G[iv, j] = Kn + xx * r * math.sin(al) * 1.05 + (d_ * math.cos(th) + np.cross(xx, d_) * math.sin(th) * .92) * r * math.cos(al) ** .55
        c = Pn.kisi(G, .005, "baja", "lutut", bobot={"upperleg.l": .5, "lowerleg.l": .5}); Pn.cerminkan(c, "lutut_r")
        c = Pn.tabung(U.kaki, Kn, An, [.1, 0, 1.], np.linspace(.13, .96, 9), -180, 180, 17, lepas=.012, halus=5, lingkar=True, nama="betis", bobot={"lowerleg.l": 1}, R=.2, maks=.12,
                      bentuk=lambda u_, v, a: .006 * g_(math.degrees(a), 14) + .008 * smooth_((v - .86) / .14)); Pn.cerminkan(c, "betis_r")
    return Pn


def smooth_(x):
    x = min(1, max(0, x)); return x * x * (3 - 2 * x)


def lukis_zirah(bg, petak, gaya, ao, uk=1024):
    K_ = Kanvas(bg, uk, ao)
    m = K_.isi
    emas = (.86, .66, .30)
    if gaya == "berat": K_.baja(m, topeng=1.0, kusam=.56, goresan=1.3)
    elif gaya == "legenda": K_.baja(m, topeng=1.0, kusam=.36, penyok=.0005, goresan=.6)
    else: K_.baja(m, topeng=1.0, kusam=.44, goresan=1.0)
    for (nama, X, Y, w, h, W, H, mat, info) in petak:
        r = np.zeros_like(m); r[Y:Y + h, X:X + w] = True; r &= m
        px = w / W
        if gaya in ("legenda", "ksatria", "berat"):
            K_.garis(r, .016, .0010, .0010)
        if gaya == "legenda":
            K_.pita(r, .0, .0085, (.55, .16, .12) if False else (.98, .82, .46), kasar=.26)
            if nama in ("dada", "punggung", "bahu0", "paha", "betis", "lengan_bawah", "sirip", "paha_tasset"): ukir(K_, r, X, Y, w, h, W, H)
        if gaya == "ksatria" and nama in ("dada", "bahu0", "lengan_bawah", "betis", "paha_tasset", "leher1"):
            K_.pita(r, .0085, .0145, emas, kasar=.34)
        # paku di sudut & sepanjang tepi bawah/atas
        n = max(2, int(W / .055)); j = .0125 * px
        t = [(X + j + (w - 2 * j) * i / (n - 1), y) for i in range(n) for y in ((Y + j, Y + h - j) if nama.startswith(("pinggul", "bahu", "leher")) else (Y + h - j,))]
        if nama.startswith(("dada", "punggung")): t = [(X + j + (w - 2 * j) * i / (n - 1), Y + h - j) for i in range(n)]
        K_.paku(t, .0042, emas if gaya in ("ksatria", "legenda") else None)
    return K_


def ukir(K_, r, X, Y, w, h, W, H):
    """Ukiran sulur emas."""
    yy, xx = np.mgrid[0:K_.uk, 0:K_.uk]
    a, b = (np.abs(xx - X - w / 2) / w * W), ((yy - Y) / h * H)
    f = np.zeros_like(a, "f4")
    for q, am, fs in ((.030, .012, 0), (.062, .010, 1.3), (.100, .012, 2.2)):
        g = np.abs(a - q - am * np.sin(b * 2 * np.pi / .075 + fs)); f = np.maximum(f, np.exp(-(g / .0016) ** 2))
    f *= (K_.tepi > .020) * r
    K_.h -= .0012 * f; K_.rgb = K_.rgb * (1 - .55 * f[..., None]) + np.array([.42, .26, .08]) * .55 * f[..., None]
