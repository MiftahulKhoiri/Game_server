"""Panggang tanah, air, dan lava empat peta luar dari petak maps.gd.
Pakai: python3 tanah.py <keluar bin> <assets/alam/peta>
Keluar: tanah_*/air_*/lava_* .bin per petak-besar 16x16 (bentuk.py), <peta>_s1.png (jalan, hutan, A, B), <peta>_s2.png (teduh, genangan, jejak, C), <peta>_t.png (tinggi 16 bit R*256+G, -2..14)."""
import sys, re, os, math
import numpy as np
from PIL import Image, ImageFilter
from bentuk import M
OUT, PNG = sys.argv[1:3]; DI = os.path.dirname(os.path.abspath(__file__)); os.makedirs(PNG, exist_ok=True); os.makedirs(OUT, exist_ok=True)
src = open(DI + "/../../../client/games/the_last_dragon_2/scripts/maps.gd").read()
def baris(nm): return re.findall(r'"([^"]+)"', re.search(r"const " + nm + r": Array\[String\] = \[(.*?)\n\]", src, re.S)[1])
PETA = {"desa_awal": "DESA_AWAL", "perbatasan": "PERBATASAN_ROWS", "hutan_lebat": "HUTAN_ROWS", "gunung_batu": "GUNUNG_ROWS"}
MG, SEL, PX = 12, 16, 6      # pinggir di luar peta, petak-besar, piksel per petak
def gauss(a, r): return np.asarray(Image.fromarray(np.pad(a, 24, mode="edge").astype("float32"), "F").resize((a.shape[1] + 48, a.shape[0] + 48))) [24:-24, 24:-24] if r <= 0 else _g(a, r)
def _g(a, r):
    k = np.exp(-.5 * (np.arange(-int(3 * r) - 1, int(3 * r) + 2) / r) ** 2); k /= k.sum(); n = len(k) // 2
    f = lambda q: np.apply_along_axis(lambda v: np.convolve(np.pad(v, n, mode="edge"), k, "valid"), 1, q); return f(f(a).T).T
def derau(h, w, skala, benih):
    """derau halus -1..1: jumlah kisi acak yang diperbesar bikubik"""
    rg = np.random.default_rng(benih); o = np.zeros((h, w)); am = 1
    for s in (skala, skala / 2.1, skala / 4.3):
        g = rg.normal(size=(int(h / s) + 4, int(w / s) + 4)).astype("float32"); im = np.asarray(Image.fromarray(g, "F").resize((int(g.shape[1] * s), int(g.shape[0] * s)), Image.BICUBIC)); o += im[:h, :w] * am; am *= .5
    return o / 1.6
def jarak(m, maks=16):
    """jarak (petak) tiap petak True ke petak False terdekat"""
    d = np.where(m, 99., 0.)
    for _ in range(maks):
        p = np.pad(d, 1, mode="edge"); d = np.minimum.reduce([d, p[:-2, 1:-1] + 1, p[2:, 1:-1] + 1, p[1:-1, :-2] + 1, p[1:-1, 2:] + 1, p[:-2, :-2] + 1.41, p[2:, 2:] + 1.41, p[:-2, 2:] + 1.41, p[2:, :-2] + 1.41])
    return np.minimum(d, maks)
def simpan_mesh(nama, X, Z, Y, N, F, C=None):
    if len(F) == 0: return
    m = M(); P = np.stack([X, Y, Z], 1); u, inv = np.unique(F.ravel(), return_inverse=True); c = np.ones((len(u), 3)) if C is None else C[u]
    m.tambah(P[u], N[u], P[u][:, [0, 2]], 0, c * 2, 0, 0, inv.ravel()); m.simpan(f"{OUT}/{nama}.bin", False)
for nm, konst in PETA.items():
    R = baris(konst); H, W = len(R), len(R[0]); luar = "R" if nm == "gunung_batu" else "#"; seed = sum(map(ord, nm))
    G = np.full((H + 2 * MG, W + 2 * MG), luar); G[MG:-MG, MG:-MG] = np.array([list(r) for r in R])
    for x in range(W):     # jalan berlanjut di luar gerbang utara/selatan
        for z, a, b in ((0, 0, MG), (H - 1, H + MG, H + 2 * MG)):
            if R[z][x] in "=." and R[z][x] == "=": G[a:b, x + MG] = "="
    is_ = lambda s: np.isin(G, list(s)); gn = nm == "gunung_batu"; h, w = G.shape
    # ---- tinggi
    alam = is_("R") if gn else is_("#"); d = jarak(alam); air = is_("~"); lava = is_("L"); jb = is_("B")
    p = np.pad(lava, 1); dl = (p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]); jl = jb & dl
    n = derau(h, w, 7, seed); T = np.zeros((h, w))
    if gn: T += np.where(alam, np.interp(d, [0, 1, 1.42, 2, 3, 6, 9, 14], [0, .45, .75, 1.15, 1.55, 1.75, 3.6, 6.5]) * (1 + .28 * n), 0)
    else: T += np.where(alam, np.interp(d, [0, 1, 2, 4, 8, 14], [0, .03, .10, .40, .95, 1.9]) * (1 + .5 * n), 0)
    T += np.where(air | (jb & ~jl), -.55, 0) + np.where(lava | jl, -.40, 0)
    S = 2; gx = np.arange(0, w * S + 1) / S; gz = np.arange(0, h * S + 1) / S; X, Z = np.meshgrid(gx, gz)      # sudut kisi (koordinat petak-pinggir)
    wx, wz = derau(*X.shape, 5, seed + 1) * .16, derau(*X.shape, 5, seed + 2) * .16
    def bil(A, x, z):
        x, z = np.clip(x - .5, 0, w - 1.001), np.clip(z - .5, 0, h - 1.001); i, j = z.astype(int), x.astype(int); fz, fx = z - i, x - j; return A[i, j] * (1 - fz) * (1 - fx) + A[i, j + 1] * (1 - fz) * fx + A[i + 1, j] * fz * (1 - fx) + A[i + 1, j + 1] * fz * fx
    isi = (alam | air | lava | jb).astype(float); o = bil(isi, X + wx, Z + wz); v = bil(T, X + wx, Z + wz); ss = lambda a, b, q: np.clip((q - a) / (b - a), 0, 1) ** 2 * (3 - 2 * np.clip((q - a) / (b - a), 0, 1))
    Y = v * ss(.42, .92, o); Y = np.where(np.abs(v) > .9, v * ss(.40, .8, o), Y); rinci = derau(*X.shape, 3, seed + 3); Y += np.where(o > .6, rinci * (.16 if gn else .04) * ss(.6, 1, o), -.018 - .016 * rinci.clip(-1, 1)); wd = is_("HDWNJCAUQKZ").astype(float); 
    if nm == "hutan_lebat": Y += .0
    dx = np.gradient(Y, axis=1) * S; dz = np.gradient(Y, axis=0) * S; N = np.stack([-dx, np.ones_like(Y), -dz], -1); N /= np.linalg.norm(N, axis=-1, keepdims=True)
    q = np.arange(X.size).reshape(X.shape); Xf, Zf, Yf, Nf = X.ravel() - MG, Z.ravel() - MG, Y.ravel(), N.reshape(-1, 3); jml = 0
    air_d = jarak(~(air | (jb & ~jl)), 3) ; lava_d = jarak(~(lava | jl), 3)
    for cz in range(math.floor(-MG / SEL), math.ceil((H + MG) / SEL)):
        for cx in range(math.floor(-MG / SEL), math.ceil((W + MG) / SEL)):
            a0, a1 = max(cz * SEL + MG, 0), min((cz + 1) * SEL + MG, h); b0, b1 = max(cx * SEL + MG, 0), min((cx + 1) * SEL + MG, w)
            if a1 <= a0 or b1 <= b0: continue
            i, j = [k.ravel() for k in np.meshgrid(np.arange(a0 * S, a1 * S), np.arange(b0 * S, b1 * S), indexing="ij")]; A, B, C, D = q[i, j], q[i, j + 1], q[i + 1, j + 1], q[i + 1, j]
            F = np.stack([A, B, C, A, C, D], 1).reshape(-1, 3); simpan_mesh(f"{nm}__tanah_{cx}_{cz}", Xf, Zf, Yf, Nf, F); jml += len(F)
            for jn, dd, tg in (("air", air_d, -.13), ("lava", lava_d, -.10)):
                zz, xx = np.nonzero(dd[a0:a1, b0:b1] <= 1.0); 
                if len(zz) == 0: continue
                P, FF, CC = [], [], []
                for z0, x0 in zip(zz + a0, xx + b0):
                    k = len(P)
                    for uz in (0, .5, 1):
                        for ux in (0, .5, 1): gi, gj = int((z0 + uz) * S), int((x0 + ux) * S); P.append((x0 + ux - MG, z0 + uz - MG)); CC.append(np.clip((tg - Y[gi, gj]) / .42, 0, 1))
                    for a in (0, 1):
                        for b in (0, 1): e = k + a * 3 + b; FF += [e, e + 1, e + 4, e, e + 4, e + 3]
                P = np.array(P, float); CC = np.array(CC)[:, None].repeat(3, 1); uq, inv = np.unique(P, axis=0, return_index=True)[0:2]; mp = {tuple(p): ii for ii, p in enumerate(uq)}; ff = np.array([mp[tuple(P[f])] for f in FF]).reshape(-1, 3); ada = CC[inv][ff].max((1, 2)) > 0; ff = ff[ada]
                simpan_mesh(f"{nm}__{jn}_{cx}_{cz}", uq[:, 0], uq[:, 1], np.full(len(uq), tg), np.tile([0., 1, 0], (len(uq), 1)), ff, CC[inv])
    # ---- peta campuran
    up = lambda m: np.kron(m.astype(float), np.ones((PX, PX))); hh, ww = h * PX, w * PX; dr1, dr2 = derau(hh, ww, 9, seed + 5), derau(hh, ww, 26, seed + 6)
    vz, vx = np.meshgrid(np.arange(hh), np.arange(ww), indexing="ij"); g1, g2 = derau(hh, ww, 20, seed + 8), derau(hh, ww, 20, seed + 9)
    def lengkung(a, kuat):   # geser contoh dengan derau supaya tepi tidak lurus
        return a[np.clip(vz + g1 * kuat * PX, 0, hh - 1).astype(int), np.clip(vx + g2 * kuat * PX, 0, ww - 1).astype(int)]
    def lembut(m, r=1.7, k=.12): return np.clip(_g(up(m), r) + dr1 * k * (_g(up(m), 3.5) > .02) * (_g(up(m), 3.5) < .98), 0, 1)
    jln = is_("=B"); kob = np.zeros((h, w), bool)
    if nm == "desa_awal": kob[MG + 8:MG + 18, MG + 17:MG + 28] = True; kob &= jln | is_("W"); kob |= is_("W")
    jalan = lengkung(lembut(jln | is_("HDJ"), 3.4 if nm == "desa_awal" else 2.4, .22), .42 if not gn else .3); hutan = lembut(alam, 3.2, .16)
    if gn: A_, B_, C_ = lembut(is_("GX"), 3, .2), np.clip(_g(up(lava | jl), 4.5) * 2.1 + dr1 * .1, 0, 1), np.zeros((hh, ww))
    elif nm == "hutan_lebat": A_, B_, C_ = np.clip(_g(up(air), 4) * 1.6 + .5 * (dr2 > 1.1), 0, 1), lembut(is_("RKPN"), 3, .2), np.clip(_g(up(alam), 11) * 1.5 - .25 + dr2 * .35, 0, 1)
    else: A_, B_, C_ = np.clip(_g(up(air | jb), 3.2) * 1.55 + dr1 * .07, 0, 1), (np.clip(lengkung(_g(up(kob), 9.0), 1.7) * 1.25 - .08 - .42 * np.clip(dr2 * .8 + dr1 * .45 - .45, 0, 1), 0, 1) if nm == "desa_awal" else lembut(is_("SRNA"), 2.0, .16)), lembut(is_("T"), 1.6, .05)
    # jejak roda: garis tengah jalan sempit
    jj = np.zeros((hh, ww)); gen = np.zeros((hh, ww))
    for sm in (0, 1):
        Q = jln if sm == 0 else jln.T; J = np.zeros((Q.shape[0] * PX, Q.shape[1] * PX))
        Qv = Q.T   # panjang jalur tegak lurus
        for z in range(Q.shape[0]):
            x = 0
            while x < Q.shape[1]:
                if not Q[z, x]: x += 1; continue
                e = x
                while e < Q.shape[1] and Q[z, e]: e += 1
                if e - x <= 6 and Q[max(0, z - 4):z + 5, (x + e) // 2].all():
                    c = (x + e) / 2 * PX; xs = np.arange(Q.shape[1] * PX) + .5; bl = (np.sin(np.arange(PX) / PX + z) * .0)
                    for k in range(PX): u = xs - c - 1.1 * math.sin((z + k / PX) * .55) * min(1, (e - x) / 4); J[z * PX + k] = np.maximum(J[z * PX + k], np.exp(-((np.abs(u) - .42 * PX) / (.13 * PX)) ** 2))
                x = e
        jj = np.maximum(jj, J if sm == 0 else J.T)
    jj *= np.clip(.75 + dr2 * .5, 0, 1); lubang = np.clip((dr1 - .55) * 1.6, 0, 1) * np.clip(dr2 + .6, 0, 1); gen = np.clip(lubang * (jalan > .7) + jj * np.clip(dr1 * 1.2 - .35, 0, 1), 0, 1) * (0 if gn else 1)
    teduh = 1 - np.clip(_g(up(is_("HDNSPWJCA") if not gn else is_("S")), 3.0) * .75 + _g(up(is_("#")), 8) * .38 + (_g(up(alam), 5) * .25 if gn else 0), 0, .62)
    b8 = lambda a: (np.clip(a, 0, 1) * 255).astype("uint8")
    Image.fromarray(np.dstack([b8(jalan), b8(hutan), b8(A_), b8(B_)]), "RGBA").save(f"{PNG}/{nm}_s1.png"); Image.fromarray(np.dstack([b8(teduh), b8(gen), b8(jj), b8(C_)]), "RGBA").save(f"{PNG}/{nm}_s2.png")
    t = ((np.clip(Y, -2, 14) + 2) / 16 * 65535).astype(int); Image.fromarray(np.dstack([t // 256, t % 256, t * 0]).astype("uint8")).save(f"{PNG}/{nm}_t.png"); print(nm, G.shape, "segitiga tanah", jml, "tinggi", Y.min().round(2), Y.max().round(2))
rg = np.random.default_rng(4); Q = []     # derau.png: 3 derau berulang
for k in range(3):
    f = np.fft.fft2(rg.normal(size=(256, 256))); q = np.hypot(np.fft.fftfreq(256)[:, None], np.fft.fftfreq(256)[None]) * 256; a = np.real(np.fft.ifft2(f * np.where(q > 0, 1 / np.maximum(q, 2.5) ** 1.35, 0))); a = (a - a.mean()) / a.std(); Q.append((np.clip(a * .21 + .5, 0, 1) * 255).astype("uint8"))
Image.fromarray(np.dstack(Q)).save(PNG + "/../derau.png")
