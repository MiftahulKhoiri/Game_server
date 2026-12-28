"""Busana pahlawan dari gambar konsep: siluet + kedalaman badan baku -> lembar depan & belakang bersambung; tekstur = gambar konsep (depan | belakang).
Konsep dibuat di atas foto badan baku (FOV 9, jarak 12,8 m, pusat y 0,90), jadi sendi sudah pas. python3 proyeksi.py <pahlawan...> -> hasil/pot/{m,f}/busana_<x>.pkl, hasil/lapis/bs_<x>_{a,n,o}.png"""
from zirah import *
from busana import bobot_rok, rapikan, KERJA
import cv2, pickle
from scipy.ndimage import distance_transform_edt, gaussian_filter, maximum_filter, map_coordinates, label
from scipy.spatial import Delaunay, cKDTree
from PIL import Image
from mathutils import Vector

KON = "/home/claude/kerja/bahan/karakter/gen3d/konsep/"
UK, PUS, JRK, FK = 768, .90, 12.8, 384 / math.tan(math.radians(4.5))
# kain: rona (0-1) yang mengikuti warna pakaian pemain; logam: bagian baja; rok: tinggi bawah rok (m); atas: batas leher (m di atas sendi leher); kaki: potong di atas mata kaki
ATUR = {
    "ksatria": dict(kain=[(.90, 1.0), (0, .02)], jenuh=.45, logam=True, rok=.70, atas=.030),
    "penyihir": dict(kain=[(.63, .90)], jenuh=.30, logam=False, rok=.26, atas=.030, lengan_lebar=True),
    "pemanah": dict(kain=[(.18, .42)], jenuh=.18, logam=False, rok=.72, atas=.045),
    "tombak": dict(kain=[(.55, .72)], jenuh=.20, logam=True, rok=.55, atas=.030),
    "warga": dict(kain=[(.14, .50)], jenuh=.08, logam=False, rok=.62, atas=.030),
    "wargi": dict(kain=[(.14, .50)], jenuh=.08, logam=False, rok=.10, atas=.030, jk="f"),
    "bangsawan": dict(kain=[(.63, .92)], jenuh=.25, logam=False, rok=.45, atas=.045),
    "kapak": dict(kain=[], jenuh=.3, logam=False, rok=.58, atas=.020),
}


def ke_gambar(P, sk=UK / 768):
    d = JRK - P[..., 2]; return np.stack([384 + P[..., 0] / d * FK, 384 - (P[..., 1] - PUS) / d * FK], -1) * sk


BUANG_SELA = True
hsv_s = lambda im: cv2.cvtColor(im, cv2.COLOR_RGB2HSV)[..., 1].astype(int)


def topeng(im, badan_=None):
    """Orang terpisah dari latar polos (bidang halus + GrabCut)."""
    h, w = im.shape[:2]; lab = cv2.cvtColor(im, cv2.COLOR_RGB2LAB).astype("f4"); yy, xx = np.mgrid[0:h, 0:w] / float(h); X = np.stack([np.ones_like(xx), xx, yy, xx * yy, xx ** 2, yy ** 2], -1); tm = np.zeros((h, w), bool); tm[:12] = tm[-12:] = 1; tm[:, :12] = tm[:, -12:] = 1
    d = np.linalg.norm((lab - X @ np.linalg.lstsq(X[tm], lab[tm], rcond=None)[0]) * [.7, 1.6, 1.6], axis=-1); g = np.full((h, w), cv2.GC_PR_BGD, "u1"); g[d > 14] = cv2.GC_PR_FGD; g[d > 40] = cv2.GC_FGD; g[d < 5] = cv2.GC_BGD; g[tm] = cv2.GC_BGD
    if badan_ is not None: g[badan_] = cv2.GC_FGD
    cv2.grabCut(cv2.cvtColor(im, cv2.COLOR_RGB2BGR), g, None, np.zeros((1, 65)), np.zeros((1, 65)), 4, cv2.GC_INIT_WITH_MASK); k = ((g == 1) | (g == 3)); 
    if badan_ is not None:        # lubang di dalam tubuh (kilau logam seterang latar) ditutup; celah lengan & kaki tetap
        dekat = distance_transform_edt(~badan_); k |= badan_; lb, n = label(~k); sz = np.bincount(lb.ravel()); dk = np.array([dekat[lb == i].max() if i and sz[i] < 6000 else 99 for i in range(n + 1)]); k |= ((dk < 26) | ((sz < 700) & (dk < 60)))[lb] & (lb > 0)
        k = cv2.morphologyEx(k.astype("u1"), cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (9, 9))) > 0
        # sela kaki: piksel sewarna latar di luar badan bukan busana
        yy2, xx2 = np.mgrid[0:h, 0:w]; sela = (yy2 > 455) & (np.abs(xx2 - 384) < 130) & (distance_transform_edt(~badan_) > 2.5) & (hsv_s(im) < 34) & (im.min(-1) > 135)
        if BUANG_SELA: k &= ~(cv2.dilate(cv2.morphologyEx(sela.astype("u1"), cv2.MORPH_OPEN, np.ones((3, 3), "u1")), np.ones((5, 5), "u1")) > 0)
    lb, n = label(k); s = np.bincount(lb.ravel()); s[0] = 0; k = lb == s.argmax()
    return cv2.morphologyEx(k.astype("u1"), cv2.MORPH_OPEN, np.ones((3, 3), "u1")) > 0


def siluet(b):
    """Siluet badan baku pada gambar (dikikis): pasti bagian orang."""
    k = b.kulit(lambda c, f: c[1] > .10); im = np.zeros((UK, UK), "u1"); q = ke_gambar(k.v)
    q[:, 0] += np.sign(q[:, 0] - 384) * np.clip((q[:, 1] - 430) / 300, 0, 1) * 7          # kaki konsep sedikit lebih terbuka
    for f in k.f: cv2.fillPoly(im, [np.round(q[list(f)]).astype("i4")], 1)
    return cv2.erode(im, np.ones((7, 7), "u1")) > 0


def selaras(mb, mf):
    """Gambar belakang (sudah dicermin) digeser/diskalakan supaya siluetnya menutup siluet depan."""
    best = None
    for s in np.linspace(.92, 1.08, 17):
        M = cv2.resize(mb.astype("f4"), None, fx=s, fy=s); H, W = M.shape; ys, xs = np.nonzero(M > .5); yf, xf = np.nonzero(mf)
        for oy in (yf.max() - ys.max(), yf.min() - ys.min(), int((yf.max() + yf.min() - ys.max() - ys.min()) / 2)):
            ox = int(np.median(xf) - np.median(xs)); T = np.float32([[1, 0, ox], [0, 1, oy]]); q = cv2.warpAffine(M, T, (UK, UK)) > .5; iou = (q & mf).sum() / (q | mf).sum()
            if best is None or iou > best[0]: best = (iou, s, ox, oy)
    print("  selaras belakang IoU %.3f skala %.2f geser %d %d" % best); return best


def tempel_tepi(im, m):
    """Warna di luar siluet = warna tepi terdekat (tidak ada latar yang bocor)."""
    dl = distance_transform_edt(m) > 1.6; iy, ix = distance_transform_edt(~dl, return_distances=False, return_indices=True); return im[iy, ix]


def buat(nama):
    global PUS, BUANG_SELA
    BUANG_SELA = nama != "ksatria"
    A = ATUR[nama]; jd = A.get("jk", "m"); PUS = .90 if jd == "m" else .86; f = f"{KON}{nama}_m_1.png"; fb = f"{KON}{nama}_m_b_1.png"; ganda = f"{KON}{nama}_g_1.png"
    if os.path.exists(ganda):          # lembar depan | belakang (1152x768, tiap paruh = potongan 96..672 dari foto acuan)
        Z = np.asarray(Image.open(ganda).convert("RGB")); lebar = lambda q: cv2.copyMakeBorder(q, 0, 0, 96, 96, cv2.BORDER_REPLICATE); D, Bk = lebar(Z[:, :576]).copy(), lebar(Z[:, 576:]).copy()
    else: D = np.asarray(Image.open(f).convert("RGB")).copy(); Bk = np.asarray(Image.open(fb).convert("RGB")).copy() if os.path.exists(fb) else None
    if jd == "f": badan("m")
    b = badan(jd); bd = siluet(b); md = topeng(D, bd); B = None
    if Bk is not None:
        B0 = Bk[:, ::-1].copy(); mb = topeng(B0, bd); iou, s, ox, oy = selaras(mb, md); T = np.float32([[s, 0, ox], [0, s, oy]]); Bw = cv2.warpAffine(tempel_tepi(B0, mb), T, (UK, UK), flags=cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE); mbw = cv2.warpAffine(mb.astype("f4"), T, (UK, UK)) > .5; B = tempel_tepi(Bw, mbw)
    F_ = tempel_tepi(D, md)
    if B is None: print("  belum ada gambar belakang: memakai depan"); B = F_
    U = Ukur(b); k = b.kepala; s_ = U.s
    # ---- potongan busana: tanpa kepala, telapak, kaki ----
    yy, xx = np.mgrid[0:UK, 0:UK].astype("f4"); X = (xx - 384) / FK * JRK; Y = PUS - (yy - 384) / FK * JRK
    m = md.copy(); yl = k["neck"][1] + A["atas"]; m &= ~((Y > yl) & (np.abs(X) < .092 * s_)); m &= Y < yl + .075
    kk = A.get("kaki", k["foot.l"][1] + .060); m &= Y > kk
    H_, E_ = k["hand.l"], k["lowerarm.l"]; ax = u((H_ - E_)[:2]); m &= (((np.abs(X) - H_[0]) * ax[0] + (Y - H_[1]) * ax[1]) < .006) | (np.abs(X) < .33)
    if A.get("lengan_lebar"):          # lengan jubah melewati pergelangan; piksel kulit tangan dibuang
        hv = cv2.cvtColor(D, cv2.COLOR_RGB2HSV).astype(int); kl = (hv[..., 0] < 16) & (hv[..., 1] > 45) & (hv[..., 1] < 190) & (hv[..., 2] > 105); kl = cv2.dilate(cv2.morphologyEx(kl.astype("u1"), cv2.MORPH_OPEN, np.ones((3, 3), "u1")), np.ones((5, 5), "u1")) > 0
        jl_ = (np.abs(X) - H_[0]) * ax[0] + (Y - H_[1]) * ax[1]; kl &= jl_ > -.075; m2 = md & ~kl & (jl_ < .10) & (np.abs(X) > .33); m2 = cv2.morphologyEx(m2.astype("u1"), cv2.MORPH_OPEN, np.ones((9, 9), "u1")) > 0; m = np.where(np.abs(X) > .33, m2 | (md & (jl_ < -.12)), m)
    lb, n = label(m); sz = np.bincount(lb.ravel()); m &= sz[lb] > 300
    # ---- sumbu kaki konsep sedikit berbeda: geser x menurut tinggi ----
    dsx = np.zeros(UK)
    for r in range(UK):
        y_ = Y[r, 0]
        if y_ < A["rok"] - .02:
            q = np.nonzero(m[r] & (X[r] > .02))[0]
            if len(q): t = np.clip((k["upperleg.l"][1] - y_) / (k["upperleg.l"][1] - k["lowerleg.l"][1]), 0, 1); a_ = k["upperleg.l"] + (k["lowerleg.l"] - k["upperleg.l"]) * t if y_ > k["lowerleg.l"][1] else k["lowerleg.l"] + (k["foot.l"] - k["lowerleg.l"]) * np.clip((k["lowerleg.l"][1] - y_) / (k["lowerleg.l"][1] - k["foot.l"][1]), 0, 1); dsx[r] = a_[0] - X[r, q].mean()
    if A["rok"] > .3: ok = dsx != 0; dsx = gaussian_filter(np.where(ok, dsx, 0), 14)
    else: dsx[:] = 0
    # ---- kedalaman badan ----
    G = 4; zf, zb = np.full((UK // G, UK // G), np.nan), np.full((UK // G, UK // G), np.nan); T_ = U.semua.t
    for i in range(UK // G):
        for j in range(UK // G):
            if not m[min(i * G + 2, UK - 1), min(j * G + 2, UK - 1)]: continue
            x, y = float(X[i * G, j * G] + np.sign(X[i * G, j * G]) * dsx[i * G]), float(Y[i * G, j * G]); h = T_.ray_cast(Vector((x, y, 2)), Vector((0, 0, -1)), 4); h2 = T_.ray_cast(Vector((x, y, -2)), Vector((0, 0, 1)), 4)
            if h[0] and h2[0]: zf[i, j], zb[i, j] = h[0][2], h2[0][2]
    ada = ~np.isnan(zf); iy, ix = distance_transform_edt(~ada, return_distances=False, return_indices=True); zm = gaussian_filter(((zf + zb) / 2)[iy, ix], 3); hb = np.where(ada, (zf - zb) / 2, 0); hbx = gaussian_filter(maximum_filter(hb, 9), 3)
    bes = lambda a: cv2.resize(a.astype("f4"), (UK, UK), interpolation=cv2.INTER_LINEAR); zm, hb, hbx = bes(zm), bes(gaussian_filter(hb, 1)), bes(hbx)
    # ---- penggembungan siluet ----
    mt = m.copy(); garis = distance_transform_edt(np.pad(mt, 1))[1:-1, 1:-1]        # tepi potongan (leher, pergelangan, mata kaki) tidak dianggap siluet
    potong_ = md & ~m; dist = distance_transform_edt(m | potong_) * JRK / FK; Dl = gaussian_filter(maximum_filter(np.where(m | potong_, dist, 0), 61), 10); q = np.clip(dist / np.maximum(Dl * .92, 1e-4), 0, 1); prof = np.sqrt(np.clip(q * (2 - q), 0, 1))
    tebal = .016 + .03 * np.clip((U.ypg - Y) / .15, 0, 1) * (Y > A["rok"]); h = prof * (hbx + tebal); h = np.maximum(h, np.where(hb > .01, np.minimum(hb + .017, hbx + tebal + .006), 0)); h = np.maximum(gaussian_filter(h, 1.2), 0)
    # relief pelat dari gambar: rincian terang-gelap halus
    # ---- jala ----
    st = 7.0; ct, _ = cv2.findContours(m.astype("u1"), cv2.RETR_CCOMP, cv2.CHAIN_APPROX_NONE); pt, tepi = [], []
    for c in ct:
        c = c[:, 0].astype(float); L = np.r_[0, np.cumsum(np.linalg.norm(np.diff(np.r_[c, c[:1]], axis=0), axis=1))]; nn = max(8, int(L[-1] / 5.5)); t = np.linspace(0, L[-1], nn, endpoint=False); cc = np.r_[c, c[:1]]; g = np.stack([np.interp(t, L, gaussian_filter(cc[:, a], 1.2, mode="wrap")) for a in (0, 1)], 1); pt.append(g); tepi += [1] * nn
    bt = np.concatenate(pt); kd = cKDTree(bt); gx, gy = np.meshgrid(np.arange(0, UK, st), np.arange(0, UK, st * .87)); gx[1::2] += st / 2; dl = np.stack([gx.ravel(), gy.ravel()], 1); dl = dl[(dl < UK - 1).all(1)]; dl = dl[m[dl[:, 1].astype(int), dl[:, 0].astype(int)]]; dl = dl[kd.query(dl)[0] > 3.6]; P2 = np.concatenate([bt, dl]); tepi = np.r_[np.ones(len(bt), bool), np.zeros(len(dl), bool)]
    Tr = Delaunay(P2).simplices; ce = P2[Tr].mean(1); mm = cv2.dilate(m.astype("u1"), np.ones((2, 2), "u1")) > 0; Tr = Tr[mm[ce[:, 1].astype(int), ce[:, 0].astype(int)]]; e = P2[Tr]; Tr = Tr[np.linalg.norm(e - np.roll(e, 1, 1), axis=2).max(1) < 26]
    sam = lambda a, p: map_coordinates(a, [p[:, 1], p[:, 0]], order=1, mode="nearest"); zc, hc = sam(zm, P2), sam(h, P2); r_ = np.clip(P2[:, 1].astype(int), 0, UK - 1); x0 = (P2[:, 0] - 384) / FK * JRK; x3 = x0 + np.sign(x0) * dsx[r_]; y3 = PUS - (P2[:, 1] - 384) / FK * JRK
    pinggir_potong = tepi & (sam(potong_.astype("f4"), np.clip(P2, 1, UK - 2)) + sam(cv2.dilate(potong_.astype("u1"), np.ones((5, 5), "u1")).astype("f4"), P2) > .4)       # bukaan leher/tangan/kaki: tetap terbuka
    hc = np.where(tepi & ~pinggir_potong, 0, hc); n2 = len(P2)
    Vd = np.stack([x3, y3, zc + hc], 1); Vb = np.stack([x3, y3, zc - hc], 1); satu = np.arange(n2) + n2; satu[tepi & ~pinggir_potong] = np.nonzero(tepi & ~pinggir_potong)[0]
    # uv: depan kiri, belakang kanan pada lapisan 1024; tepi ditarik ke dalam supaya sisi badan tidak menyeret piksel pinggir
    gyv, gxv = np.gradient(gaussian_filter(dist, 2)); nrm = np.hypot(gxv, gyv) + 1e-6; tar = np.clip(1 - q, 0, 1) ** 2 * np.minimum(Dl * FK / JRK * .16, 7); Pu = P2 + np.stack([sam(gxv / nrm * tar, P2), sam(gyv / nrm * tar, P2)], 1)
    ys, xs = np.nonzero(m); bx0, bx1, by0, by1 = xs.min() - 3, xs.max() + 4, ys.min() - 3, ys.max() + 4; sk = min(1024 / 2 / (bx1 - bx0), 1024 / (by1 - by0)); sk = min(sk, 1.6)
    ud = lambda ob: np.stack([((Pu[:, 0] - bx0) * sk + (512 if ob else 0) + .5) / 1024, 1 - ((Pu[:, 1] - by0) * sk + .5) / 1024], 1)
    u0, u1 = ud(0), ud(1); fa = [tuple(int(i) for i in t) for t in Tr]; e1_, e2_ = P2[Tr[:, 1]] - P2[Tr[:, 0]], P2[Tr[:, 2]] - P2[Tr[:, 0]]; c0 = e1_[:, 0] * e2_[:, 1] - e1_[:, 1] * e2_[:, 0]; fa = [t if c < 0 else t[::-1] for t, c in zip(fa, c0)]        # depan menghadap +Z
    fb_ = [tuple(int(satu[i]) for i in t[::-1]) for t in fa]; V = np.concatenate([Vd, Vb]); bg = Bagian(V, fa + fb_, [[tuple(u0[i]) for i in t] for t in fa] + [[tuple(u1[i]) for i in t[::-1]] for t in fa], None); ikat(bg, U.badan)
    # haluskan sambungan sisi
    T, _ = segitiga(bg.f); W0 = bg.w.copy()
    rk = (V[:, 1] < U.ypg - .02) & (V[:, 1] > A["rok"] - .015) & (np.abs(V[:, 0]) < .34)
    if rk.any():
        q_ = Bagian(V, bg.f, bg.uv, W0.copy()); bobot_rok(U, q_, .80, .55 if A["rok"] < .3 else 0); t = np.clip((U.ypg - .01 - V[:, 1]) / .06, 0, 1) * np.clip((V[:, 1] - A["rok"] + .03) / .03, 0, 1); ln = W0[:, [IDX[f"{a}.{c}"] for a in ("upperarm", "lowerarm", "hand", "clavicle") for c in "lr"]].sum(1) > .3; t = np.where(ln, 0, t)[:, None]; bg.w = W0 * (1 - t) + q_.w * t
    rapikan(bg); halus_bobot(bg, 3); print(" ", nama, "segitiga", bg.nsegi())
    # ---- wanita: titik mengikuti badan wanita (topologi badan sama) ----
    simpan = lambda jk, q: (os.makedirs(f"{KERJA}/pot/{jk}", exist_ok=True), pickle.dump([dict(v=z.v, f=z.f, uv=z.uv, w=z.w, morf={a: d for a, d in z.morf.items() if a.startswith("tubuh")}) for z in (q, kurangi(q, 1900, False))], open(f"{KERJA}/pot/{jk}/busana_{nama}.pkl", "wb")))
    hal = kurangi(bg, 9000, False); simpan(jd, hal); jl = "f" if jd == "m" else "m"
    Fm = badan(jl); UF = Ukur(Fm); T2, _ = segitiga(U.badan.f); a0, a1 = U.badan.v, UF.badan.v; kd = cKDTree(a0); dd, ii = kd.query(hal.v, 24); w_ = 1 / (dd + .012) ** 2; w_ /= w_.sum(1, keepdims=True); geser = ((a1 - a0)[ii] * w_[..., None]).sum(1)
    qf = Bagian(hal.v + geser, hal.f, hal.uv, hal.w.copy()); ikat(qf, UF.badan); qf.w = hal.w; simpan(jl, qf)
    # ---- lapisan tekstur ----
    lay = np.zeros((1024, 1024, 3), "f4"); M = np.float32([[sk, 0, -bx0 * sk], [0, sk, -by0 * sk]])
    for i, im in enumerate((F_, B)):
        z = cv2.warpAffine(im, M, (512, 1024), flags=cv2.INTER_LANCZOS4, borderMode=cv2.BORDER_REPLICATE); lay[:, i * 512:(i + 1) * 512] = z / 255.
    lay = np.clip(lay + (lay - cv2.GaussianBlur(lay, (0, 0), 1.1)) * .55, 0, 1); hsv = cv2.cvtColor(lay, cv2.COLOR_RGB2HSV); hu, sa, va = hsv[..., 0] / 360, hsv[..., 1], hsv[..., 2]
    kn = np.zeros_like(hu)
    for lo, hi in A["kain"]: kn = np.maximum(kn, ((hu >= lo) & (hu <= hi)).astype("f4"))
    kn = cv2.GaussianBlur(cv2.morphologyEx(kn * (sa > A["jenuh"]) * (va > .05), cv2.MORPH_CLOSE, np.ones((5, 5), "u1")).astype("f4"), (0, 0), 1.0); kn = np.clip((kn - .35) * 3, 0, 1)
    L_ = lay @ np.array([.3, .59, .11], "f4"); emas = np.clip(1 - np.abs(hu - .115) / .05, 0, 1) * np.clip((sa - .32) / .15, 0, 1) * np.clip((va - .35) / .2, 0, 1) if A["logam"] else np.zeros_like(hu); baja = np.clip((.24 - sa) / .1, 0, 1) * np.clip((L_ - .20) / .15, 0, 1) if A["logam"] else np.zeros_like(hu); baja = cv2.GaussianBlur(baja, (0, 0), 2)
    # kilau bawaan foto diredam pada baja: pantulan dibuat shader
    lo = cv2.GaussianBlur(L_, (0, 0), 14); rata = np.where(baja > 0, L_ - (lo - .47) * .55 * baja, L_); rata = np.where(rata > .62, .62 + (rata - .62) * .42, rata) * baja + rata * (1 - baja); alb = np.clip(lay * (rata / np.maximum(L_, .02))[..., None], 0, 1)
    if kn.max() > 0: md_ = max(float(np.median(L_[kn > .6])) if (kn > .6).any() else .3, .05); gj = KERJA + "/gain.json"; gd = json.load(open(gj)) if os.path.exists(gj) else {}; gd[nama] = round(.5 / md_, 2); json.dump(gd, open(gj, "w"))          # warna asli tetap di tekstur; penguat dipakai saat kain diwarnai
    hd = L_ - cv2.GaussianBlur(L_, (0, 0), 2.2); hh = hd * 1.6 + (cv2.GaussianBlur(L_, (0, 0), 2.2) - cv2.GaussianBlur(L_, (0, 0), 7)) * .8; gx_, gy_ = np.gradient(hh, axis=1) * 3.2, np.gradient(hh, axis=0) * 3.2; N = np.stack([-gx_, gy_, np.ones_like(hh)], -1); N /= np.linalg.norm(N, axis=-1, keepdims=True)
    lg = np.maximum(baja * .85, emas); kasar = np.clip(.82 - .38 * baja - .42 * emas - .10 * hd * 4, .25, .95); gel = np.clip(cv2.GaussianBlur(L_, (0, 0), 5) / np.maximum(cv2.GaussianBlur(L_, (0, 0), 24), .05), .55, 1); O = np.stack([.5 + .5 * gel, kasar, lg], -1); os.makedirs(KERJA + "/lapis", exist_ok=True)
    for t, x in (("a", np.concatenate([alb, kn[..., None]], -1)), ("n", N * .5 + .5), ("o", O)): Image.fromarray((np.clip(x, 0, 1) * 255 + .5).astype("u1")).save(f"{KERJA}/lapis/bs_{nama}_{t}.png")
    if nama == "ksatria":         # tingkat zirah lain: besi polos, berat gelap berlis perunggu, legenda emas
        g3, e3 = baja[..., None], emas[..., None]; Lg = (alb @ np.array([.3, .59, .11], "f4"))[..., None]
        for nm_, a_, kk_ in (("ksatria2", alb * (1 - e3) + Lg * np.array([.92, .95, 1.0]) * .95 * e3, .06), ("ksatria3", alb * (1 - g3) + Lg * np.array([.50, .53, .60]) * g3, .10), ("x", alb * (1 - g3) + np.clip(Lg * np.array([1.42, 1.08, .56]), 0, 1) * g3, -.06)):
            if nm_ == "ksatria3": a_ = a_ * (1 - e3) + alb * np.array([.78, .60, .46]) * e3
            O2 = O.copy(); O2[..., 1] = np.clip(O2[..., 1] + kk_, .2, 1)
            for t, x in (("a", np.concatenate([a_, kn[..., None]], -1)), ("n", N * .5 + .5), ("o", O2)): Image.fromarray((np.clip(x, 0, 1) * 255 + .5).astype("u1")).save(f"{KERJA}/lapis/bs_{nm_}_{t}.png")
    print("  lapisan bs_" + nama)


if __name__ == "__main__":
    for n in sys.argv[1:]: print(n); buat(n)
