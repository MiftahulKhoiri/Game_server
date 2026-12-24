"""Kepala (kulit, mata, alis, bulu mata), tangan, lengan, rambut, dan jenggot untuk pria & wanita. python3 kepala.py [m f]"""
from orang_dasar import *
from PIL import Image
import pickle
KERJA = "/home/claude/kerja/bahan/karakter/hasil"


def simpan(jk, nama, q0, q1=None):
    os.makedirs(f"{KERJA}/pot/{jk}", exist_ok=True)
    isi = lambda q: dict(v=q.v, f=q.f, uv=q.uv, w=q.w, morf=q.morf, c=q.c, n=getattr(q, "nrm", None))
    pickle.dump([isi(q0), isi(q1) if q1 else None], open(f"{KERJA}/pot/{jk}/{nama}.pkl", "wb"))


def ringan(q, tris):
    r = kurangi(q, tris, False)
    if r.c is not None and r is not q and len(r.c[0]) != len(r.f[0]): r.c = None
    r.morf = {}
    if r is not q: r.nrm = None
    else: r.nrm = getattr(q, 'nrm', None)
    return r


ALIS = {"m": {"tegas": "eyebrow012", "tipis": "eyebrow010", "tebal": "eyebrow009", "melengkung": "eyebrow008"}, "f": {"tegas": "eyebrow010", "tipis": "eyebrow006", "tebal": "eyebrow001", "melengkung": "eyebrow011"}}
RAMBUT = {"pendek": ("mh/hair/short02", 2500), "pendek2": ("mh/hair/short04", 2600), "pendek3": ("mh/hair/short01", 2200), "lurus": ("mh/hair/bob02", 1922), "gelombang": ("mh/hair/bob01", 2400), "panjang": ("mh/hair/long01", 2400),
          "ikal": ("mh/hair/afro01", 3400), "kepang": ("mh/hair/braid01", 2192), "kuncir": ("mh/hair/ponytail01", 2400)}


def alfa_kotak(im, uv):
    p = np.array([x for q in uv for x in q])
    return p.min(0), p.max(0)


def bibir(b, bg, jk):
    im = np.asarray(Image.open(f"{OUT}/tek/kulit_{'pria' if jk in 'ma' else 'wanita'}.png").convert("RGB")).astype(float)
    S = im.shape[0]
    r = np.zeros(len(bg.v)); n = np.zeros(len(bg.v))
    for f, q in zip(bg.f, bg.uv):
        for i, (x, y) in zip(f, q):
            if .86 < x < .945 and .43 < y < .54:
                c = im[int((1 - y) * S) % S, int(x * S) % S]
                r[i] += np.clip((c[0] / max((c[1] + c[2]) / 2, 1) - 1.22) / .16, 0, 1); n[i] += 1
    return r / np.maximum(n, 1)


def jenggot_topeng(b, bg):
    """Daerah tumbuh jenggot: rahang, dagu, atas bibir."""
    v, h = bg.v, b.kepala["head"]
    s = b.ukur
    y0 = b.mulut
    x, y, z = np.abs(v[:, 0]) / s, (v[:, 1] - y0) / s, (v[:, 2] - h[2]) / s
    pipi = np.clip((.018 + .10 * np.clip(x - .02, 0, 1) - y) / .014, 0, 1)      # garis atas miring ke telinga
    bawah = np.clip((y + .105) / .03, 0, 1)
    dep = np.clip((z - .005) / .03, 0, 1)
    return pipi * bawah * dep


def rona(b, bg):
    """Rona pipi perempuan (memakai saluran jenggot)."""
    s, v = b.ukur, bg.v; return np.exp(-((np.abs(v[:, 0]) - .041 * s) / (.017 * s)) ** 2 - ((v[:, 1] - b.mulut - .034 * s) / (.015 * s)) ** 2) * (v[:, 2] > b.kepala["head"][2] + .03)


def kulit_kepala(b, bg):
    v, h, s = bg.v, b.kepala["head"], b.ukur
    z = (v[:, 2] - h[2]) / s
    y = (v[:, 1] - b.mulut) / s
    batas = np.interp(z, [-.09, -.02, .02, .045, .075, .10], [-.005, .022, .075, .10, .128, .137]) - .10 * np.clip(np.abs(v[:, 0]) / s - .05, 0, 1) * (z > .04)
    return np.clip((y - batas) / .012, 0, 1) ** 1.2


def jenggot(b, kp):
    """Kumis & jenggot (kartu rambut CC0), beberapa potongan."""
    s, my, h = b.ukur, b.mulut, b.kepala["head"]; out = {}
    def siap(bg, tr):
        for m1 in ("muka_bulat", "muka_persegi", "muka_lancip", "muka_tua", "bicara", "mulut_senyum", "mulut_lebar"): bg.morf[m1] = b.morf(bg, {**MORF, **EKSPRESI}[m1]) if m1 != "muka_tua" else b.morf_V(bg, b.VTUA)
        for f in (bg,): bg.w = np.zeros_like(bg.w); bg.w[:, IDX["head"]] = 1
        q = kurangi(bg, tr, False); warnai(q, None, np.clip(ao(q, [kp], jauh=.04, n=16) * 1.4, 0, 1)); return q
    P_ = K + "/dl/pk/clothes/"
    out["kumis"] = siap(b.pakai(P_ + "rehmanpolanski_moustache_viking"), 420)
    out["jenggot_tebal"] = siap(b.pakai(P_ + "rehmanpolanski_beard_viking"), 1300)
    g = b.pakai(P_ + "rehmanpolanski_beard_viking"); g.saring(lambda c, f: abs(c[0]) < .024 * s); out["jenggot_kambing"] = siap(g, 600)
    g = b.pakai(P_ + "rehmanpolanski_beard_viking"); q = siap(g, 1300); y0 = my - .035 * s
    t = np.clip((y0 - q.v[:, 1]) / (.05 * s), 0, None); q.v[:, 1] -= t * .105 * s; q.v[:, 0] *= 1 - .22 * np.clip(t, 0, 2) * .8; q.v[:, 2] += np.where(t > 0, .012 * np.sin(np.clip(t, 0, 2)) * s, 0)
    q.w[:, IDX["head"]] = 1; out["jenggot_penyihir"] = q
    return out


def rapikan_(r, pilih):
    from busana import rapikan
    a = r.asal; r.saring(pilih); r.asal = a; return r


def kartu_dahi(b, kp, r, seed=1, panjang=.045, belah=False):
    """Helai kartu sepanjang garis rambut: berakar di kulit dahi/pelipis, menyapu ke belakang menutup tepi rambut."""
    from mathutils.bvhtree import BVHTree
    from mathutils import Vector
    s, h = b.ukur, b.kepala["head"]; V = np.concatenate([kp.v, r.v]); n = len(kp.v); F = [tuple(f) for f in kp.f] + [tuple(i + n for i in f) for f in r.f]; t = BVHTree.FromPolygons([tuple(p) for p in V], F); nk = len(kp.f); c = h + np.array([0, .070, .010]) * s; rg = np.random.default_rng(seed)
    def luar(az, el):
        d = np.array([math.sin(az) * math.cos(el), math.sin(el), math.cos(az) * math.cos(el)]); q = t.ray_cast(Vector(c + d * .4), Vector(-d), .4); return (np.array(q[0]), np.array(q[1]), q[2] >= nk) if q[0] else None
    v, f, uv, w, nr = [], [], [], [], []
    for az in np.radians(np.concatenate([np.linspace(-86, 86, 64), rg.uniform(-84, 84, 44)])):
        az = az + rg.normal() * .02; e0 = None
        for el in np.radians(np.arange(5, 88, 1.5)):
            q = luar(az, el)
            if q and q[2]: e0 = el; break
        if e0 is None or e0 > math.radians(80): continue
        el = e0 - math.radians((1 + 9.5 * rg.random() ** 1.7) if abs(az) < 1.0 else rg.uniform(0, 6)); L = panjang * s * rg.uniform(.7, 1.25); kol = rg.integers(8); lb = .0070 * s * rg.uniform(.7, 1.4); sisi = (1 if az > 0 else -1) * (.9 if belah else .42) + rg.normal() * .30; k0 = len(v); aa, ee = az, el
        for i in range(5):
            u_ = i / 4; q = luar(aa, ee)
            if q is None: break
            p, m = q[0], q[1]; m = m if m @ (p - c) > 0 else -m; tinggi = (.0008 + .0042 * math.sin(math.pi * min(1, u_ * 1.1)) + .0012 * u_) * s; up = u(np.array([0, 1., 0]) - m * m[1]); sm = u(np.cross(m, up)); g = u(up + sm * sisi); lt = np.cross(m, g)
            for x in (-1, 1): v.append(p + m * tinggi + lt * x * lb * (1 - .35 * u_)); w.append(IDX["head"]); nr.append(m * .75 + up * .25)
            p2 = p + g * L / 4; e = p2 - c; aa = math.atan2(e[0], e[2]); ee = math.atan2(e[1], math.hypot(e[0], e[2]))
        nb = (len(v) - k0) // 2
        for i in range(nb - 1):
            a0 = k0 + 2 * i; f.append((a0, a0 + 1, a0 + 3, a0 + 2)); q0, q1 = 1 - i / 4, 1 - (i + 1) / 4; x0, x1 = (kol + .04) / 8, (kol + .96) / 8; uv.append([(x0, q0), (x1, q0), (x1, q1), (x0, q1)])
    W = np.zeros((len(v), NB)); W[np.arange(len(v)), w] = 1; q = Bagian(np.array(v), f, uv, W); ikat(q, kp); q.w = W; q.morf = {m: d for m, d in q.morf.items() if m.startswith("muka_")}; q.nrm = u(np.array(nr)); return warnai(q)


def buat(jk):
    b = badan(jk); sj = {"a": "m", "b": "f"}.get(jk, jk)
    s = b.ukur
    h = b.kepala["head"]
    lh = b.kepala["neck"]
    isi = {}
    semua = {**MORF, **EKSPRESI}
    # kulit kepala + leher
    kp = b.kulit(lambda c, f: c[1] > lh[1] - .17 * s and abs(c[0]) < .19 * s)
    uvmulut = np.array([[x for x in q[0]] for q in kp.uv])
    for n, d in semua.items():
        kp.morf[n] = b.morf(kp, d)
    morf_badan(b, kp)
    if jk in "mf": kp.morf["muka_tua"] = b.morf_V(kp, b.VTUA)
    m = [i for i, r in enumerate(bibir(b, kp, jk)) if r > .5]
    b.mulut = kp.v[m][:, 1].mean()
    # muka tetap rapat; belakang kepala & leher dikurangi
    def depan(c, f):
        return c[2] > h[2] + .055 * s and c[1] > b.mulut - .055 * s and c[1] < b.mulut + .125 * s and abs(c[0]) < .062 * s
    T0 = kp.nsegi()
    import bpy
    ob = ke_blender(kp)
    vg = ob.vertex_groups.new(name="k")
    c = kp.v
    jauh = np.clip((np.abs(c[:, 0]) / s - .045) / .03, 0, 1) + np.clip((h[2] + .06 * s - c[:, 2]) / (.03 * s), 0, 1) + np.clip((b.mulut - .05 * s - c[:, 1]) / (.02 * s), 0, 1) + np.clip((c[:, 1] - b.mulut - .115 * s) / (.02 * s), 0, 1)
    for i, x in enumerate(np.clip(jauh, .15, .62)):
        vg.add([i], float(x), 'REPLACE')
    d = ob.modifiers.new("d", 'DECIMATE'); d.ratio = 4300 / T0; d.vertex_group = "k"; d.vertex_group_factor = 1.5; d.use_collapse_triangulate = True
    q = dari_blender(ob, kp); bpy.data.objects.remove(ob)
    warnai(q, bibir(b, q, jk), np.clip(ao(q, jauh=.12) * 1.25, 0, 1), (jenggot_topeng(b, q) if jk in 'ma' else rona(b, q)), kulit_kepala(b, q))
    isi["kepala"] = q
    # mata, bulu mata, alis
    e = b.pakai(MH + "/eyes/low-poly")
    for n, d_ in semua.items():
        e.morf[n] = b.morf(e, d_)
    if jk in "mf": e.morf["muka_tua"] = b.morf_V(e, b.VTUA)
    ey = h[1] + .0
    A = np.clip(ao(e, [q], jauh=.03, n=24) * 1.3, .35, 1)
    warnai(e, None, A); isi["mata"] = e
    petak = []           # atlas alis + bulu mata: 1024 x 512, tiap petak 512x128
    at = Image.new("RGBA", (1024, 512), (0, 0, 0, 0))

    def kartu(aset, no):
        bg = b.pakai(aset)
        im = Image.open([p for p in glob.glob(aset + "/*.png") if "norm" not in p.lower()][0]).convert("RGBA")
        lo, hi = alfa_kotak(im, bg.uv)
        lo, hi = np.maximum(lo, 0), np.minimum(hi, 1)
        W_, H_ = im.size
        k = im.crop((int(lo[0] * W_), int((1 - hi[1]) * H_), max(int(hi[0] * W_), 2), max(int((1 - lo[1]) * H_), 2))).resize((508, 124), Image.LANCZOS)
        ox, oy = (no % 2) * 512 + 2, (no // 2) * 128 + 2
        at.paste(k, (ox, oy))
        bg.uv = [[((ox + np.clip((x - lo[0]) / (hi[0] - lo[0]), 0, 1) * 508) / 1024, 1 - (oy + (1 - np.clip((y - lo[1]) / (hi[1] - lo[1]), 0, 1)) * 124) / 512) for x, y in p] for p in bg.uv]
        for n, d_ in semua.items():
            bg.morf[n] = b.morf(bg, d_)
        if jk in "mf": bg.morf["muka_tua"] = b.morf_V(bg, b.VTUA)
        return bg
    L = kurangi(kartu(MH + ("/eyelashes/eyelashes02" if sj == "f" else "/eyelashes/eyelashes01"), 0), 260, False)
    warnai(L); isi["bulu_mata"] = L
    for i, (n, a) in enumerate(ALIS[sj].items()):
        g = kurangi(kartu(f"{MH}/eyebrows/{a}", 2 + i), 200, False)
        T, _ = segitiga(g.f); g.v = g.v + normal(g.v, T) * .0006
        warnai(g); isi["alis_" + n] = g
    a = np.asarray(at).astype(float) / 255
    g = a[..., :3].mean(-1); m_ = a[..., 3] > .3
    g = np.clip(g / max(g[m_].mean(), .02) * .5, .25, .85)
    if jk in "mf": Image.fromarray((np.stack([g, g, g, a[..., 3]], -1) * 255).astype("u1")).save(f"{OUT}/tek/alis_{jk}.png")
    for n_, x in isi.items(): simpan(jk, n_, x, ringan(x, 1700) if n_ == "kepala" else None)
    print(jk, {k: v.nsegi() for k, v in isi.items()}, "asal", T0)
    # tangan & lengan
    for nama, pilih, tr in (("tangan", lambda s_: ["hand." + s_, "thumb1." + s_, "thumb2." + s_, "index1." + s_, "index2." + s_, "mid1." + s_, "mid2." + s_], 1100),):
        ti = []
        for s_ in "lr":
            ix = [IDX[x] for x in pilih(s_)] ; ld = IDX["lowerarm." + s_]
            P0, P1 = b.kepala["lowerarm." + s_], b.kepala["hand." + s_]
            r = b.kulit(lambda c, f: b.W[list(f)][:, ix + [ld]].sum(1).mean() > .5 and (c - P0) @ (P1 - P0) / ((P1 - P0) @ (P1 - P0)) > .62)
            ti.append(r)
        g = gabung(*ti); morf_badan(b, g); g = kurangi(g, tr)
        warnai(g, None, np.clip(ao(g, jauh=.05, n=24) * 1.2, 0, 1))
        isi2 = {nama: g}
    ix = [[IDX[f"{t}.{s_}"] for t in ("upperarm", "lowerarm")] for s_ in "lr"]
    g = gabung(*[b.kulit(lambda c, f, ix=i: b.W[list(f)][:, ix].sum(1).mean() > .35) for i in ix]); morf_badan(b, g); g = kurangi(g, 1000)
    warnai(g, None, np.clip(ao(g, jauh=.1, n=24) * 1.2, 0, 1)); isi2["lengan"] = g
    for n_, x in isi2.items(): simpan(jk, n_, x, ringan(x, 420))
    rm = {}
    for n, (p, tr) in RAMBUT.items():
        r = b.pakai(K + "/dl/" + p)
        if n in ("lurus", "gelombang", "kepang"):          # poni yang menutup mata & separuh muka dibuang
            r = rapikan_(r, lambda c, f: not (c[2] > h[2] + .055 * s and abs(c[0]) < .060 * s and b.mulut - .05 * s < c[1] < b.mulut + .098 * s))
        for m1 in ("muka_bulat", "muka_persegi", "muka_lancip"):
            r.morf[m1] = b.morf(r, MORF[m1])
        T, _ = segitiga(r.f); r.v = r.v + normal(r.v, T) * .0045
        ck = h + np.array([0, .075, .010]) * s; e_ = r.v - ck; at = np.clip((e_[:, 1] / s + .02) / .06, 0, 1)[:, None]; r.v = r.v + e_ * [.05, .075, .06] * at * (1.25 if n.startswith("pendek") else 1.0)      # volume
        r = kurangi(r, tr, False)
        if n in ("panjang", "kepang", "kuncir"):      # ujung rambut mengikuti ruas goyang
            y = [b.kepala[f"rambut{i}"][1] for i in (1, 2, 3)]
            t = np.clip((y[0] - r.v[:, 1]) / (y[0] - y[2]), 0, 1) * np.clip((h[2] + .05 * s - r.v[:, 2]) / (.05 * s), 0, 1)
            w = np.zeros_like(r.w)
            w[:, IDX["head"]] = np.clip(1 - 2 * t, 0, 1); w[:, IDX["rambut2"]] = 1 - np.abs(2 * t - 1); w[:, IDX["rambut3"]] = np.clip(2 * t - 1, 0, 1)
            r.w = w
        else:
            r.w = np.zeros_like(r.w); r.w[:, IDX["head"]] = 1
        warnai(r, None, np.clip(ao(r, [q], jauh=.06, n=20) * 1.35, 0, 1)); rm[n] = r
    for n_ in ("pendek2", "pendek3", "ikal", "kuncir", "pendek", "kepang", "gelombang", "lurus"):
        rm["d_" + n_] = kartu_dahi(b, q, rm[n_], 3, {"panjang": .075, "kuncir": .065, "ikal": .022}.get(n_, .042), n_ == "panjang")
    if jk == "m": rm.update(jenggot(b, q))
    for n_, x in rm.items(): simpan(jk, "r_" + n_ if n_ in RAMBUT else n_, x, ringan(x, max(420, x.nsegi() // 4)))
    json.dump({"tulang": TULANG, "induk": [TULANG.index(INDUK[t]) if INDUK[t] else -1 for t in TULANG], "basis": [b.tulang_diam()[t].tolist() for t in TULANG], "letak": [np.asarray(b.kepala.get(t, [0, 0, 0]), float).tolist() for t in TULANG], "tinggi": TINGGI[jk]}, open(f"{KERJA}/rangka_{jk}.json", "w"))
    print({k: v.nsegi() for k, v in rm.items()})
    return b


if __name__ == "__main__":
    siap_baku = False
    for j in [x for x in sys.argv[1:] if x in "mfab"] or ["m", "f", "a", "b"]:
        if j != "m" and not siap_baku:
            badan("m")
        siap_baku = True; buat(j)
