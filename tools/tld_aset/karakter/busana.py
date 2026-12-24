"""Semua potongan busana, perlengkapan, dan senjata. Tiap fungsi mengembalikan Bagian; lapisan tekstur dilukis sekali (dari badan pria) dan
dipakai pria & wanita karena tata UV-nya sama. python3 busana.py [nama...] -> K/pot/{m,f}/<nama>.pkl + K/lapis/<lapisan>_{a,n,o}.png"""
from zirah import *
from PIL import Image
import pickle

TATA_F = "/home/claude/kerja/bahan/karakter/tata.json"
TATA = {k: {int(a): tuple(b) for a, b in v.items()} for k, v in json.load(open(TATA_F)).items()} if os.path.exists(TATA_F) else {}
PK_C = PK + "/clothes/"
KERJA = "/home/claude/kerja/bahan/karakter/hasil"
POT, LAPIS = {}, {}
EMAS, PERUNGGU, KULIT_T, KULIT_G = (.86, .66, .30), (.62, .44, .24), (.40, .26, .16), (.24, .155, .10)


def potong(nama, tris, lod=None, jk="mf"):
    def d(f):
        POT[nama] = (f, tris, lod, jk); return f
    return d


def lapis(nama, dari, uk=1024):
    """Lapisan tekstur `nama` dilukis di atas potongan `dari`."""
    def d(f):
        LAPIS[nama] = (f, dari, uk); return f
    return d


# --- pembantu bentuk ---
def selubung(U, pilih, tebal, halus=6, tris=None, uvkotak=None):
    """Pakaian dari permukaan badan: diangkat setebal tebal(p, w) lalu dihaluskan."""
    b = U.b
    bg = b.kulit(pilih)
    T, _ = segitiga(bg.f)
    v0 = bg.v.copy(); n = len(v0)
    N = normal(v0, T)
    E = np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]); E = np.unique(np.sort(E, 1), axis=0)
    dg = np.bincount(E.ravel(), minlength=n)[:, None]
    def rata(x):
        s = np.zeros_like(x); np.add.at(s, E[:, 0], x[E[:, 1]]); np.add.at(s, E[:, 1], x[E[:, 0]]); return s / np.maximum(dg, 1)
    # tepi terbuka
    h = np.sort(np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]), 1); uq, c = np.unique(h, axis=0, return_counts=True)
    tp = np.zeros(n, bool); tp[uq[c == 1].ravel()] = True
    v = v0.copy()
    for _ in range(halus):
        q = v * .4 + rata(v) * .6; q[tp] = v[tp] * .7 + q[tp] * .3; v = q
    NN = N.copy()
    for _ in range(3): NN = u(NN + rata(NN))
    d = np.array([tebal(p, w) for p, w in zip(v0, bg.w)])[:, None]
    # jangan menembus badan setelah dihaluskan
    ke = ((v0 - v) * NN).sum(1, keepdims=True)
    bg.v = v + NN * (np.maximum(ke, 0) + d)
    morf_badan(b, bg)
    a = np.array([x for p in bg.uv for x in p]); lo, hi = a.min(0), a.max(0)
    if uvkotak is None: uvkotak = (lo, hi)
    lo, hi = uvkotak
    sk = max(hi - lo)
    bg.uv = [[((x - lo[0]) / (hi[0] - lo[0]) * .98 + .01, (y - lo[1]) / (hi[1] - lo[1]) * .98 + .01) for x, y in p] for p in bg.uv]
    return bg


def kain_mh(U, aset, buang=None, lepas=0.0, rapat=None):
    """Pakaian MakeHuman; diangkat supaya tidak ditembus badan."""
    b = U.b
    bg = b.pakai(aset if aset.startswith("/") else PK_C + aset)
    if buang: bg.saring(lambda c, f: not buang(c, f))
    morf_badan(b, bg)
    T, _ = segitiga(bg.f)
    if lepas: bg.v = bg.v + normal(bg.v, T) * lepas
    return bg


def rapikan(bg):
    """Buang titik yang tidak dipakai muka mana pun."""
    dip = sorted({i for f in bg.f for i in f}); no = {v: i for i, v in enumerate(dip)}
    bg.v, bg.w = bg.v[dip], bg.w[dip]; bg.morf = {m: d[dip] for m, d in bg.morf.items()}; bg.f = [tuple(no[i] for i in f) for f in bg.f]
    bg.asal = bg.dari = None
    return bg


def rapikan_pot(bg):
    return rapikan(bg)


def bubut(P, prof, nu, pusat, sumbu_, dp, nama, mat, bobot, lebar=1.0, pipih=1.0, tutup=False, info=None, tebal=0):
    """Benda putar: prof [(jarak sepanjang sumbu, jari-jari)]; pipih = skala tegak lurus dp."""
    ax = u(np.asarray(sumbu_, float)); dp = u(np.asarray(dp, float) - ax * (np.asarray(dp, float) @ ax)); sm = np.cross(ax, dp)
    G = np.array([[np.asarray(pusat) + ax * t + (dp * math.cos(a) * lebar + sm * math.sin(a) * pipih) * r for a in np.linspace(-math.pi, math.pi, nu)] for t, r in prof])
    P._balik = arah_luar(G)
    c = P.kisi(G, tebal, mat, nama, bobot=bobot, lingkar=True, info=info); P._balik = None
    return c


def arah_luar(G):
    n = np.cross(G[1:, :-1] - G[:-1, :-1], G[:-1, 1:] - G[:-1, :-1]); c = G.mean(1, keepdims=True)
    return (n * (G[:-1, :-1] - c[:-1])).sum() > 0


class Slot:
    """Kerangka genggaman: titik (x, y, z) = (menyamping, sepanjang gagang, ke depan jari)."""

    def __init__(self, b, s="r"):
        B = b.tulang_diam()["handslot." + s]; self.o = b.kepala["handslot." + s]; self.B = B; self.w = {"handslot." + s: 1.0}; self.s = s

    def __call__(self, x, y, z):
        return self.o + self.B @ np.array([x, y, z], float)


def batang(P, S, pts, r, nama, mat, nu=9, pipih=1.0, info=None):
    """Tabung mengikuti garis pts (ruang slot), jari-jari r (angka/list)."""
    q = np.array([S(*p) for p in pts]); n = len(q)
    r = [r] * n if np.isscalar(r) else r
    G = np.zeros((n, nu, 3)); pr = None
    for i in range(n):
        t = u(q[min(i + 1, n - 1)] - q[max(i - 1, 0)])
        d = S.B[:, 0] if pr is None else pr
        d = u(d - t * (d @ t)); pr = d; e = np.cross(t, d)
        for j in range(nu):
            a = -math.pi + 2 * math.pi * j / (nu - 1); G[i, j] = q[i] + (d * math.cos(a) * pipih + e * math.sin(a)) * r[i]
    P._balik = arah_luar(G); c = P.kisi(G, 0, mat, nama, bobot=S.w, lingkar=True, info=info); P._balik = None
    return c


def bilah(P, S, garis, tebal, nama, mat="baja", info=None):
    """Bilah pipih: garis [(y, z_belakang, z_depan, faktor_tebal)] -> dua sisi dengan punggung menebal di tengah."""
    for sx in (1, -1):
        G = np.array([[S(sx * tebal * f * w, y, z0 + (z1 - z0) * t) for t, w in ((0, 0), (.18, .62), (.5, 1.0), (.82, .62), (1, 0))] for y, z0, z1, f in garis])
        n = np.cross(G[1, 1] - G[0, 1], G[0, 2] - G[0, 1]) @ (S.B[:, 0] * sx)
        P._balik = n > 0
        P.kisi(G, 0, mat, nama if sx > 0 else nama + "_b", bobot=S.w, info=info); P._balik = None


def pita_badan(U, P, y, tinggi, lepas, nama, mat="kulit", miring=0.0, kulit=None, nu=33, info=None, bobot=None, tebal=.004, dz=0.0):
    """Sabuk mengelilingi badan pada tinggi y (miring = beda tinggi kiri-kanan, dz = turun di depan)."""
    q = U.lingkar(P, y - tinggi / 2, y + tinggi / 2, 3, -180, 180, nu, kulit=kulit or U.torso_kaki, lepas=lepas, halus=8, nama=nama, mat=mat, lingkar=True, maks=.34, info=info, bobot=bobot, tebal=tebal)
    n = 3 * nu
    q.v[:, 1] += miring * q.v[:, 0] - dz * np.clip(q.v[:, 2] / .12, -1, 1)
    return q


def kotak(P, c, ex, ey, ez, nama, mat, bobot, info=None, bulat=.25):
    """Kotak tumpul (gesper, kantong): c pusat, ex/ey/ez setengah sumbu (vektor); muka depan +ez."""
    c, ex, ey, ez = (np.asarray(a, float) for a in (c, ex, ey, ez))
    G = np.zeros((6, 6, 3))
    for i, (v, dv) in enumerate(((1, -1), (1, .55), (.72, 1), (-.72, 1), (-1, .55), (-1, -1))):
        for j, (h, dh) in enumerate(((-1, -1), (-1, .55), (-.72, 1), (.72, 1), (1, .55), (1, -1))):
            G[i, j] = c + ex * h + ey * v + ez * min(dv, dh)
    n = np.cross(G[1, 2] - G[2, 2], G[2, 3] - G[2, 2]); nn = np.cross(G[3, 2] - G[2, 2], G[2, 3] - G[2, 2])
    P._balik = nn @ ez > 0
    q = P.kisi(G, 0, mat, nama, bobot=bobot, info=info); P._balik = None
    return q


def jadi(P, nama):
    bg, pt = P.susun(tata=TATA, kunci=nama)
    bg.petak = pt
    return bg


W_ = lambda b, *t: (lambda f: b.W[list(f)][:, [IDX[x] for x in t]].sum(1).mean())
TORSO = ["hips", "spine", "spine2", "chest", "neck", "clavicle.l", "clavicle.r"]
LENGAN = ["upperarm.l", "upperarm.r", "lowerarm.l", "lowerarm.r"]
KAKI = ["upperleg.l", "upperleg.r", "lowerleg.l", "lowerleg.r"]


# ============ LAPIS DALAM ============
@potong("kemeja", 1700, 700)
def kemeja(U):
    b, s, k = U.b, U.s, U.b.kepala
    pg = k["hand.l"]; el = k["lowerarm.l"]; ax = u(pg - el)
    def pilih(c, f):
        w = b.W[list(f)].mean(0)
        t = w[[IDX[x] for x in TORSO + LENGAN]].sum() > .5
        x = np.array([abs(c[0]), c[1], c[2]])
        return t and (x - pg) @ ax < -.012 and c[1] < k["neck"][1] + .005 * s and c[1] > k["upperleg.l"][1] - .02 * s
    def tb(p, w):
        x = np.array([abs(p[0]), p[1], p[2]])
        L = w[[IDX[a] for a in ("lowerarm.l", "lowerarm.r")]].sum(); A = w[[IDX[a] for a in ("upperarm.l", "upperarm.r")]].sum()
        g = np.clip(((x - pg) @ ax + .10) / .08, 0, 1)
        return .006 + .009 * A + L * (.013 - .010 * g ** 2)
    return selubung(U, pilih, tb, 7)


@potong("celana", 1500, 600)
def celana(U):
    b, s, k = U.b, U.s, U.b.kepala
    def pilih(c, f):
        return W_(b, "hips", "spine", *KAKI)(f) > .5 and c[1] < U.ypg - .01 * s and c[1] > k["foot.l"][1] + .035 * s
    def tb(p, w):
        kn = k["lowerleg.l"][1]
        return .0055 + .004 * math.exp(-((p[1] - kn + .07) / .10) ** 2) * (1 if p[2] < k["lowerleg.l"][2] + .05 else .5) + .004 * (p[1] > kn)
    return selubung(U, pilih, tb, 9)


@potong("celana_bawah", 1000, 420)
def celana_bawah(U):
    """Celana tanpa paha atas & pinggul: dipakai di bawah tunik, kilt, atau mantel supaya tidak menembus."""
    bg = celana(U); k = U.b.kepala; y = k["lowerleg.l"][1] + .15 * U.s
    bg.saring(lambda c, f: c[1] < y); return rapikan_pot(bg)


@potong("celana_luar", 1100, 420)
def celana_luar(U):
    """Celana longgar di luar busana proyeksi (paha tengah sampai betis)."""
    bg = celana(U); k = U.b.kepala; T, _ = segitiga(bg.f); bg.v = bg.v + normal(bg.v, T) * .030; bg.saring(lambda c, f: c[1] < k["upperleg.l"][1] - .16 * U.s and c[1] > k["foot.l"][1] + .11 * U.s); return rapikan_pot(bg)


@potong("tunik", 1900, 700)
def tunik(U):
    """Rok tunik selutut + badan (di bawah sabuk mengembang)."""
    b, s, k = U.b, U.s, U.b.kepala
    P = Panel(b, U.badan)
    y1, y0 = U.ypg + .03 * s, k["lowerleg.l"][1] + .10 * s
    lp = lambda a, v: .5 + .5 * math.sin(a * 9 + .6 * math.sin(a * 2))
    q = U.lingkar(P, y1, y0, 11, -180, 180, 45, kulit=U.torso_kaki, lepas=0, halus=14, nama="rok", mat="kain", lingkar=True, maks=.36, tebal=.004,
                  bentuk=lambda u_, v, a: .016 + .062 * v ** 1.0 + .020 * v * lp(a, v) * smooth_(v * 2))
    bobot_rok(U, q)
    return jadi(P, "tunik")


def bobot_rok(U, bg, kuat=.92, betis=.45):
    """Rok mengikuti kedua paha dengan lembut (tidak robek di tengah)."""
    k, v = U.b.kepala, bg.v
    y0, kn = k["upperleg.l"][1], k["lowerleg.l"][1]
    t = np.clip((y0 + .04 - v[:, 1]) / (y0 - kn), 0, 1)
    kr = 1 / (1 + np.exp(-v[:, 0] / .040)); t2 = np.clip((kn - v[:, 1]) / (kn - k["foot.l"][1]), 0, 1)
    dp = np.clip(1 - np.exp(-(v[:, 0] / .05) ** 2) * .35, 0, 1)
    w = np.zeros((len(v), NB)); K1 = kuat * t * dp; K2 = K1 * betis * t2
    w[:, IDX["upperleg.l"]] = (K1 - K2) * kr; w[:, IDX["upperleg.r"]] = (K1 - K2) * (1 - kr)
    w[:, IDX["lowerleg.l"]] = K2 * kr; w[:, IDX["lowerleg.r"]] = K2 * (1 - kr)
    ats = np.clip((v[:, 1] - y0 - .06) / .08, 0, 1)
    w[:, IDX["hips"]] = 1 - w.sum(1); w[:, IDX["spine"]] = w[:, IDX["hips"]] * ats * .8; w[:, IDX["hips"]] *= 1 - ats * .8
    bg.w = w


@potong("rok_panjang", 2300, 800)
def rok_panjang(U):
    b, s, k = U.b, U.s, U.b.kepala
    P = Panel(b, U.badan)
    y1, y0 = U.ypg + .035 * s, k["foot.l"][1] + .010 * s
    q = U.lingkar(P, y1, y0, 15, -180, 180, 49, kulit=U.torso_kaki, lepas=0, halus=22, nama="rok", mat="kain", lingkar=True, maks=.36, tebal=.004,
                  bentuk=lambda u_, v, a: .010 + .105 * v ** 1.05 + .026 * v * (.5 + .5 * math.sin(a * 11 + .8 * math.sin(a * 3))) * smooth_(v * 2))
    bobot_rok(U, q, .75, .55)
    return jadi(P, "rok_panjang")


@potong("jubah_badan", 3000, 1000)
def jubah_badan(U):
    """Jubah panjang penyihir/pendeta (jubah biarawan CC0) berlengan lebar."""
    bg = kain_mh(U, "donitz_monk_robe", lepas=.003)
    # hanya kain utama (tali pinggang dibuat sendiri)
    bg = rapikan(bg.saring(lambda c, f: True))
    uvb = [np.mean(p, 0) for p in bg.uv]
    k = [i for i, a in enumerate(uvb) if not (a[1] > .93 and a[0] < .5) and not (a[0] < .20 and a[1] > .80)]
    bg.f = [bg.f[i] for i in k]; bg.uv = [bg.uv[i] for i in k]
    return rapikan(bg)


# ============ KAKI & TANGAN ============
def sepatu_dasar(U, aset, tinggi=None, lepas=.0035):
    """Sepatu dari aset CC0; kaki & jari sudah tertutup rapi. tinggi: batang sepatu dinaikkan sampai y itu."""
    b, k = U.b, U.b.kepala
    bg = rapikan(kain_mh(U, aset, lepas=lepas)); an = k["foot.l"][1]; v = bg.v; y1 = v[:, 1].max()
    if tinggi:
        lama = v.copy(); t = np.clip((v[:, 1] - an) / (y1 - an), 0, 1); v[:, 1] = np.where(v[:, 1] > an, an + (tinggi - an) * t, v[:, 1])
        for sx in "lr":        # batang mengikuti betis pada ketinggian barunya
            m = (v[:, 0] > 0) == (sx == "l"); m &= v[:, 1] > an + .02; F, Kn = k["foot." + sx], k["lowerleg." + sx]
            for i in np.nonzero(m)[0]:
                q = np.clip((v[i, 1] - F[1]) / (Kn[1] - F[1]), 0, 1); q0 = np.clip((lama[i, 1] - F[1]) / (Kn[1] - F[1]), 0, 1); c = F + (Kn - F) * q; c0 = F + (Kn - F) * q0
                d = lama[i] - c0; d[1] = 0; r0 = np.linalg.norm(d); d = d / max(r0, 1e-6); dd = d * ([1, 1, 1] if sx == "l" else [-1, 1, 1]); cc = c * ([1, 1, 1] if sx == "l" else [-1, 1, 1]); h = U.kaki.luar(cc, dd, .2)
                r = max((h if h == h else 0) + .013, min(r0, .075)) if q > .12 else max(r0, (h if h == h else 0) + .010); v[i, [0, 2]] = (c + d * r)[[0, 2]]
        q = Bagian(v, bg.f, bg.uv, None); ikat(q, U.badan); m = v[:, 1] > an + .04; bg.w[m] = q.w[m]
        for n in bg.morf: bg.morf[n][m] = q.morf[n][m]
    low = v[:, 1] < .004; v[low, 1] = np.minimum(v[low, 1], -.004)
    return uv_penuh(bg)


@potong("sepatu_rendah", 1000, 360)
def sepatu_rendah(U): return sepatu_dasar(U, "toigo_ankle_boots_male")


@potong("sepatu_tinggi", 1300, 460)
def sepatu_tinggi(U): return sepatu_dasar(U, "rehmanpolanski_viking_boots", U.b.kepala["lowerleg.l"][1] - .085 * U.s)


@potong("sabaton", 900, 340)
def sabaton(U):
    """Bagian bawah sepatu saja (di bawah busana proyeksi)."""
    bg = sepatu_tinggi(U); y = U.b.kepala["foot.l"][1] + .098 * U.s; bg.saring(lambda c, f: c[1] < y); return rapikan(bg)


@potong("lipatan_sepatu", 420, 160)
def lipatan_sepatu(U):
    """Manset sepatu bot terlipat."""
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan)
    Kn, An = k["lowerleg.l"], k["foot.l"]
    q = P.tabung(U.kaki, Kn, An, [0, 0, 1.], np.linspace(.17, .42, 6), -180, 180, 19, lepas=0, halus=6, lingkar=True, nama="manset", mat="kulit", bobot={"lowerleg.l": 1}, R=.2, maks=.13, bentuk=lambda u_, v, a: .024 + .018 * v)
    P.cerminkan(q, "manset_r")
    return jadi(P, "lipatan_sepatu")


@potong("sarung", 1000, 400)
def sarung(U):
    b, s, k = U.b, U.s, U.b.kepala; pg, el = k["hand.l"], k["lowerarm.l"]; ax = u(pg - el)
    def pilih(c, f):
        x = np.array([abs(c[0]), c[1], c[2]])
        return W_(b, *[f"{t}.{q}" for t in ("lowerarm", "hand", "thumb1", "thumb2", "index1", "index2", "mid1", "mid2") for q in "lr"])(f) > .5 and (x - pg) @ ax > -.055 * s
    def tb(p, w):
        x = np.array([abs(p[0]), p[1], p[2]]); return .0032 + .007 * np.clip(-((x - pg) @ ax) / .05, 0, 1)
    return selubung(U, pilih, tb, 1)


@potong("manset_besi", 700, 260)
def manset_besi(U):
    """Manset sarung tangan besi: corong + pelat punggung tangan bertumpuk."""
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan); E, H, M = k["lowerarm.l"], k["hand.l"], k["mid1.l"]
    c = P.tabung(U.lgn, E, H, [0, .3, 1.], np.linspace(.66, 1.0, 6), -180, 180, 17, lepas=0, halus=6, lingkar=True, nama="corong", bobot={"lowerarm.l": .8, "hand.l": .2}, R=.16, maks=.08, bentuk=lambda u_, v, a: .036 - .020 * v ** .8); P.cerminkan(c, "corong_r")
    t = -b.telapak("l"); d = u(M - H); sm = np.cross(d, t)
    for i in range(4):
        G = np.array([[H + d * (.004 + i * .021 + .028 * v) * s + sm * x * .043 * s + t * (.026 - .012 * x * x + .003 * (3 - i) * .4) * s for x in np.linspace(-1, 1, 7)] for v in (0, .5, 1)])
        P._balik = np.cross(G[1, 3] - G[0, 3], G[0, 4] - G[0, 3]) @ t > 0
        c = P.kisi(G, .003, "baja", f"tangan{i}", bobot={"hand.l": 1}); P._balik = None; P.cerminkan(c, f"tangan{i}_r")
    return jadi(P, "manset_besi")


@potong("gelang_kulit", 420, 160)
def gelang_kulit(U):
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan)
    c = P.tabung(U.lgn, k["lowerarm.l"], k["hand.l"], [0, .3, 1.], np.linspace(.34, .95, 7), -180, 180, 15, lepas=.012, halus=5, lingkar=True, nama="gelang", mat="kulit", bobot={"lowerarm.l": 1}, R=.16, maks=.08); P.cerminkan(c, "gelang_r")
    return jadi(P, "gelang_kulit")


# ============ ZIRAH ============
for _g in ("ksatria", "besi", "berat", "legenda"):
    potong("zirah_" + _g, {"ksatria": 4200, "besi": 2100, "berat": 4400, "legenda": 4400}[_g], 1500)(lambda U, g=_g: jadi(zirah(U, g), "zirah_" + g))


@potong("zirah_kulit", 2300, 800)
def zirah_kulit(U):
    """Baju zirah kulit: pelat dada kulit rebus, bahu berlapis, rok kepingan."""
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan)
    yb, yp = U.ybh, U.ypg; top, bwh = yb + .035 * s, yp - .02 * s; ya = yb - .115 * s
    lb = lambda a0, a1: (lambda v: a0 - a1 * smooth_((bwh + (top - bwh) * v - ya) / (top - ya)) ** .8)
    f1, f2 = lb(96, 50), lb(98, 52)
    U.lingkar(P, bwh, top, 13, lambda v: -f1(v), f1, 21, lepas=.016, halus=6, nama="dada", mat="kulit", tebal=.007, maks=.30)
    U.lingkar(P, bwh, top + .02 * s, 11, lambda v: 180 - f2(v), lambda v: 180 + f2(v), 17, lepas=.014, halus=8, nama="punggung", mat="kulit", tebal=.007, maks=.30)
    n = 11
    for i in range(n):        # kepingan rok
        a = 360 / n * i
        q = U.lingkar(P, bwh + .012 * s, bwh - .17 * s, 5, a - 19, a + 19, 5, kulit=U.torso_kaki, lepas=0, halus=6, nama="keping", mat="kulit", maks=.34, tebal=.005, bentuk=lambda u_, v, a_, i=i: .022 + .022 * v + .004 * (i % 2))
        bobot_rok(U, q, .75)
    bahu_lapis(U, P, 3, "kulit", .004)
    return jadi(P, "zirah_kulit")


def bahu_lapis(U, P, n, mat, besar=0.0, turun=.05, nama="bahu", lebar=100):
    k, s = U.b.kepala, U.s; A, E = k["upperarm.l"], k["lowerarm.l"]; ax = u(E - A); luar = np.array([.70, .72, 0]); dp = u(luar - ax * (luar @ ax)); sm = np.cross(ax, dp); P0 = A - ax * .060 * s
    for i in range(n):
        a0 = -.016 + i * turun * .82; a1 = a0 + turun + (.026 if i == 0 else 0); nv = 6 if i == 0 else 4; G = np.zeros((nv, 15, 3))
        for iv in range(nv):
            v = iv / (nv - 1)
            for j in range(15):
                ph = math.radians(-lebar + 2 * lebar * j / 14); r = (.090 + besar) * s * (1 - .06 * i) + .007 * v
                if i == 0: r *= math.sin(max(.22, .30 + v * 1.27)) ** .75
                r *= 1 + .05 * math.cos(ph) - .06 * abs(math.sin(ph)); G[iv, j] = P0 + ax * (a0 + (a1 - a0) * v) * s + (dp * math.cos(ph) + sm * math.sin(ph)) * r
        c = P.kisi(G, .005, mat, f"{nama}{i}", bobot={"upperarm.l": .45 + .13 * i, "clavicle.l": .55 - .13 * i}); P.cerminkan(c, f"{nama}{i}_r")


@potong("lamela", 2700, 950)
def lamela(U):
    """Zirah lamela Pendekar Tombak: badan, bahu lebar, rok kepingan berlapis, pelindung betis."""
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan)
    yb, yp = U.ybh, U.ypg; top, bwh = yb + .020 * s, yp - .015 * s; ya = yb - .12 * s
    lb = lambda a0, a1: (lambda v: a0 - a1 * smooth_((bwh + (top - bwh) * v - ya) / (top - ya)) ** .8)
    f1, f2 = lb(97, 52), lb(98, 52)
    U.lingkar(P, bwh, top, 13, lambda v: -f1(v), f1, 21, lepas=.017, halus=7, nama="dada", mat="lamela", tebal=.007, maks=.30)
    U.lingkar(P, bwh, top + .02 * s, 11, lambda v: 180 - f2(v), lambda v: 180 + f2(v), 17, lepas=.015, halus=8, nama="punggung", mat="lamela", tebal=.007, maks=.30)
    for a, nm in ((0, "rok_d"), (92, "rok_l"), (-92, "rok_r"), (180, "rok_b")):
        lbr = 38 if a in (0, 180) else 46
        q = U.lingkar(P, bwh + .010 * s, k["lowerleg.l"][1] + .15 * s, 9, a - lbr, a + lbr, 11, kulit=U.torso_kaki, lepas=0, halus=8, nama=nm, mat="lamela", maks=.34, tebal=.005, bentuk=lambda u_, v, a_: .024 + .052 * v)
        bobot_rok(U, q, .85, 0)
    A, E = k["upperarm.l"], k["lowerarm.l"]; ax = u(E - A); luar = np.array([.70, .72, 0]); dp = u(luar - ax * (luar @ ax)); sm = np.cross(ax, dp); P0 = A - ax * .05 * s
    G = np.zeros((8, 13, 3))
    for iv in range(8):
        v = iv / 7
        for j in range(13):
            ph = math.radians((-82 + 14 * v) + (164 - 28 * v) * j / 12); r = (.098 + .012 * v) * s * (math.sin(max(.25, .34 + v * 3.2)) ** .6 if v < .39 else 1)
            G[iv, j] = P0 + ax * (-.01 + .215 * v) * s + (dp * math.cos(ph) + sm * math.sin(ph)) * r
    c = P.kisi(G, .006, "lamela", "bahu", bobot={"upperarm.l": .7, "clavicle.l": .3}); P.cerminkan(c, "bahu_r")
    Kn, An = k["lowerleg.l"], k["foot.l"]
    c = P.tabung(U.kaki, Kn, An, [.1, 0, 1.], np.linspace(.10, .92, 8), -128, 128, 13, lepas=.016, halus=5, nama="betis", mat="baja", bobot={"lowerleg.l": 1}, R=.2, maks=.13); P.cerminkan(c, "betis_r")
    c = P.tabung(U.lgn, E, k["hand.l"], [0, .3, 1.], np.linspace(.30, .95, 7), -180, 180, 15, lepas=.013, halus=5, lingkar=True, nama="lengan", mat="baja", bobot={"lowerarm.l": 1}, R=.16, maks=.08); P.cerminkan(c, "lengan_r")
    pita_badan(U, P, bwh + .012 * s, .055 * s, .028, "sabuk", "kulit")
    kotak(P, U.pusat(np.array([0, bwh + .012 * s, 0])) + [0, 0, U.torso.luar(U.pusat(np.array([0, bwh + .012 * s, 0])), np.array([0, 0, 1.]), .4) + .036], [.040, 0, 0], [0, .034, 0], [0, 0, .008], "gesper", "emas", {"hips": .5, "spine": .5})
    return jadi(P, "lamela")


# ============ PAKAIAN KELAS & KOSMETIK ============
@potong("rompi", 1500, 550)
def rompi(U):
    """Rompi/jerkin kulit tanpa lengan, terbuka tipis di leher, sampai pinggul."""
    b, s, k = U.b, U.s, U.b.kepala
    def pilih(c, f):
        a = W_(b, "upperarm.l", "upperarm.r", "lowerarm.l", "lowerarm.r")(f)
        return W_(b, *TORSO)(f) > .5 and a < .42 and c[1] < k["neck"][1] - .018 * s and c[1] > k["upperleg.l"][1] - .035 * s and not (c[2] > 0 and abs(c[0]) < (c[1] - (k["neck"][1] - .13 * s)) * .42)
    return selubung(U, pilih, lambda p, w: .016 + .006 * smooth_((U.ypg - p[1]) / .10), 9)


@potong("rok_rompi", 700, 260)
def rok_rompi(U):
    """Belahan bawah rompi: empat lembar."""
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan); y1 = U.ypg + .01 * s
    for a, nm in ((41, "a"), (-41, "b"), (138, "c"), (-138, "d")):
        q = U.lingkar(P, y1, k["upperleg.l"][1] - .20 * s, 7, a - 43, a + 43, 11, kulit=U.torso_kaki, lepas=0, halus=9, nama="lembar" + nm, mat="kulit", maks=.34, tebal=.005, bentuk=lambda u_, v, a_: .020 + .040 * v + .006 * u_ * u_ * v)
        bobot_rok(U, q, .8)
    return jadi(P, "rok_rompi")


@potong("mantel_bahu", 1300, 480)
def mantel_bahu(U):
    """Mantel pendek menutup bahu dan dada atas (pelerin)."""
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan)
    yn, yb = k["neck"][1] + .012 * s, U.ybh
    nu, nv = 41, 10; G = np.zeros((nv, nu, 3)); pt = U.pusat(np.array([0, yb, 0]))
    lb = abs(k["upperarm.l"][0]) + .078 * s
    for i in range(nv):
        v = i / (nv - 1)
        for j in range(nu):
            a = -math.pi + 2 * math.pi * j / (nu - 1); e = smooth_(v * 1.9) ** .9
            rx = .070 * s + (lb - .070 * s) * e + .030 * s * v; rz = .075 * s + (.112 if not U.wanita else .118) * s * e + .012 * s * v
            y = yn - (.050 * v + .185 * smooth_((v - .22) / .78) ** 1.2) * s - .035 * s * v * math.cos(a) ** 2
            y += .012 * s * v * math.sin(a * 7)
            z = pt[2] + math.cos(a) * rz * (1 + .02 * v * math.sin(a * 9)); x = math.sin(a) * rx * (1 + .02 * v * math.cos(a * 11))
            G[i, j] = [x, y, z + .010]
    P._balik = arah_luar(G)
    q = P.kisi(G, .005, "kain", "mantel", lingkar=True); P._balik = None
    v = q.v; ln = np.clip((np.abs(v[:, 0]) - .10 * s) / (.12 * s), 0, 1) * .55
    w = np.zeros((len(v), NB)); kr = v[:, 0] > 0
    w[:, IDX["chest"]] = 1 - ln; w[kr, IDX["upperarm.l"]] = ln[kr] * .55; w[kr, IDX["clavicle.l"]] = ln[kr] * .45; w[~kr, IDX["upperarm.r"]] = ln[~kr] * .55; w[~kr, IDX["clavicle.r"]] = ln[~kr] * .45
    q.w = w
    return jadi(P, "mantel_bahu")


def lungsur(U, y0, lepas, bw):
    return None


@potong("mantel_panjang", 1900, 650)
def mantel_panjang(U):
    """Badan bawah mantel terbuka di depan."""
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan)
    q = U.lingkar(P, U.ybh - .02 * s, k["lowerleg.l"][1] - .06 * s, 15, lambda v: 16 + 10 * v, lambda v: 344 - 10 * v, 41, kulit=U.torso_kaki, lepas=0, halus=12, nama="mantel", mat="kain", maks=.36, tebal=.005,
                  bentuk=lambda u_, v, a: .020 + .070 * smooth_((v - .38) / .62) + .018 * smooth_((v - .4) / .6) * math.sin(a * 9))
    w0 = q.w.copy(); bobot_rok(U, q, .8); t = np.clip((q.v[:, 1] - U.ypg) / (.10 * s), 0, 1)[:, None]; q.w = q.w * (1 - t) + w0 * t
    return jadi(P, "mantel_panjang")


@potong("dublet", 1900, 700)
def dublet(U):
    """Dublet beludru bangsawan: badan + lengan menggelembung di atas."""
    b, s, k = U.b, U.s, U.b.kepala; pg, el, A = k["hand.l"], k["lowerarm.l"], k["upperarm.l"]; ax = u(pg - el)
    def pilih(c, f):
        x = np.array([abs(c[0]), c[1], c[2]])
        return W_(b, *TORSO, *LENGAN)(f) > .5 and (x - pg) @ ax < -.010 and c[1] < k["neck"][1] + .012 * s and c[1] > k["upperleg.l"][1] - .030 * s
    def tb(p, w):
        x = np.array([abs(p[0]), p[1], p[2]]); t = (x - A) @ u(el - A) / np.linalg.norm(el - A)
        W = w[[IDX[a] for a in ("upperarm.l", "upperarm.r")]].sum()
        return .010 + .030 * W * math.exp(-((t - .28) / .22) ** 2) + .010 * smooth_((U.ypg - p[1]) / .08)
    return selubung(U, pilih, tb, 8)


@potong("kerah", 420, 160)
def kerah(U):
    """Kerah tegak berlis."""
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan); yl = k["neck"][1]
    U.lingkar(P, yl - .022 * s, yl + .050 * s, 5, 20, 340, 25, lepas=0, halus=6, nama="kerah", mat="kain", maks=.17, R=.3, tebal=.005, bentuk=lambda u_, v, a: .012 + .016 * v)
    return jadi(P, "kerah")


@potong("sabuk", 700, 260)
def sabuk(U):
    b, s = U.b, U.s; P = Panel(b, U.badan); y = U.ypg - .012 * s
    pita_badan(U, P, y, .046 * s, .026, "sabuk", "kulit", dz=.004)
    c = U.pusat(np.array([0, y, 0])); r = U.torso.luar(c, np.array([0, 0, 1.]), .4)
    kotak(P, c + [0, -.004, r + .036], [.032, 0, 0], [0, .028, 0], [0, 0, .006], "gesper", "emas", {"hips": .5, "spine": .5})
    q = U.lingkar(P, y - .008 * s, y - .16 * s, 5, 9, 17, 3, kulit=U.torso_kaki, lepas=.034, halus=2, nama="ujung", mat="kulit", maks=.34); bobot_rok(U, q, .6)
    return jadi(P, "sabuk")


@potong("kantong", 520, 200)
def kantong(U):
    b, s = U.b, U.s; P = Panel(b, U.badan); y = U.ypg - .055 * s; c = U.pusat(np.array([0, y, 0]))
    for a, w, h, nm in ((62, .040, .048, "a"), (-70, .034, .040, "b"), (118, .046, .040, "c")):
        d = np.array([math.sin(math.radians(a)), 0, math.cos(math.radians(a))]); sm = np.cross([0, 1., 0], d); r = U.torso_kaki.luar(c, d, .4)
        kotak(P, c + d * (r + .040), sm * w * s, np.array([0, h * s, 0]), d * .024 * s, "kantong" + nm, "kulit", {"hips": .85, "upperleg.l" if a > 0 else "upperleg.r": .15})
    return jadi(P, "kantong")


@potong("tali_silang", 520, 200)
def tali_silang(U):
    """Selempang kulit dari bahu kiri ke pinggul kanan."""
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan)
    p0, p1 = np.array([.085 * s, U.ybh + .055 * s, 0]), np.array([-.115 * s, U.ypg - .02 * s, 0]); nu = 33; G = np.zeros((3, nu, 3)); d1 = u(p1 - p0); m = (p0 + p1) / 2; L = np.linalg.norm(p1 - p0) / 2
    m = U.pusat(m); R_ = []
    for j in range(nu):
        a = 2 * math.pi * j / (nu - 1); d = -d1 * math.cos(a) + np.array([0, 0, 1.]) * math.sin(a); R_.append(U.torso.luar(m, u(d), .5))
    R_ = isi_bolong(np.array(R_)[None])[0]
    for _ in range(3): R_ = np.concatenate([R_[-2:-1], R_, R_[1:2]]); R_ = (R_[:-2] + R_[1:-1] * 2 + R_[2:]) / 4
    n_ = u(np.cross(d1, [0, 0, 1.]))
    for j in range(nu):
        a = 2 * math.pi * j / (nu - 1); d = u(-d1 * math.cos(a) + np.array([0, 0, 1.]) * math.sin(a))
        for i in range(3): G[i, j] = m + d * (R_[j] + .026) + n_ * (i - 1) * .018 * s
    P._balik = arah_luar_cincin(G, m); P.kisi(G, .004, "kulit", "tali", lingkar=True); P._balik = None
    return jadi(P, "tali_silang")


def arah_luar_cincin(G, m):
    n = np.cross(G[1:, :-1] - G[:-1, :-1], G[:-1, 1:] - G[:-1, :-1]); return (n * (G[:-1, :-1] - m)).sum() > 0


@potong("bulu_bahu", 1300, 480)
def bulu_bahu(U):
    """Mantel bulu tebal di bahu Pendekar Kapak."""
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan)
    yn = k["neck"][1] + .012 * s; nu, nv = 45, 9; G = np.zeros((nv, nu, 3)); pt = U.pusat(np.array([0, U.ybh, 0])); lb = abs(k["upperarm.l"][0]) + .105 * s; rg = np.random.default_rng(4); ac = rg.normal(size=nu)
    for i in range(nv):
        v = i / (nv - 1); t = math.sin(math.pi * min(1, v * 1.0)) ** .6
        for j in range(nu):
            a = -math.pi + 2 * math.pi * j / (nu - 1); e = smooth_(v * 1.7) ** .85; tb_ = .026 * t * s
            rx = .068 * s + (lb - .068 * s) * e; rz = .074 * s + .105 * s * e + tb_
            y = yn - (.040 * v + .125 * smooth_((v - .2) / .8) ** 1.1) * s + tb_ * (1 - v) - (.05 * s * v * abs(math.cos(a)) ** 3) + .010 * ac[j % (nu - 1)] * s * v
            G[i, j] = [math.sin(a) * (rx + tb_), y, pt[2] + .008 + math.cos(a) * rz]
    P._balik = arah_luar(G); q = P.kisi(G, .012, "bulu", "bulu", lingkar=True); P._balik = None
    v = q.v; ln = np.clip((np.abs(v[:, 0]) - .10 * s) / (.12 * s), 0, 1) * .6; w = np.zeros((len(v), NB)); kr = v[:, 0] > 0
    w[:, IDX["chest"]] = 1 - ln; w[kr, IDX["upperarm.l"]] = ln[kr] * .5; w[kr, IDX["clavicle.l"]] = ln[kr] * .5; w[~kr, IDX["upperarm.r"]] = ln[~kr] * .5; w[~kr, IDX["clavicle.r"]] = ln[~kr] * .5; q.w = w
    return jadi(P, "bulu_bahu")


@potong("kilt", 900, 340)
def kilt(U):
    """Rok kulit & bulu Pendekar Kapak: lembar depan-belakang dan kepingan samping."""
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan); y1 = U.ypg - .02 * s
    for a, lb, y0, mt, nm in ((0, 24, .30, "kulit", "depan"), (180, 40, .30, "bulu", "belakang"), (62, 36, .20, "bulu", "kiri"), (-62, 36, .20, "bulu", "kanan"), (118, 26, .24, "kulit", "k2"), (-118, 26, .24, "kulit", "k3")):
        q = U.lingkar(P, y1, y1 - (y0 + .06) * s, 7, a - lb, a + lb, 9, kulit=U.torso_kaki, lepas=0, halus=8, nama=nm, mat=mt, maks=.34, tebal=.006, bentuk=lambda u_, v, a_, mt=mt: (.030 if mt == "bulu" else .024) + .042 * v); bobot_rok(U, q, .85)
    pita_badan(U, P, y1 + .008 * s, .070 * s, .034, "sabuk", "kulit2")
    c = U.pusat(np.array([0, y1 + .008 * s, 0])); r = U.torso.luar(c, np.array([0, 0, 1.]), .4)
    bubut(P, [(0, .052 * s), (.010, .050 * s), (.018, .034 * s), (.022, .001)], 17, c + [0, 0, r + .036], [0, 0, 1.], [1., 0, 0], "gesper", "baja", {"hips": .5, "spine": .5})
    return jadi(P, "kilt")


@potong("bulu_betis", 520, 200)
def bulu_betis(U):
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan); Kn, An = k["lowerleg.l"], k["foot.l"]
    c = P.tabung(U.kaki, Kn, An, [0, 0, 1.], np.linspace(.16, .74, 8), -180, 180, 19, lepas=0, halus=6, lingkar=True, nama="bulu", mat="bulu", bobot={"lowerleg.l": 1}, R=.2, maks=.13, tebal=.01, bentuk=lambda u_, v, a: .020 + .016 * math.sin(math.pi * v) ** .5 + .004 * math.sin(a * 13)); P.cerminkan(c, "bulu_r")
    for i, t in enumerate((.30, .52)):
        c = P.tabung(U.kaki, Kn, An, [0, 0, 1.], np.linspace(t - .014, t + .014, 2), -180, 180, 15, lepas=.040, halus=4, lingkar=True, nama=f"ikat{i}", mat="kulit2", bobot={"lowerleg.l": 1}, R=.2, maks=.13, tebal=.003); P.cerminkan(c, f"ikat{i}_r")
    return jadi(P, "bulu_betis")


@potong("tabir", 620, 240)
def tabir(U):
    """Kain pinggang depan & belakang ksatria (warna panji)."""
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan); y1 = U.ypg - .03 * s
    for a, lb, nm in ((0, 21, "depan"), (180, 30, "belakang")):
        q = U.lingkar(P, y1, k["lowerleg.l"][1] - .02 * s, 11, lambda v, a=a, lb=lb: a - lb * (1 - .25 * v), lambda v, a=a, lb=lb: a + lb * (1 - .25 * v), 11, kulit=U.torso_kaki, lepas=0, halus=12, nama=nm, mat="kain", maks=.34, tebal=.004,
                      bentuk=lambda u_, v, a_: .044 + .050 * v + .008 * v * math.sin(u_ * 5.5)); bobot_rok(U, q, .8, .2)
    return jadi(P, "tabir")


@potong("selempang", 800, 300)
def selempang(U):
    """Stola bersulam penyihir: dua lembar di depan, melingkari leher."""
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan)
    for sx, nm in ((1, "kiri"), (-1, "kanan")):
        a = sx * 27
        q = U.lingkar(P, U.ybh + .045 * s, k["lowerleg.l"][1] - .10 * s, 17, lambda v, a=a: a - 10 + (0 if v < .3 else -sx * 6 * (v - .3)), lambda v, a=a: a + 10 + (0 if v < .3 else -sx * 6 * (v - .3)), 5, kulit=U.torso_kaki, lepas=0, halus=10, nama=nm, mat="kain", maks=.34, tebal=.004, bentuk=lambda u_, v, a_: .030 + .085 * smooth_((v - .40) / .60))
        w0 = q.w.copy(); bobot_rok(U, q, .75); t = np.clip((q.v[:, 1] - U.ypg) / (.10 * s), 0, 1)[:, None]; q.w = q.w * (1 - t) + w0 * t
    return jadi(P, "selempang")


# ============ JUBAH, TUDUNG, TABUNG PANAH ============
def jubah_punggung(U, lebar=1.0, panjang=1.0):
    """Jubah dari pangkal bahu sampai betis: menyampir di punggung bahu, berlipat dalam, terbelah di bawah, keliman tidak rata."""
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan); rg = np.random.default_rng(12)
    y0, y1 = U.ybh + .050 * s, k["foot.l"][1] + (.215 + (1 - panjang)) * s; hs = np.concatenate([np.linspace(-1, 0, 17), np.linspace(0, 1, 17)]); nu, nv = len(hs), 17; G = np.zeros((nv, nu, 3)); pt = U.pusat(np.array([0, U.ybh, 0]))[2]
    lb = (abs(k["upperarm.l"][0]) + .010 * s) * lebar; zb = min(U.b.punggung(U.ybh - .06 * s, 0), U.b.punggung(U.ypg, 0)); belah = .60; hem = rg.normal(size=nu) * .010 * s
    for i in range(nv):
        v = i / (nv - 1)
        for j, h in enumerate(hs):
            sam = smooth_(1 - v / .16); kn = -1 if j < 17 else 1
            fr = h * math.pi * 3.6 + .5 * math.sin(h * 5 + 1); lp = (math.cos(fr) * (.014 + .030 * v) + math.cos(fr * 2.3 + 1) * .008 * v) * s
            x = h * (lb * (.92 + .02 * v) + .075 * s * v) + math.sin(fr) * .010 * s * v
            if v > belah: x += kn * .060 * s * ((v - belah) / (1 - belah)) ** 1.3 * (1 - abs(h)) ** 1.5
            z = zb - .062 * s - .085 * s * v ** 1.2 + lp * (1 - .7 * sam) + .085 * abs(h) ** 2.4 * s * (1 - .75 * v)
            y = y0 + (y1 - y0) * v - .010 * s * v * math.cos(fr) + (hem[j] if i == nv - 1 else 0)
            if sam > 0:          # baris atas menyampir di atas bahu
                yt = U.ybh + (.092 - .050 * abs(h) ** 1.3) * s; zt = pt + (-.100 + .115 * abs(h) ** 1.4) * s; y = y * (1 - sam) + yt * sam; z = z * (1 - sam) + zt * sam
            G[i, j] = [x, y, z]
    n = np.cross(G[8, 3] - G[7, 3], G[7, 4] - G[7, 3]); P._balik = n[2] < 0
    q = P.kisi(G, 0, "kain", "jubah"); P._balik = None
    buang = [f for f, (i, j) in enumerate((i, j) for i in range(nv - 1) for j in range(nu - 1)) if j == 16 and i / (nv - 1) >= belah]
    satu = {i * nu + 17: i * nu + 16 for i in range(nv) if i / (nv - 1) < belah + .5 / nv}          # di atas belahan kedua sisi berbagi titik: tidak ada retak
    q.f = [tuple(satu.get(x, x) for x in f) for t, f in enumerate(q.f) if t not in buang and not (f and t % (nu - 1) == 16 and t // (nu - 1) / (nv - 1) < belah)]; q.uv = [f for t, f in enumerate(q.uv) if t not in buang and not (t % (nu - 1) == 16 and t // (nu - 1) / (nv - 1) < belah)]; q.mat = q.mat[:len(q.f)]
    v = q.v; w = np.zeros((len(v), NB)); yj = [k["jubah1.m"][1], k["jubah2.m"][1], k["jubah3.m"][1]]
    kol = np.tile(hs, nv); pisah = np.clip((y0 + (y1 - y0) * belah - v[:, 1]) / (.10 * s), 0, 1); lx = np.clip(v[:, 0] / (lb * .9), -1, 1); tanda = np.where(np.tile(np.arange(nu), nv) < 17, -1, 1); lx = lx * (1 - pisah * .6) + tanda * pisah * .6
    L_ = {"l": np.clip(lx, 0, 1), "r": np.clip(-lx, 0, 1)}; L_["m"] = 1 - L_["l"] - L_["r"]
    t = np.clip((yj[0] - v[:, 1]) / (yj[0] - yj[1]), 0, None)          # 0 di ruas 1, 1 di ruas 2, 2 di ruas 3
    r1 = np.clip(1 - t, 0, 1); r2 = np.clip(1 - np.abs(t - 1), 0, 1); r3 = np.clip(t - 1, 0, 1); top = np.clip((v[:, 1] - yj[0]) / .06, 0, 1); sm = r1 + r2 + r3
    for x in "lmr":
        w[:, IDX[f"jubah1.{x}"]] = L_[x] * (r1 / sm) * (1 - top); w[:, IDX[f"jubah2.{x}"]] = L_[x] * r2 / sm; w[:, IDX[f"jubah3.{x}"]] = L_[x] * r3 / sm
    w[:, IDX["chest"]] += top; q.w = w / w.sum(1, keepdims=True)
    # pengait bahu
    for sx in (1, -1):
        c = np.array([sx * lb * .74, y0 - .030 * s, 0]); zd = U.torso.luar(np.array([c[0], c[1], pt]), np.array([0, 0, 1.]), .3); c[2] = pt + (zd if zd == zd else .05) + .018
        bubut(P, [(0, .021 * s), (.006, .021 * s), (.011, .012 * s), (.012, .001)], 11, c, [sx * .35, .25, 1.], [1., 0, 0], "kancing" + ("l" if sx > 0 else "r"), "emas", {"chest": .6, "clavicle.l" if sx > 0 else "clavicle.r": .4})
    return P


potong("jubah", 1300, 420)(lambda U: jadi(jubah_punggung(U), "jubah"))


@potong("tudung", 1500, 500)
def tudung(U):
    bg = kain_mh(U, "donitz_monk_robe_hood", lepas=.002); return uv_penuh(rapikan(bg))


@potong("tudung_turun", 1300, 450)
def tudung_turun(U):
    bg = kain_mh(U, "donitz_monk_robe_hood_off", lepas=.004); return uv_penuh(rapikan(bg))


def uv_penuh(bg):
    a = np.array([x for p in bg.uv for x in p]); lo, hi = a.min(0), a.max(0)
    bg.uv = [[tuple((np.array(x) - lo) / (hi - lo) * .98 + .01) for x in p] for p in bg.uv]; return bg


@potong("tabung_panah", 900, 300)
def tabung_panah(U):
    b, s, k = U.b, U.s, U.b.kepala; P = Panel(b, U.badan); y = U.ybh - .10 * s
    z = b.punggung(y, 0) - .062 * s; c = np.array([.02 * s, y, z]); ax = u([-.42, .90, -.04]); bw = {"chest": 1.0}
    bubut(P, [(-.27 * s, .030 * s), (-.265 * s, .043 * s), (0, .050 * s), (.17 * s, .056 * s), (.185 * s, .060 * s), (.20 * s, .056 * s)], 17, c, ax, [0, 0, -1.], "tabung", "kulit", bw, tebal=.004)
    rg = np.random.default_rng(2)
    for i in range(7):
        a = 2 * math.pi * i / 7; o = c + (np.array([math.cos(a), .4 * math.cos(a), 0]) + np.array([0, 0, math.sin(a)])) * .026 * s; t = ax + rg.normal(size=3) * .05
        bubut(P, [(.12 * s, .004), (.29 * s, .004)], 5, o, t, [1., 0, 0], f"batang{i}", "kayu", bw)
        e = u(t); d1 = u(np.cross(e, [0, 0, 1.])); q = o + e * .235 * s
        for m, d in enumerate((d1, np.cross(e, d1))):
            G = np.array([[q + e * v * .06 * s + d * x * .013 * s * (1 - .3 * v) for x in (-1, 1)] for v in (0, .5, 1)]); P.kisi(G, 0, "sayap", f"bulu{i}{m}", bobot=bw)
    return jadi(P, "tabung_panah")
