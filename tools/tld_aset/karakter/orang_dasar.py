"""Badan-badan dasar: pria, wanita (pahlawan) dan tubuh warga. Wajah disetel lewat target MakeHuman (CC0)."""
from inti import *

TG = {"m": dict(gender=1, age=.56, muscle=.70, weight=.48, proportions=.88, height=.62, cupsize=.5, firmness=.5),
      "f": dict(gender=0, age=.47, muscle=.56, weight=.44, proportions=.95, height=.56, cupsize=.45, firmness=.7)}
TG["a"] = dict(gender=1, age=.235, muscle=.5, weight=.5, proportions=.6, height=.5, cupsize=.5, firmness=.5)      # anak laki-laki
TG["b"] = dict(gender=0, age=.235, muscle=.5, weight=.48, proportions=.6, height=.5, cupsize=.3, firmness=.5)     # anak perempuan
TINGGI = {"m": 1.80, "f": 1.71, "a": 1.24, "b": 1.20}
WAJAH_M = {"head/head-oval": .25, "head/head-rectangular": .15, "chin/chin-width-incr": .18, "chin/chin-prominent-incr": .25, "chin/chin-jaw-drop-incr": .12, "chin/chin-bones-incr": .35,
           "cheek/l-cheek-bones-incr": .35, "cheek/l-cheek-inner-decr": .2, "nose/nose-scale-horiz-decr": .22, "nose/nose-point-width-decr": .2, "nose/nose-hump-incr": .06,
           "eyes/l-eye-scale-incr": .16, "eyes/l-eye-height2-incr": .08, "mouth/mouth-angles-up": .15, "mouth/mouth-scale-horiz-incr": .10, "mouth/mouth-lowerlip-volume-incr": .12, "neck/neck-scale-horiz-incr": .15}
WAJAH_F = {"head/head-oval": .45, "chin/chin-width-decr": .30, "chin/chin-triangle": .22, "chin/chin-height-decr": .10, "cheek/l-cheek-bones-incr": .30, "cheek/l-cheek-volume-incr": .10,
           "nose/nose-scale-horiz-decr": .35, "nose/nose-scale-vert-decr": .16, "nose/nose-point-width-decr": .30, "nose/nose-point-up": .16, "nose/nose-volume-decr": .2,
           "eyes/l-eye-scale-incr": .42, "eyes/l-eye-height2-incr": .15, "eyes/l-eye-corner2-up": .25, "eyebrows/eyebrows-trans-up": .15,
           "mouth/mouth-upperlip-volume-incr": .35, "mouth/mouth-lowerlip-volume-incr": .40, "mouth/mouth-scale-horiz-decr": .05, "mouth/mouth-angles-up": .12, "neck/neck-scale-horiz-decr": .2, "head/head-scale-horiz-decr": .08}
if os.path.isdir(TGT + "/neck") and not os.path.exists(TGT + "/neck/neck-scale-horiz-incr.target.gz"):
    WAJAH_M.pop("neck/neck-scale-horiz-incr"); WAJAH_F.pop("neck/neck-scale-horiz-decr")
X = "expression/units/caucasian/"
WAJAH_M.update({"head/head-fat-decr": .35, "head/head-rectangular": .30, "chin/chin-width-incr": .32, "chin/chin-bones-incr": .75, "chin/chin-height-incr": .16, "chin/chin-prominent-incr": .35, "cheek/l-cheek-bones-incr": .65, "cheek/l-cheek-inner-decr": .50, "cheek/l-cheek-volume-decr": .45,
                "forehead/forehead-nubian-decr": .0, "eyebrows/eyebrows-trans-forward": .35, "eyebrows/eyebrows-trans-up": .12, "eyebrows/eyebrows-trans-down": .0, "eyes/l-eye-scale-incr": .10, "nose/nose-hump-incr": .16, "nose/nose-scale-vert-incr": .12, "nose/nose-scale-depth-incr": .12})
WAJAH_M[X + "mouth-compression"] = .45; WAJAH_F[X + "mouth-compression"] = .40          # bibir terkatup saat diam
EKSPRESI = {"kedip": {X + "eye-left-closure": 1.0, X + "eye-right-closure": 1.0}, "bicara": {X + "mouth-open": .42, X + "mouth-part-later": .15}}
MORF = {
    "muka_bulat": {"head/head-round": .75, "head/head-fat-incr": .35, "cheek/l-cheek-volume-incr": .5},
    "muka_persegi": {"head/head-square": .65, "chin/chin-width-incr": .55, "chin/chin-bones-incr": .4},
    "muka_lancip": {"head/head-invertedtriangular": .45, "chin/chin-width-decr": .55, "chin/chin-triangle": .5, "chin/chin-height-incr": .2, "cheek/l-cheek-volume-decr": .4},
    "mata_sipit": {"eyes/l-eye-height1-decr": .5, "eyes/l-eye-height2-decr": .75, "eyes/l-eye-height3-decr": .5, "eyes/l-eye-epicanthus-in": .5},
    "mata_besar": {"eyes/l-eye-scale-incr": .55, "eyes/l-eye-height2-incr": .55, "eyes/l-eye-height1-incr": .3},
    "mata_tajam": {"eyes/l-eye-corner2-up": .85, "eyes/l-eye-corner1-down": .35, "eyes/l-eye-height2-decr": .35, "eyebrows/eyebrows-angle-up": .55},
    "hidung_kecil": {"nose/nose-scale-horiz-decr": .3, "nose/nose-scale-vert-decr": .4, "nose/nose-scale-depth-decr": .45, "nose/nose-point-up": .25},
    "hidung_mancung": {"nose/nose-scale-depth-incr": .55, "nose/nose-hump-incr": .30, "nose/nose-scale-vert-incr": .25, "nose/nose-width1-decr": .3},
    "hidung_lebar": {"nose/nose-scale-horiz-incr": .75, "nose/nose-nostrils-width-incr": .6, "nose/nose-point-width-incr": .5, "nose/nose-flaring-incr": .3},
    "mulut_senyum": {X + "mouth-corner-puller": .55, X + "mouth-elevation": .12},
    "mulut_tipis": {"mouth/mouth-upperlip-height-decr": .7, "mouth/mouth-lowerlip-height-decr": .7, "mouth/mouth-lowerlip-volume-decr": .6, "mouth/mouth-upperlip-volume-decr": .6},
    "mulut_lebar": {"mouth/mouth-scale-horiz-incr": .75, "mouth/mouth-lowerlip-volume-incr": .3},
    "mulut_datar": {"mouth/mouth-angles-down": .35},
    "alis_naik": {"eyebrows/eyebrows-angle-down": .5, "eyebrows/eyebrows-trans-up": .3},
}


def ada(d):
    for n in d:
        for m in (n, n.replace("/l-", "/r-")):
            if not os.path.exists(f"{TGT}/{m}.target.gz"):
                raise SystemExit("target tidak ada: " + m)


for d in [WAJAH_M, WAJAH_F, *MORF.values(), *EKSPRESI.values()]:
    ada(d)


WAJAH_A = {"eyes/l-eye-scale-incr": .30, "nose/nose-scale-vert-decr": .15, "head/head-round": .25, "cheek/l-cheek-volume-incr": .25}
WAJAH = {"m": WAJAH_M, "f": WAJAH_F, "a": WAJAH_A, "b": dict(WAJAH_A, **{"mouth/mouth-upperlip-volume-incr": .2, "eyes/l-eye-scale-incr": .42})}


def badan(jk, **k):
    tg = TINGGI[jk]
    b = Badan(TG[jk], WAJAH[jk], tinggi=tg, **k)
    b.jk = jk
    mk = dict(TG[jk])
    b.VB = {}
    for n, g in (("tubuh_lebar", dict(weight=.92)), ("tubuh_kurus", dict(weight=.12)), ("tubuh_otot", dict(muscle=1.0 if jk == "m" else .92))):
        if jk in "ab" and n == "tubuh_otot": continue
        b.VB[n] = Badan(dict(mk, **g), WAJAH[jk], tinggi=tg).V0
    if jk in "mf":        # wajah tua: hanya kepala & leher
        T = Badan(dict(mk, age=.93, muscle=.45), WAJAH[jk], tinggi=tg).V0; hw = b.W[:, [IDX["head"], IDX["neck"]]].sum(1, keepdims=True)
        # dipasang di sekitar kepala sendiri supaya letaknya tidak bergeser
        m = b.W[:, IDX["head"]] > .9; g = T[m].mean(0) - b.V0[m].mean(0)
        b.VTUA = b.V0 + (T - g - b.V0) * hw
    return b


def morf_badan(b, bg, kepala=False):
    """Morf bentuk tubuh; kepala tetap kecuali diminta."""
    for n, V in b.VB.items():
        d = b.morf_V(bg, V)
        pj = d.copy()
        hw = bg.w[:, [IDX["head"]]].sum(1)
        bg.morf[n] = pj * (1 - .55 * hw)[:, None]


def ao(bg, lain=(), n=40, jauh=.35, seed=1):
    """Keteduhan per titik (sinar ke segala arah)."""
    from mathutils.bvhtree import BVHTree
    from mathutils import Vector
    V, F = [], []
    for q in (bg, *lain):
        k = len(V); V += [tuple(p) for p in q.v]; F += [tuple(i + k for i in f) for f in q.f]
    t = BVHTree.FromPolygons(V, F)
    T, _ = segitiga(bg.f)
    N = normal(bg.v, T)
    rng = np.random.default_rng(seed)
    d = u(rng.normal(size=(n, 3)))
    out = np.ones(len(bg.v))
    for i, (p, m) in enumerate(zip(bg.v, N)):
        q = d @ m
        dd = np.where(q[:, None] < 0, -d, d); a = np.abs(q)
        o = Vector(p + m * .0025)
        h = sum(w * (1 - min(1, r[3] / jauh)) ** 1 for r, w in ((t.ray_cast(o, Vector(x), jauh), w) for x, w in zip(dd, a)) if r[0])
        out[i] = 1 - h / max(a.sum(), 1e-6) if a.sum() == a.sum() else 1
    return out


def warnai(bg, r=None, g=None, b=None, a=None):
    """Isi warna titik (R G B A) per titik."""
    n = len(bg.v)
    C = np.stack([np.zeros(n) if r is None else r, np.ones(n) if g is None else g, np.zeros(n) if b is None else b, np.zeros(n) if a is None else a], 1)
    bg.c = [[tuple(C[i]) for i in f] for f in bg.f]
    return bg
