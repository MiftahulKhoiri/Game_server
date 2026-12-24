"""Ametis (tokoh milik pemilik, bahan_pemilik/karakter_favorit.glb) -> rangka bersama + kaki & jari, <= 22 rb segitiga, normal dipanggang dari model asli,
tulang rambut/pita/rok bergerak, kelopak berkedip. Rupa, rambut, dan busana TIDAK diubah. python3 ametis.py -> K/antara/ametis.{json,bin} + tek/ametis_*.webp"""
from orang_dasar import *
from glb import Glb
from jadikan import sudut, KERJA
from PIL import Image
import io
from mathutils.bvhtree import BVHTree
from mathutils import Vector
from scipy.ndimage import distance_transform_edt, gaussian_filter

SRC = "/home/claude/kerja/bahan_pemilik/karakter_favorit.glb"
S = .90          # 2,0 satuan (dengan hak & hiasan rambut) -> 1,80 m
g = Glb(SRC); j = g.j
node = {q["name"]: i for i, q in enumerate(j["nodes"]) if "name" in q}
induk = {c: i for i, q in enumerate(j["nodes"]) for c in q.get("children", [])}
sk = j["skins"][0]; nm = [j["nodes"][i]["name"] for i in sk["joints"]]
ib = g.acc(sk["inverseBindMatrices"]).reshape(-1, 4, 4).transpose(0, 2, 1); JP = {n: np.linalg.inv(m)[:3, 3] * S for n, m in zip(nm, ib)}


def ambil(i):
    p = j["meshes"][i]["primitives"][0]; a = p["attributes"]
    return p, g.acc(a["POSITION"]).astype(float), g.acc(p["indices"]).reshape(-1, 3).astype(int), g.acc(a["TEXCOORD_0"]).astype(float), a


p, V, F, UV, a = ambil(0); V = V * S
J, Wt = g.acc(a["JOINTS_0"]).astype(int), g.acc(a["WEIGHTS_0"]).astype(float)
Wa = np.zeros((len(V), len(nm))); np.add.at(Wa, (np.arange(len(V))[:, None], J), Wt); Wa /= np.maximum(Wa.sum(1, keepdims=True), 1e-9)
w = lambda *n: sum(Wa[:, nm.index(x)] for x in n)

# ---- sendi ----
Mb = badan("m"); Fb = badan("f"); Bf = Fb.tulang_diam(); Kf = Fb.kepala
kaki_ = w(*[x for x in nm if x.startswith(("ribbon", "skirt", "hair", "upperarm", "forearm", "hand"))]) < .3
def tengah(y0, y1, sx=1):
    m = kaki_ & (V[:, 1] > y0 * S) & (V[:, 1] < y1 * S) & (V[:, 0] * sx > .01); q = V[m]; return (q.min(0) + q.max(0)) / 2
H = {"root": np.zeros(3), "hips": np.array([0, 1.085 * S, .055 * S])}
for a_, b_ in (("spine", "spine"), ("chest", "chest"), ("neck", "neck"), ("head", "head")): H[a_] = JP[b_].copy()
H["spine"] = H["hips"] * .72 + H["chest"] * .28; H["spine2"] = H["hips"] * .40 + H["chest"] * .60
pa, lt, tm = tengah(.84, .90), tengah(.64, .70), tengah(.15, .19); uk = tengah(.0, .05)
H["upperleg.l"] = np.array([pa[0] * .92, 1.055 * S, pa[2]]); H["lowerleg.l"] = np.array([lt[0], .655 * S, lt[2] - .004]); H["foot.l"] = np.array([tm[0], .135 * S, tm[2] - .010])
m = kaki_ & (V[:, 1] < .05 * S) & (V[:, 0] > 0); zf = V[m][:, 2]; H["toes.l"] = np.array([V[m][:, 0].mean(), .025 * S, zf.min() + (zf.max() - zf.min()) * .66]); ujung_jk = np.array([H["toes.l"][0], .02 * S, zf.max()])
H["clavicle.l"] = np.array([.022, H["chest"][1] + .13 * S, H["chest"][2]]); H["upperarm.l"] = JP["upperarmL"] - [0, .02, .012]; H["lowerarm.l"] = JP["forearmL"]; H["hand.l"] = JP["handL"]
for x in [k for k in H if k.endswith(".l")]: H[x[:-1] + "r"] = H[x] * [-1, 1, 1]
# tangan: cetakan tangan wanita bersama ditempel ke tangan Ametis
BU = {}          # basis ikat tiap tulang
def bas(b, d):   # arah tulang di badan ini -> basis ikat
    return putar(Bf[b][:, 1], d) @ Bf[b]
KEP = dict(H); TGN = {}
for s_, sx in (("l", 1), ("r", -1)):
    tg = w("hand" + s_.upper()) > .5; q = V[tg]; o = H["hand." + s_]; e = q - o; jauh = np.linalg.norm(e, axis=1); d = u(q[jauh > np.quantile(jauh, .75)].mean(0) - o); L = np.quantile(e @ d, .99)
    fv = Fb.V[:13380]; fw = Fb.W[:13380]; ht = fw[:, [IDX[f"{t}.{s_}"] for t in ("hand", "thumb1", "thumb2", "index1", "index2", "mid1", "mid2")]].sum(1) > .5; fo = Kf["hand." + s_]; fd = Bf["hand." + s_][:, 1]; Lf = np.quantile((fv[ht] - fo) @ fd, .99)
    tl = np.array([-sx, 0, 0.])
    fr = lambda y, x: np.stack([u(x - u(y) * (x @ u(y))), u(y), np.cross(u(x - u(y) * (x @ u(y))), u(y))], 1)
    R = fr(d, tl) @ fr(fd, Fb.telapak(s_)).T; k = L / Lf; TGN[s_] = (R, k, o, fo, ht)
    for t in ("handslot", "thumb1", "thumb2", "index1", "index2", "mid1", "mid2"): KEP[f"{t}.{s_}"] = o + R @ (Kf[f"{t}.{s_}"] - fo) * k; BU[f"{t}.{s_}"] = R @ Bf[f"{t}.{s_}"]
    BU["hand." + s_] = R @ Bf["hand." + s_]
    BU["upperarm." + s_] = bas("upperarm." + s_, u(H["lowerarm." + s_] - H["upperarm." + s_])); BU["lowerarm." + s_] = bas("lowerarm." + s_, u(H["hand." + s_] - H["lowerarm." + s_]))
    BU["clavicle." + s_] = bas("clavicle." + s_, u(H["upperarm." + s_] - H["clavicle." + s_]))
    BU["upperleg." + s_] = bas("upperleg." + s_, u(H["lowerleg." + s_] - H["upperleg." + s_])); BU["lowerleg." + s_] = bas("lowerleg." + s_, u(H["foot." + s_] - H["lowerleg." + s_]))
    BU["foot." + s_] = sumbu([1, 0, 0], 20) @ Bf["foot." + s_]; BU["toes." + s_] = Bf["toes." + s_]      # sepatu berhak: telapak menukik 20 derajat dari pose datar
for b in ("root", "hips", "spine", "spine2", "chest", "neck", "head"): BU[b] = Bf[b]
Bg = np.diag([1., -1., -1.])
for i in (1, 2, 3):
    q = {1: "hair1", 2: "hair3", 3: "hair5"}[i]; KEP[f"rambut{i}"] = JP[q]; BU[f"rambut{i}"] = Bg
    for s_ in "lr":
        c = "ribbon" + s_.upper(); KEP[f"jubah{i}.{s_}"] = JP[c + {1: "1", 2: "2", 3: "4"}[i]]; BU[f"jubah{i}.{s_}"] = Bg
    KEP[f"jubah{i}.m"] = (KEP[f"jubah{i}.l"] + KEP[f"jubah{i}.r"]) / 2; BU[f"jubah{i}.m"] = Bg
# ruas pita menuruti arah pita sendiri (miring ke luar)
for s_ in "lr":
    for i in (1, 2, 3):
        a0 = KEP[f"jubah{i}.{s_}"]; a1 = KEP[f"jubah{i + 1}.{s_}"] if i < 3 else JP["ribbon" + s_.upper() + "5"]; BU[f"jubah{i}.{s_}"] = putar(Bg[:, 1], a1 - a0) @ Bg

# ---- bobot ----
n = len(V); Wn = np.zeros((n, NB)); add = lambda b, x: Wn.__setitem__((slice(None), IDX[b]), Wn[:, IDX[b]] + x)
st = lambda x: np.clip(x, 0, 1) ** 2 * (3 - 2 * np.clip(x, 0, 1))
y, x_ = V[:, 1] / S, V[:, 0]
kr = 1 / (1 + np.exp(-x_ / .006))
hb, hr, hh = w("hips", "root", "breath", "spine", "chest", "neck", "head"), None, None
batang_ = w("hips", "root"); rok = w("skirt")
# batang tubuh
add("spine", w("spine") * .5); add("spine2", w("spine") * .5); add("chest", w("chest", "breath")); add("neck", w("neck")); add("head", w("head"))
# kaki: bagian hips/root di bawah pangkal paha
t_paha = st((1.10 - y) / .14); lutut = st((.70 - y) / .10); gelang = st((.175 - y) / .06); zj = V[:, 2]; tj = H["toes.l"]; jari = st((zj - tj[2] + .015) / .03) * gelang
for nmk, W_ in (("kaki", batang_), ):
    K1 = W_ * t_paha
    add("hips", W_ - K1)
    for s_, q in (("l", kr), ("r", 1 - kr)):
        add("upperleg." + s_, K1 * q * (1 - lutut)); add("lowerleg." + s_, K1 * q * lutut * (1 - gelang)); add("foot." + s_, K1 * q * gelang * (1 - jari)); add("toes." + s_, K1 * q * jari)
# rok: menempel pinggul, tepi bawah ikut paha
kl = 1 / (1 + np.exp(-x_ / .035)); tr = st((1.17 - y) / .17) * .62 * (1 - .4 * np.exp(-(x_ / .05) ** 2)); add("hips", rok * (1 - tr)); add("upperleg.l", rok * tr * kl); add("upperleg.r", rok * tr * (1 - kl))
# rambut & pita
add("rambut1", w("hair1") + .5 * w("hair2")); add("rambut2", .5 * w("hair2") + w("hair3") + .5 * w("hair4")); add("rambut3", .5 * w("hair4") + w("hair5"))
for s_ in "lr":
    c = "ribbon" + s_.upper(); add(f"jubah1.{s_}", w(c + "1")); add(f"jubah2.{s_}", w(c + "2") + .5 * w(c + "3")); add(f"jubah3.{s_}", .5 * w(c + "3") + w(c + "4", c + "5"))
    add("upperarm." + s_, w("upperarm" + s_.upper())); add("lowerarm." + s_, w("forearm" + s_.upper()))
    R, k, o, fo, ht = TGN[s_]; hw = w("hand" + s_.upper()); ix = np.nonzero(hw > .02)[0]
    from scipy.spatial import cKDTree
    fv, fw = Fb.V[:13380][ht], Fb.W[:13380][ht]; tr_ = cKDTree(o + (fv - fo) @ R.T * k); dd, ii = tr_.query(V[ix], 6); ww = 1 / (dd + .002) ** 2; ww /= ww.sum(1, keepdims=True); q = (fw[ii] * ww[..., None]).sum(1); q[:, IDX["lowerarm." + s_]] = 0; q /= np.maximum(q.sum(1, keepdims=True), 1e-9)
    Wn[ix] += q * hw[ix, None]
Wn /= Wn.sum(1, keepdims=True)
for s_, sx in (("l", 1), ("r", -1)):          # bahu: peralihan dada -> selangka -> lengan yang lembut
    A0, E0 = H["upperarm." + s_], H["lowerarm." + s_]; ax = u(E0 - A0); luar_ = u(np.array([sx * .8, -.6, 0])); e = V - A0; t = st(((e @ luar_) + .055) / .11); m = (Wn[:, [IDX["chest"], IDX["upperarm." + s_], IDX["clavicle." + s_], IDX["neck"]]].sum(1) > .75) & (np.linalg.norm(e, axis=1) < .15) & (V[:, 0] * sx > .045); jr = np.clip((.15 - np.linalg.norm(e, axis=1)) / .05, 0, 1)
    baru = np.zeros((n, NB)); baru[:, IDX["upperarm." + s_]] = t; baru[:, IDX["clavicle." + s_]] = (1 - t) * .55 * st((V[:, 0] * sx - .05) / .05); baru[:, IDX["chest"]] = 1 - baru.sum(1); k_ = (jr * m)[:, None]; Wn = Wn * (1 - k_) + baru * k_
_, inv = np.unique(np.round(V, 5), axis=0, return_inverse=True); inv = inv.ravel(); Fl = inv[F]; nu = inv.max() + 1
Vl = np.zeros((nu, 3)); Vl[inv] = V; Wl = np.zeros((nu, NB)); Wl[inv] = Wn
from scipy.sparse import coo_matrix, diags
E = np.concatenate([Fl[:, [0, 1]], Fl[:, [1, 2]], Fl[:, [2, 0]]]); A_ = coo_matrix((np.ones(len(E) * 2), (np.r_[E[:, 0], E[:, 1]], np.r_[E[:, 1], E[:, 0]])), shape=(nu, nu)).tocsr(); A_.data[:] = 1; Dg = diags(1 / np.maximum(np.asarray(A_.sum(1)).ravel(), 1))
for _ in range(14): Wl = .5 * Wl + .5 * (Dg @ (A_ @ Wl))
hi = Bagian(Vl, [tuple(f) for f in Fl], [[tuple(UV[i]) for i in f] for f in F], Wl)
hi.uv = [[(q[0], 1 - q[1]) for q in t] for t in hi.uv]

# ---- kurangi: wajah & tangan dipertahankan ----
kpl = Vl[:, 1] > 1.66 * S; muka = kpl & (Vl[:, 2] > .115 * S) & (np.abs(Vl[:, 0]) < .075 * S)
def dec(target, jaga):
    ob = ke_blender(hi); vg = ob.vertex_groups.new(name="k"); bw = np.where(muka, .03, np.where(Vl[:, 1] > 1.62 * S, .30, np.where(Wl[:, [IDX[f"{t}.{s}"] for t in ("mid1", "mid2", "index1", "index2", "thumb1", "thumb2") for s in "lr"]].sum(1) > .3, .35, .8)))
    for v_ in np.unique(bw): vg.add(np.nonzero(bw == v_)[0].tolist(), float(v_), 'REPLACE')
    lo_, hi_ = target / len(Fl) * .3, target / len(Fl) * 2; d = ob.modifiers.new("d", 'DECIMATE'); d.use_collapse_triangulate = True; d.ratio = target / len(Fl)
    if jaga: d.vertex_group = "k"; d.vertex_group_factor = 1.2
    q = dari_blender(ob, hi); bpy.data.objects.remove(ob); return q
L0 = dec(21400, True); L1 = dec(5200, True); print("segitiga", L0.nsegi(), L1.nsegi())

# ---- UV baru + panggang warna, normal, ORM dari model asli ----
im4 = Image.open(io.BytesIO(g.gambar(j["textures"][j["materials"][0]["pbrMetallicRoughness"]["baseColorTexture"]["index"]]["source"]))).convert("RGB"); C4 = np.asarray(im4).astype("f4") / 255; H4 = C4.shape[0]
UVf = UV[F]; Nh = normal(Vl, Fl)


def oval(P, N):      # muka: arah permukaan dari oval halus (lipatan kasar model asli di dahi & pipi tidak terlihat saat kena cahaya)
    c = np.array([0, 1.655, .045]); e = (P - c) / np.array([.085, .125, .105]) ** 2 * .01; el = u(e); mk = np.clip((.074 * S - np.abs(P[:, 0])) / .014, 0, 1) * np.clip((P[:, 2] - .085 * S) / .02, 0, 1) * np.clip((P[:, 1] - 1.735 * S) / .02, 0, 1) * np.clip((1.93 * S - P[:, 1]) / .02, 0, 1)
    hd = np.clip(1 - np.hypot(P[:, 0] / .020, (P[:, 1] - 1.615) / .022), 0, 1); mk = mk * (1 - .55 * hd); return u(N * (1 - mk[:, None]) + el * mk[:, None])


Nh = oval(Vl, Nh)
bvh = BVHTree.FromPolygons([tuple(q) for q in Vl], [tuple(int(i) for i in f) for f in Fl])
sv = lambda A, nm_, q=93: Image.fromarray((np.clip(A, 0, 1) * 255 + .5).astype("u1")).save(f"{OUT}/tek/ametis_{nm_}.webp", quality=q, method=5)


def uv_baru(L):
    import bpy
    ob = ke_blender(L); bpy.context.view_layer.objects.active = ob; ob.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=.0025, area_weight=.2); bpy.ops.object.mode_set(mode='OBJECT')
    q = dari_blender(ob, None, False); bpy.data.objects.remove(ob); L.f, L.uv = q.f, q.uv; return L


def panggang(L, uk, nama):
    L.nrm = oval(L.v, normal(L.v, segitiga(L.f)[0])); s0 = sudut(dict(v=L.v, f=L.f, uv=L.uv, w=L.w, c=None, morf={}, n=L.nrm)); Pn = s0["U"] * uk - .5; TT = s0["T"].reshape(-1, 4); pos = np.zeros((uk, uk, 3)); nl = np.zeros((uk, uk, 3)); tl_ = np.zeros((uk, uk, 4)); ada_ = np.zeros((uk, uk), bool)
    for t in s0["I"].reshape(-1, 3):
        q = Pn[t]; x0, y0 = np.maximum(np.floor(q.min(0)).astype(int) - 1, 0); x1, y1 = np.minimum(np.ceil(q.max(0)).astype(int) + 1, uk - 1); dt = (q[1, 1] - q[2, 1]) * (q[0, 0] - q[2, 0]) + (q[2, 0] - q[1, 0]) * (q[0, 1] - q[2, 1])
        if abs(dt) < 1e-9 or x1 < x0 or y1 < y0: continue
        Y, X = np.mgrid[y0:y1 + 1, x0:x1 + 1]; a_ = ((q[1, 1] - q[2, 1]) * (X - q[2, 0]) + (q[2, 0] - q[1, 0]) * (Y - q[2, 1])) / dt; b_ = ((q[2, 1] - q[0, 1]) * (X - q[2, 0]) + (q[0, 0] - q[2, 0]) * (Y - q[2, 1])) / dt; c_ = 1 - a_ - b_; mm = (a_ >= -.04) & (b_ >= -.04) & (c_ >= -.04)
        if not mm.any(): continue
        Bc = np.stack([a_[mm], b_[mm], c_[mm]], 1); yy, xx = Y[mm], X[mm]; pos[yy, xx] = Bc @ s0["P"][t]; nl[yy, xx] = Bc @ s0["N"][t]; tl_[yy, xx] = Bc @ TT[t]; ada_[yy, xx] = True
    yy, xx = np.nonzero(ada_); hn = np.zeros((len(yy), 3)); hc = np.zeros((len(yy), 3), "f4"); arah_ = u(nl[yy, xx]); Pz = pos[yy, xx]
    for a0 in range(len(yy)):
        q, d = Vector(Pz[a0]), Vector(arah_[a0]); dk = Pz[a0][1] > 1.60 and Pz[a0][2] > .10 and abs(Pz[a0][0]) < .06; r = bvh.ray_cast(q + d * (.0012 if dk else .006), -d, .006 if dk else .014)          # searah normal dulu supaya tidak mengambil permukaan sebelah
        if r[0] is None or r[1].dot(d) < .2: r = bvh.find_nearest(q, .03)
        if r[0] is None: continue
        k = r[2]; f_ = Fl[k]; A3 = Vl[f_]; e0, e1, e2 = A3[1] - A3[0], A3[2] - A3[0], np.array(r[0]) - A3[0]; d00, d01, d11, d20, d21 = e0 @ e0, e0 @ e1, e1 @ e1, e2 @ e0, e2 @ e1; dn = d00 * d11 - d01 * d01
        v_, w_ = ((d11 * d20 - d01 * d21) / dn, (d00 * d21 - d01 * d20) / dn) if abs(dn) > 1e-20 else (0, 0); v_, w_ = min(max(v_, 0), 1), min(max(w_, 0), 1); b0 = max(1 - v_ - w_, 0)
        hn[a0] = Nh[f_[0]] * b0 + Nh[f_[1]] * v_ + Nh[f_[2]] * w_; t = UVf[k][0] * b0 + UVf[k][1] * v_ + UVf[k][2] * w_
        hc[a0] = C4[min(int(t[1] * H4), H4 - 1), min(int(t[0] * H4), H4 - 1)]
    nn = arah_; tt = tl_[yy, xx, :3]; tt = u(tt - nn * (tt * nn).sum(1, keepdims=True)); bb = np.cross(nn, tt) * np.sign(tl_[yy, xx, 3:4]); h_ = u(hn); ts = np.stack([(h_ * tt).sum(1), (h_ * bb).sum(1), (h_ * nn).sum(1)], 1); ts[:, 2] = np.maximum(ts[:, 2], .2); ts = u(ts)
    Nm = np.zeros((uk, uk, 3)); Nm[..., 2] = 1; Nm[yy, xx] = ts; C = np.zeros((uk, uk, 3)); C[yy, xx] = hc; iy, ix = distance_transform_edt(~ada_, return_distances=False, return_indices=True); Nm, C, P3 = Nm[iy, ix], C[iy, ix], pos[iy, ix]
    hsv = np.asarray(Image.fromarray((C * 255).astype("u1")).convert("HSV")).astype(float) / 255
    em = np.clip(1 - np.abs(hsv[..., 0] - .10) / .045, 0, 1) * np.clip((hsv[..., 1] - .36) / .15, 0, 1) * np.clip((hsv[..., 2] - .40) / .2, 0, 1); em *= (P3[..., 1] < 1.62 * S) | (P3[..., 2] < .10 * S)
    ung = np.clip(1 - np.abs(hsv[..., 0] - .755) / .05, 0, 1) * np.clip((hsv[..., 1] - .55) / .15, 0, 1) * np.clip((hsv[..., 2] - .45) / .25, 0, 1); ung *= ~((P3[..., 1] < 1.05 * S) & (P3[..., 2] < 0))
    put = np.clip((hsv[..., 2] - .66) / .12, 0, 1) * np.clip((.16 - hsv[..., 1]) / .06, 0, 1); put *= (P3[..., 1] < 1.60 * S)
    rgh = np.clip(.62 - .28 * em - .04 * put - .35 * ung, .12, .9); C = C * (1 - .20 * gaussian_filter(put, 1)[..., None])       # putih tidak pecah di matahari
    sv(C, nama + "a", 95); sv(Nm * .5 + .5, nama + "n"); sv(np.stack([gaussian_filter(ung, 1), rgh, gaussian_filter(em, .8)], -1), nama + "o", 90)


# ---- morf bicara + potong kepala ----
def bentuk(L):
    v = L.v; my = 1.735 * S; t = np.clip((my - v[:, 1]) / (.012), 0, 1) * np.clip((v[:, 1] - 1.665 * S) / .02, 0, 1) * np.clip((v[:, 2] - .10 * S) / .03, 0, 1) * np.clip((.06 * S - np.abs(v[:, 0])) / .02, 0, 1); return np.stack([0 * t, -.0045 * t, -.0012 * t], 1)
L0.morf = {"bicara": bentuk(L0)}; kf = [L0.v[list(f)][:, 1].min() > 1.625 * S and L0.w[list(f)][:, IDX["head"]].mean() > .5 for f in L0.f]
def bagi(L, pilih): return Bagian(L.v, [f for f, q in zip(L.f, pilih) if q], [t for t, q in zip(L.uv, pilih) if q], L.w)
kep, bdn = bagi(L0, kf), bagi(L0, [not q for q in kf]); kep.morf = L0.morf
for L_, uk_, nm_ in ((kep, 2048, "k"), (bdn, 2048, ""), (L1, 1024, "j")): panggang(uv_baru(L_), uk_, nm_)
print("kepala", kep.nsegi(), "badan", bdn.nsegi())
klp = []
for i in (1, 2):
    p, v, f, uv_, a_ = ambil(i); M_ = np.eye(4); q = next(k for k, x in enumerate(j["nodes"]) if x.get("mesh") == i)
    while q is not None:
        x = j["nodes"][q]; T_ = np.eye(4)
        if "matrix" in x: T_ = np.array(x["matrix"]).reshape(4, 4).T
        else:
            import gerak_util
            T_[:3, :3] = gerak_util.rq(x.get("rotation", [0, 0, 0, 1])) * np.array(x.get("scale", [1, 1, 1])); T_[:3, 3] = x.get("translation", [0, 0, 0])
        M_ = T_ @ M_; q = induk.get(q)
    dl = g.acc(p["targets"][0]["POSITION"]); w1 = np.zeros((len(v), NB)); w1[:, IDX["head"]] = 1; v2 = (v @ M_[:3, :3].T + M_[:3, 3]) * S
    b_ = Bagian(v2, [tuple(q) for q in f], [[(UV_[0], 1 - UV_[1]) for UV_ in uv_[t]] for t in f], w1); b_.morf = {"kedip": (dl @ M_[:3, :3].T) * S}; klp.append(b_)
    Image.open(io.BytesIO(g.gambar(j["textures"][j["materials"][p["material"]]["pbrMetallicRoughness"]["baseColorTexture"]["index"]]["source"]))).convert("RGBA").save(f"{OUT}/tek/ametis_kelopak{'RL'[i - 1]}.png")
    print("kelopak", v2.min(0).round(3), v2.max(0).round(3), "geser", np.abs(b_.morf["kedip"]).max(0).round(4))
# ---- tongkat kristal ungu: potongan bersama dipindah ke genggamannya ----
import pickle
tk = pickle.load(open(f"{KERJA}/pot/f/tongkat_malzareth.pkl", "rb")) if False else pickle.load(open(f"{KERJA}/pot/f/tongkat_kristal.pkl", "rb")); tkt = []
for q in tk:
    v = (KEP["handslot.r"] + (q["v"] - Kf["handslot.r"]) @ Bf["handslot.r"] @ BU["handslot.r"].T); tkt.append(Bagian(v, q["f"], q["uv"], q["w"]))
blob, ix_ = bytearray(), {"rangka": {"tulang": TULANG, "induk": [TULANG.index(INDUK[t]) if INDUK[t] else -1 for t in TULANG], "basis": [BU[t].tolist() for t in TULANG], "letak": [np.asarray(KEP[t], float).tolist() for t in TULANG], "tinggi": 1.8}, "pot": {}, "lapis": {}, "rambut": {}}
def tulis(a, t):
    o = len(blob); blob.extend(np.ascontiguousarray(a, t).tobytes()); return [o, len(blob) - o]
for nm_, l in (("kepala", [kep, None]), ("badan", [bdn, None]), ("jauh", [L1, None]), ("kelopakR", [klp[0], None]), ("kelopakL", [klp[1], None]), ("tongkat", tkt)):
    e = []
    for q in l:
        if q is None: e.append(None); continue
        s = sudut(dict(v=q.v, f=q.f, uv=q.uv, w=q.w, c=None, morf=q.morf, n=getattr(q, "nrm", None))); r = {k: tulis(s[k], "f4") for k in "PNTUW"}; r["B"] = tulis(s["B"], "i4"); r["I"] = tulis(s["I"], "i4"); r["M"] = {m: tulis(d, "f4") for m, d in s["M"].items()}; e.append(r)
    ix_["pot"][nm_] = e
open(K + "/antara/ametis.bin", "wb").write(blob); json.dump(ix_, open(K + "/antara/ametis.json", "w")); print("selesai", len(blob) // 1024, "KB")
