"""Inti pembuat orang The Last Dragon: badan MakeHuman (CC0) lewat MPFB (alat bantu saja), pose baku, pakaian .mhclo, morf, dan penulis GLB.
Ruang: meter, Y ke atas, +Z ke depan. Semua badan (pria, wanita, anak, tua) disetel ke pose A yang sama sehingga arah tulang diam
identik: satu pustaka gerak berlaku untuk semuanya (Skeleton3D.motion_scale menyamakan tinggi pinggul).
Pakai: K=/tmp/k BLENDER_USER_RESOURCES=/tmp/k/bl python3 <skrip>.py"""
import glob, gzip, json, math, os, struct, sys
import bpy  # noqa: F401  (harus lebih dulu supaya mathutils tersedia)
import numpy as np

K = os.environ.get("K", "/tmp/k")
MH, PK = K + "/dl/mh", K + "/dl/pk"
TGT = glob.glob(K + "/dl/mp/*/src/mpfb/data/targets")[0]
OUT = "/home/claude/kerja/Game_server/client/games/the_last_dragon_2/assets/orang"

# nama MPFB -> nama kita
PETA = {"Root": "root", "pelvis": "hips", "spine_01": "spine", "spine_02": "spine2", "spine_03": "chest", "neck_01": "neck", "head": "head"}
for s in "lr":
    PETA.update({f"clavicle_{s}": f"clavicle.{s}", f"upperarm_{s}": f"upperarm.{s}", f"lowerarm_{s}": f"lowerarm.{s}", f"hand_{s}": f"hand.{s}",
                 f"thigh_{s}": f"upperleg.{s}", f"calf_{s}": f"lowerleg.{s}", f"foot_{s}": f"foot.{s}", f"ball_{s}": f"toes.{s}",
                 f"thumb_01_{s}": f"thumb1.{s}", f"thumb_02_{s}": f"thumb2.{s}", f"thumb_03_{s}": f"thumb2.{s}",
                 f"index_01_{s}": f"index1.{s}", f"index_02_{s}": f"index2.{s}", f"index_03_{s}": f"index2.{s}"})
    for j in ("middle", "ring", "pinky"):
        PETA.update({f"{j}_01_{s}": f"mid1.{s}", f"{j}_02_{s}": f"mid2.{s}", f"{j}_03_{s}": f"mid2.{s}"})
INDUK = {"root": None, "hips": "root", "spine": "hips", "spine2": "spine", "chest": "spine2", "neck": "chest", "head": "neck"}
for s in "lr":
    INDUK.update({f"clavicle.{s}": "chest", f"upperarm.{s}": f"clavicle.{s}", f"lowerarm.{s}": f"upperarm.{s}", f"hand.{s}": f"lowerarm.{s}",
                  f"handslot.{s}": f"hand.{s}", f"thumb1.{s}": f"hand.{s}", f"thumb2.{s}": f"thumb1.{s}", f"index1.{s}": f"hand.{s}", f"index2.{s}": f"index1.{s}",
                  f"mid1.{s}": f"hand.{s}", f"mid2.{s}": f"mid1.{s}", f"upperleg.{s}": "hips", f"lowerleg.{s}": f"upperleg.{s}", f"foot.{s}": f"lowerleg.{s}", f"toes.{s}": f"foot.{s}"})
for i, x in enumerate(("l", "m", "r")):          # jubah: 3 lajur x 3 ruas
    INDUK.update({f"jubah1.{x}": "chest", f"jubah2.{x}": f"jubah1.{x}", f"jubah3.{x}": f"jubah2.{x}"})
INDUK.update({"rambut1": "head", "rambut2": "rambut1", "rambut3": "rambut2"})
TULANG = list(INDUK)
NB = len(TULANG)
IDX = {b: i for i, b in enumerate(TULANG)}
KE = {"hips": "spine", "spine": "spine2", "spine2": "chest", "chest": "neck", "neck": "head"}


def u(v):
    v = np.asarray(v, float)
    return v / max(np.linalg.norm(v, axis=-1, keepdims=True).max() if v.ndim == 1 else 1, 1e-9) if v.ndim == 1 else v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)


def putar(a, b):
    """Matriks putar terkecil dari arah a ke arah b."""
    a, b = u(a), u(b)
    v, c = np.cross(a, b), float(a @ b)
    if c < -.9999:
        return -np.eye(3)
    k = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]])
    return np.eye(3) + k + k @ k / (1 + c)


def sumbu(ax, deg):
    x, y, z = u(ax)
    a = math.radians(deg); c, s = math.cos(a), math.sin(a); C = 1 - c
    return np.array([[c + x * x * C, x * y * C - z * s, x * z * C + y * s], [y * x * C + z * s, c + y * y * C, y * z * C - x * s], [z * x * C - y * s, z * y * C + x * s, c + z * z * C]])


_T = {}


def target(nama):
    """Selisih titik dari berkas target MakeHuman, mis. 'nose/nose-width1-incr' (l- otomatis dipasangkan r-)."""
    if nama not in _T:
        i, d = [], []
        for b in gzip.open(f"{TGT}/{nama}.target.gz", "rt"):
            q = b.split()
            if len(q) == 4 and q[0][0] != "#":
                i.append(int(q[0])); d.append([float(x) for x in q[1:]])
        _T[nama] = (np.array(i, int), np.array(d) * .1)
    return _T[nama]


def tambah(V, daftar, skala=1.0):
    V = V.copy()
    for n, w in daftar.items():
        for m in ([n, n.replace("/l-", "/r-")] if "/l-" in n else [n]):
            i, d = target(m)
            V[i] += d * w * skala
    return V


_DASAR = {}


def dasar_mpfb(makro, ras):
    """Titik badan + sendi + bobot dari MPFB untuk satu set sifat (jenis kelamin, umur, otot, berat, ...)."""
    import bpy
    if "HS" not in _DASAR:
        bpy.ops.preferences.addon_enable(module="bl_ext.user_default.mpfb")
        from bl_ext.user_default.mpfb.services.humanservice import HumanService
        _DASAR["HS"] = HumanService
    HS = _DASAR["HS"]
    for o in list(bpy.data.objects):
        if o.name.startswith("Human"):
            bpy.data.objects.remove(o)
    b = HS.create_human(macro_detail_dict=dict(makro, race=ras))
    n = len(b.data.vertices)
    kb = b.data.shape_keys.key_blocks
    a = np.empty(n * 3); kb[0].data.foreach_get("co", a); V0 = a.reshape(-1, 3).copy(); V = V0.copy()
    for q in kb[1:]:
        if q.value:
            q.data.foreach_get("co", a); V += (a.reshape(-1, 3) - V0) * q.value
    r = HS.add_builtin_rig(b, "game_engine")
    J = {x.name: (np.array(x.head_local), np.array(x.tail_local)) for x in r.data.bones}
    if "F" not in _DASAR:
        _DASAR["F"] = [tuple(p.vertices) for p in b.data.polygons]
        uv = b.data.uv_layers[0].data
        _DASAR["UV"] = [[tuple(uv[l].uv) for l in p.loop_indices] for p in b.data.polygons]
        W = np.zeros((n, NB))
        nm = [g.name for g in b.vertex_groups]
        for v in b.data.vertices:
            for g in v.groups:
                if nm[g.group] in PETA:
                    W[v.index, IDX[PETA[nm[g.group]]]] += g.weight
        W[W.sum(1) == 0, IDX["root"]] = 1
        _DASAR["W"] = W / W.sum(1, keepdims=True)
    yz = lambda p: np.stack([p[..., 0], p[..., 2], -p[..., 1]], -1)
    J = {k: (yz(h), yz(t)) for k, (h, t) in J.items()}
    bpy.data.objects.remove(b); bpy.data.objects.remove(r)
    return yz(V), J


class Badan:
    """Satu tubuh dalam pose baku. V0 = titik MakeHuman asli, V = titik berpose, W bobot, kepala[tulang] = letak sendi."""

    def __init__(self, makro, wajah=None, ras=None, tinggi=None):
        self.V0, J = dasar_mpfb(makro, ras or {"asian": .4, "caucasian": .4, "african": .2})
        if wajah:
            self.V0 = tambah(self.V0, wajah)
        self.W, self.F, self.UV = _DASAR["W"], _DASAR["F"], _DASAR["UV"]
        badan = self.V0[:13380]
        s = (tinggi / (badan[:, 1].max() - badan[:, 1].min())) if tinggi else 1.0
        self.s = s
        self.geser = np.array([0, -badan[:, 1].min() * s, 0])
        self.V0 = self.V0 * s + self.geser
        J = {k: (h * s + self.geser, t * s + self.geser) for k, (h, t) in J.items()}
        H, T = {}, {}
        for a, b in PETA.items():
            if b not in H:
                H[b] = J[a][0]
            T[b] = J[a][1]
        for s_ in "lr":      # ujung jari gabungan = jari tengah
            T[f"mid1.{s_}"], T[f"mid2.{s_}"], H[f"mid2.{s_}"], H[f"mid1.{s_}"] = J[f"middle_01_{s_}"][1], J[f"middle_03_{s_}"][1], J[f"middle_02_{s_}"][0], J[f"middle_01_{s_}"][0]
            T[f"hand.{s_}"] = H[f"mid1.{s_}"]
        for a, b in KE.items():
            T[a] = H[b]
        self.H0, self.T0 = H, T
        self._pose()

    def arah(self, b):
        return u(self.T0[b] - self.H0[b])

    def _pose(self):
        global BAKU
        H = self.H0
        if BAKU is None:       # arah baku dari badan pertama (pria)
            d = {b: self.arah(b) for b in H if b != "root"}
            for b in ("hips", "spine", "spine2", "chest", "neck", "head"):
                d[b] = u([0, d[b][1], d[b][2]])
            lng = u([.71, -.70, .02])
            d["upperarm.l"] = lng
            d["lowerarm.l"] = u([.70, -.70, .12])
            d["hand.l"] = u([.68, -.72, .12])
            Rh = putar(self.arah("hand.l"), d["hand.l"])
            for b in ("thumb1", "thumb2", "index1", "index2", "mid1", "mid2"):
                d[b + ".l"] = u(Rh @ self.arah(b + ".l"))
            d["upperleg.l"] = u([.045, -1, -.01]); d["lowerleg.l"] = u([.045, -1, -.045])
            for b in list(d):
                if b.endswith(".l"):
                    d[b[:-1] + "r"] = d[b] * [-1, 1, 1]
            BAKU = d
        R, P = {"root": np.eye(3)}, {"root": np.zeros(3)}
        for b in TULANG[1:]:
            if b not in H:
                continue
            p = INDUK[b]
            P[b] = P[p] + R[p] @ (H[b] - H[p])
            q = R[p] @ self.arah(b)
            R[b] = putar(q, BAKU[b]) @ R[p]
        # kaki menapak
        self.R, self.P = R, P
        self.V = self.pose(self.V0, self.W)
        dy = self.V[:13380, 1].min()
        for b in P:
            if b != "root":
                P[b] = P[b] - [0, dy, 0]
        self.V = self.pose(self.V0, self.W)
        self.kepala = dict(P)
        self.ujung = {b: P[b] + R[b] @ (self.T0[b] - self.H0[b]) for b in P}
        k = self.kepala
        for s in "lr":        # genggaman: di telapak, di pangkal jari
            sx = 1 if s == "l" else -1
            tl = self.telapak(s)
            k[f"handslot.{s}"] = k[f"hand.{s}"] + (k[f"mid1.{s}"] - k[f"hand.{s}"]) * .86 + tl * .030 * self.ukur
        c, n = k["chest"], k["neck"]
        for x, sx in (("l", 1), ("m", 0), ("r", -1)):
            pj = (k["upperarm.l"][0]) * .80 * sx
            y0, z0 = n[1] - .075 * self.ukur, self.punggung(n[1] - .075 * self.ukur, pj)
            for i in range(3):
                k[f"jubah{i + 1}.{x}"] = np.array([pj * (1 + .10 * i), y0 - i * (y0 - .30 * self.ukur) / 3, z0 - .012])
        zb = self.V[:13380][(self.V[:13380, 1] > k["head"][1] + .06 * self.ukur)][:, 2].min()
        for i in range(3):
            k[f"rambut{i + 1}"] = np.array([0, k["head"][1] + (.075 - .115 * i) * self.ukur, zb - .004])

    @property
    def ukur(self):
        return (self.V[:13380, 1].max()) / 1.8

    def punggung(self, y, x):
        v = self.V[:13380]
        m = (abs(v[:, 1] - y) < .05) & (abs(v[:, 0] - x) < .05)
        return v[m][:, 2].min() if m.any() else -.1

    def telapak(self, s):
        """Arah keluar telapak tangan (dari punggung tangan ke telapak)."""
        P = self.P
        a, b = P[f"index1.{s}"] - P[f"hand.{s}"], P[f"mid1.{s}"] - P[f"hand.{s}"]
        n = u(np.cross(a, b))
        q = self.ujung[f"mid2.{s}"] - P[f"mid1.{s}"]       # jari diam sedikit menekuk ke arah telapak
        return n if n @ q > 0 else -n

    def pose(self, V, W):
        out = np.zeros_like(V)
        for b in self.R:
            w = W[:, IDX[b]]
            m = w > 0
            if m.any():
                h = self.H0[b] if b != "root" else np.zeros(3)
                out[m] += w[m, None] * ((V[m] - h) @ self.R[b].T + self.P[b])
        return out

    # --- pakaian MakeHuman ---
    def pakai(self, jalur):
        """Pasang aset .mhclo. -> bagian {v, f, uv, w, src} dalam pose baku; morf lewat morf()."""
        c = Mhclo.muat(jalur)
        v0 = c.pas(self.V0)
        w = c.bobot(self.W)
        return Bagian(self.pose(v0, w), c.F, c.UV, w, asal=c)

    def morf(self, bg, daftar):
        """Selisih titik bagian `bg` bila wajah/badan memakai target `daftar`."""
        return self.morf_V(bg, tambah(self.V0, daftar, self.s))

    def morf_V(self, bg, V1):
        if bg.asal is None:
            d = self.pose(V1, self.W) - self.V
            return d[bg.dari] if bg.dari is not None else (d[bg.tri] * bg.bar[..., None]).sum(1)
        return self.pose(bg.asal.pas(V1), bg.w) - self.pose(bg.asal.pas(self.V0), bg.w)

    def kulit(self, pilih):
        """Potongan kulit: pilih(titik tengah muka, indeks) -> bool."""
        F = [i for i, f in enumerate(self.F) if max(f) < 13380 and pilih(self.V[list(f)].mean(0), f)]
        dip = sorted({v for i in F for v in self.F[i]})
        no = {v: i for i, v in enumerate(dip)}
        return Bagian(self.V[dip], [tuple(no[v] for v in self.F[i]) for i in F], [self.UV[i] for i in F], self.W[dip], dari=np.array(dip))

    def tulang_diam(self):
        """Basis diam tiap tulang (kolom X, Y, Z): Y sepanjang tulang, X = sumbu engsel."""
        B = {}
        for b in TULANG:
            g = b.split(".")[0]
            if b == "root" or b.startswith("jubah") or b.startswith("rambut"):
                B[b] = np.eye(3) if b == "root" else np.diag([1., -1., -1.])
                continue
            y = BAKU[b if not b.startswith("handslot") else "hand" + b[8:]]
            s = b[-1]
            if g in ("upperarm", "lowerarm", "clavicle"):
                x = np.array([-.70, -.70, 0]) if s == "l" else np.array([-.70, .70, 0])
                if g == "clavicle":
                    x = np.array([0, 0, 1.]) if s == "l" else np.array([0, 0, -1.])
            elif g in ("hand", "handslot", "thumb1", "thumb2", "index1", "index2", "mid1", "mid2"):
                t = self.telapak(s)
                x = np.cross(y, t) if not g.startswith("thumb") else np.cross(y, t)
            else:
                x = np.array([1., 0, 0])
            if g == "handslot":      # sumbu Y = arah gagang (keluar di sisi ibu jari), Z = punggung jari
                yy = u(-np.cross(y, t)) if s == "l" else u(np.cross(y, t))
                ib = self.P[f"index1.{s}"] - self.P[f"mid1.{s}"]
                if yy @ ib < 0:
                    yy = -yy
                z = u(y - yy * (y @ yy)); x = np.cross(yy, z)
                B[b] = np.stack([x, yy, z], 1)
                continue
            x = u(x - y * (x @ y)); z = np.cross(x, y)
            B[b] = np.stack([x, y, z], 1)
        return B


BAKU = None


class Mhclo:
    _c = {}

    @classmethod
    def muat(cls, jalur):
        if jalur not in cls._c:
            cls._c[jalur] = cls(jalur)
        return cls._c[jalur]

    def __init__(self, jalur):
        f = jalur if jalur.endswith(".mhclo") else glob.glob(jalur + "/*.mhclo")[0]
        self.dir = os.path.dirname(f)
        idx, w, o, self.sk, mode, obj = [], [], [], {}, 0, None
        self.hapus = set()
        for b in open(f, encoding="utf8", errors="ignore"):
            q = b.split()
            if not q or q[0][0] == "#":
                continue
            if q[0] in ("x_scale", "y_scale", "z_scale"):
                self.sk[q[0][0]] = (int(q[1]), int(q[2]), float(q[3]))
            elif q[0] == "obj_file":
                obj = q[1]
            elif q[0] == "verts":
                mode = 1
            elif q[0] == "delete_verts":
                mode = 2
            elif mode == 1 and q[0].isdigit():
                if len(q) == 1:
                    idx.append([int(q[0])] * 3); w.append([1, 0, 0]); o.append([0, 0, 0])
                elif len(q) >= 6:
                    idx.append([int(x) for x in q[:3]]); w.append([float(x) for x in q[3:6]]); o.append([float(x) for x in q[6:9]] if len(q) >= 9 else [0, 0, 0])
            elif mode == 2 and (q[0].isdigit()):
                i = 0
                while i < len(q):
                    if i + 2 < len(q) and q[i + 1] == "-":
                        self.hapus.update(range(int(q[i]), int(q[i + 2]) + 1)); i += 3
                    else:
                        self.hapus.add(int(q[i])); i += 1
        self.i, self.w, self.o = np.array(idx), np.array(w), np.array(o)
        t, self.F, self.UV = [], [], []
        nv = 0
        for b in open(os.path.join(self.dir, obj), errors="ignore"):
            q = b.split()
            if not q:
                continue
            if q[0] == "v":
                nv += 1
            elif q[0] == "vt":
                t.append((float(q[1]), float(q[2])))
            elif q[0] == "f":
                p = [x.split("/") for x in q[1:]]
                self.F.append(tuple(int(x[0]) - 1 for x in p))
                self.UV.append([t[int(x[1]) - 1] if len(x) > 1 and x[1] else (0, 0) for x in p])
        assert nv == len(self.i), (jalur, nv, len(self.i))

    def pas(self, V):
        s = np.array([abs(V[self.sk[a][0], k] - V[self.sk[a][1], k]) / self.sk[a][2] if a in self.sk else .1 for k, a in enumerate("xyz")])
        return (V[self.i] * self.w[..., None]).sum(1) + self.o * s

    def bobot(self, W):
        w = (W[self.i] * np.abs(self.w)[..., None]).sum(1)
        return w / w.sum(1, keepdims=True)


class Bagian:
    """Potongan mesh: v titik, f muka (poligon), uv per sudut, w bobot tulang; warna per muka-sudut (c) opsional."""

    def __init__(self, v, f, uv, w, asal=None, dari=None, c=None):
        self.v, self.f, self.uv, self.w, self.asal, self.dari, self.c = np.asarray(v, float), list(f), uv, w, asal, dari, c
        self.tri = self.bar = None
        self.morf = {}

    def saring(self, pilih):
        k = [i for i, f in enumerate(self.f) if pilih(self.v[list(f)].mean(0), f)]
        self.f = [self.f[i] for i in k]; self.uv = [self.uv[i] for i in k]
        if self.c is not None:
            self.c = [self.c[i] for i in k]
        return self

    def nsegi(self):
        return sum(len(f) - 2 for f in self.f)


def segitiga(f, extra=None):
    T, E = [], []
    for i, p in enumerate(f):
        for k in range(1, len(p) - 1):
            T.append((p[0], p[k], p[k + 1]))
            if extra is not None:
                E.append((extra[i][0], extra[i][k], extra[i][k + 1]))
    return np.array(T, int), (np.array(E, float) if extra is not None else None)


def normal(v, T, las=True):
    """Normal halus; titik kembar (jahitan uv) disatukan."""
    if las:
        _, inv = np.unique(np.round(v, 5), axis=0, return_inverse=True); inv = inv.ravel()
    else:
        inv = np.arange(len(v))
    fn = np.cross(v[T[:, 1]] - v[T[:, 0]], v[T[:, 2]] - v[T[:, 0]])
    n = np.zeros((inv.max() + 1, 3))
    for k in range(3):
        np.add.at(n, inv[T[:, k]], fn)
    return u(n)[inv]


def gabung(*bg):
    v, f, uv, w, c, n = [], [], [], [], [], 0
    nm = sorted({m for b in bg for m in b.morf})
    mo = {m: [] for m in nm}
    for b in bg:
        v.append(b.v); f += [tuple(i + n for i in p) for p in b.f]; uv += list(b.uv); w.append(b.w); n += len(b.v)
        c += list(b.c) if b.c is not None else [[(1, 1, 1, 1)] * len(p) for p in b.f]
        for m in nm:
            mo[m].append(b.morf.get(m, np.zeros_like(b.v)))
    q = Bagian(np.vstack(v), f, uv, np.vstack(w), c=c)
    q.morf = {m: np.vstack(x) for m, x in mo.items()}
    if all(b.dari is not None for b in bg):
        q.dari = np.concatenate([b.dari for b in bg])
    return q


# --- kurangi segitiga lalu pindahkan bobot & morf ---
def ke_blender(bg, nama="x"):
    import bpy
    me = bpy.data.meshes.new(nama)
    me.from_pydata([tuple(p) for p in bg.v], [], bg.f)
    l = me.uv_layers.new(name="UVMap")
    a = [x for p in bg.uv for x in p]
    if len(a) == len(l.data):
        l.data.foreach_set("uv", np.array(a, float).ravel())
    if bg.c is not None:
        ca = me.color_attributes.new("Col", 'FLOAT_COLOR', 'CORNER')
        ca.data.foreach_set("color", np.array([x for p in bg.c for x in p], float).ravel())
    me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
    ob = bpy.data.objects.new(nama, me)
    bpy.context.scene.collection.objects.link(ob)
    return ob


def dari_blender(ob, sumber=None, terap=True):
    import bpy
    dg = bpy.context.evaluated_depsgraph_get()
    e = ob.evaluated_get(dg) if terap else ob
    me = e.to_mesh() if terap else ob.data
    v = np.empty(len(me.vertices) * 3); me.vertices.foreach_get("co", v); v = v.reshape(-1, 3)
    uvl = me.uv_layers[0].data if me.uv_layers else None
    cl = me.color_attributes["Col"].data if "Col" in me.color_attributes else None
    f = [tuple(p.vertices) for p in me.polygons]
    uv = [[tuple(uvl[i].uv) if uvl else (0, 0) for i in p.loop_indices] for p in me.polygons]
    c = [[tuple(cl[i].color) for i in p.loop_indices] for p in me.polygons] if cl else None
    bg = Bagian(v, f, uv, None, c=c)
    if sumber is not None:
        ikat(bg, sumber)
    return bg


def ikat(bg, sumber):
    """Bobot dan morf bagian bg diambil dari permukaan terdekat `sumber` (Bagian)."""
    from mathutils.bvhtree import BVHTree
    T, _ = segitiga(sumber.f)
    t = BVHTree.FromPolygons([tuple(p) for p in sumber.v], [tuple(int(i) for i in q) for q in T])
    tri, bar = np.zeros((len(bg.v), 3), int), np.zeros((len(bg.v), 3))
    for i, p in enumerate(bg.v):
        q, _, k, _ = t.find_nearest(tuple(p))
        a, b, c = sumber.v[T[k]]
        e0, e1, e2 = b - a, c - a, np.array(q) - a
        d00, d01, d11, d20, d21 = e0 @ e0, e0 @ e1, e1 @ e1, e2 @ e0, e2 @ e1
        dn = d00 * d11 - d01 * d01
        y, z = ((d11 * d20 - d01 * d21) / dn, (d00 * d21 - d01 * d20) / dn) if abs(dn) > 1e-18 else (0, 0)
        tri[i], bar[i] = T[k], (1 - y - z, y, z)
    bar = np.clip(bar, 0, 1); bar /= bar.sum(1, keepdims=True)
    bg.tri, bg.bar = tri, bar
    bg.w = (sumber.w[tri] * bar[..., None]).sum(1)
    bg.morf = {m: (d[tri] * bar[..., None]).sum(1) for m, d in sumber.morf.items()}
    return bg


def kurangi(bg, tris, sama=True):
    import bpy
    n = bg.nsegi()
    if n <= tris:
        return bg
    ob = ke_blender(bg)
    d = ob.modifiers.new("d", 'DECIMATE'); d.ratio = tris / n; d.use_collapse_triangulate = True
    if sama:
        d.use_symmetry = True; d.symmetry_axis = 'X'
    q = dari_blender(ob, bg)
    bpy.data.objects.remove(ob)
    return q


def halus_bobot(bg, kali=2):
    T, _ = segitiga(bg.f)
    n = len(bg.v)
    for _ in range(kali):
        s, c = bg.w.copy(), np.ones(n)
        for a, b in ((0, 1), (1, 2), (2, 0)):
            np.add.at(s, T[:, a], bg.w[T[:, b]]); np.add.at(s, T[:, b], bg.w[T[:, a]])
            np.add.at(c, T[:, a], 1); np.add.at(c, T[:, b], 1)
        bg.w = s / c[:, None]
    return bg


# --- GLB ---
def tulis_glb(jalur, badan, isi, klip=None):
    """isi: {nama mesh: Bagian}. Rangka dari `badan`. klip: {nama: (waktu, {tulang: kuaternion lokal[n,4]}, pinggul[n,3])}"""
    B = badan.tulang_diam()
    G = {b: (B[b], badan.kepala.get(b, np.zeros(3))) for b in TULANG}
    buf, acc, vw = bytearray(), [], []

    def A(a, tipe, komp, target=None, mm=False):
        while len(buf) % 4:
            buf.append(0)
        d = a.tobytes()
        vw.append({"buffer": 0, "byteOffset": len(buf), "byteLength": len(d), **({"target": target} if target else {})})
        buf.extend(d)
        q = {"bufferView": len(vw) - 1, "componentType": komp, "count": len(a), "type": tipe}
        if mm:
            q["min"], q["max"] = np.atleast_1d(a.min(0)).astype(float).tolist(), np.atleast_1d(a.max(0)).astype(float).tolist()
        acc.append(q)
        return len(acc) - 1
    node, no = [], {}
    for b in TULANG:
        p = INDUK[b]
        R, t = G[b]
        if p:
            Rp, tp = G[p]
            R, t = Rp.T @ R, Rp.T @ (t - tp)
        no[b] = len(node)
        node.append({"name": b, "rotation": kuat(R).tolist(), "translation": np.asarray(t, float).tolist()})
    for b in TULANG:
        a = [no[c] for c in TULANG if INDUK[c] == b]
        if a:
            node[no[b]]["children"] = a
    M = []
    for b in TULANG:
        R, t = G[b]
        m = np.eye(4); m[:3, :3] = R.T; m[:3, 3] = -R.T @ t
        M.append(m.T.ravel())
    ibm = A(np.array(M, "f4"), "MAT4", 5126)
    meshes, akar = [], [no["root"]]
    for nama, bg in isi.items():
        T, UVt = segitiga(bg.f, bg.uv)
        Ct = segitiga(bg.f, bg.c)[1] if bg.c is not None else None
        N = normal(bg.v, T)
        kunci = np.concatenate([T.reshape(-1, 1), np.round(UVt.reshape(-1, 2), 5)] + ([np.round(Ct.reshape(-1, 4), 3)] if Ct is not None else []), 1)
        _, pt, inv = np.unique(kunci, axis=0, return_index=True, return_inverse=True)
        vi = T.reshape(-1)[pt]
        w = bg.w[vi]
        o = np.argsort(-w, 1)[:, :4]
        ww = np.take_along_axis(w, o, 1); ww[ww < .015] = 0; ww /= np.maximum(ww.sum(1, keepdims=True), 1e-9)
        o[ww == 0] = 0
        at = {"POSITION": A(bg.v[vi].astype("f4"), "VEC3", 5126, 34962, True), "NORMAL": A(N[vi].astype("f4"), "VEC3", 5126, 34962),
              "TEXCOORD_0": A((UVt.reshape(-1, 2)[pt] * [1, -1] + [0, 1]).astype("f4"), "VEC2", 5126, 34962),
              "JOINTS_0": A(o.astype("u1"), "VEC4", 5121, 34962), "WEIGHTS_0": A(ww.astype("f4"), "VEC4", 5126, 34962)}
        if Ct is not None:
            at["COLOR_0"] = A(Ct.reshape(-1, 4)[pt].astype("f4"), "VEC4", 5126, 34962)
        pr = {"attributes": at, "indices": A(inv.ravel().astype("u4"), "SCALAR", 5125, 34963)}
        me = {"name": nama, "primitives": [pr]}
        mo = {m: d for m, d in bg.morf.items() if np.abs(d).max() > 2e-4}
        if mo:
            pr["targets"] = []
            for m, d in mo.items():
                N1 = normal(bg.v + d, T, True)
                pr["targets"].append({"POSITION": A(d[vi].astype("f4"), "VEC3", 5126, 34962, True), "NORMAL": A((N1 - N)[vi].astype("f4"), "VEC3", 5126, 34962)})
            me["extras"] = {"targetNames": list(mo)}; me["weights"] = [0.0] * len(mo)
        meshes.append(me)
        akar.append(len(node)); node.append({"name": nama, "mesh": len(meshes) - 1, "skin": 0})
    anim = []
    for nama, (tw, rot, pg) in (klip or {}).items():
        ti = A(np.array(tw, "f4"), "SCALAR", 5126, None, True)
        sm, ch = [], []
        for b, q in rot.items():
            sm.append({"input": ti, "output": A(np.array(q, "f4"), "VEC4", 5126), "interpolation": "LINEAR"}); ch.append({"sampler": len(sm) - 1, "target": {"node": no[b], "path": "rotation"}})
        if pg is not None:
            sm.append({"input": ti, "output": A(np.array(pg, "f4"), "VEC3", 5126), "interpolation": "LINEAR"}); ch.append({"sampler": len(sm) - 1, "target": {"node": no["hips"], "path": "translation"}})
        anim.append({"name": nama, "samplers": sm, "channels": ch})
    j = {"asset": {"version": "2.0", "generator": "TLD karakter"}, "scene": 0, "scenes": [{"nodes": akar}], "nodes": node, "accessors": acc, "bufferViews": vw,
         "skins": [{"joints": [no[b] for b in TULANG], "inverseBindMatrices": ibm, "skeleton": no["root"]}]}
    if meshes:
        j["meshes"] = meshes
    if anim:
        j["animations"] = anim
    while len(buf) % 4:
        buf.append(0)
    j["buffers"] = [{"byteLength": len(buf)}]
    s = json.dumps(j, separators=(",", ":")).encode()
    s += b" " * (-len(s) % 4)
    os.makedirs(os.path.dirname(jalur), exist_ok=True)
    with open(jalur, "wb") as fo:
        fo.write(struct.pack("<III", 0x46546C67, 2, 28 + len(s) + len(buf)) + struct.pack("<II", len(s), 0x4E4F534A) + s + struct.pack("<II", len(buf), 0x004E4942) + buf)


def kuat(R):
    """Matriks putar -> kuaternion xyzw."""
    t = np.trace(R)
    if t > 0:
        s = math.sqrt(t + 1) * 2; q = [(R[2, 1] - R[1, 2]) / s, (R[0, 2] - R[2, 0]) / s, (R[1, 0] - R[0, 1]) / s, s / 4]
    else:
        i = int(np.argmax(np.diag(R))); j, k = (i + 1) % 3, (i + 2) % 3
        s = math.sqrt(max(1 + R[i, i] - R[j, j] - R[k, k], 1e-12)) * 2
        q = [0, 0, 0, (R[k, j] - R[j, k]) / s]
        q[i] = s / 4; q[j] = (R[j, i] + R[i, j]) / s; q[k] = (R[k, i] + R[i, k]) / s
    q = np.array(q)
    return q / np.linalg.norm(q)
