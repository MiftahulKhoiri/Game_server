"""Kepala (kulit, mata, alis, bulu mata), tangan, lengan, rambut, dan jenggot untuk pria & wanita. python3 kepala.py [m f]"""
from orang_dasar import *
from PIL import Image

ALIS = {"m": {"tegas": "eyebrow003", "tipis": "eyebrow001", "tebal": "eyebrow009", "melengkung": "eyebrow012"}, "f": {"tegas": "eyebrow006", "tipis": "eyebrow010", "tebal": "eyebrow002", "melengkung": "eyebrow004"}}
RAMBUT = {"pendek": ("mh/hair/short02", 3300), "pendek2": ("mh/hair/short04", 2600), "pendek3": ("mh/hair/short01", 2600), "lurus": ("mh/hair/bob02", 1922), "gelombang": ("mh/hair/bob01", 3200), "panjang": ("mh/hair/long01", 3000),
          "ikal": ("mh/hair/afro01", 3400), "kepang": ("mh/hair/braid01", 2192), "kuncir": ("mh/hair/ponytail01", 3000)}


def alfa_kotak(im, uv):
    p = np.array([x for q in uv for x in q])
    return p.min(0), p.max(0)


def bibir(b, bg, jk):
    im = np.asarray(Image.open(f"{OUT}/tek/kulit_{'pria' if jk == 'm' else 'wanita'}.png").convert("RGB")).astype(float)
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


def kulit_kepala(b, bg):
    v, h, s = bg.v, b.kepala["head"], b.ukur
    z = (v[:, 2] - h[2]) / s
    y = (v[:, 1] - b.mulut) / s
    batas = np.interp(z, [-.09, -.02, .02, .045, .075, .10], [-.005, .022, .075, .10, .128, .137]) - .10 * np.clip(np.abs(v[:, 0]) / s - .05, 0, 1) * (z > .04)
    return np.clip((y - batas) / .012, 0, 1) ** 1.2


def buat(jk):
    b = badan(jk)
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
    d = ob.modifiers.new("d", 'DECIMATE'); d.ratio = 5600 / T0; d.vertex_group = "k"; d.vertex_group_factor = 1.5; d.use_symmetry = True; d.symmetry_axis = 'X'; d.use_collapse_triangulate = True
    q = dari_blender(ob, kp); bpy.data.objects.remove(ob)
    warnai(q, bibir(b, q, jk), np.clip(ao(q, jauh=.12) * 1.25, 0, 1), jenggot_topeng(b, q), kulit_kepala(b, q))
    isi["kepala"] = q
    # mata, bulu mata, alis
    e = b.pakai(MH + "/eyes/low-poly")
    for n, d_ in semua.items():
        e.morf[n] = b.morf(e, d_)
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
        return bg
    L = kurangi(kartu(MH + ("/eyelashes/eyelashes02" if jk == "f" else "/eyelashes/eyelashes01"), 0), 260, False)
    warnai(L); isi["bulu_mata"] = L
    for i, (n, a) in enumerate(ALIS[jk].items()):
        g = kurangi(kartu(f"{MH}/eyebrows/{a}", 2 + i), 200, False)
        T, _ = segitiga(g.f); g.v = g.v + normal(g.v, T) * .0006
        warnai(g); isi["alis_" + n] = g
    a = np.asarray(at).astype(float) / 255
    g = a[..., :3].mean(-1); m_ = a[..., 3] > .3
    g = np.clip(g / max(g[m_].mean(), .02) * .5, .25, .85)
    Image.fromarray((np.stack([g, g, g, a[..., 3]], -1) * 255).astype("u1")).save(f"{OUT}/tek/alis_{jk}.png")
    tulis_glb(f"{OUT}/{jk}/kepala.glb", b, isi)
    print(jk, {k: v.nsegi() for k, v in isi.items()}, "asal", T0)
    # tangan & lengan
    for nama, pilih, tr in (("tangan", lambda s_: ["hand." + s_, "thumb1." + s_, "thumb2." + s_, "index1." + s_, "index2." + s_, "mid1." + s_, "mid2." + s_], 1500),):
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
    g = gabung(*[b.kulit(lambda c, f, ix=i: b.W[list(f)][:, ix].sum(1).mean() > .35) for i in ix]); morf_badan(b, g); g = kurangi(g, 1500)
    warnai(g, None, np.clip(ao(g, jauh=.1, n=24) * 1.2, 0, 1)); isi2["lengan"] = g
    tulis_glb(f"{OUT}/{jk}/tangan.glb", b, isi2)
    rm = {}
    for n, (p, tr) in RAMBUT.items():
        r = b.pakai(K + "/dl/" + p)
        for m1 in ("muka_bulat", "muka_persegi", "muka_lancip"):
            r.morf[m1] = b.morf(r, MORF[m1])
        T, _ = segitiga(r.f); r.v = r.v + normal(r.v, T) * .0022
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
    tulis_glb(f"{OUT}/{jk}/rambut.glb", b, rm)
    print({k: v.nsegi() for k, v in rm.items()})
    return b


if __name__ == "__main__":
    for j in [x for x in sys.argv[1:] if x in "mf"] or ["m", "f"]:
        if j == "f" and BAKU is None:
            badan("m")
        buat(j)
