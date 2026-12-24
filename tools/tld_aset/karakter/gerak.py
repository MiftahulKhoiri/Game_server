"""Pustaka gerak: klip CC0 Quaternius Universal Animation Library 1 & 2 dan KayKit Adventurers dipindahkan ke rangka kita, lalu tangan kiri
dikunci ke gagang senjata dua tangan (IK), kaki ditapakkan, dan gerak busur/tidur/palu dibuat sendiri. python3 gerak.py -> assets/gerak/gerak.glb"""
from orang_dasar import *

U1 = K + "/dl/ual_universal-animation-library/Animation Library[Standard]/Godot/AnimationLibrary_Godot_Standard.glb"
U2 = K + "/dl/ual_universal-animation-library-2/Universal Animation Library 2 [Standard]/Unreal-Godot/UAL2_Standard.glb"
KY = glob.glob(K + "/dl/kk/*/addons/*/Characters/gltf/Knight.glb") + glob.glob(K + "/dl/kk/**/Knight.glb", recursive=True)
FPS = 30


def rq(q):
    x, y, z, w = np.moveaxis(np.asarray(q, float), -1, 0)
    return np.stack([1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w), 2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w), 2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)], -1).reshape(np.shape(q)[:-1] + (3, 3))


class Sumber:
    def __init__(self, f, peta):
        b = open(f, "rb").read()
        n = struct.unpack("<I", b[12:16])[0]
        self.j = j = json.loads(b[20:20 + n]); self.bin = b[28 + n:]
        self.nd = j["nodes"]
        self.par = {c: i for i, q in enumerate(self.nd) for c in q.get("children", [])}
        self.no = {q.get("name"): i for i, q in enumerate(self.nd)}
        self.peta = {k: v for k, v in peta.items() if v in self.no}
        self.urut = []
        def jl(i):
            self.urut.append(i)
            for c in self.nd[i].get("children", []): jl(c)
        for i in range(len(self.nd)):
            if i not in self.par: jl(i)
        self.R0, self.P0 = self.fk({}, 0)

    def acc(self, i):
        a = self.j["accessors"][i]; v = self.j["bufferViews"][a["bufferView"]]
        t = {5126: "f4", 5123: "u2", 5122: "i2", 5121: "u1", 5120: "i1"}[a["componentType"]]; k = {"SCALAR": 1, "VEC3": 3, "VEC4": 4}[a["type"]]
        o = v.get("byteOffset", 0) + a.get("byteOffset", 0)
        x = np.frombuffer(self.bin, t, a["count"] * k, o).astype(float).reshape(-1, k)
        return x / {"i2": 32767, "i1": 127, "u2": 65535, "u1": 255}.get(t, 1) if a.get("normalized") else x

    def fk(self, tr, t):
        """Putaran & letak dunia tiap simpul pada waktu t; tr = {(simpul, jalur): (waktu, nilai)}"""
        R, P, S = {}, {}, {}
        for i in self.urut:
            q = self.nd[i]
            v = {}
            for p, d in (("rotation", [0, 0, 0, 1]), ("translation", [0, 0, 0]), ("scale", [1, 1, 1])):
                if (i, p) in tr:
                    tt, x = tr[(i, p)]
                    k = np.clip(np.searchsorted(tt, t) - 1, 0, max(len(tt) - 2, 0)); k2 = min(k + 1, len(tt) - 1)
                    a = 0 if k2 == k or tt[k2] == tt[k] else np.clip((t - tt[k]) / (tt[k2] - tt[k]), 0, 1)
                    x1 = x[k2] if p != "rotation" or x[k] @ x[k2] >= 0 else -x[k2]
                    v[p] = x[k] * (1 - a) + x1 * a
                else:
                    v[p] = np.array(q.get(p, d), float)
            r = rq(v["rotation"] / np.linalg.norm(v["rotation"]))
            if i in self.par:
                p = self.par[i]
                R[i] = R[p] @ r; S[i] = S[p] * v["scale"]; P[i] = P[p] + R[p] @ (S[p] * v["translation"])
            else:
                R[i], S[i], P[i] = r, v["scale"], v["translation"]
        return R, P

    def klip(self, nama):
        a = next(x for x in self.j["animations"] if x["name"] == nama)
        tr = {}
        for c in a["channels"]:
            s = a["samplers"][c["sampler"]]
            tr[(c["target"]["node"], c["target"]["path"])] = (self.acc(s["input"])[:, 0], self.acc(s["output"]))
        return tr, max(x[0][-1] for x in tr.values())


def peta_ual(f):
    m = {"hips": f("hips"), "spine": f("spine1"), "spine2": f("spine2"), "chest": f("spine3"), "neck": f("neck"), "head": f("head")}
    for s in "lr":
        for a in ("clavicle", "upperarm", "lowerarm", "hand", "upperleg", "lowerleg", "foot", "toes", "thumb1", "thumb2", "index1", "index2", "mid1", "mid2"):
            m[f"{a}.{s}"] = f(a, s)
    return m


N1 = {"hips": "DEF-hips", "spine1": "DEF-spine.001", "spine2": "DEF-spine.002", "spine3": "DEF-spine.003", "neck": "DEF-neck", "head": "DEF-head", "clavicle": "DEF-shoulder", "upperarm": "DEF-upper_arm", "lowerarm": "DEF-forearm", "hand": "DEF-hand",
      "upperleg": "DEF-thigh", "lowerleg": "DEF-shin", "foot": "DEF-foot", "toes": "DEF-toe", "thumb1": "DEF-thumb.01", "thumb2": "DEF-thumb.02", "index1": "DEF-f_index.01", "index2": "DEF-f_index.02", "mid1": "DEF-f_middle.01", "mid2": "DEF-f_middle.02"}
N2 = {"hips": "pelvis", "spine1": "spine_01", "spine2": "spine_02", "spine3": "spine_03", "neck": "neck_01", "head": "Head", "clavicle": "clavicle", "upperarm": "upperarm", "lowerarm": "lowerarm", "hand": "hand", "upperleg": "thigh", "lowerleg": "calf", "foot": "foot",
      "toes": "ball", "thumb1": "thumb_01", "thumb2": "thumb_02", "index1": "index_01", "index2": "index_02", "mid1": "middle_01", "mid2": "middle_02"}
pn1 = lambda a, s=None: N1[a] + ("." + s.upper() if s else "")
pn2 = lambda a, s=None: N2[a] + ("_" + s if s else "")
PK_ = {"hips": "hips", "spine": "spine", "chest": "chest", "head": "head"}
for s in "lr":
    PK_.update({f"{a}.{s}": f"{a}.{s}" for a in ("upperarm", "lowerarm", "hand", "upperleg", "lowerleg", "foot", "toes")})
ANAK = {"upperarm": "lowerarm", "lowerarm": "hand", "hand": "mid1", "upperleg": "lowerleg", "lowerleg": "foot", "thumb1": "thumb2", "index1": "index2", "mid1": "mid2", "clavicle": "upperarm"}


def bingkai(d, h):
    y = u(d); x = u(h - y * (h @ y)); return np.stack([x, y, np.cross(x, y)], 1)


class Gerak:
    def __init__(self):
        self.b = badan("m"); self.B = self.b.tulang_diam(); self.P = self.b.kepala
        self.S = {"1": Sumber(U1, peta_ual(pn1)), "2": Sumber(U2, peta_ual(pn2)), "k": Sumber(KY[0], PK_)}
        self.C = {k: self.koreksi(s) for k, s in self.S.items()}
        self.klip = {}

    def koreksi(self, S):
        C = {}
        p = lambda n: S.P0[S.no[S.peta[n]]]
        for n in S.peta:
            a, s = n.split(".")[0], n[-1]
            C[n] = np.eye(3)
            if a not in ANAK or f"{ANAK[a]}.{s}" not in S.peta:
                if a in ("hand",):          # KayKit: arah tangan = arah lengan bawah
                    d = p(n) - p("lowerarm." + s)
                elif a in ("thumb2", "index2", "mid2"):
                    d = p(n) - p(a[:-1] + "1." + s)
                else:
                    continue
            else:
                d = p(f"{ANAK[a]}.{s}") - p(n)
            sx = 1 if s == "l" else -1
            if a in ("upperarm", "lowerarm"):
                hs = np.cross(u(d), [0, 0, 1.]) ; ho = self.B[n][:, 0]
            elif a == "clavicle":
                hs = np.array([0, 0, 1.]); ho = self.B[n][:, 0] * sx
            elif a in ("upperleg", "lowerleg"):
                hs = np.array([1., 0, 0]); ho = self.B[n][:, 0]
            else:
                if f"index1.{s}" in S.peta:
                    t = u(np.cross(p(f"index1.{s}") - p(f"hand.{s}"), p(f"mid1.{s}") - p(f"hand.{s}"))) * sx * (1)
                    if t[1] > 0 and abs(t[1]) > .5: t = -t        # telapak menghadap bawah pada pose T
                else:
                    t = np.array([0, -1., 0]) if abs(d[0]) > .5 * np.linalg.norm(d) else np.array([-sx, 0, 0.])
                hs = t; ho = self.b.telapak(s)
            C[n] = bingkai(d, hs) @ bingkai(self.B[n][:, 1], ho).T
        return C

    def ambil(self, src, nama, t0=0.0, t1=None, laju=1.0, putar_balik=False):
        """-> list bingkai {tulang: R dunia}, pinggul (n,3)"""
        S, C = self.S[src], self.C[src]
        tr, L = S.klip(nama)
        t1 = L if t1 is None else min(t1, L)
        n = max(2, int(round((t1 - t0) / laju * FPS)) + 1)
        h0 = S.P0[S.no[S.peta["hips"]]]
        kaki = S.P0[S.no[S.peta["foot.l"]]]
        rs = (self.P["hips"][1] - self.P["foot.l"][1]) / (h0[1] - kaki[1])
        fr, hp = [], []
        for t in np.linspace(t0, t1, n):
            R, P = S.fk(tr, t)
            G = {}
            for b in TULANG:
                if b in S.peta:
                    i = S.no[S.peta[b]]
                    G[b] = R[i] @ S.R0[i].T @ C[b] @ self.B[b]
                else:
                    p = INDUK[b]
                    G[b] = (G[p] @ self.B[p].T @ self.B[b]) if p else np.eye(3)
            for b, a, c in (("spine2", "spine", "chest"), ("neck", "chest", "head")):       # tulang tanpa padanan: di antara induk & anak
                if b not in S.peta:
                    q = slerp(kuat(G[a] @ self.B[a].T), kuat(G[c] @ self.B[c].T), .5); G[b] = rq(q) @ self.B[b]
            fr.append(G); hp.append(self.P["hips"] + (P[S.no[S.peta["hips"]]] - h0) * rs)
        return fr, np.array(hp)

    def letak(self, G, hip):
        P = {"root": np.zeros(3), "hips": hip}
        for b in TULANG[2:]:
            p = INDUK[b]
            P[b] = P[p] + G[p] @ self.B[p].T @ (self.P[b] - self.P[p])
        return P

    def anak_ikut(self, G, lama, akar):
        """Setelah G[akar] berubah, turunannya ikut."""
        D = G[akar] @ lama.T
        for b in TULANG:
            p = INDUK[b]
            while p:
                if p == akar:
                    G[b] = D @ G[b]; break
                p = INDUK[p]

    def ik(self, G, hip, s, tuju, tangan=None, siku=None):
        """Dua ruas lengan sisi s supaya handslot.s tepat di `tuju`; tangan = R dunia tulang tangan (opsional)."""
        ua, la, ha = f"upperarm.{s}", f"lowerarm.{s}", f"hand.{s}"
        if tangan is not None:
            Rh = tangan
        for _ in range(2):
            P = self.letak(G, hip)
            Rh_ = tangan if tangan is not None else G[ha]
            of = Rh_ @ self.B[ha].T @ (self.P["handslot." + s] - self.P[ha])
            T = tuju - of
            a, l1, l2 = P[ua], np.linalg.norm(self.P[la] - self.P[ua]), np.linalg.norm(self.P[ha] - self.P[la])
            d = T - a; L = np.clip(np.linalg.norm(d), .05, (l1 + l2) * .995); d = u(d)
            e = (P[la] - a) if siku is None else siku
            n = e - d * (e @ d); n = u(n)
            c = (l1 * l1 + L * L - l2 * l2) / (2 * l1 * L)
            el = a + d * l1 * c + n * l1 * math.sqrt(max(0, 1 - c * c))
            for b, ch, ke in ((ua, la, el), (la, ha, a + d * L)):
                P = self.letak(G, hip); lama = G[b].copy()
                G[b] = putar(P[ch] - P[b], ke - P[b]) @ G[b]; self.anak_ikut(G, lama, b)
            if tangan is not None:
                lama = G[ha].copy(); G[ha] = tangan; self.anak_ikut(G, lama, ha)

    def dua_tangan(self, fr, hp, jarak):
        """Tangan kiri memegang gagang pada `jarak` meter dari tangan kanan sepanjang gagang."""
        for G, h in zip(fr, hp):
            P = self.letak(G, h)
            y = G["handslot.r"][:, 1]
            self.ik(G, h, "l", P["handslot.r"] + y * jarak)
            # telapak kiri memeluk gagang: sumbu genggam kiri sejajar gagang
            g = G["handslot.l"][:, 1]; t = y if g @ y > 0 else -y
            lama = G["hand.l"].copy(); G["hand.l"] = putar(g, t) @ G["hand.l"]; self.anak_ikut(G, lama, "hand.l")
            self.ik(G, h, "l", P["handslot.r"] + y * jarak, tangan=G["hand.l"])

    def genggam(self, fr, sisi="r", k=1.0):
        """Jari menekuk memeluk gagang."""
        for G in fr:
            for s in sisi:
                H = G[f"hand.{s}"] @ self.B[f"hand.{s}"].T
                ax = self.B[f"hand.{s}"][:, 0]
                for b, a in (("index1", 62), ("index2", 95), ("mid1", 72), ("mid2", 100)):
                    q = 35 if b[-1] == "2" else 0
                    G[f"{b}.{s}"] = H @ sumbu(ax, -(a + (62 if b[-1] == "2" else 0)) * k) @ self.B[f"{b}.{s}"] if self.tekuk(s, ax) else H @ sumbu(ax, (a + (62 if b[-1] == "2" else 0)) * k) @ self.B[f"{b}.{s}"]
                t = self.b.telapak(s)
                for b, a in (("thumb1", 25), ("thumb2", 60)):
                    d = self.B[f"{b}.{s}"][:, 1]
                    G[f"{b}.{s}"] = H @ putar(d, u(d * (1 - a / 90) + t * (a / 90) + self.B[f"hand.{s}"][:, 1] * .25)) @ self.B[f"{b}.{s}"]

    def tekuk(self, s, ax):
        d = self.B[f"mid1.{s}"][:, 1]
        return (sumbu(ax, -40) @ d) @ self.b.telapak(s) > d @ self.b.telapak(s)

    def tapak(self, fr, hp, kuat_=1.0):
        """Kaki terendah selalu di tanah."""
        t0 = min(self.P["toes.l"][1], self.P["foot.l"][1])
        for G, h in zip(fr, hp):
            P = self.letak(G, h)
            y = min(P["toes.l"][1] - self.P["toes.l"][1], P["toes.r"][1] - self.P["toes.r"][1], P["foot.l"][1] - self.P["foot.l"][1], P["foot.r"][1] - self.P["foot.r"][1])
            h[1] -= y * kuat_

    def simpan(self, nama, fr, hp, dt=1 / FPS, tetap=False):
        n = len(fr)
        rot = {b: np.zeros((n, 4)) for b in TULANG[1:] if not b.startswith(("jubah", "rambut", "handslot"))}
        for i, G in enumerate(fr):
            for b in rot:
                q = kuat(G[INDUK[b]].T @ G[b])
                rot[b][i] = -q if i and q @ rot[b][i - 1] < 0 else q
        hp = np.array(hp)
        if tetap:
            hp[:, [0, 2]] = self.P["hips"][[0, 2]]
        self.klip[nama] = (np.arange(n) * dt, rot, hp)


def slerp(a, b, t):
    d = a @ b
    if d < 0: b, d = -b, -d
    if d > .9995: return u(a + (b - a) * t)
    o = math.acos(d); return (math.sin((1 - t) * o) * a + math.sin(t * o) * b) / math.sin(o)


def campur(A, B, t):
    """Dua pose dunia -> campuran (per tulang, ruang induk)."""
    G = {"root": np.eye(3)}
    for b in TULANG[1:]:
        p = INDUK[b]
        G[b] = G[p] @ rq(slerp(kuat(A[p].T @ A[b]), kuat(B[p].T @ B[b]), t))
    return G


def putaran(fr, hp, n=6):
    """Ujung klip dibaurkan ke awal supaya berulang mulus."""
    for i in range(n):
        k = len(fr) - n + i; t = (i + 1) / n
        fr[k] = campur(fr[k], fr[0], t); hp[k] = hp[k] * (1 - t) + hp[0] * t


def sambung(g, *bg, n=5):
    fr, hp = list(bg[0][0]), list(bg[0][1])
    for f2, h2 in bg[1:]:
        a, ha = fr[-1], hp[-1]
        for i in range(1, n):
            fr.append(campur(a, f2[0], i / n)); hp.append(ha * (1 - i / n) + h2[0] * (i / n))
        fr += list(f2); hp += list(h2)
    return fr, np.array(hp)


def smooth(x):
    x = np.clip(x, 0, 1); return x * x * (3 - 2 * x)


if __name__ == "__main__":
    g = Gerak()
    A = g.ambil

    def biasa(nama, *a, loop=False, tetap=False, pegang="", k=1.0, dua=None, tapak=False, **kw):
        fr, hp = A(*a, **kw)
        if pegang: g.genggam(fr, pegang, k)
        if dua is not None: g.dua_tangan(fr, hp, dua)
        if tapak: g.tapak(fr, hp)
        if loop: putaran(fr, hp)
        g.simpan(nama, fr, hp, tetap=tetap)
        return fr, hp
    # dasar
    diam, hdiam = biasa("idle", "1", "Idle_Loop", loop=True)
    biasa("jalan", "1", "Walk_Loop", tetap=True); biasa("lari", "1", "Jog_Fwd_Loop", tetap=True); biasa("sprint", "1", "Sprint_Loop", tetap=True)
    biasa("jalan_tenang", "1", "Walk_Formal_Loop", tetap=True)
    biasa("bicara", "1", "Idle_Talking_Loop"); biasa("lipat_tangan", "2", "Idle_FoldArms_Loop"); biasa("mengangguk", "2", "Yes"); biasa("obor", "2", "Idle_Lantern_Loop")
    biasa("duduk", "1", "Sitting_Idle_Loop", loop=True); biasa("duduk_bicara", "1", "Sitting_Talking_Loop", loop=True)
    biasa("siaga", "1", "Sword_Idle", loop=True, pegang="r"); biasa("siaga_perisai", "2", "Idle_Shield_Loop", loop=True, pegang="rl")
    biasa("siaga_dua", "k", "2H_Melee_Idle", loop=True, pegang="rl", dua=.34, tapak=True)
    biasa("kena", "1", "Hit_Chest"); biasa("kena_berat", "2", "Hit_Knockback"); biasa("mati", "1", "Death01")
    biasa("menang", "k", "Cheer", tapak=True, pegang="r"); biasa("melambai", "2", "Idle_Rail_Call")
    # serang
    a = A("2", "Sword_Regular_A"); c = A("2", "Sword_Regular_B"); d = A("2", "Sword_Regular_B_Rec")
    s = sambung(g, a, c, (d[0][:16], d[1][:16]), n=3); g.genggam(s[0], "r"); g.simpan("tebas", *s, tetap=True)
    a = A("2", "Sword_Regular_A"); d = A("2", "Sword_Regular_A_Rec", t1=.6); s = sambung(g, a, d, n=2); g.genggam(s[0], "r"); g.simpan("tebas_cepat", *s, tetap=True)
    biasa("tusuk_satu", "k", "1H_Melee_Attack_Stab", pegang="r", tapak=True, laju=1.6, tetap=True)
    biasa("tusuk", "k", "2H_Melee_Attack_Stab", pegang="rl", dua=.42, tapak=True, laju=1.7, tetap=True)
    biasa("putar_tombak", "k", "2H_Melee_Attack_Slice", pegang="rl", dua=.42, tapak=True, tetap=True)
    biasa("hantam", "k", "2H_Melee_Attack_Chop", pegang="rl", dua=.34, tapak=True, laju=1.45, tetap=True)
    biasa("tebang", "2", "TreeChopping_Loop", pegang="rl")
    biasa("rapal", "1", "Spell_Simple_Shoot", pegang=""); biasa("rapal_tahan", "1", "Spell_Simple_Idle_Loop"); biasa("rapal_angkat", "k", "Spellcast_Raise", tapak=True, laju=1.5, pegang="r")
    fr, hp = A("k", "Spellcast_Shoot", laju=1.2); g.genggam(fr, "r"); g.tapak(fr, hp)          # tangan kiri ikut merapal: ditarik ke dada lalu mendorong ke depan
    for i, (G, h) in enumerate(zip(fr, hp)):
        t = i / FPS; k1 = smooth(t / .10) * (1 - smooth((t - .48) / .26)); dorong = smooth((t - .10) / .12); P = g.letak(G, h); yw = G["chest"][:, 2] * [1, 0, 1]; yw = u(yw); sm = np.cross([0, 1., 0], yw)
        T = P["chest"] + np.array([0, .10 + .06 * dorong, 0]) + yw * (.20 + .26 * dorong) + sm * (.10 + .05 * dorong); hh = bingkai(u([0, 1, .15]) , yw) @ bingkai(g.B["hand.l"][:, 1], g.b.telapak("l")).T @ g.B["hand.l"]; hh = rq(slerp(kuat(G["hand.l"]), kuat(hh), k1))
        g.ik(G, h, "l", P["handslot.l"] * (1 - k1) + T * k1, tangan=hh, siku=np.array([.6, -.7, -.2]))
    g.simpan("rapal_tongkat", fr, hp)
    s = sambung(g, A("1", "Punch_Jab", t1=.55), A("1", "Punch_Cross", t0=.05), n=3); g.genggam(s[0], "rl", .95); g.simpan("tinju", *s, tetap=True)
    biasa("tendang", "k", "Unarmed_Melee_Attack_Kick", tapak=False, laju=1.3, tetap=True)
    biasa("tangkis", "2", "Sword_Block", pegang="r"); biasa("tangkis_perisai", "2", "Idle_Shield_Loop", t1=1.4, pegang="rl"); biasa("hantam_perisai", "2", "Shield_OneShot", pegang="rl")
    biasa("lompat", "k", "Jump_Full_Short", tetap=True); biasa("ambil", "k", "PickUp", tapak=True, laju=1.35); biasa("berguling", "1", "Roll", tetap=True)
    biasa("kerja_lutut", "1", "Fixing_Kneeling"); biasa("panen", "2", "Farm_Harvest"); biasa("siram", "2", "Farm_Watering"); biasa("minum", "2", "Consume"); biasa("bawa", "2", "Walk_Carry_Loop", tetap=True)
    biasa("menari", "1", "Dance_Loop", loop=True)
    # menempa: tebas satu tangan berulang dari atas
    fr, hp = A("k", "1H_Melee_Attack_Chop", t0=.1, t1=.95); g.genggam(fr, "r"); g.tapak(fr, hp); putaran(fr, hp, 8); g.simpan("palu", fr, hp, tetap=True)
    # tidur: telentang (rig merebahkan badan), tangan di perut
    G0 = {b: M.copy() for b, M in diam[0].items()}
    for b in TULANG: G0[b] = g.B[b].copy()
    fr = []
    for i in range(91):
        G = {b: M.copy() for b, M in G0.items()}; h = g.P["hips"].copy()
        na = math.sin(i / 90 * 2 * math.pi) * 1.4
        lama = G["chest"].copy(); G["chest"] = sumbu([1, 0, 0], -na) @ G["chest"]; g.anak_ikut(G, lama, "chest")
        P = g.letak(G, h)
        for s, sx in (("l", 1), ("r", -1)):
            T = P["hips"] + [sx * .055, .17 + .01 * sx, .165]
            H = np.stack([[0, -sx * 1., 0], u([-sx * 1., .25, 0]), [0, 0, 0]], 1).astype(float)
            y = u([-sx * .95, .3, 0]); t = np.array([0, 0, -1.])
            hh = bingkai(y, t) @ bingkai(g.B["hand." + s][:, 1], g.b.telapak(s)).T @ g.B["hand." + s]
            g.ik(G, h, s, T, tangan=hh, siku=np.array([sx * 1., -.3, -.2]))
        fr.append(G)
    g.simpan("tidur", fr, [g.P["hips"]] * len(fr))
    # pegangan sambil berdiri/berjalan (hanya lengan kanan dipakai): tongkat/tombak tegak di sisi, kapak dipanggul di bahu
    for nama, T, yy, zz, sk_ in (("pegang_tongkat", [-.335, .085, .215], [-.05, 1, .06], [.25, 0, 1.], [-.7, -.5, -.6]), ("pegang_pundak", [-.205, .255, .205], [-.10, .42, -.90], [.35, .9, .40], [-.55, -.8, -.1])):
        G = {b: M.copy() for b, M in diam[0].items()}; h = hdiam[0].copy(); P = g.letak(G, h); yb = u(yy); zb = u(np.array(zz) - yb * (np.array(zz) @ yb)); SL = np.stack([np.cross(yb, zb), yb, zb], 1)
        g.ik(G, h, "r", P["chest"] * [0, 1, 1] + T, tangan=SL @ g.B["handslot.r"].T @ g.B["hand.r"], siku=np.array(sk_, float)); fr = [G, {b: M.copy() for b, M in G.items()}]; g.genggam(fr, "r"); g.simpan(nama, fr, [h, h])
    # busur: badan menyamping, tangan kiri mendorong busur, tangan kanan menarik tali ke pipi, lepas
    siap = g.ambil("2", "Idle_Shield_Loop")[0][0]; hs = g.ambil("2", "Idle_Shield_Loop")[1][0]
    fr, hp = [], []
    N = 42
    for i in range(N + 1):
        t = i / N * 1.4
        naik = smooth(t / .32) * (1 - smooth((t - 1.05) / .33)); tarik = smooth((t - .28) / .38); lepas = smooth((t - .82) / .05)
        G = campur(diam[0], {b: g.B[b] for b in TULANG}, 0)
        h = hdiam[0] * 1.0
        for b, a in (("hips", -38), ("spine", -8), ("spine2", -8), ("chest", -12)):
            lama = G[b].copy(); G[b] = sumbu([0, 1, 0], a * naik) @ G[b]; g.anak_ikut(G, lama, b)
        for b, a in (("neck", 26), ("head", 34)):
            lama = G[b].copy(); G[b] = sumbu([0, 1, 0], a * naik) @ G[b]; g.anak_ikut(G, lama, b)
        # kaki tetap di tanah, terbuka
        for s, sx in (("l", 1), ("r", -1)):
            lama = G["upperleg." + s].copy(); G["upperleg." + s] = sumbu([0, 0, 1], sx * 5 * naik) @ sumbu([1, 0, 0], (-12 if s == "l" else 12) * naik) @ G["upperleg." + s]; g.anak_ikut(G, lama, "upperleg." + s)
        P = g.letak(G, h)
        mata_ = P["head"] + [0, .035, .0]
        arah = np.array([0, 0, 1.])
        busur = np.array([P["neck"][0] + .02, mata_[1] - .06, P["neck"][2] + .66])
        pipi = np.array([P["neck"][0] - .035, mata_[1] - .075, P["neck"][2] + .10])
        t_l = P["handslot.l"] * (1 - naik) + busur * naik
        tali = busur * (1 - tarik) + pipi * tarik + [0, 0, -.17 * (1 - tarik)]
        tali = tali * (1 - lepas) + (pipi + [-.10, -.03, -.10]) * lepas
        t_r = P["handslot.r"] * (1 - naik) + tali * naik
        for s, T, y, tl, sk in (("l", t_l, arah, np.array([-1., 0, 0]), np.array([.5, -.8, .1])), ("r", t_r, u([.55, .02, .85]), np.array([1., 0, -.35]), np.array([-1., .15, -.5]))):
            hh = bingkai(y, tl) @ bingkai(g.B["hand." + s][:, 1], g.b.telapak(s)).T @ g.B["hand." + s]
            hh = rq(slerp(kuat(G["hand." + s]), kuat(hh), naik))
            la = P["lowerarm." + s] - P["upperarm." + s]
            g.ik(G, h, s, T, tangan=hh, siku=la * (1 - naik) + sk * naik)
        fr.append(G); hp.append(h)
    g.genggam(fr, "l"); g.genggam(fr, "r", .55); g.tapak(fr, hp); g.simpan("bidik", fr, hp)
    os.makedirs(os.path.dirname(OUT) + "/gerak", exist_ok=True)
    tulis_glb(os.path.dirname(OUT) + "/gerak/gerak.glb", g.b, {}, g.klip)
    json.dump({"pinggul_pria": g.P["hips"].tolist()}, open(K + "/gerak.json", "w"))
    # laju langkah (m/dt) = kecepatan kaki yang menapak
    for n in ("jalan", "jalan_tenang", "lari", "sprint", "bawa"):
        t, r, h = g.klip[n]
        zz = []
        for i in range(len(t)):
            G = {"root": np.eye(3)}
            for b in TULANG[1:]:
                G[b] = G[INDUK[b]] @ (rq(r[b][i]) if b in r else g.B[INDUK[b]].T @ g.B[b])
            P = g.letak(G, h[i]); zz.append([P["toes.l"], P["toes.r"]])
        zz = np.array(zz); v = np.diff(zz, axis=0) * FPS
        rendah = zz[1:, :, 1] < zz[:, :, 1].min() + .03
        print(n, "%.2f m/dt" % -np.median(v[..., 2][rendah]), "%.2f dt" % t[-1])
