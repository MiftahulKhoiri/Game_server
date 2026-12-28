"""Perakit mesh numpy untuk aset dunia. Satuan = petak (1 petak = 1,75 m), y ke atas, muka bangunan +z.
Keluaran .bin dibaca impor.gd: 'MESH' n_titik n_indeks lalu float32 [posisi3 normal3 singgung4 uv2 lapis2 warna4] per titik, int32 indeks."""
import json, math, os, struct
import numpy as np
LAPIS = {n: i for i, n in enumerate(json.load(open(os.path.join(os.path.dirname(__file__), "../../../client/games/the_last_dragon_2/assets/bahan/lapis.json")))["bahan"])}
UK = {"batu_dinding": 1.5, "batu_balok": 1.6, "batu_lumut": 1.4, "batu_bata": 1.1, "plester": 1.6, "papan": 1.1, "papan_gelap": 1.1, "papan_datar": 1.2, "jerami": 1.6, "sirap": 1.5,
      "genteng": 1.6, "tebing": 2.2, "basal": 2.0, "besi": 1.0, "besi_karat": 1.0, "kain": .8, "kulit_ek": .9, "kulit_pinus": .8, "kulit_birch": .9, "kobel": 1.5, "lantai_batu": 1.8, "kulit_hewan": .7, "polos": .6, "lumut": 1.2}
FL = {"kulit_ek": 0, "kulit_pinus": 1, "kulit_birch": 2, "ek": 3, "ek2": 4, "rimbun": 5, "birch": 6, "cemara": 7, "cemara_b": 8, "pinus": 9, "pakis": 10, "pakis_b": 11, "rumput": 12, "bunga": 13, "semak": 14, "gandum": 15}
def V(*a): return np.array(a, float)
def sat(v): v = np.asarray(v, float); return v / max(np.linalg.norm(v), 1e-9)
def putar(ax, a):
    x, y, z = sat(ax); c, s = math.cos(a), math.sin(a); C = 1 - c
    return np.array([[c + x*x*C, x*y*C - z*s, x*z*C + y*s], [y*x*C + z*s, c + y*y*C, y*z*C - x*s], [z*x*C - y*s, z*y*C + x*s, c + z*z*C]])
def ry(a): return putar((0, 1, 0), a)


class M:
    def __init__(s, flora=False):
        s.b = []; s.idx = []; s.n = 0; s.flora = flora
    def lp(s, n): return n if isinstance(n, (int, float)) else (FL if s.flora else LAPIS)[n]
    def uk(s, n): return UK.get(n, 1.0) if isinstance(n, str) else 1.0
    def tambah(s, P, Nn, U, lapis, rona=(1, 1, 1), a=0.0, nyala=0.0, idx=None, T=None):
        P = np.asarray(P, float); n = len(P); c = np.zeros((n, 4)); c[:, :3] = np.asarray(rona) * .5; c[:, 3] = a
        l = np.zeros((n, 2)); l[:, 0] = s.lp(lapis); l[:, 1] = nyala
        t = np.zeros((n, 4)); t[:, 3] = 1
        if T is not None: t[:, :3] = T
        s.b.append([P, np.asarray(Nn, float), t, np.asarray(U, float), l, c]); s.idx.append((np.arange(n) if idx is None else np.asarray(idx)) + s.n); s.n += n; return s.b[-1]
    def kisi(s, P, U, lapis, rona=(1, 1, 1), a=0.0, nyala=0.0, balik=False, datar=False):
        """P[i,j,3] permukaan; normal halus = dP/dj x dP/di (j = u, i = v ke bawah)"""
        P = np.asarray(P, float); I, J = P.shape[:2]
        if datar:
            for i in range(I - 1):
                for j in range(J - 1): s.empat(P[i + 1, j], P[i + 1, j + 1], P[i, j + 1], P[i, j], lapis, [U[i + 1][j], U[i + 1][j + 1], U[i][j + 1], U[i][j]], rona, a, nyala)
            return
        dj, di = np.gradient(P, axis=1), np.gradient(P, axis=0)
        if np.allclose(P[:, 0], P[:, -1]): e = (P[:, 1] - P[:, -2]) / 2; dj[:, 0] = dj[:, -1] = e
        N = np.cross(di, dj); N = -N if balik else N
        N /= np.maximum(np.linalg.norm(N, axis=-1, keepdims=True), 1e-9); T = dj / np.maximum(np.linalg.norm(dj, axis=-1, keepdims=True), 1e-9)
        q = np.arange(I * J).reshape(I, J); A, B, C, D = q[:-1, :-1].ravel(), q[:-1, 1:].ravel(), q[1:, 1:].ravel(), q[1:, :-1].ravel()
        f = np.stack([A, B, C, A, C, D], 1).ravel() if not balik else np.stack([A, C, B, A, D, C], 1).ravel()
        r = np.asarray(rona); r = r.reshape(-1, 3) if r.ndim == 3 else r; aa = np.asarray(a); aa = aa.ravel() if aa.ndim else a
        return s.tambah(P.reshape(-1, 3), N.reshape(-1, 3), np.asarray(U, float).reshape(-1, 2), lapis, r, aa, nyala, f, T.reshape(-1, 3))
    def empat(s, a, b, c, d, lapis, uv=None, rona=(1, 1, 1), am=0.0, nyala=0.0, bagi=0, uv0=(0, 0)):
        """a kiri-bawah, b kanan-bawah, c kanan-atas, d kiri-atas dilihat dari depan"""
        a, b, c, d = [np.asarray(q, float) for q in (a, b, c, d)]; n = sat(np.cross(b - a, d - a) if np.linalg.norm(np.cross(b - a, d - a)) > 1e-9 else np.cross(c - b, d - c)); t = sat(b - a); bt = np.cross(n, t); k = s.uk(lapis)
        if uv is None: uv = [(np.dot(q - a, t) / k + uv0[0], -np.dot(q - a, bt) / k + uv0[1]) for q in (a, b, c, d)]
        uv = [np.asarray(q, float) for q in uv]
        nu = max(1, int(math.ceil(np.linalg.norm(b - a) / bagi))) if bagi else 1; nv = max(1, int(math.ceil(np.linalg.norm(d - a) / bagi))) if bagi else 1
        P, U = [], []
        for i in range(nv + 1):
            for j in range(nu + 1):
                x, y = j / nu, i / nv; w = ((1 - x) * (1 - y), x * (1 - y), x * y, (1 - x) * y)
                P.append(sum(q * z for q, z in zip((a, b, c, d), w))); U.append(sum(q * z for q, z in zip(uv, w)))
        f = []
        for i in range(nv):
            for j in range(nu): A = i * (nu + 1) + j; f += [A, A + nu + 2, A + 1, A, A + nu + 1, A + nu + 2]
        return s.tambah(P, np.tile(n, (len(P), 1)), U, lapis, rona, am, nyala, f, np.tile(t, (len(P), 1)))
    def segi3(s, a, b, c, lapis, rona=(1, 1, 1), am=0.0):
        a, b, c = [np.asarray(q, float) for q in (a, b, c)]; n = sat(np.cross(b - a, c - a)); t = sat(b - a); bt = np.cross(n, t); k = s.uk(lapis)
        s.tambah([a, c, b], [n] * 3, [(np.dot(q - a, t) / k, -np.dot(q - a, bt) / k) for q in (a, c, b)], lapis, rona, am, 0, None, [t] * 3)
    def kotak(s, uk, pos, lapis, R=None, rona=(1, 1, 1), am=0.0, nyala=0.0, bagi=.6, serat=None, buang="", bev=0.0, uv0=None):
        """serat: sumbu panjang (0,1,2) untuk balok/papan: UV memanjang mengikuti papan tegak (v). buang: sisi yang tidak perlu ('b' bawah, 'k' belakang...)"""
        h = np.asarray(uk, float) / 2; R = np.eye(3) if R is None else R; pos = np.asarray(pos, float); uv0 = uv0 or tuple(np.abs(np.sin(pos * 12.9 + 1.7))[:2])
        S = {"d": ((0, 0, 1), (1, 0, 0)), "k": ((0, 0, -1), (-1, 0, 0)), "r": ((1, 0, 0), (0, 0, -1)), "l": ((-1, 0, 0), (0, 0, 1)), "a": ((0, 1, 0), (1, 0, 0)), "b": ((0, -1, 0), (1, 0, 0))}
        k = s.uk(lapis)
        for nm, (n, t) in S.items():
            if nm in buang: continue
            n, t = V(*n), V(*t); bt = np.cross(n, t); C = n * h; T = t * abs(t @ h); B = bt * abs(bt @ h)
            q = [C - T - B, C + T - B, C + T + B, C - T + B]
            if bev and nm != "b":
                q = [p - (T / max(np.linalg.norm(T), 1e-6)) * bev * sx - (B / max(np.linalg.norm(B), 1e-6)) * bev * sy for p, (sx, sy) in zip(q, ((-1, -1), (1, -1), (1, 1), (-1, 1)))]
            if serat is not None:
                e = V(*(i == serat for i in range(3))); uv = []
                sm = t if abs(bt @ e) > .5 else (bt if abs(t @ e) > .5 else t)
                for p in q: uv.append((uv0[0] + (p @ sm) / k, uv0[1] + (p @ e if abs(n @ e) < .5 else p @ np.cross(n, sm)) / k))
            else: uv = [((p @ t) / k + uv0[0], -(p @ bt) / k + uv0[1]) for p in q]
            s.empat(*[R @ p + pos for p in q], lapis, uv, rona, am, nyala, bagi)
        if bev:   # rusuk miring: 4 tegak + 4 atas
            for sx, sz in ((1, 1), (1, -1), (-1, -1), (-1, 1)):
                a = V(sx * h[0], 0, sz * (h[2] - bev)); b = V(sx * (h[0] - bev), 0, sz * h[2]); y0, y1 = V(0, -h[1], 0), V(0, h[1] - bev, 0)
                p, q = (a, b) if sx * sz < 0 else (b, a)
                s.empat(*[R @ w + pos for w in (p + y0, q + y0, q + y1, p + y1)], lapis, None, rona, am, nyala, 0, uv0)
            for n, t in (((0, 0, 1), (1, 0, 0)), ((0, 0, -1), (-1, 0, 0)), ((1, 0, 0), (0, 0, -1)), ((-1, 0, 0), (0, 0, 1))):
                n, t = V(*n), V(*t); L = t * (abs(t @ h) - bev); d = n * abs(n @ h)
                s.empat(*[R @ w + pos for w in (d - L + V(0, h[1] - bev, 0), d + L + V(0, h[1] - bev, 0), d - n * bev + L + V(0, h[1], 0), d - n * bev - L + V(0, h[1], 0))], lapis, None, rona, am, nyala, 0, uv0)
    def pipa(s, T, r, seg, lapis, rona=(1, 1, 1), a=0.0, nyala=0.0, tutup=False, gelombang=None, vskala=None, sudut0=0.0):
        """pipa mengikuti titik T dengan jari r (daftar)"""
        T = np.asarray(T, float); r = np.broadcast_to(np.asarray(r, float), len(T)); d = np.gradient(T, axis=0); P = np.zeros((len(T), seg + 1, 3)); U = np.zeros((len(T), seg + 1, 2)); k = s.uk(lapis)
        x = sat(np.cross(d[0], V(0, 0, 1) if abs(sat(d[0])[2]) < .9 else V(1, 0, 0))); L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(T, axis=0), axis=1))]); kel = max(1, round(2 * math.pi * r.max() / k)) if r.max() > .1 else max(.25, 2 * math.pi * r.max() / k)
        for i in range(len(T)):
            y = sat(d[i]); x = sat(x - y * (x @ y)); z = np.cross(x, y)
            for j in range(seg + 1):
                w = 2 * math.pi * j / seg + sudut0; rr = r[i] * (gelombang(i, w) if gelombang else 1); P[i, j] = T[i] + (x * math.cos(w) + z * math.sin(w)) * rr; U[i, j] = (j / seg * kel, -L[i] / (vskala or k))
        aa = np.repeat(np.asarray(a)[:, None], seg + 1, 1) if np.ndim(a) else a
        rr = np.repeat(np.asarray(rona)[:, None, :], seg + 1, 1) if np.ndim(rona) == 2 else rona
        s.kisi(P, U, lapis, rr, aa, nyala, balik=False)
        if tutup:
            for e, sg in ((0, -1), (-1, 1)):
                n = sat(d[e]) * sg; c = T[e]; Q = [c] + list(P[e, :-1]); uv = [(0, 0)] + [(((p - c) @ x) / k, ((p - c) @ np.cross(n, x)) / k) for p in P[e, :-1]]; f = []
                for j in range(seg):
                    q = [0, 1 + j, 1 + (j + 1) % seg]; f += q if sg > 0 else [q[0], q[2], q[1]]
                s.tambah(Q, [n] * len(Q), uv, lapis, rona[e] if np.ndim(rona) == 2 else rona, a[e] if np.ndim(a) else a, nyala, f, [x] * len(Q))
    def tabung(s, r0, r1, h, pos, seg, lapis, R=None, **k):
        R = np.eye(3) if R is None else R; pos = np.asarray(pos, float); s.pipa([R @ V(0, -h / 2, 0) + pos, R @ V(0, h / 2, 0) + pos], [r0, r1], seg, lapis, tutup=True, **k)
    def bola(s, r, pos, lapis, seg=10, cin=6, skala=(1, 1, 1), derau=0.0, benih=0, **k):
        rg = np.random.default_rng(benih); P = np.zeros((cin + 1, seg + 1, 3)); U = np.zeros((cin + 1, seg + 1, 2)); q = 1 + derau * rg.normal(size=(cin + 1, seg)); q[0] = q[0, 0]; q[-1] = q[-1, 0]
        for i in range(cin + 1):
            for j in range(seg + 1):
                f, w = math.pi * i / cin, 2 * math.pi * j / seg; P[i, j] = V(math.sin(f) * math.sin(w), math.cos(f), math.sin(f) * math.cos(w)) * r * q[i, j % seg] * np.array(skala) + pos; U[i, j] = (j / seg * 6.28 * r / s.uk(lapis), i / cin * 3.14 * r / s.uk(lapis))
        s.kisi(P, U, lapis, **k)
    def kartu(s, c, kn, at, w, h, lapis, pusat=None, rona=(1, 1, 1), goyang=.7, uv=(0, 0, 1, 1), bungkuk=.35, berdiri=False, ruas=1):
        """kartu daun; berdiri: pangkal di c dan goyang 0 di bawah"""
        kn, at = sat(kn), sat(at); P, N, U, A = [], [], [], []
        e = .006; n0 = np.cross(kn, at)
        for i in range(ruas + 1):
            for j in (0, 1):
                y = i / ruas; o = kn * w * (j - .5) + at * h * (y if berdiri else y - .5); p = c + o; P.append(p)
                N.append(sat(sat(p - pusat) + V(0, bungkuk, 0)) if pusat is not None else sat(V(0, 1, 0) + n0 * .25)); U.append((uv[0] + (uv[2] - uv[0]) * (e + j * (1 - 2 * e)), uv[1] + (uv[3] - uv[1]) * (e + (1 - y) * (1 - 2 * e)))); A.append(goyang * (y ** 1.5 if berdiri else 1))
        f = []
        for i in range(ruas): q = i * 2; f += [q, q + 3, q + 1, q, q + 2, q + 3]
        r = np.asarray(rona, float)
        s.tambah(P, N, U, lapis, np.tile(r, (len(P), 1)) if r.ndim == 1 else r, np.array(A), 0, f, [kn] * len(P))
    def gabung(s, o, R=None, pos=(0, 0, 0), sk=1.0, rona=(1, 1, 1)):
        R = np.eye(3) if R is None else R
        for b, i in zip(o.b, o.idx):
            q = [x.copy() for x in b]; q[0] = q[0] * sk @ R.T + np.asarray(pos, float); q[1] = q[1] @ R.T; q[2][:, :3] = q[2][:, :3] @ R.T; q[5][:, :3] *= np.asarray(rona); s.b.append(q); s.idx.append(i + s.n)
        s.n += o.n
    def larik(s): return [np.concatenate([b[i] for b in s.b]) for i in range(6)], np.concatenate(s.idx).astype("int32")
    def ao(s, jarak=.9, kuat=.75, n=28, tanah=True, lewati=()):
        """gelapkan titik yang terhalang (BVH Blender)"""
        import bpy  # noqa: F401 (mathutils ikut paket bpy)
        from mathutils.bvhtree import BVHTree
        A, I = s.larik(); P = A[0]; F = I.reshape(-1, 3); v = P.tolist(); f = F.tolist()
        if tanah: o = len(v); v += [[-50, 0, -50], [50, 0, -50], [50, 0, 50], [-50, 0, 50]]; f += [[o, o + 1, o + 2], [o, o + 2, o + 3]]
        T = BVHTree.FromPolygons(v, f); rg = np.random.default_rng(1); D = rg.normal(size=(n, 3)); D /= np.linalg.norm(D, axis=1, keepdims=True); ob = {}
        out = np.ones(len(P))
        for k in range(len(P)):
            key = tuple(np.round(np.concatenate([P[k], A[1][k]]), 2)); 
            if key in ob: out[k] = ob[key]; continue
            nn = A[1][k]; kena = tot = 0
            for d in D:
                c = d @ nn
                if c < 0: d = -d; c = -c
                tot += c; h = T.ray_cast((P[k] + nn * .012).tolist(), d.tolist(), jarak)
                if h[0] is not None: kena += c * (1 - .6 * h[3] / jarak)
            ob[key] = out[k] = 1 - kuat * kena / max(tot, 1e-6)
        i = 0
        for b in s.b: m = len(b[0]); b[5][:, :3] *= out[i:i + m, None]; i += m
    def simpan(s, f, segi=True):
        A, I = s.larik(); A[5] = A[5].clip(0, 1); X = np.concatenate([A[0], A[1], A[2], A[3], A[4], A[5]], 1).astype("<f4")
        with open(f, "wb") as o: o.write(struct.pack("<4sii", b"MESH", len(X), len(I))); o.write(X.tobytes()); o.write(I.astype("<i4").tobytes())
        if segi: print(os.path.basename(f), "segitiga", len(I) // 3, "titik", len(X), "kotak", A[0].min(0).round(2), A[0].max(0).round(2))
