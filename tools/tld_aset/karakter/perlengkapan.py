"""Senjata, perisai, helm, topi, aksesori, sayap, dan pakaian khas warga. Kelompok = beberapa benda dalam satu lapisan tekstur (nama panel 'benda/bagian')."""
from busana import *

KELOMPOK = {}


def kelompok(nama, isi, jk="mf"):
    def d(f):
        KELOMPOK[nama] = (f, isi, jk); return f
    return d


# ============ SENJATA ============
def pedang(P, S, n, L, lb, gg=.095, sil=.085, gaya="biasa", naga=False):
    y0 = gg * .55 + .012
    # bilah: penampang dengan alur tengah
    pr = [(0, 1.0), (.04, 1.0), (.50, .92), (.80, .80), (.93, .58), (1.0, .04)]
    if gaya == "legenda": pr = [(0, .80), (.05, .74), (.12, 1.0), (.55, .92), (.80, .98), (.90, .66), (1.0, .04)]
    if gaya == "naga": pr = [(0, .9), (.06, 1.15), (.12, .85), (.30, 1.05), (.36, .82), (.55, 1.0), (.61, .78), (.80, .95), (.90, .60), (1.0, .04)]
    bilah(P, S, [(y0 + L * t, -lb / 2 * f, lb / 2 * f, (1 - .55 * t)) for t, f in pr], .0058, n + "/bilah")
    # silang
    if gaya == "naga":
        for sz in (1, -1): batang(P, S, [(0, y0 - .008, 0), (0, y0 - .004, sz * .035), (0, y0 + .018, sz * .070), (0, y0 + .055, sz * .088), (0, y0 + .085, sz * .080)], [.012, .012, .010, .007, .001], f"{n}/silang{sz}", "emas", 7)
    elif gaya == "legenda":
        for sz in (1, -1): batang(P, S, [(0, y0 - .006, 0), (0, y0 - .004, sz * .04), (0, y0 + .014, sz * .080), (0, y0 + .036, sz * .100), (0, y0 + .026, sz * .118)], [.013, .012, .011, .008, .002], f"{n}/silang{sz}", "emas", 7)
        permata(P, S, (0, y0 - .002, 0), .016, n + "/permata")
    else:
        batang(P, S, [(0, y0 - .004, -sil), (0, y0 - .002, -sil * .93), (0, y0 - .005, -.02), (0, y0 - .005, .02), (0, y0 - .002, sil * .93), (0, y0 - .004, sil)], [.004, .0095, .0085, .0085, .0095, .004], n + "/silang", "emas" if gaya == "emas" else "baja2", 8)
    b0 = -gg * .55 - (.09 if gaya == "dua" else 0)
    batang(P, S, [(0, y0 - .012, 0), (0, (y0 + b0) / 2 + .01, 0), (0, b0, 0)], [.0145, .0155, .0125], n + "/gagang", "lilit", 9, pipih=.82)
    bubut(P, [(-.030, .003), (-.026, .014), (-.012, .021), (.002, .017), (.008, .011)], 11, S(0, b0 - .006, 0), S.B[:, 1], S.B[:, 2], n + "/pommel", "emas" if gaya in ("legenda", "naga", "emas") else "baja2", S.w, pipih=.75)


def permata(P, S, c, r, n, sumbu_=None, bw=None, o=None):
    c = S(*c) if o is None else o; ax = S.B[:, 0] if sumbu_ is None else sumbu_; dp = S.B[:, 1] if S is not None else np.cross(ax, [0, 0, 1.])
    bubut(P, [(-r * 1.15, .0005), (0, r), (r * 1.15, .0005)], 9, c, ax, dp, n, "kristal", bw or S.w)


@kelompok("senjata_a", ["belati", "pedang_pendek", "pedang_panjang", "pedang_dua_tangan", "pedang_legenda", "pedang_naga_purba"], "m")
def senjata_a(U):
    P = Panel(U.b, U.badan); S = Slot(U.b)
    pedang(P, S, "belati", .30, .034, sil=.045); pedang(P, S, "pedang_pendek", .62, .046, sil=.070); pedang(P, S, "pedang_panjang", .86, .048, sil=.095, gaya="emas")
    pedang(P, S, "pedang_dua_tangan", 1.14, .060, gg=.13, sil=.135, gaya="dua"); pedang(P, S, "pedang_legenda", .94, .060, gaya="legenda"); pedang(P, S, "pedang_naga_purba", 1.02, .074, gaya="naga")
    return P


def mata_kapak(P, S, y, z0, z1, h0, h1, n, tebal=.013, mat="baja", lengk=.5):
    """Satu mata kapak: dari gagang (z0) ke sisi tajam (z1), mekar h0 -> h1."""
    for sx in (1, -1):
        nv, nu = 7, 9; G = np.zeros((nv, nu, 3))
        for i in range(nv):
            t = i / (nv - 1); z = z0 + (z1 - z0) * t; h = h0 + (h1 - h0) * t ** 1.6; te = tebal * (1 - t ** 1.4) + .0006
            for j in range(nu):
                q = 2 * j / (nu - 1) - 1; zz = z - (abs(q) ** 2) * (z1 - z0) * .20 * t ** 2 * lengk * 2
                G[i, j] = S(sx * te * (1 - .35 * q * q), y + q * h - .010 * t * (1 if z1 > 0 else 1), zz)
        n_ = np.cross(G[1, 4] - G[0, 4], G[0, 5] - G[0, 4]) @ (S.B[:, 0] * sx); P._balik = n_ > 0
        P.kisi(G, 0, mat, f"{n}{'a' if sx > 0 else 'b'}", bobot=S.w); P._balik = None


@kelompok("senjata_b", ["kapak_tangan", "kapak_besar", "palu_perang", "tombak_besi", "tombak_naga", "palu_tempa", "cangkul"], "m")
def senjata_b(U):
    P = Panel(U.b, U.badan); S = Slot(U.b)
    n = "kapak_tangan"; batang(P, S, [(0, -.12, 0), (0, .1, .004), (0, .30, .002), (0, .47, 0)], [.016, .014, .014, .016], n + "/gagang", "kayu", 9, .8); mata_kapak(P, S, .415, .012, .135, .030, .078, n + "/mata"); mata_kapak(P, S, .415, -.012, -.048, .022, .018, n + "/punggung")
    n = "kapak_besar"; batang(P, S, [(0, -.34, 0), (0, 0, 0), (0, .5, 0), (0, .80, 0), (0, .86, 0)], [.018, .017, .017, .019, .010], n + "/gagang", "kayu", 9, .85)
    mata_kapak(P, S, .70, .014, .215, .046, .165, n + "/mata", .017); mata_kapak(P, S, .70, -.014, -.175, .046, .130, n + "/punggung", .017)
    for i, y in enumerate((-.30, .30, .62, .79)): bubut(P, [(-.018, .019), (-.014, .024), (.014, .024), (.018, .019)], 11, S(0, y, 0), S.B[:, 1], S.B[:, 2], f"{n}/cincin{i}", "baja2", S.w, pipih=.9)
    batang(P, S, [(0, .84, 0), (0, .90, 0), (0, .985, 0)], [.011, .010, .001], n + "/paku", "baja", 7)
    n = "palu_perang"; batang(P, S, [(0, -.30, 0), (0, .3, 0), (0, .74, 0)], [.018, .017, .019], n + "/gagang", "kayu", 9, .85)
    bubut(P, [(-.135, .001), (-.134, .052), (-.110, .058), (-.080, .044), (0, .042), (.080, .044), (.110, .058), (.134, .052), (.135, .001)], 9, S(0, .70, 0), S.B[:, 2], S.B[:, 1], n + "/kepala", "baja", S.w)
    batang(P, S, [(0, .74, 0), (0, .79, 0), (0, .855, 0)], [.016, .012, .001], n + "/paku", "baja", 7)
    for i, y in enumerate((-.27, .60)): bubut(P, [(-.016, .018), (-.012, .023), (.012, .023), (.016, .018)], 11, S(0, y, 0), S.B[:, 1], S.B[:, 2], f"{n}/cincin{i}", "baja2", S.w)
    for n, L in (("tombak_besi", 1.02), ("tombak_naga", 1.10)):
        ng = n == "tombak_naga"
        batang(P, S, [(0, -.86, 0), (0, -.84, 0), (0, 0, 0), (0, L, 0)], [.006, .0145, .0150, .0130], n + "/gagang", "kayu" if not ng else "kayu_gelap", 9)
        g = [(L - .01, .30), (L + .05, .62), (L + .10, 1.0), (L + .19, .72), (L + .30, .04)] if not ng else [(L - .01, .30), (L + .04, .62), (L + .09, 1.25), (L + .13, .80), (L + .19, 1.0), (L + .28, .62), (L + .38, .04)]
        bilah(P, S, [(y, -.034 * f, .034 * f, 1 - .5 * i / 5) for i, (y, f) in enumerate(g)], .0095, n + "/mata")
        bubut(P, [(-.09, .013), (-.08, .018), (.02, .019), (.05, .010)], 11, S(0, L, 0), S.B[:, 1], S.B[:, 2], n + "/sarung", "baja2" if not ng else "emas", S.w)
        if ng:
            for sz in (1, -1): mata_kapak(P, S, L + .04, sz * .016, sz * .090, .012, .055, f"{n}/sirip{sz}", .007, lengk=-.9)
        else: bubut(P, [(-.155, .001), (-.150, .034), (-.10, .026), (-.095, .012)], 13, S(0, L, 0), S.B[:, 1], S.B[:, 2], n + "/jumbai", "jumbai", S.w)
    n = "palu_tempa"; batang(P, S, [(0, -.10, 0), (0, .12, 0), (0, .30, 0)], [.015, .013, .013], n + "/gagang", "kayu", 8, .8); bubut(P, [(-.062, .001), (-.061, .024), (-.03, .026), (.03, .026), (.061, .022), (.062, .001)], 9, S(0, .285, 0), S.B[:, 2], S.B[:, 1], n + "/kepala", "baja", S.w)
    n = "cangkul"; batang(P, S, [(0, -.55, 0), (0, 0, 0), (0, .72, 0)], [.015, .015, .016], n + "/gagang", "kayu", 8, .9); G = np.array([[S(x * .075 * (.75 + .25 * v), .70 - .05 * v - .10 * v * v, .02 + .20 * v) for x in (-1, -.5, 0, .5, 1)] for v in (0, .33, .66, 1)]); P.kisi(G, .004, "baja", n + "/mata", bobot=S.w)
    return P


@kelompok("senjata_c", ["tongkat_kayu", "tongkat_kristal", "tongkat_tetua", "tongkat_malzareth", "busur_pendek", "busur_panjang"], "m")
def senjata_c(U):
    P = Panel(U.b, U.badan); S = Slot(U.b); rg = np.random.default_rng(8)
    n = "tongkat_kayu"      # kayu berkelok, akar mencengkeram batu hijau
    y = np.linspace(-.86, .72, 14); batang(P, S, [(.012 * math.sin(a * 6), a, .012 * math.cos(a * 5)) for a in y], [.011 + .006 * (i / 13) + .002 * (i % 3) for i in range(14)], n + "/batang", "kayu", 9)
    for i in range(4):
        a = i * math.pi / 2; c, d = math.cos(a), math.sin(a); batang(P, S, [(.008 * c, .70, .008 * d), (.040 * c, .755, .040 * d), (.052 * c, .82, .052 * d), (.038 * c, .885, .038 * d), (.010 * c + .012, .925, .010 * d)], [.011, .010, .008, .006, .002], f"{n}/akar{i}", "kayu", 7)
    bubut(P, [(-.036, .001), (-.026, .026), (0, .036), (.026, .026), (.036, .001)], 11, S(0, .825, 0), S.B[:, 1], S.B[:, 2], n + "/batu", "kristal", S.w)
    for n, mt, kr, L in (("tongkat_kristal", "kayu_gelap", .062, .74), ("tongkat_malzareth", "baja_hitam", .074, .84)):
        batang(P, S, [(0, -.88, 0), (0, -.86, 0), (0, 0, 0), (0, L, 0)], [.005, .013, .015, .015], n + "/batang", mt, 10)
        for i, yy in enumerate((-.80, -.10, .12, L - .06)): bubut(P, [(-.016, .016), (-.012, .021), (0, .023), (.012, .021), (.016, .016)], 11, S(0, yy, 0), S.B[:, 1], S.B[:, 2], f"{n}/cincin{i}", "emas", S.w)
        for i in range(3 if n == "tongkat_kristal" else 5):
            m = 3 if n == "tongkat_kristal" else 5; a = i * 2 * math.pi / m; c, d = math.cos(a), math.sin(a); k_ = kr / .062
            batang(P, S, [(.012 * c, L - .03, .012 * d), (.058 * k_ * c, L + .035, .058 * k_ * d), (.070 * k_ * c, L + .115 * k_, .070 * k_ * d), (.046 * k_ * c, L + .19 * k_, .046 * k_ * d), (.056 * k_ * c, L + .24 * k_, .056 * k_ * d)], [.011, .010, .008, .005, .001], f"{n}/cakar{i}", "emas" if n == "tongkat_kristal" else "baja_hitam", 7)
        bubut(P, [(-.075 * k_, .001), (-.030 * k_, .030 * k_), (.030 * k_, .034 * k_), (.115 * k_, .001)], 7, S(0, L + .105 * k_, 0), S.B[:, 1], S.B[:, 2], n + "/kristal", "kristal", S.w)
        for i in range(3):
            a = i * 2.1 + .5; bubut(P, [(-.018, .001), (0, .010), (.034, .001)], 6, S(.034 * math.cos(a), L + .045, .034 * math.sin(a)), S.B[:, 1] + .5 * S.B[:, 0] * math.cos(a) + .5 * S.B[:, 2] * math.sin(a), S.B[:, 2], f"{n}/serpih{i}", "kristal", S.w)
    n = "tongkat_tetua"; y = np.linspace(-.86, .60, 9); batang(P, S, [(.006 * math.sin(a * 4), a, 0) for a in y], [.012 + .004 * i / 8 for i in range(9)], n + "/batang", "kayu", 9)
    batang(P, S, [(0, .58, 0), (0, .66, .012), (0, .73, .045), (0, .755, .090), (0, .72, .125), (0, .665, .120), (0, .645, .090)], [.017, .017, .016, .014, .012, .009, .004], n + "/lengkung", "kayu", 9)
    bubut(P, [(-.02, .018), (-.015, .023), (.015, .023), (.02, .018)], 11, S(0, .56, 0), S.B[:, 1], S.B[:, 2], n + "/cincin", "emas", S.w)
    Sl = Slot(U.b, "l")
    for n, L, lk in (("busur_pendek", .56, .20), ("busur_panjang", .80, .19)):
        for sy in (1, -1):
            t = np.linspace(0, 1, 11); pts = [(0, sy * (.05 + (L - .05) * a), .012 - lk * (a ** 1.8) + (.115 * max(0, a - .78) / .22 if n == "busur_pendek" else .05 * max(0, a - .85) / .15)) for a in t]
            batang(P, Sl, pts, [.0150 - .0095 * a for a in t], f"{n}/dahan{sy}", "kayu", 8, 1.35)
        batang(P, Sl, [(0, -.062, .012), (0, 0, .016), (0, .062, .012)], [.0165, .0185, .0165], n + "/pegangan", "lilit", 9)
        zt = pts[-2][2]
        batang(P, Sl, [(0, -L * .965, zt), (0, 0, zt - .001), (0, L * .965, zt)], .0016, n + "/tali", "tali", 5)
    return P


# ============ PERISAI ============
def ruang_perisai(U):
    """Pusat & basis perisai di lengan bawah kiri: X lebar, Y atas, Z keluar."""
    b, k = U.b, U.b.kepala; E, H = k["lowerarm.l"], k["hand.l"]; z = u(-b.telapak("l")); f = u(H - E); f = u(f - z * (f @ z)); up = np.cross(z, f)
    y = u(up * .80 - f * .60); x = np.cross(y, z); return E + (H - E) * .72 + z * .062, np.stack([x, y, z], 1)


@kelompok("perisai", ["perisai_kayu", "perisai_besi", "perisai_legenda", "perisai_punggung"])
def perisai(U):
    P = Panel(U.b, U.badan); c, B = ruang_perisai(U); w = {"lowerarm.l": .85, "hand.l": .15}
    def bundar(n, r, c, B, w, cembung=.045):
        nv, nu = 6, 29; G = np.array([[c + B @ np.array([math.sin(a) * r * v, math.cos(a) * r * v, cembung * (1 - v * v)]) for a in np.linspace(-math.pi, math.pi, nu)] for v in np.linspace(.02, .955, nv)])
        P._balik = np.cross(G[1, 0] - G[0, 0], G[0, 1] - G[0, 0]) @ B[:, 2] > 0
        q = P.kisi(np.concatenate([G]), 0, "papan", n + "/muka", bobot=w, lingkar=True)
        # petak uv muka: proyeksi datar supaya papan lurus
        q.uv = [[tuple(((B.T @ (q.v[i] - c))[:2] / r) * .5 + .5) for i in f] for f in q.f]; j = len(P.isi) - 1; P.isi[j] = (q, 2 * r, 2 * r) + P.isi[j][3:]
        P._balik = None
        G2 = np.array([[c + B @ np.array([math.sin(a) * (r + dr), math.cos(a) * (r + dr), dz]) for a in np.linspace(-math.pi, math.pi, nu)] for dr, dz in ((-.030, .010), (-.012, .013), (.004, .006), (.004, -.008), (-.030, -.010), (-r * .98, -.006))])
        P._balik = np.cross(G2[1, 0] - G2[0, 0], G2[0, 1] - G2[0, 0]) @ B[:, 2] > 0; P.kisi(G2[:5], 0, "baja", n + "/bibir", bobot=w, lingkar=True)
        P.kisi(G2[4:], 0, "papan_b", n + "/belakang", bobot=w, lingkar=True); P._balik = None
        bubut(P, [(0, r * .27), (.006, r * .25), (.030, r * .18), (.048, r * .08), (.052, .001)], 17, c + B[:, 2] * (cembung - .004), B[:, 2], B[:, 0], n + "/pusar", "baja", w)
    bundar("perisai_kayu", .33, c, B, w)
    def tameng(n, lb, tg, cemb, w, bawah=1.0):
        nv, nu = 13, 13; G = np.zeros((nv, nu, 3))
        for i in range(nv):
            v = i / (nv - 1); y = tg * (.46 - v)
            l_ = lb * (1 if v < .38 else math.cos((v - .38) / .62 * math.pi / 2) ** (.72 * bawah)); l_ = max(l_, .004)
            for j in range(nu):
                q = 2 * j / (nu - 1) - 1; yy = y + (.030 * (1 - abs(q)) if v == 0 and n.endswith("legenda") else 0) + (.012 * q * q if v == 0 else 0)
                G[i, j] = c + B @ np.array([q * l_, yy, cemb * (1 - (q * l_ / lb) ** 2) + .012 * g_(q, .16)])
        P._balik = np.cross(G[1, 6] - G[0, 6], G[0, 7] - G[0, 6]) @ B[:, 2] > 0
        P.kisi(G, .010, "tameng", n + "/muka", bobot=w); P._balik = None
        G2 = G - B[:, 2] * .010; P._balik = np.cross(G2[1, 6] - G2[0, 6], G2[0, 7] - G2[0, 6]) @ B[:, 2] < 0; P.kisi(G2, 0, "papan_b", n + "/belakang", bobot=w); P._balik = None
    tameng("perisai_besi", .235, .66, .060, w); tameng("perisai_legenda", .255, .74, .070, w, .85)
    permata(P, Slot(U.b, "l"), None, .030, "perisai_legenda/permata", B[:, 2], w, c + B[:, 1] * .07 + B[:, 2] * .084)
    # perisai punggung
    s = U.s; pc = np.array([0, U.ybh - .13 * s, U.b.punggung(U.ybh - .13 * s, 0) - .085]); Bp = np.stack([[-1., 0, 0], [0, 1., 0], [0, 0, -1.]], 1); bundar("perisai_punggung", .27, pc, Bp, {"chest": 1.0})
    return P


# ============ HELM & TOPI ============
class Kepala:
    def __init__(self, U, ang=.020):
        b, s = U.b, U.s; v = U.badan.v[U.badan.w[:, IDX["head"]] > .6]; self.U, self.s = U, s
        self.zt = v[:, 1].max(); self.c = np.array([0, self.zt - .098 * s, (v[v[:, 1] > self.zt - .12 * s][:, 2].max() + v[v[:, 1] > self.zt - .12 * s][:, 2].min()) / 2]); self.ang = ang; self.k = Kulitan(Bagian(U.badan.v, [f for f in U.badan.f if U.badan.w[list(f)][:, IDX["head"]].mean() > .5], None, None))

    def grid(self, el0, el1, az0, az1, nv, nu, lepas, tinggi=0.0, bentuk=None, halus=6, lingkar=False):
        r = np.zeros((nv, nu)); D = np.zeros((nv, nu, 3))
        for i in range(nv):
            for j in range(nu):
                a = math.radians(az0 + (az1 - az0) * j / (nu - 1)); q = i / (nv - 1); e0 = el0(math.degrees(a)) if callable(el0) else el0; e1 = el1(math.degrees(a)) if callable(el1) else el1
                e = math.radians(e0 + (e1 - e0) * q); D[i, j] = [math.sin(a) * math.cos(e), math.sin(e), math.cos(a) * math.cos(e)]; r[i, j] = self.k.luar(self.c, D[i, j], .3)
        r = np.clip(ratakan(isi_bolong(r), halus, lingkar), .085 * self.s, .135 * self.s) + lepas
        G = np.zeros((nv, nu, 3))
        for i in range(nv):
            for j in range(nu):
                x = r[i, j] + (bentuk(i / (nv - 1), D[i, j]) if bentuk else 0); G[i, j] = self.c + D[i, j] * x + [0, tinggi * max(0, D[i, j][1]) ** 2, 0]
        return G


def luar_bola(G, c):
    n = np.cross(G[1:, :-1] - G[:-1, :-1], G[:-1, 1:] - G[:-1, :-1]); return (n * (G[:-1, :-1] - c)).sum() > 0


@kelompok("helm", ["helm_kulit", "helm_besi", "helm_baja", "helm_ksatria", "helm_legenda"])
def helm(U):
    P = Panel(U.b, U.badan); H = Kepala(U); s, c = U.s, H.c; W = {"head": 1.0}
    def pasang(G, t, m, n, lk=False):
        P._balik = luar_bola(G, c); P.kisi(G, t, m, n, bobot=W, lingkar=lk); P._balik = None
    depan = lambda a, x, y, w=62: x + (y - x) * smooth_((w + 14 - abs((a + 180) % 360 - 180)) / 26)      # x = samping/belakang, y = depan
    L_ = .026
    n = "helm_kulit"; pasang(H.grid(lambda a: depan(a, -34, 16, 58), 88, -180, 180, 9, 33, L_, lingkar=True), .006, "kulit", n + "/kubah", True)
    for i, a in enumerate((0, 90)):
        G = np.array([[c + (H.grid(0, 1, 0, 1, 2, 2, 0)[0, 0] - H.grid(0, 1, 0, 1, 2, 2, 0)[0, 0])] * 3] * 2) if False else None
    G = H.grid(lambda a: depan(a, -10, 12, 58), lambda a: depan(a, 4, 26, 58), -180, 180, 3, 33, L_ + .006, lingkar=True); pasang(G, .004, "kulit2", n + "/pita", True)
    n = "helm_besi"; pasang(H.grid(lambda a: depan(a, -8, 18, 58), 88, -180, 180, 9, 33, L_, .030 * s, lingkar=True), .006, "baja", n + "/kubah", True)
    pasang(H.grid(lambda a: depan(a, -12, 14, 58), lambda a: depan(a, 2, 28, 58), -180, 180, 3, 33, L_ + .006, lingkar=True), .004, "emas", n + "/pita", True)
    zd = H.k.luar(c, u([0, -.02, 1.]), .3) + .024
    G = np.array([[c + [x * .014 * s * (1 + .5 * v), .030 * s - .072 * s * v, zd + .006 + .010 * v - abs(x) * .006] for x in (-1, -.4, .4, 1)] for v in np.linspace(0, 1, 5)]); pasang(G, .005, "baja", n + "/hidung")
    pasang(H.grid(-52, -6, 104, 256, 5, 17, L_ + .004, bentuk=lambda v, d: .014 * (1 - v)), .004, "rantai", n + "/rantai")
    n = "helm_baja"; pasang(H.grid(lambda a: depan(a, -30, 20, 56), 88, -180, 180, 10, 33, L_, .010 * s, bentuk=lambda v, d: .006 * g_(d[0], .10) + (.030 * smooth_((.30 - v) / .30) * smooth_(-d[2] * 1.4)), lingkar=True), .006, "baja", n + "/kubah", True)
    pasang(H.grid(20, 40, -70, 70, 4, 15, L_ + .012, bentuk=lambda v, d: .016 * (1 - v)), .005, "baja", n + "/topeng")
    n = "helm_ksatria"; pasang(H.grid(lambda a: depan(a, -40, 24, 52), 88, -180, 180, 11, 33, L_, .022 * s, bentuk=lambda v, d: .008 * g_(d[0], .09), lingkar=True), .006, "baja", n + "/kubah", True)
    pasang(H.grid(28, 66, -78, 78, 6, 19, L_ + .013, .022 * s, bentuk=lambda v, d: .022 * math.sin(v * math.pi) * g_(d[0], .5)), .005, "baja", n + "/pelindung_muka")
    pasang(H.grid(lambda a: depan(a, -44, 20, 52), lambda a: depan(a, -36, 28, 52), -180, 180, 3, 33, L_ + .005, lingkar=True), .004, "emas", n + "/pita", True)
    jambul(P, U, H, n, .105, "bulu_jambul", W)
    n = "helm_legenda"; pasang(H.grid(lambda a: depan(a, -36, 18, 50), 88, -180, 180, 11, 33, L_, .016 * s, bentuk=lambda v, d: .010 * g_(d[0], .08), lingkar=True), .006, "baja", n + "/kubah", True)
    pasang(H.grid(lambda a: 10 + 34 * g_(a, 26), lambda a: 24 + 44 * g_(a, 26), -100, 100, 4, 25, L_ + .008), .005, "emas", n + "/mahkota")
    for sx in (1, -1):
        for i in range(4):
            e = math.radians(58 - i * 14); r0 = .118 * s; o = c + np.array([sx * r0, .010 * s - i * .010 * s, -.004 * s]); d = np.array([sx * .30, math.sin(e), -math.cos(e)]); d = u(d); sm = u(np.cross(d, [sx * 1., 0, 0])); L = (.215 - i * .030) * s
            G = np.array([[o + d * L * v + sm * x * .022 * s * (math.sin(math.pi * min(1, .28 + v * .74)) ** .7) + np.array([sx * .016 * v, 0, 0]) for x in (-1, 0, 1)] for v in np.linspace(0, 1, 6)]); P.kisi(G, .003, "emas", f"{n}/sayap{sx}{i}", bobot=W)
    permata(P, Slot(U.b), None, .014 * s, n + "/permata", np.array([0, 0, 1.]), W, c + np.array([0, .062 * s, H.k.luar(c, u([0, .55, 1.]), .3) * .90 + .030]))
    return P


def jambul(P, U, H, n, tg, mat, W):
    s, c = U.s, H.c; nu = 15
    for i, dx in enumerate((-.012, 0, .012)):
        G = np.zeros((5, nu, 3))
        for j in range(nu):
            a = math.radians(62 + 150 * j / (nu - 1)); r = (.138 + .010 * math.sin(a)) * s; h = tg * s * (.55 + .45 * math.sin(math.pi * j / (nu - 1)) ** .7) * (1 - .12 * abs(i - 1))
            for v in range(5): t = v / 4; G[v, j] = c + np.array([dx * s * (1 + t * 2.0), math.sin(a) * (r + h * t) + .010 * s, math.cos(a) * (r + h * t) - .035 * s * t * t])
        P.kisi(G, 0, mat, f"{n}/jambul{i}", bobot=W)


@kelompok("topi", ["topi_petualang", "mahkota", "tiara", "topi_jerami", "kopiah", "topi_koki", "kerudung", "ikat_kepala"])
def topi(U):
    P = Panel(U.b, U.badan); H = Kepala(U); s, c = U.s, H.c; W = {"head": 1.0}
    def pasang(G, t, m, n, lk=False):
        P._balik = luar_bola(G, c); P.kisi(G, t, m, n, bobot=W, lingkar=lk); P._balik = None
    n = "topi_petualang"; el = 22
    G = H.grid(el, 88, -180, 180, 8, 33, .026, .040 * s, bentuk=lambda v, d: -.014 * g_(d[0], .25) * smooth_(v * 1.4 - .4), lingkar=True); pasang(G, .004, "kulit", n + "/kubah", True)
    R0 = G[0]
    def pinggir(lb, nk, turun): return np.array([[R0[j] + (lambda d: np.array([d[0] * lb * v, nk * abs(d[0]) * v * v - turun * abs(d[2]) * v, d[2] * lb * v * (1.08 if d[2] > 0 else .95)]))(u((R0[j] - c) * [1, 0, 1])) for j in range(33)] for v in (0, .3, .65, 1)])
    P.kisi(pinggir(.105 * s, .040 * s, .012 * s), .005, "kulit", n + "/pinggir", bobot=W, lingkar=True)
    pasang(H.grid(el + .5, el + 11, -180, 180, 2, 33, .031, .040 * s, lingkar=True), .003, "kulit2", n + "/pita", True)
    o = c + np.array([.112 * s, .060 * s, .01]); G = np.array([[o + np.array([.030 * v + .010, .165 * v - .05 * v * v, -.16 * v]) * s + np.array([0, .55, .55]) * x * .022 * s * math.sin(math.pi * min(1, .15 + v * .85)) for x in (-1, 0, 1)] for v in np.linspace(0, 1, 8)]); P.kisi(G, 0, "sayap_merah", n + "/bulu", bobot=W)
    for n, el, tg, m8, gem in (("mahkota", 24, .062, 8, True), ("tiara", 26, .038, 5, True)):
        nu = 49; az = 180 if n == "mahkota" else 88; Gd = H.grid(el, el + 14, -az, az, 2, nu, .024, lingkar=n == "mahkota"); a = np.linspace(-az, az, nu); G = np.zeros((4, nu, 3))
        for j in range(nu):
            q = abs(math.cos(math.radians(a[j]) * m8 / 2)) ** 3; tgg = tg * (.38 + .62 * q) * (1 if n == "mahkota" else .35 + .65 * g_(a[j], 42)); r = Gd[0, j]; o = u((r - c) * [1, 0, 1])
            for i, v in enumerate((0, .28, .6, 1)): G[i, j] = r + np.array([0, tgg * v, 0]) * s + o * .016 * v * v * s
        P.kisi(G, .0035, "emas", n + "/lingkar", bobot=W, lingkar=n == "mahkota")
        for i in range(8 if n == "mahkota" else 3):
            j = int(round((i / 8 if n == "mahkota" else .5 + (i - 1) * .13) * (nu - 1))); permata(P, Slot(U.b), None, (.0085 if n == "mahkota" else .0070) * s, f"{n}/permata{i}", u((G[1, j] - c) * [1, 0, 1]), W, G[1, j] + u((G[1, j] - c) * [1, 0, 1]) * .004)
    n = "topi_jerami"; G = H.grid(20, 88, -180, 180, 7, 33, .028, .018 * s, lingkar=True); pasang(G, .004, "jerami", n + "/kubah", True); R0 = G[0]; P.kisi(pinggir(.155 * s, -.030 * s, .030 * s), .004, "jerami", n + "/pinggir", bobot=W, lingkar=True); pasang(H.grid(20.5, 30, -180, 180, 2, 33, .032, .018 * s, lingkar=True), .003, "kain_t", n + "/pita", True)
    n = "kopiah"; pasang(H.grid(lambda a: depan2(a, -14, 26), 88, -180, 180, 8, 33, .022, .004 * s, lingkar=True), .005, "kain_t", n + "/kubah", True)
    n = "topi_koki"; pasang(H.grid(20, 40, -180, 180, 3, 33, .024, lingkar=True), .004, "kain_t", n + "/pita", True); pasang(H.grid(38, 88, -180, 180, 7, 33, .026, .085 * s, bentuk=lambda v, d: .035 * math.sin(math.pi * min(1, v + .15)) + .006 * math.sin(math.atan2(d[0], d[2]) * 11), lingkar=True), .004, "kain_t", n + "/kubah", True)
    n = "ikat_kepala"; pasang(H.grid(lambda a: depan2(a, 2, 24), lambda a: depan2(a, 14, 36), -180, 180, 3, 33, .024, lingkar=True), .004, "kain_t", n + "/pita", True)
    # kerudung/selendang kepala perempuan tua: menutup rambut, jatuh di bahu
    n = "kerudung"; pasang(H.grid(lambda a: depan2(a, -58, 30), 88, -180, 180, 10, 37, .024, bentuk=lambda v, d: .010 * (1 - v) + .003 * math.sin(math.atan2(d[0], d[2]) * 9) * (1 - v), lingkar=True), .004, "kain_t", n + "/kain", True)
    return P


def depan2(a, x, y, w=60):
    return x + (y - x) * smooth_((w + 14 - abs((a + 180) % 360 - 180)) / 28)


# ============ AKSESORI ============
@kelompok("aksesori", ["kalung", "cincin", "ornamen_bahu", "kacamata"])
def aksesori(U):
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan); S = Slot(b)
    yl = k["neck"][1]; c0 = U.pusat(np.array([0, yl, 0])); pts = []
    for j in range(33):
        a = 2 * math.pi * j / 32; y = yl + .010 * s - .105 * s * ((1 + math.cos(a)) / 2) ** 1.7; c = U.pusat(np.array([0, y, 0])); d = np.array([math.sin(a), 0, math.cos(a)]); r = U.torso.luar(c, d, .3); pts.append((c, d, r))
    r = isi_bolong(np.array([[p[2] for p in pts]]))[0]; r = np.clip(r, 0, .16 * s); q = np.array([p[0] + p[1] * (x + .030) for p, x in zip(pts, r)])
    G = np.zeros((33, 7, 3))
    for i in range(33):
        t = u(q[(i + 1) % 32] - q[(i - 1) % 32]); d = u(np.cross(t, [0, 1., .1])); e = np.cross(t, d)
        for j in range(7): a = 2 * math.pi * j / 6; G[i, j] = q[i] + (d * math.cos(a) + e * math.sin(a)) * .0035
    P._balik = True; P.kisi(G, 0, "rantai_perak", "kalung/rantai", lingkar=False, bobot={"chest": 1.0}); P._balik = None
    ld = q[0] + [0, -.020 * s, .004]; bubut(P, [(-.004, .0155 * s), (0, .0175 * s), (.004, .0155 * s), (.005, .010 * s)], 13, ld, [0, .1, 1.], [1., 0, 0], "kalung/bingkai", "perak", {"chest": 1.0}); permata(P, S, None, .0105 * s, "kalung/permata", u([0, .1, 1.]), {"chest": 1.0}, ld + [0, 0, .007])
    a, e = k["index1.r"], k["index2.r"]; t = u(e - a); bubut(P, [(-.0035, .0105 * s), (-.002, .0125 * s), (.002, .0125 * s), (.0035, .0105 * s)], 13, a + (e - a) * .45, t, b.telapak("r"), "cincin/lingkar", "emas", {"index1.r": 1.0}); permata(P, S, None, .0050 * s, "cincin/permata", -b.telapak("r"), {"index1.r": 1.0}, a + (e - a) * .45 - b.telapak("r") * .0145 * s)
    n0 = len(P.isi); bahu_lapis(U, P, 2, "emas", .022, .044, "ornamen_bahu/bahu", 86)
    A, E = k["upperarm.l"], k["lowerarm.l"]; ax = u(E - A); luar = np.array([.70, .72, 0]); dp = u(luar - ax * (luar @ ax)); o = A - ax * .02 * s + dp * .112 * s
    for i, dx in enumerate((-.03, .012, .05)):
        q = bubut(P, [(0, .011 * s), (.02 * s, .008 * s), ((.075 - .014 * i) * s, .0008)], 7, o + ax * dx * s - dp * .012 * s * i, dp * .9 - ax * .45, [0, 0, 1.], f"ornamen_bahu/duri{i}", "emas", {"upperarm.l": .5, "clavicle.l": .5}); P.cerminkan(q, f"ornamen_bahu/duri{i}_r")
    # kacamata bulat
    v = U.badan.v; h = k["head"]; ym = np.mean([p[1] for p in b.V[[i for i in range(13380) if False] or [0]]]) if False else None
    mt = b.pakai(MH + "/eyes/low-poly").v; ey = mt[mt[:, 0] > 0].mean(0); ez = mt[:, 2].max()
    for sx in (1, -1): bubut(P, [(-.001, .0215 * s), (-.001, .0235 * s), (.001, .0235 * s), (.001, .0215 * s)], 17, [sx * ey[0], ey[1] - .002, ez + .012 * s], [sx * .10, 0, 1.], [1., 0, 0], f"kacamata/lensa{sx}", "emas", {"head": 1.0})
    for sx in (1, -1):
        G = np.array([[[sx * (ey[0] + .022 * s + .018 * s * t), ey[1] + .002 + y, ez + .012 * s - .115 * s * t] for y in (-.0012, .0012)] for t in (0, .3, 1)]); P.kisi(G, .0015, "emas", f"kacamata/gagang{sx}", bobot={"head": 1.0})
    G = np.array([[[x * .012 * s, ey[1] + .004 + y + .003 * (1 - x * x), ez + .014 * s] for y in (-.0012, .0012)] for x in (-1, 0, 1)]); P.kisi(G, .0015, "emas", "kacamata/hidung", bobot={"head": 1.0})
    return P


@kelompok("sayap", ["sayap_malaikat", "sayap_naga"])
def sayap(U):
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan); z0 = b.punggung(U.ybh - .05 * s, .05) - .030; akar = np.array([.050 * s, U.ybh - .04 * s, z0]); W = {"jubah1.l": .35, "chest": .65}
    # rangka: pangkal -> siku (atas luar) -> ujung
    sik, uj = akar + np.array([.26, .27, -.16]) * s, akar + np.array([.62, .16, -.26]) * s
    tl = lambda t: akar + (sik - akar) * min(1, t * 2) if t < .5 else sik + (uj - sik) * (t - .5) * 2
    nm = "sayap_malaikat"
    for lap, (nb, L0, L1, lbr, dz) in enumerate(((13, .34, .66, .040, 0), (11, .22, .36, .038, .010), (10, .12, .19, .034, .018))):
        for i in range(nb):
            t = i / (nb - 1); o = tl(t); sd = math.radians(-96 + 88 * t ** 1.25); d = u([math.cos(sd), math.sin(sd), -.10 - .06 * t]); L = (L0 + (L1 - L0) * math.sin(math.pi * (.18 + .72 * t))) * s; sm = u(np.cross(d, [0, 0, 1.])); lb = lbr * s
            G = np.array([[o + d * L * v + sm * x * lb * (math.sin(math.pi * min(1, .20 + v * .78)) ** .6) + np.array([0, 0, -dz * s - .0015 * i - .03 * v * v * s + .006 * abs(x) * s]) for x in (-1, 0, 1)] for v in (0, .3, .62, .86, 1)])
            c = P.kisi(G, 0, "sayap", f"{nm}/b{lap}_{i}", bobot=W); P.cerminkan(c, f"{nm}/b{lap}_{i}r")
    G = np.array([[tl(t) + np.array([math.cos(a) * .4, math.sin(a), math.sin(a) * .2]) * .020 * s * (1.1 - .7 * t) + [0, 0, .008 * s] for a in np.linspace(0, 2 * math.pi, 7)] for t in np.linspace(0, 1, 9)]); P._balik = arah_luar(G); c = P.kisi(G, 0, "sayap", nm + "/tulang", bobot=W, lingkar=True); P._balik = None; P.cerminkan(c, nm + "/tulang_r")
    nm = "sayap_naga"; sik = akar + np.array([.24, .36, -.18]) * s; ujung = [akar + np.array(p) * s for p in ((.70, .40, -.30), (.66, .04, -.30), (.44, -.24, -.24), (.16, -.34, -.14))]
    def tulang(p, r0, r1, n):
        q = np.array(p); G = np.zeros((len(q), 7, 3))
        for i in range(len(q)):
            t = u(q[min(i + 1, len(q) - 1)] - q[max(i - 1, 0)]); d = u(np.cross(t, [0, 0, 1.])); e = np.cross(t, d); r = r0 + (r1 - r0) * i / (len(q) - 1)
            for j in range(7): a = 2 * math.pi * j / 6; G[i, j] = q[i] + (d * math.cos(a) + e * math.sin(a)) * r * s
        P._balik = arah_luar(G); c = P.kisi(G, 0, "sisik", n, bobot=W, lingkar=True); P._balik = None; P.cerminkan(c, n + "r")
    tulang([akar, akar * .4 + sik * .6 + [0, .02, 0], sik], .024, .016, nm + "/lengan")
    lk = lambda a, b_, h: [a * (1 - t) + b_ * t + np.array([0, h * math.sin(math.pi * t) * s, 0]) for t in np.linspace(0, 1, 6)]
    jr = [lk(sik, x, .05) for x in ujung]
    for i, x in enumerate(jr): tulang(x, .012, .003, f"{nm}/jari{i}")
    tulang([sik, sik + np.array([.02, .05, .01]) * s, sik + np.array([.05, .09, .03]) * s], .013, .001, nm + "/cakar")
    jr.append(lk(akar * .5 + sik * .5, akar + np.array([.03, -.16, -.03]) * s, 0))
    for i in range(len(jr) - 1):
        A, B_ = np.array(jr[i]), np.array(jr[i + 1]); G = np.array([[A[v] * (1 - x) + B_[v] * x + (np.array([-.06 * (1 if i < 2 else .4), .05, 0]) * s * math.sin(math.pi * x) * (v / 5) ** 2 + np.array([0, 0, -.03 * s * math.sin(math.pi * x) * (v / 5)])) for x in np.linspace(0, 1, 7)] for v in range(6)])
        c = P.kisi(G, 0, "selaput", f"{nm}/selaput{i}", bobot=W); P.cerminkan(c, f"{nm}/selaput{i}r")
    return P


# ============ KHAS WARGA ============
@potong("celemek", 620, 240)
def celemek(U):
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan)
    q = U.lingkar(P, U.ypg + .02 * s, k["lowerleg.l"][1] - .06 * s, 11, -58, 58, 17, kulit=U.torso_kaki, lepas=0, halus=14, nama="bawah", mat="kain", maks=.36, tebal=.003, bentuk=lambda u_, v, a: .032 + .085 * v + .010 * v * math.sin(a * 12)); bobot_rok(U, q, .8, .35)
    U.lingkar(P, U.ypg - .005 * s, U.ybh - .05 * s, 7, lambda v: -40 + 12 * v, lambda v: 40 - 12 * v, 11, lepas=.022, halus=7, nama="dada", mat="kain", maks=.3, tebal=.003)
    pita_badan(U, P, U.ypg + .004 * s, .024 * s, .028, "tali", "kain", tebal=.002)
    return jadi(P, "celemek")


@potong("kerah_tinggi", 520, 200)
def kerah_tinggi(U):
    """Kerah tegak menjulang (Malzareth)."""
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan); yl = k["neck"][1]; nu = 25; G = np.zeros((6, nu, 3)); pt = U.pusat(np.array([0, yl, 0]))
    for i in range(6):
        v = i / 5
        for j in range(nu):
            a = math.radians(48 + 264 * j / (nu - 1)); bk = (1 - math.cos(a)) / 2; r = (.085 + .115 * v ** 1.2 * (.5 + .5 * bk)) * s; h = (-.035 + (.075 + .175 * bk ** 1.4 + .014 * math.cos(j * math.pi / 2)) * v) * s
            G[i, j] = [math.sin(a) * r * 1.05, yl + h, pt[2] + .004 + math.cos(a) * r]
    P._balik = arah_luar(G); P.kisi(G, .005, "kain", "kerah", bobot={"chest": .8, "neck": .2}); P._balik = None
    return jadi(P, "kerah_tinggi")
